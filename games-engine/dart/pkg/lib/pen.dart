// The pen of the shared KJT games, for Flutter: what KJT Bible Corner has for Android (Canvas) and for Linux, Windows and Mac (cairo).
// Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
import 'dart:async';
import 'dart:math' as m;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'games.dart';

/// What the app around a game gives it. Everything stays on the device; the game itself never touches files or the internet.
abstract class KjtHost {
  /// The language, two letters.
  String get lang;

  /// A word of the game in this language, or the same word.
  String tr(String s);

  /// What is kept: read and write at once.
  String get(String key);
  void set(String key, String value);

  void sound(String name, double volume) {}
  void loop(String name, double volume) {}
  void still() {}

  /// A text of the games (games/data), or nothing.
  String data(String name) => '';
  String verse(String book, int chapter, int from, int to) => '';

  /// The game is left; a game is being played (full screen).
  void exit();
  void playing(bool on) {}
  void share(String s) {}

  /// Playing with a friend: only if the app offers it. Status 0: no internet.
  void http(String url, String body, void Function(int status, String body) done) => done(0, '');
  void write(String title, String was, int most, bool several, void Function(String) done) {}
  String call(String what, String arg) => '';
  String? get font => null;
}

/// The pictures of the games, read once.
class KjtArt {
  static final Map<String, ui.Image> pics = {};
  static Future<void> read(String name, Future<Uint8List> bytes) async {
    if (pics.containsKey(name)) return;
    final c = await ui.instantiateImageCodec(await bytes);
    pics[name] = (await c.getNextFrame()).image;
    c.dispose();
  }
}

class KjtPen implements kg_Pen {
  final KjtHost host;
  final void Function() again;
  double ratio;
  KjtPen(this.host, this.again, this.ratio);

  ui.Canvas? _c;
  ui.Canvas get c => _c!;
  double al = 1;
  final _als = <double>[];
  ui.Path _p = ui.Path();
  bool _has = false;
  final _layers = <String, (ui.Image, double)>{};
  final _stack = <(ui.Canvas?, double, List<double>, ui.PictureRecorder, String, int, int, double)>[];
  final _para = <String, TextPainter>{};
  bool gone = false;

  void on(ui.Canvas canvas) {
    _c = canvas;
    al = 1;
    _als.clear();
  }

  void dispose() {
    gone = true;
    for (final l in _layers.values) {
      l.$1.dispose();
    }
    _layers.clear();
    _forget();
  }

  void _forget() {
    for (final p in _para.values) {
      p.dispose();
    }
    _para.clear();
  }

  static double _d(dynamic v) => (v as num).toDouble();
  ui.Color _col(dynamic v) {
    final i = (v as int) & 0xffffffff;
    return ui.Color(al >= 1 ? i : (i & 0xffffff) | ((((i >> 24) & 255) * al).round() << 24));
  }

  @override
  void save() {
    c.save();
    _als.add(al);
  }

  @override
  void restore() {
    c.restore();
    al = _als.isEmpty ? 1 : _als.removeLast();
  }

  @override
  void move(x, y) => c.translate(_d(x), _d(y));
  @override
  void turn(a) => c.rotate(_d(a));
  @override
  void scale(x, y) => c.scale(x.abs() < 1e-4 ? 1e-4 : _d(x), y.abs() < 1e-4 ? 1e-4 : _d(y));
  @override
  void alpha(a) => al *= _d(a).clamp(0.0, 1.0);
  @override
  void begin() {
    _p = ui.Path();
    _has = false;
  }

  @override
  void to(x, y) {
    _p.moveTo(_d(x), _d(y));
    _has = true;
  }

  @override
  void line(x, y) => _has ? _p.lineTo(_d(x), _d(y)) : to(x, y);
  @override
  void quad(cx, cy, x, y) {
    if (!_has) to(cx, cy);
    _p.quadraticBezierTo(_d(cx), _d(cy), _d(x), _d(y));
  }

  @override
  void curve(ax, ay, bx, by, x, y) {
    if (!_has) to(ax, ay);
    _p.cubicTo(_d(ax), _d(ay), _d(bx), _d(by), _d(x), _d(y));
  }

  @override
  void arc(x, y, rx, ry, a0, a1) {
    if (rx <= 0 || ry <= 0) return;
    final r = ui.Rect.fromCenter(center: ui.Offset(_d(x), _d(y)), width: _d(rx) * 2, height: _d(ry) * 2);
    final s = _d(a1) - _d(a0);
    if (s.abs() > 6.28) {
      _p.addOval(r);
    } else {
      _p.arcTo(r, _d(a0), s, !_has);
    }
    _has = true;
  }

  @override
  void close() => _p.close();
  @override
  void round(x, y, w, h, r) {
    final b = ui.Rect.fromLTWH(_d(x), _d(y), _d(w), _d(h)), q = m.min(_d(r), m.min(_d(w) / 2, _d(h) / 2));
    q <= .1 ? _p.addRect(b) : _p.addRRect(ui.RRect.fromRectAndRadius(b, ui.Radius.circular(q)));
    _has = true;
  }

  ui.Path _rule(dynamic eo) => _p..fillType = eo == true ? ui.PathFillType.evenOdd : ui.PathFillType.nonZero;
  @override
  void clip(evenOdd) => c.clipPath(ui.Path.from(_rule(evenOdd)));
  @override
  void fill(v, evenOdd) => c.drawPath(_rule(evenOdd), ui.Paint()..color = _col(v));
  @override
  void stroke(v, w) => c.drawPath(
      _p,
      ui.Paint()
        ..color = _col(v)
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = _d(w)
        ..strokeCap = ui.StrokeCap.round
        ..strokeJoin = ui.StrokeJoin.round);
  @override
  void grad(radial, x0, y0, x1, y1, cols, stops, evenOdd) {
    final cc = [for (final k in cols) _col(k)], ss = [for (final s in stops) _d(s)], a = ui.Offset(_d(x0), _d(y0));
    c.drawPath(_rule(evenOdd), ui.Paint()..shader = radial == true ? ui.Gradient.radial(a, m.max(.01, _d(x1)), cc, ss) : ui.Gradient.linear(a, ui.Offset(_d(x1), _d(y1)), cc, ss));
  }

  // words
  TextDirection get _dir => const {'ar', 'fa', 'ur'}.contains(host.lang) ? TextDirection.rtl : TextDirection.ltr;
  TextPainter _words(String s, double size, bool bold, ui.Color col, {double? width, int at = 0, double halo = 0}) {
    final k = '${col.toARGB32()}|$size|$bold|${width?.round()}|$at|$halo|$s';
    final had = _para.remove(k);
    if (had != null) return _para[k] = had;
    if (_para.length > 500) _para.remove(_para.keys.first)!.dispose();
    return _para[k] = TextPainter(
        textDirection: _dir,
        textAlign: width == null ? TextAlign.left : at == 0 ? TextAlign.center : at < 0 ? TextAlign.start : TextAlign.end,
        text: TextSpan(
            text: s,
            style: TextStyle(
                fontFamily: host.font,
                fontSize: size,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                height: width == null ? null : 1.3,
                color: halo > 0 ? null : col,
                foreground: halo > 0
                    ? (ui.Paint()
                      ..style = ui.PaintingStyle.stroke
                      ..strokeJoin = ui.StrokeJoin.round
                      ..strokeWidth = halo
                      ..color = col)
                    : null)))
      ..layout(minWidth: width ?? 0, maxWidth: width ?? double.infinity);
  }

  @override
  void text(s, x, y, size, v, bold, at, halo, haloW) {
    if (s == null || s == '' || size < 1) return;
    final t = _words(s, _d(size), bold == true, _col(v)), X = _d(x) - (at == 0 ? t.width / 2 : at > 0 ? t.width : 0);
    final o = ui.Offset(X, _d(y) + _d(size) * .36 - t.computeDistanceToActualBaseline(TextBaseline.alphabetic));
    if (haloW > 0) _words(s, _d(size), bold == true, _col(halo), halo: _d(haloW)).paint(c, o);
    t.paint(c, o);
  }

  static const _ink = ui.Color(0xff000000);
  @override
  double width(s, size, bold) => s == null || s == '' ? 0 : _words(s, _d(size), bold == true, _ink).width;
  @override
  double para(s, x, y, w, size, v, bold, at, show) {
    if (s == null || s == '') return 0;
    final t = _words(s, _d(size), bold == true, show == true ? _col(v) : _ink, width: m.max(10, _d(w).floorToDouble()), at: at);
    if (show == true) t.paint(c, ui.Offset(_d(x), _d(y)));
    return t.height;
  }

  // pictures
  (ui.Image, double)? _img(String n) {
    final l = _layers[n], p = KjtArt.pics[n];
    return l ?? (p == null ? null : (p, 1.0));
  }

  @override
  bool img(name, sx, sy, sw, sh, x, y, w, h) {
    final b = _img(name);
    if (b == null) return false;
    if (w <= 0 || h <= 0 || sw <= 0 || sh <= 0) return true;
    final q = b.$2;
    c.drawImageRect(
        b.$1,
        ui.Rect.fromLTWH(_d(sx) * q, _d(sy) * q, _d(sw) * q, _d(sh) * q),
        ui.Rect.fromLTWH(_d(x), _d(y), _d(w), _d(h)),
        ui.Paint()
          ..filterQuality = ui.FilterQuality.medium
          ..color = ui.Color.fromRGBO(0, 0, 0, al.clamp(0, 1)));
    return true;
  }

  @override
  int imgW(name) => (_img(name)?.$1.width ?? 0) ~/ (_img(name)?.$2 ?? 1);
  @override
  int imgH(name) => (_img(name)?.$1.height ?? 0) ~/ (_img(name)?.$2 ?? 1);
  @override
  void layer(name, w, h) {
    final q = m.min(ratio, 2600 / m.max(1, m.max<int>(w, h))), r = ui.PictureRecorder(), k = ui.Canvas(r)..scale(q, q);
    _stack.add((_c, al, [..._als], r, name, m.max(1, (w * q).toInt()), m.max(1, (h * q).toInt()), q));
    _c = k;
    al = 1;
    _als.clear();
  }

  @override
  void layerEnd() {
    final (was, a, als, r, name, w, h, q) = _stack.removeLast();
    final p = r.endRecording();
    drop(name);
    _layers[name] = (p.toImageSync(w, h), q);
    p.dispose();
    _c = was;
    al = a;
    _als
      ..clear()
      ..addAll(als);
  }

  @override
  void drop(name) {
    final l = _layers.remove(name);
    // it may still be on its way to the screen
    if (l != null) WidgetsBinding.instance.addPostFrameCallback((_) => l.$1.dispose());
  }

  // everything else
  @override
  void play(name, vol) => host.sound(name, _d(vol));
  @override
  void loop(name, vol) => host.loop(name, _d(vol));
  @override
  void still() => host.still();
  @override
  String get(key) => host.get(key);
  @override
  void set(key, v) => host.set(key, v ?? '');
  @override
  String tr(s) => host.tr(s);
  @override
  String lang() => host.lang;
  @override
  String data(name) => host.data(name);
  @override
  String verse(book, ch, a, b) => host.verse(book, ch, a, b);
  @override
  void exit() => scheduleMicrotask(host.exit);
  @override
  void playing(on) => host.playing(on == true);
  @override
  void share(s) => host.share(s);
  @override
  void http(url, body, done) => host.http(url, body ?? '', (s, b) {
        if (gone) return;
        done.got(s, b);
        again();
      });
  @override
  void write(title, was, max, multi, done) => host.write(title, was ?? '', max, multi == true, (s) {
        if (gone) return;
        done.got(1, s);
        again();
      });
  @override
  String call(what, arg) => host.call(what, arg ?? '');

  /// A moment later, so that the last move is on the screen before the game thinks.
  @override
  void job(j) => Timer(const Duration(milliseconds: 40), () {
        if (gone) return;
        j.run();
        again();
      });
}
