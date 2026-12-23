class BackupExportacao {
  const BackupExportacao({
    this.id,
    required this.tipo,
    required this.caminhoArquivo,
    this.qtdRegistros = 0,
    required this.hashSha256,
    this.criptografado = false,
    required this.criadoEm,
  });

  final int? id;
  final String tipo; // csv|sqlite_criptografado|json
  final String caminhoArquivo;
  final int qtdRegistros;
  final String hashSha256;
  final bool criptografado;
  final String criadoEm;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'tipo': tipo,
        'caminho_arquivo': caminhoArquivo,
        'qtd_registros': qtdRegistros,
        'hash_sha256': hashSha256,
        'criptografado': criptografado ? 1 : 0,
        'criado_em': criadoEm,
      };

  factory BackupExportacao.fromMap(Map<String, Object?> map) =>
      BackupExportacao(
        id: map['id'] as int?,
        tipo: map['tipo'] as String,
        caminhoArquivo: map['caminho_arquivo'] as String,
        qtdRegistros: (map['qtd_registros'] as int?) ?? 0,
        hashSha256: map['hash_sha256'] as String,
        criptografado: (map['criptografado'] as int? ?? 0) == 1,
        criadoEm: map['criado_em'] as String,
      );
}
