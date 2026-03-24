import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/social_map/presentation/screens/social_map_screen.dart';

void main() {
  runApp(const ProviderScope(child: SocialMapApp()));
}

class SocialMapApp extends StatelessWidget {
  const SocialMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Futuristic Social Map',
      theme: AppTheme.dark,
      home: const SocialMapScreen(),
    );
  }
}
