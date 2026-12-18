# S1lentGram plugins

An installable plugin is a single UTF-8 JSON file with the `.plugin` extension. It contains a `manifest` and a JavaScript `source` string. See [the complete format specification](../docs/PLUGIN_FORMAT.md) and the working [example package](./example.plugin).

## JavaScript source example

The runtime evaluates the source in JavaScriptCore and expects it to declare a global `S1lentGramPlugin` object. It does not currently support ES module syntax such as `export default`.

```js
var S1lentGramPlugin = {
  onStart: function(api) {
    api.log("Example plugin started");
  },
  onSettingsChanged: function(api) {
    api.log("Example plugin settings changed");
  },
  onStop: function() {
    // Release plugin-owned resources here.
  }
};
```

This JavaScript source is not itself an installable package. Put it in the JSON `source` field alongside a valid manifest. The current host API exposes logging and plugin settings only; Telegram, network, and filesystem APIs are not available.


## Package limits

- Maximum package size: 1 MiB.
- Maximum JavaScript source: 256 KiB.
- Up to 32 settings, with validated IDs, labels, options, defaults, and saved values.
- JavaScriptCore is not a security sandbox; these size limits do not impose execution-time or memory limits.
