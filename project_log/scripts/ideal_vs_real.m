function ivr = ideal_vs_real(in, otto, bray, stir, be)
% IDEAL_VS_REAL  How each cycle goes from its ideal efficiency to a real
% engine, one figure per cycle.
%
%   ivr = ideal_vs_real(in, otto, bray, stir, be)
%
%   Left panel:  a staircase of bars. The first bar is the ideal cycle;
%                each next bar adds one loss the model includes; the last
%                bar is the measured real engine. The space between the
%                last model bar and the measured bar is what the model
%                leaves out.
%   Right panel: efficiency vs hot-end temperature: ideal cycle, the model
%                (fuel to shaft), the measured real engine and the Otto
%                engine to beat. Uses the temperature sweeps from
%                hot_end_breakeven.m (passed in as "be").

gray  = [0.55 0.55 0.55];       % measured engines
blue  = [0.16 0.47 0.84];       % model steps
light = [0.62 0.78 0.95];       % ideal cycle

%% ------------------------------------------------------------------
%  1. BRAYTON - loss by loss at the best design
%  ------------------------------------------------------------------
b  = bray.best;
k  = in.k_air;
e  = (k - 1) / k;

% Ideal: perfect compressor, turbine and regenerator, no pressure loss
eff_b(1) = 1 - (in.T_ambient / b.T3) * b.rp^e;

% Turn the losses on one at a time
no_loss = in;
no_loss.bray.dp_loss  = 0;
no_loss.bray.eta_comb = 1;
no_loss.bray.eta_mech = 1;
pt = brayton_point(b.rp, b.T3, b.regen, 1, 1, no_loss);            % + real regenerator
eff_b(2) = pt.eff;
pt = brayton_point(b.rp, b.T3, b.regen, in.bray.eta_c, in.bray.eta_t, no_loss);
eff_b(3) = pt.eff;                                                 % + compressor / turbine
with_dp = no_loss;
with_dp.bray.dp_loss = in.bray.dp_loss;
pt = brayton_point(b.rp, b.T3, b.regen, in.bray.eta_c, in.bray.eta_t, with_dp);
eff_b(4) = pt.eff;                                                 % + pressure losses
eff_b(5) = b.eff;                                                  % + combustor, mechanical
eff_b(6) = in.bench.agt_eff;                                       % AGT101 design goal

labels_b = {'Ideal cycle', sprintf('Regenerator %.2f', b.regen), ...
            sprintf('Comp. %.2f / turb. %.2f', in.bray.eta_c, in.bray.eta_t), ...
            sprintf('Pressure loss %.0f%%', in.bray.dp_loss * 100), ...
            'Combustor + mech.', in.bench.agt_label};

%% ------------------------------------------------------------------
%  2. STIRLING - loss by loss at the winning design
%  ------------------------------------------------------------------
s = in.stir;
eff_s(1) = 1 - s.T_cold / s.T_hot;                 % Carnot = Schmidt with eps = 1
eff_s(2) = stir.eff_engine;                        % + regenerator loss
eff_s(3) = eff_s(2) * s.eta_burner;                % + burner / preheater
eff_s(4) = eff_s(3) * s.eta_mech;                  % + mechanical (1.0 = left out)
eff_s(5) = in.bench.modII_eff;                     % measured

labels_s = {'Ideal (Carnot)', sprintf('Regenerator \\epsilon = %.2f', s.eps), ...
            sprintf('Burner %.2f', s.eta_burner), sprintf('Mechanical %.2f', s.eta_mech), ...
            'Mod II (measured)'};

%% ------------------------------------------------------------------
%  3. CURVES vs HOT-END TEMPERATURE
%  ------------------------------------------------------------------
T3   = be.T3_list;
Th   = be.T_hot_list;
ideal_b_T  = 1 - (in.T_ambient ./ T3) * b.rp^e;    % ideal regenerative, best rp
carnot_b_T = 1 - in.T_ambient ./ T3;
carnot_s_T = 1 - s.T_cold ./ Th;
carnot_s_T(Th <= s.T_cold) = NaN;

%% ------------------------------------------------------------------
%  4. FIGURES
%  ------------------------------------------------------------------
draw_cycle('Brayton: ideal vs real', eff_b, labels_b, light, blue, gray, ...
           T3, {carnot_b_T, ideal_b_T, be.eff_bray}, ...
           {'Carnot', sprintf('Ideal regenerative, rp = %.2f', b.rp), 'Model, fuel to shaft'}, ...
           b.T3, in.bray.T3_max, 'Metal limit', 'Turbine inlet temperature (K)', ...
           in.bench.agt_eff, in.bench.agt_label, otto.eff_real);

draw_cycle('Stirling: ideal vs real', eff_s, labels_s, light, blue, gray, ...
           Th, {carnot_s_T, be.eff_stir}, ...
           {'Carnot (= Schmidt, perfect regenerator)', 'Model, fuel to shaft'}, ...
           s.T_hot, s.T_hot, 'Design point', 'Heater temperature (K)', ...
           in.bench.modII_eff, 'Mod II measured', otto.eff_real);

%% ------------------------------------------------------------------
%  5. SAVE + PRINT RESULTS
%  ------------------------------------------------------------------
ivr.brayton.eff    = eff_b;   ivr.brayton.labels  = labels_b;
ivr.stirling.eff   = eff_s;   ivr.stirling.labels = labels_s;
ivr.brayton.not_modeled  = eff_b(5) - eff_b(6);
ivr.stirling.not_modeled = eff_s(4) - eff_s(5);

fprintf('\n===== IDEAL TO REAL =====\n');
print_steps('Brayton', labels_b, eff_b);
print_steps('Stirling', labels_s, eff_s);

end


%% ==================================================================
%  HELPERS
%  ==================================================================
function draw_cycle(name, eff, labels, light, blue, gray, T, curves, curve_names, ...
                    T_design, T_limit, limit_name, x_label, eff_meas, meas_name, eff_otto)
% One figure: loss staircase (left) and efficiency vs temperature (right).
figure('Name', name);
n = numel(eff);

% ---- left: staircase (horizontal bars, ideal at the top) -------------
subplot(1, 2, 1);
hold on;
y = 1:n;
is_ideal = (y == 1);
is_meas  = (y == n);
is_model = ~is_ideal & ~is_meas;
h_i = barh(y, eff .* is_ideal * 100, 0.6, 'FaceColor', light);
h_m = barh(y, eff .* is_model * 100, 0.6, 'FaceColor', blue);
h_r = barh(y, eff .* is_meas  * 100, 0.6, 'FaceColor', gray);
for i = y
    if i == 1
        str = sprintf('  %.1f', eff(i) * 100);
    elseif i == n
        if eff(n) <= eff(n-1)
            str = sprintf('  %.1f   (%.1f pts not modeled)', eff(i) * 100, (eff(n-1) - eff(n)) * 100);
        else
            str = sprintf('  %.1f   (%.1f pts above the model)', eff(i) * 100, (eff(n) - eff(n-1)) * 100);
        end
    else
        str = sprintf('  %.1f  (%+.1f)', eff(i) * 100, (eff(i) - eff(i-1)) * 100);
    end
    text(eff(i) * 100, i, str, 'VerticalAlignment', 'middle');
end
h_otto = plot(eff_otto * [1 1] * 100, [0.4 n + 0.6], 'k--', 'LineWidth', 1.25);
set(gca, 'YTick', y, 'YTickLabel', labels, 'YDir', 'reverse');
ylim([0.4 n + 0.6]);
xlim([0 100]);
xlabel('Efficiency (%)');
title([name ': each bar adds one loss']);
legend([h_i, h_m, h_r, h_otto], 'Ideal cycle', 'Model step', 'Benchmark engine', ...
       sprintf('Otto measured %.1f%%', eff_otto * 100), 'Location', 'southoutside', ...
       'Orientation', 'horizontal');
grid on;

% ---- right: vs temperature -------------------------------------------
subplot(1, 2, 2);
hold on;
styles = {':', '-.', '-'};
h = zeros(1, numel(curves));
off = numel(styles) - numel(curves);
for i = 1:numel(curves)
    h(i) = plot(T, curves{i} * 100, styles{i + off}, 'LineWidth', 1.5);
end
h_meas = plot(T([1 end]), eff_meas * [1 1] * 100, '-', 'Color', gray, 'LineWidth', 2);
h_o    = plot(T([1 end]), eff_otto * [1 1] * 100, 'k--', 'LineWidth', 1);
yl = [0 100];
h_lim  = plot(T_limit * [1 1], yl, 'r:', 'LineWidth', 1.5);
h_dsn  = plot(T_design, eff(n-1) * 100, 'o', 'Color', blue, 'MarkerFaceColor', blue, 'MarkerSize', 8);
ylim(yl);
xlabel(x_label);
ylabel('Efficiency (%)');
title([name ' vs hot-end temperature']);
legend([h, h_meas, h_o, h_lim, h_dsn], [curve_names, {meas_name, 'Otto measured', ...
       limit_name, 'Model at design point'}], 'Location', 'northwest');
grid on;
end

function print_steps(name, labels, eff)
fprintf('%s:\n', name);
for i = 1:numel(eff)
    if i == 1
        fprintf('  %-34s %6.1f %%\n', strrep(labels{i}, '\epsilon', 'eps'), eff(i) * 100);
    else
        fprintf('  %-34s %6.1f %%  (%+.1f)\n', strrep(labels{i}, '\epsilon', 'eps'), eff(i) * 100, ...
                (eff(i) - eff(i-1)) * 100);
    end
end
fprintf('  Not explained by the model: %.1f points\n', (eff(end-1) - eff(end)) * 100);
end
