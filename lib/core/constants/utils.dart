import 'package:flutter/material.dart';

Color strengthenColor(Color color, double factor) {
  int r = ((color.r * 255.0).round() * factor).clamp(0, 255).toInt();
  int g = ((color.g * 255.0).round() * factor).clamp(0, 255).toInt();
  int b = ((color.b * 255.0).round() * factor).clamp(0, 255).toInt();
  return Color.fromARGB(color.alpha, r, g, b);
}

List<DateTime> generateWeekDates(int weekOffset) {
  final today = DateTime.now();
  DateTime startOfWeek = today.subtract(Duration(days: today.weekday - 1));

  startOfWeek = startOfWeek.add(Duration(days: weekOffset * 7));

  return List.generate(7, (index) => startOfWeek.add(Duration(days: index)));
}
