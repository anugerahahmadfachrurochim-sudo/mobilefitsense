import 'package:material_ui/material_ui.dart';

/// Renders a bundled flat asset at a consistent size.
///
/// When [color] is set the image is tinted with `BlendMode.srcIn`, so every
/// navigation icon shares exactly one color source instead of per-file colors.
class AppAssetImage extends StatelessWidget {
  const AppAssetImage(
    this.asset, {
    super.key,
    this.size = 24,
    this.color,
    this.fit = BoxFit.contain,
    this.fallbackIcon,
  });

  final String asset;
  final double size;
  final Color? color;
  final BoxFit fit;

  /// Vector fallback when the asset itself cannot be loaded.
  final IconData? fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: fit,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) => Icon(
        fallbackIcon ?? Icons.image_not_supported_outlined,
        size: size,
        color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Photographic asset with rounded corners and a neutral fallback.
class AppPhoto extends StatelessWidget {
  const AppPhoto(
    this.asset, {
    super.key,
    this.width,
    this.height,
    this.radius = 24,
    this.fit = BoxFit.cover,
    this.fallbackAsset,
  });

  final String asset;
  final double? width;
  final double? height;
  final double radius;
  final BoxFit fit;

  /// Shown when the photo is not bundled yet. Keeps layouts photo-ready while
  /// a real image is being supplied.
  final String? fallbackAsset;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        asset,
        width: width,
        height: height,
        fit: fit,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) {
          final fallback = fallbackAsset;
          if (fallback != null) {
            return Image.asset(
              fallback,
              width: width,
              height: height,
              fit: fit,
            );
          }
          return Container(
            width: width,
            height: height,
            color: colors.surfaceContainerHighest,
            alignment: Alignment.center,
            child: Icon(
              Icons.photo_outlined,
              color: colors.onSurfaceVariant,
              size: 32,
            ),
          );
        },
      ),
    );
  }
}
