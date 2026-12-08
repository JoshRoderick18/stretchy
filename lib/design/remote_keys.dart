import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

abstract final class RemoteKeys {
  static final confirm = {
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.gameButtonA,
    LogicalKeyboardKey.space,
  };

  static final playPause = {
    LogicalKeyboardKey.mediaPlayPause,
    LogicalKeyboardKey.mediaPlay,
    LogicalKeyboardKey.mediaPause,
  };

  static final next = {
    LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.mediaTrackNext,
    LogicalKeyboardKey.mediaFastForward,
  };

  static final previous = {
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.mediaTrackPrevious,
    LogicalKeyboardKey.mediaRewind,
  };
}

class HeldConfirmGuard extends StatelessWidget {
  const HeldConfirmGuard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) {
        final heldConfirm = event is KeyRepeatEvent && RemoteKeys.confirm.contains(event.logicalKey);
        return heldConfirm ? KeyEventResult.handled : KeyEventResult.ignored;
      },
      child: child,
    );
  }
}
