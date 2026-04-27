import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/news_service.dart';

final newsServiceProvider = Provider<NewsService>((ref) {
  return NewsService();
});
