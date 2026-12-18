# RedGram .plugin format

A `.plugin` file is a single UTF-8 JSON document. It contains a metadata object and JavaScript source code.

```json
{
  "manifest": {
    "id": "example.hello",
    "name": "Hello",
    "version": "1.0.0",
    "description": "A sample RedGram plugin",
    "isEnabled": true
  },
  "source": "var RedGramPlugin = { onStart: function(api) { api.log('Hello from plugin'); }, onStop: function() {} };"
}
```

## Rules

- `manifest.id` is a stable reverse-DNS-style identifier and must be unique.
- `name`, `version`, and `description` are display metadata.
- `manifest.isEnabled` is optional; when omitted, it defaults to `true`.
- `source` is a JavaScript program evaluated by JavaScriptCore.
- The entry point is the global `RedGramPlugin` object.
- Optional lifecycle methods are `onStart(api)` and `onStop()`.
- The initial host API is intentionally limited to `api.log(message)`. Messaging, network, file, and account access are not exposed to plugins.

## Runtime behavior

- Installing an enabled package evaluates its script and calls `onStart(api)`.
- Turning a plugin off calls `onStop()` and releases its JavaScript context.
- Turning it back on creates a fresh context and calls `onStart(api)`.
- Enabled state is written back into the installed `.plugin` file and restored on the next launch.

## Security

A JavaScriptCore context is not a complete security sandbox. RedGram must not treat untrusted plugin code as safe merely because it runs in JavaScriptCore. Before public plugin distribution, add explicit permissions, resource limits, validation, and a reviewed host bridge. Plugins must never receive Telegram session keys or authentication codes.

## Current implementation boundary

The installer, plugin list, enabled-state persistence, and basic JavaScript lifecycle are implemented. The host API currently only logs messages; there are no plugin settings screens, Telegram hooks, messaging APIs, network APIs, or permission controls yet.
