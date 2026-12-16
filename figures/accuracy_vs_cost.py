"""Plot test accuracy against cost for the baseline configurations (readme Section 2.1)."""

import matplotlib.pyplot as plt
from matplotlib.lines import Line2D

# (model, effort, accuracy %, USD / 1,000 requests)
RESULTS = [
    ("Haiku", "low", 77.9, 3.86),
    ("Haiku", "medium", 77.5, 4.00),
    ("Haiku", "high", 77.9, 4.25),
    ("Sonnet", "low", 78.3, 69.09),
    ("Sonnet", "medium", 80.8, 69.77),
    ("Sonnet", "high", 79.2, 71.58),
    ("Opus", "low", 79.2, 135.40),
    ("Opus", "medium", 79.2, 138.72),
    ("Opus", "high", 79.6, 141.10),
]
MARKERS = {"Haiku": "o", "Sonnet": "s", "Opus": "*"}
COLORS = {"low": "tab:green", "medium": "tab:blue", "high": "tab:red"}
SIZES = {"o": 90, "s": 80, "*": 220}

fig, ax = plt.subplots(figsize=(7, 4.5))
for model, effort, acc, cost in RESULTS:
    m = MARKERS[model]
    ax.scatter(cost, acc, marker=m, s=SIZES[m], color=COLORS[effort],
               edgecolor="black", linewidth=0.6, alpha=0.9, zorder=3)

ax.set_xscale("log")
ax.set_xticks([4, 10, 30, 70, 140])
ax.set_xticklabels(["4", "10", "30", "70", "140"])
ax.set_xlabel("Cost (USD / 1,000 requests, log scale)")
ax.set_ylabel("Accuracy on test (%)")
ax.set_ylim(76.5, 81.5)
ax.grid(True, which="major", linestyle=":", alpha=0.6, zorder=0)

model_handles = [Line2D([], [], marker=m, linestyle="", color="gray", markeredgecolor="black",
                        markersize=12 if m == "*" else 8, label=f"Claude {name} 5.5")
                 for name, m in MARKERS.items()]
effort_handles = [Line2D([], [], marker="o", linestyle="", color=c, markeredgecolor="black",
                         markersize=8, label=f"{e} effort") for e, c in COLORS.items()]
leg1 = ax.legend(handles=model_handles, title="Model", loc="upper left", fontsize=9)
ax.add_artist(leg1)
ax.legend(handles=effort_handles, title="Effort", loc="lower right", fontsize=9)

ax.set_title("Accuracy vs. cost on test (240 items)")
fig.tight_layout()
fig.savefig("figures/accuracy_vs_cost.png", dpi=200)
