export default {
  id: "example.plugin",
  name: "Example plugin",
  version: "1.0.0",
  description: "A minimal starter plugin for RedGram.",
  settings: [],
  onStart(api) {
    api.log("Example plugin started");
  },
  onStop() {
    // Cleanup plugin resources here.
  }
};
