# DEAD STORAGE: Credits and Third-Party Notices

Updated December 16, 2026. This is not legal advice. Before release, open the license file in each download and confirm nothing has changed.

Godot's docs say a credits screen, a "Third-party licenses" menu, or a license text file shipped next to the game all satisfy these notices. Pick one.

---

## 1. Required attributions (must ship with the game)

### 3D model: bolt cutters
"Low Poly Psx Bolt Cutters" by SaukrDev
Source: https://sketchfab.com/3d-models/low-poly-psx-bolt-cutters-d564c26e4cfa4c66ae4bc508ad825601
License: Creative Commons Attribution 4.0 (CC BY 4.0), https://creativecommons.org/licenses/by/4.0/
Changes: [write "none", or what you changed, e.g. "re-textured and rescaled"]

### Font: Special Elite
Special Elite, Copyright (c) 2010 by Brian J. Bonislawsky DBA Astigmatic (AOETI). All rights reserved.
Licensed under the Apache License, Version 2.0: http://www.apache.org/licenses/LICENSE-2.0
Ship the LICENSE.txt that comes in the Google Fonts download alongside the game.

### Font: Caveat (handwritten rule tags)
Caveat by Pablo Impallari (Impallari Type), Copyright 2014 The Caveat Project Authors (https://github.com/googlefonts/caveat)
Licensed under the SIL Open Font License, Version 1.1: https://openfontlicense.org
Ship the OFL.txt from the Google Fonts download alongside the game, and match the copyright line
above to the one in that file (older copies say "Copyright 2015 Google Inc.").
Download: https://fonts.google.com/specimen/Caveat

### Engine: Godot Engine (MIT)
This game uses Godot Engine, available under the following license:

Copyright (c) 2014-present Godot Engine contributors.
Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

Godot's third-party components (FreeType, ENet, mbed TLS and others):
Portions of this software are copyright (c) [year] The FreeType Project (www.freetype.org). All rights reserved.
Build the rest of this list at runtime from Engine.get_copyright_info() and Engine.get_license_info()
so it always matches the Godot 4.8 export template you ship.

### PS1 shaders
Written for this project (spec M00b), so no third-party notice is needed.
Only if the fallback is used: add the MIT notice for "PSX Visuals - GD4 Port" by scolastico
(https://github.com/scolastico/psx_visuals_gd4), copying the copyright line from its LICENSE file
followed by the same MIT permission and warranty text as above.

### Icons: SunGraphica (CC BY 4.0)
Icons from "Creepy Game UI" by SunGraphica (https://sungraphica.itch.io/unknown-ui-maker-demo),
licensed CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/). [List your changes, for example
"resized and recoloured", or delete this sentence if you made none.]

### Sound: roll-up door slam stand-in (CC BY 3.0)
"hugeslidingdoorslamecm800.wav" by UATaudio (https://freesound.org/s/31154/), licensed CC BY 3.0
(https://creativecommons.org/licenses/by/3.0/). Converted to 48 kHz WAV. Only while
`assets/audio/sfx/facility/door_rollup_slam_01.wav` is still this file; check the exact wording
with the "Get attribution text" button on the Freesound page. Delete this entry if a ZapSplat file
replaces it.

### Development tools (not shipped, so no notice needed)
Godot AI by hi-godot (MIT), https://github.com/hi-godot/godot-ai
This is an editor plugin. In every export preset, exclude its addons folder (e.g. addons/godot_ai/*)
so it doesn't ship. If it ever ships inside the game, add its MIT notice here.

---

## 2. Tool models from Sketchfab (keep these credits for as long as the models are in the game)

CC BY 4.0 allows commercial use with no time limit, as long as the credit ships with the game.
If you later replace a model, delete its entry.

### Thermal scanner
"FLIR E5" by rubiez
Source: https://sketchfab.com/3d-models/flir-e5-c5c37e8cd607424fbdb06c7ae2924924
License: CC BY 4.0, https://creativecommons.org/licenses/by/4.0/
Changes: Brand logos, model number and regulatory label removed from the textures.
Note: the title above is the original work's name and stays in the credit. In the game, the store
page and the trailer, call the item something generic, such as "Thermal Scanner".

### UV lamp
"[Model title]" by [author]  (paste the attribution text from Sketchfab's download pop-up)
Source: https://sketchfab.com/3d-models/uv-flashlight-5b376c2ceb6a45c1bbe6e0a1d7ffcbb2
License: CC BY 4.0, https://creativecommons.org/licenses/by/4.0/
Changes: [none / what you changed]

(The stethoscope is under Sketchfab's free Standard license, which needs no credit.
It is listed in section 3.)

---

## 3. No credit required (optional thank-yous)

The license or page for each of these says attribution is not required. Credit is still a nice gesture.

- Pizza Doggy: PSX Mega Pack, PSX Mega Pack II, PSX Tech, PSX Textures, ROT: Horror Audio Bundle, Echoes: Audio Super Kit, Rust & Blood, Mystery Package vol. 7 and the rest of the ALL IN ONE bundle (https://pizzadoggy.itch.io)
- Sonniss: GDC 2026 Game Audio Bundle; royalty-free and no attribution required (https://sonniss.com)
- ZapSplat: sound effects downloaded with a Premium subscription need no credit (https://www.zapsplat.com). Files downloaded on the free plan DO need a credit: move them to section 1 if you have any.
- simpleOnes: Self Storage Facility Kit (https://simpleones.itch.io/self-storage-kit)
- Vuena: PSX Retro Horror Props Kit (https://vuena.itch.io/psx-retro-horror-props-kit)
- FaultyMcNulty: Horror Props Free Pack 2, including the music box (https://faultymcnulty.itch.io/horror-props-free-pack-2)
- Stethoscope model, Sketchfab free Standard license; no credit required, but don't share the raw file (https://sketchfab.com/3d-models/stethoscope-7fbf6835f13346f589bf679afa606823)
- AssetsFactory: Free Realistic Cardboard Boxes (https://assetsfactory.itch.io/free-realistic-cardboard-boxes)
- Drillimpact: PSX First Person Arms, CC0 (https://drillimpact.itch.io/psx-first-person-arms-free)
- Dragon1Freak: PSX Cardboard Boxes, CC0 (https://dragon1freak.itch.io/psx-cardboard-boxes)
- Elbolilloduro: PSX Characters; the page says no attribution is required (https://elbolilloduro.itch.io/characters-psx)
- Quaternius: Universal Animation Library 2, CC0 (https://quaternius.com)
- Kenney: Impact Sounds, Input Prompts, Crosshair Pack, CC0 (https://kenney.nl)
- TextureCan: paper and cardboard textures, CC0 (https://texturecan.com)
- Screwy Lightbulb: Paper Textures, CC0, if used (https://screwylightbulb.itch.io/paper-textures)
- Poly Haven: textures, CC0 (https://polyhaven.com)

---

## 4. Not confirmed yet: check the license file in your download

I couldn't see the full terms for these. If any license asks for credit, move it to section 1.

- ddoubleddevils: Polite Paintings
- Neko Ninja Labs: PSX Flashlight (LICENSE.txt in the download)
- Ovani Sound: Sound FX Starter Pack Vol. 1 (via GameDev.tv)
- Pizza Doggy: "Game Asset License Agreement.pdf" (the creator says credit is appreciated, not required)

---

## 5. Short version for the in-game credits screen

Bolt cutters model: "Low Poly Psx Bolt Cutters" by SaukrDev, CC BY 4.0
Thermal scanner model: "FLIR E5" by rubiez, CC BY 4.0 (modified)
UV lamp model: "[title]" by [author], CC BY 4.0
Special Elite font by Astigmatic, Apache License 2.0
Caveat font by Pablo Impallari, SIL Open Font License 1.1
Made with Godot Engine (MIT). Full license text in Third-Party Licenses.
Icons by SunGraphica, CC BY 4.0
Door slam sound by UATaudio (freesound.org), CC BY 3.0   <- only while the stand-in is in the game

Art and audio: Pizza Doggy, simpleOnes, Vuena, FaultyMcNulty, Elbolilloduro, ddoubleddevils,
Neko Ninja Labs, AssetsFactory, Drillimpact, Dragon1Freak, Quaternius,
Kenney, Poly Haven, TextureCan, Sonniss, Ovani Sound, ZapSplat
