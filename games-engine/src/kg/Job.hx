package kg;
/** work that takes a moment, done beside the drawing */
class Job { var f:Void->Void; public var done = false; public function new(f:Void->Void) { this.f = f; } public function run():Void { try f() catch (e:Dynamic) trace(e); done = true; } }
