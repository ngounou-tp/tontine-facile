import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tontinefacile/app/theme.dart';
import 'package:tontinefacile/shared/widgets/aurora.dart';

void main() {
  testWidgets("les lueurs de l'en-tête ne débordent pas sur la page", (tester) async {
    final cle = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: cle,
      child: MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => AuroraHorloge(child: child!),
        home: Scaffold(
          appBar: AppBar(flexibleSpace: const AuroraEnTete(), title: const Text('Tontine')),
          body: ListView(children: const [SizedBox(height: 150, child: ColoredBox(color: AppColors.surface))]),
        ),
      ),
    ));
    await tester.pump(const Duration(seconds: 3));
    late int pixel;
    await tester.runAsync(() async {
      final image = await (cle.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      final octets = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      pixel = octets.getUint32((100 * image.width + 60) * 4);
    });
    expect(pixel, 0xFFFFFFFF, reason: 'la carte blanche sous l’en-tête doit rester blanche');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('mouvements réduits : le fond reste fixe', (tester) async {
    late ValueListenable<double> temps;
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: AuroraHorloge(
        child: Builder(builder: (context) {
          temps = AuroraHorloge.of(context)!;
          return const SizedBox();
        }),
      ),
    ));
    await tester.pump(const Duration(seconds: 5));
    expect(temps.value, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
