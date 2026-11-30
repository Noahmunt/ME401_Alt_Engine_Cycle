# Alternative Engine Cycles for Passenger Automobiles — Engineering Analysis Project

**ME 401: Engineering Systems and Applications — Track D, Thermodynamic Cycle Comparison**
Collin Bushee · Noah Munt · Boise State University · Fall 2026

---

## Project Overview

This repository documents a feasibility study of two alternative thermodynamic cycles — the **regenerative Brayton** (gas turbine) and the **Stirling** (external combustion) — as replacements for the spark-ignition **Otto** engine in a small-to-midsize passenger sedan.

The Otto cycle has dominated consumer automobiles since their introduction because it is simple, cheap to produce, and durable. Brayton and Stirling engines have higher theoretical efficiency, and both reached automotive prototype stage (Chrysler Turbine Car, NASA/DOE AGT101, NASA/MTI Automotive Stirling Engine Mod II), but neither entered the market. Advances in materials, manufacturing, and computational analysis make it worth asking whether the limits that held them back still apply.

The project is structured around a central engineering question: **can a regenerative Brayton or Stirling engine deliver lower fuel cost per unit of shaft energy than a modern Otto engine**, at a common power target and under realistic material and component limits?

---

## Scope and Fixed Decisions

| Item | Decision |
|------|----------|
| Vehicle | Small-to-midsize sedan, direct drive (no transmission modeled) |
| Power target | 60 kW, common to all cycles (NASA Mod II Stirling made 62.3 kW) |
| Cycles | Otto (baseline / control), regenerative Brayton, Stirling |
| Comparison metric | Fuel-only cost per unit shaft energy; CO₂ not included |
| Fuel | Any fuel allowed; Stirling burns fuel externally and may use CNG, etc. |
| Baseline data | ~10-year-old U.S. production engines, EPA engine maps |
| Software | MATLAB (Stirling), MATLAB/Python (Otto, Brayton) |

Scope history: the original proposal also included a Diesel control. It was dropped to keep one common set of constraints across three cycles.

---

## Cycles and Models

| Cycle | Role | Model | Lead |
|-------|------|-------|------|
| Otto | Baseline / control | Efficiency at target power from EPA engine data (2018 Toyota 2.5L A25A-FKS, 2014 Mazda 2.0L Skyactiv, 2013 Chevrolet 2.5L Ecotec), with the air-standard Otto efficiency as the ideal bound | Noah Munt |
| Brayton | Alternative | Closed-form regenerative Brayton with compressor, turbine, and regenerator losses; sweeps pressure ratio and turbine inlet temperature under material limits | Noah Munt |
| Stirling | Alternative | Schmidt (isothermal) analysis with a regenerator-effectiveness loss, sized to 60 kW; sweeps swept-volume ratio and dead volumes; validated against NASA GPU-3 data | Collin Bushee |

Model descriptions, governing equations, inputs and outputs are in [`project_log/artifacts/`](project_log/artifacts/).

---

## Summary of Findings

| Cycle | Modeled efficiency | Real-world reference |
|-------|-------------------|----------------------|
| Otto | 40 % | Baseline engines (EPA data) |
| Regenerative Brayton | 45 % | AGT101 design goal: 46.8 % |
| Stirling | 58.5 % | Mod II measured: 38.5 % |

- Both alternative cycles beat the Otto benchmark on paper.
- The Brayton and Stirling models leave out losses that are hard to model, such as friction and turbine blade gap loss. The Stirling Schmidt result is an upper bound: the gap between 58.5 % modeled and 38.5 % measured on the Mod II shows how much those losses matter.
- Engine performance is often limited by materials (allowable hot-side temperature), not by the cycle itself.

See [`deliverables/`](deliverables/) for the full report and presentation.

---

## Repository Structure

```
.
├── README.md
├── LICENSE
├── deliverables/            Final report and presentation (PDF)
├── meta/
│   └── reflections.md       Cross-session reflections (filled in manually)
└── project_log/
    ├── intent.txt           Running timestamped work log (filled in manually)
    ├── AI-prompts-log.md    Full record of AI prompts (filled in manually)
    ├── completed_logs/      Dated intended-path and session logs (filled in manually)
    ├── templates/           Blank log templates
    ├── artifacts/           Context file, spec table, system map, model notes, sources
    └── scripts/             MATLAB / Python models
```

---

## Process Logging

All process documentation follows the course Open Science Process templates in [`project_log/templates/`](project_log/templates/):

- **Intended path** — written at the start of each session: goal, planned blocks, assumptions, what is out of scope.
- **Session log** — written at the end of each session: planned vs. actual, surprises, AI prompts used, open questions.
- **Seaside chat** — weekly roll-up across sessions.
- **AI prompts log** — every AI prompt with its context and intent.

---

## Notes on AI-Assisted Development

This project used AI assistance (Claude) for scoping, literature gathering, equation structuring, MATLAB figure generation, and code scaffolding. AI was given a system map, assumptions, governing equations, and pseudocode, and asked to implement one section at a time. All equations, assumptions, and results were reviewed, understood, and verified by the authors, and the Stirling model was validated against published GPU-3 data. The full AI prompt record is in [`project_log/AI-prompts-log.md`](project_log/AI-prompts-log.md).

---

## Key References

- Martini, W. R. (1983). *Stirling Engine Design Manual*, NASA CR-168088. https://ntrs.nasa.gov/citations/19830022057
- Nightingale, N. P. (1986). *Automotive Stirling Engine Mod II Design Report*, NASA CR-175106. https://ntrs.nasa.gov/citations/19880002196
- Urieli, I. *Stirling Cycle Machine Analysis*. https://people.ohio.edu/urieli/stirling/
- Strauss, J. M. & Dobson, R. T. (2010). GPU-3 Stirling engine data, *J. Energy in Southern Africa* 21(2). https://scielo.org.za/pdf/jesa/v21n2/03.pdf
- U.S. EPA. Complete engine ALPHA maps. https://www.epa.gov/vehicle-and-fuel-emissions-testing/combining-data-complete-engine-alpha-maps
- U.S. DOE AFDC. Alternative Fuel Price Report, July 2026. https://afdc.energy.gov/files/u/publication/alternative-fuel-price-report-july-2026

Full source list: [`project_log/artifacts/research-sources.md`](project_log/artifacts/research-sources.md).

---

## License

MIT — see [LICENSE](LICENSE).
