import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:library_app/core/di/injection_container.dart' as di;
import 'package:library_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:library_app/features/auth/presentation/screens/login_screen.dart';
import 'package:library_app/features/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.initDependencies();
  runApp(const LibraryApp());
}

class LibraryApp extends StatelessWidget {
  const LibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    // AuthBloc is provided at the very top so both the login screen and
    // the authenticated shell can access it (login, logout, session state).
    return BlocProvider<AuthBloc>(
      create: (_) => di.sl<AuthBloc>()..add(const AuthCheckRequested()),
      child: MaterialApp(
        title: 'Library Management',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const AuthGate(),
      ),
    );
  }
}

/// Routes between the login screen and the home shell based on AuthState.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (prev, curr) => prev.status != curr.status,
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.authenticated:
            return const HomeShell();
          case AuthStatus.unknown:
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          case AuthStatus.loading:
          case AuthStatus.unauthenticated:
            return const LoginScreen();
        }
      },
    );
  }
}
