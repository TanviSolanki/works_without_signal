import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:works_without_signal/views/visits_screen.dart';
import 'package:works_without_signal/models/visit.dart';
import 'package:works_without_signal/view_models/visit_view_model.dart';
import 'package:works_without_signal/services/visit_service.dart';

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
    final viewModel =
        VisitViewModel(store: MemoryStore(), endpoint: FakeSyncEndpoint());
    await viewModel.start(automaticRetry: false);
    await tester
        .pumpWidget(MaterialApp(home: VisitsScreen(viewModel: viewModel)));
    await tester.tap(find.text('Log visit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Corner Shop');
    await tester.scrollUntilVisible(find.text('Save visit'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();
    expect(find.text('Corner Shop'), findsOneWidget);
    expect(find.text('Pending sync'), findsWidgets);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Synced'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    viewModel.dispose();
  });
}
