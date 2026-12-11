import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import 'auth_controller.dart';

class EmailAuthScreen extends StatefulWidget {
  const EmailAuthScreen({required this.controller, super.key});

  final AuthController controller;

  @override
  State<EmailAuthScreen> createState() => _EmailAuthScreenState();
}

class _EmailAuthScreenState extends State<EmailAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  bool _codeSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final sent = await widget.controller.requestCode(_emailController.text);
    if (!mounted || !sent) return;
    setState(() {
      _codeSent = true;
      _codeController.clear();
    });
  }

  Future<void> _resendCode() async {
    FocusScope.of(context).unfocus();
    final sent = await widget.controller.requestCode(_emailController.text);
    if (!mounted || !sent) return;
    setState(() => _codeController.clear());
  }

  Future<void> _verifyCode() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final verified = await widget.controller.verifyCode(
      _emailController.text,
      _codeController.text,
    );
    if (!mounted || !verified) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.text('accountSignIn'))),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: widget.controller,
          builder: (context, _) {
            final busy = widget.controller.isBusy;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          color: colors.primaryContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.mark_email_read_outlined,
                                  size: 40,
                                  color: colors.primary,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  l10n.text(
                                    _codeSent
                                        ? 'authCodeTitle'
                                        : 'authEmailTitle',
                                  ),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 8),
                                Text(l10n.text('authInvitedOnly')),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (_codeSent) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: colors.secondaryContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.mark_email_unread_outlined,
                                  color: colors.onSecondaryContainer,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    l10n.text('authCodeSentNotice'),
                                    style: TextStyle(
                                      color: colors.onSecondaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (!_codeSent)
                          TextFormField(
                            key: const Key('authEmail'),
                            controller: _emailController,
                            enabled: !busy,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              labelText: l10n.text('authEmailLabel'),
                              prefixIcon: const Icon(Icons.email_outlined),
                            ),
                            validator: (value) {
                              final email = value?.trim() ?? '';
                              final valid = RegExp(
                                r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                              ).hasMatch(email);
                              return valid
                                  ? null
                                  : l10n.text('authEmailInvalid');
                            },
                            onFieldSubmitted: (_) => _requestCode(),
                          )
                        else ...[
                          TextFormField(
                            key: const Key('authCode'),
                            controller: _codeController,
                            enabled: !busy,
                            autofocus: true,
                            keyboardType: TextInputType.number,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            textInputAction: TextInputAction.done,
                            maxLength: 6,
                            decoration: InputDecoration(
                              labelText: l10n.text('authCodeLabel'),
                              hintText: '000000',
                              prefixIcon: const Icon(Icons.pin_outlined),
                            ),
                            validator: (value) {
                              return RegExp(r'^\d{6}$')
                                      .hasMatch(value?.trim() ?? '')
                                  ? null
                                  : l10n.text('authCodeInvalid');
                            },
                            onFieldSubmitted: (_) => _verifyCode(),
                          ),
                          TextButton.icon(
                            onPressed: busy
                                ? null
                                : () => setState(() {
                                    _codeSent = false;
                                    _codeController.clear();
                                    widget.controller.clearError();
                                  }),
                            icon: const Icon(Icons.arrow_back),
                            label: Text(l10n.text('authEditEmail')),
                          ),
                        ],
                        if (widget.controller.errorKey != null) ...[
                          const SizedBox(height: 10),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              l10n.text(widget.controller.errorKey!),
                              key: const Key('authError'),
                              style: TextStyle(color: colors.error),
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          key: const Key('authSubmit'),
                          onPressed: busy
                              ? null
                              : _codeSent
                              ? _verifyCode
                              : _requestCode,
                          icon: busy
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  _codeSent
                                      ? Icons.verified_user_outlined
                                      : Icons.mark_email_read_outlined,
                                ),
                          label: Text(
                            l10n.text(
                              _codeSent ? 'authVerifyCode' : 'authSendCode',
                            ),
                          ),
                        ),
                        if (_codeSent) ...[
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            key: const Key('authResend'),
                            onPressed: busy ? null : _resendCode,
                            icon: const Icon(Icons.refresh),
                            label: Text(l10n.text('authResendCode')),
                          ),
                        ],
                        const SizedBox(height: 18),
                        Text(
                          l10n.text('authPrivacyNotice'),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 4,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(context)
                                      .pushNamed(AppRoutes.privacy),
                              child: Text(l10n.text('privacyPolicy')),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(context)
                                      .pushNamed(AppRoutes.terms),
                              child: Text(l10n.text('termsOfService')),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
