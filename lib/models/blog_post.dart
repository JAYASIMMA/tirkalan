import 'package:firebase_database/firebase_database.dart';

class BlogPost {
  final String id;
  final String title;
  final String content;
  final String authorId;
  final String authorName;
  final String? authorProfileImageUrl;
  final String? coverImageUrl;
  final String category;
  final List<String> tags;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int likeCount;
  final int commentCount;
  final int viewCount;

  BlogPost({
    required this.id,
    required this.title,
    required this.content,
    required this.authorId,
    required this.authorName,
    this.authorProfileImageUrl,
    this.coverImageUrl,
    required this.category,
    required this.tags,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.likeCount = 0,
    this.commentCount = 0,
    this.viewCount = 0,
  });

  factory BlogPost.fromSnapshot(DataSnapshot snapshot) {
    final data = snapshot.value as Map<dynamic, dynamic>?;
    if (data == null) {
      throw StateError('Missing data for BlogPost from snapshot ${snapshot.key}');
    }

    final String id = snapshot.key ?? '';
    final String title = data['title'] as String? ?? '';
    final String content = data['content'] as String? ?? '';
    final String authorId = data['authorId'] as String? ?? '';
    final String authorName = data['authorName'] as String? ?? 'அநாமதேய';
    final String? authorProfileImageUrl = data['authorProfileImageUrl'] as String?;
    final String? coverImageUrl = data['coverImageUrl'] as String?;
    final String category = data['category'] as String? ?? 'பொது';
    final List<String> tags = List<String>.from(data['tags'] ?? []);
    final String status = data['status'] as String? ?? 'draft';

    final int createdAtMillis = (data['createdAt'] as int?) ?? DateTime.now().millisecondsSinceEpoch;
    final int updatedAtMillis = (data['updatedAt'] as int?) ?? DateTime.now().millisecondsSinceEpoch;

    final int likesCount = (data['likeCount'] as int?) ?? 0;
    final int commentsCount = (data['commentCount'] as int?) ?? 0;
    final int viewsCount = (data['viewCount'] as int?) ?? 0;

    return BlogPost(
      id: id,
      title: title,
      content: content,
      authorId: authorId,
      authorName: authorName,
      authorProfileImageUrl: authorProfileImageUrl,
      coverImageUrl: coverImageUrl,
      category: category,
      tags: tags,
      status: status,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMillis),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMillis),
      likeCount: likesCount,
      commentCount: commentsCount,
      viewCount: viewsCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'authorId': authorId,
      'authorName': authorName,
      'authorProfileImageUrl': authorProfileImageUrl,
      'coverImageUrl': coverImageUrl,
      'category': category,
      'tags': tags,
      'status': status,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'viewCount': viewCount,
    };
  }

  // Helper method for updating like count
  BlogPost copyWith({
    String? id,
    String? title,
    String? content,
    String? authorId,
    String? authorName,
    String? authorProfileImageUrl,
    String? coverImageUrl,
    String? category,
    List<String>? tags,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? likesCount,
    int? commentsCount,
    int? viewsCount,
  }) {
    return BlogPost(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorProfileImageUrl: authorProfileImageUrl ?? this.authorProfileImageUrl,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      likeCount: likesCount ?? this.likeCount,
      commentCount: commentsCount ?? this.commentCount,
      viewCount: viewsCount ?? this.viewCount,
    );
  }
}