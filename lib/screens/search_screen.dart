import 'package:flutter/material.dart';
import '../data/bible_database.dart';
import '../models/bible_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'reader_screen.dart';

class SearchScreen extends StatefulWidget {
  final AppState appState;

  const SearchScreen({super.key, required this.appState});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<BibleVerse> _results = [];
  String? _testamentFilter; // null = All, 'OT', 'NT'
  bool _searching = false;

  Future<void> _runSearch(String q) async {
    if (q.trim().length < 2) {
      setState(() => _results = []);
      return;
    }
    setState(() => _searching = true);
    final hits = await BibleDatabase.instance.searchVerses(
      q,
      testament: _testamentFilter,
    );
    if (!mounted) return;
    setState(() {
      _results = hits;
      _searching = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = widget.appState.readingMode;
    return Scaffold(
      appBar: AppBar(title: const Text('Search Bible (Offline)')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _runSearch,
                  onChanged: _runSearch,
                  decoration: InputDecoration(
                    hintText: 'Search in తెలుగు (దేవుడు) or Roman (devudu)...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _controller.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _controller.clear();
                              setState(() => _results = []);
                            },
                          )
                        : null,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All 66 Books'),
                      selected: _testamentFilter == null,
                      onSelected: (_) {
                        setState(() => _testamentFilter = null);
                        _runSearch(_controller.text);
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Old Testament'),
                      selected: _testamentFilter == 'OT',
                      onSelected: (_) {
                        setState(() => _testamentFilter = 'OT');
                        _runSearch(_controller.text);
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('New Testament'),
                      selected: _testamentFilter == 'NT',
                      onSelected: (_) {
                        setState(() => _testamentFilter = 'NT');
                        _runSearch(_controller.text);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_searching) const LinearProgressIndicator(),
          Expanded(
            child: _results.isEmpty
                ? Center(
                    child: Text(
                      _controller.text.trim().length < 2
                          ? 'Type at least 2 characters to search offline'
                          : 'No matching verses found',
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    itemCount: _results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final v = _results[idx];
                      final book = widget.appState.bookById(v.bookId);
                      return Card(
                        child: ListTile(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ReaderScreen(
                                appState: widget.appState,
                                initialBookId: v.bookId,
                                initialChapter: v.chapter,
                                initialVerse: v.verse,
                              ),
                            ),
                          ),
                          title: Text(
                            '${book?.teluguName ?? ''} (${book?.englishName ?? ''}) ${v.chapter}:${v.verse}',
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
                                if (mode.name != 'romanTeluguOnly')
                                  Text(v.teluguText,
                                      style: const TextStyle(height: 1.5)),
                                if (mode.name == 'both')
                                  const SizedBox(height: 4),
                                if (mode.name != 'teluguOnly')
                                  Text(
                                    v.romanText,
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
                  ),
          ),
        ],
      ),
    );
  }
}
