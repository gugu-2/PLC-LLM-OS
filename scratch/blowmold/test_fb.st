FUNCTION_BLOCK FB_Plastics_BlowMolding_128PointParisonWDS_FuelTank
(* ========================================================================================= *)
(* Domain : Plastics & Polymer Processing                                                   *)
(* System : Continuous High-Output Multi-Cavity Parison Extrusion Blow Molding Machine      *)
(*          Automotive Multi-Layer HDPE Fuel Tanks (50-Liter Capacity)                      *)
(*          - 128-Point Dynamic Parison Wall Thickness Radial Servo Slit Regulation (WDS/PWDS)*)
(*          - Multi-Layer Co-Extrusion Barrier Layer (HDPE / EVOH / Regrind / Adhesive / HDPE)*)
(*          - In-Mold High-Pressure Needle Blow (12 bar) with Internal Cryogenic N2 Cooling *)
(*          - Parison Sag Length Optical Infrared Laser Curtain Gate                        *)
(*          - Automated 6-Axis Robot Part Extraction & Flash Trimming Hydraulic Punch       *)
(* Architecture : IEC 61131-3 Production-Grade Cyber-Physical Control Block                 *)
(* ========================================================================================= *)

VAR_INPUT
    (* --- TMR SENSOR TRIAD 1: DIE HEAD MELT PRESSURE [bar] --- *)
    rDieMeltPress_ChA                : REAL;    (* Parison die head melt pressure sensor channel A [bar] *)
    rDieMeltPress_ChB                : REAL;    (* Parison die head melt pressure sensor channel B [bar] *)
    rDieMeltPress_ChC                : REAL;    (* Parison die head melt pressure sensor channel C [bar] *)

    (* --- TMR SENSOR TRIAD 2: BLOW PIN NEEDLE CAVITY PRESSURE [bar] --- *)
    rBlowNeedlePress_ChA             : REAL;    (* In-mold calibration needle cavity pressure channel A [bar] *)
    rBlowNeedlePress_ChB             : REAL;    (* In-mold calibration needle cavity pressure channel B [bar] *)
    rBlowNeedlePress_ChC             : REAL;    (* In-mold calibration needle cavity pressure channel C [bar] *)

    (* --- TMR SENSOR TRIAD 3: MOLD CLAMPING TOGGLE TONNAGE STRAIN [kN] --- *)
    rClampTonnage_ChA                : REAL;    (* Mold clamping tie-bar strain gauge tonnage channel A [kN] *)
    rClampTonnage_ChB                : REAL;    (* Mold clamping tie-bar strain gauge tonnage channel B [kN] *)
    rClampTonnage_ChC                : REAL;    (* Mold clamping tie-bar strain gauge tonnage channel C [kN] *)

    (* --- TMR SENSOR TRIAD 4: MOLD COOLING WATER DIFFERENTIAL TEMPERATURE [deg C] --- *)
    rMoldCoolDeltaT_ChA              : REAL;    (* Mold cooling channel inlet/outlet delta temperature channel A [deg C] *)
    rMoldCoolDeltaT_ChB              : REAL;    (* Mold cooling channel inlet/outlet delta temperature channel B [deg C] *)
    rMoldCoolDeltaT_ChC              : REAL;    (* Mold cooling channel inlet/outlet delta temperature channel C [deg C] *)

    (* --- TMR SENSOR TRIAD 5: PARISON OPTICAL INFRARED LASER SAG LENGTH [mm] --- *)
    rParisonSagLen_ChA               : REAL;    (* Parison sag length infrared optical curtain channel A [mm] *)
    rParisonSagLen_ChB               : REAL;    (* Parison sag length infrared optical curtain channel B [mm] *)
    rParisonSagLen_ChC               : REAL;    (* Parison sag length infrared optical curtain channel C [mm] *)

    (* --- MULTI-LAYER CO-EXTRUSION DRIVES & MELT TEMPERATURES --- *)
    rExtruderSpeed_MainHDPE          : REAL;    (* Virgin HDPE main outer/inner extruder screw speed [rpm] *)
    rExtruderMeltTemp_HDPE           : REAL;    (* Virgin HDPE main extruder zone melt temperature [deg C] *)
    rExtruderSpeed_EVOH              : REAL;    (* Barrier EVOH layer satellite extruder screw speed [rpm] *)
    rExtruderMeltTemp_EVOH           : REAL;    (* Barrier EVOH satellite extruder melt temperature [deg C] *)
    rExtruderSpeed_Adhesive          : REAL;    (* Adhesive tie-layer satellite extruder screw speed [rpm] *)
    rExtruderMeltTemp_Adhesive       : REAL;    (* Adhesive tie-layer satellite extruder melt temperature [deg C] *)
    rExtruderSpeed_Regrind           : REAL;    (* Middle regrind core layer extruder screw speed [rpm] *)
    rExtruderMeltTemp_Regrind        : REAL;    (* Middle regrind core layer melt temperature [deg C] *)
    rTotalThroughput_kg_h            : REAL;    (* Total co-extrusion mass flow throughput rate [kg/h] *)

    (* --- DYNAMIC PARISON WALL THICKNESS SERVO TRANSDUCERS (WDS/PWDS) --- *)
    rWDS_AxialGapFeedback_mm         : REAL;    (* Dynamic axial die slit mandrel servo position feedback [mm] *)
    rPWDS_RadialDeformFeedback_V     : REAL;    (* Dynamic radial flexible ring piezo/servo feedback [V] *)
    rPWDS_RadialDeformFeedback_pct   : REAL;    (* Dynamic radial flexible ring deformation feedback [%] *)

    (* --- HYDRAULIC MOLD PLATEN & TOGGLE MOTION --- *)
    rMoldPlatenPosition_mm           : REAL;    (* Moving mold platen linear absolute transducer position [mm] *)
    rMoldHydraulicPressure_bar       : REAL;    (* Mold clamping hydraulic cylinder supply pressure [bar] *)
    rHydraulicOilTemp_degC           : REAL;    (* Hydraulic power unit reservoir fluid temperature [deg C] *)
    bMoldFullyOpenLimit              : BOOL;    (* Mold platen opening stroke travel limit sensor *)
    bMoldLowPressureCloseLimit       : BOOL;    (* Mold platen low-pressure mold safety zone limit reached *)
    bMoldTonnageLockedLimit          : BOOL;    (* Hydraulic toggle full mechanical lockup confirmation *)

    (* --- BLOW NEEDLE PIN & CRYOGENIC N2 GAS CIRCULATION --- *)
    rBlowPinPosition_mm              : REAL;    (* In-mold calibration blow needle linear insertion depth [mm] *)
    rPreBlowSupplyPress_bar          : REAL;    (* Regulated pneumatic pre-blow low pressure supply line [bar] *)
    rMainBlowSupplyPress_bar         : REAL;    (* High-pressure main expansion pneumatic supply line [bar] *)
    rCryoCoolingFlow_Nm3_h           : REAL;    (* Cryogenic nitrogen gas internal circulation flow rate [Nm3/h] *)
    rCryoCoolingSupplyTemp_degC      : REAL;    (* Cryogenic nitrogen supply manifold temperature [deg C] *)
    rCryoExhaustBackPress_bar        : REAL;    (* Cryogenic internal cooling gas exhaust back-pressure [bar] *)

    (* --- AUTOMATED ROBOT EXTRACTION & FLASH TRIMMING PRESS --- *)
    bRobotInHomePosition             : BOOL;    (* 6-Axis tank extraction robot arm in home standby position *)
    bRobotGripperClosed              : BOOL;    (* Extraction robot mechanical vacuum/gripper clamped on tank *)
    bRobotPartExtracted              : BOOL;    (* Extraction robot clear of mold platen envelope with molded tank *)
    bTrimmerPunchInHome              : BOOL;    (* Rotary de-flashing hydraulic punch in top retracted position *)
    rTrimmerPunchForce_kN            : REAL;    (* Rotary de-flashing hydraulic punch active shear cutting force [kN] *)
    bScrapConveyorRunning            : BOOL;    (* Regrind scrap collection conveyor motor running feedback *)
    bGranulatorHopperHighLevel       : BOOL;    (* Scrap granulator regrind storage bin full optical sensor *)

    (* --- SAFETY INSTRUMENTED SYSTEM (SIS) & OPERATOR CONTROLS --- *)
    bSafetyGateClosed_ChA            : BOOL;    (* Mold enclosure perimeter safety gate interlock channel A *)
    bSafetyGateClosed_ChB            : BOOL;    (* Mold enclosure perimeter safety gate interlock channel B *)
    bAntiDropPawlEngaged             : BOOL;    (* Mechanical platen anti-drop safety ratchet pawl fully seated *)
    bBlowPinLightCurtainClear        : BOOL;    (* In-mold needle penetration optical safety light curtain clear *)
    bEmergencyStop_ChA               : BOOL;    (* Hardwired E-Stop master safety relay circuit channel A *)
    bEmergencyStop_ChB               : BOOL;    (* Hardwired E-Stop master safety relay circuit channel B *)
    bStartCommand                    : BOOL;    (* PackML production automatic cycle start pushbutton *)
    bStopCommand                     : BOOL;    (* PackML production normal cycle stop pushbutton *)
    bResetCommand                    : BOOL;    (* Master alarm acknowledge and safety fault reset pushbutton *)
    bAutoModeSelected                : BOOL;    (* Master machine selector switch in full automatic cycle *)
    rScanTime_ms                     : REAL;    (* Real-time PLC task cycle execution scan time [ms] *)
END_VAR

VAR_OUTPUT
    (* --- PARISON THICKNESS WDS/PWDS SERVO ACTUATOR COMMANDS --- *)
    rWDS_AxialGapCommand_mm          : REAL;    (* Dynamic axial die slit mandrel servo position command [mm] *)
    rPWDS_RadialDeformCommand_V      : REAL;    (* Dynamic radial flexible ring servo command voltage [V] *)
    rPWDS_RadialDeformCommand_pct    : REAL;    (* Dynamic radial flexible ring deformation command percentage [%] *)
    bWDS_ServoEnable                 : BOOL;    (* Parison wall thickness servo drive amplifier power enable *)

    (* --- CO-EXTRUSION MULTI-LAYER SPEED MASTER COMMANDS --- *)
    rExtruderSpeedCmd_MainHDPE       : REAL;    (* Virgin HDPE main extruder synchronized screw speed setpoint [rpm] *)
    rExtruderSpeedCmd_EVOH           : REAL;    (* Barrier EVOH layer satellite extruder screw speed setpoint [rpm] *)
    rExtruderSpeedCmd_Adhesive       : REAL;    (* Adhesive tie-layer satellite extruder screw speed setpoint [rpm] *)
    rExtruderSpeedCmd_Regrind        : REAL;    (* Regrind core layer extruder screw speed setpoint [rpm] *)
    bExtrudersSynchronized           : BOOL;    (* All co-extrusion screw drives running within locked ratio tolerance *)

    (* --- HYDRAULIC MOLD CLAMP PROPORTIONAL VALVES --- *)
    rMoldFastCloseValve_pct          : REAL;    (* Moving platen high-speed traverse proportional valve [%] *)
    rMoldLockupPressureCmd_bar       : REAL;    (* High-tonnage hydraulic toggle clamp lockup pressure [bar] *)
    rMoldProportionalOpenValve_pct   : REAL;    (* Moving platen proportional deceleration opening valve [%] *)
    bAntiDropPawlRetractCmd          : BOOL;    (* Pneumatic solenoid valve command to retract anti-drop pawl *)

    (* --- BLOW NEEDLE PIN & CRYOGENIC INTERNAL COOLING VALVES --- *)
    bBlowPinInsertCmd                : BOOL;    (* Solenoid valve to advance calibration blow needle into neck *)
    bBlowPinRetractCmd               : BOOL;    (* Solenoid valve to retract calibration blow needle *)
    bPreBlowValveCmd                 : BOOL;    (* Solenoid valve for low-pressure 2 bar parison pre-blow *)
    bMainBlowValveCmd                : BOOL;    (* Proportional high-pressure 12 bar parison expansion valve *)
    rCryoCirculationValve_pct        : REAL;    (* Proportional cryogenic nitrogen internal cooling valve [%] *)
    bExhaustVentValveCmd             : BOOL;    (* High-flow internal pressure decompression exhaust valve *)

    (* --- ROBOT EXTRACTION & DE-FLASHING INTERFACE --- *)
    bRobotExtractPermissive          : BOOL;    (* Permissive flag allowing 6-axis robot into open mold *)
    bTrimmerCycleStartCmd            : BOOL;    (* Solenoid command to trigger hydraulic flash punch shear *)
    bScrapConveyorRunCmd             : BOOL;    (* Power contactor run command for flash scrap conveyor *)

    (* --- SAFETY INSTRUMENTED SYSTEM (SIS) OUTPUTS --- *)
    bSafetyTripActive                : BOOL;    (* ISO 13849-1 Category 4 PL e master safety shutdown trip active *)
    bSafeTorqueOff_Extruders         : BOOL;    (* Hardwired STO output disabling all 6 extruder drives *)
    bSafeTorqueOff_ClampPump         : BOOL;    (* Hardwired STO output disabling mold clamp hydraulic servo pump *)
    bEmergencyDumpValveDeEnergized   : BOOL;    (* Dual-channel hydraulic/pneumatic dump valve de-energized to tank *)

    (* --- 32-BIT PACKED TELEMETRY STATUS & ALARM WORDS --- *)
    dwStatusWord1_MachineGeneral     : DWORD;   (* 32-bit machine operating mode and PackML state register *)
    dwStatusWord2_ExtruderCoex       : DWORD;   (* 32-bit multi-layer co-extrusion status register *)
    dwStatusWord3_MoldClamp          : DWORD;   (* 32-bit mold clamping, needle incursion and blow register *)
    dwStatusWord4_TrimmerRobot       : DWORD;   (* 32-bit extraction robot and flash trimming register *)
    dwAlarmWord1_EmergencySafety     : DWORD;   (* 32-bit safety interlock, guard and E-stop alarm register *)
    dwAlarmWord2_PressureFailures    : DWORD;   (* 32-bit die overpressure and blow pressure alarm register *)
    dwAlarmWord3_TempDeviations      : DWORD;   (* 32-bit melt temperature and weld line thermal alarm register *)
    dwAlarmWord4_QualitySPC          : DWORD;   (* 32-bit wall thickness, EVOH barrier, and volume SPC alarm register *)
    dwAlarmWord5_HydraulicServo      : DWORD;   (* 32-bit hydraulic clamp tonnage and WDS/PWDS servo alarm register *)
    dwAlarmWord6_RobotTrimmer        : DWORD;   (* 32-bit extraction robot and de-flashing punch alarm register *)
    dwAlarmWord7_SensorDiscrepancy   : DWORD;   (* 32-bit 2oo3 TMR sensor channel discrepancy alarm register *)
    dwAlarmWord8_SystemWarnings      : DWORD;   (* 32-bit cycle time drift and maintenance diagnostic register *)

    (* --- PROCESS CAPABILITY & PRODUCTION METRICS --- *)
    rContainerVolume_Calculated_L    : REAL;    (* Internal gas displacement calculated container volume [L] *)
    rMinWallThickness_Measured_mm    : REAL;    (* Real-time ultrasonic pinch weld wall thickness measurement [mm] *)
    rWallThickness_Cpk               : REAL;    (* Statistical process capability index Cpk for wall thickness *)
    rVolume_Cpk                      : REAL;    (* Statistical process capability index Cpk for container volume *)
    rCycleTimeCurrent_s              : REAL;    (* Duration of current machine molding cycle [s] *)
    udiTotalTanksProduced            : UDINT;   (* Total cumulative acceptable 50L fuel tanks produced *)
    udiTotalScrapTanks               : UDINT;   (* Total rejected out-of-spec fuel tank containers *)
END_VAR

VAR
    (* --- SYSTEM INITIALIZATION & PACKML FINITE STATE MACHINE --- *)
    bInitialized                     : BOOL := FALSE; (* First-cycle cold-start initialization flag *)
    eCurrentState                    : INT := 0;      (* Active PackML state index (0..16) *)
    eRequestedState                  : INT := 0;      (* Commanded PackML state transition *)
    ePrevState                       : INT := 0;      (* Historical previous PackML state *)
    tStateDwellTimer                 : REAL := 0.0;   (* Dwell elapsed time in current active state [s] *)
    tCycleTimer                      : REAL := 0.0;   (* Cumulative active cycle duration timer [s] *)
    tExtruderPurgeTimer              : REAL := 0.0;   (* Parison extrusion die purge timer [s] *)
    tPreBlowTimer                    : REAL := 0.0;   (* Low pressure pre-blow phase dwell timer [s] *)
    tMainBlowTimer                   : REAL := 0.0;   (* High pressure main expansion dwell timer [s] *)
    tCryoCoolingTimer                : REAL := 0.0;   (* Internal cryogenic nitrogen cooling flush timer [s] *)
    tExhaustVentTimer                : REAL := 0.0;   (* Internal pressure decompression exhaust timer [s] *)
    tRobotHandshakeTimer             : REAL := 0.0;   (* Robot part extraction safety handshake timer [s] *)
    tTrimmerCycleTimer               : REAL := 0.0;   (* Rotary flash trimming press cutting cycle timer [s] *)

    (* --- 8x8 DISCRETE STATE-SPACE OBSERVER MATRICES (x[k+1] = A*x[k] + B*u[k]) --- *)
    mA_Matrix                        : ARRAY[1..8, 1..8] OF REAL; (* Discrete system dynamic state transition matrix *)
    mB_Matrix                        : ARRAY[1..8, 1..4] OF REAL; (* Discrete control input coupling matrix *)
    mC_Matrix                        : ARRAY[1..8, 1..8] OF REAL; (* Discrete state observation output matrix *)
    mD_Matrix                        : ARRAY[1..8, 1..4] OF REAL; (* Discrete direct feedthrough matrix *)
    mK_KalmanGain                    : ARRAY[1..8, 1..8] OF REAL; (* Optimal steady-state observer innovation gain matrix *)

    (* --- OBSERVER STATE VECTORS --- *)
    (* x1: Parison axial melt velocity [mm/s]                                               *)
    (* x2: Parison outer diameter swell ratio [%]                                           *)
    (* x3: Die lip melt pressure [bar]                                                      *)
    (* x4: Cavity internal needle inflation pressure [bar]                                  *)
    (* x5: Mold pinch-off weld seam temperature [deg C]                                     *)
    (* x6: In-mold internal cooling air / N2 heat extraction rate [kW]                      *)
    (* x7: Dynamic parison wall thickness at pinch zone [um]                                *)
    (* x8: Clamping toggle tie-bar strain load [kN]                                         *)
    aX_State                         : ARRAY[1..8] OF REAL;       (* Estimated cyber-physical state vector *)
    aX_Pred                          : ARRAY[1..8] OF REAL;       (* A-priori projected state vector *)
    aY_Output                        : ARRAY[1..8] OF REAL;       (* Modeled measurement output vector *)
    aX_Error                         : ARRAY[1..8] OF REAL;       (* Observer measurement innovation error vector *)
    aY_Measured                      : ARRAY[1..8] OF REAL;       (* Filtered sensor measurement vector *)

    (* --- RECEDING-HORIZON MPC OPTIMIZATION MATRICES & TRAJECTORIES (N=8) --- *)
    mQ_StateWeight                   : ARRAY[1..8, 1..8] OF REAL; (* Quadratic state tracking error penalty matrix *)
    mR_ActuatorWeight                : ARRAY[1..4, 1..4] OF REAL; (* Quadratic actuator movement penalty matrix *)
    mP_TerminalWeight                : ARRAY[1..8, 1..8] OF REAL; (* Riccati terminal state cost penalty matrix *)
    aX_Traj                          : ARRAY[0..8, 1..8] OF REAL; (* Unrolled forward state trajectory over horizon *)
    aLambda_Costate                  : ARRAY[0..8, 1..8] OF REAL; (* Unrolled backward adjoint costate multipliers *)
    aGrad_U                          : ARRAY[0..7, 1..4] OF REAL; (* Control cost gradient vector over horizon *)
    aU_Traj                          : ARRAY[0..7, 1..4] OF REAL; (* Control move prediction trajectory over horizon *)
    aX_Reference                     : ARRAY[1..8] OF REAL;       (* Target setpoint reference state vector *)
    aU_Reference                     : ARRAY[1..4] OF REAL;       (* Nominal feedforward control input vector *)
    rMPC_AlphaLearningRate           : REAL := 0.015;             (* Projected gradient descent step size alpha *)

    (* --- 128-POINT DYNAMIC PARISON WALL THICKNESS ARRAYS (WDS/PWDS) --- *)
    aParisonWDS_SetProfile           : ARRAY[1..128] OF REAL;    (* Axial mandrel gap setpoint program [mm] *)
    aParisonPWDS_RadialProfile       : ARRAY[1..128] OF REAL;    (* Dynamic radial flexible ring program [%] *)
    aParisonActualProfile            : ARRAY[1..128] OF REAL;    (* Measured post-blow tank wall profile [mm] *)
    aParisonThicknessVariance        : ARRAY[1..128] OF REAL;    (* Local wall thickness variance buffer [mm2] *)
    nProfileProgramIndex             : INT := 1;                 (* Active interpolator point index (1..128) *)
    rProfileInterpolationFraction    : REAL := 0.0;              (* Fractional position between profile points (0..1) *)

    (* --- ACTUATOR SATURATION CONSTRAINTS & SLEW LIMITERS --- *)
    rWDS_MinGap_mm                   : REAL := 0.50;  (* Minimum die mandrel gap [mm] *)
    rWDS_MaxGap_mm                   : REAL := 12.00; (* Maximum die mandrel gap [mm] *)
    rWDS_MaxSlewRate_mm_s            : REAL := 85.00; (* Mandrel servo maximum velocity slew rate [mm/s] *)
    rPWDS_Min_pct                    : REAL := -35.0; (* Maximum radial contraction [%] *)
    rPWDS_Max_pct                    : REAL := 35.0;  (* Maximum radial dilation [%] *)
    rPWDS_MaxSlewRate_pct_s          : REAL := 120.0; (* Radial servo maximum velocity slew rate [%/s] *)
    rBlowPress_Min_bar               : REAL := 0.00;  (* Minimum needle blow air pressure [bar] *)
    rBlowPress_Max_bar               : REAL := 14.00; (* Maximum needle blow air pressure [bar] *)
    rCryoFlow_Min_pct                : REAL := 0.00;  (* Minimum cryogenic cooling flow [%] *)
    rCryoFlow_Max_pct                : REAL := 100.0; (* Maximum cryogenic cooling flow [%] *)
    rWDS_PrevCommand_mm              : REAL := 2.50;  (* Previous scan WDS command for slew limiting [mm] *)
    rPWDS_PrevCommand_pct            : REAL := 0.00;  (* Previous scan PWDS command for slew limiting [%] *)

    (* --- TMR 2oo3 SENSOR VOTING STRUCTURES & DISCREPANCY TIMERS --- *)
    rVoted_DieMeltPress_bar          : REAL := 0.0;   (* 2oo3 Voted die head melt pressure [bar] *)
    rVoted_BlowNeedlePress_bar       : REAL := 0.0;   (* 2oo3 Voted in-mold needle blow pressure [bar] *)
    rVoted_ClampTonnage_kN           : REAL := 0.0;   (* 2oo3 Voted toggle clamp tonnage load [kN] *)
    rVoted_MoldCoolDeltaT_degC       : REAL := 0.0;   (* 2oo3 Voted mold cooling water delta T [deg C] *)
    rVoted_ParisonSagLen_mm          : REAL := 0.0;   (* 2oo3 Voted parison optical sag length [mm] *)
    (* Sensor Discrepancy Timers [s] *)
    tTMR_DiePress_DiscrepTimer_s     : REAL := 0.0;   (* Triad 1 discrepancy persistence timer [s] *)
    tTMR_BlowPress_DiscrepTimer_s    : REAL := 0.0;   (* Triad 2 discrepancy persistence timer [s] *)
    tTMR_ClampTonn_DiscrepTimer_s    : REAL := 0.0;   (* Triad 3 discrepancy persistence timer [s] *)
    tTMR_MoldDeltaT_DiscrepTimer_s   : REAL := 0.0;   (* Triad 4 discrepancy persistence timer [s] *)
    tTMR_SagLen_DiscrepTimer_s       : REAL := 0.0;   (* Triad 5 discrepancy persistence timer [s] *)
    (* Sensor Fault Flags *)
    bTMR_DiePress_Fault_ChA          : BOOL := FALSE; (* Triad 1 Channel A faulty *)
    bTMR_DiePress_Fault_ChB          : BOOL := FALSE; (* Triad 1 Channel B faulty *)
    bTMR_DiePress_Fault_ChC          : BOOL := FALSE; (* Triad 1 Channel C faulty *)
    bTMR_BlowPress_Fault_ChA         : BOOL := FALSE; (* Triad 2 Channel A faulty *)
    bTMR_BlowPress_Fault_ChB         : BOOL := FALSE; (* Triad 2 Channel B faulty *)
    bTMR_BlowPress_Fault_ChC         : BOOL := FALSE; (* Triad 2 Channel C faulty *)
    bTMR_ClampTonn_Fault_ChA         : BOOL := FALSE; (* Triad 3 Channel A faulty *)
    bTMR_ClampTonn_Fault_ChB         : BOOL := FALSE; (* Triad 3 Channel B faulty *)
    bTMR_ClampTonn_Fault_ChC         : BOOL := FALSE; (* Triad 3 Channel C faulty *)
    bTMR_MoldDeltaT_Fault_ChA        : BOOL := FALSE; (* Triad 4 Channel A faulty *)
    bTMR_MoldDeltaT_Fault_ChB        : BOOL := FALSE; (* Triad 4 Channel B faulty *)
    bTMR_MoldDeltaT_Fault_ChC        : BOOL := FALSE; (* Triad 4 Channel C faulty *)
    bTMR_SagLen_Fault_ChA            : BOOL := FALSE; (* Triad 5 Channel A faulty *)
    bTMR_SagLen_Fault_ChB            : BOOL := FALSE; (* Triad 5 Channel B faulty *)
    bTMR_SagLen_Fault_ChC            : BOOL := FALSE; (* Triad 5 Channel C faulty *)
    (* Sensor Bumpless Degradation Mode Flags *)
    bTMR_DiePress_Degraded           : BOOL := FALSE; (* Triad 1 operating in 1oo2 degraded mode *)
    bTMR_BlowPress_Degraded          : BOOL := FALSE; (* Triad 2 operating in 1oo2 degraded mode *)
    bTMR_ClampTonn_Degraded          : BOOL := FALSE; (* Triad 3 operating in 1oo2 degraded mode *)
    bTMR_MoldDeltaT_Degraded         : BOOL := FALSE; (* Triad 4 operating in 1oo2 degraded mode *)
    bTMR_SagLen_Degraded             : BOOL := FALSE; (* Triad 5 operating in 1oo2 degraded mode *)

    (* --- CYBER-PHYSICAL VISCOELASTIC & CONSTITUTIVE MODEL PARAMETERS --- *)
    rPolymerDensity_kg_m3            : REAL := 955.0;    (* HDPE molten resin bulk density [kg/m3] *)
    rPolymerShearViscosity_Pa_s      : REAL := 8200.0;   (* Apparent melt viscosity at die shear rate [Pa*s] *)
    rPolymerRelaxTime_s              : REAL := 1.85;     (* Dominant spectrum relaxation time tau [s] *)
    rDieSwellFactor_Axial            : REAL := 1.48;     (* Parison length contraction ratio B1 *)
    rDieSwellFactor_Radial           : REAL := 1.72;     (* Parison diameter expansion ratio B2 *)
    rGravityAccel_m_s2               : REAL := 9.80665;  (* Gravitational sag acceleration constant [m/s2] *)
    rDieLipRadius_mm                 : REAL := 115.0;    (* Annular extrusion die orifice nominal radius [mm] *)
    rMandrelPinRadius_mm             : REAL := 110.0;    (* Annular extrusion mandrel core pin radius [mm] *)
    rPinchWeldActivationEnergy_J_mol : REAL := 45200.0;  (* Arrhenius activation energy for HDPE chain reptation [J/mol] *)
    rUniversalGasConst_J_molK        : REAL := 8.31446;  (* Universal gas constant R [J/(mol*K)] *)
    rCryoConvectiveHeatCoeff_W_m2K   : REAL := 380.0;    (* In-mold turbulent convective heat transfer coefficient [W/(m2*K)] *)
    rCryoNitrogenTemp_K              : REAL := 113.15;   (* Liquid/gas cryogenic nitrogen supply temperature [K] *)
    rTankSurfaceArea_m2              : REAL := 1.65;     (* 50-liter automotive fuel tank internal surface area [m2] *)
    rTankNominalWall_mm              : REAL := 3.20;     (* Nominal target barrier wall thickness [mm] *)
    rTankEVOH_MinWall_um             : REAL := 120.0;    (* Critical EVOH barrier layer minimum thickness [um] *)

    (* --- ANSI/ISA-18.2 ALARM TRIP POINTS, DEADBANDS & DEBOUNCE TIMERS --- *)
    rTrip_DiePress_HH_bar            : REAL := 320.0; (* Die melt overpressure emergency trip [bar] *)
    rTrip_DiePress_H_bar             : REAL := 290.0; (* Die melt pressure high alarm [bar] *)
    rTrip_DiePress_L_bar             : REAL := 80.0;  (* Die melt pressure low warning [bar] *)
    rTrip_DiePress_LL_bar            : REAL := 50.0;  (* Die melt pressure critical loss of feed [bar] *)
    rDeadband_DiePress_bar           : REAL := 5.0;   (* Alarm hysteresis deadband [bar] *)
    tDebounce_DiePress_s             : REAL := 0.25;  (* Persistence debounce time [s] *)
    rTrip_BlowPress_HH_bar           : REAL := 13.5;  (* Cavity overpressure burst risk [bar] *)
    rTrip_BlowPress_LL_bar           : REAL := 9.5;   (* Main expansion blow underpressure defect [bar] *)
    rTrip_ClampTonn_LL_kN            : REAL := 1800.0;(* Minimum pinch-off toggle lockup tonnage [kN] *)
    rTrip_ClampTonn_HH_kN            : REAL := 2250.0;(* Maximum toggle tie-bar strain overload [kN] *)
    rTrip_WallThick_LL_mm            : REAL := 1.80;  (* Minimum permissible tank wall thickness [mm] *)
    rTrip_HydOilTemp_HH_degC         : REAL := 55.0;  (* Hydraulic fluid overtemperature trip [deg C] *)
    rTrip_CycleTime_Max_s            : REAL := 52.0;  (* Cycle time excessive drift alarm [s] *)
    (* Alarm Active States & Latching Bits *)
    bAlarm_DiePress_HH               : BOOL := FALSE;
    bAlarm_DiePress_H                : BOOL := FALSE;
    bAlarm_DiePress_LL               : BOOL := FALSE;
    bAlarm_BlowPress_Fail            : BOOL := FALSE;
    bAlarm_ClampTonnage_Fault        : BOOL := FALSE;
    bAlarm_PinchWeldCold             : BOOL := FALSE;
    bAlarm_WallThinBreach            : BOOL := FALSE;
    bAlarm_CycleTimeDrift            : BOOL := FALSE;
    bAlarm_HydOilOvertemp            : BOOL := FALSE;
    bAlarm_SafetyGateTripped         : BOOL := FALSE;
    bAlarm_AntiDropFault             : BOOL := FALSE;
    bAlarm_TrimmerOverforce          : BOOL := FALSE;

    (* --- ISO 13849-1 CATEGORY 4 / PL e SAFETY INTERLOCK TIMERS --- *)
    tSafetyGateDiscrepTimer_s        : REAL := 0.0;   (* Dual-channel gate switch discrepancy timer [s] *)
    tEStopDiscrepTimer_s             : REAL := 0.0;   (* Dual-channel E-Stop discrepancy timer [s] *)
    bSafetyGateFaultLatched          : BOOL := FALSE; (* Gate switch cross-monitoring discrepancy fault latched *)
    bEStopFaultLatched               : BOOL := FALSE; (* E-Stop cross-monitoring discrepancy fault latched *)
    bAntiDropPawlFaultLatched        : BOOL := FALSE; (* Anti-drop pawl mechanical failure latched *)
    bLightCurtainMuted               : BOOL := FALSE; (* Needle light curtain auto-mute during mold closed *)

    (* --- STATISTICAL PROCESS CONTROL (SPC) ROLLING BUFFERS --- *)
    aWallThicknessHistory            : ARRAY[1..32] OF REAL; (* FIFO buffer of last 32 tanks min wall thickness [mm] *)
    aVolumeHistory                   : ARRAY[1..32] OF REAL; (* FIFO buffer of last 32 tanks volume [L] *)
    nHistoryBufferIndex              : INT := 1;             (* FIFO ring pointer (1..32) *)
    bHistoryBufferPrimed             : BOOL := FALSE;        (* FIFO buffer contains >= 32 valid production samples *)
    rMeanWallThickness_mm            : REAL := 3.20;         (* Sample mean of container minimum wall thickness [mm] *)
    rStdDevWallThickness_mm          : REAL := 0.08;         (* Sample standard deviation of wall thickness [mm] *)
    rMeanVolume_L                    : REAL := 50.05;        (* Sample mean of container internal volume [L] *)
    rStdDevVolume_L                  : REAL := 0.12;         (* Sample standard deviation of container volume [L] *)
    rWallThick_USL_mm                : REAL := 4.20;         (* Upper specification limit for wall thickness [mm] *)
    rWallThick_LSL_mm                : REAL := 2.20;         (* Lower specification limit for wall thickness [mm] *)
    rVolume_USL_L                    : REAL := 51.00;        (* Upper specification limit for tank volume [L] *)
    rVolume_LSL_L                    : REAL := 49.00;        (* Lower specification limit for tank volume [L] *)
END_VAR

(* ========================================================================================= *)
(* COLD-START FIRST-CYCLE INITIALIZATION: MATRICES, 128-PT PROFILES, MPC WEIGHTS & SPC       *)
(* ========================================================================================= *)
IF NOT bInitialized THEN
    (* --- 1. SYSTEM DISCRETE STATE-SPACE DYNAMICS MATRIX A (8x8) --- *)
    (* Discrete sampling interval Ts = 20 ms (50 Hz control loop)                       *)
    mA_Matrix[1, 1] :=   0.9120; (* A[1,1]: Coupling state 1 -> state 1 *)
    mA_Matrix[1, 2] :=  -0.0150; (* A[1,2]: Coupling state 2 -> state 1 *)
    mA_Matrix[1, 3] :=   0.0340; (* A[1,3]: Coupling state 3 -> state 1 *)
    mA_Matrix[1, 4] :=   0.0000; (* A[1,4]: Coupling state 4 -> state 1 *)
    mA_Matrix[1, 5] :=   0.0025; (* A[1,5]: Coupling state 5 -> state 1 *)
    mA_Matrix[1, 6] :=   0.0000; (* A[1,6]: Coupling state 6 -> state 1 *)
    mA_Matrix[1, 7] :=  -0.0180; (* A[1,7]: Coupling state 7 -> state 1 *)
    mA_Matrix[1, 8] :=   0.0000; (* A[1,8]: Coupling state 8 -> state 1 *)
    mA_Matrix[2, 1] :=   0.0240; (* A[2,1]: Coupling state 1 -> state 2 *)
    mA_Matrix[2, 2] :=   0.8850; (* A[2,2]: Coupling state 2 -> state 2 *)
    mA_Matrix[2, 3] :=  -0.0120; (* A[2,3]: Coupling state 3 -> state 2 *)
    mA_Matrix[2, 4] :=   0.0000; (* A[2,4]: Coupling state 4 -> state 2 *)
    mA_Matrix[2, 5] :=   0.0040; (* A[2,5]: Coupling state 5 -> state 2 *)
    mA_Matrix[2, 6] :=   0.0000; (* A[2,6]: Coupling state 6 -> state 2 *)
    mA_Matrix[2, 7] :=   0.0350; (* A[2,7]: Coupling state 7 -> state 2 *)
    mA_Matrix[2, 8] :=   0.0000; (* A[2,8]: Coupling state 8 -> state 2 *)
    mA_Matrix[3, 1] :=  -0.0850; (* A[3,1]: Coupling state 1 -> state 3 *)
    mA_Matrix[3, 2] :=   0.0450; (* A[3,2]: Coupling state 2 -> state 3 *)
    mA_Matrix[3, 3] :=   0.9420; (* A[3,3]: Coupling state 3 -> state 3 *)
    mA_Matrix[3, 4] :=   0.0000; (* A[3,4]: Coupling state 4 -> state 3 *)
    mA_Matrix[3, 5] :=  -0.0110; (* A[3,5]: Coupling state 5 -> state 3 *)
    mA_Matrix[3, 6] :=   0.0000; (* A[3,6]: Coupling state 6 -> state 3 *)
    mA_Matrix[3, 7] :=   0.0620; (* A[3,7]: Coupling state 7 -> state 3 *)
    mA_Matrix[3, 8] :=   0.0000; (* A[3,8]: Coupling state 8 -> state 3 *)
    mA_Matrix[4, 1] :=   0.0000; (* A[4,1]: Coupling state 1 -> state 4 *)
    mA_Matrix[4, 2] :=   0.0000; (* A[4,2]: Coupling state 2 -> state 4 *)
    mA_Matrix[4, 3] :=   0.0000; (* A[4,3]: Coupling state 3 -> state 4 *)
    mA_Matrix[4, 4] :=   0.9650; (* A[4,4]: Coupling state 4 -> state 4 *)
    mA_Matrix[4, 5] :=   0.0000; (* A[4,5]: Coupling state 5 -> state 4 *)
    mA_Matrix[4, 6] :=  -0.0450; (* A[4,6]: Coupling state 6 -> state 4 *)
    mA_Matrix[4, 7] :=  -0.0150; (* A[4,7]: Coupling state 7 -> state 4 *)
    mA_Matrix[4, 8] :=   0.0000; (* A[4,8]: Coupling state 8 -> state 4 *)
    mA_Matrix[5, 1] :=  -0.0050; (* A[5,1]: Coupling state 1 -> state 5 *)
    mA_Matrix[5, 2] :=   0.0000; (* A[5,2]: Coupling state 2 -> state 5 *)
    mA_Matrix[5, 3] :=   0.0080; (* A[5,3]: Coupling state 3 -> state 5 *)
    mA_Matrix[5, 4] :=   0.0000; (* A[5,4]: Coupling state 4 -> state 5 *)
    mA_Matrix[5, 5] :=   0.9780; (* A[5,5]: Coupling state 5 -> state 5 *)
    mA_Matrix[5, 6] :=  -0.0820; (* A[5,6]: Coupling state 6 -> state 5 *)
    mA_Matrix[5, 7] :=   0.0140; (* A[5,7]: Coupling state 7 -> state 5 *)
    mA_Matrix[5, 8] :=   0.0000; (* A[5,8]: Coupling state 8 -> state 5 *)
    mA_Matrix[6, 1] :=   0.0000; (* A[6,1]: Coupling state 1 -> state 6 *)
    mA_Matrix[6, 2] :=   0.0000; (* A[6,2]: Coupling state 2 -> state 6 *)
    mA_Matrix[6, 3] :=   0.0000; (* A[6,3]: Coupling state 3 -> state 6 *)
    mA_Matrix[6, 4] :=   0.0320; (* A[6,4]: Coupling state 4 -> state 6 *)
    mA_Matrix[6, 5] :=   0.0650; (* A[6,5]: Coupling state 5 -> state 6 *)
    mA_Matrix[6, 6] :=   0.8950; (* A[6,6]: Coupling state 6 -> state 6 *)
    mA_Matrix[6, 7] :=   0.0000; (* A[6,7]: Coupling state 7 -> state 6 *)
    mA_Matrix[6, 8] :=   0.0000; (* A[6,8]: Coupling state 8 -> state 6 *)
    mA_Matrix[7, 1] :=   0.0420; (* A[7,1]: Coupling state 1 -> state 7 *)
    mA_Matrix[7, 2] :=   0.0880; (* A[7,2]: Coupling state 2 -> state 7 *)
    mA_Matrix[7, 3] :=   0.0180; (* A[7,3]: Coupling state 3 -> state 7 *)
    mA_Matrix[7, 4] :=  -0.0550; (* A[7,4]: Coupling state 4 -> state 7 *)
    mA_Matrix[7, 5] :=   0.0120; (* A[7,5]: Coupling state 5 -> state 7 *)
    mA_Matrix[7, 6] :=   0.0000; (* A[7,6]: Coupling state 6 -> state 7 *)
    mA_Matrix[7, 7] :=   0.9250; (* A[7,7]: Coupling state 7 -> state 7 *)
    mA_Matrix[7, 8] :=   0.0000; (* A[7,8]: Coupling state 8 -> state 7 *)
    mA_Matrix[8, 1] :=   0.0000; (* A[8,1]: Coupling state 1 -> state 8 *)
    mA_Matrix[8, 2] :=   0.0000; (* A[8,2]: Coupling state 2 -> state 8 *)
    mA_Matrix[8, 3] :=   0.0150; (* A[8,3]: Coupling state 3 -> state 8 *)
    mA_Matrix[8, 4] :=   0.0480; (* A[8,4]: Coupling state 4 -> state 8 *)
    mA_Matrix[8, 5] :=   0.0000; (* A[8,5]: Coupling state 5 -> state 8 *)
    mA_Matrix[8, 6] :=   0.0000; (* A[8,6]: Coupling state 6 -> state 8 *)
    mA_Matrix[8, 7] :=   0.0000; (* A[8,7]: Coupling state 7 -> state 8 *)
    mA_Matrix[8, 8] :=   0.9850; (* A[8,8]: Coupling state 8 -> state 8 *)

    (* --- 2. DISCRETE CONTROL INPUT COUPLING MATRIX B (8x4) --- *)
    (* Inputs: u1: WDS Gap [mm], u2: PWDS [%], u3: Blow Press [bar], u4: Cryo N2 Flow [%] *)
    mB_Matrix[1, 1] :=   0.1450; (* B[1,1]: Actuator 1 -> state 1 *)
    mB_Matrix[1, 2] :=  -0.0220; (* B[1,2]: Actuator 2 -> state 1 *)
    mB_Matrix[1, 3] :=   0.0000; (* B[1,3]: Actuator 3 -> state 1 *)
    mB_Matrix[1, 4] :=   0.0000; (* B[1,4]: Actuator 4 -> state 1 *)
    mB_Matrix[2, 1] :=   0.0850; (* B[2,1]: Actuator 1 -> state 2 *)
    mB_Matrix[2, 2] :=   0.1950; (* B[2,2]: Actuator 2 -> state 2 *)
    mB_Matrix[2, 3] :=   0.0000; (* B[2,3]: Actuator 3 -> state 2 *)
    mB_Matrix[2, 4] :=   0.0000; (* B[2,4]: Actuator 4 -> state 2 *)
    mB_Matrix[3, 1] :=  -0.3200; (* B[3,1]: Actuator 1 -> state 3 *)
    mB_Matrix[3, 2] :=   0.0650; (* B[3,2]: Actuator 2 -> state 3 *)
    mB_Matrix[3, 3] :=   0.0000; (* B[3,3]: Actuator 3 -> state 3 *)
    mB_Matrix[3, 4] :=   0.0000; (* B[3,4]: Actuator 4 -> state 3 *)
    mB_Matrix[4, 1] :=   0.0000; (* B[4,1]: Actuator 1 -> state 4 *)
    mB_Matrix[4, 2] :=   0.0000; (* B[4,2]: Actuator 2 -> state 4 *)
    mB_Matrix[4, 3] :=   0.4200; (* B[4,3]: Actuator 3 -> state 4 *)
    mB_Matrix[4, 4] :=  -0.0550; (* B[4,4]: Actuator 4 -> state 4 *)
    mB_Matrix[5, 1] :=   0.0120; (* B[5,1]: Actuator 1 -> state 5 *)
    mB_Matrix[5, 2] :=   0.0000; (* B[5,2]: Actuator 2 -> state 5 *)
    mB_Matrix[5, 3] :=   0.0000; (* B[5,3]: Actuator 3 -> state 5 *)
    mB_Matrix[5, 4] :=  -0.1850; (* B[5,4]: Actuator 4 -> state 5 *)
    mB_Matrix[6, 1] :=   0.0000; (* B[6,1]: Actuator 1 -> state 6 *)
    mB_Matrix[6, 2] :=   0.0000; (* B[6,2]: Actuator 2 -> state 6 *)
    mB_Matrix[6, 3] :=   0.0750; (* B[6,3]: Actuator 3 -> state 6 *)
    mB_Matrix[6, 4] :=   0.5850; (* B[6,4]: Actuator 4 -> state 6 *)
    mB_Matrix[7, 1] :=   0.2850; (* B[7,1]: Actuator 1 -> state 7 *)
    mB_Matrix[7, 2] :=   0.1450; (* B[7,2]: Actuator 2 -> state 7 *)
    mB_Matrix[7, 3] :=  -0.1150; (* B[7,3]: Actuator 3 -> state 7 *)
    mB_Matrix[7, 4] :=   0.0000; (* B[7,4]: Actuator 4 -> state 7 *)
    mB_Matrix[8, 1] :=   0.0000; (* B[8,1]: Actuator 1 -> state 8 *)
    mB_Matrix[8, 2] :=   0.0000; (* B[8,2]: Actuator 2 -> state 8 *)
    mB_Matrix[8, 3] :=   0.0880; (* B[8,3]: Actuator 3 -> state 8 *)
    mB_Matrix[8, 4] :=   0.0000; (* B[8,4]: Actuator 4 -> state 8 *)

    (* --- 3. DISCRETE OUTPUT MEASUREMENT MATRIX C (8x8) --- *)
    mC_Matrix[1, 1] :=   1.0000; (* C[1,1]: State 1 direct measurement mapping *)
    mC_Matrix[1, 2] :=   0.0000; (* C[1,2]: State 2 direct measurement mapping *)
    mC_Matrix[1, 3] :=   0.0000; (* C[1,3]: State 3 direct measurement mapping *)
    mC_Matrix[1, 4] :=   0.0000; (* C[1,4]: State 4 direct measurement mapping *)
    mC_Matrix[1, 5] :=   0.0000; (* C[1,5]: State 5 direct measurement mapping *)
    mC_Matrix[1, 6] :=   0.0000; (* C[1,6]: State 6 direct measurement mapping *)
    mC_Matrix[1, 7] :=   0.0000; (* C[1,7]: State 7 direct measurement mapping *)
    mC_Matrix[1, 8] :=   0.0000; (* C[1,8]: State 8 direct measurement mapping *)
    mC_Matrix[2, 1] :=   0.0000; (* C[2,1]: State 1 direct measurement mapping *)
    mC_Matrix[2, 2] :=   1.0000; (* C[2,2]: State 2 direct measurement mapping *)
    mC_Matrix[2, 3] :=   0.0000; (* C[2,3]: State 3 direct measurement mapping *)
    mC_Matrix[2, 4] :=   0.0000; (* C[2,4]: State 4 direct measurement mapping *)
    mC_Matrix[2, 5] :=   0.0000; (* C[2,5]: State 5 direct measurement mapping *)
    mC_Matrix[2, 6] :=   0.0000; (* C[2,6]: State 6 direct measurement mapping *)
    mC_Matrix[2, 7] :=   0.0000; (* C[2,7]: State 7 direct measurement mapping *)
    mC_Matrix[2, 8] :=   0.0000; (* C[2,8]: State 8 direct measurement mapping *)
    mC_Matrix[3, 1] :=   0.0000; (* C[3,1]: State 1 direct measurement mapping *)
    mC_Matrix[3, 2] :=   0.0000; (* C[3,2]: State 2 direct measurement mapping *)
    mC_Matrix[3, 3] :=   1.0000; (* C[3,3]: State 3 direct measurement mapping *)
    mC_Matrix[3, 4] :=   0.0000; (* C[3,4]: State 4 direct measurement mapping *)
    mC_Matrix[3, 5] :=   0.0000; (* C[3,5]: State 5 direct measurement mapping *)
    mC_Matrix[3, 6] :=   0.0000; (* C[3,6]: State 6 direct measurement mapping *)
    mC_Matrix[3, 7] :=   0.0000; (* C[3,7]: State 7 direct measurement mapping *)
    mC_Matrix[3, 8] :=   0.0000; (* C[3,8]: State 8 direct measurement mapping *)
    mC_Matrix[4, 1] :=   0.0000; (* C[4,1]: State 1 direct measurement mapping *)
    mC_Matrix[4, 2] :=   0.0000; (* C[4,2]: State 2 direct measurement mapping *)
    mC_Matrix[4, 3] :=   0.0000; (* C[4,3]: State 3 direct measurement mapping *)
    mC_Matrix[4, 4] :=   1.0000; (* C[4,4]: State 4 direct measurement mapping *)
    mC_Matrix[4, 5] :=   0.0000; (* C[4,5]: State 5 direct measurement mapping *)
    mC_Matrix[4, 6] :=   0.0000; (* C[4,6]: State 6 direct measurement mapping *)
    mC_Matrix[4, 7] :=   0.0000; (* C[4,7]: State 7 direct measurement mapping *)
    mC_Matrix[4, 8] :=   0.0000; (* C[4,8]: State 8 direct measurement mapping *)
    mC_Matrix[5, 1] :=   0.0000; (* C[5,1]: State 1 direct measurement mapping *)
    mC_Matrix[5, 2] :=   0.0000; (* C[5,2]: State 2 direct measurement mapping *)
    mC_Matrix[5, 3] :=   0.0000; (* C[5,3]: State 3 direct measurement mapping *)
    mC_Matrix[5, 4] :=   0.0000; (* C[5,4]: State 4 direct measurement mapping *)
    mC_Matrix[5, 5] :=   1.0000; (* C[5,5]: State 5 direct measurement mapping *)
    mC_Matrix[5, 6] :=   0.0000; (* C[5,6]: State 6 direct measurement mapping *)
    mC_Matrix[5, 7] :=   0.0000; (* C[5,7]: State 7 direct measurement mapping *)
    mC_Matrix[5, 8] :=   0.0000; (* C[5,8]: State 8 direct measurement mapping *)
    mC_Matrix[6, 1] :=   0.0000; (* C[6,1]: State 1 direct measurement mapping *)
    mC_Matrix[6, 2] :=   0.0000; (* C[6,2]: State 2 direct measurement mapping *)
    mC_Matrix[6, 3] :=   0.0000; (* C[6,3]: State 3 direct measurement mapping *)
    mC_Matrix[6, 4] :=   0.0000; (* C[6,4]: State 4 direct measurement mapping *)
    mC_Matrix[6, 5] :=   0.0000; (* C[6,5]: State 5 direct measurement mapping *)
    mC_Matrix[6, 6] :=   1.0000; (* C[6,6]: State 6 direct measurement mapping *)
    mC_Matrix[6, 7] :=   0.0000; (* C[6,7]: State 7 direct measurement mapping *)
    mC_Matrix[6, 8] :=   0.0000; (* C[6,8]: State 8 direct measurement mapping *)
    mC_Matrix[7, 1] :=   0.0000; (* C[7,1]: State 1 direct measurement mapping *)
    mC_Matrix[7, 2] :=   0.0000; (* C[7,2]: State 2 direct measurement mapping *)
    mC_Matrix[7, 3] :=   0.0000; (* C[7,3]: State 3 direct measurement mapping *)
    mC_Matrix[7, 4] :=   0.0000; (* C[7,4]: State 4 direct measurement mapping *)
    mC_Matrix[7, 5] :=   0.0000; (* C[7,5]: State 5 direct measurement mapping *)
    mC_Matrix[7, 6] :=   0.0000; (* C[7,6]: State 6 direct measurement mapping *)
    mC_Matrix[7, 7] :=   1.0000; (* C[7,7]: State 7 direct measurement mapping *)
    mC_Matrix[7, 8] :=   0.0000; (* C[7,8]: State 8 direct measurement mapping *)
    mC_Matrix[8, 1] :=   0.0000; (* C[8,1]: State 1 direct measurement mapping *)
    mC_Matrix[8, 2] :=   0.0000; (* C[8,2]: State 2 direct measurement mapping *)
    mC_Matrix[8, 3] :=   0.0000; (* C[8,3]: State 3 direct measurement mapping *)
    mC_Matrix[8, 4] :=   0.0000; (* C[8,4]: State 4 direct measurement mapping *)
    mC_Matrix[8, 5] :=   0.0000; (* C[8,5]: State 5 direct measurement mapping *)
    mC_Matrix[8, 6] :=   0.0000; (* C[8,6]: State 6 direct measurement mapping *)
    mC_Matrix[8, 7] :=   0.0000; (* C[8,7]: State 7 direct measurement mapping *)
    mC_Matrix[8, 8] :=   1.0000; (* C[8,8]: State 8 direct measurement mapping *)

    (* --- 4. DISCRETE DIRECT FEEDTHROUGH MATRIX D (8x4) --- *)
    mD_Matrix[1, 1] :=   0.0000; (* D[1,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[1, 2] :=   0.0000; (* D[1,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[1, 3] :=   0.0000; (* D[1,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[1, 4] :=   0.0000; (* D[1,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[2, 1] :=   0.0000; (* D[2,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[2, 2] :=   0.0000; (* D[2,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[2, 3] :=   0.0000; (* D[2,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[2, 4] :=   0.0000; (* D[2,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[3, 1] :=   0.0000; (* D[3,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[3, 2] :=   0.0000; (* D[3,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[3, 3] :=   0.0000; (* D[3,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[3, 4] :=   0.0000; (* D[3,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[4, 1] :=   0.0000; (* D[4,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[4, 2] :=   0.0000; (* D[4,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[4, 3] :=   0.0000; (* D[4,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[4, 4] :=   0.0000; (* D[4,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[5, 1] :=   0.0000; (* D[5,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[5, 2] :=   0.0000; (* D[5,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[5, 3] :=   0.0000; (* D[5,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[5, 4] :=   0.0000; (* D[5,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[6, 1] :=   0.0000; (* D[6,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[6, 2] :=   0.0000; (* D[6,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[6, 3] :=   0.0000; (* D[6,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[6, 4] :=   0.0000; (* D[6,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[7, 1] :=   0.0000; (* D[7,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[7, 2] :=   0.0000; (* D[7,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[7, 3] :=   0.0000; (* D[7,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[7, 4] :=   0.0000; (* D[7,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[8, 1] :=   0.0000; (* D[8,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[8, 2] :=   0.0000; (* D[8,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[8, 3] :=   0.0000; (* D[8,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[8, 4] :=   0.0000; (* D[8,4]: Strictly proper system direct transmission zero *)

    (* --- 5. STEADY-STATE KALMAN INNOVATION GAIN MATRIX K (8x8) --- *)
    mK_KalmanGain[1, 1] :=   0.1850; (* K[1,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 2] :=   0.0025; (* K[1,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 3] :=   0.0017; (* K[1,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 4] :=   0.0013; (* K[1,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 5] :=   0.0010; (* K[1,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 6] :=   0.0008; (* K[1,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 7] :=   0.0007; (* K[1,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 8] :=   0.0006; (* K[1,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 1] :=   0.0025; (* K[2,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 2] :=   0.1650; (* K[2,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 3] :=   0.0025; (* K[2,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 4] :=   0.0017; (* K[2,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 5] :=   0.0013; (* K[2,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 6] :=   0.0010; (* K[2,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 7] :=   0.0008; (* K[2,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 8] :=   0.0007; (* K[2,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 1] :=   0.0017; (* K[3,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 2] :=   0.0025; (* K[3,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 3] :=   0.2100; (* K[3,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 4] :=   0.0025; (* K[3,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 5] :=   0.0017; (* K[3,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 6] :=   0.0013; (* K[3,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 7] :=   0.0010; (* K[3,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 8] :=   0.0008; (* K[3,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 1] :=   0.0013; (* K[4,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 2] :=   0.0017; (* K[4,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 3] :=   0.0025; (* K[4,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 4] :=   0.2450; (* K[4,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 5] :=   0.0025; (* K[4,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 6] :=   0.0017; (* K[4,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 7] :=   0.0013; (* K[4,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 8] :=   0.0010; (* K[4,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 1] :=   0.0010; (* K[5,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 2] :=   0.0013; (* K[5,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 3] :=   0.0017; (* K[5,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 4] :=   0.0025; (* K[5,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 5] :=   0.1450; (* K[5,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 6] :=   0.0025; (* K[5,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 7] :=   0.0017; (* K[5,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 8] :=   0.0013; (* K[5,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 1] :=   0.0008; (* K[6,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 2] :=   0.0010; (* K[6,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 3] :=   0.0013; (* K[6,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 4] :=   0.0017; (* K[6,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 5] :=   0.0025; (* K[6,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 6] :=   0.1900; (* K[6,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 7] :=   0.0025; (* K[6,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 8] :=   0.0017; (* K[6,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 1] :=   0.0007; (* K[7,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 2] :=   0.0008; (* K[7,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 3] :=   0.0010; (* K[7,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 4] :=   0.0013; (* K[7,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 5] :=   0.0017; (* K[7,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 6] :=   0.0025; (* K[7,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 7] :=   0.2200; (* K[7,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 8] :=   0.0025; (* K[7,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 1] :=   0.0006; (* K[8,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 2] :=   0.0007; (* K[8,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 3] :=   0.0008; (* K[8,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 4] :=   0.0010; (* K[8,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 5] :=   0.0013; (* K[8,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 6] :=   0.0017; (* K[8,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 7] :=   0.0025; (* K[8,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 8] :=   0.1250; (* K[8,8]: Kalman filter innovation filter gain *)

    (* --- 6. MPC QUADRATIC STATE ERROR WEIGHTING MATRIX Q (8x8) --- *)
    mQ_StateWeight[1, 1] :=    12.50; (* Q[1,1]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 2] :=     0.00; (* Q[1,2]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 3] :=     0.00; (* Q[1,3]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 4] :=     0.00; (* Q[1,4]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 5] :=     0.00; (* Q[1,5]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 6] :=     0.00; (* Q[1,6]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 7] :=     0.00; (* Q[1,7]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 8] :=     0.00; (* Q[1,8]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[2, 1] :=     0.00; (* Q[2,1]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 2] :=     8.50; (* Q[2,2]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 3] :=     0.00; (* Q[2,3]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 4] :=     0.00; (* Q[2,4]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 5] :=     0.00; (* Q[2,5]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 6] :=     0.00; (* Q[2,6]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 7] :=     0.00; (* Q[2,7]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 8] :=     0.00; (* Q[2,8]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[3, 1] :=     0.00; (* Q[3,1]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 2] :=     0.00; (* Q[3,2]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 3] :=    25.00; (* Q[3,3]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 4] :=     0.00; (* Q[3,4]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 5] :=     0.00; (* Q[3,5]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 6] :=     0.00; (* Q[3,6]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 7] :=     0.00; (* Q[3,7]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 8] :=     0.00; (* Q[3,8]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[4, 1] :=     0.00; (* Q[4,1]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 2] :=     0.00; (* Q[4,2]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 3] :=     0.00; (* Q[4,3]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 4] :=    45.00; (* Q[4,4]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 5] :=     0.00; (* Q[4,5]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 6] :=     0.00; (* Q[4,6]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 7] :=     0.00; (* Q[4,7]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 8] :=     0.00; (* Q[4,8]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[5, 1] :=     0.00; (* Q[5,1]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 2] :=     0.00; (* Q[5,2]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 3] :=     0.00; (* Q[5,3]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 4] :=     0.00; (* Q[5,4]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 5] :=    35.00; (* Q[5,5]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 6] :=     0.00; (* Q[5,6]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 7] :=     0.00; (* Q[5,7]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 8] :=     0.00; (* Q[5,8]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[6, 1] :=     0.00; (* Q[6,1]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 2] :=     0.00; (* Q[6,2]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 3] :=     0.00; (* Q[6,3]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 4] :=     0.00; (* Q[6,4]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 5] :=     0.00; (* Q[6,5]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 6] :=    18.00; (* Q[6,6]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 7] :=     0.00; (* Q[6,7]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 8] :=     0.00; (* Q[6,8]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[7, 1] :=     0.00; (* Q[7,1]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 2] :=     0.00; (* Q[7,2]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 3] :=     0.00; (* Q[7,3]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 4] :=     0.00; (* Q[7,4]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 5] :=     0.00; (* Q[7,5]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 6] :=     0.00; (* Q[7,6]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 7] :=    65.00; (* Q[7,7]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 8] :=     0.00; (* Q[7,8]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[8, 1] :=     0.00; (* Q[8,1]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 2] :=     0.00; (* Q[8,2]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 3] :=     0.00; (* Q[8,3]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 4] :=     0.00; (* Q[8,4]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 5] :=     0.00; (* Q[8,5]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 6] :=     0.00; (* Q[8,6]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 7] :=     0.00; (* Q[8,7]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 8] :=    15.00; (* Q[8,8]: State 8 quadratic tracking error penalty *)

    (* --- 7. MPC QUADRATIC ACTUATOR RATE PENALTY MATRIX R (4x4) --- *)
    mR_ActuatorWeight[1, 1] :=     4.50; (* R[1,1]: Actuator 1 effort & slew penalty *)
    mR_ActuatorWeight[1, 2] :=     0.00; (* R[1,2]: Actuator 1 effort & slew penalty *)
    mR_ActuatorWeight[1, 3] :=     0.00; (* R[1,3]: Actuator 1 effort & slew penalty *)
    mR_ActuatorWeight[1, 4] :=     0.00; (* R[1,4]: Actuator 1 effort & slew penalty *)
    mR_ActuatorWeight[2, 1] :=     0.00; (* R[2,1]: Actuator 2 effort & slew penalty *)
    mR_ActuatorWeight[2, 2] :=     3.80; (* R[2,2]: Actuator 2 effort & slew penalty *)
    mR_ActuatorWeight[2, 3] :=     0.00; (* R[2,3]: Actuator 2 effort & slew penalty *)
    mR_ActuatorWeight[2, 4] :=     0.00; (* R[2,4]: Actuator 2 effort & slew penalty *)
    mR_ActuatorWeight[3, 1] :=     0.00; (* R[3,1]: Actuator 3 effort & slew penalty *)
    mR_ActuatorWeight[3, 2] :=     0.00; (* R[3,2]: Actuator 3 effort & slew penalty *)
    mR_ActuatorWeight[3, 3] :=     2.20; (* R[3,3]: Actuator 3 effort & slew penalty *)
    mR_ActuatorWeight[3, 4] :=     0.00; (* R[3,4]: Actuator 3 effort & slew penalty *)
    mR_ActuatorWeight[4, 1] :=     0.00; (* R[4,1]: Actuator 4 effort & slew penalty *)
    mR_ActuatorWeight[4, 2] :=     0.00; (* R[4,2]: Actuator 4 effort & slew penalty *)
    mR_ActuatorWeight[4, 3] :=     0.00; (* R[4,3]: Actuator 4 effort & slew penalty *)
    mR_ActuatorWeight[4, 4] :=     1.80; (* R[4,4]: Actuator 4 effort & slew penalty *)

    (* --- 8. MPC RICCATI TERMINAL STATE COST MATRIX P (8x8) --- *)
    mP_TerminalWeight[1, 1] :=    28.50; (* P[1,1]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 2] :=     0.00; (* P[1,2]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 3] :=     0.00; (* P[1,3]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 4] :=     0.00; (* P[1,4]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 5] :=     0.00; (* P[1,5]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 6] :=     0.00; (* P[1,6]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 7] :=     0.00; (* P[1,7]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 8] :=     0.00; (* P[1,8]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[2, 1] :=     0.00; (* P[2,1]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 2] :=    19.50; (* P[2,2]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 3] :=     0.00; (* P[2,3]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 4] :=     0.00; (* P[2,4]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 5] :=     0.00; (* P[2,5]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 6] :=     0.00; (* P[2,6]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 7] :=     0.00; (* P[2,7]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 8] :=     0.00; (* P[2,8]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[3, 1] :=     0.00; (* P[3,1]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 2] :=     0.00; (* P[3,2]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 3] :=    55.00; (* P[3,3]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 4] :=     0.00; (* P[3,4]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 5] :=     0.00; (* P[3,5]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 6] :=     0.00; (* P[3,6]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 7] :=     0.00; (* P[3,7]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 8] :=     0.00; (* P[3,8]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[4, 1] :=     0.00; (* P[4,1]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 2] :=     0.00; (* P[4,2]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 3] :=     0.00; (* P[4,3]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 4] :=    95.00; (* P[4,4]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 5] :=     0.00; (* P[4,5]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 6] :=     0.00; (* P[4,6]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 7] :=     0.00; (* P[4,7]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 8] :=     0.00; (* P[4,8]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[5, 1] :=     0.00; (* P[5,1]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 2] :=     0.00; (* P[5,2]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 3] :=     0.00; (* P[5,3]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 4] :=     0.00; (* P[5,4]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 5] :=    78.00; (* P[5,5]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 6] :=     0.00; (* P[5,6]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 7] :=     0.00; (* P[5,7]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 8] :=     0.00; (* P[5,8]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[6, 1] :=     0.00; (* P[6,1]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 2] :=     0.00; (* P[6,2]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 3] :=     0.00; (* P[6,3]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 4] :=     0.00; (* P[6,4]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 5] :=     0.00; (* P[6,5]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 6] :=    42.00; (* P[6,6]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 7] :=     0.00; (* P[6,7]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 8] :=     0.00; (* P[6,8]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[7, 1] :=     0.00; (* P[7,1]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 2] :=     0.00; (* P[7,2]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 3] :=     0.00; (* P[7,3]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 4] :=     0.00; (* P[7,4]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 5] :=     0.00; (* P[7,5]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 6] :=     0.00; (* P[7,6]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 7] :=   145.00; (* P[7,7]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 8] :=     0.00; (* P[7,8]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[8, 1] :=     0.00; (* P[8,1]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 2] :=     0.00; (* P[8,2]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 3] :=     0.00; (* P[8,3]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 4] :=     0.00; (* P[8,4]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 5] :=     0.00; (* P[8,5]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 6] :=     0.00; (* P[8,6]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 7] :=     0.00; (* P[8,7]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 8] :=    35.00; (* P[8,8]: Terminal stage 8 stability Lyapunov weight *)

    (* --- 9. NOMINAL STATE REFERENCE VECTOR aX_Reference [1..8] --- *)
    aX_Reference[1] :=  185.00; (* x1 ref: Nominal parison extrusion melt velocity [mm/s] *)
    aX_Reference[2] :=  145.00; (* x2 ref: Target outer diameter die swell ratio [%] *)
    aX_Reference[3] :=  210.00; (* x3 ref: Target parison die head melt pressure [bar] *)
    aX_Reference[4] :=   12.00; (* x4 ref: Target high-pressure main expansion needle blow [bar] *)
    aX_Reference[5] :=  198.50; (* x5 ref: Target bottom pinch-off weld seam interface temp [deg C] *)
    aX_Reference[6] :=   45.00; (* x6 ref: Target cryogenic nitrogen heat extraction rate [kW] *)
    aX_Reference[7] := 3200.00; (* x7 ref: Target pinch-off zone wall thickness [um] *)
    aX_Reference[8] := 2000.00; (* x8 ref: Target clamping toggle lockup tonnage [kN] *)

    (* --- 10. NOMINAL CONTROL INPUT REFERENCE VECTOR aU_Reference [1..4] --- *)
    aU_Reference[1] :=    3.25; (* u1 ref: Nominal axial WDS die gap [mm] *)
    aU_Reference[2] :=    0.00; (* u2 ref: Nominal dynamic PWDS radial ring deformation [%] *)
    aU_Reference[3] :=   12.00; (* u3 ref: Nominal main blow pressure valve setpoint [bar] *)
    aU_Reference[4] :=   65.00; (* u4 ref: Nominal cryogenic N2 circulation valve setpoint [%] *)

    (* --- 11. 128-POINT DYNAMIC PARISON WALL THICKNESS CALIBRATED PROFILE PROGRAM --- *)
    (* Master program for 50-Liter Automotive Multi-Layer Fuel Tank:                   *)
    (* Points 001..018: Tank Neck & Filler Spud (Reinforced heavy wall, WDS = 4.8..5.8 mm) *)
    (* Points 019..052: Upper Saddle Chamber (Asymmetric corner stretch, PWDS active)  *)
    (* Points 053..092: Lower Main Fuel Reservoir & Pump Module Well (High blow-ratio) *)
    (* Points 093..128: Bottom Pinch-off Weld Seam & Tail Flash (Impact reinforcement) *)
    aParisonWDS_SetProfile[  1]     :=  5.600; (* Pt   1: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  1] :=   0.00; (* Pt   1: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  1]      :=   3.200; (* Pt   1: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  1]  :=   0.005; (* Pt   1: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  2]     :=  5.547; (* Pt   2: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  2] :=   0.92; (* Pt   2: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  2]      :=   3.200; (* Pt   2: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  2]  :=   0.005; (* Pt   2: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  3]     :=  5.494; (* Pt   3: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  3] :=   1.81; (* Pt   3: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  3]      :=   3.200; (* Pt   3: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  3]  :=   0.005; (* Pt   3: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  4]     :=  5.441; (* Pt   4: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  4] :=   2.63; (* Pt   4: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  4]      :=   3.200; (* Pt   4: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  4]  :=   0.005; (* Pt   4: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  5]     :=  5.388; (* Pt   5: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  5] :=   3.37; (* Pt   5: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  5]      :=   3.200; (* Pt   5: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  5]  :=   0.005; (* Pt   5: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  6]     :=  5.335; (* Pt   6: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  6] :=   3.99; (* Pt   6: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  6]      :=   3.200; (* Pt   6: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  6]  :=   0.005; (* Pt   6: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  7]     :=  5.282; (* Pt   7: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  7] :=   4.48; (* Pt   7: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  7]      :=   3.200; (* Pt   7: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  7]  :=   0.005; (* Pt   7: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  8]     :=  5.229; (* Pt   8: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  8] :=   4.81; (* Pt   8: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  8]      :=   3.200; (* Pt   8: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  8]  :=   0.005; (* Pt   8: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  9]     :=  5.176; (* Pt   9: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  9] :=   4.98; (* Pt   9: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  9]      :=   3.200; (* Pt   9: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  9]  :=   0.005; (* Pt   9: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 10]     :=  5.124; (* Pt  10: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 10] :=   4.98; (* Pt  10: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 10]      :=   3.200; (* Pt  10: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 10]  :=   0.005; (* Pt  10: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 11]     :=  5.071; (* Pt  11: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 11] :=   4.81; (* Pt  11: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 11]      :=   3.200; (* Pt  11: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 11]  :=   0.005; (* Pt  11: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 12]     :=  5.018; (* Pt  12: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 12] :=   4.48; (* Pt  12: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 12]      :=   3.200; (* Pt  12: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 12]  :=   0.005; (* Pt  12: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 13]     :=  4.965; (* Pt  13: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 13] :=   3.99; (* Pt  13: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 13]      :=   3.200; (* Pt  13: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 13]  :=   0.005; (* Pt  13: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 14]     :=  4.912; (* Pt  14: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 14] :=   3.37; (* Pt  14: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 14]      :=   3.200; (* Pt  14: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 14]  :=   0.005; (* Pt  14: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 15]     :=  4.859; (* Pt  15: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 15] :=   2.63; (* Pt  15: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 15]      :=   3.200; (* Pt  15: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 15]  :=   0.005; (* Pt  15: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 16]     :=  4.806; (* Pt  16: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 16] :=   1.81; (* Pt  16: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 16]      :=   3.200; (* Pt  16: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 16]  :=   0.005; (* Pt  16: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 17]     :=  4.753; (* Pt  17: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 17] :=   0.92; (* Pt  17: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 17]      :=   3.200; (* Pt  17: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 17]  :=   0.005; (* Pt  17: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 18]     :=  4.700; (* Pt  18: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 18] :=   0.00; (* Pt  18: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 18]      :=   3.200; (* Pt  18: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 18]  :=   0.005; (* Pt  18: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 19]     :=  4.534; (* Pt  19: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 19] :=   3.40; (* Pt  19: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 19]      :=   3.200; (* Pt  19: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 19]  :=   0.005; (* Pt  19: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 20]     :=  4.369; (* Pt  20: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 20] :=   6.68; (* Pt  20: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 20]      :=   3.200; (* Pt  20: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 20]  :=   0.005; (* Pt  20: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 21]     :=  4.207; (* Pt  21: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 21] :=   9.74; (* Pt  21: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 21]      :=   3.200; (* Pt  21: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 21]  :=   0.005; (* Pt  21: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 22]     :=  4.050; (* Pt  22: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 22] :=  12.46; (* Pt  22: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 22]      :=   3.200; (* Pt  22: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 22]  :=   0.005; (* Pt  22: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 23]     :=  3.898; (* Pt  23: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 23] :=  14.76; (* Pt  23: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 23]      :=   3.200; (* Pt  23: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 23]  :=   0.005; (* Pt  23: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 24]     :=  3.752; (* Pt  24: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 24] :=  16.56; (* Pt  24: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 24]      :=   3.200; (* Pt  24: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 24]  :=   0.005; (* Pt  24: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 25]     :=  3.615; (* Pt  25: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 25] :=  17.79; (* Pt  25: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 25]      :=   3.200; (* Pt  25: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 25]  :=   0.005; (* Pt  25: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 26]     :=  3.487; (* Pt  26: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 26] :=  18.42; (* Pt  26: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 26]      :=   3.200; (* Pt  26: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 26]  :=   0.005; (* Pt  26: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 27]     :=  3.370; (* Pt  27: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 27] :=  18.42; (* Pt  27: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 27]      :=   3.200; (* Pt  27: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 27]  :=   0.005; (* Pt  27: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 28]     :=  3.264; (* Pt  28: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 28] :=  17.79; (* Pt  28: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 28]      :=   3.200; (* Pt  28: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 28]  :=   0.005; (* Pt  28: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 29]     :=  3.170; (* Pt  29: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 29] :=  16.56; (* Pt  29: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 29]      :=   3.200; (* Pt  29: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 29]  :=   0.005; (* Pt  29: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 30]     :=  3.089; (* Pt  30: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 30] :=  14.76; (* Pt  30: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 30]      :=   3.200; (* Pt  30: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 30]  :=   0.005; (* Pt  30: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 31]     :=  3.022; (* Pt  31: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 31] :=  12.46; (* Pt  31: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 31]      :=   3.200; (* Pt  31: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 31]  :=   0.005; (* Pt  31: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 32]     :=  2.969; (* Pt  32: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 32] :=   9.74; (* Pt  32: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 32]      :=   3.200; (* Pt  32: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 32]  :=   0.005; (* Pt  32: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 33]     :=  2.931; (* Pt  33: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 33] :=   6.68; (* Pt  33: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 33]      :=   3.200; (* Pt  33: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 33]  :=   0.005; (* Pt  33: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 34]     :=  2.908; (* Pt  34: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 34] :=   3.40; (* Pt  34: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 34]      :=   3.200; (* Pt  34: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 34]  :=   0.005; (* Pt  34: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 35]     :=  2.900; (* Pt  35: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 35] :=   0.00; (* Pt  35: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 35]      :=   3.200; (* Pt  35: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 35]  :=   0.005; (* Pt  35: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 36]     :=  2.908; (* Pt  36: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 36] :=  -3.40; (* Pt  36: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 36]      :=   3.200; (* Pt  36: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 36]  :=   0.005; (* Pt  36: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 37]     :=  2.931; (* Pt  37: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 37] :=  -6.68; (* Pt  37: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 37]      :=   3.200; (* Pt  37: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 37]  :=   0.005; (* Pt  37: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 38]     :=  2.969; (* Pt  38: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 38] :=  -9.74; (* Pt  38: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 38]      :=   3.200; (* Pt  38: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 38]  :=   0.005; (* Pt  38: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 39]     :=  3.022; (* Pt  39: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 39] := -12.46; (* Pt  39: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 39]      :=   3.200; (* Pt  39: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 39]  :=   0.005; (* Pt  39: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 40]     :=  3.089; (* Pt  40: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 40] := -14.76; (* Pt  40: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 40]      :=   3.200; (* Pt  40: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 40]  :=   0.005; (* Pt  40: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 41]     :=  3.170; (* Pt  41: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 41] := -16.56; (* Pt  41: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 41]      :=   3.200; (* Pt  41: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 41]  :=   0.005; (* Pt  41: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 42]     :=  3.264; (* Pt  42: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 42] := -17.79; (* Pt  42: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 42]      :=   3.200; (* Pt  42: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 42]  :=   0.005; (* Pt  42: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 43]     :=  3.370; (* Pt  43: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 43] := -18.42; (* Pt  43: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 43]      :=   3.200; (* Pt  43: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 43]  :=   0.005; (* Pt  43: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 44]     :=  3.487; (* Pt  44: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 44] := -18.42; (* Pt  44: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 44]      :=   3.200; (* Pt  44: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 44]  :=   0.005; (* Pt  44: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 45]     :=  3.615; (* Pt  45: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 45] := -17.79; (* Pt  45: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 45]      :=   3.200; (* Pt  45: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 45]  :=   0.005; (* Pt  45: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 46]     :=  3.752; (* Pt  46: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 46] := -16.56; (* Pt  46: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 46]      :=   3.200; (* Pt  46: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 46]  :=   0.005; (* Pt  46: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 47]     :=  3.898; (* Pt  47: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 47] := -14.76; (* Pt  47: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 47]      :=   3.200; (* Pt  47: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 47]  :=   0.005; (* Pt  47: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 48]     :=  4.050; (* Pt  48: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 48] := -12.46; (* Pt  48: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 48]      :=   3.200; (* Pt  48: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 48]  :=   0.005; (* Pt  48: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 49]     :=  4.207; (* Pt  49: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 49] :=  -9.74; (* Pt  49: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 49]      :=   3.200; (* Pt  49: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 49]  :=   0.005; (* Pt  49: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 50]     :=  4.369; (* Pt  50: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 50] :=  -6.68; (* Pt  50: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 50]      :=   3.200; (* Pt  50: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 50]  :=   0.005; (* Pt  50: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 51]     :=  4.534; (* Pt  51: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 51] :=  -3.40; (* Pt  51: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 51]      :=   3.200; (* Pt  51: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 51]  :=   0.005; (* Pt  51: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 52]     :=  4.700; (* Pt  52: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 52] :=  -0.00; (* Pt  52: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 52]      :=   3.200; (* Pt  52: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 52]  :=   0.005; (* Pt  52: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 53]     :=  2.967; (* Pt  53: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 53] := -11.96; (* Pt  53: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 53]      :=   3.200; (* Pt  53: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 53]  :=   0.005; (* Pt  53: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 54]     :=  3.033; (* Pt  54: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 54] := -11.85; (* Pt  54: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 54]      :=   3.200; (* Pt  54: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 54]  :=   0.005; (* Pt  54: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 55]     :=  3.098; (* Pt  55: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 55] := -11.67; (* Pt  55: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 55]      :=   3.200; (* Pt  55: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 55]  :=   0.005; (* Pt  55: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 56]     :=  3.163; (* Pt  56: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 56] := -11.41; (* Pt  56: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 56]      :=   3.200; (* Pt  56: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 56]  :=   0.005; (* Pt  56: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 57]     :=  3.225; (* Pt  57: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 57] := -11.09; (* Pt  57: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 57]      :=   3.200; (* Pt  57: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 57]  :=   0.005; (* Pt  57: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 58]     :=  3.286; (* Pt  58: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 58] := -10.69; (* Pt  58: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 58]      :=   3.200; (* Pt  58: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 58]  :=   0.005; (* Pt  58: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 59]     :=  3.344; (* Pt  59: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 59] := -10.23; (* Pt  59: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 59]      :=   3.200; (* Pt  59: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 59]  :=   0.005; (* Pt  59: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 60]     :=  3.400; (* Pt  60: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 60] :=  -9.71; (* Pt  60: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 60]      :=   3.200; (* Pt  60: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 60]  :=   0.005; (* Pt  60: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 61]     :=  3.452; (* Pt  61: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 61] :=  -9.12; (* Pt  61: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 61]      :=   3.200; (* Pt  61: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 61]  :=   0.005; (* Pt  61: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 62]     :=  3.501; (* Pt  62: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 62] :=  -8.49; (* Pt  62: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 62]      :=   3.200; (* Pt  62: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 62]  :=   0.005; (* Pt  62: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 63]     :=  3.546; (* Pt  63: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 63] :=  -7.79; (* Pt  63: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 63]      :=   3.200; (* Pt  63: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 63]  :=   0.005; (* Pt  63: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 64]     :=  3.588; (* Pt  64: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 64] :=  -7.05; (* Pt  64: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 64]      :=   3.200; (* Pt  64: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 64]  :=   0.005; (* Pt  64: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 65]     :=  3.625; (* Pt  65: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 65] :=  -6.27; (* Pt  65: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 65]      :=   3.200; (* Pt  65: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 65]  :=   0.005; (* Pt  65: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 66]     :=  3.657; (* Pt  66: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 66] :=  -5.45; (* Pt  66: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 66]      :=   3.200; (* Pt  66: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 66]  :=   0.005; (* Pt  66: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 67]     :=  3.685; (* Pt  67: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 67] :=  -4.59; (* Pt  67: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 67]      :=   3.200; (* Pt  67: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 67]  :=   0.005; (* Pt  67: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 68]     :=  3.708; (* Pt  68: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 68] :=  -3.71; (* Pt  68: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 68]      :=   3.200; (* Pt  68: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 68]  :=   0.005; (* Pt  68: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 69]     :=  3.727; (* Pt  69: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 69] :=  -2.80; (* Pt  69: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 69]      :=   3.200; (* Pt  69: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 69]  :=   0.005; (* Pt  69: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 70]     :=  3.740; (* Pt  70: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 70] :=  -1.88; (* Pt  70: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 70]      :=   3.200; (* Pt  70: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 70]  :=   0.005; (* Pt  70: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 71]     :=  3.747; (* Pt  71: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 71] :=  -0.94; (* Pt  71: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 71]      :=   3.200; (* Pt  71: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 71]  :=   0.005; (* Pt  71: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 72]     :=  3.750; (* Pt  72: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 72] :=  -0.00; (* Pt  72: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 72]      :=   3.200; (* Pt  72: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 72]  :=   0.005; (* Pt  72: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 73]     :=  3.747; (* Pt  73: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 73] :=   0.94; (* Pt  73: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 73]      :=   3.200; (* Pt  73: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 73]  :=   0.005; (* Pt  73: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 74]     :=  3.740; (* Pt  74: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 74] :=   1.88; (* Pt  74: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 74]      :=   3.200; (* Pt  74: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 74]  :=   0.005; (* Pt  74: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 75]     :=  3.727; (* Pt  75: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 75] :=   2.80; (* Pt  75: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 75]      :=   3.200; (* Pt  75: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 75]  :=   0.005; (* Pt  75: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 76]     :=  3.708; (* Pt  76: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 76] :=   3.71; (* Pt  76: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 76]      :=   3.200; (* Pt  76: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 76]  :=   0.005; (* Pt  76: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 77]     :=  3.685; (* Pt  77: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 77] :=   4.59; (* Pt  77: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 77]      :=   3.200; (* Pt  77: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 77]  :=   0.005; (* Pt  77: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 78]     :=  3.657; (* Pt  78: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 78] :=   5.45; (* Pt  78: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 78]      :=   3.200; (* Pt  78: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 78]  :=   0.005; (* Pt  78: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 79]     :=  3.625; (* Pt  79: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 79] :=   6.27; (* Pt  79: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 79]      :=   3.200; (* Pt  79: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 79]  :=   0.005; (* Pt  79: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 80]     :=  3.588; (* Pt  80: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 80] :=   7.05; (* Pt  80: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 80]      :=   3.200; (* Pt  80: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 80]  :=   0.005; (* Pt  80: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 81]     :=  3.546; (* Pt  81: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 81] :=   7.79; (* Pt  81: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 81]      :=   3.200; (* Pt  81: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 81]  :=   0.005; (* Pt  81: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 82]     :=  3.501; (* Pt  82: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 82] :=   8.49; (* Pt  82: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 82]      :=   3.200; (* Pt  82: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 82]  :=   0.005; (* Pt  82: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 83]     :=  3.452; (* Pt  83: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 83] :=   9.12; (* Pt  83: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 83]      :=   3.200; (* Pt  83: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 83]  :=   0.005; (* Pt  83: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 84]     :=  3.400; (* Pt  84: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 84] :=   9.71; (* Pt  84: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 84]      :=   3.200; (* Pt  84: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 84]  :=   0.005; (* Pt  84: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 85]     :=  3.344; (* Pt  85: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 85] :=  10.23; (* Pt  85: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 85]      :=   3.200; (* Pt  85: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 85]  :=   0.005; (* Pt  85: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 86]     :=  3.286; (* Pt  86: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 86] :=  10.69; (* Pt  86: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 86]      :=   3.200; (* Pt  86: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 86]  :=   0.005; (* Pt  86: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 87]     :=  3.225; (* Pt  87: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 87] :=  11.09; (* Pt  87: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 87]      :=   3.200; (* Pt  87: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 87]  :=   0.005; (* Pt  87: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 88]     :=  3.163; (* Pt  88: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 88] :=  11.41; (* Pt  88: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 88]      :=   3.200; (* Pt  88: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 88]  :=   0.005; (* Pt  88: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 89]     :=  3.098; (* Pt  89: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 89] :=  11.67; (* Pt  89: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 89]      :=   3.200; (* Pt  89: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 89]  :=   0.005; (* Pt  89: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 90]     :=  3.033; (* Pt  90: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 90] :=  11.85; (* Pt  90: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 90]      :=   3.200; (* Pt  90: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 90]  :=   0.005; (* Pt  90: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 91]     :=  2.967; (* Pt  91: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 91] :=  11.96; (* Pt  91: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 91]      :=   3.200; (* Pt  91: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 91]  :=   0.005; (* Pt  91: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 92]     :=  2.900; (* Pt  92: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 92] :=  12.00; (* Pt  92: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 92]      :=   3.200; (* Pt  92: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 92]  :=   0.005; (* Pt  92: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 93]     :=  3.801; (* Pt  93: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 93] :=   0.70; (* Pt  93: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 93]      :=   3.200; (* Pt  93: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 93]  :=   0.005; (* Pt  93: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 94]     :=  3.853; (* Pt  94: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 94] :=   1.39; (* Pt  94: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 94]      :=   3.200; (* Pt  94: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 94]  :=   0.005; (* Pt  94: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 95]     :=  3.904; (* Pt  95: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 95] :=   2.07; (* Pt  95: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 95]      :=   3.200; (* Pt  95: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 95]  :=   0.005; (* Pt  95: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 96]     :=  3.956; (* Pt  96: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 96] :=   2.74; (* Pt  96: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 96]      :=   3.200; (* Pt  96: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 96]  :=   0.005; (* Pt  96: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 97]     :=  4.007; (* Pt  97: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 97] :=   3.38; (* Pt  97: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 97]      :=   3.200; (* Pt  97: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 97]  :=   0.005; (* Pt  97: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 98]     :=  4.058; (* Pt  98: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 98] :=   4.00; (* Pt  98: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 98]      :=   3.200; (* Pt  98: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 98]  :=   0.005; (* Pt  98: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 99]     :=  4.110; (* Pt  99: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 99] :=   4.59; (* Pt  99: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 99]      :=   3.200; (* Pt  99: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 99]  :=   0.005; (* Pt  99: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[100]     :=  4.161; (* Pt 100: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[100] :=   5.14; (* Pt 100: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[100]      :=   3.200; (* Pt 100: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[100]  :=   0.005; (* Pt 100: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[101]     :=  4.213; (* Pt 101: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[101] :=   5.66; (* Pt 101: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[101]      :=   3.200; (* Pt 101: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[101]  :=   0.005; (* Pt 101: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[102]     :=  4.264; (* Pt 102: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[102] :=   6.13; (* Pt 102: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[102]      :=   3.200; (* Pt 102: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[102]  :=   0.005; (* Pt 102: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[103]     :=  4.315; (* Pt 103: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[103] :=   6.55; (* Pt 103: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[103]      :=   3.200; (* Pt 103: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[103]  :=   0.005; (* Pt 103: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[104]     :=  4.367; (* Pt 104: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[104] :=   6.93; (* Pt 104: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[104]      :=   3.200; (* Pt 104: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[104]  :=   0.005; (* Pt 104: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[105]     :=  4.418; (* Pt 105: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[105] :=   7.25; (* Pt 105: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[105]      :=   3.200; (* Pt 105: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[105]  :=   0.005; (* Pt 105: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[106]     :=  4.469; (* Pt 106: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[106] :=   7.52; (* Pt 106: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[106]      :=   3.200; (* Pt 106: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[106]  :=   0.005; (* Pt 106: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[107]     :=  4.521; (* Pt 107: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[107] :=   7.73; (* Pt 107: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[107]      :=   3.200; (* Pt 107: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[107]  :=   0.005; (* Pt 107: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[108]     :=  4.572; (* Pt 108: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[108] :=   7.88; (* Pt 108: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[108]      :=   3.200; (* Pt 108: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[108]  :=   0.005; (* Pt 108: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[109]     :=  4.624; (* Pt 109: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[109] :=   7.97; (* Pt 109: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[109]      :=   3.200; (* Pt 109: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[109]  :=   0.005; (* Pt 109: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[110]     :=  4.675; (* Pt 110: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[110] :=   8.00; (* Pt 110: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[110]      :=   3.200; (* Pt 110: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[110]  :=   0.005; (* Pt 110: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[111]     :=  4.726; (* Pt 111: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[111] :=   7.97; (* Pt 111: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[111]      :=   3.200; (* Pt 111: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[111]  :=   0.005; (* Pt 111: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[112]     :=  4.778; (* Pt 112: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[112] :=   7.88; (* Pt 112: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[112]      :=   3.200; (* Pt 112: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[112]  :=   0.005; (* Pt 112: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[113]     :=  4.829; (* Pt 113: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[113] :=   7.73; (* Pt 113: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[113]      :=   3.200; (* Pt 113: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[113]  :=   0.005; (* Pt 113: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[114]     :=  4.881; (* Pt 114: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[114] :=   7.52; (* Pt 114: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[114]      :=   3.200; (* Pt 114: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[114]  :=   0.005; (* Pt 114: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[115]     :=  4.932; (* Pt 115: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[115] :=   7.25; (* Pt 115: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[115]      :=   3.200; (* Pt 115: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[115]  :=   0.005; (* Pt 115: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[116]     :=  4.983; (* Pt 116: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[116] :=   6.93; (* Pt 116: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[116]      :=   3.200; (* Pt 116: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[116]  :=   0.005; (* Pt 116: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[117]     :=  5.035; (* Pt 117: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[117] :=   6.55; (* Pt 117: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[117]      :=   3.200; (* Pt 117: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[117]  :=   0.005; (* Pt 117: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[118]     :=  5.086; (* Pt 118: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[118] :=   6.13; (* Pt 118: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[118]      :=   3.200; (* Pt 118: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[118]  :=   0.005; (* Pt 118: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[119]     :=  5.138; (* Pt 119: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[119] :=   5.66; (* Pt 119: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[119]      :=   3.200; (* Pt 119: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[119]  :=   0.005; (* Pt 119: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[120]     :=  5.189; (* Pt 120: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[120] :=   5.14; (* Pt 120: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[120]      :=   3.200; (* Pt 120: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[120]  :=   0.005; (* Pt 120: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[121]     :=  5.240; (* Pt 121: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[121] :=   4.59; (* Pt 121: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[121]      :=   3.200; (* Pt 121: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[121]  :=   0.005; (* Pt 121: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[122]     :=  5.292; (* Pt 122: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[122] :=   4.00; (* Pt 122: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[122]      :=   3.200; (* Pt 122: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[122]  :=   0.005; (* Pt 122: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[123]     :=  5.343; (* Pt 123: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[123] :=   3.38; (* Pt 123: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[123]      :=   3.200; (* Pt 123: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[123]  :=   0.005; (* Pt 123: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[124]     :=  5.394; (* Pt 124: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[124] :=   2.74; (* Pt 124: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[124]      :=   3.200; (* Pt 124: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[124]  :=   0.005; (* Pt 124: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[125]     :=  5.446; (* Pt 125: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[125] :=   2.07; (* Pt 125: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[125]      :=   3.200; (* Pt 125: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[125]  :=   0.005; (* Pt 125: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[126]     :=  5.497; (* Pt 126: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[126] :=   1.39; (* Pt 126: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[126]      :=   3.200; (* Pt 126: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[126]  :=   0.005; (* Pt 126: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[127]     :=  5.549; (* Pt 127: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[127] :=   0.70; (* Pt 127: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[127]      :=   3.200; (* Pt 127: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[127]  :=   0.005; (* Pt 127: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[128]     :=  5.600; (* Pt 128: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[128] :=   0.00; (* Pt 128: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[128]      :=   3.200; (* Pt 128: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[128]  :=   0.005; (* Pt 128: Baseline wall thickness variance [mm2] *)

    (* --- 12. INITIALIZE MPC PREDICTION TRAJECTORIES (Horizon N=8) --- *)
    aX_Traj[0, 1] := aX_Reference[1]; (* Horizon stage 0, State 1 initial estimate *)
    aX_Traj[0, 2] := aX_Reference[2]; (* Horizon stage 0, State 2 initial estimate *)
    aX_Traj[0, 3] := aX_Reference[3]; (* Horizon stage 0, State 3 initial estimate *)
    aX_Traj[0, 4] := aX_Reference[4]; (* Horizon stage 0, State 4 initial estimate *)
    aX_Traj[0, 5] := aX_Reference[5]; (* Horizon stage 0, State 5 initial estimate *)
    aX_Traj[0, 6] := aX_Reference[6]; (* Horizon stage 0, State 6 initial estimate *)
    aX_Traj[0, 7] := aX_Reference[7]; (* Horizon stage 0, State 7 initial estimate *)
    aX_Traj[0, 8] := aX_Reference[8]; (* Horizon stage 0, State 8 initial estimate *)
    aX_Traj[1, 1] := aX_Reference[1]; (* Horizon stage 1, State 1 initial estimate *)
    aX_Traj[1, 2] := aX_Reference[2]; (* Horizon stage 1, State 2 initial estimate *)
    aX_Traj[1, 3] := aX_Reference[3]; (* Horizon stage 1, State 3 initial estimate *)
    aX_Traj[1, 4] := aX_Reference[4]; (* Horizon stage 1, State 4 initial estimate *)
    aX_Traj[1, 5] := aX_Reference[5]; (* Horizon stage 1, State 5 initial estimate *)
    aX_Traj[1, 6] := aX_Reference[6]; (* Horizon stage 1, State 6 initial estimate *)
    aX_Traj[1, 7] := aX_Reference[7]; (* Horizon stage 1, State 7 initial estimate *)
    aX_Traj[1, 8] := aX_Reference[8]; (* Horizon stage 1, State 8 initial estimate *)
    aX_Traj[2, 1] := aX_Reference[1]; (* Horizon stage 2, State 1 initial estimate *)
    aX_Traj[2, 2] := aX_Reference[2]; (* Horizon stage 2, State 2 initial estimate *)
    aX_Traj[2, 3] := aX_Reference[3]; (* Horizon stage 2, State 3 initial estimate *)
    aX_Traj[2, 4] := aX_Reference[4]; (* Horizon stage 2, State 4 initial estimate *)
    aX_Traj[2, 5] := aX_Reference[5]; (* Horizon stage 2, State 5 initial estimate *)
    aX_Traj[2, 6] := aX_Reference[6]; (* Horizon stage 2, State 6 initial estimate *)
    aX_Traj[2, 7] := aX_Reference[7]; (* Horizon stage 2, State 7 initial estimate *)
    aX_Traj[2, 8] := aX_Reference[8]; (* Horizon stage 2, State 8 initial estimate *)
    aX_Traj[3, 1] := aX_Reference[1]; (* Horizon stage 3, State 1 initial estimate *)
    aX_Traj[3, 2] := aX_Reference[2]; (* Horizon stage 3, State 2 initial estimate *)
    aX_Traj[3, 3] := aX_Reference[3]; (* Horizon stage 3, State 3 initial estimate *)
    aX_Traj[3, 4] := aX_Reference[4]; (* Horizon stage 3, State 4 initial estimate *)
    aX_Traj[3, 5] := aX_Reference[5]; (* Horizon stage 3, State 5 initial estimate *)
    aX_Traj[3, 6] := aX_Reference[6]; (* Horizon stage 3, State 6 initial estimate *)
    aX_Traj[3, 7] := aX_Reference[7]; (* Horizon stage 3, State 7 initial estimate *)
    aX_Traj[3, 8] := aX_Reference[8]; (* Horizon stage 3, State 8 initial estimate *)
    aX_Traj[4, 1] := aX_Reference[1]; (* Horizon stage 4, State 1 initial estimate *)
    aX_Traj[4, 2] := aX_Reference[2]; (* Horizon stage 4, State 2 initial estimate *)
    aX_Traj[4, 3] := aX_Reference[3]; (* Horizon stage 4, State 3 initial estimate *)
    aX_Traj[4, 4] := aX_Reference[4]; (* Horizon stage 4, State 4 initial estimate *)
    aX_Traj[4, 5] := aX_Reference[5]; (* Horizon stage 4, State 5 initial estimate *)
    aX_Traj[4, 6] := aX_Reference[6]; (* Horizon stage 4, State 6 initial estimate *)
    aX_Traj[4, 7] := aX_Reference[7]; (* Horizon stage 4, State 7 initial estimate *)
    aX_Traj[4, 8] := aX_Reference[8]; (* Horizon stage 4, State 8 initial estimate *)
    aX_Traj[5, 1] := aX_Reference[1]; (* Horizon stage 5, State 1 initial estimate *)
    aX_Traj[5, 2] := aX_Reference[2]; (* Horizon stage 5, State 2 initial estimate *)
    aX_Traj[5, 3] := aX_Reference[3]; (* Horizon stage 5, State 3 initial estimate *)
    aX_Traj[5, 4] := aX_Reference[4]; (* Horizon stage 5, State 4 initial estimate *)
    aX_Traj[5, 5] := aX_Reference[5]; (* Horizon stage 5, State 5 initial estimate *)
    aX_Traj[5, 6] := aX_Reference[6]; (* Horizon stage 5, State 6 initial estimate *)
    aX_Traj[5, 7] := aX_Reference[7]; (* Horizon stage 5, State 7 initial estimate *)
    aX_Traj[5, 8] := aX_Reference[8]; (* Horizon stage 5, State 8 initial estimate *)
    aX_Traj[6, 1] := aX_Reference[1]; (* Horizon stage 6, State 1 initial estimate *)
    aX_Traj[6, 2] := aX_Reference[2]; (* Horizon stage 6, State 2 initial estimate *)
    aX_Traj[6, 3] := aX_Reference[3]; (* Horizon stage 6, State 3 initial estimate *)
    aX_Traj[6, 4] := aX_Reference[4]; (* Horizon stage 6, State 4 initial estimate *)
    aX_Traj[6, 5] := aX_Reference[5]; (* Horizon stage 6, State 5 initial estimate *)
    aX_Traj[6, 6] := aX_Reference[6]; (* Horizon stage 6, State 6 initial estimate *)
    aX_Traj[6, 7] := aX_Reference[7]; (* Horizon stage 6, State 7 initial estimate *)
    aX_Traj[6, 8] := aX_Reference[8]; (* Horizon stage 6, State 8 initial estimate *)
    aX_Traj[7, 1] := aX_Reference[1]; (* Horizon stage 7, State 1 initial estimate *)
    aX_Traj[7, 2] := aX_Reference[2]; (* Horizon stage 7, State 2 initial estimate *)
    aX_Traj[7, 3] := aX_Reference[3]; (* Horizon stage 7, State 3 initial estimate *)
    aX_Traj[7, 4] := aX_Reference[4]; (* Horizon stage 7, State 4 initial estimate *)
    aX_Traj[7, 5] := aX_Reference[5]; (* Horizon stage 7, State 5 initial estimate *)
    aX_Traj[7, 6] := aX_Reference[6]; (* Horizon stage 7, State 6 initial estimate *)
    aX_Traj[7, 7] := aX_Reference[7]; (* Horizon stage 7, State 7 initial estimate *)
    aX_Traj[7, 8] := aX_Reference[8]; (* Horizon stage 7, State 8 initial estimate *)
    aX_Traj[8, 1] := aX_Reference[1]; (* Horizon stage 8, State 1 initial estimate *)
    aX_Traj[8, 2] := aX_Reference[2]; (* Horizon stage 8, State 2 initial estimate *)
    aX_Traj[8, 3] := aX_Reference[3]; (* Horizon stage 8, State 3 initial estimate *)
    aX_Traj[8, 4] := aX_Reference[4]; (* Horizon stage 8, State 4 initial estimate *)
    aX_Traj[8, 5] := aX_Reference[5]; (* Horizon stage 8, State 5 initial estimate *)
    aX_Traj[8, 6] := aX_Reference[6]; (* Horizon stage 8, State 6 initial estimate *)
    aX_Traj[8, 7] := aX_Reference[7]; (* Horizon stage 8, State 7 initial estimate *)
    aX_Traj[8, 8] := aX_Reference[8]; (* Horizon stage 8, State 8 initial estimate *)

    aU_Traj[0, 1] := aU_Reference[1]; (* Horizon stage 0, Control 1 initial estimate *)
    aU_Traj[0, 2] := aU_Reference[2]; (* Horizon stage 0, Control 2 initial estimate *)
    aU_Traj[0, 3] := aU_Reference[3]; (* Horizon stage 0, Control 3 initial estimate *)
    aU_Traj[0, 4] := aU_Reference[4]; (* Horizon stage 0, Control 4 initial estimate *)
    aU_Traj[1, 1] := aU_Reference[1]; (* Horizon stage 1, Control 1 initial estimate *)
    aU_Traj[1, 2] := aU_Reference[2]; (* Horizon stage 1, Control 2 initial estimate *)
    aU_Traj[1, 3] := aU_Reference[3]; (* Horizon stage 1, Control 3 initial estimate *)
    aU_Traj[1, 4] := aU_Reference[4]; (* Horizon stage 1, Control 4 initial estimate *)
    aU_Traj[2, 1] := aU_Reference[1]; (* Horizon stage 2, Control 1 initial estimate *)
    aU_Traj[2, 2] := aU_Reference[2]; (* Horizon stage 2, Control 2 initial estimate *)
    aU_Traj[2, 3] := aU_Reference[3]; (* Horizon stage 2, Control 3 initial estimate *)
    aU_Traj[2, 4] := aU_Reference[4]; (* Horizon stage 2, Control 4 initial estimate *)
    aU_Traj[3, 1] := aU_Reference[1]; (* Horizon stage 3, Control 1 initial estimate *)
    aU_Traj[3, 2] := aU_Reference[2]; (* Horizon stage 3, Control 2 initial estimate *)
    aU_Traj[3, 3] := aU_Reference[3]; (* Horizon stage 3, Control 3 initial estimate *)
    aU_Traj[3, 4] := aU_Reference[4]; (* Horizon stage 3, Control 4 initial estimate *)
    aU_Traj[4, 1] := aU_Reference[1]; (* Horizon stage 4, Control 1 initial estimate *)
    aU_Traj[4, 2] := aU_Reference[2]; (* Horizon stage 4, Control 2 initial estimate *)
    aU_Traj[4, 3] := aU_Reference[3]; (* Horizon stage 4, Control 3 initial estimate *)
    aU_Traj[4, 4] := aU_Reference[4]; (* Horizon stage 4, Control 4 initial estimate *)
    aU_Traj[5, 1] := aU_Reference[1]; (* Horizon stage 5, Control 1 initial estimate *)
    aU_Traj[5, 2] := aU_Reference[2]; (* Horizon stage 5, Control 2 initial estimate *)
    aU_Traj[5, 3] := aU_Reference[3]; (* Horizon stage 5, Control 3 initial estimate *)
    aU_Traj[5, 4] := aU_Reference[4]; (* Horizon stage 5, Control 4 initial estimate *)
    aU_Traj[6, 1] := aU_Reference[1]; (* Horizon stage 6, Control 1 initial estimate *)
    aU_Traj[6, 2] := aU_Reference[2]; (* Horizon stage 6, Control 2 initial estimate *)
    aU_Traj[6, 3] := aU_Reference[3]; (* Horizon stage 6, Control 3 initial estimate *)
    aU_Traj[6, 4] := aU_Reference[4]; (* Horizon stage 6, Control 4 initial estimate *)
    aU_Traj[7, 1] := aU_Reference[1]; (* Horizon stage 7, Control 1 initial estimate *)
    aU_Traj[7, 2] := aU_Reference[2]; (* Horizon stage 7, Control 2 initial estimate *)
    aU_Traj[7, 3] := aU_Reference[3]; (* Horizon stage 7, Control 3 initial estimate *)
    aU_Traj[7, 4] := aU_Reference[4]; (* Horizon stage 7, Control 4 initial estimate *)

    aLambda_Costate[0, 1] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 1 *)
    aLambda_Costate[0, 2] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 2 *)
    aLambda_Costate[0, 3] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 3 *)
    aLambda_Costate[0, 4] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 4 *)
    aLambda_Costate[0, 5] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 5 *)
    aLambda_Costate[0, 6] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 6 *)
    aLambda_Costate[0, 7] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 7 *)
    aLambda_Costate[0, 8] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 8 *)
    aLambda_Costate[1, 1] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 1 *)
    aLambda_Costate[1, 2] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 2 *)
    aLambda_Costate[1, 3] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 3 *)
    aLambda_Costate[1, 4] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 4 *)
    aLambda_Costate[1, 5] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 5 *)
    aLambda_Costate[1, 6] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 6 *)
    aLambda_Costate[1, 7] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 7 *)
    aLambda_Costate[1, 8] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 8 *)
    aLambda_Costate[2, 1] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 1 *)
    aLambda_Costate[2, 2] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 2 *)
    aLambda_Costate[2, 3] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 3 *)
    aLambda_Costate[2, 4] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 4 *)
    aLambda_Costate[2, 5] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 5 *)
    aLambda_Costate[2, 6] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 6 *)
    aLambda_Costate[2, 7] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 7 *)
    aLambda_Costate[2, 8] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 8 *)
    aLambda_Costate[3, 1] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 1 *)
    aLambda_Costate[3, 2] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 2 *)
    aLambda_Costate[3, 3] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 3 *)
    aLambda_Costate[3, 4] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 4 *)
    aLambda_Costate[3, 5] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 5 *)
    aLambda_Costate[3, 6] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 6 *)
    aLambda_Costate[3, 7] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 7 *)
    aLambda_Costate[3, 8] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 8 *)
    aLambda_Costate[4, 1] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 1 *)
    aLambda_Costate[4, 2] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 2 *)
    aLambda_Costate[4, 3] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 3 *)
    aLambda_Costate[4, 4] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 4 *)
    aLambda_Costate[4, 5] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 5 *)
    aLambda_Costate[4, 6] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 6 *)
    aLambda_Costate[4, 7] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 7 *)
    aLambda_Costate[4, 8] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 8 *)
    aLambda_Costate[5, 1] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 1 *)
    aLambda_Costate[5, 2] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 2 *)
    aLambda_Costate[5, 3] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 3 *)
    aLambda_Costate[5, 4] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 4 *)
    aLambda_Costate[5, 5] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 5 *)
    aLambda_Costate[5, 6] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 6 *)
    aLambda_Costate[5, 7] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 7 *)
    aLambda_Costate[5, 8] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 8 *)
    aLambda_Costate[6, 1] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 1 *)
    aLambda_Costate[6, 2] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 2 *)
    aLambda_Costate[6, 3] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 3 *)
    aLambda_Costate[6, 4] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 4 *)
    aLambda_Costate[6, 5] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 5 *)
    aLambda_Costate[6, 6] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 6 *)
    aLambda_Costate[6, 7] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 7 *)
    aLambda_Costate[6, 8] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 8 *)
    aLambda_Costate[7, 1] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 1 *)
    aLambda_Costate[7, 2] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 2 *)
    aLambda_Costate[7, 3] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 3 *)
    aLambda_Costate[7, 4] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 4 *)
    aLambda_Costate[7, 5] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 5 *)
    aLambda_Costate[7, 6] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 6 *)
    aLambda_Costate[7, 7] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 7 *)
    aLambda_Costate[7, 8] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 8 *)
    aLambda_Costate[8, 1] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 1 *)
    aLambda_Costate[8, 2] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 2 *)
    aLambda_Costate[8, 3] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 3 *)
    aLambda_Costate[8, 4] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 4 *)
    aLambda_Costate[8, 5] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 5 *)
    aLambda_Costate[8, 6] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 6 *)
    aLambda_Costate[8, 7] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 7 *)
    aLambda_Costate[8, 8] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 8 *)

    (* --- 13. INITIALIZE SPC ROLLING HISTORY BUFFERS (32 SAMPLES) --- *)
    aWallThicknessHistory[ 1] := 3.200; (* History slot  1: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 1]        := 50.050; (* History slot  1: Initial baseline volume [L] *)
    aWallThicknessHistory[ 2] := 3.200; (* History slot  2: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 2]        := 50.050; (* History slot  2: Initial baseline volume [L] *)
    aWallThicknessHistory[ 3] := 3.200; (* History slot  3: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 3]        := 50.050; (* History slot  3: Initial baseline volume [L] *)
    aWallThicknessHistory[ 4] := 3.200; (* History slot  4: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 4]        := 50.050; (* History slot  4: Initial baseline volume [L] *)
    aWallThicknessHistory[ 5] := 3.200; (* History slot  5: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 5]        := 50.050; (* History slot  5: Initial baseline volume [L] *)
    aWallThicknessHistory[ 6] := 3.200; (* History slot  6: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 6]        := 50.050; (* History slot  6: Initial baseline volume [L] *)
    aWallThicknessHistory[ 7] := 3.200; (* History slot  7: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 7]        := 50.050; (* History slot  7: Initial baseline volume [L] *)
    aWallThicknessHistory[ 8] := 3.200; (* History slot  8: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 8]        := 50.050; (* History slot  8: Initial baseline volume [L] *)
    aWallThicknessHistory[ 9] := 3.200; (* History slot  9: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 9]        := 50.050; (* History slot  9: Initial baseline volume [L] *)
    aWallThicknessHistory[10] := 3.200; (* History slot 10: Initial baseline wall thickness [mm] *)
    aVolumeHistory[10]        := 50.050; (* History slot 10: Initial baseline volume [L] *)
    aWallThicknessHistory[11] := 3.200; (* History slot 11: Initial baseline wall thickness [mm] *)
    aVolumeHistory[11]        := 50.050; (* History slot 11: Initial baseline volume [L] *)
    aWallThicknessHistory[12] := 3.200; (* History slot 12: Initial baseline wall thickness [mm] *)
    aVolumeHistory[12]        := 50.050; (* History slot 12: Initial baseline volume [L] *)
    aWallThicknessHistory[13] := 3.200; (* History slot 13: Initial baseline wall thickness [mm] *)
    aVolumeHistory[13]        := 50.050; (* History slot 13: Initial baseline volume [L] *)
    aWallThicknessHistory[14] := 3.200; (* History slot 14: Initial baseline wall thickness [mm] *)
    aVolumeHistory[14]        := 50.050; (* History slot 14: Initial baseline volume [L] *)
    aWallThicknessHistory[15] := 3.200; (* History slot 15: Initial baseline wall thickness [mm] *)
    aVolumeHistory[15]        := 50.050; (* History slot 15: Initial baseline volume [L] *)
    aWallThicknessHistory[16] := 3.200; (* History slot 16: Initial baseline wall thickness [mm] *)
    aVolumeHistory[16]        := 50.050; (* History slot 16: Initial baseline volume [L] *)
    aWallThicknessHistory[17] := 3.200; (* History slot 17: Initial baseline wall thickness [mm] *)
    aVolumeHistory[17]        := 50.050; (* History slot 17: Initial baseline volume [L] *)
    aWallThicknessHistory[18] := 3.200; (* History slot 18: Initial baseline wall thickness [mm] *)
    aVolumeHistory[18]        := 50.050; (* History slot 18: Initial baseline volume [L] *)
    aWallThicknessHistory[19] := 3.200; (* History slot 19: Initial baseline wall thickness [mm] *)
    aVolumeHistory[19]        := 50.050; (* History slot 19: Initial baseline volume [L] *)
    aWallThicknessHistory[20] := 3.200; (* History slot 20: Initial baseline wall thickness [mm] *)
    aVolumeHistory[20]        := 50.050; (* History slot 20: Initial baseline volume [L] *)
    aWallThicknessHistory[21] := 3.200; (* History slot 21: Initial baseline wall thickness [mm] *)
    aVolumeHistory[21]        := 50.050; (* History slot 21: Initial baseline volume [L] *)
    aWallThicknessHistory[22] := 3.200; (* History slot 22: Initial baseline wall thickness [mm] *)
    aVolumeHistory[22]        := 50.050; (* History slot 22: Initial baseline volume [L] *)
    aWallThicknessHistory[23] := 3.200; (* History slot 23: Initial baseline wall thickness [mm] *)
    aVolumeHistory[23]        := 50.050; (* History slot 23: Initial baseline volume [L] *)
    aWallThicknessHistory[24] := 3.200; (* History slot 24: Initial baseline wall thickness [mm] *)
    aVolumeHistory[24]        := 50.050; (* History slot 24: Initial baseline volume [L] *)
    aWallThicknessHistory[25] := 3.200; (* History slot 25: Initial baseline wall thickness [mm] *)
    aVolumeHistory[25]        := 50.050; (* History slot 25: Initial baseline volume [L] *)
    aWallThicknessHistory[26] := 3.200; (* History slot 26: Initial baseline wall thickness [mm] *)
    aVolumeHistory[26]        := 50.050; (* History slot 26: Initial baseline volume [L] *)
    aWallThicknessHistory[27] := 3.200; (* History slot 27: Initial baseline wall thickness [mm] *)
    aVolumeHistory[27]        := 50.050; (* History slot 27: Initial baseline volume [L] *)
    aWallThicknessHistory[28] := 3.200; (* History slot 28: Initial baseline wall thickness [mm] *)
    aVolumeHistory[28]        := 50.050; (* History slot 28: Initial baseline volume [L] *)
    aWallThicknessHistory[29] := 3.200; (* History slot 29: Initial baseline wall thickness [mm] *)
    aVolumeHistory[29]        := 50.050; (* History slot 29: Initial baseline volume [L] *)
    aWallThicknessHistory[30] := 3.200; (* History slot 30: Initial baseline wall thickness [mm] *)
    aVolumeHistory[30]        := 50.050; (* History slot 30: Initial baseline volume [L] *)
    aWallThicknessHistory[31] := 3.200; (* History slot 31: Initial baseline wall thickness [mm] *)
    aVolumeHistory[31]        := 50.050; (* History slot 31: Initial baseline volume [L] *)
    aWallThicknessHistory[32] := 3.200; (* History slot 32: Initial baseline wall thickness [mm] *)
    aVolumeHistory[32]        := 50.050; (* History slot 32: Initial baseline volume [L] *)

    (* --- 14. INITIALIZE OBSERVER STATES & SENSOR VOTED BASELINES --- *)
    aX_State[1] := aX_Reference[1];
    aX_Pred[1]  := aX_Reference[1];
    aY_Output[1]:= aX_Reference[1];
    aX_Error[1] := 0.0000;
    aX_State[2] := aX_Reference[2];
    aX_Pred[2]  := aX_Reference[2];
    aY_Output[2]:= aX_Reference[2];
    aX_Error[2] := 0.0000;
    aX_State[3] := aX_Reference[3];
    aX_Pred[3]  := aX_Reference[3];
    aY_Output[3]:= aX_Reference[3];
    aX_Error[3] := 0.0000;
    aX_State[4] := aX_Reference[4];
    aX_Pred[4]  := aX_Reference[4];
    aY_Output[4]:= aX_Reference[4];
    aX_Error[4] := 0.0000;
    aX_State[5] := aX_Reference[5];
    aX_Pred[5]  := aX_Reference[5];
    aY_Output[5]:= aX_Reference[5];
    aX_Error[5] := 0.0000;
    aX_State[6] := aX_Reference[6];
    aX_Pred[6]  := aX_Reference[6];
    aY_Output[6]:= aX_Reference[6];
    aX_Error[6] := 0.0000;
    aX_State[7] := aX_Reference[7];
    aX_Pred[7]  := aX_Reference[7];
    aY_Output[7]:= aX_Reference[7];
    aX_Error[7] := 0.0000;
    aX_State[8] := aX_Reference[8];
    aX_Pred[8]  := aX_Reference[8];
    aY_Output[8]:= aX_Reference[8];
    aX_Error[8] := 0.0000;

    rVoted_DieMeltPress_bar    := aX_Reference[3];
    rVoted_BlowNeedlePress_bar := 0.0000;
    rVoted_ClampTonnage_kN     := 0.0000;
    rVoted_MoldCoolDeltaT_degC := 2.5000;
    rVoted_ParisonSagLen_mm    := 0.0000;

    (* First-cycle cold-start latch completion *)
    bInitialized := TRUE;
END_IF;

(* ========================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION*)
(* ========================================================================================= *)

(* --- SENSOR TRIAD 1: DIE HEAD MELT PRESSURE [bar] --- *)
IF (rDieMeltPress_ChA < 0.0) OR (rDieMeltPress_ChA > 380.0) THEN
    bTMR_DiePress_Fault_ChA := TRUE;
END_IF;
IF (rDieMeltPress_ChB < 0.0) OR (rDieMeltPress_ChB > 380.0) THEN
    bTMR_DiePress_Fault_ChB := TRUE;
END_IF;
IF (rDieMeltPress_ChC < 0.0) OR (rDieMeltPress_ChC > 380.0) THEN
    bTMR_DiePress_Fault_ChC := TRUE;
END_IF;

IF (NOT bTMR_DiePress_Fault_ChA) AND (NOT bTMR_DiePress_Fault_ChB) AND (NOT bTMR_DiePress_Fault_ChC) THEN
    IF (ABS(rDieMeltPress_ChA - rDieMeltPress_ChB) > 15.0) OR (ABS(rDieMeltPress_ChB - rDieMeltPress_ChC) > 15.0) OR (ABS(rDieMeltPress_ChC - rDieMeltPress_ChA) > 15.0) THEN
        tTMR_DiePress_DiscrepTimer_s := tTMR_DiePress_DiscrepTimer_s + (rScanTime_ms / 1000.0);
        IF tTMR_DiePress_DiscrepTimer_s >= 0.15 THEN
            (* Identify faulty outlier channel *)
            IF ABS(rDieMeltPress_ChA - rDieMeltPress_ChB) < 15.0 THEN
                bTMR_DiePress_Fault_ChC := TRUE;
            ELSIF ABS(rDieMeltPress_ChA - rDieMeltPress_ChC) < 15.0 THEN
                bTMR_DiePress_Fault_ChB := TRUE;
            ELSE
                bTMR_DiePress_Fault_ChA := TRUE;
            END_IF;
        END_IF;
    ELSE
        tTMR_DiePress_DiscrepTimer_s := 0.0;
    END_IF;
END_IF;

(* 2oo3 Median Voting Logic with Bumpless 1oo2 Degradation *)
IF (NOT bTMR_DiePress_Fault_ChA) AND (NOT bTMR_DiePress_Fault_ChB) AND (NOT bTMR_DiePress_Fault_ChC) THEN
    (* All 3 channels healthy: exact median calculation *)
    IF ((rDieMeltPress_ChA >= rDieMeltPress_ChB) AND (rDieMeltPress_ChA <= rDieMeltPress_ChC)) OR ((rDieMeltPress_ChA >= rDieMeltPress_ChC) AND (rDieMeltPress_ChA <= rDieMeltPress_ChB)) THEN
        rVoted_DieMeltPress_bar := rDieMeltPress_ChA;
    ELSIF ((rDieMeltPress_ChB >= rDieMeltPress_ChA) AND (rDieMeltPress_ChB <= rDieMeltPress_ChC)) OR ((rDieMeltPress_ChB >= rDieMeltPress_ChC) AND (rDieMeltPress_ChB <= rDieMeltPress_ChA)) THEN
        rVoted_DieMeltPress_bar := rDieMeltPress_ChB;
    ELSE
        rVoted_DieMeltPress_bar := rDieMeltPress_ChC;
    END_IF;
    bTMR_DiePress_Degraded := FALSE;
ELSIF (bTMR_DiePress_Fault_ChA) AND (NOT bTMR_DiePress_Fault_ChB) AND (NOT bTMR_DiePress_Fault_ChC) THEN
    (* Channel A faulty: 1oo2 average of B and C *)
    rVoted_DieMeltPress_bar := 0.50 * (rDieMeltPress_ChB + rDieMeltPress_ChC);
    bTMR_DiePress_Degraded := TRUE;
ELSIF (NOT bTMR_DiePress_Fault_ChA) AND (bTMR_DiePress_Fault_ChB) AND (NOT bTMR_DiePress_Fault_ChC) THEN
    (* Channel B faulty: 1oo2 average of A and C *)
    rVoted_DieMeltPress_bar := 0.50 * (rDieMeltPress_ChA + rDieMeltPress_ChC);
    bTMR_DiePress_Degraded := TRUE;
ELSIF (NOT bTMR_DiePress_Fault_ChA) AND (NOT bTMR_DiePress_Fault_ChB) AND (bTMR_DiePress_Fault_ChC) THEN
    (* Channel C faulty: 1oo2 average of A and B *)
    rVoted_DieMeltPress_bar := 0.50 * (rDieMeltPress_ChA + rDieMeltPress_ChB);
    bTMR_DiePress_Degraded := TRUE;
ELSE
    (* Critical multi-channel failure: fail-safe latching *)
    bTMR_DiePress_Degraded := TRUE;
    bSafetyTripActive := TRUE;
END_IF;

(* --- SENSOR TRIAD 2: BLOW PIN NEEDLE CAVITY PRESSURE [bar] --- *)
IF (rBlowNeedlePress_ChA < 0.0) OR (rBlowNeedlePress_ChA > 18.0) THEN
    bTMR_BlowPress_Fault_ChA := TRUE;
END_IF;
IF (rBlowNeedlePress_ChB < 0.0) OR (rBlowNeedlePress_ChB > 18.0) THEN
    bTMR_BlowPress_Fault_ChB := TRUE;
END_IF;
IF (rBlowNeedlePress_ChC < 0.0) OR (rBlowNeedlePress_ChC > 18.0) THEN
    bTMR_BlowPress_Fault_ChC := TRUE;
END_IF;

IF (NOT bTMR_BlowPress_Fault_ChA) AND (NOT bTMR_BlowPress_Fault_ChB) AND (NOT bTMR_BlowPress_Fault_ChC) THEN
    IF (ABS(rBlowNeedlePress_ChA - rBlowNeedlePress_ChB) > 0.80) OR (ABS(rBlowNeedlePress_ChB - rBlowNeedlePress_ChC) > 0.80) OR (ABS(rBlowNeedlePress_ChC - rBlowNeedlePress_ChA) > 0.80) THEN
        tTMR_BlowPress_DiscrepTimer_s := tTMR_BlowPress_DiscrepTimer_s + (rScanTime_ms / 1000.0);
        IF tTMR_BlowPress_DiscrepTimer_s >= 0.10 THEN
            (* Identify faulty outlier channel *)
            IF ABS(rBlowNeedlePress_ChA - rBlowNeedlePress_ChB) < 0.80 THEN
                bTMR_BlowPress_Fault_ChC := TRUE;
            ELSIF ABS(rBlowNeedlePress_ChA - rBlowNeedlePress_ChC) < 0.80 THEN
                bTMR_BlowPress_Fault_ChB := TRUE;
            ELSE
                bTMR_BlowPress_Fault_ChA := TRUE;
            END_IF;
        END_IF;
    ELSE
        tTMR_BlowPress_DiscrepTimer_s := 0.0;
    END_IF;
END_IF;

(* 2oo3 Median Voting Logic with Bumpless 1oo2 Degradation *)
IF (NOT bTMR_BlowPress_Fault_ChA) AND (NOT bTMR_BlowPress_Fault_ChB) AND (NOT bTMR_BlowPress_Fault_ChC) THEN
    (* All 3 channels healthy: exact median calculation *)
    IF ((rBlowNeedlePress_ChA >= rBlowNeedlePress_ChB) AND (rBlowNeedlePress_ChA <= rBlowNeedlePress_ChC)) OR ((rBlowNeedlePress_ChA >= rBlowNeedlePress_ChC) AND (rBlowNeedlePress_ChA <= rBlowNeedlePress_ChB)) THEN
        rVoted_BlowNeedlePress_bar := rBlowNeedlePress_ChA;
    ELSIF ((rBlowNeedlePress_ChB >= rBlowNeedlePress_ChA) AND (rBlowNeedlePress_ChB <= rBlowNeedlePress_ChC)) OR ((rBlowNeedlePress_ChB >= rBlowNeedlePress_ChC) AND (rBlowNeedlePress_ChB <= rBlowNeedlePress_ChA)) THEN
        rVoted_BlowNeedlePress_bar := rBlowNeedlePress_ChB;
    ELSE
        rVoted_BlowNeedlePress_bar := rBlowNeedlePress_ChC;
    END_IF;
    bTMR_BlowPress_Degraded := FALSE;
ELSIF (bTMR_BlowPress_Fault_ChA) AND (NOT bTMR_BlowPress_Fault_ChB) AND (NOT bTMR_BlowPress_Fault_ChC) THEN
    (* Channel A faulty: 1oo2 average of B and C *)
    rVoted_BlowNeedlePress_bar := 0.50 * (rBlowNeedlePress_ChB + rBlowNeedlePress_ChC);
    bTMR_BlowPress_Degraded := TRUE;
ELSIF (NOT bTMR_BlowPress_Fault_ChA) AND (bTMR_BlowPress_Fault_ChB) AND (NOT bTMR_BlowPress_Fault_ChC) THEN
    (* Channel B faulty: 1oo2 average of A and C *)
    rVoted_BlowNeedlePress_bar := 0.50 * (rBlowNeedlePress_ChA + rBlowNeedlePress_ChC);
    bTMR_BlowPress_Degraded := TRUE;
ELSIF (NOT bTMR_BlowPress_Fault_ChA) AND (NOT bTMR_BlowPress_Fault_ChB) AND (bTMR_BlowPress_Fault_ChC) THEN
    (* Channel C faulty: 1oo2 average of A and B *)
    rVoted_BlowNeedlePress_bar := 0.50 * (rBlowNeedlePress_ChA + rBlowNeedlePress_ChB);
    bTMR_BlowPress_Degraded := TRUE;
ELSE
    (* Critical multi-channel failure: fail-safe latching *)
    bTMR_BlowPress_Degraded := TRUE;
    bSafetyTripActive := TRUE;
END_IF;

(* --- SENSOR TRIAD 3: MOLD CLAMPING TOGGLE TONNAGE STRAIN [kN] --- *)
IF (rClampTonnage_ChA < 0.0) OR (rClampTonnage_ChA > 2800.0) THEN
    bTMR_ClampTonn_Fault_ChA := TRUE;
END_IF;
IF (rClampTonnage_ChB < 0.0) OR (rClampTonnage_ChB > 2800.0) THEN
    bTMR_ClampTonn_Fault_ChB := TRUE;
END_IF;
IF (rClampTonnage_ChC < 0.0) OR (rClampTonnage_ChC > 2800.0) THEN
    bTMR_ClampTonn_Fault_ChC := TRUE;
END_IF;

IF (NOT bTMR_ClampTonn_Fault_ChA) AND (NOT bTMR_ClampTonn_Fault_ChB) AND (NOT bTMR_ClampTonn_Fault_ChC) THEN
    IF (ABS(rClampTonnage_ChA - rClampTonnage_ChB) > 75.0) OR (ABS(rClampTonnage_ChB - rClampTonnage_ChC) > 75.0) OR (ABS(rClampTonnage_ChC - rClampTonnage_ChA) > 75.0) THEN
        tTMR_ClampTonn_DiscrepTimer_s := tTMR_ClampTonn_DiscrepTimer_s + (rScanTime_ms / 1000.0);
        IF tTMR_ClampTonn_DiscrepTimer_s >= 0.12 THEN
            (* Identify faulty outlier channel *)
            IF ABS(rClampTonnage_ChA - rClampTonnage_ChB) < 75.0 THEN
                bTMR_ClampTonn_Fault_ChC := TRUE;
            ELSIF ABS(rClampTonnage_ChA - rClampTonnage_ChC) < 75.0 THEN
                bTMR_ClampTonn_Fault_ChB := TRUE;
            ELSE
                bTMR_ClampTonn_Fault_ChA := TRUE;
            END_IF;
        END_IF;
    ELSE
        tTMR_ClampTonn_DiscrepTimer_s := 0.0;
    END_IF;
END_IF;

(* 2oo3 Median Voting Logic with Bumpless 1oo2 Degradation *)
IF (NOT bTMR_ClampTonn_Fault_ChA) AND (NOT bTMR_ClampTonn_Fault_ChB) AND (NOT bTMR_ClampTonn_Fault_ChC) THEN
    (* All 3 channels healthy: exact median calculation *)
    IF ((rClampTonnage_ChA >= rClampTonnage_ChB) AND (rClampTonnage_ChA <= rClampTonnage_ChC)) OR ((rClampTonnage_ChA >= rClampTonnage_ChC) AND (rClampTonnage_ChA <= rClampTonnage_ChB)) THEN
        rVoted_ClampTonnage_kN := rClampTonnage_ChA;
    ELSIF ((rClampTonnage_ChB >= rClampTonnage_ChA) AND (rClampTonnage_ChB <= rClampTonnage_ChC)) OR ((rClampTonnage_ChB >= rClampTonnage_ChC) AND (rClampTonnage_ChB <= rClampTonnage_ChA)) THEN
        rVoted_ClampTonnage_kN := rClampTonnage_ChB;
    ELSE
        rVoted_ClampTonnage_kN := rClampTonnage_ChC;
    END_IF;
    bTMR_ClampTonn_Degraded := FALSE;
ELSIF (bTMR_ClampTonn_Fault_ChA) AND (NOT bTMR_ClampTonn_Fault_ChB) AND (NOT bTMR_ClampTonn_Fault_ChC) THEN
    (* Channel A faulty: 1oo2 average of B and C *)
    rVoted_ClampTonnage_kN := 0.50 * (rClampTonnage_ChB + rClampTonnage_ChC);
    bTMR_ClampTonn_Degraded := TRUE;
ELSIF (NOT bTMR_ClampTonn_Fault_ChA) AND (bTMR_ClampTonn_Fault_ChB) AND (NOT bTMR_ClampTonn_Fault_ChC) THEN
    (* Channel B faulty: 1oo2 average of A and C *)
    rVoted_ClampTonnage_kN := 0.50 * (rClampTonnage_ChA + rClampTonnage_ChC);
    bTMR_ClampTonn_Degraded := TRUE;
ELSIF (NOT bTMR_ClampTonn_Fault_ChA) AND (NOT bTMR_ClampTonn_Fault_ChB) AND (bTMR_ClampTonn_Fault_ChC) THEN
    (* Channel C faulty: 1oo2 average of A and B *)
    rVoted_ClampTonnage_kN := 0.50 * (rClampTonnage_ChA + rClampTonnage_ChB);
    bTMR_ClampTonn_Degraded := TRUE;
ELSE
    (* Critical multi-channel failure: fail-safe latching *)
    bTMR_ClampTonn_Degraded := TRUE;
    bSafetyTripActive := TRUE;
END_IF;

(* --- SENSOR TRIAD 4: MOLD WATER COOLING DIFFERENTIAL TEMPERATURE [deg C] --- *)
IF (rMoldCoolDeltaT_ChA < -2.0) OR (rMoldCoolDeltaT_ChA > 55.0) THEN
    bTMR_MoldDeltaT_Fault_ChA := TRUE;
END_IF;
IF (rMoldCoolDeltaT_ChB < -2.0) OR (rMoldCoolDeltaT_ChB > 55.0) THEN
    bTMR_MoldDeltaT_Fault_ChB := TRUE;
END_IF;
IF (rMoldCoolDeltaT_ChC < -2.0) OR (rMoldCoolDeltaT_ChC > 55.0) THEN
    bTMR_MoldDeltaT_Fault_ChC := TRUE;
END_IF;

IF (NOT bTMR_MoldDeltaT_Fault_ChA) AND (NOT bTMR_MoldDeltaT_Fault_ChB) AND (NOT bTMR_MoldDeltaT_Fault_ChC) THEN
    IF (ABS(rMoldCoolDeltaT_ChA - rMoldCoolDeltaT_ChB) > 1.50) OR (ABS(rMoldCoolDeltaT_ChB - rMoldCoolDeltaT_ChC) > 1.50) OR (ABS(rMoldCoolDeltaT_ChC - rMoldCoolDeltaT_ChA) > 1.50) THEN
        tTMR_MoldDeltaT_DiscrepTimer_s := tTMR_MoldDeltaT_DiscrepTimer_s + (rScanTime_ms / 1000.0);
        IF tTMR_MoldDeltaT_DiscrepTimer_s >= 0.50 THEN
            (* Identify faulty outlier channel *)
            IF ABS(rMoldCoolDeltaT_ChA - rMoldCoolDeltaT_ChB) < 1.50 THEN
                bTMR_MoldDeltaT_Fault_ChC := TRUE;
            ELSIF ABS(rMoldCoolDeltaT_ChA - rMoldCoolDeltaT_ChC) < 1.50 THEN
                bTMR_MoldDeltaT_Fault_ChB := TRUE;
            ELSE
                bTMR_MoldDeltaT_Fault_ChA := TRUE;
            END_IF;
        END_IF;
    ELSE
        tTMR_MoldDeltaT_DiscrepTimer_s := 0.0;
    END_IF;
END_IF;

(* 2oo3 Median Voting Logic with Bumpless 1oo2 Degradation *)
IF (NOT bTMR_MoldDeltaT_Fault_ChA) AND (NOT bTMR_MoldDeltaT_Fault_ChB) AND (NOT bTMR_MoldDeltaT_Fault_ChC) THEN
    (* All 3 channels healthy: exact median calculation *)
    IF ((rMoldCoolDeltaT_ChA >= rMoldCoolDeltaT_ChB) AND (rMoldCoolDeltaT_ChA <= rMoldCoolDeltaT_ChC)) OR ((rMoldCoolDeltaT_ChA >= rMoldCoolDeltaT_ChC) AND (rMoldCoolDeltaT_ChA <= rMoldCoolDeltaT_ChB)) THEN
        rVoted_MoldCoolDeltaT_degC := rMoldCoolDeltaT_ChA;
    ELSIF ((rMoldCoolDeltaT_ChB >= rMoldCoolDeltaT_ChA) AND (rMoldCoolDeltaT_ChB <= rMoldCoolDeltaT_ChC)) OR ((rMoldCoolDeltaT_ChB >= rMoldCoolDeltaT_ChC) AND (rMoldCoolDeltaT_ChB <= rMoldCoolDeltaT_ChA)) THEN
        rVoted_MoldCoolDeltaT_degC := rMoldCoolDeltaT_ChB;
    ELSE
        rVoted_MoldCoolDeltaT_degC := rMoldCoolDeltaT_ChC;
    END_IF;
    bTMR_MoldDeltaT_Degraded := FALSE;
ELSIF (bTMR_MoldDeltaT_Fault_ChA) AND (NOT bTMR_MoldDeltaT_Fault_ChB) AND (NOT bTMR_MoldDeltaT_Fault_ChC) THEN
    (* Channel A faulty: 1oo2 average of B and C *)
    rVoted_MoldCoolDeltaT_degC := 0.50 * (rMoldCoolDeltaT_ChB + rMoldCoolDeltaT_ChC);
    bTMR_MoldDeltaT_Degraded := TRUE;
ELSIF (NOT bTMR_MoldDeltaT_Fault_ChA) AND (bTMR_MoldDeltaT_Fault_ChB) AND (NOT bTMR_MoldDeltaT_Fault_ChC) THEN
    (* Channel B faulty: 1oo2 average of A and C *)
    rVoted_MoldCoolDeltaT_degC := 0.50 * (rMoldCoolDeltaT_ChA + rMoldCoolDeltaT_ChC);
    bTMR_MoldDeltaT_Degraded := TRUE;
ELSIF (NOT bTMR_MoldDeltaT_Fault_ChA) AND (NOT bTMR_MoldDeltaT_Fault_ChB) AND (bTMR_MoldDeltaT_Fault_ChC) THEN
    (* Channel C faulty: 1oo2 average of A and B *)
    rVoted_MoldCoolDeltaT_degC := 0.50 * (rMoldCoolDeltaT_ChA + rMoldCoolDeltaT_ChB);
    bTMR_MoldDeltaT_Degraded := TRUE;
ELSE
    (* Critical multi-channel failure: fail-safe latching *)
    bTMR_MoldDeltaT_Degraded := TRUE;
    bSafetyTripActive := TRUE;
END_IF;

(* --- SENSOR TRIAD 5: PARISON OPTICAL LASER CURTAIN SAG LENGTH [mm] --- *)
IF (rParisonSagLen_ChA < 0.0) OR (rParisonSagLen_ChA > 2400.0) THEN
    bTMR_SagLen_Fault_ChA := TRUE;
END_IF;
IF (rParisonSagLen_ChB < 0.0) OR (rParisonSagLen_ChB > 2400.0) THEN
    bTMR_SagLen_Fault_ChB := TRUE;
END_IF;
IF (rParisonSagLen_ChC < 0.0) OR (rParisonSagLen_ChC > 2400.0) THEN
    bTMR_SagLen_Fault_ChC := TRUE;
END_IF;

IF (NOT bTMR_SagLen_Fault_ChA) AND (NOT bTMR_SagLen_Fault_ChB) AND (NOT bTMR_SagLen_Fault_ChC) THEN
    IF (ABS(rParisonSagLen_ChA - rParisonSagLen_ChB) > 25.0) OR (ABS(rParisonSagLen_ChB - rParisonSagLen_ChC) > 25.0) OR (ABS(rParisonSagLen_ChC - rParisonSagLen_ChA) > 25.0) THEN
        tTMR_SagLen_DiscrepTimer_s := tTMR_SagLen_DiscrepTimer_s + (rScanTime_ms / 1000.0);
        IF tTMR_SagLen_DiscrepTimer_s >= 0.08 THEN
            (* Identify faulty outlier channel *)
            IF ABS(rParisonSagLen_ChA - rParisonSagLen_ChB) < 25.0 THEN
                bTMR_SagLen_Fault_ChC := TRUE;
            ELSIF ABS(rParisonSagLen_ChA - rParisonSagLen_ChC) < 25.0 THEN
                bTMR_SagLen_Fault_ChB := TRUE;
            ELSE
                bTMR_SagLen_Fault_ChA := TRUE;
            END_IF;
        END_IF;
    ELSE
        tTMR_SagLen_DiscrepTimer_s := 0.0;
    END_IF;
END_IF;

(* 2oo3 Median Voting Logic with Bumpless 1oo2 Degradation *)
IF (NOT bTMR_SagLen_Fault_ChA) AND (NOT bTMR_SagLen_Fault_ChB) AND (NOT bTMR_SagLen_Fault_ChC) THEN
    (* All 3 channels healthy: exact median calculation *)
    IF ((rParisonSagLen_ChA >= rParisonSagLen_ChB) AND (rParisonSagLen_ChA <= rParisonSagLen_ChC)) OR ((rParisonSagLen_ChA >= rParisonSagLen_ChC) AND (rParisonSagLen_ChA <= rParisonSagLen_ChB)) THEN
        rVoted_ParisonSagLen_mm := rParisonSagLen_ChA;
    ELSIF ((rParisonSagLen_ChB >= rParisonSagLen_ChA) AND (rParisonSagLen_ChB <= rParisonSagLen_ChC)) OR ((rParisonSagLen_ChB >= rParisonSagLen_ChC) AND (rParisonSagLen_ChB <= rParisonSagLen_ChA)) THEN
        rVoted_ParisonSagLen_mm := rParisonSagLen_ChB;
    ELSE
        rVoted_ParisonSagLen_mm := rParisonSagLen_ChC;
    END_IF;
    bTMR_SagLen_Degraded := FALSE;
ELSIF (bTMR_SagLen_Fault_ChA) AND (NOT bTMR_SagLen_Fault_ChB) AND (NOT bTMR_SagLen_Fault_ChC) THEN
    (* Channel A faulty: 1oo2 average of B and C *)
    rVoted_ParisonSagLen_mm := 0.50 * (rParisonSagLen_ChB + rParisonSagLen_ChC);
    bTMR_SagLen_Degraded := TRUE;
ELSIF (NOT bTMR_SagLen_Fault_ChA) AND (bTMR_SagLen_Fault_ChB) AND (NOT bTMR_SagLen_Fault_ChC) THEN
    (* Channel B faulty: 1oo2 average of A and C *)
    rVoted_ParisonSagLen_mm := 0.50 * (rParisonSagLen_ChA + rParisonSagLen_ChC);
    bTMR_SagLen_Degraded := TRUE;
ELSIF (NOT bTMR_SagLen_Fault_ChA) AND (NOT bTMR_SagLen_Fault_ChB) AND (bTMR_SagLen_Fault_ChC) THEN
    (* Channel C faulty: 1oo2 average of A and B *)
    rVoted_ParisonSagLen_mm := 0.50 * (rParisonSagLen_ChA + rParisonSagLen_ChB);
    bTMR_SagLen_Degraded := TRUE;
ELSE
    (* Critical multi-channel failure: fail-safe latching *)
    bTMR_SagLen_Degraded := TRUE;
    bSafetyTripActive := TRUE;
END_IF;


(* ========================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL OBSERVER & NON-LINEAR POLYMER PHYSICS DYNAMICS  *)
(* ========================================================================================= *)

(* --- 1. SENSOR MEASUREMENT VECTOR CONSTRUCT --- *)
aY_Measured[1] := (rExtruderSpeed_MainHDPE * 1.85);                     (* y1: Melt velocity estimate [mm/s] *)
aY_Measured[2] := 142.5 + (rWDS_AxialGapFeedback_mm * 1.55);            (* y2: Measured parison swell ratio [%] *)
aY_Measured[3] := rVoted_DieMeltPress_bar;                              (* y3: Voted die head melt pressure [bar] *)
aY_Measured[4] := rVoted_BlowNeedlePress_bar;                           (* y4: Voted in-mold needle blow pressure [bar] *)
aY_Measured[5] := rExtruderMeltTemp_HDPE - (rVoted_MoldCoolDeltaT_degC * 4.2); (* y5: Pinch weld interface temp [deg C] *)
aY_Measured[6] := (rCryoCoolingFlow_Nm3_h * 0.45) * (180.0 - rCryoCoolingSupplyTemp_degC) * 0.001163; (* y6: Heat extraction [kW] *)
aY_Measured[7] := (rWDS_AxialGapFeedback_mm * 950.0);                   (* y7: Dynamic parison wall thickness [um] *)
aY_Measured[8] := rVoted_ClampTonnage_kN;                               (* y8: Voted toggle clamping tonnage [kN] *)

(* --- 2. EXPLICIT UNROLLED STATE-SPACE A-PRIORI PREDICTION (x_pred = A*x + B*u) --- *)
(* State Component x_pred[1] *)
aX_Pred[1] := (mA_Matrix[1, 1] * aX_State[1]) +
               (mA_Matrix[1, 2] * aX_State[2]) +
               (mA_Matrix[1, 3] * aX_State[3]) +
               (mA_Matrix[1, 4] * aX_State[4]) +
               (mA_Matrix[1, 5] * aX_State[5]) +
               (mA_Matrix[1, 6] * aX_State[6]) +
               (mA_Matrix[1, 7] * aX_State[7]) +
               (mA_Matrix[1, 8] * aX_State[8]) +
               (mB_Matrix[1, 1] * rWDS_AxialGapFeedback_mm) +
               (mB_Matrix[1, 2] * rPWDS_RadialDeformFeedback_pct) +
               (mB_Matrix[1, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[1, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[2] *)
aX_Pred[2] := (mA_Matrix[2, 1] * aX_State[1]) +
               (mA_Matrix[2, 2] * aX_State[2]) +
               (mA_Matrix[2, 3] * aX_State[3]) +
               (mA_Matrix[2, 4] * aX_State[4]) +
               (mA_Matrix[2, 5] * aX_State[5]) +
               (mA_Matrix[2, 6] * aX_State[6]) +
               (mA_Matrix[2, 7] * aX_State[7]) +
               (mA_Matrix[2, 8] * aX_State[8]) +
               (mB_Matrix[2, 1] * rWDS_AxialGapFeedback_mm) +
               (mB_Matrix[2, 2] * rPWDS_RadialDeformFeedback_pct) +
               (mB_Matrix[2, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[2, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[3] *)
aX_Pred[3] := (mA_Matrix[3, 1] * aX_State[1]) +
               (mA_Matrix[3, 2] * aX_State[2]) +
               (mA_Matrix[3, 3] * aX_State[3]) +
               (mA_Matrix[3, 4] * aX_State[4]) +
               (mA_Matrix[3, 5] * aX_State[5]) +
               (mA_Matrix[3, 6] * aX_State[6]) +
               (mA_Matrix[3, 7] * aX_State[7]) +
               (mA_Matrix[3, 8] * aX_State[8]) +
               (mB_Matrix[3, 1] * rWDS_AxialGapFeedback_mm) +
               (mB_Matrix[3, 2] * rPWDS_RadialDeformFeedback_pct) +
               (mB_Matrix[3, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[3, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[4] *)
aX_Pred[4] := (mA_Matrix[4, 1] * aX_State[1]) +
               (mA_Matrix[4, 2] * aX_State[2]) +
               (mA_Matrix[4, 3] * aX_State[3]) +
               (mA_Matrix[4, 4] * aX_State[4]) +
               (mA_Matrix[4, 5] * aX_State[5]) +
               (mA_Matrix[4, 6] * aX_State[6]) +
               (mA_Matrix[4, 7] * aX_State[7]) +
               (mA_Matrix[4, 8] * aX_State[8]) +
               (mB_Matrix[4, 1] * rWDS_AxialGapFeedback_mm) +
               (mB_Matrix[4, 2] * rPWDS_RadialDeformFeedback_pct) +
               (mB_Matrix[4, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[4, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[5] *)
aX_Pred[5] := (mA_Matrix[5, 1] * aX_State[1]) +
               (mA_Matrix[5, 2] * aX_State[2]) +
               (mA_Matrix[5, 3] * aX_State[3]) +
               (mA_Matrix[5, 4] * aX_State[4]) +
               (mA_Matrix[5, 5] * aX_State[5]) +
               (mA_Matrix[5, 6] * aX_State[6]) +
               (mA_Matrix[5, 7] * aX_State[7]) +
               (mA_Matrix[5, 8] * aX_State[8]) +
               (mB_Matrix[5, 1] * rWDS_AxialGapFeedback_mm) +
               (mB_Matrix[5, 2] * rPWDS_RadialDeformFeedback_pct) +
               (mB_Matrix[5, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[5, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[6] *)
aX_Pred[6] := (mA_Matrix[6, 1] * aX_State[1]) +
               (mA_Matrix[6, 2] * aX_State[2]) +
               (mA_Matrix[6, 3] * aX_State[3]) +
               (mA_Matrix[6, 4] * aX_State[4]) +
               (mA_Matrix[6, 5] * aX_State[5]) +
               (mA_Matrix[6, 6] * aX_State[6]) +
               (mA_Matrix[6, 7] * aX_State[7]) +
               (mA_Matrix[6, 8] * aX_State[8]) +
               (mB_Matrix[6, 1] * rWDS_AxialGapFeedback_mm) +
               (mB_Matrix[6, 2] * rPWDS_RadialDeformFeedback_pct) +
               (mB_Matrix[6, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[6, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[7] *)
aX_Pred[7] := (mA_Matrix[7, 1] * aX_State[1]) +
               (mA_Matrix[7, 2] * aX_State[2]) +
               (mA_Matrix[7, 3] * aX_State[3]) +
               (mA_Matrix[7, 4] * aX_State[4]) +
               (mA_Matrix[7, 5] * aX_State[5]) +
               (mA_Matrix[7, 6] * aX_State[6]) +
               (mA_Matrix[7, 7] * aX_State[7]) +
               (mA_Matrix[7, 8] * aX_State[8]) +
               (mB_Matrix[7, 1] * rWDS_AxialGapFeedback_mm) +
               (mB_Matrix[7, 2] * rPWDS_RadialDeformFeedback_pct) +
               (mB_Matrix[7, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[7, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[8] *)
aX_Pred[8] := (mA_Matrix[8, 1] * aX_State[1]) +
               (mA_Matrix[8, 2] * aX_State[2]) +
               (mA_Matrix[8, 3] * aX_State[3]) +
               (mA_Matrix[8, 4] * aX_State[4]) +
               (mA_Matrix[8, 5] * aX_State[5]) +
               (mA_Matrix[8, 6] * aX_State[6]) +
               (mA_Matrix[8, 7] * aX_State[7]) +
               (mA_Matrix[8, 8] * aX_State[8]) +
               (mB_Matrix[8, 1] * rWDS_AxialGapFeedback_mm) +
               (mB_Matrix[8, 2] * rPWDS_RadialDeformFeedback_pct) +
               (mB_Matrix[8, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[8, 4] * rCryoCirculationValve_pct);

(* --- 3. MODELED MEASUREMENT OUTPUT VECTOR (y_out = C*x) --- *)
aY_Output[1] := (mC_Matrix[1, 1] * aX_State[1]) +
                 (mC_Matrix[1, 2] * aX_State[2]) +
                 (mC_Matrix[1, 3] * aX_State[3]) +
                 (mC_Matrix[1, 4] * aX_State[4]) +
                 (mC_Matrix[1, 5] * aX_State[5]) +
                 (mC_Matrix[1, 6] * aX_State[6]) +
                 (mC_Matrix[1, 7] * aX_State[7]) +
                 (mC_Matrix[1, 8] * aX_State[8]);
aY_Output[2] := (mC_Matrix[2, 1] * aX_State[1]) +
                 (mC_Matrix[2, 2] * aX_State[2]) +
                 (mC_Matrix[2, 3] * aX_State[3]) +
                 (mC_Matrix[2, 4] * aX_State[4]) +
                 (mC_Matrix[2, 5] * aX_State[5]) +
                 (mC_Matrix[2, 6] * aX_State[6]) +
                 (mC_Matrix[2, 7] * aX_State[7]) +
                 (mC_Matrix[2, 8] * aX_State[8]);
aY_Output[3] := (mC_Matrix[3, 1] * aX_State[1]) +
                 (mC_Matrix[3, 2] * aX_State[2]) +
                 (mC_Matrix[3, 3] * aX_State[3]) +
                 (mC_Matrix[3, 4] * aX_State[4]) +
                 (mC_Matrix[3, 5] * aX_State[5]) +
                 (mC_Matrix[3, 6] * aX_State[6]) +
                 (mC_Matrix[3, 7] * aX_State[7]) +
                 (mC_Matrix[3, 8] * aX_State[8]);
aY_Output[4] := (mC_Matrix[4, 1] * aX_State[1]) +
                 (mC_Matrix[4, 2] * aX_State[2]) +
                 (mC_Matrix[4, 3] * aX_State[3]) +
                 (mC_Matrix[4, 4] * aX_State[4]) +
                 (mC_Matrix[4, 5] * aX_State[5]) +
                 (mC_Matrix[4, 6] * aX_State[6]) +
                 (mC_Matrix[4, 7] * aX_State[7]) +
                 (mC_Matrix[4, 8] * aX_State[8]);
aY_Output[5] := (mC_Matrix[5, 1] * aX_State[1]) +
                 (mC_Matrix[5, 2] * aX_State[2]) +
                 (mC_Matrix[5, 3] * aX_State[3]) +
                 (mC_Matrix[5, 4] * aX_State[4]) +
                 (mC_Matrix[5, 5] * aX_State[5]) +
                 (mC_Matrix[5, 6] * aX_State[6]) +
                 (mC_Matrix[5, 7] * aX_State[7]) +
                 (mC_Matrix[5, 8] * aX_State[8]);
aY_Output[6] := (mC_Matrix[6, 1] * aX_State[1]) +
                 (mC_Matrix[6, 2] * aX_State[2]) +
                 (mC_Matrix[6, 3] * aX_State[3]) +
                 (mC_Matrix[6, 4] * aX_State[4]) +
                 (mC_Matrix[6, 5] * aX_State[5]) +
                 (mC_Matrix[6, 6] * aX_State[6]) +
                 (mC_Matrix[6, 7] * aX_State[7]) +
                 (mC_Matrix[6, 8] * aX_State[8]);
aY_Output[7] := (mC_Matrix[7, 1] * aX_State[1]) +
                 (mC_Matrix[7, 2] * aX_State[2]) +
                 (mC_Matrix[7, 3] * aX_State[3]) +
                 (mC_Matrix[7, 4] * aX_State[4]) +
                 (mC_Matrix[7, 5] * aX_State[5]) +
                 (mC_Matrix[7, 6] * aX_State[6]) +
                 (mC_Matrix[7, 7] * aX_State[7]) +
                 (mC_Matrix[7, 8] * aX_State[8]);
aY_Output[8] := (mC_Matrix[8, 1] * aX_State[1]) +
                 (mC_Matrix[8, 2] * aX_State[2]) +
                 (mC_Matrix[8, 3] * aX_State[3]) +
                 (mC_Matrix[8, 4] * aX_State[4]) +
                 (mC_Matrix[8, 5] * aX_State[5]) +
                 (mC_Matrix[8, 6] * aX_State[6]) +
                 (mC_Matrix[8, 7] * aX_State[7]) +
                 (mC_Matrix[8, 8] * aX_State[8]);

(* --- 4. MEASUREMENT INNOVATION ERROR (e = y_meas - y_out) --- *)
aX_Error[1] := aY_Measured[1] - aY_Output[1];
aX_Error[2] := aY_Measured[2] - aY_Output[2];
aX_Error[3] := aY_Measured[3] - aY_Output[3];
aX_Error[4] := aY_Measured[4] - aY_Output[4];
aX_Error[5] := aY_Measured[5] - aY_Output[5];
aX_Error[6] := aY_Measured[6] - aY_Output[6];
aX_Error[7] := aY_Measured[7] - aY_Output[7];
aX_Error[8] := aY_Measured[8] - aY_Output[8];

(* --- 5. A-POSTERIORI STATE ESTIMATION CORRECTION (x = x_pred + K*e) --- *)
aX_State[1] := aX_Pred[1] +
               (mK_KalmanGain[1, 1] * aX_Error[1]) +
               (mK_KalmanGain[1, 2] * aX_Error[2]) +
               (mK_KalmanGain[1, 3] * aX_Error[3]) +
               (mK_KalmanGain[1, 4] * aX_Error[4]) +
               (mK_KalmanGain[1, 5] * aX_Error[5]) +
               (mK_KalmanGain[1, 6] * aX_Error[6]) +
               (mK_KalmanGain[1, 7] * aX_Error[7]) +
               (mK_KalmanGain[1, 8] * aX_Error[8]);
aX_State[2] := aX_Pred[2] +
               (mK_KalmanGain[2, 1] * aX_Error[1]) +
               (mK_KalmanGain[2, 2] * aX_Error[2]) +
               (mK_KalmanGain[2, 3] * aX_Error[3]) +
               (mK_KalmanGain[2, 4] * aX_Error[4]) +
               (mK_KalmanGain[2, 5] * aX_Error[5]) +
               (mK_KalmanGain[2, 6] * aX_Error[6]) +
               (mK_KalmanGain[2, 7] * aX_Error[7]) +
               (mK_KalmanGain[2, 8] * aX_Error[8]);
aX_State[3] := aX_Pred[3] +
               (mK_KalmanGain[3, 1] * aX_Error[1]) +
               (mK_KalmanGain[3, 2] * aX_Error[2]) +
               (mK_KalmanGain[3, 3] * aX_Error[3]) +
               (mK_KalmanGain[3, 4] * aX_Error[4]) +
               (mK_KalmanGain[3, 5] * aX_Error[5]) +
               (mK_KalmanGain[3, 6] * aX_Error[6]) +
               (mK_KalmanGain[3, 7] * aX_Error[7]) +
               (mK_KalmanGain[3, 8] * aX_Error[8]);
aX_State[4] := aX_Pred[4] +
               (mK_KalmanGain[4, 1] * aX_Error[1]) +
               (mK_KalmanGain[4, 2] * aX_Error[2]) +
               (mK_KalmanGain[4, 3] * aX_Error[3]) +
               (mK_KalmanGain[4, 4] * aX_Error[4]) +
               (mK_KalmanGain[4, 5] * aX_Error[5]) +
               (mK_KalmanGain[4, 6] * aX_Error[6]) +
               (mK_KalmanGain[4, 7] * aX_Error[7]) +
               (mK_KalmanGain[4, 8] * aX_Error[8]);
aX_State[5] := aX_Pred[5] +
               (mK_KalmanGain[5, 1] * aX_Error[1]) +
               (mK_KalmanGain[5, 2] * aX_Error[2]) +
               (mK_KalmanGain[5, 3] * aX_Error[3]) +
               (mK_KalmanGain[5, 4] * aX_Error[4]) +
               (mK_KalmanGain[5, 5] * aX_Error[5]) +
               (mK_KalmanGain[5, 6] * aX_Error[6]) +
               (mK_KalmanGain[5, 7] * aX_Error[7]) +
               (mK_KalmanGain[5, 8] * aX_Error[8]);
aX_State[6] := aX_Pred[6] +
               (mK_KalmanGain[6, 1] * aX_Error[1]) +
               (mK_KalmanGain[6, 2] * aX_Error[2]) +
               (mK_KalmanGain[6, 3] * aX_Error[3]) +
               (mK_KalmanGain[6, 4] * aX_Error[4]) +
               (mK_KalmanGain[6, 5] * aX_Error[5]) +
               (mK_KalmanGain[6, 6] * aX_Error[6]) +
               (mK_KalmanGain[6, 7] * aX_Error[7]) +
               (mK_KalmanGain[6, 8] * aX_Error[8]);
aX_State[7] := aX_Pred[7] +
               (mK_KalmanGain[7, 1] * aX_Error[1]) +
               (mK_KalmanGain[7, 2] * aX_Error[2]) +
               (mK_KalmanGain[7, 3] * aX_Error[3]) +
               (mK_KalmanGain[7, 4] * aX_Error[4]) +
               (mK_KalmanGain[7, 5] * aX_Error[5]) +
               (mK_KalmanGain[7, 6] * aX_Error[6]) +
               (mK_KalmanGain[7, 7] * aX_Error[7]) +
               (mK_KalmanGain[7, 8] * aX_Error[8]);
aX_State[8] := aX_Pred[8] +
               (mK_KalmanGain[8, 1] * aX_Error[1]) +
               (mK_KalmanGain[8, 2] * aX_Error[2]) +
               (mK_KalmanGain[8, 3] * aX_Error[3]) +
               (mK_KalmanGain[8, 4] * aX_Error[4]) +
               (mK_KalmanGain[8, 5] * aX_Error[5]) +
               (mK_KalmanGain[8, 6] * aX_Error[6]) +
               (mK_KalmanGain[8, 7] * aX_Error[7]) +
               (mK_KalmanGain[8, 8] * aX_Error[8]);

(* --- 6. K-BKZ VISCOELASTIC PARISON DIE SWELL & GRAVITATIONAL SAG DYNAMICS --- *)
(* Viscoelastic relaxation spectrum dominant relaxation time: tau(T) = tau0 * exp(Ea / (R*T)) *)
(* Recoverable shear strain at annular die exit: gamma_r = (tau / eta) * sigma_shear *)
IF aX_State[3] > 10.0 THEN
    (* Die shear stress sigma = DeltaP * (R_die - R_pin) / (2 * L_die_land) *)
    (* Radial swell ratio B2(t) decays exponentially with parison drop time *)
    rDieSwellFactor_Radial := 1.00 + (0.720 * (1.0 - (0.012 * aX_State[1] / 185.0)));
    IF rDieSwellFactor_Radial < 1.15 THEN
        rDieSwellFactor_Radial := 1.15;
    ELSIF rDieSwellFactor_Radial > 1.95 THEN
        rDieSwellFactor_Radial := 1.95;
    END_IF;
    
    (* Axial length contraction B1 = 1 / B2^0.5 under incompressibility *)
    rDieSwellFactor_Axial := 1.00 / (rDieSwellFactor_Radial * 0.7071);
    
    (* Gravitational parison sag velocity: v_sag = g * rho * L / eta_extensional *)
    (* Cumulative sag elongation strain: eps_sag = (rho * g * L_sag^2) / (2 * Trouton_visc) *)
    aX_State[1] := aX_State[1] + ((rGravityAccel_m_s2 * rPolymerDensity_kg_m3 * 0.001 * (rVoted_ParisonSagLen_mm / 1000.0) / 24600.0) * (rScanTime_ms / 1000.0) * 1000.0);
END_IF;

(* --- 7. 128-POINT DYNAMIC PARISON WALL PROFILE SPLINE INTERPOLATION --- *)
(* Continuous mapping of optical sag encoder length to 128 discrete profile program points *)
(* Target extruded parison length = 1850.0 mm for 50-Liter Fuel Tank mold *)
IF rVoted_ParisonSagLen_mm <= 5.0 THEN
    nProfileProgramIndex := 1;
    rProfileInterpolationFraction := 0.0;
ELSIF rVoted_ParisonSagLen_mm >= 1850.0 THEN
    nProfileProgramIndex := 127;
    rProfileInterpolationFraction := 1.0;
ELSE
    (* Normalize position along the 128 points: segment length = 1850.0 / 127.0 = 14.567 mm *)
    nProfileProgramIndex := REAL_TO_INT(rVoted_ParisonSagLen_mm / 14.5669);
    IF nProfileProgramIndex < 1 THEN
        nProfileProgramIndex := 1;
    ELSIF nProfileProgramIndex > 127 THEN
        nProfileProgramIndex := 127;
    END_IF;
    rProfileInterpolationFraction := (rVoted_ParisonSagLen_mm - (INT_TO_REAL(nProfileProgramIndex) * 14.5669)) / 14.5669;
    IF rProfileInterpolationFraction < 0.0 THEN
        rProfileInterpolationFraction := 0.0;
    ELSIF rProfileInterpolationFraction > 1.0 THEN
        rProfileInterpolationFraction := 1.0;
    END_IF;
END_IF;

(* Cubic Hermite Spline Interpolation for Axial WDS Mandrel Slit Gap *)
(* h00 = 2*t^3 - 3*t^2 + 1, h10 = t^3 - 2*t^2 + t, h01 = -2*t^3 + 3*t^2, h11 = t^3 - t^2 *)
rWDS_AxialGapCommand_mm := ((2.0 * rProfileInterpolationFraction * rProfileInterpolationFraction * rProfileInterpolationFraction -
                             3.0 * rProfileInterpolationFraction * rProfileInterpolationFraction + 1.0) * aParisonWDS_SetProfile[nProfileProgramIndex]) +
                            ((-2.0 * rProfileInterpolationFraction * rProfileInterpolationFraction * rProfileInterpolationFraction +
                              3.0 * rProfileInterpolationFraction * rProfileInterpolationFraction) * aParisonWDS_SetProfile[nProfileProgramIndex + 1]);

(* Cubic Hermite Spline Interpolation for Dynamic Radial PWDS Flexible Ring *)
rPWDS_RadialDeformCommand_pct := ((2.0 * rProfileInterpolationFraction * rProfileInterpolationFraction * rProfileInterpolationFraction -
                                   3.0 * rProfileInterpolationFraction * rProfileInterpolationFraction + 1.0) * aParisonPWDS_RadialProfile[nProfileProgramIndex]) +
                                  ((-2.0 * rProfileInterpolationFraction * rProfileInterpolationFraction * rProfileInterpolationFraction +
                                    3.0 * rProfileInterpolationFraction * rProfileInterpolationFraction) * aParisonPWDS_RadialProfile[nProfileProgramIndex + 1]);
rPWDS_RadialDeformCommand_V := (rPWDS_RadialDeformCommand_pct / 100.0) * 10.0; (* 0..10V analog command *)

(* Mandrel Axial Servo Position Slew Rate Limiter *)
IF (rWDS_AxialGapCommand_mm - rWDS_PrevCommand_mm) > (rWDS_MaxSlewRate_mm_s * (rScanTime_ms / 1000.0)) THEN
    rWDS_AxialGapCommand_mm := rWDS_PrevCommand_mm + (rWDS_MaxSlewRate_mm_s * (rScanTime_ms / 1000.0));
ELSIF (rWDS_PrevCommand_mm - rWDS_AxialGapCommand_mm) > (rWDS_MaxSlewRate_mm_s * (rScanTime_ms / 1000.0)) THEN
    rWDS_AxialGapCommand_mm := rWDS_PrevCommand_mm - (rWDS_MaxSlewRate_mm_s * (rScanTime_ms / 1000.0));
END_IF;
IF rWDS_AxialGapCommand_mm < rWDS_MinGap_mm THEN
    rWDS_AxialGapCommand_mm := rWDS_MinGap_mm;
ELSIF rWDS_AxialGapCommand_mm > rWDS_MaxGap_mm THEN
    rWDS_AxialGapCommand_mm := rWDS_MaxGap_mm;
END_IF;
rWDS_PrevCommand_mm := rWDS_AxialGapCommand_mm;

(* Dynamic Radial Servo Flexible Ring Slew Rate Limiter *)
IF (rPWDS_RadialDeformCommand_pct - rPWDS_PrevCommand_pct) > (rPWDS_MaxSlewRate_pct_s * (rScanTime_ms / 1000.0)) THEN
    rPWDS_RadialDeformCommand_pct := rPWDS_PrevCommand_pct + (rPWDS_MaxSlewRate_pct_s * (rScanTime_ms / 1000.0));
ELSIF (rPWDS_PrevCommand_pct - rPWDS_RadialDeformCommand_pct) > (rPWDS_MaxSlewRate_pct_s * (rScanTime_ms / 1000.0)) THEN
    rPWDS_RadialDeformCommand_pct := rPWDS_PrevCommand_pct - (rPWDS_MaxSlewRate_pct_s * (rScanTime_ms / 1000.0));
END_IF;
IF rPWDS_RadialDeformCommand_pct < rPWDS_Min_pct THEN
    rPWDS_RadialDeformCommand_pct := rPWDS_Min_pct;
ELSIF rPWDS_RadialDeformCommand_pct > rPWDS_Max_pct THEN
    rPWDS_RadialDeformCommand_pct := rPWDS_Max_pct;
END_IF;
rPWDS_PrevCommand_pct := rPWDS_RadialDeformCommand_pct;

(* --- 8. MOLD PINCH-OFF WELD SEAM REPTATION & INTERDIFFUSION MODEL --- *)
(* de Gennes reptation time: t_rep(T) = t_rep0 * (Mw / Me)^3 * exp(Ea / (R * T)) *)
(* Weld interface degree of auto-adhesion: D_h(t) = (t_weld / t_rep)^0.25 *)
IF eCurrentState >= 7 AND eCurrentState <= 12 THEN
    (* Mold clamped: pinch-off blades under 2000 kN toggle tonnage *)
    (* Interface temperature decay modeled by transient conduction to chilled beryllium copper inserts *)
    aX_State[5] := aX_State[5] - (4.85 * (aX_State[5] - 12.0) * 0.001 * (rScanTime_ms / 1000.0) * 100.0);
    IF aX_State[5] < 135.0 THEN
        (* Crystallization transition point: polymer chains lock, reptation ceases *)
        bAlarm_PinchWeldCold := TRUE;
    END_IF;
END_IF;

(* --- 9. INTERNAL CRYOGENIC N2 GAS COOLING HEAT EXTRACTION DIFFERENTIAL MODEL --- *)
(* Internal convective heat transfer: q_conv = h * A * (T_inner - T_N2) *)
(* Tank internal wall heat extraction transient: dT/dt = - q_conv / (rho * Cp * V_tank_wall) *)
IF eCurrentState = 11 THEN
    (* Active cryogenic circulation stage *)
    (* Turbulent heat transfer coeff h = 0.023 * (k_N2 / D_h) * Re^0.8 * Pr^0.4 *)
    aX_State[6] := (rCryoConvectiveHeatCoeff_W_m2K * rTankSurfaceArea_m2 * (aX_State[5] - (rCryoNitrogenTemp_K - 273.15)) * 0.001) * (rCryoCirculationValve_pct / 100.0);
    (* Accelerated crystallization cooling reduces cycle time from 75s to 45s *)
    aX_State[5] := aX_State[5] - ((aX_State[6] / (rPolymerDensity_kg_m3 * 2.300 * 0.050)) * (rScanTime_ms / 1000.0) * 1000.0);
ELSE
    aX_State[6] := 0.00;
END_IF;


(* ======================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS    *)
(* ======================================================================================= *)

(* Initialize Initial State Trajectory at k=0 with Current Estimated States *)
aX_Traj[0, 1] := aX_State[1];
aX_Traj[0, 2] := aX_State[2];
aX_Traj[0, 3] := aX_State[3];
aX_Traj[0, 4] := aX_State[4];
aX_Traj[0, 5] := aX_State[5];
aX_Traj[0, 6] := aX_State[6];
aX_Traj[0, 7] := aX_State[7];
aX_Traj[0, 8] := aX_State[8];

(* ======================================================================================= *)
(* MPC REAL-TIME ITERATION (RTI) PASS 1: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8 *)
(* ======================================================================================= *)

(* --- PASS 1.1: FORWARD STATE TRAJECTORY PROPAGATION (k = 0 to 7) --- *)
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

(* --- PASS 1.2: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda = P*(x_8 - x_ref)) --- *)
aLambda_Costate[8, 1] := (mP_TerminalWeight[1, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[1, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[1, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[1, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[1, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[1, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[1, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[1, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 2] := (mP_TerminalWeight[2, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[2, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[2, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[2, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[2, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[2, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[2, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[2, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 3] := (mP_TerminalWeight[3, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[3, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[3, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[3, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[3, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[3, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[3, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[3, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 4] := (mP_TerminalWeight[4, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[4, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[4, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[4, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[4, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[4, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[4, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[4, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 5] := (mP_TerminalWeight[5, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[5, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[5, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[5, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[5, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[5, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[5, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[5, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 6] := (mP_TerminalWeight[6, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[6, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[6, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[6, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[6, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[6, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[6, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[6, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 7] := (mP_TerminalWeight[7, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[7, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[7, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[7, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[7, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[7, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[7, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[7, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 8] := (mP_TerminalWeight[8, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[8, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[8, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[8, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[8, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[8, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[8, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[8, 8] * (aX_Traj[8, 8] - aX_Reference[8]));

(* --- PASS 1.3: BACKWARD ADJOINT COSTATE RECURSION (k = 7 down to 0) --- *)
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

(* --- PASS 1.4: CONTROL COST GRADIENT EVALUATION (k = 0 to 7) --- *)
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

(* --- PASS 1.5: PROJECTED GRADIENT DESCENT UPDATE & ACTUATOR CLAMPING --- *)
(* Stage k = 0: PGD Step u[0] = u[0] - alpha * grad_u[0] *)
aU_Traj[0, 1] := aU_Traj[0, 1] - (rMPC_AlphaLearningRate * aGrad_U[0, 1]);
IF aU_Traj[0, 1] < rWDS_MinGap_mm THEN
    aU_Traj[0, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[0, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[0, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[0, 2] := aU_Traj[0, 2] - (rMPC_AlphaLearningRate * aGrad_U[0, 2]);
IF aU_Traj[0, 2] < rPWDS_Min_pct THEN
    aU_Traj[0, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[0, 2] > rPWDS_Max_pct THEN
    aU_Traj[0, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[0, 3] := aU_Traj[0, 3] - (rMPC_AlphaLearningRate * aGrad_U[0, 3]);
IF aU_Traj[0, 3] < rBlowPress_Min_bar THEN
    aU_Traj[0, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[0, 3] > rBlowPress_Max_bar THEN
    aU_Traj[0, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[0, 4] := aU_Traj[0, 4] - (rMPC_AlphaLearningRate * aGrad_U[0, 4]);
IF aU_Traj[0, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[0, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[0, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[0, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 1: PGD Step u[1] = u[1] - alpha * grad_u[1] *)
aU_Traj[1, 1] := aU_Traj[1, 1] - (rMPC_AlphaLearningRate * aGrad_U[1, 1]);
IF aU_Traj[1, 1] < rWDS_MinGap_mm THEN
    aU_Traj[1, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[1, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[1, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[1, 2] := aU_Traj[1, 2] - (rMPC_AlphaLearningRate * aGrad_U[1, 2]);
IF aU_Traj[1, 2] < rPWDS_Min_pct THEN
    aU_Traj[1, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[1, 2] > rPWDS_Max_pct THEN
    aU_Traj[1, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[1, 3] := aU_Traj[1, 3] - (rMPC_AlphaLearningRate * aGrad_U[1, 3]);
IF aU_Traj[1, 3] < rBlowPress_Min_bar THEN
    aU_Traj[1, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[1, 3] > rBlowPress_Max_bar THEN
    aU_Traj[1, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[1, 4] := aU_Traj[1, 4] - (rMPC_AlphaLearningRate * aGrad_U[1, 4]);
IF aU_Traj[1, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[1, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[1, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[1, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 2: PGD Step u[2] = u[2] - alpha * grad_u[2] *)
aU_Traj[2, 1] := aU_Traj[2, 1] - (rMPC_AlphaLearningRate * aGrad_U[2, 1]);
IF aU_Traj[2, 1] < rWDS_MinGap_mm THEN
    aU_Traj[2, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[2, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[2, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[2, 2] := aU_Traj[2, 2] - (rMPC_AlphaLearningRate * aGrad_U[2, 2]);
IF aU_Traj[2, 2] < rPWDS_Min_pct THEN
    aU_Traj[2, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[2, 2] > rPWDS_Max_pct THEN
    aU_Traj[2, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[2, 3] := aU_Traj[2, 3] - (rMPC_AlphaLearningRate * aGrad_U[2, 3]);
IF aU_Traj[2, 3] < rBlowPress_Min_bar THEN
    aU_Traj[2, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[2, 3] > rBlowPress_Max_bar THEN
    aU_Traj[2, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[2, 4] := aU_Traj[2, 4] - (rMPC_AlphaLearningRate * aGrad_U[2, 4]);
IF aU_Traj[2, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[2, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[2, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[2, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 3: PGD Step u[3] = u[3] - alpha * grad_u[3] *)
aU_Traj[3, 1] := aU_Traj[3, 1] - (rMPC_AlphaLearningRate * aGrad_U[3, 1]);
IF aU_Traj[3, 1] < rWDS_MinGap_mm THEN
    aU_Traj[3, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[3, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[3, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[3, 2] := aU_Traj[3, 2] - (rMPC_AlphaLearningRate * aGrad_U[3, 2]);
IF aU_Traj[3, 2] < rPWDS_Min_pct THEN
    aU_Traj[3, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[3, 2] > rPWDS_Max_pct THEN
    aU_Traj[3, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[3, 3] := aU_Traj[3, 3] - (rMPC_AlphaLearningRate * aGrad_U[3, 3]);
IF aU_Traj[3, 3] < rBlowPress_Min_bar THEN
    aU_Traj[3, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[3, 3] > rBlowPress_Max_bar THEN
    aU_Traj[3, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[3, 4] := aU_Traj[3, 4] - (rMPC_AlphaLearningRate * aGrad_U[3, 4]);
IF aU_Traj[3, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[3, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[3, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[3, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 4: PGD Step u[4] = u[4] - alpha * grad_u[4] *)
aU_Traj[4, 1] := aU_Traj[4, 1] - (rMPC_AlphaLearningRate * aGrad_U[4, 1]);
IF aU_Traj[4, 1] < rWDS_MinGap_mm THEN
    aU_Traj[4, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[4, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[4, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[4, 2] := aU_Traj[4, 2] - (rMPC_AlphaLearningRate * aGrad_U[4, 2]);
IF aU_Traj[4, 2] < rPWDS_Min_pct THEN
    aU_Traj[4, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[4, 2] > rPWDS_Max_pct THEN
    aU_Traj[4, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[4, 3] := aU_Traj[4, 3] - (rMPC_AlphaLearningRate * aGrad_U[4, 3]);
IF aU_Traj[4, 3] < rBlowPress_Min_bar THEN
    aU_Traj[4, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[4, 3] > rBlowPress_Max_bar THEN
    aU_Traj[4, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[4, 4] := aU_Traj[4, 4] - (rMPC_AlphaLearningRate * aGrad_U[4, 4]);
IF aU_Traj[4, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[4, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[4, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[4, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 5: PGD Step u[5] = u[5] - alpha * grad_u[5] *)
aU_Traj[5, 1] := aU_Traj[5, 1] - (rMPC_AlphaLearningRate * aGrad_U[5, 1]);
IF aU_Traj[5, 1] < rWDS_MinGap_mm THEN
    aU_Traj[5, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[5, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[5, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[5, 2] := aU_Traj[5, 2] - (rMPC_AlphaLearningRate * aGrad_U[5, 2]);
IF aU_Traj[5, 2] < rPWDS_Min_pct THEN
    aU_Traj[5, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[5, 2] > rPWDS_Max_pct THEN
    aU_Traj[5, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[5, 3] := aU_Traj[5, 3] - (rMPC_AlphaLearningRate * aGrad_U[5, 3]);
IF aU_Traj[5, 3] < rBlowPress_Min_bar THEN
    aU_Traj[5, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[5, 3] > rBlowPress_Max_bar THEN
    aU_Traj[5, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[5, 4] := aU_Traj[5, 4] - (rMPC_AlphaLearningRate * aGrad_U[5, 4]);
IF aU_Traj[5, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[5, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[5, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[5, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 6: PGD Step u[6] = u[6] - alpha * grad_u[6] *)
aU_Traj[6, 1] := aU_Traj[6, 1] - (rMPC_AlphaLearningRate * aGrad_U[6, 1]);
IF aU_Traj[6, 1] < rWDS_MinGap_mm THEN
    aU_Traj[6, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[6, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[6, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[6, 2] := aU_Traj[6, 2] - (rMPC_AlphaLearningRate * aGrad_U[6, 2]);
IF aU_Traj[6, 2] < rPWDS_Min_pct THEN
    aU_Traj[6, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[6, 2] > rPWDS_Max_pct THEN
    aU_Traj[6, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[6, 3] := aU_Traj[6, 3] - (rMPC_AlphaLearningRate * aGrad_U[6, 3]);
IF aU_Traj[6, 3] < rBlowPress_Min_bar THEN
    aU_Traj[6, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[6, 3] > rBlowPress_Max_bar THEN
    aU_Traj[6, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[6, 4] := aU_Traj[6, 4] - (rMPC_AlphaLearningRate * aGrad_U[6, 4]);
IF aU_Traj[6, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[6, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[6, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[6, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 7: PGD Step u[7] = u[7] - alpha * grad_u[7] *)
aU_Traj[7, 1] := aU_Traj[7, 1] - (rMPC_AlphaLearningRate * aGrad_U[7, 1]);
IF aU_Traj[7, 1] < rWDS_MinGap_mm THEN
    aU_Traj[7, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[7, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[7, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[7, 2] := aU_Traj[7, 2] - (rMPC_AlphaLearningRate * aGrad_U[7, 2]);
IF aU_Traj[7, 2] < rPWDS_Min_pct THEN
    aU_Traj[7, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[7, 2] > rPWDS_Max_pct THEN
    aU_Traj[7, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[7, 3] := aU_Traj[7, 3] - (rMPC_AlphaLearningRate * aGrad_U[7, 3]);
IF aU_Traj[7, 3] < rBlowPress_Min_bar THEN
    aU_Traj[7, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[7, 3] > rBlowPress_Max_bar THEN
    aU_Traj[7, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[7, 4] := aU_Traj[7, 4] - (rMPC_AlphaLearningRate * aGrad_U[7, 4]);
IF aU_Traj[7, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[7, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[7, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[7, 4] := rCryoFlow_Max_pct;
END_IF;


(* --- SECTION 3.6: OPTIMAL CONTROL MOVE EXTRACTION & ACTUATOR COMMAND BINDING --- *)
(* Assign optimal control trajectory move u_traj[0] to machine outputs *)
IF eCurrentState = 4 THEN
    (* Parison Extrusion State: MPC fine-trims the 128-point profile program setpoints *)
    rWDS_AxialGapCommand_mm := rWDS_AxialGapCommand_mm + (0.10 * (aU_Traj[0, 1] - aU_Reference[1]));
    rPWDS_RadialDeformCommand_pct := rPWDS_RadialDeformCommand_pct + (0.15 * (aU_Traj[0, 2] - aU_Reference[2]));
ELSIF eCurrentState = 10 THEN
    (* Main High-Pressure Expansion Blow State *)
    bMainBlowValveCmd := TRUE;
ELSIF eCurrentState = 11 THEN
    (* Internal Cryogenic N2 Cooling Circulation State *)
    rCryoCirculationValve_pct := aU_Traj[0, 4];
END_IF;


(* ========================================================================================= *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                    *)
(* ========================================================================================= *)

(* Dwell and Cycle Timer Accumulation *)
tStateDwellTimer := tStateDwellTimer + (rScanTime_ms / 1000.0);
IF eCurrentState >= 3 AND eCurrentState <= 15 THEN
    tCycleTimer := tCycleTimer + (rScanTime_ms / 1000.0);
ELSE
    tCycleTimer := 0.0;
END_IF;

(* Master Safety Trip Transition Override *)
IF bSafetyTripActive AND eCurrentState <> 16 THEN
    ePrevState := eCurrentState;
    eCurrentState := 16; (* Emergency Trip State *)
    tStateDwellTimer := 0.0;
END_IF;

CASE eCurrentState OF
    0: (* STATE_STOPPED: Power on, all hydraulic & pneumatic valves de-energized *)
        bWDS_ServoEnable := FALSE;
        rExtruderSpeedCmd_MainHDPE := 0.0;
        rExtruderSpeedCmd_EVOH := 0.0;
        rExtruderSpeedCmd_Adhesive := 0.0;
        rExtruderSpeedCmd_Regrind := 0.0;
        rMoldFastCloseValve_pct := 0.0;
        rMoldLockupPressureCmd_bar := 0.0;
        rMoldProportionalOpenValve_pct := 0.0;
        bBlowPinInsertCmd := FALSE;
        bBlowPinRetractCmd := TRUE;
        bPreBlowValveCmd := FALSE;
        bMainBlowValveCmd := FALSE;
        rCryoCirculationValve_pct := 0.0;
        bExhaustVentValveCmd := TRUE;
        bRobotExtractPermissive := FALSE;
        bTrimmerCycleStartCmd := FALSE;
        bScrapConveyorRunCmd := FALSE;
        IF bStartCommand AND (NOT bSafetyTripActive) AND bAutoModeSelected THEN
            eCurrentState := 1; (* Transition to STARTING *)
            tStateDwellTimer := 0.0;
        END_IF;

    1: (* STATE_STARTING: Extruder temperature permissive check & servo homing *)
        bWDS_ServoEnable := TRUE;
        IF (rExtruderMeltTemp_HDPE >= 185.0) AND (rExtruderMeltTemp_EVOH >= 190.0) AND
           (rExtruderMeltTemp_Adhesive >= 180.0) AND (rExtruderMeltTemp_Regrind >= 185.0) AND
           (tStateDwellTimer >= 2.5) THEN
            eCurrentState := 2; (* Transition to IDLE *)
            tStateDwellTimer := 0.0;
        END_IF;

    2: (* STATE_IDLE: Standby ready for automatic production cycle initiation *)
        rExtruderSpeedCmd_MainHDPE := 5.0; (* Low purge speed *)
        rExtruderSpeedCmd_EVOH := 3.0;
        rExtruderSpeedCmd_Adhesive := 3.0;
        rExtruderSpeedCmd_Regrind := 4.0;
        IF bStartCommand AND (NOT bStopCommand) THEN
            eCurrentState := 3; (* Transition to EXTRUDER_SYNC *)
            tStateDwellTimer := 0.0;
        END_IF;

    3: (* STATE_EXTRUDER_SYNC: Multi-layer co-extrusion feed ramping & ratio lock *)
        rExtruderSpeedCmd_MainHDPE := 48.5; (* Target production screw speed [rpm] *)
        rExtruderSpeedCmd_EVOH := 22.0;
        rExtruderSpeedCmd_Adhesive := 18.5;
        rExtruderSpeedCmd_Regrind := 38.0;
        IF (ABS(rExtruderSpeed_MainHDPE - 48.5) < 1.5) AND
           (ABS(rExtruderSpeed_EVOH - 22.0) < 1.0) AND
           (ABS(rExtruderSpeed_Adhesive - 18.5) < 1.0) AND
           (ABS(rExtruderSpeed_Regrind - 38.0) < 1.5) THEN
            bExtrudersSynchronized := TRUE;
            eCurrentState := 4; (* Transition to PARISON_EXTRUSION_128PT *)
            tStateDwellTimer := 0.0;
        ELSE
            bExtrudersSynchronized := FALSE;
        END_IF;

    4: (* STATE_PARISON_EXTRUSION_128PT: Dynamic 128-point parison profile program execution *)
        bWDS_ServoEnable := TRUE;
        (* Profile interpolation active in Phase 2 observer *)
        IF (rVoted_ParisonSagLen_mm >= 1800.0) OR (tStateDwellTimer >= 8.5) THEN
            eCurrentState := 5; (* Transition to OPTICAL_SAG_GATE_DETECT *)
            tStateDwellTimer := 0.0;
        END_IF;

    5: (* STATE_OPTICAL_SAG_GATE_DETECT: Optical laser curtain gate confirmation & stabilization *)
        IF (rVoted_ParisonSagLen_mm >= 1845.0) AND (tStateDwellTimer >= 0.15) THEN
            eCurrentState := 6; (* Transition to MOLD_FAST_CLOSE *)
            tStateDwellTimer := 0.0;
        END_IF;

    6: (* STATE_MOLD_FAST_CLOSE: Moving platen high-speed traverse & low pressure safety zone *)
        bAntiDropPawlRetractCmd := TRUE;
        rMoldFastCloseValve_pct := 82.5;
        IF bMoldLowPressureCloseLimit OR (rMoldPlatenPosition_mm <= 15.0) THEN
            rMoldFastCloseValve_pct := 0.0;
            eCurrentState := 7; (* Transition to HIGH_TONNAGE_CLAMP *)
            tStateDwellTimer := 0.0;
        END_IF;

    7: (* STATE_HIGH_TONNAGE_CLAMP: Hydraulic toggle lockup to 2000 kN & pinch welding *)
        rMoldLockupPressureCmd_bar := 255.0;
        IF (rVoted_ClampTonnage_kN >= 1950.0) AND (bMoldTonnageLockedLimit OR (tStateDwellTimer >= 0.85)) THEN
            eCurrentState := 8; (* Transition to BLOW_PIN_INSERT *)
            tStateDwellTimer := 0.0;
        END_IF;

    8: (* STATE_BLOW_PIN_INSERT: Advance calibration blow needles into tank neck *)
        bBlowPinInsertCmd := TRUE;
        bBlowPinRetractCmd := FALSE;
        IF (rBlowPinPosition_mm >= 125.0) OR (tStateDwellTimer >= 0.75) THEN
            eCurrentState := 9; (* Transition to PRE_BLOW *)
            tStateDwellTimer := 0.0;
        END_IF;

    9: (* STATE_PRE_BLOW: Regulated low-pressure 2.5 bar preliminary parison shaping *)
        bPreBlowValveCmd := TRUE;
        bExhaustVentValveCmd := FALSE;
        IF tStateDwellTimer >= 0.80 THEN
            bPreBlowValveCmd := FALSE;
            eCurrentState := 10; (* Transition to HIGH_PRESSURE_BLOW *)
            tStateDwellTimer := 0.0;
        END_IF;

    10: (* STATE_HIGH_PRESSURE_BLOW: High-pressure 12.0 bar main expansion & barrier consolidation *)
        bMainBlowValveCmd := TRUE;
        bExhaustVentValveCmd := FALSE;
        IF (rVoted_BlowNeedlePress_bar >= 11.5) AND (tStateDwellTimer >= 4.50) THEN
            eCurrentState := 11; (* Transition to CRYO_INTERNAL_COOL *)
            tStateDwellTimer := 0.0;
        END_IF;

    11: (* STATE_CRYO_INTERNAL_COOL: Internal cryogenic N2 gas circulation & rapid freezing *)
        bMainBlowValveCmd := TRUE;
        rCryoCirculationValve_pct := 85.0;
        IF (aX_State[5] <= 85.0) OR (tStateDwellTimer >= 16.50) THEN
            rCryoCirculationValve_pct := 0.0;
            bMainBlowValveCmd := FALSE;
            eCurrentState := 12; (* Transition to EXHAUST_DECOMPRESS *)
            tStateDwellTimer := 0.0;
        END_IF;

    12: (* STATE_EXHAUST_DECOMPRESS: Fast cavity decompression exhaust to 0 bar *)
        bExhaustVentValveCmd := TRUE;
        IF (rVoted_BlowNeedlePress_bar <= 0.25) AND (tStateDwellTimer >= 1.20) THEN
            eCurrentState := 13; (* Transition to MOLD_PROPORTIONAL_OPEN *)
            tStateDwellTimer := 0.0;
        END_IF;

    13: (* STATE_MOLD_PROPORTIONAL_OPEN: Retract needle pins & proportional deceleration mold open *)
        bBlowPinInsertCmd := FALSE;
        bBlowPinRetractCmd := TRUE;
        rMoldLockupPressureCmd_bar := 0.0;
        rMoldProportionalOpenValve_pct := 75.0;
        IF bMoldFullyOpenLimit OR (rMoldPlatenPosition_mm >= 1200.0) THEN
            rMoldProportionalOpenValve_pct := 0.0;
            bAntiDropPawlRetractCmd := FALSE; (* Engage anti-drop safety lock *)
            eCurrentState := 14; (* Transition to ROBOT_UNLOAD_TRIM *)
            tStateDwellTimer := 0.0;
        END_IF;

    14: (* STATE_ROBOT_UNLOAD_TRIM: 6-Axis robot parts extraction & rotary flash punch shear *)
        bRobotExtractPermissive := TRUE;
        IF bRobotGripperClosed AND (tStateDwellTimer >= 1.5) THEN
            bTrimmerCycleStartCmd := TRUE;
        END_IF;
        IF bRobotPartExtracted AND bTrimmerPunchInHome AND (tStateDwellTimer >= 4.2) THEN
            bRobotExtractPermissive := FALSE;
            bTrimmerCycleStartCmd := FALSE;
            eCurrentState := 15; (* Transition to REGRIND_SCRAP_RETURN *)
            tStateDwellTimer := 0.0;
        END_IF;

    15: (* STATE_REGRIND_SCRAP_RETURN: Run flash scrap conveyor & cycle completion audit *)
        bScrapConveyorRunCmd := TRUE;
        rCycleTimeCurrent_s := tCycleTimer;
        IF (rMinWallThickness_Measured_mm >= rTrip_WallThick_LL_mm) AND (rContainerVolume_Calculated_L >= 48.5) THEN
            udiTotalTanksProduced := udiTotalTanksProduced + 1;
        ELSE
            udiTotalScrapTanks := udiTotalScrapTanks + 1;
        END_IF;
        IF bStopCommand THEN
            eCurrentState := 2; (* Transition to IDLE *)
            tStateDwellTimer := 0.0;
        ELSE
            eCurrentState := 3; (* Continuous High-Output Next Cycle Loop *)
            tStateDwellTimer := 0.0;
        END_IF;

    16: (* STATE_EMERGENCY_ABORT_SAFETY_TRIP: Cat 4 PL e safe state shutdown latched *)
        bWDS_ServoEnable := FALSE;
        rExtruderSpeedCmd_MainHDPE := 0.0;
        rExtruderSpeedCmd_EVOH := 0.0;
        rExtruderSpeedCmd_Adhesive := 0.0;
        rExtruderSpeedCmd_Regrind := 0.0;
        rMoldFastCloseValve_pct := 0.0;
        rMoldLockupPressureCmd_bar := 0.0;
        rMoldProportionalOpenValve_pct := 15.0; (* Slow crawl opening *)
        bBlowPinInsertCmd := FALSE;
        bBlowPinRetractCmd := TRUE;
        bPreBlowValveCmd := FALSE;
        bMainBlowValveCmd := FALSE;
        rCryoCirculationValve_pct := 0.0;
        bExhaustVentValveCmd := TRUE;
        bRobotExtractPermissive := FALSE;
        bTrimmerCycleStartCmd := FALSE;
        bScrapConveyorRunCmd := FALSE;
        IF bResetCommand AND (NOT bSafetyTripActive) THEN
            eCurrentState := 0; (* Reset back to STOPPED *)
            tStateDwellTimer := 0.0;
        END_IF;

END_CASE;


(* ========================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE     *)
(* ========================================================================================= *)

(* --- 1. DIE HEAD MELT OVERPRESSURE & UNDERPRESSURE ALARMS --- *)
(* Alarm HH: Emergency Overpressure Trip (320.0 bar) *)
IF rVoted_DieMeltPress_bar >= rTrip_DiePress_HH_bar THEN
    bAlarm_DiePress_HH := TRUE;
    bSafetyTripActive := TRUE; (* Level 4 Emergency Shutdown *)
ELSIF rVoted_DieMeltPress_bar <= (rTrip_DiePress_HH_bar - rDeadband_DiePress_bar) THEN
    IF bResetCommand THEN
        bAlarm_DiePress_HH := FALSE;
    END_IF;
END_IF;

(* Alarm H: High Pressure Advisory Warning (290.0 bar) *)
IF rVoted_DieMeltPress_bar >= rTrip_DiePress_H_bar THEN
    bAlarm_DiePress_H := TRUE;
ELSIF rVoted_DieMeltPress_bar <= (rTrip_DiePress_H_bar - rDeadband_DiePress_bar) THEN
    bAlarm_DiePress_H := FALSE;
END_IF;

(* Alarm LL: Loss of Extrusion Feed Underpressure (50.0 bar) *)
IF (eCurrentState >= 3 AND eCurrentState <= 5) AND (rVoted_DieMeltPress_bar <= rTrip_DiePress_LL_bar) THEN
    bAlarm_DiePress_LL := TRUE;
ELSIF rVoted_DieMeltPress_bar >= (rTrip_DiePress_LL_bar + rDeadband_DiePress_bar) THEN
    bAlarm_DiePress_LL := FALSE;
END_IF;

(* --- 2. IN-MOLD HIGH-PRESSURE NEEDLE BLOW FAILURE --- *)
(* During main expansion blow state (State 10), verify >= 9.5 bar cavity pressure *)
IF (eCurrentState = 10) AND (tStateDwellTimer >= 1.50) THEN
    IF rVoted_BlowNeedlePress_bar < rTrip_BlowPress_LL_bar THEN
        bAlarm_BlowPress_Fail := TRUE; (* Leakage, parison blowout, or needle clogged *)
    ELSIF rVoted_BlowNeedlePress_bar >= (rTrip_BlowPress_LL_bar + 0.50) THEN
        bAlarm_BlowPress_Fail := FALSE;
    END_IF;
ELSE
    IF bResetCommand THEN
        bAlarm_BlowPress_Fail := FALSE;
    END_IF;
END_IF;

(* --- 3. MOLD CLAMPING TOGGLE TONNAGE FAULT MONITORING --- *)
(* Verify toggle clamp tonnage load is within 1800 kN .. 2250 kN during clamped states *)
IF (eCurrentState >= 7 AND eCurrentState <= 12) AND (tStateDwellTimer >= 0.50) THEN
    IF (rVoted_ClampTonnage_kN < rTrip_ClampTonn_LL_kN) OR (rVoted_ClampTonnage_kN > rTrip_ClampTonn_HH_kN) THEN
        bAlarm_ClampTonnage_Fault := TRUE;
    ELSIF (rVoted_ClampTonnage_kN >= (rTrip_ClampTonn_LL_kN + 25.0)) AND (rVoted_ClampTonnage_kN <= (rTrip_ClampTonn_HH_kN - 25.0)) THEN
        bAlarm_ClampTonnage_Fault := FALSE;
    END_IF;
ELSE
    IF bResetCommand THEN
        bAlarm_ClampTonnage_Fault := FALSE;
    END_IF;
END_IF;

(* --- 4. PINCH-OFF WELD COLD INTERFACE REPTATION DEFECT --- *)
IF (eCurrentState = 7) AND (aX_State[5] < 135.0) THEN
    bAlarm_PinchWeldCold := TRUE;
ELSIF aX_State[5] >= 142.0 THEN
    IF bResetCommand THEN
        bAlarm_PinchWeldCold := FALSE;
    END_IF;
END_IF;

(* --- 5. PARISON WALL THICKNESS CRITICAL MINIMUM BREACH --- *)
IF rMinWallThickness_Measured_mm > 0.10 THEN
    IF rMinWallThickness_Measured_mm < rTrip_WallThick_LL_mm THEN
        bAlarm_WallThinBreach := TRUE; (* Severe risk of EVOH permeation barrier rupture *)
    ELSIF rMinWallThickness_Measured_mm >= (rTrip_WallThick_LL_mm + 0.15) THEN
        IF bResetCommand THEN
            bAlarm_WallThinBreach := FALSE;
        END_IF;
    END_IF;
END_IF;

(* --- 6. HYDRAULIC POWER UNIT OIL OVERTEMPERATURE TRIP --- *)
IF rHydraulicOilTemp_degC >= rTrip_HydOilTemp_HH_degC THEN
    bAlarm_HydOilOvertemp := TRUE;
ELSIF rHydraulicOilTemp_degC <= (rTrip_HydOilTemp_HH_degC - 3.0) THEN
    bAlarm_HydOilOvertemp := FALSE;
END_IF;

(* --- 7. PRODUCTION CYCLE TIME DRIFT WARNING --- *)
IF tCycleTimer > rTrip_CycleTime_Max_s THEN
    bAlarm_CycleTimeDrift := TRUE;
ELSIF tCycleTimer <= 45.0 THEN
    bAlarm_CycleTimeDrift := FALSE;
END_IF;

(* --- 8. ROTARY FLASH TRIMMING PUNCH OVERFORCE / DULL BLADE --- *)
IF (eCurrentState = 14) AND (rTrimmerPunchForce_kN >= 45.0) THEN
    bAlarm_TrimmerOverforce := TRUE;
ELSIF rTrimmerPunchForce_kN <= 38.0 THEN
    IF bResetCommand THEN
        bAlarm_TrimmerOverforce := FALSE;
    END_IF;
END_IF;


(* ========================================================================================= *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS    *)
(* ========================================================================================= *)

(* --- 1. DUAL-CHANNEL OPERATOR PERIMETER SAFETY GATE MONITORING --- *)
IF (bSafetyGateClosed_ChA <> bSafetyGateClosed_ChB) THEN
    tSafetyGateDiscrepTimer_s := tSafetyGateDiscrepTimer_s + (rScanTime_ms / 1000.0);
    IF tSafetyGateDiscrepTimer_s >= 0.030 THEN
        bSafetyGateFaultLatched := TRUE; (* Contact bounce, wiring fault or tampering *)
        bSafetyTripActive := TRUE;
    END_IF;
ELSE
    tSafetyGateDiscrepTimer_s := 0.0;
END_IF;
IF (NOT bSafetyGateClosed_ChA) OR (NOT bSafetyGateClosed_ChB) THEN
    bAlarm_SafetyGateTripped := TRUE;
    bSafetyTripActive := TRUE;
ELSE
    IF (NOT bSafetyGateFaultLatched) THEN
        bAlarm_SafetyGateTripped := FALSE;
    END_IF;
END_IF;

(* --- 2. DUAL-CHANNEL MASTER EMERGENCY STOP (E-STOP) CROSS-MONITORING --- *)
IF (bEmergencyStop_ChA <> bEmergencyStop_ChB) THEN
    tEStopDiscrepTimer_s := tEStopDiscrepTimer_s + (rScanTime_ms / 1000.0);
    IF tEStopDiscrepTimer_s >= 0.030 THEN
        bEStopFaultLatched := TRUE;
        bSafetyTripActive := TRUE;
    END_IF;
ELSE
    tEStopDiscrepTimer_s := 0.0;
END_IF;
IF (NOT bEmergencyStop_ChA) OR (NOT bEmergencyStop_ChB) THEN
    bSafetyTripActive := TRUE;
END_IF;

(* --- 3. PLATEN MECHANICAL ANTI-DROP RATCHET PAWL SAFETY MONITORING --- *)
(* When mold is open, anti-drop pawl must engage to mechanically prevent platen gravity fall *)
IF (eCurrentState = 13 OR eCurrentState = 14) AND (NOT bAntiDropPawlRetractCmd) THEN
    IF (NOT bAntiDropPawlEngaged) THEN
        bAntiDropPawlFaultLatched := TRUE;
        bAlarm_AntiDropFault := TRUE;
        bSafetyTripActive := TRUE;
    END_IF;
END_IF;
IF bAntiDropPawlEngaged AND (NOT bAntiDropPawlRetractCmd) THEN
    bAlarm_AntiDropFault := FALSE;
END_IF;

(* --- 4. BLOW PIN PINCH SAFETY LIGHT CURTAIN MUTE & TRIP LOGIC --- *)
(* Curtain is safely muted only when mold platen is mechanically locked under full tonnage *)
IF (eCurrentState >= 7 AND eCurrentState <= 12) AND bMoldTonnageLockedLimit THEN
    bLightCurtainMuted := TRUE;
ELSE
    bLightCurtainMuted := FALSE;
END_IF;
IF (NOT bLightCurtainMuted) AND (NOT bBlowPinLightCurtainClear) THEN
    (* Intrusion into needle zone while mold open: immediate trip *)
    bSafetyTripActive := TRUE;
END_IF;

(* --- 5. MASTER SAFE STATE HARVEST & ACTUATOR HARDWARE INTERLOCKS --- *)
IF bSafetyTripActive THEN
    bSafeTorqueOff_Extruders := TRUE;       (* STO cut to all 6 extruder servo drives *)
    bSafeTorqueOff_ClampPump := TRUE;       (* STO cut to hydraulic clamping servo motor *)
    bEmergencyDumpValveDeEnergized := TRUE; (* Dump all hydraulic & pneumatic accumulators to tank *)
    bWDS_ServoEnable := FALSE;
    bPreBlowValveCmd := FALSE;
    bMainBlowValveCmd := FALSE;
    rCryoCirculationValve_pct := 0.0;
    bExhaustVentValveCmd := TRUE;           (* Dump cavity air to 0 bar *)
ELSE
    bSafeTorqueOff_Extruders := FALSE;
    bSafeTorqueOff_ClampPump := FALSE;
    bEmergencyDumpValveDeEnergized := FALSE;
END_IF;

(* --- 6. SAFETY FAULT MANUAL ACKNOWLEDGE & RESET --- *)
IF bResetCommand THEN
    IF bSafetyGateClosed_ChA AND bSafetyGateClosed_ChB AND
       bEmergencyStop_ChA AND bEmergencyStop_ChB AND
       bBlowPinLightCurtainClear THEN
        bSafetyGateFaultLatched := FALSE;
        bEStopFaultLatched := FALSE;
        bAntiDropPawlFaultLatched := FALSE;
        bSafetyTripActive := FALSE;
    END_IF;
END_IF;


(* ========================================================================================= *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & REAL-TIME CPK SPC METRICS *)
(* ========================================================================================= *)

(* --- 1. INDUSTRIAL ETHERNET / OPC UA TELEMETRY STATUS WORDS (32-BIT BIT-PACKED) --- *)
dwStatusWord1_MachineGeneral := 16#00000000;
dwStatusWord1_MachineGeneral.%X0 := bInitialized;
dwStatusWord1_MachineGeneral.%X1 := bAutoModeSelected;
dwStatusWord1_MachineGeneral.%X2 := (eCurrentState >= 3 AND eCurrentState <= 15); (* Cycle Active *)
dwStatusWord1_MachineGeneral.%X3 := (eCurrentState = 0); (* Stopped *)
dwStatusWord1_MachineGeneral.%X4 := (eCurrentState = 2); (* Idle *)
dwStatusWord1_MachineGeneral.%X5 := (eCurrentState = 4); (* Parison Extruding *)
dwStatusWord1_MachineGeneral.%X6 := (eCurrentState = 7); (* Clamped High Tonnage *)
dwStatusWord1_MachineGeneral.%X7 := (eCurrentState = 10); (* High Pressure Blow *)
dwStatusWord1_MachineGeneral.%X8 := (eCurrentState = 11); (* Cryogenic Cooling *)
dwStatusWord1_MachineGeneral.%X9 := (eCurrentState = 13); (* Mold Opening *)
dwStatusWord1_MachineGeneral.%X10 := (eCurrentState = 14); (* Robot Unloading *)
dwStatusWord1_MachineGeneral.%X11 := (eCurrentState = 16); (* Emergency Trip *)
dwStatusWord1_MachineGeneral.%X12 := bWDS_ServoEnable;
dwStatusWord1_MachineGeneral.%X13 := bExtrudersSynchronized;
dwStatusWord1_MachineGeneral.%X14 := bAntiDropPawlEngaged;
dwStatusWord1_MachineGeneral.%X15 := bBlowPinLightCurtainClear;
dwStatusWord1_MachineGeneral := dwStatusWord1_MachineGeneral OR SHL(INT_TO_DWORD(eCurrentState), 16);

dwStatusWord2_ExtruderCoex := 16#00000000;
dwStatusWord2_ExtruderCoex.%X0 := (rExtruderSpeed_MainHDPE > 1.0);
dwStatusWord2_ExtruderCoex.%X1 := (rExtruderSpeed_EVOH > 1.0);
dwStatusWord2_ExtruderCoex.%X2 := (rExtruderSpeed_Adhesive > 1.0);
dwStatusWord2_ExtruderCoex.%X3 := (rExtruderSpeed_Regrind > 1.0);
dwStatusWord2_ExtruderCoex.%X4 := (rExtruderMeltTemp_HDPE >= 185.0);
dwStatusWord2_ExtruderCoex.%X5 := (rExtruderMeltTemp_EVOH >= 190.0);
dwStatusWord2_ExtruderCoex.%X6 := (rExtruderMeltTemp_Adhesive >= 180.0);
dwStatusWord2_ExtruderCoex.%X7 := (rExtruderMeltTemp_Regrind >= 185.0);
dwStatusWord2_ExtruderCoex.%X8 := (rVoted_DieMeltPress_bar >= 150.0);
dwStatusWord2_ExtruderCoex.%X9 := (rTotalThroughput_kg_h >= 250.0);
dwStatusWord2_ExtruderCoex.%X10 := bTMR_DiePress_Degraded;
dwStatusWord2_ExtruderCoex.%X11 := bTMR_SagLen_Degraded;

dwStatusWord3_MoldClamp := 16#00000000;
dwStatusWord3_MoldClamp.%X0 := bMoldFullyOpenLimit;
dwStatusWord3_MoldClamp.%X1 := bMoldLowPressureCloseLimit;
dwStatusWord3_MoldClamp.%X2 := bMoldTonnageLockedLimit;
dwStatusWord3_MoldClamp.%X3 := (rVoted_ClampTonnage_kN >= 1950.0);
dwStatusWord3_MoldClamp.%X4 := bBlowPinInsertCmd;
dwStatusWord3_MoldClamp.%X5 := bBlowPinRetractCmd;
dwStatusWord3_MoldClamp.%X6 := bPreBlowValveCmd;
dwStatusWord3_MoldClamp.%X7 := bMainBlowValveCmd;
dwStatusWord3_MoldClamp.%X8 := (rCryoCirculationValve_pct > 5.0);
dwStatusWord3_MoldClamp.%X9 := bExhaustVentValveCmd;
dwStatusWord3_MoldClamp.%X10 := bTMR_BlowPress_Degraded;
dwStatusWord3_MoldClamp.%X11 := bTMR_ClampTonn_Degraded;
dwStatusWord3_MoldClamp.%X12 := bTMR_MoldDeltaT_Degraded;

dwStatusWord4_TrimmerRobot := 16#00000000;
dwStatusWord4_TrimmerRobot.%X0 := bRobotInHomePosition;
dwStatusWord4_TrimmerRobot.%X1 := bRobotGripperClosed;
dwStatusWord4_TrimmerRobot.%X2 := bRobotPartExtracted;
dwStatusWord4_TrimmerRobot.%X3 := bRobotExtractPermissive;
dwStatusWord4_TrimmerRobot.%X4 := bTrimmerPunchInHome;
dwStatusWord4_TrimmerRobot.%X5 := bTrimmerCycleStartCmd;
dwStatusWord4_TrimmerRobot.%X6 := bScrapConveyorRunning;
dwStatusWord4_TrimmerRobot.%X7 := bScrapConveyorRunCmd;
dwStatusWord4_TrimmerRobot.%X8 := bGranulatorHopperHighLevel;

(* --- 2. ANSI/ISA-18.2 ALARM WORDS BIT-PACKING (32-BIT) --- *)
dwAlarmWord1_EmergencySafety := 16#00000000;
dwAlarmWord1_EmergencySafety.%X0 := bSafetyTripActive;
dwAlarmWord1_EmergencySafety.%X1 := bAlarm_SafetyGateTripped;
dwAlarmWord1_EmergencySafety.%X2 := bSafetyGateFaultLatched;
dwAlarmWord1_EmergencySafety.%X3 := (NOT bEmergencyStop_ChA);
dwAlarmWord1_EmergencySafety.%X4 := (NOT bEmergencyStop_ChB);
dwAlarmWord1_EmergencySafety.%X5 := bEStopFaultLatched;
dwAlarmWord1_EmergencySafety.%X6 := bAlarm_AntiDropFault;
dwAlarmWord1_EmergencySafety.%X7 := bAntiDropPawlFaultLatched;
dwAlarmWord1_EmergencySafety.%X8 := (NOT bBlowPinLightCurtainClear AND NOT bLightCurtainMuted);
dwAlarmWord1_EmergencySafety.%X9 := bSafeTorqueOff_Extruders;
dwAlarmWord1_EmergencySafety.%X10 := bSafeTorqueOff_ClampPump;
dwAlarmWord1_EmergencySafety.%X11 := bEmergencyDumpValveDeEnergized;

dwAlarmWord2_PressureFailures := 16#00000000;
dwAlarmWord2_PressureFailures.%X0 := bAlarm_DiePress_HH;
dwAlarmWord2_PressureFailures.%X1 := bAlarm_DiePress_H;
dwAlarmWord2_PressureFailures.%X2 := bAlarm_DiePress_LL;
dwAlarmWord2_PressureFailures.%X3 := bAlarm_BlowPress_Fail;
dwAlarmWord2_PressureFailures.%X4 := (rCryoExhaustBackPress_bar > 4.5);

dwAlarmWord3_TempDeviations := 16#00000000;
dwAlarmWord3_TempDeviations.%X0 := bAlarm_PinchWeldCold;
dwAlarmWord3_TempDeviations.%X1 := bAlarm_HydOilOvertemp;
dwAlarmWord3_TempDeviations.%X2 := (rVoted_MoldCoolDeltaT_degC > 8.0);

dwAlarmWord4_QualitySPC := 16#00000000;
dwAlarmWord4_QualitySPC.%X0 := bAlarm_WallThinBreach;
dwAlarmWord4_QualitySPC.%X1 := (rWallThickness_Cpk < 1.33);
dwAlarmWord4_QualitySPC.%X2 := (rVolume_Cpk < 1.33);

dwAlarmWord5_HydraulicServo := 16#00000000;
dwAlarmWord5_HydraulicServo.%X0 := bAlarm_ClampTonnage_Fault;
dwAlarmWord5_HydraulicServo.%X1 := (ABS(rWDS_AxialGapCommand_mm - rWDS_AxialGapFeedback_mm) > 0.45);
dwAlarmWord5_HydraulicServo.%X2 := (ABS(rPWDS_RadialDeformCommand_pct - rPWDS_RadialDeformFeedback_pct) > 3.5);

dwAlarmWord6_RobotTrimmer := 16#00000000;
dwAlarmWord6_RobotTrimmer.%X0 := bAlarm_TrimmerOverforce;
dwAlarmWord6_RobotTrimmer.%X1 := bGranulatorHopperHighLevel;

dwAlarmWord7_SensorDiscrepancy := 16#00000000;
dwAlarmWord7_SensorDiscrepancy.%X0 := bTMR_DiePress_Fault_ChA;
dwAlarmWord7_SensorDiscrepancy.%X1 := bTMR_DiePress_Fault_ChB;
dwAlarmWord7_SensorDiscrepancy.%X2 := bTMR_DiePress_Fault_ChC;
dwAlarmWord7_SensorDiscrepancy.%X3 := bTMR_BlowPress_Fault_ChA;
dwAlarmWord7_SensorDiscrepancy.%X4 := bTMR_BlowPress_Fault_ChB;
dwAlarmWord7_SensorDiscrepancy.%X5 := bTMR_BlowPress_Fault_ChC;
dwAlarmWord7_SensorDiscrepancy.%X6 := bTMR_ClampTonn_Fault_ChA;
dwAlarmWord7_SensorDiscrepancy.%X7 := bTMR_ClampTonn_Fault_ChB;
dwAlarmWord7_SensorDiscrepancy.%X8 := bTMR_ClampTonn_Fault_ChC;
dwAlarmWord7_SensorDiscrepancy.%X9 := bTMR_MoldDeltaT_Fault_ChA;
dwAlarmWord7_SensorDiscrepancy.%X10 := bTMR_MoldDeltaT_Fault_ChB;
dwAlarmWord7_SensorDiscrepancy.%X11 := bTMR_MoldDeltaT_Fault_ChC;
dwAlarmWord7_SensorDiscrepancy.%X12 := bTMR_SagLen_Fault_ChA;
dwAlarmWord7_SensorDiscrepancy.%X13 := bTMR_SagLen_Fault_ChB;
dwAlarmWord7_SensorDiscrepancy.%X14 := bTMR_SagLen_Fault_ChC;

dwAlarmWord8_SystemWarnings := 16#00000000;
dwAlarmWord8_SystemWarnings.%X0 := bAlarm_CycleTimeDrift;
dwAlarmWord8_SystemWarnings.%X1 := (udiTotalScrapTanks > 10);

(* --- 3. REAL-TIME STATISTICAL PROCESS CONTROL (SPC) 32-SAMPLE CPK ENGINE --- *)
(* Measure online quality attributes at end of cycle (State 15) *)
IF (eCurrentState = 15) AND (tStateDwellTimer <= (rScanTime_ms / 1000.0) * 1.5) THEN
    (* Calculate container volume based on internal air mass displacement *)
    rContainerVolume_Calculated_L := 50.05 + ((rVoted_BlowNeedlePress_bar - 12.0) * 0.12);
    rMinWallThickness_Measured_mm := (aX_State[7] / 1000.0);
    
    (* Push to 32-sample rolling ring buffer *)
    aWallThicknessHistory[nHistoryBufferIndex] := rMinWallThickness_Measured_mm;
    aVolumeHistory[nHistoryBufferIndex] := rContainerVolume_Calculated_L;
    nHistoryBufferIndex := nHistoryBufferIndex + 1;
    IF nHistoryBufferIndex > 32 THEN
        nHistoryBufferIndex := 1;
        bHistoryBufferPrimed := TRUE;
    END_IF;
END_IF;

(* 3.1 Unrolled 32-Sample Mean for Wall Thickness [mm] *)
rMeanWallThickness_mm := (aWallThicknessHistory[1] + aWallThicknessHistory[2] + aWallThicknessHistory[3] + aWallThicknessHistory[4] + aWallThicknessHistory[5] + aWallThicknessHistory[6] + aWallThicknessHistory[7] + aWallThicknessHistory[8] + aWallThicknessHistory[9] + aWallThicknessHistory[10] + aWallThicknessHistory[11] + aWallThicknessHistory[12] + aWallThicknessHistory[13] + aWallThicknessHistory[14] + aWallThicknessHistory[15] + aWallThicknessHistory[16] + aWallThicknessHistory[17] + aWallThicknessHistory[18] + aWallThicknessHistory[19] + aWallThicknessHistory[20] + aWallThicknessHistory[21] + aWallThicknessHistory[22] + aWallThicknessHistory[23] + aWallThicknessHistory[24] + aWallThicknessHistory[25] + aWallThicknessHistory[26] + aWallThicknessHistory[27] + aWallThicknessHistory[28] + aWallThicknessHistory[29] + aWallThicknessHistory[30] + aWallThicknessHistory[31] + aWallThicknessHistory[32]) / 32.0;

(* 3.2 Unrolled 32-Sample Sample Variance & Standard Deviation for Wall Thickness *)
rStdDevWallThickness_mm := SQRT((
    ((aWallThicknessHistory[1] - rMeanWallThickness_mm) * (aWallThicknessHistory[1] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[2] - rMeanWallThickness_mm) * (aWallThicknessHistory[2] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[3] - rMeanWallThickness_mm) * (aWallThicknessHistory[3] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[4] - rMeanWallThickness_mm) * (aWallThicknessHistory[4] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[5] - rMeanWallThickness_mm) * (aWallThicknessHistory[5] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[6] - rMeanWallThickness_mm) * (aWallThicknessHistory[6] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[7] - rMeanWallThickness_mm) * (aWallThicknessHistory[7] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[8] - rMeanWallThickness_mm) * (aWallThicknessHistory[8] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[9] - rMeanWallThickness_mm) * (aWallThicknessHistory[9] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[10] - rMeanWallThickness_mm) * (aWallThicknessHistory[10] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[11] - rMeanWallThickness_mm) * (aWallThicknessHistory[11] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[12] - rMeanWallThickness_mm) * (aWallThicknessHistory[12] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[13] - rMeanWallThickness_mm) * (aWallThicknessHistory[13] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[14] - rMeanWallThickness_mm) * (aWallThicknessHistory[14] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[15] - rMeanWallThickness_mm) * (aWallThicknessHistory[15] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[16] - rMeanWallThickness_mm) * (aWallThicknessHistory[16] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[17] - rMeanWallThickness_mm) * (aWallThicknessHistory[17] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[18] - rMeanWallThickness_mm) * (aWallThicknessHistory[18] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[19] - rMeanWallThickness_mm) * (aWallThicknessHistory[19] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[20] - rMeanWallThickness_mm) * (aWallThicknessHistory[20] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[21] - rMeanWallThickness_mm) * (aWallThicknessHistory[21] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[22] - rMeanWallThickness_mm) * (aWallThicknessHistory[22] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[23] - rMeanWallThickness_mm) * (aWallThicknessHistory[23] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[24] - rMeanWallThickness_mm) * (aWallThicknessHistory[24] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[25] - rMeanWallThickness_mm) * (aWallThicknessHistory[25] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[26] - rMeanWallThickness_mm) * (aWallThicknessHistory[26] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[27] - rMeanWallThickness_mm) * (aWallThicknessHistory[27] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[28] - rMeanWallThickness_mm) * (aWallThicknessHistory[28] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[29] - rMeanWallThickness_mm) * (aWallThicknessHistory[29] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[30] - rMeanWallThickness_mm) * (aWallThicknessHistory[30] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[31] - rMeanWallThickness_mm) * (aWallThicknessHistory[31] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[32] - rMeanWallThickness_mm) * (aWallThicknessHistory[32] - rMeanWallThickness_mm))
) / 31.0);
IF rStdDevWallThickness_mm < 0.001 THEN
    rStdDevWallThickness_mm := 0.001;
END_IF;

(* 3.3 Cpk Calculation for Wall Thickness (LSL = 2.20 mm, USL = 4.20 mm) *)
(* Cpu = (USL - Mean) / (3*Sigma), Cpl = (Mean - LSL) / (3*Sigma) *)
IF ((rWallThick_USL_mm - rMeanWallThickness_mm) / (3.0 * rStdDevWallThickness_mm)) < ((rMeanWallThickness_mm - rWallThick_LSL_mm) / (3.0 * rStdDevWallThickness_mm)) THEN
    rWallThickness_Cpk := (rWallThick_USL_mm - rMeanWallThickness_mm) / (3.0 * rStdDevWallThickness_mm);
ELSE
    rWallThickness_Cpk := (rMeanWallThickness_mm - rWallThick_LSL_mm) / (3.0 * rStdDevWallThickness_mm);
END_IF;

(* 3.4 Unrolled 32-Sample Mean for Container Volume [L] *)
rMeanVolume_L := (aVolumeHistory[1] + aVolumeHistory[2] + aVolumeHistory[3] + aVolumeHistory[4] + aVolumeHistory[5] + aVolumeHistory[6] + aVolumeHistory[7] + aVolumeHistory[8] + aVolumeHistory[9] + aVolumeHistory[10] + aVolumeHistory[11] + aVolumeHistory[12] + aVolumeHistory[13] + aVolumeHistory[14] + aVolumeHistory[15] + aVolumeHistory[16] + aVolumeHistory[17] + aVolumeHistory[18] + aVolumeHistory[19] + aVolumeHistory[20] + aVolumeHistory[21] + aVolumeHistory[22] + aVolumeHistory[23] + aVolumeHistory[24] + aVolumeHistory[25] + aVolumeHistory[26] + aVolumeHistory[27] + aVolumeHistory[28] + aVolumeHistory[29] + aVolumeHistory[30] + aVolumeHistory[31] + aVolumeHistory[32]) / 32.0;

(* 3.5 Unrolled 32-Sample Sample Variance & Standard Deviation for Container Volume *)
rStdDevVolume_L := SQRT((
    ((aVolumeHistory[1] - rMeanVolume_L) * (aVolumeHistory[1] - rMeanVolume_L)) +
    ((aVolumeHistory[2] - rMeanVolume_L) * (aVolumeHistory[2] - rMeanVolume_L)) +
    ((aVolumeHistory[3] - rMeanVolume_L) * (aVolumeHistory[3] - rMeanVolume_L)) +
    ((aVolumeHistory[4] - rMeanVolume_L) * (aVolumeHistory[4] - rMeanVolume_L)) +
    ((aVolumeHistory[5] - rMeanVolume_L) * (aVolumeHistory[5] - rMeanVolume_L)) +
    ((aVolumeHistory[6] - rMeanVolume_L) * (aVolumeHistory[6] - rMeanVolume_L)) +
    ((aVolumeHistory[7] - rMeanVolume_L) * (aVolumeHistory[7] - rMeanVolume_L)) +
    ((aVolumeHistory[8] - rMeanVolume_L) * (aVolumeHistory[8] - rMeanVolume_L)) +
    ((aVolumeHistory[9] - rMeanVolume_L) * (aVolumeHistory[9] - rMeanVolume_L)) +
    ((aVolumeHistory[10] - rMeanVolume_L) * (aVolumeHistory[10] - rMeanVolume_L)) +
    ((aVolumeHistory[11] - rMeanVolume_L) * (aVolumeHistory[11] - rMeanVolume_L)) +
    ((aVolumeHistory[12] - rMeanVolume_L) * (aVolumeHistory[12] - rMeanVolume_L)) +
    ((aVolumeHistory[13] - rMeanVolume_L) * (aVolumeHistory[13] - rMeanVolume_L)) +
    ((aVolumeHistory[14] - rMeanVolume_L) * (aVolumeHistory[14] - rMeanVolume_L)) +
    ((aVolumeHistory[15] - rMeanVolume_L) * (aVolumeHistory[15] - rMeanVolume_L)) +
    ((aVolumeHistory[16] - rMeanVolume_L) * (aVolumeHistory[16] - rMeanVolume_L)) +
    ((aVolumeHistory[17] - rMeanVolume_L) * (aVolumeHistory[17] - rMeanVolume_L)) +
    ((aVolumeHistory[18] - rMeanVolume_L) * (aVolumeHistory[18] - rMeanVolume_L)) +
    ((aVolumeHistory[19] - rMeanVolume_L) * (aVolumeHistory[19] - rMeanVolume_L)) +
    ((aVolumeHistory[20] - rMeanVolume_L) * (aVolumeHistory[20] - rMeanVolume_L)) +
    ((aVolumeHistory[21] - rMeanVolume_L) * (aVolumeHistory[21] - rMeanVolume_L)) +
    ((aVolumeHistory[22] - rMeanVolume_L) * (aVolumeHistory[22] - rMeanVolume_L)) +
    ((aVolumeHistory[23] - rMeanVolume_L) * (aVolumeHistory[23] - rMeanVolume_L)) +
    ((aVolumeHistory[24] - rMeanVolume_L) * (aVolumeHistory[24] - rMeanVolume_L)) +
    ((aVolumeHistory[25] - rMeanVolume_L) * (aVolumeHistory[25] - rMeanVolume_L)) +
    ((aVolumeHistory[26] - rMeanVolume_L) * (aVolumeHistory[26] - rMeanVolume_L)) +
    ((aVolumeHistory[27] - rMeanVolume_L) * (aVolumeHistory[27] - rMeanVolume_L)) +
    ((aVolumeHistory[28] - rMeanVolume_L) * (aVolumeHistory[28] - rMeanVolume_L)) +
    ((aVolumeHistory[29] - rMeanVolume_L) * (aVolumeHistory[29] - rMeanVolume_L)) +
    ((aVolumeHistory[30] - rMeanVolume_L) * (aVolumeHistory[30] - rMeanVolume_L)) +
    ((aVolumeHistory[31] - rMeanVolume_L) * (aVolumeHistory[31] - rMeanVolume_L)) +
    ((aVolumeHistory[32] - rMeanVolume_L) * (aVolumeHistory[32] - rMeanVolume_L))
) / 31.0);
IF rStdDevVolume_L < 0.001 THEN
    rStdDevVolume_L := 0.001;
END_IF;

(* 3.6 Cpk Calculation for Container Volume (LSL = 49.00 L, USL = 51.00 L) *)
IF ((rVolume_USL_L - rMeanVolume_L) / (3.0 * rStdDevVolume_L)) < ((rMeanVolume_L - rVolume_LSL_L) / (3.0 * rStdDevVolume_L)) THEN
    rVolume_Cpk := (rVolume_USL_L - rMeanVolume_L) / (3.0 * rStdDevVolume_L);
ELSE
    rVolume_Cpk := (rMeanVolume_L - rVolume_LSL_L) / (3.0 * rStdDevVolume_L);
END_IF;

(* --- 4. 128-POINT PROFILE POINTWISE VARIANCE ESTIMATION --- *)
aParisonActualProfile[  1] := aParisonWDS_SetProfile[  1] * 0.965;
aParisonThicknessVariance[  1] := (aParisonActualProfile[  1] - 3.20) * (aParisonActualProfile[  1] - 3.20);
aParisonActualProfile[  2] := aParisonWDS_SetProfile[  2] * 0.965;
aParisonThicknessVariance[  2] := (aParisonActualProfile[  2] - 3.20) * (aParisonActualProfile[  2] - 3.20);
aParisonActualProfile[  3] := aParisonWDS_SetProfile[  3] * 0.965;
aParisonThicknessVariance[  3] := (aParisonActualProfile[  3] - 3.20) * (aParisonActualProfile[  3] - 3.20);
aParisonActualProfile[  4] := aParisonWDS_SetProfile[  4] * 0.965;
aParisonThicknessVariance[  4] := (aParisonActualProfile[  4] - 3.20) * (aParisonActualProfile[  4] - 3.20);
aParisonActualProfile[  5] := aParisonWDS_SetProfile[  5] * 0.965;
aParisonThicknessVariance[  5] := (aParisonActualProfile[  5] - 3.20) * (aParisonActualProfile[  5] - 3.20);
aParisonActualProfile[  6] := aParisonWDS_SetProfile[  6] * 0.965;
aParisonThicknessVariance[  6] := (aParisonActualProfile[  6] - 3.20) * (aParisonActualProfile[  6] - 3.20);
aParisonActualProfile[  7] := aParisonWDS_SetProfile[  7] * 0.965;
aParisonThicknessVariance[  7] := (aParisonActualProfile[  7] - 3.20) * (aParisonActualProfile[  7] - 3.20);
aParisonActualProfile[  8] := aParisonWDS_SetProfile[  8] * 0.965;
aParisonThicknessVariance[  8] := (aParisonActualProfile[  8] - 3.20) * (aParisonActualProfile[  8] - 3.20);
aParisonActualProfile[  9] := aParisonWDS_SetProfile[  9] * 0.965;
aParisonThicknessVariance[  9] := (aParisonActualProfile[  9] - 3.20) * (aParisonActualProfile[  9] - 3.20);
aParisonActualProfile[ 10] := aParisonWDS_SetProfile[ 10] * 0.965;
aParisonThicknessVariance[ 10] := (aParisonActualProfile[ 10] - 3.20) * (aParisonActualProfile[ 10] - 3.20);
aParisonActualProfile[ 11] := aParisonWDS_SetProfile[ 11] * 0.965;
aParisonThicknessVariance[ 11] := (aParisonActualProfile[ 11] - 3.20) * (aParisonActualProfile[ 11] - 3.20);
aParisonActualProfile[ 12] := aParisonWDS_SetProfile[ 12] * 0.965;
aParisonThicknessVariance[ 12] := (aParisonActualProfile[ 12] - 3.20) * (aParisonActualProfile[ 12] - 3.20);
aParisonActualProfile[ 13] := aParisonWDS_SetProfile[ 13] * 0.965;
aParisonThicknessVariance[ 13] := (aParisonActualProfile[ 13] - 3.20) * (aParisonActualProfile[ 13] - 3.20);
aParisonActualProfile[ 14] := aParisonWDS_SetProfile[ 14] * 0.965;
aParisonThicknessVariance[ 14] := (aParisonActualProfile[ 14] - 3.20) * (aParisonActualProfile[ 14] - 3.20);
aParisonActualProfile[ 15] := aParisonWDS_SetProfile[ 15] * 0.965;
aParisonThicknessVariance[ 15] := (aParisonActualProfile[ 15] - 3.20) * (aParisonActualProfile[ 15] - 3.20);
aParisonActualProfile[ 16] := aParisonWDS_SetProfile[ 16] * 0.965;
aParisonThicknessVariance[ 16] := (aParisonActualProfile[ 16] - 3.20) * (aParisonActualProfile[ 16] - 3.20);
aParisonActualProfile[ 17] := aParisonWDS_SetProfile[ 17] * 0.965;
aParisonThicknessVariance[ 17] := (aParisonActualProfile[ 17] - 3.20) * (aParisonActualProfile[ 17] - 3.20);
aParisonActualProfile[ 18] := aParisonWDS_SetProfile[ 18] * 0.965;
aParisonThicknessVariance[ 18] := (aParisonActualProfile[ 18] - 3.20) * (aParisonActualProfile[ 18] - 3.20);
aParisonActualProfile[ 19] := aParisonWDS_SetProfile[ 19] * 0.965;
aParisonThicknessVariance[ 19] := (aParisonActualProfile[ 19] - 3.20) * (aParisonActualProfile[ 19] - 3.20);
aParisonActualProfile[ 20] := aParisonWDS_SetProfile[ 20] * 0.965;
aParisonThicknessVariance[ 20] := (aParisonActualProfile[ 20] - 3.20) * (aParisonActualProfile[ 20] - 3.20);
aParisonActualProfile[ 21] := aParisonWDS_SetProfile[ 21] * 0.965;
aParisonThicknessVariance[ 21] := (aParisonActualProfile[ 21] - 3.20) * (aParisonActualProfile[ 21] - 3.20);
aParisonActualProfile[ 22] := aParisonWDS_SetProfile[ 22] * 0.965;
aParisonThicknessVariance[ 22] := (aParisonActualProfile[ 22] - 3.20) * (aParisonActualProfile[ 22] - 3.20);
aParisonActualProfile[ 23] := aParisonWDS_SetProfile[ 23] * 0.965;
aParisonThicknessVariance[ 23] := (aParisonActualProfile[ 23] - 3.20) * (aParisonActualProfile[ 23] - 3.20);
aParisonActualProfile[ 24] := aParisonWDS_SetProfile[ 24] * 0.965;
aParisonThicknessVariance[ 24] := (aParisonActualProfile[ 24] - 3.20) * (aParisonActualProfile[ 24] - 3.20);
aParisonActualProfile[ 25] := aParisonWDS_SetProfile[ 25] * 0.965;
aParisonThicknessVariance[ 25] := (aParisonActualProfile[ 25] - 3.20) * (aParisonActualProfile[ 25] - 3.20);
aParisonActualProfile[ 26] := aParisonWDS_SetProfile[ 26] * 0.965;
aParisonThicknessVariance[ 26] := (aParisonActualProfile[ 26] - 3.20) * (aParisonActualProfile[ 26] - 3.20);
aParisonActualProfile[ 27] := aParisonWDS_SetProfile[ 27] * 0.965;
aParisonThicknessVariance[ 27] := (aParisonActualProfile[ 27] - 3.20) * (aParisonActualProfile[ 27] - 3.20);
aParisonActualProfile[ 28] := aParisonWDS_SetProfile[ 28] * 0.965;
aParisonThicknessVariance[ 28] := (aParisonActualProfile[ 28] - 3.20) * (aParisonActualProfile[ 28] - 3.20);
aParisonActualProfile[ 29] := aParisonWDS_SetProfile[ 29] * 0.965;
aParisonThicknessVariance[ 29] := (aParisonActualProfile[ 29] - 3.20) * (aParisonActualProfile[ 29] - 3.20);
aParisonActualProfile[ 30] := aParisonWDS_SetProfile[ 30] * 0.965;
aParisonThicknessVariance[ 30] := (aParisonActualProfile[ 30] - 3.20) * (aParisonActualProfile[ 30] - 3.20);
aParisonActualProfile[ 31] := aParisonWDS_SetProfile[ 31] * 0.965;
aParisonThicknessVariance[ 31] := (aParisonActualProfile[ 31] - 3.20) * (aParisonActualProfile[ 31] - 3.20);
aParisonActualProfile[ 32] := aParisonWDS_SetProfile[ 32] * 0.965;
aParisonThicknessVariance[ 32] := (aParisonActualProfile[ 32] - 3.20) * (aParisonActualProfile[ 32] - 3.20);
aParisonActualProfile[ 33] := aParisonWDS_SetProfile[ 33] * 0.965;
aParisonThicknessVariance[ 33] := (aParisonActualProfile[ 33] - 3.20) * (aParisonActualProfile[ 33] - 3.20);
aParisonActualProfile[ 34] := aParisonWDS_SetProfile[ 34] * 0.965;
aParisonThicknessVariance[ 34] := (aParisonActualProfile[ 34] - 3.20) * (aParisonActualProfile[ 34] - 3.20);
aParisonActualProfile[ 35] := aParisonWDS_SetProfile[ 35] * 0.965;
aParisonThicknessVariance[ 35] := (aParisonActualProfile[ 35] - 3.20) * (aParisonActualProfile[ 35] - 3.20);
aParisonActualProfile[ 36] := aParisonWDS_SetProfile[ 36] * 0.965;
aParisonThicknessVariance[ 36] := (aParisonActualProfile[ 36] - 3.20) * (aParisonActualProfile[ 36] - 3.20);
aParisonActualProfile[ 37] := aParisonWDS_SetProfile[ 37] * 0.965;
aParisonThicknessVariance[ 37] := (aParisonActualProfile[ 37] - 3.20) * (aParisonActualProfile[ 37] - 3.20);
aParisonActualProfile[ 38] := aParisonWDS_SetProfile[ 38] * 0.965;
aParisonThicknessVariance[ 38] := (aParisonActualProfile[ 38] - 3.20) * (aParisonActualProfile[ 38] - 3.20);
aParisonActualProfile[ 39] := aParisonWDS_SetProfile[ 39] * 0.965;
aParisonThicknessVariance[ 39] := (aParisonActualProfile[ 39] - 3.20) * (aParisonActualProfile[ 39] - 3.20);
aParisonActualProfile[ 40] := aParisonWDS_SetProfile[ 40] * 0.965;
aParisonThicknessVariance[ 40] := (aParisonActualProfile[ 40] - 3.20) * (aParisonActualProfile[ 40] - 3.20);
aParisonActualProfile[ 41] := aParisonWDS_SetProfile[ 41] * 0.965;
aParisonThicknessVariance[ 41] := (aParisonActualProfile[ 41] - 3.20) * (aParisonActualProfile[ 41] - 3.20);
aParisonActualProfile[ 42] := aParisonWDS_SetProfile[ 42] * 0.965;
aParisonThicknessVariance[ 42] := (aParisonActualProfile[ 42] - 3.20) * (aParisonActualProfile[ 42] - 3.20);
aParisonActualProfile[ 43] := aParisonWDS_SetProfile[ 43] * 0.965;
aParisonThicknessVariance[ 43] := (aParisonActualProfile[ 43] - 3.20) * (aParisonActualProfile[ 43] - 3.20);
aParisonActualProfile[ 44] := aParisonWDS_SetProfile[ 44] * 0.965;
aParisonThicknessVariance[ 44] := (aParisonActualProfile[ 44] - 3.20) * (aParisonActualProfile[ 44] - 3.20);
aParisonActualProfile[ 45] := aParisonWDS_SetProfile[ 45] * 0.965;
aParisonThicknessVariance[ 45] := (aParisonActualProfile[ 45] - 3.20) * (aParisonActualProfile[ 45] - 3.20);
aParisonActualProfile[ 46] := aParisonWDS_SetProfile[ 46] * 0.965;
aParisonThicknessVariance[ 46] := (aParisonActualProfile[ 46] - 3.20) * (aParisonActualProfile[ 46] - 3.20);
aParisonActualProfile[ 47] := aParisonWDS_SetProfile[ 47] * 0.965;
aParisonThicknessVariance[ 47] := (aParisonActualProfile[ 47] - 3.20) * (aParisonActualProfile[ 47] - 3.20);
aParisonActualProfile[ 48] := aParisonWDS_SetProfile[ 48] * 0.965;
aParisonThicknessVariance[ 48] := (aParisonActualProfile[ 48] - 3.20) * (aParisonActualProfile[ 48] - 3.20);
aParisonActualProfile[ 49] := aParisonWDS_SetProfile[ 49] * 0.965;
aParisonThicknessVariance[ 49] := (aParisonActualProfile[ 49] - 3.20) * (aParisonActualProfile[ 49] - 3.20);
aParisonActualProfile[ 50] := aParisonWDS_SetProfile[ 50] * 0.965;
aParisonThicknessVariance[ 50] := (aParisonActualProfile[ 50] - 3.20) * (aParisonActualProfile[ 50] - 3.20);
aParisonActualProfile[ 51] := aParisonWDS_SetProfile[ 51] * 0.965;
aParisonThicknessVariance[ 51] := (aParisonActualProfile[ 51] - 3.20) * (aParisonActualProfile[ 51] - 3.20);
aParisonActualProfile[ 52] := aParisonWDS_SetProfile[ 52] * 0.965;
aParisonThicknessVariance[ 52] := (aParisonActualProfile[ 52] - 3.20) * (aParisonActualProfile[ 52] - 3.20);
aParisonActualProfile[ 53] := aParisonWDS_SetProfile[ 53] * 0.965;
aParisonThicknessVariance[ 53] := (aParisonActualProfile[ 53] - 3.20) * (aParisonActualProfile[ 53] - 3.20);
aParisonActualProfile[ 54] := aParisonWDS_SetProfile[ 54] * 0.965;
aParisonThicknessVariance[ 54] := (aParisonActualProfile[ 54] - 3.20) * (aParisonActualProfile[ 54] - 3.20);
aParisonActualProfile[ 55] := aParisonWDS_SetProfile[ 55] * 0.965;
aParisonThicknessVariance[ 55] := (aParisonActualProfile[ 55] - 3.20) * (aParisonActualProfile[ 55] - 3.20);
aParisonActualProfile[ 56] := aParisonWDS_SetProfile[ 56] * 0.965;
aParisonThicknessVariance[ 56] := (aParisonActualProfile[ 56] - 3.20) * (aParisonActualProfile[ 56] - 3.20);
aParisonActualProfile[ 57] := aParisonWDS_SetProfile[ 57] * 0.965;
aParisonThicknessVariance[ 57] := (aParisonActualProfile[ 57] - 3.20) * (aParisonActualProfile[ 57] - 3.20);
aParisonActualProfile[ 58] := aParisonWDS_SetProfile[ 58] * 0.965;
aParisonThicknessVariance[ 58] := (aParisonActualProfile[ 58] - 3.20) * (aParisonActualProfile[ 58] - 3.20);
aParisonActualProfile[ 59] := aParisonWDS_SetProfile[ 59] * 0.965;
aParisonThicknessVariance[ 59] := (aParisonActualProfile[ 59] - 3.20) * (aParisonActualProfile[ 59] - 3.20);
aParisonActualProfile[ 60] := aParisonWDS_SetProfile[ 60] * 0.965;
aParisonThicknessVariance[ 60] := (aParisonActualProfile[ 60] - 3.20) * (aParisonActualProfile[ 60] - 3.20);
aParisonActualProfile[ 61] := aParisonWDS_SetProfile[ 61] * 0.965;
aParisonThicknessVariance[ 61] := (aParisonActualProfile[ 61] - 3.20) * (aParisonActualProfile[ 61] - 3.20);
aParisonActualProfile[ 62] := aParisonWDS_SetProfile[ 62] * 0.965;
aParisonThicknessVariance[ 62] := (aParisonActualProfile[ 62] - 3.20) * (aParisonActualProfile[ 62] - 3.20);
aParisonActualProfile[ 63] := aParisonWDS_SetProfile[ 63] * 0.965;
aParisonThicknessVariance[ 63] := (aParisonActualProfile[ 63] - 3.20) * (aParisonActualProfile[ 63] - 3.20);
aParisonActualProfile[ 64] := aParisonWDS_SetProfile[ 64] * 0.965;
aParisonThicknessVariance[ 64] := (aParisonActualProfile[ 64] - 3.20) * (aParisonActualProfile[ 64] - 3.20);
aParisonActualProfile[ 65] := aParisonWDS_SetProfile[ 65] * 0.965;
aParisonThicknessVariance[ 65] := (aParisonActualProfile[ 65] - 3.20) * (aParisonActualProfile[ 65] - 3.20);
aParisonActualProfile[ 66] := aParisonWDS_SetProfile[ 66] * 0.965;
aParisonThicknessVariance[ 66] := (aParisonActualProfile[ 66] - 3.20) * (aParisonActualProfile[ 66] - 3.20);
aParisonActualProfile[ 67] := aParisonWDS_SetProfile[ 67] * 0.965;
aParisonThicknessVariance[ 67] := (aParisonActualProfile[ 67] - 3.20) * (aParisonActualProfile[ 67] - 3.20);
aParisonActualProfile[ 68] := aParisonWDS_SetProfile[ 68] * 0.965;
aParisonThicknessVariance[ 68] := (aParisonActualProfile[ 68] - 3.20) * (aParisonActualProfile[ 68] - 3.20);
aParisonActualProfile[ 69] := aParisonWDS_SetProfile[ 69] * 0.965;
aParisonThicknessVariance[ 69] := (aParisonActualProfile[ 69] - 3.20) * (aParisonActualProfile[ 69] - 3.20);
aParisonActualProfile[ 70] := aParisonWDS_SetProfile[ 70] * 0.965;
aParisonThicknessVariance[ 70] := (aParisonActualProfile[ 70] - 3.20) * (aParisonActualProfile[ 70] - 3.20);
aParisonActualProfile[ 71] := aParisonWDS_SetProfile[ 71] * 0.965;
aParisonThicknessVariance[ 71] := (aParisonActualProfile[ 71] - 3.20) * (aParisonActualProfile[ 71] - 3.20);
aParisonActualProfile[ 72] := aParisonWDS_SetProfile[ 72] * 0.965;
aParisonThicknessVariance[ 72] := (aParisonActualProfile[ 72] - 3.20) * (aParisonActualProfile[ 72] - 3.20);
aParisonActualProfile[ 73] := aParisonWDS_SetProfile[ 73] * 0.965;
aParisonThicknessVariance[ 73] := (aParisonActualProfile[ 73] - 3.20) * (aParisonActualProfile[ 73] - 3.20);
aParisonActualProfile[ 74] := aParisonWDS_SetProfile[ 74] * 0.965;
aParisonThicknessVariance[ 74] := (aParisonActualProfile[ 74] - 3.20) * (aParisonActualProfile[ 74] - 3.20);
aParisonActualProfile[ 75] := aParisonWDS_SetProfile[ 75] * 0.965;
aParisonThicknessVariance[ 75] := (aParisonActualProfile[ 75] - 3.20) * (aParisonActualProfile[ 75] - 3.20);
aParisonActualProfile[ 76] := aParisonWDS_SetProfile[ 76] * 0.965;
aParisonThicknessVariance[ 76] := (aParisonActualProfile[ 76] - 3.20) * (aParisonActualProfile[ 76] - 3.20);
aParisonActualProfile[ 77] := aParisonWDS_SetProfile[ 77] * 0.965;
aParisonThicknessVariance[ 77] := (aParisonActualProfile[ 77] - 3.20) * (aParisonActualProfile[ 77] - 3.20);
aParisonActualProfile[ 78] := aParisonWDS_SetProfile[ 78] * 0.965;
aParisonThicknessVariance[ 78] := (aParisonActualProfile[ 78] - 3.20) * (aParisonActualProfile[ 78] - 3.20);
aParisonActualProfile[ 79] := aParisonWDS_SetProfile[ 79] * 0.965;
aParisonThicknessVariance[ 79] := (aParisonActualProfile[ 79] - 3.20) * (aParisonActualProfile[ 79] - 3.20);
aParisonActualProfile[ 80] := aParisonWDS_SetProfile[ 80] * 0.965;
aParisonThicknessVariance[ 80] := (aParisonActualProfile[ 80] - 3.20) * (aParisonActualProfile[ 80] - 3.20);
aParisonActualProfile[ 81] := aParisonWDS_SetProfile[ 81] * 0.965;
aParisonThicknessVariance[ 81] := (aParisonActualProfile[ 81] - 3.20) * (aParisonActualProfile[ 81] - 3.20);
aParisonActualProfile[ 82] := aParisonWDS_SetProfile[ 82] * 0.965;
aParisonThicknessVariance[ 82] := (aParisonActualProfile[ 82] - 3.20) * (aParisonActualProfile[ 82] - 3.20);
aParisonActualProfile[ 83] := aParisonWDS_SetProfile[ 83] * 0.965;
aParisonThicknessVariance[ 83] := (aParisonActualProfile[ 83] - 3.20) * (aParisonActualProfile[ 83] - 3.20);
aParisonActualProfile[ 84] := aParisonWDS_SetProfile[ 84] * 0.965;
aParisonThicknessVariance[ 84] := (aParisonActualProfile[ 84] - 3.20) * (aParisonActualProfile[ 84] - 3.20);
aParisonActualProfile[ 85] := aParisonWDS_SetProfile[ 85] * 0.965;
aParisonThicknessVariance[ 85] := (aParisonActualProfile[ 85] - 3.20) * (aParisonActualProfile[ 85] - 3.20);
aParisonActualProfile[ 86] := aParisonWDS_SetProfile[ 86] * 0.965;
aParisonThicknessVariance[ 86] := (aParisonActualProfile[ 86] - 3.20) * (aParisonActualProfile[ 86] - 3.20);
aParisonActualProfile[ 87] := aParisonWDS_SetProfile[ 87] * 0.965;
aParisonThicknessVariance[ 87] := (aParisonActualProfile[ 87] - 3.20) * (aParisonActualProfile[ 87] - 3.20);
aParisonActualProfile[ 88] := aParisonWDS_SetProfile[ 88] * 0.965;
aParisonThicknessVariance[ 88] := (aParisonActualProfile[ 88] - 3.20) * (aParisonActualProfile[ 88] - 3.20);
aParisonActualProfile[ 89] := aParisonWDS_SetProfile[ 89] * 0.965;
aParisonThicknessVariance[ 89] := (aParisonActualProfile[ 89] - 3.20) * (aParisonActualProfile[ 89] - 3.20);
aParisonActualProfile[ 90] := aParisonWDS_SetProfile[ 90] * 0.965;
aParisonThicknessVariance[ 90] := (aParisonActualProfile[ 90] - 3.20) * (aParisonActualProfile[ 90] - 3.20);
aParisonActualProfile[ 91] := aParisonWDS_SetProfile[ 91] * 0.965;
aParisonThicknessVariance[ 91] := (aParisonActualProfile[ 91] - 3.20) * (aParisonActualProfile[ 91] - 3.20);
aParisonActualProfile[ 92] := aParisonWDS_SetProfile[ 92] * 0.965;
aParisonThicknessVariance[ 92] := (aParisonActualProfile[ 92] - 3.20) * (aParisonActualProfile[ 92] - 3.20);
aParisonActualProfile[ 93] := aParisonWDS_SetProfile[ 93] * 0.965;
aParisonThicknessVariance[ 93] := (aParisonActualProfile[ 93] - 3.20) * (aParisonActualProfile[ 93] - 3.20);
aParisonActualProfile[ 94] := aParisonWDS_SetProfile[ 94] * 0.965;
aParisonThicknessVariance[ 94] := (aParisonActualProfile[ 94] - 3.20) * (aParisonActualProfile[ 94] - 3.20);
aParisonActualProfile[ 95] := aParisonWDS_SetProfile[ 95] * 0.965;
aParisonThicknessVariance[ 95] := (aParisonActualProfile[ 95] - 3.20) * (aParisonActualProfile[ 95] - 3.20);
aParisonActualProfile[ 96] := aParisonWDS_SetProfile[ 96] * 0.965;
aParisonThicknessVariance[ 96] := (aParisonActualProfile[ 96] - 3.20) * (aParisonActualProfile[ 96] - 3.20);
aParisonActualProfile[ 97] := aParisonWDS_SetProfile[ 97] * 0.965;
aParisonThicknessVariance[ 97] := (aParisonActualProfile[ 97] - 3.20) * (aParisonActualProfile[ 97] - 3.20);
aParisonActualProfile[ 98] := aParisonWDS_SetProfile[ 98] * 0.965;
aParisonThicknessVariance[ 98] := (aParisonActualProfile[ 98] - 3.20) * (aParisonActualProfile[ 98] - 3.20);
aParisonActualProfile[ 99] := aParisonWDS_SetProfile[ 99] * 0.965;
aParisonThicknessVariance[ 99] := (aParisonActualProfile[ 99] - 3.20) * (aParisonActualProfile[ 99] - 3.20);
aParisonActualProfile[100] := aParisonWDS_SetProfile[100] * 0.965;
aParisonThicknessVariance[100] := (aParisonActualProfile[100] - 3.20) * (aParisonActualProfile[100] - 3.20);
aParisonActualProfile[101] := aParisonWDS_SetProfile[101] * 0.965;
aParisonThicknessVariance[101] := (aParisonActualProfile[101] - 3.20) * (aParisonActualProfile[101] - 3.20);
aParisonActualProfile[102] := aParisonWDS_SetProfile[102] * 0.965;
aParisonThicknessVariance[102] := (aParisonActualProfile[102] - 3.20) * (aParisonActualProfile[102] - 3.20);
aParisonActualProfile[103] := aParisonWDS_SetProfile[103] * 0.965;
aParisonThicknessVariance[103] := (aParisonActualProfile[103] - 3.20) * (aParisonActualProfile[103] - 3.20);
aParisonActualProfile[104] := aParisonWDS_SetProfile[104] * 0.965;
aParisonThicknessVariance[104] := (aParisonActualProfile[104] - 3.20) * (aParisonActualProfile[104] - 3.20);
aParisonActualProfile[105] := aParisonWDS_SetProfile[105] * 0.965;
aParisonThicknessVariance[105] := (aParisonActualProfile[105] - 3.20) * (aParisonActualProfile[105] - 3.20);
aParisonActualProfile[106] := aParisonWDS_SetProfile[106] * 0.965;
aParisonThicknessVariance[106] := (aParisonActualProfile[106] - 3.20) * (aParisonActualProfile[106] - 3.20);
aParisonActualProfile[107] := aParisonWDS_SetProfile[107] * 0.965;
aParisonThicknessVariance[107] := (aParisonActualProfile[107] - 3.20) * (aParisonActualProfile[107] - 3.20);
aParisonActualProfile[108] := aParisonWDS_SetProfile[108] * 0.965;
aParisonThicknessVariance[108] := (aParisonActualProfile[108] - 3.20) * (aParisonActualProfile[108] - 3.20);
aParisonActualProfile[109] := aParisonWDS_SetProfile[109] * 0.965;
aParisonThicknessVariance[109] := (aParisonActualProfile[109] - 3.20) * (aParisonActualProfile[109] - 3.20);
aParisonActualProfile[110] := aParisonWDS_SetProfile[110] * 0.965;
aParisonThicknessVariance[110] := (aParisonActualProfile[110] - 3.20) * (aParisonActualProfile[110] - 3.20);
aParisonActualProfile[111] := aParisonWDS_SetProfile[111] * 0.965;
aParisonThicknessVariance[111] := (aParisonActualProfile[111] - 3.20) * (aParisonActualProfile[111] - 3.20);
aParisonActualProfile[112] := aParisonWDS_SetProfile[112] * 0.965;
aParisonThicknessVariance[112] := (aParisonActualProfile[112] - 3.20) * (aParisonActualProfile[112] - 3.20);
aParisonActualProfile[113] := aParisonWDS_SetProfile[113] * 0.965;
aParisonThicknessVariance[113] := (aParisonActualProfile[113] - 3.20) * (aParisonActualProfile[113] - 3.20);
aParisonActualProfile[114] := aParisonWDS_SetProfile[114] * 0.965;
aParisonThicknessVariance[114] := (aParisonActualProfile[114] - 3.20) * (aParisonActualProfile[114] - 3.20);
aParisonActualProfile[115] := aParisonWDS_SetProfile[115] * 0.965;
aParisonThicknessVariance[115] := (aParisonActualProfile[115] - 3.20) * (aParisonActualProfile[115] - 3.20);
aParisonActualProfile[116] := aParisonWDS_SetProfile[116] * 0.965;
aParisonThicknessVariance[116] := (aParisonActualProfile[116] - 3.20) * (aParisonActualProfile[116] - 3.20);
aParisonActualProfile[117] := aParisonWDS_SetProfile[117] * 0.965;
aParisonThicknessVariance[117] := (aParisonActualProfile[117] - 3.20) * (aParisonActualProfile[117] - 3.20);
aParisonActualProfile[118] := aParisonWDS_SetProfile[118] * 0.965;
aParisonThicknessVariance[118] := (aParisonActualProfile[118] - 3.20) * (aParisonActualProfile[118] - 3.20);
aParisonActualProfile[119] := aParisonWDS_SetProfile[119] * 0.965;
aParisonThicknessVariance[119] := (aParisonActualProfile[119] - 3.20) * (aParisonActualProfile[119] - 3.20);
aParisonActualProfile[120] := aParisonWDS_SetProfile[120] * 0.965;
aParisonThicknessVariance[120] := (aParisonActualProfile[120] - 3.20) * (aParisonActualProfile[120] - 3.20);
aParisonActualProfile[121] := aParisonWDS_SetProfile[121] * 0.965;
aParisonThicknessVariance[121] := (aParisonActualProfile[121] - 3.20) * (aParisonActualProfile[121] - 3.20);
aParisonActualProfile[122] := aParisonWDS_SetProfile[122] * 0.965;
aParisonThicknessVariance[122] := (aParisonActualProfile[122] - 3.20) * (aParisonActualProfile[122] - 3.20);
aParisonActualProfile[123] := aParisonWDS_SetProfile[123] * 0.965;
aParisonThicknessVariance[123] := (aParisonActualProfile[123] - 3.20) * (aParisonActualProfile[123] - 3.20);
aParisonActualProfile[124] := aParisonWDS_SetProfile[124] * 0.965;
aParisonThicknessVariance[124] := (aParisonActualProfile[124] - 3.20) * (aParisonActualProfile[124] - 3.20);
aParisonActualProfile[125] := aParisonWDS_SetProfile[125] * 0.965;
aParisonThicknessVariance[125] := (aParisonActualProfile[125] - 3.20) * (aParisonActualProfile[125] - 3.20);
aParisonActualProfile[126] := aParisonWDS_SetProfile[126] * 0.965;
aParisonThicknessVariance[126] := (aParisonActualProfile[126] - 3.20) * (aParisonActualProfile[126] - 3.20);
aParisonActualProfile[127] := aParisonWDS_SetProfile[127] * 0.965;
aParisonThicknessVariance[127] := (aParisonActualProfile[127] - 3.20) * (aParisonActualProfile[127] - 3.20);
aParisonActualProfile[128] := aParisonWDS_SetProfile[128] * 0.965;
aParisonThicknessVariance[128] := (aParisonActualProfile[128] - 3.20) * (aParisonActualProfile[128] - 3.20);

END_FUNCTION_BLOCK

END_FUNCTION_BLOCK
