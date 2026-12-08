import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../state/yuni_store.dart';
import '../theme/yuni_theme.dart';
import 'yuni_image_cropper.dart';

/// Gallery photo picker that uploads straight to Supabase Storage with
/// [YuniStore.uploadGearImage] and reports the public URL through [onUploaded].
///
/// The picker never throws and never blocks listing creation: a failed upload
/// shows an inline error and the caller may keep [imageUrl] empty.
class GearPhotoPicker extends StatefulWidget {
  final YuniStore store;
  final String? initialUrl;
  final String label;
  final double aspectRatio;
  final String pixelHint;
  final ValueChanged<String?> onUploaded;

  const GearPhotoPicker({
    super.key,
    required this.store,
    this.initialUrl,
    this.label = 'Product photo',
    this.aspectRatio = 1.0,
    this.pixelHint = '512 × 512 px (1:1)',
    required this.onUploaded,
  });

  @override
  State<GearPhotoPicker> createState() => _GearPhotoPickerState();
}

class _GearPhotoPickerState extends State<GearPhotoPicker> {
  String? _url;
  bool _uploading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _url = widget.initialUrl;
  }

  bool get _hasImage => _url != null && _url!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
            color: YuniColors.mutedInk,
          ),
        ),
        const SizedBox(height: 7),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _uploading ? null : _pick,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: YuniColors.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: _uploading ? _loading() : (_hasImage ? _preview() : _empty()),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            TextButton.icon(
              onPressed: _uploading ? null : _pick,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.photo_library_outlined, size: 15),
              label: Text(
                _hasImage ? 'Replace photo' : 'Choose from gallery',
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const Spacer(),
            if (_hasImage)
              TextButton.icon(
                onPressed: _uploading
                    ? null
                    : () {
                        setState(() {
                          _url = null;
                          _error = null;
                        });
                        widget.onUploaded(null);
                      },
                style: TextButton.styleFrom(
                  foregroundColor: YuniColors.coral,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 15),
                label: const Text(
                  'Remove',
                  style: TextStyle(fontSize: 12),
                ),
              ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 14,
                color: YuniColors.coral,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFB91C1C),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _empty() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: YuniColors.mintBg,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.add_a_photo_outlined,
            size: 20,
            color: YuniColors.forest,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Tap to add a photo',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: YuniColors.ink,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Gallery · JPG/PNG · ${widget.pixelHint}',
          style: const TextStyle(fontSize: 10.5, color: YuniColors.mutedInk),
        ),
      ],
    );
  }

  Widget _loading() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: YuniColors.forest,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Uploading photo…',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: YuniColors.mutedInk,
          ),
        ),
      ],
    );
  }

  Widget _preview() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          _url!,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              color: const Color(0xFFF3F4F6),
              alignment: Alignment.center,
              child: const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) => _broken(),
        ),
        Positioned(
          right: 10,
          bottom: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: YuniColors.emeraldDark.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(99),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.swap_horiz_rounded,
                  size: 13,
                  color: Colors.white,
                ),
                SizedBox(width: 4),
                Text(
                  'Change',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _broken() {
    return Container(
      color: const Color(0xFFF3F4F6),
      alignment: Alignment.center,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.broken_image_outlined,
            size: 26,
            color: YuniColors.mutedInk,
          ),
          SizedBox(height: 6),
          Text(
            'Preview unavailable',
            style: TextStyle(fontSize: 10.5, color: YuniColors.mutedInk),
          ),
        ],
      ),
    );
  }

  Future<void> _pick() async {
    if (_uploading) return;
    setState(() => _error = null);
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      final cropped = await YuniImageCropper.crop(
        context,
        bytes,
        aspectRatio: widget.aspectRatio,
        title: 'Crop ${widget.label.toLowerCase()}',
        pixelHint: widget.pixelHint,
      );
      if (cropped == null || !mounted) return;
      setState(() => _uploading = true);

      final url = await widget.store.uploadGearImage(
        cropped,
        'cropped_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      if (!mounted) return;

      if (url == null || url.trim().isEmpty) {
        setState(() {
          _uploading = false;
          _error =
              'Photo upload failed. Check your connection and try again — you can still save the listing without a photo.';
        });
        return;
      }

      setState(() {
        _uploading = false;
        _url = url;
      });
      widget.onUploaded(url);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _uploading = false;
        _error =
            'Could not open the gallery or upload the photo. You can still save the listing without one.';
      });
    }
  }
}
