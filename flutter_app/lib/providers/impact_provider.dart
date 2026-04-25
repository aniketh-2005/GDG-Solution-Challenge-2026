import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/impact_service.dart';
import '../models/impact_model.dart';

final impactServiceProvider = Provider<ImpactService>((ref) => ImpactService());

final impactProvider =
    FutureProvider.autoDispose.family<ImpactModel, String>((ref, userId) async {
  return ref.read(impactServiceProvider).getImpact(userId);
});
