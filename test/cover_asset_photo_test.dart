import 'dart:async';

import 'package:fitness_pro/widgets/cover_asset_photo.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('cover photos decode for the crop and refresh at a new density', (
    tester,
  ) async {
    for (final ratio in [1.0, 3.0]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(devicePixelRatio: ratio),
          child: const Center(
            child: SizedBox(
              width: 64,
              height: 80,
              child: CoverAssetPhoto('assets/images/workouts/abs.webp'),
            ),
          ),
        ),
      );
      final image = tester.widget<Image>(find.byType(Image));
      final size = await tester.runAsync(() async {
        final stream = image.image.resolve(ImageConfiguration.empty);
        final ready = Completer<Size>();
        final listener = ImageStreamListener(
          (info, _) {
            ready.complete(
              Size(info.image.width.toDouble(), info.image.height.toDouble()),
            );
            info.dispose();
          },
          onError: (Object error, StackTrace? stack) =>
              ready.completeError(error, stack),
        );
        stream.addListener(listener);
        try {
          return await ready.future.timeout(const Duration(seconds: 10));
        } finally {
          stream.removeListener(listener);
        }
      });
      expect(size, Size.square(80 * ratio));
    }
  });
}
