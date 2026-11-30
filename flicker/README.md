# Screen flicker on the legacy radeon GPU

Status: **open**. No root cause yet and no fix applied.

## Setup

- iMac 21.5" Mid 2010 (`iMac11,2`), single AMD Evergreen / TeraScale 2 GPU (PCI `1002:68c0`).
- `radeon` kernel driver + Mesa `r600` (`amdgpu` does not support this GPU). No Vulkan.
- Internal panel `eDP-1`, 1920x1080@60, no VRR.
- Kernel `7.3.6-1-omarchy`, Mesa 26.3.1, Hyprland 0.57.2 (Wayland).

## Symptoms

- Short full-screen flashes and glitches during active use: switching apps, moving windows and playing video.
- Black frames or a briefly black window in Chromium-based browsers running on native Wayland.
- No `radeon` or DRM errors in the journal while it happens. DPM is on its defaults.

## Candidate causes (not confirmed)

1. **Chromium GPU compositing on legacy radeon.** It matches the class reported upstream for another pre-GCN iMac (see below).
2. **Video path.** The GPU's UVD block can't decode VP9/HEVC, so most web video falls back to software decode on the i3.
3. **Hardware cursor plane.** That kind of flicker usually does not show up in screen recordings.
4. **DPM reclocking** on Evergreen when the power state changes (for example when a video starts or stops).

## Upstream

- [omacom/omarchy#13760](https://github.com/omacom/omarchy/issues/13760): iMac12,2 (Mid 2011, Radeon HD 6770M on `radeon`). Chromium renders with artifacts, and `--disable-gpu-compositing` fixes it. Open.
- [omacom/omarchy#13762](https://github.com/omacom/omarchy/pull/13762): PR that detects GPUs bound to `radeon` and adds `--disable-gpu-compositing` to the Chromium flags only on that hardware. Open.

The next step is an A/B test of `--disable-gpu-compositing` on this machine. If it helps, this `iMac11,2` would be a second data point for #13762.
