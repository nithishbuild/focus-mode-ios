# FOCUS MODE — Milestone 6: Extension targets

## What this update does
- Keeps the existing `FocusMode` iOS app target.
- Adds a Shield Action app-extension target.
- Adds a DeviceActivity Monitor app-extension target.
- Embeds both extensions in the app target.
- Gives all three targets the same App Group identifier:
  `group.com.nithishbuild.focusmode`.

## Before copying
This update assumes these existing files are present:
- `FocusMode/FocusModeShieldActionDelegate.swift`
- `FocusMode/UnlockCycleModels.swift`
- `FocusMode/UnlockCycleStore.swift`
- `DeviceActivityMonitor/DeviceActivityMonitorExtension.swift`
- `DeviceActivityMonitor/Info.plist`

Do not replace those source files with this package. It only supplies project configuration and extension metadata.

## Copy instructions (Windows 11)
1. Extract this ZIP.
2. Copy the ZIP's `project.yml` into your project root, replacing the existing `project.yml`.
3. Copy the ZIP's `Config` folder into your project root and choose **Replace** for the three entitlements files. Keep your existing `Config/Info.plist`.
4. Copy the ZIP's `ShieldAction` folder into your project root.
5. Do not delete or move your existing Swift files.

## Important capability setup
The App Group identifier is now `group.com.nithishbuild.focusmode`.
It must be registered for the app and both extension App IDs in the Apple Developer account before signed device installation can work. The Family Controls entitlement must also be approved by Apple for the relevant targets. Merely adding these entitlement keys to files does not grant approval.

## Build validation
After copying, run:
```powershell
xcodegen generate --spec project.yml
```
This command runs on macOS, not Windows. Our GitHub Actions macOS runner will run it and build the project after you commit and push.

## Known limitation
This milestone creates extension targets and links their existing source files. It does not yet prove that the Shield Action callback or DeviceActivity callbacks work on a physical iPhone. The extension principal class and callback APIs must be validated by the hosted build and later device testing.
