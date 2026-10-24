import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../products_routes.dart';
import 'products_feed.dart';
import 'products_filter.dart';
import 'products_list_view_model.dart';
import 'widgets/category_chips.dart';
import 'widgets/product_search_field.dart';
import 'widgets/product_tile.dart';

class ProductsListScreen extends ConsumerStatefulWidget {
  const ProductsListScreen({super.key});

  @override
  ConsumerState<ProductsListScreen> createState() => _ProductsListScreenState();
}

class _ProductsListScreenState extends ConsumerState<ProductsListScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    // After a failed page we wait for the user to tap retry, instead of
    // firing a new request on every scroll event.
    if (ref.read(productsListViewModelProvider).value?.loadMoreError != null) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      ref.read(productsListViewModelProvider.notifier).loadMore();
    }
  }

  Future<void> _refresh() async {
    try {
      // `ref.refresh(...future)` re-runs build() and waits for it, which is
      // exactly what RefreshIndicator wants. Old data stays on screen meanwhile.
      await ref.refresh(productsListViewModelProvider.future);
    } catch (_) {
      // Already rendered by the error state; nothing else to do here.
    }
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(productsListViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: ProductSearchField(),
          ),
          const CategoryChips(),
          const SizedBox(height: 4),
          Expanded(
            // `.when` maps AsyncValue to UI. While a filter change reloads the
            // list we show the spinner; on pull-to-refresh we keep old items.
            child: feed.when(
              loading: () => const LoadingView(),
              error: (error, stack) => ErrorView(
                error: error,
                onRetry: () => ref.invalidate(productsListViewModelProvider),
              ),
              data: (data) => RefreshIndicator(
                onRefresh: _refresh,
                child: data.isEmpty ? const _EmptyResults() : _buildList(data),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(ProductsFeed data) {
    final showFooter = data.hasMore || data.loadMoreError != null;
    return ListView.separated(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: data.items.length + (showFooter ? 1 : 0),
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index == data.items.length) return _LoadMoreFooter(feed: data);
        final product = data.items[index];
        return ProductTile(
          product: product,
          onTap: () => context.go(ProductsRoutes.detail(product.id)),
        );
      },
    );
  }
}

class _LoadMoreFooter extends ConsumerWidget {
  const _LoadMoreFooter({required this.feed});

  final ProductsFeed feed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = feed.loadMoreError;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: error != null
            ? TextButton.icon(
                onPressed: () => ref.read(productsListViewModelProvider.notifier).loadMore(),
                icon: const Icon(Icons.refresh_rounded),
                label: Text('${ErrorView.messageOf(error)} Tap to retry.'),
              )
            : const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
      ),
    );
  }
}

class _EmptyResults extends ConsumerWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(productsFilterProvider);
    final text = filter.isSearching
        ? 'Nothing matches "${filter.query}".'
        : 'No products in this category yet.';

    // A ListView (not a Column) so pull-to-refresh still works when empty.
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 120),
        Icon(Icons.inventory_2_outlined, size: 56, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 16),
        Text(text, textAlign: TextAlign.center),
      ],
    );
  }
}
