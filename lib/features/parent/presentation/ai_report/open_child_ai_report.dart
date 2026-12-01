import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/ai_report/child_ai_report_cubit.dart';
import 'package:study/features/parent/presentation/ai_report/child_ai_report_screen.dart';
import 'package:study/features/parent/presentation/analytics/open_child_analytics.dart';
import 'package:study/l10n/app_localizations.dart';

/// Mở màn Báo cáo nhận xét của con; điều phối gắn vào child detail.
Future<void> openChildAiReport(
  BuildContext context,
  String childId, {
  String? childName,
}) => Navigator.of(context).push<void>(
  MaterialPageRoute<void>(
    builder: (_) => BlocProvider(
      create: (_) => diContainer<ChildAiReportCubit>(param1: childId)..load(),
      child: ChildAiReportScreen(childName: childName),
    ),
  ),
);

/// Lối vào Báo cáo nhận xét dạng thẻ.
Widget childAiReportEntryTile(
  BuildContext context, {
  required String childId,
  String? childName,
}) {
  final l10n = AppLocalizations.of(context)!;
  return ParentReportEntryTile(
    icon: Icons.description_outlined,
    title: l10n.parentP3AiReportTitle,
    subtitle: l10n.parentP3AiReportEntrySubtitle,
    onTap: () => openChildAiReport(context, childId, childName: childName),
  );
}
