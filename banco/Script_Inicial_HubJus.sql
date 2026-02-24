-- ==========================================
-- EXTENSÃO UUID
-- ==========================================
CREATE EXTENSION IF NOT EXISTS pgcrypto;


-- ==========================================
-- LIMPEZA
-- ==========================================
DROP TABLE IF EXISTS processo CASCADE;
DROP TABLE IF EXISTS cliente CASCADE;
DROP TABLE IF EXISTS usuario CASCADE;
DROP TABLE IF EXISTS tipo_acao CASCADE;
DROP TABLE IF EXISTS area CASCADE;
DROP TABLE IF EXISTS escritorio CASCADE;


-- ==========================================
-- FUNÇÃO PADRÃO DE AUDITORIA
-- ==========================================
CREATE OR REPLACE FUNCTION fn_set_data_modificacao()
RETURNS TRIGGER AS $$
BEGIN
    NEW.data_modificacao = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;



-- ==========================================
-- TABELA ESCRITORIO
-- ==========================================
CREATE TABLE escritorio (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nome VARCHAR(150) NOT NULL,
    cnpj VARCHAR(20),
    telefone VARCHAR(20),
    email VARCHAR(150),
    ativo BOOLEAN DEFAULT TRUE,

    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_modificacao TIMESTAMP,
    usuario_criacao UUID,
    usuario_modificacao UUID
);

CREATE TRIGGER trg_escritorio_modificacao
BEFORE UPDATE ON escritorio
FOR EACH ROW
EXECUTE FUNCTION fn_set_data_modificacao();



-- ==========================================
-- TABELA USUARIO
-- ==========================================
CREATE TABLE usuario (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    escritorio_id UUID NOT NULL REFERENCES escritorio(id) ON DELETE CASCADE,
    nome VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL,
    senha VARCHAR(255) NOT NULL,
    perfil VARCHAR(50) NOT NULL DEFAULT 'ADVOGADO',
    ativo BOOLEAN DEFAULT TRUE,

    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_modificacao TIMESTAMP,
    usuario_criacao UUID,
    usuario_modificacao UUID,

    UNIQUE (escritorio_id, email)
);

CREATE TRIGGER trg_usuario_modificacao
BEFORE UPDATE ON usuario
FOR EACH ROW
EXECUTE FUNCTION fn_set_data_modificacao();



-- ==========================================
-- TABELA AREA (GLOBAL)
-- ==========================================
CREATE TABLE area (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nome VARCHAR(100) UNIQUE NOT NULL,

    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_modificacao TIMESTAMP,
    usuario_criacao UUID NOT NULL,
    usuario_modificacao UUID
);

CREATE TRIGGER trg_area_modificacao
BEFORE UPDATE ON area
FOR EACH ROW
EXECUTE FUNCTION fn_set_data_modificacao();



-- ==========================================
-- TABELA TIPO_ACAO (GLOBAL)
-- ==========================================
CREATE TABLE tipo_acao (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    area_id UUID NOT NULL REFERENCES area(id) ON DELETE CASCADE,
    nome VARCHAR(200) NOT NULL,

    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_modificacao TIMESTAMP,
    usuario_criacao UUID NOT NULL,
    usuario_modificacao UUID,

    UNIQUE (area_id, nome)
);

CREATE TRIGGER trg_tipo_acao_modificacao
BEFORE UPDATE ON tipo_acao
FOR EACH ROW
EXECUTE FUNCTION fn_set_data_modificacao();



-- ==========================================
-- TABELA CLIENTE
-- ==========================================
CREATE TABLE cliente (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    escritorio_id UUID NOT NULL REFERENCES escritorio(id) ON DELETE CASCADE,
    nome VARCHAR(150) NOT NULL,
    cpf VARCHAR(20),
    telefone VARCHAR(20),
    email VARCHAR(150),

    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_modificacao TIMESTAMP,
    usuario_criacao UUID,
    usuario_modificacao UUID
);

CREATE TRIGGER trg_cliente_modificacao
BEFORE UPDATE ON cliente
FOR EACH ROW
EXECUTE FUNCTION fn_set_data_modificacao();



-- ==========================================
-- TABELA PROCESSO
-- ==========================================
CREATE TABLE processo (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    escritorio_id UUID NOT NULL REFERENCES escritorio(id) ON DELETE CASCADE,
    cliente_id UUID NOT NULL REFERENCES cliente(id),
    tipo_acao_id UUID NOT NULL REFERENCES tipo_acao(id),
    numero_processo VARCHAR(50),
    status VARCHAR(50) DEFAULT 'EM ANDAMENTO',
    valor_causa NUMERIC(15,2),

    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_modificacao TIMESTAMP,
    usuario_criacao UUID,
    usuario_modificacao UUID
);

CREATE TRIGGER trg_processo_modificacao
BEFORE UPDATE ON processo
FOR EACH ROW
EXECUTE FUNCTION fn_set_data_modificacao();

DO $$
DECLARE
    v_escritorio_id UUID;
    v_admin_id UUID;
BEGIN

    -- Criar escritório
    INSERT INTO escritorio (nome, cnpj, telefone, email)
    VALUES ('COSTA DE MEIRA ALMEIDA ADVOCACIA',
            '58.050.734/0001-65',
            '(71) 99901-2606',
            'anderson002@gmail.com')
    RETURNING id INTO v_escritorio_id;

    -- Criar admin
    INSERT INTO usuario (escritorio_id, nome, email, senha, perfil)
    VALUES (v_escritorio_id,
            'Administrador',
            'anderson002@gmail.com',
            '123456',
            'ADMIN')
    RETURNING id INTO v_admin_id;


    -- ===============================
    -- INSERT AREA
    -- ===============================
    INSERT INTO area (nome, usuario_criacao) VALUES
    ('Previdenciário', v_admin_id),
    ('Trabalhista', v_admin_id),
    ('Cível', v_admin_id),
    ('Criminal', v_admin_id),
    ('Tributário', v_admin_id),
    ('Empresarial', v_admin_id),
    ('Família', v_admin_id),
    ('Consumidor', v_admin_id);


    -- ===============================
    -- INSERT TIPO_ACAO
    -- ===============================

    -- PREVIDENCIÁRIO
    INSERT INTO tipo_acao (area_id, nome, usuario_criacao)
    SELECT id, nome_acao, v_admin_id
    FROM area,
    (VALUES
        ('Aposentadoria por Idade'),
        ('Aposentadoria por Tempo de Contribuição'),
        ('Aposentadoria por Invalidez'),
        ('Auxílio Doença'),
        ('BPC/LOAS'),
        ('Pensão por Morte'),
        ('Revisão de Benefício')
    ) AS a(nome_acao)
    WHERE area.nome = 'Previdenciário';


    -- TRABALHISTA
    INSERT INTO tipo_acao (area_id, nome, usuario_criacao)
    SELECT id, nome_acao, v_admin_id
    FROM area,
    (VALUES
        ('Reclamação Trabalhista'),
        ('Horas Extras'),
        ('Rescisão Indireta'),
        ('Assédio Moral'),
        ('Acidente de Trabalho')
    ) AS a(nome_acao)
    WHERE area.nome = 'Trabalhista';
	
	-- CÍVEL
	INSERT INTO tipo_acao (area_id, nome, usuario_criacao)
    SELECT id, nome_acao, v_admin_id
    FROM area,
    (VALUES
		('Indenização por Danos Morais'),
		('Cobrança') ,
		('Execução de Título') ,
		('Responsabilidade Civil') ,
		('Contrato')
	) AS a(nome_acao)
	WHERE area.nome = 'Cível';
	
	-- CRIMINAL
	INSERT INTO tipo_acao (area_id, nome, usuario_criacao)
	SELECT id, nome_acao, v_admin_id
	FROM area, 
	(VALUES
		('Habeas Corpus'),
		('Defesa Criminal'),
		('Inquérito Policial'),
		('Tribunal do Júri')
	) AS a(nome_acao)
	WHERE area.nome = 'Criminal';

	-- TRIBUTÁRIO
	INSERT INTO tipo_acao (area_id, nome, usuario_criacao)
	SELECT id, nome_acao, v_admin_id 
	FROM area, 
	(VALUES
		('Execução Fiscal'),
		('Defesa Administrativa'),
		('Recuperação de Crédito Tributário')
	) AS a(nome_acao)
	WHERE area.nome = 'Tributário';

	-- EMPRESARIAL
	INSERT INTO tipo_acao (area_id, nome, usuario_criacao)
	SELECT id, nome_acao, v_admin_id 
	FROM area,
	(VALUES
		('Abertura de Empresa'),
		('Contrato Social'),
		('Recuperação Judicial')
	) AS a(nome_acao)
	WHERE area.nome = 'Empresarial';

	-- FAMÍLIA
	INSERT INTO tipo_acao (area_id, nome, usuario_criacao)
	SELECT id, nome_acao, v_admin_id 
	FROM area,
	(VALUES
		('Divórcio'),
		('Pensão Alimentícia'),
		('Guarda'),
		('Inventário')
	) AS a(nome_acao)
	WHERE area.nome = 'Família';

	-- CONSUMIDOR
	INSERT INTO tipo_acao (area_id, nome, usuario_criacao)
	SELECT id, nome_acao, v_admin_id 
	FROM area,
	(VALUES
		('Negativação Indevida'),
		('Cobrança Abusiva'),
		('Produto com Defeito')
	) AS a(nome_acao)
	WHERE area.nome = 'Consumidor';

END $$;
