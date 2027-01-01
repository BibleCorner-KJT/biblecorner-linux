package kg;
import kg.App.Def;
class Games {
  static var L3 = ['easy', 'medium', 'hard'];
  public static var all:Array<Def> = [
    { id: 'chess', icon: '♟️', name: 'Holy War (Chess)', blurb: 'Chess: the side of good against the side of evil', levels: L3, make: function(a):Game return new Chess(a) },
    { id: 'c4', icon: '🍞', name: 'Loaves and Fishes', blurb: 'Four in a row: the computer, a friend, or online', levels: L3, make: function(a):Game return new Boards.C4(a) },
    { id: 'checkers', icon: '⛀', name: 'Checkers', blurb: 'Jump, take and be crowned king', levels: L3, make: function(a):Game return new Boards.CK(a) },
    { id: 'mancala', icon: '🌰', name: 'Mancala', blurb: 'Sow the seeds and fill your store: an old game of Bible lands', levels: L3, make: function(a):Game return new Boards.MC(a) },
    { id: 'morris', icon: '⚪', name: 'Nine Men’s Morris', blurb: 'Make rows of three: one of the oldest games in the world', levels: L3, make: function(a):Game return new Boards.NM(a) },
    { id: 'ttt', icon: '🐟', name: 'Fish & Dove', blurb: 'Three in a row: play the computer or a friend', levels: L3, make: function(a):Game return new Boards.TT(a) }
    , { id: 'sudoku', icon: '🧮', name: 'Sudoku', blurb: 'Fill the grid with 1 to 9: four levels, up to Ultra Hard', levels: ['easy', 'medium', 'hard', 'ultra'], make: function(a):Game return new kg.Sudoku(a) }
    , { id: 'seek', icon: '🔍', name: 'Word Seek', blurb: 'Find hidden Bible words in the grid', levels: L3, make: function(a):Game return new Words.Seek(a) }
    , { id: 'crossword', icon: '✏️', name: 'Bible Crossword', blurb: 'A brand-new crossword with Bible clues every time', levels: L3, make: function(a):Game return new Words.Cross(a) }
    , { id: 'verse', icon: '📜', name: 'Verse Builder', blurb: 'Put the words of a memory verse back in order', levels: L3, make: function(a):Game return new Words.VerseB(a) }
    , { id: 'timeline', icon: '⏳', name: 'Bible Timeline', blurb: 'Put Bible events in order, from Creation to Pentecost', levels: L3, make: function(a):Game return new Quiz.Timeline(a) }
    , { id: 'books', icon: '📚', name: 'Books of the Bible Race', blurb: 'Old or New Testament? Race the clock', levels: L3, make: function(a):Game return new Quiz.Books(a) }
    , { id: 'memory', icon: '🃏', name: 'Memory Match Master', blurb: 'Match saints with symbols, people with stories', levels: L3, make: function(a):Game return new Quiz.Memory(a) }
    , { id: 'whoami', icon: '❓', name: 'Who Am I?', blurb: 'Read the clues and guess the Bible person', levels: L3, make: function(a):Game return new Quiz.WhoAmI(a) }
    , { id: 'icons', icon: '🖼️', name: 'Icon Detective', blurb: 'Recognise saints in icons by their symbols', levels: L3, make: function(a):Game return new Quiz.Icons(a) }
    , { id: 'hunt', icon: '🔤', name: 'Word Hunt', blurb: 'Find words in a grid of letters, alone or against a friend', levels: L3, langs: ['en'], make: function(a):Game return new Quiz.HuntG(a) }
    , { id: 'sudokurace', icon: '⏱️', name: 'Sudoku Race', blurb: 'The same Sudoku for two, timed: who solves it first?', levels: L3, make: function(a):Game return Quiz.Race.of(a, 'sudokurace') }
    , { id: 'xwrace', icon: '⏱️', name: 'Crossword Race', blurb: 'The same crossword for two, timed: who fills it in first?', levels: L3, make: function(a):Game return Quiz.Race.of(a, 'xwrace') }
    , { id: 'seekrace', icon: '🔍', name: 'Word Seek Race', blurb: 'The same hidden words for two: who finds them all first?', levels: L3, make: function(a):Game return Quiz.Race.of(a, 'seekrace') }
    , { id: 'verserace', icon: '📜', name: 'Verse Race', blurb: 'The same memory verses for two: who puts them back in order first?', levels: L3, make: function(a):Game return Quiz.Race.of(a, 'verserace') }
    , { id: 'tavli', icon: '🎲', name: 'Tavli (backgammon)', blurb: 'Race your checkers home: the game of Greek and Arab homes', levels: L3, make: function(a):Game return new Party.TV(a) }
    , { id: 'duel', icon: '⚔️', name: 'Quiz Duel', blurb: 'Who knows the Bible best? Play the computer or a friend', levels: L3, make: function(a):Game return new Party.Duel(a) }
    , { id: 'whoami2', icon: '❓', name: 'Who Am I? for two', blurb: 'Guess your friend’s secret Bible person with yes-or-no questions', levels: [], make: function(a):Game return new Party.WhoTwo(a) }
    , { id: 'words', icon: '🧩', name: 'Word Builder', blurb: 'Build English words on the board: against the computer, or 2 to 4 players', levels: L3, langs: ['en'], make: function(a):Game return new WordB(a) }
    , { id: 'solitaire', icon: '🃏', name: 'Solitaire', blurb: 'Bible Tiles (Mahjong) or Bible Cards: you choose', levels: L3, make: function(a):Game return new Calm.SolitaireG(a) }
    , { id: 'puzzle', icon: '🧩', name: 'Picture Puzzle', blurb: 'Put the picture back together', levels: L3, make: function(a):Game return new Calm.Pic(a) }
    , { id: 'diff', icon: '🔎', name: 'Spot the Difference', blurb: 'Find what has changed between two pictures', levels: L3, make: function(a):Game return new Calm.Diff(a) }
    , { id: 'manna', icon: '🍞', name: 'Manna from Heaven', blurb: 'Gather God’s bread in the desert, but only what you need', levels: L3, make: function(a):Game return new Act.Manna(a) }
    , { id: 'jonah', icon: '⛵', name: 'Jonah’s Voyage', blurb: 'Sail through the storm and out of the great fish', levels: L3, make: function(a):Game return new Act.Jonah(a) }
    , { id: 'twobytwo', icon: '🐾', name: 'Two by Two', blurb: 'Send the animals into the ark in pairs', levels: L3, make: function(a):Game return new Act.Two(a) }
    , { id: 'journey', icon: '🏛️', name: 'Journey to Jerusalem', blurb: 'Board game for 1–4 players: climb the ladders of good deeds, beware the serpents, and reach the Temple', levels: L3, make: function(a):Game return new Journey(a) }
    , { id: 'paul', icon: '🗺️', name: 'Paul’s Journeys', blurb: 'Read the verses from Acts and follow Saint Paul across the Great Sea', levels: L3, make: function(a):Game return new Paul(a) }
    , { id: 'sail', icon: '⛵', name: 'In the Footsteps of Saint Paul', blurb: 'Sail with Saint Paul through wind and storm, from harbour to harbour', levels: [], make: function(a):Game return new Sail(a) }
    , { id: 'tower', icon: '🗼', name: 'Control Tower', blurb: 'Lead every plane safely to the runway, and keep them apart', levels: [], make: function(a):Game return new Tower(a) }
  ];
  public static function find(id:String):Def { for (g in all) if (g.id == id) return g; for (g in pages) if (g.id == id) return g; return null; }
  public static var pages:Array<Def> = [
    { id: 'helps', icon: '🕯️', name: 'Daily Helps', blurb: '', levels: [], page: true, make: function(a):Game return new Helps(a) },
    { id: 'atlas', icon: '🗺️', name: 'Living Atlas', blurb: '', levels: [], page: true, make: function(a):Game return new Atlas(a) },
    { id: 'alphabet', icon: '𐤀', name: 'The alphabet of the Bible lands', blurb: '', levels: [], page: true, make: function(a):Game return new Learn.Alphabet(a) },
    { id: 'measures', icon: '⚖️', name: 'Measures and money in the Bible', blurb: '', levels: [], page: true, make: function(a):Game return new Learn.Measures(a) },
    { id: 'measures-kids', icon: '📏', name: 'How big? How long? How heavy?', blurb: '', levels: [], page: true, make: function(a):Game return new Learn.MeasuresKids(a) }
  ];
}
