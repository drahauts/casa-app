import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'preferenze.g.dart';

/// Le preferenze salvate sul telefono. L'avvio le aspetta
/// (`ref.read(preferenzeProvider.future)`) prima di leggere l'accesso.
@Riverpod(keepAlive: true)
Future<SharedPreferences> preferenze(Ref ref) =>
    SharedPreferences.getInstance();
