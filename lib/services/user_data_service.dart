// lib/services/user_data_service.dart

import 'package:appwrite/appwrite.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile_model.dart';
import '../utils/constants.dart';
import 'appwrite_client.dart';

final userDataServiceProvider = Provider<UserDataService>((ref) {
  final databases = ref.watch(appwriteDatabasesProvider);
  final account = ref.watch(appwriteAccountProvider);
  return UserDataService(databases, account);
});

class UserDataService {
  final Databases _databases;
  final Account _account;
  UserDataService(this._databases, this._account);

  Future<UserProfile> getUserProfile() async {
    final user = await _account.get();
    final userId = user.$id;
    final results = await Future.wait([
      _getKeyCount(userId),
      _getUnlockedConceptIds(userId),
    ]);
    return UserProfile(
      keyCount: results[0] as int,
      unlockedConceptIds: results[1] as Set<String>,
    );
  }

  Future<int> _getKeyCount(String userId) async {
    try {
      final response = await _databases.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.userKeysCollectionId,
        queries: [Query.equal('userId', userId), Query.limit(1)],
      );
      if (response.documents.isNotEmpty) {
        return response.documents.first.data['keys'];
      }
      final newDoc = await _databases.createDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.userKeysCollectionId,
        documentId: ID.unique(),
        data: {'userId': userId, 'keys': 5},
      );
      return newDoc.data['keys'];
    } catch (e) {
      debugPrint("Error getting key count: $e");
      return 0;
    }
  }

  Future<Set<String>> _getUnlockedConceptIds(String userId) async {
    final unlocked = <String>{};
    try {
      final response = await _databases.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.userConceptsCollectionId,
        queries: [Query.equal('userId', userId)],
      );
      for (var doc in response.documents) {
        unlocked.add(doc.data['conceptId']);
      }
      return unlocked;
    } catch (e) {
      debugPrint("Error getting unlocked concepts: $e");
      return unlocked;
    }
  }

  Future<void> unlockConcept(String conceptId) async {
    final user = await _account.get();
    final userId = user.$id;
    final keyDocResponse = await _databases.listDocuments(
      databaseId: AppwriteConstants.databaseId,
      collectionId: AppwriteConstants.userKeysCollectionId,
      queries: [Query.equal('userId', userId), Query.limit(1)],
    );
    if (keyDocResponse.documents.isEmpty) throw Exception("User key document not found.");

    final documentId = keyDocResponse.documents.first.$id;
    final currentKeys = keyDocResponse.documents.first.data['keys'];
    await _databases.updateDocument(
      databaseId: AppwriteConstants.databaseId,
      collectionId: AppwriteConstants.userKeysCollectionId,
      documentId: documentId,
      data: {'keys': currentKeys - 1},
    );

    await _databases.createDocument(
      databaseId: AppwriteConstants.databaseId,
      collectionId: AppwriteConstants.userConceptsCollectionId,
      documentId: ID.unique(),
      data: {'userId': userId, 'conceptId': conceptId, 'isLocked': false},
    );
  }

  Future<int> addKeysForAd() async {
    final user = await _account.get();
    final userId = user.$id;
    final keyDocResponse = await _databases.listDocuments(
      databaseId: AppwriteConstants.databaseId,
      collectionId: AppwriteConstants.userKeysCollectionId,
      queries: [Query.equal('userId', userId), Query.limit(1)],
    );
    if (keyDocResponse.documents.isEmpty) throw Exception("User key document not found.");

    final documentId = keyDocResponse.documents.first.$id;
    final currentKeys = keyDocResponse.documents.first.data['keys'];
    final newKeys = currentKeys + 5;
    await _databases.updateDocument(
      databaseId: AppwriteConstants.databaseId,
      collectionId: AppwriteConstants.userKeysCollectionId,
      documentId: documentId,
      data: {'keys': newKeys},
    );
    return newKeys;
  }
}