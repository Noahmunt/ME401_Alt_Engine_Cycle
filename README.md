# Alternative Engine Cycle Viability in Automotive Applications — Engineering Analysis Project

**ME 401: Engineering Systems and Applications, Track D (Thermodynamic Cycle Comparison)**

Collin Bushee and Noah Munt · Boise State University · Fall 2026

---
## Project Overview

This repository documents the engineering analysis of two alternative heat engine cycles, the **regenerative Brayton cycle** (gas turbine) and the **Stirling cycle** (external combustion), as replacements for the **Otto cycle** in a midsize passenger sedan.

With rising fuel prices, it has become increasingly important to research how vital transportation can be made more affordable and more efficient for the consumer. The Otto cycle has dominated the consumer automotive industry since the introduction of the automobile, due to its ease of production, simplicity, and durability. Both the Brayton and Stirling cycles have a higher theoretical efficiency, and both reached the prototype stage in cars (the Chrysler Turbine Car, the Garrett/Ford AGT101, and the NASA/MTI Mod II Stirling), but neither entered production. With advances in manufacturing, computational analysis, and material technology, it is worth asking whether the limits that held them back still apply.

The project is structured around a central engineering question: **can a regenerative Brayton or Stirling engine provide sufficient efficiency and fuel cost per mile when compared to a modern Otto engine**, given real limits on turbine and heater materials, regenerator effectiveness, and engine size?

Each cycle was modeled in MATLAB at a common shaft power of 60 kW. The Otto cycle was fixed at the 40% peak brake efficiency of the 2018 Toyota A25A-FKS 2.5 L engine and served as the baseline. The Brayton cycle was optimized over pressure ratio, turbine inlet temperature, and regenerator effectiveness under a 1400 K metal turbine limit. The Stirling cycle was optimized over its swept and heat exchanger volumes using a Schmidt (isothermal) analysis with a regenerator loss added, and was validated against published GPU-3 engine data. Efficiencies were then turned into fuel cost per mile and per year using July 2026 national average fuel prices, and each model was checked against the best real engine of its type.

| Cycle | Model efficiency | Real engine benchmark | Cost per mile (gasoline) |
|-------|------------------|-----------------------|--------------------------|
| Otto (baseline) | 40.0% (measured) | Toyota A25A-FKS, EPA benchmark | 12.1¢ |
| Regenerative Brayton | 45.2% | AGT101 design goal, 46.8% | 10.7¢ |
| Stirling | 58.5% | Mod II measured, 38.5% | 8.3¢ (model), 12.6¢ (Mod II) |

The Brayton model sat within 1.6 points of the AGT101, while the Stirling model overpredicted the real Mod II by 20 points. The Brayton advantage disappears with a regenerator effectiveness of about 0.88 or a turbine inlet temperature of about 1230 K. Based on these results, it is recommended that the Otto cycle remain the engine of choice for now, with natural gas fuel offering an immediate saving of about $321 per year. The Brayton and Stirling cycles remain strong candidates for the future, most likely first as steady power generators in a hybrid car.

The full report and presentation are in [`deliverables/`](deliverables/).

---
## Purpose of This Repository

This repository holds the code and process documentation behind the final report, so that every result can be traced back to its inputs and assumptions.

| Folder | Contents |
|--------|----------|
| [`deliverables/`](deliverables/) | Final report and presentation (PDF) |
| [`project_log/scripts/`](project_log/scripts/) | MATLAB models (every input is set in `project_inputs.m`, and `main.m` runs every file in order) |
| [`project_log/completed_logs/`](project_log/completed_logs/) | AI documentation logs from the course documenter tool (session check-in, one input log per AI use with intent and reflection, and check-out) |

Before any results were used, each model was checked against a case with a known answer. The Otto and Brayton models were checked against hand calculations, and the Stirling model was checked against the Schmidt analysis of the GPU-3 engine published by Urieli. Every check agreed to within 0.2%.

---
## Notes on AI-Assisted Development

This project was developed using AI assistance (Anthropic's Claude) for finding and summarizing sources, explaining the Schmidt and ideal adiabatic Stirling models, turning the team's pseudocode into MATLAB code and debugging it, generating figures, and drafting the report from the team's outline, worksheets, presentation, and model results. AI was given a system map, assumptions, governing equations, and pseudocode, and was asked to implement one section at a time. All equations, assumptions, and results were reviewed, understood, and verified by the authors, and the main numerical results come from the MATLAB code and its validation cases. The record of AI use is in [`project_log/completed_logs/`](project_log/completed_logs/). These logs were written after the project work was done, as a reflection on how AI was used, and not in real time. Files starting `session_20261129_225831` are Collin's, and files starting `session_20261129_232641` are Noah's.
