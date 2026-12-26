import 'package:flutter/material.dart';

import 'app_router.dart';
import 'theme/app_theme.dart';

class SriOsApp extends StatefulWidget {
  const SriOsApp({super.key});

  @override
  State<SriOsApp> createState() => _SriOsAppState();
}

class _SriOsAppState extends State<SriOsApp> {
  final _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: '⚡ Sri OS',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    routerConfig: _router,
  );
}
