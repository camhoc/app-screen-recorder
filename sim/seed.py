#!/usr/bin/env python3
"""Fills the app's Documents folder in the simulator with a made-up game library for the recordings.
Usage: seed.py <app data container>   (xcrun simctl get_app_container <udid> <bundle id> data)"""
import json, pathlib, sys, uuid

docs = pathlib.Path(sys.argv[1]) / "Documents"
drive = docs / "wine/drive_c"
steam = "Program Files (x86)/Steam/steamapps"

# Seasonal looks, sounds and the player code stay out of the guides.
(docs / "madeira.cfg").parent.mkdir(parents=True, exist_ok=True)
(docs / "madeira.cfg").write_text("""env.MADEIRA_CHRISTMAS_LOOK = 0
env.MADEIRA_NEW_YEAR_SPINNER = 0
env.MADEIRA_NEW_YEAR_SKY = 0
env.MADEIRA_PLAYER_ID = 0
env.MADEIRA_LOG_OUTBOX = 0
env.MADEIRA_CRASH_REPORT = 0
""")

# title, Steam app id, folder, programs, bits, from Steam?, when last played (newest first)
GAMES = [
    ("Hades", 1145360, "Hades", ["x64/Hades.exe"], 64, True),
    ("Fallout: New Vegas", 22380, "Fallout New Vegas", ["FalloutNV.exe", "FalloutNVLauncher.exe"], 32, True),
    ("Hollow Knight", 367520, "Hollow Knight", ["hollow_knight.exe"], 64, True),
    ("Stardew Valley", 413150, "Stardew Valley", ["Stardew Valley.exe"], 64, True),
    ("Celeste", 504230, "Celeste", ["Celeste.exe"], 64, False),
    ("Terraria", 105600, "Terraria", ["Terraria.exe"], 32, True),
    ("Slay the Spire", 646570, "SlayTheSpire", ["SlayTheSpire.exe"], 64, False),
    ("Portal 2", 620, "Portal 2", ["portal2.exe"], 32, True),
    ("Vampire Survivors", 1794680, "Vampire Survivors", ["VampireSurvivors.exe"], 64, True),
    ("Cuphead", 268910, "Cuphead", ["Cuphead.exe"], 64, True),
    ("Subnautica", 264710, "Subnautica", ["Subnautica.exe"], 64, True),
    ("RimWorld", 294100, "RimWorld", ["RimWorldWin64.exe"], 64, True),
    ("Dead Cells", 588650, "Dead Cells", ["deadcells.exe"], 64, True),
]
entries = []
for i, (title, app, folder, programs, bits, from_steam) in enumerate(GAMES):
    root = f"{steam}/common/{folder}" if from_steam else f"Games/{folder}"
    for p in programs:
        f = drive / root / p
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_bytes(b"MZ" + bytes(4094))
    e = {"id": str(uuid.uuid5(uuid.NAMESPACE_URL, title)).upper(), "title": title,
         "relativePath": root if from_steam else f"{root}/{programs[0]}", "bits": bits, "arguments": "",
         "resolution": "1280x720", "fpsMode": 1, "reducedX87": False, "liveLogs": False, "performance": False,
         "touchControls": False, "steamID": app, "lastPlayed": 819000000 - i * 90000}
    if from_steam:
        e["steamAppID"] = app
        (drive / steam / f"appmanifest_{app}.acf").write_text(
            f'"AppState"\n{{\n\t"appid"\t\t"{app}"\n\t"name"\t\t"{title}"\n\t"StateFlags"\t\t"4"\n'
            f'\t"installdir"\t\t"{folder}"\n\t"SizeOnDisk"\t\t"{(i + 2) * 1300000000}"\n\t"buildid"\t\t"1"\n}}\n')
    entries.append(e)
(drive / steam / "libraryfolders.vdf").write_text(
    '"libraryfolders"\n{\n\t"0"\n\t{\n\t\t"path"\t\t"C:\\\\Program Files (x86)\\\\Steam"\n\t}\n}\n')
(drive / steam).parent.joinpath("steamclient64.dll").write_bytes(b"MZ")
(docs / "madeira-library.json").write_text(json.dumps({"version": 1, "entries": entries}, indent=1))
print(f"seeded {len(entries)} games")
