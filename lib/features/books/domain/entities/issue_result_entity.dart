class IssueResultEntity {
  final int issuedBookId;
  final String bookTitle;
  final DateTime dueDate;

  const IssueResultEntity({
    required this.issuedBookId,
    required this.bookTitle,
    required this.dueDate,
  });
}
