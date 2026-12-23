import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _producerCtrl = TextEditingController();
  final _municipalityCtrl =
      TextEditingController(text: AppConstants.defaultMunicipality);
  final _ufCtrl = TextEditingController(text: AppConstants.defaultUf);
  final _propertyCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _producerCtrl.dispose();
    _municipalityCtrl.dispose();
    _ufCtrl.dispose();
    _propertyCtrl.dispose();
    _codeCtrl.dispose();
    _areaCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final areaText = _areaCtrl.text.trim().replaceAll(',', '.');
      final area = areaText.isEmpty ? null : double.tryParse(areaText);
      await context.read<AppState>().completeOnboarding(
            nomeProdutor: _producerCtrl.text.trim(),
            municipio: _municipalityCtrl.text.trim(),
            uf: _ufCtrl.text.trim().toUpperCase(),
            nomePropriedade: _propertyCtrl.text.trim(),
            codigoOficial: _codeCtrl.text.trim(),
            areaHa: area,
          );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDemo() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.loadDemoConfirmTitle),
        content: Text(l10n.loadDemoConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await context.read<AppState>().loadDemoData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.demoDataLoaded)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.agriculture,
                      size: 56,
                      color: AppTheme.primaryGreen,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.onboardingTitle,
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.onboardingSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _producerCtrl,
                      decoration:
                          InputDecoration(labelText: l10n.producerNameLabel),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _propertyCtrl,
                      decoration:
                          InputDecoration(labelText: l10n.propertyNameLabel),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: _municipalityCtrl,
                            decoration: InputDecoration(
                              labelText: l10n.municipalityLabel,
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? l10n.requiredField
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _ufCtrl,
                            maxLength: 2,
                            decoration: InputDecoration(
                              labelText: l10n.stateLabel,
                              counterText: '',
                            ),
                            validator: (v) => (v == null || v.trim().length != 2)
                                ? l10n.requiredField
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _codeCtrl,
                      decoration:
                          InputDecoration(labelText: l10n.officialCodeLabel),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _areaCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: l10n.areaHaLabel),
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton.icon(
                      onPressed: _saving ? null : _submit,
                      icon: const Icon(Icons.check),
                      label: Text(l10n.saveAndStart),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _saving ? null : _confirmDemo,
                      icon: const Icon(Icons.science_outlined),
                      label: Text(l10n.loadDemoData),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => showPrivacyNoticeDialog(
                        context,
                        title: l10n.privacyNoticeTitle,
                        body: l10n.privacyNoticeBody,
                        closeLabel: l10n.close,
                      ),
                      icon: const Icon(Icons.privacy_tip_outlined),
                      label: Text(l10n.privacyNoticeButton),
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
