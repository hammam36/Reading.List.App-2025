// lib/views/home_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reading_controller.dart';

class HomeView extends StatelessWidget {
  HomeView({super.key});

  final controller = Get.put(ReadingController());

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1000;

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: isMobile ? _buildMobileAppBar(context, colors) : null,
      body: SafeArea(
        child: isMobile
            ? _buildMobileLayout(context, colors)
            : Row(
                children: [
                  if (!isTablet) _buildLeftNav(context, colors),
                  Expanded(
                    child: Column(
                      children: [
                        _buildTopBar(context, colors),
                        Expanded(child: _buildMainContent(context, colors)),
                      ],
                    ),
                  ),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed('/add'),
        backgroundColor: colors.primary,
        icon: Icon(Icons.add, color: colors.onPrimary),
        label: Text(
          'Add Book',
          style: TextStyle(
            color: colors.onPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      bottomNavigationBar: isMobile ? _buildBottomNav(context, colors) : null,
    );
  }

  PreferredSizeWidget _buildMobileAppBar(BuildContext context, ColorScheme colors) {
    return AppBar(
      backgroundColor: colors.surface,
      elevation: 0,
      title: Text(
        'Reading List App',
        style: TextStyle(
          color: colors.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.filter_list, color: colors.primary),
          onPressed: _showFilterSheet,
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBottomNav(BuildContext context, ColorScheme colors) {
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _bottomNavItem(context, colors, Icons.home, 'Home', true, () {}),
              _bottomNavItem(
                context,
                colors,
                Icons.bookmark_border,
                'already read',
                false,
                () {
                  Get.toNamed('/read-books');
                },
              ),
              _bottomNavItem(
                context,
                colors,
                Icons.explore_outlined,
                'Explore',
                false,
                () {
                  Get.toNamed('/explore');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomNavItem(BuildContext context, ColorScheme colors, IconData icon, String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: active ? colors.primary : colors.onSurface.withOpacity(0.6), size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: active ? colors.primary : colors.onSurface.withOpacity(0.6),
              fontSize: 11,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, ColorScheme colors) {
    return CustomScrollView(
      slivers: [
        _buildSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Last Reading', colors),
              const SizedBox(height: 12),
              Obx(() {
                final books = controller.filteredList.where((b) => !b.isRead).take(6).toList();
                if (books.isEmpty) {
                  return _emptyState(context, colors, 'There are no unfinished readings', 'Add the first reading to begin');
                }
                return SizedBox(height: 180, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: books.length, itemBuilder: (ctx, i) => _mobileBookCard(context, colors, books[i], i)));
              }),
            ],
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
        _buildSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Tags', colors),
              const SizedBox(height: 12),
              Obx(() {
                final tags = controller.availableTags;
                if (tags.isEmpty) {
                  return _emptyState(context, colors, 'No categories', 'Create tags to organize your books');
                }
                return Column(children: tags.take(6).map((tag) => Padding(padding: const EdgeInsets.only(bottom: 12), child: _mobileSubjectCard(context, colors, tag))).toList());
              }),
            ],
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
        _buildSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _sectionTitle('All Books', colors),
                TextButton(onPressed: () => Get.toNamed('/all-books'), child: Text('View All', style: TextStyle(color: colors.primary, fontSize: 13))),
              ]),
              const SizedBox(height: 12),
              Obx(() {
                final books = controller.filteredList.take(6).toList();
                if (books.isEmpty) {
                  return _emptyState(context, colors, 'No books yet', 'Start building your reading list');
                }
                return SizedBox(height: 180, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: books.length, itemBuilder: (ctx, i) => _mobileBookCard(context, colors, books[i], i)));
              }),
            ],
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 100), child: _buildMobileStats(context, colors))),
      ],
    );
  }

  Widget _buildSection({required Widget child}) => SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: child));

  Widget _sectionTitle(String title, ColorScheme colors) => Text(title, style: TextStyle(color: colors.onSurface, fontSize: 20, fontWeight: FontWeight.bold));

  Widget _buildLeftNav(BuildContext context, ColorScheme colors) {
    return Container(
      width: 70,
      color: colors.surface,
      child: Column(
        children: [
          const SizedBox(height: 20),
          Icon(Icons.local_library, color: colors.onSurface.withOpacity(0.7), size: 30),
          const SizedBox(height: 40),
          _navIcon(context, colors, Icons.home, true, () {}),
          _navIcon(context, colors, Icons.bookmark_border, false, () => Get.toNamed('/read-books')),
          _navIcon(context, colors, Icons.explore_outlined, false, () => Get.toNamed('/explore')),
          const Spacer(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _navIcon(BuildContext context, ColorScheme colors, IconData icon, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: active ? colors.surfaceContainerHighest : Colors.transparent, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: active ? colors.primary : colors.onSurface.withOpacity(0.6), size: 22),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, ColorScheme colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Text('Library', style: TextStyle(color: colors.onSurface, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(width: 24),
          Text('Books', style: TextStyle(color: colors.onSurface.withOpacity(0.54), fontSize: 16)),
          const Spacer(),
          CircleAvatar(radius: 16, backgroundColor: colors.primary, child: Text('U', style: TextStyle(color: colors.onPrimary, fontWeight: FontWeight.bold, fontSize: 14))),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, ColorScheme colors) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPreviousReading(context, colors),
            const SizedBox(height: 32),
            _buildSubjects(context, colors),
            const SizedBox(height: 32),
            _buildNewBooks(context, colors),
            const SizedBox(height: 32),
            _buildStats(context, colors),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviousReading(BuildContext context, ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Previous Reading', style: TextStyle(color: colors.onSurface, fontSize: 22, fontWeight: FontWeight.bold)), Row(children: [TextButton(onPressed: () => Get.toNamed('/all-books'), child: Text('View all', style: TextStyle(color: colors.primary))), const SizedBox(width: 8), TextButton.icon(onPressed: _showFilterSheet, icon: Icon(Icons.filter_list, color: colors.primary, size: 18), label: Text('Filter', style: TextStyle(color: colors.primary)))])]),
        const SizedBox(height: 16),
        Obx(() {
          final books = controller.filteredList.where((b) => !b.isRead).take(6).toList();
          if (books.isEmpty) {
            return _emptyState(context, colors, 'No reading has been completed yet', 'Add the first reading to begin');
          }
          return SizedBox(height: 200, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: books.length, itemBuilder: (ctx, i) => _bookCard(context, colors, books[i], i)));
        }),
      ],
    );
  }

  Widget _bookCard(BuildContext context, ColorScheme colors, item, int index) {
    final colorList = [
      colors.primary.withOpacity(0.45),
      colors.secondary.withOpacity(0.55),
      colors.surface.withOpacity(0.5),
      colors.primaryContainer.withOpacity(0.75),
      colors.secondaryContainer.withOpacity(0.55),
      colors.error.withOpacity(0.45),
    ];

    return GestureDetector(
      onTap: () => Get.toNamed('/edit', arguments: item),
      child: Container(
        width: 130,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: colorList[index % colorList.length],
                borderRadius: BorderRadius.circular(8),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 3))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                    ? Image.network(item.imageUrl!, fit: BoxFit.cover, width: double.infinity, height: double.infinity, errorBuilder: (context, error, stackTrace) {
                        return Center(child: Padding(padding: const EdgeInsets.all(12), child: Text(item.title, style: TextStyle(color: colors.onPrimary, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 4, overflow: TextOverflow.ellipsis)));
                      })
                    : Center(child: Padding(padding: const EdgeInsets.all(12), child: Text(item.title, style: TextStyle(color: colors.onPrimary, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 4, overflow: TextOverflow.ellipsis))),
              ),
            ),
            const SizedBox(height: 6),
            Text(item.title, style: TextStyle(color: colors.onSurface, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(item.timeAgo(), style: TextStyle(color: colors.onSurface.withOpacity(0.54), fontSize: 9)),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjects(BuildContext context, ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Subjects section', style: TextStyle(color: colors.onSurface, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Obx(() {
          final tags = controller.availableTags;
          if (tags.isEmpty) {
            return _emptyState(context, colors, 'No categories yet', 'Create tags to organize your reading');
          }
          return Wrap(spacing: 12, runSpacing: 12, children: tags.take(6).map((tag) => _subjectCard(context, colors, tag)).toList());
        }),
      ],
    );
  }

  Widget _subjectCard(BuildContext context, ColorScheme colors, String tag) {
    final count = controller.list.where((b) => b.tags.contains(tag)).length;
    final isSpecial = count > 20;

    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: isSpecial ? colors.primary : colors.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(_getTagIcon(tag), color: isSpecial ? colors.onPrimary : colors.onSurface.withOpacity(0.7), size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tag, style: TextStyle(color: isSpecial ? colors.onPrimary : colors.primary, fontSize: 14, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('$count', style: TextStyle(color: isSpecial ? colors.onPrimary : colors.onSurface, fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Books available', style: TextStyle(color: isSpecial ? colors.onPrimary.withOpacity(0.7) : colors.onSurface.withOpacity(0.6), fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getTagIcon(String tag) {
    final lower = tag.toLowerCase();
    if (lower.contains('science')) return Icons.science;
    if (lower.contains('art')) return Icons.palette;
    if (lower.contains('business')) return Icons.business_center;
    if (lower.contains('design')) return Icons.design_services;
    if (lower.contains('cook')) return Icons.restaurant;
    return Icons.book;
  }

  Widget _buildNewBooks(BuildContext context, ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('New books', style: TextStyle(color: colors.onSurface, fontSize: 22, fontWeight: FontWeight.bold)),
            TextButton(onPressed: () => Get.toNamed('/all-books'), child: Text('Show all', style: TextStyle(color: colors.primary))),
          ],
        ),
        const SizedBox(height: 16),
        Obx(() {
          final books = controller.filteredList.take(6).toList();
          if (books.isEmpty) {
            return _emptyState(context, colors, 'No books yet', 'Start building your reading list');
          }
          return SizedBox(height: 200, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: books.length, itemBuilder: (ctx, i) => _bookCard(context, colors, books[i], i)));
        }),
      ],
    );
  }

  Widget _buildStats(BuildContext context, ColorScheme colors) {
    return Obx(() {
      final total = controller.list.length;
      final read = controller.list.where((b) => b.isRead).length;
      final unread = total - read;

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Statistics', style: TextStyle(color: colors.onSurface, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _statItem(context, colors, 'Total', total.toString()),
              Container(width: 1, height: 40, color: colors.onSurface.withOpacity(0.2)),
              _statItem(context, colors, 'Read', read.toString()),
              Container(width: 1, height: 40, color: colors.onSurface.withOpacity(0.2)),
              _statItem(context, colors, 'Unread', unread.toString()),
            ]),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: ElevatedButton.icon(onPressed: () => Get.toNamed('/add'), icon: Icon(Icons.add, size: 18, color: colors.onPrimary), label: Text('Add Book', style: TextStyle(color: colors.onPrimary)), style: ElevatedButton.styleFrom(backgroundColor: colors.primary, foregroundColor: colors.onPrimary, padding: const EdgeInsets.symmetric(vertical: 12)))),
              const SizedBox(width: 12),
              Expanded(child: OutlinedButton.icon(onPressed: () => Get.toNamed('/tags'), icon: Icon(Icons.label_outline, size: 18, color: colors.primary), label: Text('Tags', style: TextStyle(color: colors.primary)), style: OutlinedButton.styleFrom(foregroundColor: colors.primary, side: BorderSide(color: colors.primary), padding: const EdgeInsets.symmetric(vertical: 12)))),
            ]),
          ],
        ),
      );
    });
  }

  Widget _statItem(BuildContext context, ColorScheme colors, String label, String value) {
    return Column(children: [Text(value, style: TextStyle(color: colors.primary, fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text(label, style: TextStyle(color: colors.onSurface.withOpacity(0.7), fontSize: 12))]);
  }

  Widget _emptyState(BuildContext context, ColorScheme colors, String title, String subtitle) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12)),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.menu_book, color: colors.onSurface.withOpacity(0.38), size: 40),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(color: colors.onSurface, fontSize: 16)),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: colors.onSurface.withOpacity(0.54), fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet() {
    Get.bottomSheet(Builder(builder: (context) {
      final colors = Theme.of(context).colorScheme;
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: colors.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sort & Filter', style: TextStyle(color: colors.onSurface, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Text('Sort Order', style: TextStyle(color: colors.onSurface.withOpacity(0.7))),
              const SizedBox(height: 12),
              Obx(() => Wrap(spacing: 8, children: [
                    ChoiceChip(label: Text('Newest'), selected: controller.sortOrder.value == 'newest', onSelected: (_) => controller.sortOrder.value = 'newest', selectedColor: colors.primary, labelStyle: TextStyle(color: controller.sortOrder.value == 'newest' ? colors.onPrimary : colors.onSurface.withOpacity(0.7))),
                    ChoiceChip(label: Text('Oldest'), selected: controller.sortOrder.value == 'oldest', onSelected: (_) => controller.sortOrder.value = 'oldest', selectedColor: colors.primary, labelStyle: TextStyle(color: controller.sortOrder.value == 'oldest' ? colors.onPrimary : colors.onSurface.withOpacity(0.7))),
                  ])),
              const SizedBox(height: 24),
              Text('Status', style: TextStyle(color: colors.onSurface.withOpacity(0.7))),
              const SizedBox(height: 12),
              Obx(() => Wrap(spacing: 8, children: [
                    ChoiceChip(label: Text('All'), selected: controller.filterStatus.value == 'all', onSelected: (_) => controller.filterStatus.value = 'all', selectedColor: colors.primary, labelStyle: TextStyle(color: controller.filterStatus.value == 'all' ? colors.onPrimary : colors.onSurface.withOpacity(0.7))),
                    ChoiceChip(label: Text('Unread'), selected: controller.filterStatus.value == 'unread', onSelected: (_) => controller.filterStatus.value = 'unread', selectedColor: colors.primary, labelStyle: TextStyle(color: controller.filterStatus.value == 'unread' ? colors.onPrimary : colors.onSurface.withOpacity(0.7))),
                    ChoiceChip(label: Text('Read'), selected: controller.filterStatus.value == 'read', onSelected: (_) => controller.filterStatus.value = 'read', selectedColor: colors.primary, labelStyle: TextStyle(color: controller.filterStatus.value == 'read' ? colors.onPrimary : colors.onSurface.withOpacity(0.7))),
                  ])),
              const SizedBox(height: 24),
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Get.back(), style: ElevatedButton.styleFrom(backgroundColor: colors.primary, foregroundColor: colors.onPrimary, padding: const EdgeInsets.symmetric(vertical: 14)), child: Text('Apply'))),
            ],
          ),
        ),
      );
    }));
  }

  Widget _mobileBookCard(BuildContext context, ColorScheme colors, item, int index) {
    final colorList = [
      colors.primary.withOpacity(0.45),
      colors.secondary.withOpacity(0.55),
      colors.surface.withOpacity(0.5),
      colors.primaryContainer.withOpacity(0.75),
      colors.secondaryContainer.withOpacity(0.55),
      colors.error.withOpacity(0.45),
    ];

    return GestureDetector(
      onTap: () => Get.toNamed('/edit', arguments: item),
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 140,
              decoration: BoxDecoration(color: colorList[index % colorList.length], borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 6, offset: const Offset(0, 3))]),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                    ? Image.network(item.imageUrl!, fit: BoxFit.cover, width: double.infinity, height: double.infinity, errorBuilder: (context, error, stackTrace) {
                        return Center(child: Padding(padding: const EdgeInsets.all(10), child: Text(item.title, style: TextStyle(color: colors.onPrimary, fontSize: 11, fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 4, overflow: TextOverflow.ellipsis)));
                      })
                    : Center(child: Padding(padding: const EdgeInsets.all(10), child: Text(item.title, style: TextStyle(color: colors.onPrimary, fontSize: 11, fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 4, overflow: TextOverflow.ellipsis))),
              ),
            ),
            const SizedBox(height: 6),
            Text(item.title, style: TextStyle(color: colors.onSurface, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(item.timeAgo(), style: TextStyle(color: colors.onSurface.withOpacity(0.54), fontSize: 9)),
          ],
        ),
      ),
    );
  }

  Widget _mobileSubjectCard(BuildContext context, ColorScheme colors, String tag) {
    final count = controller.list.where((b) => b.tags.contains(tag)).length;
    final isSpecial = count > 10;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: isSpecial ? colors.primary : colors.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(_getTagIcon(tag), color: isSpecial ? colors.onPrimary : colors.onSurface.withOpacity(0.7), size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tag, style: TextStyle(color: isSpecial ? colors.onPrimary : colors.primary, fontSize: 14, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Row(children: [Text('$count', style: TextStyle(color: isSpecial ? colors.onPrimary : colors.onSurface, fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(width: 4), Text('Books', style: TextStyle(color: isSpecial ? colors.onPrimary.withOpacity(0.7) : colors.onSurface.withOpacity(0.6), fontSize: 11))]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileStats(BuildContext context, ColorScheme colors) {
    return Obx(() {
      final total = controller.list.length;
      final read = controller.list.where((b) => b.isRead).length;
      final unread = total - read;

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Statistics', style: TextStyle(color: colors.onSurface, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [_mobileStatItem(context, colors, 'Total', total.toString()), Container(width: 1, height: 40, color: colors.onSurface.withOpacity(0.2)), _mobileStatItem(context, colors, 'Read', read.toString()), Container(width: 1, height: 40, color: colors.onSurface.withOpacity(0.2)), _mobileStatItem(context, colors, 'Unread', unread.toString())]),
            const SizedBox(height: 20),
            Row(children: [Expanded(child: ElevatedButton.icon(onPressed: () => Get.toNamed('/add'), icon: Icon(Icons.add, size: 18, color: colors.onPrimary), label: Text('Add Book', style: TextStyle(color: colors.onPrimary)), style: ElevatedButton.styleFrom(backgroundColor: colors.primary, foregroundColor: colors.onPrimary, padding: const EdgeInsets.symmetric(vertical: 12)))), const SizedBox(width: 12), Expanded(child: OutlinedButton.icon(onPressed: () => Get.toNamed('/tags'), icon: Icon(Icons.label_outline, size: 18, color: colors.primary), label: Text('Manage Tags', style: TextStyle(color: colors.primary)), style: OutlinedButton.styleFrom(foregroundColor: colors.primary, side: BorderSide(color: colors.primary), padding: const EdgeInsets.symmetric(vertical: 12))))]),
          ],
        ),
      );
    });
  }

  Widget _mobileStatItem(BuildContext context, ColorScheme colors, String label, String value) {
    return Column(children: [Text(value, style: TextStyle(color: colors.primary, fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text(label, style: TextStyle(color: colors.onSurface.withOpacity(0.7), fontSize: 12))]);
  }
}
