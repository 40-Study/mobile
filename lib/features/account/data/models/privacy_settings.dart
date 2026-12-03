import 'package:equatable/equatable.dart';

/// Giá trị `profile_visibility` (backend UpdatePrivacySettingsDTO oneof).
enum ProfileVisibility {
  public('public'),
  friends('friends'),
  private('private'),
  hidden('hidden');

  const ProfileVisibility(this.wire);
  final String wire;
}

/// Giá trị `activity_status` (default everyone, web dùng 3 giá trị này).
enum ActivityStatus {
  everyone('everyone'),
  friends('friends'),
  none('none');

  const ActivityStatus(this.wire);
  final String wire;
}

/// Giá trị `leaderboard_display` (backend oneof name/username/anonymous).
enum LeaderboardDisplay {
  name('name'),
  username('username'),
  anonymous('anonymous');

  const LeaderboardDisplay(this.wire);
  final String wire;
}

T _byWire<T extends Enum>(
  List<T> values,
  Object? raw,
  T fallback,
  String Function(T) wire,
) {
  for (final v in values) {
    if (wire(v) == raw) return v;
  }
  return fallback;
}

class PrivacySettings extends Equatable {
  const PrivacySettings({
    this.profileVisibility = ProfileVisibility.public,
    this.activityStatus = ActivityStatus.everyone,
    this.leaderboardDisplay = LeaderboardDisplay.name,
  });

  // Giá trị lạ → fallback default giống backend defaultUserPreference
  factory PrivacySettings.fromJson(Map<String, dynamic> json) =>
      PrivacySettings(
        profileVisibility: _byWire(
          ProfileVisibility.values,
          json['profile_visibility'],
          ProfileVisibility.public,
          (v) => v.wire,
        ),
        activityStatus: _byWire(
          ActivityStatus.values,
          json['activity_status'],
          ActivityStatus.everyone,
          (v) => v.wire,
        ),
        leaderboardDisplay: _byWire(
          LeaderboardDisplay.values,
          json['leaderboard_display'],
          LeaderboardDisplay.name,
          (v) => v.wire,
        ),
      );

  final ProfileVisibility profileVisibility;
  final ActivityStatus activityStatus;
  final LeaderboardDisplay leaderboardDisplay;

  PrivacySettings copyWith({
    ProfileVisibility? profileVisibility,
    ActivityStatus? activityStatus,
    LeaderboardDisplay? leaderboardDisplay,
  }) => PrivacySettings(
    profileVisibility: profileVisibility ?? this.profileVisibility,
    activityStatus: activityStatus ?? this.activityStatus,
    leaderboardDisplay: leaderboardDisplay ?? this.leaderboardDisplay,
  );

  @override
  List<Object?> get props => [
    profileVisibility,
    activityStatus,
    leaderboardDisplay,
  ];
}

/// Một thay đổi gửi lên PUT: chỉ field được chọn.
sealed class PrivacyChange {
  const PrivacyChange();

  Map<String, dynamic> toJson();
  PrivacySettings applyTo(PrivacySettings s);
}

final class ProfileVisibilityChange extends PrivacyChange {
  const ProfileVisibilityChange(this.value);
  final ProfileVisibility value;

  @override
  Map<String, dynamic> toJson() => {'profile_visibility': value.wire};

  @override
  PrivacySettings applyTo(PrivacySettings s) =>
      s.copyWith(profileVisibility: value);
}

final class ActivityStatusChange extends PrivacyChange {
  const ActivityStatusChange(this.value);
  final ActivityStatus value;

  @override
  Map<String, dynamic> toJson() => {'activity_status': value.wire};

  @override
  PrivacySettings applyTo(PrivacySettings s) =>
      s.copyWith(activityStatus: value);
}

final class LeaderboardDisplayChange extends PrivacyChange {
  const LeaderboardDisplayChange(this.value);
  final LeaderboardDisplay value;

  @override
  Map<String, dynamic> toJson() => {'leaderboard_display': value.wire};

  @override
  PrivacySettings applyTo(PrivacySettings s) =>
      s.copyWith(leaderboardDisplay: value);
}
