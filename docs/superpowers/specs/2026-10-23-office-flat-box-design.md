# Office box, flat variant — design

Written 2026-10-23 from a brainstorm with the user; revised the same day after a builder check
and a self-review. A second enclosure design for the office CO2 node. The tall box
(`enclosure/office.scad`, 74 W × 46 D × 93 H) stays as it is and is still the one to print first.

Parent spec: `docs/superpowers/specs/2026-10-08-co2-sensors-design.md` (Enclosure, Assembly).
Everything there still holds unless this page says otherwise.

## Why

The tall box is narrow and high, so it can tip over on the desk. A flat, long box sits more
solid. The width is set by the TFT; the length can grow as much as the parts need.

## Goals

- A flat desk box: the width the screen needs, low, and long toward the back.
- The TFT on a front face that leans back, as on the tall box (user choice).
- The same two-room heat rule as the tall box: heat sources in one room, sensors in another,
  a solid wall between them.
- Every part held, nothing loose (parent spec rule).
- Prints without supports, PLA, white matte, like the tall box.

## Non-goals

- No change to the tall box or the bedroom box: their files and STLs do not change.
- No change to firmware, pins or HA. Same node, same boards.
- No new electronics. The soldered boards move over as they are.

## Anti-goals (a failure even if it prints)

- The BME280 reads warm because the sensor room picks up heat from the front room.
- A board that has to be unsoldered or re-cut to fit.
- A box that tips or slides more easily than the tall one.

## Layout (decided with the user)

The front of the box faces the user. X runs to the user's right, Y to the back, Z up, as in
`common.scad`. Two rooms, one behind the other:

```
 side view, front on the left

        A B          top vents (heat out)
     ┌───────────────────────┬─────────────────┐
    /  TFT    XIAO   cell    │  SCD41  BME280  │  back vents
   /   (USB-C out the left)  │                 │  (fresh air in)
  └──────────────────────────┴─────────────────┘
   tray: floor + middle wall + back wall; floor vents; rubber feet
```

- **Size:** width about 74 mm (set by the TFT, as on the tall box). Height as low as the parts
  allow, about 45 mm. Depth as long as the parts need, about 90 mm. First guesses only.
- **Front face** leans back, like the tall box. The TFT sits on four posts on its inside, as now.
- **Front room (warm):** TFT, top carrier with the XIAO, cell, button board. Buttons A and B
  on the top, near the front. Heat goes out through vents in the top.
- **Back room (sensors):** the bottom carrier with the SCD41 and BME280 only. **Many vent
  slots**: at the back, on both sides and in the floor (user asked for more than the tall box).
- **Middle wall:** solid, one slot for the 4-wire sensor cable, sealed with tape after wiring
  (as the tall box's shelf).
- **USB-C on the left side wall** (user choice: the cable comes from the left on the desk).
- **Opening from below** (user choice: "a bottom plate comes off"). Both carriers and the cell
  are held on it. The TFT and the button board stay on the shell. The floor vents and the four
  pads for glued rubber feet are on it. The top has no seam.
- **Look:** as the tall box: rounded long edges, bevels round the front face and the window, the
  same A/B caps with raised letters, the USB symbol and `USB-C` cut in next to the port (now on
  the left wall).

## Calls made in writing (not asked of the user; change them if wrong)

- **The bottom plate is a tray.** It carries the floor, the middle wall and the back wall. The
  shell (the "hood") is front, top and both sides, open at the bottom and the back. Why: the
  hood prints front face down like the tall box, and a middle wall or a closed back on the
  hood would print as a flat roof in mid-air. The tray prints floor down, its two walls standing
  up. The seam runs round the back face, not over the top.
- **Bottom long edges:** a 45° bevel, not a 5 mm round. The tray prints floor down, and a round
  on the bed edge starts as a flat overhang. The two top long edges keep the 5 mm round.
- **Height:** 45 mm is a target, not a limit. If the parts need more, H grows. The lean is 15°
  (user, 2026-10-23, after review: the screen centre is only about 26 mm off the desk, so it
  is seen from above; first drawn at the tall box's 7.4°).
- **Top carrier turn:** a quarter turn, so its cut edge (USB-C) faces the left wall. Its front
  row of headers (TFT, button, I²C, in that order from left to right today) then runs along
  its right edge, TFT header nearest the front, I²C header nearest the middle wall. A USB plug
  pushed in presses the carrier to the right, so the right end of its grooves is closed (a
  stop), as the tall box's front stops.
- **Bottom carrier:** also a quarter turn, header edge toward the right wall. Why: its grooves
  hold its two long side strips, so it can only slide along them. Turned, it slides in from
  the open right side of the tray (the hood is off), the left end of its grooves is a stop,
  and the hood's right wall closes the right end. Unturned, it would have to slide between
  the middle wall and the back wall, which are one printed part with no room to slide.
- **Sensor cable slot:** a 5 × 13 mm hole in the middle wall (the tall box's shelf slot size,
  so the 4-pin plug passes on its side), right of centre, between the top carrier's I²C header
  and the bottom carrier's header. Its bottom is 1 mm above the back-room groove, which runs
  0.6 mm behind the wall. (First drawn as a notch from the floor; that groove blocked its lower
  half. The user saw it in Bambu Studio, 2026-10-23.) Pass the plug through before the bottom
  carrier slides in. Both carriers ride on the tray, so the sensor cable never leaves the tray.
- **Tray location and seal:** no lip frame (it would block the carriers sliding in from the
  sides). The middle wall fits the hood's inside and locates the tray side to side; four M2
  screws hold it: two from below at the front, two through the back wall into blocks under the
  top's back corners (the back room's floor is the bottom carrier's way in). A strip of the cell's foam on the middle wall's top edge closes the gap
  to the top, so warm air from the top of the front room does not leak into the sensor room.
  The wall's sides stand 0.4 mm off the hood's sides, and a rib on each hood side, just in
  front of the wall, closes that gap. (Foam on the sides was first drawn; it would be rubbed
  off as the hood slides 41 mm down past it.)
- **Opening:** take out the two screws under the front and the two in the back wall. Lift the
  hood straight up, clear of the tray's walls, and turn it onto its left wall beside the tray,
  open bottom toward it. The TFT and button cables stay plugged; with the hood there, both plugs
  on the top carrier's right edge are in reach with both hands. Pull them, then put the hood
  away. Assembly is the same in reverse. (First written as "lift 3–4 cm and reach in"; the
  cables measured 2026-10-23 are long enough for the easier way.)
- **Cell:** on its edge in a pocket on the tray, in the front room, a few mm off the middle wall
  and off the screen. Its wires are long already (parent spec: long enough to lay the old lid
  beside the box).
- **Caps:** the same `build/office-cap.stl` as the tall box (same 2 mm top wall). No new cap
  part.
- **Front room intake:** floor slots under the front room too, so the top vents draw air
  through it.

## Review fixes (2026-10-23, before the first print)

A fresh reviewer read the model. These changed:

- **Groove lips:** 0.5 mm over the board, not 0.3: a lip prints as a flat 1.5 mm ledge and
  droops. The lip's underside rises 1 mm over its last 2 mm at the open end, as a lead-in.
  Print `part="groove_test"` (a 20 mm piece of the tray at the bottom carrier's groove ends)
  first and slide an offcut of the carrier board in.
- **TFT screws:** M2×4, not M2×6. The posts are 3.3 mm long with solid wall behind them; a
  6 mm screw bottoms out. (The tall box has the same posts.)
- **Button caps:** the board sits 0.4 mm lower, so the cap's 1 mm flange rides free under the
  top; with no play a small print error holds A pressed. The cap holes close at 45° toward
  print-up, flat 0.5 mm over the circle, so they do not sag.
- **Cell:** a fin hangs from the top 0.6 mm over the pocket, so the cell stays in when the box
  is turned over for the floor screws. Its front end slopes 45° for the print. The top slots
  skip it.
- **Tray screws:** M2×8 hex socket, the shortest M2 in the user's kit. Each head sits in a
  4.4 mm cut, 1 mm deep, in the tray's outer face (user asked); 1 mm of wall stays under it, so
  the head still stands 1 mm proud. The four pilot holes run through their blocks, so the screw,
  1 mm deeper now, ends in the hole.
- **Hood back edge:** 0.3 mm short of the back wall, so it does not scrape going down.
- **Carriers pushed home:** the XIAO tabs reach 1.2 mm under the board with a 45° lower inner
  edge, and the right wall's inner bottom edge at the back room slopes 1 mm. Lowering the
  hood pushes a carrier that is not quite home into place, rather than landing on it.
- **USB-C:** a 13 × 7 × 1.2 mm recess round the slot outside, so the plug body sits deeper.
  The XIAO's USB-C sticks out 1.4 mm past the XIAO board, and the XIAO board is about flush
  with the carrier's cut edge (user, measured). The hood's left wall comes down past that
  metal, so the cut edge now sits 1.8 mm off the wall (was 1.25: the metal was 0.55 mm in the
  wall's way). The metal ends 0.2–0.4 mm inside the wall's inner face; the plug body stops
  about 1.2 mm short of the receptacle face.
- **Test prints** (user, 2026-10-23: all pass): `groove_test`, `usb_test` (the left wall at the
  slot, with the tabs: the plug clicks in) and `cap_test` (the top at the buttons: the caps work).
  The USB-C slot strung in `usb_test` because the piece was printed lying flat, outside face
  down: the wall over the recess bridged in air. In the hood that wall stands up, so the slot
  stays round (a teardrop top was tried and taken out).
- Not changed: the window is the glass size (a misplaced screen shows its glass edge); the
  side vents print as 33 mm bridges; the sensor cable check runs straight lines (round the
  sensors it needs 76–89 mm of the 91).

## Constraints from the parts (all in the parent spec and `enclosure/office.scad`)

- TFT: board 62.3 × 37.2 mm, glass 43.4 × 33.6, glass 3.0 above the board, holes 57.5 × 27.8,
  glass shifted 2.25 mm toward the pin side. TFT posts 0.3 mm longer than the glass. The TFT's
  7 pins are on its left edge (as the text reads) and point back.
- Top carrier 40.3 × 28.8 × 1.6 mm, XIAO 1.27 mm off the carrier centre line. Height above
  the carrier: socket 9.0 + pin spacer 3.0 + XIAO board 1.0 + USB-C plug centre 1.6 above that.
- Headers are male, pins up. A Dupont plug on them stands about 14 mm tall, plus the wire bend.
- Bottom carrier 40.3 × 31.3 mm, header at its pad-strip edge (turned: 31.3 in X, 40.3 in Y). Sensor stack 25.5 mm from the
  carrier's table to the top of the SCD41; plus 3 mm rails and 4 mm air.
- Carriers hold only by their outer 1.2 mm side strips (no holes or parts there). Rails lift
  them 3 mm so solder joints clear the floor and air passes under them.
- Button board 11 × 4 holes, one M2 screw in the middle of the front row, two ribs on the free
  end columns, switch 4.8 mm tall, switches 15.24 mm apart. Its 3-pin header points down.
- Cell about 31 × 23 × 5.5 mm. Never glued, never pressed, room to swell, 2 mm foam, never
  touches the screen. It must come out without unsoldering.
- Cables, measured 2026-10-23: each one 91 mm of bare wire between its plugs (115 mm over the
  plugs). 10 mm of that goes into the bends.
- M2 screws cut their own thread in 1.7 mm pilot holes.
- `check-stl.py` must give 0 non-manifold edges and 0 floating pieces for every STL.

## Left to the builder

- Final W, D, H and where each board sits, held by `assert`s.
- Groove and stop shapes on the tray. Watch: a square face that starts in mid-air (the tall
  box's grooves floated in Bambu Studio until their fronts were sloped 45°).
- New code goes in a new file (`enclosure/office-flat.scad`). If `common.scad` must change, the
  change defaults off and the tall office and bedroom STLs render byte for byte the same.

## Done means

1. `enclosure/office-flat.scad` renders the hood and the tray with no failed `assert` and no
   warning, and `python3 enclosure/check-stl.py` gives 0 / 0 for both.
2. The tall office and the bedroom STLs are byte for byte the same as before the change.
3. Each board fits in the model with play: `assert`s for the walls, the top, the middle wall,
   the cell, the plugs and the USB-C hole, as `office.scad` has.
4. The cable paths in the model, plus 10 mm for the bends, are no longer than the 91 mm wire,
   with the box closed and all the way through opening the hood.
5. A 3D view the user can turn, with the hood able to hide, published as an artifact.
6. After printing: the tall box's fit test list (parent plan, Task 6 Step 6), with the tray in
   place of the back lid; then the heat check (parent spec, bring-up step 10: BME280 within
   0.5 °C of a thermometer beside it after 1 h with the screen on).
