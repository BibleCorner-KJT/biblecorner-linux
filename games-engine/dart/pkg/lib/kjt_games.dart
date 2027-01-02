// One shared KJT game on the screen. Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'games.dart';
import 'pen.dart';
export 'pen.dart' show KjtArt, KjtHost;

class KjtGame extends StatefulWidget {
  /// The game (chess), and a level (easy, medium, hard) or none: the last one.
  final String id, level;
  final KjtHost host;
  const KjtGame(this.id, this.host, {super.key, this.level = ''});
  @override
  State<KjtGame> createState() => KjtGameState();
}

class KjtGameState extends State<KjtGame> with SingleTickerProviderStateMixin {
  final _frame = ValueNotifier(0), _keys = FocusNode(debugLabel: 'game');
  late final KjtPen pen = KjtPen(widget.host, () => _frame.value++, 2);
  late final kg_App app = kg_App()..nw_kg_App(pen);
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  Size? _size;
  final _fingers = <int, Offset>{};
  double _apart = 0;
  bool _two = false;

  void _tick(Duration t) {
    final dt = (t - _last).inMicroseconds / 1e6;
    _last = t;
    if (_size != null && app.tick(dt.clamp(0.0, .25)) == true) _frame.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    app.game?.leave();
    app.game = null;
    widget.host.still();
    pen.dispose();
    _frame.dispose();
    _keys.dispose();
    super.dispose();
  }

  /// The back button: true when the game took it.
  bool back() => app.back() == true;

  void _measure(Size z, EdgeInsets e) {
    if (z == _size || z.isEmpty) return;
    final first = _size == null;
    _size = z;
    app.size(z.width, z.height, e.top, e.bottom);
    if (first) {
      app.open(widget.id, widget.level);
      _ticker.start();
    }
  }

  static final _names = {
    LogicalKeyboardKey.arrowLeft: 'ArrowLeft', LogicalKeyboardKey.arrowRight: 'ArrowRight', LogicalKeyboardKey.arrowUp: 'ArrowUp', LogicalKeyboardKey.arrowDown: 'ArrowDown',
    LogicalKeyboardKey.enter: 'Enter', LogicalKeyboardKey.backspace: 'Backspace', LogicalKeyboardKey.delete: 'Backspace', LogicalKeyboardKey.pageDown: 'PageDown', LogicalKeyboardKey.pageUp: 'PageUp'};

  @override
  Widget build(BuildContext context) {
    final q = MediaQuery.of(context);
    pen.ratio = q.devicePixelRatio;
    return LayoutBuilder(builder: (_, b) {
      _measure(b.biggest, q.padding);
      return Focus(
          focusNode: _keys,
          autofocus: true,
          onKeyEvent: (_, e) {
            if (e is KeyUpEvent) return KeyEventResult.ignored;
            final ch = e.character, k = _names[e.logicalKey] ?? (ch != null && ch.runes.first >= 32 ? ch : null);
            return k != null && app.key(k) == true ? KeyEventResult.handled : KeyEventResult.ignored;
          },
          child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) {
                final p = e.localPosition;
                _fingers[e.pointer] = p;
                if (_fingers.length == 1) {
                  _two = false;
                  app.down(p.dx, p.dy);
                } else {
                  _two = true;
                  app.move(-999.0, -999.0);
                  app.up(-999.0, -999.0);
                  _apart = (_fingers.values.first - _fingers.values.last).distance;
                }
              },
              onPointerMove: (e) {
                if (!_fingers.containsKey(e.pointer)) return;
                _fingers[e.pointer] = e.localPosition;
                if (!_two) return app.move(e.localPosition.dx, e.localPosition.dy);
                if (_fingers.length < 2) return;
                final a = _fingers.values.first, z = _fingers.values.last, n = (a - z).distance, mid = (a + z) / 2;
                if (_apart > 10 && n > 10) app.pinch(n / _apart, mid.dx, mid.dy);
                _apart = n;
              },
              onPointerUp: (e) {
                if (_fingers.remove(e.pointer) != null && !_two) app.up(e.localPosition.dx, e.localPosition.dy);
              },
              onPointerCancel: (e) {
                if (_fingers.remove(e.pointer) == null || _two) return;
                app.move(-999.0, -999.0);
                app.up(-999.0, -999.0);
              },
              onPointerSignal: (e) {
                if (e is! PointerScrollEvent) return;
                final p = e.localPosition;
                app.wants(p.dx, p.dy) == true ? app.pinch(e.scrollDelta.dy < 0 ? 1.12 : 1 / 1.12, p.dx, p.dy) : app.wheel(e.scrollDelta.dy);
              },
              child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _Picture(this)))));
    });
  }
}

class _Picture extends CustomPainter {
  final KjtGameState s;
  _Picture(this.s) : super(repaint: s._frame);
  @override
  void paint(Canvas canvas, Size size) {
    if (s.pen.gone) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    s.pen.on(canvas);
    s.app.draw();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Picture old) => true;
}
