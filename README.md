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
| `assembly_open_back.png` | render with the back panel off: motor under the shelf, pinion on the shaft, driven gear at the shoulder bearing |
| `parts/torso.stl` | front shell: cavity, motor shelf with a back-open U-slot for the shaft+boss, legs, head, left shoulder stub, 4 panel lugs (upright) |
| `parts/back_panel.stl` | removable back panel, 4 screw holes (prints flat) |
| `parts/drive_pinion.stl` | 20T bevel on the motor shaft (big end down) |
| `parts/arm_geared.stl` | 20T bevel + journal + square drive, one printed piece |
| `parts/arm.stl` | arm with square socket — print twice (right arm + glued-on left arm) |

## Mechanism

- NEMA 17 stands vertically in the torso, shaft up, 4× M3 screws into the shelf above it.
- `drive_pinion` sits on the 5 mm shaft (5.1 mm bore + 2.8 mm grub-screw hole). Its Ø18 flange
  stops on the motor's Ø22 boss, so the pinion height (and the bevel mesh) is set by a hard stop,
  not by eye.
- `arm_geared` is the driven bevel: axis horizontal, hub is the shoulder journal running in the
  torso wall bore, plus a rounded 10×10 square drive outside the wall. Axial thrust is taken by
  a Ø20 flange on the **inside** face of the wall (a collar outside the wall cannot pass the
  bore), and its neck is the axial shoulder the arm butts against.
- The arm slides onto the square drive and is retained by one M3 self-tapping screw; the same
  `arm.stl` fits the static left stub.

## Assembly order (all screws reachable, nothing trapped)

The legs make a bottom-up insertion impossible — the motor (42.3 wide, 40+22 tall) cannot pass
between them. It goes in **from the back**, through the open shell, before the panel closes it.

1. Slide the bare motor into the shell from the back: the shaft and the Ø22 boss slide along the
   U-slot in the shelf (22.8 mm wide, open through the shelf's back edge), the motor's top face
   rides under the shelf. Stop when the boss meets the slot's round end — that locates it.
2. **4× M3×10** down through the shelf into the motor flange (the shell is wide open here).
3. Drop `drive_pinion` over the shaft from above; its Ø18 flange stops on the motor boss, which
   fixes the pinion height and therefore the bevel mesh. Tighten the M3 grub screw through the
   hub from the back.
4. Insert `arm_geared` from the cavity: everything outboard of the wall is ≤ Ø12.6 (journal
   Ø11.6, neck Ø12.6, rounded 10×10 drive Ø12.6) so it slides straight through the Ø13.6 bore
   with 0.5 mm radial clearance (1.0 mm at the journal). Push it out until the thrust flange on
   the *inside* of the wall seats on the wall's inner face; twist it as you go so the teeth
   ride into the pinion's tooth spaces. The arm's inner face then lands on the Ø12.6 neck.
5. Slide `arm` onto the square drive, one **M3×8** self-tapping screw through the hub; slide the
   second `arm` onto the left stub and screw it the same way.
6. **4× M3×12** through `back_panel` into the four lugs inside the shell rim. Body closed.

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
- `clearance(panel, torso)` → CONTACT on the rim only
- `clearance(drive_pinion, nema17)` → CONTACT on the motor boss (pinion height datum)
- insertion probe: torso ∩ motor sweep (42.3 × 40 body + Ø22 boss + Ø5 shaft slid from y=-25 to y=0)
  is **empty** — the motor goes in from the back without touching anything
- `arm_geared` outboard of the wall face: max radius **6.30** (Ø12.6) vs the Ø13.6 bore → 0.5 mm
  radial all the way through; thrust face is a 1.2 mm ring at x=26 on the wall's inner face
- `clearance(torso, drive_pinion)` → 2.39 mm at the shelf slot; `clearance(drive_pinion, nema17)`
  → CONTACT on the motor boss (pinion height datum)
- `clearance(arm, arm_geared)` → CONTACT at the hub shoulder
- All five exported STLs: closed manifold (0 non-manifold edges), sitting on Z=0.

## BOM

- 1× NEMA 17, 40 mm body, 5 mm round shaft
- 4× M3×10 motor flange, 4× M3×12 back panel, 1× M3 grub screw (pinion), 2× M3×8 self-tapping (arms)
- ~142 cm³ filament: torso 96.3, back panel 14.3, arm 2× 10.0, arm_geared 5.7, pinion 2.5
