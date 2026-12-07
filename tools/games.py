"""The game this repo stages (tools/stage.py)."""
DATA_PK3 = "TotenEisenritter-data.pk3"
GAMES = [
    dict(title="Project: Toten Eisenritter", ext="TER", source_ext="TER", gamemaps_md5="2bed4ea4", palette="Wolf3D.pal",
         download="Prjtoteisen_SDL_0.zip (Wolf3D.net)", digisounds=True, adlibsfx=True,
         extras=[("*HELPART.TER", "Data/TER", ""), ("*INTART??.TER", "Data/TER", "")]),
]
