import 'package:get_it/get_it.dart';

import 'package:library_app/core/network/api_client.dart';
import 'package:library_app/core/network/token_storage.dart';

import 'package:library_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:library_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:library_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:library_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:library_app/features/auth/domain/usecases/register_usecase.dart';
import 'package:library_app/features/auth/presentation/bloc/auth_bloc.dart';

import 'package:library_app/features/books/data/datasources/book_remote_data_source.dart';
import 'package:library_app/features/books/data/repositories/book_repository_impl.dart';
import 'package:library_app/features/books/domain/repositories/book_repository.dart';
import 'package:library_app/features/books/domain/usecases/issue_book_usecase.dart';
import 'package:library_app/features/books/domain/usecases/return_book_usecase.dart';
import 'package:library_app/features/books/domain/usecases/search_books_usecase.dart';
import 'package:library_app/features/books/presentation/bloc/book_bloc.dart';

import 'package:library_app/features/tracking/data/datasources/tracking_remote_data_source.dart';
import 'package:library_app/features/tracking/data/repositories/tracking_repository_impl.dart';
import 'package:library_app/features/tracking/domain/repositories/tracking_repository.dart';
import 'package:library_app/features/tracking/domain/usecases/get_borrowed_books_usecase.dart';
import 'package:library_app/features/tracking/presentation/bloc/tracking_bloc.dart';

/// Service locator. Registered once at app start in main(). This is the
/// Bloc-world equivalent of Riverpod's provider graph — it wires
/// data sources -> repositories -> use cases -> blocs.
///
/// - Core singletons (ApiClient, TokenStorage) are registered as lazy singletons.
/// - Use cases and repositories are singletons (stateless, safe to share).
/// - Blocs are registered as factories: each screen gets a fresh instance,
///   which is disposed when the screen leaves the tree.
final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ---- Core ----
  sl.registerLazySingleton<TokenStorage>(() => TokenStorage());
  sl.registerLazySingleton<ApiClient>(() => ApiClient(tokenStorage: sl()));

  // ---- Auth feature ----
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSource(sl()));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton<LoginUseCase>(() => LoginUseCase(sl()));
  sl.registerLazySingleton<RegisterUseCase>(() => RegisterUseCase(sl()));
  sl.registerFactory<AuthBloc>(() => AuthBloc(
        loginUseCase: sl(),
        registerUseCase: sl(),
        authRepository: sl(),
      ));

  // ---- Books feature ----
  sl.registerLazySingleton<BookRemoteDataSource>(() => BookRemoteDataSource(sl()));
  sl.registerLazySingleton<BookRepository>(() => BookRepositoryImpl(sl()));
  sl.registerLazySingleton<SearchBooksUseCase>(() => SearchBooksUseCase(sl()));
  sl.registerLazySingleton<IssueBookUseCase>(() => IssueBookUseCase(sl()));
  sl.registerLazySingleton<ReturnBookUseCase>(() => ReturnBookUseCase(sl()));
  sl.registerFactory<BookBloc>(() => BookBloc(
        searchBooksUseCase: sl(),
        issueBookUseCase: sl(),
        returnBookUseCase: sl(),
      ));

  // ---- Tracking feature ----
  sl.registerLazySingleton<TrackingRemoteDataSource>(() => TrackingRemoteDataSource(sl()));
  sl.registerLazySingleton<TrackingRepository>(() => TrackingRepositoryImpl(sl()));
  sl.registerLazySingleton<GetBorrowedBooksUseCase>(() => GetBorrowedBooksUseCase(sl()));
  sl.registerFactory<TrackingBloc>(() => TrackingBloc(getBorrowedBooksUseCase: sl()));
}
