import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:library_app/features/books/presentation/bloc/book_bloc.dart';
import 'package:library_app/features/tracking/presentation/bloc/tracking_bloc.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMMMd();

    return BlocBuilder<TrackingBloc, TrackingState>(
      builder: (context, state) {
        if (state.status == TrackingStatus.loading && state.borrowedBooks.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == TrackingStatus.failure) {
          return Center(child: Text(state.errorMessage ?? 'Something went wrong'));
        }
        if (state.borrowedBooks.isEmpty) {
          return const Center(child: Text('You have no borrowed books'));
        }
        return RefreshIndicator(
          onRefresh: () async =>
              context.read<TrackingBloc>().add(const BorrowedBooksRequested()),
          child: ListView.builder(
            itemCount: state.borrowedBooks.length,
            itemBuilder: (context, index) {
              final item = state.borrowedBooks[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: Icon(
                    Icons.menu_book,
                    color: item.isOverdue ? Colors.red : Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    '${item.author}\n'
                    'Due ${dateFormat.format(item.dueDate)}'
                    '${item.isOverdue ? " · Overdue" : ""}',
                  ),
                  isThreeLine: true,
                  trailing: OutlinedButton(
                    onPressed: () =>
                        context.read<BookBloc>().add(BookReturnRequested(item.bookId)),
                    child: const Text('Return'),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
