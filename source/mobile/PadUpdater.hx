package mobile;

#if TOUCH_CONTROLS
import flixel.FlxBasic;
import flixel.FlxG;

/**
 * Updates the active menu pad once, before any menu code runs.
 * `justPressed` is then true for exactly one frame, like a keyboard key.
 * Updating it from inside the state left the press readable for two frames.
 */
class PadUpdater extends FlxBasic
{
	override function update(elapsed:Float)
	{
		if (FlxG.state == null) return;

		var pad = TouchControls.manager()?.mobilePad;
		if (pad == null || !pad.exists) return;

		pad.active = false; // the state must not update it a second time
		pad.update(elapsed);
	}
}
#end
