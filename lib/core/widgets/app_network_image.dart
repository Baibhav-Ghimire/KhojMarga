import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class AppNetworkImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final WidgetBuilder? placeholderBuilder;
  final WidgetBuilder? errorBuilder;
  final String? semanticLabel;

  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholderBuilder,
    this.errorBuilder,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget defaultPlaceholder(BuildContext ctx) {
      return Container(
        width: width,
        height: height,
        color: theme.colorScheme.surfaceContainerHighest,
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    Widget defaultError(BuildContext ctx) {
      return Container(
        width: width,
        height: height,
        color: theme.colorScheme.surfaceContainerHighest,
        child: Icon(
          Icons.landscape_outlined,
          color: theme.colorScheme.onSurfaceVariant,
          size: 32,
        ),
      );
    }

    if (url == null || url!.isEmpty) {
      return Semantics(
        label: semanticLabel ?? 'Placeholder image',
        child: errorBuilder != null ? errorBuilder!(context) : defaultError(context),
      );
    }

    return Semantics(
      label: semanticLabel ?? 'Network image',
      child: CachedNetworkImage(
        imageUrl: url!,
        width: width,
        height: height,
        fit: fit,
        placeholder: (ctx, url) =>
            placeholderBuilder != null ? placeholderBuilder!(ctx) : defaultPlaceholder(ctx),
        errorWidget: (ctx, url, error) =>
            errorBuilder != null ? errorBuilder!(ctx) : defaultError(ctx),
      ),
    );
  }
}
