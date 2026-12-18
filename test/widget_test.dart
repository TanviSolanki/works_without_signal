import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:works_without_signal/main.dart';
import 'package:works_without_signal/visit.dart';
import 'package:works_without_signal/visit_controller.dart';
import 'package:works_without_signal/visit_service.dart';

class MemoryStore implements VisitStore {
  List<Visit> data = [];
  @override
  Future<List<Visit>> load() async => List.of(data);
  @override
  Future<void> save(List<Visit> visits) async {
    data = List.of(visits);
  }
}

void main() {
  testWidgets('log a visit and retry its sync', (tester) async {
    final controller =
        VisitController(store: MemoryStore(), endpoint: FakeSyncEndpoint());
    await controller.start(automaticRetry: false);
    await tester
        .pumpWidget(MaterialApp(home: VisitsScreen(controller: controller)));
    await tester.tap(find.text('Log visit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Corner Shop');
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();
    expect(find.text('Corner Shop'), findsOneWidget);
    expect(find.textContaining('pending'), findsWidgets);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Synced'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}
