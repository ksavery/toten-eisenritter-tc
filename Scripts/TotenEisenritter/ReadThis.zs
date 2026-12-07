// Read This! (main menu and F1): Project: Toteneisenritter's own help text, Helpart.TER from
// the game's download (tools/games.py), drawn by WolfModReadThis (WL_TEXT.C layout, page
// edges VGAGRAPH 6-9, white page counter on the dark bottom box).
class TerReadThis : WolfModReadThis
{
	override void Configure() { Super.Configure(); helpfile = "Data/TER/Helpart.TER"; prefix = "TERV"; countercolor = 0xFFFFFFFF; }
}

class TerHelpMenu : WolfModHelpMenu
{
	override Name ReaderFor() { return 'TerReadThis'; }
}

// Intermission text (prjtoteisensdlsrc wl_text.cpp IntermissionScreens): entering floor N,
// on a new game, the next floor or after a death, TER shows INTART<N>.TER when the game has
// one (12 floors do), laid out like the help pages.
class TerIntermission : TerReadThis
{
	override void Configure()
	{
		Super.Configure();
		let h = TerRules(EventHandler.Find("TerRules"));
		helpfile = h ? h.pendingart : "";
		music = "";
	}
}
