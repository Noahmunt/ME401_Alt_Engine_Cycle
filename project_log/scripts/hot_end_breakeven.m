function be = hot_end_breakeven(in, otto, bray, stir)
% HOT_END_BREAKEVEN  Hot-end temperature each engine needs to match the
% gasoline Otto engine's fuel cost per mile.
%
%   be = hot_end_breakeven(in, otto, bray, stir)
%
%   Stirling: the winning geometry from stirling_optimizer.m is re-run at
%             each heater temperature (schmidt_cycle.m).
%   Brayton:  at each turbine inlet temperature the pressure ratio and
%             regenerator effectiveness are re-optimized (brayton_point.m).
%   For each fuel, the break-even temperature is where the engine's cost
%   per mile drops to the Otto engine's cost per mile on gasoline.
%   Material limits are drawn on the plot but not applied, so the curves
%   show what temperature WOULD be needed.

%% ------------------------------------------------------------------
%  1. INPUTS
%  ------------------------------------------------------------------
s  = in.stir;
w  = stir.winner;
T_hot_list = in.breakeven.T_hot_sweep;      % K
T3_list    = in.breakeven.T3_sweep;         % K

gasoline = strcmp(in.fuel_names, 'Gasoline');
n_fuels  = numel(in.fuel_names);

% The line to beat: Otto engine on gasoline, $ per mile
otto_cost = in.fuel_price(gasoline) / otto.MPG;

% Cost per mile for any efficiency (same car: miles per GGE scale with it)
cost_per_mile = @(eff, price) price ./ (otto.MPG * eff / otto.eff_real);

%% ------------------------------------------------------------------
%  2. STIRLING - efficiency at each heater temperature
%  ------------------------------------------------------------------
eff_stir = NaN(size(T_hot_list));
for n = 1:numel(T_hot_list)
    if T_hot_list(n) > s.T_cold
        cyc = schmidt_cycle(w.kappa, w.x_h, w.x_k, w.x_r, ...
                            T_hot_list(n), s.T_cold, s.eps, s);
        eff_stir(n) = cyc.eff * s.eta_burner * s.eta_mech;     % fuel to shaft
    end
end

%% ------------------------------------------------------------------
%  3. BRAYTON - best efficiency at each turbine inlet temperature
%  ------------------------------------------------------------------
eff_bray = NaN(size(T3_list));
for n = 1:numel(T3_list)
    best = -Inf;
    for i = 1:numel(in.bray.rp_sweep)
        for m = 1:numel(in.bray.regen_sweep)
            pt = brayton_point(in.bray.rp_sweep(i), T3_list(n), in.bray.regen_sweep(m), ...
                               in.bray.eta_c, in.bray.eta_t, in);
            if pt.w_net > 0 && pt.eff > best
                best = pt.eff;
            end
        end
    end
    if isfinite(best)
        eff_bray(n) = best;
    end
end

%% ------------------------------------------------------------------
%  4. COST PER MILE + BREAK-EVEN TEMPERATURE for each fuel
%  ------------------------------------------------------------------
cost_stir = NaN(n_fuels, numel(T_hot_list));
cost_bray = NaN(n_fuels, numel(T3_list));
T_be_stir = NaN(1, n_fuels);            % K, NaN = not reached in the sweep
T_be_bray = NaN(1, n_fuels);

for fu = 1:n_fuels
    if in.can_burn.stirling(fu)
        cost_stir(fu, :) = cost_per_mile(eff_stir, in.fuel_price(fu));
        T_be_stir(fu)    = first_crossing(T_hot_list, cost_stir(fu, :), otto_cost);
    end
    if in.can_burn.brayton(fu)
        cost_bray(fu, :) = cost_per_mile(eff_bray, in.fuel_price(fu));
        T_be_bray(fu)    = first_crossing(T3_list, cost_bray(fu, :), otto_cost);
    end
end

% Efficiency each engine needs on each fuel (the same on any temperature axis)
eff_needed = otto.eff_real * in.fuel_price / in.fuel_price(gasoline);

%% ------------------------------------------------------------------
%  5. PLOT - cost per mile vs hot-end temperature
%  ------------------------------------------------------------------
figure('Name', 'Hot-end temperature to match the gasoline engine');
yl = [0, 2 * otto_cost * 100];
draw_panel(1, T_hot_list, cost_stir, T_be_stir, otto_cost, s.T_hot, ...
           sprintf('Design point %g K', s.T_hot), yl, in.fuel_names, 'Stirling', ...
           'Stirling heater temperature (K)', ...
           'Stirling: heater temperature to match Otto on gasoline');
draw_panel(2, T3_list, cost_bray, T_be_bray, otto_cost, in.bray.T3_max, ...
           sprintf('Metal limit %g K', in.bray.T3_max), yl, in.fuel_names, 'Brayton', ...
           'Brayton turbine inlet temperature (K)', ...
           'Brayton: turbine inlet temperature to match Otto on gasoline');

%% ------------------------------------------------------------------
%  6. SAVE + PRINT RESULTS
%  ------------------------------------------------------------------
be.T_hot_list = T_hot_list;   be.eff_stir = eff_stir;   be.cost_stir = cost_stir;
be.T3_list    = T3_list;      be.eff_bray = eff_bray;   be.cost_bray = cost_bray;
be.T_be_stir  = T_be_stir;    be.T_be_bray = T_be_bray;
be.otto_cost  = otto_cost;    be.eff_needed = eff_needed;

fprintf('\n===== HOT-END TEMPERATURE TO MATCH OTTO ON GASOLINE (%.1f c/mi) =====\n', ...
        otto_cost * 100);
fprintf('%-12s %16s %16s %16s\n', 'Fuel', 'Eff. needed %', 'Stirling T (K)', 'Brayton T3 (K)');
for fu = 1:n_fuels
    fprintf('%-12s %16.1f %16s %16s\n', in.fuel_names{fu}, eff_needed(fu) * 100, ...
            temp_text(T_be_stir(fu), T_hot_list), temp_text(T_be_bray(fu), T3_list));
end
fprintf('Stirling uses the winning geometry; Brayton re-optimizes rp and regenerator at each T3.\n');
fprintf('Limits: Stirling design point %g K, Brayton metal turbine %g K.\n', s.T_hot, in.bray.T3_max);

end


%% ==================================================================
%  HELPERS
%  ==================================================================
function draw_panel(k, T, cost, T_be, otto_cost, T_mark, mark_label, yl, ...
                    fuel_names, engine, x_label, ttl)
% One panel: cost per mile vs temperature for each fuel, the Otto line,
% the break-even points, and a vertical line at the design / limit.
subplot(1, 2, k);
hold on;
styles   = {'-', '-.', '--'};               % gasoline, diesel, natural gas
y_offset = [1.0, -1.4, 2.2];                % keeps the K labels apart
h = zeros(1, numel(fuel_names));
for fu = 1:numel(fuel_names)
    h(fu) = plot(T, cost(fu, :) * 100, styles{fu}, 'LineWidth', 1.5);
end
h_otto = plot(T([1 end]), otto_cost * [1 1] * 100, 'k-', 'LineWidth', 1);
h_mark = plot(T_mark * [1 1], yl, 'r:', 'LineWidth', 1.5);
for fu = 1:numel(fuel_names)
    if ~isnan(T_be(fu))
        plot(T_be(fu), otto_cost * 100, 'ko', 'MarkerFaceColor', 'k');
        text(T_be(fu), otto_cost * 100 + y_offset(fu), sprintf('%.0f K', T_be(fu)), ...
             'HorizontalAlignment', 'center');
    end
end
ylim(yl);
xlabel(x_label);
ylabel('Fuel cost (cents per mile)');
title(ttl);
legend([h, h_otto, h_mark], [strcat({[engine ' on ']}, fuel_names), ...
       {'Otto on gasoline', mark_label}], 'Location', 'northeast');
grid on;
end

function T_be = first_crossing(T, cost, target)
% Lowest temperature at which cost falls to the target, by straight-line
% interpolation between the two sweep points on either side.
T_be = NaN;
ok   = ~isnan(cost);
T    = T(ok);
cost = cost(ok);
if isempty(cost)
    return
end
if cost(1) <= target
    T_be = T(1);                        % already cheaper at the lowest temperature
    return
end
n = find(cost <= target, 1, 'first');
if ~isempty(n)
    T_be = T(n-1) + (target - cost(n-1)) * (T(n) - T(n-1)) / (cost(n) - cost(n-1));
end
end

function str = temp_text(T_be, T_list)
% Text for the printed table.
if isnan(T_be)
    str = sprintf('> %g', T_list(end));
elseif T_be <= T_list(1)
    str = sprintf('<= %g', T_list(1));
else
    str = sprintf('%.0f', T_be);
end
end
