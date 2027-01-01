#!/bin/sh -e

HOSTNAME="$1"
if [ -z "$HOSTNAME" ]; then
	echo "usage: $0 hostname" >&2
	exit 1
fi

scriptdir="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
html="$scriptdir/../index.html"
if [ ! -f "$html" ]; then
	echo "missing Kyloos page: $html" >&2
	exit 1
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

makefile() {
	owner="$1"
	perms="$2"
	filename="$3"
	cat > "$filename"
	chown "$owner" "$filename"
	chmod "$perms" "$filename"
}

rc_add() {
	mkdir -p "$tmp/etc/runlevels/$2"
	ln -sf "/etc/init.d/$1" "$tmp/etc/runlevels/$2/$1"
}

mkdir -p "$tmp/etc/apk" "$tmp/etc/network" "$tmp/etc/local.d" \
	"$tmp/etc/kyloos" "$tmp/etc/X11/xorg.conf.d" "$tmp/usr/local/bin" \
	"$tmp/usr/local/share/kyloos/vendor" \
	"$tmp/usr/local/share/kyloos/vendor/ace" \
	"$tmp/usr/local/share/licenses/kyloos"
makefile root:root 0644 "$tmp/etc/hostname" <<EOF
$HOSTNAME
EOF
makefile root:root 0644 "$tmp/etc/network/interfaces" <<'EOF'
auto lo
iface lo inet loopback
EOF
makefile root:root 0644 "$tmp/etc/apk/world" <<'EOF'
alpine-base
chromium
chromium-swiftshader
openbox
xorg-server
xinit
xauth
dbus-x11
kbd
util-linux
ttf-dejavu
mesa-dri-gallium
xf86-input-libinput
xf86-input-evdev
EOF
makefile root:root 0644 "$tmp/etc/X11/Xwrapper.config" <<'EOF'
allowed_users=console
needs_root_rights=yes
EOF
makefile root:root 0644 "$tmp/etc/X11/xorg.conf.d/99-kyloos-input.conf" <<'EOF'
Section "InputClass"
	Identifier "Kyloos keyboard"
	MatchIsKeyboard "on"
	MatchDevicePath "/dev/input/event*"
	Driver "evdev"
EndSection

Section "InputClass"
	Identifier "Kyloos pointer"
	MatchIsPointer "on"
	MatchDevicePath "/dev/input/event*"
	Driver "evdev"
EndSection
EOF

for dependency in three.min.js fengari-web.js; do
	if [ ! -s "$scriptdir/vendor/$dependency" ]; then
		echo "missing bundled browser dependency: $scriptdir/vendor/$dependency" >&2
		exit 1
	fi
	install -m 0644 "$scriptdir/vendor/$dependency" \
		"$tmp/usr/local/share/kyloos/vendor/$dependency"
done

for dependency in ace.js ext-language_tools.js mode-javascript.js \
	theme-monokai.js worker-javascript.js; do
	if [ ! -s "$scriptdir/vendor/ace/$dependency" ]; then
		echo "missing bundled Ace dependency: $scriptdir/vendor/ace/$dependency" >&2
		exit 1
	fi
	install -m 0644 "$scriptdir/vendor/ace/$dependency" \
		"$tmp/usr/local/share/kyloos/vendor/ace/$dependency"
done

if [ ! -s "$scriptdir/vendor/ace/LICENSE" ]; then
	echo "missing Ace license: $scriptdir/vendor/ace/LICENSE" >&2
	exit 1
fi
install -m 0644 "$scriptdir/vendor/ace/LICENSE" \
	"$tmp/usr/local/share/licenses/kyloos/ace.LICENSE"

for license in three.LICENSE fengari.LICENSE; do
	if [ ! -s "$scriptdir/vendor/$license" ]; then
		echo "missing browser dependency license: $scriptdir/vendor/$license" >&2
		exit 1
	fi
	install -m 0644 "$scriptdir/vendor/$license" \
		"$tmp/usr/local/share/licenses/kyloos/$license"
done

makefile root:root 0755 "$tmp/etc/local.d/kyloos.start" <<'EOF'
#!/bin/sh
set -eu
if ! id kyloos >/dev/null 2>&1; then
	adduser -D -h /home/kyloos -s /bin/ash kyloos
fi

for group in video input; do
	if ! id -Gn kyloos | grep -qw "$group"; then
		addgroup kyloos "$group"
	fi
done

install -d -o kyloos -g kyloos /home/kyloos/.config/openbox
install -m 0644 /etc/kyloos/openbox-autostart /home/kyloos/.config/openbox/autostart
chown -R kyloos:kyloos /home/kyloos

openvt -c 7 -f -s -- su -l kyloos -c 'startx /usr/local/bin/kyloos-session -- vt7' &
EOF
makefile root:root 0755 "$tmp/usr/local/bin/kyloos-session" <<'EOF'
#!/bin/sh
exec dbus-launch --exit-with-session openbox-session
EOF
makefile root:root 0644 "$tmp/etc/kyloos/openbox-autostart" <<'EOF'
/usr/local/bin/kyloos-browser &
EOF
makefile root:root 0755 "$tmp/usr/local/bin/kyloos-browser" <<'EOF'
#!/bin/sh
browser="$(command -v chromium-browser || command -v chromium)" || {
	echo "Chromium executable not found" >&2
	exit 1
}
exec "$browser" \
	--start-fullscreen \
	--no-first-run \
	--no-default-browser-check \
	--disable-background-networking \
	--host-resolver-rules='MAP * ~NOTFOUND' \
	--enable-webgl \
	--ignore-gpu-blocklist \
	--use-gl=angle \
	--use-angle=swiftshader \
	--enable-unsafe-swiftshader \
	--user-data-dir=/home/kyloos/.config/chromium \
	file:///usr/local/share/kyloos/index.html
EOF
awk '
	!added && index($0, "</head>") {
		print "<script src=\"file:///usr/local/share/kyloos/vendor/three.min.js\"></script>"
		print "<script src=\"file:///usr/local/share/kyloos/vendor/fengari-web.js\"></script>"
		added = 1
	}
	{ print }
	END {
		if (!added) {
			print "could not locate </head> in Kyloos HTML" > "/dev/stderr"
			exit 1
		}
	}
' "$html" > "$tmp/usr/local/share/kyloos/index.html"

rc_add devfs sysinit
rc_add dmesg sysinit
rc_add mdev sysinit
rc_add hwdrivers sysinit
rc_add modloop sysinit
rc_add hwclock boot
rc_add modules boot
rc_add sysctl boot
rc_add hostname boot
rc_add bootmisc boot
rc_add networking boot
rc_add syslog boot
rc_add dbus default
rc_add local default
rc_add mount-ro shutdown
rc_add killprocs shutdown
rc_add savecache shutdown

tar -c -C "$tmp" etc usr | gzip -9n > "$HOSTNAME.apkovl.tar.gz"
