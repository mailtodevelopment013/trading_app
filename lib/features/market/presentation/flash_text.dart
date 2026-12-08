import 'package:flutter/material.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme.dart';

/// Shows a price and flashes green (up) or red (down) when it changes.
class FlashPrice extends StatefulWidget {
  const FlashPrice({super.key, required this.paise});
  final int paise;

  @override
  State<FlashPrice> createState() => _FlashPriceState();
}

class _FlashPriceState extends State<FlashPrice>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  Color _flash = Colors.transparent;

  @override
  void didUpdateWidget(FlashPrice old) {
    super.didUpdateWidget(old);
    if (widget.paise != old.paise) {
      _flash = widget.paise > old.paise ? kUp : kDown;
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          color: Color.lerp(
            _flash.withValues(alpha: .35),
            Colors.transparent,
            _c.value,
          ),
          child: Text(
            formatPaise(widget.paise),
            style: kNumStyle.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
