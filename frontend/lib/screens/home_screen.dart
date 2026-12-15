import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/auth_services.dart';
import '../services/post_service.dart';
import '../widgets/post_card.dart';


/*
 * Visar användarens sociala flöde.
 * 
 * Hämtar och visar den inloggade användarens egna och vänners inlägg.
 * Härifrån kan användaren även gilla inlägg, öppna profiler,
 * kommentera genom att trycka på ett inlägg och skapa nya inlägg
 */
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final postService = PostService();

  List posts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadFeed();
  }

  Future<void> loadFeed() async {
    final feed = await postService.getFeed();

    if (!mounted) return;

    setState(() {
      posts = feed;
      isLoading = false;
    });
  }

  Future<void> logout(BuildContext context) async {
    await AuthService().logout();

    if (context.mounted) {
      context.go('/login');
    }
  }

  Widget buildFeed() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return RefreshIndicator(
      onRefresh: loadFeed,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: posts.length,
        itemBuilder: (context, index) {
          final post = posts[index];

          return PostCard(
            post: post,
            onLike: () async {
              await postService.toggleLike(
                post["id"],
              );

              loadFeed();
            },
            onUserTap: () {
              context.push(
                '/profile/${post["user_id"]}',
              );
            },
            onOpen: () async {
              await context.push(
                "/post",
                extra: post,
              );

              loadFeed();
            },
          );
        },
      ),
    );
  }

  Widget buildLandscapeLayout() {
    return Row(
      children: [
        const Expanded(
          child: SizedBox(),
        ),
        Expanded(
          flex: 3,
          child: buildFeed(),
        ),
        const Expanded(
          child: SizedBox(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'League Social',
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => logout(context),
            icon: const Icon(
              Icons.logout,
            ),
          ),
        ],
      ),
      body: isLandscape
          ? buildLandscapeLayout()
          : buildFeed(),
      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final createdPost = await context.push(
            '/create-post',
          );

          if (createdPost != null) {
            loadFeed();

            if (context.mounted) {
              await context.push(
                "/post",
                extra: createdPost,
              );

              loadFeed();
            }
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
