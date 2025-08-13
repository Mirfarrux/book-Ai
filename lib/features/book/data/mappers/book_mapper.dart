
import 'package:book_ai/features/book/data/models/book_summary_model.dart';
import 'package:book_ai/features/book/domain/entities/book_summary_entity.dart';

extension BookMapper on BookSummaryModel {
  BookSummaryEntity toEntity() {
    return BookSummaryEntity(
      rating: rating!,
      summary: summary,
      author: author,
      title: title,
    );
  }
}
