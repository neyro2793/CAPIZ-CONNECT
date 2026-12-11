import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'data/suggestion_repository.dart';
import 'data/suggestion_store.dart';
import 'models/content_suggestion.dart';

class SuggestionFormScreen extends StatefulWidget {
  const SuggestionFormScreen({
    required this.store,
    required this.authController,
    required this.request,
    this.repository,
    super.key,
  });

  final SuggestionStore store;
  final AuthController authController;
  final SuggestionRepository? repository;
  final SuggestionRequest request;

  @override
  State<SuggestionFormScreen> createState() => _SuggestionFormScreenState();
}

class _SuggestionFormScreenState extends State<SuggestionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _targetNameController;
  late final TextEditingController _detailsController;
  final _sourceController = TextEditingController();
  late SuggestionModule _module;
  late SuggestionAction _action;
  bool _busy = false;
  ContentSuggestion? _saved;

  bool get _fixedTarget => widget.request.targetName.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _module = widget.request.module;
    _action = widget.request.action;
    _targetNameController = TextEditingController(
      text: widget.request.targetName,
    );
    _detailsController = TextEditingController();
  }

  @override
  void dispose() {
    _targetNameController.dispose();
    _detailsController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  String? _validateSource(String? value) {
    final l10n = AppLocalizations.of(context);
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return l10n.text('suggestionSourceValidation');
    }
    return null;
  }

  Future<ContentSuggestion> _saveLocally() async {
    final saved = _saved;
    if (saved != null) return saved;
    final suggestion = await widget.store.add(
      module: _module,
      action: _action,
      targetId: _action == SuggestionAction.update
          ? widget.request.targetId
          : null,
      targetName: _targetNameController.text,
      details: _detailsController.text,
      sourceUrl: _sourceController.text,
    );
    _saved = suggestion;
    return suggestion;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _busy) return;
    setState(() => _busy = true);
    await _saveLocally();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context).text('suggestionSavedLocal'),
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  Future<void> _submit() async {
    final repository = widget.repository;
    if (!_formKey.currentState!.validate() ||
        _busy ||
        repository == null ||
        widget.authController.account == null) {
      return;
    }
    setState(() => _busy = true);
    final suggestion = await _saveLocally();
    try {
      final remoteId = await repository.submit(suggestion);
      await widget.store.markSubmitted(suggestion.id, remoteId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).text('suggestionSubmitted'),
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } on Object {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).text('suggestionSubmitFailedSaved'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signedIn = widget.authController.account != null;
    final canSubmit = signedIn && widget.repository != null;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.text('suggestAdditionUpdate'))),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.text('suggestionModerationNotice')),
                  ),
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<SuggestionModule>(
                  key: Key('suggestion-module-${_module.name}'),
                  initialValue: _module,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.text('suggestionArea'),
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: [
                    for (final module in SuggestionModule.values)
                      DropdownMenuItem(
                        value: module,
                        child: Text(
                          l10n.text('suggestionModule${module.name}'),
                        ),
                      ),
                  ],
                  onChanged: _fixedTarget || _busy
                      ? null
                      : (value) {
                          if (value != null) setState(() => _module = value);
                        },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<SuggestionAction>(
                  key: Key('suggestion-action-${_action.name}'),
                  initialValue: _action,
                  decoration: InputDecoration(
                    labelText: l10n.text('suggestionType'),
                    prefixIcon: const Icon(Icons.edit_note_outlined),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: SuggestionAction.add,
                      child: Text(l10n.text('suggestionAdd')),
                    ),
                    DropdownMenuItem(
                      value: SuggestionAction.update,
                      child: Text(l10n.text('suggestionUpdate')),
                    ),
                  ],
                  onChanged: _fixedTarget || _busy
                      ? null
                      : (value) {
                          if (value != null) setState(() => _action = value);
                        },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('suggestionTargetName'),
                  controller: _targetNameController,
                  readOnly: _fixedTarget,
                  maxLength: 160,
                  decoration: InputDecoration(
                    labelText: l10n.text('suggestionTargetName'),
                    hintText: l10n.text('suggestionTargetHint'),
                  ),
                  validator: (value) => (value?.trim().length ?? 0) >= 2
                      ? null
                      : l10n.text('suggestionTargetValidation'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('suggestionDetails'),
                  controller: _detailsController,
                  minLines: 5,
                  maxLines: 9,
                  maxLength: 4000,
                  decoration: InputDecoration(
                    labelText: l10n.text('suggestionDetails'),
                    hintText: l10n.text('suggestionDetailsHint'),
                    alignLabelWithHint: true,
                  ),
                  validator: (value) => (value?.trim().length ?? 0) >= 10
                      ? null
                      : l10n.text('suggestionDetailsValidation'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('suggestionSource'),
                  controller: _sourceController,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    labelText: l10n.text('suggestionSourceOptional'),
                    hintText: 'https://…',
                    prefixIcon: const Icon(Icons.verified_outlined),
                  ),
                  validator: _validateSource,
                ),
                const SizedBox(height: 12),
                Text(l10n.text('suggestionPrivacyNotice')),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  key: const Key('saveSuggestionLocal'),
                  onPressed: _busy ? null : _save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(l10n.text('saveSuggestionLocal')),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  key: const Key('submitSuggestionRemote'),
                  onPressed: canSubmit && !_busy ? _submit : null,
                  icon: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_outlined),
                  label: Text(l10n.text('submitForReview')),
                ),
                if (!canSubmit) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.text('suggestionSignInToSubmit'),
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
