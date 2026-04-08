// lib/widgets/heart_bar_widget.dart

import 'package:flutter/material.dart';
import '../models/heart_bar_model.dart';

class HeartBarWidget extends StatefulWidget {
  final HeartBarModel heartBar;
  final String contactName;

  const HeartBarWidget({
    Key? key,
    required this.heartBar,
    required this.contactName,
  }) : super(key: key);

  @override
  State<HeartBarWidget> createState() => _HeartBarWidgetState();
}

class _HeartBarWidgetState extends State<HeartBarWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.contactName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: widget.heartBar.heartColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.heartBar.stage,
                style: TextStyle(
                  fontSize: 12,
                  color: widget.heartBar.heartColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            // Background bar
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            // Animated progress bar
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return FractionallySizedBox(
                  widthFactor: widget.heartBar.distance / 100,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: widget.heartBar.heartColor,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: widget.heartBar.heartColor.withOpacity(
                            0.3 + (_controller.value * 0.3),
                          ),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Two small hearts at the start and end
            ScaleTransition(
              scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
              ),
              child: Icon(
                Icons.favorite,
                size: 12,
                color: widget.heartBar.heartColor,
              ),
            ),
            Text(
              '${widget.heartBar.distance.toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            ScaleTransition(
              scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
              ),
              child: Icon(
                Icons.favorite,
                size: 12,
                color: widget.heartBar.heartColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Typing animation hearts
class TypingHeartAnimation extends StatefulWidget {
  final Color heartColor;

  const TypingHeartAnimation({
    Key? key,
    this.heartColor = const Color(0xFFFF1744),
  }) : super(key: key);

  @override
  State<TypingHeartAnimation> createState() => _TypingHeartAnimationState();
}

class _TypingHeartAnimationState extends State<TypingHeartAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.5, end: 1.0).animate(
              CurvedAnimation(
                parent: _controller,
                curve: Interval(
                  index * 0.33,
                  1.0,
                  curve: Curves.easeInOut,
                ),
              ),
            ),
            child: Icon(
              Icons.favorite,
              size: 16,
              color: widget.heartColor,
            ),
          ),
        );
      }),
    );
  }
}
