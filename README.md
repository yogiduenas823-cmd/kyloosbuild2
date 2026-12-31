# Kyloos Alpine Chromium ISO

The **Build Alpine Chromium ISO** GitHub Actions workflow builds a bootable
x86_64 Alpine Linux ISO containing `index.html`, Xorg, Openbox, and Chromium.
It runs on pushes to `main` and can also be started manually from the Actions
tab. Download the `kyloos-alpine-chromium-iso` artifact from a completed run.

The ISO is named `kyloos-linux-xorg-<date>-x86_64.iso` and displays
**Kyloos Linux (Xorg)** in its boot menu. On boot, it starts the page from the
local disk in Chromium fullscreen mode. It does not use Chromium kiosk mode;
press **F11** to leave fullscreen and access the normal browser window
controls. The build bundles the pinned Three.js and Fengari browser libraries
locally so the page's 3D and Lua extensions do not depend on a network
connection. Chromium uses SwiftShader software rendering for WebGL on systems
without a GPU; this is compatible with virtual machines but may be slower than
hardware acceleration.
