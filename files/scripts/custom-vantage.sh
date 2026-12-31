#!/bin/sh
set -eu

[ "$#" -eq 1 ] || { printf 'Usage: sh custom-vantage.sh <luci-theme-vantage source directory>\n' >&2; exit 1; }
theme=$1
d="$theme/ucode/template/themes/vantage"
a="$theme/htdocs/luci-static/vantage"
h="$d/header.ut"
l="$d/sysauth.ut"

umask 022
work=$(mktemp -d "${TMPDIR:-/tmp}/vantage-custom.XXXXXX")
trap 'rm -rf "$work"' 0

body='<rect x="1" y="1" width="30" height="30" rx="7" class="vt-brand-tile"/><path d="M9.2 16.2a7.6 7.6 0 1 0 13.6 0" class="vt-brand-l"/><path d="M7.5 10.5q8.5-7 17 0M10.5 13.8q5.5-4.8 11 0M13.5 17q2.5-2.2 5 0" class="vt-brand-r"/><circle cx="16" cy="20.8" r="1.35" class="vt-brand-dot"/>'

for f in "$h" "$l"; do
    awk -v body="$body" '
        index($0, "class=\"vt-brand-tile\"") { sub(/>.*<\/svg>/, ">" body "</svg>") }
        { print }
    ' "$f" > "$work/${f##*/}"
done

cat > "$work/logo.svg" <<SVG
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
<style>
.vt-brand-tile{fill:#fff;stroke:#c1c7ce;stroke-width:1}
.vt-brand-l,.vt-brand-r{fill:none;stroke-width:1.8;stroke-linecap:round;stroke-linejoin:round}
.vt-brand-l{stroke:#14171a}.vt-brand-r{stroke:#1d4ed8}.vt-brand-dot{fill:#1d4ed8}
@media(prefers-color-scheme:dark){.vt-brand-tile{fill:#16181b;stroke:#353a41}.vt-brand-l{stroke:#e8eaed}.vt-brand-r{stroke:#93c5fd}.vt-brand-dot{fill:#93c5fd}}
</style>
$body
</svg>
SVG

[ "$(grep -Fc "$body" "$work/header.ut")" = 2 ]
[ "$(grep -Fc "$body" "$work/sysauth.ut")" = 1 ]

cp "$work/logo.svg" "$a/logo.svg"
cp "$work/header.ut" "$h"
cp "$work/sysauth.ut" "$l"
chmod 644 "$a/logo.svg" "$h" "$l"
printf '%s\n' 'Vantage source customized: ImmortalWrt logo and favicon.'
