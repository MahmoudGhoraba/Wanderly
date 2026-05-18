import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class CustomMarkerHelper {
  static Future<BitmapDescriptor> getCustomMarker(String category) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    
    // Canvas dimensions to fit teardrop pin shape
    const double width = 120.0;
    const double height = 150.0;
    const double cx = width / 2;
    const double cy = width / 2; // Keep circle centered in the upper square region
    
    // Create combined outer path (circle + downward pointer triangle)
    final Path outerCircle = Path()..addOval(Rect.fromCircle(center: const Offset(cx, cy), radius: 48)); // Outer radius: 48
    final Path outerTriangle = Path()
      ..moveTo(cx - 32, 92)
      ..lineTo(cx, 138) // Tip points down to y = 138
      ..lineTo(cx + 32, 92)
      ..close();
    final Path outerPath = Path.combine(PathOperation.union, outerCircle, outerTriangle);
    
    // 1. Draw smooth combined drop shadow
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.25)
      ..maskFilter = const MaskFilter.blur(ui.BlurStyle.normal, 6);
    
    canvas.save();
    canvas.translate(0, 4); // Shadow offset down
    canvas.drawPath(outerPath, shadowPaint);
    canvas.restore();

    // 2. Draw outer white border shape
    final Paint borderPaint = Paint()..color = Colors.white;
    canvas.drawPath(outerPath, borderPaint);

    // Create combined inner green path (slightly smaller to form a perfect border)
    final Path innerCircle = Path()..addOval(Rect.fromCircle(center: const Offset(cx, cy), radius: 42)); // Inner radius: 42 (6px border margin)
    final Path innerTriangle = Path()
      ..moveTo(cx - 26, 90)
      ..lineTo(cx, 130) // Inner tip points down to y = 130
      ..lineTo(cx + 26, 90)
      ..close();
    final Path innerPath = Path.combine(PathOperation.union, innerCircle, innerTriangle);

    // 3. Draw inner vibrant green shape
    final Paint greenPaint = Paint()..color = const Color(0xFF00C853);
    canvas.drawPath(innerPath, greenPaint);

    // 4. Draw emoji in center of circle
    final String emoji = _getEmoji(category);
    final TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: emoji,
      style: const TextStyle(fontSize: 38), // Standardize to fit inside inner circle
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(cx - textPainter.width / 2, cy - textPainter.height / 2 - 2),
    );

    final ui.Image image = await pictureRecorder.endRecording().toImage(width.toInt(), height.toInt());
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) return BitmapDescriptor.defaultMarker;
    return BitmapDescriptor.fromBytes(data.buffer.asUint8List());
  }

  static String _getEmoji(String category) {
    switch (category.toLowerCase()) {
      case 'outdoor':
        return '🌲';
      case 'historic':
        return '🏛️';
      case 'restaurants':
        return '🍔';
      case 'parks':
        return '🌳';
      case 'adventure':
        return '🧗';
      case 'landmarks':
        return '📍';
      case 'nature':
        return '🏔️';
      default:
        return '🗺️';
    }
  }
}
