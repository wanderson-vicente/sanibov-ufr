class CampanhaSanitaria {
  const CampanhaSanitaria({
    this.id,
    required this.uuid,
    this.codigoOficial,
    required this.nome,
    required this.tipo,
    this.uf = 'MT',
    required this.dataInicio,
    required this.dataFim,
    this.antecedenciaPadraoDias = 15,
    required this.versaoCalendario,
    this.origem = 'seed_local',
    this.apenasExemplo = false,
    this.fonteUrl,
    this.ativo = true,
    required this.updatedAt,
  });

  final int? id;
  final String uuid;
  final String? codigoOficial;
  final String nome;
  final String tipo; // 'vacinacao' | 'declaracao' | 'outro'
  final String uf;
  final String dataInicio;
  final String dataFim;
  final int antecedenciaPadraoDias;
  final String versaoCalendario;
  final String origem; // 'seed_local' | 'importado_json' | 'sincronizado_online'
  final bool apenasExemplo;
  final String? fonteUrl;
  final bool ativo;
  final String updatedAt;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'uuid': uuid,
        'codigo_oficial': codigoOficial,
        'nome': nome,
        'tipo': tipo,
        'uf': uf,
        'data_inicio': dataInicio,
        'data_fim': dataFim,
        'antecedencia_padrao_dias': antecedenciaPadraoDias,
        'versao_calendario': versaoCalendario,
        'origem': origem,
        'apenas_exemplo': apenasExemplo ? 1 : 0,
        'fonte_url': fonteUrl,
        'ativo': ativo ? 1 : 0,
        'updated_at': updatedAt,
      };

  factory CampanhaSanitaria.fromMap(Map<String, Object?> map) =>
      CampanhaSanitaria(
        id: map['id'] as int?,
        uuid: map['uuid'] as String,
        codigoOficial: map['codigo_oficial'] as String?,
        nome: map['nome'] as String,
        tipo: map['tipo'] as String,
        uf: (map['uf'] as String?) ?? 'MT',
        dataInicio: map['data_inicio'] as String,
        dataFim: map['data_fim'] as String,
        antecedenciaPadraoDias:
            (map['antecedencia_padrao_dias'] as int?) ?? 15,
        versaoCalendario: map['versao_calendario'] as String,
        origem: (map['origem'] as String?) ?? 'seed_local',
        apenasExemplo: (map['apenas_exemplo'] as int? ?? 0) == 1,
        fonteUrl: map['fonte_url'] as String?,
        ativo: (map['ativo'] as int? ?? 1) == 1,
        updatedAt: map['updated_at'] as String,
      );
}
