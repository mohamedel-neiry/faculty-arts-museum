import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/theme/app_palette.dart';
import 'package:kfs_digital_museum/widgets/collection/artifact_qr_code.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

void main() {
  const String url = 'https://museum.example/artifacts/ART-0005';

  Future<void> pumpCode(WidgetTester tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: RepaintBoundary(
            key: ValueKey('boundary'),
            child: ArtifactQrCode(data: url, semanticLabel: 'QR code for $url', size: 200),
          ),
        ),
      ),
    );
  }

  testWidgets('is one labelled image for screen readers', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await pumpCode(tester);
    expect(find.bySemanticsLabel('QR code for $url'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(ArtifactQrCode)),
      isSemantics(label: 'QR code for $url', isImage: true),
    );
    semantics.dispose();
  });

  testWidgets('paints exactly the modules of the QR code for the address, dark on light', (tester) async {
    await pumpCode(tester);
    final QrImage expected = QrImage(QrCode(payload: QrPayload.fromString(url)));
    final int count = expected.moduleCount + 8; // four-module quiet zone on each side
    final double module = (200 / count).floorToDouble();
    final double origin = (200 - module * count) / 2;

    final image = await tester.runAsync(() async {
      final RenderRepaintBoundary boundary =
          tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('boundary')));
      final ui = await boundary.toImage();
      return ui.toByteData();
    });
    expect(image, isNotNull);
    Color pixel(double x, double y) {
      final int offset = (y.floor() * 200 + x.floor()) * 4;
      return Color.fromARGB(255, image!.getUint8(offset), image.getUint8(offset + 1), image.getUint8(offset + 2));
    }

    int mismatches = 0;
    for (int row = 0; row < expected.moduleCount; row++) {
      for (int col = 0; col < expected.moduleCount; col++) {
        final Color c = pixel(origin + (col + 4.5) * module, origin + (row + 4.5) * module);
        final Color want = expected.isDark(row, col) ? AppPalette.deepMuseumGreen : AppPalette.glassWhite;
        if (c.toARGB32() != want.toARGB32()) mismatches++;
      }
    }
    expect(mismatches, 0);
    // The quiet zone is light.
    expect(pixel(origin + module * 1.5, origin + module * 1.5).toARGB32(), AppPalette.glassWhite.toARGB32());
  });
}
