// 🎨 Draws the Gourmet Elite logo and saves it as PNG files.
// Run it with:   flutter test tool/generate_logo.dart
//
// It creates:
//   assets/logo/logo.png             full icon (dark background)
//   assets/logo/logo_foreground.png  transparent, smaller (Android adaptive icon)
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const Color navyLight = Color(0xFF1B2433);
const Color navyDark = Color(0xFF0D0F14);
const Color goldLight = Color(0xFFFFD77A);
const Color goldMid = Color(0xFFE5A93C);
const Color goldDark = Color(0xFFC58B2A);

void main() {
  testWidgets('generate logo', (tester) async {
    await tester.runAsync(() async {
      Directory('assets/logo').createSync(recursive: true);
      await _save('assets/logo/logo.png', background: true, scale: 1.0);
      await _save(
        'assets/logo/logo_foreground.png',
        background: false,
        scale: 0.62,
      );
    });
  });
}

Future<void> _save(
  String path, {
  required bool background,
  required double scale,
}) async {
  const double size = 1024;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);

  if (background) _paintBackground(canvas, size);

  // the emblem is drawn on a 1024 grid, then scaled around the center
  canvas.save();
  canvas.translate(size / 2, size / 2);
  canvas.scale(scale);
  canvas.translate(-size / 2, -size / 2);
  _paintEmblem(canvas, size);
  canvas.restore();

  final image = await recorder.endRecording().toImage(
    size.toInt(),
    size.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
}

Paint _gold(Rect bounds) => Paint()
  ..shader = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, goldMid, goldDark],
  ).createShader(bounds);

void _paintBackground(Canvas canvas, double size) {
  final rect = Rect.fromLTWH(0, 0, size, size);
  canvas.drawRect(
    rect,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.2, -0.3),
        radius: 0.95,
        colors: [navyLight, navyDark],
      ).createShader(rect),
  );
}

void _paintEmblem(Canvas canvas, double size) {
  final c = Offset(size / 2, size / 2);
  final all = Rect.fromLTWH(0, 0, size, size);

  // ◯ soft glow + double gold ring
  canvas.drawCircle(
    c,
    392,
    Paint()
      ..color = goldMid.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 40
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
  );
  canvas.drawCircle(
    c,
    392,
    _gold(all)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16,
  );
  canvas.drawCircle(
    c,
    356,
    _gold(all)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4,
  );

  // 🍽 cloche (serving dome)
  const double baseY = 600;
  const double left = 292;
  const double right = 732;
  final dome = Path()
    ..moveTo(left, baseY)
    ..cubicTo(left, 430, 400, 352, 512, 352)
    ..cubicTo(624, 352, right, 430, right, baseY)
    ..close();
  canvas.drawPath(dome, _gold(dome.getBounds()));

  // light reflection on the dome
  canvas.drawPath(
    Path()
      ..moveTo(352, 560)
      ..cubicTo(352, 470, 410, 418, 470, 400),
    Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round,
  );

  // knob on top
  canvas.drawCircle(
    const Offset(512, 330),
    30,
    _gold(Rect.fromCircle(center: const Offset(512, 330), radius: 30)),
  );

  // plate
  final plate = RRect.fromRectAndRadius(
    const Rect.fromLTRB(240, 614, 784, 652),
    const Radius.circular(19),
  );
  canvas.drawRRect(plate, _gold(plate.outerRect));

  // small base under the plate
  final foot = RRect.fromRectAndRadius(
    const Rect.fromLTRB(430, 666, 594, 690),
    const Radius.circular(12),
  );
  canvas.drawRRect(foot, _gold(foot.outerRect));

  // ✦ sparkles
  _sparkle(canvas, const Offset(742, 330), 44);
  _sparkle(canvas, const Offset(296, 380), 24);
  _sparkle(canvas, const Offset(512, 760), 30);
}

void _sparkle(Canvas canvas, Offset center, double r) {
  final path = Path();
  for (int i = 0; i < 8; i++) {
    final angle = i * math.pi / 4 - math.pi / 2;
    final radius = i.isEven ? r : r * 0.28;
    final p = center + Offset(math.cos(angle), math.sin(angle)) * radius;
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  path.close();
  canvas.drawPath(path, Paint()..color = goldLight);
}
