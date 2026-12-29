/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.AlertDialog;
import android.content.Context;

/** 4.49 · a question or a list in a window, laid out in the direction of the app's language (Arabic from right to left) */
final class Ask extends AlertDialog.Builder {
    Ask(Context c) { super(c); }
    @Override public AlertDialog show() {
        AlertDialog d = super.show();
        try { Hant.watch(d.getWindow().getDecorView()); } catch (Throwable t) {}
        try { T.direction(d.getWindow().getDecorView()); } catch (Throwable t) {}
        return d;
    }
}
