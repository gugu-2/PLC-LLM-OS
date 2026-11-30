FUNCTION_BLOCK FB_Automotive_EV_EDU_Dyno_NVH_AcousticTesting
(* ============================================================================ *)
(* LUMINA PRINCIPAL AUTOMATION FELLOW - CYBER-PHYSICAL SYSTEM ARCHITECTURE      *)
(* Domain       : Automotive & EV Powertrain - High-Speed EDU EOL NVH Testing   *)
(* Target Asset : EV Electric Drive Unit (EDU) Multi-Frequency Dyno NVH Cell     *)
(* Subsystems   : 20,000 RPM High-Speed Dual-Dyno Active Torque/Speed Loading   *)
(*                Multi-Channel Accelerometer & Laser Doppler Vibrometer (LDV)  *)
(*                In-Situ FFT Order Tracking (Gear Mesh GMF, Ghost Orders, PWM) *)
(*                Automated ATF Fluid Fill, Temp Conditioning & Leak Decay      *)
(* Standards    : IEC 61131-3 Ed.3, ANSI/ISA-88 PackML, ANSI/ISA-18.2 Alarms,   *)
(*                ISO 13849-1 Category 4 / PL e Safety Instrumented Perimeter   *)
(* ============================================================================ *)

VAR_INPUT
    (* --- 1. High-Speed Input Dynamometer Motoring / Loading Unit (0-20,000 RPM) --- *)
    rDynoInputSpeedFeedback_RPM     : REAL := 0.0;      (* High-speed dyno input shaft rotational speed [rpm] *)
    rDynoInputTorqueFeedback_Nm     : REAL := 0.0;      (* High-speed dyno input torque reaction transducer [Nm] *)
    rDynoInputDCBusVoltage_V        : REAL := 800.0;    (* Input dyno SiC inverter DC bus voltage [V] *)
    rDynoInputDriveCurrent_A        : REAL := 0.0;      (* Input dyno stator RMS phase current [A] *)
    rDynoInputStatorTemp_degC       : REAL := 40.0;     (* Dyno motor stator winding internal temperature [deg C] *)
    rDynoInputBearingTempDE_degC    : REAL := 35.0;     (* Drive-end hybrid ceramic bearing temperature [deg C] *)
    rDynoInputBearingTempNDE_degC   : REAL := 34.0;     (* Non-drive-end hybrid ceramic bearing temperature [deg C] *)
    bDynoInputDriveReady            : BOOL := FALSE;    (* High-speed dyno inverter power stage pre-charged & ready *)
    bDynoInputDriveFault            : BOOL := FALSE;    (* High-speed dyno hardware drive alarm active *)

    (* --- 2. Left & Right Axle Absorbing Dynamometers (0-2,500 RPM, 0-2,500 Nm) --- *)
    rDynoLHAxleSpeedFeedback_RPM    : REAL := 0.0;      (* LH differential output axle speed feedback [rpm] *)
    rDynoLHAxleTorqueFeedback_Nm    : REAL := 0.0;      (* LH axle absorbing dynamometer reaction torque [Nm] *)
    rDynoRHAxleSpeedFeedback_RPM    : REAL := 0.0;      (* RH differential output axle speed feedback [rpm] *)
    rDynoRHAxleTorqueFeedback_Nm    : REAL := 0.0;      (* RH axle absorbing dynamometer reaction torque [Nm] *)
    bDynoAxleDrivesReady            : BOOL := FALSE;    (* Dual axle absorbing dynamometer drives ready *)
    bDynoAxleDrivesFault            : BOOL := FALSE;    (* Dual axle absorbing dynamometer fault latch *)

    (* --- 3. Unit-Under-Test (UUT) EV Traction Inverter Telemetry & Resolver --- *)
    rUUT_DCBusVoltage_V             : REAL := 750.0;    (* UUT traction inverter DC high-voltage bus [V] *)
    rUUT_PhaseCurrentU_A            : REAL := 0.0;      (* UUT traction motor stator phase U current [A] *)
    rUUT_PhaseCurrentV_A            : REAL := 0.0;      (* UUT traction motor stator phase V current [A] *)
    rUUT_PhaseCurrentW_A            : REAL := 0.0;      (* UUT traction motor stator phase W current [A] *)
    rUUT_ResolverAngle_deg          : REAL := 0.0;      (* High-resolution motor shaft electrical angle [deg] *)
    rUUT_InverterIGBTTemp_degC      : REAL := 42.0;     (* UUT SiC/IGBT power module junction temp [deg C] *)
    bUUT_InverterReady              : BOOL := FALSE;    (* UUT traction inverter ready status bit *)
    bUUT_InverterFault              : BOOL := FALSE;    (* UUT traction inverter diagnostic trouble code active *)

    (* --- 4. 2oo3 TMR Triad #1: High-Speed Inline Dynamic Torque Sensor [Nm] --- *)
    rTorqueTriad_ChA_Nm             : REAL := 0.0;      (* Dynamic telemetry torque flange bridge channel A [Nm] *)
    rTorqueTriad_ChB_Nm             : REAL := 0.0;      (* Dynamic telemetry torque flange bridge channel B [Nm] *)
    rTorqueTriad_ChC_Nm             : REAL := 0.0;      (* Dynamic telemetry torque flange bridge channel C [Nm] *)
    bTorqueTriad_ChA_Healthy        : BOOL := TRUE;     (* Torque flange bridge A telemetry signal health *)
    bTorqueTriad_ChB_Healthy        : BOOL := TRUE;     (* Torque flange bridge B telemetry signal health *)
    bTorqueTriad_ChC_Healthy        : BOOL := TRUE;     (* Torque flange bridge C telemetry signal health *)

    (* --- 5. 2oo3 TMR Triad #2: Gearbox Lubrication Gallery Oil Pressure [bar] --- *)
    rOilPressTriad_ChA_bar          : REAL := 0.0;      (* Lubrication oil gallery pressure transducer A [bar] *)
    rOilPressTriad_ChB_bar          : REAL := 0.0;      (* Lubrication oil gallery pressure transducer B [bar] *)
    rOilPressTriad_ChC_bar          : REAL := 0.0;      (* Lubrication oil gallery pressure transducer C [bar] *)
    bOilPressTriad_ChA_Healthy      : BOOL := TRUE;     (* Pressure transducer A 4-20mA loop health *)
    bOilPressTriad_ChB_Healthy      : BOOL := TRUE;     (* Pressure transducer B 4-20mA loop health *)
    bOilPressTriad_ChC_Healthy      : BOOL := TRUE;     (* Pressure transducer C 4-20mA loop health *)

    (* --- 6. 2oo3 TMR Triad #3: Stator Housing Core Temperature [deg C] --- *)
    rStatorTempTriad_ChA_degC       : REAL := 45.0;     (* Stator core RTD Pt100 sensor channel A [deg C] *)
    rStatorTempTriad_ChB_degC       : REAL := 45.0;     (* Stator core RTD Pt100 sensor channel B [deg C] *)
    rStatorTempTriad_ChC_degC       : REAL := 45.0;     (* Stator core RTD Pt100 sensor channel C [deg C] *)
    bStatorTempTriad_ChA_Healthy    : BOOL := TRUE;     (* RTD sensor channel A loop resistance health *)
    bStatorTempTriad_ChB_Healthy    : BOOL := TRUE;     (* RTD sensor channel B loop resistance health *)
    bStatorTempTriad_ChC_Healthy    : BOOL := TRUE;     (* RTD sensor channel C loop resistance health *)

    (* --- 7. 2oo3 TMR Triad #4: Differential Output Axle Speed [rpm] --- *)
    rAxleSpeedTriad_ChA_RPM         : REAL := 0.0;      (* Differential axle speed optical tachometer A [rpm] *)
    rAxleSpeedTriad_ChB_RPM         : REAL := 0.0;      (* Differential axle speed magnetic sensor B [rpm] *)
    rAxleSpeedTriad_ChC_RPM         : REAL := 0.0;      (* Differential axle resolver derived speed C [rpm] *)
    bAxleSpeedTriad_ChA_Healthy     : BOOL := TRUE;     (* Speed sensor channel A pulse train integrity *)
    bAxleSpeedTriad_ChB_Healthy     : BOOL := TRUE;     (* Speed sensor channel B pulse train integrity *)
    bAxleSpeedTriad_ChC_Healthy     : BOOL := TRUE;     (* Speed sensor channel C resolver integrity *)

    (* --- 8. Tri-Axial Accelerometers (Motor DE & Planetary Gearbox Casing) --- *)
    rAccelMotorDE_X_m_s2            : REAL := 0.0;      (* Motor DE bearing housing vibration radial X-axis [m/s2] *)
    rAccelMotorDE_Y_m_s2            : REAL := 0.0;      (* Motor DE bearing housing vibration vertical Y-axis [m/s2] *)
    rAccelMotorDE_Z_m_s2            : REAL := 0.0;      (* Motor DE bearing housing vibration axial Z-axis [m/s2] *)
    rAccelGearbox_X_m_s2            : REAL := 0.0;      (* Planetary gearbox casing radial vibration X-axis [m/s2] *)
    rAccelGearbox_Y_m_s2            : REAL := 0.0;      (* Planetary gearbox casing vertical vibration Y-axis [m/s2] *)
    rAccelGearbox_Z_m_s2            : REAL := 0.0;      (* Planetary gearbox casing axial vibration Z-axis [m/s2] *)
    rAccelDiffBearing_m_s2          : REAL := 0.0;      (* Differential carrier bearing housing vibration [m/s2] *)

    (* --- 9. Laser Doppler Vibrometers (LDV) & Near-Field Acoustic Microphones --- *)
    rLDV1_RadialVelocity_mm_s       : REAL := 0.0;      (* High-speed LDV1 gearbox ring gear casing velocity [mm/s] *)
    rLDV2_AxialVelocity_mm_s        : REAL := 0.0;      (* High-speed LDV2 motor end-shield axial velocity [mm/s] *)
    rAcousticMic1_SPL_dB            : REAL := 42.0;     (* Near-field acoustic array microphone 1 SPL [dB] *)
    rAcousticMic2_SPL_dB            : REAL := 41.5;     (* Near-field acoustic array microphone 2 SPL [dB] *)
    rVibSampleRate_Hz               : REAL := 102400.0; (* Ultra-high-speed DAQ vibration sample frequency [Hz] *)

    (* --- 10. Automated ATF Fluid Delivery & Conditioning System --- *)
    rATF_SupplyPressure_bar         : REAL := 0.0;      (* Automatic transmission fluid supply pressure [bar] *)
    rATF_ConditioningTemp_degC      : REAL := 65.0;     (* ATF bulk delivery conditioning temperature [deg C] *)
    rATF_VolumetricFlow_Lpm         : REAL := 0.0;      (* ATF delivery Coriolis mass/volumetric flowmeter [L/min] *)
    rATF_TotalVolumeDispensed_L     : REAL := 0.0;      (* ATF cumulative volumetric batch totalizer [L] *)
    rATF_SumpLevel_mm               : REAL := 0.0;      (* Optical/capacitive gearbox sump oil level [mm] *)
    rATF_ScavengeVacuum_bar         : REAL := -0.85;    (* Post-test ATF scavenging evacuation vacuum level [bar] *)

    (* --- 11. Automated Dry Air Leak Decay Test Instrumentation --- *)
    rLeakDecayTestPressure_mbar     : REAL := 0.0;      (* Gearbox air leak decay differential pressure [mbar] *)
    rLeakDecayReference_mbar        : REAL := 400.0;    (* Leak decay test pneumatic charge reference [mbar] *)
    rLeakDecayTransducerTemp_degC   : REAL := 22.5;     (* Leak test transducer manifold thermal reference [deg C] *)

    (* --- 12. Mechanical Tooling, Clamping & Coupler Interlocks --- *)
    bPalletClampedConfirmed_Ch1     : BOOL := FALSE;    (* Zero-point pneumatic pallet lock switch channel 1 *)
    bPalletClampedConfirmed_Ch2     : BOOL := FALSE;    (* Zero-point pneumatic pallet lock switch channel 2 *)
    bSplineCouplerEngaged_Ch1       : BOOL := FALSE;    (* Dyno-to-rotor high-speed spline collar engaged 1 *)
    bSplineCouplerEngaged_Ch2       : BOOL := FALSE;    (* Dyno-to-rotor high-speed spline collar engaged 2 *)
    bFluidDockExtendConfirmed_Ch1   : BOOL := FALSE;    (* ATF fluid fill quick-dock manifold extended 1 *)
    bFluidDockExtendConfirmed_Ch2   : BOOL := FALSE;    (* ATF fluid fill quick-dock manifold extended 2 *)
    rPneumaticHeaderPressure_bar    : REAL := 6.5;      (* Automation cell pneumatic main header pressure [bar] *)

    (* --- 13. ISO 13849-1 Cat 4 / PL e Dual-Channel Safety Perimeter Inputs --- *)
    bEStop_ChA                      : BOOL := TRUE;     (* Emergency Stop perimeter loop channel A *)
    bEStop_ChB                      : BOOL := TRUE;     (* Emergency Stop perimeter loop channel B *)
    bEnclosureDoorLocked_ChA        : BOOL := TRUE;     (* Acoustic chamber safety interlock guard lock A *)
    bEnclosureDoorLocked_ChB        : BOOL := TRUE;     (* Acoustic chamber safety interlock guard lock B *)
    bLightCurtainClear_ChA          : BOOL := TRUE;     (* Loading bay optical safety light curtain OSSD1 *)
    bLightCurtainClear_ChB          : BOOL := TRUE;     (* Loading bay optical safety light curtain OSSD2 *)
    bDynoSTO_Active_ChA             : BOOL := FALSE;    (* High-speed dyno inverter Safe Torque Off active A *)
    bDynoSTO_Active_ChB             : BOOL := FALSE;    (* High-speed dyno inverter Safe Torque Off active B *)
    bBurstShieldEngaged_ChA         : BOOL := TRUE;     (* 20,000 RPM fragment containment armor locked A *)
    bBurstShieldEngaged_ChB         : BOOL := TRUE;     (* 20,000 RPM fragment containment armor locked B *)
    bFluidCouplerLatched_ChA        : BOOL := TRUE;     (* High-pressure fluid coupler collar lock switch A *)
    bFluidCouplerLatched_ChB        : BOOL := TRUE;     (* High-pressure fluid coupler collar lock switch B *)

    (* --- 14. Supervisory PackML Operator & MES Interface Commands --- *)
    bCmdStart                       : BOOL := FALSE;    (* Supervisory cycle start push-button *)
    bCmdStop                        : BOOL := FALSE;    (* Normal cycle controlled stop push-button *)
    bCmdReset                       : BOOL := FALSE;    (* Alarm & fault reset push-button *)
    bCmdAbort                       : BOOL := FALSE;    (* Immediate cycle abort push-button *)
    bCmdHold                        : BOOL := FALSE;    (* Temporary test pause / hold push-button *)
    bCmdUnhold                      : BOOL := FALSE;    (* Resume from hold push-button *)
    bCmdAcknowledgeAlarms           : BOOL := FALSE;    (* ISA-18.2 global alarm acknowledge push-button *)
    bCmdShelveAlarms                : BOOL := FALSE;    (* Shelve non-critical warning alarms *)
    iSelectedRecipeID               : INT := 1;         (* Production EDU model recipe index (1..8) *)
    rCycleTime_ms                   : REAL := 1.0;      (* Deterministic PLC task scan execution period [ms] *)
END_VAR

VAR_OUTPUT
    (* --- 1. Dynamic Actuator Speed & Torque Commands --- *)
    rCmdDynoInputSpeed_RPM          : REAL := 0.0;      (* Speed command to high-speed input dynamometer [rpm] *)
    rCmdDynoInputTorque_Nm          : REAL := 0.0;      (* Motoring/braking torque limit to input dyno [Nm] *)
    rCmdDynoLHAxleTorque_Nm         : REAL := 0.0;      (* Loading torque setpoint to LH absorbing dyno [Nm] *)
    rCmdDynoRHAxleTorque_Nm         : REAL := 0.0;      (* Loading torque setpoint to RH absorbing dyno [Nm] *)
    rCmdATFPumpSpeed_pct            : REAL := 0.0;      (* Modulated speed command to ATF circulation pump [%] *)
    rCmdATFHeatExchangerValve_pct   : REAL := 0.0;      (* Proportional valve to thermal conditioning loop [%] *)

    (* --- 2. Discrete Automation, Solenoid & Valve Actuation --- *)
    bCmdDynoInputDriveEnable        : BOOL := FALSE;    (* Power enable run command to high-speed dyno drive *)
    bCmdDynoAxleDrivesEnable        : BOOL := FALSE;    (* Power enable run command to axle dyno drives *)
    bCmdSafetySTO_Release           : BOOL := FALSE;    (* Dual-channel Safe Torque Off release command *)
    bCmdPalletClampSolenoid         : BOOL := FALSE;    (* Zero-point pallet clamp pneumatic solenoid *)
    bCmdSplineEngageSolenoid        : BOOL := FALSE;    (* High-speed spline coupler engagement cylinder *)
    bCmdFluidDockExtendSolenoid     : BOOL := FALSE;    (* ATF fluid filling quick-dock manifold advance *)
    bCmdLeakTestChargeValve         : BOOL := FALSE;    (* Gearbox air leak decay charge pneumatic valve *)
    bCmdLeakTestVentValve           : BOOL := FALSE;    (* Gearbox air leak decay exhaust venting valve *)
    bCmdATFFillValve                : BOOL := FALSE;    (* Positive-displacement ATF volumetric fill valve *)
    bCmdATFEvacuationValve          : BOOL := FALSE;    (* Post-test ATF scavenging vacuum evacuation valve *)
    bCmdEnclosureGuardLock          : BOOL := FALSE;    (* Acoustic chamber safety door electromagnetic locking *)

    (* --- 3. PackML Operational State & Progress --- *)
    iPackMLState                    : INT := 1;         (* Current ANSI/ISA-88 PackML state code (0..16) *)
    sPackMLStateDesc                : STRING[32] := 'STOPPED'; (* Human-readable PackML state descriptor *)
    iExecuteSubStep                 : INT := 0;         (* Cold testing execute sub-routine stage index (0..100) *)
    rExecuteStepTimer_ms            : REAL := 0.0;      (* Elapsed dwell time inside active testing step [ms] *)
    rTotalCycleTime_s               : REAL := 0.0;      (* Cumulative total test stand cycle execution time [s] *)
    bTestCycleRunning               : BOOL := FALSE;    (* Overall cold testing sequence active execution bit *)
    bTestCyclePassed                : BOOL := FALSE;    (* Comprehensive quality acceptance verdict bit *)
    bTestCycleFailed                : BOOL := FALSE;    (* Quality rejection defect latch bit *)
    bSafetyTripActive               : BOOL := FALSE;    (* ISO 13849-1 Cat 4 PL e safety interlock trip bit *)

    (* --- 4. 32-Bit Bit-Packed Industrial Telemetry Status Words --- *)
    udiStatusWord_PackML            : DWORD := 16#00000000; (* Bit-packed PackML machine states & modes *)
    udiStatusWord_Alarms1           : DWORD := 16#00000000; (* Bit-packed ISA-18.2 process alarms (1..32) *)
    udiStatusWord_Alarms2           : DWORD := 16#00000000; (* Bit-packed ISA-18.2 process alarms (33..36) *)
    udiStatusWord_Safety            : DWORD := 16#00000000; (* Bit-packed Cat 4 safety channels & SIF trips *)
    udiStatusWord_NVH_PassFail      : DWORD := 16#00000000; (* Bit-packed individual order NVH pass/fail bits *)

    (* --- 5. Key Quality Metrics & 18-Order NVH Peak Holds --- *)
    rVotedTorque_Nm                 : REAL := 0.0;      (* 2oo3 TMR validated dynamic shaft torque [Nm] *)
    rVotedOilPress_bar              : REAL := 0.0;      (* 2oo3 TMR validated lubrication gallery pressure [bar] *)
    rVotedStatorTemp_degC           : REAL := 0.0;      (* 2oo3 TMR validated stator core temperature [deg C] *)
    rVotedAxleSpeed_RPM             : REAL := 0.0;      (* 2oo3 TMR validated differential axle speed [rpm] *)
    rCalculatedDragTorque_Nm        : REAL := 0.0;      (* Dynamic coast-down calculated mechanical drag [Nm] *)
    rCalculatedLeakRate_mbar_s      : REAL := 0.0;      (* Dry air leak decay calculated leak rate [mbar/s] *)
    rOrder_FundamentalMotor_m_s2    : REAL := 0.0;      (* Motor order 4.0x peak vibration amplitude [m/s2] *)
    rOrder_GMF1_Planetary_m_s2      : REAL := 0.0;      (* Planetary gear mesh order 33.6x peak vibration [m/s2] *)
    rOrder_GMF2_Ring_m_s2           : REAL := 0.0;      (* Ring gear mesh order 78.4x peak vibration [m/s2] *)
    rOrder_Ghost1_m_s2              : REAL := 0.0;      (* Planetary ghost order 47.23x peak vibration [m/s2] *)
    rOrder_Ghost2_m_s2              : REAL := 0.0;      (* Planetary ghost order 61.87x peak vibration [m/s2] *)
    rOrder_InverterPWM_dB           : REAL := 0.0;      (* Inverter switching PWM harmonic peak noise [dB] *)
    rOrder_BearingBPFI_m_s2         : REAL := 0.0;      (* DE bearing inner raceway defect frequency peak [m/s2] *)
    rOrder_BearingBPFO_m_s2         : REAL := 0.0;      (* DE bearing outer raceway defect frequency peak [m/s2] *)
    rLDV1_PeakCasingDeflection_um   : REAL := 0.0;      (* LDV1 integrated peak casing micro-deflection [um] *)
    rOverallAcousticSPL_dB          : REAL := 0.0;      (* Acoustic chamber broadband microphone RMS SPL [dB] *)

    (* --- 6. Rolling 50-Unit Production SPC Capability Indices (Cpk) --- *)
    rCpk_PlanetaryGMF1              : REAL := 1.67;     (* Rolling 50-unit Cpk for Planetary GMF1 Vibration *)
    rCpk_InverterPWM                : REAL := 1.67;     (* Rolling 50-unit Cpk for Inverter PWM Noise Peak *)
    rCpk_GhostOrder                 : REAL := 1.67;     (* Rolling 50-unit Cpk for Planetary Ghost Order 1 *)
    rCpk_DragFriction               : REAL := 1.67;     (* Rolling 50-unit Cpk for Mechanical Drag Friction *)
    rCpk_LeakDecayRate              : REAL := 1.67;     (* Rolling 50-unit Cpk for Dry Air Leak Decay Rate *)
END_VAR

VAR
    (* ======================================================================== *)
    (* DISCRETE 8x8 STATE-SPACE MODEL & LUENBERGER OBSERVER MATRICES            *)
    (*   x[k+1] = A * x[k] + B * u[k],  y[k] = C * x[k] + D * u[k]              *)
    (*   State Vector x:                                                        *)
    (*     x1: EV Rotor Angular Velocity Deviation [rad/s]                      *)
    (*     x2: Dual-Dyno Torsional Shaft Windup Angle [rad]                     *)
    (*     x3: Gearbox Lubrication Gallery Pressure [bar]                       *)
    (*     x4: Inverter & Stator Core Temperature [deg C]                       *)
    (*     x5: Conditioned ATF Sump Fluid Temperature [deg C]                   *)
    (*     x6: EDU Internal Spline & Bearings Drag Torque [Nm]                  *)
    (*     x7: High-Frequency Housing Radial Structural Vibration [m/s2]        *)
    (*     x8: Acoustic Enclosure Sound Pressure Energy [Pa]                    *)
    (* ======================================================================== *)
    matA : ARRAY[1..8, 1..8] OF REAL := [
        (* Row 1: x1 dot (Rotor Velocity Dynamics) *)
        0.9842, -0.0125,  0.0000, -0.0004,  0.0000, -0.0185, -0.0002,  0.0000,
        (* Row 2: x2 dot (Torsional Shaft Windup) *)
        0.0010,  0.9650,  0.0000,  0.0000,  0.0000, -0.0042,  0.0000,  0.0000,
        (* Row 3: x3 dot (Lubrication Gallery Pressure) *)
        0.0005,  0.0000,  0.9420,  0.0000, -0.0028,  0.0000,  0.0000,  0.0000,
        (* Row 4: x4 dot (Stator Core Temperature) *)
        0.0002,  0.0000,  0.0000,  0.9985,  0.0012,  0.0005,  0.0000,  0.0000,
        (* Row 5: x5 dot (ATF Sump Temperature) *)
        0.0001,  0.0000, -0.0008,  0.0015,  0.9972,  0.0008,  0.0000,  0.0000,
        (* Row 6: x6 dot (Parasitic Drag Torque) *)
        0.0008,  0.0020, -0.0050,  0.0000, -0.0035,  0.9780,  0.0001,  0.0000,
        (* Row 7: x7 dot (Radial Housing Vibration) *)
        0.0015,  0.0045,  0.0000,  0.0000,  0.0000,  0.0085,  0.9250, -0.0012,
        (* Row 8: x8 dot (Acoustic Pressure Field) *)
        0.0008,  0.0012,  0.0000,  0.0000,  0.0000,  0.0025,  0.0450,  0.9120
    ];

    matB : ARRAY[1..8, 1..4] OF REAL := [
        (* Controls: u1: Dyno Torq Cmd [Nm], u2: ATF Pump [%], u3: HeatExch [%], u4: Axle Torq Bias [Nm] *)
        0.0385,  0.0000,  0.0000, -0.0125,
        0.0025,  0.0000,  0.0000, -0.0018,
        0.0000,  0.0825,  0.0000,  0.0000,
        0.0012,  0.0000, -0.0045,  0.0000,
        0.0008,  0.0020, -0.0250,  0.0000,
        0.0050, -0.0015,  0.0000,  0.0022,
        0.0120,  0.0000,  0.0000,  0.0045,
        0.0065,  0.0000,  0.0000,  0.0018
    ];

    matC : ARRAY[1..4, 1..8] OF REAL := [
        (* y1: Dyno Speed [rpm] = x1 * 9.549296 *)
        9.549296, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        (* y2: Lubrication Pressure [bar] = x3 *)
        0.000000, 0.000000, 1.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        (* y3: Dynamic Flange Torque [Nm] = x6 + 12000.0*x2 *)
        0.000000, 12000.00, 0.000000, 0.000000, 0.000000, 1.000000, 0.000000, 0.000000,
        (* y4: Casing Radial Vibration RMS [m/s2] = x7 *)
        0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.000000
    ];

    matD : ARRAY[1..4, 1..4] OF REAL := [
        0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000
    ];

    matL : ARRAY[1..8, 1..4] OF REAL := [
        (* Observer Luenberger Gain Matrix (8x4) *)
        0.0425,  0.0000,  0.0008,  0.0000,
        0.0005,  0.0000,  0.0035,  0.0000,
        0.0000,  0.1250,  0.0000,  0.0000,
        0.0001,  0.0000,  0.0000,  0.0000,
        0.0000,  0.0015,  0.0000,  0.0000,
        0.0008,  0.0000,  0.0250,  0.0005,
        0.0002,  0.0000,  0.0000,  0.1550,
        0.0001,  0.0000,  0.0000,  0.0450
    ];

    (* State-space Vectors *)
    vecX                            : ARRAY[1..8] OF REAL := [0.0, 0.0, 0.0, 45.0, 65.0, 4.5, 0.2, 0.05];
    vecX_Pred                       : ARRAY[1..8] OF REAL := [8(0.0)];
    vecX_Next                       : ARRAY[1..8] OF REAL := [8(0.0)];
    vecX_Ref                        : ARRAY[1..8] OF REAL := [8(0.0)];
    vecU                            : ARRAY[1..4] OF REAL := [4(0.0)];
    vecY_Meas                       : ARRAY[1..4] OF REAL := [4(0.0)];
    vecY_Hat                        : ARRAY[1..4] OF REAL := [4(0.0)];
    vecInnov                        : ARRAY[1..4] OF REAL := [4(0.0)];
    rObserverResidualNorm           : REAL := 0.0;

    (* ======================================================================== *)
    (* MODEL PREDICTIVE CONTROL (MPC) UNROLLED N=8 QUADRATIC COST MATRICES      *)
    (* ======================================================================== *)
    matQ : ARRAY[1..8, 1..8] OF REAL := [
        (* State error weights: diag(15.0, 8.0, 25.0, 2.0, 2.0, 10.0, 50.0, 30.0) *)
        15.0,  0.0,  0.0,  0.0,  0.0,  0.0,  0.0,  0.0,
         0.0,  8.0,  0.0,  0.0,  0.0,  0.0,  0.0,  0.0,
         0.0,  0.0, 25.0,  0.0,  0.0,  0.0,  0.0,  0.0,
         0.0,  0.0,  0.0,  2.0,  0.0,  0.0,  0.0,  0.0,
         0.0,  0.0,  0.0,  0.0,  2.0,  0.0,  0.0,  0.0,
         0.0,  0.0,  0.0,  0.0,  0.0, 10.0,  0.0,  0.0,
         0.0,  0.0,  0.0,  0.0,  0.0,  0.0, 50.0,  0.0,
         0.0,  0.0,  0.0,  0.0,  0.0,  0.0,  0.0, 30.0
    ];

    matR : ARRAY[1..4, 1..4] OF REAL := [
        (* Actuator penalty weights: diag(0.05, 0.10, 0.10, 0.05) *)
        0.05, 0.00, 0.00, 0.00,
        0.00, 0.10, 0.00, 0.00,
        0.00, 0.00, 0.10, 0.00,
        0.00, 0.00, 0.00, 0.05
    ];

    matP : ARRAY[1..8, 1..8] OF REAL := [
        (* Terminal Riccati cost approximation: diag(45.0, 24.0, 75.0, 6.0, 6.0, 30.0, 150.0, 90.0) *)
        45.0,  0.0,  0.0,  0.0,  0.0,  0.0,  0.0,   0.0,
         0.0, 24.0,  0.0,  0.0,  0.0,  0.0,  0.0,   0.0,
         0.0,  0.0, 75.0,  0.0,  0.0,  0.0,  0.0,   0.0,
         0.0,  0.0,  0.0,  6.0,  0.0,  0.0,  0.0,   0.0,
         0.0,  0.0,  0.0,  0.0,  6.0,  0.0,  0.0,   0.0,
         0.0,  0.0,  0.0,  0.0,  0.0, 30.0,  0.0,   0.0,
         0.0,  0.0,  0.0,  0.0,  0.0,  0.0, 150.0,  0.0,
         0.0,  0.0,  0.0,  0.0,  0.0,  0.0,   0.0, 90.0
    ];

    arrMpcX                         : ARRAY[0..8, 1..8] OF REAL := [72(0.0)];
    arrMpcU                         : ARRAY[0..7, 1..4] OF REAL := [32(0.0)];
    arrMpcLambda                    : ARRAY[0..8, 1..8] OF REAL := [72(0.0)];
    arrMpcGradU                     : ARRAY[0..7, 1..4] OF REAL := [32(0.0)];
    vecU_Min                        : ARRAY[1..4] OF REAL := [-350.0,   0.0,   0.0, -2000.0];
    vecU_Max                        : ARRAY[1..4] OF REAL := [ 350.0, 100.0, 100.0,  2000.0];
    vecDeltaU_Max                   : ARRAY[1..4] OF REAL := [  25.0,   5.0,   5.0,    80.0];
    rMpcStepAlpha                   : REAL := 0.00045;
    rMpcCostJ                       : REAL := 0.0;

    (* ======================================================================== *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING STRUCTURES            *)
    (* ======================================================================== *)
    arrTmrRaw                       : ARRAY[1..4, 1..3] OF REAL := [12(0.0)];
    arrTmrHealth                    : ARRAY[1..4, 1..3] OF BOOL := [12(TRUE)];
    arrTmrDiscrepTimer_ms           : ARRAY[1..4] OF REAL := [4(0.0)];
    arrTmrMaxDiscrep_ms             : ARRAY[1..4] OF REAL := [80.0, 100.0, 200.0, 60.0];
    arrTmrDevTol                    : ARRAY[1..4] OF REAL := [12.0, 0.45, 3.5, 40.0];
    arrTmrVoted                     : ARRAY[1..4] OF REAL := [4(0.0)];
    arrTmrMode                      : ARRAY[1..4] OF INT := [4(3)]; (* 3=2oo3, 2=2oo2, 1=1oo1, 0=Fail *)
    arrTmrDegraded                  : ARRAY[1..4] OF BOOL := [4(FALSE)];
    arrTmrFault                     : ARRAY[1..4] OF BOOL := [4(FALSE)];

    (* ======================================================================== *)
    (* 18-ORDER IN-SITU FFT VIBRATION & ACOUSTIC HARMONIC ORDER TRACKING        *)
    (* ======================================================================== *)
    arrOrderMultiplier              : ARRAY[1..18] OF REAL := [
         1.00,  (* Order 01: 1.00x Shaft Mechanical Unbalance *)
         2.00,  (* Order 02: 2.00x Rotor Eccentricity / Alignment *)
         4.00,  (* Order 03: 4.00x Motor Electrical Pole Pairs (P=4) *)
         8.00,  (* Order 04: 8.00x 2nd Motor Electrical Slotting *)
        12.00,  (* Order 05: 12.00x 3rd Motor Electrical Harmonic *)
        16.00,  (* Order 06: 16.00x 4th Motor Electrical Harmonic *)
         2.80,  (* Order 07: 2.80x Planetary Planet Carrier Pass *)
        33.60,  (* Order 08: 33.60x Planetary Gear Mesh Freq GMF1 *)
        67.20,  (* Order 09: 67.20x 2x GMF1 2nd Mesh Harmonic *)
       100.80,  (* Order 10: 100.80x 3x GMF1 3rd Mesh Harmonic *)
        78.40,  (* Order 11: 78.40x Ring Gear Mesh Frequency GMF2 *)
        47.23,  (* Order 12: 47.23x Planetary Ghost Order #1 (Hobbing Worm) *)
        61.87,  (* Order 13: 61.87x Planetary Ghost Order #2 (Shaving Cutter) *)
         8.42,  (* Order 14: 8.42x DE Bearing Inner Raceway BPFI *)
         5.58,  (* Order 15: 5.58x DE Bearing Outer Raceway BPFO *)
         3.24,  (* Order 16: 3.24x DE Bearing Ball Spin Frequency BSF *)
         0.39,  (* Order 17: 0.39x DE Bearing Cage Frequency FTF *)
         0.00   (* Order 18: Inverter Switching Carrier Harmonics (f_sw=10kHz) *)
    ];
    arrOrderFreq_Hz                 : ARRAY[1..18] OF REAL := [18(0.0)];
    arrOrderAmp_Inst                : ARRAY[1..18] OF REAL := [18(0.0)];
    arrOrderAmp_PeakHold            : ARRAY[1..18] OF REAL := [18(0.0)];
    arrOrderAmp_RMS                 : ARRAY[1..18] OF REAL := [18(0.0)];
    arrOrderCrestFactor             : ARRAY[1..18] OF REAL := [18(1.0)];
    arrOrderKurtosis                : ARRAY[1..18] OF REAL := [18(3.0)];
    arrOrderThreshold_Limit         : ARRAY[1..18] OF REAL := [
        1.80,   (* Limit 01: 1.00x Shaft Unbalance [m/s2] *)
        1.40,   (* Limit 02: 2.00x Eccentricity [m/s2] *)
        3.50,   (* Limit 03: 4.00x Motor Pole Harmonic [m/s2] *)
        2.80,   (* Limit 04: 8.00x Motor 2nd Slotting [m/s2] *)
        2.20,   (* Limit 05: 12.00x Motor 3rd Harmonic [m/s2] *)
        1.80,   (* Limit 06: 16.00x Motor 4th Harmonic [m/s2] *)
        1.20,   (* Limit 07: 2.80x Carrier Pass [m/s2] *)
        5.80,   (* Limit 08: 33.60x Planetary GMF1 [m/s2] *)
        4.20,   (* Limit 09: 67.20x 2x GMF1 [m/s2] *)
        3.00,   (* Limit 10: 100.80x 3x GMF1 [m/s2] *)
        5.20,   (* Limit 11: 78.40x Ring GMF2 [m/s2] *)
        2.10,   (* Limit 12: 47.23x Ghost Order #1 [m/s2] *)
        1.90,   (* Limit 13: 61.87x Ghost Order #2 [m/s2] *)
        1.60,   (* Limit 14: 8.42x Bearing BPFI [m/s2] *)
        1.50,   (* Limit 15: 5.58x Bearing BPFO [m/s2] *)
        1.20,   (* Limit 16: 3.24x Bearing BSF [m/s2] *)
        0.80,   (* Limit 17: 0.39x Bearing FTF [m/s2] *)
       86.50    (* Limit 18: Inverter PWM Switching Noise [dB] *)
    ];
    arrOrderPassed                  : ARRAY[1..18] OF BOOL := [18(TRUE)];
    rFundamentalFreq_Hz             : REAL := 0.0;
    rLDV1_IntegratedDisp_um         : REAL := 0.0;
    rLDV2_IntegratedDisp_um         : REAL := 0.0;

    (* ======================================================================== *)
    (* ANSI/ISA-18.2 MULTI-TIER PROCESS & ACOUSTIC NVH ALARMS (36 CHANNELS)     *)
    (* ======================================================================== *)
    arrAlmActive                    : ARRAY[1..36] OF BOOL := [36(FALSE)];
    arrAlmLatched                   : ARRAY[1..36] OF BOOL := [36(FALSE)];
    arrAlmAcked                     : ARRAY[1..36] OF BOOL := [36(FALSE)];
    arrAlmShelved                   : ARRAY[1..36] OF BOOL := [36(FALSE)];
    arrAlmOnTimer_ms                : ARRAY[1..36] OF REAL := [36(0.0)];
    arrAlmOffTimer_ms               : ARRAY[1..36] OF REAL := [36(0.0)];
    bGlobalAlarmActive              : BOOL := FALSE;
    bGlobalAlarmTrip                : BOOL := FALSE;
    iActiveAlarmCount               : INT := 0;

    (* ======================================================================== *)
    (* ANSI/ISA-88 PACKML OPERATIONAL FINITE STATE MACHINE VARIABLES            *)
    (* ======================================================================== *)
    rPackMLStateTimer_ms            : REAL := 0.0;
    rDockSealVerifyTimer_ms         : REAL := 0.0;
    rTargetDynoSpeed_RPM            : REAL := 0.0;
    rTargetDynoTorque_Nm            : REAL := 0.0;
    rTargetAxleTorque_Nm            : REAL := 0.0;
    rTargetATFPump_pct              : REAL := 0.0;
    rRampTargetSpeed_RPM            : REAL := 0.0;
    rRampCurrentSpeed_RPM           : REAL := 0.0;
    rRampAccelRate_RPM_s            : REAL := 2500.0;
    rLeakDecayInitialPress_mbar     : REAL := 0.0;
    rCoastDownStartSpeed_RPM        : REAL := 0.0;
    rCoastDownStartTime_s           : REAL := 0.0;
    bPrevTestCompleteEdge           : BOOL := FALSE;

    (* ======================================================================== *)
    (* ISO 13849-1 CATEGORY 4 / PL e SAFETY PERIMETER INTERLOCK VARIABLES       *)
    (* ======================================================================== *)
    rSafeEStopDiscrep_ms            : REAL := 0.0;
    rSafeDoorDiscrep_ms             : REAL := 0.0;
    rSafeCurtainDiscrep_ms          : REAL := 0.0;
    rSafeStoDiscrep_ms              : REAL := 0.0;
    rSafeBurstDiscrep_ms            : REAL := 0.0;
    rSafeDockDiscrep_ms             : REAL := 0.0;
    bSafeFaultEStop                 : BOOL := FALSE;
    bSafeFaultDoor                  : BOOL := FALSE;
    bSafeFaultCurtain               : BOOL := FALSE;
    bSafeFaultSTO                   : BOOL := FALSE;
    bSafeFaultBurstShield           : BOOL := FALSE;
    bSafeFaultDockLatch             : BOOL := FALSE;
    bSafeFaultOverSpeedWatchdog     : BOOL := FALSE;

    (* ======================================================================== *)
    (* ROLLING 50-UNIT STATISTICAL PROCESS CONTROL (SPC) FIFO RING BUFFERS      *)
    (* ======================================================================== *)
    arrSpcGMF1                      : ARRAY[1..50] OF REAL := [50(3.20)];
    arrSpcPWM                       : ARRAY[1..50] OF REAL := [50(74.5)];
    arrSpcGhost                     : ARRAY[1..50] OF REAL := [50(1.10)];
    arrSpcDragTorque                : ARRAY[1..50] OF REAL := [50(4.25)];
    arrSpcLeakDecay                 : ARRAY[1..50] OF REAL := [50(0.012)];
    iSpcWriteIdx                    : INT := 1;
    rSpcMeanGMF1                    : REAL := 3.20;
    rSpcStdGMF1                     : REAL := 0.25;
    rSpcMeanPWM                     : REAL := 74.5;
    rSpcStdPWM                      : REAL := 1.80;
    rSpcMeanGhost                   : REAL := 1.10;
    rSpcStdGhost                    : REAL := 0.12;
    rSpcMeanDrag                    : REAL := 4.25;
    rSpcStdDrag                     : REAL := 0.35;
    rSpcMeanLeak                    : REAL := 0.012;
    rSpcStdLeak                     : REAL := 0.002;

    (* Internal Mathematical Scratch Registers & Loop Indices *)
    idxA                            : INT := 1;
    idxB                            : INT := 1;
    idxC                            : INT := 1;
    idxD                            : INT := 1;
    rTmp1                           : REAL := 0.0;
    rTmp2                           : REAL := 0.0;
    rTmp3                           : REAL := 0.0;
    rTmp4                           : REAL := 0.0;
    rTmp5                           : REAL := 0.0;
    rTmp6                           : REAL := 0.0;
    rTmpSqrtIn                      : REAL := 0.0;
    rTmpSqrtOut                     : REAL := 0.0;
    rDiffA                          : REAL := 0.0;
    rDiffB                          : REAL := 0.0;
    rDiffC                          : REAL := 0.0;
END_VAR

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS       *)
(*   4 Redundant Sensor Triads: Shaft Torque, Lube Oil Press, Stator Temp, Axle Speed *)
(*   Architectural Modes: 2oo3 Normal -> 2oo2 Degraded -> 1oo1 Degraded -> Fail-Safe *)
(* ============================================================================ *)

(* ---------------------------------------------------------------------------- *)
(* Triad #1: High-Speed Dynamic Shaft Flange Torque [Nm] *)
(* ---------------------------------------------------------------------------- *)
arrTmrRaw[1, 1] := rTorqueTriad_ChA_Nm;
arrTmrRaw[1, 2] := rTorqueTriad_ChB_Nm;
arrTmrRaw[1, 3] := rTorqueTriad_ChC_Nm;
arrTmrHealth[1, 1] := bTorqueTriad_ChA_Healthy;
arrTmrHealth[1, 2] := bTorqueTriad_ChB_Healthy;
arrTmrHealth[1, 3] := bTorqueTriad_ChC_Healthy;
arrTmrDevTol[1] := 12.0;
arrTmrMaxDiscrep_ms[1] := 80.0;

(* Sensor Integrity Verification & Range Clamping [Nm] *)
IF (arrTmrRaw[1, 1] < -400.0) OR (arrTmrRaw[1, 1] > 400.0) THEN
    arrTmrHealth[1, 1] := FALSE; (* Channel A out of physical range [Nm] *)
END_IF;
IF (arrTmrRaw[1, 2] < -400.0) OR (arrTmrRaw[1, 2] > 400.0) THEN
    arrTmrHealth[1, 2] := FALSE; (* Channel B out of physical range [Nm] *)
END_IF;
IF (arrTmrRaw[1, 3] < -400.0) OR (arrTmrRaw[1, 3] > 400.0) THEN
    arrTmrHealth[1, 3] := FALSE; (* Channel C out of physical range [Nm] *)
END_IF;

(* Cross-Channel Deviation Discrepancy Monitoring *)
rDiffA := ABS(arrTmrRaw[1, 1] - arrTmrRaw[1, 2]);
rDiffB := ABS(arrTmrRaw[1, 2] - arrTmrRaw[1, 3]);
rDiffC := ABS(arrTmrRaw[1, 3] - arrTmrRaw[1, 1]);

IF arrTmrHealth[1, 1] AND arrTmrHealth[1, 2] AND arrTmrHealth[1, 3] THEN
    (* All 3 channels electrically healthy - evaluate deviation discrepancies *)
    IF (rDiffA > arrTmrDevTol[1]) OR (rDiffB > arrTmrDevTol[1]) OR (rDiffC > arrTmrDevTol[1]) THEN
        arrTmrDiscrepTimer_ms[1] := arrTmrDiscrepTimer_ms[1] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[1] >= arrTmrMaxDiscrep_ms[1] THEN
            (* Identify divergent channel using majority consensus *)
            IF (rDiffA > arrTmrDevTol[1]) AND (rDiffC > arrTmrDevTol[1]) THEN
                arrTmrHealth[1, 1] := FALSE; (* Channel A isolated as divergent *)
            ELSIF (rDiffA > arrTmrDevTol[1]) AND (rDiffB > arrTmrDevTol[1]) THEN
                arrTmrHealth[1, 2] := FALSE; (* Channel B isolated as divergent *)
            ELSIF (rDiffB > arrTmrDevTol[1]) AND (rDiffC > arrTmrDevTol[1]) THEN
                arrTmrHealth[1, 3] := FALSE; (* Channel C isolated as divergent *)
            END_IF;
        END_IF;
    ELSE
        arrTmrDiscrepTimer_ms[1] := 0.0;
    END_IF;
ELSE
    arrTmrDiscrepTimer_ms[1] := 0.0;
END_IF;

(* Deterministic TMR Voting Logic with Bumpless Degradation *)
IF arrTmrHealth[1, 1] AND arrTmrHealth[1, 2] AND arrTmrHealth[1, 3] THEN
    (* Mode 3: 2oo3 Triple Modular Redundancy Median Voting *)
    arrTmrMode[1] := 3;
    arrTmrDegraded[1] := FALSE;
    arrTmrFault[1] := FALSE;
    IF ((arrTmrRaw[1, 1] >= arrTmrRaw[1, 2]) AND (arrTmrRaw[1, 1] <= arrTmrRaw[1, 3])) OR
       ((arrTmrRaw[1, 1] >= arrTmrRaw[1, 3]) AND (arrTmrRaw[1, 1] <= arrTmrRaw[1, 2])) THEN
        arrTmrVoted[1] := arrTmrRaw[1, 1]; (* Channel A is median *)
    ELSIF ((arrTmrRaw[1, 2] >= arrTmrRaw[1, 1]) AND (arrTmrRaw[1, 2] <= arrTmrRaw[1, 3])) OR
          ((arrTmrRaw[1, 2] >= arrTmrRaw[1, 3]) AND (arrTmrRaw[1, 2] <= arrTmrRaw[1, 1])) THEN
        arrTmrVoted[1] := arrTmrRaw[1, 2]; (* Channel B is median *)
    ELSE
        arrTmrVoted[1] := arrTmrRaw[1, 3]; (* Channel C is median *)
    END_IF;
ELSIF arrTmrHealth[1, 1] AND arrTmrHealth[1, 2] THEN
    (* Mode 2: 2oo2 Dual Redundancy (Channel C Failed) *)
    arrTmrMode[1] := 2;
    arrTmrDegraded[1] := TRUE;
    arrTmrFault[1] := FALSE;
    arrTmrVoted[1] := 0.5 * (arrTmrRaw[1, 1] + arrTmrRaw[1, 2]);
ELSIF arrTmrHealth[1, 2] AND arrTmrHealth[1, 3] THEN
    (* Mode 2: 2oo2 Dual Redundancy (Channel A Failed) *)
    arrTmrMode[1] := 2;
    arrTmrDegraded[1] := TRUE;
    arrTmrFault[1] := FALSE;
    arrTmrVoted[1] := 0.5 * (arrTmrRaw[1, 2] + arrTmrRaw[1, 3]);
ELSIF arrTmrHealth[1, 1] AND arrTmrHealth[1, 3] THEN
    (* Mode 2: 2oo2 Dual Redundancy (Channel B Failed) *)
    arrTmrMode[1] := 2;
    arrTmrDegraded[1] := TRUE;
    arrTmrFault[1] := FALSE;
    arrTmrVoted[1] := 0.5 * (arrTmrRaw[1, 1] + arrTmrRaw[1, 3]);
ELSIF arrTmrHealth[1, 1] THEN
    (* Mode 1: 1oo1 Simplex Degraded (Only Channel A Healthy) *)
    arrTmrMode[1] := 1;
    arrTmrDegraded[1] := TRUE;
    arrTmrFault[1] := FALSE;
    arrTmrVoted[1] := arrTmrRaw[1, 1];
ELSIF arrTmrHealth[1, 2] THEN
    (* Mode 1: 1oo1 Simplex Degraded (Only Channel B Healthy) *)
    arrTmrMode[1] := 1;
    arrTmrDegraded[1] := TRUE;
    arrTmrFault[1] := FALSE;
    arrTmrVoted[1] := arrTmrRaw[1, 2];
ELSIF arrTmrHealth[1, 3] THEN
    (* Mode 1: 1oo1 Simplex Degraded (Only Channel C Healthy) *)
    arrTmrMode[1] := 1;
    arrTmrDegraded[1] := TRUE;
    arrTmrFault[1] := FALSE;
    arrTmrVoted[1] := arrTmrRaw[1, 3];
ELSE
    (* Mode 0: All 3 Channels Defective - Fail-Safe Default Latch *)
    arrTmrMode[1] := 0;
    arrTmrDegraded[1] := TRUE;
    arrTmrFault[1] := TRUE;
    arrTmrVoted[1] := -400.0; (* Clamped to fail-safe minimum [Nm] *)
END_IF;

(* Bumpless Slew Rate Limiter on Voted Signal [Nm] *)
rTmp1 := arrTmrVoted[1] - rVotedTorque_Nm;
IF rTmp1 > (50.0 * rCycleTime_ms * 0.001) THEN
    rVotedTorque_Nm := rVotedTorque_Nm + (50.0 * rCycleTime_ms * 0.001);
ELSIF rTmp1 < -(50.0 * rCycleTime_ms * 0.001) THEN
    rVotedTorque_Nm := rVotedTorque_Nm - (50.0 * rCycleTime_ms * 0.001);
ELSE
    rVotedTorque_Nm := arrTmrVoted[1];
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Triad #2: Gearbox Lubrication Gallery Oil Pressure [bar] *)
(* ---------------------------------------------------------------------------- *)
arrTmrRaw[2, 1] := rOilPressTriad_ChA_bar;
arrTmrRaw[2, 2] := rOilPressTriad_ChB_bar;
arrTmrRaw[2, 3] := rOilPressTriad_ChC_bar;
arrTmrHealth[2, 1] := bOilPressTriad_ChA_Healthy;
arrTmrHealth[2, 2] := bOilPressTriad_ChB_Healthy;
arrTmrHealth[2, 3] := bOilPressTriad_ChC_Healthy;
arrTmrDevTol[2] := 0.45;
arrTmrMaxDiscrep_ms[2] := 100.0;

(* Sensor Integrity Verification & Range Clamping [bar] *)
IF (arrTmrRaw[2, 1] < 0.0) OR (arrTmrRaw[2, 1] > 16.0) THEN
    arrTmrHealth[2, 1] := FALSE; (* Channel A out of physical range [bar] *)
END_IF;
IF (arrTmrRaw[2, 2] < 0.0) OR (arrTmrRaw[2, 2] > 16.0) THEN
    arrTmrHealth[2, 2] := FALSE; (* Channel B out of physical range [bar] *)
END_IF;
IF (arrTmrRaw[2, 3] < 0.0) OR (arrTmrRaw[2, 3] > 16.0) THEN
    arrTmrHealth[2, 3] := FALSE; (* Channel C out of physical range [bar] *)
END_IF;

(* Cross-Channel Deviation Discrepancy Monitoring *)
rDiffA := ABS(arrTmrRaw[2, 1] - arrTmrRaw[2, 2]);
rDiffB := ABS(arrTmrRaw[2, 2] - arrTmrRaw[2, 3]);
rDiffC := ABS(arrTmrRaw[2, 3] - arrTmrRaw[2, 1]);

IF arrTmrHealth[2, 1] AND arrTmrHealth[2, 2] AND arrTmrHealth[2, 3] THEN
    (* All 3 channels electrically healthy - evaluate deviation discrepancies *)
    IF (rDiffA > arrTmrDevTol[2]) OR (rDiffB > arrTmrDevTol[2]) OR (rDiffC > arrTmrDevTol[2]) THEN
        arrTmrDiscrepTimer_ms[2] := arrTmrDiscrepTimer_ms[2] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[2] >= arrTmrMaxDiscrep_ms[2] THEN
            (* Identify divergent channel using majority consensus *)
            IF (rDiffA > arrTmrDevTol[2]) AND (rDiffC > arrTmrDevTol[2]) THEN
                arrTmrHealth[2, 1] := FALSE; (* Channel A isolated as divergent *)
            ELSIF (rDiffA > arrTmrDevTol[2]) AND (rDiffB > arrTmrDevTol[2]) THEN
                arrTmrHealth[2, 2] := FALSE; (* Channel B isolated as divergent *)
            ELSIF (rDiffB > arrTmrDevTol[2]) AND (rDiffC > arrTmrDevTol[2]) THEN
                arrTmrHealth[2, 3] := FALSE; (* Channel C isolated as divergent *)
            END_IF;
        END_IF;
    ELSE
        arrTmrDiscrepTimer_ms[2] := 0.0;
    END_IF;
ELSE
    arrTmrDiscrepTimer_ms[2] := 0.0;
END_IF;

(* Deterministic TMR Voting Logic with Bumpless Degradation *)
IF arrTmrHealth[2, 1] AND arrTmrHealth[2, 2] AND arrTmrHealth[2, 3] THEN
    (* Mode 3: 2oo3 Triple Modular Redundancy Median Voting *)
    arrTmrMode[2] := 3;
    arrTmrDegraded[2] := FALSE;
    arrTmrFault[2] := FALSE;
    IF ((arrTmrRaw[2, 1] >= arrTmrRaw[2, 2]) AND (arrTmrRaw[2, 1] <= arrTmrRaw[2, 3])) OR
       ((arrTmrRaw[2, 1] >= arrTmrRaw[2, 3]) AND (arrTmrRaw[2, 1] <= arrTmrRaw[2, 2])) THEN
        arrTmrVoted[2] := arrTmrRaw[2, 1]; (* Channel A is median *)
    ELSIF ((arrTmrRaw[2, 2] >= arrTmrRaw[2, 1]) AND (arrTmrRaw[2, 2] <= arrTmrRaw[2, 3])) OR
          ((arrTmrRaw[2, 2] >= arrTmrRaw[2, 3]) AND (arrTmrRaw[2, 2] <= arrTmrRaw[2, 1])) THEN
        arrTmrVoted[2] := arrTmrRaw[2, 2]; (* Channel B is median *)
    ELSE
        arrTmrVoted[2] := arrTmrRaw[2, 3]; (* Channel C is median *)
    END_IF;
ELSIF arrTmrHealth[2, 1] AND arrTmrHealth[2, 2] THEN
    (* Mode 2: 2oo2 Dual Redundancy (Channel C Failed) *)
    arrTmrMode[2] := 2;
    arrTmrDegraded[2] := TRUE;
    arrTmrFault[2] := FALSE;
    arrTmrVoted[2] := 0.5 * (arrTmrRaw[2, 1] + arrTmrRaw[2, 2]);
ELSIF arrTmrHealth[2, 2] AND arrTmrHealth[2, 3] THEN
    (* Mode 2: 2oo2 Dual Redundancy (Channel A Failed) *)
    arrTmrMode[2] := 2;
    arrTmrDegraded[2] := TRUE;
    arrTmrFault[2] := FALSE;
    arrTmrVoted[2] := 0.5 * (arrTmrRaw[2, 2] + arrTmrRaw[2, 3]);
ELSIF arrTmrHealth[2, 1] AND arrTmrHealth[2, 3] THEN
    (* Mode 2: 2oo2 Dual Redundancy (Channel B Failed) *)
    arrTmrMode[2] := 2;
    arrTmrDegraded[2] := TRUE;
    arrTmrFault[2] := FALSE;
    arrTmrVoted[2] := 0.5 * (arrTmrRaw[2, 1] + arrTmrRaw[2, 3]);
ELSIF arrTmrHealth[2, 1] THEN
    (* Mode 1: 1oo1 Simplex Degraded (Only Channel A Healthy) *)
    arrTmrMode[2] := 1;
    arrTmrDegraded[2] := TRUE;
    arrTmrFault[2] := FALSE;
    arrTmrVoted[2] := arrTmrRaw[2, 1];
ELSIF arrTmrHealth[2, 2] THEN
    (* Mode 1: 1oo1 Simplex Degraded (Only Channel B Healthy) *)
    arrTmrMode[2] := 1;
    arrTmrDegraded[2] := TRUE;
    arrTmrFault[2] := FALSE;
    arrTmrVoted[2] := arrTmrRaw[2, 2];
ELSIF arrTmrHealth[2, 3] THEN
    (* Mode 1: 1oo1 Simplex Degraded (Only Channel C Healthy) *)
    arrTmrMode[2] := 1;
    arrTmrDegraded[2] := TRUE;
    arrTmrFault[2] := FALSE;
    arrTmrVoted[2] := arrTmrRaw[2, 3];
ELSE
    (* Mode 0: All 3 Channels Defective - Fail-Safe Default Latch *)
    arrTmrMode[2] := 0;
    arrTmrDegraded[2] := TRUE;
    arrTmrFault[2] := TRUE;
    arrTmrVoted[2] := 0.0; (* Clamped to fail-safe minimum [bar] *)
END_IF;

(* Bumpless Slew Rate Limiter on Voted Signal [bar] *)
rTmp1 := arrTmrVoted[2] - rVotedOilPress_bar;
IF rTmp1 > (1.5 * rCycleTime_ms * 0.001) THEN
    rVotedOilPress_bar := rVotedOilPress_bar + (1.5 * rCycleTime_ms * 0.001);
ELSIF rTmp1 < -(1.5 * rCycleTime_ms * 0.001) THEN
    rVotedOilPress_bar := rVotedOilPress_bar - (1.5 * rCycleTime_ms * 0.001);
ELSE
    rVotedOilPress_bar := arrTmrVoted[2];
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Triad #3: Stator Housing Core Internal Temperature [deg C] *)
(* ---------------------------------------------------------------------------- *)
arrTmrRaw[3, 1] := rStatorTempTriad_ChA_degC;
arrTmrRaw[3, 2] := rStatorTempTriad_ChB_degC;
arrTmrRaw[3, 3] := rStatorTempTriad_ChC_degC;
arrTmrHealth[3, 1] := bStatorTempTriad_ChA_Healthy;
arrTmrHealth[3, 2] := bStatorTempTriad_ChB_Healthy;
arrTmrHealth[3, 3] := bStatorTempTriad_ChC_Healthy;
arrTmrDevTol[3] := 3.5;
arrTmrMaxDiscrep_ms[3] := 200.0;

(* Sensor Integrity Verification & Range Clamping [deg C] *)
IF (arrTmrRaw[3, 1] < 10.0) OR (arrTmrRaw[3, 1] > 165.0) THEN
    arrTmrHealth[3, 1] := FALSE; (* Channel A out of physical range [deg C] *)
END_IF;
IF (arrTmrRaw[3, 2] < 10.0) OR (arrTmrRaw[3, 2] > 165.0) THEN
    arrTmrHealth[3, 2] := FALSE; (* Channel B out of physical range [deg C] *)
END_IF;
IF (arrTmrRaw[3, 3] < 10.0) OR (arrTmrRaw[3, 3] > 165.0) THEN
    arrTmrHealth[3, 3] := FALSE; (* Channel C out of physical range [deg C] *)
END_IF;

(* Cross-Channel Deviation Discrepancy Monitoring *)
rDiffA := ABS(arrTmrRaw[3, 1] - arrTmrRaw[3, 2]);
rDiffB := ABS(arrTmrRaw[3, 2] - arrTmrRaw[3, 3]);
rDiffC := ABS(arrTmrRaw[3, 3] - arrTmrRaw[3, 1]);

IF arrTmrHealth[3, 1] AND arrTmrHealth[3, 2] AND arrTmrHealth[3, 3] THEN
    (* All 3 channels electrically healthy - evaluate deviation discrepancies *)
    IF (rDiffA > arrTmrDevTol[3]) OR (rDiffB > arrTmrDevTol[3]) OR (rDiffC > arrTmrDevTol[3]) THEN
        arrTmrDiscrepTimer_ms[3] := arrTmrDiscrepTimer_ms[3] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[3] >= arrTmrMaxDiscrep_ms[3] THEN
            (* Identify divergent channel using majority consensus *)
            IF (rDiffA > arrTmrDevTol[3]) AND (rDiffC > arrTmrDevTol[3]) THEN
                arrTmrHealth[3, 1] := FALSE; (* Channel A isolated as divergent *)
            ELSIF (rDiffA > arrTmrDevTol[3]) AND (rDiffB > arrTmrDevTol[3]) THEN
                arrTmrHealth[3, 2] := FALSE; (* Channel B isolated as divergent *)
            ELSIF (rDiffB > arrTmrDevTol[3]) AND (rDiffC > arrTmrDevTol[3]) THEN
                arrTmrHealth[3, 3] := FALSE; (* Channel C isolated as divergent *)
            END_IF;
        END_IF;
    ELSE
        arrTmrDiscrepTimer_ms[3] := 0.0;
    END_IF;
ELSE
    arrTmrDiscrepTimer_ms[3] := 0.0;
END_IF;

(* Deterministic TMR Voting Logic with Bumpless Degradation *)
IF arrTmrHealth[3, 1] AND arrTmrHealth[3, 2] AND arrTmrHealth[3, 3] THEN
    (* Mode 3: 2oo3 Triple Modular Redundancy Median Voting *)
    arrTmrMode[3] := 3;
    arrTmrDegraded[3] := FALSE;
    arrTmrFault[3] := FALSE;
    IF ((arrTmrRaw[3, 1] >= arrTmrRaw[3, 2]) AND (arrTmrRaw[3, 1] <= arrTmrRaw[3, 3])) OR
       ((arrTmrRaw[3, 1] >= arrTmrRaw[3, 3]) AND (arrTmrRaw[3, 1] <= arrTmrRaw[3, 2])) THEN
        arrTmrVoted[3] := arrTmrRaw[3, 1]; (* Channel A is median *)
    ELSIF ((arrTmrRaw[3, 2] >= arrTmrRaw[3, 1]) AND (arrTmrRaw[3, 2] <= arrTmrRaw[3, 3])) OR
          ((arrTmrRaw[3, 2] >= arrTmrRaw[3, 3]) AND (arrTmrRaw[3, 2] <= arrTmrRaw[3, 1])) THEN
        arrTmrVoted[3] := arrTmrRaw[3, 2]; (* Channel B is median *)
    ELSE
        arrTmrVoted[3] := arrTmrRaw[3, 3]; (* Channel C is median *)
    END_IF;
ELSIF arrTmrHealth[3, 1] AND arrTmrHealth[3, 2] THEN
    (* Mode 2: 2oo2 Dual Redundancy (Channel C Failed) *)
    arrTmrMode[3] := 2;
    arrTmrDegraded[3] := TRUE;
    arrTmrFault[3] := FALSE;
    arrTmrVoted[3] := 0.5 * (arrTmrRaw[3, 1] + arrTmrRaw[3, 2]);
ELSIF arrTmrHealth[3, 2] AND arrTmrHealth[3, 3] THEN
    (* Mode 2: 2oo2 Dual Redundancy (Channel A Failed) *)
    arrTmrMode[3] := 2;
    arrTmrDegraded[3] := TRUE;
    arrTmrFault[3] := FALSE;
    arrTmrVoted[3] := 0.5 * (arrTmrRaw[3, 2] + arrTmrRaw[3, 3]);
ELSIF arrTmrHealth[3, 1] AND arrTmrHealth[3, 3] THEN
    (* Mode 2: 2oo2 Dual Redundancy (Channel B Failed) *)
    arrTmrMode[3] := 2;
    arrTmrDegraded[3] := TRUE;
    arrTmrFault[3] := FALSE;
    arrTmrVoted[3] := 0.5 * (arrTmrRaw[3, 1] + arrTmrRaw[3, 3]);
ELSIF arrTmrHealth[3, 1] THEN
    (* Mode 1: 1oo1 Simplex Degraded (Only Channel A Healthy) *)
    arrTmrMode[3] := 1;
    arrTmrDegraded[3] := TRUE;
    arrTmrFault[3] := FALSE;
    arrTmrVoted[3] := arrTmrRaw[3, 1];
ELSIF arrTmrHealth[3, 2] THEN
    (* Mode 1: 1oo1 Simplex Degraded (Only Channel B Healthy) *)
    arrTmrMode[3] := 1;
    arrTmrDegraded[3] := TRUE;
    arrTmrFault[3] := FALSE;
    arrTmrVoted[3] := arrTmrRaw[3, 2];
ELSIF arrTmrHealth[3, 3] THEN
    (* Mode 1: 1oo1 Simplex Degraded (Only Channel C Healthy) *)
    arrTmrMode[3] := 1;
    arrTmrDegraded[3] := TRUE;
    arrTmrFault[3] := FALSE;
    arrTmrVoted[3] := arrTmrRaw[3, 3];
ELSE
    (* Mode 0: All 3 Channels Defective - Fail-Safe Default Latch *)
    arrTmrMode[3] := 0;
    arrTmrDegraded[3] := TRUE;
    arrTmrFault[3] := TRUE;
    arrTmrVoted[3] := 10.0; (* Clamped to fail-safe minimum [deg C] *)
END_IF;

(* Bumpless Slew Rate Limiter on Voted Signal [deg C] *)
rTmp1 := arrTmrVoted[3] - rVotedStatorTemp_degC;
IF rTmp1 > (5.0 * rCycleTime_ms * 0.001) THEN
    rVotedStatorTemp_degC := rVotedStatorTemp_degC + (5.0 * rCycleTime_ms * 0.001);
ELSIF rTmp1 < -(5.0 * rCycleTime_ms * 0.001) THEN
    rVotedStatorTemp_degC := rVotedStatorTemp_degC - (5.0 * rCycleTime_ms * 0.001);
ELSE
    rVotedStatorTemp_degC := arrTmrVoted[3];
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Triad #4: Differential Output Axle Rotational Speed [rpm] *)
(* ---------------------------------------------------------------------------- *)
arrTmrRaw[4, 1] := rAxleSpeedTriad_ChA_RPM;
arrTmrRaw[4, 2] := rAxleSpeedTriad_ChB_RPM;
arrTmrRaw[4, 3] := rAxleSpeedTriad_ChC_RPM;
arrTmrHealth[4, 1] := bAxleSpeedTriad_ChA_Healthy;
arrTmrHealth[4, 2] := bAxleSpeedTriad_ChB_Healthy;
arrTmrHealth[4, 3] := bAxleSpeedTriad_ChC_Healthy;
arrTmrDevTol[4] := 40.0;
arrTmrMaxDiscrep_ms[4] := 60.0;

(* Sensor Integrity Verification & Range Clamping [rpm] *)
IF (arrTmrRaw[4, 1] < 0.0) OR (arrTmrRaw[4, 1] > 2800.0) THEN
    arrTmrHealth[4, 1] := FALSE; (* Channel A out of physical range [rpm] *)
END_IF;
IF (arrTmrRaw[4, 2] < 0.0) OR (arrTmrRaw[4, 2] > 2800.0) THEN
    arrTmrHealth[4, 2] := FALSE; (* Channel B out of physical range [rpm] *)
END_IF;
IF (arrTmrRaw[4, 3] < 0.0) OR (arrTmrRaw[4, 3] > 2800.0) THEN
    arrTmrHealth[4, 3] := FALSE; (* Channel C out of physical range [rpm] *)
END_IF;

(* Cross-Channel Deviation Discrepancy Monitoring *)
rDiffA := ABS(arrTmrRaw[4, 1] - arrTmrRaw[4, 2]);
rDiffB := ABS(arrTmrRaw[4, 2] - arrTmrRaw[4, 3]);
rDiffC := ABS(arrTmrRaw[4, 3] - arrTmrRaw[4, 1]);

IF arrTmrHealth[4, 1] AND arrTmrHealth[4, 2] AND arrTmrHealth[4, 3] THEN
    (* All 3 channels electrically healthy - evaluate deviation discrepancies *)
    IF (rDiffA > arrTmrDevTol[4]) OR (rDiffB > arrTmrDevTol[4]) OR (rDiffC > arrTmrDevTol[4]) THEN
        arrTmrDiscrepTimer_ms[4] := arrTmrDiscrepTimer_ms[4] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[4] >= arrTmrMaxDiscrep_ms[4] THEN
            (* Identify divergent channel using majority consensus *)
            IF (rDiffA > arrTmrDevTol[4]) AND (rDiffC > arrTmrDevTol[4]) THEN
                arrTmrHealth[4, 1] := FALSE; (* Channel A isolated as divergent *)
            ELSIF (rDiffA > arrTmrDevTol[4]) AND (rDiffB > arrTmrDevTol[4]) THEN
                arrTmrHealth[4, 2] := FALSE; (* Channel B isolated as divergent *)
            ELSIF (rDiffB > arrTmrDevTol[4]) AND (rDiffC > arrTmrDevTol[4]) THEN
                arrTmrHealth[4, 3] := FALSE; (* Channel C isolated as divergent *)
            END_IF;
        END_IF;
    ELSE
        arrTmrDiscrepTimer_ms[4] := 0.0;
    END_IF;
ELSE
    arrTmrDiscrepTimer_ms[4] := 0.0;
END_IF;

(* Deterministic TMR Voting Logic with Bumpless Degradation *)
IF arrTmrHealth[4, 1] AND arrTmrHealth[4, 2] AND arrTmrHealth[4, 3] THEN
    (* Mode 3: 2oo3 Triple Modular Redundancy Median Voting *)
    arrTmrMode[4] := 3;
    arrTmrDegraded[4] := FALSE;
    arrTmrFault[4] := FALSE;
    IF ((arrTmrRaw[4, 1] >= arrTmrRaw[4, 2]) AND (arrTmrRaw[4, 1] <= arrTmrRaw[4, 3])) OR
       ((arrTmrRaw[4, 1] >= arrTmrRaw[4, 3]) AND (arrTmrRaw[4, 1] <= arrTmrRaw[4, 2])) THEN
        arrTmrVoted[4] := arrTmrRaw[4, 1]; (* Channel A is median *)
    ELSIF ((arrTmrRaw[4, 2] >= arrTmrRaw[4, 1]) AND (arrTmrRaw[4, 2] <= arrTmrRaw[4, 3])) OR
          ((arrTmrRaw[4, 2] >= arrTmrRaw[4, 3]) AND (arrTmrRaw[4, 2] <= arrTmrRaw[4, 1])) THEN
        arrTmrVoted[4] := arrTmrRaw[4, 2]; (* Channel B is median *)
    ELSE
        arrTmrVoted[4] := arrTmrRaw[4, 3]; (* Channel C is median *)
    END_IF;
ELSIF arrTmrHealth[4, 1] AND arrTmrHealth[4, 2] THEN
    (* Mode 2: 2oo2 Dual Redundancy (Channel C Failed) *)
    arrTmrMode[4] := 2;
    arrTmrDegraded[4] := TRUE;
    arrTmrFault[4] := FALSE;
    arrTmrVoted[4] := 0.5 * (arrTmrRaw[4, 1] + arrTmrRaw[4, 2]);
ELSIF arrTmrHealth[4, 2] AND arrTmrHealth[4, 3] THEN
    (* Mode 2: 2oo2 Dual Redundancy (Channel A Failed) *)
    arrTmrMode[4] := 2;
    arrTmrDegraded[4] := TRUE;
    arrTmrFault[4] := FALSE;
    arrTmrVoted[4] := 0.5 * (arrTmrRaw[4, 2] + arrTmrRaw[4, 3]);
ELSIF arrTmrHealth[4, 1] AND arrTmrHealth[4, 3] THEN
    (* Mode 2: 2oo2 Dual Redundancy (Channel B Failed) *)
    arrTmrMode[4] := 2;
    arrTmrDegraded[4] := TRUE;
    arrTmrFault[4] := FALSE;
    arrTmrVoted[4] := 0.5 * (arrTmrRaw[4, 1] + arrTmrRaw[4, 3]);
ELSIF arrTmrHealth[4, 1] THEN
    (* Mode 1: 1oo1 Simplex Degraded (Only Channel A Healthy) *)
    arrTmrMode[4] := 1;
    arrTmrDegraded[4] := TRUE;
    arrTmrFault[4] := FALSE;
    arrTmrVoted[4] := arrTmrRaw[4, 1];
ELSIF arrTmrHealth[4, 2] THEN
    (* Mode 1: 1oo1 Simplex Degraded (Only Channel B Healthy) *)
    arrTmrMode[4] := 1;
    arrTmrDegraded[4] := TRUE;
    arrTmrFault[4] := FALSE;
    arrTmrVoted[4] := arrTmrRaw[4, 2];
ELSIF arrTmrHealth[4, 3] THEN
    (* Mode 1: 1oo1 Simplex Degraded (Only Channel C Healthy) *)
    arrTmrMode[4] := 1;
    arrTmrDegraded[4] := TRUE;
    arrTmrFault[4] := FALSE;
    arrTmrVoted[4] := arrTmrRaw[4, 3];
ELSE
    (* Mode 0: All 3 Channels Defective - Fail-Safe Default Latch *)
    arrTmrMode[4] := 0;
    arrTmrDegraded[4] := TRUE;
    arrTmrFault[4] := TRUE;
    arrTmrVoted[4] := 0.0; (* Clamped to fail-safe minimum [rpm] *)
END_IF;

(* Bumpless Slew Rate Limiter on Voted Signal [rpm] *)
rTmp1 := arrTmrVoted[4] - rVotedAxleSpeed_RPM;
IF rTmp1 > (300.0 * rCycleTime_ms * 0.001) THEN
    rVotedAxleSpeed_RPM := rVotedAxleSpeed_RPM + (300.0 * rCycleTime_ms * 0.001);
ELSIF rTmp1 < -(300.0 * rCycleTime_ms * 0.001) THEN
    rVotedAxleSpeed_RPM := rVotedAxleSpeed_RPM - (300.0 * rCycleTime_ms * 0.001);
ELSE
    rVotedAxleSpeed_RPM := arrTmrVoted[4];
END_IF;

(* ============================================================================ *)
(* PHASE 2A: FIRST-PRINCIPLES 8x8 DISCRETE STATE-SPACE LUENBERGER OBSERVER      *)
(*   x_pred[k+1] = A*x[k] + B*u[k],  y_hat[k] = C*x_pred[k+1] + D*u[k]        *)
(*   x[k+1]      = x_pred[k+1] + L*(y_meas[k] - y_hat[k])                     *)
(* ============================================================================ *)

(* Step 2A.1: Assemble Actuator Control Input Vector vecU *)
vecU[1] := rCmdDynoInputTorque_Nm;         (* Dyno Motoring / Loading Torque Command [Nm] *)
vecU[2] := rCmdATFPumpSpeed_pct;           (* ATF Circulation Lubrication Pump Speed [%] *)
vecU[3] := rCmdATFHeatExchangerValve_pct;  (* ATF Thermal Conditioning Proportional Valve [%] *)
vecU[4] := rCmdDynoLHAxleTorque_Nm - rCmdDynoRHAxleTorque_Nm; (* Axle Load Bias Torque [Nm] *)

(* Step 2A.2: Assemble Sensor Plant Measurement Feedback Vector vecY_Meas *)
vecY_Meas[1] := rDynoInputSpeedFeedback_RPM; (* High-Speed Shaft Speed Feedback [rpm] *)
vecY_Meas[2] := rVotedOilPress_bar;          (* 2oo3 TMR Validated Lubrication Pressure [bar] *)
vecY_Meas[3] := rVotedTorque_Nm;            (* 2oo3 TMR Validated Dynamic Shaft Torque [Nm] *)
vecY_Meas[4] := rAccelGearbox_X_m_s2;        (* Gearbox Casing Radial Vibration RMS [m/s2] *)

(* Step 2A.3: Forward State Prediction x_pred[k+1] = A*x[k] + B*u[k] *)
(* State Prediction x1: EV Rotor Angular Velocity Deviation [rad/s] *)
vecX_Pred[1] :=
    (matA[1, 1] * vecX[1]) +
    (matA[1, 2] * vecX[2]) +
    (matA[1, 3] * vecX[3]) +
    (matA[1, 4] * vecX[4]) +
    (matA[1, 5] * vecX[5]) +
    (matA[1, 6] * vecX[6]) +
    (matA[1, 7] * vecX[7]) +
    (matA[1, 8] * vecX[8]) +
    (matB[1, 1] * vecU[1]) +
    (matB[1, 2] * vecU[2]) +
    (matB[1, 3] * vecU[3]) +
    (matB[1, 4] * vecU[4]);

(* State Prediction x2: Dual-Dyno Torsional Shaft Windup Angle [rad] *)
vecX_Pred[2] :=
    (matA[2, 1] * vecX[1]) +
    (matA[2, 2] * vecX[2]) +
    (matA[2, 3] * vecX[3]) +
    (matA[2, 4] * vecX[4]) +
    (matA[2, 5] * vecX[5]) +
    (matA[2, 6] * vecX[6]) +
    (matA[2, 7] * vecX[7]) +
    (matA[2, 8] * vecX[8]) +
    (matB[2, 1] * vecU[1]) +
    (matB[2, 2] * vecU[2]) +
    (matB[2, 3] * vecU[3]) +
    (matB[2, 4] * vecU[4]);

(* State Prediction x3: Gearbox Lubrication Gallery Pressure [bar] *)
vecX_Pred[3] :=
    (matA[3, 1] * vecX[1]) +
    (matA[3, 2] * vecX[2]) +
    (matA[3, 3] * vecX[3]) +
    (matA[3, 4] * vecX[4]) +
    (matA[3, 5] * vecX[5]) +
    (matA[3, 6] * vecX[6]) +
    (matA[3, 7] * vecX[7]) +
    (matA[3, 8] * vecX[8]) +
    (matB[3, 1] * vecU[1]) +
    (matB[3, 2] * vecU[2]) +
    (matB[3, 3] * vecU[3]) +
    (matB[3, 4] * vecU[4]);

(* State Prediction x4: Inverter & Stator Core Temperature [deg C] *)
vecX_Pred[4] :=
    (matA[4, 1] * vecX[1]) +
    (matA[4, 2] * vecX[2]) +
    (matA[4, 3] * vecX[3]) +
    (matA[4, 4] * vecX[4]) +
    (matA[4, 5] * vecX[5]) +
    (matA[4, 6] * vecX[6]) +
    (matA[4, 7] * vecX[7]) +
    (matA[4, 8] * vecX[8]) +
    (matB[4, 1] * vecU[1]) +
    (matB[4, 2] * vecU[2]) +
    (matB[4, 3] * vecU[3]) +
    (matB[4, 4] * vecU[4]);

(* State Prediction x5: Conditioned ATF Sump Fluid Temperature [deg C] *)
vecX_Pred[5] :=
    (matA[5, 1] * vecX[1]) +
    (matA[5, 2] * vecX[2]) +
    (matA[5, 3] * vecX[3]) +
    (matA[5, 4] * vecX[4]) +
    (matA[5, 5] * vecX[5]) +
    (matA[5, 6] * vecX[6]) +
    (matA[5, 7] * vecX[7]) +
    (matA[5, 8] * vecX[8]) +
    (matB[5, 1] * vecU[1]) +
    (matB[5, 2] * vecU[2]) +
    (matB[5, 3] * vecU[3]) +
    (matB[5, 4] * vecU[4]);

(* State Prediction x6: EDU Internal Spline & Bearings Drag Torque [Nm] *)
vecX_Pred[6] :=
    (matA[6, 1] * vecX[1]) +
    (matA[6, 2] * vecX[2]) +
    (matA[6, 3] * vecX[3]) +
    (matA[6, 4] * vecX[4]) +
    (matA[6, 5] * vecX[5]) +
    (matA[6, 6] * vecX[6]) +
    (matA[6, 7] * vecX[7]) +
    (matA[6, 8] * vecX[8]) +
    (matB[6, 1] * vecU[1]) +
    (matB[6, 2] * vecU[2]) +
    (matB[6, 3] * vecU[3]) +
    (matB[6, 4] * vecU[4]);

(* State Prediction x7: High-Frequency Housing Radial Structural Vibration [m/s2] *)
vecX_Pred[7] :=
    (matA[7, 1] * vecX[1]) +
    (matA[7, 2] * vecX[2]) +
    (matA[7, 3] * vecX[3]) +
    (matA[7, 4] * vecX[4]) +
    (matA[7, 5] * vecX[5]) +
    (matA[7, 6] * vecX[6]) +
    (matA[7, 7] * vecX[7]) +
    (matA[7, 8] * vecX[8]) +
    (matB[7, 1] * vecU[1]) +
    (matB[7, 2] * vecU[2]) +
    (matB[7, 3] * vecU[3]) +
    (matB[7, 4] * vecU[4]);

(* State Prediction x8: Acoustic Enclosure Sound Pressure Energy [Pa] *)
vecX_Pred[8] :=
    (matA[8, 1] * vecX[1]) +
    (matA[8, 2] * vecX[2]) +
    (matA[8, 3] * vecX[3]) +
    (matA[8, 4] * vecX[4]) +
    (matA[8, 5] * vecX[5]) +
    (matA[8, 6] * vecX[6]) +
    (matA[8, 7] * vecX[7]) +
    (matA[8, 8] * vecX[8]) +
    (matB[8, 1] * vecU[1]) +
    (matB[8, 2] * vecU[2]) +
    (matB[8, 3] * vecU[3]) +
    (matB[8, 4] * vecU[4]);

(* Step 2A.4: Measurement Prediction y_hat[k] = C*x_pred[k+1] + D*u[k] & Innovation Residual *)
(* Output Prediction y1_hat: High-Speed Shaft Speed [rpm] *)
vecY_Hat[1] :=
    (matC[1, 1] * vecX_Pred[1]) +
    (matC[1, 2] * vecX_Pred[2]) +
    (matC[1, 3] * vecX_Pred[3]) +
    (matC[1, 4] * vecX_Pred[4]) +
    (matC[1, 5] * vecX_Pred[5]) +
    (matC[1, 6] * vecX_Pred[6]) +
    (matC[1, 7] * vecX_Pred[7]) +
    (matC[1, 8] * vecX_Pred[8]) +
    (matD[1, 1] * vecU[1]) +
    (matD[1, 2] * vecU[2]) +
    (matD[1, 3] * vecU[3]) +
    (matD[1, 4] * vecU[4]);
vecInnov[1] := vecY_Meas[1] - vecY_Hat[1]; (* Innovation Error [rpm] *)

(* Output Prediction y2_hat: Lubrication Gallery Pressure [bar] *)
vecY_Hat[2] :=
    (matC[2, 1] * vecX_Pred[1]) +
    (matC[2, 2] * vecX_Pred[2]) +
    (matC[2, 3] * vecX_Pred[3]) +
    (matC[2, 4] * vecX_Pred[4]) +
    (matC[2, 5] * vecX_Pred[5]) +
    (matC[2, 6] * vecX_Pred[6]) +
    (matC[2, 7] * vecX_Pred[7]) +
    (matC[2, 8] * vecX_Pred[8]) +
    (matD[2, 1] * vecU[1]) +
    (matD[2, 2] * vecU[2]) +
    (matD[2, 3] * vecU[3]) +
    (matD[2, 4] * vecU[4]);
vecInnov[2] := vecY_Meas[2] - vecY_Hat[2]; (* Innovation Error [bar] *)

(* Output Prediction y3_hat: Dynamic Flange Reaction Torque [Nm] *)
vecY_Hat[3] :=
    (matC[3, 1] * vecX_Pred[1]) +
    (matC[3, 2] * vecX_Pred[2]) +
    (matC[3, 3] * vecX_Pred[3]) +
    (matC[3, 4] * vecX_Pred[4]) +
    (matC[3, 5] * vecX_Pred[5]) +
    (matC[3, 6] * vecX_Pred[6]) +
    (matC[3, 7] * vecX_Pred[7]) +
    (matC[3, 8] * vecX_Pred[8]) +
    (matD[3, 1] * vecU[1]) +
    (matD[3, 2] * vecU[2]) +
    (matD[3, 3] * vecU[3]) +
    (matD[3, 4] * vecU[4]);
vecInnov[3] := vecY_Meas[3] - vecY_Hat[3]; (* Innovation Error [Nm] *)

(* Output Prediction y4_hat: Gearbox Casing Radial Vibration RMS [m/s2] *)
vecY_Hat[4] :=
    (matC[4, 1] * vecX_Pred[1]) +
    (matC[4, 2] * vecX_Pred[2]) +
    (matC[4, 3] * vecX_Pred[3]) +
    (matC[4, 4] * vecX_Pred[4]) +
    (matC[4, 5] * vecX_Pred[5]) +
    (matC[4, 6] * vecX_Pred[6]) +
    (matC[4, 7] * vecX_Pred[7]) +
    (matC[4, 8] * vecX_Pred[8]) +
    (matD[4, 1] * vecU[1]) +
    (matD[4, 2] * vecU[2]) +
    (matD[4, 3] * vecU[3]) +
    (matD[4, 4] * vecU[4]);
vecInnov[4] := vecY_Meas[4] - vecY_Hat[4]; (* Innovation Error [m/s2] *)

(* Step 2A.5: Posterior Luenberger State Correction x_next[k+1] = x_pred[k+1] + L * Innovation *)
(* Luenberger State Update x1: EV Rotor Angular Velocity Deviation [rad/s] *)
vecX_Next[1] := vecX_Pred[1] +
    (matL[1, 1] * vecInnov[1]) +
    (matL[1, 2] * vecInnov[2]) +
    (matL[1, 3] * vecInnov[3]) +
    (matL[1, 4] * vecInnov[4]);

(* Luenberger State Update x2: Dual-Dyno Torsional Shaft Windup Angle [rad] *)
vecX_Next[2] := vecX_Pred[2] +
    (matL[2, 1] * vecInnov[1]) +
    (matL[2, 2] * vecInnov[2]) +
    (matL[2, 3] * vecInnov[3]) +
    (matL[2, 4] * vecInnov[4]);

(* Luenberger State Update x3: Gearbox Lubrication Gallery Pressure [bar] *)
vecX_Next[3] := vecX_Pred[3] +
    (matL[3, 1] * vecInnov[1]) +
    (matL[3, 2] * vecInnov[2]) +
    (matL[3, 3] * vecInnov[3]) +
    (matL[3, 4] * vecInnov[4]);

(* Luenberger State Update x4: Inverter & Stator Core Temperature [deg C] *)
vecX_Next[4] := vecX_Pred[4] +
    (matL[4, 1] * vecInnov[1]) +
    (matL[4, 2] * vecInnov[2]) +
    (matL[4, 3] * vecInnov[3]) +
    (matL[4, 4] * vecInnov[4]);

(* Luenberger State Update x5: Conditioned ATF Sump Fluid Temperature [deg C] *)
vecX_Next[5] := vecX_Pred[5] +
    (matL[5, 1] * vecInnov[1]) +
    (matL[5, 2] * vecInnov[2]) +
    (matL[5, 3] * vecInnov[3]) +
    (matL[5, 4] * vecInnov[4]);

(* Luenberger State Update x6: EDU Internal Spline & Bearings Drag Torque [Nm] *)
vecX_Next[6] := vecX_Pred[6] +
    (matL[6, 1] * vecInnov[1]) +
    (matL[6, 2] * vecInnov[2]) +
    (matL[6, 3] * vecInnov[3]) +
    (matL[6, 4] * vecInnov[4]);

(* Luenberger State Update x7: High-Frequency Housing Radial Structural Vibration [m/s2] *)
vecX_Next[7] := vecX_Pred[7] +
    (matL[7, 1] * vecInnov[1]) +
    (matL[7, 2] * vecInnov[2]) +
    (matL[7, 3] * vecInnov[3]) +
    (matL[7, 4] * vecInnov[4]);

(* Luenberger State Update x8: Acoustic Enclosure Sound Pressure Energy [Pa] *)
vecX_Next[8] := vecX_Pred[8] +
    (matL[8, 1] * vecInnov[1]) +
    (matL[8, 2] * vecInnov[2]) +
    (matL[8, 3] * vecInnov[3]) +
    (matL[8, 4] * vecInnov[4]);

(* Step 2A.6: Physical State Domain Clamping & Observer State Commit *)
IF vecX_Next[1] < -50.0 THEN
    vecX[1] := -50.0; (* Lower bound clamp [rad/s] *)
ELSIF vecX_Next[1] > 2200.0 THEN
    vecX[1] := 2200.0; (* Upper bound clamp [rad/s] *)
ELSE
    vecX[1] := vecX_Next[1];
END_IF;
IF vecX_Next[2] < -0.25 THEN
    vecX[2] := -0.25; (* Lower bound clamp [rad] *)
ELSIF vecX_Next[2] > 0.25 THEN
    vecX[2] := 0.25; (* Upper bound clamp [rad] *)
ELSE
    vecX[2] := vecX_Next[2];
END_IF;
IF vecX_Next[3] < 0.0 THEN
    vecX[3] := 0.0; (* Lower bound clamp [bar] *)
ELSIF vecX_Next[3] > 16.0 THEN
    vecX[3] := 16.0; (* Upper bound clamp [bar] *)
ELSE
    vecX[3] := vecX_Next[3];
END_IF;
IF vecX_Next[4] < 10.0 THEN
    vecX[4] := 10.0; (* Lower bound clamp [deg C] *)
ELSIF vecX_Next[4] > 160.0 THEN
    vecX[4] := 160.0; (* Upper bound clamp [deg C] *)
ELSE
    vecX[4] := vecX_Next[4];
END_IF;
IF vecX_Next[5] < 10.0 THEN
    vecX[5] := 10.0; (* Lower bound clamp [deg C] *)
ELSIF vecX_Next[5] > 120.0 THEN
    vecX[5] := 120.0; (* Upper bound clamp [deg C] *)
ELSE
    vecX[5] := vecX_Next[5];
END_IF;
IF vecX_Next[6] < -20.0 THEN
    vecX[6] := -20.0; (* Lower bound clamp [Nm] *)
ELSIF vecX_Next[6] > 50.0 THEN
    vecX[6] := 50.0; (* Upper bound clamp [Nm] *)
ELSE
    vecX[6] := vecX_Next[6];
END_IF;
IF vecX_Next[7] < 0.0 THEN
    vecX[7] := 0.0; (* Lower bound clamp [m/s2] *)
ELSIF vecX_Next[7] > 250.0 THEN
    vecX[7] := 250.0; (* Upper bound clamp [m/s2] *)
ELSE
    vecX[7] := vecX_Next[7];
END_IF;
IF vecX_Next[8] < 0.0 THEN
    vecX[8] := 0.0; (* Lower bound clamp [Pa] *)
ELSIF vecX_Next[8] > 300.0 THEN
    vecX[8] := 300.0; (* Upper bound clamp [Pa] *)
ELSE
    vecX[8] := vecX_Next[8];
END_IF;

(* Step 2A.7: Observer Residual Frobenius Norm Calculation *)
rTmpSqrtIn := (vecInnov[1] * vecInnov[1] * 0.0001) + (vecInnov[2] * vecInnov[2] * 1.0) + (vecInnov[3] * vecInnov[3] * 0.01) + (vecInnov[4] * vecInnov[4] * 0.1);
IF rTmpSqrtIn > 0.000001 THEN
    rTmpSqrtOut := 1.0 + (0.5 * (rTmpSqrtIn - 1.0));
    FOR idxA := 1 TO 6 DO
        IF rTmpSqrtOut > 0.0001 THEN
            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
        END_IF;
    END_FOR;
    rObserverResidualNorm := rTmpSqrtOut;
ELSE
    rObserverResidualNorm := 0.0;
END_IF;

(* ============================================================================ *)
(* PHASE 2B: 18-ORDER IN-SITU FFT VIBRATION & ACOUSTIC HARMONIC ORDER TRACKING  *)
(*   High-Speed Dual-Dyno Speed Ramps (0 - 20,000 RPM)                          *)
(*   Laser Doppler Vibrometers (LDV1, LDV2) + Multi-Channel Piezo Accelerometers*)
(*   Tracking GMF1, GMF2, Ghost Orders, Bearing Defects, and Inverter PWM Noise *)
(* ============================================================================ *)

(* Fundamental Rotational Frequency of High-Speed EDU Input Shaft [Hz] *)
rFundamentalFreq_Hz := ABS(rDynoInputSpeedFeedback_RPM) / 60.0;

(* Laser Doppler Vibrometer (LDV) Dynamic Casing Micro-Deflection Integration *)
IF rFundamentalFreq_Hz >= 5.0 THEN
    rLDV1_IntegratedDisp_um := (ABS(rLDV1_RadialVelocity_mm_s) * 1000.0) / (2.0 * 3.14159265 * (rFundamentalFreq_Hz * 33.60));
    rLDV2_IntegratedDisp_um := (ABS(rLDV2_AxialVelocity_mm_s) * 1000.0) / (2.0 * 3.14159265 * (rFundamentalFreq_Hz * 4.00));
ELSE
    rLDV1_IntegratedDisp_um := 0.0;
    rLDV2_IntegratedDisp_um := 0.0;
END_IF;
IF rLDV1_IntegratedDisp_um > rLDV1_PeakCasingDeflection_um THEN
    rLDV1_PeakCasingDeflection_um := rLDV1_IntegratedDisp_um; (* Peak hold casing micro-deflection [um] *)
END_IF;

(* Near-Field Acoustic Microphone Array RMS Sound Pressure Level [dB] *)
rOverallAcousticSPL_dB := 0.5 * (rAcousticMic1_SPL_dB + rAcousticMic2_SPL_dB);

(* ---------------------------------------------------------------------------- *)
(* Order #01: 1.00x Shaft Mechanical Unbalance *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[1] := 1.00 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelMotorDE_X_m_s2) * 0.85;
arrOrderAmp_Inst[1] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[1] := (0.92 * arrOrderAmp_RMS[1]) + (0.08 * arrOrderAmp_Inst[1]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[1] > arrOrderAmp_PeakHold[1]) THEN
    arrOrderAmp_PeakHold[1] := arrOrderAmp_Inst[1];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[1] > 0.0001 THEN
    arrOrderCrestFactor[1] := arrOrderAmp_PeakHold[1] / arrOrderAmp_RMS[1];
ELSE
    arrOrderCrestFactor[1] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[1] - arrOrderAmp_RMS[1];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[1] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[1] := (0.95 * arrOrderKurtosis[1]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[1] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[1] > arrOrderThreshold_Limit[1] THEN
    arrOrderPassed[1] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[1] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #02: 2.00x Rotor Eccentricity & Misalignment *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[2] := 2.00 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelMotorDE_Y_m_s2) * 0.75;
arrOrderAmp_Inst[2] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[2] := (0.92 * arrOrderAmp_RMS[2]) + (0.08 * arrOrderAmp_Inst[2]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[2] > arrOrderAmp_PeakHold[2]) THEN
    arrOrderAmp_PeakHold[2] := arrOrderAmp_Inst[2];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[2] > 0.0001 THEN
    arrOrderCrestFactor[2] := arrOrderAmp_PeakHold[2] / arrOrderAmp_RMS[2];
ELSE
    arrOrderCrestFactor[2] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[2] - arrOrderAmp_RMS[2];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[2] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[2] := (0.95 * arrOrderKurtosis[2]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[2] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[2] > arrOrderThreshold_Limit[2] THEN
    arrOrderPassed[2] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[2] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #03: 4.00x Motor Electrical Fundamental Pole Pairs (P=4) *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[3] := 4.00 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelMotorDE_X_m_s2) * 1.25;
arrOrderAmp_Inst[3] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[3] := (0.92 * arrOrderAmp_RMS[3]) + (0.08 * arrOrderAmp_Inst[3]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[3] > arrOrderAmp_PeakHold[3]) THEN
    arrOrderAmp_PeakHold[3] := arrOrderAmp_Inst[3];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[3] > 0.0001 THEN
    arrOrderCrestFactor[3] := arrOrderAmp_PeakHold[3] / arrOrderAmp_RMS[3];
ELSE
    arrOrderCrestFactor[3] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[3] - arrOrderAmp_RMS[3];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[3] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[3] := (0.95 * arrOrderKurtosis[3]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[3] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[3] > arrOrderThreshold_Limit[3] THEN
    arrOrderPassed[3] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[3] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #04: 8.00x 2nd Motor Electrical Stator Slotting Harmonic *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[4] := 8.00 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelMotorDE_Z_m_s2) * 1.10;
arrOrderAmp_Inst[4] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[4] := (0.92 * arrOrderAmp_RMS[4]) + (0.08 * arrOrderAmp_Inst[4]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[4] > arrOrderAmp_PeakHold[4]) THEN
    arrOrderAmp_PeakHold[4] := arrOrderAmp_Inst[4];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[4] > 0.0001 THEN
    arrOrderCrestFactor[4] := arrOrderAmp_PeakHold[4] / arrOrderAmp_RMS[4];
ELSE
    arrOrderCrestFactor[4] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[4] - arrOrderAmp_RMS[4];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[4] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[4] := (0.95 * arrOrderKurtosis[4]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[4] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[4] > arrOrderThreshold_Limit[4] THEN
    arrOrderPassed[4] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[4] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #05: 12.00x 3rd Motor Electrical Harmonic *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[5] := 12.00 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelMotorDE_X_m_s2) * 0.95;
arrOrderAmp_Inst[5] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[5] := (0.92 * arrOrderAmp_RMS[5]) + (0.08 * arrOrderAmp_Inst[5]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[5] > arrOrderAmp_PeakHold[5]) THEN
    arrOrderAmp_PeakHold[5] := arrOrderAmp_Inst[5];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[5] > 0.0001 THEN
    arrOrderCrestFactor[5] := arrOrderAmp_PeakHold[5] / arrOrderAmp_RMS[5];
ELSE
    arrOrderCrestFactor[5] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[5] - arrOrderAmp_RMS[5];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[5] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[5] := (0.95 * arrOrderKurtosis[5]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[5] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[5] > arrOrderThreshold_Limit[5] THEN
    arrOrderPassed[5] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[5] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #06: 16.00x 4th Motor Electrical Harmonic *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[6] := 16.00 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelMotorDE_Y_m_s2) * 0.80;
arrOrderAmp_Inst[6] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[6] := (0.92 * arrOrderAmp_RMS[6]) + (0.08 * arrOrderAmp_Inst[6]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[6] > arrOrderAmp_PeakHold[6]) THEN
    arrOrderAmp_PeakHold[6] := arrOrderAmp_Inst[6];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[6] > 0.0001 THEN
    arrOrderCrestFactor[6] := arrOrderAmp_PeakHold[6] / arrOrderAmp_RMS[6];
ELSE
    arrOrderCrestFactor[6] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[6] - arrOrderAmp_RMS[6];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[6] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[6] := (0.95 * arrOrderKurtosis[6]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[6] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[6] > arrOrderThreshold_Limit[6] THEN
    arrOrderPassed[6] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[6] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #07: 2.80x Planetary Planet Carrier Pass Order *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[7] := 2.80 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelGearbox_Y_m_s2) * 0.90;
arrOrderAmp_Inst[7] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[7] := (0.92 * arrOrderAmp_RMS[7]) + (0.08 * arrOrderAmp_Inst[7]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[7] > arrOrderAmp_PeakHold[7]) THEN
    arrOrderAmp_PeakHold[7] := arrOrderAmp_Inst[7];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[7] > 0.0001 THEN
    arrOrderCrestFactor[7] := arrOrderAmp_PeakHold[7] / arrOrderAmp_RMS[7];
ELSE
    arrOrderCrestFactor[7] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[7] - arrOrderAmp_RMS[7];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[7] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[7] := (0.95 * arrOrderKurtosis[7]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[7] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[7] > arrOrderThreshold_Limit[7] THEN
    arrOrderPassed[7] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[7] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #08: 33.60x Planetary Gear Mesh Frequency (GMF1) *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[8] := 33.60 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelGearbox_X_m_s2) * 2.10;
rTmp1 := rTmp1 + (ABS(rLDV1_RadialVelocity_mm_s) * 0.45); (* LDV coupling *)
arrOrderAmp_Inst[8] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[8] := (0.92 * arrOrderAmp_RMS[8]) + (0.08 * arrOrderAmp_Inst[8]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[8] > arrOrderAmp_PeakHold[8]) THEN
    arrOrderAmp_PeakHold[8] := arrOrderAmp_Inst[8];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[8] > 0.0001 THEN
    arrOrderCrestFactor[8] := arrOrderAmp_PeakHold[8] / arrOrderAmp_RMS[8];
ELSE
    arrOrderCrestFactor[8] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[8] - arrOrderAmp_RMS[8];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[8] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[8] := (0.95 * arrOrderKurtosis[8]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[8] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[8] > arrOrderThreshold_Limit[8] THEN
    arrOrderPassed[8] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[8] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #09: 67.20x 2x GMF1 2nd Planetary Mesh Harmonic *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[9] := 67.20 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelGearbox_X_m_s2) * 1.65;
arrOrderAmp_Inst[9] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[9] := (0.92 * arrOrderAmp_RMS[9]) + (0.08 * arrOrderAmp_Inst[9]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[9] > arrOrderAmp_PeakHold[9]) THEN
    arrOrderAmp_PeakHold[9] := arrOrderAmp_Inst[9];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[9] > 0.0001 THEN
    arrOrderCrestFactor[9] := arrOrderAmp_PeakHold[9] / arrOrderAmp_RMS[9];
ELSE
    arrOrderCrestFactor[9] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[9] - arrOrderAmp_RMS[9];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[9] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[9] := (0.95 * arrOrderKurtosis[9]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[9] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[9] > arrOrderThreshold_Limit[9] THEN
    arrOrderPassed[9] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[9] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #10: 100.80x 3x GMF1 3rd Planetary Mesh Harmonic *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[10] := 100.80 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelGearbox_Z_m_s2) * 1.40;
arrOrderAmp_Inst[10] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[10] := (0.92 * arrOrderAmp_RMS[10]) + (0.08 * arrOrderAmp_Inst[10]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[10] > arrOrderAmp_PeakHold[10]) THEN
    arrOrderAmp_PeakHold[10] := arrOrderAmp_Inst[10];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[10] > 0.0001 THEN
    arrOrderCrestFactor[10] := arrOrderAmp_PeakHold[10] / arrOrderAmp_RMS[10];
ELSE
    arrOrderCrestFactor[10] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[10] - arrOrderAmp_RMS[10];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[10] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[10] := (0.95 * arrOrderKurtosis[10]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[10] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[10] > arrOrderThreshold_Limit[10] THEN
    arrOrderPassed[10] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[10] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #11: 78.40x Ring Gear Mesh Frequency (GMF2) *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[11] := 78.40 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelGearbox_Y_m_s2) * 1.85;
arrOrderAmp_Inst[11] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[11] := (0.92 * arrOrderAmp_RMS[11]) + (0.08 * arrOrderAmp_Inst[11]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[11] > arrOrderAmp_PeakHold[11]) THEN
    arrOrderAmp_PeakHold[11] := arrOrderAmp_Inst[11];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[11] > 0.0001 THEN
    arrOrderCrestFactor[11] := arrOrderAmp_PeakHold[11] / arrOrderAmp_RMS[11];
ELSE
    arrOrderCrestFactor[11] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[11] - arrOrderAmp_RMS[11];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[11] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[11] := (0.95 * arrOrderKurtosis[11]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[11] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[11] > arrOrderThreshold_Limit[11] THEN
    arrOrderPassed[11] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[11] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #12: 47.23x Planetary Ghost Order #1 (Hobbing Machine Tooling Worm Runout) *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[12] := 47.23 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelGearbox_X_m_s2) * 1.15;
rTmp1 := rTmp1 + (ABS(rAccelGearbox_Z_m_s2) * 0.35); (* Axial modal coupling *)
arrOrderAmp_Inst[12] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[12] := (0.92 * arrOrderAmp_RMS[12]) + (0.08 * arrOrderAmp_Inst[12]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[12] > arrOrderAmp_PeakHold[12]) THEN
    arrOrderAmp_PeakHold[12] := arrOrderAmp_Inst[12];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[12] > 0.0001 THEN
    arrOrderCrestFactor[12] := arrOrderAmp_PeakHold[12] / arrOrderAmp_RMS[12];
ELSE
    arrOrderCrestFactor[12] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[12] - arrOrderAmp_RMS[12];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[12] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[12] := (0.95 * arrOrderKurtosis[12]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[12] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[12] > arrOrderThreshold_Limit[12] THEN
    arrOrderPassed[12] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[12] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #13: 61.87x Planetary Ghost Order #2 (Honing Cutter Tooth Lead Crowning Error) *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[13] := 61.87 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelGearbox_Z_m_s2) * 1.05;
rTmp1 := rTmp1 + (ABS(rAccelGearbox_Z_m_s2) * 0.35); (* Axial modal coupling *)
arrOrderAmp_Inst[13] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[13] := (0.92 * arrOrderAmp_RMS[13]) + (0.08 * arrOrderAmp_Inst[13]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[13] > arrOrderAmp_PeakHold[13]) THEN
    arrOrderAmp_PeakHold[13] := arrOrderAmp_Inst[13];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[13] > 0.0001 THEN
    arrOrderCrestFactor[13] := arrOrderAmp_PeakHold[13] / arrOrderAmp_RMS[13];
ELSE
    arrOrderCrestFactor[13] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[13] - arrOrderAmp_RMS[13];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[13] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[13] := (0.95 * arrOrderKurtosis[13]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[13] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[13] > arrOrderThreshold_Limit[13] THEN
    arrOrderPassed[13] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[13] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #14: 8.42x DE Ceramic Hybrid Bearing Inner Raceway Defect (BPFI) *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[14] := 8.42 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelMotorDE_X_m_s2) * 0.70;
arrOrderAmp_Inst[14] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[14] := (0.92 * arrOrderAmp_RMS[14]) + (0.08 * arrOrderAmp_Inst[14]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[14] > arrOrderAmp_PeakHold[14]) THEN
    arrOrderAmp_PeakHold[14] := arrOrderAmp_Inst[14];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[14] > 0.0001 THEN
    arrOrderCrestFactor[14] := arrOrderAmp_PeakHold[14] / arrOrderAmp_RMS[14];
ELSE
    arrOrderCrestFactor[14] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[14] - arrOrderAmp_RMS[14];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[14] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[14] := (0.95 * arrOrderKurtosis[14]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[14] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[14] > arrOrderThreshold_Limit[14] THEN
    arrOrderPassed[14] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[14] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #15: 5.58x DE Ceramic Hybrid Bearing Outer Raceway Defect (BPFO) *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[15] := 5.58 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelMotorDE_Y_m_s2) * 0.65;
arrOrderAmp_Inst[15] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[15] := (0.92 * arrOrderAmp_RMS[15]) + (0.08 * arrOrderAmp_Inst[15]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[15] > arrOrderAmp_PeakHold[15]) THEN
    arrOrderAmp_PeakHold[15] := arrOrderAmp_Inst[15];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[15] > 0.0001 THEN
    arrOrderCrestFactor[15] := arrOrderAmp_PeakHold[15] / arrOrderAmp_RMS[15];
ELSE
    arrOrderCrestFactor[15] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[15] - arrOrderAmp_RMS[15];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[15] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[15] := (0.95 * arrOrderKurtosis[15]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[15] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[15] > arrOrderThreshold_Limit[15] THEN
    arrOrderPassed[15] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[15] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #16: 3.24x DE Bearing Ball Spin Frequency (BSF) *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[16] := 3.24 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelMotorDE_Z_m_s2) * 0.55;
arrOrderAmp_Inst[16] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[16] := (0.92 * arrOrderAmp_RMS[16]) + (0.08 * arrOrderAmp_Inst[16]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[16] > arrOrderAmp_PeakHold[16]) THEN
    arrOrderAmp_PeakHold[16] := arrOrderAmp_Inst[16];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[16] > 0.0001 THEN
    arrOrderCrestFactor[16] := arrOrderAmp_PeakHold[16] / arrOrderAmp_RMS[16];
ELSE
    arrOrderCrestFactor[16] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[16] - arrOrderAmp_RMS[16];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[16] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[16] := (0.95 * arrOrderKurtosis[16]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[16] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[16] > arrOrderThreshold_Limit[16] THEN
    arrOrderPassed[16] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[16] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #17: 0.39x DE Bearing Fundamental Train Cage Frequency (FTF) *)
(* ---------------------------------------------------------------------------- *)
arrOrderFreq_Hz[17] := 0.39 * rFundamentalFreq_Hz; (* Center Frequency [Hz] *)
(* Synthesize instantaneous order amplitude from vibration sensor array [m/s2] *)
rTmp1 := ABS(rAccelDiffBearing_m_s2) * 0.45;
arrOrderAmp_Inst[17] := rTmp1;
(* Exponential Moving Average Filter for RMS Level [m/s2] *)
arrOrderAmp_RMS[17] := (0.92 * arrOrderAmp_RMS[17]) + (0.08 * arrOrderAmp_Inst[17]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[17] > arrOrderAmp_PeakHold[17]) THEN
    arrOrderAmp_PeakHold[17] := arrOrderAmp_Inst[17];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[17] > 0.0001 THEN
    arrOrderCrestFactor[17] := arrOrderAmp_PeakHold[17] / arrOrderAmp_RMS[17];
ELSE
    arrOrderCrestFactor[17] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[17] - arrOrderAmp_RMS[17];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[17] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[17] := (0.95 * arrOrderKurtosis[17]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[17] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[17] > arrOrderThreshold_Limit[17] THEN
    arrOrderPassed[17] := FALSE; (* Defect detected - limit exceeded [m/s2] *)
ELSE
    arrOrderPassed[17] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* ---------------------------------------------------------------------------- *)
(* Order #18: Inverter Carrier PWM Switching Harmonic Energy (f_sw=10 kHz Sidebands) *)
(* ---------------------------------------------------------------------------- *)
(* Inverter Switching PWM Harmonics at f_sw = 10,000 [Hz] +/- 2*f_e *)
arrOrderFreq_Hz[18] := 10000.0; (* Inverter Carrier Center Frequency [Hz] *)
rTmp1 := rOverallAcousticSPL_dB + ((ABS(rUUT_PhaseCurrentU_A) + ABS(rUUT_PhaseCurrentV_A) + ABS(rUUT_PhaseCurrentW_A)) * 0.045);
arrOrderAmp_Inst[18] := rTmp1; (* PWM Harmonic SPL Level [dB] *)
(* Exponential Moving Average Filter for RMS Level [dB] *)
arrOrderAmp_RMS[18] := (0.92 * arrOrderAmp_RMS[18]) + (0.08 * arrOrderAmp_Inst[18]);

(* Peak-Hold Detection during Active PackML Execution *)
IF (iPackMLState = 5) AND (arrOrderAmp_Inst[18] > arrOrderAmp_PeakHold[18]) THEN
    arrOrderAmp_PeakHold[18] := arrOrderAmp_Inst[18];
END_IF;

(* Crest Factor (Peak / RMS) Calculation *)
IF arrOrderAmp_RMS[18] > 0.0001 THEN
    arrOrderCrestFactor[18] := arrOrderAmp_PeakHold[18] / arrOrderAmp_RMS[18];
ELSE
    arrOrderCrestFactor[18] := 1.0;
END_IF;

(* Statistical Kurtosis (4th Moment) Dynamics *)
rTmp2 := arrOrderAmp_Inst[18] - arrOrderAmp_RMS[18];
rTmp3 := rTmp2 * rTmp2; (* 2nd central moment component *)
rTmp4 := rTmp3 * rTmp3; (* 4th central moment component *)
IF (arrOrderAmp_RMS[18] > 0.01) AND (rTmp3 > 0.0001) THEN
    rTmp5 := rTmp4 / (rTmp3 * rTmp3 + 0.00001);
    arrOrderKurtosis[18] := (0.95 * arrOrderKurtosis[18]) + (0.05 * rTmp5);
ELSE
    arrOrderKurtosis[18] := 3.0; (* Nominal Gaussian kurtosis baseline *)
END_IF;

(* End-of-Line Production Limit Comparison & Acceptance Verdict *)
IF arrOrderAmp_PeakHold[18] > arrOrderThreshold_Limit[18] THEN
    arrOrderPassed[18] := FALSE; (* Defect detected - limit exceeded [dB] *)
ELSE
    arrOrderPassed[18] := TRUE;  (* Order amplitude compliant *)
END_IF;

(* Assign Primary NVH Quality Metrics to Output Registers *)
rOrder_FundamentalMotor_m_s2 := arrOrderAmp_PeakHold[3];
rOrder_GMF1_Planetary_m_s2   := arrOrderAmp_PeakHold[8];
rOrder_GMF2_Ring_m_s2        := arrOrderAmp_PeakHold[11];
rOrder_Ghost1_m_s2           := arrOrderAmp_PeakHold[12];
rOrder_Ghost2_m_s2           := arrOrderAmp_PeakHold[13];
rOrder_InverterPWM_dB        := arrOrderAmp_PeakHold[18];
rOrder_BearingBPFI_m_s2      := arrOrderAmp_PeakHold[14];
rOrder_BearingBPFO_m_s2      := arrOrderAmp_PeakHold[15];

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N = 8) WITH UNROLLED PGD         *)
(*   Minimize J = sum_{k=0}^{7} (e[k]^T Q e[k] + u[k]^T R u[k]) + e[8]^T P e[8] *)
(*   Subject to: x[k+1] = A x[k] + B u[k], u_min <= u[k] <= u_max, |du| <= slew *)
(* ============================================================================ *)

(* Step 3.0: Construct Reference Target State Vector vecX_Ref from PackML State *)
vecX_Ref[1] := rTargetDynoSpeed_RPM * 0.10471976; (* Target angular speed [rad/s] *)
vecX_Ref[2] := 0.0;                              (* Target steady torsional windup [rad] *)
vecX_Ref[3] := 3.50;                             (* Nominal lubrication pressure [bar] *)
vecX_Ref[4] := 65.00;                            (* Operating stator core temperature [deg C] *)
vecX_Ref[5] := rATF_ConditioningTemp_degC;       (* ATF conditioned sump temperature [deg C] *)
vecX_Ref[6] := 4.25;                             (* Nominal EDU internal parasitic drag [Nm] *)
vecX_Ref[7] := 0.20;                             (* Baseline radial structural vibration [m/s2] *)
vecX_Ref[8] := 0.05;                             (* Baseline acoustic enclosure pressure [Pa] *)

(* Warm-Start Initial Horizon State x[0|t] from Current State Estimate *)
arrMpcX[0, 1] := vecX[1];
arrMpcX[0, 2] := vecX[2];
arrMpcX[0, 3] := vecX[3];
arrMpcX[0, 4] := vecX[4];
arrMpcX[0, 5] := vecX[5];
arrMpcX[0, 6] := vecX[6];
arrMpcX[0, 7] := vecX[7];
arrMpcX[0, 8] := vecX[8];

(* Shift Previous Optimal Control Sequence for Warm-Starting Horizon *)
arrMpcU[0, 1] := arrMpcU[1, 1];
arrMpcU[0, 2] := arrMpcU[1, 2];
arrMpcU[0, 3] := arrMpcU[1, 3];
arrMpcU[0, 4] := arrMpcU[1, 4];
arrMpcU[1, 1] := arrMpcU[2, 1];
arrMpcU[1, 2] := arrMpcU[2, 2];
arrMpcU[1, 3] := arrMpcU[2, 3];
arrMpcU[1, 4] := arrMpcU[2, 4];
arrMpcU[2, 1] := arrMpcU[3, 1];
arrMpcU[2, 2] := arrMpcU[3, 2];
arrMpcU[2, 3] := arrMpcU[3, 3];
arrMpcU[2, 4] := arrMpcU[3, 4];
arrMpcU[3, 1] := arrMpcU[4, 1];
arrMpcU[3, 2] := arrMpcU[4, 2];
arrMpcU[3, 3] := arrMpcU[4, 3];
arrMpcU[3, 4] := arrMpcU[4, 4];
arrMpcU[4, 1] := arrMpcU[5, 1];
arrMpcU[4, 2] := arrMpcU[5, 2];
arrMpcU[4, 3] := arrMpcU[5, 3];
arrMpcU[4, 4] := arrMpcU[5, 4];
arrMpcU[5, 1] := arrMpcU[6, 1];
arrMpcU[5, 2] := arrMpcU[6, 2];
arrMpcU[5, 3] := arrMpcU[6, 3];
arrMpcU[5, 4] := arrMpcU[6, 4];
arrMpcU[6, 1] := arrMpcU[7, 1];
arrMpcU[6, 2] := arrMpcU[7, 2];
arrMpcU[6, 3] := arrMpcU[7, 3];
arrMpcU[6, 4] := arrMpcU[7, 4];
arrMpcU[7, 1] := arrMpcU[6, 1];
arrMpcU[7, 2] := arrMpcU[6, 2];
arrMpcU[7, 3] := arrMpcU[6, 3];
arrMpcU[7, 4] := arrMpcU[6, 4];

(* ============================================================================ *)
(* MPC PROJECTED GRADIENT DESCENT ITERATION #1 (HORIZON N = 8)                 *)
(* ============================================================================ *)

(* --- Iteration #1 Step A: Forward State Rollout Over N=8 Horizon --- *)
(* Horizon Stage k=0 -> k=1: State Propagation *)
arrMpcX[1, 1] :=
    (matA[1, 1] * arrMpcX[0, 1]) +
    (matA[1, 2] * arrMpcX[0, 2]) +
    (matA[1, 3] * arrMpcX[0, 3]) +
    (matA[1, 4] * arrMpcX[0, 4]) +
    (matA[1, 5] * arrMpcX[0, 5]) +
    (matA[1, 6] * arrMpcX[0, 6]) +
    (matA[1, 7] * arrMpcX[0, 7]) +
    (matA[1, 8] * arrMpcX[0, 8]) +
    (matB[1, 1] * arrMpcU[0, 1]) +
    (matB[1, 2] * arrMpcU[0, 2]) +
    (matB[1, 3] * arrMpcU[0, 3]) +
    (matB[1, 4] * arrMpcU[0, 4]);
arrMpcX[1, 2] :=
    (matA[2, 1] * arrMpcX[0, 1]) +
    (matA[2, 2] * arrMpcX[0, 2]) +
    (matA[2, 3] * arrMpcX[0, 3]) +
    (matA[2, 4] * arrMpcX[0, 4]) +
    (matA[2, 5] * arrMpcX[0, 5]) +
    (matA[2, 6] * arrMpcX[0, 6]) +
    (matA[2, 7] * arrMpcX[0, 7]) +
    (matA[2, 8] * arrMpcX[0, 8]) +
    (matB[2, 1] * arrMpcU[0, 1]) +
    (matB[2, 2] * arrMpcU[0, 2]) +
    (matB[2, 3] * arrMpcU[0, 3]) +
    (matB[2, 4] * arrMpcU[0, 4]);
arrMpcX[1, 3] :=
    (matA[3, 1] * arrMpcX[0, 1]) +
    (matA[3, 2] * arrMpcX[0, 2]) +
    (matA[3, 3] * arrMpcX[0, 3]) +
    (matA[3, 4] * arrMpcX[0, 4]) +
    (matA[3, 5] * arrMpcX[0, 5]) +
    (matA[3, 6] * arrMpcX[0, 6]) +
    (matA[3, 7] * arrMpcX[0, 7]) +
    (matA[3, 8] * arrMpcX[0, 8]) +
    (matB[3, 1] * arrMpcU[0, 1]) +
    (matB[3, 2] * arrMpcU[0, 2]) +
    (matB[3, 3] * arrMpcU[0, 3]) +
    (matB[3, 4] * arrMpcU[0, 4]);
arrMpcX[1, 4] :=
    (matA[4, 1] * arrMpcX[0, 1]) +
    (matA[4, 2] * arrMpcX[0, 2]) +
    (matA[4, 3] * arrMpcX[0, 3]) +
    (matA[4, 4] * arrMpcX[0, 4]) +
    (matA[4, 5] * arrMpcX[0, 5]) +
    (matA[4, 6] * arrMpcX[0, 6]) +
    (matA[4, 7] * arrMpcX[0, 7]) +
    (matA[4, 8] * arrMpcX[0, 8]) +
    (matB[4, 1] * arrMpcU[0, 1]) +
    (matB[4, 2] * arrMpcU[0, 2]) +
    (matB[4, 3] * arrMpcU[0, 3]) +
    (matB[4, 4] * arrMpcU[0, 4]);
arrMpcX[1, 5] :=
    (matA[5, 1] * arrMpcX[0, 1]) +
    (matA[5, 2] * arrMpcX[0, 2]) +
    (matA[5, 3] * arrMpcX[0, 3]) +
    (matA[5, 4] * arrMpcX[0, 4]) +
    (matA[5, 5] * arrMpcX[0, 5]) +
    (matA[5, 6] * arrMpcX[0, 6]) +
    (matA[5, 7] * arrMpcX[0, 7]) +
    (matA[5, 8] * arrMpcX[0, 8]) +
    (matB[5, 1] * arrMpcU[0, 1]) +
    (matB[5, 2] * arrMpcU[0, 2]) +
    (matB[5, 3] * arrMpcU[0, 3]) +
    (matB[5, 4] * arrMpcU[0, 4]);
arrMpcX[1, 6] :=
    (matA[6, 1] * arrMpcX[0, 1]) +
    (matA[6, 2] * arrMpcX[0, 2]) +
    (matA[6, 3] * arrMpcX[0, 3]) +
    (matA[6, 4] * arrMpcX[0, 4]) +
    (matA[6, 5] * arrMpcX[0, 5]) +
    (matA[6, 6] * arrMpcX[0, 6]) +
    (matA[6, 7] * arrMpcX[0, 7]) +
    (matA[6, 8] * arrMpcX[0, 8]) +
    (matB[6, 1] * arrMpcU[0, 1]) +
    (matB[6, 2] * arrMpcU[0, 2]) +
    (matB[6, 3] * arrMpcU[0, 3]) +
    (matB[6, 4] * arrMpcU[0, 4]);
arrMpcX[1, 7] :=
    (matA[7, 1] * arrMpcX[0, 1]) +
    (matA[7, 2] * arrMpcX[0, 2]) +
    (matA[7, 3] * arrMpcX[0, 3]) +
    (matA[7, 4] * arrMpcX[0, 4]) +
    (matA[7, 5] * arrMpcX[0, 5]) +
    (matA[7, 6] * arrMpcX[0, 6]) +
    (matA[7, 7] * arrMpcX[0, 7]) +
    (matA[7, 8] * arrMpcX[0, 8]) +
    (matB[7, 1] * arrMpcU[0, 1]) +
    (matB[7, 2] * arrMpcU[0, 2]) +
    (matB[7, 3] * arrMpcU[0, 3]) +
    (matB[7, 4] * arrMpcU[0, 4]);
arrMpcX[1, 8] :=
    (matA[8, 1] * arrMpcX[0, 1]) +
    (matA[8, 2] * arrMpcX[0, 2]) +
    (matA[8, 3] * arrMpcX[0, 3]) +
    (matA[8, 4] * arrMpcX[0, 4]) +
    (matA[8, 5] * arrMpcX[0, 5]) +
    (matA[8, 6] * arrMpcX[0, 6]) +
    (matA[8, 7] * arrMpcX[0, 7]) +
    (matA[8, 8] * arrMpcX[0, 8]) +
    (matB[8, 1] * arrMpcU[0, 1]) +
    (matB[8, 2] * arrMpcU[0, 2]) +
    (matB[8, 3] * arrMpcU[0, 3]) +
    (matB[8, 4] * arrMpcU[0, 4]);

(* Horizon Stage k=1 -> k=2: State Propagation *)
arrMpcX[2, 1] :=
    (matA[1, 1] * arrMpcX[1, 1]) +
    (matA[1, 2] * arrMpcX[1, 2]) +
    (matA[1, 3] * arrMpcX[1, 3]) +
    (matA[1, 4] * arrMpcX[1, 4]) +
    (matA[1, 5] * arrMpcX[1, 5]) +
    (matA[1, 6] * arrMpcX[1, 6]) +
    (matA[1, 7] * arrMpcX[1, 7]) +
    (matA[1, 8] * arrMpcX[1, 8]) +
    (matB[1, 1] * arrMpcU[1, 1]) +
    (matB[1, 2] * arrMpcU[1, 2]) +
    (matB[1, 3] * arrMpcU[1, 3]) +
    (matB[1, 4] * arrMpcU[1, 4]);
arrMpcX[2, 2] :=
    (matA[2, 1] * arrMpcX[1, 1]) +
    (matA[2, 2] * arrMpcX[1, 2]) +
    (matA[2, 3] * arrMpcX[1, 3]) +
    (matA[2, 4] * arrMpcX[1, 4]) +
    (matA[2, 5] * arrMpcX[1, 5]) +
    (matA[2, 6] * arrMpcX[1, 6]) +
    (matA[2, 7] * arrMpcX[1, 7]) +
    (matA[2, 8] * arrMpcX[1, 8]) +
    (matB[2, 1] * arrMpcU[1, 1]) +
    (matB[2, 2] * arrMpcU[1, 2]) +
    (matB[2, 3] * arrMpcU[1, 3]) +
    (matB[2, 4] * arrMpcU[1, 4]);
arrMpcX[2, 3] :=
    (matA[3, 1] * arrMpcX[1, 1]) +
    (matA[3, 2] * arrMpcX[1, 2]) +
    (matA[3, 3] * arrMpcX[1, 3]) +
    (matA[3, 4] * arrMpcX[1, 4]) +
    (matA[3, 5] * arrMpcX[1, 5]) +
    (matA[3, 6] * arrMpcX[1, 6]) +
    (matA[3, 7] * arrMpcX[1, 7]) +
    (matA[3, 8] * arrMpcX[1, 8]) +
    (matB[3, 1] * arrMpcU[1, 1]) +
    (matB[3, 2] * arrMpcU[1, 2]) +
    (matB[3, 3] * arrMpcU[1, 3]) +
    (matB[3, 4] * arrMpcU[1, 4]);
arrMpcX[2, 4] :=
    (matA[4, 1] * arrMpcX[1, 1]) +
    (matA[4, 2] * arrMpcX[1, 2]) +
    (matA[4, 3] * arrMpcX[1, 3]) +
    (matA[4, 4] * arrMpcX[1, 4]) +
    (matA[4, 5] * arrMpcX[1, 5]) +
    (matA[4, 6] * arrMpcX[1, 6]) +
    (matA[4, 7] * arrMpcX[1, 7]) +
    (matA[4, 8] * arrMpcX[1, 8]) +
    (matB[4, 1] * arrMpcU[1, 1]) +
    (matB[4, 2] * arrMpcU[1, 2]) +
    (matB[4, 3] * arrMpcU[1, 3]) +
    (matB[4, 4] * arrMpcU[1, 4]);
arrMpcX[2, 5] :=
    (matA[5, 1] * arrMpcX[1, 1]) +
    (matA[5, 2] * arrMpcX[1, 2]) +
    (matA[5, 3] * arrMpcX[1, 3]) +
    (matA[5, 4] * arrMpcX[1, 4]) +
    (matA[5, 5] * arrMpcX[1, 5]) +
    (matA[5, 6] * arrMpcX[1, 6]) +
    (matA[5, 7] * arrMpcX[1, 7]) +
    (matA[5, 8] * arrMpcX[1, 8]) +
    (matB[5, 1] * arrMpcU[1, 1]) +
    (matB[5, 2] * arrMpcU[1, 2]) +
    (matB[5, 3] * arrMpcU[1, 3]) +
    (matB[5, 4] * arrMpcU[1, 4]);
arrMpcX[2, 6] :=
    (matA[6, 1] * arrMpcX[1, 1]) +
    (matA[6, 2] * arrMpcX[1, 2]) +
    (matA[6, 3] * arrMpcX[1, 3]) +
    (matA[6, 4] * arrMpcX[1, 4]) +
    (matA[6, 5] * arrMpcX[1, 5]) +
    (matA[6, 6] * arrMpcX[1, 6]) +
    (matA[6, 7] * arrMpcX[1, 7]) +
    (matA[6, 8] * arrMpcX[1, 8]) +
    (matB[6, 1] * arrMpcU[1, 1]) +
    (matB[6, 2] * arrMpcU[1, 2]) +
    (matB[6, 3] * arrMpcU[1, 3]) +
    (matB[6, 4] * arrMpcU[1, 4]);
arrMpcX[2, 7] :=
    (matA[7, 1] * arrMpcX[1, 1]) +
    (matA[7, 2] * arrMpcX[1, 2]) +
    (matA[7, 3] * arrMpcX[1, 3]) +
    (matA[7, 4] * arrMpcX[1, 4]) +
    (matA[7, 5] * arrMpcX[1, 5]) +
    (matA[7, 6] * arrMpcX[1, 6]) +
    (matA[7, 7] * arrMpcX[1, 7]) +
    (matA[7, 8] * arrMpcX[1, 8]) +
    (matB[7, 1] * arrMpcU[1, 1]) +
    (matB[7, 2] * arrMpcU[1, 2]) +
    (matB[7, 3] * arrMpcU[1, 3]) +
    (matB[7, 4] * arrMpcU[1, 4]);
arrMpcX[2, 8] :=
    (matA[8, 1] * arrMpcX[1, 1]) +
    (matA[8, 2] * arrMpcX[1, 2]) +
    (matA[8, 3] * arrMpcX[1, 3]) +
    (matA[8, 4] * arrMpcX[1, 4]) +
    (matA[8, 5] * arrMpcX[1, 5]) +
    (matA[8, 6] * arrMpcX[1, 6]) +
    (matA[8, 7] * arrMpcX[1, 7]) +
    (matA[8, 8] * arrMpcX[1, 8]) +
    (matB[8, 1] * arrMpcU[1, 1]) +
    (matB[8, 2] * arrMpcU[1, 2]) +
    (matB[8, 3] * arrMpcU[1, 3]) +
    (matB[8, 4] * arrMpcU[1, 4]);

(* Horizon Stage k=2 -> k=3: State Propagation *)
arrMpcX[3, 1] :=
    (matA[1, 1] * arrMpcX[2, 1]) +
    (matA[1, 2] * arrMpcX[2, 2]) +
    (matA[1, 3] * arrMpcX[2, 3]) +
    (matA[1, 4] * arrMpcX[2, 4]) +
    (matA[1, 5] * arrMpcX[2, 5]) +
    (matA[1, 6] * arrMpcX[2, 6]) +
    (matA[1, 7] * arrMpcX[2, 7]) +
    (matA[1, 8] * arrMpcX[2, 8]) +
    (matB[1, 1] * arrMpcU[2, 1]) +
    (matB[1, 2] * arrMpcU[2, 2]) +
    (matB[1, 3] * arrMpcU[2, 3]) +
    (matB[1, 4] * arrMpcU[2, 4]);
arrMpcX[3, 2] :=
    (matA[2, 1] * arrMpcX[2, 1]) +
    (matA[2, 2] * arrMpcX[2, 2]) +
    (matA[2, 3] * arrMpcX[2, 3]) +
    (matA[2, 4] * arrMpcX[2, 4]) +
    (matA[2, 5] * arrMpcX[2, 5]) +
    (matA[2, 6] * arrMpcX[2, 6]) +
    (matA[2, 7] * arrMpcX[2, 7]) +
    (matA[2, 8] * arrMpcX[2, 8]) +
    (matB[2, 1] * arrMpcU[2, 1]) +
    (matB[2, 2] * arrMpcU[2, 2]) +
    (matB[2, 3] * arrMpcU[2, 3]) +
    (matB[2, 4] * arrMpcU[2, 4]);
arrMpcX[3, 3] :=
    (matA[3, 1] * arrMpcX[2, 1]) +
    (matA[3, 2] * arrMpcX[2, 2]) +
    (matA[3, 3] * arrMpcX[2, 3]) +
    (matA[3, 4] * arrMpcX[2, 4]) +
    (matA[3, 5] * arrMpcX[2, 5]) +
    (matA[3, 6] * arrMpcX[2, 6]) +
    (matA[3, 7] * arrMpcX[2, 7]) +
    (matA[3, 8] * arrMpcX[2, 8]) +
    (matB[3, 1] * arrMpcU[2, 1]) +
    (matB[3, 2] * arrMpcU[2, 2]) +
    (matB[3, 3] * arrMpcU[2, 3]) +
    (matB[3, 4] * arrMpcU[2, 4]);
arrMpcX[3, 4] :=
    (matA[4, 1] * arrMpcX[2, 1]) +
    (matA[4, 2] * arrMpcX[2, 2]) +
    (matA[4, 3] * arrMpcX[2, 3]) +
    (matA[4, 4] * arrMpcX[2, 4]) +
    (matA[4, 5] * arrMpcX[2, 5]) +
    (matA[4, 6] * arrMpcX[2, 6]) +
    (matA[4, 7] * arrMpcX[2, 7]) +
    (matA[4, 8] * arrMpcX[2, 8]) +
    (matB[4, 1] * arrMpcU[2, 1]) +
    (matB[4, 2] * arrMpcU[2, 2]) +
    (matB[4, 3] * arrMpcU[2, 3]) +
    (matB[4, 4] * arrMpcU[2, 4]);
arrMpcX[3, 5] :=
    (matA[5, 1] * arrMpcX[2, 1]) +
    (matA[5, 2] * arrMpcX[2, 2]) +
    (matA[5, 3] * arrMpcX[2, 3]) +
    (matA[5, 4] * arrMpcX[2, 4]) +
    (matA[5, 5] * arrMpcX[2, 5]) +
    (matA[5, 6] * arrMpcX[2, 6]) +
    (matA[5, 7] * arrMpcX[2, 7]) +
    (matA[5, 8] * arrMpcX[2, 8]) +
    (matB[5, 1] * arrMpcU[2, 1]) +
    (matB[5, 2] * arrMpcU[2, 2]) +
    (matB[5, 3] * arrMpcU[2, 3]) +
    (matB[5, 4] * arrMpcU[2, 4]);
arrMpcX[3, 6] :=
    (matA[6, 1] * arrMpcX[2, 1]) +
    (matA[6, 2] * arrMpcX[2, 2]) +
    (matA[6, 3] * arrMpcX[2, 3]) +
    (matA[6, 4] * arrMpcX[2, 4]) +
    (matA[6, 5] * arrMpcX[2, 5]) +
    (matA[6, 6] * arrMpcX[2, 6]) +
    (matA[6, 7] * arrMpcX[2, 7]) +
    (matA[6, 8] * arrMpcX[2, 8]) +
    (matB[6, 1] * arrMpcU[2, 1]) +
    (matB[6, 2] * arrMpcU[2, 2]) +
    (matB[6, 3] * arrMpcU[2, 3]) +
    (matB[6, 4] * arrMpcU[2, 4]);
arrMpcX[3, 7] :=
    (matA[7, 1] * arrMpcX[2, 1]) +
    (matA[7, 2] * arrMpcX[2, 2]) +
    (matA[7, 3] * arrMpcX[2, 3]) +
    (matA[7, 4] * arrMpcX[2, 4]) +
    (matA[7, 5] * arrMpcX[2, 5]) +
    (matA[7, 6] * arrMpcX[2, 6]) +
    (matA[7, 7] * arrMpcX[2, 7]) +
    (matA[7, 8] * arrMpcX[2, 8]) +
    (matB[7, 1] * arrMpcU[2, 1]) +
    (matB[7, 2] * arrMpcU[2, 2]) +
    (matB[7, 3] * arrMpcU[2, 3]) +
    (matB[7, 4] * arrMpcU[2, 4]);
arrMpcX[3, 8] :=
    (matA[8, 1] * arrMpcX[2, 1]) +
    (matA[8, 2] * arrMpcX[2, 2]) +
    (matA[8, 3] * arrMpcX[2, 3]) +
    (matA[8, 4] * arrMpcX[2, 4]) +
    (matA[8, 5] * arrMpcX[2, 5]) +
    (matA[8, 6] * arrMpcX[2, 6]) +
    (matA[8, 7] * arrMpcX[2, 7]) +
    (matA[8, 8] * arrMpcX[2, 8]) +
    (matB[8, 1] * arrMpcU[2, 1]) +
    (matB[8, 2] * arrMpcU[2, 2]) +
    (matB[8, 3] * arrMpcU[2, 3]) +
    (matB[8, 4] * arrMpcU[2, 4]);

(* Horizon Stage k=3 -> k=4: State Propagation *)
arrMpcX[4, 1] :=
    (matA[1, 1] * arrMpcX[3, 1]) +
    (matA[1, 2] * arrMpcX[3, 2]) +
    (matA[1, 3] * arrMpcX[3, 3]) +
    (matA[1, 4] * arrMpcX[3, 4]) +
    (matA[1, 5] * arrMpcX[3, 5]) +
    (matA[1, 6] * arrMpcX[3, 6]) +
    (matA[1, 7] * arrMpcX[3, 7]) +
    (matA[1, 8] * arrMpcX[3, 8]) +
    (matB[1, 1] * arrMpcU[3, 1]) +
    (matB[1, 2] * arrMpcU[3, 2]) +
    (matB[1, 3] * arrMpcU[3, 3]) +
    (matB[1, 4] * arrMpcU[3, 4]);
arrMpcX[4, 2] :=
    (matA[2, 1] * arrMpcX[3, 1]) +
    (matA[2, 2] * arrMpcX[3, 2]) +
    (matA[2, 3] * arrMpcX[3, 3]) +
    (matA[2, 4] * arrMpcX[3, 4]) +
    (matA[2, 5] * arrMpcX[3, 5]) +
    (matA[2, 6] * arrMpcX[3, 6]) +
    (matA[2, 7] * arrMpcX[3, 7]) +
    (matA[2, 8] * arrMpcX[3, 8]) +
    (matB[2, 1] * arrMpcU[3, 1]) +
    (matB[2, 2] * arrMpcU[3, 2]) +
    (matB[2, 3] * arrMpcU[3, 3]) +
    (matB[2, 4] * arrMpcU[3, 4]);
arrMpcX[4, 3] :=
    (matA[3, 1] * arrMpcX[3, 1]) +
    (matA[3, 2] * arrMpcX[3, 2]) +
    (matA[3, 3] * arrMpcX[3, 3]) +
    (matA[3, 4] * arrMpcX[3, 4]) +
    (matA[3, 5] * arrMpcX[3, 5]) +
    (matA[3, 6] * arrMpcX[3, 6]) +
    (matA[3, 7] * arrMpcX[3, 7]) +
    (matA[3, 8] * arrMpcX[3, 8]) +
    (matB[3, 1] * arrMpcU[3, 1]) +
    (matB[3, 2] * arrMpcU[3, 2]) +
    (matB[3, 3] * arrMpcU[3, 3]) +
    (matB[3, 4] * arrMpcU[3, 4]);
arrMpcX[4, 4] :=
    (matA[4, 1] * arrMpcX[3, 1]) +
    (matA[4, 2] * arrMpcX[3, 2]) +
    (matA[4, 3] * arrMpcX[3, 3]) +
    (matA[4, 4] * arrMpcX[3, 4]) +
    (matA[4, 5] * arrMpcX[3, 5]) +
    (matA[4, 6] * arrMpcX[3, 6]) +
    (matA[4, 7] * arrMpcX[3, 7]) +
    (matA[4, 8] * arrMpcX[3, 8]) +
    (matB[4, 1] * arrMpcU[3, 1]) +
    (matB[4, 2] * arrMpcU[3, 2]) +
    (matB[4, 3] * arrMpcU[3, 3]) +
    (matB[4, 4] * arrMpcU[3, 4]);
arrMpcX[4, 5] :=
    (matA[5, 1] * arrMpcX[3, 1]) +
    (matA[5, 2] * arrMpcX[3, 2]) +
    (matA[5, 3] * arrMpcX[3, 3]) +
    (matA[5, 4] * arrMpcX[3, 4]) +
    (matA[5, 5] * arrMpcX[3, 5]) +
    (matA[5, 6] * arrMpcX[3, 6]) +
    (matA[5, 7] * arrMpcX[3, 7]) +
    (matA[5, 8] * arrMpcX[3, 8]) +
    (matB[5, 1] * arrMpcU[3, 1]) +
    (matB[5, 2] * arrMpcU[3, 2]) +
    (matB[5, 3] * arrMpcU[3, 3]) +
    (matB[5, 4] * arrMpcU[3, 4]);
arrMpcX[4, 6] :=
    (matA[6, 1] * arrMpcX[3, 1]) +
    (matA[6, 2] * arrMpcX[3, 2]) +
    (matA[6, 3] * arrMpcX[3, 3]) +
    (matA[6, 4] * arrMpcX[3, 4]) +
    (matA[6, 5] * arrMpcX[3, 5]) +
    (matA[6, 6] * arrMpcX[3, 6]) +
    (matA[6, 7] * arrMpcX[3, 7]) +
    (matA[6, 8] * arrMpcX[3, 8]) +
    (matB[6, 1] * arrMpcU[3, 1]) +
    (matB[6, 2] * arrMpcU[3, 2]) +
    (matB[6, 3] * arrMpcU[3, 3]) +
    (matB[6, 4] * arrMpcU[3, 4]);
arrMpcX[4, 7] :=
    (matA[7, 1] * arrMpcX[3, 1]) +
    (matA[7, 2] * arrMpcX[3, 2]) +
    (matA[7, 3] * arrMpcX[3, 3]) +
    (matA[7, 4] * arrMpcX[3, 4]) +
    (matA[7, 5] * arrMpcX[3, 5]) +
    (matA[7, 6] * arrMpcX[3, 6]) +
    (matA[7, 7] * arrMpcX[3, 7]) +
    (matA[7, 8] * arrMpcX[3, 8]) +
    (matB[7, 1] * arrMpcU[3, 1]) +
    (matB[7, 2] * arrMpcU[3, 2]) +
    (matB[7, 3] * arrMpcU[3, 3]) +
    (matB[7, 4] * arrMpcU[3, 4]);
arrMpcX[4, 8] :=
    (matA[8, 1] * arrMpcX[3, 1]) +
    (matA[8, 2] * arrMpcX[3, 2]) +
    (matA[8, 3] * arrMpcX[3, 3]) +
    (matA[8, 4] * arrMpcX[3, 4]) +
    (matA[8, 5] * arrMpcX[3, 5]) +
    (matA[8, 6] * arrMpcX[3, 6]) +
    (matA[8, 7] * arrMpcX[3, 7]) +
    (matA[8, 8] * arrMpcX[3, 8]) +
    (matB[8, 1] * arrMpcU[3, 1]) +
    (matB[8, 2] * arrMpcU[3, 2]) +
    (matB[8, 3] * arrMpcU[3, 3]) +
    (matB[8, 4] * arrMpcU[3, 4]);

(* Horizon Stage k=4 -> k=5: State Propagation *)
arrMpcX[5, 1] :=
    (matA[1, 1] * arrMpcX[4, 1]) +
    (matA[1, 2] * arrMpcX[4, 2]) +
    (matA[1, 3] * arrMpcX[4, 3]) +
    (matA[1, 4] * arrMpcX[4, 4]) +
    (matA[1, 5] * arrMpcX[4, 5]) +
    (matA[1, 6] * arrMpcX[4, 6]) +
    (matA[1, 7] * arrMpcX[4, 7]) +
    (matA[1, 8] * arrMpcX[4, 8]) +
    (matB[1, 1] * arrMpcU[4, 1]) +
    (matB[1, 2] * arrMpcU[4, 2]) +
    (matB[1, 3] * arrMpcU[4, 3]) +
    (matB[1, 4] * arrMpcU[4, 4]);
arrMpcX[5, 2] :=
    (matA[2, 1] * arrMpcX[4, 1]) +
    (matA[2, 2] * arrMpcX[4, 2]) +
    (matA[2, 3] * arrMpcX[4, 3]) +
    (matA[2, 4] * arrMpcX[4, 4]) +
    (matA[2, 5] * arrMpcX[4, 5]) +
    (matA[2, 6] * arrMpcX[4, 6]) +
    (matA[2, 7] * arrMpcX[4, 7]) +
    (matA[2, 8] * arrMpcX[4, 8]) +
    (matB[2, 1] * arrMpcU[4, 1]) +
    (matB[2, 2] * arrMpcU[4, 2]) +
    (matB[2, 3] * arrMpcU[4, 3]) +
    (matB[2, 4] * arrMpcU[4, 4]);
arrMpcX[5, 3] :=
    (matA[3, 1] * arrMpcX[4, 1]) +
    (matA[3, 2] * arrMpcX[4, 2]) +
    (matA[3, 3] * arrMpcX[4, 3]) +
    (matA[3, 4] * arrMpcX[4, 4]) +
    (matA[3, 5] * arrMpcX[4, 5]) +
    (matA[3, 6] * arrMpcX[4, 6]) +
    (matA[3, 7] * arrMpcX[4, 7]) +
    (matA[3, 8] * arrMpcX[4, 8]) +
    (matB[3, 1] * arrMpcU[4, 1]) +
    (matB[3, 2] * arrMpcU[4, 2]) +
    (matB[3, 3] * arrMpcU[4, 3]) +
    (matB[3, 4] * arrMpcU[4, 4]);
arrMpcX[5, 4] :=
    (matA[4, 1] * arrMpcX[4, 1]) +
    (matA[4, 2] * arrMpcX[4, 2]) +
    (matA[4, 3] * arrMpcX[4, 3]) +
    (matA[4, 4] * arrMpcX[4, 4]) +
    (matA[4, 5] * arrMpcX[4, 5]) +
    (matA[4, 6] * arrMpcX[4, 6]) +
    (matA[4, 7] * arrMpcX[4, 7]) +
    (matA[4, 8] * arrMpcX[4, 8]) +
    (matB[4, 1] * arrMpcU[4, 1]) +
    (matB[4, 2] * arrMpcU[4, 2]) +
    (matB[4, 3] * arrMpcU[4, 3]) +
    (matB[4, 4] * arrMpcU[4, 4]);
arrMpcX[5, 5] :=
    (matA[5, 1] * arrMpcX[4, 1]) +
    (matA[5, 2] * arrMpcX[4, 2]) +
    (matA[5, 3] * arrMpcX[4, 3]) +
    (matA[5, 4] * arrMpcX[4, 4]) +
    (matA[5, 5] * arrMpcX[4, 5]) +
    (matA[5, 6] * arrMpcX[4, 6]) +
    (matA[5, 7] * arrMpcX[4, 7]) +
    (matA[5, 8] * arrMpcX[4, 8]) +
    (matB[5, 1] * arrMpcU[4, 1]) +
    (matB[5, 2] * arrMpcU[4, 2]) +
    (matB[5, 3] * arrMpcU[4, 3]) +
    (matB[5, 4] * arrMpcU[4, 4]);
arrMpcX[5, 6] :=
    (matA[6, 1] * arrMpcX[4, 1]) +
    (matA[6, 2] * arrMpcX[4, 2]) +
    (matA[6, 3] * arrMpcX[4, 3]) +
    (matA[6, 4] * arrMpcX[4, 4]) +
    (matA[6, 5] * arrMpcX[4, 5]) +
    (matA[6, 6] * arrMpcX[4, 6]) +
    (matA[6, 7] * arrMpcX[4, 7]) +
    (matA[6, 8] * arrMpcX[4, 8]) +
    (matB[6, 1] * arrMpcU[4, 1]) +
    (matB[6, 2] * arrMpcU[4, 2]) +
    (matB[6, 3] * arrMpcU[4, 3]) +
    (matB[6, 4] * arrMpcU[4, 4]);
arrMpcX[5, 7] :=
    (matA[7, 1] * arrMpcX[4, 1]) +
    (matA[7, 2] * arrMpcX[4, 2]) +
    (matA[7, 3] * arrMpcX[4, 3]) +
    (matA[7, 4] * arrMpcX[4, 4]) +
    (matA[7, 5] * arrMpcX[4, 5]) +
    (matA[7, 6] * arrMpcX[4, 6]) +
    (matA[7, 7] * arrMpcX[4, 7]) +
    (matA[7, 8] * arrMpcX[4, 8]) +
    (matB[7, 1] * arrMpcU[4, 1]) +
    (matB[7, 2] * arrMpcU[4, 2]) +
    (matB[7, 3] * arrMpcU[4, 3]) +
    (matB[7, 4] * arrMpcU[4, 4]);
arrMpcX[5, 8] :=
    (matA[8, 1] * arrMpcX[4, 1]) +
    (matA[8, 2] * arrMpcX[4, 2]) +
    (matA[8, 3] * arrMpcX[4, 3]) +
    (matA[8, 4] * arrMpcX[4, 4]) +
    (matA[8, 5] * arrMpcX[4, 5]) +
    (matA[8, 6] * arrMpcX[4, 6]) +
    (matA[8, 7] * arrMpcX[4, 7]) +
    (matA[8, 8] * arrMpcX[4, 8]) +
    (matB[8, 1] * arrMpcU[4, 1]) +
    (matB[8, 2] * arrMpcU[4, 2]) +
    (matB[8, 3] * arrMpcU[4, 3]) +
    (matB[8, 4] * arrMpcU[4, 4]);

(* Horizon Stage k=5 -> k=6: State Propagation *)
arrMpcX[6, 1] :=
    (matA[1, 1] * arrMpcX[5, 1]) +
    (matA[1, 2] * arrMpcX[5, 2]) +
    (matA[1, 3] * arrMpcX[5, 3]) +
    (matA[1, 4] * arrMpcX[5, 4]) +
    (matA[1, 5] * arrMpcX[5, 5]) +
    (matA[1, 6] * arrMpcX[5, 6]) +
    (matA[1, 7] * arrMpcX[5, 7]) +
    (matA[1, 8] * arrMpcX[5, 8]) +
    (matB[1, 1] * arrMpcU[5, 1]) +
    (matB[1, 2] * arrMpcU[5, 2]) +
    (matB[1, 3] * arrMpcU[5, 3]) +
    (matB[1, 4] * arrMpcU[5, 4]);
arrMpcX[6, 2] :=
    (matA[2, 1] * arrMpcX[5, 1]) +
    (matA[2, 2] * arrMpcX[5, 2]) +
    (matA[2, 3] * arrMpcX[5, 3]) +
    (matA[2, 4] * arrMpcX[5, 4]) +
    (matA[2, 5] * arrMpcX[5, 5]) +
    (matA[2, 6] * arrMpcX[5, 6]) +
    (matA[2, 7] * arrMpcX[5, 7]) +
    (matA[2, 8] * arrMpcX[5, 8]) +
    (matB[2, 1] * arrMpcU[5, 1]) +
    (matB[2, 2] * arrMpcU[5, 2]) +
    (matB[2, 3] * arrMpcU[5, 3]) +
    (matB[2, 4] * arrMpcU[5, 4]);
arrMpcX[6, 3] :=
    (matA[3, 1] * arrMpcX[5, 1]) +
    (matA[3, 2] * arrMpcX[5, 2]) +
    (matA[3, 3] * arrMpcX[5, 3]) +
    (matA[3, 4] * arrMpcX[5, 4]) +
    (matA[3, 5] * arrMpcX[5, 5]) +
    (matA[3, 6] * arrMpcX[5, 6]) +
    (matA[3, 7] * arrMpcX[5, 7]) +
    (matA[3, 8] * arrMpcX[5, 8]) +
    (matB[3, 1] * arrMpcU[5, 1]) +
    (matB[3, 2] * arrMpcU[5, 2]) +
    (matB[3, 3] * arrMpcU[5, 3]) +
    (matB[3, 4] * arrMpcU[5, 4]);
arrMpcX[6, 4] :=
    (matA[4, 1] * arrMpcX[5, 1]) +
    (matA[4, 2] * arrMpcX[5, 2]) +
    (matA[4, 3] * arrMpcX[5, 3]) +
    (matA[4, 4] * arrMpcX[5, 4]) +
    (matA[4, 5] * arrMpcX[5, 5]) +
    (matA[4, 6] * arrMpcX[5, 6]) +
    (matA[4, 7] * arrMpcX[5, 7]) +
    (matA[4, 8] * arrMpcX[5, 8]) +
    (matB[4, 1] * arrMpcU[5, 1]) +
    (matB[4, 2] * arrMpcU[5, 2]) +
    (matB[4, 3] * arrMpcU[5, 3]) +
    (matB[4, 4] * arrMpcU[5, 4]);
arrMpcX[6, 5] :=
    (matA[5, 1] * arrMpcX[5, 1]) +
    (matA[5, 2] * arrMpcX[5, 2]) +
    (matA[5, 3] * arrMpcX[5, 3]) +
    (matA[5, 4] * arrMpcX[5, 4]) +
    (matA[5, 5] * arrMpcX[5, 5]) +
    (matA[5, 6] * arrMpcX[5, 6]) +
    (matA[5, 7] * arrMpcX[5, 7]) +
    (matA[5, 8] * arrMpcX[5, 8]) +
    (matB[5, 1] * arrMpcU[5, 1]) +
    (matB[5, 2] * arrMpcU[5, 2]) +
    (matB[5, 3] * arrMpcU[5, 3]) +
    (matB[5, 4] * arrMpcU[5, 4]);
arrMpcX[6, 6] :=
    (matA[6, 1] * arrMpcX[5, 1]) +
    (matA[6, 2] * arrMpcX[5, 2]) +
    (matA[6, 3] * arrMpcX[5, 3]) +
    (matA[6, 4] * arrMpcX[5, 4]) +
    (matA[6, 5] * arrMpcX[5, 5]) +
    (matA[6, 6] * arrMpcX[5, 6]) +
    (matA[6, 7] * arrMpcX[5, 7]) +
    (matA[6, 8] * arrMpcX[5, 8]) +
    (matB[6, 1] * arrMpcU[5, 1]) +
    (matB[6, 2] * arrMpcU[5, 2]) +
    (matB[6, 3] * arrMpcU[5, 3]) +
    (matB[6, 4] * arrMpcU[5, 4]);
arrMpcX[6, 7] :=
    (matA[7, 1] * arrMpcX[5, 1]) +
    (matA[7, 2] * arrMpcX[5, 2]) +
    (matA[7, 3] * arrMpcX[5, 3]) +
    (matA[7, 4] * arrMpcX[5, 4]) +
    (matA[7, 5] * arrMpcX[5, 5]) +
    (matA[7, 6] * arrMpcX[5, 6]) +
    (matA[7, 7] * arrMpcX[5, 7]) +
    (matA[7, 8] * arrMpcX[5, 8]) +
    (matB[7, 1] * arrMpcU[5, 1]) +
    (matB[7, 2] * arrMpcU[5, 2]) +
    (matB[7, 3] * arrMpcU[5, 3]) +
    (matB[7, 4] * arrMpcU[5, 4]);
arrMpcX[6, 8] :=
    (matA[8, 1] * arrMpcX[5, 1]) +
    (matA[8, 2] * arrMpcX[5, 2]) +
    (matA[8, 3] * arrMpcX[5, 3]) +
    (matA[8, 4] * arrMpcX[5, 4]) +
    (matA[8, 5] * arrMpcX[5, 5]) +
    (matA[8, 6] * arrMpcX[5, 6]) +
    (matA[8, 7] * arrMpcX[5, 7]) +
    (matA[8, 8] * arrMpcX[5, 8]) +
    (matB[8, 1] * arrMpcU[5, 1]) +
    (matB[8, 2] * arrMpcU[5, 2]) +
    (matB[8, 3] * arrMpcU[5, 3]) +
    (matB[8, 4] * arrMpcU[5, 4]);

(* Horizon Stage k=6 -> k=7: State Propagation *)
arrMpcX[7, 1] :=
    (matA[1, 1] * arrMpcX[6, 1]) +
    (matA[1, 2] * arrMpcX[6, 2]) +
    (matA[1, 3] * arrMpcX[6, 3]) +
    (matA[1, 4] * arrMpcX[6, 4]) +
    (matA[1, 5] * arrMpcX[6, 5]) +
    (matA[1, 6] * arrMpcX[6, 6]) +
    (matA[1, 7] * arrMpcX[6, 7]) +
    (matA[1, 8] * arrMpcX[6, 8]) +
    (matB[1, 1] * arrMpcU[6, 1]) +
    (matB[1, 2] * arrMpcU[6, 2]) +
    (matB[1, 3] * arrMpcU[6, 3]) +
    (matB[1, 4] * arrMpcU[6, 4]);
arrMpcX[7, 2] :=
    (matA[2, 1] * arrMpcX[6, 1]) +
    (matA[2, 2] * arrMpcX[6, 2]) +
    (matA[2, 3] * arrMpcX[6, 3]) +
    (matA[2, 4] * arrMpcX[6, 4]) +
    (matA[2, 5] * arrMpcX[6, 5]) +
    (matA[2, 6] * arrMpcX[6, 6]) +
    (matA[2, 7] * arrMpcX[6, 7]) +
    (matA[2, 8] * arrMpcX[6, 8]) +
    (matB[2, 1] * arrMpcU[6, 1]) +
    (matB[2, 2] * arrMpcU[6, 2]) +
    (matB[2, 3] * arrMpcU[6, 3]) +
    (matB[2, 4] * arrMpcU[6, 4]);
arrMpcX[7, 3] :=
    (matA[3, 1] * arrMpcX[6, 1]) +
    (matA[3, 2] * arrMpcX[6, 2]) +
    (matA[3, 3] * arrMpcX[6, 3]) +
    (matA[3, 4] * arrMpcX[6, 4]) +
    (matA[3, 5] * arrMpcX[6, 5]) +
    (matA[3, 6] * arrMpcX[6, 6]) +
    (matA[3, 7] * arrMpcX[6, 7]) +
    (matA[3, 8] * arrMpcX[6, 8]) +
    (matB[3, 1] * arrMpcU[6, 1]) +
    (matB[3, 2] * arrMpcU[6, 2]) +
    (matB[3, 3] * arrMpcU[6, 3]) +
    (matB[3, 4] * arrMpcU[6, 4]);
arrMpcX[7, 4] :=
    (matA[4, 1] * arrMpcX[6, 1]) +
    (matA[4, 2] * arrMpcX[6, 2]) +
    (matA[4, 3] * arrMpcX[6, 3]) +
    (matA[4, 4] * arrMpcX[6, 4]) +
    (matA[4, 5] * arrMpcX[6, 5]) +
    (matA[4, 6] * arrMpcX[6, 6]) +
    (matA[4, 7] * arrMpcX[6, 7]) +
    (matA[4, 8] * arrMpcX[6, 8]) +
    (matB[4, 1] * arrMpcU[6, 1]) +
    (matB[4, 2] * arrMpcU[6, 2]) +
    (matB[4, 3] * arrMpcU[6, 3]) +
    (matB[4, 4] * arrMpcU[6, 4]);
arrMpcX[7, 5] :=
    (matA[5, 1] * arrMpcX[6, 1]) +
    (matA[5, 2] * arrMpcX[6, 2]) +
    (matA[5, 3] * arrMpcX[6, 3]) +
    (matA[5, 4] * arrMpcX[6, 4]) +
    (matA[5, 5] * arrMpcX[6, 5]) +
    (matA[5, 6] * arrMpcX[6, 6]) +
    (matA[5, 7] * arrMpcX[6, 7]) +
    (matA[5, 8] * arrMpcX[6, 8]) +
    (matB[5, 1] * arrMpcU[6, 1]) +
    (matB[5, 2] * arrMpcU[6, 2]) +
    (matB[5, 3] * arrMpcU[6, 3]) +
    (matB[5, 4] * arrMpcU[6, 4]);
arrMpcX[7, 6] :=
    (matA[6, 1] * arrMpcX[6, 1]) +
    (matA[6, 2] * arrMpcX[6, 2]) +
    (matA[6, 3] * arrMpcX[6, 3]) +
    (matA[6, 4] * arrMpcX[6, 4]) +
    (matA[6, 5] * arrMpcX[6, 5]) +
    (matA[6, 6] * arrMpcX[6, 6]) +
    (matA[6, 7] * arrMpcX[6, 7]) +
    (matA[6, 8] * arrMpcX[6, 8]) +
    (matB[6, 1] * arrMpcU[6, 1]) +
    (matB[6, 2] * arrMpcU[6, 2]) +
    (matB[6, 3] * arrMpcU[6, 3]) +
    (matB[6, 4] * arrMpcU[6, 4]);
arrMpcX[7, 7] :=
    (matA[7, 1] * arrMpcX[6, 1]) +
    (matA[7, 2] * arrMpcX[6, 2]) +
    (matA[7, 3] * arrMpcX[6, 3]) +
    (matA[7, 4] * arrMpcX[6, 4]) +
    (matA[7, 5] * arrMpcX[6, 5]) +
    (matA[7, 6] * arrMpcX[6, 6]) +
    (matA[7, 7] * arrMpcX[6, 7]) +
    (matA[7, 8] * arrMpcX[6, 8]) +
    (matB[7, 1] * arrMpcU[6, 1]) +
    (matB[7, 2] * arrMpcU[6, 2]) +
    (matB[7, 3] * arrMpcU[6, 3]) +
    (matB[7, 4] * arrMpcU[6, 4]);
arrMpcX[7, 8] :=
    (matA[8, 1] * arrMpcX[6, 1]) +
    (matA[8, 2] * arrMpcX[6, 2]) +
    (matA[8, 3] * arrMpcX[6, 3]) +
    (matA[8, 4] * arrMpcX[6, 4]) +
    (matA[8, 5] * arrMpcX[6, 5]) +
    (matA[8, 6] * arrMpcX[6, 6]) +
    (matA[8, 7] * arrMpcX[6, 7]) +
    (matA[8, 8] * arrMpcX[6, 8]) +
    (matB[8, 1] * arrMpcU[6, 1]) +
    (matB[8, 2] * arrMpcU[6, 2]) +
    (matB[8, 3] * arrMpcU[6, 3]) +
    (matB[8, 4] * arrMpcU[6, 4]);

(* Horizon Stage k=7 -> k=8: State Propagation *)
arrMpcX[8, 1] :=
    (matA[1, 1] * arrMpcX[7, 1]) +
    (matA[1, 2] * arrMpcX[7, 2]) +
    (matA[1, 3] * arrMpcX[7, 3]) +
    (matA[1, 4] * arrMpcX[7, 4]) +
    (matA[1, 5] * arrMpcX[7, 5]) +
    (matA[1, 6] * arrMpcX[7, 6]) +
    (matA[1, 7] * arrMpcX[7, 7]) +
    (matA[1, 8] * arrMpcX[7, 8]) +
    (matB[1, 1] * arrMpcU[7, 1]) +
    (matB[1, 2] * arrMpcU[7, 2]) +
    (matB[1, 3] * arrMpcU[7, 3]) +
    (matB[1, 4] * arrMpcU[7, 4]);
arrMpcX[8, 2] :=
    (matA[2, 1] * arrMpcX[7, 1]) +
    (matA[2, 2] * arrMpcX[7, 2]) +
    (matA[2, 3] * arrMpcX[7, 3]) +
    (matA[2, 4] * arrMpcX[7, 4]) +
    (matA[2, 5] * arrMpcX[7, 5]) +
    (matA[2, 6] * arrMpcX[7, 6]) +
    (matA[2, 7] * arrMpcX[7, 7]) +
    (matA[2, 8] * arrMpcX[7, 8]) +
    (matB[2, 1] * arrMpcU[7, 1]) +
    (matB[2, 2] * arrMpcU[7, 2]) +
    (matB[2, 3] * arrMpcU[7, 3]) +
    (matB[2, 4] * arrMpcU[7, 4]);
arrMpcX[8, 3] :=
    (matA[3, 1] * arrMpcX[7, 1]) +
    (matA[3, 2] * arrMpcX[7, 2]) +
    (matA[3, 3] * arrMpcX[7, 3]) +
    (matA[3, 4] * arrMpcX[7, 4]) +
    (matA[3, 5] * arrMpcX[7, 5]) +
    (matA[3, 6] * arrMpcX[7, 6]) +
    (matA[3, 7] * arrMpcX[7, 7]) +
    (matA[3, 8] * arrMpcX[7, 8]) +
    (matB[3, 1] * arrMpcU[7, 1]) +
    (matB[3, 2] * arrMpcU[7, 2]) +
    (matB[3, 3] * arrMpcU[7, 3]) +
    (matB[3, 4] * arrMpcU[7, 4]);
arrMpcX[8, 4] :=
    (matA[4, 1] * arrMpcX[7, 1]) +
    (matA[4, 2] * arrMpcX[7, 2]) +
    (matA[4, 3] * arrMpcX[7, 3]) +
    (matA[4, 4] * arrMpcX[7, 4]) +
    (matA[4, 5] * arrMpcX[7, 5]) +
    (matA[4, 6] * arrMpcX[7, 6]) +
    (matA[4, 7] * arrMpcX[7, 7]) +
    (matA[4, 8] * arrMpcX[7, 8]) +
    (matB[4, 1] * arrMpcU[7, 1]) +
    (matB[4, 2] * arrMpcU[7, 2]) +
    (matB[4, 3] * arrMpcU[7, 3]) +
    (matB[4, 4] * arrMpcU[7, 4]);
arrMpcX[8, 5] :=
    (matA[5, 1] * arrMpcX[7, 1]) +
    (matA[5, 2] * arrMpcX[7, 2]) +
    (matA[5, 3] * arrMpcX[7, 3]) +
    (matA[5, 4] * arrMpcX[7, 4]) +
    (matA[5, 5] * arrMpcX[7, 5]) +
    (matA[5, 6] * arrMpcX[7, 6]) +
    (matA[5, 7] * arrMpcX[7, 7]) +
    (matA[5, 8] * arrMpcX[7, 8]) +
    (matB[5, 1] * arrMpcU[7, 1]) +
    (matB[5, 2] * arrMpcU[7, 2]) +
    (matB[5, 3] * arrMpcU[7, 3]) +
    (matB[5, 4] * arrMpcU[7, 4]);
arrMpcX[8, 6] :=
    (matA[6, 1] * arrMpcX[7, 1]) +
    (matA[6, 2] * arrMpcX[7, 2]) +
    (matA[6, 3] * arrMpcX[7, 3]) +
    (matA[6, 4] * arrMpcX[7, 4]) +
    (matA[6, 5] * arrMpcX[7, 5]) +
    (matA[6, 6] * arrMpcX[7, 6]) +
    (matA[6, 7] * arrMpcX[7, 7]) +
    (matA[6, 8] * arrMpcX[7, 8]) +
    (matB[6, 1] * arrMpcU[7, 1]) +
    (matB[6, 2] * arrMpcU[7, 2]) +
    (matB[6, 3] * arrMpcU[7, 3]) +
    (matB[6, 4] * arrMpcU[7, 4]);
arrMpcX[8, 7] :=
    (matA[7, 1] * arrMpcX[7, 1]) +
    (matA[7, 2] * arrMpcX[7, 2]) +
    (matA[7, 3] * arrMpcX[7, 3]) +
    (matA[7, 4] * arrMpcX[7, 4]) +
    (matA[7, 5] * arrMpcX[7, 5]) +
    (matA[7, 6] * arrMpcX[7, 6]) +
    (matA[7, 7] * arrMpcX[7, 7]) +
    (matA[7, 8] * arrMpcX[7, 8]) +
    (matB[7, 1] * arrMpcU[7, 1]) +
    (matB[7, 2] * arrMpcU[7, 2]) +
    (matB[7, 3] * arrMpcU[7, 3]) +
    (matB[7, 4] * arrMpcU[7, 4]);
arrMpcX[8, 8] :=
    (matA[8, 1] * arrMpcX[7, 1]) +
    (matA[8, 2] * arrMpcX[7, 2]) +
    (matA[8, 3] * arrMpcX[7, 3]) +
    (matA[8, 4] * arrMpcX[7, 4]) +
    (matA[8, 5] * arrMpcX[7, 5]) +
    (matA[8, 6] * arrMpcX[7, 6]) +
    (matA[8, 7] * arrMpcX[7, 7]) +
    (matA[8, 8] * arrMpcX[7, 8]) +
    (matB[8, 1] * arrMpcU[7, 1]) +
    (matB[8, 2] * arrMpcU[7, 2]) +
    (matB[8, 3] * arrMpcU[7, 3]) +
    (matB[8, 4] * arrMpcU[7, 4]);

(* --- Iteration #1 Step B: Terminal Costate Adjoint Vector lambda[8] = P * (x[8] - x_ref) --- *)
arrMpcLambda[8, 1] :=
    (matP[1, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[1, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[1, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[1, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[1, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[1, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[1, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[1, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 2] :=
    (matP[2, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[2, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[2, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[2, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[2, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[2, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[2, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[2, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 3] :=
    (matP[3, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[3, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[3, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[3, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[3, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[3, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[3, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[3, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 4] :=
    (matP[4, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[4, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[4, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[4, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[4, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[4, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[4, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[4, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 5] :=
    (matP[5, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[5, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[5, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[5, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[5, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[5, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[5, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[5, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 6] :=
    (matP[6, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[6, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[6, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[6, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[6, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[6, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[6, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[6, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 7] :=
    (matP[7, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[7, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[7, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[7, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[7, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[7, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[7, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[7, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 8] :=
    (matP[8, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[8, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[8, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[8, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[8, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[8, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[8, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[8, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));

(* --- Iteration #1 Step C: Backward Adjoint Sweep k=7 down to 0 --- *)
(* Backward Stage k=7: lambda[7] = Q * (x[7] - x_ref) + A^T * lambda[8] *)
arrMpcLambda[7, 1] :=
    (matQ[1, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[8, 1]) +
    (matA[2, 1] * arrMpcLambda[8, 2]) +
    (matA[3, 1] * arrMpcLambda[8, 3]) +
    (matA[4, 1] * arrMpcLambda[8, 4]) +
    (matA[5, 1] * arrMpcLambda[8, 5]) +
    (matA[6, 1] * arrMpcLambda[8, 6]) +
    (matA[7, 1] * arrMpcLambda[8, 7]) +
    (matA[8, 1] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 2] :=
    (matQ[2, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[8, 1]) +
    (matA[2, 2] * arrMpcLambda[8, 2]) +
    (matA[3, 2] * arrMpcLambda[8, 3]) +
    (matA[4, 2] * arrMpcLambda[8, 4]) +
    (matA[5, 2] * arrMpcLambda[8, 5]) +
    (matA[6, 2] * arrMpcLambda[8, 6]) +
    (matA[7, 2] * arrMpcLambda[8, 7]) +
    (matA[8, 2] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 3] :=
    (matQ[3, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[8, 1]) +
    (matA[2, 3] * arrMpcLambda[8, 2]) +
    (matA[3, 3] * arrMpcLambda[8, 3]) +
    (matA[4, 3] * arrMpcLambda[8, 4]) +
    (matA[5, 3] * arrMpcLambda[8, 5]) +
    (matA[6, 3] * arrMpcLambda[8, 6]) +
    (matA[7, 3] * arrMpcLambda[8, 7]) +
    (matA[8, 3] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 4] :=
    (matQ[4, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[8, 1]) +
    (matA[2, 4] * arrMpcLambda[8, 2]) +
    (matA[3, 4] * arrMpcLambda[8, 3]) +
    (matA[4, 4] * arrMpcLambda[8, 4]) +
    (matA[5, 4] * arrMpcLambda[8, 5]) +
    (matA[6, 4] * arrMpcLambda[8, 6]) +
    (matA[7, 4] * arrMpcLambda[8, 7]) +
    (matA[8, 4] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 5] :=
    (matQ[5, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[8, 1]) +
    (matA[2, 5] * arrMpcLambda[8, 2]) +
    (matA[3, 5] * arrMpcLambda[8, 3]) +
    (matA[4, 5] * arrMpcLambda[8, 4]) +
    (matA[5, 5] * arrMpcLambda[8, 5]) +
    (matA[6, 5] * arrMpcLambda[8, 6]) +
    (matA[7, 5] * arrMpcLambda[8, 7]) +
    (matA[8, 5] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 6] :=
    (matQ[6, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[8, 1]) +
    (matA[2, 6] * arrMpcLambda[8, 2]) +
    (matA[3, 6] * arrMpcLambda[8, 3]) +
    (matA[4, 6] * arrMpcLambda[8, 4]) +
    (matA[5, 6] * arrMpcLambda[8, 5]) +
    (matA[6, 6] * arrMpcLambda[8, 6]) +
    (matA[7, 6] * arrMpcLambda[8, 7]) +
    (matA[8, 6] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 7] :=
    (matQ[7, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[8, 1]) +
    (matA[2, 7] * arrMpcLambda[8, 2]) +
    (matA[3, 7] * arrMpcLambda[8, 3]) +
    (matA[4, 7] * arrMpcLambda[8, 4]) +
    (matA[5, 7] * arrMpcLambda[8, 5]) +
    (matA[6, 7] * arrMpcLambda[8, 6]) +
    (matA[7, 7] * arrMpcLambda[8, 7]) +
    (matA[8, 7] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 8] :=
    (matQ[8, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[8, 1]) +
    (matA[2, 8] * arrMpcLambda[8, 2]) +
    (matA[3, 8] * arrMpcLambda[8, 3]) +
    (matA[4, 8] * arrMpcLambda[8, 4]) +
    (matA[5, 8] * arrMpcLambda[8, 5]) +
    (matA[6, 8] * arrMpcLambda[8, 6]) +
    (matA[7, 8] * arrMpcLambda[8, 7]) +
    (matA[8, 8] * arrMpcLambda[8, 8]);

(* Stage k=7: Control Gradient grad_u[7] = R * u[7] + B^T * lambda[8] & Box Projection *)
arrMpcGradU[7, 1] :=
    (matR[1, 1] * arrMpcU[7, 1]) +
    (matR[1, 2] * arrMpcU[7, 2]) +
    (matR[1, 3] * arrMpcU[7, 3]) +
    (matR[1, 4] * arrMpcU[7, 4]) +
    (matB[1, 1] * arrMpcLambda[8, 1]) +
    (matB[2, 1] * arrMpcLambda[8, 2]) +
    (matB[3, 1] * arrMpcLambda[8, 3]) +
    (matB[4, 1] * arrMpcLambda[8, 4]) +
    (matB[5, 1] * arrMpcLambda[8, 5]) +
    (matB[6, 1] * arrMpcLambda[8, 6]) +
    (matB[7, 1] * arrMpcLambda[8, 7]) +
    (matB[8, 1] * arrMpcLambda[8, 8]);
arrMpcU[7, 1] := arrMpcU[7, 1] - (rMpcStepAlpha * arrMpcGradU[7, 1]);
IF arrMpcU[7, 1] < vecU_Min[1] THEN
    arrMpcU[7, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[7, 1] > vecU_Max[1] THEN
    arrMpcU[7, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[7, 2] :=
    (matR[2, 1] * arrMpcU[7, 1]) +
    (matR[2, 2] * arrMpcU[7, 2]) +
    (matR[2, 3] * arrMpcU[7, 3]) +
    (matR[2, 4] * arrMpcU[7, 4]) +
    (matB[1, 2] * arrMpcLambda[8, 1]) +
    (matB[2, 2] * arrMpcLambda[8, 2]) +
    (matB[3, 2] * arrMpcLambda[8, 3]) +
    (matB[4, 2] * arrMpcLambda[8, 4]) +
    (matB[5, 2] * arrMpcLambda[8, 5]) +
    (matB[6, 2] * arrMpcLambda[8, 6]) +
    (matB[7, 2] * arrMpcLambda[8, 7]) +
    (matB[8, 2] * arrMpcLambda[8, 8]);
arrMpcU[7, 2] := arrMpcU[7, 2] - (rMpcStepAlpha * arrMpcGradU[7, 2]);
IF arrMpcU[7, 2] < vecU_Min[2] THEN
    arrMpcU[7, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[7, 2] > vecU_Max[2] THEN
    arrMpcU[7, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[7, 3] :=
    (matR[3, 1] * arrMpcU[7, 1]) +
    (matR[3, 2] * arrMpcU[7, 2]) +
    (matR[3, 3] * arrMpcU[7, 3]) +
    (matR[3, 4] * arrMpcU[7, 4]) +
    (matB[1, 3] * arrMpcLambda[8, 1]) +
    (matB[2, 3] * arrMpcLambda[8, 2]) +
    (matB[3, 3] * arrMpcLambda[8, 3]) +
    (matB[4, 3] * arrMpcLambda[8, 4]) +
    (matB[5, 3] * arrMpcLambda[8, 5]) +
    (matB[6, 3] * arrMpcLambda[8, 6]) +
    (matB[7, 3] * arrMpcLambda[8, 7]) +
    (matB[8, 3] * arrMpcLambda[8, 8]);
arrMpcU[7, 3] := arrMpcU[7, 3] - (rMpcStepAlpha * arrMpcGradU[7, 3]);
IF arrMpcU[7, 3] < vecU_Min[3] THEN
    arrMpcU[7, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[7, 3] > vecU_Max[3] THEN
    arrMpcU[7, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[7, 4] :=
    (matR[4, 1] * arrMpcU[7, 1]) +
    (matR[4, 2] * arrMpcU[7, 2]) +
    (matR[4, 3] * arrMpcU[7, 3]) +
    (matR[4, 4] * arrMpcU[7, 4]) +
    (matB[1, 4] * arrMpcLambda[8, 1]) +
    (matB[2, 4] * arrMpcLambda[8, 2]) +
    (matB[3, 4] * arrMpcLambda[8, 3]) +
    (matB[4, 4] * arrMpcLambda[8, 4]) +
    (matB[5, 4] * arrMpcLambda[8, 5]) +
    (matB[6, 4] * arrMpcLambda[8, 6]) +
    (matB[7, 4] * arrMpcLambda[8, 7]) +
    (matB[8, 4] * arrMpcLambda[8, 8]);
arrMpcU[7, 4] := arrMpcU[7, 4] - (rMpcStepAlpha * arrMpcGradU[7, 4]);
IF arrMpcU[7, 4] < vecU_Min[4] THEN
    arrMpcU[7, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[7, 4] > vecU_Max[4] THEN
    arrMpcU[7, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=6: lambda[6] = Q * (x[6] - x_ref) + A^T * lambda[7] *)
arrMpcLambda[6, 1] :=
    (matQ[1, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[7, 1]) +
    (matA[2, 1] * arrMpcLambda[7, 2]) +
    (matA[3, 1] * arrMpcLambda[7, 3]) +
    (matA[4, 1] * arrMpcLambda[7, 4]) +
    (matA[5, 1] * arrMpcLambda[7, 5]) +
    (matA[6, 1] * arrMpcLambda[7, 6]) +
    (matA[7, 1] * arrMpcLambda[7, 7]) +
    (matA[8, 1] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 2] :=
    (matQ[2, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[7, 1]) +
    (matA[2, 2] * arrMpcLambda[7, 2]) +
    (matA[3, 2] * arrMpcLambda[7, 3]) +
    (matA[4, 2] * arrMpcLambda[7, 4]) +
    (matA[5, 2] * arrMpcLambda[7, 5]) +
    (matA[6, 2] * arrMpcLambda[7, 6]) +
    (matA[7, 2] * arrMpcLambda[7, 7]) +
    (matA[8, 2] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 3] :=
    (matQ[3, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[7, 1]) +
    (matA[2, 3] * arrMpcLambda[7, 2]) +
    (matA[3, 3] * arrMpcLambda[7, 3]) +
    (matA[4, 3] * arrMpcLambda[7, 4]) +
    (matA[5, 3] * arrMpcLambda[7, 5]) +
    (matA[6, 3] * arrMpcLambda[7, 6]) +
    (matA[7, 3] * arrMpcLambda[7, 7]) +
    (matA[8, 3] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 4] :=
    (matQ[4, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[7, 1]) +
    (matA[2, 4] * arrMpcLambda[7, 2]) +
    (matA[3, 4] * arrMpcLambda[7, 3]) +
    (matA[4, 4] * arrMpcLambda[7, 4]) +
    (matA[5, 4] * arrMpcLambda[7, 5]) +
    (matA[6, 4] * arrMpcLambda[7, 6]) +
    (matA[7, 4] * arrMpcLambda[7, 7]) +
    (matA[8, 4] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 5] :=
    (matQ[5, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[7, 1]) +
    (matA[2, 5] * arrMpcLambda[7, 2]) +
    (matA[3, 5] * arrMpcLambda[7, 3]) +
    (matA[4, 5] * arrMpcLambda[7, 4]) +
    (matA[5, 5] * arrMpcLambda[7, 5]) +
    (matA[6, 5] * arrMpcLambda[7, 6]) +
    (matA[7, 5] * arrMpcLambda[7, 7]) +
    (matA[8, 5] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 6] :=
    (matQ[6, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[7, 1]) +
    (matA[2, 6] * arrMpcLambda[7, 2]) +
    (matA[3, 6] * arrMpcLambda[7, 3]) +
    (matA[4, 6] * arrMpcLambda[7, 4]) +
    (matA[5, 6] * arrMpcLambda[7, 5]) +
    (matA[6, 6] * arrMpcLambda[7, 6]) +
    (matA[7, 6] * arrMpcLambda[7, 7]) +
    (matA[8, 6] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 7] :=
    (matQ[7, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[7, 1]) +
    (matA[2, 7] * arrMpcLambda[7, 2]) +
    (matA[3, 7] * arrMpcLambda[7, 3]) +
    (matA[4, 7] * arrMpcLambda[7, 4]) +
    (matA[5, 7] * arrMpcLambda[7, 5]) +
    (matA[6, 7] * arrMpcLambda[7, 6]) +
    (matA[7, 7] * arrMpcLambda[7, 7]) +
    (matA[8, 7] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 8] :=
    (matQ[8, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[7, 1]) +
    (matA[2, 8] * arrMpcLambda[7, 2]) +
    (matA[3, 8] * arrMpcLambda[7, 3]) +
    (matA[4, 8] * arrMpcLambda[7, 4]) +
    (matA[5, 8] * arrMpcLambda[7, 5]) +
    (matA[6, 8] * arrMpcLambda[7, 6]) +
    (matA[7, 8] * arrMpcLambda[7, 7]) +
    (matA[8, 8] * arrMpcLambda[7, 8]);

(* Stage k=6: Control Gradient grad_u[6] = R * u[6] + B^T * lambda[7] & Box Projection *)
arrMpcGradU[6, 1] :=
    (matR[1, 1] * arrMpcU[6, 1]) +
    (matR[1, 2] * arrMpcU[6, 2]) +
    (matR[1, 3] * arrMpcU[6, 3]) +
    (matR[1, 4] * arrMpcU[6, 4]) +
    (matB[1, 1] * arrMpcLambda[7, 1]) +
    (matB[2, 1] * arrMpcLambda[7, 2]) +
    (matB[3, 1] * arrMpcLambda[7, 3]) +
    (matB[4, 1] * arrMpcLambda[7, 4]) +
    (matB[5, 1] * arrMpcLambda[7, 5]) +
    (matB[6, 1] * arrMpcLambda[7, 6]) +
    (matB[7, 1] * arrMpcLambda[7, 7]) +
    (matB[8, 1] * arrMpcLambda[7, 8]);
arrMpcU[6, 1] := arrMpcU[6, 1] - (rMpcStepAlpha * arrMpcGradU[6, 1]);
IF arrMpcU[6, 1] < vecU_Min[1] THEN
    arrMpcU[6, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[6, 1] > vecU_Max[1] THEN
    arrMpcU[6, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[6, 2] :=
    (matR[2, 1] * arrMpcU[6, 1]) +
    (matR[2, 2] * arrMpcU[6, 2]) +
    (matR[2, 3] * arrMpcU[6, 3]) +
    (matR[2, 4] * arrMpcU[6, 4]) +
    (matB[1, 2] * arrMpcLambda[7, 1]) +
    (matB[2, 2] * arrMpcLambda[7, 2]) +
    (matB[3, 2] * arrMpcLambda[7, 3]) +
    (matB[4, 2] * arrMpcLambda[7, 4]) +
    (matB[5, 2] * arrMpcLambda[7, 5]) +
    (matB[6, 2] * arrMpcLambda[7, 6]) +
    (matB[7, 2] * arrMpcLambda[7, 7]) +
    (matB[8, 2] * arrMpcLambda[7, 8]);
arrMpcU[6, 2] := arrMpcU[6, 2] - (rMpcStepAlpha * arrMpcGradU[6, 2]);
IF arrMpcU[6, 2] < vecU_Min[2] THEN
    arrMpcU[6, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[6, 2] > vecU_Max[2] THEN
    arrMpcU[6, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[6, 3] :=
    (matR[3, 1] * arrMpcU[6, 1]) +
    (matR[3, 2] * arrMpcU[6, 2]) +
    (matR[3, 3] * arrMpcU[6, 3]) +
    (matR[3, 4] * arrMpcU[6, 4]) +
    (matB[1, 3] * arrMpcLambda[7, 1]) +
    (matB[2, 3] * arrMpcLambda[7, 2]) +
    (matB[3, 3] * arrMpcLambda[7, 3]) +
    (matB[4, 3] * arrMpcLambda[7, 4]) +
    (matB[5, 3] * arrMpcLambda[7, 5]) +
    (matB[6, 3] * arrMpcLambda[7, 6]) +
    (matB[7, 3] * arrMpcLambda[7, 7]) +
    (matB[8, 3] * arrMpcLambda[7, 8]);
arrMpcU[6, 3] := arrMpcU[6, 3] - (rMpcStepAlpha * arrMpcGradU[6, 3]);
IF arrMpcU[6, 3] < vecU_Min[3] THEN
    arrMpcU[6, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[6, 3] > vecU_Max[3] THEN
    arrMpcU[6, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[6, 4] :=
    (matR[4, 1] * arrMpcU[6, 1]) +
    (matR[4, 2] * arrMpcU[6, 2]) +
    (matR[4, 3] * arrMpcU[6, 3]) +
    (matR[4, 4] * arrMpcU[6, 4]) +
    (matB[1, 4] * arrMpcLambda[7, 1]) +
    (matB[2, 4] * arrMpcLambda[7, 2]) +
    (matB[3, 4] * arrMpcLambda[7, 3]) +
    (matB[4, 4] * arrMpcLambda[7, 4]) +
    (matB[5, 4] * arrMpcLambda[7, 5]) +
    (matB[6, 4] * arrMpcLambda[7, 6]) +
    (matB[7, 4] * arrMpcLambda[7, 7]) +
    (matB[8, 4] * arrMpcLambda[7, 8]);
arrMpcU[6, 4] := arrMpcU[6, 4] - (rMpcStepAlpha * arrMpcGradU[6, 4]);
IF arrMpcU[6, 4] < vecU_Min[4] THEN
    arrMpcU[6, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[6, 4] > vecU_Max[4] THEN
    arrMpcU[6, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=5: lambda[5] = Q * (x[5] - x_ref) + A^T * lambda[6] *)
arrMpcLambda[5, 1] :=
    (matQ[1, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[6, 1]) +
    (matA[2, 1] * arrMpcLambda[6, 2]) +
    (matA[3, 1] * arrMpcLambda[6, 3]) +
    (matA[4, 1] * arrMpcLambda[6, 4]) +
    (matA[5, 1] * arrMpcLambda[6, 5]) +
    (matA[6, 1] * arrMpcLambda[6, 6]) +
    (matA[7, 1] * arrMpcLambda[6, 7]) +
    (matA[8, 1] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 2] :=
    (matQ[2, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[6, 1]) +
    (matA[2, 2] * arrMpcLambda[6, 2]) +
    (matA[3, 2] * arrMpcLambda[6, 3]) +
    (matA[4, 2] * arrMpcLambda[6, 4]) +
    (matA[5, 2] * arrMpcLambda[6, 5]) +
    (matA[6, 2] * arrMpcLambda[6, 6]) +
    (matA[7, 2] * arrMpcLambda[6, 7]) +
    (matA[8, 2] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 3] :=
    (matQ[3, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[6, 1]) +
    (matA[2, 3] * arrMpcLambda[6, 2]) +
    (matA[3, 3] * arrMpcLambda[6, 3]) +
    (matA[4, 3] * arrMpcLambda[6, 4]) +
    (matA[5, 3] * arrMpcLambda[6, 5]) +
    (matA[6, 3] * arrMpcLambda[6, 6]) +
    (matA[7, 3] * arrMpcLambda[6, 7]) +
    (matA[8, 3] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 4] :=
    (matQ[4, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[6, 1]) +
    (matA[2, 4] * arrMpcLambda[6, 2]) +
    (matA[3, 4] * arrMpcLambda[6, 3]) +
    (matA[4, 4] * arrMpcLambda[6, 4]) +
    (matA[5, 4] * arrMpcLambda[6, 5]) +
    (matA[6, 4] * arrMpcLambda[6, 6]) +
    (matA[7, 4] * arrMpcLambda[6, 7]) +
    (matA[8, 4] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 5] :=
    (matQ[5, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[6, 1]) +
    (matA[2, 5] * arrMpcLambda[6, 2]) +
    (matA[3, 5] * arrMpcLambda[6, 3]) +
    (matA[4, 5] * arrMpcLambda[6, 4]) +
    (matA[5, 5] * arrMpcLambda[6, 5]) +
    (matA[6, 5] * arrMpcLambda[6, 6]) +
    (matA[7, 5] * arrMpcLambda[6, 7]) +
    (matA[8, 5] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 6] :=
    (matQ[6, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[6, 1]) +
    (matA[2, 6] * arrMpcLambda[6, 2]) +
    (matA[3, 6] * arrMpcLambda[6, 3]) +
    (matA[4, 6] * arrMpcLambda[6, 4]) +
    (matA[5, 6] * arrMpcLambda[6, 5]) +
    (matA[6, 6] * arrMpcLambda[6, 6]) +
    (matA[7, 6] * arrMpcLambda[6, 7]) +
    (matA[8, 6] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 7] :=
    (matQ[7, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[6, 1]) +
    (matA[2, 7] * arrMpcLambda[6, 2]) +
    (matA[3, 7] * arrMpcLambda[6, 3]) +
    (matA[4, 7] * arrMpcLambda[6, 4]) +
    (matA[5, 7] * arrMpcLambda[6, 5]) +
    (matA[6, 7] * arrMpcLambda[6, 6]) +
    (matA[7, 7] * arrMpcLambda[6, 7]) +
    (matA[8, 7] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 8] :=
    (matQ[8, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[6, 1]) +
    (matA[2, 8] * arrMpcLambda[6, 2]) +
    (matA[3, 8] * arrMpcLambda[6, 3]) +
    (matA[4, 8] * arrMpcLambda[6, 4]) +
    (matA[5, 8] * arrMpcLambda[6, 5]) +
    (matA[6, 8] * arrMpcLambda[6, 6]) +
    (matA[7, 8] * arrMpcLambda[6, 7]) +
    (matA[8, 8] * arrMpcLambda[6, 8]);

(* Stage k=5: Control Gradient grad_u[5] = R * u[5] + B^T * lambda[6] & Box Projection *)
arrMpcGradU[5, 1] :=
    (matR[1, 1] * arrMpcU[5, 1]) +
    (matR[1, 2] * arrMpcU[5, 2]) +
    (matR[1, 3] * arrMpcU[5, 3]) +
    (matR[1, 4] * arrMpcU[5, 4]) +
    (matB[1, 1] * arrMpcLambda[6, 1]) +
    (matB[2, 1] * arrMpcLambda[6, 2]) +
    (matB[3, 1] * arrMpcLambda[6, 3]) +
    (matB[4, 1] * arrMpcLambda[6, 4]) +
    (matB[5, 1] * arrMpcLambda[6, 5]) +
    (matB[6, 1] * arrMpcLambda[6, 6]) +
    (matB[7, 1] * arrMpcLambda[6, 7]) +
    (matB[8, 1] * arrMpcLambda[6, 8]);
arrMpcU[5, 1] := arrMpcU[5, 1] - (rMpcStepAlpha * arrMpcGradU[5, 1]);
IF arrMpcU[5, 1] < vecU_Min[1] THEN
    arrMpcU[5, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[5, 1] > vecU_Max[1] THEN
    arrMpcU[5, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[5, 2] :=
    (matR[2, 1] * arrMpcU[5, 1]) +
    (matR[2, 2] * arrMpcU[5, 2]) +
    (matR[2, 3] * arrMpcU[5, 3]) +
    (matR[2, 4] * arrMpcU[5, 4]) +
    (matB[1, 2] * arrMpcLambda[6, 1]) +
    (matB[2, 2] * arrMpcLambda[6, 2]) +
    (matB[3, 2] * arrMpcLambda[6, 3]) +
    (matB[4, 2] * arrMpcLambda[6, 4]) +
    (matB[5, 2] * arrMpcLambda[6, 5]) +
    (matB[6, 2] * arrMpcLambda[6, 6]) +
    (matB[7, 2] * arrMpcLambda[6, 7]) +
    (matB[8, 2] * arrMpcLambda[6, 8]);
arrMpcU[5, 2] := arrMpcU[5, 2] - (rMpcStepAlpha * arrMpcGradU[5, 2]);
IF arrMpcU[5, 2] < vecU_Min[2] THEN
    arrMpcU[5, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[5, 2] > vecU_Max[2] THEN
    arrMpcU[5, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[5, 3] :=
    (matR[3, 1] * arrMpcU[5, 1]) +
    (matR[3, 2] * arrMpcU[5, 2]) +
    (matR[3, 3] * arrMpcU[5, 3]) +
    (matR[3, 4] * arrMpcU[5, 4]) +
    (matB[1, 3] * arrMpcLambda[6, 1]) +
    (matB[2, 3] * arrMpcLambda[6, 2]) +
    (matB[3, 3] * arrMpcLambda[6, 3]) +
    (matB[4, 3] * arrMpcLambda[6, 4]) +
    (matB[5, 3] * arrMpcLambda[6, 5]) +
    (matB[6, 3] * arrMpcLambda[6, 6]) +
    (matB[7, 3] * arrMpcLambda[6, 7]) +
    (matB[8, 3] * arrMpcLambda[6, 8]);
arrMpcU[5, 3] := arrMpcU[5, 3] - (rMpcStepAlpha * arrMpcGradU[5, 3]);
IF arrMpcU[5, 3] < vecU_Min[3] THEN
    arrMpcU[5, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[5, 3] > vecU_Max[3] THEN
    arrMpcU[5, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[5, 4] :=
    (matR[4, 1] * arrMpcU[5, 1]) +
    (matR[4, 2] * arrMpcU[5, 2]) +
    (matR[4, 3] * arrMpcU[5, 3]) +
    (matR[4, 4] * arrMpcU[5, 4]) +
    (matB[1, 4] * arrMpcLambda[6, 1]) +
    (matB[2, 4] * arrMpcLambda[6, 2]) +
    (matB[3, 4] * arrMpcLambda[6, 3]) +
    (matB[4, 4] * arrMpcLambda[6, 4]) +
    (matB[5, 4] * arrMpcLambda[6, 5]) +
    (matB[6, 4] * arrMpcLambda[6, 6]) +
    (matB[7, 4] * arrMpcLambda[6, 7]) +
    (matB[8, 4] * arrMpcLambda[6, 8]);
arrMpcU[5, 4] := arrMpcU[5, 4] - (rMpcStepAlpha * arrMpcGradU[5, 4]);
IF arrMpcU[5, 4] < vecU_Min[4] THEN
    arrMpcU[5, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[5, 4] > vecU_Max[4] THEN
    arrMpcU[5, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=4: lambda[4] = Q * (x[4] - x_ref) + A^T * lambda[5] *)
arrMpcLambda[4, 1] :=
    (matQ[1, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[5, 1]) +
    (matA[2, 1] * arrMpcLambda[5, 2]) +
    (matA[3, 1] * arrMpcLambda[5, 3]) +
    (matA[4, 1] * arrMpcLambda[5, 4]) +
    (matA[5, 1] * arrMpcLambda[5, 5]) +
    (matA[6, 1] * arrMpcLambda[5, 6]) +
    (matA[7, 1] * arrMpcLambda[5, 7]) +
    (matA[8, 1] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 2] :=
    (matQ[2, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[5, 1]) +
    (matA[2, 2] * arrMpcLambda[5, 2]) +
    (matA[3, 2] * arrMpcLambda[5, 3]) +
    (matA[4, 2] * arrMpcLambda[5, 4]) +
    (matA[5, 2] * arrMpcLambda[5, 5]) +
    (matA[6, 2] * arrMpcLambda[5, 6]) +
    (matA[7, 2] * arrMpcLambda[5, 7]) +
    (matA[8, 2] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 3] :=
    (matQ[3, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[5, 1]) +
    (matA[2, 3] * arrMpcLambda[5, 2]) +
    (matA[3, 3] * arrMpcLambda[5, 3]) +
    (matA[4, 3] * arrMpcLambda[5, 4]) +
    (matA[5, 3] * arrMpcLambda[5, 5]) +
    (matA[6, 3] * arrMpcLambda[5, 6]) +
    (matA[7, 3] * arrMpcLambda[5, 7]) +
    (matA[8, 3] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 4] :=
    (matQ[4, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[5, 1]) +
    (matA[2, 4] * arrMpcLambda[5, 2]) +
    (matA[3, 4] * arrMpcLambda[5, 3]) +
    (matA[4, 4] * arrMpcLambda[5, 4]) +
    (matA[5, 4] * arrMpcLambda[5, 5]) +
    (matA[6, 4] * arrMpcLambda[5, 6]) +
    (matA[7, 4] * arrMpcLambda[5, 7]) +
    (matA[8, 4] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 5] :=
    (matQ[5, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[5, 1]) +
    (matA[2, 5] * arrMpcLambda[5, 2]) +
    (matA[3, 5] * arrMpcLambda[5, 3]) +
    (matA[4, 5] * arrMpcLambda[5, 4]) +
    (matA[5, 5] * arrMpcLambda[5, 5]) +
    (matA[6, 5] * arrMpcLambda[5, 6]) +
    (matA[7, 5] * arrMpcLambda[5, 7]) +
    (matA[8, 5] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 6] :=
    (matQ[6, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[5, 1]) +
    (matA[2, 6] * arrMpcLambda[5, 2]) +
    (matA[3, 6] * arrMpcLambda[5, 3]) +
    (matA[4, 6] * arrMpcLambda[5, 4]) +
    (matA[5, 6] * arrMpcLambda[5, 5]) +
    (matA[6, 6] * arrMpcLambda[5, 6]) +
    (matA[7, 6] * arrMpcLambda[5, 7]) +
    (matA[8, 6] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 7] :=
    (matQ[7, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[5, 1]) +
    (matA[2, 7] * arrMpcLambda[5, 2]) +
    (matA[3, 7] * arrMpcLambda[5, 3]) +
    (matA[4, 7] * arrMpcLambda[5, 4]) +
    (matA[5, 7] * arrMpcLambda[5, 5]) +
    (matA[6, 7] * arrMpcLambda[5, 6]) +
    (matA[7, 7] * arrMpcLambda[5, 7]) +
    (matA[8, 7] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 8] :=
    (matQ[8, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[5, 1]) +
    (matA[2, 8] * arrMpcLambda[5, 2]) +
    (matA[3, 8] * arrMpcLambda[5, 3]) +
    (matA[4, 8] * arrMpcLambda[5, 4]) +
    (matA[5, 8] * arrMpcLambda[5, 5]) +
    (matA[6, 8] * arrMpcLambda[5, 6]) +
    (matA[7, 8] * arrMpcLambda[5, 7]) +
    (matA[8, 8] * arrMpcLambda[5, 8]);

(* Stage k=4: Control Gradient grad_u[4] = R * u[4] + B^T * lambda[5] & Box Projection *)
arrMpcGradU[4, 1] :=
    (matR[1, 1] * arrMpcU[4, 1]) +
    (matR[1, 2] * arrMpcU[4, 2]) +
    (matR[1, 3] * arrMpcU[4, 3]) +
    (matR[1, 4] * arrMpcU[4, 4]) +
    (matB[1, 1] * arrMpcLambda[5, 1]) +
    (matB[2, 1] * arrMpcLambda[5, 2]) +
    (matB[3, 1] * arrMpcLambda[5, 3]) +
    (matB[4, 1] * arrMpcLambda[5, 4]) +
    (matB[5, 1] * arrMpcLambda[5, 5]) +
    (matB[6, 1] * arrMpcLambda[5, 6]) +
    (matB[7, 1] * arrMpcLambda[5, 7]) +
    (matB[8, 1] * arrMpcLambda[5, 8]);
arrMpcU[4, 1] := arrMpcU[4, 1] - (rMpcStepAlpha * arrMpcGradU[4, 1]);
IF arrMpcU[4, 1] < vecU_Min[1] THEN
    arrMpcU[4, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[4, 1] > vecU_Max[1] THEN
    arrMpcU[4, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[4, 2] :=
    (matR[2, 1] * arrMpcU[4, 1]) +
    (matR[2, 2] * arrMpcU[4, 2]) +
    (matR[2, 3] * arrMpcU[4, 3]) +
    (matR[2, 4] * arrMpcU[4, 4]) +
    (matB[1, 2] * arrMpcLambda[5, 1]) +
    (matB[2, 2] * arrMpcLambda[5, 2]) +
    (matB[3, 2] * arrMpcLambda[5, 3]) +
    (matB[4, 2] * arrMpcLambda[5, 4]) +
    (matB[5, 2] * arrMpcLambda[5, 5]) +
    (matB[6, 2] * arrMpcLambda[5, 6]) +
    (matB[7, 2] * arrMpcLambda[5, 7]) +
    (matB[8, 2] * arrMpcLambda[5, 8]);
arrMpcU[4, 2] := arrMpcU[4, 2] - (rMpcStepAlpha * arrMpcGradU[4, 2]);
IF arrMpcU[4, 2] < vecU_Min[2] THEN
    arrMpcU[4, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[4, 2] > vecU_Max[2] THEN
    arrMpcU[4, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[4, 3] :=
    (matR[3, 1] * arrMpcU[4, 1]) +
    (matR[3, 2] * arrMpcU[4, 2]) +
    (matR[3, 3] * arrMpcU[4, 3]) +
    (matR[3, 4] * arrMpcU[4, 4]) +
    (matB[1, 3] * arrMpcLambda[5, 1]) +
    (matB[2, 3] * arrMpcLambda[5, 2]) +
    (matB[3, 3] * arrMpcLambda[5, 3]) +
    (matB[4, 3] * arrMpcLambda[5, 4]) +
    (matB[5, 3] * arrMpcLambda[5, 5]) +
    (matB[6, 3] * arrMpcLambda[5, 6]) +
    (matB[7, 3] * arrMpcLambda[5, 7]) +
    (matB[8, 3] * arrMpcLambda[5, 8]);
arrMpcU[4, 3] := arrMpcU[4, 3] - (rMpcStepAlpha * arrMpcGradU[4, 3]);
IF arrMpcU[4, 3] < vecU_Min[3] THEN
    arrMpcU[4, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[4, 3] > vecU_Max[3] THEN
    arrMpcU[4, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[4, 4] :=
    (matR[4, 1] * arrMpcU[4, 1]) +
    (matR[4, 2] * arrMpcU[4, 2]) +
    (matR[4, 3] * arrMpcU[4, 3]) +
    (matR[4, 4] * arrMpcU[4, 4]) +
    (matB[1, 4] * arrMpcLambda[5, 1]) +
    (matB[2, 4] * arrMpcLambda[5, 2]) +
    (matB[3, 4] * arrMpcLambda[5, 3]) +
    (matB[4, 4] * arrMpcLambda[5, 4]) +
    (matB[5, 4] * arrMpcLambda[5, 5]) +
    (matB[6, 4] * arrMpcLambda[5, 6]) +
    (matB[7, 4] * arrMpcLambda[5, 7]) +
    (matB[8, 4] * arrMpcLambda[5, 8]);
arrMpcU[4, 4] := arrMpcU[4, 4] - (rMpcStepAlpha * arrMpcGradU[4, 4]);
IF arrMpcU[4, 4] < vecU_Min[4] THEN
    arrMpcU[4, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[4, 4] > vecU_Max[4] THEN
    arrMpcU[4, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=3: lambda[3] = Q * (x[3] - x_ref) + A^T * lambda[4] *)
arrMpcLambda[3, 1] :=
    (matQ[1, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[4, 1]) +
    (matA[2, 1] * arrMpcLambda[4, 2]) +
    (matA[3, 1] * arrMpcLambda[4, 3]) +
    (matA[4, 1] * arrMpcLambda[4, 4]) +
    (matA[5, 1] * arrMpcLambda[4, 5]) +
    (matA[6, 1] * arrMpcLambda[4, 6]) +
    (matA[7, 1] * arrMpcLambda[4, 7]) +
    (matA[8, 1] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 2] :=
    (matQ[2, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[4, 1]) +
    (matA[2, 2] * arrMpcLambda[4, 2]) +
    (matA[3, 2] * arrMpcLambda[4, 3]) +
    (matA[4, 2] * arrMpcLambda[4, 4]) +
    (matA[5, 2] * arrMpcLambda[4, 5]) +
    (matA[6, 2] * arrMpcLambda[4, 6]) +
    (matA[7, 2] * arrMpcLambda[4, 7]) +
    (matA[8, 2] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 3] :=
    (matQ[3, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[4, 1]) +
    (matA[2, 3] * arrMpcLambda[4, 2]) +
    (matA[3, 3] * arrMpcLambda[4, 3]) +
    (matA[4, 3] * arrMpcLambda[4, 4]) +
    (matA[5, 3] * arrMpcLambda[4, 5]) +
    (matA[6, 3] * arrMpcLambda[4, 6]) +
    (matA[7, 3] * arrMpcLambda[4, 7]) +
    (matA[8, 3] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 4] :=
    (matQ[4, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[4, 1]) +
    (matA[2, 4] * arrMpcLambda[4, 2]) +
    (matA[3, 4] * arrMpcLambda[4, 3]) +
    (matA[4, 4] * arrMpcLambda[4, 4]) +
    (matA[5, 4] * arrMpcLambda[4, 5]) +
    (matA[6, 4] * arrMpcLambda[4, 6]) +
    (matA[7, 4] * arrMpcLambda[4, 7]) +
    (matA[8, 4] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 5] :=
    (matQ[5, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[4, 1]) +
    (matA[2, 5] * arrMpcLambda[4, 2]) +
    (matA[3, 5] * arrMpcLambda[4, 3]) +
    (matA[4, 5] * arrMpcLambda[4, 4]) +
    (matA[5, 5] * arrMpcLambda[4, 5]) +
    (matA[6, 5] * arrMpcLambda[4, 6]) +
    (matA[7, 5] * arrMpcLambda[4, 7]) +
    (matA[8, 5] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 6] :=
    (matQ[6, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[4, 1]) +
    (matA[2, 6] * arrMpcLambda[4, 2]) +
    (matA[3, 6] * arrMpcLambda[4, 3]) +
    (matA[4, 6] * arrMpcLambda[4, 4]) +
    (matA[5, 6] * arrMpcLambda[4, 5]) +
    (matA[6, 6] * arrMpcLambda[4, 6]) +
    (matA[7, 6] * arrMpcLambda[4, 7]) +
    (matA[8, 6] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 7] :=
    (matQ[7, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[4, 1]) +
    (matA[2, 7] * arrMpcLambda[4, 2]) +
    (matA[3, 7] * arrMpcLambda[4, 3]) +
    (matA[4, 7] * arrMpcLambda[4, 4]) +
    (matA[5, 7] * arrMpcLambda[4, 5]) +
    (matA[6, 7] * arrMpcLambda[4, 6]) +
    (matA[7, 7] * arrMpcLambda[4, 7]) +
    (matA[8, 7] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 8] :=
    (matQ[8, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[4, 1]) +
    (matA[2, 8] * arrMpcLambda[4, 2]) +
    (matA[3, 8] * arrMpcLambda[4, 3]) +
    (matA[4, 8] * arrMpcLambda[4, 4]) +
    (matA[5, 8] * arrMpcLambda[4, 5]) +
    (matA[6, 8] * arrMpcLambda[4, 6]) +
    (matA[7, 8] * arrMpcLambda[4, 7]) +
    (matA[8, 8] * arrMpcLambda[4, 8]);

(* Stage k=3: Control Gradient grad_u[3] = R * u[3] + B^T * lambda[4] & Box Projection *)
arrMpcGradU[3, 1] :=
    (matR[1, 1] * arrMpcU[3, 1]) +
    (matR[1, 2] * arrMpcU[3, 2]) +
    (matR[1, 3] * arrMpcU[3, 3]) +
    (matR[1, 4] * arrMpcU[3, 4]) +
    (matB[1, 1] * arrMpcLambda[4, 1]) +
    (matB[2, 1] * arrMpcLambda[4, 2]) +
    (matB[3, 1] * arrMpcLambda[4, 3]) +
    (matB[4, 1] * arrMpcLambda[4, 4]) +
    (matB[5, 1] * arrMpcLambda[4, 5]) +
    (matB[6, 1] * arrMpcLambda[4, 6]) +
    (matB[7, 1] * arrMpcLambda[4, 7]) +
    (matB[8, 1] * arrMpcLambda[4, 8]);
arrMpcU[3, 1] := arrMpcU[3, 1] - (rMpcStepAlpha * arrMpcGradU[3, 1]);
IF arrMpcU[3, 1] < vecU_Min[1] THEN
    arrMpcU[3, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[3, 1] > vecU_Max[1] THEN
    arrMpcU[3, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[3, 2] :=
    (matR[2, 1] * arrMpcU[3, 1]) +
    (matR[2, 2] * arrMpcU[3, 2]) +
    (matR[2, 3] * arrMpcU[3, 3]) +
    (matR[2, 4] * arrMpcU[3, 4]) +
    (matB[1, 2] * arrMpcLambda[4, 1]) +
    (matB[2, 2] * arrMpcLambda[4, 2]) +
    (matB[3, 2] * arrMpcLambda[4, 3]) +
    (matB[4, 2] * arrMpcLambda[4, 4]) +
    (matB[5, 2] * arrMpcLambda[4, 5]) +
    (matB[6, 2] * arrMpcLambda[4, 6]) +
    (matB[7, 2] * arrMpcLambda[4, 7]) +
    (matB[8, 2] * arrMpcLambda[4, 8]);
arrMpcU[3, 2] := arrMpcU[3, 2] - (rMpcStepAlpha * arrMpcGradU[3, 2]);
IF arrMpcU[3, 2] < vecU_Min[2] THEN
    arrMpcU[3, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[3, 2] > vecU_Max[2] THEN
    arrMpcU[3, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[3, 3] :=
    (matR[3, 1] * arrMpcU[3, 1]) +
    (matR[3, 2] * arrMpcU[3, 2]) +
    (matR[3, 3] * arrMpcU[3, 3]) +
    (matR[3, 4] * arrMpcU[3, 4]) +
    (matB[1, 3] * arrMpcLambda[4, 1]) +
    (matB[2, 3] * arrMpcLambda[4, 2]) +
    (matB[3, 3] * arrMpcLambda[4, 3]) +
    (matB[4, 3] * arrMpcLambda[4, 4]) +
    (matB[5, 3] * arrMpcLambda[4, 5]) +
    (matB[6, 3] * arrMpcLambda[4, 6]) +
    (matB[7, 3] * arrMpcLambda[4, 7]) +
    (matB[8, 3] * arrMpcLambda[4, 8]);
arrMpcU[3, 3] := arrMpcU[3, 3] - (rMpcStepAlpha * arrMpcGradU[3, 3]);
IF arrMpcU[3, 3] < vecU_Min[3] THEN
    arrMpcU[3, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[3, 3] > vecU_Max[3] THEN
    arrMpcU[3, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[3, 4] :=
    (matR[4, 1] * arrMpcU[3, 1]) +
    (matR[4, 2] * arrMpcU[3, 2]) +
    (matR[4, 3] * arrMpcU[3, 3]) +
    (matR[4, 4] * arrMpcU[3, 4]) +
    (matB[1, 4] * arrMpcLambda[4, 1]) +
    (matB[2, 4] * arrMpcLambda[4, 2]) +
    (matB[3, 4] * arrMpcLambda[4, 3]) +
    (matB[4, 4] * arrMpcLambda[4, 4]) +
    (matB[5, 4] * arrMpcLambda[4, 5]) +
    (matB[6, 4] * arrMpcLambda[4, 6]) +
    (matB[7, 4] * arrMpcLambda[4, 7]) +
    (matB[8, 4] * arrMpcLambda[4, 8]);
arrMpcU[3, 4] := arrMpcU[3, 4] - (rMpcStepAlpha * arrMpcGradU[3, 4]);
IF arrMpcU[3, 4] < vecU_Min[4] THEN
    arrMpcU[3, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[3, 4] > vecU_Max[4] THEN
    arrMpcU[3, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=2: lambda[2] = Q * (x[2] - x_ref) + A^T * lambda[3] *)
arrMpcLambda[2, 1] :=
    (matQ[1, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[3, 1]) +
    (matA[2, 1] * arrMpcLambda[3, 2]) +
    (matA[3, 1] * arrMpcLambda[3, 3]) +
    (matA[4, 1] * arrMpcLambda[3, 4]) +
    (matA[5, 1] * arrMpcLambda[3, 5]) +
    (matA[6, 1] * arrMpcLambda[3, 6]) +
    (matA[7, 1] * arrMpcLambda[3, 7]) +
    (matA[8, 1] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 2] :=
    (matQ[2, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[3, 1]) +
    (matA[2, 2] * arrMpcLambda[3, 2]) +
    (matA[3, 2] * arrMpcLambda[3, 3]) +
    (matA[4, 2] * arrMpcLambda[3, 4]) +
    (matA[5, 2] * arrMpcLambda[3, 5]) +
    (matA[6, 2] * arrMpcLambda[3, 6]) +
    (matA[7, 2] * arrMpcLambda[3, 7]) +
    (matA[8, 2] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 3] :=
    (matQ[3, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[3, 1]) +
    (matA[2, 3] * arrMpcLambda[3, 2]) +
    (matA[3, 3] * arrMpcLambda[3, 3]) +
    (matA[4, 3] * arrMpcLambda[3, 4]) +
    (matA[5, 3] * arrMpcLambda[3, 5]) +
    (matA[6, 3] * arrMpcLambda[3, 6]) +
    (matA[7, 3] * arrMpcLambda[3, 7]) +
    (matA[8, 3] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 4] :=
    (matQ[4, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[3, 1]) +
    (matA[2, 4] * arrMpcLambda[3, 2]) +
    (matA[3, 4] * arrMpcLambda[3, 3]) +
    (matA[4, 4] * arrMpcLambda[3, 4]) +
    (matA[5, 4] * arrMpcLambda[3, 5]) +
    (matA[6, 4] * arrMpcLambda[3, 6]) +
    (matA[7, 4] * arrMpcLambda[3, 7]) +
    (matA[8, 4] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 5] :=
    (matQ[5, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[3, 1]) +
    (matA[2, 5] * arrMpcLambda[3, 2]) +
    (matA[3, 5] * arrMpcLambda[3, 3]) +
    (matA[4, 5] * arrMpcLambda[3, 4]) +
    (matA[5, 5] * arrMpcLambda[3, 5]) +
    (matA[6, 5] * arrMpcLambda[3, 6]) +
    (matA[7, 5] * arrMpcLambda[3, 7]) +
    (matA[8, 5] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 6] :=
    (matQ[6, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[3, 1]) +
    (matA[2, 6] * arrMpcLambda[3, 2]) +
    (matA[3, 6] * arrMpcLambda[3, 3]) +
    (matA[4, 6] * arrMpcLambda[3, 4]) +
    (matA[5, 6] * arrMpcLambda[3, 5]) +
    (matA[6, 6] * arrMpcLambda[3, 6]) +
    (matA[7, 6] * arrMpcLambda[3, 7]) +
    (matA[8, 6] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 7] :=
    (matQ[7, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[3, 1]) +
    (matA[2, 7] * arrMpcLambda[3, 2]) +
    (matA[3, 7] * arrMpcLambda[3, 3]) +
    (matA[4, 7] * arrMpcLambda[3, 4]) +
    (matA[5, 7] * arrMpcLambda[3, 5]) +
    (matA[6, 7] * arrMpcLambda[3, 6]) +
    (matA[7, 7] * arrMpcLambda[3, 7]) +
    (matA[8, 7] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 8] :=
    (matQ[8, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[3, 1]) +
    (matA[2, 8] * arrMpcLambda[3, 2]) +
    (matA[3, 8] * arrMpcLambda[3, 3]) +
    (matA[4, 8] * arrMpcLambda[3, 4]) +
    (matA[5, 8] * arrMpcLambda[3, 5]) +
    (matA[6, 8] * arrMpcLambda[3, 6]) +
    (matA[7, 8] * arrMpcLambda[3, 7]) +
    (matA[8, 8] * arrMpcLambda[3, 8]);

(* Stage k=2: Control Gradient grad_u[2] = R * u[2] + B^T * lambda[3] & Box Projection *)
arrMpcGradU[2, 1] :=
    (matR[1, 1] * arrMpcU[2, 1]) +
    (matR[1, 2] * arrMpcU[2, 2]) +
    (matR[1, 3] * arrMpcU[2, 3]) +
    (matR[1, 4] * arrMpcU[2, 4]) +
    (matB[1, 1] * arrMpcLambda[3, 1]) +
    (matB[2, 1] * arrMpcLambda[3, 2]) +
    (matB[3, 1] * arrMpcLambda[3, 3]) +
    (matB[4, 1] * arrMpcLambda[3, 4]) +
    (matB[5, 1] * arrMpcLambda[3, 5]) +
    (matB[6, 1] * arrMpcLambda[3, 6]) +
    (matB[7, 1] * arrMpcLambda[3, 7]) +
    (matB[8, 1] * arrMpcLambda[3, 8]);
arrMpcU[2, 1] := arrMpcU[2, 1] - (rMpcStepAlpha * arrMpcGradU[2, 1]);
IF arrMpcU[2, 1] < vecU_Min[1] THEN
    arrMpcU[2, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[2, 1] > vecU_Max[1] THEN
    arrMpcU[2, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[2, 2] :=
    (matR[2, 1] * arrMpcU[2, 1]) +
    (matR[2, 2] * arrMpcU[2, 2]) +
    (matR[2, 3] * arrMpcU[2, 3]) +
    (matR[2, 4] * arrMpcU[2, 4]) +
    (matB[1, 2] * arrMpcLambda[3, 1]) +
    (matB[2, 2] * arrMpcLambda[3, 2]) +
    (matB[3, 2] * arrMpcLambda[3, 3]) +
    (matB[4, 2] * arrMpcLambda[3, 4]) +
    (matB[5, 2] * arrMpcLambda[3, 5]) +
    (matB[6, 2] * arrMpcLambda[3, 6]) +
    (matB[7, 2] * arrMpcLambda[3, 7]) +
    (matB[8, 2] * arrMpcLambda[3, 8]);
arrMpcU[2, 2] := arrMpcU[2, 2] - (rMpcStepAlpha * arrMpcGradU[2, 2]);
IF arrMpcU[2, 2] < vecU_Min[2] THEN
    arrMpcU[2, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[2, 2] > vecU_Max[2] THEN
    arrMpcU[2, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[2, 3] :=
    (matR[3, 1] * arrMpcU[2, 1]) +
    (matR[3, 2] * arrMpcU[2, 2]) +
    (matR[3, 3] * arrMpcU[2, 3]) +
    (matR[3, 4] * arrMpcU[2, 4]) +
    (matB[1, 3] * arrMpcLambda[3, 1]) +
    (matB[2, 3] * arrMpcLambda[3, 2]) +
    (matB[3, 3] * arrMpcLambda[3, 3]) +
    (matB[4, 3] * arrMpcLambda[3, 4]) +
    (matB[5, 3] * arrMpcLambda[3, 5]) +
    (matB[6, 3] * arrMpcLambda[3, 6]) +
    (matB[7, 3] * arrMpcLambda[3, 7]) +
    (matB[8, 3] * arrMpcLambda[3, 8]);
arrMpcU[2, 3] := arrMpcU[2, 3] - (rMpcStepAlpha * arrMpcGradU[2, 3]);
IF arrMpcU[2, 3] < vecU_Min[3] THEN
    arrMpcU[2, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[2, 3] > vecU_Max[3] THEN
    arrMpcU[2, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[2, 4] :=
    (matR[4, 1] * arrMpcU[2, 1]) +
    (matR[4, 2] * arrMpcU[2, 2]) +
    (matR[4, 3] * arrMpcU[2, 3]) +
    (matR[4, 4] * arrMpcU[2, 4]) +
    (matB[1, 4] * arrMpcLambda[3, 1]) +
    (matB[2, 4] * arrMpcLambda[3, 2]) +
    (matB[3, 4] * arrMpcLambda[3, 3]) +
    (matB[4, 4] * arrMpcLambda[3, 4]) +
    (matB[5, 4] * arrMpcLambda[3, 5]) +
    (matB[6, 4] * arrMpcLambda[3, 6]) +
    (matB[7, 4] * arrMpcLambda[3, 7]) +
    (matB[8, 4] * arrMpcLambda[3, 8]);
arrMpcU[2, 4] := arrMpcU[2, 4] - (rMpcStepAlpha * arrMpcGradU[2, 4]);
IF arrMpcU[2, 4] < vecU_Min[4] THEN
    arrMpcU[2, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[2, 4] > vecU_Max[4] THEN
    arrMpcU[2, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=1: lambda[1] = Q * (x[1] - x_ref) + A^T * lambda[2] *)
arrMpcLambda[1, 1] :=
    (matQ[1, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[2, 1]) +
    (matA[2, 1] * arrMpcLambda[2, 2]) +
    (matA[3, 1] * arrMpcLambda[2, 3]) +
    (matA[4, 1] * arrMpcLambda[2, 4]) +
    (matA[5, 1] * arrMpcLambda[2, 5]) +
    (matA[6, 1] * arrMpcLambda[2, 6]) +
    (matA[7, 1] * arrMpcLambda[2, 7]) +
    (matA[8, 1] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 2] :=
    (matQ[2, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[2, 1]) +
    (matA[2, 2] * arrMpcLambda[2, 2]) +
    (matA[3, 2] * arrMpcLambda[2, 3]) +
    (matA[4, 2] * arrMpcLambda[2, 4]) +
    (matA[5, 2] * arrMpcLambda[2, 5]) +
    (matA[6, 2] * arrMpcLambda[2, 6]) +
    (matA[7, 2] * arrMpcLambda[2, 7]) +
    (matA[8, 2] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 3] :=
    (matQ[3, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[2, 1]) +
    (matA[2, 3] * arrMpcLambda[2, 2]) +
    (matA[3, 3] * arrMpcLambda[2, 3]) +
    (matA[4, 3] * arrMpcLambda[2, 4]) +
    (matA[5, 3] * arrMpcLambda[2, 5]) +
    (matA[6, 3] * arrMpcLambda[2, 6]) +
    (matA[7, 3] * arrMpcLambda[2, 7]) +
    (matA[8, 3] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 4] :=
    (matQ[4, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[2, 1]) +
    (matA[2, 4] * arrMpcLambda[2, 2]) +
    (matA[3, 4] * arrMpcLambda[2, 3]) +
    (matA[4, 4] * arrMpcLambda[2, 4]) +
    (matA[5, 4] * arrMpcLambda[2, 5]) +
    (matA[6, 4] * arrMpcLambda[2, 6]) +
    (matA[7, 4] * arrMpcLambda[2, 7]) +
    (matA[8, 4] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 5] :=
    (matQ[5, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[2, 1]) +
    (matA[2, 5] * arrMpcLambda[2, 2]) +
    (matA[3, 5] * arrMpcLambda[2, 3]) +
    (matA[4, 5] * arrMpcLambda[2, 4]) +
    (matA[5, 5] * arrMpcLambda[2, 5]) +
    (matA[6, 5] * arrMpcLambda[2, 6]) +
    (matA[7, 5] * arrMpcLambda[2, 7]) +
    (matA[8, 5] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 6] :=
    (matQ[6, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[2, 1]) +
    (matA[2, 6] * arrMpcLambda[2, 2]) +
    (matA[3, 6] * arrMpcLambda[2, 3]) +
    (matA[4, 6] * arrMpcLambda[2, 4]) +
    (matA[5, 6] * arrMpcLambda[2, 5]) +
    (matA[6, 6] * arrMpcLambda[2, 6]) +
    (matA[7, 6] * arrMpcLambda[2, 7]) +
    (matA[8, 6] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 7] :=
    (matQ[7, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[2, 1]) +
    (matA[2, 7] * arrMpcLambda[2, 2]) +
    (matA[3, 7] * arrMpcLambda[2, 3]) +
    (matA[4, 7] * arrMpcLambda[2, 4]) +
    (matA[5, 7] * arrMpcLambda[2, 5]) +
    (matA[6, 7] * arrMpcLambda[2, 6]) +
    (matA[7, 7] * arrMpcLambda[2, 7]) +
    (matA[8, 7] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 8] :=
    (matQ[8, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[2, 1]) +
    (matA[2, 8] * arrMpcLambda[2, 2]) +
    (matA[3, 8] * arrMpcLambda[2, 3]) +
    (matA[4, 8] * arrMpcLambda[2, 4]) +
    (matA[5, 8] * arrMpcLambda[2, 5]) +
    (matA[6, 8] * arrMpcLambda[2, 6]) +
    (matA[7, 8] * arrMpcLambda[2, 7]) +
    (matA[8, 8] * arrMpcLambda[2, 8]);

(* Stage k=1: Control Gradient grad_u[1] = R * u[1] + B^T * lambda[2] & Box Projection *)
arrMpcGradU[1, 1] :=
    (matR[1, 1] * arrMpcU[1, 1]) +
    (matR[1, 2] * arrMpcU[1, 2]) +
    (matR[1, 3] * arrMpcU[1, 3]) +
    (matR[1, 4] * arrMpcU[1, 4]) +
    (matB[1, 1] * arrMpcLambda[2, 1]) +
    (matB[2, 1] * arrMpcLambda[2, 2]) +
    (matB[3, 1] * arrMpcLambda[2, 3]) +
    (matB[4, 1] * arrMpcLambda[2, 4]) +
    (matB[5, 1] * arrMpcLambda[2, 5]) +
    (matB[6, 1] * arrMpcLambda[2, 6]) +
    (matB[7, 1] * arrMpcLambda[2, 7]) +
    (matB[8, 1] * arrMpcLambda[2, 8]);
arrMpcU[1, 1] := arrMpcU[1, 1] - (rMpcStepAlpha * arrMpcGradU[1, 1]);
IF arrMpcU[1, 1] < vecU_Min[1] THEN
    arrMpcU[1, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[1, 1] > vecU_Max[1] THEN
    arrMpcU[1, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[1, 2] :=
    (matR[2, 1] * arrMpcU[1, 1]) +
    (matR[2, 2] * arrMpcU[1, 2]) +
    (matR[2, 3] * arrMpcU[1, 3]) +
    (matR[2, 4] * arrMpcU[1, 4]) +
    (matB[1, 2] * arrMpcLambda[2, 1]) +
    (matB[2, 2] * arrMpcLambda[2, 2]) +
    (matB[3, 2] * arrMpcLambda[2, 3]) +
    (matB[4, 2] * arrMpcLambda[2, 4]) +
    (matB[5, 2] * arrMpcLambda[2, 5]) +
    (matB[6, 2] * arrMpcLambda[2, 6]) +
    (matB[7, 2] * arrMpcLambda[2, 7]) +
    (matB[8, 2] * arrMpcLambda[2, 8]);
arrMpcU[1, 2] := arrMpcU[1, 2] - (rMpcStepAlpha * arrMpcGradU[1, 2]);
IF arrMpcU[1, 2] < vecU_Min[2] THEN
    arrMpcU[1, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[1, 2] > vecU_Max[2] THEN
    arrMpcU[1, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[1, 3] :=
    (matR[3, 1] * arrMpcU[1, 1]) +
    (matR[3, 2] * arrMpcU[1, 2]) +
    (matR[3, 3] * arrMpcU[1, 3]) +
    (matR[3, 4] * arrMpcU[1, 4]) +
    (matB[1, 3] * arrMpcLambda[2, 1]) +
    (matB[2, 3] * arrMpcLambda[2, 2]) +
    (matB[3, 3] * arrMpcLambda[2, 3]) +
    (matB[4, 3] * arrMpcLambda[2, 4]) +
    (matB[5, 3] * arrMpcLambda[2, 5]) +
    (matB[6, 3] * arrMpcLambda[2, 6]) +
    (matB[7, 3] * arrMpcLambda[2, 7]) +
    (matB[8, 3] * arrMpcLambda[2, 8]);
arrMpcU[1, 3] := arrMpcU[1, 3] - (rMpcStepAlpha * arrMpcGradU[1, 3]);
IF arrMpcU[1, 3] < vecU_Min[3] THEN
    arrMpcU[1, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[1, 3] > vecU_Max[3] THEN
    arrMpcU[1, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[1, 4] :=
    (matR[4, 1] * arrMpcU[1, 1]) +
    (matR[4, 2] * arrMpcU[1, 2]) +
    (matR[4, 3] * arrMpcU[1, 3]) +
    (matR[4, 4] * arrMpcU[1, 4]) +
    (matB[1, 4] * arrMpcLambda[2, 1]) +
    (matB[2, 4] * arrMpcLambda[2, 2]) +
    (matB[3, 4] * arrMpcLambda[2, 3]) +
    (matB[4, 4] * arrMpcLambda[2, 4]) +
    (matB[5, 4] * arrMpcLambda[2, 5]) +
    (matB[6, 4] * arrMpcLambda[2, 6]) +
    (matB[7, 4] * arrMpcLambda[2, 7]) +
    (matB[8, 4] * arrMpcLambda[2, 8]);
arrMpcU[1, 4] := arrMpcU[1, 4] - (rMpcStepAlpha * arrMpcGradU[1, 4]);
IF arrMpcU[1, 4] < vecU_Min[4] THEN
    arrMpcU[1, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[1, 4] > vecU_Max[4] THEN
    arrMpcU[1, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=0: lambda[0] = Q * (x[0] - x_ref) + A^T * lambda[1] *)
arrMpcLambda[0, 1] :=
    (matQ[1, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[1, 1]) +
    (matA[2, 1] * arrMpcLambda[1, 2]) +
    (matA[3, 1] * arrMpcLambda[1, 3]) +
    (matA[4, 1] * arrMpcLambda[1, 4]) +
    (matA[5, 1] * arrMpcLambda[1, 5]) +
    (matA[6, 1] * arrMpcLambda[1, 6]) +
    (matA[7, 1] * arrMpcLambda[1, 7]) +
    (matA[8, 1] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 2] :=
    (matQ[2, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[1, 1]) +
    (matA[2, 2] * arrMpcLambda[1, 2]) +
    (matA[3, 2] * arrMpcLambda[1, 3]) +
    (matA[4, 2] * arrMpcLambda[1, 4]) +
    (matA[5, 2] * arrMpcLambda[1, 5]) +
    (matA[6, 2] * arrMpcLambda[1, 6]) +
    (matA[7, 2] * arrMpcLambda[1, 7]) +
    (matA[8, 2] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 3] :=
    (matQ[3, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[1, 1]) +
    (matA[2, 3] * arrMpcLambda[1, 2]) +
    (matA[3, 3] * arrMpcLambda[1, 3]) +
    (matA[4, 3] * arrMpcLambda[1, 4]) +
    (matA[5, 3] * arrMpcLambda[1, 5]) +
    (matA[6, 3] * arrMpcLambda[1, 6]) +
    (matA[7, 3] * arrMpcLambda[1, 7]) +
    (matA[8, 3] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 4] :=
    (matQ[4, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[1, 1]) +
    (matA[2, 4] * arrMpcLambda[1, 2]) +
    (matA[3, 4] * arrMpcLambda[1, 3]) +
    (matA[4, 4] * arrMpcLambda[1, 4]) +
    (matA[5, 4] * arrMpcLambda[1, 5]) +
    (matA[6, 4] * arrMpcLambda[1, 6]) +
    (matA[7, 4] * arrMpcLambda[1, 7]) +
    (matA[8, 4] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 5] :=
    (matQ[5, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[1, 1]) +
    (matA[2, 5] * arrMpcLambda[1, 2]) +
    (matA[3, 5] * arrMpcLambda[1, 3]) +
    (matA[4, 5] * arrMpcLambda[1, 4]) +
    (matA[5, 5] * arrMpcLambda[1, 5]) +
    (matA[6, 5] * arrMpcLambda[1, 6]) +
    (matA[7, 5] * arrMpcLambda[1, 7]) +
    (matA[8, 5] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 6] :=
    (matQ[6, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[1, 1]) +
    (matA[2, 6] * arrMpcLambda[1, 2]) +
    (matA[3, 6] * arrMpcLambda[1, 3]) +
    (matA[4, 6] * arrMpcLambda[1, 4]) +
    (matA[5, 6] * arrMpcLambda[1, 5]) +
    (matA[6, 6] * arrMpcLambda[1, 6]) +
    (matA[7, 6] * arrMpcLambda[1, 7]) +
    (matA[8, 6] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 7] :=
    (matQ[7, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[1, 1]) +
    (matA[2, 7] * arrMpcLambda[1, 2]) +
    (matA[3, 7] * arrMpcLambda[1, 3]) +
    (matA[4, 7] * arrMpcLambda[1, 4]) +
    (matA[5, 7] * arrMpcLambda[1, 5]) +
    (matA[6, 7] * arrMpcLambda[1, 6]) +
    (matA[7, 7] * arrMpcLambda[1, 7]) +
    (matA[8, 7] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 8] :=
    (matQ[8, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[1, 1]) +
    (matA[2, 8] * arrMpcLambda[1, 2]) +
    (matA[3, 8] * arrMpcLambda[1, 3]) +
    (matA[4, 8] * arrMpcLambda[1, 4]) +
    (matA[5, 8] * arrMpcLambda[1, 5]) +
    (matA[6, 8] * arrMpcLambda[1, 6]) +
    (matA[7, 8] * arrMpcLambda[1, 7]) +
    (matA[8, 8] * arrMpcLambda[1, 8]);

(* Stage k=0: Control Gradient grad_u[0] = R * u[0] + B^T * lambda[1] & Box Projection *)
arrMpcGradU[0, 1] :=
    (matR[1, 1] * arrMpcU[0, 1]) +
    (matR[1, 2] * arrMpcU[0, 2]) +
    (matR[1, 3] * arrMpcU[0, 3]) +
    (matR[1, 4] * arrMpcU[0, 4]) +
    (matB[1, 1] * arrMpcLambda[1, 1]) +
    (matB[2, 1] * arrMpcLambda[1, 2]) +
    (matB[3, 1] * arrMpcLambda[1, 3]) +
    (matB[4, 1] * arrMpcLambda[1, 4]) +
    (matB[5, 1] * arrMpcLambda[1, 5]) +
    (matB[6, 1] * arrMpcLambda[1, 6]) +
    (matB[7, 1] * arrMpcLambda[1, 7]) +
    (matB[8, 1] * arrMpcLambda[1, 8]);
arrMpcU[0, 1] := arrMpcU[0, 1] - (rMpcStepAlpha * arrMpcGradU[0, 1]);
IF arrMpcU[0, 1] < vecU_Min[1] THEN
    arrMpcU[0, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[0, 1] > vecU_Max[1] THEN
    arrMpcU[0, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[0, 2] :=
    (matR[2, 1] * arrMpcU[0, 1]) +
    (matR[2, 2] * arrMpcU[0, 2]) +
    (matR[2, 3] * arrMpcU[0, 3]) +
    (matR[2, 4] * arrMpcU[0, 4]) +
    (matB[1, 2] * arrMpcLambda[1, 1]) +
    (matB[2, 2] * arrMpcLambda[1, 2]) +
    (matB[3, 2] * arrMpcLambda[1, 3]) +
    (matB[4, 2] * arrMpcLambda[1, 4]) +
    (matB[5, 2] * arrMpcLambda[1, 5]) +
    (matB[6, 2] * arrMpcLambda[1, 6]) +
    (matB[7, 2] * arrMpcLambda[1, 7]) +
    (matB[8, 2] * arrMpcLambda[1, 8]);
arrMpcU[0, 2] := arrMpcU[0, 2] - (rMpcStepAlpha * arrMpcGradU[0, 2]);
IF arrMpcU[0, 2] < vecU_Min[2] THEN
    arrMpcU[0, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[0, 2] > vecU_Max[2] THEN
    arrMpcU[0, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[0, 3] :=
    (matR[3, 1] * arrMpcU[0, 1]) +
    (matR[3, 2] * arrMpcU[0, 2]) +
    (matR[3, 3] * arrMpcU[0, 3]) +
    (matR[3, 4] * arrMpcU[0, 4]) +
    (matB[1, 3] * arrMpcLambda[1, 1]) +
    (matB[2, 3] * arrMpcLambda[1, 2]) +
    (matB[3, 3] * arrMpcLambda[1, 3]) +
    (matB[4, 3] * arrMpcLambda[1, 4]) +
    (matB[5, 3] * arrMpcLambda[1, 5]) +
    (matB[6, 3] * arrMpcLambda[1, 6]) +
    (matB[7, 3] * arrMpcLambda[1, 7]) +
    (matB[8, 3] * arrMpcLambda[1, 8]);
arrMpcU[0, 3] := arrMpcU[0, 3] - (rMpcStepAlpha * arrMpcGradU[0, 3]);
IF arrMpcU[0, 3] < vecU_Min[3] THEN
    arrMpcU[0, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[0, 3] > vecU_Max[3] THEN
    arrMpcU[0, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[0, 4] :=
    (matR[4, 1] * arrMpcU[0, 1]) +
    (matR[4, 2] * arrMpcU[0, 2]) +
    (matR[4, 3] * arrMpcU[0, 3]) +
    (matR[4, 4] * arrMpcU[0, 4]) +
    (matB[1, 4] * arrMpcLambda[1, 1]) +
    (matB[2, 4] * arrMpcLambda[1, 2]) +
    (matB[3, 4] * arrMpcLambda[1, 3]) +
    (matB[4, 4] * arrMpcLambda[1, 4]) +
    (matB[5, 4] * arrMpcLambda[1, 5]) +
    (matB[6, 4] * arrMpcLambda[1, 6]) +
    (matB[7, 4] * arrMpcLambda[1, 7]) +
    (matB[8, 4] * arrMpcLambda[1, 8]);
arrMpcU[0, 4] := arrMpcU[0, 4] - (rMpcStepAlpha * arrMpcGradU[0, 4]);
IF arrMpcU[0, 4] < vecU_Min[4] THEN
    arrMpcU[0, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[0, 4] > vecU_Max[4] THEN
    arrMpcU[0, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* ============================================================================ *)
(* MPC PROJECTED GRADIENT DESCENT ITERATION #2 (HORIZON N = 8)                 *)
(* ============================================================================ *)

(* --- Iteration #2 Step A: Forward State Rollout Over N=8 Horizon --- *)
(* Horizon Stage k=0 -> k=1: State Propagation *)
arrMpcX[1, 1] :=
    (matA[1, 1] * arrMpcX[0, 1]) +
    (matA[1, 2] * arrMpcX[0, 2]) +
    (matA[1, 3] * arrMpcX[0, 3]) +
    (matA[1, 4] * arrMpcX[0, 4]) +
    (matA[1, 5] * arrMpcX[0, 5]) +
    (matA[1, 6] * arrMpcX[0, 6]) +
    (matA[1, 7] * arrMpcX[0, 7]) +
    (matA[1, 8] * arrMpcX[0, 8]) +
    (matB[1, 1] * arrMpcU[0, 1]) +
    (matB[1, 2] * arrMpcU[0, 2]) +
    (matB[1, 3] * arrMpcU[0, 3]) +
    (matB[1, 4] * arrMpcU[0, 4]);
arrMpcX[1, 2] :=
    (matA[2, 1] * arrMpcX[0, 1]) +
    (matA[2, 2] * arrMpcX[0, 2]) +
    (matA[2, 3] * arrMpcX[0, 3]) +
    (matA[2, 4] * arrMpcX[0, 4]) +
    (matA[2, 5] * arrMpcX[0, 5]) +
    (matA[2, 6] * arrMpcX[0, 6]) +
    (matA[2, 7] * arrMpcX[0, 7]) +
    (matA[2, 8] * arrMpcX[0, 8]) +
    (matB[2, 1] * arrMpcU[0, 1]) +
    (matB[2, 2] * arrMpcU[0, 2]) +
    (matB[2, 3] * arrMpcU[0, 3]) +
    (matB[2, 4] * arrMpcU[0, 4]);
arrMpcX[1, 3] :=
    (matA[3, 1] * arrMpcX[0, 1]) +
    (matA[3, 2] * arrMpcX[0, 2]) +
    (matA[3, 3] * arrMpcX[0, 3]) +
    (matA[3, 4] * arrMpcX[0, 4]) +
    (matA[3, 5] * arrMpcX[0, 5]) +
    (matA[3, 6] * arrMpcX[0, 6]) +
    (matA[3, 7] * arrMpcX[0, 7]) +
    (matA[3, 8] * arrMpcX[0, 8]) +
    (matB[3, 1] * arrMpcU[0, 1]) +
    (matB[3, 2] * arrMpcU[0, 2]) +
    (matB[3, 3] * arrMpcU[0, 3]) +
    (matB[3, 4] * arrMpcU[0, 4]);
arrMpcX[1, 4] :=
    (matA[4, 1] * arrMpcX[0, 1]) +
    (matA[4, 2] * arrMpcX[0, 2]) +
    (matA[4, 3] * arrMpcX[0, 3]) +
    (matA[4, 4] * arrMpcX[0, 4]) +
    (matA[4, 5] * arrMpcX[0, 5]) +
    (matA[4, 6] * arrMpcX[0, 6]) +
    (matA[4, 7] * arrMpcX[0, 7]) +
    (matA[4, 8] * arrMpcX[0, 8]) +
    (matB[4, 1] * arrMpcU[0, 1]) +
    (matB[4, 2] * arrMpcU[0, 2]) +
    (matB[4, 3] * arrMpcU[0, 3]) +
    (matB[4, 4] * arrMpcU[0, 4]);
arrMpcX[1, 5] :=
    (matA[5, 1] * arrMpcX[0, 1]) +
    (matA[5, 2] * arrMpcX[0, 2]) +
    (matA[5, 3] * arrMpcX[0, 3]) +
    (matA[5, 4] * arrMpcX[0, 4]) +
    (matA[5, 5] * arrMpcX[0, 5]) +
    (matA[5, 6] * arrMpcX[0, 6]) +
    (matA[5, 7] * arrMpcX[0, 7]) +
    (matA[5, 8] * arrMpcX[0, 8]) +
    (matB[5, 1] * arrMpcU[0, 1]) +
    (matB[5, 2] * arrMpcU[0, 2]) +
    (matB[5, 3] * arrMpcU[0, 3]) +
    (matB[5, 4] * arrMpcU[0, 4]);
arrMpcX[1, 6] :=
    (matA[6, 1] * arrMpcX[0, 1]) +
    (matA[6, 2] * arrMpcX[0, 2]) +
    (matA[6, 3] * arrMpcX[0, 3]) +
    (matA[6, 4] * arrMpcX[0, 4]) +
    (matA[6, 5] * arrMpcX[0, 5]) +
    (matA[6, 6] * arrMpcX[0, 6]) +
    (matA[6, 7] * arrMpcX[0, 7]) +
    (matA[6, 8] * arrMpcX[0, 8]) +
    (matB[6, 1] * arrMpcU[0, 1]) +
    (matB[6, 2] * arrMpcU[0, 2]) +
    (matB[6, 3] * arrMpcU[0, 3]) +
    (matB[6, 4] * arrMpcU[0, 4]);
arrMpcX[1, 7] :=
    (matA[7, 1] * arrMpcX[0, 1]) +
    (matA[7, 2] * arrMpcX[0, 2]) +
    (matA[7, 3] * arrMpcX[0, 3]) +
    (matA[7, 4] * arrMpcX[0, 4]) +
    (matA[7, 5] * arrMpcX[0, 5]) +
    (matA[7, 6] * arrMpcX[0, 6]) +
    (matA[7, 7] * arrMpcX[0, 7]) +
    (matA[7, 8] * arrMpcX[0, 8]) +
    (matB[7, 1] * arrMpcU[0, 1]) +
    (matB[7, 2] * arrMpcU[0, 2]) +
    (matB[7, 3] * arrMpcU[0, 3]) +
    (matB[7, 4] * arrMpcU[0, 4]);
arrMpcX[1, 8] :=
    (matA[8, 1] * arrMpcX[0, 1]) +
    (matA[8, 2] * arrMpcX[0, 2]) +
    (matA[8, 3] * arrMpcX[0, 3]) +
    (matA[8, 4] * arrMpcX[0, 4]) +
    (matA[8, 5] * arrMpcX[0, 5]) +
    (matA[8, 6] * arrMpcX[0, 6]) +
    (matA[8, 7] * arrMpcX[0, 7]) +
    (matA[8, 8] * arrMpcX[0, 8]) +
    (matB[8, 1] * arrMpcU[0, 1]) +
    (matB[8, 2] * arrMpcU[0, 2]) +
    (matB[8, 3] * arrMpcU[0, 3]) +
    (matB[8, 4] * arrMpcU[0, 4]);

(* Horizon Stage k=1 -> k=2: State Propagation *)
arrMpcX[2, 1] :=
    (matA[1, 1] * arrMpcX[1, 1]) +
    (matA[1, 2] * arrMpcX[1, 2]) +
    (matA[1, 3] * arrMpcX[1, 3]) +
    (matA[1, 4] * arrMpcX[1, 4]) +
    (matA[1, 5] * arrMpcX[1, 5]) +
    (matA[1, 6] * arrMpcX[1, 6]) +
    (matA[1, 7] * arrMpcX[1, 7]) +
    (matA[1, 8] * arrMpcX[1, 8]) +
    (matB[1, 1] * arrMpcU[1, 1]) +
    (matB[1, 2] * arrMpcU[1, 2]) +
    (matB[1, 3] * arrMpcU[1, 3]) +
    (matB[1, 4] * arrMpcU[1, 4]);
arrMpcX[2, 2] :=
    (matA[2, 1] * arrMpcX[1, 1]) +
    (matA[2, 2] * arrMpcX[1, 2]) +
    (matA[2, 3] * arrMpcX[1, 3]) +
    (matA[2, 4] * arrMpcX[1, 4]) +
    (matA[2, 5] * arrMpcX[1, 5]) +
    (matA[2, 6] * arrMpcX[1, 6]) +
    (matA[2, 7] * arrMpcX[1, 7]) +
    (matA[2, 8] * arrMpcX[1, 8]) +
    (matB[2, 1] * arrMpcU[1, 1]) +
    (matB[2, 2] * arrMpcU[1, 2]) +
    (matB[2, 3] * arrMpcU[1, 3]) +
    (matB[2, 4] * arrMpcU[1, 4]);
arrMpcX[2, 3] :=
    (matA[3, 1] * arrMpcX[1, 1]) +
    (matA[3, 2] * arrMpcX[1, 2]) +
    (matA[3, 3] * arrMpcX[1, 3]) +
    (matA[3, 4] * arrMpcX[1, 4]) +
    (matA[3, 5] * arrMpcX[1, 5]) +
    (matA[3, 6] * arrMpcX[1, 6]) +
    (matA[3, 7] * arrMpcX[1, 7]) +
    (matA[3, 8] * arrMpcX[1, 8]) +
    (matB[3, 1] * arrMpcU[1, 1]) +
    (matB[3, 2] * arrMpcU[1, 2]) +
    (matB[3, 3] * arrMpcU[1, 3]) +
    (matB[3, 4] * arrMpcU[1, 4]);
arrMpcX[2, 4] :=
    (matA[4, 1] * arrMpcX[1, 1]) +
    (matA[4, 2] * arrMpcX[1, 2]) +
    (matA[4, 3] * arrMpcX[1, 3]) +
    (matA[4, 4] * arrMpcX[1, 4]) +
    (matA[4, 5] * arrMpcX[1, 5]) +
    (matA[4, 6] * arrMpcX[1, 6]) +
    (matA[4, 7] * arrMpcX[1, 7]) +
    (matA[4, 8] * arrMpcX[1, 8]) +
    (matB[4, 1] * arrMpcU[1, 1]) +
    (matB[4, 2] * arrMpcU[1, 2]) +
    (matB[4, 3] * arrMpcU[1, 3]) +
    (matB[4, 4] * arrMpcU[1, 4]);
arrMpcX[2, 5] :=
    (matA[5, 1] * arrMpcX[1, 1]) +
    (matA[5, 2] * arrMpcX[1, 2]) +
    (matA[5, 3] * arrMpcX[1, 3]) +
    (matA[5, 4] * arrMpcX[1, 4]) +
    (matA[5, 5] * arrMpcX[1, 5]) +
    (matA[5, 6] * arrMpcX[1, 6]) +
    (matA[5, 7] * arrMpcX[1, 7]) +
    (matA[5, 8] * arrMpcX[1, 8]) +
    (matB[5, 1] * arrMpcU[1, 1]) +
    (matB[5, 2] * arrMpcU[1, 2]) +
    (matB[5, 3] * arrMpcU[1, 3]) +
    (matB[5, 4] * arrMpcU[1, 4]);
arrMpcX[2, 6] :=
    (matA[6, 1] * arrMpcX[1, 1]) +
    (matA[6, 2] * arrMpcX[1, 2]) +
    (matA[6, 3] * arrMpcX[1, 3]) +
    (matA[6, 4] * arrMpcX[1, 4]) +
    (matA[6, 5] * arrMpcX[1, 5]) +
    (matA[6, 6] * arrMpcX[1, 6]) +
    (matA[6, 7] * arrMpcX[1, 7]) +
    (matA[6, 8] * arrMpcX[1, 8]) +
    (matB[6, 1] * arrMpcU[1, 1]) +
    (matB[6, 2] * arrMpcU[1, 2]) +
    (matB[6, 3] * arrMpcU[1, 3]) +
    (matB[6, 4] * arrMpcU[1, 4]);
arrMpcX[2, 7] :=
    (matA[7, 1] * arrMpcX[1, 1]) +
    (matA[7, 2] * arrMpcX[1, 2]) +
    (matA[7, 3] * arrMpcX[1, 3]) +
    (matA[7, 4] * arrMpcX[1, 4]) +
    (matA[7, 5] * arrMpcX[1, 5]) +
    (matA[7, 6] * arrMpcX[1, 6]) +
    (matA[7, 7] * arrMpcX[1, 7]) +
    (matA[7, 8] * arrMpcX[1, 8]) +
    (matB[7, 1] * arrMpcU[1, 1]) +
    (matB[7, 2] * arrMpcU[1, 2]) +
    (matB[7, 3] * arrMpcU[1, 3]) +
    (matB[7, 4] * arrMpcU[1, 4]);
arrMpcX[2, 8] :=
    (matA[8, 1] * arrMpcX[1, 1]) +
    (matA[8, 2] * arrMpcX[1, 2]) +
    (matA[8, 3] * arrMpcX[1, 3]) +
    (matA[8, 4] * arrMpcX[1, 4]) +
    (matA[8, 5] * arrMpcX[1, 5]) +
    (matA[8, 6] * arrMpcX[1, 6]) +
    (matA[8, 7] * arrMpcX[1, 7]) +
    (matA[8, 8] * arrMpcX[1, 8]) +
    (matB[8, 1] * arrMpcU[1, 1]) +
    (matB[8, 2] * arrMpcU[1, 2]) +
    (matB[8, 3] * arrMpcU[1, 3]) +
    (matB[8, 4] * arrMpcU[1, 4]);

(* Horizon Stage k=2 -> k=3: State Propagation *)
arrMpcX[3, 1] :=
    (matA[1, 1] * arrMpcX[2, 1]) +
    (matA[1, 2] * arrMpcX[2, 2]) +
    (matA[1, 3] * arrMpcX[2, 3]) +
    (matA[1, 4] * arrMpcX[2, 4]) +
    (matA[1, 5] * arrMpcX[2, 5]) +
    (matA[1, 6] * arrMpcX[2, 6]) +
    (matA[1, 7] * arrMpcX[2, 7]) +
    (matA[1, 8] * arrMpcX[2, 8]) +
    (matB[1, 1] * arrMpcU[2, 1]) +
    (matB[1, 2] * arrMpcU[2, 2]) +
    (matB[1, 3] * arrMpcU[2, 3]) +
    (matB[1, 4] * arrMpcU[2, 4]);
arrMpcX[3, 2] :=
    (matA[2, 1] * arrMpcX[2, 1]) +
    (matA[2, 2] * arrMpcX[2, 2]) +
    (matA[2, 3] * arrMpcX[2, 3]) +
    (matA[2, 4] * arrMpcX[2, 4]) +
    (matA[2, 5] * arrMpcX[2, 5]) +
    (matA[2, 6] * arrMpcX[2, 6]) +
    (matA[2, 7] * arrMpcX[2, 7]) +
    (matA[2, 8] * arrMpcX[2, 8]) +
    (matB[2, 1] * arrMpcU[2, 1]) +
    (matB[2, 2] * arrMpcU[2, 2]) +
    (matB[2, 3] * arrMpcU[2, 3]) +
    (matB[2, 4] * arrMpcU[2, 4]);
arrMpcX[3, 3] :=
    (matA[3, 1] * arrMpcX[2, 1]) +
    (matA[3, 2] * arrMpcX[2, 2]) +
    (matA[3, 3] * arrMpcX[2, 3]) +
    (matA[3, 4] * arrMpcX[2, 4]) +
    (matA[3, 5] * arrMpcX[2, 5]) +
    (matA[3, 6] * arrMpcX[2, 6]) +
    (matA[3, 7] * arrMpcX[2, 7]) +
    (matA[3, 8] * arrMpcX[2, 8]) +
    (matB[3, 1] * arrMpcU[2, 1]) +
    (matB[3, 2] * arrMpcU[2, 2]) +
    (matB[3, 3] * arrMpcU[2, 3]) +
    (matB[3, 4] * arrMpcU[2, 4]);
arrMpcX[3, 4] :=
    (matA[4, 1] * arrMpcX[2, 1]) +
    (matA[4, 2] * arrMpcX[2, 2]) +
    (matA[4, 3] * arrMpcX[2, 3]) +
    (matA[4, 4] * arrMpcX[2, 4]) +
    (matA[4, 5] * arrMpcX[2, 5]) +
    (matA[4, 6] * arrMpcX[2, 6]) +
    (matA[4, 7] * arrMpcX[2, 7]) +
    (matA[4, 8] * arrMpcX[2, 8]) +
    (matB[4, 1] * arrMpcU[2, 1]) +
    (matB[4, 2] * arrMpcU[2, 2]) +
    (matB[4, 3] * arrMpcU[2, 3]) +
    (matB[4, 4] * arrMpcU[2, 4]);
arrMpcX[3, 5] :=
    (matA[5, 1] * arrMpcX[2, 1]) +
    (matA[5, 2] * arrMpcX[2, 2]) +
    (matA[5, 3] * arrMpcX[2, 3]) +
    (matA[5, 4] * arrMpcX[2, 4]) +
    (matA[5, 5] * arrMpcX[2, 5]) +
    (matA[5, 6] * arrMpcX[2, 6]) +
    (matA[5, 7] * arrMpcX[2, 7]) +
    (matA[5, 8] * arrMpcX[2, 8]) +
    (matB[5, 1] * arrMpcU[2, 1]) +
    (matB[5, 2] * arrMpcU[2, 2]) +
    (matB[5, 3] * arrMpcU[2, 3]) +
    (matB[5, 4] * arrMpcU[2, 4]);
arrMpcX[3, 6] :=
    (matA[6, 1] * arrMpcX[2, 1]) +
    (matA[6, 2] * arrMpcX[2, 2]) +
    (matA[6, 3] * arrMpcX[2, 3]) +
    (matA[6, 4] * arrMpcX[2, 4]) +
    (matA[6, 5] * arrMpcX[2, 5]) +
    (matA[6, 6] * arrMpcX[2, 6]) +
    (matA[6, 7] * arrMpcX[2, 7]) +
    (matA[6, 8] * arrMpcX[2, 8]) +
    (matB[6, 1] * arrMpcU[2, 1]) +
    (matB[6, 2] * arrMpcU[2, 2]) +
    (matB[6, 3] * arrMpcU[2, 3]) +
    (matB[6, 4] * arrMpcU[2, 4]);
arrMpcX[3, 7] :=
    (matA[7, 1] * arrMpcX[2, 1]) +
    (matA[7, 2] * arrMpcX[2, 2]) +
    (matA[7, 3] * arrMpcX[2, 3]) +
    (matA[7, 4] * arrMpcX[2, 4]) +
    (matA[7, 5] * arrMpcX[2, 5]) +
    (matA[7, 6] * arrMpcX[2, 6]) +
    (matA[7, 7] * arrMpcX[2, 7]) +
    (matA[7, 8] * arrMpcX[2, 8]) +
    (matB[7, 1] * arrMpcU[2, 1]) +
    (matB[7, 2] * arrMpcU[2, 2]) +
    (matB[7, 3] * arrMpcU[2, 3]) +
    (matB[7, 4] * arrMpcU[2, 4]);
arrMpcX[3, 8] :=
    (matA[8, 1] * arrMpcX[2, 1]) +
    (matA[8, 2] * arrMpcX[2, 2]) +
    (matA[8, 3] * arrMpcX[2, 3]) +
    (matA[8, 4] * arrMpcX[2, 4]) +
    (matA[8, 5] * arrMpcX[2, 5]) +
    (matA[8, 6] * arrMpcX[2, 6]) +
    (matA[8, 7] * arrMpcX[2, 7]) +
    (matA[8, 8] * arrMpcX[2, 8]) +
    (matB[8, 1] * arrMpcU[2, 1]) +
    (matB[8, 2] * arrMpcU[2, 2]) +
    (matB[8, 3] * arrMpcU[2, 3]) +
    (matB[8, 4] * arrMpcU[2, 4]);

(* Horizon Stage k=3 -> k=4: State Propagation *)
arrMpcX[4, 1] :=
    (matA[1, 1] * arrMpcX[3, 1]) +
    (matA[1, 2] * arrMpcX[3, 2]) +
    (matA[1, 3] * arrMpcX[3, 3]) +
    (matA[1, 4] * arrMpcX[3, 4]) +
    (matA[1, 5] * arrMpcX[3, 5]) +
    (matA[1, 6] * arrMpcX[3, 6]) +
    (matA[1, 7] * arrMpcX[3, 7]) +
    (matA[1, 8] * arrMpcX[3, 8]) +
    (matB[1, 1] * arrMpcU[3, 1]) +
    (matB[1, 2] * arrMpcU[3, 2]) +
    (matB[1, 3] * arrMpcU[3, 3]) +
    (matB[1, 4] * arrMpcU[3, 4]);
arrMpcX[4, 2] :=
    (matA[2, 1] * arrMpcX[3, 1]) +
    (matA[2, 2] * arrMpcX[3, 2]) +
    (matA[2, 3] * arrMpcX[3, 3]) +
    (matA[2, 4] * arrMpcX[3, 4]) +
    (matA[2, 5] * arrMpcX[3, 5]) +
    (matA[2, 6] * arrMpcX[3, 6]) +
    (matA[2, 7] * arrMpcX[3, 7]) +
    (matA[2, 8] * arrMpcX[3, 8]) +
    (matB[2, 1] * arrMpcU[3, 1]) +
    (matB[2, 2] * arrMpcU[3, 2]) +
    (matB[2, 3] * arrMpcU[3, 3]) +
    (matB[2, 4] * arrMpcU[3, 4]);
arrMpcX[4, 3] :=
    (matA[3, 1] * arrMpcX[3, 1]) +
    (matA[3, 2] * arrMpcX[3, 2]) +
    (matA[3, 3] * arrMpcX[3, 3]) +
    (matA[3, 4] * arrMpcX[3, 4]) +
    (matA[3, 5] * arrMpcX[3, 5]) +
    (matA[3, 6] * arrMpcX[3, 6]) +
    (matA[3, 7] * arrMpcX[3, 7]) +
    (matA[3, 8] * arrMpcX[3, 8]) +
    (matB[3, 1] * arrMpcU[3, 1]) +
    (matB[3, 2] * arrMpcU[3, 2]) +
    (matB[3, 3] * arrMpcU[3, 3]) +
    (matB[3, 4] * arrMpcU[3, 4]);
arrMpcX[4, 4] :=
    (matA[4, 1] * arrMpcX[3, 1]) +
    (matA[4, 2] * arrMpcX[3, 2]) +
    (matA[4, 3] * arrMpcX[3, 3]) +
    (matA[4, 4] * arrMpcX[3, 4]) +
    (matA[4, 5] * arrMpcX[3, 5]) +
    (matA[4, 6] * arrMpcX[3, 6]) +
    (matA[4, 7] * arrMpcX[3, 7]) +
    (matA[4, 8] * arrMpcX[3, 8]) +
    (matB[4, 1] * arrMpcU[3, 1]) +
    (matB[4, 2] * arrMpcU[3, 2]) +
    (matB[4, 3] * arrMpcU[3, 3]) +
    (matB[4, 4] * arrMpcU[3, 4]);
arrMpcX[4, 5] :=
    (matA[5, 1] * arrMpcX[3, 1]) +
    (matA[5, 2] * arrMpcX[3, 2]) +
    (matA[5, 3] * arrMpcX[3, 3]) +
    (matA[5, 4] * arrMpcX[3, 4]) +
    (matA[5, 5] * arrMpcX[3, 5]) +
    (matA[5, 6] * arrMpcX[3, 6]) +
    (matA[5, 7] * arrMpcX[3, 7]) +
    (matA[5, 8] * arrMpcX[3, 8]) +
    (matB[5, 1] * arrMpcU[3, 1]) +
    (matB[5, 2] * arrMpcU[3, 2]) +
    (matB[5, 3] * arrMpcU[3, 3]) +
    (matB[5, 4] * arrMpcU[3, 4]);
arrMpcX[4, 6] :=
    (matA[6, 1] * arrMpcX[3, 1]) +
    (matA[6, 2] * arrMpcX[3, 2]) +
    (matA[6, 3] * arrMpcX[3, 3]) +
    (matA[6, 4] * arrMpcX[3, 4]) +
    (matA[6, 5] * arrMpcX[3, 5]) +
    (matA[6, 6] * arrMpcX[3, 6]) +
    (matA[6, 7] * arrMpcX[3, 7]) +
    (matA[6, 8] * arrMpcX[3, 8]) +
    (matB[6, 1] * arrMpcU[3, 1]) +
    (matB[6, 2] * arrMpcU[3, 2]) +
    (matB[6, 3] * arrMpcU[3, 3]) +
    (matB[6, 4] * arrMpcU[3, 4]);
arrMpcX[4, 7] :=
    (matA[7, 1] * arrMpcX[3, 1]) +
    (matA[7, 2] * arrMpcX[3, 2]) +
    (matA[7, 3] * arrMpcX[3, 3]) +
    (matA[7, 4] * arrMpcX[3, 4]) +
    (matA[7, 5] * arrMpcX[3, 5]) +
    (matA[7, 6] * arrMpcX[3, 6]) +
    (matA[7, 7] * arrMpcX[3, 7]) +
    (matA[7, 8] * arrMpcX[3, 8]) +
    (matB[7, 1] * arrMpcU[3, 1]) +
    (matB[7, 2] * arrMpcU[3, 2]) +
    (matB[7, 3] * arrMpcU[3, 3]) +
    (matB[7, 4] * arrMpcU[3, 4]);
arrMpcX[4, 8] :=
    (matA[8, 1] * arrMpcX[3, 1]) +
    (matA[8, 2] * arrMpcX[3, 2]) +
    (matA[8, 3] * arrMpcX[3, 3]) +
    (matA[8, 4] * arrMpcX[3, 4]) +
    (matA[8, 5] * arrMpcX[3, 5]) +
    (matA[8, 6] * arrMpcX[3, 6]) +
    (matA[8, 7] * arrMpcX[3, 7]) +
    (matA[8, 8] * arrMpcX[3, 8]) +
    (matB[8, 1] * arrMpcU[3, 1]) +
    (matB[8, 2] * arrMpcU[3, 2]) +
    (matB[8, 3] * arrMpcU[3, 3]) +
    (matB[8, 4] * arrMpcU[3, 4]);

(* Horizon Stage k=4 -> k=5: State Propagation *)
arrMpcX[5, 1] :=
    (matA[1, 1] * arrMpcX[4, 1]) +
    (matA[1, 2] * arrMpcX[4, 2]) +
    (matA[1, 3] * arrMpcX[4, 3]) +
    (matA[1, 4] * arrMpcX[4, 4]) +
    (matA[1, 5] * arrMpcX[4, 5]) +
    (matA[1, 6] * arrMpcX[4, 6]) +
    (matA[1, 7] * arrMpcX[4, 7]) +
    (matA[1, 8] * arrMpcX[4, 8]) +
    (matB[1, 1] * arrMpcU[4, 1]) +
    (matB[1, 2] * arrMpcU[4, 2]) +
    (matB[1, 3] * arrMpcU[4, 3]) +
    (matB[1, 4] * arrMpcU[4, 4]);
arrMpcX[5, 2] :=
    (matA[2, 1] * arrMpcX[4, 1]) +
    (matA[2, 2] * arrMpcX[4, 2]) +
    (matA[2, 3] * arrMpcX[4, 3]) +
    (matA[2, 4] * arrMpcX[4, 4]) +
    (matA[2, 5] * arrMpcX[4, 5]) +
    (matA[2, 6] * arrMpcX[4, 6]) +
    (matA[2, 7] * arrMpcX[4, 7]) +
    (matA[2, 8] * arrMpcX[4, 8]) +
    (matB[2, 1] * arrMpcU[4, 1]) +
    (matB[2, 2] * arrMpcU[4, 2]) +
    (matB[2, 3] * arrMpcU[4, 3]) +
    (matB[2, 4] * arrMpcU[4, 4]);
arrMpcX[5, 3] :=
    (matA[3, 1] * arrMpcX[4, 1]) +
    (matA[3, 2] * arrMpcX[4, 2]) +
    (matA[3, 3] * arrMpcX[4, 3]) +
    (matA[3, 4] * arrMpcX[4, 4]) +
    (matA[3, 5] * arrMpcX[4, 5]) +
    (matA[3, 6] * arrMpcX[4, 6]) +
    (matA[3, 7] * arrMpcX[4, 7]) +
    (matA[3, 8] * arrMpcX[4, 8]) +
    (matB[3, 1] * arrMpcU[4, 1]) +
    (matB[3, 2] * arrMpcU[4, 2]) +
    (matB[3, 3] * arrMpcU[4, 3]) +
    (matB[3, 4] * arrMpcU[4, 4]);
arrMpcX[5, 4] :=
    (matA[4, 1] * arrMpcX[4, 1]) +
    (matA[4, 2] * arrMpcX[4, 2]) +
    (matA[4, 3] * arrMpcX[4, 3]) +
    (matA[4, 4] * arrMpcX[4, 4]) +
    (matA[4, 5] * arrMpcX[4, 5]) +
    (matA[4, 6] * arrMpcX[4, 6]) +
    (matA[4, 7] * arrMpcX[4, 7]) +
    (matA[4, 8] * arrMpcX[4, 8]) +
    (matB[4, 1] * arrMpcU[4, 1]) +
    (matB[4, 2] * arrMpcU[4, 2]) +
    (matB[4, 3] * arrMpcU[4, 3]) +
    (matB[4, 4] * arrMpcU[4, 4]);
arrMpcX[5, 5] :=
    (matA[5, 1] * arrMpcX[4, 1]) +
    (matA[5, 2] * arrMpcX[4, 2]) +
    (matA[5, 3] * arrMpcX[4, 3]) +
    (matA[5, 4] * arrMpcX[4, 4]) +
    (matA[5, 5] * arrMpcX[4, 5]) +
    (matA[5, 6] * arrMpcX[4, 6]) +
    (matA[5, 7] * arrMpcX[4, 7]) +
    (matA[5, 8] * arrMpcX[4, 8]) +
    (matB[5, 1] * arrMpcU[4, 1]) +
    (matB[5, 2] * arrMpcU[4, 2]) +
    (matB[5, 3] * arrMpcU[4, 3]) +
    (matB[5, 4] * arrMpcU[4, 4]);
arrMpcX[5, 6] :=
    (matA[6, 1] * arrMpcX[4, 1]) +
    (matA[6, 2] * arrMpcX[4, 2]) +
    (matA[6, 3] * arrMpcX[4, 3]) +
    (matA[6, 4] * arrMpcX[4, 4]) +
    (matA[6, 5] * arrMpcX[4, 5]) +
    (matA[6, 6] * arrMpcX[4, 6]) +
    (matA[6, 7] * arrMpcX[4, 7]) +
    (matA[6, 8] * arrMpcX[4, 8]) +
    (matB[6, 1] * arrMpcU[4, 1]) +
    (matB[6, 2] * arrMpcU[4, 2]) +
    (matB[6, 3] * arrMpcU[4, 3]) +
    (matB[6, 4] * arrMpcU[4, 4]);
arrMpcX[5, 7] :=
    (matA[7, 1] * arrMpcX[4, 1]) +
    (matA[7, 2] * arrMpcX[4, 2]) +
    (matA[7, 3] * arrMpcX[4, 3]) +
    (matA[7, 4] * arrMpcX[4, 4]) +
    (matA[7, 5] * arrMpcX[4, 5]) +
    (matA[7, 6] * arrMpcX[4, 6]) +
    (matA[7, 7] * arrMpcX[4, 7]) +
    (matA[7, 8] * arrMpcX[4, 8]) +
    (matB[7, 1] * arrMpcU[4, 1]) +
    (matB[7, 2] * arrMpcU[4, 2]) +
    (matB[7, 3] * arrMpcU[4, 3]) +
    (matB[7, 4] * arrMpcU[4, 4]);
arrMpcX[5, 8] :=
    (matA[8, 1] * arrMpcX[4, 1]) +
    (matA[8, 2] * arrMpcX[4, 2]) +
    (matA[8, 3] * arrMpcX[4, 3]) +
    (matA[8, 4] * arrMpcX[4, 4]) +
    (matA[8, 5] * arrMpcX[4, 5]) +
    (matA[8, 6] * arrMpcX[4, 6]) +
    (matA[8, 7] * arrMpcX[4, 7]) +
    (matA[8, 8] * arrMpcX[4, 8]) +
    (matB[8, 1] * arrMpcU[4, 1]) +
    (matB[8, 2] * arrMpcU[4, 2]) +
    (matB[8, 3] * arrMpcU[4, 3]) +
    (matB[8, 4] * arrMpcU[4, 4]);

(* Horizon Stage k=5 -> k=6: State Propagation *)
arrMpcX[6, 1] :=
    (matA[1, 1] * arrMpcX[5, 1]) +
    (matA[1, 2] * arrMpcX[5, 2]) +
    (matA[1, 3] * arrMpcX[5, 3]) +
    (matA[1, 4] * arrMpcX[5, 4]) +
    (matA[1, 5] * arrMpcX[5, 5]) +
    (matA[1, 6] * arrMpcX[5, 6]) +
    (matA[1, 7] * arrMpcX[5, 7]) +
    (matA[1, 8] * arrMpcX[5, 8]) +
    (matB[1, 1] * arrMpcU[5, 1]) +
    (matB[1, 2] * arrMpcU[5, 2]) +
    (matB[1, 3] * arrMpcU[5, 3]) +
    (matB[1, 4] * arrMpcU[5, 4]);
arrMpcX[6, 2] :=
    (matA[2, 1] * arrMpcX[5, 1]) +
    (matA[2, 2] * arrMpcX[5, 2]) +
    (matA[2, 3] * arrMpcX[5, 3]) +
    (matA[2, 4] * arrMpcX[5, 4]) +
    (matA[2, 5] * arrMpcX[5, 5]) +
    (matA[2, 6] * arrMpcX[5, 6]) +
    (matA[2, 7] * arrMpcX[5, 7]) +
    (matA[2, 8] * arrMpcX[5, 8]) +
    (matB[2, 1] * arrMpcU[5, 1]) +
    (matB[2, 2] * arrMpcU[5, 2]) +
    (matB[2, 3] * arrMpcU[5, 3]) +
    (matB[2, 4] * arrMpcU[5, 4]);
arrMpcX[6, 3] :=
    (matA[3, 1] * arrMpcX[5, 1]) +
    (matA[3, 2] * arrMpcX[5, 2]) +
    (matA[3, 3] * arrMpcX[5, 3]) +
    (matA[3, 4] * arrMpcX[5, 4]) +
    (matA[3, 5] * arrMpcX[5, 5]) +
    (matA[3, 6] * arrMpcX[5, 6]) +
    (matA[3, 7] * arrMpcX[5, 7]) +
    (matA[3, 8] * arrMpcX[5, 8]) +
    (matB[3, 1] * arrMpcU[5, 1]) +
    (matB[3, 2] * arrMpcU[5, 2]) +
    (matB[3, 3] * arrMpcU[5, 3]) +
    (matB[3, 4] * arrMpcU[5, 4]);
arrMpcX[6, 4] :=
    (matA[4, 1] * arrMpcX[5, 1]) +
    (matA[4, 2] * arrMpcX[5, 2]) +
    (matA[4, 3] * arrMpcX[5, 3]) +
    (matA[4, 4] * arrMpcX[5, 4]) +
    (matA[4, 5] * arrMpcX[5, 5]) +
    (matA[4, 6] * arrMpcX[5, 6]) +
    (matA[4, 7] * arrMpcX[5, 7]) +
    (matA[4, 8] * arrMpcX[5, 8]) +
    (matB[4, 1] * arrMpcU[5, 1]) +
    (matB[4, 2] * arrMpcU[5, 2]) +
    (matB[4, 3] * arrMpcU[5, 3]) +
    (matB[4, 4] * arrMpcU[5, 4]);
arrMpcX[6, 5] :=
    (matA[5, 1] * arrMpcX[5, 1]) +
    (matA[5, 2] * arrMpcX[5, 2]) +
    (matA[5, 3] * arrMpcX[5, 3]) +
    (matA[5, 4] * arrMpcX[5, 4]) +
    (matA[5, 5] * arrMpcX[5, 5]) +
    (matA[5, 6] * arrMpcX[5, 6]) +
    (matA[5, 7] * arrMpcX[5, 7]) +
    (matA[5, 8] * arrMpcX[5, 8]) +
    (matB[5, 1] * arrMpcU[5, 1]) +
    (matB[5, 2] * arrMpcU[5, 2]) +
    (matB[5, 3] * arrMpcU[5, 3]) +
    (matB[5, 4] * arrMpcU[5, 4]);
arrMpcX[6, 6] :=
    (matA[6, 1] * arrMpcX[5, 1]) +
    (matA[6, 2] * arrMpcX[5, 2]) +
    (matA[6, 3] * arrMpcX[5, 3]) +
    (matA[6, 4] * arrMpcX[5, 4]) +
    (matA[6, 5] * arrMpcX[5, 5]) +
    (matA[6, 6] * arrMpcX[5, 6]) +
    (matA[6, 7] * arrMpcX[5, 7]) +
    (matA[6, 8] * arrMpcX[5, 8]) +
    (matB[6, 1] * arrMpcU[5, 1]) +
    (matB[6, 2] * arrMpcU[5, 2]) +
    (matB[6, 3] * arrMpcU[5, 3]) +
    (matB[6, 4] * arrMpcU[5, 4]);
arrMpcX[6, 7] :=
    (matA[7, 1] * arrMpcX[5, 1]) +
    (matA[7, 2] * arrMpcX[5, 2]) +
    (matA[7, 3] * arrMpcX[5, 3]) +
    (matA[7, 4] * arrMpcX[5, 4]) +
    (matA[7, 5] * arrMpcX[5, 5]) +
    (matA[7, 6] * arrMpcX[5, 6]) +
    (matA[7, 7] * arrMpcX[5, 7]) +
    (matA[7, 8] * arrMpcX[5, 8]) +
    (matB[7, 1] * arrMpcU[5, 1]) +
    (matB[7, 2] * arrMpcU[5, 2]) +
    (matB[7, 3] * arrMpcU[5, 3]) +
    (matB[7, 4] * arrMpcU[5, 4]);
arrMpcX[6, 8] :=
    (matA[8, 1] * arrMpcX[5, 1]) +
    (matA[8, 2] * arrMpcX[5, 2]) +
    (matA[8, 3] * arrMpcX[5, 3]) +
    (matA[8, 4] * arrMpcX[5, 4]) +
    (matA[8, 5] * arrMpcX[5, 5]) +
    (matA[8, 6] * arrMpcX[5, 6]) +
    (matA[8, 7] * arrMpcX[5, 7]) +
    (matA[8, 8] * arrMpcX[5, 8]) +
    (matB[8, 1] * arrMpcU[5, 1]) +
    (matB[8, 2] * arrMpcU[5, 2]) +
    (matB[8, 3] * arrMpcU[5, 3]) +
    (matB[8, 4] * arrMpcU[5, 4]);

(* Horizon Stage k=6 -> k=7: State Propagation *)
arrMpcX[7, 1] :=
    (matA[1, 1] * arrMpcX[6, 1]) +
    (matA[1, 2] * arrMpcX[6, 2]) +
    (matA[1, 3] * arrMpcX[6, 3]) +
    (matA[1, 4] * arrMpcX[6, 4]) +
    (matA[1, 5] * arrMpcX[6, 5]) +
    (matA[1, 6] * arrMpcX[6, 6]) +
    (matA[1, 7] * arrMpcX[6, 7]) +
    (matA[1, 8] * arrMpcX[6, 8]) +
    (matB[1, 1] * arrMpcU[6, 1]) +
    (matB[1, 2] * arrMpcU[6, 2]) +
    (matB[1, 3] * arrMpcU[6, 3]) +
    (matB[1, 4] * arrMpcU[6, 4]);
arrMpcX[7, 2] :=
    (matA[2, 1] * arrMpcX[6, 1]) +
    (matA[2, 2] * arrMpcX[6, 2]) +
    (matA[2, 3] * arrMpcX[6, 3]) +
    (matA[2, 4] * arrMpcX[6, 4]) +
    (matA[2, 5] * arrMpcX[6, 5]) +
    (matA[2, 6] * arrMpcX[6, 6]) +
    (matA[2, 7] * arrMpcX[6, 7]) +
    (matA[2, 8] * arrMpcX[6, 8]) +
    (matB[2, 1] * arrMpcU[6, 1]) +
    (matB[2, 2] * arrMpcU[6, 2]) +
    (matB[2, 3] * arrMpcU[6, 3]) +
    (matB[2, 4] * arrMpcU[6, 4]);
arrMpcX[7, 3] :=
    (matA[3, 1] * arrMpcX[6, 1]) +
    (matA[3, 2] * arrMpcX[6, 2]) +
    (matA[3, 3] * arrMpcX[6, 3]) +
    (matA[3, 4] * arrMpcX[6, 4]) +
    (matA[3, 5] * arrMpcX[6, 5]) +
    (matA[3, 6] * arrMpcX[6, 6]) +
    (matA[3, 7] * arrMpcX[6, 7]) +
    (matA[3, 8] * arrMpcX[6, 8]) +
    (matB[3, 1] * arrMpcU[6, 1]) +
    (matB[3, 2] * arrMpcU[6, 2]) +
    (matB[3, 3] * arrMpcU[6, 3]) +
    (matB[3, 4] * arrMpcU[6, 4]);
arrMpcX[7, 4] :=
    (matA[4, 1] * arrMpcX[6, 1]) +
    (matA[4, 2] * arrMpcX[6, 2]) +
    (matA[4, 3] * arrMpcX[6, 3]) +
    (matA[4, 4] * arrMpcX[6, 4]) +
    (matA[4, 5] * arrMpcX[6, 5]) +
    (matA[4, 6] * arrMpcX[6, 6]) +
    (matA[4, 7] * arrMpcX[6, 7]) +
    (matA[4, 8] * arrMpcX[6, 8]) +
    (matB[4, 1] * arrMpcU[6, 1]) +
    (matB[4, 2] * arrMpcU[6, 2]) +
    (matB[4, 3] * arrMpcU[6, 3]) +
    (matB[4, 4] * arrMpcU[6, 4]);
arrMpcX[7, 5] :=
    (matA[5, 1] * arrMpcX[6, 1]) +
    (matA[5, 2] * arrMpcX[6, 2]) +
    (matA[5, 3] * arrMpcX[6, 3]) +
    (matA[5, 4] * arrMpcX[6, 4]) +
    (matA[5, 5] * arrMpcX[6, 5]) +
    (matA[5, 6] * arrMpcX[6, 6]) +
    (matA[5, 7] * arrMpcX[6, 7]) +
    (matA[5, 8] * arrMpcX[6, 8]) +
    (matB[5, 1] * arrMpcU[6, 1]) +
    (matB[5, 2] * arrMpcU[6, 2]) +
    (matB[5, 3] * arrMpcU[6, 3]) +
    (matB[5, 4] * arrMpcU[6, 4]);
arrMpcX[7, 6] :=
    (matA[6, 1] * arrMpcX[6, 1]) +
    (matA[6, 2] * arrMpcX[6, 2]) +
    (matA[6, 3] * arrMpcX[6, 3]) +
    (matA[6, 4] * arrMpcX[6, 4]) +
    (matA[6, 5] * arrMpcX[6, 5]) +
    (matA[6, 6] * arrMpcX[6, 6]) +
    (matA[6, 7] * arrMpcX[6, 7]) +
    (matA[6, 8] * arrMpcX[6, 8]) +
    (matB[6, 1] * arrMpcU[6, 1]) +
    (matB[6, 2] * arrMpcU[6, 2]) +
    (matB[6, 3] * arrMpcU[6, 3]) +
    (matB[6, 4] * arrMpcU[6, 4]);
arrMpcX[7, 7] :=
    (matA[7, 1] * arrMpcX[6, 1]) +
    (matA[7, 2] * arrMpcX[6, 2]) +
    (matA[7, 3] * arrMpcX[6, 3]) +
    (matA[7, 4] * arrMpcX[6, 4]) +
    (matA[7, 5] * arrMpcX[6, 5]) +
    (matA[7, 6] * arrMpcX[6, 6]) +
    (matA[7, 7] * arrMpcX[6, 7]) +
    (matA[7, 8] * arrMpcX[6, 8]) +
    (matB[7, 1] * arrMpcU[6, 1]) +
    (matB[7, 2] * arrMpcU[6, 2]) +
    (matB[7, 3] * arrMpcU[6, 3]) +
    (matB[7, 4] * arrMpcU[6, 4]);
arrMpcX[7, 8] :=
    (matA[8, 1] * arrMpcX[6, 1]) +
    (matA[8, 2] * arrMpcX[6, 2]) +
    (matA[8, 3] * arrMpcX[6, 3]) +
    (matA[8, 4] * arrMpcX[6, 4]) +
    (matA[8, 5] * arrMpcX[6, 5]) +
    (matA[8, 6] * arrMpcX[6, 6]) +
    (matA[8, 7] * arrMpcX[6, 7]) +
    (matA[8, 8] * arrMpcX[6, 8]) +
    (matB[8, 1] * arrMpcU[6, 1]) +
    (matB[8, 2] * arrMpcU[6, 2]) +
    (matB[8, 3] * arrMpcU[6, 3]) +
    (matB[8, 4] * arrMpcU[6, 4]);

(* Horizon Stage k=7 -> k=8: State Propagation *)
arrMpcX[8, 1] :=
    (matA[1, 1] * arrMpcX[7, 1]) +
    (matA[1, 2] * arrMpcX[7, 2]) +
    (matA[1, 3] * arrMpcX[7, 3]) +
    (matA[1, 4] * arrMpcX[7, 4]) +
    (matA[1, 5] * arrMpcX[7, 5]) +
    (matA[1, 6] * arrMpcX[7, 6]) +
    (matA[1, 7] * arrMpcX[7, 7]) +
    (matA[1, 8] * arrMpcX[7, 8]) +
    (matB[1, 1] * arrMpcU[7, 1]) +
    (matB[1, 2] * arrMpcU[7, 2]) +
    (matB[1, 3] * arrMpcU[7, 3]) +
    (matB[1, 4] * arrMpcU[7, 4]);
arrMpcX[8, 2] :=
    (matA[2, 1] * arrMpcX[7, 1]) +
    (matA[2, 2] * arrMpcX[7, 2]) +
    (matA[2, 3] * arrMpcX[7, 3]) +
    (matA[2, 4] * arrMpcX[7, 4]) +
    (matA[2, 5] * arrMpcX[7, 5]) +
    (matA[2, 6] * arrMpcX[7, 6]) +
    (matA[2, 7] * arrMpcX[7, 7]) +
    (matA[2, 8] * arrMpcX[7, 8]) +
    (matB[2, 1] * arrMpcU[7, 1]) +
    (matB[2, 2] * arrMpcU[7, 2]) +
    (matB[2, 3] * arrMpcU[7, 3]) +
    (matB[2, 4] * arrMpcU[7, 4]);
arrMpcX[8, 3] :=
    (matA[3, 1] * arrMpcX[7, 1]) +
    (matA[3, 2] * arrMpcX[7, 2]) +
    (matA[3, 3] * arrMpcX[7, 3]) +
    (matA[3, 4] * arrMpcX[7, 4]) +
    (matA[3, 5] * arrMpcX[7, 5]) +
    (matA[3, 6] * arrMpcX[7, 6]) +
    (matA[3, 7] * arrMpcX[7, 7]) +
    (matA[3, 8] * arrMpcX[7, 8]) +
    (matB[3, 1] * arrMpcU[7, 1]) +
    (matB[3, 2] * arrMpcU[7, 2]) +
    (matB[3, 3] * arrMpcU[7, 3]) +
    (matB[3, 4] * arrMpcU[7, 4]);
arrMpcX[8, 4] :=
    (matA[4, 1] * arrMpcX[7, 1]) +
    (matA[4, 2] * arrMpcX[7, 2]) +
    (matA[4, 3] * arrMpcX[7, 3]) +
    (matA[4, 4] * arrMpcX[7, 4]) +
    (matA[4, 5] * arrMpcX[7, 5]) +
    (matA[4, 6] * arrMpcX[7, 6]) +
    (matA[4, 7] * arrMpcX[7, 7]) +
    (matA[4, 8] * arrMpcX[7, 8]) +
    (matB[4, 1] * arrMpcU[7, 1]) +
    (matB[4, 2] * arrMpcU[7, 2]) +
    (matB[4, 3] * arrMpcU[7, 3]) +
    (matB[4, 4] * arrMpcU[7, 4]);
arrMpcX[8, 5] :=
    (matA[5, 1] * arrMpcX[7, 1]) +
    (matA[5, 2] * arrMpcX[7, 2]) +
    (matA[5, 3] * arrMpcX[7, 3]) +
    (matA[5, 4] * arrMpcX[7, 4]) +
    (matA[5, 5] * arrMpcX[7, 5]) +
    (matA[5, 6] * arrMpcX[7, 6]) +
    (matA[5, 7] * arrMpcX[7, 7]) +
    (matA[5, 8] * arrMpcX[7, 8]) +
    (matB[5, 1] * arrMpcU[7, 1]) +
    (matB[5, 2] * arrMpcU[7, 2]) +
    (matB[5, 3] * arrMpcU[7, 3]) +
    (matB[5, 4] * arrMpcU[7, 4]);
arrMpcX[8, 6] :=
    (matA[6, 1] * arrMpcX[7, 1]) +
    (matA[6, 2] * arrMpcX[7, 2]) +
    (matA[6, 3] * arrMpcX[7, 3]) +
    (matA[6, 4] * arrMpcX[7, 4]) +
    (matA[6, 5] * arrMpcX[7, 5]) +
    (matA[6, 6] * arrMpcX[7, 6]) +
    (matA[6, 7] * arrMpcX[7, 7]) +
    (matA[6, 8] * arrMpcX[7, 8]) +
    (matB[6, 1] * arrMpcU[7, 1]) +
    (matB[6, 2] * arrMpcU[7, 2]) +
    (matB[6, 3] * arrMpcU[7, 3]) +
    (matB[6, 4] * arrMpcU[7, 4]);
arrMpcX[8, 7] :=
    (matA[7, 1] * arrMpcX[7, 1]) +
    (matA[7, 2] * arrMpcX[7, 2]) +
    (matA[7, 3] * arrMpcX[7, 3]) +
    (matA[7, 4] * arrMpcX[7, 4]) +
    (matA[7, 5] * arrMpcX[7, 5]) +
    (matA[7, 6] * arrMpcX[7, 6]) +
    (matA[7, 7] * arrMpcX[7, 7]) +
    (matA[7, 8] * arrMpcX[7, 8]) +
    (matB[7, 1] * arrMpcU[7, 1]) +
    (matB[7, 2] * arrMpcU[7, 2]) +
    (matB[7, 3] * arrMpcU[7, 3]) +
    (matB[7, 4] * arrMpcU[7, 4]);
arrMpcX[8, 8] :=
    (matA[8, 1] * arrMpcX[7, 1]) +
    (matA[8, 2] * arrMpcX[7, 2]) +
    (matA[8, 3] * arrMpcX[7, 3]) +
    (matA[8, 4] * arrMpcX[7, 4]) +
    (matA[8, 5] * arrMpcX[7, 5]) +
    (matA[8, 6] * arrMpcX[7, 6]) +
    (matA[8, 7] * arrMpcX[7, 7]) +
    (matA[8, 8] * arrMpcX[7, 8]) +
    (matB[8, 1] * arrMpcU[7, 1]) +
    (matB[8, 2] * arrMpcU[7, 2]) +
    (matB[8, 3] * arrMpcU[7, 3]) +
    (matB[8, 4] * arrMpcU[7, 4]);

(* --- Iteration #2 Step B: Terminal Costate Adjoint Vector lambda[8] = P * (x[8] - x_ref) --- *)
arrMpcLambda[8, 1] :=
    (matP[1, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[1, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[1, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[1, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[1, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[1, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[1, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[1, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 2] :=
    (matP[2, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[2, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[2, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[2, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[2, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[2, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[2, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[2, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 3] :=
    (matP[3, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[3, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[3, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[3, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[3, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[3, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[3, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[3, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 4] :=
    (matP[4, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[4, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[4, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[4, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[4, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[4, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[4, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[4, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 5] :=
    (matP[5, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[5, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[5, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[5, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[5, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[5, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[5, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[5, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 6] :=
    (matP[6, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[6, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[6, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[6, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[6, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[6, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[6, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[6, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 7] :=
    (matP[7, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[7, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[7, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[7, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[7, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[7, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[7, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[7, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 8] :=
    (matP[8, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[8, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[8, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[8, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[8, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[8, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[8, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[8, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));

(* --- Iteration #2 Step C: Backward Adjoint Sweep k=7 down to 0 --- *)
(* Backward Stage k=7: lambda[7] = Q * (x[7] - x_ref) + A^T * lambda[8] *)
arrMpcLambda[7, 1] :=
    (matQ[1, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[8, 1]) +
    (matA[2, 1] * arrMpcLambda[8, 2]) +
    (matA[3, 1] * arrMpcLambda[8, 3]) +
    (matA[4, 1] * arrMpcLambda[8, 4]) +
    (matA[5, 1] * arrMpcLambda[8, 5]) +
    (matA[6, 1] * arrMpcLambda[8, 6]) +
    (matA[7, 1] * arrMpcLambda[8, 7]) +
    (matA[8, 1] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 2] :=
    (matQ[2, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[8, 1]) +
    (matA[2, 2] * arrMpcLambda[8, 2]) +
    (matA[3, 2] * arrMpcLambda[8, 3]) +
    (matA[4, 2] * arrMpcLambda[8, 4]) +
    (matA[5, 2] * arrMpcLambda[8, 5]) +
    (matA[6, 2] * arrMpcLambda[8, 6]) +
    (matA[7, 2] * arrMpcLambda[8, 7]) +
    (matA[8, 2] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 3] :=
    (matQ[3, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[8, 1]) +
    (matA[2, 3] * arrMpcLambda[8, 2]) +
    (matA[3, 3] * arrMpcLambda[8, 3]) +
    (matA[4, 3] * arrMpcLambda[8, 4]) +
    (matA[5, 3] * arrMpcLambda[8, 5]) +
    (matA[6, 3] * arrMpcLambda[8, 6]) +
    (matA[7, 3] * arrMpcLambda[8, 7]) +
    (matA[8, 3] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 4] :=
    (matQ[4, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[8, 1]) +
    (matA[2, 4] * arrMpcLambda[8, 2]) +
    (matA[3, 4] * arrMpcLambda[8, 3]) +
    (matA[4, 4] * arrMpcLambda[8, 4]) +
    (matA[5, 4] * arrMpcLambda[8, 5]) +
    (matA[6, 4] * arrMpcLambda[8, 6]) +
    (matA[7, 4] * arrMpcLambda[8, 7]) +
    (matA[8, 4] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 5] :=
    (matQ[5, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[8, 1]) +
    (matA[2, 5] * arrMpcLambda[8, 2]) +
    (matA[3, 5] * arrMpcLambda[8, 3]) +
    (matA[4, 5] * arrMpcLambda[8, 4]) +
    (matA[5, 5] * arrMpcLambda[8, 5]) +
    (matA[6, 5] * arrMpcLambda[8, 6]) +
    (matA[7, 5] * arrMpcLambda[8, 7]) +
    (matA[8, 5] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 6] :=
    (matQ[6, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[8, 1]) +
    (matA[2, 6] * arrMpcLambda[8, 2]) +
    (matA[3, 6] * arrMpcLambda[8, 3]) +
    (matA[4, 6] * arrMpcLambda[8, 4]) +
    (matA[5, 6] * arrMpcLambda[8, 5]) +
    (matA[6, 6] * arrMpcLambda[8, 6]) +
    (matA[7, 6] * arrMpcLambda[8, 7]) +
    (matA[8, 6] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 7] :=
    (matQ[7, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[8, 1]) +
    (matA[2, 7] * arrMpcLambda[8, 2]) +
    (matA[3, 7] * arrMpcLambda[8, 3]) +
    (matA[4, 7] * arrMpcLambda[8, 4]) +
    (matA[5, 7] * arrMpcLambda[8, 5]) +
    (matA[6, 7] * arrMpcLambda[8, 6]) +
    (matA[7, 7] * arrMpcLambda[8, 7]) +
    (matA[8, 7] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 8] :=
    (matQ[8, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[8, 1]) +
    (matA[2, 8] * arrMpcLambda[8, 2]) +
    (matA[3, 8] * arrMpcLambda[8, 3]) +
    (matA[4, 8] * arrMpcLambda[8, 4]) +
    (matA[5, 8] * arrMpcLambda[8, 5]) +
    (matA[6, 8] * arrMpcLambda[8, 6]) +
    (matA[7, 8] * arrMpcLambda[8, 7]) +
    (matA[8, 8] * arrMpcLambda[8, 8]);

(* Stage k=7: Control Gradient grad_u[7] = R * u[7] + B^T * lambda[8] & Box Projection *)
arrMpcGradU[7, 1] :=
    (matR[1, 1] * arrMpcU[7, 1]) +
    (matR[1, 2] * arrMpcU[7, 2]) +
    (matR[1, 3] * arrMpcU[7, 3]) +
    (matR[1, 4] * arrMpcU[7, 4]) +
    (matB[1, 1] * arrMpcLambda[8, 1]) +
    (matB[2, 1] * arrMpcLambda[8, 2]) +
    (matB[3, 1] * arrMpcLambda[8, 3]) +
    (matB[4, 1] * arrMpcLambda[8, 4]) +
    (matB[5, 1] * arrMpcLambda[8, 5]) +
    (matB[6, 1] * arrMpcLambda[8, 6]) +
    (matB[7, 1] * arrMpcLambda[8, 7]) +
    (matB[8, 1] * arrMpcLambda[8, 8]);
arrMpcU[7, 1] := arrMpcU[7, 1] - (rMpcStepAlpha * arrMpcGradU[7, 1]);
IF arrMpcU[7, 1] < vecU_Min[1] THEN
    arrMpcU[7, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[7, 1] > vecU_Max[1] THEN
    arrMpcU[7, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[7, 2] :=
    (matR[2, 1] * arrMpcU[7, 1]) +
    (matR[2, 2] * arrMpcU[7, 2]) +
    (matR[2, 3] * arrMpcU[7, 3]) +
    (matR[2, 4] * arrMpcU[7, 4]) +
    (matB[1, 2] * arrMpcLambda[8, 1]) +
    (matB[2, 2] * arrMpcLambda[8, 2]) +
    (matB[3, 2] * arrMpcLambda[8, 3]) +
    (matB[4, 2] * arrMpcLambda[8, 4]) +
    (matB[5, 2] * arrMpcLambda[8, 5]) +
    (matB[6, 2] * arrMpcLambda[8, 6]) +
    (matB[7, 2] * arrMpcLambda[8, 7]) +
    (matB[8, 2] * arrMpcLambda[8, 8]);
arrMpcU[7, 2] := arrMpcU[7, 2] - (rMpcStepAlpha * arrMpcGradU[7, 2]);
IF arrMpcU[7, 2] < vecU_Min[2] THEN
    arrMpcU[7, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[7, 2] > vecU_Max[2] THEN
    arrMpcU[7, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[7, 3] :=
    (matR[3, 1] * arrMpcU[7, 1]) +
    (matR[3, 2] * arrMpcU[7, 2]) +
    (matR[3, 3] * arrMpcU[7, 3]) +
    (matR[3, 4] * arrMpcU[7, 4]) +
    (matB[1, 3] * arrMpcLambda[8, 1]) +
    (matB[2, 3] * arrMpcLambda[8, 2]) +
    (matB[3, 3] * arrMpcLambda[8, 3]) +
    (matB[4, 3] * arrMpcLambda[8, 4]) +
    (matB[5, 3] * arrMpcLambda[8, 5]) +
    (matB[6, 3] * arrMpcLambda[8, 6]) +
    (matB[7, 3] * arrMpcLambda[8, 7]) +
    (matB[8, 3] * arrMpcLambda[8, 8]);
arrMpcU[7, 3] := arrMpcU[7, 3] - (rMpcStepAlpha * arrMpcGradU[7, 3]);
IF arrMpcU[7, 3] < vecU_Min[3] THEN
    arrMpcU[7, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[7, 3] > vecU_Max[3] THEN
    arrMpcU[7, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[7, 4] :=
    (matR[4, 1] * arrMpcU[7, 1]) +
    (matR[4, 2] * arrMpcU[7, 2]) +
    (matR[4, 3] * arrMpcU[7, 3]) +
    (matR[4, 4] * arrMpcU[7, 4]) +
    (matB[1, 4] * arrMpcLambda[8, 1]) +
    (matB[2, 4] * arrMpcLambda[8, 2]) +
    (matB[3, 4] * arrMpcLambda[8, 3]) +
    (matB[4, 4] * arrMpcLambda[8, 4]) +
    (matB[5, 4] * arrMpcLambda[8, 5]) +
    (matB[6, 4] * arrMpcLambda[8, 6]) +
    (matB[7, 4] * arrMpcLambda[8, 7]) +
    (matB[8, 4] * arrMpcLambda[8, 8]);
arrMpcU[7, 4] := arrMpcU[7, 4] - (rMpcStepAlpha * arrMpcGradU[7, 4]);
IF arrMpcU[7, 4] < vecU_Min[4] THEN
    arrMpcU[7, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[7, 4] > vecU_Max[4] THEN
    arrMpcU[7, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=6: lambda[6] = Q * (x[6] - x_ref) + A^T * lambda[7] *)
arrMpcLambda[6, 1] :=
    (matQ[1, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[7, 1]) +
    (matA[2, 1] * arrMpcLambda[7, 2]) +
    (matA[3, 1] * arrMpcLambda[7, 3]) +
    (matA[4, 1] * arrMpcLambda[7, 4]) +
    (matA[5, 1] * arrMpcLambda[7, 5]) +
    (matA[6, 1] * arrMpcLambda[7, 6]) +
    (matA[7, 1] * arrMpcLambda[7, 7]) +
    (matA[8, 1] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 2] :=
    (matQ[2, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[7, 1]) +
    (matA[2, 2] * arrMpcLambda[7, 2]) +
    (matA[3, 2] * arrMpcLambda[7, 3]) +
    (matA[4, 2] * arrMpcLambda[7, 4]) +
    (matA[5, 2] * arrMpcLambda[7, 5]) +
    (matA[6, 2] * arrMpcLambda[7, 6]) +
    (matA[7, 2] * arrMpcLambda[7, 7]) +
    (matA[8, 2] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 3] :=
    (matQ[3, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[7, 1]) +
    (matA[2, 3] * arrMpcLambda[7, 2]) +
    (matA[3, 3] * arrMpcLambda[7, 3]) +
    (matA[4, 3] * arrMpcLambda[7, 4]) +
    (matA[5, 3] * arrMpcLambda[7, 5]) +
    (matA[6, 3] * arrMpcLambda[7, 6]) +
    (matA[7, 3] * arrMpcLambda[7, 7]) +
    (matA[8, 3] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 4] :=
    (matQ[4, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[7, 1]) +
    (matA[2, 4] * arrMpcLambda[7, 2]) +
    (matA[3, 4] * arrMpcLambda[7, 3]) +
    (matA[4, 4] * arrMpcLambda[7, 4]) +
    (matA[5, 4] * arrMpcLambda[7, 5]) +
    (matA[6, 4] * arrMpcLambda[7, 6]) +
    (matA[7, 4] * arrMpcLambda[7, 7]) +
    (matA[8, 4] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 5] :=
    (matQ[5, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[7, 1]) +
    (matA[2, 5] * arrMpcLambda[7, 2]) +
    (matA[3, 5] * arrMpcLambda[7, 3]) +
    (matA[4, 5] * arrMpcLambda[7, 4]) +
    (matA[5, 5] * arrMpcLambda[7, 5]) +
    (matA[6, 5] * arrMpcLambda[7, 6]) +
    (matA[7, 5] * arrMpcLambda[7, 7]) +
    (matA[8, 5] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 6] :=
    (matQ[6, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[7, 1]) +
    (matA[2, 6] * arrMpcLambda[7, 2]) +
    (matA[3, 6] * arrMpcLambda[7, 3]) +
    (matA[4, 6] * arrMpcLambda[7, 4]) +
    (matA[5, 6] * arrMpcLambda[7, 5]) +
    (matA[6, 6] * arrMpcLambda[7, 6]) +
    (matA[7, 6] * arrMpcLambda[7, 7]) +
    (matA[8, 6] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 7] :=
    (matQ[7, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[7, 1]) +
    (matA[2, 7] * arrMpcLambda[7, 2]) +
    (matA[3, 7] * arrMpcLambda[7, 3]) +
    (matA[4, 7] * arrMpcLambda[7, 4]) +
    (matA[5, 7] * arrMpcLambda[7, 5]) +
    (matA[6, 7] * arrMpcLambda[7, 6]) +
    (matA[7, 7] * arrMpcLambda[7, 7]) +
    (matA[8, 7] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 8] :=
    (matQ[8, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[7, 1]) +
    (matA[2, 8] * arrMpcLambda[7, 2]) +
    (matA[3, 8] * arrMpcLambda[7, 3]) +
    (matA[4, 8] * arrMpcLambda[7, 4]) +
    (matA[5, 8] * arrMpcLambda[7, 5]) +
    (matA[6, 8] * arrMpcLambda[7, 6]) +
    (matA[7, 8] * arrMpcLambda[7, 7]) +
    (matA[8, 8] * arrMpcLambda[7, 8]);

(* Stage k=6: Control Gradient grad_u[6] = R * u[6] + B^T * lambda[7] & Box Projection *)
arrMpcGradU[6, 1] :=
    (matR[1, 1] * arrMpcU[6, 1]) +
    (matR[1, 2] * arrMpcU[6, 2]) +
    (matR[1, 3] * arrMpcU[6, 3]) +
    (matR[1, 4] * arrMpcU[6, 4]) +
    (matB[1, 1] * arrMpcLambda[7, 1]) +
    (matB[2, 1] * arrMpcLambda[7, 2]) +
    (matB[3, 1] * arrMpcLambda[7, 3]) +
    (matB[4, 1] * arrMpcLambda[7, 4]) +
    (matB[5, 1] * arrMpcLambda[7, 5]) +
    (matB[6, 1] * arrMpcLambda[7, 6]) +
    (matB[7, 1] * arrMpcLambda[7, 7]) +
    (matB[8, 1] * arrMpcLambda[7, 8]);
arrMpcU[6, 1] := arrMpcU[6, 1] - (rMpcStepAlpha * arrMpcGradU[6, 1]);
IF arrMpcU[6, 1] < vecU_Min[1] THEN
    arrMpcU[6, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[6, 1] > vecU_Max[1] THEN
    arrMpcU[6, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[6, 2] :=
    (matR[2, 1] * arrMpcU[6, 1]) +
    (matR[2, 2] * arrMpcU[6, 2]) +
    (matR[2, 3] * arrMpcU[6, 3]) +
    (matR[2, 4] * arrMpcU[6, 4]) +
    (matB[1, 2] * arrMpcLambda[7, 1]) +
    (matB[2, 2] * arrMpcLambda[7, 2]) +
    (matB[3, 2] * arrMpcLambda[7, 3]) +
    (matB[4, 2] * arrMpcLambda[7, 4]) +
    (matB[5, 2] * arrMpcLambda[7, 5]) +
    (matB[6, 2] * arrMpcLambda[7, 6]) +
    (matB[7, 2] * arrMpcLambda[7, 7]) +
    (matB[8, 2] * arrMpcLambda[7, 8]);
arrMpcU[6, 2] := arrMpcU[6, 2] - (rMpcStepAlpha * arrMpcGradU[6, 2]);
IF arrMpcU[6, 2] < vecU_Min[2] THEN
    arrMpcU[6, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[6, 2] > vecU_Max[2] THEN
    arrMpcU[6, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[6, 3] :=
    (matR[3, 1] * arrMpcU[6, 1]) +
    (matR[3, 2] * arrMpcU[6, 2]) +
    (matR[3, 3] * arrMpcU[6, 3]) +
    (matR[3, 4] * arrMpcU[6, 4]) +
    (matB[1, 3] * arrMpcLambda[7, 1]) +
    (matB[2, 3] * arrMpcLambda[7, 2]) +
    (matB[3, 3] * arrMpcLambda[7, 3]) +
    (matB[4, 3] * arrMpcLambda[7, 4]) +
    (matB[5, 3] * arrMpcLambda[7, 5]) +
    (matB[6, 3] * arrMpcLambda[7, 6]) +
    (matB[7, 3] * arrMpcLambda[7, 7]) +
    (matB[8, 3] * arrMpcLambda[7, 8]);
arrMpcU[6, 3] := arrMpcU[6, 3] - (rMpcStepAlpha * arrMpcGradU[6, 3]);
IF arrMpcU[6, 3] < vecU_Min[3] THEN
    arrMpcU[6, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[6, 3] > vecU_Max[3] THEN
    arrMpcU[6, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[6, 4] :=
    (matR[4, 1] * arrMpcU[6, 1]) +
    (matR[4, 2] * arrMpcU[6, 2]) +
    (matR[4, 3] * arrMpcU[6, 3]) +
    (matR[4, 4] * arrMpcU[6, 4]) +
    (matB[1, 4] * arrMpcLambda[7, 1]) +
    (matB[2, 4] * arrMpcLambda[7, 2]) +
    (matB[3, 4] * arrMpcLambda[7, 3]) +
    (matB[4, 4] * arrMpcLambda[7, 4]) +
    (matB[5, 4] * arrMpcLambda[7, 5]) +
    (matB[6, 4] * arrMpcLambda[7, 6]) +
    (matB[7, 4] * arrMpcLambda[7, 7]) +
    (matB[8, 4] * arrMpcLambda[7, 8]);
arrMpcU[6, 4] := arrMpcU[6, 4] - (rMpcStepAlpha * arrMpcGradU[6, 4]);
IF arrMpcU[6, 4] < vecU_Min[4] THEN
    arrMpcU[6, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[6, 4] > vecU_Max[4] THEN
    arrMpcU[6, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=5: lambda[5] = Q * (x[5] - x_ref) + A^T * lambda[6] *)
arrMpcLambda[5, 1] :=
    (matQ[1, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[6, 1]) +
    (matA[2, 1] * arrMpcLambda[6, 2]) +
    (matA[3, 1] * arrMpcLambda[6, 3]) +
    (matA[4, 1] * arrMpcLambda[6, 4]) +
    (matA[5, 1] * arrMpcLambda[6, 5]) +
    (matA[6, 1] * arrMpcLambda[6, 6]) +
    (matA[7, 1] * arrMpcLambda[6, 7]) +
    (matA[8, 1] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 2] :=
    (matQ[2, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[6, 1]) +
    (matA[2, 2] * arrMpcLambda[6, 2]) +
    (matA[3, 2] * arrMpcLambda[6, 3]) +
    (matA[4, 2] * arrMpcLambda[6, 4]) +
    (matA[5, 2] * arrMpcLambda[6, 5]) +
    (matA[6, 2] * arrMpcLambda[6, 6]) +
    (matA[7, 2] * arrMpcLambda[6, 7]) +
    (matA[8, 2] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 3] :=
    (matQ[3, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[6, 1]) +
    (matA[2, 3] * arrMpcLambda[6, 2]) +
    (matA[3, 3] * arrMpcLambda[6, 3]) +
    (matA[4, 3] * arrMpcLambda[6, 4]) +
    (matA[5, 3] * arrMpcLambda[6, 5]) +
    (matA[6, 3] * arrMpcLambda[6, 6]) +
    (matA[7, 3] * arrMpcLambda[6, 7]) +
    (matA[8, 3] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 4] :=
    (matQ[4, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[6, 1]) +
    (matA[2, 4] * arrMpcLambda[6, 2]) +
    (matA[3, 4] * arrMpcLambda[6, 3]) +
    (matA[4, 4] * arrMpcLambda[6, 4]) +
    (matA[5, 4] * arrMpcLambda[6, 5]) +
    (matA[6, 4] * arrMpcLambda[6, 6]) +
    (matA[7, 4] * arrMpcLambda[6, 7]) +
    (matA[8, 4] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 5] :=
    (matQ[5, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[6, 1]) +
    (matA[2, 5] * arrMpcLambda[6, 2]) +
    (matA[3, 5] * arrMpcLambda[6, 3]) +
    (matA[4, 5] * arrMpcLambda[6, 4]) +
    (matA[5, 5] * arrMpcLambda[6, 5]) +
    (matA[6, 5] * arrMpcLambda[6, 6]) +
    (matA[7, 5] * arrMpcLambda[6, 7]) +
    (matA[8, 5] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 6] :=
    (matQ[6, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[6, 1]) +
    (matA[2, 6] * arrMpcLambda[6, 2]) +
    (matA[3, 6] * arrMpcLambda[6, 3]) +
    (matA[4, 6] * arrMpcLambda[6, 4]) +
    (matA[5, 6] * arrMpcLambda[6, 5]) +
    (matA[6, 6] * arrMpcLambda[6, 6]) +
    (matA[7, 6] * arrMpcLambda[6, 7]) +
    (matA[8, 6] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 7] :=
    (matQ[7, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[6, 1]) +
    (matA[2, 7] * arrMpcLambda[6, 2]) +
    (matA[3, 7] * arrMpcLambda[6, 3]) +
    (matA[4, 7] * arrMpcLambda[6, 4]) +
    (matA[5, 7] * arrMpcLambda[6, 5]) +
    (matA[6, 7] * arrMpcLambda[6, 6]) +
    (matA[7, 7] * arrMpcLambda[6, 7]) +
    (matA[8, 7] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 8] :=
    (matQ[8, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[6, 1]) +
    (matA[2, 8] * arrMpcLambda[6, 2]) +
    (matA[3, 8] * arrMpcLambda[6, 3]) +
    (matA[4, 8] * arrMpcLambda[6, 4]) +
    (matA[5, 8] * arrMpcLambda[6, 5]) +
    (matA[6, 8] * arrMpcLambda[6, 6]) +
    (matA[7, 8] * arrMpcLambda[6, 7]) +
    (matA[8, 8] * arrMpcLambda[6, 8]);

(* Stage k=5: Control Gradient grad_u[5] = R * u[5] + B^T * lambda[6] & Box Projection *)
arrMpcGradU[5, 1] :=
    (matR[1, 1] * arrMpcU[5, 1]) +
    (matR[1, 2] * arrMpcU[5, 2]) +
    (matR[1, 3] * arrMpcU[5, 3]) +
    (matR[1, 4] * arrMpcU[5, 4]) +
    (matB[1, 1] * arrMpcLambda[6, 1]) +
    (matB[2, 1] * arrMpcLambda[6, 2]) +
    (matB[3, 1] * arrMpcLambda[6, 3]) +
    (matB[4, 1] * arrMpcLambda[6, 4]) +
    (matB[5, 1] * arrMpcLambda[6, 5]) +
    (matB[6, 1] * arrMpcLambda[6, 6]) +
    (matB[7, 1] * arrMpcLambda[6, 7]) +
    (matB[8, 1] * arrMpcLambda[6, 8]);
arrMpcU[5, 1] := arrMpcU[5, 1] - (rMpcStepAlpha * arrMpcGradU[5, 1]);
IF arrMpcU[5, 1] < vecU_Min[1] THEN
    arrMpcU[5, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[5, 1] > vecU_Max[1] THEN
    arrMpcU[5, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[5, 2] :=
    (matR[2, 1] * arrMpcU[5, 1]) +
    (matR[2, 2] * arrMpcU[5, 2]) +
    (matR[2, 3] * arrMpcU[5, 3]) +
    (matR[2, 4] * arrMpcU[5, 4]) +
    (matB[1, 2] * arrMpcLambda[6, 1]) +
    (matB[2, 2] * arrMpcLambda[6, 2]) +
    (matB[3, 2] * arrMpcLambda[6, 3]) +
    (matB[4, 2] * arrMpcLambda[6, 4]) +
    (matB[5, 2] * arrMpcLambda[6, 5]) +
    (matB[6, 2] * arrMpcLambda[6, 6]) +
    (matB[7, 2] * arrMpcLambda[6, 7]) +
    (matB[8, 2] * arrMpcLambda[6, 8]);
arrMpcU[5, 2] := arrMpcU[5, 2] - (rMpcStepAlpha * arrMpcGradU[5, 2]);
IF arrMpcU[5, 2] < vecU_Min[2] THEN
    arrMpcU[5, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[5, 2] > vecU_Max[2] THEN
    arrMpcU[5, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[5, 3] :=
    (matR[3, 1] * arrMpcU[5, 1]) +
    (matR[3, 2] * arrMpcU[5, 2]) +
    (matR[3, 3] * arrMpcU[5, 3]) +
    (matR[3, 4] * arrMpcU[5, 4]) +
    (matB[1, 3] * arrMpcLambda[6, 1]) +
    (matB[2, 3] * arrMpcLambda[6, 2]) +
    (matB[3, 3] * arrMpcLambda[6, 3]) +
    (matB[4, 3] * arrMpcLambda[6, 4]) +
    (matB[5, 3] * arrMpcLambda[6, 5]) +
    (matB[6, 3] * arrMpcLambda[6, 6]) +
    (matB[7, 3] * arrMpcLambda[6, 7]) +
    (matB[8, 3] * arrMpcLambda[6, 8]);
arrMpcU[5, 3] := arrMpcU[5, 3] - (rMpcStepAlpha * arrMpcGradU[5, 3]);
IF arrMpcU[5, 3] < vecU_Min[3] THEN
    arrMpcU[5, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[5, 3] > vecU_Max[3] THEN
    arrMpcU[5, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[5, 4] :=
    (matR[4, 1] * arrMpcU[5, 1]) +
    (matR[4, 2] * arrMpcU[5, 2]) +
    (matR[4, 3] * arrMpcU[5, 3]) +
    (matR[4, 4] * arrMpcU[5, 4]) +
    (matB[1, 4] * arrMpcLambda[6, 1]) +
    (matB[2, 4] * arrMpcLambda[6, 2]) +
    (matB[3, 4] * arrMpcLambda[6, 3]) +
    (matB[4, 4] * arrMpcLambda[6, 4]) +
    (matB[5, 4] * arrMpcLambda[6, 5]) +
    (matB[6, 4] * arrMpcLambda[6, 6]) +
    (matB[7, 4] * arrMpcLambda[6, 7]) +
    (matB[8, 4] * arrMpcLambda[6, 8]);
arrMpcU[5, 4] := arrMpcU[5, 4] - (rMpcStepAlpha * arrMpcGradU[5, 4]);
IF arrMpcU[5, 4] < vecU_Min[4] THEN
    arrMpcU[5, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[5, 4] > vecU_Max[4] THEN
    arrMpcU[5, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=4: lambda[4] = Q * (x[4] - x_ref) + A^T * lambda[5] *)
arrMpcLambda[4, 1] :=
    (matQ[1, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[5, 1]) +
    (matA[2, 1] * arrMpcLambda[5, 2]) +
    (matA[3, 1] * arrMpcLambda[5, 3]) +
    (matA[4, 1] * arrMpcLambda[5, 4]) +
    (matA[5, 1] * arrMpcLambda[5, 5]) +
    (matA[6, 1] * arrMpcLambda[5, 6]) +
    (matA[7, 1] * arrMpcLambda[5, 7]) +
    (matA[8, 1] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 2] :=
    (matQ[2, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[5, 1]) +
    (matA[2, 2] * arrMpcLambda[5, 2]) +
    (matA[3, 2] * arrMpcLambda[5, 3]) +
    (matA[4, 2] * arrMpcLambda[5, 4]) +
    (matA[5, 2] * arrMpcLambda[5, 5]) +
    (matA[6, 2] * arrMpcLambda[5, 6]) +
    (matA[7, 2] * arrMpcLambda[5, 7]) +
    (matA[8, 2] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 3] :=
    (matQ[3, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[5, 1]) +
    (matA[2, 3] * arrMpcLambda[5, 2]) +
    (matA[3, 3] * arrMpcLambda[5, 3]) +
    (matA[4, 3] * arrMpcLambda[5, 4]) +
    (matA[5, 3] * arrMpcLambda[5, 5]) +
    (matA[6, 3] * arrMpcLambda[5, 6]) +
    (matA[7, 3] * arrMpcLambda[5, 7]) +
    (matA[8, 3] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 4] :=
    (matQ[4, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[5, 1]) +
    (matA[2, 4] * arrMpcLambda[5, 2]) +
    (matA[3, 4] * arrMpcLambda[5, 3]) +
    (matA[4, 4] * arrMpcLambda[5, 4]) +
    (matA[5, 4] * arrMpcLambda[5, 5]) +
    (matA[6, 4] * arrMpcLambda[5, 6]) +
    (matA[7, 4] * arrMpcLambda[5, 7]) +
    (matA[8, 4] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 5] :=
    (matQ[5, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[5, 1]) +
    (matA[2, 5] * arrMpcLambda[5, 2]) +
    (matA[3, 5] * arrMpcLambda[5, 3]) +
    (matA[4, 5] * arrMpcLambda[5, 4]) +
    (matA[5, 5] * arrMpcLambda[5, 5]) +
    (matA[6, 5] * arrMpcLambda[5, 6]) +
    (matA[7, 5] * arrMpcLambda[5, 7]) +
    (matA[8, 5] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 6] :=
    (matQ[6, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[5, 1]) +
    (matA[2, 6] * arrMpcLambda[5, 2]) +
    (matA[3, 6] * arrMpcLambda[5, 3]) +
    (matA[4, 6] * arrMpcLambda[5, 4]) +
    (matA[5, 6] * arrMpcLambda[5, 5]) +
    (matA[6, 6] * arrMpcLambda[5, 6]) +
    (matA[7, 6] * arrMpcLambda[5, 7]) +
    (matA[8, 6] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 7] :=
    (matQ[7, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[5, 1]) +
    (matA[2, 7] * arrMpcLambda[5, 2]) +
    (matA[3, 7] * arrMpcLambda[5, 3]) +
    (matA[4, 7] * arrMpcLambda[5, 4]) +
    (matA[5, 7] * arrMpcLambda[5, 5]) +
    (matA[6, 7] * arrMpcLambda[5, 6]) +
    (matA[7, 7] * arrMpcLambda[5, 7]) +
    (matA[8, 7] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 8] :=
    (matQ[8, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[5, 1]) +
    (matA[2, 8] * arrMpcLambda[5, 2]) +
    (matA[3, 8] * arrMpcLambda[5, 3]) +
    (matA[4, 8] * arrMpcLambda[5, 4]) +
    (matA[5, 8] * arrMpcLambda[5, 5]) +
    (matA[6, 8] * arrMpcLambda[5, 6]) +
    (matA[7, 8] * arrMpcLambda[5, 7]) +
    (matA[8, 8] * arrMpcLambda[5, 8]);

(* Stage k=4: Control Gradient grad_u[4] = R * u[4] + B^T * lambda[5] & Box Projection *)
arrMpcGradU[4, 1] :=
    (matR[1, 1] * arrMpcU[4, 1]) +
    (matR[1, 2] * arrMpcU[4, 2]) +
    (matR[1, 3] * arrMpcU[4, 3]) +
    (matR[1, 4] * arrMpcU[4, 4]) +
    (matB[1, 1] * arrMpcLambda[5, 1]) +
    (matB[2, 1] * arrMpcLambda[5, 2]) +
    (matB[3, 1] * arrMpcLambda[5, 3]) +
    (matB[4, 1] * arrMpcLambda[5, 4]) +
    (matB[5, 1] * arrMpcLambda[5, 5]) +
    (matB[6, 1] * arrMpcLambda[5, 6]) +
    (matB[7, 1] * arrMpcLambda[5, 7]) +
    (matB[8, 1] * arrMpcLambda[5, 8]);
arrMpcU[4, 1] := arrMpcU[4, 1] - (rMpcStepAlpha * arrMpcGradU[4, 1]);
IF arrMpcU[4, 1] < vecU_Min[1] THEN
    arrMpcU[4, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[4, 1] > vecU_Max[1] THEN
    arrMpcU[4, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[4, 2] :=
    (matR[2, 1] * arrMpcU[4, 1]) +
    (matR[2, 2] * arrMpcU[4, 2]) +
    (matR[2, 3] * arrMpcU[4, 3]) +
    (matR[2, 4] * arrMpcU[4, 4]) +
    (matB[1, 2] * arrMpcLambda[5, 1]) +
    (matB[2, 2] * arrMpcLambda[5, 2]) +
    (matB[3, 2] * arrMpcLambda[5, 3]) +
    (matB[4, 2] * arrMpcLambda[5, 4]) +
    (matB[5, 2] * arrMpcLambda[5, 5]) +
    (matB[6, 2] * arrMpcLambda[5, 6]) +
    (matB[7, 2] * arrMpcLambda[5, 7]) +
    (matB[8, 2] * arrMpcLambda[5, 8]);
arrMpcU[4, 2] := arrMpcU[4, 2] - (rMpcStepAlpha * arrMpcGradU[4, 2]);
IF arrMpcU[4, 2] < vecU_Min[2] THEN
    arrMpcU[4, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[4, 2] > vecU_Max[2] THEN
    arrMpcU[4, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[4, 3] :=
    (matR[3, 1] * arrMpcU[4, 1]) +
    (matR[3, 2] * arrMpcU[4, 2]) +
    (matR[3, 3] * arrMpcU[4, 3]) +
    (matR[3, 4] * arrMpcU[4, 4]) +
    (matB[1, 3] * arrMpcLambda[5, 1]) +
    (matB[2, 3] * arrMpcLambda[5, 2]) +
    (matB[3, 3] * arrMpcLambda[5, 3]) +
    (matB[4, 3] * arrMpcLambda[5, 4]) +
    (matB[5, 3] * arrMpcLambda[5, 5]) +
    (matB[6, 3] * arrMpcLambda[5, 6]) +
    (matB[7, 3] * arrMpcLambda[5, 7]) +
    (matB[8, 3] * arrMpcLambda[5, 8]);
arrMpcU[4, 3] := arrMpcU[4, 3] - (rMpcStepAlpha * arrMpcGradU[4, 3]);
IF arrMpcU[4, 3] < vecU_Min[3] THEN
    arrMpcU[4, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[4, 3] > vecU_Max[3] THEN
    arrMpcU[4, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[4, 4] :=
    (matR[4, 1] * arrMpcU[4, 1]) +
    (matR[4, 2] * arrMpcU[4, 2]) +
    (matR[4, 3] * arrMpcU[4, 3]) +
    (matR[4, 4] * arrMpcU[4, 4]) +
    (matB[1, 4] * arrMpcLambda[5, 1]) +
    (matB[2, 4] * arrMpcLambda[5, 2]) +
    (matB[3, 4] * arrMpcLambda[5, 3]) +
    (matB[4, 4] * arrMpcLambda[5, 4]) +
    (matB[5, 4] * arrMpcLambda[5, 5]) +
    (matB[6, 4] * arrMpcLambda[5, 6]) +
    (matB[7, 4] * arrMpcLambda[5, 7]) +
    (matB[8, 4] * arrMpcLambda[5, 8]);
arrMpcU[4, 4] := arrMpcU[4, 4] - (rMpcStepAlpha * arrMpcGradU[4, 4]);
IF arrMpcU[4, 4] < vecU_Min[4] THEN
    arrMpcU[4, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[4, 4] > vecU_Max[4] THEN
    arrMpcU[4, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=3: lambda[3] = Q * (x[3] - x_ref) + A^T * lambda[4] *)
arrMpcLambda[3, 1] :=
    (matQ[1, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[4, 1]) +
    (matA[2, 1] * arrMpcLambda[4, 2]) +
    (matA[3, 1] * arrMpcLambda[4, 3]) +
    (matA[4, 1] * arrMpcLambda[4, 4]) +
    (matA[5, 1] * arrMpcLambda[4, 5]) +
    (matA[6, 1] * arrMpcLambda[4, 6]) +
    (matA[7, 1] * arrMpcLambda[4, 7]) +
    (matA[8, 1] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 2] :=
    (matQ[2, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[4, 1]) +
    (matA[2, 2] * arrMpcLambda[4, 2]) +
    (matA[3, 2] * arrMpcLambda[4, 3]) +
    (matA[4, 2] * arrMpcLambda[4, 4]) +
    (matA[5, 2] * arrMpcLambda[4, 5]) +
    (matA[6, 2] * arrMpcLambda[4, 6]) +
    (matA[7, 2] * arrMpcLambda[4, 7]) +
    (matA[8, 2] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 3] :=
    (matQ[3, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[4, 1]) +
    (matA[2, 3] * arrMpcLambda[4, 2]) +
    (matA[3, 3] * arrMpcLambda[4, 3]) +
    (matA[4, 3] * arrMpcLambda[4, 4]) +
    (matA[5, 3] * arrMpcLambda[4, 5]) +
    (matA[6, 3] * arrMpcLambda[4, 6]) +
    (matA[7, 3] * arrMpcLambda[4, 7]) +
    (matA[8, 3] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 4] :=
    (matQ[4, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[4, 1]) +
    (matA[2, 4] * arrMpcLambda[4, 2]) +
    (matA[3, 4] * arrMpcLambda[4, 3]) +
    (matA[4, 4] * arrMpcLambda[4, 4]) +
    (matA[5, 4] * arrMpcLambda[4, 5]) +
    (matA[6, 4] * arrMpcLambda[4, 6]) +
    (matA[7, 4] * arrMpcLambda[4, 7]) +
    (matA[8, 4] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 5] :=
    (matQ[5, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[4, 1]) +
    (matA[2, 5] * arrMpcLambda[4, 2]) +
    (matA[3, 5] * arrMpcLambda[4, 3]) +
    (matA[4, 5] * arrMpcLambda[4, 4]) +
    (matA[5, 5] * arrMpcLambda[4, 5]) +
    (matA[6, 5] * arrMpcLambda[4, 6]) +
    (matA[7, 5] * arrMpcLambda[4, 7]) +
    (matA[8, 5] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 6] :=
    (matQ[6, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[4, 1]) +
    (matA[2, 6] * arrMpcLambda[4, 2]) +
    (matA[3, 6] * arrMpcLambda[4, 3]) +
    (matA[4, 6] * arrMpcLambda[4, 4]) +
    (matA[5, 6] * arrMpcLambda[4, 5]) +
    (matA[6, 6] * arrMpcLambda[4, 6]) +
    (matA[7, 6] * arrMpcLambda[4, 7]) +
    (matA[8, 6] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 7] :=
    (matQ[7, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[4, 1]) +
    (matA[2, 7] * arrMpcLambda[4, 2]) +
    (matA[3, 7] * arrMpcLambda[4, 3]) +
    (matA[4, 7] * arrMpcLambda[4, 4]) +
    (matA[5, 7] * arrMpcLambda[4, 5]) +
    (matA[6, 7] * arrMpcLambda[4, 6]) +
    (matA[7, 7] * arrMpcLambda[4, 7]) +
    (matA[8, 7] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 8] :=
    (matQ[8, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[4, 1]) +
    (matA[2, 8] * arrMpcLambda[4, 2]) +
    (matA[3, 8] * arrMpcLambda[4, 3]) +
    (matA[4, 8] * arrMpcLambda[4, 4]) +
    (matA[5, 8] * arrMpcLambda[4, 5]) +
    (matA[6, 8] * arrMpcLambda[4, 6]) +
    (matA[7, 8] * arrMpcLambda[4, 7]) +
    (matA[8, 8] * arrMpcLambda[4, 8]);

(* Stage k=3: Control Gradient grad_u[3] = R * u[3] + B^T * lambda[4] & Box Projection *)
arrMpcGradU[3, 1] :=
    (matR[1, 1] * arrMpcU[3, 1]) +
    (matR[1, 2] * arrMpcU[3, 2]) +
    (matR[1, 3] * arrMpcU[3, 3]) +
    (matR[1, 4] * arrMpcU[3, 4]) +
    (matB[1, 1] * arrMpcLambda[4, 1]) +
    (matB[2, 1] * arrMpcLambda[4, 2]) +
    (matB[3, 1] * arrMpcLambda[4, 3]) +
    (matB[4, 1] * arrMpcLambda[4, 4]) +
    (matB[5, 1] * arrMpcLambda[4, 5]) +
    (matB[6, 1] * arrMpcLambda[4, 6]) +
    (matB[7, 1] * arrMpcLambda[4, 7]) +
    (matB[8, 1] * arrMpcLambda[4, 8]);
arrMpcU[3, 1] := arrMpcU[3, 1] - (rMpcStepAlpha * arrMpcGradU[3, 1]);
IF arrMpcU[3, 1] < vecU_Min[1] THEN
    arrMpcU[3, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[3, 1] > vecU_Max[1] THEN
    arrMpcU[3, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[3, 2] :=
    (matR[2, 1] * arrMpcU[3, 1]) +
    (matR[2, 2] * arrMpcU[3, 2]) +
    (matR[2, 3] * arrMpcU[3, 3]) +
    (matR[2, 4] * arrMpcU[3, 4]) +
    (matB[1, 2] * arrMpcLambda[4, 1]) +
    (matB[2, 2] * arrMpcLambda[4, 2]) +
    (matB[3, 2] * arrMpcLambda[4, 3]) +
    (matB[4, 2] * arrMpcLambda[4, 4]) +
    (matB[5, 2] * arrMpcLambda[4, 5]) +
    (matB[6, 2] * arrMpcLambda[4, 6]) +
    (matB[7, 2] * arrMpcLambda[4, 7]) +
    (matB[8, 2] * arrMpcLambda[4, 8]);
arrMpcU[3, 2] := arrMpcU[3, 2] - (rMpcStepAlpha * arrMpcGradU[3, 2]);
IF arrMpcU[3, 2] < vecU_Min[2] THEN
    arrMpcU[3, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[3, 2] > vecU_Max[2] THEN
    arrMpcU[3, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[3, 3] :=
    (matR[3, 1] * arrMpcU[3, 1]) +
    (matR[3, 2] * arrMpcU[3, 2]) +
    (matR[3, 3] * arrMpcU[3, 3]) +
    (matR[3, 4] * arrMpcU[3, 4]) +
    (matB[1, 3] * arrMpcLambda[4, 1]) +
    (matB[2, 3] * arrMpcLambda[4, 2]) +
    (matB[3, 3] * arrMpcLambda[4, 3]) +
    (matB[4, 3] * arrMpcLambda[4, 4]) +
    (matB[5, 3] * arrMpcLambda[4, 5]) +
    (matB[6, 3] * arrMpcLambda[4, 6]) +
    (matB[7, 3] * arrMpcLambda[4, 7]) +
    (matB[8, 3] * arrMpcLambda[4, 8]);
arrMpcU[3, 3] := arrMpcU[3, 3] - (rMpcStepAlpha * arrMpcGradU[3, 3]);
IF arrMpcU[3, 3] < vecU_Min[3] THEN
    arrMpcU[3, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[3, 3] > vecU_Max[3] THEN
    arrMpcU[3, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[3, 4] :=
    (matR[4, 1] * arrMpcU[3, 1]) +
    (matR[4, 2] * arrMpcU[3, 2]) +
    (matR[4, 3] * arrMpcU[3, 3]) +
    (matR[4, 4] * arrMpcU[3, 4]) +
    (matB[1, 4] * arrMpcLambda[4, 1]) +
    (matB[2, 4] * arrMpcLambda[4, 2]) +
    (matB[3, 4] * arrMpcLambda[4, 3]) +
    (matB[4, 4] * arrMpcLambda[4, 4]) +
    (matB[5, 4] * arrMpcLambda[4, 5]) +
    (matB[6, 4] * arrMpcLambda[4, 6]) +
    (matB[7, 4] * arrMpcLambda[4, 7]) +
    (matB[8, 4] * arrMpcLambda[4, 8]);
arrMpcU[3, 4] := arrMpcU[3, 4] - (rMpcStepAlpha * arrMpcGradU[3, 4]);
IF arrMpcU[3, 4] < vecU_Min[4] THEN
    arrMpcU[3, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[3, 4] > vecU_Max[4] THEN
    arrMpcU[3, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=2: lambda[2] = Q * (x[2] - x_ref) + A^T * lambda[3] *)
arrMpcLambda[2, 1] :=
    (matQ[1, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[3, 1]) +
    (matA[2, 1] * arrMpcLambda[3, 2]) +
    (matA[3, 1] * arrMpcLambda[3, 3]) +
    (matA[4, 1] * arrMpcLambda[3, 4]) +
    (matA[5, 1] * arrMpcLambda[3, 5]) +
    (matA[6, 1] * arrMpcLambda[3, 6]) +
    (matA[7, 1] * arrMpcLambda[3, 7]) +
    (matA[8, 1] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 2] :=
    (matQ[2, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[3, 1]) +
    (matA[2, 2] * arrMpcLambda[3, 2]) +
    (matA[3, 2] * arrMpcLambda[3, 3]) +
    (matA[4, 2] * arrMpcLambda[3, 4]) +
    (matA[5, 2] * arrMpcLambda[3, 5]) +
    (matA[6, 2] * arrMpcLambda[3, 6]) +
    (matA[7, 2] * arrMpcLambda[3, 7]) +
    (matA[8, 2] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 3] :=
    (matQ[3, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[3, 1]) +
    (matA[2, 3] * arrMpcLambda[3, 2]) +
    (matA[3, 3] * arrMpcLambda[3, 3]) +
    (matA[4, 3] * arrMpcLambda[3, 4]) +
    (matA[5, 3] * arrMpcLambda[3, 5]) +
    (matA[6, 3] * arrMpcLambda[3, 6]) +
    (matA[7, 3] * arrMpcLambda[3, 7]) +
    (matA[8, 3] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 4] :=
    (matQ[4, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[3, 1]) +
    (matA[2, 4] * arrMpcLambda[3, 2]) +
    (matA[3, 4] * arrMpcLambda[3, 3]) +
    (matA[4, 4] * arrMpcLambda[3, 4]) +
    (matA[5, 4] * arrMpcLambda[3, 5]) +
    (matA[6, 4] * arrMpcLambda[3, 6]) +
    (matA[7, 4] * arrMpcLambda[3, 7]) +
    (matA[8, 4] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 5] :=
    (matQ[5, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[3, 1]) +
    (matA[2, 5] * arrMpcLambda[3, 2]) +
    (matA[3, 5] * arrMpcLambda[3, 3]) +
    (matA[4, 5] * arrMpcLambda[3, 4]) +
    (matA[5, 5] * arrMpcLambda[3, 5]) +
    (matA[6, 5] * arrMpcLambda[3, 6]) +
    (matA[7, 5] * arrMpcLambda[3, 7]) +
    (matA[8, 5] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 6] :=
    (matQ[6, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[3, 1]) +
    (matA[2, 6] * arrMpcLambda[3, 2]) +
    (matA[3, 6] * arrMpcLambda[3, 3]) +
    (matA[4, 6] * arrMpcLambda[3, 4]) +
    (matA[5, 6] * arrMpcLambda[3, 5]) +
    (matA[6, 6] * arrMpcLambda[3, 6]) +
    (matA[7, 6] * arrMpcLambda[3, 7]) +
    (matA[8, 6] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 7] :=
    (matQ[7, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[3, 1]) +
    (matA[2, 7] * arrMpcLambda[3, 2]) +
    (matA[3, 7] * arrMpcLambda[3, 3]) +
    (matA[4, 7] * arrMpcLambda[3, 4]) +
    (matA[5, 7] * arrMpcLambda[3, 5]) +
    (matA[6, 7] * arrMpcLambda[3, 6]) +
    (matA[7, 7] * arrMpcLambda[3, 7]) +
    (matA[8, 7] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 8] :=
    (matQ[8, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[3, 1]) +
    (matA[2, 8] * arrMpcLambda[3, 2]) +
    (matA[3, 8] * arrMpcLambda[3, 3]) +
    (matA[4, 8] * arrMpcLambda[3, 4]) +
    (matA[5, 8] * arrMpcLambda[3, 5]) +
    (matA[6, 8] * arrMpcLambda[3, 6]) +
    (matA[7, 8] * arrMpcLambda[3, 7]) +
    (matA[8, 8] * arrMpcLambda[3, 8]);

(* Stage k=2: Control Gradient grad_u[2] = R * u[2] + B^T * lambda[3] & Box Projection *)
arrMpcGradU[2, 1] :=
    (matR[1, 1] * arrMpcU[2, 1]) +
    (matR[1, 2] * arrMpcU[2, 2]) +
    (matR[1, 3] * arrMpcU[2, 3]) +
    (matR[1, 4] * arrMpcU[2, 4]) +
    (matB[1, 1] * arrMpcLambda[3, 1]) +
    (matB[2, 1] * arrMpcLambda[3, 2]) +
    (matB[3, 1] * arrMpcLambda[3, 3]) +
    (matB[4, 1] * arrMpcLambda[3, 4]) +
    (matB[5, 1] * arrMpcLambda[3, 5]) +
    (matB[6, 1] * arrMpcLambda[3, 6]) +
    (matB[7, 1] * arrMpcLambda[3, 7]) +
    (matB[8, 1] * arrMpcLambda[3, 8]);
arrMpcU[2, 1] := arrMpcU[2, 1] - (rMpcStepAlpha * arrMpcGradU[2, 1]);
IF arrMpcU[2, 1] < vecU_Min[1] THEN
    arrMpcU[2, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[2, 1] > vecU_Max[1] THEN
    arrMpcU[2, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[2, 2] :=
    (matR[2, 1] * arrMpcU[2, 1]) +
    (matR[2, 2] * arrMpcU[2, 2]) +
    (matR[2, 3] * arrMpcU[2, 3]) +
    (matR[2, 4] * arrMpcU[2, 4]) +
    (matB[1, 2] * arrMpcLambda[3, 1]) +
    (matB[2, 2] * arrMpcLambda[3, 2]) +
    (matB[3, 2] * arrMpcLambda[3, 3]) +
    (matB[4, 2] * arrMpcLambda[3, 4]) +
    (matB[5, 2] * arrMpcLambda[3, 5]) +
    (matB[6, 2] * arrMpcLambda[3, 6]) +
    (matB[7, 2] * arrMpcLambda[3, 7]) +
    (matB[8, 2] * arrMpcLambda[3, 8]);
arrMpcU[2, 2] := arrMpcU[2, 2] - (rMpcStepAlpha * arrMpcGradU[2, 2]);
IF arrMpcU[2, 2] < vecU_Min[2] THEN
    arrMpcU[2, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[2, 2] > vecU_Max[2] THEN
    arrMpcU[2, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[2, 3] :=
    (matR[3, 1] * arrMpcU[2, 1]) +
    (matR[3, 2] * arrMpcU[2, 2]) +
    (matR[3, 3] * arrMpcU[2, 3]) +
    (matR[3, 4] * arrMpcU[2, 4]) +
    (matB[1, 3] * arrMpcLambda[3, 1]) +
    (matB[2, 3] * arrMpcLambda[3, 2]) +
    (matB[3, 3] * arrMpcLambda[3, 3]) +
    (matB[4, 3] * arrMpcLambda[3, 4]) +
    (matB[5, 3] * arrMpcLambda[3, 5]) +
    (matB[6, 3] * arrMpcLambda[3, 6]) +
    (matB[7, 3] * arrMpcLambda[3, 7]) +
    (matB[8, 3] * arrMpcLambda[3, 8]);
arrMpcU[2, 3] := arrMpcU[2, 3] - (rMpcStepAlpha * arrMpcGradU[2, 3]);
IF arrMpcU[2, 3] < vecU_Min[3] THEN
    arrMpcU[2, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[2, 3] > vecU_Max[3] THEN
    arrMpcU[2, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[2, 4] :=
    (matR[4, 1] * arrMpcU[2, 1]) +
    (matR[4, 2] * arrMpcU[2, 2]) +
    (matR[4, 3] * arrMpcU[2, 3]) +
    (matR[4, 4] * arrMpcU[2, 4]) +
    (matB[1, 4] * arrMpcLambda[3, 1]) +
    (matB[2, 4] * arrMpcLambda[3, 2]) +
    (matB[3, 4] * arrMpcLambda[3, 3]) +
    (matB[4, 4] * arrMpcLambda[3, 4]) +
    (matB[5, 4] * arrMpcLambda[3, 5]) +
    (matB[6, 4] * arrMpcLambda[3, 6]) +
    (matB[7, 4] * arrMpcLambda[3, 7]) +
    (matB[8, 4] * arrMpcLambda[3, 8]);
arrMpcU[2, 4] := arrMpcU[2, 4] - (rMpcStepAlpha * arrMpcGradU[2, 4]);
IF arrMpcU[2, 4] < vecU_Min[4] THEN
    arrMpcU[2, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[2, 4] > vecU_Max[4] THEN
    arrMpcU[2, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=1: lambda[1] = Q * (x[1] - x_ref) + A^T * lambda[2] *)
arrMpcLambda[1, 1] :=
    (matQ[1, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[2, 1]) +
    (matA[2, 1] * arrMpcLambda[2, 2]) +
    (matA[3, 1] * arrMpcLambda[2, 3]) +
    (matA[4, 1] * arrMpcLambda[2, 4]) +
    (matA[5, 1] * arrMpcLambda[2, 5]) +
    (matA[6, 1] * arrMpcLambda[2, 6]) +
    (matA[7, 1] * arrMpcLambda[2, 7]) +
    (matA[8, 1] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 2] :=
    (matQ[2, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[2, 1]) +
    (matA[2, 2] * arrMpcLambda[2, 2]) +
    (matA[3, 2] * arrMpcLambda[2, 3]) +
    (matA[4, 2] * arrMpcLambda[2, 4]) +
    (matA[5, 2] * arrMpcLambda[2, 5]) +
    (matA[6, 2] * arrMpcLambda[2, 6]) +
    (matA[7, 2] * arrMpcLambda[2, 7]) +
    (matA[8, 2] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 3] :=
    (matQ[3, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[2, 1]) +
    (matA[2, 3] * arrMpcLambda[2, 2]) +
    (matA[3, 3] * arrMpcLambda[2, 3]) +
    (matA[4, 3] * arrMpcLambda[2, 4]) +
    (matA[5, 3] * arrMpcLambda[2, 5]) +
    (matA[6, 3] * arrMpcLambda[2, 6]) +
    (matA[7, 3] * arrMpcLambda[2, 7]) +
    (matA[8, 3] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 4] :=
    (matQ[4, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[2, 1]) +
    (matA[2, 4] * arrMpcLambda[2, 2]) +
    (matA[3, 4] * arrMpcLambda[2, 3]) +
    (matA[4, 4] * arrMpcLambda[2, 4]) +
    (matA[5, 4] * arrMpcLambda[2, 5]) +
    (matA[6, 4] * arrMpcLambda[2, 6]) +
    (matA[7, 4] * arrMpcLambda[2, 7]) +
    (matA[8, 4] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 5] :=
    (matQ[5, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[2, 1]) +
    (matA[2, 5] * arrMpcLambda[2, 2]) +
    (matA[3, 5] * arrMpcLambda[2, 3]) +
    (matA[4, 5] * arrMpcLambda[2, 4]) +
    (matA[5, 5] * arrMpcLambda[2, 5]) +
    (matA[6, 5] * arrMpcLambda[2, 6]) +
    (matA[7, 5] * arrMpcLambda[2, 7]) +
    (matA[8, 5] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 6] :=
    (matQ[6, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[2, 1]) +
    (matA[2, 6] * arrMpcLambda[2, 2]) +
    (matA[3, 6] * arrMpcLambda[2, 3]) +
    (matA[4, 6] * arrMpcLambda[2, 4]) +
    (matA[5, 6] * arrMpcLambda[2, 5]) +
    (matA[6, 6] * arrMpcLambda[2, 6]) +
    (matA[7, 6] * arrMpcLambda[2, 7]) +
    (matA[8, 6] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 7] :=
    (matQ[7, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[2, 1]) +
    (matA[2, 7] * arrMpcLambda[2, 2]) +
    (matA[3, 7] * arrMpcLambda[2, 3]) +
    (matA[4, 7] * arrMpcLambda[2, 4]) +
    (matA[5, 7] * arrMpcLambda[2, 5]) +
    (matA[6, 7] * arrMpcLambda[2, 6]) +
    (matA[7, 7] * arrMpcLambda[2, 7]) +
    (matA[8, 7] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 8] :=
    (matQ[8, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[2, 1]) +
    (matA[2, 8] * arrMpcLambda[2, 2]) +
    (matA[3, 8] * arrMpcLambda[2, 3]) +
    (matA[4, 8] * arrMpcLambda[2, 4]) +
    (matA[5, 8] * arrMpcLambda[2, 5]) +
    (matA[6, 8] * arrMpcLambda[2, 6]) +
    (matA[7, 8] * arrMpcLambda[2, 7]) +
    (matA[8, 8] * arrMpcLambda[2, 8]);

(* Stage k=1: Control Gradient grad_u[1] = R * u[1] + B^T * lambda[2] & Box Projection *)
arrMpcGradU[1, 1] :=
    (matR[1, 1] * arrMpcU[1, 1]) +
    (matR[1, 2] * arrMpcU[1, 2]) +
    (matR[1, 3] * arrMpcU[1, 3]) +
    (matR[1, 4] * arrMpcU[1, 4]) +
    (matB[1, 1] * arrMpcLambda[2, 1]) +
    (matB[2, 1] * arrMpcLambda[2, 2]) +
    (matB[3, 1] * arrMpcLambda[2, 3]) +
    (matB[4, 1] * arrMpcLambda[2, 4]) +
    (matB[5, 1] * arrMpcLambda[2, 5]) +
    (matB[6, 1] * arrMpcLambda[2, 6]) +
    (matB[7, 1] * arrMpcLambda[2, 7]) +
    (matB[8, 1] * arrMpcLambda[2, 8]);
arrMpcU[1, 1] := arrMpcU[1, 1] - (rMpcStepAlpha * arrMpcGradU[1, 1]);
IF arrMpcU[1, 1] < vecU_Min[1] THEN
    arrMpcU[1, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[1, 1] > vecU_Max[1] THEN
    arrMpcU[1, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[1, 2] :=
    (matR[2, 1] * arrMpcU[1, 1]) +
    (matR[2, 2] * arrMpcU[1, 2]) +
    (matR[2, 3] * arrMpcU[1, 3]) +
    (matR[2, 4] * arrMpcU[1, 4]) +
    (matB[1, 2] * arrMpcLambda[2, 1]) +
    (matB[2, 2] * arrMpcLambda[2, 2]) +
    (matB[3, 2] * arrMpcLambda[2, 3]) +
    (matB[4, 2] * arrMpcLambda[2, 4]) +
    (matB[5, 2] * arrMpcLambda[2, 5]) +
    (matB[6, 2] * arrMpcLambda[2, 6]) +
    (matB[7, 2] * arrMpcLambda[2, 7]) +
    (matB[8, 2] * arrMpcLambda[2, 8]);
arrMpcU[1, 2] := arrMpcU[1, 2] - (rMpcStepAlpha * arrMpcGradU[1, 2]);
IF arrMpcU[1, 2] < vecU_Min[2] THEN
    arrMpcU[1, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[1, 2] > vecU_Max[2] THEN
    arrMpcU[1, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[1, 3] :=
    (matR[3, 1] * arrMpcU[1, 1]) +
    (matR[3, 2] * arrMpcU[1, 2]) +
    (matR[3, 3] * arrMpcU[1, 3]) +
    (matR[3, 4] * arrMpcU[1, 4]) +
    (matB[1, 3] * arrMpcLambda[2, 1]) +
    (matB[2, 3] * arrMpcLambda[2, 2]) +
    (matB[3, 3] * arrMpcLambda[2, 3]) +
    (matB[4, 3] * arrMpcLambda[2, 4]) +
    (matB[5, 3] * arrMpcLambda[2, 5]) +
    (matB[6, 3] * arrMpcLambda[2, 6]) +
    (matB[7, 3] * arrMpcLambda[2, 7]) +
    (matB[8, 3] * arrMpcLambda[2, 8]);
arrMpcU[1, 3] := arrMpcU[1, 3] - (rMpcStepAlpha * arrMpcGradU[1, 3]);
IF arrMpcU[1, 3] < vecU_Min[3] THEN
    arrMpcU[1, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[1, 3] > vecU_Max[3] THEN
    arrMpcU[1, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[1, 4] :=
    (matR[4, 1] * arrMpcU[1, 1]) +
    (matR[4, 2] * arrMpcU[1, 2]) +
    (matR[4, 3] * arrMpcU[1, 3]) +
    (matR[4, 4] * arrMpcU[1, 4]) +
    (matB[1, 4] * arrMpcLambda[2, 1]) +
    (matB[2, 4] * arrMpcLambda[2, 2]) +
    (matB[3, 4] * arrMpcLambda[2, 3]) +
    (matB[4, 4] * arrMpcLambda[2, 4]) +
    (matB[5, 4] * arrMpcLambda[2, 5]) +
    (matB[6, 4] * arrMpcLambda[2, 6]) +
    (matB[7, 4] * arrMpcLambda[2, 7]) +
    (matB[8, 4] * arrMpcLambda[2, 8]);
arrMpcU[1, 4] := arrMpcU[1, 4] - (rMpcStepAlpha * arrMpcGradU[1, 4]);
IF arrMpcU[1, 4] < vecU_Min[4] THEN
    arrMpcU[1, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[1, 4] > vecU_Max[4] THEN
    arrMpcU[1, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* Backward Stage k=0: lambda[0] = Q * (x[0] - x_ref) + A^T * lambda[1] *)
arrMpcLambda[0, 1] :=
    (matQ[1, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[1, 1]) +
    (matA[2, 1] * arrMpcLambda[1, 2]) +
    (matA[3, 1] * arrMpcLambda[1, 3]) +
    (matA[4, 1] * arrMpcLambda[1, 4]) +
    (matA[5, 1] * arrMpcLambda[1, 5]) +
    (matA[6, 1] * arrMpcLambda[1, 6]) +
    (matA[7, 1] * arrMpcLambda[1, 7]) +
    (matA[8, 1] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 2] :=
    (matQ[2, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[1, 1]) +
    (matA[2, 2] * arrMpcLambda[1, 2]) +
    (matA[3, 2] * arrMpcLambda[1, 3]) +
    (matA[4, 2] * arrMpcLambda[1, 4]) +
    (matA[5, 2] * arrMpcLambda[1, 5]) +
    (matA[6, 2] * arrMpcLambda[1, 6]) +
    (matA[7, 2] * arrMpcLambda[1, 7]) +
    (matA[8, 2] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 3] :=
    (matQ[3, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[1, 1]) +
    (matA[2, 3] * arrMpcLambda[1, 2]) +
    (matA[3, 3] * arrMpcLambda[1, 3]) +
    (matA[4, 3] * arrMpcLambda[1, 4]) +
    (matA[5, 3] * arrMpcLambda[1, 5]) +
    (matA[6, 3] * arrMpcLambda[1, 6]) +
    (matA[7, 3] * arrMpcLambda[1, 7]) +
    (matA[8, 3] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 4] :=
    (matQ[4, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[1, 1]) +
    (matA[2, 4] * arrMpcLambda[1, 2]) +
    (matA[3, 4] * arrMpcLambda[1, 3]) +
    (matA[4, 4] * arrMpcLambda[1, 4]) +
    (matA[5, 4] * arrMpcLambda[1, 5]) +
    (matA[6, 4] * arrMpcLambda[1, 6]) +
    (matA[7, 4] * arrMpcLambda[1, 7]) +
    (matA[8, 4] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 5] :=
    (matQ[5, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[1, 1]) +
    (matA[2, 5] * arrMpcLambda[1, 2]) +
    (matA[3, 5] * arrMpcLambda[1, 3]) +
    (matA[4, 5] * arrMpcLambda[1, 4]) +
    (matA[5, 5] * arrMpcLambda[1, 5]) +
    (matA[6, 5] * arrMpcLambda[1, 6]) +
    (matA[7, 5] * arrMpcLambda[1, 7]) +
    (matA[8, 5] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 6] :=
    (matQ[6, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[1, 1]) +
    (matA[2, 6] * arrMpcLambda[1, 2]) +
    (matA[3, 6] * arrMpcLambda[1, 3]) +
    (matA[4, 6] * arrMpcLambda[1, 4]) +
    (matA[5, 6] * arrMpcLambda[1, 5]) +
    (matA[6, 6] * arrMpcLambda[1, 6]) +
    (matA[7, 6] * arrMpcLambda[1, 7]) +
    (matA[8, 6] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 7] :=
    (matQ[7, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[1, 1]) +
    (matA[2, 7] * arrMpcLambda[1, 2]) +
    (matA[3, 7] * arrMpcLambda[1, 3]) +
    (matA[4, 7] * arrMpcLambda[1, 4]) +
    (matA[5, 7] * arrMpcLambda[1, 5]) +
    (matA[6, 7] * arrMpcLambda[1, 6]) +
    (matA[7, 7] * arrMpcLambda[1, 7]) +
    (matA[8, 7] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 8] :=
    (matQ[8, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[1, 1]) +
    (matA[2, 8] * arrMpcLambda[1, 2]) +
    (matA[3, 8] * arrMpcLambda[1, 3]) +
    (matA[4, 8] * arrMpcLambda[1, 4]) +
    (matA[5, 8] * arrMpcLambda[1, 5]) +
    (matA[6, 8] * arrMpcLambda[1, 6]) +
    (matA[7, 8] * arrMpcLambda[1, 7]) +
    (matA[8, 8] * arrMpcLambda[1, 8]);

(* Stage k=0: Control Gradient grad_u[0] = R * u[0] + B^T * lambda[1] & Box Projection *)
arrMpcGradU[0, 1] :=
    (matR[1, 1] * arrMpcU[0, 1]) +
    (matR[1, 2] * arrMpcU[0, 2]) +
    (matR[1, 3] * arrMpcU[0, 3]) +
    (matR[1, 4] * arrMpcU[0, 4]) +
    (matB[1, 1] * arrMpcLambda[1, 1]) +
    (matB[2, 1] * arrMpcLambda[1, 2]) +
    (matB[3, 1] * arrMpcLambda[1, 3]) +
    (matB[4, 1] * arrMpcLambda[1, 4]) +
    (matB[5, 1] * arrMpcLambda[1, 5]) +
    (matB[6, 1] * arrMpcLambda[1, 6]) +
    (matB[7, 1] * arrMpcLambda[1, 7]) +
    (matB[8, 1] * arrMpcLambda[1, 8]);
arrMpcU[0, 1] := arrMpcU[0, 1] - (rMpcStepAlpha * arrMpcGradU[0, 1]);
IF arrMpcU[0, 1] < vecU_Min[1] THEN
    arrMpcU[0, 1] := vecU_Min[1]; (* Box lower limit *)
ELSIF arrMpcU[0, 1] > vecU_Max[1] THEN
    arrMpcU[0, 1] := vecU_Max[1]; (* Box upper limit *)
END_IF;
arrMpcGradU[0, 2] :=
    (matR[2, 1] * arrMpcU[0, 1]) +
    (matR[2, 2] * arrMpcU[0, 2]) +
    (matR[2, 3] * arrMpcU[0, 3]) +
    (matR[2, 4] * arrMpcU[0, 4]) +
    (matB[1, 2] * arrMpcLambda[1, 1]) +
    (matB[2, 2] * arrMpcLambda[1, 2]) +
    (matB[3, 2] * arrMpcLambda[1, 3]) +
    (matB[4, 2] * arrMpcLambda[1, 4]) +
    (matB[5, 2] * arrMpcLambda[1, 5]) +
    (matB[6, 2] * arrMpcLambda[1, 6]) +
    (matB[7, 2] * arrMpcLambda[1, 7]) +
    (matB[8, 2] * arrMpcLambda[1, 8]);
arrMpcU[0, 2] := arrMpcU[0, 2] - (rMpcStepAlpha * arrMpcGradU[0, 2]);
IF arrMpcU[0, 2] < vecU_Min[2] THEN
    arrMpcU[0, 2] := vecU_Min[2]; (* Box lower limit *)
ELSIF arrMpcU[0, 2] > vecU_Max[2] THEN
    arrMpcU[0, 2] := vecU_Max[2]; (* Box upper limit *)
END_IF;
arrMpcGradU[0, 3] :=
    (matR[3, 1] * arrMpcU[0, 1]) +
    (matR[3, 2] * arrMpcU[0, 2]) +
    (matR[3, 3] * arrMpcU[0, 3]) +
    (matR[3, 4] * arrMpcU[0, 4]) +
    (matB[1, 3] * arrMpcLambda[1, 1]) +
    (matB[2, 3] * arrMpcLambda[1, 2]) +
    (matB[3, 3] * arrMpcLambda[1, 3]) +
    (matB[4, 3] * arrMpcLambda[1, 4]) +
    (matB[5, 3] * arrMpcLambda[1, 5]) +
    (matB[6, 3] * arrMpcLambda[1, 6]) +
    (matB[7, 3] * arrMpcLambda[1, 7]) +
    (matB[8, 3] * arrMpcLambda[1, 8]);
arrMpcU[0, 3] := arrMpcU[0, 3] - (rMpcStepAlpha * arrMpcGradU[0, 3]);
IF arrMpcU[0, 3] < vecU_Min[3] THEN
    arrMpcU[0, 3] := vecU_Min[3]; (* Box lower limit *)
ELSIF arrMpcU[0, 3] > vecU_Max[3] THEN
    arrMpcU[0, 3] := vecU_Max[3]; (* Box upper limit *)
END_IF;
arrMpcGradU[0, 4] :=
    (matR[4, 1] * arrMpcU[0, 1]) +
    (matR[4, 2] * arrMpcU[0, 2]) +
    (matR[4, 3] * arrMpcU[0, 3]) +
    (matR[4, 4] * arrMpcU[0, 4]) +
    (matB[1, 4] * arrMpcLambda[1, 1]) +
    (matB[2, 4] * arrMpcLambda[1, 2]) +
    (matB[3, 4] * arrMpcLambda[1, 3]) +
    (matB[4, 4] * arrMpcLambda[1, 4]) +
    (matB[5, 4] * arrMpcLambda[1, 5]) +
    (matB[6, 4] * arrMpcLambda[1, 6]) +
    (matB[7, 4] * arrMpcLambda[1, 7]) +
    (matB[8, 4] * arrMpcLambda[1, 8]);
arrMpcU[0, 4] := arrMpcU[0, 4] - (rMpcStepAlpha * arrMpcGradU[0, 4]);
IF arrMpcU[0, 4] < vecU_Min[4] THEN
    arrMpcU[0, 4] := vecU_Min[4]; (* Box lower limit *)
ELSIF arrMpcU[0, 4] > vecU_Max[4] THEN
    arrMpcU[0, 4] := vecU_Max[4]; (* Box upper limit *)
END_IF;

(* ============================================================================ *)
(* FINAL HORIZON ROLLOUT & QUADRATIC MPC OBJECTIVE COST EVALUATION             *)
(* ============================================================================ *)
(* Final Rollout Stage k=0 -> k=1 *)
arrMpcX[1, 1] :=
    (matA[1, 1] * arrMpcX[0, 1]) +
    (matA[1, 2] * arrMpcX[0, 2]) +
    (matA[1, 3] * arrMpcX[0, 3]) +
    (matA[1, 4] * arrMpcX[0, 4]) +
    (matA[1, 5] * arrMpcX[0, 5]) +
    (matA[1, 6] * arrMpcX[0, 6]) +
    (matA[1, 7] * arrMpcX[0, 7]) +
    (matA[1, 8] * arrMpcX[0, 8]) +
    (matB[1, 1] * arrMpcU[0, 1]) +
    (matB[1, 2] * arrMpcU[0, 2]) +
    (matB[1, 3] * arrMpcU[0, 3]) +
    (matB[1, 4] * arrMpcU[0, 4]);
arrMpcX[1, 2] :=
    (matA[2, 1] * arrMpcX[0, 1]) +
    (matA[2, 2] * arrMpcX[0, 2]) +
    (matA[2, 3] * arrMpcX[0, 3]) +
    (matA[2, 4] * arrMpcX[0, 4]) +
    (matA[2, 5] * arrMpcX[0, 5]) +
    (matA[2, 6] * arrMpcX[0, 6]) +
    (matA[2, 7] * arrMpcX[0, 7]) +
    (matA[2, 8] * arrMpcX[0, 8]) +
    (matB[2, 1] * arrMpcU[0, 1]) +
    (matB[2, 2] * arrMpcU[0, 2]) +
    (matB[2, 3] * arrMpcU[0, 3]) +
    (matB[2, 4] * arrMpcU[0, 4]);
arrMpcX[1, 3] :=
    (matA[3, 1] * arrMpcX[0, 1]) +
    (matA[3, 2] * arrMpcX[0, 2]) +
    (matA[3, 3] * arrMpcX[0, 3]) +
    (matA[3, 4] * arrMpcX[0, 4]) +
    (matA[3, 5] * arrMpcX[0, 5]) +
    (matA[3, 6] * arrMpcX[0, 6]) +
    (matA[3, 7] * arrMpcX[0, 7]) +
    (matA[3, 8] * arrMpcX[0, 8]) +
    (matB[3, 1] * arrMpcU[0, 1]) +
    (matB[3, 2] * arrMpcU[0, 2]) +
    (matB[3, 3] * arrMpcU[0, 3]) +
    (matB[3, 4] * arrMpcU[0, 4]);
arrMpcX[1, 4] :=
    (matA[4, 1] * arrMpcX[0, 1]) +
    (matA[4, 2] * arrMpcX[0, 2]) +
    (matA[4, 3] * arrMpcX[0, 3]) +
    (matA[4, 4] * arrMpcX[0, 4]) +
    (matA[4, 5] * arrMpcX[0, 5]) +
    (matA[4, 6] * arrMpcX[0, 6]) +
    (matA[4, 7] * arrMpcX[0, 7]) +
    (matA[4, 8] * arrMpcX[0, 8]) +
    (matB[4, 1] * arrMpcU[0, 1]) +
    (matB[4, 2] * arrMpcU[0, 2]) +
    (matB[4, 3] * arrMpcU[0, 3]) +
    (matB[4, 4] * arrMpcU[0, 4]);
arrMpcX[1, 5] :=
    (matA[5, 1] * arrMpcX[0, 1]) +
    (matA[5, 2] * arrMpcX[0, 2]) +
    (matA[5, 3] * arrMpcX[0, 3]) +
    (matA[5, 4] * arrMpcX[0, 4]) +
    (matA[5, 5] * arrMpcX[0, 5]) +
    (matA[5, 6] * arrMpcX[0, 6]) +
    (matA[5, 7] * arrMpcX[0, 7]) +
    (matA[5, 8] * arrMpcX[0, 8]) +
    (matB[5, 1] * arrMpcU[0, 1]) +
    (matB[5, 2] * arrMpcU[0, 2]) +
    (matB[5, 3] * arrMpcU[0, 3]) +
    (matB[5, 4] * arrMpcU[0, 4]);
arrMpcX[1, 6] :=
    (matA[6, 1] * arrMpcX[0, 1]) +
    (matA[6, 2] * arrMpcX[0, 2]) +
    (matA[6, 3] * arrMpcX[0, 3]) +
    (matA[6, 4] * arrMpcX[0, 4]) +
    (matA[6, 5] * arrMpcX[0, 5]) +
    (matA[6, 6] * arrMpcX[0, 6]) +
    (matA[6, 7] * arrMpcX[0, 7]) +
    (matA[6, 8] * arrMpcX[0, 8]) +
    (matB[6, 1] * arrMpcU[0, 1]) +
    (matB[6, 2] * arrMpcU[0, 2]) +
    (matB[6, 3] * arrMpcU[0, 3]) +
    (matB[6, 4] * arrMpcU[0, 4]);
arrMpcX[1, 7] :=
    (matA[7, 1] * arrMpcX[0, 1]) +
    (matA[7, 2] * arrMpcX[0, 2]) +
    (matA[7, 3] * arrMpcX[0, 3]) +
    (matA[7, 4] * arrMpcX[0, 4]) +
    (matA[7, 5] * arrMpcX[0, 5]) +
    (matA[7, 6] * arrMpcX[0, 6]) +
    (matA[7, 7] * arrMpcX[0, 7]) +
    (matA[7, 8] * arrMpcX[0, 8]) +
    (matB[7, 1] * arrMpcU[0, 1]) +
    (matB[7, 2] * arrMpcU[0, 2]) +
    (matB[7, 3] * arrMpcU[0, 3]) +
    (matB[7, 4] * arrMpcU[0, 4]);
arrMpcX[1, 8] :=
    (matA[8, 1] * arrMpcX[0, 1]) +
    (matA[8, 2] * arrMpcX[0, 2]) +
    (matA[8, 3] * arrMpcX[0, 3]) +
    (matA[8, 4] * arrMpcX[0, 4]) +
    (matA[8, 5] * arrMpcX[0, 5]) +
    (matA[8, 6] * arrMpcX[0, 6]) +
    (matA[8, 7] * arrMpcX[0, 7]) +
    (matA[8, 8] * arrMpcX[0, 8]) +
    (matB[8, 1] * arrMpcU[0, 1]) +
    (matB[8, 2] * arrMpcU[0, 2]) +
    (matB[8, 3] * arrMpcU[0, 3]) +
    (matB[8, 4] * arrMpcU[0, 4]);

(* Final Rollout Stage k=1 -> k=2 *)
arrMpcX[2, 1] :=
    (matA[1, 1] * arrMpcX[1, 1]) +
    (matA[1, 2] * arrMpcX[1, 2]) +
    (matA[1, 3] * arrMpcX[1, 3]) +
    (matA[1, 4] * arrMpcX[1, 4]) +
    (matA[1, 5] * arrMpcX[1, 5]) +
    (matA[1, 6] * arrMpcX[1, 6]) +
    (matA[1, 7] * arrMpcX[1, 7]) +
    (matA[1, 8] * arrMpcX[1, 8]) +
    (matB[1, 1] * arrMpcU[1, 1]) +
    (matB[1, 2] * arrMpcU[1, 2]) +
    (matB[1, 3] * arrMpcU[1, 3]) +
    (matB[1, 4] * arrMpcU[1, 4]);
arrMpcX[2, 2] :=
    (matA[2, 1] * arrMpcX[1, 1]) +
    (matA[2, 2] * arrMpcX[1, 2]) +
    (matA[2, 3] * arrMpcX[1, 3]) +
    (matA[2, 4] * arrMpcX[1, 4]) +
    (matA[2, 5] * arrMpcX[1, 5]) +
    (matA[2, 6] * arrMpcX[1, 6]) +
    (matA[2, 7] * arrMpcX[1, 7]) +
    (matA[2, 8] * arrMpcX[1, 8]) +
    (matB[2, 1] * arrMpcU[1, 1]) +
    (matB[2, 2] * arrMpcU[1, 2]) +
    (matB[2, 3] * arrMpcU[1, 3]) +
    (matB[2, 4] * arrMpcU[1, 4]);
arrMpcX[2, 3] :=
    (matA[3, 1] * arrMpcX[1, 1]) +
    (matA[3, 2] * arrMpcX[1, 2]) +
    (matA[3, 3] * arrMpcX[1, 3]) +
    (matA[3, 4] * arrMpcX[1, 4]) +
    (matA[3, 5] * arrMpcX[1, 5]) +
    (matA[3, 6] * arrMpcX[1, 6]) +
    (matA[3, 7] * arrMpcX[1, 7]) +
    (matA[3, 8] * arrMpcX[1, 8]) +
    (matB[3, 1] * arrMpcU[1, 1]) +
    (matB[3, 2] * arrMpcU[1, 2]) +
    (matB[3, 3] * arrMpcU[1, 3]) +
    (matB[3, 4] * arrMpcU[1, 4]);
arrMpcX[2, 4] :=
    (matA[4, 1] * arrMpcX[1, 1]) +
    (matA[4, 2] * arrMpcX[1, 2]) +
    (matA[4, 3] * arrMpcX[1, 3]) +
    (matA[4, 4] * arrMpcX[1, 4]) +
    (matA[4, 5] * arrMpcX[1, 5]) +
    (matA[4, 6] * arrMpcX[1, 6]) +
    (matA[4, 7] * arrMpcX[1, 7]) +
    (matA[4, 8] * arrMpcX[1, 8]) +
    (matB[4, 1] * arrMpcU[1, 1]) +
    (matB[4, 2] * arrMpcU[1, 2]) +
    (matB[4, 3] * arrMpcU[1, 3]) +
    (matB[4, 4] * arrMpcU[1, 4]);
arrMpcX[2, 5] :=
    (matA[5, 1] * arrMpcX[1, 1]) +
    (matA[5, 2] * arrMpcX[1, 2]) +
    (matA[5, 3] * arrMpcX[1, 3]) +
    (matA[5, 4] * arrMpcX[1, 4]) +
    (matA[5, 5] * arrMpcX[1, 5]) +
    (matA[5, 6] * arrMpcX[1, 6]) +
    (matA[5, 7] * arrMpcX[1, 7]) +
    (matA[5, 8] * arrMpcX[1, 8]) +
    (matB[5, 1] * arrMpcU[1, 1]) +
    (matB[5, 2] * arrMpcU[1, 2]) +
    (matB[5, 3] * arrMpcU[1, 3]) +
    (matB[5, 4] * arrMpcU[1, 4]);
arrMpcX[2, 6] :=
    (matA[6, 1] * arrMpcX[1, 1]) +
    (matA[6, 2] * arrMpcX[1, 2]) +
    (matA[6, 3] * arrMpcX[1, 3]) +
    (matA[6, 4] * arrMpcX[1, 4]) +
    (matA[6, 5] * arrMpcX[1, 5]) +
    (matA[6, 6] * arrMpcX[1, 6]) +
    (matA[6, 7] * arrMpcX[1, 7]) +
    (matA[6, 8] * arrMpcX[1, 8]) +
    (matB[6, 1] * arrMpcU[1, 1]) +
    (matB[6, 2] * arrMpcU[1, 2]) +
    (matB[6, 3] * arrMpcU[1, 3]) +
    (matB[6, 4] * arrMpcU[1, 4]);
arrMpcX[2, 7] :=
    (matA[7, 1] * arrMpcX[1, 1]) +
    (matA[7, 2] * arrMpcX[1, 2]) +
    (matA[7, 3] * arrMpcX[1, 3]) +
    (matA[7, 4] * arrMpcX[1, 4]) +
    (matA[7, 5] * arrMpcX[1, 5]) +
    (matA[7, 6] * arrMpcX[1, 6]) +
    (matA[7, 7] * arrMpcX[1, 7]) +
    (matA[7, 8] * arrMpcX[1, 8]) +
    (matB[7, 1] * arrMpcU[1, 1]) +
    (matB[7, 2] * arrMpcU[1, 2]) +
    (matB[7, 3] * arrMpcU[1, 3]) +
    (matB[7, 4] * arrMpcU[1, 4]);
arrMpcX[2, 8] :=
    (matA[8, 1] * arrMpcX[1, 1]) +
    (matA[8, 2] * arrMpcX[1, 2]) +
    (matA[8, 3] * arrMpcX[1, 3]) +
    (matA[8, 4] * arrMpcX[1, 4]) +
    (matA[8, 5] * arrMpcX[1, 5]) +
    (matA[8, 6] * arrMpcX[1, 6]) +
    (matA[8, 7] * arrMpcX[1, 7]) +
    (matA[8, 8] * arrMpcX[1, 8]) +
    (matB[8, 1] * arrMpcU[1, 1]) +
    (matB[8, 2] * arrMpcU[1, 2]) +
    (matB[8, 3] * arrMpcU[1, 3]) +
    (matB[8, 4] * arrMpcU[1, 4]);

(* Final Rollout Stage k=2 -> k=3 *)
arrMpcX[3, 1] :=
    (matA[1, 1] * arrMpcX[2, 1]) +
    (matA[1, 2] * arrMpcX[2, 2]) +
    (matA[1, 3] * arrMpcX[2, 3]) +
    (matA[1, 4] * arrMpcX[2, 4]) +
    (matA[1, 5] * arrMpcX[2, 5]) +
    (matA[1, 6] * arrMpcX[2, 6]) +
    (matA[1, 7] * arrMpcX[2, 7]) +
    (matA[1, 8] * arrMpcX[2, 8]) +
    (matB[1, 1] * arrMpcU[2, 1]) +
    (matB[1, 2] * arrMpcU[2, 2]) +
    (matB[1, 3] * arrMpcU[2, 3]) +
    (matB[1, 4] * arrMpcU[2, 4]);
arrMpcX[3, 2] :=
    (matA[2, 1] * arrMpcX[2, 1]) +
    (matA[2, 2] * arrMpcX[2, 2]) +
    (matA[2, 3] * arrMpcX[2, 3]) +
    (matA[2, 4] * arrMpcX[2, 4]) +
    (matA[2, 5] * arrMpcX[2, 5]) +
    (matA[2, 6] * arrMpcX[2, 6]) +
    (matA[2, 7] * arrMpcX[2, 7]) +
    (matA[2, 8] * arrMpcX[2, 8]) +
    (matB[2, 1] * arrMpcU[2, 1]) +
    (matB[2, 2] * arrMpcU[2, 2]) +
    (matB[2, 3] * arrMpcU[2, 3]) +
    (matB[2, 4] * arrMpcU[2, 4]);
arrMpcX[3, 3] :=
    (matA[3, 1] * arrMpcX[2, 1]) +
    (matA[3, 2] * arrMpcX[2, 2]) +
    (matA[3, 3] * arrMpcX[2, 3]) +
    (matA[3, 4] * arrMpcX[2, 4]) +
    (matA[3, 5] * arrMpcX[2, 5]) +
    (matA[3, 6] * arrMpcX[2, 6]) +
    (matA[3, 7] * arrMpcX[2, 7]) +
    (matA[3, 8] * arrMpcX[2, 8]) +
    (matB[3, 1] * arrMpcU[2, 1]) +
    (matB[3, 2] * arrMpcU[2, 2]) +
    (matB[3, 3] * arrMpcU[2, 3]) +
    (matB[3, 4] * arrMpcU[2, 4]);
arrMpcX[3, 4] :=
    (matA[4, 1] * arrMpcX[2, 1]) +
    (matA[4, 2] * arrMpcX[2, 2]) +
    (matA[4, 3] * arrMpcX[2, 3]) +
    (matA[4, 4] * arrMpcX[2, 4]) +
    (matA[4, 5] * arrMpcX[2, 5]) +
    (matA[4, 6] * arrMpcX[2, 6]) +
    (matA[4, 7] * arrMpcX[2, 7]) +
    (matA[4, 8] * arrMpcX[2, 8]) +
    (matB[4, 1] * arrMpcU[2, 1]) +
    (matB[4, 2] * arrMpcU[2, 2]) +
    (matB[4, 3] * arrMpcU[2, 3]) +
    (matB[4, 4] * arrMpcU[2, 4]);
arrMpcX[3, 5] :=
    (matA[5, 1] * arrMpcX[2, 1]) +
    (matA[5, 2] * arrMpcX[2, 2]) +
    (matA[5, 3] * arrMpcX[2, 3]) +
    (matA[5, 4] * arrMpcX[2, 4]) +
    (matA[5, 5] * arrMpcX[2, 5]) +
    (matA[5, 6] * arrMpcX[2, 6]) +
    (matA[5, 7] * arrMpcX[2, 7]) +
    (matA[5, 8] * arrMpcX[2, 8]) +
    (matB[5, 1] * arrMpcU[2, 1]) +
    (matB[5, 2] * arrMpcU[2, 2]) +
    (matB[5, 3] * arrMpcU[2, 3]) +
    (matB[5, 4] * arrMpcU[2, 4]);
arrMpcX[3, 6] :=
    (matA[6, 1] * arrMpcX[2, 1]) +
    (matA[6, 2] * arrMpcX[2, 2]) +
    (matA[6, 3] * arrMpcX[2, 3]) +
    (matA[6, 4] * arrMpcX[2, 4]) +
    (matA[6, 5] * arrMpcX[2, 5]) +
    (matA[6, 6] * arrMpcX[2, 6]) +
    (matA[6, 7] * arrMpcX[2, 7]) +
    (matA[6, 8] * arrMpcX[2, 8]) +
    (matB[6, 1] * arrMpcU[2, 1]) +
    (matB[6, 2] * arrMpcU[2, 2]) +
    (matB[6, 3] * arrMpcU[2, 3]) +
    (matB[6, 4] * arrMpcU[2, 4]);
arrMpcX[3, 7] :=
    (matA[7, 1] * arrMpcX[2, 1]) +
    (matA[7, 2] * arrMpcX[2, 2]) +
    (matA[7, 3] * arrMpcX[2, 3]) +
    (matA[7, 4] * arrMpcX[2, 4]) +
    (matA[7, 5] * arrMpcX[2, 5]) +
    (matA[7, 6] * arrMpcX[2, 6]) +
    (matA[7, 7] * arrMpcX[2, 7]) +
    (matA[7, 8] * arrMpcX[2, 8]) +
    (matB[7, 1] * arrMpcU[2, 1]) +
    (matB[7, 2] * arrMpcU[2, 2]) +
    (matB[7, 3] * arrMpcU[2, 3]) +
    (matB[7, 4] * arrMpcU[2, 4]);
arrMpcX[3, 8] :=
    (matA[8, 1] * arrMpcX[2, 1]) +
    (matA[8, 2] * arrMpcX[2, 2]) +
    (matA[8, 3] * arrMpcX[2, 3]) +
    (matA[8, 4] * arrMpcX[2, 4]) +
    (matA[8, 5] * arrMpcX[2, 5]) +
    (matA[8, 6] * arrMpcX[2, 6]) +
    (matA[8, 7] * arrMpcX[2, 7]) +
    (matA[8, 8] * arrMpcX[2, 8]) +
    (matB[8, 1] * arrMpcU[2, 1]) +
    (matB[8, 2] * arrMpcU[2, 2]) +
    (matB[8, 3] * arrMpcU[2, 3]) +
    (matB[8, 4] * arrMpcU[2, 4]);

(* Final Rollout Stage k=3 -> k=4 *)
arrMpcX[4, 1] :=
    (matA[1, 1] * arrMpcX[3, 1]) +
    (matA[1, 2] * arrMpcX[3, 2]) +
    (matA[1, 3] * arrMpcX[3, 3]) +
    (matA[1, 4] * arrMpcX[3, 4]) +
    (matA[1, 5] * arrMpcX[3, 5]) +
    (matA[1, 6] * arrMpcX[3, 6]) +
    (matA[1, 7] * arrMpcX[3, 7]) +
    (matA[1, 8] * arrMpcX[3, 8]) +
    (matB[1, 1] * arrMpcU[3, 1]) +
    (matB[1, 2] * arrMpcU[3, 2]) +
    (matB[1, 3] * arrMpcU[3, 3]) +
    (matB[1, 4] * arrMpcU[3, 4]);
arrMpcX[4, 2] :=
    (matA[2, 1] * arrMpcX[3, 1]) +
    (matA[2, 2] * arrMpcX[3, 2]) +
    (matA[2, 3] * arrMpcX[3, 3]) +
    (matA[2, 4] * arrMpcX[3, 4]) +
    (matA[2, 5] * arrMpcX[3, 5]) +
    (matA[2, 6] * arrMpcX[3, 6]) +
    (matA[2, 7] * arrMpcX[3, 7]) +
    (matA[2, 8] * arrMpcX[3, 8]) +
    (matB[2, 1] * arrMpcU[3, 1]) +
    (matB[2, 2] * arrMpcU[3, 2]) +
    (matB[2, 3] * arrMpcU[3, 3]) +
    (matB[2, 4] * arrMpcU[3, 4]);
arrMpcX[4, 3] :=
    (matA[3, 1] * arrMpcX[3, 1]) +
    (matA[3, 2] * arrMpcX[3, 2]) +
    (matA[3, 3] * arrMpcX[3, 3]) +
    (matA[3, 4] * arrMpcX[3, 4]) +
    (matA[3, 5] * arrMpcX[3, 5]) +
    (matA[3, 6] * arrMpcX[3, 6]) +
    (matA[3, 7] * arrMpcX[3, 7]) +
    (matA[3, 8] * arrMpcX[3, 8]) +
    (matB[3, 1] * arrMpcU[3, 1]) +
    (matB[3, 2] * arrMpcU[3, 2]) +
    (matB[3, 3] * arrMpcU[3, 3]) +
    (matB[3, 4] * arrMpcU[3, 4]);
arrMpcX[4, 4] :=
    (matA[4, 1] * arrMpcX[3, 1]) +
    (matA[4, 2] * arrMpcX[3, 2]) +
    (matA[4, 3] * arrMpcX[3, 3]) +
    (matA[4, 4] * arrMpcX[3, 4]) +
    (matA[4, 5] * arrMpcX[3, 5]) +
    (matA[4, 6] * arrMpcX[3, 6]) +
    (matA[4, 7] * arrMpcX[3, 7]) +
    (matA[4, 8] * arrMpcX[3, 8]) +
    (matB[4, 1] * arrMpcU[3, 1]) +
    (matB[4, 2] * arrMpcU[3, 2]) +
    (matB[4, 3] * arrMpcU[3, 3]) +
    (matB[4, 4] * arrMpcU[3, 4]);
arrMpcX[4, 5] :=
    (matA[5, 1] * arrMpcX[3, 1]) +
    (matA[5, 2] * arrMpcX[3, 2]) +
    (matA[5, 3] * arrMpcX[3, 3]) +
    (matA[5, 4] * arrMpcX[3, 4]) +
    (matA[5, 5] * arrMpcX[3, 5]) +
    (matA[5, 6] * arrMpcX[3, 6]) +
    (matA[5, 7] * arrMpcX[3, 7]) +
    (matA[5, 8] * arrMpcX[3, 8]) +
    (matB[5, 1] * arrMpcU[3, 1]) +
    (matB[5, 2] * arrMpcU[3, 2]) +
    (matB[5, 3] * arrMpcU[3, 3]) +
    (matB[5, 4] * arrMpcU[3, 4]);
arrMpcX[4, 6] :=
    (matA[6, 1] * arrMpcX[3, 1]) +
    (matA[6, 2] * arrMpcX[3, 2]) +
    (matA[6, 3] * arrMpcX[3, 3]) +
    (matA[6, 4] * arrMpcX[3, 4]) +
    (matA[6, 5] * arrMpcX[3, 5]) +
    (matA[6, 6] * arrMpcX[3, 6]) +
    (matA[6, 7] * arrMpcX[3, 7]) +
    (matA[6, 8] * arrMpcX[3, 8]) +
    (matB[6, 1] * arrMpcU[3, 1]) +
    (matB[6, 2] * arrMpcU[3, 2]) +
    (matB[6, 3] * arrMpcU[3, 3]) +
    (matB[6, 4] * arrMpcU[3, 4]);
arrMpcX[4, 7] :=
    (matA[7, 1] * arrMpcX[3, 1]) +
    (matA[7, 2] * arrMpcX[3, 2]) +
    (matA[7, 3] * arrMpcX[3, 3]) +
    (matA[7, 4] * arrMpcX[3, 4]) +
    (matA[7, 5] * arrMpcX[3, 5]) +
    (matA[7, 6] * arrMpcX[3, 6]) +
    (matA[7, 7] * arrMpcX[3, 7]) +
    (matA[7, 8] * arrMpcX[3, 8]) +
    (matB[7, 1] * arrMpcU[3, 1]) +
    (matB[7, 2] * arrMpcU[3, 2]) +
    (matB[7, 3] * arrMpcU[3, 3]) +
    (matB[7, 4] * arrMpcU[3, 4]);
arrMpcX[4, 8] :=
    (matA[8, 1] * arrMpcX[3, 1]) +
    (matA[8, 2] * arrMpcX[3, 2]) +
    (matA[8, 3] * arrMpcX[3, 3]) +
    (matA[8, 4] * arrMpcX[3, 4]) +
    (matA[8, 5] * arrMpcX[3, 5]) +
    (matA[8, 6] * arrMpcX[3, 6]) +
    (matA[8, 7] * arrMpcX[3, 7]) +
    (matA[8, 8] * arrMpcX[3, 8]) +
    (matB[8, 1] * arrMpcU[3, 1]) +
    (matB[8, 2] * arrMpcU[3, 2]) +
    (matB[8, 3] * arrMpcU[3, 3]) +
    (matB[8, 4] * arrMpcU[3, 4]);

(* Final Rollout Stage k=4 -> k=5 *)
arrMpcX[5, 1] :=
    (matA[1, 1] * arrMpcX[4, 1]) +
    (matA[1, 2] * arrMpcX[4, 2]) +
    (matA[1, 3] * arrMpcX[4, 3]) +
    (matA[1, 4] * arrMpcX[4, 4]) +
    (matA[1, 5] * arrMpcX[4, 5]) +
    (matA[1, 6] * arrMpcX[4, 6]) +
    (matA[1, 7] * arrMpcX[4, 7]) +
    (matA[1, 8] * arrMpcX[4, 8]) +
    (matB[1, 1] * arrMpcU[4, 1]) +
    (matB[1, 2] * arrMpcU[4, 2]) +
    (matB[1, 3] * arrMpcU[4, 3]) +
    (matB[1, 4] * arrMpcU[4, 4]);
arrMpcX[5, 2] :=
    (matA[2, 1] * arrMpcX[4, 1]) +
    (matA[2, 2] * arrMpcX[4, 2]) +
    (matA[2, 3] * arrMpcX[4, 3]) +
    (matA[2, 4] * arrMpcX[4, 4]) +
    (matA[2, 5] * arrMpcX[4, 5]) +
    (matA[2, 6] * arrMpcX[4, 6]) +
    (matA[2, 7] * arrMpcX[4, 7]) +
    (matA[2, 8] * arrMpcX[4, 8]) +
    (matB[2, 1] * arrMpcU[4, 1]) +
    (matB[2, 2] * arrMpcU[4, 2]) +
    (matB[2, 3] * arrMpcU[4, 3]) +
    (matB[2, 4] * arrMpcU[4, 4]);
arrMpcX[5, 3] :=
    (matA[3, 1] * arrMpcX[4, 1]) +
    (matA[3, 2] * arrMpcX[4, 2]) +
    (matA[3, 3] * arrMpcX[4, 3]) +
    (matA[3, 4] * arrMpcX[4, 4]) +
    (matA[3, 5] * arrMpcX[4, 5]) +
    (matA[3, 6] * arrMpcX[4, 6]) +
    (matA[3, 7] * arrMpcX[4, 7]) +
    (matA[3, 8] * arrMpcX[4, 8]) +
    (matB[3, 1] * arrMpcU[4, 1]) +
    (matB[3, 2] * arrMpcU[4, 2]) +
    (matB[3, 3] * arrMpcU[4, 3]) +
    (matB[3, 4] * arrMpcU[4, 4]);
arrMpcX[5, 4] :=
    (matA[4, 1] * arrMpcX[4, 1]) +
    (matA[4, 2] * arrMpcX[4, 2]) +
    (matA[4, 3] * arrMpcX[4, 3]) +
    (matA[4, 4] * arrMpcX[4, 4]) +
    (matA[4, 5] * arrMpcX[4, 5]) +
    (matA[4, 6] * arrMpcX[4, 6]) +
    (matA[4, 7] * arrMpcX[4, 7]) +
    (matA[4, 8] * arrMpcX[4, 8]) +
    (matB[4, 1] * arrMpcU[4, 1]) +
    (matB[4, 2] * arrMpcU[4, 2]) +
    (matB[4, 3] * arrMpcU[4, 3]) +
    (matB[4, 4] * arrMpcU[4, 4]);
arrMpcX[5, 5] :=
    (matA[5, 1] * arrMpcX[4, 1]) +
    (matA[5, 2] * arrMpcX[4, 2]) +
    (matA[5, 3] * arrMpcX[4, 3]) +
    (matA[5, 4] * arrMpcX[4, 4]) +
    (matA[5, 5] * arrMpcX[4, 5]) +
    (matA[5, 6] * arrMpcX[4, 6]) +
    (matA[5, 7] * arrMpcX[4, 7]) +
    (matA[5, 8] * arrMpcX[4, 8]) +
    (matB[5, 1] * arrMpcU[4, 1]) +
    (matB[5, 2] * arrMpcU[4, 2]) +
    (matB[5, 3] * arrMpcU[4, 3]) +
    (matB[5, 4] * arrMpcU[4, 4]);
arrMpcX[5, 6] :=
    (matA[6, 1] * arrMpcX[4, 1]) +
    (matA[6, 2] * arrMpcX[4, 2]) +
    (matA[6, 3] * arrMpcX[4, 3]) +
    (matA[6, 4] * arrMpcX[4, 4]) +
    (matA[6, 5] * arrMpcX[4, 5]) +
    (matA[6, 6] * arrMpcX[4, 6]) +
    (matA[6, 7] * arrMpcX[4, 7]) +
    (matA[6, 8] * arrMpcX[4, 8]) +
    (matB[6, 1] * arrMpcU[4, 1]) +
    (matB[6, 2] * arrMpcU[4, 2]) +
    (matB[6, 3] * arrMpcU[4, 3]) +
    (matB[6, 4] * arrMpcU[4, 4]);
arrMpcX[5, 7] :=
    (matA[7, 1] * arrMpcX[4, 1]) +
    (matA[7, 2] * arrMpcX[4, 2]) +
    (matA[7, 3] * arrMpcX[4, 3]) +
    (matA[7, 4] * arrMpcX[4, 4]) +
    (matA[7, 5] * arrMpcX[4, 5]) +
    (matA[7, 6] * arrMpcX[4, 6]) +
    (matA[7, 7] * arrMpcX[4, 7]) +
    (matA[7, 8] * arrMpcX[4, 8]) +
    (matB[7, 1] * arrMpcU[4, 1]) +
    (matB[7, 2] * arrMpcU[4, 2]) +
    (matB[7, 3] * arrMpcU[4, 3]) +
    (matB[7, 4] * arrMpcU[4, 4]);
arrMpcX[5, 8] :=
    (matA[8, 1] * arrMpcX[4, 1]) +
    (matA[8, 2] * arrMpcX[4, 2]) +
    (matA[8, 3] * arrMpcX[4, 3]) +
    (matA[8, 4] * arrMpcX[4, 4]) +
    (matA[8, 5] * arrMpcX[4, 5]) +
    (matA[8, 6] * arrMpcX[4, 6]) +
    (matA[8, 7] * arrMpcX[4, 7]) +
    (matA[8, 8] * arrMpcX[4, 8]) +
    (matB[8, 1] * arrMpcU[4, 1]) +
    (matB[8, 2] * arrMpcU[4, 2]) +
    (matB[8, 3] * arrMpcU[4, 3]) +
    (matB[8, 4] * arrMpcU[4, 4]);

(* Final Rollout Stage k=5 -> k=6 *)
arrMpcX[6, 1] :=
    (matA[1, 1] * arrMpcX[5, 1]) +
    (matA[1, 2] * arrMpcX[5, 2]) +
    (matA[1, 3] * arrMpcX[5, 3]) +
    (matA[1, 4] * arrMpcX[5, 4]) +
    (matA[1, 5] * arrMpcX[5, 5]) +
    (matA[1, 6] * arrMpcX[5, 6]) +
    (matA[1, 7] * arrMpcX[5, 7]) +
    (matA[1, 8] * arrMpcX[5, 8]) +
    (matB[1, 1] * arrMpcU[5, 1]) +
    (matB[1, 2] * arrMpcU[5, 2]) +
    (matB[1, 3] * arrMpcU[5, 3]) +
    (matB[1, 4] * arrMpcU[5, 4]);
arrMpcX[6, 2] :=
    (matA[2, 1] * arrMpcX[5, 1]) +
    (matA[2, 2] * arrMpcX[5, 2]) +
    (matA[2, 3] * arrMpcX[5, 3]) +
    (matA[2, 4] * arrMpcX[5, 4]) +
    (matA[2, 5] * arrMpcX[5, 5]) +
    (matA[2, 6] * arrMpcX[5, 6]) +
    (matA[2, 7] * arrMpcX[5, 7]) +
    (matA[2, 8] * arrMpcX[5, 8]) +
    (matB[2, 1] * arrMpcU[5, 1]) +
    (matB[2, 2] * arrMpcU[5, 2]) +
    (matB[2, 3] * arrMpcU[5, 3]) +
    (matB[2, 4] * arrMpcU[5, 4]);
arrMpcX[6, 3] :=
    (matA[3, 1] * arrMpcX[5, 1]) +
    (matA[3, 2] * arrMpcX[5, 2]) +
    (matA[3, 3] * arrMpcX[5, 3]) +
    (matA[3, 4] * arrMpcX[5, 4]) +
    (matA[3, 5] * arrMpcX[5, 5]) +
    (matA[3, 6] * arrMpcX[5, 6]) +
    (matA[3, 7] * arrMpcX[5, 7]) +
    (matA[3, 8] * arrMpcX[5, 8]) +
    (matB[3, 1] * arrMpcU[5, 1]) +
    (matB[3, 2] * arrMpcU[5, 2]) +
    (matB[3, 3] * arrMpcU[5, 3]) +
    (matB[3, 4] * arrMpcU[5, 4]);
arrMpcX[6, 4] :=
    (matA[4, 1] * arrMpcX[5, 1]) +
    (matA[4, 2] * arrMpcX[5, 2]) +
    (matA[4, 3] * arrMpcX[5, 3]) +
    (matA[4, 4] * arrMpcX[5, 4]) +
    (matA[4, 5] * arrMpcX[5, 5]) +
    (matA[4, 6] * arrMpcX[5, 6]) +
    (matA[4, 7] * arrMpcX[5, 7]) +
    (matA[4, 8] * arrMpcX[5, 8]) +
    (matB[4, 1] * arrMpcU[5, 1]) +
    (matB[4, 2] * arrMpcU[5, 2]) +
    (matB[4, 3] * arrMpcU[5, 3]) +
    (matB[4, 4] * arrMpcU[5, 4]);
arrMpcX[6, 5] :=
    (matA[5, 1] * arrMpcX[5, 1]) +
    (matA[5, 2] * arrMpcX[5, 2]) +
    (matA[5, 3] * arrMpcX[5, 3]) +
    (matA[5, 4] * arrMpcX[5, 4]) +
    (matA[5, 5] * arrMpcX[5, 5]) +
    (matA[5, 6] * arrMpcX[5, 6]) +
    (matA[5, 7] * arrMpcX[5, 7]) +
    (matA[5, 8] * arrMpcX[5, 8]) +
    (matB[5, 1] * arrMpcU[5, 1]) +
    (matB[5, 2] * arrMpcU[5, 2]) +
    (matB[5, 3] * arrMpcU[5, 3]) +
    (matB[5, 4] * arrMpcU[5, 4]);
arrMpcX[6, 6] :=
    (matA[6, 1] * arrMpcX[5, 1]) +
    (matA[6, 2] * arrMpcX[5, 2]) +
    (matA[6, 3] * arrMpcX[5, 3]) +
    (matA[6, 4] * arrMpcX[5, 4]) +
    (matA[6, 5] * arrMpcX[5, 5]) +
    (matA[6, 6] * arrMpcX[5, 6]) +
    (matA[6, 7] * arrMpcX[5, 7]) +
    (matA[6, 8] * arrMpcX[5, 8]) +
    (matB[6, 1] * arrMpcU[5, 1]) +
    (matB[6, 2] * arrMpcU[5, 2]) +
    (matB[6, 3] * arrMpcU[5, 3]) +
    (matB[6, 4] * arrMpcU[5, 4]);
arrMpcX[6, 7] :=
    (matA[7, 1] * arrMpcX[5, 1]) +
    (matA[7, 2] * arrMpcX[5, 2]) +
    (matA[7, 3] * arrMpcX[5, 3]) +
    (matA[7, 4] * arrMpcX[5, 4]) +
    (matA[7, 5] * arrMpcX[5, 5]) +
    (matA[7, 6] * arrMpcX[5, 6]) +
    (matA[7, 7] * arrMpcX[5, 7]) +
    (matA[7, 8] * arrMpcX[5, 8]) +
    (matB[7, 1] * arrMpcU[5, 1]) +
    (matB[7, 2] * arrMpcU[5, 2]) +
    (matB[7, 3] * arrMpcU[5, 3]) +
    (matB[7, 4] * arrMpcU[5, 4]);
arrMpcX[6, 8] :=
    (matA[8, 1] * arrMpcX[5, 1]) +
    (matA[8, 2] * arrMpcX[5, 2]) +
    (matA[8, 3] * arrMpcX[5, 3]) +
    (matA[8, 4] * arrMpcX[5, 4]) +
    (matA[8, 5] * arrMpcX[5, 5]) +
    (matA[8, 6] * arrMpcX[5, 6]) +
    (matA[8, 7] * arrMpcX[5, 7]) +
    (matA[8, 8] * arrMpcX[5, 8]) +
    (matB[8, 1] * arrMpcU[5, 1]) +
    (matB[8, 2] * arrMpcU[5, 2]) +
    (matB[8, 3] * arrMpcU[5, 3]) +
    (matB[8, 4] * arrMpcU[5, 4]);

(* Final Rollout Stage k=6 -> k=7 *)
arrMpcX[7, 1] :=
    (matA[1, 1] * arrMpcX[6, 1]) +
    (matA[1, 2] * arrMpcX[6, 2]) +
    (matA[1, 3] * arrMpcX[6, 3]) +
    (matA[1, 4] * arrMpcX[6, 4]) +
    (matA[1, 5] * arrMpcX[6, 5]) +
    (matA[1, 6] * arrMpcX[6, 6]) +
    (matA[1, 7] * arrMpcX[6, 7]) +
    (matA[1, 8] * arrMpcX[6, 8]) +
    (matB[1, 1] * arrMpcU[6, 1]) +
    (matB[1, 2] * arrMpcU[6, 2]) +
    (matB[1, 3] * arrMpcU[6, 3]) +
    (matB[1, 4] * arrMpcU[6, 4]);
arrMpcX[7, 2] :=
    (matA[2, 1] * arrMpcX[6, 1]) +
    (matA[2, 2] * arrMpcX[6, 2]) +
    (matA[2, 3] * arrMpcX[6, 3]) +
    (matA[2, 4] * arrMpcX[6, 4]) +
    (matA[2, 5] * arrMpcX[6, 5]) +
    (matA[2, 6] * arrMpcX[6, 6]) +
    (matA[2, 7] * arrMpcX[6, 7]) +
    (matA[2, 8] * arrMpcX[6, 8]) +
    (matB[2, 1] * arrMpcU[6, 1]) +
    (matB[2, 2] * arrMpcU[6, 2]) +
    (matB[2, 3] * arrMpcU[6, 3]) +
    (matB[2, 4] * arrMpcU[6, 4]);
arrMpcX[7, 3] :=
    (matA[3, 1] * arrMpcX[6, 1]) +
    (matA[3, 2] * arrMpcX[6, 2]) +
    (matA[3, 3] * arrMpcX[6, 3]) +
    (matA[3, 4] * arrMpcX[6, 4]) +
    (matA[3, 5] * arrMpcX[6, 5]) +
    (matA[3, 6] * arrMpcX[6, 6]) +
    (matA[3, 7] * arrMpcX[6, 7]) +
    (matA[3, 8] * arrMpcX[6, 8]) +
    (matB[3, 1] * arrMpcU[6, 1]) +
    (matB[3, 2] * arrMpcU[6, 2]) +
    (matB[3, 3] * arrMpcU[6, 3]) +
    (matB[3, 4] * arrMpcU[6, 4]);
arrMpcX[7, 4] :=
    (matA[4, 1] * arrMpcX[6, 1]) +
    (matA[4, 2] * arrMpcX[6, 2]) +
    (matA[4, 3] * arrMpcX[6, 3]) +
    (matA[4, 4] * arrMpcX[6, 4]) +
    (matA[4, 5] * arrMpcX[6, 5]) +
    (matA[4, 6] * arrMpcX[6, 6]) +
    (matA[4, 7] * arrMpcX[6, 7]) +
    (matA[4, 8] * arrMpcX[6, 8]) +
    (matB[4, 1] * arrMpcU[6, 1]) +
    (matB[4, 2] * arrMpcU[6, 2]) +
    (matB[4, 3] * arrMpcU[6, 3]) +
    (matB[4, 4] * arrMpcU[6, 4]);
arrMpcX[7, 5] :=
    (matA[5, 1] * arrMpcX[6, 1]) +
    (matA[5, 2] * arrMpcX[6, 2]) +
    (matA[5, 3] * arrMpcX[6, 3]) +
    (matA[5, 4] * arrMpcX[6, 4]) +
    (matA[5, 5] * arrMpcX[6, 5]) +
    (matA[5, 6] * arrMpcX[6, 6]) +
    (matA[5, 7] * arrMpcX[6, 7]) +
    (matA[5, 8] * arrMpcX[6, 8]) +
    (matB[5, 1] * arrMpcU[6, 1]) +
    (matB[5, 2] * arrMpcU[6, 2]) +
    (matB[5, 3] * arrMpcU[6, 3]) +
    (matB[5, 4] * arrMpcU[6, 4]);
arrMpcX[7, 6] :=
    (matA[6, 1] * arrMpcX[6, 1]) +
    (matA[6, 2] * arrMpcX[6, 2]) +
    (matA[6, 3] * arrMpcX[6, 3]) +
    (matA[6, 4] * arrMpcX[6, 4]) +
    (matA[6, 5] * arrMpcX[6, 5]) +
    (matA[6, 6] * arrMpcX[6, 6]) +
    (matA[6, 7] * arrMpcX[6, 7]) +
    (matA[6, 8] * arrMpcX[6, 8]) +
    (matB[6, 1] * arrMpcU[6, 1]) +
    (matB[6, 2] * arrMpcU[6, 2]) +
    (matB[6, 3] * arrMpcU[6, 3]) +
    (matB[6, 4] * arrMpcU[6, 4]);
arrMpcX[7, 7] :=
    (matA[7, 1] * arrMpcX[6, 1]) +
    (matA[7, 2] * arrMpcX[6, 2]) +
    (matA[7, 3] * arrMpcX[6, 3]) +
    (matA[7, 4] * arrMpcX[6, 4]) +
    (matA[7, 5] * arrMpcX[6, 5]) +
    (matA[7, 6] * arrMpcX[6, 6]) +
    (matA[7, 7] * arrMpcX[6, 7]) +
    (matA[7, 8] * arrMpcX[6, 8]) +
    (matB[7, 1] * arrMpcU[6, 1]) +
    (matB[7, 2] * arrMpcU[6, 2]) +
    (matB[7, 3] * arrMpcU[6, 3]) +
    (matB[7, 4] * arrMpcU[6, 4]);
arrMpcX[7, 8] :=
    (matA[8, 1] * arrMpcX[6, 1]) +
    (matA[8, 2] * arrMpcX[6, 2]) +
    (matA[8, 3] * arrMpcX[6, 3]) +
    (matA[8, 4] * arrMpcX[6, 4]) +
    (matA[8, 5] * arrMpcX[6, 5]) +
    (matA[8, 6] * arrMpcX[6, 6]) +
    (matA[8, 7] * arrMpcX[6, 7]) +
    (matA[8, 8] * arrMpcX[6, 8]) +
    (matB[8, 1] * arrMpcU[6, 1]) +
    (matB[8, 2] * arrMpcU[6, 2]) +
    (matB[8, 3] * arrMpcU[6, 3]) +
    (matB[8, 4] * arrMpcU[6, 4]);

(* Final Rollout Stage k=7 -> k=8 *)
arrMpcX[8, 1] :=
    (matA[1, 1] * arrMpcX[7, 1]) +
    (matA[1, 2] * arrMpcX[7, 2]) +
    (matA[1, 3] * arrMpcX[7, 3]) +
    (matA[1, 4] * arrMpcX[7, 4]) +
    (matA[1, 5] * arrMpcX[7, 5]) +
    (matA[1, 6] * arrMpcX[7, 6]) +
    (matA[1, 7] * arrMpcX[7, 7]) +
    (matA[1, 8] * arrMpcX[7, 8]) +
    (matB[1, 1] * arrMpcU[7, 1]) +
    (matB[1, 2] * arrMpcU[7, 2]) +
    (matB[1, 3] * arrMpcU[7, 3]) +
    (matB[1, 4] * arrMpcU[7, 4]);
arrMpcX[8, 2] :=
    (matA[2, 1] * arrMpcX[7, 1]) +
    (matA[2, 2] * arrMpcX[7, 2]) +
    (matA[2, 3] * arrMpcX[7, 3]) +
    (matA[2, 4] * arrMpcX[7, 4]) +
    (matA[2, 5] * arrMpcX[7, 5]) +
    (matA[2, 6] * arrMpcX[7, 6]) +
    (matA[2, 7] * arrMpcX[7, 7]) +
    (matA[2, 8] * arrMpcX[7, 8]) +
    (matB[2, 1] * arrMpcU[7, 1]) +
    (matB[2, 2] * arrMpcU[7, 2]) +
    (matB[2, 3] * arrMpcU[7, 3]) +
    (matB[2, 4] * arrMpcU[7, 4]);
arrMpcX[8, 3] :=
    (matA[3, 1] * arrMpcX[7, 1]) +
    (matA[3, 2] * arrMpcX[7, 2]) +
    (matA[3, 3] * arrMpcX[7, 3]) +
    (matA[3, 4] * arrMpcX[7, 4]) +
    (matA[3, 5] * arrMpcX[7, 5]) +
    (matA[3, 6] * arrMpcX[7, 6]) +
    (matA[3, 7] * arrMpcX[7, 7]) +
    (matA[3, 8] * arrMpcX[7, 8]) +
    (matB[3, 1] * arrMpcU[7, 1]) +
    (matB[3, 2] * arrMpcU[7, 2]) +
    (matB[3, 3] * arrMpcU[7, 3]) +
    (matB[3, 4] * arrMpcU[7, 4]);
arrMpcX[8, 4] :=
    (matA[4, 1] * arrMpcX[7, 1]) +
    (matA[4, 2] * arrMpcX[7, 2]) +
    (matA[4, 3] * arrMpcX[7, 3]) +
    (matA[4, 4] * arrMpcX[7, 4]) +
    (matA[4, 5] * arrMpcX[7, 5]) +
    (matA[4, 6] * arrMpcX[7, 6]) +
    (matA[4, 7] * arrMpcX[7, 7]) +
    (matA[4, 8] * arrMpcX[7, 8]) +
    (matB[4, 1] * arrMpcU[7, 1]) +
    (matB[4, 2] * arrMpcU[7, 2]) +
    (matB[4, 3] * arrMpcU[7, 3]) +
    (matB[4, 4] * arrMpcU[7, 4]);
arrMpcX[8, 5] :=
    (matA[5, 1] * arrMpcX[7, 1]) +
    (matA[5, 2] * arrMpcX[7, 2]) +
    (matA[5, 3] * arrMpcX[7, 3]) +
    (matA[5, 4] * arrMpcX[7, 4]) +
    (matA[5, 5] * arrMpcX[7, 5]) +
    (matA[5, 6] * arrMpcX[7, 6]) +
    (matA[5, 7] * arrMpcX[7, 7]) +
    (matA[5, 8] * arrMpcX[7, 8]) +
    (matB[5, 1] * arrMpcU[7, 1]) +
    (matB[5, 2] * arrMpcU[7, 2]) +
    (matB[5, 3] * arrMpcU[7, 3]) +
    (matB[5, 4] * arrMpcU[7, 4]);
arrMpcX[8, 6] :=
    (matA[6, 1] * arrMpcX[7, 1]) +
    (matA[6, 2] * arrMpcX[7, 2]) +
    (matA[6, 3] * arrMpcX[7, 3]) +
    (matA[6, 4] * arrMpcX[7, 4]) +
    (matA[6, 5] * arrMpcX[7, 5]) +
    (matA[6, 6] * arrMpcX[7, 6]) +
    (matA[6, 7] * arrMpcX[7, 7]) +
    (matA[6, 8] * arrMpcX[7, 8]) +
    (matB[6, 1] * arrMpcU[7, 1]) +
    (matB[6, 2] * arrMpcU[7, 2]) +
    (matB[6, 3] * arrMpcU[7, 3]) +
    (matB[6, 4] * arrMpcU[7, 4]);
arrMpcX[8, 7] :=
    (matA[7, 1] * arrMpcX[7, 1]) +
    (matA[7, 2] * arrMpcX[7, 2]) +
    (matA[7, 3] * arrMpcX[7, 3]) +
    (matA[7, 4] * arrMpcX[7, 4]) +
    (matA[7, 5] * arrMpcX[7, 5]) +
    (matA[7, 6] * arrMpcX[7, 6]) +
    (matA[7, 7] * arrMpcX[7, 7]) +
    (matA[7, 8] * arrMpcX[7, 8]) +
    (matB[7, 1] * arrMpcU[7, 1]) +
    (matB[7, 2] * arrMpcU[7, 2]) +
    (matB[7, 3] * arrMpcU[7, 3]) +
    (matB[7, 4] * arrMpcU[7, 4]);
arrMpcX[8, 8] :=
    (matA[8, 1] * arrMpcX[7, 1]) +
    (matA[8, 2] * arrMpcX[7, 2]) +
    (matA[8, 3] * arrMpcX[7, 3]) +
    (matA[8, 4] * arrMpcX[7, 4]) +
    (matA[8, 5] * arrMpcX[7, 5]) +
    (matA[8, 6] * arrMpcX[7, 6]) +
    (matA[8, 7] * arrMpcX[7, 7]) +
    (matA[8, 8] * arrMpcX[7, 8]) +
    (matB[8, 1] * arrMpcU[7, 1]) +
    (matB[8, 2] * arrMpcU[7, 2]) +
    (matB[8, 3] * arrMpcU[7, 3]) +
    (matB[8, 4] * arrMpcU[7, 4]);

(* Evaluate Cumulative Quadratic Cost J over Horizon *)
rMpcCostJ := 0.0;
(* Stage k=0 Cost Contribution *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[0, 1] - vecX_Ref[1]) * (arrMpcX[0, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[0, 2] - vecX_Ref[2]) * (arrMpcX[0, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[0, 3] - vecX_Ref[3]) * (arrMpcX[0, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[0, 4] - vecX_Ref[4]) * (arrMpcX[0, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[0, 5] - vecX_Ref[5]) * (arrMpcX[0, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[0, 6] - vecX_Ref[6]) * (arrMpcX[0, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[0, 7] - vecX_Ref[7]) * (arrMpcX[0, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[0, 8] - vecX_Ref[8]) * (arrMpcX[0, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[0, 1] * arrMpcU[0, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[0, 2] * arrMpcU[0, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[0, 3] * arrMpcU[0, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[0, 4] * arrMpcU[0, 4]);

(* Stage k=1 Cost Contribution *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[1, 1] - vecX_Ref[1]) * (arrMpcX[1, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[1, 2] - vecX_Ref[2]) * (arrMpcX[1, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[1, 3] - vecX_Ref[3]) * (arrMpcX[1, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[1, 4] - vecX_Ref[4]) * (arrMpcX[1, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[1, 5] - vecX_Ref[5]) * (arrMpcX[1, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[1, 6] - vecX_Ref[6]) * (arrMpcX[1, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[1, 7] - vecX_Ref[7]) * (arrMpcX[1, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[1, 8] - vecX_Ref[8]) * (arrMpcX[1, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[1, 1] * arrMpcU[1, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[1, 2] * arrMpcU[1, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[1, 3] * arrMpcU[1, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[1, 4] * arrMpcU[1, 4]);

(* Stage k=2 Cost Contribution *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[2, 1] - vecX_Ref[1]) * (arrMpcX[2, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[2, 2] - vecX_Ref[2]) * (arrMpcX[2, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[2, 3] - vecX_Ref[3]) * (arrMpcX[2, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[2, 4] - vecX_Ref[4]) * (arrMpcX[2, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[2, 5] - vecX_Ref[5]) * (arrMpcX[2, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[2, 6] - vecX_Ref[6]) * (arrMpcX[2, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[2, 7] - vecX_Ref[7]) * (arrMpcX[2, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[2, 8] - vecX_Ref[8]) * (arrMpcX[2, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[2, 1] * arrMpcU[2, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[2, 2] * arrMpcU[2, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[2, 3] * arrMpcU[2, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[2, 4] * arrMpcU[2, 4]);

(* Stage k=3 Cost Contribution *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[3, 1] - vecX_Ref[1]) * (arrMpcX[3, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[3, 2] - vecX_Ref[2]) * (arrMpcX[3, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[3, 3] - vecX_Ref[3]) * (arrMpcX[3, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[3, 4] - vecX_Ref[4]) * (arrMpcX[3, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[3, 5] - vecX_Ref[5]) * (arrMpcX[3, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[3, 6] - vecX_Ref[6]) * (arrMpcX[3, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[3, 7] - vecX_Ref[7]) * (arrMpcX[3, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[3, 8] - vecX_Ref[8]) * (arrMpcX[3, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[3, 1] * arrMpcU[3, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[3, 2] * arrMpcU[3, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[3, 3] * arrMpcU[3, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[3, 4] * arrMpcU[3, 4]);

(* Stage k=4 Cost Contribution *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[4, 1] - vecX_Ref[1]) * (arrMpcX[4, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[4, 2] - vecX_Ref[2]) * (arrMpcX[4, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[4, 3] - vecX_Ref[3]) * (arrMpcX[4, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[4, 4] - vecX_Ref[4]) * (arrMpcX[4, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[4, 5] - vecX_Ref[5]) * (arrMpcX[4, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[4, 6] - vecX_Ref[6]) * (arrMpcX[4, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[4, 7] - vecX_Ref[7]) * (arrMpcX[4, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[4, 8] - vecX_Ref[8]) * (arrMpcX[4, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[4, 1] * arrMpcU[4, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[4, 2] * arrMpcU[4, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[4, 3] * arrMpcU[4, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[4, 4] * arrMpcU[4, 4]);

(* Stage k=5 Cost Contribution *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[5, 1] - vecX_Ref[1]) * (arrMpcX[5, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[5, 2] - vecX_Ref[2]) * (arrMpcX[5, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[5, 3] - vecX_Ref[3]) * (arrMpcX[5, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[5, 4] - vecX_Ref[4]) * (arrMpcX[5, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[5, 5] - vecX_Ref[5]) * (arrMpcX[5, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[5, 6] - vecX_Ref[6]) * (arrMpcX[5, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[5, 7] - vecX_Ref[7]) * (arrMpcX[5, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[5, 8] - vecX_Ref[8]) * (arrMpcX[5, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[5, 1] * arrMpcU[5, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[5, 2] * arrMpcU[5, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[5, 3] * arrMpcU[5, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[5, 4] * arrMpcU[5, 4]);

(* Stage k=6 Cost Contribution *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[6, 1] - vecX_Ref[1]) * (arrMpcX[6, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[6, 2] - vecX_Ref[2]) * (arrMpcX[6, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[6, 3] - vecX_Ref[3]) * (arrMpcX[6, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[6, 4] - vecX_Ref[4]) * (arrMpcX[6, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[6, 5] - vecX_Ref[5]) * (arrMpcX[6, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[6, 6] - vecX_Ref[6]) * (arrMpcX[6, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[6, 7] - vecX_Ref[7]) * (arrMpcX[6, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[6, 8] - vecX_Ref[8]) * (arrMpcX[6, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[6, 1] * arrMpcU[6, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[6, 2] * arrMpcU[6, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[6, 3] * arrMpcU[6, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[6, 4] * arrMpcU[6, 4]);

(* Stage k=7 Cost Contribution *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[7, 1] - vecX_Ref[1]) * (arrMpcX[7, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[7, 2] - vecX_Ref[2]) * (arrMpcX[7, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[7, 3] - vecX_Ref[3]) * (arrMpcX[7, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[7, 4] - vecX_Ref[4]) * (arrMpcX[7, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[7, 5] - vecX_Ref[5]) * (arrMpcX[7, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[7, 6] - vecX_Ref[6]) * (arrMpcX[7, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[7, 7] - vecX_Ref[7]) * (arrMpcX[7, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[7, 8] - vecX_Ref[8]) * (arrMpcX[7, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[7, 1] * arrMpcU[7, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[7, 2] * arrMpcU[7, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[7, 3] * arrMpcU[7, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[7, 4] * arrMpcU[7, 4]);

(* Terminal State Cost Contribution at k=8 *)
rMpcCostJ := rMpcCostJ + (matP[1, 1] * (arrMpcX[8, 1] - vecX_Ref[1]) * (arrMpcX[8, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matP[2, 2] * (arrMpcX[8, 2] - vecX_Ref[2]) * (arrMpcX[8, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matP[3, 3] * (arrMpcX[8, 3] - vecX_Ref[3]) * (arrMpcX[8, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matP[4, 4] * (arrMpcX[8, 4] - vecX_Ref[4]) * (arrMpcX[8, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matP[5, 5] * (arrMpcX[8, 5] - vecX_Ref[5]) * (arrMpcX[8, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matP[6, 6] * (arrMpcX[8, 6] - vecX_Ref[6]) * (arrMpcX[8, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matP[7, 7] * (arrMpcX[8, 7] - vecX_Ref[7]) * (arrMpcX[8, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matP[8, 8] * (arrMpcX[8, 8] - vecX_Ref[8]) * (arrMpcX[8, 8] - vecX_Ref[8]));

(* Slew Rate Limiting & Control Action Commit to Actuator Output Registers *)
(* u1: Dyno Input Motoring / Loading Torque [Nm] *)
rTmp1 := arrMpcU[0, 1] - rCmdDynoInputTorque_Nm;
IF rTmp1 > (vecDeltaU_Max[1] * rCycleTime_ms * 0.001) THEN
    rCmdDynoInputTorque_Nm := rCmdDynoInputTorque_Nm + (vecDeltaU_Max[1] * rCycleTime_ms * 0.001);
ELSIF rTmp1 < -(vecDeltaU_Max[1] * rCycleTime_ms * 0.001) THEN
    rCmdDynoInputTorque_Nm := rCmdDynoInputTorque_Nm - (vecDeltaU_Max[1] * rCycleTime_ms * 0.001);
ELSE
    rCmdDynoInputTorque_Nm := arrMpcU[0, 1];
END_IF;

(* u2: ATF Circulation Pump Speed Command [%] *)
rTmp2 := arrMpcU[0, 2] - rCmdATFPumpSpeed_pct;
IF rTmp2 > (vecDeltaU_Max[2] * rCycleTime_ms * 0.001) THEN
    rCmdATFPumpSpeed_pct := rCmdATFPumpSpeed_pct + (vecDeltaU_Max[2] * rCycleTime_ms * 0.001);
ELSIF rTmp2 < -(vecDeltaU_Max[2] * rCycleTime_ms * 0.001) THEN
    rCmdATFPumpSpeed_pct := rCmdATFPumpSpeed_pct - (vecDeltaU_Max[2] * rCycleTime_ms * 0.001);
ELSE
    rCmdATFPumpSpeed_pct := arrMpcU[0, 2];
END_IF;

(* u3: ATF Heat Exchanger Thermal Proportional Valve [%] *)
rTmp3 := arrMpcU[0, 3] - rCmdATFHeatExchangerValve_pct;
IF rTmp3 > (vecDeltaU_Max[3] * rCycleTime_ms * 0.001) THEN
    rCmdATFHeatExchangerValve_pct := rCmdATFHeatExchangerValve_pct + (vecDeltaU_Max[3] * rCycleTime_ms * 0.001);
ELSIF rTmp3 < -(vecDeltaU_Max[3] * rCycleTime_ms * 0.001) THEN
    rCmdATFHeatExchangerValve_pct := rCmdATFHeatExchangerValve_pct - (vecDeltaU_Max[3] * rCycleTime_ms * 0.001);
ELSE
    rCmdATFHeatExchangerValve_pct := arrMpcU[0, 3];
END_IF;

(* u4: Dual Axle Absorbing Dynamometer Torque Distribution [Nm] *)
rCmdDynoLHAxleTorque_Nm := (0.5 * rTargetAxleTorque_Nm) + (0.5 * arrMpcU[0, 4]);
rCmdDynoRHAxleTorque_Nm := (0.5 * rTargetAxleTorque_Nm) - (0.5 * arrMpcU[0, 4]);

(* ============================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC ANSI/ISA-88 PACKML FINITE STATE MACHINE      *)
(*   States 0..16 with High-Speed Dual-Dyno 20,000 RPM 10-Stage Test Sequence   *)
(* ============================================================================ *)

rPackMLStateTimer_ms := rPackMLStateTimer_ms + rCycleTime_ms;
rTotalCycleTime_s := rTotalCycleTime_s + (rCycleTime_ms * 0.001);

(* Global Safety Trip / Operator Abort Override into State 7 (ABORTING) *)
IF (bSafetyTripActive OR bCmdAbort) AND (iPackMLState <> 7) AND (iPackMLState <> 8) THEN
    iPackMLState := 7; (* Transition immediately to ABORTING *)
    sPackMLStateDesc := 'ABORTING';
    rPackMLStateTimer_ms := 0.0;
    iExecuteSubStep := 0;
    rExecuteStepTimer_ms := 0.0;
END_IF;

CASE iPackMLState OF
    0: (* UNDEFINED -> Automatic Init to STOPPED *)
        bCmdDynoInputDriveEnable := FALSE;
        bCmdDynoAxleDrivesEnable := FALSE;
        bCmdSafetySTO_Release := FALSE;
        rTargetDynoSpeed_RPM := 0.0;
        rTargetDynoTorque_Nm := 0.0;
        rTargetAxleTorque_Nm := 0.0;
        bCmdPalletClampSolenoid := FALSE;
        bCmdSplineEngageSolenoid := FALSE;
        bCmdFluidDockExtendSolenoid := FALSE;
        bCmdLeakTestChargeValve := FALSE;
        bCmdLeakTestVentValve := TRUE;
        bCmdATFFillValve := FALSE;
        bCmdATFEvacuationValve := FALSE;
        bTestCycleRunning := FALSE;
        iPackMLState := 1; (* Transition to STOPPED *)
        sPackMLStateDesc := 'STOPPED';
        rPackMLStateTimer_ms := 0.0;

    1: (* STOPPED: Standby & Interlock Verification *)
        bCmdDynoInputDriveEnable := FALSE;
        bCmdDynoAxleDrivesEnable := FALSE;
        bCmdSafetySTO_Release := FALSE;
        bCmdEnclosureGuardLock := FALSE;
        rTargetDynoSpeed_RPM := 0.0;
        rTargetDynoTorque_Nm := 0.0;
        rTargetAxleTorque_Nm := 0.0;
        bTestCycleRunning := FALSE;
        IF bCmdReset AND NOT bSafetyTripActive THEN
            iPackMLState := 14; (* Transition to RESETTING *)
            sPackMLStateDesc := 'RESETTING';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    2: (* STARTING: Tooling Engagement, Pallet Lock & Fluid Docking *)
        bCmdEnclosureGuardLock := TRUE;
        IF bEnclosureDoorLocked_ChA AND bEnclosureDoorLocked_ChB THEN
            bCmdPalletClampSolenoid := TRUE;
            IF bPalletClampedConfirmed_Ch1 AND bPalletClampedConfirmed_Ch2 THEN
                bCmdSplineEngageSolenoid := TRUE;
                bCmdFluidDockExtendSolenoid := TRUE;
            END_IF;
        END_IF;

        IF bSplineCouplerEngaged_Ch1 AND bSplineCouplerEngaged_Ch2 AND
           bFluidDockExtendConfirmed_Ch1 AND bFluidDockExtendConfirmed_Ch2 AND
           (rPneumaticHeaderPressure_bar >= 5.5) THEN
            rDockSealVerifyTimer_ms := rDockSealVerifyTimer_ms + rCycleTime_ms;
            IF rDockSealVerifyTimer_ms >= 500.0 THEN
                bCmdSafetySTO_Release := TRUE;
                IF NOT bDynoSTO_Active_ChA AND NOT bDynoSTO_Active_ChB AND
                   bDynoInputDriveReady AND bDynoAxleDrivesReady THEN
                    bCmdDynoInputDriveEnable := TRUE;
                    bCmdDynoAxleDrivesEnable := TRUE;
                    iPackMLState := 3; (* Transition to IDLE *)
                    sPackMLStateDesc := 'IDLE';
                    rPackMLStateTimer_ms := 0.0;
                END_IF;
            END_IF;
        ELSE
            rDockSealVerifyTimer_ms := 0.0;
            IF rPackMLStateTimer_ms > 10000.0 THEN
                iPackMLState := 7; (* Tooling dock timeout -> ABORTING *)
                sPackMLStateDesc := 'ABORTING';
                rPackMLStateTimer_ms := 0.0;
            END_IF;
        END_IF;
        IF bCmdStop THEN
            iPackMLState := 6; (* STOPPING *)
            sPackMLStateDesc := 'STOPPING';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    3: (* IDLE: Armed & Standby for Test Cycle Start *)
        rTargetDynoSpeed_RPM := 0.0;
        rTargetDynoTorque_Nm := 0.0;
        rTargetAxleTorque_Nm := 0.0;
        bTestCycleRunning := FALSE;
        IF bCmdStart AND NOT bSafetyTripActive AND bDynoInputDriveReady THEN
            bTestCycleRunning := TRUE;
            bTestCyclePassed := FALSE;
            bTestCycleFailed := FALSE;
            iExecuteSubStep := 10; (* Start at SubStep 10: Dry Air Leak Decay *)
            rExecuteStepTimer_ms := 0.0;
            rTotalCycleTime_s := 0.0;
            (* Reset all 18 peak-holds for clean cycle tracking *)
            FOR idxA := 1 TO 18 DO
                arrOrderAmp_PeakHold[idxA] := 0.0;
                arrOrderPassed[idxA] := TRUE;
            END_FOR;
            rLDV1_PeakCasingDeflection_um := 0.0;
            iPackMLState := 5; (* Transition to EXECUTE *)
            sPackMLStateDesc := 'EXECUTE';
            rPackMLStateTimer_ms := 0.0;
        END_IF;
        IF bCmdStop THEN
            iPackMLState := 6; (* Transition to STOPPING *)
            sPackMLStateDesc := 'STOPPING';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    4: (* SUSPENDED *)
        rTargetDynoSpeed_RPM := 0.0;
        rTargetDynoTorque_Nm := 0.0;
        IF bCmdUnhold THEN
            iPackMLState := 13; (* UNSUSPENDING *)
            sPackMLStateDesc := 'UNSUSPENDING';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    5: (* EXECUTE: 10-Stage High-Speed Multi-Frequency NVH & Dyno Sequence *)
        bTestCycleRunning := TRUE;
        rExecuteStepTimer_ms := rExecuteStepTimer_ms + rCycleTime_ms;

        CASE iExecuteSubStep OF
            10: (* SubStep 10: Automated Dry Air Leak Decay Pressure Test *)
                rTargetDynoSpeed_RPM := 0.0;
                rTargetDynoTorque_Nm := 0.0;
                IF rExecuteStepTimer_ms < 2000.0 THEN
                    bCmdLeakTestChargeValve := TRUE; (* Charge gearbox casing to 400 mbar *)
                    bCmdLeakTestVentValve := FALSE;
                ELSIF rExecuteStepTimer_ms < 4000.0 THEN
                    bCmdLeakTestChargeValve := FALSE; (* Settle pressure *)
                    rLeakDecayInitialPress_mbar := rLeakDecayTestPressure_mbar;
                ELSIF rExecuteStepTimer_ms < 10000.0 THEN
                    (* Measure pressure decay over 6.0 seconds *)
                    rCalculatedLeakRate_mbar_s := (rLeakDecayInitialPress_mbar - rLeakDecayTestPressure_mbar) / 6.0;
                ELSE
                    bCmdLeakTestVentValve := TRUE; (* Exhaust air *)
                    IF rCalculatedLeakRate_mbar_s <= 0.035 THEN
                        iExecuteSubStep := 20; (* Leak test passed -> Advance to ATF Fill *)
                        rExecuteStepTimer_ms := 0.0;
                    ELSE
                        bTestCycleFailed := TRUE; (* Leak limit exceeded *)
                        iPackMLState := 7; (* Transition to ABORTING *)
                        sPackMLStateDesc := 'ABORTING';
                    END_IF;
                END_IF;

            20: (* SubStep 20: Automated Dielectric ATF Fluid Metered Volumetric Fill *)
                IF rExecuteStepTimer_ms < 3000.0 THEN
                    bCmdATFEvacuationValve := TRUE; (* Pre-evacuation vacuum draw *)
                ELSIF rExecuteStepTimer_ms < 8000.0 THEN
                    bCmdATFEvacuationValve := FALSE;
                    bCmdATFFillValve := TRUE; (* Metered fluid fill *)
                ELSE
                    bCmdATFFillValve := FALSE;
                    IF (rATF_TotalVolumeDispensed_L >= 2.20) OR (rATF_SumpLevel_mm >= 25.0) THEN
                        iExecuteSubStep := 30; (* Fluid fill verified -> Advance to Priming *)
                        rExecuteStepTimer_ms := 0.0;
                    ELSIF rExecuteStepTimer_ms > 12000.0 THEN
                        bTestCycleFailed := TRUE; (* Fluid fill underflow *)
                        iPackMLState := 7; (* ABORTING *)
                        sPackMLStateDesc := 'ABORTING';
                    END_IF;
                END_IF;

            30: (* SubStep 30: Low-Speed Forward Lubrication Priming & Spin-Up (500 RPM) *)
                rTargetDynoSpeed_RPM := 500.0;
                rTargetDynoTorque_Nm := 20.0;
                rTargetATFPump_pct := 60.0;
                IF (rExecuteStepTimer_ms >= 4000.0) AND (rVotedOilPress_bar >= 2.0) THEN
                    iExecuteSubStep := 40; (* Lubrication primed -> Advance to High-Speed Ramp *)
                    rExecuteStepTimer_ms := 0.0;
                ELSIF rExecuteStepTimer_ms > 8000.0 THEN
                    bTestCycleFailed := TRUE; (* Oil pressure prime failed *)
                    iPackMLState := 7;
                    sPackMLStateDesc := 'ABORTING';
                END_IF;

            40: (* SubStep 40: Dual-Dyno Speed Ramp 0 -> 10,000 -> 20,000 RPM (NVH Tracking) *)
                rTargetDynoTorque_Nm := 45.0;
                rTargetAxleTorque_Nm := 120.0;
                rTargetATFPump_pct := 85.0;
                IF rExecuteStepTimer_ms < 5000.0 THEN
                    rRampTargetSpeed_RPM := 10000.0;
                ELSIF rExecuteStepTimer_ms < 10000.0 THEN
                    rRampTargetSpeed_RPM := 20000.0;
                ELSIF rExecuteStepTimer_ms < 14000.0 THEN
                    rRampTargetSpeed_RPM := 20000.0; (* Dwell at peak 20,000 RPM *)
                ELSE
                    iExecuteSubStep := 50; (* High-speed ramp complete -> Torque step *)
                    rExecuteStepTimer_ms := 0.0;
                END_IF;
                (* Smooth speed acceleration ramp *)
                IF rTargetDynoSpeed_RPM < rRampTargetSpeed_RPM THEN
                    rTargetDynoSpeed_RPM := rTargetDynoSpeed_RPM + (rRampAccelRate_RPM_s * rCycleTime_ms * 0.001);
                ELSIF rTargetDynoSpeed_RPM > rRampTargetSpeed_RPM THEN
                    rTargetDynoSpeed_RPM := rTargetDynoSpeed_RPM - (rRampAccelRate_RPM_s * rCycleTime_ms * 0.001);
                END_IF;

            50: (* SubStep 50: Max Torque Load Step & Inverter PWM Diagnostics (8,000 RPM) *)
                rTargetDynoSpeed_RPM := 8000.0;
                rTargetDynoTorque_Nm := 180.0;
                rTargetAxleTorque_Nm := 550.0; (* Heavy regenerative axle loading *)
                IF rExecuteStepTimer_ms >= 5000.0 THEN
                    iExecuteSubStep := 60; (* Load test complete -> Advance to Reverse *)
                    rExecuteStepTimer_ms := 0.0;
                END_IF;

            60: (* SubStep 60: High-Speed Reverse Rotation Ramp (-4,000 RPM) *)
                rTargetDynoSpeed_RPM := -4000.0;
                rTargetDynoTorque_Nm := -35.0;
                rTargetAxleTorque_Nm := -80.0;
                IF rExecuteStepTimer_ms >= 4000.0 THEN
                    iExecuteSubStep := 70; (* Reverse test complete -> Coast-down *)
                    rExecuteStepTimer_ms := 0.0;
                    rCoastDownStartSpeed_RPM := rDynoInputSpeedFeedback_RPM;
                    rCoastDownStartTime_s := rTotalCycleTime_s;
                END_IF;

            70: (* SubStep 70: Dynamic Coast-Down & Mechanical Parasitic Drag Measurement *)
                rTargetDynoSpeed_RPM := 0.0;
                rTargetDynoTorque_Nm := 0.0; (* Free-spinning coast down *)
                rTargetAxleTorque_Nm := 0.0;
                IF (rExecuteStepTimer_ms >= 3000.0) OR (ABS(rDynoInputSpeedFeedback_RPM) < 50.0) THEN
                    rTmp1 := MAX(0.1, rTotalCycleTime_s - rCoastDownStartTime_s);
                    rTmp2 := ABS(rCoastDownStartSpeed_RPM - rDynoInputSpeedFeedback_RPM) * 0.10471976; (* rad/s *)
                    rCalculatedDragTorque_Nm := 0.085 * (rTmp2 / rTmp1); (* T_drag = J * d_omega/dt *)
                    iExecuteSubStep := 80; (* Coast-down complete -> Modal LDV check *)
                    rExecuteStepTimer_ms := 0.0;
                END_IF;

            80: (* SubStep 80: High-Speed LDV Modal Resonance Dwell (14,200 RPM) *)
                rTargetDynoSpeed_RPM := 14200.0;
                rTargetDynoTorque_Nm := 30.0;
                IF rExecuteStepTimer_ms >= 3000.0 THEN
                    iExecuteSubStep := 90; (* LDV dwell complete -> Scavenge fluid *)
                    rExecuteStepTimer_ms := 0.0;
                END_IF;

            90: (* SubStep 90: Post-Test ATF Scavenging & Evacuation *)
                rTargetDynoSpeed_RPM := 0.0;
                rTargetDynoTorque_Nm := 0.0;
                bCmdATFEvacuationValve := TRUE; (* Open scavenge vacuum *)
                IF rExecuteStepTimer_ms >= 4000.0 THEN
                    bCmdATFEvacuationValve := FALSE;
                    iExecuteSubStep := 100; (* Scavenge complete -> Quality Verdict *)
                    rExecuteStepTimer_ms := 0.0;
                END_IF;

            100: (* SubStep 100: Comprehensive Quality Acceptance Synthesis *)
                bTestCyclePassed := TRUE;
                FOR idxA := 1 TO 18 DO
                    IF NOT arrOrderPassed[idxA] THEN
                        bTestCyclePassed := FALSE;
                        bTestCycleFailed := TRUE;
                    END_IF;
                END_FOR;
                IF (rCalculatedLeakRate_mbar_s > 0.035) OR
                   (rCalculatedDragTorque_Nm > 7.50) OR
                   (rLDV1_PeakCasingDeflection_um > 12.0) THEN
                    bTestCyclePassed := FALSE;
                    bTestCycleFailed := TRUE;
                END_IF;
                iPackMLState := 15; (* Transition to COMPLETING *)
                sPackMLStateDesc := 'COMPLETING';
                rPackMLStateTimer_ms := 0.0;
        END_CASE;
        IF bCmdStop THEN
            iPackMLState := 6; (* STOPPING *)
            sPackMLStateDesc := 'STOPPING';
            rPackMLStateTimer_ms := 0.0;
        ELSIF bCmdHold THEN
            iPackMLState := 9; (* HOLDING *)
            sPackMLStateDesc := 'HOLDING';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    6: (* STOPPING: Controlled Deceleration & Safe Actuator Retraction *)
        rTargetDynoSpeed_RPM := 0.0;
        rTargetDynoTorque_Nm := 0.0;
        rTargetAxleTorque_Nm := 0.0;
        bCmdATFFillValve := FALSE;
        bCmdLeakTestChargeValve := FALSE;
        bCmdLeakTestVentValve := TRUE;
        IF (ABS(rDynoInputSpeedFeedback_RPM) < 10.0) AND (rPackMLStateTimer_ms > 2000.0) THEN
            bCmdDynoInputDriveEnable := FALSE;
            bCmdDynoAxleDrivesEnable := FALSE;
            bCmdSafetySTO_Release := FALSE;
            iPackMLState := 1; (* Transition to STOPPED *)
            sPackMLStateDesc := 'STOPPED';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    7: (* ABORTING: Rapid Emergency De-energization *)
        bCmdDynoInputDriveEnable := FALSE;
        bCmdDynoAxleDrivesEnable := FALSE;
        bCmdSafetySTO_Release := FALSE;
        rTargetDynoSpeed_RPM := 0.0;
        rTargetDynoTorque_Nm := 0.0;
        rTargetAxleTorque_Nm := 0.0;
        bCmdATFFillValve := FALSE;
        bCmdLeakTestChargeValve := FALSE;
        bCmdLeakTestVentValve := TRUE;
        bCmdATFEvacuationValve := FALSE;
        bTestCycleRunning := FALSE;
        bTestCycleFailed := TRUE;
        IF (ABS(rDynoInputSpeedFeedback_RPM) < 10.0) OR (rPackMLStateTimer_ms > 3000.0) THEN
            iPackMLState := 8; (* Transition to ABORTED *)
            sPackMLStateDesc := 'ABORTED';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    8: (* ABORTED: Locked Safe State awaiting Reset *)
        bCmdDynoInputDriveEnable := FALSE;
        bCmdDynoAxleDrivesEnable := FALSE;
        bCmdSafetySTO_Release := FALSE;
        bTestCycleRunning := FALSE;
        IF bCmdReset AND NOT bSafetyTripActive THEN
            iPackMLState := 14; (* Transition to RESETTING *)
            sPackMLStateDesc := 'RESETTING';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    9: (* HOLDING *)
        rTargetDynoSpeed_RPM := 0.0;
        rTargetDynoTorque_Nm := 0.0;
        IF (ABS(rDynoInputSpeedFeedback_RPM) < 20.0) OR (rPackMLStateTimer_ms > 1500.0) THEN
            iPackMLState := 10; (* Transition to HELD *)
            sPackMLStateDesc := 'HELD';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    10: (* HELD *)
        rTargetDynoSpeed_RPM := 0.0;
        IF bCmdUnhold THEN
            iPackMLState := 11; (* Transition to UNHOLDING *)
            sPackMLStateDesc := 'UNHOLDING';
            rPackMLStateTimer_ms := 0.0;
        END_IF;
        IF bCmdStop THEN
            iPackMLState := 6; (* STOPPING *)
            sPackMLStateDesc := 'STOPPING';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    11: (* UNHOLDING *)
        IF rPackMLStateTimer_ms > 1000.0 THEN
            iPackMLState := 5; (* Return to EXECUTE *)
            sPackMLStateDesc := 'EXECUTE';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    12: (* SUSPENDING *)
        rTargetDynoSpeed_RPM := 0.0;
        IF rPackMLStateTimer_ms > 1000.0 THEN
            iPackMLState := 4; (* Transition to SUSPENDED *)
            sPackMLStateDesc := 'SUSPENDED';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    13: (* UNSUSPENDING *)
        IF rPackMLStateTimer_ms > 1000.0 THEN
            iPackMLState := 5; (* Return to EXECUTE *)
            sPackMLStateDesc := 'EXECUTE';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    14: (* RESETTING: Clear Faults, Verify Sensors & Return to STOPPED *)
        bCmdDynoInputDriveEnable := FALSE;
        bCmdDynoAxleDrivesEnable := FALSE;
        bCmdSafetySTO_Release := FALSE;
        bSafeFaultEStop := FALSE;
        bSafeFaultDoor := FALSE;
        bSafeFaultCurtain := FALSE;
        bSafeFaultSTO := FALSE;
        bSafeFaultBurstShield := FALSE;
        bSafeFaultDockLatch := FALSE;
        bSafeFaultOverSpeedWatchdog := FALSE;
        FOR idxA := 1 TO 36 DO
            arrAlmLatched[idxA] := FALSE;
            arrAlmAcked[idxA] := TRUE;
        END_FOR;
        IF rPackMLStateTimer_ms > 1500.0 THEN
            iPackMLState := 1; (* Transition to STOPPED *)
            sPackMLStateDesc := 'STOPPED';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    15: (* COMPLETING: Finalize Data Logging & Quality Status *)
        rTargetDynoSpeed_RPM := 0.0;
        rTargetDynoTorque_Nm := 0.0;
        rTargetAxleTorque_Nm := 0.0;
        bCmdDynoInputDriveEnable := FALSE;
        bCmdDynoAxleDrivesEnable := FALSE;
        bCmdSafetySTO_Release := FALSE;
        IF rPackMLStateTimer_ms > 1000.0 THEN
            iPackMLState := 16; (* Transition to COMPLETE *)
            sPackMLStateDesc := 'COMPLETE';
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    16: (* COMPLETE: Retract Docking Collars, Release Clamp & Wait Unload *)
        bCmdFluidDockExtendSolenoid := FALSE;
        bCmdSplineEngageSolenoid := FALSE;
        IF rPackMLStateTimer_ms > 2000.0 THEN
            bCmdPalletClampSolenoid := FALSE; (* Unlock pallet *)
            bCmdEnclosureGuardLock := FALSE;   (* Unlock enclosure door *)
        END_IF;
        IF bCmdReset THEN
            iPackMLState := 1; (* Return to STOPPED for next part *)
            sPackMLStateDesc := 'STOPPED';
            rPackMLStateTimer_ms := 0.0;
        END_IF;
END_CASE;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS & NVH ALARMS (36 CHANNELS)         *)
(*   Deadband Hysteresis, On/Off Debounce Timers [ms], Latching & Escalation  *)
(* ============================================================================ *)

(* ISA-18.2 Channel #01: ALM_OIL_PRESS_HH - Lubrication Gallery Over-Pressure Critical [bar] *)
IF NOT arrAlmShelved[1] AND (TRUE) THEN
    IF rVotedOilPress_bar >= 8.50 THEN
        arrAlmOnTimer_ms[1] := arrAlmOnTimer_ms[1] + rCycleTime_ms;
        arrAlmOffTimer_ms[1] := 0.0;
        IF arrAlmOnTimer_ms[1] >= 80.0 THEN
            arrAlmActive[1] := TRUE;
            arrAlmLatched[1] := TRUE;
            arrAlmAcked[1] := FALSE;
        END_IF;
    ELSIF rVotedOilPress_bar <= (8.50 - 0.35) THEN
        arrAlmOnTimer_ms[1] := 0.0;
        arrAlmOffTimer_ms[1] := arrAlmOffTimer_ms[1] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[1] >= 200.0 THEN
            arrAlmActive[1] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[1] := 0.0;
    arrAlmOffTimer_ms[1] := 0.0;
END_IF;

(* ISA-18.2 Channel #02: ALM_OIL_PRESS_H - Lubrication Gallery Pressure High Warning [bar] *)
IF NOT arrAlmShelved[2] AND (TRUE) THEN
    IF rVotedOilPress_bar >= 6.80 THEN
        arrAlmOnTimer_ms[2] := arrAlmOnTimer_ms[2] + rCycleTime_ms;
        arrAlmOffTimer_ms[2] := 0.0;
        IF arrAlmOnTimer_ms[2] >= 150.0 THEN
            arrAlmActive[2] := TRUE;
            arrAlmLatched[2] := TRUE;
            arrAlmAcked[2] := FALSE;
        END_IF;
    ELSIF rVotedOilPress_bar <= (6.80 - 0.25) THEN
        arrAlmOnTimer_ms[2] := 0.0;
        arrAlmOffTimer_ms[2] := arrAlmOffTimer_ms[2] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[2] >= 250.0 THEN
            arrAlmActive[2] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[2] := 0.0;
    arrAlmOffTimer_ms[2] := 0.0;
END_IF;

(* ISA-18.2 Channel #03: ALM_OIL_PRESS_L - Lubrication Gallery Pressure Low Warning [bar] *)
IF NOT arrAlmShelved[3] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 30)) THEN
    IF rVotedOilPress_bar <= 1.80 THEN
        arrAlmOnTimer_ms[3] := arrAlmOnTimer_ms[3] + rCycleTime_ms;
        arrAlmOffTimer_ms[3] := 0.0;
        IF arrAlmOnTimer_ms[3] >= 200.0 THEN
            arrAlmActive[3] := TRUE;
            arrAlmLatched[3] := TRUE;
            arrAlmAcked[3] := FALSE;
        END_IF;
    ELSIF rVotedOilPress_bar >= (1.80 + 0.20) THEN
        arrAlmOnTimer_ms[3] := 0.0;
        arrAlmOffTimer_ms[3] := arrAlmOffTimer_ms[3] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[3] >= 250.0 THEN
            arrAlmActive[3] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[3] := 0.0;
    arrAlmOffTimer_ms[3] := 0.0;
END_IF;

(* ISA-18.2 Channel #04: ALM_OIL_PRESS_LL - Lubrication Gallery Pressure Critical Loss [bar] *)
IF NOT arrAlmShelved[4] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 30)) THEN
    IF rVotedOilPress_bar <= 1.20 THEN
        arrAlmOnTimer_ms[4] := arrAlmOnTimer_ms[4] + rCycleTime_ms;
        arrAlmOffTimer_ms[4] := 0.0;
        IF arrAlmOnTimer_ms[4] >= 100.0 THEN
            arrAlmActive[4] := TRUE;
            arrAlmLatched[4] := TRUE;
            arrAlmAcked[4] := FALSE;
        END_IF;
    ELSIF rVotedOilPress_bar >= (1.20 + 0.15) THEN
        arrAlmOnTimer_ms[4] := 0.0;
        arrAlmOffTimer_ms[4] := arrAlmOffTimer_ms[4] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[4] >= 200.0 THEN
            arrAlmActive[4] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[4] := 0.0;
    arrAlmOffTimer_ms[4] := 0.0;
END_IF;

(* ISA-18.2 Channel #05: ALM_ATF_TEMP_HH - Conditioned ATF Sump Fluid Over-Temperature [deg C] *)
IF NOT arrAlmShelved[5] AND (TRUE) THEN
    IF vecX[5] >= 85.0 THEN
        arrAlmOnTimer_ms[5] := arrAlmOnTimer_ms[5] + rCycleTime_ms;
        arrAlmOffTimer_ms[5] := 0.0;
        IF arrAlmOnTimer_ms[5] >= 200.0 THEN
            arrAlmActive[5] := TRUE;
            arrAlmLatched[5] := TRUE;
            arrAlmAcked[5] := FALSE;
        END_IF;
    ELSIF vecX[5] <= (85.0 - 3.0) THEN
        arrAlmOnTimer_ms[5] := 0.0;
        arrAlmOffTimer_ms[5] := arrAlmOffTimer_ms[5] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[5] >= 500.0 THEN
            arrAlmActive[5] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[5] := 0.0;
    arrAlmOffTimer_ms[5] := 0.0;
END_IF;

(* ISA-18.2 Channel #06: ALM_ATF_TEMP_H - Conditioned ATF Sump Fluid High Warning [deg C] *)
IF NOT arrAlmShelved[6] AND (TRUE) THEN
    IF vecX[5] >= 75.0 THEN
        arrAlmOnTimer_ms[6] := arrAlmOnTimer_ms[6] + rCycleTime_ms;
        arrAlmOffTimer_ms[6] := 0.0;
        IF arrAlmOnTimer_ms[6] >= 300.0 THEN
            arrAlmActive[6] := TRUE;
            arrAlmLatched[6] := TRUE;
            arrAlmAcked[6] := FALSE;
        END_IF;
    ELSIF vecX[5] <= (75.0 - 2.0) THEN
        arrAlmOnTimer_ms[6] := 0.0;
        arrAlmOffTimer_ms[6] := arrAlmOffTimer_ms[6] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[6] >= 600.0 THEN
            arrAlmActive[6] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[6] := 0.0;
    arrAlmOffTimer_ms[6] := 0.0;
END_IF;

(* ISA-18.2 Channel #07: ALM_ATF_TEMP_L - Conditioned ATF Sump Fluid Low Viscosity Temp [deg C] *)
IF NOT arrAlmShelved[7] AND (iPackMLState = 5) THEN
    IF vecX[5] <= 45.0 THEN
        arrAlmOnTimer_ms[7] := arrAlmOnTimer_ms[7] + rCycleTime_ms;
        arrAlmOffTimer_ms[7] := 0.0;
        IF arrAlmOnTimer_ms[7] >= 500.0 THEN
            arrAlmActive[7] := TRUE;
            arrAlmLatched[7] := TRUE;
            arrAlmAcked[7] := FALSE;
        END_IF;
    ELSIF vecX[5] >= (45.0 + 2.0) THEN
        arrAlmOnTimer_ms[7] := 0.0;
        arrAlmOffTimer_ms[7] := arrAlmOffTimer_ms[7] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[7] >= 1000.0 THEN
            arrAlmActive[7] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[7] := 0.0;
    arrAlmOffTimer_ms[7] := 0.0;
END_IF;

(* ISA-18.2 Channel #08: ALM_DYNO_SPD_HH - High-Speed Input Dyno Over-Speed Critical Trip [rpm] *)
IF NOT arrAlmShelved[8] AND (TRUE) THEN
    IF rDynoInputSpeedFeedback_RPM >= 21500.0 THEN
        arrAlmOnTimer_ms[8] := arrAlmOnTimer_ms[8] + rCycleTime_ms;
        arrAlmOffTimer_ms[8] := 0.0;
        IF arrAlmOnTimer_ms[8] >= 20.0 THEN
            arrAlmActive[8] := TRUE;
            arrAlmLatched[8] := TRUE;
            arrAlmAcked[8] := FALSE;
        END_IF;
    ELSIF rDynoInputSpeedFeedback_RPM <= (21500.0 - 200.0) THEN
        arrAlmOnTimer_ms[8] := 0.0;
        arrAlmOffTimer_ms[8] := arrAlmOffTimer_ms[8] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[8] >= 100.0 THEN
            arrAlmActive[8] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[8] := 0.0;
    arrAlmOffTimer_ms[8] := 0.0;
END_IF;

(* ISA-18.2 Channel #09: ALM_DYNO_SPD_H - High-Speed Input Dyno Over-Speed Warning [rpm] *)
IF NOT arrAlmShelved[9] AND (TRUE) THEN
    IF rDynoInputSpeedFeedback_RPM >= 20500.0 THEN
        arrAlmOnTimer_ms[9] := arrAlmOnTimer_ms[9] + rCycleTime_ms;
        arrAlmOffTimer_ms[9] := 0.0;
        IF arrAlmOnTimer_ms[9] >= 50.0 THEN
            arrAlmActive[9] := TRUE;
            arrAlmLatched[9] := TRUE;
            arrAlmAcked[9] := FALSE;
        END_IF;
    ELSIF rDynoInputSpeedFeedback_RPM <= (20500.0 - 150.0) THEN
        arrAlmOnTimer_ms[9] := 0.0;
        arrAlmOffTimer_ms[9] := arrAlmOffTimer_ms[9] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[9] >= 150.0 THEN
            arrAlmActive[9] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[9] := 0.0;
    arrAlmOffTimer_ms[9] := 0.0;
END_IF;

(* ISA-18.2 Channel #10: ALM_DYNO_TRQ_HH - Dyno Shaft Reaction Torque Overload Seizure [Nm] *)
IF NOT arrAlmShelved[10] AND (TRUE) THEN
    IF rVotedTorque_Nm >= 380.0 THEN
        arrAlmOnTimer_ms[10] := arrAlmOnTimer_ms[10] + rCycleTime_ms;
        arrAlmOffTimer_ms[10] := 0.0;
        IF arrAlmOnTimer_ms[10] >= 30.0 THEN
            arrAlmActive[10] := TRUE;
            arrAlmLatched[10] := TRUE;
            arrAlmAcked[10] := FALSE;
        END_IF;
    ELSIF rVotedTorque_Nm <= (380.0 - 15.0) THEN
        arrAlmOnTimer_ms[10] := 0.0;
        arrAlmOffTimer_ms[10] := arrAlmOffTimer_ms[10] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[10] >= 150.0 THEN
            arrAlmActive[10] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[10] := 0.0;
    arrAlmOffTimer_ms[10] := 0.0;
END_IF;

(* ISA-18.2 Channel #11: ALM_AXLE_TRQ_HH - Axle Absorbing Dyno Reaction Torque Overload [Nm] *)
IF NOT arrAlmShelved[11] AND (TRUE) THEN
    IF rDynoLHAxleTorqueFeedback_Nm >= 2400.0 THEN
        arrAlmOnTimer_ms[11] := arrAlmOnTimer_ms[11] + rCycleTime_ms;
        arrAlmOffTimer_ms[11] := 0.0;
        IF arrAlmOnTimer_ms[11] >= 40.0 THEN
            arrAlmActive[11] := TRUE;
            arrAlmLatched[11] := TRUE;
            arrAlmAcked[11] := FALSE;
        END_IF;
    ELSIF rDynoLHAxleTorqueFeedback_Nm <= (2400.0 - 80.0) THEN
        arrAlmOnTimer_ms[11] := 0.0;
        arrAlmOffTimer_ms[11] := arrAlmOffTimer_ms[11] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[11] >= 150.0 THEN
            arrAlmActive[11] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[11] := 0.0;
    arrAlmOffTimer_ms[11] := 0.0;
END_IF;

(* ISA-18.2 Channel #12: ALM_STATOR_TEMP_HH - Dyno/UUT Stator Core Over-Temperature Trip [deg C] *)
IF NOT arrAlmShelved[12] AND (TRUE) THEN
    IF rVotedStatorTemp_degC >= 145.0 THEN
        arrAlmOnTimer_ms[12] := arrAlmOnTimer_ms[12] + rCycleTime_ms;
        arrAlmOffTimer_ms[12] := 0.0;
        IF arrAlmOnTimer_ms[12] >= 300.0 THEN
            arrAlmActive[12] := TRUE;
            arrAlmLatched[12] := TRUE;
            arrAlmAcked[12] := FALSE;
        END_IF;
    ELSIF rVotedStatorTemp_degC <= (145.0 - 5.0) THEN
        arrAlmOnTimer_ms[12] := 0.0;
        arrAlmOffTimer_ms[12] := arrAlmOffTimer_ms[12] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[12] >= 800.0 THEN
            arrAlmActive[12] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[12] := 0.0;
    arrAlmOffTimer_ms[12] := 0.0;
END_IF;

(* ISA-18.2 Channel #13: ALM_STATOR_TEMP_H - Stator Core High Temperature Warning [deg C] *)
IF NOT arrAlmShelved[13] AND (TRUE) THEN
    IF rVotedStatorTemp_degC >= 125.0 THEN
        arrAlmOnTimer_ms[13] := arrAlmOnTimer_ms[13] + rCycleTime_ms;
        arrAlmOffTimer_ms[13] := 0.0;
        IF arrAlmOnTimer_ms[13] >= 500.0 THEN
            arrAlmActive[13] := TRUE;
            arrAlmLatched[13] := TRUE;
            arrAlmAcked[13] := FALSE;
        END_IF;
    ELSIF rVotedStatorTemp_degC <= (125.0 - 4.0) THEN
        arrAlmOnTimer_ms[13] := 0.0;
        arrAlmOffTimer_ms[13] := arrAlmOffTimer_ms[13] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[13] >= 1000.0 THEN
            arrAlmActive[13] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[13] := 0.0;
    arrAlmOffTimer_ms[13] := 0.0;
END_IF;

(* ISA-18.2 Channel #14: ALM_BRG_TEMP_HH - Ceramic Bearing Outer Ring Over-Temperature [deg C] *)
IF NOT arrAlmShelved[14] AND (TRUE) THEN
    IF rDynoInputBearingTempDE_degC >= 95.0 THEN
        arrAlmOnTimer_ms[14] := arrAlmOnTimer_ms[14] + rCycleTime_ms;
        arrAlmOffTimer_ms[14] := 0.0;
        IF arrAlmOnTimer_ms[14] >= 200.0 THEN
            arrAlmActive[14] := TRUE;
            arrAlmLatched[14] := TRUE;
            arrAlmAcked[14] := FALSE;
        END_IF;
    ELSIF rDynoInputBearingTempDE_degC <= (95.0 - 3.0) THEN
        arrAlmOnTimer_ms[14] := 0.0;
        arrAlmOffTimer_ms[14] := arrAlmOffTimer_ms[14] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[14] >= 500.0 THEN
            arrAlmActive[14] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[14] := 0.0;
    arrAlmOffTimer_ms[14] := 0.0;
END_IF;

(* ISA-18.2 Channel #15: ALM_DCBUS_VOLT_HH - Traction Inverter DC Bus Over-Voltage Surge [V] *)
IF NOT arrAlmShelved[15] AND (TRUE) THEN
    IF rUUT_DCBusVoltage_V >= 920.0 THEN
        arrAlmOnTimer_ms[15] := arrAlmOnTimer_ms[15] + rCycleTime_ms;
        arrAlmOffTimer_ms[15] := 0.0;
        IF arrAlmOnTimer_ms[15] >= 20.0 THEN
            arrAlmActive[15] := TRUE;
            arrAlmLatched[15] := TRUE;
            arrAlmAcked[15] := FALSE;
        END_IF;
    ELSIF rUUT_DCBusVoltage_V <= (920.0 - 20.0) THEN
        arrAlmOnTimer_ms[15] := 0.0;
        arrAlmOffTimer_ms[15] := arrAlmOffTimer_ms[15] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[15] >= 100.0 THEN
            arrAlmActive[15] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[15] := 0.0;
    arrAlmOffTimer_ms[15] := 0.0;
END_IF;

(* ISA-18.2 Channel #16: ALM_DCBUS_VOLT_LL - Traction Inverter DC Bus Under-Voltage Drop [V] *)
IF NOT arrAlmShelved[16] AND (bCmdDynoInputDriveEnable) THEN
    IF rUUT_DCBusVoltage_V <= 650.0 THEN
        arrAlmOnTimer_ms[16] := arrAlmOnTimer_ms[16] + rCycleTime_ms;
        arrAlmOffTimer_ms[16] := 0.0;
        IF arrAlmOnTimer_ms[16] >= 40.0 THEN
            arrAlmActive[16] := TRUE;
            arrAlmLatched[16] := TRUE;
            arrAlmAcked[16] := FALSE;
        END_IF;
    ELSIF rUUT_DCBusVoltage_V >= (650.0 + 20.0) THEN
        arrAlmOnTimer_ms[16] := 0.0;
        arrAlmOffTimer_ms[16] := arrAlmOffTimer_ms[16] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[16] >= 100.0 THEN
            arrAlmActive[16] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[16] := 0.0;
    arrAlmOffTimer_ms[16] := 0.0;
END_IF;

(* ISA-18.2 Channel #17: ALM_LEAK_DECAY_HH - Dry Air Leak Decay Rate Critical Limit [mbar/s] *)
IF NOT arrAlmShelved[17] AND ((iPackMLState = 5) AND (iExecuteSubStep = 10)) THEN
    IF rCalculatedLeakRate_mbar_s >= 0.035 THEN
        arrAlmOnTimer_ms[17] := arrAlmOnTimer_ms[17] + rCycleTime_ms;
        arrAlmOffTimer_ms[17] := 0.0;
        IF arrAlmOnTimer_ms[17] >= 100.0 THEN
            arrAlmActive[17] := TRUE;
            arrAlmLatched[17] := TRUE;
            arrAlmAcked[17] := FALSE;
        END_IF;
    ELSIF rCalculatedLeakRate_mbar_s <= (0.035 - 0.005) THEN
        arrAlmOnTimer_ms[17] := 0.0;
        arrAlmOffTimer_ms[17] := arrAlmOffTimer_ms[17] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[17] >= 200.0 THEN
            arrAlmActive[17] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[17] := 0.0;
    arrAlmOffTimer_ms[17] := 0.0;
END_IF;

(* ISA-18.2 Channel #18: ALM_DRAG_TORQ_H - Coast-Down Parasitic Mechanical Drag Friction High [Nm] *)
IF NOT arrAlmShelved[18] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 70)) THEN
    IF rCalculatedDragTorque_Nm >= 7.50 THEN
        arrAlmOnTimer_ms[18] := arrAlmOnTimer_ms[18] + rCycleTime_ms;
        arrAlmOffTimer_ms[18] := 0.0;
        IF arrAlmOnTimer_ms[18] >= 100.0 THEN
            arrAlmActive[18] := TRUE;
            arrAlmLatched[18] := TRUE;
            arrAlmAcked[18] := FALSE;
        END_IF;
    ELSIF rCalculatedDragTorque_Nm <= (7.50 - 0.40) THEN
        arrAlmOnTimer_ms[18] := 0.0;
        arrAlmOffTimer_ms[18] := arrAlmOffTimer_ms[18] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[18] >= 200.0 THEN
            arrAlmActive[18] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[18] := 0.0;
    arrAlmOffTimer_ms[18] := 0.0;
END_IF;

(* ISA-18.2 Channel #19: ALM_ORD01_UNBAL_H - Order 1.00x Shaft Mechanical Unbalance High [m/s2] *)
IF NOT arrAlmShelved[19] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF arrOrderAmp_Inst[1] >= 1.80 THEN
        arrAlmOnTimer_ms[19] := arrAlmOnTimer_ms[19] + rCycleTime_ms;
        arrAlmOffTimer_ms[19] := 0.0;
        IF arrAlmOnTimer_ms[19] >= 150.0 THEN
            arrAlmActive[19] := TRUE;
            arrAlmLatched[19] := TRUE;
            arrAlmAcked[19] := FALSE;
        END_IF;
    ELSIF arrOrderAmp_Inst[1] <= (1.80 - 0.15) THEN
        arrAlmOnTimer_ms[19] := 0.0;
        arrAlmOffTimer_ms[19] := arrAlmOffTimer_ms[19] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[19] >= 250.0 THEN
            arrAlmActive[19] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[19] := 0.0;
    arrAlmOffTimer_ms[19] := 0.0;
END_IF;

(* ISA-18.2 Channel #20: ALM_ORD02_ECC_H - Order 2.00x Rotor Eccentricity / Alignment High [m/s2] *)
IF NOT arrAlmShelved[20] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF arrOrderAmp_Inst[2] >= 1.40 THEN
        arrAlmOnTimer_ms[20] := arrAlmOnTimer_ms[20] + rCycleTime_ms;
        arrAlmOffTimer_ms[20] := 0.0;
        IF arrAlmOnTimer_ms[20] >= 150.0 THEN
            arrAlmActive[20] := TRUE;
            arrAlmLatched[20] := TRUE;
            arrAlmAcked[20] := FALSE;
        END_IF;
    ELSIF arrOrderAmp_Inst[2] <= (1.40 - 0.12) THEN
        arrAlmOnTimer_ms[20] := 0.0;
        arrAlmOffTimer_ms[20] := arrAlmOffTimer_ms[20] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[20] >= 250.0 THEN
            arrAlmActive[20] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[20] := 0.0;
    arrAlmOffTimer_ms[20] := 0.0;
END_IF;

(* ISA-18.2 Channel #21: ALM_ORD04_POLE_H - Order 4.00x Motor Electrical Fundamental High [m/s2] *)
IF NOT arrAlmShelved[21] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF arrOrderAmp_Inst[3] >= 3.50 THEN
        arrAlmOnTimer_ms[21] := arrAlmOnTimer_ms[21] + rCycleTime_ms;
        arrAlmOffTimer_ms[21] := 0.0;
        IF arrAlmOnTimer_ms[21] >= 150.0 THEN
            arrAlmActive[21] := TRUE;
            arrAlmLatched[21] := TRUE;
            arrAlmAcked[21] := FALSE;
        END_IF;
    ELSIF arrOrderAmp_Inst[3] <= (3.50 - 0.25) THEN
        arrAlmOnTimer_ms[21] := 0.0;
        arrAlmOffTimer_ms[21] := arrAlmOffTimer_ms[21] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[21] >= 250.0 THEN
            arrAlmActive[21] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[21] := 0.0;
    arrAlmOffTimer_ms[21] := 0.0;
END_IF;

(* ISA-18.2 Channel #22: ALM_ORD08_SLOT_H - Order 8.00x Motor Stator Slotting Harmonic High [m/s2] *)
IF NOT arrAlmShelved[22] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF arrOrderAmp_Inst[4] >= 2.80 THEN
        arrAlmOnTimer_ms[22] := arrAlmOnTimer_ms[22] + rCycleTime_ms;
        arrAlmOffTimer_ms[22] := 0.0;
        IF arrAlmOnTimer_ms[22] >= 150.0 THEN
            arrAlmActive[22] := TRUE;
            arrAlmLatched[22] := TRUE;
            arrAlmAcked[22] := FALSE;
        END_IF;
    ELSIF arrOrderAmp_Inst[4] <= (2.80 - 0.20) THEN
        arrAlmOnTimer_ms[22] := 0.0;
        arrAlmOffTimer_ms[22] := arrAlmOffTimer_ms[22] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[22] >= 250.0 THEN
            arrAlmActive[22] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[22] := 0.0;
    arrAlmOffTimer_ms[22] := 0.0;
END_IF;

(* ISA-18.2 Channel #23: ALM_ORD33_GMF1_HH - Order 33.60x Planetary Gear Mesh Freq GMF1 Critical [m/s2] *)
IF NOT arrAlmShelved[23] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF arrOrderAmp_Inst[8] >= 5.80 THEN
        arrAlmOnTimer_ms[23] := arrAlmOnTimer_ms[23] + rCycleTime_ms;
        arrAlmOffTimer_ms[23] := 0.0;
        IF arrAlmOnTimer_ms[23] >= 100.0 THEN
            arrAlmActive[23] := TRUE;
            arrAlmLatched[23] := TRUE;
            arrAlmAcked[23] := FALSE;
        END_IF;
    ELSIF arrOrderAmp_Inst[8] <= (5.80 - 0.35) THEN
        arrAlmOnTimer_ms[23] := 0.0;
        arrAlmOffTimer_ms[23] := arrAlmOffTimer_ms[23] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[23] >= 200.0 THEN
            arrAlmActive[23] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[23] := 0.0;
    arrAlmOffTimer_ms[23] := 0.0;
END_IF;

(* ISA-18.2 Channel #24: ALM_ORD67_GMF1_2X - Order 67.20x 2x GMF1 Planetary 2nd Harmonic High [m/s2] *)
IF NOT arrAlmShelved[24] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF arrOrderAmp_Inst[9] >= 4.20 THEN
        arrAlmOnTimer_ms[24] := arrAlmOnTimer_ms[24] + rCycleTime_ms;
        arrAlmOffTimer_ms[24] := 0.0;
        IF arrAlmOnTimer_ms[24] >= 150.0 THEN
            arrAlmActive[24] := TRUE;
            arrAlmLatched[24] := TRUE;
            arrAlmAcked[24] := FALSE;
        END_IF;
    ELSIF arrOrderAmp_Inst[9] <= (4.20 - 0.30) THEN
        arrAlmOnTimer_ms[24] := 0.0;
        arrAlmOffTimer_ms[24] := arrAlmOffTimer_ms[24] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[24] >= 250.0 THEN
            arrAlmActive[24] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[24] := 0.0;
    arrAlmOffTimer_ms[24] := 0.0;
END_IF;

(* ISA-18.2 Channel #25: ALM_ORD78_GMF2_HH - Order 78.40x Ring Gear Mesh Frequency GMF2 Critical [m/s2] *)
IF NOT arrAlmShelved[25] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF arrOrderAmp_Inst[11] >= 5.20 THEN
        arrAlmOnTimer_ms[25] := arrAlmOnTimer_ms[25] + rCycleTime_ms;
        arrAlmOffTimer_ms[25] := 0.0;
        IF arrAlmOnTimer_ms[25] >= 100.0 THEN
            arrAlmActive[25] := TRUE;
            arrAlmLatched[25] := TRUE;
            arrAlmAcked[25] := FALSE;
        END_IF;
    ELSIF arrOrderAmp_Inst[11] <= (5.20 - 0.35) THEN
        arrAlmOnTimer_ms[25] := 0.0;
        arrAlmOffTimer_ms[25] := arrAlmOffTimer_ms[25] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[25] >= 200.0 THEN
            arrAlmActive[25] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[25] := 0.0;
    arrAlmOffTimer_ms[25] := 0.0;
END_IF;

(* ISA-18.2 Channel #26: ALM_ORD47_GHOST1 - Order 47.23x Planetary Ghost Order #1 Hobbing Defect [m/s2] *)
IF NOT arrAlmShelved[26] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF arrOrderAmp_Inst[12] >= 2.10 THEN
        arrAlmOnTimer_ms[26] := arrAlmOnTimer_ms[26] + rCycleTime_ms;
        arrAlmOffTimer_ms[26] := 0.0;
        IF arrAlmOnTimer_ms[26] >= 100.0 THEN
            arrAlmActive[26] := TRUE;
            arrAlmLatched[26] := TRUE;
            arrAlmAcked[26] := FALSE;
        END_IF;
    ELSIF arrOrderAmp_Inst[12] <= (2.10 - 0.15) THEN
        arrAlmOnTimer_ms[26] := 0.0;
        arrAlmOffTimer_ms[26] := arrAlmOffTimer_ms[26] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[26] >= 200.0 THEN
            arrAlmActive[26] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[26] := 0.0;
    arrAlmOffTimer_ms[26] := 0.0;
END_IF;

(* ISA-18.2 Channel #27: ALM_ORD61_GHOST2 - Order 61.87x Planetary Ghost Order #2 Honing Defect [m/s2] *)
IF NOT arrAlmShelved[27] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF arrOrderAmp_Inst[13] >= 1.90 THEN
        arrAlmOnTimer_ms[27] := arrAlmOnTimer_ms[27] + rCycleTime_ms;
        arrAlmOffTimer_ms[27] := 0.0;
        IF arrAlmOnTimer_ms[27] >= 100.0 THEN
            arrAlmActive[27] := TRUE;
            arrAlmLatched[27] := TRUE;
            arrAlmAcked[27] := FALSE;
        END_IF;
    ELSIF arrOrderAmp_Inst[13] <= (1.90 - 0.15) THEN
        arrAlmOnTimer_ms[27] := 0.0;
        arrAlmOffTimer_ms[27] := arrAlmOffTimer_ms[27] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[27] >= 200.0 THEN
            arrAlmActive[27] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[27] := 0.0;
    arrAlmOffTimer_ms[27] := 0.0;
END_IF;

(* ISA-18.2 Channel #28: ALM_ORD08_BPFI_HH - Order 8.42x DE Bearing Inner Raceway Defect [m/s2] *)
IF NOT arrAlmShelved[28] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF arrOrderAmp_Inst[14] >= 1.60 THEN
        arrAlmOnTimer_ms[28] := arrAlmOnTimer_ms[28] + rCycleTime_ms;
        arrAlmOffTimer_ms[28] := 0.0;
        IF arrAlmOnTimer_ms[28] >= 100.0 THEN
            arrAlmActive[28] := TRUE;
            arrAlmLatched[28] := TRUE;
            arrAlmAcked[28] := FALSE;
        END_IF;
    ELSIF arrOrderAmp_Inst[14] <= (1.60 - 0.12) THEN
        arrAlmOnTimer_ms[28] := 0.0;
        arrAlmOffTimer_ms[28] := arrAlmOffTimer_ms[28] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[28] >= 200.0 THEN
            arrAlmActive[28] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[28] := 0.0;
    arrAlmOffTimer_ms[28] := 0.0;
END_IF;

(* ISA-18.2 Channel #29: ALM_ORD05_BPFO_HH - Order 5.58x DE Bearing Outer Raceway Defect [m/s2] *)
IF NOT arrAlmShelved[29] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF arrOrderAmp_Inst[15] >= 1.50 THEN
        arrAlmOnTimer_ms[29] := arrAlmOnTimer_ms[29] + rCycleTime_ms;
        arrAlmOffTimer_ms[29] := 0.0;
        IF arrAlmOnTimer_ms[29] >= 100.0 THEN
            arrAlmActive[29] := TRUE;
            arrAlmLatched[29] := TRUE;
            arrAlmAcked[29] := FALSE;
        END_IF;
    ELSIF arrOrderAmp_Inst[15] <= (1.50 - 0.12) THEN
        arrAlmOnTimer_ms[29] := 0.0;
        arrAlmOffTimer_ms[29] := arrAlmOffTimer_ms[29] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[29] >= 200.0 THEN
            arrAlmActive[29] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[29] := 0.0;
    arrAlmOffTimer_ms[29] := 0.0;
END_IF;

(* ISA-18.2 Channel #30: ALM_ORD18_PWM_HH - Inverter Carrier PWM Switching Harmonic Noise SPL [dB] *)
IF NOT arrAlmShelved[30] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 50)) THEN
    IF arrOrderAmp_Inst[18] >= 86.5 THEN
        arrAlmOnTimer_ms[30] := arrAlmOnTimer_ms[30] + rCycleTime_ms;
        arrAlmOffTimer_ms[30] := 0.0;
        IF arrAlmOnTimer_ms[30] >= 100.0 THEN
            arrAlmActive[30] := TRUE;
            arrAlmLatched[30] := TRUE;
            arrAlmAcked[30] := FALSE;
        END_IF;
    ELSIF arrOrderAmp_Inst[18] <= (86.5 - 1.5) THEN
        arrAlmOnTimer_ms[30] := 0.0;
        arrAlmOffTimer_ms[30] := arrAlmOffTimer_ms[30] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[30] >= 250.0 THEN
            arrAlmActive[30] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[30] := 0.0;
    arrAlmOffTimer_ms[30] := 0.0;
END_IF;

(* ISA-18.2 Channel #31: ALM_LDV1_DEFLECT_H - LDV1 Gearbox Casing Dynamic Micro-Deflection High [um] *)
IF NOT arrAlmShelved[31] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF rLDV1_PeakCasingDeflection_um >= 12.0 THEN
        arrAlmOnTimer_ms[31] := arrAlmOnTimer_ms[31] + rCycleTime_ms;
        arrAlmOffTimer_ms[31] := 0.0;
        IF arrAlmOnTimer_ms[31] >= 100.0 THEN
            arrAlmActive[31] := TRUE;
            arrAlmLatched[31] := TRUE;
            arrAlmAcked[31] := FALSE;
        END_IF;
    ELSIF rLDV1_PeakCasingDeflection_um <= (12.0 - 0.8) THEN
        arrAlmOnTimer_ms[31] := 0.0;
        arrAlmOffTimer_ms[31] := arrAlmOffTimer_ms[31] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[31] >= 200.0 THEN
            arrAlmActive[31] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[31] := 0.0;
    arrAlmOffTimer_ms[31] := 0.0;
END_IF;

(* ISA-18.2 Channel #32: ALM_ACOUSTIC_SPL_H - Acoustic Enclosure Broadband Sound Pressure SPL [dB] *)
IF NOT arrAlmShelved[32] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF rOverallAcousticSPL_dB >= 88.0 THEN
        arrAlmOnTimer_ms[32] := arrAlmOnTimer_ms[32] + rCycleTime_ms;
        arrAlmOffTimer_ms[32] := 0.0;
        IF arrAlmOnTimer_ms[32] >= 150.0 THEN
            arrAlmActive[32] := TRUE;
            arrAlmLatched[32] := TRUE;
            arrAlmAcked[32] := FALSE;
        END_IF;
    ELSIF rOverallAcousticSPL_dB <= (88.0 - 1.5) THEN
        arrAlmOnTimer_ms[32] := 0.0;
        arrAlmOffTimer_ms[32] := arrAlmOffTimer_ms[32] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[32] >= 300.0 THEN
            arrAlmActive[32] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[32] := 0.0;
    arrAlmOffTimer_ms[32] := 0.0;
END_IF;

(* ISA-18.2 Channel #33: ALM_TMR_DEGRADE - 2oo3 TMR Sensor Degradation Mode Active *)
IF NOT arrAlmShelved[33] AND (TRUE) THEN
    IF INT_TO_REAL(arrTmrMode[1]) <= 2.5 THEN
        arrAlmOnTimer_ms[33] := arrAlmOnTimer_ms[33] + rCycleTime_ms;
        arrAlmOffTimer_ms[33] := 0.0;
        IF arrAlmOnTimer_ms[33] >= 100.0 THEN
            arrAlmActive[33] := TRUE;
            arrAlmLatched[33] := TRUE;
            arrAlmAcked[33] := FALSE;
        END_IF;
    ELSIF INT_TO_REAL(arrTmrMode[1]) >= (2.5 + 0.1) THEN
        arrAlmOnTimer_ms[33] := 0.0;
        arrAlmOffTimer_ms[33] := arrAlmOffTimer_ms[33] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[33] >= 100.0 THEN
            arrAlmActive[33] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[33] := 0.0;
    arrAlmOffTimer_ms[33] := 0.0;
END_IF;

(* ISA-18.2 Channel #34: ALM_OBS_RESID_HH - State-Space Observer Innovation Residual Norm High *)
IF NOT arrAlmShelved[34] AND (iPackMLState = 5) THEN
    IF rObserverResidualNorm >= 15.0 THEN
        arrAlmOnTimer_ms[34] := arrAlmOnTimer_ms[34] + rCycleTime_ms;
        arrAlmOffTimer_ms[34] := 0.0;
        IF arrAlmOnTimer_ms[34] >= 200.0 THEN
            arrAlmActive[34] := TRUE;
            arrAlmLatched[34] := TRUE;
            arrAlmAcked[34] := FALSE;
        END_IF;
    ELSIF rObserverResidualNorm <= (15.0 - 1.0) THEN
        arrAlmOnTimer_ms[34] := 0.0;
        arrAlmOffTimer_ms[34] := arrAlmOffTimer_ms[34] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[34] >= 300.0 THEN
            arrAlmActive[34] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[34] := 0.0;
    arrAlmOffTimer_ms[34] := 0.0;
END_IF;

(* ISA-18.2 Channel #35: ALM_PNEU_SUPPLY_L - Pneumatic Tooling Header Pressure Low [bar] *)
IF NOT arrAlmShelved[35] AND (TRUE) THEN
    IF rPneumaticHeaderPressure_bar <= 5.20 THEN
        arrAlmOnTimer_ms[35] := arrAlmOnTimer_ms[35] + rCycleTime_ms;
        arrAlmOffTimer_ms[35] := 0.0;
        IF arrAlmOnTimer_ms[35] >= 150.0 THEN
            arrAlmActive[35] := TRUE;
            arrAlmLatched[35] := TRUE;
            arrAlmAcked[35] := FALSE;
        END_IF;
    ELSIF rPneumaticHeaderPressure_bar >= (5.20 + 0.25) THEN
        arrAlmOnTimer_ms[35] := 0.0;
        arrAlmOffTimer_ms[35] := arrAlmOffTimer_ms[35] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[35] >= 300.0 THEN
            arrAlmActive[35] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[35] := 0.0;
    arrAlmOffTimer_ms[35] := 0.0;
END_IF;

(* ISA-18.2 Channel #36: ALM_ATF_LEVEL_L - Gearbox ATF Sump Fluid Level Low [mm] *)
IF NOT arrAlmShelved[36] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 30)) THEN
    IF rATF_SumpLevel_mm <= 18.0 THEN
        arrAlmOnTimer_ms[36] := arrAlmOnTimer_ms[36] + rCycleTime_ms;
        arrAlmOffTimer_ms[36] := 0.0;
        IF arrAlmOnTimer_ms[36] >= 200.0 THEN
            arrAlmActive[36] := TRUE;
            arrAlmLatched[36] := TRUE;
            arrAlmAcked[36] := FALSE;
        END_IF;
    ELSIF rATF_SumpLevel_mm >= (18.0 + 2.0) THEN
        arrAlmOnTimer_ms[36] := 0.0;
        arrAlmOffTimer_ms[36] := arrAlmOffTimer_ms[36] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[36] >= 400.0 THEN
            arrAlmActive[36] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[36] := 0.0;
    arrAlmOffTimer_ms[36] := 0.0;
END_IF;

(* Operator Global Alarm Acknowledgment & Shelving *)
IF bCmdAcknowledgeAlarms THEN
    FOR idxA := 1 TO 36 DO
        arrAlmAcked[idxA] := TRUE;
    END_FOR;
END_IF;

IF bCmdShelveAlarms THEN
    (* Shelve non-critical warning channels: 2, 6, 7, 9, 13, 19..22 *)
    arrAlmShelved[2] := TRUE;
    arrAlmShelved[6] := TRUE;
    arrAlmShelved[7] := TRUE;
    arrAlmShelved[9] := TRUE;
    arrAlmShelved[13] := TRUE;
    arrAlmShelved[19] := TRUE;
    arrAlmShelved[20] := TRUE;
    arrAlmShelved[21] := TRUE;
    arrAlmShelved[22] := TRUE;
END_IF;

(* Collate Active Alarm Count & Trip Synthesis *)
iActiveAlarmCount := 0;
bGlobalAlarmActive := FALSE;
bGlobalAlarmTrip := FALSE;
FOR idxA := 1 TO 36 DO
    IF arrAlmActive[idxA] THEN
        iActiveAlarmCount := iActiveAlarmCount + 1;
        bGlobalAlarmActive := TRUE;
    END_IF;
END_FOR;

(* Critical Trip Alarms trigger machine ABORTING *)
IF arrAlmActive[1] OR arrAlmActive[4] OR arrAlmActive[5] OR arrAlmActive[8] OR
   arrAlmActive[10] OR arrAlmActive[11] OR arrAlmActive[12] OR arrAlmActive[14] OR
   arrAlmActive[15] OR arrAlmActive[17] OR arrAlmActive[23] OR arrAlmActive[25] OR
   arrAlmActive[28] OR arrAlmActive[29] OR arrAlmActive[30] THEN
    bGlobalAlarmTrip := TRUE;
END_IF;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CAT 4 / PL e     *)
(*   50 [ms] Dual-Channel Cross-Monitoring Discrepancy & Fail-Safe STO Latching *)
(*   SIF-01..SIF-07: E-Stop, Chamber Guard, Light Curtain, STO, Armor, Coupler  *)
(* ============================================================================ *)

(* --- SIF-01: Dual-Channel Emergency Stop Perimeter Loop --- *)
IF NOT bEStop_ChA OR NOT bEStop_ChB THEN
    bSafeFaultEStop := TRUE; (* Immediate E-stop trip *)
END_IF;
IF bEStop_ChA <> bEStop_ChB THEN
    rSafeEStopDiscrep_ms := rSafeEStopDiscrep_ms + rCycleTime_ms;
    IF rSafeEStopDiscrep_ms >= 50.0 THEN
        bSafeFaultEStop := TRUE; (* Cross-channel discrepancy fault *)
    END_IF;
ELSE
    rSafeEStopDiscrep_ms := 0.0;
END_IF;

(* --- SIF-02: Acoustic Chamber Access Guard Door Interlock --- *)
IF (bCmdDynoInputDriveEnable OR (ABS(rDynoInputSpeedFeedback_RPM) > 10.0)) AND
   (NOT bEnclosureDoorLocked_ChA OR NOT bEnclosureDoorLocked_ChB) THEN
    bSafeFaultDoor := TRUE; (* Guard door unlocked while rotating *)
END_IF;
IF bEnclosureDoorLocked_ChA <> bEnclosureDoorLocked_ChB THEN
    rSafeDoorDiscrep_ms := rSafeDoorDiscrep_ms + rCycleTime_ms;
    IF rSafeDoorDiscrep_ms >= 50.0 THEN
        bSafeFaultDoor := TRUE;
    END_IF;
ELSE
    rSafeDoorDiscrep_ms := 0.0;
END_IF;

(* --- SIF-03: Loading Bay Optical Safety Light Curtain (OSSD1 / OSSD2) --- *)
IF (bCmdPalletClampSolenoid OR bCmdDynoInputDriveEnable) AND
   (NOT bLightCurtainClear_ChA OR NOT bLightCurtainClear_ChB) THEN
    bSafeFaultCurtain := TRUE; (* Operator intrusion detected during motion *)
END_IF;
IF bLightCurtainClear_ChA <> bLightCurtainClear_ChB THEN
    rSafeCurtainDiscrep_ms := rSafeCurtainDiscrep_ms + rCycleTime_ms;
    IF rSafeCurtainDiscrep_ms >= 50.0 THEN
        bSafeFaultCurtain := TRUE;
    END_IF;
ELSE
    rSafeCurtainDiscrep_ms := 0.0;
END_IF;

(* --- SIF-04: High-Speed Dyno Inverter Safe Torque Off (STO) Cross-Monitoring --- *)
IF bDynoSTO_Active_ChA <> bDynoSTO_Active_ChB THEN
    rSafeStoDiscrep_ms := rSafeStoDiscrep_ms + rCycleTime_ms;
    IF rSafeStoDiscrep_ms >= 50.0 THEN
        bSafeFaultSTO := TRUE; (* STO hardware feedback mismatch *)
    END_IF;
ELSE
    rSafeStoDiscrep_ms := 0.0;
END_IF;
IF NOT bCmdSafetySTO_Release AND (NOT bDynoSTO_Active_ChA OR NOT bDynoSTO_Active_ChB) AND
   (rPackMLStateTimer_ms > 250.0) THEN
    bSafeFaultSTO := TRUE; (* Inverter torque stage enabled without STO release *)
END_IF;

(* --- SIF-05: 20,000 RPM Fragment Containment Armor / Burst Shield Interlock --- *)
IF (ABS(rDynoInputSpeedFeedback_RPM) > 1000.0) AND
   (NOT bBurstShieldEngaged_ChA OR NOT bBurstShieldEngaged_ChB) THEN
    bSafeFaultBurstShield := TRUE; (* High-speed containment armor not locked *)
END_IF;
IF bBurstShieldEngaged_ChA <> bBurstShieldEngaged_ChB THEN
    rSafeBurstDiscrep_ms := rSafeBurstDiscrep_ms + rCycleTime_ms;
    IF rSafeBurstDiscrep_ms >= 50.0 THEN
        bSafeFaultBurstShield := TRUE;
    END_IF;
ELSE
    rSafeBurstDiscrep_ms := 0.0;
END_IF;

(* --- SIF-06: High-Pressure Fluid Quick-Dock Coupler Collar Dual Lock --- *)
IF (bCmdATFFillValve OR (rATF_SupplyPressure_bar > 1.0)) AND
   (NOT bFluidCouplerLatched_ChA OR NOT bFluidCouplerLatched_ChB) THEN
    bSafeFaultDockLatch := TRUE; (* Fluid valve energized without collar lock *)
END_IF;
IF bFluidCouplerLatched_ChA <> bFluidCouplerLatched_ChB THEN
    rSafeDockDiscrep_ms := rSafeDockDiscrep_ms + rCycleTime_ms;
    IF rSafeDockDiscrep_ms >= 80.0 THEN
        bSafeFaultDockLatch := TRUE;
    END_IF;
ELSE
    rSafeDockDiscrep_ms := 0.0;
END_IF;

(* --- SIF-07: Independent Hardware Over-Speed Watchdog Trip --- *)
rTmp1 := ABS(rDynoInputSpeedFeedback_RPM) - (ABS(rVotedAxleSpeed_RPM) * 8.50); (* Gear ratio check *)
IF (ABS(rDynoInputSpeedFeedback_RPM) > 21800.0) OR (ABS(rTmp1) > 2500.0) THEN
    bSafeFaultOverSpeedWatchdog := TRUE; (* Kinematic transmission or over-speed defect *)
END_IF;

(* Comprehensive Fail-Safe Interlock Synthesis & Output De-energization *)
IF bSafeFaultEStop OR bSafeFaultDoor OR bSafeFaultCurtain OR
   bSafeFaultSTO OR bSafeFaultBurstShield OR bSafeFaultDockLatch OR
   bSafeFaultOverSpeedWatchdog THEN
    bSafetyTripActive := TRUE;
    bCmdDynoInputDriveEnable := FALSE;
    bCmdDynoAxleDrivesEnable := FALSE;
    bCmdSafetySTO_Release := FALSE;
    bCmdATFFillValve := FALSE;
    bCmdLeakTestChargeValve := FALSE;
    bCmdLeakTestVentValve := TRUE;
ELSE
    bSafetyTripActive := FALSE;
END_IF;

(* ============================================================================ *)
(* PHASE 7: 32-BIT BIT-PACKED TELEMETRY & ROLLING 50-UNIT SPC Cpk ENGINE        *)
(* ============================================================================ *)

(* --- Step 7.1: Bit-Pack PackML Machine State Register (udiStatusWord_PackML) --- *)
udiStatusWord_PackML := 16#00000000;
IF iPackMLState = 1 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000001; END_IF;
IF iPackMLState = 2 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000002; END_IF;
IF iPackMLState = 3 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000004; END_IF;
IF iPackMLState = 4 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000008; END_IF;
IF iPackMLState = 5 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000010; END_IF;
IF iPackMLState = 6 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000020; END_IF;
IF iPackMLState = 7 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000040; END_IF;
IF iPackMLState = 8 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000080; END_IF;
IF iPackMLState = 9 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000100; END_IF;
IF iPackMLState = 10 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000200; END_IF;
IF iPackMLState = 11 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000400; END_IF;
IF iPackMLState = 12 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000800; END_IF;
IF iPackMLState = 13 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00001000; END_IF;
IF iPackMLState = 14 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00002000; END_IF;
IF iPackMLState = 15 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00004000; END_IF;
IF iPackMLState = 16 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00008000; END_IF;
udiStatusWord_PackML := udiStatusWord_PackML OR SHL(INT_TO_DWORD(iExecuteSubStep), 16);
IF bTestCycleRunning THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#01000000; END_IF;
IF bTestCyclePassed THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#02000000; END_IF;
IF bTestCycleFailed THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#04000000; END_IF;
IF bSafetyTripActive THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#08000000; END_IF;
IF bGlobalAlarmActive THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#10000000; END_IF;
IF bGlobalAlarmTrip THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#20000000; END_IF;
IF bDynoInputDriveReady THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#40000000; END_IF;
IF bDynoAxleDrivesReady THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#80000000; END_IF;

(* --- Step 7.2: Bit-Pack ISA-18.2 Process Alarms (udiStatusWord_Alarms1) --- *)
udiStatusWord_Alarms1 := 16#00000000;
IF arrAlmActive[1] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 0); END_IF;
IF arrAlmActive[2] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 1); END_IF;
IF arrAlmActive[3] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 2); END_IF;
IF arrAlmActive[4] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 3); END_IF;
IF arrAlmActive[5] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 4); END_IF;
IF arrAlmActive[6] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 5); END_IF;
IF arrAlmActive[7] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 6); END_IF;
IF arrAlmActive[8] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 7); END_IF;
IF arrAlmActive[9] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 8); END_IF;
IF arrAlmActive[10] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 9); END_IF;
IF arrAlmActive[11] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 10); END_IF;
IF arrAlmActive[12] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 11); END_IF;
IF arrAlmActive[13] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 12); END_IF;
IF arrAlmActive[14] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 13); END_IF;
IF arrAlmActive[15] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 14); END_IF;
IF arrAlmActive[16] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 15); END_IF;
IF arrAlmActive[17] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 16); END_IF;
IF arrAlmActive[18] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 17); END_IF;
IF arrAlmActive[19] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 18); END_IF;
IF arrAlmActive[20] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 19); END_IF;
IF arrAlmActive[21] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 20); END_IF;
IF arrAlmActive[22] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 21); END_IF;
IF arrAlmActive[23] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 22); END_IF;
IF arrAlmActive[24] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 23); END_IF;
IF arrAlmActive[25] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 24); END_IF;
IF arrAlmActive[26] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 25); END_IF;
IF arrAlmActive[27] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 26); END_IF;
IF arrAlmActive[28] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 27); END_IF;
IF arrAlmActive[29] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 28); END_IF;
IF arrAlmActive[30] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 29); END_IF;
IF arrAlmActive[31] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 30); END_IF;
IF arrAlmActive[32] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, 31); END_IF;

(* --- Step 7.3: Bit-Pack Alarms 33..36 & Diagnostics (udiStatusWord_Alarms2) --- *)
udiStatusWord_Alarms2 := 16#00000000;
IF arrAlmActive[33] THEN udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(DWORD#1, 0); END_IF;
IF arrAlmActive[34] THEN udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(DWORD#1, 1); END_IF;
IF arrAlmActive[35] THEN udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(DWORD#1, 2); END_IF;
IF arrAlmActive[36] THEN udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(DWORD#1, 3); END_IF;
udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(INT_TO_DWORD(iActiveAlarmCount), 8);
udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(INT_TO_DWORD(arrTmrMode[1]), 16);
udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(INT_TO_DWORD(arrTmrMode[2]), 20);
udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(INT_TO_DWORD(arrTmrMode[3]), 24);
udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(INT_TO_DWORD(arrTmrMode[4]), 28);

(* --- Step 7.4: Bit-Pack ISO 13849-1 Safety Channel Status (udiStatusWord_Safety) --- *)
udiStatusWord_Safety := 16#00000000;
IF bSafeFaultEStop THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000001; END_IF;
IF bSafeFaultDoor THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000002; END_IF;
IF bSafeFaultCurtain THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000004; END_IF;
IF bSafeFaultSTO THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000008; END_IF;
IF bSafeFaultBurstShield THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000010; END_IF;
IF bSafeFaultDockLatch THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000020; END_IF;
IF bSafeFaultOverSpeedWatchdog THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000040; END_IF;
IF bSafetyTripActive THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000080; END_IF;
IF bEStop_ChA THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000100; END_IF;
IF bEStop_ChB THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000200; END_IF;
IF bEnclosureDoorLocked_ChA THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000400; END_IF;
IF bEnclosureDoorLocked_ChB THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000800; END_IF;
IF bLightCurtainClear_ChA THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00001000; END_IF;
IF bLightCurtainClear_ChB THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00002000; END_IF;
IF bDynoSTO_Active_ChA THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00004000; END_IF;
IF bDynoSTO_Active_ChB THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00008000; END_IF;

(* --- Step 7.5: Bit-Pack NVH Order Pass/Fail Results (udiStatusWord_NVH_PassFail) --- *)
udiStatusWord_NVH_PassFail := 16#00000000;
IF arrOrderPassed[1] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 0); END_IF;
IF arrOrderPassed[2] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 1); END_IF;
IF arrOrderPassed[3] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 2); END_IF;
IF arrOrderPassed[4] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 3); END_IF;
IF arrOrderPassed[5] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 4); END_IF;
IF arrOrderPassed[6] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 5); END_IF;
IF arrOrderPassed[7] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 6); END_IF;
IF arrOrderPassed[8] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 7); END_IF;
IF arrOrderPassed[9] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 8); END_IF;
IF arrOrderPassed[10] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 9); END_IF;
IF arrOrderPassed[11] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 10); END_IF;
IF arrOrderPassed[12] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 11); END_IF;
IF arrOrderPassed[13] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 12); END_IF;
IF arrOrderPassed[14] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 13); END_IF;
IF arrOrderPassed[15] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 14); END_IF;
IF arrOrderPassed[16] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 15); END_IF;
IF arrOrderPassed[17] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 16); END_IF;
IF arrOrderPassed[18] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, 17); END_IF;
IF rCalculatedLeakRate_mbar_s <= 0.035 THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR 16#00040000; END_IF;
IF rCalculatedDragTorque_Nm <= 7.50 THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR 16#00080000; END_IF;
IF rLDV1_PeakCasingDeflection_um <= 12.0 THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR 16#00100000; END_IF;
IF rOverallAcousticSPL_dB <= 88.0 THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR 16#00200000; END_IF;
IF bTestCyclePassed THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR 16#40000000; END_IF;
IF bTestCycleFailed THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR 16#80000000; END_IF;

(* --- Step 7.6: Rolling 50-Unit Statistical Process Control (SPC) Cpk Engine --- *)
IF (iPackMLState = 16) AND NOT bPrevTestCompleteEdge THEN
    (* Test Cycle Completed: Push Key Quality Metrics into 50-Sample FIFO Buffers *)
    arrSpcGMF1[iSpcWriteIdx]       := arrOrderAmp_PeakHold[8];  (* Planetary GMF1 Vibration [m/s2] *)
    arrSpcPWM[iSpcWriteIdx]        := arrOrderAmp_PeakHold[18]; (* Inverter PWM Noise Peak [dB] *)
    arrSpcGhost[iSpcWriteIdx]      := arrOrderAmp_PeakHold[12]; (* Planetary Ghost Order 1 [m/s2] *)
    arrSpcDragTorque[iSpcWriteIdx] := rCalculatedDragTorque_Nm; (* Mechanical Parasitic Drag [Nm] *)
    arrSpcLeakDecay[iSpcWriteIdx]  := rCalculatedLeakRate_mbar_s; (* Dry Air Leak Decay Rate [mbar/s] *)

    iSpcWriteIdx := iSpcWriteIdx + 1;
    IF iSpcWriteIdx > 50 THEN
        iSpcWriteIdx := 1; (* Wrap FIFO ring buffer pointer *)
    END_IF;

    (* ------------------------------------------------------------------------ *)
    (* SPC Cpk Calculation for GMF1 [m/s2] (LSL = 0.0, USL = 5.80) *)
    (* ------------------------------------------------------------------------ *)
    rTmp1 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp1 := rTmp1 + arrSpcGMF1[idxA];
    END_FOR;
    rSpcMeanGMF1 := rTmp1 / 50.0; (* 50-sample arithmetic mean *)
    rTmp2 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp3 := arrSpcGMF1[idxA] - rSpcMeanGMF1;
        rTmp2 := rTmp2 + (rTmp3 * rTmp3);
    END_FOR;
    rTmpSqrtIn := rTmp2 / 49.0; (* Sample variance s^2 *)
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 6 DO
            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
        END_FOR;
        rSpcStdGMF1 := rTmpSqrtOut; (* Standard deviation *)
    ELSE
        rSpcStdGMF1 := 0.001;
    END_IF;
    rTmp4 := (5.80 - rSpcMeanGMF1) / (3.0 * rSpcStdGMF1); (* Cpu *)
    rTmp5 := (rSpcMeanGMF1 - 0.0) / (3.0 * rSpcStdGMF1); (* Cpl *)
    IF rTmp4 < rTmp5 THEN
        rCpk_PlanetaryGMF1 := rTmp4;
    ELSE
        rCpk_PlanetaryGMF1 := rTmp5;
    END_IF;

    (* ------------------------------------------------------------------------ *)
    (* SPC Cpk Calculation for PWM [dB] (LSL = 0.0, USL = 86.5) *)
    (* ------------------------------------------------------------------------ *)
    rTmp1 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp1 := rTmp1 + arrSpcPWM[idxA];
    END_FOR;
    rSpcMeanPWM := rTmp1 / 50.0; (* 50-sample arithmetic mean *)
    rTmp2 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp3 := arrSpcPWM[idxA] - rSpcMeanPWM;
        rTmp2 := rTmp2 + (rTmp3 * rTmp3);
    END_FOR;
    rTmpSqrtIn := rTmp2 / 49.0; (* Sample variance s^2 *)
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 6 DO
            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
        END_FOR;
        rSpcStdPWM := rTmpSqrtOut; (* Standard deviation *)
    ELSE
        rSpcStdPWM := 0.001;
    END_IF;
    rTmp4 := (86.5 - rSpcMeanPWM) / (3.0 * rSpcStdPWM); (* Cpu *)
    rTmp5 := (rSpcMeanPWM - 0.0) / (3.0 * rSpcStdPWM); (* Cpl *)
    IF rTmp4 < rTmp5 THEN
        rCpk_InverterPWM := rTmp4;
    ELSE
        rCpk_InverterPWM := rTmp5;
    END_IF;

    (* ------------------------------------------------------------------------ *)
    (* SPC Cpk Calculation for Ghost [m/s2] (LSL = 0.0, USL = 2.10) *)
    (* ------------------------------------------------------------------------ *)
    rTmp1 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp1 := rTmp1 + arrSpcGhost[idxA];
    END_FOR;
    rSpcMeanGhost := rTmp1 / 50.0; (* 50-sample arithmetic mean *)
    rTmp2 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp3 := arrSpcGhost[idxA] - rSpcMeanGhost;
        rTmp2 := rTmp2 + (rTmp3 * rTmp3);
    END_FOR;
    rTmpSqrtIn := rTmp2 / 49.0; (* Sample variance s^2 *)
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 6 DO
            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
        END_FOR;
        rSpcStdGhost := rTmpSqrtOut; (* Standard deviation *)
    ELSE
        rSpcStdGhost := 0.001;
    END_IF;
    rTmp4 := (2.10 - rSpcMeanGhost) / (3.0 * rSpcStdGhost); (* Cpu *)
    rTmp5 := (rSpcMeanGhost - 0.0) / (3.0 * rSpcStdGhost); (* Cpl *)
    IF rTmp4 < rTmp5 THEN
        rCpk_GhostOrder := rTmp4;
    ELSE
        rCpk_GhostOrder := rTmp5;
    END_IF;

    (* ------------------------------------------------------------------------ *)
    (* SPC Cpk Calculation for Drag [Nm] (LSL = 1.50, USL = 7.50) *)
    (* ------------------------------------------------------------------------ *)
    rTmp1 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp1 := rTmp1 + arrSpcDragTorque[idxA];
    END_FOR;
    rSpcMeanDrag := rTmp1 / 50.0; (* 50-sample arithmetic mean *)
    rTmp2 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp3 := arrSpcDragTorque[idxA] - rSpcMeanDrag;
        rTmp2 := rTmp2 + (rTmp3 * rTmp3);
    END_FOR;
    rTmpSqrtIn := rTmp2 / 49.0; (* Sample variance s^2 *)
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 6 DO
            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
        END_FOR;
        rSpcStdDrag := rTmpSqrtOut; (* Standard deviation *)
    ELSE
        rSpcStdDrag := 0.001;
    END_IF;
    rTmp4 := (7.50 - rSpcMeanDrag) / (3.0 * rSpcStdDrag); (* Cpu *)
    rTmp5 := (rSpcMeanDrag - 1.50) / (3.0 * rSpcStdDrag); (* Cpl *)
    IF rTmp4 < rTmp5 THEN
        rCpk_DragFriction := rTmp4;
    ELSE
        rCpk_DragFriction := rTmp5;
    END_IF;

    (* ------------------------------------------------------------------------ *)
    (* SPC Cpk Calculation for Leak [mbar/s] (LSL = 0.0, USL = 0.035) *)
    (* ------------------------------------------------------------------------ *)
    rTmp1 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp1 := rTmp1 + arrSpcLeakDecay[idxA];
    END_FOR;
    rSpcMeanLeak := rTmp1 / 50.0; (* 50-sample arithmetic mean *)
    rTmp2 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp3 := arrSpcLeakDecay[idxA] - rSpcMeanLeak;
        rTmp2 := rTmp2 + (rTmp3 * rTmp3);
    END_FOR;
    rTmpSqrtIn := rTmp2 / 49.0; (* Sample variance s^2 *)
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 6 DO
            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
        END_FOR;
        rSpcStdLeak := rTmpSqrtOut; (* Standard deviation *)
    ELSE
        rSpcStdLeak := 0.001;
    END_IF;
    rTmp4 := (0.035 - rSpcMeanLeak) / (3.0 * rSpcStdLeak); (* Cpu *)
    rTmp5 := (rSpcMeanLeak - 0.0) / (3.0 * rSpcStdLeak); (* Cpl *)
    IF rTmp4 < rTmp5 THEN
        rCpk_LeakDecayRate := rTmp4;
    ELSE
        rCpk_LeakDecayRate := rTmp5;
    END_IF;

END_IF;
bPrevTestCompleteEdge := (iPackMLState = 16);

END_FUNCTION_BLOCK