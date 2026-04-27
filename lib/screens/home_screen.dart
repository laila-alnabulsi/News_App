import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../core/widgets/article_card.dart';
import '../core/widgets/news_search_bar.dart';
import '../models/article.dart';
import '../providers/news_provider.dart';
import '../screens/category_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> rotatingTexts = const [
    'BBC News',
    'Al Jazeera',
    'Sports Daily',
    'Tech Insider',
    'Breaking Headlines',
    'World Updates',
  ];

  final List<Map<String, String>> categories = const [
    {
      'key': 'sports',
      'label': 'Sports',
      'asset': 'assets/images/sports_emoji.png',
    },
    {
      'key': 'health',
      'label': 'Health',
      'asset': 'assets/images/health_emoji.png',
    },
    {
      'key': 'business',
      'label': 'Business',
      'asset': 'assets/images/business_emoji.png',
    },
    {
      'key': 'entertainment',
      'label': 'Entertainment',
      'asset': 'assets/images/entertainment_emoji.png',
    },
  ];

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  Timer? _rotTimer;
  Timer? _dotTimer;

  int currentIndex = 0;
  bool showDot = true;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<NewsProvider>().loadTopHeadlines();
    });

    _scrollController.addListener(_onScroll);

    _rotTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() {
        currentIndex = (currentIndex + 1) % rotatingTexts.length;
      });
    });

    _dotTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      if (!mounted) return;
      setState(() {
        showDot = !showDot;
      });
    });
  }

  void _onScroll() {
    final provider = context.read<NewsProvider>();

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      provider.loadTopHeadlines();
    }
  }

  @override
  void dispose() {
    _rotTimer?.cancel();
    _dotTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final newsProvider = context.watch<NewsProvider>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFEEEEEE),
      body: RefreshIndicator(
        onRefresh: newsProvider.refresh,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.transparent,
              pinned: true,
              floating: false,
              expandedHeight: 90,
              elevation: 0,
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                background: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                    child: NewsSearchBar(
                      controller: _searchController,
                      hintText: rotatingTexts[currentIndex],
                      onSubmitted: (value) {
                        context.read<NewsProvider>().search(value);
                      },
                      onSearchTap: () {
                        context.read<NewsProvider>().search(
                          _searchController.text,
                        );
                      },
                      onClearTap: () {
                        _searchController.clear();
                        context.read<NewsProvider>().clearSearch();
                      },
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _buildGradientHeader()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: SizedBox(
                  height: 56,
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/Group41.svg',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
            _buildNewsContent(newsProvider),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildNewsContent(NewsProvider provider) {
    if (provider.isLoading && provider.articles.isEmpty) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (provider.errorMessage != null && provider.articles.isEmpty) {
      return SliverFillRemaining(
        child: _ErrorView(
          message: provider.errorMessage!,
          onRetry: () => provider.loadTopHeadlines(refresh: true),
        ),
      );
    }

    if (provider.articles.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Text(
            provider.isSearching
                ? 'No results found for "${provider.query}"'
                : 'No news found',
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            if (index >= provider.articles.length) {
              return const Center(child: CircularProgressIndicator());
            }

            final Article article = provider.articles[index];
            return ArticleCard(article: article);
          },
          childCount:
              provider.articles.length + (provider.isLoadingMore ? 1 : 0),
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.68,
        ),
      ),
    );
  }

  Widget _buildGradientHeader() {
    return Container(
      width: double.infinity,
      height: 283,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF000000), Color(0xFF808080), Color(0xFFEEEEEE)],
          stops: [0.11, 0.55, 0.88],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 35),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedOpacity(
                opacity: showDot ? 1.0 : 0.15,
                duration: const Duration(milliseconds: 400),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Color(0xFF800301),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  rotatingTexts[currentIndex],
                  style: const TextStyle(color: Colors.white, fontSize: 24),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 38),
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final item = categories[index];

                return Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => CategoryDetailsScreen(
                                  categoryKey: item['key']!,
                                  categoryLabel: item['label']!,
                                ),
                          ),
                        );
                      },
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E5EA),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF800301),
                            width: 3.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Transform.scale(
                          scale: 2.5,
                          child: Image.asset(
                            item['asset']!,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item['label']!,
                      style: const TextStyle(color: Colors.black, fontSize: 15),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 60,
      color: Colors.black,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Icon(Icons.home, color: Colors.white, size: 26),
          Icon(Icons.play_arrow, color: Colors.white, size: 26),
          Icon(Icons.more_horiz, color: Colors.white, size: 26),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 60, color: Colors.red),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
