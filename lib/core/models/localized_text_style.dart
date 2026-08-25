import 'package:flutter/widgets.dart';

/// Typography configuration used when rendering a localized text block.
///
/// The fields are intentionally nullable so the dashboard admin can adjust
/// only the controls they care about (e.g. change the Arabic font size but
/// leave the English family alone) and let the consuming Flutter widget fall
/// back to its theme defaults for the rest. When both `ar` and `en` are
/// provided the consumer picks the one matching the current `Locale`.
class LocalizedTextStyle {
  const LocalizedTextStyle({
    this.fontFamily,
    this.fontSize,
    this.fontWeight,
    this.alignment,
    this.lineHeight,
    this.letterSpacing,
    this.paragraphSpacing,
  });

  final String? fontFamily;
  final double? fontSize;
  final FontWeight? fontWeight;
  final TextAlign? alignment;
  final double? lineHeight;
  final double? letterSpacing;
  final double? paragraphSpacing;

  factory LocalizedTextStyle.fromMap(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) {
      return const LocalizedTextStyle();
    }

    FontWeight? fontWeight;
    final rawWeight = json['fontWeight'];
    if (rawWeight is String || rawWeight is int) {
      final str = rawWeight.toString();
      final numeric = int.tryParse(str);
      if (numeric != null) {
        fontWeight = switch (numeric) {
          100 => FontWeight.w100,
          200 => FontWeight.w200,
          300 => FontWeight.w300,
          400 => FontWeight.w400,
          500 => FontWeight.w500,
          600 => FontWeight.w600,
          700 => FontWeight.w700,
          800 => FontWeight.w800,
          900 => FontWeight.w900,
          _ => null,
        };
      } else {
        fontWeight = switch (str) {
          'thin' => FontWeight.w100,
          'extra-light' => FontWeight.w200,
          'light' => FontWeight.w300,
          'normal' => FontWeight.w400,
          'medium' => FontWeight.w500,
          'semi-bold' => FontWeight.w600,
          'bold' => FontWeight.w700,
          'extra-bold' => FontWeight.w800,
          'black' => FontWeight.w900,
          _ => null,
        };
      }
    }

    TextAlign? alignment;
    final rawAlign = json['alignment'];
    if (rawAlign is String) {
      alignment = switch (rawAlign) {
        'left' => TextAlign.left,
        'center' => TextAlign.center,
        'right' => TextAlign.right,
        'justify' => TextAlign.justify,
        _ => null,
      };
    }

    double? toDouble(dynamic value) {
      if (value == null) {
        return null;
      }
      if (value is double) {
        return value;
      }
      if (value is int) {
        return value.toDouble();
      }
      final numeric = double.tryParse(value.toString());
      return numeric;
    }

    return LocalizedTextStyle(
      fontFamily: json['fontFamily'] is String && json['fontFamily'].toString().isNotEmpty
          ? json['fontFamily'] as String
          : null,
      fontSize: toDouble(json['fontSize']),
      fontWeight: fontWeight,
      alignment: alignment,
      lineHeight: toDouble(json['lineHeight']),
      letterSpacing: toDouble(json['letterSpacing']),
      paragraphSpacing: toDouble(json['paragraphSpacing']),
    );
  }

  Map<String, dynamic> toMap() {
    final payload = <String, dynamic>{};

    if (fontFamily != null) {
      payload['fontFamily'] = fontFamily;
    }
    if (fontSize != null) {
      payload['fontSize'] = fontSize;
    }
    if (fontWeight != null) {
      payload['fontWeight'] = fontWeight!.toCssString();
    }
    if (alignment != null) {
      payload['alignment'] = switch (alignment!) {
        TextAlign.left => 'left',
        TextAlign.center => 'center',
        TextAlign.right => 'right',
        TextAlign.justify => 'justify',
        TextAlign.start => 'left',
        TextAlign.end => 'right',
      };
    }
    if (lineHeight != null) {
      payload['lineHeight'] = lineHeight;
    }
    if (letterSpacing != null) {
      payload['letterSpacing'] = letterSpacing;
    }
    if (paragraphSpacing != null) {
      payload['paragraphSpacing'] = paragraphSpacing;
    }

    return payload;
  }
}

extension FontWeightCss on FontWeight {
  String toCssString() {
    return switch (this) {
      FontWeight.w100 => '100',
      FontWeight.w200 => '200',
      FontWeight.w300 => '300',
      FontWeight.w400 => '400',
      FontWeight.w500 => '500',
      FontWeight.w600 => '600',
      FontWeight.w700 => '700',
      FontWeight.w800 => '800',
      FontWeight.w900 => '900',
      _ => '400',
    };
  }
}
