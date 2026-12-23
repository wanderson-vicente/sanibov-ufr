class ProdutorRural {
  const ProdutorRural({
    this.id,
    required this.uuid,
    required this.nome,
    required this.municipio,
    this.uf = 'MT',
    this.assinaturaTexto,
    required this.updatedAt,
    this.syncStatus = 'pending',
    this.deletedAt,
  });

  final int? id;
  final String uuid;
  final String nome;
  final String municipio;
  final String uf;
  final String? assinaturaTexto;
  final String updatedAt;
  final String syncStatus;
  final String? deletedAt;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'uuid': uuid,
        'nome': nome,
        'municipio': municipio,
        'uf': uf,
        'assinatura_texto': assinaturaTexto,
        'updated_at': updatedAt,
        'sync_status': syncStatus,
        'deleted_at': deletedAt,
      };

  factory ProdutorRural.fromMap(Map<String, Object?> map) => ProdutorRural(
        id: map['id'] as int?,
        uuid: map['uuid'] as String,
        nome: map['nome'] as String,
        municipio: map['municipio'] as String,
        uf: (map['uf'] as String?) ?? 'MT',
        assinaturaTexto: map['assinatura_texto'] as String?,
        updatedAt: map['updated_at'] as String,
        syncStatus: (map['sync_status'] as String?) ?? 'pending',
        deletedAt: map['deleted_at'] as String?,
      );

  ProdutorRural copyWith({
    int? id,
    String? uuid,
    String? nome,
    String? municipio,
    String? uf,
    String? assinaturaTexto,
    String? updatedAt,
    String? syncStatus,
    String? deletedAt,
  }) =>
      ProdutorRural(
        id: id ?? this.id,
        uuid: uuid ?? this.uuid,
        nome: nome ?? this.nome,
        municipio: municipio ?? this.municipio,
        uf: uf ?? this.uf,
        assinaturaTexto: assinaturaTexto ?? this.assinaturaTexto,
        updatedAt: updatedAt ?? this.updatedAt,
        syncStatus: syncStatus ?? this.syncStatus,
        deletedAt: deletedAt ?? this.deletedAt,
      );
}
