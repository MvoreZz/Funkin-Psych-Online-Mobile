package mobile;

#if TOUCH_CONTROLS
import flixel.FlxBasic;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.system.scaleModes.FillScaleMode;
import flixel.system.scaleModes.RatioScaleMode;
import lime.system.Clipboard;

class ScreenUtil
{
	public static var wideScreen(default, null):WideScreen = new WideScreen();
	public static var touch(default, null):ScreenTouch = new ScreenTouch();

	public static function getCurrentOrientationAsString():String
		return FlxG.stage.stageWidth >= FlxG.stage.stageHeight ? 'Landscape' : 'Portrait';

	// The game is locked to landscape in Project.xml, so orientation requests are ignored.
	public static function setOrientation(width:Int, height:Int, resizeable:Bool, hint:String):Void {}

	public static function isScreenKeyboardShown():Bool
		return FlxG.stage.window.textInputEnabled;

	public static function clipboardHasText():Bool
		return Clipboard.text != null && Clipboard.text.length > 0;

	public static function clipboardGetText():String
		return Clipboard.text;

	public static function clipboardSetText(text:String):Void
		Clipboard.text = text;

	// Android BACK is read directly through FlxG.android, so there is nothing to trigger manually.
	public static function manualBackButton():Void {}

	public static function setActivityTitle(text:String):Void
		FlxG.stage.window.title = text;
}

class WideScreen
{
	public var enabled(default, set):Bool = false;

	public function new() {}

	function set_enabled(value:Bool):Bool
	{
		FlxG.scaleMode = value ? new FillScaleMode() : new RatioScaleMode();
		return enabled = value;
	}
}

class ScreenTouch
{
	public var justPressed(get, never):Bool;
	public var pressed(get, never):Bool;
	public var justReleased(get, never):Bool;

	public function new() {}

	function get_justPressed():Bool
		return FlxG.mouse.justPressed;

	function get_pressed():Bool
		return FlxG.mouse.pressed;

	function get_justReleased():Bool
		return FlxG.mouse.justReleased;

	public function overlaps(object:FlxBasic):Bool
		return Std.isOfType(object, FlxObject) && FlxG.mouse.overlaps(object, object.camera);
}
#end
