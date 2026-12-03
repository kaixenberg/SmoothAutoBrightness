# Builds patched copies of the ROM's display configs with slower auto-brightness
# fades. Each copy is the ROM's own file plus six ramp-rate elements.

SRC=/vendor/etc/displayconfig
DST=$MODPATH/system/vendor/etc/displayconfig

. "$MODPATH/ramp.conf"

ls "$SRC"/display_*.xml >/dev/null 2>&1 ||
  abort "! $SRC has no display_*.xml; this ROM keeps brightness settings elsewhere"

# Keep the ROM's fast rates (slider, screen on) unless ramp.conf sets them.
rom_rate() {
  dumpsys display 2>/dev/null | grep -o "mBrightnessRamp$1=[0-9.]*" | head -n1 | cut -d= -f2
}
[ -n "$FAST_INCREASE" ] || FAST_INCREASE=$(rom_rate FastIncrease)
[ -n "$FAST_DECREASE" ] || FAST_DECREASE=$(rom_rate FastDecrease)
[ -n "$FAST_INCREASE" ] || FAST_INCREASE=0.7047244
[ -n "$FAST_DECREASE" ] || FAST_DECREASE=0.7047244

ui_print "- Slow fades: up $SLOW_INCREASE, down $SLOW_DECREASE (per second)"
ui_print "- Fast fades: up $FAST_INCREASE, down $FAST_DECREASE"

mkdir -p "$DST"
for f in "$SRC"/display_*.xml; do
  out=$DST/${f##*/}
  # Drop ramp rates already there (the ROM's, or ours when updating), then add ours before
  # <ambientLightHorizonLong> (or before the closing tag if it's missing).
  grep -vE '<screenBrightnessRamp(Fast|Slow)(In|De)crease(Idle)?>|<!-- Smooth Auto Brightness -->' "$f" |
  awk -v fi="$FAST_INCREASE" -v fd="$FAST_DECREASE" \
      -v si="$SLOW_INCREASE" -v sd="$SLOW_DECREASE" '
    function ramps() {
      print "    <!-- Smooth Auto Brightness -->"
      print "    <screenBrightnessRampFastDecrease>" fd "</screenBrightnessRampFastDecrease>"
      print "    <screenBrightnessRampFastIncrease>" fi "</screenBrightnessRampFastIncrease>"
      print "    <screenBrightnessRampSlowDecrease>" sd "</screenBrightnessRampSlowDecrease>"
      print "    <screenBrightnessRampSlowIncrease>" si "</screenBrightnessRampSlowIncrease>"
      print "    <screenBrightnessRampSlowDecreaseIdle>" sd "</screenBrightnessRampSlowDecreaseIdle>"
      print "    <screenBrightnessRampSlowIncreaseIdle>" si "</screenBrightnessRampSlowIncreaseIdle>"
      done = 1
    }
    !done && (/<ambientLightHorizonLong>/ || /<\/displayConfiguration>/) { ramps() }
    { print }' > "$out"
  grep -q '<screenBrightnessRampSlowIncrease>' "$out" || abort "! failed to patch ${f##*/}"
  ui_print "- Patched ${f##*/}"
done

# system_server may only read vendor_configs_file. ksud would label these
# vendor_file, which makes the configs unreadable and stalls boot at the logo.
set_perm_recursive "$MODPATH/system/vendor/etc" 0 0 0755 0644 u:object_r:vendor_configs_file:s0
for f in "$DST"/*.xml; do
  ls -Z "$f" | grep -q vendor_configs_file || abort "! could not label $f"
done
