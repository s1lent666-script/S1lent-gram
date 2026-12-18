// JavaScript source for a S1lentGram .plugin package.
// This file is a source example; installable plugins use a JSON .plugin wrapper.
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
