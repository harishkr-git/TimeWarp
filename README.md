<p align="center"><img src="docs/icon.png" width="128" alt="TimeWarp app icon"></p>

<h1 align="center">TimeWarp</h1>

<p align="center"><b>A menu-bar calendar and world clock for macOS, with a neon streak.</b></p>

> ### Leight weight, 🚫 Bloatware free. Just your time.
>
> - **Leight weight** app made with Apple native Swift.
> - **No bloatware:** about 1.4 MB, built only on Apple's own frameworks, with nothing extra bundled.
> - **No tracking and no account:** your data stays on your Mac. The app goes online only to ask GitHub for the
>   latest version, when you check for updates or turn on the daily check (off by default).

<p align="center"><img src="docs/screenshot.png" width="760" alt="The TimeWarp popup in dark and light mode, showing the calendar with week numbers, the live clock and three time zones"></p>

Browse the month, add the countries you care about, and type a time in any of
them to see what it is everywhere else. TimeWarp lives in your menu bar and stays
out of the Dock.

## ⌨️ Type a time, see it everywhere

**"The call is at 9 am New York time. When is that for me?"**

You don't need to open a website like World Time Buddy to find out. Click the
TimeWarp icon in your menu bar, type `9 am` next to New York, and press Return.
Every other time zone updates to match.

<p align="center"><img src="docs/convert.png" width="760" alt="Typing 9 am in the United States row changes the United Kingdom to 2:00 PM, India to 7:30 PM and Japan to 11:00 PM"></p>

- **Edit any row, not just your own.** Start from your time, your client's or your
  teammate's, and the rest follow.
- **Type it your way.** `3:30 pm`, `15:30`, `9a`, `1530` and `noon` all work.
- **Plan for another day.** Click a date in the calendar to see the same time on that
  day, with daylight saving time already worked out.
- **Catch the awkward hours.** Each row shows its own date, marks a different day with
  `+1d` or `−1d`, and has a sun or moon so you can see who would be asleep.
- **Works offline.** Conversions happen on your Mac, with no page to load.

When you're done, click **Reset to now** to go back to the live time.

## ✨ Highlights

### 🌈 A menu-bar icon that tells the time

Today's date sits inside a ring of 24 ticks, one for each hour. The ring lights up
as the day passes, and the white tick marks the current hour.

<p align="center"><img src="docs/living-ring.png" width="600" alt="The menu-bar icon at midnight, 8 AM, 3 PM and 11 PM, with more of the ring lit each time"></p>

### 🎨 Seconds in full colour

The clock's seconds roll like an odometer and shift from cyan to pink over each
minute, while a neon line fills up underneath. Your time zone sits just above it.

### 🌗 Day or night at a glance

A sun, sunrise, sunset or moon marks every time zone, with a warm tint by day and
indigo at night, so you know when it's a bad moment to call.

### 📅 A calendar with week numbers

ISO 8601 week numbers, a soft highlight on the current week, and scrolling to move
between months.

### 🌓 Made for dark and light mode

Colours are tuned separately for each, so everything stays easy to read.

**Also included**

- Search by country or city, with up to 10 time zones.
- Drag to reorder your time zones.
- Choose the first day of the week.
- Export and import your settings.
- Optionally open at login.
- Check for updates from Settings, or automatically every day.

## Download

Grab the latest `TimeWarp.dmg` from the
[Releases](https://github.com/harishkr-git/timewarp/releases) page, open it, and
drag **TimeWarp** into Applications.

> The app is ad-hoc signed (not notarized), so macOS blocks it on first launch.
> Try to open it once, then go to **System Settings → Privacy & Security** and
> click **Open Anyway**. On macOS 14 or earlier you can instead right-click the
> app and choose **Open**.

## Requirements

- macOS 13.0 or later (Apple Silicon — built for `arm64`).
- Xcode command-line tools (`swiftc`, `iconutil`, `codesign`).

## Build

```sh
./build.sh            # run unit tests, then build build/TimeWarp.app
./build.sh --install  # also copy to /Applications (or ~/Applications) and launch
```

The build script compiles the sources, runs the unit tests, bundles the IANA
`zone.tab` country → time-zone table, renders the app icon, and ad-hoc signs the
result.

## Project layout

| Path | Purpose |
| --- | --- |
| `Sources/main.swift` | App delegate, status item, lifecycle. |
| `Sources/PanelController.swift` | The pop-up panel and its controller. |
| `Sources/Views.swift` | Calendar grid, time zone rows and country picker. |
| `Sources/WorldData.swift` | Country / zone model loaded from `zone.tab`. |
| `Sources/TimeLogic.swift` | Time parsing and conversion math. |
| `Sources/Updates.swift` | Checks GitHub for a newer release. |
| `Sources/DockIcon.swift` | Icon rendering. |
| `Resources/Info.plist` | Bundle metadata. |
| `Tests/main.swift` | Unit tests for the time, world-data and update logic. |

## License

TimeWarp is released under the [MIT License](LICENSE).
