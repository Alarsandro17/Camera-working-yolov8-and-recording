import 'package:flutter/material.dart';

class DetectionPainter extends CustomPainter {
  final List<dynamic> detections;
  final double originalWidth;
  final double originalHeight;

  DetectionPainter(
      this.detections, {
        required this.originalWidth,
        required this.originalHeight,
      });

  @override
  void paint(Canvas canvas, Size size) {
    final double scaleX = size.width / originalWidth;
    final double scaleY = size.height / originalHeight;

    final paint = Paint()
      ..color = Colors.redAccent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    for (var d in detections) {
      final box = d['bbox'] as List<dynamic>;
      if (box.length == 4) {
        final rect = Rect.fromLTRB(
          box[0].toDouble() * scaleX,
          box[1].toDouble() * scaleY,
          box[2].toDouble() * scaleX,
          box[3].toDouble() * scaleY,
        );
        canvas.drawRect(rect, paint);

        final label = d['class'] ?? 'obj';
        final conf = (d['score'] ?? 0.0).toStringAsFixed(2);

        final textPainter = TextPainter(
          text: TextSpan(
            text: "$label ($conf)",
            style: const TextStyle(color: Colors.redAccent, fontSize: 14),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(rect.left + 4, rect.top - 18));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
 // saved