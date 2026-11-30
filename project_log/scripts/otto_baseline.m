function otto = otto_baseline(in)
% OTTO_BASELINE  Ideal Otto cycle + real engine efficiency (not optimized).
%
%   otto = otto_baseline(in) describes a current gasoline engine so the
%   Brayton and Stirling engines have numbers to beat.
%
%   Points in the cycle:  1 = start of compression   2 = fully compressed
%                         3 = after combustion       4 = fully expanded

%% ------------------------------------------------------------------
%  1. INPUTS
%  ------------------------------------------------------------------
r  = in.otto.r;             % compression ratio
k  = in.k_air;
cv = in.cv_air;             % kJ/kg-K
R  = in.R_air;              % kJ/kg-K
T1 = in.T_ambient;          % K
P1 = in.P_ambient;          % kPa
T3 = in.otto.T3;            % K

%% ------------------------------------------------------------------
%  2. TARGET POWER
%  ------------------------------------------------------------------
otto.target_power_kW = in.target_power_kW;

if isempty(in.otto.HP_by_year)
    otto.fleet_power_kW = NaN;                           % no data given
else
    otto.fleet_power_kW = mean(in.otto.HP_by_year) * 0.7457;   % hp -> kW
end

%% ------------------------------------------------------------------
%  3. IDEAL OTTO CYCLE
%  ------------------------------------------------------------------
T2 = T1 * r^(k-1);          % compression (isentropic)
P2 = P1 * r^k;
P3 = P2 * T3 / T2;          % combustion (constant volume)
T4 = T3 / r^(k-1);          % expansion (isentropic)
P4 = P3 / r^k;

heat_in  = cv * (T3 - T2);  % kJ/kg
heat_out = cv * (T4 - T1);  % kJ/kg
net_work = heat_in - heat_out;

eff_ideal = 1 - 1 / r^(k-1);

v1  = R * T1 / P1;          % m^3/kg
v2  = v1 / r;
MEP = net_work / (v1 - v2); % kPa

%% ------------------------------------------------------------------
%  4. REAL EFFICIENCY
%  ------------------------------------------------------------------
eff_real = in.otto.eff_real;            % EPA benchmark value

if ~isempty(in.otto.map_file)           % replace it if a map file is given
    map    = readtable(in.otto.map_file);
    speed  = map.(in.otto.map_col_speed);     % rpm
    torque = map.(in.otto.map_col_torque);    % N-m
    fuel   = map.(in.otto.map_col_fuel);      % g/s

    power      = torque .* speed * 2*pi / 60 / 1000;   % kW
    fuel_power = fuel * in.otto.LHV;                   % kW  (g/s * kJ/g)
    eff_map    = power ./ fuel_power;

    keep     = fuel > 0 & power > 0;    % ignore idle and motoring points
    eff_real = max(eff_map(keep));
end

%% ------------------------------------------------------------------
%  5. LOSSES
%  ------------------------------------------------------------------
total_loss = eff_ideal - eff_real;      % what the ideal cycle leaves out

%% ------------------------------------------------------------------
%  6. CHECK
%  ------------------------------------------------------------------
check_error = abs(eff_ideal - net_work / heat_in);
if check_error > 1e-6
    warning('Otto check failed: efficiency does not equal net work / heat in.');
end

%% ------------------------------------------------------------------
%  7. PLOT - P-v diagram of the ideal cycle
%  ------------------------------------------------------------------
v_line = linspace(v2, v1, 100);
P_compression = P1 * (v1 ./ v_line).^k;     % 1 -> 2
P_expansion   = P3 * (v2 ./ v_line).^k;     % 3 -> 4

figure('Name', 'Otto P-v diagram');
plot(v_line, P_compression, 'b-', 'LineWidth', 1.5); hold on;
plot(v_line, P_expansion,   'r-', 'LineWidth', 1.5);
plot([v2 v2], [P2 P3], 'k-', 'LineWidth', 1.5);     % 2 -> 3
plot([v1 v1], [P4 P1], 'k-', 'LineWidth', 1.5);     % 4 -> 1
text(v1, P1, '  1'); text(v2, P2, '  2');
text(v2, P3, '  3'); text(v1, P4, '  4');
xlabel('Specific volume (m^3/kg)');
ylabel('Pressure (kPa)');
title(sprintf('Ideal Otto cycle, r = %g', r));
legend('Compression', 'Expansion', 'Location', 'northeast');
grid on;

%% ------------------------------------------------------------------
%  8. SAVE + PRINT RESULTS
%  ------------------------------------------------------------------
otto.T = [T1 T2 T3 T4];         % K
otto.P = [P1 P2 P3 P4];         % kPa
otto.net_work   = net_work;     % kJ/kg
otto.MEP        = MEP;          % kPa
otto.eff_ideal  = eff_ideal;
otto.eff_real   = eff_real;
otto.total_loss = total_loss;
otto.MPG        = in.otto.MPG;

fprintf('\n===== OTTO BASELINE =====\n');
fprintf('Target power (kW):          %.1f\n', otto.target_power_kW);
if ~isnan(otto.fleet_power_kW)
    fprintf('Fleet average power (kW):   %.1f\n', otto.fleet_power_kW);
end
fprintf('Ideal efficiency (%%):       %.1f\n', eff_ideal * 100);
fprintf('Real peak efficiency (%%):   %.1f\n', eff_real * 100);
fprintf('Lost to real effects (%%):   %.1f\n', total_loss * 100);
fprintf('Peak pressure P3 (kPa):     %.0f\n', P3);
fprintf('Baseline MPG:               %.1f\n', otto.MPG);

end
