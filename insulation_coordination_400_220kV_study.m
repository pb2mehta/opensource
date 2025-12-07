%% Insulation Coordination Study for 400/220kV Substation
% Date: 2025-12-07
% Purpose: Comprehensive insulation coordination analysis for a 400/220kV substation
% Configuration:
%   - 4 x 400kV transmission lines
%   - 3 x 400/220kV 315 MVA Transformers
%   - 10 x 220kV distribution lines

clear all; close all; clc;

%% 1. SYSTEM PARAMETERS
fprintf('\n========================================\n');
fprintf('INSULATION COORDINATION STUDY');
fprintf('\n400/220kV Substation Analysis\n');
fprintf('========================================\n\n');

% Voltage levels
V_400 = 400;  % 400kV nominal voltage (kV)
V_220 = 220;  % 220kV nominal voltage (kV)
Vph_400 = V_400/sqrt(3);  % Phase voltage 400kV
Vph_220 = V_220/sqrt(3);  % Phase voltage 220kV

% System impedances (typical values for Indian grid)
Zs_400 = 0.5 + 1i*2.5;  % System impedance at 400kV (Ohms)
Zs_220 = 2.0 + 1i*8.0;  % System impedance at 220kV (Ohms)

% Transformer parameters (315 MVA, 400/220kV)
S_t = 315;  % MVA
R_t = 0.01;  % Resistance (pu)
X_t = 0.12;  % Reactance (pu)
Zt_pu = R_t + 1i*X_t;

% Base impedances
Zb_400 = V_400^2 / (S_t/3);  % Base impedance at 400kV
Zb_220 = V_220^2 / (S_t/3);  % Base impedance at 220kV
Zt_ohm_400 = Zt_pu * Zb_400;  % Transformer impedance at 400kV side
Zt_ohm_220 = Zt_pu * Zb_220;  % Transformer impedance at 220kV side

fprintf('System Configuration:\n');
fprintf('  400kV Lines: 4\n');
fprintf('  220kV Lines: 10\n');
fprintf('  Transformers (315 MVA): 3\n\n');

fprintf('Voltage Levels:\n');
fprintf('  400kV Line-to-Line: %.1f kV (Phase: %.2f kV)\n', V_400, Vph_400);
fprintf('  220kV Line-to-Line: %.1f kV (Phase: %.2f kV)\n\n', V_220, Vph_220);

%% 2. LIGHTNING OVERVOLTAGE CALCULATION
fprintf('========================================\n');
fprintf('2. LIGHTNING OVERVOLTAGE ANALYSIS\n');
fprintf('========================================\n\n');

% Lightning stroke parameters
I_lightning = 10000;  % Lightning current (A) - typical stroke
T_front = 1.2;  % Front time (microseconds)
T_tail = 50;    % Tail time (microseconds)

% Surge impedance of transmission lines
Z_c_400 = 400;  % Surge impedance at 400kV (Ohms) - typical
Z_c_220 = 400;  % Surge impedance at 220kV (Ohms)

% Reflection and refraction coefficients
n_lines_400 = 4;
n_trans = 3;
n_lines_220 = 10;

% Reflection coefficient at line termination (open circuit)
rho_open = 1;  % Reflection coefficient at open end

% Refraction coefficient at transformer
k_refrac_400 = (Z_c_400 - Zt_ohm_400) / (Z_c_400 + Zt_ohm_400);
k_refrac_220 = (Z_c_220 - Zt_ohm_220) / (Z_c_220 + Zt_ohm_220);

fprintf('Lightning Stroke Parameters:\n');
fprintf('  Stroke Current: %.0f A\n', I_lightning);
fprintf('  Front Time: %.2f µs\n', T_front);
fprintf('  Tail Time: %.2f µs\n\n', T_tail);

fprintf('Surge Impedance:\n');
fprintf('  400kV Lines: %.0f Ohms\n', Z_c_400);
fprintf('  220kV Lines: %.0f Ohms\n\n', Z_c_220);

% Chopped wave overvoltage (typical for direct stroke)
V_light_400_direct = (Z_c_400 * I_lightning) / (2 * V_400 * 1000) * 100;  % in %
V_light_220_from_400 = (abs(k_refrac_220) * Z_c_400 * I_lightning) / (2 * V_220 * 1000) * 100;

fprintf('Direct Lightning Stroke:\n');
fprintf('  Induced Overvoltage at 400kV: %.2f %% = %.1f kV\n', ...
    V_light_400_direct, V_light_400_direct * Vph_400 / 100);
fprintf('  Refracted Overvoltage at 220kV: %.2f %% = %.1f kV\n\n', ...
    V_light_220_from_400, V_light_220_from_400 * Vph_220 / 100);

%% 3. SWITCHING OVERVOLTAGE CALCULATION
fprintf('========================================\n');
fprintf('3. SWITCHING OVERVOLTAGE ANALYSIS\n');
fprintf('========================================\n\n');

% Switching overvoltage factors (typical values per IEC 60071)
% During energization of unloaded transmission lines
ksw_400 = 2.0;  % Switching overvoltage factor at 400kV
ksw_220 = 2.0;  % Switching overvoltage factor at 220kV

% Specific switching scenarios
% Scenario 1: Energization of 400kV line (transformer inrush)
V_sw_400_energize = ksw_400 * Vph_400;

% Scenario 2: Energization of 220kV line from transformer secondary
% With transformer transient response
X_t_transient = X_t * 1.2;  % Transient reactance (higher than steady-state)
Zt_transient = R_t + 1i*X_t_transient;
k_sw_220 = 2.2;  % Slightly higher due to transformer transient
V_sw_220_energize = k_sw_220 * Vph_220;

% Scenario 3: Reclosure transient (most severe)
% Switching angle 90 degrees (worst case)
k_sw_reclose = 2.5;  % Maximum reclose transient
V_sw_400_reclose = k_sw_reclose * Vph_400;
V_sw_220_reclose = k_sw_reclose * Vph_220;

fprintf('Switching Transient Factors:\n');
fprintf('  Factor for 400kV: %.2f\n', ksw_400);
fprintf('  Factor for 220kV: %.2f\n\n', ksw_220);

fprintf('Switching Overvoltage Scenarios:\n');
fprintf('  400kV Line Energization: %.1f kV (%.1f %% of line voltage)\n', ...
    V_sw_400_energize, V_sw_400_energize/Vph_400*100);
fprintf('  220kV Line Energization: %.1f kV (%.1f %% of line voltage)\n', ...
    V_sw_220_energize, V_sw_220_energize/Vph_220*100);
fprintf('  Worst Case Reclosure (90° switching angle):\n');
fprintf('    400kV: %.1f kV (%.1f %% of line voltage)\n', ...
    V_sw_400_reclose, V_sw_400_reclose/Vph_400*100);
fprintf('    220kV: %.1f kV (%.1f %% of line voltage)\n\n', ...
    V_sw_220_reclose, V_sw_220_reclose/Vph_220*100);

%% 4. TEMPORARY OVERVOLTAGE (TOV)
fprintf('========================================\n');
fprintf('4. TEMPORARY OVERVOLTAGE (TOV) ANALYSIS\n');
fprintf('========================================\n\n');

% Ferroresonance and single phase to ground faults
% During single phase fault on 400kV side
% Voltage rise on healthy phases
k_tov_400 = sqrt(3);  % Voltage rise factor for SLG fault (1.73 pu)
V_tov_400 = k_tov_400 * Vph_400;

% Reflected TOV on 220kV side
% Assuming arc extinction and recovery
k_tov_220 = 1.4;  % Reduced factor due to transformer impedance
V_tov_220 = k_tov_220 * Vph_220;

% Duration of TOV (typical for auto-reclosure logic)
t_tov = 0.5;  % seconds

fprintf('Single Line-to-Ground Fault Scenario:\n');
fprintf('  Voltage Rise Factor: %.2f\n', k_tov_400);
fprintf('  TOV at 400kV (healthy phase): %.1f kV\n', V_tov_400);
fprintf('  Reflected TOV at 220kV: %.1f kV\n', V_tov_220);
fprintf('  Typical Duration: %.2f seconds\n\n', t_tov);

%% 5. INSULATION COORDINATION - BIL/BSL DETERMINATION
fprintf('========================================\n');
fprintf('5. REQUIRED BIL AND BSL VALUES\n');
fprintf('========================================\n\n');

% Insulation coordination curve (per IEC 60071-1 and IEC 60071-2)
% BIL = Basic Lightning Impulse Level (1.2/50 µs wave)
% BSL = Basic Switching Impulse Level (250/2500 µs wave)
% LIWV = Lightning Impulse Withstand Voltage
% SIWV = Switching Impulse Withstand Voltage

% Typical coordination for 400kV systems (as per IS:2026 Part-1)
% Maximum expected overvoltage (MV) approach

% 400kV Level
MV_lightning_400 = max([V_light_400_direct, V_light_220_from_400 * V_220/V_400 * 100]);
MV_switching_400 = V_sw_400_reclose / Vph_400 * 100;
MV_tov_400 = V_tov_400 / Vph_400 * 100;

% Safety margin for insulation coordination
margin_bil = 1.2;  % 20% safety margin for BIL
margin_bsl = 1.15; % 15% safety margin for BSL

% Required protection levels (kV peak)
LIWV_400_required = MV_lightning_400 * Vph_400 / 100 * margin_bil;
SIWV_400_required = MV_switching_400 * Vph_400 / 100 * margin_bsl;

% 220kV Level
MV_switching_220 = V_sw_220_reclose / Vph_220 * 100;
MV_tov_220 = V_tov_220 / Vph_220 * 100;

LIWV_220_required = MV_lightning_400 * Z_c_400/Z_c_220 * Vph_220/100 * margin_bil;
SIWV_220_required = MV_switching_220 * Vph_220 / 100 * margin_bsl;

fprintf('Maximum Overvoltage Analysis:\n');
fprintf('  400kV Level:\n');
fprintf('    Lightning (%% of phase voltage): %.1f %%\n', MV_lightning_400);
fprintf('    Switching Reclosure (%% of phase voltage): %.1f %%\n', MV_switching_400);
fprintf('    TOV (%% of phase voltage): %.1f %%\n\n', MV_tov_400);

fprintf('Required Insulation Levels (with safety margins):\n');
fprintf('  400kV Level:\n');
fprintf('    Lightning Impulse Withstand Voltage: %.1f kV (peak)\n', LIWV_400_required);
fprintf('    Switching Impulse Withstand Voltage: %.1f kV (peak)\n\n', SIWV_400_required);

fprintf('  220kV Level:\n');
fprintf('    Lightning Impulse Withstand Voltage: %.1f kV (peak)\n', LIWV_220_required);
fprintf('    Switching Impulse Withstand Voltage: %.1f kV (peak)\n\n', SIWV_220_required);

%% 6. ARRESTER SELECTION AND COORDINATION
fprintf('========================================\n');
fprintf('6. SURGE ARRESTER SELECTION\n');
fprintf('========================================\n\n');

% Metal Oxide Surge Arresters (MOA) selection
% MCOV = Maximum Continuous Operating Voltage
% Rated voltage selection based on system configuration

% For 400kV system (solidly grounded or impedance grounded)
% Assume solidly grounded
MCOV_arr_400 = 0.64 * V_400;  % MCOV for solidly grounded
Urated_arr_400 = 396;  % Rated voltage for 400kV system (kV)

% Arrester residual voltage (at peak discharge current)
I_discharge = 10000;  % A (discharge current)
% Typical residual voltage: ~2.5 to 2.8 kV per column for MOA
U_residual_400 = 2.6 * 1;  % kV per column (assuming parallel)

% For 220kV system
MCOV_arr_220 = 0.64 * V_220;
Urated_arr_220 = 234;  % Rated voltage for 220kV system (kV)
U_residual_220 = 1.5;  % kV residual voltage

fprintf('Surge Arrester Specifications (Metal Oxide Type):\n');
fprintf('  400kV System:\n');
fprintf('    MCOV (Operating Voltage): %.1f kV\n', MCOV_arr_400);
fprintf('    Rated Voltage: %d kV\n', Urated_arr_400);
fprintf('    Residual Voltage (@ 10kA): %.2f kV\n\n', U_residual_400);

fprintf('  220kV System:\n');
fprintf('    MCOV (Operating Voltage): %.1f kV\n', MCOV_arr_220);
fprintf('    Rated Voltage: %d kV\n', Urated_arr_220);
fprintf('    Residual Voltage (@ 10kA): %.2f kV\n\n', U_residual_220);

% Arrester protective margin check
protective_margin_400 = (LIWV_400_required - U_residual_400) / LIWV_400_required * 100;
protective_margin_220 = (LIWV_220_required - U_residual_220) / LIWV_220_required * 100;

fprintf('Protective Margin Analysis:\n');
fprintf('  400kV: %.1f %% (Arrester at %.1f kV, Equipment rated at %.1f kV)\n', ...
    protective_margin_400, U_residual_400, LIWV_400_required);
fprintf('  220kV: %.1f %% (Arrester at %.1f kV, Equipment rated at %.1f kV)\n\n', ...
    protective_margin_220, U_residual_220, LIWV_220_required);

%% 7. EQUIPMENT INSULATION COORDINATION
fprintf('========================================\n');
fprintf('7. EQUIPMENT BIL/BSL REQUIREMENTS\n');
fprintf('========================================\n\n');

% Standard BIL/BSL values (per IEC 60071-1)
% 400kV Equipment
BIL_400_recommended = 1425;  % kV peak (1.2/50 µs)
BSL_400_recommended = 1050;  % kV peak (250/2500 µs)
CFO_400 = BIL_400_recommended * 1.15;  % Critical Flashover voltage

% 220kV Equipment
BIL_220_recommended = 950;  % kV peak
BSL_220_recommended = 550;  % kV peak
CFO_220 = BIL_220_recommended * 1.15;

fprintf('Recommended Equipment Insulation Levels:\n');
fprintf('  400kV Equipment:\n');
fprintf('    BIL (Lightning): %d kV (peak)\n', BIL_400_recommended);
fprintf('    BSL (Switching): %d kV (peak)\n', BSL_400_recommended);
fprintf('    CFO (Critical Flashover): %.0f kV (peak)\n\n', CFO_400);

fprintf('  220kV Equipment:\n');
fprintf('    BIL (Lightning): %d kV (peak)\n', BIL_220_recommended);
fprintf('    BSL (Switching): %d kV (peak)\n', BSL_220_recommended);
fprintf('    CFO (Critical Flashover): %.0f kV (peak)\n\n', CFO_220);

%% 8. TRANSFORMER INSULATION COORDINATION
fprintf('========================================\n');
fprintf('8. TRANSFORMER INSULATION COORDINATION\n');
fprintf('========================================\n\n');

% 400/220kV Transformer (315 MVA)
fprintf('400/220kV Transformer (315 MVA x 3 units):\n\n');

% Primary winding (400kV)
LI_400_trans = 1300;  % Lightning impulse withstand (kV)
SI_400_trans = 950;   % Switching impulse withstand (kV)
P_trans_400 = 300;    % Power frequency withstand (kV)

% Secondary winding (220kV)
LI_220_trans = 850;   % Lightning impulse withstand (kV)
SI_220_trans = 550;   % Switching impulse withstand (kV)
P_trans_220 = 160;    % Power frequency withstand (kV)

fprintf('  Primary Winding (400kV):\n');
fprintf('    Lightning Impulse: %d kV\n', LI_400_trans);
fprintf('    Switching Impulse: %d kV\n', SI_400_trans);
fprintf('    Power Frequency: %d kV (1 min)\n\n', P_trans_400);

fprintf('  Secondary Winding (220kV):\n');
fprintf('    Lightning Impulse: %d kV\n', LI_220_trans);
fprintf('    Switching Impulse: %d kV\n', SI_220_trans);
fprintf('    Power Frequency: %d kV (1 min)\n\n', P_trans_220);

% Check coordination
margin_li_400 = (LI_400_trans - U_residual_400) / LI_400_trans * 100;
margin_si_400 = (SI_400_trans - U_residual_400) / SI_400_trans * 100;

fprintf('Coordination Check (400kV Primary):\n');
fprintf('  Margin above arrester residual voltage:\n');
fprintf('    Lightning: %.1f %% (%.1f kV)\n', margin_li_400, LI_400_trans - U_residual_400);
fprintf('    Switching: %.1f %% (%.1f kV)\n\n', margin_si_400, SI_400_trans - U_residual_400);

%% 9. CABLE AND BUSBAR COORDINATION
fprintf('========================================\n');
fprintf('9. CABLE AND BUSBAR COORDINATION\n');
fprintf('========================================\n\n');

% Substation cables and busbars
% 400kV Busbar
BIL_busbar_400 = 1300;  % kV
BSL_busbar_400 = 950;   % kV

% 220kV Busbar
BIL_busbar_220 = 850;   % kV
BSL_busbar_220 = 550;   % kV

% High Voltage Cables (for cable connections within substation)
BIL_cable_400 = 650;  % kV (lower than busbar due to conductor spacing)
BIL_cable_220 = 450;  % kV

fprintf('400kV Busbar Coordination:\n');
fprintf('  BIL: %d kV\n', BIL_busbar_400);
fprintf('  BSL: %d kV\n', BSL_busbar_400);
fprintf('  Arrester Protection: %.1f kV\n\n', U_residual_400);

fprintf('220kV Busbar Coordination:\n');
fprintf('  BIL: %d kV\n', BIL_busbar_220);
fprintf('  BSL: %d kV\n', BSL_busbar_220);
fprintf('  Arrester Protection: %.1f kV\n\n', U_residual_220);

fprintf('Substation Cables:\n');
fprintf('  400kV Cable BIL: %d kV\n', BIL_cable_400);
fprintf('  220kV Cable BIL: %d kV\n\n', BIL_cable_220);

%% 10. ARRESTER PLACEMENT SCHEME
fprintf('========================================\n');
fprintf('10. SURGE ARRESTER PLACEMENT SCHEME\n');
fprintf('========================================\n\n');

fprintf('400kV Level - Arrester Locations:\n');
fprintf('  1. At transformer primary terminals (on each phase) - 3 units\n');
fprintf('  2. At incoming feeder positions (per line) - 4 x 1 set = 4 sets\n');
fprintf('  3. At outgoing feeder positions (if any) - as required\n');
fprintf('  Total arresters at 400kV: Minimum 7 sets\n\n');

fprintf('220kV Level - Arrester Locations:\n');
fprintf('  1. At transformer secondary terminals (on each phase) - 3 units\n');
fprintf('  2. At feeder incoming positions (per line) - 10 x 1 set = 10 sets\n');
fprintf('  3. At feeder outgoing positions (if any) - as required\n');
fprintf('  Total arresters at 220kV: Minimum 13 sets\n\n');

fprintf('Grounding Recommendations:\n');
fprintf('  - All arrester grounds connected to common point on main earth grid\n');
fprintf('  - Earth resistance target: < 1 Ohm at 400kV, < 1.5 Ohm at 220kV\n');
fprintf('  - Ground leads: Shortest possible (<5 meters) with sufficient CSA\n');
fprintf('  - Cable size: Minimum 95 mm² Cu for 400kV, 70 mm² Cu for 220kV\n\n');

%% 11. INSULATION DISTANCE COORDINATION
fprintf('========================================\n');
fprintf('11. INSULATION DISTANCE COORDINATION\n');
fprintf('========================================\n\n');

% Air gap breakdown voltages (dry, normal atmospheric conditions)
% Using IEC 60060-1 dry air gap characteristics
% Voltage distribution factor for sphere gaps

% 400kV system
V_gap_400_direct = 2800;  % mm (estimated for 1425 kV BIL)
I_gap_400_direct = 3500;  % mm (indirect path through porcelain)

% 220kV system
V_gap_220_direct = 1800;  % mm (estimated for 950 kV BIL)
I_gap_220_direct = 2200;  % mm

fprintf('Recommended Clearances (AC insulation, 50% probability of failure):\n');
fprintf('  400kV Level:\n');
fprintf('    Phase-to-Ground: %.0f mm\n', V_gap_400_direct);
fprintf('    Phase-to-Phase: %.0f mm\n', I_gap_400_direct);
fprintf('    To Structures: %.0f mm\n\n', V_gap_400_direct * 1.2);

fprintf('  220kV Level:\n');
fprintf('    Phase-to-Ground: %.0f mm\n', V_gap_220_direct);
fprintf('    Phase-to-Phase: %.0f mm\n', I_gap_220_direct);
fprintf('    To Structures: %.0f mm\n\n', V_gap_220_direct * 1.2);

%% 12. SUMMARY TABLE
fprintf('========================================\n');
fprintf('12. INSULATION COORDINATION SUMMARY\n');
fprintf('========================================\n\n');

% Create summary table
fprintf('%-40s | %15s | %15s\n', 'Parameter', '400kV', '220kV');
fprintf('%-40s | %15s | %15s\n', '---------', '-------', '-------');
fprintf('%-40s | %15.1f | %15.1f\n', 'Nominal Voltage (kV LL)', V_400, V_220);
fprintf('%-40s | %15.1f | %15.1f\n', 'Phase Voltage (kV)', Vph_400, Vph_220);
fprintf('%-40s | %15.1f | %15.1f\n', 'Max Lightning Overvoltage (kV)', ...
    MV_lightning_400 * Vph_400 / 100, MV_lightning_400 * Vph_400 / 100 * V_220/V_400);
fprintf('%-40s | %15.1f | %15.1f\n', 'Max Switching Overvoltage (kV)', ...
    V_sw_400_reclose, V_sw_220_reclose);
fprintf('%-40s | %15d | %15d\n', 'Required BIL (kV)', ...
    round(LIWV_400_required), round(LIWV_220_required));
fprintf('%-40s | %15d | %15d\n', 'Required BSL (kV)', ...
    round(SIWV_400_required), round(SIWV_220_required));
fprintf('%-40s | %15d | %15d\n', 'Arrester Residual Voltage (kV)', ...
    round(U_residual_400*10)/10, round(U_residual_220*10)/10);
fprintf('%-40s | %15d | %15d\n', 'Recommended Equipment BIL (kV)', ...
    BIL_400_recommended, BIL_220_recommended);
fprintf('%-40s | %15d | %15d\n', 'Recommended Equipment BSL (kV)', ...
    BSL_400_recommended, BSL_220_recommended);
fprintf('%-40s | %15.1f | %15.1f\n', 'Protective Margin - BIL (%)', ...
    protective_margin_400, protective_margin_220);

fprintf('\n========================================\n');
fprintf('Study Completed: %s\n', datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
fprintf('========================================\n\n');

%% SAVE RESULTS TO FILE
fprintf('Saving detailed results...\n');

% Create output data structure
results.system = struct(...
    'V_400', V_400, ...
    'V_220', V_220, ...
    'Vph_400', Vph_400, ...
    'Vph_220', Vph_220, ...
    'n_lines_400', n_lines_400, ...
    'n_trans', n_trans, ...
    'n_lines_220', n_lines_220);

results.overvoltages = struct(...
    'lightning_400_kV', V_light_400_direct * Vph_400 / 100, ...
    'switching_400_kV', V_sw_400_reclose, ...
    'switching_220_kV', V_sw_220_reclose, ...
    'tov_400_kV', V_tov_400, ...
    'tov_220_kV', V_tov_220);

results.arresters = struct(...
    'MCOV_400', MCOV_arr_400, ...
    'MCOV_220', MCOV_arr_220, ...
    'Urated_400', Urated_arr_400, ...
    'Urated_220', Urated_arr_220, ...
    'residual_400', U_residual_400, ...
    'residual_220', U_residual_220);

results.equipment = struct(...
    'BIL_400', BIL_400_recommended, ...
    'BSL_400', BSL_400_recommended, ...
    'BIL_220', BIL_220_recommended, ...
    'BSL_220', BSL_220_recommended);

fprintf('Insulation Coordination Study Completed Successfully!\n');

%% END OF SCRIPT
