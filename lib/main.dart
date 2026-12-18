import 'package:material_ui/material_ui.dart';
import 'app_theme.dart';
import 'views/visits_screen.dart';
import 'view_models/visit_view_model.dart';
import 'services/visit_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ShopVisitsApp());
}

class ShopVisitsApp extends StatefulWidget {
  const ShopVisitsApp({super.key});

  @override
  State<ShopVisitsApp> createState() => _ShopVisitsAppState();
}

class _ShopVisitsAppState extends State<ShopVisitsApp> {
  late final VisitViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel =
        VisitViewModel(store: PhoneVisitStore(), endpoint: FakeSyncEndpoint());
    viewModel.start();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Shop Visits',
        debugShowCheckedModeBanner: false,
        theme: shopVisitsTheme(),
        home: VisitsScreen(viewModel: viewModel),
      );
}
