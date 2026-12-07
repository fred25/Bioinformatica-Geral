import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

dados = pd.read_csv("resultados.csv")

dados["alvo"]     = dados["file"].str.split(":").str[-1]
dados["condicao"] = dados["alvo"].str.extract(r"resultados_([^/]*)/", expand=False)
dados["exec"]     = dados["alvo"].str.extract(r"exec_(\d+)", expand=False).astype(int)
dados["rank"]     = dados.groupby("alvo").cumcount() + 1

sns.lmplot(dados, x="RMSD", y="energy", hue="condicao")
plt.show()

# --- pose de menor RMSD de cada execucao ---
melhor = dados.loc[dados.groupby(["condicao", "exec"])["RMSD"].idxmin()]

# --- em quantas execucoes essa pose ficou entre as top-N ---
acerto = pd.concat(
    [melhor.groupby("condicao")["rank"].apply(lambda r: (r <= n).mean() * 100).rename(f"top {n}")
     for n in (1, 5, 10)],
    axis=1)

print(acerto.join(dados.groupby("condicao")["rank"].max().rename("poses_max")))

ax = acerto.plot.bar(figsize=(8.5, 4.5), width=.75, rot=12,
                     color=["#1f4e79", "#4a90c2", "#a8cde8"], edgecolor="white")
for c in ax.containers:
    ax.bar_label(c, fmt="%.0f", padding=2, fontsize=8)
ax.set_ylabel("% das execucoes")
ax.set_xlabel("")
ax.set_ylim(0, 112)
ax.set_title("Pose de menor RMSD entre as top-N do ranking por energia")
ax.legend(title="", frameon=False, ncol=3, loc="upper center", bbox_to_anchor=(0.5, -0.12))
ax.grid(axis="y", alpha=.25)
ax.set_axisbelow(True)
for s in ("top", "right"):
    ax.spines[s].set_visible(False)
plt.tight_layout()
plt.show()