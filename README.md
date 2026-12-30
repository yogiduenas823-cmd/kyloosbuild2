# Kyloos Alpine Chromium ISO

The **Build Alpine Chromium ISO** GitHub Actions workflow builds a bootable
x86_64 Alpine Linux ISO containing `index.html`, Xorg, Openbox, and Chromium.
It runs on pushes to `main` and can also be started manually from the Actions
tab. Download the `kyloos-alpine-chromium-iso` artifact from a completed run.

On boot, the ISO starts the page from the local disk in Chromium fullscreen
mode. It does not use Chromium kiosk mode; press **F11** to leave fullscreen
and access the normal browser window controls.
