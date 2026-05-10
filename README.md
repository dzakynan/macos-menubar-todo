# MenuBarTodo

A lightweight macOS menu bar app for daily task tracking.

## Features

- Lives in your menu bar — always one click away
- Shows remaining task count on the icon
- Auto-reset checkmarks at midnight (tasks stay, only checks clear)
- Or use as a flat to-do list with manual control
- Add, edit, delete, and reorder tasks
- Data persists locally

## Screenshots

<img width="449" height="443" alt="WhatsApp Image 2026-05-10 at 23 59 45" src="https://github.com/user-attachments/assets/9faca7e0-1816-4eb9-a125-f5b1481699a0" />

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
