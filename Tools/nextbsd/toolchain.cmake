# Tools/nextbsd/toolchain.cmake: CMake cross toolchain for building WebKit
# (WPE with the GNUstep API) for NextBSD on a Linux build host.
#
# Expects the environment Tools/nextbsd/build-webkit.sh sets up by sourcing
# the NextBSD GNUstep SDK's env.sh:
#   NEXTBSD_SDK     the SDK: a NextBSD sysroot with GNUstep in /System, plus
#                   nextbsd-webkit-support's libraries staged into its /usr
#   NEXTBSD_TARGET  the clang target (x86_64-unknown-freebsd or
#                   aarch64-unknown-freebsd)
#
# The compilers are the SDK's clang and clang++ (bin/nextbsd-cc), which run
# the toolchain image's clang 19 for NextBSD with the SDK as the sysroot and
# point the native paths GNUstep's gnustep-config prints into it. Objective-C
# and Objective-C++ (the GNUstep API layer) use the same drivers.
#
# CMAKE_SYSTEM_NAME is FreeBSD: NextBSD's base is FreeBSD's libc and ABI, so
# the FreeBSD code paths are the right ones (OS(FREEBSD) in WTF).

set(CMAKE_SYSTEM_NAME FreeBSD)
if ("$ENV{NEXTBSD_TARGET}" MATCHES "^aarch64")
    set(CMAKE_SYSTEM_PROCESSOR aarch64)
else ()
    set(CMAKE_SYSTEM_PROCESSOR x86_64)
endif ()

set(_sdk "$ENV{NEXTBSD_SDK}")
if (NOT _sdk)
    message(FATAL_ERROR "NEXTBSD_SDK is not set; run through Tools/nextbsd/build-webkit.sh")
endif ()

# NEXTBSD_CC_DIR overrides where clang and clang++ come from: a NextBSD
# build host (Tools/nextbsd/xps-cross.sh) has its own /System, so it puts
# wrappers there that also point /System into the SDK.
if (DEFINED ENV{NEXTBSD_CC_DIR})
    set(_ccdir "$ENV{NEXTBSD_CC_DIR}")
else ()
    set(_ccdir "${_sdk}/bin")
endif ()
set(CMAKE_C_COMPILER      "${_ccdir}/clang")
set(CMAKE_CXX_COMPILER    "${_ccdir}/clang++")
set(CMAKE_OBJC_COMPILER   "${_ccdir}/clang")
set(CMAKE_OBJCXX_COMPILER "${_ccdir}/clang++")
set(CMAKE_AR      "${_sdk}/bin/ar"      CACHE FILEPATH "")
set(CMAKE_RANLIB  "${_sdk}/bin/ranlib"  CACHE FILEPATH "")
set(CMAKE_NM      "${_sdk}/bin/nm"      CACHE FILEPATH "")
set(CMAKE_STRIP   "${_sdk}/bin/strip"   CACHE FILEPATH "")
set(CMAKE_OBJCOPY "${_sdk}/bin/objcopy" CACHE FILEPATH "")
set(CMAKE_READELF "${_sdk}/bin/readelf" CACHE FILEPATH "")

set(CMAKE_SYSROOT        "${_sdk}")
set(CMAKE_FIND_ROOT_PATH "${_sdk}")

# Programs from the build host; libraries, headers and packages only from
# the SDK.
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
