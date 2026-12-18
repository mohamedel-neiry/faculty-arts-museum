import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../providers/admin_providers.dart';
import '../../providers/auth_providers.dart';
import '../../theme/app_tokens.dart';
import '../glass/glass_button.dart';
import '../glass/glass_loading_indicator.dart';
import '../glass/glass_states.dart';

/// Shows [child] only to a signed-in administrator, confirmed live against
/// `admins/{uid}` (never from sign-in alone — see `firestore.rules` and
/// [isAdminProvider]). Every future admin route must be wrapped in this, so
/// that no dashboard page ever renders on sign-in state alone.
///
/// While [authStateProvider] or [isAdminProvider] is still resolving, shows
/// a loading state; on an error from either, an error state; signed out,
/// an unauthenticated state; signed in but without an `admins/{uid}`
/// document, an access-denied state.
class AdminGuard extends ConsumerWidget {
  const AdminGuard({super.key, required this.child, this.onSignIn});

  final Widget child;

  /// When set, the unauthenticated state shows a button calling this (the
  /// dashboard routes use it to open the sign-in screen). Null in the
  /// existing tested default: the message alone, unchanged.
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<User?> auth = ref.watch(authStateProvider);
    if (auth.isLoading) return const _AdminGuardLoading();
    if (auth.hasError) {
      return _AdminGuardError(
        error: auth.error!,
        // authStateProvider awaits firebaseInitProvider.future before
        // anything else; invalidating only authStateProvider would just
        // re-await the SAME already-failed future and error again
        // instantly. Invalidating firebaseInitProvider too starts a fresh
        // Firebase.initializeApp attempt.
        onRetry: () {
          ref.invalidate(firebaseInitProvider);
          ref.invalidate(authStateProvider);
        },
      );
    }
    if (auth.value == null) {
      return _AdminGuardMessage(titleKey: _AdminMessageKey.unauthenticated, onSignIn: onSignIn);
    }

    final AsyncValue<bool> isAdmin = ref.watch(isAdminProvider);
    return isAdmin.when(
      data: (admin) {
        if (!admin) return const _AdminGuardMessage(titleKey: _AdminMessageKey.denied);
        return child;
      },
      loading: () => const _AdminGuardLoading(),
      error: (error, _) => _AdminGuardError(error: error, onRetry: () => ref.invalidate(isAdminProvider)),
    );
  }
}

class _AdminGuardLoading extends StatelessWidget {
  const _AdminGuardLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      key: ValueKey('admin-guard-checking'),
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
      child: Center(child: GlassLoadingIndicator()),
    );
  }
}

class _AdminGuardError extends StatelessWidget {
  const _AdminGuardError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      key: const ValueKey('admin-guard-error'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
      child: Center(
        child: GlassErrorState(title: l10n.adminAccessError, onRetry: onRetry),
      ),
    );
  }
}

enum _AdminMessageKey { unauthenticated, denied }

class _AdminGuardMessage extends StatelessWidget {
  const _AdminGuardMessage({required this.titleKey, this.onSignIn});

  final _AdminMessageKey titleKey;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool unauthenticated = titleKey == _AdminMessageKey.unauthenticated;
    return Padding(
      key: ValueKey(unauthenticated ? 'admin-guard-unauthenticated' : 'admin-guard-denied'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
      child: Center(
        child: GlassEmptyState(
          icon: Icons.lock_outline,
          title: unauthenticated ? l10n.adminAccessUnauthenticated : l10n.adminAccessDenied,
          action: unauthenticated && onSignIn != null
              ? GlassButton(
                  key: const ValueKey('admin-guard-sign-in-action'),
                  label: l10n.adminSignInAction,
                  onPressed: onSignIn,
                )
              : null,
        ),
      ),
    );
  }
}
