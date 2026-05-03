import 'package:flutter/material.dart';

class OtpCodeInput extends StatelessWidget {
  final List<String> values;

  const OtpCodeInput({super.key, required this.values});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: values.map((text) {
        return Container(
          width: 62,
          height: 62,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE4E4E4), width: 1.5),
          ),
          child: Text(
            text,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
        );
      }).toList(),
    );
  }
}
