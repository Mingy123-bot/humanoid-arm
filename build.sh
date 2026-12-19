#!/bin/sh
# Usage: ./build.sh   -> humanoid.glb, preview.png, blueprint.svg, parts/*.stl
set -e
cd "$(dirname "$0")"
S="npx -y sculta-3d"
SRC=humanoid.sculta
mkdir -p parts

# full assembly: GLB + 4-view PNG + dimensioned SVG blueprint
$S eval --scene --strict --out humanoid.glb --render preview.png --view quad --draw blueprint.svg $SRC

# one STL per printed part, already turned to its best print orientation
emit() {  # $1 = output file, $2 = trailing sculta lines
  grep -v '^clearance' "$SRC" > /tmp/humanoid_part.sculta
  printf '%s\n' "$2" >> /tmp/humanoid_part.sculta
  $S eval --scene --strict --out "$1" /tmp/humanoid_part.sculta | tail -3
}

KEEP_TORSO='del("arm"); del("arm_left"); del("arm_geared"); del("drive_pinion"); del("nema17"); del("panel")'
KEEP_PANEL='del("arm"); del("arm_left"); del("arm_geared"); del("drive_pinion"); del("nema17"); del("torso")'
KEEP_PINION='del("arm"); del("arm_left"); del("arm_geared"); del("torso"); del("nema17"); del("panel")'
KEEP_GEAR='del("arm"); del("arm_left"); del("drive_pinion"); del("torso"); del("nema17"); del("panel")'
KEEP_ARM='del("arm_left"); del("arm_geared"); del("drive_pinion"); del("torso"); del("nema17"); del("panel")'

emit parts/torso.stl        "$KEEP_TORSO; torso = torso | align_z0(0)"
emit parts/back_panel.stl   "$KEEP_PANEL; panel = panel | rot(-90, 0, 0) | align_z0(0)"
emit parts/drive_pinion.stl "$KEEP_PINION; drive_pinion = drive_pinion | align_z0(0)"
emit parts/arm_geared.stl   "$KEEP_GEAR; arm_geared = arm_geared | rot(0, 90, 0) | align_z0(0)"
emit parts/arm.stl          "$KEEP_ARM; arm = arm | rot(90, 0, 0) | align_z0(0)"
