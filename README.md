# LidAwake
Stupid simple MacOS (AppleScript) app to keep a MacBook running even if lid is closed and its running on battery.

## Icon
The app icon lives in `artwork/`: `LidAwake.svg` is the source, `LidAwake-1024.png` its rendering.

`artwork/apply-icon.sh` builds `applet.icns` from the PNG and puts it into `LidAwake.app`. Run it again after re-exporting the app from Script Editor, which restores the stock applet icon.
