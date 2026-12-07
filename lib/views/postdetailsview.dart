import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:puppy_blog/models/post.dart';
import 'package:puppy_blog/services/post_service.dart' as post_api;

class PostDetailsView extends StatelessWidget {
  final String id;
  const PostDetailsView({super.key, required this.id});

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('文章详情'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/posts'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: '编辑',
            onPressed: () => context.go('/post/$id/edit'),
          ),
        ],
      ),
      body: FutureBuilder<Post?>(
        future: post_api.getPostDetails(id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('加载失败: ${snapshot.error}'));
          }
          final post = snapshot.data;
          if (post == null) {
            return const Center(child: Text('该文章为空'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                post.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: [
                  Chip(
                    label: Text(post.section,
                        style: const TextStyle(fontSize: 11)),
                    visualDensity: VisualDensity.compact,
                  ),
                  if (post.tag.isNotEmpty)
                    Chip(
                      label: Text('#${post.tag}',
                          style: const TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                    ),
                  if (post.pinned)
                    Chip(
                      label: const Text('置顶',
                          style: TextStyle(fontSize: 11, color: Colors.white)),
                      backgroundColor: Colors.redAccent,
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '发布于 ${_fmt(post.createdAt)}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              const Divider(height: 28),
              MarkdownBody(
                data: post.content,
              ),
            ],
          );
        },
      ),
    );
  }
}
