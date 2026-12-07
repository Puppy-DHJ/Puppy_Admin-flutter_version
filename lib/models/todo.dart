class Todo {
  final String id;
  final String title;
  final bool done;
  final String userId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Todo({
    required this.id,
    required this.title,
    required this.done,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Todo.fromJson(Map<String, dynamic> json) {
    String s(dynamic v) => v?.toString() ?? '';
    bool b(dynamic v) => v == true || v == 1 || v == '1';
    DateTime? dt(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());
    final now = DateTime.now();
    return Todo(
      id: s(json['id']),
      title: s(json['title']),
      done: b(json['done']),
      userId: s(json['user_id']),
      createdAt: dt(json['created_at']) ?? now,
      updatedAt: dt(json['updated_at']) ?? now,
    );
  }
}
