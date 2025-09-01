import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blog/themes/theme.dart';
import 'package:flutter_blog/router_config.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      theme: lightTheme,
      routerConfig: routerConfig,
    );
  }
}
