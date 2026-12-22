class BibleBook {
  final int id;
  final String code;
  final String testament; // 'OT' or 'NT'
  final String englishName;
  final String teluguName;
  final String romanName;
  final int chapterCount;

  const BibleBook({
    required this.id,
    required this.code,
    required this.testament,
    required this.englishName,
    required this.teluguName,
    required this.romanName,
    required this.chapterCount,
  });

  factory BibleBook.fromMap(Map<String, dynamic> map) => BibleBook(
        id: map['id'] as int,
        code: map['code'] as String,
        testament: map['testament'] as String,
        englishName: map['english_name'] as String,
        teluguName: map['telugu_name'] as String,
        romanName: map['roman_name'] as String,
        chapterCount: (map['chapter_count'] as int?) ?? 1,
      );
}

class BibleVerse {
  final int id;
  final int bookId;
  final int chapter;
  final int verse;
  final String teluguText;
  final String romanText;

  const BibleVerse({
    required this.id,
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.teluguText,
    required this.romanText,
  });

  String get refKey => '$bookId:$chapter:$verse';

  factory BibleVerse.fromMap(Map<String, dynamic> map) => BibleVerse(
        id: map['id'] as int,
        bookId: map['book_id'] as int,
        chapter: map['chapter'] as int,
        verse: map['verse'] as int,
        teluguText: map['telugu_text'] as String,
        romanText: map['roman_text'] as String,
      );
}

class SavedVerseItem {
  final int id;
  final int bookId;
  final int chapter;
  final int verse;
  final String teluguText;
  final String romanText;
  final String bookTelugu;
  final String bookEnglish;
  final bool isFavorite;
  final DateTime createdAt;

  const SavedVerseItem({
    required this.id,
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.teluguText,
    required this.romanText,
    required this.bookTelugu,
    required this.bookEnglish,
    required this.isFavorite,
    required this.createdAt,
  });

  factory SavedVerseItem.fromMap(Map<String, dynamic> map) => SavedVerseItem(
        id: map['id'] as int,
        bookId: map['book_id'] as int,
        chapter: map['chapter'] as int,
        verse: map['verse'] as int,
        teluguText: map['telugu_text'] as String,
        romanText: map['roman_text'] as String,
        bookTelugu: map['book_telugu'] as String,
        bookEnglish: map['book_english'] as String,
        isFavorite: (map['is_favorite'] as int) == 1,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      );
}

class ReadingHistoryItem {
  final int id;
  final int bookId;
  final int chapter;
  final int verse;
  final String bookTelugu;
  final String bookEnglish;
  final DateTime readAt;

  const ReadingHistoryItem({
    required this.id,
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.bookTelugu,
    required this.bookEnglish,
    required this.readAt,
  });

  factory ReadingHistoryItem.fromMap(Map<String, dynamic> map) =>
      ReadingHistoryItem(
        id: map['id'] as int,
        bookId: map['book_id'] as int,
        chapter: map['chapter'] as int,
        verse: map['verse'] as int,
        bookTelugu: map['book_telugu'] as String,
        bookEnglish: map['book_english'] as String,
        readAt: DateTime.fromMillisecondsSinceEpoch(map['read_at'] as int),
      );
}

class ReadingPosition {
  final int bookId;
  final int chapter;
  final int verse;

  const ReadingPosition({
    this.bookId = 1,
    this.chapter = 1,
    this.verse = 1,
  });
}
