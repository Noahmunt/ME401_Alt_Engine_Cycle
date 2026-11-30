function rs = regen_sensitivity(in, otto, bray, stir)
% REGEN_SENSITIVITY  Effect of regenerator effectiveness on both cycles.
%
%   rs = regen_sensitivity(in, otto, bray, stir) re-runs each engine over
%   in.regen_sens (0.88 to 0.98) and shows fuel-to-shaft efficiency and
%   fuel cost per mile, against the Otto engine.
%
%   Brayton:  turbine inlet temperature fixed at the best design's T3;
%             the pressure ratio is re-optimized at each effectiveness
%             (a better regenerator favours a lower pressure ratio).
%   Stirling: winning geometry and design heater temperature; only the
%             regenerator effectiveness changes.

%% ------------------------------------------------------------------
%  1. INPUTS
%  ------------------------------------------------------------------
eps_list = in.regen_sens;
n_eps    = numel(eps_list);
s = in.stir;
w = stir.winner;

gasoline = strcmp(in.fuel_names, 'Gasoline');
ng       = strcmp(in.fuel_names, 'Natural gas');
otto_cost = in.fuel_price(gasoline) / otto.MPG;          % $/mile, the line to beat
cost_per_mile = @(eff, price) price ./ (otto.MPG * eff / otto.eff_real);

%% ------------------------------------------------------------------
%  2. RUN BOTH CYCLES AT EACH EFFECTIVENESS
%  ------------------------------------------------------------------
eff_bray = zeros(1, n_eps);
rp_bray  = zeros(1, n_eps);         % best pressure ratio at each effectiveness
eff_stir = zeros(1, n_eps);

for n = 1:n_eps
    % Brayton: best pressure ratio at this effectiveness
    best = -Inf;
    for i = 1:numel(in.bray.rp_sweep)
        pt = brayton_point(in.bray.rp_sweep(i), bray.best.T3, eps_list(n), ...
                           in.bray.eta_c, in.bray.eta_t, in);
        if pt.w_net > 0 && pt.eff > best
            best = pt.eff;
            rp_bray(n) = in.bray.rp_sweep(i);
        end
    end
    eff_bray(n) = best;

    % Stirling: same geometry, new effectiveness
    cyc = schmidt_cycle(w.kappa, w.x_h, w.x_k, w.x_r, s.T_hot, s.T_cold, eps_list(n), s);
    eff_stir(n) = cyc.eff * s.eta_burner * s.eta_mech;
end

% Effectiveness each cycle needs to match the Otto engine on gasoline
eps_be_bray = match_otto(eps_list, eff_bray, otto.eff_real);
eps_be_stir = match_otto(eps_list, eff_stir, otto.eff_real);

%% ------------------------------------------------------------------
%  3. PLOT
%  ------------------------------------------------------------------
figure('Name', 'Regenerator effectiveness sensitivity');

% efficiency
subplot(1, 2, 1);
hold on;
h1 = plot(eps_list, eff_bray * 100, '-',  'LineWidth', 1.5);
h2 = plot(eps_list, eff_stir * 100, '--', 'LineWidth', 1.5);
h3 = plot(eps_list([1 end]), otto.eff_real * [1 1] * 100, 'k-', 'LineWidth', 1);
h4 = plot(eps_list([1 end]), in.bench.agt_eff   * [1 1] * 100, ':', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.5);
h5 = plot(eps_list([1 end]), in.bench.modII_eff * [1 1] * 100, '-.', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.5);
h6 = plot(bray.best.regen, bray.eff_real * 100, 'o', 'Color', get(h1, 'Color'), ...
          'MarkerFaceColor', get(h1, 'Color'));
h7 = plot(s.eps, stir.eff_real * 100, 's', 'Color', get(h2, 'Color'), ...
          'MarkerFaceColor', get(h2, 'Color'));
xlabel('Regenerator effectiveness');
ylabel('Fuel-to-shaft efficiency (%)');
title('Efficiency vs regenerator effectiveness');
legend([h1 h2 h3 h4 h5 h6 h7], sprintf('Brayton model (T3 = %g K)', bray.best.T3), ...
       sprintf('Stirling model (T_{hot} = %g K)', s.T_hot), 'Otto measured', ...
       in.bench.agt_label, 'Mod II measured', 'Brayton design point', ...
       'Stirling design point', 'Location', 'northwest');
ylim([0 max([eff_bray eff_stir]) * 100 + 15]);
grid on;

% cost per mile
subplot(1, 2, 2);
hold on;
c_b = get(h1, 'Color');  c_s = get(h2, 'Color');      % same colours as the left panel
plot(eps_list, cost_per_mile(eff_bray, in.fuel_price(gasoline)) * 100, '-',  'Color', c_b, 'LineWidth', 1.5);
plot(eps_list, cost_per_mile(eff_stir, in.fuel_price(gasoline)) * 100, '-',  'Color', c_s, 'LineWidth', 1.5);
plot(eps_list, cost_per_mile(eff_bray, in.fuel_price(ng)) * 100, ':', 'Color', c_b, 'LineWidth', 2);
plot(eps_list, cost_per_mile(eff_stir, in.fuel_price(ng)) * 100, ':', 'Color', c_s, 'LineWidth', 2);
plot(eps_list([1 end]), otto_cost * [1 1] * 100, 'k-', 'LineWidth', 1);
xlabel('Regenerator effectiveness');
ylabel('Fuel cost (cents per mile)');
title('Cost per mile vs regenerator effectiveness');
legend('Brayton, gasoline', 'Stirling, gasoline', 'Brayton, natural gas', ...
       'Stirling, natural gas', 'Otto on gasoline', 'Location', 'northeast');
grid on;

%% ------------------------------------------------------------------
%  4. SAVE + PRINT RESULTS
%  ------------------------------------------------------------------
rs.eps_list = eps_list;
rs.eff_bray = eff_bray;   rs.rp_bray = rp_bray;   rs.eff_stir = eff_stir;
rs.eps_be_bray = eps_be_bray;   rs.eps_be_stir = eps_be_stir;

fprintf('\n===== REGENERATOR EFFECTIVENESS SENSITIVITY =====\n');
fprintf('%8s %12s %8s %12s %14s %14s\n', 'eps', 'Brayton %', 'best rp', 'Stirling %', ...
        'Bray c/mi gas', 'Stir c/mi gas');
for n = 1:n_eps
    if abs(mod(round(eps_list(n) * 1000), 10)) < 1e-9          % print every 0.01
        fprintf('%8.2f %12.1f %8.2f %12.1f %14.1f %14.1f\n', eps_list(n), ...
                eff_bray(n) * 100, rp_bray(n), eff_stir(n) * 100, ...
                cost_per_mile(eff_bray(n), in.fuel_price(gasoline)) * 100, ...
                cost_per_mile(eff_stir(n), in.fuel_price(gasoline)) * 100);
    end
end
fprintf('Change from eps = %.2f to %.2f:  Brayton %+.1f pts,  Stirling %+.1f pts\n', ...
        eps_list(1), eps_list(end), (eff_bray(end) - eff_bray(1)) * 100, ...
        (eff_stir(end) - eff_stir(1)) * 100);
fprintf('Effectiveness needed to match Otto (%.1f %%) on gasoline:  Brayton %s,  Stirling %s\n', ...
        otto.eff_real * 100, eps_text(eps_be_bray, eps_list), eps_text(eps_be_stir, eps_list));

end


%% ==================================================================
%  HELPERS
%  ==================================================================
function eps_be = match_otto(eps_list, eff, eff_otto)
% Lowest effectiveness at which the engine reaches the Otto efficiency.
eps_be = NaN;
if eff(1) >= eff_otto
    eps_be = eps_list(1);
    return
end
n = find(eff >= eff_otto, 1, 'first');
if ~isempty(n)
    eps_be = eps_list(n-1) + (eff_otto - eff(n-1)) * (eps_list(n) - eps_list(n-1)) / (eff(n) - eff(n-1));
end
end

function str = eps_text(eps_be, eps_list)
if isnan(eps_be)
    str = sprintf('> %.2f', eps_list(end));
elseif eps_be <= eps_list(1)
    str = sprintf('<= %.2f (already ahead)', eps_list(1));
else
    str = sprintf('%.3f', eps_be);
end
end
