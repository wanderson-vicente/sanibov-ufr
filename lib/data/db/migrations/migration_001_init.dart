/// Migration 001: mirrors `database/001_init.sql`.
const List<String> migration001Statements = <String>[
  '''
CREATE TABLE IF NOT EXISTS schema_migrations (
  version INTEGER PRIMARY KEY,
  applied_at TEXT NOT NULL
)
''',
  '''
CREATE TABLE IF NOT EXISTS produtores_rurais (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  uuid TEXT NOT NULL UNIQUE,
  nome TEXT NOT NULL,
  municipio TEXT NOT NULL,
  uf TEXT NOT NULL DEFAULT 'MT',
  assinatura_texto TEXT,
  updated_at TEXT NOT NULL,
  sync_status TEXT NOT NULL DEFAULT 'pending' CHECK (sync_status IN ('pending', 'synced', 'conflict')),
  deleted_at TEXT
)
''',
  '''
CREATE TABLE IF NOT EXISTS propriedades (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  uuid TEXT NOT NULL UNIQUE,
  produtor_id INTEGER NOT NULL,
  nome TEXT NOT NULL,
  municipio TEXT NOT NULL,
  uf TEXT NOT NULL DEFAULT 'MT',
  codigo_oficial TEXT,
  area_ha REAL CHECK (area_ha IS NULL OR area_ha >= 0),
  updated_at TEXT NOT NULL,
  sync_status TEXT NOT NULL DEFAULT 'pending' CHECK (sync_status IN ('pending', 'synced', 'conflict')),
  deleted_at TEXT,
  FOREIGN KEY (produtor_id) REFERENCES produtores_rurais(id)
)
''',
  '''
CREATE TABLE IF NOT EXISTS lotes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  uuid TEXT NOT NULL UNIQUE,
  propriedade_id INTEGER NOT NULL,
  nome TEXT NOT NULL,
  descricao TEXT,
  updated_at TEXT NOT NULL,
  sync_status TEXT NOT NULL DEFAULT 'pending' CHECK (sync_status IN ('pending', 'synced', 'conflict')),
  deleted_at TEXT,
  FOREIGN KEY (propriedade_id) REFERENCES propriedades(id)
)
''',
  '''
CREATE TABLE IF NOT EXISTS animais (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  uuid TEXT NOT NULL UNIQUE,
  propriedade_id INTEGER NOT NULL,
  lote_id INTEGER,
  identificacao TEXT NOT NULL,
  raca TEXT,
  sexo TEXT NOT NULL CHECK (sexo IN ('M', 'F')),
  data_nascimento TEXT,
  peso_kg REAL CHECK (peso_kg IS NULL OR peso_kg >= 0),
  status_vacinal TEXT NOT NULL DEFAULT 'pendente' CHECK (status_vacinal IN ('em_dia', 'pendente', 'atrasado', 'desconhecido')),
  ativo INTEGER NOT NULL DEFAULT 1 CHECK (ativo IN (0, 1)),
  updated_at TEXT NOT NULL,
  sync_status TEXT NOT NULL DEFAULT 'pending' CHECK (sync_status IN ('pending', 'synced', 'conflict')),
  deleted_at TEXT,
  FOREIGN KEY (propriedade_id) REFERENCES propriedades(id),
  FOREIGN KEY (lote_id) REFERENCES lotes(id)
)
''',
  '''
CREATE TABLE IF NOT EXISTS campanhas_sanitarias (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  uuid TEXT NOT NULL UNIQUE,
  codigo_oficial TEXT,
  nome TEXT NOT NULL,
  tipo TEXT NOT NULL CHECK (tipo IN ('vacinacao', 'declaracao', 'outro')),
  uf TEXT NOT NULL DEFAULT 'MT',
  data_inicio TEXT NOT NULL,
  data_fim TEXT NOT NULL,
  antecedencia_padrao_dias INTEGER NOT NULL DEFAULT 15,
  versao_calendario TEXT NOT NULL,
  origem TEXT NOT NULL DEFAULT 'seed_local' CHECK (origem IN ('seed_local', 'importado_json', 'sincronizado_online')),
  apenas_exemplo INTEGER NOT NULL DEFAULT 0 CHECK (apenas_exemplo IN (0, 1)),
  fonte_url TEXT,
  ativo INTEGER NOT NULL DEFAULT 1 CHECK (ativo IN (0, 1)),
  updated_at TEXT NOT NULL
)
''',
  '''
CREATE TABLE IF NOT EXISTS eventos_sanitarios (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  uuid TEXT NOT NULL UNIQUE,
  animal_id INTEGER NOT NULL,
  tipo_evento TEXT NOT NULL CHECK (tipo_evento IN ('vacinacao', 'tratamento', 'nascimento', 'obito', 'movimentacao', 'pesagem', 'outro')),
  data_evento TEXT NOT NULL,
  descricao TEXT,
  responsavel TEXT,
  updated_at TEXT NOT NULL,
  sync_status TEXT NOT NULL DEFAULT 'pending' CHECK (sync_status IN ('pending', 'synced', 'conflict')),
  deleted_at TEXT,
  FOREIGN KEY (animal_id) REFERENCES animais(id)
)
''',
  '''
CREATE TABLE IF NOT EXISTS vacinacoes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  evento_id INTEGER NOT NULL UNIQUE,
  campanha_id INTEGER,
  tipo_vacina TEXT NOT NULL,
  fabricante TEXT,
  lote_vacina TEXT,
  dose_ml REAL,
  data_prox_dose TEXT,
  FOREIGN KEY (evento_id) REFERENCES eventos_sanitarios(id) ON DELETE CASCADE,
  FOREIGN KEY (campanha_id) REFERENCES campanhas_sanitarias(id)
)
''',
  '''
CREATE TABLE IF NOT EXISTS tratamentos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  evento_id INTEGER NOT NULL UNIQUE,
  medicamento TEXT NOT NULL,
  dosagem TEXT,
  via_aplicacao TEXT,
  carencia_dias INTEGER,
  data_revisao TEXT,
  observacoes TEXT,
  FOREIGN KEY (evento_id) REFERENCES eventos_sanitarios(id) ON DELETE CASCADE
)
''',
  '''
CREATE TABLE IF NOT EXISTS movimentacoes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  evento_id INTEGER NOT NULL UNIQUE,
  tipo_movimentacao TEXT NOT NULL CHECK (tipo_movimentacao IN ('entrada', 'saida', 'transferencia_interna', 'venda', 'abate')),
  origem TEXT,
  destino TEXT,
  lote_origem_id INTEGER,
  lote_destino_id INTEGER,
  numero_gta TEXT,
  observacoes TEXT,
  FOREIGN KEY (evento_id) REFERENCES eventos_sanitarios(id) ON DELETE CASCADE,
  FOREIGN KEY (lote_origem_id) REFERENCES lotes(id),
  FOREIGN KEY (lote_destino_id) REFERENCES lotes(id)
)
''',
  '''
CREATE TABLE IF NOT EXISTS alertas (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  uuid TEXT NOT NULL UNIQUE,
  produtor_id INTEGER NOT NULL,
  animal_id INTEGER,
  evento_id INTEGER,
  campanha_id INTEGER,
  tipo_alerta TEXT NOT NULL CHECK (tipo_alerta IN ('vacinacao_obrigatoria', 'declaracao_obrigatoria', 'tratamento_personalizado', 'outro')),
  titulo TEXT NOT NULL,
  mensagem TEXT NOT NULL,
  data_disparo TEXT NOT NULL,
  antecedencia_dias INTEGER NOT NULL DEFAULT 0,
  status TEXT NOT NULL DEFAULT 'pendente' CHECK (status IN ('pendente', 'disparado', 'concluido', 'ignorado')),
  updated_at TEXT NOT NULL,
  sync_status TEXT NOT NULL DEFAULT 'pending' CHECK (sync_status IN ('pending', 'synced', 'conflict')),
  deleted_at TEXT,
  FOREIGN KEY (produtor_id) REFERENCES produtores_rurais(id),
  FOREIGN KEY (animal_id) REFERENCES animais(id),
  FOREIGN KEY (evento_id) REFERENCES eventos_sanitarios(id),
  FOREIGN KEY (campanha_id) REFERENCES campanhas_sanitarias(id)
)
''',
  '''
CREATE TABLE IF NOT EXISTS relatorios_sanitarios (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  uuid TEXT NOT NULL UNIQUE,
  produtor_id INTEGER NOT NULL,
  propriedade_id INTEGER,
  tipo_agrupamento TEXT NOT NULL CHECK (tipo_agrupamento IN ('animal', 'lote', 'evento', 'geral')),
  periodo_inicio TEXT NOT NULL,
  periodo_fim TEXT NOT NULL,
  versao_calendario TEXT,
  formato TEXT NOT NULL CHECK (formato IN ('pdf', 'csv', 'html')),
  caminho_arquivo TEXT NOT NULL,
  hash_sha256 TEXT NOT NULL,
  observacoes TEXT,
  assinatura_declarada TEXT,
  data_emissao TEXT NOT NULL,
  FOREIGN KEY (produtor_id) REFERENCES produtores_rurais(id),
  FOREIGN KEY (propriedade_id) REFERENCES propriedades(id)
)
''',
  '''
CREATE TABLE IF NOT EXISTS backups_exportacao (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tipo TEXT NOT NULL CHECK (tipo IN ('csv', 'sqlite_criptografado', 'json')),
  caminho_arquivo TEXT NOT NULL,
  qtd_registros INTEGER NOT NULL DEFAULT 0,
  hash_sha256 TEXT NOT NULL,
  criptografado INTEGER NOT NULL DEFAULT 0 CHECK (criptografado IN (0, 1)),
  criado_em TEXT NOT NULL
)
''',
  '''
CREATE TABLE IF NOT EXISTS sync_queue (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tabela TEXT NOT NULL,
  registro_uuid TEXT NOT NULL,
  operacao TEXT NOT NULL CHECK (operacao IN ('insert', 'update', 'delete')),
  payload_json TEXT NOT NULL,
  tentativas INTEGER NOT NULL DEFAULT 0,
  ultimo_erro TEXT,
  status TEXT NOT NULL DEFAULT 'pendente' CHECK (status IN ('pendente', 'enviado', 'erro')),
  criado_em TEXT NOT NULL
)
''',
  '''
CREATE UNIQUE INDEX IF NOT EXISTS idx_animais_prop_id_ativo
  ON animais(propriedade_id, identificacao)
  WHERE deleted_at IS NULL AND ativo = 1
''',
  'CREATE INDEX IF NOT EXISTS idx_animais_prop ON animais(propriedade_id, ativo)',
  'CREATE INDEX IF NOT EXISTS idx_animais_lote ON animais(lote_id)',
  'CREATE INDEX IF NOT EXISTS idx_eventos_animal_data ON eventos_sanitarios(animal_id, data_evento DESC)',
  'CREATE INDEX IF NOT EXISTS idx_alertas_status_data ON alertas(status, data_disparo)',
  'CREATE INDEX IF NOT EXISTS idx_campanhas_uf_ativo ON campanhas_sanitarias(uf, ativo)',
  'CREATE INDEX IF NOT EXISTS idx_sync_queue_status ON sync_queue(status)',
];
