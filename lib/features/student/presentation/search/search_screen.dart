import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/search/search_bloc.dart';
import 'package:study/features/student/bloc/search/search_event.dart';
import 'package:study/features/student/bloc/search/search_state.dart';
import 'package:study/features/student/data/search/content_search_models.dart';
import 'package:study/features/student/data/search/content_search_repository.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';
import 'widgets/widgets.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final auth = context.read<AuthBloc>();
        final authState = auth.state;
        final userId = authState is AuthAuthenticated
            ? authState.user.id
            : null;
        return SearchBloc(
          diContainer<StudentRepository>(),
          userId: userId,
          contentSearch: diContainer<ContentSearchRepository>(),
        );
      },
      // Đổi tài khoản / đăng xuất → bloc nạp lại lịch sử đúng user
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (prev, curr) => _userIdOf(prev) != _userIdOf(curr),
        listener: (context, state) => context.read<SearchBloc>().add(
          SearchSessionChanged(_userIdOf(state)),
        ),
        child: const _SearchView(),
      ),
    );
  }
}

String? _userIdOf(AuthState state) =>
    state is AuthAuthenticated ? state.user.id : null;

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();
  Timer? _debounce;
  // Gõ liên tục chỉ gọi API sau khi ngừng 350ms
  static const _debounceDelay = Duration(milliseconds: 350);
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SearchBloc>().add(const SearchInitRequested());
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) {
        final previousId = previous is AuthAuthenticated
            ? previous.user.id
            : null;
        final currentId = current is AuthAuthenticated ? current.user.id : null;
        return previousId != currentId;
      },
      listener: (_, _) => _controller.clear(),
      child: Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(
          titleSpacing: 0,
          backgroundColor: cs.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              textInputAction: TextInputAction.search,
              // Backend giới hạn keyword 100 ký tự (400 ERR_VALIDATION)
              inputFormatters: [
                LengthLimitingTextInputFormatter(searchKeywordMaxLength),
              ],
              style: tt.bodyMedium?.copyWith(color: cs.onSurface),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: cs.surfaceContainerHighest,
                hintText: l10n.studentSearchHint,
                hintStyle: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                prefixIcon: Icon(
                  Icons.search,
                  color: cs.onSurfaceVariant,
                  size: AppIconSize.md,
                ),
                suffixIcon: BlocBuilder<SearchBloc, SearchState>(
                  builder: (context, state) {
                    if (_controller.text.isNotEmpty) {
                      return IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).deleteButtonTooltip,
                        icon: Icon(
                          Icons.close,
                          color: cs.onSurfaceVariant,
                          size: AppIconSize.md,
                        ),
                        onPressed: () {
                          _debounce?.cancel();
                          _controller.clear();
                          context.read<SearchBloc>().add(const SearchCleared());
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: AppRadius.borderFull,
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppRadius.borderFull,
                  borderSide: BorderSide(color: cs.primary, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
              ),
              onChanged: (value) {
                _debounce?.cancel();
                final bloc = context.read<SearchBloc>();
                _debounce = Timer(
                  _debounceDelay,
                  () => bloc.add(SearchQueryChanged(value)),
                );
              },
              onSubmitted: (value) {
                _debounce?.cancel();
                context.read<SearchBloc>()
                  ..add(SearchQueryChanged(value))
                  ..add(SearchQuerySubmitted(value));
              },
            ),
          ),
        ),
        body: BlocBuilder<SearchBloc, SearchState>(
          builder: (context, state) {
            if (state is SearchInitial) {
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<SearchBloc>().add(const SearchInitRequested());
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Recent Searches
                      if (state.recentSearches.isNotEmpty)
                        RecentSearches(
                          searches: state.recentSearches,
                          onTap: (query) {
                            _debounce?.cancel();
                            _controller.text = query;
                            context.read<SearchBloc>()
                              ..add(SearchQueryChanged(query))
                              ..add(SearchQuerySubmitted(query));
                          },
                          onClear: () {
                            context.read<SearchBloc>().add(
                              const SearchRecentCleared(),
                            );
                          },
                          onRemove: (query) {
                            context.read<SearchBloc>().add(
                              SearchRecentRemoved(query),
                            );
                          },
                        ),

                      if (state.failure != null)
                        _SearchFailureView(
                          failure: state.failure!,
                          onRetry: () => context.read<SearchBloc>().add(
                            const SearchInitRequested(),
                          ),
                        )
                      else
                        SearchRecommendationsSection(
                          items: state.recommendedCourses,
                          isLoading: state.isLoadingRecommendations,
                        ),
                    ],
                  ),
                ),
              );
            }

            if (state is SearchInProgress) {
              return const Center(
                child: CircularProgressIndicator(strokeWidth: 2.5),
              );
            }

            if (state is SearchFailure) {
              return _SearchFailureView(
                failure: state.failure,
                onRetry: () => context.read<SearchBloc>().add(
                  SearchQueryChanged(state.query),
                ),
              );
            }

            if (state is SearchEmpty) {
              return EmptyResult(query: state.query);
            }

            if (state is SearchSuccess) {
              return Column(
                children: [
                  FilterTabs(currentFilter: state.filter),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      0,
                    ),
                    child: Row(
                      children: [
                        Text(
                          l10n.studentSearchResultCount(state.resultCount),
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: _SearchResults(state: state)),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _SearchFailureView extends StatelessWidget {
  const _SearchFailureView({required this.failure, required this.onRetry});
  final Failure failure;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final message = switch (failure) {
      NetworkFailure f => networkFailureText(l10n, f),
      ServerFailure(code: 'ERR_VALIDATION') => l10n.studentSearchKeywordInvalid,
      UnauthorizedFailure() => l10n.studentSessionExpired,
      _ => l10n.errorUnknown,
    };
    return SingleChildScrollView(
      child: AppStateView(
        icon: failure is NetworkFailure
            ? Icons.wifi_off_rounded
            : Icons.error_outline_rounded,
        isError: true,
        title: message,
        actionLabel: l10n.tryAgainButton,
        onAction: onRetry,
      ),
    );
  }
}

/// List kết quả theo tab: rỗng/lỗi riêng từng loại, phân trang bài học/quiz.
class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.state});

  final SearchSuccess state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final bloc = context.read<SearchBloc>();
    final items = state.filteredResults;
    final section = state.currentSection;
    final failure = state.currentFailure;

    if (items.isEmpty) {
      if (section != null && section.isLoadingMore) {
        return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
      }
      if (failure != null) {
        return _SearchFailureView(
          failure: failure,
          onRetry: () => bloc.add(
            section != null
                ? SearchSectionRetried(state.filter)
                : SearchQueryChanged(state.query),
          ),
        );
      }
      return EmptyResult(query: state.query);
    }

    Widget tile(SearchResult result) => SearchResultItem(
      key: ValueKey('search-${result.type.name}-${result.id}'),
      result: result,
      onOpen: () => bloc.add(SearchQuerySubmitted(state.query)),
    );
    Widget rows(Iterable<SearchResult> list) =>
        AppRowGroup(surface: false, children: [for (final r in list) tile(r)]);

    Widget seeAll(SearchFilter filter, String label) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton(
          key: ValueKey('search-see-all-${filter.name}'),
          onPressed: () => bloc.add(SearchFilterChanged(filter)),
          child: Text(label),
        ),
      ),
    );

    return ListView(
      padding: const EdgeInsets.only(
        top: AppSpacing.xs,
        bottom: AppSpacing.xxl,
      ),
      children: [
        // Tab Tất cả: báo phần nào tải lỗi, thử lại cả lượt tìm
        if (state.filter == SearchFilter.all && state.hasPartialFailure)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.studentSearchPartialFailed,
                    style: tt.bodySmall?.copyWith(color: cs.error),
                  ),
                ),
                TextButton(
                  key: const ValueKey('search-partial-retry'),
                  onPressed: () => bloc.add(SearchQueryChanged(state.query)),
                  child: Text(l10n.tryAgainButton),
                ),
              ],
            ),
          ),
        if (state.filter == SearchFilter.all) ...[
          rows([...state.results, ...state.lessons.items]),
          // Tab Tất cả chỉ có trang đầu → lối sang tab đầy đủ
          if (state.lessons.hasMore)
            seeAll(
              SearchFilter.lesson,
              l10n.studentSearchSeeAllLessons(state.lessons.total),
            ),
          rows(state.quizzes.items),
          if (state.quizzes.hasMore)
            seeAll(
              SearchFilter.quiz,
              l10n.studentSearchSeeAllQuizzes(state.quizzes.total),
            ),
        ] else
          rows(items),
        if (section != null)
          if (section.isLoadingMore)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (section.loadMoreFailure case final f?)
            _SearchFailureView(
              failure: f,
              onRetry: () => bloc.add(SearchMoreRequested(state.filter)),
            )
          else if (section.hasMore)
            TextButton(
              key: const ValueKey('search-load-more'),
              onPressed: () => bloc.add(SearchMoreRequested(state.filter)),
              child: Text(l10n.studentSearchLoadMore),
            ),
      ],
    );
  }
}
