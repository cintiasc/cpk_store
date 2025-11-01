-- #################################################
-- 1. CRIAÇÃO DE TIPOS ENUMERADOS
-- (Recomendado para colunas com valores fixos e limitados)
-- #################################################

-- Tipo para o nível de acesso do usuário
CREATE TYPE nivel_permissao AS ENUM (
    'cliente',
    'funcionario',
    'administrador'
);

-- Tipo para o status atual do pedido
CREATE TYPE status_pedido AS ENUM (
    'em_preparo',
    'cancelado',
    'enviado',
    'entregue'
);


-- #################################################
-- 2. CRIAÇÃO DAS TABELAS (ENTIDADES PRINCIPAIS)
-- #################################################

-- Tabela: USUARIOS (Seus Clientes, Funcionários e Administradores)
CREATE TABLE usuarios (
    id_usuario SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    senha_hash VARCHAR(255) NOT NULL,
    endereco TEXT, -- Armazenamento simples do endereço
    
    -- Coluna de Permissão usando o tipo ENUM criado acima
    nivel_permissao nivel_permissao DEFAULT 'cliente' NOT NULL 
);


-- Tabela: PRODUTOS (Os Cupcakes e Itens à Venda)
CREATE TABLE produtos (
    id_produto SERIAL PRIMARY KEY,
    nome_produto VARCHAR(100) NOT NULL,
    descricao TEXT,
    preco NUMERIC(10, 2) NOT NULL CHECK (preco > 0),
    url_imagem VARCHAR(255),
    data_criacao TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);


-- Tabela: PEDIDOS (O Cabeçalho da Transação)
CREATE TABLE pedidos (
    numero_pedido SERIAL PRIMARY KEY,
    
    -- FK para o usuário que fez o pedido (ON DELETE SET NULL para manter histórico)
    id_usuario INTEGER REFERENCES usuarios(id_usuario) ON DELETE SET NULL, 
    
    data_pedido TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    -- Status do pedido usando o tipo ENUM
    status status_pedido DEFAULT 'em_preparo', 
    
    -- Valor total do pedido (será atualizado por gatilhos/lógica de aplicação)
    valor_total NUMERIC(10, 2) NOT NULL DEFAULT 0.00 
);


-- Tabela: ITENS_PEDIDO (Os Detalhes do Pedido e Preços Históricos)
-- Esta tabela armazena o que foi comprado, a quantidade e o preço no momento da compra.
CREATE TABLE itens_pedido (
    id_item_pedido SERIAL PRIMARY KEY,
    
    -- FK para o pedido ao qual este item pertence
    numero_pedido INTEGER NOT NULL REFERENCES pedidos(numero_pedido) ON DELETE CASCADE,
    
    -- FK para o produto (ON DELETE SET NULL para manter histórico se o produto for excluído)
    id_produto INTEGER REFERENCES produtos(id_produto) ON DELETE SET NULL, 
    
    -- Campos de Histórico (Snapshot)
    nome_produto_historico VARCHAR(100) NOT NULL, 
    preco_unitario_registro NUMERIC(10, 2) NOT NULL, -- Seu "valor unitario" registrado na hora da compra

    quantidade INTEGER NOT NULL CHECK (quantidade > 0),
    
    -- O seu "valor total" deste item, calculado automaticamente pelo PostgreSQL.
    valor_total_item NUMERIC(10, 2) GENERATED ALWAYS AS (quantidade * preco_unitario_registro) STORED
);

-- Restrição para garantir que o mesmo produto não seja adicionado duas vezes no mesmo pedido
ALTER TABLE itens_pedido
ADD CONSTRAINT unq_pedido_produto UNIQUE (numero_pedido, id_produto);