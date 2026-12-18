# SilentGramCore

Initial Swift package foundation for the iOS client.

- `SilentGramPlugin`: plugin metadata and enabled state.
- `PluginStore`: in-memory plugin registry.
- `PluginRuntime`: JavaScriptCore execution context on Apple platforms.

This is not yet a complete iOS app or a secure third-party plugin platform. Before shipping, the app needs a real Xcode application target, sandboxed plugin API, permission model, persistent storage, lifecycle integration, and tests. The runtime currently executes JavaScript in a separate context but does not yet implement a complete manifest loader or settings bridge.
