package kg;
import kg.U.*;
typedef Def = { id:String, icon:String, name:String, blurb:String, levels:Array<String>, make:App->Game, ?langs:Array<String>, ?how:String, ?page:Bool };
typedef Spot = { x:Float, y:Float, w:Float, h:Float, f:Void->Void };
typedef Card = { title:String, text:String, icon:String, btns:Array<{t:String, f:Void->Void, main:Bool}>, ?extra:{h:Float, d:Float->Float->Float->Void}, ?shut:Void->Void };

/** The games' house: levels, trophies, the one corner button, cards and words. Everything is drawn by the app itself. */
class App {
  // the colours of Bible Corner
  public static inline var NIGHT = 0xFF1B1430; public static inline var PURPLE = 0xFF3B2468; public static inline var GOLD = 0xFFF2C14E; public static inline var CREAM = 0xFFFFF8E7;
  public static inline var INK = 0xFF2A1F3D; public static inline var WHITE = 0xFFFFFFFF; public static inline var GREEN = 0xFF2E8B57; public static inline var RED = 0xFFC0392B; public static inline var BLUE = 0xFF2C6FA8;
  public var p:Pen; public var w:Float = 400; public var h:Float = 700; public var top:Float = 0; public var bottom:Float = 0;
  public var def:Def; public var game:Game; public var level = 'easy'; public var rtl = false; public var lg = 'en';
  public var spots:Array<Spot> = []; public var card:Card; var cardT:Float = 0; var cardY:Float = 0; var cardMax:Float = 0;
  var said = ''; public var sayT:Float = 0; public var now:Float = 0; var drawn = 0; var dirty = true; public var sayY:Float = 10;
  var px:Float = -1; var py:Float = -1; var sx:Float = 0; var sy:Float = 0; var held = false; var inCard = false; var moved = false; var onSpot:Spot = null;
  var timers:Array<{t:Float, f:Void->Void, g:Game}> = []; public var daily = false;
  public var mute = false; var waiting:Array<Void->Void> = [];

  public function new(p:Pen) { this.p = p; lg = p.lang(); rtl = lg == 'ar' || lg == 'ur' || lg == 'fa'; var l = p.get('level'); if (l != null && l != '') level = l; mute = p.get('mute') == '1'; }

  /* ---------- words ---------- */
  /** 'Acts 13–14' with the name of the book in the language */
  public function ref(s:String):String { if (lg == 'en' || s == null) return s; var r = ~/^((?:[1-3] )?[A-Za-z ]+?) (\d[\d:,;–-]*)$/; return r.match(s) ? T(r.matched(1)) + ' ' + r.matched(2) : T(s); }
  public function T(s:String, ?a:Array<Dynamic>):String { if (s == null) return ''; var t = lg == 'en' ? s : p.tr(s); return a == null ? t : fill(t, a); }
  public function sound(n:String, v:Float = 1) if (!mute) p.play(n, v);
  public function loop(n:String, v:Float) p.loop(n, mute ? 0 : v);
  var dataOf:Map<String, Dynamic> = new Map();
  public function json(name:String):Dynamic { if (!dataOf.exists(name)) { var s = p.data(name); dataOf[name] = s == null || s == '' ? null : haxe.Json.parse(s); } return dataOf[name]; }

  /* ---------- kept on this device ---------- */
  public function best(g:String, l:String, score:Float, low:Bool = false):{best:Float, fresh:Bool} {
    var k = 'best.' + g + '.' + l, o = p.get(k), old = o == null || o == '' ? Math.NaN : Std.parseFloat(o), b = Math.isNaN(old) || (low ? score < old : score > old);
    if (b) p.set(k, Std.string(score)); return { best: b ? score : old, fresh: b && !Math.isNaN(old) };
  }
  public function bestOf(g:String, l:String):Float { var o = p.get('best.' + g + '.' + l); return o == null || o == '' ? Math.NaN : Std.parseFloat(o); }
  public function award():Bool { var m = level == 'easy' ? 1 : level == 'medium' ? 2 : 3, o = Std.parseInt(nz(p.get('trophy.' + def.id))), old = o == null ? 0 : o; if (m > old) { p.set('trophy.' + def.id, '' + m); return true; } return false; }
  public static function nz(s:String):String return s == null || s == '' ? '0' : s;
  public function trophy(g:String):Int { var o = Std.parseInt(nz(p.get('trophy.' + g))); return o == null ? 0 : o; }
  public function keep(k:String, v:Dynamic) p.set('g.' + k, v == null ? '' : haxe.Json.stringify(v));
  public function kept(k:String):Dynamic { var s = p.get('g.' + k); if (StringTools.endsWith(k, '_save')) loading = 'g.' + k; if (s == null || s == '') return null; try return haxe.Json.parse(s) catch (e:Dynamic) return null; }

  /* ---------- opening a game ---------- */
  public function open(id:String, ?lv:String):Bool {
    def = Games.find(id); if (def == null) return false;
    if (lv != null && lv != '') level = lv;
    if (def.levels.length > 0 && def.levels.indexOf(level) < 0) level = def.levels[0];
    if (def.page == true) level = lv == null ? '' : lv; else p.playing(true); joining = p.call('join', ''); if (joining == null) joining = ''; start(); return true;
  }
  /** the code of a friend's invitation that was tapped */
  public var joining = '';
  public function start() {
    if (game != null) game.leave(); p.still(); timers = []; card = null; said = ''; spots = []; px = -1; held = false;
    sayY = 10; try { game = def.make(this); game.id = def.id; game.size(w, h); game.start(); } catch (e:haxe.Exception) { fail(e); }
    touch();
  }
  /** 4.85: what was kept and stops the game at once is forgotten, so that it can always be opened again */
  var loading = ''; public function risk(k:String) loading = k;
  function fail(e:haxe.Exception) { trace('game ' + def.id + ': ' + e.details()); if (loading != '') { p.set(loading, ''); loading = ''; } game = new Game(this); show('⚠️', def.name, T('Something went wrong loading this game. Press New game to try again.'), [{ t: '🔄 ' + T('New game'), f: start, main: true }, { t: T('All games'), f: quit, main: false }]); }
  public function setLevel(l:String) { level = l; p.set('level', l); start(); }
  public function quit() { if (game != null) game.leave(); game = null; p.still(); p.playing(false); p.exit(); }
  public function back():Bool {
    if (card != null && card.shut != null) { var f = card.shut; card = null; f(); touch(); return true; }
    if (game != null && game.back()) { touch(); return true; }
    if (card == null && game != null && !game.over && game.t > 20) { show('🎮', T(def.name), T('Leave this game?'), [{ t: T('Keep playing'), f: shut, main: true }, { t: T('All games'), f: quit, main: false }], shut); return true; }
    quit(); return true;
  }
  public function shut() { card = null; touch(); }
  public function touch() { dirty = true; drawn = 0; }
  public function after(s:Float, f:Void->Void) { timers.push({ t: now + s, f: f, g: game }); }
  public function size(W:Float, H:Float, t:Float, b:Float) { w = W; h = H; top = t; bottom = b; if (game != null) game.size(w, h); touch(); }

  /* ---------- time ---------- */
  /** true: draw again */
  public function tick(dt:Float):Bool {
    if (joining != '' && card != null) for (b in card.btns) if (joining != '' && StringTools.startsWith(b.t, '🌐')) { b.f(); break; }
    if (loading != '' && game != null && game.t > 4) loading = '';
    now += dt; if (dt > .1) dt = .1; var go = dirty; dirty = false;
    var i = 0; while (i < timers.length) { if (timers[i].t <= now) { var x = timers.splice(i, 1)[0]; if (x.g == game) guard(x.f); go = true; } else i++; }
    if (sayT > 0) { sayT -= dt; if (sayT <= .4) go = true; }
    if (card != null && cardT < 1) { cardT = min(1, cardT + dt * 5); go = true; }
    if (game != null) guard(function() game.idle(dt));
    if (game != null && card == null) { game.t += dt; guard(function() if (game.step(dt)) go = true); }
    if (sparks.length > 0) { go = true; for (s in sparks) { s.t += dt; s.x += s.vx * dt; s.y += s.vy * dt; s.vy += 420 * dt; } sparks = sparks.filter(function(s) return s.t < 2.2); }
    return go || timers.length > 0 && false;
  }
  public function guard(f:Void->Void) { try f() catch (e:haxe.Exception) fail(e); }
  var sparks:Array<{x:Float, y:Float, vx:Float, vy:Float, c:Int, t:Float, r:Float}> = [];
  public function confetti() { for (i in 0...70) { var a = -PI / 2 + (Math.random() - .5) * 1.7, v = 260 + Math.random() * 360; sparks.push({ x: w / 2, y: h * .45, vx: Math.cos(a) * v, vy: Math.sin(a) * v, c: [GOLD, 0xFF7B4FBF, 0xFF4FB3BF, 0xFFE8743B, 0xFF6BBF59][i % 5], t: 0, r: 3 + Math.random() * 4 }); } }

  /* ---------- drawing ---------- */
  public function draw() {
    spots = []; p.save();
    if (game != null) guard(function() { p.save(); game.draw(w, h); p.restore(); });
    else box(0, 0, w, h, 0, NIGHT);
    if (game != null && card == null && def.page != true) corner();
    if (sayT > 0) { var a = min(1, sayT / .4), ww = min(w - 90, 520), hh = p.para(said, 0, 0, ww - 28, 15, WHITE, true, 0, false); p.save(); p.alpha(a); var y = top + sayY; box(w / 2 - ww / 2, y, ww, hh + 18, 14, 0xE62A1F3D); p.para(said, w / 2 - ww / 2 + 14, y + 9, ww - 28, 15, WHITE, true, 0, true); p.restore(); }
    if (card != null) drawCard();
    for (s in sparks) { p.save(); p.move(s.x, s.y); p.turn(s.t * 6 + s.r); p.alpha(min(1, 2.2 - s.t)); box(-s.r, -s.r * .6, s.r * 2, s.r * 1.2, 1, s.c); p.restore(); }
    p.restore();
  }
  public function box(x:Float, y:Float, ww:Float, hh:Float, r:Float, c:Int) { p.begin(); p.round(x, y, ww, hh, r); p.fill(c, false); }
  public function edge(x:Float, y:Float, ww:Float, hh:Float, r:Float, c:Int, lw:Float) { p.begin(); p.round(x, y, ww, hh, r); p.stroke(c, lw); }
  public function disc(x:Float, y:Float, r:Float, c:Int) { p.begin(); p.arc(x, y, r, r, 0, TAU); p.fill(c, false); }
  public function oval(x:Float, y:Float, rx:Float, ry:Float, c:Int) { p.begin(); p.arc(x, y, rx, ry, 0, TAU); p.fill(c, false); }
  public function ring(x:Float, y:Float, r:Float, c:Int, lw:Float) { p.begin(); p.arc(x, y, r, r, 0, TAU); p.stroke(c, lw); }
  public function seg(x0:Float, y0:Float, x1:Float, y1:Float, c:Int, lw:Float) { p.begin(); p.to(x0, y0); p.line(x1, y1); p.stroke(c, lw); }
  public function poly(a:Array<Float>, c:Int) { p.begin(); p.to(a[0], a[1]); var i = 2; while (i < a.length) { p.line(a[i], a[i + 1]); i += 2; } p.close(); p.fill(c, false); }
  public function shade(x:Float, y:Float, ww:Float, hh:Float, r:Float, c0:Int, c1:Int) { p.begin(); p.round(x, y, ww, hh, r); p.grad(false, x, y, x, y + hh, [c0, c1], [0, 1], false); }
  /** one line, made smaller if it is too long; al -1 left, 0 middle, 1 right; y is the middle of the letters */
  public function txt(s:String, x:Float, y:Float, sz:Float, c:Int, bold:Bool = false, al:Int = 0, maxW:Float = 0) { if (maxW > 0) { var ww = p.width(s, sz, bold); if (ww > maxW) sz = sz * maxW / ww; } p.text(s, x, y, sz, c, bold, al, 0, 0); }
  public function halo(s:String, x:Float, y:Float, sz:Float, c:Int, hc:Int, hw:Float, al:Int = 0) p.text(s, x, y, sz, c, true, al, hc, hw);
  public function spot(x:Float, y:Float, ww:Float, hh:Float, f:Void->Void) spots.push({ x: x, y: y, w: ww, h: hh, f: f });
  public function pressed(x:Float, y:Float, ww:Float, hh:Float):Bool return held && px >= x && py >= y && px < x + ww && py < y + hh && onSpot != null && onSpot.x == x && onSpot.y == y;
  public function btn(s:String, x:Float, y:Float, ww:Float, hh:Float, f:Void->Void, main:Bool = true, on:Bool = true) {
    var d = pressed(x, y, ww, hh) ? 1.5 : 0.0; if (!on) { p.save(); p.alpha(.45); }
    if (main) { box(x, y + 2.5, ww, hh, min(14, hh / 2), 0x40000000); shade(x, y + d, ww, hh, min(14, hh / 2), 0xFFFFD768, 0xFFEBB03A); txt(s, x + ww / 2, y + hh / 2 + d, min(17, hh * .4), INK, true, 0, ww - 16); }
    else { box(x, y + d, ww, hh, min(14, hh / 2), 0xFFF1EAFB); edge(x, y + d, ww, hh, min(14, hh / 2), 0xFFCDBDE8, 1.4); txt(s, x + ww / 2, y + hh / 2 + d, min(16, hh * .4), PURPLE, true, 0, ww - 16); }
    if (!on) p.restore(); else spot(x, y, ww, hh, f);
  }
  /** while playing: one small button in the corner, and nothing else */
  function corner() {
    var x = rtl ? 10.0 : w - 50, y = top + 8; p.save(); p.alpha(.82); disc(x + 20, y + 20, 19, 0xB32A1F3D); for (i in -1...2) disc(x + 20 + i * 8, y + 20, 2.6, WHITE); p.restore(); spots.push({ x: x - 4, y: y - 6, w: 48, h: 50, f: menu });
  }
  public function cornerRoom():Float return 56;
  static var LV = ['easy' => 'Easy', 'medium' => 'Medium', 'hard' => 'Hard', 'ultra' => 'Ultra Hard'];
  public function levelName(l:String):String return T(LV[l]);
  function menu() {
    var b:Array<{t:String, f:Void->Void, main:Bool}> = [{ t: T('Keep playing'), f: shut, main: true }, { t: '🔄 ' + T('New game'), f: start, main: false }];
    for (m in game.menu()) b.push({ t: m.t, f: m.f, main: false });
    for (l in def.levels) if (l != level) { var k = l; b.push({ t: ['easy' => '🥉 ', 'medium' => '🥈 ', 'hard' => '🥇 ', 'ultra' => '🏆 '][l] + levelName(l), f: function() setLevel(k), main: false }); }
    b.push({ t: (mute ? '🔇 ' : '🔊 ') + T('Sounds'), f: function() { mute = !mute; p.set('mute', mute ? '1' : ''); if (mute) p.still(); menu(); }, main: false });
    b.push({ t: '🎮 ' + T('All games'), f: quit, main: false });
    var s = game.info(), hp = game.help(); show(def.icon, T(def.name) + (def.levels.length > 0 ? ' · ' + levelName(level) : ''), (s == '' ? '' : s + '\n') + hp, b, shut);
  }
  public function show(icon:String, title:String, text:String, btns:Array<{t:String, f:Void->Void, main:Bool}>, ?shut:Void->Void, ?extra:{h:Float, d:Float->Float->Float->Void}) { card = { icon: icon, title: title, text: text, btns: btns, shut: shut, extra: extra }; cardT = 0; cardY = 0; touch(); }
  public function say(s:String, sec:Float = 3) { said = s; sayT = sec; touch(); }
  function drawCard() {
    var c = card, ww = min(w - 28, 460), pad = 20.0, iw = ww - pad * 2; spots = []; box(0, 0, w, h, 0, al(0xFF0E0820, .6 * cardT));
    var hi = c.icon == '' ? 0.0 : 50.0, ht = p.para(c.title, 0, 0, iw, 21, INK, true, 0, false), hx = c.text == '' ? 0.0 : p.para(c.text, 0, 0, iw, 16, INK, false, 0, false) + 12, he = c.extra == null ? 0.0 : c.extra.h + 12;
    var two = c.btns.length > 4, rows = two ? Math.ceil((c.btns.length - 1) / 2) + 1 : c.btns.length, hb = rows * 54.0, all = pad + hi + ht + 10 + hx + he + hb + 8, room = h - top - bottom - 24, hh = min(all, room); cardMax = all - hh; cardY = clamp(cardY, 0, cardMax);
    var x = (w - ww) / 2, y = top + 12 + (room - hh) / 2 + (1 - cardT) * 30; box(x, y + 6, ww, hh, 22, 0x55000000); box(x, y, ww, hh, 22, CREAM); edge(x, y, ww, hh, 22, GOLD, 2);
    p.save(); p.begin(); p.round(x, y, ww, hh, 22); p.clip(false); var yy = y + pad - cardY; if (hi > 0) { txt(c.icon, w / 2, yy + 18, 36, INK); yy += hi; }
    p.para(c.title, x + pad, yy, iw, 21, INK, true, 0, true); yy += ht + 10; if (hx > 0) { p.para(c.text, x + pad, yy, iw, 16, 0xFF4A3F5C, false, 0, true); yy += hx; } if (c.extra != null) { c.extra.d(x + pad, yy, iw); yy += he; }
    for (i in 0...c.btns.length) { var b = c.btns[i], half = two && i > 0, k = i - 1, bw = half ? (iw - 10) / 2 : iw, bx = x + pad + (half && (k % 2 == 1) != rtl ? bw + 10 : 0), by = half ? yy + 54 + Std.int(k / 2) * 54 : yy + i * 54.0; btn(b.t, bx, by, bw, 46, b.f, b.main); }
    p.restore();
    for (s in spots) { var a = s.y, b = s.y + s.h; s.y = max(a, y); s.h = min(b, y + hh) - s.y; }
    if (c.shut != null) spots.unshift({ x: -1, y: -1, w: 0, h: 0, f: function() {} });
  }
  /** the end of a round */
  static var PRAISE = ['Wonderful!', 'Well done!', 'Brilliant!', 'Great job!', 'Super!', 'Amazing!', 'Glory to God!'];
  public function won(text:String, trophyToo:Bool = true, ?extra:{h:Float, d:Float->Float->Float->Void}) {
    if (game != null) game.over = true; p.still(); sound('success'); var nw = trophyToo && award(); confetti();
    var m = ['easy' => '🥉', 'medium' => '🥈', 'hard' => '🥇', 'ultra' => '🏆'][level];
    after(.9, function() show(trophyToo ? m : '⭐', T(pick(PRAISE)), text + (nw ? '\n' + T('You earned a new trophy!') : ''), [{ t: T('Play again'), f: start, main: true }, { t: '🎮 ' + T('All games'), f: quit, main: false }], null, extra));
  }
  public function lost(text:String, icon:String = '🕊️', title:String = 'Good try!') { if (game != null) game.over = true; p.still(); sound('sad'); after(.9, function() show(icon, T(title), text, [{ t: T('Try again'), f: start, main: true }, { t: '🎮 ' + T('All games'), f: quit, main: false }])); }
  public function ask(title:String, opts:Array<{t:String, f:Void->Void}>, text:String = '', icon:String = '') { var b = []; for (i in 0...opts.length) { var o = opts[i]; b.push({ t: o.t, f: function() { card = null; touch(); o.f(); }, main: i == 0 }); } show(icon == '' ? def.icon : icon, title, text, b, quit); }

  /* ---------- touches ---------- */
  public function down(x:Float, y:Float) {
    px = sx = x; py = sy = y; held = true; moved = false; onSpot = null; inCard = card != null; touch();
    var i = spots.length - 1; while (i >= 0) { var s = spots[i]; if (x >= s.x && y >= s.y && x < s.x + s.w && y < s.y + s.h) { onSpot = s; break; } i--; }
    if (onSpot == null && card == null && game != null) guard(function() game.down(x, y));
  }
  public function move(x:Float, y:Float) {
    if (!held) return; if (hyp(x - sx, y - sy) > 12) moved = true;
    if (inCard) { if (moved && cardMax > 0) { cardY = clamp(cardY - (y - py), 0, cardMax); onSpot = null; } }
    else if (onSpot != null) { if (moved && game != null) { var ox = sx, oy = sy; if (hyp(x - sx, y - sy) > (game.grabs() ? 10 : 22)) { onSpot = null; if (game.grabs()) guard(function() game.down(x, y)); } } }
    else if (card == null && game != null) guard(function() game.move(x, y));
    px = x; py = y; touch();
  }
  public function up(x:Float, y:Float) {
    if (!held) return; held = false; touch(); var s = onSpot; onSpot = null;
    if (s != null) { guard(s.f); return; }
    if (!inCard && card == null && game != null) guard(function() game.up(x, y));
  }
  public function pinch(f:Float, x:Float, y:Float) { if (card != null || game == null) return; held = false; onSpot = null; guard(function() game.zoom(f, x, y)); touch(); }
  /** the wheel over a map makes it larger */
  public function wants(x:Float, y:Float):Bool return card == null && game != null && game.wheelZoom(x, y);
  public function wheel(d:Float) { if (card != null) { cardY = clamp(cardY + d, 0, cardMax); touch(); } else if (game != null) { guard(function() game.key(d > 0 ? 'wheeldown' : 'wheelup')); touch(); } }
  /** ArrowLeft, ArrowRight, ArrowUp, ArrowDown, Enter, Backspace, or a letter */
  public function key(k:String):Bool {
    touch(); 
    if (card != null) { if (k == 'Enter' && card.btns.length > 0) { card.btns[0].f(); return true; } return false; }
    var r = false; if (game != null) guard(function() r = game.key(k)); return r;
  }
  public function type(title:String, was:String, max:Int, done:String->Void, multi:Bool = false) p.write(title, was, max, multi, new Wrote(function(s) { touch(); guard(function() done(multi ? s : StringTools.trim(s))); touch(); }));
}
