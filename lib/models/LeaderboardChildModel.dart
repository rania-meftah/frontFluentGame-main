class LeaderboardChild {
  final String name;
  final String? avatar;
  final int score;

  LeaderboardChild({required this.name, this.avatar, required this.score});

  factory LeaderboardChild.fromJson(Map<String, dynamic> json) {
    return LeaderboardChild(
      name: json['name'] ?? '',
      avatar: json['avatar'],
      score: json['score'] ?? 0,
    );
  }
}
