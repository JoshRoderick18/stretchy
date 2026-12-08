import 'package:flutter/widgets.dart';

import 'palette.dart';

class DesignCanvas extends StatelessWidget {
  const DesignCanvas({super.key, required this.child});

  static const size = Size(960, 540);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Palette.skyTop, Palette.skyBottom],
        ),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox.fromSize(size: size, child: child),
        ),
      ),
    );
  }
}
