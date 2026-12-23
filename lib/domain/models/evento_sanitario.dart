class EventoSanitario {
  const EventoSanitario({
    this.id,
    required this.uuid,
    required this.animalId,
    required this.tipoEvento,
    required this.dataEvento,
    this.descricao,
    this.responsavel,
    required this.updatedAt,
    this.syncStatus = 'pending',
    this.deletedAt,
    this.vacinacao,
    this.tratamento,
    this.movimentacao,
  });

  final int? id;
  final String uuid;
  final int animalId;
  final String tipoEvento;
  final String dataEvento;
  final String? descricao;
  final String? responsavel;
  final String updatedAt;
  final String syncStatus;
  final String? deletedAt;

  // Optional joined details
  final Vacinacao? vacinacao;
  final Tratamento? tratamento;
  final Movimentacao? movimentacao;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'uuid': uuid,
        'animal_id': animalId,
        'tipo_evento': tipoEvento,
        'data_evento': dataEvento,
        'descricao': descricao,
        'responsavel': responsavel,
        'updated_at': updatedAt,
        'sync_status': syncStatus,
        'deleted_at': deletedAt,
      };

  factory EventoSanitario.fromMap(Map<String, Object?> map) => EventoSanitario(
        id: map['id'] as int?,
        uuid: map['uuid'] as String,
        animalId: map['animal_id'] as int,
        tipoEvento: map['tipo_evento'] as String,
        dataEvento: map['data_evento'] as String,
        descricao: map['descricao'] as String?,
        responsavel: map['responsavel'] as String?,
        updatedAt: map['updated_at'] as String,
        syncStatus: (map['sync_status'] as String?) ?? 'pending',
        deletedAt: map['deleted_at'] as String?,
      );

  EventoSanitario copyWith({
    int? id,
    Vacinacao? vacinacao,
    Tratamento? tratamento,
    Movimentacao? movimentacao,
  }) =>
      EventoSanitario(
        id: id ?? this.id,
        uuid: uuid,
        animalId: animalId,
        tipoEvento: tipoEvento,
        dataEvento: dataEvento,
        descricao: descricao,
        responsavel: responsavel,
        updatedAt: updatedAt,
        syncStatus: syncStatus,
        deletedAt: deletedAt,
        vacinacao: vacinacao ?? this.vacinacao,
        tratamento: tratamento ?? this.tratamento,
        movimentacao: movimentacao ?? this.movimentacao,
      );
}

class Vacinacao {
  const Vacinacao({
    this.id,
    this.eventoId,
    this.campanhaId,
    required this.tipoVacina,
    this.fabricante,
    this.loteVacina,
    this.doseMl,
    this.dataProxDose,
  });

  final int? id;
  final int? eventoId;
  final int? campanhaId;
  final String tipoVacina;
  final String? fabricante;
  final String? loteVacina;
  final double? doseMl;
  final String? dataProxDose;

  Map<String, Object?> toMap({int? overrideEventoId}) => {
        if (id != null) 'id': id,
        'evento_id': overrideEventoId ?? eventoId,
        'campanha_id': campanhaId,
        'tipo_vacina': tipoVacina,
        'fabricante': fabricante,
        'lote_vacina': loteVacina,
        'dose_ml': doseMl,
        'data_prox_dose': dataProxDose,
      };

  factory Vacinacao.fromMap(Map<String, Object?> map) => Vacinacao(
        id: map['id'] as int?,
        eventoId: map['evento_id'] as int?,
        campanhaId: map['campanha_id'] as int?,
        tipoVacina: map['tipo_vacina'] as String,
        fabricante: map['fabricante'] as String?,
        loteVacina: map['lote_vacina'] as String?,
        doseMl: (map['dose_ml'] as num?)?.toDouble(),
        dataProxDose: map['data_prox_dose'] as String?,
      );
}

class Tratamento {
  const Tratamento({
    this.id,
    this.eventoId,
    required this.medicamento,
    this.dosagem,
    this.viaAplicacao,
    this.carenciaDias,
    this.dataRevisao,
    this.observacoes,
  });

  final int? id;
  final int? eventoId;
  final String medicamento;
  final String? dosagem;
  final String? viaAplicacao;
  final int? carenciaDias;
  final String? dataRevisao;
  final String? observacoes;

  Map<String, Object?> toMap({int? overrideEventoId}) => {
        if (id != null) 'id': id,
        'evento_id': overrideEventoId ?? eventoId,
        'medicamento': medicamento,
        'dosagem': dosagem,
        'via_aplicacao': viaAplicacao,
        'carencia_dias': carenciaDias,
        'data_revisao': dataRevisao,
        'observacoes': observacoes,
      };

  factory Tratamento.fromMap(Map<String, Object?> map) => Tratamento(
        id: map['id'] as int?,
        eventoId: map['evento_id'] as int?,
        medicamento: map['medicamento'] as String,
        dosagem: map['dosagem'] as String?,
        viaAplicacao: map['via_aplicacao'] as String?,
        carenciaDias: map['carencia_dias'] as int?,
        dataRevisao: map['data_revisao'] as String?,
        observacoes: map['observacoes'] as String?,
      );
}

class Movimentacao {
  const Movimentacao({
    this.id,
    this.eventoId,
    required this.tipoMovimentacao,
    this.origem,
    this.destino,
    this.loteOrigemId,
    this.loteDestinoId,
    this.numeroGta,
    this.observacoes,
  });

  final int? id;
  final int? eventoId;
  final String tipoMovimentacao; // entrada|saida|transferencia_interna|venda|abate
  final String? origem;
  final String? destino;
  final int? loteOrigemId;
  final int? loteDestinoId;
  final String? numeroGta;
  final String? observacoes;

  Map<String, Object?> toMap({int? overrideEventoId}) => {
        if (id != null) 'id': id,
        'evento_id': overrideEventoId ?? eventoId,
        'tipo_movimentacao': tipoMovimentacao,
        'origem': origem,
        'destino': destino,
        'lote_origem_id': loteOrigemId,
        'lote_destino_id': loteDestinoId,
        'numero_gta': numeroGta,
        'observacoes': observacoes,
      };

  factory Movimentacao.fromMap(Map<String, Object?> map) => Movimentacao(
        id: map['id'] as int?,
        eventoId: map['evento_id'] as int?,
        tipoMovimentacao: map['tipo_movimentacao'] as String,
        origem: map['origem'] as String?,
        destino: map['destino'] as String?,
        loteOrigemId: map['lote_origem_id'] as int?,
        loteDestinoId: map['lote_destino_id'] as int?,
        numeroGta: map['numero_gta'] as String?,
        observacoes: map['observacoes'] as String?,
      );
}
