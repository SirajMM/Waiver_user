class InviteFriendsResponse {
  final int status;
  final String message;
  final InviteFriendsData data;

  InviteFriendsResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory InviteFriendsResponse.fromJson(Map<String, dynamic> json) {
    return InviteFriendsResponse(
      status: json['status'],
      message: json['message'],
      data: InviteFriendsData.fromJson(json['data']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data.toJson(),
    };
  }
}

class InviteFriendsData {
  final String? topic;
  final String? subTopic;
  final String? description;
  final String? link;
  final int? shareCount;
  final int? successCount;
  final String? code;

  InviteFriendsData({
    required this.topic,
    required this.subTopic,
    required this.description,
    this.link,
    required this.shareCount,
    required this.successCount,
    this.code,
  });

  factory InviteFriendsData.fromJson(Map<String, dynamic> json) {
    return InviteFriendsData(
      topic: json['topic'],
      subTopic: json['sub_topic'],
      description: json['description'],
      link: json['link'],
      shareCount: json['share_count'],
      successCount: json['success_count'],
      code: json['code'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'topic': topic,
      'sub_topic': subTopic,
      'description': description,
      'link': link,
      'share_count': shareCount,
      'success_count': successCount,
      'code': code,
    };
  }
}
