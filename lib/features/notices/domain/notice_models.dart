class NoticeItem {
  const NoticeItem({
    required this.noticeId,
    required this.title,
    this.body = '',
    this.category = '',
    this.publishedAt,
  });

  final int noticeId;
  final String title;
  final String body;
  final String category;
  final String? publishedAt;

  factory NoticeItem.fromJson(Map<String, dynamic> json) => NoticeItem(
        noticeId: _toInt(json['noticeId'] ?? json['NoticeId']),
        title: (json['title'] ?? json['Title'] ?? '').toString(),
        body: (json['body'] ??
                json['Body'] ??
                json['content'] ??
                json['Content'] ??
                '')
            .toString(),
        category: (json['category'] ??
                json['Category'] ??
                json['noticeType'] ??
                json['NoticeType'] ??
                '')
            .toString(),
        publishedAt: (json['publishedAt'] ??
                json['PublishedAt'] ??
                json['createdAt'] ??
                json['CreatedAt'])
            ?.toString(),
      );
}

int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;
