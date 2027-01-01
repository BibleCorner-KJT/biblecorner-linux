package kg;
class Wrote implements Answer { var f:String->Void; public function new(f:String->Void) { this.f = f; } public function got(ok:Int, s:String):Void { if (ok == 1) f(s == null ? '' : s); } }
