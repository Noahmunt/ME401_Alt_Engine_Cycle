function validate_models(in)
% VALIDATE_MODELS  Checks each model against a known answer.
%
%   validate_models(in) prints the model result next to the expected
%   value for each check. Run it after any change to the cycle files.

fprintf('\n===== VALIDATION CHECKS =====\n');
fprintf('%-46s %12s %12s\n', 'Check', 'Model', 'Expected');

%% ------------------------------------------------------------------
%  1. OTTO - textbook ideal efficiency at r = 13, k = 1.4
%  ------------------------------------------------------------------
eff_otto = 1 - 1 / 13^(1.4 - 1);
show('Otto ideal efficiency, r = 13 (%)', eff_otto * 100, 64.2);

%% ------------------------------------------------------------------
%  2. BRAYTON - turn every loss off and compare to the textbook formulas
%  ------------------------------------------------------------------
ideal = in;
ideal.bray.dp_loss  = 0;
ideal.bray.eta_comb = 1;
ideal.bray.eta_mech = 1;

rp = 4;  T3 = 1300;  T1 = in.T_ambient;  k = in.k_air;

pt = brayton_point(rp, T3, 0, 1, 1, ideal);             % no regenerator
show('Brayton simple ideal, rp = 4 (%)', pt.eff * 100, ...
     (1 - 1 / rp^((k-1)/k)) * 100);

pt = brayton_point(rp, T3, 1, 1, 1, ideal);             % perfect regenerator
show('Brayton regenerative ideal, rp = 4 (%)', pt.eff * 100, ...
     (1 - (T1/T3) * rp^((k-1)/k)) * 100);

%% ------------------------------------------------------------------
%  3. STIRLING - GPU-3 validation case from the handoff
%  ------------------------------------------------------------------
%  GPU-3 geometry run as a 90 degree alpha engine:
%  hydrogen, 4.13 MPa, 970 K / 300 K, 2503 rpm
s = in.stir;
s.alpha = 90;
s.gamma = 1.4;
R_gas   = 4124;                         % J/kg-K, hydrogen
p_mean  = 4.13e6;                       % Pa
rpm     = 2503;
T_hot   = 970;
T_cold  = 300;
V_swe   = pi/4 * 0.0699^2 * 0.0312;     % m^3, bore 69.9 mm x stroke 31.2 mm
kappa   = 1;
x_h = 0.59;  x_k = 0.11;  x_r = 0.42;

cyc = schmidt_cycle(kappa, x_h, x_k, x_r, T_hot, T_cold, 1.00, s);

scale    = p_mean * V_swe;                              % J
gas_mass = scale / (R_gas * cyc.mean_inv_S);            % kg

show('GPU-3 gas mass (g)',           gas_mass * 1000,                  0.429);
show('GPU-3 minimum pressure (MPa)', min(cyc.p) * p_mean / 1e6,        2.58);
show('GPU-3 maximum pressure (MPa)', max(cyc.p) * p_mean / 1e6,        6.61);
show('GPU-3 work per cycle (J)',     cyc.W * scale,                    236.5);
show('GPU-3 power (kW)',             cyc.W * scale * rpm / 60 / 1000,  9.86);
show('GPU-3 regenerator mass swing (g)', cyc.delta_m * scale / R_gas * 1000, 0.153);
show('GPU-3 regenerator heat (J)',   cyc.Q_regen * scale,              1476);
show('GPU-3 efficiency, eps = 1.00 (%)', cyc.eff * 100,                69.07);

show('Carnot, 1 - 300/970 (%)',      cyc.eff * 100, (1 - T_cold/T_hot) * 100);

cyc = schmidt_cycle(kappa, x_h, x_k, x_r, T_hot, T_cold, 0.99, s);
show('GPU-3 efficiency, eps = 0.99 (%)', cyc.eff * 100, 66.2);

cyc = schmidt_cycle(kappa, x_h, x_k, x_r, T_hot, T_cold, 0.98, s);
show('GPU-3 efficiency, eps = 0.98 (%)', cyc.eff * 100, 63.6);

cyc = schmidt_cycle(kappa, x_h, x_k, x_r, T_hot, T_cold, 0.95, s);
show('GPU-3 efficiency, eps = 0.95 (%)', cyc.eff * 100, 56.8);

end


%% ==================================================================
%  HELPER - prints one row and flags it if it is more than 1% off
%  ==================================================================
function show(name, model, expected)

if abs(model - expected) > 0.01 * abs(expected)
    flag = '  <-- CHECK';
else
    flag = '';
end
fprintf('%-46s %12.3f %12.3f%s\n', name, model, expected, flag);

end
