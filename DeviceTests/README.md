# Device tests

UI tests that drive the iPhone and Apple Watch apps through whole workouts: HealthKit sessions, crash recovery,
rest timers, WatchConnectivity transfers. Run them on simulators first, and on the real devices only for what
simulators can't check.

`DeviceTests.xcodeproj` is separate from the app project on purpose. Its two UI test targets launch the
**installed** apps by bundle ID, so the same tests run against any branch's build. Branches don't need any
test code merged in.

| Folder | What's in it |
|---|---|
| `PhoneUITests/` | iPhone tests: `PhoneWorkoutTests` and `PhoneRestTests` for workouts on the iPhone, driven by `PhoneWorkoutDriver`, and `PhoneHistoryTests` for the Sessions list under Progress and a session's detail |
| `WatchUITests/` | Watch tests: `RedesignedWatchWorkoutTests` for workouts, `WatchSyncTests` for what the watch and iPhone exchange. Both use the `RedesignedWatchApp` driver. |
| `Shared/` | Helpers compiled into both targets |
| `run-device-tests.sh` | Builds a branch, installs it on both devices, runs a suite, writes a report |
| `simulators.sh` | The `--simulator` part of the script |

## On simulators

```bash
DeviceTests/run-device-tests.sh phone-workout --simulator --app <checkout of the branch to test>
```

`--simulator` makes a new iPhone 17 and a 40 mm Apple Watch SE 3, allows Health access, adds the sample
workouts from the developer screen, runs the suite and deletes the simulators again. Nobody has to be there,
and nothing lands in your own Health data. The branch's app has to open without signing in, because the setup
can't sign in with Apple.

A workout suite takes about 15 minutes, and longer when the Mac is busy with other builds: a new simulator is slow
the first time it starts. Do one run at a time on the whole Mac, whatever the checkout: with two, the apps can get
stuck on their loading screen until the setup gives up.

| Suite | On simulators |
|---|---|
| `smoke`, `phone-workout` | Everything |
| `watch-redesign` | Everything but the two checks of what reached the iPhone, which are skipped |
| `sessions-without-healthkit`, `sync-reliability` | No: a simulated watch reports a finished workout as delivered, but the iPhone app never gets it |
| `phone-rest-alert` | No: someone has to lock the iPhone |

**Suites with a watch need `SIM_OS=27.0` while 27.3 is the newest version installed.** Paired simulators on 27.3 can't
connect: the watch never gets the workouts, and the setup stops with "The watch has no workout templates" (3 of 3 runs
on 2026-12-29; 26.5 and 27.0 work). Suites with only the iPhone run on 27.3.

```bash
SIM_OS=27.0 DeviceTests/run-device-tests.sh watch-redesign --simulator --app <checkout of the branch to test>
```

`SIM_IPHONE` and `SIM_WATCH` pick other models, e.g. `SIM_WATCH="Apple Watch Ultra 3 (49mm)"`, and `SIM_OS=26.5`
another version than the newest installed one. `SimulatorSetupTests` goes through the system's Health screens, which
change between versions (iOS 27 asks more than 26.5), so look there first when the setup fails on a new one.

What needs the real devices: everything the watch sends to the iPhone, the locked screen, haptics, real heart
rates, and a watch that dozes off.

## Before a run on real devices

These need a person once; the tests never do them:

- **iPhone:** unlocked, on the same Wi-Fi as the Mac or plugged in. Set Auto-Lock to Never for long runs.
- **Watch:** off the charger and unlocked. Either wear it, or turn off Wrist Detection while testing. A locked watch fails the test runner with "Authentication canceled by user"; the script waits up to 5 minutes for you to unlock it, then retries once.
- **Notifications:** turn on Do Not Disturb on both devices. A notification covers the app, so the tests' taps land on it instead, and it can have a Reply button. Only `phone-rest-alert` needs it **off**, because it silences the alert that suite is about.
- **Permission for notifications:** the first rest on the iPhone asks for it, and the tests tap Allow. If you said no before, allow WorkoutApp's notifications in Settings before `phone-rest-alert`.
- **Health access:** the iPhone app was opened once, and both apps have Health access. No account is needed.
- **Templates:** the watch has at least one workout template. Pick one with `TEMPLATE=<name>`; it needs 2+ sets in its first exercise.
- **No real workout open:** don't run while a real workout is open in the watch app.

## Running

```bash
DeviceTests/run-device-tests.sh --list
DeviceTests/run-device-tests.sh <suite> --app <checkout of the branch to test>
```

- `--app` defaults to this checkout.
- `--no-install` tests whatever is already installed.
- `TEMPLATE`, `IPHONE_ID` and `WATCH_ID` in the environment pick the template and the devices.
- A suite takes 10–30 minutes, mostly watch round trips over Wi-Fi.

| Suite | Branch it was written for | What it checks |
|---|---|---|
| `smoke` | any | Devices, signing and both test runners work |
| `watch-redesign` | `worktree-refactor+watch-app` | Ending from Controls keeps logged sets, and the summary opens on End. A workout with no sets or under 2 minutes asks first, and Discard sends nothing to the iPhone; a longer one doesn't ask. Rest countdown freezes while paused and ends by itself. A crash (SIGKILL) mid-workout keeps the logged sets. |
| `sessions-without-healthkit` | `fix/sessions-without-healthkit` | A watch session shows in the iPhone's Sessions list without waiting for a Health match. The detail always shows the heart rate and calories. |
| `sync-reliability` | `fix/watch-sync-reliability` | The watch's template list survives the iPhone app starting. A workout sent while the iPhone app isn't running goes through the inbox into Sessions, and the next workout shows it as "Last time". |
| `phone-workout` | `feature/phone-workout` | A workout started on the iPhone from Home asks before ending when it's short, and Discard keeps it out of Sessions. One started from its detail screen can be logged to the last set, with a pause and the bar above the tabs on the way, then shows in Sessions once and leaves nothing waiting to be saved. A crash (SIGKILL) mid-workout keeps the logged sets, and the workout can still be saved, once. Needs only the iPhone. Check in the Health app that each is there once too. |
| `phone-freestyle` | `feature/freestyle-workout` | A freestyle workout started from Home takes 3 exercises from the picker. Its sets rest without a last one, Next exercise skips the rest, a new rest time counts right away and for exercises without sets, one shorter than the rest so far ends it, an exercise can be gone back to and one without sets removed. After End it's in Sessions once, and nothing is left waiting to be saved. One started from the Workouts tab keeps its sets after a crash (SIGKILL). It puts the rest time back that it found, unless it fails on the way. Needs only the iPhone, and 3 exercises in the Exercises library. |
| `phone-rest-alert` | `feature/phone-workout-background` | A rest that ends with the app in the background shows an alert, which leads back to the workout. After a rest with the iPhone locked, the rest is over, the clock counted the locked time, and the workout is saved once. Needs only the iPhone, and **someone to lock and unlock it** when the script says so, and to note whether the alert sounded. The first exercise needs 3 sets or more, and a rest of about a minute. |

To get a baseline that shows a test can catch the bug, run the same suite with `--app` pointing at a
`main` checkout. The watch tests find things by the identifiers in `WatchAccessibilityID.swift`, so they
can't drive a watch app from before that file existed.

## Results

Each run writes `DeviceTests/.results/<timestamp>-<suite>/` (gitignored):

- `report.md`: one row per step, the notes the tests printed, and the workouts the run saved to Apple Health. **The tests never delete anything**, so delete those workouts yourself in the Fitness or Health app.
- `NN-<device>-<test>.xcresult` and `NN-...-attachments/`: screenshots, plus the element tree for every failure. When a label in a test doesn't match the app, the element tree shows what the app actually exposes.
- `NN-phone-files/`: files copied out of the iPhone app's container, for example the workout inbox.
- `app-build.log`, `tests-build-*.log`, `install-*.log`.

## Not covered

- **Switching to another Apple Watch:** needs a second paired watch.
- **Saving to Health failing:** a run would have to revoke Health access, which the tests won't do.
- **Rest ending with the screen off, and its haptic:** the test can't sense either.
- **Ending a workout with the iPhone locked:** UI tests can't drive a locked screen. Do it by hand: log a set, train past 2 minutes, tap End and lock the iPhone straight away, then unlock it a minute later and check Sessions and Health.
- **A user force-quit:** the crash tests use SIGKILL, so the system can treat it as a crash.
- **"Unfinished workout" on the iPhone:** it only shows when the workout can't be recovered. The crash test accepts both, and notes which it was as `after_crash`.
- **Another app starting a workout on the iPhone:** by hand. Log a set, start a workout in another app on the iPhone, then check that the set is in Sessions.
- **The inbox's crash-mid-save race:** the test checks the path works end to end, not that the race is gone.
- **A session reaching the iPhone before its Health workout:** Health usually syncs the watch's workout to the iPhone within seconds, before the Sessions check opens, so the iPhone tests pass on `main`'s iPhone app too. They catch a session not arriving, not the wait for Health.
- **Whether a session went through the inbox file:** the iPhone app is woken in the background and empties the inbox within the 30 s wait, so the run sees the session saved, not the file it came through.

## Writing more tests

- **Simulators:** `SimulatorSetupTests` in each target gets a new simulator ready. A step that needs a watch workout to reach the iPhone goes through `arrival_test` in the script, which skips it on simulators.
- **Launching:** launch apps with `XCUIApplication(bundleIdentifier:)`. Use `activate()` instead of `launch()` when the test must not kill a running instance.
- **Reading the screen:** read it with `app.screen()`, one snapshot per check; every query on the watch is a slow round trip. On the watch, look for identifiers, not wording: `screen.has(id:)`, `app.buttonOnScreen(id:)`. They live in the app's `Hearth/WatchAccessibilityID.swift`, which `WatchUITests` compiles too, so a renamed one doesn't build. The iPhone's workout screens do the same with `PhoneWorkoutAccessibilityID.swift`.
- **Failing:** throw `failure("…", app:)`, which attaches a screenshot and the element tree.
- **Passing values:** pass values between steps by printing `RunReport.note(key, value)` in one test and reading `note_value key` in the suite. Note every workout a test saves with `RunReport.savedWorkout`.
