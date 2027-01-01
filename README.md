# Kyloos Alpine Chromium ISO

The **Build Alpine Chromium ISO** GitHub Actions workflow builds a bootable
x86_64 Alpine Linux ISO containing `index.html`, Xorg, Openbox, and Chromium.
It runs on pushes to `main` and can also be started manually from the Actions
tab. Download the `kyloos-alpine-chromium-iso` artifact from a completed run.

The ISO is named `kyloos-linux-xorg-<date>-x86_64.iso` and displays
**Kyloos Linux (Xorg)** in its boot menu. On boot, it starts the page from the
local disk in Chromium fullscreen mode. It does not use Chromium kiosk mode;
press **F11** to leave fullscreen and access the normal browser window
controls. The image includes Chromium's SwiftShader software-rendering package
for WebGL when no GPU is available; software rendering may be slower than
hardware acceleration. The build converts the page to use local copies of
Three.js, Fengari, and Ace, and replaces its startup CloudLink server-list
lookup with an empty local list. The running ISO does not bring up Ethernet
and Chromium is configured not to resolve external hosts. Extensions requiring
online services will therefore be unavailable offline. The build workflow
itself needs an internet connection to fetch Alpine packages and dependencies.
Xorg explicitly selects the evdev driver for keyboard and pointer devices,
with libinput retained for other input devices.
