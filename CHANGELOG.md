# Changelog

## v1

- First release: slows Android's auto-brightness fades (up 0.06/s, down
  0.05/s; AOSP's default is about 0.23/s) so brightness changes blend into
  one smooth rise or fall instead of visible steps.
- Patches the ROM's own `/vendor/etc/displayconfig/display_*.xml` at install
  time, so nothing device-specific ships in the zip. Fast fades (slider,
  screen on) keep the ROM's values.
- Labels the patched files `vendor_configs_file`, so system_server can read
  them. With the wrong label, boot stalls at the ROM logo.
