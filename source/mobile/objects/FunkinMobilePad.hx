package mobile.objects;

#if TOUCH_CONTROLS

import backend.FunkinFileSystem;
import mobile.FunkinMobileConfig;
import mobile.FunkinMobileConfig.FunkinMobileButtonsData;
import mobile.MobileButton;

import mobile.MobilePad;
import flixel.graphics.frames.FlxTileFrames;
import flixel.graphics.FlxGraphic;
import openfl.display.BitmapData;
import openfl.utils.Assets;
import flixel.math.FlxPoint;
import flixel.util.FlxColor;

class FunkinMobilePad extends MobilePad {
	override public function createVirtualButton(x:Float, y:Float, framePath:String, ?scale:Float = 1.0, ?ColorS:Int = 0xFFFFFF, ?returned:String):MobileButton {
		var frames:FlxGraphic;

		final path:String = FunkinMobileConfig.mobileFolderPath + 'MobilePad/Textures/$framePath.png';
		#if MODS_ALLOWED
		final modsPath:String = Paths.modFolders('mobile/MobilePad/Textures/$framePath.png');
		if(FunkinFileSystem.exists(modsPath))
			frames = FlxGraphic.fromBitmapData(FunkinFileSystem.getBitmapData(modsPath), true);
		else #end if(Assets.exists(path))
			frames = FlxGraphic.fromBitmapData(Assets.getBitmapData(path, false), true);
		else if(Assets.exists('mobile/MobilePad/Textures/$framePath.png')) // textures embedded by mobile-controls
			frames = FlxGraphic.fromBitmapData(Assets.getBitmapData('mobile/MobilePad/Textures/$framePath.png', false), true);
		else
			frames = FlxGraphic.fromBitmapData(Assets.getBitmapData('mobile/MobilePad/Textures/default.png', false), true);

		var button = new MobileButton(x, y, returned);
		// A finger still held from the previous screen must not press the new button.
		button.allowSwiping = false;
		button.scale.set(scale, scale);
		button.frames = FlxTileFrames.fromGraphic(frames, FlxPoint.get(Std.int(frames.width / 2), frames.height));

		button.updateHitbox();
		button.updateLabelPosition();

		button.bounds.makeGraphic(Std.int(button.width - 50), Std.int(button.height - 50), FlxColor.TRANSPARENT);
		button.centerBounds();

		button.immovable = true;
		button.solid = button.moves = false;
		button.antialiasing = ClientPrefs.data.antialiasing;
		button.tag = framePath.toUpperCase();

		if (ColorS != -1) button.color = ColorS;
		return button;
	}

	public function new(DPad:String, Action:String) {
		super('NONE', 'NONE', 1.0, false); // buttons are built below from Arkose's JSON format

		addMode(FunkinMobileConfig.dpadModes, DPad, 'DPad');
		addMode(FunkinMobileConfig.actionModes, Action, 'Action');
		scrollFactor.set();
		updateTrackedButtons();
	}

	function addMode(modes:Map<String, FunkinMobileButtonsData>, mode:String, type:String):Void {
		if (mode == 'NONE') return;
		var data = modes.get(mode);
		if (data == null) {
			trace('Mobile pad mode "$mode" was not found in ${FunkinMobileConfig.mobileFolderPath}');
			return;
		}
		for (button in data.buttons) {
			var uniqueID:Int = button.buttonUniqueID != null ? button.buttonUniqueID : -1;
			addButton(button.button, button.buttonIDs, uniqueID, button.position[0], button.position[1], button.graphic,
				button.scale ?? 1.0, CoolUtil.colorFromString(button.color ?? 'FFFFFF'), button.returnKey ?? 'NONE', type);
		}
	}
}
#end
