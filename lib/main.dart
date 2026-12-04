import 'package:api_pocket/app.dart';
import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/core/storage/hive_service.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive CE, register adapters, and open core boxes.
  await HiveService.init();

  // Register dependencies in get_it.
  await initDependencies();

  runApp(const ApiPocketApp());
}
