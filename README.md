# 💧 Painel de Ordens de Serviço — Saneamento Básico

> **Projeto completo e funcional de Business Intelligence de ponta a ponta** integrando engenharia de dados no **Pentaho Data Integration (PDI / Kettle)** com relatórios executivos e operacionais no **Pentaho Report Designer (PRD)**.

---

## 📌 Visão Geral do Projeto

As companhias de saneamento básico (água e esgoto) registram diariamente ordens de serviço (OS) resultantes de solicitações e reclamações de munícipes (vazamentos, falta d'água, desobstrução de rede, etc.).

Este projeto foi construído para resolver a necessidade da gestão operacional de possuir um **relatório consolidado e automatizado** a partir de planilhas brutas. O pipeline realiza a leitura, limpeza, enriquecimento e persistência dos dados em banco relacional (H2 Database) e disponibiliza um relatório interativo, parametrizado e exportável em **PDF e Excel**.

---

## 🏗️ Arquitetura da Solução

```
┌──────────────────────────────────┐      ┌──────────────────────────────────┐
│ Planilha de Dados Sintéticos     │      │ Planilha de Apoio / Lookup       │
│ (Aba: ordens_servico ~320 linhas)│      │ (Aba: municipios - 10 registros) │
└─────────────────┬────────────────┘      └─────────────────┬────────────────┘
                   │                                         │
                   └──────────────────┬──────────────────────┘
                                       │
                                       v
                    ┌─────────────────────────────────────────┐
                    │  Transformação PDI (.ktr)               │
                    │  • Leitura & Tipagem de Dados           │
                    │  • Stream Lookup (Região e Cobertura)   │
                    │  • Cálculo de SLA e Faixa SLA           │
                    │  • Ordenação e Tratamento de Nulos      │
                    └────────────────────┬────────────────────┘
                                         │
                                         v
                    ┌─────────────────────────────────────────┐
                    │  Job de Orquestração PDI (.kjb)         │
                    │  • Limpeza de Saída Anterior            │
                    │  • Execução da Transformação            │
                    │  • Validação e Gravação de Log          │
                    └────────────────────┬────────────────────┘
                                         │
                                         v
                    ┌─────────────────────────────────────────┐
                    │  Banco de Dados H2 (Embedded JDBC)      │
                    │  Tabela Fato: fato_os_saneamento        │
                    └────────────────────┬────────────────────┘
                                         │
                                         v
                    ┌─────────────────────────────────────────┐
                    │  Pentaho Report Designer (.prpt)        │
                    │  • KPIs Executivos no Cabeçalho         │
                    │  • Agrupamento por Município            │
                    │  • Filtro Dinâmico de Período/Município │
                    │  • Gráfico Nativo de Tipos de Serviço   │
                    │  • Subtotais e Formatação Condicional   │
                    └────────────────────┬────────────────────┘
                                         │
                                         v
                         [ Relatório Final PDF / Excel ]
```

---

## ⚙️ Funcionalidades do Pipeline (ETL / PDI)

- **Ingestão Inteligente:** Leitura de dados brutos multi-abas de planilhas Excel/CSV.
- **Tratamento de Nulos & Tipagem:** Tratamento de ordens em aberto (`data_conclusao` nula) e conversão precisa de tipos (Date, Integer, Double, String).
- **Enriquecimento por Lookup (`Stream Lookup`):** Integração da tabela fato de ordens com dados geográficos de municípios, adicionando `regiao`, `cobertura_agua_pct` e `cobertura_esgoto_pct`.
- **Cálculos de SLA (`Calculator` & `Value Mapper`):**
  - Cálculo de `sla_dias` ($Data\_Conclusao - Data\_Abertura$).
  - Categorização em faixas operacionais (*"Até 3 dias"*, *"4 a 7 dias"*, *"8 a 15 dias"*, *"Acima de 15 dias"*).
- **Persistência Relacional:** Gravação na tabela `fato_os_saneamento` em banco **H2 (JDBC Embedded)** via step `Table Output`.
- **Orquestração Idempotente (Job `.kjb`):** Execução segura do fluxo completo com tratamento de falhas e logs detalhados.

---

## 📊 Recursos e Layout do Relatório (PRD)

- **Resumo Executivo (Report Header):** KPIs consolidados no topo do relatório:
  - Total de Ordens de Serviço
  - Porcentagem de OS Concluídas
  - Custo Total de Reparos (R$)
- **Filtros Interativos & Parametrização:**
  - `p_municipio`: Dropdown com seleção de municípios específicos ou a opção *"Todos"*.
  - `p_data_inicio` / `p_data_fim`: Filtros de período com componentes *Date Picker*.
  - **Título Dinâmico:** O título do relatório reflete em tempo real os parâmetros selecionados via fórmula OpenFormula.
- **Agrupamento & Quebra de Página:** Agrupamento por **Município** (`Group Header / Footer`) com repetição de cabeçalho e subtotais automáticos de custo e contagem de OS.
- **Visualização Gráfica:** Gráfico de colunas/pizza integrado exibindo a distribuição por tipo de serviço (Água vs. Esgoto).
- **Tratamento de Datas H2:** Integração do SQL JDBC com tratamento via `PARSEDATETIME(DATA_ABERTURA, 'dd-MM-yyyy')` para garantir filtro reativo entre `String` e `Date`.

---

## 🗂️ Estrutura do Repositório

```text
Painel de Ordens de Servico/
├── dados/
│   ├── db_saneamento.trace.db              # Arquivo de trace do banco H2
│   ├── ordens_servico_saneamento.csv       # Dados de ordens de serviço (CSV)
│   └── saneamento_dados_sinteticos.xlsx    # Fonte de Dados Bruta (Excel)
├── docs/
│   ├── PRD.txt                           # Documento de Requisitos
│   └── SPEC.txt                          # Especificação Técnica / Sprints
├── export/
│   ├── dMunicipios.xlsx                    # Dimensão de Municípios Exportada
│   ├── fato_os_saneamento.xlsx             # Tabela Fato Exportada
│   └── rel_os_saneamento.xls               # Relatório Exportado (Excel)
├── pdi/
│   ├── jb_orquestra_saneamento.kjb         # Job de Orquestração
│   ├── tr_carga_os_saneamento.ktr          # Transformação de Carga e Limpeza
│   └── tr_unique_municipios.ktr            # Transformação de Municípios Únicos
├── prd/
│   └── rel_os_saneamento.prpt              # Arquivo de Relatório PRD
├── sql/
│   ├── conn_saneamento.sql                 # Script de Conexão ao Banco
│   ├── pdi_hs_builder                      # Builder de Consultas PDI
│   └── q_municipio.sql                     # Consulta de Municípios
└── README.md                               # Documentação do Projeto
```

---

## 🛠️ Tecnologias Utilizadas

- Pentaho Data Integration (Spoon / Kettle) — Versão 9.4.0.0-343
- Pentaho Report Designer (PRD) — Versão 9.4.0.0-343
- H2 Database Engine — Banco Relacional Embedded JDBC
- OpenFormula / SQL ANSI — Fórmulas de Relatório e Consultas de Filtragem

---

## 🚀 Como Executar o Projeto

### Pré-requisitos

- Java JDK 8 ou 11 instalado e configurado nas variáveis de ambiente (JAVA_HOME).
- Pentaho Data Integration (PDI / Spoon) instalado.
- Pentaho Report Designer (PRD) instalado.
- Driver JDBC do H2 Database (h2-*.jar) posicionado nas pastas lib/ do PDI e PRD.

### Passo 1: Executar a Carga no PDI

1. Abra o PDI (Spoon).
2. Abra a transformação `pdi/tr_carga_os_saneamento.ktr` e ajuste o caminho do arquivo de entrada para a sua pasta local em `dados/saneamento_dados_sinteticos.xlsx`.
3. Se necessário, execute também `pdi/tr_unique_municipios.ktr` para gerar a dimensão de municípios únicos.
4. Abra e execute o Job `pdi/jb_orquestra_saneamento.kjb`.
5. Verifique no log se a tabela `fato_os_saneamento` foi populada com sucesso no H2 (`dados/db_saneamento.trace.db`).

### Passo 2: Executar e Gerar o Relatório no PRD

1. Abra o Pentaho Report Designer (PRD).
2. Abra o arquivo `prd/rel_os_saneamento.prpt`.
3. Em Data Source, valide a conexão JDBC `conn_saneamento` (`sql/conn_saneamento.sql`) apontando para o seu banco H2 local.
4. Clique na aba Preview (ícone do olho).
5. Interaja com os filtros de Município e Período de Datas e veja os gráficos, KPIs e tabelas atualizando dinamicamente!
6. Exporte o resultado final via File -> Export -> To PDF / Excel (arquivos gerados em `export/`).

---

## 🎓 Aprendizados & Desafios Superados

- **Gestão de Tipagem e Localização:** Tratamento de datas e valores decimais (ponto vs. vírgula) em parâmetros de filtro entre Java/PRD e o motor SQL do H2.
- **Parametrização Reativa:** Viabilização de filtros responsivos de intervalo de datas sem comprometer a performance do relatório.
- **Agrupamento Dinâmico em PDF:** Organização de Group Headers e Group Footers para garantir a correta paginação e evitar o travamento de rótulos de municípios no cabeçalho do documento.

---

## 📝 Licença

Este projeto é de uso didático e está sob a licença MIT. Sinta-se à vontade para clonar, estudar e aprimorar!
