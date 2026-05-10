# MenuBarTodo

A lightweight macOS menu bar app for daily task tracking.

## Features

- ✅ Lives in your menu bar — always one click away
- 🔢 Shows remaining task count on the icon
- 🔄 **Auto-reset checkmarks at midnight** (tasks stay, only checks clear)
- 📝 Or use as a flat to-do list with manual control
- 💾 Persists locally via UserDefaults
- ➕ Add tasks, swipe/delete to remove

## Screenshots

> _Add screenshots here after building_

## Requirements

- macOS 13 (Ventura) or later
- Xcode 14+

## Build & Run

1. Clone this repo
2. Open `MenuBarTodo.xcodeproj` in Xcode
3. Select your Mac as target
4. Hit **Run** (`⌘R`)

> No third-party dependencies. Pure Swift + SwiftUI.

## Settings

| Option | Description |
|---|---|
| Auto-reset at midnight | Clears all checkmarks daily at 00:00. Tasks are kept. |
| Reset checks now | Manually clear all checkmarks immediately. |

## License

MIT
