# Orlux

**Version:** 1.9.0+11  
**Package:** `com.io.github.com.ralvanos.orlux`  
**Platform:** Android only

An **offline** clock. Orlux shows UTC and a timezone you choose, then adds stopwatches, countdowns, alarms, home-screen widgets, and optional sleep hours. No accounts, no ads, no wearables. Data stays on the device and is encrypted at rest.

## Features

* **Dual clock** — local timezone plus UTC; analog, digital, hybrid, Fibonacci, Tartarian, Sundial, Day & night, 13-month, Venice, Binary Cat, or Día de los Muertos; optional night dim
* **Fibonacci face** — Philippe Chrétien’s five squares sized 1, 1, 2, 3, and 5. Red counts toward the hour, green toward the minutes, blue toward both, and white is ignored. Hour is red + blue. Minutes are (green + blue) × 5, so 8:43 reads as 8:40. The squares change on each 5-minute step and can lag by up to almost 5 minutes. Tap the info icon beside the digital time for how to read the colors, a 9:25 example, and that delay note. The help dialog scrolls if the full note does not fit. The digital time under the face still ticks every second
* **Tartarian face** — 17-hour rotating dial with Slavic hour letters, stars, and a fixed sun-ray; day hours 06:00–23:00, night hours 23:00–06:00. Tap the info icon beside the digital time for how to read the dial
* **Sundial face** — 24-hour solar ring with a yellow daylight arc, twilight blues, a moon-up arc, and sun and moon markers. Day length follows the season
* **Day & night face** — sky scene with a traveling sun by day and a phased moon after sunset. The face switches on its own at sunrise and sunset. The caption reads Day, twilight, or Night from the same seasonal sky as the Sundial
* **13-month face** — International Fixed Calendar: 13 months of 28 days, Sol between June and July, Year Day after December 28, Leap Day after June 28. Every month starts on Sunday. Tap the info icon beside the digital time for Cotsworth’s 1902 plan, Kodak’s 1928–1989 use, and why the calendar was proposed. More → Watch → **Show 13-month date** puts that date under any face
* **Venice face** — Torre dell'Orologio astronomical dial: 24 Italian hours from sunset, zodiac, month and day, moon phase, and the 1858 hour and minute drums. Tap the info icon beside the digital time for how to read the sun ray, ora Italica, and the drums. Sunset uses Venice at 45.4°, because Orlux does not request location
* **Binary Cat face** — black-and-white cat clock with seven-segment time, weekday, and date. The time follows the 24-hour setting
* **Día de los Muertos face** — Día de los Muertos clock art with live seven-segment time, weekday, and date. The time follows the 24-hour setting
* **Seasonal sky** — Sundial and Day & night use a mid-latitude sky at 40°, because Orlux does not request location
* **Epoch** — More → Watch → **Show epoch** puts Unix seconds under the main clock
* **Keep-awake** and optional **PIN lock** so the face is not a pocket toy
* **Stopwatches** — start / stop / reset, laps, delayed start, several at once
* **Countdowns** — same controls; optional chain so one timer starts the next; per-timer sound. Stop on a finished countdown ends the tone and resets the timer
* **Alarms** — named times, repeat days, local or UTC, snooze, skip today, skip US federal holidays, per-alarm sound, optional wake code to stop
* **Closed-app alerts** — native `AlarmManager` plus a foreground service so timers and alarms still ring when Orlux is not open. Stop on the overlay or notification ends the tone, and returning to the app does not start that alert again
* **Home-screen widgets** — digital **Orlux 2×2** and **Orlux 4×4**, plus Hybrid, Analog, Dual, Fibonacci, Tartarian, Sundial, Day & night, 13-month, Venice, Binary Cat, and Día de los Muertos face widgets in both **2×2** and **3×3**. Long-press the home screen, choose Widgets, then pick an Orlux entry. The picker shows a preview of each face. Face widgets follow the Orlux timezone and refresh on the next minute. 3×3 face widgets also show local time and UTC under the face
* **Sleep hours** — turn on track sleep, tap **Going to bed**, then **I’m up**. Going to bed asks for the date and time, so a forgotten tap can still be set afterward. Hours count from that bedtime only, never more than 24. **I’m up** logs the night, turns off every alarm still set for that day, and marks the night skipped. **Log a night** takes a date and time for fell-asleep and woke, and updates that morning if it is already saved. The chart keeps every saved night; the average uses the last 14
* **Bedtime reminder**, optional volume crescendo, haptics, and click sounds
* **On-device encryption** and import / export JSON (optional PIN-protect on export). The suggested name is `Orlux_Backup_YYYY-MM-DD_HH-MM-SS` (`.json`, or `.enc.json` when PIN-protected)

## Setup

Requires [Flutter](https://flutter.dev) 3 (Dart 3).

```bash
flutter pub get
flutter test
flutter run
```

Release APK:

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk` (gitignored). This release is also copied as `Orlux-v1.9.0.apk`. The version name and Android version code come from `pubspec.yaml` (`1.9.0+11`).

Release signing uses `android/key.properties` and a keystore file such as `android/app/orlux.jks`. Both are gitignored. Copy `android/key.properties.example` to `android/key.properties` and fill in your own store. Debug builds work without it.

## Tested on

1.1.0 was tested on:

- Samsung Galaxy S23
- Google Pixel 8

1.9.0 is the current release.

## Privacy

See [PRIVACY.md](PRIVACY.md). Release builds do not request internet permission.

## Feedback & Support

Questions, ideas, or bug reports are always welcome.

- **Email**: [ralvanos@protonmail.com](mailto:ralvanos@protonmail.com)

### Support the App

Orlux is designed to be fully free and ad-free. Donations are completely voluntary. If you contribute and would like recognition, I'll gladly find a way to feature your name.

> "Doubt kills more dreams than failure ever will" - Suzy Kassem

#### Voluntary donations

- **Bitcoin**: `bc1qm0pwaxjyd809v7d606duklmcujn9sygnkgyunx`
- **Monero**: `82sVJnuXRSRGv8RnZGPhpQYssmSAQXT8aXu81CB9iifMB73HKmuMcGNWxmV5s8ELUoaHtJeY13akB7m5f6DMjCDW1mFjtKV`

## License

MIT — see [LICENSE](LICENSE).
