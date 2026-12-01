import 'package:flutter/material.dart';

import 'app.dart';
import 'core/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Boxes.init();
  runApp(const PeachyApp());
}
