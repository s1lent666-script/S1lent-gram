# S1lentGram .plugin format

A `.plugin` file is a single UTF-8 JSON document with a manifest and JavaScript source.

```json
{
  "manifest": {
    "id": "example.hello",
    "name": "Hello",
    "version": "1.0.0",
    "description": "A sample S1lentGram plugin",
    "isEnabled": true,
    "settings": [
      { "id": "nickname", "title": "Имя", "kind": "text", "defaultValue": "Гость" },
      { "id": "enabledFeature", "title": "Включить функцию", "kind": "toggle", "defaultValue": "true" },
      { "id": "style", "title": "Стиль", "kind": "select", "defaultValue": "classic", "options": ["classic", "modern"] }
    ]
  },
  "source": "var S1lentGramPlugin = { onStart: function(api) { api.log('Hello, ' + api.settings.nickname); }, onStop: function() {} };"
}
```

## Manifest fields

- `manifest.id` is a unique identifier of at most 80 characters containing only ASCII letters, digits, dots, underscores, and hyphens. The values `.` and `..` are rejected.
- `name` (up to 80 characters), `version` (up to 32), and `description` (up to 3,000) are display metadata.
- `isEnabled` is optional and defaults to `true`.
- `settings` is optional. Each setting has a unique `id`, a visible `title`, a `kind`, and an optional `defaultValue`. If omitted, text defaults to an empty string, toggles to `"false"`, and selects to their first option.
- Supported kinds: `text` (text input, default and saved values up to 4,096 characters), `toggle` (boolean switch stored as `"true"` / `"false"`), and `select` (picker with 1–32 unique options, each up to 100 characters). Up to 32 settings are allowed; setting IDs are limited to 64 characters.
- User values are saved in `manifest.settingValues` and restored on next launch. Unknown setting keys and invalid values are rejected.

## JavaScript API

The global `S1lentGramPlugin` object may define `onStart(api)` and `onStop()`.

- `api.log(message)` writes to the app log.
- `api.settings` is a read-only-by-convention object containing the saved settings for this plugin. Example: `api.settings.nickname`.
- Optional `onSettingsChanged(api)` is called when a user changes a setting while the plugin is active.

The app currently exposes no Telegram account, message, network, or filesystem API to plugins. Package files are limited to 1 MiB and JavaScript source to 256 KiB. Changing a setting saves it to disk, updates the active JavaScript API immediately, and calls `onSettingsChanged(api)` when defined.

## Security and implementation boundary

JavaScriptCore is not a complete security sandbox. Do not treat untrusted plugin code as safe. Before public plugin distribution, add explicit permissions, JavaScript execution-time and memory limits, and a reviewed host bridge. Current package-size limits do not constrain script execution. Plugins must never receive Telegram session keys or authentication codes.

The app now has a settings schema, settings UI, persistent values, and passes those values to the JavaScript lifecycle API. Telegram hooks, network access, permission controls, and an isolated untrusted-code sandbox are not implemented.
