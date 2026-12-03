#!/bin/sh
# Builds SmoothAutoBrightness-<version>.zip from module/. Usage: ./build.sh
set -e
cd "$(dirname "$0")"
v=$(sed -n 's/^version=//p' module/module.prop)
out="$PWD/SmoothAutoBrightness-$v.zip"
rm -f "$out"
(cd module && zip -r9 -q "$out" .)
echo "$out"
