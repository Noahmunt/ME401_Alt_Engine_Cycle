function sm = summary_figures(in, otto, bray, stir)
% SUMMARY_FIGURES  The four figures that answer the project question:
% which engine is cheapest to fuel, and how sure are we?
%
%   sm = summary_figures(in, otto, bray, stir)
%
%   Each alternative engine is shown as a RANGE, not a single number:
%     benchmark = a real engine program: NASA Mod II for Stirling (measured)
%                 and the AGT101 for Brayton (DESIGN GOAL, not measured)
%     high end = our model, which leaves out several real losses, so it
%                is an upper bound
%   The Otto engine is a single measured value (EPA benchmark).
%
%   Figure 1  Fuel cost per mile, every engine on every fuel it can burn
%   Figure 2  Money saved per year compared with today's gasoline car
%   Figure 3  Tornado: which assumption moves each engine's cost the most
%   Figure 4  Break-even map: efficiency needed to beat the gasoline car,
%             at any fuel price

%% ------------------------------------------------------------------
%  1. INPUTS
%  ------------------------------------------------------------------
c_otto = [0.30 0.30 0.30];      % one colour per engine, used in every figure
c_bray = [0.16 0.47 0.84];
c_stir = [0.92 0.41 0.20];

gasoline = strcmp(in.fuel_names, 'Gasoline');
p_gas    = in.fuel_price(gasoline);
miles    = in.summary.miles_per_year;

% Efficiency range of each engine: [measured, model]
eng(1) = struct('name', 'Otto',     'eff', [otto.eff_real otto.eff_real], ...
                'can', in.can_burn.otto,     'color', c_otto, 'meas', 'EPA');
eng(2) = struct('name', 'Brayton',  'eff', [in.bench.agt_eff bray.eff_real], ...
                'can', in.can_burn.brayton,  'color', c_bray, 'meas', in.bench.agt_label);
eng(3) = struct('name', 'Stirling', 'eff', [in.bench.modII_eff stir.eff_real], ...
                'can', in.can_burn.stirling, 'color', c_stir, 'meas', 'Mod II');

% Same car, so miles per GGE scale with efficiency
cost_per_mile = @(eff, price) price ./ (otto.MPG * eff / otto.eff_real);   % $/mile
base_cost = cost_per_mile(otto.eff_real, p_gas);    % today's gasoline car, $/mile

% Rows for figures 1 and 2: every engine on every fuel it can burn,
% grouped by fuel (cheapest fuel first)
[~, fuel_order] = sort(in.fuel_price);
rows = struct('label', {}, 'eng', {}, 'fuel', {}, 'cost', {});
for fu = fuel_order
    for e = 1:numel(eng)
        if eng(e).can(fu)
            r.label = sprintf('%s, %s', eng(e).name, lower(in.fuel_names{fu}));
            r.eng   = e;
            r.fuel  = fu;
            r.cost  = cost_per_mile(eng(e).eff, in.fuel_price(fu));   % [measured model]
            rows(end+1) = r; %#ok<AGROW>
        end
    end
end
n_rows = numel(rows);

%% ------------------------------------------------------------------
%  FIGURE 1 - fuel cost per mile, as a range per engine and fuel
%  ------------------------------------------------------------------
figure('Name', 'Summary 1 - fuel cost per mile');
hold on;
for k = 1:n_rows
    draw_range(rows(k).cost * 100, k, eng(rows(k).eng).color, rows(k).eng == 1, '%.1f');
end
h_base = plot(base_cost * 100 * [1 1], [0.4 n_rows + 0.6], 'k--', 'LineWidth', 1.25);
h_meas = plot(NaN, NaN, 'o', 'Color', [0.2 0.2 0.2], 'MarkerSize', 8, 'LineWidth', 1.5);
h_mod  = plot(NaN, NaN, 'o', 'Color', [0.2 0.2 0.2], 'MarkerSize', 8, ...
              'MarkerFaceColor', [0.2 0.2 0.2]);
set(gca, 'YTick', 1:n_rows, 'YTickLabel', {rows.label}, 'YDir', 'reverse');
ylim([0.4 n_rows + 0.6]);
xlabel('Fuel cost (cents per mile)');
title('Fuel cost per mile: real-engine benchmark (open) and model (filled)');
legend([h_meas h_mod h_base], 'Benchmark (Mod II measured, AGT101 design goal)', 'Model', ...
       sprintf('Gasoline Otto today, %.1f c/mi', base_cost * 100), 'Location', 'northeast');
grid on;

%% ------------------------------------------------------------------
%  FIGURE 2 - money saved per year compared with the gasoline car
%  ------------------------------------------------------------------
figure('Name', 'Summary 2 - annual fuel savings');
hold on;
for k = 1:n_rows
    saved = (base_cost - rows(k).cost) * miles;            % $/yr, positive = saves
    draw_range(saved, k, eng(rows(k).eng).color, rows(k).eng == 1, '$%.0f');
end
plot([0 0], [0.4 n_rows + 0.6], 'k-', 'LineWidth', 1.25);
set(gca, 'YTick', 1:n_rows, 'YTickLabel', {rows.label}, 'YDir', 'reverse');
ylim([0.4 n_rows + 0.6]);
xlabel(sprintf('Fuel money saved per year vs gasoline Otto car ($/yr, %s mi/yr)', ...
       num2str(miles)));
title(sprintf('Annual savings (gasoline Otto car spends $%.0f/yr on fuel)', base_cost * miles));
text(0, n_rows + 0.45, '  saves money  >', 'HorizontalAlignment', 'left');
text(0, n_rows + 0.45, '<  costs more  ', 'HorizontalAlignment', 'right');
grid on;

%% ------------------------------------------------------------------
%  FIGURE 3 - tornado: which assumption matters most (gasoline)
%  ------------------------------------------------------------------
%  Only engine assumptions. Fuel price is left out on purpose: it moves
%  the gasoline Otto baseline by the same factor, so it cannot change
%  which engine wins. Figure 4 covers fuel price.
t = in.tornado;
s = in.stir;
w = stir.winner;
b = bray.best;

% Stirling: design point, then each input at its low and high value
stir_eff = @(eps, Th, Tc, burner, mech) ...
    schmidt_eff(w, Th, Tc, eps, s) * burner * mech;
st_base = stir_eff(s.eps, s.T_hot, s.T_cold, s.eta_burner, s.eta_mech);
st_names = {'Regenerator effectiveness', 'Heater temperature (K)', ...
            'Cooler temperature (K)', 'Burner efficiency', 'Mechanical efficiency'};
st_lo_hi = [t.stir.eps; t.stir.T_hot; t.stir.T_cold; t.stir.eta_burner; t.stir.eta_mech];
st_eff = zeros(5, 2);
for j = 1:2
    st_eff(1, j) = stir_eff(t.stir.eps(j), s.T_hot, s.T_cold, s.eta_burner, s.eta_mech);
    st_eff(2, j) = stir_eff(s.eps, t.stir.T_hot(j), s.T_cold, s.eta_burner, s.eta_mech);
    st_eff(3, j) = stir_eff(s.eps, s.T_hot, t.stir.T_cold(j), s.eta_burner, s.eta_mech);
    st_eff(4, j) = stir_eff(s.eps, s.T_hot, s.T_cold, t.stir.eta_burner(j), s.eta_mech);
    st_eff(5, j) = stir_eff(s.eps, s.T_hot, s.T_cold, s.eta_burner, t.stir.eta_mech(j));
end
st_cost = cost_per_mile(st_eff, p_gas);

% Brayton: pressure ratio re-optimized at every point
br_base = bray_best_eff(in, b.T3, b.regen, in.bray.eta_c, in.bray.eta_t, ...
                        in.bray.dp_loss, in.bray.eta_mech);
br_names = {'Regenerator effectiveness', 'Turbine inlet temp. (K)', ...
            'Compressor efficiency', 'Turbine efficiency', 'Pressure loss', ...
            'Mechanical efficiency'};
br_lo_hi = [t.bray.regen; t.bray.T3; t.bray.eta_c; t.bray.eta_t; t.bray.dp_loss; t.bray.eta_mech];
br_eff = zeros(6, 2);
c = in.bray;
for j = 1:2
    br_eff(1, j) = bray_best_eff(in, b.T3, t.bray.regen(j), c.eta_c, c.eta_t, c.dp_loss, c.eta_mech);
    br_eff(2, j) = bray_best_eff(in, t.bray.T3(j), b.regen, c.eta_c, c.eta_t, c.dp_loss, c.eta_mech);
    br_eff(3, j) = bray_best_eff(in, b.T3, b.regen, t.bray.eta_c(j), c.eta_t, c.dp_loss, c.eta_mech);
    br_eff(4, j) = bray_best_eff(in, b.T3, b.regen, c.eta_c, t.bray.eta_t(j), c.dp_loss, c.eta_mech);
    br_eff(5, j) = bray_best_eff(in, b.T3, b.regen, c.eta_c, c.eta_t, t.bray.dp_loss(j), c.eta_mech);
    br_eff(6, j) = bray_best_eff(in, b.T3, b.regen, c.eta_c, c.eta_t, c.dp_loss, t.bray.eta_mech(j));
end
br_cost = cost_per_mile(br_eff, p_gas);

figure('Name', 'Summary 3 - what matters most');
draw_tornado(1, 'Brayton model on gasoline', br_names, br_lo_hi, br_cost, ...
             cost_per_mile(br_base, p_gas), base_cost, c_bray);
draw_tornado(2, 'Stirling model on gasoline', st_names, st_lo_hi, st_cost, ...
             cost_per_mile(st_base, p_gas), base_cost, c_stir);

%% ------------------------------------------------------------------
%  FIGURE 4 - break-even map
%  ------------------------------------------------------------------
%  An engine on a fuel costing p ($/GGE) matches today's gasoline car when
%  its efficiency is  eff_otto * p / p_gasoline.  Above the line = cheaper.
p_axis   = in.summary.price_axis;
eff_need = otto.eff_real * p_axis / p_gas;

figure('Name', 'Summary 4 - break-even map');
hold on;
top = 65;
fill([p_axis, fliplr(p_axis)], [eff_need * 100, top * ones(size(p_axis))], ...
     [0.88 0.95 0.88], 'EdgeColor', 'none');                         % cheaper zone
h_need = plot(p_axis, eff_need * 100, 'k-', 'LineWidth', 2);
% each engine's efficiency range, drawn at the price of each fuel it burns
offset = [0 -0.09 0.09];                                            % Otto, Brayton, Stirling
h_eng = zeros(1, 3);
for fu = 1:numel(in.fuel_names)
    x = in.fuel_price(fu);
    plot(x * [1 1], [0 top], 'k:', 'LineWidth', 0.75);
    text(x, 2, sprintf('%s\n$%.2f', in.fuel_names{fu}, x), 'HorizontalAlignment', 'center', ...
         'VerticalAlignment', 'bottom', 'BackgroundColor', 'w');
    for e = 1:3
        if ~eng(e).can(fu), continue; end
        xe = x + offset(e);
        if e == 1
            h_eng(e) = plot(xe, eng(e).eff(1) * 100, 'o', 'Color', eng(e).color, ...
                            'MarkerFaceColor', eng(e).color, 'MarkerSize', 8);
        else
            h_eng(e) = plot(xe * [1 1], eng(e).eff * 100, '-', 'Color', eng(e).color, 'LineWidth', 5);
            plot(xe, eng(e).eff(1) * 100, 'o', 'Color', eng(e).color, 'MarkerFaceColor', 'w', ...
                 'MarkerSize', 8, 'LineWidth', 1.5);
            plot(xe, eng(e).eff(2) * 100, 'o', 'Color', eng(e).color, ...
                 'MarkerFaceColor', eng(e).color, 'MarkerSize', 8);
        end
    end
end
text(p_axis(1) + 0.1, top - 3, 'Above the line: cheaper to fuel than today''s gasoline car', ...
     'FontWeight', 'bold');
xlim(p_axis([1 end]));
ylim([0 top]);
xlabel('Fuel price ($ per gasoline gallon equivalent)');
ylabel('Fuel-to-shaft efficiency (%)');
title('Efficiency needed to beat the gasoline Otto car, at any fuel price');
legend([h_need h_eng], 'Break-even efficiency', sprintf('Otto (measured %.0f%%)', otto.eff_real * 100), ...
       sprintf('Brayton: AGT101 goal %.1f%% (open), model %.1f%% (filled)', eng(2).eff * 100), ...
       sprintf('Stirling: Mod II %.1f%% (open) to model %.0f%% (filled)', eng(3).eff * 100), ...
       'Location', 'southoutside', 'Orientation', 'horizontal');
grid on;

%% ------------------------------------------------------------------
%  SAVE + PRINT RESULTS
%  ------------------------------------------------------------------
sm.rows = rows;
sm.base_cost = base_cost;
sm.tornado.stir = struct('names', {st_names}, 'lo_hi', st_lo_hi, 'cost', st_cost);
sm.tornado.bray = struct('names', {br_names}, 'lo_hi', br_lo_hi, 'cost', br_cost);

fprintf('\n===== SUMMARY: FUEL COST, BENCHMARK ENGINE AND MODEL =====\n');
fprintf('Gasoline Otto car: %.1f c/mi, $%.0f per year at %s mi/yr\n', ...
        base_cost * 100, base_cost * miles, num2str(miles));
fprintf('%-24s %18s %24s\n', 'Engine, fuel', 'c/mi (bench - model)', '$/yr saved (bench - model)');
for k = 1:n_rows
    saved = (base_cost - rows(k).cost) * miles;
    fprintf('%-24s %8.1f - %-8.1f %11.0f - %-11.0f\n', rows(k).label, ...
            rows(k).cost(1) * 100, rows(k).cost(2) * 100, saved(1), saved(2));
end
fprintf('\nBiggest cost driver (gasoline): Brayton = %s, Stirling = %s\n', ...
        biggest(br_names, br_cost), biggest(st_names, st_cost));

end


%% ==================================================================
%  HELPERS
%  ==================================================================
function draw_range(vals, y, color, single_point, fmt)
% One row: open marker = measured engine, filled = model, line between.
if single_point
    plot(vals(1), y, 'o', 'Color', color, 'MarkerFaceColor', color, 'MarkerSize', 8);
    text(vals(1), y, ['   ' sprintf(fmt, vals(1))], 'VerticalAlignment', 'middle');
    return
end
plot(vals, [y y], '-', 'Color', color, 'LineWidth', 4);
plot(vals(1), y, 'o', 'Color', color, 'MarkerFaceColor', 'w', 'MarkerSize', 8, 'LineWidth', 1.5);
plot(vals(2), y, 'o', 'Color', color, 'MarkerFaceColor', color, 'MarkerSize', 8);
[~, lo] = min(vals);  [~, hi] = max(vals);
text(vals(lo), y, [sprintf(fmt, vals(lo)) '   '], 'HorizontalAlignment', 'right');
text(vals(hi), y, ['   ' sprintf(fmt, vals(hi))], 'HorizontalAlignment', 'left');
end

function draw_tornado(k, ttl, names, lo_hi, cost, base, otto_cost, color)
% One tornado panel. Bars run from the design-point cost to the cost with
% that input at its low / high value, biggest effect at the top.
subplot(1, 2, k);
hold on;
span = abs(cost(:, 2) - cost(:, 1));
[~, order] = sort(span, 'descend');
n = numel(order);
for r = 1:n
    i = order(r);
    for j = 1:2
        x0 = min(base, cost(i, j));  wdt = abs(cost(i, j) - base);
        shade = color;
        if j == 1, shade = 1 - 0.45 * (1 - color); end          % low value lighter
        if wdt > 0
            rectangle('Position', [x0 * 100, r - 0.35, wdt * 100, 0.7], ...
                      'FaceColor', shade, 'EdgeColor', 'none');
        end
        if cost(i, j) < base, ha = 'right'; else, ha = 'left'; end
        text(cost(i, j) * 100, r, sprintf(' %g ', lo_hi(i, j)), 'HorizontalAlignment', ha, ...
             'FontSize', 8);
    end
end
plot(base * 100 * [1 1], [0.4 n + 0.6], 'k-', 'LineWidth', 1);
h_o = plot(otto_cost * 100 * [1 1], [0.4 n + 0.6], 'k--', 'LineWidth', 1.25);
set(gca, 'YTick', 1:n, 'YTickLabel', names(order), 'YDir', 'reverse');
ylim([0.4 n + 0.6]);
x_all = [cost(:); base; otto_cost] * 100;
pad   = 0.12 * (max(x_all) - min(x_all));
xlim([min(x_all) - pad, max(x_all) + pad]);
xlabel('Fuel cost (cents per mile)   [light = low end of range, dark = high end]');
title(sprintf('%s (design %.1f c/mi)', ttl, base * 100));
legend(h_o, sprintf('Gasoline Otto %.1f c/mi', otto_cost * 100), 'Location', 'southeast');
grid on;
end

function eff = schmidt_eff(w, T_hot, T_cold, eps, s)
cyc = schmidt_cycle(w.kappa, w.x_h, w.x_k, w.x_r, T_hot, T_cold, eps, s);
eff = cyc.eff;
end

function eff = bray_best_eff(in, T3, regen, eta_c, eta_t, dp_loss, eta_mech)
% Best fuel-to-shaft efficiency over the pressure-ratio sweep.
in.bray.dp_loss  = dp_loss;
in.bray.eta_mech = eta_mech;
eff = -Inf;
for i = 1:numel(in.bray.rp_sweep)
    pt = brayton_point(in.bray.rp_sweep(i), T3, regen, eta_c, eta_t, in);
    if pt.w_net > 0 && pt.eff > eff
        eff = pt.eff;
    end
end
end

function str = biggest(names, cost)
[~, i] = max(abs(cost(:, 2) - cost(:, 1)));
str = sprintf('%s (%.1f c/mi swing)', names{i}, abs(cost(i, 2) - cost(i, 1)) * 100);
end
