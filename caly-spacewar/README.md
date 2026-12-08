# CALY-Opera 7.3.0 Stable for Nothing Phone (1) (Spacewar / SM7325-AE)

100% authorial bring-up of **Linux 7.3.0** (`android18-7.3` GKI base) for Nothing Phone (1) (`Spacewar`, Snapdragon 778G+ `SM7325-AE` / `Yupik`) running Android 16 / Nothing OS 4.1 (`SELinux Enforcing`).

## Highlights
- Clean kernel release: `7.3.0-CALY-Opera-7.3-Stable` built with Clang 19.0.1 + LLD 19.0.1 (`UBSAN_SANITIZE=n`, `0/207` `brk #0x55` traps)
- **BORE 7.0.0 CPU Scheduler** (`Masahito Suzuki`, native Linux 7.3 flattened-EEVDF port, `min_base_slice_ns = 2ms` for 120Hz)
- **Google BBRv3** TCP congestion control (`net/ipv4/tcp_bbr.c`, native Linux 7.3 port with `fq` qdisc default)
- **Samsung SSG** I/O scheduler, ZRAM 4 GB (`max_comp_streams` restored for Android 16 `swapon_all`), and `mmc1` (`sdhci@8804000`) disabled in DTB
- **Full Hardware Bring-Up (192 modules live, 0 Oops / 0 UBSAN / 0 SMMU faults / 0 CRC mismatches):**
  - 120Hz Visionox RM692E5 AMOLED (`msm_drm`) + Adreno 642L GPU (`msm_kgsl` with `kgsl_iommu`)
  - Wi-Fi 6E WCN6750 (`cfg80211` + `wlan` with `CONFIG_CFG80211_WEXT=y` alignment) + 4G/5G (`ipam` / `rmnet_data`) + Bluetooth
  - Hardware Video Encode/Decode (`msm_video` with Linux 7.3 `vb2` `q->lock` and `v4l2_fh_add/del` fixes)
  - 4/4 Cameras (`camera`), 36/36 Hardware Sensors (`FastRPC`), 4/4 Remoteprocs (`wpss`, `mss`, `adsp`, `cdsp`), WCD938x + TFA98xx Audio (`/dev/snd = 71`), FocalTech touch, Goodix UDFPS, Glyph LEDs, Haptics
- **Root & Stealth:** `KernelSU-Next v3.4.2` (`33355`, `uapi: 5`) with Linux 7.3 ARM64 `orig_x0` syscall-parm1 fix + `susfs_guard_lkm.ko`
- Universal multi-partition `AnyKernel3` installer (`boot`, `dtbo`, `vendor_boot`, preserving ROM `fstab.*` and `dtb_addr = 0x03800000`)

## Repository Layout
- `CALY-Base-7.3`: Full non-shallow Linux + Google Android Common Kernel `android18-7.3` history up to `39f0ee27b51c0` (`1,494,167` commits)
- `CALY-Opera`: 22 atomic core kernel commits (SSG, 120Hz tuning, VINTF/BPF/ZRAM Android 16 compatibility, Google BBRv3, BORE 7.0.0, `spacewar_caly_73_defconfig`) + `caly-spacewar/`
- `caly-spacewar/include/`: Linux 7.3 OOT compatibility headers (`caly_73_compat.h`, `caly_soc_defines.h`, `display_73_compat.h`, `caly_cam_gpio_compat.h`)
- `caly-spacewar/patches/`: Linux 7.3 OOT fixes (`bitmap_find_next_zero_area_off`, `msm_video` `vb2`/`v4l2_fh`, `KernelSU-Next v3.4.2` ARM64 `orig_x0`)
- `caly-spacewar/dts/`: Spacewar 7.3 device tree (`yupik-spacewar-7.3.dts` with `sdhci@8804000` disabled)
- `caly-spacewar/packaging/anykernel3/`: Universal `AnyKernel3` installer script and `modules.load`

## Credits & Upstream Authorship
- **Linux Kernel & Android18-7.3 GKI:** Linux kernel contributors and Google Android Common Kernel (`android.googlesource.com/kernel/common`, base `39f0ee27b51c0`)
- **BORE 7.0.0 CPU Scheduler:** Masahito Suzuki (`firelzrd/bore-scheduler`) and CachyOS
- **Google BBRv3:** Neal Cardwell, Yuchung Cheng, Soheil Hassas Yeganeh, Van Jacobson (`google/bbr`)
- **Qualcomm SoC & Techpack Drivers:** Qualcomm Technologies, Inc. / CodeLinaro (`msm_drm`, `msm_kgsl`, `qcacld-3.0`, `icnss2`, `camera`, `video`, `audio`, `dataipa`, `qcom_lpm`)
- **Samsung Generic I/O Scheduler (SSG):** Jisoo Oh, Manjong Lee, Changheun Lee (Samsung Electronics)
- **Nothing Phone (1) Hardware Drivers:** NothingOSS, FocalTech, Goodix, NXP (TFA98xx), Awinic, AAC RichTap
- **KernelSU-Next:** `KernelSU-Next/KernelSU-Next` and `tiann/KernelSU`
- **AnyKernel3:** `osm0sis/AnyKernel3`
- **Spacewar 7.3 Bring-Up, Forensics, Patches & Tuning:** NerokiStyle (`BruxinCore`)

## License & Official Releases
- Licensed under GNU GPLv2. Any fork, port, or derivative must preserve original authorship and commit history (`NerokiStyle / BruxinCore` and all upstream contributors).
- Official verified releases and SHA-256 checksums: `https://github.com/BruxinCore/CalamityKernel-spacewar/releases`
