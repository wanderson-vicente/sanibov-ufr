class Lote {
  const Lote({
    this.id,
    required this.uuid,
    required this.propriedadeId,
    required this.nome,
    this.descricao,
    required this.updatedAt,
    this.syncStatus = 'pending',
    this.deletedAt,
  });

  final int? id;
  final String uuid;
  final int propriedadeId;
  final String nome;
  final String? descricao;
  final String updatedAt;
  final String syncStatus;
  final String? deletedAt;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'uuid': uuid,
        'propriedade_id': propriedadeId,
        'nome': nome,
        'descricao': descricao,
        'updated_at': updatedAt,
        'sync_status': syncStatus,
        'deleted_at': deletedAt,
      };

  factory Lote.fromMap(Map<String, Object?> map) => Lote(
        id: map['id'] as int?,
        uuid: map['uuid'] as String,
        propriedadeId: map['propriedade_id'] as int,
        nome: map['nome'] as String,
        descricao: map['descricao'] as String?,
        updatedAt: map['updated_at'] as String,
        syncStatus: (map['sync_status'] as String?) ?? 'pending',
        deletedAt: map['deleted_at'] as String?,
      );

  Lote copyWith({
    int? id,
    String? uuid,
    int? propriedadeId,
    String? nome,
    String? descricao,
    String? updatedAt,
    String? syncStatus,
    String? deletedAt,
  }) =>
      Lote(
        id: id ?? this.id,
        uuid: uuid ?? this.uuid,
        propriedadeId: propriedadeId ?? this.propriedadeId,
        nome: nome ?? this.nome,
        descricao: descricao ?? this.descricao,
        updatedAt: updatedAt ?? this.updatedAt,
        syncStatus: syncStatus ?? this.syncStatus,
        deletedAt: deletedAt ?? this.deletedAt,
      );
}
