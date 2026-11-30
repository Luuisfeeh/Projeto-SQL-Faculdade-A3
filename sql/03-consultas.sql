-- =====================================================================
-- 03-consultas.sql  |  As 17 consultas obrigatórias
-- Cada consulta traz a pergunta e, em comentário, o resultado obtido com os
-- dados de teste de sql/02-dados.sql (gerado por tools/gerar_resultados.py).
-- "Agora" = estado do banco: estadias sem data_hora_saida estão dentro.
-- =====================================================================
PRAGMA foreign_keys = ON;

-- ---------------------------------------------------------------------
-- Consulta 1 [Básico] (RN06)
-- Quais veículos estão no estacionamento agora (entrada sem saída)? Placa e horário de entrada, do mais antigo ao mais recente.
-- ---------------------------------------------------------------------
SELECT placa, data_hora_entrada
FROM estadia
WHERE data_hora_saida IS NULL
ORDER BY data_hora_entrada ASC;

-- Resultado:
--   placa   | data_hora_entrada
--   --------+--------------------
--   TST1A03 | 2024-03-08 08:20:00
--   TST1A13 | 2024-03-08 12:00:00
--   TST1A14 | 2024-03-08 14:30:00
--   TST1A08 | 2024-03-08 16:00:00
--   (4 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 2 [Básico] (RN02)
-- Quais veículos cadastrados não têm cliente associado?
-- ---------------------------------------------------------------------
SELECT v.placa, ma.nome AS marca, mo.nome AS modelo
FROM veiculo v
JOIN modelo mo ON mo.cod_modelo = v.cod_modelo
JOIN marca  ma ON ma.cod_marca  = mo.cod_marca
WHERE v.cod_cliente IS NULL
ORDER BY v.placa;

-- Resultado:
--   placa   | marca      | modelo
--   --------+------------+--------------
--   TST1A09 | Jeep       | Commander
--   TST1A10 | Mitsubishi | Eclipse Cross
--   TST1A11 | BMW        | 320i
--   TST1A12 | Audi       | A3
--   TST1A13 | Fiat       | Mobi
--   TST1A14 | Ford       | Fiesta
--   TST1A15 | Hyundai    | HB20
--   (7 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 3 [Básico] (RN13)
-- Quais mensalidades ainda não foram pagas? Contrato, competência e vencimento.
-- ---------------------------------------------------------------------
SELECT cod_contrato, competencia, data_vencimento
FROM mensalidade
WHERE data_pagamento IS NULL
ORDER BY data_vencimento, cod_contrato;

-- Resultado:
--   cod_contrato | competencia | data_vencimento
--   -------------+-------------+----------------
--   2            | 2024-02     | 2024-02-10
--   1            | 2024-03     | 2024-03-10
--   (2 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 4 [Básico] (RN09)
-- Qual era a tarifa por hora vigente em 05/03/2024?
-- ---------------------------------------------------------------------
SELECT valor_hora, vigencia_inicio
FROM tarifa
WHERE vigencia_inicio <= '2024-03-05'
ORDER BY vigencia_inicio DESC
LIMIT 1;

-- Resultado:
--   valor_hora | vigencia_inicio
--   -----------+----------------
--   8.0        | 2023-01-01
--   (1 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 5 [Agregação] (RN06)
-- Quantas estadias começaram em cada dia?
-- ---------------------------------------------------------------------
SELECT date(data_hora_entrada) AS dia, COUNT(*) AS qtd_estadias
FROM estadia
GROUP BY date(data_hora_entrada)
ORDER BY dia;

-- Resultado:
--   dia        | qtd_estadias
--   -----------+-------------
--   2024-03-04 | 7
--   2024-03-05 | 5
--   2024-03-06 | 6
--   2024-03-07 | 5
--   2024-03-08 | 7
--   (5 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 6 [Agregação] (RN10)
-- Quanto foi recebido em cada forma de pagamento?
-- ---------------------------------------------------------------------
SELECT forma, COUNT(*) AS qtd_pagamentos, SUM(valor) AS total_recebido
FROM pagamento
GROUP BY forma
ORDER BY forma;

-- Resultado:
--   forma    | qtd_pagamentos | total_recebido
--   ---------+----------------+---------------
--   credito  | 5              | 130.0
--   debito   | 4              | 60.0
--   dinheiro | 6              | 134.0
--   pix      | 5              | 114.0
--   (4 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 7 [Agregação] (RN15)
-- Quantas ocorrências houve de cada tipo?
-- ---------------------------------------------------------------------
SELECT t.nome AS tipo, COUNT(*) AS qtd_ocorrencias
FROM ocorrencia o
JOIN tipo_ocorrencia t ON t.cod_tipo = o.cod_tipo
GROUP BY t.cod_tipo, t.nome
ORDER BY t.nome;

-- Resultado:
--   tipo                      | qtd_ocorrencias
--   --------------------------+----------------
--   Divergência de pagamento  | 1
--   Reclamação de cliente     | 1
--   Ticket extraviado         | 2
--   Veículo em local indevido | 1
--   (4 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 8 [Agregação] (RN06)
-- Qual a permanência média, em minutos, das estadias encerradas?
-- ---------------------------------------------------------------------
SELECT ROUND(AVG((CAST(strftime('%s', data_hora_saida)   AS INTEGER)
                - CAST(strftime('%s', data_hora_entrada) AS INTEGER)) / 60.0), 1)
       AS permanencia_media_min
FROM estadia
WHERE data_hora_saida IS NOT NULL;

-- Resultado:
--   permanencia_media_min
--   ---------------------
--   226.7
--   (1 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 9 [Junções] (RN01)
-- Para cada estadia, mostrar a placa, a marca e o modelo do veículo.
-- ---------------------------------------------------------------------
SELECT e.cod_estadia, e.placa, ma.nome AS marca, mo.nome AS modelo
FROM estadia e
JOIN veiculo v  ON v.placa      = e.placa
JOIN modelo  mo ON mo.cod_modelo = v.cod_modelo
JOIN marca   ma ON ma.cod_marca  = mo.cod_marca
ORDER BY e.cod_estadia;

-- Resultado:
--   cod_estadia | placa   | marca      | modelo
--   ------------+---------+------------+--------------
--   1           | TST1A01 | Volkswagen | Gol
--   2           | TST1A02 | Volkswagen | Saveiro
--   3           | TST1A04 | Chevrolet  | Montana
--   4           | TST1A09 | Jeep       | Commander
--   5           | TST1A10 | Mitsubishi | Eclipse Cross
--   6           | TST1A05 | Renault    | Kwid
--   7           | TST1A11 | BMW        | 320i
--   8           | TST1A03 | Fiat       | Strada
--   9           | TST1A06 | Toyota     | Yaris
--   10          | TST1A09 | Jeep       | Commander
--   11          | TST1A12 | Audi       | A3
--   12          | TST1A07 | Honda      | Civic
--   13          | TST1A01 | Volkswagen | Gol
--   14          | TST1A03 | Fiat       | Strada
--   15          | TST1A13 | Fiat       | Mobi
--   16          | TST1A04 | Chevrolet  | Montana
--   17          | TST1A14 | Ford       | Fiesta
--   18          | TST1A10 | Mitsubishi | Eclipse Cross
--   19          | TST1A02 | Volkswagen | Saveiro
--   20          | TST1A15 | Hyundai    | HB20
--   21          | TST1A05 | Renault    | Kwid
--   22          | TST1A06 | Toyota     | Yaris
--   23          | TST1A08 | Nissan     | March
--   24          | TST1A01 | Volkswagen | Gol
--   25          | TST1A11 | BMW        | 320i
--   26          | TST1A12 | Audi       | A3
--   27          | TST1A13 | Fiat       | Mobi
--   28          | TST1A14 | Ford       | Fiesta
--   29          | TST1A08 | Nissan     | March
--   30          | TST1A03 | Fiat       | Strada
--   (30 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 10 [Junções] (RN12)
-- Listar os contratos com o nome do cliente, a placa e o modelo do veículo.
-- ---------------------------------------------------------------------
SELECT c.cod_contrato, cl.nome AS cliente, c.placa, mo.nome AS modelo
FROM contrato c
JOIN cliente cl ON cl.cod_cliente = c.cod_cliente
JOIN veiculo v  ON v.placa        = c.placa
JOIN modelo  mo ON mo.cod_modelo  = v.cod_modelo
ORDER BY c.cod_contrato;

-- Resultado:
--   cod_contrato | cliente                 | placa   | modelo
--   -------------+-------------------------+---------+--------
--   1            | Ana Beatriz Souza       | TST1A01 | Gol
--   2            | Carlos Eduardo Ramos    | TST1A02 | Saveiro
--   3            | Fernanda Oliveira Costa | TST1A03 | Strada
--   (3 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 11 [Junções] (RN11)
-- Quantas estadias cada loja conveniada vinculou, incluindo as lojas sem nenhuma?
-- ---------------------------------------------------------------------
SELECT l.cod_loja, l.nome, COUNT(e.cod_estadia) AS qtd_estadias
FROM loja_conveniada l
LEFT JOIN estadia e ON e.cod_loja = l.cod_loja
GROUP BY l.cod_loja, l.nome
ORDER BY l.cod_loja;

-- Resultado:
--   cod_loja | nome                           | qtd_estadias
--   ---------+--------------------------------+-------------
--   1        | Padaria Pão Dourado (fictícia) | 4
--   2        | Farmácia Saúde Plus (fictícia) | 4
--   3        | Livraria Folha Viva (fictícia) | 0
--   (3 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 12 [Junções] (RN15)
-- Listar as ocorrências com data e hora, tipo, placa do veículo e nome do funcionário que registrou.
-- ---------------------------------------------------------------------
SELECT o.data_hora, t.nome AS tipo, e.placa, f.nome AS funcionario
FROM ocorrencia o
JOIN tipo_ocorrencia t ON t.cod_tipo        = o.cod_tipo
JOIN estadia e         ON e.cod_estadia     = o.cod_estadia
JOIN funcionario f     ON f.cod_funcionario = o.cod_funcionario
ORDER BY o.data_hora;

-- Resultado:
--   data_hora           | tipo                      | placa   | funcionario
--   --------------------+---------------------------+---------+----------------
--   2024-03-04 11:25:00 | Ticket extraviado         | TST1A04 | Marcos Teixeira
--   2024-03-05 15:40:00 | Divergência de pagamento  | TST1A12 | Juliana Prado
--   2024-03-06 12:30:00 | Reclamação de cliente     | TST1A04 | Roberto Lima
--   2024-03-07 15:00:00 | Veículo em local indevido | TST1A06 | Roberto Lima
--   2024-03-08 16:30:00 | Ticket extraviado         | TST1A08 | Marcos Teixeira
--   (5 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 13 [Avançado] (RN03, RN04)
-- Quantas vagas estão livres agora?
-- ---------------------------------------------------------------------
SELECT p.capacidade_maxima,
       (SELECT COUNT(*) FROM estadia WHERE data_hora_saida IS NULL) AS veiculos_dentro,
       p.capacidade_maxima
         - (SELECT COUNT(*) FROM estadia WHERE data_hora_saida IS NULL) AS vagas_livres
FROM estacionamento p;

-- Resultado:
--   capacidade_maxima | veiculos_dentro | vagas_livres
--   ------------------+-----------------+-------------
--   80                | 4               | 76
--   (1 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 14 [Avançado] (RN08, RN09)
-- Qual o valor devido em cada estadia rotativa encerrada, pela tarifa vigente na data da entrada, com fração contando como hora cheia?
-- ---------------------------------------------------------------------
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
ORDER BY r.cod_estadia;

-- Resultado:
--   cod_estadia | placa   | data_hora_entrada   | valor_hora | horas | valor_devido
--   ------------+---------+---------------------+------------+-------+-------------
--   3           | TST1A04 | 2024-03-04 09:00:00 | 8.0        | 3     | 24.0
--   4           | TST1A09 | 2024-03-04 09:15:00 | 8.0        | 1     | 8.0
--   5           | TST1A10 | 2024-03-04 10:10:00 | 8.0        | 3     | 24.0
--   6           | TST1A05 | 2024-03-04 14:00:00 | 8.0        | 1     | 8.0
--   7           | TST1A11 | 2024-03-04 15:20:00 | 8.0        | 4     | 32.0
--   9           | TST1A06 | 2024-03-05 08:40:00 | 8.0        | 2     | 16.0
--   10          | TST1A09 | 2024-03-05 11:00:00 | 8.0        | 1     | 8.0
--   11          | TST1A12 | 2024-03-05 12:30:00 | 8.0        | 4     | 32.0
--   12          | TST1A07 | 2024-03-05 17:00:00 | 8.0        | 2     | 16.0
--   15          | TST1A13 | 2024-03-06 09:00:00 | 10.0       | 2     | 20.0
--   16          | TST1A04 | 2024-03-06 10:00:00 | 10.0       | 3     | 30.0
--   17          | TST1A14 | 2024-03-06 11:30:00 | 10.0       | 1     | 10.0
--   18          | TST1A10 | 2024-03-06 13:00:00 | 10.0       | 4     | 40.0
--   19          | TST1A02 | 2024-03-07 08:45:00 | 10.0       | 4     | 40.0
--   20          | TST1A15 | 2024-03-07 09:30:00 | 10.0       | 2     | 20.0
--   21          | TST1A05 | 2024-03-07 10:00:00 | 10.0       | 1     | 10.0
--   22          | TST1A06 | 2024-03-07 14:00:00 | 10.0       | 4     | 40.0
--   23          | TST1A08 | 2024-03-07 15:10:00 | 10.0       | 3     | 30.0
--   25          | TST1A11 | 2024-03-08 09:20:00 | 10.0       | 2     | 20.0
--   26          | TST1A12 | 2024-03-08 10:05:00 | 10.0       | 1     | 10.0
--   (20 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 15 [Avançado] (RN07)
-- Classificar cada estadia como rotativa ou de mensalista (veículo com contrato vigente na data da entrada).
-- ---------------------------------------------------------------------
SELECT e.cod_estadia, e.placa, e.data_hora_entrada,
       CASE WHEN EXISTS (SELECT 1 FROM contrato c
                         WHERE c.placa = e.placa
                           AND date(e.data_hora_entrada) BETWEEN c.data_inicio AND c.data_fim)
            THEN 'mensalista' ELSE 'rotativa' END AS tipo_estadia
FROM estadia e
ORDER BY e.cod_estadia;

-- Resultado:
--   cod_estadia | placa   | data_hora_entrada   | tipo_estadia
--   ------------+---------+---------------------+-------------
--   1           | TST1A01 | 2024-03-04 08:05:00 | mensalista
--   2           | TST1A02 | 2024-03-04 08:30:00 | mensalista
--   3           | TST1A04 | 2024-03-04 09:00:00 | rotativa
--   4           | TST1A09 | 2024-03-04 09:15:00 | rotativa
--   5           | TST1A10 | 2024-03-04 10:10:00 | rotativa
--   6           | TST1A05 | 2024-03-04 14:00:00 | rotativa
--   7           | TST1A11 | 2024-03-04 15:20:00 | rotativa
--   8           | TST1A03 | 2024-03-05 07:50:00 | mensalista
--   9           | TST1A06 | 2024-03-05 08:40:00 | rotativa
--   10          | TST1A09 | 2024-03-05 11:00:00 | rotativa
--   11          | TST1A12 | 2024-03-05 12:30:00 | rotativa
--   12          | TST1A07 | 2024-03-05 17:00:00 | rotativa
--   13          | TST1A01 | 2024-03-06 08:00:00 | mensalista
--   14          | TST1A03 | 2024-03-06 08:10:00 | mensalista
--   15          | TST1A13 | 2024-03-06 09:00:00 | rotativa
--   16          | TST1A04 | 2024-03-06 10:00:00 | rotativa
--   17          | TST1A14 | 2024-03-06 11:30:00 | rotativa
--   18          | TST1A10 | 2024-03-06 13:00:00 | rotativa
--   19          | TST1A02 | 2024-03-07 08:45:00 | rotativa
--   20          | TST1A15 | 2024-03-07 09:30:00 | rotativa
--   21          | TST1A05 | 2024-03-07 10:00:00 | rotativa
--   22          | TST1A06 | 2024-03-07 14:00:00 | rotativa
--   23          | TST1A08 | 2024-03-07 15:10:00 | rotativa
--   24          | TST1A01 | 2024-03-08 08:00:00 | mensalista
--   25          | TST1A11 | 2024-03-08 09:20:00 | rotativa
--   26          | TST1A12 | 2024-03-08 10:05:00 | rotativa
--   27          | TST1A13 | 2024-03-08 12:00:00 | rotativa
--   28          | TST1A14 | 2024-03-08 14:30:00 | rotativa
--   29          | TST1A08 | 2024-03-08 16:00:00 | rotativa
--   30          | TST1A03 | 2024-03-08 08:20:00 | mensalista
--   (30 linha(s))

-- ---------------------------------------------------------------------
-- Consulta 16 [Avançado] (RN05)
-- Auditoria: quais placas têm mais de uma estadia em aberto? (deve retornar vazio)
-- ---------------------------------------------------------------------
SELECT placa, COUNT(*) AS estadias_em_aberto
FROM estadia
WHERE data_hora_saida IS NULL
GROUP BY placa
HAVING COUNT(*) > 1;

-- Resultado:
--   (nenhuma linha — resultado vazio)

-- ---------------------------------------------------------------------
-- Consulta 17 [Avançado] (RN14)
-- Auditoria: quais contratos do mesmo veículo têm períodos sobrepostos? (deve retornar vazio)
-- ---------------------------------------------------------------------
SELECT a.placa, a.cod_contrato AS contrato_a, b.cod_contrato AS contrato_b
FROM contrato a
JOIN contrato b
  ON b.placa = a.placa
 AND b.cod_contrato > a.cod_contrato
 AND a.data_inicio <= b.data_fim
 AND b.data_inicio <= a.data_fim;

-- Resultado:
--   (nenhuma linha — resultado vazio)
