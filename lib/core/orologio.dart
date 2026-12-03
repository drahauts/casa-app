import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'orologio.g.dart';

/// L'orologio dell'app: nei test si sostituisce con una data fissa.
@Riverpod(keepAlive: true)
DateTime Function() adesso(Ref ref) => DateTime.now;
