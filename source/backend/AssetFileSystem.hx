package backend;

#if mobile
import haxe.io.Bytes;
import sys.FileSystem;

/**
 * Stand-in for `sys.FileSystem` on mobile.
 * Game assets live inside the app package, not on disk, so every lookup checks both places.
 * Files on disk win over packaged assets. Writing calls only touch the disk.
 */
class AssetFileSystem
{
	static var files:Map<String, String>;
	static var folders:Map<String, Array<String>>;
	static var indexedLibraries:Int = -1;
	static var mutex:sys.thread.Mutex = new sys.thread.Mutex();

	public static function exists(path:String):Bool
	{
		if (FileSystem.exists(path))
			return true;
		index();
		var key = normalize(path);
		return files.exists(key) || folders.exists(key);
	}

	public static function isDirectory(path:String):Bool
	{
		if (FileSystem.exists(path))
			return FileSystem.isDirectory(path);
		index();
		return folders.exists(normalize(path));
	}

	public static function readDirectory(path:String):Array<String>
	{
		var result:Array<String> = [];
		if (FileSystem.exists(path) && FileSystem.isDirectory(path))
			result = FileSystem.readDirectory(path);

		index();
		var packaged = folders.get(normalize(path));
		if (packaged != null)
		{
			var seen:Map<String, Bool> = [for (name in result) name => true];
			for (name in packaged)
				if (!seen.exists(name))
					result.push(name);
		}
		return result;
	}

	/** Full asset id of a packaged file, or `null` if it is not packaged. */
	public static function assetId(path:String):Null<String>
	{
		index();
		return files.get(normalize(path));
	}

	public static function createDirectory(path:String):Void
		FileSystem.createDirectory(path);

	public static function deleteFile(path:String):Void
		FileSystem.deleteFile(path);

	public static function deleteDirectory(path:String):Void
		FileSystem.deleteDirectory(path);

	public static function rename(path:String, newPath:String):Void
		FileSystem.rename(path, newPath);

	public static function stat(path:String):sys.FileStat
		return FileSystem.stat(path);

	public static function absolutePath(path:String):String
		return FileSystem.absolutePath(path);

	public static function fullPath(path:String):String
		return FileSystem.fullPath(path);

	static function normalize(path:String):String
	{
		path = path.substring(path.indexOf(':') + 1);
		path = haxe.io.Path.normalize(path);
		while (StringTools.startsWith(path, './'))
			path = path.substring(2);
		var cwd = haxe.io.Path.addTrailingSlash(haxe.io.Path.normalize(Sys.getCwd()));
		if (StringTools.startsWith(path, cwd))
			path = path.substring(cwd.length);
		return haxe.io.Path.removeTrailingSlashes(path);
	}

	// Rebuilds when another asset library has been loaded or unloaded.
	@:access(lime.utils.Assets)
	static function index():Void
	{
		mutex.acquire();
		var count:Int = 0;
		for (_ in lime.utils.Assets.libraries.keys())
			count++;

		if (count != indexedLibraries)
		{
			var newFiles:Map<String, String> = new Map();
			var newFolders:Map<String, Array<String>> = new Map();
			var seen:Map<String, Bool> = new Map();

			for (name => library in lime.utils.Assets.libraries)
			{
				for (id in library.list(null))
				{
					newFiles.set(id, name == 'default' ? id : name + ':' + id);

					var parts = id.split('/');
					var folder = parts[0];
					for (i in 1...parts.length)
					{
						var child = folder + '/' + parts[i];
						if (!seen.exists(child))
						{
							seen.set(child, true);
							if (!newFolders.exists(folder))
								newFolders.set(folder, []);
							newFolders.get(folder).push(parts[i]);
						}
						folder = child;
					}
				}
			}

			files = newFiles;
			folders = newFolders;
			indexedLibraries = count;
		}
		mutex.release();
	}
}
#end
