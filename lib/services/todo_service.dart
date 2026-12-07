import 'package:puppy_blog/models/todo.dart';
import 'package:puppy_blog/services/api_client.dart';

Future<List<Todo>> getTodos() async {
  final res = await dio.get('/api/todos');
  return (res.data as List)
      .map((e) => Todo.fromJson(e as Map<String, dynamic>))
      .toList();
}

Future<Map<String, dynamic>> createTodo({required String title}) async {
  final res = await dio.post('/api/todos', data: {'title': title, 'done': 0});
  return res.data as Map<String, dynamic>;
}

Future<Map<String, dynamic>> updateTodo({required String id, String? title, bool? done}) async {
  final data = <String, dynamic>{};
  if (title != null) data['title'] = title;
  if (done != null) data['done'] = done ? 1 : 0;
  final res = await dio.put('/api/todos/$id', data: data);
  return res.data as Map<String, dynamic>;
}

Future<Map<String, dynamic>> deleteTodo({required String id}) async {
  final res = await dio.delete('/api/todos/$id');
  return res.data as Map<String, dynamic>;
}
