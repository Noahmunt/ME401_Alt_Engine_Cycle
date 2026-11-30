function pt = brayton_point(rp, T3, regen, eta_c, eta_t, in)
% BRAYTON_POINT  Runs the Brayton cycle once.
%
%   pt = brayton_point(rp, T3, regen, eta_c, eta_t, in) returns the
%   temperatures, work, heat and efficiency for one pressure ratio (rp),
%   turbine inlet temperature (T3, K), regenerator effectiveness (regen)
%   and compressor / turbine efficiency (eta_c, eta_t).
%
%   brayton_cycle.m calls this inside its loops.

k  = in.k_air;
cp = in.cp_air;                     % kJ/kg-K
T1 = in.T_ambient;                  % K
e  = (k - 1) / k;                   % isentropic exponent, 0.286 for air

% Compressor (1 -> 2): a real compressor heats the air more than ideal
T2s = T1 * rp^e;                    % ideal exit temperature
T2  = T1 + (T2s - T1) / eta_c;      % real exit temperature

% Turbine (3 -> 4): pressure losses leave less pressure ratio to expand
rp_turbine = rp * (1 - in.bray.dp_loss);
T4s = T3 / rp_turbine^e;            % ideal exit temperature
T4  = T3 - eta_t * (T3 - T4s);      % real exit temperature

% Regenerator (2 -> x): exhaust preheats the compressed air
if T4 > T2
    Tx = T2 + regen * (T4 - T2);
else
    Tx = T2;                        % exhaust too cold to help
end

% Work and heat, per kg of air
w_comp  = cp * (T2 - T1);
w_turb  = cp * (T3 - T4);
w_net   = w_turb - w_comp;
heat_in = cp * (T3 - Tx);

% Efficiency
eff_cycle = w_net / heat_in;
eff       = eff_cycle * in.bray.eta_comb * in.bray.eta_mech;   % fuel to shaft

pt.T2 = T2;
pt.T4 = T4;
pt.Tx = Tx;
pt.T_exhaust = T4 - (Tx - T2);      % energy balance on the regenerator
pt.w_net     = w_net;
pt.heat_in   = heat_in;
pt.eff_cycle = eff_cycle;
pt.eff       = eff;
pt.back_work_ratio = w_comp / w_turb;

end
