import 'package:flutter/material.dart';

/// 피그마에서 추출한 색상
class AppColors {
  static const primary = Color(0xFFFF5647);
  static const primaryLight = Color(0xFFFFE8E6);
  static const pinBg = Color(0xFFFFEFED);
  static const black = Color(0xFF212121);
  static const gray50 = Color(0xFFFAFAFA);
  static const gray200 = Color(0xFFE8E8E8);
  static const gray300 = Color(0xFFD9D9D9);
  static const gray400 = Color(0xFFB3B3B3);
  static const gray500 = Color(0xFF8A8C92);
  static const gray600 = Color(0xFF666666);
  static const fill = Color(0xFFF3F5F7);
  static const border = Color(0xFFEBEBEB);
  static const success = Color(0xFF01C486);
  static const cardYellow = Color(0xFFFFDF85);
  static const cardPink = Color(0xFFFFBCB2);
  static const cardGreen = Color(0xFFCBEB8A);
  static const cardBlue = Color(0xFFA2CFFF);
}

TextStyle ts(double size, {FontWeight weight = FontWeight.w400, Color color = AppColors.black, double height = 1.5}) => TextStyle(
  fontFamily: 'Pretendard',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
  letterSpacing: size * -0.02,
);

const semiBold = FontWeight.w600;
const medium = FontWeight.w500;

ThemeData buildAppTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: 'Pretendard',
  scaffoldBackgroundColor: Colors.white,
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, primary: AppColors.primary, surface: Colors.white),
);
