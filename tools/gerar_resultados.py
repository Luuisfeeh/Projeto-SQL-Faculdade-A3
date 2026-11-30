"""Gera o bloco de resultados de sql/03-consultas.sql e verifica os cenários mínimos.

Uso (na raiz do repositório):
    python3 tools/gerar_resultados.py            # usa sql/00-base-fornecida.sql
    python3 tools/gerar_resultados.py --verificar  # só verifica, sem reescrever o arquivo
Requer apenas Python 3 (módulo sqlite3 da biblioteca padrão).
"""
import argparse, os, sqlite3, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ap = argparse.ArgumentParser()
ap.add_argument('--base', default=os.path.join(ROOT, 'sql', '00-base-fornecida.sql'))
ap.add_argument('--verificar', action='store_true', help='apenas verifica os requisitos')
args = ap.parse_args()
OFICIAL = os.path.abspath(args.base) == os.path.join(ROOT, 'sql', '00-base-fornecida.sql')
if not os.path.exists(args.base):
    sys.exit('Base não encontrada: ' + args.base + ' (copie base_carros.sql para sql/00-base-fornecida.sql)')

Q = []
def add(n, nivel, pergunta, rn, sql):
    Q.append((n, nivel, pergunta, rn, sql.strip()))

add(1, 'Básico', 'Quais veículos estão no estacionamento agora (entrada sem saída)? Placa e horário de entrada, do mais antigo ao mais recente.', 'RN06', """
SELECT placa, data_hora_entrada
FROM estadia
WHERE data_hora_saida IS NULL
ORDER BY data_hora_entrada ASC;""")

add(2, 'Básico', 'Quais veículos cadastrados não têm cliente associado?', 'RN02', """
SELECT v.placa, ma.nome AS marca, mo.nome AS modelo
FROM veiculo v
JOIN modelo mo ON mo.cod_modelo = v.cod_modelo
JOIN marca  ma ON ma.cod_marca  = mo.cod_marca
WHERE v.cod_cliente IS NULL
ORDER BY v.placa;""")

add(3, 'Básico', 'Quais mensalidades ainda não foram pagas? Contrato, competência e vencimento.', 'RN13', """
SELECT cod_contrato, competencia, data_vencimento
FROM mensalidade
WHERE data_pagamento IS NULL
ORDER BY data_vencimento, cod_contrato;""")

add(4, 'Básico', 'Qual era a tarifa por hora vigente em 05/03/2024?', 'RN09', """
SELECT valor_hora, vigencia_inicio
FROM tarifa
WHERE vigencia_inicio <= '2024-03-05'
ORDER BY vigencia_inicio DESC
LIMIT 1;""")

add(5, 'Agregação', 'Quantas estadias começaram em cada dia?', 'RN06', """
SELECT date(data_hora_entrada) AS dia, COUNT(*) AS qtd_estadias
FROM estadia
GROUP BY date(data_hora_entrada)
ORDER BY dia;""")

add(6, 'Agregação', 'Quanto foi recebido em cada forma de pagamento?', 'RN10', """
SELECT forma, COUNT(*) AS qtd_pagamentos, SUM(valor) AS total_recebido
FROM pagamento
GROUP BY forma
ORDER BY forma;""")

add(7, 'Agregação', 'Quantas ocorrências houve de cada tipo?', 'RN15', """
SELECT t.nome AS tipo, COUNT(*) AS qtd_ocorrencias
FROM ocorrencia o
JOIN tipo_ocorrencia t ON t.cod_tipo = o.cod_tipo
GROUP BY t.cod_tipo, t.nome
ORDER BY t.nome;""")

add(8, 'Agregação', 'Qual a permanência média, em minutos, das estadias encerradas?', 'RN06', """
SELECT ROUND(AVG((CAST(strftime('%s', data_hora_saida)   AS INTEGER)
                - CAST(strftime('%s', data_hora_entrada) AS INTEGER)) / 60.0), 1)
       AS permanencia_media_min
FROM estadia
WHERE data_hora_saida IS NOT NULL;""")

add(9, 'Junções', 'Para cada estadia, mostrar a placa, a marca e o modelo do veículo.', 'RN01', """
SELECT e.cod_estadia, e.placa, ma.nome AS marca, mo.nome AS modelo
FROM estadia e
JOIN veiculo v  ON v.placa      = e.placa
JOIN modelo  mo ON mo.cod_modelo = v.cod_modelo
JOIN marca   ma ON ma.cod_marca  = mo.cod_marca
ORDER BY e.cod_estadia;""")

add(10, 'Junções', 'Listar os contratos com o nome do cliente, a placa e o modelo do veículo.', 'RN12', """
SELECT c.cod_contrato, cl.nome AS cliente, c.placa, mo.nome AS modelo
FROM contrato c
JOIN cliente cl ON cl.cod_cliente = c.cod_cliente
JOIN veiculo v  ON v.placa        = c.placa
JOIN modelo  mo ON mo.cod_modelo  = v.cod_modelo
ORDER BY c.cod_contrato;""")

add(11, 'Junções', 'Quantas estadias cada loja conveniada vinculou, incluindo as lojas sem nenhuma?', 'RN11', """
SELECT l.cod_loja, l.nome, COUNT(e.cod_estadia) AS qtd_estadias
FROM loja_conveniada l
LEFT JOIN estadia e ON e.cod_loja = l.cod_loja
GROUP BY l.cod_loja, l.nome
ORDER BY l.cod_loja;""")

add(12, 'Junções', 'Listar as ocorrências com data e hora, tipo, placa do veículo e nome do funcionário que registrou.', 'RN15', """
SELECT o.data_hora, t.nome AS tipo, e.placa, f.nome AS funcionario
FROM ocorrencia o
JOIN tipo_ocorrencia t ON t.cod_tipo        = o.cod_tipo
JOIN estadia e         ON e.cod_estadia     = o.cod_estadia
JOIN funcionario f     ON f.cod_funcionario = o.cod_funcionario
ORDER BY o.data_hora;""")

add(13, 'Avançado', 'Quantas vagas estão livres agora?', 'RN03, RN04', """
SELECT p.capacidade_maxima,
       (SELECT COUNT(*) FROM estadia WHERE data_hora_saida IS NULL) AS veiculos_dentro,
       p.capacidade_maxima
         - (SELECT COUNT(*) FROM estadia WHERE data_hora_saida IS NULL) AS vagas_livres
FROM estacionamento p;""")

add(14, 'Avançado', 'Qual o valor devido em cada estadia rotativa encerrada, pela tarifa vigente na data da entrada, com fração contando como hora cheia?', 'RN08, RN09', """
-- horas = teto(segundos / 3600), feito com aritmética inteira: (seg + 3599) / 3600
WITH rotativas AS (
    SELECT e.cod_estadia, e.placa, e.data_hora_entrada,
           (CAST(strftime('%s', e.data_hora_saida)   AS INTEGER)
          - CAST(strftime('%s', e.data_hora_entrada) AS INTEGER) + 3599) / 3600 AS horas
    FROM estadia e
    WHERE e.data_hora_saida IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM contrato c
                      WHERE c.placa = e.placa
                        AND date(e.data_hora_entrada) BETWEEN c.data_inicio AND c.data_fim)
)
SELECT r.cod_estadia, r.placa, r.data_hora_entrada, t.valor_hora, r.horas,
       r.horas * t.valor_hora AS valor_devido
FROM rotativas r
JOIN tarifa t
  ON t.vigencia_inicio = (SELECT MAX(t2.vigencia_inicio) FROM tarifa t2
                          WHERE t2.vigencia_inicio <= date(r.data_hora_entrada))
ORDER BY r.cod_estadia;""")

add(15, 'Avançado', 'Classificar cada estadia como rotativa ou de mensalista (veículo com contrato vigente na data da entrada).', 'RN07', """
SELECT e.cod_estadia, e.placa, e.data_hora_entrada,
       CASE WHEN EXISTS (SELECT 1 FROM contrato c
                         WHERE c.placa = e.placa
                           AND date(e.data_hora_entrada) BETWEEN c.data_inicio AND c.data_fim)
            THEN 'mensalista' ELSE 'rotativa' END AS tipo_estadia
FROM estadia e
ORDER BY e.cod_estadia;""")

add(16, 'Avançado', 'Auditoria: quais placas têm mais de uma estadia em aberto? (deve retornar vazio)', 'RN05', """
SELECT placa, COUNT(*) AS estadias_em_aberto
FROM estadia
WHERE data_hora_saida IS NULL
GROUP BY placa
HAVING COUNT(*) > 1;""")

add(17, 'Avançado', 'Auditoria: quais contratos do mesmo veículo têm períodos sobrepostos? (deve retornar vazio)', 'RN14', """
SELECT a.placa, a.cod_contrato AS contrato_a, b.cod_contrato AS contrato_b
FROM contrato a
JOIN contrato b
  ON b.placa = a.placa
 AND b.cod_contrato > a.cod_contrato
 AND a.data_inicio <= b.data_fim
 AND b.data_inicio <= a.data_fim;""")


def lerarq(n): return open(os.path.join(ROOT, 'sql', n), encoding='utf-8').read()
con = sqlite3.connect(':memory:')
con.executescript(open(args.base, encoding='utf-8').read())
con.executescript(lerarq('01-schema.sql'))
con.executescript(lerarq('02-dados.sql'))

# ---------------- verificação dos cenários mínimos do enunciado ----------------
def um(sql): return con.execute(sql).fetchone()[0]
checks = [
 ('FKs íntegras', con.execute('PRAGMA foreign_key_check').fetchall() == []),
 ('estacionamento: 1 registro, capacidade 80', um('SELECT COUNT(*) FROM estacionamento WHERE capacidade_maxima=80') == 1),
 ('funcionários >= 3', um('SELECT COUNT(*) FROM funcionario') >= 3),
 ('clientes >= 5', um('SELECT COUNT(*) FROM cliente') >= 5),
 ('veículos >= 15', um('SELECT COUNT(*) FROM veiculo') >= 15),
 ('veículos de >= 5 modelos', um('SELECT COUNT(DISTINCT cod_modelo) FROM veiculo') >= 5),
 ('veículos de >= 3 marcas', um('SELECT COUNT(DISTINCT m.cod_marca) FROM veiculo v JOIN modelo m USING(cod_modelo)') >= 3),
 ('>= 3 veículos sem cliente', um('SELECT COUNT(*) FROM veiculo WHERE cod_cliente IS NULL') >= 3),
 ('>= 2 tarifas', um('SELECT COUNT(*) FROM tarifa') >= 2),
 ('tarifa vigente em 2024-03-05', um("SELECT COUNT(*) FROM tarifa WHERE vigencia_inicio <= '2024-03-05'") >= 1),
 ('3 contratos de clientes diferentes', um('SELECT COUNT(DISTINCT cod_cliente) FROM contrato') >= 3),
 ('>= 1 contrato encerrado', um("SELECT COUNT(*) FROM contrato WHERE data_fim < date('now')") >= 1),
 ('mensalidades >= 6', um('SELECT COUNT(*) FROM mensalidade') >= 6),
 ('>= 2 pagas e >= 2 pendentes', um('SELECT COUNT(*) FROM mensalidade WHERE data_pagamento IS NOT NULL') >= 2 and um('SELECT COUNT(*) FROM mensalidade WHERE data_pagamento IS NULL') >= 2),
 ('3 lojas, 1 sem estadia', um('SELECT COUNT(*) FROM loja_conveniada') >= 3 and um('SELECT COUNT(*) FROM loja_conveniada l WHERE NOT EXISTS (SELECT 1 FROM estadia e WHERE e.cod_loja=l.cod_loja)') >= 1),
 ('estadias >= 30 em >= 3 dias', um('SELECT COUNT(*) FROM estadia') >= 30 and um('SELECT COUNT(DISTINCT date(data_hora_entrada)) FROM estadia') >= 3),
 ('>= 3 estadias em aberto', um('SELECT COUNT(*) FROM estadia WHERE data_hora_saida IS NULL') >= 3),
 ('>= 5 estadias de mensalistas', um("SELECT COUNT(*) FROM estadia e WHERE EXISTS (SELECT 1 FROM contrato c WHERE c.placa=e.placa AND date(e.data_hora_entrada) BETWEEN c.data_inicio AND c.data_fim)") >= 5),
 ('>= 3 permanências fracionadas', um("SELECT COUNT(*) FROM estadia WHERE data_hora_saida IS NOT NULL AND (CAST(strftime('%s',data_hora_saida) AS INTEGER)-CAST(strftime('%s',data_hora_entrada) AS INTEGER)) % 3600 <> 0") >= 3),
 ('>= 6 estadias com loja', um('SELECT COUNT(*) FROM estadia WHERE cod_loja IS NOT NULL') >= 6),
 ('1 pagamento por rotativa encerrada', um("""SELECT COUNT(*) FROM estadia e WHERE e.data_hora_saida IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM contrato c WHERE c.placa=e.placa AND date(e.data_hora_entrada) BETWEEN c.data_inicio AND c.data_fim)
      AND NOT EXISTS (SELECT 1 FROM pagamento p WHERE p.cod_estadia=e.cod_estadia)""") == 0),
 ('nenhum pagamento em estadia de mensalista ou aberta', um("""SELECT COUNT(*) FROM pagamento p JOIN estadia e USING(cod_estadia)
      WHERE e.data_hora_saida IS NULL OR EXISTS (SELECT 1 FROM contrato c WHERE c.placa=e.placa AND date(e.data_hora_entrada) BETWEEN c.data_inicio AND c.data_fim)""") == 0),
 ('4 formas de pagamento usadas', um('SELECT COUNT(DISTINCT forma) FROM pagamento') == 4),
 ('ocorrências >= 5 de >= 2 tipos', um('SELECT COUNT(*) FROM ocorrencia') >= 5 and um('SELECT COUNT(DISTINCT cod_tipo) FROM ocorrencia') >= 2),
 ('valor do pagamento = valor devido (consulta 14)', None),
]
ok_all = True
res14 = None
for n, nivel, perg, rn, sql in Q:
    if n == 14:
        res14 = {r[0]: r[5] for r in con.execute(sql.rstrip(';'))}
pagos = {r[0]: r[1] for r in con.execute('SELECT cod_estadia, valor FROM pagamento')}
checks[-1] = (checks[-1][0], res14 == pagos)
for nome, ok in checks:
    print(('OK   ' if ok else 'FALHA'), nome); ok_all &= bool(ok)

for n, nivel, perg, rn, sql in Q:
    if n in (16, 17) and con.execute(sql.rstrip(';')).fetchall():
        print('FALHA consulta', n, 'deveria retornar vazio'); ok_all = False
if args.verificar:
    sys.exit(0 if ok_all else 1)

# ---------------- reescreve sql/03-consultas.sql ----------------
def fmt(cols, rows):
    if not rows:
        return ['(nenhuma linha — resultado vazio)']
    data = [[('NULL' if v is None else str(v)) for v in r] for r in rows]
    w = [max(len(c), *(len(r[i]) for r in data)) for i, c in enumerate(cols)]
    line = lambda r: ' | '.join(x.ljust(w[i]) for i, x in enumerate(r)).rstrip()
    return [line(cols), '-+-'.join('-' * x for x in w)] + [line(r) for r in data] + [f'({len(rows)} linha(s))']

aviso = '' if OFICIAL else ("-- ATENÇÃO: os resultados abaixo foram gerados com uma base de marcas/modelos de TESTE\n"
                            "-- (nomes 'Modelo N'). Rode  python3 tools/gerar_resultados.py  com\n"
                            "-- sql/00-base-fornecida.sql no lugar para atualizar as consultas 2, 9 e 10.\n")
out = ["""-- =====================================================================
-- 03-consultas.sql  |  As 17 consultas obrigatórias
-- Cada consulta traz a pergunta e, em comentário, o resultado obtido com os
-- dados de teste de sql/02-dados.sql (gerado por tools/gerar_resultados.py).
-- "Agora" = estado do banco: estadias sem data_hora_saida estão dentro.
""" + aviso + """-- =====================================================================
PRAGMA foreign_keys = ON;
"""]
for n, nivel, perg, rn, sql in Q:
    cur = con.execute(sql.rstrip(';'))
    cols = [d[0] for d in cur.description]
    rows = cur.fetchall()
    out.append(f"\n-- ---------------------------------------------------------------------\n"
               f"-- Consulta {n} [{nivel}] ({rn})\n-- {perg}\n"
               f"-- ---------------------------------------------------------------------\n{sql}\n\n-- Resultado:\n"
               + '\n'.join('--   ' + l for l in fmt(cols, rows)) + '\n')
open(os.path.join(ROOT, 'sql', '03-consultas.sql'), 'w', encoding='utf-8').write(''.join(out))
print('sql/03-consultas.sql gerado.')
