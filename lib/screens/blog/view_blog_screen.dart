import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_blog/utils/utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_blog/widgets/comment.dart';
import 'package:flutter_blog/models/blog_model.dart';
import 'package:flutter_blog/models/comment_model.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_ui_database/firebase_ui_database.dart';
import 'package:flutter_blog/screens/blog/edit_blog_screen.dart';

class ViewBlogScreen extends StatefulWidget {
  static String route = '/each_blog';

  final BlogModel blog;

  const ViewBlogScreen({
    super.key,
    required this.blog,
  });

  @override
  State<StatefulWidget> createState() {
    return _ViewBlogScreenState();
  }
}

class _ViewBlogScreenState extends State<ViewBlogScreen> {
  String? currentUserId;

  final TextEditingController _commentController = TextEditingController();

  Query get commentsQuery {
    return FirebaseDatabase.instance
        .ref("/comments/${widget.blog.blogId}")
        .orderByChild("createdAt");
  }

  void addComment() async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return;
    }

    String authorName = await fetchCreatorName(uid);

    DatabaseReference ref =
        FirebaseDatabase.instance.ref("/comments/${widget.blog.blogId}").push();

    CommentModel comment = CommentModel(
      authorId: uid,
      authorName: authorName,
      content: _commentController.text.trim(),
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    await ref.set(comment.toMap());
    _commentController.text = "";
  }

  @override
  void initState() {
    super.initState();
    currentUserId = FirebaseAuth.instance.currentUser?.uid;
  }

  @override
  Widget build(BuildContext context) {
    bool isOwner = currentUserId == widget.blog.authorId;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (isOwner)
            IconButton(
              icon: Icon(Icons.edit),
              onPressed: () {
                context.push(
                  EditBlogScreen.route,
                  extra: {
                    "blog": widget.blog,
                  },
                );
              },
            ),
        ],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(24),
              children: [
                Text(
                  widget.blog.title,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium!
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  "by ${widget.blog.authorName} • ${formatDateTwo(widget.blog.createdAt)}",
                  style: TextStyle(
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  widget.blog.content,
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.justify,
                ),
                SizedBox(height: 24),
                Divider(),
                SizedBox(height: 24),
                Text(
                  "Comments",
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge!
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: _commentController,
                  minLines: 1,
                  maxLines: 2,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    hintText: "Leave a comment...",
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: () {
                        final comment = _commentController.text.trim();
                        if (comment.isNotEmpty) {
                          addComment();
                        }
                      },
                    ),
                  ),
                ),
                SizedBox(height: 32),
                FirebaseDatabaseQueryBuilder(
                  query: commentsQuery,
                  builder: (context, snapshot, _) {
                    if (snapshot.isFetching) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.docs.isEmpty) {
                      return const Center(
                        child: Text('No comments available.'),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: snapshot.docs.length,
                      itemBuilder: (context, index) {
                        final reversedIndex = snapshot.docs.length - 1 - index;
                        final doc = snapshot.docs[reversedIndex];

                        final value = doc.value;
                        if (value == null || value is! Map) {
                          return const SizedBox.shrink();
                        }

                        final data = Map<String, dynamic>.from(value);
                        final comment =
                            CommentModel.fromSnapshot(doc.key!, data);

                        return Comment(
                          name: comment.authorName,
                          comment: comment.content,
                        );
                      },
                    );
                  },
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
