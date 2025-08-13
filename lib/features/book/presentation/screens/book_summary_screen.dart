import 'package:book_ai/core/app/di/injection_container.dart';
import 'package:clipboard/clipboard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/book_controller.dart';
import '../../domain/entities/book_summary_entity.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final _titleCtrl = TextEditingController();
  final _authorCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late final BookController c;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    c = locator<BookController>();
  }

  void _summarize() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    try {
      c.isLoading.value = true;
      await c.getBookSummary(
        book: _titleCtrl.text.trim(),
        author: _authorCtrl.text.trim(),
      );
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      c.isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Book Summary")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: "Book Title",
                prefixIcon: Icon(Icons.menu_book),
              ),
              validator: (v) => v == null || v.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _authorCtrl,
              decoration: const InputDecoration(
                labelText: "Author",
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 20),
            Obx(
              () => ElevatedButton.icon(
                onPressed: c.isLoading.value ? null : _summarize,
                icon: c.isLoading.value
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(
                  c.isLoading.value ? "Summarizing..." : "Generate Summary",
                ),
              ),
            ),
            const SizedBox(height: 20),
            Obx(() {
              if (c.summaries.isEmpty) {
                return const Center(child: Text("No summary yet."));
              }
              final BookSummaryEntity last = c.summaries.last;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(last.title ?? "Untitled"),
                      if ((last.author ?? "").isNotEmpty) Text(last.author!),
                      const SizedBox(height: 10),
                      Text(last.summary ?? ""),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              last.isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: last.isFavorite ? Colors.red : Colors.grey,
                            ),
                            onPressed: () =>
                                c.updateFavorite(last, !last.isFavorite),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy),
                            onPressed: () {
                              FlutterClipboard.copy(
                                "${last.title} - ${last.author}\n${last.summary}",
                              );
                              Get.snackbar(
                                "Copied",
                                "Summary copied to clipboard",
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 1) Get.offNamed("/history");
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "Summary"),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "History"),
        ],
      ),
    );
  }
}
