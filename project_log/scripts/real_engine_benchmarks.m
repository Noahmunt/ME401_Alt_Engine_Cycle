function bench = real_engine_benchmarks(in, otto, bray, stir)
% REAL_ENGINE_BENCHMARKS  Puts the models next to real engines.
%
%   bench = real_engine_benchmarks(in, otto, bray, stir) compares each
%   model's fuel-to-shaft efficiency with a real engine of the same type:
%     Brayton  model  vs  AGT101 automotive gas turbine (design goal, 46.8 %)
%     Stirling model  vs  NASA Mod II automotive Stirling (measured, 38.5 %)
%   and shows what each would cost per mile. The Otto number is already a
%   measured value (EPA benchmark), so it is shown once as the reference.

%% ------------------------------------------------------------------
%  1. INPUTS
%  ------------------------------------------------------------------
names = {'Otto (EPA, measured)', 'Brayton model', in.bench.agt_label, ...
         'Stirling model', 'Mod II (measured)'};
eff   = [otto.eff_real, bray.eff_real, in.bench.agt_eff, ...
         stir.eff_real, in.bench.modII_eff];
is_measured = [true, false, true, false, true];

gasoline = strcmp(in.fuel_names, 'Gasoline');
ng       = strcmp(in.fuel_names, 'Natural gas');

%% ------------------------------------------------------------------
%  2. COST PER MILE (same car, so miles per GGE scale with efficiency)
%  ------------------------------------------------------------------
miles_per_GGE = otto.MPG * eff / otto.eff_real;
cost_gas = in.fuel_price(gasoline) ./ miles_per_GGE;   % $/mile on gasoline
cost_ng  = in.fuel_price(ng)       ./ miles_per_GGE;   % $/mile on natural gas
% Otto runs on natural gas too (project_inputs.m), so every row gets both.

% How far each model is from its real engine
gap_brayton  = bray.eff_real - in.bench.agt_eff;
gap_stirling = stir.eff_real - in.bench.modII_eff;

%% ------------------------------------------------------------------
%  3. PLOT - models vs real engines
%  ------------------------------------------------------------------
short = {'Otto', 'Brayton', 'AGT101', 'Stirling', 'Mod II'};   % axis labels

figure('Name', 'Models vs real engines');

subplot(1, 2, 1);
hold on;
x = 1:numel(eff);
h_meas  = bar(x, eff .* is_measured * 100, 0.6, 'FaceColor', [0.55 0.55 0.55]);
h_model = bar(x, eff .* ~is_measured * 100, 0.6, 'FaceColor', [0.16 0.47 0.84]);
for n = x
    text(n, eff(n) * 100 + 1.5, sprintf('%.1f', eff(n) * 100), ...
         'HorizontalAlignment', 'center');
end
set(gca, 'XTick', x, 'XTickLabel', short);
ylabel('Fuel-to-shaft efficiency (%)');
title('Models vs real-engine benchmarks');
legend([h_model, h_meas], 'Model', 'Benchmark (AGT101 = design goal)', 'Location', 'northwest');
ylim([0, max(eff) * 100 + 10]);
grid on;

subplot(1, 2, 2);
bar([cost_gas; cost_ng]' * 100);
set(gca, 'XTick', x, 'XTickLabel', short);
ylabel('Fuel cost (cents per mile)');
title('Cost per mile, models vs measured engines');
legend(sprintf('Gasoline $%.2f/GGE', in.fuel_price(gasoline)), ...
       sprintf('Natural gas $%.2f/GGE', in.fuel_price(ng)), 'Location', 'northwest');
grid on;

%% ------------------------------------------------------------------
%  4. SAVE + PRINT RESULTS
%  ------------------------------------------------------------------
bench.names         = names;
bench.eff           = eff;
bench.miles_per_GGE = miles_per_GGE;
bench.cost_gas      = cost_gas;
bench.cost_ng       = cost_ng;
bench.gap_brayton   = gap_brayton;
bench.gap_stirling  = gap_stirling;

fprintf('\n===== MODELS VS REAL ENGINES =====\n');
fprintf('%-26s %8s %10s %14s %14s\n', 'Engine', 'Eff %', 'mi/GGE', ...
        'c/mi gasoline', 'c/mi nat. gas');
for n = 1:numel(eff)
    fprintf('%-26s %8.1f %10.1f %14.1f %14.1f\n', names{n}, eff(n) * 100, ...
            miles_per_GGE(n), cost_gas(n) * 100, cost_ng(n) * 100);
end
fprintf('Brayton model is %+.1f points from the AGT101 design goal (%g kW).\n', ...
        gap_brayton * 100, in.bench.agt_power_kW);
fprintf('Stirling model is %+.1f points from the Mod II (%g kW).\n', ...
        gap_stirling * 100, in.bench.modII_power_kW);

end
