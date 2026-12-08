import 'package:flutter/widgets.dart';

class MotionPreservingBinding extends WidgetsFlutterBinding {
  static MotionPreservingBinding? _instance;

  static void ensureInitialized() {
    _instance ??= MotionPreservingBinding();
  }

  @override
  bool get disableAnimations => false;
}
