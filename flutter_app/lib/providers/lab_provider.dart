import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/lab_service.dart';
import '../models/problem_model.dart';

final labServiceProvider = Provider<LabService>((ref) => LabService());

final selectedDomainProvider = StateProvider<String?>((ref) => null);

final problemsProvider = FutureProvider.autoDispose<List<ProblemModel>>((ref) async {
  final domain = ref.watch(selectedDomainProvider);
  return ref.read(labServiceProvider).getProblems(domain: domain);
});

final problemDetailProvider =
    FutureProvider.autoDispose.family<ProblemModel, String>((ref, id) async {
  return ref.read(labServiceProvider).getProblem(id);
});
