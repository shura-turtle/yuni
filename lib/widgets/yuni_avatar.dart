import 'package:flutter/material.dart';

/// Renders a student's avatar from either a built-in pixel preset (`preset:girl`,
/// `preset:boy`) or an uploaded network image URL.
class YuniAvatar extends StatelessWidget {
  final String? avatarUrl;
  final double size;
  final double radius;
  final bool tapToView;
  final String? viewerTitle;

  const YuniAvatar({
    super.key,
    this.avatarUrl,
    this.size = 56,
    this.radius = 16,
    this.tapToView = false,
    this.viewerTitle,
  });

  static const String presetGirl = 'preset:girl';
  static const String presetBoy = 'preset:boy';

  static void showPhotoViewer(
    BuildContext context,
    String? avatarUrl, {
    String? title,
  }) {
    final val = (avatarUrl ?? '').trim();
    final isNet = val.startsWith('http://') || val.startsWith('https://');
    final asset = val == presetBoy
        ? 'assets/images/avatar-boy.png'
        : 'assets/images/login-avatar.png';

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: isNet
                    ? Image.network(
                        val,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Image.asset(
                          'assets/images/login-avatar.png',
                          width: 240,
                          height: 240,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.none,
                        ),
                      )
                    : Container(
                        color: const Color(0xFFE6F0EA),
                        padding: const EdgeInsets.all(16),
                        child: Image.asset(
                          asset,
                          width: 240,
                          height: 240,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.none,
                        ),
                      ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton.filled(
                onPressed: () => Navigator.pop(ctx),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
            if (title != null && title.trim().isNotEmpty)
              Positioned(
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final val = (avatarUrl ?? '').trim();
    Widget child;

    if (val.startsWith('http://') || val.startsWith('https://')) {
      child = Image.network(
        val,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _presetAsset(presetGirl),
      );
    } else if (val == presetBoy) {
      child = _presetAsset(presetBoy);
    } else {
      child = _presetAsset(presetGirl);
    }

    final box = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        color: const Color(0xFFE6F0EA),
        child: child,
      ),
    );

    if (!tapToView) return box;
    return GestureDetector(
      onTap: () => showPhotoViewer(context, avatarUrl, title: viewerTitle),
      child: box,
    );
  }

  Widget _presetAsset(String preset) {
    final path = preset == presetBoy
        ? 'assets/images/avatar-boy.png'
        : 'assets/images/login-avatar.png';
    return Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.none,
    );
  }
}
