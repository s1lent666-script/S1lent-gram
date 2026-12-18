# RedGram .plugin format

A `.plugin` file is a single UTF-8 JSON document. It contains a metadata object and JavaScript source code.

```json
{
  "manifest": {
    "id": "example.hello",
    "name": "Hello",
    "version": "1.0.0",
    "description": "A sample RedGram plugin"
  },
  "source": "var RedGramPlugin = { onStart: function(api) { api.log('Hello from plugin'); }, onStop: function() {} };"
}
```

## Rules

- `manifest.id` is a stable reverse-DNS-style identifier and must be unique.
- `name`, `version`, and `description` are display metadata.
- `source` is a JavaScript program evaluated by JavaScriptCore.
- The entry point is the global `RedGramPlugin` object.
- Optional lifecycle methods are `onStart(api)` and `onStop()`.
- The initial host API is intentionally limited to logging. Messaging, network, file, and account access are not exposed to plugins.

## Security

A JavaScriptCore context is not a complete security sandbox. RedGram must not treat untrusted plugin code as safe merely because it runs in JavaScriptCore. Before public plugin distribution, add explicit permissions, resource limits, validation, and a reviewed host bridge. Plugins must never receive Telegram session keys or authentication codes.

## Current implementation boundary

The file format is defined here for the app's import pipeline. The UI and persistent installer are being implemented separately; lifecycle execution and the full host API are not yet complete.
