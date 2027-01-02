# On-device tests

UI tests that drive the real iPhone and Apple Watch, for fixes that only show up on hardware: HealthKit
sessions, WatchConnectivity transfers, crash recovery, rest timers.

`DeviceTests.xcodeproj` is separate from the app project on purpose. Its two UI test targets launch the
**installed** apps by bundle ID, so the same tests run against any branch's build. Branches don't need any
test code merged in.

| Folder | What's in it |
|---|---|
| `PhoneUITests/` | iPhone tests: `PhoneWorkoutTests` and `PhoneRestTests` for workouts on the iPhone, driven by `PhoneWorkoutDriver`, `PhoneLiveLinkTests` for starting, following and controlling the watch's workout on the iPhone, and `PhoneHistoryTests` for the Sessions list under Progress and a session's detail |
| `WatchUITests/` | Watch tests: `RedesignedWatchWorkoutTests` for workouts, `WatchSyncTests` for what the watch and iPhone exchange, `LiveLinkWatchTests` for the watch's half of `live-link`. All use the `RedesignedWatchApp` driver. |
| `Shared/` | Helpers compiled into both targets |
| `run-device-tests.sh` | Builds a branch, installs it on both devices, runs a suite, writes a report |

## Before a run

These need a person once; the tests never do them:

- **iPhone:** unlocked, on the same Wi-Fi as the Mac or plugged in. Set Auto-Lock to Never for long runs.
- **Watch:** off the charger and unlocked. Either wear it, or turn off Wrist Detection while testing. A locked watch fails the test runner with "Authentication canceled by user"; the script waits up to 5 minutes for you to unlock it, then retries once.
- **Notifications:** turn on Do Not Disturb on both devices. A notification covers the app, so the tests' taps land on it instead, and it can have a Reply button. Only `phone-rest-alert` needs it **off**, because it silences the alert that suite is about.
- **Permission for notifications:** the first rest on the iPhone asks for it, and the tests tap Allow. If you said no before, allow WorkoutApp's notifications in Settings before `phone-rest-alert`.
- **Signed in and Health access:** the iPhone app is signed in, and both apps have Health access.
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
| `live-link` | `feature/start-on-watch` | The iPhone shows the workout that runs on the watch, whether its app was open or closed when it started. The bar appears by itself, and tapping it opens the workout. Sets, the rest's countdown and a pause follow the watch. From the iPhone, a set can be logged, the rest skipped, the exercise swapped, and the workout paused, resumed, ended and discarded; the watch follows. A set the iPhone logs while the watch has its log sheet open for it counts once, and the sheet closes. A workout discarded on either stays out of Sessions; the saved one is there once, with the sets of both. The template needs 2+ exercises, 2+ sets in its first exercise, 5+ sets in all, and a rest of 90 seconds or more, because the iPhone's check starts while the watch rests. At the end the iPhone starts two itself: a freestyle workout with the watch app closed, with exercises added on the iPhone and a set logged on the watch, then a planned one while the watch still shows the summary of the first, which must be in Sessions once. Wear the watch, unlocked. Saves two workouts to Apple Health. |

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
- **Losing the watch and getting it back:** by hand, because someone has to walk out of range. The iPhone should say "Not connected to your Apple Watch", and catch up by itself once the watch is near. End or discard one workout out of range too: it should go away when the watch is back.
- **The watch not answering a start:** by hand. Turn on airplane mode on the watch, start a workout on the iPhone and wait 15 seconds: it should offer "Start on this iPhone". Start it there, turn airplane mode off, and open the watch app: no second workout may start. Then Cancel one right after starting it: nothing may be left running on the watch.
- **A start while the watch has an unfinished workout:** by hand. The iPhone should say so, and the watch has to keep its sets.
- **Logging on the iPhone while the watch is out of range:** by hand, on the same walk. Change the weight and tap Log set just before the connection is lost. The set must not show as logged, and when the watch is back the iPhone says it isn't logged yet, with the same numbers. Try again logs it once. Two sets with the same numbers in Sessions are a bug.
- **Both devices at the very same moment:** the suite logs on the iPhone while the watch's sheet is open. By hand: tap Save set on the watch and Log set on the iPhone together. It should count once.
- **The live link with the iPhone locked when the workout starts:** UI tests can't unlock it. By hand: lock it, start on the watch, unlock, and look for the bar.
- **Another app starting a workout on the iPhone:** by hand. Log a set, start a workout in another app on the iPhone, then check that the set is in Sessions.
- **The inbox's crash-mid-save race:** the test checks the path works end to end, not that the race is gone.
- **A session reaching the iPhone before its Health workout:** Health usually syncs the watch's workout to the iPhone within seconds, before the Sessions check opens, so the iPhone tests pass on `main`'s iPhone app too. They catch a session not arriving, not the wait for Health.
- **Whether a session went through the inbox file:** the iPhone app is woken in the background and empties the inbox within the 30 s wait, so the run sees the session saved, not the file it came through.

## Writing more tests

- **Workouts on the iPhone:** with a watch paired, the app starts them on the watch. `PhoneWorkoutDriver` passes `-startsOnThisIPhone YES`, which debug builds take as having no watch.
- **Launching:** launch apps with `XCUIApplication(bundleIdentifier:)`. Use `activate()` instead of `launch()` when the test must not kill a running instance.
- **Reading the screen:** read it with `app.screen()`, one snapshot per check; every query on the watch is a slow round trip. On the watch, look for identifiers, not wording: `screen.has(id:)`, `app.buttonOnScreen(id:)`. They live in the app's `Hearth/WatchAccessibilityID.swift`, which `WatchUITests` compiles too, so a renamed one doesn't build. The iPhone's workout screens do the same with `PhoneWorkoutAccessibilityID.swift`.
- **Failing:** throw `failure("…", app:)`, which attaches a screenshot and the element tree.
- **Passing values:** pass values between steps by printing `RunReport.note(key, value)` in one test and reading `note_value key` in the suite. Note every workout a test saves with `RunReport.savedWorkout`.
