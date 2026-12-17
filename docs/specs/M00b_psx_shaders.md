# M00b: Our own PSX shaders

**Codex:** GPT-6.2 Sol, High · **Depends on:** M00

## Goal
Write the game's PS1 look from scratch as our own code, so there is no third-party shader dependency
and one setting controls the whole effect.

## Player-facing result
A test scene looks like a PS1 game at 640 x 360: vertices wobble slightly when the camera moves,
textures warp on big surfaces, colours are dithered, lighting is soft and per-vertex, and distant
things fade into fog. One slider, "PS1 effects intensity", turns all of it up or down. Rule tags and
paper stay perfectly readable.

## Build this
1. **Write everything from scratch.** Do not copy shader code from websites, repos or asset packs.
   Comment *why* each trick exists. If you based a technique on a public description, name it in
   your summary.
2. **Material shaders** in `src/render/shaders/`:
   - `psx_lit.gdshader` (spatial):
     - Vertex snapping in clip space to a grid tied to the internal resolution, scaled by the global
       uniform `psx_snap_strength` (0 = off).
     - Affine texture mapping, blended with perspective-correct mapping by `psx_affine_strength`
       (0 = off).
     - `render_mode vertex_lighting` for Gouraud shading. Allow shadows from the one shadow-casting
       light (AGENTS.md section 8).
     - Albedo texture times albedo colour times vertex colour, with nearest filtering, repeat and no
       mipmaps.
     - Per-vertex distance fog from the global uniforms `psx_fog_color`, `psx_fog_start` and
       `psx_fog_end`.
   - Variants (shader defines or small wrapper shaders): `cutout` (alpha scissor), `double_sided`
     (cull disabled), `unlit` (emissive things like lamp shades and signs).
   - `readable` variant for rule tags, lot sheets, receipts, the clipboard page and the catalog: **no
     vertex snapping, no affine warp, no dither**, so text stays sharp (GDD section 11).
3. **Post-process** `psx_post.gdshader`, applied to the `GameViewport` output only, never to the
   `UILayer`:
   - Reduce colour to 15-bit (5 bits per channel), with a 4 x 4 ordered (Bayer) dither applied before
     quantising, scaled by `psx_dither_strength`.
4. **Global shader uniforms** for every strength, fog value and the snap resolution, declared in
   `project.godot` (this spec allows that edit).
5. **`PsxLook`** (`src/render/psx_look.gd`, registered as an autoload): the single control point.
   It maps the Accessibility setting "PS1 effects intensity" (0 to 100) to the snap, affine and
   dither uniforms with `RenderingServer.global_shader_parameter_set`, and updates the snap
   resolution when the internal resolution changes. Until M01 adds the setting, default to 100.
6. **`PsxMaterializer`** (`src/render/psx_materializer.gd`): given a scene root, replace every
   `StandardMaterial3D` / `ORMMaterial3D` surface with a `ShaderMaterial` using the right variant:
   copy the albedo texture, albedo colour, vertex-colour use and UV1 scale and offset; pick `cutout`
   for alpha scissor or alpha, `double_sided` for disabled culling, `unlit` for unshaded materials.
   Ignore normal, roughness and metallic maps. Cache one `ShaderMaterial` per source material so
   draw calls stay low. Never edit imported files. A node in the group `psx_readable` gets the
   `readable` variant.
7. **Test scene** `src/debug/psx_test.tscn`: a 20 x 20 m textured floor (Pizza Doggy texture, to show
   affine warp), five props, one Elbolilloduro character, a lamp (omni light), the flashlight (spot
   light), a dark corner, fog visible at distance, and a paper tag with rule text. Debug panel with a
   slider for each uniform and the intensity setting.
8. **Reference images:** the human may attach screenshots from `docs/reference/` showing the target
   look. Take only what the prompt says from them (AGENTS.md section 7).

## Acceptance criteria
- [ ] At intensity 100 the look matches the GDD (section 12): wobble, warp, dither, 15-bit colour,
      fog. At intensity 0: clean low-resolution image, no wobble, no dither.
- [ ] The paper tag's text is sharp and readable at every intensity.
- [ ] The UI layer is never affected by the post-process.
- [ ] `PsxMaterializer` keeps every colour texture (no pink or missing textures) on the test props
      and the character.
- [ ] No visible FPS loss compared with standard materials in the test scene (debug FPS counter).
- [ ] Your summary includes screenshots at intensity 0, 50 and 100.

## Tests
- Materializer mapping: textured `StandardMaterial3D` becomes `psx_lit` with the same texture;
  alpha becomes `cutout`; culling disabled becomes `double_sided`; unshaded becomes `unlit`; a
  `psx_readable` node becomes `readable`; the same source material maps to the same cached result.
- `PsxLook` intensity mapping (0, 50, 100) gives the expected uniform values.

## Human playtest
Walk the test scene for 5 minutes at intensity 100. Any motion sickness? Does it look like your
reference? Pick the default strengths and write them in `docs/playtest/m00b.md`.

## Fallback
If the look is still wrong after two rounds of fixes, stop. The human installs **PSX Visuals – GD4
Port** (MIT, Godot Asset Library) into `addons/`; keep `PsxLook` as the single control point and
point it at that plugin's shader globals. The human adds its MIT notice to `CREDITS.md`.

## Out of scope
Fluorescent flicker, per-scene lighting and colour tuning (M12).
