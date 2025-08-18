// lib/pages/home/home_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/term_model.dart';
import '../../services/toast_manager.dart';
import 'home_view_model.dart';
import 'widgets/key_counter_widget.dart';
import 'widgets/term_card.dart';
import '../../utils/app_colors.dart';
import 'definition_page.dart'; // Added import for DefinitionPage

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final ScrollController _scrollController = ScrollController();
  bool _isToastShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isToastShown) {
        ToastManager.showSuccessToast(context, 'Connexion réussie !');
        setState(() => _isToastShown = true);
      }
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      ref.read(homeViewModelProvider.notifier).fetchMoreTerms();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  // --- دالة Pop-up ديال تأكيد الفتح ---
  void _showUnlockConfirmationDialog(Term term) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirmer le déverrouillage ?'),
          content: Text("Es-tu sûr de vouloir déverrouiller ce concept ?"),
          actions: <Widget>[
            TextButton(
              child: const Text('Annuler'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: const Text('Déverrouiller'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                // هنا كنعيطو على الدالة ديال الفتح من الـ ViewModel
                ref.read(homeViewModelProvider.notifier).unlockTerm(term, context);
              },
            ),
          ],
        );
      },
    );
  }

  // --- دالة Pop-up ديال الإعلان ---
  void _showWatchAdDialog() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Clés épuisées !'),
          content: const Text(
              'Voulez-vous regarder une publicité pour obtenir 5 clés supplémentaires ?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Annuler'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: const Text('Regarder'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ref
                    .read(homeViewModelProvider.notifier)
                    .watchAdForKeys(context);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<HomePageState>(homeViewModelProvider, (previous, next) {
      if (next.error != null && (previous?.error != next.error)) {
        ToastManager.showErrorToast(context, next.error!);
      }
    });

    final state = ref.watch(homeViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('BioTerms'),
        elevation: 0,
        backgroundColor: AppColors.backgroundLight,
        foregroundColor: AppColors.textLight,
        actions: [
          if (state.userProfile != null)
            KeyCounterWidget(keyCount: state.userProfile!.keyCount),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(homeViewModelProvider.notifier).logout(context),
            tooltip: 'Se déconnercter',
          )
        ],
      ),
      backgroundColor: AppColors.backgroundLight,
      body: _buildBody(state),
    );
  }

  Widget _buildBody(HomePageState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.terms.isEmpty && state.error == null) {
      return const Center(child: Text('Aucun terme trouvé.'));
    }

    if (state.terms.isEmpty && state.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text('Erreur: ${state.error}', textAlign: TextAlign.center),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(homeViewModelProvider.notifier).fetchInitialData(),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        itemCount: state.terms.length + (state.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.terms.length) {
            return const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final term = state.terms[index];
          final isUnlocked = state.userProfile?.unlockedConceptIds.contains(term.id) ?? false;

          return TermCard(
            term: term,
            isUnlocked: isUnlocked,
            // 1. عند الضغط على اسم المفهوم
            onTermTap: () {
              if (isUnlocked) {
                // Navigate to DefinitionPage when unlocked
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DefinitionPage(), // Navigate to DefinitionPage
                  ),
                );
              } else {
                // Show SnackBar if locked
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Ce concept est verrouillé'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            // 2. عند الضغط على أيقونة القفل
            onLockTap: () {
              if (!isUnlocked) {
                // فقط إذا كان مقفول
                if ((state.userProfile?.keyCount ?? 0) > 0) {
                  // --- التصحيح هنا: عرض Pop-up ديال التأكيد ---
                  _showUnlockConfirmationDialog(term);
                } else {
                  // عرض Pop-up ديال الإعلان
                  _showWatchAdDialog();
                }
              } else {
                // ممكن نزيدو توست هنا إلا بغينا
                ToastManager.showInfoToast(context, "Ce terme est déjà déverrouillé.");
              }
            },
          );
        },
      ),
    );
  }
}