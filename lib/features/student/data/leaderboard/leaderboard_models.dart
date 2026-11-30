import 'package:equatable/equatable.dart';

enum LeaderboardPeriod { weekly, monthly, allTime }

extension LeaderboardPeriodQuery on LeaderboardPeriod {
  String get query => switch (this) {
    LeaderboardPeriod.weekly => 'weekly',
    LeaderboardPeriod.monthly => 'monthly',
    LeaderboardPeriod.allTime => 'all_time',
  };
}

final class LeaderboardEntry extends Equatable {
  const LeaderboardEntry({
    required this.rank,
    required this.points,
    required this.displayName,
    this.userId,
    this.isMe = false,
  });

  final int rank;
  final int points;
  final String displayName;
  final String? userId;
  final bool isMe;

  bool get canOpenProfile => userId != null && !isMe;

  static LeaderboardEntry? tryParse(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final rank = value['rank'];
    final points = value['points'];
    final name = value['display_name'];
    if (rank is! int || rank < 1 || points is! int || name is! String) {
      return null;
    }
    final id = value['user_id'];
    return LeaderboardEntry(
      rank: rank,
      points: points,
      displayName: name,
      userId: id is String && id.trim().isNotEmpty ? id : null,
      isMe: value['is_me'] == true,
    );
  }

  @override
  List<Object?> get props => [rank, points, displayName, userId, isMe];

  // Privacy: không đưa danh tính vào Bloc logger.
  @override
  String toString() => 'LeaderboardEntry(rank: $rank, points: $points)';
}

final class LeaderboardClass extends Equatable {
  const LeaderboardClass(this.id, this.name);

  final String id;
  final String name;

  static LeaderboardClass? tryParse(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final id = value['id'];
    final name = value['name'];
    return id is String && id.isNotEmpty && name is String
        ? LeaderboardClass(id, name)
        : null;
  }

  @override
  List<Object?> get props => [id, name];

  @override
  String toString() => 'LeaderboardClass';
}

final class LeaderboardBoard {
  LeaderboardBoard({
    required List<LeaderboardEntry> entries,
    required this.total,
  }) : entries = List.unmodifiable(entries);

  final List<LeaderboardEntry> entries;
  final int total;
}
