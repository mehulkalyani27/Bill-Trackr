import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/services/auth_service.dart';
import 'features/cards/data/services/firestore_service.dart';
import 'features/cards/domain/repositories/card_repository_impl.dart';
import 'features/cards/presentation/blocs/card_bloc/card_bloc.dart';
import 'features/cards/presentation/blocs/card_bloc/card_event.dart';
import 'features/cards/presentation/pages/dashboard_page.dart';
import 'features/cards/presentation/pages/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final firestoreService = FirestoreService();
    final cardRepository = CardRepositoryImpl(
      auth: authService,
      firestoreService: firestoreService,
    );
    final cardBloc = CardBloc(repository: cardRepository);
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => cardBloc..add(LoadCards()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Know Your Card',
        theme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.deepPurple,
          textTheme: GoogleFonts.interTextTheme(
            ThemeData.dark().textTheme,
          ),
          scaffoldBackgroundColor: const Color(0xFF121212),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.black,
            centerTitle: true,
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            color: const Color(0xFF1E1E1E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 4,
          ),
        ),
        home: StreamBuilder<User?>(
          stream: authService.authStateChanges,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasData) {
              return DashboardPage(); // Already logged in
            }
            return LoginPage(); // Not logged in
          },
        ),
      ));
  }
}
