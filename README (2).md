# FOCUS MODE — Milestone 4 project scaffold

This package adds the first Xcode project-generation configuration and a GitHub Actions workflow.

## Files

- `project.yml` — XcodeGen specification for the iOS app target.
- `.github/workflows/ios-build.yml` — macOS hosted simulator build workflow.
- `Config/Info.plist` — basic app metadata.
- `Config/FocusMode.entitlements` — declares Family Controls entitlement for development planning.

## Add these files

Copy the contents of this package into the root of your local repository:
`E:\Project\Three\FocusMode_V1_UI_Source\FocusModeV1`

Do not overwrite your existing `FocusMode` source folder.

## Before pushing

1. Confirm the GitHub repository is public if you intend to use GitHub's free standard hosted runner allowance. Check current GitHub billing/usage rules first; limits can change.
2. Do not add signing certificates, provisioning profiles, passwords, API keys, or personal data.
3. Commit and push the scaffold.
4. In GitHub, open Actions and inspect the build result.

## Important limitations

- This scaffold creates only the main iOS app target. It does not yet create the Shield Action, Shield Configuration, or DeviceActivity extension targets.
- The entitlement file does not grant Apple's Family Controls entitlement. Apple approval and correct signing/provisioning are still required for real Screen Time functionality and distribution.
- The workflow builds an unsigned iOS Simulator app. It cannot install an app on your iPhone 12, create an IPA for distribution, or validate real Screen Time behaviour.
- Existing Swift sources have not been compiled in this environment. The first CI run may reveal source/API issues that must be corrected.
- This is a project-generation starting point, not a verified working Xcode project.

## Generate locally (Mac only)

Install Xcode and XcodeGen, then run:
`xcodegen generate --spec project.yml`

On Windows, edit these files and push them to GitHub. GitHub Actions performs generation and simulator compilation on its hosted macOS runner.
