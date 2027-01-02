// What the shared games of KJT expect from their own language (Haxe), in Dart.
// Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
// ignore_for_file: type=lint
import 'dart:convert';
import 'dart:math' as m;

String hxStr(dynamic v) {
  if (v is String) return v;
  if (v is double) {
    if (v.isNaN) return 'NaN';
    if (v == double.infinity) return 'Infinity';
    if (v == double.negativeInfinity) return '-Infinity';
    return v == v.truncateToDouble() && v.abs() < 1e15 ? v.toInt().toString() : v.toString();
  }
  if (v is List) return '[${v.map(hxStr).join(',')}]';
  if (v is Map) return '{${v.entries.map((e) => '${e.key} : ${hxStr(e.value)}').join(', ')}}';
  return '$v';
}

dynamic hxAdd(dynamic a, dynamic b) => a is num && b is num ? a + b : hxStr(a) + hxStr(b);
dynamic hxMod(dynamic a, dynamic b) => b == 0 ? double.nan : (a as num).remainder(b as num);
int hxShl(dynamic a, dynamic b) => ((a as int) << (b as int)).toSigned(32);
dynamic hxPost(dynamic old, dynamic _) => old;
Never hxThrow(dynamic e) => throw e;
dynamic hxGet(dynamic a, dynamic i) => i < 0 || i >= a.length ? null : a[i];
dynamic hxSet(dynamic a, dynamic i, dynamic v) {
  final l = a as List;
  if (i < 0 || i > l.length + 100000) throw 'index $i of ${l.length}';
  while (l.length <= i) {
    l.add(null);
  }
  return l[i] = v;
}

dynamic hxField(dynamic o, String n) {
  if (o is Map) return o[n];
  if (n == 'length') return o.length;
  throw 'no field $n of $o';
}

dynamic hxPut(dynamic o, String n, dynamic v) => (o as Map)[n] = v;
dynamic hxCall(dynamic o, String n, List a) => Function.apply(hxField(o, n), a);
dynamic hxBind(dynamic o, String n) => ([dynamic a, dynamic b]) => throw 'bind $n';

class HxIter {
  final List l;
  int i = 0;
  HxIter(this.l);
  bool hasNext() => i < l.length;
  dynamic next() => l[i++];
}

class HxStd {

  static String string(dynamic v) => hxStr(v);
  static final _i = RegExp(r'^\s*([+-]?)(0[xX][0-9a-fA-F]+|\d+)'), _f = RegExp(r'^\s*[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?');
  static dynamic parseInt(dynamic s) {
    final q = s == null ? null : _i.firstMatch(s as String);
    if (q == null) return null;
    final n = q[2]!, v = n.length > 2 && (n[1] == 'x' || n[1] == 'X') ? num.parse(n) : num.parse(n);
    return q[1] == '-' ? -v : v;
  }

  static double parseFloat(dynamic s) {
    final q = s == null ? null : _f.firstMatch(s as String);
    return q == null ? double.nan : double.parse(q[0]!.trim());
  }

  static int random(dynamic n) => n <= 1 ? 0 : HxMath._r.nextInt(n);
}

class HxMath {
  static final _r = m.Random();
  static const double PI = m.pi, NaN = double.nan, POSITIVE_INFINITY = double.infinity, NEGATIVE_INFINITY = double.negativeInfinity;
  static double sin(dynamic v) => m.sin(v);
  static double cos(dynamic v) => m.cos(v);
  static double tan(dynamic v) => m.tan(v);
  static double asin(dynamic v) => m.asin(v);
  static double acos(dynamic v) => m.acos(v);
  static double atan(dynamic v) => m.atan(v);
  static double atan2(dynamic y, dynamic x) => m.atan2(y, x);
  static double exp(dynamic v) => m.exp(v);
  static double log(dynamic v) => m.log(v);
  static double sqrt(dynamic v) => m.sqrt(v);
  static double pow(dynamic a, dynamic b) => m.pow((a as num).toDouble(), b).toDouble();
  static double random() => _r.nextDouble();
  static bool isNaN(dynamic v) => (v as num).isNaN;
  static bool isFinite(dynamic v) => (v as num).isFinite;
  static dynamic abs(dynamic v) => (v as num).abs();
  static dynamic min(dynamic a, dynamic b) => a < b ? a : b;
  static dynamic max(dynamic a, dynamic b) => a > b ? a : b;
  static int floor(dynamic v) => (v as num).isFinite ? v.floor() : 0;
  static int ceil(dynamic v) => (v as num).isFinite ? v.ceil() : 0;
  static int round(dynamic v) => (v as num).isFinite ? (v + .5).floor() : 0;
  static double ffloor(dynamic v) => (v as num).floorToDouble();
  static double fceil(dynamic v) => (v as num).ceilToDouble();
  static double fround(dynamic v) => (v + .5).floorToDouble();
}

class HxString {
  static String fromCharCode(dynamic c) => String.fromCharCode(c);
}

class HxStr {
  static String toUpperCase(dynamic s) => s.toUpperCase();
  static String toLowerCase(dynamic s) => s.toLowerCase();
  static String charAt(dynamic s, dynamic i) => i < 0 || i >= s.length ? '' : s[i];
  static dynamic charCodeAt(dynamic s, dynamic i) => i < 0 || i >= s.length ? null : s.codeUnitAt(i);
  static int indexOf(dynamic s, dynamic q, [dynamic from]) => from != null && from > s.length ? -1 : s.indexOf(q, from == null || from < 0 ? 0 : from);
  static int lastIndexOf(dynamic s, dynamic q, [dynamic from]) => from == null ? s.lastIndexOf(q) : s.lastIndexOf(q, from);
  static List<dynamic> split(dynamic s, dynamic by) => <dynamic>[...(s as String).split(by as String)];
  static String substr(dynamic s, dynamic p, [dynamic n]) {
    final int l = s.length;
    int a = p < 0 ? m.max<int>(0, l + (p as int)) : p;
    if (a >= l) return '';
    int b = n == null ? l : n < 0 ? l + (n as int) : a + (n as int);
    if (b > l) b = l;
    return b <= a ? '' : s.substring(a, b);
  }

  static String substring(dynamic s, dynamic a, [dynamic b]) {
    final int l = s.length;
    int x = (a as int).clamp(0, l), y = b == null ? l : (b as int).clamp(0, l);
    return x > y ? s.substring(y, x) : s.substring(x, y);
  }

  
}

class HxArr {
  static int push(dynamic a, dynamic v) {
    (a as List).add(v);
    return a.length;
  }

  static dynamic pop(dynamic a) => a.isEmpty ? null : a.removeLast();
  static dynamic shift(dynamic a) => a.isEmpty ? null : a.removeAt(0);
  static void unshift(dynamic a, dynamic v) => a.insert(0, v);
  static void insert(dynamic a, dynamic i, dynamic v) {
    final int l = a.length;
    a.insert((i < 0 ? i + l : i).clamp(0, l).toInt(), v);
  }

  static bool remove(dynamic a, dynamic v) {
    final i = (a as List).indexOf(v);
    if (i < 0) return false;
    a.removeAt(i);
    return true;
  }

  static int indexOf(dynamic a, dynamic v, [dynamic from]) => (a as List).indexOf(v, from ?? 0);
  static int lastIndexOf(dynamic a, dynamic v, [dynamic from]) => (a as List).lastIndexOf(v, from);
  static bool contains(dynamic a, dynamic v) => (a as List).contains(v);
  static List<dynamic> copy(dynamic a) => <dynamic>[...a];
  static List<dynamic> concat(dynamic a, dynamic b) => <dynamic>[...a, ...b];
  static String join(dynamic a, dynamic s) => (a as List).map(hxStr).join(s);
  static List<dynamic> map(dynamic a, dynamic f) => <dynamic>[for (final x in a) f(x)];
  static List<dynamic> filter(dynamic a, dynamic f) => <dynamic>[for (final x in a) if (f(x) == true) x];
  static void reverse(dynamic a) => (a as List).setAll(0, a.reversed.toList());
  static void resize(dynamic a, dynamic n) {
    while (a.length > n) {
      a.removeLast();
    }
    while (a.length < n) {
      a.add(null);
    }
  }

  static List<dynamic> slice(dynamic a, dynamic p, [dynamic e]) {
    final int l = a.length;
    int x = p < 0 ? m.max<int>(0, l + (p as int)) : p, y = e == null ? l : e < 0 ? l + (e as int) : m.min<int>(l, e);
    return x >= y ? <dynamic>[] : <dynamic>[...a.sublist(x, y)];
  }

  static List<dynamic> splice(dynamic a, dynamic p, dynamic n) {
    final int l = a.length;
    int x = p < 0 ? m.max<int>(0, l + (p as int)) : m.min<int>(p, l), y = m.min<int>(l, x + (n < 0 ? 0 : n as int));
    final r = <dynamic>[...a.sublist(x, y)];
    a.removeRange(x, y);
    return r;
  }

  /// Equal ones keep their order, as on the other systems.
  static void sort(dynamic a, dynamic f) {
    final l = [for (var i = 0; i < a.length; i++) (i, a[i])];
    l.sort((x, y) {
      final num q = f(x.$2, y.$2);
      return q != 0 ? (q < 0 ? -1 : 1) : x.$1 - y.$1;
    });
    for (var i = 0; i < l.length; i++) {
      a[i] = l[i].$2;
    }
  }

  static HxIter iterator(dynamic a) => HxIter(a);
}

class HxMap {
  final Map<dynamic, dynamic> h = {};
  dynamic get(dynamic k) => h[k];
  dynamic set(dynamic k, dynamic v) => h[k] = v;
  bool exists(dynamic k) => h.containsKey(k);
  bool remove(dynamic k) {
    final r = h.containsKey(k);
    h.remove(k);
    return r;
  }

  void clear() => h.clear();
  HxIter keys() => HxIter([...h.keys]);
  HxIter iterator() => HxIter([...h.values]);
  HxIter keyValueIterator() => HxIter([for (final e in h.entries) <String, dynamic>{'key': e.key, 'value': e.value}]);
  dynamic copy() => HxMap()..h.addAll(h);
  @override
  String toString() => hxStr(h);
}

class HxStringMap extends HxMap {}

class HxIntMap extends HxMap {}

class HxObjectMap extends HxMap {}

class HxReflect {
  static dynamic field(dynamic o, dynamic n) => o is Map ? o[n] : null;
  static void setField(dynamic o, dynamic n, dynamic v) => o[n] = v;
  static bool hasField(dynamic o, dynamic n) => o is Map && o.containsKey(n);
  static bool deleteField(dynamic o, dynamic n) {
    final r = hasField(o, n);
    if (r) o.remove(n);
    return r;
  }

  static List<dynamic> fields(dynamic o) => o is Map ? <dynamic>[...o.keys] : <dynamic>[];
  static int compare(dynamic a, dynamic b) => a == b ? 0 : (a as Comparable).compareTo(b) < 0 ? -1 : 1;
  static bool isFunction(dynamic f) => f is Function;
}

class HxStringTools {
  static String replace(dynamic s, dynamic a, dynamic b) => a == '' ? (s as String).split('').join(b) : (s as String).replaceAll(a as String, b);
  static String trim(dynamic s) => s.trim();
  static String ltrim(dynamic s) => s.trimLeft();
  static String rtrim(dynamic s) => s.trimRight();
  static bool startsWith(dynamic s, dynamic q) => s.startsWith(q);
  static bool endsWith(dynamic s, dynamic q) => s.endsWith(q);
  static bool contains(dynamic s, dynamic q) => s.contains(q);
  static String lpad(dynamic s, dynamic c, dynamic n) => s.padLeft(n, c);
  static String rpad(dynamic s, dynamic c, dynamic n) => s.padRight(n, c);
  static int unsafeCodeAt(dynamic s, dynamic i) => s.codeUnitAt(i);
  static dynamic fastCodeAt(dynamic s, dynamic i) => i < s.length ? s.codeUnitAt(i) : -1;
  static String urlEncode(dynamic s) => Uri.encodeComponent(s);
  static String urlDecode(dynamic s) => Uri.decodeComponent(s);
  static String hex(dynamic v, [dynamic n]) => (v & 0xffffffff).toRadixString(16).toUpperCase().padLeft(n ?? 0, '0');
  static String htmlEscape(dynamic s, [dynamic q]) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
}

class HxStringBuf {
  final StringBuffer b = StringBuffer();
  void add(dynamic v) => b.write(hxStr(v));
  void addChar(dynamic c) => b.writeCharCode(c);
  int get length => b.length;
  @override
  String toString() => b.toString();
}

class HxLambda {
  static bool exists(dynamic a, dynamic f) => (a as List).any((x) => f(x) == true);
  static bool foreach(dynamic a, dynamic f) => (a as List).every((x) => f(x) == true);
  static bool has(dynamic a, dynamic v) => (a as List).contains(v);
  static dynamic find(dynamic a, dynamic f) => (a as List).firstWhere((x) => f(x) == true, orElse: () => null);
  static int count(dynamic a, [dynamic f]) => f == null ? a.length : (a as List).where((x) => f(x) == true).length;
}

class HxEReg {
  final RegExp r;
  final bool g;
  Match? w;
  HxEReg(String s, String o) : r = RegExp(s, caseSensitive: !o.contains('i'), multiLine: o.contains('m'), unicode: true), g = o.contains('g');
  bool match(dynamic s) => (w = r.firstMatch(s)) != null;
  dynamic matched(dynamic n) => w!.group(n);
  Map<String, dynamic> matchedPos() => <String, dynamic>{'pos': w!.start, 'len': w!.end - w!.start};
  String replace(dynamic s, dynamic by) {
    String put(Match q) => (by as String).replaceAllMapped(RegExp(r'\$(\$|\d)'), (k) => k[1] == r'$' ? r'$' : q.group(int.parse(k[1]!)) ?? '');
    return g ? (s as String).replaceAllMapped(r, put) : (s as String).replaceFirstMapped(r, put);
  }

  List<dynamic> split(dynamic s) {
    if (g) return <dynamic>[...(s as String).split(r)];
    final q = r.firstMatch(s);
    return q == null ? <dynamic>[s] : <dynamic>[s.substring(0, q.start), s.substring(q.end)];
  }
}

class HxDate {
  final DateTime d;
  HxDate(dynamic y, dynamic mo, dynamic da, dynamic h, dynamic mi, dynamic s) : d = DateTime(y, mo + 1, da, h, mi, s);
  HxDate.of(this.d);
  static HxDate now() => HxDate.of(DateTime.now());
  static HxDate fromTime(dynamic t) => HxDate.of(DateTime.fromMillisecondsSinceEpoch((t as num).round()));
  double getTime() => d.millisecondsSinceEpoch.toDouble();
  int getFullYear() => d.year;
  int getMonth() => d.month - 1;
  int getDate() => d.day;
  int getDay() => d.weekday % 7;
  int getHours() => d.hour;
  int getMinutes() => d.minute;
  int getSeconds() => d.second;
  String _2(int v) => v.toString().padLeft(2, '0');
  @override
  String toString() => '${d.year}-${_2(d.month)}-${_2(d.day)} ${_2(d.hour)}:${_2(d.minute)}:${_2(d.second)}';
}

class HxSys {
  static double time() => DateTime.now().microsecondsSinceEpoch / 1e6;
}

/// What went wrong goes to whoever listens (the tests); nothing is written down.
void Function(String)? hxTrace;

class HxLog {
  static void trace(dynamic v, [dynamic _]) => hxTrace?.call(hxStr(v));
}

class HxException {
  final dynamic value;
  HxException(this.value);
  static HxException caught(dynamic e) => e is HxException ? e : HxException(e);
  String details() => value is Error ? '$value\n${(value as Error).stackTrace}' : '$value';
  dynamic unwrap() => value;
  String get_message() => '$value';
  @override
  String toString() => '$value';
}

class HxJsonParser {
  final String s;
  HxJsonParser(dynamic v) : s = v;
  dynamic doParse() => jsonDecode(s);
}

class HxJsonPrinter {
  static String print(dynamic v, [dynamic _, dynamic __]) => jsonEncode(_clean(v));
  static dynamic _clean(dynamic v) => v is double ? (!v.isFinite ? null : v == v.truncateToDouble() && v.abs() < 1e15 ? v.toInt() : v)
      : v is List ? [for (final x in v) _clean(x)]
      : v is Map ? {for (final e in v.entries) if (e.value is! Function) e.key: _clean(e.value)}
      : v is HxMap ? {for (final e in v.h.entries) '${e.key}': _clean(e.value)}
      : v == null || v is num || v is String || v is bool ? v : '$v';
}

int hxInt(dynamic v) => v is int ? v : (v as num).isFinite ? v.truncate() : 0;
