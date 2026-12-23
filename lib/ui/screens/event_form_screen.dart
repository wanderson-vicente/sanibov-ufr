import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/date_utils.dart';
import '../../domain/models/evento_sanitario.dart';
import '../../l10n/app_localizations.dart';
import '../state/app_state.dart';

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, this.initialAnimalId});

  final int? initialAnimalId;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  int? _animalId;
  String _tipoEvento = 'vacinacao';
  late final TextEditingController _dateCtrl;
  final _descCtrl = TextEditingController();
  final _respCtrl = TextEditingController();

  // Vaccination
  final _vacTypeCtrl = TextEditingController();
  final _vacFabCtrl = TextEditingController();
  final _vacLotCtrl = TextEditingController();
  final _vacDoseCtrl = TextEditingController();
  final _vacNextCtrl = TextEditingController();

  // Treatment
  final _medCtrl = TextEditingController();
  final _dosageCtrl = TextEditingController();
  final _routeCtrl = TextEditingController();
  final _carenciaCtrl = TextEditingController();
  final _reviewDateCtrl = TextEditingController();
  final _leadDaysCtrl = TextEditingController(text: '0');

  // Movement
  String _movType = 'transferencia_interna';
  final _originCtrl = TextEditingController();
  final _destCtrl = TextEditingController();
  int? _destLoteId;
  final _gtaCtrl = TextEditingController();

  // Weighing
  final _weightCtrl = TextEditingController();

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    final activeAnimals = state.animals.where((a) => a.ativo).toList();
    _animalId = widget.initialAnimalId ??
        (activeAnimals.isNotEmpty ? activeAnimals.first.id : null);
    _dateCtrl = TextEditingController(
      text: AppDateUtils.isoToBrDate(AppDateUtils.todayIso()),
    );
    _respCtrl.text = state.produtor?.nome ?? '';
    _leadDaysCtrl.text = '${state.prefs.vaccinationLeadDays}';
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _descCtrl.dispose();
    _respCtrl.dispose();
    _vacTypeCtrl.dispose();
    _vacFabCtrl.dispose();
    _vacLotCtrl.dispose();
    _vacDoseCtrl.dispose();
    _vacNextCtrl.dispose();
    _medCtrl.dispose();
    _dosageCtrl.dispose();
    _routeCtrl.dispose();
    _carenciaCtrl.dispose();
    _reviewDateCtrl.dispose();
    _leadDaysCtrl.dispose();
    _originCtrl.dispose();
    _destCtrl.dispose();
    _gtaCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate() || _animalId == null) return;

    final dateIso = AppDateUtils.brToIsoDate(_dateCtrl.text.trim());
    if (dateIso == null) {
      setState(() => _error = l10n.invalidDate);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      Vacinacao? vac;
      Tratamento? trat;
      Movimentacao? mov;
      double? newWeight;
      int? leadDays = int.tryParse(_leadDaysCtrl.text.trim());

      if (_tipoEvento == 'vacinacao') {
        String? nextIso;
        if (_vacNextCtrl.text.trim().isNotEmpty) {
          nextIso = AppDateUtils.brToIsoDate(_vacNextCtrl.text.trim());
          if (nextIso == null) {
            setState(() => _error = l10n.invalidDate);
            return;
          }
        }
        vac = Vacinacao(
          tipoVacina: _vacTypeCtrl.text.trim(),
          fabricante: _vacFabCtrl.text.trim().isEmpty ? null : _vacFabCtrl.text.trim(),
          loteVacina: _vacLotCtrl.text.trim().isEmpty ? null : _vacLotCtrl.text.trim(),
          doseMl: double.tryParse(_vacDoseCtrl.text.trim().replaceAll(',', '.')),
          dataProxDose: nextIso,
        );
      } else if (_tipoEvento == 'tratamento') {
        String? revIso;
        if (_reviewDateCtrl.text.trim().isNotEmpty) {
          revIso = AppDateUtils.brToIsoDate(_reviewDateCtrl.text.trim());
          if (revIso == null) {
            setState(() => _error = l10n.invalidDate);
            return;
          }
        }
        trat = Tratamento(
          medicamento: _medCtrl.text.trim(),
          dosagem: _dosageCtrl.text.trim().isEmpty ? null : _dosageCtrl.text.trim(),
          viaAplicacao: _routeCtrl.text.trim().isEmpty ? null : _routeCtrl.text.trim(),
          carenciaDias: int.tryParse(_carenciaCtrl.text.trim()),
          dataRevisao: revIso,
        );
        leadDays ??= 0;
      } else if (_tipoEvento == 'movimentacao') {
        mov = Movimentacao(
          tipoMovimentacao: _movType,
          origem: _originCtrl.text.trim().isEmpty ? null : _originCtrl.text.trim(),
          destino: _destCtrl.text.trim().isEmpty ? null : _destCtrl.text.trim(),
          loteDestinoId: _destLoteId,
          numeroGta: _gtaCtrl.text.trim().isEmpty ? null : _gtaCtrl.text.trim(),
        );
      } else if (_tipoEvento == 'pesagem') {
        newWeight =
            double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.'));
        if (newWeight == null || newWeight < 0) {
          setState(() => _error = l10n.invalidNumber);
          return;
        }
      }

      final evento = EventoSanitario(
        uuid: const Uuid().v4(),
        animalId: _animalId!,
        tipoEvento: _tipoEvento,
        dataEvento: dateIso,
        descricao: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        responsavel: _respCtrl.text.trim().isEmpty ? null : _respCtrl.text.trim(),
        updatedAt: AppDateUtils.nowUtcIso(),
      );

      await context.read<AppState>().registerEvent(
            evento: evento,
            vacinacao: vac,
            tratamento: trat,
            movimentacao: mov,
            novoPesoKg: newWeight,
            antecedenciaAlertaDias: leadDays,
          );

      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();
    final activeAnimals = state.animals.where((a) => a.ativo).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.registerEvent)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.shade700),
                ),
                child: Text(_error!),
              ),
            DropdownButtonFormField<int>(
              initialValue: _animalId,
              decoration: InputDecoration(labelText: l10n.animalLabel),
              items: [
                for (final a in activeAnimals)
                  DropdownMenuItem(
                    value: a.id,
                    child: Text('${a.identificacao} (${a.raca ?? '-'})'),
                  ),
              ],
              onChanged: (v) => setState(() => _animalId = v),
              validator: (v) => v == null ? l10n.requiredField : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _tipoEvento,
              decoration: InputDecoration(labelText: l10n.eventTypeLabel),
              items: [
                DropdownMenuItem(
                  value: 'vacinacao',
                  child: Text(l10n.eventVaccination),
                ),
                DropdownMenuItem(
                  value: 'tratamento',
                  child: Text(l10n.eventTreatment),
                ),
                DropdownMenuItem(
                  value: 'nascimento',
                  child: Text(l10n.eventBirth),
                ),
                DropdownMenuItem(
                  value: 'obito',
                  child: Text(l10n.eventDeath),
                ),
                DropdownMenuItem(
                  value: 'movimentacao',
                  child: Text(l10n.eventMovement),
                ),
                DropdownMenuItem(
                  value: 'pesagem',
                  child: Text(l10n.eventWeighing),
                ),
                DropdownMenuItem(
                  value: 'outro',
                  child: Text(l10n.eventOther),
                ),
              ],
              onChanged: (v) => setState(() => _tipoEvento = v ?? 'vacinacao'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dateCtrl,
              decoration: InputDecoration(labelText: l10n.eventDateLabel),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
            ),
            const SizedBox(height: 12),
            if (_tipoEvento == 'vacinacao') ...[
              TextFormField(
                controller: _vacTypeCtrl,
                decoration: InputDecoration(labelText: l10n.vaccineTypeLabel),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _vacFabCtrl,
                decoration: InputDecoration(labelText: l10n.manufacturerLabel),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _vacLotCtrl,
                decoration: InputDecoration(labelText: l10n.vaccineLotLabel),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _vacDoseCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l10n.doseMlLabel),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _vacNextCtrl,
                decoration: InputDecoration(labelText: l10n.nextDoseDateLabel),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _leadDaysCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.leadDaysLabel),
              ),
            ],
            if (_tipoEvento == 'tratamento') ...[
              TextFormField(
                controller: _medCtrl,
                decoration: InputDecoration(labelText: l10n.medicationLabel),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _dosageCtrl,
                decoration: InputDecoration(labelText: l10n.dosageLabel),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _routeCtrl,
                decoration: InputDecoration(labelText: l10n.routeLabel),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _carenciaCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.withdrawalDaysLabel),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _reviewDateCtrl,
                decoration: InputDecoration(labelText: l10n.reviewDateLabel),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _leadDaysCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.leadDaysLabel),
              ),
            ],
            if (_tipoEvento == 'movimentacao') ...[
              DropdownButtonFormField<String>(
                initialValue: _movType,
                decoration: InputDecoration(labelText: l10n.movementTypeLabel),
                items: [
                  DropdownMenuItem(
                    value: 'transferencia_interna',
                    child: Text(l10n.movInternalTransfer),
                  ),
                  DropdownMenuItem(value: 'entrada', child: Text(l10n.movEntry)),
                  DropdownMenuItem(value: 'saida', child: Text(l10n.movExit)),
                  DropdownMenuItem(value: 'venda', child: Text(l10n.movSale)),
                  DropdownMenuItem(
                    value: 'abate',
                    child: Text(l10n.movSlaughter),
                  ),
                ],
                onChanged: (v) =>
                    setState(() => _movType = v ?? 'transferencia_interna'),
              ),
              if (_movType == 'transferencia_interna') ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<int?>(
                  initialValue: _destLoteId,
                  decoration: InputDecoration(labelText: l10n.destLotLabel),
                  items: [
                    for (final l in state.lotes)
                      DropdownMenuItem(value: l.id, child: Text(l.nome)),
                  ],
                  onChanged: (v) => setState(() => _destLoteId = v),
                ),
              ],
              const SizedBox(height: 10),
              TextFormField(
                controller: _originCtrl,
                decoration: InputDecoration(labelText: l10n.originLabel),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _destCtrl,
                decoration: InputDecoration(labelText: l10n.destinationLabel),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _gtaCtrl,
                decoration: InputDecoration(labelText: l10n.gtaNumberLabel),
              ),
            ],
            if (_tipoEvento == 'pesagem') ...[
              TextFormField(
                controller: _weightCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l10n.weightKgLabel),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _respCtrl,
              decoration: InputDecoration(labelText: l10n.responsibleLabel),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: InputDecoration(labelText: l10n.descriptionLabel),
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
