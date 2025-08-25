-- =============================================
-- Grupo: Richard Rodrigues, Vitor Henrique, Lourisvaldo
-- =============================================
-- Criando o Banco
CREATE DATABASE PokemonDataset;

USE PokemonDataset;

-- Criando as tabelas primárias

CREATE TABLE pokemon(
	id INTEGER AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(60) NOT NULL,
    experiencia_base INTEGER NOT NULL,
    altura INTEGER NOT NULL,
    peso INTEGER NOT NULL
);

CREATE TABLE tipo(
	id INTEGER AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE habilidades(
	id INTEGER AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE movimentos(
	id INTEGER AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50)
);

CREATE TABLE atributos(
	id INTEGER AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) UNIQUE
);

-- Relacionando as tabelas

-- Relação: [M:N] -> vários Pokemons pode ter vários tipos
CREATE TABLE pokemon_tipo(
	id_pokemon INTEGER,
    id_tipo INTEGER,
    
    -- A combinação de id_pokemon e id_tipo ser única, evitando assim erros de id
    PRIMARY KEY (id_pokemon, id_tipo),
     
    FOREIGN KEY (id_pokemon) REFERENCES pokemon(id),
    FOREIGN KEY (id_tipo) REFERENCES tipo(id)
);

-- Relação: [M:N] -> vários Pokemons pode ter várias habilidades
CREATE TABLE pokemon_habilidade(
	id_pokemon INTEGER,
    id_habilidade INTEGER,
    
	-- A combinação de id_pokemon e id_habilidade ser única, evitando assim erros de id
    PRIMARY KEY (id_pokemon, id_habilidade),
    
    FOREIGN KEY (id_pokemon) REFERENCES pokemon(id),
    FOREIGN KEY (id_habilidade) REFERENCES habilidades(id)
);

-- Relação: [M:N] -> vários Pokemons pode ter vários movimentos
CREATE TABLE pokemon_movimento(
	id_pokemon INTEGER,
    id_movimento INTEGER,
    
    -- A combinação de id_pokemon e id_movimento ser única, evitando assim erros de id
    PRIMARY KEY (id_pokemon, id_movimento),
    
    FOREIGN KEY (id_pokemon) REFERENCES pokemon(id),
    FOREIGN KEY (id_movimento) REFERENCES movimentos(id)
);

-- Relação: [M:N] -> vários Pokemons pode ter vários atributos
CREATE TABLE pokemon_atributo(
	id_pokemon INTEGER,
    id_atributo INTEGER,
    
    -- A combinação de id_pokemon e id_atributo ser única, evitando assim erros de id
    PRIMARY KEY(id_pokemon, id_atributo),
    
    FOREIGN KEY (id_pokemon) REFERENCES pokemon(id),
    FOREIGN KEY (id_atributo) REFERENCES atributos(id)
);

-- Inserção realizada por outro arquivo inserts_pokemon.sql (INSERT INTO () VALUES (),()N+) gerado por código python utilizando a lib pandas
-- =============================================
-- CONSULTAS SQL (ETAPA 2)
-- =============================================
-- Verificando todos
SELECT * FROM pokemon;

-- Consulta 1: Verificando a quantidade de pokemons por tipo
SELECT 
	tipo.nome AS tipo, COUNT(pokemon_tipo.id_tipo) AS quantidade
    FROM tipo
    JOIN pokemon_tipo ON tipo.id = pokemon_tipo.id_tipo
    GROUP BY tipo.nome ORDER BY quantidade DESC;
    
-- Consulta 2: Verificando o PESO MÉDIO dos pokemons por tipo
SELECT 
	-- Define as tabelas que serão mostradas
	tipo.nome AS tipo, ROUND(AVG(peso),2) AS peso_medio
    FROM pokemon
    JOIN pokemon_tipo ON pokemon.id = pokemon_tipo.id_pokemon 
    JOIN tipo ON pokemon_tipo.id_tipo = tipo.id 
    GROUP BY tipo.nome ORDER BY peso_medio DESC;

-- Consulta 3: TOP 10 pokemons com mais movimentos
SELECT 
	pokemon.nome AS pokemon, COUNT(pokemon_movimento.id_movimento) AS quantidade_movimentos
    FROM pokemon JOIN pokemon_movimento ON pokemon.id = pokemon_movimento.id_pokemon
    GROUP BY pokemon.nome ORDER BY quantidade_movimentos DESC LIMIT 10;

-- Consulta 4: Buscar pokemons com nome Parecido. Exemplo "saur"
SELECT nome, altura, peso FROM pokemon WHERE nome like '%saur%';

-- Consulta 5: Verificando habilidades mais comuns entre pokemons de determinado tipo.
SELECT 
	habilidades.nome AS habilidade, COUNT(*) as quantidade
    FROM pokemon
    JOIN pokemon_tipo ON pokemon.id = pokemon_tipo.id_pokemon
    JOIN tipo ON pokemon_tipo.id_tipo = tipo.id
    JOIN pokemon_habilidade ON pokemon.id = pokemon_habilidade.id_pokemon
    JOIN habilidades ON pokemon_habilidade.id_habilidade = habilidades.id
    WHERE tipo.nome = 'poison' -- Veneno
    GROUP BY habilidades.nome ORDER BY quantidade DESC;
    
-- Consulta 6: Pokémons que compartilham movimentos com Charizard em ordem
SELECT p.nome, COUNT(pm.id_movimento) AS movimentos_compartilhados
FROM pokemon p
JOIN pokemon_movimento pm ON p.id = pm.id_pokemon
WHERE pm.id_movimento IN (
    SELECT id_movimento 
    FROM pokemon_movimento 
    WHERE id_pokemon = (SELECT id FROM pokemon WHERE nome = 'charizard')
)
AND p.nome != 'charizard'
GROUP BY p.nome
ORDER BY movimentos_compartilhados DESC;