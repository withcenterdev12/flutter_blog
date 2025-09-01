import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_blog/main.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_blog/screens/auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  static String route = '/profile';

  const ProfileScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return _ProfileScreenState();
  }
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? selectedImage;

  final user = FirebaseAuth.instance.currentUser;

  void logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      context.replace(LoginScreen.route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = user?.displayName ?? "Anonymous";
    final photoUrl = user?.photoURL;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 24,
                horizontal: 16,
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: photoUrl != null && photoUrl.isNotEmpty
                        ? NetworkImage(photoUrl)
                        : const AssetImage("assets/images/placeholder.png")
                            as ImageProvider,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user?.email ?? "",
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Consumer(
            builder: (context, ref, child) {
              final isLightMode = ref.watch(themeProvider);
              final themeNotifier = ref.read(themeProvider.notifier);

              return ListTile(
                leading: Icon(isLightMode ? Icons.light_mode : Icons.dark_mode),
                title: Text('Theme Mode'),
                trailing: Switch(
                  value: isLightMode,
                  onChanged: (val) {
                    themeNotifier.toggle();
                  },
                ),
              );
            },
          ),
          const Divider(),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: logout,
          ),
        ],
      ),
    );
  }
}
