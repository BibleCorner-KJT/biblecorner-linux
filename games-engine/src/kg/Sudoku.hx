package kg;
import kg.U.*;
/** making a Sudoku with one answer, and weighing how hard it is */
class SudokuMaker {
  static inline var ALL = 0x3FE; static var UN:Array<Array<Int>> = units(); public static var PEER:Array<Array<Int>> = peers();
  public static inline function boxOf(i:Int):Int return Std.int(Std.int(i / 9) / 3) * 3 + Std.int(i % 9 / 3);
  static function units() { var u = []; for (k in 0...9) { u.push([for (j in 0...9) k * 9 + j]); u.push([for (j in 0...9) j * 9 + k]); u.push([for (j in 0...9) (Std.int(k / 3) * 3 + Std.int(j / 3)) * 9 + (k % 3) * 3 + j % 3]); } return u; }
  static function peers() { var o = []; for (i in 0...81) { var p = []; for (j in 0...81) if (j != i && (Std.int(i / 9) == Std.int(j / 9) || i % 9 == j % 9 || boxOf(i) == boxOf(j))) p.push(j); o.push(p); } return o; }
  static var BITS:Array<Int> = [for (x in 0...1024) { var c = 0, v = x; while (v > 0) { v &= v - 1; c++; } c; }];
  static function count(g:Array<Int>, limit:Int):Int {
    var a = g.copy(), R = [for (i in 0...9) 0], C = R.copy(), B = R.copy(), n = 0; for (i in 0...81) if (a[i] != 0) { var b = 1 << a[i]; R[Std.int(i / 9)] |= b; C[i % 9] |= b; B[boxOf(i)] |= b; }
    function rec():Bool { var best = -1, bm = 0, bc = 10; for (i in 0...81) if (a[i] == 0) { var m = ALL & ~(R[Std.int(i / 9)] | C[i % 9] | B[boxOf(i)]), c = BITS[m]; if (c < bc) { bc = c; best = i; bm = m; if (c < 2) break; } } if (best < 0) { n++; return n >= limit; } if (bm == 0) return false;
      var r = Std.int(best / 9), c = best % 9, x = boxOf(best); for (d in 1...10) { var b = 1 << d; if (bm & b == 0) continue; a[best] = d; R[r] |= b; C[c] |= b; B[x] |= b; if (rec()) return true; R[r] &= ~b; C[c] &= ~b; B[x] &= ~b; a[best] = 0; } return false; } rec(); return n;
  }
  static function full():Array<Int> { var a = [for (i in 0...81) 0], R = [for (i in 0...9) 0], C = R.copy(), B = R.copy(); function rec(i:Int):Bool { if (i == 81) return true; var r = Std.int(i / 9), c = i % 9, x = boxOf(i), m = ALL & ~(R[r] | C[c] | B[x]); for (d in shuffle([1, 2, 3, 4, 5, 6, 7, 8, 9])) { var b = 1 << d; if (m & b == 0) continue; a[i] = d; R[r] |= b; C[c] |= b; B[x] |= b; if (rec(i + 1)) return true; R[r] &= ~b; C[c] &= ~b; B[x] &= ~b; a[i] = 0; } return false; } rec(0); return a; }
  /** as a person solves it: 1 or 2 single numbers, 3 pairs, 4 more than that */
  static function rate(g:Array<Int>):Int {
    var a = g.copy(), k = [for (i in 0...81) a[i] != 0 ? 0 : ALL], lv = 1; function put(i:Int, d:Int) { a[i] = d; k[i] = 0; for (p in PEER[i]) k[p] &= ~(1 << d); } for (i in 0...81) if (a[i] != 0) for (p in PEER[i]) k[p] &= ~(1 << a[i]);
    while (true) {
      if (a.indexOf(0) < 0) return lv; var go = false; for (i in 0...81) if (a[i] == 0 && BITS[k[i]] == 1) { var d = 1; while (k[i] != 1 << d) d++; put(i, d); go = true; break; } if (go) continue;
      for (u in UN) { for (d in 1...10) { var at = -1, n = 0; for (i in u) { if (k[i] & (1 << d) != 0) { n++; at = i; } } if (n == 1) { put(at, d); go = true; break; } } if (go) break; } if (go) { if (lv < 2) lv = 2; continue; }
      for (u in UN) { for (x in u) if (a[x] == 0 && BITS[k[x]] == 2) for (y in u) if (y > x && k[y] == k[x]) for (z in u) if (z != x && z != y && k[z] & k[x] != 0) { k[z] &= ~k[x]; go = true; }
        for (d in 1...10) { var b = 1 << d, s = [for (i in u) if (k[i] & b != 0) i]; if (s.length < 2 || s.length > 3) continue; for (v in UN) if (v != u) { var all = true; for (i in s) if (v.indexOf(i) < 0) all = false; if (all) for (i in v) if (u.indexOf(i) < 0 && k[i] & b != 0) { k[i] &= ~b; go = true; } } } }
      if (!go) return 4; lv = 3;
    }
    return 4;
  }
  public static function make(level:String):{grid:Array<Int>, sol:Array<Int>} {
    var end = haxe.Timer.stamp() + 9, best = null, bd = 99, want = level == 'hard' ? 3 : level == 'ultra' ? 4 : 0, clues = level == 'easy' ? 40 : level == 'medium' ? 32 : 0;
    while (true) { var sol = full(), g = sol.copy(), n = 81; for (i in shuffle([for (x in 0...41) x])) { var j = 80 - i; if (clues > 0 && n <= clues) break; var a = g[i], b = g[j]; g[i] = 0; g[j] = 0; if (count(g, 2) != 1) { g[i] = a; g[j] = b; } else n -= i == j ? 1 : 2; }
      var r = rate(g), d = want > 0 ? (r > want ? r - want : want - r) : r <= 2 ? 0 : 1; if (d < bd) { bd = d; best = { grid: g, sol: sol }; } if (d == 0 || haxe.Timer.stamp() > end) return best; }
  }
}
typedef Done = Dynamic->Void;
/** a puzzle: alone for a trophy, or the same one for two (race) */
class Puzzle extends Game {
  public var ch:Dynamic; public var race:Done; public var clockT:Float = 0; var extra:Float = 0; public var ended = false;
  public function new(a:App, ?ch:Dynamic, ?race:Done) { super(a); this.ch = ch; this.race = race; }
  public function make():Dynamic return null;
  override public function start() { if (ch == null) ch = make(); ready(); }
  public function ready() {}
  override public function step(dt:Float):Bool { var o = Std.int(clockT); if (!ended && !over) clockT += dt; return Std.int(clockT) != o; }
  public function secs():Float return clockT + extra;
  /** the small line on top: words, and the time; gives the height used */
  public function head(s:String, w:Float, c:Int = App.WHITE):Float { var l = a.rtl ? w - 14 : 14.0, q = a.rtl ? 1 : -1, r = a.rtl ? 64.0 : w - 64; var t = '⏱ ' + clock(secs()), tw = p.width(t, 16, true); a.txt(t, r, a.top + 28, 16, c, true, -q); a.txt(s, l, a.top + 28, 16, c, true, q, w - 90 - tw); return a.top + 54; }
  public function finish(r:Dynamic, text:String, best:String = '') { if (ended) return; ended = true; if (race != null) { a.sound('success'); var f = race; a.after(.8, function() f(r)); } else a.won(text + (best == '' ? '' : '\n' + best)); }
  public function bestLine(score:Float, low:Bool, show:Float->String):String { var b = a.best(id, a.level, score, low); return (b.fresh ? '🌟 ' + a.T('A new personal best!') : '') + (b.best != score ? a.T('Your best') + ': ' + show(b.best) : ''); }
  public function veil(w:Float, h:Float, c0:Int = 0xFF3A2C63, c1:Int = 0xFF171028) a.shade(0, 0, w, h, 0, c0, c1);
}
class Sudoku extends Puzzle {
  var val:Array<Int> = []; var given:Array<Bool> = []; var notes:Array<Int> = []; var sel = -1; var pen = false; var hist:Array<{v:Array<Int>, n:Array<Int>}> = []; var hints = 0; var miss = 0; var job:Job; var made:Dynamic; var bx:Float = 0; var by:Float = 0; var q:Float = 0; var flash:Float = 0; var flashed:Array<Int> = [];
  override public function start() { if (ch != null) { ready(); return; } var k:Dynamic = race == null ? a.kept('sudoku.' + a.level) : null; if (k != null && k.sol != null) { ch = k; ready(); val = k.val; notes = k.notes; clockT = k.t; hints = k.hints; miss = k.miss; return; } var l = a.level; job = new Job(function() made = SudokuMaker.make(l)); p.job(job); }
  override public function ready() { var g:Array<Int> = ch.grid; val = g.copy(); given = [for (v in g) v != 0]; notes = [for (i in 0...81) 0]; sel = -1; }
  function keep(on:Bool) if (race == null) a.keep('sudoku.' + a.level, on ? { grid: ch.grid, sol: ch.sol, val: val, notes: notes, t: Std.int(clockT), hints: hints, miss: miss } : null);
  override public function leave() if (ch != null && !ended && hist.length + hints > 0) keep(true);
  override public function step(dt:Float):Bool { if (job != null) { if (job.done) { job = null; ch = made; ready(); } return true; } if (flash > 0) { flash -= dt; super.step(dt); return true; } return super.step(dt); }
  override public function help():String return a.T('Fill every row, column and square with the numbers 1 to 9.');
  override public function draw(w:Float, h:Float) {
    veil(w, h, 0xFF35607F, 0xFF152A3D); if (ch == null) { a.txt(a.T(a.level == 'ultra' ? 'Preparing an Ultra Hard puzzle… this can take a few seconds.' : 'Preparing your puzzle…'), w / 2, h / 2, 18, App.WHITE, true, 0, w - 30); p.save(); p.move(w / 2, h / 2 + 50); p.turn(a.now * 4); p.begin(); p.arc(0, 0, 16, 16, 0, 4.5); p.stroke(App.GOLD, 4); p.restore(); return; }
    var wide = w > h, tp = head(race != null ? a.T('A hint adds 30 seconds') : a.levelName(a.level), w), side = wide ? max(210, w * .3) : 0.0, S = min(w - side - 20, h - tp - a.bottom - (wide ? 12 : 190)); q = S / 9; bx = wide ? (w - side - S) / 2 : (w - S) / 2; by = tp + (wide ? max(0, (h - tp - a.bottom - S) / 2 - 4) : max(0, (h - tp - a.bottom - S - 176) / 3)); var sv = sel >= 0 ? val[sel] : 0;
    a.box(bx - 5, by - 3, S + 10, S + 12, 12, 0x55000000); a.box(bx - 5, by - 5, S + 10, S + 10, 12, 0xFF1F3B52);
    for (i in 0...81) { var x = bx + i % 9 * q, y = by + Std.int(i / 9) * q, v = val[i], sol:Int = ch.sol[i], bad = !given[i] && v != 0 && v != sol, peer = a.level == 'easy' && sel >= 0 && (Std.int(i / 9) == Std.int(sel / 9) || i % 9 == sel % 9 || SudokuMaker.boxOf(i) == SudokuMaker.boxOf(sel));
      a.box(x + .5, y + .5, q - 1, q - 1, 3, i == sel ? 0xFFFFE08A : sv != 0 && v == sv ? 0xFFFFF0C2 : flash > 0 && flashed.indexOf(i) >= 0 ? 0xFFBFE8C5 : peer ? 0xFFE3EEF7 : (SudokuMaker.boxOf(i) % 2 == 0 ? 0xFFFFFFFF : 0xFFF5F8FB));
      if (v != 0) a.txt('' + v, x + q / 2, y + q / 2, q * .6, bad ? App.RED : given[i] ? 0xFF1B2B3A : 0xFF2C6FA8, true); else if (notes[i] != 0) for (d in 1...10) if (notes[i] & (1 << d) != 0) a.txt('' + d, x + q * (.2 + (d - 1) % 3 * .3), y + q * (.2 + Std.int((d - 1) / 3) * .3), q * .25, 0xFF5A7085, true); }
    for (k in 1...3) { a.box(bx + k * 3 * q - 1.3, by, 2.6, S, 0, 0xFF1F3B52); a.box(bx, by + k * 3 * q - 1.3, S, 2.6, 0, 0xFF1F3B52); }
    var left = [for (i in 0...10) 9]; for (i in 0...81) if (val[i] != 0 && val[i] == ch.sol[i]) left[val[i]]--;
    function dig(d:Int, x:Float, y:Float, u:Float, v:Float) { p.save(); if (left[d] <= 0) p.alpha(.3); a.btn('' + d, x, y, u, v, function() input(d), true); if (left[d] > 0) a.txt('' + left[d], x + u - 9, y + 11, 10, 0xAA2A1F3D, true); p.restore(); }
    var tl = [{ t: '✏️ ' + a.T('Notes'), f: function() { pen = !pen; a.sound('tap'); } }, { t: '⌫ ' + a.T('Erase'), f: erase }, { t: '↶ ' + a.T('Undo'), f: undo }, { t: '💡 ' + a.T('Hint'), f: hint }];
    if (wide) { var x = w - side, u = (side - 30) / 3, v = min(u, (h - tp - 130) / 3); for (d in 1...10) dig(d, x + (d - 1) % 3 * (u + 6), tp + Std.int((d - 1) / 3) * (v + 6), u, v); for (i in 0...4) a.btn(tl[i].t, x + i % 2 * (side / 2 - 4), tp + 3 * (v + 6) + 6 + Std.int(i / 2) * 50, side / 2 - 10, 44, tl[i].f, i == 0 && pen); }
    else { var y = by + S + 20, u = (w - 20 - 8 * 4) / 9, v = min(58, u * 1.4); for (d in 1...10) dig(d, 10 + (d - 1) * (u + 4), y, u, v); y += v + 14; var z = (w - 20 - 3 * 6) / 4; for (i in 0...4) a.btn(tl[i].t, 10 + i * (z + 6), y, z, 46, tl[i].f, i == 0 && pen); }
  }
  override public function down(x:Float, y:Float) { if (ch == null) return; var c = Math.floor((x - bx) / q), r = Math.floor((y - by) / q); if (c >= 0 && r >= 0 && c < 9 && r < 9) { sel = r * 9 + c; a.sound('tap', .4); } else sel = -1; }
  function snap() { hist.push({ v: val.copy(), n: notes.copy() }); if (hist.length > 200) hist.shift(); }
  function input(d:Int) { if (ended || sel < 0) { if (sel < 0) a.say(a.T('Tap an empty square first.')); return; } if (given[sel]) return; snap(); if (pen) { if (val[sel] == 0) notes[sel] ^= 1 << d; a.sound('tap'); } else { val[sel] = val[sel] == d ? 0 : d; notes[sel] = 0; if (val[sel] != 0) { for (i in SudokuMaker.PEER[sel]) notes[i] &= ~(1 << d); if (d != ch.sol[sel]) { miss++; a.sound('miss'); } else { a.sound('good'); units(sel); } } } check(); }
  function units(i:Int) { flashed = []; for (k in 0...3) { var u = [for (j in 0...81) if (k == 0 ? Std.int(j / 9) == Std.int(i / 9) : k == 1 ? j % 9 == i % 9 : SudokuMaker.boxOf(j) == SudokuMaker.boxOf(i)) j], all = true; for (j in u) if (val[j] != ch.sol[j]) all = false; if (all) { flashed = flashed.concat(u); flash = .9; } } }
  function erase() { if (ended || sel < 0 || given[sel]) return; snap(); val[sel] = 0; notes[sel] = 0; a.sound('tap'); }
  function undo() { if (ended || hist.length == 0) return; var x = hist.pop(); val = x.v; notes = x.n; a.sound('tap'); }
  function hint() { if (ended) return; var t = sel >= 0 && !given[sel] && val[sel] != ch.sol[sel] ? sel : -1; if (t < 0) for (i in 0...81) if (val[i] != ch.sol[i]) { t = i; break; } if (t < 0) return; snap(); val[t] = ch.sol[t]; notes[t] = 0; sel = t; hints++; if (race != null) extra += 30; a.sound('good'); a.say('💡 ' + a.T('Here is one number to help you.') + (race != null ? ' +30 s' : '')); units(t); check(); }
  function check() { for (i in 0...81) if (val[i] != ch.sol[i]) return; keep(false); var s = secs(); finish({ ms: Std.int(s * 1000), hints: hints, mistakes: miss }, a.T('You solved the puzzle!') + ' ' + clock(s) + (hints > 0 ? '\n' + a.T('Hints used') + ': ' + hints : ''), race != null ? '' : bestLine(Std.int(s), true, function(x) return clock(x))); }
  override public function key(k:String):Bool { if (ch == null) return false; var d = k.length == 1 ? '123456789'.indexOf(k) : -1; if (d >= 0) { input(d + 1); return true; } if (k == 'Backspace') { erase(); return true; } if (k == 'n') { pen = !pen; return true; } var m = k == 'ArrowUp' ? -9 : k == 'ArrowDown' ? 9 : k == 'ArrowLeft' ? -1 : k == 'ArrowRight' ? 1 : 0; if (m != 0) { var n = (sel < 0 ? 40 : sel) + m; if (n >= 0 && n < 81) sel = n; return true; } return false; }
}
