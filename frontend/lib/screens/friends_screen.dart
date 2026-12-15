import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/friend_service.dart';

/*
 * Visar och hanterar användarens vänskapsrelationer/förfrågninar
 * 
 * Här kan man skicka, neka, acceptera, återkalla samt avsluta vänskaps-förfrågningar/relationer
 * Använder sig av FriendService för att kommunicera med servern
 */

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() =>
      _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final friendService = FriendService();
  final nicknameController = TextEditingController();

  List incoming = [];
  List outgoing = [];
  List friends = [];

  bool isLoading = true;
  String? message;

  @override
  void initState() {
    super.initState();
    loadFriendsPage();
  }

  Future<void> loadFriendsPage() async {
    final incomingData =
        await friendService.getIncomingRequests();

    final outgoingData =
        await friendService.getOutgoingRequests();

    final friendsData =
        await friendService.getFriends();

    if (!mounted) return;

    setState(() {
      incoming = incomingData;
      outgoing = outgoingData;
      friends = friendsData;
      isLoading = false;
    });
  }

  Future<void> sendRequest() async {
    final nickname =
        nicknameController.text.trim();

    if (nickname.isEmpty) {
      return;
    }

    final success =
        await friendService
            .sendFriendRequestByNickname(
      nickname,
    );

    nicknameController.clear();

    if (!mounted) return;

    setState(() {
      message = success
          ? "Friend request sent"
          : "Could not send friend request";
    });

    loadFriendsPage();
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 24,
        bottom: 8,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget emptyText(String text) {
    return Text(
      text,
      style: TextStyle(
        color: Theme.of(context)
            .colorScheme
            .onSurfaceVariant,
      ),
    );
  }

  Widget buildSendRequestSection() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        sectionTitle(
          "Send friend request",
        ),

        Row(
          children: [
            Expanded(
              child: TextField(
                controller:
                    nicknameController,
                decoration:
                    const InputDecoration(
                  labelText: "Nickname",
                  border:
                      OutlineInputBorder(),
                ),
                onSubmitted: (_) {
                  sendRequest();
                },
              ),
            ),

            const SizedBox(width: 8),

            FilledButton(
              onPressed: sendRequest,
              child: const Text(
                "Send",
              ),
            ),
          ],
        ),

        if (message != null) ...[
          const SizedBox(height: 8),
          Text(message!),
        ],
      ],
    );
  }

  Widget buildIncomingSection() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        sectionTitle(
          "Incoming requests",
        ),

        if (incoming.isEmpty)
          emptyText(
            "No incoming requests",
          )
        else
          ...incoming.map(
            (request) {
              final user =
                  request["requester"];

              return Card(
                child: ListTile(
                  title: Text(
                    "@${user["nickname"]}",
                  ),

                  onTap: () async {
                    await context.push(
                      '/profile/${user["id"]}',
                    );

                    loadFriendsPage();
                  },

                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.check,
                        ),
                        tooltip: "Accept",
                        onPressed: () async {
                          await friendService
                              .acceptRequest(
                            user["id"],
                          );

                          loadFriendsPage();
                        },
                      ),

                      IconButton(
                        icon: const Icon(
                          Icons.close,
                        ),
                        tooltip: "Decline",
                        onPressed: () async {
                          await friendService
                              .declineRequest(
                            user["id"],
                          );

                          loadFriendsPage();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget buildOutgoingSection() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        sectionTitle(
          "Outgoing requests",
        ),

        if (outgoing.isEmpty)
          emptyText(
            "No outgoing requests",
          )
        else
          ...outgoing.map(
            (request) {
              final user =
                  request["addressee"];

              return Card(
                child: ListTile(
                  title: Text(
                    "@${user["nickname"]}",
                  ),

                  onTap: () async {
                    await context.push(
                      '/profile/${user["id"]}',
                    );

                    loadFriendsPage();
                  },

                  trailing: IconButton(
                    icon: const Icon(
                      Icons.undo,
                    ),
                    tooltip:
                        "Cancel request",
                    onPressed: () async {
                      await friendService
                          .cancelRequest(
                        user["id"],
                      );

                      loadFriendsPage();
                    },
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget buildFriendsSection() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        sectionTitle(
          "Friends",
        ),

        if (friends.isEmpty)
          emptyText(
            "No friends yet",
          )
        else
          ...friends.map(
            (friend) {
              return Card(
                child: ListTile(
                  title: Text(
                    "@${friend["nickname"]}",
                  ),

                  onTap: () async {
                    await context.push(
                      '/profile/${friend["id"]}',
                    );

                    loadFriendsPage();
                  },

                  trailing: IconButton(
                    icon: const Icon(
                      Icons.person_remove,
                    ),
                    tooltip:
                        "Remove friend",
                    onPressed: () async {
                      await friendService
                          .removeFriend(
                        friend["id"],
                      );

                      loadFriendsPage();
                    },
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget buildPortraitLayout() {
    return RefreshIndicator(
      onRefresh: loadFriendsPage,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.all(16),
        children: [
          buildSendRequestSection(),
          buildIncomingSection(),
          buildOutgoingSection(),
          buildFriendsSection(),
        ],
      ),
    );
  }

  Widget buildLandscapeLayout() {
    return RefreshIndicator(
      onRefresh: loadFriendsPage,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.all(16),
        children: [
          buildSendRequestSection(),

          const SizedBox(height: 16),

          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.only(
                    right: 12,
                  ),
                  child: Column(
                    children: [
                      buildIncomingSection(),
                      buildOutgoingSection(),
                    ],
                  ),
                ),
              ),

              const VerticalDivider(),

              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.only(
                    left: 12,
                  ),
                  child:
                      buildFriendsSection(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child:
            CircularProgressIndicator(),
      );
    }

    final isLandscape =
        MediaQuery.of(context)
                .orientation ==
            Orientation.landscape;

    return isLandscape
        ? buildLandscapeLayout()
        : buildPortraitLayout();
  }
}