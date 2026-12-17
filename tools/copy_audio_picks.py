#!/usr/bin/env python3
"""
DEAD STORAGE: copy the picked sounds out of your audio packs into assets/audio/.

Usage (Linux/macOS):
    python3 copy_audio_picks.py --assets ~/path/to/DEAD-STORAGE/assets
    python3 copy_audio_picks.py --assets ... --downloads ~/Downloads   (default is ~/Downloads)
    python3 copy_audio_picks.py --check      only checks that every pick is in your packs

Needs Python 3.8+ and ffmpeg (sudo apt install ffmpeg). Reads the zips in place; you
don't have to unzip anything. Never overwrites a file that already exists, unless you pass
--force. Files you delete stay deleted on later runs, and stand-ins you replace with your own
(ZapSplat) files are never overwritten, not even with --force. AUDIO_SOURCES.csv in assets/audio
lists where every file came from.

Modes in the table below:
    copy            copy the file as it is (Pizza Doggy and Kenney OGGs are already game-ready)
    wav             short sound: WAV, 48 kHz, 16-bit (an OGG source is copied as it is)
    standin         stand-in for a gap: always WAV, so a ZapSplat WAV with the same name replaces it
    ogg             whole file to OGG (for files that are already loops)
    loop:L[:F[:S]]  cut a seamless L-second loop from a long recording, starting S seconds in,
                    with an F-second crossfade at the seam; saved as OGG
    clip:S:L        cut L seconds starting at S, saved as WAV
    +mono           add to any mode for sounds placed in 3D (knocks, creaks, dog)
"""

import argparse
import csv
import glob
import json
import os
import shutil
import subprocess
import sys
import tempfile
import zipfile

# ---------------------------------------------------------------------------
# Packs: where each one lives in your Downloads folder, and the folder inside the zip
# ---------------------------------------------------------------------------
PACKS = {
    "echoes":    ("Echoes - Audio Super Kit*.zip", "Echoes - Audio Super Kit/Audio/",
                  "Pizza Doggy: Echoes Audio Super Kit (Game Asset License Agreement)"),
    "rot":       ("ROT - Horror Audio Bundle*.zip", "ROT - Horror Audio Bundle/Audio/",
                  "Pizza Doggy: ROT Horror Audio Bundle (Game Asset License Agreement)"),
    "rustblood": ("Rust & Blood - SFX Library*.zip", "Rust & Blood - SFX Library/Audio/Sound Effects/",
                  "Pizza Doggy: Rust & Blood (Game Asset License Agreement)"),
    "pd7":       ("Pizza Doggy's Mystery Package vol. 7*.zip",
                  "Pizza Doggy's Mystery Package vol. 7/Special Ambiences/",
                  "Pizza Doggy: Mystery Package vol. 7 (Game Asset License Agreement)"),
    "ovani":     ("Sound FX Starter Pack Vol. 1*.zip", "Sound FX Starter Pack Vol. 1/",
                  "Ovani Sound: Sound FX Starter Pack Vol. 1 (royalty-free)"),
    "kenney":    ("kenney_impact-sounds*.zip", "Audio/", "Kenney: Impact Sounds (CC0)"),
    "sonniss1":  ("Sonniss.com-GDC2026-GameAudioBundle1of5*.zip", "",
                  "Sonniss GDC 2026 bundle (royalty-free, no attribution)"),
    "sonniss2":  ("Sonniss.com-GDC2026-GameAudioBundle2of5*.zip", "",
                  "Sonniss GDC 2026 bundle (royalty-free, no attribution)"),
    "sonniss4":  ("Sonniss.com-GDC2026-GameAudioBundle4of5*.zip", "",
                  "Sonniss GDC 2026 bundle (royalty-free, no attribution)"),
    "sonniss5":  ("Sonniss.com-GDC2026-GameAudioBundle5of5*.zip", "",
                  "Sonniss GDC 2026 bundle (royalty-free, no attribution)"),
    "uat":       ("31154__uataudio__hugeslidingdoorslamecm800.wav", None,
                  "UATaudio, Freesound #31154, CC BY 3.0: CREDIT REQUIRED (remove this row's "
                  "file and credit if a ZapSplat file replaces it)"),
}

# ---------------------------------------------------------------------------
# The picks:  destination (under assets/audio, no extension) | mode | pack | file in pack
# Variants are numbered _01, _02 ... The game plays a random variant each time.
# To skip a pick, put # in front of its line.
# ---------------------------------------------------------------------------
PICKS = r"""
# ======================= AMBIENCE (loops) =======================
ambience/lot_traffic_01            | ogg          | ovani    | Environment/Suburb Ext Distant Traffic Loop.wav
ambience/lot_traffic_02            | copy         | echoes   | Ambiences/ambience_d28_outdoors_loop.ogg
ambience/wind_01                   | ogg          | ovani    | Environment/Wind Loop.wav
ambience/wind_metal_rattle_01      | loop:90      | sonniss5 | The Noisery - City Rain/WINDInt_Wind Strong Metal Rattle_The Noisery_City Rain.wav
ambience/rain_01                   | ogg          | ovani    | Environment/Rain Urban Loop.wav
ambience/rain_02                   | ogg          | ovani    | Environment/Rainy City Alley Loop.wav
ambience/rain_03                   | loop:90      | sonniss5 | The Noisery - City Rain/RAINInt_Rain Light Interior Hail Storm_The Noisery_City Rain.wav
ambience/rain_04                   | loop:90      | sonniss4 | Sonic Bat - Stormy Night Ambience/SBsna_City Block Square Storm 003.wav
ambience/hum_electric_01           | loop:60      | sonniss1 | 344 Audio - East Coast America Vol. 1/AMBSubn_Electricity Hum, Lightbulb,  Coil Pickup 01_344 Audio_East Coast America.wav
ambience/backroom_tone_01          | ogg          | sonniss2 | Epic Stock Media - Strange Game Ambient Loops 3/AMBRoom_Factory Loop Heavy Machinery Tonal Roomtone Dark Wind Vent_ESM_SGA3.wav
ambience/backroom_tone_02          | loop:60      | sonniss2 | Cinematic Sound Design - Sci-Fi Drones/Dark Industrial Ambience.wav
ambience/freezer_hum_01            | ogg          | rot      | Sound Effects/Machines & Electronics/old_machine_mx_1_loop.wav
ambience/freezer_hum_02            | ogg          | rot      | Sound Effects/Machines & Electronics/machine_mx_1_loop.wav
ambience/freezer_hum_03            | copy         | echoes   | SFX/Machines/machine_8_loop.ogg
ambience/fire_01                   | ogg          | sonniss2 | Epic Stock Media - Synthesized Nature Loops and Sounds/FIREBurn_Loop Elements Fire Crackling Crunchy Flame Burn 03_ESM_SNLS.wav
ambience/fire_02                   | loop:60      | sonniss1 | 344 Audio - Haunting Ambiences Vol. 5/FIRECrkl_Fire Crackling, Popping, Witch's Cauldron_344 Audio_Haunting Ambiences Vol 5.wav
ambience/radio_static_01           | ogg          | rot      | Sound Effects/Machines & Electronics/radio_static_mx_1_loop.wav
ambience/radio_static_02           | copy         | echoes   | SFX/Electronics/static_loop_1.ogg
ambience/radio_static_03           | loop:45      | sonniss2 | Epic Stock Media - Fake Advertisements and Radio Sound Effects Audio Construction Kit/COMStatic_Radio Ham Loop Static Hum Active Powered On Garbled Noise 01_ESM_FA.wav
ambience/clock_tick_01             | loop:60:0.25 | sonniss1 | 344 Audio - Antique Clocks/CLOCKTick_Crooked Antique Clock_344 Audio_Antique Clocks.wav
ambience/clock_tick_02             | loop:60:0.25 | sonniss1 | 344 Audio - Antique Clocks/CLOCKTick_You're Running Late _344 Audio_Antique Clocks.wav
ambience/birds_dawn_01             | loop:60      | sonniss1 | 344 Audio - East Coast America Vol. 1/AMBSubn_Ambience, Forest Crickets, Birds, Connecticut 02_344 Audio_East Coast America.wav
ambience/night_exterior_01         | ogg          | rot      | Ambiences/Module-2/ambience_natural_mx_1_loop.wav
ambience/night_exterior_02         | ogg          | rot      | Ambiences/Module-2/ambience_natural_mx_2_loop.wav
ambience/dread_01                  | loop:120     | pd7      | void_mp_emh_1.wav
ambience/dread_02                  | loop:120     | pd7      | pressure_mp_emh_1.wav
ambience/dread_03                  | copy         | rot      | Ambiences/Module-1/ambience_pressure_mx_1_loop.ogg
ambience/dread_04                  | copy         | rot      | Ambiences/Module-1/ambience_it_is_getting_closer_mx_1_loop.ogg
ambience/cursed_awake_01           | copy         | rot      | Ambiences/Module-1/ambience_whispers_mx_1_loop.ogg
ambience/cursed_awake_02           | copy         | rot      | Ambiences/Module-1/ambience_it_sees_you_mx_1_loop.ogg
ambience/party_line_voices_01      | copy         | rot      | Ambiences/Module-1/ambience_voices_mx_1_loop.ogg
ambience/collector_presence_01     | copy         | rot      | Ambiences/Module-1/ambience_the_other_side_mx_1_loop.ogg

# ======================= FACILITY AND LOT =======================
sfx/facility/footstep_gravel_01    | copy | rustblood | Player/Footsteps/Gravel/footstep_gravel_ufx_1.ogg
sfx/facility/footstep_gravel_02    | copy | rustblood | Player/Footsteps/Gravel/footstep_gravel_ufx_2.ogg
sfx/facility/footstep_gravel_03    | copy | rustblood | Player/Footsteps/Gravel/footstep_gravel_ufx_3.ogg
sfx/facility/footstep_gravel_04    | copy | rustblood | Player/Footsteps/Gravel/footstep_gravel_ufx_4.ogg
sfx/facility/footstep_gravel_05    | copy | rustblood | Player/Footsteps/Gravel/footstep_gravel_ufx_5.ogg
sfx/facility/footstep_concrete_01  | copy | echoes | SFX/Player/Footsteps/footstep_concrete_a_1.ogg
sfx/facility/footstep_concrete_02  | copy | echoes | SFX/Player/Footsteps/footstep_concrete_a_2.ogg
sfx/facility/footstep_concrete_03  | copy | echoes | SFX/Player/Footsteps/footstep_concrete_a_3.ogg
sfx/facility/footstep_concrete_04  | copy | echoes | SFX/Player/Footsteps/footstep_concrete_a_4.ogg
sfx/facility/footstep_concrete_05  | copy | echoes | SFX/Player/Footsteps/footstep_concrete_a_5.ogg
sfx/facility/footstep_concrete_06  | copy | echoes | SFX/Player/Footsteps/footstep_concrete_a_6.ogg
sfx/facility/footstep_concrete_07  | copy | echoes | SFX/Player/Footsteps/footstep_concrete_a_7.ogg
sfx/facility/footstep_concrete_08  | copy | echoes | SFX/Player/Footsteps/footstep_concrete_a_8.ogg
sfx/facility/footstep_metal_01     | copy | rustblood | Player/Footsteps/Metal/footstep_metal_ufx_1.ogg
sfx/facility/footstep_metal_02     | copy | rustblood | Player/Footsteps/Metal/footstep_metal_ufx_2.ogg
sfx/facility/footstep_metal_03     | copy | rustblood | Player/Footsteps/Metal/footstep_metal_ufx_3.ogg
sfx/facility/footstep_metal_04     | copy | rustblood | Player/Footsteps/Metal/footstep_metal_ufx_4.ogg
sfx/facility/footstep_metal_05     | copy | rustblood | Player/Footsteps/Metal/footstep_metal_ufx_5.ogg
sfx/facility/footstep_metal_06     | copy | rustblood | Player/Footsteps/Metal/footstep_metal_ufx_6.ogg
sfx/facility/footstep_metal_07     | copy | rustblood | Player/Footsteps/Metal/footstep_metal_ufx_7.ogg
sfx/facility/door_rollup_slam_01   | standin      | uat      | 31154__uataudio__hugeslidingdoorslamecm800.wav
sfx/facility/padlock_open_01       | standin      | echoes   | SFX/Doors & Drawers/heavy_door_lock-unlock_1.ogg
sfx/facility/padlock_fiddle_01     | wav          | sonniss1 | 344 Audio - Antique Small Metals/METLMvmt_  Tinkering Antique Lock_344 Audio_Antique Small Metals.wav
sfx/facility/latch_01              | wav          | sonniss2 | Epic Stock Media - HD Lock And Mechanism Sound Design Kit/MECHLtch_Click Deep Mechanism Latch Button Nearfield Thunk 02_ESM_HDLM.wav
sfx/facility/padlock_drop_01       | copy | kenney | impactMetal_light_000.ogg
sfx/facility/padlock_drop_02       | copy | kenney | impactMetal_light_001.ogg
sfx/facility/padlock_drop_03       | copy | kenney | impactMetal_light_002.ogg
sfx/facility/bolt_cutters_cut_01   | standin      | rustblood | Impact & Break/Metal/break_metal_ufx_1.ogg
sfx/facility/gate_01               | standin      | rot      | Sound Effects/Doors & Gates/rusty_gate_mx_1.ogg
sfx/facility/car_pass_01           | wav          | sonniss5 | SoundBits - Pass-By - Trains, Trucks & Cars 2/VEHFrght_Freight Truck Pass By 22_SNDBTS_PB-TTC2.wav
sfx/facility/car_pass_02           | wav          | sonniss5 | SoundBits - Pass-By - Trains, Trucks & Cars 2/AMBTraf_Traffic Multiple Cars Passing By 25_SNDBTS_PB-TTC2.wav
sfx/facility/train_distant_01      | wav          | sonniss5 | SoundBits - Pass-By - Trains, Trucks & Cars 2/TRNMisc_Pass By Train 41_SNDBTS_PB-TTC2.wav

# ======================= BACKROOM =======================
sfx/backroom/light_switch_01       | copy | echoes | SFX/Buttons & Levers/button_1.ogg
sfx/backroom/light_switch_02       | copy | echoes | SFX/Buttons & Levers/button_5.ogg
sfx/backroom/light_switch_03       | copy | echoes | SFX/Buttons & Levers/button_10.ogg
sfx/backroom/light_switch_04       | copy | echoes | SFX/Buttons & Levers/button_20.ogg
sfx/backroom/breaker_trip_01       | copy | echoes | SFX/Buttons & Levers/lever_1.ogg
sfx/backroom/breaker_trip_02       | copy | echoes | SFX/Buttons & Levers/lever_2.ogg
sfx/backroom/breaker_reset_01      | copy | rot    | Sound Effects/Buttons & Levers/lever_mx_1.ogg
sfx/backroom/breaker_reset_02      | copy | echoes | SFX/Buttons & Levers/lever_3.ogg
sfx/backroom/breaker_spark_01      | copy | rot    | Sound Effects/Misc/electric_shock_mx_1.ogg
sfx/backroom/chute_slide_01        | copy | echoes | SFX/Misc/slide_1.ogg
sfx/backroom/chute_slide_02        | copy | echoes | SFX/Misc/slide_2.ogg
sfx/backroom/chute_slide_03        | copy | echoes | SFX/Misc/slide_4.ogg
sfx/backroom/chute_flap_01         | copy | echoes | SFX/Misc/slide_1_close.ogg
sfx/backroom/incinerator_ignite_01 | wav  | ovani  | Steampunk/Steampunk Gas Ignite.wav
sfx/backroom/incinerator_door_01   | wav  | ovani  | Community Requests/Stoke Coal Oven.wav
sfx/backroom/incinerator_whoosh_01 | wav  | sonniss2 | Epic Stock Media - Elemental Mutation Whooshes and Impacts/FIREWhsh_Whoosh Fire Deep Growl Monster Saturated Crisp 03_ESM_EMWI.wav
sfx/backroom/freezer_open_01       | standin | rustblood | Player/Interactions/Chests & Storage/plastic_container_open_small_ufx_1.ogg
sfx/backroom/freezer_close_01      | standin | rustblood | Player/Interactions/Chests & Storage/wooden_container_close_large_ufx_1.ogg
sfx/backroom/locker_open_01        | standin | echoes | SFX/Doors & Drawers/drawer_1_open.ogg
sfx/backroom/locker_close_01       | standin | echoes | SFX/Doors & Drawers/drawer_1_close.ogg
sfx/backroom/drawer_open_01        | copy | echoes | SFX/Doors & Drawers/drawer_2_open.ogg
sfx/backroom/drawer_close_01       | copy | echoes | SFX/Doors & Drawers/drawer_2_close.ogg
sfx/backroom/drawer_close_02       | copy | echoes | SFX/Doors & Drawers/drawer_3_close.ogg
sfx/backroom/punch_clock_01        | standin | sonniss2 | Epic Stock Media - HD Lock And Mechanism Sound Design Kit/MACHMech_Mechanism Counting Machine Interact Loose Container Short 01_ESM_HDLM.wav
sfx/backroom/door_unlock_01        | copy | echoes | SFX/Doors & Drawers/heavy_door_lock-unlock_1.ogg
sfx/backroom/door_open_01          | copy | echoes | SFX/Doors & Drawers/heavy_door_open-close_1.ogg
sfx/backroom/door_open_02          | copy | echoes | SFX/Doors & Drawers/door_1_open.ogg

# ======================= HANDLING ITEMS =======================
sfx/handling/drop_wood_01          | copy | kenney | impactWood_medium_000.ogg
sfx/handling/drop_wood_02          | copy | kenney | impactWood_medium_001.ogg
sfx/handling/drop_wood_03          | copy | kenney | impactWood_medium_002.ogg
sfx/handling/drop_wood_04          | copy | kenney | impactWood_medium_003.ogg
sfx/handling/drop_wood_05          | copy | kenney | impactWood_medium_004.ogg
sfx/handling/drop_metal_01         | copy | kenney | impactMetal_medium_000.ogg
sfx/handling/drop_metal_02         | copy | kenney | impactMetal_medium_001.ogg
sfx/handling/drop_metal_03         | copy | kenney | impactMetal_medium_002.ogg
sfx/handling/drop_metal_04         | copy | kenney | impactMetal_medium_003.ogg
sfx/handling/drop_metal_05         | copy | kenney | impactMetal_medium_004.ogg
sfx/handling/drop_glass_01         | copy | kenney | impactGlass_light_000.ogg
sfx/handling/drop_glass_02         | copy | kenney | impactGlass_light_001.ogg
sfx/handling/drop_glass_03         | copy | kenney | impactGlass_light_002.ogg
sfx/handling/drop_glass_04         | copy | kenney | impactGlass_light_003.ogg
sfx/handling/drop_glass_05         | copy | kenney | impactGlass_light_004.ogg
sfx/handling/drop_ceramic_01       | copy | kenney | impactPlate_medium_000.ogg
sfx/handling/drop_ceramic_02       | copy | kenney | impactPlate_medium_001.ogg
sfx/handling/drop_ceramic_03       | copy | kenney | impactPlate_medium_002.ogg
sfx/handling/drop_ceramic_04       | copy | kenney | impactPlate_medium_003.ogg
sfx/handling/drop_ceramic_05       | copy | kenney | impactPlate_medium_004.ogg
sfx/handling/drop_soft_01          | copy | kenney | impactSoft_medium_000.ogg
sfx/handling/drop_soft_02          | copy | kenney | impactSoft_medium_001.ogg
sfx/handling/drop_soft_03          | copy | kenney | impactSoft_medium_002.ogg
sfx/handling/drop_soft_04          | copy | kenney | impactSoft_medium_003.ogg
sfx/handling/drop_soft_05          | copy | kenney | impactSoft_medium_004.ogg
sfx/handling/drop_tin_01           | copy | kenney | impactTin_medium_000.ogg
sfx/handling/drop_tin_02           | copy | kenney | impactTin_medium_001.ogg
sfx/handling/drop_tin_03           | copy | kenney | impactTin_medium_002.ogg
sfx/handling/drop_tin_04           | copy | kenney | impactTin_medium_003.ogg
sfx/handling/drop_tin_05           | copy | kenney | impactTin_medium_004.ogg
sfx/handling/glass_break_01        | copy | rustblood | Impact & Break/Glass/impact_glass_ufx_1.ogg
sfx/handling/glass_break_02        | copy | rustblood | Impact & Break/Glass/impact_glass_ufx_2.ogg
sfx/handling/pickup_01             | copy | rustblood | Player/Interactions/item_pickup_ufx_1.ogg
sfx/handling/box_rummage_01        | standin | sonniss1 | 344 Audio - Antique Luggage/OBJLug_Rumaging Through Suitcase, Antique Suitcase_344 Audio_Antiques - Luggage_02.wav

# ======================= TOOLS =======================
sfx/tools/flashlight_click_01      | copy | echoes | SFX/Buttons & Levers/button_flashlight_1.ogg
sfx/tools/flashlight_click_02      | copy | echoes | SFX/Buttons & Levers/button_flashlight_2.ogg
sfx/tools/flashlight_click_03      | copy | echoes | SFX/Buttons & Levers/button_flashlight_3.ogg
sfx/tools/lantern_click_01         | copy | echoes | SFX/Buttons & Levers/button_flashlight_4.ogg
sfx/tools/lantern_click_02         | copy | echoes | SFX/Buttons & Levers/button_flashlight_5.ogg
sfx/tools/lantern_click_03         | copy | echoes | SFX/Buttons & Levers/button_flashlight_6.ogg
sfx/tools/listen_ticking_01        | loop:20:0.25:120 | sonniss1 | 344 Audio - Antique Clocks/CLOCKTick_Crooked Antique Clock_344 Audio_Antique Clocks.wav
sfx/tools/listen_breathing_01      | loop:20:2:60     | sonniss1 | 344 Audio - Haunting Ambiences Vol. 5/HMNBrth_Respirator, Specimen Breathing, Mad Scientist Lab_344 Audio_Haunting Ambiences Vol 5.wav
sfx/tools/listen_coins_01          | wav  | sonniss2 | Cinematic Sound Design - UI Interaction Elements/Ting Coins.wav
sfx/tools/scanner_on_01            | copy | echoes | SFX/Electronics/analog_computer_boot.ogg
sfx/tools/scanner_beep_01          | copy | rot    | Sound Effects/Machines & Electronics/retro_computer_beep_mx_1.ogg
sfx/tools/scanner_beep_02          | copy | rot    | Sound Effects/Machines & Electronics/retro_computer_beep_mx_2.ogg
sfx/tools/scanner_beep_03          | copy | rot    | Sound Effects/Machines & Electronics/retro_computer_beep_mx_3.ogg
sfx/tools/scanner_alert_01         | copy | echoes | SFX/Electronics/analog_computer_danger_alart_1 (loop).ogg
sfx/tools/scanner_hum_01           | copy | rustblood | Machinery & Electronics/electronics_noise_ufx_1_loop.ogg
sfx/tools/uv_hum_01                | copy | rustblood | Machinery & Electronics/electronics_noise_ufx_2_loop.ogg

# ======================= NIGHT EVENTS =======================
sfx/night/knock_wood_01            | copy | kenney | impactWood_heavy_000.ogg
sfx/night/knock_wood_02            | copy | kenney | impactWood_heavy_001.ogg
sfx/night/knock_wood_03            | copy | kenney | impactWood_heavy_002.ogg
sfx/night/knock_wood_04            | copy | kenney | impactWood_heavy_003.ogg
sfx/night/knock_wood_05            | copy | kenney | impactWood_heavy_004.ogg
sfx/night/knock_metal_01           | copy | kenney | impactMetal_heavy_000.ogg
sfx/night/knock_metal_02           | copy | kenney | impactMetal_heavy_001.ogg
sfx/night/knock_metal_03           | copy | kenney | impactMetal_heavy_002.ogg
sfx/night/knock_metal_04           | copy | kenney | impactMetal_heavy_003.ogg
sfx/night/knock_metal_05           | copy | kenney | impactMetal_heavy_004.ogg
sfx/night/thump_box_01             | copy | kenney | impactSoft_heavy_000.ogg
sfx/night/thump_box_02             | copy | kenney | impactSoft_heavy_001.ogg
sfx/night/thump_box_03             | copy | kenney | impactSoft_heavy_002.ogg
sfx/night/thump_box_04             | copy | kenney | impactSoft_heavy_003.ogg
sfx/night/thump_box_05             | copy | kenney | impactSoft_heavy_004.ogg
sfx/night/bang_distant_01          | copy | echoes | SFX/Impacts/impact_distant_1.ogg
sfx/night/bang_distant_02          | copy | echoes | SFX/Impacts/impact_distant_2.ogg
sfx/night/bang_distant_03          | copy | echoes | SFX/Impacts/impact_distant_3.ogg
sfx/night/bang_distant_04          | copy | echoes | SFX/Impacts/impact_distant_4.ogg
sfx/night/bang_distant_05          | copy | echoes | SFX/Impacts/impact_distant_5.ogg
sfx/night/fall_distant_01          | copy | echoes | SFX/Misc/fall_distant_1.ogg
sfx/night/creak_wood_01            | copy | echoes | SFX/Misc/crack_1_wood.ogg
sfx/night/creak_wood_02            | copy | echoes | SFX/Misc/crack_2_wood.ogg
sfx/night/creak_metal_01           | wav+mono     | sonniss5 | The Noisery - Moaning Metal/DSGNTonl_Metal Scrape Low Tonal LFE 4_The Noisery_Moaning Metal.wav
sfx/night/creak_metal_02           | clip:0:12+mono | sonniss5 | The Noisery - Moaning Metal/DSGNTonl_Designed Metal Bowed Screech Tonal Reverb 7_The Noisery_Moaning Metal.wav
sfx/night/dog_distant_01           | wav+mono     | sonniss1 | 344 Audio - Dog Vocalisations Vol. 1/ANMLDog_Dog Barks, Multiple, Indoors, Perspective,_344 Audio_Dog Vocalisations_02.wav
sfx/night/dog_distant_02           | wav+mono     | ovani    | Community Requests/Dog Yap.wav
sfx/night/thunder_01               | wav          | ovani    | Community Requests/Rolling Thunder.wav
sfx/night/entity_distant_01        | copy | rot | Sound Effects/Entities/unknown_entity_distant_mx_1.ogg
sfx/night/entity_distant_02        | copy | rot | Sound Effects/Entities/unknown_entity_distant_mx_3.ogg
sfx/night/entity_distant_03        | copy | rot | Sound Effects/Entities/unknown_entity_distant_mx_5.ogg
sfx/night/entity_distant_04        | copy | rot | Sound Effects/Entities/unknown_entity_distant_mx_8.ogg

# ======================= CURSED ITEMS =======================
sfx/items/music_box_wind_01        | wav  | sonniss4 | Sonic Bat - Music Boxes/SBmb_Music Box C Wind Up 006.wav
sfx/items/music_box_melody_01      | wav  | sonniss4 | Sonic Bat - Music Boxes/SBmb_Music Box A 013.wav
sfx/items/music_box_melody_02      | wav  | sonniss4 | Sonic Bat - Music Boxes/SBmb_Music Box B 028.wav
sfx/items/music_box_melody_03      | wav  | sonniss4 | Sonic Bat - Music Boxes/SBmb_Music Box C 059.wav
sfx/items/phone_pickup_01          | wav  | sonniss1 | 344 Audio - Antique Telephone/COMTelph_Antique Telephone Pick Up & Drop Ear Piece_344 Audio_Antiques - Telephone_05.wav
sfx/items/phone_drop_01            | wav  | sonniss1 | 344 Audio - Antique Telephone/COMTelph_Antique Telephone Ear Piece Falling Down_344 Audio_Antiques - Telephone_03.wav
sfx/items/phone_dial_01            | wav  | sonniss1 | 344 Audio - Antique Telephone/COMTelph_Antique Telephone Rotary Dial Number  9_344 Audio_Antiques - Telephone.wav
sfx/items/radio_power_01           | wav  | sonniss4 | Sonic Bat - Vintage Radio/SBvr_Power Button 003.wav
sfx/items/radio_dial_01            | wav  | sonniss4 | Sonic Bat - Vintage Radio/SBvr_Mode Select Wheel 006.wav
sfx/items/radio_tune_01            | clip:5:15 | sonniss4 | Sonic Bat - Vintage Radio/SBvr_AM EQ Sweeping 002.wav
sfx/items/mannequin_creak_01       | wav+mono | sonniss1 | 344 Audio - Cinema Experience Vol. 1/FOLYProp_Sitting Down, Creaky Seat, Squeaks 3_344 Audio_CInema Experience.wav
sfx/items/mannequin_creak_02       | wav+mono | sonniss2 | Epic Stock Media - HD Game Materials/ICEFric_Dry Ice High Metal Squeal Groan Bright Squeak Dissonant Short 13_ESM_HDGM.wav
sfx/items/planchette_slide_01      | standin+mono | sonniss2 | Epic Stock Media - HD Game Materials/WOODFric_Wood Shaker Microphone Head Roll Table Alternate Grainy 05_ESM_HDGM.wav
sfx/items/gasmask_breath_01        | loop:30:2:10 | sonniss1 | 344 Audio - Haunting Ambiences Vol. 5/HMNBrth_Respirator, Specimen Breathing, Mad Scientist Lab_344 Audio_Haunting Ambiences Vol 5.wav
sfx/items/cloth_rustle_01          | wav  | sonniss2 | Epic Stock Media - Fantasy Game 2 - Sound Kit for Enchanted Realms/CLOTHFlp_Action Inventory Open Flip Cloth Canvas Bag Slide Light 02_ESM_FG2.wav
sfx/items/cloth_rustle_02          | copy | echoes | SFX/Player/Misc/inventory_open.ogg
sfx/items/cloth_rustle_03          | copy | echoes | SFX/Player/Misc/inventory_close.ogg
sfx/items/suitcase_open_01         | wav  | sonniss1 | 344 Audio - Antique Luggage/OBJLug_Suitcase Opening and Closing, Antique Suitcase_344 Audio_Antiques - Luggage_01.wav
sfx/items/suitcase_lock_01         | wav  | sonniss1 | 344 Audio - Antique Luggage/OBJLug_Suitcase Being Locked, Antique Suitcase 1_344 Audio_Antiques - Luggage.wav
sfx/items/book_pages_01            | wav  | sonniss1 | 344 Audio - Antique Books/PAPRMisc_Antique Books Flicking Through Pages 11_344 Audio_Antiques - Books.wav
sfx/items/books_fall_01            | wav  | sonniss1 | 344 Audio - Antique Books/PAPRMisc_Pile Of Antique Books Falling Over 8_344 Audio_Antiques - Books.wav
sfx/items/tag_flip_01              | wav  | sonniss2 | Epic Stock Media - Board Game - Sound Set Kit for Tabletop and Digital Games/PAPRHndl_Game Play Cards Dry Show Flip Toss Disgard Near 12_ESM_BG.wav

# ======================= SCARES =======================
sfx/scare/stinger_01               | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_stinger_mx_1.ogg
sfx/scare/stinger_02               | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_stinger_mx_2.ogg
sfx/scare/stinger_03               | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_stinger_mx_3.ogg
sfx/scare/stinger_04               | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_stinger_mx_4.ogg
sfx/scare/stinger_05               | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_stinger_mx_5.ogg
sfx/scare/stinger_06               | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_stinger_mx_6.ogg
sfx/scare/stinger_07               | copy | echoes | # Bonus Content/Pure Horror/One-shots/stinger_ph_1.ogg
sfx/scare/stinger_08               | copy | echoes | # Bonus Content/Pure Horror/One-shots/stinger_ph_2.ogg
sfx/scare/stinger_09               | copy | echoes | # Bonus Content/Pure Horror/One-shots/stinger_ph_3.ogg
sfx/scare/stinger_10               | copy | echoes | # Bonus Content/Pure Horror/One-shots/stinger_ph_4.ogg
sfx/scare/stinger_11               | copy | echoes | # Bonus Content/Pure Horror/One-shots/stinger_ph_5.ogg
sfx/scare/stinger_12               | copy | echoes | # Bonus Content/Pure Horror/One-shots/stinger_ph_6.ogg
sfx/scare/hit_01                   | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_impact_mx_1.ogg
sfx/scare/hit_02                   | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_impact_mx_3.ogg
sfx/scare/hit_03                   | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_impact_mx_5.ogg
sfx/scare/hit_04                   | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_impact_mx_7.ogg
sfx/scare/hit_05                   | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_impact_mx_9.ogg
sfx/scare/hit_06                   | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_impact_mx_11.ogg
sfx/scare/hit_07                   | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_impact_mx_13.ogg
sfx/scare/hit_08                   | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_impact_mx_15.ogg
sfx/scare/sub_drop_01              | wav  | sonniss1 | 344 Audio - Bass Drops & Downers Vol. 1/DSGNBass_Bass Drop & Downer Slow 10_344 Audio_Bass Drops & Downers.wav
sfx/scare/sub_drop_02              | wav  | sonniss1 | 344 Audio - Bass Drops & Downers Vol. 3/DSGNBass_Rattling Downer 3_344 Audio_Bass Drops and Downers Vol 3.wav
sfx/scare/sub_drop_03              | copy | rot | Sound Effects/Atmospheric/Module-2/sfx_sub_mxb_1.ogg
sfx/scare/boom_01                  | wav  | sonniss2 | Federico Soler - Effective Trailer Booms Vol. 2/EffectiveTrailer_Booms_Vol2_011.wav
sfx/scare/boom_02                  | wav  | sonniss2 | Federico Soler - Effective Trailer Booms Vol. 2/EffectiveTrailer_Booms_Vol2_075.wav
sfx/scare/boom_03                  | wav  | sonniss2 | Federico Soler - Effective Trailer Booms Vol. 2/EffectiveTrailer_Booms_Vol2_214.wav
sfx/scare/braam_01                 | wav  | sonniss2 | Cinematic Sound Design - Ultra Transitions & Impacts/Transition Braam Slow Dark Creepy.wav
sfx/scare/riser_01                 | copy | rot | Sound Effects/Atmospheric/Module-2/sfx_swell_mxb_1.ogg
sfx/scare/riser_02                 | copy | rot | Sound Effects/Atmospheric/Module-2/sfx_swell_mxb_2.ogg
sfx/scare/riser_03                 | copy | rot | Sound Effects/Atmospheric/Module-2/sfx_swell_mxb_3.ogg
sfx/scare/riser_04                 | copy | rot | Sound Effects/Atmospheric/Module-2/sfx_swell_mxb_4.ogg
sfx/scare/riser_05                 | copy | rot | Sound Effects/Atmospheric/Module-2/sfx_swell_mxb_5.ogg
sfx/scare/riser_06                 | wav  | ovani | Motions and Impacts/Riser Distorted Wave.wav
sfx/scare/drone_01                 | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_drone_mx_1.ogg
sfx/scare/drone_02                 | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_drone_mx_4.ogg
sfx/scare/drone_03                 | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_drone_mx_9.ogg
sfx/scare/drone_04                 | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_drone_mx_12.ogg
sfx/scare/drone_05                 | copy | echoes | # Bonus Content/Pure Horror/One-shots/drone_ph_1.ogg
sfx/scare/drone_06                 | copy | echoes | # Bonus Content/Pure Horror/One-shots/drone_ph_2.ogg
sfx/scare/drone_07                 | copy | echoes | # Bonus Content/Pure Horror/One-shots/drone_ph_3.ogg
sfx/scare/something_off_01         | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_something_is_off_mx_1.ogg
sfx/scare/something_off_02         | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_something_is_off_mx_2.ogg
sfx/scare/watching_01              | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_someone_is_watching_you_mx_1.ogg
sfx/scare/watching_02              | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_someone_is_watching_you_mx_2.ogg
sfx/scare/chills_01                | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_chills_mx_1.ogg
sfx/scare/chills_02                | copy | rot | Sound Effects/Atmospheric/Module-1/sfx_chills_mx_2.ogg
sfx/scare/sweep_01                 | copy | rot | Sound Effects/Atmospheric/Module-2/sfx_sweep_mxb_1.ogg
sfx/scare/sweep_02                 | copy | rot | Sound Effects/Atmospheric/Module-2/sfx_sweep_mxb_2.ogg
sfx/scare/sweep_03                 | copy | rot | Sound Effects/Atmospheric/Module-2/sfx_sweep_mxb_3.ogg
sfx/scare/sweep_04                 | copy | rot | Sound Effects/Atmospheric/Module-2/sfx_sweep_mxb_4.ogg
sfx/scare/whisper_harsh_01         | wav  | sonniss2 | Epic Stock Media - Halloween Game - Haunted House and Horror Audio Scare Kit/DSGNEthr_Jumpscare Vocal Aggressive Whisper Harsh Distortion 02_ESM_HALG.wav
sfx/scare/glitch_01                | wav  | sonniss5 | The Noisery - Rich Glitch/UIGlitch_Designed_Glitch_Corrupted_Data Error_The Noisery_Rich Glitch_06.wav

# ======================= THE COLLECTOR =======================
sfx/collector/knock_01             | wav+mono | sonniss5 | The Noisery - Moaning Metal/DSGNImpt_Metal Hit Thud Thump Low Ring Geofon 1_The Noisery_Moaning Metal.wav
sfx/collector/knock_02             | copy | echoes | SFX/Impacts/impact_1.ogg
sfx/collector/knock_03             | copy | echoes | SFX/Impacts/impact_2.ogg
sfx/collector/hatch_open_01        | copy | echoes | SFX/Misc/slide_3_open.ogg
sfx/collector/hatch_close_01       | copy | echoes | SFX/Misc/slide_2_close.ogg

# ======================= UI =======================
ui/move_01                         | copy | echoes | UI/ui_click_4.ogg
ui/move_02                         | copy | echoes | UI/ui_click_5.ogg
ui/move_03                         | copy | echoes | UI/ui_click_6.ogg
ui/click_01                        | copy | rot    | Sound Effects/UI/ui_click_mx_1.ogg
ui/click_02                        | copy | rot    | Sound Effects/UI/ui_click_mx_2.ogg
ui/click_03                        | copy | rot    | Sound Effects/UI/ui_click_mx_3.ogg
ui/confirm_01                      | copy | rot    | Sound Effects/UI/ui_confirmation_mx_1.ogg
ui/confirm_02                      | copy | rot    | Sound Effects/UI/ui_submit_mx_1.ogg
ui/back_01                         | copy | rot    | Sound Effects/UI/ui_return_mx_1.ogg
ui/back_02                         | copy | rot    | Sound Effects/UI/ui_return_mx_2.ogg
ui/warning_01                      | copy | rot    | Sound Effects/UI/ui_warning_mx_1.ogg
ui/deny_01                         | wav  | sonniss2 | Cinematic Sound Design - System & UI Feedback Elements/Interface Deny Low Fat Dark.wav
ui/toggle_01                       | copy | echoes | UI/ui_switch_1.ogg
ui/paper_01                        | wav  | sonniss2 | Cinematic Sound Design - Paper Foley/A4 Printing Paper Rattle Page Turn Tail.wav
ui/paper_02                        | wav  | sonniss2 | Cinematic Sound Design - Paper Foley/Encyclopedia Glossy Page Turn Muted.wav
ui/paper_03                        | wav  | sonniss2 | Cinematic Sound Design - Paper Foley/Newspaper Static Foley Rummage.wav
ui/stamp_01                        | copy | kenney | impactPunch_medium_000.ogg
ui/stamp_02                        | copy | kenney | impactPunch_medium_001.ogg
ui/stamp_03                        | copy | kenney | impactPunch_medium_002.ogg
ui/text_tick_01                    | wav  | sonniss1 | 344 Audio - Antique Typewriter/COMType_Typewriter Space Key, Typewriter 05_344 Audio_Antiques - Typewriter.wav
ui/coins_01                        | wav  | sonniss2 | Cinematic Sound Design - UI Interaction Elements/Ting Coins.wav
ui/coins_02                        | wav  | ovani    | Medieval/Loot Gold.wav
ui/day_card_01                     | copy | rot    | Sound Effects/Atmospheric/Module-1/sfx_gong_mx_1.ogg
ui/day_card_02                     | copy | rot    | Sound Effects/Atmospheric/Module-1/sfx_gong_mx_2.ogg

# ======================= MUSIC (ask Pizza Doggy about Content ID before release) =======================
music/menu_01                      | copy | rot    | Tracks/Ambient/Full/ambient_music_mx_1_full.ogg
music/menu_02                      | copy | echoes | Soundtracks/subliminal (middle_loop).ogg
music/auction_01                   | copy | rot    | Tracks/OST/Loops/Dusk.ogg
music/auction_02                   | copy | echoes | Soundtracks/pressure (loop).ogg
music/auction_03                   | copy | echoes | Soundtracks/undercover (middle_loop).ogg
music/evening_01                   | copy | rot    | Ambiences/Module-1/ambience_strings_mx_1_loop.ogg
music/evening_02                   | copy | rot    | Ambiences/Module-1/ambience_the_mystery_mx_1_loop.ogg
music/evening_03                   | copy | echoes | Soundtracks/beginning (middle_loop).ogg
music/finale_01                    | copy | echoes | Soundtracks/finale (middle_loop).ogg
music/finale_02                    | copy | rot    | Tracks/OST/Full/No Light Returns.ogg
music/finale_03                    | ogg  | rot    | Tracks/Cursed Music/distorted_reality_mx_1_loop.wav
music/credits_01                   | copy | echoes | Soundtracks/hope (complete track).ogg
music/credits_02                   | copy | rot    | Tracks/OST/Full/What Eyes Can't See.ogg
music/game_over_01                 | copy | echoes | Soundtracks/last chapter (loop).ogg
"""

SAMPLE_RATE = 48000
CSV_NAME = "AUDIO_SOURCES.csv"
DELETED = "DELETED by you (no file; the script won't bring it back without --force)"
CSV_FIELDS = ["file", "status", "pack", "source", "license", "bytes"]


def parse_picks(text):
    picks = []
    for n, raw in enumerate(text.splitlines(), 1):
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        parts = [p.strip() for p in line.split("|")]
        if len(parts) != 4:
            sys.exit(f"Pick table line {n} needs 4 parts separated by |: {raw}")
        dest, mode, pack, member = parts
        if pack not in PACKS:
            sys.exit(f"Pick table line {n}: unknown pack '{pack}'")
        picks.append({"dest": dest, "mode": mode, "pack": pack, "member": member})
    dests = [p["dest"] for p in picks]
    dupes = sorted({d for d in dests if dests.count(d) > 1})
    if dupes:
        sys.exit("Pick table has the same destination twice: " + ", ".join(dupes))
    return picks


def parse_mode(mode):
    mono = mode.endswith("+mono")
    base = mode[:-5] if mono else mode
    kind, _, args = base.partition(":")
    nums = [float(a) for a in args.split(":")] if args else []
    if kind not in ("copy", "wav", "standin", "ogg", "loop", "clip"):
        sys.exit(f"Unknown mode '{mode}'")
    if kind == "loop" and not 1 <= len(nums) <= 3:
        sys.exit(f"loop needs loop:L[:F[:S]], got '{mode}'")
    if kind == "clip" and len(nums) != 2:
        sys.exit(f"clip needs clip:S:L, got '{mode}'")
    return kind, nums, mono


def find_pack(downloads, pattern):
    hits = [p for p in glob.glob(os.path.join(downloads, pattern)) if os.path.isfile(p)]
    if not hits:
        hits = [p for p in glob.glob(os.path.join(downloads, "**", pattern), recursive=True)
                if os.path.isfile(p)]
    if not hits:
        return None
    return max(hits, key=os.path.getmtime)  # newest download wins


def find_member(names, prefix, member):
    want = prefix + member
    if want in names:
        return want
    # Pack updates sometimes move folders. Fall back to the same file name anywhere in the zip.
    base = "/" + member.rsplit("/", 1)[-1]
    tail = "/" + member
    cands = [n for n in names if not n.startswith("__MACOSX") and ("/" + n).endswith(base)]
    better = [n for n in cands if ("/" + n).endswith(tail)]
    pick = better or cands
    return pick[0] if len(pick) == 1 else None


def probe(path):
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-select_streams", "a:0",
         "-show_entries", "format=duration:stream=channels", "-of", "json", path],
        capture_output=True, text=True)
    try:
        info = json.loads(out.stdout or "{}")
        dur = float(info.get("format", {}).get("duration", 0) or 0)
        ch = int((info.get("streams") or [{}])[0].get("channels", 2) or 2)
        return dur, ch
    except (ValueError, IndexError):
        return 0.0, 2


def vorbis_args(quality):
    return ["-c:a", VORBIS[0]] + VORBIS[1:] + ["-q:a", str(quality)]


def detect_vorbis():
    enc = subprocess.run(["ffmpeg", "-hide_banner", "-encoders"], capture_output=True, text=True).stdout
    if " libvorbis " in enc:
        return ["libvorbis"]
    return ["vorbis", "-strict", "-2"]  # ffmpeg's built-in encoder; works, slightly worse


def ffmpeg(args):
    cmd = ["ffmpeg", "-nostdin", "-hide_banner", "-v", "error", "-y"] + args
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        raise RuntimeError(r.stderr.strip()[-600:] or "ffmpeg failed")


def convert(src, dest_noext, kind, nums, mono, quality):
    """Returns the path written."""
    src_ext = os.path.splitext(src)[1].lower()
    is_ogg = src_ext == ".ogg"

    if kind == "copy" or (is_ogg and kind in ("wav", "ogg", "loop")):
        out = dest_noext + src_ext
        shutil.copyfile(src, out)
        return out

    dur, ch = probe(src)
    out_ch = "1" if mono else str(min(max(ch, 1), 2))
    common = ["-map", "0:a:0", "-map_metadata", "-1", "-ac", out_ch, "-ar", str(SAMPLE_RATE)]

    if kind in ("wav", "standin"):
        out = dest_noext + ".wav"
        ffmpeg(["-i", src] + common + ["-c:a", "pcm_s16le", out])
        return out

    if kind == "clip":
        start, length = nums
        if dur and start >= dur:
            start = 0.0
        if dur:
            length = min(length, dur - start)
        fade_out = max(length - 0.03, 0)
        out = dest_noext + ".wav"
        ffmpeg(["-ss", f"{start:.3f}", "-t", f"{length:.3f}", "-i", src] + common +
               ["-af", f"afade=t=in:d=0.015,afade=t=out:st={fade_out:.3f}:d=0.03",
                "-c:a", "pcm_s16le", out])
        return out

    out = dest_noext + ".ogg"
    if kind == "ogg":
        ffmpeg(["-i", src] + common + vorbis_args(quality) + [out])
        return out

    # kind == "loop": cut L seconds and crossfade the seam so it loops without a click.
    length = nums[0]
    fade = nums[1] if len(nums) > 1 else min(3.0, length * 0.08)
    start = nums[2] if len(nums) > 2 else (min(5.0, dur * 0.05) if dur else 0.0)
    if dur and dur < length + fade + 0.2:
        start, length = 0.0, dur - fade - 0.2      # shorter than asked: loop the whole file
    elif dur and start + length + fade > dur:
        start = max(0.0, dur - length - fade - 0.1)
    if not dur or fade <= 0 or length < 2 * fade:
        ffmpeg(["-i", src] + common + vorbis_args(quality) + [out])  # too short to cut: keep it whole
        return out
    # Output = clip[F:L+F] crossfaded at its end into clip[0:F], so it is L seconds long,
    # ends on clip[F-1] and starts on clip[F]: the loop point is seamless.
    graph = f"[0:a][1:a]acrossfade=d={fade:.4f}:c1=qsin:c2=qsin[out]"
    ffmpeg(["-ss", f"{start + fade:.4f}", "-t", f"{length:.4f}", "-i", src,
            "-ss", f"{start:.4f}", "-t", f"{fade:.4f}", "-i", src,
            "-filter_complex", graph, "-map", "[out]", "-map_metadata", "-1",
            "-ac", out_ch, "-ar", str(SAMPLE_RATE)] + vorbis_args(quality) + [out])
    return out


def load_csv(path):
    rows = {}
    if os.path.isfile(path):
        with open(path, newline="", encoding="utf-8") as f:
            for row in csv.DictReader(f):
                if row.get("file"):
                    rows[row["file"]] = row
    return rows


def save_csv(path, rows):
    with open(path, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=CSV_FIELDS)
        w.writeheader()
        for key in sorted(rows):
            w.writerow({k: rows[key].get(k, "") for k in CSV_FIELDS})


def existing_output(audio_dir, dest):
    for ext in (".ogg", ".wav", ".mp3"):
        p = os.path.join(audio_dir, dest + ext)
        if os.path.isfile(p):
            return p
    return None


def main():
    global VORBIS
    ap = argparse.ArgumentParser(description="Copy DEAD STORAGE audio picks into assets/audio/")
    ap.add_argument("--assets", help="your project's assets folder (audio goes in assets/audio)")
    ap.add_argument("--downloads", default=os.path.expanduser("~/Downloads"),
                    help="folder with the pack zips (default ~/Downloads)")
    ap.add_argument("--check", action="store_true", help="only check every pick exists; write nothing")
    ap.add_argument("--force", action="store_true", help="overwrite files that already exist")
    ap.add_argument("--only", default="", help="only picks whose destination starts with this, e.g. ui/")
    args = ap.parse_args()

    picks = [p for p in parse_picks(PICKS) if p["dest"].startswith(args.only)]
    downloads = os.path.abspath(os.path.expanduser(args.downloads))
    if not os.path.isdir(downloads):
        sys.exit(f"Downloads folder not found: {downloads}")
    if not args.check:
        if not args.assets:
            sys.exit("Pass --assets <your project's assets folder> (or --check to only check).")
        if not shutil.which("ffmpeg") or not shutil.which("ffprobe"):
            sys.exit("ffmpeg is missing. Install it first:  sudo apt install ffmpeg")
        VORBIS = detect_vorbis()

    # Open each pack once.
    zips, pack_paths, missing_packs = {}, {}, []
    for alias in sorted({p["pack"] for p in picks}):
        pattern, prefix, _ = PACKS[alias]
        path = find_pack(downloads, pattern)
        if not path:
            missing_packs.append(f"{alias}: no file matching '{pattern}' in {downloads}")
            continue
        pack_paths[alias] = path
        if prefix is not None:
            try:
                zips[alias] = zipfile.ZipFile(path)
            except zipfile.BadZipFile:
                missing_packs.append(f"{alias}: {os.path.basename(path)} is not a readable zip")
                pack_paths.pop(alias)

    resolved, missing = [], []
    for p in picks:
        alias = p["pack"]
        if alias not in pack_paths:
            missing.append((p, "pack not found"))
            continue
        if PACKS[alias][1] is None:
            resolved.append((p, None))
            continue
        name = find_member(set(zips[alias].namelist()), PACKS[alias][1], p["member"])
        if name is None:
            missing.append((p, "file not in zip (pack version changed?)"))
        else:
            resolved.append((p, name))

    print(f"{len(picks)} picks, {len(resolved)} found, {len(missing)} missing.")
    for line in missing_packs:
        print("  PACK MISSING:", line)
    for p, why in missing:
        if why != "pack not found":  # those are already listed once per pack above
            print(f"  MISSING: {p['dest']}  <-  [{p['pack']}] {p['member']}  ({why})")
    if args.check:
        return 0 if not missing else 1

    audio_dir = os.path.join(os.path.abspath(os.path.expanduser(args.assets)), "audio")
    os.makedirs(audio_dir, exist_ok=True)
    csv_path = os.path.join(audio_dir, CSV_NAME)
    rows = load_csv(csv_path)

    # Group by source so each big file is pulled out of its zip only once.
    resolved.sort(key=lambda t: (t[0]["pack"], t[1] or ""))
    written, skipped, deleted, failed, total_bytes = 0, 0, 0, [], 0
    by_stem = {}
    for k in rows:
        by_stem.setdefault(os.path.splitext(k)[0], []).append(k)
    tmp = tempfile.mkdtemp(prefix="ds_audio_")
    cache_key, cache_path = None, None
    try:
        for i, (p, name) in enumerate(resolved, 1):
            dest_noext = os.path.join(audio_dir, p["dest"])
            old = existing_output(audio_dir, p["dest"])
            earlier = by_stem.get(p["dest"], [])
            if not old and earlier and not args.force:
                # The script made this file before and it's gone: you deleted it. Don't bring it back.
                for k in earlier:
                    rows[k]["status"] = DELETED
                deleted += 1
                continue
            if old:
                rel = os.path.relpath(old, audio_dir).replace(os.sep, "/")
                row = rows.get(rel)
                if (row and row.get("status", "").startswith("STAND-IN")
                        and row.get("bytes") and row["bytes"] != str(os.path.getsize(old))):
                    rows[rel] = {"file": rel, "status": "REPLACED by your own file",
                                 "pack": "", "source": "",
                                 "license": "WRITE IT HERE (e.g. ZapSplat Premium, no credit needed)",
                                 "bytes": str(os.path.getsize(old))}
                # Your replacements are never overwritten, not even with --force.
                if not args.force or rows.get(rel, {}).get("status", "").startswith("REPLACED"):
                    skipped += 1
                    continue
            os.makedirs(os.path.dirname(dest_noext), exist_ok=True)
            key = (p["pack"], name)
            if key != cache_key:
                if cache_path and os.path.dirname(cache_path) == tmp:
                    os.remove(cache_path)
                if name is None:
                    cache_path = pack_paths[p["pack"]]
                else:
                    cache_path = os.path.join(tmp, "src" + os.path.splitext(name)[1].lower())
                    with zips[p["pack"]].open(name) as fin, open(cache_path, "wb") as fout:
                        shutil.copyfileobj(fin, fout, 1024 * 1024)
                cache_key = key
            kind, nums, mono = parse_mode(p["mode"])
            quality = 6 if p["dest"].startswith("music/") else 5
            try:
                if old and args.force:
                    os.remove(old)
                out = convert(cache_path, dest_noext, kind, nums, mono, quality)
            except Exception as e:  # keep going; report at the end
                failed.append((p, str(e)))
                continue
            size = os.path.getsize(out)
            total_bytes += size
            written += 1
            rel = os.path.relpath(out, audio_dir).replace(os.sep, "/")
            rows[rel] = {
                "file": rel,
                "status": "STAND-IN: replace with a ZapSplat WAV of the same name" if kind == "standin" else "pick",
                "pack": os.path.basename(pack_paths[p["pack"]]),
                "source": name or os.path.basename(pack_paths[p["pack"]]),
                "license": PACKS[p["pack"]][2],
                "bytes": str(size),
            }
            print(f"  [{i}/{len(resolved)}] {rel}  ({size / 1024:.0f} KB)")
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
        for z in zips.values():
            z.close()

    # Keep the CSV in step with the folder: drop rows for files you deleted, add files you added.
    on_disk = set()
    for folder, _, files in os.walk(audio_dir):
        for f in files:
            if os.path.splitext(f)[1].lower() in (".ogg", ".wav", ".mp3"):
                on_disk.add(os.path.relpath(os.path.join(folder, f), audio_dir).replace(os.sep, "/"))
    for k in [k for k in rows if k not in on_disk and rows[k].get("status") != DELETED]:
        del rows[k]
    for k in sorted(on_disk - set(rows)):
        rows[k] = {"file": k, "status": "ADDED by you", "pack": "", "source": "",
                   "license": "WRITE IT HERE (e.g. ZapSplat Premium, no credit needed)",
                   "bytes": str(os.path.getsize(os.path.join(audio_dir, k)))}
    save_csv(csv_path, rows)
    print()
    print(f"Wrote {written} files ({total_bytes / 1048576:.1f} MB) to {audio_dir}")
    if skipped:
        print(f"Skipped {skipped} that already exist (use --force to overwrite).")
    if deleted:
        print(f"Left out {deleted} you deleted earlier (--force brings them back; add --only to pick which).")
    for p, err in failed:
        print(f"  FAILED: {p['dest']}: {err}")
    waiting = sorted(k for k, r in rows.items() if r.get("status", "").startswith("STAND-IN")
                     and os.path.isfile(os.path.join(audio_dir, k)))
    if waiting:
        print(f"{len(waiting)} stand-ins are waiting for ZapSplat files with the same name:")
        for k in waiting:
            print("   ", k)
    print(f"Sources and licenses: {csv_path}")
    print("Next: listen to everything, delete what you don't like, THEN make your first git commit.")
    return 0 if not (missing or failed) else 1


VORBIS = ["libvorbis"]

if __name__ == "__main__":
    sys.exit(main())
