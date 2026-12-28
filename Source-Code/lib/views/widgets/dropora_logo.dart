import 'package:dropora/core/constants/app_constants.dart';
import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Vector Dropora brand mark painted with gradients from [AppColors].
class DroporaLogo extends StatelessWidget {
  const DroporaLogo({
    super.key,
    this.size = 72,
    this.showWordmark = false,
    this.wordmarkStyle,
  });

  final double size;
  final bool showWordmark;
  final TextStyle? wordmarkStyle;

  @override
  Widget build(BuildContext context) {
    final mark = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DroporaLogoPainter(),
      ),
    );

    if (!showWordmark) return mark;

    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(height: AppSpacing.md),
        Text(
          AppConstants.appName,
          style: wordmarkStyle ??
              theme.textTheme.displaySmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
        ),
      ],
    );
  }
}

class _DroporaLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = Radius.circular(size.width * 0.26);
    final badgeRRect = RRect.fromRectAndRadius(rect, radius);

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.primary,
          AppColors.secondary,
        ],
      ).createShader(rect);

    canvas.drawRRect(badgeRRect, bgPaint);

    // Inner subtle highlight border
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.02
      ..color = Colors.white.withValues(alpha: 0.22);
    canvas.drawRRect(badgeRRect.deflate(size.width * 0.01), borderPaint);

    // Teardrop glyph
    final cx = size.width * 0.5;
    final topY = size.height * 0.21;
    final bottomY = size.height * 0.77;
    final dropWidth = size.width * 0.24;

    final dropPath = Path()
      ..moveTo(cx, topY)
      ..cubicTo(
        cx + dropWidth * 0.3,
        topY + (bottomY - topY) * 0.25,
        cx + dropWidth,
        bottomY - (bottomY - topY) * 0.34,
        cx + dropWidth,
        bottomY - (bottomY - topY) * 0.22,
      )
      ..arcToPoint(
        Offset(cx - dropWidth, bottomY - (bottomY - topY) * 0.22),
        radius: Radius.circular(dropWidth),
      )
      ..cubicTo(
        cx - dropWidth,
        bottomY - (bottomY - topY) * 0.34,
        cx - dropWidth * 0.3,
        topY + (bottomY - topY) * 0.25,
        cx,
        topY,
      )
      ..close();

    canvas.drawPath(dropPath, Paint()..color = Colors.white);

    // Inner gloss dot for depth
    final dotPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.25);
    canvas.drawCircle(
      Offset(cx - dropWidth * 0.28, bottomY - dropWidth * 0.95),
      size.width * 0.045,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
