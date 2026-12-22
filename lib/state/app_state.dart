import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/bible_database.dart';
import '../models/bible_models.dart';
import '../models/reading_mode.dart';

class AppState extends ChangeNotifier {
  static const _kReadingMode = 'reading_mode';
  static const _kFontSize = 'font_size';
  static const _kDarkMode = 'dark_mode';
  static const _kLastBook = 'last_book_id';
  static const _kLastChapter = 'last_chapter';
  static const _kLastVerse = 'last_verse';

  final BibleDatabase _db = BibleDatabase.instance;

  ReadingMode _readingMode = ReadingMode.both;
  double _fontSize = 18.0;
  bool _isDarkMode = false;
  ReadingPosition _lastPosition = const ReadingPosition();
  List<BibleBook> _books = [];
  Map<int, BibleBook> _bookMap = {};
  List<SavedVerseItem> _savedVerses = [];
  List<ReadingHistoryItem> _history = [];
  BibleVerse? _dailyVerse;
  int _chaptersReadCount = 0;
  bool _loading = true;

  ReadingMode get readingMode => _readingMode;
  double get fontSize => _fontSize;
  bool get isDarkMode => _isDarkMode;
  ReadingPosition get lastPosition => _lastPosition;
  List<BibleBook> get books => _books;
  List<BibleBook> get oldTestamentBooks =>
      _books.where((b) => b.testament == 'OT').toList();
  List<BibleBook> get newTestamentBooks =>
      _books.where((b) => b.testament == 'NT').toList();
  List<SavedVerseItem> get bookmarks => _savedVerses;
  List<SavedVerseItem> get favorites =>
      _savedVerses.where((v) => v.isFavorite).toList();
  List<ReadingHistoryItem> get history => _history;
  BibleVerse? get dailyVerse => _dailyVerse;
  int get chaptersReadCount => _chaptersReadCount;
  bool get isLoading => _loading;
  bool get isBibleReady => _db.isBibleReady;
  String? get initError => _db.initError;

  BibleBook? bookById(int id) => _bookMap[id];

  Future<void> init() async {
    _loading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    _readingMode = ReadingMode.fromStorage(prefs.getString(_kReadingMode));
    _fontSize = prefs.getDouble(_kFontSize) ?? 18.0;
    _isDarkMode = prefs.getBool(_kDarkMode) ?? false;
    _lastPosition = ReadingPosition(
      bookId: prefs.getInt(_kLastBook) ?? 1,
      chapter: prefs.getInt(_kLastChapter) ?? 1,
      verse: prefs.getInt(_kLastVerse) ?? 1,
    );

    await _db.initialize();
    if (_db.isBibleReady) {
      _books = await _db.getBooks();
      _bookMap = {for (final b in _books) b.id: b};
      _dailyVerse = await _db.getDailyVerse(DateTime.now());
    }

    await refreshUserData();
    _loading = false;
    notifyListeners();
  }

  Future<void> refreshUserData() async {
    _savedVerses = await _db.getSavedVerses();
    _history = await _db.getReadingHistory();
    _chaptersReadCount = await _db.getChaptersReadCount();
    notifyListeners();
  }

  Future<void> setReadingMode(ReadingMode mode) async {
    if (_readingMode == mode) return;
    _readingMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kReadingMode, mode.storageKey);
  }

  Future<void> setFontSize(double size) async {
    _fontSize = size.clamp(14.0, 28.0);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kFontSize, _fontSize);
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkMode, value);
  }

  Future<void> updateLastPosition(int bookId, int chapter, int verse) async {
    _lastPosition =
        ReadingPosition(bookId: bookId, chapter: chapter, verse: verse);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kLastBook, bookId);
    await prefs.setInt(_kLastChapter, chapter);
    await prefs.setInt(_kLastVerse, verse);

    final book = _bookMap[bookId];
    if (book != null) {
      await _db.recordReadingHistory(book: book, chapter: chapter, verse: verse);
      _history = await _db.getReadingHistory();
      _chaptersReadCount = await _db.getChaptersReadCount();
    }
    notifyListeners();
  }

  bool isBookmarked(int bookId, int chapter, int verse) => _savedVerses.any(
        (s) => s.bookId == bookId && s.chapter == chapter && s.verse == verse,
      );

  bool isFavorite(int bookId, int chapter, int verse) => _savedVerses.any(
        (s) =>
            s.bookId == bookId &&
            s.chapter == chapter &&
            s.verse == verse &&
            s.isFavorite,
      );

  Future<void> toggleBookmark(BibleVerse verse, BibleBook book) async {
    if (isBookmarked(verse.bookId, verse.chapter, verse.verse)) {
      await _db.removeSavedVerse(verse.bookId, verse.chapter, verse.verse);
    } else {
      await _db.upsertSavedVerse(verse: verse, book: book, isFavorite: false);
    }
    await refreshUserData();
  }

  Future<void> toggleFavorite(BibleVerse verse, BibleBook book) async {
    final currentFav = isFavorite(verse.bookId, verse.chapter, verse.verse);
    await _db.upsertSavedVerse(
      verse: verse,
      book: book,
      isFavorite: !currentFav,
    );
    await refreshUserData();
  }

  String formatVerseForShare(BibleVerse verse, BibleBook book) {
    final header = '${book.teluguName} (${book.englishName}) ${verse.chapter}:${verse.verse}';
    switch (_readingMode) {
      case ReadingMode.teluguOnly:
        return '$header\n${verse.teluguText}\n— పరిశుద్ధ గ్రంథము';
      case ReadingMode.romanTeluguOnly:
        return '$header\n${verse.romanText}\n— Parishuddha Grandham';
      case ReadingMode.both:
        return '$header\n${verse.teluguText}\n${verse.romanText}\n— పరిశుద్ధ గ్రంథము (Parishuddha Grandham)';
    }
  }
}
