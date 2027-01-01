# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""The alphabet of the Bible lands, and "write your name in Phoenician" (4.81: drawn by the app)."""
from . import native


class AlphabetPage(native.Page):
    def __init__(self, win): super().__init__(win, 'alphabet', 'The alphabet of the Bible lands')
