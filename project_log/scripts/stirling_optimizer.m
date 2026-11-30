function stir = stirling_optimizer(in)
% STIRLING_OPTIMIZER  Most efficient Stirling geometry at a fixed power.
%
%   stir = stirling_optimizer(in) sweeps the swept-volume ratio and the
%   three dead volumes, runs the Schmidt analysis on each design, sizes
%   each design to the target power, and picks the most efficient design
%   that fits under the size cap.
%
%   The Schmidt equations themselves are in schmidt_cycle.m.

%% ------------------------------------------------------------------
%  1. INPUTS
%  ------------------------------------------------------------------
s = in.stir;

P_target = in.target_power_kW * 1000;   % W
f        = s.rpm / 60;                  % cycles per second

kappa_list = s.kappa_sweep;
xh_list    = s.xh_sweep;
xk_list    = s.xk_sweep;
xr_list    = s.xr_sweep;

n_designs = numel(kappa_list) * numel(xh_list) * numel(xk_list) * numel(xr_list);

%% ------------------------------------------------------------------
%  2. SWEEP - Schmidt analysis on every design
%  ------------------------------------------------------------------
kappa  = zeros(n_designs, 1);
x_h    = zeros(n_designs, 1);
x_k    = zeros(n_designs, 1);
x_r    = zeros(n_designs, 1);
eff    = zeros(n_designs, 1);
V_swe  = zeros(n_designs, 1);           % hot swept volume per unit, m^3
V_size = zeros(n_designs, 1);           % total swept volume, m^3
p_max  = zeros(n_designs, 1);           % peak pressure, Pa

n = 0;
for a = 1:numel(kappa_list)
    for b = 1:numel(xh_list)
        for c = 1:numel(xk_list)
            for d = 1:numel(xr_list)
                n = n + 1;

                kappa(n) = kappa_list(a);
                x_h(n)   = xh_list(b);
                x_k(n)   = xk_list(c);
                x_r(n)   = xr_list(d);

                cyc = schmidt_cycle(kappa(n), x_h(n), x_k(n), x_r(n), ...
                                    s.T_hot, s.T_cold, s.eps, s);

                eff(n) = cyc.eff;

                % Size to target power (work scales with pressure x size)
                V_swe(n)  = (P_target / s.N_units) / (f * s.p_mean * cyc.W);
                V_size(n) = s.N_units * V_swe(n) * (1 + kappa(n));
                p_max(n)  = max(cyc.p) * s.p_mean;
            end
        end
    end
end

%% ------------------------------------------------------------------
%  3. PICK THE WINNER - highest efficiency under the size cap
%  ------------------------------------------------------------------
size_cap = s.size_cap_L / 1000;         % m^3
fits     = V_size <= size_cap;

if ~any(fits)
    error('No Stirling design fits under the size cap. Raise in.stir.size_cap_L.');
end

eff_allowed = eff;
eff_allowed(~fits) = -Inf;
[~, w] = max(eff_allowed);              % w = row number of the winner

win = schmidt_cycle(kappa(w), x_h(w), x_k(w), x_r(w), ...
                    s.T_hot, s.T_cold, s.eps, s);

%% ------------------------------------------------------------------
%  4. FUEL-TO-SHAFT EFFICIENCY
%  ------------------------------------------------------------------
eff_engine = eff(w);                                    % heater heat to shaft
eff_real   = eff_engine * s.eta_burner * s.eta_mech;    % fuel to shaft
eff_ideal  = 1 - s.T_cold / s.T_hot;                    % Carnot
total_loss = eff_ideal - eff_real;

%% ------------------------------------------------------------------
%  5. SENSITIVITY STUDIES on the winning geometry
%  ------------------------------------------------------------------
eff_vs_Thot = zeros(size(s.T_hot_sens));
for n = 1:numel(s.T_hot_sens)
    cyc = schmidt_cycle(kappa(w), x_h(w), x_k(w), x_r(w), ...
                        s.T_hot_sens(n), s.T_cold, s.eps, s);
    eff_vs_Thot(n) = cyc.eff;
end

eff_vs_eps = zeros(size(s.eps_sens));
for n = 1:numel(s.eps_sens)
    cyc = schmidt_cycle(kappa(w), x_h(w), x_k(w), x_r(w), ...
                        s.T_hot, s.T_cold, s.eps_sens(n), s);
    eff_vs_eps(n) = cyc.eff;
end

%% ------------------------------------------------------------------
%  6. PLOTS
%  ------------------------------------------------------------------
% PLOT 1 - efficiency vs engine size, every design
figure('Name', 'Stirling efficiency vs size');
plot(V_size * 1000, eff * 100, '.', 'Color', [0.6 0.6 0.6]); hold on;
plot(V_size(w) * 1000, eff(w) * 100, 'ro', 'MarkerSize', 12, 'LineWidth', 2);
y_limits = ylim;
plot([s.size_cap_L s.size_cap_L], y_limits, 'k--', 'LineWidth', 1.5);
xlabel('Total swept volume, all units (L)');
ylabel('Engine efficiency (%)');
title(sprintf('Stirling designs sized to %g kW', in.target_power_kW));
legend('All designs', 'Winner', 'Size cap', 'Location', 'best');
grid on;

% PLOT 2 - best efficiency at each value of each swept variable
figure('Name', 'Stirling swept variables');
subplot(2,2,1);
plot(kappa_list, best_at_each(kappa, kappa_list, eff) * 100, 'b-o', 'LineWidth', 1.5);
xlabel('\kappa = cold / hot swept volume'); ylabel('Best efficiency (%)'); grid on;
subplot(2,2,2);
plot(xh_list, best_at_each(x_h, xh_list, eff) * 100, 'b-o', 'LineWidth', 1.5);
xlabel('Heater volume / hot swept volume'); ylabel('Best efficiency (%)'); grid on;
subplot(2,2,3);
plot(xk_list, best_at_each(x_k, xk_list, eff) * 100, 'b-o', 'LineWidth', 1.5);
xlabel('Cooler volume / hot swept volume'); ylabel('Best efficiency (%)'); grid on;
subplot(2,2,4);
plot(xr_list, best_at_each(x_r, xr_list, eff) * 100, 'b-o', 'LineWidth', 1.5);
xlabel('Regenerator volume / hot swept volume'); ylabel('Best efficiency (%)'); grid on;

% PLOT 3 - p-V diagram of the winner
V_total = (win.V_c + win.V_e + x_h(w) + x_k(w) + x_r(w)) * V_swe(w);   % m^3
figure('Name', 'Stirling p-V diagram');
plot(V_total * 1e6, win.p * s.p_mean / 1e6, 'b-', 'LineWidth', 1.5);
xlabel('Total gas volume, one unit (cm^3)');
ylabel('Pressure (MPa)');
title('Stirling p-V diagram, winning design');
grid on;

% PLOT 4 - efficiency vs heater temperature
figure('Name', 'Stirling heater temperature');
plot(s.T_hot_sens - 273, eff_vs_Thot * 100, 'r-', 'LineWidth', 1.5);
xlabel('Heater temperature (C)');
ylabel('Engine efficiency (%)');
title('Stirling sensitivity to heater temperature');
grid on;

% PLOT 5 - efficiency vs regenerator effectiveness
figure('Name', 'Stirling regenerator effectiveness');
plot(s.eps_sens, eff_vs_eps * 100, 'r-o', 'LineWidth', 1.5);
xlabel('Regenerator effectiveness \epsilon');
ylabel('Engine efficiency (%)');
title('Stirling sensitivity to regenerator effectiveness');
grid on;

%% ------------------------------------------------------------------
%  7. SAVE + PRINT RESULTS
%  ------------------------------------------------------------------
stir.winner.kappa   = kappa(w);
stir.winner.x_h     = x_h(w);
stir.winner.x_k     = x_k(w);
stir.winner.x_r     = x_r(w);
stir.winner.V_swe   = V_swe(w);         % m^3 per unit
stir.winner.V_size  = V_size(w);        % m^3 total
stir.winner.p_max   = p_max(w);         % Pa
stir.winner.loss_share = win.loss_share;
stir.eff_engine  = eff_engine;
stir.eff_real    = eff_real;
stir.eff_ideal   = eff_ideal;
stir.total_loss  = total_loss;
stir.eff_vs_Thot = eff_vs_Thot;
stir.eff_vs_eps  = eff_vs_eps;
stir.all = table(kappa, x_h, x_k, x_r, eff, V_swe, V_size, p_max, fits);

fprintf('\n===== STIRLING (Schmidt + regenerator loss) =====\n');
fprintf('Designs tested:                 %d\n', n_designs);
fprintf('Designs under the size cap:     %d\n', sum(fits));
fprintf('Winner kappa:                   %.2f\n', kappa(w));
fprintf('Winner heater / cooler / regen: %.2f / %.2f / %.2f\n', x_h(w), x_k(w), x_r(w));
fprintf('Hot swept volume per unit (cc): %.1f\n', V_swe(w) * 1e6);
fprintf('Total swept volume (L):         %.3f\n', V_size(w) * 1000);
fprintf('Peak pressure (MPa):            %.1f\n', p_max(w) / 1e6);
fprintf('Carnot efficiency (%%):          %.1f\n', eff_ideal * 100);
fprintf('Engine efficiency (%%):          %.1f\n', eff_engine * 100);
fprintf('Regenerator loss share (%%):     %.1f\n', win.loss_share * 100);
fprintf('Fuel-to-shaft efficiency (%%):   %.1f\n', eff_real * 100);

end


%% ==================================================================
%  HELPER for PLOT 2
%  ==================================================================
function best = best_at_each(variable, value_list, eff)
% For each value of one swept variable, the highest efficiency among all
% designs that use that value.

best = zeros(size(value_list));
for n = 1:numel(value_list)
    uses_value = abs(variable - value_list(n)) < 1e-9;
    best(n)    = max(eff(uses_value));
end

end
