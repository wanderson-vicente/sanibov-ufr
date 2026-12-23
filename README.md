# 📱 Aplicativo Móvel para Gestão Sanitária de Rebanhos Bovinos

> Projeto de Extensão - Universidade Federal de Rondonópolis (UFR)  
> Curso de Agrocomputação / Ciência da Computação   
> Município de Aplicação: Rondonópolis - MT  
> **Fase 1 concluída (offline-first)** — desenvolvido em **Flutter + Dart** (Android e iOS) com banco local **SQLite / SQLCipher**

---

## 📌 Sobre o Projeto

Este projeto de extensão tem como objetivo o **desenvolvimento de um aplicativo móvel** para auxiliar produtores rurais na **gestão sanitária de rebanhos bovinos**, atendendo às exigências legais estabelecidas pelo **INDEA-MT** (Instituto de Defesa Agropecuária de Mato Grosso).

A proposta visa oferecer uma solução digital de fácil uso, que funcione **offline**, seja compatível com **smartphones e tablets**, e contribua com a **organização produtiva**, o **cumprimento de campanhas sanitárias** e a **sustentabilidade da pecuária regional**.

---

## 🎯 Objetivos

- 📋 Facilitar o **cadastro e acompanhamento sanitário de bovinos**.
- ⏰ Emitir **alertas automáticos** para vacinações obrigatórias.
- 📑 Gerar **relatórios padronizados** para produtores e órgãos oficiais.
- 🛠️ Funcionar mesmo **sem conexão à internet** com posterior sincronização.
- 📂 Permitir **exportação de dados em CSV** para backup ou envio a instituições reguladoras.

---

## 🧩 Funcionalidades

| Funcionalidade         | Descrição |
|------------------------|-----------|
| ✅ Cadastro de Animais | Identificação, raça, sexo, idade, peso e status vacinal |
| ✅ Registro de Eventos Sanitários | Vacinação, tratamento, nascimento, óbito e movimentação |
| ✅ Sistema de Alertas | Lembretes automáticos para campanhas obrigatórias |
| ✅ Relatórios Automatizados | Por animal, por lote, por tipo de evento |
| ✅ Exportação de Dados | Arquivos CSV para backup e compartilhamento |

---

## 🧱 Estrutura do Projeto

- **`lib/core/`**: constantes, utilitários de data (ISO-8601 ↔ `DD/MM/YYYY`) e hash SHA-256
- **`lib/domain/`**: modelos, regras sanitárias (status vacinal, alertas e validação de calendário JSON) e contrato `SyncPort` para futura sincronização
- **`lib/data/`**: banco SQLite criptografado (`sqflite_sqlcipher` + `flutter_secure_storage`), migrations versionadas, repositórios transacionais e exportadores PDF/HTML/CSV
- **`lib/services/`**: notificações locais offline (`America/Cuiaba`), importação de calendário JSON, preferências locais, compartilhamento e dados de demonstração
- **`lib/ui/`**: tema de alto contraste, gerenciamento de estado com `provider` e telas responsivas para celular (`< 600 dp`) e tablet (`>= 600 dp`)
- **`lib/l10n/`**: internacionalização via arquivos `.arb` (Português-BR completo e base em Espanhol)
- **`assets/`**: calendário sanitário de exemplo (`calendario_sanitario_mt.json`) e fontes TTF locais para geração offline de PDF
- **`database/`**: script SQL de referência (`001_init.sql`)
- **`test/`**: testes unitários, de banco (`sqflite_common_ffi`), exportação, auditoria offline e responsividade

---

## 🗃️ Modelagem de Dados (Resumo)

Entidades principais:
- `Usuario`
- `Propriedade`
- `Animal`
- `EventoSanitario`
- `Vacina`
- `Tratamento`
- `Movimentacao`
- `Alerta`
- `BackupExportacao`

Diagrama lógico e scripts SQL completos disponíveis na pasta `/database/`.

---

## 💡 Tecnologias utilizadas

| Camada | Tecnologia |
|--------|------------|
| Aplicativo | Flutter + Dart (Android e iOS) |
| Estado | `provider` |
| Banco local | SQLite criptografado (`sqflite_sqlcipher` + `flutter_secure_storage`) |
| Testes de banco | `sqflite_common_ffi` |
| Notificações locais | `flutter_local_notifications` + `timezone` (`America/Cuiaba`) |
| Relatórios e exportação | `pdf`, `printing`, HTML escapado e CSV com mitigação de *formula injection* + SHA-256 |
| Internacionalização | `flutter_localizations` + arquivos `.arb` (PT-BR / ES) |

---

## 📍 Público-Alvo

- Pequenos e médios produtores rurais de Rondonópolis-MT
- Técnicos agropecuários
- Estudantes e profissionais da área de Zootecnia, Medicina Veterinária e Agronomia

---

## 🏛️ Instituição

**Universidade Federal de Rondonópolis (UFR)**  
Projeto de Extensão vinculado ao curso de Agrocomputação  
Coordenação: Prof.ª  / Prof. Dr. [Nome do Orientador]  
Alunos envolvidos: [Seu nome], [Outros nomes]

---

## 🧪 Status do Projeto

📅 **Fase atual**:  
- [x] Levantamento de requisitos  
- [x] Modelagem de dados e estrutura do banco (SQLite / SQLCipher)  
- [x] Desenvolvimento da Fase 1 em Flutter + Dart (100% offline, sem permissão `INTERNET` em produção)  
- [x] Alertas locais, calendário JSON atualizável offline, relatórios PDF/HTML e exportação CSV com SHA-256  
- [x] Testes automatizados e auditoria offline  
- [ ] Integração/sincronização em nuvem (Fase 2)  
- [ ] Testes em campo com produtores rurais locais (Fase 3)  
- [ ] Relatório técnico final e publicações científicas

> **Nota de empacotamento Android (Release):** para distribuição em campo, assine o APK com uma chave de produção própria (*keystore* mantida fora do repositório). Nunca faça commit de `key.properties`, `.jks` ou `.keystore`, e evite distribuir APKs assinados com chave de *debug* sem ciência dos avaliadores.

---

## 📝 Licença

Este projeto é de uso livre para fins educacionais, científicos e de extensão.  
Para uso comercial, entre em contato com a coordenação da UFR.

---

## 🤝 Contato

📧 [email@email.com]  
🔗 [linkedin.com/in/seuperfil]  
🌐 Projeto vinculado à Universidade Federal de Rondonópolis (UFR)
