import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

/// Lời mời con gửi phụ huynh (`GET /invitations/pending`).
@immutable
class ParentInvitationModel extends Equatable {
  const ParentInvitationModel({
    required this.id,
    this.relationship = '',
    this.message,
    this.createdAt,
    this.expiresAt,
    this.studentName,
    this.studentAvatarUrl,
  });

  factory ParentInvitationModel.fromJson(Map<String, dynamic> json) {
    String? str(Object? v) {
      final s = v?.toString().trim();
      return s == null || s.isEmpty ? null : s;
    }

    final student = json['student'];
    final s = student is Map<String, dynamic>
        ? student
        : const <String, dynamic>{};
    return ParentInvitationModel(
      id: str(json['id']) ?? '',
      relationship: str(json['relationship']) ?? '',
      message: str(json['message']),
      createdAt: DateTime.tryParse(str(json['created_at']) ?? ''),
      expiresAt: DateTime.tryParse(str(json['expires_at']) ?? ''),
      studentName: str(s['full_name']) ?? str(s['user_name']),
      studentAvatarUrl: str(s['avatar_url']),
    );
  }

  final String id;
  final String relationship;
  final String? message;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final String? studentName;
  final String? studentAvatarUrl;

  @override
  List<Object?> get props => [
    id,
    relationship,
    message,
    createdAt,
    expiresAt,
    studentName,
    studentAvatarUrl,
  ];
}
