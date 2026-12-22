import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../models/bible_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/reading_mode_selector.dart';
import 'books_screen.dart';
import 'bookmarks_screen.dart';
import 'reader_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState appState;

  const HomeScreen({super.key, required this.appState});

  void _openReader(BuildContext context, int bookId, int chapter, {int verse = 1}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          appState: appState,
          initialBookId: bookId,
          initialChapter: chapter,
          initialVerse: verse,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final lastBook = appState.bookById(appState.lastPosition.bookId);
        final daily = appState.dailyVerse;
        final dailyBook = daily != null ? appState.bookById(daily.bookId) : null;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 152,
                pinned: true,
                backgroundColor:
                    isDark ? AppColors.darkSurface : AppColors.forestGreen,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? [AppColors.deepForest, AppColors.darkSurface]
                            : [AppColors.deepForest, AppColors.forestGreen],
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.gold.withValues(alpha: 0.45),
                                ),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                color: AppColors.softGold,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'పరిశుద్ధ గ్రంథము',
                                    style: TextStyle(
                                      color: AppColors.cream,
                                      fontSize: 23,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Parishuddha Grandham • Offline Telugu Bible',
                                    style: TextStyle(
                                      color: AppColors.softGold,
                                      fontSize: 12.5,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    tooltip: 'Search Bible',
                    icon: const Icon(Icons.search_rounded),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SearchScreen(appState: appState),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Reading Settings',
                    icon: const Icon(Icons.tune_rounded),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SettingsScreen(appState: appState),
                      ),
                    ),
                  ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (!appState.isBibleReady && appState.initError != null)
                      _DatabaseSetupBanner(message: appState.initError!),

                    // Three-way quick selector right on Home
                    ReadingModeSelector(
                      selected: appState.readingMode,
                      onChanged: appState.setReadingMode,
                    ),
                    const SizedBox(height: 16),

                    // Continue Reading Card
                    _ContinueReadingCard(
                      book: lastBook,
                      chapter: appState.lastPosition.chapter,
                      verse: appState.lastPosition.verse,
                      chaptersRead: appState.chaptersReadCount,
                      onTap: () => _openReader(
                        context,
                        appState.lastPosition.bookId,
                        appState.lastPosition.chapter,
                        verse: appState.lastPosition.verse,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Old Testament & New Testament Grid
                    Row(
                      children: [
                        Expanded(
                          child: _TestamentCard(
                            teluguTitle: 'పాత నిబంధన',
                            englishTitle: 'Old Testament',
                            subtitle: '39 Books',
                            icon: Icons.auto_stories_rounded,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => BooksScreen(
                                  appState: appState,
                                  initialTab: 0,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TestamentCard(
                            teluguTitle: 'కొత్త నిబంధన',
                            englishTitle: 'New Testament',
                            subtitle: '27 Books',
                            icon: Icons.book_rounded,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => BooksScreen(
                                  appState: appState,
                                  initialTab: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Daily Bible Verse Card
                    if (daily != null && dailyBook != null)
                      _DailyVerseCard(
                        verse: daily,
                        book: dailyBook,
                        appState: appState,
                        onOpen: () => _openReader(
                          context,
                          daily.bookId,
                          daily.chapter,
                          verse: daily.verse,
                        ),
                      ),
                    const SizedBox(height: 16),

                    // Quick Action Tiles
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 2.3,
                      children: [
                        _QuickTile(
                          icon: Icons.bookmark_rounded,
                          title: 'Bookmarks',
                          subtitle: '${appState.bookmarks.length} saved',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => BookmarksScreen(
                                appState: appState,
                                initialTab: 0,
                              ),
                            ),
                          ),
                        ),
                        _QuickTile(
                          icon: Icons.search_rounded,
                          title: 'Search Bible',
                          subtitle: 'Telugu & Roman',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SearchScreen(appState: appState),
                            ),
                          ),
                        ),
                        _QuickTile(
                          icon: Icons.history_rounded,
                          title: 'Reading History',
                          subtitle: '${appState.history.length} recent',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => BookmarksScreen(
                                appState: appState,
                                initialTab: 2,
                              ),
                            ),
                          ),
                        ),
                        _QuickTile(
                          icon: Icons.settings_rounded,
                          title: 'Reading Settings',
                          subtitle: 'Theme, Font, Mode',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SettingsScreen(appState: appState),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DatabaseSetupBanner extends StatelessWidget {
  final String message;
  const _DatabaseSetupBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.shade700),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Colors.amber.shade900),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueReadingCard extends StatelessWidget {
  final BibleBook? book;
  final int chapter;
  final int verse;
  final int chaptersRead;
  final VoidCallback onTap;

  const _ContinueReadingCard({
    required this.book,
    required this.chapter,
    required this.verse,
    required this.chaptersRead,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (chaptersRead / 1189.0).clamp(0.0, 1.0);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.play_circle_fill_rounded,
                      color: AppColors.gold, size: 22),
                  const SizedBox(width: 8),
                  const Text(
                    'CONTINUE READING',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: AppColors.gold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${(progress * 100).toStringAsFixed(1)}% read',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                book != null
                    ? '${book!.teluguName} $chapter:$verse'
                    : 'ఆదికాండము 1:1',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                book != null
                    ? '${book!.englishName} Chapter $chapter, Verse $verse'
                    : 'Genesis Chapter 1, Verse 1',
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: AppColors.gold.withValues(alpha: 0.18),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.gold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TestamentCard extends StatelessWidget {
  final String teluguTitle;
  final String englishTitle;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _TestamentCard({
    required this.teluguTitle,
    required this.englishTitle,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      color: isDark ? AppColors.darkCard : AppColors.forestGreen,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.softGold, size: 26),
              const SizedBox(height: 12),
              Text(
                teluguTitle,
                style: const TextStyle(
                  color: AppColors.cream,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                englishTitle,
                style: const TextStyle(
                  color: AppColors.softGold,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  color: AppColors.cream.withValues(alpha: 0.78),
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyVerseCard extends StatelessWidget {
  final BibleVerse verse;
  final BibleBook book;
  final AppState appState;
  final VoidCallback onOpen;

  const _DailyVerseCard({
    required this.verse,
    required this.book,
    required this.appState,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final mode = appState.readingMode;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.wb_sunny_rounded,
                    color: AppColors.gold, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'DAILY BIBLE VERSE',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: AppColors.gold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${book.teluguName} ${verse.chapter}:${verse.verse}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (mode.name == 'teluguOnly' || mode.name == 'both')
              Text(
                verse.teluguText,
                style: const TextStyle(fontSize: 16.5, height: 1.6),
              ),
            if (mode.name == 'both') const SizedBox(height: 6),
            if (mode.name == 'romanTeluguOnly' || mode.name == 'both')
              Text(
                verse.romanText,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.5,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.75),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.menu_book_outlined, size: 18),
                  label: const Text('Read Chapter'),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Copy Verse',
                  icon: const Icon(Icons.copy_rounded, size: 19),
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(
                          text: appState.formatVerseForShare(verse, book)),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Verse copied to clipboard')),
                    );
                  },
                ),
                IconButton(
                  tooltip: 'Share Verse',
                  icon: const Icon(Icons.share_rounded, size: 19),
                  onPressed: () =>
                      Share.share(appState.formatVerseForShare(verse, book)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: AppColors.gold, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.65),
                      ),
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
}
