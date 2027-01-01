# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""The Living Atlas of the Levant: five thousand years of the lands of the Bible, scene by scene (4.81: drawn by the app)."""
from . import native


class AtlasPage(native.Page):
    def __init__(self, win): super().__init__(win, 'atlas', 'Living Atlas')
