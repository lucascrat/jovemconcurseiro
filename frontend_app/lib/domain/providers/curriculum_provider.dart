import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import 'api_provider.dart';

// Provider para filtrar o nível selecionado no dashboard
final selectedLevelProvider = StateProvider<String?>((ref) => null);

// Provider que busca matérias filtradas pelo nível selecionado
final subjectsProvider = FutureProvider<List<Subject>>((ref) async {
  final dio = ref.watch(dioProvider);
  final level = ref.watch(selectedLevelProvider);
  
  final queryParameters = level != null ? {'level': level} : null;
  
  final response = await dio.get('/subjects', queryParameters: queryParameters);
  final List data = response.data;
  return data.map((json) => Subject.fromJson(json)).toList();
});

// Provider que busca os tópicos de uma matéria específica
final topicsProvider = FutureProvider.family<List<Topic>, String>((ref, subjectId) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/subjects/$subjectId/topics');
  final List data = response.data;
  return data.map((json) => Topic.fromJson(json)).toList();
});

// Provider que busca os detalhes de um tópico específico
final topicDetailProvider = FutureProvider.family<Topic, String>((ref, topicId) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/topics/$topicId');
  return Topic.fromJson(response.data);
});
