# S1lent-gram / SilentGram

## Project status

This repository is the working home for the S1lent-gram project. It currently contains an early SwiftUI app shell, appearance prototypes, a local plugin manager, and a JavaScriptCore lifecycle scaffold.

## Implemented

- SwiftUI app shell with Chats, Plugins, and Settings tabs.
- Plugin import from a single-file JSON `.plugin` document.
- Plugin manifest validation and persistent installation in Application Support.
- Enable/disable controls with persisted state and `onStart` / `onStop` lifecycle callbacks.
- Per-plugin settings schema: text fields, toggles, and selection lists.
- Settings editor in the plugin manager; values persist and are exposed as `api.settings`.
- Active plugins receive `onSettingsChanged(api)` after a setting is changed.
- Plugins can be removed with a confirmation; removal stops the active runtime and deletes the local package and its saved settings.
- Plugin identifiers are restricted to safe filename characters to prevent path traversal through crafted package IDs.
- Accent color picker, font import prototype, and motion-driven Gravitation overlay.

## Important limitations

- The plugin bridge currently exposes logging and settings only. There are no Telegram hooks, account APIs, message APIs, network APIs, or permission controls.
- JavaScriptCore is not a security sandbox. Do not distribute untrusted plugins as safe.
- Chats are sample data. Telegram authorization, MTProto networking, live chats, and message sending are not implemented.
- Gravitation is a simulated overlay; it does not physically detach every live SwiftUI control.
- The app has not yet been confirmed to compile, run on a device, or produce an installable IPA.

## Next steps

1. Get a confirmed Xcode simulator build and fix any compiler issues.
2. Finish app-wide typography and the Gravitation interaction.
3. Design a permissioned plugin bridge and plugin settings validation.
4. Implement Telegram authorization and MTProto networking.
5. Archive, sign, and test the IPA on a physical iPhone.
