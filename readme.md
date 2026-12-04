# MMC-Dance: Music–Motion Coupling in 3D Dance Generation

**Beyond Beat Alignment: Measuring and Improving Music–Motion Coupling in 3D Dance Generation**
Samir Kumar Patro, Xin Li · Texas A&M University

[![arXiv](https://img.shields.io/badge/arXiv-2612.01167-green)](https://arxiv.org/abs/2612.01167)
[![Project Page](https://img.shields.io/badge/Project_Page-MMC--Dance-blue)](https://sam-0505.github.io/MMC-Dance-Code/)

This repository is a fork of [AMAP-ML/MACE-Dance](https://github.com/AMAP-ML/MACE-Dance). It contains the code for **MMC-Dance**, which builds on the released MACE-Dance Motion Expert, and the code for two new music–motion metrics. Setup (weights, data, environment) is [further below](#setup-tested-on-a-single-rtx-4090-24-gb).

![MMC-Dance method: a frozen beat-phase critic guides sampling from the frozen Motion Expert](project-page/assets/fig1.png)

*MMC-Dance. (a) A beat-phase critic is learned from real dance. (b) It is then frozen and guides the sampling of the frozen MACE-Dance Motion Expert, together with ±2 s local cross-attention, a root-gradient mask, a motion-dependent gain and a foot correction.*

### What is in the paper

- **Beat-Phase Locking (BPL):** sustained, offset-invariant phase consistency between whole-body quantity of motion and the musical beat rate.
- **Intensity–Motion Coupling (IMC):** zero-lag correlation between smoothed movement speed and the audio RMS envelope.
- **MMC-Dance:** a training-free change to the MACE-Dance Motion Expert. A ±2 s local cross-attention mask plus guidance from a frozen beat-phase critic, with a root-rotation gradient mask, a motion-dependent gain and a foot-contact correction. The generator is not retrained.

On FineDance, MMC-Dance raises BPL from 0.304 to 0.392 and IMC from 0.055 to 0.223 over MACE-Dance. See the [project page](https://sam-0505.github.io/MMC-Dance-Code/) for videos and full tables.

![BPL and IMC for MACE-Dance and MMC-Dance on one clip](project-page/assets/fig2.png)

### Where things are

| Path | Contents |
|---|---|
| `Expert-Motion/` | MACE-Dance Motion Expert (model, training and test code) and the run scripts (`run_*.sh`) that chain generation and evaluation |
| `Evaluation-Musicality/` | The guided sampler (`mace_sampler.py`), the critic (`critic4.py`, `critic.py`), generation scripts (`gen_mace_test.py`, `gen_wild_songs.py`, `gen_mace_motorica.py`), and the evaluation scripts: BPL (`lock_models.py`), IMC (`loud_models.py`, `loud_models_motorica.py`), BAS (`beat_suite.py`), the authors' FID/DIV metrics (`authors_metrics.py`), foot skating (`fsr_table.py`), and the validity and control experiments. Scores are written to `results/` |
| `project-page/` | Static project page (plain HTML, can be hosted on GitHub Pages) |
| `assets/` | Figure used in this README (the MACE-Dance overview) |

### Building on this repository

This repository contains everything needed to reproduce and extend MMC-Dance: the metrics (BPL, IMC, BAS and their controls), the critic, the guided sampler and the evaluation scripts. You can work on the model directly from here.

![MACE-Dance overview](assets/mace_dance_overview.png)

*Overview of MACE-Dance (figure from the [MACE-Dance repository](https://github.com/AMAP-ML/MACE-Dance)): the Motion Expert produces 3D motion and the Appearance Expert renders it as video. This repository uses only the Motion Expert.*

MMC-Dance does not retrain the Motion Expert. It samples from the released MACE-Dance checkpoint. If you want to **train the Motion Expert yourself**, follow the original MACE-Dance repository, which is the reference for its data and training setup: **[github.com/AMAP-ML/MACE-Dance](https://github.com/AMAP-ML/MACE-Dance)**. The released weights are on [Hugging Face](https://huggingface.co/GD-ML/MACE-Dance).

### 1. Generating dance from audio

MMC-Dance samples from the released MACE-Dance checkpoint (see the setup section below), so no training of the Motion Expert is needed. From `Expert-Motion/`, with the Motion Expert environment active:

```bash
# any song: a 34 s segment starting at the given time (uses the critic checkpoint included in the repository)
python ../Evaluation-Musicality/gen_wild_songs.py --ffmpeg ffmpeg --genre Choreography \
    --song mysong /path/to/song.mp3 0:48 --models oneshot gain

# the 84 FineDance test excerpts, 10 seeds
python ../Evaluation-Musicality/gen_mace_test.py --seeds 10 \
    --local_attn 2 --lock_guide 0.003 --lock_foot 10 --lock_freeze_root \
    --critic_guide --gain_ref 0.49 \
    --critic_ckpt ../Evaluation-Musicality/data/critic/mmc_dance_critic.pt \
    --out_dir ../Evaluation-Musicality/data/mace_test_mmc
```

`gen_wild_songs.py` writes `oneshot` (MACE-Dance) and `gain` (MMC-Dance) motions for your song under `Evaluation-Musicality/data/wild/`. In `gen_mace_test.py`, `--local_attn 2` is the ±2 s mask, `--lock_guide` the guidance scale (η), `--lock_foot` the number of foot-correction steps, `--lock_freeze_root` the root-rotation gradient mask, and `--gain_ref` the reference speed (m/s) of the motion-dependent gain.

### 2. Training the beat guidance

The guidance comes from a small frozen beat-phase critic (`critic4.py`: low capacity, 4 body-part speeds), trained on FineDance. The trained checkpoint is **included in the repository** (`Evaluation-Musicality/data/critic/mmc_dance_critic.pt`, 2 KB), so steps 1 and 3 work without training. To retrain it:

```bash
python ../Evaluation-Musicality/critic4.py --lite --lr 1e-2 --seed 0 --out ../Evaluation-Musicality/data/critic/mmc_dance_critic.pt
```

The sampler `mace_sampler.py` applies it with the ±2 s attention mask, the root-rotation gradient mask, the motion-dependent gain and the foot-contact correction. `Expert-Motion/run_mmc_dance.sh` and `run_mmc_dance_full.sh` chain training, generation and evaluation.

### 3. Evaluating BPL and IMC

```bash
# BPL (beat-phase locking) and IMC (intensity-motion coupling) on the FineDance test excerpts and on Motorica
python ../Evaluation-Musicality/lock_models.py --dataset finedance --seeds 10
python ../Evaluation-Musicality/loud_models.py --seeds 10
python ../Evaluation-Musicality/lock_models.py --dataset motorica --seeds 3
python ../Evaluation-Musicality/loud_models_motorica.py
```

`lock_models.py` is BPL and `loud_models.py` / `loud_models_motorica.py` are IMC. `beat_suite.py` gives BAS, `authors_metrics.py` the FID_k / FID_g / DIV_k / DIV_g of the MACE-Dance paper, and `fsr_table.py` the foot-skating ratio. The validity and control experiments are `shift_surrogate.py`, `tempo_detune.py`, `artificial_controls.py`, `bpl_beat_surrogates.py`, `mismatch_ranking.py` and `band_share.py`. Each script prints its scores and writes a JSON file to `Evaluation-Musicality/results/`, which is empty in the repository; `data/` folders are git-ignored. Generate the samples first, then run the evaluation scripts. The FineDance and Motorica data are downloaded from their own sources and are not included.

### License

The MMC-Dance code added in this repository is released under the [MIT License](LICENSE). The MACE-Dance Motion Expert code it builds on comes from [AMAP-ML/MACE-Dance](https://github.com/AMAP-ML/MACE-Dance) and is not covered by this license; see that repository for its terms and [THIRD_PARTY.md](THIRD_PARTY.md) for the full list of third-party components.

### Citation

```bibtex
@article{patro2026beyond,
  title         = {Beyond Beat Alignment: Measuring and Improving Music--Motion Coupling in 3D Dance Generation},
  author        = {Patro, Samir Kumar and Li, Xin},
  year          = {2026},
  eprint        = {2612.01167},
  archivePrefix = {arXiv},
  primaryClass  = {cs.CV}
}
```

MMC-Dance builds on MACE-Dance; its BibTeX is at the end of this file.

---

## Setup (tested on a single RTX 4090, 24 GB)

Model weights and datasets are **not** stored in this repository (`data/`, `runs/` and similar folders are git-ignored). Set them up as follows; all paths are relative to the repository root.

**1. MACE-Dance Motion Expert weights and test data.** They are not gated, but are packaged as a `.7z` archive on
<https://huggingface.co/GD-ML/MACE-Dance> (`Expert-Motion/Expert-Motion.7z`). Download it, extract it with `py7zr` (or `7z`) into `Expert-Motion/`:

```bash
pip install py7zr huggingface_hub
huggingface-cli download GD-ML/MACE-Dance Expert-Motion/Expert-Motion.7z --local-dir .
python -c "import py7zr; py7zr.SevenZipFile('Expert-Motion/Expert-Motion.7z').extractall('Expert-Motion')"
```

You should end up with `Expert-Motion/runs/train/exp/weights/train-3750.pt` (the checkpoint all MMC-Dance generation uses), the `Expert-Motion/data/dataset_backups/` cache, and the FineDance test slices under `Expert-Motion/data/test/` (`wavs/`, `wavs_sliced/`, `baseline_feats/`, `label/`, `motions/`). If the archive unpacks into a different folder, move its contents so these paths exist.

**2. Beat-phase critic checkpoint.** Included: `Evaluation-Musicality/data/critic/mmc_dance_critic.pt`. Nothing to download.

**3. Real-dance data for the evaluation scripts (only needed for the real-dance reference rows).**
- **FineDance** (7.7 h): download the public release from the dataset authors' links at <https://github.com/li-ronghui/FineDance> and place it at `Evaluation-Musicality/data/finedance/finedance/` with the subfolders `label_json/`, `motion/`, `music_npy/` and `music_wav/`.
- **Motorica Dance** (Motorica evaluation only): download the dataset (links are in the Listen, Denoise, Action! repository, <https://github.com/simonalexanderson/ListenDenoiseAction>) and place it at `Evaluation-Musicality/data/motorica/motorica_dance_dataset/` with `bvh/` and `wav/`.

**Environment.** The Motion Expert needs torch 2.4.0, and `transformers` must be `<5`
(`transformers` 5.x removed APIs that `mamba-ssm` imports). Install the prebuilt wheels
rather than compiling (CUDA 12, torch 2.4, Python 3.10):

```bash
pip install torch==2.4.0 torchvision==0.19.0 torchaudio==2.4.0 --index-url https://download.pytorch.org/whl/cu121
pip install "https://github.com/Dao-AILab/causal-conv1d/releases/download/v1.5.3.post1/causal_conv1d-1.5.3.post1+cu12torch2.4cxx11abiFALSE-cp310-cp310-linux_x86_64.whl" \
            "https://github.com/state-spaces/mamba/releases/download/v2.2.6.post2/mamba_ssm-2.2.6.post2+cu12torch2.4cxx11abiFALSE-cp310-cp310-linux_x86_64.whl"
pip install pytorch3d==0.7.8 --find-links https://dl.fbaipublicfiles.com/pytorch3d/packaging/wheels/py310_cu121_pyt240/download.html
```

**Scope.** `Expert-Motion/test.py` is the original MACE-Dance test script: it evaluates on the released test set and writes SMPL motion to `eval/`. To dance to an arbitrary song use `Evaluation-Musicality/gen_wild_songs.py` (section 1). Neither renders video.

---

## Citing MACE-Dance

MMC-Dance builds on MACE-Dance. If you use its Motion Expert, please cite:

```bibtex
@inproceedings{yang2026macedance,
  title={MACE-Dance: Motion-Appearance Cascaded Experts for Music-Driven Dance Video Generation},
  author={Yang, Kaixing and Zhu, Jiashu and Tang, Xulong and Peng, Ziqiao and Zhang, Xiangyue and Wang, Puwei and Wu, Jiahong and Chu, Xiangxiang and Liu, Hongyan and He, Jun},
  booktitle={Proceedings of the ACM SIGGRAPH Conference},
  year={2026}
}
```
