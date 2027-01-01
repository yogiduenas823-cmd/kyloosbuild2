#!/bin/sh -e

if [ "$#" -ne 2 ]; then
	echo "usage: $0 source.html offline.html" >&2
	exit 1
fi

source_html="$1"
offline_html="$2"
if [ ! -f "$source_html" ]; then
	echo "missing source HTML: $source_html" >&2
	exit 1
fi
if [ "$source_html" = "$offline_html" ]; then
	echo "source and offline HTML paths must be different" >&2
	exit 1
fi

ace_cdn='https://cdn.jsdelivr.net/npm/ace-builds@1.32.3/src-min-noconflict/'
cloudlink_server_list='https%3A%2F%2Fraw.githubusercontent.com%2FMikeDev101%2Fcloudlink%2Fmaster%2Fserverlist.json'
ace_local='file:///usr/local/share/kyloos/vendor/ace/'
local_server_list='data%3Aapplication%2Fjson%2C%257B%257D'

if ! grep -Fq "$ace_cdn" "$source_html"; then
	echo "could not locate the pinned Ace CDN URL in source HTML" >&2
	exit 1
fi
if ! grep -Fq "$cloudlink_server_list" "$source_html"; then
	echo "could not locate the embedded CloudLink server-list URL in source HTML" >&2
	exit 1
fi

sed \
	-e "s|$ace_cdn|$ace_local|g" \
	-e "s|$cloudlink_server_list|$local_server_list|g" \
	"$source_html" > "$offline_html"

if grep -Fq "$ace_cdn" "$offline_html" ||
	grep -Fq "$cloudlink_server_list" "$offline_html"; then
	echo "offline HTML conversion left a known external dependency" >&2
	exit 1
fi
