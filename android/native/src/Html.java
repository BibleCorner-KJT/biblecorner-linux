/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** 4.2 · a very small reader of the website's pages (ids, classes, links, text), for the pages the app makes from
    them (You Today, Prayer), as the Linux app does. */
final class Html {
    interface Pred { boolean ok(Node n); }

    static final class Node {
        final String tag; final Map<String, String> attrs; final List<Object> kids = new ArrayList<>(); final Node parent;
        Node(String tag, Map<String, String> attrs, Node parent) { this.tag = tag; this.attrs = attrs; this.parent = parent; }
        String attr(String k) { String v = attrs.get(k); return v == null ? "" : v; }
        boolean cls(String c) { for (String x : attr("class").split("\\s+")) if (x.equals(c)) return true; return false; }

        String text() { return text(null); }
        String text(String skip) {
            StringBuilder b = new StringBuilder(); walk(this, b, skip, false);
            return b.toString().replaceAll("\\s+", " ").trim();
        }
        void all(Pred p, List<Node> out) { for (Object k : kids) if (k instanceof Node) { Node n = (Node) k; if (p.ok(n)) out.add(n); n.all(p, out); } }
        List<Node> all(Pred p) { List<Node> o = new ArrayList<>(); all(p, o); return o; }
        Node first(Pred p) { for (Object k : kids) if (k instanceof Node) { Node n = (Node) k; if (p.ok(n)) return n; Node f = n.first(p); if (f != null) return f; } return null; }
        List<Node> children(String tag) { List<Node> o = new ArrayList<>(); for (Object k : kids) if (k instanceof Node && (tag == null || ((Node) k).tag.equals(tag))) o.add((Node) k); return o; }
        boolean inside(Node anc) { for (Node n = this; n != null; n = n.parent) if (n == anc) return true; return false; }
    }

    static Pred tag(final String t) { return new Pred() { public boolean ok(Node n) { return n.tag.equals(t); } }; }
    static Pred id(final String i) { return new Pred() { public boolean ok(Node n) { return i.equals(n.attrs.get("id")); } }; }

    private static void walk(Node n, StringBuilder b, String skip, boolean lines) {
        for (Object k : n.kids) {
            if (k instanceof String) b.append((String) k);
            else {
                Node c = (Node) k;
                if (lines && c.tag.equals("br")) b.append('\n');
                else if (!c.tag.equals("script") && !c.tag.equals("style") && !c.tag.equals(skip)) walk(c, b, skip, lines);
            }
        }
    }

    /** the text with its lines kept (as a prayer is read) */
    static String keepLines(Node n) {
        if (n == null) return "";
        // the text's own line breaks are spaces; only <br> makes a new line
        StringBuilder c = new StringBuilder(); walkKeep(n, c);
        return c.toString().replaceAll("[ \\t\\u00a0]+", " ").replaceAll(" *\n *", "\n").replaceAll("\n{3,}", "\n\n").trim();
    }
    private static void walkKeep(Node n, StringBuilder b) {
        for (Object k : n.kids) {
            if (k instanceof String) b.append(((String) k).replace('\r', ' ').replace('\n', ' ').replace('\t', ' '));
            else { Node c = (Node) k; if (c.tag.equals("br")) b.append('\n'); else if (!c.tag.equals("script") && !c.tag.equals("style")) walkKeep(c, b); }
        }
    }

    static final java.util.Set<String> VOID = new java.util.HashSet<>(java.util.Arrays.asList("area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "source", "track", "wbr"));
    private static final Pattern TOKEN = Pattern.compile("<!--.*?-->|<!\\[CDATA\\[.*?\\]\\]>|<![^>]*>|<\\?[^>]*>|</\\s*([a-zA-Z][\\w:-]*)\\s*>|<([a-zA-Z][\\w:-]*)((?:\\s+[^\\s=/>]+(?:\\s*=\\s*(?:\"[^\"]*\"|'[^']*'|[^\\s>]+))?)*)\\s*(/?)>", Pattern.DOTALL);
    private static final Pattern ATTR = Pattern.compile("([^\\s=/>]+)(?:\\s*=\\s*(?:\"([^\"]*)\"|'([^']*)'|([^\\s>]+)))?");

    static Node parse(String html) {
        Node root = new Node("#root", new HashMap<String, String>(), null), cur = root;
        Matcher m = TOKEN.matcher(html);
        int at = 0;
        while (m.find(at)) {
            if (m.start() > at) cur.kids.add(decode(html.substring(at, m.start())));
            at = m.end();
            if (m.group(1) != null) {   // an end tag
                String t = m.group(1).toLowerCase(java.util.Locale.ROOT);
                Node n = cur; while (n != null && !n.tag.equals(t)) n = n.parent;
                if (n != null && n.parent != null) cur = n.parent;
            } else if (m.group(2) != null) {
                String t = m.group(2).toLowerCase(java.util.Locale.ROOT);
                Map<String, String> a = new HashMap<>();
                Matcher am = ATTR.matcher(m.group(3) == null ? "" : m.group(3));
                while (am.find()) { String v = am.group(2) != null ? am.group(2) : am.group(3) != null ? am.group(3) : am.group(4) != null ? am.group(4) : ""; a.put(am.group(1).toLowerCase(java.util.Locale.ROOT), decode(v)); }
                Node n = new Node(t, a, cur); cur.kids.add(n);
                if (t.equals("script") || t.equals("style")) {   // their contents are not tags
                    int e = html.toLowerCase(java.util.Locale.ROOT).indexOf("</" + t, at); if (e < 0) e = html.length();
                    at = e; int gt = html.indexOf('>', e); if (gt >= 0) at = gt + 1;
                    continue;
                }
                if (!VOID.contains(t) && m.group(4).isEmpty()) cur = n;
            }
        }
        if (at < html.length()) cur.kids.add(decode(html.substring(at)));
        return root;
    }

    private static final Pattern ENT = Pattern.compile("&(#\\d+|#[xX][0-9a-fA-F]+|[a-zA-Z]+\\d*);");
    static final Map<String, String> NAMED = new HashMap<>();
    static {
        String[] e = {"amp", "&", "lt", "<", "gt", ">", "quot", "\"", "apos", "'", "nbsp", "\u00a0", "rsquo", "\u2019", "lsquo", "\u2018", "rdquo", "\u201d", "ldquo", "\u201c",
            "mdash", "\u2014", "ndash", "\u2013", "hellip", "\u2026", "laquo", "\u00ab", "raquo", "\u00bb", "copy", "\u00a9", "middot", "\u00b7", "bull", "\u2022", "times", "\u00d7", "rarr", "\u2192", "larr", "\u2190", "zwj", "\u200d", "zwnj", "\u200c", "thinsp", "\u2009"};
        for (int i = 0; i < e.length; i += 2) NAMED.put(e[i], e[i + 1]);
    }
    static String decode(String s) {
        if (s.indexOf('&') < 0) return s;
        Matcher m = ENT.matcher(s); StringBuffer b = new StringBuffer();
        while (m.find()) {
            String g = m.group(1), r = null;
            try {
                if (g.startsWith("#x") || g.startsWith("#X")) r = new String(Character.toChars(Integer.parseInt(g.substring(2), 16)));
                else if (g.startsWith("#")) r = new String(Character.toChars(Integer.parseInt(g.substring(1))));
                else r = NAMED.get(g);
            } catch (Throwable t) {}
            m.appendReplacement(b, Matcher.quoteReplacement(r != null ? r : m.group()));
        }
        m.appendTail(b);
        return b.toString();
    }

    /** the website's address of one of its pages, in the reader's language */
    static String pageUrl(String key, String fallback) {
        String u = fallback;
        try { org.json.JSONObject p = K.info().optJSONObject("pages"); if (p != null && p.optString(key).length() > 0) u = p.optString(key); } catch (Throwable t) {}
        if (!u.startsWith("http")) u = Net.site() + u;
        String l = K.lang();
        return l.equals("en") ? u : u + (u.contains("?") ? "&" : "?") + "lang=" + l;
    }
}
