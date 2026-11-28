#!/usr/bin/env bash
# =============================================================================
# Tools/nextbsd/stage-inputs.sh: the build inputs for build-webkit.sh
# =============================================================================
#
# Downloads the `continuous` artifacts WebKit builds against and unpacks them
# into $OUT/nextbsd-gnustep-sdk-$T (printed on stdout at the end):
#   1. nextbsd-gnustep's GNUstep SDK: a NextBSD sysroot (base, userland,
#      gnustep-support, displayserver-support, X and Mesa) with GNUstep in
#      /System, and its cross compiler wrappers;
#   2. nextbsd-webkit-support: GLib, libsoup, HarfBuzz, libwebp, libgcrypt,
#      libtasn1, GStreamer 1.28 and the rest, in /usr;
#   3. nextbsd-xlibre: libepoxy, in /usr/X11.
# All are build input only: nothing from them is in WebKit's install.
#
# Every file's time is then set to 2001-01-01, the same as the WebKit
# checkout's (see the workflow): the build directory carried from one job to
# the next is newer than all of its inputs, so ninja only builds what is left.
#
# Environment: T (amd64 | arm64), OUT (a new directory), GH_TOKEN.
# =============================================================================
set -euo pipefail
: "${T:?set T to amd64 or arm64}"
: "${OUT:?set OUT to a new directory}"

note() { echo "    - $*" >&2; }
fail() { echo "FAIL: $*" >&2; exit 1; }

SDK="$OUT/nextbsd-gnustep-sdk-$T"
[ ! -e "$SDK" ] || fail "$SDK already exists"
mkdir -p "$OUT/dl"

get() {
    local repo="$1" name="$2"
    gh release download continuous --repo "nextbsd/$repo" --pattern "$name" --dir "$OUT/dl" --clobber
    note "$repo: $name, $(gh release view continuous --repo "nextbsd/$repo" --json assets \
        --jq ".assets[] | select(.name == \"$name\") | .updated_at")"
}

get nextbsd-gnustep "nextbsd-gnustep-sdk-$T.tar.gz"
get nextbsd-webkit-support "nextbsd-webkit-support-$T.tar.gz"
get nextbsd-xlibre "nextbsd-xlibre-$T.tar.gz"

tar -C "$OUT" -xzf "$OUT/dl/nextbsd-gnustep-sdk-$T.tar.gz"
[ -f "$SDK/env.sh" ] || fail "the SDK tarball has no nextbsd-gnustep-sdk-$T/env.sh"
tar -C "$SDK" -xzf "$OUT/dl/nextbsd-webkit-support-$T.tar.gz"
# Only libepoxy from XLibre: its headers, library and .pc file.
tar -C "$SDK" -xzf "$OUT/dl/nextbsd-xlibre-$T.tar.gz" --wildcards \
    './usr/X11/include/epoxy/*' './usr/X11/lib/libepoxy.so*' './usr/X11/lib/pkgconfig/epoxy.pc'

# nextbsd-userland's libxml2 2.9.13 records LIBXML_VERSION as 209013 instead of
# 20913 (its CMake build's bug, fixed in upstream 2.9.14), so WebKit takes it
# for libxml2 2.12+ and uses the newer API. nextbsd-userland#700 fixes the
# header; until the SDK carries it, the build input gets the same correction.
xv="$SDK/usr/include/libxml2/libxml/xmlversion.h"
if grep -q '^#define LIBXML_VERSION 209013$' "$xv"; then
    sed -i 's/^#define LIBXML_VERSION 209013$/#define LIBXML_VERSION 20913/' "$xv"
    note "xmlversion.h: LIBXML_VERSION 209013 -> 20913 (nextbsd-userland#700)"
fi

rm -rf "$OUT/dl"
find "$SDK" -exec touch -h -d 2001-01-01T00:00:00Z {} +
note "staged $SDK"
echo "$SDK"
