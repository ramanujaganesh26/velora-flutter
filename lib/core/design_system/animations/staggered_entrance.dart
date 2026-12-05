import 'package:material_ui/material_ui.dart';

import '../tokens/app_motion.dart';

/// Subtle staggered entrance transition that respects reduced-motion settings.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.delayPerStep = const Duration(milliseconds: 45),
    this.offsetY = 12,
  });

  final Widget child;
  final int index;
  final Duration delayPerStep;
  final double offsetY;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _opacity;
  Animation<Offset>? _slide;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (AppMotion.reduceMotion(context)) {
      return;
    }

    final AnimationController controller = AnimationController(
      vsync: this,
      duration: AppMotion.component,
    );
    _controller = controller;
    final CurvedAnimation curved = CurvedAnimation(
      parent: controller,
      curve: AppMotion.easeOut,
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(curved);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY),
      end: Offset.zero,
    ).animate(curved);

    final int clampedIndex = widget.index.clamp(0, 8);
    final Duration delay = widget.delayPerStep * clampedIndex;
    if (delay == Duration.zero) {
      controller.forward();
    } else {
      Future<void>.delayed(delay, () {
        if (mounted) controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null || _opacity == null || _slide == null) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? child) {
        return Opacity(
          opacity: _opacity!.value,
          child: Transform.translate(
            offset: _slide!.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
