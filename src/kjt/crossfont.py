# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.29: the Orthodox cross (☦) always right: its slanted bar raised on the viewer's left (Christ's right,
toward the penitent thief), as in the app icon - whatever fonts this computer has.
Our own one-letter font is given to the whole app (GTK) and to every web page shown inside it."""
import os, base64, ctypes

FONT_B64 = "AAEAAAALAIAAAwAwRFNJRwAAAAEAAAQEAAAACE9TLzKrm2o4AAABOAAAAGBjbWFwAAwmeQAAAaAAAAA0Z2x5ZrbtLxYAAAHcAAAAQmhlYWQwIsI2AAAAvAAAADZoaGVhBaICFQAAAPQAAAAkaG10eASIAAAAAAGYAAAACGxvY2EAIQAAAAAB1AAAAAZtYXhwAAcAEgAAARgAAAAgbmFtZZh6R5QAAAIgAAABtnBvc3RzdXjWAAAD2AAAACwAAQAAAAEAAA9RwopfDzz1AAED6AAAAADnPL9mAAAAAOc8v2YAPP9qAlgDIAAAAAMAAgAAAAAAAAABAAADhP8GAAAClAAAAHgCHAABAAAAAAAAAAAAAAAAAAAAAgABAAAAAgAQAAQAAAAAAAIAAAAAAAAAAAAAAAAAAAAAAAMCRAGQAAUABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAAAAAAAAAAAAD8/Pz8AACYmJiYDhP8GAAADhAD6AAAAAAAAAAAAAAAAAAAAIAAAAfQAAAKUAAAAAAACAAAAAwAAABQAAwABAAAAFAAEACAAAAAEAAQAAQAAJib//wAAJib//9nbAAEAAAAAAAAAAAAhAAAABAA8/2oCWAMgAAMABwALAA8AAAURMxEDNTMVBTUhFQE1BRUBHFyr+v51Ahz+SAFUlgO2/EoDFkhIqlJS/tVYoFgAAAAAAA4ArgABAAAAAAAAACAAAAABAAAAAAABAAkAIAABAAAAAAACAAcAKQABAAAAAAADAA0AMAABAAAAAAAEAAkAIAABAAAAAAAFAAsAPQABAAAAAAAGABAASAADAAEECQAAAEAAWAADAAEECQABABIAmAADAAEECQACAA4AqgADAAEECQADABoAuAADAAEECQAEABIAmAADAAEECQAFABYA0gADAAEECQAGACAA6Etub3dpbmcgSmVzdXMgVG9kYXksIGZyZWUgdG8gdXNlS0pUIENyb3NzUmVndWxhcktKVCBDcm9zcyAxLjBWZXJzaW9uIDEuMEtKVENyb3NzLVJlZ3VsYXIASwBuAG8AdwBpAG4AZwAgAEoAZQBzAHUAcwAgAFQAbwBkAGEAeQAsACAAZgByAGUAZQAgAHQAbwAgAHUAcwBlAEsASgBUACAAQwByAG8AcwBzAFIAZQBnAHUAbABhAHIASwBKAFQAIABDAHIAbwBzAHMAIAAxAC4AMABWAGUAcgBzAGkAbwBuACAAMQAuADAASwBKAFQAQwByAG8AcwBzAC0AUgBlAGcAdQBsAGEAcgAAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAQIFY3Jvc3MAAAABAAAAAA=="
JS = "/* KJT: every Orthodox cross (\u2626) is drawn with our own font, so its slanted bar is always right:\n   raised on the viewer's left (Christ's right, toward the penitent thief), whatever fonts the device has. */\n(function () {\n  if (window.__kjtCross) return; window.__kjtCross = 1;\n  var F = 'data:font/ttf;base64,AAEAAAALAIAAAwAwRFNJRwAAAAEAAAQEAAAACE9TLzKrm2o4AAABOAAAAGBjbWFwAAwmeQAAAaAAAAA0Z2x5ZrbtLxYAAAHcAAAAQmhlYWQwIsI2AAAAvAAAADZoaGVhBaICFQAAAPQAAAAkaG10eASIAAAAAAGYAAAACGxvY2EAIQAAAAAB1AAAAAZtYXhwAAcAEgAAARgAAAAgbmFtZZh6R5QAAAIgAAABtnBvc3RzdXjWAAAD2AAAACwAAQAAAAEAAA9RwopfDzz1AAED6AAAAADnPL9mAAAAAOc8v2YAPP9qAlgDIAAAAAMAAgAAAAAAAAABAAADhP8GAAAClAAAAHgCHAABAAAAAAAAAAAAAAAAAAAAAgABAAAAAgAQAAQAAAAAAAIAAAAAAAAAAAAAAAAAAAAAAAMCRAGQAAUABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAAAAAAAAAAAAD8/Pz8AACYmJiYDhP8GAAADhAD6AAAAAAAAAAAAAAAAAAAAIAAAAfQAAAKUAAAAAAACAAAAAwAAABQAAwABAAAAFAAEACAAAAAEAAQAAQAAJib//wAAJib//9nbAAEAAAAAAAAAAAAhAAAABAA8/2oCWAMgAAMABwALAA8AAAURMxEDNTMVBTUhFQE1BRUBHFyr+v51Ahz+SAFUlgO2/EoDFkhIqlJS/tVYoFgAAAAAAA4ArgABAAAAAAAAACAAAAABAAAAAAABAAkAIAABAAAAAAACAAcAKQABAAAAAAADAA0AMAABAAAAAAAEAAkAIAABAAAAAAAFAAsAPQABAAAAAAAGABAASAADAAEECQAAAEAAWAADAAEECQABABIAmAADAAEECQACAA4AqgADAAEECQADABoAuAADAAEECQAEABIAmAADAAEECQAFABYA0gADAAEECQAGACAA6Etub3dpbmcgSmVzdXMgVG9kYXksIGZyZWUgdG8gdXNlS0pUIENyb3NzUmVndWxhcktKVCBDcm9zcyAxLjBWZXJzaW9uIDEuMEtKVENyb3NzLVJlZ3VsYXIASwBuAG8AdwBpAG4AZwAgAEoAZQBzAHUAcwAgAFQAbwBkAGEAeQAsACAAZgByAGUAZQAgAHQAbwAgAHUAcwBlAEsASgBUACAAQwByAG8AcwBzAFIAZQBnAHUAbABhAHIASwBKAFQAIABDAHIAbwBzAHMAIAAxAC4AMABWAGUAcgBzAGkAbwBuACAAMQAuADAASwBKAFQAQwByAG8AcwBzAC0AUgBlAGcAdQBsAGEAcgAAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAQIFY3Jvc3MAAAABAAAAAA==';\n  var css = '@font-face{font-family:\"KJT Cross\";src:url(' + F + ') format(\"truetype\");font-display:block}'\n    + '.kjt-x{font-family:\"KJT Cross\"!important;font-style:normal!important;font-weight:400!important;font-variant-emoji:text}';\n  var st = document.createElement('style'); st.id = 'kjt-cross-font'; st.textContent = css;\n  (document.head || document.documentElement).appendChild(st);\n  var RX = /\u2626\ufe0f?/g, SKIP = /^(SCRIPT|STYLE|TEXTAREA|INPUT|SELECT|OPTION|NOSCRIPT|TITLE|svg|SVG)$/;\n  function wrap(root) {\n    if (!root || !document.body) return;\n    var w = document.createTreeWalker(root, 4, { acceptNode: function (n) {\n      if (n.nodeValue.indexOf('\u2626') < 0) return 2;\n      for (var p = n.parentNode; p && p !== root.parentNode; p = p.parentNode) {\n        if (p.nodeType !== 1) continue;\n        if (SKIP.test(p.nodeName) || p.isContentEditable || (p.classList && p.classList.contains('kjt-x'))) return 2;\n      }\n      return 1; } });\n    var list = [], n; while ((n = w.nextNode())) list.push(n);\n    list.forEach(function (t) {\n      var s = t.nodeValue, frag = document.createDocumentFragment(), last = 0; RX.lastIndex = 0; var m;\n      while ((m = RX.exec(s))) {\n        if (m.index > last) frag.appendChild(document.createTextNode(s.slice(last, m.index)));\n        var sp = document.createElement('span'); sp.className = 'kjt-x'; sp.textContent = '\u2626'; frag.appendChild(sp);\n        last = m.index + m[0].length;\n      }\n      if (last < s.length) frag.appendChild(document.createTextNode(s.slice(last)));\n      if (t.parentNode) t.parentNode.replaceChild(frag, t);\n    });\n  }\n  var q = [], pend = false;\n  function soon(n) { q.push(n); if (pend) return; pend = true;\n    (window.requestAnimationFrame || setTimeout)(function () { pend = false; var l = q; q = [];\n      l.forEach(function (x) { if (x.isConnected === false) return; if (x.nodeType === 3) { if (x.parentNode) wrap(x.parentNode); } else if (x.nodeType === 1) wrap(x); }); }); }\n  function start() {\n    wrap(document.body);\n    try { new MutationObserver(function (ms) { ms.forEach(function (m) {\n      if (m.type === 'characterData') { if (m.target.nodeValue.indexOf('\\u2626') >= 0) soon(m.target); return; }\n      for (var i = 0; i < m.addedNodes.length; i++) { var a = m.addedNodes[i];\n        if (a.nodeType === 1 && a.classList && a.classList.contains('kjt-x')) continue;\n        if ((a.textContent || '').indexOf('\\u2626') >= 0) soon(a); } }); })\n      .observe(document.body, { childList: true, subtree: true, characterData: true }); } catch (e) {}\n  }\n  if (document.body) start(); else document.addEventListener('DOMContentLoaded', start);\n})();\n"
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
        fc = ctypes.CDLL('@rpath/libfontconfig.1.dylib' if sys.platform == 'darwin' else 'libfontconfig.so.1')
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


def add_to(webview):
    """a web view of the app: its crosses drawn with our font too"""
    try:
        from .webgame import WebKit
        webview.get_user_content_manager().add_script(WebKit.UserScript.new(
            JS, WebKit.UserContentInjectedFrames.ALL_FRAMES, WebKit.UserScriptInjectionTime.START, None, None))
        from . import zh   # 4.80: Traditional Chinese
        if zh.js():
            webview.get_user_content_manager().add_script(WebKit.UserScript.new(
                zh.js(), WebKit.UserContentInjectedFrames.ALL_FRAMES, WebKit.UserScriptInjectionTime.START, None, None))
    except Exception:
        pass
