# GoldLuxe Venu 3

Black-and-gold analog watch face source project for Garmin Venu 3 (product target: venu3).

## Design
- Deep black dial, restrained gold hour markers and hands.
- Analog time remains the visual focus.
- Compact panels for steps, calories, battery and date.
- Heart rate and weather must come from real Garmin data; never invent values.

## Implementation status
This repository contains source code, not yet an installable IQ or PRG package.

| Feature | Status |
|---|---|
| Analog clock / black-and-gold dial | Initial source |
| Steps and calories | ActivityMonitor integration |
| Battery | SystemStats integration |
| Date | Device local time |
| Heart rate | Not yet integrated; supported watch-face data source must be validated |
| Weather | Not yet integrated; requires supported Garmin complication/data source |
| SDK build / simulator test | Pending |
| Real Venu 3 test | Pending |

The numbers in the concept artwork are illustrative only. The watch face reads device data and shows -- when unavailable.

## Build
Garmin's official workflow uses the Connect IQ SDK and Monkey C extension for Visual Studio Code on Windows, macOS or Linux. GitHub does not compile Monkey C by itself.

1. Install Garmin Connect IQ SDK and Monkey C VS Code extension.
2. Open this repository as a project.
3. Select Venu 3 (venu3) as the target.
4. Build and run in the Garmin simulator.
5. Test on a real Venu 3 before publishing.

A developer signing key is required for signed builds. Keep it private; never commit it to this public repository.

## Phone-only note
The source can be edited from GitHub on a phone, but Garmin's official SDK workflow is desktop-based. A supported remote build runner or computer access is needed to produce and verify an installable package. Source code is not an installable watch face until a real build succeeds.

## Official documentation
- https://developer.garmin.com/connect-iq/overview/
- https://developer.garmin.com/connect-iq/core-topics/your-first-app/
- https://developer.garmin.com/connect-iq/core-topics/manifest-and-permissions/
