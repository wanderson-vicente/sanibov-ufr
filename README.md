# 📱 Aplicativo Móvel para Gestão Sanitária de Rebanhos Bovinos

> Projeto de Extensão - Universidade Federal de Rondonópolis (UFR)  
> Curso de Agrocomputação / Ciência da Computação   
> Município de Aplicação: Rondonópolis - MT  
> **Desenvolvimento em andamento** — linguagem de programação a definir (provavelmente Java para Android)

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

- **Frontend**: Interface mobile responsiva (HTML/CSS/JavaScript)
- **Backend (local)**: Banco de dados embarcado com **SQLite**
- **Arquitetura Offline-First**: Todas as funcionalidades disponíveis sem internet
- **Planejamento multiplataforma**: Código base voltado para portabilidade entre Android e iOS
- **Linguagem alvo (a definir)**: Provavelmente Java com SQLite ou Kotlin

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

## 💡 Tecnologias previstas

| Camada | Tecnologia prevista |
|--------|---------------------|
| Banco local | SQLite |
| Aplicativo | Java (Android SDK) / Kotlin (alternativo) |
| Interface | HTML/CSS/JS simulativo (prototipação) |
| Exportação | CSV local com opção de backup |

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
- [x] Modelagem de dados e estrutura do banco (SQLite)  
- [ ] Protótipo da interface (HTML/CSS/JS)  
- [ ] Desenvolvimento da versão Java  
- [ ] Testes com produtores rurais locais  
- [ ] Relatório técnico final e publicações científicas

---

## 📝 Licença

Este projeto é de uso livre para fins educacionais, científicos e de extensão.  
Para uso comercial, entre em contato com a coordenação da UFR.

---

## 🤝 Contato

📧 [email@email.com]  
🔗 [linkedin.com/in/seuperfil]  
🌐 Projeto vinculado à Universidade Federal de Rondonópolis (UFR)
