# App icon ideas

Four icons were drawn for Wyrmup on 2027-01-01, all based on Embry, the dragon. The app uses **B, Profile**. The other three are kept here in case the app offers more icons later.

![All four icons in every appearance](overview.png)

| Idea | File |
|------|------|
| A: Fire face | `A-FireFace.icon` |
| B: Profile (in use) | `WorkoutApp/WorkoutApp/AppIcon.icon` |
| C: Hatching | `C-Hatching.icon` |
| D: Fire ring | `D-FireRing.icon` |

Each `.icon` is an Icon Composer document: open it with Xcode > Open Developer Tool > Icon Composer. The layers inside are plain SVG files. Each one holds the iPhone and Apple Watch shapes and the light and dark backgrounds. The system makes the tinted and clear versions.

Nothing in this folder is part of a target, so none of it ships. To offer one as an alternate icon on the iPhone, add its `.icon` to the WorkoutApp target and its name to the "Alternate App Icon Sets" build setting, then switch with `UIApplication.setAlternateIconName(_:)`. watchOS has no alternate icons.
