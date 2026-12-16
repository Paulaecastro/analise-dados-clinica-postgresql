# Análise de Dados e Qualidade Cadastral — Clínica Médica (PostgreSQL)

Projeto prático de **modelagem relacional e análise de dados em SQL (PostgreSQL)** desenvolvido durante a graduação em Análise e Desenvolvimento de Sistemas (IFSP – Campus Salto), estruturado para responder perguntas de operação e qualidade cadastral de uma clínica médica.

---

## Objetivo do Projeto

Simular uma base operacional de clínica médica para:
1. Estruturar um banco de dados relacional normalizado (incluindo relacionamento N:N).
2. Extrair métricas operacionais sobre demanda de agendamentos e cobertura de especialidades.
3. Realizar verificações de **qualidade e integridade dos dados** (*Data Quality*), identificando campos nulos e inconsistências temporais.

---

## Modelo Relacional

O banco é composto por 5 tabelas:

```mermaid
erDiagram
    MEDICO ||--o{ TEM_ESPECIALIDADE : possui
    ESPECIALIDADE ||--o{ TEM_ESPECIALIDADE : pertence
    MEDICO ||--o{ CONSULTA : realiza
    PACIENTE ||--o{ CONSULTA : agenda

    MEDICO {
        int id_m PK
        varchar nome_m
        int num_registro
        date data_nasc_m
    }

    ESPECIALIDADE {
        int codigo PK
        varchar nome_e
        varchar descricao
    }

    TEM_ESPECIALIDADE {
        int id PK
        int espec_cod FK
        int medico_id FK
    }

    PACIENTE {
        int id_p PK
        varchar nome_p
        date data_nasc_p
        varchar endereco
    }

    CONSULTA {
        int id_c PK
        int medico_id FK
        int paciente_id FK
        timestamp data_hora_agend
        varchar status_c
        varchar observacao
    }
```

---

## Estrutura do Repositório

* `01_schema_e_dados.sql` — Criação das tabelas (`CREATE TABLE`), definição de chaves primárias/estrangeiras (`PRIMARY KEY`, `FOREIGN KEY`) e inserção de dados fictícios (`INSERT`).
* `02_analises_negocio.sql` — Consultas organizadas em 4 blocos:
  1. **Visão Geral e Perfil Demográfico:** volumetria e filtros cadastrais (`WHERE`, `BETWEEN`, `LIKE`, `SIMILAR TO`).
  2. **Análise Operacional de Agendamentos:** volume por status e evolução diária (`COUNT`, `GROUP BY`, `ORDER BY`, conversão `::date`).
  3. **Capacidade Médica e Especialidades:** mapeamento de cobertura com `LEFT JOIN` (incluindo especialidades ou médicos sem vínculo) e filtros pós-agregação com `HAVING`.
  4. **Auditoria de Qualidade de Dados:** detecção de registros com `NULL` em campos críticos e identificação de agendamentos com data anterior ao nascimento do paciente.

---

## Competências e Ferramentas Utilizadas

* **PostgreSQL / SQL:** DDL, DML e DQL
* **Modelagem de Dados:** Chaves primárias, chaves estrangeiras e relacionamento N:N
* **Análise e Data Quality:** Agregações, `JOIN` / `LEFT JOIN`, `GROUP BY`, `HAVING`, `COALESCE` e validação de consistência temporal

---

## Como Executar

1. Abra o **pgAdmin**, **DBeaver** ou terminal `psql` conectado a uma instância PostgreSQL.
2. Execute o script [`01_schema_e_dados.sql`](./01_schema_e_dados.sql) para criar as tabelas e popular os dados de exemplo.
3. Execute as consultas de [`02_analises_negocio.sql`](./02_analises_negocio.sql) bloco a bloco para visualizar os indicadores.

---

## Autora

**Ana Paula Souza Castro**  
Graduanda em Análise e Desenvolvimento de Sistemas (IFSP) | Gestão Administrativa & Análise de Dados  
[LinkedIn](https://www.linkedin.com/in/ana-paula-souza-castro-ba0a253a4)
