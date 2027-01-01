package kg;
/** What a phone or a computer gives the games: drawing, sound, storage, words. One for Android (Canvas), one for Linux and Mac (cairo). */
interface Pen {
  function save():Void; function restore():Void;
  function move(x:Float, y:Float):Void; function turn(a:Float):Void; function scale(x:Float, y:Float):Void;
  function alpha(a:Float):Void;
  function begin():Void; function to(x:Float, y:Float):Void; function line(x:Float, y:Float):Void;
  function quad(cx:Float, cy:Float, x:Float, y:Float):Void; function curve(ax:Float, ay:Float, bx:Float, by:Float, x:Float, y:Float):Void;
  function arc(x:Float, y:Float, rx:Float, ry:Float, a0:Float, a1:Float):Void; function close():Void;
  function round(x:Float, y:Float, w:Float, h:Float, r:Float):Void;
  function clip(evenOdd:Bool):Void;
  function fill(c:Int, evenOdd:Bool):Void; function stroke(c:Int, w:Float):Void;
  /** colours from (x0,y0) to (x1,y1), or round (x0,y0) up to the radius x1 when radial */
  function grad(radial:Bool, x0:Float, y0:Float, x1:Float, y1:Float, cols:Array<Int>, stops:Array<Float>, evenOdd:Bool):Void;
  function text(s:String, x:Float, y:Float, size:Float, c:Int, bold:Bool, al:Int, halo:Int, haloW:Float):Void;
  function width(s:String, size:Float, bold:Bool):Float;
  /** words over several lines; returns the height. al: 0 centre, -1 at the start of the language, 1 at its end */
  function para(s:String, x:Float, y:Float, w:Float, size:Float, c:Int, bold:Bool, al:Int, show:Bool):Float;
  function img(name:String, sx:Float, sy:Float, sw:Float, sh:Float, x:Float, y:Float, w:Float, h:Float):Bool;
  function imgW(name:String):Int; function imgH(name:String):Int;
  /** a picture of its own, kept under a name: what is drawn until layerEnd goes into it */
  function layer(name:String, w:Int, h:Int):Void; function layerEnd():Void; function drop(name:String):Void;
  function play(name:String, vol:Float):Void; function loop(name:String, vol:Float):Void; function still():Void;
  function get(key:String):String; function set(key:String, v:String):Void;
  function tr(s:String):String; function lang():String; function data(name:String):String;
  function verse(book:String, ch:Int, a:Int, b:Int):String;
  function exit():Void; function playing(on:Bool):Void; function share(s:String):Void;
  function http(url:String, body:String, done:Answer):Void;
  /** the device's own window to write in; done.got(1, words) when saved. multi: several lines */
  function write(title:String, was:String, max:Int, multi:Bool, done:Answer):Void;
  /** what the app around the games can do: days, remind, web, copy, dict, dark, text, find ... */
  function call(what:String, arg:String):String;
  function job(j:Job):Void;
}
