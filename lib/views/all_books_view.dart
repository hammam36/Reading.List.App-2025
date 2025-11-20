// lib/views/all_books_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reading_controller.dart';
import '../models/reading_item.dart';
import 'widgets/book_image_widget.dart';

class AllBooksView extends StatelessWidget {
  AllBooksView({super.key});

  final controller = Get.find<ReadingController>();
  final RxMap<String, ReadingItem> deletedItems = <String, ReadingItem>{}.obs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        title: Text(
          'Semua Bacaan',
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.onSurface),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, color: colors.primary),
            onPressed: _showFilterSheet,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 500));
            controller.list.refresh();
          },
          color: colors.primary,
          backgroundColor: colors.surface,
          child: Column(
            children: [
              // Statistics Card
              Padding(
                padding: const EdgeInsets.all(16),
                child: Obx(() {
                  final total = controller.list.length;
                  final read = controller.list.where((e) => e.isRead).length;
                  final unread = total - read;
                  final filtered = controller.filteredList.length;
                  final isFiltered = controller.filterStatus.value != 'all' ||
                      controller.searchQuery.value.isNotEmpty ||
                      controller.selectedTags.isNotEmpty;

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [colors.surface, colors.surface],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: colors.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(context, Icons.library_books, 'Total', total.toString()),
                            _buildStatItem(context, Icons.check_circle, 'Read', read.toString()),
                            _buildStatItem(context, Icons.pending, 'Unread', unread.toString()),
                          ],
                        ),
                        if (isFiltered) ...[
                          const SizedBox(height: 8),
                          Divider(color: colors.onSurface.withOpacity(0.15), height: 1),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Showing $filtered ${filtered == 1 ? 'book' : 'books'}',
                                style: TextStyle(
                                    color: colors.primary, fontSize: 12),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  controller.searchQuery.value = '';
                                  controller.filterStatus.value = 'all';
                                  controller.selectedTags.clear();
                                },
                                icon: Icon(Icons.clear_all, size: 16, color: colors.primary),
                                label: Text(
                                  'Clear Filters',
                                  style: TextStyle(color: colors.primary, fontSize: 12),
                                ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  height: 45,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: TextField(
                    style: TextStyle(color: colors.onSurface.withOpacity(0.7), fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Cari bacaan...',
                      hintStyle: TextStyle(color: colors.onSurface.withOpacity(0.38), fontSize: 14),
                      prefixIcon: Icon(Icons.search, color: colors.onSurface.withOpacity(0.38), size: 20),
                      suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: colors.onSurface.withOpacity(0.38), size: 20),
                              onPressed: () => controller.searchQuery.value = '',
                            )
                          : const SizedBox.shrink()),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onChanged: (v) => controller.searchQuery.value = v,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Books Grid
              Expanded(
                child: Obx(() {
                  final books = controller.filteredList;

                  if (books.isEmpty) {
                    return Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: colors.surface.withOpacity(0.5),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.menu_book, color: colors.onSurface.withOpacity(0.38), size: 60),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Tidak ada bacaan',
                              style: TextStyle(
                                  color: colors.onSurface,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Builder(
                              builder: (context) {
                                final isFiltered = controller.filterStatus.value != 'all' ||
                                    controller.searchQuery.value.isNotEmpty ||
                                    controller.selectedTags.isNotEmpty;
                                return Text(
                                  isFiltered
                                      ? 'Coba sesuaikan pencarian atau filter Anda'
                                      : 'Mulai tambahkan buku ke perpustakaan Anda',
                                  style: TextStyle(
                                      color: colors.onSurface.withOpacity(0.54), fontSize: 14),
                                  textAlign: TextAlign.center,
                                );
                              }
                            ),
                            if (controller.list.isEmpty) ...[
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: () => Get.toNamed('/add'),
                                icon: Icon(Icons.add, color: colors.onPrimary),
                                label: const Text('Tambahkan Bacaan Pertama'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colors.primary,
                                  foregroundColor: colors.onPrimary,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    physics: const AlwaysScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isMobile ? 2 : (screenWidth < 1000 ? 3 : 4),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.65,
                    ),
                    itemCount: books.length,
                    itemBuilder: (ctx, i) => _buildDismissibleCard(context, books[i], i),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed('/add'),
        backgroundColor: colors.primary,
        child: Icon(Icons.add, color: colors.onPrimary),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, IconData icon, String label, String value) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Icon(icon, color: colors.primary, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: colors.onSurface.withOpacity(0.6), fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildDismissibleCard(BuildContext context, item, int index) {
    final colors = Theme.of(context).colorScheme;
    return Dismissible(
      key: Key(item.id),
      background: Container(
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete, color: Colors.white, size: 28),
            SizedBox(height: 4),
            Text('Delete', style: TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        // Store the deleted item for undo
        deletedItems[item.id] = item;
        // Show snackbar with undo option
        Get.snackbar(
          'Book Deleted',
          '"${item.title}" has been removed',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: colors.surface,
          colorText: colors.onSurface,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16),
          icon: Icon(Icons.delete_outline, color: colors.primary),
          mainButton: TextButton(
            onPressed: () {
              // Undo delete
              if (deletedItems.containsKey(item.id)) {
                controller.list.add(deletedItems[item.id]!);
                deletedItems.remove(item.id);
                Get.back();
              }
            },
            child: Text('UNDO', style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold)),
          ),
        );
        // Actually delete after snackbar duration
        Future.delayed(const Duration(seconds: 3), () {
          if (deletedItems.containsKey(item.id)) {
            deletedItems.remove(item.id);
          }
        });
        return true;
      },
      onDismissed: (direction) {
        controller.deleteItem(item.id);
      },
      child: _bookCard(context, item, index),
    );
  }

  Widget _bookCard(BuildContext context, item, int index) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return GestureDetector(
      onTap: () => Get.toNamed('/edit', arguments: item),
      onLongPress: () => _showBookDetails(context, item),
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(14),
        color: colors.surface,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image with subtle gradient overlay
              Expanded(
                flex: 3,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: BookImageWidget(
                        imageUrl: item.imageUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black26,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: FloatingActionButton(
                        heroTag: 'mark_${item.id}',
                        mini: true,
                        onPressed: () {
                          final prev = item.isRead;
                          controller.setStatus(item.id, !prev);
                          Get.snackbar(
                            !prev ? 'Ditandai selesai' : 'Dibatalkan',
                            !prev
                                ? '"${item.title}" ditandai sebagai selesai dibaca'
                                : 'Status selesai dibaca dibatalkan',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: colors.surface,
                            colorText: colors.onSurface,
                            duration: const Duration(seconds: 4),
                            mainButton: TextButton(
                              onPressed: () {
                                controller.setStatus(item.id, prev);
                                Get.back();
                              },
                              child: Text('UNDO', style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold)),
                            ),
                          );
                        },
                        backgroundColor: item.isRead ? Colors.green : colors.surfaceContainerHighest,
                        child: Icon(item.isRead ? Icons.remove_done : Icons.check, size: 18, color: colors.onPrimary),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: item.isRead ? 1.0 : 0.0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('Selesai', style: TextStyle(color: colors.onPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Info
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: colors.onSurface),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(item.timeAgo(), style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurface.withOpacity(0.68))),
                      if (item.tags.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: item.tags.take(3).map<Widget>((tag) => Chip(
                            label: Text(tag, style: TextStyle(color: colors.onPrimary, fontSize: 11)),
                            backgroundColor: colors.primaryContainer,
                            visualDensity: VisualDensity.compact,
                          )).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFilterSheet() {
    Get.bottomSheet(
      Builder(
        builder: (context) {
          final colors = Theme.of(context).colorScheme;
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sort & Filter',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Sort Order', style: TextStyle(color: colors.onSurface.withOpacity(0.7))),
                  const SizedBox(height: 12),
                  Obx(() => Wrap(
                    spacing: 8,
                    children: [
                      _filterChip(context, 'Newest', controller.sortOrder.value == 'newest', () => controller.sortOrder.value = 'newest'),
                      _filterChip(context, 'Oldest', controller.sortOrder.value == 'oldest', () => controller.sortOrder.value = 'oldest'),
                      _filterChip(context, 'A-Z', controller.sortOrder.value == 'a-z', () => controller.sortOrder.value = 'a-z'),
                      _filterChip(context, 'Z-A', controller.sortOrder.value == 'z-a', () => controller.sortOrder.value = 'z-a'),
                    ],
                  )),
                  const SizedBox(height: 24),
                  Text('Status', style: TextStyle(color: colors.onSurface.withOpacity(0.7))),
                  const SizedBox(height: 12),
                  Obx(() => Wrap(
                    spacing: 8,
                    children: [
                      _filterChip(context, 'All', controller.filterStatus.value == 'all', () => controller.filterStatus.value = 'all'),
                      _filterChip(context, 'Unread', controller.filterStatus.value == 'unread', () => controller.filterStatus.value = 'unread'),
                      _filterChip(context, 'Read', controller.filterStatus.value == 'read', () => controller.filterStatus.value = 'read'),
                    ],
                  )),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            controller.filterStatus.value = 'all';
                            controller.sortOrder.value = 'newest';
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.primary,
                            side: BorderSide(color: colors.primary),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () => Get.back(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }
      ),
    );
  }

  Widget _filterChip(BuildContext context, String label, bool selected, VoidCallback onTap) {
    final colors = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: colors.primary,
      backgroundColor: colors.surface,
      labelStyle: TextStyle(
        color: selected ? colors.onPrimary : colors.onSurface.withOpacity(0.7),
      ),
    );
  }

  void _showBookDetails(BuildContext context, item) {
    final colors = Theme.of(context).colorScheme;
    Get.dialog(
      Dialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: colors.onSurface.withOpacity(0.54)),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: colors.onSurface.withOpacity(0.1)),
              const SizedBox(height: 16),
              _buildDetailRow(context, Icons.event, 'Added', item.timeAgo()),
              const SizedBox(height: 12),
              _buildDetailRow(context,
                item.isRead ? Icons.check_circle : Icons.pending,
                'Status',
                item.isRead ? 'Read' : 'Unread',
              ),
              if (item.tags.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildDetailRow(context, Icons.label, 'Tags', item.tags.join(', ')),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final prev = item.isRead;
                        controller.setStatus(item.id, !prev);
                        Get.back();
                        Get.snackbar(
                          !prev ? 'Marked Read' : 'Marked Unread',
                          '"${item.title}" ${!prev ? 'marked as read' : 'marked as unread'}.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: colors.surface,
                          colorText: colors.onSurface,
                          duration: const Duration(seconds: 4),
                          mainButton: TextButton(
                            onPressed: () {
                              controller.setStatus(item.id, prev);
                              Get.back();
                            },
                            child: Text('UNDO', style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold)),
                          ),
                        );
                      },
                      icon: Icon(
                        item.isRead ? Icons.remove_done : Icons.check,
                        color: colors.primary,
                      ),
                      label: Text(item.isRead ? 'Mark Unread' : 'Mark Read'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.primary,
                        side: BorderSide(color: colors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.back();
                        Get.toNamed('/edit', arguments: item);
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, color: colors.primary, size: 20),
        const SizedBox(width: 12),
        Text(
          '$label:',
          style: TextStyle(color: colors.onSurface.withOpacity(0.7), fontSize: 14),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
