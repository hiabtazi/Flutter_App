// lib/models/user_profile_model.dart

class UserProfile {
  final int keyCount;
  final Set<String> unlockedConceptIds;

  UserProfile({
    required this.keyCount,
    required this.unlockedConceptIds,
  });
}