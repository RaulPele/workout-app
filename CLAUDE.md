# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Wyrmup is a native iOS + watchOS fitness tracking application built with Swift 6.2 and SwiftUI. It allows users to build workout templates, track workout sessions via HealthKit, and sync data between iPhone and Apple Watch. Targets iOS 26.0+ and watchOS 26.0+. Only the name people see is Wyrmup so far: the project, targets, folders and bundle IDs still say WorkoutApp.

## Build & Run

The project uses Xcode with no third-party dependencies (no CocoaPods, SPM, or Carthage).

```bash
# Open in Xcode
open WorkoutApp/WorkoutApp.xcodeproj

# Build iOS app from CLI
xcodebuild -project WorkoutApp/WorkoutApp.xcodeproj -scheme WorkoutApp -configuration Debug build

# Build watchOS app from CLI
xcodebuild -project WorkoutApp/WorkoutApp.xcodeproj -scheme "WatchWorkoutApp Watch App" -configuration Debug build
```

There are no unit test targets, linters, or CI pipelines configured. On-device UI tests live in `DeviceTests/`, a separate Xcode project. To verify a branch's fixes on the real iPhone and Apple Watch, run `DeviceTests/run-device-tests.sh <suite> --app <checkout>`. Read `DeviceTests/README.md` first: it covers the prerequisites and the suites.

## Architecture

### Layer Structure

**Coordinator → ViewModel → Repository → SwiftData/HealthKit**

- **Coordinators** manage navigation flows using `NavigationStack(path:)`. `RootCoordinator` → `MainCoordinator` (tabs) → per-tab `NavigationManager` instances.
- **ViewModels** use `@Observable` (never `ObservableObject`) and hold business logic for views. Combine publishers (`CurrentValueSubject`, `AnyPublisher`) handle reactive data flow.
- **Repositories** are protocol-based abstractions over data sources. `WorkoutLocalRepository` and `WorkoutSessionAPIRepository` both use SwiftData (sessions are stored locally; HealthKit records the workouts). Mock implementations exist for previews/testing.
- **DTOs** (`WorkoutDTO`, `ExerciseDTO`) are `@Model` classes for SwiftData persistence. `SwiftDataConvertible` and `DomainConvertible` protocols handle domain↔DTO conversion.

### Dependency Injection

`DependencyContainer` (in `Utils/`) is the IoC container. All repositories and managers are registered at app startup and injected into coordinators/view models. `MockedDependencyContainer` provides test doubles.

### Key Source Locations

| Area | Path |
|------|------|
| iOS app source | `WorkoutApp/WorkoutApp/` |
| watchOS app source | `WorkoutApp/WatchWorkoutApp Watch App/` |
| Domain models | `WorkoutApp/WorkoutApp/Model/` |
| Repositories | `WorkoutApp/WorkoutApp/DataLayer/Repositories/` |
| SwiftData DTOs & manager | `WorkoutApp/WorkoutApp/DataLayer/` |
| Exercises that come with the app | `WorkoutApp/WorkoutApp/DataLayer/ExerciseCatalog/` |
| Screen flows | `WorkoutApp/WorkoutApp/Flows/` |
| Rules that suggest a workout | `WorkoutApp/WorkoutApp/Services/WorkoutBuilder/` |
| Running workout, shared by both apps | `WorkoutApp/WorkoutApp/Services/ActiveWorkout/` |
| Shared UI components | `WorkoutApp/WorkoutApp/Reusables/` |
| Navigation infrastructure | `WorkoutApp/WorkoutApp/Utils/Navigation/` |

### iPhone ↔ Watch Communication

`WatchCommunicator` (iOS) and `PhoneCommunicator` (watchOS) handle cross-device sync using WatchConnectivity. Both apps compile `Services/ActiveWorkout/`: `WorkoutManager` runs the live HealthKit workout session, and each app passes in its own `WorkoutHapticPlaying` and `WorkoutSessionDelivering`. On the watch, `WorkoutLibrary` holds what the iPhone sent and delivers finished sessions to it. On the iPhone, `Services/LiveWorkout/` connects it to the app and `Flows/Main/PhoneWorkout/` has the screens. Finished sessions from both go through the container's one `WorkoutSessionInbox`. The two end a workout in a different order (`WorkoutEndOrder`), because a locked iPhone can keep Health waiting. A freestyle workout is a `WorkoutProgress` with nothing planned (`isFreestyle`), and its session is saved with a plan made from what was logged. While the Watch runs a workout, `PhoneMirror` (watchOS) mirrors it to the iPhone and sends a whole `LiveWorkoutUpdate` after every change; the iPhone's `WatchWorkout` is a `LiveWorkout` that shows it and never saves anything. To log or control it, the iPhone sends a `LiveWorkoutRequest`, and shows the change only once the Watch's next update has it. Every log names its set (`WorkoutSetID`), so one that's late, repeated or done on both devices counts once. Mirroring doesn't work between simulators. Starting on the iPhone uses the Watch whenever its app is installed: `WatchWorkoutStarter` puts a `WorkoutStartRequest` in the `WatchContext` and opens the Watch app, and the Watch's `PhoneStartReceiver` starts it, once per ID and only for a few seconds. The iPhone offers to start it itself after 15 seconds, and discards a withdrawn start's workout if the Watch runs it after all. Debug builds start on the iPhone with the launch argument `-startsOnThisIPhone YES`. The iPhone's `AppDelegate` owns the dependencies and picks up a workout the app closed on at every launch; `SceneDelegate` does it when iOS says there is one.

## Swift & SwiftUI Conventions

See `AGENTS.md` at the project root for the full Swift, SwiftUI, and SwiftData coding guidelines enforced in this project. Key project-specific notes:

- `SwiftDataManager` is an actor for thread safety.
- No third-party frameworks without asking first.
