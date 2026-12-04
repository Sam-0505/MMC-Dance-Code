# Third-party code, data and methods

MMC-Dance builds on the following work. Each remains under its own license and terms; please check the originals before reuse.

| Component | Where it is used | Source |
|---|---|---|
| MACE-Dance Motion Expert (model, training and test code, released checkpoint) | `Expert-Motion/` (including `model/`, `dataset/`, `train.py`, `test.py`) and the sampler in `Evaluation-Musicality/mace_sampler.py` | [AMAP-ML/MACE-Dance](https://github.com/AMAP-ML/MACE-Dance), weights at [GD-ML/MACE-Dance](https://huggingface.co/GD-ML/MACE-Dance). The repository carries no license file, so its code is not covered by this repository's MIT license. |
| MACE-Dance overview figure | `assets/mace_dance_overview.png` | Figure from [AMAP-ML/MACE-Dance](https://github.com/AMAP-ML/MACE-Dance) (`teaser.png`), shown for context; not covered by this repository's MIT license. |
| EDGE (diffusion denoiser and long-form sampling that MACE-Dance's Motion Expert is built on) | `Expert-Motion/EDGE.py`, `Expert-Motion/model/edge_model.py`, the sampling logic in `mace_sampler.py` | [Stanford-TML/EDGE](https://github.com/Stanford-TML/EDGE). See its repository for its license. |
| The authors' test metrics (BAS, FID_k, FID_g, DIV_k, DIV_g, PFC) | `Expert-Motion/model/metric.py`, `Expert-Motion/model/features/`, used by `Evaluation-Musicality/authors_metrics.py` | MACE-Dance repository (above); the metric definitions follow Bailando and EDGE. |
| Foot-skating ratio (FSR) formula | `Evaluation-Musicality/fsr_table.py` | A port of the foot-skating code of LODGE, [li-ronghui/LODGE](https://github.com/li-ronghui/LODGE) (`metric/foot_skating.py`). |
| Beat-phase locking (the idea behind BPL) | `Evaluation-Musicality/lock_models.py` | Burger et al., 2014, Experiment 2 (continuous relative phase between movement and the beat). |
| FineDance dataset | Test slices, real-dance reference | [li-ronghui/FineDance](https://github.com/li-ronghui/FineDance); not included, see its terms. |
| Motorica Dance dataset | Out-of-domain evaluation | Alexanderson et al., Listen, Denoise, Action!; not included, see its terms. |

The MMC-Dance additions (the ±2 s attention mask, the beat-phase critic and guidance, the foot-contact correction, the root-rotation mask, the motion-dependent gain, and the BPL and IMC metrics) are under the [MIT License](LICENSE).
