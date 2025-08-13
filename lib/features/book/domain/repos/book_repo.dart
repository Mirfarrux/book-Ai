
import 'package:book_ai/core/app/typdefs/typedefs.dart';
import 'package:book_ai/features/book/domain/entities/book_summary_entity.dart';

abstract class BookRepo {
  ResultFuture<BookSummaryEntity> getBookSummary({
    required String author,
    required String book,
  });
}
