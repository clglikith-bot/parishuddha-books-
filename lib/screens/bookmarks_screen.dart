import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/bible_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'reader_screen.dart';

class BookmarksScreen extends StatelessWidget {
  final AppState appState;
  final int initialTab;

  const BookmarksScreen({
    super.key,
    required this.appState,
    this.initialTab = 0,
  });

  Widget _buildSavedList(BuildContext context, List<SavedVerseItem> items) {
    if (items.isEmpty) {
      return const Center(child: Text('No saved verses yet.'));
    }
    final mode = appState.readingMode;
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, idx) {
        final item = items[idx];
        return Card(
          child: ListTile(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ReaderScreen(
                  appState: appState,
                  initialBookId: item.bookId,
                  initialChapter: item.chapter,
                  initialVerse: item.verse,
                ),
              ),
            ),
            title: Text(
              '${item.bookTelugu} (${item.bookEnglish}) ${item.chapter}:${item.verse}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.gold,
                fontSize: 13.5,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (mode.name != 'romanTeluguOnly') Text(item.teluguText),
                  if (mode.name == 'both') const SizedBox(height: 4),
                  if (mode.name != 'teluguOnly')
                    Text(
                      item.romanText,
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.72),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHistory(BuildContext context) {
    final items = appState.history;
    if (items.isEmpty) {
      return const Center(child: Text('No reading history yet.'));
    }
    final fmt = DateFormat('MMM d, h:mm a');
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (_, idx) {
        final h = items[idx];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.history_rounded, color: AppColors.gold),
            title: Text('${h.bookTelugu} ${h.chapter}:${h.verse}'),
            subtitle: Text('${h.bookEnglish} • ${fmt.format(h.readAt)}'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ReaderScreen(
                  appState: appState,
                  initialBookId: h.bookId,
                  initialChapter: h.chapter,
                  initialVerse: h.verse,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => DefaultTabController(
        length: 3,
        initialIndex: initialTab,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Saved & History'),
            bottom: const TabBar(
              indicatorColor: AppColors.gold,
              labelColor: AppColors.cream,
              tabs: [
                Tab(text: 'Bookmarks'),
                Tab(text: 'Favorites'),
                Tab(text: 'History'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _buildSavedList(context, appState.bookmarks),
              _buildSavedList(context, appState.favorites),
              _buildHistory(context),
            ],
          ),
        ),
      ),
    );
  }
}
