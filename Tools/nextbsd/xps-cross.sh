#!/bin/sh
# Tools/nextbsd/xps-cross.sh: run build-webkit.sh on a NextBSD amd64 machine
# to cross-build WebKit for another NextBSD arch, the way CI does, without
# GitHub: iterate here, then confirm in CI.
#
#   NEXTBSD_SDK=/root/wk/arm64/nextbsd-gnustep-sdk-arm64 T=arm64 \
#   BUILD=/root/wk/arm64/build Tools/nextbsd/xps-cross.sh configure|build N|...
#
# The SDK is nextbsd-gnustep's GNUstep SDK for that arch with
# nextbsd-webkit-support's artifact and XLibre's libepoxy staged in (as
# stage-inputs.sh does). The host's /System is its own (amd64) GNUstep, so
# the compilers are wrappers that point -I, -L and library paths under /System
# into the SDK's /System and then run the SDK's nextbsd-cc with the host's
# clang 19.
set -eu
: "${NEXTBSD_SDK:?}" "${T:?}" "${BUILD:?}"
here=$(cd "$(dirname "$0")" && pwd)
case "$T" in
    amd64) NEXTBSD_TARGET=x86_64-unknown-freebsd ;;
    arm64) NEXTBSD_TARGET=aarch64-unknown-freebsd ;;
    *) echo "T must be amd64 or arm64" >&2; exit 1 ;;
esac
w="$BUILD.cc"
mkdir -p "$w"
for n in clang clang++; do
    cat > "$w/$n" <<EOT
#!/bin/sh
s="$NEXTBSD_SDK"
n=\$#
for a do
    case \$a in
        -I/System/*|-L/System/*) a=\${a%%/System/*}\$s/System/\${a#*/System/} ;;
        /System/*) a=\$s\$a ;;
    esac
    set -- "\$@" "\$a"
done
shift "\$n"
exec "\$s/bin/$n" "\$@"
EOT
    chmod +x "$w/$n"
done
export NEXTBSD_SDK NEXTBSD_TARGET NEXTBSD_SYSROOT="$NEXTBSD_SDK"
export NEXTBSD_CLANG_BINDIR=/usr/bin NEXTBSD_CC_DIR="$w" NEXTBSD_ENV_READY=1
export PKG_CONFIG_LIBDIR="$NEXTBSD_SDK/usr/libdata/pkgconfig:$NEXTBSD_SDK/usr/X11/lib/pkgconfig"
export PKG_CONFIG_PATH="$NEXTBSD_SDK/System/Library/Libraries/pkgconfig"
export PATH="/usr/local/bin:$PATH:/System/Library/Tools"
# Host tools built into /usr/local (glib-compile-resources and the xmllint it
# runs) need /usr/local/lib, which NextBSD's run-time linker doesn't search
# yet. Only host programs run here; the target's libraries come from the SDK.
export LD_LIBRARY_PATH=/usr/local/lib
export SRC="${SRC:-$(cd "$here/../.." && pwd)}" T BUILD
exec "$here/build-webkit.sh" "$@"
