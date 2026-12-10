# [CORE2] P2.2 · NTFS: Portfile, variante, hash-uri · GG-C2-51 doar-citire, 10.12.2026 15:39 (raport sha256 fd107bc733f055905e211d7f3629176626880e9e7d9b5103df0e816a4481286b)

## Rezultat
- MacPorts 2.12.7. Instalate:
  - **ntfs-3g @2026.11.30_0 (activ**, instalat 10.12 04:07);
  - ntfs-3g @2026.9.28_0 (inactiv, 09.12 21:48);
  - macfuse @5.5.0_0 (activ).
- ntfs-3g a fost actualizat de Alex (upgrade-urile MacPorts sunt ale lui). Versiunea 2026.9.28_0 din mandat a rămas instalată, dar e inactivă.
- Variante cerute: **niciuna** (`requested_variants=''`), `archs='x86_64'`. Variante disponibile în Portfile: `extra_progs`, `fs_link`.
- Dependențe de bibliotecă: macfuse, ossp-uuid, gettext-runtime. Dependență de construire: pkgconfig.
- Sursa (Portfile): checksums rmd160 369f4654f4607a1caffadda0a0b4b467c25dc0a3 \  sha256 ef7162b8a94dc1a718d6e1e035345ae5ab96e8fa662b08ffccf06dd46baded43 \  size 1351629 

## Hash-urile fișierelor instalate
- 51e5554319812a312c2c5e99cc97b8f6d9f5a224d1798a4af4ec329362f09e33  /opt/local/bin/ntfs-3g
- b77cb7df5d7ff19337a564e4440612578e8df1cacb171fec63910f4cf3652842  /opt/local/lib/libntfs-3g.92.dylib
- b77cb7df5d7ff19337a564e4440612578e8df1cacb171fec63910f4cf3652842  /opt/local/lib/libntfs-3g.dylib
- Portfile din registru: Portfile sha256=0030c20dcbecd1594a144bed548d2a388f3c8c9c24de90eafa273007cd105339

## Portfile-ul activ (registrul MacPorts, integral)
```tcl
# -*- coding: utf-8; mode: tcl; tab-width: 4; indent-tabs-mode: nil; c-basic-offset: 4 -*- vim:fenc=utf-8:ft=tcl:et:sw=4:ts=4:sts=4

PortSystem          1.0
PortGroup           fuse 1.0
PortGroup           github 1.0

github.setup        tuxera ntfs-3g 2026.11.30
github.tarball_from archive
revision            0
categories          fuse
maintainers         nomaintainer
license             GPL-2+ LGPL-2
description         Safe read/write NTFS driver for FUSE
long_description    The NTFS-3G driver is an open source, freely available \
                    NTFS driver for FUSE with read and write support. It \
                    provides safe and fast handling of the Windows XP, Windows \
                    Server 2003, Windows 2000 and Windows Vista file systems. \
                    Most POSIX file system operations are supported, with the \
                    exception of full file ownership and access right support. \
                    Also included are ntfsprogs, a set of utilities to create \
                    and manipulate NTFS file systems.

homepage            https://www.tuxera.com/company/open-source/
distname            ntfs-3g_ntfsprogs-${version}
extract.suffix      .tgz

master_sites        https://tuxera.com/opensource/ \
                    https://fossies.org/linux/misc/

checksums           rmd160  369f4654f4607a1caffadda0a0b4b467c25dc0a3 \
                    sha256  ef7162b8a94dc1a718d6e1e035345ae5ab96e8fa662b08ffccf06dd46baded43 \
                    size    1351629

depends_lib-append  port:ossp-uuid

# Use default PKG_CONFIG_PATH to avoid picking up a FUSE installation
# in /usr/local (see #30537)
post-patch {
    reinplace "s|export PKG_CONFIG_PATH=\.*||g" ${worksrcpath}/configure
}

# do not try to use this function in macOS 10.13 to avoid compilation error
# (older versions don't have this function)
if {${os.platform} eq "darwin" && ${os.major} <= 17} {
    configure.env   ac_cv_func_utimensat=no
}
configure.args-append \
                    --exec-prefix=${prefix} \
                    --with-fuse=external \
                    --with-uuid \
                    --enable-posix-acls \
                    --enable-xattr-mappings \
                    --disable-silent-rules
# enabling fuse3 requires a source patch that disables some macOS metadata support
# keep fuse2 for now
configure.args-append \
                    --disable-fuse3

configure.cflags-append \
                    -D_FILE_OFFSET_BITS=64

platform darwin {
    depends_lib-append \
                    port:gettext-runtime
    configure.ldflags-append \
                    -framework CoreFoundation \
                    -lintl
}

pre-destroot {
    file mkdir ${destroot}/sbin
}

variant extra_progs description {Install extra ntfsprog tools} {
    depends_lib-append \
                    port:libgcrypt \
                    port:gnutls \
                    port:libgpg-error

    configure.args-append \
                    --enable-extras \
                    --enable-quarantined \
                    --enable-crypto
}

variant fs_link description "Link ${name} to a .fs bundle in /Library/Filesystems" {
    post-destroot {
        foreach driver_name [list ${name} low${name}] {
            set dir /Library/Filesystems/${driver_name}.fs/Contents/Resources
            xinstall -d ${destroot}${dir}
            ln -s ${prefix}/bin/${driver_name} ${destroot}${dir}/mount_${driver_name}
        }
    }

    destroot.violate_mtree \
                        yes

    notes-append "
        With +fs_link, you may use \'mount -t ${name}\' and use ${name} in /etc/fstab.
    "
}

notes "
    To make this port work in the Finder, see this link: <https://trac.macports.org/wiki/howto/Ntfs3gFinder>
    Note: Method described here may not work for modern macOS
"
```

## Fișiere instalate (port contents, primele 60)
```
  /opt/local/bin/lowntfs-3g
  /opt/local/bin/ntfs-3g
  /opt/local/bin/ntfs-3g.probe
  /opt/local/bin/ntfscat
  /opt/local/bin/ntfscluster
  /opt/local/bin/ntfscmp
  /opt/local/bin/ntfsfix
  /opt/local/bin/ntfsinfo
  /opt/local/bin/ntfsls
  /opt/local/include/ntfs-3g/acls.h
  /opt/local/include/ntfs-3g/attrib.h
  /opt/local/include/ntfs-3g/attrlist.h
  /opt/local/include/ntfs-3g/bitmap.h
  /opt/local/include/ntfs-3g/bootsect.h
  /opt/local/include/ntfs-3g/cache.h
  /opt/local/include/ntfs-3g/collate.h
  /opt/local/include/ntfs-3g/compat.h
  /opt/local/include/ntfs-3g/compress.h
  /opt/local/include/ntfs-3g/debug.h
  /opt/local/include/ntfs-3g/device.h
  /opt/local/include/ntfs-3g/device_io.h
  /opt/local/include/ntfs-3g/dir.h
  /opt/local/include/ntfs-3g/ea.h
  /opt/local/include/ntfs-3g/efs.h
  /opt/local/include/ntfs-3g/endians.h
  /opt/local/include/ntfs-3g/index.h
  /opt/local/include/ntfs-3g/inode.h
  /opt/local/include/ntfs-3g/ioctl.h
  /opt/local/include/ntfs-3g/layout.h
  /opt/local/include/ntfs-3g/lcnalloc.h
  /opt/local/include/ntfs-3g/logfile.h
  /opt/local/include/ntfs-3g/logging.h
  /opt/local/include/ntfs-3g/mft.h
  /opt/local/include/ntfs-3g/misc.h
  /opt/local/include/ntfs-3g/mst.h
  /opt/local/include/ntfs-3g/ntfstime.h
  /opt/local/include/ntfs-3g/object_id.h
  /opt/local/include/ntfs-3g/param.h
  /opt/local/include/ntfs-3g/plugin.h
  /opt/local/include/ntfs-3g/realpath.h
  /opt/local/include/ntfs-3g/reparse.h
  /opt/local/include/ntfs-3g/runlist.h
  /opt/local/include/ntfs-3g/security.h
  /opt/local/include/ntfs-3g/support.h
  /opt/local/include/ntfs-3g/types.h
  /opt/local/include/ntfs-3g/unistr.h
  /opt/local/include/ntfs-3g/volume.h
  /opt/local/include/ntfs-3g/xattrs.h
  /opt/local/lib/libntfs-3g.92.dylib
  /opt/local/lib/libntfs-3g.a
  /opt/local/lib/libntfs-3g.dylib
  /opt/local/lib/pkgconfig/libntfs-3g.pc
  /opt/local/sbin/mkntfs
  /opt/local/sbin/ntfsclone
  /opt/local/sbin/ntfscp
  /opt/local/sbin/ntfslabel
  /opt/local/sbin/ntfsresize
  /opt/local/sbin/ntfsundelete
  /opt/local/share/doc/ntfs-3g/README
  /opt/local/share/man/man8/mkntfs.8.gz
```
