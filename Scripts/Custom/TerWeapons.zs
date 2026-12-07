// Project: Toten Eisenritter's weapons, ammo, health caps and player rules, from its source
// (wl_agent.cpp: attackinfo[][], GunAttack, MissileAttack, FireAttack, BeamAttack,
// ChkAtkAmmo, GiveWeapon, GiveMissile/Oil/Batteries, HealSelf; wl_act2.cpp T_Projectile).
//
// Slots follow TER's keys: 4 Mauser, 5 STG44, 7 missile launcher, 8 flamethrower,
// 9 lightning gun, 0 silenced Sten (1-3 and 6 are the stock knife/pistol/MG/chaingun).
// HUD frames A-E are SPR_xxxREADY, ATK1-4 (tools/gensprites.py).

// --- Ammo --------------------------------------------------------------------
// Bullets are the TC's WolfClip (TER raises the cap to 300, TerRules). TER's three new
// ammo types and their caps (ChkAtkAmmo / Give*): missiles 20, oil 150, batteries 250.

class TerMissiles : Ammo
{
	Default
	{
		Inventory.Amount 1;
		Inventory.MaxAmount 20;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 20;
		Inventory.Icon "I_ROCKET_O";
		Inventory.PickupSound "ter/getammo";
		Inventory.PickupMessage "";
	}
}

class TerOil : Ammo
{
	Default
	{
		Inventory.Amount 10;
		Inventory.MaxAmount 150;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 150;
		Inventory.Icon "I_GAS_O";
		Inventory.PickupSound "ter/getammo";
		Inventory.PickupMessage "";
	}
}

class TerBatteries : Ammo
{
	Default
	{
		Inventory.Amount 20;
		Inventory.MaxAmount 250;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 250;
		Inventory.PickupSound "ter/getammo";
		Inventory.PickupMessage "";
	}
}

// --- Player projectiles (T_Projectile: a player's rocket hits for 130, fire 150, beam 170) --

class TerPlayerRocket : WolfRocketPlayer
{
	Default { DamageFunction (130); }
	States
	{
		Death:
			ROCP A 3 Bright A_StartSound("ter/missilehit", CHAN_AUTO);
			ROCP BC 3 Bright;
			Stop;
	}
}

class TerPlayerFire : WolfFlame
{
	Default { DamageFunction (150); }
}

class TerPlayerBeam : TerBeam
{
	Default { DamageFunction (170); DamageType "Fire"; }
}

// --- Weapons -----------------------------------------------------------------

// Mauser rifle (wp_rifle1): single shot like the pistol (attackinfo row 4), ATKRIFLE1SND,
// gives 8 bullets
class TerMauser : ClassicWeapon
{
	Default
	{
		Inventory.Icon "T018T0"; // status-bar picture: the shipped VGAGRAPH.TER has none for TER's new guns, so its pickup sprite
		AttackSound "ter/atkrifle1";
		Tag "Mauser";
		Inventory.PickupSound "ter/getmachine";
		Weapon.AmmoType "WolfClip";
		Weapon.AmmoGive 8;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 4;
		Weapon.SelectionOrder 4;
		+ClassicWeapon.NOREFIRE
	}
	States
	{
		Ready:
			TRIF A 1 A_WeaponReady();
			Loop;
		Fire:
			TRIF B 3;
			TRIF C 3 Bright A_FireGun(2.0);
			TRIF D 3;
			TRIF E 3;
			TRIF A 0 A_Refire();
			Goto Ready;
	}
}

// STG44 (wp_rifle2): automatic like the machine gun (row 5), ATKRIFLE2SND, gives 10
class TerSTG44 : ClassicWeapon
{
	Default
	{
		Inventory.Icon "T018U0"; // status-bar picture: the shipped VGAGRAPH.TER has none for TER's new guns, so its pickup sprite
		AttackSound "ter/atkrifle2";
		Tag "STG44";
		Inventory.PickupSound "ter/getmachine";
		Weapon.AmmoType "WolfClip";
		Weapon.AmmoGive 10;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 5;
		Weapon.SelectionOrder 3;
	}
	States
	{
		Ready:
			TRF2 A 1 A_WeaponReady();
			Loop;
		Fire:
			TRF2 B 3;
		Hold:
			TRF2 C 3 Bright A_FireGun(3.0);
			TRF2 D 3 A_ReFire();
			TRF2 E 3;
			Goto Ready;
	}
}

// Silenced Sten (wp_stengun): single shot (row 7), ATKSTENSND, gives 12 — and it is the one
// gun that doesn't set madenoise, so firing it doesn't wake the floor's enemies
class TerSten : ClassicWeapon
{
	Default
	{
		Inventory.Icon "T018S0"; // status-bar picture: the shipped VGAGRAPH.TER has none for TER's new guns, so its pickup sprite
		AttackSound "ter/atksten";
		Tag "Silenced Sten";
		Inventory.PickupSound "ter/getmachine";
		Weapon.AmmoType "WolfClip";
		Weapon.AmmoGive 12;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 0;
		Weapon.SelectionOrder 6;
		+ClassicWeapon.NOREFIRE
	}

	// A_FireGun without its MapHandler.ActivateFloorCode noise
	action void A_FireSilent(double spread = 0.0)
	{
		int dmg;
		Actor tgt = AimTarget();
		if (tgt)
		{
			dmg = GameHandler.WolfRandom();
			if (ClassicBase(tgt) && !ClassicBase(tgt).bActive)
			{
				dmg <<= 1;
				if (!(player.cheats & CF_NOTARGET)) { tgt.SetStateLabel("See"); }
			}
			Vector2 offset = tgt.pos.xy - pos.xy;
			int dx = int(abs(offset.x));
			int dy = int(abs(offset.y));
			int dist = (dx > dy ? dx : dy) / 64;
			if (dist < 2) { dmg /= 4; }
			else if (dist < 4) { dmg /= 6; }
			else
			{
				if ((GameHandler.WolfRandom() / 12) < dist) { dmg = 0; }
				else { dmg /= 6; }
			}
		}
		A_FireBullets(spread, spread, 1, dmg, "WolfPuff", FBF_NORANDOM | FBF_USEAMMO);
	}

	States
	{
		Ready:
			TSTN A 1 A_WeaponReady();
			Loop;
		Fire:
			TSTN B 3;
			TSTN C 3 A_FireSilent(2.0);
			TSTN D 3;
			TSTN E 3;
			TSTN A 0 A_Refire();
			Goto Ready;
	}
}

// Missile launcher (wp_mlauncher): one rocket per shot (row 8), MISSILEFIRESND, gives 2
class TerMissileLauncher : ClassicWeapon
{
	Default
	{
		Inventory.Icon "T019A0"; // status-bar picture: the shipped VGAGRAPH.TER has none for TER's new guns, so its pickup sprite
		Tag "Missile Launcher";
		Inventory.PickupSound "ter/gotmlauncher";
		Weapon.AmmoType "TerMissiles";
		Weapon.AmmoGive 2;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 7;
		Weapon.SelectionOrder 2;
		+Weapon.EXPLOSIVE
		+ClassicWeapon.NOREFIRE
	}
	States
	{
		Ready:
			TRLN A 1 A_WeaponReady();
			Loop;
		Fire:
			TRLN B 3;
			TRLN C 3 Bright { A_StartSound("ter/missilefire", CHAN_WEAPON); A_FireProjectile("TerPlayerRocket", 0, 1, 0, -8); }
			TRLN D 3;
			TRLN E 3;
			TRLN A 0 A_Refire();
			Goto Ready;
	}
}

// Flamethrower (wp_ft): automatic (row 9), FLAMETHROWERSND, gives 5 oil
class TerFlamethrower : ClassicWeapon
{
	Default
	{
		Inventory.Icon "T019E0"; // status-bar picture: the shipped VGAGRAPH.TER has none for TER's new guns, so its pickup sprite
		Tag "Flamethrower";
		Inventory.PickupSound "ter/getgatling";
		Weapon.AmmoType "TerOil";
		Weapon.AmmoGive 5;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 8;
		Weapon.SelectionOrder 1;
	}
	States
	{
		Ready:
			TFLM A 1 A_WeaponReady();
			Loop;
		Fire:
			TFLM B 3;
		Hold:
			TFLM C 3 Bright { A_StartSound("ter/flamethrower", CHAN_WEAPON); A_FireProjectile("TerPlayerFire", 0, 1, 0, -8); }
			TFLM D 3 A_ReFire();
			TFLM E 3;
			Goto Ready;
	}
}

// Lightning gun (wp_lightning): automatic (row 10), ZAPSND, gives 10 batteries
class TerLightningGun : ClassicWeapon
{
	Default
	{
		Inventory.Icon "T019C0"; // status-bar picture: the shipped VGAGRAPH.TER has none for TER's new guns, so its pickup sprite
		Tag "Lightning Gun";
		Inventory.PickupSound "ter/getlightning";
		Weapon.AmmoType "TerBatteries";
		Weapon.AmmoGive 10;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 9;
		Weapon.SelectionOrder 0;
	}
	States
	{
		Ready:
			TLGT A 1 A_WeaponReady();
			Loop;
		Fire:
			TLGT B 3;
		Hold:
			TLGT C 3 Bright { A_StartSound("ter/zap", CHAN_WEAPON); A_FireProjectile("TerPlayerBeam", 0, 1, 0, -8); }
			TLGT D 3 A_ReFire();
			TLGT E 3;
			Goto Ready;
	}
}

// --- Health: TER caps health at 200 (HealSelf), so its health pickups heal past 100 ------

class TerDogFood : DogFood { Default { Inventory.MaxAmount 200; } }       // bo_alpo +4
class TerFood : PlateofFood { Default { Inventory.MaxAmount 200; } }       // bo_food +10
class TerFirstAid : FirstAidKit { Default { Inventory.MaxAmount 200; } }   // bo_firstaid +25

// bo_fullheal: HealSelf(99) (to 200), 25 bullets, an extra life and 10,000 points (TER adds
// the points; the TC's Life gives 100 health and no points)
class TerOneUp : Life
{
	States
	{
		Pickup:
			LIFE A 0 {
				if ((!deathmatch && !alwaysapplydmflags) || !sv_nohealth) { A_GiveInventory("Health", 99); }
				A_GiveInventory("WolfClip", 25);
				A_GiveInventory("Score", 10000);
				LifeHandler.GiveLife(self);
				return true;
			}
			Stop;
	}
}

// --- Rules -------------------------------------------------------------------

class TerRules : EventHandler
{
	String pendingart;
	int artserial;
	ui int shownserial;

	void ShowIntermission()
	{
		ParsedMap pm = TotenEisenritterGame.CurrentMap();
		if (!pm) { return; }
		String path = String.Format("Data/TER/INTART%02d.TER", TotenEisenritterGame.SlotOf(pm) + 1);
		if (Wads.CheckNumForFullName(path) < 0) { return; }
		CVar test = CVar.FindCVar("wolfmod_test");
		if (test && (test.GetString() == "smoke" || test.GetString() == "census")) { return; } // headless runs: no menu to dismiss
		pendingart = path;
		artserial++;
	}

	override void UiTick()
	{
		if (artserial != shownserial && gamestate == GS_LEVEL)
		{
			shownserial = artserial;
			Menu.SetMenu("TerIntermission");
		}
	}

	// Floors 51-60 draw doors from the set below DOORWALL (prjtoteisensdlsrc wl_draw.cpp,
	// mapon >= 50): normal 270/271, frame 272/273, elevator 274/275, locks 1-3 276/277,
	// instead of 278-285. Tile codes are global, so swap them on the door lines here.
	override void WorldLoaded(WorldEvent e)
	{
		if (e.IsSaveGame) { return; } // line textures are saved with the level
		if (TotenEisenritterGame.Playing()) { ShowIntermission(); } // new game, next floor, or a death (the level restarts)
		ParsedMap pm = TotenEisenritterGame.CurrentMap();
		if (!pm || TotenEisenritterGame.SlotOf(pm) < 50) { return; }
		for (int i = 0; i < level.sides.Size(); i++)
		{
			Side sd = level.sides[i];
			for (int part = 0; part < 3; part++)
			{
				String name = TexMan.GetName(sd.GetTexture(part));
				if (name.Left(8) != "TER/Wall") { continue; }
				int n = name.Mid(8).ToInt(10);
				if (n < 278 || n > 285) { continue; }
				sd.SetTexture(part, TexMan.CheckForTexture(String.Format("TER/Wall%04d", n - 8), TexMan.Type_Any));
			}
		}
	}

	override void PlayerRespawned(PlayerEvent e) { PlayerEntered(e); }

	override void PlayerEntered(PlayerEvent e)
	{
		if (!TotenEisenritterGame.Playing()) { return; }
		let p = players[e.PlayerNumber].mo;
		if (!p) { return; }
		// HealSelf caps at 200, GiveAmmo at 300 (wl_agent.cpp)
		p.MaxHealth = 200;
		// a new game and every life start at 200 health (wl_main.cpp NewGame, wl_game.cpp
		// Died); the token goes with the rest of the inventory when the player dies
		// floor 60 always gives the gold key (wl_game.cpp GameLoop, mapon == 59)
		ParsedMap pm = TotenEisenritterGame.CurrentMap();
		if (pm && TotenEisenritterGame.SlotOf(pm) == 59 && !p.FindInventory("YellowKey")) { p.GiveInventory("YellowKey", 1); }
		if (!p.FindInventory("TerFreshLife"))
		{
			p.GiveInventory("TerFreshLife", 1);
			p.A_SetHealth(200);
		}
		let clip = p.FindInventory("WolfClip");
		if (clip && clip.MaxAmount < 300) { clip.MaxAmount = 300; }
	}
}

class TerFreshLife : Inventory { Default { +Inventory.UNTOSSABLE; Inventory.MaxAmount 1; } } // not UNDROPPABLE: ClearInventory must take it on death
