import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/shapes.dart';

class RecordStyle {
  const RecordStyle({this.shape = RecordShape.circle, this.color = AppColors.black, this.dates = true, this.line = true});
  final RecordShape shape;
  final Color color;
  final bool dates, line;

  RecordStyle copyWith({RecordShape? shape, Color? color, bool? dates, bool? line}) => RecordStyle(
    shape: shape ?? this.shape,
    color: color ?? this.color,
    dates: dates ?? this.dates,
    line: line ?? this.line,
  );
}
