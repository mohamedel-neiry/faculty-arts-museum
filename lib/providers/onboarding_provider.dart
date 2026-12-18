import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/onboarding_repository.dart';
import 'core_providers.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepository(ref.watch(preferencesServiceProvider)),
);

/// Whether the visitor has finished (or skipped) the onboarding introduction.
final onboardingProvider = NotifierProvider<OnboardingNotifier, bool>(OnboardingNotifier.new);

class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(onboardingRepositoryProvider).isCompleted();

  /// Called when the visitor finishes or skips the introduction.
  ///
  /// The state changes first on purpose: even if the browser storage write
  /// fails, the visitor is not sent back to the introduction during this
  /// visit (it would only show again on the next one).
  Future<void> complete() async {
    if (state) return;
    state = true;
    await ref.read(onboardingRepositoryProvider).markCompleted();
  }

  /// Shows the introduction again at the next start.
  Future<void> reset() async {
    state = false;
    await ref.read(onboardingRepositoryProvider).reset();
  }
}
