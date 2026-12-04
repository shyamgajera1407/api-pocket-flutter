import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Feature-scoped model describing a dashboard quick-action or navigation item.
class HomeMenuItem extends Equatable {
  const HomeMenuItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.routePath,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String routePath;

  @override
  List<Object?> get props => [id, title, subtitle, icon, routePath];
}
