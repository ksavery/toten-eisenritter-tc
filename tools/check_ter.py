#!/usr/bin/env python3
"""Check TER's custom enemies in Scripts/Custom/TerActors.zs against the values taken from
Project: Toten Eisenritter's own source (copied below from prjtoteisensdlsrc.zip):
starthitpoints[][] and A_DeathScream/FirstSighting/T_Shoot/KillActor (wl_act2.cpp,
wl_state.cpp), SpawnStand (which stock state machine each type reuses).

usage: check_ter.py     (exit 1 on any mismatch)
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# class: (base class, sprite, 4-skill HP, score, chase speed, sight, attack, death, drop)
EXPECT = {
    "TerSpaceMarine": ("Officer", "TSPC", [30] * 4, 100, 3, "ter/halt", "ter/nazifire", "ter/guarddeath", "WolfClipDrop"),
    "TerWaffenSS": ("Officer", "TWAF", [40] * 4, 400, 5, "ter/spion", "ter/nazifire", "ter/neinsovas", "WolfClipDrop"),
    "TerSS2": ("SS", "TSS2", [80] * 4, 500, 4, "ter/schutzad", "ter/ssfire", "ter/leben", None),
    "TerSS3": ("SS", "TSS3", [90] * 4, 500, 4, "ter/schutzad", "ter/ssfire", "ter/leben", None),
    "TerGuard2": ("Guard", "TGD2", [60] * 4, 300, 5, "ter/spion", "ter/nazifire", "ter/deathscream5", "WolfClipDrop"),
    "TerScientist": ("Guard", "TSCI", [70] * 4, 600, 5, "ter/eisen", "ter/nazifire", "ter/deathscream3", "TerStat89"),
    "TerMechaStorm": ("ClassicNazi", "TMCH", [400, 445, 475, 500], 1000, 3, None, "ter/ssfire", "ter/hitlerha", "TerStat49"),
    "TerKarlGrosse": ("Fettgesicht", "TKRL", [1100, 1200, 1300, 1450], 5000, 3, "ter/tot_hund", "ter/missilefire", "ter/hitlerha", "YellowKey"),
    "TerCyborg": ("ClassicBoss", "TCYB", [700] * 4, 5000, 3, None, "ter/zap", "ter/scheist", None),
    "TerMummy": ("UberMutant", "TMUM", [1200, 1300, 1400, 2000], 5000, 5, None, None, "ter/scheist", "YellowKey"),
}


def main():
    zs = (ROOT / "Scripts" / "Custom" / "TerActors.zs").read_text()
    problems = []
    for cls, (base, spr, hp, score, speed, sight, attack, death, drop) in EXPECT.items():
        m = re.search(rf"class\s+{cls}\s*:\s*(\w+)\s*\{{(.*?)\n\}}", zs, re.S)
        if not m:
            problems.append(f"{cls}: missing")
            continue
        body = m.group(2)

        def prop(name):
            p = re.search(rf"{name}\s+([^;]+);", body)
            return p.group(1).strip().strip('"') if p else None

        got = {
            "base": m.group(1),
            "sprite": prop(r"ClassicBase\.BaseSprite"),
            "hp": [int(x) for x in (prop(r"ClassicBase\.SkillHealth") or "0,0,0,0").split(",")],
            "score": int(prop(r"ClassicBase\.ScoreAmount") or -1),
            "speed": int(prop(r"\bSpeed") or -1),
            "sight": prop("SeeSound"),
            "attack": prop("AttackSound"),
            "death": prop("DeathSound"),
            "drop": prop("DropItem"),
        }
        want = dict(base=base, sprite=spr, hp=hp, score=score, speed=speed, sight=sight, attack=attack, death=death, drop=drop)
        for k, v in want.items():
            if got[k] != v:
                problems.append(f"{cls}: {k} {got[k]!r} != source {v!r}")
    for p in problems:
        print(p)
    print(f"check_ter: {len(EXPECT)} enemies, {len(problems)} mismatch(es)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
