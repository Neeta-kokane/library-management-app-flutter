import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:library_app/features/books/presentation/bloc/book_bloc.dart';
import 'package:library_app/features/books/presentation/widgets/book_list_item.dart';
import 'package:library_app/features/tracking/presentation/bloc/tracking_bloc.dart';

class BookSearchScreen extends StatefulWidget {
  const BookSearchScreen({super.key});

  @override
  State<BookSearchScreen> createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      context.read<BookBloc>().add(BooksSearched(value.trim()));
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: const InputDecoration(
              hintText: 'Search by title, author, or ISBN',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: BlocConsumer<BookBloc, BookState>(
            // Show action feedback (issue/return result) as a SnackBar, and
            // refresh the dashboard after a successful action.
            listenWhen: (prev, curr) =>
                curr.actionMessage != null && prev.actionMessage != curr.actionMessage,
            listener: (context, state) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                  content: Text(state.actionMessage!),
                  backgroundColor: state.actionSuccess ? null : Colors.red.shade700,
                ));
              if (state.actionSuccess) {
                context.read<TrackingBloc>().add(const BorrowedBooksRequested());
              }
            },
            builder: (context, state) {
              if (state.status == BookStatus.loading && state.books.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.status == BookStatus.failure && state.books.isEmpty) {
                return Center(child: Text(state.actionMessage ?? 'Something went wrong'));
              }
              if (state.books.isEmpty) {
                return const Center(child: Text('No books found'));
              }
              return ListView.builder(
                itemCount: state.books.length,
                itemBuilder: (context, index) {
                  final book = state.books[index];
                  return BookListItem(
                    book: book,
                    isLoading: state.inFlightIds.contains(book.id),
                    onIssue: () => context.read<BookBloc>().add(BookIssueRequested(book)),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
