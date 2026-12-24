package mobile.objects;

#if TOUCH_CONTROLS

import backend.FunkinFileSystem;
import mobile.FunkinMobileConfig;
import mobile.MobileButton;

import mobile.Hitbox;
import openfl.display.BitmapData;
import openfl.display.Shape;
import openfl.geom.Matrix;
import flixel.util.FlxColor;
import objects.Note;

class FunkinHitbox extends Hitbox {
	public var currentMode:String;
	public var showHints:Bool;
	public function new(?mode:String, ?showHints:Bool):Void
	{
		super('NONE', 0.7, false); //false means library's hitbox creation is disabled.
		currentMode = mode; //use this there.
		this.showHints = showHints;

		if (mode == 'V Slice') //override this name.
		{
			var mania = Note.maniaKeys;
			if (mania == 4) {
				addHint('"buttonNote1', ["NOTE_LEFT"], 0, PlayState.hitboxPositions[0], 0, 140, Std.int(FlxG.height), 0xFFC24B99);
				addHint('"buttonNote2', ["NOTE_DOWN"], 1, PlayState.hitboxPositions[1], 0, 140, Std.int(FlxG.height), 0xFF00FFFF);
				addHint('"buttonNote3', ["NOTE_UP"], 2, PlayState.hitboxPositions[2], 0, 140, Std.int(FlxG.height), 0xFF12FA05);
				addHint('"buttonNote4', ["NOTE_RIGHT"], 3, PlayState.hitboxPositions[3], 0, 140, Std.int(FlxG.height), 0xFFF9393F);
			} else {
				for (i in 0...mania+1) {
					addHint('buttonNote${i+1}', ['${mania}K_NOTE_${i+1}'], i, PlayState.hitboxPositions[i], 0, 110, Std.int(FlxG.height), 0xFFFFFFFF);
				}
			}
		}
		else
		{
			var Custom:String = mode != null ? mode : ClientPrefs.data.hitboxMode;
			//Use Seperated Mania File like in JS Engine Shaggy Mod
			var maniaHitbox:String = 'Mania ${Note.maniaKeys}';
			trace('maniaHitbox: $maniaHitbox');
			if (FunkinMobileConfig.hitboxModes.exists(maniaHitbox) && Note.maniaKeys != 4) {
				trace('maniaHitbox found');
				Custom = maniaHitbox;
			}

			if (!FunkinMobileConfig.hitboxModes.exists(Custom) || (Note.maniaKeys != 4 && Custom != maniaHitbox))
			{
				var keys:Int = Note.maniaKeys;
				var laneWidth:Int = Std.int(FlxG.width / keys);
				for (i in 0...keys)
				{
					var id:String = keys == 4 ? ['NOTE_LEFT', 'NOTE_DOWN', 'NOTE_UP', 'NOTE_RIGHT'][i] : '${keys}K_NOTE_${i + 1}';
					addHint('buttonNote${i + 1}', [id], i, laneWidth * i, 0, laneWidth, FlxG.height, [0xFFC24B99, 0xFF00FFFF, 0xFF12FA05, 0xFFF9393F][i % 4]);
				}
				scrollFactor.set();
				updateTrackedButtons();
				instance = this;
				return;
			}

			var currentHint = FunkinMobileConfig.hitboxModes.get(Custom).hints;
			if (FunkinMobileConfig.hitboxModes.get(Custom).none != null)
				currentHint = FunkinMobileConfig.hitboxModes.get(Custom).none;
			if (ClientPrefs.data.extraKeys == 1 && FunkinMobileConfig.hitboxModes.get(Custom).single != null)
				currentHint = FunkinMobileConfig.hitboxModes.get(Custom).single;
			if (ClientPrefs.data.extraKeys == 2 && FunkinMobileConfig.hitboxModes.get(Custom).double != null)
				currentHint = FunkinMobileConfig.hitboxModes.get(Custom).double;
			if (ClientPrefs.data.extraKeys == 3 && FunkinMobileConfig.hitboxModes.get(Custom).triple != null)
				currentHint = FunkinMobileConfig.hitboxModes.get(Custom).triple;
			if (ClientPrefs.data.extraKeys == 4 && FunkinMobileConfig.hitboxModes.get(Custom).quad != null)
				currentHint = FunkinMobileConfig.hitboxModes.get(Custom).quad;
			if (ClientPrefs.data.extraKeys != 0 && FunkinMobileConfig.hitboxModes.get(Custom).hints != null)
				currentHint = FunkinMobileConfig.hitboxModes.get(Custom).hints;

			for (buttonData in currentHint)
			{
				var buttonName:String = buttonData.button;
				var buttonIDs:Array<String> = buttonData.buttonIDs;
				var buttonUniqueID:Int = buttonData.buttonUniqueID;
				var buttonX:Float = buttonData.position[0];
				var buttonY:Float = buttonData.position[1];
				var buttonWidth:Int = buttonData.scale[0];
				var buttonHeight:Int = buttonData.scale[1];
				var buttonColor = buttonData.color;
				var buttonReturn = buttonData.returnKey;
				var location = ClientPrefs.data.hitboxLocation;
				var addButton:Bool = false;
				if (buttonData.buttonUniqueID == null) buttonUniqueID = -1; // -1 means not setted.

				switch (location) {
					case 'Top':
						if (buttonData.topPosition != null) {
							buttonX = buttonData.topPosition[0];
							buttonY = buttonData.topPosition[1];
						}
						if (buttonData.topScale != null) {
							buttonWidth = buttonData.topScale[0];
							buttonHeight = buttonData.topScale[1];
						}
						if (buttonData.topColor != null) buttonColor = buttonData.topColor;
						if (buttonData.topReturnKey != null) buttonReturn = buttonData.topReturnKey;
					case 'Middle':
						if (buttonData.middlePosition != null) {
							buttonX = buttonData.middlePosition[0];
							buttonY = buttonData.middlePosition[1];
						}
						if (buttonData.middleScale != null) {
							buttonWidth = buttonData.middleScale[0];
							buttonHeight = buttonData.middleScale[1];
						}
						if (buttonData.middleColor != null) buttonColor = buttonData.middleColor;
						if (buttonData.middleReturnKey != null) buttonReturn = buttonData.middleReturnKey;
					case 'Bottom':
						if (buttonData.bottomPosition != null) {
							buttonX = buttonData.bottomPosition[0];
							buttonY = buttonData.bottomPosition[1];
						}
						if (buttonData.bottomScale != null) {
							buttonWidth = buttonData.bottomScale[0];
							buttonHeight = buttonData.bottomScale[1];
						}
						if (buttonData.bottomColor != null) buttonColor = buttonData.bottomColor;
						if (buttonData.bottomReturnKey != null) buttonReturn = buttonData.bottomReturnKey;
				}

				if (ClientPrefs.data.extraKeys == 0 && buttonData.extraKeyMode == 0 ||
				   ClientPrefs.data.extraKeys == 1 && buttonData.extraKeyMode == 1 ||
				   ClientPrefs.data.extraKeys == 2 && buttonData.extraKeyMode == 2 ||
				   ClientPrefs.data.extraKeys == 3 && buttonData.extraKeyMode == 3 ||
				   ClientPrefs.data.extraKeys == 4 && buttonData.extraKeyMode == 4 ||
				   buttonData.extraKeyMode == null)
				{
					addButton = true;
				}

				for (i in 1...5) {
					var buttonString = 'buttonExtra${i}';
					if (buttonData.button == buttonString && buttonReturn == null)
						buttonReturn = ClientPrefs.data.mobileExtraKeyReturns[i-1];
				}
				if (addButton)
					addHint(buttonName, buttonIDs, buttonUniqueID, buttonX, buttonY, buttonWidth, buttonHeight, CoolUtil.colorFromString(buttonColor), buttonReturn);
			}
		}

		scrollFactor.set();
		updateTrackedButtons();

		instance = this;
	}

	override function createHintGraphic(Width:Int, Height:Int, Color:Int = 0xFFFFFF, ?isLane:Bool = false):BitmapData
	{
		var shape:Shape = new Shape();
		shape.graphics.beginFill(Color);
		switch (ClientPrefs.data.hitboxType) {
			case "No Gradient":
				var matrix:Matrix = new Matrix();
				matrix.createGradientBox(Width, Height, 0, 0, 0);
				if (isLane)
					shape.graphics.beginFill(Color);
				else
					shape.graphics.beginGradientFill(RADIAL, [Color, Color], [0, alpha], [60, 255], matrix, PAD, RGB, 0);
				shape.graphics.drawRect(0, 0, Width, Height);
				shape.graphics.endFill();
			case "No Gradient (Old)":
				shape.graphics.lineStyle(10, Color, 1);
				shape.graphics.drawRect(0, 0, Width, Height);
				shape.graphics.endFill();
			case "Gradient":
				shape.graphics.lineStyle(3, Color, 1);
				shape.graphics.drawRect(0, 0, Width, Height);
				shape.graphics.lineStyle(0, 0, 0);
				shape.graphics.drawRect(3, 3, Width - 6, Height - 6);
				shape.graphics.endFill();
				if (isLane)
					shape.graphics.beginFill(Color);
				else
					shape.graphics.beginGradientFill(RADIAL, [Color, FlxColor.TRANSPARENT], [alpha, 0], [0, 255], null, null, null, 0.5);
				shape.graphics.drawRect(3, 3, Width - 6, Height - 6);
				shape.graphics.endFill();
		}

		var bitmap:BitmapData = new BitmapData(Width, Height, true, 0);
		bitmap.draw(shape);
		return bitmap;
	}

	override public function createHint(name:Array<String>, uniqueID:Int, x:Float, y:Float, width:Int, height:Int, color:Int = 0xFFFFFF, ?returned:String):MobileButton
	{
		var hint:MobileButton = new MobileButton(x, y, returned);
		hint.loadGraphic(createHintGraphic(width, height, color));
		var VSliceAllowed:Bool = (currentMode == 'V Slice' && Note.maniaKeys < 10);

		if (showHints && !VSliceAllowed) {
			var doHeightFix:Bool = false;
			if (height == 144) doHeightFix = true;

			//Up Hint
			hint.hintUp = new FlxSprite();
			hint.hintUp.loadGraphic(createHintGraphic(width, Math.floor(height * (doHeightFix ? 0.060 : 0.020)), color, true));
			hint.hintUp.x = x;
			hint.hintUp.y = hint.y;

			//Down Hint
			hint.hintDown = new FlxSprite();
			hint.hintDown.loadGraphic(createHintGraphic(width, Math.floor(height * (doHeightFix ? 0.060 : 0.020)), color, true));
			hint.hintDown.x = x;
			hint.hintDown.y = hint.y + hint.height / (doHeightFix ? 1.060 : 1.020);
		}

		hint.solid = false;
		hint.immovable = true;
		hint.scrollFactor.set();
		hint.alpha = 0.00001;
		hint.IDs = name;
		hint.uniqueID = uniqueID;
		hint.onDown.callback = function()
		{
			onButtonDown?.dispatch(hint, name, uniqueID);
			if (hint.alpha != alpha && !VSliceAllowed)
				hint.alpha = alpha;
			if ((hint.hintUp?.alpha != 0.00001 || hint.hintDown?.alpha != 0.00001) && hint.hintUp != null && hint.hintDown != null && !VSliceAllowed)
				hint.hintUp.alpha = hint.hintDown.alpha = 0.00001;
		}
		hint.onOut.callback = hint.onUp.callback = function()
		{
			onButtonUp?.dispatch(hint, name, uniqueID);
			if (hint.alpha != 0.00001 && !VSliceAllowed)
				hint.alpha = 0.00001;
			if ((hint.hintUp?.alpha != alpha || hint.hintDown?.alpha != alpha) && hint.hintUp != null && hint.hintDown != null && !VSliceAllowed)
				hint.hintUp.alpha = hint.hintDown.alpha = alpha;
		}
		#if FLX_DEBUG
		hint.ignoreDrawDebug = true;
		#end
		return hint;
	}
}
#end
