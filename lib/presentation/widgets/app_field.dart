import 'package:flutter/material.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';

class AppField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final String? errorText;
  final bool showErrorText;

  const AppField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.suffixIcon,
    this.errorText,
    this.showErrorText = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 48,
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            color: appInputBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: errorText != null ? const Color(0xFFFF5252) : appFieldBorder,
            ),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            style: AppStyles.fieldText,
            textAlignVertical: TextAlignVertical.center,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppStyles.hintText,
              prefixIcon: Icon(icon, color: Colors.white, size: 18),
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ),
        if (errorText != null && showErrorText)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 4),
            child: Text(
              errorText!,
              style: const TextStyle(color: Color(0xFFFF5252), fontSize: 11.5),
            ),
          ),
      ],
    );
  }
}
