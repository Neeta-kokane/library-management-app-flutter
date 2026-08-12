/// Central place for backend config. Swap [baseUrl] per environment.
///
/// NOTE for emulators:
///  - Android emulator -> host machine's localhost is 10.0.2.2
///  - iOS simulator    -> localhost works as-is
///  - Physical device   -> use your machine's LAN IP, e.g. http://192.168.x.x:4000
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://10.0.2.2:4000/api';

  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String books = '/books';
  static const String bookSearch = '/books/search';
  static const String issueBook = '/books/issue';
  static const String returnBook = '/books/return';
  static const String borrowedBooks = '/user/borrowed-books';

  static const Duration timeout = Duration(seconds: 10);
}
