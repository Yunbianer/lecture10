/// 备忘录数据模型。
///
/// 字段与 notes 表一一对应：
/// id 自增主键 · title 非空 · body 正文 · pinned 置顶(0/1)
/// color 便签色 · updatedAt 最后更新时间（ISO 字符串）
class Note {
  const Note({
    this.id,
    required this.title,
    required this.body,
    this.pinned = false,
    this.color = 'orange',
    required this.updatedAt,
  });

  final int? id;
  final String title;
  final String body;
  final bool pinned;
  final String color;
  final String updatedAt;

  Note copyWith({
    int? id,
    String? title,
    String? body,
    bool? pinned,
    String? color,
    String? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      pinned: pinned ?? this.pinned,
      color: color ?? this.color,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'body': body,
      'pinned': pinned ? 1 : 0,
      'color': color,
      'updatedAt': updatedAt,
    };
  }

  factory Note.fromMap(Map<String, Object?> map) {
    return Note(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '（无标题）',
      body: map['body'] as String? ?? '',
      pinned: (map['pinned'] as int? ?? 0) == 1,
      color: map['color'] as String? ?? 'orange',
      updatedAt: map['updatedAt'] as String? ?? '',
    );
  }

  Map<String, Object?> toJson() => toMap();
}
