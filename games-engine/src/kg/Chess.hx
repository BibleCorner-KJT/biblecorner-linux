package kg;
import kg.U.*;
/** f from, t to, pr the piece it becomes (1 to 6) or 0, c what is taken, k: 1 castling, 2 taken in passing, 3 two steps */
typedef CHM = { f:Int, t:Int, pr:Int, c:Int, k:Int };
typedef CHS = { b:Array<Int>, t:Int, cas:Int, ep:Int, half:Int, v:Int };
class ChessR extends Rules<CHS, CHM> {
  static var V = [0, 100, 320, 330, 500, 900, 0];
  static var P = [[], [0, 0, 0, 0, 0, 0, 0, 0, 50, 50, 50, 50, 50, 50, 50, 50, 10, 10, 20, 30, 30, 20, 10, 10, 5, 5, 10, 25, 25, 10, 5, 5, 0, 0, 0, 20, 20, 0, 0, 0, 5, -5, -10, 0, 0, -10, -5, 5, 5, 10, 10, -20, -20, 10, 10, 5, 0, 0, 0, 0, 0, 0, 0, 0],
    [-50, -40, -30, -30, -30, -30, -40, -50, -40, -20, 0, 0, 0, 0, -20, -40, -30, 0, 10, 15, 15, 10, 0, -30, -30, 5, 15, 20, 20, 15, 5, -30, -30, 0, 15, 20, 20, 15, 0, -30, -30, 5, 10, 15, 15, 10, 5, -30, -40, -20, 0, 5, 5, 0, -20, -40, -50, -40, -30, -30, -30, -30, -40, -50],
    [-20, -10, -10, -10, -10, -10, -10, -20, -10, 0, 0, 0, 0, 0, 0, -10, -10, 0, 5, 10, 10, 5, 0, -10, -10, 5, 5, 10, 10, 5, 5, -10, -10, 0, 10, 10, 10, 10, 0, -10, -10, 10, 10, 10, 10, 10, 10, -10, -10, 5, 0, 0, 0, 0, 5, -10, -20, -10, -10, -10, -10, -10, -10, -20],
    [0, 0, 0, 0, 0, 0, 0, 0, 5, 10, 10, 10, 10, 10, 10, 5, -5, 0, 0, 0, 0, 0, 0, -5, -5, 0, 0, 0, 0, 0, 0, -5, -5, 0, 0, 0, 0, 0, 0, -5, -5, 0, 0, 0, 0, 0, 0, -5, -5, 0, 0, 0, 0, 0, 0, -5, 0, 0, 0, 5, 5, 0, 0, 0],
    [-20, -10, -10, -5, -5, -10, -10, -20, -10, 0, 0, 0, 0, 0, 0, -10, -10, 0, 5, 5, 5, 5, 0, -10, -5, 0, 5, 5, 5, 5, 0, -5, 0, 0, 5, 5, 5, 5, 0, -5, -10, 5, 5, 5, 5, 5, 0, -10, -10, 0, 5, 0, 0, 0, 0, -10, -20, -10, -10, -5, -5, -10, -10, -20],
    [-30, -40, -40, -50, -50, -40, -40, -30, -30, -40, -40, -50, -50, -40, -40, -30, -30, -40, -40, -50, -50, -40, -40, -30, -30, -40, -40, -50, -50, -40, -40, -30, -20, -30, -30, -40, -40, -30, -30, -20, -10, -20, -20, -20, -20, -20, -20, -10, 20, 20, 0, 0, 0, 0, 20, 20, 20, 30, 10, 0, 0, 10, 30, 20]];
  /** what a piece is worth on a square, for the side of good */
  static var W:Array<Array<Int>> = [for (k in 0...13) [for (i in 0...64) k == 0 ? 0 : k < 7 ? V[k] + P[k][i] : -(V[k - 6] + P[k - 6][i ^ 56])]];
  static function steps(l:Array<Array<Int>>):Array<Array<Int>> return [for (i in 0...64) [for (d in l) { var r = (i >> 3) + d[0], c = (i & 7) + d[1]; if (r >= 0 && r < 8 && c >= 0 && c < 8) r * 8 + c; }]];
  static var KN = steps([[-2, -1], [-2, 1], [-1, -2], [-1, 2], [1, -2], [1, 2], [2, -1], [2, 1]]);
  static var KG = steps([[-1, -1], [-1, 0], [-1, 1], [0, -1], [0, 1], [1, -1], [1, 0], [1, 1]]);
  /** the lines from every square: the first four straight, the others slanting */
  static var RAY:Array<Array<Array<Int>>> = [for (i in 0...64) [for (d in [[-1, 0], [1, 0], [0, -1], [0, 1], [-1, -1], [-1, 1], [1, -1], [1, 1]]) { var o = [], r = (i >> 3) + d[0], c = (i & 7) + d[1]; while (r >= 0 && r < 8 && c >= 0 && c < 8) { o.push(r * 8 + c); r += d[0]; c += d[1]; } o; }]];
  override public function init(n:Int):CHS return { b: [10, 8, 9, 11, 12, 9, 8, 10, 7, 7, 7, 7, 7, 7, 7, 7].concat([for (i in 0...32) 0]).concat([1, 1, 1, 1, 1, 1, 1, 1, 4, 2, 3, 5, 6, 3, 2, 4]), t: 0, cas: 15, ep: -1, half: 0, v: 0 };
  override public function turn(s:CHS):Int return s.t;
  /** is square i reached by side by (0 good, 1 evil)? */
  public static function hit(b:Array<Int>, i:Int, by:Int):Bool {
    var o = by * 6; for (k in KN[i]) if (b[k] == o + 2) return true; for (k in KG[i]) if (b[k] == o + 6) return true; var R = RAY[i];
    for (d in 0...8) { var q = o + (d < 4 ? 4 : 3); for (k in R[d]) { var x = b[k]; if (x != 0) { if (x == q || x == o + 5) return true; break; } } }
    var c = i & 7; if (by == 0) { if (i < 56) { if (c > 0 && b[i + 7] == 1) return true; if (c < 7 && b[i + 9] == 1) return true; } } else if (i > 7) { if (c > 0 && b[i - 9] == 7) return true; if (c < 7 && b[i - 7] == 7) return true; } return false;
  }
  public static function check(s:CHS, side:Int):Bool { var k = s.b.indexOf(side * 6 + 6); return k >= 0 && hit(s.b, k, 1 - side); }
  function all(s:CHS, takes:Bool):Array<CHM> {
    var b = s.b, t = s.t, lo = t * 6, o:Array<CHM> = []; inline function mine(x:Int) return x > lo && x <= lo + 6; 
    for (i in 0...64) { var x = b[i]; if (!mine(x)) continue; var k = x - lo;
      if (k == 1) { var d = t == 0 ? -8 : 8, r = i >> 3, c = i & 7, last = t == 0 ? r == 1 : r == 6, to = i + d; function add(to:Int, cp:Int, kk:Int) if (last) for (q in [5, 2, 4, 3]) o.push({ f: i, t: to, pr: q, c: cp, k: 0 }); else o.push({ f: i, t: to, pr: 0, c: cp, k: kk });
        if (b[to] == 0 && (!takes || last)) { add(to, 0, 0); if (!takes && r == (t == 0 ? 6 : 1) && b[to + d] == 0) o.push({ f: i, t: to + d, pr: 0, c: 0, k: 3 }); }
        for (e in [-1, 1]) if (c + e >= 0 && c + e < 8) { var q = b[to + e]; if (q != 0 && !mine(q)) add(to + e, q, 0); else if (to + e == s.ep && s.ep >= 0) o.push({ f: i, t: to + e, pr: 0, c: 7 - lo, k: 2 }); } }
      else if (k == 2 || k == 6) { for (j in (k == 2 ? KN[i] : KG[i])) { var q = b[j]; if (q == 0 ? !takes : !mine(q)) o.push({ f: i, t: j, pr: 0, c: q, k: 0 }); }
        if (k == 6 && !takes) { var h = t == 0 ? 60 : 4; if (i == h && !hit(b, h, 1 - t)) { if (s.cas & (t == 0 ? 1 : 4) != 0 && b[h + 1] == 0 && b[h + 2] == 0 && !hit(b, h + 1, 1 - t)) o.push({ f: h, t: h + 2, pr: 0, c: 0, k: 1 }); if (s.cas & (t == 0 ? 2 : 8) != 0 && b[h - 1] == 0 && b[h - 2] == 0 && b[h - 3] == 0 && !hit(b, h - 1, 1 - t)) o.push({ f: h, t: h - 2, pr: 0, c: 0, k: 1 }); } } }
      else { var R = RAY[i]; for (d in (k == 3 ? 4 : 0)...(k == 4 ? 4 : 8)) for (j in R[d]) { var q = b[j]; if (q == 0) { if (!takes) o.push({ f: i, t: j, pr: 0, c: 0, k: 0 }); } else { if (!mine(q)) o.push({ f: i, t: j, pr: 0, c: q, k: 0 }); break; } } } }
    return o;
  }
  override public function apply(s:CHS, m:CHM):CHS {
    var b = s.b.copy(), x = b[m.f], v = s.v - W[x][m.f], cas = s.cas; b[m.f] = 0; if (m.k == 2) { var q = m.t + (s.t == 0 ? 8 : -8); v -= W[b[q]][q]; b[q] = 0; } else if (m.c != 0) v -= W[m.c][m.t];
    if (m.pr != 0) x = s.t * 6 + m.pr; b[m.t] = x; v += W[x][m.t]; if (m.k == 1) { var a = m.t > m.f ? m.f + 3 : m.f - 4, z = m.t > m.f ? m.f + 1 : m.f - 1, rk = b[a]; b[a] = 0; b[z] = rk; v += W[rk][z] - W[rk][a]; }
    if (cas != 0) for (q in [m.f, m.t]) { if (q == 60) cas &= 12; else if (q == 4) cas &= 3; else if (q == 63) cas &= 14; else if (q == 56) cas &= 13; else if (q == 7) cas &= 11; else if (q == 0) cas &= 7; }
    return { b: b, t: 1 - s.t, cas: cas, ep: m.k == 3 ? (m.f + m.t) >> 1 : -1, half: m.c != 0 || s.b[m.f] == 1 || s.b[m.f] == 7 ? 0 : s.half + 1, v: v };
  }
  override public function legal(s:CHS):Array<CHM> return [for (m in all(s, false)) if (!check(apply(s, m), s.t)) m];
  static function worth(m:CHM):Int return (m.c != 0 ? V[(m.c - 1) % 6 + 1] * 10 + 100 : 0) + m.pr * 200;
  override public function order(s:CHS, m:Array<CHM>):Array<CHM> { var o = [for (x in m) { m: x, v: worth(x) - (x.c != 0 ? V[(s.b[x.f] - 1) % 6 + 1] : 0) }]; o.sort(function(a, b) return b.v - a.v); return [for (x in o) x.m]; }
  function quiet(s:CHS, a:Float, b:Float, d:Int):Float {
    if ((++nodes & 63) == 0 && haxe.Timer.stamp() > end) out = true; if (out) return 0; var st:Float = s.t == 0 ? s.v : -s.v; if (st >= b) return b; if (st > a) a = st; if (d <= 0) return a;
    for (m in order(s, all(s, true))) { if (m.c == s.t * -6 + 12) return 90000; var v = -quiet(apply(s, m), -b, -a, d - 1); if (out) return 0; if (v >= b) return b; if (v > a) a = v; } return a;
  }
  var killer:Map<Int, Int> = new Map();
  function think(s:CHS, d:Int, a:Float, b:Float, ply:Int):Float {
    if (d <= 0) return quiet(s, a, b, 5); if ((++nodes & 31) == 0 && haxe.Timer.stamp() > end) out = true; if (out) return 0; var any = false, l = order(s, all(s, false)), kl = killer.exists(ply) ? killer[ply] : -1; if (kl >= 0) for (i in 0...l.length) if (l[i].f * 64 + l[i].t == kl && l[i].c == 0) { var x = l.splice(i, 1)[0], j = 0; while (j < l.length && l[j].c != 0) j++; l.insert(j, x); break; }
    for (m in l) { var n = apply(s, m); if (check(n, s.t)) continue; any = true; var v = -think(n, d - 1, -b, -a, ply + 1); if (out) return 0; if (v >= b) { if (m.c == 0) killer[ply] = m.f * 64 + m.t; return b; } if (v > a) a = v; }
    return any ? a : check(s, s.t) ? -100000 + ply : 0;
  }
  override public function ai(s:CHS, l:String):CHM {
    var ms = order(s, shuffle(legal(s))); if (ms.length == 0) return null; end = haxe.Timer.stamp() + (l == 'hard' ? 3.2 : 1.5); out = false; nodes = 0; killer = new Map(); var mx = l == 'easy' ? 1 : l == 'medium' ? 2 : 12, nz = l == 'easy' ? 140 : l == 'medium' ? 30 : 0, sc:Array<{m:CHM, v:Float}> = [for (m in ms) { m: m, v: 0.0 }];
    for (d in 1...mx + 1) { var a = -1e6, c = [], o = false; for (x in sc) { var v = nz > 0 ? (l == 'easy' ? -quiet(apply(s, x.m), -1e6, 1e6, 0) : -think(apply(s, x.m), d - 1, -1e6, 1e6, 1)) : -think(apply(s, x.m), d - 1, -1e6, -a, 1); if (out) { o = true; break; } if (v > a) { a = v; } else if (nz == 0) v = a - 1; c.push({ m: x.m, v: v }); }
      if (o) { if (c.length > 0 && nz == 0) { c.sort(function(p, q) return p.v < q.v ? 1 : p.v > q.v ? -1 : 0); if (c[0].m == sc[0].m || c.length > 1) sc = c; } break; } sc = c; if (nz > 0) for (x in sc) x.v += (rnd() - .5) * nz; sc.sort(function(p, q) return p.v < q.v ? 1 : p.v > q.v ? -1 : 0); if (a > 90000) break; }
    if (l == 'easy' && sc.length > 2 && rnd() < .25) return sc[1 + Std.int(rnd() * min(3, sc.length - 1))].m; return sc[0].m;
  }
  public var seen:Map<String, Int> = new Map(); public var tr:String->String;
  public static function keyOf(s:CHS):String return s.b.join(',') + s.t + '.' + s.cas + '.' + s.ep;
  override public function result(s:CHS):{w:Int, text:String} {
    if (legal(s).length == 0) return check(s, s.t) ? { w: 1 - s.t, text: null } : { w: -1, text: tr('Stalemate: no one can move, and no one is in check.') };
    var n = seen[keyOf(s)]; if (n != null && n >= 3) return { w: -1, text: tr('The same position came three times.') }; if (s.half >= 100) return { w: -1, text: tr('Fifty moves without a capture or a soldier moving.') };
    var mi = 0, ot = 0; for (x in s.b) { var k = x == 0 ? 6 : (x - 1) % 6 + 1; if (k == 6) continue; if (k == 2 || k == 3) mi++; else ot++; } return ot == 0 && mi <= 1 ? { w: -1, text: tr('There are not enough pieces left to win.') } : null;
  }
}
/** Holy War: the side of good against the side of evil */
class Chess extends Duo<CHS, CHM> {
  static var NAME = ['', 'A soldier of light', 'Saint George', 'A holy bishop', 'The Church', 'The Archangel Gabriel', 'The Archangel Michael', 'A little demon', 'The dragon', 'A false prophet', 'The tower of Babel', 'The old serpent', 'The devil'];
  static var ROLE = ['', 'Pawn', 'Knight', 'Bishop', 'Rook', 'Queen', 'King'];
  static var HOW = ['', 'Armed with the shield of faith. Moves forward one square (two on its first move) and captures diagonally. At the far end it becomes a stronger piece.', 'The brave soldier of Christ. Jumps in an L shape, even over other pieces.', 'A shepherd of the Church. Moves any number of squares diagonally.', 'A strong tower for God’s people. Moves any number of squares up, down or sideways.', 'The messenger of good news. Moves any number of squares in any direction.', 'He leads the armies of heaven. Moves one square in any direction.', 'A small temptation. Moves forward one square (two on its first move) and captures diagonally.', 'Fierce, but defeated. Jumps in an L shape, even over other pieces.', 'He tells lies about God. Moves any number of squares diagonally.', 'Built by pride, never finished. Moves any number of squares up, down or sideways.', 'The deceiver from the garden. Moves any number of squares in any direction.', 'The enemy of our souls. Moves one square in any direction.'];
  static var VERSE:Array<Array<Dynamic>> = [[], ['Ephesians', 6, 16, 16], ['2 Timothy', 2, 3, 3], ['1 Peter', 5, 2, 2], ['Proverbs', 18, 10, 10], ['Luke', 1, 19, 19], ['Revelation', 12, 7, 7], ['James', 4, 7, 7], ['Revelation', 12, 9, 9], ['Matthew', 7, 15, 15], ['Genesis', 11, 4, 4], ['Genesis', 3, 1, 1], ['1 Peter', 5, 8, 8]];
  var hist:Array<CHM> = []; var was0:Array<CHS> = []; var sel = -1; var ms:Array<CHM> = []; var gm:CHM; var gt:Float = 0; var gp = 0; var drag:Array<Float>; var cr:ChessR; var taken = [[], []]; var undoT:Float = 0; var hintM:CHM; var hinting:Job;
  public function new(a:App) { cr = new ChessR(); super(a, 'chess', cr, ['The side of good', 'The side of evil']); cr.tr = function(s) return a.T(s); flips = true; bg0 = 0xFF4A3A6E; bg1 = 0xFF1A1030; tap = ''; delay = .5; }
  override function setup() { super.setup(); hist = []; was0 = []; var k:Dynamic = a.kept('chess_save'); if (k != null && k.hist != null && k.mode != 'net') { var h:Array<Dynamic> = k.hist; if (h.length > 1) a.card.btns.insert(1, { t: '↻ ' + a.T('Continue the saved battle'), f: function() { begin(k.mode == 'two' || k.mode == 'local' ? 'local' : 'cpu'); replay(h); after2(); }, main: false }); } }
  function after2() { var e = r.result(s); if (e == null) next(); }
  /** the moves from the beginning: each one is checked against the rules */
  function replay(h:Array<Dynamic>) { s = r.init(1); hist = []; was0 = []; taken = [[], []]; cr.seen = new Map(); mark(); for (x in h) { var f:Int = x[0], t:Int = x[1], q = x[2] == null ? '' : Std.string(x[2]).toLowerCase(), pr = q == '' ? 0 : ' pnbrqk'.indexOf(q), got:CHM = null; for (m in r.legal(s)) if (m.f == f && m.t == t && m.pr == pr) got = m; if (got == null) break; push(got); s = r.apply(s, got); mark(); } sel = -1; ms = []; a.touch(); }
  function push(m:CHM) { was0.push(s); hist.push(m); if (m.c != 0) taken[s.t].push(m.c); }
  function mark() { var k = ChessR.keyOf(s); cr.seen[k] = (cr.seen.exists(k) ? cr.seen[k] : 0) + 1; }
  function list():Array<Dynamic> return [for (m in hist) ([m.f, m.t, m.pr == 0 ? '' : ' PNBRQK'.charAt(m.pr)] : Array<Dynamic>)];
  override function begin(m:String, ?d:Dynamic) { if (m == 'net') ss = [0, 1]; hist = []; was0 = []; taken = [[], []]; cr.seen = new Map(); super.begin(m, d); if (hist.length == 0) mark(); }
  override function wrap():Dynamic return { hist: list(), n: n };
  override function take(w:Dynamic) { if (w == null || w.hist == null) return; var h:Array<Dynamic> = w.hist, k = hist.length; if (h.length == k + 1) { var last = h[k], f:Int = last[0], t:Int = last[1]; replay(h); if (hist.length > k) { gm = hist[k]; gt = 0; gp = was0[k].b[gm.f]; sounds(gm); } } else replay(h); if (w.n != null) n = w.n; }
  override function news(d:Dynamic, same:Bool) { if (d != null && d.state != null && d.state.n == null) d.state.n = n; super.news(d, same); }
  override function rematch() { a.keep('chess_save', null); hist = []; was0 = []; taken = [[], []]; cr.seen = new Map(); super.rematch(); if (mode == 'net') ss = [0, 1]; mark(); }
  override public function fresh() { sel = -1; ms = []; drag = null; hintM = null; }
  override function go(m:CHM) { push(m); super.go(m); mark(); undoT = 6; sounds(m); if (mode != 'net') a.keep('chess_save', r.result(s) != null ? null : { mode: mode, hist: list() }); }
  function sounds(m:CHM) a.sound(ChessR.check(s, s.t) ? 'check' : m.c != 0 ? 'battle' : m.k == 1 ? 'trumpet' : 'chessmove');
  override function moved(was:CHS, m:CHM) { gm = m; gt = 0; gp = was.b[m.f]; }
  override public function busy():Bool return gm != null;
  override public function step(dt:Float):Bool { if (undoT > 0) { undoT -= dt; if (undoT <= 0) a.touch(); } if (hinting != null && hinting.done) { hinting = null; if (hintM != null) { sel = hintM.f; ms = [hintM]; msg = a.T('Try moving this piece to the glowing square.'); a.sound('good'); } } if (gm != null) { gt += dt * 4; if (gt >= 1) gm = null; super.step(dt); return true; } return super.step(dt) || hinting != null; }
  override public function status():String { if (mode != '' && !over && msg == '' && !(mode == 'net' && !friendIn) && ChessR.check(s, s.t) && (mode == 'local' || s.t == mySide())) return a.T('Check! Protect your king.'); return super.status(); }
  override public function piece(x:Int, cx:Float, cy:Float, rr:Float) art(x == 0 ? 6 : 12, cx, cy + rr * .1, rr * 2.4);
  function art(v:Int, cx:Float, cy:Float, q:Float) { v--; p.img('chess.png', v % 6 * 192 + 1, Std.int(v / 6) * 232 + 1, 190, 230, cx - q * .55, cy - q * .82, q * 1.1, q * 1.33); }
  function at(i:Int):Array<Float> { var v = flip() ? 63 - i : i, q = bw / 8; return [bx + ((v & 7) + .5) * q, by + ((v >> 3) + .5) * q]; }
  override public function board(x:Float, y:Float, w:Float, h:Float) {
    var q = w / 8; a.box(x - 8, y - 6, w + 16, h + 18, 10, 0x77000000); a.shade(x - 8, y - 8, w + 16, h + 16, 10, 0xFFE3B94F, 0xFF8A611A);
    for (i in 0...64) { var d = ((i >> 3) + (i & 7)) % 2 == 1; a.box(x + (i & 7) * q, y + (i >> 3) * q, q + .6, q + .6, 0, d ? 0xFF7B5EA7 : 0xFFF3EAD2); }
    function sq(i:Int, c:Int) { var z = at(i); a.box(z[0] - q / 2, z[1] - q / 2, q, q, 0, c); } if (hist.length > 0) { var l = hist[hist.length - 1]; sq(l.f, 0x55F2C14E); sq(l.t, 0x77F2C14E); } if (sel >= 0) sq(sel, 0x9967C7A0);
    if (mode != '' && ChessR.check(s, s.t)) { var z = at(s.b.indexOf(s.t * 6 + 6)); p.begin(); p.arc(z[0], z[1], q * .7, q * .7, 0, TAU); p.grad(true, z[0], z[1], q * .7, 0, [0xCCFF2A1A, 0x00FF2A1A], [.2, 1], false); }
    var ord = [for (i in 0...64) flip() ? 63 - i : i], hide = gm != null ? gm.t : -1, hr = gm != null && gm.k == 1 ? (gm.t > gm.f ? gm.f + 1 : gm.f - 1) : -1; if (gm != null && gm.c != 0) { var z = at(gm.k == 2 ? gm.t + (gp < 7 ? 8 : -8) : gm.t); p.save(); p.alpha(1 - gt); art(gm.c, z[0], z[1], q); p.restore(); }
    for (i in ord) { var v = s.b[i]; if (v == 0 || i == hide || i == hr || (drag != null && i == sel)) continue; var z = at(i); art(v, z[0], z[1], q); }
    for (m in ms) { var z = at(m.t); if (m.c != 0) a.ring(z[0], z[1], q * .44, 0xCCE0402A, q * .07); else a.disc(z[0], z[1], q * .15, 0xAA2E8B57); }
    if (gm != null) { var e = gt * gt * (3 - 2 * gt), c = at(gm.f), d = at(gm.t), j = (gp - 1) % 6 == 1 ? Math.sin(gt * PI) * q * .5 : 0; if (hr >= 0) { var f = at(gm.t > gm.f ? gm.f + 3 : gm.f - 4), g = at(hr); art(s.b[hr], f[0] + (g[0] - f[0]) * e, f[1] + (g[1] - f[1]) * e, q); } art(gt > .9 ? s.b[gm.t] : gp, c[0] + (d[0] - c[0]) * e, c[1] + (d[1] - c[1]) * e - j, q); }
    if (drag != null && sel >= 0) art(s.b[sel], drag[0], drag[1] - q * .35, q * 1.2);
    // the pieces that were taken, beside the board
    if (a.h > a.w) for (k in 0...2) { var l = taken[flip() ? 1 - k : k], yy = k == 0 ? y + h + 30 : y - 24, g = min(20, w / (l.length + 1)); for (i in 0...l.length) art(l[i], x + 12 + i * g, yy + 6, 24); }
    if (mode != '' && mode != 'net' && !over && hist.length > 0 && a.card == null) { var ww = 120.0, yy = a.h > a.w ? min(y + h + 50, a.h - a.bottom - 84) : y + h - 40; a.btn('↶ ' + a.T('Undo'), a.h > a.w ? a.w / 2 - ww / 2 : a.w - ww - 12, yy, ww, 38, undo, false); }
  }
  function undo() { if (busy() || over || hist.length == 0) return; thinking = null; var k = mode == 'cpu' && s.t == 0 && hist.length > 1 ? 2 : 1; for (i in 0...k) { var key = ChessR.keyOf(s); cr.seen[key] = cr.seen[key] - 1; s = was0.pop(); var m = hist.pop(); if (m.c != 0) taken[s.t].pop(); } fresh(); undoT = 0; if (mode != 'net') a.keep('chess_save', hist.length == 0 ? null : { mode: mode, hist: list() }); a.sound('tap'); a.touch(); }
  override public function menu() { var o = super.menu(); if (can() && mode != '') o.push({ t: '💡 ' + a.T('Hint'), f: function() { a.shut(); if (hinting != null) return; var st = s; hinting = new Job(function() hintM = cr.ai(st, 'hard')); p.job(hinting); } }); o.push({ t: '📖 ' + a.T('Meet the pieces and how they move'), f: function() meet(6) }); return o; }
  override public function help():String return '';
  function meet(v:Int) { var V = VERSE[v], t = p.verse(V[0], V[1], V[2], V[3]), ordr = [6, 5, 3, 2, 4, 1, 12, 11, 9, 8, 10, 7], i = ordr.indexOf(v); a.show('', a.T(NAME[v]) + ' · ' + a.T(ROLE[(v - 1) % 6 + 1]), a.T(HOW[v]) + (t == null || t == '' ? '' : '\n\n“' + t + '”'), [{ t: a.T('Next') + ' →', f: function() meet(ordr[(i + 1) % 12]), main: true }, { t: a.T('Back'), f: a.shut, main: false }], a.shut, { h: 130, d: function(x, y, w) art(v, x + w / 2, y + 86, 100) }); }
  override function rulesCard() meet(6);
  override function finish(e:{w:Int, text:String}) {
    super.finish(e); var V:Array<Dynamic> = e.w < 0 ? ['Ephesians', 6, 13, 13] : e.w == 0 ? ['James', 4, 7, 7] : ['John', 16, 33, 33], good = e.w == 0, t = p.verse(V[0], V[1], V[2], V[3]); if (e.text == null) e.text = a.T(good ? (mode == 'cpu' ? 'You trapped the devil’s king. Resist the devil, and he will flee from you!' : 'The side of good wins the battle!') : 'Christ has already overcome the world. Put on the whole armour of God and try again!'); if (t != null && t != '') e.text += '\n\n“' + t + '”'; a.keep('chess_save', null);
  }
  function cell(x:Float, y:Float):Int { var c = Math.floor((x - bx) / (bw / 8)), q = Math.floor((y - by) / (bw / 8)); if (c < 0 || q < 0 || c > 7 || q > 7) return -1; var i = q * 8 + c; return flip() ? 63 - i : i; }
  function to(i:Int):Bool { var h = [for (m in ms) if (m.t == i) m]; if (h.length == 0) return false; if (h.length > 1) a.show('', a.T('Your soldier reached the end! Choose what it becomes:'), '', [for (m in h) { var k = m; { t: a.T(NAME[s.t * 6 + k.pr]), f: function() { a.shut(); play(k); }, main: k.pr == 5 }; }], a.shut); else play(h[0]); return true; }
  override public function down(x:Float, y:Float) { if (!can()) return; var i = cell(x, y); if (i < 0) { fresh(); return; } if (sel >= 0 && to(i)) return; fresh(); msg = ''; var v = s.b[i]; if (v != 0 && (v < 7 ? 0 : 1) == s.t) { sel = i; ms = [for (m in r.legal(s)) if (m.f == i) m]; drag = null; a.sound('tap', .5); } }
  override public function move(x:Float, y:Float) if (sel >= 0 && can()) { var z = at(sel); if (drag != null || hyp(x - z[0], y - z[1]) > bw / 8 * .55) drag = [x, y]; }
  override public function up(x:Float, y:Float) { if (drag == null) return; drag = null; var i = cell(x, y); if (i >= 0 && sel >= 0) to(i); }
}
