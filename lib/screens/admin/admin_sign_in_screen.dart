import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/sign_in_validators.dart';
import '../../localization/generated/app_localizations.dart';
import '../../providers/auth_providers.dart';
import '../../routing/app_routes.dart';
import '../../services/auth_service.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_container.dart';
import '../../widgets/glass/glass_scaffold.dart';
import '../../widgets/glass/glass_section_header.dart';
import '../../widgets/glass/glass_text_field.dart';

/// Administrator sign-in: email and password only (the standing rule, see
/// [AuthService] — no public registration, no "forgot password" link; the
/// one account is created in the Firebase Console by the owner).
class AdminSignInScreen extends ConsumerStatefulWidget {
  const AdminSignInScreen({super.key, this.from});

  /// The admin address the visitor asked for before being sent here (see
  /// [AppRoute.fromParam]); opened after signing in instead of the dashboard.
  final String? from;

  /// Where to go after signing in. Only an admin address of this app is
  /// accepted, never another site or the sign-in page itself, so the
  /// parameter cannot be used to send an administrator elsewhere.
  static String returnLocation(String? from) {
    final Uri? uri = from == null ? null : Uri.tryParse(from);
    final bool adminPath = uri != null &&
        !uri.hasScheme &&
        !uri.hasAuthority &&
        (uri.path == AppRoute.adminDashboard.path || uri.path.startsWith('${AppRoute.adminDashboard.path}/')) &&
        uri.path != AppRoute.adminSignIn.path;
    return adminPath ? uri.toString() : AppRoute.adminDashboard.path;
  }

  @override
  ConsumerState<AdminSignInScreen> createState() => _AdminSignInScreenState();
}

class _AdminSignInScreenState extends ConsumerState<AdminSignInScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      // Firebase starts only once an admin screen needs it (normally already
      // started by this screen's build); a failed attempt stays failed until
      // invalidated, so submitting again retries it.
      if (ref.read(firebaseInitProvider).hasError) ref.invalidate(firebaseInitProvider);
      await ref.read(firebaseInitProvider.future);
      final AuthService authService = ref.read(authServiceProvider);
      await authService.signIn(email: _email.text, password: _password.text);
      if (kDebugMode) {
        // The UID is what must match an `admins/{uid}` document in the
        // Firebase Console for this account to pass AdminGuard — never the
        // email or password, which this never logs.
        debugPrint('[AdminSignIn] Firebase Auth succeeded, uid=${authService.currentUser?.uid}');
      }
      if (mounted) context.go(AdminSignInScreen.returnLocation(widget.from));
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      if (kDebugMode) debugPrint('[AdminSignIn] sign-in failed: code=${e.code}');
      setState(() => _error = _friendlyError(l10n, e.code));
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.adminSignInGenericError);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _friendlyError(AppLocalizations l10n, String code) {
    return switch (code) {
      'invalid-email' => l10n.adminSignInInvalidEmail,
      'user-not-found' || 'wrong-password' || 'invalid-credential' => l10n.adminSignInWrongCredentials,
      'too-many-requests' => l10n.adminSignInTooManyRequests,
      'user-disabled' => l10n.adminSignInUserDisabled,
      _ => l10n.adminSignInGenericError,
    };
  }

  @override
  Widget build(BuildContext context) {
    // Starts Firebase while the administrator types, so signing in does not
    // wait for it (a listen: this screen never rebuilds when it resolves).
    ref.listen(firebaseInitProvider, (previous, next) {});
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return GlassScaffold(
      title: Text(l10n.adminSignInTitle),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: GlassCard(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: GlassContainer(
                        material: GlassMaterial.crystal,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        fill: colors.accentGold.withValues(alpha: 0.10),
                        edgeColor: colors.accentGold.withValues(alpha: 0.35),
                        showShadow: false,
                        blurBackdrop: false,
                        child: SizedBox.square(
                          dimension: 56,
                          child: ExcludeSemantics(
                            child: Icon(Icons.admin_panel_settings_outlined, color: colors.accentGold, size: 26),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    GlassSectionHeader(title: l10n.adminSignInTitle, subtitle: l10n.adminSignInSubtitle),
                    const SizedBox(height: AppSpacing.lg),
                    GlassTextFormField(
                      key: const ValueKey('admin-sign-in-email'),
                      label: l10n.adminSignInEmailLabel,
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      textDirection: TextDirection.ltr,
                      prefixIcon: Icons.alternate_email,
                      validator: (value) => SignInValidators.email(value, l10n),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    GlassTextFormField(
                      key: const ValueKey('admin-sign-in-password'),
                      label: l10n.adminSignInPasswordLabel,
                      controller: _password,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      textDirection: TextDirection.ltr,
                      prefixIcon: Icons.lock_outline,
                      onFieldSubmitted: (_) => _submit(),
                      validator: (value) => SignInValidators.password(value, l10n),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Semantics(
                        liveRegion: true,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.error_outline, size: 20, color: Theme.of(context).colorScheme.error),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                _error!,
                                style: TextStyle(color: Theme.of(context).colorScheme.error),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    GlassButton(
                      key: const ValueKey('admin-sign-in-submit'),
                      label: l10n.adminSignInSubmit,
                      expand: true,
                      loading: _submitting,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
