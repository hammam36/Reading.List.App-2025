// lib/views/edit_view.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../controllers/reading_controller.dart';
import '../models/reading_item.dart';
import 'widgets/book_image_widget.dart';

class EditView extends StatelessWidget {
  EditView({super.key});

  final controller = Get.find<ReadingController>();
  // Expect Get.arguments to be ReadingItem
  final ReadingItem item = Get.arguments as ReadingItem;

  final titleController = TextEditingController();
  final authorController = TextEditingController();
  final notesController = TextEditingController();

  final pickedTags = <String>[].obs;
  final pickedImagePath = Rx<String?>(null);
  final isLoading = false.obs;
  final hasChanges = false.obs;
  final isRead = false.obs;
  final currentStep = 0.obs;

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
  }

  Future<void> _pickImage(BuildContext context) async {
    final picker = ImagePicker();
    final colors = Theme.of(context).colorScheme;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: colors.surface.withOpacity(0.18),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              'Pilih Sumber Gambar',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _ImageSourceCard(
                    icon: Icons.photo_library_rounded,
                    label: 'Galeri',
                    onTap: () => Navigator.pop(context, ImageSource.gallery),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ImageSourceCard(
                    icon: Icons.camera_alt_rounded,
                    label: 'Kamera',
                    onTap: () => Navigator.pop(context, ImageSource.camera),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );

    if (source != null) {
      isLoading.value = true;
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (image != null) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          final b64 = base64Encode(bytes);
          final ext = p.extension(image.name).toLowerCase();
          String mime = 'image/png';
          if (ext == '.jpg' || ext == '.jpeg') mime = 'image/jpeg';
          if (ext == '.gif') mime = 'image/gif';
          pickedImagePath.value = 'data:$mime;base64,$b64';
        } else {
          final appDir = await getApplicationDocumentsDirectory();
          final fileName = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(image.path)}';
          final savedImage = await File(image.path).copy('${appDir.path}/$fileName');
          pickedImagePath.value = savedImage.path;
        }
        hasChanges.value = true;
      }
      isLoading.value = false;
    }
  }

  void _removeImage() {
    pickedImagePath.value = null;
    hasChanges.value = true;
  }

  void _resetForm() {
    titleController.text = item.title;
    authorController.text = item.author ?? '';
    notesController.text = item.notes ?? '';
    pickedTags.value = List.from(item.tags);
    pickedImagePath.value = item.imageUrl;
    hasChanges.value = false;
  }

  bool _validateStep(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (currentStep.value == 0) {
      if (titleController.text.trim().isEmpty) {
        Get.snackbar(
          'Oops!',
          'Judul bacaan tidak boleh kosong',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: colors.error,
          colorText: colors.onError,
          icon: Icon(Icons.warning_amber_rounded, color: colors.onError),
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
        return false;
      }
    }
    return true;
  }

  void _nextStep(BuildContext context) {
    if (_validateStep(context)) {
      if (currentStep.value < 1) {
        currentStep.value++;
      }
    }
  }

  void _previousStep() {
    if (currentStep.value > 0) currentStep.value--;
  }

  Future<bool> _onWillPop(BuildContext context) async {
    if (!hasChanges.value) return true;
    final colors = Theme.of(context).colorScheme;
    final result = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: colors.surface,
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: colors.error),
            const SizedBox(width: 12),
            Text('Buang Perubahan?', style: TextStyle(color: colors.onSurface)),
          ],
        ),
        content: Text(
          'Anda memiliki perubahan yang belum disimpan. Yakin ingin keluar?',
          style: TextStyle(color: colors.onSurface.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Batal', style: TextStyle(color: colors.onSurface)),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            style: FilledButton.styleFrom(backgroundColor: colors.error),
            child: Text('Keluar', style: TextStyle(color: colors.onError)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _deleteBook(BuildContext context) async {
    final colors = Theme.of(context).colorScheme;
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: colors.surface,
        title: Row(
          children: [
            Icon(Icons.delete_forever_rounded, color: colors.error),
            const SizedBox(width: 12),
            Text('Hapus Bacaan?', style: TextStyle(color: colors.error)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Apakah Anda yakin ingin menghapus:', style: TextStyle(color: colors.onSurface)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.errorContainer.withOpacity(0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.book_rounded, color: colors.error, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(fontWeight: FontWeight.bold, color: colors.error),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tindakan ini tidak dapat dibatalkan.',
              style: TextStyle(fontSize: 12, color: colors.onError.withOpacity(0.65), fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Batal', style: TextStyle(color: colors.onSurface)),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            style: FilledButton.styleFrom(backgroundColor: colors.error),
            child: Text('Hapus', style: TextStyle(color: colors.onError)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      controller.deleteItem(item.id);
      Get.back();
      Get.snackbar(
        'Dihapus! 🗑️',
        '"${item.title}" berhasil dihapus',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: colors.error,
        colorText: colors.onError,
        icon: Icon(Icons.delete_rounded, color: colors.onError),
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  void _saveChanges(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (_validateStep(context)) {
      controller.updateItem(
        item.id,
        titleController.text.trim(),
        author: authorController.text.trim(),
        notes: notesController.text.trim(),
        tags: pickedTags.toList(),
        imageUrl: pickedImagePath.value,
      );
      Get.back();
      Get.snackbar(
        'Tersimpan! ✨',
        '"${titleController.text.trim()}" berhasil diperbarui',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: colors.secondary,
        colorText: colors.onSecondary,
        icon: Icon(Icons.check_circle_rounded, color: colors.onSecondary),
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // Initialize form values once after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (titleController.text.isEmpty && item.title.isNotEmpty) {
        titleController.text = item.title;
        authorController.text = item.author ?? '';
        notesController.text = item.notes ?? '';
        pickedTags.value = List.from(item.tags);
        pickedImagePath.value = item.imageUrl;
        isRead.value = item.isRead;
      }
    });

    // mark changes when user edits fields
    titleController.addListener(() => hasChanges.value = true);
    authorController.addListener(() => hasChanges.value = true);
    notesController.addListener(() => hasChanges.value = true);

    return WillPopScope(
      onWillPop: () => _onWillPop(context),
      child: Scaffold(
        backgroundColor: colors.surface,
        appBar: AppBar(
          title: const Text('Edit Bacaan'),
          elevation: 0,
          backgroundColor: Colors.transparent,
          actions: [
            Obx(() => IconButton(
              tooltip: isRead.value ? 'Tandai Belum Selesai' : 'Tandai Selesai dibaca',
              icon: Icon(
                isRead.value ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                color: isRead.value ? theme.colorScheme.secondary : null,
              ),
              onPressed: () {
                final prev = isRead.value;
                controller.setStatus(item.id, !prev);
                isRead.value = !prev;
                final colors = Theme.of(context).colorScheme;
                Get.snackbar(
                  isRead.value ? 'Selesai' : 'Dibatalkan',
                  isRead.value
                      ? '"${item.title}" ditandai sebagai selesai dibaca'
                      : 'Status selesai dibaca dibatalkan',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: isRead.value ? colors.secondary : colors.error,
                  colorText: isRead.value ? colors.onSecondary : colors.onError,
                  duration: const Duration(seconds: 4),
                  mainButton: TextButton(
                    onPressed: () {
                      controller.setStatus(item.id, prev);
                      isRead.value = prev;
                      Get.back();
                    },
                    child: Text('UNDO', style: TextStyle(
                      color: isRead.value ? colors.onSecondary : colors.onError,
                      fontWeight: FontWeight.bold)),
                  ),
                );
              },
            )),
            Obx(() => hasChanges.value
                ? IconButton(
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Reset perubahan',
                    onPressed: _resetForm,
                  )
                : const SizedBox()),
            PopupMenuButton(
              icon: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              itemBuilder: (context) => [
                PopupMenuItem(
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error, size: 20),
                      const SizedBox(width: 12),
                      Text('Hapus Bacaan', style: TextStyle(color: theme.colorScheme.error)),
                    ],
                  ),
                  onTap: () {
                    Future.delayed(const Duration(milliseconds: 100), () => _deleteBook(context));
                  },
                ),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            // Progress indicator (step)
            Obx(() => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    children: [
                      _SmallStepIndicator(
                        isActive: currentStep.value >= 0,
                        isCompleted: currentStep.value > 0,
                        label: '1',
                      ),
                      Expanded(
                        child: Container(
                          height: 2,
                          color: currentStep.value > 0
                              ? colors.primary
                              : colors.surface.withOpacity(0.18),
                        ),
                      ),
                      _SmallStepIndicator(
                        isActive: currentStep.value >= 1,
                        isCompleted: false,
                        label: '2',
                      ),
                    ],
                  ),
                )),
            // Step content
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: Obx(() => AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: currentStep.value == 0 ? const Offset(-0.1, 0) : const Offset(0.1, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: currentStep.value == 0
                          ? _buildStep1(context, theme, MediaQuery.of(context).size)
                          : _buildStep2(context, theme),
                    )),
              ),
            ),
            // Bottom actions
            Obx(() => Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow.withOpacity(0.07),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Row(
                      children: [
                        if (currentStep.value > 0)
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _previousStep,
                              icon: Icon(Icons.arrow_back, color: colors.primary),
                              label: Text('Kembali', style: TextStyle(color: colors.primary)),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                foregroundColor: colors.primary,
                                side: BorderSide(color: colors.primary),
                              ),
                            ),
                          ),
                        if (currentStep.value > 0) const SizedBox(width: 12),
                        Expanded(
                          flex: currentStep.value == 0 ? 1 : 2,
                          child: ElevatedButton.icon(
                            onPressed: () => currentStep.value == 0 ? _nextStep(context) : _saveChanges(context),
                            icon: Icon(currentStep.value == 0
                                ? Icons.arrow_forward
                                : Icons.check_rounded, color: colors.onPrimary),
                            label: Text(
                              currentStep.value == 0 ? 'Lanjutkan' : 'Simpan Perubahan',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: colors.onPrimary,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              backgroundColor: colors.primary,
                              foregroundColor: colors.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  // --- Step 1 (sama dengan AddView step1, tapi terikat ke controllers dan pickedImagePath) ---
  Widget _buildStep1(BuildContext context, ThemeData theme, Size size) {
    final colors = theme.colorScheme;
    return SingleChildScrollView(
      key: const ValueKey('step1'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detail Bacaan',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ubah informasi dasar tentang bacaan Anda',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 32),
          // Image Section
          Center(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.primaryContainer.withOpacity(0.3),
                    colors.secondaryContainer.withOpacity(0.3),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withOpacity(0.13),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Obx(() => Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: isLoading.value
                                ? Container(
                                    key: const ValueKey('loading'),
                                    height: 240,
                                    width: 170,
                                    decoration: BoxDecoration(
                                      color: colors.surface.withOpacity(0.21),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Center(child: CircularProgressIndicator()),
                                  )
                                : Container(
                                    key: ValueKey(pickedImagePath.value ?? 'noimage'),
                                    height: 240,
                                    width: 170,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: colors.surface.withOpacity(0.12),
                                          blurRadius: 15,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: BookImageWidget(
                                        imageUrl: pickedImagePath.value,
                                        height: 240,
                                        width: 170,
                                      ),
                                    ),
                                  ),
                          ),
                          if (pickedImagePath.value != null)
                            Positioned(
                              top: -8,
                              right: -8,
                              child: Material(
                                color: colors.error,
                                shape: const CircleBorder(),
                                elevation: 4,
                                child: InkWell(
                                  onTap: _removeImage,
                                  customBorder: const CircleBorder(),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Icon(
                                      Icons.close_rounded,
                                      color: colors.onError,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      )),
                  const SizedBox(height: 20),
                  FilledButton.tonalIcon(
                    onPressed: () => _pickImage(context),
                    icon: Icon(pickedImagePath.value == null
                        ? Icons.add_photo_alternate_outlined
                        : Icons.edit_outlined, color: colors.primary),
                    label: Text(pickedImagePath.value == null
                        ? 'Pilih Cover'
                        : 'Ganti Cover', style: TextStyle(color: colors.primary)),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: colors.primaryContainer.withOpacity(0.2),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          // Title Field
          TextField(
            controller: titleController,
            decoration: InputDecoration(
              labelText: 'Judul Bacaan',
              hintText: 'Masukkan judul bacaan...',
              prefixIcon: Icon(Icons.auto_stories_rounded, color: colors.primary),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: colors.outline.withOpacity(0.42),
                  width: 2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: colors.primary,
                  width: 2.5,
                ),
              ),
              filled: true,
              fillColor: colors.surfaceContainerHighest.withOpacity(0.46),
              contentPadding: const EdgeInsets.all(20),
            ),
            style: theme.textTheme.titleMedium?.copyWith(color: colors.onSurface),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 16),
          // Author Field
          TextField(
            controller: authorController,
            decoration: InputDecoration(
              labelText: 'Penulis (Opsional)',
              hintText: 'Siapa penulisnya?',
              prefixIcon: Icon(Icons.person_rounded, color: colors.primary),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: colors.outline.withOpacity(0.42),
                  width: 2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: colors.primary,
                  width: 2.5,
                ),
              ),
              filled: true,
              fillColor: colors.surfaceContainerHighest.withOpacity(0.46),
              contentPadding: const EdgeInsets.all(20),
            ),
            textCapitalization: TextCapitalization.words,
            style: theme.textTheme.bodyMedium?.copyWith(color: colors.onSurface),
          ),
          const SizedBox(height: 16),
          // Notes Field
          TextField(
            controller: notesController,
            decoration: InputDecoration(
              labelText: 'Catatan (Opsional)',
              hintText: 'Tambahkan catatan pribadi...',
              prefixIcon: Icon(Icons.edit_note_rounded, color: colors.primary),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: colors.outline.withOpacity(0.42),
                  width: 2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: colors.primary,
                  width: 2.5,
                ),
              ),
              filled: true,
              fillColor: colors.surfaceContainerHighest.withOpacity(0.46),
              contentPadding: const EdgeInsets.all(20),
            ),
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            style: theme.textTheme.bodyMedium?.copyWith(color: colors.onSurface),
          ),
        ],
      ),
    );
  }

  // --- Step 2 (kategori) ---
  Widget _buildStep2(BuildContext context, ThemeData theme) {
    final colors = theme.colorScheme;
    return SingleChildScrollView(
      key: const ValueKey('step2'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Kategorikan Bacaan',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pilih kategori yang sesuai untuk bacaan Anda',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Obx(() {
              final tags = controller.tags;
              if (tags.isEmpty) {
                return Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 40),
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: colors.outline.withOpacity(0.22),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.label_outline_rounded,
                            size: 48,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Belum Ada Kategori',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            letterSpacing: -0.5,
                            color: colors.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Buat kategori terlebih dahulu\ndari menu utama',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontSize: 14,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() => AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        alignment: Alignment.topCenter,
                        child: pickedTags.isNotEmpty
                            ? Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceContainerHighest.withOpacity(0.4),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: colors.primary.withOpacity(0.22),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: colors.primary.withOpacity(0.12),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Icon(
                                            Icons.label_rounded,
                                            color: colors.primary,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${pickedTags.length} Kategori Terpilih',
                                                style: theme.textTheme.titleSmall?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,
                                                  letterSpacing: -0.2,
                                                  color: colors.onSurface,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                pickedTags.join(' • '),
                                                style: theme.textTheme.bodySmall?.copyWith(
                                                  color: colors.onSurfaceVariant,
                                                  fontSize: 13,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              )
                            : const SizedBox.shrink(),
                      )),
                  Obx(() => Text(
                        pickedTags.isEmpty ? 'Pilih Kategori' : 'Kategori Tersedia',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: colors.onSurfaceVariant,
                          letterSpacing: 0.5,
                        ),
                      )),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: tags.map((tag) {
                      return Obx(() {
                        final isSelected = pickedTags.contains(tag);
                        return TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.elasticOut,
                          tween: Tween<double>(
                            begin: 0.0,
                            end: isSelected ? 1.0 : 0.0,
                          ),
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: 1.0 + (value * 0.1),
                              child: GestureDetector(
                                onTap: () {
                                  if (isSelected) {
                                    pickedTags.remove(tag);
                                  } else {
                                    pickedTags.add(tag);
                                  }
                                  hasChanges.value = true;
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeInOut,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? colors.primary
                                        : colors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? colors.onPrimary.withOpacity(0.22)
                                          : colors.outline.withOpacity(0.21),
                                      width: 2.0,
                                    ),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: colors.primary.withOpacity(0.2),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (isSelected)
                                        Padding(
                                          padding: const EdgeInsets.only(right: 8),
                                          child: Icon(
                                            Icons.check_circle_rounded,
                                            color: colors.onPrimary,
                                            size: 18,
                                          ),
                                        ),
                                      Text(
                                        tag,
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: isSelected
                                              ? colors.onPrimary
                                              : colors.onSurface,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                          letterSpacing: -0.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      });
                    }).toList(),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

// --- Helper widgets used in both step and add/edit ---

class _SmallStepIndicator extends StatelessWidget {
  final bool isActive;
  final bool isCompleted;
  final String label;

  const _SmallStepIndicator({
    required this.isActive,
    required this.isCompleted,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isCompleted || isActive
            ? colors.primary
            : colors.surface.withOpacity(0.2),
        shape: BoxShape.circle,
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: colors.primary.withOpacity(0.3),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Center(
        child: isCompleted
            ? Icon(Icons.check_rounded, color: colors.onPrimary, size: 20)
            : Text(
                label,
                style: TextStyle(
                  color: isActive ? colors.onPrimary : colors.onSurface.withOpacity(0.6),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
      ),
    );
  }
}

class _ImageSourceCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ImageSourceCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.primaryContainer.withOpacity(0.24),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colors.outline.withOpacity(0.22),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.primary.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 32,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
