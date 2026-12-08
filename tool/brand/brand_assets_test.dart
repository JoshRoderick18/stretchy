import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/design/app_text.dart';
import 'package:stretchy/design/controls.dart';
import 'package:stretchy/design/palette.dart';

import '../../test/support/real_fonts.dart';

const _resFolder = 'android/app/src/main/res';
const _iconCanvas = 192.0;
const _iconSizes = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
const _bannerSize = Size(320, 180);
final _stage = GlobalKey();

const _skyGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Palette.skyTop, Palette.skyBottom],
);

Widget _icon() {
  return Container(
    decoration: BoxDecoration(
      gradient: _skyGradient,
      borderRadius: BorderRadius.circular(_iconCanvas * 0.24),
    ),
    alignment: Alignment.center,
    child: const LogoMark(size: _iconCanvas * 0.72),
  );
}

Widget _banner() {
  return DecoratedBox(
    decoration: const BoxDecoration(gradient: _skyGradient),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const LogoMark(size: 70),
        const SizedBox(width: 14),
        Text('Stretchy', style: AppText.style(52, weight: 900)),
      ],
    ),
  );
}

Future<void> _render(
  WidgetTester tester, {
  required Widget artwork,
  required Size canvas,
  required double pixelRatio,
  required String target,
}) async {
  tester.view.physicalSize = canvas;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(key: _stage, child: artwork),
    ),
  );
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_stage));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(target)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(loadRealFonts);

  testWidgets('renders the launcher icons and the TV banner', (tester) async {
    addTearDown(tester.view.reset);
    for (final MapEntry(key: density, value: pixels) in _iconSizes.entries) {
      await _render(
        tester,
        artwork: _icon(),
        canvas: const Size.square(_iconCanvas),
        pixelRatio: pixels / _iconCanvas,
        target: '$_resFolder/mipmap-$density/ic_launcher.png',
      );
    }
    await _render(
      tester,
      artwork: _banner(),
      canvas: _bannerSize,
      pixelRatio: 1,
      target: '$_resFolder/drawable-xhdpi/tv_banner.png',
    );
  });
}
