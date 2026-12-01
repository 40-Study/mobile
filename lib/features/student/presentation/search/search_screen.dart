import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/search/search_bloc.dart';
import 'package:study/features/student/bloc/search/search_event.dart';
import 'package:study/features/student/bloc/search/search_state.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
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
        return SearchBloc(diContainer<StudentRepository>(), userId: userId);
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
          title: Container(
            height: 44,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              textInputAction: TextInputAction.search,
              style: tt.bodyMedium?.copyWith(color: cs.slate900),
              decoration: InputDecoration(
                hintText: l10n.studentSearchHint,
                hintStyle: tt.bodyMedium?.copyWith(color: cs.slate400),
                prefixIcon: Icon(Icons.search, color: cs.slate400, size: 20),
                suffixIcon: BlocBuilder<SearchBloc, SearchState>(
                  builder: (context, state) {
                    if (_controller.text.isNotEmpty) {
                      return IconButton(
                        icon: Icon(Icons.close, color: cs.slate400, size: 20),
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
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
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
                  padding: const EdgeInsets.only(bottom: 40),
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

                      const SizedBox(height: 6),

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
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Text(
                          l10n.studentSearchResultCount(
                            state.filteredResults.length,
                          ),
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPadding,
                        AppSpacing.sm,
                        AppSpacing.screenPadding,
                        32,
                      ),
                      itemCount: state.filteredResults.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: SearchResultItem(
                          result: state.filteredResults[index],
                          onOpen: () => context.read<SearchBloc>().add(
                            SearchQuerySubmitted(state.query),
                          ),
                        ),
                      ),
                    ),
                  ),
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
      UnauthorizedFailure() => l10n.studentSessionExpired,
      _ => l10n.errorUnknown,
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            TextButton(onPressed: onRetry, child: Text(l10n.tryAgainButton)),
          ],
        ),
      ),
    );
  }
}
