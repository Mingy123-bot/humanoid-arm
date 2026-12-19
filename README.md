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
| `parts/torso.stl` | torso: solid floor, 1.5 mm motor pocket, shelf with a back-open U-slot, legs + head fused, left shoulder stub (upright) |
| `parts/drive_pinion.stl` | 20T bevel on the motor shaft (big end down) |
| `parts/arm_geared.stl` | 20T bevel + journal + neck + rounded square drive, one printed piece |
| `parts/arm.stl` | arm with square socket — print twice (right + left) |
| `parts/ring.stl` | retaining ring, hammered onto the gear's neck (prints flat) |
| `parts/ring_driver.stl` | tube that slides over the square drive to drive the ring on |

## Mechanism

- **Motor is held by its height, no motor screws.** It drops into a pocket on the torso floor:
  the two side walls + front wall are 1.5 mm thick, 34.1 mm tall, sized 42.2 mm across so they
  flex 0.05 mm/side onto the 42.3 mm motor. The floor carries it and the shelf above is its
  ceiling, so nothing can move in Z. Back of the pocket is open — the motor slides in from the
  open back. Point the PH-6P connector out that open back.
- `drive_pinion` sits on the 5 mm shaft (5.1 mm bore + 2.8 mm grub-screw hole). Its Ø18 flange
  stops on the motor's Ø22 boss, so the pinion height (and the bevel mesh) is a hard stop.
- `arm_geared` is the driven bevel: axis horizontal, journal running in the shoulder bore, a
  Ø12.6 neck outside the wall, then a rounded 10×10 square drive. Thrust inboard is taken by a
  flange on the **inside** of the wall.
- `ring` is hammered onto the Ø12.6 neck (bore Ø12.4 = 0.1 mm/side interference). It fills the
  4 mm gap between the wall's outer face and the arm, so the gear cannot walk inboard; the inner
  flange stops it going outboard. `ring_driver` (Ø12.2 bore) slides over the square drive and
  pushes the ring on.
- `arm` slides onto the square drive and is retained by one M3 self-tapping screw; the same
  `arm.stl` fits the static left stub.

## Assembly order

No motor screws, no back panel, open back the whole way.

1. Slide the motor into the pocket from the open back, connector pointing back. It clicks in
   between the thin walls and is captured floor-to-shelf by its 34 mm height.
2. Drop `drive_pinion` over the shaft from above through the shelf's back-open U-slot; its Ø18
   flange stops on the motor boss. Tighten the M3 grub screw.
3. Insert `arm_geared` from inside the cavity and push it out through the Ø13.6 shoulder bore
   (everything outboard of the wall is ≤ Ø12.6, 0.5 mm radial clearance). Twist as you go so the
   teeth ride into the pinion's tooth spaces, until the inner thrust flange seats on the wall.
4. Slide `ring_driver` over the square drive and hammer the ring onto the neck until it bottoms
   on the wall (4 mm). Pull the driver off.
5. Slide `arm` onto the square drive, one **M3×8** self-tapping screw through the hub; second
   `arm` onto the left stub, same screw.

## What is approximated (read before trusting it as a gearbox)

- **Teeth are tapered involute spurs, not true spherical bevel teeth.** A 45° bevel blank is the
  spur profile scaled linearly to the cone apex, which gives the right tooth taper and depth but
  not the correct tooth-thickness thinning — expect a slightly narrow contact patch and noticeable
  backlash. Fine for a demo, not for a load-bearing transmission.
- **Mesh height now depends on the motor's height** (34Max in the datasheet): the pocket is
  34.1 mm floor-to-shelf, so a motor shorter than 34 leaves a small axial offset in the mesh.
  This is the price of holding the motor by its height instead of screwing the flange.
- **No bearings.** Journal Ø11.6 in a Ø13.6 bore = 1.0 mm radial, deliberately loose so FDM
  elephant-foot or 3 % shrinkage cannot seize it. Expect a rattle; add a bushing later.
- **The pocket is a friction grip.** 0.05 mm/side interference on 1.5 mm walls — if your motor
  is at the 42.3 mm max it will need a firm push; if it prints tight, sand the walls or the
  pocket floor rather than scaling the part.
- **Print quirks:** torso prints upright; the shelf bridges the 52 mm cavity supported by the
  pocket walls; the cavity roof bridges ~44 mm (cosmetic, it is just clearance); both gears carry
  a 45° hub flare instead of a flat annulus.

## Verified (strict mode, all parts WT=ok NM=0)

- `clearance(torso, arm_geared)` → CONTACT at the inner thrust flange (1.2 mm ring on the wall)
- `clearance(ring, torso)` → CONTACT on the wall's outer face
- `clearance(ring, arm_geared)` → 0.1 mm/side press fit on the neck (12.1 mm³ interference)
- `clearance(drive_pinion, arm_geared)` → 0.049 mm at the tooth mesh
- `clearance(nema17, torso)` → 0.05 mm/side pocket grip (216 mm³ interference, the four walls)
- ring slid over the square drive → **no intersection** (Ø12.4 bore clears the Ø12.0 drive)
- driver slid over the square drive → **no intersection** (Ø12.2 bore, 0.1 mm/side clearance)
- `arm_geared` outboard of the wall: max radius 6.30 (Ø12.6) vs the Ø13.6 bore
- All six exported STLs: closed manifold (0 non-manifold edges), sitting on Z=0.

## BOM

- 1× NEMA 17 42×34 (B0878 type), 34 mm body, Ø22 boss, 5 mm D-shaft 22 mm, 31 mm hole pattern
- 1× M3 grub screw (pinion), 2× M3×8 self-tapping (arms) — no motor screws needed
- ~132 cm³ filament: torso 106.3, arm 2× 8.3, arm_geared 6.5, pinion 2.5, ring 0.5, driver 4.6
