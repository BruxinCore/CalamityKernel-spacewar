# Spacewar Linux 7.3 Out-of-Tree Driver Fixes

1. **`bitmap_find_next_zero_area_off()` return-value change (`lib/bitmap.c`):**
   - Linux 7.3 returns `size` (`== limit`) instead of `end` (`> limit`) on failure.
   - Changed `>` to `>=` in all 4 Qualcomm callers to eliminate the unlock Data Abort (`av8l_fast_map_sg_public+0x13c`):
     - `soc-repo/drivers/iommu/dma-mapping-fast.c` (lines 150, 155, 182)
     - `oot/camera/drivers/cam_smmu/cam_smmu_api.c` (line 1097)
     - `soc-repo/drivers/pci/controller/pcie-qcom-ecam.c` (line 288)
     - `soc-repo/drivers/soc/qcom/mpam/cpu_mpam.c` (line 541)

2. **`msm_video.ko` (`videobuf2` mandatory `q->lock` + `v4l2_fh_add`/`v4l2_fh_del` `filp->private_data`):**
   - Set `q->lock = &inst->bufq[OUTPUT_PORT/INPUT_PORT].lock;` in `oot/video54/msm/vidc/msm_vidc.c` (`vb2_bufq_init()`).
   - Replaced all 3 `NULL` `filp` arguments in `v4l2_fh_add()` / `v4l2_fh_del()` (`msm_vidc.c:1318, 1635, 1773`) with a local `struct file dummy_filp = {};` (`&dummy_filp`), preventing the Linux 7.3 NULL pointer dereference in `drivers/media/v4l2-core/v4l2-fh.c:48,79` while `msm_v4l2_vidc.c:48,62` manages the real `filp->private_data`.

3. **Wi-Fi 6E (`cfg80211.ko` + `wlan.ko`):**
   - Enabled `CONFIG_CFG80211_WEXT=y` in `spacewar_caly_73_defconfig` to align `struct wiphy` (`nan_supported_bands` offset) between in-tree `cfg80211.ko` and `qcacld-3.0` `wlan.ko`.

4. **OOT Build Parity & `.BTF` Stripping:**
   - Included `caly_soc_defines.h` in `NOSTDINC_FLAGS` for all OOT builds (restoring `rpmhpd.ko` -> `cmd-db,qcom_rpmh`, `ufs-qcom.ko` -> `ufshcd-crypto-qti.ko`, `slim-qcom-ngd-ctrl.ko` -> `pdr_interface,qcom_ipc_logging`), `CONFIG_ARM_SMMU=y` for `graphics` (`kgsl_iommu.o`), `-DCONFIG_RMNET_LA_PLATFORM=1` for `datarmnet/core`, and `-DCONFIG_USB_DWC3_MSM_MODULE=1` for `usb_f_gsi.ko`.
   - Stripped `.BTF` and `.BTF.base` from all `.ko` modules via `llvm-objcopy` to keep compressed `vendor_ramdisk` at `13.42 MB` (below the 15 MB ABL threshold).
