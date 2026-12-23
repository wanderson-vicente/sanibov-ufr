class Animal {
  const Animal({
    this.id,
    required this.uuid,
    required this.propriedadeId,
    this.loteId,
    required this.identificacao,
    this.raca,
    required this.sexo,
    this.dataNascimento,
    this.pesoKg,
    this.statusVacinal = 'pendente',
    this.ativo = true,
    required this.updatedAt,
    this.syncStatus = 'pending',
    this.deletedAt,
  });

  final int? id;
  final String uuid;
  final int propriedadeId;
  final int? loteId;
  final String identificacao;
  final String? raca;
  final String sexo; // 'M' | 'F'
  final String? dataNascimento; // ISO YYYY-MM-DD
  final double? pesoKg;
  final String statusVacinal; // 'em_dia' | 'pendente' | 'atrasado' | 'desconhecido'
  final bool ativo;
  final String updatedAt;
  final String syncStatus;
  final String? deletedAt;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'uuid': uuid,
        'propriedade_id': propriedadeId,
        'lote_id': loteId,
        'identificacao': identificacao,
        'raca': raca,
        'sexo': sexo,
        'data_nascimento': dataNascimento,
        'peso_kg': pesoKg,
        'status_vacinal': statusVacinal,
        'ativo': ativo ? 1 : 0,
        'updated_at': updatedAt,
        'sync_status': syncStatus,
        'deleted_at': deletedAt,
      };

  factory Animal.fromMap(Map<String, Object?> map) => Animal(
        id: map['id'] as int?,
        uuid: map['uuid'] as String,
        propriedadeId: map['propriedade_id'] as int,
        loteId: map['lote_id'] as int?,
        identificacao: map['identificacao'] as String,
        raca: map['raca'] as String?,
        sexo: map['sexo'] as String,
        dataNascimento: map['data_nascimento'] as String?,
        pesoKg: (map['peso_kg'] as num?)?.toDouble(),
        statusVacinal: (map['status_vacinal'] as String?) ?? 'pendente',
        ativo: (map['ativo'] as int? ?? 1) == 1,
        updatedAt: map['updated_at'] as String,
        syncStatus: (map['sync_status'] as String?) ?? 'pending',
        deletedAt: map['deleted_at'] as String?,
      );

  Animal copyWith({
    int? id,
    String? uuid,
    int? propriedadeId,
    int? loteId,
    bool clearLote = false,
    String? identificacao,
    String? raca,
    String? sexo,
    String? dataNascimento,
    double? pesoKg,
    String? statusVacinal,
    bool? ativo,
    String? updatedAt,
    String? syncStatus,
    String? deletedAt,
  }) =>
      Animal(
        id: id ?? this.id,
        uuid: uuid ?? this.uuid,
        propriedadeId: propriedadeId ?? this.propriedadeId,
        loteId: clearLote ? null : (loteId ?? this.loteId),
        identificacao: identificacao ?? this.identificacao,
        raca: raca ?? this.raca,
        sexo: sexo ?? this.sexo,
        dataNascimento: dataNascimento ?? this.dataNascimento,
        pesoKg: pesoKg ?? this.pesoKg,
        statusVacinal: statusVacinal ?? this.statusVacinal,
        ativo: ativo ?? this.ativo,
        updatedAt: updatedAt ?? this.updatedAt,
        syncStatus: syncStatus ?? this.syncStatus,
        deletedAt: deletedAt ?? this.deletedAt,
      );
}
