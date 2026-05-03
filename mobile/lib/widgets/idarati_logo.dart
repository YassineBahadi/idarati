import 'package:flutter/material.dart';

class IdaratiLogo extends StatelessWidget {
  final double height;
  final bool showFullLogo;

  const IdaratiLogo({super.key, this.height = 100, this.showFullLogo = true});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      height: height,
      fit: BoxFit.contain,
    );
  }
}
