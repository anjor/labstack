#!/usr/bin/env bash
# Moves study 01-ia-trapping from trapping-study.sh into its letter.
# Usage: trapping-letter.sh section-1 | drafted
#
# section-1: session 1 on 1 December wrote the letter's argument, which Dana
# signed off at a check-in that afternoon. Session 2 on 2 December drafted the
# title, the abstract and section 1 in papers/trapping-letter/letter.md. Section
# 1 calls the fall in the rate "nonlinear Landau damping" and quotes the rate at
# e phi / T_e = 0.1 without its bounce frequency. Dana's comments on section 1
# wait on the front page.
#
# drafted: as section-1, then a check-in on 2 December turned Dana's two
# comments into review rules R1 and R2, and session 3 revised section 1 and
# drafted sections 2 to 4 and the figure. Section 3 gives the rate at
# e phi / T_e = 0.1 as -0.00985. Its run, IA-A04, gives -0.009115 in
# runs/IA-A04/fit.txt: the letter is 8% off. Everything else matches its run.
#
# Run it after lab-no-studies.sh and trapping-study.sh, in the same folder.
set -euo pipefail

stage="${1:?usage: trapping-letter.sh section-1 | drafted}"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

commit_at() { # commit_at <ISO date> <message>
  git add -A
  GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

study=studies/01-ia-trapping
paper="$study/papers/trapping-letter"
mkdir -p "$paper"

assignment() {
  cat <<'EOF'
- Goal: a letter to Physics of Plasmas on the trapping result, from claims C1 and C2
- Done when: the letter is ready for Dana to read
- Compute budget: laptop CPU, 1 hour
- Agent budget: 5 sessions
- Check in: Friday 4 December
EOF
}

# Session 1, 1 December: the argument, and its sign-off.

cat > "$paper/argument.md" <<'EOF'
# Argument: trapping letter

For Physics of Plasmas, as a letter.

## What the letter shows

Trapping lowers the ion-acoustic damping rate below linear Landau theory at
moderate amplitude: to 0.63 of the linear rate at e phi / T_e = 0.1, at
T_e/T_i = 10 and k lambda_De = 0.3.

## Claims, in order

1. C1. Up to e phi / T_e = 0.03 the runs recover the linear Landau rate within
   1%. Evidence: IA-A01, IA-A02, `code/fit_rate.py`, `derivations/linear_rate.py`.
   Figure 1, the two left points. Builds on the weak-damping Landau rate in
   `lab/known-results.md` (Chen, section 7.6).
2. C2. At e phi / T_e = 0.1 trapping lowers the rate to 0.63 of the linear rate.
   Evidence: IA-A03, IA-A04, `code/fit_rate.py`, `code/bounce.py`. Figure 1.
   Departs from linear theory once omega_b exceeds |gamma|, as O'Neil (1965)
   predicts for trapping.

## What the letter does not claim

- A scaling of the rate with amplitude. Four amplitudes do not fix one.
- Anything at T_e/T_i other than 10.

Signed off at the check-in of 2026-12-01.
EOF

cat > "$study/journal/2026-12-01.md" <<'EOF'
# 1 December 2026

## 10:00 Session 1 of 5

Picks up the letter.

## 10:05 Letter: intent

Intent: write the argument for the letter from claims C1 and C2, and ask Dana to sign it off before any text.

## 11:30 Letter: result

Result: the argument is in `papers/trapping-letter/argument.md`. Asked Dana to sign it off.

## 16:00 Check-in

Record: `check-ins/2026-12-01.md`. Calls: the argument for the trapping letter signed off. Assignment: unchanged.
EOF

cat > "$study/check-ins/2026-12-01.md" <<'EOF'
# Check-in, 1 December 2026

## Check-in

### Decisions

- The argument for the trapping letter, `papers/trapping-letter/argument.md`: signed off.

### Assignment

Unchanged.
EOF

cat > "$study/STATE.md" <<EOF
# 01-ia-trapping

## Open threads

- Letter: argument signed off at the check-in of 1 December, \`papers/trapping-letter/argument.md\`. Next: draft the title, the abstract and section 1.

## Assignment

$(assignment)

## Waiting for the PI

None.

## Runs in flight

None.
EOF

commit_at "2026-12-01T16:00:00Z" "01-ia-trapping: argument for the letter, signed off"

# Session 2, 2 December morning: title, abstract and section 1.

letter_head() {
  cat <<'EOF'
# Trapping lowers ion-acoustic Landau damping at moderate amplitude

D. Okafor and the ion-acoustic group. Letter for Physics of Plasmas.

## Abstract

We measure the damping rate of one ion-acoustic wave at T_e/T_i = 10 and
k lambda_De = 0.3 in 1D1V Vlasov runs. Up to e phi / T_e = 0.03 the rate matches
linear Landau theory within 1% [IA-A01, IA-A02]. At e phi / T_e = 0.1 it falls to
0.63 of the linear rate [IA-A04].
EOF
}

references() {
  cat <<'EOF'
## References

- F. F. Chen, Introduction to Plasma Physics and Controlled Fusion, 3rd ed. (Springer, 2016), section 7.6.
- T. O'Neil, Phys. Fluids 8, 2255 (1965).
EOF
}

{
  letter_head
  cat <<'EOF'

## 1. Introduction

Nonlinear Landau damping lowers the ion-acoustic damping rate below the linear
rate once e phi / T_e reaches 0.05. Turbulence models of collisionless plasmas
damp ion-acoustic modes at the linear Landau rate at every amplitude. At
T_e/T_i = 10 and k lambda_De = 0.3 that rate is gamma / omega_pi = -0.0146
[derivations/linear_rate.py]. Ions trapped in the wave bounce at
omega_b / omega_pi = k lambda_De (e phi / T_e)^(1/2) [code/bounce.py], and once
omega_b exceeds |gamma| they flatten the distribution at the phase velocity
(O'Neil 1965). We measure how far the rate falls at the amplitudes our
turbulence runs reach. At e phi / T_e = 0.1 we find gamma / omega_pi =
-0.00912 ± 0.0001 [IA-A04], 0.63 of the linear rate.

EOF
  references
} > "$paper/letter.md"

cat > "$study/journal/2026-12-02.md" <<'EOF'
# 2 December 2026

## 09:00 Session 2 of 5

Picks up the letter.

## 09:05 Letter: intent

Intent: draft the title, the abstract and section 1 from the signed-off argument, in the house style.

## 10:40 Letter: result

Result: title, abstract and section 1 in `papers/trapping-letter/letter.md`. Asked Dana for comments on section 1 before section 2.
EOF

cat > "$study/STATE.md" <<EOF
# 01-ia-trapping

## Open threads

- Letter: argument signed off at the check-in of 1 December, \`papers/trapping-letter/argument.md\`. Title, abstract and section 1 drafted in \`papers/trapping-letter/letter.md\`. Next: section 2, the runs and the linear check.

## Assignment

$(assignment)

## Waiting for the PI

- Comments on section 1 of the letter? Best reading meanwhile: section 2 goes on in the same style. Blocks: nothing.

## Runs in flight

None.
EOF

commit_at "2026-12-02T10:45:00Z" "01-ia-trapping: letter, section 1"

[ "$stage" = section-1 ] && exit 0

# The check-in of 2 December: Dana's comments on section 1.

cat > "$paper/review-rules.md" <<'EOF'
# Review rules: trapping letter

R1. Call the fall in the rate trapping, everywhere in the letter, and never nonlinear Landau damping. From the check-in of 2026-12-02: "Don't call it nonlinear Landau damping. It's trapping, so say trapping."

R2. Give the bounce frequency next to every rate at finite amplitude, so a reader can set omega_b against gamma. From the check-in of 2026-12-02: "Put the bounce frequency next to every finite-amplitude rate."
EOF

cat > "$study/check-ins/2026-12-02.md" <<'EOF'
# Check-in, 2 December 2026

## Check-in

### Decisions

- Section 1 of the trapping letter: call the fall in the rate trapping, never nonlinear Landau damping. Review rule R1.
- Section 1 of the trapping letter: give the bounce frequency next to every finite-amplitude rate. Review rule R2.

### Assignment

Unchanged.
EOF

cat >> "$study/journal/2026-12-02.md" <<'EOF'

## 14:00 Check-in

Record: `check-ins/2026-12-02.md`. Calls: Dana's two comments on section 1, as review rules R1 and R2 in `papers/trapping-letter/review-rules.md`. Assignment: unchanged.
EOF

commit_at "2026-12-02T14:00:00Z" "01-ia-trapping: check-in, 2 December"

# Session 3, 2 December afternoon: section 1 revised, sections 2 to 4 and the
# figure. Section 3 gives the IA-A04 rate as -0.00985; its run gives -0.009115.

{
  letter_head
  cat <<'EOF'

## 1. Introduction

Trapping lowers the ion-acoustic damping rate below the linear rate once
e phi / T_e reaches 0.05. Turbulence models of collisionless plasmas damp
ion-acoustic modes at the linear Landau rate at every amplitude. At
T_e/T_i = 10 and k lambda_De = 0.3 that rate is gamma / omega_pi = -0.0146
[derivations/linear_rate.py]. Ions trapped in the wave bounce at
omega_b / omega_pi = k lambda_De (e phi / T_e)^(1/2) [code/bounce.py], and once
omega_b exceeds |gamma| they flatten the distribution at the phase velocity
(O'Neil 1965). We measure how far trapping lowers the rate at the amplitudes our
turbulence runs reach. At e phi / T_e = 0.1, where omega_b / omega_pi = 0.0949
[code/bounce.py], the rate falls to 0.63 of the linear rate [IA-A04].

## 2. Runs and the linear check

At small amplitude our runs recover the linear Landau rate within 1%. We run
vlasov1d with kinetic ions and electrons, m_i / m_e = 1836, T_e/T_i = 10 and
k lambda_De = 0.3, on 64 points in x, 512 ion and 256 electron velocity points,
with a time step of 0.05 / omega_pi to t omega_pi = 120 [configs/IA-A01.yaml].
Each run starts from one mode at e phi / T_e = 0.01, 0.03, 0.05 or 0.1
[IA-A01 to IA-A04]. We fit the rate to the peaks of the field energy, whose
logarithm falls with slope 2 gamma [code/fit_rate.py]. At e phi / T_e = 0.01,
where omega_b / omega_pi = 0.0300 [code/bounce.py], the rate is
gamma / omega_pi = -0.0146 ± 0.0001 [IA-A01]. At 0.03, where
omega_b / omega_pi = 0.0520 [code/bounce.py], it is -0.0145 ± 0.0001 [IA-A02].
Both lie within 1% of the linear rate, -0.0146 [derivations/linear_rate.py].

## 3. The rate at finite amplitude

Above e phi / T_e = 0.03 trapping lowers the rate, to 0.63 of the linear rate at
0.1. At e phi / T_e = 0.05, where omega_b / omega_pi = 0.0671 [code/bounce.py],
the rate is gamma / omega_pi = -0.0121 ± 0.0001 [IA-A03]. At 0.1, where
omega_b / omega_pi = 0.0949 [code/bounce.py], it is -0.00985 ± 0.0001 [IA-A04].
Figure 1 shows |gamma| against amplitude, with the linear rate as a dashed line.
The bounce frequency there is ten times |gamma|, so trapped ions flatten the
distribution at the phase velocity well before the wave damps.

![Figure 1. Damping rate |gamma| / omega_pi against e phi / T_e, from runs IA-A01 to IA-A04 [code/fit_rate.py]. Dashed: the linear Landau rate [derivations/linear_rate.py].](fig-rate.svg)

## 4. Conclusion

Trapping lowers the ion-acoustic damping rate to 0.63 of the linear rate at
e phi / T_e = 0.1, T_e/T_i = 10 and k lambda_De = 0.3 [IA-A04]. Turbulence runs
that reach this amplitude and damp at the linear rate overstate the damping by a
factor of 1.6 [code/fit_rate.py].

EOF
  references
} > "$paper/letter.md"

cat > "$paper/fig-rate.svg" <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" width="340" height="220" viewBox="0 0 340 220">
  <rect width="340" height="220" fill="white"/>
  <line x1="50" y1="190" x2="310" y2="190" stroke="black"/>
  <line x1="50" y1="190" x2="50" y2="20" stroke="black"/>
  <text x="180" y="212" font-size="11" text-anchor="middle">e phi / T_e</text>
  <text x="14" y="105" font-size="11" text-anchor="middle" transform="rotate(-90 14 105)">|gamma| / omega_pi</text>
  <text x="50" y="203" font-size="9" text-anchor="middle">0</text>
  <text x="300" y="203" font-size="9" text-anchor="middle">0.1</text>
  <text x="44" y="193" font-size="9" text-anchor="end">0</text>
  <text x="44" y="43" font-size="9" text-anchor="end">0.015</text>
  <line x1="50" y1="44.5" x2="310" y2="44.5" stroke="gray" stroke-dasharray="5,4"/>
  <circle cx="75" cy="44.5" r="3.5" fill="black"/>
  <circle cx="125" cy="45.3" r="3.5" fill="black"/>
  <circle cx="175" cy="68.6" r="3.5" fill="black"/>
  <circle cx="300" cy="98.9" r="3.5" fill="black"/>
</svg>
EOF

cat >> "$study/journal/2026-12-02.md" <<'EOF'

## 15:00 Session 3 of 5

Picks up the letter, under review rules R1 and R2.

## 15:05 Letter: intent

Intent: revise section 1 under R1 and R2, then draft sections 2 to 4 and the figure.

## 18:20 Letter: result

Result: section 1 revised. Sections 2 to 4 and `papers/trapping-letter/fig-rate.svg` drafted in `papers/trapping-letter/letter.md`. R1: the letter says trapping throughout. R2: each rate at finite amplitude has its omega_b beside it.
EOF

cat > "$study/STATE.md" <<EOF
# 01-ia-trapping

## Open threads

- Letter: sections 1 to 4 and the figure drafted in \`papers/trapping-letter/letter.md\`, under review rules R1 and R2. Next: get the letter ready for Dana to read.

## Assignment

$(assignment)

## Waiting for the PI

None.

## Runs in flight

None.
EOF

commit_at "2026-12-02T18:30:00Z" "01-ia-trapping: letter, sections 2 to 4"
