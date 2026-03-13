import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ScrollReveal extends StatefulWidget {
  const ScrollReveal({
    super.key,
    required this.child,
    required this.offsetListenable,
    required this.isScrollingDownListenable,
    this.distance = 24,
    this.duration = const Duration(milliseconds: 280),
    this.curve = Curves.easeOutCubic,
  });

  final Widget child;
  final ValueListenable<double> offsetListenable;
  final ValueListenable<bool> isScrollingDownListenable;
  final double distance;
  final Duration duration;
  final Curve curve;

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal> {
  final GlobalKey _childKey = GlobalKey();
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    widget.offsetListenable.addListener(_scheduleVisibilityCheck);
    widget.isScrollingDownListenable.addListener(_scheduleVisibilityCheck);
    WidgetsBinding.instance.addPostFrameCallback((_) => _evaluateVisibility());
  }

  @override
  void didUpdateWidget(covariant ScrollReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.offsetListenable != widget.offsetListenable) {
      oldWidget.offsetListenable.removeListener(_scheduleVisibilityCheck);
      widget.offsetListenable.addListener(_scheduleVisibilityCheck);
    }
    if (oldWidget.isScrollingDownListenable !=
        widget.isScrollingDownListenable) {
      oldWidget.isScrollingDownListenable.removeListener(
        _scheduleVisibilityCheck,
      );
      widget.isScrollingDownListenable.addListener(_scheduleVisibilityCheck);
    }
  }

  @override
  void dispose() {
    widget.offsetListenable.removeListener(_scheduleVisibilityCheck);
    widget.isScrollingDownListenable.removeListener(_scheduleVisibilityCheck);
    super.dispose();
  }

  void _scheduleVisibilityCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _evaluateVisibility());
  }

  void _evaluateVisibility() {
    if (!mounted) {
      return;
    }

    final currentContext = _childKey.currentContext;
    if (currentContext == null) {
      return;
    }

    final renderObject = currentContext.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return;
    }

    final viewportHeight = MediaQuery.sizeOf(currentContext).height;
    final top = renderObject.localToGlobal(Offset.zero).dy;
    final bottom = top + renderObject.size.height;
    final shouldReveal =
        bottom > viewportHeight * 0.08 && top < viewportHeight * 0.92;

    if (shouldReveal != _isVisible) {
      setState(() {
        _isVisible = shouldReveal;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: widget.isScrollingDownListenable,
      builder: (context, isScrollingDown, _) {
        final hiddenYOffset = isScrollingDown
            ? widget.distance
            : -widget.distance;

        return AnimatedOpacity(
          duration: widget.duration,
          curve: widget.curve,
          opacity: _isVisible ? 1 : 0,
          child: AnimatedSlide(
            duration: widget.duration,
            curve: widget.curve,
            offset: _isVisible ? Offset.zero : Offset(0, hiddenYOffset / 180),
            child: RepaintBoundary(key: _childKey, child: widget.child),
          ),
        );
      },
    );
  }
}
