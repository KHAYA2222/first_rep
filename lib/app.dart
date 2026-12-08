import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FirstRep',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const Scaffold(body: Center(child: Text('Firebase connected'))),
    );
  }
}
