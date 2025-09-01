import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blog/themes/theme.dart';
import 'package:flutter_blog/router_config.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ThemeProvider extends Notifier<bool> {
  @override
  bool build() {
    return true;
  }

  void toggle() {
    state = !state;
  }
}

final themeProvider = NotifierProvider<ThemeProvider, bool>(ThemeProvider.new);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    ProviderScope(
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final isLightTheme =
            ref.watch(themeProvider) == true ? ThemeMode.light : ThemeMode.dark;

        return MaterialApp.router(
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: isLightTheme,
          routerConfig: routerConfig,
        );
      },
    );
  }
}
