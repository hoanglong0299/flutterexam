import 'package:flutter_test/flutter_test.dart';

import 'package:tasc_travel/main.dart';
import 'package:tasc_travel/models/place.dart';

void main() {
  test('Place.fromJson parses data from getAllPlace', () {
    final place = Place.fromJson({
      'id': 1,
      'name': 'Hoi An',
      'imageUrl': '/images/hoi-an.jpg',
      'rating': 4,
      'favorite': true,
    }, baseUrl: 'http://localhost:8080');

    expect(place.id, 1);
    expect(place.name, 'Hoi An');
    expect(place.rating, 4.0);
    expect(place.favorite, isTrue);
    expect(place.imageUrl, 'http://localhost:8080/images/hoi-an.jpg');
  });

  testWidgets('Home page shows header, categories and section title', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Hi Guy!'), findsOneWidget);
    expect(find.text('Search your destination'), findsOneWidget);
    expect(find.text('Hotels'), findsOneWidget);
    expect(find.text('Flights'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Popular Destinations'), findsOneWidget);

    // Let the HTTP request (blocked in tests) and its timeout finish.
    await tester.pump(const Duration(seconds: 11));
  });
}
