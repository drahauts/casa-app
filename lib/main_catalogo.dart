import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'ui/catalogo/catalogo_page.dart';
import 'ui/formati.dart';

/// Il catalogo dei componenti del kit, solo in debug:
/// `flutter run -t lib/main_catalogo.dart`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await preparaFormati();
  runApp(kDebugMode ? const CatalogoApp() : const SizedBox.shrink());
}
