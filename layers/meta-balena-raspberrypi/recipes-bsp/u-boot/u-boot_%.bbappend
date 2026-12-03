# u-boot for balenaOS RPi devices is OE-core's unmodified 2026.01 (wrynose)
# plus the balena resin environment from meta-balena's resin-u-boot.bbclass:
# resin_set_kernel_root (A/B root selection from resinOS_uEnv.txt,
# root=UUID=), the bootcount.env rollback counter and the balena_crc32
# command. The machine boot.cmd scripts run it; without it host OS updates
# cannot work (no root=UUID= means no /dev/disk/by-state/* links, so
# hostapp-update cannot find the inactive root).
#
# History: this bbappend used to pin u-boot 2021.10 for a 2022-era CM4 NVMe
# patch stack. That version hangs on CM4 boards with 2026-era EEPROMs, so
# the pin and its patches stay dropped. The balena integration needs none of
# the old rpi patches on 2026.01: the bbclass injects env_resin.h into
# env_default.h itself, and the boot counter lives in a FAT file.
inherit resin-u-boot
UBOOT_KCONFIG_SUPPORT = "1"

# Backport of meta-balena 6a63b1e ("classes/resin-u-boot: Fix the crc32
# command for Yocto 5.1 and U-Boot"), not in the meta-balena v8.0.14 we use:
# since Yocto 5.1 sources are unpacked into UNPACKDIR rather than WORKDIR,
# and u-boot 2022.07+ has no include/common.h (config.h is force-included and
# string.h is no longer pulled in implicitly).
BALENA_CHECK_CRC32_SRC = "${S}/cmd/balena_check_crc32.c"

do_inject_check_crc32_cmd() {
    if ${@bb.utils.contains('OS_OVERLAP_CHECK_ENABLED', '1', 'true', 'false', d)}; then
        cp ${UNPACKDIR}/balena_check_crc32.c ${BALENA_CHECK_CRC32_SRC}
        # upstream commit 09140113108 removes the cmd_tbl_t typedef
        if ! grep -q -r --exclude=balena_check_crc32.c "cmd_tbl_t" ${S}/cmd/ ; then
            sed -i 's/cmd_tbl_t/struct cmd_tbl/g' ${BALENA_CHECK_CRC32_SRC}
        fi
        # Older u-boot versions do not have env.h
        if [ ! -f ${S}/include/env.h ]; then
            sed -i 's/env.h/common.h/g' ${BALENA_CHECK_CRC32_SRC}
            if ! grep -q env_get "${S}/include/common.h"; then
                sed -i 's/env_get/getenv/g' "${BALENA_CHECK_CRC32_SRC}"
                sed -i 's/env_set/setenv/g' "${BALENA_CHECK_CRC32_SRC}"
            fi
        fi
        # Newer u-boot versions removed common.h and force-include config.h,
        # and string.h is no longer included implicitly
        if [ ! -f ${S}/include/common.h ]; then
            sed -i -e '/^#include <common.h>$/d' -e '/^#include <config.h>$/d' \
                -e 's/^#include <command.h>$/#include <command.h>\n#include <string.h>/' \
                ${BALENA_CHECK_CRC32_SRC}
        fi
        if ! grep -q "balena_check_crc32" ${S}/cmd/Makefile ; then
            cat >> ${S}/cmd/Makefile << EOF
ifndef CONFIG_SPL_BUILD
obj-y += balena_check_crc32.o
endif
EOF
        fi
    fi
}
