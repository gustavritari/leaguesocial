import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/post_service.dart';
import '../services/auth_services.dart';
import '../widgets/comment.dart';

/*
 * Visar ett enskilt inlägg och dess kommentarer
 * 
 * Användaren kan läsa och skriva kommentarer samt ta sig vidare till andras profiler
 * genom att klicka på deras namn
 * Behöriga användare kan även ta bort inlägg och kommentarer mha post_service
 */
class PostScreen extends StatefulWidget {
  final dynamic post;

  const PostScreen({
    super.key,
    required this.post,
  });

  @override
  State<PostScreen> createState() =>
      _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final controller = TextEditingController();
  final postService = PostService();

  late dynamic post;

  int? currentUserId;

  @override
  void initState() {
    super.initState();

    post = widget.post;

    loadCurrentUser();
    loadPost();
  }

  Future<void> loadCurrentUser() async {
    final id = await AuthService().getUserId();

    if (!mounted || id == null) return;

    setState(() {
      currentUserId = int.parse(id);
    });
  }

  Future<void> submitComment() async {
    final body = controller.text.trim();

    if (body.isEmpty) {
      return;
    }

    await postService.addComment(
      post["id"],
      body,
    );

    final updatedPost =
        await postService.getSinglePost(
      post["id"],
    );

    if (updatedPost != null && mounted) {
      setState(() {
        post = updatedPost;
        controller.clear();
      });
    }
  }

  Future<void> loadPost() async {
    final freshPost =
        await postService.getSinglePost(
      post["id"],
    );

    if (freshPost != null && mounted) {
      setState(() {
        post = freshPost;
      });
    }
  }

  Widget buildPostCard() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    context.push(
                      '/profile/${post["user_id"]}',
                    );
                  },
                  child: Text(
                    "@${post["nickname"]}",
                    style: const TextStyle(
                      fontWeight:
                          FontWeight.bold,
                      color: Colors.blueAccent,
                    ),
                  ),
                ),

                const Spacer(),

                if (currentUserId ==
                    post["user_id"])
                  IconButton(
                    onPressed: () async {
                      final deleted =
                          await postService
                              .deletePost(
                        post["id"],
                      );

                      if (deleted &&
                          context.mounted) {
                        context.pop(true);
                      }
                    },
                    icon: const Icon(
                      Icons.delete_outline,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              post["body"],
              style: const TextStyle(
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                const Icon(
                  Icons.favorite,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  "${post["like_count"] ?? 0}",
                ),

                const SizedBox(width: 16),

                const Icon(
                  Icons.comment_outlined,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  "${post["comments"].length}",
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCommentsList() {
    return ListView.builder(
      padding: const EdgeInsets.only(
        top: 8,
        bottom: 8,
      ),
      itemCount: post["comments"].length,
      itemBuilder: (context, index) {
        final comment =
            post["comments"][index];

        final isPostOwner =
            currentUserId == post["user_id"];

        final isCommentOwner =
            currentUserId ==
                comment["user_id"];

        return Comment(
          comment: comment,

          onUserTap: () {
            context.push(
              '/profile/${comment["user_id"]}',
            );
          },

          onDelete:
              (isPostOwner ||
                      isCommentOwner)
                  ? () async {
                      final deleted =
                          await postService
                              .deleteComment(
                        comment["id"],
                      );

                      if (deleted) {
                        loadPost();
                      }
                    }
                  : null,
        );
      },
    );
  }

  Widget buildCommentInput() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration:
                  const InputDecoration(
                hintText:
                    "Write comment...",
                border:
                    OutlineInputBorder(),
              ),
              onSubmitted: (_) {
                submitComment();
              },
            ),
          ),

          const SizedBox(width: 8),

          IconButton(
            onPressed: submitComment,
            icon: const Icon(
              Icons.send,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPortraitLayout() {
    return Column(
      children: [
        buildPostCard(),

        const Text(
          "Comments",
          style: TextStyle(
            fontSize: 18,
            fontWeight:
                FontWeight.bold,
          ),
        ),

        Expanded(
          child: buildCommentsList(),
        ),

        buildCommentInput(),
      ],
    );
  }

  Widget buildLandscapeLayout() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            child: buildPostCard(),
          ),
        ),

        const VerticalDivider(
          width: 1,
        ),

        Expanded(
          flex: 3,
          child: Column(
            children: [
              const Padding(
                padding:
                    EdgeInsets.only(
                  top: 16,
                  bottom: 8,
                ),
                child: Text(
                  "Comments",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

              Expanded(
                child:
                    buildCommentsList(),
              ),

              buildCommentInput(),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context)
                .orientation ==
            Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Post",
        ),
      ),

      body: isLandscape
          ? buildLandscapeLayout()
          : buildPortraitLayout(),
    );
  }
}