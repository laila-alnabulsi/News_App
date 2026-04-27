import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/widgets/article_card.dart';
import '../core/widgets/news_search_bar.dart';
import '../providers/category_news_provider.dart';
import '../services/news_service.dart';

class CategoryDetailsScreen extends StatefulWidget {
  final String categoryKey;
  final String categoryLabel;

  const CategoryDetailsScreen({
    super.key,
    required this.categoryKey,
    required this.categoryLabel,
  });

  @override
  State<CategoryDetailsScreen> createState() => _CategoryDetailsScreenState();
}

class _CategoryDetailsScreenState extends State<CategoryDetailsScreen> {
  final List<String> rotatingTexts = const [
    'BBC News',
    'Al Jazeera',
    'Sports Daily',
    'Tech Insider',
    'Breaking Headlines',
    'World Updates',
  ];

  final TextEditingController _searchController = TextEditingController();

  Timer? _rotTimer;
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();

    _rotTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() {
        currentIndex = (currentIndex + 1) % rotatingTexts.length;
      });
    });
  }

  @override
  void dispose() {
    _rotTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CategoryNewsProvider>(
      create:
          (_) => CategoryNewsProvider(
            newsService: NewsService(),
            category: widget.categoryKey,
          )..loadNews(),
      child: Scaffold(
        backgroundColor: const Color(0xFFEEEEEE),
        appBar: AppBar(
          backgroundColor: const Color(0xFFEEEEEE),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: Consumer<CategoryNewsProvider>(
            builder: (context, provider, _) {
              return NewsSearchBar(
                controller: _searchController,
                hintText: rotatingTexts[currentIndex],
                showFavoriteIcon: false,
                onSubmitted: provider.search,
                onSearchTap: () {
                  provider.search(_searchController.text);
                },
                onClearTap: () {
                  _searchController.clear();
                  provider.clearSearch();
                },
              );
            },
          ),
          centerTitle: false,
        ),
        body: Consumer<CategoryNewsProvider>(
          builder: (context, provider, _) {
            return RefreshIndicator(
              onRefresh: provider.refresh,
              child: _buildBody(provider),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(CategoryNewsProvider provider) {
    if (provider.isLoading && provider.articles.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && provider.articles.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 180),
          Icon(Icons.error, size: 60, color: Colors.red.shade700),
          const SizedBox(height: 12),
          Text(provider.errorMessage!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Center(
            child: ElevatedButton(
              onPressed: provider.loadNews,
              child: const Text('Retry'),
            ),
          ),
        ],
      );
    }

    if (provider.articles.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 200),
          Center(
            child: Text(
              provider.isSearching
                  ? 'No results found for "${provider.query}"'
                  : 'No news found in ${widget.categoryLabel}',
            ),
          ),
        ],
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.68,
      ),
      itemCount: provider.articles.length,
      itemBuilder: (context, index) {
        final article = provider.articles[index];

        return ArticleCard(
          article: article,
          publishedDateText: _formatDate(article.publishedAt),
        );
      },
    );
  }

  String? _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;

    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMM d, h:mm a').format(date);
    } catch (_) {
      return null;
    }
  }
}
