# GoldLuxe Venu 3

Black-and-gold analog watch face source project for Garmin Venu 3 (454 × 454 AMOLED).

## Features implemented in source
- Analog clock with gold hour indices and hands.
- Local device date.
- Steps and battery percentage from Garmin's native Complications API, with live subscription updates.
- Active notification count from Garmin's native notification-count complication, with System.DeviceSettings.notificationCount as a fallback.
- Heart rate from Garmin's native heart-rate complication.
- Current weather condition and temperature from Garmin's native weather complications.
- Missing or unavailable values display as -- or WX; no fabricated sample values are used.

## Important notification detail
The watch face displays Garmin's **active notification count**. This is the count exposed by the watch system, not a custom count limited to SMS or WhatsApp messages. The actual notifications shown depend on phone notification permissions and Garmin Connect notification settings.

## Current verification status
This is a source project. It has **not yet been compiled, simulator-tested, or installed on a physical Venu 3**. Do not treat it as a finished installable IQ/PRG package until those steps pass.

| Item | Status |
|---|---|
| Source and Venu 3 target | Added |
| Notification count | Uses official notification-count complication and System.DeviceSettings fallback |
| Heart rate / weather | Uses native Garmin Complications API |
| Steps / battery / date | Steps and battery use native Garmin complications; date uses device time |
| Compile and simulator test | Pending |
| Real Venu 3 test | Pending |
| Signed installable package | Pending |

## Build requirements
Garmin's official workflow uses the Connect IQ SDK and Monkey C extension for Visual Studio Code on Windows, macOS or Linux.

1. Install the Connect IQ SDK and Garmin Monkey C VS Code extension.
2. Open this repository as a project.
3. Select Venu 3 (venu3) as the target.
4. Build and run in the Garmin simulator.
5. Install and test on a real Venu 3.

A developer signing key is required for signed builds. Keep it private; never commit it to this public repository.

## Phone-only note
The source can be reviewed and edited from GitHub on a phone, but Garmin's official SDK build workflow is desktop-based. A supported remote build runner or computer access is needed to produce and verify the installable package. I will not call source code an installable watch face until a real build succeeds.

## Official documentation
- https://developer.garmin.com/connect-iq/overview/
- https://developer.garmin.com/connect-iq/sdk/
- https://developer.garmin.com/connect-iq/core-topics/manifest-and-permissions/
- https://developer.garmin.com/connect-iq/api-docs/Toybox/Complications.html
- https://developer.garmin.com/connect-iq/api-docs/Toybox/System/DeviceSettings.html
- https://developer.garmin.com/connect-iq/articles/device-reference/venu3.html
