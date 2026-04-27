import 'package:flutter/foundation.dart';

import '../models/article.dart';
import '../services/news_service.dart';

class CategoryNewsProvider extends ChangeNotifier {
  final NewsService _newsService;
  final String category;

  CategoryNewsProvider({
    required NewsService newsService,
    required this.category,
  }) : _newsService = newsService;

  List<Article> articles = [];
  bool isLoading = false;
  String? errorMessage;
  String _query = '';

  bool get isSearching => _query.trim().isNotEmpty;
  String get query => _query;

  Future<void> loadNews() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      articles =
          isSearching
              ? await _newsService.searchTopHeadlines(
                query: _query,
                category: category,
              )
              : await _newsService.getTopHeadlines(category: category);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> search(String value) async {
    final cleanQuery = value.trim();

    if (cleanQuery.isEmpty) {
      await clearSearch();
      return;
    }

    _query = cleanQuery;
    await loadNews();
  }

  Future<void> clearSearch() async {
    _query = '';
    await loadNews();
  }

  Future<void> refresh() async {
    await loadNews();
  }
}
