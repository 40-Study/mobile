import 'package:flutter/material.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';

/// Chip mạng xã hội trong đầu màn portfolio.
class SocialButton extends StatelessWidget {
  const SocialButton({super.key, required this.type});

  final String type;

  IconData get _icon {
    switch (type) {
      case 'dribbble':
        return Icons.sports_basketball;
      case 'behance':
        return Icons.brush;
      case 'linkedin':
        return Icons.business_center;
      case 'github':
        return Icons.code;
      default:
        return Icons.link;
    }
  }

  // Tên thương hiệu, không dịch
  String get _label => switch (type) {
    'dribbble' => 'Dribbble',
    'behance' => 'Behance',
    'linkedin' => 'LinkedIn',
    'github' => 'GitHub',
    _ => type,
  };

  @override
  Widget build(BuildContext context) =>
      CommunityChip(icon: _icon, label: _label);
}
