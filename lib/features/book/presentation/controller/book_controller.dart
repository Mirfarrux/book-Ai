import 'dart:convert';
import 'dart:developer';
import 'package:book_ai/features/book/domain/entities/book_summary_entity.dart';
import 'package:book_ai/features/book/domain/usecases/get_book_summary_usecase.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookController extends GetxController {
  RxBool isLoading = false.obs;
  RxList<BookSummaryEntity> summaries = <BookSummaryEntity>[].obs;

  final GetBookSummaryUsecase getBookSummaryUsecase;
  final SharedPreferences sharedPreferences;

  BookController({
    required this.getBookSummaryUsecase,
    required this.sharedPreferences,
  }) {
    _loadSummaries();
  }

  Future<void> _loadSummaries() async {
    final String? summariesJson = sharedPreferences.getString('book_summaries');
    if (summariesJson != null) {
      final List<dynamic> jsonList = jsonDecode(summariesJson);
      summaries.assignAll(
        jsonList.map((json) => BookSummaryEntity.fromJson(json)).toList(),
      );
    }
  }

  Future<void> _saveSummaries() async {
    final List<Map<String, dynamic>> jsonList =
    summaries.map((e) => e.toJson()).toList();
    await sharedPreferences.setString('book_summaries', jsonEncode(jsonList));
  }

  Future<BookSummaryEntity?> getBookSummary({
    required String author,
    required String book,
  }) async {
    isLoading.value = true;
    final result = await getBookSummaryUsecase(
      params: GetBookSummaryUsecaseParams(author: author, book: book),
    );

    BookSummaryEntity? newSummary;
    result.fold(
          (l) {
        log('Error fetching summary: ${l.message}');
      },
          (r) {
        newSummary = r;
        summaries.add(r);
        _saveSummaries();
      },
    );
    isLoading.value = false;
    return newSummary;
  }

  Future<void> updateFavorite(BookSummaryEntity summary, bool isFavorite) async {
    final index = summaries.indexWhere((s) => s == summary);
    if (index != -1) {
      summaries[index] = BookSummaryEntity(
        title: summaries[index].title,
        author: summaries[index].author,
        summary: summaries[index].summary,
        rating: summaries[index].rating,
        isFavorite: isFavorite,
      );
      await _saveSummaries();
      summaries.refresh();
    }
  }

  Future<void> updateRating(BookSummaryEntity summary, int rating) async {
    final index = summaries.indexWhere((s) => s == summary);
    if (index != -1) {
      summaries[index] = BookSummaryEntity(
        title: summaries[index].title,
        author: summaries[index].author,
        summary: summaries[index].summary,
        rating: rating,
        isFavorite: summaries[index].isFavorite,
      );
      await _saveSummaries();
      summaries.refresh();
    }
  }

  Future<void> removeSummary(BookSummaryEntity summary) async {
    final index = summaries.indexWhere((s) => s == summary);
    if (index != -1) {
      summaries.removeAt(index);
      await _saveSummaries();
      summaries.refresh();
    }
  }

  Future<void> clearSummaries() async {
    summaries.clear();
    await _saveSummaries();
    summaries.refresh();
  }
}