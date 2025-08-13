import 'package:book_ai/core/app/errors/server_exception.dart';
import 'package:book_ai/core/app/typdefs/typedefs.dart';
import 'package:book_ai/features/book/data/mappers/book_mapper.dart';
import 'package:book_ai/features/book/data/source/book_remote_data_source.dart';
import 'package:book_ai/features/book/domain/entities/book_summary_entity.dart';
import 'package:book_ai/features/book/domain/repos/book_repo.dart';
import 'package:dartz/dartz.dart';

class BookRepoImpl implements BookRepo {
  final BookRemoteDataSource bookRemoteDataSource;

  BookRepoImpl({required this.bookRemoteDataSource});

  @override
  ResultFuture<BookSummaryEntity> getBookSummary({
    required String author,
    required String book,
  }) async {
    try {
      final result = await bookRemoteDataSource.getBookSummary(
        author: author,
        book: book,
      );
      return Right(result.toEntity());
    } on ServerException catch (e) {
      return Left(e);
    }
  }
}
