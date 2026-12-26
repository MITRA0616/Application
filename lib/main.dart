import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:mitra/features/chat/presentation/screens/chat_screen.dart';
import 'package:mitra/core/theme/theme_provider.dart';
import 'package:mitra/features/onboarding/presentation/screens/onboarding_screen.dart';

import 'package:mitra/core/theme/opencode_theme.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MitraApp(),
    ),
  );
}

class MitraApp extends StatelessWidget {
  const MitraApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Mitra Chatbot',
      theme: OpenCodeTheme.lightTheme,
      darkTheme: OpenCodeTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      navigatorKey: navigatorKey,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            return const ChatScreen();
          }
          return const OnboardingScreen();
        },
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
