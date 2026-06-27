import 'package:flutter/material.dart';

class AnimatedMicWidget extends StatefulWidget {
  final bool isListening;
  final VoidCallback? onTap;
  final double size;
  final Color activeColor;
  final Color inactiveColor;

  const AnimatedMicWidget({
    super.key,
    required this.isListening,
    this.onTap,
    this.size = 80.0,
    this.activeColor = Colors.red,
    this.inactiveColor = Colors.blue,
  });

  @override
  State<AnimatedMicWidget> createState() => _AnimatedMicWidgetState();
}

class _AnimatedMicWidgetState extends State<AnimatedMicWidget>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _scaleController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(AnimatedMicWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.isListening != oldWidget.isListening) {
      if (widget.isListening) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
        _pulseController.reset();
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _scaleController.forward(),
      onTapUp: (_) => _scaleController.reverse(),
      onTapCancel: () => _scaleController.reverse(),
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    color: widget.isListening ? widget.activeColor : widget.inactiveColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (widget.isListening ? widget.activeColor : widget.inactiveColor)
                            .withOpacity(0.3),
                        blurRadius: widget.isListening 
                            ? 20 * _pulseAnimation.value 
                            : 10,
                        spreadRadius: widget.isListening 
                            ? 5 * _pulseAnimation.value 
                            : 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.mic,
                    size: widget.size * 0.5,
                    color: Colors.white,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}