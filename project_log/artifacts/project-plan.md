# Project Plan

## Steps and Time Estimates

| # | Step | Estimate (h) |
|---|------|--------------|
| 1 | Research / background reading | 4 |
| 2 | Constraint identification and scope narrowing | 1 |
| 3 | Data collection / literature review | 4 |
| 4 | Model planning | 2 |
| 5 | Model refining / additions | 3 |
| 6 | Analysis / plotting results | 4 |
| 7 | Writing the report | 6 |
| 8 | Figures / diagrams | 1 |

## Milestones

| Date | Milestone |
|------|-----------|
| Mon 11/2 | Background research done; scope fixed (vehicle class, power target, fuel, operating conditions) |
| Tue 11/3 (WS3) | Updated system map, assumptions list, governing equations, pseudocode |
| Thu 11/5 (WS4) | Claude context file written; data and literature collected |
| Sat 11/7 – Sun 11/8 | Buffer |
| Tue 11/10 | Ideal-cycle models running |
| Thu 11/12 | Real-cycle losses added; results checked against literature |
| Fri 11/13 | Parametric and sensitivity studies run; model frozen |
| Sat 11/14 – Sun 11/15 | Buffer |
| Mon 11/16 | All figures done; AI documentation up to date |
| Tue 11/17 (WS5) | Full report draft; presentation planning worksheet |
| Wed 11/18 | Buffer: final edits, proofreading, push GitHub repo |
| Thu 11/19 | Final report, GitHub repo, AI documentation submitted |
| Mon 11/30 | Presentation slides done and rehearsed |
| 12/1 – 12/10 | Presentations |

## Challenges and Mitigations

| Challenge | Mitigation |
|-----------|------------|
| Limited automotive data for Stirling and Brayton engines | Use published prototype and gas-turbine test-car data; state every assumption where data is missing |
| Ideal-cycle results overstate Stirling and Brayton efficiency | Add regenerator effectiveness, compressor/turbine efficiencies, HX losses; check against literature; account for material limits |
| Scope creep from modeling multiple cycles | One common set of constraints |
| Learning thermodynamic property tools in Python/MATLAB | Start with air-standard constant specific heats; add variable properties only if time allows |
