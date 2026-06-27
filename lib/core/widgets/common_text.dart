import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class CommonText extends StatelessWidget {
  const CommonText(
    this.text, {
    super.key,
    required this.fontSize,
    this.color = AppColors.neutral1200,
    this.weight,
    this.alignment,
    this.maxlines,
    this.overflow,
  });

  final String text;
  final double fontSize;
  final FontWeight? weight;
  final Color? color;
  final TextAlign? alignment;
  final TextOverflow? overflow;
  final int? maxlines;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: alignment,
      maxLines: maxlines,
      overflow: overflow,
      style: TextStyle(fontSize: fontSize, fontWeight: weight, color: color),
    );
  }
}
