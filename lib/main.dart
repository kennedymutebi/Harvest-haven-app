import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/app.dart';
import 'package:harvest_haven_mobile/core/di/injection.dart';

export 'package:harvest_haven_mobile/app.dart' show TwezimbeApp;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const TwezimbeApp());
}
