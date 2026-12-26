package backend;

#if mobile
import sys.FileSystem;
import sys.io.File;

/**
 * A native crash inside a Lua script leaves no crash log. The script name is written to disk
 * while it loads; if it is still there on the next launch, that script took the game down.
 * Lua scripts are then skipped for that session so mods can still be opened.
 */
class LuaGuard
{
	static inline var FILE:String = 'crash/lua_loading.txt';
	static var loading:Array<String> = [];
	static var checked:Bool = false;
	static var skipScripts:Bool = false;

	public static function shouldSkip():Bool
	{
		if (!checked)
		{
			checked = true;
			try
			{
				if (FileSystem.exists(FILE))
				{
					var script:String = File.getContent(FILE);
					FileSystem.deleteFile(FILE);
					skipScripts = true;
					CoolUtil.showPopUp('The game closed while loading this Lua script:\n$script\n\nLua scripts are skipped until you restart the game.', 'Lua Crash');
				}
			}
			catch (e:Dynamic)
				trace('LuaGuard check failed: $e');
		}
		return skipScripts;
	}

	public static function begin(script:String):Void
	{
		loading.push(script);
		save();
	}

	public static function end():Void
	{
		loading.pop();
		save();
	}

	static function save():Void
	{
		try
		{
			if (loading.length == 0)
			{
				if (FileSystem.exists(FILE))
					FileSystem.deleteFile(FILE);
				return;
			}
			if (!FileSystem.exists('crash'))
				FileSystem.createDirectory('crash');
			File.saveContent(FILE, loading.join('\n'));
		}
		catch (e:Dynamic)
			trace('LuaGuard save failed: $e');
	}
}
#end
