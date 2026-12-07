# FrankOS for Windows

An unofficial Windows port of [FrankOS](https://github.com/kyleoparr-cell/frankos-releases) 0.3.4. FrankOS confuses ad trackers by browsing the web as made-up personas, and checks whether stores show you different prices than they show a stranger.

FrankOS is made by its [original author](https://github.com/kyleoparr-cell), who publishes the Mac version. This port is not made or supported by them.

## What you need

- 64-bit Windows 10 or 11
- Firefox, Google Chrome or Microsoft Edge. In Edge, sites can tell the browser is Edge even though the personas claim to be Chrome.

## Install

This repo holds the Windows changes, not FrankOS itself. The build script downloads the official Mac release, applies the changes and makes a Windows installer on your PC.

1. Install [Git](https://git-scm.com/download/win) and [Node.js](https://nodejs.org) 22.12 or newer.
2. In PowerShell, run:

   ```powershell
   git clone https://github.com/silicateee/frankos-releases.git
   cd frankos-releases
   powershell -ExecutionPolicy Bypass -File .\build.ps1
   ```

3. Run `dist\FrankOS-Setup-0.3.4.exe`. The installer isn't signed, so Windows may show a SmartScreen warning. Choose **More info**, then **Run anyway**.

## Set up

There's nothing to fill in. On first start, FrankOS picks your most used browser profile by counting page visits from the last 30 days. If you recently cleared your history, it picks your default browser's current profile. The count stays on your PC.

To use a different profile, choose it in **Settings**. Choose **Other** to enter a location by hand.

## Use

- **Price scan:** opens popular stores, or links you paste in, with a copy of your browser profile and again as a stranger, then compares prices and trackers. Firefox can stay open; only its cookies and site data are copied. Close Chrome or Edge completely first. A full scan can take an hour or more, but you can stop early and keep the results.
- **Personas:** browse real sites as someone else, from your home connection and in separate profiles of the same browser. Run one, or all of them mixed together.
- **Results:** price differences, trackers that only appear for you, and stores that showed signs of personalized pricing.
- **Background mode:** runs personas while you're away from the computer. It's off by default; turn it on in **Settings**.

This port replaces the original's window with a new one, and removes its points, locks and daily limits.

Scans and personas run in the background without opening browser windows.

Closing FrankOS leaves it running in the system tray. To quit, right-click the tray icon and choose **Quit FrankOS**.

## Problems

| Problem | Fix |
| --- | --- |
| "Chrome is running" (or Edge) | Quit the browser from the system tray. If it's still running, end it in Task Manager. |
| Scans look signed out | Chrome and Edge protect saved logins, so the copied profile may not be signed in. |
| A scan finds few prices | Some stores block automated browsers. Windowless Chrome and Edge are the easiest to spot, so try a Firefox profile. |
| "No official Windows release" when checking for updates | Expected. Updates come from the original repo, which only has Mac builds so far. If a newer Windows build appears there, FrankOS downloads it and replaces this port. |

## Uninstall

Quit FrankOS from the tray, then remove it in **Windows Settings > Apps > Installed apps**. To delete its saved data too, delete `%APPDATA%\FrankOS`.

## What's in this repo

- `windows.patch`: the Windows changes to FrankOS
- `build.ps1`: downloads FrankOS, applies the patch and builds the installer
- `package.json`, `package-lock.json`: build settings and dependency versions

## License

The port files are open source under the [MIT License](LICENSE). FrankOS itself belongs to its original author and isn't covered by that license.
