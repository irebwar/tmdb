import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tmdb/features/movies/presentation/widgets/rating_badge.dart';

void main() {
  group('RatingBadge Widget Tests', () {
    testWidgets('renders star icon and formatted rating score', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: RatingBadge(rating: 8.4))),
      );

      expect(find.text('8.4'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    });
  });
}
