% MAIN  ME 401 Project D - Otto vs Brayton vs Stirling for a passenger car.
%
%   Run this file. It calls one file per section:
%
%     project_inputs.m      every input, sweep range and assumption
%     otto_baseline.m       Otto cycle (baseline, not optimized)
%     brayton_cycle.m       regenerative Brayton (optimized)
%         brayton_point.m       one Brayton cycle
%     stirling_optimizer.m  Stirling geometry sweep (optimized)
%         schmidt_cycle.m       one Schmidt analysis
%     summary_figures.m     MAIN FIGURES: cost range, annual savings,
%                           tornado, break-even map
%     --- appendix ---
%     compare_cycles.m      fuel cost comparison (gasoline, diesel, natural gas)
%     real_engine_benchmarks.m  models vs AGT101 and Mod II
%     hot_end_breakeven.m   hot-end temperature to match the gasoline Otto
%     ideal_vs_real.m       ideal cycle -> model -> measured, per cycle
%     regen_sensitivity.m   regenerator effectiveness 0.88-0.98, both cycles
%     validate_models.m     checks against known answers
%
%   To change a number, edit project_inputs.m.
%   To change an equation, edit that cycle's file.

clear; clc; close all;

%% 1. INPUTS
in = project_inputs();

%% 2. CHECK THE MODELS AGAINST KNOWN ANSWERS
validate_models(in);

%% 3. OTTO BASELINE
otto = otto_baseline(in);

%% 4. BRAYTON
bray = brayton_cycle(in);

%% 5. STIRLING
stir = stirling_optimizer(in);

%% 6. SUMMARY FIGURES - the main comparison for the report
%     cost per mile range, annual savings, tornado, break-even map
sm = summary_figures(in, otto, bray, stir);

%% ---------------- APPENDIX: supporting figures --------------------

%% 7. COMPARE (cost tables, cost vs fuel price)
results = compare_cycles(in, otto, bray, stir);

%% 7b. MODELS VS REAL ENGINES (AGT101, Mod II)
bench = real_engine_benchmarks(in, otto, bray, stir);

%% 8. HOT-END TEMPERATURE NEEDED TO MATCH THE GASOLINE ENGINE
be = hot_end_breakeven(in, otto, bray, stir);

%% 9. IDEAL VS REAL, ONE FIGURE PER CYCLE
ivr = ideal_vs_real(in, otto, bray, stir, be);

%% 10. REGENERATOR EFFECTIVENESS SENSITIVITY (both cycles, 0.88 to 0.98)
rs = regen_sensitivity(in, otto, bray, stir);
