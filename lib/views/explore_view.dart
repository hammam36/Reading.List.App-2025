import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExploreView extends StatefulWidget {
  ExploreView({super.key});

  final List<Map<String, dynamic>> topRecommendations = [
    {
      'title': 'Goat Life',
      'author': 'Lionel Messi',
      'description': 'Panduan praktis untuk membangun kebiasaan baik dan menghilangkan kebiasaan buruk dengan perubahan kecil yang memberikan hasil luar biasa.',
      'rating': 4.8,
      'reviews': 15234,
      'imageUrl': 'assets/images/1.png',
      'color': const Color(0xFF8B4513),
    },
    {
      'title': 'The End of Debate',
      'author': 'Lionel Messi',
      'description': 'Kumpulan cerita pendek tentang bagaimana orang berpikir tentang uang dan mengajarkan cara membuat keputusan finansial yang lebih baik.',
      'rating': 4.7,
      'reviews': 12890,
      'imageUrl': 'assets/images/2.png',
      'color': const Color(0xFF2F4F4F),
    },
    {
      'title': 'Impossible Way',
      'author': 'Lionel Messi',
      'description': 'Sejarah singkat umat manusia dari zaman batu hingga era modern, mengeksplorasi bagaimana Homo sapiens menjadi spesies dominan.',
      'rating': 4.6,
      'reviews': 23456,
      'imageUrl': 'assets/images/3.png',
      'color': const Color(0xFF556B2F),
    },
    {
      'title': 'No One Can Stop Me',
      'author': 'Cristiano Ronaldo',
      'description': 'Aturan untuk fokus sukses di dunia yang penuh distraksi, mengajarkan bagaimana mengembangkan kemampuan bekerja secara mendalam.',
      'rating': 4.5,
      'reviews': 9876,
      'imageUrl': 'assets/images/5.jpeg',
      'color': const Color(0xFFCC7722),
    },
  ];

  final List<Map<String, dynamic>> popularBooks = [
    {
      'title': 'UCL Champion',
      'author': 'Napoleon Hill',
      'description': 'Filosofi klasik tentang kesuksesan pribadi dan finansial berdasarkan wawancara dengan orang-orang sukses.',
      'rating': 4.4,
      'reviews': 8765,
      'imageUrl': 'assets/images/1.png',
      'color': const Color(0xFF4B0082),
    },
    {
      'title': 'The Best of Lionel Messi',
      'author': 'Eric Ries',
      'description': 'Pendekatan baru untuk membangun dan meluncurkan startup dengan cepat dan efisien melalui iterasi dan pembelajaran.',
      'rating': 4.3,
      'reviews': 7654,
      'imageUrl': 'assets/images/2.png',
      'color': const Color(0xFFDC143C),
    },
    {
      'title': "8 Baloon di'or",
      'author': 'Tara Westover',
      'description': 'Memoar yang menginspirasi tentang seorang wanita yang tumbuh di keluarga survivalis dan perjalanannya menuju pendidikan.',
      'rating': 4.6,
      'reviews': 11234,
      'imageUrl': 'assets/images/3.png',
      'color': const Color(0xFF8B4513),
    },
    {
      'title': 'Hattrick Revenge',
      'author': 'Stephen Covey',
      'description': 'Tujuh kebiasaan orang yang sangat efektif untuk mencapai kesuksesan pribadi dan profesional.',
      'rating': 4.5,
      'reviews': 14567,
      'imageUrl': 'assets/images/5.jpeg',
      'color': const Color(0xFF2F4F4F),
    },
  ];

  @override
  State<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<ExploreView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<Map<String, dynamic>> _filteredTopRecommendations = [];
  List<Map<String, dynamic>> _filteredPopularBooks = [];

  @override
  void initState() {
    super.initState();
    _filteredTopRecommendations = widget.topRecommendations;
    _filteredPopularBooks = widget.popularBooks;
    _searchController.addListener(_filterLists);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterLists);
    _searchController.dispose();
    super.dispose();
  }

  void _filterLists() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
      if (_searchQuery.isEmpty) {
        _filteredTopRecommendations = widget.topRecommendations;
        _filteredPopularBooks = widget.popularBooks;
      } else {
        _filteredTopRecommendations = widget.topRecommendations
            .where((book) =>
                book['title'].toLowerCase().contains(_searchQuery) ||
                book['author'].toLowerCase().contains(_searchQuery))
            .toList();
        _filteredPopularBooks = widget.popularBooks
            .where((book) =>
                book['title'].toLowerCase().contains(_searchQuery) ||
                book['author'].toLowerCase().contains(_searchQuery))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final bool noResults = _filteredTopRecommendations.isEmpty &&
        _filteredPopularBooks.isEmpty &&
        _searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.onSurface),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Explore Books',
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline, color: colors.primary),
            onPressed: () {
              Get.snackbar(
                'Tentang Halaman Explore',
                'Data di halaman ini adalah data dummy (contoh).',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: colors.surface,
                colorText: colors.onSurface,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Container(
                  height: 45,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: TextStyle(color: colors.onSurface.withOpacity(0.7), fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search by title or author...',
                      hintStyle: TextStyle(color: colors.onSurface.withOpacity(0.38), fontSize: 14),
                      prefixIcon: Icon(Icons.search, color: colors.onSurface.withOpacity(0.38), size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: colors.onSurface.withOpacity(0.38), size: 20),
                              onPressed: _searchController.clear,
                            )
                          : const SizedBox.shrink(),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              if (noResults)
                _buildEmptySearchState(colors)
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_filteredTopRecommendations.isNotEmpty) ...[
                      Text(
                        '🌟 Top Recomendations',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _searchQuery.isEmpty
                            ? "Editor's choice of the best books"
                            : "Hasil pencarian di Top Recommendations",
                        style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurface.withOpacity(0.54)),
                      ),
                      const SizedBox(height: 16),
                      ..._filteredTopRecommendations.map((book) => _buildBookCard(book, true, context)),
                      const SizedBox(height: 32),
                    ],
                    if (_filteredPopularBooks.isNotEmpty) ...[
                      Text(
                        '🔥 Popular This Week',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _searchQuery.isEmpty
                            ? 'The most widely read book'
                            : "Hasil pencarian di Popular This Week",
                        style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurface.withOpacity(0.54)),
                      ),
                      const SizedBox(height: 16),
                      ..._filteredPopularBooks.map((book) => _buildBookCard(book, false, context)),
                      const SizedBox(height: 24),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptySearchState(ColorScheme colors) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Icon(Icons.search_off, color: colors.onSurface.withOpacity(0.20), size: 64),
            const SizedBox(height: 16),
            Text(
              'No results found for "$_searchQuery"',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Try another keyword for the title or author',
              style: TextStyle(color: colors.onSurface.withOpacity(0.54), fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookCard(Map<String, dynamic> book, bool isTopRecommendation, BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: isTopRecommendation ? Border.all(color: colors.primary, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withOpacity(0.12),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Book Cover
          Container(
            width: 80,
            height: 120,
            decoration: BoxDecoration(
              color: (book['color'] as Color).withOpacity(0.85),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: colors.shadow.withOpacity(0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: (book['imageUrl'] != null && book['imageUrl'].toString().isNotEmpty)
                  ? Image.asset(
                      book['imageUrl'],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildFallbackCover(book['title'], theme.textTheme, colors);
                      },
                    )
                  : _buildFallbackCover(book['title'], theme.textTheme, colors),
            ),
          ),
          const SizedBox(width: 16),
          // Book Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isTopRecommendation)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'TOP PICK',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (isTopRecommendation) const SizedBox(height: 8),
                Text(
                  book['title'],
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'oleh ${book['author']}',
                  style: theme.textTheme.bodySmall?.copyWith(color: colors.primary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.star, color: colors.secondary, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      book['rating'].toString(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${book['reviews']} reviews)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurface.withOpacity(0.54),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  book['description'],
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurface.withOpacity(0.7),
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    Get.toNamed('/add', arguments: {
                      'title': book['title'],
                      'author': book['author'],
                      'description': book['description'],
                    });
                  },
                  icon: Icon(Icons.add, size: 18, color: colors.onPrimary),
                  label: Text('Add to Reading List', style: TextStyle(color: colors.onPrimary)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackCover(String title, TextTheme theme, ColorScheme colors) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          title,
          style: theme.bodySmall?.copyWith(
            color: colors.onPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
          textAlign: TextAlign.center,
          maxLines: 5,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
