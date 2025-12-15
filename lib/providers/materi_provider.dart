import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/materi_service.dart';

final materiServiceProvider = Provider<MateriService>((ref) {
  return MateriService();
});

final materisProvider = FutureProvider<List<MateriModel>>((ref) async {
  final service = ref.watch(materiServiceProvider);
  return service.loadMateris();
});

final materiByIdProvider = FutureProvider.family<MateriModel?, String>((ref, id) async {
  final service = ref.watch(materiServiceProvider);
  return service.getMateriById(id);
});

final quizzesProvider = FutureProvider<List<QuizModel>>((ref) async {
  final service = ref.watch(materiServiceProvider);
  return service.loadQuizzes();
});

final quizByIdProvider = FutureProvider.family<QuizModel?, String>((ref, id) async {
  final service = ref.watch(materiServiceProvider);
  return service.getQuizById(id);
});
