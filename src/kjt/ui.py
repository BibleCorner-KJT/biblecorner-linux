# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""Small things shared by the pages."""
from .i18n import _
from gi.repository import Gtk, Gdk
from .core import SET


def resizable(split, child, key, end=False, lo=180, hi=900):
    """a side panel you can make wider or narrower by dragging its edge; the width is remembered"""
    box = Gtk.Box(); box.set_overflow(Gtk.Overflow.HIDDEN)   # 2.57: nothing of the panel spills out
    grip = Gtk.Box(); grip.set_size_request(7, -1); grip.add_css_class('kjt-grip'); grip.set_tooltip_text(_('Drag to make this wider or narrower'))
    try:
        grip.set_cursor(Gdk.Cursor.new_from_name('col-resize'))
    except Exception:
        pass
    child.set_hexpand(True)
    if end:
        box.append(grip); box.append(child)
    else:
        box.append(child); box.append(grip)
    def width(w):
        w = int(max(lo, min(hi, w)))
        if w > split.get_max_sidebar_width():
            split.set_max_sidebar_width(w); split.set_min_sidebar_width(w)
        else:
            split.set_min_sidebar_width(w); split.set_max_sidebar_width(w)
    w0 = SET.get('w_' + key)
    if w0:
        width(w0)
    st = {}
    d = Gtk.GestureDrag()
    d.connect('drag-begin', lambda g, x, y: st.update(w=box.get_width()))
    d.connect('drag-update', lambda g, dx, dy: width(st.get('w', box.get_width()) + (-dx if end else dx)))
    d.connect('drag-end', lambda g, dx, dy: SET.set('w_' + key, box.get_width()))
    grip.add_controller(d)
    return box


def steady(scrolled):
    """a click into a long text must not make the page slide to the text's end (GTK scrolls to a widget that gets the keyboard)"""
    v = scrolled.get_child()
    if isinstance(v, Gtk.Viewport):
        v.set_scroll_to_focus(False)
    return scrolled


_tints = set()


def tint(w, hx):
    """2.15: a soft background of a Study Pad's colour on a button"""
    hx = (hx or '').lstrip('#').lower()
    if len(hx) != 6 or not all(c in '0123456789abcdef' for c in hx):
        return
    cls = 'kjt-tint-' + hx
    if cls not in _tints:
        _tints.add(cls)
        pr = Gtk.CssProvider()
        pr.load_from_string('button.%s { background: alpha(#%s, 0.45); color: inherit; }' % (cls, hx))
        Gtk.StyleContext.add_provider_for_display(Gdk.Display.get_default(), pr, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION + 2)
    w.add_css_class(cls)
