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
- 1:1 ratio (20T/20T, module 1.25), pitch radius 12.5, face width 6, cone angles 45°/45°.
- Overall height 148 mm (head top z=+50, feet z=-98); torso 58 × 50 mm, 148 mm including head and legs.

## What is approximated (read before trusting it as a gearbox)

- **Teeth are tapered involute spurs, not true spherical bevel teeth.** A 45° bevel blank is the
  spur profile scaled linearly to the cone apex, which gives the right tooth taper and depth but
  not the correct tooth-thickness thinning — expect a slightly narrow contact patch and noticeable
  backlash. Fine for a demo, not for a load-bearing transmission.
- **No bearings.** The journal is a printed 11.6 mm shaft in a 13.6 mm printed bore — **1.0 mm
  radial clearance**, deliberately loose so a line of FDM elephant-foot or 3 % shrinkage cannot
  seize it. Expect a rattle; add a bushing or shrink the bore once you know your printer.
- **Motor is held only by the shelf screws** (no strap) — fine at NEMA 17 torque, but a real build
  wants a strap over the body.
- **Print quirks:** the torso prints upright, so the cavity roof bridges ~44 mm (sag is cosmetic,
  it is just clearance); both gears carry a 45° hub flare instead of a flat annulus; the pinion's
  tooth tips overhang the flare by ~2.8 mm on the first layer.

## Verified (strict mode, all parts WT=ok NM=0)

- `clearance(torso, arm_geared)` → CONTACT at the thrust collar; bore is clear to r=6.79 (1.0 mm radial on the journal)
- `clearance(drive_pinion, arm_geared)` → 0.049 mm at the tooth mesh (no interference)
- `clearance(nema17, torso)` → CONTACT at the flange face, no collision with shelf/cavity
- `clearance(arm, arm_geared)` → CONTACT at the hub shoulder
- All four exported STLs: closed manifold (0 non-manifold edges), sitting on Z=0.

## BOM

- 1× NEMA 17, 40 mm body, 5 mm round shaft
- 4× M3×10 for the motor flange, 1× M3 grub screw (pinion), 2× M3×8 self-tapping (arms)
- ~125 cm³ filament: torso 97.4, arm 2× 10.0, arm_geared 5.7, pinion 2.0
