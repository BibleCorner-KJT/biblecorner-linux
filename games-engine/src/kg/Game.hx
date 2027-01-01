package kg;
/** one game: it is asked to draw itself and gets the touches. a = the app around it */
class Game {
  public var a:App; public var p:Pen; public var t:Float = 0; public var over = false; public var id = '';
  public function new(a:App) { this.a = a; p = a.p; }
  public function start():Void {}
  /** time goes on; true while something moves */
  public function step(dt:Float):Bool return false;
  /** also while a card is open: what waits for a friend or for work being done */
  public function idle(dt:Float):Void {}
  public function draw(w:Float, h:Float):Void {}
  public function down(x:Float, y:Float):Void {}
  public function move(x:Float, y:Float):Void {}
  public function up(x:Float, y:Float):Void {}
  public function key(k:String):Bool return false;
  public function size(w:Float, h:Float):Void {}
  public function leave():Void {}
  public function help():String return '';
  public function info():String return '';
  /** own entries of the small corner menu: [words, what] */
  public function menu():Array<{t:String, f:Void->Void}> return [];
  public function back():Bool return false;
  /** a page to scroll: a finger that started on a button may also move it */
  public function grabs():Bool return false;
  public function wheelZoom(x:Float, y:Float):Bool return false;
  /** two fingers */
  public function zoom(f:Float, x:Float, y:Float):Void {}
}
