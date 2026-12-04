import 'package:flutter/material.dart';

/// Immutable UI model describing a single step in the Setup & Usage Guide.
class GuideStepModel {
  const GuideStepModel({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.tip,
    required this.icon,
    this.actionLabel,
    this.routePath,
    this.useGoNavigation = false,
  });

  final int stepNumber;
  final String title;
  final String description;
  final String tip;
  final IconData icon;
  final String? actionLabel;
  final String? routePath;
  final bool useGoNavigation;
}
