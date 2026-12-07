import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/phase/widgets/phase_overview_card.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('rounded outline remains visible above the image for each status', (tester) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      const Rect.fromLTWH(0, 0, 32, 32),
      Paint()..color = Colors.white,
    );
    final png = await tester.runAsync(() async {
      final source = await recorder.endRecording().toImage(32, 32);
      final bytes = await source.toByteData(format: ui.ImageByteFormat.png);
      source.dispose();
      return bytes;
    });

    for (final status in PhasePreviewStatus.values) {
      await tester.pumpApp(
        Center(
          child: SizedBox(
            width: 300,
            child: RepaintBoundary(
              key: const ValueKey('outline'),
              child: PhaseOverviewCard(
                number: 1,
                title: 'Phase',
                subtitle: '',
                status: status,
                image: MemoryImage(png!.buffer.asUint8List()),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final finder = find.byKey(const ValueKey('outline'));
      final borderColor = Theme.of(tester.element(finder)).colorScheme.outlineVariant;
      final boundary = tester.renderObject<RenderRepaintBoundary>(finder);
      final result = await tester.runAsync(() async {
        final rendered = await boundary.toImage();
        final bytes = (await rendered.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint8List();
        final top = (rendered.width ~/ 2) * 4;
        final bottom = ((rendered.height - 1) * rendered.width + rendered.width ~/ 2) * 4;
        final pixels = (bytes[3], bytes[top], bytes[top + 1], bytes[top + 2], bytes[bottom], bytes[bottom + 1], bytes[bottom + 2]);
        rendered.dispose();
        return pixels;
      });
      final (cornerAlpha, topR, topG, topB, bottomR, bottomG, bottomB) = result!;
      expect(cornerAlpha, 0, reason: '$status should clip the corner');
      for (final rgb in [(topR, topG, topB), (bottomR, bottomG, bottomB)]) {
        expect(rgb.$1, closeTo((borderColor.r * 255).round(), 2), reason: '$status border red');
        expect(rgb.$2, closeTo((borderColor.g * 255).round(), 2), reason: '$status border green');
        expect(rgb.$3, closeTo((borderColor.b * 255).round(), 2), reason: '$status border blue');
      }
    }
  });

  testWidgets('background remains visible while providing text contrast', (tester) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      const Rect.fromLTWH(0, 0, 32, 32),
      Paint()..color = Colors.white,
    );
    final png = await tester.runAsync(() async {
      final source = await recorder.endRecording().toImage(32, 32);
      final bytes = await source.toByteData(format: ui.ImageByteFormat.png);
      source.dispose();
      return bytes;
    });

    await tester.pumpApp(
      Center(
        child: SizedBox(
          width: 300,
          child: RepaintBoundary(
            key: const ValueKey('card'),
            child: PhaseOverviewCard(
              number: 1,
              title: 'Phase',
              subtitle: 'Completed',
              status: PhasePreviewStatus.completed,
              image: MemoryImage(png!.buffer.asUint8List()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('card')));
    final result = await tester.runAsync(() async {
      final rendered = await boundary.toImage();
      final pixels = (await rendered.toByteData())!.buffer.asUint8List();
      final left = pixels[(10 * rendered.width + 20) * 4];
      final right = pixels[(10 * rendered.width + rendered.width - 20) * 4];
      rendered.dispose();
      return (left, right);
    });
    final (left, right) = result!;
    expect(left, lessThan(right));
    expect(right, greaterThan(80));
    expect(right, lessThan(220));
    expect(tester.takeException(), isNull);
  });
}
