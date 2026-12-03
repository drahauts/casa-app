import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'supabase_client.g.dart';

/// Il client Supabase. Si legge solo dopo `Supabase.initialize` (lo fa
/// l'avvio): i repository lo usano, i test li sostituiscono con i finti.
@Riverpod(keepAlive: true)
SupabaseClient supabaseClient(Ref ref) => Supabase.instance.client;
