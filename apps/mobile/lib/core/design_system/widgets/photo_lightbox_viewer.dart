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
  late final TransformationController _transformCtrl;
  late int _currentIndex;
  double _zoomScale = 1.0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    _transformCtrl = TransformationController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _transformCtrl.dispose();
    super.dispose();
  }

  void _setZoom(double nextScale) {
    final clamped = nextScale.clamp(1.0, 4.0);
    setState(() {
      _zoomScale = clamped;
      _transformCtrl.value = Matrix4.diagonal3Values(clamped, clamped, 1.0);
    });
  }

  void _goToPage(int target) {
    if (target < 0 || target >= widget.imagePaths.length) return;
    _setZoom(1.0);
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasPrev = _currentIndex > 0;
    final hasNext = _currentIndex < widget.imagePaths.length - 1;

    return Scaffold(
      backgroundColor: AppColors.pureBlack,
      appBar: AppBar(
        backgroundColor: AppColors.pureBlack,
        title: Text(
          widget.title != null
              ? '${widget.title} (${_currentIndex + 1}/${widget.imagePaths.length})'
              : 'Foto ${_currentIndex + 1} / ${widget.imagePaths.length}',
          style: AppTypography.title,
        ),
        actions: [
          IconButton(
            tooltip: 'Perkecil foto',
            icon: const Icon(Icons.zoom_out_rounded),
            onPressed:
                _zoomScale > 1.0 ? () => _setZoom(_zoomScale - 0.5) : null,
          ),
          IconButton(
            tooltip: 'Perbesar foto',
            icon: const Icon(Icons.zoom_in_rounded),
            onPressed:
                _zoomScale < 4.0 ? () => _setZoom(_zoomScale + 0.5) : null,
          ),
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
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
                _zoomScale = 1.0;
                _transformCtrl.value = Matrix4.identity();
              });
            },
            itemBuilder: (context, index) {
              final path = widget.imagePaths[index];
              final file = File(path);
              final label =
                  'Foto ${index + 1} dari ${widget.imagePaths.length}${widget.title != null ? ' untuk ${widget.title}' : ''}';
              return Center(
                child: InteractiveViewer(
                  transformationController: _transformCtrl,
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: file.existsSync()
                      ? Image.file(
                          file,
                          fit: BoxFit.contain,
                          semanticLabel: label,
                        )
                      : Semantics(
                          label: 'Foto tidak dapat dimuat',
                          child: const Icon(
                            Icons.broken_image_outlined,
                            size: 64,
                            color: AppColors.textTertiary,
                          ),
                        ),
                ),
              );
            },
          ),
          if (widget.imagePaths.length > 1) ...[
            Positioned(
              left: AppSpacing.sm,
              bottom: AppSpacing.lg,
              child: IconButton.filledTonal(
                tooltip: 'Foto sebelumnya',
                onPressed: hasPrev ? () => _goToPage(_currentIndex - 1) : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
            ),
            Positioned(
              right: AppSpacing.sm,
              bottom: AppSpacing.lg,
              child: IconButton.filledTonal(
                tooltip: 'Foto berikutnya',
                onPressed: hasNext ? () => _goToPage(_currentIndex + 1) : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ),
            Positioned(
              left: 64,
              right: 64,
              bottom: AppSpacing.lg + 18,
              child: ExcludeSemantics(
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
            ),
          ],
        ],
      ),
    );
  }
}
