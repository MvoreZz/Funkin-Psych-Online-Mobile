package mobile.backend;

#if TOUCH_CONTROLS

import lime.system.System as LimeSystem;
import haxe.io.Path;
import haxe.Exception;
import backend.CoolUtil;
#if sys
import sys.FileSystem;
import sys.io.File;
import sys.io.Process;
#end
#if android
import android.content.Context as AndroidContext;
import android.os.Environment as AndroidEnvironment;
import android.Permissions as AndroidPermissions;
import android.Settings as AndroidSettings;
import android.os.Build.VERSION as AndroidVersion;
import android.os.Build.VERSION_CODES as AndroidVersionCode;
#end

using StringTools;

import lime.system.System;
import lime.app.Application;
import openfl.Assets;
import haxe.io.Bytes;

/**
 * A simple storage class for mobile.
 * @author ArkoseLabs
 */
class StorageUtil
{
	#if sys
	// root directory, used for handling the saved storage type and path
	// A getter, so no engine call runs during static initialization.
	public static var rootDir(get, never):String;

	static function get_rootDir():String
		return Path.addTrailingSlash(LimeSystem.applicationStorageDirectory);

	/** Logs a storage or startup problem and shows it on screen. Never closes the game. **/
	public static function reportError(message:String, title:String):Void
	{
		trace('$title: $message');

		try
		{
			var folder:String = getStorageDirectory() + 'crash/';
			if (!FileSystem.exists(folder))
				FileSystem.createDirectory(folder);
			File.saveContent(folder + 'startup_' + Std.int(Sys.time()) + '.txt', title + '\n' + message);
		}
		catch (e:Dynamic)
			trace('Could not save the error log: $e');

		try
			CoolUtil.showPopUp(message, title)
		catch (e:Dynamic)
			trace('Could not show the error alert: $e');
	}

	#if android
	public static function getCustomStoragePath():String
		return getStorageDirectory() + 'storageModes.txt';
	#end

	public static function getStorageDirectory():String
	{
		#if android
		var path:String = null;
		try
			path = AndroidContext.getExternalFilesDir()
		catch (e:Dynamic)
			trace('getExternalFilesDir failed: $e');

		if (path == null || path.length == 0)
			path = LimeSystem.applicationStorageDirectory;
		return Path.addTrailingSlash(path);
		#elseif ios
		return lime.system.System.documentsDirectory;
		#else
		return Sys.getCwd();
		#end
	}

	#if android
	public static function getCustomStorageDirectories(?doNotSeperate:Bool):Array<String>
	{
		var curTextFile:String = getCustomStoragePath();
		var ArrayReturn:Array<String> = [];
		for (mode in CoolUtil.coolTextFile(curTextFile))
		{
			if(mode.trim().length < 1) continue;

			//turning the readle to original one (also, much easier to rewrite the code) -ArkoseLabs
			if (mode.contains('Name: ')) mode = mode.replace('Name: ', '');
			if (mode.contains(' Folder: ')) mode = mode.replace(' Folder: ', '|');
			//trace(mode);

			var dat = mode.split("|");
			if (doNotSeperate)
				ArrayReturn.push(mode); //get both as array
			else
				ArrayReturn.push(dat[0]); //get storage name as array
		}
		return ArrayReturn;
	}
	#end

	#if android
	// always force path due to haxe (This shit is dead for now)
	public static var currentExternalStorageDirectory:String;
	public static function initExternalStorageDirectory():String {
		var fallback:String = getStorageDirectory();
		var daPath:String = fallback;
		var curStorageType:String = 'EXTERNAL_DATA';

		try
		{
			if (!FileSystem.exists(rootDir))
				FileSystem.createDirectory(rootDir);

			if (!FileSystem.exists(rootDir + 'storagetype.txt'))
				File.saveContent(rootDir + 'storagetype.txt', ClientPrefs.data?.storageType ?? "EXTERNAL_DATA");

			curStorageType = File.getContent(rootDir + 'storagetype.txt').trim();

			/* Hardcoded Storage Types, these types cannot be changed by Custom Type */
			switch(curStorageType) {
				case 'EXTERNAL':
					daPath = AndroidEnvironment.getExternalStorageDirectory() + '/.' + lime.app.Application.current.meta.get('file');
				case 'EXTERNAL_OBB':
					daPath = AndroidContext.getObbDir();
				case 'EXTERNAL_MEDIA':
					daPath = AndroidEnvironment.getExternalStorageDirectory() + '/Android/media/' + lime.app.Application.current.meta.get('packageName');
				case 'EXTERNAL_DATA':
					daPath = fallback;
				default:
					daPath = '';
					for (line in getCustomStorageDirectories(true))
					{
						var dat = line.split("|");
						if (dat.length > 1 && line.startsWith(curStorageType))
							daPath = dat[1];
					}
					if (daPath == '') daPath = getExternalDirectory(curStorageType) + '/.' + lime.app.Application.current.meta.get('file');
			}

			daPath = Path.addTrailingSlash(daPath);
			prepareDirectory(daPath);
		}
		catch (e:Dynamic)
		{
			var failedPath:String = daPath;
			daPath = fallback;
			try
				prepareDirectory(daPath)
			catch (fallbackError:Dynamic)
				trace('Fallback storage is not writable: $fallbackError');

			currentExternalStorageDirectory = daPath;

			var needsAccess:Bool = ['EXTERNAL_DATA', 'EXTERNAL_OBB', 'EXTERNAL_MEDIA'].indexOf(curStorageType) == -1
				&& AndroidVersion.SDK_INT >= AndroidVersionCode.R
				&& !AndroidEnvironment.isExternalStorageManager();
			var hint:String = needsAccess ? '\n\nPress OK, allow "All files access", then restart the game.' : '';
			reportError('Storage "$curStorageType" is not available:\n$failedPath\n$e\n\nUsing instead:\n$daPath$hint', 'Storage Warning');

			if (needsAccess)
			{
				try
					AndroidSettings.requestSetting('MANAGE_APP_ALL_FILES_ACCESS_PERMISSION')
				catch (settingError:Dynamic)
					trace('Could not open the permission screen: $settingError');
			}
		}

		currentExternalStorageDirectory = daPath;
		return daPath;
	}

	// Throws when the folder cannot be created or written to, for example without permission.
	static function prepareDirectory(path:String):Void
	{
		var folder:String = Path.removeTrailingSlashes(path);
		if (!FileSystem.exists(folder))
			FileSystem.createDirectory(folder);
		if (!FileSystem.exists(path + 'mods'))
			FileSystem.createDirectory(path + 'mods');

		File.saveContent(path + '.write_test', '');
		FileSystem.deleteFile(path + '.write_test');
	}

	public static function getExternalStorageDirectory():String
	{
		#if android
		return currentExternalStorageDirectory ?? getStorageDirectory();
		#elseif ios
		return LimeSystem.documentsDirectory;
		#else
		return Sys.getCwd();
		#end
	}

	public static function requestPermissions():Void
	{
		try
		{
			if (AndroidVersion.SDK_INT >= AndroidVersionCode.TIRAMISU)
				AndroidPermissions.requestPermissions([
					'READ_MEDIA_IMAGES',
					'READ_MEDIA_VIDEO',
					'READ_MEDIA_AUDIO',
					'READ_MEDIA_VISUAL_USER_SELECTED'
				]);
			else
				AndroidPermissions.requestPermissions(['READ_EXTERNAL_STORAGE', 'WRITE_EXTERNAL_STORAGE']);
		}
		catch (e:Dynamic)
			reportError('Permission request failed: $e', 'Storage Warning');
	}

	public static var lastGettedPermission:Int;
	public static function chmodPermission(fullPath:String):Int {
		var process = new Process('stat -c %a ${fullPath}');
		var stringOutput:String = process.stdout.readAll().toString();
		process.close();
		lastGettedPermission = Std.parseInt(stringOutput);
		return lastGettedPermission;
	}

	public static function chmod(permissions:Int, fullPath:String) {
		var process = new Process('chmod -R ${permissions} ${fullPath}');

		var exitCode = process.exitCode();
		if (exitCode == 0)
			trace('Başarılı: ${fullPath} dosyasının izinleri (${permissions}) olarak ayarlandı');
		else
		{
			var errorOutput = process.stderr.readAll().toString();
			trace('HATA: (${fullPath}) dosyası için istenen izin değiştirme isteği başarısız. Çıkış Kodu: ${exitCode}, Hata: ${errorOutput}');
		}
		process.close();
	}

	public static function checkExternalPaths(?splitStorage = false):Array<String>
	{
		var process = new Process('grep -o "/storage/....-...." /proc/mounts | paste -sd \',\'');
		var paths:String = process.stdout.readAll().toString();
		trace(paths);
		if (splitStorage)
			paths = paths.replace('/storage/', '');
		trace(paths);
		return paths.split(',');
	}

	public static function getExternalDirectory(externalDir:String):String
	{
		var daPath:String = '';
		for (path in checkExternalPaths())
			if (path.contains(externalDir))
				daPath = path;

		daPath = haxe.io.Path.addTrailingSlash(daPath.endsWith("\n") ? daPath.substr(0, daPath.length - 1) : daPath);
		return daPath;
	}
	#end

	public static function saveContent(fileName:String, fileData:String, ?alert:Bool = true):Void
	{
		final folder:String = #if android StorageUtil.getExternalStorageDirectory() + #else Sys.getCwd() + #end 'saves/';
		try
		{
			if (!FileSystem.exists(folder))
				FileSystem.createDirectory(folder);

			File.saveContent('$folder/$fileName', fileData);
			if (alert)
				CoolUtil.showPopUp('${fileName} has been saved.', "Success!");
		}
		catch (e:Dynamic)
			if (alert)
				CoolUtil.showPopUp('${fileName} couldn\'t be saved.\n${e.message}', "Error!");
			else
				trace('$fileName couldn\'t be saved. (${e.message})');
	}
	#end

	public static function copySpesificFileFromAssets(filePathInAssets:String, copyTo:String, ?changeable:Bool)
	{
		try {
			if (Assets.exists(filePathInAssets)) {
				var fileData:Bytes = Assets.getBytes(filePathInAssets);
				if (fileData != null) {
					if (FileSystem.exists(copyTo) && changeable) {
						var existingFileData:Bytes = File.getBytes(filePathInAssets);
						if (existingFileData != fileData && existingFileData != null)
							File.saveBytes(copyTo, fileData);
					}
					else if (!FileSystem.exists(copyTo))
						File.saveBytes(copyTo, fileData);

					trace('Copied: $filePathInAssets -> $copyTo');
				} else {
					var textData = Assets.getText(filePathInAssets);
					if (textData != null) {
						if (FileSystem.exists(copyTo) && changeable) {
							var existingTxtData = File.getContent(filePathInAssets);
							if (existingTxtData != textData && existingTxtData != null)
								File.saveContent(copyTo, textData);
						}
						else if (!FileSystem.exists(copyTo))
							File.saveContent(copyTo, textData);
						trace('Copied (text): $filePathInAssets -> $copyTo');
					}
				}
			}
		} catch (e:Dynamic) {
			trace('Error copying file $filePathInAssets: $e');
		}
	}
}
#end
