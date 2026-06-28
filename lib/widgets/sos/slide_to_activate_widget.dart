import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SlideToActivateWidget extends StatefulWidget {
  final VoidCallback onActivate;
  final String text;
  final Color baseColor;

  const SlideToActivateWidget({
    super.key,
    required this.onActivate,
    this.text = 'Slide to SOS',
    this.baseColor = Colors.red,
  });

  @override
  State<SlideToActivateWidget> createState() => _SlideToActivateWidgetState();
}

class _SlideToActivateWidgetState extends State<SlideToActivateWidget> {
  double _dragPosition = 0.0;
  bool _isActivated = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxDrag = constraints.maxWidth - 60; // 60 is the button width
        
        return Container(
          height: 60,
          decoration: BoxDecoration(
            color: widget.baseColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: widget.baseColor.withOpacity(0.3), width: 1),
          ),
          child: Stack(
            children: [
              // Background Text
              Center(
                child: Text(
                  _isActivated ? 'Activated!' : widget.text,
                  style: TextStyle(
                    color: widget.baseColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ).animate(target: _isActivated ? 1 : 0).fadeOut(duration: 200.ms),
              ),
              // Shimmer effect
              if (!_isActivated)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: ShaderMask(
                      shaderCallback: (bounds) {
                        return LinearGradient(
                          begin: const Alignment(-1.0, 0.0),
                          end: const Alignment(1.0, 0.0),
                          colors: [
                            Colors.transparent,
                            Colors.white.withOpacity(0.5),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.srcATop,
                      child: Container(color: Colors.transparent),
                    )
                    .animate(onPlay: (controller) => controller.repeat())
                    .moveX(begin: -constraints.maxWidth, end: constraints.maxWidth, duration: 2.seconds),
                  ),
                ),
              // Draggable Button
              Positioned(
                left: _dragPosition,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  onPanUpdate: (details) {
                    if (_isActivated) return;
                    setState(() {
                      _dragPosition += details.delta.dx;
                      if (_dragPosition < 0) _dragPosition = 0;
                      if (_dragPosition >= maxDrag) {
                        _dragPosition = maxDrag;
                        _isActivated = true;
                        widget.onActivate();
                      }
                    });
                  },
                  onPanEnd: (details) {
                    if (!_isActivated) {
                      setState(() {
                        _dragPosition = 0.0;
                      });
                    }
                  },
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: widget.baseColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: widget.baseColor.withOpacity(0.4),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
