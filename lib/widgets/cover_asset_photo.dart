import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// A cover photo whose parent supplies the size of the visible crop.
class CoverAssetPhoto extends StatelessWidget {
  const CoverAssetPhoto(this.path, {super.key});

  final String path;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      if (size.isEmpty) return const SizedBox.shrink();
      final ratio = MediaQuery.devicePixelRatioOf(context);
      return Image(
        image: _CoverAsset(
          path,
          (size.width * ratio).ceil(),
          (size.height * ratio).ceil(),
        ),
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      );
    },
  );
}

class _CoverKey extends AssetBundleImageKey {
  _CoverKey(AssetBundleImageKey asset, this.width, this.height)
    : super(bundle: asset.bundle, name: asset.name, scale: asset.scale);

  final int width, height;

  @override
  bool operator ==(Object other) =>
      other is _CoverKey &&
      super == other &&
      width == other.width &&
      height == other.height;

  @override
  int get hashCode => Object.hash(super.hashCode, width, height);
}

class _CoverAsset extends AssetBundleImageProvider {
  const _CoverAsset(this.path, this.width, this.height);

  final String path;
  final int width, height;

  @override
  Future<AssetBundleImageKey> obtainKey(ImageConfiguration configuration) =>
      AssetImage(path)
          .obtainKey(configuration)
          .then((asset) => _CoverKey(asset, width, height));

  @override
  ImageStreamCompleter loadImage(
    AssetBundleImageKey key,
    ImageDecoderCallback decode,
  ) => super.loadImage(
    key,
    (buffer, {getTargetSize}) => decode(
      buffer,
      getTargetSize: (sourceWidth, sourceHeight) {
        // Preserve the source aspect ratio and enough pixels for the crop.
        final scale = math.min(
          1.0,
          math.max(width / sourceWidth, height / sourceHeight),
        );
        return ui.TargetImageSize(
          width: (sourceWidth * scale).ceil().clamp(1, sourceWidth),
          height: (sourceHeight * scale).ceil().clamp(1, sourceHeight),
        );
      },
    ),
  );
}
