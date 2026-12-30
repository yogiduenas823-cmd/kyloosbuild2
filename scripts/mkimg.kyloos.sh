profile_kyloos() {
	profile_standard
	profile_abbrev="kyloos"
	title="Kyloos"
	desc="Alpine Linux with the Kyloos page and a graphical Chromium desktop."
	arch="x86_64"
	image_name="kyloos-linux"
	hostname="kyloos"
	apkovl="scripts/genapkovl-kyloos.sh"
	apks="$apks
		chromium openbox 		xorg-server xinit xauth dbus-x11 xset kbd util-linux
		ttf-dejavu mesa-dri-gallium xf86-input-libinput"
}
