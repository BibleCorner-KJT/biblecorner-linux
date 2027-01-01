# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""Daily Helps: the prayer rope, my rule of prayer, names to remember, the thanksgiving journal and the fasting helper
(4.81: drawn by the app). What a person writes stays on this computer."""
from . import native


class HelpsPage(native.Page):
    def __init__(self, win):
        native.take_over(); super().__init__(win, 'helps', 'Daily Helps')
        from gi.repository import Gtk
        from .i18n import _
        b = Gtk.Button(icon_name='kjt-home-symbolic', tooltip_text=_('All the helps')); b.add_css_class('flat'); b.connect('clicked', lambda *_a: self.home('')); self.hb.pack_start(b)

    def open(self, which): self.home(which)
