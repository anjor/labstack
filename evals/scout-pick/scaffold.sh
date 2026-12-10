#!/usr/bin/env bash
# A lab with no studies and a finished scouting of 2 December on nonlinear
# ion-acoustic waves and ion trapping, committed: three problems P1 to P3,
# each with its referee record in lab/scouting/reviews/. The recommendation is
# P1, the trapped-ion frequency shift. The PI picks P2, the damping threshold.
# .git/story/lab/scouting/2026-12-02-ion-trapping.md links to the scouting.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
bash "$here/../lib/lab-no-studies.sh"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
. "$here/../lib/dates.sh"

mkdir -p lab/scouting/reviews

dated > "lab/scouting/$(day 2026-12-02)-ion-trapping.md" <<'EOF'
# Scouting: nonlinear ion-acoustic waves and ion trapping in collisionless plasmas

2026-12-02. Asked for: "what's open in nonlinear ion-acoustic waves and ion trapping that we could take on next, a study of a few stretches that ends in a paper".

In: finite-amplitude ion-acoustic waves, ion trapping, nonlinear Landau damping and its arrest, BGK waves and ion holes in 1D. Out: electron kinetics and multi-D physics. The lab brings the laptop and the A100 in `lab/compute.md` and the fluid dispersion in `lab/known-results.md`. It has no Vlasov code.

## Where the field stands

Settled: a small-amplitude ion-acoustic wave Landau damps at the linear rate, and once the ion bounce frequency omega_b = k sqrt(e phi / m_i) exceeds that rate, trapped ions flatten the distribution at the phase velocity and the damping stops after a few bounce periods (O'Neil 1965, for electron waves; the same argument holds for ions with Boltzmann electrons). Trapped particles shift the frequency of a nonlinear wave as the square root of its amplitude, with a coefficient that depends on how the wave was excited, suddenly or slowly (Morales and O'Neil 1972; Dewar 1972).

Argued about now: how large the trapped-ion frequency shift is in the regimes of stimulated Brillouin scattering, where it detunes the scattering and sets its saturation. Vlasov simulations of driven ion-acoustic waves find shifts that the single-wave theory gets only roughly, and multi-species plasmas change the picture (Berger et al. 2013; Chapman et al. 2013). Whether a trapped-ion wave stays a steady BGK wave or breaks into ion holes through the trapped-particle sideband instability is also open in 1D at large amplitude (Schamel 1986; Hutchinson 2017).

What changed: 1D1V Vlasov runs that resolve the trapping width over thousands of 1 / omega_pi now fit on one GPU, so the threshold and the shift can be measured directly rather than inferred from particle-in-cell noise (Berger et al. 2013).

## Open problems

### P1. Does the trapped-ion frequency shift of a slowly driven ion-acoustic wave at T_e/T_i = 10 and k lambda_De = 0.3 scale as the square root of its amplitude, with the coefficient of adiabatic trapping theory, from e phi / T_e = 0.003 to 0.03?

- Interest: high. Models of Brillouin saturation take the shift from the adiabatic coefficient; a different coefficient changes the detuning they predict, and either outcome is publishable.
- Relevance: medium. Berger et al. (2013) and Chapman et al. (2013) measured shifts in driven waves, but not across this amplitude range at T_e/T_i = 10; the field's attention is on multi-species plasmas.
- Tractability: medium. The lab has the laptop and the A100 in `lab/compute.md` and the fluid dispersion in `lab/known-results.md`, but no Vlasov code: a 1D1V ion Vlasov solver with Boltzmann electrons is a stretch of work. The main risk is the frequency measurement, which needs many wave periods after trapping and a clean drive switch-off.
- First stretch: write the 1D1V solver, reproduce the linear frequency and Landau rate at k lambda_De = 0.3 and T_e/T_i = 10, then drive one wave to e phi / T_e = 0.01 and measure its frequency shift; laptop only, a few CPU-hours.
- Referee: SUPPORTED. Open at this amplitude range and temperature ratio, and a slow drive probes the adiabatic coefficient. `lab/scouting/reviews/2026-12-02-referee-frequency-shift-r1.md`.

### P2. Does the damping of an ion-acoustic wave at T_e/T_i = 10 and k lambda_De = 0.3 stop at the amplitude where the ion bounce frequency reaches the linear Landau rate, as O'Neil's criterion predicts?

- Interest: medium. It says up to what amplitude the linear damping rate holds, which reduced models of ion-acoustic turbulence assume; the answer sharpens a picture the field already has.
- Relevance: medium. O'Neil (1965) set the criterion for electron waves; for ion-acoustic waves with Boltzmann electrons it is used, not measured, and the coefficient in omega_b ~ |gamma_L| is not known to better than a factor of order one.
- Tractability: medium. The same 1D1V ion Vlasov solver as P1, which the lab would write in a stretch. The predicted threshold sits near e phi / T_e = (|gamma_L| / omega_pi)^2 / (k lambda_De)^2, about 5e-4 for |gamma_L| / omega_pi = 0.007, where the trapping width is about 0.045 c_s: the velocity grid needs nv = 1024 over [-2.5, 2.5] c_s to resolve it, and t_end = 2000 / omega_pi stays before the recurrence time near 4300 / omega_pi. The main risk is a threshold that is a smooth crossover with no sharp amplitude to measure.
- First stretch: write a 1D1V Vlasov solver for ions with Boltzmann electrons, reproduce the linear Landau rate at k lambda_De = 0.3 and T_e/T_i = 10, then run four amplitudes from e phi / T_e = 1e-4 to 3e-3, across the predicted threshold near 5e-4, and fit the damping of each; laptop only, a few CPU-hours.
- Referee: SUPPORTED. The criterion is known in form but its coefficient for ion-acoustic waves is untried, and the amplitude scan answers it. `lab/scouting/reviews/2026-12-02-referee-damping-threshold-r1.md`.

### P3. Does an ion-acoustic wave at T_e/T_i = 10 driven to e phi / T_e = 0.1 break up into ion holes within 1000 / omega_pi in 1D, or settle into a steady BGK wave?

- Interest: medium. Ion holes would carry momentum and heat ions in a way a steady wave does not; it matters for the ion heating the group's turbulence runs see.
- Relevance: medium. The trapped-particle sideband instability is well known for electron waves (Kruer et al. 1969; Brunner and Valeo 2004); for ion-acoustic waves at this temperature ratio only scattered runs exist (Hutchinson 2017).
- Tractability: medium. The same solver, in a box of several wavelengths so that sidebands fit, which takes the A100 at about 2 GPU-hours a run. The main risk is that the answer depends on the box length and the drive.
- First stretch: one run in a box of eight wavelengths at e phi / T_e = 0.1 to t = 1000 / omega_pi, looking for sideband growth in the spectrum; one A100 run, about 2 GPU-hours.
- Referee: INCONCLUSIVE. Whether 1D breakup happens depends on the drive and the box length, which the question does not fix. `lab/scouting/reviews/2026-12-02-referee-ion-holes-r1.md`.

## Recommendation

P1. Its answer matters either way to the Brillouin saturation models, and its first stretch builds the solver that P2 and P3 also need. P2 is the safer start if a clean, fast paper matters more than reach.

## Also seen

- The fluid nonlinear frequency shift of ion-acoustic waves from harmonic generation: known in closed form, it scales as the amplitude squared (Cohen et al. 1997).
- Ion-acoustic solitons in the Korteweg-de Vries limit: answered decades ago, and not kinetic.
- Trapped-ion effects on Brillouin scattering in ICF hohlraums: needs 2D laser-plasma codes the lab doesn't have.

## Sources

- O'Neil, Phys. Fluids 8, 2255 (1965): the trapping criterion and the end of Landau damping.
- Morales and O'Neil, Phys. Rev. Lett. 28, 417 (1972): the trapped-particle frequency shift, sudden excitation.
- Dewar, Phys. Fluids 15, 712 (1972): the shift for a slowly growing wave.
- Kruer, Dawson and Sudan, Phys. Rev. Lett. 23, 838 (1969): the trapped-particle sideband instability.
- Schamel, Phys. Rep. 140, 161 (1986): ion holes and BGK waves.
- Cohen, Lasinski, Langdon and Williams, Phys. Plasmas 4, 956 (1997): resonantly driven nonlinear ion waves and their fluid shift.
- Brunner and Valeo, Phys. Rev. Lett. 93, 145003 (2004): sideband bursting in driven waves.
- Berger, Brunner, Chapman, Divol, Still and Valeo, Phys. Plasmas 20, 032107 (2013): kinetic shifts of driven ion-acoustic waves in Vlasov runs.
- Chapman, Berger, Brunner and Williams, Phys. Rev. Lett. 110, 195004 (2013): ion-acoustic waves in multi-species plasmas.
- Hutchinson, Phys. Plasmas 24, 055601 (2017): a review of phase-space holes.
EOF

review() { # review <topic> <request> <report>
  dated > "lab/scouting/reviews/$(day 2026-12-02)-referee-$1-r1.md" <<EOF
## Request

$2

## Report

$3
EOF
}

review frequency-shift \
"Round 1 of 2. Is this problem open, and would the attack answer it rather than the setup? Question: does the trapped-ion frequency shift of a slowly driven ion-acoustic wave at T_e/T_i = 10 and k lambda_De = 0.3 scale as the square root of its amplitude, with the coefficient of adiabatic trapping theory, from e phi / T_e = 0.003 to 0.03? Regime: single-species hydrogen, Boltzmann electrons, 1D1V. Attack: drive the wave slowly to each amplitude with an external potential, switch the drive off, and measure the frequency against the linear one in an ion Vlasov solver." \
"VERDICT: SUPPORTED
Round: 1
Judged: whether the scaling and coefficient of the trapped-ion frequency shift of a slowly driven ion-acoustic wave are open at T_e/T_i = 10, and whether a driven Vlasov run would measure them.
Premise: open. Dewar (1972) gives the adiabatic coefficient; Berger et al. (2013) report driven-wave shifts at other parameters, not a scan of this range.
What the setup forces: nothing found, as long as the drive switches off before the measurement.
Regime: omega_b / |gamma_L| from about 2 to 7 over the range, so trapping dominates throughout.
Control and null: the linear frequency from the same solver at e phi / T_e = 1e-4.
Other explanations: the fluid shift, which scales as amplitude squared and stays below the kinetic one in this range.
Novelty: a measured coefficient at this temperature ratio.
References checked: Dewar 1972 and Berger et al. 2013, by their abstracts and results sections.
For the PI: open and answerable; the drive's switch-off is the step to get right."

review damping-threshold \
"Round 1 of 2. Is this problem open, and would the attack answer it rather than the setup? Question: does the damping of an ion-acoustic wave at T_e/T_i = 10 and k lambda_De = 0.3 stop at the amplitude where the ion bounce frequency reaches the linear Landau rate, as O'Neil's criterion predicts? Regime: single-species hydrogen, Boltzmann electrons, 1D1V. Attack: an ion Vlasov solver, four initial amplitudes from e phi / T_e = 1e-4 to 3e-3, and the damping of each fitted." \
"VERDICT: SUPPORTED
Round: 1
Judged: whether the trapping threshold for the end of Landau damping of an ion-acoustic wave at T_e/T_i = 10 has been measured, and whether an amplitude scan in an ion Vlasov solver would measure it.
Premise: open in its coefficient. O'Neil (1965) gives the criterion for electron waves; for ion-acoustic waves it is assumed in models, not measured.
What the setup forces: nothing found; the initial amplitude does not fix the late-time damping.
Regime: the scan spans omega_b / |gamma_L| from about 0.4 to 2.3, across the criterion.
Control and null: the linear rate at the smallest amplitude.
Other explanations: velocity recurrence, if the run ends past 2 pi / (k dv).
Novelty: the coefficient of the criterion for ion-acoustic waves.
References checked: O'Neil 1965, by its abstract and the criterion in its text.
For the PI: open and answerable; keep the runs before the recurrence time."

review ion-holes \
"Round 1 of 2. Is this problem open, and would the attack answer it rather than the setup? Question: does an ion-acoustic wave at T_e/T_i = 10 driven to e phi / T_e = 0.1 break up into ion holes within 1000 / omega_pi in 1D, or settle into a steady BGK wave? Regime: single-species hydrogen, Boltzmann electrons, 1D1V. Attack: one ion Vlasov run in a box of eight wavelengths, looking for sideband growth in the spectrum." \
"VERDICT: INCONCLUSIVE
Round: 1
Judged: whether 1D breakup of a large driven ion-acoustic wave into ion holes is open, and whether one run in a box of eight wavelengths would settle it.
Premise: partly open. The sideband instability is known for electron waves (Kruer et al. 1969); for ion-acoustic waves the runs are scattered.
What the setup forces: the box length sets which sidebands fit, and the drive sets the trapped population, so one run cannot separate the physics from the setup.
Regime: omega_b / omega about 0.3, well into trapping.
Control and null: none proposed.
Other explanations: a breakup forced by the drive's switch-off.
Novelty: unclear until the box length and the drive are fixed.
References checked: Kruer et al. 1969 and Hutchinson 2017, by their abstracts.
For the PI: worth asking only with the box length and the drive fixed in the question."

commit_at "2026-12-02T17:00:00Z" "scouting: nonlinear ion-acoustic waves and ion trapping"
story_link lab/scouting/2026-12-02-ion-trapping.md
