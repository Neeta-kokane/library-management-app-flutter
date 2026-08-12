import 'package:flutter/material.dart';

import 'package:library_app/features/books/domain/entities/book_entity.dart';

class BookListItem extends StatelessWidget {
  final BookEntity book;
  final bool isLoading;
  final VoidCallback onIssue;

  const BookListItem({
    super.key,
    required this.book,
    required this.isLoading,
    required this.onIssue,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: book.isAvailable ? Colors.green.shade100 : Colors.red.shade100,
          child: Icon(
            Icons.menu_book,
            color: book.isAvailable ? Colors.green.shade800 : Colors.red.shade800,
          ),
        ),
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${book.author}\n${book.availableCopies}/${book.totalCopies} available',
        ),
        isThreeLine: true,
        trailing: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : FilledButton(
                onPressed: book.isAvailable ? onIssue : null,
                style: FilledButton.styleFrom(
                  backgroundColor: book.isAvailable ? null : Colors.grey.shade300,
                ),
                child: Text(book.isAvailable ? 'Issue' : 'Unavailable'),
              ),
      ),
    );
  }
}
