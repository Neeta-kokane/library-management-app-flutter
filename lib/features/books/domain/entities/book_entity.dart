class BookEntity {
  final int id;
  final String title;
  final String author;
  final String isbn;
  final int totalCopies;
  final int availableCopies;

  const BookEntity({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.totalCopies,
    required this.availableCopies,
  });

  /// The core business rule from the spec ("check if the book is
  /// physically available") lives right on the entity — it's a property
  /// of the book, not a UI concern, so it belongs in the Domain layer.
  bool get isAvailable => availableCopies > 0;
}
