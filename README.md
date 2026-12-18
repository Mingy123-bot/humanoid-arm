# humanoid-arm — NEMA 17 shoulder driven through a 45° bevel pair

Test build for [Sculta](https://github.com/wrong-nebula/sculta) (declarative `Sculta-Pipe` CAD,
headless, watertight by default). One `.sculta` file defines the whole assembly; `build.sh` emits
the GLB, a 4-view render, an SVG blueprint and one print-oriented STL per printed part.

```
./build.sh
```

Requires only `npx -y sculta-3d` (no local install). Outputs:

| file | what |
|---|---|
| `humanoid.sculta` | parametric source (units mm, Z-up, apex of both pitch cones at 0,0,0) |
| `humanoid.glb` | full assembly, materials, motor included as reference |
| `preview.png` | 4-view studio render |
| `blueprint.svg` | dimensioned vector drawing |
| `parts/torso.stl` | torso shell + motor shelf + legs + head + left shoulder stub (upright) |
| `parts/drive_pinion.stl` | 20T bevel on the motor shaft (big end down) |
| `parts/arm_geared.stl` | 20T bevel + journal + square drive, one printed piece |
| `parts/arm.stl` | arm with square socket — print twice (right arm + glued-on left arm) |

## Mechanism

- NEMA 17 stands vertically in the torso, shaft up, 4× M3 screws into the shelf above it.
- `drive_pinion` sits on the 5 mm shaft (5.1 mm bore + 2.8 mm grub-screw hole).
- `arm_geared` is the driven bevel: axis horizontal, hub is the shoulder journal running in the
  torso wall bore, plus a 10×10 square drive outside the wall.
- The arm slides onto the square drive and is retained by one M3 self-tapping screw; the same
  `arm.stl` fits the static left stub.
- 1:1 ratio (20T/20T, module 1.5), pitch radius 15, face width 8, cone angles 45°/45°.

## What is approximated (read before trusting it as a gearbox)

- **Teeth are tapered involute spurs, not true spherical bevel teeth.** A 45° bevel blank is the
  spur profile scaled linearly to the cone apex, which gives the right tooth taper and depth but
  not the correct tooth-thickness thinning — expect a slightly narrow contact patch and noticeable
  backlash. Fine for a demo, not for a load-bearing transmission.
- **No bearings.** The journal is a printed 11.6 mm shaft in a 12.4 mm printed bore (0.4 mm radial
  clearance). At 3 % print shrinkage it will be sloppy; shrink the bore or add a bushing.
- **Motor is held only by the shelf screws** (no strap) — fine at NEMA 17 torque, but a real build
  wants a strap over the body.
- **Print quirks:** the torso prints upright, so the cavity roof bridges ~49 mm (sag is cosmetic,
  it is just clearance); `arm_geared` needs light support under the 31° flare; the pinion's
  tooth tips overhang the flare by ~3 mm on the first layer.

## Verified (strict mode, all parts WT=ok NM=0)

- `clearance(torso, arm_geared)` → CONTACT at the thrust collar, 0.4 mm radial at the journal
- `clearance(drive_pinion, arm_geared)` → 0.055 mm at the tooth mesh (no interference)
- `clearance(nema17, torso)` → CONTACT at the flange face, no collision with shelf/cavity
- `clearance(arm, arm_geared)` → CONTACT at the hub shoulder
- All four exported STLs: closed manifold (0 non-manifold edges), sitting on Z=0.

## BOM

- 1× NEMA 17, 40 mm body, 5 mm round shaft
- 4× M3×10 for the motor flange, 1× M3 grub screw (pinion), 2× M3×8 self-tapping (arms)
- ~153 cm³ filament: torso 129.5, arm 2× 10.7, arm_geared 8.5, pinion 4.1
