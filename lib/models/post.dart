/// 帖子模型。服务器返回字段：
/// id, title, content, tag, section, pinned(bool), user_id,
/// author{...}, created_at, updated_at, can_delete(bool)
class Post {
  final String id;
  final String title;
  final String content;
  final String tag;
  final bool pinned;
  final String userID;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String section;
  final bool canDelete;
  final String authorName;

  const Post({
    required this.id,
    required this.title,
    required this.content,
    required this.tag,
    required this.pinned,
    required this.userID,
    required this.createdAt,
    required this.updatedAt,
    required this.section,
    required this.canDelete,
    required this.authorName,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    String s(dynamic v) => v?.toString() ?? '';
    bool b(dynamic v) =>
        v == true || v?.toString() == '1' || v?.toString() == 'true';
    DateTime? dt(dynamic v) =>
        v == null ? null : DateTime.tryParse(v.toString());
    final now = DateTime.now();
    final author = json['author'];
    return Post(
      id: s(json['id']),
      title: s(json['title']),
      content: s(json['content']),
      tag: s(json['tag']),
      pinned: b(json['pinned']),
      userID: s(json['user_id']),
      createdAt: dt(json['created_at']) ?? now,
      updatedAt: dt(json['updated_at']) ?? now,
      section: s(json['section']),
      canDelete: b(json['can_delete']),
      authorName: author is Map
          ? (s(author['nickname']).isNotEmpty
              ? s(author['nickname'])
              : s(author['username']))
          : '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'tag': tag,
        'pinned': pinned,
        'user_id': userID,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'section': section,
      };
}
