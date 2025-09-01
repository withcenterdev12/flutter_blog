import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_blog/widgets/blog_card.dart';
import 'package:flutter_blog/models/blog_model.dart';
import 'package:flutter_blog/utils/category_list.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_blog/screens/blog/create_blog_screen.dart';

class BlogListScreen extends StatefulWidget {
  static String route = '/blog_list';

  const BlogListScreen({super.key});

  @override
  State<BlogListScreen> createState() => _BlogListScreenState();
}

class _BlogListScreenState extends State<BlogListScreen> {
  String selectedCategory = "All";

  final List<BlogModel> blogs = [];
  final ScrollController _scrollController = ScrollController();

  bool isLoading = false;
  bool hasMore = true;
  static const int pageSize = 5;
  String? lastKey; // Keep track of the oldest loaded post key

  @override
  void initState() {
    super.initState();
    _fetchBlogs();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !isLoading &&
          hasMore) {
        _fetchBlogs();
      }
    });
  }

  Query _buildQuery() {
    DatabaseReference ref = FirebaseDatabase.instance.ref("/blogs");
    Query query = ref.orderByChild("createdAt");

    if (selectedCategory != "All") {
      query = query.equalTo(selectedCategory);
    }

    if (lastKey == null) {
      return query.limitToLast(pageSize);
    } else {
      return query.endAt(lastKey).limitToLast(pageSize + 1);
      // +1 because the lastKey item will be included again, we'll remove it
    }
  }

  Future<void> _fetchBlogs() async {
    setState(() => isLoading = true);

    final snapshot = await _buildQuery().get();

    if (!snapshot.exists) {
      setState(() {
        hasMore = false;
        isLoading = false;
      });
      return;
    }

    final items = snapshot.children.toList();

    // Remove the first item if it's a duplicate (because of endAt)
    if (lastKey != null && items.isNotEmpty) {
      items.removeLast();
    }

    if (items.isEmpty) {
      setState(() {
        hasMore = false;
        isLoading = false;
      });
      return;
    }

    // Convert to BlogModel list (in reverse because limitToLast returns oldest → newest)
    final List<BlogModel> newBlogs = items
        .map((e) {
          final data = e.value as Map;
          return BlogModel.fromSnapshot(
              e.key!, Map<String, dynamic>.from(data));
        })
        .toList()
        .reversed
        .toList(); // Reverse so newest is first

    setState(() {
      blogs.addAll(newBlogs);
      lastKey = items.first.key; // Update last key (oldest in this batch)
      isLoading = false;
      hasMore = newBlogs.length >= pageSize;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
                blogs.clear();
                lastKey = null;
                hasMore = true;
              });
              _fetchBlogs();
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
      body: blogs.isEmpty && !isLoading
          ? const Center(child: Text('No blogs available.'))
          : ListView.builder(
              controller: _scrollController,
              itemCount: blogs.length + 1,
              itemBuilder: (context, index) {
                if (index == blogs.length) {
                  return isLoading
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : const SizedBox.shrink();
                }
                return BlogCard(blog: blogs[index]);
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
