import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../app_theme.dart';
import '../view_models/visit_view_model.dart';
import 'widgets/visit_card.dart';
import 'log_visit_screen.dart';

class VisitsScreen extends StatelessWidget {
  const VisitsScreen({super.key, required this.viewModel});
  final VisitViewModel viewModel;

  Future<void> retry(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final before = viewModel.pendingCount;
    try {
      await viewModel.retry();
      final remaining = viewModel.pendingCount;
      final synced = before - remaining;
      final message = before == 0
          ? 'No pending visits to sync.'
          : synced > 0
              ? 'Synced $synced visit(s). $remaining pending.'
              : 'Visits are still pending. Try again.';
      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (_) {
      if (messenger.mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Sync could not be saved. Try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Row(children: [
            _BrandIcon(),
            SizedBox(width: 12),
            Text('Shop Visits'),
          ]),
          actions: [
            IconButton(
                tooltip: 'Retry pending syncs',
                onPressed: () => retry(context),
                icon: const Icon(Icons.sync_rounded)),
            const SizedBox(width: 12),
          ],
        ),
        floatingActionButtonLocation: const _ContentFabLocation(),
        floatingActionButton: AnimatedBuilder(
          animation: viewModel,
          builder: (context, _) => FloatingActionButton.extended(
            onPressed: viewModel.ready
                ? () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => LogVisitScreen(viewModel: viewModel)),
                    )
                : null,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Log visit'),
          ),
        ),
        body: AnimatedBuilder(
          animation: viewModel,
          builder: (context, _) {
            if (!viewModel.ready) {
              return Center(
                  child: viewModel.error == null
                      ? const CircularProgressIndicator()
                      : Text(viewModel.error!));
            }
            final visits = viewModel.today;
            final pending = visits.where((v) => !v.synced).length;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 880),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 104),
                  children: [
                    _Overview(count: visits.length, pending: pending),
                    const SizedBox(height: 28),
                    Row(children: [
                      const Expanded(
                          child: Text('Today’s visits',
                              style: TextStyle(
                                  color: ink,
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800))),
                      Text('${visits.length} total',
                          style: const TextStyle(
                              color: muted, fontWeight: FontWeight.w600)),
                    ]),
                    const SizedBox(height: 12),
                    if (viewModel.error != null)
                      Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(viewModel.error!)),
                    if (visits.isEmpty) const _EmptyState(),
                    for (final visit in visits)
                      VisitCard(visit: visit, viewModel: viewModel),
                  ],
                ),
              ),
            );
          },
        ),
      );
}

class _BrandIcon extends StatelessWidget {
  const _BrandIcon();
  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        decoration:
            BoxDecoration(color: teal, borderRadius: BorderRadius.circular(12)),
        child:
            const Icon(Icons.storefront_rounded, color: Colors.white, size: 24),
      );
}

class _Overview extends StatelessWidget {
  const _Overview({required this.count, required this.pending});
  final int count;
  final int pending;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff17394c), Color(0xff087e78)],
          ),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(MaterialLocalizations.of(context).formatFullDate(DateTime.now()),
              style: const TextStyle(
                  color: Color(0xffc3eee4), fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Today’s overview',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8)),
          const SizedBox(height: 18),
          Wrap(spacing: 10, runSpacing: 10, children: [
            _Metric(icon: Icons.storefront_outlined, text: '$count visits'),
            _Metric(
                icon: Icons.cloud_upload_outlined, text: '$pending pending'),
          ]),
        ]),
      );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 19, color: Colors.white),
          const SizedBox(width: 8),
          Text(text,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700)),
        ]),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: line)),
        child: const Column(children: [
          Icon(Icons.storefront_outlined, color: teal, size: 38),
          SizedBox(height: 12),
          Text('No visits yet',
              style: TextStyle(
                  color: ink, fontSize: 19, fontWeight: FontWeight.w700)),
        ]),
      );
}

// Keep the action aligned with the content on wide screens.
class _ContentFabLocation extends FloatingActionButtonLocation {
  const _ContentFabLocation();
  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometry) {
    final offset = FloatingActionButtonLocation.endFloat.getOffset(geometry);
    final inset = math.max(0.0, (geometry.scaffoldSize.width - 880) / 2);
    return Offset(offset.dx - inset, offset.dy);
  }
}
