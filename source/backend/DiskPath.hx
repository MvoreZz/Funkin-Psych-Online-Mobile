package backend;

/**
 * Android resolves a relative path against internal storage or the APK, not the working directory.
 * Files that exist on disk, such as installed mods, must be loaded with an absolute path.
 */
class DiskPath
{
	public static function resolve(path:String):String
	{
		#if mobile
		if (path != null && !StringTools.startsWith(path, '/') && sys.FileSystem.exists(path))
			return haxe.io.Path.addTrailingSlash(Sys.getCwd()) + path;
		#end
		return path;
	}
}
