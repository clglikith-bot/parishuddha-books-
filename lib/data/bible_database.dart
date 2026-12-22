import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/bible_models.dart';

class BibleDatabase {
  static final BibleDatabase instance = BibleDatabase._();
  BibleDatabase._();

  Database? _bibleDb;
  Database? _userDb;
  bool _bibleReady = false;
  String? _initError;

  bool get isBibleReady => _bibleReady;
  String? get initError => _initError;

  Future<void> initialize() async {
    await _openUserDb();
    await _openBibleDb();
  }

  Future<void> _openBibleDb() async {
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(docsDir.path, 'parishuddha_grandham.db');

      if (!await File(dbPath).exists()) {
        final data = await rootBundle.load('assets/db/parishuddha_grandham.db');
        final bytes =
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        await File(dbPath).writeAsBytes(bytes, flush: true);
      }

      _bibleDb = await openDatabase(dbPath, readOnly: true);
      _bibleReady = true;
      _initError = null;
    } catch (e) {
      _bibleReady = false;
      _initError =
          'Offline Bible database not found. Run `python3 scripts/build_bible_db.py` before building the APK. ($e)';
    }
  }

  Future<void> _openUserDb() async {
    final dbDir = await getDatabasesPath();
    final userPath = p.join(dbDir, 'parishuddha_user_data.db');
    _userDb = await openDatabase(
      userPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE saved_verses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_id INTEGER NOT NULL,
            chapter INTEGER NOT NULL,
            verse INTEGER NOT NULL,
            telugu_text TEXT NOT NULL,
            roman_text TEXT NOT NULL,
            book_telugu TEXT NOT NULL,
            book_english TEXT NOT NULL,
            is_favorite INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL,
            UNIQUE(book_id, chapter, verse)
          );
        ''');
        await db.execute('''
          CREATE TABLE reading_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_id INTEGER NOT NULL,
            chapter INTEGER NOT NULL,
            verse INTEGER NOT NULL,
            book_telugu TEXT NOT NULL,
            book_english TEXT NOT NULL,
            read_at INTEGER NOT NULL
          );
        ''');
        await db.execute('''
          CREATE TABLE chapters_read (
            book_id INTEGER NOT NULL,
            chapter INTEGER NOT NULL,
            read_at INTEGER NOT NULL,
            PRIMARY KEY(book_id, chapter)
          );
        ''');
      },
    );
  }

  Future<List<BibleBook>> getBooks({String? testament}) async {
    if (_bibleDb == null) return [];
    final rows = await _bibleDb!.query(
      'books',
      where: testament != null ? 'testament = ?' : null,
      whereArgs: testament != null ? [testament] : null,
      orderBy: 'id ASC',
    );
    return rows.map(BibleBook.fromMap).toList();
  }

  Future<BibleBook?> getBook(int bookId) async {
    if (_bibleDb == null) return null;
    final rows = await _bibleDb!.query(
      'books',
      where: 'id = ?',
      whereArgs: [bookId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return BibleBook.fromMap(rows.first);
  }

  Future<List<BibleVerse>> getChapterVerses(int bookId, int chapter) async {
    if (_bibleDb == null) return [];
    final rows = await _bibleDb!.query(
      'verses',
      where: 'book_id = ? AND chapter = ?',
      whereArgs: [bookId, chapter],
      orderBy: 'verse ASC',
    );
    return rows.map(BibleVerse.fromMap).toList();
  }

  Future<BibleVerse?> getDailyVerse(DateTime date) async {
    if (_bibleDb == null) return null;
    final countRes =
        await _bibleDb!.rawQuery('SELECT COUNT(*) as c FROM daily_verses');
    final total = (countRes.first['c'] as int?) ?? 0;
    if (total == 0) return null;

    final dayOfYear =
        date.difference(DateTime(date.year, 1, 1)).inDays + date.year;
    final dayIdx = dayOfYear % total;
    final dailyRows = await _bibleDb!.query(
      'daily_verses',
      where: 'day_index = ?',
      whereArgs: [dayIdx],
      limit: 1,
    );
    if (dailyRows.isEmpty) return null;
    final row = dailyRows.first;
    final verses = await _bibleDb!.query(
      'verses',
      where: 'book_id = ? AND chapter = ? AND verse = ?',
      whereArgs: [row['book_id'], row['chapter'], row['verse']],
      limit: 1,
    );
    if (verses.isEmpty) return null;
    return BibleVerse.fromMap(verses.first);
  }

  Future<List<BibleVerse>> searchVerses(String query,
      {String? testament, int limit = 100}) async {
    if (_bibleDb == null) return [];
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    // Try FTS5 prefix search first; fall back to LIKE for partial Telugu substrings
    try {
      final safe = trimmed.replaceAll('"', '');
      final sql = StringBuffer('''
        SELECT v.* FROM verses v
        INNER JOIN verses_fts f ON f.rowid = v.id
        INNER JOIN books b ON b.id = v.book_id
        WHERE verses_fts MATCH ?
      ''');
      final args = <dynamic>['"$safe"*'];
      if (testament != null) {
        sql.write(' AND b.testament = ?');
        args.add(testament);
      }
      sql.write(' ORDER BY v.book_id, v.chapter, v.verse LIMIT ?');
      args.add(limit);

      final ftsRows = await _bibleDb!.rawQuery(sql.toString(), args);
      if (ftsRows.isNotEmpty) {
        return ftsRows.map(BibleVerse.fromMap).toList();
      }
    } catch (_) {
      // Fall through to LIKE query
    }

    final likeSql = StringBuffer('''
      SELECT v.* FROM verses v
      INNER JOIN books b ON b.id = v.book_id
      WHERE (v.telugu_text LIKE ? OR LOWER(v.roman_text) LIKE LOWER(?))
    ''');
    final likeArgs = <dynamic>['%$trimmed%', '%$trimmed%'];
    if (testament != null) {
      likeSql.write(' AND b.testament = ?');
      likeArgs.add(testament);
    }
    likeSql.write(' ORDER BY v.book_id, v.chapter, v.verse LIMIT ?');
    likeArgs.add(limit);

    final rows = await _bibleDb!.rawQuery(likeSql.toString(), likeArgs);
    return rows.map(BibleVerse.fromMap).toList();
  }

  // ---------------- User Data (Bookmarks, Favorites, History, Progress) ----------------

  Future<List<SavedVerseItem>> getSavedVerses({bool? favoritesOnly}) async {
    if (_userDb == null) return [];
    final rows = await _userDb!.query(
      'saved_verses',
      where: favoritesOnly == true ? 'is_favorite = 1' : null,
      orderBy: 'created_at DESC',
    );
    return rows.map(SavedVerseItem.fromMap).toList();
  }

  Future<void> upsertSavedVerse({
    required BibleVerse verse,
    required BibleBook book,
    required bool isFavorite,
  }) async {
    if (_userDb == null) return;
    await _userDb!.insert(
      'saved_verses',
      {
        'book_id': verse.bookId,
        'chapter': verse.chapter,
        'verse': verse.verse,
        'telugu_text': verse.teluguText,
        'roman_text': verse.romanText,
        'book_telugu': book.teluguName,
        'book_english': book.englishName,
        'is_favorite': isFavorite ? 1 : 0,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeSavedVerse(int bookId, int chapter, int verse) async {
    if (_userDb == null) return;
    await _userDb!.delete(
      'saved_verses',
      where: 'book_id = ? AND chapter = ? AND verse = ?',
      whereArgs: [bookId, chapter, verse],
    );
  }

  Future<void> recordReadingHistory({
    required BibleBook book,
    required int chapter,
    required int verse,
  }) async {
    if (_userDb == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await _userDb!.insert('reading_history', {
      'book_id': book.id,
      'chapter': chapter,
      'verse': verse,
      'book_telugu': book.teluguName,
      'book_english': book.englishName,
      'read_at': now,
    });
    await _userDb!.insert(
      'chapters_read',
      {'book_id': book.id, 'chapter': chapter, 'read_at': now},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ReadingHistoryItem>> getReadingHistory({int limit = 50}) async {
    if (_userDb == null) return [];
    final rows = await _userDb!.query(
      'reading_history',
      orderBy: 'read_at DESC',
      limit: limit,
    );
    return rows.map(ReadingHistoryItem.fromMap).toList();
  }

  Future<int> getChaptersReadCount() async {
    if (_userDb == null) return 0;
    final res =
        await _userDb!.rawQuery('SELECT COUNT(*) as c FROM chapters_read');
    return (res.first['c'] as int?) ?? 0;
  }
}
