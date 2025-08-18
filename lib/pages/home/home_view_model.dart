// lib/pages/home/home_view_model.dart
import 'package:flutter/foundation.dart'; // <-- هذا مهم لـ debugPrint
import 'package:flutter/material.dart'; // <-- تم تصحيح هذا السطر
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'home_repository.dart';
import '../../models/term_model.dart';
import '../../models/user_profile_model.dart';
import '../../services/auth_service.dart';
import '../../services/toast_manager.dart';
import '../../services/user_data_service.dart';
import '../login/login_page.dart';

class HomePageState {
  final List<Term> terms;
  final UserProfile? userProfile;
  final bool isLoading;
  final bool isLoadingMore;
  final bool canLoadMore;
  final String? error;

  HomePageState({
    this.terms = const [],
    this.userProfile,
    this.isLoading = true,
    this.isLoadingMore = false,
    this.canLoadMore = true,
    this.error,
  });

  HomePageState copyWith({
    List<Term>? terms,
    UserProfile? userProfile,
    bool? isLoading,
    bool? isLoadingMore,
    bool? canLoadMore,
    String? error,
  }) {
    return HomePageState(
      terms: terms ?? this.terms,
      userProfile: userProfile ?? this.userProfile,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      canLoadMore: canLoadMore ?? this.canLoadMore,
      error: error,
    );
  }
}

final homeViewModelProvider = StateNotifierProvider<HomeViewModel, HomePageState>((ref) {
  final homeRepository = ref.watch(homeRepositoryProvider);
  final userDataService = ref.watch(userDataServiceProvider);
  final authService = ref.watch(authServiceProvider);
  return HomeViewModel(homeRepository, userDataService, authService);
});

class HomeViewModel extends StateNotifier<HomePageState> {
  final HomeRepository _homeRepository;
  final UserDataService _userDataService;
  final AuthService _authService;
  static const int _limit = 20;

  HomeViewModel(this._homeRepository, this._userDataService, this._authService) : super(HomePageState()) {
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _homeRepository.getTerms(limit: _limit),
        _userDataService.getUserProfile(),
      ]);

      final newTerms = results[0] as List<Term>;
      final profile = results[1] as UserProfile;

      state = state.copyWith(
        terms: newTerms,
        userProfile: profile,
        isLoading: false,
        canLoadMore: newTerms.length == _limit,
      );
    } catch (e) {
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      debugPrint("❌ [ERROR] Failed to fetch initial data: $errorMessage");
      state = state.copyWith(isLoading: false, error: errorMessage);
    }
  }

  Future<void> fetchMoreTerms() async {
    if (state.isLoadingMore || !state.canLoadMore) return;
    state = state.copyWith(isLoadingMore: true, error: null);
    try {
      final lastTermId = state.terms.last.id;
      final newTerms = await _homeRepository.getTerms(limit: _limit, cursor: lastTermId);
      state = state.copyWith(
        terms: [...state.terms, ...newTerms],
        isLoadingMore: false,
        canLoadMore: newTerms.length == _limit,
      );
    } catch (e) {
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      debugPrint("❌ [ERROR] Failed to paginate: $errorMessage");
      state = state.copyWith(isLoadingMore: false, error: errorMessage);
    }
  }

  Future<void> unlockTerm(Term term, BuildContext context) async {
    try {
      await _userDataService.unlockConcept(term.id);
      final updatedProfile = UserProfile(
        keyCount: state.userProfile!.keyCount - 1,
        unlockedConceptIds: {...state.userProfile!.unlockedConceptIds, term.id},
      );
      state = state.copyWith(userProfile: updatedProfile);
      if (context.mounted) {
        ToastManager.showSuccessToast(context, "'${term.term}' déverrouillé !");
      }
    } catch (e) {
      if (context.mounted) {
        ToastManager.showErrorToast(context, "Échec du déverrouillage");
      }
    }
  }

  Future<void> watchAdForKeys(BuildContext context) async {
    try {
        final newKeyCount = await _userDataService.addKeysForAd();
        final updatedProfile = UserProfile(
            keyCount: newKeyCount,
            unlockedConceptIds: state.userProfile!.unlockedConceptIds,
        );
        state = state.copyWith(userProfile: updatedProfile);
        if (context.mounted) {
            ToastManager.showSuccessToast(context, "5 clés ont été ajoutées !");
        }
    } catch(e) {
        if (context.mounted) {
            ToastManager.showErrorToast(context, "Erreur lors de l'ajout des clés");
        }
    }
  }

  Future<void> logout(BuildContext context) async {
    await _authService.logout();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }
}