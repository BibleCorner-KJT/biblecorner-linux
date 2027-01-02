package kg;
/** playing with a friend by a game code: the website only passes the moves on (the same as the website's own games) */
class Got implements Answer { var f:Int->String->Void; public function new(f:Int->String->Void) { this.f = f; } public function got(s:Int, b:String):Void f(s, b); }
typedef Sess = { code:String, key:String, seat:Int, v:Int, game:String, id:String };
class Net {
  var a:App; static inline var POST = '/wp-admin/admin-ajax.php'; static inline var FILES = '/wp-content/uploads/kjt-mp/';
  public var names:Array<String> = []; var n = 0; public var on = false; var every:Float = 0; var s:Sess; var cb:Dynamic->Bool->Void; var fails = 0;
  public function new(a:App) { this.a = a; }
  /** what player k put in: the website gives {"0": x} back as a list [x] */
  public static function at(o:Dynamic, k:Int):Dynamic { if (o == null) return null; if (Std.isOfType(o, Array)) { var l:Array<Dynamic> = o; return k < l.length ? l[k] : null; } return Reflect.field(o, '' + k); }
  /** is somebody on seat k? the website says 1 or true (4.85: read as a word, as Android is strict with kinds) */
  public static function sat(d:Dynamic, k:Int):Bool { if (d == null) return false; var v = at(d.seats, k), t = v == null ? '' : Std.string(v); return t == '1' || t == 'true'; }
  /** always by name again, with everything that was in it */
  public static function named(o:Dynamic):Dynamic { var r:Dynamic = {}; for (k in 0...4) { var v = at(o, k); if (v != null) Reflect.setField(r, '' + k, v); } return r; }
  static function files(a:App):String { var f = a.p.get('mpfiles'); return f == null || f == '' ? FILES : f; }
  function post(d:Dynamic, ok:Dynamic->Void, no:String->Dynamic->Void) {
    var q = 'action=kjt_mp'; for (k in Reflect.fields(d)) { var v:Dynamic = Reflect.field(d, k); q += '&' + k + '=' + StringTools.urlEncode(Std.isOfType(v, String) ? v : Std.isOfType(v, Int) ? Std.string(v) : haxe.Json.stringify(v)); }
    a.p.http(POST, q, new Got(function(st, b) a.guard(function() { var j:Dynamic = null; try j = haxe.Json.parse(b) catch (e:Dynamic) {} if (j != null && j.success == true) ok(j.data); else no(j != null && j.data != null && j.data.why != null ? j.data.why : 'net', j != null && j.data != null ? j.data.data : null); a.touch(); })));
  }
  public function saved(g:String):Sess { var x = a.kept('mp_' + g); return x != null && x.code != null ? x : null; }
  public function myName():String { var n = a.p.get('myname'); return n == null ? '' : n; }
  function hold(x:Dynamic, g:String):Sess { var s:Sess = { code: x.code, key: x.key, seat: x.seat, v: x.v, game: g, id: x.id == null ? '' : x.id }; a.keep('mp_' + g, s); return s; }
  public var places = 2;
  public function create(g:String, state:Dynamic, ok:Sess->Void, no:String->Void) post({ op: 'new', game: g, state: state, seats: places, name: myName() }, function(x) ok(hold(x, g)), function(w, _) no(why(w)));
  public function join(g:String, code:String, ok:Sess->Dynamic->Void, no:String->Void) post({ op: 'join', code: code, game: g, name: myName() }, function(x) { if (x.game != g) no(why('other')); else ok(hold(x, g), x.data); }, function(w, _) no(why(w)));
  public function get(s:Sess, ok:Dynamic->Void, no:String->Void) {
    n++; a.p.http(files(a) + s.code + '.json?n=' + n + '-' + Std.int(Math.random() * 1e6), '', new Got(function(st, b) a.guard(function() {
      if (st == 200) { var j:Dynamic = null; try j = haxe.Json.parse(b) catch (e:Dynamic) {} if (j != null) { ok(j); a.touch(); return; } }
      if (st == 404) { post({ op: 'get', code: s.code }, ok, function(w, _) { if (w == 'gone') a.keep('mp_' + s.game, null); no(w); }); return; }
      no('net'); a.touch(); })));
  }
  public function put(s:Sess, state:Dynamic, ok:Void->Void, late:Dynamic->Void, no:String->Void) post({ op: 'put', code: s.code, key: s.key, seat: s.seat, v: s.v, state: state }, function(r) { s.v = r.v; a.keep('mp_' + s.game, s); ok(); }, function(w, d) { if (w == 'late' && d != null) { s.v = d.v; late(d); } else no(why(w)); });
  /** both may write at the same time: tried again on the newest */
  public function update(s:Sess, f:Dynamic->Dynamic, ok:Dynamic->Void, no:String->Void, tries:Int = 0) get(s, function(d) { s.v = d.v; var st = f(d.state); put(s, st, function() { d.state = st; ok(d); }, function(_) { if (tries < 5) update(s, f, ok, no, tries + 1); else no(why('net')); }, no); }, function(w) no(why(w)));
  public function watch(s:Sess, cb:Dynamic->Bool->Void) { this.s = s; this.cb = cb; on = true; every = 0; }
  public function stop() on = false;
  public function step(dt:Float) { if (!on) return; every -= dt; if (every > 0) return; every = 9e9; var me = s; get(s, function(d) {
      if (!on || me != s) return; fails = 0; every = 2.5; if (d.ids != null && s.id != '' && d.ids[s.seat] != null && d.ids[s.seat] != s.id) { on = false; a.keep('mp_' + s.game, null); a.say(a.T('This game now goes on on your other device.'), 6); cb(null, false); return; }
      names = []; if (d.names != null) { var l:Array<Dynamic> = d.names; for (x in l) names.push(x == null ? '' : Std.string(x)); }
      var v:Int = d.v; if (v > s.v) { s.v = v; a.keep('mp_' + s.game, s); cb(d, false); } else cb(d, true);
    }, function(w) { if (me != s) return; fails++; if (w == 'gone') { on = false; cb(null, false); } every = Math.min(15, 2.5 * (fails + 1)); }); }
  public function friend():String { var n = names.length > 1 && s != null ? names[1 - s.seat] : ''; return n == '' || n == null ? a.T('Your friend') : n; }
  public function why(w:String):String return a.T(switch (w) { case 'move': 'This move code is not valid any more. Make a new one on your other device.'; case 'key': 'This game now goes on on your other device.'; case 'rude': 'Please choose a kind name.'; case 'full': 'This game is already full.'; case 'gone', 'code': 'No game has this code. Check the code, or start a new game.'; case 'other': 'This code is for a different game.'; case 'busy': 'Too many new games just now. Try again in a little while.'; default: 'There is no internet connection. Playing with a friend online needs the internet on both phones.'; });
  public static function two(c:String):String return c.length == 6 ? c.substr(0, 3) + ' ' + c.substr(3) : c;
  public function share(g:String, code:String) a.p.share(a.T('Play with me! Game code:') + ' ' + code + '\nhttps://knowingjesus.today/fun-and-games/?kg_join=' + code + '#play-' + g);
  /** start one, join one, or go on with the saved one */
  public function choose(g:String, fresh:Void->Dynamic, go:Sess->Dynamic->Void, backTo:Void->Void) {
    var b:Array<{t:String, f:Void->Void, main:Bool}> = [], old = saved(g); function err(w:String) { backTo(); a.say(w, 5); }
    function wait() { a.show('🌐', a.T('One moment…'), '', [{ t: a.T('Back'), f: backTo, main: false }], backTo); }
    if (a.joining != '') { var c = a.joining; a.joining = ''; wait(); if (old != null && old.code == c) get(old, function(d) { old.v = d.v; a.shut(); go(old, d); }, function(w) err(why(w))); else join(g, c, function(s, d) { a.shut(); go(s, d); }, err); return; }
    if (old != null) b.push({ t: '↻ ' + a.T('Continue the online game') + ' ' + two(old.code), f: function() { wait(); get(old, function(d) { old.v = d.v; a.shut(); go(old, d); }, function(w) err(why(w))); }, main: true });
    b.push({ t: '➕ ' + a.T('Start a new game'), f: function() { wait(); var st = fresh(); create(g, st, function(s) { a.shut(); go(s, { seats: [1, 0], state: st }); }, err); }, main: old == null });
    b.push({ t: '🔑 ' + a.T('Join') + ' · ' + a.T('Game code'), f: function() a.type(a.T('Game code') + ' (ABC 123)', '', 9, function(c) { c = ~/[^A-Z0-9]/g.replace(c.toUpperCase(), ''); if (c.length != 6 && c.length != 8) { a.say(a.T('The code has 6 letters and numbers.')); return; } wait(); join(g, c, function(s, d) { a.shut(); go(s, d); }, err); }), main: false });
    b.push({ t: '🙂 ' + a.T('Your name') + (myName() == '' ? '' : ': ' + myName()), f: function() a.type(a.T('Your name'), myName(), 16, function(c) { a.p.set('myname', c); choose(g, fresh, go, backTo); }), main: false });
    b.push({ t: a.T('Back'), f: backTo, main: false }); a.show('🌐', a.T('Play with a friend online'), a.T('On two phones, near or far. Both need the internet. No account is needed.'), b, backTo);
  }
}
