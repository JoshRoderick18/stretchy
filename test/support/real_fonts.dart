import 'dart:io';

import 'package:flutter/services.dart';

Future<void> loadRealFonts() async {
  await _load('Nunito', File('assets/fonts/Nunito-Variable.ttf'));
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    await _load(
      'MaterialIcons',
      File('$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'),
    );
  }
}

Future<void> _load(String family, File file) async {
  if (!file.existsSync()) {
    return;
  }
  final loader = FontLoader(family)..addFont(_bytesOf(file));
  await loader.load();
}

Future<ByteData> _bytesOf(File file) async {
  return ByteData.sublistView(await file.readAsBytes());
}
