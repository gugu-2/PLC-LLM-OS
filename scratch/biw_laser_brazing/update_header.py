# -*- coding: utf-8 -*-
import sys

with open('scratch/biw_laser_brazing/gen_header_io_var.py', 'r', encoding='utf-8') as f:
    text = f.read()

input_vars = [
    '    (* ==================== DYNAMIC 250 Hz GALVO SCANNER OSCILLATION SIGNALS ==================== *)',
    '    bGalvoScannerEnableCmd              : BOOL;         (* Master enable for 2-axis high-speed galvo scanner oscillation [BOOL] *)',
    '    rGalvoOscillationFreqHz             : REAL;         (* Dynamic galvo scanner oscillation frequency [Hz] (nominal 250.0 Hz) [Hz] *)',
    '    rGalvoOscillationAmpTransverseMM    : REAL;         (* Transverse beam oscillation amplitude across roof ditch [mm] *)',
    '    rGalvoOscillationAmpLongitudinalMM  : REAL;         (* Longitudinal beam oscillation amplitude along seam axis [mm] *)',
    '    nGalvoOscillationPattern            : DINT;         (* 1:Transverse Line, 2:Circular Wobble, 3:Lemniscate Figure-8 [DINT] *)',
    '    rGalvoMirrorX_PositionFeedbackMRad  : REAL;         (* Galvanometer mirror X angular position feedback [mrad] *)',
    '    rGalvoMirrorY_PositionFeedbackMRad  : REAL;         (* Galvanometer mirror Y angular position feedback [mrad] *)',
    '    bGalvoDriverFaultChA                : BOOL;         (* Galvo X-axis amplifier servo fault Channel A [BOOL] *)',
    '    bGalvoDriverFaultChB                : BOOL;         (* Galvo Y-axis amplifier servo fault Channel B [BOOL] *)',
    '    ',
    '    (* ==================== IN-LINE PYROMETER CLOSED-LOOP TEMPERATURE SIGNALS ==================== *)',
    '    bPyrometerClosedLoopControlEnable   : BOOL;         (* Active pyrometer feedback power trim enable [BOOL] *)',
    '    rPyrometerTargetTempDegC            : REAL;         (* Target braze pool surface temperature setpoint [deg C] *)',
    '    rPyrometerPID_Kp                    : REAL;         (* Closed-loop proportional gain [kW/deg C] *)',
    '    rPyrometerPID_Ki                    : REAL;         (* Closed-loop integral gain [kW/(deg C*s)] *)',
    '    rPyrometerPID_Kd                    : REAL;         (* Closed-loop derivative gain [kW*s/deg C] *)',
    '    rPyrometerLaserPowerTrimMaxKW       : REAL;         (* Maximum permissible closed-loop power trim authority [kW] *)',
    '    ',
    '    (* ==================== SAFETY ENCLOSURE NEGATIVE PRESSURE SIGNALS ==================== *)',
    '    rEnclosureDifferentialPressurePa    : REAL;         (* Enclosure static negative differential pressure [Pa] *)',
    '    rEnclosurePressureLL_TripLimitPa    : REAL;         (* Enclosure containment loss low-low trip limit [Pa] *)',
    '    bEnclosureExhaustDamperOpenChA      : BOOL;         (* Fume extraction ventilation damper opened Ch A [BOOL] *)',
    '    bEnclosureExhaustDamperOpenChB      : BOOL;         (* Fume extraction ventilation damper opened Ch B [BOOL] *)',
    '    ',
    '    (* ==================== DUAL-CAPSTAN WIRE FEED FORWARD COMPENSATION SIGNALS ==================== *)',
    '    bDualCapstanFeedForwardEnable       : BOOL;         (* Dynamic acceleration feed-forward enable [BOOL] *)',
    '    rWireFeedForwardLeadTimeSec         : REAL;         (* Lead-lag feed-forward lead time constant T_lead [s] *)',
    '    rWireFeedForwardLagTimeSec          : REAL;         (* Lead-lag feed-forward lag filter time constant T_lag [s] *)',
    '    nFillerWireAlloyType                : DINT;         (* Filler wire material index: 1:CuSi3, 2:CuAl8 [DINT] *)'
]

output_vars = [
    '    (* ==================== DYNAMIC GALVO SCANNER CONTROLLER OUTPUTS ==================== *)',
    '    bGalvoScannerActive                 : BOOL;         (* Galvo 250 Hz scanner actively oscillating [BOOL] *)',
    '    rGalvoMirrorX_CommandVoltageV       : REAL;         (* Galvanometer mirror X analog command voltage [-10.0..+10.0 V] [V] *)',
    '    rGalvoMirrorY_CommandVoltageV       : REAL;         (* Galvanometer mirror Y analog command voltage [-10.0..+10.0 V] [V] *)',
    '    rGalvoInstantaneousPositionX_MM     : REAL;         (* Focal spot transverse deflection offset [mm] *)',
    '    rGalvoInstantaneousPositionY_MM     : REAL;         (* Focal spot longitudinal deflection offset [mm] *)',
    '    rGalvoDynamicOscillationPhaseRad    : REAL;         (* Running phase angle of 250 Hz scanner oscillation [rad] *)',
    '    ',
    '    (* ==================== IN-LINE PYROMETER REGULATOR OUTPUTS ==================== *)',
    '    rPyrometerTempErrorDegC             : REAL;         (* Molten braze pool temperature error setpoint - actual [deg C] *)',
    '    rPyrometerLaserPowerTrimKW          : REAL;         (* Active pyrometer feedback power trim command [kW] *)',
    '    rPyrometerPID_P_Term                : REAL;         (* Proportional power correction component [kW] *)',
    '    rPyrometerPID_I_Term                : REAL;         (* Integral power correction component [kW] *)',
    '    rPyrometerPID_D_Term                : REAL;         (* Derivative power correction component [kW] *)',
    '    ',
    '    (* ==================== ENCLOSURE CONTAINMENT & DUAL-CAPSTAN OUTPUTS ==================== *)',
    '    bEnclosureNegativePressureOK        : BOOL;         (* Enclosure differential negative pressure within safety limits [BOOL] *)',
    '    bEnclosureContainmentLossAlarm      : BOOL;         (* Enclosure pressure containment breach warning [BOOL] *)',
    '    rDualCapstanFeedForwardSpeedTrimMPM : REAL;         (* Dynamic feed-forward wire speed rate trim [m/min] *)'
]

intern_vars = [
    '    (* ==================== GALVO SCANNER & PYROMETER INTERNAL REGISTERS ==================== *)',
    '    rGalvoPhaseAccumulatorRad           : REAL := 0.0;     (* Continuous 250 Hz phase angle accumulator [rad] *)',
    '    rGalvoAngularFrequencyOmega         : REAL := 1570.7963;(* Angular frequency omega = 2*pi*250 = 1570.7963 rad/s *)',
    '    rGalvoSinPhase                      : REAL := 0.0;     (* Instantaneous sin(phi) *)',
    '    rGalvoCosPhase                      : REAL := 0.0;     (* Instantaneous cos(phi) *)',
    '    rGalvoSin2Phase                     : REAL := 0.0;     (* Instantaneous sin(2*phi) for figure-8 *)',
    '    rPyrometerIntegralState             : REAL := 0.0;     (* Discrete PID integral state accumulator *)',
    '    rPyrometerPrevTempErrorDegC         : REAL := 0.0;     (* Previous scan temperature error for derivative *)',
    '    rPyrometerFilteredDerivative        : REAL := 0.0;     (* First-order low-pass filtered derivative state *)',
    '    rDualCapstanFeedForwardState        : REAL := 0.0;     (* Lead-lag feed-forward internal state *)',
    '    rDualCapstanPrevTCP_Velocity        : REAL := 0.0;     (* Previous scan robot TCP velocity for dv/dt *)',
    '    rEnclosurePressureFilteredPa        : REAL := -45.0;   (* First-order filtered enclosure differential pressure *)',
    '    tEnclosurePressureDiscrepancyTimer  : TIME := T#0S;    (* Pressure loss qualification timer *)'
]

target_in = 'lines.append("    bSafetyResetPushbutton              : BOOL;         (* Safety circuit manual blue reset pushbutton [BOOL] *)")'
rep_in = target_in + '\n' + '\n'.join([f'    lines.append("{l}")' for l in input_vars])
text = text.replace(target_in, rep_in)

target_out = 'lines.append("    dwDiagnosticSafetyRegister          : DWORD;        (* 32-bit packed safety diagnostic register [DWORD] *)")'
rep_out = target_out + '\n' + '\n'.join([f'    lines.append("{l}")' for l in output_vars])
text = text.replace(target_out, rep_out)

target_var = 'lines.append("    kIterCount                          : DINT := 0;       (* Tertiary loop index *)")'
rep_var = target_var + '\n' + '\n'.join([f'    lines.append("{l}")' for l in intern_vars])
text = text.replace(target_var, rep_var)

with open('scratch/biw_laser_brazing/gen_header_io_var.py', 'w', encoding='utf-8') as f:
    f.write(text)

print('Updated gen_header_io_var.py cleanly!')
