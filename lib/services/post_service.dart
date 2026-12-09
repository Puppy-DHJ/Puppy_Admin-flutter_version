import 'package:puppy_blog/models/post.dart';
import 'package:puppy_blog/services/api_client.dart';

Future<List<Post>> getAllPosts({int pageSize = 10}) async {
  final List<Post> all = [];
  int page = 1;
  while (true) {
    final res = await dio.post(
      '/api/getposts',
      queryParameters: {'page': page, 'page_size': pageSize},
    );
    final list = (res.data['list'] as List)
        .map((e) => Post.fromJson(e as Map<String, dynamic>))
        .toList();
    all.addAll(list);
    final total = res.data['total'];
    if (list.isEmpty || (total != null && all.length >= total)) break;
    page++;
  }
  return all;
}

Future<Post?> getPostDetails(String id) async {
  final res =
      await dio.post('/api/getpost', queryParameters: {'id': id});
  final post = res.data['post'];
  if (post == null) return null;
  return Post.fromJson(post as Map<String, dynamic>);
}

Future<Map<String, dynamic>> uploadPost({
  required String title,
  required String content,
  required String section,
  String tag = '',
  bool pinned = false,
}) async {
  final res = await dio.post('/api/createpost', data: {
    'title': title,
    'content': content,
    'section': section,
    if (tag.isNotEmpty) 'tag': tag,
    'pinned': pinned,
  });
  return Map<String, dynamic>.from(res.data as Map);
}

Future<Map<String, dynamic>> updatePost({
  required String id,
  required String title,
  required String content,
  required String section,
  String tag = '',
  bool pinned = false,
}) async {
  final res = await dio.post('/api/updatepost', data: {
    'id': id,
    'title': title,
    'content': content,
    'section': section,
    'tag': tag,
    'pinned': pinned,
  });
  return Map<String, dynamic>.from(res.data as Map);
}

Future<Map<String, dynamic>> deletePost(String id) async {
  final res =
      await dio.post('/api/deletepost', queryParameters: {'id': id});
  return Map<String, dynamic>.from(res.data as Map);
}
