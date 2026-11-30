# MATLAB Scripts

Run `main.m`. It calls every file below in order and makes every figure in the report.

- To change a number (power, temperatures, fuel prices, sweep ranges), edit `project_inputs.m`.
- To change an equation, edit that cycle's file.

| File | What it does |
|------|--------------|
| `project_inputs.m` | Every input, sweep range and assumption |
| `validate_models.m` | Checks each model against a known answer (hand calculations and the GPU-3 Schmidt case) |
| `otto_baseline.m` | Otto cycle baseline, fixed at the A25A-FKS peak efficiency (not optimized) |
| `brayton_cycle.m` | Regenerative Brayton cycle, optimized over pressure ratio, turbine inlet temperature and regenerator effectiveness |
| `brayton_point.m` | One Brayton cycle at a single operating point |
| `stirling_optimizer.m` | Stirling geometry sweep at fixed power |
| `schmidt_cycle.m` | One Schmidt (isothermal) analysis with regenerator loss |
| `summary_figures.m` | Main report figures: cost per mile range, annual savings, tornado and break-even map |
| `compare_cycles.m` | Fuel cost per mile and per year on gasoline, diesel and natural gas |
| `real_engine_benchmarks.m` | Models compared with the AGT101 and Mod II |
| `hot_end_breakeven.m` | Hot-end temperature each engine needs to match the gasoline Otto car |
| `ideal_vs_real.m` | Ideal cycle to model to measured engine, one figure per cycle |
| `regen_sensitivity.m` | Regenerator effectiveness from 0.88 to 0.98 for both cycles |
