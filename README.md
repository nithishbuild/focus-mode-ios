# FOCUS MODE — iOS UI Prototype

This is the first SwiftUI source-code milestone for FOCUS MODE.

## Included
- Three-tab navigation: Home, Blocking, Settings
- Dark-first visual design system
- Homepage layout with illustrative usage cards, chart and rank card
- Blocking page with Block Now prototype state and target-selection sheet
- Settings page with account placeholders and product rules

## Important: prototype, not yet a functional blocker
The current code does **not** read real iPhone Screen Time data, block apps/websites, run the 10-minute/5-minute unlock cycle, authenticate users, or sync cloud data. The usage numbers and chart are clearly illustrative placeholders.

Real blocking requires Apple's FamilyControls, ManagedSettings and DeviceActivity frameworks, the appropriate Family Controls entitlement, app extensions, App Group configuration and on-device testing. App Store distribution requires Apple's applicable entitlement approval.

## Build requirements
- A Mac running a supported version of macOS
- Xcode with an iOS SDK
- An Apple Developer account for device signing and entitlement/distribution work
- An iPhone for on-device testing

Windows can be used to edit the Swift files, but it cannot run Xcode or compile this iOS app natively.

## Create the Xcode project
1. On a Mac, open Xcode.
2. Choose **File → New → Project → iOS → App**.
3. Product Name: `FocusMode`
4. Interface: `SwiftUI`
5. Language: `Swift`
6. Set the deployment target to a version supported by the iPhone.
7. Replace the generated Swift files with the files in `FocusMode/`.
8. Add all `.swift` files to the app target.
9. Build and run in an iPhone simulator first, then on the iPhone.

## Next implementation milestones
1. Replace the temporary target list with Apple's `FamilyActivityPicker`.
2. Add Screen Time authorization and entitlement checks.
3. Implement ManagedSettings shields.
4. Add DeviceActivity monitoring and schedules.
5. Implement persistent delayed-unlock state and temporary access.
6. Add website filtering and adult-content protection with clearly defined platform limits.
7. Connect real analytics and rank calculations to verified activity.
8. Add Google and Sign in with Apple authentication plus secure sync.

## Project structure
```text
FocusMode/
  FocusModeApp.swift
  FocusModeState.swift
  MainTabView.swift
  FocusTheme.swift
  HomeView.swift
  BlockingView.swift
  SettingsView.swift
```
