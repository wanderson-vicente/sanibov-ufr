class SyncQueueItem {
  const SyncQueueItem({
    this.id,
    required this.tabela,
    required this.registroUuid,
    required this.operacao,
    required this.payloadJson,
    this.tentativas = 0,
    this.ultimoErro,
    this.status = 'pendente',
    required this.criadoEm,
  });

  final int? id;
  final String tabela;
  final String registroUuid;
  final String operacao; // insert|update|delete
  final String payloadJson;
  final int tentativas;
  final String? ultimoErro;
  final String status; // pendente|enviado|erro
  final String criadoEm;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'tabela': tabela,
        'registro_uuid': registroUuid,
        'operacao': operacao,
        'payload_json': payloadJson,
        'tentativas': tentativas,
        'ultimo_erro': ultimoErro,
        'status': status,
        'criado_em': criadoEm,
      };

  factory SyncQueueItem.fromMap(Map<String, Object?> map) => SyncQueueItem(
        id: map['id'] as int?,
        tabela: map['tabela'] as String,
        registroUuid: map['registro_uuid'] as String,
        operacao: map['operacao'] as String,
        payloadJson: map['payload_json'] as String,
        tentativas: (map['tentativas'] as int?) ?? 0,
        ultimoErro: map['ultimo_erro'] as String?,
        status: (map['status'] as String?) ?? 'pendente',
        criadoEm: map['criado_em'] as String,
      );
}
