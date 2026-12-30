import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../services/ai_service.dart';

class GalleryScreen extends StatefulWidget {
  final bool isFa;
  final bool isDark;

  const GalleryScreen({super.key, required this.isFa, required this.isDark});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<File> _files = [];

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    final list = await MindxAiService.loadSavedGallery();
    if (mounted) setState(() => _files = list);
  }

  void _openPreview(File file) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(14),
        child: Container(
          decoration: MindxTheme.luxuryCard(widget.isDark),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.file(file, fit: BoxFit.contain),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton.icon(
                      onPressed: () async {
                        await Share.shareXFiles([XFile(file.path)], text: 'MINDX AI');
                      },
                      icon: const Icon(Icons.share_outlined),
                      label: Text(AppStrings.t('share', widget.isFa)),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        await file.delete();
                        if (ctx.mounted) Navigator.pop(ctx);
                        _loadFiles();
                      },
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      label: Text(
                        widget.isFa ? 'حذف' : 'Delete',
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_files.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            AppStrings.t('empty_gallery', widget.isFa),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFiles,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.85,
        ),
        itemCount: _files.length,
        itemBuilder: (context, index) {
          final file = _files[index];
          return GestureDetector(
            onTap: () => _openPreview(file),
            child: Container(
              decoration: MindxTheme.luxuryCard(widget.isDark),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(file, fit: BoxFit.cover),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.black87,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.share, size: 15, color: Colors.white),
                        onPressed: () => Share.shareXFiles([XFile(file.path)]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
