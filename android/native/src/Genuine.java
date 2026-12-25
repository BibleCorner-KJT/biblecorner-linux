/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.content.Context;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.content.pm.Signature;
import android.os.Build;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.List;

/** 4.61: is this copy the real one? The app reads the certificate it was signed with (it is public) and compares its
 *  fingerprint with the KJT team's. YES: ours. NO: a certificate was read and it is another one. UNKNOWN: the phone gave
 *  no certificate; the app then never says "false", only that it could not look. Nothing is sent anywhere. */
final class Genuine {
    static final int YES = 1, NO = -1, UNKNOWN = 0;
    /** SHA-256 of the KJT team's signing certificate (public; also in README.md and on knowingjesus.today) */
    static final String OURS = "9859a75d2f2d761bca5a8fe3331426c814bcfe66fe11c280a711986a6dee619e";

    private Genuine() {}

    static int check(Context c) {
        List<byte[]> certs = new ArrayList<>();
        try { read(c, certs, true); } catch (Throwable t) {}
        if (judge(certs) != YES) try { read(c, certs, false); } catch (Throwable t) {}   // the older way too, before any warning
        return judge(certs);
    }

    static int judge(List<byte[]> certs) {
        int seen = 0;
        for (byte[] b : certs) {
            String h = sha(b); if (h == null) continue;
            if (h.equals(OURS)) return YES;
            seen++;
        }
        return seen > 0 ? NO : UNKNOWN;
    }

    @SuppressWarnings("deprecation")
    private static void read(Context c, List<byte[]> out, boolean modern) throws Exception {
        PackageManager pm = c.getPackageManager();
        if (modern) {
            if (Build.VERSION.SDK_INT < 28) return;
            PackageInfo p = pm.getPackageInfo(c.getPackageName(), PackageManager.GET_SIGNING_CERTIFICATES);
            if (p.signingInfo == null) return;
            add(out, p.signingInfo.getApkContentsSigners());
            if (!p.signingInfo.hasMultipleSigners()) add(out, p.signingInfo.getSigningCertificateHistory());
        } else add(out, pm.getPackageInfo(c.getPackageName(), PackageManager.GET_SIGNATURES).signatures);
    }

    private static void add(List<byte[]> out, Signature[] s) {
        if (s != null) for (Signature x : s) if (x != null) { byte[] b = x.toByteArray(); if (b != null && b.length > 0) out.add(b); }
    }

    private static String sha(byte[] b) {
        try {
            StringBuilder s = new StringBuilder();
            for (byte x : MessageDigest.getInstance("SHA-256").digest(b)) s.append(String.format(java.util.Locale.ROOT, "%02x", x & 0xff));
            return s.toString();
        } catch (Throwable t) { return null; }
    }
}
