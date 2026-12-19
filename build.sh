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

# every emit keeps exactly one printed part; the motor reference always goes
drop() { for n in arm arm_left arm_geared drive_pinion torso nema17 ring ring_driver panel; do
           case " $1 " in *" $n "*) ;; *) printf 'del("%s"); ' "$n" ;; esac
         done; }

emit parts/torso.stl        "$(drop torso) torso = torso | rot(-90, 0, 0) | align_z0(0)"   # printed front face down
emit parts/drive_pinion.stl "$(drop drive_pinion) drive_pinion = drive_pinion | align_z0(0)"
emit parts/arm_geared.stl   "$(drop arm_geared) arm_geared = arm_geared | rot(0, 90, 0) | align_z0(0)"
emit parts/arm.stl          "$(drop arm) arm = arm | rot(90, 0, 0) | align_z0(0)"
emit parts/ring.stl         "$(drop ring) ring = ring | rot(0, -90, 0) | align_z0(0)"
emit parts/ring_driver.stl  "$(drop ring_driver) ring_driver = ring_driver | align_z0(0)"
emit parts/back_panel.stl   "$(drop panel) panel = panel | rot(90, 0, 0) | align_z0(0)"
