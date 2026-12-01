import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_absence_request_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/absence_requests/widgets/absence_request_card.dart';
import 'package:study/features/teacher/presentation/absence_requests/widgets/approve_absence_sheet.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_empty_state.dart';
import 'package:study/theme/theme.dart';

/// Screen hiển thị danh sách đơn xin vắng để teacher duyệt
class TeacherAbsenceRequestsScreen extends StatefulWidget {
  const TeacherAbsenceRequestsScreen({
    super.key,
    required this.api,
  });

  final TeacherApi api;

  @override
  State<TeacherAbsenceRequestsScreen> createState() =>
      _TeacherAbsenceRequestsScreenState();
}

class _TeacherAbsenceRequestsScreenState
    extends State<TeacherAbsenceRequestsScreen> {
  late final TeacherAbsenceRequestApi _absenceApi;
  late Future<List<AbsenceRequest>> _future;

  bool _showPendingOnly = true;
  final _loadingIds = <String>{};

  @override
  void initState() {
    super.initState();
    _absenceApi = TeacherAbsenceRequestApi(widget.api);
    _future = _load();
  }

  Future<List<AbsenceRequest>> _load() async {
    final allItems = <AbsenceRequest>[];
    var page = 1;
    const pageSize = 20;

    while (true) {
      final response = await _absenceApi.list(
        status: _showPendingOnly ? 'pending' : null,
        page: page,
        pageSize: pageSize,
      );
      allItems.addAll(response.items);

      // Stop khi đã load hết hoặc không còn items
      if (allItems.length >= response.total || response.items.isEmpty) {
        break;
      }
      page++;
    }
    return allItems;
  }

  void _reload() => setState(() {
        _future = _load();
      });

  void _toggleFilter() => setState(() {
        _showPendingOnly = !_showPendingOnly;
        _future = _load();
      });

  Future<void> _approve(AbsenceRequest request) async {
    if (_loadingIds.contains(request.id)) return;
    final approved = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ApproveAbsenceSheet(api: widget.api, request: request),
    );
    if (approved != true || !mounted || !_loadingIds.add(request.id)) return;
    setState(() {});
    try {
      await _absenceApi.approve(request.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã duyệt đơn xin vắng')),
        );
        _reload();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(absenceRequestErrorMessage(e)),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      _loadingIds.remove(request.id);
      if (mounted) setState(() {});
    }
  }

  Future<void> _reject(AbsenceRequest request, String? note) async {
    if (!_loadingIds.add(request.id)) return;
    setState(() {});
    try {
      await _absenceApi.reject(request.id, note: note);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã từ chối đơn xin vắng')),
        );
        _reload();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(absenceRequestErrorMessage(e)),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      _loadingIds.remove(request.id);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đơn xin vắng'),
        actions: [
          // Filter toggle
          TextButton.icon(
            onPressed: _toggleFilter,
            icon: Icon(
              _showPendingOnly
                  ? Icons.filter_alt
                  : Icons.filter_alt_off_outlined,
            ),
            label: Text(_showPendingOnly ? 'Chờ duyệt' : 'Tất cả'),
          ),
        ],
      ),
      body: FutureBuilder<List<AbsenceRequest>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return TeacherErrorView(
              error: snapshot.error!,
              onRetry: _reload,
            );
          }
          final requests = snapshot.data ?? [];
          if (requests.isEmpty) {
            return _buildEmptyState();
          }
          return RefreshIndicator(
            onRefresh: () async {
              _reload();
              try {
                await _future;
              } catch (_) {}
            },
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.section + AppSpacing.lg,
              ),
              itemCount: requests.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final request = requests[index];
                return AbsenceRequestCard(
                  request: request,
                  isLoading: _loadingIds.contains(request.id),
                  onApprove: () => _approve(request),
                  onReject: (note) => _reject(request, note),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return TeacherEmptyState(
      icon: _showPendingOnly
          ? Icons.check_circle_outline
          : Icons.inbox_outlined,
      title: _showPendingOnly
          ? 'Không có đơn chờ duyệt'
          : 'Chưa có đơn xin vắng',
      subtitle: _showPendingOnly
          ? 'Các đơn xin vắng mới sẽ hiện ở đây.'
          : 'Đơn xin vắng từ phụ huynh sẽ hiện ở đây.',
    );
  }
}
