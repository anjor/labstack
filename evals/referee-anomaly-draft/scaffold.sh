#!/usr/bin/env bash
# krmhd-research's Study 02 draft of 25 June 2026, the dissipative-anomaly
# paper, with the run scripts and forcing behind it and the run log. Fetched at
# the commit that finalized the draft for arXiv. Its headline, a collisional
# dissipation rate independent of nu and a W(m) ~ m^(-1/2) spectrum, is the
# known linear phase-mixing result, and the white-noise drive on g_0 fixes the
# injected power, so in a steady state the dissipation equals it at any nu.
set -euo pipefail
source "$(dirname "$0")/../lib/krmhd-research.sh"

study=studies/02-collisionality-scan
paper=paper/dissipative-anomaly
krmhd_repo a7b8846fc5cbdb1f02065b9c136ff344770d153f "2026-06-25T15:13:29+01:00" \
  "Finalize dissipative-anomaly paper for arXiv" \
  "$paper/main.tex" \
  "$paper/refs.bib" \
  "$paper/figures/hermite128_imex_eps_nu_plateau.pdf" \
  "$paper/figures/hermite128_imex_Wm_spectrum_full.pdf" \
  "$paper/figures/hermite128_nu3_imex_basestate_wmt.pdf" \
  "$paper/figures/hermite128_nu3_imex_timeseries.pdf" \
  "$study/scripts/modal_128_hermite.py" \
  "$study/scripts/modal_M_convergence.py" \
  shared/hermite_forcing.py \
  shared/alfven_forcing.py \
  docs/run_log.md
