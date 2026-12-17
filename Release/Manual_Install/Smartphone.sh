#!/bin/sh

# ============================================================
# Smartphone.sh  -  MHI2 (NVIDIA/H) and MHI2Q (QC) in one script
#                  persistent overlay tree + procnto links (ln -sP)
#
# The pack (tar / tar.gz, paths mirroring the live system) is unpacked
# ONCE, at install or when the pack changes, into /mnt/ota/altscreen/root,
# together with copies of the stock binaries our wrappers start. At boot
# "start" only creates the links: no unpacking, no copying, no scans.
#
#   mnt/app/eso/lib/libcpproxy.so -> /mnt/ota/altscreen/root/mnt/app/eso/lib/libcpproxy.so
#
# Everything lives in this one tree - also the wireless CarPlay part
# (mnt/ota/wcp/...). Those files are linked FILE BY FILE, so /mnt/ota/wcp stays
# a real directory for what is not code: the receiver identity (pair/),
# wcp.conf, the markers and logs. prepare creates the real directories, and
# removes old real copies there that the pack now provides (one copy only).
# mnt/ota/wcp/pair and mnt/ota/altscreen are never taken from a pack.
# A second pack /mnt/ota/app/wcp.tar.gz (SF_PACK2) is used as well if it
# exists - one pack holding everything works just the same.
#
# The platform is detected at run time: NVIDIA units have mm-ipod
# (/mnt/app/armle/usr/sbin/mm-ipod), QC units do not. On NVIDIA mm-ipod
# is also saved and shadowed by the RGI-H shim (part of RGI: the CarPlay
# route guidance hook runs in mm-ipod there). SF_PLATFORM=NV or QC
# overrides the detection.
#
# Usage:
#
#   Smartphone.sh prepare     unpack the pack to /mnt/ota/altscreen/root and save
#                        the stock binaries there (done by install, and by start
#                        when the pack changed since the tree was prepared)
#   Smartphone.sh start       link the prepared tree over flash, start the RGI
#                        renderer supervisor, the wireless CarPlay daemons and
#                        aawd (wireless Android Auto)
#   Smartphone.sh stop        stop renderer, supervisor, wireless CarPlay daemons
#                        and aawd, remove the links (the prepared tree stays)
#   Smartphone.sh check       links, files, firewall, processes (read-only)
#   Smartphone.sh checkfw     firewall only (read-only)
#   Smartphone.sh fixfw       pf files (persistent): tcp 6031 on carplay0, and the
#                        CarPlay ports + Android Auto's tcp 5288 on uap0 (wireless
#                        CarPlay / Android Auto on QC)
#   Smartphone.sh install     prepare + boot hook: servicemgrmibhigh runs "Smartphone.sh start" first
#   Smartphone.sh uninstall   put the stock servicemgrmibhigh back (tree stays: purge removes it)
#   Smartphone.sh purge       remove /mnt/ota/altscreen (only while the overlay is not active)
#   Smartphone.sh restorefw   put the stock pf files back
#   Smartphone.sh fixusb      no MTP driver for Android phones (0x18d1) in usblauncher.lua,
#                            so Android Auto connects at cold boot (persistent)
#   Smartphone.sh restoreusb  remove that again (stock usblauncher.lua)
#   Smartphone.sh patchwifi   patched Wi-Fi driver from the pack (mnt/ota/wcp/drv/) over
#                            the stock one, stock copy kept in .../lib/dll/stock/ (reboot)
#   Smartphone.sh restorewifi stock Wi-Fi driver back (reboot)
#   Smartphone.sh patchdeva   (QC, the spa part) the patched audio driver deva-ctrl-qc.so from
#                            the pack (mnt/ota/wcp/spa/) over the stock one, stock copy kept in
#                            .../lib/dll/stock/ - only on a car with the external amplifier
#                            (RCC E2P 0xFC = 02, read again) (reboot)
#   Smartphone.sh restoredeva stock audio driver back (reboot)
#   Smartphone.sh patchdm     (QC, v5.7 W6) the touch cursor: libdm_modMain.so with LuKa's blend
#                            fix, made on the unit by sfpatch, stock copy in .../lib/stock/ (reboot);
#                            5.7 #115: install runs it too (with the ring program in the pack)
#   Smartphone.sh restoredm   stock display manager library back (reboot)
#   Smartphone.sh cursortest  (NVIDIA, v5.7 N2a; QC, 5.7 #105) the touch cursor's ring by hand: demo | at X Y |
#                            ink (5.7 #98) | write TEXT (QC, 5.7 #106: TEXT in handwriting ink) [seconds],
#                            sent to the ring daemon (cursor_ring_sup.sh keeps it);
#                            needs "cursor_ring" listed by start - NVIDIA (3346, A3 5.7 #110): the switch
#                            /mnt/ota/app/cursor_ring (5.7 #114: install sets it; the HMI makes displayable 97); QC: the cursor part
#                            (patchdm) and no /mnt/ota/app/cursor_ring_off (the program makes displayable 97)
#   Smartphone.sh spaamp      read the amplifier coding again (install does it) - the spa part
#   install / uninstall also run fixfw + fixusb + patchwifi + the spa part's driver step /
#   restorefw + restoreusb + restorewifi + restoredeva.
#   Smartphone.sh flags [dir]  control files from a "flags" folder into /mnt/ota/app;
#                            install does this first (folder next to this script, or
#                            /fs/sda0/flags, /fs/usb0/flags, ...)
#
# ALL control files (markers, settings, tuning values) are in /mnt/ota/app;
# "check" lists the ones that are set, with what each is for (CONTROL_FILES).
#
# Every path in the prepared list is shadowed with "ln -sP" (procnto
# namespace, RAM only). Flash is never written at boot: a reboot without
# the hook (or with the off switch) always gives stock back. /mnt/ota is
# written only by prepare (install, or a newer pack).
#
# Stock binaries the wrappers start are copied into the tree ONCE (cp -p, at
# install or with a new pack - an unchanged copy is reused) and linked as
# /mnt/app/eso/bin/apps/stock/<name>: same file name, so the running process
# keeps its stock name for pidin / slay / scripts (dio_manager, gal, btstack,
# smartphone_integrator).
# If the firmware brings a newer stock file than the copy, start copies it
# again before linking - the saved stock can never be a wrong version.
#
# Preload layout: libairplay and gal stay STOCK.
#   dio_manager  wrapper -> LD_PRELOAD libcpproxy.so (QC: + librgi_hook.so,
#                libwcpstart.so), execs stock/dio_manager
#   gal          wrapper -> LD_PRELOAD libaaproxy.so (AltScreen) and/or
#                libaawusb.so (wireless Android Auto), execs stock/gal
#   btstack      wrapper -> LD_PRELOAD libbthook.so (wireless CarPlay and the
#                Android Auto Bluetooth channel), execs stock/btstack; starts the
#                wireless CarPlay daemons
#   smartphone_integrator  wrapper (wireless Android Auto) -> USB_HOST_LIB_PATH
#                libaawusb.so + LD_PRELOAD libaawmcc.so, execs
#                stock/smartphone_integrator
#   mm-ipod      (NVIDIA only) RGI-H shim -> librgi_hook.so, execs mm-ipod.orig
# Merged hook pack ("create_tar.bat hook"): ONE image per process instead of those
# libraries, in /mnt/app/eso/lib:
#   QC (mhi2q_hook)      libmhi2q_dio.so (rgi, cpproxy, wcprx), libmhi2q_gal.so (aaproxy,
#                        aawusb), libmhi2q_si.so (aawusb, aawmcc), libmhi2q_bt.so (bthook)
#   NVIDIA (mhi2_hook)   libmhi2_ipod.so (rgi - mm-ipod), libmhi2_dio.so (cpproxy, wcprx),
#                        libmhi2_gal.so, libmhi2_si.so, libmhi2_bt.so (as on QC)
# The same wrappers use an image whenever it is there (HOOK_MODULES = the modules of the
# active parts), the separate libraries otherwise or with /mnt/ota/app/hook_legacy.
# A hook pack is complete: a second pack (SF_PACK2) is not used.
# Each wrapper must carry one of the MOD_TAGS texts, so it is never taken
# as stock. A wrapper is linked only if the pack holds it.
#
# Directory links (/mnt/app/eso/hmi/lib) REPLACE the stock directory,
# they do not merge: prepare checks that the pack holds its complete
# content and leaves an incomplete directory out (SF_FORCE=1 links anyway).
#
# start runs before the linked services launch (boot hook).
#
# start and stop run only when the MMI is in normal mode
# (/dev/ooc/startup = "normal"); in software-download mode ("swdl")
# they do nothing. install/uninstall/check/firewall always work.
#
# Overrides (environment):
#   SF_PACK          tar(.gz) to unpack            (default /mnt/ota/app/<name>.tar.gz)
#   SF_PACK2         optional second pack          (default /mnt/ota/app/wcp.tar.gz)
#   SF_BASE          prepared tree                 (default /mnt/ota/altscreen)
#   SF_DISABLE       off switch: if this file exists, the boot hook does
#                    not run start and start does nothing
#                                                  (default /mnt/ota/app/.sf_disable)
#                    An "sf_disable" file on SD/USB creates it at boot.
#   SF_FORCE         1 = link incomplete directories anyway (at prepare)
#   SF_MARKER        written when start finishes (default /tmp/SmartphoneStarted;
#                    before v5.6 /tmp/AltScreenStarted - install moves lsd.sh over)
#   SF_SCRIPT        script the boot hook runs; install copies this
#                    script there        (default /mnt/ota/app/<name>.sh)
#
# <name> (v5.6) is this script's own file name without ".sh": run as Smartphone.sh it takes
# /mnt/ota/app/Smartphone.tar.gz, install copies it to /mnt/ota/app/Smartphone.sh and the boot
# hook (servicemgrmibhigh) calls that one. Run under its old name AltScreen.sh (any case) it takes
# AltScreen.tar.gz and /mnt/ota/app/AltScreen.sh as before; under no usable name (sh, ksh, odd
# characters) it is Smartphone.
#   SF_PLATFORM      NV or QC: skip the mm-ipod detection
#   SF_IGNORE_MODE   1 = run start/stop whatever /dev/ooc/startup says
#   SF_LSD_WAIT      lsd.sh waitfor timeout in s (default 20)
#   SF_RENDER        0 = do not start the RGI renderer supervisor on start
#   SF_RENDER_DELAY  first renderer start after N s (default 30)
#   SF_CRING_DELAY   first start of the touch cursor ring daemon (NVIDIA) after N s (default 3)
#   SF_WCP           0 = do not start the wireless CarPlay daemons on start
#                    (also /mnt/ota/app/wcp_noboot)
#   SF_AAW           0 = do not start aawd (wireless Android Auto) on start
# ============================================================

PATH=/proc/boot:/bin:/usr/bin:/usr/sbin:/sbin:/mnt/app/armle/bin:/mnt/app/armle/sbin:/mnt/app/armle/usr/bin:/mnt/app/armle/usr/sbin
SNAME=${0##*/}                        # this script's name without .sh (v5.6): its pack and its copy
SNAME=${SNAME%.sh}
case "$SNAME" in
    [Aa][Ll][Tt][Ss][Cc][Rr][Ee][Ee][Nn]) SNAME=AltScreen ;;          # the old name: as before
    ""|sh|ksh|-*|*[!A-Za-z0-9_-]*) SNAME=Smartphone ;;
esac
PACK="${SF_PACK:-/mnt/ota/app/$SNAME.tar.gz}"
PACK2="${SF_PACK2:-/mnt/ota/app/wcp.tar.gz}"
BASE="${SF_BASE:-/mnt/ota/altscreen}"
ROOT="$BASE/root"                     # prepared tree: mod files + stock copies at live paths
# Tools MHI2 H does not have, or has only as a broken link ("tr: cannot execute"): the NVIDIA
# packs bring QNX 6.5 armle copies (cksum, cmp, strings, tr -> mnt/ota/wcp/bin, libc.so.3 only);
# the prepared tree's copies come first in PATH (before the first prepare the directory is
# simply not there yet). QC packs carry none.
TOOLS="$ROOT/mnt/ota/wcp/bin"
PATH="$TOOLS:$PATH"
RD="$ROOT"                            # link target root (is_our_link, check)
OLD_RD=/ramdisk                       # older versions linked from here (stop still removes those)
LINKSF="$BASE/links.txt"              # live paths start links, one per line (made by prepare)
ORIGF="$BASE/orig.txt"                # "<saved path> <source path>" of the stock copies
PREPF="$BASE/prepared.txt"            # what was prepared, from which pack
PLOG="$BASE/prepare.log"              # prepare output (tar list, errors)
# runtime state, in RAM like the links themselves. Flat files: /tmp is
# /dev/shmem on these units and has no directories (mkdir: Function not
# implemented)
STATE=/tmp/.sf_state                  # the links start made, one per line
LOG=/tmp/.sf_start.log                # ln errors of the last start
DISABLE="${SF_DISABLE:-/mnt/ota/app/.sf_disable}"
MARKER="${SF_MARKER:-/tmp/SmartphoneStarted}"  # lsd.sh waits for this
OLD_MARKER=/tmp/AltScreenStarted               # the marker before v5.6: its lsd.sh line goes at install
WCP_BOOT=/mnt/ota/wcp/wcp-boot.sh
AAW_BOOT=/mnt/ota/wcp/aaw-boot.sh
SELF="$0"                       # this script (the crash watch runs as "$SELF crashwatch")

# Platform: NVIDIA (MHI2, H) has mm-ipod, QC (MHI2Q) has none.
MMIPOD=/mnt/app/armle/usr/sbin/mm-ipod
case "${SF_PLATFORM:-}" in
    NV|nv|H|h) PLAT=NV ;;
    QC|qc|Q|q) PLAT=QC ;;
    *)         if [ -e "$MMIPOD" ] || [ -L "$MMIPOD" ]; then PLAT=NV; else PLAT=QC; fi ;;
esac
if [ "$PLAT" = NV ]; then
    PLAT_NAME="MHI2 (NVIDIA)"
    PLAT_FILES="$MMIPOD"
    PLAT_ORIG="$MMIPOD:$MMIPOD.orig"
else
    PLAT_NAME="MHI2Q (QC)"
    PLAT_FILES=""
    PLAT_ORIG=""
fi
# Merged hook images of this platform: IMG_P<image>.so in /mnt/app/eso/lib, the build tag
# IMG_TAG ("strings <image> | grep <tag>"), IMG_MAIN = the image in every hook pack (the one
# with module rgi), IMG_LIST = image:modules to look for
if [ "$PLAT" = NV ]; then
    IMG_P=/mnt/app/eso/lib/libmhi2_; IMG_TAG=MHI2_HOOK; IMG_HOOK=mhi2_hook; IMG_RGI=ipod
    IMG_LIST='ipod:rgi dio:cpproxy,wcprx gal:aaproxy,aawusb si:aawusb,aawmcc bt:bthook'
else
    IMG_P=/mnt/app/eso/lib/libmhi2q_; IMG_TAG=MHI2Q_HOOK; IMG_HOOK=mhi2q_hook; IMG_RGI=dio
    IMG_LIST='dio:rgi,cpproxy,wcprx gal:aaproxy,aawusb si:aawusb,aawmcc bt:bthook'
fi
IMG_MAIN=${IMG_P}$IMG_RGI.so

# Paths shadowed by the pack (files or whole directories); those not in
# the pack are left alone. A new file in the pack is only linked once its
# path is listed here (e.g. start-ap.sh: the access point - HT20, channel 6,
# Apple element - called by connectionmanager ~9 s after boot, flash keeps
# the stock script).
LINKS="
$PLAT_FILES
/mnt/app/eso/bin/apps/dio_manager
/mnt/app/eso/bin/apps/gal
/mnt/app/eso/bin/apps/btstack
/mnt/app/eso/bin/apps/smartphone_integrator
/mnt/app/eso/bin/vidaa
/mnt/app/eso/bin/vidcp
/mnt/app/eso/lib/libaaproxy.so
/mnt/app/eso/lib/libcpproxy.so
/mnt/app/eso/lib/libaawusb.so
/mnt/app/eso/lib/libaawmcc.so
/mnt/app/eso/lib/libmhi2q_dio.so
/mnt/app/eso/lib/libmhi2q_gal.so
/mnt/app/eso/lib/libmhi2q_si.so
/mnt/app/eso/lib/libmhi2q_bt.so
/mnt/app/eso/lib/libmhi2_ipod.so
/mnt/app/eso/lib/libmhi2_dio.so
/mnt/app/eso/lib/libmhi2_gal.so
/mnt/app/eso/lib/libmhi2_si.so
/mnt/app/eso/lib/libmhi2_bt.so
/mnt/app/eso/lib/libmhi2q_spa.so
/mnt/app/eso/bin/apps/dio_manager_spa.sh
/mnt/app/eso/hmi/lib
/mnt/app/eso/hmi/lsd/jars/RGI.jar
/mnt/app/eso/hmi/lsd/jars/AltScreen.jar
/mnt/app/eso/hmi/lsd/jars/WCP.jar
/mnt/app/eso/hmi/lsd/jars/Touch.jar
/mnt/app/eso/hmi/lsd/hmi_startup.json
/mnt/app/eso/telephone/start-ap.sh
${SF_DIO_JSON:-/etc/eso/production/dio_manager.json}
"

# Four mod parts, in two packs (both may be installed):
#   AltScreen  phone map / video in the cluster: libcpproxy, vidcp, libaaproxy, vidaa
#   RGI        route guidance over the cluster map: librgi_hook, maneuver_render + the
#              /mnt/app/eso/hmi/lib files, RGI.jar, AltScreen.jar (the HMI patches)
#   wireless   libbthook (btstack), receiver hook, daemons, start-ap.sh, WCP.jar
#   aaw        wireless Android Auto: libaawusb (the virtual phone), libaawmcc, the
#              smartphone_integrator wrapper, aawd + aaw-boot.sh (in /mnt/ota/wcp).
#              It uses the wireless part's libbthook (Android Auto Bluetooth channel)
#              and access point.
#   spa        (QC, 5092; v5.7 U4) surround for CarPlay media: libmhi2q_spa.so and
#              dio_manager_spa.sh (the dio_manager wrapper sources it: the image after the
#              hook image) + mnt/ota/wcp/spa/ (the patched deva-ctrl-qc.so, the UpMix mask
#              net). Linked - and "spa" in /tmp/.sf_features - only on a car that has it
#              ready: the external amplifier (read at install into $BASE/spa_amp) and the
#              patched deva-ctrl-qc.so on flash (install writes it there; reboot).
#              /mnt/ota/app/spa_off and the UpMix level files are read by the wrapper and
#              the image themselves (next connection / live).
#   Smartphone.tar.gz = AltScreen + RGI      wcp.tar.gz = RGI + wireless + aaw
#   hook pack (one Smartphone.tar.gz): wired (= RGI) + any of AltScreen, wcp, aaw
# A linked path belongs to a part by where it is (any pack layout works the same).
# Shared: the dio_manager and gal wrappers (they preload per active part), the dio and
# gal images, the stock copies, the HMI startup file.
# wifi (linked while wireless CarPlay OR wireless Android Auto is on): the btstack
# wrapper, libmhi2q_bt.so / libmhi2_bt.so, start-ap.sh (access point), WCP.jar (Wi-Fi on, hotspot note),
# the Wi-Fi driver - so a hook pack with aaw and without wcp has its Bluetooth channel
# and access point. (A separate libbthook.so stays wcp: it carries the iAP2 channel.)
# /mnt/ota/app/altscreen_off, rgi_off, wcp_off or aaw_off leaves that part's paths
# unlinked (stock); start writes "v3 <active parts>" to /tmp/.sf_features for the
# wrappers and the HMI (no Smartphone Cluster without the AltScreen part).
# Sets _FT: altscreen | rgi | rgilib (RGI's files, librgi_hook also used by
# wireless CarPlay: linked while RGI or wireless is on) | hmi (AltScreen.jar:
# linked while AltScreen or RGI is on) | wcp | aaw | wifi | shared | mfi (QC: the local MFi
# files: identity, shim, dio_manager.json - linked only while /mnt/ota/app/mfi_local exists;
# on NVIDIA the identity and the shim are wcp files, as before) | spa (the add-in: linked
# only while the car has it ready, spa_ready).
FEATURES=/tmp/.sf_features
feature_of()
{
    case "$1" in
        /mnt/ota/wcp/aawd|/mnt/ota/wcp/aaw-boot.sh|/mnt/app/eso/bin/apps/smartphone_integrator|/mnt/app/eso/lib/libaawusb.so|/mnt/app/eso/lib/libaawmcc.so|/mnt/app/eso/lib/libmhi2q_si.so|/mnt/app/eso/lib/libmhi2_si.so)
            _FT=aaw ;;
        /mnt/ota/wcp/mfi/*|"$MFI_SHIM"|"$DIO_JSON")
            if [ "$PLAT" = QC ]; then _FT=mfi; else _FT=wcp; fi ;;   # QC: local MFi (mfi_local)
        /mnt/app/eso/bin/apps/btstack|/mnt/app/eso/lib/libmhi2q_bt.so|/mnt/app/eso/lib/libmhi2_bt.so|/mnt/app/eso/telephone/start-ap.sh|/mnt/app/eso/hmi/lsd/jars/WCP.jar|/mnt/ota/wcp/drv/*)
            _FT=wifi ;;        # wireless CarPlay and wireless Android Auto
        /mnt/app/eso/lib/libmhi2q_spa.so|/mnt/app/eso/bin/apps/dio_manager_spa.sh|/mnt/ota/wcp/spa/*)
            _FT=spa ;;         # v5.7 U4: the spa add-in (5092)
        /mnt/ota/wcp/*)
            _FT=wcp ;;
        /mnt/app/eso/hmi/lsd/jars/RGI.jar)
            _FT=rgi ;;
        /mnt/app/eso/hmi/lsd/jars/AltScreen.jar)
            _FT=hmi ;;         # the patched HMI classes: RGI and the cluster map both use them
        /mnt/app/eso/hmi/lib)
            _FT=rgilib ;;      # RGI's, but wireless needs librgi_hook from it too
        /mnt/app/armle/usr/sbin/mm-ipod|/mnt/app/armle/usr/sbin/mm-ipod.orig|/mnt/app/eso/lib/libmhi2_ipod.so)
            _FT=rgilib ;;      # NVIDIA: the RGI-H shim, its stock copy and the mm-ipod hook
                               # image - the CarPlay route guidance hook runs in mm-ipod,
                               # not in dio_manager
        /mnt/app/eso/bin/apps/dio_manager|/mnt/app/eso/bin/apps/gal|/mnt/app/eso/bin/apps/stock|/mnt/app/eso/bin/apps/stock/*|/mnt/app/eso/hmi/lsd/hmi_startup.json|/mnt/app/eso/lib/libmhi2q_dio.so|/mnt/app/eso/lib/libmhi2q_gal.so|/mnt/app/eso/lib/libmhi2_dio.so|/mnt/app/eso/lib/libmhi2_gal.so)
            _FT=shared ;;
        *)  _FT=altscreen ;;
    esac
}

# HMI startup configuration: lsd.sh already tells the HMI to look for
# $BASE_DIR/lsd/hmi_startup.json before the copy inside lsd.jxe
# (-Dipl.config.dir.hmi_startup). Ours is made on the unit from the firmware's own
# file (resources/hmi_startup.json inside the zip /ifs/lsd.jxe, read with zipget
# from the pack, or unzip if the unit has it) with one change: TerminalMode's
# media dependency (0x0D00) becomes asynchronous, so with CarPlay as the last audio
# source the start no longer waits 20 s for the media domain. Made by prepare
# (install) and again at start whenever the firmware's file changed (cksum), so it
# always matches the firmware; linked like the pack's files (flash stays stock);
# off with /mnt/ota/app/hmi_startup_off. Not made if the stock file does not look
# exactly as expected (then the HMI keeps its own).
HMI_STARTUP=/mnt/app/eso/hmi/lsd/hmi_startup.json
HMI_JXE=/ifs/lsd.jxe
HMI_ENTRY=resources/hmi_startup.json
ZIPGET=/mnt/app/eso/hmi/lib/zipget                # in the tree (both packs)

# hmi_startup_stock <tree root> <out>: the firmware's own file out of lsd.jxe
hmi_startup_stock()
{
    rm -f "$2"
    _HZ="no zipget in the tree, no unzip"
    [ -f "$HMI_JXE" ] || return 1
    if [ -x "$1$ZIPGET" ]; then
        "$1$ZIPGET" "$HMI_JXE" "$HMI_ENTRY" "$2" 2>/dev/null && return 0
        _HZ="zipget exit $? (2: not in the archive, 3: unsupported, 4: data error)"
    fi
    if command -v unzip > /dev/null 2>&1; then
        unzip -p "$HMI_JXE" "$HMI_ENTRY" > "$2" 2>/dev/null && [ -s "$2" ] && return 0
    fi
    rm -f "$2"
    return 1
}

# hmi_startup_make <tree root>: <root>$HMI_STARTUP up to date, or removed.
# Sets _HS: "" = ready to link, else why not.
hmi_startup_make()
{
    _HS=""
    _HO="$1$HMI_STARTUP"
    _HF="$BASE/hmi_startup.stock.json"
    if [ ! -f "$HMI_JXE" ]; then
        rm -f "$_HO" "$_HO.src"; _HS="no $HMI_JXE"; return
    fi
    if ! hmi_startup_stock "$1" "$_HF"; then
        rm -f "$_HO" "$_HO.src"; _HS="cannot read $HMI_ENTRY from $HMI_JXE: $_HZ"; return
    fi
    # made from this very file? (.src = a copy of the stock file it was made from;
    # cksum is not on every unit - MHI2 H has none - so same_file compares)
    if [ -f "$_HO" ] && same_file "$_HF" "$_HO.src"; then return; fi
    rm -f "$_HO" "$_HO.src"
    _HL1=$(grep -n '"name": "TerminalMode",' "$_HF" | sed -n '1s/:.*//p')
    _HL2=$(grep -n '"required_state": "0x0D00"' "$_HF" | sed -n '1s/:.*//p')
    _HN=$(grep -c '"required_state": "0x0D00"' "$_HF")
    if [ -z "$_HL1" ] || [ -z "$_HL2" ] || [ "$_HN" != 1 ] || [ "$_HL2" -le "$_HL1" ]; then
        _HS="stock file not as expected (TerminalMode / 0x0D00 not found once)"; return
    fi
    # the 0x0D00 line must belong to TerminalMode: no other component starts in between
    if [ "$(sed -n "$((_HL1 + 1)),$((_HL2 - 1))p" "$_HF" | grep -c '"name": "[^"]*",')" != 0 ]; then
        _HS="stock file not as expected (0x0D00 is not TerminalMode's)"; return
    fi
    if sed -n "$((_HL2 + 1))p" "$_HF" | grep -q start_asynchron; then
        _HS="already asynchronous in the stock file - nothing to do"; return
    fi
    # CRLF file: the new line gets the same line end. What follows "0x0D00" on its
    # line is the line end (CR) or nothing; it is copied only if it has no printable
    # character (printf is missing on the units, so no printf '\r').
    _HCR=""
    _HT=$(sed -n "${_HL2}s/.*\"0x0D00\"//p" "$_HF")
    case "$_HT" in *[\ -~]*) ;; *) _HCR="$_HT" ;; esac
    _HIND=$(sed -n "${_HL2}s/\".*//p" "$_HF")
    mkdir -p "${_HO%/*}" 2>/dev/null
    sed "${_HL2}s/\"0x0D00\"/\"0x0D00\",${_HCR}\\
${_HIND}\"start_asynchron\": true/" "$_HF" > "$_HO.new" 2>/dev/null
    # check: one line more, one start_asynchron more, the line now ends with a comma
    if [ "$(( $(wc -l < "$_HO.new") ))" != "$(( $(wc -l < "$_HF") + 1 ))" ] ||
       [ "$(grep -c start_asynchron "$_HO.new")" != "$(( $(grep -c start_asynchron "$_HF") + 1 ))" ] ||
       ! sed -n "${_HL2}p" "$_HO.new" | grep -q '"0x0D00",'; then
        rm -f "$_HO.new"; _HS="could not make the file (check failed)"; return
    fi
    mv -f "$_HO.new" "$_HO" && cp "$_HF" "$_HO.src" || { rm -f "$_HO.new" "$_HO" "$_HO.src"; _HS="could not write $_HO"; return; }
    echo "  HMI startup file made from $HMI_JXE ($HMI_ENTRY): TerminalMode media dependency asynchronous"
}

# Local (offline) MFi: the pack's i2cmfi_shim serves /dev/i2cmfi with the offline identity
# (mnt/ota/wcp/mfi/certificate.p7b, identity.pk8). dio_manager (Cinemo) finds the MFi chip
# through the "auth" URL in /etc/eso/production/dio_manager.json - stock
# i2c:///dev/i2c8:17?sclock=50000&txn=1, the board's chip. For the local MFi that URL names
# /dev/i2cmfi instead. local_mfi_make copies the firmware's file into the tree at the same
# path and changes only that line; start links the copy over the firmware's file, which
# stays as it is (like the stock copies in ORIG and the HMI startup file).
# Only with the control file /mnt/ota/app/mfi_local: without it the copy is not made (and
# removed if there is one) and dio_manager keeps the chip. The control file comes from
# "Smartphone.sh installmfi" or from the Smartphone menu's "MFi source" row (install does not
# make it). With the control file the copy is made by installmfi, by prepare and by start
# (v5.4: start also adds its path to links.txt when it is not there yet - see
# local_mfi_links), and again at start whenever the firmware's file changed (cksum).
# QC only. NVIDIA (MHI2 H) has no such json: there the control file alone is enough -
# wcp-boot.sh starts i2cmfi_shim on /dev/i2cmfi at boot and wcp-ipod.sh gives mm-ipod that
# device for the wireless session (installmfi / removemfi only set / remove the file).
# On QC the copy is made
# only while the pack has the shim; it belongs to the wireless part (wcp_off: stock too).
# The control file also decides the links of the local MFi files: the identity
# (/mnt/ota/wcp/mfi/*), the shim and the json are linked at start only while it exists.
# Back to the chip: "Smartphone.sh removemfi" (control file and those links gone at once).
# The shim has to be running before dio_manager starts (USB phone, wireless session) - with
# the link and no shim, CarPlay authentication fails.
DIO_JSON="${SF_DIO_JSON:-/etc/eso/production/dio_manager.json}"
MFI_SHIM=/mnt/ota/wcp/i2cmfi_shim
MFI_DEV=/dev/i2cmfi
MFI_FLAG=/mnt/ota/app/mfi_local
DIO_AUTH_OLD='i2c:///dev/i2c8:17?sclock=50000&txn=1'
DIO_AUTH_NEW='i2c:///dev/i2cmfi:17?sclock=50000&txn=1'

# local_mfi_make <tree root>: <root>$DIO_JSON up to date, or removed.
# Sets _LM: "" = ready to link, else why not.
local_mfi_make()
{
    _LM=""
    _LO="$1$DIO_JSON"
    if [ "$PLAT" != QC ]; then
        rm -f "$_LO" "$_LO.src"; _LM="not a QC unit"; return
    fi
    if [ ! -f "$MFI_FLAG" ]; then
        rm -f "$_LO" "$_LO.src"; _LM="no $MFI_FLAG (local MFi not installed: $0 installmfi)"; return
    fi
    if [ ! -f "$1$MFI_SHIM" ]; then
        rm -f "$_LO" "$_LO.src"; _LM="no $MFI_SHIM in the pack"; return
    fi
    if [ -L "$DIO_JSON" ]; then
        # our copy is linked over it now: the firmware's file is hidden - keep the copy
        if [ ! -f "$_LO" ] && [ "$1" != "$ROOT" ] && [ -f "$ROOT$DIO_JSON" ]; then
            mkdir -p "${_LO%/*}" 2>/dev/null
            cp -p "$ROOT$DIO_JSON" "$_LO" && cp -p "$ROOT$DIO_JSON.src" "$_LO.src" 2>/dev/null
        fi
        [ -f "$_LO" ] || _LM="$DIO_JSON is a link now - made at the next start"
        return
    fi
    if [ ! -f "$DIO_JSON" ]; then
        rm -f "$_LO" "$_LO.src"; _LM="no $DIO_JSON"; return
    fi
    _LSUM=$(cksum < "$DIO_JSON")
    if [ -f "$_LO" ] && [ "$(cat "$_LO.src" 2>/dev/null)" = "$_LSUM" ]; then return; fi
    rm -f "$_LO" "$_LO.src"
    # exactly one "auth" line, with the stock URL
    _LN=$(grep -n '"auth"' "$DIO_JSON" | grep -F "$DIO_AUTH_OLD" | sed -n '1s/:.*//p')
    _LC=$(grep -F "$DIO_AUTH_OLD" "$DIO_JSON" | grep -c '"auth"')
    if [ -z "$_LN" ] || [ "$_LC" != 1 ]; then
        _LM="stock file not as expected (not exactly one \"auth\" line with $DIO_AUTH_OLD)"; return
    fi
    mkdir -p "${_LO%/*}" 2>/dev/null
    # only the device in that one line; the rest of the line (spacing, CR) stays
    sed "${_LN}s|i2c:///dev/i2c8:17|i2c:///dev/i2cmfi:17|" "$DIO_JSON" > "$_LO.new" 2>/dev/null
    # check: same lines, 2 bytes more, that line on /dev/i2cmfi, one stock URL less
    if [ "$(( $(wc -l < "$_LO.new") ))" != "$(( $(wc -l < "$DIO_JSON") ))" ] ||
       [ "$(( $(wc -c < "$_LO.new") ))" != "$(( $(wc -c < "$DIO_JSON") + 2 ))" ] ||
       ! sed -n "${_LN}p" "$_LO.new" | grep -F "$DIO_AUTH_NEW" > /dev/null ||
       [ "$(grep -cF "$DIO_AUTH_OLD" "$_LO.new")" != "$(( $(grep -cF "$DIO_AUTH_OLD" "$DIO_JSON") - 1 ))" ]; then
        rm -f "$_LO.new"; _LM="could not make the file (check failed)"; return
    fi
    mv -f "$_LO.new" "$_LO" && echo "$_LSUM" > "$_LO.src" || { rm -f "$_LO.new" "$_LO"; _LM="could not write $_LO"; return; }
    echo "  local MFi: $DIO_JSON copied to $_LO, auth -> $MFI_DEV (the firmware's file stays as it is)"
}

# local_mfi_make <tree root>: <root>$DIO_JSON up to date, or removed.
# Sets _LM: "" = ready to link, else why not.
local_mfi_make()
{
    _LM=""
    _LO="$1$DIO_JSON"
    if [ "$PLAT" != QC ]; then
        rm -f "$_LO" "$_LO.src"; _LM="not a QC unit"; return
    fi
    if [ ! -f "$MFI_FLAG" ]; then
        rm -f "$_LO" "$_LO.src"; _LM="no $MFI_FLAG (local MFi not installed: $0 installmfi)"; return
    fi
    if [ ! -f "$1$MFI_SHIM" ]; then
        rm -f "$_LO" "$_LO.src"; _LM="no $MFI_SHIM in the pack"; return
    fi
    if [ -L "$DIO_JSON" ]; then
        # our copy is linked over it now: the firmware's file is hidden - keep the copy
        if [ ! -f "$_LO" ] && [ "$1" != "$ROOT" ] && [ -f "$ROOT$DIO_JSON" ]; then
            mkdir -p "${_LO%/*}" 2>/dev/null
            cp -p "$ROOT$DIO_JSON" "$_LO" && cp -p "$ROOT$DIO_JSON.src" "$_LO.src" 2>/dev/null
        fi
        [ -f "$_LO" ] || _LM="$DIO_JSON is a link now - made at the next start"
        return
    fi
    if [ ! -f "$DIO_JSON" ]; then
        rm -f "$_LO" "$_LO.src"; _LM="no $DIO_JSON"; return
    fi
    _LSUM=$(cksum < "$DIO_JSON")
    if [ -f "$_LO" ] && [ "$(cat "$_LO.src" 2>/dev/null)" = "$_LSUM" ]; then return; fi
    rm -f "$_LO" "$_LO.src"
    # exactly one "auth" line, with the stock URL
    _LN=$(grep -n '"auth"' "$DIO_JSON" | grep -F "$DIO_AUTH_OLD" | sed -n '1s/:.*//p')
    _LC=$(grep -F "$DIO_AUTH_OLD" "$DIO_JSON" | grep -c '"auth"')
    if [ -z "$_LN" ] || [ "$_LC" != 1 ]; then
        _LM="stock file not as expected (not exactly one \"auth\" line with $DIO_AUTH_OLD)"; return
    fi
    mkdir -p "${_LO%/*}" 2>/dev/null
    # only the device in that one line; the rest of the line (spacing, CR) stays
    sed "${_LN}s|i2c:///dev/i2c8:17|i2c:///dev/i2cmfi:17|" "$DIO_JSON" > "$_LO.new" 2>/dev/null
    # check: same lines, 2 bytes more, that line on /dev/i2cmfi, one stock URL less
    if [ "$(( $(wc -l < "$_LO.new") ))" != "$(( $(wc -l < "$DIO_JSON") ))" ] ||
       [ "$(( $(wc -c < "$_LO.new") ))" != "$(( $(wc -c < "$DIO_JSON") + 2 ))" ] ||
       ! sed -n "${_LN}p" "$_LO.new" | grep -F "$DIO_AUTH_NEW" > /dev/null ||
       [ "$(grep -cF "$DIO_AUTH_OLD" "$_LO.new")" != "$(( $(grep -cF "$DIO_AUTH_OLD" "$DIO_JSON") - 1 ))" ]; then
        rm -f "$_LO.new"; _LM="could not make the file (check failed)"; return
    fi
    mv -f "$_LO.new" "$_LO" && echo "$_LSUM" > "$_LO.src" || { rm -f "$_LO.new" "$_LO"; _LM="could not write $_LO"; return; }
    echo "  local MFi: $DIO_JSON copied to $_LO, auth -> $MFI_DEV (the firmware's file stays as it is)"
}

# remove_local_mfi ("Smartphone.sh removemfi"): the control file goes now.
# QC: the local MFi links go too (the json, the shim, the identity), so dio_manager reads the
# firmware's file - the chip on /dev/i2c8 - from its next start; the copy in the tree is removed.
# NVIDIA: wcp-ipod.sh gives mm-ipod the chip (/dev/i2c8) again from the next wireless session,
# and wcp-boot.sh no longer starts i2cmfi_shim at boot. A running shim is not stopped here.
remove_local_mfi()
{
    echo ""
    echo "local MFi: back to the MFi chip (/dev/i2c8)"
    if [ -f "$MFI_FLAG" ]; then
        rm -f "$MFI_FLAG" && echo "  removed $MFI_FLAG"
    else
        echo "  $MFI_FLAG was not set"
    fi
    if [ "$PLAT" != QC ]; then
        echo "  mm-ipod uses the chip (/dev/i2c8) from the next wireless session"
        return 0
    fi
    _RN=0
    if [ -f "$LINKSF" ]; then
        while read _P; do
            [ -n "$_P" ] || continue
            feature_of "$_P"
            [ "$_FT" = mfi ] || continue
            if is_our_link "$_P"; then
                rm -f "$_P" 2>/dev/null
                if [ -L "$_P" ]; then echo "  ERROR could not remove link $_P"; else echo "  unlinked $_P"; _RN=$((_RN + 1)); fi
            fi
            if [ -f "$STATE" ] && grep -qFx "$_P" "$STATE"; then
                grep -vFx "$_P" "$STATE" > "$STATE.new"; mv -f "$STATE.new" "$STATE"
            fi
        done < "$LINKSF"
    fi
    rm -f "$ROOT$DIO_JSON" "$ROOT$DIO_JSON.src"
    [ "$_RN" = 0 ] && echo "  no local MFi links were active"
    echo "  dio_manager uses the chip from its next start (USB phone / wireless session)"
    return 0
}

# install_local_mfi ("Smartphone.sh installmfi"): creates the control file $MFI_FLAG.
# NVIDIA: that is all it takes (see above). QC: also makes the copy in the prepared tree; start
# links it and the local MFi files from then on (a tree prepared before this existed gets the
# json's path added to links.txt). The Smartphone menu's "MFi source" row also makes the control
# file; start then does the rest (local_mfi_links).
install_local_mfi()
{
    echo ""
    if [ "$PLAT" != QC ]; then
        if [ ! -f "$MFI_FLAG" ]; then
            : > "$MFI_FLAG" || { echo "  ERROR: cannot create $MFI_FLAG"; return 1; }
            echo "  created $MFI_FLAG"
        fi
        echo "  software MFi coprocessor (i2cmfi_shim, /dev/i2cmfi) for mm-ipod from the next boot"
        return 0
    fi
    echo "local MFi (dio_manager.json auth on $MFI_DEV):"
    if [ ! -f "$MFI_FLAG" ]; then
        : > "$MFI_FLAG" || { echo "  ERROR: cannot create $MFI_FLAG"; return 1; }
        echo "  created $MFI_FLAG"
    fi
    if [ ! -d "$ROOT" ] || [ ! -f "$LINKSF" ]; then
        echo "  no prepared tree yet - the copy is made when start prepares it"
        return 0
    fi
    local_mfi_make "$ROOT"
    if [ -n "$_LM" ]; then
        echo "  not made: $_LM"
        return 0
    fi
    grep -qFx "$DIO_JSON" "$LINKSF" 2>/dev/null || echo "$DIO_JSON" >> "$LINKSF"
    echo "  $ROOT$DIO_JSON ready - linked over $DIO_JSON from the next start"
    [ -e "$MFI_DEV" ] || echo "  NOTE  $MFI_DEV does not exist now: $MFI_SHIM has to run before dio_manager starts"
    return 0
}

# local_mfi_links (start, v5.4): the control file alone is enough for dio_manager to use the
# local MFi. Before v5.4 the json's path reached links.txt only through prepare (with the
# control file already there) or installmfi; the Smartphone menu's "MFi source" row (or a plain
# touch) made only the control file, so the shim served /dev/i2cmfi while dio_manager kept
# the chip on /dev/i2c8: Cinemo's iAP2 found no chip (errno 19, CinemoErrorAuthDevice),
# dio_manager stopped the receiver 0.2 s after starting it, and a chipless unit never got a
# wireless CarPlay session (B-27, 5092). Called by start while the control file exists: it
# makes the copy when it is missing and adds the path to links.txt once - the same two writes
# installmfi makes; the link loop below then links it. Returns 1 when the copy cannot be made
# (the reason is printed; dio_manager keeps the chip).
local_mfi_links()
{
    if grep -qFx "$DIO_JSON" "$LINKSF" 2>/dev/null; then
        return 0                        # listed: the link loop remakes the copy if needed
    fi
    local_mfi_make "$ROOT"
    if [ -n "$_LM" ]; then
        echo "  local MFi dio_manager.json not made: $_LM (dio_manager keeps the chip on /dev/i2c8)"
        return 1
    fi
    if echo "$DIO_JSON" >> "$LINKSF"; then
        echo "  local MFi: $DIO_JSON added to the links (auth on $MFI_DEV; control file set outside installmfi)"
        return 0
    fi
    echo "  ERROR could not add $DIO_JSON to $LINKSF (dio_manager keeps the chip on /dev/i2c8)"
    return 1
}

# Stock binaries a wrapper starts: "<live path>:<path the wrapper execs>".
# prepare saves the stock file to ROOT/<that path> when the pack holds the
# wrapper; start links it. They keep their file name (stock/<name>), so the
# processes are still called dio_manager, gal, btstack, smartphone_integrator
# (pidin, slay, scripts).
ORIG="
$PLAT_ORIG
/mnt/app/eso/bin/apps/dio_manager:/mnt/app/eso/bin/apps/stock/dio_manager
/mnt/app/eso/bin/apps/gal:/mnt/app/eso/bin/apps/stock/gal
/mnt/app/eso/bin/apps/btstack:/mnt/app/eso/bin/apps/stock/btstack
/mnt/app/eso/bin/apps/smartphone_integrator:/mnt/app/eso/bin/apps/stock/smartphone_integrator
"

# Text that marks a file as one of our wrappers (never saved as stock).
# QC_WiFi_AAuto: the wireless Android Auto bench wrappers (gal, smartphone_integrator) that
# may still be on a unit's flash from the tests without the pack.
MOD_TAGS='RGI-H shim|RGI-Q2? TEST wrapper|dio_manager preload wrapper|gal preload wrapper|btstack - wrapper|smartphone_integrator preload wrapper|QC_WiFi_AAuto'

# Paths older (pre-preload) packs linked. Never linked any more; stop
# still removes such a link and start refuses to run while one is left.
LEGACY="
/mnt/app/eso/lib/libairplay.so
"

# ============================================================
# HELPERS
# ============================================================

# MMI run mode from /dev/ooc/startup: "normal" or "swdl" (software
# download). The node has no trailing newline - read still sets it.
OOC_STARTUP=/dev/ooc/startup
run_mode()
{
    _RM=""
    [ -r "$OOC_STARTUP" ] && read _RM < "$OOC_STARTUP"
    echo "$_RM"
}

# True if start/stop may run ($1 = command name, for the message).
# Sets MMI_MODE. Only "normal" runs; an unreadable node is taken as
# normal (with a note), anything else - swdl - does not run.
mode_ok()
{
    MMI_MODE=$(run_mode)
    [ "${SF_IGNORE_MODE:-0}" = 1 ] && return 0
    case "$MMI_MODE" in
        normal) return 0 ;;
        "")     echo "NOTE: $OOC_STARTUP not readable - assuming normal mode"
                return 0 ;;
        *)      echo "MMI is in '$MMI_MODE' mode, not normal - $1 not run."
                return 1 ;;
    esac
}

# Every path start may link: the saved stock copies, then LINKS
cur_links()
{
    for _P in $ORIG; do _S="${_P#*:}"; echo "$_S"; echo "${_S%/*}"; done
    for _P in $LINKS; do echo "$_P"; done
}

# cur_links plus LEGACY (for stop and the leftover-link check)
all_links()
{
    cur_links
    for _P in $LEGACY; do echo "$_P"; done
    [ -f "$LINKSF" ] && cat "$LINKSF"          # incl. the file-by-file /mnt/ota/wcp links
    [ -f "$STATE" ] && cat "$STATE"
}

# True if $1 is our procnto link: pointing into the prepared tree, or into
# /ramdisk (older versions of this script)
is_our_link()
{
    [ -L "$1" ] || return 1
    _L=$(ls -ld "$1" 2>/dev/null)
    case "$_L" in
        *"> $ROOT$1"|*"> $OLD_RD$1") return 0 ;;
    esac
    case "$1" in                                   # an /eso alias (eso_alias)
        /eso/*) case "$_L" in *"> $ROOT/mnt/app$1") return 0 ;; esac ;;
    esac
    return 1
}

# Paths that are also started as /eso/...: the connectivity launcher execs
# /eso/bin/apps/btstack; servicemgr starts smartphone_integrator as
# ./bin/apps/smartphone_integrator (wireless Android Auto's SI wrapper). On QC /eso follows the /mnt/app/eso links; on MHI2 H
# /eso is partly a directory of the boot image. If the /eso path does not
# reach our file after the links, it is linked to the same file (an "alias",
# recorded in the state file like every link, removed by stop).
ESO_ALIAS="
/mnt/app/eso/bin/apps/btstack
/mnt/app/eso/bin/apps/smartphone_integrator
"
eso_alias()
{
    grep -qFx "$1" "$STATE" 2>/dev/null || return 0
    _A="/eso${1#/mnt/app/eso}"
    same_file "$_A" "$ROOT$1" && return 0
    if ln -sP "$ROOT$1" "$_A" 2>>"$LOG"; then
        echo "$_A" >> "$STATE"
        NLINK=$((NLINK + 1))
        echo "  link  $_A (alias - /eso does not follow the /mnt/app/eso link on this unit)"
    else
        echo "  ERROR ln -sP $_A failed - the launcher starts the stock file"
    fi
}

# Stock entries of directory $1 that tree $2 does not have
# (a directory link would hide them)
dir_missing()
{
    find "$1" ! -type d 2>/dev/null | while read _F; do
        [ -e "$2$_F" ] || [ -L "$2$_F" ] || echo "$_F"
    done
}

# True if $1 and $2 have the same content (cmp; file size if cmp is missing)
# cmp only if it really runs (the NVIDIA packs bring QNX 6.5 tools - see TOOLS): this
# script against itself, once per shell; a crash is kept off the screen by ( ...; exit ) 2>/dev/null
# (the "exit" stops a shell from exec'ing cmp in place of the subshell)
cmp_ok()
{
    if [ -z "${CMP_OK:-}" ]; then
        CMP_OK=no
        if command -v cmp >/dev/null 2>&1 && [ -f "$SELF" ] && ( cmp -s "$SELF" "$SELF"; exit $? ) 2>/dev/null; then
            CMP_OK=yes
        fi
    fi
    [ "$CMP_OK" = yes ]
}

same_file()
{
    [ -f "$2" ] || return 1
    if cmp_ok; then
        cmp -s "$1" "$2"
    else
        [ $(( $(wc -c < "$1") )) -eq $(( $(wc -c < "$2") )) ]
    fi
}

# Real stock file for live path $1 ($2 = where the wrapper execs it, $3 =
# the wrapper in the new tree): the flash file, or - if flash already holds
# a wrapper/mod - the original kept beside it (stock/<n>, rgd_real/<n>,
# <n>.orig). Never a link, never one of our wrappers.
stock_of()
{
    for _C in "$1" "$2" "${1%/*}/stock/${1##*/}" "${1%/*}/rgd_real/${1##*/}" "$1.orig"; do
        [ -f "$_C" ] || continue
        [ -L "$_C" ] && continue
        grep -E "$MOD_TAGS" "$_C" >/dev/null 2>&1 && continue
        same_file "$_C" "$3" && continue
        echo "$_C"
        return 0
    done
    return 1
}


# ============================================================
# RGI renderer supervisor (Android Auto needs it from boot; the
# CarPlay hook - mm-ipod shim / dio_manager wrapper - only runs for
# CarPlay).  Singleton - a second start just exits.
# /mnt/ota/app/rgd_disable or /tmp/rgd_disable keeps it off.
# The H supervisor keeps its pid files in /dev/shmem, the QC one in
# /tmp: stop looks in both.
# ============================================================

RGI_DIR=/mnt/app/eso/hmi/lib/rgi
RGI_SUP="$RGI_DIR/rgi_render_sup.sh"
RGI_PID_DIRS="/dev/shmem /tmp"
RGD_DISABLE="/mnt/ota/app/rgd_disable /tmp/rgd_disable"
SF_RENDER_DELAY="${SF_RENDER_DELAY:-30}"

start_renderer()
{
    [ "${SF_RENDER:-1}" = "0" ] && { echo "Renderer: not started (SF_RENDER=0)"; return 0; }
    [ -f "$RGI_SUP" ] || return 0
    [ "${ON_RGI:-1}" = 0 ] && return 0                 # RGI part not installed / off
    for _DF in $RGD_DISABLE; do
        [ -f "$_DF" ] && { echo "Renderer: off ($_DF)"; return 0; }
    done
    LD_PRELOAD= /bin/sh "$RGI_SUP" "$SF_RENDER_DELAY" </dev/null >/dev/null 2>&1 &
    echo "Renderer: supervisor started (first start in $SF_RENDER_DELAY s)"
}

# Supervisor and renderer run from the linked tree: stop them before unlinking.
stop_renderer()
{
    for _PF in $(for _PD in $RGI_PID_DIRS; do
                     echo "$_PD/rgi_render_sup.pid $_PD/rgi_maneuver_render.pid"
                 done); do
        if [ -f "$_PF" ]; then
            read _RP < "$_PF"
            [ -n "$_RP" ] && kill "$_RP" 2>/dev/null && echo "Stopped pid $_RP (${_PF##*/})"
            rm -f "$_PF"
        fi
    done
    slay -f maneuver_render 2>/dev/null
}

# v5.7 N2a (NVIDIA 3346; A3 5.7 #110): the touch cursor's ring daemon (mhi2/cursor_ring: LuKa's ring in window
# "97"; QC 5.7 #105: mhi2q/cursor_ring, his overlay in its own program for CarPlay and Android Auto),
# kept alive by cursor_ring_sup.sh - only while start lists "cursor_ring" (ON_CRING). It makes
# its window at the first client's hello (N2b: the HMI's display manager, off the CarPlay screen) and
# loads the display libraries only then, so it starts early: SF_CRING_DELAY s (default 3).
# /mnt/ota/app/cursor_ring_off or /tmp/cursor_ring_disable keeps it off.
CRING_SUP="$RGI_DIR/cursor_ring_sup.sh"
SF_CRING_DELAY="${SF_CRING_DELAY:-3}"

# 5.7 #114: NVIDIA (3346, A3) - the touch cursor's switch is /mnt/ota/app/cursor_ring (before: cursor_ring_test, the
# name of the N1 ring window test). Start and install take the old name over; install sets the switch where the pack
# has the ring program (as patchdm makes the QC cursor part) - Touchpad mode stays D-pad until Cursor is chosen in the
# menu. rm /mnt/ota/app/cursor_ring + reboot: no ring, no Touchpad rows, the pad as before.
CRING_SW=/mnt/ota/app/cursor_ring
CRING_SW_OLD=/mnt/ota/app/cursor_ring_test

# the old name taken over (both there: the old one removed)
cring_switch_rename()
{
    [ -f "$CRING_SW_OLD" ] || return 0
    if [ -f "$CRING_SW" ]; then
        rm -f "$CRING_SW_OLD" 2>/dev/null
    else
        mv -f "$CRING_SW_OLD" "$CRING_SW" 2>/dev/null || { echo "Touch cursor: could not rename $CRING_SW_OLD to $CRING_SW"; return 0; }
    fi
    echo "Touch cursor: the switch $CRING_SW_OLD is now $CRING_SW"
}

# install (after the tree is prepared): NVIDIA with the ring program in the pack - the switch set
cring_install()
{
    cring_switch_rename
    [ "$PLAT" = NV ] || return 0
    [ -f "$ROOT$RGI_DIR/cursor_ring" ] || [ -f "$RGI_DIR/cursor_ring" ] || return 0
    if [ -f "$CRING_SW" ]; then
        echo "Touch cursor (NVIDIA): on ($CRING_SW) - Touchpad mode in the Smartphone menu"
    elif : > "$CRING_SW" 2>/dev/null; then
        echo "Touch cursor (NVIDIA): switched on ($CRING_SW) from the next boot - Touchpad mode in the Smartphone menu (D-pad until Cursor is chosen); off: rm $CRING_SW, reboot"
    else
        echo "WARN  could not write $CRING_SW - the touch cursor stays off"
    fi
}

start_cursor_ring()
{
    [ "${ON_CRING:-0}" = 1 ] || return 0
    [ -f "$CRING_SUP" ] || { echo "Cursor ring: no $CRING_SUP in this pack"; return 0; }
    for _DF in /mnt/ota/app/cursor_ring_off /tmp/cursor_ring_disable; do
        [ -f "$_DF" ] && { echo "Cursor ring: off ($_DF)"; return 0; }
    done
    LD_PRELOAD= /bin/sh "$CRING_SUP" "$SF_CRING_DELAY" </dev/null >/dev/null 2>&1 &
    echo "Cursor ring: supervisor started (daemon in $SF_CRING_DELAY s, UDP 127.0.0.1:19827)"
}

# the supervisor first (no restart), then the daemon (its window goes with it)
stop_cursor_ring()
{
    for _PF in /tmp/cursor_ring_sup.pid /tmp/cursor_ring.pid; do
        if [ -f "$_PF" ]; then
            read _RP < "$_PF"
            [ -n "$_RP" ] && kill "$_RP" 2>/dev/null && echo "Stopped pid $_RP (${_PF##*/})"
            rm -f "$_PF"
        fi
    done
}


# ============================================================
# STOP
# ============================================================



# ============================================================
# Wireless CarPlay daemons (wcpd, wcppaird): /mnt/ota/wcp/wcp-boot.sh.
# Started in the background - it waits for the MFi chip's i2c bus itself.
# The btstack wrapper starts it too (whichever comes first; a second start
# finds wcpd running and does nothing). dio_manager is not started here:
# wcpd starts it on demand when an iPhone is on Bluetooth.
# Off: SF_WCP=0 or /mnt/ota/app/wcp_noboot.
# ============================================================

start_wcp()
{
    [ "${SF_WCP:-1}" = 0 ] && { echo "Wireless CarPlay: not started (SF_WCP=0)"; return 0; }
    [ -f "$WCP_BOOT" ] || return 0
    [ -f /mnt/ota/app/wcp_noboot ] && { echo "Wireless CarPlay: off (/mnt/ota/app/wcp_noboot)"; return 0; }
    ( unset LD_PRELOAD; /bin/sh "$WCP_BOOT" start ) </dev/null >/dev/null 2>&1 &
    echo "Wireless CarPlay: daemons starting ($WCP_BOOT)"
}

stop_wcp()
{
    [ -f "$WCP_BOOT" ] || return 0
    ( unset LD_PRELOAD; /bin/sh "$WCP_BOOT" stop ) </dev/null >/dev/null 2>&1
    echo "Wireless CarPlay: daemons stopped"
}

# ============================================================
# Wireless Android Auto: aawd (/mnt/ota/wcp/aaw-boot.sh). aawd takes the
# Android Auto Bluetooth channel from libbthook (127.0.0.1:57344), gives the
# phone the access point's details, accepts it on uap0 tcp 5288 and relays it
# to gal through the virtual phone (libaawusb). Started only while the aaw part
# is on; aaw-boot.sh itself also honours aaw_off.
# Off: SF_AAW=0 or /mnt/ota/app/aaw_off.
# ============================================================

start_aaw()
{
    [ "${SF_AAW:-1}" = 0 ] && { echo "Wireless Android Auto: aawd not started (SF_AAW=0)"; return 0; }
    [ -f "$AAW_BOOT" ] || return 0
    [ "${ON_AAW:-1}" = 0 ] && return 0                 # aaw part not installed / off
    ( unset LD_PRELOAD; /bin/sh "$AAW_BOOT" start ) </dev/null >/dev/null 2>&1 &
    echo "Wireless Android Auto: aawd starting ($AAW_BOOT)"
}

stop_aaw()
{
    [ -f "$AAW_BOOT" ] || return 0
    ( unset LD_PRELOAD; /bin/sh "$AAW_BOOT" stop ) </dev/null >/dev/null 2>&1
    echo "Wireless Android Auto: aawd stopped"
}


# ============================================================
# CRASH WATCH: switch our part off in a program that keeps crashing
#
# The system's dumper (boot.sh: dumper -d /mnt/ota/system/core) leaves a
# core file for every process that dies of a fault (SIGSEGV, SIGBUS, ...);
# a normal exit, a slay or a launcher restart leaves none. The watcher
# looks at that directory every CW_POLL s (a file newer than its stamp =
# a crash; the name before the first dot is the program - the dumper
# numbers repeated cores, so names alone would not do). Two crashes of the
# same program within CW_WINDOW s switch OUR part in it off; the program's
# next start (its launcher restarts it) then runs stock:
#   btstack             /tmp/bthook_off      Bluetooth + calls stay, no wireless
#   dio_manager (USB)   /tmp/cpproxy_disable + /tmp/rgd_disable: plain CarPlay
#   dio_manager (wireless, /tmp/wcp_dio_mode)  /tmp/wcp_dio_off: no more wireless
#   gal                 /tmp/aaproxy_disable + /tmp/aawusb_off: plain Android Auto
#                       (both of our libraries in gal off: the core does not say which)
#   smartphone_integrator  /tmp/aawusb_off   USB phones as stock, no wireless Android
#                       Auto (its wrapper also counts its own starts, see there)
#   maneuver_render     /tmp/rgd_disable      the supervisor stops restarting it
#   cursor_ring         /tmp/cursor_ring_disable  the ring daemon (NVIDIA; QC 5.7 #105) stopped, not restarted
#   altscreen_present   /tmp/cpproxy_disable  no cluster video
#   j9 (HMI)            $DISABLE (sticky: all mods off at every boot until it is
#                       deleted) and the overlay is stopped at once, so the HMI
#                       comes back stock without waiting for a reboot
# The /tmp files hold the reason and last until the next reboot.
# Log (only on events): /tmp/crashwatch.log. Off: SF_CRASHWATCH=0.
# ============================================================

CORE_DIR=/mnt/ota/system/core
CW_PID=/tmp/crashwatch.pid
CW_LOG=/tmp/crashwatch.log
CW_WINDOW=600
CW_POLL=10

cw_log() { echo "`date` $*" >> "$CW_LOG" 2>/dev/null; }

start_crashwatch()
{
    [ "${SF_CRASHWATCH:-1}" = 0 ] && { echo "Crash watch: not started (SF_CRASHWATCH=0)"; return 0; }
    if [ -f "$CW_PID" ]; then
        read _CP < "$CW_PID"
        [ -n "$_CP" ] && kill -0 "$_CP" 2>/dev/null && { echo "Crash watch: running (pid $_CP)"; return 0; }
    fi
    ( unset LD_PRELOAD; /bin/sh "$SELF" crashwatch ) </dev/null >/dev/null 2>&1 &
    echo "Crash watch: started ($CORE_DIR)"
}

stop_crashwatch()
{
    [ -f "$CW_PID" ] || return 0
    read _CP < "$CW_PID"
    [ -n "$_CP" ] && kill "$_CP" 2>/dev/null && echo "Crash watch: stopped (pid $_CP)"
    rm -f "$CW_PID"
}

# cw_act <key> <reason> - our part in that program off
cw_act()
{
    case "$1" in
        btstack)           echo "$2" > /tmp/bthook_off ;;
        dio_usb)           echo "$2" > /tmp/cpproxy_disable; echo "$2" > /tmp/rgd_disable ;;
        dio_wireless)      echo "$2" > /tmp/wcp_dio_off ;;
        gal)               echo "$2" > /tmp/aaproxy_disable; echo "$2" > /tmp/aawusb_off ;;
        smartphone_integrator) echo "$2" > /tmp/aawusb_off ;;
        maneuver_render)   echo "$2" > /tmp/rgd_disable ;;
        cursor_ring)       echo "$2" > /tmp/cursor_ring_disable ;;
        altscreen_present) echo "$2" > /tmp/cpproxy_disable ;;
        j9)                echo "$2" > "$DISABLE"
                           sync 2>/dev/null
                           cw_log "HMI crash loop: $DISABLE written, overlay stopped (stock HMI now and at every boot until $DISABLE is deleted)"
                           rm -f "$CW_PID"            # stop_overlay must not kill this watcher
                           ( stop_overlay ) >> "$CW_LOG" 2>&1
                           exit 0 ;;
    esac
}

# cw_crash <program name from the core file>
cw_crash()
{
    _K=$1
    if [ "$_K" = dio_manager ]; then
        _M=
        [ -f /tmp/wcp_dio_mode ] && read _M _MP < /tmp/wcp_dio_mode
        if [ "$_M" = wireless ]; then _K=dio_wireless; else _K=dio_usb; fi
    fi
    case "$_K" in
        btstack|dio_usb|dio_wireless|gal|smartphone_integrator|maneuver_render|cursor_ring|altscreen_present|j9) ;;
        *) return 0 ;;
    esac
    eval "_DONE=\${CW_DONE_$_K:-}"
    [ -n "$_DONE" ] && return 0
    eval "_LAST=\${CW_T_$_K:-}"
    eval "CW_T_$_K=$SECONDS"
    cw_log "crash: $1 ($_K)"
    [ -n "$_LAST" ] || return 0
    _DT=$((SECONDS - _LAST))
    [ "$_DT" -le "$CW_WINDOW" ] || return 0
    eval "CW_DONE_$_K=1"
    cw_log "$_K crashed twice within $_DT s - our part in it switched off"
    cw_act "$_K" "`date`: $1 crashed twice within $_DT s - our part switched off by the Smartphone.sh crash watch"
}

# The core files as "name:size:month+day+time", one word each (ls -l: perms
# links owner group size month day time name).
cw_sig()
{
    ls -l "$CORE_DIR" 2>/dev/null | while read _a _b _c _d _sz _m1 _m2 _m3 _nm; do
        case "$_nm" in *.core*) echo "$_nm:$_sz:$_m1$_m2$_m3" ;; esac
    done
}

# A crash is a core file that is new or changed since the watch started, counted
# once it has stopped changing (the next poll) and once per program per poll.
# Not by time stamps: the clock starts at 1 Jan 1970 00:00 at every boot, so a
# core file from an earlier boot written at "00:04" looked newer than this boot's
# stamp and was counted again at every poll until the clock passed 00:04 (car
# test 27 Oct, 5092: an empty dio_manager.core.gz from an earlier boot - "dio_usb
# crashed twice" at 14 s and 25 s, "dio_wireless" at 35 s and 45 s, nothing
# crashed; RGI, cluster video and wireless CarPlay were switched off for nothing).
crash_watch()
{
    [ -d "$CORE_DIR" ] || { cw_log "no $CORE_DIR - crash watch not running"; return 0; }
    echo $$ > "$CW_PID"
    _OLD=" $(echo $(cw_sig)) "
    _PEND=" "
    cw_log "crash watch: `echo $_OLD | wc -w` core file(s) already there - not counted"
    while :; do
        sleep "$CW_POLL"
        _NEW=" $(echo $(cw_sig)) "
        [ "$_NEW" = "$_OLD" ] && [ "$_PEND" = " " ] && continue
        _NP=" "
        _SEEN=" "
        for _L in $_NEW; do
            case "$_OLD" in
                *" $_L "*)                          # unchanged since the last poll
                    case "$_PEND" in
                        *" $_L "*)                  # was new/changed: now complete
                            _P=${_L%%:*}; _P=${_P%%.*}
                            case "$_SEEN" in
                                *" $_P "*) ;;
                                *) _SEEN="$_SEEN$_P "; cw_crash "$_P" ;;
                            esac ;;
                    esac ;;
                *) _NP="$_NP$_L " ;;                # new or still being written
            esac
        done
        _PEND=$_NP
        _OLD=$_NEW
    done
}


# ============================================================
# CONTROL FILES - all in /mnt/ota/app (/tmp ones: until the next reboot).
# "check" lists those that are set: name | what it is for.
# ============================================================
CONTROL_FILES="
.sf_disable|all mods off (boot hook)
altscreen_off|AltScreen part off (no phone map in cluster)
rgi_off|RGI part off (no route guidance)
wcp_off|wireless CarPlay off (stock BT/Wi-Fi)
aaw_off|wireless Android Auto off
aawusb_off|virtual-phone shim off (SI, gal)
debug_aaw|wireless Android Auto logs on
hmi_startup_off|stock HMI startup file (20 s wait)
mfi_local|local MFi: software coprocessor (i2cmfi_shim on /dev/i2cmfi) - QC: dio_manager.json linked, NVIDIA: for mm-ipod (installmfi / removemfi)
wcp_wifi_on|Wi-Fi switched on by the HMI (empty: once, always: every start)
wcp_keep_ipv6|Keep ipv6 add on WiFi (slow startup otherwise)
hotspot_note|stock Wi-Fi hotspot data note also for CarPlay / Android Auto phones
rgi_box_near|RGI arrow box only near the turn (empty/follow: follow-road outside, none: nothing outside)
debug_wificp|wireless CarPlay logs on
debug_wificp_raw|plus raw dumps
debug_hook|hook and renderer logs
debug_video|video bridge logs on
debug_java|Java HMI logs on
bthook_off|Bluetooth hook off, stock
hook_legacy|separate hook libraries instead of the libmhi2q (QC) / libmhi2 (NVIDIA) images (if the pack has them)
bthook_test|Bluetooth hook logs only
bthook_noask|BT address from stack
bthook_nousbresume|no wireless after USB
wcp_noboot|wireless daemons not started
wifi_patch|patched Wi-Fi driver on (NVIDIA: written by patchwifi, removed by restorewifi)
wifi_stock|stock Wi-Fi driver at every boot (NVIDIA: the patched one stays off)
wcp.conf|wireless CarPlay settings
wcp_hmi.conf|HMI bridge settings
wcp_btmac|car Bluetooth address (override)
rgd_disable|route renderer not started
rgi_passive|RGI hook only logs
rgi_java_nodefer|CarPlay modules start immediately
rgi_projection_nowait|cluster switch without waiting
rgi_pb_keep|stock phonebook kept
rgi_alt_hide|altitude hidden too
rgi_scale_keep|map scale stays visible
rgi_cluster_fps|cluster frame rate (test)
rgi_cluster_restore_fps|cluster rate after (test)
aa_cluster.daynight|AA theme follows day/night
rgd_window_id|renderer window id
rgd_swap_interval|renderer swap interval
rgi_kombimap_keep|cluster map keeps rendering (H)
rgi_no_tel|no phone tab telephony (H)
rgi_no_vehicle|no car data to the iPhone (H)
rgi_off_pascd|no PASCD speed
spa_off|surround (spa part) off: stock CarPlay audio from the next connection
spa_upmix_off|surround UpMix level Off (spa part; read live)
spa_upmix_intense|surround UpMix level Intense (spa part; neither file: Normal)
wcp_keep_wifi|phone plugged into USB stays on Wi-Fi (menu: Phone plugged into USB)
wcp_primary_only|wireless CarPlay for the default phone only (menu)
wcp_primary_preferred|wireless CarPlay: the default phone first (menu)
wcp_cpoff_forget|CarPlay off on the saved iPhone: the phone is forgotten (menu)
rgi_far_hidden|Turn preview: cluster box and HUD closed until the turn is near (menu)
rgi_preview_medium|Preview timing Medium, 750 / 2000 m (menu)
rgi_preview_late|Preview timing Late, 350 / 1600 m (menu)
cp_card_left|CarPlay cluster map: the turn card at the left (menu: Turn card position)
cp_card_centre|CarPlay cluster map: the turn card in the centre (menu: Turn card position)
wcp_no_deauth|iPhone not taken off the Wi-Fi when it goes to USB (test only: USB CarPlay fails after wireless)
wcp_no_usb_takeover|a USB iPhone never replaces wireless CarPlay (test)
wcp_no_rejoin|no Bluetooth restart when the iPhone does not join the Wi-Fi
wcp_no_dhcpauth|the car DHCP server not made authoritative
wcp_no_ipod|no second mm-ipod for wireless CarPlay (H)
wcp_name_stock|the old car name MMI in the identification
wcp_ident_old|the identification's old Bluetooth / wireless CarPlay sub-parameters (before 5.7 #112)
wcp_audio_stock|no audio outage guard
wcp_borrow_stock|camera screen guard: stock behaviour
wcp_rvc_checks|camera screen guard: the v4.4 rules
proj_choice_off|the phone rules before v4.0 (no saved choice)
reminder_wireless_keep|phone reminder also for wireless phones (stock)
key_menu_home|console key MENU -> CarPlay Home while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_menu_maps|console key MENU -> Maps while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_menu_nowplaying|console key MENU -> Now Playing while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_menu_phone|console key MENU -> Phone while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_nav_home|console key NAV -> CarPlay Home while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_nav_maps|console key NAV -> Maps while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_nav_nowplaying|console key NAV -> Now Playing while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_nav_phone|console key NAV -> Phone while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_media_home|console key MEDIA -> CarPlay Home while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_media_maps|console key MEDIA -> Maps while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_media_nowplaying|console key MEDIA -> Now Playing while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_media_phone|console key MEDIA -> Phone while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_tel_home|console key TEL -> CarPlay Home while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_tel_maps|console key TEL -> Maps while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_tel_nowplaying|console key TEL -> Now Playing while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_tel_phone|console key TEL -> Phone while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_radio_home|console key RADIO -> CarPlay Home while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_radio_maps|console key RADIO -> Maps while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_radio_nowplaying|console key RADIO -> Now Playing while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_radio_phone|console key RADIO -> Phone while CarPlay is connected (Smartphone menu, Console keys; read at each press)
key_hold_off|console keys: a mapped key opens CarPlay at the press (default: wait for the release, held = its car function)
menu_settings_off|no Smartphone row in the Settings list (MENU -> right function key; the ETC row) - the list and the ETC section stock again (read at the HMI start; 5.7 #117)
touchpad_cursor|touch cursor (QC; NVIDIA 3346 / A3 with cursor_ring): Touchpad mode Cursor from the next CarPlay connection (default: D-pad)
cursor_ring|touch cursor (NVIDIA 3346 / A3): the ring daemon, window 97 in the CarPlay screen and the menu's Touchpad rows from the next boot - install sets it, rm and reboot to switch the cursor off - Smartphone.sh cursortest
cursor_ring_test|the old name of cursor_ring (5.7 #114: renamed by start and install)
cursor_ring_off|touch cursor: the ring program not started (NVIDIA: no ring; QC, 5.7 #105: not listed - the ring in the CarPlay receiver again, CarPlay only)
cursor_speed_vslow|touch cursor: speed Very slow (default: Normal)
cursor_speed_slow|touch cursor: speed Slow (default: Normal)
cursor_speed_fast|touch cursor: speed Fast (default: Normal)
cursor_doubletap|touch cursor (QC; NVIDIA 3346 / A3): a quick double tap on the touchpad clicks at the ring, as the knob press (Smartphone menu; default: off)
cursor_handwriting|touch cursor (QC; NVIDIA 3346 / A3): Handwriting on the keyboard - while the CarPlay keyboard is up the touchpad writes letters, a knob turn switches to the ring for the keys and back (Smartphone menu; default: off)
cursor_ink_off|touch cursor (QC; NVIDIA 3346 / A3), test switch: Handwriting on the keyboard without the ink on the screen (default: the ink is drawn)
bthook_page_any|car-side iAP2 open without the busy / link checks
bthook_resume_plugged|wireless resume after USB also with the iPhone still plugged in
debug_galbt|gal Bluetooth trace (H, /tmp/gal_bt.log)
i2c_debug|software MFi I2C shim log (/tmp/i2cmfi_shim.log)
aaw_start_unpicked|AA start request also to a phone not picked (v4.0 rule)
aaw_publish_early|AA virtual phone published at the Bluetooth channel (old rule)
aaw_no_prejoin|a listed AA phone does not join the Wi-Fi in the background
aaw_no_follow|two AA phones: the channel does not move to the chosen one
aaw_any_phone|the default phone rule not for Android Auto
aaw_nohub_off|no stand-in USB hub on a unit without the hub
aaw_vbridge_off|no virtual USB bridge for SI
aaw_no_btfix|gal Bluetooth availability fix off (H)
aa_cluster_720_off|AA cluster at 1080p over Wi-Fi too
aa_cluster720.cfg|AA cluster 720p tuning (density, margins, safe box)
aa_kf_off|AA cluster: no automatic keyframe requests
aa_no_respawn|vidaa not started again
cp_kf_off|CarPlay cluster: no automatic keyframe requests
cp_no_respawn|vidcp not started again
vidcp_no_idle|vidcp not idle before its session (H)
rgi_java_noearly|scene and map scale only with the CarPlay modules (Q)
rgi_off_vehicle|no car data to the iPhone (QC: the vehicle module off)
rgi_no_pascd|no PASCD speed (H)
rgi_off_ids|RGI hook module ids off (QC, test)
rgi_off_routeguidance|RGI hook module routeguidance off (QC, test)
rgi_off_telephony|RGI hook module telephony off (QC, test)
rgi_off_coverart|RGI hook module coverart off (QC, test)
rgi_off_wcp|RGI hook module wcp off - no wireless Identify edits (QC, test)
rgi_off_decoder_optimize|RGI hook module decoder_optimize off (QC, test)
rgi_no5200|route guidance never requested from the iPhone (QC, test)
rgi_start_now|route guidance requested without the session gate (QC, test)
rgi_no_ids|Identify without the route guidance message ids (QC, test)
rgi_no_component|Identify without the route guidance component (QC, test)
rgi_grow_only|Identify stock, only its buffer grown (QC, test)
"
CONTROL_TMP="
/tmp/rgd_disable|route renderer not started
/tmp/cursor_ring_disable|touch cursor ring daemon stopped (its supervisor / the crash watch)
/tmp/mhi2q_debug|QC hook images log their modules (/tmp/mhi2q_hook.log)
/tmp/mhi2_debug|NVIDIA hook images log their modules (/tmp/mhi2_hook.log)
/tmp/cpproxy_disable|cluster (libcpproxy) off
/tmp/aaproxy_disable|AA cluster (libaaproxy) off
/tmp/aawusb_off|virtual-phone shim off (SI, gal)
/tmp/aaw_off|AA Bluetooth channel off
/tmp/wcp_dio_off|wireless dio_manager not started
/tmp/rgi_passive|RGI hook only logs
/tmp/rgi_java_nodefer|CarPlay modules start immediately
/tmp/bthook_off|Bluetooth hook off, stock
/tmp/altscreen_port|test port file
"

# control_lines - one line per control file that is set, and per unknown file in
# /mnt/ota/app. A function of its own: QNX's ksh ends a $( ... ) at the ")" of a
# case pattern inside it ("syntax error: ';;' unexpected"), so no case in there.
# pad24 <text> - the text padded with spaces to 24 characters (longer text as it
# is). Plain shell: printf is missing on the units.
pad24()
{
    if [ ${#1} -ge 24 ]; then echo "$1"; return; fi
    _PD="$1                        "
    _PD=${_PD%"${_PD#????????????????????????}"}
    echo "$_PD"
}

control_lines()
{
    echo "$CONTROL_FILES" | while IFS='|' read _F _W; do
        [ -n "$_F" ] && [ -e "/mnt/ota/app/$_F" ] || continue
        echo "  set   $(pad24 "$_F") $_W"
        _RS=
        [ "$_F" = .sf_disable ] && [ -s "/mnt/ota/app/$_F" ] && read _RS < "/mnt/ota/app/$_F"
        [ -n "$_RS" ] && echo "          $_RS"
    done
    echo "$CONTROL_TMP" | while IFS='|' read _F _W; do
        [ -n "$_F" ] && [ -e "$_F" ] || continue
        echo "  set   $(pad24 "$_F") $_W (until reboot)"
        _RS=
        [ -s "$_F" ] && read _RS < "$_F"
        [ -n "$_RS" ] && echo "          $_RS"
    done
    for _P in /mnt/ota/app/* /mnt/ota/app/.[!.]*; do
        [ -e "$_P" ] || continue
        _F=${_P##*/}
        case "$_F" in
            "$SNAME.sh"|Smartphone.sh|AltScreen.sh|*.tar.gz) continue ;;
            *.tar.gz.checksum|*.tar.gz.fileinfo) continue ;;   # install markers (SD card)
        esac
        echo "$CONTROL_FILES" | grep "^$_F|" >/dev/null 2>&1 && continue
        echo "  ?     $(pad24 "$_F") not a known control file"
    done
}

# check_controls - the control files that are set, each with what it is for;
# other files in /mnt/ota/app are listed as not known
check_controls()
{
    echo ""
    echo "--- control files (/mnt/ota/app)"
    _OUT=$(control_lines)
    if [ -n "$_OUT" ]; then echo "$_OUT"; else echo "  (none set)"; fi
    echo ""
    echo "--- crash watch ($CORE_DIR)"
    _CP=
    [ -f "$CW_PID" ] && read _CP < "$CW_PID"
    if [ -n "$_CP" ] && kill -0 "$_CP" 2>/dev/null; then
        echo "  running (pid $_CP)"
    else
        echo "  WARN  not running"
    fi
    [ -f "$CW_LOG" ] && tail -5 "$CW_LOG" | sed 's/^/  /'
}

# ============================================================
# FLAGS: control files from SD/USB at install   (Smartphone.sh flags [folder])
# ============================================================
# install copies every control file found in a "flags" folder on the install
# medium into /mnt/ota/app: empty markers and files with a value alike (the CR
# of Windows line ends removed). The folder is looked for next to this script,
# then at the root of the SD cards / USB sticks (FLAG_DIRS); the first one found
# is used. Only names listed in CONTROL_FILES are copied - "name.txt" counts as
# "name" (Windows hides the extension); anything else (README, Thumbs.db, ._*)
# is skipped and listed. Flags already in /mnt/ota/app that the folder does not
# have are left as they are.
APP_DIR=/mnt/ota/app
FLAG_DIRS="${SF_FLAG_DIRS:-/fs/sda0/flags /fs/sda1/flags /fs/sdb0/flags /fs/sdb1/flags /fs/usb0/flags /fs/usb1/flags /fs/mmc0/flags}"

# flags_dir [folder]: the flags folder to use (empty: none). No case statement:
# called inside $( ) (see control_lines).
flags_dir()
{
    if [ -n "$1" ]; then
        [ -d "$1" ] && echo "$1"
        return 0
    fi
    _FD=${0%/*}
    [ "$_FD" = "$0" ] && _FD=.
    _FD=$(cd "$_FD" 2>/dev/null && pwd)
    if [ -n "$_FD" ] && [ "$_FD" != "$APP_DIR" ] && [ -d "$_FD/flags" ]; then
        echo "$_FD/flags"
        return 0
    fi
    for _FD in $FLAG_DIRS; do
        [ -d "$_FD" ] && { echo "$_FD"; return 0; }
    done
    return 0
}

# copy_nocr <from> <to>: copy without the CR of Windows line ends (tr if the unit
# has it, else line by line in the shell - no printf on the units)
copy_nocr()
{
    # tr only if it really runs (MHI2 H: /bin/tr may be a broken link - "cannot execute")
    if [ "$(echo ab | tr -d b 2>/dev/null)" = a ]; then
        tr -d '\015' < "$1" > "$2"
        return $?
    fi
    if command -v print >/dev/null 2>&1; then _CR=$(print '\r'); else _CR=$(printf '\r'); fi
    : > "$2" || return 1
    while IFS= read -r _CL || [ -n "$_CL" ]; do
        putline "${_CL%"$_CR"}" >> "$2" || return 1
    done < "$1"
    return 0
}

# control_what <name>: the CONTROL_FILES description (empty if not a control file)
control_what()
{
    echo "$CONTROL_FILES" | while IFS='|' read _CF _CW; do
        [ -n "$_CF" ] && [ "$_CF" = "$1" ] && { echo "${_CW:-control file}"; break; }
    done
}

copy_flags()
{
    echo ""
    echo "============================================================"
    echo "FLAGS: control files from a flags folder -> $APP_DIR"
    echo "============================================================"
    _FLD=$(flags_dir "$1")
    if [ -z "$_FLD" ]; then
        if [ -n "$1" ]; then echo "  ERROR: $1 is not a folder"; return 1; fi
        echo "  no flags folder (next to $0, or $FLAG_DIRS) - nothing set"
        return 0
    fi
    echo "  from $_FLD"
    mkdir -p "$APP_DIR" 2>/dev/null
    _NF=0; _NX=0
    for _FP in "$_FLD"/* "$_FLD"/.[!.]*; do
        [ -f "$_FP" ] || continue
        _FN=${_FP##*/}
        _FW=$(control_what "$_FN")
        if [ -z "$_FW" ] && [ "${_FN%.txt}" != "$_FN" ]; then
            _FW=$(control_what "${_FN%.txt}")
            [ -n "$_FW" ] && _FN=${_FN%.txt}
        fi
        if [ -z "$_FW" ]; then
            echo "  skip  ${_FP##*/} (not a known control file)"
            _NX=$((_NX + 1))
            continue
        fi
        _FT="$APP_DIR/$_FN"
        rm -f "$_FT.new"
        if { copy_nocr "$_FP" "$_FT.new" 2>/dev/null || cp "$_FP" "$_FT.new"; } &&
           mv -f "$_FT.new" "$_FT"
        then
            _FV=""
            if [ -s "$_FT" ]; then
                if [ $(( $(wc -l < "$_FT") )) -le 1 ]; then read _FV < "$_FT"; _FV=" = $_FV"
                else _FV=" ($(( $(wc -l < "$_FT") )) lines)"; fi
            fi
            [ "$_FN" != "${_FP##*/}" ] && _FV="$_FV  (from ${_FP##*/})"
            echo "  set   $_FN$_FV - $_FW"
            _NF=$((_NF + 1))
        else
            rm -f "$_FT.new"
            echo "  ERROR could not write $_FT"
        fi
    done
    sync
    echo "  $_NF flag(s) set in $APP_DIR, $_NX skipped"
    return 0
}

# ============================================================
# PREPARE: pack -> /mnt/ota/altscreen/root (+ stock copies)
#
# Everything is built in root.new and only then swapped in, so an
# interrupted prepare never leaves a half tree behind: the old tree (if
# any) stays in use until the new one is complete.
# Refuses while the overlay is active (its links point into the tree).
# ============================================================

# Did a pack change since the tree was prepared? (v5.5)
# Not by time order: the clock starts at 1970 (or an old date) at boot, and a pack copied
# with its PC date is always "newer" than links.txt then - start prepared again right after
# install's prepare and at every boot (A3, 06.12.2026). prepare records each pack's size
# (prepared.txt) and its own date in a stamp file (touch -r); a pack whose date is not equal
# to its stamp's (newer or older) is a new pack. Without a stamp (no touch -r on the unit)
# the size decides. pack_changed: 0 and _PCW = what changed, else 1.
pack_stamp()   # <pack> <stamp>
{
    rm -f "$2"
    [ -f "$1" ] || return 0
    touch -r "$1" "$2" 2>/dev/null || { rm -f "$2"; return 0; }
    # only a stamp with exactly the pack's date counts
    if [ "$1" -nt "$2" ] || [ "$1" -ot "$2" ]; then rm -f "$2"; fi
    return 0
}
pack_changed_1()   # <pack> <key in prepared.txt> <stamp>
{
    [ -f "$1" ] || return 1
    _PB=$(sed -n "s/^$2_bytes=//p" "$PREPF" 2>/dev/null)
    if [ -z "$_PB" ]; then
        _PCW="$1 is not recorded in $PREPF"; return 0
    fi
    if [ -f "$3" ]; then
        if [ "$1" -nt "$3" ] || [ "$1" -ot "$3" ]; then
            _PCW="$1 changed (its date is not the prepared pack's)"; return 0
        fi
        return 1
    fi
    [ "$(( $(wc -c < "$1") ))" = "$_PB" ] && return 1
    _PCW="$1 changed (size)"
    return 0
}
pack_changed()
{
    _PCW=""
    pack_changed_1 "$PACK" pack "$BASE/pack.stamp" && return 0
    pack_changed_1 "$PACK2" pack2 "$BASE/pack2.stamp" && return 0
    return 1
}

prepare_tree()
{
    echo ""
    echo "============================================================"
    echo "$PLAT_NAME PREPARE  $PACK -> $ROOT"
    echo "============================================================"

    if [ ! -f "$PACK" ] && [ ! -f "$PACK2" ]; then
        echo "ERROR: no pack: neither $PACK nor $PACK2 (wireless CarPlay)"
        return 1
    fi
    [ -f "$PACK" ] || echo "no $PACK - not installed"
    [ -f "$PACK2" ] && echo "Wireless CarPlay pack: $PACK2"
    if [ -f "$STATE" ]; then
        echo "ERROR: overlay active - run: $0 stop   (install does this by itself)"
        return 1
    fi
    for _P in $(all_links); do
        if [ -L "$_P" ]; then
            echo "ERROR: $_P is a link (leftover overlay?) - run: $0 stop"
            return 1
        fi
    done

    _NEW="$BASE/root.new"
    case "$BASE" in ""|/) echo "ERROR: BASE='$BASE'"; return 1 ;; esac
    rm -rf "$_NEW" "$BASE/root.old"
    mkdir -p "$_NEW" || { echo "ERROR: cannot create $_NEW"; return 1; }
    : > "$PLOG"

    # Each pack is unpacked into its own empty directory and merged into the new
    # tree file by file: a second archive unpacked over the first one would make
    # tar try to replace directories that are already there. Files in both packs
    # (the dio_manager wrapper, librgi_hook.so) are the same; the later pack wins.
    : > "$BASE/unpacked.txt"
    _STG="$BASE/root.pk"
    for _PK in "$PACK" "$PACK2"; do
        [ -f "$_PK" ] || continue
        # a merged hook pack (libmhi2q_dio.so / libmhi2_ipod.so) is complete: an older second
        # pack would bring its own wrappers and libraries over it (the later pack wins)
        if [ "$_PK" = "$PACK2" ] && [ "$_PK" != "$PACK" ] && [ -f "$_NEW$IMG_MAIN" ]; then
            echo "  NOTE  $PACK is a merged hook pack - $PACK2 not used (delete it)"
            continue
        fi
        case "$_PK" in
            *.tar) _Z="" ;;
            *)     _Z="z" ;;
        esac
        echo "Unpacking $_PK ..."
        rm -rf "$_STG"; mkdir -p "$_STG"
        if ! tar -${_Z}xvf "$_PK" -C "$_STG" >> "$BASE/unpacked.txt" 2>>"$PLOG"; then
            echo "ERROR: tar failed:"
            sed 's/^/  | /' "$PLOG"
            rm -rf "$_NEW" "$_STG"
            return 1
        fi
        _MERR=0
        ( cd "$_STG" && find . -type f ) > "$BASE/.pkfiles"
        while read _F; do
            _F="${_F#./}"
            mkdir -p "$_NEW/${_F%/*}" 2>/dev/null
            rm -f "$_NEW/$_F"
            mv "$_STG/$_F" "$_NEW/$_F" 2>>"$PLOG" || cp -p "$_STG/$_F" "$_NEW/$_F" 2>>"$PLOG" || _MERR=1
        done < "$BASE/.pkfiles"
        rm -rf "$_STG" "$BASE/.pkfiles"
        if [ "$_MERR" = 1 ]; then
            echo "ERROR: could not merge $_PK into the tree:"
            sed 's/^/  | /' "$PLOG"
            rm -rf "$_NEW"
            return 1
        fi
    done
    echo "  $(grep -c . "$BASE/unpacked.txt") entries"

    # HMI startup file, made from this firmware's lsd.jxe (not from a pack)
    rm -f "$_NEW$HMI_STARTUP"                   # an older pack may still carry a copy
    hmi_startup_make "$_NEW"
    [ -n "$_HS" ] && echo "  HMI startup file not made: $_HS (the HMI keeps its own)"

    # local MFi (QC): dio_manager.json with the auth on /dev/i2cmfi (not from a pack)
    rm -f "$_NEW$DIO_JSON" "$_NEW$DIO_JSON.src"     # a pack never carries it
    if [ "$PLAT" = QC ]; then
        local_mfi_make "$_NEW"
        [ -n "$_LM" ] && [ -f "$MFI_FLAG" ] && echo "  local MFi dio_manager.json not made: $_LM (dio_manager keeps the chip)"
    fi

    # mnt/ota/... (wireless CarPlay): linked file by file (see the header)
    : > "$BASE/ota.txt.new"
    if [ -d "$_NEW/mnt/ota" ]; then
        rm -rf "$_NEW/mnt/ota/wcp/pair" "$_NEW/mnt/ota/altscreen" 2>/dev/null
        find "$_NEW/mnt/ota" -type f 2>/dev/null | while read _F; do echo "${_F#$_NEW}"; done > "$BASE/ota.txt.new"
        _NO=0; _NR=0
        while read _D; do
            mkdir -p "${_D%/*}" 2>/dev/null           # real directory: data written there stays
            if [ -f "$_D" ] && [ ! -L "$_D" ]; then   # an old real copy: the tree's file replaces it
                rm -f "$_D" && _NR=$((_NR + 1))
            fi
            _NO=$((_NO + 1))
        done < "$BASE/ota.txt.new"
        echo "  $_NO file(s) under /mnt/ota (wireless CarPlay), linked file by file; $_NR old copies there removed"
    else
        echo "  NOTE  the pack has no mnt/ota/wcp files: the wireless CarPlay part is not in it"
        echo "        (built without manifest_wcp.txt? check: tar -tzf $PACK | grep mnt/ota)"
    fi

    for _P in $LEGACY; do
        [ -e "$_NEW$_P" ] && echo "  NOTE  pack still has $_P - not linked (preload layout keeps it stock), remove it from the pack"
    done

    # Stock copies for the wrappers the pack holds
    : > "$BASE/orig.txt.new"
    _SKIPW=""
    for _PAIR in $ORIG; do
        _P="${_PAIR%%:*}"; _S="${_PAIR#*:}"
        [ -e "$_NEW$_P" ] || continue                 # no wrapper in the pack: stock stays as it is
        _SRC=$(stock_of "$_P" "$_S" "$_NEW$_P")
        if [ -z "$_SRC" ]; then
            echo "  ERROR no stock $_P found (flash, stock/, rgd_real/, .orig: all modded, links or missing)"
            _SKIPW="$_SKIPW $_P"
            continue
        fi
        [ "$_SRC" != "$_P" ] && echo "  NOTE  flash $_P is modded - using $_SRC as stock"
        mkdir -p "$_NEW${_S%/*}"
        # the copy in the current tree, if it is still this stock file: hard
        # link (no data copied) or a local copy; else copy it from flash
        _HOW=""
        if [ -f "$ROOT$_S" ] && [ ! "$_SRC" -nt "$ROOT$_S" ] &&
           [ $(( $(wc -c < "$_SRC") )) -eq $(( $(wc -c < "$ROOT$_S") )) ]; then
            if ln "$ROOT$_S" "$_NEW$_S" 2>/dev/null; then _HOW="kept"
            elif cp -p "$ROOT$_S" "$_NEW$_S" 2>>"$PLOG"; then _HOW="kept (copied)"
            fi
        fi
        if [ -z "$_HOW" ] && cp -p "$_SRC" "$_NEW$_S" 2>>"$PLOG" && same_file "$_SRC" "$_NEW$_S"; then
            _HOW="saved"
        fi
        if [ -n "$_HOW" ] && chmod 0755 "$_NEW$_S"; then
            echo "  $_HOW $_SRC -> $ROOT$_S"
            echo "$_S $_SRC" >> "$BASE/orig.txt.new"
        else
            echo "  ERROR copy $_SRC -> $_NEW$_S failed"
            rm -f "$_NEW$_S"
            _SKIPW="$_SKIPW $_P"
        fi
    done

    # The list start links: stock copies first, then the pack's paths
    : > "$BASE/links.txt.new"
    _NL=0; _NS=0
    # (a saved path whose directory is not on flash - stock/btstack - is
    # reached by linking that directory, which then holds only our copy)
    while read _S _SRC; do
        if [ -d "${_S%/*}" ] || [ -L "${_S%/*}" ]; then _LP="$_S"; else _LP="${_S%/*}"; fi
        grep -qFx "$_LP" "$BASE/links.txt.new" 2>/dev/null && continue
        echo "$_LP" >> "$BASE/links.txt.new"; _NL=$((_NL + 1))
    done < "$BASE/orig.txt.new"
    while read _D; do
        [ -n "$_D" ] && { echo "$_D" >> "$BASE/links.txt.new"; _NL=$((_NL + 1)); }
    done < "$BASE/ota.txt.new"
    rm -f "$BASE/ota.txt.new"
    for _P in $LINKS; do
        [ -e "$_NEW$_P" ] || continue
        case " $_SKIPW " in
            *" $_P "*) echo "  skip  $_P (no stock copy saved)"; _NS=$((_NS + 1)); continue ;;
        esac
        if [ -d "$_NEW$_P" ] && [ -d "$_P" ]; then
            dir_missing "$_P" "$_NEW" > "$BASE/.missing"
            if [ -s "$BASE/.missing" ]; then
                echo "  $_P: $(grep -c . "$BASE/.missing") stock file(s) not in the pack, e.g.:"
                head -5 "$BASE/.missing" | sed 's/^/        /'
                if [ "${SF_FORCE:-0}" != 1 ]; then
                    echo "  skip  $_P (would hide them - SF_FORCE=1 prepare to link anyway)"
                    rm -f "$BASE/.missing"
                    _NS=$((_NS + 1))
                    continue
                fi
            fi
            rm -f "$BASE/.missing"
        fi
        echo "$_P" >> "$BASE/links.txt.new"; _NL=$((_NL + 1))
    done

    # Swap the new tree in
    if [ -d "$ROOT" ]; then
        mv "$ROOT" "$BASE/root.old" || { echo "ERROR: cannot move the old tree"; rm -rf "$_NEW"; return 1; }
    fi
    if ! mv "$_NEW" "$ROOT"; then
        echo "ERROR: cannot move the new tree in place"
        [ -d "$BASE/root.old" ] && mv "$BASE/root.old" "$ROOT"
        return 1
    fi
    mv -f "$BASE/orig.txt.new" "$ORIGF"
    mv -f "$BASE/links.txt.new" "$LINKSF"
    rm -rf "$BASE/root.old"
    {
        echo "pack=$PACK"
        [ -f "$PACK" ] && echo "pack_bytes=$(( $(wc -c < "$PACK") ))"
        [ -f "$PACK2" ] && echo "pack2=$PACK2"
        echo "links=$_NL"
        echo "skipped=$_NS"
        [ -f "$PACK2" ] && echo "pack2_bytes=$(( $(wc -c < "$PACK2") ))"
        _D=$(date 2>/dev/null); [ -n "$_D" ] && echo "date=$_D"
    } > "$PREPF"
    pack_stamp "$PACK" "$BASE/pack.stamp"
    pack_stamp "$PACK2" "$BASE/pack2.stamp"
    sync

    echo ""
    echo "Prepared: $_NL link(s), $_NS skipped. Tree: $ROOT   List: $LINKSF"
    return 0
}


# ============================================================
# STOP
# ============================================================

stop_overlay()
{
    echo ""
    echo "============================================================"
    echo "$PLAT_NAME OVERLAY STOP"
    echo "============================================================"

    mode_ok stop || return 1

    rm -f "$MARKER" "$OLD_MARKER" "$FEATURES"
    stop_crashwatch
    stop_renderer
    stop_cursor_ring
    stop_aaw
    stop_wcp
    [ -L "$WIFI_NVDRV" ] && rm -f "$WIFI_NVDRV"      # a Wi-Fi boot link still there

    # Only paths that are OUR links are removed - never a real file.
    N=0
    for P in $(all_links); do
        if is_our_link "$P"; then
            rm -f "$P" 2>/dev/null
            if [ -L "$P" ]; then
                echo "  ERROR could not remove link $P"
            else
                echo "  unlinked $P"
                N=$((N + 1))
            fi
        fi
    done

    # A RAM tree left by an older version of this script
    if [ -d "$OLD_RD/mnt" ] && [ -d "$OLD_RD/.sf" ]; then
        rm -rf "$OLD_RD/mnt" "$OLD_RD/.sf" && echo "  removed the old RAM tree $OLD_RD/mnt"
    fi

    rm -f "$STATE"

    echo ""
    echo "Links removed: $N (the prepared tree $ROOT stays)."
    echo "New starts of the services use the stock files; processes already"
    echo "running keep their files until restarted (or reboot)."
}


# ============================================================
# START: links only
# ============================================================

start_main()
{
    echo ""
    echo "============================================================"
    echo "$PLAT_NAME OVERLAY START"
    echo "============================================================"

    # swdl: nothing linked; the marker gets status=<mode> so lsd.sh
    # does not wait out its timeout
    if ! mode_ok start; then
        SF_RESULT="$MMI_MODE"
        return 0
    fi

    if [ -f "$DISABLE" ]; then
        echo "Disabled ($DISABLE exists) - nothing done."
        SF_RESULT=disabled
        return 0
    fi

    if [ -f "$STATE" ]; then
        echo "ERROR: overlay already active. Run: $0 stop"
        return 1
    fi

    : > "$LOG"

    wifi_boot                   # NVIDIA: the Wi-Fi driver link before start_wlan mounts it

    # Not prepared yet, or a newer pack: prepare once (this boot is slower)
    if [ ! -f "$LINKSF" ] || [ ! -d "$ROOT" ]; then
        echo "No prepared tree - preparing from $PACK"
        prepare_tree || return 1
    elif pack_changed; then
        echo "$_PCW - preparing again"
        prepare_tree || return 1
    fi

    # Firmware brought a newer stock file than our copy: copy it again
    # (shell test only - no process unless something changed)
    while read _S _SRC; do
        [ -n "$_S" ] || continue
        if [ -f "$_SRC" ] && [ ! -L "$_SRC" ] && [ "$_SRC" -nt "$ROOT$_S" ]; then
            if grep -E "$MOD_TAGS" "$_SRC" >/dev/null 2>&1; then
                echo "  WARN  $_SRC is newer than the saved stock but is a wrapper - kept the old copy"
            elif cp -p "$_SRC" "$ROOT$_S.new" 2>>"$LOG" && chmod 0755 "$ROOT$_S.new" && mv -f "$ROOT$_S.new" "$ROOT$_S"; then
                echo "  stock $_SRC changed (firmware?) - saved again"
            else
                rm -f "$ROOT$_S.new"
                echo "  ERROR could not refresh $ROOT$_S from $_SRC"
            fi
        fi
    done < "$ORIGF"

    # Leftover links (state file lost) - refuse, as before
    LEFT=0
    while read P; do
        [ -L "$P" ] && { echo "ERROR: $P is already a link"; LEFT=1; }
    done < "$LINKSF"
    [ "$LEFT" = 0 ] || { echo "Run: $0 stop"; return 1; }

    # Data directories under /mnt/ota (e.g. /mnt/ota/wcp: pairing data,
    # btmac.last) must be REAL directories: made here, before the links, in
    # case they were never there (new unit) or were deleted in a clean-up.
    # After the links exist, the path manager shows such a directory even
    # when the file system has none, and a mkdir there would not create it.
    while read P; do
        case "$P" in /mnt/ota/*) mkdir -p "${P%/*}" 2>/dev/null ;; esac
    done < "$LINKSF"

    # Which parts are installed (a path of theirs in the list) and switched on
    HAVE_ALT=0; HAVE_RGI=0; HAVE_WCP=0; HAVE_AAW=0; HAVE_SPA=0
    while read P; do
        feature_of "$P"
        case "$_FT" in altscreen) HAVE_ALT=1 ;; rgi|rgilib|hmi) HAVE_RGI=1 ;; wcp) HAVE_WCP=1 ;; aaw) HAVE_AAW=1 ;; spa) HAVE_SPA=1 ;; esac
    done < "$LINKSF"
    ON_ALT=$HAVE_ALT; ON_RGI=$HAVE_RGI; ON_WCP=$HAVE_WCP; ON_AAW=$HAVE_AAW
    # v5.7 U4: the spa part only on a car that has it ready (spa_off: the wrapper, per connection)
    ON_SPA=$HAVE_SPA
    if [ "$HAVE_SPA" = 1 ] && ! spa_ready; then ON_SPA=0; fi
    [ -f /mnt/ota/app/altscreen_off ] && ON_ALT=0
    [ -f /mnt/ota/app/rgi_off ] && ON_RGI=0
    [ -f /mnt/ota/app/wcp_off ] && ON_WCP=0
    [ -f /mnt/ota/app/aaw_off ] && ON_AAW=0
    # v5.7 W6b2: the touch cursor (QC) - only while the display manager has the blend fix (patchdm)
    ON_CURSOR=0
    if [ "$PLAT" = QC ] && [ "$ON_RGI" = 1 ] && dm_state && [ "$_DMST" = patched ]; then ON_CURSOR=1; fi
    # v5.7 N1: NVIDIA - only the ring window test: its own word "cursor_ring", read by the 3346
    # AltScreen HMI alone (it makes displayable 97); the A3 HMI and the QC parts read "cursor"
    # (5.7 #78: the program looked for in the prepared tree - the links are made only after this)
    # 5.7 #110: the A3 too - its HMI (java/q, as the QC trains') reads "cursor" for the menu's Touchpad rows and
    # Android Auto's cursor: with the switch NVIDIA lists both words (the 3346's HMI reads "cursor_ring" only)
    # 5.7 #114: the switch is /mnt/ota/app/cursor_ring (the old name cursor_ring_test taken over here)
    cring_switch_rename
    ON_CRING=0
    if [ "$PLAT" = NV ] && [ "$ON_ALT" = 1 ] && [ -f "$CRING_SW" ] \
       && { [ -f "$ROOT$RGI_DIR/cursor_ring" ] || [ -f "$RGI_DIR/cursor_ring" ]; }; then ON_CRING=1; ON_CURSOR=1; fi
    # v5.7 #105: QC - with the cursor part the ring is the ring program's (mhi2q/cursor_ring: LuKa's overlay in its
    # own process, for CarPlay and Android Auto - the rgi hook's runs only in the CarPlay receiver); the hook then
    # leaves its own overlay off. /mnt/ota/app/cursor_ring_off: not listed - the hook's ring again (CarPlay only).
    if [ "$PLAT" = QC ] && [ "$ON_CURSOR" = 1 ] && [ ! -f /mnt/ota/app/cursor_ring_off ] \
       && { [ -f "$ROOT$RGI_DIR/cursor_ring" ] || [ -f "$RGI_DIR/cursor_ring" ]; }; then ON_CRING=1; fi
    _F="v3"
    [ "$ON_ALT" = 1 ] && _F="$_F altscreen"
    [ "$ON_RGI" = 1 ] && _F="$_F rgi"
    [ "$ON_WCP" = 1 ] && _F="$_F wcp"
    [ "$ON_AAW" = 1 ] && _F="$_F aaw"
    [ "$ON_SPA" = 1 ] && _F="$_F spa"
    [ "$ON_CURSOR" = 1 ] && _F="$_F cursor"
    [ "$ON_CRING" = 1 ] && _F="$_F cursor_ring"
    echo "$_F" > "$FEATURES"
    [ "$HAVE_ALT" = 1 ] && { [ "$ON_ALT" = 1 ] && echo "AltScreen (phone map in the cluster): on" || echo "AltScreen: off (/mnt/ota/app/altscreen_off)"; }
    [ "$HAVE_RGI" = 1 ] && { [ "$ON_RGI" = 1 ] && echo "RGI (route guidance in the cluster): on" || echo "RGI: off (/mnt/ota/app/rgi_off)"; }
    [ "$ON_CRING" = 1 ] && [ "$PLAT" = NV ] && echo "Touch cursor (NVIDIA 3346 / A3, $CRING_SW): ring daemon + window 97 in the CarPlay screen - $0 cursortest demo"
    [ "$ON_CRING" = 1 ] && [ "$PLAT" = QC ] && echo "Touch cursor ring: the ring program cursor_ring (window 97, CarPlay and Android Auto) - $0 cursortest demo"
    [ "$HAVE_WCP" = 1 ] && { [ "$ON_WCP" = 1 ] && echo "Wireless CarPlay: on" || echo "Wireless CarPlay: off (/mnt/ota/app/wcp_off)"; }
    if [ "$HAVE_SPA" = 1 ]; then
        if [ "$ON_SPA" = 0 ]; then echo "Surround (spa): not active - $SPA_WHY"
        elif [ -f /mnt/ota/app/spa_off ]; then echo "Surround (spa): ready, switched off (/mnt/ota/app/spa_off) - stock CarPlay audio"
        else echo "Surround (spa): on"
        fi
    fi
    if [ "$HAVE_AAW" = 1 ]; then
        if [ "$ON_AAW" = 0 ]; then echo "Wireless Android Auto: off (/mnt/ota/app/aaw_off)"
        elif [ "$ON_WCP" = 1 ]; then echo "Wireless Android Auto: on"
        elif grep -qFx ${IMG_P}bt.so "$LINKSF" 2>/dev/null; then
            echo "Wireless Android Auto: on (without wireless CarPlay: ${IMG_P##*/}bt.so has the Bluetooth channel)"
        else echo "Wireless Android Auto: on, but the wireless part is off/missing - no Bluetooth handshake (bench use only)"
        fi
    fi
    if grep -qFx "$IMG_MAIN" "$LINKSF" 2>/dev/null; then
        if [ -f /mnt/ota/app/hook_legacy ]; then
            echo "Hook: separate libraries (/mnt/ota/app/hook_legacy) - the ${IMG_P##*/}* images are not used"
        else
            echo "Hook: merged images (${IMG_P##*/}*.so)"
        fi
    fi

    if [ "$PLAT" = QC ] && grep -qFx "$MFI_SHIM" "$LINKSF" 2>/dev/null; then
        if [ -f "$MFI_FLAG" ]; then
            echo "Local MFi: on ($MFI_FLAG)"
            local_mfi_links             # v5.4: the json too, also when the menu set the control file
        else echo "Local MFi: in the pack, not installed (no $MFI_FLAG) - dio_manager uses the chip"; fi
    fi

    # The links
    : > "$STATE"
    NLINK=0
    NSKIP=0
    NOFF=0
    while read P; do
        [ -n "$P" ] || continue
        feature_of "$P"
        if { [ "$_FT" = altscreen ] && [ "$ON_ALT" = 0 ]; } ||
           { [ "$_FT" = rgi ] && [ "$ON_RGI" = 0 ]; } ||
           { [ "$_FT" = rgilib ] && [ "$ON_RGI" = 0 ] && [ "$ON_WCP" = 0 ]; } ||
           { [ "$_FT" = hmi ] && [ "$ON_RGI" = 0 ] && [ "$ON_ALT" = 0 ]; } ||
           { [ "$_FT" = wcp ] && [ "$ON_WCP" = 0 ]; } ||
           { [ "$_FT" = aaw ] && [ "$ON_AAW" = 0 ]; } ||
           { [ "$_FT" = wifi ] && [ "$ON_WCP" = 0 ] && [ "$ON_AAW" = 0 ]; } ||
           { [ "$_FT" = mfi ] && { [ ! -f "$MFI_FLAG" ] || [ "$PLAT" != QC ]; }; } ||
           { [ "$_FT" = spa ] && [ "$ON_SPA" = 0 ]; } ||
           { [ "$_FT" = shared ] && [ "$ON_ALT" = 0 ] && [ "$ON_RGI" = 0 ] && [ "$ON_WCP" = 0 ] && [ "$ON_AAW" = 0 ] && [ "$ON_SPA" = 0 ]; }; then
            NOFF=$((NOFF + 1))
            continue
        fi
        if [ "$P" = "$HMI_STARTUP" ]; then
            if [ -f /mnt/ota/app/hmi_startup_off ]; then
                _HS="switched off (/mnt/ota/app/hmi_startup_off)"
            else
                hmi_startup_make "$ROOT"            # again if the firmware's file changed
            fi
            if [ -n "$_HS" ]; then
                echo "  stock HMI startup file: $_HS"
                NOFF=$((NOFF + 1))
                continue
            fi
        fi
        if [ "$P" = "$DIO_JSON" ]; then
            local_mfi_make "$ROOT"                  # again if the firmware's file changed
            if [ -n "$_LM" ]; then
                echo "  stock $DIO_JSON (MFi chip on /dev/i2c8): $_LM"
                NOFF=$((NOFF + 1))
                continue
            fi
            [ -e "$MFI_DEV" ] || echo "  NOTE  $DIO_JSON linked (auth on $MFI_DEV), but $MFI_DEV is not there yet - $MFI_SHIM must run before dio_manager"
        fi
        if [ ! -e "$ROOT$P" ]; then
            echo "  skip  $P (not in $ROOT - run: $0 prepare)"
            NSKIP=$((NSKIP + 1))
        elif ln -sP "$ROOT$P" "$P" 2>>"$LOG"; then
            echo "$P" >> "$STATE"
            NLINK=$((NLINK + 1))
        else
            echo "  ERROR ln -sP $P failed"
            NSKIP=$((NSKIP + 1))
        fi
    done < "$LINKSF"
    for P in $ESO_ALIAS; do eso_alias "$P"; done

    _OFFT=""
    [ "$NOFF" -gt 0 ] && _OFFT=", $NOFF of a switched-off part"
    echo "  $NLINK link(s), $NSKIP skipped$_OFFT   (tree $ROOT)"

    start_renderer
    start_cursor_ring
    start_wcp
    start_aaw
    start_crashwatch
}


start_overlay()
{
    rm -f "$MARKER" "$OLD_MARKER"
    _T0=${SECONDS:-}
    SF_RESULT=""

    start_main
    _RC=$?

    if [ -z "$SF_RESULT" ]; then
        if [ "$_RC" = 0 ]; then SF_RESULT=ok; else SF_RESULT=failed; fi
    fi

    if [ -n "$_T0" ] && [ -n "$SECONDS" ]; then
        _DT=$((SECONDS - _T0))
    else
        _DT="?"
    fi

    {
        echo "status=$SF_RESULT"
        echo "seconds=$_DT"
        echo "links=${NLINK:-0}"
        echo "skipped=${NSKIP:-0}"
        _D=$(date 2>/dev/null)
        [ -n "$_D" ] && echo "date=$_D"
    } > "$MARKER.tmp.$$"
    # lsd.sh only waits for the file to exist, so it may be written in place. A rename
    # in /tmp (/dev/shmem) is not possible on every unit (MHI2 H: the .tmp file stayed
    # and the boot hook wrote status=skipped instead) - then it is copied.
    mv -f "$MARKER.tmp.$$" "$MARKER" 2>/dev/null ||
        { cat "$MARKER.tmp.$$" > "$MARKER"; rm -f "$MARKER.tmp.$$"; }

    echo "Marker   : $MARKER (status=$SF_RESULT, ${_DT} s)"
    return $_RC
}


# ============================================================
# BOOT HOOK (install / uninstall)
#
# The stock servicemgrmibhigh is kept as servicemgrmibhigh.orig and
# replaced by a small wrapper that:
#   0. skips everything when the MMI is not in normal mode (swdl)
#   1. checks the off switch - /mnt/ota/app/.sf_disable (sticky), or an
#      sf_disable file on SD/USB, which creates /mnt/ota/app/.sf_disable
#   2. runs "Smartphone.sh start" (links in place before any service starts)
#   3. execs the stock servicemgrmibhigh.orig
# and lsd.sh gets "waitfor /tmp/SmartphoneStarted 20", so the HMI
# starts only after the links are in place.
# The off-switch path is written into the hook at install time
# (STOP=...): after changing SF_DISABLE, run install again.
# Turn the mods back on:  rm /mnt/ota/app/.sf_disable  (then reboot)
# ============================================================

SVC=/mnt/app/eso/bin/servicemgrmibhigh
SVC_ORIG="$SVC.orig"
HOOK_TAG="Smartphone boot hook"
HOOK_LOG=/tmp/Smartphone_boot.log      # before v5.6: /tmp/AltScreen_boot.log
HOOK_SCRIPT="${SF_SCRIPT:-/mnt/ota/app/$SNAME.sh}"   # v5.6: under this script's own name

# Our hook, or an older one (AltScreen.sh before v5.6, runNV.sh / runQC.sh): install rewrites
# those in place (servicemgrmibhigh.orig kept) so they call HOOK_SCRIPT.
is_hook() { grep -E "(Smartphone|AltScreen|run(NV|QC)) boot hook" "$1" >/dev/null 2>&1; }

# A plausible stock binary: present, not tiny, not our wrapper
is_stock_bin()
{
    [ -f "$1" ] || return 1
    is_hook "$1" && return 1
    [ $(( $(wc -c < "$1") )) -gt 65536 ]
}

write_hook()
{
    {
        echo '#!/bin/sh'
        echo "## $HOOK_TAG - written by $SNAME.sh install, removed by $SNAME.sh uninstall"
        echo "NV=$HOOK_SCRIPT"
        echo "MARKER=$MARKER"
        echo "LOG=$HOOK_LOG"
        echo "STOP=$DISABLE"
        cat <<'HOOK'
ORIG=/mnt/app/eso/bin/servicemgrmibhigh.orig

# lsd.sh waits for $MARKER: leave it on every path, so the HMI never
# sits out the whole timeout when the mods are off.
mark() { [ -f "$MARKER" ] || echo "status=$1" > "$MARKER" 2>/dev/null; }

# 0. Software download (swdl) mode: no mods, stock start only.
RUN_MODE=""
[ -r /dev/ooc/startup ] && read RUN_MODE < /dev/ooc/startup
case "$RUN_MODE" in
    normal|"") ;;
    *) mark "$RUN_MODE"; exec "$ORIG" "$@" ;;
esac

# 1. Off switches first: with one set, no mod is started.
#    $STOP is sticky - delete it to turn the mods back on.
[ -f "$STOP" ] && { mark stopped; exec "$ORIG" "$@"; }
for d in /fs/sda0 /fs/sda1 /fs/usb0 /fs/usb1 /fs/mmc0; do
    if [ -f "$d/sf_disable" ]; then
        echo stopped > "$STOP" 2>/dev/null
        sync 2>/dev/null
        mark stopped
        exec "$ORIG" "$@"
    fi
done

# 2. Mods: the links must exist before servicemgr starts the services.
if [ -f "$NV" ]; then
    /bin/sh "$NV" start > "$LOG" 2>&1
    echo "$NV start returned $?" >> "$LOG"
fi

# 3. Stock service manager (marker only if start did not write one)
mark skipped
exec "$ORIG" "$@"
HOOK
    } > "$1"
}

# ------------------------------------------------------------
# lsd.sh: wait for the marker before the HMI starts
#   "waitfor /tmp/SmartphoneStarted 20" right after the
#   "## Path setup:" / "##" comment block. Stock copy kept once
#   as lsd.sh.rgi-stock; uninstall removes just that line.
#   v5.6: the line of the old marker (waitfor /tmp/AltScreenStarted)
#   is taken out at install - nobody writes that marker any more, so
#   it would hold the HMI back for the whole timeout at every boot -
#   and by uninstall.
# ------------------------------------------------------------

LSD=/mnt/app/eso/hmi/lsd/lsd.sh
LSD_WAIT="${SF_LSD_WAIT:-20}"
LSD_LINE="waitfor $MARKER $LSD_WAIT"

lsd_patched() { grep -q "^waitfor $MARKER" "$LSD" 2>/dev/null; }
lsd_old()     { [ "$OLD_MARKER" != "$MARKER" ] && grep -q "^waitfor $OLD_MARKER" "$LSD" 2>/dev/null; }

# stdin -> stdout with LSD_LINE after the "## Path setup:" block;
# fails (and nothing is written back) if the block is not found
lsd_add_filter()
{
    _ST=0
    while IFS= read -r _L || [ -n "$_L" ]; do
        putline "$_L"
        case "$_ST" in
            0) case "$_L" in "## Path setup:"*) _ST=1 ;; esac ;;
            1) if [ "${_L%% }" = "##" ]; then putline "$LSD_LINE"; _ST=2; fi ;;
        esac
    done
    [ "$_ST" = 2 ]
}

# stdin -> stdout without our waitfor line (and the old marker's)
lsd_del_filter()
{
    while IFS= read -r _L || [ -n "$_L" ]; do
        case "$_L" in "waitfor $MARKER"*|"waitfor $OLD_MARKER"*) continue ;; esac
        putline "$_L"
    done
    return 0
}

# stdin -> stdout without the old marker's waitfor line only
lsd_del_old_filter()
{
    while IFS= read -r _L || [ -n "$_L" ]; do
        case "$_L" in "waitfor $OLD_MARKER"*) [ "$OLD_MARKER" != "$MARKER" ] && continue ;; esac
        putline "$_L"
    done
    return 0
}

# Rewrite $LSD through filter $1: temp file with the same mode, then mv
lsd_rewrite()
{
    cp -p "$LSD" "$LSD.new" || return 1
    if "$1" < "$LSD" > "$LSD.tmp" && cat "$LSD.tmp" > "$LSD.new" &&
       mv -f "$LSD.new" "$LSD"
    then
        _R=0
    else
        _R=1
    fi
    rm -f "$LSD.tmp" "$LSD.new"
    return $_R
}

lsd_install()
{
    [ -f "$LSD" ] || { echo "  WARN  $LSD not found - no wait added"; return 1; }
    if lsd_old; then
        if lsd_rewrite lsd_del_old_filter && ! lsd_old; then
            echo "  removed the old 'waitfor $OLD_MARKER' from $LSD"
        else
            echo "  ERROR could not remove the old 'waitfor $OLD_MARKER' from $LSD"
            return 1
        fi
    fi
    if lsd_patched; then
        echo "  ok    $LSD already waits for $MARKER"
        return 0
    fi
    if [ ! -f "$LSD.rgi-stock" ]; then
        cp -p "$LSD" "$LSD.rgi-stock" || { echo "  ERROR backup of $LSD failed"; return 1; }
    fi
    if lsd_rewrite lsd_add_filter && lsd_patched; then
        echo "  added '$LSD_LINE' to $LSD"
    else
        echo "  ERROR no '## Path setup:' / '##' block in $LSD - left unchanged"
        return 1
    fi
}

lsd_uninstall()
{
    lsd_patched || lsd_old || return 0
    if lsd_rewrite lsd_del_filter && ! lsd_patched && ! lsd_old; then
        rm -f "$LSD.rgi-stock"
        echo "  removed the wait from $LSD"
    else
        echo "  ERROR could not remove the wait from $LSD"
        return 1
    fi
}

# Copy this script to $HOOK_SCRIPT, the path the boot hook runs.
# Temp file + mv: safe even when it is run from $HOOK_SCRIPT itself
# (the running shell keeps reading the old copy).
self_install()
{
    case "$0" in
        /*) _SELF="$0" ;;
        *)  _SELF="$PWD/$0" ;;
    esac
    if [ ! -f "$_SELF" ]; then
        echo "  WARN  cannot find this script ($0) - $HOOK_SCRIPT not updated"
        return 1
    fi
    if [ "$_SELF" -ef "$HOOK_SCRIPT" ] 2>/dev/null; then
        echo "  ok    $HOOK_SCRIPT is this script"
        return 0
    fi
    if mkdir -p "${HOOK_SCRIPT%/*}" &&
       cp "$_SELF" "$HOOK_SCRIPT.new" && chmod 0755 "$HOOK_SCRIPT.new" &&
       same_file "$_SELF" "$HOOK_SCRIPT.new" && mv -f "$HOOK_SCRIPT.new" "$HOOK_SCRIPT"
    then
        echo "  copied $_SELF -> $HOOK_SCRIPT"
    else
        rm -f "$HOOK_SCRIPT.new"
        echo "  ERROR could not copy $_SELF to $HOOK_SCRIPT"
        return 1
    fi
}

install_hook()
{
    echo ""
    echo "============================================================"
    echo "INSTALL BOOT HOOK  ($SVC)"
    echo "============================================================"

    [ -f "$SVC" ] || { echo "ERROR: $SVC not found"; return 1; }

    # The tree first: unpack the pack and save the stock binaries
    _WAS_ACTIVE=0
    if [ -f "$STATE" ]; then
        echo "Overlay active - stopping it for the prepare, starting it again afterwards"
        stop_overlay
        _WAS_ACTIVE=1
    fi
    prepare_tree || { echo "ERROR: prepare failed - boot hook not changed"; [ "$_WAS_ACTIVE" = 1 ] && start_overlay; return 1; }
    [ "$_WAS_ACTIVE" = 1 ] && start_overlay

    self_install
    [ -f "$HOOK_SCRIPT" ] || echo "WARN: $HOOK_SCRIPT not found - the hook will skip start until it exists"
    # v5.6: a copy under the other name (Smartphone.sh / the old AltScreen.sh) is not run any more
    for _ON in AltScreen Smartphone; do
        [ "$_ON" = "$SNAME" ] && continue
        [ -f "/mnt/ota/app/$_ON.sh" ] &&
            echo "NOTE: /mnt/ota/app/$_ON.sh (and its $_ON.tar.gz) from an install under that name stays, unused - the hook runs $HOOK_SCRIPT"
    done

    if is_hook "$SVC"; then
        is_stock_bin "$SVC_ORIG" || {
            echo "ERROR: $SVC is already the hook, but $SVC_ORIG is missing or not a binary."
            echo "Restore the stock servicemgrmibhigh by hand first."
            return 1
        }
        echo "Hook already installed - rewriting the hook only, $SVC_ORIG kept."
        _SAVE=0
    else
        is_stock_bin "$SVC" || { echo "ERROR: $SVC does not look like the stock binary"; return 1; }
        [ -f "$SVC_ORIG" ] && echo "NOTE: replacing the old $SVC_ORIG (firmware updated?)"
        _SAVE=1
    fi

    mount -uw /mnt/app 2>/dev/null
    touch "$SVC.rwtest" 2>/dev/null && rm -f "$SVC.rwtest" || {
        echo "ERROR: /mnt/app is not writable"
        return 1
    }

    _OK=1

    # Each file is written next to its target and then renamed (mv),
    # so a power loss never leaves a half-written servicemgrmibhigh.
    if [ "$_SAVE" = 1 ]; then
        if cp "$SVC" "$SVC_ORIG.new" && chmod 0755 "$SVC_ORIG.new" &&
           same_file "$SVC" "$SVC_ORIG.new" && mv -f "$SVC_ORIG.new" "$SVC_ORIG"
        then
            echo "  saved $SVC -> $SVC_ORIG"
        else
            echo "  ERROR saving $SVC_ORIG - nothing changed"
            rm -f "$SVC_ORIG.new"
            _OK=0
        fi
    fi

    if [ "$_OK" = 1 ]; then
        if write_hook "$SVC.new" && chmod 0755 "$SVC.new" && is_hook "$SVC.new" &&
           mv -f "$SVC.new" "$SVC"
        then
            echo "  hook written to $SVC"
        else
            echo "  ERROR writing the hook - $SVC unchanged"
            rm -f "$SVC.new"
            _OK=0
        fi
    fi

    # Only with a working hook: the hook is what writes the marker.
    [ "$_OK" = 1 ] && lsd_install

    sync
    mount -ur /mnt/app 2>/dev/null

    [ "$_OK" = 1 ] || return 1

    # Wireless CarPlay needs the car's Wi-Fi as access point; the MMI can switch it
    # off. Ask the HMI (WCP.jar, WlanAutoOn) to switch it on once at the next start.
    # "always" in the file instead = at every start; the file is left alone if set.
    _HW=0
    while read _P; do
        feature_of "$_P"
        case "$_FT" in wcp|wifi) _HW=1; break ;; esac
    done < "$LINKSF" 2>/dev/null
    if [ "$_HW" = 1 ] && [ ! -f /mnt/ota/app/wcp_wifi_on ]; then
        : > /mnt/ota/app/wcp_wifi_on && echo "Wi-Fi: switched on once at the next start (/mnt/ota/app/wcp_wifi_on)"
    fi

    if [ ! -f /mnt/ota/app/aa_cluster.daynight ]; then
        : > /mnt/ota/app/aa_cluster.daynight && echo "AA theme follows day/night (/mnt/ota/app/aa_cluster.daynight)"
    fi

    if [ ! -f /mnt/ota/app/wcp_keep_ipv6 ]; then
        : > /mnt/ota/app/wcp_keep_ipv6 && echo "Keep ipv6 add on WiFi (slow startup otherwise)"
    fi

    echo ""
    echo "Installed ($PLAT_NAME). Next boot runs: $HOOK_SCRIPT start   (log: $HOOK_LOG)"
    echo "Prepared tree: $ROOT (a newer pack is prepared again by start; or: $0 prepare)"
    echo "Off switch: $DISABLE (sticky), or sf_disable on SD/USB at boot"
}

uninstall_hook()
{
    echo ""
    echo "============================================================"
    echo "UNINSTALL BOOT HOOK  ($SVC)"
    echo "============================================================"

    if is_hook "$SVC" && ! is_stock_bin "$SVC_ORIG"; then
        echo "ERROR: $SVC_ORIG missing or not a binary - nothing changed."
        return 1
    fi

    mount -uw /mnt/app 2>/dev/null
    _OK=1

    # lsd.sh first: without the hook nobody writes the marker
    lsd_uninstall || _OK=0

    if is_hook "$SVC"; then
        if cp "$SVC_ORIG" "$SVC.new" && chmod 0755 "$SVC.new" &&
           same_file "$SVC_ORIG" "$SVC.new" && mv -f "$SVC.new" "$SVC"
        then
            rm -f "$SVC_ORIG"
            echo "  restored stock $SVC"
        else
            rm -f "$SVC.new"
            echo "  ERROR restoring $SVC - hook left in place"
            _OK=0
        fi
    else
        echo "  hook not installed"
    fi

    sync
    mount -ur /mnt/app 2>/dev/null
    [ "$_OK" = 1 ] && echo "Uninstalled. Reboot for a stock start. (The prepared tree $BASE stays: $0 purge)"
}


# ============================================================
# CHECK / FIREWALL
# ============================================================
#
#   Smartphone.sh check      links, files, firewall and processes, read-only
#   Smartphone.sh fixfw      allow the cluster-screen port on carplay0 in the pf
#                       files (stock allows 6030 only; the alt-screen stream
#                       uses 6031).  PERSISTENT change in $SF_FW_DIR - stock
#                       copy kept once as <file>.rgi-stock.  Reboot to load.
#   Smartphone.sh restorefw  put the stock pf files back
#   Smartphone.sh ltefix     optional: the Wi-Fi hotspot's devices to the internet over
#                       LTE (pf.ecm0.conf only, see fix_lte).  Reboot to load.
#   Smartphone.sh restorelte take ltefix back
#
# If the unit keeps its pf files elsewhere:
#   SF_FW_DIR=/path Smartphone.sh check

FW_DIR="${SF_FW_DIR:-/mnt/system/etc}"
# pf.conf and every pf.<if>.conf (pf.ecm0, pf.mlan0, pf.ppp0, ...); files without a
# carplay0 tcp port rule are reported and left alone.
fw_files()
{
    for _FF in "$FW_DIR"/pf.conf "$FW_DIR"/pf.*.conf; do
        [ -f "$_FF" ] && echo "${_FF##*/}"
    done
}
FW_TAG="RGI fixfw"

ALT_PORT=6031
[ -f /tmp/altscreen_port ] && read ALT_PORT < /tmp/altscreen_port

N_OK=0; N_WARN=0; N_FAIL=0
ok()   { echo "  OK    $*"; N_OK=$((N_OK + 1)); }
warn() { echo "  WARN  $*"; N_WARN=$((N_WARN + 1)); }
fail() { echo "  FAIL  $*"; N_FAIL=$((N_FAIL + 1)); }

# True if port $2 is inside the "{ ... }" list of pf rule line $1
# (single ports and A:B ranges).
port_in_rule()
{
    _PR_L="$1"; _PR_P="$2"
    case "$_PR_L" in *"{"*"}"*) ;; *) return 1 ;; esac
    _PR_LIST=${_PR_L#*\{}
    _PR_LIST=${_PR_LIST%%\}*}
    _PR_IFS=$IFS
    IFS=', '
    for _PR_T in $_PR_LIST; do
        case "$_PR_T" in
            *:*) _PR_LO=${_PR_T%%:*}; _PR_HI=${_PR_T#*:}
                 if [ "$_PR_P" -ge "$_PR_LO" ] 2>/dev/null && [ "$_PR_P" -le "$_PR_HI" ] 2>/dev/null; then
                     IFS=$_PR_IFS; return 0
                 fi ;;
            *)   if [ "$_PR_T" = "$_PR_P" ]; then IFS=$_PR_IFS; return 0; fi ;;
        esac
    done
    IFS=$_PR_IFS
    return 1
}

# Write $1 plus a newline exactly as it is (no escape processing - pf
# files can end lines with "\"). printf is missing on the unit, so the
# ksh builtin "print -r" is used; printf only where print is not there.
if command -v print >/dev/null 2>&1; then
    putline() { print -r -- "$1"; }
else
    putline() { printf '%s\n' "$1"; }
fi

# The "pass in quick on carplay0 proto tcp ... port { ... }" line of file $1
fw_rule_line()
{
    grep 'carplay0' "$1" 2>/dev/null | grep 'proto tcp' | grep 'port {' | head -1
}

check_firewall()
{
    echo ""
    echo "--- firewall (carplay0, tcp port $ALT_PORT) ---"
    _ANY=0
    for _F in $(fw_files); do
        _P="$FW_DIR/$_F"
        [ -f "$_P" ] || continue
        _ANY=1
        _LINE=$(fw_rule_line "$_P")
        if [ -z "$_LINE" ]; then
            warn "$_P: no carplay0 tcp port rule found"
        elif port_in_rule "$_LINE" "$ALT_PORT"; then
            ok "$_P allows $ALT_PORT"
        else
            fail "$_P does NOT allow $ALT_PORT  ->  $0 fixfw"
        fi
        [ -f "$_P.rgi-stock" ] && echo "        (stock copy: $_P.rgi-stock)"
    done
    [ "$_ANY" = 1 ] || warn "no pf files in $FW_DIR (set SF_FW_DIR)"

    if command -v pfctl >/dev/null 2>&1; then
        _R=$(pfctl -s rules 2>/dev/null | grep carplay0 | grep -c "$ALT_PORT")
        if [ "$_R" -gt 0 ]; then
            ok "loaded pf rules mention $ALT_PORT"
        else
            warn "loaded pf rules do not mention $ALT_PORT (files fixed? -> reboot)"
        fi
    fi
}

fix_firewall()
{
    echo ""
    echo "============================================================"
    echo "pf: allow tcp $ALT_PORT on carplay0  ($FW_DIR)"
    echo "============================================================"
    mount -uw /mnt/system 2>/dev/null
    _CHANGED=0
    for _F in $(fw_files); do
        _P="$FW_DIR/$_F"
        [ -f "$_P" ] || continue
        _LINE=$(fw_rule_line "$_P")
        if [ -z "$_LINE" ]; then
            echo "  skip $_P (no carplay0 tcp port rule)"; continue
        fi
        if port_in_rule "$_LINE" "$ALT_PORT"; then
            echo "  ok   $_P already allows $ALT_PORT"; continue
        fi
        if [ ! -f "$_P.rgi-stock" ]; then
            cp -p "$_P" "$_P.rgi-stock" || { echo "  ERROR: backup of $_P failed"; return 1; }
        fi
        _TMP="$_P.rgi-new.$$"
        : > "$_TMP" || { echo "  ERROR: cannot write $_TMP"; return 1; }
        _DONE=0
        while IFS= read -r _L || [ -n "$_L" ]; do
            if [ "$_DONE" = 0 ] && [ "$_L" = "$_LINE" ]; then
                _NEXT=$((ALT_PORT - 1))
                case "$_L" in
                    *" $_NEXT, "*)          # 6030, -> 6030:6031,  (stock layout)
                        _L="${_L%%" $_NEXT, "*} $_NEXT:$ALT_PORT, ${_L#*" $_NEXT, "}" ;;
                    *)                      # anything else: append to the list
                        _H=${_L%%\}*}
                        while [ "${_H% }" != "$_H" ]; do _H=${_H% }; done
                        _L="$_H, $ALT_PORT }${_L#*\}}" ;;
                esac
                _DONE=1
            fi
            putline "$_L" >> "$_TMP"
        done < "$_P"
        if ! port_in_rule "$(fw_rule_line "$_TMP")" "$ALT_PORT"; then
            echo "  ERROR: edit of $_P did not work - left unchanged"; rm -f "$_TMP"; return 1
        fi
        # write back into the same file: keeps its owner and mode
        cat "$_TMP" > "$_P" || { echo "  ERROR: cannot write $_P"; rm -f "$_TMP"; return 1; }
        rm -f "$_TMP"
        echo "  fixed $_P"
        echo "        $(fw_rule_line "$_P")"
        _CHANGED=1
    done
    sync
    if [ "$_CHANGED" = 1 ]; then
        echo ""
        echo "Stock copies: $FW_DIR/<file>.rgi-stock.  REBOOT to load the new rules."
    fi
}

# ---- wireless CarPlay on the access point (uap0) ---------------------------
# The stock rule "block in quick on $wlan_if from any to ($wlan_if)" drops all
# traffic to the head unit on uap0 that no earlier rule passes, and the wlan_data
# anchor drops Bonjour multicast. carplay0 (the factory wireless interface) does
# not exist on QC units, so the carplay0 rules do not help there. This inserts
# the CarPlay ports for uap0 right above that block line, in every pf file that
# has it (same block and markers as runQC.sh's fix_firewall_wlan of 22 Oct, so
# an existing copy is replaced, never doubled). uap0 sources are already limited
# to the access point's own network by the stock rule before it.
WLAN_IF=uap0
CP_TCP="5000:5001, 5010, 5288, 6000:6001, 6030, 6100, 6200, 7000:7001, 7100"    # 5288: wireless Android Auto (aawd)
CP_UDP="5001, 6000:6002, 6010:6011, 6020:6021, 7010:7011, 7070:7071, 5353"
WLAN_BLOCK_LINE='block in quick on $wlan_if from any to ($wlan_if)'
RGI_WLAN_BEGIN="# >>> rgi: CarPlay on $WLAN_IF (keep above the uap0 block rule)"
RGI_WLAN_END="# <<< rgi: CarPlay on $WLAN_IF"
PFCTL=/mnt/app/armle/sbin/pfctl
CMP=/mnt/app/armle/usr/bin/cmp

file_has_line() { while IFS= read -r _x || [ -n "$_x" ]; do
                      [ "$_x" = "$2" ] && return 0; done < "$1"; return 1; }
has_queue()     { while IFS= read -r _x || [ -n "$_x" ]; do
                      case "$_x" in "queue $2 "*) return 0 ;; esac; done < "$1"; return 1; }

wlan_rules()    # $1 = pf file (queues only added if that file defines them)
{
    _QV=""; _QA=""
    has_queue "$1" video_out && has_queue "$1" video_ack && _QV=" queue(video_out, video_ack)"
    has_queue "$1" audio_out && has_queue "$1" audio_ack && _QA=" queue(audio_out, audio_ack)"
    putline "$RGI_WLAN_BEGIN"
    putline "pass in quick on $WLAN_IF proto tcp from any to ($WLAN_IF) port { $_CPT } keep state allow-opts$_QV"
    putline "pass in quick on $WLAN_IF proto udp from any to ($WLAN_IF) port { $CP_UDP } keep state allow-opts$_QA"
    putline "pass in quick on $WLAN_IF proto udp from any to { 224.0.0.251, ff02::fb } port 5353 allow-opts"
    putline "$RGI_WLAN_END"
}

fix_firewall_wlan()
{
    echo ""
    echo "============================================================"
    echo "pf: CarPlay ports on $WLAN_IF (wireless)  ($FW_DIR)"
    echo "============================================================"
    mount -uw /mnt/system 2>/dev/null
    _CPT=$CP_TCP
    port_in_rule "{ $_CPT }" "$ALT_PORT" || _CPT="$_CPT, $ALT_PORT"
    _CHANGED=0
    for _F in $(fw_files); do
        _P="$FW_DIR/$_F"
        if ! file_has_line "$_P" "$WLAN_BLOCK_LINE"; then
            echo "  skip $_P (no $WLAN_IF block rule)"; continue
        fi
        _TMP="$_P.rgi-new.$$"
        : > "$_TMP" || { echo "  ERROR: cannot write $_TMP"; return 1; }
        _SKIP=0; _INS=0
        while IFS= read -r _L || [ -n "$_L" ]; do
            case "$_L" in "# >>> rgi: CarPlay on $WLAN_IF"*) _SKIP=1; continue ;; esac   # drop the older copy
            if [ "$_SKIP" = 1 ]; then
                case "$_L" in "# <<< rgi: CarPlay on $WLAN_IF"*) _SKIP=0 ;; esac
                continue
            fi
            if [ "$_INS" = 0 ] && [ "$_L" = "$WLAN_BLOCK_LINE" ]; then
                wlan_rules "$_P" >> "$_TMP"; _INS=1
            fi
            putline "$_L" >> "$_TMP"
        done < "$_P"
        if [ "$_SKIP" = 1 ] || [ "$_INS" = 0 ]; then
            echo "  ERROR: $_P: rgi block unterminated or anchor missing - left unchanged"
            rm -f "$_TMP"; return 1
        fi
        if [ -x "$CMP" ] && "$CMP" -s "$_P" "$_TMP"; then
            echo "  ok   $_P already up to date"; rm -f "$_TMP"; continue
        fi
        if [ -x "$PFCTL" ]; then                      # parse-only check, nothing loaded
            _ERR=$("$PFCTL" -nf "$_TMP" 2>&1); _RC=$?
            if [ $_RC -ne 0 ]; then
                # pf.ppp0.conf names ppp0 (the mobile data link), which only exists
                # while it is up: pfctl then fails on it with "SIOCGIFMTU: No such
                # device" whatever we add. If the unchanged file fails the very same
                # way, the error is not ours - the file is written anyway.
                _ERR0=$("$PFCTL" -nf "$_P" 2>&1); _RC0=$?
                if [ $_RC0 -ne 0 ] && [ "$_ERR0" = "$_ERR" ]; then
                    echo "  note $_P cannot be fully checked now - the unchanged file fails the same way ($_ERR)"
                else
                    echo "  ERROR: pfctl rejects new $_P - left unchanged"; echo "$_ERR"
                    rm -f "$_TMP"; continue
                fi
            fi
        fi
        if [ ! -f "$_P.rgi-stock" ]; then
            cp -p "$_P" "$_P.rgi-stock" || { echo "  ERROR: backup of $_P failed"; rm -f "$_TMP"; continue; }
        fi
        cat "$_TMP" > "$_P" || { echo "  ERROR: cannot write $_P"; rm -f "$_TMP"; continue; }
        rm -f "$_TMP"
        echo "  fixed $_P"
        _CHANGED=1
    done
    sync
    [ "$_CHANGED" = 1 ] && { echo ""; echo "Stock copies: <file>.rgi-stock.  REBOOT to load the new rules."; }
    return 0
}

check_firewall_wlan()
{
    echo ""
    echo "--- firewall ($WLAN_IF, wireless CarPlay) ---"
    for _F in $(fw_files); do
        _P="$FW_DIR/$_F"
        file_has_line "$_P" "$WLAN_BLOCK_LINE" || continue
        if grep -q "^# >>> rgi: CarPlay on $WLAN_IF" "$_P" 2>/dev/null; then
            ok "$_P has the $WLAN_IF CarPlay block"
            grep "port {.*5288" "$_P" >/dev/null 2>&1 || \
                warn "$_P: the $WLAN_IF block has no tcp 5288 (wireless Android Auto)  ->  $0 fixfw, reboot"
        else
            fail "$_P has no $WLAN_IF CarPlay block  ->  $0 fixfw"
        fi
    done
    if command -v pfctl >/dev/null 2>&1 || [ -x "$PFCTL" ]; then
        _R=$("$PFCTL" -s rules 2>/dev/null | grep "on $WLAN_IF" | grep -c "5000")
        if [ "$_R" -gt 0 ]; then
            ok "loaded pf rules pass the CarPlay ports on $WLAN_IF"
        else
            warn "loaded pf rules do not pass port 5000 on $WLAN_IF (files fixed? -> reboot)"
        fi
    fi
}

restore_firewall()
{
    echo ""
    echo "pf: restoring stock files in $FW_DIR"
    mount -uw /mnt/system 2>/dev/null
    for _F in $(fw_files); do
        _P="$FW_DIR/$_F"
        if [ -f "$_P.rgi-stock" ]; then
            cat "$_P.rgi-stock" > "$_P" && rm -f "$_P.rgi-stock" && echo "  restored $_P"
        fi
    done
    sync
    echo "REBOOT to load the stock rules."
}

# ---- LTE: the Wi-Fi hotspot's devices to the internet over the car's LTE (ltefix / restorelte)
# pf.ecm0.conf is the rule set for the LTE module's link ecm0 ($ext_if = ecm0 there). Its stock
# rules keep the hotspot's devices off the mobile data (anchors wlan_data, mmi_data, dns_data;
# "keep state" on the way out of $wlan_if) and have no NAT from the Wi-Fi to ecm0. ltefix, in
# pf.ecm0.conf only:
#   - comments out the anchors wlan_data, mmi_data and dns_data;
#   - "pass out quick on $wlan_if all keep state allow-opts" -> "... all allow-opts" (the old line
#     kept below it, commented out);
#   - adds "nat on $ext_if from any to any -> ($ext_if)" after "## NAT from WLAN to the internet",
#     so the hotspot's traffic leaves through ecm0.
# The file is changed as it is (the uap0 CarPlay block of fixfw stays); every line ltefix changes
# or adds ends in "# rgi ltefix", so restorelte takes back exactly those. A file already changed
# by hand the same way ("#anchor dns_data" there, no tag) is left alone. Optional, not part of
# install. PERSISTENT change on /mnt/system, stock copy kept once as pf.ecm0.conf.rgi-lte-stock.
# Reboot to load.
LTE_PF="pf.ecm0.conf"
LTE_TAG="  # rgi ltefix"
LTE_NAT='nat on $ext_if from any to any -> ($ext_if)'
LTE_PASS_OLD='pass out quick on $wlan_if all keep state allow-opts'
LTE_PASS_NEW='pass out quick on $wlan_if all allow-opts'

fix_lte()
{
    _P="$FW_DIR/$LTE_PF"
    echo ""
    echo "============================================================"
    echo "pf: Wi-Fi hotspot to the internet over LTE (ecm0)  ($_P)"
    echo "============================================================"
    [ -f "$_P" ] || { echo "  ERROR: $_P not found (no LTE module on this unit, or set SF_FW_DIR)"; return 1; }
    if grep '^#anchor dns_data' "$_P" >/dev/null 2>&1 && ! grep 'rgi ltefix' "$_P" >/dev/null 2>&1; then
        echo "  ok   $_P already changed by hand (#anchor dns_data) - left as is"
        return 0
    fi
    _EXT=$(grep '^ext_if' "$_P" 2>/dev/null | head -1)
    [ -n "$_EXT" ] && echo "  $_EXT"
    mount -uw /mnt/system 2>/dev/null
    _TMP="$_P.rgi-new.$$"
    : > "$_TMP" || { echo "  ERROR: cannot write $_TMP"; return 1; }
    _HAVE_NAT=0; _NAT=0; _ANC=0; _PASS=0
    file_has_line "$_P" "$LTE_NAT$LTE_TAG" && _HAVE_NAT=1
    file_has_line "$_P" "$LTE_NAT" && _HAVE_NAT=1
    while IFS= read -r _L || [ -n "$_L" ]; do
        case "$_L" in
            "#"*)
                putline "$_L" >> "$_TMP" ;;
            *"anchor wlan_data"*|*"anchor mmi_data"*|*"anchor dns_data"*)
                putline "#$_L$LTE_TAG" >> "$_TMP"; _ANC=$((_ANC + 1)); continue ;;
            *"$LTE_PASS_OLD"*)
                putline "$LTE_PASS_NEW$LTE_TAG" >> "$_TMP"
                putline "#$_L$LTE_TAG" >> "$_TMP"; _PASS=1; continue ;;
            *)
                putline "$_L" >> "$_TMP" ;;
        esac
        case "$_L" in
            "## NAT from WLAN to the internet"*)
                if [ "$_HAVE_NAT" = 0 ]; then putline "$LTE_NAT$LTE_TAG" >> "$_TMP"; _NAT=1; _HAVE_NAT=1; fi ;;
        esac
    done < "$_P"
    if [ "$_HAVE_NAT" = 0 ]; then
        echo "  ERROR: $_P has no \"## NAT from WLAN to the internet\" line for the NAT rule - left unchanged"
        rm -f "$_TMP"; return 1
    fi
    if [ -x "$CMP" ] && "$CMP" -s "$_P" "$_TMP"; then
        echo "  ok   $_P already up to date"; rm -f "$_TMP"; return 0
    fi
    if [ "$_ANC" = 0 ] && [ "$_PASS" = 0 ] && [ "$_NAT" = 0 ]; then
        echo "  ok   $_P already up to date"; rm -f "$_TMP"; return 0
    fi
    if [ -x "$PFCTL" ]; then                          # parse-only check, nothing loaded
        _ERR=$("$PFCTL" -nf "$_TMP" 2>&1); _RC=$?
        if [ $_RC -ne 0 ]; then
            # ecm0 only exists while the LTE link is up: pfctl then fails on it with
            # "SIOCGIFMTU: No such device" whatever we change. If the unchanged file fails
            # the very same way, the error is not ours - the file is written anyway.
            _ERR0=$("$PFCTL" -nf "$_P" 2>&1); _RC0=$?
            if [ $_RC0 -ne 0 ] && [ "$_ERR0" = "$_ERR" ]; then
                echo "  note $_P cannot be fully checked now - the unchanged file fails the same way ($_ERR)"
            else
                echo "  ERROR: pfctl rejects the new $_P - left unchanged"; echo "$_ERR"
                rm -f "$_TMP"; return 1
            fi
        fi
    fi
    if [ ! -f "$_P.rgi-lte-stock" ]; then
        cp -p "$_P" "$_P.rgi-lte-stock" || { echo "  ERROR: backup of $_P failed"; rm -f "$_TMP"; return 1; }
    fi
    cat "$_TMP" > "$_P" || { echo "  ERROR: cannot write $_P"; rm -f "$_TMP"; return 1; }
    rm -f "$_TMP"
    sync
    echo "  fixed $_P: $_ANC anchor(s) commented out, wlan pass-out without keep state: $_PASS, NAT to \$ext_if added: $_NAT"
    echo ""
    echo "Copy before: $_P.rgi-lte-stock.  REBOOT to load the new rules.  Undo: $0 restorelte"
    return 0
}

restore_lte()
{
    _P="$FW_DIR/$LTE_PF"
    echo ""
    echo "pf: taking back ltefix in $_P"
    [ -f "$_P" ] || { echo "  $_P not found"; return 1; }
    if ! grep 'rgi ltefix' "$_P" >/dev/null 2>&1; then
        if grep '^#anchor dns_data' "$_P" >/dev/null 2>&1; then
            echo "  $_P was changed by hand, not by ltefix - left as is (its own copy, e.g. $_P.back, puts it back)"
        else
            echo "  $_P has no ltefix changes"
        fi
        return 0
    fi
    mount -uw /mnt/system 2>/dev/null
    _TMP="$_P.rgi-new.$$"
    : > "$_TMP" || { echo "  ERROR: cannot write $_TMP"; return 1; }
    while IFS= read -r _L || [ -n "$_L" ]; do
        case "$_L" in
            *"$LTE_TAG")
                _B=${_L%"$LTE_TAG"}
                case "$_B" in
                    "#"*) putline "${_B#\#}" >> "$_TMP" ;;    # commented out by ltefix: back as it was
                    *) ;;                                        # added by ltefix: dropped
                esac ;;
            *)
                putline "$_L" >> "$_TMP" ;;
        esac
    done < "$_P"
    cat "$_TMP" > "$_P" || { echo "  ERROR: cannot write $_P"; rm -f "$_TMP"; return 1; }
    rm -f "$_TMP"
    sync
    echo "  restored $_P (ltefix lines taken back)"
    echo "REBOOT to load the rules."
}

check_lte()
{
    _P="$FW_DIR/$LTE_PF"
    [ -f "$_P" ] || return 0
    echo ""
    echo "--- firewall (Wi-Fi hotspot over LTE, ecm0 - optional) ---"
    if grep 'rgi ltefix' "$_P" >/dev/null 2>&1; then
        ok "$_P: ltefix in (hotspot devices to the internet over LTE)"
    elif grep '^#anchor dns_data' "$_P" >/dev/null 2>&1; then
        ok "$_P: changed by hand the same way (#anchor dns_data)"
    else
        echo "  info  $_P: stock hotspot rules (optional: $0 ltefix)"
    fi
}

# ============================================================
# USB: no MTP driver for Android phones   (fixusb / restoreusb)
# ============================================================
#
# At cold boot an Android phone can enumerate twice (USB-0.4 errno 19,
# then USB-0.5). io-fs-media (MTP) then cannot open a session, gives up
# after ~30 s and the phone is reset - the head unit cannot reach it
# until it re-enumerates by itself (15-70 s later). Android Auto only
# starts after the HMI (~01:07), so start_aoa hits the dead device
# ("No such device") and fails once or twice. Plugged in later it works.
#
# fixusb inserts a block right after "custom = function(obj)" in
# usblauncher.lua (the function that builds the MTP driver command for
# every MTP device): with $USB_MARK present, phones with Google's vendor
# id 0x18d1 get no MTP driver (an echo, the no-op the stock rules use);
# every other device keeps the stock command. Each call logs its decision
# to /tmp/mtp_custom.log. PERSISTENT change on /mnt/system (flash), read
# by usblauncher only at boot; stock copy kept as $USB_ORIG
# (from the unpatched file, or - if the file already holds a block -
# derived by cutting the block out). rm $USB_MARK = stock MTP behaviour.
# restoreusb cuts the block out again (also a hand-installed v1/v2 block).
#
# The Lua block checks the fixed path /etc/mtp_skip_android (and
# /mnt/app/mtp_skip_android); SF_USBL / SF_USB_MARK / SF_USB_ORIG are
# for tests only.

USBL="${SF_USBL:-/etc/usblauncher.lua}"
USB_MARK="${SF_USB_MARK:-/etc/mtp_skip_android}"
USB_ORIG="${SF_USB_ORIG:-/mnt/system/etc/usblauncher.lua.orig}"
USB_ANCHOR='custom = function(obj)'
USB_BEGIN='-- >>> Smartphone.sh fixusb'
USB_END='-- <<< Smartphone.sh fixusb'
USB_BEGIN_OLD='-- >>> AltScreen.sh fixusb'       # blocks written before v5.6: still removed
USB_END_OLD='-- <<< AltScreen.sh fixusb'

usb_patched() { grep -q 'mtp_skip_android' "$USBL" 2>/dev/null; }

# The Lua block inserted after $USB_ANCHOR (tested with Lua 5.2, which
# usblauncher embeds: skip only for 0x18d1 + marker; a missing or odd
# vendor-id field can only lead to the stock command).
usb_block()
{
    cat <<'LUA'
       -- >>> Smartphone.sh fixusb: no MTP driver for Android phones (CarPlay_On_Dash, 21.10.2026)
       -- No MTP driver for phones with Google's vendor id 0x18d1 while /etc/mtp_skip_android
       -- (or /mnt/app/mtp_skip_android) exists. At cold boot such a phone can enumerate twice;
       -- io-fs-media then fails the MTP session, the phone is reset and stays unreachable until
       -- it re-enumerates, so Android Auto (start_aoa) fails. Decision log: /tmp/mtp_custom.log.
       -- "Smartphone.sh restoreusb" removes this block; rm the marker = stock behaviour.
       local mod_vid, mod_pid, mod_devno = nil, nil, nil
       pcall(function() mod_vid = obj.vendor_id or obj.vid end)
       pcall(function() mod_pid = obj.product_id or obj.did end)
       pcall(function() mod_devno = obj.devno end)
       if type(mod_vid) == "string" then
           mod_vid = tonumber(mod_vid) or tonumber(mod_vid, 16)
       end
       local mod_etc = posix.stat("/etc/mtp_skip_android") ~= nil
       local mod_app = posix.stat("/mnt/app/mtp_skip_android") ~= nil
       local mod_skip = (mod_vid == 0x18d1) and (mod_etc or mod_app)
       pcall(function()
           local f = io.open("/tmp/mtp_custom.log", "a")
           if f then
               f:write(string.format("custom: obj=%s vid=%s pid=%s devno=%s etc_marker=%s app_marker=%s skip=%s\n",
                   type(obj), tostring(mod_vid), tostring(mod_pid), tostring(mod_devno),
                   tostring(mod_etc), tostring(mod_app), tostring(mod_skip)))
               f:close()
           end
       end)
       if mod_skip then
           return 'echo "[usblauncher.lua] MTP skipped for Android phone (mtp_skip_android)"'
       end
       -- <<< Smartphone.sh fixusb
LUA
}

# stdin -> stdout with usb_block after the first $USB_ANCHOR line;
# fails if the anchor is not found
usb_add_filter()
{
    _ST=0
    while IFS= read -r _L || [ -n "$_L" ]; do
        putline "$_L"
        if [ "$_ST" = 0 ]; then
            case "$_L" in "$USB_ANCHOR"*) usb_block; _ST=1 ;; esac
        fi
    done
    [ "$_ST" = 1 ]
}

# stdin -> stdout without our block: the tagged one (fixusb) or a
# hand-installed v1/v2 block (first line mentions CarPlay_On_Dash, ends
# with the "end" after the "MTP skipped" return)
usb_del_filter()
{
    _ST=0
    while IFS= read -r _L || [ -n "$_L" ]; do
        case "$_ST" in
            0) case "$_L" in
                   *"$USB_BEGIN"*|*"$USB_BEGIN_OLD"*) _ST=1; continue ;;
                   *CarPlay_On_Dash*)   _ST=2; continue ;;
               esac ;;
            1) case "$_L" in *"$USB_END"*|*"$USB_END_OLD"*) _ST=0 ;; esac
               continue ;;
            2) case "$_L" in *"MTP skipped for Android phone"*) _ST=3 ;; esac
               continue ;;
            3) _ST=0
               continue ;;
        esac
        putline "$_L"
    done
    [ "$_ST" = 0 ]
}

usb_check_added()   { grep -q -e "$USB_END" "$1" && grep -q 'mtp_skip_android' "$1" && grep -q "^$USB_ANCHOR" "$1"; }
usb_check_removed() { ! grep -q 'mtp_skip_android' "$1" && grep -q "^$USB_ANCHOR" "$1"; }

# Rewrite $USBL through filter $1, check the result with $2 before it
# replaces the file: temp copy with the stock mode, then mv (atomic -
# a half-written usblauncher.lua would stop every USB device)
usb_rewrite()
{
    _R=1
    if "$1" < "$USBL" > "$USBL.tmp" && [ -s "$USBL.tmp" ] && "$2" "$USBL.tmp" &&
       cp -p "$USBL" "$USBL.new" && cat "$USBL.tmp" > "$USBL.new" &&
       same_file "$USBL.tmp" "$USBL.new" && mv -f "$USBL.new" "$USBL"
    then
        _R=0
    fi
    rm -f "$USBL.tmp" "$USBL.new"
    return $_R
}

# Stock copy $USB_ORIG from the unpatched $USBL (temp + mv, checked)
usb_orig_save()
{
    if cp -p "$USBL" "$USB_ORIG.new" && same_file "$USBL" "$USB_ORIG.new" &&
       mv -f "$USB_ORIG.new" "$USB_ORIG"
    then
        echo "  stock copy $USB_ORIG"
        rm -f "$USBL.rgi-stock"      # name used by the first fixusb version
        return 0
    fi
    rm -f "$USB_ORIG.new"
    echo "  ERROR: stock copy $USB_ORIG failed - left unchanged"
    return 1
}

# Stock copy $USB_ORIG from a patched $USBL: the block cut out
usb_orig_derive()
{
    if usb_del_filter < "$USBL" > "$USB_ORIG.new" && [ -s "$USB_ORIG.new" ] &&
       usb_check_removed "$USB_ORIG.new" && mv -f "$USB_ORIG.new" "$USB_ORIG"
    then
        echo "  stock copy $USB_ORIG (block cut out of $USBL)"
        rm -f "$USBL.rgi-stock"
        return 0
    fi
    rm -f "$USB_ORIG.new"
    echo "  WARN  could not derive a stock copy - restoreusb cuts the block out instead"
    return 1
}

fix_usb()
{
    echo ""
    echo "============================================================"
    echo "USB: no MTP driver for Android phones (0x18d1)  ($USBL)"
    echo "============================================================"
    [ -f "$USBL" ] || { echo "  skip: $USBL not found"; return 0; }
    mount -uw /mnt/system 2>/dev/null
    if usb_patched; then
        echo "  ok   $USBL already has the MTP skip"
        # no stock copy yet (e.g. a hand-installed block): cut the block out
        [ -f "$USB_ORIG" ] || usb_orig_derive
    elif ! grep -q "^$USB_ANCHOR" "$USBL"; then
        echo "  skip: no '$USB_ANCHOR' in $USBL (other firmware?) - left unchanged"
        return 0
    else
        # the unpatched file is the current stock: refresh the copy
        usb_orig_save || return 1
        if usb_rewrite usb_add_filter usb_check_added && usb_patched; then
            echo "  patched $USBL (block after '$USB_ANCHOR')"
        else
            echo "  ERROR: edit of $USBL did not work - left unchanged"
            return 1
        fi
    fi
    if touch "$USB_MARK" 2>/dev/null; then
        echo "  marker $USB_MARK set"
    else
        echo "  WARN  could not create $USB_MARK - the MTP skip stays off"
    fi
    sync
    echo "  REBOOT: usblauncher reads $USBL only at boot (decision log /tmp/mtp_custom.log)."
    echo "  Off without uninstall: rm $USB_MARK"
}

restore_usb()
{
    echo ""
    echo "USB: removing the MTP skip from $USBL"
    mount -uw /mnt/system 2>/dev/null
    # marker first: without it the block does nothing, whatever happens next
    rm -f "$USB_MARK"
    if [ -f /mnt/app/mtp_skip_android ]; then
        mount -uw /mnt/app 2>/dev/null
        rm -f /mnt/app/mtp_skip_android
        mount -ur /mnt/app 2>/dev/null
    fi
    _UO="$USB_ORIG"
    [ -f "$_UO" ] || _UO="$USBL.rgi-stock"     # name used by the first fixusb version
    if [ ! -f "$USBL" ]; then
        echo "  skip: $USBL not found"
    elif ! usb_patched; then
        echo "  ok   $USBL has no MTP skip"
        rm -f "$USB_ORIG" "$USBL.rgi-stock"
    elif usb_rewrite usb_del_filter usb_check_removed; then
        echo "  removed the MTP skip from $USBL"
        rm -f "$USB_ORIG" "$USBL.rgi-stock"
    elif [ -f "$_UO" ] && ! grep -q 'mtp_skip_android' "$_UO" &&
         cp -p "$_UO" "$USBL.new" && same_file "$_UO" "$USBL.new" &&
         mv -f "$USBL.new" "$USBL"
    then
        rm -f "$USB_ORIG" "$USBL.rgi-stock"
        echo "  restored $USBL from $_UO"
    else
        rm -f "$USBL.new"
        echo "  ERROR: could not remove the block - $USBL unchanged (marker removed: stock MTP behaviour)"
        sync
        return 1
    fi
    sync
    echo "  REBOOT for the stock usblauncher.lua."
}

# ============================================================
# Wi-Fi driver: patched Marvell 88W8787 driver   (patchwifi / restorewifi)
# ============================================================
#
# io-pkt loads $WIFIDRVO at boot (startup.sh start_wlan: mount -Tio-pkt
# /armle/lib/dll/devnp-mrvl_wlan-sdiorm.so; /armle is /mnt/app/armle).
# patchwifi:
#   1. saves the stock driver ONCE as $WIFIDRVS. A second install never copies
#      over it: the live file may already be the patched one. (A stock copy
#      wifidrv.sh made, <driver>.carplay-stock, is used if the live file is patched.)
#   2. puts the patched driver from the pack ($WIFIDRVP, mnt/ota/wcp/drv/ in the
#      pack) over $WIFIDRVO: copied next to it, checked, then renamed (mv -f).
#      Never written in place: io-pkt has the running driver mapped; the rename
#      leaves that copy alone, the new file is loaded at the next boot.
# Only for a known firmware: the patched driver must be in WIFI_KNOWN, and the
# stock driver and the running io-pkt must be the ones it was built for. Another
# firmware (a 3638 driver in the pack on a 5092 unit) is skipped, nothing changed.
# restorewifi: the stock copy back over $WIFIDRVO (same way), then the copy is
# removed. A driver that is neither stock nor a known patched one (firmware
# update?) is left alone. PERSISTENT (flash), active after a REBOOT.
# MHI2 H (NVIDIA): the driver is in the boot image - see "the driver is in the
# boot image" below (RAM link at every boot instead of a flash write).
# The files are identified with cksum: the unit's own, else the RCC's over qnet
# (MHI2 H has none of its own: /net/rcc/usr/bin/cksum, run here or on the RCC
# with on -f rcc). A unit with neither, or without this driver file, is
# skipped - nothing is changed there.

WIFIDRVO=/mnt/app/armle/lib/dll/devnp-mrvl_wlan-sdiorm.so          # the driver io-pkt loads
WIFIDRVS=/mnt/app/armle/lib/dll/stock/devnp-mrvl_wlan-sdiorm.so    # saved stock driver
WIFIDRVP=/mnt/ota/wcp/drv/devnp-mrvl_wlan-sdiorm.so                # patched driver (pack)
WIFI_IOPKT=/sbin/io-pkt-v6-hc                                      # the io-pkt that runs

# Known drivers (POSIX cksum "crc size", as cksum prints them on the unit):
#   <name> <stock driver> <patched driver> <io-pkt it needs>
# "- -" as the io-pkt: the build has only in-place driver fixes and reads no
# io-pkt memory - any io-pkt will do.
# Add a line per firmware / build; several patched builds may share one stock.
# 5089 = A3 P5089 (its driver is the 5092 code); 4203 = A3 P4203 (the 5089 rx3 change, 0x20
# lower - 5.7 W1); 3346: rx3 = window + harden +
# 50 ms reorder timer, rx2 = window + harden (drv_patch/NOTES.md in the tree).
WIFI_KNOWN="
3638-rx   662303204 421788   836483370 483956   550038311 1293819
3638-rx3  662303204 421788   2413324127 421788  550038311 1293819
5092-full 3675690355 418361  521950619 484052   3318228940 1299484
5089-rx3  1438442683 367044  1549224492 367044  - -
5089-full 1438442683 367044  3063589008 484052  3318228940 1299484
4203-rx3  508497174 367012   396665729 367012   - -
3346-rx3  2807811940 367788  3210874263 367788  - -
3346-rx2  2807811940 367788  3439841650 367788  - -
"

# wifi_sum <file>: "crc size" (empty if no file). Only the first two fields:
# QNX cksum prints "crc size STDIN" for standard input.
wifi_sum()
{
    [ -f "$1" ] || return 0
    [ -n "$WIFI_CKSUM" ] || return 0
    set -- $($WIFI_CKSUM < "$1" 2>/dev/null)
    [ -n "$2" ] && echo "$1 $2"
}

# wifi_row <s|p> "<crc> <size>": the WIFI_KNOWN line whose stock (s) or patched (p)
# driver it is. Sets _WR_N (name), _WR_S (stock), _WR_P (patched), _WR_I (io-pkt).
# No case statement in here: it runs inside $( ) (see control_lines).
wifi_row()
{
    _WR_N=; _WR_S=; _WR_P=; _WR_I=
    _WR=$(echo "$WIFI_KNOWN" | while read _a _b _c _d _e _f _g; do
              [ -n "$_a" ] || continue
              if [ "$1" = s ] && [ "$_b $_c" = "$2" ]; then echo "$_a $_b $_c $_d $_e $_f $_g"; fi
              if [ "$1" = p ] && [ "$_d $_e" = "$2" ]; then echo "$_a $_b $_c $_d $_e $_f $_g"; fi
          done | head -1)
    [ -n "$_WR" ] || return 1
    set -- $_WR
    _WR_N=$1; _WR_S="$2 $3"; _WR_P="$4 $5"; _WR_I="$6 $7"
    return 0
}

# wifi_put <source> <target>: copy next to the target, check, rename over it
# the drivers can only be identified with cksum: the unit's own, else the
# RCC's (MHI2 H): run from /net/rcc here, else on the RCC itself (on -f rcc).
# A candidate counts only if it gives the POSIX sum of "abc\n" (1112837078 4) - through a
# pipe, not an empty /dev/null: that probe crashed the pack's QNX 6.5 cksum on the A3
# ("Memory fault", 07.12.2026); ( ) 2>/dev/null keeps such a report off the screen.
# Sets WIFI_CKSUM (the command), found once per run.
WIFI_RCC_CKSUM=/net/rcc/usr/bin/cksum
WIFI_CKSUM=
wifi_can()
{
    [ -n "$WIFI_CKSUM" ] && return 0
    for _WC in cksum "$WIFI_RCC_CKSUM" "on -f rcc ${WIFI_RCC_CKSUM#/net/rcc}"; do
        if [ "$_WC" != cksum ] && [ ! -f "$WIFI_RCC_CKSUM" ]; then continue; fi
        set -- $( (echo abc | $_WC) 2>/dev/null )
        if [ "$1 $2" = "1112837078 4" ]; then
            WIFI_CKSUM=$_WC
            return 0
        fi
    done
    return 1
}

# wifi_same <a> <b>: same file (cmp, else size) and, with cksum, the same sum
wifi_same()
{
    same_file "$1" "$2" || return 1
    [ -z "$WIFI_CKSUM" ] || [ "$(wifi_sum "$1")" = "$(wifi_sum "$2")" ]
}

wifi_put()
{
    rm -f "$2.new"
    if cp -f "$1" "$2.new" && chmod 0755 "$2.new" && wifi_same "$1" "$2.new" &&
       mv -f "$2.new" "$2" && wifi_same "$1" "$2"
    then
        return 0
    fi
    rm -f "$2.new"
    return 1
}

wifi_rw()
{
    mount -uw /mnt/app 2>/dev/null
    touch "$WIFIDRVO.rwtest" 2>/dev/null && rm -f "$WIFIDRVO.rwtest" && return 0
    echo "  ERROR: /mnt/app is not writable - nothing changed"
    return 1
}

wifi_ro() { sync; mount -ur /mnt/app 2>/dev/null; }

# ------------------------------------------------------------
# MHI2 H (NVIDIA): the driver is in the boot image
# ------------------------------------------------------------
# /lib/dll/devnp-mrvl_wlan-sdiorm.so is part of mifs-stage2 (read-only) and
# /etc/boot/startup.sh start_wlan mounts it (mvload, mount -Tio-pkt, then uap0 /
# mlan0 / wpa_supplicant). start_network runs in the background while servicemgr
# starts, so the boot hook ("start") begins before that mount. patchwifi keeps a
# checked copy of the patched driver ($WIFI_BDRV) and an "on" file ($WIFI_ON);
# every boot, start shadows the boot-image path with a RAM link (ln -sP) to the
# copy, start_wlan mounts it, and the link is removed again once start_wlan has
# mounted (/tmp/mvloaded). Nothing in the boot image or in startup.sh changes.
# Safety: no link with wifi_stock, with a boot-image driver that is not the
# stock of the build (size), with a wrong copy, or after 2 boots in a row in
# which the patched driver was not confirmed up ($WIFI_PEND - remove it, or
# run patchwifi, to try again). If start_wlan mounted no driver at all, the
# stock one is mounted (start_wlan is still waiting for uap0 then).
WIFI_NVDRV=/lib/dll/devnp-mrvl_wlan-sdiorm.so          # what start_wlan mounts
WIFI_ON=/mnt/ota/app/wifi_patch                         # "<name> <stock crc size> <patched crc size>"
WIFI_STOCK=/mnt/ota/app/wifi_stock                      # control file: the stock driver at every boot
WIFI_DIR="$BASE/wifi"
WIFI_BDRV="$WIFI_DIR/devnp-mrvl_wlan-sdiorm.so"         # the checked copy the boot links to
WIFI_PEND="$WIFI_DIR/pending"                           # boots in a row without the patched driver confirmed
WIFI_BLOG=/tmp/.sf_wifi.log                             # what the last boot did (check shows it)
WIFI_RUN=/tmp                                           # start_wlan's markers: mvloaded, uap0
WIFI_SU=/etc/boot/startup.sh                            # start_wlan's mount options
WIFI_OPTS_DEF="drv_mode=3,max_uap_bss=1,eeprom_nmacs=3,force_shutdown,scan_chan_times=150:50:50"
# Where the patched code differs from stock - read from io-pkt's memory
# (driver base from pidin + offset, 8-byte blocks):
#   <name> <offset hex> <blocks> <stock crc size> <patched crc size>
WIFI_PROBE="
5089-rx3  47368 2  754509117 16   4008366102 16
5089-full 47368 2  754509117 16   4008366102 16
4203-rx3  47348 2  754509117 16   4008366102 16
3346-rx3  47a40 1  2698967371 8   4132413968 8
3346-rx2  47038 4  2072428781 32  3750005480 32
"

# wifi_mode: boot (NVIDIA, driver in the boot image), file (driver file on flash), none
wifi_mode()
{
    if [ "$PLAT" = NV ] && [ -f "$WIFI_NVDRV" ]; then echo boot
    elif [ -f "$WIFIDRVO" ]; then echo file
    else echo none
    fi
}

wifi_size() { [ -f "$1" ] && echo $(( $(wc -c < "$1") )); }

# start_wlan's mount options (not the manufacturing-mode line)
wifi_opts()
{
    _WO=$(sed -n '/mfg_mode/d; s/.*mount -Tio-pkt -o \([^ ]*\) \/lib\/dll\/devnp-mrvl_wlan-sdiorm\.so.*/\1/p' "$WIFI_SU" 2>/dev/null | head -1)
    echo "${_WO:-$WIFI_OPTS_DEF}"
}

# wifi_probe <name>: the code io-pkt runs for the driver - patched, stock, other,
# none (no driver loaded) or unknown (no cksum / dd / probe row)
wifi_probe()
{
    _WPR=$(echo "$WIFI_PROBE" | while read _a _b _c _d _e _f _g; do
               if [ "$_a" = "$1" ]; then echo "$_b $_c $_d $_e $_f $_g"; fi
           done | head -1)
    _WPP=$(pids_of io-pkt-v6-hc | head -1)
    if [ -z "$_WPP" ]; then echo unknown; return 0; fi
    _WPB=$(pidin -p "$_WPP" mem 2>/dev/null | awk '/wlan-sdiorm/ { sub("@", "", $2); print $2; exit }')
    if [ -z "$_WPB" ]; then echo none; return 0; fi
    if [ -z "$_WPR" ] || ! wifi_can || ! command -v dd >/dev/null 2>&1; then echo unknown; return 0; fi
    set -- $_WPR
    _WPST="$3 $4"; _WPPT="$5 $6"
    _WPA=$(( (16#$_WPB + 16#$1) / 8 ))
    set -- $(dd if=/proc/$_WPP/as bs=8 skip=$_WPA count=$2 2>/dev/null | $WIFI_CKSUM 2>/dev/null)
    if [ "$1 $2" = "$_WPPT" ]; then echo patched
    elif [ "$1 $2" = "$_WPST" ]; then echo stock
    else echo other
    fi
}

wb_log() { echo "$*" >> "$WIFI_BLOG"; echo "  wifi  $*"; }

# start (boot hook), first thing: the RAM link before start_wlan mounts the driver
wifi_boot()
{
    [ "$PLAT" = NV ] && [ -f "$WIFI_ON" ] || return 0
    : > "$WIFI_BLOG"
    set -- $(cat "$WIFI_ON" 2>/dev/null)
    if [ $# -lt 5 ]; then wb_log "bad $WIFI_ON - stock driver"; return 0; fi
    _WBN=$1; _WBSS=$3; _WBPS=$5
    if [ -f "$WIFI_STOCK" ]; then wb_log "$WIFI_STOCK - stock driver"; return 0; fi
    if [ -e /var/mvmfgmode ]; then wb_log "manufacturing mode - stock driver"; return 0; fi
    if [ "$(wifi_size "$WIFI_NVDRV")" != "$_WBSS" ]; then
        wb_log "$WIFI_NVDRV is not the stock driver of $_WBN (size) - firmware update? stock driver"
        return 0
    fi
    if [ "$(wifi_size "$WIFI_BDRV")" != "$_WBPS" ]; then
        wb_log "$WIFI_BDRV missing or not $_WBN (size) - stock driver; run patchwifi"
        return 0
    fi
    _WBC=$(cat "$WIFI_PEND" 2>/dev/null)
    case "$_WBC" in [0-9]|[0-9][0-9]) ;; "") _WBC=0 ;; *) _WBC=1 ;; esac
    if [ "$_WBC" -ge 2 ]; then
        wb_log "the patched driver was not confirmed up in the last $_WBC boots - stock driver"
        wb_log "  to try again: rm $WIFI_PEND (or patchwifi)"
        return 0
    fi
    if [ -f "$WIFI_RUN/mvloaded" ]; then
        wb_log "start_wlan mounted the driver before this start - stock driver this boot"
        return 0
    fi
    echo $((_WBC + 1)) > "$WIFI_PEND"
    sync
    if ! ln -sP "$WIFI_BDRV" "$WIFI_NVDRV" 2>>"$WIFI_BLOG"; then
        wb_log "ln -sP $WIFI_NVDRV failed - stock driver"
        echo "$_WBC" > "$WIFI_PEND"
        return 0
    fi
    wb_log "$_WBN: $WIFI_NVDRV -> $WIFI_BDRV (RAM link) until start_wlan has mounted it"
    ( wifi_boot_done "$_WBN" ) </dev/null >/dev/null 2>&1 &
    return 0
}

# background part of wifi_boot
wifi_boot_done()
{
    if ! waitfor "$WIFI_RUN/mvloaded" 120 >/dev/null 2>&1; then
        [ -L "$WIFI_NVDRV" ] && rm -f "$WIFI_NVDRV"
        wb_log "start_wlan did not finish its mount within 120 s - link removed"
        return 0
    fi
    [ -L "$WIFI_NVDRV" ] && rm -f "$WIFI_NVDRV"      # only the RAM link: the boot image is read-only
    [ -L "$WIFI_NVDRV" ] && wb_log "could not remove the link $WIFI_NVDRV"
    _WBR=$(wifi_probe "$1")
    wb_log "start_wlan mounted; io-pkt runs: $_WBR"
    if [ "$_WBR" = none ]; then
        wb_log "no Wi-Fi driver loaded - mounting the stock one"
        _WBT=3
        until mount -Tio-pkt -o "$(wifi_opts)" "$WIFI_NVDRV" 2>>"$WIFI_BLOG"; do
            _WBT=$((_WBT - 1))
            if [ "$_WBT" -le 0 ]; then wb_log "stock driver mount failed"; return 0; fi
            sleep 1
        done
        wb_log "stock driver mounted"
        return 0
    fi
    if [ "$_WBR" = stock ]; then
        rm -f "$WIFI_PEND"
        wb_log "the stock driver was opened before the link - stock driver this boot"
        return 0
    fi
    waitfor "$WIFI_RUN/uap0" 60 >/dev/null 2>&1
    sleep 20
    if [ -n "$(pids_of io-pkt-v6-hc)" ] && [ "$(wifi_probe "$1")" != none ]; then
        rm -f "$WIFI_PEND"
        sync
        wb_log "patched driver up (uap0 ready, io-pkt running 20 s later)"
    else
        wb_log "patched driver not confirmed (io-pkt or the driver gone)"
    fi
}

# patchwifi on NVIDIA: check, keep the copy, switch on (no flash write in the boot image)
patch_wifi_boot()
{
    echo "  $WIFI_NVDRV is in the boot image (read-only): every boot, start puts a RAM"
    echo "  link to a checked copy in place before start_wlan mounts the driver"
    if ! wifi_can; then
        echo "  skip: no cksum (not on this unit, none at $WIFI_RCC_CKSUM) - the drivers"
        echo "        cannot be identified, nothing changed"
        return 0
    fi
    [ "$WIFI_CKSUM" = cksum ] || echo "  cksum: $WIFI_CKSUM"
    _WPS=$(wifi_sum "$_WSRC")
    if ! wifi_row p "$_WPS"; then
        echo "  ERROR: $_WSRC ($_WPS) is not a known patched driver (WIFI_KNOWN) - nothing changed"
        return 1
    fi
    _WN=$_WR_N; _WSTOCK=$_WR_S; _WIO=$_WR_I
    _WIS=$(wifi_sum "$WIFI_IOPKT")
    if [ "$_WIO" != "- -" ] && [ "$_WIS" != "$_WIO" ]; then
        echo "  skip: the pack's driver is $_WN; $WIFI_IOPKT ($_WIS) is not its io-pkt ($_WIO)"
        echo "        - other firmware: the stock driver stays"
        return 0
    fi
    _WLS=$(wifi_sum "$WIFI_NVDRV")
    if [ "$_WLS" != "$_WSTOCK" ]; then
        echo "  ERROR: $WIFI_NVDRV ($_WLS) is not the stock driver of $_WN ($_WSTOCK) - nothing changed"
        return 1
    fi
    mkdir -p "$WIFI_DIR" 2>/dev/null
    if [ "$(wifi_sum "$WIFI_BDRV")" != "$_WPS" ]; then
        if ! wifi_put "$_WSRC" "$WIFI_BDRV"; then
            echo "  ERROR: could not write $WIFI_BDRV - nothing changed"
            return 1
        fi
        echo "  copy  $WIFI_BDRV ($_WN, $_WPS)"
    fi
    _WOLD=$(cat "$WIFI_ON" 2>/dev/null)
    _WNEW="$_WN $_WSTOCK $_WPS"
    if ! { echo "$_WNEW" > "$WIFI_ON.new" && mv -f "$WIFI_ON.new" "$WIFI_ON"; }; then
        rm -f "$WIFI_ON.new"
        echo "  ERROR: could not write $WIFI_ON"
        return 1
    fi
    rm -f "$WIFI_PEND"
    if [ "$_WOLD" = "$_WNEW" ]; then
        echo "  ok    patched driver on ($_WN, $WIFI_ON)"
    else
        echo "  patched driver on: $_WN from the next boot ($WIFI_ON)"
        echo "  REBOOT: start_wlan mounts the driver only at boot."
    fi
    [ -f "$WIFI_STOCK" ] && echo "  NOTE  $WIFI_STOCK exists - the boot keeps the stock driver while it is there"
    return 0
}

# restorewifi on NVIDIA: switch off (no cksum needed)
restore_wifi_boot()
{
    if [ ! -f "$WIFI_ON" ] && [ ! -d "$WIFI_DIR" ]; then
        echo "  ok    the patched driver is not on - the boot image's stock driver is used"
        return 0
    fi
    rm -f "$WIFI_ON" "$WIFI_PEND" "$WIFI_BDRV" "$WIFI_BDRV.new"
    rmdir "$WIFI_DIR" 2>/dev/null
    echo "  off: the stock driver ($WIFI_NVDRV) from the next boot"
    echo "  REBOOT: a patched driver already loaded stays until then."
    return 0
}

# check on NVIDIA
check_wifi_boot()
{
    echo "--- Wi-Fi driver ($WIFI_NVDRV, boot image) ---"
    if [ -f "$WIFI_ON" ]; then
        set -- $(cat "$WIFI_ON" 2>/dev/null)
        ok "patched driver on: $1 ($WIFI_ON)"
        _WCN=$1; _WCS="$2 $3"; _WCP="$4 $5"
        if [ "$(wifi_size "$WIFI_BDRV")" != "$5" ]; then
            fail "$WIFI_BDRV missing or wrong size - run patchwifi"
        fi
        [ -f "$WIFI_STOCK" ] && warn "$WIFI_STOCK exists - the boot keeps the stock driver"
        _WCC=$(cat "$WIFI_PEND" 2>/dev/null)
        [ -n "$_WCC" ] && warn "$WIFI_PEND = $_WCC (boots without the patched driver confirmed; 2 = stock until removed)"
        if wifi_can; then
            [ "$WIFI_CKSUM" = cksum ] || echo "  -     cksum: $WIFI_CKSUM"
            [ "$(wifi_sum "$WIFI_NVDRV")" = "$_WCS" ] || warn "$WIFI_NVDRV is not the stock driver of $_WCN (firmware update?)"
            [ "$(wifi_sum "$WIFI_BDRV")" = "$_WCP" ] || fail "$WIFI_BDRV is not $_WCN"
        fi
        _WCL=$(wifi_probe "$_WCN")
        if [ "$_WCL" = patched ]; then ok "io-pkt runs the patched driver ($_WCN)"
        elif [ "$_WCL" = stock ]; then warn "io-pkt runs the stock driver (this boot - see below)"
        elif [ "$_WCL" = none ]; then warn "no Wi-Fi driver loaded in io-pkt"
        else echo "  -     loaded code not checked ($_WCL)"
        fi
    else
        echo "  -     stock driver (patchwifi not run, or restorewifi)"
        if [ -f "$ROOT$WIFIDRVP" ] || [ -f "$WIFIDRVP" ]; then
            echo "        the pack has a patched driver: $0 patchwifi (then reboot)"
        fi
    fi
    [ -L "$WIFI_NVDRV" ] && warn "$WIFI_NVDRV is still the boot link (start_wlan not done?)"
    if [ -s "$WIFI_BLOG" ]; then
        echo "  last boot:"
        while read _WL; do echo "        $_WL"; done < "$WIFI_BLOG"
    fi
}

patch_wifi()
{
    echo ""
    echo "============================================================"
    echo "Wi-Fi driver: patched driver  ($WIFIDRVO)"
    echo "============================================================"
    _WSRC="$ROOT$WIFIDRVP"                     # prepared tree first (no link needed)
    [ -f "$_WSRC" ] || _WSRC="$WIFIDRVP"
    [ -f "$_WSRC" ] || { echo "  skip: no patched driver in the pack ($WIFIDRVP)"; return 0; }
    if [ "$(wifi_mode)" = boot ]; then patch_wifi_boot; return $?; fi
    [ -f "$WIFIDRVO" ] || { echo "  skip: $WIFIDRVO not found"; return 0; }
    if ! wifi_can; then
        echo "  skip: no cksum (not on this unit, none at $WIFI_RCC_CKSUM) - the drivers"
        echo "        cannot be identified, nothing changed"
        return 0
    fi
    [ "$WIFI_CKSUM" = cksum ] || echo "  cksum: $WIFI_CKSUM"

    _WPS=$(wifi_sum "$_WSRC")
    if ! wifi_row p "$_WPS"; then
        echo "  ERROR: $_WSRC ($_WPS) is not a known patched driver (WIFI_KNOWN) - nothing changed"
        return 1
    fi
    _WN=$_WR_N; _WSTOCK=$_WR_S; _WIO=$_WR_I
    _WIS=$(wifi_sum "$WIFI_IOPKT")
    if [ "$_WIO" != "- -" ] && [ "$_WIS" != "$_WIO" ]; then
        echo "  skip: the pack's driver is $_WN; $WIFI_IOPKT ($_WIS) is not its io-pkt ($_WIO)"
        echo "        - other firmware: the stock driver stays"
        return 0
    fi
    _WLS=$(wifi_sum "$WIFIDRVO")

    # the live file: stock, already this patched driver, or another patched
    # build for the same stock (replaced) - anything else is left alone
    _WLIVE=
    if [ "$_WLS" = "$_WPS" ] && same_file "$_WSRC" "$WIFIDRVO"; then _WLIVE=patched
    elif [ "$_WLS" = "$_WSTOCK" ]; then _WLIVE=stock
    elif wifi_row p "$_WLS" && [ "$_WR_S" = "$_WSTOCK" ]; then _WLIVE="other ($_WR_N)"
    else
        echo "  ERROR: $WIFIDRVO ($_WLS) is neither the stock driver of $_WN ($_WSTOCK)"
        echo "         nor a known patched one (firmware update?) - left unchanged"
        return 1
    fi

    # 1. stock copy - once, never overwritten
    _WSAVE=
    if [ -f "$WIFIDRVS" ]; then
        if [ "$(wifi_sum "$WIFIDRVS")" != "$_WSTOCK" ]; then
            echo "  ERROR: $WIFIDRVS is not the stock driver of $_WN ($_WSTOCK) - nothing changed"
            return 1
        fi
        echo "  ok    stock copy $WIFIDRVS (kept)"
    elif [ "$_WLIVE" = stock ]; then
        _WSAVE="$WIFIDRVO"
    elif [ "$(wifi_sum "$WIFIDRVO.carplay-stock")" = "$_WSTOCK" ]; then
        _WSAVE="$WIFIDRVO.carplay-stock"        # saved by wifidrv.sh
    else
        echo "  ERROR: $WIFIDRVO is already patched and there is no stock copy"
        echo "         ($WIFIDRVS) to restore it from - nothing changed"
        return 1
    fi

    if [ "$_WLIVE" = patched ] && [ -z "$_WSAVE" ]; then
        echo "  ok    $WIFIDRVO is already the patched driver ($_WN)"
        return 0
    fi

    wifi_rw || return 1
    if [ -n "$_WSAVE" ]; then
        mkdir -p "${WIFIDRVS%/*}" 2>/dev/null
        if wifi_put "$_WSAVE" "$WIFIDRVS"; then
            echo "  saved $_WSAVE -> $WIFIDRVS"
        else
            echo "  ERROR: could not save the stock driver to $WIFIDRVS - nothing changed"
            wifi_ro; return 1
        fi
    fi
    if [ "$_WLIVE" = patched ]; then
        echo "  ok    $WIFIDRVO is already the patched driver ($_WN)"
    elif wifi_put "$_WSRC" "$WIFIDRVO"; then
        echo "  patched $WIFIDRVO ($_WN, was $_WLIVE)"
        echo "  REBOOT: io-pkt loads the driver only at boot."
    else
        echo "  ERROR: could not write $WIFIDRVO - it is unchanged"
        wifi_ro; return 1
    fi
    wifi_ro
    return 0
}

restore_wifi()
{
    echo ""
    echo "============================================================"
    echo "Wi-Fi driver: stock driver back  ($WIFIDRVO)"
    echo "============================================================"
    if [ "$(wifi_mode)" = boot ] || [ -f "$WIFI_ON" ]; then restore_wifi_boot; return $?; fi
    [ -f "$WIFIDRVO" ] || { echo "  skip: $WIFIDRVO not found"; return 0; }
    if ! wifi_can; then
        if [ -f "$WIFIDRVS" ]; then
            echo "  WARN  no cksum (not on this unit, none at $WIFI_RCC_CKSUM) - the drivers"
            echo "        cannot be identified; left as they are"
            return 1
        fi
        echo "  ok    no stock copy: the driver was not patched by this script"
        return 0
    fi
    _WLS=$(wifi_sum "$WIFIDRVO")
    if [ ! -f "$WIFIDRVS" ]; then
        if wifi_row p "$_WLS"; then
            echo "  ERROR: $WIFIDRVO is patched ($_WR_N) but there is no stock copy $WIFIDRVS - left unchanged"
            return 1
        fi
        echo "  ok    no stock copy: the driver was not patched by this script"
        return 0
    fi
    _WSS=$(wifi_sum "$WIFIDRVS")
    if wifi_row p "$_WSS"; then
        echo "  ERROR: the stock copy $WIFIDRVS is a patched driver ($_WR_N) - no stock to restore, left unchanged"
        return 1
    fi
    if [ "$_WLS" = "$_WSS" ] && same_file "$WIFIDRVS" "$WIFIDRVO"; then
        echo "  ok    $WIFIDRVO is the stock driver"
        wifi_rw || return 1
        rm -f "$WIFIDRVS" && rmdir "${WIFIDRVS%/*}" 2>/dev/null
        echo "  removed the stock copy $WIFIDRVS"
        wifi_ro
        return 0
    fi
    if ! wifi_row p "$_WLS"; then
        echo "  WARN  $WIFIDRVO ($_WLS) is not a known patched driver (firmware update?)"
        echo "        - left as it is, stock copy $WIFIDRVS kept"
        return 1
    fi
    if [ "$_WSS" != "$_WR_S" ]; then
        echo "  ERROR: $WIFIDRVS ($_WSS) is not the stock driver of $_WR_N ($_WR_S) - left unchanged"
        return 1
    fi
    wifi_rw || return 1
    if wifi_put "$WIFIDRVS" "$WIFIDRVO"; then
        echo "  restored stock $WIFIDRVO (was $_WR_N)"
        rm -f "$WIFIDRVS" && rmdir "${WIFIDRVS%/*}" 2>/dev/null
        echo "  removed the stock copy $WIFIDRVS"
        echo "  REBOOT: io-pkt loads the driver only at boot."
    else
        echo "  ERROR: could not write $WIFIDRVO - it is unchanged (stock copy kept)"
        wifi_ro; return 1
    fi
    wifi_ro
    return 0
}

# check: which driver is on flash, the stock copy, loaded by io-pkt
check_wifi()
{
    echo ""
    if [ "$(wifi_mode)" = boot ]; then check_wifi_boot; return 0; fi
    echo "--- Wi-Fi driver ($WIFIDRVO) ---"
    if [ ! -f "$WIFIDRVO" ]; then echo "  -     no such driver on this unit"; return; fi
    if ! wifi_can; then
        echo "  -     not identified (no cksum here or at $WIFI_RCC_CKSUM) - patchwifi leaves it alone"
        [ -f "$WIFIDRVS" ] && echo "        a stock copy $WIFIDRVS is there"
        return 0
    fi
    [ "$WIFI_CKSUM" = cksum ] || echo "  -     cksum: $WIFI_CKSUM"
    _WLS=$(wifi_sum "$WIFIDRVO")
    if wifi_row p "$_WLS"; then
        ok "patched driver ($_WR_N, cksum $_WLS)"
        if [ ! -f "$WIFIDRVS" ]; then
            fail "no stock copy $WIFIDRVS - restorewifi cannot put stock back"
        elif [ "$(wifi_sum "$WIFIDRVS")" = "$_WR_S" ]; then
            ok "stock copy $WIFIDRVS"
        else
            fail "$WIFIDRVS is not the stock driver of $_WR_N"
        fi
        [ "$_WR_I" = "- -" ] || [ "$(wifi_sum "$WIFI_IOPKT")" = "$_WR_I" ] || \
            warn "$WIFI_IOPKT is not the io-pkt of $_WR_N - the driver runs its fixes only (runtime part off)"
    elif wifi_row s "$_WLS"; then
        echo "  -     stock driver (${_WR_N%%-*} firmware, cksum $_WLS)"
        if [ -f "$ROOT$WIFIDRVP" ] || [ -f "$WIFIDRVP" ]; then
            echo "        the pack has a patched driver: $0 patchwifi (then reboot)"
        fi
    else
        warn "unknown driver (cksum $_WLS) - not in WIFI_KNOWN"
    fi
    # loaded: listed in io-pkt's memory map, or its interfaces exist (uap0, mlan0)
    _WIP=$(pids_of io-pkt-v6-hc)
    if [ -n "$_WIP" ] && pids_have_lib "$_WIP" 'wlan-sdiorm'; then
        ok "io-pkt (pid $_WIP) has the Wi-Fi driver loaded (a file changed since boot is used after a reboot)"
    elif ifconfig uap0 >/dev/null 2>&1 || ifconfig mlan0 >/dev/null 2>&1; then
        ok "Wi-Fi driver attached in io-pkt (uap0/mlan0 present; a file changed since boot is used after a reboot)"
    else
        warn "no uap0/mlan0 - the Wi-Fi driver is not attached in io-pkt"
    fi
}

# ============================================================
# spa (QC 5092, v5.7 U4): the patched audio driver   (patchdeva / restoredeva)
# ============================================================
#
# The spa part (surround for CarPlay media) needs deva-ctrl-qc.so with LuKa's patch (his
# docs/stock-patches/deva-ctrl-qc.so.md): six voices on mpl5_dio_ent (the 5.1 stream),
# 48 kHz navigation prompts, 24 kHz voice and calls. io-audio loads the driver at boot.
# patchdeva / restoredeva work as patchwifi / restorewifi do on QC: the stock copy saved
# ONCE as $DEVAS, the pack's driver copied next to the live one, checked (cksum), renamed
# over it; active after a REBOOT. Only for a known stock driver (DEVA_KNOWN), and only on a
# car with the external amplifier (RCC E2P 0xFC = 02, B&O / Bose; read into $SPA_AMPF):
# on the unit's own amplifier a 5.1 stream plays as left / right only, so there the driver
# stays stock and the part off. install runs it when the pack has the part (and puts the
# stock driver back when it has not, after an earlier spa pack); uninstall restores.
DEVAO=/mnt/app/armle/lib/dll/deva-ctrl-qc.so            # the driver io-audio loads
DEVAS=/mnt/app/armle/lib/dll/stock/deva-ctrl-qc.so      # saved stock driver
DEVAP=/mnt/ota/wcp/spa/deva-ctrl-qc.so                  # patched driver (pack)
SPA_AMPF="$BASE/spa_amp"                                # external / internal / unknown
# <name> <stock driver "crc size"> <patched driver "crc size"> (POSIX cksum, as on the unit)
DEVA_KNOWN="
5092 325683668 694904   3581103800 694904
"

# deva_row <s|p> "<crc> <size>": the DEVA_KNOWN line whose stock (s) or patched (p) driver
# it is. Sets _DR_N, _DR_S, _DR_P. No case statement in here (it runs inside $( )).
deva_row()
{
    _DR_N=; _DR_S=; _DR_P=
    _DR=$(echo "$DEVA_KNOWN" | while read _a _b _c _d _e; do
              [ -n "$_a" ] || continue
              if [ "$1" = s ] && [ "$_b $_c" = "$2" ]; then echo "$_a $_b $_c $_d $_e"; fi
              if [ "$1" = p ] && [ "$_d $_e" = "$2" ]; then echo "$_a $_b $_c $_d $_e"; fi
          done | head -1)
    [ -n "$_DR" ] || return 1
    set -- $_DR
    _DR_N=$1; _DR_S="$2 $3"; _DR_P="$4 $5"
    return 0
}

# deva_src: the pack's patched driver (prepared tree first, no link needed) in _DSRC;
# empty: the pack has no spa part
deva_src()
{
    _DSRC="$ROOT$DEVAP"
    [ -f "$_DSRC" ] || _DSRC="$DEVAP"
    [ -f "$_DSRC" ] || _DSRC=
}

# spa_amp_read: RCC E2P 0xFC (Sound_System: 02 = external MOST amplifier, B&O / Bose;
# 01 = the unit's own) -> SPA_AMP external / internal / unknown, kept in $SPA_AMPF.
# modifyE2P prints "0x<addr> <hex>" and can block until the RCC's E2P service is up:
# at most 10 s here (as upstream's installer).
spa_amp_read()
{
    _SAO=/tmp/.spa_e2p.$$
    rm -f "$_SAO"
    ${SPA_E2P_READ:-on -f rcc /usr/apps/modifyE2P r FC 1} > "$_SAO" 2>/dev/null &
    _SAP=$!
    _SAI=0
    while kill -0 $_SAP 2>/dev/null && [ $_SAI -lt 10 ]; do sleep 1; _SAI=$((_SAI + 1)); done
    kill $_SAP 2>/dev/null
    _SAB=
    while read _SAA _SAR || [ -n "$_SAA" ]; do      # a last line without a newline too
        case "$_SAA" in 0x*|0X*) ;; *) continue ;; esac
        set -- $_SAR
        _SAB=$1
        break
    done < "$_SAO"
    rm -f "$_SAO"
    _SAB=${_SAB%"${_SAB#??}"}                 # the first byte (bytes spaced or not)
    case "$_SAB" in
        02) SPA_AMP=external ;;
        01) SPA_AMP=internal ;;
        *)  SPA_AMP=unknown ;;
    esac
    echo "$SPA_AMP" > "$SPA_AMPF" 2>/dev/null
}

# spa_ready: 0 = this car runs the spa part (QC, external amplifier, the patched driver on
# flash); else 1, SPA_WHY says why. start links and lists the part only then.
spa_ready()
{
    SPA_WHY=
    if [ "$PLAT" != QC ]; then SPA_WHY="not a QC unit"; return 1; fi
    _SAM=$(cat "$SPA_AMPF" 2>/dev/null)
    if [ "$_SAM" != external ]; then
        SPA_WHY="amplifier ${_SAM:-not read} (it needs the external one; install reads it, or $0 spaamp)"
        return 1
    fi
    if ! wifi_can; then SPA_WHY="no cksum - $DEVAO cannot be identified"; return 1; fi
    _SDL=$(wifi_sum "$DEVAO")
    if deva_row p "$_SDL"; then return 0; fi
    if deva_row s "$_SDL"; then SPA_WHY="$DEVAO is the stock driver ($0 patchdeva, then reboot)"
    else SPA_WHY="$DEVAO (${_SDL:-missing}) is not a known audio driver (DEVA_KNOWN)"; fi
    return 1
}

# patch_deva [quiet]: the pack's patched driver over the stock one, on a car with the
# external amplifier (read again here). quiet (install): nothing printed without the part.
patch_deva()
{
    deva_src
    if [ -z "$_DSRC" ]; then
        [ "$1" = quiet ] || echo "  skip: no spa part in the pack ($DEVAP)"
        return 0
    fi
    echo ""
    echo "============================================================"
    echo "spa: patched audio driver  ($DEVAO)"
    echo "============================================================"
    if [ "$PLAT" != QC ]; then echo "  skip: not a QC unit"; return 0; fi
    spa_amp_read
    case "$SPA_AMP" in
        external) echo "  amplifier: external (RCC E2P 0xFC = 02) - surround possible" ;;
        internal) echo "  amplifier: internal (RCC E2P 0xFC = 01) - the spa part stays off, the driver stock"
                  restore_deva quiet
                  return $? ;;
        *)        echo "  amplifier: not readable (on -f rcc /usr/apps/modifyE2P r FC 1) - the spa part stays off;"
                  echo "             again later: $0 spaamp, then $0 patchdeva"
                  return 0 ;;
    esac
    [ -f "$DEVAO" ] || { echo "  skip: $DEVAO not found"; return 0; }
    if ! wifi_can; then
        echo "  skip: no cksum - the drivers cannot be identified, nothing changed"
        return 0
    fi
    _DPS=$(wifi_sum "$_DSRC")
    if ! deva_row p "$_DPS"; then
        echo "  ERROR: $_DSRC ($_DPS) is not a known patched driver (DEVA_KNOWN) - nothing changed"
        return 1
    fi
    _DN=$_DR_N; _DSTOCK=$_DR_S
    _DLS=$(wifi_sum "$DEVAO")
    # the live file: stock, or already this patched driver - anything else is left alone
    _DLIVE=
    if [ "$_DLS" = "$_DPS" ] && same_file "$_DSRC" "$DEVAO"; then _DLIVE=patched
    elif [ "$_DLS" = "$_DSTOCK" ]; then _DLIVE=stock
    else
        echo "  ERROR: $DEVAO ($_DLS) is neither the stock driver of $_DN ($_DSTOCK)"
        echo "         nor its patched one (firmware update?) - left unchanged"
        return 1
    fi
    # 1. stock copy - once, never overwritten
    _DSAVE=
    if [ -f "$DEVAS" ]; then
        if [ "$(wifi_sum "$DEVAS")" != "$_DSTOCK" ]; then
            echo "  ERROR: $DEVAS is not the stock driver of $_DN ($_DSTOCK) - nothing changed"
            return 1
        fi
        echo "  ok    stock copy $DEVAS (kept)"
    elif [ "$_DLIVE" = stock ]; then
        _DSAVE="$DEVAO"
    else
        echo "  ERROR: $DEVAO is already patched and there is no stock copy"
        echo "         ($DEVAS) to restore it from - nothing changed"
        return 1
    fi
    if [ "$_DLIVE" = patched ] && [ -z "$_DSAVE" ]; then
        echo "  ok    $DEVAO is already the patched driver ($_DN)"
        return 0
    fi
    wifi_rw || return 1
    if [ -n "$_DSAVE" ]; then
        mkdir -p "${DEVAS%/*}" 2>/dev/null
        if wifi_put "$_DSAVE" "$DEVAS"; then
            echo "  saved $_DSAVE -> $DEVAS"
        else
            echo "  ERROR: could not save the stock driver to $DEVAS - nothing changed"
            wifi_ro; return 1
        fi
    fi
    if [ "$_DLIVE" = patched ]; then
        echo "  ok    $DEVAO is already the patched driver ($_DN)"
    elif wifi_put "$_DSRC" "$DEVAO"; then
        echo "  patched $DEVAO ($_DN: 6 voices on mpl5_dio_ent, 48 kHz nav, 24 kHz voice)"
        echo "  REBOOT: io-audio loads the driver only at boot."
    else
        echo "  ERROR: could not write $DEVAO - it is unchanged"
        wifi_ro; return 1
    fi
    wifi_ro
    return 0
}

# restore_deva [quiet]: the stock driver back (uninstall; install on a car without the
# external amplifier or with a pack without the part). quiet: nothing printed when there
# is nothing to do (no stock copy: never patched by this script).
restore_deva()
{
    if [ ! -f "$DEVAS" ]; then
        [ "$1" = quiet ] || echo "  ok    no stock copy $DEVAS: the audio driver was not patched by this script"
        return 0
    fi
    echo ""
    echo "============================================================"
    echo "spa: stock audio driver back  ($DEVAO)"
    echo "============================================================"
    if ! wifi_can; then
        echo "  WARN  no cksum - the drivers cannot be identified; left as they are"
        return 1
    fi
    _DSS=$(wifi_sum "$DEVAS")
    if ! deva_row s "$_DSS"; then
        echo "  ERROR: the stock copy $DEVAS (${_DSS:-unreadable}) is not a known stock driver - left unchanged"
        return 1
    fi
    _DLS=$(wifi_sum "$DEVAO")
    if [ "$_DLS" = "$_DSS" ] && same_file "$DEVAS" "$DEVAO"; then
        echo "  ok    $DEVAO is the stock driver"
        wifi_rw || return 1
        rm -f "$DEVAS" && rmdir "${DEVAS%/*}" 2>/dev/null
        echo "  removed the stock copy $DEVAS"
        wifi_ro
        return 0
    fi
    if [ "$_DLS" != "$_DR_P" ]; then
        echo "  WARN  $DEVAO (${_DLS:-missing}) is not the patched driver of $_DR_N (firmware update?)"
        echo "        - left as it is, stock copy $DEVAS kept"
        return 1
    fi
    wifi_rw || return 1
    if wifi_put "$DEVAS" "$DEVAO"; then
        echo "  restored stock $DEVAO (was $_DR_N patched)"
        rm -f "$DEVAS" && rmdir "${DEVAS%/*}" 2>/dev/null
        echo "  removed the stock copy $DEVAS"
        echo "  REBOOT: io-audio loads the driver only at boot."
    else
        echo "  ERROR: could not write $DEVAO - it is unchanged (stock copy kept)"
        wifi_ro; return 1
    fi
    wifi_ro
    return 0
}

# install: the spa part's driver step - the part in the pack: patch_deva (it reads the
# amplifier); not in the pack: the stock driver back if an earlier pack patched it
spa_install()
{
    deva_src
    if [ -n "$_DSRC" ]; then patch_deva quiet
    else restore_deva quiet
    fi
}

# spaamp: the amplifier coding read again
spa_amp_cmd()
{
    echo ""
    echo "--- spa: amplifier coding (RCC E2P 0xFC) ---"
    spa_amp_read
    echo "  $SPA_AMP (kept in $SPA_AMPF)"
    if [ "$SPA_AMP" = external ]; then
        echo "  the patched audio driver: $0 patchdeva (then reboot)"
    fi
}

# ============================================================
# touch cursor (QC, v5.7 W6b2): the display manager's blend   (patchdm / restoredm)
# ============================================================
#
# LuKa's touch cursor (MHI2Q-2026-12-13) puts its ring - displayable 97, drawn by the rgi
# module of libmhi2q_dio.so - between the HMI (16) and the CarPlay video (59) on the CarPlay
# screen (context 78). With three layers the stock GLES2 blend of libdm_modMain.so
# (CGLRenderer::drawDisplayable) would change how HMI popups look over the video; his fix
# (binpatch.py "displaymanager": alpha factors GL_ONE / GL_ONE_MINUS_SRC_ALPHA, two
# instructions) keeps them as stock. patchdm makes the patched library from the live stock one
# with sfpatch (by signature - the site must be found exactly once, else nothing changes),
# checks it in /tmp (patched, and sfpatch -r gives the stock file back), saves the stock copy
# ONCE as $DMS and puts the result over the live library; active after a REBOOT. By hand, and
# (5.7 #115) by install where the pack has the ring program (dm_install). start lists the part "cursor" (the Smartphone menu's Touchpad
# rows, the ring, the HMI's 3-layer context 78) only while the live library has the fix.
# restoredm (and uninstall) put the stock library back (the stock copy, else sfpatch -r).
DMO=/mnt/app/eso/lib/libdm_modMain.so                   # the display manager's library
DMS=/mnt/app/eso/lib/stock/libdm_modMain.so             # saved stock library
SFPATCH=/mnt/app/eso/hmi/lib/sfpatch                    # in the tree (every QC hook pack)
DM_TMP=/tmp/sf_libdm_modMain.so

# sfpatch_bin: the tool, prepared tree first, in $_SFB; false when there is none
sfpatch_bin()
{
    _SFB=
    for _SFC in "$ROOT$SFPATCH" "$SFPATCH"; do
        if [ -x "$_SFC" ]; then _SFB=$_SFC; return 0; fi
    done
    return 1
}

# dm_state [file]: $_DMST = patched / stock / unknown (the site not found exactly once:
# another build) / none (no file or no sfpatch); false only for none
dm_state()
{
    _DMF=${1:-$DMO}
    _DMST=none
    [ -f "$_DMF" ] || return 1
    sfpatch_bin || return 1
    "$_SFB" displaymanager "$_DMF" - >/dev/null 2>&1
    case $? in
        0) _DMST=stock ;;
        3) _DMST=patched ;;
        *) _DMST=unknown ;;
    esac
    return 0
}

patch_dm()
{
    echo ""
    echo "============================================================"
    echo "touch cursor: display manager blend  ($DMO)"
    echo "============================================================"
    if [ "$PLAT" != QC ]; then echo "  skip: not a QC unit"; return 0; fi
    sfpatch_bin || { echo "  skip: no sfpatch in the pack ($SFPATCH)"; return 0; }
    [ -f "$DMO" ] || { echo "  skip: $DMO not found"; return 0; }
    dm_state
    case $_DMST in
        stock) ;;
        patched)
            echo "  ok    $DMO already has the blend fix"
            if [ -f "$DMS" ]; then echo "  ok    stock copy $DMS (kept)"
            else echo "  WARN  no stock copy $DMS - restoredm reverses the patch (sfpatch -r)"
            fi
            return 0 ;;
        *)  echo "  ERROR: $DMO is not a library sfpatch knows (the blend site not found exactly"
            echo "         once - another firmware) - nothing changed, no touch cursor on this unit"
            return 1 ;;
    esac
    # 1. the stock copy - once, never overwritten
    _DMSAVE=
    if [ -f "$DMS" ]; then
        if ! same_file "$DMS" "$DMO"; then
            echo "  ERROR: the stock copy $DMS is not the live stock $DMO (firmware update?)"
            echo "         - nothing changed (remove $DMS by hand when $DMO is the new stock one)"
            return 1
        fi
        echo "  ok    stock copy $DMS (kept)"
    else
        _DMSAVE=1
    fi
    # 2. the patched library made in /tmp and checked before anything on flash changes
    rm -f "$DM_TMP" "$DM_TMP.r"
    if ! "$_SFB" displaymanager "$DMO" "$DM_TMP" >/dev/null 2>&1 || ! dm_state "$DM_TMP" ||
       [ "$_DMST" != patched ] || ! "$_SFB" -r displaymanager "$DM_TMP" "$DM_TMP.r" >/dev/null 2>&1 ||
       ! same_file "$DMO" "$DM_TMP.r"; then
        echo "  ERROR: sfpatch did not give a checked patched library - nothing changed"
        rm -f "$DM_TMP" "$DM_TMP.r"
        return 1
    fi
    rm -f "$DM_TMP.r"
    wifi_rw || { rm -f "$DM_TMP"; return 1; }
    if [ -n "$_DMSAVE" ]; then
        mkdir -p "${DMS%/*}" 2>/dev/null
        if wifi_put "$DMO" "$DMS"; then
            echo "  saved $DMO -> $DMS"
        else
            echo "  ERROR: could not save the stock library to $DMS - nothing changed"
            rm -f "$DM_TMP"; wifi_ro; return 1
        fi
    fi
    if wifi_put "$DM_TMP" "$DMO"; then
        echo "  patched $DMO (LuKa's GLES2 SRC_OVER alpha fix: HMI popups over the CarPlay video as"
        echo "          stock with the touch cursor's ring between them)"
        echo "  REBOOT: the display manager loads the library at boot; then Smartphone menu -> Touchpad mode"
    else
        echo "  ERROR: could not write $DMO - it is unchanged (stock copy kept)"
        rm -f "$DM_TMP"; wifi_ro; return 1
    fi
    rm -f "$DM_TMP"
    wifi_ro
    return 0
}

# 5.7 #115: install - QC with the ring program in the pack (as cring_install sets NVIDIA's switch): patchdm. Only the
# libraries sfpatch knows (5092, 3638); another one, or a stock copy that is not the live library (firmware update):
# nothing changed, said, the install goes on. Touchpad mode stays D-pad until Cursor is chosen; restoredm / uninstall
# put the stock library back (a later install patches it again).
dm_install()
{
    [ "$PLAT" = QC ] || return 0
    [ -f "$ROOT$RGI_DIR/cursor_ring" ] || [ -f "$RGI_DIR/cursor_ring" ] || return 0
    patch_dm || echo "  (the install goes on - the touch cursor stays off on this unit)"
    return 0
}

# restore_dm [quiet]: the stock library back (uninstall, restoredm). quiet: nothing printed
# when there is nothing to do (neither patched nor a stock copy: never patched here).
restore_dm()
{
    dm_state
    if [ ! -f "$DMS" ] && [ "$_DMST" != patched ]; then
        [ "$1" = quiet ] || echo "  ok    $DMO was not patched by this script (no stock copy $DMS)"
        return 0
    fi
    echo ""
    echo "============================================================"
    echo "touch cursor: stock display manager library back  ($DMO)"
    echo "============================================================"
    if [ "$_DMST" = stock ]; then
        echo "  ok    $DMO is stock"
        if [ -f "$DMS" ]; then
            wifi_rw || return 1
            rm -f "$DMS" && rmdir "${DMS%/*}" 2>/dev/null
            echo "  removed the stock copy $DMS"
            wifi_ro
        fi
        return 0
    fi
    if [ "$_DMST" != patched ]; then
        echo "  WARN  $DMO is not the patched library ($_DMST - firmware update, or no sfpatch)"
        echo "        - left as it is"
        return 1
    fi
    _DMB=
    if [ -f "$DMS" ] && dm_state "$DMS" && [ "$_DMST" = stock ]; then
        _DMB=$DMS
    else
        rm -f "$DM_TMP"
        if "$_SFB" -r displaymanager "$DMO" "$DM_TMP" >/dev/null 2>&1 && dm_state "$DM_TMP" &&
           [ "$_DMST" = stock ]; then
            _DMB=$DM_TMP
            echo "  -     no usable stock copy: the patch reversed (sfpatch -r)"
        else
            echo "  ERROR: no stock copy and the patch could not be reversed - left as it is"
            rm -f "$DM_TMP"; return 1
        fi
    fi
    wifi_rw || { rm -f "$DM_TMP"; return 1; }
    if wifi_put "$_DMB" "$DMO"; then
        echo "  restored stock $DMO"
        rm -f "$DM_TMP"
        if [ -f "$DMS" ]; then rm -f "$DMS" && rmdir "${DMS%/*}" 2>/dev/null; echo "  removed the stock copy $DMS"; fi
        echo "  REBOOT: the display manager loads the library at boot."
    else
        echo "  ERROR: could not write $DMO - it is unchanged"
        rm -f "$DM_TMP"; wifi_ro; return 1
    fi
    wifi_ro
    return 0
}

# cursortest (NVIDIA, v5.7 N2a; QC, 5.7 #105): test clients of the ring daemon (mhi2/cursor_ring, mhi2q/cursor_ring)
# - a ring moving, resting and clicking (demo), standing at X,Y (at), a letter's ink (ink), a word in ink (write,
# QC 5.7 #106: letters, digits, space - . ! ?, at most 24); the daemon makes window 97 at the first one
cursor_test()
{
    if [ "$PLAT" != NV ] && [ "$PLAT" != QC ]; then echo "cursortest: QC and NVIDIA only"; return 1; fi
    if [ ! -x "$RGI_DIR/cursor_ring" ]; then echo "cursortest: no $RGI_DIR/cursor_ring in this pack"; return 1; fi
    if [ "$1" != demo ] && [ "$1" != at ] && [ "$1" != ink ] && [ "$1" != write ]; then
        echo "usage: $0 cursortest demo [seconds] | at X Y [seconds] | ink [seconds] | write TEXT [seconds] (QC)"
        return 1
    fi
    if [ "$1" = write ] && [ "$PLAT" != QC ]; then
        echo "cursortest write: QC only (not in the NVIDIA ring daemon yet) - $0 cursortest ink"
        return 1
    fi
    if [ "$1" = write ] && [ -z "$2" ]; then
        echo "usage: $0 cursortest write TEXT [seconds]   e.g. $0 cursortest write Congo 10"
        return 1
    fi
    _CFN=$(cat "$FEATURES" 2>/dev/null)
    if [ "$PLAT" = QC ]; then
        case " $_CFN " in
            *" cursor_ring "*) ;;
            *) echo "cursortest: the ring program is not listed in $FEATURES (the cursor part needs patchdm;"
               echo "            /mnt/ota/app/cursor_ring_off keeps it off) - the ring is the rgi hook's, if any"
               return 1 ;;
        esac
        "$RGI_DIR/cursor_ring" "$@"
        return $?
    fi
    case " $_CFN " in
        *" cursor_ring "*|*" cursor "*) ;;
        *) echo "cursortest: the ring is not listed in $FEATURES - no ring daemon, no displayable 97."
           echo "            touch $CRING_SW (install sets it), reboot, then again (NVIDIA: 3346, A3)"
           return 1 ;;
    esac
    "$RGI_DIR/cursor_ring" "$@"
}

# check: the ring daemon / program (NVIDIA N2a; QC 5.7 #105) - running, its supervisor, its window
cring_status()
{
    _CC=$(pidin ar 2>/dev/null | grep -v grep | grep -c "cursor_ring daemon")
    _CS=$(pidin ar 2>/dev/null | grep -v grep | grep -c "cursor_ring_sup.sh")
    if [ -f /mnt/ota/app/cursor_ring_off ]; then echo "  -     ring daemon: off (/mnt/ota/app/cursor_ring_off)"
    elif [ -f /tmp/cursor_ring_disable ]; then warn "ring daemon: off - $(cat /tmp/cursor_ring_disable 2>/dev/null)"
    elif [ "$_CC" = 0 ]; then warn "cursor_ring daemon not running (started $SF_CRING_DELAY s after start) - /tmp/cursor_ring.log"
    elif [ "$_CC" = 1 ]; then ok "cursor_ring daemon running"
    else fail "cursor_ring daemon running $_CC times (must be 1)"
    fi
    [ "$_CS" -gt 1 ] && fail "cursor_ring_sup.sh running $_CS times (must be 1)"
    if [ "$_CC" = 1 ]; then
        if [ "$(cat /tmp/cursor_ring.ready 2>/dev/null)" = 1 ]; then ok "ring window 97: made, ready - $0 cursortest demo | at X Y"
        elif [ "$PLAT" = QC ]; then echo "  -     ring window 97: not made / adopted yet (made at the HMI's hello at its start, or $0 cursortest demo)"
        else echo "  -     ring window 97: not made yet (made at the HMI's hello off the CarPlay screen, or $0 cursortest demo)"
        fi
    fi
}

# check: the touch cursor - the library, the part, the menu's mode
check_cursor()
{
    if [ "$PLAT" = NV ]; then
        [ -f "$RGI_DIR/cursor_ring" ] || return 0
        echo ""
        echo "--- touch cursor (NVIDIA: ring daemon test, v5.7 N2a; A3 5.7 #110) ---"
        if [ -x "$RGI_DIR/cursor_ring" ]; then ok "$RGI_DIR/cursor_ring"; else warn "$RGI_DIR/cursor_ring not executable"; fi
        if [ -f "$CRING_SUP" ]; then ok "$CRING_SUP"; else warn "no $CRING_SUP - the daemon is not started"; fi
        if [ -f /mnt/app/eso/hmi/lib/cursor_blank.png ]; then ok "/mnt/app/eso/hmi/lib/cursor_blank.png"
        else warn "no /mnt/app/eso/hmi/lib/cursor_blank.png - the HMI cannot make displayable 97"
        fi
        # 5.7 #110: the A3's HMI makes it from the 800 x 480 one
        if [ -f /mnt/app/eso/hmi/lib/cursor_blank_800.png ]; then ok "/mnt/app/eso/hmi/lib/cursor_blank_800.png (A3)"
        else warn "no /mnt/app/eso/hmi/lib/cursor_blank_800.png - an A3 HMI cannot make displayable 97"
        fi
        if [ -f "$CRING_SW" ]; then echo "  -     switch $CRING_SW: set"
        elif [ -f "$CRING_SW_OLD" ]; then echo "  -     switch: the old name $CRING_SW_OLD (start renames it to $CRING_SW)"
        else echo "  -     switch $CRING_SW: not set (no ring - stock; install sets it, or touch it and reboot)"
        fi
        _CFN=$(cat "$FEATURES" 2>/dev/null)
        case " $_CFN " in
            *" cursor_ring "*)
                ok "ring: listed (in $FEATURES)"
                cring_status
                ;;
            *)  echo "  -     ring: not listed" ;;
        esac
        return 0
    fi
    [ "$PLAT" = QC ] || return 0
    sfpatch_bin || [ -f "$DMS" ] || return 0
    echo ""
    echo "--- touch cursor (MMI touchpad as a pointer on CarPlay) ---"
    dm_state
    case $_DMST in
        patched) ok "$DMO has the blend fix"
                 if [ -f "$DMS" ]; then ok "stock copy $DMS"
                 else warn "no stock copy $DMS (restoredm reverses the patch)"
                 fi ;;
        stock)   echo "  -     $DMO is stock (for the touch cursor: $0 patchdm or install, then reboot)" ;;
        unknown) warn "$DMO: the blend site not found exactly once (another firmware) - no touch cursor" ;;
        *)       echo "  -     no sfpatch or no $DMO" ;;
    esac
    _CFN=$(cat "$FEATURES" 2>/dev/null)
    case " $_CFN " in
        *" cursor "*) ok "cursor part: on (in $FEATURES)" ;;
        *)            echo "  -     cursor part: off (start lists it while the library has the fix)" ;;
    esac
    # v5.7 #105: the ring program (CarPlay and Android Auto) or the rgi hook's overlay (CarPlay only)
    case " $_CFN " in
        *" cursor_ring "*)
            ok "ring: the ring program $RGI_DIR/cursor_ring (listed in $FEATURES)"
            if [ -f "$CRING_SUP" ]; then ok "$CRING_SUP"; else warn "no $CRING_SUP - the ring program is not started"; fi
            cring_status ;;
        *" cursor "*)
            if [ -f /mnt/ota/app/cursor_ring_off ]; then echo "  -     ring: the rgi hook's in the CarPlay receiver (/mnt/ota/app/cursor_ring_off) - none in Android Auto"
            elif [ -f "$RGI_DIR/cursor_ring" ]; then echo "  -     ring: the rgi hook's (the ring program not listed: start before this pack?)"
            else echo "  -     ring: the rgi hook's in the CarPlay receiver (no ring program in this pack) - none in Android Auto"
            fi ;;
    esac
    if [ -f /mnt/ota/app/touchpad_cursor ]; then echo "  -     Touchpad mode: Cursor"
    else echo "  -     Touchpad mode: D-pad"
    fi
}

# check: the spa part - amplifier, driver, switches, the image in dio_manager
check_spa()
{
    deva_src
    _SPH=0
    grep -qFx /mnt/app/eso/lib/libmhi2q_spa.so "$LINKSF" 2>/dev/null && _SPH=1
    [ "$_SPH" = 1 ] || [ -n "$_DSRC" ] || [ -f "$DEVAS" ] || return 0
    echo ""
    echo "--- spa: surround for CarPlay media ---"
    _SAM=$(cat "$SPA_AMPF" 2>/dev/null)
    echo "  -     amplifier (read at install): ${_SAM:-not read}"
    if wifi_can; then
        _SDL=$(wifi_sum "$DEVAO")
        if deva_row p "$_SDL"; then
            ok "patched audio driver $DEVAO ($_DR_N, cksum $_SDL)"
            if [ -f "$DEVAS" ] && [ "$(wifi_sum "$DEVAS")" = "$_DR_S" ]; then
                ok "stock copy $DEVAS"
            else
                fail "no stock copy $DEVAS (or not the stock driver) - restoredeva cannot put stock back"
            fi
        elif deva_row s "$_SDL"; then
            echo "  -     stock audio driver $DEVAO ($_DR_N, cksum $_SDL)"
        else
            warn "unknown audio driver $DEVAO (cksum ${_SDL:-none}) - not in DEVA_KNOWN"
        fi
    else
        echo "  -     audio driver not identified (no cksum)"
    fi
    _SFN=$(cat "$FEATURES" 2>/dev/null)
    if spa_ready; then
        case " $_SFN " in
            *" spa "*) ok "spa part: on (in $FEATURES)" ;;
            *)         warn "spa part: ready - active from the next start (reboot)" ;;
        esac
    else
        echo "  -     spa part: not active - $SPA_WHY"
    fi
    [ -f /mnt/ota/app/spa_off ] && echo "  off   switched off (/mnt/ota/app/spa_off): stock CarPlay audio from the next connection"
    _SUL=normal
    [ -f /mnt/ota/app/spa_upmix_intense ] && _SUL=intense
    [ -f /mnt/ota/app/spa_upmix_off ] && _SUL=off
    echo "  -     UpMix level: $_SUL"
    _SDP=$(pids_of 'dio_manager')
    if [ -n "$_SDP" ] && pids_have_lib "$_SDP" 'libmhi2q_spa\.so'; then
        ok "dio_manager (pid $_SDP) has libmhi2q_spa.so loaded (its log: /tmp/carplay_hook.log)"
    elif [ -n "$_SDP" ]; then
        echo "  -     dio_manager (pid $_SDP) runs without libmhi2q_spa.so"
    fi
}

# --- links / files / processes --------------------------------

# PIDs of processes whose arguments contain $1
pids_of()
{
    pidin ar 2>/dev/null | grep -v grep | grep -F "$1" |
    while read _P _A; do echo "$_P"; done
}

# Number of mapped objects matching $2 over the PIDs in $1
pids_lib_count()
{
    _PLC=0
    for _P in $1; do
        _PLC=$((_PLC + $(pidin -p "$_P" mem 2>/dev/null | grep -cE "$2")))
    done
    echo "$_PLC"
}

# True if any PID in $1 has a mapped object matching $2 (extended regex)
pids_have_lib()
{
    for _P in $1; do
        pidin -p "$_P" mem 2>/dev/null | grep -E "$2" >/dev/null && return 0
    done
    return 1
}

# $1 = live path, $2 = text: served from the RAM copy or from flash
check_file()
{
    if [ -f "$1" ]; then
        if [ -f "$STATE" ] && [ -f "$RD$1" ]; then ok "$2  ($1, overlay)"
        else ok "$2  ($1, flash)"; fi
    else
        fail "$2 missing  ($1)"
    fi
}

size_of() { wc -c < "$1" 2>/dev/null | (read n; echo $((n + 0))); }

# Merged hook images (mhi2q_hook / mhi2_hook): $1 = image, $2 = module names to look for;
# prints those the image was built with (its tag, e.g. "MHI2Q_HOOK image=dio modules=rgi,
# cpproxy,wcprx parts=..." or "MHI2_HOOK image=ipod modules=rgi ...", read with strings: QNX
# grep does not search binaries), "?" without a strings tool
hook_mods()
{
    type strings >/dev/null 2>&1 || { echo "?"; return; }
    _HT=$(strings "$1" 2>/dev/null | grep "^$IMG_TAG " | head -1)
    _HL=${_HT#*modules=}; _HL=${_HL%% *}
    _HM=""
    [ -n "$_HT" ] && for _M in $2; do
        case ",$_HL," in *",$_M,"*) _HM="$_HM $_M" ;; esac
    done
    echo "${_HM# }"
}
# HOOK_IMG=1: the wrappers use the images (there, and no /mnt/ota/app/hook_legacy)
hook_img_mode()
{
    HOOK_IMG=0
    [ -f "$IMG_MAIN" ] && [ ! -f /mnt/ota/app/hook_legacy ] && HOOK_IMG=1
}

# Known files (POSIX cksum "crc size name"). Add lines from the unit:
#   cksum /mnt/app/eso/lib/libairplay.so  ->  <crc> <size> libairplay-3346-STOCK
# "-STOCK" = ok, "-patched(<lib>)" = fail. A file not listed here is
# still caught by the proxy-name test in check_stock.
KNOWN_SUMS="
1109648048 1389617 gal-3638-patched(libaaproxy.so)
4149625390 1389617 gal-3638-patched(libsdisproxy.so)
2320472471 1405891 gal-5092-patched(libsdisproxy.so)
3670834165 1389617 gal-3638-STOCK
2839327272 1405891 gal-5092-STOCK
3223483532 753372 libairplay-3638-patched(libcpproxy.so)
443997927 753372 libairplay-3638-patched(libirc_mmx_svc.so)
1717114119 763420 libairplay-5092-patched(libirc_mmx_svc.so)
2295309441 753372 libairplay-3638-STOCK
3791488696 763420 libairplay-5092-STOCK
1689631988 703432 libairplay-5089-STOCK
536672421 1272543 gal-5089-STOCK
3873180471 703688 libairplay-4203-STOCK
1405718115 1270731 gal-4203-STOCK
3937521691 703440 libairplay-2035-STOCK
261067161 1272815 gal-2035-STOCK
"

# $1 = live path, $2 = label, $3 = ERE of proxy libs a patched file names.
# With the preload wrappers the hooked files must be STOCK: a patched gal
# or libairplay (DT_NEEDED on a proxy) would load the proxy a second time.
check_stock()
{
    _CS_F="$1"; _CS_N="$2"; _CS_RE="$3"
    if [ ! -f "$_CS_F" ]; then fail "$_CS_N missing  ($_CS_F)"; return; fi
    if grep -E "$_CS_RE" "$_CS_F" >/dev/null 2>&1; then
        fail "$_CS_N is PATCHED (names $_CS_RE) - with the preload the proxy would load twice"
        return
    fi
    if ! wifi_can; then                       # the unit's cksum, else the RCC's
        ok "$_CS_N names no proxy lib (no cksum on this unit)"; return
    fi
    set -- $($WIFI_CKSUM < "$_CS_F" 2>/dev/null)
    _CS_ID=$(echo "$KNOWN_SUMS" | grep "^$1 $2 " | while read a b c; do echo "$c"; done | tail -1)
    case "$_CS_ID" in
        *STOCK*)   ok "$_CS_N is stock ($_CS_ID)" ;;
        *"("*")"*) fail "$_CS_N is PATCHED ($_CS_ID) - with the preload the proxy would load twice" ;;
        *)         ok "$_CS_N names no proxy lib (cksum $1 $2 - add to KNOWN_SUMS as STOCK)" ;;
    esac
}

check_setup()
{
    echo ""
    echo "============================================================"
    echo "$PLAT_NAME CHECK   pack $PACK"
    echo "============================================================"

    echo ""
    echo "--- MMI mode ---"
    _MM=$(run_mode)
    case "$_MM" in
        normal) ok "MMI mode: normal" ;;
        "")     warn "$OOC_STARTUP not readable - mode unknown (start/stop assume normal)" ;;
        *)      warn "MMI mode: $_MM - start/stop do nothing until a normal boot" ;;
    esac

    echo ""
    echo "--- parts ---"
    _HA=0; _HR=0; _HW=0
    if [ -f "$LINKSF" ]; then
        while read _P; do
            feature_of "$_P"
            case "$_FT" in altscreen) _HA=1 ;; rgi|rgilib|hmi) _HR=1 ;; wcp) _HW=1 ;; esac
        done < "$LINKSF"
    fi
    _FNOW=$(cat "$FEATURES" 2>/dev/null)
    for _PT in altscreen rgi wcp; do
        if [ "$_PT" = altscreen ]; then _N="AltScreen (phone map in the cluster)"; _H=$_HA; _PK="$PACK"
        elif [ "$_PT" = rgi ]; then _N="RGI (route guidance in the cluster)"; _H=$_HR; _PK="$PACK or $PACK2"
        else _N="wireless CarPlay"; _H=$_HW; _PK="$PACK2"; fi
        if [ "$_H" = 0 ]; then
            echo "  -     $_N: not installed (in $_PK)"
        elif [ -f "/mnt/ota/app/${_PT}_off" ]; then
            echo "  off   $_N: installed, switched off (/mnt/ota/app/${_PT}_off)"
        else
            case " $_FNOW " in
                *" $_PT "*) ok "$_N: on" ;;
                *)          warn "$_N: installed - active from the next start" ;;
            esac
        fi
    done

    if [ -L "$HMI_STARTUP" ]; then
        if hmi_startup_stock "$ROOT" /tmp/.sf_hmi_stock.json &&
           same_file /tmp/.sf_hmi_stock.json "$ROOT$HMI_STARTUP.src"; then
            ok "HMI startup file: ours, made from this firmware's lsd.jxe (no 20 s wait with CarPlay last)"
        else
            warn "HMI startup file: does not match this firmware's lsd.jxe - the next start makes it again"
        fi
        rm -f /tmp/.sf_hmi_stock.json
    elif [ -f /mnt/ota/app/hmi_startup_off ]; then
        echo "  off   HMI startup file: stock (/mnt/ota/app/hmi_startup_off)"
    elif [ -f "$HMI_JXE" ]; then
        echo "  -     HMI startup file: stock (not made - see the start log)"
    fi

    if [ "$PLAT" != QC ]; then
        :
    elif [ -L "$DIO_JSON" ]; then
        if [ -e "$MFI_DEV" ]; then
            ok "dio_manager.json: ours (MFi auth on $MFI_DEV - local MFi)"
        else
            warn "dio_manager.json: ours (MFi auth on $MFI_DEV), but $MFI_DEV does not exist - is $MFI_SHIM running? CarPlay authentication fails without it"
        fi
    elif [ -f "$MFI_FLAG" ]; then
        if [ -f "$ROOT$DIO_JSON" ]; then
            warn "dio_manager.json: $MFI_FLAG is set, the copy is made, but not linked yet - active from the next start"
        else
            warn "dio_manager.json: $MFI_FLAG is set, but the copy is not made - see the start log"
        fi
    fi

    echo ""
    echo "--- prepared tree ---"
    if [ -f "$PACK" ]; then ok "pack $PACK"; elif [ -f "$PACK2" ]; then ok "only the wireless pack ($PACK2)"; else warn "no pack in /mnt/ota/app (the prepared tree still works)"; fi
    if [ -f "$LINKSF" ] && [ -d "$ROOT" ]; then
        ok "tree $ROOT ($(grep -c . "$LINKSF") paths in $LINKSF)"
        [ -f "$PREPF" ] && sed -n 's/^date=/        prepared: /p' "$PREPF"
        if pack_changed; then
            warn "$_PCW - the next start prepares again (or: $0 prepare)"
        fi
        [ -f "$PACK2" ] && [ -f "$PACK" ] && ok "second pack $PACK2"
        if [ -f "$PACK" ] && [ ! -f "$BASE/pack.stamp" ]; then
            echo "        no pack stamp (touch -r missing on this unit?) - a changed pack is found by its size only"
        fi
    else
        warn "not prepared - the next start prepares (or: $0 prepare / install)"
    fi
    if [ -f "$ORIGF" ]; then
        while read _S _SRC; do
            [ -n "$_S" ] || continue
            if [ ! -f "$ROOT$_S" ]; then
                fail "stock copy $ROOT$_S missing - run: $0 prepare"
            elif [ -f "$_SRC" ] && [ ! -L "$_SRC" ] && [ "$_SRC" -nt "$ROOT$_S" ]; then
                warn "stock $_SRC newer than its copy (firmware?) - the next start saves it again"
            else
                ok "stock copy ${_S##*/} (from $_SRC)"
            fi
        done < "$ORIGF"
    fi

    echo ""
    echo "--- links ---"
    [ -f "$DISABLE" ] && warn "disabled by $DISABLE"

    if [ -f "$STATE" ]; then
        ok "overlay active ($(grep -c . "$STATE") links)"
        for P in $(cat "$LINKSF" 2>/dev/null); do
            feature_of "$P"
            if [ "$_FT" = mfi ] && [ ! -f "$MFI_FLAG" ] && ! is_our_link "$P"; then
                echo "  off   $P (local MFi not installed - no $MFI_FLAG)"
            elif is_our_link "$P"; then
                ok "$P"
            elif grep -qFx "$P" "$STATE"; then
                fail "$P was linked at start but is not now"
            else
                warn "$P not linked (skipped at start - see $HOOK_LOG / $LOG)"
            fi
        done
    else
        warn "overlay not active (no state file) - run: $0 start"
        for P in $(all_links); do
            [ -L "$P" ] && fail "leftover link $P (run: $0 stop)"
        done
    fi
    for P in $LEGACY; do
        is_our_link "$P" && fail "$P is still linked (pre-preload pack) - run: $0 stop; $0 start"
    done

    echo ""
    hook_img_mode
    _HMD=""; _HMG=""; _HMR=""
    if [ -f "$IMG_MAIN" ]; then
        echo "--- merged hook images ($IMG_HOOK) ---"
        if [ "$HOOK_IMG" = 1 ]; then ok "the wrappers use the images"
        else warn "/mnt/ota/app/hook_legacy: the wrappers use the separate libraries (if the pack has them)"; fi
        for _I in $IMG_LIST; do
            _IN=${_I%%:*}; _IF=$IMG_P$_IN.so; _IB=${_IF##*/}
            [ -f "$_IF" ] || { echo "        $_IB: not in this pack"; continue; }
            _IMS=$(hook_mods "$_IF" "$(echo "${_I#*:}" | sed 's/,/ /g')")
            if [ "$_IMS" = "?" ]; then echo "        $_IB: there (no strings tool - modules not listed)"
            elif [ -n "$_IMS" ]; then ok "$_IB: modules $_IMS"
            else fail "$_IB has no build tag (not a $IMG_HOOK image?)"; fi
            [ "$_IN" = dio ] && _HMD=" $_IMS "
            [ "$_IN" = gal ] && _HMG=" $_IMS "
            [ "$_IN" = "$IMG_RGI" ] && _HMR=" $_IMS "
        done
        case "$_HMR" in *" rgi "*|" ? ") ;; *) fail "${IMG_MAIN##*/} without module rgi" ;; esac
        for _W in /mnt/app/eso/bin/apps/dio_manager:dio /mnt/app/eso/bin/apps/gal:gal \
                  /mnt/app/eso/bin/apps/smartphone_integrator:si /mnt/app/eso/bin/apps/btstack:bt \
                  $([ "$PLAT" = NV ] && echo $MMIPOD:ipod); do
            _WF=${_W%%:*}; _WI=${IMG_P##*/}${_W#*:}.so
            [ -f "/mnt/app/eso/lib/$_WI" ] || continue
            grep -E "$MOD_TAGS" "$_WF" >/dev/null 2>&1 || continue      # not linked: reported below
            grep "$_WI" "$_WF" >/dev/null 2>&1 || \
                fail "${_WF##*/} wrapper does not know $_WI (older wrapper - it preloads the separate libraries)"
        done
        echo ""
    fi
    echo "--- RGI files ---"
    L=/mnt/app/eso/hmi/lib
    J=/mnt/app/eso/hmi/lsd/jars
    if [ "$HOOK_IMG" = 1 ]; then
        echo "        RGI hook: module rgi of ${IMG_MAIN##*/}"
    else
        check_file $RGI_DIR/librgi_hook.so      "RGI hook"
    fi
    check_file $RGI_DIR/maneuver_render     "renderer"
    check_file $RGI_DIR/rgi_render_sup.sh   "renderer supervisor"
    if [ "$PLAT" = NV ]; then
        check_file $L/flag_atlas.rgba           "flag atlas"
        check_file $L/rgd_blank.png             "rgd_blank.png (creates displayable 98 at HMI start)"
        for _S in main.vert main.frag fxaa.vert fxaa.frag; do
            if [ -f "$L/shaders/$_S.bin" ]; then
                ok "shader blob $_S.bin"
            else
                warn "shader blob $_S.bin missing (needed by the H2 renderer; HL compiles its own)"
            fi
        done
    fi
    check_file $J/RGI.jar                   "RGI.jar"
    check_file $J/AltScreen.jar             "projection jar AltScreen.jar"

    echo ""
    echo "--- projection (preload) ---"
    check_file /mnt/app/eso/bin/vidcp          "vidcp"
    check_file /mnt/app/eso/bin/vidaa          "vidaa"
    if [ "$HOOK_IMG" = 1 ]; then
        case "$_HMD" in *" cpproxy "*|" ? ") ok "libcpproxy: module cpproxy of ${IMG_P##*/}dio.so" ;;
                        *) fail "no ${IMG_P##*/}dio.so with module cpproxy (hook build without alt) - no CarPlay cluster screen" ;; esac
        case "$_HMG" in *" aaproxy "*|" ? ") ok "libaaproxy: module aaproxy of ${IMG_P##*/}gal.so" ;;
                        *) fail "no ${IMG_P##*/}gal.so with module aaproxy (hook build without alt) - no Android Auto cluster screen" ;; esac
    else
    check_file /mnt/app/eso/lib/libcpproxy.so  "libcpproxy.so (CarPlay cluster, preloaded)"
    check_file /mnt/app/eso/lib/libaaproxy.so  "libaaproxy.so (Android Auto cluster, preloaded)"
    fi

    D=/mnt/app/eso/bin/apps/dio_manager
    if grep -E "$MOD_TAGS" "$D" >/dev/null 2>&1; then
        ok "dio_manager is the preload wrapper"
        grep 'libcpproxy.so' "$D" >/dev/null 2>&1 || \
            fail "dio_manager wrapper does not preload libcpproxy.so - no CarPlay cluster screen"
        grep -E 'stock/dio_manager|dio_manager\.orig' "$D" >/dev/null 2>&1 || \
            warn "dio_manager wrapper does not mention stock/dio_manager"
        if [ "$PLAT" = QC ]; then
            grep 'librgi_hook.so' "$D" >/dev/null 2>&1 || \
                warn "dio_manager wrapper does not preload librgi_hook.so - no CarPlay route guidance"
        fi
        DS="${D%/*}/stock/dio_manager"
        [ -f "$DS" ] || DS="$D.orig"
        if [ ! -f "$DS" ]; then
            fail "wrapper present but no stock/dio_manager"
        elif grep -E "$MOD_TAGS" "$DS" >/dev/null 2>&1; then
            fail "$DS is a wrapper too (would loop) - stop, reboot, start"
        elif [ "$(size_of "$DS")" -gt 65536 ]; then
            case "$(size_of "$DS")" in
                606693) ok "stock dio_manager ($DS): QC 3638 (606693 bytes)" ;;
                691203) ok "stock dio_manager ($DS): QC 5092 (691203 bytes)" ;;
                *)      ok "stock dio_manager ($DS, $(size_of "$DS") bytes)" ;;
            esac
        else
            fail "$DS is only $(size_of "$DS") bytes - not the stock binary"
        fi
    else
        fail "dio_manager is not the preload wrapper - no CarPlay cluster screen"
    fi

    G=/mnt/app/eso/bin/apps/gal
    if grep 'gal preload wrapper' "$G" >/dev/null 2>&1; then
        ok "gal is the preload wrapper"
        grep 'libaaproxy.so' "$G" >/dev/null 2>&1 || \
            fail "gal wrapper does not preload libaaproxy.so - no Android Auto cluster screen"
        GS="${G%/*}/stock/gal"
        [ -f "$GS" ] || GS="$G.orig"
        if [ ! -f "$GS" ]; then
            fail "gal wrapper present but no stock/gal"
        elif grep -E "$MOD_TAGS" "$GS" >/dev/null 2>&1; then
            fail "$GS is a wrapper too (would loop) - stop, reboot, start"
        fi
    else
        fail "gal is not the preload wrapper - no Android Auto cluster screen"
    fi

    B=/mnt/app/eso/bin/apps/btstack
    if grep 'btstack - wrapper' "$B" >/dev/null 2>&1; then
        ok "btstack is the wrapper (libbthook, wireless CarPlay)"
        if [ -f /mnt/app/eso/bin/apps/stock/btstack ] && ! grep -E "$MOD_TAGS" /mnt/app/eso/bin/apps/stock/btstack >/dev/null 2>&1; then
            ok "stock btstack available (stock/btstack)"
        else
            fail "btstack wrapper present but no stock stock/btstack - Bluetooth would not start!"
        fi
        if [ -e /eso/bin/apps/btstack ] && ! grep 'btstack - wrapper' /eso/bin/apps/btstack >/dev/null 2>&1; then
            fail "/eso/bin/apps/btstack (the launcher's path) is not the wrapper - btstack starts stock (stop + start makes the /eso alias)"
        elif is_our_link /eso/bin/apps/btstack && grep -qFx /eso/bin/apps/btstack "$STATE" 2>/dev/null; then
            ok "/eso/bin/apps/btstack linked as an alias (/eso does not follow /mnt/app/eso here)"
        fi
    else
        echo "        btstack: stock (no wrapper - wireless CarPlay needs the btstack wrapper)"
    fi

    A=/mnt/app/eso/bin/apps/smartphone_integrator
    if grep 'smartphone_integrator preload wrapper' "$A" >/dev/null 2>&1; then
        ok "smartphone_integrator is the wrapper (wireless Android Auto)"
        AS=/mnt/app/eso/bin/apps/stock/smartphone_integrator
        if [ -f "$AS" ] && ! grep -E "$MOD_TAGS" "$AS" >/dev/null 2>&1; then
            ok "stock smartphone_integrator available (stock/smartphone_integrator)"
        else
            fail "smartphone_integrator wrapper present but no stock/smartphone_integrator - no phone connections at all!"
        fi
        _SIP=$(pids_of smartphone_integrator)
        if [ -z "$_SIP" ]; then
            warn "smartphone_integrator not running"
        else
            if pids_have_lib "$_SIP" 'libaawusb\.so|libmhi2q?_si\.so'; then
                ok "smartphone_integrator uses libaawusb (virtual phone)"
                [ "$(pids_lib_count "$_SIP" 'libmhi2q?_si\.so')" -gt 1 ] && \
                    warn "${IMG_P##*/}si.so mapped twice in smartphone_integrator (USB_HOST_LIB_PATH and LD_PRELOAD loaded two copies)"
            else
                warn "smartphone_integrator without libaawusb (aaw_off / aawusb_off / start counter, see /tmp/aawusb_si.log)"
            fi
            if pids_have_lib "$_SIP" 'libaawmcc\.so|libmhi2q?_si\.so'; then
                ok "smartphone_integrator has libaawmcc (media connector test for the virtual phone)"
            else
                warn "smartphone_integrator without libaawmcc - the HMI would not offer the wireless phone"
            fi
        fi
        grep 'libaawusb.so' /mnt/app/eso/bin/apps/gal >/dev/null 2>&1 || \
            fail "gal wrapper does not preload libaawusb.so - wireless Android Auto cannot reach gal"
        if [ -n "$(pidin -p aawd -f a 2>/dev/null | sed -n '1!p')" ]; then
            ok "aawd running (wireless Android Auto)"
        else
            warn "aawd not running  ->  $AAW_BOOT start"
        fi
        [ -f /tmp/aaw_vdev ] && ok "a phone is connected: virtual phone published (/tmp/aaw_vdev)"
    else
        echo "        smartphone_integrator: stock (no wrapper - wireless Android Auto needs it)"
    fi

    # preload: the hooked library/binary must be the stock one
    check_stock /mnt/app/eso/lib/libairplay.so "libairplay.so" 'libcpproxy\.so|libirc_mmx_svc\.so'
    _GS="${G%/*}/stock/gal"; [ -f "$_GS" ] || _GS="$G.orig"
    check_stock "$_GS"                         "stock gal"     'libaaproxy\.so|libsdisproxy\.so'

    if [ "$PLAT" = NV ]; then
    echo ""
    echo "--- RGI-H shim ---"
    _SH=$MMIPOD
    if grep 'RGI-H shim' "$_SH" >/dev/null 2>&1; then
        ok "mm-ipod is the RGI-H shim"
        if grep 'RGI-H shim' "$_SH.orig" >/dev/null 2>&1; then
            fail "mm-ipod.orig is the shim too (would loop) - stop, reboot, start"
        elif [ -f /mnt/app/armle/usr/sbin/rgd_real/mm-ipod ] || [ -f "$_SH.orig" ]; then
            ok "stock mm-ipod available (rgd_real/ or mm-ipod.orig)"
        else
            fail "shim present but no stock mm-ipod (rgd_real/mm-ipod or mm-ipod.orig)"
        fi
        grep 'librgi_hook.so' "$_SH" >/dev/null 2>&1 || \
            warn "shim does not preload librgi_hook.so (older shim with librgd_hook.so?)"
    else
        fail "mm-ipod is not the RGI-H shim - no CarPlay route guidance"
    fi
    fi

    echo ""
    echo "--- boot hook ---"
    if is_hook "$SVC"; then
        ok "servicemgrmibhigh is the boot hook"
        if is_stock_bin "$SVC_ORIG"; then ok "stock $SVC_ORIG present"
        else fail "$SVC_ORIG missing - the unit will not start services!"; fi
        _HN=$(grep '^NV=' "$SVC" | head -1)
        _HN=${_HN#NV=}
        if [ -f "$_HN" ]; then ok "hook runs $_HN"; else fail "hook runs $_HN - not found"; fi
        [ "$_HN" = "$HOOK_SCRIPT" ] || warn "hook runs $_HN, not $HOOK_SCRIPT (old hook? run: $0 install)"
        grep -E -q "(Smartphone|AltScreen) boot hook" "$SVC" 2>/dev/null || warn "old runNV/runQC hook - run: $0 install"
        grep -q '/dev/ooc/startup' "$SVC" 2>/dev/null || \
            warn "hook has no swdl check (older hook) - run: $0 install"
        _HS=$(grep '^STOP=' "$SVC" | head -1)
        _HS=${_HS#STOP=}
        if [ "$_HS" = "$DISABLE" ]; then
            ok "hook off switch: $_HS"
        else
            warn "hook off switch is '${_HS:-none (old hook)}', not $DISABLE - run: $0 install"
        fi
    else
        warn "boot hook not installed ($0 install)"
    fi
    if lsd_patched; then ok "lsd.sh waits for $MARKER"
    else warn "lsd.sh does not wait for $MARKER ($0 install)"; fi
    lsd_old && warn "lsd.sh still waits for the old $OLD_MARKER - the HMI starts $LSD_WAIT s late ($0 install)"
    for _BL in $HOOK_LOG /tmp/AltScreen_boot.log /tmp/runNV_boot.log /tmp/runQC_boot.log; do
        [ -f "$_BL" ] && tail -1 "$_BL" | sed 's/^/        boot: /'
    done

    check_firewall
    check_firewall_wlan

    echo ""
    echo "--- access point (start-ap.sh) ---"
    _AP=/mnt/app/eso/telephone/start-ap.sh
    if [ -L "$_AP" ]; then ok "$_AP is our link"
    elif [ -f "$ROOT$_AP" ]; then warn "$_AP is not linked (stock script in use) - $0 prepare"
    else warn "no start-ap.sh in the pack - the stock script runs (HT40)"; fi
    if [ -f /tmp/start-ap.log ]; then
        _APL=$(grep -E "^applied|falling back" /tmp/start-ap.log | tail -1)
        case "$_APL" in
            applied*) ok "AP: $_APL" ;;
            *)        warn "AP: ${_APL:-our script ran, no config applied}" ;;
        esac
    else
        warn "AP: no /tmp/start-ap.log - our start-ap.sh has not run since boot"
    fi

    echo ""
    echo "--- USB (MTP skip for Android phones) ---"
    if usb_patched; then
        ok "$USBL skips MTP for 0x18d1 phones (fixusb)"
        if [ -f "$USB_MARK" ] || [ -f /mnt/app/mtp_skip_android ]; then
            ok "marker $USB_MARK set"
        else
            warn "marker $USB_MARK missing - the MTP skip is off (stock MTP)"
        fi
        if [ -f "$USB_ORIG" ]; then
            ok "stock copy $USB_ORIG"
        else
            warn "no stock copy $USB_ORIG (fixusb derives one; restoreusb works without it)"
        fi
        if [ -f /tmp/mtp_custom.log ]; then
            echo "        last decision: $(tail -1 /tmp/mtp_custom.log 2>/dev/null)"
        fi
    else
        echo "  NOTE  $USBL has no MTP skip (Smartphone.sh fixusb if Android Auto fails at cold boot)"
    fi

    check_wifi
    check_spa
    check_cursor

    echo ""
    echo "--- processes ---"
    for _N in $([ "$PLAT" = NV ] && echo mm-ipod) dio_manager gal vidcp vidaa maneuver_render rgi_render_sup.sh btstack wcpd wcppaird; do
        _C=$(pidin ar 2>/dev/null | grep -v grep | grep -c "$_N")
        case "$_N:$_C" in
            maneuver_render:0)      warn "maneuver_render not running (supervisor starts it $SF_RENDER_DELAY s after start)" ;;
            rgi_render_sup.sh:0)    warn "rgi_render_sup.sh not running" ;;
            maneuver_render:1|rgi_render_sup.sh:1) ok "$_N running" ;;
            maneuver_render:*|rgi_render_sup.sh:*) fail "$_N running $_C times (must be 1)" ;;
            *:0)                    echo "        $_N: not running" ;;
            *)                      echo "        $_N: running ($_C)" ;;
        esac
    done
    # By PID, not "pidin -p <name>": the shim starts the real binary as
    # mm-ipod.orig / rgd_real/mm-ipod, so a name lookup finds nothing.
    _MP=""
    [ "$PLAT" = NV ] && _MP=$(pids_of 'mm-ipod')
    if [ -n "$_MP" ]; then
        if pids_have_lib "$_MP" 'libmhi2_ipod\.so'; then
            ok "mm-ipod has libmhi2_ipod.so loaded (module rgi)"
            pids_have_lib "$_MP" 'librgi_hook\.so' && \
                fail "mm-ipod maps libmhi2_ipod.so AND librgi_hook.so - hooked twice"
        elif pids_have_lib "$_MP" 'librgi_hook.so'; then
            ok "mm-ipod has librgi_hook.so loaded"
        else
            warn "mm-ipod (pid $_MP) runs without librgi_hook.so / libmhi2_ipod.so (rgd_disable? replug after install?)"
        fi
    fi
    # By PID: the wrapper becomes the stock binary (stock/dio_manager)
    _DP=$(pids_of 'dio_manager')
    if [ -n "$_DP" ] && pids_have_lib "$_DP" 'libmhi2q?_dio\.so'; then
        [ "$(pids_lib_count "$_DP" 'libmhi2q?_dio\.so')" -gt 1 ] && \
            warn "${IMG_P##*/}dio.so mapped more than once in dio_manager"
        _HL=$(grep 'pid=' /tmp/rgi_dio.log 2>/dev/null | tail -1 | sed -n 's/.*HOOK_MODULES=\([^ ]*\).*/\1/p')
        ok "dio_manager has ${IMG_P##*/}dio.so loaded (modules of its start: ${_HL:-see /tmp/rgi_dio.log})"
        pids_have_lib "$_DP" 'libcpproxy\.so|librgi_hook\.so|libwcpstart\.so' && \
            fail "dio_manager maps ${IMG_P##*/}dio.so AND a separate hook library - hooked twice"
    elif [ -n "$_DP" ]; then
        if pids_have_lib "$_DP" 'libcpproxy.so'; then
            [ "$(pids_lib_count "$_DP" 'libcpproxy.so')" -gt 1 ] && \
                warn "libcpproxy.so mapped more than once in dio_manager (patched libairplay too?)"
            ok "dio_manager has libcpproxy.so loaded"
        else
            fail "dio_manager (pid $_DP) runs without libcpproxy.so (CarPlay cluster)"
        fi
        pids_have_lib "$_DP" 'libirc_mmx_svc.so' && \
            fail "dio_manager maps libirc_mmx_svc.so - the old patched libairplay is still in use"
        if [ "$PLAT" = QC ]; then
            if pids_have_lib "$_DP" 'librgi_hook.so'; then
                ok "dio_manager has librgi_hook.so loaded"
            else
                warn "dio_manager (pid $_DP) runs without librgi_hook.so (rgd_disable? hook missing?)"
            fi
        fi
    fi
    _GP=$(pids_of '/gal')
    if [ -n "$_GP" ] && pids_have_lib "$_GP" 'libmhi2q?_gal\.so'; then
        ok "gal has ${IMG_P##*/}gal.so loaded"
        pids_have_lib "$_GP" 'libaaproxy\.so|libaawusb\.so' && \
            fail "gal maps ${IMG_P##*/}gal.so AND a separate hook library - hooked twice"
    elif [ -n "$_GP" ]; then
        if pids_have_lib "$_GP" 'libaaproxy.so'; then
            [ "$(pids_lib_count "$_GP" 'libaaproxy.so')" -gt 1 ] && \
                warn "libaaproxy.so mapped more than once in gal (patched stock gal?)"
            ok "gal has the Android Auto proxy loaded"
        elif pids_have_lib "$_GP" 'libsdisproxy.so'; then
            fail "gal (pid $_GP) maps libsdisproxy.so - the old patched gal is still in use"
        else
            fail "gal (pid $_GP) runs without libaaproxy.so (Android Auto cluster)"
        fi
    fi

    check_controls

    echo ""
    echo "============================================================"
    echo "CHECK: $N_OK ok, $N_WARN warning(s), $N_FAIL failure(s)"
    echo "============================================================"
    [ "$N_FAIL" = 0 ]
}



# ============================================================
# ARGUMENT
# ============================================================

# Old crash cores and system logs go at every install (the request of 23.11.2026): the next run
# starts with none from before, so a core or log found afterwards is from the installed version
# (the crash watch above counts only cores newer than its stamp anyway).
clear_old_cores()
{
    rm -f /net/mmx/mnt/ota/system/core/*
    rm -f /net/mmx/mnt/ota/system/logs/*
    echo "  old crash cores and system logs removed (/mnt/ota/system/core, /mnt/ota/system/logs)"
}

case "$1" in

    start)
        start_overlay
        ;;

    prepare)
        prepare_tree
        ;;

    crashwatch)                 # started by "start" in the background
        crash_watch
        ;;

    purge)
        if [ -f "$STATE" ]; then
            echo "Overlay active - run: $0 stop   first"
            exit 1
        fi
        case "$BASE" in
            ""|/|/mnt|/mnt/ota) echo "ERROR: BASE='$BASE' - not removed"; exit 1 ;;
        esac
        rm -rf "$BASE" && echo "removed $BASE"
        ;;

    stop)
        stop_overlay
        ;;

    check)
        check_setup
        ;;

    checkfw)
        check_firewall
        check_firewall_wlan
        check_lte
        [ "$N_FAIL" = 0 ]
        ;;

    fixfw)
        fix_firewall
        fix_firewall_wlan
        check_firewall
        check_firewall_wlan
        ;;

    restorefw)
        restore_firewall
        ;;

    ltefix)
        fix_lte
        ;;

    restorelte)
        restore_lte
        ;;

    fixusb)
        fix_usb
        ;;

    restoreusb)
        restore_usb
        ;;

    flags)
        copy_flags "$2"
        ;;

    patchwifi|patch_wifi)
        patch_wifi
        ;;

    restorewifi|restore_wifi)
        restore_wifi
        ;;

    patchdeva|patch_deva)
        patch_deva
        ;;

    restoredeva|restore_deva)
        restore_deva
        ;;

    patchdm|patch_dm)
        patch_dm
        ;;

    restoredm|restore_dm)
        restore_dm
        ;;

    cursortest|cursor_test)
        shift
        [ $# -gt 0 ] || set -- demo
        cursor_test "$@"
        ;;

    spaamp|spa_amp)
        spa_amp_cmd
        ;;

    install)
        copy_flags
        install_hook
        fix_firewall
        fix_firewall_wlan
        check_firewall
        check_firewall_wlan
        fix_usb
        patch_wifi
        spa_install             # v5.7 U4: the spa part's audio driver (quiet without the part)
        cring_install           # 5.7 #114: NVIDIA - the touch cursor's switch (with the ring program in the pack)
        dm_install              # 5.7 #115: QC - patchdm, the touch cursor's blend fix (with the ring program in the pack)
        clear_old_cores
        ;;

    installmfi|install_local_mfi)
        install_local_mfi
        ;;

    removemfi|remove_local_mfi)
        remove_local_mfi
        ;;

    uninstall)
        uninstall_hook
        restore_firewall
        check_firewall
        restore_usb
        restore_wifi
        restore_deva quiet      # v5.7 U4: the stock audio driver back (if the spa part patched it)
        restore_dm quiet        # v5.7 W6b2: the stock display manager library back (if patchdm patched it)
        ;;

    *)
        echo "Usage:"
        echo "  $0 prepare     unpack $PACK to $ROOT and save the stock binaries (once)"
        echo "  $0 start       link $ROOT (+ RGI renderer supervisor, wireless CarPlay daemons)"
        echo "  $0 stop        stop renderer and wireless CarPlay daemons, remove the links"
        echo "  $0 purge       remove $BASE (overlay not active)"
        echo "  $0 check       links, files, firewall, processes (read-only)"
        echo "  $0 checkfw     firewall only (read-only)"
        echo "  $0 fixfw       allow tcp $ALT_PORT on carplay0 in the pf files (persistent, reboot)"
        echo "  $0 restorefw   put the stock pf files back"
        echo "  $0 ltefix      optional: Wi-Fi hotspot devices to the internet over LTE (pf.ecm0.conf: data anchors off, NAT to ecm0; persistent, reboot)"
        echo "  $0 restorelte  take ltefix back"
        echo "  $0 fixusb      no MTP driver for Android phones (0x18d1): Android Auto at cold boot (persistent, reboot)"
        echo "  $0 restoreusb  stock usblauncher.lua again"
        echo "  $0 patchwifi   patched Wi-Fi driver ($WIFIDRVP) over the stock one, stock copy kept (persistent, reboot)"
        echo "  $0 restorewifi stock Wi-Fi driver back (persistent, reboot)"
        echo "  $0 patchdeva   spa part (QC 5092, external amplifier): patched audio driver over the stock one, stock copy kept (persistent, reboot)"
        echo "  $0 restoredeva stock audio driver back (persistent, reboot)"
        echo "  $0 spaamp      read the amplifier coding again (RCC E2P 0xFC; install does it)"
        echo "  $0 patchdm     touch cursor (QC): the display manager's blend fix (libdm_modMain.so by sfpatch, stock copy kept; persistent, reboot)"
        echo "  $0 restoredm   stock display manager library back (persistent, reboot)"
        echo "  $0 cursortest  touch cursor: the ring daemon's window 97 - demo | at X Y | ink | write TEXT [seconds]"
        echo "                 (QC: the ring program, with the cursor part; NVIDIA: needs /mnt/ota/app/cursor_ring - install sets it - + reboot)"
        echo "  $0 flags [dir] control files from a flags folder (next to this script, /fs/sda0/flags, ...) into /mnt/ota/app"
        echo "  $0 install     flags + boot hook in servicemgrmibhigh (runs start at every boot); old cores and system logs removed;"
        echo "                 the touch cursor (with the ring program in the pack): NVIDIA the switch /mnt/ota/app/cursor_ring,"
        echo "                 QC patchdm (the display manager's blend fix)"
        echo "  $0 installmfi  local MFi: create $MFI_FLAG (QC: dio_manager.json with the auth on $MFI_DEV, linked"
        echo "                 from the next start; NVIDIA: i2cmfi_shim on $MFI_DEV for mm-ipod, from the next boot)"
        echo "  $0 removemfi   local MFi off: remove $MFI_FLAG (QC: and its links now; back on the chip)"
        echo "  $0 uninstall   put the stock servicemgrmibhigh back"
        exit 1
        ;;

esac
