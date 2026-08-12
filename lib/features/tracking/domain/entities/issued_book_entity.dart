class IssuedBookEntity {
  final int issuedBookId;
  final int bookId;
  final String title;
  final String author;
  final DateTime issueDate;
  final DateTime dueDate;

  const IssuedBookEntity({
    required this.issuedBookId,
    required this.bookId,
    required this.title,
    required this.author,
    required this.issueDate,
    required this.dueDate,
  });

  bool get isOverdue => DateTime.now().isAfter(dueDate);
}
