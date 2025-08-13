import 'package:book_ai/features/book/data/repos/book_repo_impl.dart';
import 'package:book_ai/features/book/data/source/book_remote_data_source.dart';
import 'package:book_ai/features/book/domain/repos/book_repo.dart';
import 'package:book_ai/features/book/domain/usecases/get_book_summary_usecase.dart';
import 'package:book_ai/features/book/presentation/controller/book_controller.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'injection_container.main.dart';