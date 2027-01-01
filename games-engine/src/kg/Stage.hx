package kg;
import kg.U.*;
import kg.Act.Arcade;
typedef Cell = {name:String, sub:String, stars:Int, lock:Bool, pic:Float->Float->Float->Float->Void, f:Void->Void, ?head:String, ?mark:String};
/** a game of many places: a page to scroll with a picture for every place, then the place itself */
class Stage extends Arcade {
  public var home = true; var sy:Float = 0; var smax:Float = 0; var vy:Float = 0; var lastY:Float = 0; var grab = false; var top0 = ''; public var hx:Array<{t:String, f:Void->Void}> = [];
  public function cells():Array<Cell> return []; public function lead():String return ''; public function title():String return a.T(a.def.name);
  public function goHome() { home = true; run = false; over = false; a.shut(); p.still(); a.touch(); }
  override public function back():Bool { if (home) return false; goHome(); return true; }
  override public function step(dt:Float):Bool { if (!home) return play(dt); if (Math.abs(vy) > 4 && !grab) { sy = clamp(sy - vy * dt, 0, smax); vy *= Math.exp(-4 * dt); return true; } return false; }
  public function play(dt:Float):Bool return true;
  public function stars(n:Int, x:Float, y:Float, s:Float) for (i in 0...3) a.txt('★', x + (i - 1) * s * 1.02 * (a.rtl ? -1 : 1), y, s, i < n ? 0xFFF2A51E : 0xFFD9D2E4, true);
  public function starCard(n:Int):{h:Float, d:Float->Float->Float->Void} return { h: 40, d: function(x, y, w) stars(n, x + w / 2, y + 20, 34) };
  public function drawHome(w:Float, h:Float) {
    a.box(0, 0, w, h, 0, 0xFFF4EEFF); p.begin(); p.round(0, 0, w, h, 0); p.grad(false, 0, 0, 0, h, [0xFFF7F1FF, 0xFFFFF6E3], [0, 1], false);
    var cw = min(w - 24, 980), x0 = (w - cw) / 2, y = a.top + 16 - sy, n = cw < 420 ? 2 : cw < 700 ? 3 : 4, g = 12.0, c = (cw - g * (n - 1)) / n, ph = c * .5625, ch = ph + 56; var bt = a.rtl ? x0 + 56 : x0, tw = cw - 112;
    y += p.para(title(), x0 + 56, y + 4, tw, 22, App.PURPLE, true, 0, true) + 10; y += p.para(lead(), x0 + 10, y, cw - 20, 15, 0xFF4A3F5C, false, 0, true) + 12; for (b in hx) { a.btn(b.t, w / 2 - min(cw, 340) / 2, y, min(cw, 340), 44, b.f, false); y += 56; }
    var col = 0; for (q in cells()) { if (q.head != null) { if (col > 0) { col = 0; y += ch + g; } y += 8; a.txt(q.head, a.rtl ? x0 + cw : x0, y + 12, 18, App.PURPLE, true, a.rtl ? 1 : -1); y += 32; } var x = x0 + (a.rtl ? n - 1 - col : col) * (c + g); if (y < h && y + ch > 0) { var on = a.pressed(x, y, c, ch); a.box(x, y + 3, c, ch, 14, 0x22000000); a.box(x, y, c, ch, 14, on ? 0xFFFFF0C8 : App.WHITE); p.save(); p.begin(); p.round(x, y, c, ph, 14); p.clip(false); if (q.lock) p.alpha(.45); q.pic(x, y, c, ph); p.restore(); a.edge(x, y, c, ch, 14, 0xFFD9C8F2, 1.5); a.txt(q.name, x + c / 2, y + ph + 14, 15, App.INK, true, 0, c - 10); if (q.lock) a.txt('🔒', x + c / 2, y + ph + 40, 15, App.INK); else stars(q.stars, x + c / 2, y + ph + 41, 15); if (q.sub != '') a.txt(q.sub, x + c / 2, y + ph + 28, 10.5, 0xFF7A6C90, false, 0, c - 8); if (q.mark != null && !q.lock) a.txt(q.mark, a.rtl ? x + 18 : x + c - 18, y + ph + 41, 13, 0xFF7A6C90); if (!q.lock) a.spot(x, y, c, ch, q.f); } if (++col == n) { col = 0; y += ch + g; } }
    if (col > 0) y += ch + g; smax = max(0, y + sy + a.bottom + 12 - h); sy = clamp(sy, 0, smax); if (smax > 0) a.box(a.rtl ? 3 : w - 6, a.top + 8 + (h - a.top - 60) * sy / smax, 3, 44, 1.5, 0x557B4FBF);
  }
  override public function draw(w:Float, h:Float) if (home) drawHome(w, h) else view(w, h); public function view(w:Float, h:Float) {}
  override public function grabs():Bool return home;
  override public function down(x:Float, y:Float) if (home) { grab = true; lastY = y; vy = 0; } else press(x, y); override public function move(x:Float, y:Float) if (home) { if (!grab) { grab = true; lastY = y; } var d = y - lastY; sy = clamp(sy - d, 0, smax); vy = vy * .6 + d * 60 * .4; lastY = y; } else drag(x, y); override public function up(x:Float, y:Float) if (home) grab = false; else release(x, y);
  public function press(x:Float, y:Float) {} public function drag(x:Float, y:Float) {} public function release(x:Float, y:Float) {}
  override public function key(k:String):Bool { if (!home) return false; if (k == 'wheeldown' || k == 'ArrowDown') sy = clamp(sy + 60, 0, smax); else if (k == 'wheelup' || k == 'ArrowUp') sy = clamp(sy - 60, 0, smax); else return false; return true; }
  public function prize(c:Int, all:Int, c3:Int):Bool { var m = c3 >= all ? 3 : c >= all ? 2 : c >= 3 ? 1 : 0; if (m <= a.trophy(a.def.id)) return false; p.set('trophy.' + a.def.id, '' + m); return true; }
}
