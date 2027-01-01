# Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""is this update really ours? (used on the Mac and on Windows; on Linux Flatpak does it)"""
import hashlib

# Ed25519, only the checking of a signature (RFC 8032); nothing secret is in the app
_p = 2 ** 255 - 19
_q = 2 ** 252 + 27742317777372353535851937790883648493
_d = -121665 * pow(121666, _p - 2, _p) % _p


def _add(P, Q):
    A, B = (P[1] - P[0]) * (Q[1] - Q[0]) % _p, (P[1] + P[0]) * (Q[1] + Q[0]) % _p
    C, D = 2 * P[3] * Q[3] * _d % _p, 2 * P[2] * Q[2] % _p
    E, F, G, H = B - A, D - C, D + C, B + A
    return E * F % _p, G * H % _p, F * G % _p, E * H % _p


def _mul(s, P):
    Q = (0, 1, 1, 0)
    while s:
        if s & 1:
            Q = _add(Q, P)
        P = _add(P, P); s >>= 1
    return Q


def _point(b):
    y = int.from_bytes(b, 'little'); sign = y >> 255; y &= (1 << 255) - 1
    if y >= _p:
        return None
    x2 = (y * y - 1) * pow(_d * y * y + 1, _p - 2, _p) % _p
    if x2 == 0:
        return None if sign else (0, y, 1, 0)
    x = pow(x2, (_p + 3) // 8, _p)
    if (x * x - x2) % _p:
        x = x * pow(2, (_p - 1) // 4, _p) % _p
    if (x * x - x2) % _p:
        return None
    if x & 1 != sign:
        x = _p - x
    return x, y, 1, x * y % _p


def signed(key, msg, sig):
    if len(key) != 32 or len(sig) != 64:
        return False
    A, R = _point(key), _point(sig[:32]); s = int.from_bytes(sig[32:], 'little')
    if A is None or R is None or s >= _q:
        return False
    h = int.from_bytes(hashlib.sha512(sig[:32] + key + msg).digest(), 'little') % _q
    gy = 4 * pow(5, _p - 2, _p) % _p
    a, b = _mul(s, _point(gy.to_bytes(32, 'little'))), _add(R, _mul(h, A))
    return (a[0] * b[2] - b[0] * a[2]) % _p == 0 and (a[1] * b[2] - b[1] * a[2]) % _p == 0
