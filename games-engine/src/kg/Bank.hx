package kg;
import kg.U.*;
/** the games' store of words, clues, verses, people and questions, in the language of the app */
class Bank {
  public static function extra(a:App):Dynamic return a.json('extra');
  public static function local(a:App):Dynamic return a.lg == 'en' ? null : a.json('local');
  /** the riddles; the hard ones are written without wrong answers: those come from the other hard ones */
  public static function riddles(a:App):Array<Dynamic> { var l:Array<Dynamic> = a.json('riddles'), h:Array<String> = [for (r in l) if (r.wrong1 == null) (r.answer : String)]; return [for (r in l) if (r.wrong1 != null) r else { var w = U.shuffle([for (x in h) if (x != r.answer) x]), o:Dynamic = { answer: r.answer, clues: r.clues, level: r.level, wrong1: w[0], wrong2: w[1] }; o; }]; }
  public static function themes(a:App):Array<Dynamic> { var l = local(a); return l != null && l.themes != null && l.themes.length > 0 ? l.themes : a.json('words'); }
  public static function split(a:App, t:String):Array<String> {
    t = StringTools.trim(t); if (a.lg != 'zh') return [for (w in ~/\s+/g.split(t)) if (w != '') w];
    var l = letters(StringTools.replace(t, ' ', '')), o = [], c = ''; for (x in l) { if ('，。；：！？、,.;:!?'.indexOf(x) >= 0) { c += x; o.push(c); c = ''; continue; } c += x; if (letters(c).length >= 2) { o.push(c); c = ''; } } if (c != '') o.push(c);
    var j:Array<String> = []; for (x in o) if (j.length > 0 && '，。；：！？、,.;:!?'.indexOf(x) >= 0) j[j.length - 1] += x; else j.push(x); return j;
  }
  /** questions: what, the right answer first */
  public static function questions(a:App, level:String, cat:String):Array<{q:String, a:Array<String>}> {
    var all:Array<Dynamic> = extra(a).questions, mx = level == 'easy' ? 1 : level == 'medium' ? 2 : 3, o = []; function put(q:Dynamic) { var an:Array<Dynamic> = q.a; o.push({ q: a.T(q.q), a: [for (x in an) a.T(x)] }); }
    for (q in all) { var lv:Int = q.lvl == null ? 1 : q.lvl; if (lv <= mx && (cat == 'mixed' || q.cat == cat)) put(q); } if (o.length < 11) for (q in all) if (cat == 'mixed' || q.cat == cat) put(q);
    if (level != 'easy') { var r = riddles(a); for (x in r) { var s:Bool = Std.string(x.answer).indexOf('Saint') == 0; if (cat == 'mixed' || (cat == 'church' && s)) { var c:Array<Dynamic> = x.clues; o.push({ q: a.T('Who am I?') + ' ' + [for (k in c) a.T(k)].join(' '), a: [a.T(x.answer), a.T(x.wrong1), a.T(x.wrong2)] }); } } }
    return shuffle(o);
  }
}
