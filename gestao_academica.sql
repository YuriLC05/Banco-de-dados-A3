CREATE DATABASE IF NOT EXISTS gestao_academica
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE gestao_academica;

CREATE TABLE curso (
    codigo_curso INT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL UNIQUE,
    descricao TEXT,
    carga_horaria SMALLINT UNSIGNED NOT NULL,
    situacao ENUM('ativo', 'inativo') NOT NULL DEFAULT 'ativo',
    CONSTRAINT chk_curso_carga CHECK (carga_horaria > 0)
);

CREATE TABLE aluno (
    matricula VARCHAR(20) PRIMARY KEY,
    nome_completo VARCHAR(150) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    email VARCHAR(254) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    data_nascimento DATE NOT NULL,
    data_ingresso DATE NOT NULL,
    codigo_curso INT NOT NULL,
    CONSTRAINT fk_aluno_curso
        FOREIGN KEY (codigo_curso) REFERENCES curso (codigo_curso)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_aluno_cpf CHECK (cpf REGEXP '^[0-9]{11}$'),
    CONSTRAINT chk_aluno_datas CHECK (data_ingresso >= data_nascimento)
);

CREATE TABLE professor (
    codigo_professor INT PRIMARY KEY,
    nome_completo VARCHAR(150) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    email VARCHAR(254) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    especialidade VARCHAR(120) NOT NULL,
    data_contratacao DATE NOT NULL,
    CONSTRAINT chk_professor_cpf CHECK (cpf REGEXP '^[0-9]{11}$')
);

CREATE TABLE disciplina (
    codigo_disciplina INT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    descricao TEXT,
    carga_horaria SMALLINT UNSIGNED NOT NULL,
    codigo_curso INT NOT NULL,
    CONSTRAINT uq_disciplina_curso_nome UNIQUE (codigo_curso, nome),
    CONSTRAINT fk_disciplina_curso
        FOREIGN KEY (codigo_curso) REFERENCES curso (codigo_curso)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_disciplina_carga CHECK (carga_horaria > 0)
);

CREATE TABLE professor_disciplina (
    codigo_professor INT NOT NULL,
    codigo_disciplina INT NOT NULL,
    PRIMARY KEY (codigo_professor, codigo_disciplina),
    CONSTRAINT fk_pd_professor
        FOREIGN KEY (codigo_professor) REFERENCES professor (codigo_professor)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_pd_disciplina
        FOREIGN KEY (codigo_disciplina) REFERENCES disciplina (codigo_disciplina)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE matricula (
    codigo_matricula INT PRIMARY KEY,
    matricula_aluno VARCHAR(20) NOT NULL,
    codigo_disciplina INT NOT NULL,
    codigo_professor INT NOT NULL,
    semestre TINYINT UNSIGNED NOT NULL,
    ano YEAR NOT NULL,
    data_matricula DATE NOT NULL DEFAULT (CURRENT_DATE),
    nota DECIMAL(4,2),
    situacao_academica VARCHAR(20)
        GENERATED ALWAYS AS (
            CASE
                WHEN nota IS NULL THEN 'Pendente'
                WHEN nota >= 7 THEN 'Aprovado'
                WHEN nota >= 5 THEN 'Recuperação'
                ELSE 'Reprovado'
            END
        ) STORED,
    CONSTRAINT uq_matricula_aluno_disciplina_periodo
        UNIQUE (matricula_aluno, codigo_disciplina, semestre, ano),
    CONSTRAINT fk_matricula_aluno
        FOREIGN KEY (matricula_aluno) REFERENCES aluno (matricula)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_matricula_professor_disciplina
        FOREIGN KEY (codigo_professor, codigo_disciplina)
        REFERENCES professor_disciplina (codigo_professor, codigo_disciplina)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_matricula_semestre CHECK (semestre IN (1, 2)),
    CONSTRAINT chk_matricula_nota CHECK (nota IS NULL OR nota BETWEEN 0 AND 10)
);

INSERT INTO curso (codigo_curso, nome, descricao, carga_horaria, situacao) VALUES
(1, 'Ciência da Computação', 'Bacharelado em fundamentos e aplicações da computação.', 3200, 'ativo'),
(2, 'Administração', 'Bacharelado em gestão de organizações.', 3000, 'ativo'),
(3, 'Enfermagem', 'Bacharelado em cuidado e promoção da saúde.', 4000, 'ativo'),
(4, 'Direito', 'Bacharelado em ciências jurídicas.', 3700, 'ativo');

INSERT INTO aluno
(matricula, nome_completo, cpf, email, telefone, data_nascimento, data_ingresso, codigo_curso)
VALUES
('20260001', 'Peter Parker (Homem-Aranha)', '10000000001', 'ana.lima@example.edu', '83990000001', '2004-02-14', '2026-02-02', 1),
('20260002', 'Tony Stark (Homem de Ferro)', '10000000002', 'bruno.alves@example.edu', '83990000002', '2003-06-21', '2026-02-02', 1),
('20260003', 'Steve Rogers (Capitao America)', '10000000003', 'camila.rocha@example.edu', '83990000003', '2004-11-09', '2026-02-02', 1),
('20260004', 'Thor Odinson (Thor)', '10000000004', 'daniel.costa@example.edu', '83990000004', '2002-03-30', '2026-02-02', 1),
('20260005', 'Bruce Banner (Hulk)', '10000000005', 'eduarda.silva@example.edu', '83990000005', '2005-01-18', '2026-02-02', 1),
('20260006', 'Natasha Romanoff (Viuva Negra)', '10000000006', 'felipe.nunes@example.edu', '83990000006', '2003-08-12', '2026-02-02', 2),
('20260007', 'Clint Barton (Gaviao Arqueiro)', '10000000007', 'gabriela.melo@example.edu', '83990000007', '2004-05-25', '2026-02-02', 2),
('20260008', 'TChalla (Pantera Negra)', '10000000008', 'heitor.santos@example.edu', '83990000008', '2002-12-03', '2026-02-02', 2),
('20260009', 'Stephen Strange (Doutor Estranho)', '10000000009', 'isabela.freire@example.edu', '83990000009', '2005-04-16', '2026-02-02', 2),
('20260010', 'Wanda Maximoff (Feiticeira Escarlate)', '10000000010', 'joao.araujo@example.edu', '83990000010', '2003-09-07', '2026-02-02', 2),
('20260011', 'Vision (Visao)', '10000000011', 'karen.barros@example.edu', '83990000011', '2004-07-11', '2026-02-02', 3),
('20260012', 'Sam Wilson (Falcao)', '10000000012', 'lucas.cavalcante@example.edu', '83990000012', '2002-10-28', '2026-02-02', 3),
('20260013', 'Bucky Barnes (Soldado Invernal)', '10000000013', 'mariana.batista@example.edu', '83990000013', '2005-03-05', '2026-02-02', 3),
('20260014', 'Scott Lang (Homem-Formiga)', '10000000014', 'nicolas.farias@example.edu', '83990000014', '2003-01-23', '2026-02-02', 3),
('20260015', 'Hope van Dyne (Vespa)', '10000000015', 'olivia.dantas@example.edu', '83990000015', '2004-12-19', '2026-02-02', 3),
('20260016', 'Carol Danvers (Capita Marvel)', '10000000016', 'paulo.andrade@example.edu', '83990000016', '2002-04-02', '2026-02-02', 4),
('20260017', 'Peter Quill (Senhor das Estrelas)', '10000000017', 'quezia.lima@example.edu', '83990000017', '2005-08-14', '2026-02-02', 4),
('20260018', 'Gamora', '10000000018', 'rafael.melo@example.edu', '83990000018', '2003-02-17', '2026-02-02', 4),
('20260019', 'Drax (Destruidor)', '10000000019', 'sofia.queiroz@example.edu', '83990000019', '2004-06-06', '2026-02-02', 4),
('20260020', 'Rocket Raccoon', '10000000020', 'thiago.reis@example.edu', '83990000020', '2002-11-27', '2026-02-02', 4);

INSERT INTO professor
(codigo_professor, nome_completo, cpf, email, telefone, especialidade, data_contratacao)
VALUES
(1, 'Prof. Charles Xavier (Professor X)', '20000000001', 'alice.monteiro@example.edu', '83991110001', 'Programacao e algoritmos', '2020-03-01'),
(2, 'Prof. Logan (Wolverine)', '20000000002', 'bernardo.lima@example.edu', '83991110002', 'Sistemas e gestao', '2019-08-15'),
(3, 'Prof. Ororo Munroe (Tempestade)', '20000000003', 'clara.nogueira@example.edu', '83991110003', 'Redes e infraestrutura', '2021-02-10'),
(4, 'Prof. Matt Murdock (Demolidor)', '20000000004', 'diego.carvalho@example.edu', '83991110004', 'Administracao e financas', '2018-07-20'),
(5, 'Prof. Jean Grey (Fenix)', '20000000005', 'elisa.barros@example.edu', '83991110005', 'Saude coletiva', '2022-01-17'),
(6, 'Prof. Wade Wilson (Deadpool)', '20000000006', 'fabio.azevedo@example.edu', '83991110006', 'Direito civil', '2017-05-08'),
(7, 'Prof. Nick Fury', '20000000007', 'temporario@example.edu', '83991110007', 'Cadastro demonstrativo', '2026-01-05');

INSERT INTO disciplina (codigo_disciplina, nome, descricao, carga_horaria, codigo_curso) VALUES
(101, 'Algoritmos', 'Logica de programacao e construcao de algoritmos.', 80, 1),
(102, 'Banco de Dados', 'Modelagem relacional e linguagem SQL.', 80, 1),
(103, 'Redes de Computadores', 'Arquiteturas e protocolos de redes.', 60, 1),
(201, 'Fundamentos de Administracao', 'Principios e funcoes administrativas.', 60, 2),
(202, 'Contabilidade Geral', 'Conceitos contabeis para organizacoes.', 80, 2),
(203, 'Gestao de Pessoas', 'Praticas de desenvolvimento de equipes.', 60, 2),
(301, 'Anatomia Humana', 'Estruturas e sistemas do corpo humano.', 80, 3),
(302, 'Saude Coletiva', 'Politicas e praticas de saude publica.', 80, 3),
(303, 'Farmacologia', 'Principios de medicamentos e seus efeitos.', 60, 3),
(401, 'Introducao ao Direito', 'Conceitos fundamentais das ciencias juridicas.', 80, 4),
(402, 'Direito Civil', 'Institutos fundamentais do direito civil.', 80, 4),
(403, 'Direito Constitucional', 'Principios e organizacao constitucional.', 60, 4);

INSERT INTO professor_disciplina (codigo_professor, codigo_disciplina) VALUES
(1, 101), (2, 102), (3, 103),
(4, 201), (2, 202), (4, 203),
(5, 301), (3, 302), (5, 303),
(6, 401), (6, 402), (1, 403);

INSERT INTO matricula
(codigo_matricula, matricula_aluno, codigo_disciplina, codigo_professor, semestre, ano, data_matricula, nota)
VALUES
(1, '20260001', 101, 1, 1, 2026, '2026-02-03', 8.50),
(2, '20260001', 102, 2, 1, 2026, '2026-02-03', 6.00),
(3, '20260002', 101, 1, 1, 2026, '2026-02-03', 4.50),
(4, '20260002', 103, 3, 1, 2026, '2026-02-03', 7.25),
(5, '20260003', 102, 2, 1, 2026, '2026-02-03', 9.00),
(6, '20260003', 103, 3, 1, 2026, '2026-02-03', NULL),
(7, '20260004', 101, 1, 1, 2026, '2026-02-03', 5.50),
(8, '20260004', 102, 2, 1, 2026, '2026-02-03', 7.00),
(9, '20260005', 103, 3, 1, 2026, '2026-02-03', 6.75),
(10, '20260005', 101, 1, 1, 2026, '2026-02-03', 8.00),
(11, '20260006', 201, 4, 1, 2026, '2026-02-03', 7.80),
(12, '20260006', 202, 2, 1, 2026, '2026-02-03', 6.20),
(13, '20260007', 203, 4, 1, 2026, '2026-02-03', 9.10),
(14, '20260007', 201, 4, 1, 2026, '2026-02-03', 4.00),
(15, '20260008', 202, 2, 1, 2026, '2026-02-03', 5.00),
(16, '20260008', 203, 4, 1, 2026, '2026-02-03', 7.40),
(17, '20260009', 201, 4, 1, 2026, '2026-02-03', NULL),
(18, '20260009', 202, 2, 1, 2026, '2026-02-03', 8.30),
(19, '20260010', 203, 4, 1, 2026, '2026-02-03', 6.50),
(20, '20260010', 201, 4, 1, 2026, '2026-02-03', 7.00),
(21, '20260011', 301, 5, 1, 2026, '2026-02-03', 8.20),
(22, '20260011', 302, 3, 1, 2026, '2026-02-03', 6.40),
(23, '20260012', 303, 5, 1, 2026, '2026-02-03', 4.80),
(24, '20260012', 301, 5, 1, 2026, '2026-02-03', 7.60),
(25, '20260013', 302, 3, 1, 2026, '2026-02-03', 9.20),
(26, '20260014', 303, 5, 1, 2026, '2026-02-03', 5.80),
(27, '20260015', 301, 5, 1, 2026, '2026-02-03', NULL),
(28, '20260016', 401, 6, 1, 2026, '2026-02-03', 7.50),
(29, '20260017', 402, 6, 1, 2026, '2026-02-03', 6.00),
(30, '20260018', 403, 1, 1, 2026, '2026-02-03', 4.20),
(31, '20260020', 403, 1, 1, 2026, '2026-02-03', 8.00);

-- Operacoes obrigatorias de manipulacao: tres UPDATEs e duas exclusoes.
UPDATE aluno
SET email = 'ana.beatriz.lima@example.edu'
WHERE matricula = '20260001';

UPDATE disciplina
SET carga_horaria = 90
WHERE codigo_disciplina = 102;

UPDATE matricula
SET nota = 7.50
WHERE codigo_matricula = 2;

DELETE FROM matricula
WHERE codigo_matricula = 30;

-- Registro sem dependencias, incluido apenas para demonstrar a exclusao.
DELETE FROM professor
WHERE codigo_professor = 7;

CREATE OR REPLACE VIEW vw_alunos_cursos AS
SELECT
    a.matricula,
    a.nome_completo AS nome_aluno,
    a.email,
    c.nome AS curso
FROM aluno AS a
INNER JOIN curso AS c ON c.codigo_curso = a.codigo_curso;

CREATE OR REPLACE VIEW vw_desempenho_academico AS
SELECT
    a.nome_completo AS nome_aluno,
    d.nome AS disciplina,
    p.nome_completo AS professor,
    m.nota,
    CASE
        WHEN m.nota IS NULL THEN 'Pendente'
        WHEN m.nota >= 7 THEN 'Aprovado'
        WHEN m.nota >= 5 THEN 'Recuperação'
        ELSE 'Reprovado'
    END AS situacao_academica
FROM matricula AS m
INNER JOIN aluno AS a ON a.matricula = m.matricula_aluno
INNER JOIN disciplina AS d ON d.codigo_disciplina = m.codigo_disciplina
INNER JOIN professor AS p ON p.codigo_professor = m.codigo_professor;

CREATE OR REPLACE VIEW vw_resumo_disciplinas AS
SELECT
    d.nome AS disciplina,
    c.nome AS curso,
    COUNT(m.codigo_matricula) AS quantidade_alunos_matriculados,
    ROUND(AVG(m.nota), 2) AS media_notas
FROM disciplina AS d
INNER JOIN curso AS c ON c.codigo_curso = d.codigo_curso
LEFT JOIN matricula AS m ON m.codigo_disciplina = d.codigo_disciplina
GROUP BY d.codigo_disciplina, d.nome, c.nome;

DELIMITER //

CREATE FUNCTION calcular_media(p_nota1 DECIMAL(4,2), p_nota2 DECIMAL(4,2))
RETURNS DECIMAL(4,2)
DETERMINISTIC
NO SQL
RETURN ROUND((p_nota1 + p_nota2) / 2, 2)//

CREATE FUNCTION verificar_situacao(p_nota DECIMAL(4,2))
RETURNS VARCHAR(20)
DETERMINISTIC
NO SQL
RETURN CASE
    WHEN p_nota IS NULL THEN 'Pendente'
    WHEN p_nota >= 7 THEN 'Aprovado'
    WHEN p_nota >= 5 THEN 'Recuperação'
    ELSE 'Reprovado'
END//

CREATE PROCEDURE sp_cadastrar_aluno(
    IN p_matricula VARCHAR(20),
    IN p_nome_completo VARCHAR(150),
    IN p_cpf CHAR(11),
    IN p_email VARCHAR(254),
    IN p_telefone VARCHAR(20),
    IN p_data_nascimento DATE,
    IN p_data_ingresso DATE,
    IN p_codigo_curso INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_matricula IS NULL OR TRIM(p_matricula) = ''
       OR p_nome_completo IS NULL OR TRIM(p_nome_completo) = ''
       OR p_cpf IS NULL OR p_cpf NOT REGEXP '^[0-9]{11}$'
       OR p_email IS NULL OR TRIM(p_email) = ''
       OR p_data_nascimento IS NULL OR p_data_ingresso IS NULL
       OR p_data_ingresso < p_data_nascimento
       OR p_codigo_curso IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Dados obrigatorios do aluno invalidos.';
    END IF;

    START TRANSACTION;
    INSERT INTO aluno (
        matricula, nome_completo, cpf, email, telefone,
        data_nascimento, data_ingresso, codigo_curso
    ) VALUES (
        p_matricula, p_nome_completo, p_cpf, p_email, p_telefone,
        p_data_nascimento, p_data_ingresso, p_codigo_curso
    );
    COMMIT;
END//

CREATE PROCEDURE sp_listar_alunos_curso(IN p_codigo_curso INT)
BEGIN
    IF p_codigo_curso IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'O codigo do curso deve ser informado.';
    END IF;

    SELECT matricula, nome_completo, email, telefone, data_ingresso
    FROM aluno
    WHERE codigo_curso = p_codigo_curso
    ORDER BY nome_completo;
END//

CREATE PROCEDURE sp_atualizar_nota(
    IN p_codigo_matricula INT,
    IN p_nova_nota DECIMAL(4,2)
)
BEGIN
    IF p_codigo_matricula IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'O codigo da matricula deve ser informado.';
    END IF;

    IF p_nova_nota IS NOT NULL AND (p_nova_nota < 0 OR p_nova_nota > 10) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A nota deve estar entre 0 e 10.';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM matricula WHERE codigo_matricula = p_codigo_matricula
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Matricula nao encontrada.';
    END IF;

    UPDATE matricula
    SET nota = p_nova_nota
    WHERE codigo_matricula = p_codigo_matricula;
END//

DELIMITER ;

-- Consultas requeridas (execute individualmente conforme a necessidade).
-- 1. Todos os alunos.
SELECT matricula, nome_completo, cpf, email, telefone
FROM aluno
ORDER BY nome_completo;

-- 2. Cursos ativos/disponiveis.
SELECT codigo_curso, nome, descricao, carga_horaria, situacao
FROM curso
WHERE situacao = 'ativo'
ORDER BY nome;

-- 3. Alunos e respectivos cursos.
SELECT a.matricula, a.nome_completo, c.nome AS curso
FROM aluno AS a
INNER JOIN curso AS c ON c.codigo_curso = a.codigo_curso
ORDER BY c.nome, a.nome_completo;

-- 4. Disciplinas de um curso (exemplo: Ciencia da Computacao).
SELECT d.codigo_disciplina, d.nome, d.carga_horaria
FROM disciplina AS d
INNER JOIN curso AS c ON c.codigo_curso = d.codigo_curso
WHERE c.codigo_curso = 1
ORDER BY d.nome;

-- 5. Professores e disciplinas que lecionam.
SELECT p.nome_completo AS professor, d.nome AS disciplina, c.nome AS curso
FROM professor AS p
INNER JOIN professor_disciplina AS pd ON pd.codigo_professor = p.codigo_professor
INNER JOIN disciplina AS d ON d.codigo_disciplina = pd.codigo_disciplina
INNER JOIN curso AS c ON c.codigo_curso = d.codigo_curso
ORDER BY p.nome_completo, d.nome;

-- 6. Alunos matriculados em uma disciplina (exemplo: Algoritmos).
SELECT a.matricula, a.nome_completo, m.semestre, m.ano
FROM matricula AS m
INNER JOIN aluno AS a ON a.matricula = m.matricula_aluno
WHERE m.codigo_disciplina = 101
ORDER BY a.nome_completo;

-- 7. Historico academico (exemplo: aluno 20260001).
SELECT a.matricula, a.nome_completo, d.nome AS disciplina, m.semestre, m.ano,
       m.nota, m.situacao_academica
FROM matricula AS m
INNER JOIN aluno AS a ON a.matricula = m.matricula_aluno
INNER JOIN disciplina AS d ON d.codigo_disciplina = m.codigo_disciplina
WHERE a.matricula = '20260001'
ORDER BY m.ano, m.semestre, d.nome;

-- 8. Alunos com nota igual ou superior a 7.
SELECT a.matricula, a.nome_completo, d.nome AS disciplina, m.nota
FROM matricula AS m
INNER JOIN aluno AS a ON a.matricula = m.matricula_aluno
INNER JOIN disciplina AS d ON d.codigo_disciplina = m.codigo_disciplina
WHERE m.nota >= 7
ORDER BY m.nota DESC;

-- 9. Alunos em recuperacao.
SELECT a.matricula, a.nome_completo, d.nome AS disciplina, m.nota
FROM matricula AS m
INNER JOIN aluno AS a ON a.matricula = m.matricula_aluno
INNER JOIN disciplina AS d ON d.codigo_disciplina = m.codigo_disciplina
WHERE m.nota >= 5 AND m.nota < 7
ORDER BY a.nome_completo;

-- 10. Alunos reprovados.
SELECT a.matricula, a.nome_completo, d.nome AS disciplina, m.nota
FROM matricula AS m
INNER JOIN aluno AS a ON a.matricula = m.matricula_aluno
INNER JOIN disciplina AS d ON d.codigo_disciplina = m.codigo_disciplina
WHERE m.nota < 5
ORDER BY a.nome_completo;

-- 11. Quantidade de alunos por curso, inclusive cursos sem alunos.
SELECT c.nome AS curso, COUNT(a.matricula) AS quantidade_alunos
FROM curso AS c
LEFT JOIN aluno AS a ON a.codigo_curso = c.codigo_curso
GROUP BY c.codigo_curso, c.nome
ORDER BY quantidade_alunos DESC, c.nome;

-- 12. Media, maior e menor nota por disciplina.
SELECT d.nome AS disciplina, ROUND(AVG(m.nota), 2) AS media,
       MAX(m.nota) AS maior_nota, MIN(m.nota) AS menor_nota
FROM disciplina AS d
LEFT JOIN matricula AS m ON m.codigo_disciplina = d.codigo_disciplina
GROUP BY d.codigo_disciplina, d.nome
HAVING COUNT(m.codigo_matricula) > 0
ORDER BY d.nome;

-- Consultas diretamente sobre as Views.
SELECT * FROM vw_alunos_cursos ORDER BY nome_aluno;
SELECT * FROM vw_desempenho_academico ORDER BY nome_aluno, disciplina;
SELECT * FROM vw_resumo_disciplinas ORDER BY curso, disciplina;

-- Exemplos das Functions.
SELECT calcular_media(8.00, 6.00) AS media_exemplo;
SELECT verificar_situacao(8.50) AS situacao_exemplo;

-- Exemplos das Stored Procedures.
CALL sp_cadastrar_aluno(
    '20260021', 'Miles Morales (Homem-Aranha)', '10000000021',
    'demonstracao@example.edu', '83990000021',
    '2004-04-20', '2026-02-02', 1
);
CALL sp_listar_alunos_curso(1);
CALL sp_atualizar_nota(1, 8.75);
