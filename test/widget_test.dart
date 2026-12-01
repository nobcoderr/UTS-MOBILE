import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:veloce/main.dart';

Finder key(String name) => find.byKey(ValueKey(name));

Future<void> mount(WidgetTester tester, {Size size = const Size(390, 844)}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const VeloceApp());
  await tester.pumpAndSettle();
}

Future<void> reveal(WidgetTester tester, Finder finder) async {
  final scroll = find.descendant(of: key('catalog-scroll'), matching: find.byType(Scrollable)).first;
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 220, scrollable: scroll);
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('single screen opens and rotation wraps both ways', (tester) async {
    await mount(tester);
    expect(key('hero-car-name'), findsOneWidget);
    expect(find.text('0° / 360°'), findsOneWidget);
    await tester.tap(key('rotate-left'));
    await tester.pumpAndSettle();
    expect(find.text('345° / 360°'), findsOneWidget);
    await tester.tap(key('rotate-right'));
    await tester.pumpAndSettle();
    expect(find.text('0° / 360°'), findsOneWidget);
    await tester.drag(key('car-360-gesture'), const Offset(-80, 0));
    await tester.pumpAndSettle();
    expect(find.text('0° / 360°'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('search and reset show expected results', (tester) async {
    await mount(tester);
    await reveal(tester, key('catalog-search'));
    await tester.enterText(key('catalog-search'), 'VANTA');
    await tester.pumpAndSettle();
    expect(find.text('1 mobil'), findsOneWidget);
    await tester.enterText(key('catalog-search'), 'not found');
    await tester.pumpAndSettle();
    await reveal(tester, key('empty-results'));
    expect(find.text('Mobil tidak ditemukan'), findsOneWidget);
    await reveal(tester, key('reset-filters'));
    await tester.tap(key('reset-filters'));
    await tester.pumpAndSettle();
    await reveal(tester, key('result-count'));
    expect(find.text('4 mobil'), findsOneWidget);
  });
  testWidgets('favorite toggles catalog filter without navigation', (tester) async {
    await mount(tester);
    await tester.tap(key('hero-favorite'));
    await tester.pumpAndSettle();
    await tester.tap(key('favorites-filter'));
    await tester.pumpAndSettle();
    await reveal(tester, key('result-count'));
    expect(find.text('Koleksi favorit'), findsOneWidget);
    expect(find.text('1 mobil'), findsOneWidget);
    await reveal(tester, key('favorite-rosso'));
    await tester.tap(key('favorite-rosso'));
    await tester.pumpAndSettle();
    await reveal(tester, key('empty-results'));
    expect(find.text('Tidak ada favorit yang cocok'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('selection replaces hero and resets rotation', (tester) async {
    await mount(tester);
    await tester.tap(key('rotate-right'));
    await tester.pumpAndSettle();
    await reveal(tester, key('select-aurum'));
    await tester.tap(key('select-aurum'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(key('hero-car-name')).data, 'GT S-02');
    expect(find.text('0° / 360°'), findsOneWidget);
    expect(find.text('560 hp'), findsOneWidget);
  });
  testWidgets('narrow device has no layout overflow', (tester) async {
    await mount(tester, size: const Size(320, 640));
    await reveal(tester, key('catalog-search'));
    await reveal(tester, key('select-verde'));
    expect(tester.takeException(), isNull);
  });
}
