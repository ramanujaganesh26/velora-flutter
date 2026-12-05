import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components/components.dart';
import '../../core/services/auth_service.dart';

/// Concise, typographic 3-step onboarding with custom minimal geometric art.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.authService,
  });

  final AuthSessionService authService;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const List<({String title, String body})> _slides =
      <({String title, String body})>[
    (
      title: 'Clarity across every account',
      body:
          'See checking, savings vaults, and monthly cashflow in one structured view without visual clutter.',
    ),
    (
      title: 'Track cashflow without noise',
      body:
          'Inspect weekly income, category trends, and budget pace with interactive charts built for precision.',
    ),
    (
      title: 'Card controls in one tap',
      body:
          'Freeze cards, adjust monthly limits, and fund savings goals locally with transparent records.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_pageIndex < _slides.length - 1) {
      _pageController.animateToPage(
        _pageIndex + 1,
        duration: AppMotion.resolve(context, AppMotion.page),
        curve: AppMotion.easeOut,
      );
    } else {
      widget.authService.completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final bp = context.breakpoints;

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: bp.horizontalPadding,
                vertical: AppSpacing.s16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const VeloraWordmark(iconSize: 28, fontSize: 19),
                      AppButton(
                        label: 'Skip',
                        variant: AppButtonVariant.ghost,
                        size: AppButtonSize.compact,
                        onPressed: widget.authService.completeOnboarding,
                      ),
                    ],
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (int i) => setState(() => _pageIndex = i),
                      itemBuilder: (BuildContext context, int index) {
                        final slide = _slides[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.s24,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Container(
                                height: 200,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: c.surface,
                                  borderRadius: AppRadius.featuredRadius,
                                  border: Border.all(color: c.border),
                                ),
                                padding: const EdgeInsets.all(AppSpacing.s24),
                                child: CustomPaint(
                                  painter: _OnboardingGeometryPainter(
                                    step: index,
                                    accent: c.primary,
                                    subtle: c.primarySubtle,
                                    line: c.border,
                                    ink: c.primaryText,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s32),
                              Text(slide.title, style: t.largeTitle),
                              const SizedBox(height: AppSpacing.s12),
                              Text(
                                slide.body,
                                style: t.bodyLarge.copyWith(
                                  color: c.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Row(
                    children: List<Widget>.generate(_slides.length, (int i) {
                      final bool active = i == _pageIndex;
                      return AnimatedContainer(
                        duration: AppMotion.resolve(context, AppMotion.micro),
                        margin: const EdgeInsets.only(right: AppSpacing.s8),
                        height: 6,
                        width: active ? 28 : 8,
                        decoration: BoxDecoration(
                          color: active ? c.primary : c.border,
                          borderRadius: AppRadius.pillRadius,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.s24),
                  AppButton(
                    label: _pageIndex == _slides.length - 1
                        ? 'Get started'
                        : 'Continue',
                    size: AppButtonSize.large,
                    expand: true,
                    onPressed: _next,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingGeometryPainter extends CustomPainter {
  const _OnboardingGeometryPainter({
    required this.step,
    required this.accent,
    required this.subtle,
    required this.line,
    required this.ink,
  });

  final int step;
  final Color accent;
  final Color subtle;
  final Color line;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final Paint accentPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.fill;

    final Paint subtlePaint = Paint()
      ..color = subtle
      ..style = PaintingStyle.fill;

    if (step == 0) {
      // Layered account ledger architecture
      for (int i = 0; i < 3; i++) {
        final double dy = 18.0 + i * 36.0;
        final RRect r = RRect.fromRectAndRadius(
          Rect.fromLTWH(16.0 + i * 12, dy, size.width - 32 - i * 24, 30),
          const Radius.circular(10),
        );
        canvas.drawRRect(r, i == 0 ? subtlePaint : Paint()..color = Colors.transparent);
        canvas.drawRRect(r, stroke);
      }
      canvas.drawCircle(Offset(size.width - 34, 33), 6, accentPaint);
    } else if (step == 1) {
      // Precision ascending bars
      final List<double> heights = <double>[0.35, 0.55, 0.45, 0.78, 0.92];
      final double slot = (size.width - 32) / heights.length;
      for (int i = 0; i < heights.length; i++) {
        final double h = (size.height - 24) * heights[i];
        final RRect bar = RRect.fromRectAndRadius(
          Rect.fromLTWH(16 + i * slot + 6, size.height - 12 - h, slot - 12, h),
          const Radius.circular(6),
        );
        canvas.drawRRect(bar, i == heights.length - 1 ? accentPaint : subtlePaint);
        canvas.drawRRect(bar, stroke);
      }
    } else {
      // Card & lock precision geometry
      final RRect cardRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(20, 22, size.width - 40, size.height - 44),
        const Radius.circular(16),
      );
      canvas.drawRRect(cardRect, subtlePaint);
      canvas.drawRRect(cardRect, stroke);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(38, 42, 42, 28),
          const Radius.circular(6),
        ),
        accentPaint,
      );
      canvas.drawLine(
        Offset(38, size.height - 48),
        Offset(size.width * 0.65, size.height - 48),
        Paint()
          ..color = ink.withValues(alpha: 0.35)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OnboardingGeometryPainter oldDelegate) {
    return oldDelegate.step != step || oldDelegate.accent != accent;
  }
}
