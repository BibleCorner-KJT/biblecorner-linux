#if macro
import haxe.macro.Context; import haxe.macro.Type; import haxe.macro.Expr.Binop; import haxe.macro.Expr.Unop;
using haxe.macro.Tools;
/** Writes the shared games (src/kg) as one Dart file, for KJT PilgrimWings. Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later.
    Only kg.* is written; what comes from Haxe itself (String, Array, Map, Json ...) is in hx.dart beside it. */
class DartGen {
  static var out = new StringBuf();
  static var bad = new Map<String,Int>();
  static function oops(s:String) { bad[s] = (bad.exists(s) ? bad[s] : 0) + 1; return '/*?? $s*/null'; }
  public static function use(file:String) Context.onGenerate(function(ts) {
    out.add("// Written by games-engine/dart from the shared games of KJT. Never change this file by hand.\n// Copyright (C) 2026, 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.\n// ignore_for_file: type=lint, unused_element, unused_local_variable, unused_field, dead_code, unnecessary_cast\nimport 'hx.dart';\n\n");
    for (t in ts) switch (t) { case TInst(r, _): var c = r.get(); if (c.pack.length == 1 && c.pack[0] == 'kg') cls(c); case _: }
    sys.io.File.saveContent(file, out.toString());
    for (k in bad.keys()) Context.warning('DartGen: $k x${bad[k]}', Context.currentPos());
  });
  static var RES = [for (w in "assert break case catch class const continue default do else enum extends false final finally for if in is new null rethrow return super switch this throw true try var void while with await yield dynamic Function late required covariant".split(' ')) w => true];
  static function id(n:String) { if (n.charAt(0) == '_') n = 'p' + n; n = StringTools.replace(n, '`', 'g'); return RES.exists(n) ? n + '_' : n; }
  static function cn(c:ClassType) return c.pack.join('_') + '_' + c.name;
  static function isKg(c:ClassType) return c.pack[0] == 'kg';

  // ---- the names of one function's variables
  static var names:Map<Int,String>; static var used:Map<String,Int>;
  static function fresh() { names = new Map(); used = new Map(); }
  static function v(t:TVar) {
    if (!names.exists(t.id)) { var n = id(t.name); if (used.exists(n)) { var k = used[n] + 1; used[n] = k; n = n + '__' + k; } else used[n] = 0; names[t.id] = 'l_' + n; }
    return names[t.id];
  }
  static var tmp = 0;

  static function args(f:TFunc) {
    var a = [], o = [];
    for (x in f.args) { var opt = x.value != null || isOpt(x.v.t); if (opt) o.push(v(x.v)); else { for (y in o) a.push(y); o = []; a.push(v(x.v)); } }
    return [for (x in a) 'dynamic $x'].concat(o.length > 0 ? ['[' + [for (x in o) 'dynamic $x'].join(', ') + ']'] : []).join(', ');
  }
  static function isOpt(t:Type) return switch (t) { case TAbstract(r, _) if (r.get().name == 'Null'): true; case TType(r, _) if (r.get().name == 'Null'): true; case _: false; }
  static function fbody(f:TFunc, pre = '') {
    var d = pre; for (x in f.args) if (x.value != null) switch (x.value.expr) { case TConst(TNull): case _: d += v(x.v) + ' ??= ' + E(x.value) + '; '; }
    return '{ ' + d + block(f.expr) + ' }';
  }
  static function block(e:TypedExpr) return switch (e.expr) { case TBlock(l): [for (x in l) S(x)].join('\n'); case _: S(e); }

  static function cls(c:ClassType) {
    var n = cn(c), h = new StringBuf();
    if (c.isInterface) { h.add('abstract class $n {\n'); for (f in c.fields.get()) switch (f.type.follow()) { case TFun(a, _): h.add('  dynamic ${id(f.name)}(' + plist(a) + ');\n'); case _: } h.add('}\n'); out.add(h.toString()); return; }
    h.add('class $n'); if (c.superClass != null) { var s = c.superClass.t.get(); if (isKg(s)) h.add(' extends ' + cn(s)); }
    var im = [for (i in c.interfaces) if (isKg(i.t.get())) cn(i.t.get())]; if (im.length > 0) h.add(' implements ' + im.join(', ')); h.add(' {\n');
    for (f in c.statics.get()) member(f, true); h.add(buf); buf = '';
    for (f in c.fields.get()) member(f, false); h.add(buf); buf = '';
    if (c.constructor != null) { fresh(); var e = c.constructor.get().expr(); if (e != null) switch (e.expr) { case TFunction(f): h.add('  void nw_$n(' + args(f) + ') ' + fbody(f) + '\n'); case _: } }
    h.add('}\n'); out.add(h.toString());
  }
  static function plist(a:Array<{name:String, opt:Bool, t:Type}>) { var r = [], o = []; for (x in a) if (x.opt) o.push('dynamic ' + id(x.name)); else { for (y in o) r.push(y); o = []; r.push('dynamic ' + id(x.name)); } return r.concat(o.length > 0 ? ['[' + o.join(', ') + ']'] : []).join(', '); }
  static var buf = '';
  static function member(f:ClassField, st:Bool) {
    fresh(); var e = f.expr(), s = st ? '  static ' : '  ';
    switch (f.kind) {
      case FVar(_, _): buf += s + 'dynamic ' + id(f.name) + (e == null ? (zero(f.type)) : ' = ' + E(e)) + ';\n';
      case FMethod(_): if (e != null) switch (e.expr) { case TFunction(g): buf += s + 'dynamic ' + id(f.name) + '(' + args(g) + ') ' + fbody(g) + '\n'; case _: oops('method ' + f.name); }
    }
  }
  static function zero(t:Type) return switch (base(t)) { case 'Int': ' = 0'; case 'Float': ' = 0.0'; case 'Bool': ' = false'; case _: ''; }
  /** the plain kind of a type: Int Float Bool String Array Dynamic Null anon or the class' name */
  static function base(t:Type):String return switch (t) {
    case null: 'Dynamic';
    case TAbstract(r, p): var a = r.get(); a.name == 'Null' ? 'Null' : a.name == 'Int' || a.name == 'Float' || a.name == 'Bool' || a.name == 'Void' ? a.name : a.meta.has(':coreType') ? a.name : base(a.type);
    case TType(r, p): r.get().name == 'Null' ? 'Null' : base(Context.follow(t, true));
    case TInst(r, _): var c = r.get(); switch (c.kind) { case KTypeParameter(_): 'Dynamic'; case _: c.pack.concat([c.name]).join('.'); }
    case TAnonymous(_): 'anon'; case TFun(_, _): 'fun'; case TLazy(f): base(f()); case TMono(r): r.get() == null ? 'Dynamic' : base(r.get());
    case TEnum(r, _): 'enum'; case _: 'Dynamic'; }
  static function inner(t:Type):String return switch (t) { case TAbstract(r, [p]) if (r.get().name == 'Null'): inner(p); case TType(r, [p]) if (r.get().name == 'Null'): inner(p); case TType(_, _): inner(Context.follow(t, true)); case _: base(t); }

  static function str(s:String) {
    var b = new StringBuf(); b.add("'");
    for (i in 0...s.length) { var c = s.charCodeAt(i); switch (c) { case 39: b.add("\\'"); case 92: b.add('\\\\'); case 36: b.add('\\$'); case 10: b.add('\\n'); case 13: b.add('\\r'); case 9: b.add('\\t'); case _: if (c < 32 || c == 127) b.add('\\x' + StringTools.hex(c, 2)); else b.add(s.charAt(i)); } }
    b.add("'"); return b.toString();
  }
  static function simple(e:TypedExpr) return switch (e.expr) { case TConst(_), TLocal(_): true; case TParenthesis(x), TMeta(_, x), TCast(x, _): simple(x); case TField(x, FInstance(_, _, _)) | TField(x, FAnon(_)): simple(x); case TField(_, FStatic(_, _)): true; case TUnop(OpNeg, _, x): simple(x); case TBinop(OpAdd | OpSub | OpMult, a, b): simple(a) && simple(b); case _: false; }
  static function strip(e:TypedExpr):TypedExpr return switch (e.expr) { case TParenthesis(x), TMeta(_, x), TCast(x, null): strip(x); case _: e; }
  static function leaves(e:TypedExpr):Bool { var r = false; function w(x:TypedExpr) switch (x.expr) { case TReturn(_), TBreak, TContinue: r = true; case TFunction(_): case TWhile(_, _, _) | TFor(_, _, _): function q(y:TypedExpr) switch (y.expr) { case TReturn(_): r = true; case TFunction(_): case _: y.iter(q); } x.iter(q); case _: x.iter(w); } w(e); return r; }
  static function big(e:TypedExpr):Bool return switch (strip(e).expr) { case TBlock(_), TSwitch(_, _, _), TTry(_, _): true; case TIf(_, a, b): big(a) || (b != null && big(b)) || isStm(a) || (b != null && isStm(b)); case _: false; }
  static function isStm(e:TypedExpr) return switch (strip(e).expr) { case TReturn(_), TBreak, TContinue, TThrow(_), TVar(_, _), TWhile(_, _, _), TFor(_, _, _): true; case _: false; }

  /** a statement; the value of e goes where k puts it */
  static function push(e:TypedExpr, k:TypedExpr->String):String { var x = strip(e); return switch (x.expr) {
    case TBlock([]): k({expr: TConst(TNull), t: x.t, pos: x.pos});
    case TBlock(l): '{ ' + [for (i in 0...l.length - 1) S(l[i])].join('\n') + '\n' + push(l[l.length - 1], k) + ' }';
    case TIf(c, a, b) if (big(x)): 'if (${C(c)}) { ${push(a, k)} } else { ' + (b == null ? k({expr: TConst(TNull), t: x.t, pos: x.pos}) : push(b, k)) + ' }';
    case TSwitch(s, cs, d): sw(s, cs, d, k);
    case TTry(a, cs): 'try { ${push(a, k)} } catch (${v(cs[0].v)}) { ${push(cs[0].expr, k)} }';
    case TReturn(_), TBreak, TContinue, TThrow(_): S(x);
    case _: k(x); } }
  static function sw(s:TypedExpr, cs:Array<{values:Array<TypedExpr>, expr:TypedExpr}>, d:Null<TypedExpr>, k:TypedExpr->String) {
    var t = 's_${tmp++}', r = 'final $t = ${E(s)}; '; var first = true;
    for (c in cs) { r += (first ? '' : ' else ') + 'if (' + [for (x in c.values) '$t == ${E(x)}'].join(' || ') + ') { ' + push(c.expr, k) + ' }'; first = false; }
    if (d != null) r += first ? '{ ' + push(d, k) + ' }' : ' else { ' + push(d, k) + ' }';
    return '{ $r }';
  }
  static function S(e:TypedExpr):String return switch (e.expr) {
    case TBlock(l): '{ ' + [for (x in l) S(x)].join('\n') + ' }';
    case TParenthesis(x), TMeta(_, x), TCast(x, _): S(x);
    case TVar(x, null): 'dynamic ${v(x)};';
    case TVar(x, i) if (big(i)): 'dynamic ${v(x)}; ' + push(i, function(y) return v(x) + ' = ' + E(y) + ';');
    case TVar(x, i): switch (strip(i).expr) { case TFunction(_): 'dynamic ${v(x)}; ${v(x)} = ${E(i)};'; case _: var q = E(i); 'dynamic ${v(x)} = $q;'; }
    case TReturn(null): 'return null;';
    case TReturn(x) if (big(x)): push(x, function(y) return isStm(y) ? S(y) : base(y.t) == 'Void' ? E(y) + '; return null;' : 'return ' + E(y) + ';');
    case TReturn(x): base(x.t) == 'Void' ? S(x) + ' return null;' : 'return ${E(x)};';
    case TBreak: 'break;'; case TContinue: 'continue;';
    case TThrow(x): 'throw ${E(x)};';
    case TIf(c, a, b): 'if (${C(c)}) { ${S(a)} }' + (b == null ? '' : ' else { ${S(b)} }');
    case TWhile(c, b, true): 'while (${C(c)}) { ${block(b)} }';
    case TWhile(c, b, false): 'do { ${block(b)} } while (${C(c)});';
    case TFor(x, it, b): var t = 'it_${tmp++}'; '{ final $t = ${E(it)}; while ($t.hasNext() == true) { dynamic ${v(x)} = $t.next(); ${block(b)} } }';
    case TSwitch(s, cs, d): sw(s, cs, d, S);
    case TTry(a, cs): 'try { ${S(a)} } catch (${v(cs[0].v)}) { ${S(cs[0].expr)} }';
    case TBinop(OpAssign, l, r) if (big(r) && simple(l)): push(r, function(y) return isStm(y) ? S(y) : set(l, E(y)) + ';');
    case TConst(_), TLocal(_): '';
    case _: E(e) + ';';
  }
  /** a condition */
  static function C(e:TypedExpr):String { var x = strip(e); return switch (x.expr) {
    case TBinop(OpBoolAnd, a, b): '(${C(a)} && ${C(b)})'; case TBinop(OpBoolOr, a, b): '(${C(a)} || ${C(b)})';
    case TBinop(OpEq | OpNotEq | OpLt | OpLte | OpGt | OpGte, _, _): E(x); case TUnop(OpNot, _, y): '!${C(y)}'; case TConst(TBool(b)): b ? 'true' : 'false';
    case _: '(${E(x)} == true)'; } }
  static function add(a:TypedExpr, b:TypedExpr, t:Type) { var k = inner(t), x = inner(a.t), y = inner(b.t); return (x == 'Int' || x == 'Float') && (y == 'Int' || y == 'Float') ? '(${E(a)} + ${E(b)})' : x == 'String' && strip(a).expr.match(TConst(TString(_))) && strip(b).expr.match(TConst(TString(_))) ? '(${E(a)} + ${E(b)})' : 'hxAdd(${E(a)}, ${E(b)})'; }
  static function bin(op:Binop, a:TypedExpr, b:TypedExpr, t:Type, ?as:String):String {
    var x = as == null ? E(a) : as, y = null; function Y() return E(b);
    return switch (op) {
      case OpAdd: as == null ? add(a, b, t) : (inner(a.t) == 'Int' || inner(a.t) == 'Float') ? '($x + ${Y()})' : 'hxAdd($x, ${Y()})';
      case OpSub: '($x - ${Y()})'; case OpMult: '($x * ${Y()})'; case OpDiv: '($x / ${Y()})'; case OpMod: 'hxMod($x, ${Y()})';
      case OpAnd: '($x & ${Y()})'; case OpOr: '($x | ${Y()})'; case OpXor: '($x ^ ${Y()})'; case OpShl: 'hxShl($x, ${Y()})'; case OpShr: '($x >> ${Y()})'; case OpUShr: '(($x & 0xffffffff) >> ${Y()})';
      case OpEq: '($x == ${Y()})'; case OpNotEq: '($x != ${Y()})';
      case OpLt | OpLte | OpGt | OpGte: var o = switch (op) { case OpLt: '<'; case OpLte: '<='; case OpGt: '>'; case _: '>='; }; inner(a.t) == 'String' ? '($x.compareTo(${Y()}) $o 0)' : '($x $o ${Y()})';
      case OpBoolAnd: '(${C(a)} && ${C(b)})'; case OpBoolOr: '(${C(a)} || ${C(b)})';
      case OpNullCoal: '($x ?? ${Y()})';
      case _: oops('binop ' + op); }
  }
  static function set(l:TypedExpr, val:String):String { var x = strip(l); return switch (x.expr) {
    case TLocal(t): '${v(t)} = $val';
    case TArray(a, i): 'hxSet(${E(a)}, ${E(i)}, $val)';
    case TField(o, FInstance(c, _, f)): '${O(o)}.${id(f.get().name)} = $val';
    case TField(_, FStatic(c, f)): '${cn(c.get())}.${id(f.get().name)} = $val';
    case TField(o, FAnon(f)): 'hxPut(${E(o)}, ${str(f.get().name)}, $val)';
    case TField(o, FDynamic(n)): 'hxPut(${E(o)}, ${str(n)}, $val)';
    case _: oops('set'); } }
  static function O(o:TypedExpr) return switch (strip(o).expr) { case TConst(TThis): 'this'; case TConst(TSuper): 'super'; case _: E(o); }
  static function upd(l:TypedExpr, f:String->String, post:Bool):String {
    if (simple(l) || switch (strip(l).expr) { case TArray(a, i): simple(a) && simple(i); case _: false; }) { var r = E(l); return post ? 'hxPost($r, ${set(l, f(r))})' : '(' + set(l, f(r)) + ')'; }
    var x = strip(l); return switch (x.expr) {
      case TArray(a, i): var t = 't_${tmp++}', u = 'u_$t'; '(() { final $t = ${E(a)}; final $u = ${E(i)}; final o_$t = hxGet($t, $u); final n_$t = ${f('o_$t')}; hxSet($t, $u, n_$t); return ${post ? 'o' : 'n'}_$t; })()';
      case TField(o, FAnon(c)): var t = 't_${tmp++}', n = str(c.get().name); '(() { final $t = ${E(o)}; final o_$t = hxField($t, $n); final n_$t = ${f('o_$t')}; hxPut($t, $n, n_$t); return ${post ? 'o' : 'n'}_$t; })()';
      case TField(o, FInstance(_, _, c)): var t = 't_${tmp++}', n = id(c.get().name); '(() { final $t = ${E(o)}; final o_$t = $t.$n; final n_$t = ${f('o_$t')}; $t.$n = n_$t; return ${post ? 'o' : 'n'}_$t; })()';
      case _: oops('update'); } }
  static function std(c:ClassType) return 'Hx' + c.name;
  static function field(o:TypedExpr, fa:FieldAccess):String return switch (fa) {
    case FInstance(c, _, f): var k = c.get(), n = f.get().name; isKg(k) ? '${O(o)}.${id(n)}' : k.name == 'String' && k.pack.length == 0 || k.name == 'Array' ? (n == 'length' ? '${E(o)}.length' : oops('field ${k.name}.$n')) : '${E(o)}.${id(n)}';
    case FStatic(c, f): var k = c.get(), n = f.get().name; isKg(k) ? '${cn(k)}.${id(n)}' : k.name == 'Std' && n == 'int' ? 'hxInt' : '${std(k)}.${id(n)}';
    case FAnon(f): 'hxField(${E(o)}, ${str(f.get().name)})';
    case FDynamic(n): 'hxField(${E(o)}, ${str(n)})';
    case FClosure(c, f): var k = c == null ? null : c.c.get(), n = f.get().name; k != null && !isKg(k) ? 'hxBind(${E(o)}, ${str(n)})' : '${O(o)}.${id(n)}';
    case FEnum(_, _): oops('enum'); }
  static function L(a:Array<TypedExpr>) return [for (x in a) E(x)].join(', ');
  static function call(f:TypedExpr, a:Array<TypedExpr>):String { var x = strip(f); return switch (x.expr) {
    case TConst(TSuper): switch (x.t) { case TInst(c, _): 'nw_${cn(c.get())}(${L(a)})'; case _: oops('super'); }
    case TField(o, FStatic(c, g)): var k = c.get(), n = g.get().name; if (k.name == 'Std' && (n == 'isOfType' || n == 'is' || n == 'downcast')) is(a[0], a[1]); else '${field(o, FStatic(c, g))}(${L(a)})';
    case TField(o, FInstance(c, _, g)): var k = c.get(), n = g.get().name; k.pack.length == 0 && (k.name == 'String' || k.name == 'Array') ? '${k.name == 'String' ? 'HxStr' : 'HxArr'}.$n(${L([o].concat(a))})' : '${O(o)}.${id(n)}(${L(a)})';
    case TField(o, FDynamic(n)): 'hxCall(${E(o)}, ${str(n)}, [${L(a)}])';
    case _: '${E(f)}(${L(a)})'; } }
  static function is(o:TypedExpr, t:TypedExpr) return switch (strip(t).expr) { case TTypeExpr(m): var n = switch (m) { case TClassDecl(c): var k = c.get(); isKg(k) ? cn(k) : k.name == 'String' ? 'String' : k.name == 'Array' ? 'List' : oops('is ' + k.name); case TAbstract(c): switch (c.get().name) { case 'Int': 'int'; case 'Float': 'num'; case 'Bool': 'bool'; case q: oops('is ' + q); } case _: oops('is'); } '(${E(o)} is $n)'; case _: oops('is what'); }
  static function E(e:TypedExpr):String return switch (e.expr) {
    case TConst(TInt(i)): i < 0 ? '($i)' : '$i'; case TConst(TFloat(s)): s.indexOf('.') < 0 && s.toLowerCase().indexOf('e') < 0 ? s + '.0' : (s.charAt(s.length - 1) == '.' ? s + '0' : s.charAt(0) == '.' ? '0' + s : s);
    case TConst(TString(s)): str(s); case TConst(TBool(b)): b ? 'true' : 'false'; case TConst(TNull): 'null'; case TConst(TThis): 'this'; case TConst(TSuper): 'super';
    case TLocal(t): v(t); case TIdent(s): s == '__super__' ? 'super' : oops('ident ' + s);
    case TArray(a, i): 'hxGet(${E(a)}, ${E(i)})';
    case TBinop(OpAssign, l, r): '(${set(l, E(r))})';
    case TBinop(OpAssignOp(op), l, r): upd(l, function(x) return bin(op, l, r, l.t, x), false);
    case TBinop(op, a, b): bin(op, a, b, e.t);
    case TUnop(OpIncrement, post, x): upd(x, function(y) return '$y + 1', post); case TUnop(OpDecrement, post, x): upd(x, function(y) return '$y - 1', post);
    case TUnop(OpNot, _, x): '!${C(x)}'; case TUnop(OpNeg, _, x): '(-${E(x)})'; case TUnop(OpNegBits, _, x): '(~${E(x)})'; case TUnop(_, _, _): oops('unop');
    case TField(o, fa): field(o, fa);
    case TParenthesis(x), TMeta(_, x), TCast(x, _): E(x);
    case TObjectDecl(l): '<String, dynamic>{' + [for (x in l) str(x.name) + ': ' + E(x.expr)].join(', ') + '}';
    case TArrayDecl(l): '<dynamic>[' + L(l) + ']';
    case TCall(f, a): call(f, a);
    case TNew(c, _, a): var k = c.get(); isKg(k) ? '(${cn(k)}()..nw_${cn(k)}(${L(a)}))' : k.name == 'Array' ? '<dynamic>[]' : '${std(k)}(${L(a)})';
    case TFunction(f): '(${args(f)}) ${fbody(f)}';
    case TIf(c, a, b) if (b != null && !big(e)): '(${C(c)} ? ${E(a)} : ${E(b)})';
    case TThrow(x): 'hxThrow(${E(x)})';
    case TTypeExpr(m): oops('type');
    case TBlock([x]) if (!isStm(x)): E(x);
    case TBlock(_), TIf(_, _, _), TSwitch(_, _, _), TTry(_, _), TWhile(_, _, _), TFor(_, _, _): if (leaves(e)) Context.warning('DartGen: leaves a value ' , e.pos); '(() { ' + push(e, function(y) return isStm(y) ? S(y) : base(y.t) == 'Void' ? S(y) : 'return ' + E(y) + ';') + ' })()';
    case TVar(_, _), TReturn(_), TBreak, TContinue: oops('statement ' + e.expr.getName());
    case _: oops('expr ' + e.expr.getName());
  }
}
#end
