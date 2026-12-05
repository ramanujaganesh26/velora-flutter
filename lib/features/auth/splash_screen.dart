import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components/components.dart';
import '../../core/services/auth_service.dart';

/// Minimal animated splash screen establishing the Velora brand mark and wordmark.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.authService,
  });

  final AuthSessionService authService;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.page,
    );
    final CurvedAnimation curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.easeOut,
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _scale = Tween<double>(begin: 0.94, end: 1.0).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled) return;
    _scheduled = true;

    final bool reduce = AppMotion.reduceMotion(context);
    if (reduce) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }

    Future<void>.delayed(
      reduce ? const Duration(milliseconds: 250) : const Duration(milliseconds: 1100),
      () {
        if (mounted) {
          widget.authService.finishSplash();
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
              return Opacity(
                opacity: _opacity.value,
                child: Transform.scale(
                  scale: _scale.value,
                  child: child,
                ),
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const VeloraBrandMark(size: 68, badged: true),
                const SizedBox(height: AppSpacing.s20),
                Text(
                  'Valence',
                  style: t.largeTitle.copyWith(letterSpacing: -0.8),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  'Calm, deliberate personal finance',
                  style: t.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
