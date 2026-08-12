import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:library_app/core/di/injection_container.dart';
import 'package:library_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:library_app/features/books/presentation/bloc/book_bloc.dart';
import 'package:library_app/features/books/presentation/screens/book_search_screen.dart';
import 'package:library_app/features/tracking/presentation/bloc/tracking_bloc.dart';
import 'package:library_app/features/tracking/presentation/screens/dashboard_screen.dart';

/// The authenticated area. Owns the BookBloc and TrackingBloc for its
/// whole subtree (both tabs share them) and kicks off the initial data
/// loads. The two blocs are provided here — above the tab screens — so
/// the Browse tab can trigger a dashboard refresh after issuing a book.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<BookBloc>(
          create: (_) => sl<BookBloc>()..add(const BooksSearched('')),
        ),
        BlocProvider<TrackingBloc>(
          create: (_) => sl<TrackingBloc>()..add(const BorrowedBooksRequested()),
        ),
      ],
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  int _index = 0;

  static const _titles = ['Browse Books', 'My Books'];
  static const _screens = [BookSearchScreen(), DashboardScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: () => context.read<AuthBloc>().add(const AuthLogoutRequested()),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          setState(() => _index = i);
          // Refresh the dashboard whenever the user switches to it.
          if (i == 1) {
            context.read<TrackingBloc>().add(const BorrowedBooksRequested());
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Browse'),
          NavigationDestination(icon: Icon(Icons.bookmark), label: 'My Books'),
        ],
      ),
    );
  }
}
