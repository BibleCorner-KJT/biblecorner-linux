package kg;
import kg.U.*;

/* ======================= Loaves and Fishes ======================= */
typedef C4S = { b:Array<Int>, t:Int, last:Int };
class C4R extends Rules<C4S, Int> {
  static var LINES:Array<Array<Int>> = mk();
  static function mk() { var o = []; for (r in 0...6) for (c in 0...7) for (d in [[0, 1], [1, 0], [1, 1], [1, -1]]) { var e = r + d[0] * 3, f = c + d[1] * 3; if (e < 6 && f >= 0 && f < 7) o.push([for (j in 0...4) (r + d[0] * j) * 7 + c + d[1] * j]); } return o; }
  override public function init(n:Int):C4S return { b: [for (i in 0...42) 0], t: 0, last: -1 };
  override public function turn(s:C4S):Int return s.t;
  override public function legal(s:C4S):Array<Int> return [for (c in [3, 2, 4, 1, 5, 0, 6]) if (s.b[c] == 0) c];
  override public function order(s:C4S, m:Array<Int>):Array<Int> { var o = m.copy(); o.sort(function(a, b) { var x = a > 3 ? a - 3 : 3 - a, y = b > 3 ? b - 3 : 3 - b; return x - y; }); return o; }
  public static function floor(b:Array<Int>, c:Int):Int { var r = 5; while (r >= 0 && b[r * 7 + c] != 0) r--; return r; }
  override public function apply(s:C4S, c:Int):C4S { var b = s.b.copy(), r = floor(b, c); if (r < 0) return s; b[r * 7 + c] = s.t + 1; return { b: b, t: 1 - s.t, last: r * 7 + c }; }
  public static function line(b:Array<Int>):Array<Int> { for (l in LINES) { var v = b[l[0]]; if (v != 0 && v == b[l[1]] && v == b[l[2]] && v == b[l[3]]) return l; } return null; }
  override public function result(s:C4S):{w:Int, text:String} { var k = s.last; if (k < 0) return null; var b = s.b, v = b[k], r = Std.int(k / 7), c = k % 7;
    for (d in [[0, 1], [1, 0], [1, 1], [1, -1]]) { var n = 1; for (g in [-1, 1]) { var y = r + d[0] * g, x = c + d[1] * g; while (y >= 0 && y < 6 && x >= 0 && x < 7 && b[y * 7 + x] == v) { n++; y += d[0] * g; x += d[1] * g; } } if (n >= 4) return { w: v - 1, text: null }; }
    for (i in 0...7) if (b[i] == 0) return null; return { w: -1, text: null }; }
  override public function score(s:C4S):Float { var me = s.t + 1, b = s.b, sc = 0; for (r in 0...6) { var v = b[r * 7 + 3]; if (v != 0) sc += v == me ? 3 : -3; } for (l in LINES) { var m = 0, h = 0; for (i in l) { var v = b[i]; if (v == me) m++; else if (v != 0) h++; } if (m > 0 && h > 0) continue; sc += m == 3 ? 6 : m == 2 ? 2 : 0; sc -= h == 3 ? 8 : h == 2 ? 2 : 0; } return sc; }
  override public function depth(l:String):Int return l == 'easy' ? 2 : l == 'medium' ? 4 : 8;
  override public function noise(l:String):Float return l == 'easy' ? 30 : l == 'medium' ? 4 : 0;
}
class C4 extends Duo<C4S, Int> {
  var fall:Float = -1; var fallTo = 0; var fallAt = 0; var hover = -1; var vy:Float = 0;
  public function new(a:App) { super(a, 'c4', new C4R(), ['Loaves', 'Fishes']); ratio = 7 / 7; bg0 = 0xFF8FC9E8; bg1 = 0xFF2F6E9E; }
  override function moved(was:C4S, c:Int) { fallAt = s.last; fall = 0; vy = 0; fallTo = Std.int(s.last / 7); }
  override public function busy():Bool return fall >= 0;
  override public function step(dt:Float):Bool { if (fall >= 0) { vy += 38 * dt; fall += vy * dt; if (fall >= fallTo + 1) { if (vy > 5) { fall = fallTo + 1 - .001; vy = -vy * .28; } else fall = -1; a.sound('card', .6); } super.step(dt); return true; } return super.step(dt); }
  override public function piece(x:Int, cx:Float, cy:Float, r:Float) {
    a.disc(cx, cy + r * .08, r, x == 0 ? 0xFFB07A12 : 0xFF1D4F80); p.begin(); p.arc(cx, cy, r, r, 0, TAU); p.grad(true, cx - r * .35, cy - r * .4, r * 1.6, 0, x == 0 ? [0xFFFFE08A, 0xFFE9AE2E] : [0xFF7DB9EE, 0xFF2D6DAE], [0, 1], false); a.ring(cx, cy, r * .86, x == 0 ? 0x88B07A12 : 0x88123E68, r * .07);
    if (x == 0) { a.oval(cx, cy + r * .08, r * .58, r * .38, 0xFF9A5F1A); a.oval(cx, cy, r * .58, r * .36, 0xFFD89238); for (k in -1...2) a.seg(cx + k * r * .24 - r * .07, cy - r * .2, cx + k * r * .24 + r * .07, cy + r * .1, 0xFFFBE2A8, r * .08); }
    else { p.begin(); p.to(cx - r * .62, cy); p.quad(cx - r * .1, cy - r * .55, cx + r * .36, cy); p.quad(cx - r * .1, cy + r * .55, cx - r * .62, cy); p.close(); p.fill(0xFFEAF4FF, false); a.poly([cx + r * .28, cy, cx + r * .66, cy - r * .3, cx + r * .58, cy, cx + r * .66, cy + r * .3], 0xFFEAF4FF); a.disc(cx - r * .36, cy - r * .08, r * .08, 0xFF123E68); }
  }
  override public function board(x:Float, y:Float, w:Float, h:Float) {
    var q = w / 7, top = y + q; if (can() && hover >= 0 && hover < 7) piece(s.t, x + q * (hover + .5), y + q * .48, q * .4);
    p.save(); p.begin(); p.round(x, y - q, w, h + q, 0); p.clip(false); for (i in 0...42) if (s.b[i] != 0) { var r = Std.int(i / 7), c = i % 7, yy:Float = fall >= 0 && i == fallAt ? y + q * (fall + .5) : top + q * (r + .5); piece(s.b[i] - 1, x + q * (c + .5), yy, q * .42); } p.restore();
    // the woven basket in front, with its openings
    p.begin(); p.round(x - 6, top - 4, w + 12, q * 6 + 12, 16); for (i in 0...42) p.arc(x + q * (i % 7 + .5), top + q * (Std.int(i / 7) + .5), q * .39, q * .39, 0, TAU); p.grad(false, x, top, x, top + q * 6, [0xFFC98B45, 0xFF8A5526], [0, 1], true);
    p.save(); p.begin(); p.round(x - 6, top - 4, w + 12, q * 6 + 12, 16); for (i in 0...42) p.arc(x + q * (i % 7 + .5), top + q * (Std.int(i / 7) + .5), q * .42, q * .42, 0, TAU); p.clip(true); var k = 0; while (k * q / 4 < q * 6 + 8) { a.seg(x - 6, top - 2 + k * q / 4, x + w + 6, top - 2 + k * q / 4, k % 2 == 0 ? 0x33FFE7B8 : 0x33401F05, 2.5); k++; } p.restore();
    for (i in 0...42) a.ring(x + q * (i % 7 + .5), top + q * (Std.int(i / 7) + .5), q * .4, 0xAA5E3612, q * .05);
    var l = C4R.line(s.b); if (l != null && fall < 0) for (i in l) a.ring(x + q * (i % 7 + .5), top + q * (Std.int(i / 7) + .5), q * .4, 0xFFFFF6B8, q * .09); else if (s.last >= 0 && fall < 0) a.ring(x + q * (s.last % 7 + .5), top + q * (Std.int(s.last / 7) + .5), q * .4, 0xCCFFFFFF, q * .04);
  }
  function col(x:Float):Int { var c = Math.floor((x - bx) / (bw / 7)); return c < 0 || c > 6 ? -1 : c; }
  override public function down(x:Float, y:Float) hover = col(x); override public function move(x:Float, y:Float) hover = col(x);
  override public function up(x:Float, y:Float) { var c = col(x); hover = -1; if (c >= 0 && y > by - 20 && s.b[c] == 0) play(c); }
  override public function key(k:String):Bool { if (k == 'ArrowLeft') hover = hover < 0 ? 3 : clampI(hover - 1, 0, 6); else if (k == 'ArrowRight') hover = hover < 0 ? 3 : clampI(hover + 1, 0, 6); else if ((k == 'Enter' || k == 'ArrowDown') && hover >= 0) { if (s.b[hover] == 0) play(hover); } else return false; return true; }
}

/* ======================= Checkers ======================= */
typedef CKS = { b:Array<Int>, t:Int, q:Int };
typedef CKM = { p:Array<Int>, x:Array<Int> };
class CKR extends Rules<CKS, CKM> {
  public static inline function side(p:Int):Int return p == 0 ? -1 : p < 3 ? 0 : 1;
  public static inline function king(p:Int):Bool return p == 2 || p == 4;
  static var DD = [[-1, -1], [-1, 1], [1, -1], [1, 1]];
  static function goes(p:Int, d:Array<Int>):Bool return king(p) || (side(p) == 0 ? d[0] < 0 : d[0] > 0);
  override public function init(n:Int):CKS return { b: [for (i in 0...64) { var r = i >> 3, c = i & 7; (r + c) % 2 == 0 ? 0 : r < 3 ? 3 : r > 4 ? 1 : 0; }], t: 0, q: 0 };
  override public function turn(s:CKS):Int return s.t;
  function jumps(b:Array<Int>, f:Int, p:Int, path:Array<Int>, caps:Array<Int>, out:Array<CKM>) {
    var any = false, r = f >> 3, c = f & 7; for (d in DD) { if (!goes(p, d)) continue; var tr = r + 2 * d[0], tc = c + 2 * d[1]; if (tr < 0 || tr > 7 || tc < 0 || tc > 7) continue; var mid = (r + d[0]) * 8 + c + d[1], to = tr * 8 + tc;
      if (b[to] != 0 || side(b[mid]) != 1 - side(p) || b[mid] == 0 || caps.indexOf(mid) >= 0) continue; any = true; var nb = b.copy(); nb[f] = 0; nb[to] = p; var cr = !king(p) && (side(p) == 0 ? tr == 0 : tr == 7);
      if (cr) out.push({ p: path.concat([to]), x: caps.concat([mid]) }); else jumps(nb, to, p, path.concat([to]), caps.concat([mid]), out); }
    if (!any && caps.length > 0) out.push({ p: path, x: caps });
  }
  override public function legal(s:CKS):Array<CKM> { var caps:Array<CKM> = [], st:Array<CKM> = []; for (i in 0...64) { var p = s.b[i]; if (p == 0 || side(p) != s.t) continue; jumps(s.b, i, p, [i], [], caps); if (caps.length == 0) for (d in DD) if (goes(p, d)) { var r = (i >> 3) + d[0], c = (i & 7) + d[1]; if (r >= 0 && r < 8 && c >= 0 && c < 8 && s.b[r * 8 + c] == 0) st.push({ p: [i, r * 8 + c], x: [] }); } } return caps.length > 0 ? caps : st; }
  override public function apply(s:CKS, m:CKM):CKS { var b = s.b.copy(), f = m.p[0], to = m.p[m.p.length - 1], p = b[f]; b[f] = 0; for (x in m.x) b[x] = 0; var r = to >> 3, o = p; if (p == 1 && r == 0) p = 2; if (p == 3 && r == 7) p = 4; b[to] = p; return { b: b, t: 1 - s.t, q: m.x.length > 0 || p != o ? 0 : s.q + 1 }; }
  public var tr:String->String;
  override public function result(s:CKS):{w:Int, text:String} { if (legal(s).length == 0) return { w: 1 - s.t, text: null }; if (s.q >= 60) return { w: -1, text: tr('Thirty moves each without taking a piece.') }; return null; }
  override public function score(s:CKS):Float { var sc = 0; for (i in 0...64) { var p = s.b[i]; if (p == 0) continue; var v = king(p) ? 170 : 100 + (side(p) == 0 ? 7 - (i >> 3) : i >> 3) * 3; sc += side(p) == s.t ? v : -v; } return sc; }
  override public function depth(l:String):Int return l == 'easy' ? 2 : l == 'medium' ? 4 : 8;
  override public function noise(l:String):Float return l == 'easy' ? 120 : l == 'medium' ? 20 : 0;
}
class CK extends Duo<CKS, CKM> {
  var path:Array<Int> = []; var gl:CKM; var gt:Float = 0; var gp = 0; var gone:Array<{i:Int, p:Int}> = []; var drag:Array<Float> = null;
  public function new(a:App) { var r = new CKR(); super(a, 'checkers', r, ['Light pieces', 'Dark pieces']); r.tr = function(s) return a.T(s); flips = true; bg0 = 0xFF6D4C35; bg1 = 0xFF33211A; tap = 'card'; }
  override public function fresh() { path = []; drag = null; }
  override function moved(was:CKS, m:CKM) { gl = m; gt = 0; gp = was.b[m.p[0]]; gone = [for (x in m.x) { i: x, p: was.b[x] }]; }
  override public function busy():Bool return gl != null;
  override public function step(dt:Float):Bool { if (gl != null) { var o = Std.int(gt); gt += dt * 4.5; if (Std.int(gt) != o && Std.int(gt) < gl.p.length - 1) a.sound('card'); if (gt >= gl.p.length - 1) { gl = null; gone = []; } super.step(dt); return true; } return super.step(dt); }
  function at(i:Int):Array<Float> { var v = flip() ? 63 - i : i, q = bw / 8; return [bx + ((v & 7) + .5) * q, by + ((v >> 3) + .5) * q]; }
  function man(v:Int, x:Float, y:Float, r:Float, up:Float = 0) {
    var d = CKR.side(v) == 1; a.oval(x + r * .1, y + r * .22 + up * .5, r, r * .92, 0x55000000); y -= up; a.disc(x, y + r * .16, r, d ? 0xFF2A0A2C : 0xFFA7832D); p.begin(); p.arc(x, y, r, r, 0, TAU); p.grad(true, x - r * .3, y - r * .4, r * 1.7, 0, d ? [0xFF9A4A9B, 0xFF4E174F] : [0xFFFFFAE9, 0xFFE3C98A], [0, 1], false);
    a.ring(x, y, r * .72, d ? 0x99C58CC6 : 0x99B9924A, r * .07); a.ring(x, y, r * .5, d ? 0x66C58CC6 : 0x66B9924A, r * .06);
    if (CKR.king(v)) { var s = r * .5; a.poly([x - s, y + s * .6, x - s * 1.05, y - s * .5, x - s * .45, y + s * .05, x, y - s * .85, x + s * .45, y + s * .05, x + s * 1.05, y - s * .5, x + s, y + s * .6], App.GOLD); p.stroke(0xFF7A5A12, r * .06); }
  }
  override public function piece(x:Int, cx:Float, cy:Float, r:Float) man(x == 0 ? 1 : 3, cx, cy, r);
  function cands():Array<CKM> return [for (m in r.legal(s)) { var ok = m.p.length >= path.length; for (k in 0...path.length) if (ok && m.p[k] != path[k]) ok = false; if (ok) m; }];
  override public function board(x:Float, y:Float, w:Float, h:Float) {
    var q = w / 8; a.box(x - 9, y - 7, w + 18, h + 20, 12, 0x66000000); a.shade(x - 9, y - 9, w + 18, h + 18, 12, 0xFF9C6B3F, 0xFF5E3A1E);
    for (i in 0...64) { var d = ((i >> 3) + (i & 7)) % 2 == 1, sx = x + (i & 7) * q, sy = y + (i >> 3) * q; a.box(sx, sy, q + .5, q + .5, 0, d ? 0xFF7A4B2A : 0xFFF0D9AE); }
    var ok = can(), cs = ok ? cands() : []; if (ok) { if (path.length == 0) { for (m in cs) { var c = at(m.p[0]); a.ring(c[0], c[1], q * .46, 0xCCF2C14E, q * .06); } } else for (m in cs) if (m.p.length > path.length) { var c = at(m.p[path.length]); a.disc(c[0], c[1], q * .17, 0xCCF2C14E); } }
    for (g in gone) { var c = at(g.i); p.save(); p.alpha(1 - gt / max(1, gl == null ? 1 : gl.p.length - 1)); man(g.p, c[0], c[1], q * .39); p.restore(); }
    var hide = gl != null ? gl.p[gl.p.length - 1] : -1; for (i in 0...64) { var v = s.b[i]; if (v == 0 || i == hide || (path.length > 0 && i == path[0])) continue; var c = at(i); man(v, c[0], c[1], q * .39); }
    if (gl != null) { var k = clampI(Std.int(gt), 0, gl.p.length - 2), f = clamp(gt - k, 0, 1), c = at(gl.p[k]), d = at(gl.p[k + 1]), e = f * f * (3 - 2 * f); man(gp, c[0] + (d[0] - c[0]) * e, c[1] + (d[1] - c[1]) * e, q * .39, Math.sin(f * PI) * q * .35); }
    if (path.length > 0) { var c = drag != null ? drag : at(path[path.length - 1]); man(s.b[path[0]], c[0], c[1], q * .42, q * .12); }
  }
  function cell(x:Float, y:Float):Int { var c = Math.floor((x - bx) / (bw / 8)), r = Math.floor((y - by) / (bw / 8)); if (c < 0 || r < 0 || c > 7 || r > 7) return -1; var i = r * 8 + c; return flip() ? 63 - i : i; }
  function to(i:Int):Bool { for (m in cands()) if (m.p.length > path.length && m.p[path.length] == i) { path.push(i); var all = cands(), full = [for (z in all) if (z.p.length == path.length) z]; if (full.length == all.length) { path = []; play(full[0]); } else a.sound('card'); return true; } return false; }
  override public function down(x:Float, y:Float) { if (!can()) return; var i = cell(x, y); if (i < 0) { path = []; return; } if (path.length > 0 && to(i)) return; path = []; for (m in r.legal(s)) if (m.p[0] == i) { path = [i]; drag = [x, y]; a.sound('tap', .5); break; } }
  override public function move(x:Float, y:Float) if (drag != null && path.length > 0) { drag = [x, y]; var i = cell(x, y); if (i >= 0 && i != path[path.length - 1] && path.length > 0) { var c = at(i); if (hyp(c[0] - x, c[1] - y) < bw / 8 * .3) { for (m in cands()) if (m.p.length > path.length + 1 && m.p[path.length] == i) { path.push(i); a.sound('card'); break; } } } }
  override public function up(x:Float, y:Float) { if (drag == null) return; drag = null; var i = cell(x, y); if (i >= 0 && path.length > 0 && i != path[path.length - 1]) to(i); }
}

/* ======================= Mancala ======================= */
typedef MCS = { p:Array<Int>, t:Int, last:Int };
class MCR extends Rules<MCS, Int> {
  override public function init(n:Int):MCS return { p: [4, 4, 4, 4, 4, 4, 0, 4, 4, 4, 4, 4, 4, 0], t: 0, last: -1 };
  override public function turn(s:MCS):Int return s.t;
  override public function legal(s:MCS):Array<Int> return [for (i in 0...6) if (s.p[s.t * 7 + i] > 0) s.t * 7 + i];
  override public function apply(s:MCS, k:Int):MCS { var p = s.p.copy(), n = p[k], i = k, mine = s.t == 1 ? 13 : 6, his = 19 - mine; p[k] = 0; while (n > 0) { i = (i + 1) % 14; if (i == his) continue; p[i]++; n--; }
    var t = 1 - s.t; if (i == mine) t = s.t; else if (p[i] == 1 && (s.t == 1 ? i >= 7 && i <= 12 : i <= 5) && p[12 - i] > 0) { p[mine] += p[12 - i] + 1; p[12 - i] = 0; p[i] = 0; }
    var a = 0, b = 0; for (j in 0...6) { a += p[j]; b += p[7 + j]; } if (a == 0 || b == 0) { p[6] += a; p[13] += b; for (j in 0...6) { p[j] = 0; p[7 + j] = 0; } } return { p: p, t: t, last: i }; }
  override public function result(s:MCS):{w:Int, text:String} { for (i in 0...6) if (s.p[i] > 0) return null; return { w: s.p[6] == s.p[13] ? -1 : s.p[6] > s.p[13] ? 0 : 1, text: s.p[6] + ' – ' + s.p[13] }; }
  override public function score(s:MCS):Float { var d = s.p[6] - s.p[13]; return s.t == 1 ? -d : d; }
  override public function depth(l:String):Int return l == 'easy' ? 2 : l == 'medium' ? 5 : 10;
  override public function noise(l:String):Float return l == 'easy' ? 6 : l == 'medium' ? 1 : 0;
}
class MC extends Duo<MCS, Int> {
  var show:Array<Int> = null; var left = 0; var at = 0; var wait:Float = 0; var who = 0; var hop:Float = 0; var upright = false;
  public function new(a:App) { super(a, 'mancala', new MCR(), ['Gold', 'Purple']); flips = true; bg0 = 0xFFD9B98A; bg1 = 0xFF8D6338; delay = .7; }
  override public function size(w:Float, h:Float) { upright = h > w; ratio = upright ? .56 : 2.6; }
  override public function fresh() { show = null; }
  override function moved(was:MCS, k:Int) { show = was.p.copy(); left = show[k]; show[k] = 0; at = k; who = was.t; wait = .22; }
  override public function busy():Bool return show != null;
  override public function step(dt:Float):Bool { if (show != null) { wait -= dt; if (wait <= 0) { if (left > 0) { do at = (at + 1) % 14 while (at == (who == 1 ? 6 : 13)); show[at]++; left--; a.sound('step', .8); wait = left > 0 ? .2 : .45; } else { if (Std.string(show) != Std.string(s.p)) a.sound('good'); show = null; } } super.step(dt); return true; } return super.step(dt); }
  override public function piece(x:Int, cx:Float, cy:Float, r:Float) seed(cx, cy, r, x);
  function seed(x:Float, y:Float, r:Float, c:Int) { a.disc(x + r * .1, y + r * .2, r, 0x55000000); p.begin(); p.arc(x, y, r, r, 0, TAU); p.grad(true, x - r * .35, y - r * .4, r * 1.6, 0, c == 0 ? [0xFFFFEFAE, 0xFFD39A22] : c == 1 ? [0xFFC9A0EE, 0xFF5E2D8E] : c == 2 ? [0xFFF6D9C0, 0xFF9C4F2B] : [0xFFDDF0D2, 0xFF5B7F3C], [0, 1], false); }
  /** middle and half size of a pit, as the one who plays sees it */
  function pit(k:Int):Array<Float> {
    var me = flip() ? 1 : 0, mine = k < 7 ? 0 : 1, j = k % 7, low = mine == me;
    if (upright) { var q = bh / 8; if (j == 6) return [bx + bw / 2, low ? by + bh - q * .55 : by + q * .55, bw * .42, q * .42]; return [low ? bx + bw * .74 : bx + bw * .26, low ? by + q * (1.5 + j) : by + bh - q * (1.5 + j), min(bw * .2, q * .45), min(bw * .2, q * .45)]; }
    var q = bw / 8; if (j == 6) return [low ? bx + bw - q * .55 : bx + q * .55, by + bh / 2, q * .4, bh * .4]; return [low ? bx + q * (1.5 + j) : bx + bw - q * (1.5 + j), low ? by + bh * .74 : by + bh * .26, min(q * .45, bh * .2), min(q * .45, bh * .2)];
  }
  override public function board(x:Float, y:Float, w:Float, h:Float) {
    a.box(x - 4, y + 6, w + 8, h + 6, 40, 0x55000000); a.shade(x - 4, y - 4, w + 8, h + 8, 40, 0xFFB9783F, 0xFF7C4620); p.save(); p.begin(); p.round(x - 4, y - 4, w + 8, h + 8, 40); p.clip(false); for (i in 0...14) { var yy = y + h * i / 14; p.begin(); p.to(x - 4, yy); p.quad(x + w * .5, yy + (i % 3 - 1) * 9, x + w + 4, yy + 5); p.stroke(0x22401C06, 2 + i % 3); } p.restore();
    var v = show != null ? show : s.p, ok = can(), lg = ok ? r.legal(s) : [], r2 = rng(3);
    for (k in 0...14) { var q = pit(k), st = k % 7 == 6, mine = k < 7 ? 0 : 1; p.begin(); p.round(q[0] - q[2], q[1] - q[3], q[2] * 2, q[3] * 2, min(q[2], q[3])); p.grad(false, q[0], q[1] - q[3], q[0], q[1] + q[3], [0xFF4A260F, 0xFF8A5429], [0, 1], false); p.stroke(ok && lg.indexOf(k) >= 0 ? App.GOLD : k == s.last && show == null ? 0xCCFFFFFF : mine == 0 ? 0x66F2C14E : 0x669A6BD0, ok && lg.indexOf(k) >= 0 ? 3.5 : 2);
      var n = v[k], u = min(q[2], q[3]), sr = min(u * (st ? .24 : .25), 11); for (i in 0...(n > 24 ? 24 : n)) { var an = i * 2.4 + k, d = Math.sqrt(i + .3) * sr * (st ? 1.25 : 1.05), sx = Math.cos(an) * d, sy = Math.sin(an) * d; if (st) { if (upright) { sx *= 2.1; sy *= .72; } else { sy *= 2.1; sx *= .72; } } seed(q[0] + clamp(sx, -q[2] + sr * 1.4, q[2] - sr * 1.4), q[1] + clamp(sy, -q[3] + sr * 1.4, q[3] - sr * 1.4), sr, (i * 7 + k) % 4); }
      var tx = upright && !st ? (q[0] > x + w / 2 ? q[0] - q[2] - 15 : q[0] + q[2] + 15) : st && upright ? q[0] + (q[0] > 0 ? q[2] - 20 : 0) : q[0], ty = upright ? q[1] : st ? q[1] - q[3] + 18 : q[1] > y + h / 2 ? q[1] - q[3] - 12 : q[1] + q[3] + 12; a.halo('' + n, tx, ty, st ? 24 : 18, App.WHITE, 0xAA2A1206, 4); }
    if (show != null && left > 0) { var q = pit(at); for (i in 0...(left > 8 ? 8 : left)) seed(q[0] + (i % 3 - 1) * 9, q[1] - 26 - Std.int(i / 3) * 8, 8, i % 4); }
  }
  override public function up(x:Float, y:Float) { if (!can()) return; for (k in r.legal(s)) { var q = pit(k); if (Math.abs(x - q[0]) < q[2] + 8 && Math.abs(y - q[1]) < q[3] + 8) { play(k); return; } } }
}

/* ======================= Nine Men's Morris ======================= */
typedef NMS = { b:Array<Int>, h:Array<Int>, t:Int, q:Int, last:Int };
typedef NMM = { f:Int, t:Int, r:Int };
class NMR extends Rules<NMS, NMM> {
  public static var ADJ = [[1, 9], [0, 2, 4], [1, 14], [4, 10], [1, 3, 5, 7], [4, 13], [7, 11], [4, 6, 8], [7, 12], [0, 10, 21], [3, 9, 11, 18], [6, 10, 15], [8, 13, 17], [5, 12, 14, 20], [2, 13, 23], [11, 16], [15, 17, 19], [12, 16], [10, 19], [16, 18, 20, 22], [13, 19], [9, 22], [19, 21, 23], [14, 22]];
  public static var MILLS = [[0, 1, 2], [3, 4, 5], [6, 7, 8], [9, 10, 11], [12, 13, 14], [15, 16, 17], [18, 19, 20], [21, 22, 23], [0, 9, 21], [3, 10, 18], [6, 11, 15], [1, 4, 7], [16, 19, 22], [8, 12, 17], [5, 13, 20], [2, 14, 23]];
  public static var XY = [[0, 0], [3, 0], [6, 0], [1, 1], [3, 1], [5, 1], [2, 2], [3, 2], [4, 2], [0, 3], [1, 3], [2, 3], [4, 3], [5, 3], [6, 3], [2, 4], [3, 4], [4, 4], [1, 5], [3, 5], [5, 5], [0, 6], [3, 6], [6, 6]];
  static var OF:Array<Array<Array<Int>>> = [for (i in 0...24) [for (m in MILLS) if (m.indexOf(i) >= 0) m]];
  public var tr:String->String;
  override public function init(n:Int):NMS return { b: [for (i in 0...24) 0], h: [9, 9], t: 0, q: 0, last: -1 };
  override public function turn(s:NMS):Int return s.t;
  public static function mill(b:Array<Int>, i:Int):Bool { var v = b[i]; if (v != 0) for (m in OF[i]) if (b[m[0]] == v && b[m[1]] == v && b[m[2]] == v) return true; return false; }
  static function count(b:Array<Int>, v:Int):Int { var n = 0; for (x in b) if (x == v) n++; return n; }
  override public function legal(s:NMS):Array<NMM> {
    var me = s.t + 1, b = s.b, o:Array<NMM> = [], free = [], his = []; for (i in 0...24) if (b[i] == 3 - me) { his.push(i); if (!mill(b, i)) free.push(i); } if (free.length == 0) free = his;
    function add(f:Int, t:Int) { if (f >= 0) b[f] = 0; b[t] = me; var m = mill(b, t); b[t] = 0; if (f >= 0) b[f] = me; if (m && free.length > 0) for (x in free) o.push({ f: f, t: t, r: x }); else o.push({ f: f, t: t, r: -1 }); }
    b = b.copy(); if (s.h[s.t] > 0) { for (i in 0...24) if (b[i] == 0) add(-1, i); } else { var fly = count(b, me) == 3; for (i in 0...24) if (b[i] == me) { var to = fly ? [for (k in 0...24) k] : ADJ[i]; for (j in to) if (b[j] == 0) add(i, j); } } return o;
  }
  override public function apply(s:NMS, m:NMM):NMS { var b = s.b.copy(), h = s.h.copy(); if (m.f >= 0) b[m.f] = 0; else h[s.t]--; b[m.t] = s.t + 1; if (m.r >= 0) b[m.r] = 0; return { b: b, h: h, t: 1 - s.t, q: m.r >= 0 ? 0 : s.q + 1, last: m.t }; }
  override public function result(s:NMS):{w:Int, text:String} { for (k in 0...2) if (s.h[k] == 0 && count(s.b, k + 1) < 3) return { w: 1 - k, text: null }; if (legal(s).length == 0) return { w: 1 - s.t, text: null }; if (s.q >= 80) return { w: -1, text: tr('Forty moves each without a mill.') }; return null; }
  override public function score(s:NMS):Float { var me = s.t + 1, b = s.b, sc = (count(b, me) + s.h[s.t] - count(b, 3 - me) - s.h[1 - s.t]) * 30; for (m in MILLS) { var x = 0, o = 0; for (i in m) { if (b[i] == me) x++; else if (b[i] != 0) o++; } if (o == 0 && x == 2) sc += 6; if (x == 0 && o == 2) sc -= 6; if (x == 3) sc += 4; if (o == 3) sc -= 4; } return sc; }
  override public function order(s:NMS, m:Array<NMM>):Array<NMM> { var x = [for (k in m) if (k.r >= 0) k]; return x.length == 0 ? m : x.concat([for (k in m) if (k.r < 0) k]); }
  override public function depth(l:String):Int return l == 'easy' ? 1 : l == 'medium' ? 2 : 5;
  override public function noise(l:String):Float return l == 'easy' ? 40 : l == 'medium' ? 6 : 0;
}
class NM extends Duo<NMS, NMM> {
  var from = -1; var pend:NMM; var gm:NMM; var gt:Float = 0; var gs = 0;
  public function new(a:App) { var r = new NMR(); super(a, 'morris', r, ['White', 'Black']); r.tr = function(s) return a.T(s); bg0 = 0xFF6E8B5B; bg1 = 0xFF2F4630; tap = 'card'; delay = .6; }
  override public function fresh() { from = -1; pend = null; }
  override function moved(was:NMS, m:NMM) { gm = m; gt = 0; gs = was.t; }
  override public function busy():Bool return gm != null;
  override public function step(dt:Float):Bool { if (gm != null) { gt += dt * 3.2; if (gt >= (gm.r >= 0 ? 1.8 : 1)) { if (gm.r >= 0) a.sound('match'); gm = null; } super.step(dt); return true; } return super.step(dt); }
  override public function piece(x:Int, cx:Float, cy:Float, r:Float) { a.oval(cx + r * .12, cy + r * .25, r, r * .95, 0x55000000); p.begin(); p.arc(cx, cy, r, r, 0, TAU); p.grad(true, cx - r * .35, cy - r * .45, r * 1.7, 0, x == 0 ? [0xFFFFFFFF, 0xFFC9BFAE] : [0xFF6A6472, 0xFF14111A], [0, 1], false); a.ring(cx, cy, r * .62, x == 0 ? 0x66907F66 : 0x66A9A2B5, r * .08); }
  function at(i:Int):Array<Float> { var m = bw * .09, q = (bw - m * 2) / 6; return [bx + m + NMR.XY[i][0] * q, by + m + NMR.XY[i][1] * q]; }
  override public function board(x:Float, y:Float, w:Float, h:Float) {
    a.box(x, y + 6, w, h, 18, 0x55000000); a.shade(x, y, w, h, 18, 0xFFE8D2A4, 0xFFC9A566); a.edge(x + 5, y + 5, w - 10, h - 10, 14, 0x558A5A22, 2); var ink = 0xFF6B4420, lw = w * .011; function ln(i:Int, j:Int) { var c = at(i), d = at(j); a.seg(c[0], c[1], d[0], d[1], ink, lw); }
    for (i in 0...24) for (j in NMR.ADJ[i]) if (j > i) ln(i, j); var R = w * .052, b = s.b.copy(), ok = can(), L = ok ? r.legal(s) : []; if (pend != null) { if (pend.f >= 0) b[pend.f] = 0; b[pend.t] = s.t + 1; } var hide = gm != null ? gm.t : -1;
    for (i in 0...24) { var c = at(i), mark = 0; a.disc(c[0], c[1], w * .016, ink);
      for (m in L) { if (pend != null) { if (m.f == pend.f && m.t == pend.t && m.r == i) mark = 2; } else if (from >= 0 ? m.f == from && m.t == i : s.h[s.t] > 0 ? false : m.f == i) mark = 1; }
      if (b[i] != 0 && i != hide) { var z = gm != null && gm.r == i ? 0 : 1; piece(b[i] - 1, c[0], c[1], i == from ? R * 1.15 : R); } if (mark == 1) a.ring(c[0], c[1], b[i] != 0 ? R * 1.18 : R * .55, App.GOLD, w * .01); if (mark == 2) a.ring(c[0], c[1], R * 1.25, App.RED, w * .014); if (i == s.last && gm == null && mark == 0) a.ring(c[0], c[1], R * 1.1, 0x99FFFFFF, 2); }
    if (gm != null) { var d = at(gm.t), c = gm.f >= 0 ? at(gm.f) : [gs == 0 ? x + w * .2 : x + w * .8, y - 40.0], f = min(1, gt), e = f * f * (3 - 2 * f); if (gm.r >= 0) { var k = at(gm.r), o = clamp((gt - 1) / .8, 0, 1); p.save(); p.alpha(1 - o); piece(1 - gs, k[0], k[1] - o * 30, R); p.restore(); } piece(gs, c[0] + (d[0] - c[0]) * e, c[1] + (d[1] - c[1]) * e - Math.sin(f * PI) * 14, R); }
    for (k in 0...2) if (s.h[k] > 0) for (i in 0...s.h[k]) { var c = k == 0 ? at(10) : at(13); piece(k, w * .5 + x + (k == 0 ? -1 : 1) * (w * .035 + i * w * .0125), y + h * .5 + (k == 0 ? -w * .03 : w * .03), w * .026); }
  }
  override public function down(x:Float, y:Float) {
    if (!can()) return; var i = -1, bd = bw * .085; for (k in 0...24) { var c = at(k), d = hyp(c[0] - x, c[1] - y); if (d < bd) { bd = d; i = k; } } if (i < 0) return; var L = r.legal(s);
    function aim(f:Int):Bool { var ms = [for (m in L) if (m.f == f && m.t == i) m]; if (ms.length == 0) return false; if (ms[0].r < 0) play(ms[0]); else { pend = { f: f, t: i, r: -1 }; msg = a.T('A mill! Tap a piece of the other player to take it.'); a.sound('good'); } return true; }
    if (pend != null) { for (m in L) if (m.f == pend.f && m.t == pend.t && m.r == i) { pend = null; play(m); return; } return; } if (s.h[s.t] > 0) { aim(-1); return; } if (from >= 0 && aim(from)) return; from = -1; for (m in L) if (m.f == i) { from = i; a.sound('tap', .5); break; }
  }
  override public function up(x:Float, y:Float) { if (from >= 0 && pend == null) { var c = at(from); if (hyp(c[0] - x, c[1] - y) > bw * .1) down(x, y); } }
}

/* ======================= Fish & Dove ======================= */
typedef TTS = { b:Array<Int>, t:Int };
class TTR extends Rules<TTS, Int> {
  public static var L = [[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6], [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6]];
  override public function init(n:Int):TTS return { b: [for (i in 0...9) 0], t: (n + 1) % 2 }; override public function turn(s:TTS):Int return s.t;
  override public function legal(s:TTS):Array<Int> return [for (i in 0...9) if (s.b[i] == 0) i];
  override public function apply(s:TTS, m:Int):TTS { var b = s.b.copy(); b[m] = s.t + 1; return { b: b, t: 1 - s.t }; }
  public static function line(b:Array<Int>):Array<Int> { for (l in L) if (b[l[0]] != 0 && b[l[0]] == b[l[1]] && b[l[1]] == b[l[2]]) return l; return null; }
  override public function result(s:TTS):{w:Int, text:String} { var l = line(s.b); if (l != null) return { w: s.b[l[0]] - 1, text: null }; return s.b.indexOf(0) < 0 ? { w: -1, text: null } : null; }
  override public function depth(l:String):Int return l == 'hard' ? 9 : l == 'medium' ? 2 : 1;
  override public function ai(s:TTS, l:String):Int return l == 'easy' && rnd() < .7 || l == 'medium' && rnd() < .2 ? pick(legal(s)) : super.ai(s, l);
}
class TT extends Duo<TTS, Int> {
  var pop:Float = 1; var last = -1;
  public function new(a:App) { super(a, 'ttt', new TTR(), ['Fish', 'Dove']); bg0 = 0xFF9ED4E6; bg1 = 0xFF5B8FB5; }
  override function wrap():Dynamic { var w = r.result(s); return { b: s.b, turn: s.t + 1, starter: n % 2 == 1 ? 2 : 1, over: w != null, score: { me: tally[0], draw: tally[2], them: tally[1] }, n: n }; }
  override function take(w:Dynamic) { if (w == null || w.b == null) return; var b:Array<Int> = w.b, t:Int = w.turn; s = { b: b, t: t - 1 }; if (w.n != null) n = w.n; else { var m = 0; for (x in b) if (x != 0) m++; if (m == 0 && over) { over = false; a.card = null; } } if (w.score != null) tally = [w.score.me, w.score.them, w.score.draw]; }
  override function news(d:Dynamic, same:Bool) { if (d != null && d.state != null && d.state.n == null) d.state.n = n; super.news(d, same); }
  override function rematch() { super.rematch(); if (mode == 'net') ss = [0, 1]; }
  override function moved(was:TTS, m:Int) { pop = 0; last = m; }
  override public function step(dt:Float):Bool { if (pop < 1) { pop = min(1, pop + dt * 4); super.step(dt); return true; } return super.step(dt); }
  override public function piece(x:Int, cx:Float, cy:Float, r:Float) {
    if (x == 0) { p.begin(); p.to(cx - r, cy); p.quad(cx - r * .1, cy - r * .95, cx + r * .55, cy); p.quad(cx - r * .1, cy + r * .95, cx - r, cy); p.close(); p.grad(false, cx, cy - r * .5, cx, cy + r * .5, [0xFFFFB347, 0xFFE0662B], [0, 1], false); p.stroke(0xFF8E3A12, r * .07); a.poly([cx + r * .42, cy, cx + r, cy - r * .5, cx + r * .82, cy, cx + r, cy + r * .5], 0xFFE0662B); p.stroke(0xFF8E3A12, r * .07); a.disc(cx - r * .55, cy - r * .1, r * .11, 0xFF3A1606); p.begin(); p.arc(cx - r * .35, cy, r * .36, r * .36, -1, 1); p.stroke(0x998E3A12, r * .07); }
    else { p.begin(); p.to(cx - r * .95, cy + r * .5); p.quad(cx - r * .1, cy + r * .95, cx + r * .45, cy + r * .2); p.quad(cx + r * .6, cy - r * .1, cx + r * .62, cy - r * .2); p.quad(cx + r * .66, cy - r * .62, cx + r * .32, cy - r * .55); p.quad(cx + r * .1, cy - r * .5, cx, cy - r * .1); p.quad(cx - r * .3, cy + r * .2, cx - r * .95, cy + r * .5); p.close(); p.fill(0xFFFFFFFF, false); p.stroke(0xFF5C6F86, r * .07); p.begin(); p.to(cx + r * .05, cy + r * .1); p.quad(cx - r * .2, cy - r * .9, cx - r * .85, cy - r * .85); p.quad(cx - r * .9, cy - r * .1, cx - r * .25, cy + r * .4); p.close(); p.fill(0xFFF0F6FD, false); p.stroke(0xFF5C6F86, r * .07); a.poly([cx + r * .6, cy - r * .42, cx + r * .9, cy - r * .3, cx + r * .6, cy - r * .22], 0xFFE8A03A); a.disc(cx + r * .42, cy - r * .36, r * .07, 0xFF22303F); p.begin(); p.to(cx + r * .88, cy - r * .3); p.quad(cx + r * 1.05, cy - r * .05, cx + r * .95, cy + r * .15); p.stroke(0xFF4C7A3A, r * .08); a.oval(cx + r, cy, r * .13, r * .07, 0xFF5E9A48); }
  }
  override public function board(x:Float, y:Float, w:Float, h:Float) { var q = w / 3, l = TTR.line(s.b); for (i in 0...9) { var cx = x + (i % 3 + .5) * q, cy = y + (Std.int(i / 3) + .5) * q, g = l != null && l.indexOf(i) >= 0; a.box(cx - q * .46, cy - q * .44, q * .92, q * .92, 18, 0x33102A40); a.shade(cx - q * .46, cy - q * .46, q * .92, q * .92, 18, g ? 0xFFFFF0B0 : 0xFFF7FBFF, g ? 0xFFF2C14E : 0xFFD5E7F4); if (s.b[i] != 0) { var z = i == last ? 1 - Math.pow(1 - pop, 3) + Math.sin(pop * PI) * .15 : 1; piece(s.b[i] - 1, cx, cy, q * .3 * max(.05, z)); } } }
  override public function up(x:Float, y:Float) { var c = Math.floor((x - bx) / (bw / 3)), r = Math.floor((y - by) / (bw / 3)); if (c >= 0 && r >= 0 && c < 3 && r < 3 && s.b[r * 3 + c] == 0) play(r * 3 + c); }
}
