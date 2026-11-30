# Screen flicker on the legacy radeon GPU

Status: **open**. No confirmed root cause. A workaround is being tested (see below).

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

## Workaround being tested

On 2026-11-29, `--disable-gpu-compositing` was added as a new line to `~/.config/chromium-flags.conf`. It is still active. Whether it helps on this machine is **pending confirmation**.

What it does: Chromium stops compositing page layers on the GPU and composites them in software on the CPU. WebGL and other GPU features can still work. On pre-GCN GPUs on `radeon`, this avoids the GPU compositing path that #13760 reports as producing artifacts. The cost is more CPU use, which can show up as choppier scrolling or video on the i3-550.

To revert it, delete the `--disable-gpu-compositing` line from `~/.config/chromium-flags.conf` and restart Chromium. Leave the other lines as they are.

## Upstream

- [omacom/omarchy#13760](https://github.com/omacom/omarchy/issues/13760): iMac12,2 (Mid 2011, Radeon HD 6770M on `radeon`). Chromium renders with artifacts, and `--disable-gpu-compositing` fixes it. Open.
- [omacom/omarchy#13762](https://github.com/omacom/omarchy/pull/13762): PR that detects GPUs bound to `radeon` and adds `--disable-gpu-compositing` to the Chromium flags only on that hardware. Open.

If the flag is confirmed to help, this `iMac11,2` would be a second data point for #13762.
