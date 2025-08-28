CREATE DATABASE bdTransito
GO

USE bdTransito


CREATE TABLE tbMotorista(
	idMotorista int PRIMARY KEY IDENTITY(1,1)
	,nomeMotorista VARCHAR (50)
	,dataNascimentoMotorista DATE
	,cpfMotorista VARCHAR (14) UNIQUE
	,cnhMotorista VARCHAR (11) UNIQUE
	,pontuacaoAcumulada INT
);

CREATE TABLE tbVeiculo(
	idVeiculo int PRIMARY KEY IDENTITY(1,1)
	,modeloVeiculo VARCHAR (50)
	,placaVeiculo VARCHAR (10) UNIQUE
	,renavamVeiculo VARCHAR (20) UNIQUE
	,anoVeiculo DATE
	,idMotorista INT FOREIGN KEY (idMotorista) REFERENCES tbMotorista (idMotorista)
);

CREATE TABLE tbMulta(
	idMulta int PRIMARY KEY IDENTITY(1,1)
	,dataMulta DATE
	,horaMulta TIME
	,pontosMulta INT
	,idVeiculo INT FOREIGN KEY (idVeiculo) REFERENCES tbVeiculo (idVeiculo)
);



INSERT INTO tbMotorista (nomeMotorista, dataNascimentoMotorista, cpfMotorista, cnhMotorista, pontuacaoAcumulada) VALUES
('João Silva', '1985-03-12', '123.456.789-00', '98765432100', 5),
('Maria Oliveira', '1990-07-25', '234.567.890-11', '87654321011', 0),
('Carlos Souza', '1978-11-02', '345.678.901-22', '76543210922', 12),
('Ana Santos', '2000-01-15', '456.789.012-33', '65432109833', 3),
('Pedro Almeida', '1995-09-10', '567.890.123-44', '54321098744', 8),
('Amanda Costa', '1988-05-20', '678.901.234-55', '43210987655', 2),
('Rafael Lima', '1992-12-30', '789.012.345-66', '32109876566', 6),
('Fernanda Rocha', '1983-08-18', '890.123.456-77', '21098765477', 1),
('Bruno Martins', '1998-11-05', '901.234.567-88', '10987654388', 4),
('Camila Ferreira', '2001-04-22', '012.345.678-99', '09876543299', 0);


INSERT INTO tbVeiculo (modeloVeiculo, placaVeiculo, renavamVeiculo, anoVeiculo, idMotorista) VALUES
('Honda Civic', 'ABC-1234', 'REN123456789', '2018-01-01', 1),
('Toyota Corolla', 'XYZ-5678', 'REN987654321', '2020-01-01', 2),
('Ford Fiesta', 'LMN-2468', 'REN246813579', '2015-01-01', 3),
('Chevrolet Onix', 'QWE-1357', 'REN135792468', '2019-01-01', 4),
('Fiat Argo', 'RTY-2469', 'REN246897531', '2021-01-01', 5),
('Volkswagen Gol', 'UIO-3579', 'REN357951462', '2017-01-01', 6),
('Renault Kwid', 'PAS-4680', 'REN468025791', '2022-01-01', 7),
('Hyundai HB20', 'DFG-5791', 'REN579146803', '2016-01-01', 8),
('Peugeot 208', 'JKL-6802', 'REN680213579', '2014-01-01', 9),
('Nissan March', 'ZXC-7913', 'REN791324680', '2013-01-01', 10);


INSERT INTO tbMulta (dataMulta, horaMulta, pontosMulta, idVeiculo) VALUES
('2025-08-01', '14:30:00', 4, 1),
('2025-08-02', '09:15:00', 7, 2),
('2025-08-03', '22:45:00', 5, 3),
('2025-08-04', '18:20:00', 3, 4),
('2025-08-05', '11:05:00', 6, 5),
('2025-08-06', '08:40:00', 2, 6),
('2025-08-07', '21:10:00', 5, 7),
('2025-08-08', '16:55:00', 4, 8),
('2025-08-09', '10:25:00', 8, 9),
('2025-08-10', '23:50:00', 9, 10);



--Criar 3 procedures para inserir  motoristas, Inserir veículos e Inserir multas.  Regras:

--Não será possível inserir um motorista duplicado
CREATE PROCEDURE spInserirMotorista
	@nomeMotorista VARCHAR(50),
	@dataNascimentoMotorista DATE,
	@cpfMotorista VARCHAR(14),
	@cnhMotorista VARCHAR(11),
	@pontuacaoAcumulada INT
AS 
BEGIN
	DECLARE @idMotorista INT
		IF EXISTS (SELECT cpfMotorista FROM tbMotorista WHERE cpfMotorista LIKE @cpfMotorista)
		BEGIN 
			PRINT ('Não é possivel cadastrar motorista CPF ' +  @cpfMotorista + ' Já cadastrado! ')
			END
			ELSE
			BEGIN
				INSERT tbMotorista(nomeMotorista, dataNascimentoMotorista, cpfMotorista, cnhMotorista, pontuacaoAcumulada ) VALUES
					(@nomeMotorista, @dataNascimentoMotorista, @cpfMotorista, @cnhMotorista, @pontuacaoAcumulada)
				SET @idMotorista = (SELECT MAX(idMotorista) FROM tbMotorista)
				PRINT('Motorista ' + @nomeMotorista + ' foi cadastrado com sucesso, com o código ' + CONVERT(VARCHAR(5), @idMotorista))
			END
		END;


SELECT * FROM tbMotorista
EXEC spInserirMotorista 'Esther Nascimento', '06/10/1998', '00989876765', '11122233343', 12323




--Não será possível inserir um veículo para um motorista que não existe 
CREATE PROCEDURE spInserirVeiculo
	@modeloVeiculo VARCHAR(50),
	@placaVeiculo VARCHAR (10),
	@renavamVeiculo VARCHAR (20),
	@anoVeiculo DATE,
	@cpfMotorista VARCHAR(14)
AS 
BEGIN
	DECLARE @idVeiculo INT
	DECLARE @idMotorista INT

	IF EXISTS (SELECT idMotorista FROM tbMotorista WHERE cpfMotorista = @cpfMotorista)
	BEGIN
		SET @idMotorista = (SELECT idMotorista FROM tbMotorista WHERE cpfMotorista = @cpfMotorista)

		INSERT tbVeiculo(modeloVeiculo, placaVeiculo, renavamVeiculo, anoVeiculo, idMotorista ) VALUES
			(@modeloVeiculo, @placaVeiculo, @renavamVeiculo, @anoVeiculo, @idMotorista)

		SET @idVeiculo = (SELECT MAX(idVeiculo) FROM tbVeiculo)

		PRINT('Veículo ' + @modeloVeiculo + ' foi cadastrado com sucesso, com o código ' + CONVERT(VARCHAR(5), @idVeiculo))
	END
	ELSE
	BEGIN 
		PRINT ('Não é possivel cadastrar veículo. CPF ' +  @cpfMotorista + ' não existe! ')
	END
END;

EXEC spInserirVeiculo 'Fiat Uno', 'BBB-0002', 'REN999888777', '2021-01-01', '00989876765';
SELECT * FROM tbVeiculo;
SELECT * FROM tbMotorista;


--Não será possível inserir uma multa para um veículo não cadastrado. 
CREATE PROCEDURE spInserirMulta
	@dataMulta DATE,
	@horaMulta TIME,
	@pontosMulta INT,
	@placaVeiculo VARCHAR(10)
AS
BEGIN
	DECLARE @idMulta INT
	DECLARE @idVeiculo INT

	IF EXISTS (SELECT idVeiculo FROM tbVeiculo WHERE placaVeiculo = @placaVeiculo)
	BEGIN
		SET @idVeiculo = (SELECT idVeiculo FROM tbVeiculo WHERE placaVeiculo = @placaVeiculo)

		INSERT tbMulta(dataMulta, horaMulta, pontosMulta, idVeiculo) VALUES
			(@dataMulta, @horaMulta, @pontosMulta, @idVeiculo)

		SET @idMulta = (SELECT MAX(idMulta) FROM tbMulta)

		PRINT('Multa cadastrada para o veículo de placa ' + @placaVeiculo + ', código ' + CONVERT(VARCHAR(5), @idMulta))
	END
	ELSE
	BEGIN
		PRINT('Não é possível cadastrar multa. Placa ' + @placaVeiculo + ' não existe!')
	END
END;


EXEC spInserirMulta '2025-08-26', '15:10:00', 3, 'ZZZ-9999';
EXEC spInserirMulta '2025-09-29', '15:10:00', 1, 'ABC-1234';
SELECT * FROM tbMulta;
SELECT * FROM tbVeiculo;


--Crie uma Procedure que receba a placa do veículo e retorne todas as multas associadas a ele , exibindo a data, hora e os pontos de cada multa. 
CREATE PROCEDURE spMultasPorPlaca
	@placaVeiculo VARCHAR(10)
AS
BEGIN
	IF EXISTS (SELECT placaVeiculo FROM tbVeiculo WHERE placaVeiculo = @placaVeiculo)
	BEGIN
		SELECT tbMulta.dataMulta, tbMulta.horaMulta, tbMulta.pontosMulta
		FROM tbMulta
		INNER JOIN tbVeiculo ON tbMulta.idVeiculo = tbVeiculo.idVeiculo
		WHERE tbVeiculo.placaVeiculo = @placaVeiculo
	END
	ELSE
	BEGIN
		PRINT ('Nenhum veículo encontrado com a placa ' + @placaVeiculo)
	END
END;

EXEC spMultasPorPlaca 'ZZZ-9999';
EXEC spMultasPorPlaca 'JKL-6802';
SELECT * FROM tbMulta;


--Crie uma Procedure que retorne todos os motoristas cuja pontuação seja maior ou igual a 20 pontos. Exiba o nome do motorista e a sua pontuação.
CREATE PROCEDURE spMotoristasSuspensos
AS
BEGIN
	SELECT nomeMotorista, pontuacaoAcumulada
	FROM tbMotorista
	WHERE pontuacaoAcumulada >= 20
END;

EXEC spMotoristasSuspensos;


--Crie uma procedure para alterar o exercícios 1. Após realizar o inserte de cada registro exiba todos os usuários cadastrados , veículos e multas de maneira decrescente. 
ALTER PROCEDURE spInserirMotorista
	@nomeMotorista VARCHAR(50),
	@dataNascimentoMotorista DATE,
	@cpfMotorista VARCHAR(14),
	@cnhMotorista VARCHAR(11),
	@pontuacaoAcumulada INT
AS 
BEGIN
	DECLARE @idMotorista INT
	IF EXISTS (SELECT cpfMotorista FROM tbMotorista WHERE cpfMotorista = @cpfMotorista)
	BEGIN 
		PRINT ('Não é possivel cadastrar motorista CPF ' +  @cpfMotorista + ' já cadastrado! ')
	END
	ELSE
	BEGIN
		INSERT tbMotorista(nomeMotorista, dataNascimentoMotorista, cpfMotorista, cnhMotorista, pontuacaoAcumulada ) VALUES
			(@nomeMotorista, @dataNascimentoMotorista, @cpfMotorista, @cnhMotorista, @pontuacaoAcumulada)

		SET @idMotorista = (SELECT MAX(idMotorista) FROM tbMotorista)

		PRINT('Motorista ' + @nomeMotorista + ' foi cadastrado, com o código ' + CONVERT(VARCHAR(5), @idMotorista))

		SELECT * FROM tbMotorista ORDER BY idMotorista DESC
	END
END;

EXEC spInserirMotorista 'Carlos Pereira', '1999-04-20', '22233344455', '55566677788', 30;

