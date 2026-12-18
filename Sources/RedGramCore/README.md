# S1lentGramCore

Shared Swift package source for the S1lentGram iOS app.

- `S1lentGramPlugin` and `S1lentGramPluginPackage` define and validate the `.plugin` package format.
- `PluginStore` installs, persists, enables, disables, removes, and restores plugins and their settings.
- `PluginRuntime` hosts JavaScriptCore lifecycle callbacks on Apple platforms.
- SwiftUI views provide the chat list, plugin manager, settings editor, appearance settings, and Gravitation effect.

The runtime currently exposes logging and plugin settings only. JavaScriptCore is not a security sandbox, and Telegram authorization, networking, and live message APIs are not implemented.
