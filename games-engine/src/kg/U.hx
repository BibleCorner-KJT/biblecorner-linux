package kg;
class U {
  public static inline var PI = 3.141592653589793; public static inline var TAU = 6.283185307179586;
  static var seed:Int = 0;
  public static function setSeed(s:Int) seed = s;
  public static function mix(s:haxe.Int32):Array<haxe.Int32> {
    s = s + 0x6D2B79F5; var t:haxe.Int32 = (s ^ (s >>> 15)) * ((1:haxe.Int32) | s); t = (t + ((t ^ (t >>> 7)) * ((61:haxe.Int32) | t))) ^ t; return [s, t ^ (t >>> 14)];
  }
  static inline function un(v:haxe.Int32):Float { var f:Float = (v:Int); return (f < 0 ? f + 4294967296.0 : f) / 4294967296.0; }
  public static function rng(s0:Int):Void->Float { var s:haxe.Int32 = s0; return function() { var m = mix(s); s = m[0]; return un(m[1]); }; }
  public static function rnd():Float { if (seed != 0) { var m = mix(seed); seed = (m[0]:Int); return un(m[1]); } return Math.random(); }
  public static function between(a:Float, b:Float):Float return a + rnd() * (b - a);
  public static function ri(a:Int, b:Int):Int return a + Std.int(rnd() * (b - a + 1));
  public static function pick<T>(a:Array<T>):T return a[Std.int(rnd() * a.length)];
  public static function shuffle<T>(a:Array<T>):Array<T> { var o = a.copy(); var i = o.length - 1; while (i > 0) { var j = Std.int(rnd() * (i + 1)), t = o[i]; o[i] = o[j]; o[j] = t; i--; } return o; }
  public static function clamp(v:Float, a:Float, b:Float):Float return v < a ? a : v > b ? b : v;
  public static function clampI(v:Int, a:Int, b:Int):Int return v < a ? a : v > b ? b : v;
  public static function hyp(x:Float, y:Float):Float return Math.sqrt(x * x + y * y);
  public static function min(a:Float, b:Float):Float return a < b ? a : b;
  public static function max(a:Float, b:Float):Float return a > b ? a : b;
  /** a colour with another strength */
  public static function al(c:Int, a:Float):Int { var k = Std.int(clamp(a, 0, 1) * 255); return (c & 0xffffff) | (k << 24); }
  public static function mixC(a:Int, b:Int, k:Float):Int {
    function p(s:Int) { var x = (a >> s) & 255, y = (b >> s) & 255; return Std.int(x + (y - x) * k) & 255; }
    return (p(24) << 24) | (p(16) << 16) | (p(8) << 8) | p(0);
  }
  /** letters as people see them (an accent belongs to its letter) */
  public static function letters(s:String):Array<String> {
    var o:Array<String> = []; var it = new haxe.iterators.StringIteratorUnicode(s); var join = false;
    for (c in it) {
      var mark = (c >= 0x300 && c < 0x370) || (c >= 0x64B && c <= 0x65F) || c == 0x670 || c == 0x200D || c == 0x200C || c == 0xFE0F || (c >= 0x1F3FB && c <= 0x1F3FF)
        || (c >= 0x900 && c < 0xD80 && isMark(c));
      var t = chr(c);
      if (o.length > 0 && (mark || join)) o[o.length - 1] += t; else o.push(t);
      join = c == 0x200D || c == 0x94D || c == 0x9CD || c == 0xD4D;
    }
    return o;
  }
  static function isMark(c:Int):Bool { var k = c & 0x7F; return k <= 3 || k == 0x3C || (k >= 0x3E && k <= 0x4D) || k == 0x57 || (k >= 0x62 && k <= 0x63); }
  public static function chr(c:Int):String { var b = new StringBuf(); if (c > 0xFFFF && "😀".length == 2) { c -= 0x10000; b.addChar(0xD800 + (c >> 10)); b.addChar(0xDC00 + (c & 1023)); } else b.addChar(c); return b.toString(); }
  public static function fill(s:String, a:Array<Dynamic>):String { for (i in 0...a.length) s = StringTools.replace(s, '{' + i + '}', Std.string(a[i])); return s; }
  public static function clock(t:Float):String { var s = Std.int(t); return Std.int(s / 60) + ':' + (s % 60 < 10 ? '0' : '') + s % 60; }
}
