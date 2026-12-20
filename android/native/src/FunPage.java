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
         {"sudoku", "🔢", T.t("Sudoku"), "Fill every row, column and square with 1 to 9"}, {"seek", "🔤", T.t("Word Seek"), T.t("Find hidden Bible words in the grid")},
         {"crossword", "✏️", T.t("Bible Crossword"), "Read the clues and fill in the words"}, {"whoami", "❓", T.t("Who Am I?"), "Guess the Bible person from the clues"},
         {"memory", "🃏", T.t("Memory Match Master"), "Find each person and what goes with them"}, {"books", "📚", T.t("Books of the Bible Race"), "Tap the books in their order"},
         {"timeline", "⏳", T.t("Bible Timeline"), "What happened first, and what came next"}, {"verse", "🧩", T.t("Verse Builder"), "Put the words of the verse in order"}},
        {{"With a friend or the computer", ""},
         {"chess", "♟️", T.t("Holy War (Chess)"), "Chess against the computer or a friend"}, {"checkers", "⚪", T.t("Checkers"), "The old game of draughts"},
         {"c4", "🐟", T.t("Loaves and Fishes"), "Four in a row"}, {"ttt", "🕊️", T.t("Fish & Dove"), "Three in a row"}, {"mancala", "🫘", T.t("Mancala"), "Sow the seeds, gather the most"},
         {"tavli", "🎲", T.t("Tavli (backgammon)"), "Race your checkers home"}, {"morris", "⭕", T.t("Nine Men’s Morris"), "Make rows of three"},
         {"words", "🔠", "Word Builder", "Build words on the board, 1 to 4 players"}, {"journey", "🏛️", T.t("Journey to Jerusalem"), "A board game for 1 to 4 players"},
         {"duel", "⚔️", T.t("Quiz Duel"), "Who knows the Bible best?"}, {"hunt", "🔍", "Word Hunt", "Find words, alone or against a friend"},
         {"sudokurace", "🔢", T.t("Sudoku Race"), "The same Sudoku, who finishes first?"}, {"xwrace", "✏️", T.t("Crossword Race"), "The same crossword, side by side"},
         {"seekrace", "🔤", T.t("Word Seek Race"), "Who finds the words first?"}, {"verserace", "🧩", T.t("Verse Race"), "Who builds the verse first?"}, {"whoami2", "❓", T.t("Who Am I? for two"), "Take turns guessing"}},
        {{"Explore and play", ""},
         {"paul", "⛵", T.t("Paul’s Journeys"), "Follow Saint Paul across the Great Sea"}, {"icons", "🖼️", T.t("Icon Detective"), "Know the saints by their symbols"},
         {"manna", "🍞", T.t("Manna from Heaven"), "Gather only what you need"}, {"jonah", "🐋", T.t("Jonah’s Voyage"), "Through the storm and out of the great fish"},
         {"twobytwo", "🦒", T.t("Two by Two"), T.t("Send the animals into the ark in pairs")}, {"solitaire", "🀄", T.t("Solitaire"), "Bible Tiles or Bible Cards"},
         {"puzzle", "🧩", T.t("Picture Puzzle"), T.t("Put the picture back together")}, {"diff", "👀", T.t("Spot the Difference"), "Find what has changed"}, {"measures", "📏", T.t("How big? How long? How heavy?"), "Measures in the Bible"}}};

    FunPage(Main m) {
        this.m = m;
        box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPadding(K.dp(12), K.dp(10), K.dp(12), K.dp(40));
        root = m.scrollPage(m.bar(m.barTitle(T.t("Good Fun"))), box);
        fill();
    }

    public View view() { return root; }
    public boolean back() { return false; }
    public void show() {}

    void fill() {
        TextView intro = K.para(m, "Bible games for the whole family. Each game opens full screen; open the games once with the internet and they play without it.", 14, K.dim());
        box.addView(intro);
        int cols = m.getResources().getDisplayMetrics().widthPixels > K.dp(560) ? 3 : 2;
        for (String[][] g : GROUPS) {
            TextView h = K.text(m, g[0][0], 15.5f, K.brand(), true); h.setPadding(K.dp(4), K.dp(16), 0, K.dp(6)); box.addView(h);
            GridLayout grid = new GridLayout(m); grid.setColumnCount(cols);
            for (int i = 1; i < g.length; i++) {
                final String[] x = g[i];
                LinearLayout c = new LinearLayout(m); c.setOrientation(LinearLayout.VERTICAL); c.setPadding(K.dp(12), K.dp(12), K.dp(12), K.dp(12));
                c.setBackground(K.round(K.card(), 14)); c.setElevation(K.dp(1.5f));
                c.addView(K.text(m, x[1], 28, K.fg(), false));
                c.addView(K.text(m, x[2], 15, K.fg(), true));
                TextView s = K.text(m, x[3], 12.5f, K.dim(), false); s.setMaxLines(2); c.addView(s);
                c.setForeground(m.getDrawable(android.R.drawable.list_selector_background));
                c.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { if (x[0].equals("measures")) { PageActivity.open(m, PageActivity.MEASURES_KIDS); return; } GameActivity.open(m, GameActivity.game(x[0])); } });
                GridLayout.LayoutParams lp = new GridLayout.LayoutParams(GridLayout.spec(GridLayout.UNDEFINED), GridLayout.spec(GridLayout.UNDEFINED, 1f));
                lp.width = 0; lp.setMargins(K.dp(5), K.dp(5), K.dp(5), K.dp(5)); grid.addView(c, lp);
            }
            box.addView(grid);
        }
        TextView all = K.text(m, T.t("All games, and playing with friends online  →"), 15, K.accent(), true); all.setPadding(K.dp(4), K.dp(18), 0, 0); all.setGravity(Gravity.START);
        all.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { GameActivity.open(m, GameActivity.game("")); } });
        box.addView(all);
    }
}
