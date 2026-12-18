import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:works_without_signal/views/visits_screen.dart';
import 'package:works_without_signal/models/visit.dart';
import 'package:works_without_signal/view_models/visit_view_model.dart';
import 'package:works_without_signal/services/visit_service.dart';

class DelayedStore implements VisitStore {
  final loaded = Completer<List<Visit>>();

  @override
  Future<List<Visit>> load() => loaded.future;

  @override
  Future<void> save(List<Visit> visits) async {}
}

void main() {
  testWidgets('log button becomes active after storage loads', (tester) async {
    final store = DelayedStore();
    final viewModel =
        VisitViewModel(store: store, endpoint: FakeSyncEndpoint());
    final starting = viewModel.start(automaticRetry: false);
    await tester
        .pumpWidget(MaterialApp(home: VisitsScreen(viewModel: viewModel)));
    expect(
        tester
            .widget<FloatingActionButton>(find.byType(FloatingActionButton))
            .onPressed,
        isNull);

    store.loaded.complete([]);
    await starting;
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log visit'));
    await tester.pumpAndSettle();
    expect(find.text('Log a visit'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    viewModel.dispose();
  });
}
