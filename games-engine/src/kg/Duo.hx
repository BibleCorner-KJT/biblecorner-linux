package kg;
import kg.U.*;
/** the frame of every board game for two: the computer, two at one phone, or a friend online */
class Duo<S, M> extends Game {
  public var r:Rules<S, M>; public var s:S; public var mode = ''; var sides:Array<String>; var ss = [0, 1]; var seat = 0; var n = 1; var tally = [0, 0, 0]; var net:Net; var sess:Net.Sess; var friendIn = true; var thinking:Job; var chosen:M; var waitT:Float = 0; public var delay = .45; public var flips = false; public var tap = 'tap'; var gid:String; public var msg = '';
  public var bx:Float = 0; public var by:Float = 0; public var bw:Float = 0; public var bh:Float = 0; public var ratio:Float = 1; public var bg0 = 0xFF2E5E4E; public var bg1 = 0xFF163832;
  public function new(a:App, id:String, r:Rules<S, M>, sides:Array<String>) { super(a); gid = id; this.r = r; this.sides = sides; net = new Net(a); }
  override public function start() { s = r.init(1); setup(); }
  function setup() {
    mode = ''; net.stop(); over = false; s = r.init(1); n = 1; ss = [0, 1]; fresh();
    a.show(a.def.icon, a.T(a.def.name), a.T(Texts.about[gid]), [{ t: '💻 ' + a.T('Against the computer'), f: function() begin('cpu'), main: true }, { t: '👥 ' + a.T('2 players, one phone'), f: function() begin('local'), main: false }, { t: '🌐 ' + a.T('Play with a friend online'), f: online, main: false }, { t: '📖 ' + a.T('How to play'), f: rulesCard, main: false }, { t: '🎮 ' + a.T('All games'), f: a.quit, main: false }], a.quit);
  }
  function rulesCard() a.show('📖', a.T('How to play'), a.T(Texts.rules[gid]), [{ t: a.T('Back'), f: setup, main: true }], setup);
  function online() net.choose(gid, function():Dynamic return wrap(), function(x, d) { sess = x; seat = x.seat; begin('net', d); }, setup);
  function wrap():Dynamic return { g: s, n: n, ss: ss, tally: tally };
  function begin(m:String, ?d:Dynamic) { a.shut(); mode = m; over = false; if (m != 'net') { s = r.init(1); friendIn = true; } else { take(d.state); friendIn = d.seats != null && d.seats[1] == 1 || d.seats != null && d.seats[1] == true; net.watch(sess, news); if (!friendIn) code(); } fresh(); next(); }
  function take(w:Dynamic) { if (w == null || w.g == null) return; s = w.g; n = w.n == null ? 1 : w.n; if (w.ss != null) ss = w.ss; if (w.tally != null) tally = w.tally; }
  function code() a.show('🌐', Net.two(sess.code), a.T('Your friend opens this game, chooses "Play with a friend", and types the code. Or send them the link.') + '\n\n' + a.T('Waiting for your friend to join…'), [{ t: '📤 ' + a.T('Send the link'), f: function() net.share(gid, sess.code), main: true }, { t: a.T('Back'), f: a.shut, main: false }], a.shut);
  function news(d:Dynamic, same:Bool) {
    if (d == null) { a.say(a.T('This online game has ended.'), 5); return; }
    var was = friendIn, x:Dynamic = d.seats == null ? 0 : d.seats[1]; friendIn = x == 1 || x == true; if (friendIn && !was) { a.sound('bell'); a.shut(); } if (same) { a.touch(); return; }
    var mine = r.turn(s) == ss[seat], on:Dynamic = d.state.n; if (on != n) { over = false; a.card = null; } take(d.state); fresh(); a.touch(); var e = r.result(s); if (e != null && !over) { finish(e); return; } if (!mine && r.turn(s) == ss[seat] && !over) a.sound('bell');
  }
  /** a new place on the board: let go of what was chosen */
  public function fresh() {}
  /** a move was made: a chance to let things glide */
  public function moved(was:S, m:M) {}
  public function busy():Bool return false;
  public function mySide():Int return mode == 'net' ? ss[seat] : mode == 'cpu' ? 0 : r.turn(s);
  public function flip():Bool return flips && mode == 'net' && ss[seat] == 1;
  public function can():Bool return mode != '' && !over && a.card == null && thinking == null && !busy() && friendIn && (mode == 'local' || r.turn(s) == mySide());
  public function play(m:M) { if (!can()) return; go(m); if (mode == 'net') net.put(sess, wrap(), function() {}, function(d) { take(d.state); fresh(); }, function(w) a.say(w, 5)); next(); }
  function go(m:M) { var was = s; s = r.apply(s, m); a.sound(tap); msg = ''; fresh(); moved(was, m); a.touch(); }
  function next() { var e = r.result(s); if (e != null) { finish(e); return; } if (mode == 'cpu' && r.turn(s) == 1) { var st = s, lv = a.level; waitT = delay; thinking = new Job(function() chosen = r.ai(st, lv)); p.job(thinking); } }
  override public function idle(dt:Float) net.step(dt);
  override public function step(dt:Float):Bool { if (thinking != null) { waitT -= dt; if (thinking.done && waitT <= 0 && !busy()) { thinking = null; var m = chosen; if (m != null) { go(m); next(); } } return true; } return busy(); }
  function name(x:Int):String return mode == 'cpu' ? a.T(x == 0 ? 'You' : 'Computer') : mode == 'net' ? (x == ss[seat] ? a.T('You') : net.friend()) : a.T(sides[x]);
  function finish(e:{w:Int, text:String}) {
    over = true; tally[e.w < 0 ? 2 : e.w]++; var t:String, good = false;
    if (e.w < 0) t = a.T('A draw! Well played.'); else if (mode == 'cpu') { good = e.w == 0; t = a.T(good ? 'You won the game!' : 'The computer won this time. Well played!'); } else if (mode == 'net') { good = e.w == ss[seat]; t = a.T(good ? 'You won the game!' : 'Your friend won this time. Well played!'); } else { good = true; t = a.T(sides[e.w]) + ' ' + a.T('wins the game!'); }
    a.sound(good ? 'success' : e.w < 0 ? 'good' : 'sad'); if (good) a.confetti(); var nw = mode == 'cpu' && good && a.award();
    a.after(1.3, function() a.show(e.w < 0 ? '🤝' : good ? '🎉' : '🙂', t, (e.text == null ? '' : e.text) + (nw ? '\n' + a.T('You earned a new trophy!') : ''), [{ t: a.T('Play again'), f: rematch, main: true }, { t: a.T('Choose again'), f: setup, main: false }, { t: '🎮 ' + a.T('All games'), f: a.quit, main: false }], a.shut));
  }
  function rematch() { a.shut(); n++; if (mode == 'net') ss = [ss[1], ss[0]]; s = r.init(n); over = false; fresh(); if (mode == 'net') net.put(sess, wrap(), function() {}, function(d) { take(d.state); fresh(); }, function(w) a.say(w, 5)); next(); }
  override public function leave() net.stop();
  override public function help():String return a.T(Texts.rules[gid]);
  override public function menu() { var o = [{ t: '↩ ' + a.T('Choose again'), f: setup }]; if (mode == 'net') o.push({ t: '🌐 ' + Net.two(sess.code), f: code }); return o; }
  public function status():String { if (mode == '') return ''; if (msg != '') return msg; if (over) return ''; if (mode == 'net' && !friendIn) return a.T('Waiting for your friend to join…'); var t = r.turn(s); return mode == 'cpu' ? a.T(t == 0 ? 'Your move.' : 'The computer is thinking…') : mode == 'net' ? a.T(t == ss[seat] ? 'Your move.' : 'Waiting for your friend’s move…') : a.T(sides[t]) + ': ' + a.T('your move.'); }
  public function piece(x:Int, cx:Float, cy:Float, rr:Float) {}
  override public function draw(w:Float, h:Float) {
    a.shade(0, 0, w, h, 0, bg0, bg1); var wide = w > h * 1.15, t = r.turn(s), side = wide ? min(190, w * .24) : 0.0, tp = a.top + (wide ? 10 : 66), bt = a.bottom + (wide ? 10 : 46), aw = w - side * 2 - 20, ah = h - tp - bt;
    bw = min(aw, ah * ratio); bh = bw / ratio; bx = (w - bw) / 2; by = tp + (ah - bh) / 2;
    for (k in 0...2) { var x = flip() ? 1 - k : k, pw = wide ? side - 16 : min(150, (w - 76) / 2), ph = 46.0, px = wide ? (k == 0 ? 8 : w - side + 8) : 8 + k * (pw + 6), py = wide ? h / 2 - 23 : a.top + 8; if (!wide && a.rtl) px = w - px - pw; var on = !over && mode != '' && t == x;
      a.box(px, py, pw, ph, 14, on ? 0xFFFFF3CF : 0x55FFFFFF); if (on) a.edge(px, py, pw, ph, 14, App.GOLD, 2.5); var q = a.rtl ? -1 : 1, e = a.rtl ? px + pw : px; piece(x, e + q * 22, py + 23, 14); a.txt(name(x), e + q * 42, py + 23, 15, on ? App.INK : App.WHITE, true, -q, pw - 74); a.txt('' + tally[x], a.rtl ? px + 12 : px + pw - 12, py + 23, 17, on ? App.INK : App.WHITE, true, q); }
    board(bx, by, bw, bh); var m = status(); if (m != '') { var y = wide ? h - 22 - a.bottom : by + bh + max(20, (h - a.bottom - by - bh) / 2); if (wide) { var mw = p.width(m, 15, true) + 30; a.box(w / 2 - mw / 2, y - 16, mw, 32, 16, 0xB0201030); } a.txt(m, w / 2, min(y, h - a.bottom - 20), 16, App.WHITE, true, 0, w - 24); }
  }
  public function board(x:Float, y:Float, w:Float, h:Float) {}
}
