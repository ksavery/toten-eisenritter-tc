// Project: Toten Eisenritter (LY203 Productions) custom statics, pickups and enemies.
//
// The statics are generated from TER's own source (prjtoteisensdlsrc, wl_act1.cpp
// statinfo[] + wl_game.cpp ScanInfoPlane): tile 23..89 -> statinfo[tile-23],
// 1..18 -> [tile+66], 224..227 -> [tile-139], 380..386 -> [tile-291). Sprite
// frames are the SPR_ enum values (SPR_DEMO and SPR_DEATHCAM come first), as
// VSWAP.TER sprite indices: frame "Tggg L" = sprite ggg*26 + L.
//
// TER's extra weapons and ammo (Sten gun, rifles, lightning gun, rocket launcher,
// flamethrower; missiles, oil, batteries) use the closest TC weapon/ammo for now.

class TerSolidStatic : Actor
{
	Default { Radius 24; Height 64; +SOLID; }
}

// statinfo entries TER changed from Wolf3D's: the stock actor for each object number
// has the wrong blocking (and 63 is a lamp in TER). Sprites are the stock ones, which
// the graphic map fills with TER's pictures.
class TerGibsStatic : TerSolidStatic { States { Spawn: POT1 A -1; Stop; } }
class TerPotsStatic : TerSolidStatic { States { Spawn: POT2 A -1; Stop; } }
class TerRedLight : RedCeilingLight { States { Spawn: POB3 A -1; Stop; } } // lit like the TC's ceiling lights

class TerDecorStatic : Actor
{
	Default { +NOINTERACTION; }
}

class TerTreasure : Score
{
	Default { Radius 20; Height 64; +COUNTITEM; +Inventory.NEVERLOCAL; Inventory.PickupMessage ""; }
}

class TerBronzeKey : RedKey
{
	Default { Radius 20; Height 64; Inventory.PickupMessage "Picked up the Bronze Key."; Inventory.PickupSound "pickups/key"; }
}

class TerIronKey : GreenKey
{
	Default { Radius 20; Height 64; Inventory.PickupMessage "Picked up the Iron Key."; Inventory.PickupSound "pickups/key"; }
}

// God Mode Artifact: 10,000 points and invulnerability until you die (TER resets
// godmode on death, wl_game.cpp Died())
class TerGodArtifact : TerTreasure
{
	Default { Inventory.Amount 10000; Inventory.PickupSound "pickups/life"; }

	override bool TryPickup(in out Actor toucher)
	{
		bool ok = Super.TryPickup(toucher);
		if (ok && toucher && !toucher.FindInventory("TerGodMode")) { toucher.GiveInventory("TerGodMode", 1); }
		return ok;
	}
}

class TerGodMode : Inventory
{
	Default { +Inventory.UNDROPPABLE; +Inventory.UNTOSSABLE; Inventory.MaxAmount 1; }

	override void ModifyDamage(int damage, Name damageType, out int newdamage, bool passive, Actor inflictor, Actor source, int flags)
	{
		if (passive) { newdamage = 0; }
	}

	override void DoEffect()
	{
		Super.DoEffect();
		if (Owner && Owner.Health <= 0) { Destroy(); }
	}
}

// TER's T_Chase -> CheckEnemyTile / GetEnemyBonus: a chasing enemy that steps on a
// landmine's or the Death Artifact's tile dies (the mine is used up, the artifact stays)
mixin class TerEnemyTrap
{
	Actor EnemyOnTile()
	{
		if (level.maptime % 4) { return null; }
		int tx = int(floor(pos.x / 64)), ty = int(floor(pos.y / 64));
		BlockThingsIterator it = BlockThingsIterator.Create(self, 64);
		while (it.Next())
		{
			Actor mo = it.thing;
			if (!mo.bIsMonster || mo.health <= 0 || !mo.target || mo.player) { continue; }
			if (int(floor(mo.pos.x / 64)) == tx && int(floor(mo.pos.y / 64)) == ty) { return mo; }
		}
		return null;
	}
}

// Death Artifact: picking it up kills you (bo_death: health = 0, ex_died)
class TerDeathArtifact : Inventory
{
	mixin TerEnemyTrap;
	Default { Radius 20; Height 64; +Inventory.AUTOACTIVATE; Inventory.PickupMessage ""; }

	override void Tick()
	{
		Super.Tick();
		if (owner) { return; }
		let mo = EnemyOnTile();
		if (mo) { mo.DamageMobj(self, null, mo.health + 1000, 'None', DMG_FORCED); }
	}

	override bool TryPickup(in out Actor toucher)
	{
		if (!toucher || !toucher.player) { return false; }
		toucher.DamageMobj(self, null, toucher.Health + 1000, 'Telefrag', DMG_FORCED);
		GoAwayAndDie();
		return true;
	}
}

// Landmine: walking over it explodes for 50 damage (bo_landmine)
class TerLandmine : Inventory
{
	mixin TerEnemyTrap;
	Default { Radius 20; Height 64; Inventory.PickupMessage ""; Inventory.PickupSound ""; }

	override void Tick()
	{
		Super.Tick();
		if (owner || bDestroyed) { return; }
		let mo = EnemyOnTile();
		if (mo)
		{
			mo.DamageMobj(self, null, mo.health + 1000, 'None', DMG_FORCED);
			Destroy();
		}
	}

	override bool TryPickup(in out Actor toucher)
	{
		if (!toucher || !toucher.player) { return false; }
		toucher.A_StartSound("ter/boom", CHAN_AUTO); // BOOMSND
		toucher.DamageMobj(self, null, 50, 'None');
		GoAwayAndDie();
		return true;
	}
}

// --- Statics (generated from statinfo[]) -------------------------------------

// statinfo[48] SPR_STAT2_0 (block): marble pillar
class TerStat48 : TerSolidStatic { States { Spawn: T017 Y -1; Stop; } }
// statinfo[49] SPR_STAT2_1 (bo_25clip): bonus 25 clip
class TerStat49 : WolfClip { Default { Radius 20; Height 64; Inventory.Amount 25; Inventory.PickupSound "pickups/ammobox"; } States { Spawn: T017 Z -1; Stop; } }
// statinfo[50] SPR_STAT2_2 (block): truck
class TerStat50 : TerSolidStatic { States { Spawn: T018 A -1; Stop; } }
// statinfo[51] SPR_STAT2_3 (bo_spear): SPEAR OF DESTINY!
class TerStat51 : SpearofDestiny { States { Spawn: T018 B -1; Stop; } }
// statinfo[52] SPR_STAT2_4 (bo_key3): Bronze Key
class TerStat52 : TerBronzeKey { States { Spawn: T018 C -1; Stop; } }
// statinfo[53] SPR_STAT2_5 (none): dead trooper
class TerStat53 : TerDecorStatic { States { Spawn: T018 D -1; Stop; } }
// statinfo[54] SPR_STAT2_6 (block): shells
class TerStat54 : TerSolidStatic { States { Spawn: T018 E -1; Stop; } }
// statinfo[55] SPR_STAT2_7 (block): desert truck
class TerStat55 : TerSolidStatic { States { Spawn: T018 F -1; Stop; } }
// statinfo[56] SPR_STAT2_8 (block): palm tree
class TerStat56 : TerSolidStatic { States { Spawn: T018 G -1; Stop; } }
// statinfo[57] SPR_STAT2_9 (block): desk
class TerStat57 : TerSolidStatic { States { Spawn: T018 H -1; Stop; } }
// statinfo[58] SPR_STAT2_10 (block): toilet
class TerStat58 : TerSolidStatic { States { Spawn: T018 I -1; Stop; } }
// statinfo[59] SPR_STAT2_11 (none): webs
class TerStat59 : TerDecorStatic { States { Spawn: T018 J -1; Stop; } }
// statinfo[60] SPR_STAT2_12 (none): dead guard
class TerStat60 : TerDecorStatic { States { Spawn: T018 K -1; Stop; } }
// statinfo[61] SPR_STAT2_13 (bo_key4): Iron Key
class TerStat61 : TerIronKey { States { Spawn: T018 L -1; Stop; } }
// statinfo[62] SPR_STAT2_14 (bo_gold): gold
class TerStat62 : TerTreasure { Default { Inventory.Amount 2500; Inventory.PickupSound "pickups/cup"; } States { Spawn: T018 M -1; Stop; } }
// statinfo[63] SPR_STAT2_15 (bo_mastercrown): crown
class TerStat63 : TerTreasure { Default { Inventory.Amount 7500; Inventory.PickupSound "pickups/crown"; } States { Spawn: T018 N -1; Stop; } }
// statinfo[64] SPR_STAT2_16 (block): tree
class TerStat64 : TerSolidStatic { States { Spawn: T018 O -1; Stop; } }
// statinfo[65] SPR_STAT2_17 (block): bed
class TerStat65 : TerSolidStatic { States { Spawn: T018 P -1; Stop; } }
// statinfo[66] SPR_STAT2_18 (block): Metal Cyborg
class TerStat66 : TerSolidStatic { States { Spawn: T018 Q -1; Stop; } }
// statinfo[67] SPR_STAT2_19 (bo_godmode): God Mode Artifact
class TerStat67 : TerGodArtifact { States { Spawn: T018 R -1; Stop; } }
// statinfo[68] SPR_STAT2_20 (bo_stengun): sten gun
class TerStat68 : TerSten { States { Spawn: T018 S -1; Stop; } }
// statinfo[69] SPR_STAT2_21 (bo_rifle1): rifle 1
class TerStat69 : TerMauser { States { Spawn: T018 T -1; Stop; } }
// statinfo[70] SPR_STAT2_22 (bo_rifle2): rifle 2
class TerStat70 : TerSTG44 { States { Spawn: T018 U -1; Stop; } }
// statinfo[71] SPR_STAT2_23 (block): oil drum
class TerStat71 : TerSolidStatic { States { Spawn: T018 V -1; Stop; } }
// statinfo[72] SPR_STAT3_0 (block): nuclear drum
class TerStat72 : TerSolidStatic { States { Spawn: T018 W -1; Stop; } }
// statinfo[73] SPR_STAT3_1 (bo_kerosene): flame oil
class TerStat73 : TerOil { Default { Radius 20; Height 64; Inventory.Amount 10; } States { Spawn: T018 X -1; Stop; } }
// statinfo[74] SPR_STAT3_2 (bo_death): death artifact
class TerStat74 : TerDeathArtifact { States { Spawn: T018 Y -1; Stop; } }
// statinfo[75] SPR_STAT3_3 (block): Blooded Mutant
class TerStat75 : TerSolidStatic { States { Spawn: T018 Z -1; Stop; } }
// statinfo[76] SPR_STAT3_4 (bo_mlauncher): Rocket Launcher
class TerStat76 : TerMissileLauncher { States { Spawn: T019 A -1; Stop; } }
// statinfo[77] SPR_STAT3_5 (bo_rocket): rocket
class TerStat77 : TerMissiles { Default { Radius 20; Height 64; Inventory.Amount 1; } States { Spawn: T019 B -1; Stop; } }
// statinfo[78] SPR_STAT3_6 (bo_lightning): Lightning gun
class TerStat78 : TerLightningGun { States { Spawn: T019 C -1; Stop; } }
// statinfo[79] SPR_STAT3_7 (bo_battery): Batteries
class TerStat79 : TerBatteries { Default { Radius 20; Height 64; Inventory.Amount 20; } States { Spawn: T019 D -1; Stop; } }
// statinfo[80] SPR_STAT3_8 (bo_fthrower): Flamethrower
class TerStat80 : TerFlamethrower { States { Spawn: T019 E -1; Stop; } }
// statinfo[81] SPR_STAT3_9 (block): Mutant Experiment
class TerStat81 : TerSolidStatic { States { Spawn: T019 F -1; Stop; } }
// statinfo[82] SPR_STAT3_10 (none): Vines
class TerStat82 : TerDecorStatic { States { Spawn: T019 G -1; Stop; } }
// statinfo[83] SPR_STAT3_11 (block): Sign
class TerStat83 : TerSolidStatic { States { Spawn: T019 H -1; Stop; } }
// statinfo[84] SPR_STAT3_12 (bo_landmine): Landmine
class TerStat84 : TerLandmine { States { Spawn: T019 I -1; Stop; } }
// statinfo[85] SPR_BLINKY_W1 (block)
class TerStat85 : TerSolidStatic { States { Spawn: GHO1 A -1; Stop; } }
// statinfo[86] SPR_PINKY_W1 (none)
class TerStat86 : TerDecorStatic { States { Spawn: GHO2 A -1; Stop; } }
// statinfo[87] SPR_INKY_W1 (block)
class TerStat87 : TerSolidStatic { States { Spawn: GHO0 A -1; Stop; } }
// statinfo[88] SPR_CLYDE_W1 (block)
class TerStat88 : TerSolidStatic { States { Spawn: GHO3 A -1; Stop; } }
// statinfo[89] SPR_STAT4_0 (bo_needle)
class TerStat89 : Health { Default { Radius 20; Height 64; Inventory.Amount 5; Inventory.MaxAmount 200; Inventory.PickupSound "pickups/food"; } States { Spawn: T033 Y -1; Stop; } }
// statinfo[90] SPR_STAT4_1 (block)
class TerStat90 : TerSolidStatic { States { Spawn: T033 Z -1; Stop; } }
// statinfo[91] SPR_STAT4_2 (block)
class TerStat91 : TerSolidStatic { States { Spawn: T034 A -1; Stop; } }
// statinfo[92] SPR_STAT4_3 (block)
class TerStat92 : TerSolidStatic { States { Spawn: T034 B -1; Stop; } }
// statinfo[93] SPR_STAT4_4 (block)
class TerStat93 : TerSolidStatic { States { Spawn: T034 C -1; Stop; } }
// statinfo[94] SPR_STAT4_5 (block)
class TerStat94 : TerSolidStatic { States { Spawn: T034 D -1; Stop; } }
// statinfo[95] SPR_STAT4_6 (block)
class TerStat95 : TerSolidStatic { States { Spawn: T034 E -1; Stop; } }

// --- Custom enemies ----------------------------------------------------------
// From TER's source: hit points from starthitpoints[][] (wl_act2.cpp), state machines from
// SpawnStand/SpawnPatrol (space marine and waffen SS run the officer's states, SS 2/3 the
// SS's, guard 2 and the scientist the guard's, Karl Fettgesicht's, the mummy the Ubermutant's),
// chase speed multipliers from FirstSighting, score and drops from KillActor, sight sounds
// from FirstSighting, death sounds from A_DeathScream, shot sounds from T_Shoot (all
// wl_state.cpp / wl_act2.cpp). Each has its own SPR_ sprite block (tools/gensprites.py names
// them with the TC's letters for the stock enemy whose states it uses).

class TerSpaceMarine : Officer
{
	Default
	{
		ClassicBase.BaseSprite "TSPC";
		ClassicBase.SkillHealth 30, 30, 30, 30;
		ClassicBase.ScoreAmount 100;
		Speed 3;
		SeeSound "ter/halt";
		AttackSound "ter/nazifire";
		DeathSound "ter/guarddeath";
		DropItem "WolfClipDrop";
	}
}

class TerWaffenSS : Officer
{
	Default
	{
		ClassicBase.BaseSprite "TWAF";
		ClassicBase.SkillHealth 40, 40, 40, 40;
		ClassicBase.ScoreAmount 400;
		Speed 5;
		SeeSound "ter/spion";
		AttackSound "ter/nazifire";
		DeathSound "ter/neinsovas";
		DropItem "WolfClipDrop";
	}
}

class TerSS2 : SS
{
	Default
	{
		ClassicBase.BaseSprite "TSS2";
		ClassicBase.SkillHealth 80, 80, 80, 80;
		ClassicBase.ScoreAmount 500;
		Speed 4;
		SeeSound "ter/schutzad";
		AttackSound "ter/ssfire";
		DeathSound "ter/leben";
	}
}

class TerSS3 : SS
{
	Default
	{
		ClassicBase.BaseSprite "TSS3";
		ClassicBase.SkillHealth 90, 90, 90, 90;
		ClassicBase.ScoreAmount 500;
		Speed 4;
		SeeSound "ter/schutzad";
		AttackSound "ter/ssfire";
		DeathSound "ter/leben";
	}
}

class TerGuard2 : Guard
{
	Default
	{
		ClassicBase.BaseSprite "TGD2";
		ClassicBase.SkillHealth 60, 60, 60, 60;
		ClassicBase.ScoreAmount 300;
		Speed 5;
		SeeSound "ter/spion";
		AttackSound "ter/nazifire";
		DeathSound "ter/deathscream5";
		DropItem "WolfClipDrop";
	}
}

class TerScientist : Guard
{
	Default
	{
		ClassicBase.BaseSprite "TSCI";
		ClassicBase.SkillHealth 70, 70, 70, 70;
		ClassicBase.ScoreAmount 600;
		Speed 5;
		SeeSound "ter/eisen";
		AttackSound "ter/nazifire";
		DeathSound "ter/deathscream3";
		DropItem "TerStat89"; // bo_needle
	}
}

// Mecha Storm: its own s_mch* states (8-rotation walk, three shots per volley, no pain).
// Wolf3D tics (70 Hz) are halved the way the TC converts its own stock enemies.
class TerMechaStorm : ClassicNazi
{
	Default
	{
		ClassicBase.BaseSprite "TMCH";
		ClassicBase.SkillHealth 400, 445, 475, 500;
		ClassicBase.ScoreAmount 1000;
		Speed 3;
		PainChance 0;
		AttackSound "ter/ssfire";
		DeathSound "ter/hitlerha";
		DropItem "TerStat49"; // bo_25clip
	}

	States
	{
		// no standing sprites: s_mchstand uses the first walk frame (ClassicNazi's Spawn.Stand
		// logic, on frame A instead of the stock stand frame E); patrol is inherited
		Spawn.Stand:
			"####" AAAAAA 4 {
				if (bDormant || bDeafandBlind || GetAge() < 2 || GameHandler.CheckFizzle()) { return; }
				A_LookEx (0, 0, 0, 2048, 0, "See");
			}
			Loop;
		See:
		Chase:
			"####" AAAAA 1 A_NaziChase();
			"####" A 1;
			"####" BBBB 1 A_NaziChase();
			"####" CCCCC 1 A_NaziChase();
			"####" CC 1;
			"####" DDDD 1 A_NaziChase();
			Loop;
		Missile:
			"####" I 3 A_FaceTarget();
			"####" J 10 A_NaziShoot();
			"####" K 5;
			"####" J 10 A_NaziShoot();
			"####" K 5;
			"####" J 10 A_NaziShoot();
			"####" K 5;
			Goto Chase;
		Death:
			"####" E 8 A_Scream();
			"####" F 7;
			"####" G 8;
			"####" H -1;
			Stop;
	}
}

class TerKarlGrosse : Fettgesicht
{
	Default
	{
		ClassicBase.BaseSprite "TKRL";
		ClassicBase.SkillHealth 1100, 1200, 1300, 1450;
		ClassicBase.ScoreAmount 5000;
		Speed 3;
		SeeSound "ter/tot_hund";
		AttackSound "ter/missilefire";
		DeathSound "ter/hitlerha";
		DropItem "YellowKey";
	}

	// TER KillActor: fatobj/karlobj drop bo_key1. The TC's Fettgesicht ends the game in
	// Wolf3D, so its death never calls A_DeathDrop; with a drop item the level goes on.
	override void A_WolfBossDeath()
	{
		A_DeathDrop();
		Super.A_WolfBossDeath();
	}
}

class TerMummy : UberMutant
{
	Default
	{
		ClassicBase.BaseSprite "TMUM";
		ClassicBase.SkillHealth 1200, 1300, 1400, 2000;
		ClassicBase.ScoreAmount 5000;
		Speed 5;
		DeathSound "ter/scheist";
		DropItem "YellowKey";
	}
}

// The Cyborg's beam (s_beamobj1/2: SPR_BEAM1/2, 6 tics each; hits for (rnd>>3)+20 like
// the syringe, T_Projectile)
class TerBeam : Syringe
{
	Default
	{
		-ROLLSPRITE
		SeeSound "ter/zap";
	}
	States
	{
		// wl_act2.cpp s_beamobj1/2: SPR_BEAM1 (333), SPR_BEAM2 (359), 6 tics each at 70 Hz
		Spawn:
			T012 V 3 Bright;
			T013 V 3 Bright;
			Loop;
	}
}

// Cyborg: its own s_cyber* states. Chase plays the mech step; a volley is one rocket
// (T_GiftThrow) then four beams (T_BeamThrow). Drops the gold key on floor 10 (mapon 9),
// otherwise the rocket launcher (KillActor).
class TerCyborg : ClassicBoss
{
	Default
	{
		ClassicBase.BaseSprite "TCYB";
		ClassicBase.SkillHealth 700, 700, 700, 700;
		ClassicBase.ScoreAmount 5000;
		ClassicBoss.Projectile "WolfRocket";
		Speed 3;
		PainChance 0;
		AttackSound "ter/zap";
		DeathSound "ter/scheist";
	}

	override void Die(Actor source, Actor inflictor, int dmgflags, Name MeansOfDeath)
	{
		Super.Die(source, inflictor, dmgflags, MeansOfDeath);
		ParsedMap pm = TotenEisenritterGame.CurrentMap();
		Actor.Spawn(pm && TotenEisenritterGame.SlotOf(pm) == 9 ? "YellowKey" : "TerStat76", Pos);
	}

	States
	{
		See:
		Chase:
			"####" A 0 A_StartSound("ter/mechstep", CHAN_BODY);
			"####" AAAAA 1 A_NaziChase();
			"####" A 1;
			"####" BBBB 1 A_NaziChase();
			"####" CCCCC 1 A_NaziChase();
			"####" CC 1;
			"####" D 0 A_StartSound("ter/mechstep", CHAN_BODY);
			"####" DDDD 1 A_NaziChase();
			Loop;
		Missile:
			"####" E 15 A_FaceTarget();
			"####" F 5 A_SpawnProjectile(projectile, 30, 0, 0);
			"####" G 5 A_SpawnProjectile("TerBeam", 30, 0, 0);
			"####" H 5 A_SpawnProjectile("TerBeam", 30, 0, 0);
			"####" G 5 A_SpawnProjectile("TerBeam", 30, 0, 0);
			"####" H 5 A_SpawnProjectile("TerBeam", 30, 0, 0);
			Goto Chase;
		Death:
			"####" A 1 A_Scream();
			"####" A 70;
			"####" I 5;
			"####" J 5;
			"####" K 5;
			"####" L -1;
			Stop;
	}
}

// Exploding barrel (tile 106, SpawnBarrel): s_barrelstand, then s_barreldie: SPR_BARREL x2,
// BARRELBOOM1 (A_Barrel), BOOM2 (A_BarrelAttack), BOOM3, BARRELDEAD. 150 hit points.
class TerExplosiveBarrel : ExplosiveOilDrum
{
	Default { Health 150; }
	States
	{
		Spawn:
			TBRL A -1;
			Stop;
		Death:
			TBRL A 1;
			TBRL B 5 Bright A_StartSound("ter/boom", CHAN_AUTO);
			TBRL C 5 Bright A_Explode();
			TBRL D 5 Bright;
			TBRL E -1;
			Stop;
	}
}


// Stock-code bosses with TER's drops (prjtoteisensdlsrc wl_state.cpp KillActor).
// gretelobj: bo_chaingun
class TerGretel : GretelGrosse
{
	Default { DropItem "WolfChaingun"; }
}

// fatobj: bo_key1 (see TerKarlGrosse)
class TerFat : Fettgesicht
{
	Default { DropItem "YellowKey"; }

	override void A_WolfBossDeath()
	{
		A_DeathDrop();
		Super.A_WolfBossDeath();
	}
}

// mechahitlerobj: a boss of its own in TER (s_bossdie, no Hitler steps out); bo_key1 on
// mapon 4 and 33, bo_chaingun elsewhere
class TerMechaHitler : HitlerMech
{
	Default { DropItem "WolfChaingun"; }

	void TerMechDrop()
	{
		ParsedMap pm = TotenEisenritterGame.CurrentMap();
		int slot = pm ? TotenEisenritterGame.SlotOf(pm) : -1;
		A_SpawnItemEx((slot == 4 || slot == 33) ? "YellowKey" : "WolfChaingun");
	}

	States
	{
		Death:
			"####" H 5 A_Scream();
			"####" IJ 5;
			"####" K 0 TerMechDrop();
			"####" K 1 A_WolfBossDeath();
			"####" K -1;
			Stop;
	}
}

// realhitlerobj: bo_key4 (the iron key)
class TerHitler : Hitler
{
	Default { DropItem "TerIronKey"; }

	override void A_WolfBossDeath()
	{
		A_DeathDrop();
		Super.A_WolfBossDeath();
	}
}

// Enemy base sprites (ClassicBase.BaseSprite) the engine only knows once a state uses them
// (as the TC's own ClassicBase SpriteList); without this those enemies had no sprite
class TerSpriteList : Actor
{
	States
	{
		SpriteList:
			TCYB A 0;
			TGD2 A 0;
			TKRL A 0;
			TMCH A 0;
			TMUM A 0;
			TSCI A 0;
			TSPC A 0;
			TSS2 A 0;
			TSS3 A 0;
			TWAF A 0;
		Stop;
	}
}
