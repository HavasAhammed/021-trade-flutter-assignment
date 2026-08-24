import 'package:flutter/material.dart';
import '../../features/market/domain/stock.dart';
import '../constants/app_colors.dart';

class FlashContainer extends StatefulWidget {
  final PriceDirection direction;
  final double currentPrice;
  final Widget child;
  final BorderRadius? borderRadius;

  const FlashContainer({
    super.key,
    required this.direction,
    required this.currentPrice,
    required this.child,
    this.borderRadius,
  });

  @override
  State<FlashContainer> createState() => _FlashContainerState();
}

class _FlashContainerState extends State<FlashContainer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;
  Color _flashColor = Colors.transparent;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _colorAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.transparent,
    ).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant FlashContainer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.currentPrice != oldWidget.currentPrice) {
      if (widget.direction == PriceDirection.up) {
        _flashColor = AppColors.positiveGreen.withValues(alpha: 0.25);
      } else if (widget.direction == PriceDirection.down) {
        _flashColor = AppColors.negativeRed.withValues(alpha: 0.25);
      } else {
        _flashColor = Colors.transparent;
      }

      if (_flashColor != Colors.transparent) {
        _colorAnimation = ColorTween(
          begin: _flashColor,
          end: Colors.transparent,
        ).animate(CurvedAnimation(
          parent: _controller,
          curve: Curves.easeOut,
        ));

        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            color: _colorAnimation.value ?? Colors.transparent,
            borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
          ),
          child: widget.child,
        );
      },
    );
  }
}
