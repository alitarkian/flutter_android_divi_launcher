import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AlphabetSidebar extends StatefulWidget {
  final ValueChanged<String> onLetterChanged;
  final VoidCallback? onDragEnd;
  final double width;

  const AlphabetSidebar({
    super.key,
    required this.onLetterChanged,
    this.onDragEnd,
    this.width = 120,
  });

  @override
  State<AlphabetSidebar> createState() => _AlphabetSidebarState();
}

class _AlphabetSidebarState extends State<AlphabetSidebar> {
  int _activeIndex = -1;
  double _bubbleY = 0;
  bool _showBubble = false;

  final _columnKey = GlobalKey();

  static const double _sigma = 3.0;
  // حداکثر شیفت به چپ برای حرف active
  static const double _arcShift = 100.0;
  static const double _fsMax = 26.0;
  static const double _fsMin = 13.0;

  double _gaussian(int i) {
    if (_activeIndex < 0) return 0;
    final d = (i - _activeIndex).toDouble();
    return math.exp(-(d * d) / (2 * _sigma * _sigma));
  }

  void _handlePosition(Offset global) {
    final box = _columnKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;

    final local = box.globalToLocal(global);
    final itemH = box.size.height / 26;
    final index = (local.dy / itemH).floor().clamp(0, 25);

    if (index != _activeIndex) {
      HapticFeedback.selectionClick();
      widget.onLetterChanged(String.fromCharCode(65 + index));
    }

    setState(() {
      _activeIndex = index;
      _bubbleY = itemH * index + itemH / 2;
      _showBubble = true;
    });
  }

  void _handleEnd() {
    setState(() {
      _activeIndex = -1;
      _showBubble = false;
    });
    widget.onDragEnd?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _handlePosition(d.globalPosition),
          onTapUp: (_) => _handleEnd(),
          onTapCancel: _handleEnd,
          onVerticalDragStart: (d) => _handlePosition(d.globalPosition),
          onVerticalDragUpdate: (d) => _handlePosition(d.globalPosition),
          onVerticalDragEnd: (_) => _handleEnd(),
          child: SizedBox(
            width: widget.width,
            child: Column(
              key: _columnKey,
              mainAxisSize: MainAxisSize.max,
              children: List.generate(26, (i) {
                final g = _gaussian(i);
                final fontSize = _fsMin + (_fsMax - _fsMin) * g;
                final opacity = 0.42 + 0.58 * g;
                // حرف active و همسایه‌هاش به چپ می‌رن → قوس
                final translateX = -_arcShift * g;

                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 50),
                    curve: Curves.easeOut,
                    transform: Matrix4.translationValues(translateX, 0, 0),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 18),
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 50),
                      curve: Curves.easeOut,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: i == _activeIndex
                            ? FontWeight.w700
                            : (i - _activeIndex).abs() <= 1
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: Colors.white.withOpacity(opacity),
                        height: 1.0,
                        decoration: TextDecoration.none,
                      ),
                      child: Text(String.fromCharCode(65 + i)),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),

        if (_showBubble && _activeIndex >= 0)
          Positioned(
            top: _bubbleY - 26,
            right: widget.width + 10,
            child: IgnorePointer(
              child: _Bubble(letter: String.fromCharCode(65 + _activeIndex)),
            ),
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  final String letter;
  const _Bubble({required this.letter});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(letter),
      tween: Tween(begin: 0.5, end: 1.0),
      duration: const Duration(milliseconds: 200),
      curve: Curves.elasticOut,
      builder: (_, scale, child) => Transform.scale(
        scale: scale,
        alignment: Alignment.centerRight,
        child: child,
      ),
      child: Container(
        width: 52,
        height: 52,
        decoration: const BoxDecoration(
          color: Color(0xFF00385A),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
            bottomLeft: Radius.circular(30),
            bottomRight: Radius.circular(30),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          letter,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            height: 1,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }
}
