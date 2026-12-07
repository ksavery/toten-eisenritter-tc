#!/usr/bin/env python3
"""Name TER's custom enemy and weapon sprite blocks in Data/GraphicMaps/TER.txt (and the
matching AnimDefs.TER.txt / Textures.TER.txt entries) from TER's own SPR_ enum.

Soldiers that reuse a stock state machine (wl_act2.cpp SpawnStand: space/waffen run the
officer's states, ss2/ss3 the SS's, guard2/science the guard's, karl Fettgesicht's) get
the TC's frame letters for that stock enemy, so the TC's inherited "####" states show the
right frames. Enemies with their own state tables (mecha storm, cyborg, mummy, barrel) and
the weapons get sequential letters A, B, C... in enum order.

The block starts and sizes are the SPR_ enum (wl_def.h; SPR_DEMO and SPR_DEATHCAM first),
copied below so this needs nothing outside the repo.
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

OFFICER = ["E1", "E2", "E3", "E4", "E5", "E6", "E7", "E8"] + [f"{l}{r}" for l in "ABCD" for r in range(1, 9)] + \
    ["J1", "K0", "L0", "M0", "F1", "N0", "O0", "G1", "H1", "I1"]
GUARD = OFFICER[:45] + ["N0", "G1", "H1", "I1"]  # no fourth death frame: ..., F1 (pain 2), N0 dead
FAT = ["A1", "B1", "C1", "D1", "E1", "F1", "G1", "H1", "I0", "J0", "K0", "L0"]


def seq(n):
    return [f"{chr(65 + i)}0" for i in range(n)]


# (prefix, first sprite index, frame names) — from TER's SPR_ enum
BLOCKS = [
    ("TRIF", 436, seq(5)), ("TRF2", 441, seq(5)), ("TSTN", 446, seq(5)),
    ("TRLN", 451, seq(5)), ("TFLM", 456, seq(5)), ("TLGT", 461, seq(5)),
    ("TSPC", 503, OFFICER), ("TSS2", 553, GUARD), ("TWAF", 602, OFFICER),
    ("TSS3", 652, GUARD), ("TGD2", 701, GUARD), ("TSCI", 750, GUARD),
    ("TMCH", 799, [f"{l}{r}" for l in "ABCD" for r in range(1, 9)] + ["E0", "F0", "G0", "H0", "I0", "J0", "K0"]),  # W1-4, DIE1-3, DEAD, SHOOT1-3
    ("TKRL", 838, FAT), ("TCYB", 850, seq(12)), ("TMUM", 862, seq(13)), ("TSKL", 875, seq(1)), ("TBRL", 876, seq(5)),
]


def main():
    gm_path = ROOT / "Data" / "GraphicMaps" / "TER.txt"
    gm = gm_path.read_text()
    a = gm.index("Sprites")
    names = re.findall(r'"([A-Z0-9]{4}[A-Z][0-8])"', gm[a:])
    default = [f"T{i // 26:03d}{chr(65 + i % 26)}0" for i in range(len(names))]
    new = list(default)
    for prefix, start, frames in BLOCKS:
        for k, fr in enumerate(frames):
            new[start + k] = prefix + fr
    assert len(set(new)) == len(new), "duplicate sprite names"
    ren = {names[i]: new[i] for i in range(len(names)) if names[i] != new[i]}
    if not ren:
        print("sprite names already up to date")
        return
    pat = re.compile(r'(?<![A-Z0-9])(' + "|".join(re.escape(k) for k in sorted(ren, key=len, reverse=True)) + r')(?![A-Z0-9])')
    gm_path.write_text(gm[:a] + pat.sub(lambda m: ren[m.group(1)], gm[a:]))
    for f in ("AnimDefs.TER.txt", "Textures.TER.txt"):
        p = ROOT / f
        if p.is_file():
            p.write_text(pat.sub(lambda m: ren[m.group(1)], p.read_text()))
    print(f"renamed {len(ren)} sprite frames")


if __name__ == "__main__":
    main()
