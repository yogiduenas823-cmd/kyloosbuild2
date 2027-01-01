profile_kyloos() {
	profile_standard
	profile_abbrev="kyloos"
	title="Kyloos Linux (Xorg)"
	desc="Alpine Linux with the Kyloos page and a graphical Chromium desktop."
	arch="x86_64"
	image_name="kyloos-linux-xorg"
	hostname="kyloos"
	apkovl="scripts/genapkovl-kyloos.sh"
	apks="$apks
		chromium chromium-swiftshader openbox xorg-server xinit xauth dbus-x11 kbd util-linux
		ttf-dejavu mesa-dri-gallium xf86-input-libinput xf86-input-evdev"
}

syslinux_gen_config() {
	[ -z "$syslinux_serial" ] || echo "SERIAL $syslinux_serial"
	echo "TIMEOUT ${syslinux_timeout:-10}"
	echo "PROMPT ${syslinux_prompt:-1}"
	echo "DEFAULT ${kernel_flavors%% *}"

	local _f _p _initrd
	for _f in $kernel_flavors; do
		_initrd="/boot/initramfs-$_f"
		for _p in $initrd_ucode; do
			_initrd="$_p,$_initrd"
		done
		cat <<-EOF

		LABEL $_f
			MENU LABEL Kyloos Linux (Xorg) $_f
			KERNEL /boot/vmlinuz-$_f
			INITRD $_initrd
			FDTDIR /boot/dtbs-$_f
			APPEND $initfs_cmdline $kernel_cmdline
		EOF
	done
}

grub_gen_config() {
	local _f _p _initrd
	echo "set timeout=1"
	for _f in $kernel_flavors; do
		_initrd="/boot/initramfs-$_f"
		for _p in $initrd_ucode; do
			_initrd="$_p $_initrd"
		done
		cat <<-EOF

		menuentry "Kyloos Linux (Xorg) $_f" {
			linux	/boot/vmlinuz-$_f $initfs_cmdline $kernel_cmdline
			initrd	$_initrd
		}
		EOF
	done
}
