import 'package:material_ui/material_ui.dart';
import '../../app_theme.dart';
import '../../models/visit.dart';
import '../../view_models/visit_view_model.dart';

class VisitCard extends StatelessWidget {
  const VisitCard({super.key, required this.visit, required this.viewModel});
  final Visit visit;
  final VisitViewModel viewModel;

  Future<void> retry(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await viewModel.retry(visit.id);
      final synced = viewModel.visits.any((v) => v.id == visit.id && v.synced);
      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(
            content: Text(
          synced ? 'Visit synced.' : 'Visit is still pending. Try again.',
        )));
      }
    } catch (_) {
      if (messenger.mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Could not save sync status.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: line),
            borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: const Color(0xffe1f3ef),
                    borderRadius: BorderRadius.circular(13)),
                child: const Icon(Icons.storefront_outlined, color: teal)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(visit.shop,
                      style: const TextStyle(
                          color: ink,
                          fontSize: 19,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(visit.outcome.label,
                      style: const TextStyle(
                          color: teal, fontWeight: FontWeight.w600)),
                ])),
          ]),
          if (visit.note.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(visit.note, style: const TextStyle(color: muted, height: 1.4)),
          ],
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: line)),
          Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                      color: visit.synced
                          ? const Color(0xffe1f3ef)
                          : const Color(0xfffff0d5),
                      borderRadius: BorderRadius.circular(20)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(
                        visit.synced
                            ? Icons.cloud_done_outlined
                            : Icons.schedule_rounded,
                        size: 16,
                        color: visit.synced ? teal : const Color(0xff865600)),
                    const SizedBox(width: 6),
                    Text(visit.synced ? 'Synced' : 'Pending sync',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color:
                                visit.synced ? teal : const Color(0xff865600))),
                  ]),
                ),
                if (!visit.synced)
                  TextButton(
                      onPressed: () => retry(context),
                      child: const Text('Retry')),
              ]),
        ]),
      );
}
