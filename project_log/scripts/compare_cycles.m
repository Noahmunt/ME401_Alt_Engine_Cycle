function results = compare_cycles(in, otto, bray, stir)
% COMPARE_CYCLES  Turns each engine's efficiency into a fuel cost.
%
%   results = compare_cycles(in, otto, bray, stir) uses the fuel-to-shaft
%   efficiency of each engine to find the fuel cost per kWh of shaft work
%   and the fuel cost per mile, then plots the comparison.

%% ------------------------------------------------------------------
%  1. INPUTS
%  ------------------------------------------------------------------
engine_names = {'Otto', 'Brayton', 'Stirling'};
eff_ideal    = [otto.eff_ideal, bray.eff_ideal, stir.eff_ideal];
eff_real     = [otto.eff_real,  bray.eff_real,  stir.eff_real];

n_engines = numel(engine_names);
n_fuels   = numel(in.fuel_names);

% Which fuels each engine can burn (rows = engines, columns = fuels),
% set in project_inputs.m. Otto: gasoline or natural gas.
% Brayton and Stirling: all three.
can_burn = [in.can_burn.otto; in.can_burn.brayton; in.can_burn.stirling];

%% ------------------------------------------------------------------
%  2. COST PER kWh OF SHAFT WORK
%  ------------------------------------------------------------------
%  One GGE of any fuel holds kWh_per_GGE of energy. Only "eff" of that
%  becomes shaft work.
cost_per_kWh = NaN(n_engines, n_fuels);

for e = 1:n_engines
    for fu = 1:n_fuels
        if can_burn(e, fu)
            cost_per_kWh(e, fu) = in.fuel_price(fu) / (in.kWh_per_GGE * eff_real(e));
        end
    end
end

%% ------------------------------------------------------------------
%  3. COST PER MILE
%  ------------------------------------------------------------------
%  Same car, so the shaft work needed per mile is the same for every
%  engine. Miles per GGE scale with efficiency.
miles_per_GGE = otto.MPG * eff_real / otto.eff_real;        % one per engine

cost_per_mile = NaN(n_engines, n_fuels);
for e = 1:n_engines
    for fu = 1:n_fuels
        if can_burn(e, fu)
            cost_per_mile(e, fu) = in.fuel_price(fu) / miles_per_GGE(e);
        end
    end
end

% Cost per mile on gasoline as the gasoline price changes
gas_price = in.gas_price_sweep;
cost_vs_gas_price = zeros(n_engines, numel(gas_price));
for e = 1:n_engines
    cost_vs_gas_price(e, :) = gas_price / miles_per_GGE(e);
end

%% ------------------------------------------------------------------
%  4. CHEAPEST OPTION
%  ------------------------------------------------------------------
[lowest_cost, idx]     = min(cost_per_kWh(:));
[best_engine, best_fuel] = ind2sub(size(cost_per_kWh), idx);

%% ------------------------------------------------------------------
%  5. PLOTS
%  ------------------------------------------------------------------
% PLOT 1 - ideal vs real efficiency
figure('Name', 'Efficiency comparison');
bar([eff_ideal; eff_real]' * 100);
set(gca, 'XTickLabel', engine_names);
ylabel('Efficiency (%)');
title('Ideal vs fuel-to-shaft efficiency');
legend('Ideal cycle', 'Model (fuel to shaft)', 'Location', 'best');
grid on;

% PLOT 2 - fuel cost per kWh of shaft work
figure('Name', 'Fuel cost per kWh');
bar(cost_per_kWh);
set(gca, 'XTickLabel', engine_names);
ylabel('Fuel cost ($ per kWh of shaft work)');
title('Fuel-only cost to make shaft work');
legend(in.fuel_names, 'Location', 'best');
grid on;

% PLOT 3 - cost per mile vs gasoline price
figure('Name', 'Cost per mile vs gas price');
plot(gas_price, cost_vs_gas_price * 100, 'LineWidth', 1.5);
xlabel('Gasoline price ($/gal)');
ylabel('Fuel cost (cents per mile)');
title('Fuel cost per mile, all engines on gasoline');
legend(engine_names, 'Location', 'northwest');
grid on;

% PLOT 4 - cost per mile vs natural gas price, every engine on natural gas,
% with the gasoline Otto engine at today's price as the line to beat
ng      = strcmp(in.fuel_names, 'Natural gas');
gasoline = strcmp(in.fuel_names, 'Gasoline');
otto_gas_cost = in.fuel_price(gasoline) / miles_per_GGE(1);    % $/mile
figure('Name', 'Cost per mile vs natural gas price');
hold on;
for e = 1:n_engines
    plot(gas_price, gas_price / miles_per_GGE(e) * 100, 'LineWidth', 1.5);
end
plot(gas_price([1 end]), otto_gas_cost * [1 1] * 100, 'k--', 'LineWidth', 1.5);
plot(in.fuel_price(ng) * [1 1], ylim, 'k:', 'LineWidth', 1);
xlabel('Natural gas price ($ per GGE)');
ylabel('Fuel cost (cents per mile)');
title('Fuel cost per mile, all engines on natural gas');
legend([strcat(engine_names, ' on natural gas'), ...
        {sprintf('Otto on gasoline at $%.2f', in.fuel_price(gasoline)), ...
         'Natural gas price today'}], 'Location', 'northwest');
grid on;

%% ------------------------------------------------------------------
%  6. SAVE + PRINT RESULTS
%  ------------------------------------------------------------------
results.engine_names  = engine_names;
results.eff_ideal     = eff_ideal;
results.eff_real      = eff_real;
results.cost_per_kWh  = cost_per_kWh;       % rows = engines, columns = fuels
results.cost_per_mile = cost_per_mile;
results.miles_per_GGE = miles_per_GGE;
results.best_engine   = engine_names{best_engine};
results.best_fuel     = in.fuel_names{best_fuel};
results.can_burn      = can_burn;
results.otto_gas_cost_per_mile = in.fuel_price(strcmp(in.fuel_names, 'Gasoline')) / miles_per_GGE(1);

fprintf('\n===== COMPARISON =====\n');
fprintf('%-10s %10s %10s %14s\n', 'Engine', 'Ideal %', 'Real %', 'Miles per GGE');
for e = 1:n_engines
    fprintf('%-10s %10.1f %10.1f %14.1f\n', engine_names{e}, ...
            eff_ideal(e) * 100, eff_real(e) * 100, miles_per_GGE(e));
end

fprintf('\nFuel cost, $ per kWh of shaft work (cents per mile):\n');
fprintf('%-10s', 'Engine');
for fu = 1:n_fuels
    fprintf('%18s', in.fuel_names{fu});
end
fprintf('\n');
for e = 1:n_engines
    fprintf('%-10s', engine_names{e});
    for fu = 1:n_fuels
        if can_burn(e, fu)
            fprintf('%18s', sprintf('%.3f (%.1f)', cost_per_kWh(e, fu), ...
                                    cost_per_mile(e, fu) * 100));
        else
            fprintf('%18s', '-');
        end
    end
    fprintf('\n');
end

fprintf('\nLowest fuel cost: %s on %s, $%.3f per kWh of shaft work\n', ...
        results.best_engine, results.best_fuel, lowest_cost);

end
