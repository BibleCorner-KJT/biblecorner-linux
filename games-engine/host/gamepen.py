# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.81: the games' pen for Linux and Mac: cairo draws, Pango writes. The games themselves (games.py) are the same code
as on Android, compiled from one source (games/src). No web page is used."""
import cairo, math, os, gi
gi.require_version('Pango', '1.0'); gi.require_version('PangoCairo', '1.0'); gi.require_version('GdkPixbuf', '2.0')
from gi.repository import Pango, PangoCairo, GdkPixbuf

_imgs = {}
_fonts = {}


def _rgba(c):
    c &= 0xffffffff
    return ((c >> 16) & 255) / 255, ((c >> 8) & 255) / 255, (c & 255) / 255, (c >> 24) / 255


class Pen:
    """draws on self.c (a cairo context), set by whoever shows the game"""
    def __init__(self, folder, rtl=False, font='sans'):
        self.c = None; self.folder = folder; self._rtl = rtl; self.font = font; self.stack = []; self.al = 1.0; self.als = []; self.layers = {}; self.px = 1.0
        self._lay = {}; self._m = cairo.Context(cairo.ImageSurface(cairo.Format.A8, 1, 1)); self._ml = PangoCairo.create_layout(self._m)

    def save(self): self.c.save(); self.als.append(self.al)
    def restore(self): self.c.restore(); self.al = self.als.pop()
    def move(self, x, y): self.c.translate(x, y)
    def turn(self, a): self.c.rotate(a)
    def scale(self, x, y): self.c.scale(x if abs(x) > 1e-4 else 1e-4, y if abs(y) > 1e-4 else 1e-4)
    def alpha(self, a): self.al *= max(0.0, min(1.0, a))
    def begin(self): self.c.new_path()
    def to(self, x, y): self.c.move_to(x, y)
    def line(self, x, y): self.c.line_to(x, y)

    def quad(self, cx, cy, x, y):
        c = self.c
        if not c.has_current_point():
            c.move_to(cx, cy)
        a, b = c.get_current_point(); c.curve_to(a + (cx - a) * 2 / 3, b + (cy - b) * 2 / 3, x + (cx - x) * 2 / 3, y + (cy - y) * 2 / 3, x, y)

    def curve(self, ax, ay, bx, by, x, y): self.c.curve_to(ax, ay, bx, by, x, y)

    def arc(self, x, y, rx, ry, a0, a1):
        c = self.c
        if abs(a1 - a0) > 6.28:
            c.new_sub_path()
        if rx <= 0 or ry <= 0:
            return
        if rx == ry:
            (c.arc if a1 >= a0 else c.arc_negative)(x, y, rx, a0, a1); return
        m = c.get_matrix(); c.translate(x, y); c.scale(rx, ry); (c.arc if a1 >= a0 else c.arc_negative)(0, 0, 1, a0, a1); c.set_matrix(m)

    def close(self): self.c.close_path()

    def round(self, x, y, w, h, r):
        c = self.c; r = min(r, w / 2, h / 2)
        if r <= 0.1:
            c.rectangle(x, y, w, h); return
        p = math.pi; c.new_sub_path(); c.arc(x + w - r, y + r, r, -p / 2, 0); c.arc(x + w - r, y + h - r, r, 0, p / 2); c.arc(x + r, y + h - r, r, p / 2, p); c.arc(x + r, y + r, r, p, 1.5 * p); c.close_path()

    def _rule(self, eo): self.c.set_fill_rule(cairo.FillRule.EVEN_ODD if eo else cairo.FillRule.WINDING)
    def clip(self, eo): self._rule(eo); self.c.clip_preserve()

    def fill(self, col, eo):
        r, g, b, a = _rgba(col); self._rule(eo); self.c.set_source_rgba(r, g, b, a * self.al); self.c.fill_preserve()

    def stroke(self, col, w):
        r, g, b, a = _rgba(col); c = self.c; c.set_source_rgba(r, g, b, a * self.al); c.set_line_width(w); c.set_line_cap(cairo.LineCap.ROUND); c.set_line_join(cairo.LineJoin.ROUND); c.stroke_preserve()

    def grad(self, radial, x0, y0, x1, y1, cols, stops, eo):
        g = cairo.RadialGradient(x0, y0, 0, x0, y0, x1) if radial else cairo.LinearGradient(x0, y0, x1, y1)
        for k, s in zip(cols, stops):
            r, gg, b, a = _rgba(k); g.add_color_stop_rgba(s, r, gg, b, a * self.al)
        self._rule(eo); self.c.set_source(g); self.c.fill_preserve()

    # words
    def _fd(self, size, bold):
        k = (round(size * 4), bold); f = _fonts.get(k)
        if f is None:
            f = Pango.FontDescription.from_string(self.font); f.set_absolute_size(max(1, k[0]) / 4 * Pango.SCALE); f.set_weight(Pango.Weight.BOLD if bold else Pango.Weight.NORMAL); _fonts[k] = f
        return f

    def _layout(self, s, size, bold, w=0, al=0):
        k = (s, round(size * 4), bold, round(w), al); l = self._lay.get(k)
        if l is None:
            if len(self._lay) > 900:
                self._lay.clear()
            l = PangoCairo.create_layout(self._m); l.set_font_description(self._fd(size, bold))
            if w:
                l.set_width(int(w * Pango.SCALE)); l.set_wrap(Pango.WrapMode.WORD_CHAR); l.set_alignment(Pango.Alignment.CENTER if al == 0 else (Pango.Alignment.LEFT if al < 0 else Pango.Alignment.RIGHT)); l.set_line_spacing(1.12)
            l.set_text(s, -1); self._lay[k] = l
        return l

    def text(self, s, x, y, size, col, bold, al, halo, hw):
        if not s or size < 1:
            return
        l = self._layout(s, size, bold); i, lo = l.get_extents(); w = lo.width / Pango.SCALE; base = l.get_baseline() / Pango.SCALE
        c = self.c; c.save(); c.translate(x - (w / 2 if al == 0 else w if al > 0 else 0), y - base + size * .36)
        if hw > 0:
            r, g, b, a = _rgba(halo); c.new_path(); PangoCairo.layout_path(c, l); c.set_source_rgba(r, g, b, a * self.al); c.set_line_width(hw); c.set_line_join(cairo.LineJoin.ROUND); c.stroke()
        r, g, b, a = _rgba(col)
        if self.al < .98:
            c.push_group(); c.set_source_rgba(r, g, b, a); c.move_to(0, 0); PangoCairo.show_layout(c, l); c.pop_group_to_source(); c.paint_with_alpha(self.al)
        else:
            c.set_source_rgba(r, g, b, a); c.move_to(0, 0); PangoCairo.show_layout(c, l)
        c.restore(); c.new_path()

    def width(self, s, size, bold):
        return self._layout(s, size, bold).get_extents()[1].width / Pango.SCALE if s else 0.0

    def para(self, s, x, y, w, size, col, bold, al, show):
        if not s:
            return 0.0
        l = self._layout(s, size, bold, max(10, w), al)
        if show:
            r, g, b, a = _rgba(col); c = self.c; c.save(); c.translate(x, y); c.move_to(0, 0); c.set_source_rgba(r, g, b, a * self.al); PangoCairo.show_layout(c, l); c.restore(); c.new_path()
        return l.get_extents()[1].height / Pango.SCALE

    # pictures
    def _img(self, name):
        if name in self.layers:
            return self.layers[name]
        if name not in _imgs:
            s = None
            try:
                pb = GdkPixbuf.Pixbuf.new_from_file(os.path.join(self.folder, name)); w, h, n, st = pb.get_width(), pb.get_height(), pb.get_n_channels(), pb.get_rowstride()
                from array import array
                src = pb.get_pixels(); s = cairo.ImageSurface(cairo.Format.ARGB32, w, h); d = s.get_data(); ds = s.get_stride(); out = bytearray(ds * h)
                for y in range(h):   # RGB(A) to what cairo wants, by whole rows
                    row = src[y * st:y * st + w * n]; r, g, b = row[0::n], row[1::n], row[2::n]
                    if n == 4:
                        a = row[3::4]
                        if min(a) < 255:
                            r = bytes(p * q // 255 for p, q in zip(r, a)); g = bytes(p * q // 255 for p, q in zip(g, a)); b = bytes(p * q // 255 for p, q in zip(b, a))
                    else:
                        a = b'\xff' * w
                    o = y * ds; out[o:o + w * 4:4] = b; out[o + 1:o + w * 4:4] = g; out[o + 2:o + w * 4:4] = r; out[o + 3:o + w * 4:4] = a
                d[:] = out; s.mark_dirty()
            except Exception as e:
                s = None
            _imgs[name] = (s, 1.0) if s else None
        return _imgs[name]

    def img(self, name, sx, sy, sw, sh, x, y, w, h):
        m = self._img(name)
        if not m or w <= 0 or h <= 0 or sw <= 0 or sh <= 0:
            return bool(m)
        s, k = m; c = self.c; c.new_path(); c.save(); c.translate(x, y); c.scale(w / sw, h / sh); c.rectangle(0, 0, sw, sh); c.clip(); c.scale(1 / k, 1 / k); c.set_source_surface(s, -sx * k, -sy * k); c.get_source().set_filter(cairo.Filter.GOOD if w / sw < 1 / 1.5 else cairo.Filter.BILINEAR); c.paint_with_alpha(self.al); c.restore(); c.new_path(); return True

    def imgW(self, name): m = self._img(name); return int(m[0].get_width() / m[1]) if m else 0
    def imgH(self, name): m = self._img(name); return int(m[0].get_height() / m[1]) if m else 0

    def layer(self, name, w, h):
        """the layer has the sharpness of the screen"""
        k = min(self.px, 4000 / max(w, h, 1)); s = cairo.ImageSurface(cairo.Format.ARGB32, max(1, int(w * k)), max(1, int(h * k)))
        self.stack.append((self.c, self.al, self.als, name)); self.layers[name] = (s, k); self.c = cairo.Context(s); self.c.scale(k, k); self.al = 1.0; self.als = []

    def layerEnd(self): self.c, self.al, self.als, n = self.stack.pop()
    def drop(self, name): self.layers.pop(name, None)
