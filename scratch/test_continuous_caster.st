FUNCTION_BLOCK FB_Metallurgy_ContinuousCaster_4StrandHydraulicOscillatorEMS
(* ======================================================================================= *)
(* LUMINA CYBER-PHYSICAL SYSTEMS EXPERT AUTOMATION SUITE: CONTINUOUS CASTING MACHINE     *)
(* TARGET: 4-STRAND CURVED MOLD BILLET/BLOOM CCM WITH HIGH-FREQUENCY HYDRAULIC OSCILLATOR*)
(* DUAL-FREQUENCY IN-MOLD & FINAL EMS (M-EMS & F-EMS), 64-TC BREAKOUT EARLY WARNING     *)
(* MULTI-ZONE AIR-MIST SECONDARY COOLING, AND DUMMY BAR AUTOMATIC DISCONNECT HANDSHAKE   *)
(* SAFETY INTEGRITY: ISO 13849-1 CAT 4 / PL e & IEC 62061 SIL 3 DUAL-CHANNEL TRIP       *)
(* ======================================================================================= *)

VAR_INPUT
    (* --- MASTER PLC CLOCK & SAFETY PERMISSIVES --- *)
    bClock_Pulse_1ms              : BOOL;     (* High-resolution master synchronization task clock pulse [ms] *)
    bClock_Pulse_10ms             : BOOL;     (* Medium-resolution control task clock pulse [ms] *)
    bMaster_EmergencyStop_ChA     : BOOL;     (* ISO 13849-1 Cat 4 Emergency Stop push-button loop A (NC) [bool] *)
    bMaster_EmergencyStop_ChB     : BOOL;     (* ISO 13849-1 Cat 4 Emergency Stop push-button loop B (NC) [bool] *)
    bCaster_Enable_Permissive     : BOOL;     (* Master metallurgy safety interlock supervisory permissive [bool] *)
    bCold_Start_Reset             : BOOL;     (* First-scan warm-start reset command after power cycling [bool] *)
    bFault_Acknowledge            : BOOL;     (* ANSI/ISA-18.2 operator alarm acknowledge push-button [bool] *)
    
    (* --- TUNDISH WEIGHT & LEVEL 2oo3 TMR LOAD CELLS --- *)
    rTundish_Weight_SensorA_ton   : REAL;     (* Tundish metallurgical weigh car compression load cell A [ton] *)
    rTundish_Weight_SensorB_ton   : REAL;     (* Tundish metallurgical weigh car compression load cell B [ton] *)
    rTundish_Weight_SensorC_ton   : REAL;     (* Tundish metallurgical weigh car compression load cell C [ton] *)
    rTundish_SteelTemp_degC       : REAL;     (* Immersion thermocouple superheat temperature of liquid steel [deg C] *)
    rTundish_LiquidLevel_mm       : REAL;     (* Calculated molten steel depth above tundish well nozzle [mm] *)
    
    (* --- STRAND 1..4 MOLD MENISCUS LEVEL 2oo3 TMR SENSORS --- *)
    rMold_Level_SensorA_mm        : REAL;     (* Primary Co-60 gamma-radiometric mold meniscus level sensor [mm] *)
    rMold_Level_SensorB_mm        : REAL;     (* Secondary high-frequency eddy-current mold level sensor [mm] *)
    rMold_Level_SensorC_mm        : REAL;     (* Tertiary redundant optical / laser triangulation level sensor [mm] *)
    rMold_Level_Setpoint_mm       : REAL;     (* Target mold meniscus distance below copper plate top rim [mm] *)
    
    (* --- MOLD OSCILLATOR SERVO HYDRAULIC 2oo3 TMR LVDT ENCODERS --- *)
    rOsc_LVDT_SensorA_mm          : REAL;     (* High-frequency hydraulic oscillator cylinder LVDT A stroke [mm] *)
    rOsc_LVDT_SensorB_mm          : REAL;     (* High-frequency hydraulic oscillator cylinder LVDT B stroke [mm] *)
    rOsc_LVDT_SensorC_mm          : REAL;     (* High-frequency hydraulic oscillator cylinder LVDT C stroke [mm] *)
    rOsc_Frequency_Cmd_cpm        : REAL;     (* Target oscillation cycles per minute command (0..400) [cpm] *)
    rOsc_Stroke_Cmd_mm            : REAL;     (* Target oscillation peak-to-peak stroke command (0..8) [mm] *)
    rOsc_Waveform_Factor_Alpha    : REAL;     (* Non-sinusoidal velocity ratio factor alpha (0.50..0.75) [%] *)
    rOsc_HydraulicPressure_bar    : REAL;     (* Hydraulic servo valve supply line pressure [bar] *)
    
    (* --- MOLD COPPER PLATE COOLING WATER 2oo3 TMR SENSORS --- *)
    rMold_WaterInletTempA_degC    : REAL;     (* Primary primary cooling water supply manifold RTD A [deg C] *)
    rMold_WaterInletTempB_degC    : REAL;     (* Secondary primary cooling water supply manifold RTD B [deg C] *)
    rMold_WaterInletTempC_degC    : REAL;     (* Tertiary primary cooling water supply manifold RTD C [deg C] *)
    rMold_WaterOutletTempA_degC   : REAL;     (* Primary cooling water discharge header RTD A [deg C] *)
    rMold_WaterOutletTempB_degC   : REAL;     (* Primary cooling water discharge header RTD B [deg C] *)
    rMold_WaterOutletTempC_degC   : REAL;     (* Primary cooling water discharge header RTD C [deg C] *)
    rMold_WaterFlowRate_lpm       : REAL;     (* Total copper plate cooling water volumetric flow rate [l/min] *)
    rMold_WaterSupplyPress_bar    : REAL;     (* Primary cooling water inlet manifold pressure [bar] *)
    
    (* --- STRAND WITHDRAWAL PINCH ROLL 2oo3 TMR TACHO SENSORS --- *)
    rStrand_Speed_TachoA_m_min    : REAL;     (* Strand withdrawal drive motor incremental optical encoder A [m/min] *)
    rStrand_Speed_TachoB_m_min    : REAL;     (* Strand straightener drive motor resolver speed sensor B [m/min] *)
    rStrand_Speed_TachoC_m_min    : REAL;     (* Pinch roll trailing wheel radar Doppler speed sensor C [m/min] *)
    rStrand_Speed_Setpoint_m_min  : REAL;     (* Target billet casting extraction speed (0..3.0) [m/min] *)
    rPinchRoll_ClampPressure_bar  : REAL;     (* Hydraulic cylinder clamping pressure on solidifying strand [bar] *)
    
    (* --- ELECTROMAGNETIC STIRRING (M-EMS & F-EMS) TELEMETRY --- *)
    rMEMS_Current_Actual_A        : REAL;     (* In-mold rotary electromagnetic stirring actual current [A] *)
    rMEMS_Frequency_Actual_Hz     : REAL;     (* In-mold electromagnetic stirring coil driving frequency [Hz] *)
    rMEMS_Current_Cmd_A           : REAL;     (* In-mold stirring target current setpoint (0..1000) [A] *)
    rMEMS_Frequency_Cmd_Hz        : REAL;     (* In-mold stirring target frequency setpoint (2..8) [Hz] *)
    rFEMS_Current_Actual_A        : REAL;     (* Final electromagnetic stirring actual coil phase current [A] *)
    rFEMS_Frequency_Actual_Hz     : REAL;     (* Final electromagnetic stirring driving frequency [Hz] *)
    rFEMS_Current_Cmd_A           : REAL;     (* Final stirring target current setpoint (0..800) [A] *)
    rFEMS_Frequency_Cmd_Hz        : REAL;     (* Final stirring target frequency setpoint (4..10) [Hz] *)
    bEMS_CoolingWater_Flow_OK     : BOOL;     (* EMS internal hollow copper conductor cooling water OK [bool] *)
    
    (* --- SECONDARY AIR-MIST COOLING HEADER FEEDBACK (10 ZONES) --- *)
    aSecCool_WaterFlow_Act_lpm    : ARRAY[1..10] OF REAL; (* Measured air-mist water flow rate per zone [l/min] *)
    aSecCool_AirPress_Act_bar     : ARRAY[1..10] OF REAL; (* Measured compressed atomization air pressure per zone [bar] *)
    aSecCool_SlabSurfaceTemp_degC : ARRAY[1..10] OF REAL; (* Optical two-color pyrometer surface temperature [deg C] *)
    
    (* --- REAL-TIME MOLD COPPER THERMOCOUPLE ARRAY (64 TCs) --- *)
    aMold_TC_Raw_degC             : ARRAY[1..64] OF REAL; (* Copper plate embedded K-type thermocouples (4 faces x 16) [deg C] *)
    
    (* --- DUMMY BAR & CUTTING TORCH SENSORS --- *)
    bDummyBar_Head_Sealed         : BOOL;     (* Packing seal and cooling scrap insertion confirmed [bool] *)
    bDummyBar_Claw_Engaged        : BOOL;     (* Hydraulic disconnect claw locked onto starter head [bool] *)
    bDummyBar_Disconnect_Prox     : BOOL;     (* Strand extraction disconnect limit switch proximity flag [bool] *)
    rStrand_Length_Encoder_m      : REAL;     (* Continuous length measurement of strand past straightener [m] *)
    rTorch_CutTarget_Length_m     : REAL;     (* Billet target cut length setpoint (6.0..12.0) [m] *)
    bTorch_Carriage_Home_Prox     : BOOL;     (* Flying torch carriage home position proximity flag [bool] *)
    bTorch_Flame_Ignited          : BOOL;     (* UV optical flame sensor oxy-fuel flame verification [bool] *)
    
    (* --- STEEL GRADE METALLURGICAL PARAMETERS --- *)
    rSteel_LiquidSol_Temp_degC    : REAL;     (* Liquidus temperature of active steel heat [deg C] *)
    rSteel_SolidSol_Temp_degC     : REAL;     (* Solidus temperature of active steel heat [deg C] *)
    rSteel_CarbonContent_Pct      : REAL;     (* Carbon content of active cast sequence [%] *)
    rBillet_Section_Width_mm      : REAL;     (* Nominal mold section width (e.g. 240) [mm] *)
    rBillet_Section_Thickness_mm  : REAL;     (* Nominal mold section thickness (e.g. 240) [mm] *)
END_VAR

VAR_OUTPUT
    (* --- MASTER PROCESS & SAFETY ACTUATOR COMMANDS --- *)
    bTundish_EmergencyGate_Drop   : BOOL;     (* Fast-acting (< 800 ms) hydraulic emergency cutoff slide gate [bool] *)
    rTundish_SlideGate_Cmd_Pct    : REAL;     (* Mold level throttling slide gate cylinder stroke setpoint [%] *)
    rOsc_ServoValve_Flow_Cmd_lpm  : REAL;     (* Dynamic hydraulic servo valve flow command for oscillator [l/min] *)
    rOsc_Cylinder_Pos_Cmd_mm      : REAL;     (* Real-time non-sinusoidal cylinder target position [mm] *)
    rStrand_Withdrawal_Speed_Cmd  : REAL;     (* Synchronized vector drive speed reference command [m/min] *)
    bStrand_PinchRoll_Clamp_Cmd   : BOOL;     (* Solenoid valve command for hydraulic pinch roll clamping [bool] *)
    
    (* --- EMS DRIVE COMMAND OUTPUTS --- *)
    rMEMS_Drive_Current_Cmd_A     : REAL;     (* M-EMS variable frequency inverter current reference [A] *)
    rMEMS_Drive_Freq_Cmd_Hz       : REAL;     (* M-EMS variable frequency inverter frequency reference [Hz] *)
    bMEMS_Drive_Enable_Cmd        : BOOL;     (* M-EMS inverter run enable contactor output [bool] *)
    rFEMS_Drive_Current_Cmd_A     : REAL;     (* F-EMS variable frequency inverter current reference [A] *)
    rFEMS_Drive_Freq_Cmd_Hz       : REAL;     (* F-EMS variable frequency inverter frequency reference [Hz] *)
    bFEMS_Drive_Enable_Cmd        : BOOL;     (* F-EMS inverter run enable contactor output [bool] *)
    
    (* --- SECONDARY AIR-MIST SPRAY VALVE OUTPUTS (10 ZONES) --- *)
    aSecCool_WaterValve_Cmd_Pct   : ARRAY[1..10] OF REAL; (* Modulating water flow control valve setpoint (0..100) [%] *)
    aSecCool_AirValve_Cmd_Pct     : ARRAY[1..10] OF REAL; (* Modulating air atomization pressure control valve (0..100) [%] *)
    
    (* --- DUMMY BAR & FLYING CUT TORCH CONTROLS --- *)
    bDummyBar_Disconnect_Cyl_Fire : BOOL;     (* Hydraulic claw release solenoid pulse to uncouple dummy bar [bool] *)
    bTorch_Carriage_Clamping_Cmd  : BOOL;     (* Synchronous clamping cylinder engage onto moving strand [bool] *)
    bTorch_Cutting_Oxygen_Solenoid: BOOL;     (* High-pressure cutting oxygen jet solenoid valve [bool] *)
    rTorch_CutProgress_Pct        : REAL;     (* Billet transverse cut progression estimate (0..100) [%] *)
    
    (* --- OBSERVER & QUALITY METRICS --- *)
    rMold_HeatFlux_Avg_kW_m2      : REAL;     (* Calculated average heat flux extracted by copper plates [kW/m2] *)
    rShell_Thickness_Exit_mm      : REAL;     (* Estimated solid steel shell thickness at mold exit [mm] *)
    rLiquid_Crater_End_Pos_m      : REAL;     (* Estimated metallurgical metallurgical pool tip position [m] *)
    rOsc_NegativeStripTime_ms     : REAL;     (* Calculated mold downward velocity negative strip dwell [ms] *)
    rOsc_NegativeStripRatio_Pct   : REAL;     (* Calculated negative strip ratio NSR = (Vm - Vc)/Vc [%] *)
    
    (* --- BREAKOUT EARLY WARNING SYSTEM (BOEW) OUTPUTS --- *)
    bBOEW_Sticker_Warning_Latched : BOOL;     (* Copper thermocouple inverse temperature wave sticker trip [bool] *)
    rBOEW_PropagationVelocity_m_s : REAL;     (* Tracked downward velocity of suspected sticker defect [m/s] *)
    nBOEW_Suspect_TC_Channel      : INT;      (* Physical thermocouple index triggering breakout warning [int] *)
    
    (* --- ANSI/ISA-18.2 MULTI-TIER STATUS & TELEMETRY --- *)
    nPackML_Current_State         : INT;      (* PackML active finite state machine enum index [int] *)
    dwStatusWord1                 : DWORD;    (* Telemetry status bit register 1 (Sensors, TMR & Drives) [dword] *)
    dwStatusWord2                 : DWORD;    (* Telemetry status bit register 2 (FSM & PackML transitions) [dword] *)
    dwStatusWord3                 : DWORD;    (* Telemetry status bit register 3 (Oscillator & EMS operational) [dword] *)
    dwStatusWord4                 : DWORD;    (* Telemetry status bit register 4 (Secondary cooling zones) [dword] *)
    dwAlarmWord1                  : DWORD;    (* ISA-18.2 Alarm register 1: Critical Emergency Trips [dword] *)
    dwAlarmWord2                  : DWORD;    (* ISA-18.2 Alarm register 2: Mold Level & Tundish Trips [dword] *)
    dwAlarmWord3                  : DWORD;    (* ISA-18.2 Alarm register 3: Oscillator & Mechanical Trips [dword] *)
    dwAlarmWord4                  : DWORD;    (* ISA-18.2 Alarm register 4: Secondary Cooling Water Trips [dword] *)
    dwAlarmWord5                  : DWORD;    (* ISA-18.2 Alarm register 5: BOEW Sticker Warnings (Face 1..2) [dword] *)
    dwAlarmWord6                  : DWORD;    (* ISA-18.2 Alarm register 6: BOEW Sticker Warnings (Face 3..4) [dword] *)
    dwAlarmWord7                  : DWORD;    (* ISA-18.2 Alarm register 7: Sensor Discrepancy Faults [dword] *)
    dwAlarmWord8                  : DWORD;    (* ISA-18.2 Alarm register 8: Dummy Bar & Cutting Torch Faults [dword] *)
    
    (* --- STATISTICAL PROCESS CONTROL (SPC) METRICS --- *)
    rCpk_MoldLevel_Stability      : REAL;     (* Meniscus level deviation Cpk process capability index [%] *)
    rCpk_Oscillator_NegativeStrip : REAL;     (* Negative strip time stability Cpk index [%] *)
END_VAR

VAR
    (* ======================================================================================= *)
    (* DISCRETE STATE-SPACE CYBER-PHYSICAL OBSERVER MATRICES (8x8 SYSTEM, 8x4 INPUT, 4x8 OUT) *)
    (* States x = [x1: Meniscus Level Error [mm],                                             *)
    (*             x2: Mold Level Velocity Error [mm/s],                                      *)
    (*             x3: Oscillator Position Error [mm],                                        *)
    (*             x4: Oscillator Hydraulic Velocity [mm/s],                                  *)
    (*             x5: Strand Solidification Shell Thickness [mm],                            *)
    (*             x6: Strand Exit Surface Temperature [deg C],                               *)
    (*             x7: Mold Copper Mean Heat Flux [kW/m2],                                    *)
    (*             x8: Strand Withdrawal Casting Speed Error [m/min]]                         *)
    (* Controls u = [u1: Tundish Slide Gate Cylinder Delta [%],                               *)
    (*               u2: Oscillator Hydraulic Servo Valve Flow [l/min],                       *)
    (*               u3: Secondary Cooling Zone 1-4 Water Bias [l/min],                       *)
    (*               u4: Strand Pinch Roll Vector Speed Command [m/min]]                      *)
    (* ======================================================================================= *)
    mA_Matrix                     : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A (8x8) *)
    mB_Matrix                     : ARRAY[1..8, 1..4] OF REAL; (* Discrete input gain matrix B (8x4) *)
    mC_Matrix                     : ARRAY[1..4, 1..8] OF REAL; (* Discrete observation matrix C (4x8) *)
    mD_Matrix                     : ARRAY[1..4, 1..4] OF REAL; (* Discrete direct feedthrough matrix D (4x4) *)
    
    (* MPC Receding-Horizon Optimization Matrices (Horizon N=8) *)
    mQ_StateWeight                : ARRAY[1..8, 1..8] OF REAL; (* MPC state error diagonal penalty matrix Q *)
    mR_ActuatorWeight             : ARRAY[1..4, 1..4] OF REAL; (* MPC actuator movement penalty matrix R *)
    mP_TerminalWeight             : ARRAY[1..8, 1..8] OF REAL; (* MPC terminal state penalty matrix P *)
    
    (* State & Control Trajectory Unrolled Horizons *)
    aX_Current                    : ARRAY[1..8] OF REAL;       (* Filtered state vector x[k] *)
    aX_Reference                  : ARRAY[1..8] OF REAL;       (* Reference state trajectory setpoint x_ref *)
    aU_Current                    : ARRAY[1..4] OF REAL;       (* Current applied actuator commands u[k] *)
    aU_Reference                  : ARRAY[1..4] OF REAL;       (* Baseline nominal feedforward control u_ref *)
    aX_Traj                       : ARRAY[0..8, 1..8] OF REAL; (* Predicted state trajectory over N=8 horizon *)
    aU_Traj                       : ARRAY[0..7, 1..4] OF REAL; (* Receding control input trajectory over N=8 *)
    aLambda_Costate               : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint costate multipliers *)
    aGrad_U                       : ARRAY[0..7, 1..4] OF REAL; (* Control cost gradient wrt input trajectory *)
    rMPC_AlphaLearningRate        : REAL;                      (* Projected gradient descent step size alpha *)
    
    (* Actuator Slew Rate Limiter Constraints *)
    rMaxDeltaU_SlideGate_Pct      : REAL;     (* Maximum allowed slide gate delta per 1ms scan [%] *)
    rMaxDeltaU_OscServo_lpm       : REAL;     (* Maximum allowed oscillator valve delta per 1ms scan [l/min] *)
    rMaxDeltaU_WaterSpray_lpm     : REAL;     (* Maximum allowed secondary cooling delta per 1ms scan [l/min] *)
    rMaxDeltaU_Withdrawal_m_min   : REAL;     (* Maximum allowed withdrawal speed acceleration [m/min/s] *)
    
    (* Physical Boundary Clamps *)
    rSlideGate_Min_Pct            : REAL;     (* Slide gate lower position limit [%] *)
    rSlideGate_Max_Pct            : REAL;     (* Slide gate upper position limit [%] *)
    rOsc_Servo_Min_lpm            : REAL;     (* Oscillator valve negative flow saturation limit [l/min] *)
    rOsc_Servo_Max_lpm            : REAL;     (* Oscillator valve positive flow saturation limit [l/min] *)
    rWaterSpray_Min_lpm           : REAL;     (* Secondary cooling minimum nozzle atomization flow [l/min] *)
    rWaterSpray_Max_lpm           : REAL;     (* Secondary cooling maximum pump delivery flow [l/min] *)
    rWithdrawal_Speed_Min_m_min   : REAL;     (* Billet extraction minimum creep speed [m/min] *)
    rWithdrawal_Speed_Max_m_min   : REAL;     (* Billet extraction maximum machine rating speed [m/min] *)
    
    (* --- SENSOR 2oo3 TMR INTERMEDIATE & VOTED STORAGE --- *)
    rVoted_Tundish_Weight_ton     : REAL;     (* 2oo3 voted active tundish weight [ton] *)
    bTundish_Weight_Healthy       : BOOL;     (* Tundish load cell TMR integrity status [bool] *)
    nTundish_Discrepancy_Timer    : DINT;     (* Discrepancy accumulation timer in milliseconds [ms] *)
    
    rVoted_Mold_Level_mm          : REAL;     (* 2oo3 voted mold meniscus level [mm] *)
    bMold_Level_Healthy           : BOOL;     (* Mold level sensor TMR integrity status [bool] *)
    nMold_Level_Discrepancy_Timer : DINT;     (* Meniscus level sensor discrepancy timer [ms] *)
    
    rVoted_Osc_LVDT_mm            : REAL;     (* 2oo3 voted mold oscillator cylinder stroke [mm] *)
    bOsc_LVDT_Healthy             : BOOL;     (* Oscillator LVDT encoder TMR integrity status [bool] *)
    nOsc_LVDT_Discrepancy_Timer   : DINT;     (* Oscillator LVDT discrepancy timer [ms] *)
    
    rVoted_Mold_DeltaT_degC       : REAL;     (* 2oo3 voted cooling water temperature differential [deg C] *)
    bMold_WaterRTD_Healthy        : BOOL;     (* Copper plate water RTD sensor TMR status [bool] *)
    nMold_RTD_Discrepancy_Timer   : DINT;     (* Water RTD discrepancy timer [ms] *)
    
    rVoted_Strand_Speed_m_min     : REAL;     (* 2oo3 voted strand withdrawal speed [m/min] *)
    bStrand_Speed_Healthy         : BOOL;     (* Strand tacho encoder TMR integrity status [bool] *)
    nStrand_Speed_Discrepancy_Timer: DINT;    (* Speed sensor discrepancy timer [ms] *)
    
    (* TMR Discrepancy Thresholds & Tolerances *)
    rTol_Tundish_Weight_ton       : REAL;     (* Maximum acceptable load cell deviation [ton] *)
    rTol_Mold_Level_mm            : REAL;     (* Maximum acceptable mold level deviation [mm] *)
    rTol_Osc_LVDT_mm              : REAL;     (* Maximum acceptable oscillator stroke deviation [mm] *)
    rTol_Mold_DeltaT_degC         : REAL;     (* Maximum acceptable water delta-T deviation [deg C] *)
    rTol_Strand_Speed_m_min       : REAL;     (* Maximum acceptable strand speed deviation [m/min] *)
    nMax_Discrepancy_Time_ms      : DINT;     (* Discrepancy trip delay threshold (e.g. 500 ms) [ms] *)
    
    (* --- THERMOCOUPLE ARRAY & BREAKOUT EARLY WARNING SYSTEM (BOEW) --- *)
    aTC_History_degC              : ARRAY[1..64, 1..10] OF REAL; (* Rolling history ring buffer for 64 TCs [deg C] *)
    aTC_Derivative_degC_s         : ARRAY[1..64] OF REAL;        (* Time derivative of thermocouple signals [deg C/s] *)
    aTC_Baseline_Temp_degC        : ARRAY[1..64] OF REAL;        (* Steady-state baseline reference for each TC [deg C] *)
    aTC_InvertedWave_Detected     : ARRAY[1..64] OF BOOL;        (* Thermal dip-surge signature recognition flag [bool] *)
    aTC_WaveStartTime_ms          : ARRAY[1..64] OF DINT;        (* Timestamp of initial thermal inversion dip [ms] *)
    rBOEW_Correlation_Coeff       : REAL;                        (* Normalized pattern cross-correlation coefficient [%] *)
    rBOEW_Threshold_TempDip_degC  : REAL;                        (* Minimum initial dip for sticker signature [deg C] *)
    rBOEW_Threshold_TempSurge_degC: REAL;                        (* Minimum subsequent surge for sticker signature [deg C] *)
    rBOEW_Max_Propagation_Speed   : REAL;                        (* Upper physical boundary for sticker wave [m/s] *)
    rBOEW_Min_Propagation_Speed   : REAL;                        (* Lower physical boundary for sticker wave [m/s] *)
    
    (* --- HYDRAULIC NON-SINUSOIDAL OSCILLATOR PROFILING --- *)
    rOsc_Phase_Angle_rad          : REAL;     (* Instantaneous harmonic phase angle in radians [rad] *)
    rOsc_Angular_Velocity_rad_s   : REAL;     (* Mold oscillation angular frequency omega = 2*pi*f [rad/s] *)
    rOsc_Instantaneous_Pos_mm     : REAL;     (* Real-time target displacement calculated from waveform [mm] *)
    rOsc_Instantaneous_Vel_mm_s   : REAL;     (* Real-time target velocity of mold [mm/s] *)
    rOsc_Instantaneous_Acc_mm_s2  : REAL;     (* Real-time target acceleration of mold [mm/s2] *)
    rOsc_NegativeStripTime_Calc   : REAL;     (* Real-time integration of duration where V_mold > V_cast [ms] *)
    nOsc_Cycle_Sample_Count       : DINT;     (* Samples per oscillation stroke period [count] *)
    nOsc_NegStrip_Sample_Count    : DINT;     (* Samples where mold down-velocity exceeds strand speed [count] *)
    
    (* --- METALLURGICAL SOLIDIFICATION SHELL & CRATER PROFILE --- *)
    rK_Solidification_Const       : REAL;     (* Solidification coefficient K = 26..30 mm/min^0.5 [mm/min^0.5] *)
    rCast_Time_Elapsed_s          : REAL;     (* Active strand residence time along curved mold metallurgical path [s] *)
    rMold_Effective_Length_m      : REAL;     (* Effective copper plate contact length (e.g. 0.8m) [m] *)
    rMachine_Metallurgical_Len_m  : REAL;     (* Total metallurgical strand guide length (e.g. 18.5m) [m] *)
    
    (* --- SECONDARY AIR-MIST COOLING CALCULATION REGISTERS --- *)
    aSecCool_WaterSetpoint_lpm    : ARRAY[1..10] OF REAL; (* Metallurgically computed water flow setpoint [l/min] *)
    aSecCool_AirSetpoint_bar      : ARRAY[1..10] OF REAL; (* Target atomization air pressure setpoint [bar] *)
    aSecCool_ZoneSpecificHeat_kW  : ARRAY[1..10] OF REAL; (* Thermal energy extracted in each zone [kW] *)
    aSecCool_NozzleClogged_Flag   : ARRAY[1..10] OF BOOL; (* Pressure-flow hydraulic deviation alarm [bool] *)
    aSecCool_ZoneLength_m         : ARRAY[1..10] OF REAL; (* Physical metallurgical strand length of zone [m] *)
    aSecCool_SpecificWaterRatio   : ARRAY[1..10] OF REAL; (* Specific cooling water consumption index [l/kg] *)
    
    (* --- PACKML PRODUCTION FINITE STATE MACHINE VARIABLES --- *)
    nFSM_State                    : INT;      (* Active PackML state enumeration index *)
    nFSM_PreviousState            : INT;      (* Prior cycle state index for transition logging *)
    nFSM_DwellTimer_ms            : DINT;     (* State dwell timer accumulator [ms] *)
    bFSM_TransitionPermitted      : BOOL;     (* Precondition validation interlock flag [bool] *)
    bCold_Start_Done              : BOOL;     (* First-scan initialization latch [bool] *)
    
    (* --- ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM THRESHOLDS & DEBOUNCE --- *)
    rAlarm_MoldLevel_HH_mm        : REAL;     (* High-High emergency overflow trip threshold [mm] *)
    rAlarm_MoldLevel_H_mm         : REAL;     (* High meniscus level operating warning [mm] *)
    rAlarm_MoldLevel_L_mm         : REAL;     (* Low meniscus level operating warning [mm] *)
    rAlarm_MoldLevel_LL_mm        : REAL;     (* Low-Low deep vortex slag entrainment trip [mm] *)
    rAlarm_MoldLevel_Hyst_mm      : REAL;     (* Deadband hysteresis for mold level trips [mm] *)
    nDebounce_MoldLevel_HH_ms     : DINT;     (* Filter debounce counter for Level HH trip [ms] *)
    nDebounce_MoldLevel_LL_ms     : DINT;     (* Filter debounce counter for Level LL trip [ms] *)
    
    rAlarm_OscError_HH_mm         : REAL;     (* High-High hydraulic oscillator tracking error [mm] *)
    rAlarm_OscError_H_mm          : REAL;     (* High hydraulic oscillator tracking error [mm] *)
    rAlarm_OscError_Hyst_mm       : REAL;     (* Deadband hysteresis for oscillator error [mm] *)
    nDebounce_OscError_ms         : DINT;     (* Debounce accumulator for oscillator tracking error [ms] *)
    
    rAlarm_Tundish_LL_ton         : REAL;     (* Low-Low tundish weight slag suck-down trip [ton] *)
    rAlarm_Tundish_L_ton          : REAL;     (* Low tundish weight ladle shroud exchange warning [ton] *)
    rAlarm_Tundish_Hyst_ton       : REAL;     (* Deadband hysteresis for tundish weight trips [ton] *)
    nDebounce_Tundish_LL_ms       : DINT;     (* Debounce accumulator for tundish weight low trip [ms] *)
    
    rAlarm_SpeedSlip_HH_m_min     : REAL;     (* High-High pinch roll slippage deviation [m/min] *)
    nDebounce_SpeedSlip_ms        : DINT;     (* Debounce accumulator for roll slippage trip [ms] *)
    
    (* --- SAFETY INTEGRITY SYSTEM (SIS / SIF) ISO 13849-1 CAT 4 PL e --- *)
    bSIF_EStop_ChA_Healthy        : BOOL;     (* Cross-monitoring channel A health flag [bool] *)
    bSIF_EStop_ChB_Healthy        : BOOL;     (* Cross-monitoring channel B health flag [bool] *)
    nSIF_EStop_Discrepancy_ms     : DINT;     (* Dual-channel contact discrepancy accumulator [ms] *)
    bSIF_EmergencyDump_Latched    : BOOL;     (* Category 4 safety cut-off valve latched command [bool] *)
    bSIF_SteamExplosion_ZoneLock  : BOOL;     (* Secondary cooling spray chamber containment door interlock [bool] *)
    bSIF_HydraulicAccumulator_Lock: BOOL;     (* High-pressure nitrogen hydraulic accumulator isolation lock [bool] *)
    bSIF_TorchEnclosure_Safe      : BOOL;     (* Flying torch cutting chamber optical laser perimeter fence [bool] *)
    
    (* --- STATISTICAL PROCESS CONTROL (SPC) ACCUMULATORS --- *)
    nSPC_SampleCount              : DINT;     (* Rolling statistical sample counter [count] *)
    rSPC_Sum_MoldLevel_mm         : REAL;     (* Sum of mold meniscus level deviations [mm] *)
    rSPC_SumSq_MoldLevel_mm2      : REAL;     (* Sum of squares of mold meniscus level deviations [mm2] *)
    rSPC_Mean_MoldLevel_mm        : REAL;     (* Running mean mold meniscus level [mm] *)
    rSPC_Sigma_MoldLevel_mm       : REAL;     (* Running standard deviation of mold level [mm] *)
    rSPC_Sum_NegStrip_ms          : REAL;     (* Sum of negative strip time samples [ms] *)
    rSPC_SumSq_NegStrip_ms2       : REAL;     (* Sum of squares of negative strip time samples [ms2] *)
    rSPC_Mean_NegStrip_ms         : REAL;     (* Running mean negative strip time [ms] *)
    rSPC_Sigma_NegStrip_ms        : REAL;     (* Running standard deviation of negative strip time [ms] *)
    
    (* --- GENERAL MATHEMATICAL CALCULATION TEMPORARIES --- *)
    rTemp1                        : REAL;     (* General scratchpad floating-point register 1 *)
    rTemp2                        : REAL;     (* General scratchpad floating-point register 2 *)
    rTemp3                        : REAL;     (* General scratchpad floating-point register 3 *)
    rTemp4                        : REAL;     (* General scratchpad floating-point register 4 *)
    rTemp5                        : REAL;     (* General scratchpad floating-point register 5 *)
    nIndex1                       : INT;      (* Primary loop iteration index counter *)
    nIndex2                       : INT;      (* Secondary loop iteration index counter *)
    nIndex3                       : INT;      (* Tertiary loop iteration index counter *)
    bFlag1                        : BOOL;     (* General scratchpad logical boolean flag 1 *)
    bFlag2                        : BOOL;     (* General scratchpad logical boolean flag 2 *)
END_VAR


(* ======================================================================================= *)
(* FIRST-SCAN COLD-START & PARAMETER RE-INITIALIZATION (IEC 61131-3 COMPLIANT)            *)
(* ======================================================================================= *)
IF (NOT bCold_Start_Done) OR bCold_Start_Reset THEN
    (* --- RESET INTERNAL FLAGS & DWELL TIMERS --- *)
    nFSM_State := 10; (* State 10: DUMMY_BAR_INSERTION_SEALING *)
    nFSM_PreviousState := 0;
    nFSM_DwellTimer_ms := 0;
    bFSM_TransitionPermitted := FALSE;
    bBOEW_Sticker_Warning_Latched := FALSE;
    nBOEW_Suspect_TC_Channel := 0;
    rBOEW_PropagationVelocity_m_s := 0.0;
    bSIF_EmergencyDump_Latched := FALSE;
    
    (* --- MPC LEARNING RATE & SLEW LIMITS --- *)
    rMPC_AlphaLearningRate := 0.0085;
    rMaxDeltaU_SlideGate_Pct := 1.25;
    rMaxDeltaU_OscServo_lpm := 8.50;
    rMaxDeltaU_WaterSpray_lpm := 15.00;
    rMaxDeltaU_Withdrawal_m_min := 0.08;
    
    (* --- PHYSICAL ACTUATOR BOUNDARY CLAMPS --- *)
    rSlideGate_Min_Pct := 0.0;
    rSlideGate_Max_Pct := 100.0;
    rOsc_Servo_Min_lpm := -250.0;
    rOsc_Servo_Max_lpm := 250.0;
    rWaterSpray_Min_lpm := 5.0;
    rWaterSpray_Max_lpm := 350.0;
    rWithdrawal_Speed_Min_m_min := 0.10;
    rWithdrawal_Speed_Max_m_min := 3.00;
    
    (* --- 2oo3 TMR TOLERANCES & FAULT TRIP TIMERS --- *)
    rTol_Tundish_Weight_ton := 1.50;
    rTol_Mold_Level_mm := 2.50;
    rTol_Osc_LVDT_mm := 0.35;
    rTol_Mold_DeltaT_degC := 1.20;
    rTol_Strand_Speed_m_min := 0.15;
    nMax_Discrepancy_Time_ms := 500;
    nTundish_Discrepancy_Timer := 0;
    nMold_Level_Discrepancy_Timer := 0;
    nOsc_LVDT_Discrepancy_Timer := 0;
    nMold_RTD_Discrepancy_Timer := 0;
    nStrand_Speed_Discrepancy_Timer := 0;
    
    (* --- METALLURGICAL CONSTANTS & OSCILLATOR PARAMETERS --- *)
    rK_Solidification_Const := 28.5; (* Shell growth rate mm/min^0.5 *)
    rMold_Effective_Length_m := 0.80;
    rMachine_Metallurgical_Len_m := 18.50;
    rBOEW_Threshold_TempDip_degC := 8.5;
    rBOEW_Threshold_TempSurge_degC := 22.0;
    rBOEW_Max_Propagation_Speed := 0.055; (* ~3.3 m/min max downward tear speed *)
    rBOEW_Min_Propagation_Speed := 0.015; (* ~0.9 m/min min tear speed *)
    
    (* --- ANSI/ISA-18.2 ALARM TRIP POINTS & DEBOUNCE TIMERS --- *)
    rAlarm_MoldLevel_HH_mm := 12.0;
    rAlarm_MoldLevel_H_mm := 4.5;
    rAlarm_MoldLevel_L_mm := -4.5;
    rAlarm_MoldLevel_LL_mm := -12.0;
    rAlarm_MoldLevel_Hyst_mm := 0.8;
    nDebounce_MoldLevel_HH_ms := 0;
    nDebounce_MoldLevel_LL_ms := 0;
    rAlarm_OscError_HH_mm := 1.25;
    rAlarm_OscError_H_mm := 0.65;
    rAlarm_OscError_Hyst_mm := 0.10;
    nDebounce_OscError_ms := 0;
    rAlarm_Tundish_LL_ton := 12.0;
    rAlarm_Tundish_L_ton := 18.5;
    rAlarm_Tundish_Hyst_ton := 1.2;
    nDebounce_Tundish_LL_ms := 0;
    rAlarm_SpeedSlip_HH_m_min := 0.30;
    nDebounce_SpeedSlip_ms := 0;
    
    (* --- DISCRETE STATE-SPACE MATRIX mA (8x8 SYSTEM DYNAMICS) --- *)
    mA_Matrix[1, 1] := 0.9820;
    mA_Matrix[1, 2] := 0.0095;
    mA_Matrix[1, 3] := 0.0000;
    mA_Matrix[1, 4] := 0.0000;
    mA_Matrix[1, 5] := 0.0000;
    mA_Matrix[1, 6] := 0.0000;
    mA_Matrix[1, 7] := 0.0012;
    mA_Matrix[1, 8] := -0.0150;
    mA_Matrix[2, 1] := -0.0450;
    mA_Matrix[2, 2] := 0.9320;
    mA_Matrix[2, 3] := 0.0000;
    mA_Matrix[2, 4] := 0.0000;
    mA_Matrix[2, 5] := 0.0000;
    mA_Matrix[2, 6] := 0.0000;
    mA_Matrix[2, 7] := 0.0025;
    mA_Matrix[2, 8] := -0.0820;
    mA_Matrix[3, 1] := 0.0000;
    mA_Matrix[3, 2] := 0.0000;
    mA_Matrix[3, 3] := 0.8950;
    mA_Matrix[3, 4] := 0.0088;
    mA_Matrix[3, 5] := 0.0000;
    mA_Matrix[3, 6] := 0.0000;
    mA_Matrix[3, 7] := 0.0000;
    mA_Matrix[3, 8] := 0.0000;
    mA_Matrix[4, 1] := 0.0000;
    mA_Matrix[4, 2] := 0.0000;
    mA_Matrix[4, 3] := -0.1250;
    mA_Matrix[4, 4] := 0.8420;
    mA_Matrix[4, 5] := 0.0000;
    mA_Matrix[4, 6] := 0.0000;
    mA_Matrix[4, 7] := 0.0000;
    mA_Matrix[4, 8] := 0.0000;
    mA_Matrix[5, 1] := 0.0000;
    mA_Matrix[5, 2] := 0.0000;
    mA_Matrix[5, 3] := 0.0000;
    mA_Matrix[5, 4] := 0.0000;
    mA_Matrix[5, 5] := 0.9940;
    mA_Matrix[5, 6] := -0.0008;
    mA_Matrix[5, 7] := 0.0035;
    mA_Matrix[5, 8] := -0.0240;
    mA_Matrix[6, 1] := 0.0000;
    mA_Matrix[6, 2] := 0.0000;
    mA_Matrix[6, 3] := 0.0000;
    mA_Matrix[6, 4] := 0.0000;
    mA_Matrix[6, 5] := -0.0120;
    mA_Matrix[6, 6] := 0.9850;
    mA_Matrix[6, 7] := -0.0450;
    mA_Matrix[6, 8] := 0.1250;
    mA_Matrix[7, 1] := 0.0015;
    mA_Matrix[7, 2] := 0.0000;
    mA_Matrix[7, 3] := 0.0008;
    mA_Matrix[7, 4] := 0.0000;
    mA_Matrix[7, 5] := 0.0022;
    mA_Matrix[7, 6] := 0.0018;
    mA_Matrix[7, 7] := 0.9780;
    mA_Matrix[7, 8] := 0.0380;
    mA_Matrix[8, 1] := 0.0000;
    mA_Matrix[8, 2] := 0.0000;
    mA_Matrix[8, 3] := 0.0000;
    mA_Matrix[8, 4] := 0.0000;
    mA_Matrix[8, 5] := 0.0000;
    mA_Matrix[8, 6] := 0.0000;
    mA_Matrix[8, 7] := 0.0000;
    mA_Matrix[8, 8] := 0.9650;

    (* --- DISCRETE STATE-SPACE MATRIX mB (8x4 ACTUATOR GAINS) --- *)
    mB_Matrix[1, 1] := 0.0285;
    mB_Matrix[1, 2] := 0.0000;
    mB_Matrix[1, 3] := 0.0000;
    mB_Matrix[1, 4] := -0.0180;
    mB_Matrix[2, 1] := 0.1450;
    mB_Matrix[2, 2] := 0.0000;
    mB_Matrix[2, 3] := 0.0000;
    mB_Matrix[2, 4] := -0.0950;
    mB_Matrix[3, 1] := 0.0000;
    mB_Matrix[3, 2] := 0.0125;
    mB_Matrix[3, 3] := 0.0000;
    mB_Matrix[3, 4] := 0.0000;
    mB_Matrix[4, 1] := 0.0000;
    mB_Matrix[4, 2] := 0.0880;
    mB_Matrix[4, 3] := 0.0000;
    mB_Matrix[4, 4] := 0.0000;
    mB_Matrix[5, 1] := 0.0000;
    mB_Matrix[5, 2] := 0.0000;
    mB_Matrix[5, 3] := 0.0042;
    mB_Matrix[5, 4] := -0.0320;
    mB_Matrix[6, 1] := 0.0000;
    mB_Matrix[6, 2] := 0.0000;
    mB_Matrix[6, 3] := -0.0850;
    mB_Matrix[6, 4] := 0.1650;
    mB_Matrix[7, 1] := 0.0000;
    mB_Matrix[7, 2] := 0.0000;
    mB_Matrix[7, 3] := 0.0120;
    mB_Matrix[7, 4] := 0.0480;
    mB_Matrix[8, 1] := 0.0000;
    mB_Matrix[8, 2] := 0.0000;
    mB_Matrix[8, 3] := 0.0000;
    mB_Matrix[8, 4] := 0.0450;

    (* --- DISCRETE STATE-SPACE MATRIX mC (4x8 OBSERVATION MAP) --- *)
    mC_Matrix[1, 1] := 1.0000;
    mC_Matrix[1, 2] := 0.0000;
    mC_Matrix[1, 3] := 0.0000;
    mC_Matrix[1, 4] := 0.0000;
    mC_Matrix[1, 5] := 0.0000;
    mC_Matrix[1, 6] := 0.0000;
    mC_Matrix[1, 7] := 0.0000;
    mC_Matrix[1, 8] := 0.0000;
    mC_Matrix[2, 1] := 0.0000;
    mC_Matrix[2, 2] := 0.0000;
    mC_Matrix[2, 3] := 1.0000;
    mC_Matrix[2, 4] := 0.0000;
    mC_Matrix[2, 5] := 0.0000;
    mC_Matrix[2, 6] := 0.0000;
    mC_Matrix[2, 7] := 0.0000;
    mC_Matrix[2, 8] := 0.0000;
    mC_Matrix[3, 1] := 0.0000;
    mC_Matrix[3, 2] := 0.0000;
    mC_Matrix[3, 3] := 0.0000;
    mC_Matrix[3, 4] := 0.0000;
    mC_Matrix[3, 5] := 0.0000;
    mC_Matrix[3, 6] := 1.0000;
    mC_Matrix[3, 7] := 0.0000;
    mC_Matrix[3, 8] := 0.0000;
    mC_Matrix[4, 1] := 0.0000;
    mC_Matrix[4, 2] := 0.0000;
    mC_Matrix[4, 3] := 0.0000;
    mC_Matrix[4, 4] := 0.0000;
    mC_Matrix[4, 5] := 0.0000;
    mC_Matrix[4, 6] := 0.0000;
    mC_Matrix[4, 7] := 0.0000;
    mC_Matrix[4, 8] := 1.0000;

    (* --- DISCRETE STATE-SPACE MATRIX mD (4x4 DIRECT FEEDTHROUGH) --- *)
    mD_Matrix[1, 1] := 0.0000;
    mD_Matrix[1, 2] := 0.0000;
    mD_Matrix[1, 3] := 0.0000;
    mD_Matrix[1, 4] := 0.0000;
    mD_Matrix[2, 1] := 0.0000;
    mD_Matrix[2, 2] := 0.0000;
    mD_Matrix[2, 3] := 0.0000;
    mD_Matrix[2, 4] := 0.0000;
    mD_Matrix[3, 1] := 0.0000;
    mD_Matrix[3, 2] := 0.0000;
    mD_Matrix[3, 3] := 0.0000;
    mD_Matrix[3, 4] := 0.0000;
    mD_Matrix[4, 1] := 0.0000;
    mD_Matrix[4, 2] := 0.0000;
    mD_Matrix[4, 3] := 0.0000;
    mD_Matrix[4, 4] := 0.0000;

    (* --- MPC COST MATRIX mQ (8x8 STATE ERROR PENALTIES) --- *)
    mQ_StateWeight[1, 1] := 120.00;
    mQ_StateWeight[1, 2] := 0.00;
    mQ_StateWeight[1, 3] := 0.00;
    mQ_StateWeight[1, 4] := 0.00;
    mQ_StateWeight[1, 5] := 0.00;
    mQ_StateWeight[1, 6] := 0.00;
    mQ_StateWeight[1, 7] := 0.00;
    mQ_StateWeight[1, 8] := 0.00;
    mQ_StateWeight[2, 1] := 0.00;
    mQ_StateWeight[2, 2] := 35.00;
    mQ_StateWeight[2, 3] := 0.00;
    mQ_StateWeight[2, 4] := 0.00;
    mQ_StateWeight[2, 5] := 0.00;
    mQ_StateWeight[2, 6] := 0.00;
    mQ_StateWeight[2, 7] := 0.00;
    mQ_StateWeight[2, 8] := 0.00;
    mQ_StateWeight[3, 1] := 0.00;
    mQ_StateWeight[3, 2] := 0.00;
    mQ_StateWeight[3, 3] := 85.00;
    mQ_StateWeight[3, 4] := 0.00;
    mQ_StateWeight[3, 5] := 0.00;
    mQ_StateWeight[3, 6] := 0.00;
    mQ_StateWeight[3, 7] := 0.00;
    mQ_StateWeight[3, 8] := 0.00;
    mQ_StateWeight[4, 1] := 0.00;
    mQ_StateWeight[4, 2] := 0.00;
    mQ_StateWeight[4, 3] := 0.00;
    mQ_StateWeight[4, 4] := 20.00;
    mQ_StateWeight[4, 5] := 0.00;
    mQ_StateWeight[4, 6] := 0.00;
    mQ_StateWeight[4, 7] := 0.00;
    mQ_StateWeight[4, 8] := 0.00;
    mQ_StateWeight[5, 1] := 0.00;
    mQ_StateWeight[5, 2] := 0.00;
    mQ_StateWeight[5, 3] := 0.00;
    mQ_StateWeight[5, 4] := 0.00;
    mQ_StateWeight[5, 5] := 65.00;
    mQ_StateWeight[5, 6] := 0.00;
    mQ_StateWeight[5, 7] := 0.00;
    mQ_StateWeight[5, 8] := 0.00;
    mQ_StateWeight[6, 1] := 0.00;
    mQ_StateWeight[6, 2] := 0.00;
    mQ_StateWeight[6, 3] := 0.00;
    mQ_StateWeight[6, 4] := 0.00;
    mQ_StateWeight[6, 5] := 0.00;
    mQ_StateWeight[6, 6] := 45.00;
    mQ_StateWeight[6, 7] := 0.00;
    mQ_StateWeight[6, 8] := 0.00;
    mQ_StateWeight[7, 1] := 0.00;
    mQ_StateWeight[7, 2] := 0.00;
    mQ_StateWeight[7, 3] := 0.00;
    mQ_StateWeight[7, 4] := 0.00;
    mQ_StateWeight[7, 5] := 0.00;
    mQ_StateWeight[7, 6] := 0.00;
    mQ_StateWeight[7, 7] := 25.00;
    mQ_StateWeight[7, 8] := 0.00;
    mQ_StateWeight[8, 1] := 0.00;
    mQ_StateWeight[8, 2] := 0.00;
    mQ_StateWeight[8, 3] := 0.00;
    mQ_StateWeight[8, 4] := 0.00;
    mQ_StateWeight[8, 5] := 0.00;
    mQ_StateWeight[8, 6] := 0.00;
    mQ_StateWeight[8, 7] := 0.00;
    mQ_StateWeight[8, 8] := 95.00;

    (* --- MPC COST MATRIX mR (4x4 ACTUATOR DELTA PENALTIES) --- *)
    mR_ActuatorWeight[1, 1] := 15.00;
    mR_ActuatorWeight[1, 2] := 0.00;
    mR_ActuatorWeight[1, 3] := 0.00;
    mR_ActuatorWeight[1, 4] := 0.00;
    mR_ActuatorWeight[2, 1] := 0.00;
    mR_ActuatorWeight[2, 2] := 8.50;
    mR_ActuatorWeight[2, 3] := 0.00;
    mR_ActuatorWeight[2, 4] := 0.00;
    mR_ActuatorWeight[3, 1] := 0.00;
    mR_ActuatorWeight[3, 2] := 0.00;
    mR_ActuatorWeight[3, 3] := 5.00;
    mR_ActuatorWeight[3, 4] := 0.00;
    mR_ActuatorWeight[4, 1] := 0.00;
    mR_ActuatorWeight[4, 2] := 0.00;
    mR_ActuatorWeight[4, 3] := 0.00;
    mR_ActuatorWeight[4, 4] := 25.00;

    (* --- MPC COST MATRIX mP (8x8 TERMINAL STATE PENALTIES) --- *)
    mP_TerminalWeight[1, 1] := 250.00;
    mP_TerminalWeight[1, 2] := 0.00;
    mP_TerminalWeight[1, 3] := 0.00;
    mP_TerminalWeight[1, 4] := 0.00;
    mP_TerminalWeight[1, 5] := 0.00;
    mP_TerminalWeight[1, 6] := 0.00;
    mP_TerminalWeight[1, 7] := 0.00;
    mP_TerminalWeight[1, 8] := 0.00;
    mP_TerminalWeight[2, 1] := 0.00;
    mP_TerminalWeight[2, 2] := 75.00;
    mP_TerminalWeight[2, 3] := 0.00;
    mP_TerminalWeight[2, 4] := 0.00;
    mP_TerminalWeight[2, 5] := 0.00;
    mP_TerminalWeight[2, 6] := 0.00;
    mP_TerminalWeight[2, 7] := 0.00;
    mP_TerminalWeight[2, 8] := 0.00;
    mP_TerminalWeight[3, 1] := 0.00;
    mP_TerminalWeight[3, 2] := 0.00;
    mP_TerminalWeight[3, 3] := 180.00;
    mP_TerminalWeight[3, 4] := 0.00;
    mP_TerminalWeight[3, 5] := 0.00;
    mP_TerminalWeight[3, 6] := 0.00;
    mP_TerminalWeight[3, 7] := 0.00;
    mP_TerminalWeight[3, 8] := 0.00;
    mP_TerminalWeight[4, 1] := 0.00;
    mP_TerminalWeight[4, 2] := 0.00;
    mP_TerminalWeight[4, 3] := 0.00;
    mP_TerminalWeight[4, 4] := 45.00;
    mP_TerminalWeight[4, 5] := 0.00;
    mP_TerminalWeight[4, 6] := 0.00;
    mP_TerminalWeight[4, 7] := 0.00;
    mP_TerminalWeight[4, 8] := 0.00;
    mP_TerminalWeight[5, 1] := 0.00;
    mP_TerminalWeight[5, 2] := 0.00;
    mP_TerminalWeight[5, 3] := 0.00;
    mP_TerminalWeight[5, 4] := 0.00;
    mP_TerminalWeight[5, 5] := 140.00;
    mP_TerminalWeight[5, 6] := 0.00;
    mP_TerminalWeight[5, 7] := 0.00;
    mP_TerminalWeight[5, 8] := 0.00;
    mP_TerminalWeight[6, 1] := 0.00;
    mP_TerminalWeight[6, 2] := 0.00;
    mP_TerminalWeight[6, 3] := 0.00;
    mP_TerminalWeight[6, 4] := 0.00;
    mP_TerminalWeight[6, 5] := 0.00;
    mP_TerminalWeight[6, 6] := 95.00;
    mP_TerminalWeight[6, 7] := 0.00;
    mP_TerminalWeight[6, 8] := 0.00;
    mP_TerminalWeight[7, 1] := 0.00;
    mP_TerminalWeight[7, 2] := 0.00;
    mP_TerminalWeight[7, 3] := 0.00;
    mP_TerminalWeight[7, 4] := 0.00;
    mP_TerminalWeight[7, 5] := 0.00;
    mP_TerminalWeight[7, 6] := 0.00;
    mP_TerminalWeight[7, 7] := 50.00;
    mP_TerminalWeight[7, 8] := 0.00;
    mP_TerminalWeight[8, 1] := 0.00;
    mP_TerminalWeight[8, 2] := 0.00;
    mP_TerminalWeight[8, 3] := 0.00;
    mP_TerminalWeight[8, 4] := 0.00;
    mP_TerminalWeight[8, 5] := 0.00;
    mP_TerminalWeight[8, 6] := 0.00;
    mP_TerminalWeight[8, 7] := 0.00;
    mP_TerminalWeight[8, 8] := 210.00;

    (* --- INITIALIZE CURRENT & REFERENCE TRAJECTORIES --- *)
    aX_Current[1] := 0.0;
    aX_Reference[1] := 0.0;
    aX_Current[2] := 0.0;
    aX_Reference[2] := 0.0;
    aX_Current[3] := 0.0;
    aX_Reference[3] := 0.0;
    aX_Current[4] := 0.0;
    aX_Reference[4] := 0.0;
    aX_Current[5] := 0.0;
    aX_Reference[5] := 0.0;
    aX_Current[6] := 0.0;
    aX_Reference[6] := 0.0;
    aX_Current[7] := 0.0;
    aX_Reference[7] := 0.0;
    aX_Current[8] := 0.0;
    aX_Reference[8] := 0.0;
    aU_Current[1] := 0.0;
    aU_Reference[1] := 0.0;
    aU_Current[2] := 0.0;
    aU_Reference[2] := 0.0;
    aU_Current[3] := 0.0;
    aU_Reference[3] := 0.0;
    aU_Current[4] := 0.0;
    aU_Reference[4] := 0.0;

    (* --- INITIALIZE 64 THERMOCOUPLE BASELINE TEMPERATURES [deg C] --- *)
    aTC_Baseline_Temp_degC[1] := 142.0;
    aTC_Derivative_degC_s[1] := 0.0;
    aTC_InvertedWave_Detected[1] := FALSE;
    aTC_WaveStartTime_ms[1] := 0;
    aTC_History_degC[1, 1] := 142.0;
    aTC_History_degC[1, 2] := 142.0;
    aTC_History_degC[1, 3] := 142.0;
    aTC_History_degC[1, 4] := 142.0;
    aTC_History_degC[1, 5] := 142.0;
    aTC_History_degC[1, 6] := 142.0;
    aTC_History_degC[1, 7] := 142.0;
    aTC_History_degC[1, 8] := 142.0;
    aTC_History_degC[1, 9] := 142.0;
    aTC_History_degC[1, 10] := 142.0;
    aTC_Baseline_Temp_degC[2] := 143.5;
    aTC_Derivative_degC_s[2] := 0.0;
    aTC_InvertedWave_Detected[2] := FALSE;
    aTC_WaveStartTime_ms[2] := 0;
    aTC_History_degC[2, 1] := 143.5;
    aTC_History_degC[2, 2] := 143.5;
    aTC_History_degC[2, 3] := 143.5;
    aTC_History_degC[2, 4] := 143.5;
    aTC_History_degC[2, 5] := 143.5;
    aTC_History_degC[2, 6] := 143.5;
    aTC_History_degC[2, 7] := 143.5;
    aTC_History_degC[2, 8] := 143.5;
    aTC_History_degC[2, 9] := 143.5;
    aTC_History_degC[2, 10] := 143.5;
    aTC_Baseline_Temp_degC[3] := 142.8;
    aTC_Derivative_degC_s[3] := 0.0;
    aTC_InvertedWave_Detected[3] := FALSE;
    aTC_WaveStartTime_ms[3] := 0;
    aTC_History_degC[3, 1] := 142.8;
    aTC_History_degC[3, 2] := 142.8;
    aTC_History_degC[3, 3] := 142.8;
    aTC_History_degC[3, 4] := 142.8;
    aTC_History_degC[3, 5] := 142.8;
    aTC_History_degC[3, 6] := 142.8;
    aTC_History_degC[3, 7] := 142.8;
    aTC_History_degC[3, 8] := 142.8;
    aTC_History_degC[3, 9] := 142.8;
    aTC_History_degC[3, 10] := 142.8;
    aTC_Baseline_Temp_degC[4] := 141.5;
    aTC_Derivative_degC_s[4] := 0.0;
    aTC_InvertedWave_Detected[4] := FALSE;
    aTC_WaveStartTime_ms[4] := 0;
    aTC_History_degC[4, 1] := 141.5;
    aTC_History_degC[4, 2] := 141.5;
    aTC_History_degC[4, 3] := 141.5;
    aTC_History_degC[4, 4] := 141.5;
    aTC_History_degC[4, 5] := 141.5;
    aTC_History_degC[4, 6] := 141.5;
    aTC_History_degC[4, 7] := 141.5;
    aTC_History_degC[4, 8] := 141.5;
    aTC_History_degC[4, 9] := 141.5;
    aTC_History_degC[4, 10] := 141.5;
    aTC_Baseline_Temp_degC[5] := 124.0;
    aTC_Derivative_degC_s[5] := 0.0;
    aTC_InvertedWave_Detected[5] := FALSE;
    aTC_WaveStartTime_ms[5] := 0;
    aTC_History_degC[5, 1] := 124.0;
    aTC_History_degC[5, 2] := 124.0;
    aTC_History_degC[5, 3] := 124.0;
    aTC_History_degC[5, 4] := 124.0;
    aTC_History_degC[5, 5] := 124.0;
    aTC_History_degC[5, 6] := 124.0;
    aTC_History_degC[5, 7] := 124.0;
    aTC_History_degC[5, 8] := 124.0;
    aTC_History_degC[5, 9] := 124.0;
    aTC_History_degC[5, 10] := 124.0;
    aTC_Baseline_Temp_degC[6] := 125.2;
    aTC_Derivative_degC_s[6] := 0.0;
    aTC_InvertedWave_Detected[6] := FALSE;
    aTC_WaveStartTime_ms[6] := 0;
    aTC_History_degC[6, 1] := 125.2;
    aTC_History_degC[6, 2] := 125.2;
    aTC_History_degC[6, 3] := 125.2;
    aTC_History_degC[6, 4] := 125.2;
    aTC_History_degC[6, 5] := 125.2;
    aTC_History_degC[6, 6] := 125.2;
    aTC_History_degC[6, 7] := 125.2;
    aTC_History_degC[6, 8] := 125.2;
    aTC_History_degC[6, 9] := 125.2;
    aTC_History_degC[6, 10] := 125.2;
    aTC_Baseline_Temp_degC[7] := 124.8;
    aTC_Derivative_degC_s[7] := 0.0;
    aTC_InvertedWave_Detected[7] := FALSE;
    aTC_WaveStartTime_ms[7] := 0;
    aTC_History_degC[7, 1] := 124.8;
    aTC_History_degC[7, 2] := 124.8;
    aTC_History_degC[7, 3] := 124.8;
    aTC_History_degC[7, 4] := 124.8;
    aTC_History_degC[7, 5] := 124.8;
    aTC_History_degC[7, 6] := 124.8;
    aTC_History_degC[7, 7] := 124.8;
    aTC_History_degC[7, 8] := 124.8;
    aTC_History_degC[7, 9] := 124.8;
    aTC_History_degC[7, 10] := 124.8;
    aTC_Baseline_Temp_degC[8] := 123.5;
    aTC_Derivative_degC_s[8] := 0.0;
    aTC_InvertedWave_Detected[8] := FALSE;
    aTC_WaveStartTime_ms[8] := 0;
    aTC_History_degC[8, 1] := 123.5;
    aTC_History_degC[8, 2] := 123.5;
    aTC_History_degC[8, 3] := 123.5;
    aTC_History_degC[8, 4] := 123.5;
    aTC_History_degC[8, 5] := 123.5;
    aTC_History_degC[8, 6] := 123.5;
    aTC_History_degC[8, 7] := 123.5;
    aTC_History_degC[8, 8] := 123.5;
    aTC_History_degC[8, 9] := 123.5;
    aTC_History_degC[8, 10] := 123.5;
    aTC_Baseline_Temp_degC[9] := 102.0;
    aTC_Derivative_degC_s[9] := 0.0;
    aTC_InvertedWave_Detected[9] := FALSE;
    aTC_WaveStartTime_ms[9] := 0;
    aTC_History_degC[9, 1] := 102.0;
    aTC_History_degC[9, 2] := 102.0;
    aTC_History_degC[9, 3] := 102.0;
    aTC_History_degC[9, 4] := 102.0;
    aTC_History_degC[9, 5] := 102.0;
    aTC_History_degC[9, 6] := 102.0;
    aTC_History_degC[9, 7] := 102.0;
    aTC_History_degC[9, 8] := 102.0;
    aTC_History_degC[9, 9] := 102.0;
    aTC_History_degC[9, 10] := 102.0;
    aTC_Baseline_Temp_degC[10] := 103.1;
    aTC_Derivative_degC_s[10] := 0.0;
    aTC_InvertedWave_Detected[10] := FALSE;
    aTC_WaveStartTime_ms[10] := 0;
    aTC_History_degC[10, 1] := 103.1;
    aTC_History_degC[10, 2] := 103.1;
    aTC_History_degC[10, 3] := 103.1;
    aTC_History_degC[10, 4] := 103.1;
    aTC_History_degC[10, 5] := 103.1;
    aTC_History_degC[10, 6] := 103.1;
    aTC_History_degC[10, 7] := 103.1;
    aTC_History_degC[10, 8] := 103.1;
    aTC_History_degC[10, 9] := 103.1;
    aTC_History_degC[10, 10] := 103.1;
    aTC_Baseline_Temp_degC[11] := 102.5;
    aTC_Derivative_degC_s[11] := 0.0;
    aTC_InvertedWave_Detected[11] := FALSE;
    aTC_WaveStartTime_ms[11] := 0;
    aTC_History_degC[11, 1] := 102.5;
    aTC_History_degC[11, 2] := 102.5;
    aTC_History_degC[11, 3] := 102.5;
    aTC_History_degC[11, 4] := 102.5;
    aTC_History_degC[11, 5] := 102.5;
    aTC_History_degC[11, 6] := 102.5;
    aTC_History_degC[11, 7] := 102.5;
    aTC_History_degC[11, 8] := 102.5;
    aTC_History_degC[11, 9] := 102.5;
    aTC_History_degC[11, 10] := 102.5;
    aTC_Baseline_Temp_degC[12] := 101.2;
    aTC_Derivative_degC_s[12] := 0.0;
    aTC_InvertedWave_Detected[12] := FALSE;
    aTC_WaveStartTime_ms[12] := 0;
    aTC_History_degC[12, 1] := 101.2;
    aTC_History_degC[12, 2] := 101.2;
    aTC_History_degC[12, 3] := 101.2;
    aTC_History_degC[12, 4] := 101.2;
    aTC_History_degC[12, 5] := 101.2;
    aTC_History_degC[12, 6] := 101.2;
    aTC_History_degC[12, 7] := 101.2;
    aTC_History_degC[12, 8] := 101.2;
    aTC_History_degC[12, 9] := 101.2;
    aTC_History_degC[12, 10] := 101.2;
    aTC_Baseline_Temp_degC[13] := 82.0;
    aTC_Derivative_degC_s[13] := 0.0;
    aTC_InvertedWave_Detected[13] := FALSE;
    aTC_WaveStartTime_ms[13] := 0;
    aTC_History_degC[13, 1] := 82.0;
    aTC_History_degC[13, 2] := 82.0;
    aTC_History_degC[13, 3] := 82.0;
    aTC_History_degC[13, 4] := 82.0;
    aTC_History_degC[13, 5] := 82.0;
    aTC_History_degC[13, 6] := 82.0;
    aTC_History_degC[13, 7] := 82.0;
    aTC_History_degC[13, 8] := 82.0;
    aTC_History_degC[13, 9] := 82.0;
    aTC_History_degC[13, 10] := 82.0;
    aTC_Baseline_Temp_degC[14] := 83.2;
    aTC_Derivative_degC_s[14] := 0.0;
    aTC_InvertedWave_Detected[14] := FALSE;
    aTC_WaveStartTime_ms[14] := 0;
    aTC_History_degC[14, 1] := 83.2;
    aTC_History_degC[14, 2] := 83.2;
    aTC_History_degC[14, 3] := 83.2;
    aTC_History_degC[14, 4] := 83.2;
    aTC_History_degC[14, 5] := 83.2;
    aTC_History_degC[14, 6] := 83.2;
    aTC_History_degC[14, 7] := 83.2;
    aTC_History_degC[14, 8] := 83.2;
    aTC_History_degC[14, 9] := 83.2;
    aTC_History_degC[14, 10] := 83.2;
    aTC_Baseline_Temp_degC[15] := 82.5;
    aTC_Derivative_degC_s[15] := 0.0;
    aTC_InvertedWave_Detected[15] := FALSE;
    aTC_WaveStartTime_ms[15] := 0;
    aTC_History_degC[15, 1] := 82.5;
    aTC_History_degC[15, 2] := 82.5;
    aTC_History_degC[15, 3] := 82.5;
    aTC_History_degC[15, 4] := 82.5;
    aTC_History_degC[15, 5] := 82.5;
    aTC_History_degC[15, 6] := 82.5;
    aTC_History_degC[15, 7] := 82.5;
    aTC_History_degC[15, 8] := 82.5;
    aTC_History_degC[15, 9] := 82.5;
    aTC_History_degC[15, 10] := 82.5;
    aTC_Baseline_Temp_degC[16] := 81.0;
    aTC_Derivative_degC_s[16] := 0.0;
    aTC_InvertedWave_Detected[16] := FALSE;
    aTC_WaveStartTime_ms[16] := 0;
    aTC_History_degC[16, 1] := 81.0;
    aTC_History_degC[16, 2] := 81.0;
    aTC_History_degC[16, 3] := 81.0;
    aTC_History_degC[16, 4] := 81.0;
    aTC_History_degC[16, 5] := 81.0;
    aTC_History_degC[16, 6] := 81.0;
    aTC_History_degC[16, 7] := 81.0;
    aTC_History_degC[16, 8] := 81.0;
    aTC_History_degC[16, 9] := 81.0;
    aTC_History_degC[16, 10] := 81.0;
    aTC_Baseline_Temp_degC[17] := 144.0;
    aTC_Derivative_degC_s[17] := 0.0;
    aTC_InvertedWave_Detected[17] := FALSE;
    aTC_WaveStartTime_ms[17] := 0;
    aTC_History_degC[17, 1] := 144.0;
    aTC_History_degC[17, 2] := 144.0;
    aTC_History_degC[17, 3] := 144.0;
    aTC_History_degC[17, 4] := 144.0;
    aTC_History_degC[17, 5] := 144.0;
    aTC_History_degC[17, 6] := 144.0;
    aTC_History_degC[17, 7] := 144.0;
    aTC_History_degC[17, 8] := 144.0;
    aTC_History_degC[17, 9] := 144.0;
    aTC_History_degC[17, 10] := 144.0;
    aTC_Baseline_Temp_degC[18] := 145.2;
    aTC_Derivative_degC_s[18] := 0.0;
    aTC_InvertedWave_Detected[18] := FALSE;
    aTC_WaveStartTime_ms[18] := 0;
    aTC_History_degC[18, 1] := 145.2;
    aTC_History_degC[18, 2] := 145.2;
    aTC_History_degC[18, 3] := 145.2;
    aTC_History_degC[18, 4] := 145.2;
    aTC_History_degC[18, 5] := 145.2;
    aTC_History_degC[18, 6] := 145.2;
    aTC_History_degC[18, 7] := 145.2;
    aTC_History_degC[18, 8] := 145.2;
    aTC_History_degC[18, 9] := 145.2;
    aTC_History_degC[18, 10] := 145.2;
    aTC_Baseline_Temp_degC[19] := 144.6;
    aTC_Derivative_degC_s[19] := 0.0;
    aTC_InvertedWave_Detected[19] := FALSE;
    aTC_WaveStartTime_ms[19] := 0;
    aTC_History_degC[19, 1] := 144.6;
    aTC_History_degC[19, 2] := 144.6;
    aTC_History_degC[19, 3] := 144.6;
    aTC_History_degC[19, 4] := 144.6;
    aTC_History_degC[19, 5] := 144.6;
    aTC_History_degC[19, 6] := 144.6;
    aTC_History_degC[19, 7] := 144.6;
    aTC_History_degC[19, 8] := 144.6;
    aTC_History_degC[19, 9] := 144.6;
    aTC_History_degC[19, 10] := 144.6;
    aTC_Baseline_Temp_degC[20] := 143.8;
    aTC_Derivative_degC_s[20] := 0.0;
    aTC_InvertedWave_Detected[20] := FALSE;
    aTC_WaveStartTime_ms[20] := 0;
    aTC_History_degC[20, 1] := 143.8;
    aTC_History_degC[20, 2] := 143.8;
    aTC_History_degC[20, 3] := 143.8;
    aTC_History_degC[20, 4] := 143.8;
    aTC_History_degC[20, 5] := 143.8;
    aTC_History_degC[20, 6] := 143.8;
    aTC_History_degC[20, 7] := 143.8;
    aTC_History_degC[20, 8] := 143.8;
    aTC_History_degC[20, 9] := 143.8;
    aTC_History_degC[20, 10] := 143.8;
    aTC_Baseline_Temp_degC[21] := 125.0;
    aTC_Derivative_degC_s[21] := 0.0;
    aTC_InvertedWave_Detected[21] := FALSE;
    aTC_WaveStartTime_ms[21] := 0;
    aTC_History_degC[21, 1] := 125.0;
    aTC_History_degC[21, 2] := 125.0;
    aTC_History_degC[21, 3] := 125.0;
    aTC_History_degC[21, 4] := 125.0;
    aTC_History_degC[21, 5] := 125.0;
    aTC_History_degC[21, 6] := 125.0;
    aTC_History_degC[21, 7] := 125.0;
    aTC_History_degC[21, 8] := 125.0;
    aTC_History_degC[21, 9] := 125.0;
    aTC_History_degC[21, 10] := 125.0;
    aTC_Baseline_Temp_degC[22] := 126.1;
    aTC_Derivative_degC_s[22] := 0.0;
    aTC_InvertedWave_Detected[22] := FALSE;
    aTC_WaveStartTime_ms[22] := 0;
    aTC_History_degC[22, 1] := 126.1;
    aTC_History_degC[22, 2] := 126.1;
    aTC_History_degC[22, 3] := 126.1;
    aTC_History_degC[22, 4] := 126.1;
    aTC_History_degC[22, 5] := 126.1;
    aTC_History_degC[22, 6] := 126.1;
    aTC_History_degC[22, 7] := 126.1;
    aTC_History_degC[22, 8] := 126.1;
    aTC_History_degC[22, 9] := 126.1;
    aTC_History_degC[22, 10] := 126.1;
    aTC_Baseline_Temp_degC[23] := 125.5;
    aTC_Derivative_degC_s[23] := 0.0;
    aTC_InvertedWave_Detected[23] := FALSE;
    aTC_WaveStartTime_ms[23] := 0;
    aTC_History_degC[23, 1] := 125.5;
    aTC_History_degC[23, 2] := 125.5;
    aTC_History_degC[23, 3] := 125.5;
    aTC_History_degC[23, 4] := 125.5;
    aTC_History_degC[23, 5] := 125.5;
    aTC_History_degC[23, 6] := 125.5;
    aTC_History_degC[23, 7] := 125.5;
    aTC_History_degC[23, 8] := 125.5;
    aTC_History_degC[23, 9] := 125.5;
    aTC_History_degC[23, 10] := 125.5;
    aTC_Baseline_Temp_degC[24] := 124.2;
    aTC_Derivative_degC_s[24] := 0.0;
    aTC_InvertedWave_Detected[24] := FALSE;
    aTC_WaveStartTime_ms[24] := 0;
    aTC_History_degC[24, 1] := 124.2;
    aTC_History_degC[24, 2] := 124.2;
    aTC_History_degC[24, 3] := 124.2;
    aTC_History_degC[24, 4] := 124.2;
    aTC_History_degC[24, 5] := 124.2;
    aTC_History_degC[24, 6] := 124.2;
    aTC_History_degC[24, 7] := 124.2;
    aTC_History_degC[24, 8] := 124.2;
    aTC_History_degC[24, 9] := 124.2;
    aTC_History_degC[24, 10] := 124.2;
    aTC_Baseline_Temp_degC[25] := 103.0;
    aTC_Derivative_degC_s[25] := 0.0;
    aTC_InvertedWave_Detected[25] := FALSE;
    aTC_WaveStartTime_ms[25] := 0;
    aTC_History_degC[25, 1] := 103.0;
    aTC_History_degC[25, 2] := 103.0;
    aTC_History_degC[25, 3] := 103.0;
    aTC_History_degC[25, 4] := 103.0;
    aTC_History_degC[25, 5] := 103.0;
    aTC_History_degC[25, 6] := 103.0;
    aTC_History_degC[25, 7] := 103.0;
    aTC_History_degC[25, 8] := 103.0;
    aTC_History_degC[25, 9] := 103.0;
    aTC_History_degC[25, 10] := 103.0;
    aTC_Baseline_Temp_degC[26] := 104.2;
    aTC_Derivative_degC_s[26] := 0.0;
    aTC_InvertedWave_Detected[26] := FALSE;
    aTC_WaveStartTime_ms[26] := 0;
    aTC_History_degC[26, 1] := 104.2;
    aTC_History_degC[26, 2] := 104.2;
    aTC_History_degC[26, 3] := 104.2;
    aTC_History_degC[26, 4] := 104.2;
    aTC_History_degC[26, 5] := 104.2;
    aTC_History_degC[26, 6] := 104.2;
    aTC_History_degC[26, 7] := 104.2;
    aTC_History_degC[26, 8] := 104.2;
    aTC_History_degC[26, 9] := 104.2;
    aTC_History_degC[26, 10] := 104.2;
    aTC_Baseline_Temp_degC[27] := 103.6;
    aTC_Derivative_degC_s[27] := 0.0;
    aTC_InvertedWave_Detected[27] := FALSE;
    aTC_WaveStartTime_ms[27] := 0;
    aTC_History_degC[27, 1] := 103.6;
    aTC_History_degC[27, 2] := 103.6;
    aTC_History_degC[27, 3] := 103.6;
    aTC_History_degC[27, 4] := 103.6;
    aTC_History_degC[27, 5] := 103.6;
    aTC_History_degC[27, 6] := 103.6;
    aTC_History_degC[27, 7] := 103.6;
    aTC_History_degC[27, 8] := 103.6;
    aTC_History_degC[27, 9] := 103.6;
    aTC_History_degC[27, 10] := 103.6;
    aTC_Baseline_Temp_degC[28] := 102.5;
    aTC_Derivative_degC_s[28] := 0.0;
    aTC_InvertedWave_Detected[28] := FALSE;
    aTC_WaveStartTime_ms[28] := 0;
    aTC_History_degC[28, 1] := 102.5;
    aTC_History_degC[28, 2] := 102.5;
    aTC_History_degC[28, 3] := 102.5;
    aTC_History_degC[28, 4] := 102.5;
    aTC_History_degC[28, 5] := 102.5;
    aTC_History_degC[28, 6] := 102.5;
    aTC_History_degC[28, 7] := 102.5;
    aTC_History_degC[28, 8] := 102.5;
    aTC_History_degC[28, 9] := 102.5;
    aTC_History_degC[28, 10] := 102.5;
    aTC_Baseline_Temp_degC[29] := 83.0;
    aTC_Derivative_degC_s[29] := 0.0;
    aTC_InvertedWave_Detected[29] := FALSE;
    aTC_WaveStartTime_ms[29] := 0;
    aTC_History_degC[29, 1] := 83.0;
    aTC_History_degC[29, 2] := 83.0;
    aTC_History_degC[29, 3] := 83.0;
    aTC_History_degC[29, 4] := 83.0;
    aTC_History_degC[29, 5] := 83.0;
    aTC_History_degC[29, 6] := 83.0;
    aTC_History_degC[29, 7] := 83.0;
    aTC_History_degC[29, 8] := 83.0;
    aTC_History_degC[29, 9] := 83.0;
    aTC_History_degC[29, 10] := 83.0;
    aTC_Baseline_Temp_degC[30] := 84.1;
    aTC_Derivative_degC_s[30] := 0.0;
    aTC_InvertedWave_Detected[30] := FALSE;
    aTC_WaveStartTime_ms[30] := 0;
    aTC_History_degC[30, 1] := 84.1;
    aTC_History_degC[30, 2] := 84.1;
    aTC_History_degC[30, 3] := 84.1;
    aTC_History_degC[30, 4] := 84.1;
    aTC_History_degC[30, 5] := 84.1;
    aTC_History_degC[30, 6] := 84.1;
    aTC_History_degC[30, 7] := 84.1;
    aTC_History_degC[30, 8] := 84.1;
    aTC_History_degC[30, 9] := 84.1;
    aTC_History_degC[30, 10] := 84.1;
    aTC_Baseline_Temp_degC[31] := 83.5;
    aTC_Derivative_degC_s[31] := 0.0;
    aTC_InvertedWave_Detected[31] := FALSE;
    aTC_WaveStartTime_ms[31] := 0;
    aTC_History_degC[31, 1] := 83.5;
    aTC_History_degC[31, 2] := 83.5;
    aTC_History_degC[31, 3] := 83.5;
    aTC_History_degC[31, 4] := 83.5;
    aTC_History_degC[31, 5] := 83.5;
    aTC_History_degC[31, 6] := 83.5;
    aTC_History_degC[31, 7] := 83.5;
    aTC_History_degC[31, 8] := 83.5;
    aTC_History_degC[31, 9] := 83.5;
    aTC_History_degC[31, 10] := 83.5;
    aTC_Baseline_Temp_degC[32] := 82.0;
    aTC_Derivative_degC_s[32] := 0.0;
    aTC_InvertedWave_Detected[32] := FALSE;
    aTC_WaveStartTime_ms[32] := 0;
    aTC_History_degC[32, 1] := 82.0;
    aTC_History_degC[32, 2] := 82.0;
    aTC_History_degC[32, 3] := 82.0;
    aTC_History_degC[32, 4] := 82.0;
    aTC_History_degC[32, 5] := 82.0;
    aTC_History_degC[32, 6] := 82.0;
    aTC_History_degC[32, 7] := 82.0;
    aTC_History_degC[32, 8] := 82.0;
    aTC_History_degC[32, 9] := 82.0;
    aTC_History_degC[32, 10] := 82.0;
    aTC_Baseline_Temp_degC[33] := 140.0;
    aTC_Derivative_degC_s[33] := 0.0;
    aTC_InvertedWave_Detected[33] := FALSE;
    aTC_WaveStartTime_ms[33] := 0;
    aTC_History_degC[33, 1] := 140.0;
    aTC_History_degC[33, 2] := 140.0;
    aTC_History_degC[33, 3] := 140.0;
    aTC_History_degC[33, 4] := 140.0;
    aTC_History_degC[33, 5] := 140.0;
    aTC_History_degC[33, 6] := 140.0;
    aTC_History_degC[33, 7] := 140.0;
    aTC_History_degC[33, 8] := 140.0;
    aTC_History_degC[33, 9] := 140.0;
    aTC_History_degC[33, 10] := 140.0;
    aTC_Baseline_Temp_degC[34] := 141.2;
    aTC_Derivative_degC_s[34] := 0.0;
    aTC_InvertedWave_Detected[34] := FALSE;
    aTC_WaveStartTime_ms[34] := 0;
    aTC_History_degC[34, 1] := 141.2;
    aTC_History_degC[34, 2] := 141.2;
    aTC_History_degC[34, 3] := 141.2;
    aTC_History_degC[34, 4] := 141.2;
    aTC_History_degC[34, 5] := 141.2;
    aTC_History_degC[34, 6] := 141.2;
    aTC_History_degC[34, 7] := 141.2;
    aTC_History_degC[34, 8] := 141.2;
    aTC_History_degC[34, 9] := 141.2;
    aTC_History_degC[34, 10] := 141.2;
    aTC_Baseline_Temp_degC[35] := 140.8;
    aTC_Derivative_degC_s[35] := 0.0;
    aTC_InvertedWave_Detected[35] := FALSE;
    aTC_WaveStartTime_ms[35] := 0;
    aTC_History_degC[35, 1] := 140.8;
    aTC_History_degC[35, 2] := 140.8;
    aTC_History_degC[35, 3] := 140.8;
    aTC_History_degC[35, 4] := 140.8;
    aTC_History_degC[35, 5] := 140.8;
    aTC_History_degC[35, 6] := 140.8;
    aTC_History_degC[35, 7] := 140.8;
    aTC_History_degC[35, 8] := 140.8;
    aTC_History_degC[35, 9] := 140.8;
    aTC_History_degC[35, 10] := 140.8;
    aTC_Baseline_Temp_degC[36] := 139.5;
    aTC_Derivative_degC_s[36] := 0.0;
    aTC_InvertedWave_Detected[36] := FALSE;
    aTC_WaveStartTime_ms[36] := 0;
    aTC_History_degC[36, 1] := 139.5;
    aTC_History_degC[36, 2] := 139.5;
    aTC_History_degC[36, 3] := 139.5;
    aTC_History_degC[36, 4] := 139.5;
    aTC_History_degC[36, 5] := 139.5;
    aTC_History_degC[36, 6] := 139.5;
    aTC_History_degC[36, 7] := 139.5;
    aTC_History_degC[36, 8] := 139.5;
    aTC_History_degC[36, 9] := 139.5;
    aTC_History_degC[36, 10] := 139.5;
    aTC_Baseline_Temp_degC[37] := 122.0;
    aTC_Derivative_degC_s[37] := 0.0;
    aTC_InvertedWave_Detected[37] := FALSE;
    aTC_WaveStartTime_ms[37] := 0;
    aTC_History_degC[37, 1] := 122.0;
    aTC_History_degC[37, 2] := 122.0;
    aTC_History_degC[37, 3] := 122.0;
    aTC_History_degC[37, 4] := 122.0;
    aTC_History_degC[37, 5] := 122.0;
    aTC_History_degC[37, 6] := 122.0;
    aTC_History_degC[37, 7] := 122.0;
    aTC_History_degC[37, 8] := 122.0;
    aTC_History_degC[37, 9] := 122.0;
    aTC_History_degC[37, 10] := 122.0;
    aTC_Baseline_Temp_degC[38] := 123.0;
    aTC_Derivative_degC_s[38] := 0.0;
    aTC_InvertedWave_Detected[38] := FALSE;
    aTC_WaveStartTime_ms[38] := 0;
    aTC_History_degC[38, 1] := 123.0;
    aTC_History_degC[38, 2] := 123.0;
    aTC_History_degC[38, 3] := 123.0;
    aTC_History_degC[38, 4] := 123.0;
    aTC_History_degC[38, 5] := 123.0;
    aTC_History_degC[38, 6] := 123.0;
    aTC_History_degC[38, 7] := 123.0;
    aTC_History_degC[38, 8] := 123.0;
    aTC_History_degC[38, 9] := 123.0;
    aTC_History_degC[38, 10] := 123.0;
    aTC_Baseline_Temp_degC[39] := 122.5;
    aTC_Derivative_degC_s[39] := 0.0;
    aTC_InvertedWave_Detected[39] := FALSE;
    aTC_WaveStartTime_ms[39] := 0;
    aTC_History_degC[39, 1] := 122.5;
    aTC_History_degC[39, 2] := 122.5;
    aTC_History_degC[39, 3] := 122.5;
    aTC_History_degC[39, 4] := 122.5;
    aTC_History_degC[39, 5] := 122.5;
    aTC_History_degC[39, 6] := 122.5;
    aTC_History_degC[39, 7] := 122.5;
    aTC_History_degC[39, 8] := 122.5;
    aTC_History_degC[39, 9] := 122.5;
    aTC_History_degC[39, 10] := 122.5;
    aTC_Baseline_Temp_degC[40] := 121.2;
    aTC_Derivative_degC_s[40] := 0.0;
    aTC_InvertedWave_Detected[40] := FALSE;
    aTC_WaveStartTime_ms[40] := 0;
    aTC_History_degC[40, 1] := 121.2;
    aTC_History_degC[40, 2] := 121.2;
    aTC_History_degC[40, 3] := 121.2;
    aTC_History_degC[40, 4] := 121.2;
    aTC_History_degC[40, 5] := 121.2;
    aTC_History_degC[40, 6] := 121.2;
    aTC_History_degC[40, 7] := 121.2;
    aTC_History_degC[40, 8] := 121.2;
    aTC_History_degC[40, 9] := 121.2;
    aTC_History_degC[40, 10] := 121.2;
    aTC_Baseline_Temp_degC[41] := 101.0;
    aTC_Derivative_degC_s[41] := 0.0;
    aTC_InvertedWave_Detected[41] := FALSE;
    aTC_WaveStartTime_ms[41] := 0;
    aTC_History_degC[41, 1] := 101.0;
    aTC_History_degC[41, 2] := 101.0;
    aTC_History_degC[41, 3] := 101.0;
    aTC_History_degC[41, 4] := 101.0;
    aTC_History_degC[41, 5] := 101.0;
    aTC_History_degC[41, 6] := 101.0;
    aTC_History_degC[41, 7] := 101.0;
    aTC_History_degC[41, 8] := 101.0;
    aTC_History_degC[41, 9] := 101.0;
    aTC_History_degC[41, 10] := 101.0;
    aTC_Baseline_Temp_degC[42] := 102.0;
    aTC_Derivative_degC_s[42] := 0.0;
    aTC_InvertedWave_Detected[42] := FALSE;
    aTC_WaveStartTime_ms[42] := 0;
    aTC_History_degC[42, 1] := 102.0;
    aTC_History_degC[42, 2] := 102.0;
    aTC_History_degC[42, 3] := 102.0;
    aTC_History_degC[42, 4] := 102.0;
    aTC_History_degC[42, 5] := 102.0;
    aTC_History_degC[42, 6] := 102.0;
    aTC_History_degC[42, 7] := 102.0;
    aTC_History_degC[42, 8] := 102.0;
    aTC_History_degC[42, 9] := 102.0;
    aTC_History_degC[42, 10] := 102.0;
    aTC_Baseline_Temp_degC[43] := 101.5;
    aTC_Derivative_degC_s[43] := 0.0;
    aTC_InvertedWave_Detected[43] := FALSE;
    aTC_WaveStartTime_ms[43] := 0;
    aTC_History_degC[43, 1] := 101.5;
    aTC_History_degC[43, 2] := 101.5;
    aTC_History_degC[43, 3] := 101.5;
    aTC_History_degC[43, 4] := 101.5;
    aTC_History_degC[43, 5] := 101.5;
    aTC_History_degC[43, 6] := 101.5;
    aTC_History_degC[43, 7] := 101.5;
    aTC_History_degC[43, 8] := 101.5;
    aTC_History_degC[43, 9] := 101.5;
    aTC_History_degC[43, 10] := 101.5;
    aTC_Baseline_Temp_degC[44] := 100.2;
    aTC_Derivative_degC_s[44] := 0.0;
    aTC_InvertedWave_Detected[44] := FALSE;
    aTC_WaveStartTime_ms[44] := 0;
    aTC_History_degC[44, 1] := 100.2;
    aTC_History_degC[44, 2] := 100.2;
    aTC_History_degC[44, 3] := 100.2;
    aTC_History_degC[44, 4] := 100.2;
    aTC_History_degC[44, 5] := 100.2;
    aTC_History_degC[44, 6] := 100.2;
    aTC_History_degC[44, 7] := 100.2;
    aTC_History_degC[44, 8] := 100.2;
    aTC_History_degC[44, 9] := 100.2;
    aTC_History_degC[44, 10] := 100.2;
    aTC_Baseline_Temp_degC[45] := 81.0;
    aTC_Derivative_degC_s[45] := 0.0;
    aTC_InvertedWave_Detected[45] := FALSE;
    aTC_WaveStartTime_ms[45] := 0;
    aTC_History_degC[45, 1] := 81.0;
    aTC_History_degC[45, 2] := 81.0;
    aTC_History_degC[45, 3] := 81.0;
    aTC_History_degC[45, 4] := 81.0;
    aTC_History_degC[45, 5] := 81.0;
    aTC_History_degC[45, 6] := 81.0;
    aTC_History_degC[45, 7] := 81.0;
    aTC_History_degC[45, 8] := 81.0;
    aTC_History_degC[45, 9] := 81.0;
    aTC_History_degC[45, 10] := 81.0;
    aTC_Baseline_Temp_degC[46] := 82.0;
    aTC_Derivative_degC_s[46] := 0.0;
    aTC_InvertedWave_Detected[46] := FALSE;
    aTC_WaveStartTime_ms[46] := 0;
    aTC_History_degC[46, 1] := 82.0;
    aTC_History_degC[46, 2] := 82.0;
    aTC_History_degC[46, 3] := 82.0;
    aTC_History_degC[46, 4] := 82.0;
    aTC_History_degC[46, 5] := 82.0;
    aTC_History_degC[46, 6] := 82.0;
    aTC_History_degC[46, 7] := 82.0;
    aTC_History_degC[46, 8] := 82.0;
    aTC_History_degC[46, 9] := 82.0;
    aTC_History_degC[46, 10] := 82.0;
    aTC_Baseline_Temp_degC[47] := 81.5;
    aTC_Derivative_degC_s[47] := 0.0;
    aTC_InvertedWave_Detected[47] := FALSE;
    aTC_WaveStartTime_ms[47] := 0;
    aTC_History_degC[47, 1] := 81.5;
    aTC_History_degC[47, 2] := 81.5;
    aTC_History_degC[47, 3] := 81.5;
    aTC_History_degC[47, 4] := 81.5;
    aTC_History_degC[47, 5] := 81.5;
    aTC_History_degC[47, 6] := 81.5;
    aTC_History_degC[47, 7] := 81.5;
    aTC_History_degC[47, 8] := 81.5;
    aTC_History_degC[47, 9] := 81.5;
    aTC_History_degC[47, 10] := 81.5;
    aTC_Baseline_Temp_degC[48] := 80.2;
    aTC_Derivative_degC_s[48] := 0.0;
    aTC_InvertedWave_Detected[48] := FALSE;
    aTC_WaveStartTime_ms[48] := 0;
    aTC_History_degC[48, 1] := 80.2;
    aTC_History_degC[48, 2] := 80.2;
    aTC_History_degC[48, 3] := 80.2;
    aTC_History_degC[48, 4] := 80.2;
    aTC_History_degC[48, 5] := 80.2;
    aTC_History_degC[48, 6] := 80.2;
    aTC_History_degC[48, 7] := 80.2;
    aTC_History_degC[48, 8] := 80.2;
    aTC_History_degC[48, 9] := 80.2;
    aTC_History_degC[48, 10] := 80.2;
    aTC_Baseline_Temp_degC[49] := 141.0;
    aTC_Derivative_degC_s[49] := 0.0;
    aTC_InvertedWave_Detected[49] := FALSE;
    aTC_WaveStartTime_ms[49] := 0;
    aTC_History_degC[49, 1] := 141.0;
    aTC_History_degC[49, 2] := 141.0;
    aTC_History_degC[49, 3] := 141.0;
    aTC_History_degC[49, 4] := 141.0;
    aTC_History_degC[49, 5] := 141.0;
    aTC_History_degC[49, 6] := 141.0;
    aTC_History_degC[49, 7] := 141.0;
    aTC_History_degC[49, 8] := 141.0;
    aTC_History_degC[49, 9] := 141.0;
    aTC_History_degC[49, 10] := 141.0;
    aTC_Baseline_Temp_degC[50] := 142.5;
    aTC_Derivative_degC_s[50] := 0.0;
    aTC_InvertedWave_Detected[50] := FALSE;
    aTC_WaveStartTime_ms[50] := 0;
    aTC_History_degC[50, 1] := 142.5;
    aTC_History_degC[50, 2] := 142.5;
    aTC_History_degC[50, 3] := 142.5;
    aTC_History_degC[50, 4] := 142.5;
    aTC_History_degC[50, 5] := 142.5;
    aTC_History_degC[50, 6] := 142.5;
    aTC_History_degC[50, 7] := 142.5;
    aTC_History_degC[50, 8] := 142.5;
    aTC_History_degC[50, 9] := 142.5;
    aTC_History_degC[50, 10] := 142.5;
    aTC_Baseline_Temp_degC[51] := 141.8;
    aTC_Derivative_degC_s[51] := 0.0;
    aTC_InvertedWave_Detected[51] := FALSE;
    aTC_WaveStartTime_ms[51] := 0;
    aTC_History_degC[51, 1] := 141.8;
    aTC_History_degC[51, 2] := 141.8;
    aTC_History_degC[51, 3] := 141.8;
    aTC_History_degC[51, 4] := 141.8;
    aTC_History_degC[51, 5] := 141.8;
    aTC_History_degC[51, 6] := 141.8;
    aTC_History_degC[51, 7] := 141.8;
    aTC_History_degC[51, 8] := 141.8;
    aTC_History_degC[51, 9] := 141.8;
    aTC_History_degC[51, 10] := 141.8;
    aTC_Baseline_Temp_degC[52] := 140.5;
    aTC_Derivative_degC_s[52] := 0.0;
    aTC_InvertedWave_Detected[52] := FALSE;
    aTC_WaveStartTime_ms[52] := 0;
    aTC_History_degC[52, 1] := 140.5;
    aTC_History_degC[52, 2] := 140.5;
    aTC_History_degC[52, 3] := 140.5;
    aTC_History_degC[52, 4] := 140.5;
    aTC_History_degC[52, 5] := 140.5;
    aTC_History_degC[52, 6] := 140.5;
    aTC_History_degC[52, 7] := 140.5;
    aTC_History_degC[52, 8] := 140.5;
    aTC_History_degC[52, 9] := 140.5;
    aTC_History_degC[52, 10] := 140.5;
    aTC_Baseline_Temp_degC[53] := 123.0;
    aTC_Derivative_degC_s[53] := 0.0;
    aTC_InvertedWave_Detected[53] := FALSE;
    aTC_WaveStartTime_ms[53] := 0;
    aTC_History_degC[53, 1] := 123.0;
    aTC_History_degC[53, 2] := 123.0;
    aTC_History_degC[53, 3] := 123.0;
    aTC_History_degC[53, 4] := 123.0;
    aTC_History_degC[53, 5] := 123.0;
    aTC_History_degC[53, 6] := 123.0;
    aTC_History_degC[53, 7] := 123.0;
    aTC_History_degC[53, 8] := 123.0;
    aTC_History_degC[53, 9] := 123.0;
    aTC_History_degC[53, 10] := 123.0;
    aTC_Baseline_Temp_degC[54] := 124.2;
    aTC_Derivative_degC_s[54] := 0.0;
    aTC_InvertedWave_Detected[54] := FALSE;
    aTC_WaveStartTime_ms[54] := 0;
    aTC_History_degC[54, 1] := 124.2;
    aTC_History_degC[54, 2] := 124.2;
    aTC_History_degC[54, 3] := 124.2;
    aTC_History_degC[54, 4] := 124.2;
    aTC_History_degC[54, 5] := 124.2;
    aTC_History_degC[54, 6] := 124.2;
    aTC_History_degC[54, 7] := 124.2;
    aTC_History_degC[54, 8] := 124.2;
    aTC_History_degC[54, 9] := 124.2;
    aTC_History_degC[54, 10] := 124.2;
    aTC_Baseline_Temp_degC[55] := 123.8;
    aTC_Derivative_degC_s[55] := 0.0;
    aTC_InvertedWave_Detected[55] := FALSE;
    aTC_WaveStartTime_ms[55] := 0;
    aTC_History_degC[55, 1] := 123.8;
    aTC_History_degC[55, 2] := 123.8;
    aTC_History_degC[55, 3] := 123.8;
    aTC_History_degC[55, 4] := 123.8;
    aTC_History_degC[55, 5] := 123.8;
    aTC_History_degC[55, 6] := 123.8;
    aTC_History_degC[55, 7] := 123.8;
    aTC_History_degC[55, 8] := 123.8;
    aTC_History_degC[55, 9] := 123.8;
    aTC_History_degC[55, 10] := 123.8;
    aTC_Baseline_Temp_degC[56] := 122.5;
    aTC_Derivative_degC_s[56] := 0.0;
    aTC_InvertedWave_Detected[56] := FALSE;
    aTC_WaveStartTime_ms[56] := 0;
    aTC_History_degC[56, 1] := 122.5;
    aTC_History_degC[56, 2] := 122.5;
    aTC_History_degC[56, 3] := 122.5;
    aTC_History_degC[56, 4] := 122.5;
    aTC_History_degC[56, 5] := 122.5;
    aTC_History_degC[56, 6] := 122.5;
    aTC_History_degC[56, 7] := 122.5;
    aTC_History_degC[56, 8] := 122.5;
    aTC_History_degC[56, 9] := 122.5;
    aTC_History_degC[56, 10] := 122.5;
    aTC_Baseline_Temp_degC[57] := 102.0;
    aTC_Derivative_degC_s[57] := 0.0;
    aTC_InvertedWave_Detected[57] := FALSE;
    aTC_WaveStartTime_ms[57] := 0;
    aTC_History_degC[57, 1] := 102.0;
    aTC_History_degC[57, 2] := 102.0;
    aTC_History_degC[57, 3] := 102.0;
    aTC_History_degC[57, 4] := 102.0;
    aTC_History_degC[57, 5] := 102.0;
    aTC_History_degC[57, 6] := 102.0;
    aTC_History_degC[57, 7] := 102.0;
    aTC_History_degC[57, 8] := 102.0;
    aTC_History_degC[57, 9] := 102.0;
    aTC_History_degC[57, 10] := 102.0;
    aTC_Baseline_Temp_degC[58] := 103.0;
    aTC_Derivative_degC_s[58] := 0.0;
    aTC_InvertedWave_Detected[58] := FALSE;
    aTC_WaveStartTime_ms[58] := 0;
    aTC_History_degC[58, 1] := 103.0;
    aTC_History_degC[58, 2] := 103.0;
    aTC_History_degC[58, 3] := 103.0;
    aTC_History_degC[58, 4] := 103.0;
    aTC_History_degC[58, 5] := 103.0;
    aTC_History_degC[58, 6] := 103.0;
    aTC_History_degC[58, 7] := 103.0;
    aTC_History_degC[58, 8] := 103.0;
    aTC_History_degC[58, 9] := 103.0;
    aTC_History_degC[58, 10] := 103.0;
    aTC_Baseline_Temp_degC[59] := 102.6;
    aTC_Derivative_degC_s[59] := 0.0;
    aTC_InvertedWave_Detected[59] := FALSE;
    aTC_WaveStartTime_ms[59] := 0;
    aTC_History_degC[59, 1] := 102.6;
    aTC_History_degC[59, 2] := 102.6;
    aTC_History_degC[59, 3] := 102.6;
    aTC_History_degC[59, 4] := 102.6;
    aTC_History_degC[59, 5] := 102.6;
    aTC_History_degC[59, 6] := 102.6;
    aTC_History_degC[59, 7] := 102.6;
    aTC_History_degC[59, 8] := 102.6;
    aTC_History_degC[59, 9] := 102.6;
    aTC_History_degC[59, 10] := 102.6;
    aTC_Baseline_Temp_degC[60] := 101.5;
    aTC_Derivative_degC_s[60] := 0.0;
    aTC_InvertedWave_Detected[60] := FALSE;
    aTC_WaveStartTime_ms[60] := 0;
    aTC_History_degC[60, 1] := 101.5;
    aTC_History_degC[60, 2] := 101.5;
    aTC_History_degC[60, 3] := 101.5;
    aTC_History_degC[60, 4] := 101.5;
    aTC_History_degC[60, 5] := 101.5;
    aTC_History_degC[60, 6] := 101.5;
    aTC_History_degC[60, 7] := 101.5;
    aTC_History_degC[60, 8] := 101.5;
    aTC_History_degC[60, 9] := 101.5;
    aTC_History_degC[60, 10] := 101.5;
    aTC_Baseline_Temp_degC[61] := 82.0;
    aTC_Derivative_degC_s[61] := 0.0;
    aTC_InvertedWave_Detected[61] := FALSE;
    aTC_WaveStartTime_ms[61] := 0;
    aTC_History_degC[61, 1] := 82.0;
    aTC_History_degC[61, 2] := 82.0;
    aTC_History_degC[61, 3] := 82.0;
    aTC_History_degC[61, 4] := 82.0;
    aTC_History_degC[61, 5] := 82.0;
    aTC_History_degC[61, 6] := 82.0;
    aTC_History_degC[61, 7] := 82.0;
    aTC_History_degC[61, 8] := 82.0;
    aTC_History_degC[61, 9] := 82.0;
    aTC_History_degC[61, 10] := 82.0;
    aTC_Baseline_Temp_degC[62] := 83.0;
    aTC_Derivative_degC_s[62] := 0.0;
    aTC_InvertedWave_Detected[62] := FALSE;
    aTC_WaveStartTime_ms[62] := 0;
    aTC_History_degC[62, 1] := 83.0;
    aTC_History_degC[62, 2] := 83.0;
    aTC_History_degC[62, 3] := 83.0;
    aTC_History_degC[62, 4] := 83.0;
    aTC_History_degC[62, 5] := 83.0;
    aTC_History_degC[62, 6] := 83.0;
    aTC_History_degC[62, 7] := 83.0;
    aTC_History_degC[62, 8] := 83.0;
    aTC_History_degC[62, 9] := 83.0;
    aTC_History_degC[62, 10] := 83.0;
    aTC_Baseline_Temp_degC[63] := 82.4;
    aTC_Derivative_degC_s[63] := 0.0;
    aTC_InvertedWave_Detected[63] := FALSE;
    aTC_WaveStartTime_ms[63] := 0;
    aTC_History_degC[63, 1] := 82.4;
    aTC_History_degC[63, 2] := 82.4;
    aTC_History_degC[63, 3] := 82.4;
    aTC_History_degC[63, 4] := 82.4;
    aTC_History_degC[63, 5] := 82.4;
    aTC_History_degC[63, 6] := 82.4;
    aTC_History_degC[63, 7] := 82.4;
    aTC_History_degC[63, 8] := 82.4;
    aTC_History_degC[63, 9] := 82.4;
    aTC_History_degC[63, 10] := 82.4;
    aTC_Baseline_Temp_degC[64] := 81.5;
    aTC_Derivative_degC_s[64] := 0.0;
    aTC_InvertedWave_Detected[64] := FALSE;
    aTC_WaveStartTime_ms[64] := 0;
    aTC_History_degC[64, 1] := 81.5;
    aTC_History_degC[64, 2] := 81.5;
    aTC_History_degC[64, 3] := 81.5;
    aTC_History_degC[64, 4] := 81.5;
    aTC_History_degC[64, 5] := 81.5;
    aTC_History_degC[64, 6] := 81.5;
    aTC_History_degC[64, 7] := 81.5;
    aTC_History_degC[64, 8] := 81.5;
    aTC_History_degC[64, 9] := 81.5;
    aTC_History_degC[64, 10] := 81.5;

    (* --- INITIALIZE SECONDARY COOLING 10 ZONES METALLURGICAL PARAMETERS --- *)
    aSecCool_ZoneLength_m[1] := 0.65;
    aSecCool_SpecificWaterRatio[1] := 0.28;
    aSecCool_WaterSetpoint_lpm[1] := 25.0;
    aSecCool_AirSetpoint_bar[1] := 3.50;
    aSecCool_NozzleClogged_Flag[1] := FALSE;
    aSecCool_ZoneLength_m[2] := 0.85;
    aSecCool_SpecificWaterRatio[2] := 0.24;
    aSecCool_WaterSetpoint_lpm[2] := 25.0;
    aSecCool_AirSetpoint_bar[2] := 3.50;
    aSecCool_NozzleClogged_Flag[2] := FALSE;
    aSecCool_ZoneLength_m[3] := 1.20;
    aSecCool_SpecificWaterRatio[3] := 0.20;
    aSecCool_WaterSetpoint_lpm[3] := 25.0;
    aSecCool_AirSetpoint_bar[3] := 3.50;
    aSecCool_NozzleClogged_Flag[3] := FALSE;
    aSecCool_ZoneLength_m[4] := 1.50;
    aSecCool_SpecificWaterRatio[4] := 0.16;
    aSecCool_WaterSetpoint_lpm[4] := 25.0;
    aSecCool_AirSetpoint_bar[4] := 3.50;
    aSecCool_NozzleClogged_Flag[4] := FALSE;
    aSecCool_ZoneLength_m[5] := 1.80;
    aSecCool_SpecificWaterRatio[5] := 0.12;
    aSecCool_WaterSetpoint_lpm[5] := 25.0;
    aSecCool_AirSetpoint_bar[5] := 3.50;
    aSecCool_NozzleClogged_Flag[5] := FALSE;
    aSecCool_ZoneLength_m[6] := 2.20;
    aSecCool_SpecificWaterRatio[6] := 0.10;
    aSecCool_WaterSetpoint_lpm[6] := 25.0;
    aSecCool_AirSetpoint_bar[6] := 3.50;
    aSecCool_NozzleClogged_Flag[6] := FALSE;
    aSecCool_ZoneLength_m[7] := 2.50;
    aSecCool_SpecificWaterRatio[7] := 0.08;
    aSecCool_WaterSetpoint_lpm[7] := 25.0;
    aSecCool_AirSetpoint_bar[7] := 3.50;
    aSecCool_NozzleClogged_Flag[7] := FALSE;
    aSecCool_ZoneLength_m[8] := 2.60;
    aSecCool_SpecificWaterRatio[8] := 0.06;
    aSecCool_WaterSetpoint_lpm[8] := 25.0;
    aSecCool_AirSetpoint_bar[8] := 3.50;
    aSecCool_NozzleClogged_Flag[8] := FALSE;
    aSecCool_ZoneLength_m[9] := 2.60;
    aSecCool_SpecificWaterRatio[9] := 0.04;
    aSecCool_WaterSetpoint_lpm[9] := 25.0;
    aSecCool_AirSetpoint_bar[9] := 3.50;
    aSecCool_NozzleClogged_Flag[9] := FALSE;
    aSecCool_ZoneLength_m[10] := 2.60;
    aSecCool_SpecificWaterRatio[10] := 0.02;
    aSecCool_WaterSetpoint_lpm[10] := 25.0;
    aSecCool_AirSetpoint_bar[10] := 3.50;
    aSecCool_NozzleClogged_Flag[10] := FALSE;

    (* --- RESET SPC STATISTICAL PROCESS CONTROL ACCUMULATORS --- *)
    nSPC_SampleCount := 0;
    rSPC_Sum_MoldLevel_mm := 0.0;
    rSPC_SumSq_MoldLevel_mm2 := 0.0;
    rSPC_Mean_MoldLevel_mm := 0.0;
    rSPC_Sigma_MoldLevel_mm := 0.0;
    rSPC_Sum_NegStrip_ms := 0.0;
    rSPC_SumSq_NegStrip_ms2 := 0.0;
    rSPC_Mean_NegStrip_ms := 0.0;
    rSPC_Sigma_NegStrip_ms := 0.0;
    rCpk_MoldLevel_Stability := 2.00;
    rCpk_Oscillator_NegativeStrip := 2.00;
    
    bCold_Start_Done := TRUE;
END_IF;


(* ======================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & DEGRADATION    *)
(* ISO 13849-1 / IEC 61508 HARMONIZED FAULT-TOLERANT ARCHITECTURE FOR 5 PROCESS TRIADS    *)
(* ======================================================================================= *)

(* --------------------------------------------------------------------------------------- *)
(* TRIAD 1: MOLD MENISCUS LEVEL SENSORS (A: RADIOMETRIC Co-60, B: EDDY-CURRENT, C: LASER) *)
(* --------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rMold_Level_SensorA_mm - rMold_Level_SensorB_mm); (* Delta AB *)
rTemp2 := ABS(rMold_Level_SensorB_mm - rMold_Level_SensorC_mm); (* Delta BC *)
rTemp3 := ABS(rMold_Level_SensorC_mm - rMold_Level_SensorA_mm); (* Delta CA *)

bFlag1 := (rTemp1 <= rTol_Mold_Level_mm); (* Match AB *)
bFlag2 := (rTemp2 <= rTol_Mold_Level_mm); (* Match BC *)
(* Check Pairwise Agreement & Select Voted Output *)
IF bFlag1 AND bFlag2 THEN
    (* All 3 channels agree: True 2oo3 triple modular consensus *)
    rVoted_Mold_Level_mm := (rMold_Level_SensorA_mm + rMold_Level_SensorB_mm + rMold_Level_SensorC_mm) / 3.0;
    bMold_Level_Healthy := TRUE;
    nMold_Level_Discrepancy_Timer := 0;
ELSIF bFlag1 AND (NOT bFlag2) THEN
    (* Channel C deviates: 2oo3 degrades bumplessly to 1oo2 across A & B *)
    rVoted_Mold_Level_mm := (rMold_Level_SensorA_mm + rMold_Level_SensorB_mm) * 0.5;
    bMold_Level_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nMold_Level_Discrepancy_Timer := nMold_Level_Discrepancy_Timer + 1;
    END_IF;
ELSIF (NOT bFlag1) AND bFlag2 THEN
    (* Channel A deviates: 2oo3 degrades bumplessly to 1oo2 across B & C *)
    rVoted_Mold_Level_mm := (rMold_Level_SensorB_mm + rMold_Level_SensorC_mm) * 0.5;
    bMold_Level_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nMold_Level_Discrepancy_Timer := nMold_Level_Discrepancy_Timer + 1;
    END_IF;
ELSIF (rTemp3 <= rTol_Mold_Level_mm) THEN
    (* Channel B deviates: 2oo3 degrades bumplessly to 1oo2 across C & A *)
    rVoted_Mold_Level_mm := (rMold_Level_SensorC_mm + rMold_Level_SensorA_mm) * 0.5;
    bMold_Level_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nMold_Level_Discrepancy_Timer := nMold_Level_Discrepancy_Timer + 1;
    END_IF;
ELSE
    (* Multi-channel failure: No two sensors agree within tolerance *)
    IF bClock_Pulse_1ms THEN
        nMold_Level_Discrepancy_Timer := nMold_Level_Discrepancy_Timer + 1;
    END_IF;
    IF nMold_Level_Discrepancy_Timer >= nMax_Discrepancy_Time_ms THEN
        bMold_Level_Healthy := FALSE;
        (* Latch last known good or median as failsafe hold *)
        IF (rMold_Level_SensorA_mm >= rMold_Level_SensorB_mm AND rMold_Level_SensorA_mm <= rMold_Level_SensorC_mm) OR
           (rMold_Level_SensorA_mm <= rMold_Level_SensorB_mm AND rMold_Level_SensorA_mm >= rMold_Level_SensorC_mm) THEN
            rVoted_Mold_Level_mm := rMold_Level_SensorA_mm;
        ELSIF (rMold_Level_SensorB_mm >= rMold_Level_SensorA_mm AND rMold_Level_SensorB_mm <= rMold_Level_SensorC_mm) OR
              (rMold_Level_SensorB_mm <= rMold_Level_SensorA_mm AND rMold_Level_SensorB_mm >= rMold_Level_SensorC_mm) THEN
            rVoted_Mold_Level_mm := rMold_Level_SensorB_mm;
        ELSE
            rVoted_Mold_Level_mm := rMold_Level_SensorC_mm;
        END_IF;
    END_IF;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* TRIAD 2: MOLD OSCILLATOR HYDRAULIC CYLINDER LVDT POSITION TRANSDUCERS (A, B, C)         *)
(* --------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rOsc_LVDT_SensorA_mm - rOsc_LVDT_SensorB_mm); (* Delta AB *)
rTemp2 := ABS(rOsc_LVDT_SensorB_mm - rOsc_LVDT_SensorC_mm); (* Delta BC *)
rTemp3 := ABS(rOsc_LVDT_SensorC_mm - rOsc_LVDT_SensorA_mm); (* Delta CA *)

bFlag1 := (rTemp1 <= rTol_Osc_LVDT_mm); (* Match AB *)
bFlag2 := (rTemp2 <= rTol_Osc_LVDT_mm); (* Match BC *)
IF bFlag1 AND bFlag2 THEN
    (* Triple consensus *)
    rVoted_Osc_LVDT_mm := (rOsc_LVDT_SensorA_mm + rOsc_LVDT_SensorB_mm + rOsc_LVDT_SensorC_mm) / 3.0;
    bOsc_LVDT_Healthy := TRUE;
    nOsc_LVDT_Discrepancy_Timer := 0;
ELSIF bFlag1 AND (NOT bFlag2) THEN
    (* Cylinder LVDT C deviates *)
    rVoted_Osc_LVDT_mm := (rOsc_LVDT_SensorA_mm + rOsc_LVDT_SensorB_mm) * 0.5;
    bOsc_LVDT_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nOsc_LVDT_Discrepancy_Timer := nOsc_LVDT_Discrepancy_Timer + 1;
    END_IF;
ELSIF (NOT bFlag1) AND bFlag2 THEN
    (* Cylinder LVDT A deviates *)
    rVoted_Osc_LVDT_mm := (rOsc_LVDT_SensorB_mm + rOsc_LVDT_SensorC_mm) * 0.5;
    bOsc_LVDT_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nOsc_LVDT_Discrepancy_Timer := nOsc_LVDT_Discrepancy_Timer + 1;
    END_IF;
ELSIF (rTemp3 <= rTol_Osc_LVDT_mm) THEN
    (* Cylinder LVDT B deviates *)
    rVoted_Osc_LVDT_mm := (rOsc_LVDT_SensorC_mm + rOsc_LVDT_SensorA_mm) * 0.5;
    bOsc_LVDT_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nOsc_LVDT_Discrepancy_Timer := nOsc_LVDT_Discrepancy_Timer + 1;
    END_IF;
ELSE
    (* Multiple LVDT feedback discrepancy *)
    IF bClock_Pulse_1ms THEN
        nOsc_LVDT_Discrepancy_Timer := nOsc_LVDT_Discrepancy_Timer + 1;
    END_IF;
    IF nOsc_LVDT_Discrepancy_Timer >= nMax_Discrepancy_Time_ms THEN
        bOsc_LVDT_Healthy := FALSE;
        IF (rOsc_LVDT_SensorA_mm >= rOsc_LVDT_SensorB_mm AND rOsc_LVDT_SensorA_mm <= rOsc_LVDT_SensorC_mm) OR
           (rOsc_LVDT_SensorA_mm <= rOsc_LVDT_SensorB_mm AND rOsc_LVDT_SensorA_mm >= rOsc_LVDT_SensorC_mm) THEN
            rVoted_Osc_LVDT_mm := rOsc_LVDT_SensorA_mm;
        ELSIF (rOsc_LVDT_SensorB_mm >= rOsc_LVDT_SensorA_mm AND rOsc_LVDT_SensorB_mm <= rOsc_LVDT_SensorC_mm) OR
              (rOsc_LVDT_SensorB_mm <= rOsc_LVDT_SensorA_mm AND rOsc_LVDT_SensorB_mm >= rOsc_LVDT_SensorC_mm) THEN
            rVoted_Osc_LVDT_mm := rOsc_LVDT_SensorB_mm;
        ELSE
            rVoted_Osc_LVDT_mm := rOsc_LVDT_SensorC_mm;
        END_IF;
    END_IF;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* TRIAD 3: MOLD WATER COOLING TEMPERATURE DIFFERENTIAL DELTA-T RTDs (A, B, C)             *)
(* --------------------------------------------------------------------------------------- *)
(* Calculate individual differential Delta-T readings [deg C] *)
rTemp4 := rMold_WaterOutletTempA_degC - rMold_WaterInletTempA_degC; (* Delta-T A *)
rTemp5 := rMold_WaterOutletTempB_degC - rMold_WaterInletTempB_degC; (* Delta-T B *)
rTemp3 := rMold_WaterOutletTempC_degC - rMold_WaterInletTempC_degC; (* Delta-T C *)
rTemp1 := ABS(rTemp4 - rTemp5); (* Discrepancy AB *)
rTemp2 := ABS(rTemp5 - rTemp3); (* Discrepancy BC *)

bFlag1 := (rTemp1 <= rTol_Mold_DeltaT_degC);
bFlag2 := (rTemp2 <= rTol_Mold_DeltaT_degC);
IF bFlag1 AND bFlag2 THEN
    rVoted_Mold_DeltaT_degC := (rTemp4 + rTemp5 + rTemp3) / 3.0;
    bMold_WaterRTD_Healthy := TRUE;
    nMold_RTD_Discrepancy_Timer := 0;
ELSIF bFlag1 AND (NOT bFlag2) THEN
    rVoted_Mold_DeltaT_degC := (rTemp4 + rTemp5) * 0.5;
    bMold_WaterRTD_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nMold_RTD_Discrepancy_Timer := nMold_RTD_Discrepancy_Timer + 1;
    END_IF;
ELSIF (NOT bFlag1) AND bFlag2 THEN
    rVoted_Mold_DeltaT_degC := (rTemp5 + rTemp3) * 0.5;
    bMold_WaterRTD_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nMold_RTD_Discrepancy_Timer := nMold_RTD_Discrepancy_Timer + 1;
    END_IF;
ELSIF (ABS(rTemp3 - rTemp4) <= rTol_Mold_DeltaT_degC) THEN
    rVoted_Mold_DeltaT_degC := (rTemp3 + rTemp4) * 0.5;
    bMold_WaterRTD_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nMold_RTD_Discrepancy_Timer := nMold_RTD_Discrepancy_Timer + 1;
    END_IF;
ELSE
    IF bClock_Pulse_1ms THEN
        nMold_RTD_Discrepancy_Timer := nMold_RTD_Discrepancy_Timer + 1;
    END_IF;
    IF nMold_RTD_Discrepancy_Timer >= nMax_Discrepancy_Time_ms THEN
        bMold_WaterRTD_Healthy := FALSE;
        IF (rTemp4 >= rTemp5 AND rTemp4 <= rTemp3) OR (rTemp4 <= rTemp5 AND rTemp4 >= rTemp3) THEN
            rVoted_Mold_DeltaT_degC := rTemp4;
        ELSIF (rTemp5 >= rTemp4 AND rTemp5 <= rTemp3) OR (rTemp5 <= rTemp4 AND rTemp5 >= rTemp3) THEN
            rVoted_Mold_DeltaT_degC := rTemp5;
        ELSE
            rVoted_Mold_DeltaT_degC := rTemp3;
        END_IF;
    END_IF;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* TRIAD 4: STRAND WITHDRAWAL PINCH ROLL TACHOMETERS (A: ENCODER, B: RESOLVER, C: RADAR)   *)
(* --------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rStrand_Speed_TachoA_m_min - rStrand_Speed_TachoB_m_min);
rTemp2 := ABS(rStrand_Speed_TachoB_m_min - rStrand_Speed_TachoC_m_min);
rTemp3 := ABS(rStrand_Speed_TachoC_m_min - rStrand_Speed_TachoA_m_min);

bFlag1 := (rTemp1 <= rTol_Strand_Speed_m_min);
bFlag2 := (rTemp2 <= rTol_Strand_Speed_m_min);
IF bFlag1 AND bFlag2 THEN
    rVoted_Strand_Speed_m_min := (rStrand_Speed_TachoA_m_min + rStrand_Speed_TachoB_m_min + rStrand_Speed_TachoC_m_min) / 3.0;
    bStrand_Speed_Healthy := TRUE;
    nStrand_Speed_Discrepancy_Timer := 0;
ELSIF bFlag1 AND (NOT bFlag2) THEN
    rVoted_Strand_Speed_m_min := (rStrand_Speed_TachoA_m_min + rStrand_Speed_TachoB_m_min) * 0.5;
    bStrand_Speed_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nStrand_Speed_Discrepancy_Timer := nStrand_Speed_Discrepancy_Timer + 1;
    END_IF;
ELSIF (NOT bFlag1) AND bFlag2 THEN
    rVoted_Strand_Speed_m_min := (rStrand_Speed_TachoB_m_min + rStrand_Speed_TachoC_m_min) * 0.5;
    bStrand_Speed_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nStrand_Speed_Discrepancy_Timer := nStrand_Speed_Discrepancy_Timer + 1;
    END_IF;
ELSIF (rTemp3 <= rTol_Strand_Speed_m_min) THEN
    rVoted_Strand_Speed_m_min := (rStrand_Speed_TachoC_m_min + rStrand_Speed_TachoA_m_min) * 0.5;
    bStrand_Speed_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nStrand_Speed_Discrepancy_Timer := nStrand_Speed_Discrepancy_Timer + 1;
    END_IF;
ELSE
    IF bClock_Pulse_1ms THEN
        nStrand_Speed_Discrepancy_Timer := nStrand_Speed_Discrepancy_Timer + 1;
    END_IF;
    IF nStrand_Speed_Discrepancy_Timer >= nMax_Discrepancy_Time_ms THEN
        bStrand_Speed_Healthy := FALSE;
        IF (rStrand_Speed_TachoA_m_min >= rStrand_Speed_TachoB_m_min AND rStrand_Speed_TachoA_m_min <= rStrand_Speed_TachoC_m_min) OR
           (rStrand_Speed_TachoA_m_min <= rStrand_Speed_TachoB_m_min AND rStrand_Speed_TachoA_m_min >= rStrand_Speed_TachoC_m_min) THEN
            rVoted_Strand_Speed_m_min := rStrand_Speed_TachoA_m_min;
        ELSIF (rStrand_Speed_TachoB_m_min >= rStrand_Speed_TachoA_m_min AND rStrand_Speed_TachoB_m_min <= rStrand_Speed_TachoC_m_min) OR
              (rStrand_Speed_TachoB_m_min <= rStrand_Speed_TachoA_m_min AND rStrand_Speed_TachoB_m_min >= rStrand_Speed_TachoC_m_min) THEN
            rVoted_Strand_Speed_m_min := rStrand_Speed_TachoB_m_min;
        ELSE
            rVoted_Strand_Speed_m_min := rStrand_Speed_TachoC_m_min;
        END_IF;
    END_IF;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* TRIAD 5: TUNDISH WEIGH CAR COMPRESSION LOAD CELLS (LOAD CELL A, B, C)                   *)
(* --------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rTundish_Weight_SensorA_ton - rTundish_Weight_SensorB_ton);
rTemp2 := ABS(rTundish_Weight_SensorB_ton - rTundish_Weight_SensorC_ton);
rTemp3 := ABS(rTundish_Weight_SensorC_ton - rTundish_Weight_SensorA_ton);

bFlag1 := (rTemp1 <= rTol_Tundish_Weight_ton);
bFlag2 := (rTemp2 <= rTol_Tundish_Weight_ton);
IF bFlag1 AND bFlag2 THEN
    rVoted_Tundish_Weight_ton := (rTundish_Weight_SensorA_ton + rTundish_Weight_SensorB_ton + rTundish_Weight_SensorC_ton) / 3.0;
    bTundish_Weight_Healthy := TRUE;
    nTundish_Discrepancy_Timer := 0;
ELSIF bFlag1 AND (NOT bFlag2) THEN
    rVoted_Tundish_Weight_ton := (rTundish_Weight_SensorA_ton + rTundish_Weight_SensorB_ton) * 0.5;
    bTundish_Weight_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nTundish_Discrepancy_Timer := nTundish_Discrepancy_Timer + 1;
    END_IF;
ELSIF (NOT bFlag1) AND bFlag2 THEN
    rVoted_Tundish_Weight_ton := (rTundish_Weight_SensorB_ton + rTundish_Weight_SensorC_ton) * 0.5;
    bTundish_Weight_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nTundish_Discrepancy_Timer := nTundish_Discrepancy_Timer + 1;
    END_IF;
ELSIF (rTemp3 <= rTol_Tundish_Weight_ton) THEN
    rVoted_Tundish_Weight_ton := (rTundish_Weight_SensorC_ton + rTundish_Weight_SensorA_ton) * 0.5;
    bTundish_Weight_Healthy := TRUE;
    IF bClock_Pulse_1ms THEN
        nTundish_Discrepancy_Timer := nTundish_Discrepancy_Timer + 1;
    END_IF;
ELSE
    IF bClock_Pulse_1ms THEN
        nTundish_Discrepancy_Timer := nTundish_Discrepancy_Timer + 1;
    END_IF;
    IF nTundish_Discrepancy_Timer >= nMax_Discrepancy_Time_ms THEN
        bTundish_Weight_Healthy := FALSE;
        IF (rTundish_Weight_SensorA_ton >= rTundish_Weight_SensorB_ton AND rTundish_Weight_SensorA_ton <= rTundish_Weight_SensorC_ton) OR
           (rTundish_Weight_SensorA_ton <= rTundish_Weight_SensorB_ton AND rTundish_Weight_SensorA_ton >= rTundish_Weight_SensorC_ton) THEN
            rVoted_Tundish_Weight_ton := rTundish_Weight_SensorA_ton;
        ELSIF (rTundish_Weight_SensorB_ton >= rTundish_Weight_SensorA_ton AND rTundish_Weight_SensorB_ton <= rTundish_Weight_SensorC_ton) OR
              (rTundish_Weight_SensorB_ton <= rTundish_Weight_SensorA_ton AND rTundish_Weight_SensorB_ton >= rTundish_Weight_SensorC_ton) THEN
            rVoted_Tundish_Weight_ton := rTundish_Weight_SensorB_ton;
        ELSE
            rVoted_Tundish_Weight_ton := rTundish_Weight_SensorC_ton;
        END_IF;
    END_IF;
END_IF;


(* ======================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & METALLURGY DYNAMICS    *)
(* ======================================================================================= *)

(* --- SECTION 2.1: DISCRETE STATE PROPAGATION (x[k+1] = A * x[k] + B * u[k]) --- *)
(* Unrolled Matrix Propagation for 8 Continuous Casting State Variables *)
aX_Current[1] := (mA_Matrix[1, 1] * aX_Current[1]) + (mA_Matrix[1, 2] * aX_Current[2]) + (mA_Matrix[1, 3] * aX_Current[3]) + (mA_Matrix[1, 4] * aX_Current[4]) + (mA_Matrix[1, 5] * aX_Current[5]) + (mA_Matrix[1, 6] * aX_Current[6]) + (mA_Matrix[1, 7] * aX_Current[7]) + (mA_Matrix[1, 8] * aX_Current[8]) +
                  (mB_Matrix[1, 1] * aU_Current[1]) + (mB_Matrix[1, 2] * aU_Current[2]) + (mB_Matrix[1, 3] * aU_Current[3]) + (mB_Matrix[1, 4] * aU_Current[4]);
aX_Current[2] := (mA_Matrix[2, 1] * aX_Current[1]) + (mA_Matrix[2, 2] * aX_Current[2]) + (mA_Matrix[2, 3] * aX_Current[3]) + (mA_Matrix[2, 4] * aX_Current[4]) + (mA_Matrix[2, 5] * aX_Current[5]) + (mA_Matrix[2, 6] * aX_Current[6]) + (mA_Matrix[2, 7] * aX_Current[7]) + (mA_Matrix[2, 8] * aX_Current[8]) +
                  (mB_Matrix[2, 1] * aU_Current[1]) + (mB_Matrix[2, 2] * aU_Current[2]) + (mB_Matrix[2, 3] * aU_Current[3]) + (mB_Matrix[2, 4] * aU_Current[4]);
aX_Current[3] := (mA_Matrix[3, 1] * aX_Current[1]) + (mA_Matrix[3, 2] * aX_Current[2]) + (mA_Matrix[3, 3] * aX_Current[3]) + (mA_Matrix[3, 4] * aX_Current[4]) + (mA_Matrix[3, 5] * aX_Current[5]) + (mA_Matrix[3, 6] * aX_Current[6]) + (mA_Matrix[3, 7] * aX_Current[7]) + (mA_Matrix[3, 8] * aX_Current[8]) +
                  (mB_Matrix[3, 1] * aU_Current[1]) + (mB_Matrix[3, 2] * aU_Current[2]) + (mB_Matrix[3, 3] * aU_Current[3]) + (mB_Matrix[3, 4] * aU_Current[4]);
aX_Current[4] := (mA_Matrix[4, 1] * aX_Current[1]) + (mA_Matrix[4, 2] * aX_Current[2]) + (mA_Matrix[4, 3] * aX_Current[3]) + (mA_Matrix[4, 4] * aX_Current[4]) + (mA_Matrix[4, 5] * aX_Current[5]) + (mA_Matrix[4, 6] * aX_Current[6]) + (mA_Matrix[4, 7] * aX_Current[7]) + (mA_Matrix[4, 8] * aX_Current[8]) +
                  (mB_Matrix[4, 1] * aU_Current[1]) + (mB_Matrix[4, 2] * aU_Current[2]) + (mB_Matrix[4, 3] * aU_Current[3]) + (mB_Matrix[4, 4] * aU_Current[4]);
aX_Current[5] := (mA_Matrix[5, 1] * aX_Current[1]) + (mA_Matrix[5, 2] * aX_Current[2]) + (mA_Matrix[5, 3] * aX_Current[3]) + (mA_Matrix[5, 4] * aX_Current[4]) + (mA_Matrix[5, 5] * aX_Current[5]) + (mA_Matrix[5, 6] * aX_Current[6]) + (mA_Matrix[5, 7] * aX_Current[7]) + (mA_Matrix[5, 8] * aX_Current[8]) +
                  (mB_Matrix[5, 1] * aU_Current[1]) + (mB_Matrix[5, 2] * aU_Current[2]) + (mB_Matrix[5, 3] * aU_Current[3]) + (mB_Matrix[5, 4] * aU_Current[4]);
aX_Current[6] := (mA_Matrix[6, 1] * aX_Current[1]) + (mA_Matrix[6, 2] * aX_Current[2]) + (mA_Matrix[6, 3] * aX_Current[3]) + (mA_Matrix[6, 4] * aX_Current[4]) + (mA_Matrix[6, 5] * aX_Current[5]) + (mA_Matrix[6, 6] * aX_Current[6]) + (mA_Matrix[6, 7] * aX_Current[7]) + (mA_Matrix[6, 8] * aX_Current[8]) +
                  (mB_Matrix[6, 1] * aU_Current[1]) + (mB_Matrix[6, 2] * aU_Current[2]) + (mB_Matrix[6, 3] * aU_Current[3]) + (mB_Matrix[6, 4] * aU_Current[4]);
aX_Current[7] := (mA_Matrix[7, 1] * aX_Current[1]) + (mA_Matrix[7, 2] * aX_Current[2]) + (mA_Matrix[7, 3] * aX_Current[3]) + (mA_Matrix[7, 4] * aX_Current[4]) + (mA_Matrix[7, 5] * aX_Current[5]) + (mA_Matrix[7, 6] * aX_Current[6]) + (mA_Matrix[7, 7] * aX_Current[7]) + (mA_Matrix[7, 8] * aX_Current[8]) +
                  (mB_Matrix[7, 1] * aU_Current[1]) + (mB_Matrix[7, 2] * aU_Current[2]) + (mB_Matrix[7, 3] * aU_Current[3]) + (mB_Matrix[7, 4] * aU_Current[4]);
aX_Current[8] := (mA_Matrix[8, 1] * aX_Current[1]) + (mA_Matrix[8, 2] * aX_Current[2]) + (mA_Matrix[8, 3] * aX_Current[3]) + (mA_Matrix[8, 4] * aX_Current[4]) + (mA_Matrix[8, 5] * aX_Current[5]) + (mA_Matrix[8, 6] * aX_Current[6]) + (mA_Matrix[8, 7] * aX_Current[7]) + (mA_Matrix[8, 8] * aX_Current[8]) +
                  (mB_Matrix[8, 1] * aU_Current[1]) + (mB_Matrix[8, 2] * aU_Current[2]) + (mB_Matrix[8, 3] * aU_Current[3]) + (mB_Matrix[8, 4] * aU_Current[4]);

(* --- SECTION 2.2: SENSOR OBSERVATION RESIDUAL & OUTPUT ESTIMATE (y[k] = C*x + D*u) --- *)
rTemp1 := (mC_Matrix[1, 1] * aX_Current[1]) + (mC_Matrix[1, 2] * aX_Current[2]) + (mC_Matrix[1, 3] * aX_Current[3]) + (mC_Matrix[1, 4] * aX_Current[4]) + (mC_Matrix[1, 5] * aX_Current[5]) + (mC_Matrix[1, 6] * aX_Current[6]) + (mC_Matrix[1, 7] * aX_Current[7]) + (mC_Matrix[1, 8] * aX_Current[8]) + (mD_Matrix[1, 1] * aU_Current[1]) + (mD_Matrix[1, 2] * aU_Current[2]) + (mD_Matrix[1, 3] * aU_Current[3]) + (mD_Matrix[1, 4] * aU_Current[4]);
rTemp2 := (mC_Matrix[2, 1] * aX_Current[1]) + (mC_Matrix[2, 2] * aX_Current[2]) + (mC_Matrix[2, 3] * aX_Current[3]) + (mC_Matrix[2, 4] * aX_Current[4]) + (mC_Matrix[2, 5] * aX_Current[5]) + (mC_Matrix[2, 6] * aX_Current[6]) + (mC_Matrix[2, 7] * aX_Current[7]) + (mC_Matrix[2, 8] * aX_Current[8]) + (mD_Matrix[2, 1] * aU_Current[1]) + (mD_Matrix[2, 2] * aU_Current[2]) + (mD_Matrix[2, 3] * aU_Current[3]) + (mD_Matrix[2, 4] * aU_Current[4]);
rTemp3 := (mC_Matrix[3, 1] * aX_Current[1]) + (mC_Matrix[3, 2] * aX_Current[2]) + (mC_Matrix[3, 3] * aX_Current[3]) + (mC_Matrix[3, 4] * aX_Current[4]) + (mC_Matrix[3, 5] * aX_Current[5]) + (mC_Matrix[3, 6] * aX_Current[6]) + (mC_Matrix[3, 7] * aX_Current[7]) + (mC_Matrix[3, 8] * aX_Current[8]) + (mD_Matrix[3, 1] * aU_Current[1]) + (mD_Matrix[3, 2] * aU_Current[2]) + (mD_Matrix[3, 3] * aU_Current[3]) + (mD_Matrix[3, 4] * aU_Current[4]);
rTemp4 := (mC_Matrix[4, 1] * aX_Current[1]) + (mC_Matrix[4, 2] * aX_Current[2]) + (mC_Matrix[4, 3] * aX_Current[3]) + (mC_Matrix[4, 4] * aX_Current[4]) + (mC_Matrix[4, 5] * aX_Current[5]) + (mC_Matrix[4, 6] * aX_Current[6]) + (mC_Matrix[4, 7] * aX_Current[7]) + (mC_Matrix[4, 8] * aX_Current[8]) + (mD_Matrix[4, 1] * aU_Current[1]) + (mD_Matrix[4, 2] * aU_Current[2]) + (mD_Matrix[4, 3] * aU_Current[3]) + (mD_Matrix[4, 4] * aU_Current[4]);

(* Sensor Innovation Fusion into Observer States *)
aX_Current[1] := (0.75 * aX_Current[1]) + (0.25 * (rVoted_Mold_Level_mm - rMold_Level_Setpoint_mm));
aX_Current[3] := (0.80 * aX_Current[3]) + (0.20 * (rVoted_Osc_LVDT_mm - rOsc_Instantaneous_Pos_mm));
aX_Current[8] := (0.85 * aX_Current[8]) + (0.15 * (rVoted_Strand_Speed_m_min - rStrand_Speed_Setpoint_m_min));

(* --- SECTION 2.3: MOLD COPPER PLATE TOTAL HEAT FLUX EXTRACTION --- *)
(* Q = (m_dot * c_p * Delta_T) / Area_copper *)
(* Mass flow rate of cooling water: m_dot = Flow [l/min] / 60.0 [kg/s] *)
(* Copper surface area: 4 faces * (Width [m] * Effective Length [m]) *)
rTemp1 := (rMold_WaterFlowRate_lpm / 60.0) * 4.186 * rVoted_Mold_DeltaT_degC; (* Heat extracted [kW] *)
rTemp2 := 4.0 * (rBillet_Section_Width_mm / 1000.0) * rMold_Effective_Length_m; (* Total mold area [m2] *)
IF rTemp2 > 0.05 THEN
    rMold_HeatFlux_Avg_kW_m2 := rTemp1 / rTemp2;
ELSE
    rMold_HeatFlux_Avg_kW_m2 := 1250.0; (* Failsafe fallback heat flux *)
END_IF;
aX_Current[7] := rMold_HeatFlux_Avg_kW_m2;

(* --- SECTION 2.4: SOLIDIFICATION SHELL THICKNESS & CRATER END PROFILE --- *)
(* Shell thickness growth law: s(t) = K * sqrt(t) [mm] *)
IF rVoted_Strand_Speed_m_min > 0.05 THEN
    (* Mold dwell time: t_mold = Mold_Length / Casting_Speed [min] *)
    rTemp1 := rMold_Effective_Length_m / rVoted_Strand_Speed_m_min; (* Dwell time in mold [min] *)
    IF rTemp1 > 0.001 THEN
        rShell_Thickness_Exit_mm := rK_Solidification_Const * SQRT(rTemp1);
    ELSE
        rShell_Thickness_Exit_mm := 12.0;
    END_IF;
    (* Metallurgical pool length / Liquid crater end: L_crater = (Half_Thickness / K)^2 * Speed *)
    rTemp2 := (rBillet_Section_Thickness_mm * 0.5) / rK_Solidification_Const;
    rLiquid_Crater_End_Pos_m := (rTemp2 * rTemp2) * rVoted_Strand_Speed_m_min;
ELSE
    rShell_Thickness_Exit_mm := 25.0;
    rLiquid_Crater_End_Pos_m := 1.0;
END_IF;
aX_Current[5] := rShell_Thickness_Exit_mm;

(* --- SECTION 2.5: NON-SINUSOIDAL MOLD OSCILLATOR HARMONIC SYNTHESIS --- *)
(* Target stroke peak-to-peak H = 2 * Stroke_Amplitude [mm] *)
(* Waveform modification factor alpha = t_down / t_cycle (0.55 .. 0.70) *)
IF rOsc_Frequency_Cmd_cpm > 10.0 THEN
    rOsc_Angular_Velocity_rad_s := (2.0 * 3.14159265 * rOsc_Frequency_Cmd_cpm) / 60.0;
    (* Advance phase angle with 1ms integration *)
    IF bClock_Pulse_1ms THEN
        rOsc_Phase_Angle_rad := rOsc_Phase_Angle_rad + (rOsc_Angular_Velocity_rad_s * 0.001);
        IF rOsc_Phase_Angle_rad >= 6.2831853 THEN
            rOsc_Phase_Angle_rad := rOsc_Phase_Angle_rad - 6.2831853;
            (* Reset cycle sample counters for negative strip time computation *)
            IF nOsc_Cycle_Sample_Count > 0 THEN
                rOsc_NegativeStripTime_ms := (DINT_TO_REAL(nOsc_NegStrip_Sample_Count) / DINT_TO_REAL(nOsc_Cycle_Sample_Count)) * (60000.0 / rOsc_Frequency_Cmd_cpm);
                rOsc_NegativeStripTime_Calc := rOsc_NegativeStripTime_ms;
                IF rVoted_Strand_Speed_m_min > 0.1 THEN
                    rOsc_NegativeStripRatio_Pct := ((rOsc_Instantaneous_Vel_mm_s - (rVoted_Strand_Speed_m_min * 1000.0 / 60.0)) / (rVoted_Strand_Speed_m_min * 1000.0 / 60.0)) * 100.0;
                END_IF;
            END_IF;
            nOsc_Cycle_Sample_Count := 0;
            nOsc_NegStrip_Sample_Count := 0;
        END_IF;
        nOsc_Cycle_Sample_Count := nOsc_Cycle_Sample_Count + 1;
    END_IF;
    
    (* Non-Sinusoidal Waveform Synthesis: Combination of Fundamental + 2nd Harmonic *)
    (* Displacement: z(t) = s * (sin(omega*t) - (alpha - 0.5) * sin(2*omega*t)) *)
    rTemp1 := rOsc_Stroke_Cmd_mm * 0.5; (* Stroke amplitude [mm] *)
    rTemp2 := (rOsc_Waveform_Factor_Alpha - 0.50) * 0.5; (* Harmonic skew factor *)
    rOsc_Instantaneous_Pos_mm := rTemp1 * (SIN(rOsc_Phase_Angle_rad) - (rTemp2 * SIN(2.0 * rOsc_Phase_Angle_rad)));
    rOsc_Cylinder_Pos_Cmd_mm := rOsc_Instantaneous_Pos_mm;
    
    (* Velocity: dz/dt = s * omega * (cos(omega*t) - 2 * (alpha - 0.5) * cos(2*omega*t)) *)
    rOsc_Instantaneous_Vel_mm_s := rTemp1 * rOsc_Angular_Velocity_rad_s * (COS(rOsc_Phase_Angle_rad) - (2.0 * rTemp2 * COS(2.0 * rOsc_Phase_Angle_rad)));
    
    (* Acceleration: d2z/dt2 = -s * omega^2 * (sin(omega*t) - 4 * (alpha - 0.5) * sin(2*omega*t)) *)
    rOsc_Instantaneous_Acc_mm_s2 := -rTemp1 * (rOsc_Angular_Velocity_rad_s * rOsc_Angular_Velocity_rad_s) * (SIN(rOsc_Phase_Angle_rad) - (4.0 * rTemp2 * SIN(2.0 * rOsc_Phase_Angle_rad)));
    
    (* Check for Negative Strip Condition: V_mold_down > V_cast *)
    (* Convention: Positive downward velocity *)
    IF bClock_Pulse_1ms THEN
        IF (-rOsc_Instantaneous_Vel_mm_s) > (rVoted_Strand_Speed_m_min * 1000.0 / 60.0) THEN
            nOsc_NegStrip_Sample_Count := nOsc_NegStrip_Sample_Count + 1;
        END_IF;
    END_IF;
ELSE
    rOsc_Instantaneous_Pos_mm := 0.0;
    rOsc_Instantaneous_Vel_mm_s := 0.0;
    rOsc_Instantaneous_Acc_mm_s2 := 0.0;
    rOsc_Cylinder_Pos_Cmd_mm := 0.0;
END_IF;

(* --- SECTION 2.6: BREAKOUT EARLY WARNING SYSTEM (BOEW) THERMAL WAVE TRACKING --- *)
(* 64 Copper Plate Embedded Thermocouples (4 Faces x 4 Rows x 4 Columns) *)
(* Sticker Defect Mechanism: Meniscus Shell Sticking -> Dip then Surge Wave propagating downward *)
IF bClock_Pulse_10ms THEN
    (* Shift History Ring Buffer & Calculate First Derivatives for All 64 Channels *)
    aTC_History_degC[1, 10] := aTC_History_degC[1, 9];
    aTC_History_degC[1, 9] := aTC_History_degC[1, 8];
    aTC_History_degC[1, 8] := aTC_History_degC[1, 7];
    aTC_History_degC[1, 7] := aTC_History_degC[1, 6];
    aTC_History_degC[1, 6] := aTC_History_degC[1, 5];
    aTC_History_degC[1, 5] := aTC_History_degC[1, 4];
    aTC_History_degC[1, 4] := aTC_History_degC[1, 3];
    aTC_History_degC[1, 3] := aTC_History_degC[1, 2];
    aTC_History_degC[1, 2] := aTC_History_degC[1, 1];
    aTC_History_degC[1, 1] := aMold_TC_Raw_degC[1];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[1] := (aMold_TC_Raw_degC[1] - aTC_History_degC[1, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[1] - aMold_TC_Raw_degC[1]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[1] THEN
            aTC_InvertedWave_Detected[1] := TRUE;
            aTC_WaveStartTime_ms[1] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[1] AND ((aMold_TC_Raw_degC[1] - aTC_Baseline_Temp_degC[1]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 1 *)
        nBOEW_Suspect_TC_Channel := 1;
    END_IF;
    aTC_History_degC[2, 10] := aTC_History_degC[2, 9];
    aTC_History_degC[2, 9] := aTC_History_degC[2, 8];
    aTC_History_degC[2, 8] := aTC_History_degC[2, 7];
    aTC_History_degC[2, 7] := aTC_History_degC[2, 6];
    aTC_History_degC[2, 6] := aTC_History_degC[2, 5];
    aTC_History_degC[2, 5] := aTC_History_degC[2, 4];
    aTC_History_degC[2, 4] := aTC_History_degC[2, 3];
    aTC_History_degC[2, 3] := aTC_History_degC[2, 2];
    aTC_History_degC[2, 2] := aTC_History_degC[2, 1];
    aTC_History_degC[2, 1] := aMold_TC_Raw_degC[2];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[2] := (aMold_TC_Raw_degC[2] - aTC_History_degC[2, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[2] - aMold_TC_Raw_degC[2]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[2] THEN
            aTC_InvertedWave_Detected[2] := TRUE;
            aTC_WaveStartTime_ms[2] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[2] AND ((aMold_TC_Raw_degC[2] - aTC_Baseline_Temp_degC[2]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 2 *)
        nBOEW_Suspect_TC_Channel := 2;
    END_IF;
    aTC_History_degC[3, 10] := aTC_History_degC[3, 9];
    aTC_History_degC[3, 9] := aTC_History_degC[3, 8];
    aTC_History_degC[3, 8] := aTC_History_degC[3, 7];
    aTC_History_degC[3, 7] := aTC_History_degC[3, 6];
    aTC_History_degC[3, 6] := aTC_History_degC[3, 5];
    aTC_History_degC[3, 5] := aTC_History_degC[3, 4];
    aTC_History_degC[3, 4] := aTC_History_degC[3, 3];
    aTC_History_degC[3, 3] := aTC_History_degC[3, 2];
    aTC_History_degC[3, 2] := aTC_History_degC[3, 1];
    aTC_History_degC[3, 1] := aMold_TC_Raw_degC[3];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[3] := (aMold_TC_Raw_degC[3] - aTC_History_degC[3, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[3] - aMold_TC_Raw_degC[3]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[3] THEN
            aTC_InvertedWave_Detected[3] := TRUE;
            aTC_WaveStartTime_ms[3] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[3] AND ((aMold_TC_Raw_degC[3] - aTC_Baseline_Temp_degC[3]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 3 *)
        nBOEW_Suspect_TC_Channel := 3;
    END_IF;
    aTC_History_degC[4, 10] := aTC_History_degC[4, 9];
    aTC_History_degC[4, 9] := aTC_History_degC[4, 8];
    aTC_History_degC[4, 8] := aTC_History_degC[4, 7];
    aTC_History_degC[4, 7] := aTC_History_degC[4, 6];
    aTC_History_degC[4, 6] := aTC_History_degC[4, 5];
    aTC_History_degC[4, 5] := aTC_History_degC[4, 4];
    aTC_History_degC[4, 4] := aTC_History_degC[4, 3];
    aTC_History_degC[4, 3] := aTC_History_degC[4, 2];
    aTC_History_degC[4, 2] := aTC_History_degC[4, 1];
    aTC_History_degC[4, 1] := aMold_TC_Raw_degC[4];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[4] := (aMold_TC_Raw_degC[4] - aTC_History_degC[4, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[4] - aMold_TC_Raw_degC[4]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[4] THEN
            aTC_InvertedWave_Detected[4] := TRUE;
            aTC_WaveStartTime_ms[4] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[4] AND ((aMold_TC_Raw_degC[4] - aTC_Baseline_Temp_degC[4]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 4 *)
        nBOEW_Suspect_TC_Channel := 4;
    END_IF;
    aTC_History_degC[5, 10] := aTC_History_degC[5, 9];
    aTC_History_degC[5, 9] := aTC_History_degC[5, 8];
    aTC_History_degC[5, 8] := aTC_History_degC[5, 7];
    aTC_History_degC[5, 7] := aTC_History_degC[5, 6];
    aTC_History_degC[5, 6] := aTC_History_degC[5, 5];
    aTC_History_degC[5, 5] := aTC_History_degC[5, 4];
    aTC_History_degC[5, 4] := aTC_History_degC[5, 3];
    aTC_History_degC[5, 3] := aTC_History_degC[5, 2];
    aTC_History_degC[5, 2] := aTC_History_degC[5, 1];
    aTC_History_degC[5, 1] := aMold_TC_Raw_degC[5];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[5] := (aMold_TC_Raw_degC[5] - aTC_History_degC[5, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[5] - aMold_TC_Raw_degC[5]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[5] THEN
            aTC_InvertedWave_Detected[5] := TRUE;
            aTC_WaveStartTime_ms[5] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[5] AND ((aMold_TC_Raw_degC[5] - aTC_Baseline_Temp_degC[5]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 5 *)
        nBOEW_Suspect_TC_Channel := 5;
    END_IF;
    aTC_History_degC[6, 10] := aTC_History_degC[6, 9];
    aTC_History_degC[6, 9] := aTC_History_degC[6, 8];
    aTC_History_degC[6, 8] := aTC_History_degC[6, 7];
    aTC_History_degC[6, 7] := aTC_History_degC[6, 6];
    aTC_History_degC[6, 6] := aTC_History_degC[6, 5];
    aTC_History_degC[6, 5] := aTC_History_degC[6, 4];
    aTC_History_degC[6, 4] := aTC_History_degC[6, 3];
    aTC_History_degC[6, 3] := aTC_History_degC[6, 2];
    aTC_History_degC[6, 2] := aTC_History_degC[6, 1];
    aTC_History_degC[6, 1] := aMold_TC_Raw_degC[6];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[6] := (aMold_TC_Raw_degC[6] - aTC_History_degC[6, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[6] - aMold_TC_Raw_degC[6]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[6] THEN
            aTC_InvertedWave_Detected[6] := TRUE;
            aTC_WaveStartTime_ms[6] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[6] AND ((aMold_TC_Raw_degC[6] - aTC_Baseline_Temp_degC[6]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 6 *)
        nBOEW_Suspect_TC_Channel := 6;
    END_IF;
    aTC_History_degC[7, 10] := aTC_History_degC[7, 9];
    aTC_History_degC[7, 9] := aTC_History_degC[7, 8];
    aTC_History_degC[7, 8] := aTC_History_degC[7, 7];
    aTC_History_degC[7, 7] := aTC_History_degC[7, 6];
    aTC_History_degC[7, 6] := aTC_History_degC[7, 5];
    aTC_History_degC[7, 5] := aTC_History_degC[7, 4];
    aTC_History_degC[7, 4] := aTC_History_degC[7, 3];
    aTC_History_degC[7, 3] := aTC_History_degC[7, 2];
    aTC_History_degC[7, 2] := aTC_History_degC[7, 1];
    aTC_History_degC[7, 1] := aMold_TC_Raw_degC[7];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[7] := (aMold_TC_Raw_degC[7] - aTC_History_degC[7, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[7] - aMold_TC_Raw_degC[7]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[7] THEN
            aTC_InvertedWave_Detected[7] := TRUE;
            aTC_WaveStartTime_ms[7] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[7] AND ((aMold_TC_Raw_degC[7] - aTC_Baseline_Temp_degC[7]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 7 *)
        nBOEW_Suspect_TC_Channel := 7;
    END_IF;
    aTC_History_degC[8, 10] := aTC_History_degC[8, 9];
    aTC_History_degC[8, 9] := aTC_History_degC[8, 8];
    aTC_History_degC[8, 8] := aTC_History_degC[8, 7];
    aTC_History_degC[8, 7] := aTC_History_degC[8, 6];
    aTC_History_degC[8, 6] := aTC_History_degC[8, 5];
    aTC_History_degC[8, 5] := aTC_History_degC[8, 4];
    aTC_History_degC[8, 4] := aTC_History_degC[8, 3];
    aTC_History_degC[8, 3] := aTC_History_degC[8, 2];
    aTC_History_degC[8, 2] := aTC_History_degC[8, 1];
    aTC_History_degC[8, 1] := aMold_TC_Raw_degC[8];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[8] := (aMold_TC_Raw_degC[8] - aTC_History_degC[8, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[8] - aMold_TC_Raw_degC[8]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[8] THEN
            aTC_InvertedWave_Detected[8] := TRUE;
            aTC_WaveStartTime_ms[8] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[8] AND ((aMold_TC_Raw_degC[8] - aTC_Baseline_Temp_degC[8]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 8 *)
        nBOEW_Suspect_TC_Channel := 8;
    END_IF;
    aTC_History_degC[9, 10] := aTC_History_degC[9, 9];
    aTC_History_degC[9, 9] := aTC_History_degC[9, 8];
    aTC_History_degC[9, 8] := aTC_History_degC[9, 7];
    aTC_History_degC[9, 7] := aTC_History_degC[9, 6];
    aTC_History_degC[9, 6] := aTC_History_degC[9, 5];
    aTC_History_degC[9, 5] := aTC_History_degC[9, 4];
    aTC_History_degC[9, 4] := aTC_History_degC[9, 3];
    aTC_History_degC[9, 3] := aTC_History_degC[9, 2];
    aTC_History_degC[9, 2] := aTC_History_degC[9, 1];
    aTC_History_degC[9, 1] := aMold_TC_Raw_degC[9];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[9] := (aMold_TC_Raw_degC[9] - aTC_History_degC[9, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[9] - aMold_TC_Raw_degC[9]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[9] THEN
            aTC_InvertedWave_Detected[9] := TRUE;
            aTC_WaveStartTime_ms[9] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[9] AND ((aMold_TC_Raw_degC[9] - aTC_Baseline_Temp_degC[9]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 9 *)
        nBOEW_Suspect_TC_Channel := 9;
    END_IF;
    aTC_History_degC[10, 10] := aTC_History_degC[10, 9];
    aTC_History_degC[10, 9] := aTC_History_degC[10, 8];
    aTC_History_degC[10, 8] := aTC_History_degC[10, 7];
    aTC_History_degC[10, 7] := aTC_History_degC[10, 6];
    aTC_History_degC[10, 6] := aTC_History_degC[10, 5];
    aTC_History_degC[10, 5] := aTC_History_degC[10, 4];
    aTC_History_degC[10, 4] := aTC_History_degC[10, 3];
    aTC_History_degC[10, 3] := aTC_History_degC[10, 2];
    aTC_History_degC[10, 2] := aTC_History_degC[10, 1];
    aTC_History_degC[10, 1] := aMold_TC_Raw_degC[10];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[10] := (aMold_TC_Raw_degC[10] - aTC_History_degC[10, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[10] - aMold_TC_Raw_degC[10]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[10] THEN
            aTC_InvertedWave_Detected[10] := TRUE;
            aTC_WaveStartTime_ms[10] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[10] AND ((aMold_TC_Raw_degC[10] - aTC_Baseline_Temp_degC[10]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 10 *)
        nBOEW_Suspect_TC_Channel := 10;
    END_IF;
    aTC_History_degC[11, 10] := aTC_History_degC[11, 9];
    aTC_History_degC[11, 9] := aTC_History_degC[11, 8];
    aTC_History_degC[11, 8] := aTC_History_degC[11, 7];
    aTC_History_degC[11, 7] := aTC_History_degC[11, 6];
    aTC_History_degC[11, 6] := aTC_History_degC[11, 5];
    aTC_History_degC[11, 5] := aTC_History_degC[11, 4];
    aTC_History_degC[11, 4] := aTC_History_degC[11, 3];
    aTC_History_degC[11, 3] := aTC_History_degC[11, 2];
    aTC_History_degC[11, 2] := aTC_History_degC[11, 1];
    aTC_History_degC[11, 1] := aMold_TC_Raw_degC[11];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[11] := (aMold_TC_Raw_degC[11] - aTC_History_degC[11, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[11] - aMold_TC_Raw_degC[11]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[11] THEN
            aTC_InvertedWave_Detected[11] := TRUE;
            aTC_WaveStartTime_ms[11] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[11] AND ((aMold_TC_Raw_degC[11] - aTC_Baseline_Temp_degC[11]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 11 *)
        nBOEW_Suspect_TC_Channel := 11;
    END_IF;
    aTC_History_degC[12, 10] := aTC_History_degC[12, 9];
    aTC_History_degC[12, 9] := aTC_History_degC[12, 8];
    aTC_History_degC[12, 8] := aTC_History_degC[12, 7];
    aTC_History_degC[12, 7] := aTC_History_degC[12, 6];
    aTC_History_degC[12, 6] := aTC_History_degC[12, 5];
    aTC_History_degC[12, 5] := aTC_History_degC[12, 4];
    aTC_History_degC[12, 4] := aTC_History_degC[12, 3];
    aTC_History_degC[12, 3] := aTC_History_degC[12, 2];
    aTC_History_degC[12, 2] := aTC_History_degC[12, 1];
    aTC_History_degC[12, 1] := aMold_TC_Raw_degC[12];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[12] := (aMold_TC_Raw_degC[12] - aTC_History_degC[12, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[12] - aMold_TC_Raw_degC[12]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[12] THEN
            aTC_InvertedWave_Detected[12] := TRUE;
            aTC_WaveStartTime_ms[12] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[12] AND ((aMold_TC_Raw_degC[12] - aTC_Baseline_Temp_degC[12]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 12 *)
        nBOEW_Suspect_TC_Channel := 12;
    END_IF;
    aTC_History_degC[13, 10] := aTC_History_degC[13, 9];
    aTC_History_degC[13, 9] := aTC_History_degC[13, 8];
    aTC_History_degC[13, 8] := aTC_History_degC[13, 7];
    aTC_History_degC[13, 7] := aTC_History_degC[13, 6];
    aTC_History_degC[13, 6] := aTC_History_degC[13, 5];
    aTC_History_degC[13, 5] := aTC_History_degC[13, 4];
    aTC_History_degC[13, 4] := aTC_History_degC[13, 3];
    aTC_History_degC[13, 3] := aTC_History_degC[13, 2];
    aTC_History_degC[13, 2] := aTC_History_degC[13, 1];
    aTC_History_degC[13, 1] := aMold_TC_Raw_degC[13];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[13] := (aMold_TC_Raw_degC[13] - aTC_History_degC[13, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[13] - aMold_TC_Raw_degC[13]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[13] THEN
            aTC_InvertedWave_Detected[13] := TRUE;
            aTC_WaveStartTime_ms[13] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[13] AND ((aMold_TC_Raw_degC[13] - aTC_Baseline_Temp_degC[13]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 13 *)
        nBOEW_Suspect_TC_Channel := 13;
    END_IF;
    aTC_History_degC[14, 10] := aTC_History_degC[14, 9];
    aTC_History_degC[14, 9] := aTC_History_degC[14, 8];
    aTC_History_degC[14, 8] := aTC_History_degC[14, 7];
    aTC_History_degC[14, 7] := aTC_History_degC[14, 6];
    aTC_History_degC[14, 6] := aTC_History_degC[14, 5];
    aTC_History_degC[14, 5] := aTC_History_degC[14, 4];
    aTC_History_degC[14, 4] := aTC_History_degC[14, 3];
    aTC_History_degC[14, 3] := aTC_History_degC[14, 2];
    aTC_History_degC[14, 2] := aTC_History_degC[14, 1];
    aTC_History_degC[14, 1] := aMold_TC_Raw_degC[14];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[14] := (aMold_TC_Raw_degC[14] - aTC_History_degC[14, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[14] - aMold_TC_Raw_degC[14]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[14] THEN
            aTC_InvertedWave_Detected[14] := TRUE;
            aTC_WaveStartTime_ms[14] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[14] AND ((aMold_TC_Raw_degC[14] - aTC_Baseline_Temp_degC[14]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 14 *)
        nBOEW_Suspect_TC_Channel := 14;
    END_IF;
    aTC_History_degC[15, 10] := aTC_History_degC[15, 9];
    aTC_History_degC[15, 9] := aTC_History_degC[15, 8];
    aTC_History_degC[15, 8] := aTC_History_degC[15, 7];
    aTC_History_degC[15, 7] := aTC_History_degC[15, 6];
    aTC_History_degC[15, 6] := aTC_History_degC[15, 5];
    aTC_History_degC[15, 5] := aTC_History_degC[15, 4];
    aTC_History_degC[15, 4] := aTC_History_degC[15, 3];
    aTC_History_degC[15, 3] := aTC_History_degC[15, 2];
    aTC_History_degC[15, 2] := aTC_History_degC[15, 1];
    aTC_History_degC[15, 1] := aMold_TC_Raw_degC[15];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[15] := (aMold_TC_Raw_degC[15] - aTC_History_degC[15, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[15] - aMold_TC_Raw_degC[15]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[15] THEN
            aTC_InvertedWave_Detected[15] := TRUE;
            aTC_WaveStartTime_ms[15] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[15] AND ((aMold_TC_Raw_degC[15] - aTC_Baseline_Temp_degC[15]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 15 *)
        nBOEW_Suspect_TC_Channel := 15;
    END_IF;
    aTC_History_degC[16, 10] := aTC_History_degC[16, 9];
    aTC_History_degC[16, 9] := aTC_History_degC[16, 8];
    aTC_History_degC[16, 8] := aTC_History_degC[16, 7];
    aTC_History_degC[16, 7] := aTC_History_degC[16, 6];
    aTC_History_degC[16, 6] := aTC_History_degC[16, 5];
    aTC_History_degC[16, 5] := aTC_History_degC[16, 4];
    aTC_History_degC[16, 4] := aTC_History_degC[16, 3];
    aTC_History_degC[16, 3] := aTC_History_degC[16, 2];
    aTC_History_degC[16, 2] := aTC_History_degC[16, 1];
    aTC_History_degC[16, 1] := aMold_TC_Raw_degC[16];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[16] := (aMold_TC_Raw_degC[16] - aTC_History_degC[16, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[16] - aMold_TC_Raw_degC[16]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[16] THEN
            aTC_InvertedWave_Detected[16] := TRUE;
            aTC_WaveStartTime_ms[16] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[16] AND ((aMold_TC_Raw_degC[16] - aTC_Baseline_Temp_degC[16]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 16 *)
        nBOEW_Suspect_TC_Channel := 16;
    END_IF;
    aTC_History_degC[17, 10] := aTC_History_degC[17, 9];
    aTC_History_degC[17, 9] := aTC_History_degC[17, 8];
    aTC_History_degC[17, 8] := aTC_History_degC[17, 7];
    aTC_History_degC[17, 7] := aTC_History_degC[17, 6];
    aTC_History_degC[17, 6] := aTC_History_degC[17, 5];
    aTC_History_degC[17, 5] := aTC_History_degC[17, 4];
    aTC_History_degC[17, 4] := aTC_History_degC[17, 3];
    aTC_History_degC[17, 3] := aTC_History_degC[17, 2];
    aTC_History_degC[17, 2] := aTC_History_degC[17, 1];
    aTC_History_degC[17, 1] := aMold_TC_Raw_degC[17];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[17] := (aMold_TC_Raw_degC[17] - aTC_History_degC[17, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[17] - aMold_TC_Raw_degC[17]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[17] THEN
            aTC_InvertedWave_Detected[17] := TRUE;
            aTC_WaveStartTime_ms[17] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[17] AND ((aMold_TC_Raw_degC[17] - aTC_Baseline_Temp_degC[17]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 17 *)
        nBOEW_Suspect_TC_Channel := 17;
    END_IF;
    aTC_History_degC[18, 10] := aTC_History_degC[18, 9];
    aTC_History_degC[18, 9] := aTC_History_degC[18, 8];
    aTC_History_degC[18, 8] := aTC_History_degC[18, 7];
    aTC_History_degC[18, 7] := aTC_History_degC[18, 6];
    aTC_History_degC[18, 6] := aTC_History_degC[18, 5];
    aTC_History_degC[18, 5] := aTC_History_degC[18, 4];
    aTC_History_degC[18, 4] := aTC_History_degC[18, 3];
    aTC_History_degC[18, 3] := aTC_History_degC[18, 2];
    aTC_History_degC[18, 2] := aTC_History_degC[18, 1];
    aTC_History_degC[18, 1] := aMold_TC_Raw_degC[18];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[18] := (aMold_TC_Raw_degC[18] - aTC_History_degC[18, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[18] - aMold_TC_Raw_degC[18]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[18] THEN
            aTC_InvertedWave_Detected[18] := TRUE;
            aTC_WaveStartTime_ms[18] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[18] AND ((aMold_TC_Raw_degC[18] - aTC_Baseline_Temp_degC[18]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 18 *)
        nBOEW_Suspect_TC_Channel := 18;
    END_IF;
    aTC_History_degC[19, 10] := aTC_History_degC[19, 9];
    aTC_History_degC[19, 9] := aTC_History_degC[19, 8];
    aTC_History_degC[19, 8] := aTC_History_degC[19, 7];
    aTC_History_degC[19, 7] := aTC_History_degC[19, 6];
    aTC_History_degC[19, 6] := aTC_History_degC[19, 5];
    aTC_History_degC[19, 5] := aTC_History_degC[19, 4];
    aTC_History_degC[19, 4] := aTC_History_degC[19, 3];
    aTC_History_degC[19, 3] := aTC_History_degC[19, 2];
    aTC_History_degC[19, 2] := aTC_History_degC[19, 1];
    aTC_History_degC[19, 1] := aMold_TC_Raw_degC[19];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[19] := (aMold_TC_Raw_degC[19] - aTC_History_degC[19, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[19] - aMold_TC_Raw_degC[19]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[19] THEN
            aTC_InvertedWave_Detected[19] := TRUE;
            aTC_WaveStartTime_ms[19] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[19] AND ((aMold_TC_Raw_degC[19] - aTC_Baseline_Temp_degC[19]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 19 *)
        nBOEW_Suspect_TC_Channel := 19;
    END_IF;
    aTC_History_degC[20, 10] := aTC_History_degC[20, 9];
    aTC_History_degC[20, 9] := aTC_History_degC[20, 8];
    aTC_History_degC[20, 8] := aTC_History_degC[20, 7];
    aTC_History_degC[20, 7] := aTC_History_degC[20, 6];
    aTC_History_degC[20, 6] := aTC_History_degC[20, 5];
    aTC_History_degC[20, 5] := aTC_History_degC[20, 4];
    aTC_History_degC[20, 4] := aTC_History_degC[20, 3];
    aTC_History_degC[20, 3] := aTC_History_degC[20, 2];
    aTC_History_degC[20, 2] := aTC_History_degC[20, 1];
    aTC_History_degC[20, 1] := aMold_TC_Raw_degC[20];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[20] := (aMold_TC_Raw_degC[20] - aTC_History_degC[20, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[20] - aMold_TC_Raw_degC[20]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[20] THEN
            aTC_InvertedWave_Detected[20] := TRUE;
            aTC_WaveStartTime_ms[20] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[20] AND ((aMold_TC_Raw_degC[20] - aTC_Baseline_Temp_degC[20]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 20 *)
        nBOEW_Suspect_TC_Channel := 20;
    END_IF;
    aTC_History_degC[21, 10] := aTC_History_degC[21, 9];
    aTC_History_degC[21, 9] := aTC_History_degC[21, 8];
    aTC_History_degC[21, 8] := aTC_History_degC[21, 7];
    aTC_History_degC[21, 7] := aTC_History_degC[21, 6];
    aTC_History_degC[21, 6] := aTC_History_degC[21, 5];
    aTC_History_degC[21, 5] := aTC_History_degC[21, 4];
    aTC_History_degC[21, 4] := aTC_History_degC[21, 3];
    aTC_History_degC[21, 3] := aTC_History_degC[21, 2];
    aTC_History_degC[21, 2] := aTC_History_degC[21, 1];
    aTC_History_degC[21, 1] := aMold_TC_Raw_degC[21];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[21] := (aMold_TC_Raw_degC[21] - aTC_History_degC[21, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[21] - aMold_TC_Raw_degC[21]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[21] THEN
            aTC_InvertedWave_Detected[21] := TRUE;
            aTC_WaveStartTime_ms[21] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[21] AND ((aMold_TC_Raw_degC[21] - aTC_Baseline_Temp_degC[21]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 21 *)
        nBOEW_Suspect_TC_Channel := 21;
    END_IF;
    aTC_History_degC[22, 10] := aTC_History_degC[22, 9];
    aTC_History_degC[22, 9] := aTC_History_degC[22, 8];
    aTC_History_degC[22, 8] := aTC_History_degC[22, 7];
    aTC_History_degC[22, 7] := aTC_History_degC[22, 6];
    aTC_History_degC[22, 6] := aTC_History_degC[22, 5];
    aTC_History_degC[22, 5] := aTC_History_degC[22, 4];
    aTC_History_degC[22, 4] := aTC_History_degC[22, 3];
    aTC_History_degC[22, 3] := aTC_History_degC[22, 2];
    aTC_History_degC[22, 2] := aTC_History_degC[22, 1];
    aTC_History_degC[22, 1] := aMold_TC_Raw_degC[22];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[22] := (aMold_TC_Raw_degC[22] - aTC_History_degC[22, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[22] - aMold_TC_Raw_degC[22]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[22] THEN
            aTC_InvertedWave_Detected[22] := TRUE;
            aTC_WaveStartTime_ms[22] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[22] AND ((aMold_TC_Raw_degC[22] - aTC_Baseline_Temp_degC[22]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 22 *)
        nBOEW_Suspect_TC_Channel := 22;
    END_IF;
    aTC_History_degC[23, 10] := aTC_History_degC[23, 9];
    aTC_History_degC[23, 9] := aTC_History_degC[23, 8];
    aTC_History_degC[23, 8] := aTC_History_degC[23, 7];
    aTC_History_degC[23, 7] := aTC_History_degC[23, 6];
    aTC_History_degC[23, 6] := aTC_History_degC[23, 5];
    aTC_History_degC[23, 5] := aTC_History_degC[23, 4];
    aTC_History_degC[23, 4] := aTC_History_degC[23, 3];
    aTC_History_degC[23, 3] := aTC_History_degC[23, 2];
    aTC_History_degC[23, 2] := aTC_History_degC[23, 1];
    aTC_History_degC[23, 1] := aMold_TC_Raw_degC[23];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[23] := (aMold_TC_Raw_degC[23] - aTC_History_degC[23, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[23] - aMold_TC_Raw_degC[23]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[23] THEN
            aTC_InvertedWave_Detected[23] := TRUE;
            aTC_WaveStartTime_ms[23] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[23] AND ((aMold_TC_Raw_degC[23] - aTC_Baseline_Temp_degC[23]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 23 *)
        nBOEW_Suspect_TC_Channel := 23;
    END_IF;
    aTC_History_degC[24, 10] := aTC_History_degC[24, 9];
    aTC_History_degC[24, 9] := aTC_History_degC[24, 8];
    aTC_History_degC[24, 8] := aTC_History_degC[24, 7];
    aTC_History_degC[24, 7] := aTC_History_degC[24, 6];
    aTC_History_degC[24, 6] := aTC_History_degC[24, 5];
    aTC_History_degC[24, 5] := aTC_History_degC[24, 4];
    aTC_History_degC[24, 4] := aTC_History_degC[24, 3];
    aTC_History_degC[24, 3] := aTC_History_degC[24, 2];
    aTC_History_degC[24, 2] := aTC_History_degC[24, 1];
    aTC_History_degC[24, 1] := aMold_TC_Raw_degC[24];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[24] := (aMold_TC_Raw_degC[24] - aTC_History_degC[24, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[24] - aMold_TC_Raw_degC[24]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[24] THEN
            aTC_InvertedWave_Detected[24] := TRUE;
            aTC_WaveStartTime_ms[24] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[24] AND ((aMold_TC_Raw_degC[24] - aTC_Baseline_Temp_degC[24]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 24 *)
        nBOEW_Suspect_TC_Channel := 24;
    END_IF;
    aTC_History_degC[25, 10] := aTC_History_degC[25, 9];
    aTC_History_degC[25, 9] := aTC_History_degC[25, 8];
    aTC_History_degC[25, 8] := aTC_History_degC[25, 7];
    aTC_History_degC[25, 7] := aTC_History_degC[25, 6];
    aTC_History_degC[25, 6] := aTC_History_degC[25, 5];
    aTC_History_degC[25, 5] := aTC_History_degC[25, 4];
    aTC_History_degC[25, 4] := aTC_History_degC[25, 3];
    aTC_History_degC[25, 3] := aTC_History_degC[25, 2];
    aTC_History_degC[25, 2] := aTC_History_degC[25, 1];
    aTC_History_degC[25, 1] := aMold_TC_Raw_degC[25];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[25] := (aMold_TC_Raw_degC[25] - aTC_History_degC[25, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[25] - aMold_TC_Raw_degC[25]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[25] THEN
            aTC_InvertedWave_Detected[25] := TRUE;
            aTC_WaveStartTime_ms[25] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[25] AND ((aMold_TC_Raw_degC[25] - aTC_Baseline_Temp_degC[25]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 25 *)
        nBOEW_Suspect_TC_Channel := 25;
    END_IF;
    aTC_History_degC[26, 10] := aTC_History_degC[26, 9];
    aTC_History_degC[26, 9] := aTC_History_degC[26, 8];
    aTC_History_degC[26, 8] := aTC_History_degC[26, 7];
    aTC_History_degC[26, 7] := aTC_History_degC[26, 6];
    aTC_History_degC[26, 6] := aTC_History_degC[26, 5];
    aTC_History_degC[26, 5] := aTC_History_degC[26, 4];
    aTC_History_degC[26, 4] := aTC_History_degC[26, 3];
    aTC_History_degC[26, 3] := aTC_History_degC[26, 2];
    aTC_History_degC[26, 2] := aTC_History_degC[26, 1];
    aTC_History_degC[26, 1] := aMold_TC_Raw_degC[26];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[26] := (aMold_TC_Raw_degC[26] - aTC_History_degC[26, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[26] - aMold_TC_Raw_degC[26]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[26] THEN
            aTC_InvertedWave_Detected[26] := TRUE;
            aTC_WaveStartTime_ms[26] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[26] AND ((aMold_TC_Raw_degC[26] - aTC_Baseline_Temp_degC[26]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 26 *)
        nBOEW_Suspect_TC_Channel := 26;
    END_IF;
    aTC_History_degC[27, 10] := aTC_History_degC[27, 9];
    aTC_History_degC[27, 9] := aTC_History_degC[27, 8];
    aTC_History_degC[27, 8] := aTC_History_degC[27, 7];
    aTC_History_degC[27, 7] := aTC_History_degC[27, 6];
    aTC_History_degC[27, 6] := aTC_History_degC[27, 5];
    aTC_History_degC[27, 5] := aTC_History_degC[27, 4];
    aTC_History_degC[27, 4] := aTC_History_degC[27, 3];
    aTC_History_degC[27, 3] := aTC_History_degC[27, 2];
    aTC_History_degC[27, 2] := aTC_History_degC[27, 1];
    aTC_History_degC[27, 1] := aMold_TC_Raw_degC[27];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[27] := (aMold_TC_Raw_degC[27] - aTC_History_degC[27, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[27] - aMold_TC_Raw_degC[27]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[27] THEN
            aTC_InvertedWave_Detected[27] := TRUE;
            aTC_WaveStartTime_ms[27] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[27] AND ((aMold_TC_Raw_degC[27] - aTC_Baseline_Temp_degC[27]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 27 *)
        nBOEW_Suspect_TC_Channel := 27;
    END_IF;
    aTC_History_degC[28, 10] := aTC_History_degC[28, 9];
    aTC_History_degC[28, 9] := aTC_History_degC[28, 8];
    aTC_History_degC[28, 8] := aTC_History_degC[28, 7];
    aTC_History_degC[28, 7] := aTC_History_degC[28, 6];
    aTC_History_degC[28, 6] := aTC_History_degC[28, 5];
    aTC_History_degC[28, 5] := aTC_History_degC[28, 4];
    aTC_History_degC[28, 4] := aTC_History_degC[28, 3];
    aTC_History_degC[28, 3] := aTC_History_degC[28, 2];
    aTC_History_degC[28, 2] := aTC_History_degC[28, 1];
    aTC_History_degC[28, 1] := aMold_TC_Raw_degC[28];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[28] := (aMold_TC_Raw_degC[28] - aTC_History_degC[28, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[28] - aMold_TC_Raw_degC[28]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[28] THEN
            aTC_InvertedWave_Detected[28] := TRUE;
            aTC_WaveStartTime_ms[28] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[28] AND ((aMold_TC_Raw_degC[28] - aTC_Baseline_Temp_degC[28]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 28 *)
        nBOEW_Suspect_TC_Channel := 28;
    END_IF;
    aTC_History_degC[29, 10] := aTC_History_degC[29, 9];
    aTC_History_degC[29, 9] := aTC_History_degC[29, 8];
    aTC_History_degC[29, 8] := aTC_History_degC[29, 7];
    aTC_History_degC[29, 7] := aTC_History_degC[29, 6];
    aTC_History_degC[29, 6] := aTC_History_degC[29, 5];
    aTC_History_degC[29, 5] := aTC_History_degC[29, 4];
    aTC_History_degC[29, 4] := aTC_History_degC[29, 3];
    aTC_History_degC[29, 3] := aTC_History_degC[29, 2];
    aTC_History_degC[29, 2] := aTC_History_degC[29, 1];
    aTC_History_degC[29, 1] := aMold_TC_Raw_degC[29];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[29] := (aMold_TC_Raw_degC[29] - aTC_History_degC[29, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[29] - aMold_TC_Raw_degC[29]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[29] THEN
            aTC_InvertedWave_Detected[29] := TRUE;
            aTC_WaveStartTime_ms[29] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[29] AND ((aMold_TC_Raw_degC[29] - aTC_Baseline_Temp_degC[29]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 29 *)
        nBOEW_Suspect_TC_Channel := 29;
    END_IF;
    aTC_History_degC[30, 10] := aTC_History_degC[30, 9];
    aTC_History_degC[30, 9] := aTC_History_degC[30, 8];
    aTC_History_degC[30, 8] := aTC_History_degC[30, 7];
    aTC_History_degC[30, 7] := aTC_History_degC[30, 6];
    aTC_History_degC[30, 6] := aTC_History_degC[30, 5];
    aTC_History_degC[30, 5] := aTC_History_degC[30, 4];
    aTC_History_degC[30, 4] := aTC_History_degC[30, 3];
    aTC_History_degC[30, 3] := aTC_History_degC[30, 2];
    aTC_History_degC[30, 2] := aTC_History_degC[30, 1];
    aTC_History_degC[30, 1] := aMold_TC_Raw_degC[30];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[30] := (aMold_TC_Raw_degC[30] - aTC_History_degC[30, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[30] - aMold_TC_Raw_degC[30]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[30] THEN
            aTC_InvertedWave_Detected[30] := TRUE;
            aTC_WaveStartTime_ms[30] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[30] AND ((aMold_TC_Raw_degC[30] - aTC_Baseline_Temp_degC[30]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 30 *)
        nBOEW_Suspect_TC_Channel := 30;
    END_IF;
    aTC_History_degC[31, 10] := aTC_History_degC[31, 9];
    aTC_History_degC[31, 9] := aTC_History_degC[31, 8];
    aTC_History_degC[31, 8] := aTC_History_degC[31, 7];
    aTC_History_degC[31, 7] := aTC_History_degC[31, 6];
    aTC_History_degC[31, 6] := aTC_History_degC[31, 5];
    aTC_History_degC[31, 5] := aTC_History_degC[31, 4];
    aTC_History_degC[31, 4] := aTC_History_degC[31, 3];
    aTC_History_degC[31, 3] := aTC_History_degC[31, 2];
    aTC_History_degC[31, 2] := aTC_History_degC[31, 1];
    aTC_History_degC[31, 1] := aMold_TC_Raw_degC[31];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[31] := (aMold_TC_Raw_degC[31] - aTC_History_degC[31, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[31] - aMold_TC_Raw_degC[31]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[31] THEN
            aTC_InvertedWave_Detected[31] := TRUE;
            aTC_WaveStartTime_ms[31] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[31] AND ((aMold_TC_Raw_degC[31] - aTC_Baseline_Temp_degC[31]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 31 *)
        nBOEW_Suspect_TC_Channel := 31;
    END_IF;
    aTC_History_degC[32, 10] := aTC_History_degC[32, 9];
    aTC_History_degC[32, 9] := aTC_History_degC[32, 8];
    aTC_History_degC[32, 8] := aTC_History_degC[32, 7];
    aTC_History_degC[32, 7] := aTC_History_degC[32, 6];
    aTC_History_degC[32, 6] := aTC_History_degC[32, 5];
    aTC_History_degC[32, 5] := aTC_History_degC[32, 4];
    aTC_History_degC[32, 4] := aTC_History_degC[32, 3];
    aTC_History_degC[32, 3] := aTC_History_degC[32, 2];
    aTC_History_degC[32, 2] := aTC_History_degC[32, 1];
    aTC_History_degC[32, 1] := aMold_TC_Raw_degC[32];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[32] := (aMold_TC_Raw_degC[32] - aTC_History_degC[32, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[32] - aMold_TC_Raw_degC[32]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[32] THEN
            aTC_InvertedWave_Detected[32] := TRUE;
            aTC_WaveStartTime_ms[32] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[32] AND ((aMold_TC_Raw_degC[32] - aTC_Baseline_Temp_degC[32]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 32 *)
        nBOEW_Suspect_TC_Channel := 32;
    END_IF;
    aTC_History_degC[33, 10] := aTC_History_degC[33, 9];
    aTC_History_degC[33, 9] := aTC_History_degC[33, 8];
    aTC_History_degC[33, 8] := aTC_History_degC[33, 7];
    aTC_History_degC[33, 7] := aTC_History_degC[33, 6];
    aTC_History_degC[33, 6] := aTC_History_degC[33, 5];
    aTC_History_degC[33, 5] := aTC_History_degC[33, 4];
    aTC_History_degC[33, 4] := aTC_History_degC[33, 3];
    aTC_History_degC[33, 3] := aTC_History_degC[33, 2];
    aTC_History_degC[33, 2] := aTC_History_degC[33, 1];
    aTC_History_degC[33, 1] := aMold_TC_Raw_degC[33];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[33] := (aMold_TC_Raw_degC[33] - aTC_History_degC[33, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[33] - aMold_TC_Raw_degC[33]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[33] THEN
            aTC_InvertedWave_Detected[33] := TRUE;
            aTC_WaveStartTime_ms[33] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[33] AND ((aMold_TC_Raw_degC[33] - aTC_Baseline_Temp_degC[33]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 33 *)
        nBOEW_Suspect_TC_Channel := 33;
    END_IF;
    aTC_History_degC[34, 10] := aTC_History_degC[34, 9];
    aTC_History_degC[34, 9] := aTC_History_degC[34, 8];
    aTC_History_degC[34, 8] := aTC_History_degC[34, 7];
    aTC_History_degC[34, 7] := aTC_History_degC[34, 6];
    aTC_History_degC[34, 6] := aTC_History_degC[34, 5];
    aTC_History_degC[34, 5] := aTC_History_degC[34, 4];
    aTC_History_degC[34, 4] := aTC_History_degC[34, 3];
    aTC_History_degC[34, 3] := aTC_History_degC[34, 2];
    aTC_History_degC[34, 2] := aTC_History_degC[34, 1];
    aTC_History_degC[34, 1] := aMold_TC_Raw_degC[34];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[34] := (aMold_TC_Raw_degC[34] - aTC_History_degC[34, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[34] - aMold_TC_Raw_degC[34]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[34] THEN
            aTC_InvertedWave_Detected[34] := TRUE;
            aTC_WaveStartTime_ms[34] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[34] AND ((aMold_TC_Raw_degC[34] - aTC_Baseline_Temp_degC[34]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 34 *)
        nBOEW_Suspect_TC_Channel := 34;
    END_IF;
    aTC_History_degC[35, 10] := aTC_History_degC[35, 9];
    aTC_History_degC[35, 9] := aTC_History_degC[35, 8];
    aTC_History_degC[35, 8] := aTC_History_degC[35, 7];
    aTC_History_degC[35, 7] := aTC_History_degC[35, 6];
    aTC_History_degC[35, 6] := aTC_History_degC[35, 5];
    aTC_History_degC[35, 5] := aTC_History_degC[35, 4];
    aTC_History_degC[35, 4] := aTC_History_degC[35, 3];
    aTC_History_degC[35, 3] := aTC_History_degC[35, 2];
    aTC_History_degC[35, 2] := aTC_History_degC[35, 1];
    aTC_History_degC[35, 1] := aMold_TC_Raw_degC[35];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[35] := (aMold_TC_Raw_degC[35] - aTC_History_degC[35, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[35] - aMold_TC_Raw_degC[35]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[35] THEN
            aTC_InvertedWave_Detected[35] := TRUE;
            aTC_WaveStartTime_ms[35] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[35] AND ((aMold_TC_Raw_degC[35] - aTC_Baseline_Temp_degC[35]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 35 *)
        nBOEW_Suspect_TC_Channel := 35;
    END_IF;
    aTC_History_degC[36, 10] := aTC_History_degC[36, 9];
    aTC_History_degC[36, 9] := aTC_History_degC[36, 8];
    aTC_History_degC[36, 8] := aTC_History_degC[36, 7];
    aTC_History_degC[36, 7] := aTC_History_degC[36, 6];
    aTC_History_degC[36, 6] := aTC_History_degC[36, 5];
    aTC_History_degC[36, 5] := aTC_History_degC[36, 4];
    aTC_History_degC[36, 4] := aTC_History_degC[36, 3];
    aTC_History_degC[36, 3] := aTC_History_degC[36, 2];
    aTC_History_degC[36, 2] := aTC_History_degC[36, 1];
    aTC_History_degC[36, 1] := aMold_TC_Raw_degC[36];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[36] := (aMold_TC_Raw_degC[36] - aTC_History_degC[36, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[36] - aMold_TC_Raw_degC[36]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[36] THEN
            aTC_InvertedWave_Detected[36] := TRUE;
            aTC_WaveStartTime_ms[36] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[36] AND ((aMold_TC_Raw_degC[36] - aTC_Baseline_Temp_degC[36]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 36 *)
        nBOEW_Suspect_TC_Channel := 36;
    END_IF;
    aTC_History_degC[37, 10] := aTC_History_degC[37, 9];
    aTC_History_degC[37, 9] := aTC_History_degC[37, 8];
    aTC_History_degC[37, 8] := aTC_History_degC[37, 7];
    aTC_History_degC[37, 7] := aTC_History_degC[37, 6];
    aTC_History_degC[37, 6] := aTC_History_degC[37, 5];
    aTC_History_degC[37, 5] := aTC_History_degC[37, 4];
    aTC_History_degC[37, 4] := aTC_History_degC[37, 3];
    aTC_History_degC[37, 3] := aTC_History_degC[37, 2];
    aTC_History_degC[37, 2] := aTC_History_degC[37, 1];
    aTC_History_degC[37, 1] := aMold_TC_Raw_degC[37];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[37] := (aMold_TC_Raw_degC[37] - aTC_History_degC[37, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[37] - aMold_TC_Raw_degC[37]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[37] THEN
            aTC_InvertedWave_Detected[37] := TRUE;
            aTC_WaveStartTime_ms[37] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[37] AND ((aMold_TC_Raw_degC[37] - aTC_Baseline_Temp_degC[37]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 37 *)
        nBOEW_Suspect_TC_Channel := 37;
    END_IF;
    aTC_History_degC[38, 10] := aTC_History_degC[38, 9];
    aTC_History_degC[38, 9] := aTC_History_degC[38, 8];
    aTC_History_degC[38, 8] := aTC_History_degC[38, 7];
    aTC_History_degC[38, 7] := aTC_History_degC[38, 6];
    aTC_History_degC[38, 6] := aTC_History_degC[38, 5];
    aTC_History_degC[38, 5] := aTC_History_degC[38, 4];
    aTC_History_degC[38, 4] := aTC_History_degC[38, 3];
    aTC_History_degC[38, 3] := aTC_History_degC[38, 2];
    aTC_History_degC[38, 2] := aTC_History_degC[38, 1];
    aTC_History_degC[38, 1] := aMold_TC_Raw_degC[38];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[38] := (aMold_TC_Raw_degC[38] - aTC_History_degC[38, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[38] - aMold_TC_Raw_degC[38]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[38] THEN
            aTC_InvertedWave_Detected[38] := TRUE;
            aTC_WaveStartTime_ms[38] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[38] AND ((aMold_TC_Raw_degC[38] - aTC_Baseline_Temp_degC[38]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 38 *)
        nBOEW_Suspect_TC_Channel := 38;
    END_IF;
    aTC_History_degC[39, 10] := aTC_History_degC[39, 9];
    aTC_History_degC[39, 9] := aTC_History_degC[39, 8];
    aTC_History_degC[39, 8] := aTC_History_degC[39, 7];
    aTC_History_degC[39, 7] := aTC_History_degC[39, 6];
    aTC_History_degC[39, 6] := aTC_History_degC[39, 5];
    aTC_History_degC[39, 5] := aTC_History_degC[39, 4];
    aTC_History_degC[39, 4] := aTC_History_degC[39, 3];
    aTC_History_degC[39, 3] := aTC_History_degC[39, 2];
    aTC_History_degC[39, 2] := aTC_History_degC[39, 1];
    aTC_History_degC[39, 1] := aMold_TC_Raw_degC[39];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[39] := (aMold_TC_Raw_degC[39] - aTC_History_degC[39, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[39] - aMold_TC_Raw_degC[39]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[39] THEN
            aTC_InvertedWave_Detected[39] := TRUE;
            aTC_WaveStartTime_ms[39] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[39] AND ((aMold_TC_Raw_degC[39] - aTC_Baseline_Temp_degC[39]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 39 *)
        nBOEW_Suspect_TC_Channel := 39;
    END_IF;
    aTC_History_degC[40, 10] := aTC_History_degC[40, 9];
    aTC_History_degC[40, 9] := aTC_History_degC[40, 8];
    aTC_History_degC[40, 8] := aTC_History_degC[40, 7];
    aTC_History_degC[40, 7] := aTC_History_degC[40, 6];
    aTC_History_degC[40, 6] := aTC_History_degC[40, 5];
    aTC_History_degC[40, 5] := aTC_History_degC[40, 4];
    aTC_History_degC[40, 4] := aTC_History_degC[40, 3];
    aTC_History_degC[40, 3] := aTC_History_degC[40, 2];
    aTC_History_degC[40, 2] := aTC_History_degC[40, 1];
    aTC_History_degC[40, 1] := aMold_TC_Raw_degC[40];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[40] := (aMold_TC_Raw_degC[40] - aTC_History_degC[40, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[40] - aMold_TC_Raw_degC[40]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[40] THEN
            aTC_InvertedWave_Detected[40] := TRUE;
            aTC_WaveStartTime_ms[40] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[40] AND ((aMold_TC_Raw_degC[40] - aTC_Baseline_Temp_degC[40]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 40 *)
        nBOEW_Suspect_TC_Channel := 40;
    END_IF;
    aTC_History_degC[41, 10] := aTC_History_degC[41, 9];
    aTC_History_degC[41, 9] := aTC_History_degC[41, 8];
    aTC_History_degC[41, 8] := aTC_History_degC[41, 7];
    aTC_History_degC[41, 7] := aTC_History_degC[41, 6];
    aTC_History_degC[41, 6] := aTC_History_degC[41, 5];
    aTC_History_degC[41, 5] := aTC_History_degC[41, 4];
    aTC_History_degC[41, 4] := aTC_History_degC[41, 3];
    aTC_History_degC[41, 3] := aTC_History_degC[41, 2];
    aTC_History_degC[41, 2] := aTC_History_degC[41, 1];
    aTC_History_degC[41, 1] := aMold_TC_Raw_degC[41];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[41] := (aMold_TC_Raw_degC[41] - aTC_History_degC[41, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[41] - aMold_TC_Raw_degC[41]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[41] THEN
            aTC_InvertedWave_Detected[41] := TRUE;
            aTC_WaveStartTime_ms[41] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[41] AND ((aMold_TC_Raw_degC[41] - aTC_Baseline_Temp_degC[41]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 41 *)
        nBOEW_Suspect_TC_Channel := 41;
    END_IF;
    aTC_History_degC[42, 10] := aTC_History_degC[42, 9];
    aTC_History_degC[42, 9] := aTC_History_degC[42, 8];
    aTC_History_degC[42, 8] := aTC_History_degC[42, 7];
    aTC_History_degC[42, 7] := aTC_History_degC[42, 6];
    aTC_History_degC[42, 6] := aTC_History_degC[42, 5];
    aTC_History_degC[42, 5] := aTC_History_degC[42, 4];
    aTC_History_degC[42, 4] := aTC_History_degC[42, 3];
    aTC_History_degC[42, 3] := aTC_History_degC[42, 2];
    aTC_History_degC[42, 2] := aTC_History_degC[42, 1];
    aTC_History_degC[42, 1] := aMold_TC_Raw_degC[42];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[42] := (aMold_TC_Raw_degC[42] - aTC_History_degC[42, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[42] - aMold_TC_Raw_degC[42]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[42] THEN
            aTC_InvertedWave_Detected[42] := TRUE;
            aTC_WaveStartTime_ms[42] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[42] AND ((aMold_TC_Raw_degC[42] - aTC_Baseline_Temp_degC[42]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 42 *)
        nBOEW_Suspect_TC_Channel := 42;
    END_IF;
    aTC_History_degC[43, 10] := aTC_History_degC[43, 9];
    aTC_History_degC[43, 9] := aTC_History_degC[43, 8];
    aTC_History_degC[43, 8] := aTC_History_degC[43, 7];
    aTC_History_degC[43, 7] := aTC_History_degC[43, 6];
    aTC_History_degC[43, 6] := aTC_History_degC[43, 5];
    aTC_History_degC[43, 5] := aTC_History_degC[43, 4];
    aTC_History_degC[43, 4] := aTC_History_degC[43, 3];
    aTC_History_degC[43, 3] := aTC_History_degC[43, 2];
    aTC_History_degC[43, 2] := aTC_History_degC[43, 1];
    aTC_History_degC[43, 1] := aMold_TC_Raw_degC[43];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[43] := (aMold_TC_Raw_degC[43] - aTC_History_degC[43, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[43] - aMold_TC_Raw_degC[43]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[43] THEN
            aTC_InvertedWave_Detected[43] := TRUE;
            aTC_WaveStartTime_ms[43] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[43] AND ((aMold_TC_Raw_degC[43] - aTC_Baseline_Temp_degC[43]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 43 *)
        nBOEW_Suspect_TC_Channel := 43;
    END_IF;
    aTC_History_degC[44, 10] := aTC_History_degC[44, 9];
    aTC_History_degC[44, 9] := aTC_History_degC[44, 8];
    aTC_History_degC[44, 8] := aTC_History_degC[44, 7];
    aTC_History_degC[44, 7] := aTC_History_degC[44, 6];
    aTC_History_degC[44, 6] := aTC_History_degC[44, 5];
    aTC_History_degC[44, 5] := aTC_History_degC[44, 4];
    aTC_History_degC[44, 4] := aTC_History_degC[44, 3];
    aTC_History_degC[44, 3] := aTC_History_degC[44, 2];
    aTC_History_degC[44, 2] := aTC_History_degC[44, 1];
    aTC_History_degC[44, 1] := aMold_TC_Raw_degC[44];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[44] := (aMold_TC_Raw_degC[44] - aTC_History_degC[44, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[44] - aMold_TC_Raw_degC[44]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[44] THEN
            aTC_InvertedWave_Detected[44] := TRUE;
            aTC_WaveStartTime_ms[44] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[44] AND ((aMold_TC_Raw_degC[44] - aTC_Baseline_Temp_degC[44]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 44 *)
        nBOEW_Suspect_TC_Channel := 44;
    END_IF;
    aTC_History_degC[45, 10] := aTC_History_degC[45, 9];
    aTC_History_degC[45, 9] := aTC_History_degC[45, 8];
    aTC_History_degC[45, 8] := aTC_History_degC[45, 7];
    aTC_History_degC[45, 7] := aTC_History_degC[45, 6];
    aTC_History_degC[45, 6] := aTC_History_degC[45, 5];
    aTC_History_degC[45, 5] := aTC_History_degC[45, 4];
    aTC_History_degC[45, 4] := aTC_History_degC[45, 3];
    aTC_History_degC[45, 3] := aTC_History_degC[45, 2];
    aTC_History_degC[45, 2] := aTC_History_degC[45, 1];
    aTC_History_degC[45, 1] := aMold_TC_Raw_degC[45];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[45] := (aMold_TC_Raw_degC[45] - aTC_History_degC[45, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[45] - aMold_TC_Raw_degC[45]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[45] THEN
            aTC_InvertedWave_Detected[45] := TRUE;
            aTC_WaveStartTime_ms[45] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[45] AND ((aMold_TC_Raw_degC[45] - aTC_Baseline_Temp_degC[45]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 45 *)
        nBOEW_Suspect_TC_Channel := 45;
    END_IF;
    aTC_History_degC[46, 10] := aTC_History_degC[46, 9];
    aTC_History_degC[46, 9] := aTC_History_degC[46, 8];
    aTC_History_degC[46, 8] := aTC_History_degC[46, 7];
    aTC_History_degC[46, 7] := aTC_History_degC[46, 6];
    aTC_History_degC[46, 6] := aTC_History_degC[46, 5];
    aTC_History_degC[46, 5] := aTC_History_degC[46, 4];
    aTC_History_degC[46, 4] := aTC_History_degC[46, 3];
    aTC_History_degC[46, 3] := aTC_History_degC[46, 2];
    aTC_History_degC[46, 2] := aTC_History_degC[46, 1];
    aTC_History_degC[46, 1] := aMold_TC_Raw_degC[46];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[46] := (aMold_TC_Raw_degC[46] - aTC_History_degC[46, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[46] - aMold_TC_Raw_degC[46]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[46] THEN
            aTC_InvertedWave_Detected[46] := TRUE;
            aTC_WaveStartTime_ms[46] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[46] AND ((aMold_TC_Raw_degC[46] - aTC_Baseline_Temp_degC[46]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 46 *)
        nBOEW_Suspect_TC_Channel := 46;
    END_IF;
    aTC_History_degC[47, 10] := aTC_History_degC[47, 9];
    aTC_History_degC[47, 9] := aTC_History_degC[47, 8];
    aTC_History_degC[47, 8] := aTC_History_degC[47, 7];
    aTC_History_degC[47, 7] := aTC_History_degC[47, 6];
    aTC_History_degC[47, 6] := aTC_History_degC[47, 5];
    aTC_History_degC[47, 5] := aTC_History_degC[47, 4];
    aTC_History_degC[47, 4] := aTC_History_degC[47, 3];
    aTC_History_degC[47, 3] := aTC_History_degC[47, 2];
    aTC_History_degC[47, 2] := aTC_History_degC[47, 1];
    aTC_History_degC[47, 1] := aMold_TC_Raw_degC[47];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[47] := (aMold_TC_Raw_degC[47] - aTC_History_degC[47, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[47] - aMold_TC_Raw_degC[47]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[47] THEN
            aTC_InvertedWave_Detected[47] := TRUE;
            aTC_WaveStartTime_ms[47] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[47] AND ((aMold_TC_Raw_degC[47] - aTC_Baseline_Temp_degC[47]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 47 *)
        nBOEW_Suspect_TC_Channel := 47;
    END_IF;
    aTC_History_degC[48, 10] := aTC_History_degC[48, 9];
    aTC_History_degC[48, 9] := aTC_History_degC[48, 8];
    aTC_History_degC[48, 8] := aTC_History_degC[48, 7];
    aTC_History_degC[48, 7] := aTC_History_degC[48, 6];
    aTC_History_degC[48, 6] := aTC_History_degC[48, 5];
    aTC_History_degC[48, 5] := aTC_History_degC[48, 4];
    aTC_History_degC[48, 4] := aTC_History_degC[48, 3];
    aTC_History_degC[48, 3] := aTC_History_degC[48, 2];
    aTC_History_degC[48, 2] := aTC_History_degC[48, 1];
    aTC_History_degC[48, 1] := aMold_TC_Raw_degC[48];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[48] := (aMold_TC_Raw_degC[48] - aTC_History_degC[48, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[48] - aMold_TC_Raw_degC[48]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[48] THEN
            aTC_InvertedWave_Detected[48] := TRUE;
            aTC_WaveStartTime_ms[48] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[48] AND ((aMold_TC_Raw_degC[48] - aTC_Baseline_Temp_degC[48]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 48 *)
        nBOEW_Suspect_TC_Channel := 48;
    END_IF;
    aTC_History_degC[49, 10] := aTC_History_degC[49, 9];
    aTC_History_degC[49, 9] := aTC_History_degC[49, 8];
    aTC_History_degC[49, 8] := aTC_History_degC[49, 7];
    aTC_History_degC[49, 7] := aTC_History_degC[49, 6];
    aTC_History_degC[49, 6] := aTC_History_degC[49, 5];
    aTC_History_degC[49, 5] := aTC_History_degC[49, 4];
    aTC_History_degC[49, 4] := aTC_History_degC[49, 3];
    aTC_History_degC[49, 3] := aTC_History_degC[49, 2];
    aTC_History_degC[49, 2] := aTC_History_degC[49, 1];
    aTC_History_degC[49, 1] := aMold_TC_Raw_degC[49];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[49] := (aMold_TC_Raw_degC[49] - aTC_History_degC[49, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[49] - aMold_TC_Raw_degC[49]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[49] THEN
            aTC_InvertedWave_Detected[49] := TRUE;
            aTC_WaveStartTime_ms[49] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[49] AND ((aMold_TC_Raw_degC[49] - aTC_Baseline_Temp_degC[49]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 49 *)
        nBOEW_Suspect_TC_Channel := 49;
    END_IF;
    aTC_History_degC[50, 10] := aTC_History_degC[50, 9];
    aTC_History_degC[50, 9] := aTC_History_degC[50, 8];
    aTC_History_degC[50, 8] := aTC_History_degC[50, 7];
    aTC_History_degC[50, 7] := aTC_History_degC[50, 6];
    aTC_History_degC[50, 6] := aTC_History_degC[50, 5];
    aTC_History_degC[50, 5] := aTC_History_degC[50, 4];
    aTC_History_degC[50, 4] := aTC_History_degC[50, 3];
    aTC_History_degC[50, 3] := aTC_History_degC[50, 2];
    aTC_History_degC[50, 2] := aTC_History_degC[50, 1];
    aTC_History_degC[50, 1] := aMold_TC_Raw_degC[50];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[50] := (aMold_TC_Raw_degC[50] - aTC_History_degC[50, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[50] - aMold_TC_Raw_degC[50]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[50] THEN
            aTC_InvertedWave_Detected[50] := TRUE;
            aTC_WaveStartTime_ms[50] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[50] AND ((aMold_TC_Raw_degC[50] - aTC_Baseline_Temp_degC[50]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 50 *)
        nBOEW_Suspect_TC_Channel := 50;
    END_IF;
    aTC_History_degC[51, 10] := aTC_History_degC[51, 9];
    aTC_History_degC[51, 9] := aTC_History_degC[51, 8];
    aTC_History_degC[51, 8] := aTC_History_degC[51, 7];
    aTC_History_degC[51, 7] := aTC_History_degC[51, 6];
    aTC_History_degC[51, 6] := aTC_History_degC[51, 5];
    aTC_History_degC[51, 5] := aTC_History_degC[51, 4];
    aTC_History_degC[51, 4] := aTC_History_degC[51, 3];
    aTC_History_degC[51, 3] := aTC_History_degC[51, 2];
    aTC_History_degC[51, 2] := aTC_History_degC[51, 1];
    aTC_History_degC[51, 1] := aMold_TC_Raw_degC[51];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[51] := (aMold_TC_Raw_degC[51] - aTC_History_degC[51, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[51] - aMold_TC_Raw_degC[51]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[51] THEN
            aTC_InvertedWave_Detected[51] := TRUE;
            aTC_WaveStartTime_ms[51] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[51] AND ((aMold_TC_Raw_degC[51] - aTC_Baseline_Temp_degC[51]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 51 *)
        nBOEW_Suspect_TC_Channel := 51;
    END_IF;
    aTC_History_degC[52, 10] := aTC_History_degC[52, 9];
    aTC_History_degC[52, 9] := aTC_History_degC[52, 8];
    aTC_History_degC[52, 8] := aTC_History_degC[52, 7];
    aTC_History_degC[52, 7] := aTC_History_degC[52, 6];
    aTC_History_degC[52, 6] := aTC_History_degC[52, 5];
    aTC_History_degC[52, 5] := aTC_History_degC[52, 4];
    aTC_History_degC[52, 4] := aTC_History_degC[52, 3];
    aTC_History_degC[52, 3] := aTC_History_degC[52, 2];
    aTC_History_degC[52, 2] := aTC_History_degC[52, 1];
    aTC_History_degC[52, 1] := aMold_TC_Raw_degC[52];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[52] := (aMold_TC_Raw_degC[52] - aTC_History_degC[52, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[52] - aMold_TC_Raw_degC[52]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[52] THEN
            aTC_InvertedWave_Detected[52] := TRUE;
            aTC_WaveStartTime_ms[52] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[52] AND ((aMold_TC_Raw_degC[52] - aTC_Baseline_Temp_degC[52]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 52 *)
        nBOEW_Suspect_TC_Channel := 52;
    END_IF;
    aTC_History_degC[53, 10] := aTC_History_degC[53, 9];
    aTC_History_degC[53, 9] := aTC_History_degC[53, 8];
    aTC_History_degC[53, 8] := aTC_History_degC[53, 7];
    aTC_History_degC[53, 7] := aTC_History_degC[53, 6];
    aTC_History_degC[53, 6] := aTC_History_degC[53, 5];
    aTC_History_degC[53, 5] := aTC_History_degC[53, 4];
    aTC_History_degC[53, 4] := aTC_History_degC[53, 3];
    aTC_History_degC[53, 3] := aTC_History_degC[53, 2];
    aTC_History_degC[53, 2] := aTC_History_degC[53, 1];
    aTC_History_degC[53, 1] := aMold_TC_Raw_degC[53];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[53] := (aMold_TC_Raw_degC[53] - aTC_History_degC[53, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[53] - aMold_TC_Raw_degC[53]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[53] THEN
            aTC_InvertedWave_Detected[53] := TRUE;
            aTC_WaveStartTime_ms[53] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[53] AND ((aMold_TC_Raw_degC[53] - aTC_Baseline_Temp_degC[53]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 53 *)
        nBOEW_Suspect_TC_Channel := 53;
    END_IF;
    aTC_History_degC[54, 10] := aTC_History_degC[54, 9];
    aTC_History_degC[54, 9] := aTC_History_degC[54, 8];
    aTC_History_degC[54, 8] := aTC_History_degC[54, 7];
    aTC_History_degC[54, 7] := aTC_History_degC[54, 6];
    aTC_History_degC[54, 6] := aTC_History_degC[54, 5];
    aTC_History_degC[54, 5] := aTC_History_degC[54, 4];
    aTC_History_degC[54, 4] := aTC_History_degC[54, 3];
    aTC_History_degC[54, 3] := aTC_History_degC[54, 2];
    aTC_History_degC[54, 2] := aTC_History_degC[54, 1];
    aTC_History_degC[54, 1] := aMold_TC_Raw_degC[54];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[54] := (aMold_TC_Raw_degC[54] - aTC_History_degC[54, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[54] - aMold_TC_Raw_degC[54]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[54] THEN
            aTC_InvertedWave_Detected[54] := TRUE;
            aTC_WaveStartTime_ms[54] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[54] AND ((aMold_TC_Raw_degC[54] - aTC_Baseline_Temp_degC[54]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 54 *)
        nBOEW_Suspect_TC_Channel := 54;
    END_IF;
    aTC_History_degC[55, 10] := aTC_History_degC[55, 9];
    aTC_History_degC[55, 9] := aTC_History_degC[55, 8];
    aTC_History_degC[55, 8] := aTC_History_degC[55, 7];
    aTC_History_degC[55, 7] := aTC_History_degC[55, 6];
    aTC_History_degC[55, 6] := aTC_History_degC[55, 5];
    aTC_History_degC[55, 5] := aTC_History_degC[55, 4];
    aTC_History_degC[55, 4] := aTC_History_degC[55, 3];
    aTC_History_degC[55, 3] := aTC_History_degC[55, 2];
    aTC_History_degC[55, 2] := aTC_History_degC[55, 1];
    aTC_History_degC[55, 1] := aMold_TC_Raw_degC[55];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[55] := (aMold_TC_Raw_degC[55] - aTC_History_degC[55, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[55] - aMold_TC_Raw_degC[55]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[55] THEN
            aTC_InvertedWave_Detected[55] := TRUE;
            aTC_WaveStartTime_ms[55] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[55] AND ((aMold_TC_Raw_degC[55] - aTC_Baseline_Temp_degC[55]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 55 *)
        nBOEW_Suspect_TC_Channel := 55;
    END_IF;
    aTC_History_degC[56, 10] := aTC_History_degC[56, 9];
    aTC_History_degC[56, 9] := aTC_History_degC[56, 8];
    aTC_History_degC[56, 8] := aTC_History_degC[56, 7];
    aTC_History_degC[56, 7] := aTC_History_degC[56, 6];
    aTC_History_degC[56, 6] := aTC_History_degC[56, 5];
    aTC_History_degC[56, 5] := aTC_History_degC[56, 4];
    aTC_History_degC[56, 4] := aTC_History_degC[56, 3];
    aTC_History_degC[56, 3] := aTC_History_degC[56, 2];
    aTC_History_degC[56, 2] := aTC_History_degC[56, 1];
    aTC_History_degC[56, 1] := aMold_TC_Raw_degC[56];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[56] := (aMold_TC_Raw_degC[56] - aTC_History_degC[56, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[56] - aMold_TC_Raw_degC[56]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[56] THEN
            aTC_InvertedWave_Detected[56] := TRUE;
            aTC_WaveStartTime_ms[56] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[56] AND ((aMold_TC_Raw_degC[56] - aTC_Baseline_Temp_degC[56]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 56 *)
        nBOEW_Suspect_TC_Channel := 56;
    END_IF;
    aTC_History_degC[57, 10] := aTC_History_degC[57, 9];
    aTC_History_degC[57, 9] := aTC_History_degC[57, 8];
    aTC_History_degC[57, 8] := aTC_History_degC[57, 7];
    aTC_History_degC[57, 7] := aTC_History_degC[57, 6];
    aTC_History_degC[57, 6] := aTC_History_degC[57, 5];
    aTC_History_degC[57, 5] := aTC_History_degC[57, 4];
    aTC_History_degC[57, 4] := aTC_History_degC[57, 3];
    aTC_History_degC[57, 3] := aTC_History_degC[57, 2];
    aTC_History_degC[57, 2] := aTC_History_degC[57, 1];
    aTC_History_degC[57, 1] := aMold_TC_Raw_degC[57];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[57] := (aMold_TC_Raw_degC[57] - aTC_History_degC[57, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[57] - aMold_TC_Raw_degC[57]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[57] THEN
            aTC_InvertedWave_Detected[57] := TRUE;
            aTC_WaveStartTime_ms[57] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[57] AND ((aMold_TC_Raw_degC[57] - aTC_Baseline_Temp_degC[57]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 57 *)
        nBOEW_Suspect_TC_Channel := 57;
    END_IF;
    aTC_History_degC[58, 10] := aTC_History_degC[58, 9];
    aTC_History_degC[58, 9] := aTC_History_degC[58, 8];
    aTC_History_degC[58, 8] := aTC_History_degC[58, 7];
    aTC_History_degC[58, 7] := aTC_History_degC[58, 6];
    aTC_History_degC[58, 6] := aTC_History_degC[58, 5];
    aTC_History_degC[58, 5] := aTC_History_degC[58, 4];
    aTC_History_degC[58, 4] := aTC_History_degC[58, 3];
    aTC_History_degC[58, 3] := aTC_History_degC[58, 2];
    aTC_History_degC[58, 2] := aTC_History_degC[58, 1];
    aTC_History_degC[58, 1] := aMold_TC_Raw_degC[58];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[58] := (aMold_TC_Raw_degC[58] - aTC_History_degC[58, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[58] - aMold_TC_Raw_degC[58]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[58] THEN
            aTC_InvertedWave_Detected[58] := TRUE;
            aTC_WaveStartTime_ms[58] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[58] AND ((aMold_TC_Raw_degC[58] - aTC_Baseline_Temp_degC[58]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 58 *)
        nBOEW_Suspect_TC_Channel := 58;
    END_IF;
    aTC_History_degC[59, 10] := aTC_History_degC[59, 9];
    aTC_History_degC[59, 9] := aTC_History_degC[59, 8];
    aTC_History_degC[59, 8] := aTC_History_degC[59, 7];
    aTC_History_degC[59, 7] := aTC_History_degC[59, 6];
    aTC_History_degC[59, 6] := aTC_History_degC[59, 5];
    aTC_History_degC[59, 5] := aTC_History_degC[59, 4];
    aTC_History_degC[59, 4] := aTC_History_degC[59, 3];
    aTC_History_degC[59, 3] := aTC_History_degC[59, 2];
    aTC_History_degC[59, 2] := aTC_History_degC[59, 1];
    aTC_History_degC[59, 1] := aMold_TC_Raw_degC[59];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[59] := (aMold_TC_Raw_degC[59] - aTC_History_degC[59, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[59] - aMold_TC_Raw_degC[59]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[59] THEN
            aTC_InvertedWave_Detected[59] := TRUE;
            aTC_WaveStartTime_ms[59] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[59] AND ((aMold_TC_Raw_degC[59] - aTC_Baseline_Temp_degC[59]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 59 *)
        nBOEW_Suspect_TC_Channel := 59;
    END_IF;
    aTC_History_degC[60, 10] := aTC_History_degC[60, 9];
    aTC_History_degC[60, 9] := aTC_History_degC[60, 8];
    aTC_History_degC[60, 8] := aTC_History_degC[60, 7];
    aTC_History_degC[60, 7] := aTC_History_degC[60, 6];
    aTC_History_degC[60, 6] := aTC_History_degC[60, 5];
    aTC_History_degC[60, 5] := aTC_History_degC[60, 4];
    aTC_History_degC[60, 4] := aTC_History_degC[60, 3];
    aTC_History_degC[60, 3] := aTC_History_degC[60, 2];
    aTC_History_degC[60, 2] := aTC_History_degC[60, 1];
    aTC_History_degC[60, 1] := aMold_TC_Raw_degC[60];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[60] := (aMold_TC_Raw_degC[60] - aTC_History_degC[60, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[60] - aMold_TC_Raw_degC[60]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[60] THEN
            aTC_InvertedWave_Detected[60] := TRUE;
            aTC_WaveStartTime_ms[60] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[60] AND ((aMold_TC_Raw_degC[60] - aTC_Baseline_Temp_degC[60]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 60 *)
        nBOEW_Suspect_TC_Channel := 60;
    END_IF;
    aTC_History_degC[61, 10] := aTC_History_degC[61, 9];
    aTC_History_degC[61, 9] := aTC_History_degC[61, 8];
    aTC_History_degC[61, 8] := aTC_History_degC[61, 7];
    aTC_History_degC[61, 7] := aTC_History_degC[61, 6];
    aTC_History_degC[61, 6] := aTC_History_degC[61, 5];
    aTC_History_degC[61, 5] := aTC_History_degC[61, 4];
    aTC_History_degC[61, 4] := aTC_History_degC[61, 3];
    aTC_History_degC[61, 3] := aTC_History_degC[61, 2];
    aTC_History_degC[61, 2] := aTC_History_degC[61, 1];
    aTC_History_degC[61, 1] := aMold_TC_Raw_degC[61];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[61] := (aMold_TC_Raw_degC[61] - aTC_History_degC[61, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[61] - aMold_TC_Raw_degC[61]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[61] THEN
            aTC_InvertedWave_Detected[61] := TRUE;
            aTC_WaveStartTime_ms[61] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[61] AND ((aMold_TC_Raw_degC[61] - aTC_Baseline_Temp_degC[61]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 61 *)
        nBOEW_Suspect_TC_Channel := 61;
    END_IF;
    aTC_History_degC[62, 10] := aTC_History_degC[62, 9];
    aTC_History_degC[62, 9] := aTC_History_degC[62, 8];
    aTC_History_degC[62, 8] := aTC_History_degC[62, 7];
    aTC_History_degC[62, 7] := aTC_History_degC[62, 6];
    aTC_History_degC[62, 6] := aTC_History_degC[62, 5];
    aTC_History_degC[62, 5] := aTC_History_degC[62, 4];
    aTC_History_degC[62, 4] := aTC_History_degC[62, 3];
    aTC_History_degC[62, 3] := aTC_History_degC[62, 2];
    aTC_History_degC[62, 2] := aTC_History_degC[62, 1];
    aTC_History_degC[62, 1] := aMold_TC_Raw_degC[62];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[62] := (aMold_TC_Raw_degC[62] - aTC_History_degC[62, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[62] - aMold_TC_Raw_degC[62]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[62] THEN
            aTC_InvertedWave_Detected[62] := TRUE;
            aTC_WaveStartTime_ms[62] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[62] AND ((aMold_TC_Raw_degC[62] - aTC_Baseline_Temp_degC[62]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 62 *)
        nBOEW_Suspect_TC_Channel := 62;
    END_IF;
    aTC_History_degC[63, 10] := aTC_History_degC[63, 9];
    aTC_History_degC[63, 9] := aTC_History_degC[63, 8];
    aTC_History_degC[63, 8] := aTC_History_degC[63, 7];
    aTC_History_degC[63, 7] := aTC_History_degC[63, 6];
    aTC_History_degC[63, 6] := aTC_History_degC[63, 5];
    aTC_History_degC[63, 5] := aTC_History_degC[63, 4];
    aTC_History_degC[63, 4] := aTC_History_degC[63, 3];
    aTC_History_degC[63, 3] := aTC_History_degC[63, 2];
    aTC_History_degC[63, 2] := aTC_History_degC[63, 1];
    aTC_History_degC[63, 1] := aMold_TC_Raw_degC[63];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[63] := (aMold_TC_Raw_degC[63] - aTC_History_degC[63, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[63] - aMold_TC_Raw_degC[63]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[63] THEN
            aTC_InvertedWave_Detected[63] := TRUE;
            aTC_WaveStartTime_ms[63] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[63] AND ((aMold_TC_Raw_degC[63] - aTC_Baseline_Temp_degC[63]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 63 *)
        nBOEW_Suspect_TC_Channel := 63;
    END_IF;
    aTC_History_degC[64, 10] := aTC_History_degC[64, 9];
    aTC_History_degC[64, 9] := aTC_History_degC[64, 8];
    aTC_History_degC[64, 8] := aTC_History_degC[64, 7];
    aTC_History_degC[64, 7] := aTC_History_degC[64, 6];
    aTC_History_degC[64, 6] := aTC_History_degC[64, 5];
    aTC_History_degC[64, 5] := aTC_History_degC[64, 4];
    aTC_History_degC[64, 4] := aTC_History_degC[64, 3];
    aTC_History_degC[64, 3] := aTC_History_degC[64, 2];
    aTC_History_degC[64, 2] := aTC_History_degC[64, 1];
    aTC_History_degC[64, 1] := aMold_TC_Raw_degC[64];
    (* Rate of change dT/dt over 100ms window [deg C/s] *)
    aTC_Derivative_degC_s[64] := (aMold_TC_Raw_degC[64] - aTC_History_degC[64, 10]) * 10.0;
    (* Check Initial Temperature Dip Below Baseline *)
    IF (aTC_Baseline_Temp_degC[64] - aMold_TC_Raw_degC[64]) > rBOEW_Threshold_TempDip_degC THEN
        IF NOT aTC_InvertedWave_Detected[64] THEN
            aTC_InvertedWave_Detected[64] := TRUE;
            aTC_WaveStartTime_ms[64] := nFSM_DwellTimer_ms;
        END_IF;
    END_IF;
    (* Check Subsequent Steep Temperature Surge *)
    IF aTC_InvertedWave_Detected[64] AND ((aMold_TC_Raw_degC[64] - aTC_Baseline_Temp_degC[64]) > rBOEW_Threshold_TempSurge_degC) THEN
        (* Active Sticker Thermal Surge in progress on TC 64 *)
        nBOEW_Suspect_TC_Channel := 64;
    END_IF;
END_IF;

(* --- SECTION 2.7: BOEW CROSS-ROW INVERSE WAVE PROPAGATION VELOCITY TRACKING --- *)
(* Vertical spacing between thermocouple rows: Delta_z = 0.120 m [m] *)
(* Face 1, Column 1: Pair Row 1 (TC 1) -> Row 2 (TC 5) *)
IF aTC_InvertedWave_Detected[1] AND aTC_InvertedWave_Detected[5] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[5] - aTC_WaveStartTime_ms[1]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 5;
        END_IF;
    END_IF;
END_IF;
(* Face 1, Column 1: Pair Row 2 (TC 5) -> Row 3 (TC 9) *)
IF aTC_InvertedWave_Detected[5] AND aTC_InvertedWave_Detected[9] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[9] - aTC_WaveStartTime_ms[5]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 9;
        END_IF;
    END_IF;
END_IF;
(* Face 1, Column 2: Pair Row 1 (TC 2) -> Row 2 (TC 6) *)
IF aTC_InvertedWave_Detected[2] AND aTC_InvertedWave_Detected[6] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[6] - aTC_WaveStartTime_ms[2]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 6;
        END_IF;
    END_IF;
END_IF;
(* Face 1, Column 2: Pair Row 2 (TC 6) -> Row 3 (TC 10) *)
IF aTC_InvertedWave_Detected[6] AND aTC_InvertedWave_Detected[10] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[10] - aTC_WaveStartTime_ms[6]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 10;
        END_IF;
    END_IF;
END_IF;
(* Face 1, Column 3: Pair Row 1 (TC 3) -> Row 2 (TC 7) *)
IF aTC_InvertedWave_Detected[3] AND aTC_InvertedWave_Detected[7] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[7] - aTC_WaveStartTime_ms[3]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 7;
        END_IF;
    END_IF;
END_IF;
(* Face 1, Column 3: Pair Row 2 (TC 7) -> Row 3 (TC 11) *)
IF aTC_InvertedWave_Detected[7] AND aTC_InvertedWave_Detected[11] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[11] - aTC_WaveStartTime_ms[7]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 11;
        END_IF;
    END_IF;
END_IF;
(* Face 1, Column 4: Pair Row 1 (TC 4) -> Row 2 (TC 8) *)
IF aTC_InvertedWave_Detected[4] AND aTC_InvertedWave_Detected[8] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[8] - aTC_WaveStartTime_ms[4]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 8;
        END_IF;
    END_IF;
END_IF;
(* Face 1, Column 4: Pair Row 2 (TC 8) -> Row 3 (TC 12) *)
IF aTC_InvertedWave_Detected[8] AND aTC_InvertedWave_Detected[12] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[12] - aTC_WaveStartTime_ms[8]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 12;
        END_IF;
    END_IF;
END_IF;
(* Face 2, Column 1: Pair Row 1 (TC 17) -> Row 2 (TC 21) *)
IF aTC_InvertedWave_Detected[17] AND aTC_InvertedWave_Detected[21] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[21] - aTC_WaveStartTime_ms[17]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 21;
        END_IF;
    END_IF;
END_IF;
(* Face 2, Column 1: Pair Row 2 (TC 21) -> Row 3 (TC 25) *)
IF aTC_InvertedWave_Detected[21] AND aTC_InvertedWave_Detected[25] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[25] - aTC_WaveStartTime_ms[21]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 25;
        END_IF;
    END_IF;
END_IF;
(* Face 2, Column 2: Pair Row 1 (TC 18) -> Row 2 (TC 22) *)
IF aTC_InvertedWave_Detected[18] AND aTC_InvertedWave_Detected[22] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[22] - aTC_WaveStartTime_ms[18]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 22;
        END_IF;
    END_IF;
END_IF;
(* Face 2, Column 2: Pair Row 2 (TC 22) -> Row 3 (TC 26) *)
IF aTC_InvertedWave_Detected[22] AND aTC_InvertedWave_Detected[26] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[26] - aTC_WaveStartTime_ms[22]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 26;
        END_IF;
    END_IF;
END_IF;
(* Face 2, Column 3: Pair Row 1 (TC 19) -> Row 2 (TC 23) *)
IF aTC_InvertedWave_Detected[19] AND aTC_InvertedWave_Detected[23] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[23] - aTC_WaveStartTime_ms[19]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 23;
        END_IF;
    END_IF;
END_IF;
(* Face 2, Column 3: Pair Row 2 (TC 23) -> Row 3 (TC 27) *)
IF aTC_InvertedWave_Detected[23] AND aTC_InvertedWave_Detected[27] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[27] - aTC_WaveStartTime_ms[23]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 27;
        END_IF;
    END_IF;
END_IF;
(* Face 2, Column 4: Pair Row 1 (TC 20) -> Row 2 (TC 24) *)
IF aTC_InvertedWave_Detected[20] AND aTC_InvertedWave_Detected[24] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[24] - aTC_WaveStartTime_ms[20]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 24;
        END_IF;
    END_IF;
END_IF;
(* Face 2, Column 4: Pair Row 2 (TC 24) -> Row 3 (TC 28) *)
IF aTC_InvertedWave_Detected[24] AND aTC_InvertedWave_Detected[28] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[28] - aTC_WaveStartTime_ms[24]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 28;
        END_IF;
    END_IF;
END_IF;
(* Face 3, Column 1: Pair Row 1 (TC 33) -> Row 2 (TC 37) *)
IF aTC_InvertedWave_Detected[33] AND aTC_InvertedWave_Detected[37] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[37] - aTC_WaveStartTime_ms[33]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 37;
        END_IF;
    END_IF;
END_IF;
(* Face 3, Column 1: Pair Row 2 (TC 37) -> Row 3 (TC 41) *)
IF aTC_InvertedWave_Detected[37] AND aTC_InvertedWave_Detected[41] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[41] - aTC_WaveStartTime_ms[37]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 41;
        END_IF;
    END_IF;
END_IF;
(* Face 3, Column 2: Pair Row 1 (TC 34) -> Row 2 (TC 38) *)
IF aTC_InvertedWave_Detected[34] AND aTC_InvertedWave_Detected[38] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[38] - aTC_WaveStartTime_ms[34]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 38;
        END_IF;
    END_IF;
END_IF;
(* Face 3, Column 2: Pair Row 2 (TC 38) -> Row 3 (TC 42) *)
IF aTC_InvertedWave_Detected[38] AND aTC_InvertedWave_Detected[42] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[42] - aTC_WaveStartTime_ms[38]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 42;
        END_IF;
    END_IF;
END_IF;
(* Face 3, Column 3: Pair Row 1 (TC 35) -> Row 2 (TC 39) *)
IF aTC_InvertedWave_Detected[35] AND aTC_InvertedWave_Detected[39] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[39] - aTC_WaveStartTime_ms[35]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 39;
        END_IF;
    END_IF;
END_IF;
(* Face 3, Column 3: Pair Row 2 (TC 39) -> Row 3 (TC 43) *)
IF aTC_InvertedWave_Detected[39] AND aTC_InvertedWave_Detected[43] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[43] - aTC_WaveStartTime_ms[39]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 43;
        END_IF;
    END_IF;
END_IF;
(* Face 3, Column 4: Pair Row 1 (TC 36) -> Row 2 (TC 40) *)
IF aTC_InvertedWave_Detected[36] AND aTC_InvertedWave_Detected[40] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[40] - aTC_WaveStartTime_ms[36]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 40;
        END_IF;
    END_IF;
END_IF;
(* Face 3, Column 4: Pair Row 2 (TC 40) -> Row 3 (TC 44) *)
IF aTC_InvertedWave_Detected[40] AND aTC_InvertedWave_Detected[44] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[44] - aTC_WaveStartTime_ms[40]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 44;
        END_IF;
    END_IF;
END_IF;
(* Face 4, Column 1: Pair Row 1 (TC 49) -> Row 2 (TC 53) *)
IF aTC_InvertedWave_Detected[49] AND aTC_InvertedWave_Detected[53] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[53] - aTC_WaveStartTime_ms[49]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 53;
        END_IF;
    END_IF;
END_IF;
(* Face 4, Column 1: Pair Row 2 (TC 53) -> Row 3 (TC 57) *)
IF aTC_InvertedWave_Detected[53] AND aTC_InvertedWave_Detected[57] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[57] - aTC_WaveStartTime_ms[53]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 57;
        END_IF;
    END_IF;
END_IF;
(* Face 4, Column 2: Pair Row 1 (TC 50) -> Row 2 (TC 54) *)
IF aTC_InvertedWave_Detected[50] AND aTC_InvertedWave_Detected[54] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[54] - aTC_WaveStartTime_ms[50]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 54;
        END_IF;
    END_IF;
END_IF;
(* Face 4, Column 2: Pair Row 2 (TC 54) -> Row 3 (TC 58) *)
IF aTC_InvertedWave_Detected[54] AND aTC_InvertedWave_Detected[58] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[58] - aTC_WaveStartTime_ms[54]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 58;
        END_IF;
    END_IF;
END_IF;
(* Face 4, Column 3: Pair Row 1 (TC 51) -> Row 2 (TC 55) *)
IF aTC_InvertedWave_Detected[51] AND aTC_InvertedWave_Detected[55] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[55] - aTC_WaveStartTime_ms[51]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 55;
        END_IF;
    END_IF;
END_IF;
(* Face 4, Column 3: Pair Row 2 (TC 55) -> Row 3 (TC 59) *)
IF aTC_InvertedWave_Detected[55] AND aTC_InvertedWave_Detected[59] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[59] - aTC_WaveStartTime_ms[55]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 59;
        END_IF;
    END_IF;
END_IF;
(* Face 4, Column 4: Pair Row 1 (TC 52) -> Row 2 (TC 56) *)
IF aTC_InvertedWave_Detected[52] AND aTC_InvertedWave_Detected[56] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[56] - aTC_WaveStartTime_ms[52]) * 0.001; (* Elapsed time dt [s] *)
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 56;
        END_IF;
    END_IF;
END_IF;
(* Face 4, Column 4: Pair Row 2 (TC 56) -> Row 3 (TC 60) *)
IF aTC_InvertedWave_Detected[56] AND aTC_InvertedWave_Detected[60] THEN
    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[60] - aTC_WaveStartTime_ms[56]) * 0.001;
    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN
        rTemp2 := 0.120 / rTemp1;
        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN
            bBOEW_Sticker_Warning_Latched := TRUE;
            rBOEW_PropagationVelocity_m_s := rTemp2;
            nBOEW_Suspect_TC_Channel := 60;
        END_IF;
    END_IF;
END_IF;

(* --- SECTION 2.8: SECONDARY AIR-MIST COOLING METALLURGICAL WATER DISTRIBUTION --- *)
(* Dynamic Flow: Q_zone = SpecificWaterRatio * BilletMassFlow + PyrometerFeedbackBias *)
(* Billet Mass Flow rate: m_dot_billet = Area * Density * Casting_Speed *)
(* Steel Density rho = 7850 kg/m3. Area = Width [m] * Thickness [m] *)
rTemp1 := (rBillet_Section_Width_mm / 1000.0) * (rBillet_Section_Thickness_mm / 1000.0) * 7850.0; (* kg per meter [kg/m] *)
rTemp2 := rTemp1 * (rVoted_Strand_Speed_m_min / 60.0); (* Strand production throughput [kg/s] *)

(* Secondary Cooling Zone 1 Dynamic Water & Air Distribution *)
aSecCool_WaterSetpoint_lpm[1] := (aSecCool_SpecificWaterRatio[1] * rTemp2 * 60.0);
(* Closed-Loop Surface Temperature Pyrometer Correction (Target 950 - 750 deg C tapering) *)
rTemp3 := aSecCool_SlabSurfaceTemp_degC[1] - 958.0; (* Temp Error *)
IF rTemp3 > 15.0 THEN
    aSecCool_WaterSetpoint_lpm[1] := aSecCool_WaterSetpoint_lpm[1] + (rTemp3 * 0.35); (* Overheating: add spray *)
ELSIF rTemp3 < -15.0 THEN
    aSecCool_WaterSetpoint_lpm[1] := aSecCool_WaterSetpoint_lpm[1] + (rTemp3 * 0.25); (* Undercooling: trim spray *)
END_IF;
(* Clamp Water Setpoint between physical nozzle limits *)
IF aSecCool_WaterSetpoint_lpm[1] < rWaterSpray_Min_lpm THEN
    aSecCool_WaterSetpoint_lpm[1] := rWaterSpray_Min_lpm;
ELSIF aSecCool_WaterSetpoint_lpm[1] > rWaterSpray_Max_lpm THEN
    aSecCool_WaterSetpoint_lpm[1] := rWaterSpray_Max_lpm;
END_IF;
aSecCool_WaterValve_Cmd_Pct[1] := (aSecCool_WaterSetpoint_lpm[1] / rWaterSpray_Max_lpm) * 100.0;

(* Air Atomization Pressure Tracking Setpoint: P_air = 2.0 bar + (Water_Flow / 100.0) * 1.5 bar *)
aSecCool_AirSetpoint_bar[1] := 2.0 + (aSecCool_WaterSetpoint_lpm[1] * 0.015);
IF aSecCool_AirSetpoint_bar[1] > 6.0 THEN
    aSecCool_AirSetpoint_bar[1] := 6.0;
END_IF;
aSecCool_AirValve_Cmd_Pct[1] := (aSecCool_AirSetpoint_bar[1] / 6.0) * 100.0;

(* Nozzle Clogging Hydraulic Diagnostics: High Air Press + Low Water Flow *)
IF (aSecCool_AirPress_Act_bar[1] > (aSecCool_AirSetpoint_bar[1] + 1.2)) AND (aSecCool_WaterFlow_Act_lpm[1] < (aSecCool_WaterSetpoint_lpm[1] * 0.65)) THEN
    aSecCool_NozzleClogged_Flag[1] := TRUE;
ELSE
    aSecCool_NozzleClogged_Flag[1] := FALSE;
END_IF;

(* Secondary Cooling Zone 2 Dynamic Water & Air Distribution *)
aSecCool_WaterSetpoint_lpm[2] := (aSecCool_SpecificWaterRatio[2] * rTemp2 * 60.0);
(* Closed-Loop Surface Temperature Pyrometer Correction (Target 950 - 750 deg C tapering) *)
rTemp3 := aSecCool_SlabSurfaceTemp_degC[2] - 936.0; (* Temp Error *)
IF rTemp3 > 15.0 THEN
    aSecCool_WaterSetpoint_lpm[2] := aSecCool_WaterSetpoint_lpm[2] + (rTemp3 * 0.35); (* Overheating: add spray *)
ELSIF rTemp3 < -15.0 THEN
    aSecCool_WaterSetpoint_lpm[2] := aSecCool_WaterSetpoint_lpm[2] + (rTemp3 * 0.25); (* Undercooling: trim spray *)
END_IF;
(* Clamp Water Setpoint between physical nozzle limits *)
IF aSecCool_WaterSetpoint_lpm[2] < rWaterSpray_Min_lpm THEN
    aSecCool_WaterSetpoint_lpm[2] := rWaterSpray_Min_lpm;
ELSIF aSecCool_WaterSetpoint_lpm[2] > rWaterSpray_Max_lpm THEN
    aSecCool_WaterSetpoint_lpm[2] := rWaterSpray_Max_lpm;
END_IF;
aSecCool_WaterValve_Cmd_Pct[2] := (aSecCool_WaterSetpoint_lpm[2] / rWaterSpray_Max_lpm) * 100.0;

(* Air Atomization Pressure Tracking Setpoint: P_air = 2.0 bar + (Water_Flow / 100.0) * 1.5 bar *)
aSecCool_AirSetpoint_bar[2] := 2.0 + (aSecCool_WaterSetpoint_lpm[2] * 0.015);
IF aSecCool_AirSetpoint_bar[2] > 6.0 THEN
    aSecCool_AirSetpoint_bar[2] := 6.0;
END_IF;
aSecCool_AirValve_Cmd_Pct[2] := (aSecCool_AirSetpoint_bar[2] / 6.0) * 100.0;

(* Nozzle Clogging Hydraulic Diagnostics: High Air Press + Low Water Flow *)
IF (aSecCool_AirPress_Act_bar[2] > (aSecCool_AirSetpoint_bar[2] + 1.2)) AND (aSecCool_WaterFlow_Act_lpm[2] < (aSecCool_WaterSetpoint_lpm[2] * 0.65)) THEN
    aSecCool_NozzleClogged_Flag[2] := TRUE;
ELSE
    aSecCool_NozzleClogged_Flag[2] := FALSE;
END_IF;

(* Secondary Cooling Zone 3 Dynamic Water & Air Distribution *)
aSecCool_WaterSetpoint_lpm[3] := (aSecCool_SpecificWaterRatio[3] * rTemp2 * 60.0);
(* Closed-Loop Surface Temperature Pyrometer Correction (Target 950 - 750 deg C tapering) *)
rTemp3 := aSecCool_SlabSurfaceTemp_degC[3] - 914.0; (* Temp Error *)
IF rTemp3 > 15.0 THEN
    aSecCool_WaterSetpoint_lpm[3] := aSecCool_WaterSetpoint_lpm[3] + (rTemp3 * 0.35); (* Overheating: add spray *)
ELSIF rTemp3 < -15.0 THEN
    aSecCool_WaterSetpoint_lpm[3] := aSecCool_WaterSetpoint_lpm[3] + (rTemp3 * 0.25); (* Undercooling: trim spray *)
END_IF;
(* Clamp Water Setpoint between physical nozzle limits *)
IF aSecCool_WaterSetpoint_lpm[3] < rWaterSpray_Min_lpm THEN
    aSecCool_WaterSetpoint_lpm[3] := rWaterSpray_Min_lpm;
ELSIF aSecCool_WaterSetpoint_lpm[3] > rWaterSpray_Max_lpm THEN
    aSecCool_WaterSetpoint_lpm[3] := rWaterSpray_Max_lpm;
END_IF;
aSecCool_WaterValve_Cmd_Pct[3] := (aSecCool_WaterSetpoint_lpm[3] / rWaterSpray_Max_lpm) * 100.0;

(* Air Atomization Pressure Tracking Setpoint: P_air = 2.0 bar + (Water_Flow / 100.0) * 1.5 bar *)
aSecCool_AirSetpoint_bar[3] := 2.0 + (aSecCool_WaterSetpoint_lpm[3] * 0.015);
IF aSecCool_AirSetpoint_bar[3] > 6.0 THEN
    aSecCool_AirSetpoint_bar[3] := 6.0;
END_IF;
aSecCool_AirValve_Cmd_Pct[3] := (aSecCool_AirSetpoint_bar[3] / 6.0) * 100.0;

(* Nozzle Clogging Hydraulic Diagnostics: High Air Press + Low Water Flow *)
IF (aSecCool_AirPress_Act_bar[3] > (aSecCool_AirSetpoint_bar[3] + 1.2)) AND (aSecCool_WaterFlow_Act_lpm[3] < (aSecCool_WaterSetpoint_lpm[3] * 0.65)) THEN
    aSecCool_NozzleClogged_Flag[3] := TRUE;
ELSE
    aSecCool_NozzleClogged_Flag[3] := FALSE;
END_IF;

(* Secondary Cooling Zone 4 Dynamic Water & Air Distribution *)
aSecCool_WaterSetpoint_lpm[4] := (aSecCool_SpecificWaterRatio[4] * rTemp2 * 60.0);
(* Closed-Loop Surface Temperature Pyrometer Correction (Target 950 - 750 deg C tapering) *)
rTemp3 := aSecCool_SlabSurfaceTemp_degC[4] - 892.0; (* Temp Error *)
IF rTemp3 > 15.0 THEN
    aSecCool_WaterSetpoint_lpm[4] := aSecCool_WaterSetpoint_lpm[4] + (rTemp3 * 0.35); (* Overheating: add spray *)
ELSIF rTemp3 < -15.0 THEN
    aSecCool_WaterSetpoint_lpm[4] := aSecCool_WaterSetpoint_lpm[4] + (rTemp3 * 0.25); (* Undercooling: trim spray *)
END_IF;
(* Clamp Water Setpoint between physical nozzle limits *)
IF aSecCool_WaterSetpoint_lpm[4] < rWaterSpray_Min_lpm THEN
    aSecCool_WaterSetpoint_lpm[4] := rWaterSpray_Min_lpm;
ELSIF aSecCool_WaterSetpoint_lpm[4] > rWaterSpray_Max_lpm THEN
    aSecCool_WaterSetpoint_lpm[4] := rWaterSpray_Max_lpm;
END_IF;
aSecCool_WaterValve_Cmd_Pct[4] := (aSecCool_WaterSetpoint_lpm[4] / rWaterSpray_Max_lpm) * 100.0;

(* Air Atomization Pressure Tracking Setpoint: P_air = 2.0 bar + (Water_Flow / 100.0) * 1.5 bar *)
aSecCool_AirSetpoint_bar[4] := 2.0 + (aSecCool_WaterSetpoint_lpm[4] * 0.015);
IF aSecCool_AirSetpoint_bar[4] > 6.0 THEN
    aSecCool_AirSetpoint_bar[4] := 6.0;
END_IF;
aSecCool_AirValve_Cmd_Pct[4] := (aSecCool_AirSetpoint_bar[4] / 6.0) * 100.0;

(* Nozzle Clogging Hydraulic Diagnostics: High Air Press + Low Water Flow *)
IF (aSecCool_AirPress_Act_bar[4] > (aSecCool_AirSetpoint_bar[4] + 1.2)) AND (aSecCool_WaterFlow_Act_lpm[4] < (aSecCool_WaterSetpoint_lpm[4] * 0.65)) THEN
    aSecCool_NozzleClogged_Flag[4] := TRUE;
ELSE
    aSecCool_NozzleClogged_Flag[4] := FALSE;
END_IF;

(* Secondary Cooling Zone 5 Dynamic Water & Air Distribution *)
aSecCool_WaterSetpoint_lpm[5] := (aSecCool_SpecificWaterRatio[5] * rTemp2 * 60.0);
(* Closed-Loop Surface Temperature Pyrometer Correction (Target 950 - 750 deg C tapering) *)
rTemp3 := aSecCool_SlabSurfaceTemp_degC[5] - 870.0; (* Temp Error *)
IF rTemp3 > 15.0 THEN
    aSecCool_WaterSetpoint_lpm[5] := aSecCool_WaterSetpoint_lpm[5] + (rTemp3 * 0.35); (* Overheating: add spray *)
ELSIF rTemp3 < -15.0 THEN
    aSecCool_WaterSetpoint_lpm[5] := aSecCool_WaterSetpoint_lpm[5] + (rTemp3 * 0.25); (* Undercooling: trim spray *)
END_IF;
(* Clamp Water Setpoint between physical nozzle limits *)
IF aSecCool_WaterSetpoint_lpm[5] < rWaterSpray_Min_lpm THEN
    aSecCool_WaterSetpoint_lpm[5] := rWaterSpray_Min_lpm;
ELSIF aSecCool_WaterSetpoint_lpm[5] > rWaterSpray_Max_lpm THEN
    aSecCool_WaterSetpoint_lpm[5] := rWaterSpray_Max_lpm;
END_IF;
aSecCool_WaterValve_Cmd_Pct[5] := (aSecCool_WaterSetpoint_lpm[5] / rWaterSpray_Max_lpm) * 100.0;

(* Air Atomization Pressure Tracking Setpoint: P_air = 2.0 bar + (Water_Flow / 100.0) * 1.5 bar *)
aSecCool_AirSetpoint_bar[5] := 2.0 + (aSecCool_WaterSetpoint_lpm[5] * 0.015);
IF aSecCool_AirSetpoint_bar[5] > 6.0 THEN
    aSecCool_AirSetpoint_bar[5] := 6.0;
END_IF;
aSecCool_AirValve_Cmd_Pct[5] := (aSecCool_AirSetpoint_bar[5] / 6.0) * 100.0;

(* Nozzle Clogging Hydraulic Diagnostics: High Air Press + Low Water Flow *)
IF (aSecCool_AirPress_Act_bar[5] > (aSecCool_AirSetpoint_bar[5] + 1.2)) AND (aSecCool_WaterFlow_Act_lpm[5] < (aSecCool_WaterSetpoint_lpm[5] * 0.65)) THEN
    aSecCool_NozzleClogged_Flag[5] := TRUE;
ELSE
    aSecCool_NozzleClogged_Flag[5] := FALSE;
END_IF;

(* Secondary Cooling Zone 6 Dynamic Water & Air Distribution *)
aSecCool_WaterSetpoint_lpm[6] := (aSecCool_SpecificWaterRatio[6] * rTemp2 * 60.0);
(* Closed-Loop Surface Temperature Pyrometer Correction (Target 950 - 750 deg C tapering) *)
rTemp3 := aSecCool_SlabSurfaceTemp_degC[6] - 848.0; (* Temp Error *)
IF rTemp3 > 15.0 THEN
    aSecCool_WaterSetpoint_lpm[6] := aSecCool_WaterSetpoint_lpm[6] + (rTemp3 * 0.35); (* Overheating: add spray *)
ELSIF rTemp3 < -15.0 THEN
    aSecCool_WaterSetpoint_lpm[6] := aSecCool_WaterSetpoint_lpm[6] + (rTemp3 * 0.25); (* Undercooling: trim spray *)
END_IF;
(* Clamp Water Setpoint between physical nozzle limits *)
IF aSecCool_WaterSetpoint_lpm[6] < rWaterSpray_Min_lpm THEN
    aSecCool_WaterSetpoint_lpm[6] := rWaterSpray_Min_lpm;
ELSIF aSecCool_WaterSetpoint_lpm[6] > rWaterSpray_Max_lpm THEN
    aSecCool_WaterSetpoint_lpm[6] := rWaterSpray_Max_lpm;
END_IF;
aSecCool_WaterValve_Cmd_Pct[6] := (aSecCool_WaterSetpoint_lpm[6] / rWaterSpray_Max_lpm) * 100.0;

(* Air Atomization Pressure Tracking Setpoint: P_air = 2.0 bar + (Water_Flow / 100.0) * 1.5 bar *)
aSecCool_AirSetpoint_bar[6] := 2.0 + (aSecCool_WaterSetpoint_lpm[6] * 0.015);
IF aSecCool_AirSetpoint_bar[6] > 6.0 THEN
    aSecCool_AirSetpoint_bar[6] := 6.0;
END_IF;
aSecCool_AirValve_Cmd_Pct[6] := (aSecCool_AirSetpoint_bar[6] / 6.0) * 100.0;

(* Nozzle Clogging Hydraulic Diagnostics: High Air Press + Low Water Flow *)
IF (aSecCool_AirPress_Act_bar[6] > (aSecCool_AirSetpoint_bar[6] + 1.2)) AND (aSecCool_WaterFlow_Act_lpm[6] < (aSecCool_WaterSetpoint_lpm[6] * 0.65)) THEN
    aSecCool_NozzleClogged_Flag[6] := TRUE;
ELSE
    aSecCool_NozzleClogged_Flag[6] := FALSE;
END_IF;

(* Secondary Cooling Zone 7 Dynamic Water & Air Distribution *)
aSecCool_WaterSetpoint_lpm[7] := (aSecCool_SpecificWaterRatio[7] * rTemp2 * 60.0);
(* Closed-Loop Surface Temperature Pyrometer Correction (Target 950 - 750 deg C tapering) *)
rTemp3 := aSecCool_SlabSurfaceTemp_degC[7] - 826.0; (* Temp Error *)
IF rTemp3 > 15.0 THEN
    aSecCool_WaterSetpoint_lpm[7] := aSecCool_WaterSetpoint_lpm[7] + (rTemp3 * 0.35); (* Overheating: add spray *)
ELSIF rTemp3 < -15.0 THEN
    aSecCool_WaterSetpoint_lpm[7] := aSecCool_WaterSetpoint_lpm[7] + (rTemp3 * 0.25); (* Undercooling: trim spray *)
END_IF;
(* Clamp Water Setpoint between physical nozzle limits *)
IF aSecCool_WaterSetpoint_lpm[7] < rWaterSpray_Min_lpm THEN
    aSecCool_WaterSetpoint_lpm[7] := rWaterSpray_Min_lpm;
ELSIF aSecCool_WaterSetpoint_lpm[7] > rWaterSpray_Max_lpm THEN
    aSecCool_WaterSetpoint_lpm[7] := rWaterSpray_Max_lpm;
END_IF;
aSecCool_WaterValve_Cmd_Pct[7] := (aSecCool_WaterSetpoint_lpm[7] / rWaterSpray_Max_lpm) * 100.0;

(* Air Atomization Pressure Tracking Setpoint: P_air = 2.0 bar + (Water_Flow / 100.0) * 1.5 bar *)
aSecCool_AirSetpoint_bar[7] := 2.0 + (aSecCool_WaterSetpoint_lpm[7] * 0.015);
IF aSecCool_AirSetpoint_bar[7] > 6.0 THEN
    aSecCool_AirSetpoint_bar[7] := 6.0;
END_IF;
aSecCool_AirValve_Cmd_Pct[7] := (aSecCool_AirSetpoint_bar[7] / 6.0) * 100.0;

(* Nozzle Clogging Hydraulic Diagnostics: High Air Press + Low Water Flow *)
IF (aSecCool_AirPress_Act_bar[7] > (aSecCool_AirSetpoint_bar[7] + 1.2)) AND (aSecCool_WaterFlow_Act_lpm[7] < (aSecCool_WaterSetpoint_lpm[7] * 0.65)) THEN
    aSecCool_NozzleClogged_Flag[7] := TRUE;
ELSE
    aSecCool_NozzleClogged_Flag[7] := FALSE;
END_IF;

(* Secondary Cooling Zone 8 Dynamic Water & Air Distribution *)
aSecCool_WaterSetpoint_lpm[8] := (aSecCool_SpecificWaterRatio[8] * rTemp2 * 60.0);
(* Closed-Loop Surface Temperature Pyrometer Correction (Target 950 - 750 deg C tapering) *)
rTemp3 := aSecCool_SlabSurfaceTemp_degC[8] - 804.0; (* Temp Error *)
IF rTemp3 > 15.0 THEN
    aSecCool_WaterSetpoint_lpm[8] := aSecCool_WaterSetpoint_lpm[8] + (rTemp3 * 0.35); (* Overheating: add spray *)
ELSIF rTemp3 < -15.0 THEN
    aSecCool_WaterSetpoint_lpm[8] := aSecCool_WaterSetpoint_lpm[8] + (rTemp3 * 0.25); (* Undercooling: trim spray *)
END_IF;
(* Clamp Water Setpoint between physical nozzle limits *)
IF aSecCool_WaterSetpoint_lpm[8] < rWaterSpray_Min_lpm THEN
    aSecCool_WaterSetpoint_lpm[8] := rWaterSpray_Min_lpm;
ELSIF aSecCool_WaterSetpoint_lpm[8] > rWaterSpray_Max_lpm THEN
    aSecCool_WaterSetpoint_lpm[8] := rWaterSpray_Max_lpm;
END_IF;
aSecCool_WaterValve_Cmd_Pct[8] := (aSecCool_WaterSetpoint_lpm[8] / rWaterSpray_Max_lpm) * 100.0;

(* Air Atomization Pressure Tracking Setpoint: P_air = 2.0 bar + (Water_Flow / 100.0) * 1.5 bar *)
aSecCool_AirSetpoint_bar[8] := 2.0 + (aSecCool_WaterSetpoint_lpm[8] * 0.015);
IF aSecCool_AirSetpoint_bar[8] > 6.0 THEN
    aSecCool_AirSetpoint_bar[8] := 6.0;
END_IF;
aSecCool_AirValve_Cmd_Pct[8] := (aSecCool_AirSetpoint_bar[8] / 6.0) * 100.0;

(* Nozzle Clogging Hydraulic Diagnostics: High Air Press + Low Water Flow *)
IF (aSecCool_AirPress_Act_bar[8] > (aSecCool_AirSetpoint_bar[8] + 1.2)) AND (aSecCool_WaterFlow_Act_lpm[8] < (aSecCool_WaterSetpoint_lpm[8] * 0.65)) THEN
    aSecCool_NozzleClogged_Flag[8] := TRUE;
ELSE
    aSecCool_NozzleClogged_Flag[8] := FALSE;
END_IF;

(* Secondary Cooling Zone 9 Dynamic Water & Air Distribution *)
aSecCool_WaterSetpoint_lpm[9] := (aSecCool_SpecificWaterRatio[9] * rTemp2 * 60.0);
(* Closed-Loop Surface Temperature Pyrometer Correction (Target 950 - 750 deg C tapering) *)
rTemp3 := aSecCool_SlabSurfaceTemp_degC[9] - 782.0; (* Temp Error *)
IF rTemp3 > 15.0 THEN
    aSecCool_WaterSetpoint_lpm[9] := aSecCool_WaterSetpoint_lpm[9] + (rTemp3 * 0.35); (* Overheating: add spray *)
ELSIF rTemp3 < -15.0 THEN
    aSecCool_WaterSetpoint_lpm[9] := aSecCool_WaterSetpoint_lpm[9] + (rTemp3 * 0.25); (* Undercooling: trim spray *)
END_IF;
(* Clamp Water Setpoint between physical nozzle limits *)
IF aSecCool_WaterSetpoint_lpm[9] < rWaterSpray_Min_lpm THEN
    aSecCool_WaterSetpoint_lpm[9] := rWaterSpray_Min_lpm;
ELSIF aSecCool_WaterSetpoint_lpm[9] > rWaterSpray_Max_lpm THEN
    aSecCool_WaterSetpoint_lpm[9] := rWaterSpray_Max_lpm;
END_IF;
aSecCool_WaterValve_Cmd_Pct[9] := (aSecCool_WaterSetpoint_lpm[9] / rWaterSpray_Max_lpm) * 100.0;

(* Air Atomization Pressure Tracking Setpoint: P_air = 2.0 bar + (Water_Flow / 100.0) * 1.5 bar *)
aSecCool_AirSetpoint_bar[9] := 2.0 + (aSecCool_WaterSetpoint_lpm[9] * 0.015);
IF aSecCool_AirSetpoint_bar[9] > 6.0 THEN
    aSecCool_AirSetpoint_bar[9] := 6.0;
END_IF;
aSecCool_AirValve_Cmd_Pct[9] := (aSecCool_AirSetpoint_bar[9] / 6.0) * 100.0;

(* Nozzle Clogging Hydraulic Diagnostics: High Air Press + Low Water Flow *)
IF (aSecCool_AirPress_Act_bar[9] > (aSecCool_AirSetpoint_bar[9] + 1.2)) AND (aSecCool_WaterFlow_Act_lpm[9] < (aSecCool_WaterSetpoint_lpm[9] * 0.65)) THEN
    aSecCool_NozzleClogged_Flag[9] := TRUE;
ELSE
    aSecCool_NozzleClogged_Flag[9] := FALSE;
END_IF;

(* Secondary Cooling Zone 10 Dynamic Water & Air Distribution *)
aSecCool_WaterSetpoint_lpm[10] := (aSecCool_SpecificWaterRatio[10] * rTemp2 * 60.0);
(* Closed-Loop Surface Temperature Pyrometer Correction (Target 950 - 750 deg C tapering) *)
rTemp3 := aSecCool_SlabSurfaceTemp_degC[10] - 760.0; (* Temp Error *)
IF rTemp3 > 15.0 THEN
    aSecCool_WaterSetpoint_lpm[10] := aSecCool_WaterSetpoint_lpm[10] + (rTemp3 * 0.35); (* Overheating: add spray *)
ELSIF rTemp3 < -15.0 THEN
    aSecCool_WaterSetpoint_lpm[10] := aSecCool_WaterSetpoint_lpm[10] + (rTemp3 * 0.25); (* Undercooling: trim spray *)
END_IF;
(* Clamp Water Setpoint between physical nozzle limits *)
IF aSecCool_WaterSetpoint_lpm[10] < rWaterSpray_Min_lpm THEN
    aSecCool_WaterSetpoint_lpm[10] := rWaterSpray_Min_lpm;
ELSIF aSecCool_WaterSetpoint_lpm[10] > rWaterSpray_Max_lpm THEN
    aSecCool_WaterSetpoint_lpm[10] := rWaterSpray_Max_lpm;
END_IF;
aSecCool_WaterValve_Cmd_Pct[10] := (aSecCool_WaterSetpoint_lpm[10] / rWaterSpray_Max_lpm) * 100.0;

(* Air Atomization Pressure Tracking Setpoint: P_air = 2.0 bar + (Water_Flow / 100.0) * 1.5 bar *)
aSecCool_AirSetpoint_bar[10] := 2.0 + (aSecCool_WaterSetpoint_lpm[10] * 0.015);
IF aSecCool_AirSetpoint_bar[10] > 6.0 THEN
    aSecCool_AirSetpoint_bar[10] := 6.0;
END_IF;
aSecCool_AirValve_Cmd_Pct[10] := (aSecCool_AirSetpoint_bar[10] / 6.0) * 100.0;

(* Nozzle Clogging Hydraulic Diagnostics: High Air Press + Low Water Flow *)
IF (aSecCool_AirPress_Act_bar[10] > (aSecCool_AirSetpoint_bar[10] + 1.2)) AND (aSecCool_WaterFlow_Act_lpm[10] < (aSecCool_WaterSetpoint_lpm[10] * 0.65)) THEN
    aSecCool_NozzleClogged_Flag[10] := TRUE;
ELSE
    aSecCool_NozzleClogged_Flag[10] := FALSE;
END_IF;


(* ======================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS    *)
(* ======================================================================================= *)

(* Initialize Initial State Trajectory at k=0 with Current Filtered States *)
aX_Traj[0, 1] := aX_Current[1];
aX_Traj[0, 2] := aX_Current[2];
aX_Traj[0, 3] := aX_Current[3];
aX_Traj[0, 4] := aX_Current[4];
aX_Traj[0, 5] := aX_Current[5];
aX_Traj[0, 6] := aX_Current[6];
aX_Traj[0, 7] := aX_Current[7];
aX_Traj[0, 8] := aX_Current[8];

(* ======================================================================================= *)
(* MPC REAL-TIME ITERATION (RTI) STEP 1: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8 *)
(* ======================================================================================= *)

(* --- STEP 1.1: FORWARD STATE TRAJECTORY PROPAGATION (k = 0 to 7) --- *)
(* Prediction Horizon Stage k = 0 -> State Vector x[1] *)
aX_Traj[1, 1] := (mA_Matrix[1, 1] * aX_Traj[0, 1]) + (mA_Matrix[1, 2] * aX_Traj[0, 2]) + (mA_Matrix[1, 3] * aX_Traj[0, 3]) + (mA_Matrix[1, 4] * aX_Traj[0, 4]) + (mA_Matrix[1, 5] * aX_Traj[0, 5]) + (mA_Matrix[1, 6] * aX_Traj[0, 6]) + (mA_Matrix[1, 7] * aX_Traj[0, 7]) + (mA_Matrix[1, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[0, 1]) + (mB_Matrix[1, 2] * aU_Traj[0, 2]) + (mB_Matrix[1, 3] * aU_Traj[0, 3]) + (mB_Matrix[1, 4] * aU_Traj[0, 4]);
aX_Traj[1, 2] := (mA_Matrix[2, 1] * aX_Traj[0, 1]) + (mA_Matrix[2, 2] * aX_Traj[0, 2]) + (mA_Matrix[2, 3] * aX_Traj[0, 3]) + (mA_Matrix[2, 4] * aX_Traj[0, 4]) + (mA_Matrix[2, 5] * aX_Traj[0, 5]) + (mA_Matrix[2, 6] * aX_Traj[0, 6]) + (mA_Matrix[2, 7] * aX_Traj[0, 7]) + (mA_Matrix[2, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[0, 1]) + (mB_Matrix[2, 2] * aU_Traj[0, 2]) + (mB_Matrix[2, 3] * aU_Traj[0, 3]) + (mB_Matrix[2, 4] * aU_Traj[0, 4]);
aX_Traj[1, 3] := (mA_Matrix[3, 1] * aX_Traj[0, 1]) + (mA_Matrix[3, 2] * aX_Traj[0, 2]) + (mA_Matrix[3, 3] * aX_Traj[0, 3]) + (mA_Matrix[3, 4] * aX_Traj[0, 4]) + (mA_Matrix[3, 5] * aX_Traj[0, 5]) + (mA_Matrix[3, 6] * aX_Traj[0, 6]) + (mA_Matrix[3, 7] * aX_Traj[0, 7]) + (mA_Matrix[3, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[0, 1]) + (mB_Matrix[3, 2] * aU_Traj[0, 2]) + (mB_Matrix[3, 3] * aU_Traj[0, 3]) + (mB_Matrix[3, 4] * aU_Traj[0, 4]);
aX_Traj[1, 4] := (mA_Matrix[4, 1] * aX_Traj[0, 1]) + (mA_Matrix[4, 2] * aX_Traj[0, 2]) + (mA_Matrix[4, 3] * aX_Traj[0, 3]) + (mA_Matrix[4, 4] * aX_Traj[0, 4]) + (mA_Matrix[4, 5] * aX_Traj[0, 5]) + (mA_Matrix[4, 6] * aX_Traj[0, 6]) + (mA_Matrix[4, 7] * aX_Traj[0, 7]) + (mA_Matrix[4, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[0, 1]) + (mB_Matrix[4, 2] * aU_Traj[0, 2]) + (mB_Matrix[4, 3] * aU_Traj[0, 3]) + (mB_Matrix[4, 4] * aU_Traj[0, 4]);
aX_Traj[1, 5] := (mA_Matrix[5, 1] * aX_Traj[0, 1]) + (mA_Matrix[5, 2] * aX_Traj[0, 2]) + (mA_Matrix[5, 3] * aX_Traj[0, 3]) + (mA_Matrix[5, 4] * aX_Traj[0, 4]) + (mA_Matrix[5, 5] * aX_Traj[0, 5]) + (mA_Matrix[5, 6] * aX_Traj[0, 6]) + (mA_Matrix[5, 7] * aX_Traj[0, 7]) + (mA_Matrix[5, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[0, 1]) + (mB_Matrix[5, 2] * aU_Traj[0, 2]) + (mB_Matrix[5, 3] * aU_Traj[0, 3]) + (mB_Matrix[5, 4] * aU_Traj[0, 4]);
aX_Traj[1, 6] := (mA_Matrix[6, 1] * aX_Traj[0, 1]) + (mA_Matrix[6, 2] * aX_Traj[0, 2]) + (mA_Matrix[6, 3] * aX_Traj[0, 3]) + (mA_Matrix[6, 4] * aX_Traj[0, 4]) + (mA_Matrix[6, 5] * aX_Traj[0, 5]) + (mA_Matrix[6, 6] * aX_Traj[0, 6]) + (mA_Matrix[6, 7] * aX_Traj[0, 7]) + (mA_Matrix[6, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[0, 1]) + (mB_Matrix[6, 2] * aU_Traj[0, 2]) + (mB_Matrix[6, 3] * aU_Traj[0, 3]) + (mB_Matrix[6, 4] * aU_Traj[0, 4]);
aX_Traj[1, 7] := (mA_Matrix[7, 1] * aX_Traj[0, 1]) + (mA_Matrix[7, 2] * aX_Traj[0, 2]) + (mA_Matrix[7, 3] * aX_Traj[0, 3]) + (mA_Matrix[7, 4] * aX_Traj[0, 4]) + (mA_Matrix[7, 5] * aX_Traj[0, 5]) + (mA_Matrix[7, 6] * aX_Traj[0, 6]) + (mA_Matrix[7, 7] * aX_Traj[0, 7]) + (mA_Matrix[7, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[0, 1]) + (mB_Matrix[7, 2] * aU_Traj[0, 2]) + (mB_Matrix[7, 3] * aU_Traj[0, 3]) + (mB_Matrix[7, 4] * aU_Traj[0, 4]);
aX_Traj[1, 8] := (mA_Matrix[8, 1] * aX_Traj[0, 1]) + (mA_Matrix[8, 2] * aX_Traj[0, 2]) + (mA_Matrix[8, 3] * aX_Traj[0, 3]) + (mA_Matrix[8, 4] * aX_Traj[0, 4]) + (mA_Matrix[8, 5] * aX_Traj[0, 5]) + (mA_Matrix[8, 6] * aX_Traj[0, 6]) + (mA_Matrix[8, 7] * aX_Traj[0, 7]) + (mA_Matrix[8, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[0, 1]) + (mB_Matrix[8, 2] * aU_Traj[0, 2]) + (mB_Matrix[8, 3] * aU_Traj[0, 3]) + (mB_Matrix[8, 4] * aU_Traj[0, 4]);

(* Prediction Horizon Stage k = 1 -> State Vector x[2] *)
aX_Traj[2, 1] := (mA_Matrix[1, 1] * aX_Traj[1, 1]) + (mA_Matrix[1, 2] * aX_Traj[1, 2]) + (mA_Matrix[1, 3] * aX_Traj[1, 3]) + (mA_Matrix[1, 4] * aX_Traj[1, 4]) + (mA_Matrix[1, 5] * aX_Traj[1, 5]) + (mA_Matrix[1, 6] * aX_Traj[1, 6]) + (mA_Matrix[1, 7] * aX_Traj[1, 7]) + (mA_Matrix[1, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[1, 1]) + (mB_Matrix[1, 2] * aU_Traj[1, 2]) + (mB_Matrix[1, 3] * aU_Traj[1, 3]) + (mB_Matrix[1, 4] * aU_Traj[1, 4]);
aX_Traj[2, 2] := (mA_Matrix[2, 1] * aX_Traj[1, 1]) + (mA_Matrix[2, 2] * aX_Traj[1, 2]) + (mA_Matrix[2, 3] * aX_Traj[1, 3]) + (mA_Matrix[2, 4] * aX_Traj[1, 4]) + (mA_Matrix[2, 5] * aX_Traj[1, 5]) + (mA_Matrix[2, 6] * aX_Traj[1, 6]) + (mA_Matrix[2, 7] * aX_Traj[1, 7]) + (mA_Matrix[2, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[1, 1]) + (mB_Matrix[2, 2] * aU_Traj[1, 2]) + (mB_Matrix[2, 3] * aU_Traj[1, 3]) + (mB_Matrix[2, 4] * aU_Traj[1, 4]);
aX_Traj[2, 3] := (mA_Matrix[3, 1] * aX_Traj[1, 1]) + (mA_Matrix[3, 2] * aX_Traj[1, 2]) + (mA_Matrix[3, 3] * aX_Traj[1, 3]) + (mA_Matrix[3, 4] * aX_Traj[1, 4]) + (mA_Matrix[3, 5] * aX_Traj[1, 5]) + (mA_Matrix[3, 6] * aX_Traj[1, 6]) + (mA_Matrix[3, 7] * aX_Traj[1, 7]) + (mA_Matrix[3, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[1, 1]) + (mB_Matrix[3, 2] * aU_Traj[1, 2]) + (mB_Matrix[3, 3] * aU_Traj[1, 3]) + (mB_Matrix[3, 4] * aU_Traj[1, 4]);
aX_Traj[2, 4] := (mA_Matrix[4, 1] * aX_Traj[1, 1]) + (mA_Matrix[4, 2] * aX_Traj[1, 2]) + (mA_Matrix[4, 3] * aX_Traj[1, 3]) + (mA_Matrix[4, 4] * aX_Traj[1, 4]) + (mA_Matrix[4, 5] * aX_Traj[1, 5]) + (mA_Matrix[4, 6] * aX_Traj[1, 6]) + (mA_Matrix[4, 7] * aX_Traj[1, 7]) + (mA_Matrix[4, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[1, 1]) + (mB_Matrix[4, 2] * aU_Traj[1, 2]) + (mB_Matrix[4, 3] * aU_Traj[1, 3]) + (mB_Matrix[4, 4] * aU_Traj[1, 4]);
aX_Traj[2, 5] := (mA_Matrix[5, 1] * aX_Traj[1, 1]) + (mA_Matrix[5, 2] * aX_Traj[1, 2]) + (mA_Matrix[5, 3] * aX_Traj[1, 3]) + (mA_Matrix[5, 4] * aX_Traj[1, 4]) + (mA_Matrix[5, 5] * aX_Traj[1, 5]) + (mA_Matrix[5, 6] * aX_Traj[1, 6]) + (mA_Matrix[5, 7] * aX_Traj[1, 7]) + (mA_Matrix[5, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[1, 1]) + (mB_Matrix[5, 2] * aU_Traj[1, 2]) + (mB_Matrix[5, 3] * aU_Traj[1, 3]) + (mB_Matrix[5, 4] * aU_Traj[1, 4]);
aX_Traj[2, 6] := (mA_Matrix[6, 1] * aX_Traj[1, 1]) + (mA_Matrix[6, 2] * aX_Traj[1, 2]) + (mA_Matrix[6, 3] * aX_Traj[1, 3]) + (mA_Matrix[6, 4] * aX_Traj[1, 4]) + (mA_Matrix[6, 5] * aX_Traj[1, 5]) + (mA_Matrix[6, 6] * aX_Traj[1, 6]) + (mA_Matrix[6, 7] * aX_Traj[1, 7]) + (mA_Matrix[6, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[1, 1]) + (mB_Matrix[6, 2] * aU_Traj[1, 2]) + (mB_Matrix[6, 3] * aU_Traj[1, 3]) + (mB_Matrix[6, 4] * aU_Traj[1, 4]);
aX_Traj[2, 7] := (mA_Matrix[7, 1] * aX_Traj[1, 1]) + (mA_Matrix[7, 2] * aX_Traj[1, 2]) + (mA_Matrix[7, 3] * aX_Traj[1, 3]) + (mA_Matrix[7, 4] * aX_Traj[1, 4]) + (mA_Matrix[7, 5] * aX_Traj[1, 5]) + (mA_Matrix[7, 6] * aX_Traj[1, 6]) + (mA_Matrix[7, 7] * aX_Traj[1, 7]) + (mA_Matrix[7, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[1, 1]) + (mB_Matrix[7, 2] * aU_Traj[1, 2]) + (mB_Matrix[7, 3] * aU_Traj[1, 3]) + (mB_Matrix[7, 4] * aU_Traj[1, 4]);
aX_Traj[2, 8] := (mA_Matrix[8, 1] * aX_Traj[1, 1]) + (mA_Matrix[8, 2] * aX_Traj[1, 2]) + (mA_Matrix[8, 3] * aX_Traj[1, 3]) + (mA_Matrix[8, 4] * aX_Traj[1, 4]) + (mA_Matrix[8, 5] * aX_Traj[1, 5]) + (mA_Matrix[8, 6] * aX_Traj[1, 6]) + (mA_Matrix[8, 7] * aX_Traj[1, 7]) + (mA_Matrix[8, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[1, 1]) + (mB_Matrix[8, 2] * aU_Traj[1, 2]) + (mB_Matrix[8, 3] * aU_Traj[1, 3]) + (mB_Matrix[8, 4] * aU_Traj[1, 4]);

(* Prediction Horizon Stage k = 2 -> State Vector x[3] *)
aX_Traj[3, 1] := (mA_Matrix[1, 1] * aX_Traj[2, 1]) + (mA_Matrix[1, 2] * aX_Traj[2, 2]) + (mA_Matrix[1, 3] * aX_Traj[2, 3]) + (mA_Matrix[1, 4] * aX_Traj[2, 4]) + (mA_Matrix[1, 5] * aX_Traj[2, 5]) + (mA_Matrix[1, 6] * aX_Traj[2, 6]) + (mA_Matrix[1, 7] * aX_Traj[2, 7]) + (mA_Matrix[1, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[2, 1]) + (mB_Matrix[1, 2] * aU_Traj[2, 2]) + (mB_Matrix[1, 3] * aU_Traj[2, 3]) + (mB_Matrix[1, 4] * aU_Traj[2, 4]);
aX_Traj[3, 2] := (mA_Matrix[2, 1] * aX_Traj[2, 1]) + (mA_Matrix[2, 2] * aX_Traj[2, 2]) + (mA_Matrix[2, 3] * aX_Traj[2, 3]) + (mA_Matrix[2, 4] * aX_Traj[2, 4]) + (mA_Matrix[2, 5] * aX_Traj[2, 5]) + (mA_Matrix[2, 6] * aX_Traj[2, 6]) + (mA_Matrix[2, 7] * aX_Traj[2, 7]) + (mA_Matrix[2, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[2, 1]) + (mB_Matrix[2, 2] * aU_Traj[2, 2]) + (mB_Matrix[2, 3] * aU_Traj[2, 3]) + (mB_Matrix[2, 4] * aU_Traj[2, 4]);
aX_Traj[3, 3] := (mA_Matrix[3, 1] * aX_Traj[2, 1]) + (mA_Matrix[3, 2] * aX_Traj[2, 2]) + (mA_Matrix[3, 3] * aX_Traj[2, 3]) + (mA_Matrix[3, 4] * aX_Traj[2, 4]) + (mA_Matrix[3, 5] * aX_Traj[2, 5]) + (mA_Matrix[3, 6] * aX_Traj[2, 6]) + (mA_Matrix[3, 7] * aX_Traj[2, 7]) + (mA_Matrix[3, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[2, 1]) + (mB_Matrix[3, 2] * aU_Traj[2, 2]) + (mB_Matrix[3, 3] * aU_Traj[2, 3]) + (mB_Matrix[3, 4] * aU_Traj[2, 4]);
aX_Traj[3, 4] := (mA_Matrix[4, 1] * aX_Traj[2, 1]) + (mA_Matrix[4, 2] * aX_Traj[2, 2]) + (mA_Matrix[4, 3] * aX_Traj[2, 3]) + (mA_Matrix[4, 4] * aX_Traj[2, 4]) + (mA_Matrix[4, 5] * aX_Traj[2, 5]) + (mA_Matrix[4, 6] * aX_Traj[2, 6]) + (mA_Matrix[4, 7] * aX_Traj[2, 7]) + (mA_Matrix[4, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[2, 1]) + (mB_Matrix[4, 2] * aU_Traj[2, 2]) + (mB_Matrix[4, 3] * aU_Traj[2, 3]) + (mB_Matrix[4, 4] * aU_Traj[2, 4]);
aX_Traj[3, 5] := (mA_Matrix[5, 1] * aX_Traj[2, 1]) + (mA_Matrix[5, 2] * aX_Traj[2, 2]) + (mA_Matrix[5, 3] * aX_Traj[2, 3]) + (mA_Matrix[5, 4] * aX_Traj[2, 4]) + (mA_Matrix[5, 5] * aX_Traj[2, 5]) + (mA_Matrix[5, 6] * aX_Traj[2, 6]) + (mA_Matrix[5, 7] * aX_Traj[2, 7]) + (mA_Matrix[5, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[2, 1]) + (mB_Matrix[5, 2] * aU_Traj[2, 2]) + (mB_Matrix[5, 3] * aU_Traj[2, 3]) + (mB_Matrix[5, 4] * aU_Traj[2, 4]);
aX_Traj[3, 6] := (mA_Matrix[6, 1] * aX_Traj[2, 1]) + (mA_Matrix[6, 2] * aX_Traj[2, 2]) + (mA_Matrix[6, 3] * aX_Traj[2, 3]) + (mA_Matrix[6, 4] * aX_Traj[2, 4]) + (mA_Matrix[6, 5] * aX_Traj[2, 5]) + (mA_Matrix[6, 6] * aX_Traj[2, 6]) + (mA_Matrix[6, 7] * aX_Traj[2, 7]) + (mA_Matrix[6, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[2, 1]) + (mB_Matrix[6, 2] * aU_Traj[2, 2]) + (mB_Matrix[6, 3] * aU_Traj[2, 3]) + (mB_Matrix[6, 4] * aU_Traj[2, 4]);
aX_Traj[3, 7] := (mA_Matrix[7, 1] * aX_Traj[2, 1]) + (mA_Matrix[7, 2] * aX_Traj[2, 2]) + (mA_Matrix[7, 3] * aX_Traj[2, 3]) + (mA_Matrix[7, 4] * aX_Traj[2, 4]) + (mA_Matrix[7, 5] * aX_Traj[2, 5]) + (mA_Matrix[7, 6] * aX_Traj[2, 6]) + (mA_Matrix[7, 7] * aX_Traj[2, 7]) + (mA_Matrix[7, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[2, 1]) + (mB_Matrix[7, 2] * aU_Traj[2, 2]) + (mB_Matrix[7, 3] * aU_Traj[2, 3]) + (mB_Matrix[7, 4] * aU_Traj[2, 4]);
aX_Traj[3, 8] := (mA_Matrix[8, 1] * aX_Traj[2, 1]) + (mA_Matrix[8, 2] * aX_Traj[2, 2]) + (mA_Matrix[8, 3] * aX_Traj[2, 3]) + (mA_Matrix[8, 4] * aX_Traj[2, 4]) + (mA_Matrix[8, 5] * aX_Traj[2, 5]) + (mA_Matrix[8, 6] * aX_Traj[2, 6]) + (mA_Matrix[8, 7] * aX_Traj[2, 7]) + (mA_Matrix[8, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[2, 1]) + (mB_Matrix[8, 2] * aU_Traj[2, 2]) + (mB_Matrix[8, 3] * aU_Traj[2, 3]) + (mB_Matrix[8, 4] * aU_Traj[2, 4]);

(* Prediction Horizon Stage k = 3 -> State Vector x[4] *)
aX_Traj[4, 1] := (mA_Matrix[1, 1] * aX_Traj[3, 1]) + (mA_Matrix[1, 2] * aX_Traj[3, 2]) + (mA_Matrix[1, 3] * aX_Traj[3, 3]) + (mA_Matrix[1, 4] * aX_Traj[3, 4]) + (mA_Matrix[1, 5] * aX_Traj[3, 5]) + (mA_Matrix[1, 6] * aX_Traj[3, 6]) + (mA_Matrix[1, 7] * aX_Traj[3, 7]) + (mA_Matrix[1, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[3, 1]) + (mB_Matrix[1, 2] * aU_Traj[3, 2]) + (mB_Matrix[1, 3] * aU_Traj[3, 3]) + (mB_Matrix[1, 4] * aU_Traj[3, 4]);
aX_Traj[4, 2] := (mA_Matrix[2, 1] * aX_Traj[3, 1]) + (mA_Matrix[2, 2] * aX_Traj[3, 2]) + (mA_Matrix[2, 3] * aX_Traj[3, 3]) + (mA_Matrix[2, 4] * aX_Traj[3, 4]) + (mA_Matrix[2, 5] * aX_Traj[3, 5]) + (mA_Matrix[2, 6] * aX_Traj[3, 6]) + (mA_Matrix[2, 7] * aX_Traj[3, 7]) + (mA_Matrix[2, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[3, 1]) + (mB_Matrix[2, 2] * aU_Traj[3, 2]) + (mB_Matrix[2, 3] * aU_Traj[3, 3]) + (mB_Matrix[2, 4] * aU_Traj[3, 4]);
aX_Traj[4, 3] := (mA_Matrix[3, 1] * aX_Traj[3, 1]) + (mA_Matrix[3, 2] * aX_Traj[3, 2]) + (mA_Matrix[3, 3] * aX_Traj[3, 3]) + (mA_Matrix[3, 4] * aX_Traj[3, 4]) + (mA_Matrix[3, 5] * aX_Traj[3, 5]) + (mA_Matrix[3, 6] * aX_Traj[3, 6]) + (mA_Matrix[3, 7] * aX_Traj[3, 7]) + (mA_Matrix[3, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[3, 1]) + (mB_Matrix[3, 2] * aU_Traj[3, 2]) + (mB_Matrix[3, 3] * aU_Traj[3, 3]) + (mB_Matrix[3, 4] * aU_Traj[3, 4]);
aX_Traj[4, 4] := (mA_Matrix[4, 1] * aX_Traj[3, 1]) + (mA_Matrix[4, 2] * aX_Traj[3, 2]) + (mA_Matrix[4, 3] * aX_Traj[3, 3]) + (mA_Matrix[4, 4] * aX_Traj[3, 4]) + (mA_Matrix[4, 5] * aX_Traj[3, 5]) + (mA_Matrix[4, 6] * aX_Traj[3, 6]) + (mA_Matrix[4, 7] * aX_Traj[3, 7]) + (mA_Matrix[4, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[3, 1]) + (mB_Matrix[4, 2] * aU_Traj[3, 2]) + (mB_Matrix[4, 3] * aU_Traj[3, 3]) + (mB_Matrix[4, 4] * aU_Traj[3, 4]);
aX_Traj[4, 5] := (mA_Matrix[5, 1] * aX_Traj[3, 1]) + (mA_Matrix[5, 2] * aX_Traj[3, 2]) + (mA_Matrix[5, 3] * aX_Traj[3, 3]) + (mA_Matrix[5, 4] * aX_Traj[3, 4]) + (mA_Matrix[5, 5] * aX_Traj[3, 5]) + (mA_Matrix[5, 6] * aX_Traj[3, 6]) + (mA_Matrix[5, 7] * aX_Traj[3, 7]) + (mA_Matrix[5, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[3, 1]) + (mB_Matrix[5, 2] * aU_Traj[3, 2]) + (mB_Matrix[5, 3] * aU_Traj[3, 3]) + (mB_Matrix[5, 4] * aU_Traj[3, 4]);
aX_Traj[4, 6] := (mA_Matrix[6, 1] * aX_Traj[3, 1]) + (mA_Matrix[6, 2] * aX_Traj[3, 2]) + (mA_Matrix[6, 3] * aX_Traj[3, 3]) + (mA_Matrix[6, 4] * aX_Traj[3, 4]) + (mA_Matrix[6, 5] * aX_Traj[3, 5]) + (mA_Matrix[6, 6] * aX_Traj[3, 6]) + (mA_Matrix[6, 7] * aX_Traj[3, 7]) + (mA_Matrix[6, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[3, 1]) + (mB_Matrix[6, 2] * aU_Traj[3, 2]) + (mB_Matrix[6, 3] * aU_Traj[3, 3]) + (mB_Matrix[6, 4] * aU_Traj[3, 4]);
aX_Traj[4, 7] := (mA_Matrix[7, 1] * aX_Traj[3, 1]) + (mA_Matrix[7, 2] * aX_Traj[3, 2]) + (mA_Matrix[7, 3] * aX_Traj[3, 3]) + (mA_Matrix[7, 4] * aX_Traj[3, 4]) + (mA_Matrix[7, 5] * aX_Traj[3, 5]) + (mA_Matrix[7, 6] * aX_Traj[3, 6]) + (mA_Matrix[7, 7] * aX_Traj[3, 7]) + (mA_Matrix[7, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[3, 1]) + (mB_Matrix[7, 2] * aU_Traj[3, 2]) + (mB_Matrix[7, 3] * aU_Traj[3, 3]) + (mB_Matrix[7, 4] * aU_Traj[3, 4]);
aX_Traj[4, 8] := (mA_Matrix[8, 1] * aX_Traj[3, 1]) + (mA_Matrix[8, 2] * aX_Traj[3, 2]) + (mA_Matrix[8, 3] * aX_Traj[3, 3]) + (mA_Matrix[8, 4] * aX_Traj[3, 4]) + (mA_Matrix[8, 5] * aX_Traj[3, 5]) + (mA_Matrix[8, 6] * aX_Traj[3, 6]) + (mA_Matrix[8, 7] * aX_Traj[3, 7]) + (mA_Matrix[8, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[3, 1]) + (mB_Matrix[8, 2] * aU_Traj[3, 2]) + (mB_Matrix[8, 3] * aU_Traj[3, 3]) + (mB_Matrix[8, 4] * aU_Traj[3, 4]);

(* Prediction Horizon Stage k = 4 -> State Vector x[5] *)
aX_Traj[5, 1] := (mA_Matrix[1, 1] * aX_Traj[4, 1]) + (mA_Matrix[1, 2] * aX_Traj[4, 2]) + (mA_Matrix[1, 3] * aX_Traj[4, 3]) + (mA_Matrix[1, 4] * aX_Traj[4, 4]) + (mA_Matrix[1, 5] * aX_Traj[4, 5]) + (mA_Matrix[1, 6] * aX_Traj[4, 6]) + (mA_Matrix[1, 7] * aX_Traj[4, 7]) + (mA_Matrix[1, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[4, 1]) + (mB_Matrix[1, 2] * aU_Traj[4, 2]) + (mB_Matrix[1, 3] * aU_Traj[4, 3]) + (mB_Matrix[1, 4] * aU_Traj[4, 4]);
aX_Traj[5, 2] := (mA_Matrix[2, 1] * aX_Traj[4, 1]) + (mA_Matrix[2, 2] * aX_Traj[4, 2]) + (mA_Matrix[2, 3] * aX_Traj[4, 3]) + (mA_Matrix[2, 4] * aX_Traj[4, 4]) + (mA_Matrix[2, 5] * aX_Traj[4, 5]) + (mA_Matrix[2, 6] * aX_Traj[4, 6]) + (mA_Matrix[2, 7] * aX_Traj[4, 7]) + (mA_Matrix[2, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[4, 1]) + (mB_Matrix[2, 2] * aU_Traj[4, 2]) + (mB_Matrix[2, 3] * aU_Traj[4, 3]) + (mB_Matrix[2, 4] * aU_Traj[4, 4]);
aX_Traj[5, 3] := (mA_Matrix[3, 1] * aX_Traj[4, 1]) + (mA_Matrix[3, 2] * aX_Traj[4, 2]) + (mA_Matrix[3, 3] * aX_Traj[4, 3]) + (mA_Matrix[3, 4] * aX_Traj[4, 4]) + (mA_Matrix[3, 5] * aX_Traj[4, 5]) + (mA_Matrix[3, 6] * aX_Traj[4, 6]) + (mA_Matrix[3, 7] * aX_Traj[4, 7]) + (mA_Matrix[3, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[4, 1]) + (mB_Matrix[3, 2] * aU_Traj[4, 2]) + (mB_Matrix[3, 3] * aU_Traj[4, 3]) + (mB_Matrix[3, 4] * aU_Traj[4, 4]);
aX_Traj[5, 4] := (mA_Matrix[4, 1] * aX_Traj[4, 1]) + (mA_Matrix[4, 2] * aX_Traj[4, 2]) + (mA_Matrix[4, 3] * aX_Traj[4, 3]) + (mA_Matrix[4, 4] * aX_Traj[4, 4]) + (mA_Matrix[4, 5] * aX_Traj[4, 5]) + (mA_Matrix[4, 6] * aX_Traj[4, 6]) + (mA_Matrix[4, 7] * aX_Traj[4, 7]) + (mA_Matrix[4, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[4, 1]) + (mB_Matrix[4, 2] * aU_Traj[4, 2]) + (mB_Matrix[4, 3] * aU_Traj[4, 3]) + (mB_Matrix[4, 4] * aU_Traj[4, 4]);
aX_Traj[5, 5] := (mA_Matrix[5, 1] * aX_Traj[4, 1]) + (mA_Matrix[5, 2] * aX_Traj[4, 2]) + (mA_Matrix[5, 3] * aX_Traj[4, 3]) + (mA_Matrix[5, 4] * aX_Traj[4, 4]) + (mA_Matrix[5, 5] * aX_Traj[4, 5]) + (mA_Matrix[5, 6] * aX_Traj[4, 6]) + (mA_Matrix[5, 7] * aX_Traj[4, 7]) + (mA_Matrix[5, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[4, 1]) + (mB_Matrix[5, 2] * aU_Traj[4, 2]) + (mB_Matrix[5, 3] * aU_Traj[4, 3]) + (mB_Matrix[5, 4] * aU_Traj[4, 4]);
aX_Traj[5, 6] := (mA_Matrix[6, 1] * aX_Traj[4, 1]) + (mA_Matrix[6, 2] * aX_Traj[4, 2]) + (mA_Matrix[6, 3] * aX_Traj[4, 3]) + (mA_Matrix[6, 4] * aX_Traj[4, 4]) + (mA_Matrix[6, 5] * aX_Traj[4, 5]) + (mA_Matrix[6, 6] * aX_Traj[4, 6]) + (mA_Matrix[6, 7] * aX_Traj[4, 7]) + (mA_Matrix[6, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[4, 1]) + (mB_Matrix[6, 2] * aU_Traj[4, 2]) + (mB_Matrix[6, 3] * aU_Traj[4, 3]) + (mB_Matrix[6, 4] * aU_Traj[4, 4]);
aX_Traj[5, 7] := (mA_Matrix[7, 1] * aX_Traj[4, 1]) + (mA_Matrix[7, 2] * aX_Traj[4, 2]) + (mA_Matrix[7, 3] * aX_Traj[4, 3]) + (mA_Matrix[7, 4] * aX_Traj[4, 4]) + (mA_Matrix[7, 5] * aX_Traj[4, 5]) + (mA_Matrix[7, 6] * aX_Traj[4, 6]) + (mA_Matrix[7, 7] * aX_Traj[4, 7]) + (mA_Matrix[7, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[4, 1]) + (mB_Matrix[7, 2] * aU_Traj[4, 2]) + (mB_Matrix[7, 3] * aU_Traj[4, 3]) + (mB_Matrix[7, 4] * aU_Traj[4, 4]);
aX_Traj[5, 8] := (mA_Matrix[8, 1] * aX_Traj[4, 1]) + (mA_Matrix[8, 2] * aX_Traj[4, 2]) + (mA_Matrix[8, 3] * aX_Traj[4, 3]) + (mA_Matrix[8, 4] * aX_Traj[4, 4]) + (mA_Matrix[8, 5] * aX_Traj[4, 5]) + (mA_Matrix[8, 6] * aX_Traj[4, 6]) + (mA_Matrix[8, 7] * aX_Traj[4, 7]) + (mA_Matrix[8, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[4, 1]) + (mB_Matrix[8, 2] * aU_Traj[4, 2]) + (mB_Matrix[8, 3] * aU_Traj[4, 3]) + (mB_Matrix[8, 4] * aU_Traj[4, 4]);

(* Prediction Horizon Stage k = 5 -> State Vector x[6] *)
aX_Traj[6, 1] := (mA_Matrix[1, 1] * aX_Traj[5, 1]) + (mA_Matrix[1, 2] * aX_Traj[5, 2]) + (mA_Matrix[1, 3] * aX_Traj[5, 3]) + (mA_Matrix[1, 4] * aX_Traj[5, 4]) + (mA_Matrix[1, 5] * aX_Traj[5, 5]) + (mA_Matrix[1, 6] * aX_Traj[5, 6]) + (mA_Matrix[1, 7] * aX_Traj[5, 7]) + (mA_Matrix[1, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[5, 1]) + (mB_Matrix[1, 2] * aU_Traj[5, 2]) + (mB_Matrix[1, 3] * aU_Traj[5, 3]) + (mB_Matrix[1, 4] * aU_Traj[5, 4]);
aX_Traj[6, 2] := (mA_Matrix[2, 1] * aX_Traj[5, 1]) + (mA_Matrix[2, 2] * aX_Traj[5, 2]) + (mA_Matrix[2, 3] * aX_Traj[5, 3]) + (mA_Matrix[2, 4] * aX_Traj[5, 4]) + (mA_Matrix[2, 5] * aX_Traj[5, 5]) + (mA_Matrix[2, 6] * aX_Traj[5, 6]) + (mA_Matrix[2, 7] * aX_Traj[5, 7]) + (mA_Matrix[2, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[5, 1]) + (mB_Matrix[2, 2] * aU_Traj[5, 2]) + (mB_Matrix[2, 3] * aU_Traj[5, 3]) + (mB_Matrix[2, 4] * aU_Traj[5, 4]);
aX_Traj[6, 3] := (mA_Matrix[3, 1] * aX_Traj[5, 1]) + (mA_Matrix[3, 2] * aX_Traj[5, 2]) + (mA_Matrix[3, 3] * aX_Traj[5, 3]) + (mA_Matrix[3, 4] * aX_Traj[5, 4]) + (mA_Matrix[3, 5] * aX_Traj[5, 5]) + (mA_Matrix[3, 6] * aX_Traj[5, 6]) + (mA_Matrix[3, 7] * aX_Traj[5, 7]) + (mA_Matrix[3, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[5, 1]) + (mB_Matrix[3, 2] * aU_Traj[5, 2]) + (mB_Matrix[3, 3] * aU_Traj[5, 3]) + (mB_Matrix[3, 4] * aU_Traj[5, 4]);
aX_Traj[6, 4] := (mA_Matrix[4, 1] * aX_Traj[5, 1]) + (mA_Matrix[4, 2] * aX_Traj[5, 2]) + (mA_Matrix[4, 3] * aX_Traj[5, 3]) + (mA_Matrix[4, 4] * aX_Traj[5, 4]) + (mA_Matrix[4, 5] * aX_Traj[5, 5]) + (mA_Matrix[4, 6] * aX_Traj[5, 6]) + (mA_Matrix[4, 7] * aX_Traj[5, 7]) + (mA_Matrix[4, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[5, 1]) + (mB_Matrix[4, 2] * aU_Traj[5, 2]) + (mB_Matrix[4, 3] * aU_Traj[5, 3]) + (mB_Matrix[4, 4] * aU_Traj[5, 4]);
aX_Traj[6, 5] := (mA_Matrix[5, 1] * aX_Traj[5, 1]) + (mA_Matrix[5, 2] * aX_Traj[5, 2]) + (mA_Matrix[5, 3] * aX_Traj[5, 3]) + (mA_Matrix[5, 4] * aX_Traj[5, 4]) + (mA_Matrix[5, 5] * aX_Traj[5, 5]) + (mA_Matrix[5, 6] * aX_Traj[5, 6]) + (mA_Matrix[5, 7] * aX_Traj[5, 7]) + (mA_Matrix[5, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[5, 1]) + (mB_Matrix[5, 2] * aU_Traj[5, 2]) + (mB_Matrix[5, 3] * aU_Traj[5, 3]) + (mB_Matrix[5, 4] * aU_Traj[5, 4]);
aX_Traj[6, 6] := (mA_Matrix[6, 1] * aX_Traj[5, 1]) + (mA_Matrix[6, 2] * aX_Traj[5, 2]) + (mA_Matrix[6, 3] * aX_Traj[5, 3]) + (mA_Matrix[6, 4] * aX_Traj[5, 4]) + (mA_Matrix[6, 5] * aX_Traj[5, 5]) + (mA_Matrix[6, 6] * aX_Traj[5, 6]) + (mA_Matrix[6, 7] * aX_Traj[5, 7]) + (mA_Matrix[6, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[5, 1]) + (mB_Matrix[6, 2] * aU_Traj[5, 2]) + (mB_Matrix[6, 3] * aU_Traj[5, 3]) + (mB_Matrix[6, 4] * aU_Traj[5, 4]);
aX_Traj[6, 7] := (mA_Matrix[7, 1] * aX_Traj[5, 1]) + (mA_Matrix[7, 2] * aX_Traj[5, 2]) + (mA_Matrix[7, 3] * aX_Traj[5, 3]) + (mA_Matrix[7, 4] * aX_Traj[5, 4]) + (mA_Matrix[7, 5] * aX_Traj[5, 5]) + (mA_Matrix[7, 6] * aX_Traj[5, 6]) + (mA_Matrix[7, 7] * aX_Traj[5, 7]) + (mA_Matrix[7, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[5, 1]) + (mB_Matrix[7, 2] * aU_Traj[5, 2]) + (mB_Matrix[7, 3] * aU_Traj[5, 3]) + (mB_Matrix[7, 4] * aU_Traj[5, 4]);
aX_Traj[6, 8] := (mA_Matrix[8, 1] * aX_Traj[5, 1]) + (mA_Matrix[8, 2] * aX_Traj[5, 2]) + (mA_Matrix[8, 3] * aX_Traj[5, 3]) + (mA_Matrix[8, 4] * aX_Traj[5, 4]) + (mA_Matrix[8, 5] * aX_Traj[5, 5]) + (mA_Matrix[8, 6] * aX_Traj[5, 6]) + (mA_Matrix[8, 7] * aX_Traj[5, 7]) + (mA_Matrix[8, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[5, 1]) + (mB_Matrix[8, 2] * aU_Traj[5, 2]) + (mB_Matrix[8, 3] * aU_Traj[5, 3]) + (mB_Matrix[8, 4] * aU_Traj[5, 4]);

(* Prediction Horizon Stage k = 6 -> State Vector x[7] *)
aX_Traj[7, 1] := (mA_Matrix[1, 1] * aX_Traj[6, 1]) + (mA_Matrix[1, 2] * aX_Traj[6, 2]) + (mA_Matrix[1, 3] * aX_Traj[6, 3]) + (mA_Matrix[1, 4] * aX_Traj[6, 4]) + (mA_Matrix[1, 5] * aX_Traj[6, 5]) + (mA_Matrix[1, 6] * aX_Traj[6, 6]) + (mA_Matrix[1, 7] * aX_Traj[6, 7]) + (mA_Matrix[1, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[6, 1]) + (mB_Matrix[1, 2] * aU_Traj[6, 2]) + (mB_Matrix[1, 3] * aU_Traj[6, 3]) + (mB_Matrix[1, 4] * aU_Traj[6, 4]);
aX_Traj[7, 2] := (mA_Matrix[2, 1] * aX_Traj[6, 1]) + (mA_Matrix[2, 2] * aX_Traj[6, 2]) + (mA_Matrix[2, 3] * aX_Traj[6, 3]) + (mA_Matrix[2, 4] * aX_Traj[6, 4]) + (mA_Matrix[2, 5] * aX_Traj[6, 5]) + (mA_Matrix[2, 6] * aX_Traj[6, 6]) + (mA_Matrix[2, 7] * aX_Traj[6, 7]) + (mA_Matrix[2, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[6, 1]) + (mB_Matrix[2, 2] * aU_Traj[6, 2]) + (mB_Matrix[2, 3] * aU_Traj[6, 3]) + (mB_Matrix[2, 4] * aU_Traj[6, 4]);
aX_Traj[7, 3] := (mA_Matrix[3, 1] * aX_Traj[6, 1]) + (mA_Matrix[3, 2] * aX_Traj[6, 2]) + (mA_Matrix[3, 3] * aX_Traj[6, 3]) + (mA_Matrix[3, 4] * aX_Traj[6, 4]) + (mA_Matrix[3, 5] * aX_Traj[6, 5]) + (mA_Matrix[3, 6] * aX_Traj[6, 6]) + (mA_Matrix[3, 7] * aX_Traj[6, 7]) + (mA_Matrix[3, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[6, 1]) + (mB_Matrix[3, 2] * aU_Traj[6, 2]) + (mB_Matrix[3, 3] * aU_Traj[6, 3]) + (mB_Matrix[3, 4] * aU_Traj[6, 4]);
aX_Traj[7, 4] := (mA_Matrix[4, 1] * aX_Traj[6, 1]) + (mA_Matrix[4, 2] * aX_Traj[6, 2]) + (mA_Matrix[4, 3] * aX_Traj[6, 3]) + (mA_Matrix[4, 4] * aX_Traj[6, 4]) + (mA_Matrix[4, 5] * aX_Traj[6, 5]) + (mA_Matrix[4, 6] * aX_Traj[6, 6]) + (mA_Matrix[4, 7] * aX_Traj[6, 7]) + (mA_Matrix[4, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[6, 1]) + (mB_Matrix[4, 2] * aU_Traj[6, 2]) + (mB_Matrix[4, 3] * aU_Traj[6, 3]) + (mB_Matrix[4, 4] * aU_Traj[6, 4]);
aX_Traj[7, 5] := (mA_Matrix[5, 1] * aX_Traj[6, 1]) + (mA_Matrix[5, 2] * aX_Traj[6, 2]) + (mA_Matrix[5, 3] * aX_Traj[6, 3]) + (mA_Matrix[5, 4] * aX_Traj[6, 4]) + (mA_Matrix[5, 5] * aX_Traj[6, 5]) + (mA_Matrix[5, 6] * aX_Traj[6, 6]) + (mA_Matrix[5, 7] * aX_Traj[6, 7]) + (mA_Matrix[5, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[6, 1]) + (mB_Matrix[5, 2] * aU_Traj[6, 2]) + (mB_Matrix[5, 3] * aU_Traj[6, 3]) + (mB_Matrix[5, 4] * aU_Traj[6, 4]);
aX_Traj[7, 6] := (mA_Matrix[6, 1] * aX_Traj[6, 1]) + (mA_Matrix[6, 2] * aX_Traj[6, 2]) + (mA_Matrix[6, 3] * aX_Traj[6, 3]) + (mA_Matrix[6, 4] * aX_Traj[6, 4]) + (mA_Matrix[6, 5] * aX_Traj[6, 5]) + (mA_Matrix[6, 6] * aX_Traj[6, 6]) + (mA_Matrix[6, 7] * aX_Traj[6, 7]) + (mA_Matrix[6, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[6, 1]) + (mB_Matrix[6, 2] * aU_Traj[6, 2]) + (mB_Matrix[6, 3] * aU_Traj[6, 3]) + (mB_Matrix[6, 4] * aU_Traj[6, 4]);
aX_Traj[7, 7] := (mA_Matrix[7, 1] * aX_Traj[6, 1]) + (mA_Matrix[7, 2] * aX_Traj[6, 2]) + (mA_Matrix[7, 3] * aX_Traj[6, 3]) + (mA_Matrix[7, 4] * aX_Traj[6, 4]) + (mA_Matrix[7, 5] * aX_Traj[6, 5]) + (mA_Matrix[7, 6] * aX_Traj[6, 6]) + (mA_Matrix[7, 7] * aX_Traj[6, 7]) + (mA_Matrix[7, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[6, 1]) + (mB_Matrix[7, 2] * aU_Traj[6, 2]) + (mB_Matrix[7, 3] * aU_Traj[6, 3]) + (mB_Matrix[7, 4] * aU_Traj[6, 4]);
aX_Traj[7, 8] := (mA_Matrix[8, 1] * aX_Traj[6, 1]) + (mA_Matrix[8, 2] * aX_Traj[6, 2]) + (mA_Matrix[8, 3] * aX_Traj[6, 3]) + (mA_Matrix[8, 4] * aX_Traj[6, 4]) + (mA_Matrix[8, 5] * aX_Traj[6, 5]) + (mA_Matrix[8, 6] * aX_Traj[6, 6]) + (mA_Matrix[8, 7] * aX_Traj[6, 7]) + (mA_Matrix[8, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[6, 1]) + (mB_Matrix[8, 2] * aU_Traj[6, 2]) + (mB_Matrix[8, 3] * aU_Traj[6, 3]) + (mB_Matrix[8, 4] * aU_Traj[6, 4]);

(* Prediction Horizon Stage k = 7 -> State Vector x[8] *)
aX_Traj[8, 1] := (mA_Matrix[1, 1] * aX_Traj[7, 1]) + (mA_Matrix[1, 2] * aX_Traj[7, 2]) + (mA_Matrix[1, 3] * aX_Traj[7, 3]) + (mA_Matrix[1, 4] * aX_Traj[7, 4]) + (mA_Matrix[1, 5] * aX_Traj[7, 5]) + (mA_Matrix[1, 6] * aX_Traj[7, 6]) + (mA_Matrix[1, 7] * aX_Traj[7, 7]) + (mA_Matrix[1, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[7, 1]) + (mB_Matrix[1, 2] * aU_Traj[7, 2]) + (mB_Matrix[1, 3] * aU_Traj[7, 3]) + (mB_Matrix[1, 4] * aU_Traj[7, 4]);
aX_Traj[8, 2] := (mA_Matrix[2, 1] * aX_Traj[7, 1]) + (mA_Matrix[2, 2] * aX_Traj[7, 2]) + (mA_Matrix[2, 3] * aX_Traj[7, 3]) + (mA_Matrix[2, 4] * aX_Traj[7, 4]) + (mA_Matrix[2, 5] * aX_Traj[7, 5]) + (mA_Matrix[2, 6] * aX_Traj[7, 6]) + (mA_Matrix[2, 7] * aX_Traj[7, 7]) + (mA_Matrix[2, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[7, 1]) + (mB_Matrix[2, 2] * aU_Traj[7, 2]) + (mB_Matrix[2, 3] * aU_Traj[7, 3]) + (mB_Matrix[2, 4] * aU_Traj[7, 4]);
aX_Traj[8, 3] := (mA_Matrix[3, 1] * aX_Traj[7, 1]) + (mA_Matrix[3, 2] * aX_Traj[7, 2]) + (mA_Matrix[3, 3] * aX_Traj[7, 3]) + (mA_Matrix[3, 4] * aX_Traj[7, 4]) + (mA_Matrix[3, 5] * aX_Traj[7, 5]) + (mA_Matrix[3, 6] * aX_Traj[7, 6]) + (mA_Matrix[3, 7] * aX_Traj[7, 7]) + (mA_Matrix[3, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[7, 1]) + (mB_Matrix[3, 2] * aU_Traj[7, 2]) + (mB_Matrix[3, 3] * aU_Traj[7, 3]) + (mB_Matrix[3, 4] * aU_Traj[7, 4]);
aX_Traj[8, 4] := (mA_Matrix[4, 1] * aX_Traj[7, 1]) + (mA_Matrix[4, 2] * aX_Traj[7, 2]) + (mA_Matrix[4, 3] * aX_Traj[7, 3]) + (mA_Matrix[4, 4] * aX_Traj[7, 4]) + (mA_Matrix[4, 5] * aX_Traj[7, 5]) + (mA_Matrix[4, 6] * aX_Traj[7, 6]) + (mA_Matrix[4, 7] * aX_Traj[7, 7]) + (mA_Matrix[4, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[7, 1]) + (mB_Matrix[4, 2] * aU_Traj[7, 2]) + (mB_Matrix[4, 3] * aU_Traj[7, 3]) + (mB_Matrix[4, 4] * aU_Traj[7, 4]);
aX_Traj[8, 5] := (mA_Matrix[5, 1] * aX_Traj[7, 1]) + (mA_Matrix[5, 2] * aX_Traj[7, 2]) + (mA_Matrix[5, 3] * aX_Traj[7, 3]) + (mA_Matrix[5, 4] * aX_Traj[7, 4]) + (mA_Matrix[5, 5] * aX_Traj[7, 5]) + (mA_Matrix[5, 6] * aX_Traj[7, 6]) + (mA_Matrix[5, 7] * aX_Traj[7, 7]) + (mA_Matrix[5, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[7, 1]) + (mB_Matrix[5, 2] * aU_Traj[7, 2]) + (mB_Matrix[5, 3] * aU_Traj[7, 3]) + (mB_Matrix[5, 4] * aU_Traj[7, 4]);
aX_Traj[8, 6] := (mA_Matrix[6, 1] * aX_Traj[7, 1]) + (mA_Matrix[6, 2] * aX_Traj[7, 2]) + (mA_Matrix[6, 3] * aX_Traj[7, 3]) + (mA_Matrix[6, 4] * aX_Traj[7, 4]) + (mA_Matrix[6, 5] * aX_Traj[7, 5]) + (mA_Matrix[6, 6] * aX_Traj[7, 6]) + (mA_Matrix[6, 7] * aX_Traj[7, 7]) + (mA_Matrix[6, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[7, 1]) + (mB_Matrix[6, 2] * aU_Traj[7, 2]) + (mB_Matrix[6, 3] * aU_Traj[7, 3]) + (mB_Matrix[6, 4] * aU_Traj[7, 4]);
aX_Traj[8, 7] := (mA_Matrix[7, 1] * aX_Traj[7, 1]) + (mA_Matrix[7, 2] * aX_Traj[7, 2]) + (mA_Matrix[7, 3] * aX_Traj[7, 3]) + (mA_Matrix[7, 4] * aX_Traj[7, 4]) + (mA_Matrix[7, 5] * aX_Traj[7, 5]) + (mA_Matrix[7, 6] * aX_Traj[7, 6]) + (mA_Matrix[7, 7] * aX_Traj[7, 7]) + (mA_Matrix[7, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[7, 1]) + (mB_Matrix[7, 2] * aU_Traj[7, 2]) + (mB_Matrix[7, 3] * aU_Traj[7, 3]) + (mB_Matrix[7, 4] * aU_Traj[7, 4]);
aX_Traj[8, 8] := (mA_Matrix[8, 1] * aX_Traj[7, 1]) + (mA_Matrix[8, 2] * aX_Traj[7, 2]) + (mA_Matrix[8, 3] * aX_Traj[7, 3]) + (mA_Matrix[8, 4] * aX_Traj[7, 4]) + (mA_Matrix[8, 5] * aX_Traj[7, 5]) + (mA_Matrix[8, 6] * aX_Traj[7, 6]) + (mA_Matrix[8, 7] * aX_Traj[7, 7]) + (mA_Matrix[8, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[7, 1]) + (mB_Matrix[8, 2] * aU_Traj[7, 2]) + (mB_Matrix[8, 3] * aU_Traj[7, 3]) + (mB_Matrix[8, 4] * aU_Traj[7, 4]);

(* --- STEP 1.2: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda = P*(x_8 - x_ref)) --- *)
aLambda_Costate[8, 1] := (mP_TerminalWeight[1, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[1, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[1, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[1, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[1, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[1, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[1, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[1, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 2] := (mP_TerminalWeight[2, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[2, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[2, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[2, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[2, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[2, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[2, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[2, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 3] := (mP_TerminalWeight[3, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[3, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[3, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[3, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[3, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[3, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[3, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[3, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 4] := (mP_TerminalWeight[4, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[4, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[4, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[4, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[4, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[4, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[4, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[4, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 5] := (mP_TerminalWeight[5, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[5, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[5, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[5, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[5, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[5, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[5, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[5, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 6] := (mP_TerminalWeight[6, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[6, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[6, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[6, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[6, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[6, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[6, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[6, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 7] := (mP_TerminalWeight[7, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[7, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[7, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[7, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[7, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[7, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[7, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[7, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 8] := (mP_TerminalWeight[8, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[8, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[8, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[8, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[8, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[8, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[8, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[8, 8] * (aX_Traj[8, 8] - aX_Reference[8]));

(* --- STEP 1.3: BACKWARD ADJOINT COSTATE RECURSION (k = 7 down to 0) --- *)
(* lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)
(* Adjoint Recursion Stage k = 7: Backward Multiplier lambda[7] *)
aLambda_Costate[7, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[8, 8]);

(* Adjoint Recursion Stage k = 6: Backward Multiplier lambda[6] *)
aLambda_Costate[6, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[7, 8]);

(* Adjoint Recursion Stage k = 5: Backward Multiplier lambda[5] *)
aLambda_Costate[5, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[6, 8]);

(* Adjoint Recursion Stage k = 4: Backward Multiplier lambda[4] *)
aLambda_Costate[4, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[5, 8]);

(* Adjoint Recursion Stage k = 3: Backward Multiplier lambda[3] *)
aLambda_Costate[3, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[4, 8]);

(* Adjoint Recursion Stage k = 2: Backward Multiplier lambda[2] *)
aLambda_Costate[2, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[3, 8]);

(* Adjoint Recursion Stage k = 1: Backward Multiplier lambda[1] *)
aLambda_Costate[1, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[2, 8]);

(* Adjoint Recursion Stage k = 0: Backward Multiplier lambda[0] *)
aLambda_Costate[0, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[1, 8]);

(* --- STEP 1.4: CONTROL COST GRADIENT EVALUATION (k = 0 to 7) --- *)
(* grad_u[k] = R * (u[k] - u_ref) + B^T * lambda[k+1] *)
(* Control Sensitivity Stage k = 0: Actuator Gradient grad_u[0] *)
aGrad_U[0, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[1, 8]);
aGrad_U[0, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[1, 8]);
aGrad_U[0, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[1, 8]);
aGrad_U[0, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[1, 8]);

(* Control Sensitivity Stage k = 1: Actuator Gradient grad_u[1] *)
aGrad_U[1, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[2, 8]);
aGrad_U[1, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[2, 8]);
aGrad_U[1, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[2, 8]);
aGrad_U[1, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[2, 8]);

(* Control Sensitivity Stage k = 2: Actuator Gradient grad_u[2] *)
aGrad_U[2, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[3, 8]);
aGrad_U[2, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[3, 8]);
aGrad_U[2, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[3, 8]);
aGrad_U[2, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[3, 8]);

(* Control Sensitivity Stage k = 3: Actuator Gradient grad_u[3] *)
aGrad_U[3, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[4, 8]);
aGrad_U[3, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[4, 8]);
aGrad_U[3, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[4, 8]);
aGrad_U[3, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[4, 8]);

(* Control Sensitivity Stage k = 4: Actuator Gradient grad_u[4] *)
aGrad_U[4, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[5, 8]);
aGrad_U[4, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[5, 8]);
aGrad_U[4, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[5, 8]);
aGrad_U[4, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[5, 8]);

(* Control Sensitivity Stage k = 5: Actuator Gradient grad_u[5] *)
aGrad_U[5, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[6, 8]);
aGrad_U[5, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[6, 8]);
aGrad_U[5, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[6, 8]);
aGrad_U[5, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[6, 8]);

(* Control Sensitivity Stage k = 6: Actuator Gradient grad_u[6] *)
aGrad_U[6, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[7, 8]);
aGrad_U[6, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[7, 8]);
aGrad_U[6, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[7, 8]);
aGrad_U[6, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[7, 8]);

(* Control Sensitivity Stage k = 7: Actuator Gradient grad_u[7] *)
aGrad_U[7, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[8, 8]);
aGrad_U[7, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[8, 8]);
aGrad_U[7, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[8, 8]);
aGrad_U[7, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[8, 8]);

(* --- STEP 1.5: PROJECTED GRADIENT DESCENT UPDATE & ACTUATOR CLAMPING --- *)
(* Stage k = 0: PGD Step u[0] = u[0] - alpha * grad_u[0] *)
aU_Traj[0, 1] := aU_Traj[0, 1] - (rMPC_AlphaLearningRate * aGrad_U[0, 1]);
IF aU_Traj[0, 1] < rSlideGate_Min_Pct THEN
    aU_Traj[0, 1] := rSlideGate_Min_Pct;
ELSIF aU_Traj[0, 1] > rSlideGate_Max_Pct THEN
    aU_Traj[0, 1] := rSlideGate_Max_Pct;
END_IF;

aU_Traj[0, 2] := aU_Traj[0, 2] - (rMPC_AlphaLearningRate * aGrad_U[0, 2]);
IF aU_Traj[0, 2] < rOsc_Servo_Min_lpm THEN
    aU_Traj[0, 2] := rOsc_Servo_Min_lpm;
ELSIF aU_Traj[0, 2] > rOsc_Servo_Max_lpm THEN
    aU_Traj[0, 2] := rOsc_Servo_Max_lpm;
END_IF;

aU_Traj[0, 3] := aU_Traj[0, 3] - (rMPC_AlphaLearningRate * aGrad_U[0, 3]);
IF aU_Traj[0, 3] < rWaterSpray_Min_lpm THEN
    aU_Traj[0, 3] := rWaterSpray_Min_lpm;
ELSIF aU_Traj[0, 3] > rWaterSpray_Max_lpm THEN
    aU_Traj[0, 3] := rWaterSpray_Max_lpm;
END_IF;

aU_Traj[0, 4] := aU_Traj[0, 4] - (rMPC_AlphaLearningRate * aGrad_U[0, 4]);
IF aU_Traj[0, 4] < rWithdrawal_Speed_Min_m_min THEN
    aU_Traj[0, 4] := rWithdrawal_Speed_Min_m_min;
ELSIF aU_Traj[0, 4] > rWithdrawal_Speed_Max_m_min THEN
    aU_Traj[0, 4] := rWithdrawal_Speed_Max_m_min;
END_IF;

(* Stage k = 1: PGD Step u[1] = u[1] - alpha * grad_u[1] *)
aU_Traj[1, 1] := aU_Traj[1, 1] - (rMPC_AlphaLearningRate * aGrad_U[1, 1]);
IF aU_Traj[1, 1] < rSlideGate_Min_Pct THEN
    aU_Traj[1, 1] := rSlideGate_Min_Pct;
ELSIF aU_Traj[1, 1] > rSlideGate_Max_Pct THEN
    aU_Traj[1, 1] := rSlideGate_Max_Pct;
END_IF;

aU_Traj[1, 2] := aU_Traj[1, 2] - (rMPC_AlphaLearningRate * aGrad_U[1, 2]);
IF aU_Traj[1, 2] < rOsc_Servo_Min_lpm THEN
    aU_Traj[1, 2] := rOsc_Servo_Min_lpm;
ELSIF aU_Traj[1, 2] > rOsc_Servo_Max_lpm THEN
    aU_Traj[1, 2] := rOsc_Servo_Max_lpm;
END_IF;

aU_Traj[1, 3] := aU_Traj[1, 3] - (rMPC_AlphaLearningRate * aGrad_U[1, 3]);
IF aU_Traj[1, 3] < rWaterSpray_Min_lpm THEN
    aU_Traj[1, 3] := rWaterSpray_Min_lpm;
ELSIF aU_Traj[1, 3] > rWaterSpray_Max_lpm THEN
    aU_Traj[1, 3] := rWaterSpray_Max_lpm;
END_IF;

aU_Traj[1, 4] := aU_Traj[1, 4] - (rMPC_AlphaLearningRate * aGrad_U[1, 4]);
IF aU_Traj[1, 4] < rWithdrawal_Speed_Min_m_min THEN
    aU_Traj[1, 4] := rWithdrawal_Speed_Min_m_min;
ELSIF aU_Traj[1, 4] > rWithdrawal_Speed_Max_m_min THEN
    aU_Traj[1, 4] := rWithdrawal_Speed_Max_m_min;
END_IF;

(* Stage k = 2: PGD Step u[2] = u[2] - alpha * grad_u[2] *)
aU_Traj[2, 1] := aU_Traj[2, 1] - (rMPC_AlphaLearningRate * aGrad_U[2, 1]);
IF aU_Traj[2, 1] < rSlideGate_Min_Pct THEN
    aU_Traj[2, 1] := rSlideGate_Min_Pct;
ELSIF aU_Traj[2, 1] > rSlideGate_Max_Pct THEN
    aU_Traj[2, 1] := rSlideGate_Max_Pct;
END_IF;

aU_Traj[2, 2] := aU_Traj[2, 2] - (rMPC_AlphaLearningRate * aGrad_U[2, 2]);
IF aU_Traj[2, 2] < rOsc_Servo_Min_lpm THEN
    aU_Traj[2, 2] := rOsc_Servo_Min_lpm;
ELSIF aU_Traj[2, 2] > rOsc_Servo_Max_lpm THEN
    aU_Traj[2, 2] := rOsc_Servo_Max_lpm;
END_IF;

aU_Traj[2, 3] := aU_Traj[2, 3] - (rMPC_AlphaLearningRate * aGrad_U[2, 3]);
IF aU_Traj[2, 3] < rWaterSpray_Min_lpm THEN
    aU_Traj[2, 3] := rWaterSpray_Min_lpm;
ELSIF aU_Traj[2, 3] > rWaterSpray_Max_lpm THEN
    aU_Traj[2, 3] := rWaterSpray_Max_lpm;
END_IF;

aU_Traj[2, 4] := aU_Traj[2, 4] - (rMPC_AlphaLearningRate * aGrad_U[2, 4]);
IF aU_Traj[2, 4] < rWithdrawal_Speed_Min_m_min THEN
    aU_Traj[2, 4] := rWithdrawal_Speed_Min_m_min;
ELSIF aU_Traj[2, 4] > rWithdrawal_Speed_Max_m_min THEN
    aU_Traj[2, 4] := rWithdrawal_Speed_Max_m_min;
END_IF;

(* Stage k = 3: PGD Step u[3] = u[3] - alpha * grad_u[3] *)
aU_Traj[3, 1] := aU_Traj[3, 1] - (rMPC_AlphaLearningRate * aGrad_U[3, 1]);
IF aU_Traj[3, 1] < rSlideGate_Min_Pct THEN
    aU_Traj[3, 1] := rSlideGate_Min_Pct;
ELSIF aU_Traj[3, 1] > rSlideGate_Max_Pct THEN
    aU_Traj[3, 1] := rSlideGate_Max_Pct;
END_IF;

aU_Traj[3, 2] := aU_Traj[3, 2] - (rMPC_AlphaLearningRate * aGrad_U[3, 2]);
IF aU_Traj[3, 2] < rOsc_Servo_Min_lpm THEN
    aU_Traj[3, 2] := rOsc_Servo_Min_lpm;
ELSIF aU_Traj[3, 2] > rOsc_Servo_Max_lpm THEN
    aU_Traj[3, 2] := rOsc_Servo_Max_lpm;
END_IF;

aU_Traj[3, 3] := aU_Traj[3, 3] - (rMPC_AlphaLearningRate * aGrad_U[3, 3]);
IF aU_Traj[3, 3] < rWaterSpray_Min_lpm THEN
    aU_Traj[3, 3] := rWaterSpray_Min_lpm;
ELSIF aU_Traj[3, 3] > rWaterSpray_Max_lpm THEN
    aU_Traj[3, 3] := rWaterSpray_Max_lpm;
END_IF;

aU_Traj[3, 4] := aU_Traj[3, 4] - (rMPC_AlphaLearningRate * aGrad_U[3, 4]);
IF aU_Traj[3, 4] < rWithdrawal_Speed_Min_m_min THEN
    aU_Traj[3, 4] := rWithdrawal_Speed_Min_m_min;
ELSIF aU_Traj[3, 4] > rWithdrawal_Speed_Max_m_min THEN
    aU_Traj[3, 4] := rWithdrawal_Speed_Max_m_min;
END_IF;

(* Stage k = 4: PGD Step u[4] = u[4] - alpha * grad_u[4] *)
aU_Traj[4, 1] := aU_Traj[4, 1] - (rMPC_AlphaLearningRate * aGrad_U[4, 1]);
IF aU_Traj[4, 1] < rSlideGate_Min_Pct THEN
    aU_Traj[4, 1] := rSlideGate_Min_Pct;
ELSIF aU_Traj[4, 1] > rSlideGate_Max_Pct THEN
    aU_Traj[4, 1] := rSlideGate_Max_Pct;
END_IF;

aU_Traj[4, 2] := aU_Traj[4, 2] - (rMPC_AlphaLearningRate * aGrad_U[4, 2]);
IF aU_Traj[4, 2] < rOsc_Servo_Min_lpm THEN
    aU_Traj[4, 2] := rOsc_Servo_Min_lpm;
ELSIF aU_Traj[4, 2] > rOsc_Servo_Max_lpm THEN
    aU_Traj[4, 2] := rOsc_Servo_Max_lpm;
END_IF;

aU_Traj[4, 3] := aU_Traj[4, 3] - (rMPC_AlphaLearningRate * aGrad_U[4, 3]);
IF aU_Traj[4, 3] < rWaterSpray_Min_lpm THEN
    aU_Traj[4, 3] := rWaterSpray_Min_lpm;
ELSIF aU_Traj[4, 3] > rWaterSpray_Max_lpm THEN
    aU_Traj[4, 3] := rWaterSpray_Max_lpm;
END_IF;

aU_Traj[4, 4] := aU_Traj[4, 4] - (rMPC_AlphaLearningRate * aGrad_U[4, 4]);
IF aU_Traj[4, 4] < rWithdrawal_Speed_Min_m_min THEN
    aU_Traj[4, 4] := rWithdrawal_Speed_Min_m_min;
ELSIF aU_Traj[4, 4] > rWithdrawal_Speed_Max_m_min THEN
    aU_Traj[4, 4] := rWithdrawal_Speed_Max_m_min;
END_IF;

(* Stage k = 5: PGD Step u[5] = u[5] - alpha * grad_u[5] *)
aU_Traj[5, 1] := aU_Traj[5, 1] - (rMPC_AlphaLearningRate * aGrad_U[5, 1]);
IF aU_Traj[5, 1] < rSlideGate_Min_Pct THEN
    aU_Traj[5, 1] := rSlideGate_Min_Pct;
ELSIF aU_Traj[5, 1] > rSlideGate_Max_Pct THEN
    aU_Traj[5, 1] := rSlideGate_Max_Pct;
END_IF;

aU_Traj[5, 2] := aU_Traj[5, 2] - (rMPC_AlphaLearningRate * aGrad_U[5, 2]);
IF aU_Traj[5, 2] < rOsc_Servo_Min_lpm THEN
    aU_Traj[5, 2] := rOsc_Servo_Min_lpm;
ELSIF aU_Traj[5, 2] > rOsc_Servo_Max_lpm THEN
    aU_Traj[5, 2] := rOsc_Servo_Max_lpm;
END_IF;

aU_Traj[5, 3] := aU_Traj[5, 3] - (rMPC_AlphaLearningRate * aGrad_U[5, 3]);
IF aU_Traj[5, 3] < rWaterSpray_Min_lpm THEN
    aU_Traj[5, 3] := rWaterSpray_Min_lpm;
ELSIF aU_Traj[5, 3] > rWaterSpray_Max_lpm THEN
    aU_Traj[5, 3] := rWaterSpray_Max_lpm;
END_IF;

aU_Traj[5, 4] := aU_Traj[5, 4] - (rMPC_AlphaLearningRate * aGrad_U[5, 4]);
IF aU_Traj[5, 4] < rWithdrawal_Speed_Min_m_min THEN
    aU_Traj[5, 4] := rWithdrawal_Speed_Min_m_min;
ELSIF aU_Traj[5, 4] > rWithdrawal_Speed_Max_m_min THEN
    aU_Traj[5, 4] := rWithdrawal_Speed_Max_m_min;
END_IF;

(* Stage k = 6: PGD Step u[6] = u[6] - alpha * grad_u[6] *)
aU_Traj[6, 1] := aU_Traj[6, 1] - (rMPC_AlphaLearningRate * aGrad_U[6, 1]);
IF aU_Traj[6, 1] < rSlideGate_Min_Pct THEN
    aU_Traj[6, 1] := rSlideGate_Min_Pct;
ELSIF aU_Traj[6, 1] > rSlideGate_Max_Pct THEN
    aU_Traj[6, 1] := rSlideGate_Max_Pct;
END_IF;

aU_Traj[6, 2] := aU_Traj[6, 2] - (rMPC_AlphaLearningRate * aGrad_U[6, 2]);
IF aU_Traj[6, 2] < rOsc_Servo_Min_lpm THEN
    aU_Traj[6, 2] := rOsc_Servo_Min_lpm;
ELSIF aU_Traj[6, 2] > rOsc_Servo_Max_lpm THEN
    aU_Traj[6, 2] := rOsc_Servo_Max_lpm;
END_IF;

aU_Traj[6, 3] := aU_Traj[6, 3] - (rMPC_AlphaLearningRate * aGrad_U[6, 3]);
IF aU_Traj[6, 3] < rWaterSpray_Min_lpm THEN
    aU_Traj[6, 3] := rWaterSpray_Min_lpm;
ELSIF aU_Traj[6, 3] > rWaterSpray_Max_lpm THEN
    aU_Traj[6, 3] := rWaterSpray_Max_lpm;
END_IF;

aU_Traj[6, 4] := aU_Traj[6, 4] - (rMPC_AlphaLearningRate * aGrad_U[6, 4]);
IF aU_Traj[6, 4] < rWithdrawal_Speed_Min_m_min THEN
    aU_Traj[6, 4] := rWithdrawal_Speed_Min_m_min;
ELSIF aU_Traj[6, 4] > rWithdrawal_Speed_Max_m_min THEN
    aU_Traj[6, 4] := rWithdrawal_Speed_Max_m_min;
END_IF;

(* Stage k = 7: PGD Step u[7] = u[7] - alpha * grad_u[7] *)
aU_Traj[7, 1] := aU_Traj[7, 1] - (rMPC_AlphaLearningRate * aGrad_U[7, 1]);
IF aU_Traj[7, 1] < rSlideGate_Min_Pct THEN
    aU_Traj[7, 1] := rSlideGate_Min_Pct;
ELSIF aU_Traj[7, 1] > rSlideGate_Max_Pct THEN
    aU_Traj[7, 1] := rSlideGate_Max_Pct;
END_IF;

aU_Traj[7, 2] := aU_Traj[7, 2] - (rMPC_AlphaLearningRate * aGrad_U[7, 2]);
IF aU_Traj[7, 2] < rOsc_Servo_Min_lpm THEN
    aU_Traj[7, 2] := rOsc_Servo_Min_lpm;
ELSIF aU_Traj[7, 2] > rOsc_Servo_Max_lpm THEN
    aU_Traj[7, 2] := rOsc_Servo_Max_lpm;
END_IF;

aU_Traj[7, 3] := aU_Traj[7, 3] - (rMPC_AlphaLearningRate * aGrad_U[7, 3]);
IF aU_Traj[7, 3] < rWaterSpray_Min_lpm THEN
    aU_Traj[7, 3] := rWaterSpray_Min_lpm;
ELSIF aU_Traj[7, 3] > rWaterSpray_Max_lpm THEN
    aU_Traj[7, 3] := rWaterSpray_Max_lpm;
END_IF;

aU_Traj[7, 4] := aU_Traj[7, 4] - (rMPC_AlphaLearningRate * aGrad_U[7, 4]);
IF aU_Traj[7, 4] < rWithdrawal_Speed_Min_m_min THEN
    aU_Traj[7, 4] := rWithdrawal_Speed_Min_m_min;
ELSIF aU_Traj[7, 4] > rWithdrawal_Speed_Max_m_min THEN
    aU_Traj[7, 4] := rWithdrawal_Speed_Max_m_min;
END_IF;


(* --- SECTION 3.6: OPTIMAL CONTROL MOVE EXTRACTION & DYNAMIC SLEW RATE LIMITER --- *)
(* Extract first move u_traj[0] as primary candidate for next control cycle *)
rTemp1 := aU_Traj[0, 1] - aU_Current[1]; (* Slide gate delta move *)
IF rTemp1 > rMaxDeltaU_SlideGate_Pct THEN
    aU_Current[1] := aU_Current[1] + rMaxDeltaU_SlideGate_Pct;
ELSIF rTemp1 < -rMaxDeltaU_SlideGate_Pct THEN
    aU_Current[1] := aU_Current[1] - rMaxDeltaU_SlideGate_Pct;
ELSE
    aU_Current[1] := aU_Traj[0, 1];
END_IF;

rTemp2 := aU_Traj[0, 2] - aU_Current[2]; (* Oscillator valve delta move *)
IF rTemp2 > rMaxDeltaU_OscServo_lpm THEN
    aU_Current[2] := aU_Current[2] + rMaxDeltaU_OscServo_lpm;
ELSIF rTemp2 < -rMaxDeltaU_OscServo_lpm THEN
    aU_Current[2] := aU_Current[2] - rMaxDeltaU_OscServo_lpm;
ELSE
    aU_Current[2] := aU_Traj[0, 2];
END_IF;

rTemp3 := aU_Traj[0, 3] - aU_Current[3]; (* Secondary water delta move *)
IF rTemp3 > rMaxDeltaU_WaterSpray_lpm THEN
    aU_Current[3] := aU_Current[3] + rMaxDeltaU_WaterSpray_lpm;
ELSIF rTemp3 < -rMaxDeltaU_WaterSpray_lpm THEN
    aU_Current[3] := aU_Current[3] - rMaxDeltaU_WaterSpray_lpm;
ELSE
    aU_Current[3] := aU_Traj[0, 3];
END_IF;

rTemp4 := aU_Traj[0, 4] - aU_Current[4]; (* Withdrawal speed delta move *)
IF rTemp4 > rMaxDeltaU_Withdrawal_m_min THEN
    aU_Current[4] := aU_Current[4] + rMaxDeltaU_Withdrawal_m_min;
ELSIF rTemp4 < -rMaxDeltaU_Withdrawal_m_min THEN
    aU_Current[4] := aU_Current[4] - rMaxDeltaU_Withdrawal_m_min;
ELSE
    aU_Current[4] := aU_Traj[0, 4];
END_IF;

(* Feed calculated optimal moves to machine physical outputs *)
rTundish_SlideGate_Cmd_Pct := aU_Current[1];
rOsc_ServoValve_Flow_Cmd_lpm := aU_Current[2];
rStrand_Withdrawal_Speed_Cmd := aU_Current[4];

(* Dynamic M-EMS & F-EMS Current Tracking wrt Casting Speed *)
(* In-Mold EMS: I_MEMS = 400 A + (Speed / 2.5) * 450 A *)
IF rVoted_Strand_Speed_m_min > 0.2 THEN
    rMEMS_Drive_Current_Cmd_A := 400.0 + ((rVoted_Strand_Speed_m_min / 2.5) * 450.0);
    rMEMS_Drive_Freq_Cmd_Hz := 4.5;
    bMEMS_Drive_Enable_Cmd := bEMS_CoolingWater_Flow_OK;
    (* Final EMS: I_FEMS = 300 A + (Speed / 2.5) * 350 A *)
    rFEMS_Drive_Current_Cmd_A := 300.0 + ((rVoted_Strand_Speed_m_min / 2.5) * 350.0);
    rFEMS_Drive_Freq_Cmd_Hz := 6.0;
    bFEMS_Drive_Enable_Cmd := bEMS_CoolingWater_Flow_OK;
ELSE
    rMEMS_Drive_Current_Cmd_A := 0.0;
    rMEMS_Drive_Freq_Cmd_Hz := 0.0;
    bMEMS_Drive_Enable_Cmd := FALSE;
    rFEMS_Drive_Current_Cmd_A := 0.0;
    rFEMS_Drive_Freq_Cmd_Hz := 0.0;
    bFEMS_Drive_Enable_Cmd := FALSE;
END_IF;


(* ======================================================================================= *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (FSM)            *)
(* ======================================================================================= *)

(* Update state machine dwell timer *)
IF bClock_Pulse_1ms THEN
    nFSM_DwellTimer_ms := nFSM_DwellTimer_ms + 1;
END_IF;

(* Master Safety Pre-emption: Any E-Stop or BOEW Trip forces immediate transition *)
IF (NOT bMaster_EmergencyStop_ChA) OR (NOT bMaster_EmergencyStop_ChB) THEN
    nFSM_State := 160; (* EMERGENCY_STOP_SHUTDOWN_COOLDOWN *)
ELSIF bBOEW_Sticker_Warning_Latched AND (nFSM_State <> 160) THEN
    nFSM_State := 150; (* BREAKOUT_ALARM_SAFE_QUICK_DUMP_PL_E *)
END_IF;

CASE nFSM_State OF

    10: (* State 10: DUMMY_BAR_INSERTION_SEALING *)
        nPackML_Current_State := 10;
        bStrand_PinchRoll_Clamp_Cmd := TRUE; (* Clamp dummy bar in pinch rolls *)
        rStrand_Withdrawal_Speed_Cmd := 0.0;
        rTundish_SlideGate_Cmd_Pct := 0.0; (* Tundish gate closed *)
        rOsc_Frequency_Cmd_cpm := 0.0;
        rOsc_Stroke_Cmd_mm := 0.0;
        bMEMS_Drive_Enable_Cmd := FALSE;
        bFEMS_Drive_Enable_Cmd := FALSE;
        bDummyBar_Disconnect_Cyl_Fire := FALSE;
        bTorch_Carriage_Clamping_Cmd := FALSE;
        bTorch_Cutting_Oxygen_Solenoid := FALSE;
        bTundish_EmergencyGate_Drop := FALSE;
        (* Transition Condition: Dummy bar head sealed and claw engaged *)
        IF bDummyBar_Head_Sealed AND bDummyBar_Claw_Engaged AND bCaster_Enable_Permissive THEN
            nFSM_PreviousState := 10;
            nFSM_State := 20; (* Proceed to Tundish Pre-Heat & Nozzle Align *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

    20: (* State 20: TUNDISH_PREHEAT_NOZZLE_ALIGN *)
        nPackML_Current_State := 20;
        rTundish_SlideGate_Cmd_Pct := 0.0;
        rStrand_Withdrawal_Speed_Cmd := 0.0;
        (* Verify tundish preheat temperature and car positioning *)
        IF (rTundish_SteelTemp_degC > 1450.0 OR nFSM_DwellTimer_ms > 5000) AND bCaster_Enable_Permissive THEN
            nFSM_PreviousState := 20;
            nFSM_State := 30; (* Proceed to Ladle Shroud Open & Liquid Steel Pour *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

    30: (* State 30: LADLE_SHROUD_OPEN_STEEL_POUR *)
        nPackML_Current_State := 30;
        rStrand_Withdrawal_Speed_Cmd := 0.0;
        (* Wait for tundish weight to accumulate above minimum casting threshold *)
        IF (rVoted_Tundish_Weight_ton >= 22.0) AND (rTundish_SteelTemp_degC >= rSteel_LiquidSol_Temp_degC) THEN
            nFSM_PreviousState := 30;
            nFSM_State := 40; (* Proceed to Mold Meniscus Level Auto-Catch *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

    40: (* State 40: MOLD_MENISCUS_AUTO_CATCH *)
        nPackML_Current_State := 40;
        (* Modulate tundish slide gate to fill mold up to target meniscus level *)
        IF rVoted_Mold_Level_mm < (rMold_Level_Setpoint_mm - 10.0) THEN
            rTundish_SlideGate_Cmd_Pct := 35.0; (* Fast fill *)
        ELSIF rVoted_Mold_Level_mm < rMold_Level_Setpoint_mm THEN
            rTundish_SlideGate_Cmd_Pct := 20.0; (* Throttled catch *)
        ELSE
            rTundish_SlideGate_Cmd_Pct := 15.0; (* Catch achieved *)
        END_IF;
        (* Transition when meniscus level stabilizes within +/- 5mm of setpoint for > 2000ms *)
        IF (ABS(rVoted_Mold_Level_mm - rMold_Level_Setpoint_mm) <= 5.0) AND (nFSM_DwellTimer_ms > 2000) THEN
            nFSM_PreviousState := 40;
            nFSM_State := 50; (* Proceed to Hydraulic Oscillator Sync *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

    50: (* State 50: HYDRAULIC_OSCILLATOR_SYNC *)
        nPackML_Current_State := 50;
        rOsc_Frequency_Cmd_cpm := 120.0; (* Initial oscillation frequency *)
        rOsc_Stroke_Cmd_mm := 6.0;      (* Initial stroke amplitude *)
        rOsc_Waveform_Factor_Alpha := 0.60;
        IF (bOsc_LVDT_Healthy) AND (nFSM_DwellTimer_ms > 3000) THEN
            nFSM_PreviousState := 50;
            nFSM_State := 60; (* Proceed to M-EMS Stirring Start *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

    60: (* State 60: M_EMS_ELECTROMAGNETIC_STIRRING_START *)
        nPackML_Current_State := 60;
        rMEMS_Drive_Current_Cmd_A := 450.0;
        rMEMS_Drive_Freq_Cmd_Hz := 4.0;
        bMEMS_Drive_Enable_Cmd := bEMS_CoolingWater_Flow_OK;
        IF (rMEMS_Current_Actual_A > 300.0) AND (nFSM_DwellTimer_ms > 2000) THEN
            nFSM_PreviousState := 60;
            nFSM_State := 70; (* Proceed to Strand Withdrawal Drive Engage *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

    70: (* State 70: STRAND_WITHDRAWAL_DRIVE_ENGAGE *)
        nPackML_Current_State := 70;
        bStrand_PinchRoll_Clamp_Cmd := TRUE;
        rStrand_Withdrawal_Speed_Cmd := 0.45; (* Initial creeping extraction speed [m/min] *)
        IF (rVoted_Strand_Speed_m_min >= 0.35) AND (nFSM_DwellTimer_ms > 3000) THEN
            nFSM_PreviousState := 70;
            nFSM_State := 80; (* Proceed to Secondary Cooling Dynamic Tracking *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

    80: (* State 80: SECONDARY_COOLING_DYNAMIC_TRACKING *)
        nPackML_Current_State := 80;
        rStrand_Withdrawal_Speed_Cmd := 0.85;
        IF (rShell_Thickness_Exit_mm >= 14.0) AND (nFSM_DwellTimer_ms > 4000) THEN
            nFSM_PreviousState := 80;
            nFSM_State := 90; (* Proceed to Steady-State Continuous Casting *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

    90: (* State 90: STEADY_STATE_CONTINUOUS_CASTING (Nominal 2.5 m/min) *)
        nPackML_Current_State := 90;
        rStrand_Withdrawal_Speed_Cmd := rStrand_Speed_Setpoint_m_min; (* Up to 2.5 m/min *)
        rOsc_Frequency_Cmd_cpm := 180.0 + (rVoted_Strand_Speed_m_min * 75.0); (* Sync freq to speed *)
        rOsc_Stroke_Cmd_mm := 6.5;
        rOsc_Waveform_Factor_Alpha := 0.65;
        (* Transition to Dummy Bar Disconnect when strand length reaches disconnect roll *)
        IF bDummyBar_Disconnect_Prox OR (rStrand_Length_Encoder_m >= 12.5) THEN
            nFSM_PreviousState := 90;
            nFSM_State := 110; (* Proceed to Dummy Bar Auto-Disconnect *)
            nFSM_DwellTimer_ms := 0;
        ELSIF rStrand_Length_Encoder_m >= rTorch_CutTarget_Length_m THEN
            nFSM_PreviousState := 90;
            nFSM_State := 100; (* Proceed to Fly-Cut Torch Measurement *)
            nFSM_DwellTimer_ms := 0;
        ELSIF rVoted_Tundish_Weight_ton < 16.0 THEN
            nFSM_PreviousState := 90;
            nFSM_State := 120; (* Ladle Turnaround Dwell *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

    100: (* State 100: FLY_CUT_TORCH_MEASUREMENT *)
        nPackML_Current_State := 100;
        bTorch_Carriage_Clamping_Cmd := TRUE; (* Lock carriage onto moving billet *)
        IF nFSM_DwellTimer_ms > 1500 THEN
            bTorch_Cutting_Oxygen_Solenoid := TRUE; (* Open cutting jet *)
            rTorch_CutProgress_Pct := (DINT_TO_REAL(nFSM_DwellTimer_ms - 1500) / 12000.0) * 100.0;
        END_IF;
        (* Cut finished after ~13.5 seconds *)
        IF nFSM_DwellTimer_ms > 13500 THEN
            bTorch_Cutting_Oxygen_Solenoid := FALSE;
            bTorch_Carriage_Clamping_Cmd := FALSE;
            rTorch_CutProgress_Pct := 100.0;
            nFSM_PreviousState := 100;
            nFSM_State := 90; (* Return to Steady-State Casting *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

    110: (* State 110: DUMMY_BAR_AUTO_DISCONNECT *)
        nPackML_Current_State := 110;
        bDummyBar_Disconnect_Cyl_Fire := TRUE; (* Pulse hydraulic uncoupling claw *)
        IF nFSM_DwellTimer_ms > 2500 THEN
            bDummyBar_Disconnect_Cyl_Fire := FALSE;
            nFSM_PreviousState := 110;
            nFSM_State := 130; (* Proceed to Final Electromagnetic Stirring *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

    120: (* State 120: SEQUENCE_LADLE_TURNAROUND_DWELL *)
        nPackML_Current_State := 120;
        rStrand_Withdrawal_Speed_Cmd := 1.20; (* Slow down casting to save tundish steel *)
        IF rVoted_Tundish_Weight_ton >= 24.0 THEN
            nFSM_PreviousState := 120;
            nFSM_State := 90; (* New ladle opened: resume steady-state *)
            nFSM_DwellTimer_ms := 0;
        ELSIF rVoted_Tundish_Weight_ton <= rAlarm_Tundish_LL_ton THEN
            nFSM_PreviousState := 120;
            nFSM_State := 140; (* Tundish depleted: Tail-out sequence *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

    130: (* State 130: FINAL_ELECTROMAGNETIC_STIRRING_FEMS *)
        nPackML_Current_State := 130;
        rFEMS_Drive_Current_Cmd_A := 650.0;
        rFEMS_Drive_Freq_Cmd_Hz := 6.5;
        bFEMS_Drive_Enable_Cmd := bEMS_CoolingWater_Flow_OK;
        nFSM_PreviousState := 130;
        nFSM_State := 90; (* Continue normal steady-state operation *)
        nFSM_DwellTimer_ms := 0;

    140: (* State 140: TAIL_OUT_SLOW_EXTRACTION *)
        nPackML_Current_State := 140;
        rTundish_SlideGate_Cmd_Pct := 0.0; (* Tundish empty *)
        rStrand_Withdrawal_Speed_Cmd := 0.60; (* Slow tail-out *)
        bMEMS_Drive_Enable_Cmd := FALSE;
        bFEMS_Drive_Enable_Cmd := FALSE;
        IF nFSM_DwellTimer_ms > 45000 THEN
            rStrand_Withdrawal_Speed_Cmd := 0.0;
            nFSM_PreviousState := 140;
            nFSM_State := 160; (* Sequence complete: cooldown *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

    150: (* State 150: BREAKOUT_ALARM_SAFE_QUICK_DUMP_PL_E *)
        nPackML_Current_State := 150;
        bTundish_EmergencyGate_Drop := TRUE; (* Cut off liquid steel in < 800 ms *)
        rTundish_SlideGate_Cmd_Pct := 0.0;
        rStrand_Withdrawal_Speed_Cmd := 0.15; (* Decelerate instantly to creep speed *)
        rOsc_Frequency_Cmd_cpm := 60.0;
        bSIF_EmergencyDump_Latched := TRUE;
        IF nFSM_DwellTimer_ms > 10000 THEN
            rStrand_Withdrawal_Speed_Cmd := 0.0;
            rOsc_Frequency_Cmd_cpm := 0.0;
            nFSM_PreviousState := 150;
            nFSM_State := 160;
            nFSM_DwellTimer_ms := 0;
        END_IF;

    160: (* State 160: EMERGENCY_STOP_SHUTDOWN_COOLDOWN *)
        nPackML_Current_State := 160;
        bTundish_EmergencyGate_Drop := TRUE;
        rTundish_SlideGate_Cmd_Pct := 0.0;
        rOsc_Frequency_Cmd_cpm := 0.0;
        rOsc_Stroke_Cmd_mm := 0.0;
        rStrand_Withdrawal_Speed_Cmd := 0.0;
        bMEMS_Drive_Enable_Cmd := FALSE;
        bFEMS_Drive_Enable_Cmd := FALSE;
        bTorch_Cutting_Oxygen_Solenoid := FALSE;
        bTorch_Carriage_Clamping_Cmd := FALSE;
        (* Recovery condition: Permissive restored and Fault Acknowledge pressed *)
        IF bCaster_Enable_Permissive AND bFault_Acknowledge AND bMaster_EmergencyStop_ChA AND bMaster_EmergencyStop_ChB THEN
            bTundish_EmergencyGate_Drop := FALSE;
            bBOEW_Sticker_Warning_Latched := FALSE;
            bSIF_EmergencyDump_Latched := FALSE;
            nFSM_PreviousState := 160;
            nFSM_State := 10; (* Return to Initial State 10 *)
            nFSM_DwellTimer_ms := 0;
        END_IF;

END_CASE;


(* ======================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE   *)
(* ======================================================================================= *)

dwAlarmWord1 := 16#00000000;
dwAlarmWord2 := 16#00000000;
dwAlarmWord3 := 16#00000000;
dwAlarmWord4 := 16#00000000;
dwAlarmWord5 := 16#00000000;
dwAlarmWord6 := 16#00000000;
dwAlarmWord7 := 16#00000000;
dwAlarmWord8 := 16#00000000;

(* --- 5.1 MOLD MENISCUS LEVEL MULTI-TIER TRIPS --- *)
rTemp1 := rVoted_Mold_Level_mm - rMold_Level_Setpoint_mm; (* Level Error [mm] *)
(* Level High-High (Emergency Overflow Risk) *)
IF rTemp1 >= rAlarm_MoldLevel_HH_mm THEN
    IF bClock_Pulse_1ms THEN
        nDebounce_MoldLevel_HH_ms := nDebounce_MoldLevel_HH_ms + 1;
    END_IF;
    IF nDebounce_MoldLevel_HH_ms >= 150 THEN
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; (* Bit 0: Mold Level HH *)
    END_IF;
ELSIF rTemp1 < (rAlarm_MoldLevel_HH_mm - rAlarm_MoldLevel_Hyst_mm) THEN
    nDebounce_MoldLevel_HH_ms := 0;
END_IF;

(* Level High Operating Warning *)
IF rTemp1 >= rAlarm_MoldLevel_H_mm THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; (* Bit 1: Mold Level H *)
END_IF;

(* Level Low Operating Warning *)
IF rTemp1 <= rAlarm_MoldLevel_L_mm THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; (* Bit 2: Mold Level L *)
END_IF;

(* Level Low-Low (Slag Entrainment & Vortex Trip) *)
IF rTemp1 <= rAlarm_MoldLevel_LL_mm THEN
    IF bClock_Pulse_1ms THEN
        nDebounce_MoldLevel_LL_ms := nDebounce_MoldLevel_LL_ms + 1;
    END_IF;
    IF nDebounce_MoldLevel_LL_ms >= 150 THEN
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; (* Bit 3: Mold Level LL *)
    END_IF;
ELSIF rTemp1 > (rAlarm_MoldLevel_LL_mm + rAlarm_MoldLevel_Hyst_mm) THEN
    nDebounce_MoldLevel_LL_ms := 0;
END_IF;

(* --- 5.2 MOLD OSCILLATOR TRACKING ERROR TRIPS --- *)
rTemp2 := ABS(rVoted_Osc_LVDT_mm - rOsc_Instantaneous_Pos_mm);
IF rTemp2 >= rAlarm_OscError_HH_mm THEN
    IF bClock_Pulse_1ms THEN
        nDebounce_OscError_ms := nDebounce_OscError_ms + 1;
    END_IF;
    IF nDebounce_OscError_ms >= 200 THEN
        dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; (* Bit 0: Osc Error HH *)
    END_IF;
ELSIF rTemp2 < (rAlarm_OscError_HH_mm - rAlarm_OscError_Hyst_mm) THEN
    nDebounce_OscError_ms := 0;
END_IF;
IF rTemp2 >= rAlarm_OscError_H_mm THEN
    dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; (* Bit 1: Osc Error H *)
END_IF;

(* --- 5.3 TUNDISH WEIGHT & SUPERHEAT MONITORING --- *)
IF rVoted_Tundish_Weight_ton <= rAlarm_Tundish_LL_ton THEN
    IF bClock_Pulse_1ms THEN
        nDebounce_Tundish_LL_ms := nDebounce_Tundish_LL_ms + 1;
    END_IF;
    IF nDebounce_Tundish_LL_ms >= 500 THEN
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; (* Bit 4: Tundish Weight LL *)
    END_IF;
ELSIF rVoted_Tundish_Weight_ton > (rAlarm_Tundish_LL_ton + rAlarm_Tundish_Hyst_ton) THEN
    nDebounce_Tundish_LL_ms := 0;
END_IF;
IF rVoted_Tundish_Weight_ton <= rAlarm_Tundish_L_ton THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; (* Bit 5: Tundish Weight L *)
END_IF;
IF (rTundish_SteelTemp_degC - rSteel_LiquidSol_Temp_degC) < 10.0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; (* Bit 6: Liquid Steel Low Superheat Freezing Risk *)
END_IF;

(* --- 5.4 STRAND WITHDRAWAL PINCH ROLL MOTOR SLIPPAGE --- *)
rTemp3 := ABS(rVoted_Strand_Speed_m_min - rStrand_Withdrawal_Speed_Cmd);
IF rTemp3 >= rAlarm_SpeedSlip_HH_m_min THEN
    IF bClock_Pulse_1ms THEN
        nDebounce_SpeedSlip_ms := nDebounce_SpeedSlip_ms + 1;
    END_IF;
    IF nDebounce_SpeedSlip_ms >= 400 THEN
        dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; (* Bit 2: Roll Slippage HH *)
    END_IF;
ELSE
    nDebounce_SpeedSlip_ms := 0;
END_IF;

(* --- 5.5 SECONDARY AIR-MIST SPRAY NOZZLE CLOG TRIPS (ZONES 1..10) --- *)
IF aSecCool_NozzleClogged_Flag[1] THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Zone 1 Nozzle Clogged *)
END_IF;
IF aSecCool_NozzleClogged_Flag[2] THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Zone 2 Nozzle Clogged *)
END_IF;
IF aSecCool_NozzleClogged_Flag[3] THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; (* Zone 3 Nozzle Clogged *)
END_IF;
IF aSecCool_NozzleClogged_Flag[4] THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000008; (* Zone 4 Nozzle Clogged *)
END_IF;
IF aSecCool_NozzleClogged_Flag[5] THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000010; (* Zone 5 Nozzle Clogged *)
END_IF;
IF aSecCool_NozzleClogged_Flag[6] THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000020; (* Zone 6 Nozzle Clogged *)
END_IF;
IF aSecCool_NozzleClogged_Flag[7] THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000040; (* Zone 7 Nozzle Clogged *)
END_IF;
IF aSecCool_NozzleClogged_Flag[8] THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000080; (* Zone 8 Nozzle Clogged *)
END_IF;
IF aSecCool_NozzleClogged_Flag[9] THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000100; (* Zone 9 Nozzle Clogged *)
END_IF;
IF aSecCool_NozzleClogged_Flag[10] THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000200; (* Zone 10 Nozzle Clogged *)
END_IF;

(* --- 5.6 BREAKOUT EARLY WARNING & TMR SENSOR DISCREPANCIES --- *)
IF bBOEW_Sticker_Warning_Latched THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Bit 0: CRITICAL BOEW STICKER BREAKOUT TRIP *)
END_IF;
IF NOT bMold_Level_Healthy THEN
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; (* Bit 0: Mold Level TMR Discrepancy Fault *)
END_IF;
IF NOT bOsc_LVDT_Healthy THEN
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; (* Bit 1: Osc LVDT TMR Discrepancy Fault *)
END_IF;
IF NOT bMold_WaterRTD_Healthy THEN
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000004; (* Bit 2: Water RTD TMR Discrepancy Fault *)
END_IF;
IF NOT bStrand_Speed_Healthy THEN
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000008; (* Bit 3: Speed Tacho TMR Discrepancy Fault *)
END_IF;
IF NOT bTundish_Weight_Healthy THEN
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000010; (* Bit 4: Tundish Load Cell TMR Discrepancy Fault *)
END_IF;


(* ======================================================================================= *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS *)
(* ======================================================================================= *)

(* 6.1 Dual-Channel Emergency Stop Cross-Monitoring *)
IF bMaster_EmergencyStop_ChA <> bMaster_EmergencyStop_ChB THEN
    IF bClock_Pulse_1ms THEN
        nSIF_EStop_Discrepancy_ms := nSIF_EStop_Discrepancy_ms + 1;
    END_IF;
    IF nSIF_EStop_Discrepancy_ms >= 100 THEN
        (* Cross-channel discrepancy fault *)
        bSIF_EStop_ChA_Healthy := FALSE;
        bSIF_EStop_ChB_Healthy := FALSE;
        dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; (* Bit 1: E-Stop Channel Discrepancy *)
    END_IF;
ELSE
    nSIF_EStop_Discrepancy_ms := 0;
    bSIF_EStop_ChA_Healthy := bMaster_EmergencyStop_ChA;
    bSIF_EStop_ChB_Healthy := bMaster_EmergencyStop_ChB;
END_IF;

(* 6.2 High-Speed Emergency Molten Steel Cutoff Gate (< 800 ms PL e Response) *)
IF (NOT bSIF_EStop_ChA_Healthy) OR (NOT bSIF_EStop_ChB_Healthy) OR bBOEW_Sticker_Warning_Latched OR bSIF_EmergencyDump_Latched THEN
    bTundish_EmergencyGate_Drop := TRUE; (* Gravity + pneumatic spring dump *)
    rTundish_SlideGate_Cmd_Pct := 0.0;
    bStrand_PinchRoll_Clamp_Cmd := TRUE; (* Lock pinch rolls onto billet to prevent runout *)
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; (* Bit 2: Tundish Emergency Cutoff Tripped *)
END_IF;

(* 6.3 Secondary Spray Chamber Steam Explosion Containment Lock *)
(* Spray chamber enclosure doors must remain pneumatically locked during casting *)
IF (rVoted_Strand_Speed_m_min > 0.05) OR (nFSM_State >= 40 AND nFSM_State <= 140) THEN
    bSIF_SteamExplosion_ZoneLock := TRUE;
ELSE
    bSIF_SteamExplosion_ZoneLock := FALSE;
END_IF;

(* 6.4 Hydraulic Accumulator High-Pressure Isolation *)
IF (NOT bSIF_EStop_ChA_Healthy) OR (rOsc_HydraulicPressure_bar < 90.0) THEN
    bSIF_HydraulicAccumulator_Lock := TRUE; (* Isolate high-pressure fluid reservoir *)
    dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; (* Bit 3: Hydraulic Accumulator Dumped *)
ELSE
    bSIF_HydraulicAccumulator_Lock := FALSE;
END_IF;

(* 6.5 Flying Torch Enclosure Perimeter Protection *)
IF (NOT bSIF_TorchEnclosure_Safe) AND (nFSM_State = 100) THEN
    bTorch_Cutting_Oxygen_Solenoid := FALSE;
    bTorch_Carriage_Clamping_Cmd := FALSE;
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Bit 0: Torch Laser Fence Breach *)
END_IF;


(* ======================================================================================= *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATISTICAL PROCESS SPC *)
(* ======================================================================================= *)

dwStatusWord1 := 16#00000000;
dwStatusWord2 := 16#00000000;
dwStatusWord3 := 16#00000000;
dwStatusWord4 := 16#00000000;

(* --- 7.1 TELEMETRY STATUS REGISTER 1: MASTER SENSORS & TMR STATUS --- *)
IF bMold_Level_Healthy THEN
    dwStatusWord1 := dwStatusWord1 OR 16#00000001; (* Bit 0: Mold Level TMR Healthy *)
END_IF;
IF bOsc_LVDT_Healthy THEN
    dwStatusWord1 := dwStatusWord1 OR 16#00000002; (* Bit 1: Oscillator LVDT TMR Healthy *)
END_IF;
IF bMold_WaterRTD_Healthy THEN
    dwStatusWord1 := dwStatusWord1 OR 16#00000004; (* Bit 2: Mold RTD TMR Healthy *)
END_IF;
IF bStrand_Speed_Healthy THEN
    dwStatusWord1 := dwStatusWord1 OR 16#00000008; (* Bit 3: Strand Speed TMR Healthy *)
END_IF;
IF bTundish_Weight_Healthy THEN
    dwStatusWord1 := dwStatusWord1 OR 16#00000010; (* Bit 4: Tundish Load Cells Healthy *)
END_IF;
IF bSIF_EStop_ChA_Healthy AND bSIF_EStop_ChB_Healthy THEN
    dwStatusWord1 := dwStatusWord1 OR 16#00000020; (* Bit 5: Dual E-Stop Healthy *)
END_IF;
IF bCaster_Enable_Permissive THEN
    dwStatusWord1 := dwStatusWord1 OR 16#00000040; (* Bit 6: Caster Enable Permissive *)
END_IF;
IF bStrand_PinchRoll_Clamp_Cmd THEN
    dwStatusWord1 := dwStatusWord1 OR 16#00000080; (* Bit 7: Pinch Rolls Clamped *)
END_IF;

(* --- 7.2 TELEMETRY STATUS REGISTER 2: PACKML FSM ENUMERATION --- *)
dwStatusWord2 := INT_TO_DWORD(nPackML_Current_State);
IF bBOEW_Sticker_Warning_Latched THEN
    dwStatusWord2 := dwStatusWord2 OR 16#80000000; (* Bit 31: Active BOEW Latch *)
END_IF;

(* --- 7.3 TELEMETRY STATUS REGISTER 3: OSCILLATOR & EMS SUBSYSTEMS --- *)
IF rOsc_Frequency_Cmd_cpm > 50.0 THEN
    dwStatusWord3 := dwStatusWord3 OR 16#00000001; (* Bit 0: Oscillator Running *)
END_IF;
IF bMEMS_Drive_Enable_Cmd THEN
    dwStatusWord3 := dwStatusWord3 OR 16#00000002; (* Bit 1: M-EMS Active *)
END_IF;
IF bFEMS_Drive_Enable_Cmd THEN
    dwStatusWord3 := dwStatusWord3 OR 16#00000004; (* Bit 2: F-EMS Active *)
END_IF;
IF bEMS_CoolingWater_Flow_OK THEN
    dwStatusWord3 := dwStatusWord3 OR 16#00000008; (* Bit 3: EMS Water Flow OK *)
END_IF;
IF rOsc_HydraulicPressure_bar >= 140.0 THEN
    dwStatusWord3 := dwStatusWord3 OR 16#00000010; (* Bit 4: Hydraulic Supply Pressure OK *)
END_IF;

(* --- 7.4 TELEMETRY STATUS REGISTER 4: SECONDARY SPRAY ZONES (1..10) --- *)
IF aSecCool_WaterValve_Cmd_Pct[1] > 5.0 THEN
    dwStatusWord4 := dwStatusWord4 OR 16#00000001; (* Zone 1 Active *)
END_IF;
IF aSecCool_WaterValve_Cmd_Pct[2] > 5.0 THEN
    dwStatusWord4 := dwStatusWord4 OR 16#00000002; (* Zone 2 Active *)
END_IF;
IF aSecCool_WaterValve_Cmd_Pct[3] > 5.0 THEN
    dwStatusWord4 := dwStatusWord4 OR 16#00000004; (* Zone 3 Active *)
END_IF;
IF aSecCool_WaterValve_Cmd_Pct[4] > 5.0 THEN
    dwStatusWord4 := dwStatusWord4 OR 16#00000008; (* Zone 4 Active *)
END_IF;
IF aSecCool_WaterValve_Cmd_Pct[5] > 5.0 THEN
    dwStatusWord4 := dwStatusWord4 OR 16#00000010; (* Zone 5 Active *)
END_IF;
IF aSecCool_WaterValve_Cmd_Pct[6] > 5.0 THEN
    dwStatusWord4 := dwStatusWord4 OR 16#00000020; (* Zone 6 Active *)
END_IF;
IF aSecCool_WaterValve_Cmd_Pct[7] > 5.0 THEN
    dwStatusWord4 := dwStatusWord4 OR 16#00000040; (* Zone 7 Active *)
END_IF;
IF aSecCool_WaterValve_Cmd_Pct[8] > 5.0 THEN
    dwStatusWord4 := dwStatusWord4 OR 16#00000080; (* Zone 8 Active *)
END_IF;
IF aSecCool_WaterValve_Cmd_Pct[9] > 5.0 THEN
    dwStatusWord4 := dwStatusWord4 OR 16#00000100; (* Zone 9 Active *)
END_IF;
IF aSecCool_WaterValve_Cmd_Pct[10] > 5.0 THEN
    dwStatusWord4 := dwStatusWord4 OR 16#00000200; (* Zone 10 Active *)
END_IF;

(* --- 7.5 REAL-TIME STATISTICAL PROCESS CONTROL (SPC) METRICS --- *)
(* Sampled every 10ms in Steady-State Continuous Casting (State 90) *)
IF (nFSM_State = 90) AND bClock_Pulse_10ms THEN
    nSPC_SampleCount := nSPC_SampleCount + 1;
    
    (* 1. Mold Level Stability SPC Accumulation *)
    rTemp1 := rVoted_Mold_Level_mm - rMold_Level_Setpoint_mm; (* Deviation [mm] *)
    rSPC_Sum_MoldLevel_mm := rSPC_Sum_MoldLevel_mm + rTemp1;
    rSPC_SumSq_MoldLevel_mm2 := rSPC_SumSq_MoldLevel_mm2 + (rTemp1 * rTemp1);
    
    (* 2. Oscillator Negative Strip Time SPC Accumulation *)
    rSPC_Sum_NegStrip_ms := rSPC_Sum_NegStrip_ms + rOsc_NegativeStripTime_ms;
    rSPC_SumSq_NegStrip_ms2 := rSPC_SumSq_NegStrip_ms2 + (rOsc_NegativeStripTime_ms * rOsc_NegativeStripTime_ms);
    
    (* Compute Running Statistics once sufficient samples are collected (N >= 100) *)
    IF nSPC_SampleCount >= 100 THEN
        (* Meniscus Level Cpk (USL = +3.0 mm, LSL = -3.0 mm) *)
        rSPC_Mean_MoldLevel_mm := rSPC_Sum_MoldLevel_mm / DINT_TO_REAL(nSPC_SampleCount);
        rTemp2 := (rSPC_SumSq_MoldLevel_mm2 / DINT_TO_REAL(nSPC_SampleCount)) - (rSPC_Mean_MoldLevel_mm * rSPC_Mean_MoldLevel_mm);
        IF rTemp2 > 0.0001 THEN
            rSPC_Sigma_MoldLevel_mm := SQRT(rTemp2);
            (* Cpk = min((USL - mean)/(3*sigma), (mean - LSL)/(3*sigma)) *)
            rTemp3 := (3.0 - rSPC_Mean_MoldLevel_mm) / (3.0 * rSPC_Sigma_MoldLevel_mm); (* Cpu *)
            rTemp4 := (rSPC_Mean_MoldLevel_mm - (-3.0)) / (3.0 * rSPC_Sigma_MoldLevel_mm); (* Cpl *)
            IF rTemp3 < rTemp4 THEN
                rCpk_MoldLevel_Stability := rTemp3;
            ELSE
                rCpk_MoldLevel_Stability := rTemp4;
            END_IF;
        END_IF;
        
        (* Negative Strip Time Cpk (Target ~120 ms, USL = 160 ms, LSL = 80 ms) *)
        rSPC_Mean_NegStrip_ms := rSPC_Sum_NegStrip_ms / DINT_TO_REAL(nSPC_SampleCount);
        rTemp2 := (rSPC_SumSq_NegStrip_ms2 / DINT_TO_REAL(nSPC_SampleCount)) - (rSPC_Mean_NegStrip_ms * rSPC_Mean_NegStrip_ms);
        IF rTemp2 > 0.01 THEN
            rSPC_Sigma_NegStrip_ms := SQRT(rTemp2);
            rTemp3 := (160.0 - rSPC_Mean_NegStrip_ms) / (3.0 * rSPC_Sigma_NegStrip_ms);
            rTemp4 := (rSPC_Mean_NegStrip_ms - 80.0) / (3.0 * rSPC_Sigma_NegStrip_ms);
            IF rTemp3 < rTemp4 THEN
                rCpk_Oscillator_NegativeStrip := rTemp3;
            ELSE
                rCpk_Oscillator_NegativeStrip := rTemp4;
            END_IF;
        END_IF;
    END_IF;
END_IF;

END_FUNCTION_BLOCK
