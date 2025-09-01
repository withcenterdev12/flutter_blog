import 'package:go_router/go_router.dart';
import 'package:flutter_blog/models/blog_model.dart';
import 'package:flutter_blog/screens/main_screen.dart';
import 'package:flutter_blog/screens/auth/login_screen.dart';
import 'package:flutter_blog/screens/auth/signup_screen.dart';
import 'package:flutter_blog/screens/blog/edit_blog_screen.dart';
import 'package:flutter_blog/screens/blog/view_blog_screen.dart';
import 'package:flutter_blog/screens/blog/blog_list_screen.dart';
import 'package:flutter_blog/screens/profile/profile_screen.dart';
import 'package:flutter_blog/screens/blog/create_blog_screen.dart';

final routerConfig = GoRouter(
  initialLocation: "/login",
  routes: [
    GoRoute(
      path: LoginScreen.route,
      builder: (context, state) => LoginScreen(),
    ),
    GoRoute(
      path: SignupScreen.route,
      builder: (context, state) => SignupScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) => MainScreen(child: child),
      routes: [
        GoRoute(
          path: BlogListScreen.route,
          pageBuilder: (context, state) => NoTransitionPage(
            key: state.pageKey,
            child: BlogListScreen(),
          ),
        ),
        GoRoute(
          path: ProfileScreen.route,
          pageBuilder: (context, state) => NoTransitionPage(
            key: state.pageKey,
            child: ProfileScreen(),
          ),
        ),
      ],
    ),
    GoRoute(
      path: CreateBlogScreen.route,
      builder: (context, state) => CreateBlogScreen(),
    ),
    GoRoute(
      path: ViewBlogScreen.route,
      builder: (context, state) {
        final blog = (state.extra as Map<String, dynamic>)["blog"] as BlogModel;

        return ViewBlogScreen(blog: blog);
      },
    ),
    GoRoute(
      path: EditBlogScreen.route,
      builder: (context, state) {
        final blog = (state.extra as Map<String, dynamic>)["blog"] as BlogModel;

        return EditBlogScreen(blog: blog);
      },
    ),
  ],
);
