import 'package:library_app/core/constants/api_constants.dart';
import 'package:library_app/core/network/api_client.dart';
import 'package:library_app/features/tracking/data/models/issued_book_model.dart';

class TrackingRemoteDataSource {
  final ApiClient _apiClient;
  const TrackingRemoteDataSource(this._apiClient);

  Future<List<IssuedBookModel>> getBorrowedBooks() async {
    final response = await _apiClient.get(ApiConstants.borrowedBooks);
    final data = response['data'] as List<dynamic>;
    return data.map((json) => IssuedBookModel.fromJson(json as Map<String, dynamic>)).toList();
  }
}
