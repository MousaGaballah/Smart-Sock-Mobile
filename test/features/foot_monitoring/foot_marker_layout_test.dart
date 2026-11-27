
import 'dart:ui' as ui;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_thermal_sock_app/features/foot_monitoring/foot_marker_layout.dart';

void main() {
  testWidgets('imageRect correct when screen is taller than image', (tester) async {
    final imageRect = computeImageRect(
      Size(kFootImageWidth, kFootImageHeight),
      const Size(400, 1000),
    );
    expect(imageRect.width, lessThanOrEqualTo(400));
    expect(imageRect.height, lessThanOrEqualTo(1000));
    expect(imageRect.width / imageRect.height, closeTo(kFootImageWidth / kFootImageHeight, 0.01));
  });

  testWidgets('imageRect correct when screen is wider than image', (tester) async {
    final imageRect = computeImageRect(
      Size(kFootImageWidth, kFootImageHeight),
      const Size(1200, 400),
    );
    expect(imageRect.width, lessThanOrEqualTo(1200));
    expect(imageRect.height, lessThanOrEqualTo(400));
    expect(imageRect.width / imageRect.height, closeTo(kFootImageWidth / kFootImageHeight, 0.01));
  });

  testWidgets('markerX/markerY match imageRect formula', (tester) async {
    final imageRect = computeImageRect(
      Size(kFootImageWidth, kFootImageHeight),
      const Size(400, 800),
    );
    final nx = 0.5;
    final ny = 0.5;
    final cx = imageRect.left + nx * imageRect.width;
    final cy = imageRect.top + ny * imageRect.height;
    expect(cx, closeTo(imageRect.center.dx, 0.01));
    expect(cy, closeTo(imageRect.center.dy, 0.01));
  });

  test('image asset dimensions match kFootImageWidth/kFootImageHeight',
      () async {
    const assetPath = 'assets/images/foot_plantar.png';

    // Stage 1: Load the asset.
    final ByteData data = await rootBundle.load(assetPath).timeout(
      const Duration(seconds: 10),
      onTimeout: () => throw TimeoutException(
        'Timed out while loading asset: $assetPath',
      ),
    );

    // Stage 2: Decode the image.
    final ui.Codec codec = await ui
        .instantiateImageCodec(data.buffer.asUint8List())
        .timeout(
          const Duration(seconds: 20),
          onTimeout: () => throw TimeoutException(
            'Timed out while decoding asset: $assetPath',
          ),
        );

    ui.Image? image;

    try {
      // Stage 3: Get the first frame.
      final ui.FrameInfo frameInfo = await codec.getNextFrame().timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw TimeoutException(
          'Timed out while reading image frame: $assetPath',
        ),
      );

      image = frameInfo.image;

      expect(image.width, kFootImageWidth.toInt());
      expect(image.height, kFootImageHeight.toInt());
    } finally {
      image?.dispose();
      codec.dispose();
    }
  });
}
