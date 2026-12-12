import 'package:flutter/widgets.dart';

/// A scroll controller whose mouse-wheel steps glide instead of jumping.
///
/// Flutter web moves the page by a whole wheel step (about 100 px) in one
/// frame, where browsers animate it. Small steps, which come from trackpads,
/// still move the page directly so it keeps up with the fingers.
class WheelScrollController extends ScrollController {
  @override
  ScrollPosition createScrollPosition(ScrollPhysics physics,
          ScrollContext context, ScrollPosition? oldPosition) =>
      _WheelScrollPosition(
          physics: physics, context: context, oldPosition: oldPosition);
}

class _WheelScrollPosition extends ScrollPositionWithSingleContext {
  _WheelScrollPosition(
      {required super.physics, required super.context, super.oldPosition});

  // ponytail: a step this big is taken to be a wheel notch, not a trackpad.
  // If trackpads feel floaty, read PointerScrollEvent.kind in a Listener.
  static const _wheelStep = 40.0;
  static const _glide = Duration(milliseconds: 220);

  /// Where the running glide ends, so quick notches add up.
  double? _target;

  @override
  void pointerScroll(double delta) {
    final reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context.storageContext) ?? false;
    if (delta.abs() < _wheelStep || reduceMotion) {
      _target = null;
      super.pointerScroll(delta);
      return;
    }
    final gliding = activity is DrivenScrollActivity && _target != null;
    final target = ((gliding ? _target! : pixels) + delta)
        .clamp(minScrollExtent, maxScrollExtent);
    if (target == pixels) return;
    _target = target;
    animateTo(target, duration: _glide, curve: Curves.easeOutCubic);
  }
}
