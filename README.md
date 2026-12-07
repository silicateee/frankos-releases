# FrankOS for Windows

An unofficial Windows port of [FrankOS](https://github.com/kyleoparr-cell/frankos-releases) 0.3.4. FrankOS confuses ad trackers by browsing the web as made-up personas, and checks whether stores show you different prices than they show a stranger.

FrankOS is made by its [original author](https://github.com/kyleoparr-cell), who publishes the Mac version. This port is not made or supported by them.

## What you need

- 64-bit Windows 10 or 11
- Google Chrome (recommended). Without it, FrankOS uses Microsoft Edge, but sites can then tell that the browser is Edge even though the personas claim to be Chrome.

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

1. In Chrome, open `chrome://version` (in Edge, `edge://version`) and find **Profile Path**. It looks like this:

   ```
   C:\Users\you\AppData\Local\Google\Chrome\User Data\Default
   ```

2. In FrankOS, put everything before the last folder in **Chrome profile folder**:

   ```
   C:\Users\you\AppData\Local\Google\Chrome\User Data
   ```

3. Put the last folder name, usually `Default`, in **Which profile inside it?** and click **Save**.

## Use

- **Scan your baseline:** compares prices in a copy of your browser profile with a fresh browser. Close Chrome (or Edge) completely first. Scans earn points.
- **Put on a persona:** points unlock personas, which browse real sites from your home connection in a separate browser profile.
- **Background Mode:** runs personas while you're away from the computer. It's off by default; turn it on in **Menu > Settings**.

Closing the window leaves FrankOS running in the system tray. To quit, right-click the tray icon and choose **Quit FrankOS**.

## Problems

| Problem | Fix |
| --- | --- |
| "Chrome is running" or "Edge is running" | Quit the browser from the system tray. If it's still running, end it in Task Manager. |
| Scans look signed out | Chrome and Edge protect saved logins, so the copied profile may not be signed in. |
| "No official Windows release" when checking for updates | Expected. Updates come from the original repo, which only has Mac builds so far. If a newer Windows build appears there, FrankOS downloads it and replaces this port. |

## Uninstall

Quit FrankOS from the tray, then remove it in **Windows Settings > Apps > Installed apps**. To delete its saved data too, delete `%APPDATA%\FrankOS`.

## What's in this repo

- `windows.patch`: the Windows changes to FrankOS
- `build.ps1`: downloads FrankOS, applies the patch and builds the installer
- `package.json`, `package-lock.json`: build settings and dependency versions

## License

The port files are open source under the [MIT License](LICENSE). FrankOS itself belongs to its original author and isn't covered by that license.
