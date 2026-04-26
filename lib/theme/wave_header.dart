import 'package:flutter/material.dart';

class WaveHeader extends StatelessWidget {
  final double height;
  const WaveHeader({super.key, this.height = 280});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Image.asset(
        'assets/background.png',
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
      ),
    );
  }
}