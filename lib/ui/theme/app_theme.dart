// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// The app's [ThemeData], in one place so the app and golden tests share it.
abstract final class AppTheme {
  static ThemeData build() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.greenAccent),
      );
}
