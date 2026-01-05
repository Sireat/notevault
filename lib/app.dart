import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'common/themes/app_theme.dart';
import 'common/routes/app_router.dart';
import 'features/auth/repository/auth_repository.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/auth/bloc/auth_state.dart';
import 'features/notes/repository/notes_repository.dart';
import 'features/notes/bloc/notes_bloc.dart';
import 'features/auth/presentation/screen/login_screen.dart';
import 'features/notes/presentation/screen/notes_list_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize repositories
    final authRepository = AuthRepository();
    final notesRepository = NotesRepository();

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(authRepository: authRepository)
            ..add(const AuthCheckRequested()),
        ),
        BlocProvider<NotesBloc>(
          create: (context) => NotesBloc(notesRepository: notesRepository),
        ),
      ],
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          return MaterialApp(
            title: 'NoteVault',
            theme: AppTheme.lightTheme,
            debugShowCheckedModeBanner: false,
            onGenerateRoute: AppRouter.generateRoute,
            home: _buildHomeScreen(authState),
          );
        },
      ),
    );
  }

  Widget _buildHomeScreen(AuthState authState) {
    // Show minimal loading only on initial check (very brief)
    if (authState is AuthInitial) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Navigate to notes list if authenticated
    if (authState is AuthAuthenticated) {
      return const NotesListScreen();
    }

    // Navigate to login if unauthenticated or loading (loading will show on button)
    return const LoginScreen();
  }
}

