# ORCA iOS

Native SwiftUI project and GitHub Actions unsigned IPA build. The current target is an initial application shell; capability subsystems and model runtime are not yet implemented.

Build locally on macOS with `brew install xcodegen`, then `xcodegen generate` and `xcodebuild -project ORCA.xcodeproj -scheme ORCA -sdk iphoneos CODE_SIGNING_ALLOWED=NO build`.

Build pipeline registered on the repository default branch; pushes to `orca-ipa-build` trigger the unsigned IPA job.
