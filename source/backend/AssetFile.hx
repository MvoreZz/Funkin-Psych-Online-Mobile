package backend;

#if mobile
import haxe.io.Bytes;
import sys.FileSystem;
import sys.io.File;

/** Stand-in for `sys.io.File` on mobile: reads fall back to packaged assets. */
class AssetFile
{
	public static function getContent(path:String):String
	{
		if (!FileSystem.exists(path))
		{
			var id = AssetFileSystem.assetId(path);
			if (id != null)
				return lime.utils.Assets.getBytes(id).toString();
		}
		return File.getContent(path);
	}

	public static function getBytes(path:String):Bytes
	{
		if (!FileSystem.exists(path))
		{
			var id = AssetFileSystem.assetId(path);
			if (id != null)
				return lime.utils.Assets.getBytes(id);
		}
		return File.getBytes(path);
	}

	public static function saveContent(path:String, content:String):Void
		File.saveContent(path, content);

	public static function saveBytes(path:String, bytes:Bytes):Void
		File.saveBytes(path, bytes);

	public static function read(path:String, binary:Bool = true):sys.io.FileInput
		return File.read(path, binary);

	public static function write(path:String, binary:Bool = true):sys.io.FileOutput
		return File.write(path, binary);

	public static function append(path:String, binary:Bool = true):sys.io.FileOutput
		return File.append(path, binary);

	public static function update(path:String, binary:Bool = true):sys.io.FileOutput
		return File.update(path, binary);

	public static function copy(srcPath:String, dstPath:String):Void
	{
		if (FileSystem.exists(srcPath))
			File.copy(srcPath, dstPath);
		else
			File.saveBytes(dstPath, getBytes(srcPath));
	}
}
#end
