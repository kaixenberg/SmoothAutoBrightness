# Smooth Auto Brightness

A KernelSU / Magisk module that makes Android's auto-brightness fade
smoothly instead of rising and falling in visible steps.

## Why brightness moves in steps

When the room gets brighter, Android doesn't follow the light sensor
continuously. It waits about a second to confirm the change, picks a new
target from the recent average light level, and fades to it. With the stock
fade speed (about 0.23 brightness units per second) that fade takes about half
a second. Moving into bright light then looks like a staircase: fade, pause,
fade, pause.

The display driver isn't the cause. It follows Android's value frame by frame.

## What the module changes

At install time it copies each of the ROM's
`/vendor/etc/displayconfig/display_*.xml` files and adds six fade-rate
settings:

| Setting | Stock (AOSP) | Module |
| --- | --- | --- |
| Slow increase (auto-brightness going up) | ~0.23 | 0.06 |
| Slow decrease (auto-brightness going down) | ~0.23 | 0.05 |
| Fast increase / decrease (slider, screen on) | ROM value | kept |

With slower fades, each adjustment is still running when the next one starts,
so they merge into one continuous change. Everything else in the file stays
the ROM's own. If your ROM has no `display_*.xml`, the install stops with an
error. On those ROMs the fade speeds live in the framework overlay, which this
module doesn't patch.

Changes take effect after a reboot, because Android reads these files only at
boot.

## Tuning

Edit `ramp.conf` in the zip before installing, or in
`/data/adb/modules/smoothbright/` and then reinstall the zip:

```sh
SLOW_INCREASE=0.06   # lower = slower, smoother brightening
SLOW_DECREASE=0.05   # lower = slower, smoother dimming
FAST_INCREASE=       # empty = keep the ROM's value
FAST_DECREASE=
```

The full brightness range is 1.0. Android applies these rates in a
perceptual (gamma) space, so 0.06 sweeps the whole range in about 17 seconds,
and a typical indoor-to-window change in 2 to 3 seconds.

Check what's in effect:

```sh
su -c 'dumpsys display | grep -oE "mBrightnessRamp[A-Za-z]+=[0-9.]+" | sort -u'
```

## Notes

- The patched files are labelled `u:object_r:vendor_configs_file:s0`, the same
  as the originals. system_server isn't allowed to read the default
  `vendor_file` label a module installer gives, and the phone then stalls at
  the boot logo. If you edit the files by hand, run `chcon` afterwards.
- Overriding a file under `/vendor` needs a mount-capable setup: Magisk, or
  KernelSU with a metamodule such as NoMount or meta-overlayfs.
- If it ever stalls at boot, delete `/data/adb/modules/smoothbright` from
  recovery.

Tested on the Xiaomi Mi 11X / POCO F3 (alioth) running an Android 16 AOSP ROM.

## License

GPL-3.0. See [LICENSE](LICENSE).
