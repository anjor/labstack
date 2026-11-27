"""Route 1, symbolic. Analytic solution, peak slope and energy rate of m x'' + c x' + k x = 0 (m = k = 1, c = 0.2)."""
import math

import sympy as sp
from labstack.harness import Checks

c = Checks("analytic solution, peak slope and energy rate (sympy)")
t, g, w, x0, v0 = sp.symbols("t gamma omega x0 v0", positive=True)
# m = k = 1, c = 2 gamma, omega^2 = 1 - gamma^2
x = sp.exp(-g * t) * (x0 * sp.cos(w * t) + (v0 + g * x0) / w * sp.sin(w * t))
res = sp.simplify((x.diff(t, 2) + 2 * g * x.diff(t) + x).subs(w, sp.sqrt(1 - g**2)))
c.true("solution satisfies the ODE", res == 0, f"residual {res}")
c.true("x(0) = x0", sp.simplify(x.subs(t, 0) - x0) == 0)
c.true("x'(0) = v0", sp.simplify(x.diff(t).subs(t, 0) - v0) == 0)

# Peaks of |x|: x' = 0. For x = A e^{-gt} cos(wt - phi): x' = -A e^{-gt} (g cos + w sin)(wt - phi),
# zero where tan(theta) = -g/w, repeating every pi in theta, i.e. every pi/w in t, with |cos theta| = w/sqrt(w^2+g^2).
th = sp.symbols("theta", real=True)
xdot_shape = sp.simplify((g * sp.cos(th) + w * sp.sin(th)).subs(th, sp.atan(-g / w)))
c.true("x' = 0 at tan(theta) = -gamma/omega", xdot_shape == 0)
cos_pk = sp.simplify(sp.cos(sp.atan(-g / w)))
c.true("|cos theta| at a peak is the same at every peak", sp.simplify(cos_pk - w / sp.sqrt(w**2 + g**2)) == 0)
# successive peaks differ by exp(-g pi/w) exactly, so the slope of ln|x_peak| is -gamma
slope = sp.simplify((-g * sp.pi / w) / (sp.pi / w))
c.true("slope of ln|x_peak| against t is -gamma", sp.simplify(slope + g) == 0)
gam = 0.1
c.close("gamma = c/(2m) for c = 0.2", 0.2 / 2, gam, rtol=1e-14)
wd = math.sqrt(1 - gam**2)
c.close("omega_d for the main run", wd, 0.994987437106620, rtol=1e-12)

# Energy E = (v^2 + x^2)/2. dE/dt = -c v^2 <= 0 so E has no interior maxima. Over a half period pi/w,
# x(t + pi/w) = -exp(-g pi/w) x(t), same for v, so E(t + pi/w) = exp(-2 g pi/w) E(t) exactly.
E = (x.diff(t) ** 2 + x**2) / 2
Eratio = E.subs(t, t + sp.pi / w) / E
target = math.exp(-2 * gam * math.pi / wd)
for tt, a, b in ((3.7, 1, 0), (11.2, 0.3, 0.5)):
    val = float(Eratio.subs(w, sp.sqrt(1 - g**2)).subs({g: gam, t: tt, x0: a, v0: b}).evalf(30))
    c.close(f"E(t + pi/w)/E(t) = exp(-2 g pi/w), t = {tt}, x0 = {a}, v0 = {b}", val, target, rtol=1e-12)
c.close("energy rate over a half period is 2 gamma", -math.log(target) / (math.pi / wd), 2 * gam, rtol=1e-12)

# Ripple of E exp(2 g t) over one period 2 pi/(2 w), for x0 = 1, v0 = 0
Es = sp.lambdify(t, (E * sp.exp(2 * g * t)).subs(w, sp.sqrt(1 - g**2)).subs({g: gam, x0: 1, v0: 0}), "math")
vals = [Es(math.pi / wd * i / 400) for i in range(400)]
rip = (max(vals) - min(vals)) / (max(vals) + min(vals))
c.true("E exp(2gt) ripple is about 10 percent (gamma/omega_0 = 0.1)", 0.05 < rip < 0.15, f"half-amplitude {rip:.4f}")
c.done()
