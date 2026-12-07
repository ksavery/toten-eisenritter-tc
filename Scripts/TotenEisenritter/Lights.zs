// Dynamic lighting & sector shading for Project: Toten Eisenritter. TER's lamps
// are all stock statics (its statinfo adds no light sources), which the TC's own
// lamp classes light; WolfModLighting keeps their light and adds a soft boost.
class TotenEisenritterLights : WolfModLighting
{
	override bool Active() { return TotenEisenritterGame.Playing(); }
	override String ShadeCVarName() { return "toten_eisenritter_shadestrength"; }

	// Ceiling lamps with a floor pool drawn in (found by their sprite rows)
	override String PoolSprites() { return "LIT3A0 LIT5A0 POB3A0"; }
	override String PoolDataSet() { return "TER"; }
}
