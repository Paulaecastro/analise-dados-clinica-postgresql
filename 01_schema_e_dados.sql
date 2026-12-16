-- =============================================================================
-- Projeto: Análise de Dados e Qualidade Cadastral — Clínica Médica
-- Banco de Dados: PostgreSQL
-- Descrição: Criação do esquema relacional e carga inicial de dados fictícios
-- =============================================================================

-- Opcional: crie um banco dedicado antes de rodar o restante do script
-- CREATE DATABASE clinica_medica_analise;

-- Limpeza segura para permitir reexecução do script durante testes
DROP TABLE IF EXISTS consulta;
DROP TABLE IF EXISTS tem_especialidade;
DROP TABLE IF EXISTS paciente;
DROP TABLE IF EXISTS medico;
DROP TABLE IF EXISTS especialidade;

-- -----------------------------------------------------------------------------
-- 1. Criação das Tabelas (DDL)
-- -----------------------------------------------------------------------------

CREATE TABLE especialidade (
    codigo    SERIAL PRIMARY KEY,
    nome_e    VARCHAR(100) NOT NULL,
    descricao VARCHAR(500)
);

CREATE TABLE medico (
    id_m        SERIAL PRIMARY KEY,
    nome_m      VARCHAR(100) NOT NULL,
    num_registro INT,
    data_nasc_m DATE
);

CREATE TABLE paciente (
    id_p        SERIAL PRIMARY KEY,
    nome_p      VARCHAR(100) NOT NULL,
    data_nasc_p DATE,
    endereco    VARCHAR(200)
);

-- Tabela associativa para resolver o relacionamento N:N entre médico e especialidade
CREATE TABLE tem_especialidade (
    id        SERIAL PRIMARY KEY,
    espec_cod INT NOT NULL,
    medico_id INT NOT NULL,
    FOREIGN KEY (espec_cod) REFERENCES especialidade (codigo),
    FOREIGN KEY (medico_id) REFERENCES medico (id_m)
);

CREATE TABLE consulta (
    id_c            SERIAL PRIMARY KEY,
    medico_id       INT,
    paciente_id     INT,
    data_hora_agend TIMESTAMP,
    status_c        VARCHAR(100),
    observacao      VARCHAR(1000),
    FOREIGN KEY (medico_id)   REFERENCES medico (id_m),
    FOREIGN KEY (paciente_id) REFERENCES paciente (id_p)
);

-- -----------------------------------------------------------------------------
-- 2. Carga de Dados Fictícios (DML)
-- Inclui propositalmente campos nulos e registros sem vínculo para testes
-- de integridade e auditoria de qualidade dos dados.
-- -----------------------------------------------------------------------------

INSERT INTO especialidade (nome_e, descricao) VALUES
    ('Pediatria',   'Atendimento médico voltado à saúde infantil e adolescente'),
    ('Radiologia',  'Diagnóstico por imagem e exames complementares'),
    ('Cardiologia', 'Prevenção, diagnóstico e tratamento de doenças cardíacas'),
    ('Dermatologia','Diagnóstico e tratamento clínico de pele, cabelos e unhas');

INSERT INTO medico (nome_m, num_registro, data_nasc_m) VALUES
    ('Miguel', 1234, '2000-10-30'),
    ('Helena', 5678, '1999-09-27'),
    ('Sofia',  9012, '1998-08-24'),
    ('Jose',   NULL, NULL);

INSERT INTO paciente (nome_p, data_nasc_p, endereco) VALUES
    ('Julia',  '1990-06-15', 'Rua 9 de julho, 100'),
    ('Jose',   '1991-07-16', 'Rua 15 de novembro, 76'),
    ('Alice',  '1992-08-17', 'Rua 12 de outubro, 11'),
    ('Cicero', '2000-06-15', NULL);

INSERT INTO tem_especialidade (espec_cod, medico_id) VALUES
    (1, 1), -- Pediatria - Miguel
    (1, 2), -- Pediatria - Helena
    (2, 2), -- Radiologia - Helena
    (3, 2), -- Cardiologia - Helena
    (3, 3); -- Cardiologia - Sofia

INSERT INTO consulta (medico_id, paciente_id, data_hora_agend, status_c, observacao) VALUES
    (1,    1,    '2020-08-10 08:00:00', 'Finalizado', 'Nenhuma'),
    (1,    2,    '2020-08-11 14:00:00', 'Finalizado', 'Nenhuma'),
    (2,    3,    '2020-08-17 10:00:00', 'Agendado',   'Nenhuma'),
    (3,    4,    '2021-05-10 09:30:00', 'Agendado',   'Retorno agendado'),
    (3,    4,    '1999-05-10 09:30:00', 'Agendado',   'Data inconsistente para teste de Data Quality'),
    (NULL, NULL, '2020-07-12 00:00:00', NULL,         NULL),
    (NULL, NULL, '2019-12-23 00:00:00', NULL,         NULL);
