import 'package:flutter/material.dart';

class Comment extends StatelessWidget {
  final dynamic comment;
  //Callback när användaren trycker på författarensnamn
  final VoidCallback onUserTap;
  //callback för borttagning av kommentar, är null om användaren saknar behörighet
  final VoidCallback? onDelete;

  //callbacks är en funktion som du skickar till en annan funktion eller widgets. "När det här händer, kör den här funktionen"

  const Comment({
    super.key,
    required this.comment,
    required this.onUserTap,
    this.onDelete,
  });


  /*
   * Visar en kommentar till ett inlägg
   * 
   * Innehåll och användare som skrev den visas upp.
   * Användar namnet kan användas för att ta sig till profilen
   * Om det går att ta bort så visas även den möjligheten för användaren
   */
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: 8,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: onUserTap,
                  child: Text(
                    "@${comment["from"]}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent,
                    ),
                  ),
                ),

                const Spacer(),

                if (onDelete != null)
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 20,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 6),

            Text(comment["body"]),
          ],
        ),
      ),
    );
  }
}