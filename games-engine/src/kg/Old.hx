package kg;
/** once: what the children had won, and what was written in the Daily Helps, from the web pages that the app showed before */
interface Keep { function get(k:String):String; function set(k:String, v:String):Void; }
class Old {
  static function parse(s:String):Dynamic { if (s == null || s == '') return null; try return haxe.Json.parse(s) catch (e:Dynamic) return null; }
  /** web: the old storage (key → its words); mine: {trophies, best} of the app's own old games */
  public static function take(web:String, mine:String, k:Keep):Void {
    var W:Dynamic = parse(web), M:Dynamic = parse(mine); if (W == null) W = {}; if (M == null) M = {}; function w(n:String):Dynamic return parse(Reflect.field(W, n)); function nz(s:String):String return s == null ? '' : s;
    for (t in [w('kjt_games_trophies'), M.trophies]) if (t != null) for (g in Reflect.fields(t)) { var v = Std.parseInt(Std.string(Reflect.field(t, g))), o = Std.parseInt(nz(k.get('trophy.' + g))); if (v != null && v > 0 && v <= 3 && (o == null || v > o)) k.set('trophy.' + g, '' + v); }
    for (t in [w('kjt_games_best'), M.best]) if (t != null) for (g in Reflect.fields(t)) { var a = g.split(':'); if (a.length != 2) continue; var v = Std.parseFloat(Std.string(Reflect.field(t, g))), n = 'best.' + a[0] + '.' + a[1], o = Std.parseFloat(nz(k.get(n))); if (Math.isNaN(v)) continue; var low = ['sudoku', 'seek', 'twobytwo', 'memory', 'timeline', 'puzzle', 'diff', 'books', 'verse', 'solitaire-tiles', 'solitaire-cards'].indexOf(a[0]) >= 0; if (Math.isNaN(o) || (low ? v < o : v > o)) k.set(n, Std.string(v)); }
    for (n in ['sail', 'tower', 'chess_save']) { var v = w('kjt_games_' + n); if (v != null && nz(k.get('g.' + n)) == '') k.set('g.' + n, haxe.Json.stringify(v)); }
    for (f in Reflect.fields(W)) if (f.indexOf('kjt_games_mp_') == 0) { var v = w(f); if (v != null && v.code != null && nz(k.get('g.' + f.substr(10))) == '') k.set('g.' + f.substr(10), haxe.Json.stringify(v)); }
    var p = w('kjt_games_paul_done'); if (p != null) for (i in 0...4) { var v = Reflect.field(p, '' + i); if (v != null && Std.string(v) != '0') k.set('paul.' + i, '1'); } var nm = w('kjt_games_myname'); if (nm != null && nz(k.get('myname')) == '') k.set('myname', Std.string(nm));
    var h = w('kjt_daily_helps_v1'); if (h != null) { Reflect.deleteField(h, 'agenda'); if (nz(k.get('helps')) == '') k.set('helps', haxe.Json.stringify(h)); }
  }
}
