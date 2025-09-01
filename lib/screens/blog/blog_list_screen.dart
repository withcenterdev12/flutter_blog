import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_blog/widgets/blog_card.dart';
import 'package:flutter_blog/models/blog_model.dart';
import 'package:flutter_blog/utils/category_list.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_blog/screens/blog/create_blog_screen.dart';
import 'package:firebase_ui_database/firebase_ui_database.dart';

class BlogListScreen extends StatefulWidget {
  static String route = '/blog_list';

  const BlogListScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return _BlogListScreenState();
  }
}

class _BlogListScreenState extends State<BlogListScreen> {
  String selectedCategory = "All";

  Query get blogsQuery {
    if (selectedCategory == "All") {
      return FirebaseDatabase.instance.ref("/blogs").orderByChild(
            "negativeCreatedAt",
          );
    } else {
      return FirebaseDatabase.instance
          .ref("/blogs")
          .orderByChild("category")
          .equalTo(selectedCategory);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                selectedCategory = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: "All",
                child: Text("All"),
              ),
              ...categoryList.map(
                (category) => PopupMenuItem<String>(
                  value: category,
                  child: Text(category),
                ),
              ),
            ],
          ),
        ],
      ),
      body: FirebaseDatabaseQueryBuilder(
        query: blogsQuery,
        builder: (context, snapshot, _) {
          if (snapshot.isFetching) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.docs.isEmpty) {
            return const Center(child: Text('No blogs available.'));
          }

          return ListView.builder(
            itemCount: snapshot.docs.length,
            padding: EdgeInsets.only(top: 12, bottom: 12),
            itemBuilder: (context, index) {
              // if we reached the end of the currently obtained items, we try to
              // obtain more items
              if (snapshot.hasMore && index + 1 == snapshot.docs.length) {
                // Tell FirebaseDatabaseQueryBuilder to try to obtain more items.
                // It is safe to call this function from within the build method.
                snapshot.fetchMore();
              }
              final doc = snapshot.docs[index];
              final value = doc.value;

              if (value == null || value is! Map) {
                return const SizedBox.shrink();
              }

              final data = Map<String, dynamic>.from(value);
              final blog = BlogModel.fromSnapshot(doc.key!, data);

              return BlogCard(blog: blog);
            },
          );
        },
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.all(16),
        child: FloatingActionButton(
          onPressed: () => context.push(CreateBlogScreen.route),
          child: const Icon(Icons.create),
        ),
      ),
    );
  }
}
