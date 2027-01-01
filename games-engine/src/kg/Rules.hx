package kg;
import kg.U.*;
/** what a board game for two is: the moves, the result, how good a place is. S has t, whose turn it is (0 or 1) */
class Rules<S, M> {
  public function new() {}
  public function init(n:Int):S return null; public function turn(s:S):Int return 0; public function legal(s:S):Array<M> return [];
  public function apply(s:S, m:M):S return s; /** null, or who won (0, 1, -1 nobody) and why */ public function result(s:S):{w:Int, text:String} return null;
  public function score(s:S):Float return 0; public function order(s:S, m:Array<M>):Array<M> return m;
  public function depth(l:String):Int return 2; public function noise(l:String):Float return 0;
  var end:Float = 0; var out = false; var nodes = 0;
  function search(s:S, d:Int, al:Float, be:Float):Float {
    if ((++nodes & 63) == 0 && haxe.Timer.stamp() > end) out = true; if (out) return 0;
    var r = result(s), me = turn(s); if (r != null) return r.w < 0 ? 0 : r.w == me ? 100000 + d : -100000 - d; if (d <= 0) return score(s);
    var best = -1e9; for (m in order(s, legal(s))) { var n = apply(s, m), v = turn(n) == me ? search(n, d - 1, al, be) : -search(n, d - 1, -be, -al); if (out) return 0; if (v > best) best = v; if (best > al) al = best; if (al >= be) break; }
    return best < -9e8 ? 0 : best;
  }
  /** deeper and deeper, as far as the level and the time allow */
  public function ai(s:S, l:String):M {
    var ms = order(s, shuffle(legal(s))), me = turn(s); if (ms.length == 0) return null; if (ms.length == 1) return ms[0]; end = haxe.Timer.stamp() + 1.6; var pick = ms[0], nz = noise(l); nodes = 0; out = false;
    for (d in 1...depth(l) + 1) { var best = -1e9, bm = pick, vals = []; for (m in ms) { var n = apply(s, m), v = turn(n) == me ? search(n, d - 1, best, 1e9) : -search(n, d - 1, -1e9, nz > 0 ? 1e9 : -best); if (out) break; if (nz > 0) v += (rnd() - .5) * nz; vals.push({ m: m, v: v }); if (v > best) { best = v; bm = m; } } if (out) break; pick = bm; if (best > 90000) break;
      if (nz == 0) { vals.sort(function(a, b) return a.v < b.v ? 1 : a.v > b.v ? -1 : 0); ms = [for (x in vals) x.m]; } }
    return pick;
  }
}
