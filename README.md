🇬🇧 English version (lo que se juzga): [Hugging Face Space `sislema-jorge1/membership-repro`](https://huggingface.co/spaces/sislema-jorge1/membership-repro)

# Reproducción de 2602.15919 — Riesgo de privacidad por muestra sin reentrenar

Paper: *Assessing Per-Sample Membership Inference Vulnerability without Retraining* (NeurIPS 2026), Dorseuil, Atif y Cappé. [arXiv 2602.15919](https://arxiv.org/abs/2602.15919).
Código oficial: [vdorseuil/per_sample_membership](https://github.com/vdorseuil/per_sample_membership) en el commit `ec24da3ad3c7ec3bab3cf51bff510cc25e9fa92e` (licencia MIT).

## Veredicto: VERIFIED ✅

## Qué dice el paper, en simple

Un ataque de membresía trata de adivinar si un dato se usó para entrenar un modelo. Eso es un riesgo de privacidad.

Medir ese riesgo para cada dato (con LiRA) pide entrenar cientos de modelos. El paper propone medirlo **sin reentrenar**, mirando solo la última capa del modelo ("influence" y "Newton"). Dice que así se encuentran más datos en riesgo que con la pérdida (*loss*) o el tamaño del gradiente (*grad norm*).

## Resultado (Tabla 1, California Housing MLP)

Recall de los datos top-1% de riesgo LiRA dentro del top-5% de cada método. 16 modelos objetivo, media ± desviación estándar.

| Método | Paper | Nuestro |
|---|---|---|
| Loss | 52.2 ± 6.7 | 53.84 ± 5.58 |
| Grad norm | 22.5 ± 6.9 | 21.23 ± 5.90 |
| Newton | 74.9 ± 7.4 | 77.79 ± 5.07 |
| Influence | 75.5 ± 7.0 | 78.16 ± 5.15 |

Escala completa, igual que el paper: 200 modelos de referencia + 16 objetivos, sin reducir nada.

## Cómo repetirlo (3 pasos)

1. Instala [uv](https://docs.astral.sh/uv/) en Linux o macOS (en Windows, usa WSL).
2. Clona este repo.
3. Corre `bash run.sh`. Descarga el código oficial en el commit fijo, arma el entorno y corre todo en CPU.

Tiempo real: unos 58 minutos en una máquina de 8 vCPU y 16 GiB, sin GPU.

## Qué cambiamos frente al paper

- Python 3.12 en vez de 3.11: la versión fija de `ipython` lo pide.
- El repo oficial no trae `uv.lock`; lo generamos desde `requirements.txt`.
- "Grad norm" es el gradiente respecto a la entrada, como en el código oficial.
- El MLP usa dropout 0.2, fijo en el código oficial.

## Costo

Unos **$0.51** en total, en máquinas de Lor (Mirendil).

## Logs, resultados y registro del agente

Todo está en Hugging Face, en inglés (no se repite aquí):

- [Space con logs, figuras y veredicto](https://huggingface.co/spaces/sislema-jorge1/membership-repro)
- [Datos abiertos: puntajes por muestra](https://huggingface.co/datasets/sislema-jorge1/california-mia-vulnerability-scores)
- [Registro del agente](https://huggingface.co/datasets/sislema-jorge1/membership-repro-trace)

## Créditos

Autores del paper. Herramientas: Lor (Mirendil) con DeepSeek V4 Pro, y Kiro para planificar y revisar.
