#!/usr/bin/env bash
# Memeriksa APK sebelum terbit: paket, nama berkas, dan sertifikat. Mencetak versinya bila cocok.
# APK dengan sertifikat lain tidak bisa dipasang di atas versi lama, jadi tidak boleh terbit.
set -euo pipefail
SIDIK=5405749890813ee5d5a8fc01af13257c28af8b02f242f8151984c10870d17adf
F=$1
INFO=$(aapt dump badging "$F" | sed -n '1p')
case "$INFO" in *"name='id.tragulus.refocus'"*) ;; *) echo "Paket bukan id.tragulus.refocus" >&2; exit 1;; esac
V=$(sed "s/.*versionName='\([^']*\)'.*/\1/" <<<"$INFO")
[ "$(basename "$F")" = "Refocus-$V.apk" ] || { echo "Nama berkas tidak cocok dengan versi $V" >&2; exit 1; }
CERT=$(apksigner verify --print-certs "$F" 2>/dev/null) || { echo "Tanda tangan tidak sah" >&2; exit 1; }
[ "$(sed -n 's/.*certificate SHA-256 digest: //p' <<<"$CERT" | sort -u)" = "$SIDIK" ] || { echo "Sertifikat bukan milik kunci Refocus" >&2; exit 1; }
echo "$V"
