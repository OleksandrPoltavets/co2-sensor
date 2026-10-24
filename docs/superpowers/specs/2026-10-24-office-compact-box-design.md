# Office box, compact variant — design

Written 2026-10-24 from a brainstorm with the user, after the flat box
(`enclosure/office-flat.scad`, spec `2026-10-23-office-flat-box-design.md`) was printed and
assembled. A third enclosure design for the office CO2 node. The flat box and the tall box
(`enclosure/office.scad`) stay as they are.

Parent spec: `docs/superpowers/specs/2026-10-08-co2-sensors-design.md` (Enclosure, Assembly).
Everything there and in the flat box spec still holds unless this page says otherwise.

## Why

The flat box (74 W × 127 D × 45 H) works, but it takes too much desk space. The user: "as
small as possible, it takes too much desk space"; width and height are fine, length is too
long. Height may grow, up to 70 mm. Photos of the print show the space: right of the XIAO
carrier, left of the sensor carrier, all empty.

The first print also showed faults that this design must not repeat (user and photos,
2026-10-24):

1. The hood's left wall, beside the back room, has nothing inside it at the bottom: it flaps.
2. The A/B caps turn (the letters end up sideways) and wobble. The teardrop hole leaves a
   gap on the print-up side (photo: a crescent beside each cap).
3. The USB-C hole is loose: an 11.5 × 4.5 slot round a plug metal of about 8.3 × 2.4.
4. The TFT's lower right screw (seen from behind, the lower left) cannot be reached: the
   right front floor-screw block stands in the screwdriver's path.
5. The side vents print as 33 mm bridges and sag into strings (photo 21).

## Goals

- **Smallest desk footprint.** Width stays 74 (set by the TFT). Length as short as the parts
  and the heat rules allow. Height up to 70.
- **Sensors kept from heat** (user: "making the CO2 and temp/humidity sensors avoiding heat
  impact from all the PCBs, screen and battery"), by Sensirion's SCD4x design-in rules
  (below).
- Every screw reachable with a straight screwdriver, in assembly order.
- No wall that flaps: every hood wall is held at its bottom edge.
- Every part held, nothing loose. Prints without supports, PLA, white matte.

## Non-goals

- No change to the tall box, the flat box or the bedroom box: their files and STLs do not
  change. `common.scad` changes only if the change defaults off and every existing STL renders
  byte for byte the same.
- No new electronics, no re-soldering. The boards move over as they are.
- No firmware change. (A display rotation would be one line, but this design does not need it.)

## Anti-goals (a failure even if it prints)

- The BME280 or the SCD41 reads warm because heat reaches the sensor room.
- A screw that cannot be put in or taken out with the box assembled to that step.
- A hood wall that moves when pressed.
- A box longer than about 70 mm.

## Sensirion's rules (the heat design follows these)

From the SCD4x design-in guide v1.1 (Sensirion, March 2022), read 2026-10-24:

- Place the sensor in the device's **lowest, coldest part**, at maximum distance from
  self-heating parts. Heat sources it names: **CPU, display, Wi-Fi module, voltage
  regulators, batteries.** Heat that varies (Wi-Fi bursts, backlight) is the worst: the SCD4x
  corrects only a constant temperature offset.
- A **separate compartment**, sealed from the air trapped in the rest of the housing, with a
  **small dead volume** and a **large opening close to the sensor**.
- Keep the sensor **out of an air stream** (a separate volume beside the main flow).
- No stiff part (PCB, bar) that carries heat or vibration to the sensor.
- Supply ripple under 30 mV (already met by the node; not an enclosure item).
- **Sanity check** on a prototype: run 15 min; temperature within 0.5 °C of a reference
  (else set the offset); CO2 changes less than 20 ppm between readings; CO2 reacts within
  60 s to a breath.

## Layout (decided with the user)

The front faces the user. X runs to the user's right, Y to the back, Z up, as in
`common.scad`. Seen from above:

```
          FRONT
  ┌──────────────────────────────┐
  │  TFT (leans back 15°)        │
  │ ┃plug         A B (8 mm left)│
  │ ┃          ┊air channel 4 mm │
  │            ┊┌───────────────┐│
  │  XIAO      ┊│ sensor room   ││   right wall, back wall, floor: vents
  │  standing  ┊│ SCD41, BME280 ││
  │  (faces    ┊│ own roof      ││
  │  forward)  ┊│               ││
  │  battery   ┊│               ││
  │  behind it ┊└───────────────┘│
  └──────────────────────────────┘
  USB-C out the left wall
```

- **Size (from the parts' measured sizes, 2026-10-24; the model's asserts settle the final
  values, expect about ±1 mm):** 74 W × 69 D × 50 H. Footprint 74 × 69, was 74 × 127.
  Height is set by the standing carrier (40.3) and by the TFT, which sits high enough that
  the front screw blocks fit under it.
- **Front:** the TFT on a front face that leans back 15° (as the flat box), on four posts.
  The window sits above the front face's centre (window centre about z 28 at H 50): the
  TFT's lowest edge keeps 1 mm over the front screw blocks (z 2–8).
- **Left room (warm):** the top carrier **stands on its edge**: its board upright and
  parallel to the front, 28.8 mm across (X), 40.3 mm tall (Z), cut edge (USB-C) against the
  left wall. The XIAO and the header plugs face **forward**, so every cable plugs in from the
  free space behind the TFT. Behind the TFT plug: the TFT plug sticks 22 mm straight back
  from the TFT's left edge, so the XIAO stands behind it.
- **Battery (warm side), decided with the user 2026-10-24:** behind the standing carrier,
  standing on its edge in a pocket on the tray: 23 mm across (X), 32 mm tall (Z), 5.9 mm
  thick plus 2 mm foam (Y). The space between the carrier's solder side (1.5 mm kept free)
  and the back wall is about 11 mm; the pocket needs about 9.6. A fin from the hood's top
  holds it down. Never glued, never pressed, room to swell. Its wires reach the carrier's
  front through a notch in the carrier's top holder. Battery measured by the user
  2026-10-24: **32 × 23 × 5.9 mm**. (First drawn above the carrier, at H 57; behind it, the
  box is about 7 mm lower. Heat: the battery warms only while it charges after a power cut;
  it sits beside the double wall, as the XIAO does.)
- **Sensor room (cool):** at the back right, on the floor: the lowest part, farthest from the
  TFT and the XIAO. The bottom carrier lies flat in it, turned as in the flat box (31.3 in X,
  40.3 in Y), sliding in from the right with the hood off.
  - Its **own walls and roof.** Front wall and left wall on the tray. The roof hangs from the
    hood (its right wall and the top) and comes down onto the tray walls' top edges, sealed
    by a foam strip, as the flat box's middle wall. (Builder check: a roof on the tray prints
    as a 44 mm bridge, longer than the side-vent bridges that sagged.) The hood's right wall
    closes the room's right side; the tray's back wall closes its back.
  - Vents in **the floor, the right wall and the back wall**, all beside the sensors (the
    "large opening close to the sensor").
  - **Small dead volume:** the room fits the carrier and the sensor stack, with the 4 mm of
    air over the SCD41 the earlier boxes keep, no more.
  - **Double wall to the left room:** two walls with 2 mm of air between them.
  - **Air channel behind the TFT:** 4 mm of air between the TFT's back and the sensor room's
    front wall, open to the outside at the floor and at the top, so fresh air rises through it
    and carries the TFT's heat out. It does not open into the sensor room. The double wall
    runs forward to the TFT, so the channel is closed on its left: warm air from the left
    room and the spare cable loops stay out of it.
  - **Spare cable:** the cables run 15–45 mm of their 91 mm with the box closed; the rest
    loops in the left room, behind the TFT and in front of the XIAO.
  - **The BME280 goes to the coolest corner:** back and low, next to the vents. The bottom
    carrier turns 180° from its flat-box position, so its header faces the left room and the
    sensor cable is short. (From photo 19 the BME280 sits at the carrier's end that was
    toward the middle wall, the SCD41 at the other end; turned, the BME280 is at the back.
    Confirmed from photo 19, 2026-10-24.)
  - The sensor cable passes through one small slot in the double wall, sealed with tape
    after wiring (as the earlier boxes).
- **Warm air out:** top vents over the left room and over the space above the sensor room's
  roof. No warm-air path runs through the sensor room.
- **A/B buttons:** on the top, moved about 8 mm left of centre. With them centred, the button
  board's plug (it hangs about 21 mm down) would reach into the sensor room.
- **USB-C:** out the left wall (user's choice, kept).
- **Opening:** from below, as the flat box: the hood (front, top, both sides) lifts off the
  tray (floor, back wall, the sensor room's walls, the double wall, the battery pocket).

## Screws (decided with the user: 4 for the tray)

- **Tray to hood: 4 × M2×8.** Two from below at the front, about 18 mm in from each side
  (clear of every screwdriver path below), into blocks on the hood's front wall under the
  TFT. Two through the back wall into blocks under the top's back corners, as the flat box.
  (3 would be strong enough; 4 pull both front corners down, so the seam shows no gap.)
- **TFT: 4 × M2, 3–5 mm** into its posts (as before; posts 3.3 mm, solid wall behind).
- **Button board: 1 × M2** from below into its post.
- **Screwdriver paths (new rule):** with only the hood in hand (tray off), a straight
  screwdriver reaches every TFT post and the button post along the screw's axis, out through
  the hood's open bottom or back. No hood part stands in a 6 mm wide path (driver + screw head)
  round that axis. The TFT posts' axes slope down toward the back by 15°, so the paths of the
  two lower posts run along the floor; this is what the old right front block broke.
- **Head seats and feet:** each tray screw head sits in a 1 mm seat, as the flat box; the
  rubber feet are taller than the 1 mm a head still stands proud, and the floor screws miss
  the foot pads.

## Walls held (new rule)

- Each hood side wall's bottom edge has a stop on the tray just inside it, at most 25 mm
  apart along the wall, and one at each back corner. A stop is a low rib or the edge of a tray
  wall touching the wall's bottom edge (the sensor room's front wall and the back wall's
  corners count; the roof does not, it is not at the bottom).
- Across the sensor room, the right wall's stop is a floor rib about 2.5 mm tall, low
  enough for the bottom carrier (underside at z 5) to slide in over it from the right.
- The stops leave 0.15–0.25 mm play and have a 45° lead-in on top, so the hood slides down
  over them and is pushed straight.

## Fixes carried over from the first print

- **A/B caps:** the cap's stem and its hole get a flat on the print-up side (+Y, the back).
  The flat stops the cap turning and replaces the teardrop point (it prints as a short
  bridge, about 5 mm). Radial play 0.15 (was 0.2 plus the teardrop). A new cap STL for this
  box; the letters keep reading from the front. The cap's 0.4 mm free ride under the top
  stays (a tight cap holds A pressed).
- **USB-C:** the hole fits the cable plug's metal (about 8.3 × 2.4) with 0.25 play, in place
  of the 11.5 × 4.5 slot; the 13 × 7 × 1.2 recess for the plug body stays. On the inside, a
  **∩-shaped sleeve** (open at the bottom, so the hood still comes down over the USB-C) grips
  the XIAO's USB-C metal over the part that sticks past the carrier's edge. Stops hold the
  standing carrier both ways: a plug pushed in, a plug pulled out.
- **Side vents:** run along Y (long and low), not up the wall. The hood prints with Y up, so
  each slot's top is only the slot width as a bridge.
- **Left wall flaps:** covered by "Walls held".
- **TFT screw blocked:** covered by "Screwdriver paths".

## Calls made in writing (not asked of the user; change them if wrong)

- **A new file, `enclosure/office-compact.scad`.** The flat box file stays as printed, so its
  STLs stay reproducible.
- **XIAO faces forward.** Facing back, the TFT and button cables would have to get round the
  standing board, and it has no gap round it (left wall, shelf, floor and the double wall all
  within 2 mm). Facing forward, the cables stay in the space behind the TFT.
- **Front screw blocks under the TFT, not on the side walls.** On the right side wall a block
  would stand in the lower right TFT post's screwdriver path (the first print's fault), and
  inside the sensor room it would hit the bottom carrier. Under the TFT, at about x 18 and
  x 56, they are clear of both lower posts' paths and of the button post's path. This is why
  the TFT sits above centre and the box is 50 tall, not 48.
- **The standing carrier's top edge** is held by a groove that hangs from the hood's top.
- **Header order on the standing carrier:** the carrier's header row runs up its pad-strip
  edge; which end is down (TFT header low or high) is the builder's, by the cable checks.
- **Floor feet and foot height:** as the flat box; the builder places the four pads clear of
  the screws and the floor vents.
- **Builder check fixes (2026-10-24):** the standing carrier sits about 2 mm further back than
  first drawn, so the forward header plugs keep 0.5 mm off the button plug (there are about
  10 mm free behind it); the sensor room's roof hangs from the hood; nothing on the tray
  crosses the USB-C sleeve's path.

## Constraints from the parts (unchanged unless listed)

- TFT, carriers, sockets, headers, plugs, caps, cables: as in the flat box spec's
  "Constraints" and `enclosure/office-flat.scad`'s caliper values.
- Battery 32 × 23 × 5.9 mm (new measure; was 31 × 23 × 5.5), wires long.
- Each cable 91 mm of bare wire; 10 mm go into the bends.
- M2 screws cut their own thread in 1.7 mm pilot holes.
- `check-stl.py` must give 0 non-manifold edges and 0 floating pieces for every STL.

## Left to the builder

- Final positions, held by `assert`s, as `office-flat.scad` does.
- How the standing carrier is held (grooves on its two 28.8 mm side strips: on the floor and
  under the shelf), its stops, and how it slides in.
- The shelf's support (it hangs from the tray, not the hood).
- Exact stop rib positions, groove shapes, vent slot lists, the sealed cable slot.
- Watch: square faces that start in mid-air on either print orientation.

## Done means

1. `enclosure/office-compact.scad` renders the hood, the tray and the cap with no failed
   `assert` and no warning; `python3 enclosure/check-stl.py` gives 0 / 0 for each.
2. The tall box, flat box and bedroom STLs are byte for byte the same as before.
3. `assert`s, as the flat box has, for: every board in its room with play; nothing in the
   sensor room but the bottom carrier; the double wall's 2 mm air and the 4 mm air channel;
   the hood coming down from above past every tray part; every cable path (closed and through
   opening the hood) within 91 − 10 mm.
4. New `assert`s: every screwdriver path clear (4 TFT posts, the button post, 4 tray screws
   reachable from outside); a stop inside each hood side wall at most 25 mm apart and at each
   back corner; the cap's flat; the USB-C hole and sleeve sizes; side vents along Y.
5. A 3D view the user can turn, the hood able to hide, published as an artifact.
6. Test pieces first: the cap piece (flat caps turn no more, no wobble) and the USB piece
   (plug clicks, no wobble, sleeve grips the XIAO's USB-C).
7. After printing: the fit test (every screw in with a straight driver; no wall moves when
   pressed; caps do not turn; USB-C tight), then Sensirion's sanity check: 15 min, BME280
   and SCD41 temperature within 0.5 °C of a thermometer beside the box, screen on; CO2 noise
   under 20 ppm between readings; CO2 reacts within 60 s to a breath. Also the parent spec's
   1 h heat check.
