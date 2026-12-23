class Propriedade {
  const Propriedade({
    this.id,
    required this.uuid,
    required this.produtorId,
    required this.nome,
    required this.municipio,
    this.uf = 'MT',
    this.codigoOficial,
    this.areaHa,
    required this.updatedAt,
    this.syncStatus = 'pending',
    this.deletedAt,
  });

  final int? id;
  final String uuid;
  final int produtorId;
  final String nome;
  final String municipio;
  final String uf;
  final String? codigoOficial;
  final double? areaHa;
  final String updatedAt;
  final String syncStatus;
  final String? deletedAt;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'uuid': uuid,
        'produtor_id': produtorId,
        'nome': nome,
        'municipio': municipio,
        'uf': uf,
        'codigo_oficial': codigoOficial,
        'area_ha': areaHa,
        'updated_at': updatedAt,
        'sync_status': syncStatus,
        'deleted_at': deletedAt,
      };

  factory Propriedade.fromMap(Map<String, Object?> map) => Propriedade(
        id: map['id'] as int?,
        uuid: map['uuid'] as String,
        produtorId: map['produtor_id'] as int,
        nome: map['nome'] as String,
        municipio: map['municipio'] as String,
        uf: (map['uf'] as String?) ?? 'MT',
        codigoOficial: map['codigo_oficial'] as String?,
        areaHa: (map['area_ha'] as num?)?.toDouble(),
        updatedAt: map['updated_at'] as String,
        syncStatus: (map['sync_status'] as String?) ?? 'pending',
        deletedAt: map['deleted_at'] as String?,
      );

  Propriedade copyWith({
    int? id,
    String? uuid,
    int? produtorId,
    String? nome,
    String? municipio,
    String? uf,
    String? codigoOficial,
    double? areaHa,
    String? updatedAt,
    String? syncStatus,
    String? deletedAt,
  }) =>
      Propriedade(
        id: id ?? this.id,
        uuid: uuid ?? this.uuid,
        produtorId: produtorId ?? this.produtorId,
        nome: nome ?? this.nome,
        municipio: municipio ?? this.municipio,
        uf: uf ?? this.uf,
        codigoOficial: codigoOficial ?? this.codigoOficial,
        areaHa: areaHa ?? this.areaHa,
        updatedAt: updatedAt ?? this.updatedAt,
        syncStatus: syncStatus ?? this.syncStatus,
        deletedAt: deletedAt ?? this.deletedAt,
      );
}
