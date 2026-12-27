package mobile;

import flixel.FlxG;
import flixel.FlxState;
import backend.ClientPrefs;
#if TOUCH_CONTROLS
import backend.CoolUtil;
import backend.MusicBeatState;
import backend.MusicBeatSubstate;
import mobile.FunkinMobileConfig.FunkinButtonModes;
import objects.Note;
#end

class TouchControls
{
	#if TOUCH_CONTROLS
	static var initialized:Bool = false;
	static var frame:Int = 0;
	static var touchFrame:Int = -10;

	static var touchOwner:MobileControlManager = null;
	static var lastScreen:MobileControlManager = null;
	static var waitingForRelease:Bool = false;

	// After any screen change, input is ignored until every finger has been lifted.
	static function screenLocked():Bool
	{
		var current = manager();
		if (current != lastScreen)
		{
			lastScreen = current;
			waitingForRelease = true;
		}
		if (waitingForRelease && !fingerDown())
			waitingForRelease = false;
		return waitingForRelease;
	}

	// A finger that started this frame on the new screen does not count as held over from the old one.
	static function fingerDown():Bool
	{
		for (touch in FlxG.touches.list)
			if (touch != null && touch.pressed && !touch.justPressed)
				return true;
		return false;
	}

	/** Removes a menu pad while a substate covers it. `ensure` builds a new one on return. */
	public static function releasePad(target:Dynamic, manager:MobileControlManager):Void
	{
		var cls:Class<Dynamic> = Type.getClass(target);
		while (cls != null)
		{
			if (layouts.exists(Type.getClassName(cls)))
			{
				if (manager.mobilePad != null) manager.removeMobilePad();
				return;
			}
			cls = Type.getSuperClass(cls);
		}
	}

	// Remembers which screen the newest touch started on.
	static function claimTouch():Void
	{
		if (touchFrame != frame && FlxG.touches.justStarted().length > 0)
		{
			touchFrame = frame;
			touchOwner = manager();
		}
	}

	/**
	 * A pad press counts only on the screen where the touch started, and only right after it started.
	 * This stops one press from also reaching the menu underneath or the next screen.
	 */
	static function freshTouch():Bool
	{
		claimTouch();
		return !screenLocked() && frame - touchFrame <= 1 && touchOwner != null && touchOwner == manager();
	}
	static var binds:Map<String, Array<String>> = null;

	static final layouts:Map<String, Array<String>> = [
		'options.OptionsState' => ['UP_DOWN', 'A_B'],
		'options.BaseOptionsMenu' => ['FULL', 'A_B_C'],
		'options.ControlsSubState' => ['NONE', 'B'],
		'options.NotesSubState' => ['NONE', 'B_C'],
		'options.NoteOffsetState' => ['FULL', 'A_B_C'],
		'mobile.substates.MobileExtraControl' => ['UP_DOWN', 'OptionsC'],
		'substates.GameplayChangersSubstate' => ['FULL', 'A_B_C'],
		'substates.ResetScoreSubState' => ['LEFT_RIGHT', 'A_B'],
		'substates.GameOverSubstate' => ['NONE', 'A_B'],
		'substates.PauseSubState' => ['FULL', 'A_B'],
		'substates.Prompt' => ['LEFT_RIGHT', 'A_B'],
		'substates.PromptSubState' => ['LEFT_RIGHT', 'A_B'],
		'states.FreeplayState' => ['FULL', 'FREEPLAY'],
		'states.StoryMenuState' => ['FULL', 'A_B_X_Y'],
		'states.FlashingState' => ['NONE', 'A_B'],
		'states.OutdatedState' => ['NONE', 'A_B'],
		'states.CreditsState' => ['UP_DOWN', 'A_B'],
		'states.ModsMenuState' => ['UP_DOWN', 'B'],
		'states.AchievementsMenuState' => ['FULL', 'A_B_C'],
		'states.editors.MasterEditorMenu' => ['FULL', 'A_B'],
		'states.editors.ChartingState' => ['CHART_EDITOR', 'CHART_EDITOR'],
		'states.editors.CharacterEditorState' => ['FULL', 'CHARACTER_EDITOR'],
		'states.editors.DialogueCharacterEditorState' => ['DIALOGUE_PORTRAIT', 'DIALOGUE_PORTRAIT'],
		'states.editors.DialogueEditorState' => ['FULL', 'A_B_X_Y'],
		'states.editors.MenuCharacterEditorState' => ['MENU_CHARACTER', 'MENU_CHARACTER'],
		'states.editors.NoteSplashDebugState' => ['NOTE_SPLASH_DEBUG', 'NOTE_SPLASH_DEBUG'],
		'states.editors.WeekEditorState' => ['UP_DOWN', 'B'],
		'states.editors.EditorPlayState' => ['NONE', 'P'],
		'online.states.OnlineState' => ['UP_DOWN', 'A_B'],
		'online.states.RoomState' => ['FULL', 'B_C_Y_T_M'],
		'online.states.FindRoomState' => ['UP_DOWN', 'B_C'],
		'online.states.SkinsState' => ['FULL', 'A_B_C_D_V_X_Y_Z'],
		'online.states.DownloaderState' => ['LEFT_RIGHT', 'B'],
		'online.states.SetupModsState' => ['UP_DOWN', 'A_B_C'],
		'online.states.OnlineOptionsState' => ['UP_DOWN', 'A_B'],
		'online.states.ResultsState' => ['NONE', 'B_C_T'],
		'online.substates.RoomSettingsSubstate' => ['UP_DOWN', 'A_B'],
		'online.substates.SelectStageSubstate' => ['LEFT_RIGHT', 'A_B'],
		'online.substates.SelectDownloadSubstate' => ['UP_DOWN', 'A_B'],
		'online.substates.TopPlayerSubstate' => ['FULL', 'A_B'],
		'online.substates.SoFunkinSubstate' => ['FULL', 'A_B_S'],
		'online.substates.RequestSubstate' => ['LEFT_RIGHT', 'A_B'],
		'online.substates.PostTextSubstate' => ['NONE', 'B'],
		'online.substates.VerifyCodeSubstate' => ['NONE', 'B']
	];

	public static function init():Void
	{
		if (initialized) return;
		initialized = true;
		FlxG.plugins.addPlugin(new PadUpdater());
		FlxG.signals.postUpdate.add(() ->
		{
			screenLocked();
			claimTouch();
			frame++;
		});
		FunkinMobileConfig.init('MobileControls', CoolUtil.getSavePath(), 'assets/mobile/', [
			['MobilePad/DPadModes', FunkinButtonModes.DPAD],
			['MobilePad/ActionModes', FunkinButtonModes.ACTION],
			['Hitbox/HitboxModes', FunkinButtonModes.HITBOX]
		]);
	}

	// Called from update so cameras reset during create() cannot drop the pad.
	public static function ensure(target:Dynamic, manager:MobileControlManager):Void
	{
		if (manager.mobilePad != null) return;
		// No pad while a substate covers this screen.
		var covering = Std.isOfType(target, FlxState) ? (cast target : FlxState).subState : null;
		if (covering != null && !Std.isOfType(covering, backend.CustomFadeTransition)) return;
		var cls:Class<Dynamic> = Type.getClass(target);
		var layout:Array<String> = null;
		while (cls != null && layout == null)
		{
			layout = layouts.get(Type.getClassName(cls));
			cls = Type.getSuperClass(cls);
		}
		if (layout == null) return;
		init();
		var action:String = layout[1];
		if (action == 'FREEPLAY' && online.GameClient.isConnected()) action = 'FREEPLAY_ONLINE';
		manager.addMobilePad(layout[0], action);
		manager.mobilePad.active = false; // PadUpdater updates it
		// Results are left by tapping the screen; chat and taunt buttons stay.
		if (Type.getClassName(Type.getClass(target)) == 'online.states.ResultsState')
			manager.mobilePad.getButton('buttonB')?.kill();
		manager.addMobilePadCamera();
	}

	public static function manager():MobileControlManager
	{
		var state:FlxState = FlxG.state;
		var sub = state.subState;
		while (sub != null && !Std.isOfType(sub, backend.CustomFadeTransition))
		{
			state = sub;
			sub = state.subState;
		}
		if (Std.isOfType(state, MusicBeatSubstate)) return (cast state : MusicBeatSubstate).mobileManager;
		if (Std.isOfType(state, MusicBeatState)) return (cast state : MusicBeatState).mobileManager;
		return null;
	}

	static function getBinds(key:String):Array<String>
	{
		if (binds == null)
		{
			binds = [
				'note_left' => ['NOTE_LEFT'], 'note_down' => ['NOTE_DOWN'], 'note_up' => ['NOTE_UP'], 'note_right' => ['NOTE_RIGHT'],
				'ui_left' => ['LEFT'], 'ui_down' => ['DOWN'], 'ui_up' => ['UP'], 'ui_right' => ['RIGHT'],
				'accept' => ['A'], 'back' => ['B'], 'pause' => ['P'], 'taunt' => ['T']
			];
			for (keys in Note.maniaKeysList)
				if (keys != 4)
					for (i in 1...keys + 1)
						binds.set('${keys}k_note_$i', ['${keys}K_NOTE_$i']);
		}
		return binds.get(key);
	}

	static function check(key:String, type:Int):Bool
	{
		#if android
		if (key == 'back' || key == 'pause')
		{
			if (type == 0 && FlxG.android.justPressed.BACK) return true;
			if (type == 1 && FlxG.android.pressed.BACK) return true;
			if (type == 2 && FlxG.android.justReleased.BACK) return true;
		}
		#end
		var ids:Array<String> = getBinds(key);
		var current:MobileControlManager = manager();
		if (ids == null || current == null) return false;
		var pad = current.mobilePad;
		var box = current.hitbox;
		return switch (type)
		{
			case 0: (pad != null && freshTouch() && pad.justPressed(ids) == true) || (box != null && box.visible && box.justPressed(ids) == true);
			case 1: (pad != null && pad.pressed(ids) == true) || (box != null && box.visible && box.pressed(ids) == true);
			default: (pad != null && pad.justReleased(ids) == true) || (box != null && box.visible && box.justReleased(ids) == true);
		}
	}
	#end

	public static function bindJustPressed(key:String):Bool
		return #if TOUCH_CONTROLS check(key, 0) #else false #end;

	public static function bindPressed(key:String):Bool
		return #if TOUCH_CONTROLS check(key, 1) #else false #end;

	public static function bindJustReleased(key:String):Bool
		return #if TOUCH_CONTROLS check(key, 2) #else false #end;

	public static function justPressed(button:String):Bool
		return #if TOUCH_CONTROLS freshTouch() && manager()?.mobilePad?.justPressed(button) == true #else false #end;

	public static function pressed(button:String):Bool
		return #if TOUCH_CONTROLS manager()?.mobilePad?.pressed(button) == true #else false #end;

	public static function justReleased(button:String):Bool
		return #if TOUCH_CONTROLS manager()?.mobilePad?.justReleased(button) == true #else false #end;

	public static function released(button:String):Bool
		return #if TOUCH_CONTROLS manager()?.mobilePad?.released(button) == true #else false #end;

	/** Mouse/touch click that did not land on a virtual pad button. Same as FlxG.mouse.justPressed on desktop. */
	public static function mouseJustPressed():Bool
	{
		if (!FlxG.mouse.justPressed) return false;
		#if TOUCH_CONTROLS
		if (screenLocked()) return false;
		var pad = manager()?.mobilePad;
		if (pad != null)
			for (button in pad.members)
				if (button != null && button.visible && FlxG.mouse.overlaps(button, pad.cameras[0]))
					return false;
		#end
		return true;
	}

	public static function tapped():Bool
		return #if TOUCH_CONTROLS ClientPrefs.data.mobilePadAlpha > 0 && mouseJustPressed() #else false #end;

	public static function setKeyboard(enabled:Bool):Void
	{
		#if mobile
		FlxG.stage.window.textInputEnabled = enabled;
		#end
	}
}
