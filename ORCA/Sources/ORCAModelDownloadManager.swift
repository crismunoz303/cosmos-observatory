import Foundation
import Combine

@MainActor
final class ORCAModelDownloadManager: NSObject, ObservableObject, @preconcurrency URLSessionDownloadDelegate {
    @Published private(set) var state = "Ready"
    @Published private(set) var fractionCompleted: Double = 0
    @Published private(set) var downloadedBytes: Int64 = 0
    @Published private(set) var expectedBytes: Int64 = 0
    @Published private(set) var bytesPerSecond: Double = 0
    @Published private(set) var errorMessage = ""
    @Published private(set) var isActive = false

    var onDownloadComplete: ((URL) -> Void)?

    private var session: URLSession!
    private var task: URLSessionDownloadTask?
    private var sourceURL: URL?
    private var targetFilename = "model.gguf"
    private var resumeData: Data?
    private var lastSampleDate = Date()
    private var lastSampleBytes: Int64 = 0
    private var cancelledByUser = false
    private var pausingForResumeData = false
    private var stagedFileURL: URL?

    private var downloadDirectory: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ORCA/ModelDownloads", isDirectory: true)
    }
    private var resumeDataURL: URL { downloadDirectory.appendingPathComponent("download-resume.data") }

    override init() {
        super.init()
        let configuration = URLSessionConfiguration.default
        configuration.waitsForConnectivity = true
        configuration.timeoutIntervalForRequest = 90
        configuration.timeoutIntervalForResource = 60 * 60 * 4
        session = URLSession(configuration: configuration, delegate: self, delegateQueue: OperationQueue.main)
        try? FileManager.default.createDirectory(at: downloadDirectory, withIntermediateDirectories: true)
        resumeData = try? Data(contentsOf: resumeDataURL)
        sourceURL = URL(string: "https://huggingface.co/Qwen/Qwen3-4B-GGUF/resolve/main/Qwen3-4B-Q4_K_M.gguf")
        targetFilename = "Qwen3-4B-Q4_K_M.gguf"
        if resumeData != nil { state = "Paused — ready to resume" }
    }

    func start(url: URL, filename: String) {
        guard !isActive else { return }
        sourceURL = url
        targetFilename = filename
        cancelledByUser = false
        errorMessage = ""
        fractionCompleted = 0
        downloadedBytes = 0
        expectedBytes = 0
        bytesPerSecond = 0
        resumeData = nil
        try? FileManager.default.removeItem(at: resumeDataURL)
        try? FileManager.default.removeItem(at: downloadDirectory.appendingPathComponent(filename))
        beginFreshDownload()
    }

    func pause() {
        guard let task, isActive else { return }
        state = "Pausing…"
        pausingForResumeData = true
        task.cancel(byProducingResumeData: { [weak self] data in
            Task { @MainActor in
                guard let self else { return }
                self.task = nil
                self.isActive = false
                self.resumeData = data
                self.pausingForResumeData = false
                if let data {
                    try? data.write(to: self.resumeDataURL, options: .atomic)
                    self.state = "Paused — ready to resume"
                } else {
                    self.state = "Paused — server did not provide resume data; restarting may be required"
                }
            }
        })
    }

    func resume() {
        guard !isActive, let sourceURL else { return }
        cancelledByUser = false
        errorMessage = ""
        lastSampleDate = Date()
        lastSampleBytes = downloadedBytes
        if let data = resumeData ?? (try? Data(contentsOf: resumeDataURL)) {
            state = "Resuming…"
            let resumedTask = session.downloadTask(withResumeData: data)
            task = resumedTask
            isActive = true
            resumedTask.resume()
        } else {
            state = "Restarting download…"
            beginFreshDownload()
        }
    }

    func cancel() {
        cancelledByUser = true
        task?.cancel()
        task = nil
        isActive = false
        resumeData = nil
        try? FileManager.default.removeItem(at: resumeDataURL)
        if let stagedFileURL { try? FileManager.default.removeItem(at: stagedFileURL) }
        stagedFileURL = nil
        fractionCompleted = 0
        downloadedBytes = 0
        expectedBytes = 0
        bytesPerSecond = 0
        state = "Cancelled"
    }

    func markImported(success: Bool, message: String) {
        if success {
            state = "Downloaded and added to Model Library"
            fractionCompleted = 1
        } else {
            state = "Download finished, but model import failed"
            errorMessage = message
        }
        isActive = false
        resumeData = nil
        stagedFileURL = nil
        try? FileManager.default.removeItem(at: resumeDataURL)
    }

    private func beginFreshDownload() {
        guard let sourceURL else { return }
        var request = URLRequest(url: sourceURL)
        request.timeoutInterval = 60 * 60 * 4
        request.setValue("application/octet-stream", forHTTPHeaderField: "Accept")
        request.setValue("identity", forHTTPHeaderField: "Accept-Encoding")
        let newTask = session.downloadTask(with: request)
        newTask.taskDescription = targetFilename
        task = newTask
        isActive = true
        state = "Downloading"
        lastSampleDate = Date()
        lastSampleBytes = downloadedBytes
        newTask.resume()
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask,
                    didWriteData bytesWritten: Int64, totalBytesWritten: Int64,
                    totalBytesExpectedToWrite: Int64) {
        downloadedBytes = totalBytesWritten
        if totalBytesExpectedToWrite > 0 {
            expectedBytes = totalBytesExpectedToWrite
            fractionCompleted = min(1, Double(totalBytesWritten) / Double(totalBytesExpectedToWrite))
        }
        let now = Date()
        let elapsed = now.timeIntervalSince(lastSampleDate)
        if elapsed >= 0.5 {
            bytesPerSecond = Double(max(0, totalBytesWritten - lastSampleBytes)) / elapsed
            lastSampleDate = now
            lastSampleBytes = totalBytesWritten
        }
        state = "Downloading"
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask,
                    didFinishDownloadingTo location: URL) {
        guard let response = downloadTask.response as? HTTPURLResponse,
              (200...299).contains(response.statusCode) else {
            errorMessage = "The model host returned an unsuccessful HTTP response."
            state = "Download failed"
            isActive = false
            return
        }
        do {
            try FileManager.default.createDirectory(at: downloadDirectory, withIntermediateDirectories: true)
            let destination = downloadDirectory.appendingPathComponent(targetFilename)
            try? FileManager.default.removeItem(at: destination)
            try FileManager.default.moveItem(at: location, to: destination)
            stagedFileURL = destination
            downloadedBytes = (try destination.resourceValues(forKeys: [.fileSizeKey])).fileSize.map(Int64.init) ?? downloadedBytes
            fractionCompleted = 1
            self.task = nil
            state = "Download complete — checking GGUF file…"
            isActive = false
            onDownloadComplete?(destination)
        } catch {
            errorMessage = "Could not save downloaded model: \(error.localizedDescription)"
            state = "Download failed"
            isActive = false
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard let error else { return }
        if cancelledByUser || pausingForResumeData || state.contains("Pausing") || state.contains("Paused") { return }
        let nsError = error as NSError
        if let data = nsError.userInfo[NSURLSessionDownloadTaskResumeData] as? Data {
            resumeData = data
            try? data.write(to: resumeDataURL, options: .atomic)
        }
        isActive = false
        self.task = nil
        errorMessage = error.localizedDescription
        state = resumeData == nil ? "Download interrupted — restart available" : "Download interrupted — resume available"
    }

    var progressLabel: String {
        guard expectedBytes > 0 else {
            return ByteCountFormatter.string(fromByteCount: downloadedBytes, countStyle: .file) + " downloaded"
        }
        return "\(ByteCountFormatter.string(fromByteCount: downloadedBytes, countStyle: .file)) of \(ByteCountFormatter.string(fromByteCount: expectedBytes, countStyle: .file))"
    }

    var speedLabel: String {
        guard bytesPerSecond > 0 else { return "Calculating speed…" }
        return ByteCountFormatter.string(fromByteCount: Int64(bytesPerSecond), countStyle: .file) + "/s"
    }

    var remainingLabel: String {
        guard expectedBytes > downloadedBytes, bytesPerSecond > 0 else { return "Estimating time remaining…" }
        let seconds = Double(expectedBytes - downloadedBytes) / bytesPerSecond
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = seconds >= 3600 ? [.hour, .minute] : [.minute, .second]
        formatter.unitsStyle = .abbreviated
        return (formatter.string(from: seconds) ?? "Unknown") + " remaining"
    }
}
