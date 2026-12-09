properties() { '
kernel.string=CALY-Opera 7.3.0 Stable by NerokiStyle
do.devicecheck=1
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=1
device.name1=Spacewar
device.name2=spacewar
device.name3=NP1
device.name4=A063
device.name5=lahaina
supported.versions=
supported.patchlevels=
'; }

BLOCK=boot;
IS_SLOT_DEVICE=auto;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

. tools/ak3-core.sh;
ui_print " - Official source: https://github.com/BruxinCore/CalamityKernel-spacewar";

dump_boot;
write_boot;
if [ -f "$AKHOME/caly_payload/susfs/susfs_guard_lkm.ko" ] && [ -d /data/adb ]; then
  ui_print " - Installing CALY SuSFS v2.3.0 Guard LKM (auto-load at post-fs-data)...";
  mkdir -p /data/adb/caly_susfs /data/adb/post-fs-data.d;
  cp -f "$AKHOME/caly_payload/susfs/susfs_guard_lkm.ko" /data/adb/caly_susfs/susfs_guard_lkm.ko;
  chmod 0644 /data/adb/caly_susfs/susfs_guard_lkm.ko;
  cat <<'CALYSUSFS' > /data/adb/post-fs-data.d/00-caly-susfs.sh
#!/system/bin/sh
OSREL="$(cat /proc/sys/kernel/osrelease 2>/dev/null)"
case "$OSREL" in 7.3.*-CALY-Opera*) ;; *) exit 0 ;; esac
[ -x /data/adb/ksud ] || exit 0
[ -f /data/adb/caly_susfs/susfs_guard_lkm.ko ] || exit 0
[ -d /sys/module/susfs_guard_lkm ] && exit 0
/data/adb/ksud insmod /data/adb/caly_susfs/susfs_guard_lkm.ko >/dev/null 2>&1
[ -x /data/adb/caly_susfs/apply_rules.sh ] && /data/adb/caly_susfs/apply_rules.sh >/dev/null 2>&1
CALYSUSFS
  chmod 0755 /data/adb/post-fs-data.d/00-caly-susfs.sh;
fi;

if [ -d /data/adb ]; then
  ui_print " - Installing CALY-Opera Flagship Runtime Tuning (MGLRU + BBR/fq + UFS + uclamp + ZRAM 6GB lz4)...";
  mkdir -p /data/adb/service.d;
  cat <<'CALYTUNE' > /data/adb/service.d/99-caly-tune.sh
#!/system/bin/sh
OSREL="$(cat /proc/sys/kernel/osrelease 2>/dev/null)"
case "$OSREL" in 7.3.*-CALY-Opera*) ;; *) exit 0 ;; esac
(
  i=0
  while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$i" -lt 60 ]; do
    sleep 1
    i=$((i + 1))
  done
  sleep 12

  echo 7 > /sys/kernel/mm/lru_gen/enabled 2>/dev/null || echo y > /sys/kernel/mm/lru_gen/enabled 2>/dev/null
  echo 1000 > /sys/kernel/mm/lru_gen/min_ttl_ms 2>/dev/null

  echo madvise > /sys/kernel/mm/transparent_hugepage/enabled 2>/dev/null

  /system/bin/sysctl -w net.core.default_qdisc=fq >/dev/null 2>&1
  /system/bin/sysctl -w net.ipv4.tcp_congestion_control=bbr >/dev/null 2>&1
  for dev in wlan0 rmnet_data0 rmnet_data1; do
    [ -d "/sys/class/net/$dev" ] && /system/bin/tc qdisc replace dev "$dev" root fq >/dev/null 2>&1
  done

  for b in /sys/block/sda /sys/block/sde /sys/block/dm-*; do
    if [ -d "$b/queue" ]; then
      echo 128 > "$b/queue/read_ahead_kb" 2>/dev/null
      echo 0 > "$b/queue/iostats" 2>/dev/null
    fi
  done

  echo 20 > /dev/cpuctl/top-app/cpu.uclamp.min 2>/dev/null
  echo 1 > /dev/cpuctl/top-app/cpu.uclamp.latency_sensitive 2>/dev/null
  echo 60 > /dev/cpuctl/background/cpu.uclamp.max 2>/dev/null
  echo 60 > /dev/cpuctl/system-background/cpu.uclamp.max 2>/dev/null

  echo 80 > /sys/class/kgsl/kgsl-3d0/idle_timer 2>/dev/null

  if [ -e /dev/block/zram0 ]; then
    CUR_ALG="$(cat /sys/block/zram0/comp_algorithm 2>/dev/null)"
    CUR_SZ="$(cat /sys/block/zram0/disksize 2>/dev/null)"
    if [ "$CUR_SZ" != "6442450944" ] || ! echo "$CUR_ALG" | grep -q '\[lz4\]' || ! grep -q zram0 /proc/swaps; then
      if grep -q zram0 /proc/swaps; then
        /system/bin/swapoff /dev/block/zram0 >/dev/null 2>&1 || exit 0
      fi
      echo 1 > /sys/block/zram0/reset 2>/dev/null
      echo lz4 > /sys/block/zram0/comp_algorithm 2>/dev/null
      echo 6442450944 > /sys/block/zram0/disksize 2>/dev/null
      /system/bin/mkswap /dev/block/zram0 >/dev/null 2>&1
      /system/bin/swapon -p 32758 /dev/block/zram0 >/dev/null 2>&1 || /system/bin/swapon /dev/block/zram0 >/dev/null 2>&1
    fi
  fi
) >/dev/null 2>&1 &
CALYTUNE
  chmod 0755 /data/adb/service.d/99-caly-tune.sh;
fi;

rm -f "$AKHOME/Image";

if [ -f "$AKHOME/caly_payload/dtbo.img" ]; then
  DTBO_BLK="";
  for p in "/dev/block/by-name/dtbo$SLOT" "/dev/block/bootdevice/by-name/dtbo$SLOT" "/dev/block/by-name/dtbo" "/dev/block/bootdevice/by-name/dtbo"; do
    if [ -e "$p" ]; then
      DTBO_BLK="$p";
      break;
    fi;
  done;
  if [ -n "$DTBO_BLK" ]; then
    ui_print " - Flashing CALY 7.3 DTBO to $DTBO_BLK...";
    dd if="$AKHOME/caly_payload/dtbo.img" of="$DTBO_BLK" bs=4096 || abort "Failed to flash dtbo";
  else
    abort "DTBO partition not found";
  fi;
fi;

BLOCK=vendor_boot;
IS_SLOT_DEVICE=auto;
RAMDISK_COMPRESSION=auto;
NO_MAGISK_CHECK=1;
PATCH_VBMETA_FLAG=auto;
reset_ak;

dump_boot;

update_vrd() {
  local base="$1";
  rm -rf "$base/lib/modules";
  mkdir -p "$base/lib/modules";
  cp -af "$AKHOME/caly_payload/modules/"* "$base/lib/modules/";
  ln -sf . "$base/lib/modules/5.4-gki";
  ln -sf . "$base/lib/modules/7.3.8-CALY-Opera-Stable";
  if [ -f "$AKHOME/caly_payload/firmware/tfa98xx.cnt" ]; then
    mkdir -p "$base/lib/firmware";
    cp -af "$AKHOME/caly_payload/firmware/tfa98xx.cnt" "$base/lib/firmware/tfa98xx.cnt";
  fi;
}

if [ -f "$SPLITIMG/ramdisk.cpio" ] && [ -d "$RAMDISK" ]; then
  ui_print " - Updating vendor_boot ramdisk modules (preserving ROM fstab)...";
  update_vrd "$RAMDISK";
elif [ -d "$VENDORRD" ]; then
  for d in "$VENDORRD"/*; do
    if [ -d "$d/lib/modules" ]; then
      ui_print " - Updating vendor_ramdisk modules in $(basename "$d")...";
      update_vrd "$d";
    fi;
  done;
fi;

if [ -f "$AKHOME/caly_payload/dtb" ]; then
  cp -f "$AKHOME/caly_payload/dtb" "$SPLITIMG/dtb";
fi;

if [ -f "$SPLITIMG/header" ]; then
  for tok in clk_ignore_unused pd_ignore_unused fw_devlink=permissive; do
    grep -q "$tok" "$SPLITIMG/header" || sed -i "s|^cmdline=.*|& $tok|" "$SPLITIMG/header";
  done;
fi;

if [ -f "$BOOTIMG" ]; then
  printf '\000\000\200\003\000\000\000\000' | dd of="$BOOTIMG" bs=1 seek=2104 conv=notrunc 2>/dev/null;
fi;

write_boot;
