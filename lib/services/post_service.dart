import 'package:puppy_blog/models/post.dart';
import 'package:puppy_blog/services/api_client.dart';

Future<List<Post>> getAllPosts() async {
  final res = await dio.post('/api/getposts', data: {});
  final list = (res.data['list'] as List)
      .map((e) => Post.fromJson(e as Map<String, dynamic>))
      .toList();
  return list;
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
