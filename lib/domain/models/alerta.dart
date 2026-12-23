class Alerta {
  const Alerta({
    this.id,
    required this.uuid,
    required this.produtorId,
    this.animalId,
    this.eventoId,
    this.campanhaId,
    required this.tipoAlerta,
    required this.titulo,
    required this.mensagem,
    required this.dataDisparo,
    this.antecedenciaDias = 0,
    this.status = 'pendente',
    required this.updatedAt,
    this.syncStatus = 'pending',
    this.deletedAt,
  });

  final int? id;
  final String uuid;
  final int produtorId;
  final int? animalId;
  final int? eventoId;
  final int? campanhaId;
  final String tipoAlerta; // vacinacao_obrigatoria|declaracao_obrigatoria|tratamento_personalizado|outro
  final String titulo;
  final String mensagem;
  final String dataDisparo; // ISO YYYY-MM-DD
  final int antecedenciaDias;
  final String status; // pendente|disparado|concluido|ignorado
  final String updatedAt;
  final String syncStatus;
  final String? deletedAt;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'uuid': uuid,
        'produtor_id': produtorId,
        'animal_id': animalId,
        'evento_id': eventoId,
        'campanha_id': campanhaId,
        'tipo_alerta': tipoAlerta,
        'titulo': titulo,
        'mensagem': mensagem,
        'data_disparo': dataDisparo,
        'antecedencia_dias': antecedenciaDias,
        'status': status,
        'updated_at': updatedAt,
        'sync_status': syncStatus,
        'deleted_at': deletedAt,
      };

  factory Alerta.fromMap(Map<String, Object?> map) => Alerta(
        id: map['id'] as int?,
        uuid: map['uuid'] as String,
        produtorId: map['produtor_id'] as int,
        animalId: map['animal_id'] as int?,
        eventoId: map['evento_id'] as int?,
        campanhaId: map['campanha_id'] as int?,
        tipoAlerta: map['tipo_alerta'] as String,
        titulo: map['titulo'] as String,
        mensagem: map['mensagem'] as String,
        dataDisparo: map['data_disparo'] as String,
        antecedenciaDias: (map['antecedencia_dias'] as int?) ?? 0,
        status: (map['status'] as String?) ?? 'pendente',
        updatedAt: map['updated_at'] as String,
        syncStatus: (map['sync_status'] as String?) ?? 'pending',
        deletedAt: map['deleted_at'] as String?,
      );

  Alerta copyWith({
    int? id,
    String? status,
    String? dataDisparo,
    int? antecedenciaDias,
    String? updatedAt,
  }) =>
      Alerta(
        id: id ?? this.id,
        uuid: uuid,
        produtorId: produtorId,
        animalId: animalId,
        eventoId: eventoId,
        campanhaId: campanhaId,
        tipoAlerta: tipoAlerta,
        titulo: titulo,
        mensagem: mensagem,
        dataDisparo: dataDisparo ?? this.dataDisparo,
        antecedenciaDias: antecedenciaDias ?? this.antecedenciaDias,
        status: status ?? this.status,
        updatedAt: updatedAt ?? this.updatedAt,
        syncStatus: syncStatus,
        deletedAt: deletedAt,
      );
}
