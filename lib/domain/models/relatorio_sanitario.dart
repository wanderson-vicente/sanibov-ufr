class RelatorioSanitario {
  const RelatorioSanitario({
    this.id,
    required this.uuid,
    required this.produtorId,
    this.propriedadeId,
    required this.tipoAgrupamento,
    required this.periodoInicio,
    required this.periodoFim,
    this.versaoCalendario,
    required this.formato,
    required this.caminhoArquivo,
    required this.hashSha256,
    this.observacoes,
    this.assinaturaDeclarada,
    required this.dataEmissao,
  });

  final int? id;
  final String uuid;
  final int produtorId;
  final int? propriedadeId;
  final String tipoAgrupamento; // animal|lote|evento|geral
  final String periodoInicio;
  final String periodoFim;
  final String? versaoCalendario;
  final String formato; // pdf|csv|html
  final String caminhoArquivo;
  final String hashSha256;
  final String? observacoes;
  final String? assinaturaDeclarada;
  final String dataEmissao;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'uuid': uuid,
        'produtor_id': produtorId,
        'propriedade_id': propriedadeId,
        'tipo_agrupamento': tipoAgrupamento,
        'periodo_inicio': periodoInicio,
        'periodo_fim': periodoFim,
        'versao_calendario': versaoCalendario,
        'formato': formato,
        'caminho_arquivo': caminhoArquivo,
        'hash_sha256': hashSha256,
        'observacoes': observacoes,
        'assinatura_declarada': assinaturaDeclarada,
        'data_emissao': dataEmissao,
      };

  factory RelatorioSanitario.fromMap(Map<String, Object?> map) =>
      RelatorioSanitario(
        id: map['id'] as int?,
        uuid: map['uuid'] as String,
        produtorId: map['produtor_id'] as int,
        propriedadeId: map['propriedade_id'] as int?,
        tipoAgrupamento: map['tipo_agrupamento'] as String,
        periodoInicio: map['periodo_inicio'] as String,
        periodoFim: map['periodo_fim'] as String,
        versaoCalendario: map['versao_calendario'] as String?,
        formato: map['formato'] as String,
        caminhoArquivo: map['caminho_arquivo'] as String,
        hashSha256: map['hash_sha256'] as String,
        observacoes: map['observacoes'] as String?,
        assinaturaDeclarada: map['assinatura_declarada'] as String?,
        dataEmissao: map['data_emissao'] as String,
      );
}
