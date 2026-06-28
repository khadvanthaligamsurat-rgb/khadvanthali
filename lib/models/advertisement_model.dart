/// A single media item inside a post (image or video)
class MediaItem {
  final String url;
  final String type; // 'image' | 'video'
  final int? width;
  final int? height;

  const MediaItem({
    required this.url,
    required this.type,
    this.width,
    this.height,
  });

  bool get isVideo => type == 'video';
  bool get isImage => !isVideo;

  double get aspectRatio {
    if (width != null && height != null && height! > 0) return width! / height!;
    return 4 / 3;
  }

  factory MediaItem.fromJson(Map<String, dynamic> j) => MediaItem(
        url: j['url'] as String,
        type: j['type'] as String? ?? 'image',
        width: (j['width'] as num?)?.toInt(),
        height: (j['height'] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        'url': url,
        'type': type,
        if (width != null) 'width': width,
        if (height != null) 'height': height,
      };
}

/// Community post model (formerly advertisement)
class AdvertisementModel {
  final String id;
  final String userId;
  final List<MediaItem> mediaItems;
  final String? caption;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int commentCount;
  final int likeCount;
  final bool isLiked;
  final String? userName;
  final String? userEmail;
  final String? userProfileImage;

  AdvertisementModel({
    required this.id,
    required this.userId,
    required this.mediaItems,
    this.caption,
    required this.createdAt,
    required this.updatedAt,
    this.commentCount = 0,
    this.likeCount = 0,
    this.isLiked = false,
    this.userName,
    this.userEmail,
    this.userProfileImage,
  });

  bool get hasMedia => mediaItems.isNotEmpty;
  bool get hasMultiple => mediaItems.length > 1;
  MediaItem? get firstMedia => mediaItems.isNotEmpty ? mediaItems.first : null;

  AdvertisementModel copyWith({
    int? commentCount,
    int? likeCount,
    bool? isLiked,
    List<MediaItem>? mediaItems,
    String? caption,
  }) {
    return AdvertisementModel(
      id: id,
      userId: userId,
      mediaItems: mediaItems ?? this.mediaItems,
      caption: caption ?? this.caption,
      createdAt: createdAt,
      updatedAt: updatedAt,
      commentCount: commentCount ?? this.commentCount,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      userName: userName,
      userEmail: userEmail,
      userProfileImage: userProfileImage,
    );
  }

  factory AdvertisementModel.fromJson(Map<String, dynamic> json) {
    // Parse media_items JSONB array
    List<MediaItem> items = [];
    final raw = json['media_items'];
    if (raw is List && raw.isNotEmpty) {
      items = raw
          .map((e) => MediaItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    // Backward compat: old schema had image_url / width / height columns
    if (items.isEmpty && json['image_url'] != null) {
      items = [
        MediaItem(
          url: json['image_url'] as String,
          type: 'image',
          width: json['width'] as int?,
          height: json['height'] as int?,
        )
      ];
    }

    return AdvertisementModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      mediaItems: items,
      caption: json['caption'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      commentCount: json['comment_count'] != null
          ? (json['comment_count'] as num).toInt()
          : 0,
      likeCount:
          json['like_count'] != null ? (json['like_count'] as num).toInt() : 0,
      isLiked: json['is_liked'] as bool? ?? false,
      userName: json['poster'] != null
          ? (json['poster']['full_name'] as String?)
          : (json['poster_name'] ?? json['user_name']) as String?,
      userEmail: json['poster'] != null
          ? (json['poster']['email'] as String?)
          : (json['poster_email'] ?? json['user_email']) as String?,
      userProfileImage: json['poster'] != null
          ? (json['poster']['profile_image_url'] as String?)
          : (json['poster_profile_image'] ?? json['user_profile_image'])
              as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'media_items': mediaItems.map((e) => e.toJson()).toList(),
        'caption': caption,
      };
}
