import 'package:flutter/material.dart';
import '../models/bible_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'reader_screen.dart';

class BooksScreen extends StatefulWidget {
  final AppState appState;
  final int initialTab;

  const BooksScreen({
    super.key,
    required this.appState,
    this.initialTab = 0,
  });

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filter = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showChapterSheet(BibleBook book) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.88,
        expand: false,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${book.teluguName} (${book.englishName})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${book.romanName} • Select Chapter (1–${book.chapterCount})',
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: book.chapterCount,
                  itemBuilder: (_, idx) {
                    final ch = idx + 1;
                    return InkWell(
                      onTap: () {
                        Navigator.pop(ctx);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                              appState: widget.appState,
                              initialBookId: book.id,
                              initialChapter: ch,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.gold.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          '$ch',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(List<BibleBook> books) {
    final q = _filter.trim().toLowerCase();
    final filtered = q.isEmpty
        ? books
        : books
            .where((b) =>
                b.teluguName.toLowerCase().contains(q) ||
                b.englishName.toLowerCase().contains(q) ||
                b.romanName.toLowerCase().contains(q))
            .toList();

    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (_, index) {
        final book = filtered[index];
        return Card(
          child: ListTile(
            onTap: () => _showChapterSheet(book),
            leading: CircleAvatar(
              backgroundColor: AppColors.forestGreen.withValues(alpha: 0.14),
              child: Text(
                '${book.id}',
                style: const TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            title: Text(
              book.teluguName,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            subtitle: Text('${book.englishName} • ${book.romanName}'),
            trailing: Text(
              '${book.chapterCount} ch',
              style: const TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('పుస్తకాలు • Bible Books'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.gold,
          labelColor: AppColors.cream,
          unselectedLabelColor: AppColors.cream.withValues(alpha: 0.7),
          tabs: const [
            Tab(text: 'పాత నిబంధన (39)'),
            Tab(text: 'కొత్త నిబంధన (27)'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Filter books in Telugu or English...',
                prefixIcon: const Icon(Icons.filter_list_rounded),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => _filter = v),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildList(widget.appState.oldTestamentBooks),
                _buildList(widget.appState.newTestamentBooks),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
