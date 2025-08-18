// lib/services/database_service.dart

import 'package:appwrite/appwrite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/term_model.dart';
import '../utils/constants.dart';
import 'appwrite_client.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  final databases = ref.watch(appwriteDatabasesProvider);
  return DatabaseService(databases);
});

class DatabaseService {
  final Databases _databases;
  DatabaseService(this._databases);

  Future<List<Term>> getTerms({int? limit, String? cursor}) async {
    try {
      final queries = <String>[
        Query.select(['term']), // جلب الحقول المحددة فقط
        if (limit != null) Query.limit(limit),
        if (cursor != null) Query.cursorAfter(cursor),
      ];

      final response = await _databases.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.termsCollectionId,
        queries: queries,
      );

      return response.documents.map((doc) => Term.fromJson(doc.data)).toList();
    } on AppwriteException catch (e) {
      throw Exception(e.message ?? 'Failed to fetch terms');
    }
  }
}