# SilentGram plugins

Plugins are JavaScript files loaded by the application’s plugin runtime.

## Proposed plugin structure

```js
export default {
  id: "example.plugin",
  name: "Example plugin",
  version: "1.0.0",
  description: "A starter SilentGram plugin",
  settings: [],
  onStart(api) {
    api.log("Example plugin started");
  },
  onStop() {}
};
```

This is the proposed source format. It becomes executable only after the iOS app implements a compatible JavaScript runtime and API.