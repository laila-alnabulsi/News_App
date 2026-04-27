import 'package:flutter/foundation.dart';

import '../core/config/app_config.dart';
import '../models/article.dart';
import '../services/news_service.dart';

class NewsProvider extends ChangeNotifier {
  final NewsService _newsService;

  NewsProvider(this._newsService);

  final List<Article> _articles = [];

  List<Article> get articles => List.unmodifiable(_articles);

  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  String? errorMessage;

  int _currentPage = 1;
  String _query = '';

  bool get isSearching => _query.trim().isNotEmpty;
  String get query => _query;

  Future<void> loadTopHeadlines({bool refresh = false}) async {
    if (isLoading || isLoadingMore) return;

    if (refresh) {
      _currentPage = 1;
      hasMore = true;
      errorMessage = null;
      _articles.clear();
    }

    if (!hasMore) return;

    if (_currentPage == 1) {
      isLoading = true;
    } else {
      isLoadingMore = true;
    }

    notifyListeners();

    try {
      final newArticles =
          isSearching
              ? await _newsService.searchTopHeadlines(
                query: _query,
                page: _currentPage,
                pageSize: AppConfig.pageSize,
              )
              : await _newsService.getTopHeadlines(
                page: _currentPage,
                pageSize: AppConfig.pageSize,
              );

      _articles.addAll(newArticles);

      hasMore = newArticles.length == AppConfig.pageSize;

      if (newArticles.isNotEmpty) {
        _currentPage++;
      }

      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> search(String query) async {
    final cleanQuery = query.trim();

    if (cleanQuery.isEmpty) {
      await clearSearch();
      return;
    }

    _query = cleanQuery;
    await loadTopHeadlines(refresh: true);
  }

  Future<void> clearSearch() async {
    _query = '';
    await loadTopHeadlines(refresh: true);
  }

  Future<void> refresh() async {
    await loadTopHeadlines(refresh: true);
  }
}
