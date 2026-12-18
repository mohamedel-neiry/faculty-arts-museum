import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../providers/auth_providers.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_scaffold.dart';
import '../../widgets/glass/glass_section_header.dart';
import '../../widgets/glass/glass_text_field.dart';

/// Administrator sign-in: email and password only (the standing rule, see
/// [AuthService] — no public registration, no "forgot password" link; the
/// one account is created in the Firebase Console by the owner).
class AdminSignInScreen extends ConsumerStatefulWidget {
  const AdminSignInScreen({super.key});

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
      await ref.read(authServiceProvider).signIn(email: _email.text, password: _password.text);
      if (mounted) context.go(AppRoute.adminDashboard.path);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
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
                      validator: (value) =>
                          (value == null || value.trim().isEmpty) ? l10n.adminSignInEmailRequired : null,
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
                      onFieldSubmitted: (_) => _submit(),
                      validator: (value) =>
                          (value == null || value.isEmpty) ? l10n.adminSignInPasswordRequired : null,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _error!,
                          style: TextStyle(color: Theme.of(context).colorScheme.error),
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
