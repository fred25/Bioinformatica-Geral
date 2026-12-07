# definir variaveis
caminho_rmsd = "rmsd_todos.txt"
caminho_energia = "energias.txt"

lista_rmsds = []
lista_energias = []

# popular listas
with open(caminho_rmsd) as arquivo:
    lista_rmsds = list(arquivo.readlines())

with open(caminho_energia) as arquivo:
    lista_energias = list(arquivo.readlines())

# funçẽos de formatação
def format_rmsds(rmsd:str) -> str:
    return rmsd.replace(" ", ",").replace("RMSD,", "").replace("\n", "")

def format_energia(energia:str) -> str:
    return energia[21:30].strip()

lista_rmsds = list(map(format_rmsds, lista_rmsds))
lista_energias = list(map(format_energia, lista_energias))

# gerar linhas tabela
lista_tabela = []

for rmsd, energia in zip(lista_rmsds, lista_energias):
    lista_tabela.append(rmsd + "," + energia)

# gerar arquivo

with open("resultados.csv", "w") as file:
    file.write("file,RMSD,energy\n")
    for line in lista_tabela:
        file.write(line + "\n")

print("done")
