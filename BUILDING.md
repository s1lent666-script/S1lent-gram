# Building S1lentGram

The repository includes an XcodeGen project specification (`project.yml`), a SwiftUI app entry point, appearance controls, a local plugin manager, and a GitHub Actions simulator-build workflow.

## Generate locally

On a Mac with Xcode and XcodeGen installed:

```sh
xcodegen generate
open S1lentGram.xcodeproj
```

Select the S1lentGram target, configure signing with your Apple development team, then build for a connected iPhone or archive for distribution.

## Current implementation status

- The app has not yet been confirmed to compile with Xcode or tested on a physical iPhone.
- Chat data is still sample data. Telegram authorization, MTProto networking, live chats, and message sending are not implemented.
- The plugin manager imports and persists single-file JSON `.plugin` packages.
- Plugins have `onStart(api)`, `onStop()`, and optional `onSettingsChanged(api)` lifecycle methods.
- Plugin settings support text fields, toggles, and selection lists. Values persist in the installed package and are available through `api.settings`.
- The current plugin host API exposes logging and settings only. It does not expose Telegram data, network access, account credentials, or filesystem access.
- JavaScriptCore is not a complete security sandbox; a production permission model and resource limits are still required.
- Appearance settings include an accent-color picker, a motion-triggered Gravitation prototype, and import of TTF/OTF font files.
- Gravitation currently draws simulated floating interface fragments over the still-visible app. It reacts to device motion and uses screen-edge reflection; it is not yet a pixel-accurate shatter of every live SwiftUI control.
- Font registration and a global base-font setting are implemented, but individual controls with explicitly hard-coded font styles may still use system typography until those styles are routed through the custom font setting.
- The GitHub Actions workflow is intended to compile for the iOS Simulator without signing. No successful workflow run has been confirmed yet. A simulator build is not an installable iPhone IPA.
- A device IPA still requires a successful Xcode device/archive build and valid signing credentials. No IPA is included yet.
