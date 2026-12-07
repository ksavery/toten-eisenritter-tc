// Project: Toten Eisenritter (LY203 Productions, 2005 / Wolf4SDL) GameExtension hooks.
class TotenEisenritterGame
{
	const EXT = "TER";
	const MAPBASE = 9000;
	const MAPS = 60;

	static clearscope bool IsGame(String ext) { return ext.MakeUpper() == "TER"; }

	static clearscope int SlotOf(ParsedMap pm)
	{
		if (!pm || !IsGame(pm.extension)) { return -1; }
		return pm.mapnum - MAPBASE - 1;
	}

	static clearscope ParsedMap CurrentMap()
	{
		MapHandler h = MapHandler.Get();
		if (!h) { return null; }
		return h.curmap ? h.curmap : h.queuedmap;
	}

	static clearscope bool Playing()
	{
		ParsedMap pm = CurrentMap();
		return pm && IsGame(pm.extension);
	}
}

class TotenEisenritterExtension : GameExtension
{
	override bool Handles(String ext) { return TotenEisenritterGame.IsGame(ext); }

	// The weapon cheats give the game's own weapons only: its Ter guns (not the TerStat
	// pickups, variants of them) and the four stock ones it keeps
	override bool CheatWeapon(String game, Class<Weapon> cls)
	{
		if (cls == "WolfKnife" || cls == "WolfPistol" || cls == "WolfMachineGun" || cls == "WolfChaingun") { return true; }
		return String.Format("%s", cls.GetClassName()).Left(3) ~== "Ter" && !(String.Format("%s", cls.GetClassName()).Left(7) ~== "TerStat");
	}
	override void ListGames(in out Array<String> exts) { exts.Push(TotenEisenritterGame.EXT); }
	override bool IsDefault() { return true; }
	override String DataSet(String ext) { return TotenEisenritterGame.IsGame(ext) ? TotenEisenritterGame.EXT : ""; }
	override String Title(String ext) { return TotenEisenritterGame.IsGame(ext) ? "Project: Toten Eisenritter" : ""; }
	override String HighScorePrefix(String game) { return TotenEisenritterGame.IsGame(game) ? "ter_highscore_" : ""; }
	override int GameType(String ext) { return 0; }
	override int MapNumber(String ext, int slot) { return TotenEisenritterGame.IsGame(ext) ? TotenEisenritterGame.MAPBASE + slot + 1 : -1; }

	// --- Menus & Presentation -----------------------------------------------

	override bool SkipIntro(String game) { return true; }
	override bool ReadThis(String game) { return true; }
	override int Episode(String game) { return TotenEisenritterGame.IsGame(game) ? 9 : -1; } // the TC's LEVEL episode; 0 is Wolf3D Episode 1

	override String IntroGraphic(String game, String which)
	{
		switch (Name(which))
		{
			case 'title': return "TERV0087";
			case 'credits': return "TERV0089";
		}
		return "";
	}

	override TextureID MenuTexture(String game, String name, int usetype)
	{
		int pic = 0;
		switch (Name(name))
		{
			case 'M_MENU': // the main menu's heading (MenuDef StripTitle "M_Menu")
			case 'M_OPTIONS': pic = 10; break;
			case 'M_SEL1': pic = 11; break;
			case 'M_SEL2': pic = 12; break;
			case 'M_SELCT0': pic = 13; break;
			case 'M_SELCT1': pic = 14; break;
			case 'SNDMNU_TITLE': pic = 15; break;
			case 'M_CNTRLS':
			case 'M_GCNTRLS': pic = 18; break;
			case 'SKILL1': pic = 19; break;
			case 'SKILL2': pic = 20; break;
			case 'SKILL3': pic = 21; break;
			case 'SKILL4': pic = 22; break;
			case 'OPTMNU_CONTROLS': pic = 26; break;
			case 'M_CUSTOM': pic = 27; break;
			case 'M_LOADGM': pic = 28; break;
			case 'M_SAVEGM': pic = 29; break;
			case 'SCORES': pic = 90; break;
		}
		if (pic > 0)
		{
			TextureID tex = TexMan.CheckForTexture(String.Format("TERV%04d", pic), usetype);
			if (tex.IsValid()) { return tex; }
		}
		return Super.MenuTexture(game, name, usetype);
	}

	override int FadeColor(String game) { return 0x000000; }
	override int IntermissionColor(String game) { return 0x004040; } // VIEWCOLOR 0x7f (wl_inter.cpp, wl_game.cpp bordercol)

	override int DoorSound(String game, PolyobjectHandle po, bool pushwall)
	{
		if (TotenEisenritterGame.IsGame(game)) { return pushwall ? 12 : 11; }
		return -1;
	}

	// The menus (prjtoteisensdlsrc wl_menu.h, not SPEAR): ClearMScreen fills with BORDCOLOR 0,
	// black (FadeColor above); DrawWindow fills with BKGDCOLOR 0, black, and DrawOutline
	// edges it with DEACTIVE 0x19 above and left and BORD2COLOR 0x19 below and right, both
	// #707070; greyed-out entries are DEACTIVE too
	override bool, Color, Color, Color WindowColors(String game)
	{
		return true, 0x000000, 0x707070, 0x707070;
	}

	override int DisabledColor(String game) { return Font.FindFontColor("Palette19"); }

	// No DrawBackdrop: TER keeps Wolf3D's VIEWCOLOR 0x7f (teal) around the view and on
	// the intermission screen, the TC's default fill.

	// --- Authentic 60-level vgaCeiling[] from prjtoteisensdlsrc/wl_draw.cpp -

	// Remap plane-1 codes 1..8 before Wolf3D-TC scans for player starts (orb-tc 8d30124).
	override void PrepareMap(ParsedMap pm)
	{
		if (!TotenEisenritterGame.IsGame(pm.extension)) { return; }
		for (int i = 0; i < pm.planes[1].Size(); i++)
		{
			int c = pm.planes[1][i];
			if (c >= 1 && c <= 8) { pm.planes[1][i] = 0x1000 + c - 1; }
		}
	}

	override int, int, String, String, bool LevelFlats(String game, ParsedMap map)
	{
		if (!TotenEisenritterGame.IsGame(game)) { return -1, -1, "", "", false; }

		static const int ceilings[] = {
			0x71, 0x71, 0x71, 0x1D, 0x1D, 0x1D, 0xD7, 0x1D, 0x1D, 0x1D,
			0x2D, 0x1D, 0x1D, 0x10, 0x1D, 0x00, 0x00, 0x71, 0x71, 0x71,
			0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
			0x00, 0x00, 0x00, 0x1D, 0x71, 0x71, 0x71, 0x71, 0x00, 0x0D,
			0x71, 0x00, 0x0D, 0x0D, 0x71, 0x71, 0x3F, 0xDC, 0xDB, 0x00,
			0x19, 0xDE, 0xDE, 0xDE, 0xDF, 0xD0, 0xD0, 0xD0, 0x00, 0x00
		};
		// vgaFloor[] (TER's VGAClearScreen draws a floor colour per level too: snow, ice, mud...)
		static const int floors[] = {
			0x10, 0x10, 0x10, 0x19, 0x19, 0x19, 0xD7, 0x19, 0x19, 0x19,
			0x00, 0x19, 0x19, 0x19, 0x19, 0x19, 0x00, 0xD8, 0xD8, 0xD8,
			0x19, 0x19, 0x00, 0x00, 0x00, 0x00, 0x6C, 0x6C, 0x6C, 0x6C,
			0xA1, 0xA1, 0xA1, 0x1D, 0xA1, 0x6D, 0x19, 0x19, 0x19, 0x19,
			0x19, 0x19, 0x19, 0x19, 0xD0, 0xD0, 0xD0, 0xDC, 0xDC, 0x19,
			0x19, 0x19, 0xD0, 0xD0, 0xD0, 0x19, 0x1D, 0x1D, 0xD0, 0xD0
		};
		int slot = clamp(TotenEisenritterGame.SlotOf(map), 0, ceilings.Size() - 1);
		return ceilings[slot], floors[slot], "", "", false;
	}

	override ParsedMap StartingMap(MapHandler handler)
	{
		CVar cv = CVar.FindCVar("toten_eisenritter_startmap");
		String target = cv ? cv.GetString() : "";
		if (!target.Length())
		{
			if (g_modgame.Length() && !TotenEisenritterGame.IsGame(g_modgame)) { return null; }
			for (int m = 0; m < handler.parsedmaps.maps.Size(); m++)
			{
				ParsedMap pm = handler.parsedmaps.maps[m];
				if (TotenEisenritterGame.IsGame(pm.extension) && pm.mapnum == TotenEisenritterGame.MAPBASE + 1) { return pm; }
			}
			return null;
		}

		target.Substitute("_", " ");
		int slot = target.ToInt();
		bool isNum = (slot > 0 || target == "0");
		ParsedMap start;
		for (int m = 0; m < handler.parsedmaps.maps.Size(); m++)
		{
			ParsedMap pm = handler.parsedmaps.maps[m];
			if (!TotenEisenritterGame.IsGame(pm.extension)) { continue; }
			if (isNum && pm.mapnum == TotenEisenritterGame.MAPBASE + slot + 1) { start = pm; break; }
			if (!isNum && pm.mapname ~== target) { start = pm; break; }
		}
		if (cv) { cv.SetString(""); }
		return start;
	}

	// Project: Toten Eisenritter's 4-skill hit points (starthitpoints[][] in its
	// wl_act2.cpp; the plain Hitler's are hard-coded in SpawnNormalHitler). TER's
	// own enemies carry theirs in Scripts/Custom/TerActors.zs. The TC scales health
	// by these per-skill values in PostBeginPlay, so they go in skillhealth*, not
	// Health; skills past four use the first slot.
	override void SetupEnemy(String game, ClassicBase mo)
	{
		if (!TotenEisenritterGame.IsGame(game) || !mo) { return; }

		int h0 = -1, h1, h2, h3;
		Name cn = mo.GetClassName();
		switch (cn)
		{
			case 'Guard':        h0 = 25;   h1 = 25;   h2 = 25;   h3 = 25;   break;
			case 'Officer':      h0 = 50;   h1 = 50;   h2 = 50;   h3 = 50;   break;
			case 'SS':           h0 = 100;  h1 = 100;  h2 = 100;  h3 = 100;  break;
			case 'Dog':          h0 = 1;    h1 = 1;    h2 = 1;    h3 = 1;    break;
			case 'Mutant':       h0 = 45;   h1 = 55;   h2 = 55;   h3 = 65;   break;
			case 'HansGrosse':   h0 = 850;  h1 = 950;  h2 = 1050; h3 = 1200; break;
			case 'DrSchabbs':    h0 = 1450; h1 = 1550; h2 = 1750; h3 = 2500; break;
			case 'FakeHitler':   h0 = 170;  h1 = 260;  h2 = 350;  h3 = 420;  break;
			case 'HitlerMech':   h0 = 800;  h1 = 950;  h2 = 1050; h3 = 1200; break;
			case 'Hitler':       h0 = 1250; h1 = 1450; h2 = 1550; h3 = 1700; break;
			case 'GretelGrosse': h0 = 140;  h1 = 150;  h2 = 180;  h3 = 300;  break;
			case 'Giftmacher':   h0 = 350;  h1 = 450;  h2 = 550;  h3 = 600;  break;
			case 'Fettgesicht':  h0 = 950;  h1 = 950;  h2 = 1050; h3 = 1200; break;
			case 'WolfSpectre':  h0 = 5;    h1 = 10;   h2 = 15;   h3 = 25;   break;
			case 'AngelofDeath': h0 = 1450; h1 = 1550; h2 = 1650; h3 = 2000; break;
			case 'TransGrosse':  h0 = 850;  h1 = 950;  h2 = 1050; h3 = 1200; break;
			case 'UberMutant':   h0 = 1050; h1 = 1150; h2 = 1250; h3 = 1400; break;
			case 'BarnacleWilhelm': h0 = 950; h1 = 1050; h2 = 1150; h3 = 1300; break;
			case 'DeathKnight':  h0 = 1250; h1 = 1350; h2 = 1450; h3 = 1600; break;
		}
		if (h0 > 0) { mo.skillhealth0 = h0; mo.skillhealth1 = h1; mo.skillhealth2 = h2; mo.skillhealth3 = h3; }
		if (skill > 3) { mo.skillhealth0 = mo.skillhealth3; }
	}

	// TER's own status bar (VGAGRAPH 86-130, Wolf3D 1.4 layout; WolfModBase/StatusBar.zs).
	// prjtoteisensdlsrc wl_agent.cpp: score LatchNumber(5,16,7), lives (14,16,2).
	override bool DrawStatusBar(String game, ClassicStatusBar sb, int points, int lives)
	{
		ParsedMap pm = MapHandler.GetCurrentMap();
		if (!pm || !TotenEisenritterGame.IsGame(pm.extension)) { return false; }
		// prjtoteisensdlsrc wl_agent.cpp: DrawScore 5,16 (7 digits), DrawLives 14,16 (2),
		// DrawAmmo 27,16 (3 digits; the knife shows 0), DrawWeapon 32,8 with TER's own
		// pictures for its new guns, DrawKeys adds the rusty (142) and iron (143) keys at 38
		PlayerInfo player = sb.CPlayer;
		Weapon w = player ? player.ReadyWeapon : null;
		int pic = w is "TerMauser" ? 135 : w is "TerSTG44" ? 136 : w is "TerMissileLauncher" ? 137 :
			w is "TerFlamethrower" ? 138 : w is "TerLightningGun" ? 139 : w is "TerSten" ? 140 : -1;
		if (!WolfModStatusBar.Draw(sb, "TERV", TotenEisenritterGame.SlotOf(pm) + 1, // DrawLevel: mapon+1, 1-60
			 points, lives, 5, 7, 14, 2, weaponpic: pic, ammowidth: 3)) { return false; }
		Actor mo = player.mo;
		if (w is "WolfKnife") { WolfModStatusBar.Number(sb, "TERV", 27, 3, 0); }
		WolfModStatusBar.Pic(sb, "TERV", mo.FindInventory("TerBronzeKey", true) ? 142 : 95, 304, 4);
		WolfModStatusBar.Pic(sb, "TERV", mo.FindInventory("TerIronKey", true) ? 143 : 95, 304, 20);
		return true;
	}
}
