function in = project_inputs()
% PROJECT_INPUTS  Every number the team can change lives in this file.
%
%   in = project_inputs() returns one struct, "in", that is passed to the
%   Otto, Brayton, Stirling and comparison files. Change a value here and
%   re-run main.m; nothing else needs editing.
%
%   Lines marked  << DECISION  or  << PLACEHOLDER  are not sourced yet.
%   Settle them (and cite them) before the report.

%% ------------------------------------------------------------------
%  1. SHARED BY ALL THREE CYCLES
%  ------------------------------------------------------------------
in.target_power_kW = 60;      % shaft power every engine must make
                              % (Mod II made 62.3 kW)          << DECISION
in.T_ambient = 300;           % K    air entering Otto and Brayton
in.P_ambient = 101.3;         % kPa
in.k_air     = 1.4;           % specific heat ratio of air
in.cp_air    = 1.005;         % kJ/kg-K
in.cv_air    = 0.718;         % kJ/kg-K
in.R_air     = 0.287;         % kJ/kg-K

%% ------------------------------------------------------------------
%  2. FUELS AND COST    (AFDC Alternative Fuel Price Report, July 2026)
%  ------------------------------------------------------------------
%  Prices are per gasoline-gallon-equivalent (GGE): the amount of each
%  fuel that holds the same energy as one gallon of gasoline.
in.kWh_per_GGE = 33.7;                          % energy in one GGE
in.fuel_names  = {'Gasoline', 'Diesel', 'Natural gas'};
in.fuel_price  = [3.84, 4.32, 3.10];            % $/GGE, national average
                                                % (natural gas = CNG at the pump)
in.gas_price_sweep = 2:0.25:6;                  % $/gal, for cost-vs-price plot

% Which fuels each engine can burn (true = allowed), in fuel_names order.
% Otto: spark ignition runs on gasoline or natural gas (factory CNG cars
% and conversions exist), not diesel. Brayton and Stirling burn fuel
% continuously, so they take all three.
in.can_burn.otto     = [true  false true ];
in.can_burn.brayton  = [true  true  true ];
in.can_burn.stirling = [true  true  true ];
% Assumption: an Otto engine on natural gas keeps its gasoline efficiency.
% << PLACEHOLDER: cite a CNG engine efficiency or keep as a stated assumption.

%% ------------------------------------------------------------------
%  3. OTTO BASELINE (not optimized)
%  ------------------------------------------------------------------
in.otto.r        = 13;        % compression ratio, 2018 Toyota 2.5L A25A-FKS
in.otto.T3       = 2700;      % K, assumed peak combustion temperature
in.otto.eff_real = 0.40;      % peak brake efficiency, EPA benchmark of the
                              % A25A-FKS (SAE 2019-01-0249)
in.otto.MPG      = 31.7;      % MY2024 sedan/wagon real-world MPG without
                              % BEVs/PHEVs (2025 EPA Automotive Trends)
in.otto.LHV      = 43;        % MJ/kg gasoline (only used with an engine map)

% Optional: 10 yearly sedan/wagon horsepower values from EPA Trends.
% Leave empty [] to skip. If filled in, the fleet average is printed next
% to the 60 kW target so the two can be compared.
in.otto.HP_by_year = [];

% Optional: EPA ALPHA engine map saved as a .csv or .xlsx.
% Leave '' to use eff_real above. If a file is given, eff_real is replaced
% by the highest efficiency found on the map. Set the three column names
% to match the headers in your file.
in.otto.map_file      = '';
in.otto.map_col_speed = 'Speed_rpm';     % engine speed, rpm
in.otto.map_col_torque = 'Torque_Nm';    % torque, N-m
in.otto.map_col_fuel  = 'Fuel_gps';      % fuel flow, g/s

%% ------------------------------------------------------------------
%  4. REGENERATIVE BRAYTON (optimized over pressure ratio)
%  ------------------------------------------------------------------
% Swept
in.bray.rp_sweep    = 2:0.25:12;              % pressure ratio
in.bray.T3_sweep    = 1100:100:1600;          % K, turbine inlet temperature
in.bray.regen_sweep = [0 0.80 0.90 0.95];     % regenerator effectiveness

% Fixed (values from the team's Brayton modeling guide)
in.bray.eta_c    = 0.78;      % compressor efficiency
in.bray.eta_t    = 0.85;      % turbine efficiency
in.bray.eta_comb = 0.99;      % combustor efficiency
in.bray.eta_mech = 0.97;      % mechanical / gearbox efficiency
in.bray.dp_loss  = 0.09;      % total pressure loss (regenerator both sides
                              % + combustor: 2% + 3% + 4%)

% Limits
in.bray.T3_max = 1400;        % K, metal turbine limit (ceramic: about 1644)
in.bray.T4_max = Inf;         % K, regenerator inlet limit. Inf = not applied.
                              % Set to the regenerator material limit to use it.

% Sensitivity study: compressor and turbine efficiency moved together
in.bray.eta_sens = 0.75:0.025:0.90;

%% ------------------------------------------------------------------
%  5. STIRLING - Schmidt analysis + regenerator loss (optimized)
%  ------------------------------------------------------------------
% Fixed operating point (Mod II unless noted)
in.stir.p_mean  = 15e6;       % Pa, mean pressure
in.stir.rpm     = 4000;       % engine speed
in.stir.T_hot   = 1093;       % K, heater (820 C tube-wall set point)
in.stir.T_cold  = 330;        % K, cooler                     << not sourced
in.stir.alpha   = 90;         % deg, phase angle
in.stir.N_units = 4;          % cylinder pairs
in.stir.eps     = 0.98;       % regenerator effectiveness      << drives answer
in.stir.R_gas   = 4124;       % J/kg-K, hydrogen
in.stir.gamma   = 1.4;        % hydrogen
in.stir.x_clc   = 0.30/31.2;  % cold clearance ratio (GPU-3)
in.stir.x_cle   = 1.63/31.2;  % hot clearance ratio (GPU-3)

% Swept geometry (every volume is a fraction of the hot swept volume)
in.stir.kappa_sweep = 0.3:0.1:1.1;      % cold / hot swept volume
in.stir.xh_sweep    = 0.4:0.1:1.0;      % heater volume
in.stir.xk_sweep    = 0.05:0.05:0.30;   % cooler volume
in.stir.xr_sweep    = 0.4:0.1:1.0;      % regenerator volume

% Constraint
in.stir.size_cap_L = 0.60;    % max total swept volume, all units  << DECISION

% Fuel-to-shaft steps
in.stir.eta_burner = 0.90;    % burner + preheater efficiency  << PLACEHOLDER
in.stir.eta_mech   = 1.00;    % mechanical efficiency. 1.0 = left out, as in
                              % the handoff. Lower it to add friction.

% Sensitivity studies
in.stir.T_hot_sens = (650:10:820) + 273;   % K
in.stir.eps_sens   = 0.88:0.01:0.98;        % same range as section 8

%% ------------------------------------------------------------------
%  8. REGENERATOR EFFECTIVENESS SENSITIVITY (both cycles)
%  ------------------------------------------------------------------
% Brayton: best design's turbine inlet temperature, pressure ratio
%          re-optimized at each effectiveness.
% Stirling: winning geometry at the design heater temperature.
in.regen_sens = 0.88:0.005:0.98;

%% ------------------------------------------------------------------
%  9. SUMMARY FIGURES (summary_figures.m)
%  ------------------------------------------------------------------
% Miles driven per licensed driver per year, 2024.
% FHWA, Our Nation's Highways 2026:
% https://www.fhwa.dot.gov/policyinformation/pubs/our_nations_highways_2026/drivers.cfm
in.summary.miles_per_year = 13735;

% Tornado chart: each input is moved to its low and high value with
% everything else at the design point. Ranges are the team's judgement
% of a plausible span.                                       << DECISION
% (Fuel price is not in the tornado: it moves the Otto baseline equally.
%  The break-even map in summary_figures.m covers it.)

in.tornado.stir.eps        = [0.90 0.99];
in.tornado.stir.T_hot      = [923 1093];  % K (650 to 820 C)
in.tornado.stir.T_cold     = [300 360];   % K
in.tornado.stir.eta_burner = [0.80 0.95];
in.tornado.stir.eta_mech   = [0.90 1.00];

in.tornado.bray.regen    = [0.85 0.95];
in.tornado.bray.T3       = [1200 1400];   % K
in.tornado.bray.eta_c    = [0.75 0.85];
in.tornado.bray.eta_t    = [0.80 0.90];
in.tornado.bray.dp_loss  = [0.05 0.13];
in.tornado.bray.eta_mech = [0.95 0.99];

% Break-even map: fuel prices to plot, $ per GGE
in.summary.price_axis = 1.5:0.05:5.5;

%% ------------------------------------------------------------------
%  6. REAL ENGINES TO COMPARE THE MODELS AGAINST
%  ------------------------------------------------------------------
% Mod II automotive Stirling (NASA/MTI). Final report: met its goals of
% 60 kW and 38.5 % efficiency "to within a few percent".
% Ernst, NASA CR-190780 (1997), https://ntrs.nasa.gov/citations/19970012689
% The report abstract does not say brake vs indicated or LHV vs HHV.
in.bench.modII_eff      = 0.385;
in.bench.modII_power_kW = 60;
in.bench.modII_fuel     = 'Gasoline';      % ran on unleaded gasoline

% AGT101 automotive gas turbine (Garrett/Ford, NASA/DOE, 1979-1987).
% 74.5 kW regenerated single-shaft engine, ceramic hot section, turbine
% inlet temperature up to 1370 C (1644 K). Specific fuel consumption
% goal 0.18 kg/kW-hr over most of the operating range.
% NASA CR-180891 final report, https://ntrs.nasa.gov/citations/19880010846
% Rated on No. 2 diesel, LHV 4.27e7 J/kg (ASME 85-GT-177).
% THIS IS A DESIGN GOAL, NOT A MEASURED VALUE: the program's all-ceramic
% engine test ran at 1204 C, below the goal temperature.
in.bench.agt_sfc        = 0.18;                        % kg/kW-hr, goal
in.bench.agt_LHV        = 42.7;                        % MJ/kg, No. 2 diesel
in.bench.agt_eff        = 3.6 / (in.bench.agt_sfc * in.bench.agt_LHV);   % = 0.468
in.bench.agt_power_kW   = 74.5;
in.bench.agt_fuel       = 'Diesel';
in.bench.agt_label      = 'AGT101 (design goal)';

%% ------------------------------------------------------------------
%  7. HOT-END TEMPERATURE NEEDED TO MATCH THE GASOLINE OTTO ENGINE
%  ------------------------------------------------------------------
% Temperatures tried for each engine (wide on purpose; the material
% limits are drawn on the plot, not applied here).
in.breakeven.T_hot_sweep = 400:5:1400;     % K, Stirling heater temperature
in.breakeven.T3_sweep    = 800:5:1700;     % K, Brayton turbine inlet temperature

end
