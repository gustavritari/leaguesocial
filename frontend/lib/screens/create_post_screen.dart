import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/post_service.dart';

/*
 * Visar skärmen för att publicera ett nytt inlägg
 * 
 * Användaren kan skriva ett inlägg på upp till 280 tecken och sedan publicera
 * till servern mha PostService
 */

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() =>
      _CreatePostScreenState();
}

class _CreatePostScreenState
    extends State<CreatePostScreen> {
  final controller = TextEditingController();
  final postService = PostService();

  bool isLoading = false;
  String? error;

  Future<void> submitPost() async {
    final body = controller.text.trim();

    if (body.isEmpty) {
      setState(() {
        error = "Post cannot be empty";
      });
      return;
    }

    setState(() {
      isLoading = true;
      error = null;
    });

    final post =
        await postService.createPost(body);

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (post != null) {
      context.pop(post);
    } else {
      setState(() {
        error = "Could not create post";
      });
    }
  }

  Widget buildPostForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: controller,
          maxLines: 6,
          maxLength: 280,
          decoration: const InputDecoration(
            hintText:
                "What's happening on the Rift?",
            border: OutlineInputBorder(),
          ),
        ),

        if (error != null)
          Padding(
            padding:
                const EdgeInsets.only(
              top: 8,
            ),
            child: Text(
              error!,
              style: const TextStyle(
                color: Colors.redAccent,
              ),
            ),
          ),

        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed:
                isLoading ? null : submitPost,
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Text("Post"),
          ),
        ),
      ],
    );
  }

  Widget buildPortraitLayout() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(
              maxWidth: 600,
            ),
            child: Column(
              children: [
                const Text(
                  "Create a new post",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Share something with your League Social feed.",
                  textAlign:
                      TextAlign.center,
                ),

                const SizedBox(height: 24),

                buildPostForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildLandscapeLayout() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Row(
        children: [
          const Expanded(
            child: Center(
              child: Padding(
                padding:
                    EdgeInsets.all(
                  24,
                ),
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children:[
                    Icon(
                      Icons.edit_note,
                      size: 64,
                    ),

                    SizedBox(height: 16),

                    Text(
                      "Share with the community",
                      textAlign:
                          TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 12),

                    Text(
                      "Post thoughts, questions, match experiences or anything else about League of Legends.",
                      textAlign:
                          TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const VerticalDivider(),

          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(
                    maxWidth: 600,
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets.all(
                      24,
                    ),
                    child:
                        buildPostForm(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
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
          "Create post",
        ),
        centerTitle: true,
      ),

      body: isLandscape
          ? buildLandscapeLayout()
          : buildPortraitLayout(),
    );
  }
}