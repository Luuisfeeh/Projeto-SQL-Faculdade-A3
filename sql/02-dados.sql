-- =====================================================================
-- 02-dados.sql  |  Dados de teste (TODOS FICTÍCIOS)
-- Executar depois de 01-schema.sql, com PRAGMA foreign_keys = ON.
-- Placas 'TST...', CPFs/CNPJs sequenciais e nomes são inventados.
-- =====================================================================
PRAGMA foreign_keys = ON;

INSERT INTO estacionamento (cod_estacionamento, nome, logradouro, numero, bairro, cidade, uf, cep, capacidade_maxima) VALUES
    (1, 'Estacionamento Central (fictício)', 'Rua das Acácias', '100', 'Centro', 'São Paulo', 'SP', '01000000', 80);

INSERT INTO funcionario (cod_funcionario, nome, cargo, matricula, ativo) VALUES
    (1, 'Marcos Teixeira', 'Atendente', 'F001', 1),
    (2, 'Juliana Prado', 'Atendente', 'F002', 1),
    (3, 'Roberto Lima', 'Supervisor', 'F003', 1);

INSERT INTO cliente (cod_cliente, nome, cpf, email) VALUES
    (1, 'Ana Beatriz Souza', '00000000101', 'ana.souza@exemplo.com'),
    (2, 'Carlos Eduardo Ramos', '00000000202', 'carlos.ramos@exemplo.com'),
    (3, 'Fernanda Oliveira Costa', '00000000303', 'fernanda.costa@exemplo.com'),
    (4, 'Paulo Henrique Alves', '00000000404', NULL),
    (5, 'Mariana Duarte', '00000000505', 'mariana.duarte@exemplo.com');

INSERT INTO telefone_cliente (cod_cliente, telefone) VALUES
    (1, '11900000001'),
    (1, '1130000001'),
    (2, '11900000002'),
    (3, '11900000003'),
    (4, '11900000004'),
    (5, '11900000005'),
    (5, '1130000005');

INSERT INTO veiculo (placa, cod_modelo, cod_cliente) VALUES
    ('TST1A01', 1, 1),
    ('TST1A02', 6, 2),
    ('TST1A03', 13, 3),
    ('TST1A04', 20, 4),
    ('TST1A05', 27, 5),
    ('TST1A06', 34, 1),
    ('TST1A07', 41, 2),
    ('TST1A08', 48, 4),
    ('TST1A09', 55, NULL),
    ('TST1A10', 62, NULL),
    ('TST1A11', 69, NULL),
    ('TST1A12', 75, NULL),
    ('TST1A13', 8, NULL),
    ('TST1A14', 23, NULL),
    ('TST1A15', 44, NULL);

INSERT INTO tarifa (cod_tarifa, valor_hora, vigencia_inicio) VALUES
    (1, 8.0, '2023-01-01'),
    (2, 10.0, '2024-03-06');

INSERT INTO loja_conveniada (cod_loja, nome, cnpj) VALUES
    (1, 'Padaria Pão Dourado (fictícia)', '00000000000101'),
    (2, 'Farmácia Saúde Plus (fictícia)', '00000000000202'),
    (3, 'Livraria Folha Viva (fictícia)', '00000000000303');

INSERT INTO contrato (cod_contrato, cod_cliente, placa, data_inicio, data_fim, valor_mensal) VALUES
    (1, 1, 'TST1A01', '2024-01-01', '2026-12-31', 350.0),
    (2, 2, 'TST1A02', '2024-01-01', '2024-03-05', 320.0),
    (3, 3, 'TST1A03', '2024-02-01', '2027-01-31', 300.0);

INSERT INTO mensalidade (cod_contrato, competencia, data_vencimento, data_pagamento) VALUES
    (1, '2024-02', '2024-02-10', '2024-02-08'),
    (1, '2024-03', '2024-03-10', NULL),
    (2, '2024-01', '2024-01-10', '2024-01-09'),
    (2, '2024-02', '2024-02-10', NULL),
    (3, '2024-02', '2024-02-10', '2024-02-10'),
    (3, '2024-03', '2024-03-10', '2024-03-04');

INSERT INTO estadia (cod_estadia, placa, cod_funcionario, cod_loja, data_hora_entrada, data_hora_saida) VALUES
    (1, 'TST1A01', 1, NULL, '2024-03-04 08:05:00', '2024-03-04 17:40:00'),
    (2, 'TST1A02', 2, NULL, '2024-03-04 08:30:00', '2024-03-04 18:00:00'),
    (3, 'TST1A04', 3, 1, '2024-03-04 09:00:00', '2024-03-04 11:30:00'),
    (4, 'TST1A09', 1, NULL, '2024-03-04 09:15:00', '2024-03-04 10:00:00'),
    (5, 'TST1A10', 2, 2, '2024-03-04 10:10:00', '2024-03-04 13:10:00'),
    (6, 'TST1A05', 3, NULL, '2024-03-04 14:00:00', '2024-03-04 14:50:00'),
    (7, 'TST1A11', 1, 1, '2024-03-04 15:20:00', '2024-03-04 19:05:00'),
    (8, 'TST1A03', 2, NULL, '2024-03-05 07:50:00', '2024-03-05 16:30:00'),
    (9, 'TST1A06', 3, NULL, '2024-03-05 08:40:00', '2024-03-05 10:10:00'),
    (10, 'TST1A09', 1, 2, '2024-03-05 11:00:00', '2024-03-05 12:00:00'),
    (11, 'TST1A12', 2, NULL, '2024-03-05 12:30:00', '2024-03-05 15:45:00'),
    (12, 'TST1A07', 3, NULL, '2024-03-05 17:00:00', '2024-03-05 18:20:00'),
    (13, 'TST1A01', 1, NULL, '2024-03-06 08:00:00', '2024-03-06 18:10:00'),
    (14, 'TST1A03', 2, NULL, '2024-03-06 08:10:00', '2024-03-06 17:50:00'),
    (15, 'TST1A13', 3, 1, '2024-03-06 09:00:00', '2024-03-06 10:30:00'),
    (16, 'TST1A04', 1, 2, '2024-03-06 10:00:00', '2024-03-06 12:45:00'),
    (17, 'TST1A14', 2, NULL, '2024-03-06 11:30:00', '2024-03-06 12:10:00'),
    (18, 'TST1A10', 3, NULL, '2024-03-06 13:00:00', '2024-03-06 17:00:00'),
    (19, 'TST1A02', 1, 1, '2024-03-07 08:45:00', '2024-03-07 12:15:00'),
    (20, 'TST1A15', 2, NULL, '2024-03-07 09:30:00', '2024-03-07 11:00:00'),
    (21, 'TST1A05', 3, NULL, '2024-03-07 10:00:00', '2024-03-07 10:25:00'),
    (22, 'TST1A06', 1, 2, '2024-03-07 14:00:00', '2024-03-07 18:00:00'),
    (23, 'TST1A08', 2, NULL, '2024-03-07 15:10:00', '2024-03-07 17:50:00'),
    (24, 'TST1A01', 3, NULL, '2024-03-08 08:00:00', '2024-03-08 17:30:00'),
    (25, 'TST1A11', 1, NULL, '2024-03-08 09:20:00', '2024-03-08 10:40:00'),
    (26, 'TST1A12', 2, NULL, '2024-03-08 10:05:00', '2024-03-08 11:00:00'),
    (27, 'TST1A13', 3, NULL, '2024-03-08 12:00:00', NULL),
    (28, 'TST1A14', 1, NULL, '2024-03-08 14:30:00', NULL),
    (29, 'TST1A08', 2, NULL, '2024-03-08 16:00:00', NULL),
    (30, 'TST1A03', 3, NULL, '2024-03-08 08:20:00', NULL);

INSERT INTO pagamento (cod_estadia, cod_funcionario, forma, valor, data_hora_pagamento) VALUES
    (3, 3, 'dinheiro', 24.0, '2024-03-04 11:32:00'),
    (4, 1, 'pix', 8.0, '2024-03-04 10:02:00'),
    (5, 2, 'debito', 24.0, '2024-03-04 13:12:00'),
    (6, 3, 'credito', 8.0, '2024-03-04 14:52:00'),
    (7, 2, 'dinheiro', 32.0, '2024-03-04 19:07:00'),
    (9, 3, 'pix', 16.0, '2024-03-05 10:12:00'),
    (10, 1, 'dinheiro', 8.0, '2024-03-05 12:02:00'),
    (11, 2, 'credito', 32.0, '2024-03-05 15:47:00'),
    (12, 1, 'debito', 16.0, '2024-03-05 18:22:00'),
    (15, 3, 'pix', 20.0, '2024-03-06 10:32:00'),
    (16, 1, 'dinheiro', 30.0, '2024-03-06 12:47:00'),
    (17, 2, 'debito', 10.0, '2024-03-06 12:12:00'),
    (18, 3, 'credito', 40.0, '2024-03-06 17:02:00'),
    (19, 1, 'pix', 40.0, '2024-03-07 12:17:00'),
    (20, 2, 'dinheiro', 20.0, '2024-03-07 11:02:00'),
    (21, 3, 'debito', 10.0, '2024-03-07 10:27:00'),
    (22, 2, 'credito', 40.0, '2024-03-07 18:02:00'),
    (23, 2, 'pix', 30.0, '2024-03-07 17:52:00'),
    (25, 1, 'dinheiro', 20.0, '2024-03-08 10:42:00'),
    (26, 2, 'credito', 10.0, '2024-03-08 11:02:00');

INSERT INTO tipo_ocorrencia (cod_tipo, nome) VALUES
    (1, 'Ticket extraviado'),
    (2, 'Divergência de pagamento'),
    (3, 'Reclamação de cliente'),
    (4, 'Veículo em local indevido');

INSERT INTO ocorrencia (cod_ocorrencia, data_hora, cod_tipo, descricao, cod_estadia, cod_funcionario) VALUES
    (1, '2024-03-04 11:25:00', 1, 'Motorista informou perda do ticket; placa conferida na entrada.', 3, 1),
    (2, '2024-03-05 15:40:00', 2, 'Cliente questionou o valor cobrado; conferido o horário de entrada.', 11, 2),
    (3, '2024-03-06 12:30:00', 3, 'Reclamação sobre a demora na liberação da cancela de saída.', 16, 3),
    (4, '2024-03-07 15:00:00', 4, 'Veículo estacionado fora da área demarcada; motorista avisado.', 22, 3),
    (5, '2024-03-08 16:30:00', 1, 'Ticket não localizado; veículo identificado pela placa.', 29, 1);
