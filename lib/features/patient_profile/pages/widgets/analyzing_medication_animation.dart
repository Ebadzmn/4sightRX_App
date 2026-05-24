import 'package:flutter/material.dart';

class AnalyzingMedicationAnimation extends StatefulWidget {
  const AnalyzingMedicationAnimation({super.key});

  @override
  State<AnalyzingMedicationAnimation> createState() =>
      _AnalyzingMedicationAnimationState();
}

class _AnalyzingMedicationAnimationState
    extends State<AnalyzingMedicationAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Pulsing background rings
        ...List.generate(3, (index) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final progress = (_controller.value + (index * 0.33)) % 1.0;
              return Container(
                width: 60 + (progress * 80),
                height: 60 + (progress * 80),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF0F62FE).withOpacity((1.0 - progress) * 0.3),
                    width: 2,
                  ),
                ),
              );
            },
          );
        }),
        // Central icon
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFF0F62FE),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F62FE).withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: const Icon(
            Icons.medication_outlined,
            color: Colors.white,
            size: 40,
          ),
        ),
        // Orbital dots
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.rotate(
              angle: _controller.value * 2 * 3.14159,
              child: SizedBox(
                width: 140,
                height: 140,
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: Color(0xFF38B6FF),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
