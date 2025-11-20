// lib/views/tags_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async'; // Diperlukan untuk StreamSubscription
import '../controllers/reading_controller.dart';

class TagsView extends StatefulWidget {
  const TagsView({super.key});

  @override
  State<TagsView> createState() => _TagsViewState();
}

class _TagsViewState extends State<TagsView> {
  final controller = Get.find<ReadingController>();
  final TextEditingController _tagController = TextEditingController();

  final _listKey = GlobalKey<AnimatedListState>();
  late List<String> _tags;
  late StreamSubscription<List<String>> _tagsSubscription;
  bool _isSelectionMode = false;
  final Set<String> _selectedTags = {};

  @override
  void initState() {
    super.initState();
    _tags = List.from(controller.tags);
    _tagsSubscription = controller.tags.listen(_onTagsChanged);
  }

  @override
  void dispose() {
    _tagsSubscription.cancel();
    _tagController.dispose();
    super.dispose();
  }

  void _onTagsChanged(List<String> newTags) {
    for (int i = _tags.length - 1; i >= 0; i--) {
      if (!newTags.contains(_tags[i])) {
        final removedTag = _tags.removeAt(i);
        if (_listKey.currentState != null) {
          _listKey.currentState!.removeItem(
            i,
            (context, animation) =>
                _buildAnimatedItem(context, removedTag, animation, true),
            duration: const Duration(milliseconds: 300),
          );
        }
      }
    }
    for (int i = 0; i < newTags.length; i++) {
      if (!_tags.contains(newTags[i])) {
        _tags.insert(i, newTags[i]);
        if (_listKey.currentState != null) {
          _listKey.currentState!.insertItem(
            i,
            duration: const Duration(milliseconds: 400),
          );
        }
      }
    }
    setState(() {});
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      _selectedTags.clear();
    });
  }

  void _toggleTagSelection(String tag) {
    if (!_isSelectionMode) return;
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  void _confirmDeleteSelected() {
    final colors = Theme.of(context).colorScheme;
    if (_selectedTags.isEmpty) {
      Get.snackbar(
        'No Tags Selected',
        'Please select one or more tags to delete.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: colors.surface,
        colorText: colors.onSurface.withOpacity(0.8),
      );
      return;
    }
    Get.defaultDialog(
      title: 'Delete Selected Tags?',
      titleStyle: TextStyle(color: colors.onSurface),
      middleText:
          'Are you sure you want to delete ${_selectedTags.length} tag(s)? This will remove them from all associated books.',
      middleTextStyle: TextStyle(color: colors.onSurface.withOpacity(0.7)),
      backgroundColor: colors.surface,
      confirm: TextButton(
        onPressed: () {
          final tagsToRemove = _selectedTags.toList();
          Get.back();
          setState(() {
            _isSelectionMode = false;
            _selectedTags.clear();
          });
          controller.removeTags(tagsToRemove);
        },
        style: TextButton.styleFrom(backgroundColor: colors.error),
        child: Text('Delete', style: TextStyle(color: colors.onError)),
      ),
      cancel: TextButton(
        onPressed: () => Get.back(),
        child: Text('Cancel', style: TextStyle(color: colors.onSurface.withOpacity(0.7))),
      ),
    );
  }

  void _showAddTagDialog(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    _tagController.clear();
    Get.defaultDialog(
      title: 'Add New Tag',
      titleStyle: TextStyle(color: colors.onSurface, fontSize: 18),
      backgroundColor: colors.surface,
      content: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _tagController,
              autofocus: true,
              style: TextStyle(color: colors.onSurface),
              decoration: InputDecoration(
                labelText: 'Tag Name',
                labelStyle: TextStyle(color: colors.primary),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: colors.primary),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: colors.onSurface, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: (_) => _submitTag(),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: colors.onSurface.withOpacity(0.7)),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _submitTag,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                  ),
                  child: const Text('Add'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  void _submitTag() {
    final colors = Theme.of(context).colorScheme;
    if (_tagController.text.isNotEmpty) {
      final newTag = _tagController.text.trim();
      if (!controller.tags.contains(newTag)) {
        controller.addTag(newTag);
        Get.back();
      } else {
        Get.snackbar(
          'Tag Already Exists',
          '"$newTag" is already in your tag list.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: colors.error,
          colorText: colors.onError,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            _isSelectionMode ? Icons.close : Icons.arrow_back,
            color: colors.onSurface,
          ),
          onPressed: () {
            if (_isSelectionMode) {
              _toggleSelectionMode();
            } else {
              Get.back();
            }
          },
        ),
        title: Text(
          _isSelectionMode ? 'Select Tags' : 'Manage Tags',
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (_tags.isNotEmpty || _isSelectionMode)
            IconButton(
              icon: Icon(
                _isSelectionMode ? Icons.close : Icons.delete_outline,
                color: _isSelectionMode ? colors.onSurface : colors.error,
              ),
              onPressed: _toggleSelectionMode,
              tooltip: _isSelectionMode ? 'Cancel Selection' : 'Select tags to delete',
            ),
        ],
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8).copyWith(bottom: 80),
            child: AnimatedList(
              key: _listKey,
              initialItemCount: _tags.length,
              itemBuilder: (context, index, animation) {
                if (index >= _tags.length) return const SizedBox.shrink();
                final tag = _tags[index];
                return _buildAnimatedItem(context, tag, animation, false);
              },
            ),
          ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: _tags.isEmpty ? 1.0 : 0.0,
            child: IgnorePointer(
              ignoring: _tags.isNotEmpty,
              child: _buildEmptyState(context),
            ),
          ),
        ],
      ),
      floatingActionButton: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) {
          return ScaleTransition(scale: animation, child: child);
        },
        child: _isSelectionMode
            ? _buildDeleteFab(context)
            : _buildAddFab(context),
      ),
    );
  }

  Widget _buildAddFab(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FloatingActionButton.extended(
      key: const ValueKey('add_fab'),
      onPressed: () => _showAddTagDialog(context),
      backgroundColor: colors.primary,
      icon: Icon(Icons.add, color: colors.onPrimary),
      label: Text('Add Tag',
          style: TextStyle(color: colors.onPrimary, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildDeleteFab(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final count = _selectedTags.length;
    final bool hasSelection = count > 0;
    return FloatingActionButton.extended(
      key: const ValueKey('delete_fab'),
      onPressed: _confirmDeleteSelected,
      backgroundColor: hasSelection
          ? colors.error
          : colors.surface.withOpacity(0.5),
      icon: Icon(Icons.delete_forever,
          color: hasSelection ? colors.onError : colors.onSurface.withOpacity(0.4)),
      label: Text(
        hasSelection ? 'Delete ($count)' : 'Select Tags',
        style: TextStyle(
          color: hasSelection ? colors.onError : colors.onSurface.withOpacity(0.4),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildAnimatedItem(
    BuildContext context,
    String tag,
    Animation<double> animation,
    bool isRemoving,
  ) {
    if (isRemoving) {
      return SizeTransition(
        sizeFactor: CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOutCubic,
        ),
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeIn,
          ),
          child: _buildTagItem(context, tag),
        ),
      );
    }
    return SizeTransition(
      sizeFactor: CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOutCubic,
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        )),
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeIn,
          ),
          child: _buildTagItem(context, tag),
        ),
      ),
    );
  }

  Widget _buildTagItem(BuildContext context, String tag) {
    final colors = Theme.of(context).colorScheme;
    final count = controller.list.where((b) => (b.tags).contains(tag)).length;
    final isSelected = _selectedTags.contains(tag);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Card(
        color: colors.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? colors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: ListTile(
          onTap: () {
            if (_isSelectionMode) {
              _toggleTagSelection(tag);
            } else {
              controller.searchQuery.value = '';
              controller.filterStatus.value = 'all';
              controller.sortOrder.value = 'newest';

              controller.selectedTags.clear();
              controller.selectedTags.add(tag);

              Get.toNamed('/all-books');
            }
          },
          onLongPress: () {
            if (!_isSelectionMode) {
              _toggleSelectionMode();
            }
            _toggleTagSelection(tag);
          },
          leading: Icon(
            _isSelectionMode
                ? (isSelected
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined)
                : Icons.label,
            color: isSelected || !_isSelectionMode
                ? colors.primary
                : colors.onSurface.withOpacity(0.6),
          ),
          title: Text(
            tag,
            style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            '$count book${count == 1 ? '' : 's'}',
            style: TextStyle(color: colors.onSurface.withOpacity(0.6), fontSize: 12),
          ),
          trailing: null,
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.label_off_outlined,
              color: colors.onSurface.withOpacity(0.25), size: 80),
          const SizedBox(height: 24),
          Text(
            'No Tags Yet',
            style: TextStyle(
              color: colors.onSurface.withOpacity(0.8),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Click the "Add Tag" button to create your first tag.',
              style: TextStyle(
                color: colors.onSurface.withOpacity(0.5),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
