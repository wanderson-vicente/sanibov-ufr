import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/date_utils.dart';
import '../../core/number_utils.dart';
import '../../data/repositories/sanibov_repository.dart';
import '../../domain/models/animal.dart';
import '../../domain/models/evento_sanitario.dart';
import '../../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';
import 'event_form_screen.dart';

class HerdScreen extends StatefulWidget {
  const HerdScreen({super.key});

  @override
  State<HerdScreen> createState() => _HerdScreenState();
}

class _HerdScreenState extends State<HerdScreen> {
  String _query = '';
  int? _filterLoteId;
  String? _filterStatus;
  bool _includeInactive = false;

  String _statusLabel(AppLocalizations l10n, String status) {
    switch (status) {
      case 'em_dia':
        return l10n.statusUpToDate;
      case 'atrasado':
        return l10n.statusOverdue;
      case 'pendente':
        return l10n.statusPending;
      default:
        return l10n.statusUnknown;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();
    final lotesById = {for (final l in state.lotes) if (l.id != null) l.id!: l};

    final filtered = state.animals.where((a) {
      if (!_includeInactive && !a.ativo) return false;
      if (_filterLoteId != null && a.loteId != _filterLoteId) return false;
      if (_filterStatus != null && a.statusVacinal != _filterStatus) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        final matchTag = a.identificacao.toLowerCase().contains(q);
        final matchBreed = (a.raca ?? '').toLowerCase().contains(q);
        if (!matchTag && !matchBreed) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: l10n.searchByTag,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 170,
                      child: DropdownButtonFormField<int?>(
                        isExpanded: true,
                        initialValue: _filterLoteId,
                        decoration: InputDecoration(
                          labelText: l10n.lotLabel,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        items: [
                          DropdownMenuItem<int?>(
                            value: null,
                            child: Text(l10n.allLots),
                          ),
                          for (final l in state.lotes)
                            DropdownMenuItem<int?>(
                              value: l.id,
                              child: Text(l.nome, overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: (v) => setState(() => _filterLoteId = v),
                      ),
                    ),
                    SizedBox(
                      width: 170,
                      child: DropdownButtonFormField<String?>(
                        isExpanded: true,
                        initialValue: _filterStatus,
                        decoration: InputDecoration(
                          labelText: l10n.allStatuses,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(l10n.allStatuses),
                          ),
                          DropdownMenuItem(
                            value: 'em_dia',
                            child: Text(l10n.statusUpToDate),
                          ),
                          DropdownMenuItem(
                            value: 'pendente',
                            child: Text(l10n.statusPending),
                          ),
                          DropdownMenuItem(
                            value: 'atrasado',
                            child: Text(l10n.statusOverdue),
                          ),
                        ],
                        onChanged: (v) => setState(() => _filterStatus = v),
                      ),
                    ),
                    FilterChip(
                      selected: _includeInactive,
                      label: Text(l10n.includeInactive),
                      onSelected: (v) => setState(() => _includeInactive = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.pets_outlined, size: 48),
                          const SizedBox(height: 10),
                          Text(
                            l10n.noAnimalsFound,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AnimalFormScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.add),
                            label: Text(l10n.registerFirstAnimal),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) {
                      final a = filtered[idx];
                      final loteNome = a.loteId != null
                          ? (lotesById[a.loteId!]?.nome ?? l10n.noLot)
                          : l10n.noLot;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(
                            a.identificacao +
                                (a.ativo ? '' : l10n.inactiveSuffix),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${a.raca ?? '-'} • ${a.sexo} • $loteNome'
                                '${a.pesoKg != null ? ' • ${AppNumberUtils.formatDecimalBr(a.pesoKg!)} kg' : ''}',
                              ),
                              const SizedBox(height: 6),
                              StatusBadge(
                                status: a.statusVacinal,
                                label: _statusLabel(l10n, a.statusVacinal),
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AnimalDetailScreen(animal: a),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AnimalFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(l10n.newAnimal),
      ),
    );
  }
}

class AnimalFormScreen extends StatefulWidget {
  const AnimalFormScreen({super.key, this.existing});

  final Animal? existing;

  @override
  State<AnimalFormScreen> createState() => _AnimalFormScreenState();
}

class _AnimalFormScreenState extends State<AnimalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tagCtrl;
  late final TextEditingController _breedCtrl;
  late final TextEditingController _birthCtrl;
  late final TextEditingController _weightCtrl;
  late String _sexo;
  int? _loteId;
  bool _saving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _tagCtrl = TextEditingController(text: e?.identificacao ?? '');
    _breedCtrl = TextEditingController(text: e?.raca ?? '');
    _birthCtrl = TextEditingController(
      text: e?.dataNascimento != null
          ? AppDateUtils.isoToBrDate(e!.dataNascimento)
          : '',
    );
    _weightCtrl = TextEditingController(
      text: e?.pesoKg != null ? AppNumberUtils.formatDecimalBr(e!.pesoKg!) : '',
    );
    _sexo = e?.sexo ?? 'F';
    final state = context.read<AppState>();
    _loteId = e?.loteId ?? state.lastUsedLoteId;
  }

  @override
  void dispose() {
    _tagCtrl.dispose();
    _breedCtrl.dispose();
    _birthCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _errorText = null;
    });

    try {
      final state = context.read<AppState>();
      String? birthIso;
      if (_birthCtrl.text.trim().isNotEmpty) {
        birthIso = AppDateUtils.brToIsoDate(_birthCtrl.text.trim());
        if (birthIso == null) {
          setState(() => _errorText = l10n.invalidDate);
          return;
        }
      }

      final weightText = _weightCtrl.text.trim();
      final weight = weightText.isEmpty
          ? null
          : AppNumberUtils.parseDecimal(weightText);
      if (weightText.isNotEmpty && (weight == null || weight < 0)) {
        setState(() => _errorText = l10n.invalidNumber);
        return;
      }

      final existing = widget.existing;
      final model = Animal(
        id: existing?.id,
        uuid: existing?.uuid ?? const Uuid().v4(),
        propriedadeId: existing?.propriedadeId ?? state.propriedade!.id!,
        loteId: _loteId,
        identificacao: _tagCtrl.text.trim(),
        raca: _breedCtrl.text.trim().isEmpty ? null : _breedCtrl.text.trim(),
        sexo: _sexo,
        dataNascimento: birthIso,
        pesoKg: weight,
        statusVacinal: existing?.statusVacinal ?? 'pendente',
        ativo: existing?.ativo ?? true,
        updatedAt: AppDateUtils.nowUtcIso(),
      );

      await state.saveAnimal(model, isEdit: existing != null);
      if (mounted) Navigator.pop(context, true);
    } on DuplicateTagException {
      setState(() => _errorText = l10n.duplicateTagError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? l10n.newAnimal : l10n.edit),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_errorText != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.shade700),
                ),
                child: Text(
                  _errorText!,
                  style: TextStyle(color: Colors.red.shade900),
                ),
              ),
            TextFormField(
              controller: _tagCtrl,
              decoration: InputDecoration(labelText: l10n.tagLabel),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _breedCtrl,
              decoration: InputDecoration(labelText: l10n.breedLabel),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _sexo,
              decoration: InputDecoration(labelText: l10n.sexLabel),
              items: [
                DropdownMenuItem(value: 'F', child: Text(l10n.sexFemale)),
                DropdownMenuItem(value: 'M', child: Text(l10n.sexMale)),
              ],
              onChanged: (v) => setState(() => _sexo = v ?? 'F'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              initialValue: _loteId,
              decoration: InputDecoration(labelText: l10n.lotLabel),
              items: [
                DropdownMenuItem<int?>(value: null, child: Text(l10n.noLot)),
                for (final l in state.lotes)
                  DropdownMenuItem<int?>(value: l.id, child: Text(l.nome)),
              ],
              onChanged: (v) => setState(() => _loteId = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _birthCtrl,
              decoration: InputDecoration(labelText: l10n.birthDateLabel),
              keyboardType: TextInputType.datetime,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _weightCtrl,
              decoration: InputDecoration(labelText: l10n.weightKgLabel),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save),
              label: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimalDetailScreen extends StatelessWidget {
  const AnimalDetailScreen({super.key, required this.animal});

  final Animal animal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();
    final latest = state.animals
        .where((a) => a.id == animal.id)
        .firstOrNull ?? animal;

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.animalDetailTitle}: ${latest.identificacao}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AnimalFormScreen(existing: latest),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<EventoSanitario>>(
        future: state.repository.listEventsForAnimal(latest.id!),
        builder: (context, snapshot) {
          final events = snapshot.data ?? const [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        latest.identificacao,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text('${l10n.breedLabel}: ${latest.raca ?? '-'}'),
                      Text('${l10n.sexLabel}: ${latest.sexo}'),
                      Text(
                        '${l10n.weightKgLabel}: '
                        '${latest.pesoKg != null ? AppNumberUtils.formatDecimalBr(latest.pesoKg!) : '-'}',
                      ),
                      Text(
                        '${l10n.birthDateLabel}: '
                        '${latest.dataNascimento != null ? AppDateUtils.isoToBrDate(latest.dataNascimento) : '-'}',
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EventFormScreen(initialAnimalId: latest.id),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add),
                        label: Text(l10n.registerEvent),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.eventHistory,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (events.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.noEventsYet),
                  ),
                )
              else
                for (final e in events)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.event_note),
                      title: Text(
                        '${e.tipoEvento.toUpperCase()} — ${AppDateUtils.isoToBrDate(e.dataEvento)}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text([
                        if (e.vacinacao != null) 'Vacina: ${e.vacinacao!.tipoVacina}',
                        if (e.tratamento != null) 'Med.: ${e.tratamento!.medicamento}',
                        if (e.movimentacao != null)
                          'Mov.: ${e.movimentacao!.tipoMovimentacao}',
                        if (e.descricao != null && e.descricao!.isNotEmpty)
                          e.descricao!,
                      ].join(' • ')),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
