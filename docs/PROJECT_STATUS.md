# S1lentGram

## Project status

This repository is the working home for the S1lentGram project. It currently contains an early SwiftUI app shell, appearance prototypes, a local plugin manager, and a JavaScriptCore lifecycle scaffold. The iOS app project now declares a pinned TDLibKit dependency for the upcoming Telegram transport integration.

## Implemented

- SwiftUI app shell with Chats, Plugins, and Settings tabs.
- Plugin import from a single-file JSON `.plugin` document.
- Plugin manifest validation and persistent installation in Application Support.
- Enable/disable controls with persisted state and `onStart` / `onStop` lifecycle callbacks.
- Per-plugin settings schema: text fields, toggles, and selection lists.
- Settings editor in the plugin manager; values persist and are exposed as `api.settings`.
- Active plugins receive `onSettingsChanged(api)` after a setting is changed.
- Plugin setting values are validated by type: toggles accept only true/false, selection values must match declared options, and text values are capped at 4,096 characters.
- Plugins can be removed with a confirmation; removal stops the active runtime and deletes the local package and its saved settings.
- Plugin identifiers are restricted to safe filename characters to prevent path traversal through crafted package IDs.
- Plugin packages are capped at 1 MiB, source code at 256 KiB, and manifests enforce bounded setting counts, lengths, options, and saved values.
- Accent color picker, font import prototype, and motion-driven Gravitation overlay.
- Pinned TDLibKit Swift Package dependency in the iOS XcodeGen project.
- Telegram API ID and API Hash setup screen; credentials are stored in the iOS Keychain and are not written to UserDefaults or repository files.
- TDLib session bootstrap: one client manager, generated 256-bit database key in Keychain, private Application Support database/files directories, authorization-state handling, phone number, login code, and 2-step password submission.
- TDLib chat integration: load the main chat list, fetch recent message history, render incoming/outgoing text messages, and send text messages; compile/runtime validation is still pending.

## Important limitations

- The plugin bridge currently exposes logging and settings only. There are no Telegram hooks, account APIs, message APIs, network APIs, or permission controls.
- JavaScriptCore is not a security sandbox. Do not distribute untrusted plugins as safe.
- Before Telegram authorization completes, the chat list can use sample data. After authorization, it displays only the real TDLib chat list, including an empty state when the account has no chats. Telegram authorization is partially implemented: phone/code/2-step password flow is wired to TDLib, but email/registration/QR edge states are not implemented. Live chat list loading, recent text history display, and text sending are wired to TDLib; compile/runtime validation is still pending.
- The TDLibKit dependency has been declared; CI must still confirm package resolution and a successful Xcode build.
- Gravitation is a simulated overlay; it does not physically detach every live SwiftUI control.
- The app has not yet been confirmed to compile, run on a device, or produce an installable IPA.

## Next steps

1. Confirm XcodeGen resolves the pinned TDLibKit package and that the full iOS app builds.
2. Compile and validate the TDLib bootstrap and authorization flow; handle email/registration/QR authorization states.
3. Validate live chat loading, message history, and text sending in a successful iOS build and on a physical device.
4. Design a permissioned plugin bridge and add JavaScript execution-time and memory controls.
5. Finish app-wide typography and the Gravitation interaction.
6. Archive, sign, and test the IPA on a physical iPhone.
