# Telegram integration plan

## Selected transport

S1lentGram will use Telegram's official TDLib through the Swiftgram TDLibKit Swift wrapper.

- TDLib is Telegram's cross-platform client library. It handles MTProto networking, local data storage, encryption, and ordered asynchronous updates.
- TDLibKit provides a native Swift API over TDLib and distributes the native TDLib implementation as a prebuilt XCFramework through Swift Package Manager.
- The XcodeGen project pins TDLibKit to `1.5.2-tdlib-1.8.71-96f502d3` so CI does not silently change the Telegram transport version.
- The package download is large (roughly 300 MB); CI must allow enough time and disk space for Swift Package resolution.

## Why this route

The older `TDLib-iOS` wrapper documents Carthage as its supported installation route and its maintainer states that it is no longer actively maintained. TDLibKit is the more practical fit for this SwiftUI + XcodeGen project: it offers Swift async/await APIs and an SPM dependency that can be resolved by the existing macOS GitHub Actions runner.

## Required implementation sequence

1. Resolve and compile the pinned TDLibKit dependency in the iOS target.
2. Create exactly one `TDLibClientManager` for the app process and create a client with an update handler.
3. Configure TDLib's database directory and encryption key inside the app's private Application Support container. Do not put user session keys, phone numbers, login codes, or two-step verification passwords in the repository or CI logs.
4. Implement the TDLib authorization-state flow: initialization parameters, phone number, login code, optional email verification, optional two-step password, registration if needed, and ready/logged-out states.
5. Map TDLib chat/message updates into S1lentGram view models and implement history loading and sending.
6. Add lifecycle-safe logout and client shutdown; do not block the SwiftUI main thread while closing TDLib.

## Credentials and privacy

- The app will need a Telegram API ID and API hash configured for this client. They must be added through a deliberate local configuration path, not committed to source control.
- The user must enter their own Telegram phone number and one-time login code inside the app. Never ask them to paste account passwords or login codes into this chat.
- TDLib's local database must be protected with a user-provided encryption key and stored only in the app container.

## Current status

The package dependency is declared in `project.yml`. No TDLib client has been initialized, no login UI is connected, and no Telegram account is authorized yet. The next acceptance gate is a successful clean Xcode build with TDLibKit resolved.
