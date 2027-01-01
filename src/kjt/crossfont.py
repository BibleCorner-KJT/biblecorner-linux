# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.29: the Orthodox cross (☦) always right: its slanted bar raised on the viewer's left (Christ's right,
toward the penitent thief), as in the app icon - whatever fonts this computer has.
Our own one-letter font is given to the whole app (GTK) and to every web page shown inside it."""
import os, base64, ctypes

FONT_B64 = "AAEAAAALAIAAAwAwRFNJRwAAAAEAAAQEAAAACE9TLzKrm2o4AAABOAAAAGBjbWFwAAwmeQAAAaAAAAA0Z2x5ZrbtLxYAAAHcAAAAQmhlYWQwIsI2AAAAvAAAADZoaGVhBaICFQAAAPQAAAAkaG10eASIAAAAAAGYAAAACGxvY2EAIQAAAAAB1AAAAAZtYXhwAAcAEgAAARgAAAAgbmFtZZh6R5QAAAIgAAABtnBvc3RzdXjWAAAD2AAAACwAAQAAAAEAAA9RwopfDzz1AAED6AAAAADnPL9mAAAAAOc8v2YAPP9qAlgDIAAAAAMAAgAAAAAAAAABAAADhP8GAAAClAAAAHgCHAABAAAAAAAAAAAAAAAAAAAAAgABAAAAAgAQAAQAAAAAAAIAAAAAAAAAAAAAAAAAAAAAAAMCRAGQAAUABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAAAAAAAAAAAAD8/Pz8AACYmJiYDhP8GAAADhAD6AAAAAAAAAAAAAAAAAAAAIAAAAfQAAAKUAAAAAAACAAAAAwAAABQAAwABAAAAFAAEACAAAAAEAAQAAQAAJib//wAAJib//9nbAAEAAAAAAAAAAAAhAAAABAA8/2oCWAMgAAMABwALAA8AAAURMxEDNTMVBTUhFQE1BRUBHFyr+v51Ahz+SAFUlgO2/EoDFkhIqlJS/tVYoFgAAAAAAA4ArgABAAAAAAAAACAAAAABAAAAAAABAAkAIAABAAAAAAACAAcAKQABAAAAAAADAA0AMAABAAAAAAAEAAkAIAABAAAAAAAFAAsAPQABAAAAAAAGABAASAADAAEECQAAAEAAWAADAAEECQABABIAmAADAAEECQACAA4AqgADAAEECQADABoAuAADAAEECQAEABIAmAADAAEECQAFABYA0gADAAEECQAGACAA6Etub3dpbmcgSmVzdXMgVG9kYXksIGZyZWUgdG8gdXNlS0pUIENyb3NzUmVndWxhcktKVCBDcm9zcyAxLjBWZXJzaW9uIDEuMEtKVENyb3NzLVJlZ3VsYXIASwBuAG8AdwBpAG4AZwAgAEoAZQBzAHUAcwAgAFQAbwBkAGEAeQAsACAAZgByAGUAZQAgAHQAbwAgAHUAcwBlAEsASgBUACAAQwByAG8AcwBzAFIAZQBnAHUAbABhAHIASwBKAFQAIABDAHIAbwBzAHMAIAAxAC4AMABWAGUAcgBzAGkAbwBuACAAMQAuADAASwBKAFQAQwByAG8AcwBzAC0AUgBlAGcAdQBsAGEAcgAAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAQIFY3Jvc3MAAAABAAAAAA=="
_path = None


def font_path():
    global _path
    if _path:
        return _path
    from gi.repository import GLib
    d = os.path.join(GLib.get_user_cache_dir(), 'kjt-fonts'); os.makedirs(d, exist_ok=True)
    p = os.path.join(d, 'kjt-cross.ttf')
    data = base64.b64decode(FONT_B64)
    try:
        if not os.path.exists(p) or open(p, 'rb').read() != data:
            with open(p, 'wb') as f:
                f.write(data)
    except OSError:
        pass
    _path = p
    return p


def install():
    """before any window: our cross font first in every font list (it has only the cross, so all other letters
    come from the usual fonts)"""
    try:
        import sys
        fc = ctypes.CDLL('@rpath/libfontconfig.1.dylib' if sys.platform == 'darwin' else 'libfontconfig-1.dll' if sys.platform == 'win32' else 'libfontconfig.so.1')
        fc.FcConfigGetCurrent.restype = ctypes.c_void_p
        fc.FcConfigAppFontAddFile.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
        fc.FcConfigParseAndLoadFromMemory.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int]
        cfg = fc.FcConfigGetCurrent()
        fc.FcConfigAppFontAddFile(cfg, font_path().encode())
        # 4.48: the Arabic letters of the Bible and of long texts (Scheherazade New by SIL, open font licence, fonts/OFL-kjt-naskh.txt)
        fd = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'fonts')
        for n in ('kjt-naskh-regular.ttf', 'kjt-naskh-bold.ttf'):
            if os.path.exists(os.path.join(fd, n)):
                fc.FcConfigAppFontAddFile(cfg, os.path.join(fd, n).encode())
        xml = (b'<?xml version="1.0"?><!DOCTYPE fontconfig SYSTEM "fonts.dtd"><fontconfig>'
               b'<match target="pattern"><edit name="family" mode="prepend_first" binding="strong"><string>KJT Cross</string></edit></match>'
               b'</fontconfig>')
        fc.FcConfigParseAndLoadFromMemory(cfg, xml, 0)
    except Exception:
        pass
