import 'package:book_ai/core/app/di/injection_container.dart';
import 'package:clipboard/clipboard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/book_controller.dart';
import '../../domain/entities/book_summary_entity.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

enum HistorySort { newest, rating, alphabetical }

class _HistoryScreenState extends State<HistoryScreen> {
  late final BookController c;
  final _searchCtrl = TextEditingController();
  HistorySort _sort = HistorySort.newest;
  int _currentIndex = 1;

  @override
  void initState() {
    super.initState();
    c = locator<BookController>();
    _searchCtrl.addListener(() => setState(() {}));
  }

  List<BookSummaryEntity> _filtered() {
    final q = _searchCtrl.text.trim().toLowerCase();
    final list = c.summaries;

    final filtered = q.isEmpty
        ? list
        : list.where((e) {
            final title = (e.title ?? '').toLowerCase();
            final author = (e.author ?? '').toLowerCase();
            final summary = (e.summary ?? '').toLowerCase();
            return title.contains(q) ||
                author.contains(q) ||
                summary.contains(q);
          }).toList();

    if (_sort == HistorySort.rating) {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_sort == HistorySort.alphabetical) {
      filtered.sort((a, b) => (a.title ?? '').compareTo(b.title ?? ''));
    }
    return filtered;
  }

  void _confirmClearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear History?'),
        content: const Text('This will delete all saved summaries.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await c.clearSummaries();
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded),
            onPressed: _confirmClearAll,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search + Filter
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Search books...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                PopupMenuButton<HistorySort>(
                  onSelected: (v) => setState(() => _sort = v),
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: HistorySort.newest,
                      child: Text('Newest'),
                    ),
                    const PopupMenuItem(
                      value: HistorySort.rating,
                      child: Text('Highest Rating'),
                    ),
                    const PopupMenuItem(
                      value: HistorySort.alphabetical,
                      child: Text('Alphabetical'),
                    ),
                  ],
                  child: const Icon(Icons.filter_list),
                ),
              ],
            ),
          ),

          Expanded(
            child: Obx(() {
              if (c.summaries.isEmpty) {
                return const Center(child: Text('No History Yet'));
              }

              final items = _filtered();
              if (items.isEmpty) {
                return const Center(child: Text('No results found'));
              }

              return ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final e = items[i];
                  return Card(
                    child: ListTile(
                      title: Text(
                        e.title ?? 'Untitled',
                      ),
                      subtitle: Text(
                        '${e.author ?? ''}\nRating: ${"★" * e.rating}',
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              e.isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: e.isFavorite ? Colors.red : null,
                            ),
                            onPressed: () => c.updateFavorite(e, !e.isFavorite),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy),
                            onPressed: () {
                              FlutterClipboard.copy(
                                '${e.title ?? ''} — ${e.author ?? ''}\nRating: ${"★" * e.rating}\n\n${e.summary ?? ''}',
                              );
                              Get.snackbar(
                                'Copied!',
                                'Summary copied to clipboard',
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 0) Get.offNamed('/summary');
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.book_rounded),
            label: 'Summary',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'History',
          ),
        ],
      ),
    );
  }
}
