import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meread/models/post.dart';

class PostCard extends StatelessWidget {
  final Post post;
  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Get.theme.colorScheme.secondaryContainer
            .withAlpha(post.read ? 20 : 60),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            post.title,
            style: TextStyle(
              fontSize: 16,
              color: post.read
                  ? Theme.of(context).colorScheme.outline.withAlpha(150)
                  : null,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            post.pubDate.toLocal().toString().substring(0, 16),
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.secondary.withAlpha(
                    post.read ? 120 : 255,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
