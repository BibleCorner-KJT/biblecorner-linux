/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.view.Gravity;
import android.view.View;
import android.widget.GridLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

/** 4.3 · Good Fun: the Bible games, chosen here; each game opens full screen (the same games as on the website). */
final class FunPage implements Main.Page {
    final Main m;
    final LinearLayout root, box;
    static final String[][][] GROUPS = {
        {{"Bible puzzles", ""},
         {"sudoku", "🔢", "Sudoku", "Fill every row, column and square with 1 to 9"}, {"seek", "🔤", "Word Seek", "Find hidden Bible words in the grid"},
         {"crossword", "✏️", "Bible Crossword", "Read the clues and fill in the words"}, {"whoami", "❓", "Who Am I?", "Guess the Bible person from the clues"},
         {"memory", "🃏", "Memory Match Master", "Find each person and what goes with them"}, {"books", "📚", "Books of the Bible Race", "Tap the books in their order"},
         {"timeline", "⏳", "Bible Timeline", "What happened first, and what came next"}, {"verse", "🧩", "Verse Builder", "Put the words of the verse in order"}},
        {{"With a friend or the computer", ""},
         {"chess", "♟️", "Holy War (Chess)", "Chess against the computer or a friend"}, {"checkers", "⚪", "Checkers", "The old game of draughts"},
         {"c4", "🐟", "Loaves and Fishes", "Four in a row"}, {"ttt", "🕊️", "Fish & Dove", "Three in a row"}, {"mancala", "🫘", "Mancala", "Sow the seeds, gather the most"},
         {"tavli", "🎲", "Tavli (backgammon)", "Race your checkers home"}, {"morris", "⭕", "Nine Men’s Morris", "Make rows of three"},
         {"words", "🔠", "Word Builder", "Build words on the board, 1 to 4 players"}, {"journey", "🏛️", "Journey to Jerusalem", "A board game for 1 to 4 players"},
         {"duel", "⚔️", "Quiz Duel", "Who knows the Bible best?"}, {"hunt", "🔍", "Word Hunt", "Find words, alone or against a friend"},
         {"sudokurace", "🔢", "Sudoku Race", "The same Sudoku, who finishes first?"}, {"xwrace", "✏️", "Crossword Race", "The same crossword, side by side"},
         {"seekrace", "🔤", "Word Seek Race", "Who finds the words first?"}, {"verserace", "🧩", "Verse Race", "Who builds the verse first?"}, {"whoami2", "❓", "Who Am I? for two", "Take turns guessing"}},
        {{"Explore and play", ""},
         {"sail", "⛵", "In the Footsteps of Saint Paul", "Sail with Saint Paul through wind and storm, from harbour to harbour"}, {"tower", "🗼", "Control Tower", "Lead every plane safely to the runway, and keep them apart"},
         {"paul", "🗺️", "Paul’s Journeys", "Follow Saint Paul across the Great Sea"}, {"icons", "🖼️", "Icon Detective", "Know the saints by their symbols"},
         {"manna", "🍞", "Manna from Heaven", "Gather only what you need"}, {"jonah", "🐋", "Jonah’s Voyage", "Through the storm and out of the great fish"},
         {"twobytwo", "🦒", "Two by Two", "Send the animals into the ark in pairs"}, {"solitaire", "🀄", "Solitaire", "Bible Tiles or Bible Cards"},
         {"puzzle", "🧩", "Picture Puzzle", "Put the picture back together"}, {"diff", "👀", "Spot the Difference", "Find what has changed"}, {"measures", "📏", "How big? How long? How heavy?", "Measures in the Bible"}}};

    FunPage(Main m) {
        this.m = m;
        box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(12), K.dp(10), K.dp(12), K.dp(40));
        root = m.scrollPage(m.bar(m.barTitle(T.t("Good Fun"))), box);
        Old.move(m); fill();
    }

    public View view() { return root; }
    public boolean back() { return false; }
    public void show() { if (!sign().equals(shown)) { box.removeAllViews(); fill(); } }
    String shown = "";
    String sign() { StringBuilder b = new StringBuilder(K.lang()); for (String[][] g : GROUPS) for (int i = 1; i < g.length; i++) b.append(medal(g[i][0])); return b.toString(); }
    int medal(String id) { try { return Math.max(0, Math.min(3, Integer.parseInt(Play.kept(m).getString("trophy." + id, "0")))); } catch (Throwable t) { return 0; } }

    void fill() {
        shown = sign(); int[] n = new int[4]; for (String[][] g : GROUPS) for (int i = 1; i < g.length; i++) n[medal(g[i][0])]++;
        box.addView(K.text(m, "🏆 " + T.t("My trophies:") + "  🥇 " + n[3] + "  🥈 " + n[2] + "  🥉 " + n[1], 16, K.fg(), true));
        TextView intro = K.para(m, "Bible games for the whole family. They all work without the internet; only playing with a friend online needs it.", 14, K.dim());
        box.addView(intro);
        int cols = m.getResources().getDisplayMetrics().widthPixels > K.dp(560) ? 3 : 2;
        for (String[][] g : GROUPS) {
            TextView h = K.text(m, g[0][0], 15.5f, K.brand(), true); h.setPaddingRelative(K.dp(4), K.dp(16), 0, K.dp(6)); box.addView(h);
            GridLayout grid = new GridLayout(m); grid.setColumnCount(cols);
            for (int i = 1; i < g.length; i++) {
                final String[] x = g[i];
                LinearLayout c = new LinearLayout(m); c.setOrientation(LinearLayout.VERTICAL); c.setPaddingRelative(K.dp(12), K.dp(12), K.dp(12), K.dp(12));
                c.setBackground(K.round(K.card(), 14)); c.setElevation(K.dp(1.5f));
                c.addView(K.text(m, x[1], 28, K.fg(), false));
                c.addView(K.text(m, Play.word(x[2]) + (medal(x[0]) > 0 ? "  " + new String[]{"", "🥉", "🥈", "🥇"}[medal(x[0])] : ""), 15, K.fg(), true));
                TextView s = K.text(m, x[3], 12.5f, K.dim(), false); s.setMaxLines(2); c.addView(s);
                c.setForeground(m.getDrawable(android.R.drawable.list_selector_background));
                c.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { PlayActivity.open(m, x[0].equals("measures") ? "measures-kids" : x[0], ""); } });
                GridLayout.LayoutParams lp = new GridLayout.LayoutParams(GridLayout.spec(GridLayout.UNDEFINED), GridLayout.spec(GridLayout.UNDEFINED, 1f));
                lp.width = 0; K.margins(lp, K.dp(5), K.dp(5), K.dp(5), K.dp(5)); grid.addView(c, lp);
            }
            box.addView(grid);
        }
    }
}
