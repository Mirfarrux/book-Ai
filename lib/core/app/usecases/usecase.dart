import 'package:book_ai/core/app/typdefs/typedefs.dart';

abstract class UsecaseWithParams<T, Params> {
  ResultFuture<T> call({required Params params});
}

abstract class UsecaseWithoutParams<T> {
  ResultFuture<T> call();
}
