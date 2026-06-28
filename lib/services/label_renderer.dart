import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LabelRenderer {
  static const int canvasWidth = 696;

  static const double _padX = 26;
  static const double _topPad = 22;

  // Logo target (keep your current size)
  static const int _logoTargetWidth = 598;

  static Future<Uint8List> renderPng({
    required String name,
    String? dayLabel, // ✅ NEW (optional)
    required List<String> lines,
    Uint8List? logoBytes,
    String? logoAssetPath,
  }) async {
    if ((logoBytes == null || logoBytes.isEmpty) &&
        logoAssetPath != null &&
        logoAssetPath.trim().isNotEmpty) {
      try {
        final data = await rootBundle.load(logoAssetPath);
        logoBytes = data.buffer.asUint8List();
      } catch (_) {
        logoBytes = null;
      }
    }

    return render(
      name: name,
      dayLabel: dayLabel,
      lines: lines,
      logoBytes: logoBytes,
    );
  }

  static Future<Uint8List> render({
    required String name,
    String? dayLabel,
    required List<String> lines,
    Uint8List? logoBytes,
  }) async {
    final cleanName = name.trim();
    final cleanDay = (dayLabel ?? '').trim();
    final cleanLines =
        lines.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    const double provisionalHeight = 1800;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, canvasWidth.toDouble(), provisionalHeight),
      Paint()..color = Colors.white,
    );

    double y = _topPad;

    // ─────────────────────────────────────────
    // LOGO (red-tinted)
    // ─────────────────────────────────────────
    if (logoBytes != null && logoBytes.isNotEmpty) {
      final codec = await ui.instantiateImageCodec(
        logoBytes,
        targetWidth: _logoTargetWidth,
      );
      final frame = await codec.getNextFrame();
      final img = frame.image;

      final x = (canvasWidth - img.width) / 2.0;

      final paint = Paint()
        ..colorFilter = const ColorFilter.mode(
          Colors.red,
          BlendMode.srcIn,
        );

      canvas.drawImage(img, Offset(x, y), paint);
      y += img.height + 18;
    }

    // ─────────────────────────────────────────
    // NAME (big, centered)
    // ─────────────────────────────────────────
    y += _drawText(
      canvas,
      cleanName,
      y,
      fontSize: 90,
      fontWeight: FontWeight.w700,
      align: TextAlign.center,
      maxWidth: canvasWidth - _padX * 2,
    );

    y += 18;

    // Separator
    canvas.drawRect(
      Rect.fromLTWH(_padX, y, canvasWidth - _padX * 2, 3),
      Paint()..color = Colors.black,
    );
    y += 14;

    // ─────────────────────────────────────────
    // DAY LABEL (UNDER separator, left aligned)
    // ─────────────────────────────────────────
    if (cleanDay.isNotEmpty) {
      y += _drawText(
        canvas,
        cleanDay,
        y,
        fontSize: 40, // readable, but not competing with name
        fontWeight: FontWeight.w800,
        align: TextAlign.left,
        maxWidth: canvasWidth - _padX * 2,
      );
      y += 8;
    } else {
      y += 6;
    }

    // ─────────────────────────────────────────
    // ORDER LINES (+50%)
    // ─────────────────────────────────────────
    for (final line in cleanLines) {
      y += _drawText(
        canvas,
        line,
        y,
        fontSize: 51,
        fontWeight: FontWeight.w800,
        align: TextAlign.left,
        maxWidth: canvasWidth - _padX * 2,
      );
      y += 10;
    }

    y += 24;

    final picture = recorder.endRecording();
    final image = await picture.toImage(canvasWidth, y.ceil());

    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }

  static double _drawText(
    Canvas canvas,
    String text,
    double y, {
    required double fontSize,
    required FontWeight fontWeight,
    required TextAlign align,
    required double maxWidth,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          fontFamily: 'Poppins',
          color: Colors.black,
          height: 1.05,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: align,
      maxLines: null,
    );

    tp.layout(maxWidth: maxWidth);

    final x = align == TextAlign.center
        ? (canvasWidth - tp.width) / 2.0
        : _padX;

    tp.paint(canvas, Offset(x, y));
    return tp.height + 4;
  }
}
