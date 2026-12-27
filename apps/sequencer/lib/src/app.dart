import 'package:material_ui/material_ui.dart';

import 'controller.dart';
import 'ui/home_page.dart';
import 'ui/theme.dart';

class SequencerApp extends StatelessWidget {
  const SequencerApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: MaterialApp(
        title: 'Sequencer',
        debugShowCheckedModeBanner: false,
        theme: sequencerTheme(Brightness.light),
        darkTheme: sequencerTheme(Brightness.dark),
        home: const HomePage(),
      ),
    );
  }
}
