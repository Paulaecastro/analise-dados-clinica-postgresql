-- =============================================================================
-- Projeto: Análise de Dados e Qualidade Cadastral — Clínica Médica
-- Banco de Dados: PostgreSQL
-- Descrição: Consultas analíticas para acompanhamento operacional,
--            capacidade de atendimento e auditoria de qualidade dos dados.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- BLOCO 1: Visão Geral da Base e Perfil Demográfico
-- -----------------------------------------------------------------------------

-- 1.1 Total de especialidades cadastradas na clínica
SELECT COUNT(*) AS qtd_especialidades
FROM especialidade;

-- 1.2 Quantidade de pacientes nascidos antes do ano 2000
SELECT COUNT(*) AS qtd_pacientes_pre_2000
FROM paciente
WHERE data_nasc_p < '2000-01-01';

-- 1.3 Buscas textuais e filtros com padrões (exemplos de segmentação cadastral)
SELECT id_p, nome_p, data_nasc_p
FROM paciente
WHERE nome_p LIKE 'J%';

SELECT id_p, nome_p, data_nasc_p
FROM paciente
WHERE nome_p SIMILAR TO '%(Jose|Joao|José|João)%';

-- 1.4 Médicos com número de registro dentro de uma faixa específica
SELECT nome_m, num_registro
FROM medico
WHERE num_registro BETWEEN 1000 AND 9999;


-- -----------------------------------------------------------------------------
-- BLOCO 2: Análise Operacional de Agendamentos e Demanda
-- -----------------------------------------------------------------------------

-- 2.1 Distribuição de consultas por status (do maior volume para o menor)
SELECT
    COALESCE(status_c, 'Não informado') AS status_consulta,
    COUNT(*) AS quantidade
FROM consulta
GROUP BY status_c
ORDER BY quantidade DESC;

-- 2.2 Volume diário de consultas ordenadas cronologicamente
SELECT
    data_hora_agend::date AS data_agendamento,
    COUNT(*) AS quantidade
FROM consulta
GROUP BY data_hora_agend::date
ORDER BY data_agendamento ASC;

-- 2.3 Quantidade de consultas agendadas para uma data específica
SELECT COUNT(*) AS qtd_consultas_data
FROM consulta
WHERE data_hora_agend::date = '2021-05-10';


-- -----------------------------------------------------------------------------
-- BLOCO 3: Capacidade Médica e Cobertura de Especialidades
-- -----------------------------------------------------------------------------

-- 3.1 Cobertura completa de especialidades (inclui especialidades sem médicos)
SELECT
    e.codigo,
    e.nome_e AS especialidade,
    COUNT(te.medico_id) AS quantidade_medicos
FROM especialidade e
LEFT JOIN tem_especialidade te ON e.codigo = te.espec_cod
GROUP BY e.codigo, e.nome_e
ORDER BY quantidade_medicos DESC, e.codigo ASC;

-- 3.2 Especialidades com maior oferta (pelo menos 2 médicos vinculados)
SELECT
    e.codigo,
    e.nome_e AS especialidade,
    COUNT(te.medico_id) AS quantidade_medicos
FROM especialidade e
JOIN tem_especialidade te ON e.codigo = te.espec_cod
GROUP BY e.codigo, e.nome_e
HAVING COUNT(te.medico_id) >= 2
ORDER BY quantidade_medicos DESC, e.codigo ASC;

-- 3.3 Quantidade de especialidades por médico (inclui médicos sem vínculo)
SELECT
    m.id_m,
    m.nome_m AS medico,
    COUNT(te.espec_cod) AS quantidade_especialidades
FROM medico m
LEFT JOIN tem_especialidade te ON m.id_m = te.medico_id
GROUP BY m.id_m, m.nome_m
ORDER BY quantidade_especialidades DESC, m.nome_m ASC;

-- 3.4 Médicos multi-especialistas (pelo menos 2 especialidades)
SELECT
    m.id_m,
    m.nome_m AS medico,
    COUNT(te.espec_cod) AS quantidade_especialidades
FROM medico m
JOIN tem_especialidade te ON m.id_m = te.medico_id
GROUP BY m.id_m, m.nome_m
HAVING COUNT(te.espec_cod) >= 2
ORDER BY quantidade_especialidades DESC, m.nome_m ASC;


-- -----------------------------------------------------------------------------
-- BLOCO 4: Auditoria de Qualidade de Dados (Data Quality)
-- -----------------------------------------------------------------------------

-- 4.1 Quantidade de médicos com número de registro preenchido vs. total
SELECT
    COUNT(*) AS total_medicos,
    COUNT(num_registro) AS medicos_com_registro,
    COUNT(*) - COUNT(num_registro) AS medicos_sem_registro
FROM medico;

-- 4.2 Identificação de agendamentos inconsistentes
-- (data da consulta anterior à data de nascimento do paciente)
SELECT
    c.id_c,
    p.nome_p,
    p.data_nasc_p,
    c.data_hora_agend::date AS data_consulta
FROM consulta c
JOIN paciente p ON c.paciente_id = p.id_p
WHERE c.data_hora_agend::date < p.data_nasc_p;

-- 4.3 Consultas órfãs ou incompletas (sem médico, sem paciente ou sem status)
SELECT
    id_c,
    medico_id,
    paciente_id,
    data_hora_agend,
    status_c
FROM consulta
WHERE medico_id IS NULL
   OR paciente_id IS NULL
   OR status_c IS NULL;
