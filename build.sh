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

emit parts/torso.stl       'del("arm"); del("arm_left"); del("arm_geared"); del("drive_pinion"); del("nema17"); torso = torso | align_z0(0)'
emit parts/drive_pinion.stl 'del("arm"); del("arm_left"); del("arm_geared"); del("torso"); del("nema17"); drive_pinion = drive_pinion | align_z0(0)'
emit parts/arm_geared.stl  'del("arm"); del("arm_left"); del("drive_pinion"); del("torso"); del("nema17"); arm_geared = arm_geared | rot(0, 90, 0) | align_z0(0)'
emit parts/arm.stl         'del("arm_left"); del("arm_geared"); del("drive_pinion"); del("torso"); del("nema17"); arm = arm | rot(90, 0, 0) | align_z0(0)'
