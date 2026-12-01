
package debug;

import flixel.FlxG;
import openfl.text.TextField;
import openfl.text.TextFormat;
import openfl.system.System;
import openfl.system.Capabilities;

/**
 * Displays the current frame rate and engine information.
 */
class FPSCounter extends TextField
{
	/** Current frames per second. */
	public var currentFPS(default, null):Int;

	/** Garbage collector memory usage in megabytes. */
	public var memoryMegas(get, never):Float;

	@:noCompletion private var times:Array<Float>;

	/** Engine name displayed in the FPS overlay. */
	public static var engineName:String = "FrameCore NEXT";

	/** Engine version displayed in the FPS overlay. */
	public static var engineVersion:String = "0.1.0";

	/** Optional version label. Leave empty for stable releases. */
	public static var engineTag:String = "";

	public function new(x:Float = 10, y:Float = 10, color:Int = 0x000000)
	{
		super();

		this.x = x;
		this.y = y;

		currentFPS = 0;
		selectable = false;
		mouseEnabled = false;
		defaultTextFormat = new TextFormat("_sans", 14, color);
		autoSize = LEFT;
		multiline = true;
		text = "FPS: ";

		times = [];
	}

	var deltaTimeout:Float = 0.0;

	// Track frame timestamps and refresh the overlay at regular intervals.
	private override function __enterFrame(deltaTime:Float):Void
	{
		final now:Float = haxe.Timer.stamp() * 1000;
		times.push(now);

		while (times[0] < now - 1000) times.shift();

		// Avoid updating the text field on every frame.
		if (deltaTimeout < 50) {
			deltaTimeout += deltaTime;
			return;
		}

		currentFPS = times.length < FlxG.updateFramerate ? times.length : FlxG.updateFramerate;
		updateText();
		deltaTimeout = 0.0;
	}

	/** Updates the overlay contents. Can be overridden through HScript. */
	public dynamic function updateText():Void {
		text = 'FPS: ${currentFPS}'
		+ (backend.ClientPrefs.data.showTPS ? '\nTPS: ${backend.TPSMode.getDisplayString()}' : '')
		+ '\nMemory: ${flixel.util.FlxStringUtil.formatBytes(memoryMegas)}'
		+ '\n${getEngineVersionString()}'
		+ '\nOS: ${getOSString()}';

		textColor = 0xFFFFFFFF;

		if (currentFPS < FlxG.drawFramerate * 0.5)
			textColor = 0xFFFF0000;
	}

	/** Builds the engine identification string shown in the overlay. */
	public static function getEngineVersionString():String
	{
		var result:String = '${engineName} v${engineVersion}';

		if (engineTag != null && engineTag.length > 0)
			result += ' ${engineTag}';

		return result;
	}

	/** Returns the operating system name and version reported by OpenFL. */
	public static function getOSString():String
	{
		var os:String = Capabilities.os;
		return (os != null && os.length > 0) ? os : "Unknown";
	}

	inline function get_memoryMegas():Float
		return cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_USAGE);
}
