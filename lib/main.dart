import 'package:material_ui/material_ui.dart';
import 'visit.dart';
import 'visit_controller.dart';
import 'visit_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FieldNotesApp());
}

class FieldNotesApp extends StatefulWidget {
  const FieldNotesApp({super.key});
  @override
  State<FieldNotesApp> createState() => _FieldNotesAppState();
}

class _FieldNotesAppState extends State<FieldNotesApp> {
  late final VisitController controller;

  @override
  void initState() {
    super.initState();
    controller =
        VisitController(store: PhoneVisitStore(), endpoint: FakeSyncEndpoint());
    controller.start();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Field Notes',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff176b57)),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xfff5f7f5),
        ),
        home: VisitsScreen(controller: controller),
      );
}

class VisitsScreen extends StatelessWidget {
  const VisitsScreen({super.key, required this.controller});
  final VisitController controller;

  Future<void> _openForm(BuildContext context) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => LogVisitScreen(controller: controller),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Field Notes'),
          actions: [
            IconButton(
              tooltip: 'Retry pending syncs',
              icon: const Icon(Icons.sync),
              onPressed: () async {
                try {
                  await controller.retry();
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Sync could not be saved. Try again.')),
                    );
                  }
                }
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: controller.ready ? () => _openForm(context) : null,
          icon: const Icon(Icons.add),
          label: const Text('Log visit'),
        ),
        body: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            if (!controller.ready) {
              return Center(
                  child: controller.error == null
                      ? const CircularProgressIndicator()
                      : Text(controller.error!));
            }
            final visits = controller.today;
            final pending = visits.where((v) => !v.synced).length;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              children: [
                Text('Today',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(MaterialLocalizations.of(context)
                    .formatFullDate(DateTime.now())),
                const SizedBox(height: 20),
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(children: [
                      const Icon(Icons.storefront_outlined, size: 32),
                      const SizedBox(width: 16),
                      Expanded(
                          child: Text(
                              '${visits.length} visits today',
                              style: Theme.of(context).textTheme.titleLarge)),
                      Text('$pending pending'),
                    ]),
                  ),
                ),
                const SizedBox(height: 20),
                if (controller.error != null)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(controller.error!)),
                if (visits.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 36),
                    child: Center(
                        child:
                            Text('No visits yet. Tap Log visit to add one.')),
                  ),
                for (final visit in visits)
                  VisitCard(visit: visit, controller: controller),
              ],
            );
          },
        ),
      );
}

class VisitCard extends StatelessWidget {
  const VisitCard({super.key, required this.visit, required this.controller});
  final Visit visit;
  final VisitController controller;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(visit.shop, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(visit.outcome.label),
            if (visit.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(visit.note),
            ],
            const SizedBox(height: 10),
            Row(children: [
              Icon(
                  visit.synced
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_upload_outlined,
                  size: 20),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(
                      visit.synced ? 'Synced' : 'Saved on phone · pending')),
              if (!visit.synced)
                TextButton(
                  onPressed: () async {
                    try {
                      await controller.retry(visit.id);
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Could not save sync status.')),
                        );
                      }
                    }
                  },
                  child: const Text('Retry'),
                ),
            ]),
          ]),
        ),
      );
}

class LogVisitScreen extends StatefulWidget {
  const LogVisitScreen({super.key, required this.controller});
  final VisitController controller;
  @override
  State<LogVisitScreen> createState() => _LogVisitScreenState();
}

class _LogVisitScreenState extends State<LogVisitScreen> {
  final form = GlobalKey<FormState>();
  final shop = TextEditingController();
  final note = TextEditingController();
  Outcome outcome = Outcome.interested;
  bool saving = false;

  @override
  void dispose() {
    shop.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      await widget.controller.add(shop.text, outcome, note.text);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Could not finish saving. Check today’s visits before retrying.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Log a visit')),
        body: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Visits are saved on this phone first.'),
              const SizedBox(height: 24),
              TextFormField(
                controller: shop,
                decoration: const InputDecoration(
                    labelText: 'Shop name', border: OutlineInputBorder()),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a shop name'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Outcome>(
                initialValue: outcome,
                decoration: const InputDecoration(
                    labelText: 'Outcome', border: OutlineInputBorder()),
                items: Outcome.values
                    .map(
                        (o) => DropdownMenuItem(value: o, child: Text(o.label)))
                    .toList(),
                onChanged: (value) =>
                    setState(() => outcome = value ?? outcome),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: note,
                maxLines: 4,
                decoration: const InputDecoration(
                    labelText: 'Note', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: saving ? null : save,
                icon: const Icon(Icons.save_outlined),
                label: Text(saving ? 'Saving…' : 'Save visit'),
              ),
            ],
          ),
        ),
      );
}
