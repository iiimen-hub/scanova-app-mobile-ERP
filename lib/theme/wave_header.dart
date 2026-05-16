import 'package:flutter/material.dart';

class WaveHeader extends StatelessWidget {
  final double height;
  final Widget? child;

  const WaveHeader({super.key, this.height = 280, this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/background.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          // Content overlay
          if (child != null)
            Positioned.fill(
              child: SafeArea(
                bottom: false,
                child: child!,
              ),
            ),
        ],
      ),
    );
  }
}