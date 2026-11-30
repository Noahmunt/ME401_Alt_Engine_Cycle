function out = schmidt_cycle(kappa, x_h, x_k, x_r, T_hot, T_cold, eps, s)
% SCHMIDT_CYCLE  Schmidt (isothermal) analysis of one Stirling design.
%
%   out = schmidt_cycle(kappa, x_h, x_k, x_r, T_hot, T_cold, eps, s)
%
%   The engine is solved at "unit size": every volume is a fraction of the
%   hot swept volume, and pressure is a fraction of the mean pressure.
%   stirling_optimizer.m scales the result up to the target power.
%
%   kappa   cold swept volume / hot swept volume
%   x_h     heater volume      / hot swept volume
%   x_k     cooler volume      / hot swept volume
%   x_r     regenerator volume / hot swept volume
%   T_hot   heater and expansion space temperature, K
%   T_cold  cooler and compression space temperature, K
%   eps     regenerator effectiveness (1 = perfect)
%   s       the Stirling inputs (in.stir), for clearances, phase angle, gas

%% ------------------------------------------------------------------
%  1. CRANK ANGLES
%  ------------------------------------------------------------------
theta = linspace(0, 2*pi, 721);         % one full turn, 0.5 degree steps
alpha = s.alpha * pi / 180;             % phase angle, rad

%% ------------------------------------------------------------------
%  2. VOLUMES at each crank angle (two pistons, sinusoidal motion)
%  ------------------------------------------------------------------
V_c = s.x_clc * kappa + 0.5 * kappa * (1 + cos(theta));     % compression space
V_e = s.x_cle         + 0.5 * (1 + cos(theta + alpha));     % expansion space

dVc = -0.5 * kappa * sin(theta);        % change in V_c per radian
dVe = -0.5 * sin(theta + alpha);        % change in V_e per radian

%% ------------------------------------------------------------------
%  3. PRESSURE at each crank angle (ideal gas law, fixed gas mass)
%  ------------------------------------------------------------------
T_r = (T_hot - T_cold) / log(T_hot / T_cold);   % regenerator, log-mean temp

S = V_c/T_cold + x_k/T_cold + x_r/T_r + x_h/T_hot + V_e/T_hot;

mean_inv_S = trapz(theta, 1 ./ S) / (2*pi);
p = (1 ./ S) / mean_inv_S;              % pressure / mean pressure

%% ------------------------------------------------------------------
%  4. WORK AND HEAT per cycle (divided by p_mean * hot swept volume)
%  ------------------------------------------------------------------
W_c = trapz(theta, p .* dVc);           % compression space (negative)
W_e = trapz(theta, p .* dVe);           % expansion space (positive)

W   = W_c + W_e;                        % net work
Q_h = W_e;                              % heater heat with a perfect regenerator

%% ------------------------------------------------------------------
%  5. REGENERATOR LOSS (Martini's isothermal second-order approach)
%  ------------------------------------------------------------------
%  Find how much gas moves in and out of the hot side each cycle, the
%  heat the regenerator must store for it, and charge the shortfall to
%  the heater.
m_hot   = p .* (x_h + V_e) / T_hot;     % hot-side gas mass (times R)
delta_m = max(m_hot) - min(m_hot);      % mass swing through the regenerator

cp_over_R = s.gamma / (s.gamma - 1);    % cp / R for the working gas

Q_regen = delta_m * cp_over_R * (T_hot - T_cold);
Q_rloss = (1 - eps) * Q_regen;

%% ------------------------------------------------------------------
%  6. EFFICIENCY
%  ------------------------------------------------------------------
eff = W / (Q_h + Q_rloss);

%% ------------------------------------------------------------------
%  7. SAVE RESULTS
%  ------------------------------------------------------------------
out.theta   = theta;
out.V_c     = V_c;
out.V_e     = V_e;
out.p       = p;                % pressure / mean pressure
out.W       = W;                % W-hat in the handoff
out.Q_h     = Q_h;
out.Q_regen = Q_regen;
out.Q_rloss = Q_rloss;
out.delta_m = delta_m;          % mass swing (times R)
out.mean_inv_S = mean_inv_S;    % used to find the gas mass
out.eff     = eff;
out.loss_share = Q_rloss / (Q_h + Q_rloss);    % share of heat in lost to regen

end
