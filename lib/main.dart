import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import 'core/theme.dart';
import 'state/app_state.dart';
import 'ui/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  runApp(VistaVivaApp(state: AppState()..init()));
}

class VistaVivaApp extends StatelessWidget {
  const VistaVivaApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'VistaViva',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: HomeScreen(state: state),
      );
}
