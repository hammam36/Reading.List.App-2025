import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class BookImageWidget extends StatefulWidget {
  final String? imageUrl;
  final double size;
  final bool editable;
  final ValueChanged<String?>? onImageChanged;

  const BookImageWidget({
    super.key,
    this.imageUrl,
    this.size = 96,
    this.editable = true,
    this.onImageChanged,
  });

  @override
  State<BookImageWidget> createState() => _BookImageWidgetState();
}

class _BookImageWidgetState extends State<BookImageWidget> {
  String? _currentPath;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _currentPath = widget.imageUrl;
  }

  @override
  void didUpdateWidget(covariant BookImageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _currentPath = widget.imageUrl;
    }
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (picked == null) return;

      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        final b64 = base64Encode(bytes);
        final ext = p.extension(picked.name).toLowerCase();
        String mime = 'image/png';
        if (ext == '.jpg' || ext == '.jpeg') mime = 'image/jpeg';
        if (ext == '.gif') mime = 'image/gif';
        final dataUri = 'data:$mime;base64,$b64';
        setState(() => _currentPath = dataUri);
        if (widget.onImageChanged != null) widget.onImageChanged!(_currentPath);
      } else {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = p.basename(picked.path);
        final saved = await File(picked.path).copy('${appDir.path}/$fileName');
        setState(() {
          _currentPath = saved.path;
        });
        if (widget.onImageChanged != null) widget.onImageChanged!(_currentPath);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memilih gambar: $e')),
        );
      }
    }
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pick(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Ambil Foto'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pick(ImageSource.camera);
              },
            ),
            if (_currentPath != null)
              ListTile(
                leading: const Icon(Icons.delete_forever),
                title: const Text('Hapus Gambar'),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  try {
                    if (!_currentPath!.startsWith('http')) {
                      if (!(kIsWeb) && !_currentPath!.startsWith('data:')) {
                        final f = File(_currentPath!);
                        if (await f.exists()) await f.delete();
                      }
                    }
                  } catch (_) {}
                  setState(() => _currentPath = null);
                  if (widget.onImageChanged != null) widget.onImageChanged!(null);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final size = widget.size;
    if (_currentPath == null || _currentPath!.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.surface.withOpacity(0.13),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.photo,
          size: size * 0.45,
          color: colors.onSurface.withOpacity(0.48),
        ),
      );
    }

    if (_currentPath!.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          _currentPath!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (c, o, s) => Container(
            width: size,
            height: size,
            color: colors.surface.withOpacity(0.13),
            child: Icon(Icons.broken_image, color: colors.onSurface.withOpacity(0.48)),
          ),
        ),
      );
    }

    if (_currentPath!.startsWith('data:')) {
      try {
        final uri = _currentPath!;
        final comma = uri.indexOf(',');
        if (comma != -1) {
          final metadata = uri.substring(5, comma);
          final isBase64 = metadata.contains('base64');
          final dataPart = uri.substring(comma + 1);
          Uint8List bytes = isBase64 ? base64Decode(dataPart) : Uint8List.fromList(Uri.decodeFull(dataPart).codeUnits);

          return ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              bytes,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (c, o, s) => Container(
                width: size,
                height: size,
                color: colors.surface.withOpacity(0.13),
                child: Icon(Icons.broken_image, color: colors.onSurface.withOpacity(0.48)),
              ),
            ),
          );
        }
      } catch (_) {}
    }

    if (kIsWeb) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.surface.withOpacity(0.13),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.broken_image, color: colors.onSurface.withOpacity(0.48)),
            const SizedBox(height: 6),
            Text('Gambar lokal tidak didukung di Web', style: TextStyle(color: colors.onSurface.withOpacity(0.56), fontSize: 12)),
          ],
        ),
      );
    }

    final file = File(_currentPath!);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.file(
        file,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (c, o, s) => Container(
          width: size,
          height: size,
          color: colors.surface.withOpacity(0.13),
          child: Icon(Icons.broken_image, color: colors.onSurface.withOpacity(0.48)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: widget.editable ? _showPickerOptions : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _buildImage(context),
          if (widget.editable)
            Positioned(
              right: 4,
              bottom: 4,
              child: Container(
                decoration: BoxDecoration(
                  color: colors.surface.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.edit,
                  size: 16,
                  color: colors.onSurface,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
