# S1lent-gram / RedGram

## Project status

This repository is the working home for the S1lent-gram project.

## Planned architecture

- iOS application shell and Telegram-style interface.
- Plugin management screen labeled “Управление плагинами”.
- JavaScript-based plugin runtime with a documented plugin API.
- Plugin settings exposed by plugins when available.

## Build notes

A source project must be compiled and signed to produce an installable iOS IPA. Resource files alone do not create executable app features.

## Next steps

1. Inspect and identify the existing application source and build system.
2. Implement the plugin loader and lifecycle.
3. Add plugin management UI and per-plugin settings.
4. Build, test, and sign the iOS app.