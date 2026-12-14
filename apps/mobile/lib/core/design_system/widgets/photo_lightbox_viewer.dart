import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Fullscreen pinch-to-zoom photo gallery lightbox for garment photos.
class PhotoLightboxViewer extends StatefulWidget {
  const PhotoLightboxViewer({
    super.key,
    required this.imagePaths,
    this.initialIndex = 0,
    this.title,
  });

  final List<String> imagePaths;
  final int initialIndex;
  final String? title;

  static Future<void> open(
    BuildContext context, {
    required List<String> imagePaths,
    int initialIndex = 0,
    String? title,
  }) async {
    if (imagePaths.isEmpty) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PhotoLightboxViewer(
          imagePaths: imagePaths,
          initialIndex: initialIndex.clamp(0, imagePaths.length - 1),
          title: title,
        ),
      ),
    );
  }

  @override
  State<PhotoLightboxViewer> createState() => _PhotoLightboxViewerState();
}

class _PhotoLightboxViewerState extends State<PhotoLightboxViewer> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        title: Text(
          widget.title != null
              ? '${widget.title} (${_currentIndex + 1}/${widget.imagePaths.length})'
              : 'Foto ${_currentIndex + 1} / ${widget.imagePaths.length}',
          style: AppTypography.title,
        ),
        actions: [
          IconButton(
            tooltip: 'Tutup',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.imagePaths.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) {
              final path = widget.imagePaths[index];
              final file = File(path);
              return Center(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: file.existsSync()
                      ? Image.file(file, fit: BoxFit.contain)
                      : const Icon(
                          Icons.broken_image_outlined,
                          size: 64,
                          color: AppColors.textTertiary,
                        ),
                ),
              );
            },
          ),
          if (widget.imagePaths.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpacing.lg,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < widget.imagePaths.length; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _currentIndex ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _currentIndex
                            ? AppColors.accent
                            : AppColors.textTertiary,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
