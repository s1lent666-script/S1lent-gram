# Building S1lentGram

The repository contains an XcodeGen project specification, a SwiftUI app target, appearance controls, a local plugin manager, and a GitHub Actions workflow that builds an unsigned iPhone app and packages it as an IPA artifact for SideStore.

## Generate locally

On a Mac with Xcode and XcodeGen installed:

```sh
xcodegen generate
open S1lentGram.xcodeproj
```

Select the S1lentGram target and build for a connected iPhone. The GitHub Actions workflow uses XcodeGen and builds Release for `generic/platform=iOS` with code signing disabled, then packages `S1lentGram-unsigned.ipa`. The resulting IPA is unsigned and must be signed before installation.

## Current implementation status

- The app has not yet been confirmed to compile with Xcode or tested on a physical iPhone.
- Chat data is sample data. The chat list supports local search, pinned-chat ordering, and unread badges.
- Telegram authorization, MTProto networking, live chats, message history, and message sending are not implemented.
- The plugin manager imports and persists single-file JSON `.plugin` packages.
- Plugins have `onStart(api)`, `onStop()`, and optional `onSettingsChanged(api)` lifecycle methods.
- Plugin settings support text fields, toggles, and selection lists. Values persist in the installed package and are available through `api.settings`.
- The current plugin host API exposes logging and settings only. It does not expose Telegram data, network access, account credentials, or filesystem access.
- JavaScriptCore is not a complete security sandbox; a production permission model and resource limits are still required.
- Appearance settings include an accent-color picker, a motion-triggered Gravitation prototype, and import of TTF/OTF font files.
- Gravitation draws simulated floating interface fragments over the app; it is not a pixel-accurate shatter of every live SwiftUI control.
- Font registration and a global base-font setting are implemented, but explicitly styled controls may still use system typography.
- The GitHub Actions device build has not yet been confirmed successful. No installable IPA has been verified or tested on an iPhone.
