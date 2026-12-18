# S1lentGram

S1lentGram is an iOS messaging-client prototype built with SwiftUI.

## Current features

- Customizable interface accent color and imported TTF/OTF fonts.
- Motion-triggered Gravitation interface effect.
- Local `.plugin` package manager with plugin settings and JavaScriptCore lifecycle hooks.
- Search through the currently available local chat data, pinned-chat ordering, and unread badges.

## Not implemented yet

Telegram sign-in, MTProto networking, live chat synchronization, message history, and message sending are not implemented. The current chat list uses sample data. The plugin API is intentionally limited to logging and plugin settings while the permission model is developed.

See [BUILDING.md](BUILDING.md) for build instructions and current limitations.
