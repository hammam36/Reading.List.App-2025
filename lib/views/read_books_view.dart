import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reading_controller.dart';
import '../models/reading_item.dart';
import 'widgets/book_image_widget.dart';

class ReadBooksView extends StatelessWidget {
  ReadBooksView({super.key});
  final controller = Get.find<ReadingController>();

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
        title: Text('Reading Finished', style: TextStyle(color: colors.onSurface)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.onSurface),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 300));
            controller.list.refresh();
          },
          color: colors.primary,
          backgroundColor: colors.surface,
          child: Obx(() {
            final books = controller.list.where((b) => b.isRead).toList();

            if (books.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(32),
                children: [
                  Center(
                    child: Column(
                      children: [
                        Icon(Icons.check_circle_outline,
                            size: 72, color: colors.primary),
                        const SizedBox(height: 16),
                        Text(
                          'No reading has been completed yet',
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Mark the reading as complete to collect it here',
                          style: TextStyle(color: colors.onSurface.withOpacity(0.54)),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => Get.toNamed('/add'),
                          icon: Icon(Icons.add, color: colors.onPrimary),
                          label: const Text('Add Reading'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isMobile ? 2 : (screenWidth < 1000 ? 3 : 4),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.65,
              ),
              itemCount: books.length,
              itemBuilder: (ctx, i) => _bookCard(context, books[i]),
            );
          }),
        ),
      ),
    );
  }

  Widget _bookCard(BuildContext context, ReadingItem item) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return GestureDetector(
      onTap: () => Get.toNamed('/edit', arguments: item),
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(14),
        color: colors.surface,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black26],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: FloatingActionButton(
                        heroTag: 'read_${item.id}',
                        mini: true,
                        onPressed: () {
                          final prev = item.isRead;
                          controller.setStatus(item.id, !prev);
                        },
                        backgroundColor: item.isRead ? Colors.green : colors.surfaceContainerHighest,
                        child: Icon(item.isRead ? Icons.remove_done : Icons.check, size: 18, color: colors.onPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: colors.onSurface), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Text(item.timeAgo(), style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurface.withOpacity(0.68))),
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
}
