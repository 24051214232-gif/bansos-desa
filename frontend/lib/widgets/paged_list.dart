import 'package:flutter/material.dart';

import '../services/api_client.dart';
import 'common.dart';

/// Mengambil satu halaman data. Harus mengembalikan JSON paginasi Laravel
/// (`data`, `current_page`, `last_page`).
typedef PageFetcher = Future<Map<String, dynamic>> Function(int page);

/// Daftar dengan paginasi otomatis (infinite scroll) dan tarik-untuk-muat-ulang.
/// Panggil `key.currentState?.refresh()` untuk memuat ulang dari halaman pertama.
class PagedListView extends StatefulWidget {
  final PageFetcher fetcher;
  final Widget Function(BuildContext context, Map<String, dynamic> item)
      itemBuilder;
  final String emptyMessage;

  const PagedListView({
    super.key,
    required this.fetcher,
    required this.itemBuilder,
    this.emptyMessage = 'Belum ada data',
  });

  @override
  State<PagedListView> createState() => PagedListViewState();
}

class PagedListViewState extends State<PagedListView> {
  final List<Map<String, dynamic>> _items = [];
  final ScrollController _scroll = ScrollController();

  int _page = 0;
  int _lastPage = 1;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
        _loadMore();
      }
    });
    refresh();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> refresh() async {
    _items.clear();
    _page = 0;
    _lastPage = 1;
    _error = null;
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || _page >= _lastPage) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await widget.fetcher(_page + 1);
      final rows = (res['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map));
      _items.addAll(rows);
      _page = (res['current_page'] as num).toInt();
      _lastPage = (res['last_page'] as num).toInt();
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      if (_loading) return const LoadingView();
      if (_error != null) {
        return ErrorView(message: _error!, onRetry: refresh);
      }
      return RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: 320,
              child: EmptyView(message: widget.emptyMessage),
            ),
          ],
        ),
      );
    }

    final hasFooter = _loading || _error != null;

    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: _items.length + (hasFooter ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < _items.length) {
            return widget.itemBuilder(context, _items[index]);
          }
          if (_error != null) {
            return TextButton(
              onPressed: _loadMore,
              child: Text('$_error  (ketuk untuk mencoba lagi)'),
            );
          }
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }
}
