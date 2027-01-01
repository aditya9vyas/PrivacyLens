import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'detect.dart';

enum Tool { rectangle, oval, brush }

// Connecting the circles keeps fast pointer movements from leaving gaps.
void extendBrush(Path path, Offset a, Offset b, double r) {
  final d = b - a;
  if (d.distance > 0) {
    final n = Offset(-d.dy, d.dx) * (r / d.distance);
    path.addPolygon([a + n, a - n, b - n, b + n], true);
  }
  path.addOval(Rect.fromCircle(center: b, radius: r));
}

class Redactions extends CustomPainter {
  Redactions(this.image, this.masks, {this.preview = true});
  final ui.Image image;
  final List<Mask> masks;
  final bool preview;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / image.width, size.height / image.height);
    canvas.drawImage(
      image,
      Offset.zero,
      Paint()..filterQuality = FilterQuality.medium,
    );
    for (final m in masks) {
      if (!m.active) {
        if (preview) {
          canvas.drawPath(
            m.path ?? (Path()..addRect(m.rect)),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2 * image.width / size.width
              ..color = const Color(0xff9767ff),
          );
        }
        continue;
      }
      if (!m.blur) continue;
      canvas.save();
      if (m.path == null) {
        canvas.clipRect(m.rect);
      } else {
        canvas.clipPath(m.path!);
      }
      canvas.drawImage(
        image,
        Offset.zero,
        Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: m.strength,
            sigmaY: m.strength,
            tileMode: TileMode.clamp,
          ),
      );
      canvas.restore();
    }
    // Always draw opaque masks last, even if a blur overlaps them.
    for (final m in masks.where((m) => m.active && !m.blur)) {
      if (m.path != null) {
        canvas.drawPath(m.path!, Paint());
      } else {
        final r = m.rect;
        canvas.drawRect(
          Rect.fromLTRB(
            r.left.floorToDouble(),
            r.top.floorToDouble(),
            r.right.ceilToDouble(),
            r.bottom.ceilToDouble(),
          ),
          Paint()..isAntiAlias = false,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(Redactions oldDelegate) => true;
}
