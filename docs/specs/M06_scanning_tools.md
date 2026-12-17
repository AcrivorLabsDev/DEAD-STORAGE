# M06: Workbench scanning tools

**Codex:** GPT-6.2 Sol, High · **Depends on:** M05

**Demo v0.1** (docs/specs/README.md, "February demo (v0.1) track"): build items 1 to 4 and 6 to 8. The UV lamp (item 5) waits for
v0.2. With no shop, the run starts with the flashlight, stethoscope and thermal scanner
(`start_tools` in `data/economy.json`).

## Goal
Give the player three ways to learn what's inside a box before opening it: stethoscope, thermal
scanner and UV lamp. Each must be satisfying to use and readable on stream.

## Player-facing result
Put a box on the workbench, switch tools with 1 to 4, and scan: listen for ticking or breathing, see a
cold spot on the thermal screen, or find writing under UV light. Then open the box or burn it unopened.

## Build this
1. **BoxSignature** (`src/core/box_signature.gd`): from a box's contents compute
   - `stethoscope`: one of `ticking, rattle, music, breathing, nothing` (priority: breathing for any
     cursed item with the `breathing` tag, then music, ticking, rattle),
   - `thermal`: `cold_spot` if any cursed item, `warm_blob` if the box is a rat box, else `neutral`,
   - `uv`: list of reveals: one rule text of a cursed item inside (chosen by seed), or a collector
     stamp if any valuable/jackpot item is inside, or nothing.
   Rat boxes: 6% of junk-only boxes are rat boxes (data).
2. **Scan mode**: with a box on the workbench, interact → camera eases to a bench view; the box can be
   rotated; the selected tool is held in the right hand. Exit with back.
3. **Stethoscope** (start tool, `assets/props/tools/stethoscope`): hold `use_tool` on a box face for
   1.5 s; play the matching sound (`data/scan_sounds.json` maps signature to audio file) through a
   low-pass "inside the box" filter; subtitle describes it ("[faint ticking]", "[slow breathing]").
4. **Thermal scanner** (thermal scanner model; its screen is a separate mesh): render a heat view of
   the box into a ViewportTexture shown on the scanner's screen: a cold-blue blob for `cold_spot`, an
   orange moving blob for rats, otherwise flat colours. A colour-blind-friendly palette option
   (setting from M01 Accessibility: add "Thermal palette: classic / high contrast").
5. **UV lamp** (UV flashlight model): purple SpotLight; reveal decals on the box (`uv` reveals) only
   inside the beam (shader mask). Rule text uses Caveat in a smeared "invisible ink" style.
6. **Rats**: opening a rat box triggers a short scare (rats sound, quick scurry particles, the box
   contents are junk). Harmless; no Mark.
7. Tools come from `RunState.tools`. Until the shop exists (M11), debug grants tools.
8. Debug: give all tools, show box signatures overlay.

## Acceptance criteria
- [ ] All signatures match contents (no false positives except the designed rat box).
- [ ] The thermal screen reads clearly at 1280 x 800 and in a 720p capture.
- [ ] UV writing is only visible inside the beam.
- [ ] Each scan takes no more than 2 seconds of player time.
- [ ] Tools can be switched with number keys, scroll and RB/LB.

## Tests
- Signature mapping for all combinations of item tags.
- Determinism of UV reveal choice per seed.
- Rat box frequency over 10,000 boxes within ±1% of data.

## Human playtest
Scan 30 boxes. Is each tool worth using? Does breathing through the stethoscope give you chills?
Could a viewer tell what the thermal screen shows?

## Out of scope
Buying tools (M11), cursed rules (M07).
