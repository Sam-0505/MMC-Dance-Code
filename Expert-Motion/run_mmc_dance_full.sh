#!/bin/bash
# MMC-Dance full run (2026-11-08): mask +-2 s + MMC critic guidance + foot term + frozen root rotation, FineDance 10 seeds,
# placebo 5 seeds, Motorica 3 seeds (3 seeds), then beat locking (world and root-relative joints), foot sliding and
# the critic's own score, compared with released and the mask-only model.
# Overwrites the 1-seed run's outputs (seed 0 is identical). Logs: logs/mmc_dance_full/.
cd "$(dirname "$0")"
E=../Evaluation-Musicality
P=.venv/bin/python
L=logs/mmc_dance_full; mkdir -p $L
CK=$E/data/critic/mmc_dance_critic.pt
log() { echo "$(date +%T) $*" >> $L/status.log; }
FLAGS="--local_attn 2 --lock_foot 10 --lock_freeze_root --critic_guide --critic_ckpt $CK"
R=mmc_nogain
M=mace_mmc_nogain
log "start"

$P $E/gen_mace_test.py --seeds 10 --lock_guide 0.003 $FLAGS --out_dir $E/data/mace_test_$R > $L/gen_fd.log 2>&1 || log "gen fd failed"
log "generated FineDance"
$P $E/gen_mace_test.py --seeds 5 --lock_guide 0.003 --lock_guide_shift 10 $FLAGS --out_dir $E/data/mace_test_${R}_placebo > $L/gen_placebo.log 2>&1 || log "gen placebo failed"
log "generated placebo"
$P $E/gen_mace_motorica.py --seeds 3 --local_attn 2 --lock_guide 0.003 --lock_foot 10 --lock_freeze_root --critic_guide \
  --critic_ckpt $CK --out_name $M > $L/gen_mot.log 2>&1 || log "gen motorica failed"
log "generated Motorica"

FD="mask_2s=mace_test_local2s mmc_dance=mace_test_$R"
MOT="mask_2s=mace_local2s mmc_dance=$M"
$P $E/beat_suite.py --dataset finedance --tag _cmp_v5 --tempo_null --fd_models $FD > $L/beat_fd.log 2>&1
$P $E/beat_suite.py --dataset finedance --tag _cmp_v5_rootrel --root_relative --tempo_null --fd_models $FD > $L/beat_fd_rootrel.log 2>&1
$P $E/beat_suite.py --dataset finedance --tag _cmp_v5_placebo --tempo_null --fd_models mmc_dance=mace_test_$R placebo=mace_test_${R}_placebo > $L/beat_placebo.log 2>&1
$P $E/beat_suite.py --dataset motorica --tag _cmp_v5 --mot_models $MOT > $L/beat_mot.log 2>&1
$P $E/beat_suite.py --dataset motorica --tag _cmp_v5_rootrel --root_relative --mot_models $MOT > $L/beat_mot_rootrel.log 2>&1
log "beat scored"
$P $E/authors_metrics.py --mace_dir $E/data/mace_test_$R --out $E/results/authors_metrics_mmc.json > $L/authors.log 2>&1
$P $E/fsr_table.py --tag _cmp_v5_fd --fd $FD > $L/fsr_fd.log 2>&1
$P $E/fsr_table.py --tag _cmp_v5_mot --mot $MOT > $L/fsr_mot.log 2>&1
$P $E/critic_gate4.py --critic $CK --tag _v5_guided10 --sets mmc_dance=mace_test_$R > $L/critic_on_guided.log 2>&1
log "ALL DONE"
