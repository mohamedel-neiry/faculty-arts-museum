import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

import '../../theme/app_palette.dart';

/// A QR code for [data] (an artifact's permanent address).
///
/// Always dark modules on a light tile with the standard four-module quiet
/// zone, whatever the theme: inverted or low-contrast codes do not scan
/// reliably. The code is a picture for screen readers, labelled with
/// [semanticLabel].
class ArtifactQrCode extends StatelessWidget {
  const ArtifactQrCode({super.key, required this.data, required this.semanticLabel, this.size = 132});

  final String data;
  final String semanticLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final QrImage image = QrImage(
      QrCode(payload: QrPayload.fromString(data), errorCorrectLevel: QrErrorCorrectLevel.medium),
    );
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _QrPainter(image, data)),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.image, this.data);

  final QrImage image;

  /// Compared in [shouldRepaint]: the same address paints the same code.
  final String data;

  static const int _quietZone = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final int count = image.moduleCount + _quietZone * 2;
    // Whole device-independent pixels per module keep the edges crisp.
    final double module = (size.shortestSide / count).floorToDouble().clamp(1.0, double.infinity);
    final double extent = module * count;
    final Offset origin = Offset((size.width - extent) / 2, (size.height - extent) / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(origin & Size.square(extent), Radius.circular(module * 1.5)),
      Paint()..color = AppPalette.glassWhite,
    );
    final Path path = Path();
    for (int row = 0; row < image.moduleCount; row++) {
      for (int col = 0; col < image.moduleCount; col++) {
        if (!image.isDark(row, col)) continue;
        path.addRect(Rect.fromLTWH(
          origin.dx + (col + _quietZone) * module,
          origin.dy + (row + _quietZone) * module,
          module,
          module,
        ));
      }
    }
    canvas.drawPath(path, Paint()..color = AppPalette.deepMuseumGreen);
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) => oldDelegate.data != data;
}
