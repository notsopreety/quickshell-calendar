# Nepali Calendar Widget

A simple Nepali calendar widget for QuickShell.

## Overview

- Displays the current Nepali date in Bikram Sambat.
- Shows the current Gregorian date alongside the Nepali date.
- Supports month navigation and month view.
- Uses local date conversion logic in `NepaliDate.js`.
- Fetches additional calendar data from [custom API](https://github.com/notsopreety/nepali-calender).
- Supports optional color theming via Pywal.

## Showcase

| Calendar widget screenshot | Expanded month view |
|---|---|
| ![Calendar widget screenshot](image.png) | ![Expanded month view](image2.png) |

## Files

- `calendar.qml` - main widget UI and behavior.
- `NepaliDate.js` - Nepali date conversion utilities.
- `settings.json` - saved widget window position, size, expanded state, and Pywal usage.

## Features

- Today marker in the Nepali month grid.
- Expand/collapse widget with persisted state.
- Next/previous month navigation.
- Reset view to current month.
- Pywal color support when `usePywal` is enabled in `settings.json`.
- Holiday/event indicator from the calendar API.

> Note: if Pywal isn't installed, it will use default color accents.

## Installation

Place the widget files in a directory that QuickShell can load, for example:

```bash
~/.config/quickshell/calendar/
```

> Note: Make sure to host your own instance of [calendar API](https://github.com/notsopreety/nepali-calender) to improve reliability

Ensure `calendar.qml`, `NepaliDate.js`, and `settings.json` are present.

## Configuration

Update `settings.json` to change initial values:

- `winX`, `winY` - initial window position.
- `winW`, `winH` - initial window size.
- `collapsedH` - height when collapsed.
- `expanded` - start expanded or collapsed.
- `usePywal` - enable Pywal palette integration.

## Notes

- The widget uses a remote API for tithi and event information.
- If Pywal colors are not available or disabled, default colors are used.
- The Nepali date conversion logic is implemented in `NepaliDate.js` and is independent of the API.
