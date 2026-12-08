#ifndef CALY_DISPLAY_73_COMPAT_H
#define CALY_DISPLAY_73_COMPAT_H
#define drm_atomic_state drm_atomic_commit
#define drm_atomic_state_alloc drm_atomic_commit_alloc
#define drm_atomic_state_clear drm_atomic_commit_clear
#define drm_atomic_state_get drm_atomic_commit_get
#define drm_atomic_state_put drm_atomic_commit_put
#define drm_atomic_state_init drm_atomic_commit_init
#define drm_atomic_state_default_clear drm_atomic_commit_default_clear
#define drm_atomic_state_default_release drm_atomic_commit_default_release
#define __drm_atomic_state_free __drm_atomic_commit_free
#ifndef DRM_ERROR
#define DRM_ERROR(fmt, ...) pr_err("[drm] " fmt, ##__VA_ARGS__)
#endif
#ifndef DRM_WARN
#define DRM_WARN(fmt, ...) pr_warn("[drm] " fmt, ##__VA_ARGS__)
#endif
#ifndef DRM_INFO
#define DRM_INFO(fmt, ...) pr_info("[drm] " fmt, ##__VA_ARGS__)
#endif
#ifndef DRM_DEBUG
#define DRM_DEBUG(fmt, ...) pr_debug("[drm] " fmt, ##__VA_ARGS__)
#endif
#ifndef DRM_DEBUG_DRIVER
#define DRM_DEBUG_DRIVER(fmt, ...) pr_debug("[drm] " fmt, ##__VA_ARGS__)
#endif
#ifndef DRM_DEBUG_KMS
#define DRM_DEBUG_KMS(fmt, ...) pr_debug("[drm] " fmt, ##__VA_ARGS__)
#endif
#ifndef DRM_DEBUG_ATOMIC
#define DRM_DEBUG_ATOMIC(fmt, ...) pr_debug("[drm] " fmt, ##__VA_ARGS__)
#endif
#ifndef DRM_DEV_ERROR
#define DRM_DEV_ERROR(dev, fmt, ...) dev_err(dev, "[drm] " fmt, ##__VA_ARGS__)
#endif
#ifndef DRM_DEV_INFO
#define DRM_DEV_INFO(dev, fmt, ...) dev_info(dev, "[drm] " fmt, ##__VA_ARGS__)
#endif
#ifndef DRM_DEV_DEBUG
#define DRM_DEV_DEBUG(dev, fmt, ...) dev_dbg(dev, "[drm] " fmt, ##__VA_ARGS__)
#endif
#ifndef drm_atomic_get_existing_crtc_state
#define drm_atomic_get_existing_crtc_state(state, crtc) drm_atomic_get_new_crtc_state(state, crtc)
#endif
#ifndef drm_atomic_get_existing_plane_state
#define drm_atomic_get_existing_plane_state(state, plane) drm_atomic_get_new_plane_state(state, plane)
#endif
#ifndef drm_wait_one_vblank
#define drm_wait_one_vblank(dev, pipe) drm_crtc_wait_one_vblank(drm_crtc_from_index(dev, pipe))
#endif
#endif
