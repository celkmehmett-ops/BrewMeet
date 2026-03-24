import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:futuristic_social_map/features/social_map/presentation/widgets/floating_bottom_nav.dart';
import 'package:futuristic_social_map/features/social_map/presentation/widgets/search_glass_bar.dart';

void main() {
  testWidgets('renders search and navigation chrome', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SearchGlassBar(),
              Spacer(),
              FloatingBottomNav(
                currentIndex: 2,
                onTap: _noop,
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('Search places, people...'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
  });
}

void _noop(int _) {}
