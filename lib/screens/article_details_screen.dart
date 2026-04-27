import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/article.dart';

class ArticleDetailsScreen extends StatelessWidget {
  final Article article;

  const ArticleDetailsScreen({super.key, required this.article});

  Future<void> _openInBrowser(BuildContext context) async {
    final uri = Uri.tryParse(article.url);

    if (uri == null || !uri.hasScheme) {
      _showSnackBar(context, 'Invalid article link');
      return;
    }

    final canOpen = await canLaunchUrl(uri);

    if (!canOpen) {
      _showSnackBar(context, 'Cannot open this article');
      return;
    }

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Published date unavailable';
    }

    try {
      final date = DateTime.parse(value);
      return DateFormat('MMM d, yyyy • h:mm a').format(date);
    } catch (_) {
      return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEEEEEE),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF800301)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share, color: Color(0xFF800301)),
            onPressed: () {
              _showSnackBar(context, 'Share will be added later');
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF800301)),
            onPressed: () {
              _showSnackBar(context, 'More options will be added later');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ArticleImageSection(
                    imageUrl: article.urlToImage,
                    publishedAt: _formatDate(article.publishedAt),
                  ),
                  _ArticleContent(article: article),
                ],
              ),
            ),
          ),
          _BottomActionBar(
            onOpenInBrowser: () => _openInBrowser(context),
            onFavoriteTap: () {
              _showSnackBar(context, 'Favorite will be added later');
            },
          ),
        ],
      ),
    );
  }
}

class _ArticleImageSection extends StatelessWidget {
  final String? imageUrl;
  final String publishedAt;

  const _ArticleImageSection({
    required this.imageUrl,
    required this.publishedAt,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Stack(
      children: [
        SizedBox(
          width: double.infinity,
          height: screenHeight * 0.42,
          child: _buildImage(),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            height: 48,
            width: double.infinity,
            color: Colors.black,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              publishedAt,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                fontFamily: 'serif',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImage() {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return Container(
        color: Colors.grey.shade300,
        child: const Center(
          child: Icon(Icons.image, size: 70, color: Colors.grey),
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl!,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(color: Colors.grey.shade300),
      errorWidget:
          (_, __, ___) => Container(
            color: Colors.grey.shade300,
            child: const Center(
              child: Icon(Icons.broken_image, size: 70, color: Colors.grey),
            ),
          ),
    );
  }
}

class _ArticleContent extends StatelessWidget {
  final Article article;

  const _ArticleContent({required this.article});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            article.title,
            style: const TextStyle(
              color: Color(0xFF800301),
              fontSize: 21,
              height: 1.25,
              fontWeight: FontWeight.w800,
              fontFamily: 'serif',
            ),
          ),
          const SizedBox(height: 10),
          Text(
            article.sourceName,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              fontFamily: 'serif',
            ),
          ),
          const SizedBox(height: 14),
          Text(
            article.description,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 19,
              height: 1.18,
              fontWeight: FontWeight.w700,
              fontFamily: 'serif',
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  final VoidCallback onOpenInBrowser;
  final VoidCallback onFavoriteTap;

  const _BottomActionBar({
    required this.onOpenInBrowser,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Container(
      width: double.infinity,
      height: 76 + bottomPadding,
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomPadding),
      color: Colors.black,
      child: Row(
        children: [
          IconButton(
            onPressed: onFavoriteTap,
            icon: const Icon(
              Icons.favorite_border,
              color: Colors.white,
              size: 38,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: onOpenInBrowser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                ),
                child: const Text(
                  'Open in browser',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'serif',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
