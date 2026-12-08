import 'package:flutter/material.dart';

const kUp = Color(0xFF1B9E4B);
const kDown = Color(0xFFD93025);

/// Tabular digits so numbers don't jiggle while ticking.
const kNumStyle = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  colorSchemeSeed: Colors.indigo,
  visualDensity: VisualDensity.compact,
);
