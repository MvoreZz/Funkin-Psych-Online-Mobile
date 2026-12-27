package backend;

import flixel.FlxSubState;

class MusicBeatSubstate extends FlxSubState
{
	#if TOUCH_CONTROLS
	public var mobileManager:mobile.MobileControlManager;
	#end

	#if TOUCH_CONTROLS
	override function openSubState(subState:flixel.FlxSubState)
	{
		if (mobileManager != null && !Std.isOfType(subState, backend.CustomFadeTransition))
			mobile.TouchControls.releasePad(this, mobileManager);
		super.openSubState(subState);
	}

	override function draw()
	{
		if (mobileManager != null && subState != null && !Std.isOfType(subState, backend.CustomFadeTransition))
			mobile.TouchControls.releasePad(this, mobileManager);

		// Only the pad that receives input is shown, so a substate's pad does not overlap its parent's.
		if (mobileManager != null && mobileManager.mobilePad != null)
			mobileManager.mobilePad.visible = mobile.TouchControls.manager() == mobileManager;
		super.draw();
	}
	#end

	override function destroy()
	{
		#if TOUCH_CONTROLS
		if (mobileManager != null) mobileManager.destroy();
		mobileManager = null;
		#end
		super.destroy();
	}

	public function new()
	{
		super();
	}

	private var curSection:Int = 0;
	private var stepsToDo:Int = 0;

	private var lastBeat:Float = 0;
	private var lastStep:Float = 0;

	private var curStep:Int = 0;
	private var curBeat:Int = 0;

	private var curDecStep:Float = 0;
	private var curDecBeat:Float = 0;
	private var controls(get, never):Controls;

	inline function get_controls():Controls
		return Controls.instance;

	override function update(elapsed:Float)
	{
		#if TOUCH_CONTROLS
		if (mobileManager == null) mobileManager = new mobile.MobileControlManager(this);
		mobile.TouchControls.ensure(this, mobileManager);
		#end

		//everyStep();
		if(!persistentUpdate) MusicBeatState.timePassedOnState += elapsed;
		var oldStep:Int = curStep;

		updateCurStep();
		updateBeat();

		if (oldStep != curStep)
		{
			if(curStep > 0)
				stepHit();

			if(PlayState.SONG != null)
			{
				if (oldStep < curStep)
					updateSection();
				else
					rollbackSection();
			}
		}

		super.update(elapsed);
	}

	private function updateSection():Void
	{
		if(stepsToDo < 1) stepsToDo = Math.round(getBeatsOnSection() * 4);
		while(curStep >= stepsToDo)
		{
			curSection++;
			var beats:Float = getBeatsOnSection();
			stepsToDo += Math.round(beats * 4);
			sectionHit();
		}
	}

	private function rollbackSection():Void
	{
		if(curStep < 0) return;

		var lastSection:Int = curSection;
		curSection = 0;
		stepsToDo = 0;
		for (i in 0...PlayState.SONG.notes.length)
		{
			if (PlayState.SONG.notes[i] != null)
			{
				stepsToDo += Math.round(getBeatsOnSection() * 4);
				if(stepsToDo > curStep) break;
				
				curSection++;
			}
		}

		if(curSection > lastSection) sectionHit();
	}

	private function updateBeat():Void
	{
		curBeat = Math.floor(curStep / 4);
		curDecBeat = curDecStep/4;
	}

	private function updateCurStep():Void
	{
		var lastChange = Conductor.getBPMFromSeconds(Conductor.songPosition);

		var shit = ((Conductor.songPosition - ClientPrefs.data.noteOffset) - lastChange.songTime) / lastChange.stepCrochet;
		curDecStep = lastChange.stepTime + shit;
		curStep = lastChange.stepTime + Math.floor(shit);
	}

	public function stepHit():Void
	{
		if (curStep % 4 == 0)
			beatHit();
	}

	public function beatHit():Void
	{
		//do literally nothing dumbass
	}
	
	public function sectionHit():Void
	{
		//yep, you guessed it, nothing again, dumbass
	}
	
	function getBeatsOnSection()
	{
		var val:Null<Float> = 4;
		if(PlayState.SONG != null && PlayState.SONG.notes[curSection] != null) val = PlayState.SONG.notes[curSection].sectionBeats;
		return val == null ? 4 : val;
	}
}
