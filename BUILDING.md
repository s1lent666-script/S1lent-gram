# Building RedGram

The repository now includes an XcodeGen project specification (`project.yml`) and a SwiftUI app entry point (`App/RedGramApp.swift`).

## Generate the Xcode project

On a Mac with Xcode and XcodeGen installed:

```sh
xcodegen generate
open RedGram.xcodeproj
```

Select the RedGram target, configure signing with your Apple development team, then build for a connected iPhone or archive for distribution.

## Current limitations

- This repository has not yet been built with Xcode or tested on a device.
- The chat list currently uses sample data; Telegram account/network integration is not implemented.
- Plugin metadata and a basic JavaScriptCore runtime foundation exist, but plugin package installation, sandbox permissions, persistence, settings UI, and runtime lifecycle integration are still pending.
- An installable IPA must be built and signed with a valid Apple signing identity. No IPA is included yet.
