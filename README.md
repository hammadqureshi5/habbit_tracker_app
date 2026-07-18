# StreakForge 🔥

**Your personal consistency coach.** A beautiful, animated, fully-offline daily habit tracker for Android. All data stays on your device — no account, no internet, no tracking.

## Features

- **Today** — greeting header, scrollable date strip (±7 days), animated habit cards with confetti bursts, haptic feedback, per-habit streak flames, daily progress ring, quick notes.
- **Week** — habits × days grid (Mon–Sun), tap any cell to toggle any day, swipe between weeks, animated week-completion bar.
- **Month** — GitHub-style contribution heatmap, perfect-day ★ markers, tap a day for a detail sheet with toggles, swipe between months.
- **Analytics** — animated line chart (daily %), weekly comparison bars, monthly donut, top habits ranked with 🥇🥈🥉, stat cards (current/best streak, completions, perfect days).
- **Habits** — reorder by drag, add/edit/archive/delete, three types: *Do it* (binary, incl. ×N per day like Pray 5 times), *Limit* (time budgets like Instagram 30 min with warning zone), *30-day challenge* (with progress bar and completion fireworks).
- **Settings** — reminder master switch, JSON/CSV export, JSON import, about.
- **Design** — "Cozy Light" theme: warm off-white background, black CTAs and active states, mint completion accents, Fraunces serif typography (bundled offline).
- **Celebrations** — confetti on every check, elastic milestone popups at 7/30/100-day streaks, Perfect Day badge, challenge-complete fireworks.
- **Local notifications** — per-habit daily reminders, bedtime reminder at 10:45 PM, "Did you make yourself feel proud today?" prompt at 9 PM.

Ships with your 15 habits pre-loaded on first launch.

## Install (APK)

Built APKs live in `build/app/outputs/flutter-apk/`:

| File | Size | Use |
|---|---|---|
| `app-arm64-v8a-release.apk` | ~18 MB | **Most phones (2016+) — install this one** |
| `app-armeabi-v7a-release.apk` | ~16 MB | Older 32-bit phones |
| `app-x86_64-release.apk` | ~19 MB | Emulators / x86 devices |
| `app-release.apk` | ~52 MB | Universal (all ABIs in one) |
| `app-debug.apk` | ~150 MB | Debug build for testing only |

1. Copy the APK to your phone and open it.
2. Allow "install from unknown sources" when prompted.
3. On first launch, allow notifications if you want reminders.

No internet permission — the app cannot go online even if it wanted to.

## Build from source

```bash
flutter pub get
flutter build apk --release     # release APK
flutter build apk --debug       # debug APK for testing
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## Test

```bash
flutter test        # unit tests: streaks, challenges, consistency, JSON round-trips
flutter analyze     # static analysis
```

## Tech stack

| Component | Choice |
|---|---|
| Framework | Flutter 3.44 / Dart 3 |
| State | `provider` (ChangeNotifier) |
| Database | Hive (hand-written adapters, no codegen) |
| Charts | `fl_chart` |
| Notifications | `flutter_local_notifications` + `timezone` |
| Animations | Flutter animation engine + custom painters (confetti, fireworks, rings, heatmap) |

**Design note:** the spec suggested Lottie files for icons and effects. To keep the app 100% offline-buildable and dependency-light, all animations (confetti bursts, fireworks, pulse glows, liquid bars, progress rings) are implemented natively with Flutter `CustomPainter` + `AnimationController`, and habit icons are emoji rendered in gradient badges. Same premium feel, zero asset pipeline.

## Data model

- `Habit` — id, name, subtitle, emoji, color, type (binary / timeLimit / challenge), goal minutes, target count, challenge length, reminder time, order, archived.
- `DailyLog` — habitId + date key, completed, value (minutes used or taps done), note, completedAt.
- `UserStats` — current streak, best streak, total completions, perfect days.

Streak semantics: a day counts toward your **global streak** if you complete at least one habit; **Perfect Days** (100%) are tracked separately. Per-habit streaks are consecutive completed days; today doesn't break a streak until it's over.

## Privacy

Everything is stored in local Hive boxes under the app's private directory. Export/import lets you move your data as plain JSON. The release build requests only the notification permission.
