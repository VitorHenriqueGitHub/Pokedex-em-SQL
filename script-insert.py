import pandas as pd

# Caminho do Arquivo 
csv_entrada = "/SEU_DIRETORIO/pokemon_data.csv"
arquivo_saida = "/SEU_DIRETORIO/inserts_pokemon.sql"

# Leitura do CSV
df = pd.read_csv(csv_entrada)

# Conjuntos únicos e controle de relacionamentos
tipos_set = set()
hab_set = set()
mov_set = set()
attr_set = set()

rel_tipo_set = set()
rel_hab_set = set()
rel_mov_set = set()
rel_attr_set = set()

pokemon_values = []
tipo_values = []
hab_values = []
mov_values = []
attr_values = []

rel_pokemon_tipo = []
rel_pokemon_habilidade = []
rel_pokemon_movimento = []
rel_pokemon_atributo = []

# Processamento 
for _, row in df.iterrows():
    id_ = int(row["id"])
    nome = row["name"].replace("'", "''").strip()
    exp = int(row["base_experience"])
    altura = int(row["height"])
    peso = int(row["weight"])

    pokemon_values.append(f"({id_}, '{nome}', {exp}, {altura}, {peso})")

    #Tipos
    if pd.notna(row["types"]):
        for tipo in map(str.strip, row["types"].split(",")):
            if tipo:
                if tipo not in tipos_set:
                    tipos_set.add(tipo)
                    tipo_values.append(f"('{tipo}')")
                chave = (id_, tipo)
                if chave not in rel_tipo_set:
                    rel_tipo_set.add(chave)
                    rel_pokemon_tipo.append(f"({id_}, (SELECT id FROM tipo WHERE nome = '{tipo}'))")

    #Habilidades
    if pd.notna(row["abilities"]):
        for hab in map(str.strip, row["abilities"].split(",")):
            if hab:
                if hab not in hab_set:
                    hab_set.add(hab)
                    hab_values.append(f"('{hab}')")
                chave = (id_, hab)
                if chave not in rel_hab_set:
                    rel_hab_set.add(chave)
                    rel_pokemon_habilidade.append(
                        f"({id_}, (SELECT id FROM habilidades WHERE nome = '{hab}'))"
                    )

    #Movimentos
    if pd.notna(row["moves"]):
        for mov in map(str.strip, row["moves"].split(",")):
            if mov:
                if mov not in mov_set:
                    mov_set.add(mov)
                    mov_values.append(f"('{mov}')")
                chave = (id_, mov)
                if chave not in rel_mov_set:
                    rel_mov_set.add(chave)
                    rel_pokemon_movimento.append(
                        f"({id_}, (SELECT id FROM movimentos WHERE nome = '{mov}'))"
                    )

    #Atributos
    if pd.notna(row["stats"]):
        for stat in map(str.strip, row["stats"].split(",")):
            if "=" in stat:
                nome_attr, valor = map(str.strip, stat.split("="))
                if nome_attr not in attr_set:
                    attr_set.add(nome_attr)
                    attr_values.append(f"('{nome_attr}')")
                chave = (id_, nome_attr)
                if chave not in rel_attr_set:
                    rel_attr_set.add(chave)
                    rel_pokemon_atributo.append(
                        f"-- Valor: {valor}\n({id_}, (SELECT id FROM atributos WHERE nome = '{nome_attr}'))"
                    )

# Escrita no arquivo SQL
with open(arquivo_saida, "w", encoding="utf-8") as f:
    f.write("-- TABELA POKEMON\n")
    f.write("INSERT INTO pokemon (id, nome, experiencia_base, altura, peso) VALUES\n")
    f.write(",\n".join(pokemon_values) + ";\n\n")

    f.write("-- TABELA TIPO\n")
    f.write("INSERT INTO tipo (nome) VALUES\n")
    f.write(",\n".join(tipo_values) + ";\n\n")

    f.write("-- TABELA HABILIDADES\n")
    f.write("INSERT INTO habilidades (nome) VALUES\n")
    f.write(",\n".join(hab_values) + ";\n\n")

    f.write("-- TABELA MOVIMENTOS\n")
    f.write("INSERT INTO movimentos (nome) VALUES\n")
    f.write(",\n".join(mov_values) + ";\n\n")

    f.write("-- TABELA ATRIBUTOS\n")
    f.write("INSERT INTO atributos (nome) VALUES\n")
    f.write(",\n".join(attr_values) + ";\n\n")

    f.write("-- RELACIONAMENTOS: POKEMON_TIPO\n")
    f.write("INSERT INTO pokemon_tipo (id_pokemon, id_tipo) VALUES\n")
    f.write(",\n".join(rel_pokemon_tipo) + ";\n\n")

    f.write("-- RELACIONAMENTOS: POKEMON_HABILIDADE\n")
    f.write("INSERT INTO pokemon_habilidade (id_pokemon, id_habilidade) VALUES\n")
    f.write(",\n".join(rel_pokemon_habilidade) + ";\n\n")

    f.write("-- RELACIONAMENTOS: POKEMON_MOVIMENTO n")
    f.write("INSERT INTO pokemon_movimento (id_pokemon, id_movimento) VALUES\n")
    f.write(",\n".join(rel_pokemon_movimento) + ";\n\n")

    f.write("-- RELACIONAMENTOS: POKEMON_ATRIBUTO\n")
    f.write("INSERT INTO pokemon_atributo (id_pokemon, id_atributo) VALUES\n")
    f.write(",\n".join(rel_pokemon_atributo) + ";\n\n")

print(f"Script gerado com sucesso: '{arquivo_saida}'")
