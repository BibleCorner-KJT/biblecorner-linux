// A robot taps through every game on the Dart copy of the engine, and pictures of some. KJT_ART: the folder with art, data and lang.
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kjt_games/games.dart';
import 'package:kjt_games/hx.dart';
import 'package:kjt_games/kjt_games.dart';
import 'dart:convert';
import 'dart:ui' as ui;

final dir = Platform.environment['KJT_ART']!;
String read(String n) => File('$dir/$n').existsSync() ? File('$dir/$n').readAsStringSync() : '';

class Host extends KjtHost {
  @override
  final String lang;
  final kept = <String, String>{};
  late final Map words = lang == 'en' ? {} : jsonDecode(read('lang/$lang.json'));
  int out = 0;
  Host(this.lang);
  @override
  String tr(String s) => words[s] ?? s;
  @override
  String get(String key) => kept[key] ?? '';
  @override
  void set(String key, String value) => kept[key] = value;
  final _texts = <String, String>{};
  @override
  String data(String name) => _texts.putIfAbsent(name, () {
        final a = read('data/$name-$lang.json'), b = a == '' ? read('data/$name.json') : a;
        return b == '' ? read('data/$name') : b;
      });
  @override
  String verse(String book, int chapter, int from, int to) => 'In the beginning God created the heaven and the earth';
  @override
  void exit() => out++;
  @override
  String? get font => 'Test';
}

/// Draws nothing: for the long walks.
class Blind implements kg_Pen {
  final Host h;
  final layers = <String>{};
  int worst = 0;
  String where = '';
  Blind(this.h);
  @override
  double width(s, size, bold) => (s ?? '').length * size * .52;
  @override
  double para(s, x, y, w, size, v, bold, at, show) => 20;
  @override
  bool img(a, b, c, d, e, f, g, i, j) => true;
  @override
  int imgW(n) => !n.contains('.') && !layers.contains(n) ? 0 : 600;
  @override
  int imgH(n) => imgW(n);
  @override
  void layer(n, w, hh) => layers.add(n);
  @override
  void drop(n) => layers.remove(n);
  @override
  String get(k) => h.get(k);
  @override
  void set(k, v) => h.set(k, v ?? '');
  @override
  String tr(s) => h.tr(s);
  @override
  String lang() => h.lang;
  @override
  String data(n) => h.data(n);
  @override
  String verse(a, b, c, d) => h.verse(a, b, c, d);
  @override
  String call(a, b) => '';
  @override
  void job(j) {
    final w = Stopwatch()..start();
    j.run();
    if (w.elapsedMilliseconds > worst) worst = w.elapsedMilliseconds;
  }

  @override
  void http(u, b, d) {}
  @override
  void write(a, b, c, d, e) {}
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

void main() {
  final only = Platform.environment['KJT_GAMES'] ?? '', steps = int.parse(Platform.environment['KJT_STEPS'] ?? '120'), langs = (Platform.environment['KJT_LANGS'] ?? 'en,ar').split(',');
  test('the robot', () {
    final errs = <String, int>{}, slow = <String, int>{};
    var taps = 0, runs = 0;
    for (final l in langs) {
      for (final g in [...kg_Games.all, ...kg_Games.pages]) {
        final id = g['id'] as String;
        if (only != '' && !only.split(',').contains(id)) continue;
        for (final lv in (g['levels'] as List).isEmpty ? [''] : ['easy', 'medium', 'hard']) {
          final r = Random(id.hashCode ^ lv.hashCode ^ l.hashCode), h = Host(l);
          var pen = Blind(h), z = [const Size(390, 800), const Size(800, 390), const Size(820, 1180)][runs++ % 3];
          hxTrace = (s) {
            final k = '$id ${s.replaceAll(RegExp(r'\s*\n\s*'), ' < ')}';
            errs.update(k.substring(0, min(700, k.length)), (v) => v + 1, ifAbsent: () => 1);
          };
          stderr.writeln('now $l $id $lv ${ProcessInfo.currentRss >> 20} MB');
          try {
            var a = kg_App()..nw_kg_App(pen);
            a.size(z.width, z.height, 0, 0);
            a.open(id, lv);
            for (var s = 0; s < steps; s++) {
              a.draw();
              final sp = a.spots as List;
              var x = r.nextDouble() * z.width, y = r.nextDouble() * z.height;
              if (r.nextInt(12) < 8 && sp.isNotEmpty) {
                final q = sp[r.nextInt(sp.length)];
                x = q['x'] + q['w'] * r.nextDouble();
                y = q['y'] + q['h'] * r.nextDouble();
              }
              a.down(x, y);
              taps++;
              if (r.nextInt(4) == 0) {
                final X = r.nextDouble() * z.width, Y = r.nextDouble() * z.height;
                for (var i = 1; i < 6; i++) {
                  a.move(x + (X - x) * i / 5, y + (Y - y) * i / 5);
                  a.draw();
                  a.tick(.016);
                }
                x = X;
                y = Y;
              }
              a.up(x, y);
              for (var i = 0; i < (r.nextInt(10) == 0 ? 60 : 3); i++) {
                a.tick(.05);
              }
              if (a.game == null) a.open(id, lv);
              if (r.nextInt(100) == 0) {
                a = kg_App()..nw_kg_App(pen = Blind(h)..worst = pen.worst);
                a.size(z.width, z.height, 0, 0);
                a.open(id, lv);
              }
            }
          } catch (e, t) {
            final k = '$id THROWN $e ${'$t'.replaceAll(RegExp(r'\s*\n\s*'), ' < ')}';
            errs.update(k.substring(0, min(700, k.length)), (v) => v + 1, ifAbsent: () => 1);
          }
          if (pen.worst > 60) slow['$id $lv'] = max(slow['$id $lv'] ?? 0, pen.worst);
        }
      }
    }
    // ignore: avoid_print
    print('ROBOT $runs runs, $taps taps, kinds of errors: ${errs.length}\nTHINKS (ms) $slow\n${errs.entries.map((e) => '${e.value}x ${e.key}').join('\n')}');
    expect(errs, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 20)));

  testWidgets('pictures', (t) async {
    await t.runAsync(() async {
      for (final f in ['/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', '/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf']) {
        if (File(f).existsSync()) await (FontLoader(f.contains('Emoji') ? 'Emoji' : 'Test')..addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())))).load();
      }
      for (final f in Directory('$dir/art').listSync().whereType<File>()) {
        await KjtArt.read(f.uri.pathSegments.last, f.readAsBytes());
      }
    });
    Directory('shots').createSync();
    for (final (id, l, z) in [('chess', 'en', const Size(390, 800)), ('chess', 'de', const Size(1000, 640)), ('chess', 'ar', const Size(390, 800)), ('tower', 'en', const Size(390, 800)), ('sail', 'en', const Size(390, 800)), ('tavli', 'en', const Size(390, 800)), ('sudoku', 'en', const Size(390, 800)), ('words', 'en', const Size(390, 800))]) {
      t.view.physicalSize = z * 2;
      t.view.devicePixelRatio = 2;
      final key = GlobalKey(), h = Host(l);
      await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: MediaQuery(data: MediaQueryData(size: z, devicePixelRatio: 2), child: RepaintBoundary(key: key, child: KjtGame(id, h, key: ValueKey('$id$l'), level: 'easy')))));
      Future<void> shot(String n) async {
        for (var i = 0; i < 40; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
        await t.runAsync(() async {
          final i = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1.5);
          File('shots/$id-$l-$n.png').writeAsBytesSync((await i.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
        });
      }

      await shot('a');
      final st = t.state<KjtGameState>(find.byType(KjtGame));
      // the first choice of the card, then a few touches
      for (var i = 0; i < 3 && st.app.card != null; i++) {
        st.app.key('Enter');
        await t.pump(const Duration(milliseconds: 300));
      }
      await shot('b');
      if (id == 'chess') {
        final g = st.app.game;
        await t.tapAt(Offset(z.width / 2, z.height / 2));
        await shot('c');
        expect(g, isNotNull);
      }
    }
    await t.pumpWidget(const SizedBox());
  });
}
