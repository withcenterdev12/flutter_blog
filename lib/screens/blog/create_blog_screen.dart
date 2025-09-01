import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_blog/utils/utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_blog/models/blog_model.dart';
import 'package:flutter_blog/utils/category_list.dart';
import 'package:flutter_blog/screens/blog/view_blog_screen.dart';
import 'package:firebase_database/firebase_database.dart';

class CreateBlogScreen extends StatefulWidget {
  static String route = '/create_blog';

  const CreateBlogScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return _CreateBlogScreenState();
  }
}

class _CreateBlogScreenState extends State<CreateBlogScreen> {
  String _category = "";

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  void createBlog() async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return;
    }

    DatabaseReference blogsRef = FirebaseDatabase.instance.ref("/blogs");
    DatabaseReference newBlogRef = blogsRef.push();

    final authorName = await fetchCreatorName(uid);

    final now = DateTime.now().millisecondsSinceEpoch;

    BlogModel blog = BlogModel(
      authorId: uid,
      authorName: authorName,
      title: _titleController.text.trim(),
      category: _category,
      createdAt: now,
      negativeCreatedAt: -now,
      content: _contentController.text.trim(),
    );

    await newBlogRef.set(blog.toMap());

    if (mounted) {
      context.replace(
        ViewBlogScreen.route,
        extra: {
          "blog": blog,
        },
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _category = categoryList[0];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Create a blog",
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium!
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 24),
            Text(
              "Title",
              style: Theme.of(context)
                  .textTheme
                  .titleMedium!
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _titleController,
              keyboardType: TextInputType.text,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            Text(
              "Category",
              style: Theme.of(context)
                  .textTheme
                  .titleMedium!
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: categoryList.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _category = value!;
                });
              },
            ),
            SizedBox(height: 16),
            Text(
              "Content",
              style: Theme.of(context)
                  .textTheme
                  .titleMedium!
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _contentController,
              keyboardType: TextInputType.text,
              maxLines: 14,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 32),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () => createBlog(),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text("Create"),
              ),
            )
          ],
        ),
      ),
    );
  }
}
