# Scripts

Computational models for the cycle comparison. Each script defines all constants in a header block with units and a source or `ASSUMPTION` flag.

| File | Cycle | What it does | Status |
|------|-------|--------------|--------|
| `otto_baseline.m` / `.py` | Otto | Efficiency at the 60 kW target from EPA engine data; air-standard Otto bound | |
| `brayton_regen.m` / `.py` | Brayton | Regenerative Brayton with component losses; pressure ratio and TIT sweep | |
| `stirling_schmidt_optimizer.m` | Stirling | Schmidt analysis + regenerator loss, sized to 60 kW, geometry sweep, sensitivity studies | |
| `fuel_cost_comparison.m` / `.py` | All | Converts each cycle's fuel-to-shaft efficiency into fuel cost per unit energy | |

## Superseded (kept as cross-checks)

| File | What it is |
|------|------------|
| `stirling_adiabatic_optimizer.m` | Ideal adiabatic (RK4) Stirling optimizer, fixed power, Pareto front + size cap |
| `stirling_simple_optimizer.m` | Adiabatic + heater/cooler ΔT, regenerator and pumping losses; sweeps lengths and rpm |
