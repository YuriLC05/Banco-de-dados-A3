# Projeto Banco de Dados — Gestão Acadêmica

Implementação de referência em **MySQL 8.0.16 ou superior** para o Sistema de
Gestão Acadêmica da Faculdade Internacional da Paraíba. Execute
[`gestao_academica.sql`](./gestao_academica.sql) em uma instância MySQL nova.
O script cria o banco, as seis tabelas, registros de exemplo, consultas, views,
functions e stored procedures; ao final, também demonstra as procedures.

## Modelo entidade-relacionamento

```mermaid
erDiagram
    CURSO ||--o{ ALUNO : vincula
    CURSO ||--o{ DISCIPLINA : oferece
    PROFESSOR ||--o{ PROFESSOR_DISCIPLINA : leciona
    DISCIPLINA ||--o{ PROFESSOR_DISCIPLINA : possui
    ALUNO ||--o{ MATRICULA : realiza
    PROFESSOR_DISCIPLINA ||--o{ MATRICULA : responsavel_por

    CURSO {
        int codigo_curso PK
        varchar nome
        text descricao
        smallint carga_horaria
        enum situacao
    }
    ALUNO {
        varchar matricula PK
        varchar nome_completo
        char cpf UK
        varchar email UK
        date data_nascimento
        date data_ingresso
        int codigo_curso FK
    }
    PROFESSOR {
        int codigo_professor PK
        varchar nome_completo
        char cpf UK
        varchar email UK
        varchar especialidade
        date data_contratacao
    }
    DISCIPLINA {
        int codigo_disciplina PK
        varchar nome
        text descricao
        smallint carga_horaria
        int codigo_curso FK
    }
    PROFESSOR_DISCIPLINA {
        int codigo_professor PK,FK
        int codigo_disciplina PK,FK
    }
    MATRICULA {
        int codigo_matricula PK
        varchar matricula_aluno FK
        int codigo_disciplina FK
        int codigo_professor FK
        tinyint semestre
        year ano
        date data_matricula
        decimal nota
        varchar situacao_academica calculada
    }
```

### Cardinalidades e integridade

- Um curso pode possuir vários alunos e disciplinas; cada aluno e disciplina
  pertence a um curso.
- Professores e disciplinas têm relacionamento N:N, resolvido por
  `professor_disciplina`.
- Cada matrícula referencia um aluno e uma combinação válida de professor e
  disciplina. A FK composta garante que o professor esteja associado à
  disciplina escolhida.
- `UNIQUE (matricula_aluno, codigo_disciplina, semestre, ano)` impede que o
  mesmo aluno se matricule duas vezes na mesma disciplina no mesmo período.
- CPF, e-mail e nomes de disciplina dentro do curso têm restrições de
  unicidade. Carga horária, semestre e nota são validados por `CHECK`.
- A situação da matrícula é uma coluna gerada a partir da nota: nota nula é
  **Pendente**, nota >= 7 é **Aprovado**, nota de 5 a < 7 é **Recuperação** e
  nota < 5 é **Reprovado**.

## Resumo das tabelas

| Tabela | Chave primária | Finalidade |
|---|---|---|
| `curso` | `codigo_curso` | Cursos, carga horária e situação de oferta |
| `aluno` | `matricula` | Dados pessoais e curso vinculado |
| `professor` | `codigo_professor` | Dados cadastrais e especialidade |
| `disciplina` | `codigo_disciplina` | Disciplinas vinculadas a cursos |
| `professor_disciplina` | `codigo_professor`, `codigo_disciplina` | Associação N:N entre docentes e disciplinas |
| `matricula` | `codigo_matricula` | Matrículas, período, nota e situação calculada |

Os nomes dos alunos e professores nos registros seguem a proposta de personagens
da Marvel. O script contém 4 cursos, 20 alunos, 7 professores antes da exclusão
de um registro demonstrativo sem dependências (6 restantes), 12 disciplinas,
12 associações professor-disciplina e 31 matrículas antes da exclusão
demonstrativa de uma matrícula (30 restantes). A chamada de demonstração de
`sp_cadastrar_aluno` acrescenta um aluno ao final da execução.

## Objetos programáveis e consultas

- Views: `vw_alunos_cursos`, `vw_desempenho_academico` e
  `vw_resumo_disciplinas`.
- Functions: `calcular_media(nota1, nota2)` e `verificar_situacao(nota)`.
- Procedures: `sp_cadastrar_aluno`, `sp_listar_alunos_curso` e
  `sp_atualizar_nota`. O cadastro valida dados e usa handler para rollback e
  propagação de erros.
- As 12 consultas pedidas e exemplos de consulta às views e chamada das
  functions/procedures estão incluídos no final do arquivo SQL.

