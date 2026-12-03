#!/usr/bin/env bash
# krmhd-research's April 2026 blow-ups: every nonlinear Hermite run at M = 128
# on the default Lawson-RK4 stepper blew up, later at higher nu. Fetched at the
# commit of 16 April that added the blow-up plots, without the notes that read
# them. The raw outputs never reached git, so the plots are the record. They
# show the growth starting at every m at once, with W(m = M) flat until then,
# at a rate that hardly changes with nu: a numerical instability, not energy
# piling up at the truncation.
set -euo pipefail
source "$(dirname "$0")/../lib/krmhd-research.sh"

study=studies/02-collisionality-scan
krmhd_repo e786a26af1e5b6b05c6a722a4fdf699ac1b06c6a "2026-04-16T20:10:49+01:00" \
  "Nonlinear Hermite runs: blow-up plots for nu = 3, 5, 10" \
  "$study/figures/hermite_nonlinear_blowup_summary.png" \
  "$study/figures/hermite_blowup_Wmt.png" \
  "$study/figures/hermite_blowup_eps_nu_vs_t.png" \
  "$study/figures/hermite_blowup_Wm_threshold_comparison.png=$study/figures/hermite_blowup_Wm_top_moments.png" \
  "$study/figures/hermite_blowup_kz_spectrum_g.png" \
  "$study/scripts/modal_128_hermite.py"
