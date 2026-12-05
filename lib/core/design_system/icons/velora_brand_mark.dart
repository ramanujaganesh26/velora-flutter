import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';

/// Minimal, original geometric Velora emblem rendered via [CustomPainter].
///
/// Consists of two chamfered precision ribbons forming an architectural "V"
/// vault mark. Supports standalone or badged presentations.
class VeloraBrandMark extends StatelessWidget {
  const VeloraBrandMark({
    super.key,
    this.size = 36,
    this.badged = false,
    this.onDark = false,
  });

  final double size;
  final bool badged;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    if (badged) {
      return Semantics(
        label: 'Valence logo',
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: c.cardVesselBackground,
            borderRadius: BorderRadius.circular(size * 0.26),
            border: Border.all(
              color: c.isDarkBadgeBorder,
              width: 1,
            ),
          ),
          padding: EdgeInsets.all(size * 0.22),
          child: CustomPaint(
            painter: _VeloraMarkPainter(
              leftColor: Colors.white,
              rightColor: const Color(0xFFA39BFF),
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: 'Velora logo',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _VeloraMarkPainter(
            leftColor: onDark ? Colors.white : c.primaryText,
            rightColor: onDark ? const Color(0xFFA39BFF) : c.primary,
          ),
        ),
      ),
    );
  }
}

extension on AppColors {
  Color get isDarkBadgeBorder =>
      (brightness == Brightness.dark)
          ? const Color(0xFF2C3545)
          : const Color(0xFF283344);
}

class _VeloraMarkPainter extends CustomPainter {
  const _VeloraMarkPainter({
    required this.leftColor,
    required this.rightColor,
  });

  final Color leftColor;
  final Color rightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Path leftRibbon = Path()
      ..moveTo(w * 0.08, h * 0.10)
      ..lineTo(w * 0.35, h * 0.10)
      ..lineTo(w * 0.56, h * 0.72)
      ..lineTo(w * 0.43, h * 0.92)
      ..close();

    final Path rightRibbon = Path()
      ..moveTo(w * 0.50, h * 0.54)
      ..lineTo(w * 0.65, h * 0.10)
      ..lineTo(w * 0.92, h * 0.10)
      ..lineTo(w * 0.57, h * 0.92)
      ..lineTo(w * 0.43, h * 0.92)
      ..close();

    canvas.drawPath(
      leftRibbon,
      Paint()
        ..color = leftColor
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
    canvas.drawPath(
      rightRibbon,
      Paint()
        ..color = rightColor
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _VeloraMarkPainter oldDelegate) {
    return oldDelegate.leftColor != leftColor ||
        oldDelegate.rightColor != rightColor;
  }
}

/// Clean typographic Velora wordmark paired with [VeloraBrandMark].
class VeloraWordmark extends StatelessWidget {
  const VeloraWordmark({
    super.key,
    this.iconSize = 28,
    this.badged = true,
    this.fontSize = 20,
  });

  final double iconSize;
  final bool badged;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final t = context.typography;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        VeloraBrandMark(size: iconSize, badged: badged),
        const SizedBox(width: 10),
        Text(
          'Valence',
          style: t.sectionHeading.copyWith(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            fontVariations: const <FontVariation>[FontVariation.weight(700)],
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }
}
