/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.Activity;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Typeface;
import android.graphics.pdf.PdfDocument;
import android.os.Bundle;
import android.os.CancellationSignal;
import android.os.ParcelFileDescriptor;
import android.print.PageRange;
import android.print.PrintAttributes;
import android.print.PrintDocumentAdapter;
import android.print.PrintDocumentInfo;
import android.print.PrintManager;
import android.text.Layout;
import android.text.StaticLayout;
import android.text.TextPaint;

import org.json.JSONArray;
import org.json.JSONObject;

/** 4.81 · one page on paper: a title, a picture, some lines (my rule of prayer, my own measures) */
final class Paper {
    static void print(final Activity a, final JSONObject j) {
        PrintManager pm = (PrintManager) a.getSystemService(Context.PRINT_SERVICE); if (pm == null) return;
        pm.print(j.optString("title", "KJT Bible Corner"), new PrintDocumentAdapter() {
            int w = 595, h = 842;
            @Override public void onLayout(PrintAttributes o, PrintAttributes n, CancellationSignal c, LayoutResultCallback cb, Bundle b) {
                if (c.isCanceled()) { cb.onLayoutCancelled(); return; } PrintAttributes.MediaSize m = n.getMediaSize(); if (m != null) { w = m.getWidthMils() * 72 / 1000; h = m.getHeightMils() * 72 / 1000; }
                cb.onLayoutFinished(new PrintDocumentInfo.Builder("KJT.pdf").setContentType(PrintDocumentInfo.CONTENT_TYPE_DOCUMENT).setPageCount(1).build(), true);
            }
            @Override public void onWrite(PageRange[] r, ParcelFileDescriptor fd, CancellationSignal c, WriteResultCallback cb) {
                PdfDocument d = new PdfDocument();
                try { PdfDocument.Page p = d.startPage(new PdfDocument.PageInfo.Builder(w, h, 1).create()); draw(a, p.getCanvas(), j, w); d.finishPage(p); d.writeTo(new java.io.FileOutputStream(fd.getFileDescriptor())); cb.onWriteFinished(new PageRange[]{PageRange.ALL_PAGES}); }
                catch (Throwable t) { cb.onWriteFailed(t.getMessage()); } finally { d.close(); }
            }
        }, null);
    }
    static void draw(Context a, Canvas c, JSONObject j, int w) {
        float m = 46, y = m; y = line(c, j.optString("title"), m, y, w - 2 * m, 22, true);
        if (!j.optString("pic").isEmpty()) try (java.io.InputStream in = a.getAssets().open(Play.DIR + "art/" + j.optString("pic"))) { Bitmap b = BitmapFactory.decodeStream(in); float ww = w - 2 * m, hh = ww * b.getHeight() / b.getWidth(); c.drawBitmap(b, null, new RectF(m, y, m + ww, y + hh), new Paint(Paint.FILTER_BITMAP_FLAG)); y += hh + 16; } catch (Throwable t) {}
        JSONArray l = j.optJSONArray("lines"); for (int i = 0; l != null && i < l.length(); i++) y = line(c, l.optString(i), m, y, w - 2 * m, 15, false); line(c, "biblecorner.com", m, y, w - 2 * m, 10, false);
    }
    static float line(Canvas c, String s, float x, float y, float w, float size, boolean bold) {
        TextPaint p = new TextPaint(Paint.ANTI_ALIAS_FLAG); p.setTextSize(size); p.setColor(0xff221a26); if (bold) p.setTypeface(Typeface.DEFAULT_BOLD); StaticLayout l = new StaticLayout(K.cx(Hant.z(s)), p, (int) w, Layout.Alignment.ALIGN_NORMAL, 1.1f, 0, false); c.save(); c.translate(x, y); l.draw(c); c.restore(); return y + l.getHeight() + size * .9f;
    }
}
