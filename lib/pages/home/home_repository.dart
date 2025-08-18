// lib/pages/home/home_repository.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/term_model.dart';
import '../../services/database_service.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return HomeRepository(dbService);
});

class HomeRepository {
  final DatabaseService _databaseService;  
  HomeRepository(this._databaseService);

  Future<List<Term>> getTerms({int? limit, String? cursor}) {
    return _databaseService.getTerms(limit: limit, cursor: cursor); 
  }
}