// utils/ingredient_utils.dart
import 'package:flutter/material.dart';

class IngredientUtils {
  static Color getCategoryColor(String? location) {
  if (location == null) return Colors.grey;
  
  final primaryColor = Color.fromRGBO(21, 16, 65, 1);
  
  switch (location.toLowerCase()) {
    case 'fridge':
      return primaryColor; 
    case 'pantry':
      return Color.fromRGBO(44, 39, 90, 1); // Lighter blue-purple
    case 'freezer':
      return Color.fromRGBO(68, 86, 145, 1); // Blue-gray
    default:
      return Color.fromRGBO(105, 101, 140, 1); // Muted lavender
  }
}

  static String formatExpiry(DateTime? date) {
    if (date == null) return 'No expiry';

    final now = DateTime.now();
    final difference = date.difference(now).inDays;

    if (difference < 0) {
      return '${difference.abs()} days ago';
    } else if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else if (difference <= 7) {
      return '$difference days';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}