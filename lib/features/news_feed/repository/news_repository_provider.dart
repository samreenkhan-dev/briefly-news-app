import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import 'news_repository.dart';
import 'news_repository_impl.dart';

// Dio instance ko use karte hue Repository ka provider
final newsRepositoryProvider = Provider<NewsRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return NewsRepositoryImpl(dio);
});