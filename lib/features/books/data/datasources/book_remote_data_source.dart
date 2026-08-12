import 'package:library_app/core/constants/api_constants.dart';
import 'package:library_app/core/network/api_client.dart';
import 'package:library_app/features/books/data/models/book_model.dart';
import 'package:library_app/features/books/data/models/issue_result_model.dart';

class BookRemoteDataSource {
  final ApiClient _apiClient;
  const BookRemoteDataSource(this._apiClient);

  Future<List<BookModel>> searchBooks(String query) async {
    final path = query.isEmpty
        ? ApiConstants.books
        : '${ApiConstants.bookSearch}?query=${Uri.encodeQueryComponent(query)}';
    final response = await _apiClient.get(path);
    final data = response['data'] as List<dynamic>;
    return data.map((json) => BookModel.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<IssueResultModel> issueBook(int bookId) async {
    final response = await _apiClient.post(ApiConstants.issueBook, body: {'bookId': bookId});
    return IssueResultModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> returnBook(int bookId) async {
    await _apiClient.post(ApiConstants.returnBook, body: {'bookId': bookId});
  }
}
