import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'common/network/firebase_service.dart';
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
import 'features/notes/bloc/notes_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await FirebaseService.initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
          create: (context) => NotesBloc(notesRepository: notesRepository)
            ..add(const LoadNotes()),
        ),
      ],
      child: MaterialApp(
        title: 'NoteVault',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        onGenerateRoute: AppRouter.generateRoute,
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              return const NotesListScreen();
            } else {
              return const LoginScreen();
            }
          },
        ),
      ),
    );
  }
}
