import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';
import '../core/errors/app_exception.dart';
import '../models/article.dart';

class NewsService {
  final http.Client _client;

  NewsService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Article>> getTopHeadlines({
    String country = 'us',
    String? category,
    int page = 1,
    int? pageSize,
  }) async {
    final apiKey = AppConfig.apiKey;

    if (apiKey.isEmpty) {
      throw const AppException('Missing API key. Please check your .env file.');
    }

    final uri = Uri.parse('${AppConfig.baseUrl}/top-headlines').replace(
      queryParameters: {
        'country': country,
        'page': page.toString(),
        'pageSize': (pageSize ?? AppConfig.pageSize).toString(),
        if (category != null && category.trim().isNotEmpty)
          'category': category.trim().toLowerCase(),
        'apiKey': apiKey,
      },
    );

    try {
      final response = await _client.get(uri);
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode != 200 || decoded['status'] == 'error') {
        throw AppException(
          decoded['message']?.toString() ?? 'Failed to load news.',
        );
      }

      final articlesJson = decoded['articles'] as List? ?? [];

      return articlesJson
          .whereType<Map<String, dynamic>>()
          .map(Article.fromJson)
          .where((article) => article.url.isNotEmpty)
          .toList();
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException('Something went wrong while loading news.');
    }
  }

  Future<List<Article>> searchTopHeadlines({
    required String query,
    String country = 'us',
    String? category,
    int page = 1,
    int? pageSize,
  }) async {
    final apiKey = AppConfig.apiKey;

    if (apiKey.isEmpty) {
      throw const AppException('Missing API key. Please check your .env file.');
    }

    final uri = Uri.parse('${AppConfig.baseUrl}/top-headlines').replace(
      queryParameters: {
        'country': country,
        'q': query.trim(),
        'page': page.toString(),
        'pageSize': (pageSize ?? AppConfig.pageSize).toString(),
        if (category != null && category.trim().isNotEmpty)
          'category': category.trim().toLowerCase(),
        'apiKey': apiKey,
      },
    );

    try {
      final response = await _client.get(uri);

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode != 200 || decoded['status'] == 'error') {
        throw AppException(
          decoded['message']?.toString() ?? 'Failed to search news.',
        );
      }

      final articlesJson = decoded['articles'] as List? ?? [];

      return articlesJson
          .whereType<Map<String, dynamic>>()
          .map((json) => Article.fromJson(json))
          .where((article) => article.url.isNotEmpty)
          .toList();
    } on AppException {
      rethrow;
    } catch (e) {
      throw const AppException('Something went wrong while searching news.');
    }
  }
}
