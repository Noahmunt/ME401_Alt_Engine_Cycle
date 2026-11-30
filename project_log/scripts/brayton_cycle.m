function bray = brayton_cycle(in)
% BRAYTON_CYCLE  Regenerative gas turbine, optimized over pressure ratio.
%
%   bray = brayton_cycle(in) tries every combination of pressure ratio,
%   turbine inlet temperature and regenerator effectiveness, throws out
%   the ones that break a temperature limit, and keeps the most efficient.
%   The cycle equations themselves are in brayton_point.m.
%
%   Points in the cycle:  1 = into compressor     2 = out of compressor
%                         x = out of regenerator  3 = into turbine
%                         4 = out of turbine

%% ------------------------------------------------------------------
%  1. INPUTS
%  ------------------------------------------------------------------
rp_list    = in.bray.rp_sweep;
T3_list    = in.bray.T3_sweep;
regen_list = in.bray.regen_sweep;

n_rp = numel(rp_list);
n_T3 = numel(T3_list);
n_rg = numel(regen_list);

%% ------------------------------------------------------------------
%  2. SWEEP - run the cycle for every combination
%  ------------------------------------------------------------------
eff      = zeros(n_rp, n_T3, n_rg);     % fuel-to-shaft efficiency
w_net    = zeros(n_rp, n_T3, n_rg);     % kJ/kg
feasible = false(n_rp, n_T3, n_rg);

for i = 1:n_rp
    for j = 1:n_T3
        for m = 1:n_rg
            pt = brayton_point(rp_list(i), T3_list(j), regen_list(m), ...
                               in.bray.eta_c, in.bray.eta_t, in);

            eff(i,j,m)   = pt.eff;
            w_net(i,j,m) = pt.w_net;

            feasible(i,j,m) = pt.w_net > 0 ...
                           && T3_list(j) <= in.bray.T3_max ...
                           && pt.T4      <= in.bray.T4_max;
        end
    end
end

%% ------------------------------------------------------------------
%  3. BEST DESIGN - highest efficiency that passes the limits
%  ------------------------------------------------------------------
eff_allowed = eff;
eff_allowed(~feasible) = -Inf;

[~, idx]  = max(eff_allowed(:));
[i_best, j_best, m_best] = ind2sub(size(eff), idx);

best = brayton_point(rp_list(i_best), T3_list(j_best), regen_list(m_best), ...
                     in.bray.eta_c, in.bray.eta_t, in);
best.rp    = rp_list(i_best);
best.T3    = T3_list(j_best);
best.regen = regen_list(m_best);

%% ------------------------------------------------------------------
%  4. SIZE TO TARGET POWER
%  ------------------------------------------------------------------
shaft_work = best.w_net * in.bray.eta_mech;             % kJ/kg at the shaft
air_flow   = in.target_power_kW / shaft_work;           % kg/s
fuel_power = in.target_power_kW / best.eff;             % kW of fuel burned

%% ------------------------------------------------------------------
%  5. IDEAL CYCLE - perfect parts, perfect regenerator, no pressure loss
%  ------------------------------------------------------------------
k = in.k_air;
eff_ideal  = 1 - (in.T_ambient / best.T3) * best.rp^((k-1)/k);
total_loss = eff_ideal - best.eff;

%% ------------------------------------------------------------------
%  6. SENSITIVITY - compressor and turbine efficiency
%  ------------------------------------------------------------------
%  Component efficiency is a fixed input, not a design choice, so it is
%  studied here instead of being swept in the optimizer.
eta_sens = in.bray.eta_sens;
eff_sens = zeros(size(eta_sens));

for n = 1:numel(eta_sens)
    eff_at_each_rp = zeros(1, n_rp);
    for i = 1:n_rp
        pt = brayton_point(rp_list(i), best.T3, best.regen, ...
                           eta_sens(n), eta_sens(n), in);
        eff_at_each_rp(i) = pt.eff;
    end
    eff_sens(n) = max(eff_at_each_rp);      % best pressure ratio each time
end

%% ------------------------------------------------------------------
%  7. PLOTS
%  ------------------------------------------------------------------
% PLOT 1 - efficiency vs pressure ratio at the best turbine temperature
figure('Name', 'Brayton efficiency vs pressure ratio');
hold on;
labels = cell(1, n_rg);
for m = 1:n_rg
    plot(rp_list, eff(:, j_best, m) * 100, 'LineWidth', 1.5);
    labels{m} = sprintf('Regenerator = %.2f', regen_list(m));
end
plot(best.rp, best.eff * 100, 'ko', 'MarkerSize', 10, 'LineWidth', 1.5);
labels{end+1} = 'Best design';
xlabel('Pressure ratio');
ylabel('Fuel-to-shaft efficiency (%)');
title(sprintf('Brayton efficiency, turbine inlet = %g K', best.T3));
legend(labels, 'Location', 'best');
grid on;

% PLOT 2 - efficiency vs pressure ratio for each turbine temperature
figure('Name', 'Brayton turbine temperature');
hold on;
labels = cell(1, n_T3);
for jj = 1:n_T3
    if T3_list(jj) <= in.bray.T3_max
        plot(rp_list, eff(:, jj, m_best) * 100, '-', 'LineWidth', 1.5);
        labels{jj} = sprintf('%g K', T3_list(jj));
    else
        plot(rp_list, eff(:, jj, m_best) * 100, '--', 'LineWidth', 1.0);
        labels{jj} = sprintf('%g K (over material limit)', T3_list(jj));
    end
end
xlabel('Pressure ratio');
ylabel('Fuel-to-shaft efficiency (%)');
title(sprintf('Effect of turbine inlet temperature, regenerator = %.2f', best.regen));
legend(labels, 'Location', 'best');
grid on;

% PLOT 3 - sensitivity to compressor and turbine efficiency
figure('Name', 'Brayton component efficiency');
plot(eta_sens * 100, eff_sens * 100, 'b-o', 'LineWidth', 1.5);
xlabel('Compressor and turbine efficiency (%)');
ylabel('Best fuel-to-shaft efficiency (%)');
title('Brayton sensitivity to component efficiency');
grid on;

%% ------------------------------------------------------------------
%  8. SAVE + PRINT RESULTS
%  ------------------------------------------------------------------
bray.best       = best;
bray.eff_real   = best.eff;
bray.eff_ideal  = eff_ideal;
bray.total_loss = total_loss;
bray.air_flow   = air_flow;         % kg/s
bray.fuel_power = fuel_power;       % kW
bray.eff_all    = eff;              % full sweep, for extra plots
bray.feasible   = feasible;
bray.eta_sens   = eta_sens;
bray.eff_sens   = eff_sens;

fprintf('\n===== REGENERATIVE BRAYTON =====\n');
fprintf('Best pressure ratio:           %.2f\n', best.rp);
fprintf('Turbine inlet temp T3 (K):     %.0f\n', best.T3);
fprintf('Regenerator effectiveness:     %.2f\n', best.regen);
fprintf('Ideal efficiency (%%):          %.1f\n', eff_ideal * 100);
fprintf('Fuel-to-shaft efficiency (%%):  %.1f\n', best.eff * 100);
fprintf('Back work ratio:               %.2f\n', best.back_work_ratio);
fprintf('Turbine exit temp T4 (K):      %.0f\n', best.T4);
fprintf('Exhaust temp after regen (K):  %.0f\n', best.T_exhaust);
fprintf('Air flow for %g kW (kg/s):     %.3f\n', in.target_power_kW, air_flow);

end
