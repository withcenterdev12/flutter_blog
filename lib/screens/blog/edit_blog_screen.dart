import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_blog/models/blog_model.dart';
import 'package:flutter_blog/utils/category_list.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_blog/screens/blog/view_blog_screen.dart';

class EditBlogScreen extends StatefulWidget {
  static String route = "/edit_blog";

  final BlogModel blog;

  const EditBlogScreen({
    super.key,
    required this.blog,
  });

  @override
  State<StatefulWidget> createState() {
    return _EditBlogScreenState();
  }
}

class _EditBlogScreenState extends State<EditBlogScreen> {
  String _category = "";

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  void editBlog() async {
    DatabaseReference blogRef =
        FirebaseDatabase.instance.ref("/blogs/${widget.blog.blogId}");

    final now = DateTime.now().millisecondsSinceEpoch;

    BlogModel blog = BlogModel(
      authorId: widget.blog.authorId,
      authorName: widget.blog.authorName,
      title: _titleController.text.trim(),
      category: _category,
      createdAt: now,
      negativeCreatedAt: -now,
      content: _contentController.text.trim(),
    );

    await blogRef.update(blog.toMap());

    if (mounted) {
      context.pop();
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
    _titleController.text = widget.blog.title;
    _category = widget.blog.category;
    _contentController.text = widget.blog.content;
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
              "Edit your blog",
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
                onPressed: editBlog,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text("Save"),
              ),
            )
          ],
        ),
      ),
    );
  }
}
