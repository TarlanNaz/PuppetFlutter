import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:puppet/common/navigation/app_router.dart';
import 'package:puppet/common/widgets/load_error_view.dart';
import 'package:puppet/features/module/presentation/bloc/list/module_list_cubit.dart';
import 'package:puppet/features/module/presentation/bloc/list/module_list_state.dart';
import 'package:puppet/features/module/presentation/view/widgets/cache_banner.dart';
import 'package:puppet/features/module/presentation/view/widgets/module_card.dart';
import 'package:puppet/features/module/presentation/view/widgets/search_field.dart';
import 'package:puppet/l10n/app_localizations.dart';

class ModuleListScreen extends StatelessWidget {
  const ModuleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ModuleListCubit>();
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: SearchField(
                  initialQuery: cubit.state.query,
                  onChanged: cubit.search,
                ),
              ),
              IconButton(
                tooltip: l10n.favoritesTitle,
                icon: const Icon(Icons.star),
                onPressed: () => AppRoutes.open(context, AppRoutes.favorites),
              ),
            ],
          ),
        ),
        Expanded(
          child: BlocBuilder<ModuleListCubit, ModuleListState>(
            builder: (context, state) => switch (state) {
              ModuleListLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              ModuleListFailure(:final error) => Center(
                child: LoadErrorView(error: error, onRetry: cubit.retry),
              ),
              ModuleListLoaded() => Column(
                children: [
                  if (state.fromCache)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: CacheBanner(),
                    ),
                  Expanded(
                    child: state.items.isEmpty
                        ? Center(child: Text(l10n.nothingFound))
                        : _ModuleList(state: state),
                  ),
                ],
              ),
            },
          ),
        ),
      ],
    );
  }
}

// Список с подгрузкой страниц. ScrollController показывает, что список
// докручен почти до конца.
class _ModuleList extends StatefulWidget {
  const _ModuleList({required this.state});

  final ModuleListLoaded state;

  @override
  State<_ModuleList> createState() => _ModuleListState();
}

class _ModuleListState extends State<_ModuleList> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_controller.position.extentAfter < 300) {
      context.read<ModuleListCubit>().loadMore();
    }
  }

  // Если страница целиком поместилась в окно, прокрутки нет и _onScroll
  // не сработает. Тогда после отрисовки сами просим следующую страницу.
  // После ошибки не просим: иначе запросы пойдут по кругу, пока нет сети.
  void _fillViewport() {
    if (!mounted || !_controller.hasClients) return;
    final state = widget.state;
    if (state.loadMoreError != null) return;
    if (_controller.position.maxScrollExtent <= 0) {
      context.read<ModuleListCubit>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    WidgetsBinding.instance.addPostFrameCallback((_) => _fillViewport());
    final showFooter = state.isLoadingMore || state.loadMoreError != null;
    return ListView.separated(
      controller: _controller,
      padding: const EdgeInsets.all(16),
      itemCount: state.items.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => index < state.items.length
          ? ModuleCard(module: state.items[index])
          : _Footer(state: state),
    );
  }
}

// Под списком: индикатор догрузки или ошибка с «Повторить».
class _Footer extends StatelessWidget {
  const _Footer({required this.state});

  final ModuleListLoaded state;

  @override
  Widget build(BuildContext context) {
    final error = state.loadMoreError;
    return Center(
      child: error == null
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            )
          : LoadErrorView(
              error: error,
              onRetry: context.read<ModuleListCubit>().loadMore,
            ),
    );
  }
}
