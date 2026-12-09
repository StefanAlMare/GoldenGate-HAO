/* GG-C2 lab shim (CORE2): builds hao-runtime e0422273 against the macOS 26.5 SDK for a Tahoe-hosted probe.
 * Values copied from the MacOSX27.2 SDK headers; nothing else changes. Not for release builds. */
#pragma once
#ifndef __ASSEMBLER__
#include <fcntl.h>
#ifndef O_CLOFORK
#define O_CLOFORK 0x08000000 /* MacOSX27.2.sdk sys/fcntl.h:158 */
#endif
struct mach_header;
extern const struct mach_header *_dyld_get_dlopen_image_header(void *handle); /* MacOSX27.2.sdk mach-o/dyld.h:135, macOS 13+ */
#endif
