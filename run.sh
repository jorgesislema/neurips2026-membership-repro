#!/bin/bash
# Reproduce arXiv 2602.15919 Table 1 (California Housing MLP) on CPU.
# One entry point: trains 200 reference + 16 target models, runs the attacks,
# computes last-layer leverage/Influence/Newton, and writes the recall table.
set -euo pipefail

COMMIT=ec24da3ad3c7ec3bab3cf51bff510cc25e9fa92e
REPO=per_sample_membership
REF=experiments/reference_models/CaliforniaHousing_mlp
TGT=experiments/target_models/CaliforniaHousing_mlp
PY=.venv/bin/python

# 0) deps: install uv (https://docs.astral.sh/uv/) first
command -v uv >/dev/null || { echo "install uv first: https://docs.astral.sh/uv/"; exit 2; }

# 1) clone at the pinned commit
rm -rf "$REPO"
git clone https://github.com/vdorseuil/per_sample_membership.git "$REPO"
cd "$REPO"
git checkout "$COMMIT"

# 2) the repo ships no uv.lock and (despite its README) the pinned ipython needs >=3.12:
python3 - <<'PY'
reqs=[]
for line in open("requirements.txt"):
    line=line.strip()
    if not line or line.startswith("#"): continue
    reqs.append(line)
t=open("pyproject.toml").read()
t=t.replace("dependencies = []", "dependencies = [\n"+"".join(f'  "{r}",\n' for r in reqs)+"]\n")
t=t.replace('requires-python = ">=3.11"','requires-python = ">=3.12"')
open("pyproject.toml","w").write(t)
PY
echo "3.12" > .python-version
uv lock
uv sync --frozen

# 3) train 200 refs (seeds 0-199) + 16 targets (seeds 200-215), 4 workers x 2 threads each
export OMP_NUM_THREADS=2 MKL_NUM_THREADS=2 OPENBLAS_NUM_THREADS=2
mkdir -p "$REF/outputs" "$TGT/outputs" results
train () {  # $1 seed  $2 out_dir
  $PY src/train_regress.py --seed "$1" --dataset california_housing --model mlp \
    --out_dir "$2" --input_dim 8 --hidden_dim 128 --output_dim 1 \
    --epochs 200 --batch_size 256 --weight_decay 5e-4 --learning_rate 1e-3 \
    --optimizer Adam --criterion MSELoss --num_points 16512
}
for W in 0 1 2 3; do (
  for s in $(seq $((W*50)) $((W*50+49))); do train "$s" "$REF/outputs"; done
  for s in $(seq $((200+W*4)) $((200+W*4+3))); do train "$s" "$TGT/outputs"; done
) > "results/train_worker_${W}.log" 2>&1 &
done
wait

# 4) statistics + attacks (LiRA/RMIA/Shokri per-sample ASR over the 200 refs)
$PY src/compute_statistics_regress.py --output_dir "$REF" --shadow_root "$REF/outputs"
$PY src/attacks_regress.py --output_dir "$REF/outputs" --target_path "$REF/outputs" --shadow_path "$REF/"

# 5) last-layer leverage/Influence/Newton for each target
for s in $(seq 200 215); do
  $PY src/compute_leverage.py --target_dir "$TGT/outputs/model_$s"
done

# 6) recall table
mkdir -p figures/tables
$PY figures/code/make_proxy_recall_table.py
echo "done: see figures/tables/proxy_recall_raw.csv (lira rows for CaliforniaHousing_mlp)"
