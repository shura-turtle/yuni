import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/yuni_theme.dart';

/// Built-in interactive pinch/pan image cropper dialog that outputs PNG bytes
/// matching [aspectRatio] (e.g. 1.0 for 1:1 avatars/logos, 16/9 for event covers).
class YuniImageCropper extends StatefulWidget {
  final Uint8List imageBytes;
  final double aspectRatio;
  final String title;
  final String pixelHint;

  const YuniImageCropper({
    super.key,
    required this.imageBytes,
    this.aspectRatio = 1.0,
    this.title = 'Crop photo',
    this.pixelHint = '512 × 512 px (1:1)',
  });

  /// Opens the cropper dialog and returns cropped PNG bytes, or null if cancelled.
  static Future<Uint8List?> crop(
    BuildContext context,
    Uint8List bytes, {
    double aspectRatio = 1.0,
    String title = 'Crop photo',
    String pixelHint = '512 × 512 px (1:1)',
  }) {
    return showDialog<Uint8List>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black87,
      builder: (_) => YuniImageCropper(
        imageBytes: bytes,
        aspectRatio: aspectRatio,
        title: title,
        pixelHint: pixelHint,
      ),
    );
  }

  @override
  State<YuniImageCropper> createState() => _YuniImageCropperState();
}

class _YuniImageCropperState extends State<YuniImageCropper> {
  final GlobalKey _cropKey = GlobalKey();
  bool _exporting = false;

  Future<void> _confirmCrop() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final boundary =
          _cropKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        if (mounted) Navigator.pop(context, widget.imageBytes);
        return;
      }
      final image = await boundary.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (!mounted) return;
      Navigator.pop(
        context,
        byteData?.buffer.asUint8List() ?? widget.imageBytes,
      );
    } catch (_) {
      if (mounted) Navigator.pop(context, widget.imageBytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF0F172A),
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Target: ${widget.pixelHint} · Pinch/drag to frame',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _exporting ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF6EE7B7),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: AspectRatio(
                  aspectRatio: widget.aspectRatio,
                  child: RepaintBoundary(
                    key: _cropKey,
                    child: ClipRect(
                      child: Container(
                        color: const Color(0xFF020617),
                        child: InteractiveViewer(
                          minScale: 0.6,
                          maxScale: 4.0,
                          boundaryMargin: const EdgeInsets.all(80),
                          child: Center(
                            child: Image.memory(
                              widget.imageBytes,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _exporting ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _exporting ? null : _confirmCrop,
                    icon: const Icon(Icons.crop_rounded, size: 17),
                    label: Text(_exporting ? 'Cropping...' : 'Use photo'),
                    style: FilledButton.styleFrom(
                      backgroundColor: YuniColors.emerald,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
