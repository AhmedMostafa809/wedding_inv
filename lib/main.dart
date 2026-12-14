import 'package:material_ui/material_ui.dart';

import 'package:intl/date_symbol_data_local.dart';

import 'data/fezoo.dart';
import 'theme/fezoo_style.dart';
import 'views/fezoo_invitation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('en');
  runApp(const FezooApp());
}

class FezooApp extends StatelessWidget {
  const FezooApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: '${Wedding.names} | Wedding Invitation',
    debugShowCheckedModeBanner: false,
    theme: Stationery.theme,
    home: const FezooInvitation(),
  );
}
