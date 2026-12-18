import 'package:material_ui/material_ui.dart';
import '../app_theme.dart';
import '../models/visit.dart';
import '../view_models/visit_view_model.dart';

class LogVisitScreen extends StatefulWidget {
  const LogVisitScreen({super.key, required this.viewModel});
  final VisitViewModel viewModel;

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
      await widget.viewModel.add(shop.text, outcome, note.text);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Could not finish saving. Check today’s visits before retrying.'),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Log a visit')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Form(
                key: form,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: line),
                          borderRadius: BorderRadius.circular(22)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _FieldLabel('Shop name'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: shop,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                  hintText: 'e.g. Green Corner Mart',
                                  prefixIcon: Icon(Icons.storefront_outlined)),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                      ? 'Enter a shop name'
                                      : null,
                            ),
                            const SizedBox(height: 22),
                            const _FieldLabel('Outcome'),
                            const SizedBox(height: 8),
                            Wrap(spacing: 8, runSpacing: 8, children: [
                              for (final option in Outcome.values)
                                ChoiceChip(
                                  label: Text(option.label),
                                  selected: outcome == option,
                                  onSelected: (_) =>
                                      setState(() => outcome = option),
                                  selectedColor: const Color(0xffccece4),
                                  side: const BorderSide(color: line),
                                  labelStyle: TextStyle(
                                      color: outcome == option ? teal : muted,
                                      fontWeight: FontWeight.w600),
                                ),
                            ]),
                            const SizedBox(height: 22),
                            const _FieldLabel('Note'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: note,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                  hintText: 'Add a reminder or visit details',
                                  alignLabelWithHint: true),
                            ),
                          ]),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: saving ? null : save,
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56)),
                      icon: const Icon(Icons.check_rounded),
                      label: Text(saving ? 'Saving…' : 'Save visit'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          color: ink, fontSize: 16, fontWeight: FontWeight.w700));
}
