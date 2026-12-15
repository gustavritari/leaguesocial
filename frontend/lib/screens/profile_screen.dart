import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/post_service.dart';
import '../widgets/post_card.dart';
import '../services/friend_service.dart';
import '../services/auth_services.dart';
import '../services/champion_service.dart';

/*
 * Visar en användares profil
 * 
 * Skärmen kan både användas för den som är inloggad eller av en annan användare.
 * Är man ej inloggad kommer man inte åt vissa funktioner.
 * Visar bland annat inlägg, antal vänner och favorit-champion mm.
 */

class ProfileScreen extends StatefulWidget {
  final int? userId;

  const ProfileScreen({
    super.key,
    this.userId,
  });

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final postService = PostService();
  final friendService = FriendService();
  final championService = ChampionService();

  List champions = [];

  dynamic profile;
  List posts = [];

  bool isLoading = true;

  String friendStatus = "none";
  int? currentUserId;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final p = await postService.getProfile(
    userId: widget.userId,
    );

    print("PROFILE DATA: $p");

    final championData =
    await championService.getChampions();

    final userPosts = await postService.getUserPosts(
      userId: widget.userId,
    );

    final myIdString = await AuthService().getUserId();

    if (myIdString == null) return;

    final myId = int.parse(myIdString);

    String status = "none";

    if (widget.userId != null &&
        widget.userId != myId) {
      status = await friendService.getFriendStatus(
        widget.userId!,
      );
    }

    if (!mounted) return;

    setState(() {
      profile = p;
      posts = userPosts;
      champions = championData;
      currentUserId = myId;
      friendStatus = status;
      isLoading = false;
    });
  }
  Widget buildProfileAvatar() {
    final favourite = profile["favourite_champion"];

    // if no favourite champion was found it will display the initial as a circle
    if (favourite == null) {
      return CircleAvatar(
        radius: 60,
        child: Text(
          profile["nickname"][0].toUpperCase(),
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    // else it will display the champions profile picture instead
    final imagePath =
        'assets/champions/$favourite.png';

    return SizedBox(
      width: 120,
      height: 120,
      child: Image(
        image: AssetImage(imagePath),
        fit: BoxFit.cover,
        errorBuilder: (
          context,
          error,
          stackTrace,
        ) {
          return CircleAvatar(
            radius: 60,
            child: Text(
              profile["nickname"][0]
                  .toUpperCase(),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildProfileHeader() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        buildProfileAvatar(),

        const SizedBox(height: 10),

        Text(
          "@${profile["nickname"]}",
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 16),

        buildFavoriteChampion(),

        const SizedBox(height: 16),

        friendButton(),

        const SizedBox(height: 24),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(
              children: [
                Text(
                  "${profile["post_count"]}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text("Posts"),
              ],
            ),
            Column(
              children: [
                Text(
                  "${profile["friend_count"]}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text("Friends"),
              ],
            ),
          ],
        ),
      ],
    );
  }

  dynamic getFavoriteChampion() {
    final favourite =
        profile["favourite_champion"];

    if (favourite == null) {
      return null;
    }

    for (final champion in champions) {
      if (champion["id"] == favourite) {
        return champion;
      }
    }

    return null;
  }

  Widget buildFavoriteChampion() {
    final champion =
        getFavoriteChampion();

    final isOwnProfile =
        widget.userId == null ||
        widget.userId == currentUserId;

    if (champion == null) {
      if (!isOwnProfile) {
        return const SizedBox.shrink();
      }

      return OutlinedButton.icon(
        onPressed: chooseChampion,
        icon: const Icon(
          Icons.star_border,
        ),
        label: const Text(
          "Choose favourite champion",
        ),
      );
    }

    return Column(
      children: [
        const Text(
          "Favourite champion",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          champion["name"],
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 2),

        Text(
          champion["title"],
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context)
                .colorScheme
                .onSurfaceVariant,
          ),
        ),

        if (isOwnProfile) ...[
          const SizedBox(height: 4),

          TextButton(
            onPressed: chooseChampion,
            child: const Text(
              "Change",
            ),
          ),
        ],
      ],
    );
  }

  Future<void> chooseChampion() async {
    final selectedChampion =
        await showDialog<dynamic>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Choose favourite champion",
          ),
          content: SizedBox(
            width: 400,
            height: 500,
            child: ListView.builder(
              itemCount: champions.length,
              itemBuilder: (context, index) {
                final champion =
                    champions[index];

                return ListTile(
                  title: Text(
                    champion["name"],
                  ),
                  subtitle: Text(
                    champion["title"],
                  ),
                  onTap: () {
                    Navigator.pop(
                      context,
                      champion,
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );

    if (selectedChampion == null) {
      return;
    }

    final success =
        await championService
            .setFavoriteChampion(
      selectedChampion["id"],
    );

    if (success) {
      loadProfile();
    }
  }

  Widget buildPostsList() {
    final isOwnProfile = widget.userId == null ||
        widget.userId == currentUserId;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          isOwnProfile ? "My Posts" : "Posts",
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        if (posts.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 20),
            child: Center(
              child: Text(
                "No posts yet",
              ),
            ),
          ),

        ...posts.map((post) {
          return PostCard(
            post: post,

            onUserTap: () {
              context.push(
                '/profile/${post["user_id"]}',
              );
            },

            onLike: () async {
              await postService.toggleLike(
                post["id"],
              );

              loadProfile();
            },

            onOpen: () async {
              await context.push(
                "/post",
                extra: post,
              );

              loadProfile();
            },
          );
        }),
      ],
    );
  }

  Widget buildPortraitLayout() {
    return RefreshIndicator(
      onRefresh: loadProfile,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 20),

          buildProfileHeader(),

          const SizedBox(height: 30),

          Text(
            widget.userId == null ||
                    widget.userId == currentUserId
                ? "My Posts"
                : "Posts",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          if (posts.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: Center(
                child: Text(
                  "No posts yet",
                ),
              ),
            ),

          ...posts.map((post) {
            return PostCard(
              post: post,

              onUserTap: () {
                context.push(
                  '/profile/${post["user_id"]}',
                );
              },

              onLike: () async {
                await postService.toggleLike(
                  post["id"],
                );

                loadProfile();
              },

              onOpen: () async {
                await context.push(
                  "/post",
                  extra: post,
                );

                loadProfile();
              },
            );
          }),
        ],
      ),
    );
  }

  Widget buildLandscapeLayout() {
    return RefreshIndicator(
      onRefresh: loadProfile,
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: ListView(
              physics:
                  const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 20),

                buildProfileHeader(),
              ],
            ),
          ),

          const VerticalDivider(
            width: 1,
          ),

          Expanded(
            flex: 3,
            child: buildPostsList(),
          ),
        ],
      ),
    );
  }

  Widget friendButton() {
    if (widget.userId == null ||
        widget.userId == currentUserId) {
      return const SizedBox.shrink();
    }

    if (friendStatus == "friends") {
      return FilledButton.icon(
        onPressed: () async {
          await friendService.removeFriend(
            widget.userId!,
          );

          loadProfile();
        },
        icon: const Icon(
          Icons.person_remove,
        ),
        label: const Text(
          "Remove friend",
        ),
      );
    }

    if (friendStatus == "outgoing") {
      return OutlinedButton.icon(
        onPressed: () async {
          await friendService.cancelRequest(
            widget.userId!,
          );

          loadProfile();
        },
        icon: const Icon(
          Icons.undo,
        ),
        label: const Text(
          "Cancel request",
        ),
      );
    }

    if (friendStatus == "incoming") {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.icon(
            onPressed: () async {
              await friendService.acceptRequest(
                widget.userId!,
              );

              loadProfile();
            },
            icon: const Icon(
              Icons.check,
            ),
            label: const Text(
              "Accept",
            ),
          ),

          OutlinedButton.icon(
            onPressed: () async {
              await friendService.declineRequest(
                widget.userId!,
              );

              loadProfile();
            },
            icon: const Icon(
              Icons.close,
            ),
            label: const Text(
              "Decline",
            ),
          ),
        ],
      );
    }

    return FilledButton.icon(
      onPressed: () async {
        await friendService.sendFriendRequestById(
          widget.userId!,
        );

        loadProfile();
      },
      icon: const Icon(
        Icons.person_add,
      ),
      label: const Text(
        "Add friend",
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final isOwnProfile =
        widget.userId == null ||
        widget.userId == currentUserId;

    final isLandscape =
        MediaQuery.of(context).orientation ==
            Orientation.landscape;

    return Scaffold(
      appBar: isOwnProfile
          ? null
          : AppBar(
              title: Text(
                "@${profile["nickname"]}",
              ),
              centerTitle: true,
            ),

      body: isLandscape
          ? buildLandscapeLayout()
          : buildPortraitLayout(),
    );
  }
}