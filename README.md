# StreamKeep

A SwiftUI iOS app starter with a YouTube web view, a WebKit content blocker for the requested ad and tracking domains, and a local downloaded videos library.

## Open in Xcode

Open `StreamKeep.xcodeproj` and run the `StreamKeep` target on an iOS 16+ simulator or device.

## Downloads

The download form accepts direct HTTP(S) links to video files (for example, `.mp4` or `.mov`) that you own or are authorized to save. It does not extract media from YouTube pages. Saved files are kept in the app's Documents directory and can be played or deleted from the Downloads tab.

## GitHub Actions and releases

The `Build iOS IPA` workflow builds the app on a macOS runner and uploads an unsigned IPA artifact. A manual run also publishes the IPA to the GitHub release tagged `v1.0.0`.

The IPA is unsigned. It will not install on a device until it is signed with Apple credentials.
