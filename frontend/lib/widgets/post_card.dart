import 'package:flutter/material.dart';

class PostCard
    extends StatelessWidget {

  final dynamic post;
  final VoidCallback onLike;
  final VoidCallback onOpen;
  final VoidCallback onUserTap;

  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onOpen,
    required this.onUserTap,
  });

  @override
  Widget build(
      BuildContext context){

    return GestureDetector(

      onTap:onOpen,

      child:Card(
        margin:
        const EdgeInsets.only(
            bottom:16
        ),

        child:Padding(
          padding:
          const EdgeInsets.all(
              16
          ),

          child:Column(
            crossAxisAlignment:
            CrossAxisAlignment
                .start,

            children:[

              GestureDetector(
                onTap: onUserTap,
                child: Text(
                  "@${post["nickname"]}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,
                  ),
                ),
              ),

              const SizedBox(
                  height:8
              ),

              Text(
                post["body"]
              ),

              const SizedBox(
                  height:12
              ),

              Row(
                children:[

                  IconButton(
                    onPressed: onLike,

                    icon: Icon(

                      post["liked_by_me"]

                      ? Icons.favorite
                      : Icons.favorite_border,

                    ),

                    color:

                      post["liked_by_me"]

                      ? Colors.red
                      : null,
                  ),

                  Text(
                      "${post["like_count"]}"
                  ),

                  const SizedBox(
                      width:8
                  ),

                  const Icon(
                    Icons.comment_outlined
                  ),

                  Text(
                    "${post["comments"].length}"
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}