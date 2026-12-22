import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../data/bible_database.dart';
import '../models/bible_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/reading_mode_selector.dart';
import '../widgets/verse_tile.dart';

class ReaderScreen extends StatefulWidget {
  final AppState appState;
  final int initialBookId;
  final int initialChapter;
  final int initialVerse;

  const ReaderScreen({
    super.key,
    required this.appState,
    required this.initialBookId,
    required this.initialChapter,
    this.initialVerse = 1,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final BibleDatabase _db = BibleDatabase.instance;
  final ScrollController _scrollController = ScrollController();

  late int _bookId;
  late int _chapter;
  int _highlightedVerse = 1;
  List<BibleVerse> _verses = [];
  Map<int, GlobalKey> _verseKeys = {};
  bool _loadingChapter = true;

  @override
  void initState() {
    super.initState();
    _bookId = widget.initialBookId;
    _chapter = widget.initialChapter;
    _highlightedVerse = widget.initialVerse;
    _loadChapter(scrollToVerse: widget.initialVerse);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadChapter({int scrollToVerse = 1}) async {
    setState(() => _loadingChapter = true);
    final verses = await _db.getChapterVerses(_bookId, _chapter);
    if (!mounted) return;

    _verseKeys = {for (final v in verses) v.verse: GlobalKey()};
    setState(() {
      _verses = verses;
      _highlightedVerse = scrollToVerse;
      _loadingChapter = false;
    });

    await widget.appState.updateLastPosition(_bookId, _chapter, scrollToVerse);

    if (scrollToVerse > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToVerse(scrollToVerse);
      });
    } else if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _scrollToVerse(int verseNum) {
    final key = _verseKeys[verseNum];
    if (key?.currentContext != null) {
      Scrollable.ensureVisible(
        key!.currentContext!,
        duration: const Duration(milliseconds: 280),
        alignment: 0.12,
      );
    }
  }

  /// Finds the currently visible top verse so switching 3-way reading modes
  /// never loses the user's exact reading position.
  int _detectTopVisibleVerse() {
    for (final v in _verses) {
      final ctx = _verseKeys[v.verse]?.currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null) continue;
      final pos = box.localToGlobal(Offset.zero);
      if (pos.dy >= 90) {
        return v.verse;
      }
    }
    return _highlightedVerse;
  }

  void _goPreviousChapter() {
    final book = widget.appState.bookById(_bookId);
    if (book == null) return;
    if (_chapter > 1) {
      _chapter--;
      _loadChapter();
    } else if (_bookId > 1) {
      _bookId--;
      final prevBook = widget.appState.bookById(_bookId);
      _chapter = prevBook?.chapterCount ?? 1;
      _loadChapter();
    }
  }

  void _goNextChapter() {
    final book = widget.appState.bookById(_bookId);
    if (book == null) return;
    if (_chapter < book.chapterCount) {
      _chapter++;
      _loadChapter();
    } else if (_bookId < 66) {
      _bookId++;
      _chapter = 1;
      _loadChapter();
    }
  }

  void _showVerseActions(BibleVerse verse, BibleBook book) {
    final isBm = widget.appState.isBookmarked(verse.bookId, verse.chapter, verse.verse);
    final isFav = widget.appState.isFavorite(verse.bookId, verse.chapter, verse.verse);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${book.teluguName} (${book.englishName}) ${verse.chapter}:${verse.verse}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    avatar: Icon(isBm ? Icons.bookmark : Icons.bookmark_border),
                    label: Text(isBm ? 'Remove Bookmark' : 'Bookmark'),
                    onPressed: () {
                      widget.appState.toggleBookmark(verse, book);
                      Navigator.pop(ctx);
                    },
                  ),
                  ActionChip(
                    avatar: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.redAccent : null,
                    ),
                    label: Text(isFav ? 'Unfavorite' : 'Favorite'),
                    onPressed: () {
                      widget.appState.toggleFavorite(verse, book);
                      Navigator.pop(ctx);
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.copy_rounded),
                    label: const Text('Copy'),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(
                        text: widget.appState.formatVerseForShare(verse, book),
                      ));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Verse copied')),
                      );
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.share_rounded),
                    label: const Text('Share'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      Share.share(widget.appState.formatVerseForShare(verse, book));
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showQuickNavigationSheet() {
    final currentBook = widget.appState.bookById(_bookId);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DefaultTabController(
        length: 3,
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.68,
          child: Column(
            children: [
              const TabBar(
                indicatorColor: AppColors.gold,
                tabs: [
                  Tab(text: 'Book'),
                  Tab(text: 'Chapter'),
                  Tab(text: 'Verse'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    // Books
                    ListView.builder(
                      itemCount: widget.appState.books.length,
                      itemBuilder: (_, idx) {
                        final b = widget.appState.books[idx];
                        return ListTile(
                          selected: b.id == _bookId,
                          title: Text(b.teluguName),
                          subtitle: Text('${b.englishName} • ${b.romanName}'),
                          trailing: Text('${b.chapterCount} ch'),
                          onTap: () {
                            Navigator.pop(ctx);
                            _bookId = b.id;
                            _chapter = 1;
                            _loadChapter();
                          },
                        );
                      },
                    ),
                    // Chapters
                    GridView.builder(
                      padding: const EdgeInsets.all(14),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemCount: currentBook?.chapterCount ?? 1,
                      itemBuilder: (_, idx) {
                        final ch = idx + 1;
                        return OutlinedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _chapter = ch;
                            _loadChapter();
                          },
                          child: Text('$ch'),
                        );
                      },
                    ),
                    // Verses
                    GridView.builder(
                      padding: const EdgeInsets.all(14),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemCount: _verses.length,
                      itemBuilder: (_, idx) {
                        final v = _verses[idx].verse;
                        return OutlinedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            setState(() => _highlightedVerse = v);
                            _scrollToVerse(v);
                          },
                          child: Text('$v'),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFontSizeSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ListenableBuilder(
        listenable: widget.appState,
        builder: (ctx, __) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Font Size',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text('${widget.appState.fontSize.toInt()} sp'),
                ],
              ),
              Slider(
                min: 14,
                max: 28,
                divisions: 14,
                value: widget.appState.fontSize,
                onChanged: widget.appState.setFontSize,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final book = widget.appState.bookById(_bookId);
        final title = book != null
            ? '${book.teluguName} $_chapter'
            : 'Chapter $_chapter';
        final subtitle = book != null ? '${book.englishName} $_chapter' : '';

        return Scaffold(
          appBar: AppBar(
            title: InkWell(
              onTap: _showQuickNavigationSheet,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_drop_down_rounded, size: 22),
                    ],
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.softGold,
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Font Size',
                icon: const Icon(Icons.text_fields_rounded),
                onPressed: _showFontSizeSheet,
              ),
            ],
          ),
          body: Column(
            children: [
              // Always-accessible 3-Way Reading Mode Selector
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                child: ReadingModeSelector(
                  compact: true,
                  selected: widget.appState.readingMode,
                  onChanged: (newMode) async {
                    // Capture exact visible verse BEFORE switching mode
                    final anchorVerse = _detectTopVisibleVerse();
                    await widget.appState.setReadingMode(newMode);
                    // Restore exact verse position after layout updates
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _scrollToVerse(anchorVerse);
                    });
                  },
                ),
              ),
              Expanded(
                child: _loadingChapter
                    ? const Center(child: CircularProgressIndicator())
                    : _verses.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                'No verses loaded. Please generate assets/db/parishuddha_grandham.db using scripts/build_bible_db.py.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(10, 6, 10, 24),
                            child: Column(
                              children: _verses.map((v) {
                                return KeyedSubtree(
                                  key: _verseKeys[v.verse],
                                  child: VerseTile(
                                    verse: v,
                                    mode: widget.appState.readingMode,
                                    fontSize: widget.appState.fontSize,
                                    isBookmarked: widget.appState.isBookmarked(
                                        v.bookId, v.chapter, v.verse),
                                    isFavorite: widget.appState.isFavorite(
                                        v.bookId, v.chapter, v.verse),
                                    isHighlighted:
                                        v.verse == _highlightedVerse &&
                                            _highlightedVerse > 1,
                                    onTap: () {
                                      if (book != null) {
                                        _showVerseActions(v, book);
                                      }
                                    },
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
              ),
              // Bottom Chapter Navigation Bar
              SafeArea(
                top: false,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                          color: AppColors.gold.withValues(alpha: 0.25)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed:
                            (_bookId == 1 && _chapter == 1) ? null : _goPreviousChapter,
                        icon: const Icon(Icons.chevron_left_rounded),
                        label: const Text('Previous'),
                      ),
                      Text(
                        book != null
                            ? 'Ch $_chapter / ${book.chapterCount}'
                            : 'Ch $_chapter',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.gold,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: (_bookId == 66 &&
                                book != null &&
                                _chapter == book.chapterCount)
                            ? null
                            : _goNextChapter,
                        icon: const Icon(Icons.chevron_right_rounded),
                        label: const Text('Next'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
