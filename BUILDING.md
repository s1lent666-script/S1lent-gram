# Building RedGram

The repository includes an XcodeGen project specification (`project.yml`), a SwiftUI app entry point, appearance controls, and a GitHub Actions simulator-build workflow.

## Generate locally

On a Mac with Xcode and XcodeGen installed:

```sh
xcodegen generate
open RedGram.xcodeproj
```

Select the RedGram target, configure signing with your Apple development team, then build for a connected iPhone or archive for distribution.

## Current implementation status

- The app has not yet been compiled by Xcode or tested on a physical iPhone.
- Chat data is still sample data. Telegram authorization, MTProto networking, live chats, and message sending are not implemented.
- The plugin manager can import and persist the documented single-file JSON `.plugin` package. Plugin lifecycle execution and a production-grade sandbox are not complete.
- Appearance settings include an accent-color picker, a motion-triggered Gravitation prototype, and import of TTF/OTF font files.
- Gravitation currently draws simulated floating interface fragments over the still-visible app. It reacts to device motion and uses screen-edge reflection; it is not yet a pixel-accurate shatter of every live SwiftUI control.
- Font registration and a global base-font setting are implemented, but individual controls with explicitly hard-coded font styles may still use system typography until those styles are routed through the custom font setting.
- The GitHub Actions workflow is intended to compile for the iOS Simulator without signing. A simulator build is not an installable iPhone IPA.
- A device IPA still requires a successful Xcode device/archive build and valid signing credentials. No IPA is included yet.
