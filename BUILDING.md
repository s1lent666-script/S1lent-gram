# Building S1lentGram

The repository contains a SwiftUI iOS app, a local JavaScriptCore plugin host, appearance controls, and a GitHub Actions workflow that builds an unsigned iPhone app and packages it as an IPA artifact for SideStore.

## Generate locally

On a Mac with Xcode and XcodeGen installed:

```sh
xcodegen generate
open S1lentGram.xcodeproj
```

The GitHub Actions workflow runs the portable plugin-package validation tests, generates the Xcode project, builds Release for `generic/platform=iOS` with code signing disabled, and packages `S1lentGram-unsigned.ipa`. The artifact is unsigned and must be signed before installation with SideStore or another compatible signer.

## Current implementation status

- SwiftUI app shell includes Chats, Plugins, and Settings tabs.
- The plugin manager imports and persists single-file JSON `.plugin` packages, supports enable/disable and removal, and exposes per-plugin text, toggle, and selection settings.
- Plugins receive `onStart(api)`, `onStop()`, and optional `onSettingsChanged(api)` lifecycle callbacks. The current host API exposes logging and settings only.
- Plugin package validation has size limits, bounded manifest fields, setting-value validation, and portable XCTest coverage. JavaScriptCore is not a security sandbox; permissions and execution/resource limits are still required before treating third-party plugins as safe.
- Appearance settings include a persistent accent-color picker, TTF/OTF font import, and a motion-triggered Gravitation overlay. Gravitation is a visual simulation, not a pixel-accurate shatter of every live SwiftUI control. Explicitly styled controls may still use system typography.
- Telegram API ID and API Hash are entered in the app and stored in the iOS Keychain. Do not put Telegram credentials, login codes, or passwords in source files, GitHub, or chat messages.
- TDLibKit is pinned as the Telegram transport dependency. The app code includes TDLib initialization, phone/code/2-step-password authorization handling, loading the main chat list, fetching recent message history, and sending text messages.
- The Telegram authorization and chat code has not yet been confirmed by a successful iOS build or a physical-device test. Email, new-account registration, and some alternate Telegram authorization states are not implemented.
- The latest GitHub Actions checks are pending. No successful iOS compile, unsigned IPA artifact, signed install, or physical iPhone test has yet been confirmed.

## Validation sequence

1. Confirm `swift test` passes for plugin package validation.
2. Confirm XcodeGen resolves the pinned TDLibKit dependency and the full iOS target builds.
3. Fix any Swift compile or link errors reported by CI.
4. Download the unsigned IPA artifact and sign/install it through SideStore.
5. Test Telegram login, chat loading, history, and text sending on a physical iPhone.
