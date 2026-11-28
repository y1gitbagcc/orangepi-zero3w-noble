// SPDX-License-Identifier: MIT
/*
 * LD_PRELOAD shim for Xwayland on Allwinner A733.
 *
 * The display controller (sunxi-drm) and the GPU (PowerVR) are separate DRM
 * devices. A Wayland compositor may advertise the display controller, which
 * has no render node, as the linux-dmabuf main device. Xwayland then disables
 * glamor ("Main linux-dmabuf device has no render node") and X11 programs are
 * rendered by the CPU. In that case return the first device that does have a
 * render node.
 *
 * Load it into Xwayland only (see Xwayland.wrapper), not system wide.
 */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <stddef.h>
#include <sys/types.h>
#include <xf86drm.h>

#define MAX_DEVICES 8

int drmGetDeviceFromDevId(dev_t dev_id, uint32_t flags, drmDevicePtr *device)
{
	static int (*real)(dev_t, uint32_t, drmDevicePtr *);
	drmDevicePtr devices[MAX_DEVICES];
	int ret, count, i;

	if (!real)
		real = (int (*)(dev_t, uint32_t, drmDevicePtr *))
			dlsym(RTLD_NEXT, "drmGetDeviceFromDevId");
	if (!real)
		return -ENOSYS;

	ret = real(dev_id, flags, device);
	if (ret != 0 || ((*device)->available_nodes & (1 << DRM_NODE_RENDER)))
		return ret;

	count = drmGetDevices2(flags, devices, MAX_DEVICES);
	for (i = 0; i < count; i++) {
		if (devices[i]->available_nodes & (1 << DRM_NODE_RENDER)) {
			drmFreeDevice(device);
			*device = devices[i];
			devices[i] = NULL;
			break;
		}
	}
	/* drmFreeDevices() skips the entry we handed to the caller (NULL). */
	if (count > 0)
		drmFreeDevices(devices, count);

	return ret;
}
