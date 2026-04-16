import 'package:flutter/material.dart';

ThemeData buildAppTheme() {
  const seed = Colors.indigo;
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: seed),
    useMaterial3: true,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}
