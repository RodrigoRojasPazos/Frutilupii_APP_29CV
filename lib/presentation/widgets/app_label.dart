import 'package:flutter/material.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';

class AppLabel extends StatelessWidget {
  final String text;

  const AppLabel({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text,
            style: const TextStyle(color: appTextMuted, fontSize: 12)),
      ),
    );
  }
}