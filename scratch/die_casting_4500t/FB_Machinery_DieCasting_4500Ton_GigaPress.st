FUNCTION_BLOCK FB_Machinery_DieCasting_4500Ton_GigaPress
(*
====================================================================================================
  PROJECT         : LUMINA HEAVY MACHINERY & COMMERCIAL DIE CASTING CYBER-PHYSICAL SUITE
  ASSET           : 4,500-TON (45,000 kN) COLD-CHAMBER HIGH-PRESSURE ALUMINUM GIGA-PRESS CELL
  FUNCTION BLOCK  : FB_Machinery_DieCasting_4500Ton_GigaPress
  STANDARD        : IEC 61131-3 Structured Text (ST) | ISO 13849-1 Cat 4 PL e | ANSI/ISA-18.2 | PackML
  CONTROL CYCLE   : Deterministic Hard Real-Time 1.0 ms (1,000 Hz) High-Speed Injection & Observer Loop
  DESCRIPTION     : Closed-loop servo-hydraulic injection plunger (>40G / 450 m/s2 acceleration,
                    3-stage shot phase: Slow Pour, Fast Shot 10.0 m/s, 1,200 bar Intensification),
                    45,000 kN 4-tie-bar tonnage 2oo3 TMR observer, active mold vacuum < 30 mbar,
                    24-zone oil/water thermal regulation manifolds, Cat 4 PL e safety gates &
                    drop-away mechanical safety ratchet pawls, 8x8 discrete state-space observer,
                    unrolled N=8 receding-horizon MPC, 17-state PackML + 18-stage cycle FSM,
                    ISA-18.2 alarm matrix, and rolling 50-shot SPC Cpk analytics.
====================================================================================================
*)

VAR_INPUT
    (* --- Master Clock, Mode & Operator / PackML Commands --- *)
    bEnableCell                  : BOOL;     (* Master PLC cell enable permissive [bool] *)
    rCycleTime_s                 : REAL := 0.001; (* Deterministic scan cycle period [s] (1.0 ms) *)
    rCycleTime_ms                : REAL := 1.0;   (* Deterministic scan cycle period [ms] *)
    bCmdStart                    : BOOL;     (* PackML Start command pulse [bool] *)
    bCmdStop                     : BOOL;     (* PackML Stop command [bool] *)
    bCmdHold                     : BOOL;     (* PackML Hold command [bool] *)
    bCmdUnhold                   : BOOL;     (* PackML Unhold command [bool] *)
    bCmdSuspend                  : BOOL;     (* PackML Suspend command (e.g., furnace hold) [bool] *)
    bCmdUnsuspend                : BOOL;     (* PackML Unsuspend command [bool] *)
    bCmdAbort                    : BOOL;     (* PackML Abort command [bool] *)
    bCmdClear                    : BOOL;     (* PackML Clear fault command [bool] *)
    bCmdReset                    : BOOL;     (* PackML Reset to Idle command [bool] *)
    bDryCycleMode                : BOOL;     (* Dry-cycle commissioning mode without melt pour [bool] *)
    bManualJigMode               : BOOL;     (* Die setup / manual low-speed inching mode [bool] *)
    bAlarmAckGlobal              : BOOL;     (* HMI global ISA-18.2 alarm acknowledgement [bool] *)
    bAlarmShelveCmd              : BOOL;     (* Maintenance alarm shelving request [bool] *)

    (* --- Triad 1: Total Clamping Force & Individual Tie-Bar Strain Gauges (2oo3 TMR) --- *)
    rClampForce_ChA_kN           : REAL;     (* Total die clamping force sensor channel A [kN] *)
    rClampForce_ChB_kN           : REAL;     (* Total die clamping force sensor channel B [kN] *)
    rClampForce_ChC_kN           : REAL;     (* Total die clamping force sensor channel C [kN] *)
    bClampForce_ChA_Fault        : BOOL;     (* Clamping force sensor A hardware wire-break/fault [bool] *)
    bClampForce_ChB_Fault        : BOOL;     (* Clamping force sensor B hardware wire-break/fault [bool] *)
    bClampForce_ChC_Fault        : BOOL;     (* Clamping force sensor C hardware wire-break/fault [bool] *)
    rTieBar1_TopOp_kN            : REAL;     (* Tie-bar 1 (top operator side) tensile load [kN] *)
    rTieBar2_TopNonOp_kN         : REAL;     (* Tie-bar 2 (top helper side) tensile load [kN] *)
    rTieBar3_BotOp_kN            : REAL;     (* Tie-bar 3 (bottom operator side) tensile load [kN] *)
    rTieBar4_BotNonOp_kN         : REAL;     (* Tie-bar 4 (bottom helper side) tensile load [kN] *)

    (* --- Triad 2: Servo Injection Plunger Position & Velocity Feedback (2oo3 TMR) --- *)
    rPlungerPos_ChA_mm           : REAL;     (* Shot plunger absolute magnetostrictive position A [mm] *)
    rPlungerPos_ChB_mm           : REAL;     (* Shot plunger absolute optical scale position B [mm] *)
    rPlungerPos_ChC_mm           : REAL;     (* Shot plunger redundant LVDT/encoder position C [mm] *)
    bPlungerPos_ChA_Fault        : BOOL;     (* Plunger position sensor A hardware fault [bool] *)
    bPlungerPos_ChB_Fault        : BOOL;     (* Plunger position sensor B hardware fault [bool] *)
    bPlungerPos_ChC_Fault        : BOOL;     (* Plunger position sensor C hardware fault [bool] *)
    rPlungerVel_Direct_mps       : REAL;     (* High-bandwidth differentiated plunger velocity [m/s] *)
    rPlungerAccel_Sensor_mps2    : REAL;     (* Servo plunger axial piezo accelerometer [m/s2] *)

    (* --- Triad 3: Shot Cylinder & Hydraulic Intensification Pressure (2oo3 TMR) --- *)
    rShotPress_ChA_bar           : REAL;     (* Shot cylinder head/intensifier pressure sensor A [bar] *)
    rShotPress_ChB_bar           : REAL;     (* Shot cylinder head/intensifier pressure sensor B [bar] *)
    rShotPress_ChC_bar           : REAL;     (* Shot cylinder head/intensifier pressure sensor C [bar] *)
    bShotPress_ChA_Fault         : BOOL;     (* Shot pressure transducer A hardware fault [bool] *)
    bShotPress_ChB_Fault         : BOOL;     (* Shot pressure transducer B hardware fault [bool] *)
    bShotPress_ChC_Fault         : BOOL;     (* Shot pressure transducer C hardware fault [bool] *)
    rShotRodBackPress_bar        : REAL;     (* Shot cylinder rod-side counterpressure [bar] *)
    rIntensifierPilotPress_bar   : REAL;     (* Intensifier piston pilot pressure [bar] *)

    (* --- Triad 4: Active Mold Cavity Vacuum Evacuation Pressure (2oo3 TMR) --- *)
    rMoldVacuum_ChA_mbar         : REAL;     (* Die cavity Baratron vacuum gauge channel A [mbar] *)
    rMoldVacuum_ChB_mbar         : REAL;     (* Die cavity Pirani/piezo vacuum gauge channel B [mbar] *)
    rMoldVacuum_ChC_mbar         : REAL;     (* Die cavity runner-block vacuum gauge channel C [mbar] *)
    bMoldVacuum_ChA_Fault        : BOOL;     (* Vacuum transducer A hardware fault [bool] *)
    bMoldVacuum_ChB_Fault        : BOOL;     (* Vacuum transducer B hardware fault [bool] *)
    bMoldVacuum_ChC_Fault        : BOOL;     (* Vacuum transducer C hardware fault [bool] *)
    rVacTankPress_mbar           : REAL;     (* Surge vacuum buffer reservoir pressure [mbar] *)
    bVacChillVentClosed          : BOOL;     (* Mechanical chill-vent shutoff pin proximity confirm [bool] *)

    (* --- Triad 5: Nitrogen Piston Accumulator Charge Pressure (2oo3 TMR) --- *)
    rAccumPress_ChA_bar          : REAL;     (* Fast-shot N2 accumulator hydraulic pressure A [bar] *)
    rAccumPress_ChB_bar          : REAL;     (* Fast-shot N2 accumulator hydraulic pressure B [bar] *)
    rAccumPress_ChC_bar          : REAL;     (* Fast-shot N2 accumulator hydraulic pressure C [bar] *)
    bAccumPress_ChA_Fault        : BOOL;     (* Accumulator pressure sensor A fault [bool] *)
    bAccumPress_ChB_Fault        : BOOL;     (* Accumulator pressure sensor B fault [bool] *)
    bAccumPress_ChC_Fault        : BOOL;     (* Accumulator pressure sensor C fault [bool] *)
    rAccumGasTemp_degC           : REAL;     (* Nitrogen accumulator bladder/piston gas temperature [deg C] *)

    (* --- Triad 6: Molten Aluminum Ladle / Shot Sleeve Melt Temperature (2oo3 TMR) --- *)
    rMeltTemp_ChA_degC           : REAL;     (* Molten aluminum dosing thermocouple channel A [deg C] *)
    rMeltTemp_ChB_degC           : REAL;     (* Molten aluminum IR pyrometer channel B [deg C] *)
    rMeltTemp_ChC_degC           : REAL;     (* Shot sleeve thermal well thermocouple channel C [deg C] *)
    bMeltTemp_ChA_Fault          : BOOL;     (* Melt temperature sensor A fault [bool] *)
    bMeltTemp_ChB_Fault          : BOOL;     (* Melt temperature sensor B fault [bool] *)
    bMeltTemp_ChC_Fault          : BOOL;     (* Melt temperature sensor C fault [bool] *)

    (* --- Hydraulic Power Unit (HPU), Platen, Core Pull & Ejector Feedbacks --- *)
    rMovingPlatenPos_mm          : REAL;     (* Moving platen toggle linear encoder position [mm] *)
    rMovingPlatenVel_mps         : REAL;     (* Moving platen velocity [m/s] *)
    rHydOilTemp_degC             : REAL;     (* Main HPU hydraulic reservoir oil temperature [deg C] *)
    rHydMainLinePress_bar        : REAL;     (* HPU main manifold pressure [bar] *)
    rEjectorPos_mm               : REAL;     (* Hydraulic ejector plate position [mm] *)
    bEjectorHomeSwitch           : BOOL;     (* Ejector fully retracted limit switch [bool] *)
    bCorePullsInLocked           : BOOL;     (* All hydraulic side cores inserted & locked [bool] *)
    bCorePullsOutHome            : BOOL;     (* All hydraulic side cores retracted home [bool] *)
    bLadlePourComplete           : BOOL;     (* Automated dosing ladle pour-complete handshake [bool] *)
    rDosedShotWeight_kg          : REAL;     (* Dosed aluminum alloy shot weight from ladle cell [kg] *)
    bRobotExtractClear           : BOOL;     (* 6-axis part extraction robot clear of die area [bool] *)
    bDieSprayComplete            : BOOL;     (* Reciprocating die lube spray & air blow-off complete [bool] *)
    bPartPresentSensorOK         : BOOL;     (* Infrared/optical casting integrity check complete [bool] *)

    (* --- Process Recipe Setpoints (HMI / MES Parameterization) --- *)
    rSpClampForce_kN             : REAL := 44000.0; (* Target clamping tonnage setpoint [kN] *)
    rSpSlowShotVel_mps           : REAL := 0.35;    (* Stage 1 slow pour plunger velocity [m/s] *)
    rSpFastShotVel_mps           : REAL := 9.50;    (* Stage 2 fast shot plunger velocity [m/s] *)
    rSpFastShotAccel_mps2        : REAL := 420.0;   (* Target plunger acceleration (>40G) [m/s2] *)
    rSpFastShotStartPos_mm       : REAL := 540.0;   (* Plunger position to trigger Stage 2 fast shot [mm] *)
    rSpVPTransferPos_mm          : REAL := 1060.0;  (* Plunger position for V/P intensifier transfer [mm] *)
    rSpIntensPress_bar           : REAL := 1150.0;  (* Stage 3 hydraulic intensification pressure [bar] *)
    rSpCavityVacuum_mbar         : REAL := 22.0;    (* Target cavity evacuation threshold [mbar] *)
    rSpSolidifyHold_ms           : REAL := 12500.0; (* Solidification intensification hold dwell [ms] *)
    rSpBiscuitTarget_mm          : REAL := 38.0;    (* Nominal solidified biscuit thickness [mm] *)
    rSpMeltTemp_degC             : REAL := 675.0;   (* Target aluminum A380/Silafont melt temp [deg C] *)
    rSpDieOpenStroke_mm          : REAL := 1650.0;  (* Target moving platen daylight opening stroke [mm] *)

    (* --- 24-Zone Die Thermal Regulation Manifolds (12 Hot Oil Zones + 12 Pressurized Water Zones) --- *)
    arrZoneTempSupply_degC       : ARRAY[1..24] OF REAL; (* Manifold zone supply temperatures [deg C] *)
    arrZoneTempReturn_degC       : ARRAY[1..24] OF REAL; (* Manifold zone die-return temperatures [deg C] *)
    arrZoneFlowRate_Lpm          : ARRAY[1..24] OF REAL; (* Manifold zone turbine/vortex flow rates [L/min] *)
    arrZoneTempSp_degC           : ARRAY[1..24] OF REAL; (* Manifold zone thermal setpoints [deg C] *)
    arrZoneEnable                : ARRAY[1..24] OF BOOL; (* Per-zone thermal control loop enable [bool] *)

    (* --- ISO 13849-1 Category 4 PL e Safety Instrumented Inputs (Dual-Channel OSSD & Mechanical Pawls) --- *)
    bEStop_Ch1_NC                : BOOL;     (* Emergency Stop chain channel 1 (TRUE=Healthy) [bool] *)
    bEStop_Ch2_NC                : BOOL;     (* Emergency Stop chain channel 2 (TRUE=Healthy) [bool] *)
    bOpGateClosed_Ch1            : BOOL;     (* Operator side safety gate closed & RFID locked Ch1 [bool] *)
    bOpGateClosed_Ch2            : BOOL;     (* Operator side safety gate closed & RFID locked Ch2 [bool] *)
    bHelperGateClosed_Ch1        : BOOL;     (* Helper side safety gate closed & RFID locked Ch1 [bool] *)
    bHelperGateClosed_Ch2        : BOOL;     (* Helper side safety gate closed & RFID locked Ch2 [bool] *)
    bLightCurtain_Ch1_OSSD       : BOOL;     (* Operator loading light curtain OSSD1 (TRUE=Clear) [bool] *)
    bLightCurtain_Ch2_OSSD       : BOOL;     (* Operator loading light curtain OSSD2 (TRUE=Clear) [bool] *)
    bRatchetPawl_Engaged_Ch1     : BOOL;     (* Drop-away mechanical safety ratchet pawl engaged Ch1 [bool] *)
    bRatchetPawl_Engaged_Ch2     : BOOL;     (* Drop-away mechanical safety ratchet pawl engaged Ch2 [bool] *)
    bRatchetPawl_Retract_Ch1     : BOOL;     (* Drop-away mechanical safety ratchet pawl retracted Ch1 [bool] *)
    bRatchetPawl_Retract_Ch2     : BOOL;     (* Drop-away mechanical safety ratchet pawl retracted Ch2 [bool] *)
    bEDM_MainPumpContactor_FB    : BOOL;     (* External Device Monitoring HPU main contactor NC [bool] *)
    bEDM_ServoDumpValve_FB       : BOOL;     (* External Device Monitoring accumulator dump valve NC [bool] *)
    bSafetyResetPulse            : BOOL;     (* Cat 4 rising-edge manual safety reset pushbutton [bool] *)
END_VAR

VAR_OUTPUT
    (* --- Primary Servo-Hydraulic & Actuation Commands --- *)
    rCmdShotServoValve_pct       : REAL;     (* High-response 2-stage servo injection valve cmd [%] (-100..+100) *)
    rCmdIntensifierValve_pct     : REAL;     (* Proportional hydraulic intensifier pressure cmd [%] (0..100) *)
    rCmdClampPumpFlow_pct        : REAL;     (* Servo-driven variable pump clamp flow cmd [%] (0..100) *)
    rCmdClampPressRelief_bar     : REAL;     (* Proportional clamp lock-up relief setpoint [bar] *)
    rCmdVacPropValve_pct         : REAL;     (* Active mold vacuum evacuation proportional valve [%] (0..100) *)
    bCmdVacIsoValveOpen          : BOOL;     (* High-speed vacuum manifold isolation poppet open [bool] *)
    bCmdVacPumpRun               : BOOL;     (* Roots + dry screw vacuum booster pump run cmd [bool] *)
    bCmdShotAccumIsoOpen         : BOOL;     (* Main N2 fast-shot accumulator isolation valve open [bool] *)
    bCmdDieCloseSolenoid         : BOOL;     (* Platen closing directional solenoid [bool] *)
    bCmdDieOpenSolenoid          : BOOL;     (* Platen opening directional solenoid [bool] *)
    bCmdEjectorAdvance           : BOOL;     (* Hydraulic ejector advance command [bool] *)
    bCmdEjectorRetract           : BOOL;     (* Hydraulic ejector retract command [bool] *)
    bCmdCorePullsIn              : BOOL;     (* Hydraulic side cores insert command [bool] *)
    bCmdCorePullsOut             : BOOL;     (* Hydraulic side cores retract command [bool] *)
    bCmdLadleStartPour           : BOOL;     (* Handshake trigger to aluminum dosing ladle [bool] *)
    bCmdDieSprayStart            : BOOL;     (* Handshake trigger to die lube spray robot/reciprocator [bool] *)
    bCmdRobotExtractPart         : BOOL;     (* Handshake trigger to 6-axis part extractor robot [bool] *)
    bCmdScrapPartDiverter        : BOOL;     (* SPC / process anomaly scrap chute diverter flag [bool] *)

    (* --- 24-Zone Die Thermal Regulation Output Commands --- *)
    arrCmdZoneControl_pct        : ARRAY[1..24] OF REAL; (* Zone heating/cooling valve/SSR cmd [%] (-100..+100) *)
    arrZoneThermalPower_kW       : ARRAY[1..24] OF REAL; (* Computed heat extraction/input per zone [kW] *)
    rTotalDieThermalLoad_kW      : REAL;     (* Summed 24-zone die thermal load [kW] *)

    (* --- Safety Instrumented Outputs (ISO 13849-1 Cat 4 PL e) --- *)
    bOutSafety_STO_Enable        : BOOL;     (* Safe Torque Off enable to injection servo drives [bool] *)
    bOutSafety_SS1_ClampBrake    : BOOL;     (* Safe Stop 1 / hydraulic platen lock brake release [bool] *)
    bOutSafety_RatchetPawlRetract: BOOL;     (* Drop-away mechanical safety ratchet pawl retract [bool] *)
    bOutSafety_GateGuardUnlock   : BOOL;     (* Solenoid guard unlock permitted at zero energy [bool] *)
    bOutSafety_AccumSafeDump     : BOOL;     (* Fail-safe accumulator depressurization dump valve [bool] *)
    bSafetySystemHealthy         : BOOL;     (* Master Cat 4 PL e safety chain verified healthy [bool] *)

    (* --- Voted Telemetry, State Estimates, FSM & SPC Analytics --- *)
    rVotedClampForce_kN          : REAL;     (* 2oo3 TMR voted clamping tonnage [kN] *)
    rVotedPlungerPos_mm          : REAL;     (* 2oo3 TMR voted injection plunger position [mm] *)
    rVotedShotPress_bar          : REAL;     (* 2oo3 TMR voted shot/intensifier pressure [bar] *)
    rVotedMoldVacuum_mbar        : REAL;     (* 2oo3 TMR voted cavity vacuum level [mbar] *)
    rVotedAccumPress_bar         : REAL;     (* 2oo3 TMR voted N2 accumulator pressure [bar] *)
    rVotedMeltTemp_degC          : REAL;     (* 2oo3 TMR voted aluminum melt temperature [deg C] *)
    rTieBarEccentricity_pct      : REAL;     (* Computed 4-corner tie-bar load asymmetry [%] *)
    rPeakShotAccel_G             : REAL;     (* Peak measured shot plunger acceleration [G] *)
    rMeasuredBiscuit_mm          : REAL;     (* Final solidified biscuit thickness [mm] *)
    iPackML_State                : INT;      (* Current 17-state ISA-TR88 PackML state ID [-] *)
    iDieCastSubState             : INT;      (* Current 18-stage Giga-Press cycle sub-state ID [-] *)
    udiShotCycleCounter          : UDINT;    (* Total lifetime/shift shot counter [shots] *)
    rLastCycleTime_s             : REAL;     (* Measured shot-to-shot cycle time [s] *)
    rSPC_Cpk_Biscuit             : REAL;     (* Rolling 50-shot Cpk for biscuit thickness [-] *)
    rSPC_Cpk_IntensPress         : REAL;     (* Rolling 50-shot Cpk for peak intensifier pressure [-] *)
    rSPC_Cpk_FastShotVel         : REAL;     (* Rolling 50-shot Cpk for fast shot velocity [-] *)
    rMPC_OptCost_J               : REAL;     (* Current MPC receding-horizon quadratic cost J [-] *)

    (* --- 32-Bit Bit-Packed Fieldbus Telemetry & ISA-18.2 Alarm Registers --- *)
    udiStatusWord1               : UDINT;    (* Bit-packed cell, PackML & safety status word 1 [bits] *)
    udiStatusWord2               : UDINT;    (* Bit-packed TMR voting & observer status word 2 [bits] *)
    udiStatusWord3               : UDINT;    (* Bit-packed cycle phase & SPC status word 3 [bits] *)
    udiAlarmWord_ISA_HH          : UDINT;    (* Bit-packed ISA-18.2 High-High critical alarms [bits] *)
    udiAlarmWord_ISA_H           : UDINT;    (* Bit-packed ISA-18.2 High warning alarms [bits] *)
    udiAlarmWord_ISA_L           : UDINT;    (* Bit-packed ISA-18.2 Low warning alarms [bits] *)
    udiAlarmWord_ISA_LL          : UDINT;    (* Bit-packed ISA-18.2 Low-Low critical alarms [bits] *)
    udiThermalZoneAlarmWord      : UDINT;    (* Bit-packed 24-zone thermal fault register [bits] *)
    bAnyCriticalTrip             : BOOL;     (* OR-summary of active HH / LL / SIF emergency trips [bool] *)
END_VAR

VAR
    (* --- Initialization Flag & Loop Iterators --- *)
    bMatricesInitialized         : BOOL := FALSE; (* One-shot state-space/MPC matrix init flag [bool] *)
    iIdx                         : INT;      (* Primary loop index [-] *)
    jIdx                         : INT;      (* Secondary loop index [-] *)
    kHoriz                       : INT;      (* MPC horizon step index 0..7 [-] *)
    iPgdIter                     : INT;      (* MPC Projected Gradient Descent iteration index [-] *)

    (* --- 8x8 Discrete Cyber-Physical State-Space Model (Ts = 0.001 s) --- *)
    (* States x[1..8]:
       x[1]: Plunger Position Error [mm]
       x[2]: Plunger Velocity [m/s]
       x[3]: Shot Chamber / Intensifier Pressure [bar]
       x[4]: Rod Counter-Pressure [bar]
       x[5]: Accumulator Effective Head Pressure [bar]
       x[6]: Clamping Tie-Bar Elastic Deflection Force Error [kN]
       x[7]: Cavity Residual Vacuum Pressure [mbar]
       x[8]: Die Surface Bulk Thermal Deviation [deg C] *)
    (* Inputs u[1..6]:
       u[1]: Servo Injection Valve Opening [%]
       u[2]: Intensifier Proportional Valve Command [%]
       u[3]: Clamp Servo Pump Flow Command [%]
       u[4]: Vacuum Proportional Throttle Valve [%]
       u[5]: Aggregate Hot-Oil Thermal Manifold Flux [kW]
       u[6]: Aggregate Water Spot-Cooling Manifold Flux [kW] *)
    (* Measurements y[1..6]:
       y[1]: Voted Plunger Position [mm]
       y[2]: Differentiated Plunger Velocity [m/s]
       y[3]: Voted Shot/Intensifier Pressure [bar]
       y[4]: Voted Clamping Tonnage [kN]
       y[5]: Voted Mold Cavity Vacuum [mbar]
       y[6]: Weighted Die Surface Bulk Temperature [deg C] *)
    A_mat                        : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A [-] *)
    B_mat                        : ARRAY[1..8, 1..6] OF REAL; (* Discrete input coupling matrix B [-] *)
    C_mat                        : ARRAY[1..6, 1..8] OF REAL; (* Discrete output observation matrix C [-] *)
    D_mat                        : ARRAY[1..6, 1..6] OF REAL; (* Discrete feedthrough matrix D [-] *)
    L_obs                        : ARRAY[1..8, 1..6] OF REAL; (* Steady-state Kalman observer gain L [-] *)
    x_hat                        : ARRAY[1..8] OF REAL; (* Estimated state vector x_hat[k] *)
    x_next                       : ARRAY[1..8] OF REAL; (* Propagated state vector x_hat[k+1] *)
    x_ref                        : ARRAY[1..8] OF REAL; (* Dynamic stage-scheduled state reference vector *)
    u_curr                       : ARRAY[1..6] OF REAL; (* Active control vector u[k] *)
    u_prev                       : ARRAY[1..6] OF REAL; (* Previous scan control vector u[k-1] *)
    y_meas                       : ARRAY[1..6] OF REAL; (* Conditioned physical measurement vector y[k] *)
    y_hat                        : ARRAY[1..6] OF REAL; (* Predicted observer output vector y_hat[k] *)
    y_innov                      : ARRAY[1..6] OF REAL; (* Observer innovation residual e[k] = y - y_hat *)
    rInnovNorm                   : REAL;     (* Euclidean L2 norm of observer innovation residual [-] *)

    (* --- Receding-Horizon Model Predictive Control (N = 8 Horizon, PGD Optimizer) --- *)
    Q_mpc                        : ARRAY[1..8] OF REAL; (* Diagonal state tracking penalty weights Q [-] *)
    R_mpc                        : ARRAY[1..6] OF REAL; (* Diagonal input magnitude penalty weights R [-] *)
    Rd_mpc                       : ARRAY[1..6] OF REAL; (* Diagonal input slew-rate penalty weights Rd [-] *)
    P_mpc                        : ARRAY[1..8] OF REAL; (* Terminal Riccati state penalty weights P [-] *)
    S_slack_mpc                  : REAL := 125.0;       (* Soft pressure/thermal constraint slack penalty [-] *)
    U_seq                        : ARRAY[0..7, 1..6] OF REAL; (* Control trajectory over N=8 horizon *)
    X_pred                       : ARRAY[0..8, 1..8] OF REAL; (* Predicted state trajectory over N=8 *)
    Lambda_adj                   : ARRAY[0..8, 1..8] OF REAL; (* Adjoint co-state trajectory for gradient *)
    Grad_U                       : ARRAY[0..7, 1..6] OF REAL; (* Analytical cost gradient dJ/dU *)
    U_min_box                    : ARRAY[1..6] OF REAL; (* Control input lower box limits *)
    U_max_box                    : ARRAY[1..6] OF REAL; (* Control input upper box limits *)
    dU_slew_max                  : ARRAY[1..6] OF REAL; (* Maximum per-step slew rate limits *)
    rPgdStepSize                 : REAL := 0.015;       (* Projected Gradient Descent learning rate alpha [-] *)
    rStageCostAccum              : REAL;     (* Accumulated quadratic stage cost over N=8 [-] *)
    rTerminalCost                : REAL;     (* Terminal quadratic cost at k=N [-] *)
    rSoftConstraintPenalty       : REAL;     (* Soft barrier penalty for tie-bar/intensifier overshoot [-] *)

    (* --- 2oo3 Triple Modular Redundancy (TMR) Voting Variables (6 Triads) --- *)
    (* Triad Modes: 0=2oo3 Healthy, 1=1oo2 Degraded, 2=1oo1 Critical, 3=Observer Prediction Fallback *)
    arrTMR_Mode                  : ARRAY[1..6] OF INT;  (* Active voting degradation state per triad [-] *)
    arrTMR_VotedVal              : ARRAY[1..6] OF REAL; (* Conditioned bumpless voted output *)
    arrTMR_PrevVal               : ARRAY[1..6] OF REAL; (* Previous scan voted output for bumpless slew *)
    arrTMR_DiscTimer_AB_ms       : ARRAY[1..6] OF REAL; (* Discrepancy timer ChA vs ChB [ms] *)
    arrTMR_DiscTimer_BC_ms       : ARRAY[1..6] OF REAL; (* Discrepancy timer ChB vs ChC [ms] *)
    arrTMR_DiscTimer_AC_ms       : ARRAY[1..6] OF REAL; (* Discrepancy timer ChA vs ChC [ms] *)
    arrTMR_ChA_LatchedFault      : ARRAY[1..6] OF BOOL; (* Latched sensor A health isolation *)
    arrTMR_ChB_LatchedFault      : ARRAY[1..6] OF BOOL; (* Latched sensor B health isolation *)
    arrTMR_ChC_LatchedFault      : ARRAY[1..6] OF BOOL; (* Latched sensor C health isolation *)
    arrTMR_DiscLimit             : ARRAY[1..6] OF REAL; (* Triad discrepancy tolerance threshold [EU] *)
    rTMR_Persistence_ms          : REAL := 25.0; (* TMR discrepancy persistence filter time [ms] *)
    rTieBarMean_kN               : REAL;     (* Mean single tie-bar tensile load [kN] *)
    rTieBarMaxDev_kN             : REAL;     (* Maximum single tie-bar deviation from mean [kN] *)
    rTieBarDiagDiff13_kN         : REAL;     (* Diagonal 1-3 vs 2-4 platen twist load [kN] *)
    rTieBarTopBotMoment_kNm      : REAL;     (* Vertical platen bending moment estimate [kNm] *)

    (* --- 3-Stage Servo Injection & Profile Generators --- *)
    rSlowShotTargetVel_mps       : REAL;     (* Active S-curve slow shot target velocity [m/s] *)
    rFastShotTargetVel_mps       : REAL;     (* Active >40G ramp fast shot target velocity [m/s] *)
    rPrevPlungerPos_mm           : REAL;     (* Previous scan plunger position for dx/dt [mm] *)
    rPrevPlungerVel_mps          : REAL;     (* Previous scan plunger velocity for dv/dt [m/s] *)
    rCalcPlungerVel_mps          : REAL;     (* Filtered plunger velocity estimate [m/s] *)
    rCalcPlungerAccel_mps2       : REAL;     (* Filtered plunger acceleration estimate [m/s2] *)
    rPeakShotVelThisCycle_mps    : REAL;     (* Peak fast-shot velocity captured in current shot [m/s] *)
    rPeakIntensThisCycle_bar     : REAL;     (* Peak intensification pressure captured in shot [bar] *)
    rMinVacuumThisCycle_mbar     : REAL;     (* Minimum cavity vacuum achieved prior to gate fill [mbar] *)
    rFastShotFillTime_ms         : REAL;     (* Measured Stage 2 cavity fill duration [ms] *)
    rIntensRiseTime_ms           : REAL;     (* Measured Stage 3 pressure rise time (10%..90%) [ms] *)
    bIntensRiseCaptured          : BOOL;     (* Intensifier rise-time timer latch [bool] *)

    (* --- 24-Zone Die Thermal Regulation Internal PID & Energy Variables --- *)
    arrZoneKp                    : ARRAY[1..24] OF REAL; (* Proportional gain per thermal zone [%/deg C] *)
    arrZoneKi                    : ARRAY[1..24] OF REAL; (* Integral gain per thermal zone [%/deg C*s] *)
    arrZoneKd                    : ARRAY[1..24] OF REAL; (* Derivative gain per thermal zone [%*s/deg C] *)
    arrZoneInteg                 : ARRAY[1..24] OF REAL; (* Anti-windup integral accumulator per zone [%] *)
    arrZonePrevErr               : ARRAY[1..24] OF REAL; (* Previous temperature error per zone [deg C] *)
    arrZoneFeedfwd_pct           : ARRAY[1..24] OF REAL; (* Cyclic shot heat-flux feedforward term [%] *)
    arrZoneMeanTemp_degC         : ARRAY[1..24] OF REAL; (* Supply/return midpoint temperature [deg C] *)
    arrZoneFaultFlag             : ARRAY[1..24] OF BOOL; (* Per-zone flow-loss or over-temp fault [bool] *)
    rHotOilMeanTemp_degC         : REAL;     (* Aggregate mean temperature of Zones 1..12 [deg C] *)
    rWaterMeanTemp_degC          : REAL;     (* Aggregate mean temperature of Zones 13..24 [deg C] *)
    rShotHeatInput_kW            : REAL;     (* Estimated latent/sensible heat from molten Al [kW] *)

    (* --- 17-State PackML & 18-Stage Die Casting Cycle FSM --- *)
    iPackML_PrevState            : INT := 0; (* Previous PackML state for entry detection [-] *)
    iSubState_Prev               : INT := 0; (* Previous cycle sub-state for entry detection [-] *)
    rPackML_Dwell_ms             : REAL;     (* Time spent in current PackML state [ms] *)
    rSubState_Dwell_ms           : REAL;     (* Time spent in current casting sub-state [ms] *)
    rCycleElapsed_ms             : REAL;     (* Total active shot cycle timer [ms] *)
    rMoldProtectTimer_ms         : REAL;     (* Low-pressure mold protection timeout [ms] *)
    rVacuumEvacTimer_ms          : REAL;     (* Active mold evacuation timeout monitor [ms] *)
    bShotCycleDone               : BOOL;     (* Single casting cycle completion flag [bool] *)
    bAutoContinuousRun           : BOOL := TRUE; (* Continuous automated production loop flag [bool] *)

    (* --- ANSI/ISA-18.2 Multi-Tier Alarm Management (16 Process Variables) --- *)
    arrISA_PV                    : ARRAY[1..16] OF REAL; (* Current process values mapped to ISA matrix *)
    arrISA_HH_Limit              : ARRAY[1..16] OF REAL; (* High-High critical trip threshold *)
    arrISA_H_Limit               : ARRAY[1..16] OF REAL; (* High warning threshold *)
    arrISA_L_Limit               : ARRAY[1..16] OF REAL; (* Low warning threshold *)
    arrISA_LL_Limit              : ARRAY[1..16] OF REAL; (* Low-Low critical trip threshold *)
    arrISA_Deadband              : ARRAY[1..16] OF REAL; (* Hysteresis deadband width *)
    arrISA_OnDelay_ms            : ARRAY[1..16] OF REAL; (* Alarm pickup debounce limit [ms] *)
    arrISA_HH_Timer_ms           : ARRAY[1..16] OF REAL; (* Active HH debounce accumulator [ms] *)
    arrISA_H_Timer_ms            : ARRAY[1..16] OF REAL; (* Active H debounce accumulator [ms] *)
    arrISA_L_Timer_ms            : ARRAY[1..16] OF REAL; (* Active L debounce accumulator [ms] *)
    arrISA_LL_Timer_ms           : ARRAY[1..16] OF REAL; (* Active LL debounce accumulator [ms] *)
    arrISA_HH_Active             : ARRAY[1..16] OF BOOL; (* Debounced HH alarm state *)
    arrISA_H_Active              : ARRAY[1..16] OF BOOL; (* Debounced H alarm state *)
    arrISA_L_Active              : ARRAY[1..16] OF BOOL; (* Debounced L alarm state *)
    arrISA_LL_Active             : ARRAY[1..16] OF BOOL; (* Debounced LL alarm state *)
    arrISA_Acked                 : ARRAY[1..16] OF BOOL; (* Operator alarm acknowledgement latch *)
    arrISA_Shelved               : ARRAY[1..16] OF BOOL; (* Maintenance shelving active flag *)
    arrISA_Priority              : ARRAY[1..16] OF INT;  (* Dynamic escalated priority (1=Diag..4=Crit) *)

    (* --- ISO 13849-1 Cat 4 PL e Safety Interlocks & Discrepancy Timers --- *)
    rDiscTimer_EStop_ms          : REAL;     (* Dual-channel E-Stop discrepancy timer [ms] *)
    rDiscTimer_OpGate_ms         : REAL;     (* Operator gate dual-channel discrepancy timer [ms] *)
    rDiscTimer_HelperGate_ms     : REAL;     (* Helper gate dual-channel discrepancy timer [ms] *)
    rDiscTimer_LightCurtain_ms   : REAL;     (* OSSD light curtain discrepancy timer [ms] *)
    rDiscTimer_RatchetPawl_ms    : REAL;     (* Mechanical ratchet pawl discrepancy timer [ms] *)
    rEDM_MonitorTimer_ms         : REAL;     (* External Device Monitoring contactor timer [ms] *)
    bSafetyFaultLatched          : BOOL;     (* Latched Cat 4 PL e safety discrepancy/EDM fault [bool] *)
    bPrevSafetyResetPulse        : BOOL;     (* Edge detector for manual Cat 4 safety reset [bool] *)
    bRatchetPawlConfirmedEngaged : BOOL;     (* Dual-channel confirmed pawl drop-bar engaged [bool] *)
    bRatchetPawlConfirmedRetract : BOOL;     (* Dual-channel confirmed pawl drop-bar retracted [bool] *)

    (* --- Rolling 50-Shot Statistical Process Control (SPC Cpk & Western Electric Rules) --- *)
    arrSPC_Biscuit_mm            : ARRAY[0..49] OF REAL; (* 50-shot ring buffer: biscuit thickness [mm] *)
    arrSPC_IntensPress_bar       : ARRAY[0..49] OF REAL; (* 50-shot ring buffer: peak intens pressure [bar] *)
    arrSPC_FastShotVel_mps       : ARRAY[0..49] OF REAL; (* 50-shot ring buffer: peak fast shot vel [m/s] *)
    arrSPC_Vacuum_mbar           : ARRAY[0..49] OF REAL; (* 50-shot ring buffer: min cavity vacuum [mbar] *)
    arrSPC_ClampTonnage_kN       : ARRAY[0..49] OF REAL; (* 50-shot ring buffer: lockup clamp force [kN] *)
    iSPC_WriteIdx                : INT := 0; (* Circular ring buffer write pointer 0..49 [-] *)
    iSPC_SampleCount             : INT := 0; (* Valid accumulated shots in SPC buffer 0..50 [-] *)
    bSPC_TriggerUpdate           : BOOL;     (* One-shot pulse at end of solidification to log shot *)
    rSPC_Mean_Biscuit            : REAL;     (* Rolling mean biscuit thickness [mm] *)
    rSPC_Std_Biscuit             : REAL;     (* Rolling std dev biscuit thickness [mm] *)
    rSPC_Mean_Intens             : REAL;     (* Rolling mean peak intensifier pressure [bar] *)
    rSPC_Std_Intens              : REAL;     (* Rolling std dev peak intensifier pressure [bar] *)
    rSPC_Mean_FastVel            : REAL;     (* Rolling mean fast shot velocity [m/s] *)
    rSPC_Std_FastVel             : REAL;     (* Rolling std dev fast shot velocity [m/s] *)
    bSPC_WERule1_Violation       : BOOL;     (* Western Electric Rule 1: Point beyond 3-sigma [bool] *)
    bSPC_WERule2_Violation       : BOOL;     (* Western Electric Rule 2: 9 points same side of mean [bool] *)
    bSPC_WERule3_Violation       : BOOL;     (* Western Electric Rule 3: 6 points monotonic trend [bool] *)
END_VAR

(* ================================================================================================== *)
(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)
(* ================================================================================================== *)

(* --- TRIAD 1: CLAMPING TONNAGE FORCE [kN] 2oo3 TMR VOTING ENGINE --- *)
arrTMR_DiscLimit[1] := 850.0; (* Discrepancy threshold [kN] *)
arrTMR_PrevVal[1] := arrTMR_VotedVal[1];

(* Step 1.1: Hardware fault & physical out-of-range plausibility validation [kN] *)
IF bClampForce_ChA_Fault OR (rClampForce_ChA_kN < -500.0) OR (rClampForce_ChA_kN > 52000.0) THEN
    arrTMR_ChA_LatchedFault[1] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChA_LatchedFault[1] := FALSE;
    END_IF;
END_IF;

IF bClampForce_ChB_Fault OR (rClampForce_ChB_kN < -500.0) OR (rClampForce_ChB_kN > 52000.0) THEN
    arrTMR_ChB_LatchedFault[1] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChB_LatchedFault[1] := FALSE;
    END_IF;
END_IF;

IF bClampForce_ChC_Fault OR (rClampForce_ChC_kN < -500.0) OR (rClampForce_ChC_kN > 52000.0) THEN
    arrTMR_ChC_LatchedFault[1] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChC_LatchedFault[1] := FALSE;
    END_IF;
END_IF;

(* Step 1.2: Pairwise channel discrepancy persistence timers [ms] *)
IF (NOT arrTMR_ChA_LatchedFault[1]) AND (NOT arrTMR_ChB_LatchedFault[1]) THEN
    IF ABS(rClampForce_ChA_kN - rClampForce_ChB_kN) > arrTMR_DiscLimit[1] THEN
        arrTMR_DiscTimer_AB_ms[1] := arrTMR_DiscTimer_AB_ms[1] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_AB_ms[1] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_AB_ms[1] := 0.0;
END_IF;

IF (NOT arrTMR_ChB_LatchedFault[1]) AND (NOT arrTMR_ChC_LatchedFault[1]) THEN
    IF ABS(rClampForce_ChB_kN - rClampForce_ChC_kN) > arrTMR_DiscLimit[1] THEN
        arrTMR_DiscTimer_BC_ms[1] := arrTMR_DiscTimer_BC_ms[1] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_BC_ms[1] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_BC_ms[1] := 0.0;
END_IF;

IF (NOT arrTMR_ChA_LatchedFault[1]) AND (NOT arrTMR_ChC_LatchedFault[1]) THEN
    IF ABS(rClampForce_ChA_kN - rClampForce_ChC_kN) > arrTMR_DiscLimit[1] THEN
        arrTMR_DiscTimer_AC_ms[1] := arrTMR_DiscTimer_AC_ms[1] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_AC_ms[1] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_AC_ms[1] := 0.0;
END_IF;

(* Step 1.3: Automated single-outlier fault isolation after persistence window [ms] *)
IF (arrTMR_DiscTimer_AB_ms[1] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[1] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[1] < rTMR_Persistence_ms) THEN
    arrTMR_ChA_LatchedFault[1] := TRUE; (* Channel A isolated as rogue outlier *)
END_IF;
IF (arrTMR_DiscTimer_AB_ms[1] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[1] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[1] < rTMR_Persistence_ms) THEN
    arrTMR_ChB_LatchedFault[1] := TRUE; (* Channel B isolated as rogue outlier *)
END_IF;
IF (arrTMR_DiscTimer_AC_ms[1] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[1] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AB_ms[1] < rTMR_Persistence_ms) THEN
    arrTMR_ChC_LatchedFault[1] := TRUE; (* Channel C isolated as rogue outlier *)
END_IF;

(* Step 1.4: Deterministic 2oo3 -> 1oo2 -> 1oo1 -> Observer Prediction Voting *)
IF (NOT arrTMR_ChA_LatchedFault[1]) AND (NOT arrTMR_ChB_LatchedFault[1]) AND (NOT arrTMR_ChC_LatchedFault[1]) THEN
    arrTMR_Mode[1] := 0; (* 2oo3 Healthy Triple Redundancy *)
    (* Exact median computation across A, B, C [kN] *)
    IF ((rClampForce_ChA_kN >= rClampForce_ChB_kN) AND (rClampForce_ChA_kN <= rClampForce_ChC_kN)) OR ((rClampForce_ChA_kN <= rClampForce_ChB_kN) AND (rClampForce_ChA_kN >= rClampForce_ChC_kN)) THEN
        arrTMR_VotedVal[1] := rClampForce_ChA_kN;
    ELSIF ((rClampForce_ChB_kN >= rClampForce_ChA_kN) AND (rClampForce_ChB_kN <= rClampForce_ChC_kN)) OR ((rClampForce_ChB_kN <= rClampForce_ChA_kN) AND (rClampForce_ChB_kN >= rClampForce_ChC_kN)) THEN
        arrTMR_VotedVal[1] := rClampForce_ChB_kN;
    ELSE
        arrTMR_VotedVal[1] := rClampForce_ChC_kN;
    END_IF;
ELSIF (NOT arrTMR_ChA_LatchedFault[1]) AND (NOT arrTMR_ChB_LatchedFault[1]) THEN
    arrTMR_Mode[1] := 1; (* 1oo2 Degraded: ChA + ChB active *)
    arrTMR_VotedVal[1] := 0.5 * (rClampForce_ChA_kN + rClampForce_ChB_kN);
ELSIF (NOT arrTMR_ChB_LatchedFault[1]) AND (NOT arrTMR_ChC_LatchedFault[1]) THEN
    arrTMR_Mode[1] := 1; (* 1oo2 Degraded: ChB + ChC active *)
    arrTMR_VotedVal[1] := 0.5 * (rClampForce_ChB_kN + rClampForce_ChC_kN);
ELSIF (NOT arrTMR_ChA_LatchedFault[1]) AND (NOT arrTMR_ChC_LatchedFault[1]) THEN
    arrTMR_Mode[1] := 1; (* 1oo2 Degraded: ChA + ChC active *)
    arrTMR_VotedVal[1] := 0.5 * (rClampForce_ChA_kN + rClampForce_ChC_kN);
ELSIF (NOT arrTMR_ChA_LatchedFault[1]) THEN
    arrTMR_Mode[1] := 2; (* 1oo1 Critical: Only ChA active *)
    arrTMR_VotedVal[1] := rClampForce_ChA_kN;
ELSIF (NOT arrTMR_ChB_LatchedFault[1]) THEN
    arrTMR_Mode[1] := 2; (* 1oo1 Critical: Only ChB active *)
    arrTMR_VotedVal[1] := rClampForce_ChB_kN;
ELSIF (NOT arrTMR_ChC_LatchedFault[1]) THEN
    arrTMR_Mode[1] := 2; (* 1oo1 Critical: Only ChC active *)
    arrTMR_VotedVal[1] := rClampForce_ChC_kN;
ELSE
    arrTMR_Mode[1] := 3; (* Observer Prediction Fallback Active *)
    arrTMR_VotedVal[1] := x_hat[6] + rSpClampForce_kN;
END_IF;

(* Step 1.5: Bumpless transfer slew-rate limiter during degradation transitions [kN/scan] *)
IF arrTMR_Mode[1] > 0 THEN
    IF (arrTMR_VotedVal[1] - arrTMR_PrevVal[1]) > 1500.0 THEN
        arrTMR_VotedVal[1] := arrTMR_PrevVal[1] + 1500.0;
    ELSIF (arrTMR_VotedVal[1] - arrTMR_PrevVal[1]) < -1500.0 THEN
        arrTMR_VotedVal[1] := arrTMR_PrevVal[1] - 1500.0;
    END_IF;
END_IF;
rVotedClampForce_kN := arrTMR_VotedVal[1];

(* --- TRIAD 2: SERVO INJECTION PLUNGER POSITION [mm] 2oo3 TMR VOTING ENGINE --- *)
arrTMR_DiscLimit[2] := 1.5; (* Discrepancy threshold [mm] *)
arrTMR_PrevVal[2] := arrTMR_VotedVal[2];

(* Step 2.1: Hardware fault & physical out-of-range plausibility validation [mm] *)
IF bPlungerPos_ChA_Fault OR (rPlungerPos_ChA_mm < -10.0) OR (rPlungerPos_ChA_mm > 1300.0) THEN
    arrTMR_ChA_LatchedFault[2] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChA_LatchedFault[2] := FALSE;
    END_IF;
END_IF;

IF bPlungerPos_ChB_Fault OR (rPlungerPos_ChB_mm < -10.0) OR (rPlungerPos_ChB_mm > 1300.0) THEN
    arrTMR_ChB_LatchedFault[2] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChB_LatchedFault[2] := FALSE;
    END_IF;
END_IF;

IF bPlungerPos_ChC_Fault OR (rPlungerPos_ChC_mm < -10.0) OR (rPlungerPos_ChC_mm > 1300.0) THEN
    arrTMR_ChC_LatchedFault[2] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChC_LatchedFault[2] := FALSE;
    END_IF;
END_IF;

(* Step 2.2: Pairwise channel discrepancy persistence timers [ms] *)
IF (NOT arrTMR_ChA_LatchedFault[2]) AND (NOT arrTMR_ChB_LatchedFault[2]) THEN
    IF ABS(rPlungerPos_ChA_mm - rPlungerPos_ChB_mm) > arrTMR_DiscLimit[2] THEN
        arrTMR_DiscTimer_AB_ms[2] := arrTMR_DiscTimer_AB_ms[2] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_AB_ms[2] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_AB_ms[2] := 0.0;
END_IF;

IF (NOT arrTMR_ChB_LatchedFault[2]) AND (NOT arrTMR_ChC_LatchedFault[2]) THEN
    IF ABS(rPlungerPos_ChB_mm - rPlungerPos_ChC_mm) > arrTMR_DiscLimit[2] THEN
        arrTMR_DiscTimer_BC_ms[2] := arrTMR_DiscTimer_BC_ms[2] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_BC_ms[2] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_BC_ms[2] := 0.0;
END_IF;

IF (NOT arrTMR_ChA_LatchedFault[2]) AND (NOT arrTMR_ChC_LatchedFault[2]) THEN
    IF ABS(rPlungerPos_ChA_mm - rPlungerPos_ChC_mm) > arrTMR_DiscLimit[2] THEN
        arrTMR_DiscTimer_AC_ms[2] := arrTMR_DiscTimer_AC_ms[2] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_AC_ms[2] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_AC_ms[2] := 0.0;
END_IF;

(* Step 2.3: Automated single-outlier fault isolation after persistence window [ms] *)
IF (arrTMR_DiscTimer_AB_ms[2] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[2] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[2] < rTMR_Persistence_ms) THEN
    arrTMR_ChA_LatchedFault[2] := TRUE; (* Channel A isolated as rogue outlier *)
END_IF;
IF (arrTMR_DiscTimer_AB_ms[2] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[2] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[2] < rTMR_Persistence_ms) THEN
    arrTMR_ChB_LatchedFault[2] := TRUE; (* Channel B isolated as rogue outlier *)
END_IF;
IF (arrTMR_DiscTimer_AC_ms[2] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[2] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AB_ms[2] < rTMR_Persistence_ms) THEN
    arrTMR_ChC_LatchedFault[2] := TRUE; (* Channel C isolated as rogue outlier *)
END_IF;

(* Step 2.4: Deterministic 2oo3 -> 1oo2 -> 1oo1 -> Observer Prediction Voting *)
IF (NOT arrTMR_ChA_LatchedFault[2]) AND (NOT arrTMR_ChB_LatchedFault[2]) AND (NOT arrTMR_ChC_LatchedFault[2]) THEN
    arrTMR_Mode[2] := 0; (* 2oo3 Healthy Triple Redundancy *)
    (* Exact median computation across A, B, C [mm] *)
    IF ((rPlungerPos_ChA_mm >= rPlungerPos_ChB_mm) AND (rPlungerPos_ChA_mm <= rPlungerPos_ChC_mm)) OR ((rPlungerPos_ChA_mm <= rPlungerPos_ChB_mm) AND (rPlungerPos_ChA_mm >= rPlungerPos_ChC_mm)) THEN
        arrTMR_VotedVal[2] := rPlungerPos_ChA_mm;
    ELSIF ((rPlungerPos_ChB_mm >= rPlungerPos_ChA_mm) AND (rPlungerPos_ChB_mm <= rPlungerPos_ChC_mm)) OR ((rPlungerPos_ChB_mm <= rPlungerPos_ChA_mm) AND (rPlungerPos_ChB_mm >= rPlungerPos_ChC_mm)) THEN
        arrTMR_VotedVal[2] := rPlungerPos_ChB_mm;
    ELSE
        arrTMR_VotedVal[2] := rPlungerPos_ChC_mm;
    END_IF;
ELSIF (NOT arrTMR_ChA_LatchedFault[2]) AND (NOT arrTMR_ChB_LatchedFault[2]) THEN
    arrTMR_Mode[2] := 1; (* 1oo2 Degraded: ChA + ChB active *)
    arrTMR_VotedVal[2] := 0.5 * (rPlungerPos_ChA_mm + rPlungerPos_ChB_mm);
ELSIF (NOT arrTMR_ChB_LatchedFault[2]) AND (NOT arrTMR_ChC_LatchedFault[2]) THEN
    arrTMR_Mode[2] := 1; (* 1oo2 Degraded: ChB + ChC active *)
    arrTMR_VotedVal[2] := 0.5 * (rPlungerPos_ChB_mm + rPlungerPos_ChC_mm);
ELSIF (NOT arrTMR_ChA_LatchedFault[2]) AND (NOT arrTMR_ChC_LatchedFault[2]) THEN
    arrTMR_Mode[2] := 1; (* 1oo2 Degraded: ChA + ChC active *)
    arrTMR_VotedVal[2] := 0.5 * (rPlungerPos_ChA_mm + rPlungerPos_ChC_mm);
ELSIF (NOT arrTMR_ChA_LatchedFault[2]) THEN
    arrTMR_Mode[2] := 2; (* 1oo1 Critical: Only ChA active *)
    arrTMR_VotedVal[2] := rPlungerPos_ChA_mm;
ELSIF (NOT arrTMR_ChB_LatchedFault[2]) THEN
    arrTMR_Mode[2] := 2; (* 1oo1 Critical: Only ChB active *)
    arrTMR_VotedVal[2] := rPlungerPos_ChB_mm;
ELSIF (NOT arrTMR_ChC_LatchedFault[2]) THEN
    arrTMR_Mode[2] := 2; (* 1oo1 Critical: Only ChC active *)
    arrTMR_VotedVal[2] := rPlungerPos_ChC_mm;
ELSE
    arrTMR_Mode[2] := 3; (* Observer Prediction Fallback Active *)
    arrTMR_VotedVal[2] := x_hat[1] + rSpVPTransferPos_mm;
END_IF;

(* Step 2.5: Bumpless transfer slew-rate limiter during degradation transitions [mm/scan] *)
IF arrTMR_Mode[2] > 0 THEN
    IF (arrTMR_VotedVal[2] - arrTMR_PrevVal[2]) > 25.0 THEN
        arrTMR_VotedVal[2] := arrTMR_PrevVal[2] + 25.0;
    ELSIF (arrTMR_VotedVal[2] - arrTMR_PrevVal[2]) < -25.0 THEN
        arrTMR_VotedVal[2] := arrTMR_PrevVal[2] - 25.0;
    END_IF;
END_IF;
rVotedPlungerPos_mm := arrTMR_VotedVal[2];

(* --- TRIAD 3: SHOT CYLINDER & INTENSIFIER PRESSURE [bar] 2oo3 TMR VOTING ENGINE --- *)
arrTMR_DiscLimit[3] := 25.0; (* Discrepancy threshold [bar] *)
arrTMR_PrevVal[3] := arrTMR_VotedVal[3];

(* Step 3.1: Hardware fault & physical out-of-range plausibility validation [bar] *)
IF bShotPress_ChA_Fault OR (rShotPress_ChA_bar < -5.0) OR (rShotPress_ChA_bar > 1450.0) THEN
    arrTMR_ChA_LatchedFault[3] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChA_LatchedFault[3] := FALSE;
    END_IF;
END_IF;

IF bShotPress_ChB_Fault OR (rShotPress_ChB_bar < -5.0) OR (rShotPress_ChB_bar > 1450.0) THEN
    arrTMR_ChB_LatchedFault[3] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChB_LatchedFault[3] := FALSE;
    END_IF;
END_IF;

IF bShotPress_ChC_Fault OR (rShotPress_ChC_bar < -5.0) OR (rShotPress_ChC_bar > 1450.0) THEN
    arrTMR_ChC_LatchedFault[3] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChC_LatchedFault[3] := FALSE;
    END_IF;
END_IF;

(* Step 3.2: Pairwise channel discrepancy persistence timers [ms] *)
IF (NOT arrTMR_ChA_LatchedFault[3]) AND (NOT arrTMR_ChB_LatchedFault[3]) THEN
    IF ABS(rShotPress_ChA_bar - rShotPress_ChB_bar) > arrTMR_DiscLimit[3] THEN
        arrTMR_DiscTimer_AB_ms[3] := arrTMR_DiscTimer_AB_ms[3] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_AB_ms[3] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_AB_ms[3] := 0.0;
END_IF;

IF (NOT arrTMR_ChB_LatchedFault[3]) AND (NOT arrTMR_ChC_LatchedFault[3]) THEN
    IF ABS(rShotPress_ChB_bar - rShotPress_ChC_bar) > arrTMR_DiscLimit[3] THEN
        arrTMR_DiscTimer_BC_ms[3] := arrTMR_DiscTimer_BC_ms[3] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_BC_ms[3] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_BC_ms[3] := 0.0;
END_IF;

IF (NOT arrTMR_ChA_LatchedFault[3]) AND (NOT arrTMR_ChC_LatchedFault[3]) THEN
    IF ABS(rShotPress_ChA_bar - rShotPress_ChC_bar) > arrTMR_DiscLimit[3] THEN
        arrTMR_DiscTimer_AC_ms[3] := arrTMR_DiscTimer_AC_ms[3] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_AC_ms[3] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_AC_ms[3] := 0.0;
END_IF;

(* Step 3.3: Automated single-outlier fault isolation after persistence window [ms] *)
IF (arrTMR_DiscTimer_AB_ms[3] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[3] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[3] < rTMR_Persistence_ms) THEN
    arrTMR_ChA_LatchedFault[3] := TRUE; (* Channel A isolated as rogue outlier *)
END_IF;
IF (arrTMR_DiscTimer_AB_ms[3] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[3] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[3] < rTMR_Persistence_ms) THEN
    arrTMR_ChB_LatchedFault[3] := TRUE; (* Channel B isolated as rogue outlier *)
END_IF;
IF (arrTMR_DiscTimer_AC_ms[3] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[3] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AB_ms[3] < rTMR_Persistence_ms) THEN
    arrTMR_ChC_LatchedFault[3] := TRUE; (* Channel C isolated as rogue outlier *)
END_IF;

(* Step 3.4: Deterministic 2oo3 -> 1oo2 -> 1oo1 -> Observer Prediction Voting *)
IF (NOT arrTMR_ChA_LatchedFault[3]) AND (NOT arrTMR_ChB_LatchedFault[3]) AND (NOT arrTMR_ChC_LatchedFault[3]) THEN
    arrTMR_Mode[3] := 0; (* 2oo3 Healthy Triple Redundancy *)
    (* Exact median computation across A, B, C [bar] *)
    IF ((rShotPress_ChA_bar >= rShotPress_ChB_bar) AND (rShotPress_ChA_bar <= rShotPress_ChC_bar)) OR ((rShotPress_ChA_bar <= rShotPress_ChB_bar) AND (rShotPress_ChA_bar >= rShotPress_ChC_bar)) THEN
        arrTMR_VotedVal[3] := rShotPress_ChA_bar;
    ELSIF ((rShotPress_ChB_bar >= rShotPress_ChA_bar) AND (rShotPress_ChB_bar <= rShotPress_ChC_bar)) OR ((rShotPress_ChB_bar <= rShotPress_ChA_bar) AND (rShotPress_ChB_bar >= rShotPress_ChC_bar)) THEN
        arrTMR_VotedVal[3] := rShotPress_ChB_bar;
    ELSE
        arrTMR_VotedVal[3] := rShotPress_ChC_bar;
    END_IF;
ELSIF (NOT arrTMR_ChA_LatchedFault[3]) AND (NOT arrTMR_ChB_LatchedFault[3]) THEN
    arrTMR_Mode[3] := 1; (* 1oo2 Degraded: ChA + ChB active *)
    arrTMR_VotedVal[3] := 0.5 * (rShotPress_ChA_bar + rShotPress_ChB_bar);
ELSIF (NOT arrTMR_ChB_LatchedFault[3]) AND (NOT arrTMR_ChC_LatchedFault[3]) THEN
    arrTMR_Mode[3] := 1; (* 1oo2 Degraded: ChB + ChC active *)
    arrTMR_VotedVal[3] := 0.5 * (rShotPress_ChB_bar + rShotPress_ChC_bar);
ELSIF (NOT arrTMR_ChA_LatchedFault[3]) AND (NOT arrTMR_ChC_LatchedFault[3]) THEN
    arrTMR_Mode[3] := 1; (* 1oo2 Degraded: ChA + ChC active *)
    arrTMR_VotedVal[3] := 0.5 * (rShotPress_ChA_bar + rShotPress_ChC_bar);
ELSIF (NOT arrTMR_ChA_LatchedFault[3]) THEN
    arrTMR_Mode[3] := 2; (* 1oo1 Critical: Only ChA active *)
    arrTMR_VotedVal[3] := rShotPress_ChA_bar;
ELSIF (NOT arrTMR_ChB_LatchedFault[3]) THEN
    arrTMR_Mode[3] := 2; (* 1oo1 Critical: Only ChB active *)
    arrTMR_VotedVal[3] := rShotPress_ChB_bar;
ELSIF (NOT arrTMR_ChC_LatchedFault[3]) THEN
    arrTMR_Mode[3] := 2; (* 1oo1 Critical: Only ChC active *)
    arrTMR_VotedVal[3] := rShotPress_ChC_bar;
ELSE
    arrTMR_Mode[3] := 3; (* Observer Prediction Fallback Active *)
    arrTMR_VotedVal[3] := x_hat[3];
END_IF;

(* Step 3.5: Bumpless transfer slew-rate limiter during degradation transitions [bar/scan] *)
IF arrTMR_Mode[3] > 0 THEN
    IF (arrTMR_VotedVal[3] - arrTMR_PrevVal[3]) > 180.0 THEN
        arrTMR_VotedVal[3] := arrTMR_PrevVal[3] + 180.0;
    ELSIF (arrTMR_VotedVal[3] - arrTMR_PrevVal[3]) < -180.0 THEN
        arrTMR_VotedVal[3] := arrTMR_PrevVal[3] - 180.0;
    END_IF;
END_IF;
rVotedShotPress_bar := arrTMR_VotedVal[3];

(* --- TRIAD 4: ACTIVE MOLD CAVITY VACUUM PRESSURE [mbar] 2oo3 TMR VOTING ENGINE --- *)
arrTMR_DiscLimit[4] := 6.0; (* Discrepancy threshold [mbar] *)
arrTMR_PrevVal[4] := arrTMR_VotedVal[4];

(* Step 4.1: Hardware fault & physical out-of-range plausibility validation [mbar] *)
IF bMoldVacuum_ChA_Fault OR (rMoldVacuum_ChA_mbar < 0.0) OR (rMoldVacuum_ChA_mbar > 1100.0) THEN
    arrTMR_ChA_LatchedFault[4] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChA_LatchedFault[4] := FALSE;
    END_IF;
END_IF;

IF bMoldVacuum_ChB_Fault OR (rMoldVacuum_ChB_mbar < 0.0) OR (rMoldVacuum_ChB_mbar > 1100.0) THEN
    arrTMR_ChB_LatchedFault[4] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChB_LatchedFault[4] := FALSE;
    END_IF;
END_IF;

IF bMoldVacuum_ChC_Fault OR (rMoldVacuum_ChC_mbar < 0.0) OR (rMoldVacuum_ChC_mbar > 1100.0) THEN
    arrTMR_ChC_LatchedFault[4] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChC_LatchedFault[4] := FALSE;
    END_IF;
END_IF;

(* Step 4.2: Pairwise channel discrepancy persistence timers [ms] *)
IF (NOT arrTMR_ChA_LatchedFault[4]) AND (NOT arrTMR_ChB_LatchedFault[4]) THEN
    IF ABS(rMoldVacuum_ChA_mbar - rMoldVacuum_ChB_mbar) > arrTMR_DiscLimit[4] THEN
        arrTMR_DiscTimer_AB_ms[4] := arrTMR_DiscTimer_AB_ms[4] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_AB_ms[4] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_AB_ms[4] := 0.0;
END_IF;

IF (NOT arrTMR_ChB_LatchedFault[4]) AND (NOT arrTMR_ChC_LatchedFault[4]) THEN
    IF ABS(rMoldVacuum_ChB_mbar - rMoldVacuum_ChC_mbar) > arrTMR_DiscLimit[4] THEN
        arrTMR_DiscTimer_BC_ms[4] := arrTMR_DiscTimer_BC_ms[4] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_BC_ms[4] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_BC_ms[4] := 0.0;
END_IF;

IF (NOT arrTMR_ChA_LatchedFault[4]) AND (NOT arrTMR_ChC_LatchedFault[4]) THEN
    IF ABS(rMoldVacuum_ChA_mbar - rMoldVacuum_ChC_mbar) > arrTMR_DiscLimit[4] THEN
        arrTMR_DiscTimer_AC_ms[4] := arrTMR_DiscTimer_AC_ms[4] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_AC_ms[4] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_AC_ms[4] := 0.0;
END_IF;

(* Step 4.3: Automated single-outlier fault isolation after persistence window [ms] *)
IF (arrTMR_DiscTimer_AB_ms[4] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[4] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[4] < rTMR_Persistence_ms) THEN
    arrTMR_ChA_LatchedFault[4] := TRUE; (* Channel A isolated as rogue outlier *)
END_IF;
IF (arrTMR_DiscTimer_AB_ms[4] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[4] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[4] < rTMR_Persistence_ms) THEN
    arrTMR_ChB_LatchedFault[4] := TRUE; (* Channel B isolated as rogue outlier *)
END_IF;
IF (arrTMR_DiscTimer_AC_ms[4] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[4] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AB_ms[4] < rTMR_Persistence_ms) THEN
    arrTMR_ChC_LatchedFault[4] := TRUE; (* Channel C isolated as rogue outlier *)
END_IF;

(* Step 4.4: Deterministic 2oo3 -> 1oo2 -> 1oo1 -> Observer Prediction Voting *)
IF (NOT arrTMR_ChA_LatchedFault[4]) AND (NOT arrTMR_ChB_LatchedFault[4]) AND (NOT arrTMR_ChC_LatchedFault[4]) THEN
    arrTMR_Mode[4] := 0; (* 2oo3 Healthy Triple Redundancy *)
    (* Exact median computation across A, B, C [mbar] *)
    IF ((rMoldVacuum_ChA_mbar >= rMoldVacuum_ChB_mbar) AND (rMoldVacuum_ChA_mbar <= rMoldVacuum_ChC_mbar)) OR ((rMoldVacuum_ChA_mbar <= rMoldVacuum_ChB_mbar) AND (rMoldVacuum_ChA_mbar >= rMoldVacuum_ChC_mbar)) THEN
        arrTMR_VotedVal[4] := rMoldVacuum_ChA_mbar;
    ELSIF ((rMoldVacuum_ChB_mbar >= rMoldVacuum_ChA_mbar) AND (rMoldVacuum_ChB_mbar <= rMoldVacuum_ChC_mbar)) OR ((rMoldVacuum_ChB_mbar <= rMoldVacuum_ChA_mbar) AND (rMoldVacuum_ChB_mbar >= rMoldVacuum_ChC_mbar)) THEN
        arrTMR_VotedVal[4] := rMoldVacuum_ChB_mbar;
    ELSE
        arrTMR_VotedVal[4] := rMoldVacuum_ChC_mbar;
    END_IF;
ELSIF (NOT arrTMR_ChA_LatchedFault[4]) AND (NOT arrTMR_ChB_LatchedFault[4]) THEN
    arrTMR_Mode[4] := 1; (* 1oo2 Degraded: ChA + ChB active *)
    arrTMR_VotedVal[4] := 0.5 * (rMoldVacuum_ChA_mbar + rMoldVacuum_ChB_mbar);
ELSIF (NOT arrTMR_ChB_LatchedFault[4]) AND (NOT arrTMR_ChC_LatchedFault[4]) THEN
    arrTMR_Mode[4] := 1; (* 1oo2 Degraded: ChB + ChC active *)
    arrTMR_VotedVal[4] := 0.5 * (rMoldVacuum_ChB_mbar + rMoldVacuum_ChC_mbar);
ELSIF (NOT arrTMR_ChA_LatchedFault[4]) AND (NOT arrTMR_ChC_LatchedFault[4]) THEN
    arrTMR_Mode[4] := 1; (* 1oo2 Degraded: ChA + ChC active *)
    arrTMR_VotedVal[4] := 0.5 * (rMoldVacuum_ChA_mbar + rMoldVacuum_ChC_mbar);
ELSIF (NOT arrTMR_ChA_LatchedFault[4]) THEN
    arrTMR_Mode[4] := 2; (* 1oo1 Critical: Only ChA active *)
    arrTMR_VotedVal[4] := rMoldVacuum_ChA_mbar;
ELSIF (NOT arrTMR_ChB_LatchedFault[4]) THEN
    arrTMR_Mode[4] := 2; (* 1oo1 Critical: Only ChB active *)
    arrTMR_VotedVal[4] := rMoldVacuum_ChB_mbar;
ELSIF (NOT arrTMR_ChC_LatchedFault[4]) THEN
    arrTMR_Mode[4] := 2; (* 1oo1 Critical: Only ChC active *)
    arrTMR_VotedVal[4] := rMoldVacuum_ChC_mbar;
ELSE
    arrTMR_Mode[4] := 3; (* Observer Prediction Fallback Active *)
    arrTMR_VotedVal[4] := x_hat[7];
END_IF;

(* Step 4.5: Bumpless transfer slew-rate limiter during degradation transitions [mbar/scan] *)
IF arrTMR_Mode[4] > 0 THEN
    IF (arrTMR_VotedVal[4] - arrTMR_PrevVal[4]) > 80.0 THEN
        arrTMR_VotedVal[4] := arrTMR_PrevVal[4] + 80.0;
    ELSIF (arrTMR_VotedVal[4] - arrTMR_PrevVal[4]) < -80.0 THEN
        arrTMR_VotedVal[4] := arrTMR_PrevVal[4] - 80.0;
    END_IF;
END_IF;
rVotedMoldVacuum_mbar := arrTMR_VotedVal[4];

(* --- TRIAD 5: NITROGEN ACCUMULATOR CHARGE PRESSURE [bar] 2oo3 TMR VOTING ENGINE --- *)
arrTMR_DiscLimit[5] := 8.0; (* Discrepancy threshold [bar] *)
arrTMR_PrevVal[5] := arrTMR_VotedVal[5];

(* Step 5.1: Hardware fault & physical out-of-range plausibility validation [bar] *)
IF bAccumPress_ChA_Fault OR (rAccumPress_ChA_bar < 0.0) OR (rAccumPress_ChA_bar > 450.0) THEN
    arrTMR_ChA_LatchedFault[5] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChA_LatchedFault[5] := FALSE;
    END_IF;
END_IF;

IF bAccumPress_ChB_Fault OR (rAccumPress_ChB_bar < 0.0) OR (rAccumPress_ChB_bar > 450.0) THEN
    arrTMR_ChB_LatchedFault[5] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChB_LatchedFault[5] := FALSE;
    END_IF;
END_IF;

IF bAccumPress_ChC_Fault OR (rAccumPress_ChC_bar < 0.0) OR (rAccumPress_ChC_bar > 450.0) THEN
    arrTMR_ChC_LatchedFault[5] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChC_LatchedFault[5] := FALSE;
    END_IF;
END_IF;

(* Step 5.2: Pairwise channel discrepancy persistence timers [ms] *)
IF (NOT arrTMR_ChA_LatchedFault[5]) AND (NOT arrTMR_ChB_LatchedFault[5]) THEN
    IF ABS(rAccumPress_ChA_bar - rAccumPress_ChB_bar) > arrTMR_DiscLimit[5] THEN
        arrTMR_DiscTimer_AB_ms[5] := arrTMR_DiscTimer_AB_ms[5] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_AB_ms[5] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_AB_ms[5] := 0.0;
END_IF;

IF (NOT arrTMR_ChB_LatchedFault[5]) AND (NOT arrTMR_ChC_LatchedFault[5]) THEN
    IF ABS(rAccumPress_ChB_bar - rAccumPress_ChC_bar) > arrTMR_DiscLimit[5] THEN
        arrTMR_DiscTimer_BC_ms[5] := arrTMR_DiscTimer_BC_ms[5] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_BC_ms[5] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_BC_ms[5] := 0.0;
END_IF;

IF (NOT arrTMR_ChA_LatchedFault[5]) AND (NOT arrTMR_ChC_LatchedFault[5]) THEN
    IF ABS(rAccumPress_ChA_bar - rAccumPress_ChC_bar) > arrTMR_DiscLimit[5] THEN
        arrTMR_DiscTimer_AC_ms[5] := arrTMR_DiscTimer_AC_ms[5] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_AC_ms[5] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_AC_ms[5] := 0.0;
END_IF;

(* Step 5.3: Automated single-outlier fault isolation after persistence window [ms] *)
IF (arrTMR_DiscTimer_AB_ms[5] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[5] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[5] < rTMR_Persistence_ms) THEN
    arrTMR_ChA_LatchedFault[5] := TRUE; (* Channel A isolated as rogue outlier *)
END_IF;
IF (arrTMR_DiscTimer_AB_ms[5] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[5] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[5] < rTMR_Persistence_ms) THEN
    arrTMR_ChB_LatchedFault[5] := TRUE; (* Channel B isolated as rogue outlier *)
END_IF;
IF (arrTMR_DiscTimer_AC_ms[5] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[5] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AB_ms[5] < rTMR_Persistence_ms) THEN
    arrTMR_ChC_LatchedFault[5] := TRUE; (* Channel C isolated as rogue outlier *)
END_IF;

(* Step 5.4: Deterministic 2oo3 -> 1oo2 -> 1oo1 -> Observer Prediction Voting *)
IF (NOT arrTMR_ChA_LatchedFault[5]) AND (NOT arrTMR_ChB_LatchedFault[5]) AND (NOT arrTMR_ChC_LatchedFault[5]) THEN
    arrTMR_Mode[5] := 0; (* 2oo3 Healthy Triple Redundancy *)
    (* Exact median computation across A, B, C [bar] *)
    IF ((rAccumPress_ChA_bar >= rAccumPress_ChB_bar) AND (rAccumPress_ChA_bar <= rAccumPress_ChC_bar)) OR ((rAccumPress_ChA_bar <= rAccumPress_ChB_bar) AND (rAccumPress_ChA_bar >= rAccumPress_ChC_bar)) THEN
        arrTMR_VotedVal[5] := rAccumPress_ChA_bar;
    ELSIF ((rAccumPress_ChB_bar >= rAccumPress_ChA_bar) AND (rAccumPress_ChB_bar <= rAccumPress_ChC_bar)) OR ((rAccumPress_ChB_bar <= rAccumPress_ChA_bar) AND (rAccumPress_ChB_bar >= rAccumPress_ChC_bar)) THEN
        arrTMR_VotedVal[5] := rAccumPress_ChB_bar;
    ELSE
        arrTMR_VotedVal[5] := rAccumPress_ChC_bar;
    END_IF;
ELSIF (NOT arrTMR_ChA_LatchedFault[5]) AND (NOT arrTMR_ChB_LatchedFault[5]) THEN
    arrTMR_Mode[5] := 1; (* 1oo2 Degraded: ChA + ChB active *)
    arrTMR_VotedVal[5] := 0.5 * (rAccumPress_ChA_bar + rAccumPress_ChB_bar);
ELSIF (NOT arrTMR_ChB_LatchedFault[5]) AND (NOT arrTMR_ChC_LatchedFault[5]) THEN
    arrTMR_Mode[5] := 1; (* 1oo2 Degraded: ChB + ChC active *)
    arrTMR_VotedVal[5] := 0.5 * (rAccumPress_ChB_bar + rAccumPress_ChC_bar);
ELSIF (NOT arrTMR_ChA_LatchedFault[5]) AND (NOT arrTMR_ChC_LatchedFault[5]) THEN
    arrTMR_Mode[5] := 1; (* 1oo2 Degraded: ChA + ChC active *)
    arrTMR_VotedVal[5] := 0.5 * (rAccumPress_ChA_bar + rAccumPress_ChC_bar);
ELSIF (NOT arrTMR_ChA_LatchedFault[5]) THEN
    arrTMR_Mode[5] := 2; (* 1oo1 Critical: Only ChA active *)
    arrTMR_VotedVal[5] := rAccumPress_ChA_bar;
ELSIF (NOT arrTMR_ChB_LatchedFault[5]) THEN
    arrTMR_Mode[5] := 2; (* 1oo1 Critical: Only ChB active *)
    arrTMR_VotedVal[5] := rAccumPress_ChB_bar;
ELSIF (NOT arrTMR_ChC_LatchedFault[5]) THEN
    arrTMR_Mode[5] := 2; (* 1oo1 Critical: Only ChC active *)
    arrTMR_VotedVal[5] := rAccumPress_ChC_bar;
ELSE
    arrTMR_Mode[5] := 3; (* Observer Prediction Fallback Active *)
    arrTMR_VotedVal[5] := x_hat[5];
END_IF;

(* Step 5.5: Bumpless transfer slew-rate limiter during degradation transitions [bar/scan] *)
IF arrTMR_Mode[5] > 0 THEN
    IF (arrTMR_VotedVal[5] - arrTMR_PrevVal[5]) > 35.0 THEN
        arrTMR_VotedVal[5] := arrTMR_PrevVal[5] + 35.0;
    ELSIF (arrTMR_VotedVal[5] - arrTMR_PrevVal[5]) < -35.0 THEN
        arrTMR_VotedVal[5] := arrTMR_PrevVal[5] - 35.0;
    END_IF;
END_IF;
rVotedAccumPress_bar := arrTMR_VotedVal[5];

(* --- TRIAD 6: MOLTEN ALUMINUM MELT TEMPERATURE [deg C] 2oo3 TMR VOTING ENGINE --- *)
arrTMR_DiscLimit[6] := 12.0; (* Discrepancy threshold [deg C] *)
arrTMR_PrevVal[6] := arrTMR_VotedVal[6];

(* Step 6.1: Hardware fault & physical out-of-range plausibility validation [deg C] *)
IF bMeltTemp_ChA_Fault OR (rMeltTemp_ChA_degC < 450.0) OR (rMeltTemp_ChA_degC > 850.0) THEN
    arrTMR_ChA_LatchedFault[6] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChA_LatchedFault[6] := FALSE;
    END_IF;
END_IF;

IF bMeltTemp_ChB_Fault OR (rMeltTemp_ChB_degC < 450.0) OR (rMeltTemp_ChB_degC > 850.0) THEN
    arrTMR_ChB_LatchedFault[6] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChB_LatchedFault[6] := FALSE;
    END_IF;
END_IF;

IF bMeltTemp_ChC_Fault OR (rMeltTemp_ChC_degC < 450.0) OR (rMeltTemp_ChC_degC > 850.0) THEN
    arrTMR_ChC_LatchedFault[6] := TRUE;
ELSE
    IF bCmdClear OR bCmdReset THEN
        arrTMR_ChC_LatchedFault[6] := FALSE;
    END_IF;
END_IF;

(* Step 6.2: Pairwise channel discrepancy persistence timers [ms] *)
IF (NOT arrTMR_ChA_LatchedFault[6]) AND (NOT arrTMR_ChB_LatchedFault[6]) THEN
    IF ABS(rMeltTemp_ChA_degC - rMeltTemp_ChB_degC) > arrTMR_DiscLimit[6] THEN
        arrTMR_DiscTimer_AB_ms[6] := arrTMR_DiscTimer_AB_ms[6] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_AB_ms[6] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_AB_ms[6] := 0.0;
END_IF;

IF (NOT arrTMR_ChB_LatchedFault[6]) AND (NOT arrTMR_ChC_LatchedFault[6]) THEN
    IF ABS(rMeltTemp_ChB_degC - rMeltTemp_ChC_degC) > arrTMR_DiscLimit[6] THEN
        arrTMR_DiscTimer_BC_ms[6] := arrTMR_DiscTimer_BC_ms[6] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_BC_ms[6] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_BC_ms[6] := 0.0;
END_IF;

IF (NOT arrTMR_ChA_LatchedFault[6]) AND (NOT arrTMR_ChC_LatchedFault[6]) THEN
    IF ABS(rMeltTemp_ChA_degC - rMeltTemp_ChC_degC) > arrTMR_DiscLimit[6] THEN
        arrTMR_DiscTimer_AC_ms[6] := arrTMR_DiscTimer_AC_ms[6] + rCycleTime_ms;
    ELSE
        arrTMR_DiscTimer_AC_ms[6] := 0.0;
    END_IF;
ELSE
    arrTMR_DiscTimer_AC_ms[6] := 0.0;
END_IF;

(* Step 6.3: Automated single-outlier fault isolation after persistence window [ms] *)
IF (arrTMR_DiscTimer_AB_ms[6] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[6] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[6] < rTMR_Persistence_ms) THEN
    arrTMR_ChA_LatchedFault[6] := TRUE; (* Channel A isolated as rogue outlier *)
END_IF;
IF (arrTMR_DiscTimer_AB_ms[6] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[6] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[6] < rTMR_Persistence_ms) THEN
    arrTMR_ChB_LatchedFault[6] := TRUE; (* Channel B isolated as rogue outlier *)
END_IF;
IF (arrTMR_DiscTimer_AC_ms[6] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[6] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AB_ms[6] < rTMR_Persistence_ms) THEN
    arrTMR_ChC_LatchedFault[6] := TRUE; (* Channel C isolated as rogue outlier *)
END_IF;

(* Step 6.4: Deterministic 2oo3 -> 1oo2 -> 1oo1 -> Observer Prediction Voting *)
IF (NOT arrTMR_ChA_LatchedFault[6]) AND (NOT arrTMR_ChB_LatchedFault[6]) AND (NOT arrTMR_ChC_LatchedFault[6]) THEN
    arrTMR_Mode[6] := 0; (* 2oo3 Healthy Triple Redundancy *)
    (* Exact median computation across A, B, C [deg C] *)
    IF ((rMeltTemp_ChA_degC >= rMeltTemp_ChB_degC) AND (rMeltTemp_ChA_degC <= rMeltTemp_ChC_degC)) OR ((rMeltTemp_ChA_degC <= rMeltTemp_ChB_degC) AND (rMeltTemp_ChA_degC >= rMeltTemp_ChC_degC)) THEN
        arrTMR_VotedVal[6] := rMeltTemp_ChA_degC;
    ELSIF ((rMeltTemp_ChB_degC >= rMeltTemp_ChA_degC) AND (rMeltTemp_ChB_degC <= rMeltTemp_ChC_degC)) OR ((rMeltTemp_ChB_degC <= rMeltTemp_ChA_degC) AND (rMeltTemp_ChB_degC >= rMeltTemp_ChC_degC)) THEN
        arrTMR_VotedVal[6] := rMeltTemp_ChB_degC;
    ELSE
        arrTMR_VotedVal[6] := rMeltTemp_ChC_degC;
    END_IF;
ELSIF (NOT arrTMR_ChA_LatchedFault[6]) AND (NOT arrTMR_ChB_LatchedFault[6]) THEN
    arrTMR_Mode[6] := 1; (* 1oo2 Degraded: ChA + ChB active *)
    arrTMR_VotedVal[6] := 0.5 * (rMeltTemp_ChA_degC + rMeltTemp_ChB_degC);
ELSIF (NOT arrTMR_ChB_LatchedFault[6]) AND (NOT arrTMR_ChC_LatchedFault[6]) THEN
    arrTMR_Mode[6] := 1; (* 1oo2 Degraded: ChB + ChC active *)
    arrTMR_VotedVal[6] := 0.5 * (rMeltTemp_ChB_degC + rMeltTemp_ChC_degC);
ELSIF (NOT arrTMR_ChA_LatchedFault[6]) AND (NOT arrTMR_ChC_LatchedFault[6]) THEN
    arrTMR_Mode[6] := 1; (* 1oo2 Degraded: ChA + ChC active *)
    arrTMR_VotedVal[6] := 0.5 * (rMeltTemp_ChA_degC + rMeltTemp_ChC_degC);
ELSIF (NOT arrTMR_ChA_LatchedFault[6]) THEN
    arrTMR_Mode[6] := 2; (* 1oo1 Critical: Only ChA active *)
    arrTMR_VotedVal[6] := rMeltTemp_ChA_degC;
ELSIF (NOT arrTMR_ChB_LatchedFault[6]) THEN
    arrTMR_Mode[6] := 2; (* 1oo1 Critical: Only ChB active *)
    arrTMR_VotedVal[6] := rMeltTemp_ChB_degC;
ELSIF (NOT arrTMR_ChC_LatchedFault[6]) THEN
    arrTMR_Mode[6] := 2; (* 1oo1 Critical: Only ChC active *)
    arrTMR_VotedVal[6] := rMeltTemp_ChC_degC;
ELSE
    arrTMR_Mode[6] := 3; (* Observer Prediction Fallback Active *)
    arrTMR_VotedVal[6] := rSpMeltTemp_degC;
END_IF;

(* Step 6.5: Bumpless transfer slew-rate limiter during degradation transitions [deg C/scan] *)
IF arrTMR_Mode[6] > 0 THEN
    IF (arrTMR_VotedVal[6] - arrTMR_PrevVal[6]) > 15.0 THEN
        arrTMR_VotedVal[6] := arrTMR_PrevVal[6] + 15.0;
    ELSIF (arrTMR_VotedVal[6] - arrTMR_PrevVal[6]) < -15.0 THEN
        arrTMR_VotedVal[6] := arrTMR_PrevVal[6] - 15.0;
    END_IF;
END_IF;
rVotedMeltTemp_degC := arrTMR_VotedVal[6];

(* --- PHASE 1B: 4-CORNER TIE-BAR TONNAGE BALANCE & PLATEN ECCENTRICITY OBSERVER --- *)
rTieBarMean_kN := 0.25 * (rTieBar1_TopOp_kN + rTieBar2_TopNonOp_kN + rTieBar3_BotOp_kN + rTieBar4_BotNonOp_kN);
rTieBarMaxDev_kN := ABS(rTieBar1_TopOp_kN - rTieBarMean_kN);
IF ABS(rTieBar2_TopNonOp_kN - rTieBarMean_kN) > rTieBarMaxDev_kN THEN
    rTieBarMaxDev_kN := ABS(rTieBar2_TopNonOp_kN - rTieBarMean_kN);
END_IF;
IF ABS(rTieBar3_BotOp_kN - rTieBarMean_kN) > rTieBarMaxDev_kN THEN
    rTieBarMaxDev_kN := ABS(rTieBar3_BotOp_kN - rTieBarMean_kN);
END_IF;
IF ABS(rTieBar4_BotNonOp_kN - rTieBarMean_kN) > rTieBarMaxDev_kN THEN
    rTieBarMaxDev_kN := ABS(rTieBar4_BotNonOp_kN - rTieBarMean_kN);
END_IF;

(* Diagonal twist load & vertical platen bending moment across 3,150 mm tie-bar pitch *)
rTieBarDiagDiff13_kN := (rTieBar1_TopOp_kN + rTieBar4_BotNonOp_kN) - (rTieBar2_TopNonOp_kN + rTieBar3_BotOp_kN);
rTieBarTopBotMoment_kNm := ((rTieBar1_TopOp_kN + rTieBar2_TopNonOp_kN) - (rTieBar3_BotOp_kN + rTieBar4_BotNonOp_kN)) * 1.575;
IF rTieBarMean_kN > 500.0 THEN
    rTieBarEccentricity_pct := (rTieBarMaxDev_kN / rTieBarMean_kN) * 100.0; (* Asymmetry [%] *)
ELSE
    rTieBarEccentricity_pct := 0.0;
END_IF;

(* --- PHASE 1C: HIGH-SPEED PLUNGER KINEMATIC DIFFERENTIATION & >40G ACCELERATION TELEMETRY --- *)
IF rCycleTime_s > 0.00001 THEN
    (* Blend high-bandwidth tachometer with differentiated 2oo3 TMR position [m/s] *)
    rCalcPlungerVel_mps := 0.65 * rPlungerVel_Direct_mps + 0.35 * ((rVotedPlungerPos_mm - rPrevPlungerPos_mm) / (1000.0 * rCycleTime_s));
    (* Blend piezo accelerometer with velocity derivative [m/s2] *)
    rCalcPlungerAccel_mps2 := 0.70 * rPlungerAccel_Sensor_mps2 + 0.30 * ((rCalcPlungerVel_mps - rPrevPlungerVel_mps) / rCycleTime_s);
ELSE
    rCalcPlungerVel_mps := rPlungerVel_Direct_mps;
    rCalcPlungerAccel_mps2 := rPlungerAccel_Sensor_mps2;
END_IF;
rPrevPlungerPos_mm := rVotedPlungerPos_mm;
rPrevPlungerVel_mps := rCalcPlungerVel_mps;
IF ABS(rCalcPlungerAccel_mps2 / 9.80665) > rPeakShotAccel_G THEN
    rPeakShotAccel_G := ABS(rCalcPlungerAccel_mps2 / 9.80665); (* Peak acceleration [G] *)
END_IF;

(* ================================================================================================== *)
(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION & MATRIX INITIALIZATION === *)
(* ================================================================================================== *)

(* Step 2.1: One-shot deterministic initialization of 8x8 A, 8x6 B, 6x8 C, 6x6 D, 8x6 L, MPC & Thermal Gains *)
IF NOT bMatricesInitialized THEN
    (* Discrete State Transition Matrix A [8x8] for Ts = 0.001 s *)
    A_mat[1,1] := 1.00000;
    A_mat[1,2] := 1.00000;
    A_mat[1,3] := 0.00000;
    A_mat[1,4] := 0.00000;
    A_mat[1,5] := 0.00000;
    A_mat[1,6] := 0.00000;
    A_mat[1,7] := 0.00000;
    A_mat[1,8] := 0.00000;
    A_mat[2,1] := -0.00250;
    A_mat[2,2] := 0.94500;
    A_mat[2,3] := 0.01850;
    A_mat[2,4] := -0.01240;
    A_mat[2,5] := 0.00420;
    A_mat[2,6] := 0.00000;
    A_mat[2,7] := -0.00080;
    A_mat[2,8] := 0.00000;
    A_mat[3,1] := 0.00000;
    A_mat[3,2] := -14.20000;
    A_mat[3,3] := 0.96200;
    A_mat[3,4] := 0.04500;
    A_mat[3,5] := 0.08500;
    A_mat[3,6] := 0.00120;
    A_mat[3,7] := 0.00000;
    A_mat[3,8] := 0.00000;
    A_mat[4,1] := 0.00000;
    A_mat[4,2] := 9.85000;
    A_mat[4,3] := 0.02200;
    A_mat[4,4] := 0.93800;
    A_mat[4,5] := 0.00000;
    A_mat[4,6] := 0.00000;
    A_mat[4,7] := 0.00000;
    A_mat[4,8] := 0.00000;
    A_mat[5,1] := 0.00000;
    A_mat[5,2] := -2.45000;
    A_mat[5,3] := 0.01500;
    A_mat[5,4] := 0.00000;
    A_mat[5,5] := 0.99650;
    A_mat[5,6] := 0.00000;
    A_mat[5,7] := 0.00000;
    A_mat[5,8] := 0.00150;
    A_mat[6,1] := 0.00000;
    A_mat[6,2] := 0.00000;
    A_mat[6,3] := 1.85000;
    A_mat[6,4] := 0.00000;
    A_mat[6,5] := 0.00000;
    A_mat[6,6] := 0.98800;
    A_mat[6,7] := 0.00000;
    A_mat[6,8] := -0.45000;
    A_mat[7,1] := 0.00000;
    A_mat[7,2] := -0.35000;
    A_mat[7,3] := 0.00000;
    A_mat[7,4] := 0.00000;
    A_mat[7,5] := 0.00000;
    A_mat[7,6] := 0.00000;
    A_mat[7,7] := 0.97400;
    A_mat[7,8] := 0.01200;
    A_mat[8,1] := 0.00000;
    A_mat[8,2] := 0.01500;
    A_mat[8,3] := 0.00080;
    A_mat[8,4] := 0.00000;
    A_mat[8,5] := 0.00000;
    A_mat[8,6] := 0.00000;
    A_mat[8,7] := -0.00050;
    A_mat[8,8] := 0.99920;

    (* Discrete Input Coupling Matrix B [8x6] *)
    B_mat[1,1] := 0.00000;
    B_mat[1,2] := 0.00000;
    B_mat[1,3] := 0.00000;
    B_mat[1,4] := 0.00000;
    B_mat[1,5] := 0.00000;
    B_mat[1,6] := 0.00000;
    B_mat[2,1] := 0.09500;
    B_mat[2,2] := 0.00250;
    B_mat[2,3] := 0.00000;
    B_mat[2,4] := 0.00000;
    B_mat[2,5] := 0.00000;
    B_mat[2,6] := 0.00000;
    B_mat[3,1] := 1.85000;
    B_mat[3,2] := 4.25000;
    B_mat[3,3] := 0.00000;
    B_mat[3,4] := 0.00000;
    B_mat[3,5] := 0.00000;
    B_mat[3,6] := 0.00000;
    B_mat[4,1] := -0.92000;
    B_mat[4,2] := 0.00000;
    B_mat[4,3] := 0.00000;
    B_mat[4,4] := 0.00000;
    B_mat[4,5] := 0.00000;
    B_mat[4,6] := 0.00000;
    B_mat[5,1] := -0.48000;
    B_mat[5,2] := -0.15000;
    B_mat[5,3] := 0.00000;
    B_mat[5,4] := 0.00000;
    B_mat[5,5] := 0.00000;
    B_mat[5,6] := 0.00000;
    B_mat[6,1] := 0.00000;
    B_mat[6,2] := -0.85000;
    B_mat[6,3] := 12.40000;
    B_mat[6,4] := 0.00000;
    B_mat[6,5] := 0.02500;
    B_mat[6,6] := -0.01800;
    B_mat[7,1] := 0.00000;
    B_mat[7,2] := 0.00000;
    B_mat[7,3] := 0.00000;
    B_mat[7,4] := -0.64000;
    B_mat[7,5] := 0.00000;
    B_mat[7,6] := 0.00000;
    B_mat[8,1] := 0.00000;
    B_mat[8,2] := 0.00000;
    B_mat[8,3] := 0.00000;
    B_mat[8,4] := 0.00000;
    B_mat[8,5] := 0.00480;
    B_mat[8,6] := -0.00720;

    (* Discrete Output Observation Matrix C [6x8] *)
    C_mat[1,1] := 1.00000;
    C_mat[1,2] := 0.00000;
    C_mat[1,3] := 0.00000;
    C_mat[1,4] := 0.00000;
    C_mat[1,5] := 0.00000;
    C_mat[1,6] := 0.00000;
    C_mat[1,7] := 0.00000;
    C_mat[1,8] := 0.00000;
    C_mat[2,1] := 0.00000;
    C_mat[2,2] := 1.00000;
    C_mat[2,3] := 0.00000;
    C_mat[2,4] := 0.00000;
    C_mat[2,5] := 0.00000;
    C_mat[2,6] := 0.00000;
    C_mat[2,7] := 0.00000;
    C_mat[2,8] := 0.00000;
    C_mat[3,1] := 0.00000;
    C_mat[3,2] := 0.00000;
    C_mat[3,3] := 1.00000;
    C_mat[3,4] := 0.00000;
    C_mat[3,5] := 0.00000;
    C_mat[3,6] := 0.00000;
    C_mat[3,7] := 0.00000;
    C_mat[3,8] := 0.00000;
    C_mat[4,1] := 0.00000;
    C_mat[4,2] := 0.00000;
    C_mat[4,3] := 0.00000;
    C_mat[4,4] := 0.00000;
    C_mat[4,5] := 0.00000;
    C_mat[4,6] := 1.00000;
    C_mat[4,7] := 0.00000;
    C_mat[4,8] := 0.00000;
    C_mat[5,1] := 0.00000;
    C_mat[5,2] := 0.00000;
    C_mat[5,3] := 0.00000;
    C_mat[5,4] := 0.00000;
    C_mat[5,5] := 0.00000;
    C_mat[5,6] := 0.00000;
    C_mat[5,7] := 1.00000;
    C_mat[5,8] := 0.00000;
    C_mat[6,1] := 0.00000;
    C_mat[6,2] := 0.00000;
    C_mat[6,3] := 0.00000;
    C_mat[6,4] := 0.00000;
    C_mat[6,5] := 0.00000;
    C_mat[6,6] := 0.00000;
    C_mat[6,7] := 0.00000;
    C_mat[6,8] := 1.00000;

    (* Discrete Feedthrough Matrix D [6x6] *)
    D_mat[1,1] := 0.00000;
    D_mat[1,2] := 0.00000;
    D_mat[1,3] := 0.00000;
    D_mat[1,4] := 0.00000;
    D_mat[1,5] := 0.00000;
    D_mat[1,6] := 0.00000;
    D_mat[2,1] := 0.00200;
    D_mat[2,2] := 0.00000;
    D_mat[2,3] := 0.00000;
    D_mat[2,4] := 0.00000;
    D_mat[2,5] := 0.00000;
    D_mat[2,6] := 0.00000;
    D_mat[3,1] := 0.01500;
    D_mat[3,2] := 0.04200;
    D_mat[3,3] := 0.00000;
    D_mat[3,4] := 0.00000;
    D_mat[3,5] := 0.00000;
    D_mat[3,6] := 0.00000;
    D_mat[4,1] := 0.00000;
    D_mat[4,2] := 0.00000;
    D_mat[4,3] := 0.12000;
    D_mat[4,4] := 0.00000;
    D_mat[4,5] := 0.00000;
    D_mat[4,6] := 0.00000;
    D_mat[5,1] := 0.00000;
    D_mat[5,2] := 0.00000;
    D_mat[5,3] := 0.00000;
    D_mat[5,4] := -0.01200;
    D_mat[5,5] := 0.00000;
    D_mat[5,6] := 0.00000;
    D_mat[6,1] := 0.00000;
    D_mat[6,2] := 0.00000;
    D_mat[6,3] := 0.00000;
    D_mat[6,4] := 0.00000;
    D_mat[6,5] := 0.00050;
    D_mat[6,6] := -0.00080;

    (* Steady-State Kalman Observer Gain Matrix L [8x6] *)
    L_obs[1,1] := 0.48000;
    L_obs[1,2] := 0.04500;
    L_obs[1,3] := 0.00000;
    L_obs[1,4] := 0.00000;
    L_obs[1,5] := 0.00000;
    L_obs[1,6] := 0.00000;
    L_obs[2,1] := 0.12000;
    L_obs[2,2] := 0.52000;
    L_obs[2,3] := 0.01400;
    L_obs[2,4] := 0.00000;
    L_obs[2,5] := 0.00000;
    L_obs[2,6] := 0.00000;
    L_obs[3,1] := 0.00000;
    L_obs[3,2] := -0.08500;
    L_obs[3,3] := 0.46000;
    L_obs[3,4] := 0.00200;
    L_obs[3,5] := 0.00000;
    L_obs[3,6] := 0.00000;
    L_obs[4,1] := 0.00000;
    L_obs[4,2] := 0.06400;
    L_obs[4,3] := 0.11000;
    L_obs[4,4] := 0.00000;
    L_obs[4,5] := 0.00000;
    L_obs[4,6] := 0.00000;
    L_obs[5,1] := 0.00000;
    L_obs[5,2] := -0.02500;
    L_obs[5,3] := 0.18500;
    L_obs[5,4] := 0.00000;
    L_obs[5,5] := 0.00000;
    L_obs[5,6] := 0.00000;
    L_obs[6,1] := 0.00000;
    L_obs[6,2] := 0.00000;
    L_obs[6,3] := 0.04500;
    L_obs[6,4] := 0.44000;
    L_obs[6,5] := 0.00000;
    L_obs[6,6] := -0.01500;
    L_obs[7,1] := 0.00000;
    L_obs[7,2] := -0.01200;
    L_obs[7,3] := 0.00000;
    L_obs[7,4] := 0.00000;
    L_obs[7,5] := 0.49000;
    L_obs[7,6] := 0.00000;
    L_obs[8,1] := 0.00000;
    L_obs[8,2] := 0.00000;
    L_obs[8,3] := 0.00000;
    L_obs[8,4] := 0.00000;
    L_obs[8,5] := 0.00000;
    L_obs[8,6] := 0.38000;

    (* Receding-Horizon MPC Cost Weights Q, P, R, Rd & Actuator Box/Slew Limits *)
    Q_mpc[1] := 18.000; P_mpc[1] := 45.000;
    Q_mpc[2] := 220.000; P_mpc[2] := 540.000;
    Q_mpc[3] := 12.500; P_mpc[3] := 32.000;
    Q_mpc[4] := 4.000; P_mpc[4] := 10.000;
    Q_mpc[5] := 1.500; P_mpc[5] := 4.000;
    Q_mpc[6] := 0.850; P_mpc[6] := 2.200;
    Q_mpc[7] := 35.000; P_mpc[7] := 85.000;
    Q_mpc[8] := 65.000; P_mpc[8] := 160.000;
    R_mpc[1] := 0.450; Rd_mpc[1] := 1.800;
    U_min_box[1] := -100.00; U_max_box[1] := 100.00; dU_slew_max[1] := 25.00;
    R_mpc[2] := 0.650; Rd_mpc[2] := 2.400;
    U_min_box[2] := 0.00; U_max_box[2] := 100.00; dU_slew_max[2] := 18.00;
    R_mpc[3] := 0.800; Rd_mpc[3] := 3.200;
    U_min_box[3] := 0.00; U_max_box[3] := 100.00; dU_slew_max[3] := 12.00;
    R_mpc[4] := 0.350; Rd_mpc[4] := 1.200;
    U_min_box[4] := 0.00; U_max_box[4] := 100.00; dU_slew_max[4] := 20.00;
    R_mpc[5] := 0.250; Rd_mpc[5] := 0.900;
    U_min_box[5] := 0.00; U_max_box[5] := 180.00; dU_slew_max[5] := 15.00;
    R_mpc[6] := 0.250; Rd_mpc[6] := 0.900;
    U_min_box[6] := 0.00; U_max_box[6] := 240.00; dU_slew_max[6] := 15.00;

    (* 24-Zone Oil (1..12) and Pressurized Water (13..24) Die Thermal PID Gains *)
    arrZoneKp[1] := 4.25; arrZoneKi[1] := 0.38; arrZoneKd[1] := 1.15; (* Hot Oil Zone 1 [%/deg C] *)
    arrZoneKp[2] := 4.25; arrZoneKi[2] := 0.38; arrZoneKd[2] := 1.15; (* Hot Oil Zone 2 [%/deg C] *)
    arrZoneKp[3] := 4.25; arrZoneKi[3] := 0.38; arrZoneKd[3] := 1.15; (* Hot Oil Zone 3 [%/deg C] *)
    arrZoneKp[4] := 4.25; arrZoneKi[4] := 0.38; arrZoneKd[4] := 1.15; (* Hot Oil Zone 4 [%/deg C] *)
    arrZoneKp[5] := 4.25; arrZoneKi[5] := 0.38; arrZoneKd[5] := 1.15; (* Hot Oil Zone 5 [%/deg C] *)
    arrZoneKp[6] := 4.25; arrZoneKi[6] := 0.38; arrZoneKd[6] := 1.15; (* Hot Oil Zone 6 [%/deg C] *)
    arrZoneKp[7] := 4.25; arrZoneKi[7] := 0.38; arrZoneKd[7] := 1.15; (* Hot Oil Zone 7 [%/deg C] *)
    arrZoneKp[8] := 4.25; arrZoneKi[8] := 0.38; arrZoneKd[8] := 1.15; (* Hot Oil Zone 8 [%/deg C] *)
    arrZoneKp[9] := 4.25; arrZoneKi[9] := 0.38; arrZoneKd[9] := 1.15; (* Hot Oil Zone 9 [%/deg C] *)
    arrZoneKp[10] := 4.25; arrZoneKi[10] := 0.38; arrZoneKd[10] := 1.15; (* Hot Oil Zone 10 [%/deg C] *)
    arrZoneKp[11] := 4.25; arrZoneKi[11] := 0.38; arrZoneKd[11] := 1.15; (* Hot Oil Zone 11 [%/deg C] *)
    arrZoneKp[12] := 4.25; arrZoneKi[12] := 0.38; arrZoneKd[12] := 1.15; (* Hot Oil Zone 12 [%/deg C] *)
    arrZoneKp[13] := 6.80; arrZoneKi[13] := 0.62; arrZoneKd[13] := 1.45; (* Water Spot-Cool Zone 13 [%/deg C] *)
    arrZoneKp[14] := 6.80; arrZoneKi[14] := 0.62; arrZoneKd[14] := 1.45; (* Water Spot-Cool Zone 14 [%/deg C] *)
    arrZoneKp[15] := 6.80; arrZoneKi[15] := 0.62; arrZoneKd[15] := 1.45; (* Water Spot-Cool Zone 15 [%/deg C] *)
    arrZoneKp[16] := 6.80; arrZoneKi[16] := 0.62; arrZoneKd[16] := 1.45; (* Water Spot-Cool Zone 16 [%/deg C] *)
    arrZoneKp[17] := 6.80; arrZoneKi[17] := 0.62; arrZoneKd[17] := 1.45; (* Water Spot-Cool Zone 17 [%/deg C] *)
    arrZoneKp[18] := 6.80; arrZoneKi[18] := 0.62; arrZoneKd[18] := 1.45; (* Water Spot-Cool Zone 18 [%/deg C] *)
    arrZoneKp[19] := 6.80; arrZoneKi[19] := 0.62; arrZoneKd[19] := 1.45; (* Water Spot-Cool Zone 19 [%/deg C] *)
    arrZoneKp[20] := 6.80; arrZoneKi[20] := 0.62; arrZoneKd[20] := 1.45; (* Water Spot-Cool Zone 20 [%/deg C] *)
    arrZoneKp[21] := 6.80; arrZoneKi[21] := 0.62; arrZoneKd[21] := 1.45; (* Water Spot-Cool Zone 21 [%/deg C] *)
    arrZoneKp[22] := 6.80; arrZoneKi[22] := 0.62; arrZoneKd[22] := 1.45; (* Water Spot-Cool Zone 22 [%/deg C] *)
    arrZoneKp[23] := 6.80; arrZoneKi[23] := 0.62; arrZoneKd[23] := 1.45; (* Water Spot-Cool Zone 23 [%/deg C] *)
    arrZoneKp[24] := 6.80; arrZoneKi[24] := 0.62; arrZoneKd[24] := 1.45; (* Water Spot-Cool Zone 24 [%/deg C] *)

    (* ANSI/ISA-18.2 16-Channel Alarm Trip Thresholds, Deadbands & Debounce Delays [ms] *)
    (* PV 1: Clamping Force [kN] *)
    arrISA_HH_Limit[1] := 49500.00; arrISA_H_Limit[1] := 47500.00; arrISA_L_Limit[1] := 40500.00; arrISA_LL_Limit[1] := 38000.00;
    arrISA_Deadband[1] := 250.00; arrISA_OnDelay_ms[1] := 50.0;
    (* PV 2: Tie-Bar Eccentricity [%] *)
    arrISA_HH_Limit[2] := 12.00; arrISA_H_Limit[2] := 8.50; arrISA_L_Limit[2] := -1.00; arrISA_LL_Limit[2] := -5.00;
    arrISA_Deadband[2] := 0.50; arrISA_OnDelay_ms[2] := 100.0;
    (* PV 3: Plunger Fast Shot Vel [m/s] *)
    arrISA_HH_Limit[3] := 11.20; arrISA_H_Limit[3] := 10.50; arrISA_L_Limit[3] := 7.50; arrISA_LL_Limit[3] := 6.00;
    arrISA_Deadband[3] := 0.20; arrISA_OnDelay_ms[3] := 10.0;
    (* PV 4: Shot Intensifier Press [bar] *)
    arrISA_HH_Limit[4] := 1320.00; arrISA_H_Limit[4] := 1260.00; arrISA_L_Limit[4] := 980.00; arrISA_LL_Limit[4] := 850.00;
    arrISA_Deadband[4] := 15.00; arrISA_OnDelay_ms[4] := 20.0;
    (* PV 5: Cavity Vacuum Pressure [mbar] *)
    arrISA_HH_Limit[5] := 55.00; arrISA_H_Limit[5] := 35.00; arrISA_L_Limit[5] := -1.00; arrISA_LL_Limit[5] := -5.00;
    arrISA_Deadband[5] := 2.00; arrISA_OnDelay_ms[5] := 30.0;
    (* PV 6: Accumulator N2 Press [bar] *)
    arrISA_HH_Limit[6] := 365.00; arrISA_H_Limit[6] := 345.00; arrISA_L_Limit[6] := 245.00; arrISA_LL_Limit[6] := 210.00;
    arrISA_Deadband[6] := 5.00; arrISA_OnDelay_ms[6] := 100.0;
    (* PV 7: Aluminum Melt Temp [deg C] *)
    arrISA_HH_Limit[7] := 735.00; arrISA_H_Limit[7] := 710.00; arrISA_L_Limit[7] := 640.00; arrISA_LL_Limit[7] := 615.00;
    arrISA_Deadband[7] := 4.00; arrISA_OnDelay_ms[7] := 500.0;
    (* PV 8: Hydraulic Oil Temp [deg C] *)
    arrISA_HH_Limit[8] := 62.00; arrISA_H_Limit[8] := 55.00; arrISA_L_Limit[8] := 22.00; arrISA_LL_Limit[8] := 15.00;
    arrISA_Deadband[8] := 1.50; arrISA_OnDelay_ms[8] := 1000.0;
    (* PV 9: HPU Main Line Press [bar] *)
    arrISA_HH_Limit[9] := 265.00; arrISA_H_Limit[9] := 245.00; arrISA_L_Limit[9] := 160.00; arrISA_LL_Limit[9] := 135.00;
    arrISA_Deadband[9] := 4.00; arrISA_OnDelay_ms[9] := 100.0;
    (* PV 10: Biscuit Thickness [mm] *)
    arrISA_HH_Limit[10] := 55.00; arrISA_H_Limit[10] := 46.00; arrISA_L_Limit[10] := 28.00; arrISA_LL_Limit[10] := 20.00;
    arrISA_Deadband[10] := 1.00; arrISA_OnDelay_ms[10] := 50.0;
    (* PV 11: Hot Oil Manifold Mean [deg C] *)
    arrISA_HH_Limit[11] := 315.00; arrISA_H_Limit[11] := 295.00; arrISA_L_Limit[11] := 165.00; arrISA_LL_Limit[11] := 135.00;
    arrISA_Deadband[11] := 3.00; arrISA_OnDelay_ms[11] := 500.0;
    (* PV 12: Water Manifold Mean [deg C] *)
    arrISA_HH_Limit[12] := 155.00; arrISA_H_Limit[12] := 140.00; arrISA_L_Limit[12] := 45.00; arrISA_LL_Limit[12] := 30.00;
    arrISA_Deadband[12] := 2.50; arrISA_OnDelay_ms[12] := 500.0;
    (* PV 13: Shot Rod Back Pressure [bar] *)
    arrISA_HH_Limit[13] := 185.00; arrISA_H_Limit[13] := 160.00; arrISA_L_Limit[13] := 2.00; arrISA_LL_Limit[13] := -5.00;
    arrISA_Deadband[13] := 3.00; arrISA_OnDelay_ms[13] := 40.0;
    (* PV 14: Peak Shot Acceleration [G] *)
    arrISA_HH_Limit[14] := 58.00; arrISA_H_Limit[14] := 52.00; arrISA_L_Limit[14] := 28.00; arrISA_LL_Limit[14] := 20.00;
    arrISA_Deadband[14] := 1.00; arrISA_OnDelay_ms[14] := 10.0;
    (* PV 15: Observer Innovation Norm [-] *)
    arrISA_HH_Limit[15] := 45.00; arrISA_H_Limit[15] := 25.00; arrISA_L_Limit[15] := -1.00; arrISA_LL_Limit[15] := -5.00;
    arrISA_Deadband[15] := 1.50; arrISA_OnDelay_ms[15] := 150.0;
    (* PV 16: Shot-to-Shot Cycle Time [s] *)
    arrISA_HH_Limit[16] := 135.00; arrISA_H_Limit[16] := 118.00; arrISA_L_Limit[16] := 45.00; arrISA_LL_Limit[16] := 35.00;
    arrISA_Deadband[16] := 2.00; arrISA_OnDelay_ms[16] := 500.0;

    bMatricesInitialized := TRUE;
END_IF;

(* Step 2.2: Assemble Physical Measurement Vector y_meas[1..6] & Active Control Vector u_curr[1..6] *)
y_meas[1] := rVotedPlungerPos_mm - rSpVPTransferPos_mm; (* Plunger position relative to V/P transfer [mm] *)
y_meas[2] := rCalcPlungerVel_mps;                     (* Plunger velocity [m/s] *)
y_meas[3] := rVotedShotPress_bar;                     (* Shot/intensifier chamber pressure [bar] *)
y_meas[4] := rVotedClampForce_kN - rSpClampForce_kN;  (* Clamping force tracking deviation [kN] *)
y_meas[5] := rVotedMoldVacuum_mbar;                   (* Cavity residual vacuum [mbar] *)
y_meas[6] := rHotOilMeanTemp_degC - 220.0;            (* Die surface bulk thermal deviation [deg C] *)

u_curr[1] := rCmdShotServoValve_pct;
u_curr[2] := rCmdIntensifierValve_pct;
u_curr[3] := rCmdClampPumpFlow_pct;
u_curr[4] := rCmdVacPropValve_pct;
u_curr[5] := MAX(0.0, rTotalDieThermalLoad_kW);
u_curr[6] := ABS(MIN(0.0, rTotalDieThermalLoad_kW));

(* Step 2.3: Fully Unrolled Output Prediction y_hat[k] = C * x_hat[k] + D * u_curr[k] *)
y_hat[1] := (C_mat[1,1] * x_hat[1]) + (C_mat[1,2] * x_hat[2]) + (C_mat[1,3] * x_hat[3]) + (C_mat[1,4] * x_hat[4]) + (C_mat[1,5] * x_hat[5]) + (C_mat[1,6] * x_hat[6]) + (C_mat[1,7] * x_hat[7]) + (C_mat[1,8] * x_hat[8])
          + (D_mat[1,1] * u_curr[1]) + (D_mat[1,2] * u_curr[2]) + (D_mat[1,3] * u_curr[3]) + (D_mat[1,4] * u_curr[4]) + (D_mat[1,5] * u_curr[5]) + (D_mat[1,6] * u_curr[6]);
y_hat[2] := (C_mat[2,1] * x_hat[1]) + (C_mat[2,2] * x_hat[2]) + (C_mat[2,3] * x_hat[3]) + (C_mat[2,4] * x_hat[4]) + (C_mat[2,5] * x_hat[5]) + (C_mat[2,6] * x_hat[6]) + (C_mat[2,7] * x_hat[7]) + (C_mat[2,8] * x_hat[8])
          + (D_mat[2,1] * u_curr[1]) + (D_mat[2,2] * u_curr[2]) + (D_mat[2,3] * u_curr[3]) + (D_mat[2,4] * u_curr[4]) + (D_mat[2,5] * u_curr[5]) + (D_mat[2,6] * u_curr[6]);
y_hat[3] := (C_mat[3,1] * x_hat[1]) + (C_mat[3,2] * x_hat[2]) + (C_mat[3,3] * x_hat[3]) + (C_mat[3,4] * x_hat[4]) + (C_mat[3,5] * x_hat[5]) + (C_mat[3,6] * x_hat[6]) + (C_mat[3,7] * x_hat[7]) + (C_mat[3,8] * x_hat[8])
          + (D_mat[3,1] * u_curr[1]) + (D_mat[3,2] * u_curr[2]) + (D_mat[3,3] * u_curr[3]) + (D_mat[3,4] * u_curr[4]) + (D_mat[3,5] * u_curr[5]) + (D_mat[3,6] * u_curr[6]);
y_hat[4] := (C_mat[4,1] * x_hat[1]) + (C_mat[4,2] * x_hat[2]) + (C_mat[4,3] * x_hat[3]) + (C_mat[4,4] * x_hat[4]) + (C_mat[4,5] * x_hat[5]) + (C_mat[4,6] * x_hat[6]) + (C_mat[4,7] * x_hat[7]) + (C_mat[4,8] * x_hat[8])
          + (D_mat[4,1] * u_curr[1]) + (D_mat[4,2] * u_curr[2]) + (D_mat[4,3] * u_curr[3]) + (D_mat[4,4] * u_curr[4]) + (D_mat[4,5] * u_curr[5]) + (D_mat[4,6] * u_curr[6]);
y_hat[5] := (C_mat[5,1] * x_hat[1]) + (C_mat[5,2] * x_hat[2]) + (C_mat[5,3] * x_hat[3]) + (C_mat[5,4] * x_hat[4]) + (C_mat[5,5] * x_hat[5]) + (C_mat[5,6] * x_hat[6]) + (C_mat[5,7] * x_hat[7]) + (C_mat[5,8] * x_hat[8])
          + (D_mat[5,1] * u_curr[1]) + (D_mat[5,2] * u_curr[2]) + (D_mat[5,3] * u_curr[3]) + (D_mat[5,4] * u_curr[4]) + (D_mat[5,5] * u_curr[5]) + (D_mat[5,6] * u_curr[6]);
y_hat[6] := (C_mat[6,1] * x_hat[1]) + (C_mat[6,2] * x_hat[2]) + (C_mat[6,3] * x_hat[3]) + (C_mat[6,4] * x_hat[4]) + (C_mat[6,5] * x_hat[5]) + (C_mat[6,6] * x_hat[6]) + (C_mat[6,7] * x_hat[7]) + (C_mat[6,8] * x_hat[8])
          + (D_mat[6,1] * u_curr[1]) + (D_mat[6,2] * u_curr[2]) + (D_mat[6,3] * u_curr[3]) + (D_mat[6,4] * u_curr[4]) + (D_mat[6,5] * u_curr[5]) + (D_mat[6,6] * u_curr[6]);

(* Step 2.4: Innovation Residual Vector e[k] = y_meas[k] - y_hat[k] and Euclidean Norm *)
y_innov[1] := y_meas[1] - y_hat[1];
y_innov[2] := y_meas[2] - y_hat[2];
y_innov[3] := y_meas[3] - y_hat[3];
y_innov[4] := y_meas[4] - y_hat[4];
y_innov[5] := y_meas[5] - y_hat[5];
y_innov[6] := y_meas[6] - y_hat[6];
rInnovNorm := SQRT((y_innov[1]*y_innov[1]*0.01) + (y_innov[2]*y_innov[2]*4.0) + (y_innov[3]*y_innov[3]*0.002) + (y_innov[4]*y_innov[4]*0.0001) + (y_innov[5]*y_innov[5]*0.05) + (y_innov[6]*y_innov[6]*0.2));

(* Step 2.5: Fully Unrolled State Propagation x_next = A*x_hat + B*u_curr + L*y_innov *)
x_next[1] := (A_mat[1,1] * x_hat[1]) + (A_mat[1,2] * x_hat[2]) + (A_mat[1,3] * x_hat[3]) + (A_mat[1,4] * x_hat[4]) + (A_mat[1,5] * x_hat[5]) + (A_mat[1,6] * x_hat[6]) + (A_mat[1,7] * x_hat[7]) + (A_mat[1,8] * x_hat[8])
           + (B_mat[1,1] * u_curr[1]) + (B_mat[1,2] * u_curr[2]) + (B_mat[1,3] * u_curr[3]) + (B_mat[1,4] * u_curr[4]) + (B_mat[1,5] * u_curr[5]) + (B_mat[1,6] * u_curr[6])
           + (L_obs[1,1] * y_innov[1]) + (L_obs[1,2] * y_innov[2]) + (L_obs[1,3] * y_innov[3]) + (L_obs[1,4] * y_innov[4]) + (L_obs[1,5] * y_innov[5]) + (L_obs[1,6] * y_innov[6]);
x_next[2] := (A_mat[2,1] * x_hat[1]) + (A_mat[2,2] * x_hat[2]) + (A_mat[2,3] * x_hat[3]) + (A_mat[2,4] * x_hat[4]) + (A_mat[2,5] * x_hat[5]) + (A_mat[2,6] * x_hat[6]) + (A_mat[2,7] * x_hat[7]) + (A_mat[2,8] * x_hat[8])
           + (B_mat[2,1] * u_curr[1]) + (B_mat[2,2] * u_curr[2]) + (B_mat[2,3] * u_curr[3]) + (B_mat[2,4] * u_curr[4]) + (B_mat[2,5] * u_curr[5]) + (B_mat[2,6] * u_curr[6])
           + (L_obs[2,1] * y_innov[1]) + (L_obs[2,2] * y_innov[2]) + (L_obs[2,3] * y_innov[3]) + (L_obs[2,4] * y_innov[4]) + (L_obs[2,5] * y_innov[5]) + (L_obs[2,6] * y_innov[6]);
x_next[3] := (A_mat[3,1] * x_hat[1]) + (A_mat[3,2] * x_hat[2]) + (A_mat[3,3] * x_hat[3]) + (A_mat[3,4] * x_hat[4]) + (A_mat[3,5] * x_hat[5]) + (A_mat[3,6] * x_hat[6]) + (A_mat[3,7] * x_hat[7]) + (A_mat[3,8] * x_hat[8])
           + (B_mat[3,1] * u_curr[1]) + (B_mat[3,2] * u_curr[2]) + (B_mat[3,3] * u_curr[3]) + (B_mat[3,4] * u_curr[4]) + (B_mat[3,5] * u_curr[5]) + (B_mat[3,6] * u_curr[6])
           + (L_obs[3,1] * y_innov[1]) + (L_obs[3,2] * y_innov[2]) + (L_obs[3,3] * y_innov[3]) + (L_obs[3,4] * y_innov[4]) + (L_obs[3,5] * y_innov[5]) + (L_obs[3,6] * y_innov[6]);
x_next[4] := (A_mat[4,1] * x_hat[1]) + (A_mat[4,2] * x_hat[2]) + (A_mat[4,3] * x_hat[3]) + (A_mat[4,4] * x_hat[4]) + (A_mat[4,5] * x_hat[5]) + (A_mat[4,6] * x_hat[6]) + (A_mat[4,7] * x_hat[7]) + (A_mat[4,8] * x_hat[8])
           + (B_mat[4,1] * u_curr[1]) + (B_mat[4,2] * u_curr[2]) + (B_mat[4,3] * u_curr[3]) + (B_mat[4,4] * u_curr[4]) + (B_mat[4,5] * u_curr[5]) + (B_mat[4,6] * u_curr[6])
           + (L_obs[4,1] * y_innov[1]) + (L_obs[4,2] * y_innov[2]) + (L_obs[4,3] * y_innov[3]) + (L_obs[4,4] * y_innov[4]) + (L_obs[4,5] * y_innov[5]) + (L_obs[4,6] * y_innov[6]);
x_next[5] := (A_mat[5,1] * x_hat[1]) + (A_mat[5,2] * x_hat[2]) + (A_mat[5,3] * x_hat[3]) + (A_mat[5,4] * x_hat[4]) + (A_mat[5,5] * x_hat[5]) + (A_mat[5,6] * x_hat[6]) + (A_mat[5,7] * x_hat[7]) + (A_mat[5,8] * x_hat[8])
           + (B_mat[5,1] * u_curr[1]) + (B_mat[5,2] * u_curr[2]) + (B_mat[5,3] * u_curr[3]) + (B_mat[5,4] * u_curr[4]) + (B_mat[5,5] * u_curr[5]) + (B_mat[5,6] * u_curr[6])
           + (L_obs[5,1] * y_innov[1]) + (L_obs[5,2] * y_innov[2]) + (L_obs[5,3] * y_innov[3]) + (L_obs[5,4] * y_innov[4]) + (L_obs[5,5] * y_innov[5]) + (L_obs[5,6] * y_innov[6]);
x_next[6] := (A_mat[6,1] * x_hat[1]) + (A_mat[6,2] * x_hat[2]) + (A_mat[6,3] * x_hat[3]) + (A_mat[6,4] * x_hat[4]) + (A_mat[6,5] * x_hat[5]) + (A_mat[6,6] * x_hat[6]) + (A_mat[6,7] * x_hat[7]) + (A_mat[6,8] * x_hat[8])
           + (B_mat[6,1] * u_curr[1]) + (B_mat[6,2] * u_curr[2]) + (B_mat[6,3] * u_curr[3]) + (B_mat[6,4] * u_curr[4]) + (B_mat[6,5] * u_curr[5]) + (B_mat[6,6] * u_curr[6])
           + (L_obs[6,1] * y_innov[1]) + (L_obs[6,2] * y_innov[2]) + (L_obs[6,3] * y_innov[3]) + (L_obs[6,4] * y_innov[4]) + (L_obs[6,5] * y_innov[5]) + (L_obs[6,6] * y_innov[6]);
x_next[7] := (A_mat[7,1] * x_hat[1]) + (A_mat[7,2] * x_hat[2]) + (A_mat[7,3] * x_hat[3]) + (A_mat[7,4] * x_hat[4]) + (A_mat[7,5] * x_hat[5]) + (A_mat[7,6] * x_hat[6]) + (A_mat[7,7] * x_hat[7]) + (A_mat[7,8] * x_hat[8])
           + (B_mat[7,1] * u_curr[1]) + (B_mat[7,2] * u_curr[2]) + (B_mat[7,3] * u_curr[3]) + (B_mat[7,4] * u_curr[4]) + (B_mat[7,5] * u_curr[5]) + (B_mat[7,6] * u_curr[6])
           + (L_obs[7,1] * y_innov[1]) + (L_obs[7,2] * y_innov[2]) + (L_obs[7,3] * y_innov[3]) + (L_obs[7,4] * y_innov[4]) + (L_obs[7,5] * y_innov[5]) + (L_obs[7,6] * y_innov[6]);
x_next[8] := (A_mat[8,1] * x_hat[1]) + (A_mat[8,2] * x_hat[2]) + (A_mat[8,3] * x_hat[3]) + (A_mat[8,4] * x_hat[4]) + (A_mat[8,5] * x_hat[5]) + (A_mat[8,6] * x_hat[6]) + (A_mat[8,7] * x_hat[7]) + (A_mat[8,8] * x_hat[8])
           + (B_mat[8,1] * u_curr[1]) + (B_mat[8,2] * u_curr[2]) + (B_mat[8,3] * u_curr[3]) + (B_mat[8,4] * u_curr[4]) + (B_mat[8,5] * u_curr[5]) + (B_mat[8,6] * u_curr[6])
           + (L_obs[8,1] * y_innov[1]) + (L_obs[8,2] * y_innov[2]) + (L_obs[8,3] * y_innov[3]) + (L_obs[8,4] * y_innov[4]) + (L_obs[8,5] * y_innov[5]) + (L_obs[8,6] * y_innov[6]);

(* Step 2.6: Nonlinear Cyber-Physical Orifice, Polytropic Gas & Vacuum Conductance Corrections *)
(* Hydraulic orifice square-root pressure drop compensation for fast-shot >40G surge [m/s] *)
IF (rVotedAccumPress_bar - rShotRodBackPress_bar) > 5.0 THEN
    x_next[2] := x_next[2] + (0.0018 * (u_curr[1] / 100.0) * SQRT(rVotedAccumPress_bar - rShotRodBackPress_bar));
END_IF;
(* Polytropic nitrogen gas accumulator adiabatic pressure correction (gamma = 1.40) *)
IF rAccumGasTemp_degC > -50.0 THEN
    x_next[5] := x_next[5] * (1.0 + 0.00015 * (rAccumGasTemp_degC - 35.0));
END_IF;
(* Molecular-to-viscous vacuum conductance transition below 30 mbar [mbar] *)
IF x_next[7] < 0.5 THEN
    x_next[7] := 0.5;
ELSIF x_next[7] > 1050.0 THEN
    x_next[7] := 1050.0;
END_IF;

(* Commit propagated observer state x_hat[k+1] *)
x_hat[1] := x_next[1];
x_hat[2] := x_next[2];
x_hat[3] := x_next[3];
x_hat[4] := x_next[4];
x_hat[5] := x_next[5];
x_hat[6] := x_next[6];
x_hat[7] := x_next[7];
x_hat[8] := x_next[8];

(* ================================================================================================== *)
(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) & 24-ZONE DIE THERMAL REGULATION         === *)
(* ================================================================================================== *)

(* Step 3.1: Dynamic Stage-Scheduled State Reference Vector x_ref[1..8] & 3-Stage Shot Profile *)
x_ref[1] := 0.0; (* Target position tracking error [mm] *)
x_ref[4] := 15.0; (* Nominal rod counter-pressure [bar] *)
x_ref[5] := 310.0; (* Nominal N2 accumulator charge [bar] *)
x_ref[6] := 0.0; (* Target clamping tonnage error [kN] *)
x_ref[8] := 0.0; (* Target die thermal deviation [deg C] *)

IF (iPackML_State = 6) AND (iDieCastSubState = 8) THEN
    (* Stage 1: Slow Pour / Shot Sleeve Fill S-Curve Velocity Profile [m/s] *)
    rSlowShotTargetVel_mps := rSlowShotTargetVel_mps + MIN(0.025, MAX(-0.025, rSpSlowShotVel_mps - rSlowShotTargetVel_mps));
    x_ref[2] := rSlowShotTargetVel_mps;
    x_ref[3] := 45.0; (* Sleeve fill hydraulic driving pressure [bar] *)
    x_ref[7] := rSpCavityVacuum_mbar;
ELSIF (iPackML_State = 6) AND (iDieCastSubState = 9) THEN
    (* Stage 2: Fast Shot Cavity Fill (>40G / 450 m/s2 servo acceleration up to 10.0 m/s) *)
    rFastShotTargetVel_mps := rFastShotTargetVel_mps + MIN(rSpFastShotAccel_mps2 * rCycleTime_s, MAX(-rSpFastShotAccel_mps2 * rCycleTime_s, rSpFastShotVel_mps - rFastShotTargetVel_mps));
    x_ref[2] := rFastShotTargetVel_mps;
    x_ref[3] := 240.0; (* Fast-shot dynamic flow pressure [bar] *)
    x_ref[7] := 18.0; (* Deep vacuum hold during cavity fill [mbar] *)
ELSIF (iPackML_State = 6) AND (iDieCastSubState = 10) THEN
    (* Stage 3: V/P Switchover & Hydraulic Intensification Pressure Squeeze (1,200 bar) *)
    x_ref[2] := 0.0; (* Plunger cushioned to solidification stall [m/s] *)
    x_ref[3] := rSpIntensPress_bar; (* 1,150..1,200 bar squeeze target [bar] *)
    x_ref[7] := 25.0;
ELSIF (iPackML_State = 6) AND (iDieCastSubState = 11) THEN
    (* Solidification Hold & Thermal Extraction *)
    x_ref[2] := 0.0;
    x_ref[3] := rSpIntensPress_bar;
    x_ref[7] := 1013.25;
ELSE
    rSlowShotTargetVel_mps := 0.0;
    rFastShotTargetVel_mps := 0.0;
    x_ref[2] := 0.0;
    x_ref[3] := 10.0;
    x_ref[7] := 1013.25;
END_IF;

(* Step 3.2: Receding-Horizon Warm-Start Shift across N=8 Horizon Steps *)
U_seq[0,1] := U_seq[1,1];
U_seq[0,2] := U_seq[1,2];
U_seq[0,3] := U_seq[1,3];
U_seq[0,4] := U_seq[1,4];
U_seq[0,5] := U_seq[1,5];
U_seq[0,6] := U_seq[1,6];
U_seq[1,1] := U_seq[2,1];
U_seq[1,2] := U_seq[2,2];
U_seq[1,3] := U_seq[2,3];
U_seq[1,4] := U_seq[2,4];
U_seq[1,5] := U_seq[2,5];
U_seq[1,6] := U_seq[2,6];
U_seq[2,1] := U_seq[3,1];
U_seq[2,2] := U_seq[3,2];
U_seq[2,3] := U_seq[3,3];
U_seq[2,4] := U_seq[3,4];
U_seq[2,5] := U_seq[3,5];
U_seq[2,6] := U_seq[3,6];
U_seq[3,1] := U_seq[4,1];
U_seq[3,2] := U_seq[4,2];
U_seq[3,3] := U_seq[4,3];
U_seq[3,4] := U_seq[4,4];
U_seq[3,5] := U_seq[4,5];
U_seq[3,6] := U_seq[4,6];
U_seq[4,1] := U_seq[5,1];
U_seq[4,2] := U_seq[5,2];
U_seq[4,3] := U_seq[5,3];
U_seq[4,4] := U_seq[5,4];
U_seq[4,5] := U_seq[5,5];
U_seq[4,6] := U_seq[5,6];
U_seq[5,1] := U_seq[6,1];
U_seq[5,2] := U_seq[6,2];
U_seq[5,3] := U_seq[6,3];
U_seq[5,4] := U_seq[6,4];
U_seq[5,5] := U_seq[6,5];
U_seq[5,6] := U_seq[6,6];
U_seq[6,1] := U_seq[7,1];
U_seq[6,2] := U_seq[7,2];
U_seq[6,3] := U_seq[7,3];
U_seq[6,4] := U_seq[7,4];
U_seq[6,5] := U_seq[7,5];
U_seq[6,6] := U_seq[7,6];
U_seq[7,1] := U_seq[6,1];
U_seq[7,2] := U_seq[6,2];
U_seq[7,3] := U_seq[6,3];
U_seq[7,4] := U_seq[6,4];
U_seq[7,5] := U_seq[6,5];
U_seq[7,6] := U_seq[6,6];

(* Anchor initial predicted state X_pred[0, 1..8] to current observer state x_hat[1..8] *)
X_pred[0,1] := x_hat[1];
X_pred[0,2] := x_hat[2];
X_pred[0,3] := x_hat[3];
X_pred[0,4] := x_hat[4];
X_pred[0,5] := x_hat[5];
X_pred[0,6] := x_hat[6];
X_pred[0,7] := x_hat[7];
X_pred[0,8] := x_hat[8];

(* ------------------------------------------------------------------------------------------------ *)
(* --- MPC PROJECTED GRADIENT DESCENT (PGD) ITERATION 1 OF 2 (HORIZON N = 8) --- *)
(* ------------------------------------------------------------------------------------------------ *)
rStageCostAccum := 0.0;
rSoftConstraintPenalty := 0.0;

(* Iteration 1, Forward Step k = 0 -> 1 *)
X_pred[1,1] := (A_mat[1,1] * X_pred[0,1]) + (A_mat[1,2] * X_pred[0,2]) + (A_mat[1,3] * X_pred[0,3]) + (A_mat[1,4] * X_pred[0,4]) + (A_mat[1,5] * X_pred[0,5]) + (A_mat[1,6] * X_pred[0,6]) + (A_mat[1,7] * X_pred[0,7]) + (A_mat[1,8] * X_pred[0,8]) + (B_mat[1,1] * U_seq[0,1]) + (B_mat[1,2] * U_seq[0,2]) + (B_mat[1,3] * U_seq[0,3]) + (B_mat[1,4] * U_seq[0,4]) + (B_mat[1,5] * U_seq[0,5]) + (B_mat[1,6] * U_seq[0,6]);
X_pred[1,2] := (A_mat[2,1] * X_pred[0,1]) + (A_mat[2,2] * X_pred[0,2]) + (A_mat[2,3] * X_pred[0,3]) + (A_mat[2,4] * X_pred[0,4]) + (A_mat[2,5] * X_pred[0,5]) + (A_mat[2,6] * X_pred[0,6]) + (A_mat[2,7] * X_pred[0,7]) + (A_mat[2,8] * X_pred[0,8]) + (B_mat[2,1] * U_seq[0,1]) + (B_mat[2,2] * U_seq[0,2]) + (B_mat[2,3] * U_seq[0,3]) + (B_mat[2,4] * U_seq[0,4]) + (B_mat[2,5] * U_seq[0,5]) + (B_mat[2,6] * U_seq[0,6]);
X_pred[1,3] := (A_mat[3,1] * X_pred[0,1]) + (A_mat[3,2] * X_pred[0,2]) + (A_mat[3,3] * X_pred[0,3]) + (A_mat[3,4] * X_pred[0,4]) + (A_mat[3,5] * X_pred[0,5]) + (A_mat[3,6] * X_pred[0,6]) + (A_mat[3,7] * X_pred[0,7]) + (A_mat[3,8] * X_pred[0,8]) + (B_mat[3,1] * U_seq[0,1]) + (B_mat[3,2] * U_seq[0,2]) + (B_mat[3,3] * U_seq[0,3]) + (B_mat[3,4] * U_seq[0,4]) + (B_mat[3,5] * U_seq[0,5]) + (B_mat[3,6] * U_seq[0,6]);
X_pred[1,4] := (A_mat[4,1] * X_pred[0,1]) + (A_mat[4,2] * X_pred[0,2]) + (A_mat[4,3] * X_pred[0,3]) + (A_mat[4,4] * X_pred[0,4]) + (A_mat[4,5] * X_pred[0,5]) + (A_mat[4,6] * X_pred[0,6]) + (A_mat[4,7] * X_pred[0,7]) + (A_mat[4,8] * X_pred[0,8]) + (B_mat[4,1] * U_seq[0,1]) + (B_mat[4,2] * U_seq[0,2]) + (B_mat[4,3] * U_seq[0,3]) + (B_mat[4,4] * U_seq[0,4]) + (B_mat[4,5] * U_seq[0,5]) + (B_mat[4,6] * U_seq[0,6]);
X_pred[1,5] := (A_mat[5,1] * X_pred[0,1]) + (A_mat[5,2] * X_pred[0,2]) + (A_mat[5,3] * X_pred[0,3]) + (A_mat[5,4] * X_pred[0,4]) + (A_mat[5,5] * X_pred[0,5]) + (A_mat[5,6] * X_pred[0,6]) + (A_mat[5,7] * X_pred[0,7]) + (A_mat[5,8] * X_pred[0,8]) + (B_mat[5,1] * U_seq[0,1]) + (B_mat[5,2] * U_seq[0,2]) + (B_mat[5,3] * U_seq[0,3]) + (B_mat[5,4] * U_seq[0,4]) + (B_mat[5,5] * U_seq[0,5]) + (B_mat[5,6] * U_seq[0,6]);
X_pred[1,6] := (A_mat[6,1] * X_pred[0,1]) + (A_mat[6,2] * X_pred[0,2]) + (A_mat[6,3] * X_pred[0,3]) + (A_mat[6,4] * X_pred[0,4]) + (A_mat[6,5] * X_pred[0,5]) + (A_mat[6,6] * X_pred[0,6]) + (A_mat[6,7] * X_pred[0,7]) + (A_mat[6,8] * X_pred[0,8]) + (B_mat[6,1] * U_seq[0,1]) + (B_mat[6,2] * U_seq[0,2]) + (B_mat[6,3] * U_seq[0,3]) + (B_mat[6,4] * U_seq[0,4]) + (B_mat[6,5] * U_seq[0,5]) + (B_mat[6,6] * U_seq[0,6]);
X_pred[1,7] := (A_mat[7,1] * X_pred[0,1]) + (A_mat[7,2] * X_pred[0,2]) + (A_mat[7,3] * X_pred[0,3]) + (A_mat[7,4] * X_pred[0,4]) + (A_mat[7,5] * X_pred[0,5]) + (A_mat[7,6] * X_pred[0,6]) + (A_mat[7,7] * X_pred[0,7]) + (A_mat[7,8] * X_pred[0,8]) + (B_mat[7,1] * U_seq[0,1]) + (B_mat[7,2] * U_seq[0,2]) + (B_mat[7,3] * U_seq[0,3]) + (B_mat[7,4] * U_seq[0,4]) + (B_mat[7,5] * U_seq[0,5]) + (B_mat[7,6] * U_seq[0,6]);
X_pred[1,8] := (A_mat[8,1] * X_pred[0,1]) + (A_mat[8,2] * X_pred[0,2]) + (A_mat[8,3] * X_pred[0,3]) + (A_mat[8,4] * X_pred[0,4]) + (A_mat[8,5] * X_pred[0,5]) + (A_mat[8,6] * X_pred[0,6]) + (A_mat[8,7] * X_pred[0,7]) + (A_mat[8,8] * X_pred[0,8]) + (B_mat[8,1] * U_seq[0,1]) + (B_mat[8,2] * U_seq[0,2]) + (B_mat[8,3] * U_seq[0,3]) + (B_mat[8,4] * U_seq[0,4]) + (B_mat[8,5] * U_seq[0,5]) + (B_mat[8,6] * U_seq[0,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[0,1] - x_ref[1]) * (X_pred[0,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[0,2] - x_ref[2]) * (X_pred[0,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[0,3] - x_ref[3]) * (X_pred[0,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[0,4] - x_ref[4]) * (X_pred[0,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[0,5] - x_ref[5]) * (X_pred[0,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[0,6] - x_ref[6]) * (X_pred[0,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[0,7] - x_ref[7]) * (X_pred[0,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[0,8] - x_ref[8]) * (X_pred[0,8] - x_ref[8])) + (R_mpc[1] * U_seq[0,1] * U_seq[0,1]) + (R_mpc[2] * U_seq[0,2] * U_seq[0,2]) + (R_mpc[3] * U_seq[0,3] * U_seq[0,3]) + (R_mpc[4] * U_seq[0,4] * U_seq[0,4]) + (R_mpc[5] * U_seq[0,5] * U_seq[0,5]) + (R_mpc[6] * U_seq[0,6] * U_seq[0,6]);
IF X_pred[1,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[1,3] - 1280.0) * (X_pred[1,3] - 1280.0);
END_IF;
IF X_pred[1,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[1,6] - 3500.0) * (X_pred[1,6] - 3500.0);
END_IF;

(* Iteration 1, Forward Step k = 1 -> 2 *)
X_pred[2,1] := (A_mat[1,1] * X_pred[1,1]) + (A_mat[1,2] * X_pred[1,2]) + (A_mat[1,3] * X_pred[1,3]) + (A_mat[1,4] * X_pred[1,4]) + (A_mat[1,5] * X_pred[1,5]) + (A_mat[1,6] * X_pred[1,6]) + (A_mat[1,7] * X_pred[1,7]) + (A_mat[1,8] * X_pred[1,8]) + (B_mat[1,1] * U_seq[1,1]) + (B_mat[1,2] * U_seq[1,2]) + (B_mat[1,3] * U_seq[1,3]) + (B_mat[1,4] * U_seq[1,4]) + (B_mat[1,5] * U_seq[1,5]) + (B_mat[1,6] * U_seq[1,6]);
X_pred[2,2] := (A_mat[2,1] * X_pred[1,1]) + (A_mat[2,2] * X_pred[1,2]) + (A_mat[2,3] * X_pred[1,3]) + (A_mat[2,4] * X_pred[1,4]) + (A_mat[2,5] * X_pred[1,5]) + (A_mat[2,6] * X_pred[1,6]) + (A_mat[2,7] * X_pred[1,7]) + (A_mat[2,8] * X_pred[1,8]) + (B_mat[2,1] * U_seq[1,1]) + (B_mat[2,2] * U_seq[1,2]) + (B_mat[2,3] * U_seq[1,3]) + (B_mat[2,4] * U_seq[1,4]) + (B_mat[2,5] * U_seq[1,5]) + (B_mat[2,6] * U_seq[1,6]);
X_pred[2,3] := (A_mat[3,1] * X_pred[1,1]) + (A_mat[3,2] * X_pred[1,2]) + (A_mat[3,3] * X_pred[1,3]) + (A_mat[3,4] * X_pred[1,4]) + (A_mat[3,5] * X_pred[1,5]) + (A_mat[3,6] * X_pred[1,6]) + (A_mat[3,7] * X_pred[1,7]) + (A_mat[3,8] * X_pred[1,8]) + (B_mat[3,1] * U_seq[1,1]) + (B_mat[3,2] * U_seq[1,2]) + (B_mat[3,3] * U_seq[1,3]) + (B_mat[3,4] * U_seq[1,4]) + (B_mat[3,5] * U_seq[1,5]) + (B_mat[3,6] * U_seq[1,6]);
X_pred[2,4] := (A_mat[4,1] * X_pred[1,1]) + (A_mat[4,2] * X_pred[1,2]) + (A_mat[4,3] * X_pred[1,3]) + (A_mat[4,4] * X_pred[1,4]) + (A_mat[4,5] * X_pred[1,5]) + (A_mat[4,6] * X_pred[1,6]) + (A_mat[4,7] * X_pred[1,7]) + (A_mat[4,8] * X_pred[1,8]) + (B_mat[4,1] * U_seq[1,1]) + (B_mat[4,2] * U_seq[1,2]) + (B_mat[4,3] * U_seq[1,3]) + (B_mat[4,4] * U_seq[1,4]) + (B_mat[4,5] * U_seq[1,5]) + (B_mat[4,6] * U_seq[1,6]);
X_pred[2,5] := (A_mat[5,1] * X_pred[1,1]) + (A_mat[5,2] * X_pred[1,2]) + (A_mat[5,3] * X_pred[1,3]) + (A_mat[5,4] * X_pred[1,4]) + (A_mat[5,5] * X_pred[1,5]) + (A_mat[5,6] * X_pred[1,6]) + (A_mat[5,7] * X_pred[1,7]) + (A_mat[5,8] * X_pred[1,8]) + (B_mat[5,1] * U_seq[1,1]) + (B_mat[5,2] * U_seq[1,2]) + (B_mat[5,3] * U_seq[1,3]) + (B_mat[5,4] * U_seq[1,4]) + (B_mat[5,5] * U_seq[1,5]) + (B_mat[5,6] * U_seq[1,6]);
X_pred[2,6] := (A_mat[6,1] * X_pred[1,1]) + (A_mat[6,2] * X_pred[1,2]) + (A_mat[6,3] * X_pred[1,3]) + (A_mat[6,4] * X_pred[1,4]) + (A_mat[6,5] * X_pred[1,5]) + (A_mat[6,6] * X_pred[1,6]) + (A_mat[6,7] * X_pred[1,7]) + (A_mat[6,8] * X_pred[1,8]) + (B_mat[6,1] * U_seq[1,1]) + (B_mat[6,2] * U_seq[1,2]) + (B_mat[6,3] * U_seq[1,3]) + (B_mat[6,4] * U_seq[1,4]) + (B_mat[6,5] * U_seq[1,5]) + (B_mat[6,6] * U_seq[1,6]);
X_pred[2,7] := (A_mat[7,1] * X_pred[1,1]) + (A_mat[7,2] * X_pred[1,2]) + (A_mat[7,3] * X_pred[1,3]) + (A_mat[7,4] * X_pred[1,4]) + (A_mat[7,5] * X_pred[1,5]) + (A_mat[7,6] * X_pred[1,6]) + (A_mat[7,7] * X_pred[1,7]) + (A_mat[7,8] * X_pred[1,8]) + (B_mat[7,1] * U_seq[1,1]) + (B_mat[7,2] * U_seq[1,2]) + (B_mat[7,3] * U_seq[1,3]) + (B_mat[7,4] * U_seq[1,4]) + (B_mat[7,5] * U_seq[1,5]) + (B_mat[7,6] * U_seq[1,6]);
X_pred[2,8] := (A_mat[8,1] * X_pred[1,1]) + (A_mat[8,2] * X_pred[1,2]) + (A_mat[8,3] * X_pred[1,3]) + (A_mat[8,4] * X_pred[1,4]) + (A_mat[8,5] * X_pred[1,5]) + (A_mat[8,6] * X_pred[1,6]) + (A_mat[8,7] * X_pred[1,7]) + (A_mat[8,8] * X_pred[1,8]) + (B_mat[8,1] * U_seq[1,1]) + (B_mat[8,2] * U_seq[1,2]) + (B_mat[8,3] * U_seq[1,3]) + (B_mat[8,4] * U_seq[1,4]) + (B_mat[8,5] * U_seq[1,5]) + (B_mat[8,6] * U_seq[1,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[1,1] - x_ref[1]) * (X_pred[1,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[1,2] - x_ref[2]) * (X_pred[1,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[1,3] - x_ref[3]) * (X_pred[1,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[1,4] - x_ref[4]) * (X_pred[1,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[1,5] - x_ref[5]) * (X_pred[1,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[1,6] - x_ref[6]) * (X_pred[1,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[1,7] - x_ref[7]) * (X_pred[1,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[1,8] - x_ref[8]) * (X_pred[1,8] - x_ref[8])) + (R_mpc[1] * U_seq[1,1] * U_seq[1,1]) + (R_mpc[2] * U_seq[1,2] * U_seq[1,2]) + (R_mpc[3] * U_seq[1,3] * U_seq[1,3]) + (R_mpc[4] * U_seq[1,4] * U_seq[1,4]) + (R_mpc[5] * U_seq[1,5] * U_seq[1,5]) + (R_mpc[6] * U_seq[1,6] * U_seq[1,6]);
IF X_pred[2,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[2,3] - 1280.0) * (X_pred[2,3] - 1280.0);
END_IF;
IF X_pred[2,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[2,6] - 3500.0) * (X_pred[2,6] - 3500.0);
END_IF;

(* Iteration 1, Forward Step k = 2 -> 3 *)
X_pred[3,1] := (A_mat[1,1] * X_pred[2,1]) + (A_mat[1,2] * X_pred[2,2]) + (A_mat[1,3] * X_pred[2,3]) + (A_mat[1,4] * X_pred[2,4]) + (A_mat[1,5] * X_pred[2,5]) + (A_mat[1,6] * X_pred[2,6]) + (A_mat[1,7] * X_pred[2,7]) + (A_mat[1,8] * X_pred[2,8]) + (B_mat[1,1] * U_seq[2,1]) + (B_mat[1,2] * U_seq[2,2]) + (B_mat[1,3] * U_seq[2,3]) + (B_mat[1,4] * U_seq[2,4]) + (B_mat[1,5] * U_seq[2,5]) + (B_mat[1,6] * U_seq[2,6]);
X_pred[3,2] := (A_mat[2,1] * X_pred[2,1]) + (A_mat[2,2] * X_pred[2,2]) + (A_mat[2,3] * X_pred[2,3]) + (A_mat[2,4] * X_pred[2,4]) + (A_mat[2,5] * X_pred[2,5]) + (A_mat[2,6] * X_pred[2,6]) + (A_mat[2,7] * X_pred[2,7]) + (A_mat[2,8] * X_pred[2,8]) + (B_mat[2,1] * U_seq[2,1]) + (B_mat[2,2] * U_seq[2,2]) + (B_mat[2,3] * U_seq[2,3]) + (B_mat[2,4] * U_seq[2,4]) + (B_mat[2,5] * U_seq[2,5]) + (B_mat[2,6] * U_seq[2,6]);
X_pred[3,3] := (A_mat[3,1] * X_pred[2,1]) + (A_mat[3,2] * X_pred[2,2]) + (A_mat[3,3] * X_pred[2,3]) + (A_mat[3,4] * X_pred[2,4]) + (A_mat[3,5] * X_pred[2,5]) + (A_mat[3,6] * X_pred[2,6]) + (A_mat[3,7] * X_pred[2,7]) + (A_mat[3,8] * X_pred[2,8]) + (B_mat[3,1] * U_seq[2,1]) + (B_mat[3,2] * U_seq[2,2]) + (B_mat[3,3] * U_seq[2,3]) + (B_mat[3,4] * U_seq[2,4]) + (B_mat[3,5] * U_seq[2,5]) + (B_mat[3,6] * U_seq[2,6]);
X_pred[3,4] := (A_mat[4,1] * X_pred[2,1]) + (A_mat[4,2] * X_pred[2,2]) + (A_mat[4,3] * X_pred[2,3]) + (A_mat[4,4] * X_pred[2,4]) + (A_mat[4,5] * X_pred[2,5]) + (A_mat[4,6] * X_pred[2,6]) + (A_mat[4,7] * X_pred[2,7]) + (A_mat[4,8] * X_pred[2,8]) + (B_mat[4,1] * U_seq[2,1]) + (B_mat[4,2] * U_seq[2,2]) + (B_mat[4,3] * U_seq[2,3]) + (B_mat[4,4] * U_seq[2,4]) + (B_mat[4,5] * U_seq[2,5]) + (B_mat[4,6] * U_seq[2,6]);
X_pred[3,5] := (A_mat[5,1] * X_pred[2,1]) + (A_mat[5,2] * X_pred[2,2]) + (A_mat[5,3] * X_pred[2,3]) + (A_mat[5,4] * X_pred[2,4]) + (A_mat[5,5] * X_pred[2,5]) + (A_mat[5,6] * X_pred[2,6]) + (A_mat[5,7] * X_pred[2,7]) + (A_mat[5,8] * X_pred[2,8]) + (B_mat[5,1] * U_seq[2,1]) + (B_mat[5,2] * U_seq[2,2]) + (B_mat[5,3] * U_seq[2,3]) + (B_mat[5,4] * U_seq[2,4]) + (B_mat[5,5] * U_seq[2,5]) + (B_mat[5,6] * U_seq[2,6]);
X_pred[3,6] := (A_mat[6,1] * X_pred[2,1]) + (A_mat[6,2] * X_pred[2,2]) + (A_mat[6,3] * X_pred[2,3]) + (A_mat[6,4] * X_pred[2,4]) + (A_mat[6,5] * X_pred[2,5]) + (A_mat[6,6] * X_pred[2,6]) + (A_mat[6,7] * X_pred[2,7]) + (A_mat[6,8] * X_pred[2,8]) + (B_mat[6,1] * U_seq[2,1]) + (B_mat[6,2] * U_seq[2,2]) + (B_mat[6,3] * U_seq[2,3]) + (B_mat[6,4] * U_seq[2,4]) + (B_mat[6,5] * U_seq[2,5]) + (B_mat[6,6] * U_seq[2,6]);
X_pred[3,7] := (A_mat[7,1] * X_pred[2,1]) + (A_mat[7,2] * X_pred[2,2]) + (A_mat[7,3] * X_pred[2,3]) + (A_mat[7,4] * X_pred[2,4]) + (A_mat[7,5] * X_pred[2,5]) + (A_mat[7,6] * X_pred[2,6]) + (A_mat[7,7] * X_pred[2,7]) + (A_mat[7,8] * X_pred[2,8]) + (B_mat[7,1] * U_seq[2,1]) + (B_mat[7,2] * U_seq[2,2]) + (B_mat[7,3] * U_seq[2,3]) + (B_mat[7,4] * U_seq[2,4]) + (B_mat[7,5] * U_seq[2,5]) + (B_mat[7,6] * U_seq[2,6]);
X_pred[3,8] := (A_mat[8,1] * X_pred[2,1]) + (A_mat[8,2] * X_pred[2,2]) + (A_mat[8,3] * X_pred[2,3]) + (A_mat[8,4] * X_pred[2,4]) + (A_mat[8,5] * X_pred[2,5]) + (A_mat[8,6] * X_pred[2,6]) + (A_mat[8,7] * X_pred[2,7]) + (A_mat[8,8] * X_pred[2,8]) + (B_mat[8,1] * U_seq[2,1]) + (B_mat[8,2] * U_seq[2,2]) + (B_mat[8,3] * U_seq[2,3]) + (B_mat[8,4] * U_seq[2,4]) + (B_mat[8,5] * U_seq[2,5]) + (B_mat[8,6] * U_seq[2,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[2,1] - x_ref[1]) * (X_pred[2,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[2,2] - x_ref[2]) * (X_pred[2,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[2,3] - x_ref[3]) * (X_pred[2,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[2,4] - x_ref[4]) * (X_pred[2,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[2,5] - x_ref[5]) * (X_pred[2,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[2,6] - x_ref[6]) * (X_pred[2,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[2,7] - x_ref[7]) * (X_pred[2,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[2,8] - x_ref[8]) * (X_pred[2,8] - x_ref[8])) + (R_mpc[1] * U_seq[2,1] * U_seq[2,1]) + (R_mpc[2] * U_seq[2,2] * U_seq[2,2]) + (R_mpc[3] * U_seq[2,3] * U_seq[2,3]) + (R_mpc[4] * U_seq[2,4] * U_seq[2,4]) + (R_mpc[5] * U_seq[2,5] * U_seq[2,5]) + (R_mpc[6] * U_seq[2,6] * U_seq[2,6]);
IF X_pred[3,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[3,3] - 1280.0) * (X_pred[3,3] - 1280.0);
END_IF;
IF X_pred[3,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[3,6] - 3500.0) * (X_pred[3,6] - 3500.0);
END_IF;

(* Iteration 1, Forward Step k = 3 -> 4 *)
X_pred[4,1] := (A_mat[1,1] * X_pred[3,1]) + (A_mat[1,2] * X_pred[3,2]) + (A_mat[1,3] * X_pred[3,3]) + (A_mat[1,4] * X_pred[3,4]) + (A_mat[1,5] * X_pred[3,5]) + (A_mat[1,6] * X_pred[3,6]) + (A_mat[1,7] * X_pred[3,7]) + (A_mat[1,8] * X_pred[3,8]) + (B_mat[1,1] * U_seq[3,1]) + (B_mat[1,2] * U_seq[3,2]) + (B_mat[1,3] * U_seq[3,3]) + (B_mat[1,4] * U_seq[3,4]) + (B_mat[1,5] * U_seq[3,5]) + (B_mat[1,6] * U_seq[3,6]);
X_pred[4,2] := (A_mat[2,1] * X_pred[3,1]) + (A_mat[2,2] * X_pred[3,2]) + (A_mat[2,3] * X_pred[3,3]) + (A_mat[2,4] * X_pred[3,4]) + (A_mat[2,5] * X_pred[3,5]) + (A_mat[2,6] * X_pred[3,6]) + (A_mat[2,7] * X_pred[3,7]) + (A_mat[2,8] * X_pred[3,8]) + (B_mat[2,1] * U_seq[3,1]) + (B_mat[2,2] * U_seq[3,2]) + (B_mat[2,3] * U_seq[3,3]) + (B_mat[2,4] * U_seq[3,4]) + (B_mat[2,5] * U_seq[3,5]) + (B_mat[2,6] * U_seq[3,6]);
X_pred[4,3] := (A_mat[3,1] * X_pred[3,1]) + (A_mat[3,2] * X_pred[3,2]) + (A_mat[3,3] * X_pred[3,3]) + (A_mat[3,4] * X_pred[3,4]) + (A_mat[3,5] * X_pred[3,5]) + (A_mat[3,6] * X_pred[3,6]) + (A_mat[3,7] * X_pred[3,7]) + (A_mat[3,8] * X_pred[3,8]) + (B_mat[3,1] * U_seq[3,1]) + (B_mat[3,2] * U_seq[3,2]) + (B_mat[3,3] * U_seq[3,3]) + (B_mat[3,4] * U_seq[3,4]) + (B_mat[3,5] * U_seq[3,5]) + (B_mat[3,6] * U_seq[3,6]);
X_pred[4,4] := (A_mat[4,1] * X_pred[3,1]) + (A_mat[4,2] * X_pred[3,2]) + (A_mat[4,3] * X_pred[3,3]) + (A_mat[4,4] * X_pred[3,4]) + (A_mat[4,5] * X_pred[3,5]) + (A_mat[4,6] * X_pred[3,6]) + (A_mat[4,7] * X_pred[3,7]) + (A_mat[4,8] * X_pred[3,8]) + (B_mat[4,1] * U_seq[3,1]) + (B_mat[4,2] * U_seq[3,2]) + (B_mat[4,3] * U_seq[3,3]) + (B_mat[4,4] * U_seq[3,4]) + (B_mat[4,5] * U_seq[3,5]) + (B_mat[4,6] * U_seq[3,6]);
X_pred[4,5] := (A_mat[5,1] * X_pred[3,1]) + (A_mat[5,2] * X_pred[3,2]) + (A_mat[5,3] * X_pred[3,3]) + (A_mat[5,4] * X_pred[3,4]) + (A_mat[5,5] * X_pred[3,5]) + (A_mat[5,6] * X_pred[3,6]) + (A_mat[5,7] * X_pred[3,7]) + (A_mat[5,8] * X_pred[3,8]) + (B_mat[5,1] * U_seq[3,1]) + (B_mat[5,2] * U_seq[3,2]) + (B_mat[5,3] * U_seq[3,3]) + (B_mat[5,4] * U_seq[3,4]) + (B_mat[5,5] * U_seq[3,5]) + (B_mat[5,6] * U_seq[3,6]);
X_pred[4,6] := (A_mat[6,1] * X_pred[3,1]) + (A_mat[6,2] * X_pred[3,2]) + (A_mat[6,3] * X_pred[3,3]) + (A_mat[6,4] * X_pred[3,4]) + (A_mat[6,5] * X_pred[3,5]) + (A_mat[6,6] * X_pred[3,6]) + (A_mat[6,7] * X_pred[3,7]) + (A_mat[6,8] * X_pred[3,8]) + (B_mat[6,1] * U_seq[3,1]) + (B_mat[6,2] * U_seq[3,2]) + (B_mat[6,3] * U_seq[3,3]) + (B_mat[6,4] * U_seq[3,4]) + (B_mat[6,5] * U_seq[3,5]) + (B_mat[6,6] * U_seq[3,6]);
X_pred[4,7] := (A_mat[7,1] * X_pred[3,1]) + (A_mat[7,2] * X_pred[3,2]) + (A_mat[7,3] * X_pred[3,3]) + (A_mat[7,4] * X_pred[3,4]) + (A_mat[7,5] * X_pred[3,5]) + (A_mat[7,6] * X_pred[3,6]) + (A_mat[7,7] * X_pred[3,7]) + (A_mat[7,8] * X_pred[3,8]) + (B_mat[7,1] * U_seq[3,1]) + (B_mat[7,2] * U_seq[3,2]) + (B_mat[7,3] * U_seq[3,3]) + (B_mat[7,4] * U_seq[3,4]) + (B_mat[7,5] * U_seq[3,5]) + (B_mat[7,6] * U_seq[3,6]);
X_pred[4,8] := (A_mat[8,1] * X_pred[3,1]) + (A_mat[8,2] * X_pred[3,2]) + (A_mat[8,3] * X_pred[3,3]) + (A_mat[8,4] * X_pred[3,4]) + (A_mat[8,5] * X_pred[3,5]) + (A_mat[8,6] * X_pred[3,6]) + (A_mat[8,7] * X_pred[3,7]) + (A_mat[8,8] * X_pred[3,8]) + (B_mat[8,1] * U_seq[3,1]) + (B_mat[8,2] * U_seq[3,2]) + (B_mat[8,3] * U_seq[3,3]) + (B_mat[8,4] * U_seq[3,4]) + (B_mat[8,5] * U_seq[3,5]) + (B_mat[8,6] * U_seq[3,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[3,1] - x_ref[1]) * (X_pred[3,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[3,2] - x_ref[2]) * (X_pred[3,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[3,3] - x_ref[3]) * (X_pred[3,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[3,4] - x_ref[4]) * (X_pred[3,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[3,5] - x_ref[5]) * (X_pred[3,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[3,6] - x_ref[6]) * (X_pred[3,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[3,7] - x_ref[7]) * (X_pred[3,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[3,8] - x_ref[8]) * (X_pred[3,8] - x_ref[8])) + (R_mpc[1] * U_seq[3,1] * U_seq[3,1]) + (R_mpc[2] * U_seq[3,2] * U_seq[3,2]) + (R_mpc[3] * U_seq[3,3] * U_seq[3,3]) + (R_mpc[4] * U_seq[3,4] * U_seq[3,4]) + (R_mpc[5] * U_seq[3,5] * U_seq[3,5]) + (R_mpc[6] * U_seq[3,6] * U_seq[3,6]);
IF X_pred[4,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[4,3] - 1280.0) * (X_pred[4,3] - 1280.0);
END_IF;
IF X_pred[4,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[4,6] - 3500.0) * (X_pred[4,6] - 3500.0);
END_IF;

(* Iteration 1, Forward Step k = 4 -> 5 *)
X_pred[5,1] := (A_mat[1,1] * X_pred[4,1]) + (A_mat[1,2] * X_pred[4,2]) + (A_mat[1,3] * X_pred[4,3]) + (A_mat[1,4] * X_pred[4,4]) + (A_mat[1,5] * X_pred[4,5]) + (A_mat[1,6] * X_pred[4,6]) + (A_mat[1,7] * X_pred[4,7]) + (A_mat[1,8] * X_pred[4,8]) + (B_mat[1,1] * U_seq[4,1]) + (B_mat[1,2] * U_seq[4,2]) + (B_mat[1,3] * U_seq[4,3]) + (B_mat[1,4] * U_seq[4,4]) + (B_mat[1,5] * U_seq[4,5]) + (B_mat[1,6] * U_seq[4,6]);
X_pred[5,2] := (A_mat[2,1] * X_pred[4,1]) + (A_mat[2,2] * X_pred[4,2]) + (A_mat[2,3] * X_pred[4,3]) + (A_mat[2,4] * X_pred[4,4]) + (A_mat[2,5] * X_pred[4,5]) + (A_mat[2,6] * X_pred[4,6]) + (A_mat[2,7] * X_pred[4,7]) + (A_mat[2,8] * X_pred[4,8]) + (B_mat[2,1] * U_seq[4,1]) + (B_mat[2,2] * U_seq[4,2]) + (B_mat[2,3] * U_seq[4,3]) + (B_mat[2,4] * U_seq[4,4]) + (B_mat[2,5] * U_seq[4,5]) + (B_mat[2,6] * U_seq[4,6]);
X_pred[5,3] := (A_mat[3,1] * X_pred[4,1]) + (A_mat[3,2] * X_pred[4,2]) + (A_mat[3,3] * X_pred[4,3]) + (A_mat[3,4] * X_pred[4,4]) + (A_mat[3,5] * X_pred[4,5]) + (A_mat[3,6] * X_pred[4,6]) + (A_mat[3,7] * X_pred[4,7]) + (A_mat[3,8] * X_pred[4,8]) + (B_mat[3,1] * U_seq[4,1]) + (B_mat[3,2] * U_seq[4,2]) + (B_mat[3,3] * U_seq[4,3]) + (B_mat[3,4] * U_seq[4,4]) + (B_mat[3,5] * U_seq[4,5]) + (B_mat[3,6] * U_seq[4,6]);
X_pred[5,4] := (A_mat[4,1] * X_pred[4,1]) + (A_mat[4,2] * X_pred[4,2]) + (A_mat[4,3] * X_pred[4,3]) + (A_mat[4,4] * X_pred[4,4]) + (A_mat[4,5] * X_pred[4,5]) + (A_mat[4,6] * X_pred[4,6]) + (A_mat[4,7] * X_pred[4,7]) + (A_mat[4,8] * X_pred[4,8]) + (B_mat[4,1] * U_seq[4,1]) + (B_mat[4,2] * U_seq[4,2]) + (B_mat[4,3] * U_seq[4,3]) + (B_mat[4,4] * U_seq[4,4]) + (B_mat[4,5] * U_seq[4,5]) + (B_mat[4,6] * U_seq[4,6]);
X_pred[5,5] := (A_mat[5,1] * X_pred[4,1]) + (A_mat[5,2] * X_pred[4,2]) + (A_mat[5,3] * X_pred[4,3]) + (A_mat[5,4] * X_pred[4,4]) + (A_mat[5,5] * X_pred[4,5]) + (A_mat[5,6] * X_pred[4,6]) + (A_mat[5,7] * X_pred[4,7]) + (A_mat[5,8] * X_pred[4,8]) + (B_mat[5,1] * U_seq[4,1]) + (B_mat[5,2] * U_seq[4,2]) + (B_mat[5,3] * U_seq[4,3]) + (B_mat[5,4] * U_seq[4,4]) + (B_mat[5,5] * U_seq[4,5]) + (B_mat[5,6] * U_seq[4,6]);
X_pred[5,6] := (A_mat[6,1] * X_pred[4,1]) + (A_mat[6,2] * X_pred[4,2]) + (A_mat[6,3] * X_pred[4,3]) + (A_mat[6,4] * X_pred[4,4]) + (A_mat[6,5] * X_pred[4,5]) + (A_mat[6,6] * X_pred[4,6]) + (A_mat[6,7] * X_pred[4,7]) + (A_mat[6,8] * X_pred[4,8]) + (B_mat[6,1] * U_seq[4,1]) + (B_mat[6,2] * U_seq[4,2]) + (B_mat[6,3] * U_seq[4,3]) + (B_mat[6,4] * U_seq[4,4]) + (B_mat[6,5] * U_seq[4,5]) + (B_mat[6,6] * U_seq[4,6]);
X_pred[5,7] := (A_mat[7,1] * X_pred[4,1]) + (A_mat[7,2] * X_pred[4,2]) + (A_mat[7,3] * X_pred[4,3]) + (A_mat[7,4] * X_pred[4,4]) + (A_mat[7,5] * X_pred[4,5]) + (A_mat[7,6] * X_pred[4,6]) + (A_mat[7,7] * X_pred[4,7]) + (A_mat[7,8] * X_pred[4,8]) + (B_mat[7,1] * U_seq[4,1]) + (B_mat[7,2] * U_seq[4,2]) + (B_mat[7,3] * U_seq[4,3]) + (B_mat[7,4] * U_seq[4,4]) + (B_mat[7,5] * U_seq[4,5]) + (B_mat[7,6] * U_seq[4,6]);
X_pred[5,8] := (A_mat[8,1] * X_pred[4,1]) + (A_mat[8,2] * X_pred[4,2]) + (A_mat[8,3] * X_pred[4,3]) + (A_mat[8,4] * X_pred[4,4]) + (A_mat[8,5] * X_pred[4,5]) + (A_mat[8,6] * X_pred[4,6]) + (A_mat[8,7] * X_pred[4,7]) + (A_mat[8,8] * X_pred[4,8]) + (B_mat[8,1] * U_seq[4,1]) + (B_mat[8,2] * U_seq[4,2]) + (B_mat[8,3] * U_seq[4,3]) + (B_mat[8,4] * U_seq[4,4]) + (B_mat[8,5] * U_seq[4,5]) + (B_mat[8,6] * U_seq[4,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[4,1] - x_ref[1]) * (X_pred[4,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[4,2] - x_ref[2]) * (X_pred[4,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[4,3] - x_ref[3]) * (X_pred[4,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[4,4] - x_ref[4]) * (X_pred[4,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[4,5] - x_ref[5]) * (X_pred[4,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[4,6] - x_ref[6]) * (X_pred[4,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[4,7] - x_ref[7]) * (X_pred[4,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[4,8] - x_ref[8]) * (X_pred[4,8] - x_ref[8])) + (R_mpc[1] * U_seq[4,1] * U_seq[4,1]) + (R_mpc[2] * U_seq[4,2] * U_seq[4,2]) + (R_mpc[3] * U_seq[4,3] * U_seq[4,3]) + (R_mpc[4] * U_seq[4,4] * U_seq[4,4]) + (R_mpc[5] * U_seq[4,5] * U_seq[4,5]) + (R_mpc[6] * U_seq[4,6] * U_seq[4,6]);
IF X_pred[5,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[5,3] - 1280.0) * (X_pred[5,3] - 1280.0);
END_IF;
IF X_pred[5,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[5,6] - 3500.0) * (X_pred[5,6] - 3500.0);
END_IF;

(* Iteration 1, Forward Step k = 5 -> 6 *)
X_pred[6,1] := (A_mat[1,1] * X_pred[5,1]) + (A_mat[1,2] * X_pred[5,2]) + (A_mat[1,3] * X_pred[5,3]) + (A_mat[1,4] * X_pred[5,4]) + (A_mat[1,5] * X_pred[5,5]) + (A_mat[1,6] * X_pred[5,6]) + (A_mat[1,7] * X_pred[5,7]) + (A_mat[1,8] * X_pred[5,8]) + (B_mat[1,1] * U_seq[5,1]) + (B_mat[1,2] * U_seq[5,2]) + (B_mat[1,3] * U_seq[5,3]) + (B_mat[1,4] * U_seq[5,4]) + (B_mat[1,5] * U_seq[5,5]) + (B_mat[1,6] * U_seq[5,6]);
X_pred[6,2] := (A_mat[2,1] * X_pred[5,1]) + (A_mat[2,2] * X_pred[5,2]) + (A_mat[2,3] * X_pred[5,3]) + (A_mat[2,4] * X_pred[5,4]) + (A_mat[2,5] * X_pred[5,5]) + (A_mat[2,6] * X_pred[5,6]) + (A_mat[2,7] * X_pred[5,7]) + (A_mat[2,8] * X_pred[5,8]) + (B_mat[2,1] * U_seq[5,1]) + (B_mat[2,2] * U_seq[5,2]) + (B_mat[2,3] * U_seq[5,3]) + (B_mat[2,4] * U_seq[5,4]) + (B_mat[2,5] * U_seq[5,5]) + (B_mat[2,6] * U_seq[5,6]);
X_pred[6,3] := (A_mat[3,1] * X_pred[5,1]) + (A_mat[3,2] * X_pred[5,2]) + (A_mat[3,3] * X_pred[5,3]) + (A_mat[3,4] * X_pred[5,4]) + (A_mat[3,5] * X_pred[5,5]) + (A_mat[3,6] * X_pred[5,6]) + (A_mat[3,7] * X_pred[5,7]) + (A_mat[3,8] * X_pred[5,8]) + (B_mat[3,1] * U_seq[5,1]) + (B_mat[3,2] * U_seq[5,2]) + (B_mat[3,3] * U_seq[5,3]) + (B_mat[3,4] * U_seq[5,4]) + (B_mat[3,5] * U_seq[5,5]) + (B_mat[3,6] * U_seq[5,6]);
X_pred[6,4] := (A_mat[4,1] * X_pred[5,1]) + (A_mat[4,2] * X_pred[5,2]) + (A_mat[4,3] * X_pred[5,3]) + (A_mat[4,4] * X_pred[5,4]) + (A_mat[4,5] * X_pred[5,5]) + (A_mat[4,6] * X_pred[5,6]) + (A_mat[4,7] * X_pred[5,7]) + (A_mat[4,8] * X_pred[5,8]) + (B_mat[4,1] * U_seq[5,1]) + (B_mat[4,2] * U_seq[5,2]) + (B_mat[4,3] * U_seq[5,3]) + (B_mat[4,4] * U_seq[5,4]) + (B_mat[4,5] * U_seq[5,5]) + (B_mat[4,6] * U_seq[5,6]);
X_pred[6,5] := (A_mat[5,1] * X_pred[5,1]) + (A_mat[5,2] * X_pred[5,2]) + (A_mat[5,3] * X_pred[5,3]) + (A_mat[5,4] * X_pred[5,4]) + (A_mat[5,5] * X_pred[5,5]) + (A_mat[5,6] * X_pred[5,6]) + (A_mat[5,7] * X_pred[5,7]) + (A_mat[5,8] * X_pred[5,8]) + (B_mat[5,1] * U_seq[5,1]) + (B_mat[5,2] * U_seq[5,2]) + (B_mat[5,3] * U_seq[5,3]) + (B_mat[5,4] * U_seq[5,4]) + (B_mat[5,5] * U_seq[5,5]) + (B_mat[5,6] * U_seq[5,6]);
X_pred[6,6] := (A_mat[6,1] * X_pred[5,1]) + (A_mat[6,2] * X_pred[5,2]) + (A_mat[6,3] * X_pred[5,3]) + (A_mat[6,4] * X_pred[5,4]) + (A_mat[6,5] * X_pred[5,5]) + (A_mat[6,6] * X_pred[5,6]) + (A_mat[6,7] * X_pred[5,7]) + (A_mat[6,8] * X_pred[5,8]) + (B_mat[6,1] * U_seq[5,1]) + (B_mat[6,2] * U_seq[5,2]) + (B_mat[6,3] * U_seq[5,3]) + (B_mat[6,4] * U_seq[5,4]) + (B_mat[6,5] * U_seq[5,5]) + (B_mat[6,6] * U_seq[5,6]);
X_pred[6,7] := (A_mat[7,1] * X_pred[5,1]) + (A_mat[7,2] * X_pred[5,2]) + (A_mat[7,3] * X_pred[5,3]) + (A_mat[7,4] * X_pred[5,4]) + (A_mat[7,5] * X_pred[5,5]) + (A_mat[7,6] * X_pred[5,6]) + (A_mat[7,7] * X_pred[5,7]) + (A_mat[7,8] * X_pred[5,8]) + (B_mat[7,1] * U_seq[5,1]) + (B_mat[7,2] * U_seq[5,2]) + (B_mat[7,3] * U_seq[5,3]) + (B_mat[7,4] * U_seq[5,4]) + (B_mat[7,5] * U_seq[5,5]) + (B_mat[7,6] * U_seq[5,6]);
X_pred[6,8] := (A_mat[8,1] * X_pred[5,1]) + (A_mat[8,2] * X_pred[5,2]) + (A_mat[8,3] * X_pred[5,3]) + (A_mat[8,4] * X_pred[5,4]) + (A_mat[8,5] * X_pred[5,5]) + (A_mat[8,6] * X_pred[5,6]) + (A_mat[8,7] * X_pred[5,7]) + (A_mat[8,8] * X_pred[5,8]) + (B_mat[8,1] * U_seq[5,1]) + (B_mat[8,2] * U_seq[5,2]) + (B_mat[8,3] * U_seq[5,3]) + (B_mat[8,4] * U_seq[5,4]) + (B_mat[8,5] * U_seq[5,5]) + (B_mat[8,6] * U_seq[5,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[5,1] - x_ref[1]) * (X_pred[5,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[5,2] - x_ref[2]) * (X_pred[5,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[5,3] - x_ref[3]) * (X_pred[5,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[5,4] - x_ref[4]) * (X_pred[5,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[5,5] - x_ref[5]) * (X_pred[5,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[5,6] - x_ref[6]) * (X_pred[5,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[5,7] - x_ref[7]) * (X_pred[5,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[5,8] - x_ref[8]) * (X_pred[5,8] - x_ref[8])) + (R_mpc[1] * U_seq[5,1] * U_seq[5,1]) + (R_mpc[2] * U_seq[5,2] * U_seq[5,2]) + (R_mpc[3] * U_seq[5,3] * U_seq[5,3]) + (R_mpc[4] * U_seq[5,4] * U_seq[5,4]) + (R_mpc[5] * U_seq[5,5] * U_seq[5,5]) + (R_mpc[6] * U_seq[5,6] * U_seq[5,6]);
IF X_pred[6,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[6,3] - 1280.0) * (X_pred[6,3] - 1280.0);
END_IF;
IF X_pred[6,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[6,6] - 3500.0) * (X_pred[6,6] - 3500.0);
END_IF;

(* Iteration 1, Forward Step k = 6 -> 7 *)
X_pred[7,1] := (A_mat[1,1] * X_pred[6,1]) + (A_mat[1,2] * X_pred[6,2]) + (A_mat[1,3] * X_pred[6,3]) + (A_mat[1,4] * X_pred[6,4]) + (A_mat[1,5] * X_pred[6,5]) + (A_mat[1,6] * X_pred[6,6]) + (A_mat[1,7] * X_pred[6,7]) + (A_mat[1,8] * X_pred[6,8]) + (B_mat[1,1] * U_seq[6,1]) + (B_mat[1,2] * U_seq[6,2]) + (B_mat[1,3] * U_seq[6,3]) + (B_mat[1,4] * U_seq[6,4]) + (B_mat[1,5] * U_seq[6,5]) + (B_mat[1,6] * U_seq[6,6]);
X_pred[7,2] := (A_mat[2,1] * X_pred[6,1]) + (A_mat[2,2] * X_pred[6,2]) + (A_mat[2,3] * X_pred[6,3]) + (A_mat[2,4] * X_pred[6,4]) + (A_mat[2,5] * X_pred[6,5]) + (A_mat[2,6] * X_pred[6,6]) + (A_mat[2,7] * X_pred[6,7]) + (A_mat[2,8] * X_pred[6,8]) + (B_mat[2,1] * U_seq[6,1]) + (B_mat[2,2] * U_seq[6,2]) + (B_mat[2,3] * U_seq[6,3]) + (B_mat[2,4] * U_seq[6,4]) + (B_mat[2,5] * U_seq[6,5]) + (B_mat[2,6] * U_seq[6,6]);
X_pred[7,3] := (A_mat[3,1] * X_pred[6,1]) + (A_mat[3,2] * X_pred[6,2]) + (A_mat[3,3] * X_pred[6,3]) + (A_mat[3,4] * X_pred[6,4]) + (A_mat[3,5] * X_pred[6,5]) + (A_mat[3,6] * X_pred[6,6]) + (A_mat[3,7] * X_pred[6,7]) + (A_mat[3,8] * X_pred[6,8]) + (B_mat[3,1] * U_seq[6,1]) + (B_mat[3,2] * U_seq[6,2]) + (B_mat[3,3] * U_seq[6,3]) + (B_mat[3,4] * U_seq[6,4]) + (B_mat[3,5] * U_seq[6,5]) + (B_mat[3,6] * U_seq[6,6]);
X_pred[7,4] := (A_mat[4,1] * X_pred[6,1]) + (A_mat[4,2] * X_pred[6,2]) + (A_mat[4,3] * X_pred[6,3]) + (A_mat[4,4] * X_pred[6,4]) + (A_mat[4,5] * X_pred[6,5]) + (A_mat[4,6] * X_pred[6,6]) + (A_mat[4,7] * X_pred[6,7]) + (A_mat[4,8] * X_pred[6,8]) + (B_mat[4,1] * U_seq[6,1]) + (B_mat[4,2] * U_seq[6,2]) + (B_mat[4,3] * U_seq[6,3]) + (B_mat[4,4] * U_seq[6,4]) + (B_mat[4,5] * U_seq[6,5]) + (B_mat[4,6] * U_seq[6,6]);
X_pred[7,5] := (A_mat[5,1] * X_pred[6,1]) + (A_mat[5,2] * X_pred[6,2]) + (A_mat[5,3] * X_pred[6,3]) + (A_mat[5,4] * X_pred[6,4]) + (A_mat[5,5] * X_pred[6,5]) + (A_mat[5,6] * X_pred[6,6]) + (A_mat[5,7] * X_pred[6,7]) + (A_mat[5,8] * X_pred[6,8]) + (B_mat[5,1] * U_seq[6,1]) + (B_mat[5,2] * U_seq[6,2]) + (B_mat[5,3] * U_seq[6,3]) + (B_mat[5,4] * U_seq[6,4]) + (B_mat[5,5] * U_seq[6,5]) + (B_mat[5,6] * U_seq[6,6]);
X_pred[7,6] := (A_mat[6,1] * X_pred[6,1]) + (A_mat[6,2] * X_pred[6,2]) + (A_mat[6,3] * X_pred[6,3]) + (A_mat[6,4] * X_pred[6,4]) + (A_mat[6,5] * X_pred[6,5]) + (A_mat[6,6] * X_pred[6,6]) + (A_mat[6,7] * X_pred[6,7]) + (A_mat[6,8] * X_pred[6,8]) + (B_mat[6,1] * U_seq[6,1]) + (B_mat[6,2] * U_seq[6,2]) + (B_mat[6,3] * U_seq[6,3]) + (B_mat[6,4] * U_seq[6,4]) + (B_mat[6,5] * U_seq[6,5]) + (B_mat[6,6] * U_seq[6,6]);
X_pred[7,7] := (A_mat[7,1] * X_pred[6,1]) + (A_mat[7,2] * X_pred[6,2]) + (A_mat[7,3] * X_pred[6,3]) + (A_mat[7,4] * X_pred[6,4]) + (A_mat[7,5] * X_pred[6,5]) + (A_mat[7,6] * X_pred[6,6]) + (A_mat[7,7] * X_pred[6,7]) + (A_mat[7,8] * X_pred[6,8]) + (B_mat[7,1] * U_seq[6,1]) + (B_mat[7,2] * U_seq[6,2]) + (B_mat[7,3] * U_seq[6,3]) + (B_mat[7,4] * U_seq[6,4]) + (B_mat[7,5] * U_seq[6,5]) + (B_mat[7,6] * U_seq[6,6]);
X_pred[7,8] := (A_mat[8,1] * X_pred[6,1]) + (A_mat[8,2] * X_pred[6,2]) + (A_mat[8,3] * X_pred[6,3]) + (A_mat[8,4] * X_pred[6,4]) + (A_mat[8,5] * X_pred[6,5]) + (A_mat[8,6] * X_pred[6,6]) + (A_mat[8,7] * X_pred[6,7]) + (A_mat[8,8] * X_pred[6,8]) + (B_mat[8,1] * U_seq[6,1]) + (B_mat[8,2] * U_seq[6,2]) + (B_mat[8,3] * U_seq[6,3]) + (B_mat[8,4] * U_seq[6,4]) + (B_mat[8,5] * U_seq[6,5]) + (B_mat[8,6] * U_seq[6,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[6,1] - x_ref[1]) * (X_pred[6,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[6,2] - x_ref[2]) * (X_pred[6,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[6,3] - x_ref[3]) * (X_pred[6,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[6,4] - x_ref[4]) * (X_pred[6,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[6,5] - x_ref[5]) * (X_pred[6,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[6,6] - x_ref[6]) * (X_pred[6,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[6,7] - x_ref[7]) * (X_pred[6,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[6,8] - x_ref[8]) * (X_pred[6,8] - x_ref[8])) + (R_mpc[1] * U_seq[6,1] * U_seq[6,1]) + (R_mpc[2] * U_seq[6,2] * U_seq[6,2]) + (R_mpc[3] * U_seq[6,3] * U_seq[6,3]) + (R_mpc[4] * U_seq[6,4] * U_seq[6,4]) + (R_mpc[5] * U_seq[6,5] * U_seq[6,5]) + (R_mpc[6] * U_seq[6,6] * U_seq[6,6]);
IF X_pred[7,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[7,3] - 1280.0) * (X_pred[7,3] - 1280.0);
END_IF;
IF X_pred[7,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[7,6] - 3500.0) * (X_pred[7,6] - 3500.0);
END_IF;

(* Iteration 1, Forward Step k = 7 -> 8 *)
X_pred[8,1] := (A_mat[1,1] * X_pred[7,1]) + (A_mat[1,2] * X_pred[7,2]) + (A_mat[1,3] * X_pred[7,3]) + (A_mat[1,4] * X_pred[7,4]) + (A_mat[1,5] * X_pred[7,5]) + (A_mat[1,6] * X_pred[7,6]) + (A_mat[1,7] * X_pred[7,7]) + (A_mat[1,8] * X_pred[7,8]) + (B_mat[1,1] * U_seq[7,1]) + (B_mat[1,2] * U_seq[7,2]) + (B_mat[1,3] * U_seq[7,3]) + (B_mat[1,4] * U_seq[7,4]) + (B_mat[1,5] * U_seq[7,5]) + (B_mat[1,6] * U_seq[7,6]);
X_pred[8,2] := (A_mat[2,1] * X_pred[7,1]) + (A_mat[2,2] * X_pred[7,2]) + (A_mat[2,3] * X_pred[7,3]) + (A_mat[2,4] * X_pred[7,4]) + (A_mat[2,5] * X_pred[7,5]) + (A_mat[2,6] * X_pred[7,6]) + (A_mat[2,7] * X_pred[7,7]) + (A_mat[2,8] * X_pred[7,8]) + (B_mat[2,1] * U_seq[7,1]) + (B_mat[2,2] * U_seq[7,2]) + (B_mat[2,3] * U_seq[7,3]) + (B_mat[2,4] * U_seq[7,4]) + (B_mat[2,5] * U_seq[7,5]) + (B_mat[2,6] * U_seq[7,6]);
X_pred[8,3] := (A_mat[3,1] * X_pred[7,1]) + (A_mat[3,2] * X_pred[7,2]) + (A_mat[3,3] * X_pred[7,3]) + (A_mat[3,4] * X_pred[7,4]) + (A_mat[3,5] * X_pred[7,5]) + (A_mat[3,6] * X_pred[7,6]) + (A_mat[3,7] * X_pred[7,7]) + (A_mat[3,8] * X_pred[7,8]) + (B_mat[3,1] * U_seq[7,1]) + (B_mat[3,2] * U_seq[7,2]) + (B_mat[3,3] * U_seq[7,3]) + (B_mat[3,4] * U_seq[7,4]) + (B_mat[3,5] * U_seq[7,5]) + (B_mat[3,6] * U_seq[7,6]);
X_pred[8,4] := (A_mat[4,1] * X_pred[7,1]) + (A_mat[4,2] * X_pred[7,2]) + (A_mat[4,3] * X_pred[7,3]) + (A_mat[4,4] * X_pred[7,4]) + (A_mat[4,5] * X_pred[7,5]) + (A_mat[4,6] * X_pred[7,6]) + (A_mat[4,7] * X_pred[7,7]) + (A_mat[4,8] * X_pred[7,8]) + (B_mat[4,1] * U_seq[7,1]) + (B_mat[4,2] * U_seq[7,2]) + (B_mat[4,3] * U_seq[7,3]) + (B_mat[4,4] * U_seq[7,4]) + (B_mat[4,5] * U_seq[7,5]) + (B_mat[4,6] * U_seq[7,6]);
X_pred[8,5] := (A_mat[5,1] * X_pred[7,1]) + (A_mat[5,2] * X_pred[7,2]) + (A_mat[5,3] * X_pred[7,3]) + (A_mat[5,4] * X_pred[7,4]) + (A_mat[5,5] * X_pred[7,5]) + (A_mat[5,6] * X_pred[7,6]) + (A_mat[5,7] * X_pred[7,7]) + (A_mat[5,8] * X_pred[7,8]) + (B_mat[5,1] * U_seq[7,1]) + (B_mat[5,2] * U_seq[7,2]) + (B_mat[5,3] * U_seq[7,3]) + (B_mat[5,4] * U_seq[7,4]) + (B_mat[5,5] * U_seq[7,5]) + (B_mat[5,6] * U_seq[7,6]);
X_pred[8,6] := (A_mat[6,1] * X_pred[7,1]) + (A_mat[6,2] * X_pred[7,2]) + (A_mat[6,3] * X_pred[7,3]) + (A_mat[6,4] * X_pred[7,4]) + (A_mat[6,5] * X_pred[7,5]) + (A_mat[6,6] * X_pred[7,6]) + (A_mat[6,7] * X_pred[7,7]) + (A_mat[6,8] * X_pred[7,8]) + (B_mat[6,1] * U_seq[7,1]) + (B_mat[6,2] * U_seq[7,2]) + (B_mat[6,3] * U_seq[7,3]) + (B_mat[6,4] * U_seq[7,4]) + (B_mat[6,5] * U_seq[7,5]) + (B_mat[6,6] * U_seq[7,6]);
X_pred[8,7] := (A_mat[7,1] * X_pred[7,1]) + (A_mat[7,2] * X_pred[7,2]) + (A_mat[7,3] * X_pred[7,3]) + (A_mat[7,4] * X_pred[7,4]) + (A_mat[7,5] * X_pred[7,5]) + (A_mat[7,6] * X_pred[7,6]) + (A_mat[7,7] * X_pred[7,7]) + (A_mat[7,8] * X_pred[7,8]) + (B_mat[7,1] * U_seq[7,1]) + (B_mat[7,2] * U_seq[7,2]) + (B_mat[7,3] * U_seq[7,3]) + (B_mat[7,4] * U_seq[7,4]) + (B_mat[7,5] * U_seq[7,5]) + (B_mat[7,6] * U_seq[7,6]);
X_pred[8,8] := (A_mat[8,1] * X_pred[7,1]) + (A_mat[8,2] * X_pred[7,2]) + (A_mat[8,3] * X_pred[7,3]) + (A_mat[8,4] * X_pred[7,4]) + (A_mat[8,5] * X_pred[7,5]) + (A_mat[8,6] * X_pred[7,6]) + (A_mat[8,7] * X_pred[7,7]) + (A_mat[8,8] * X_pred[7,8]) + (B_mat[8,1] * U_seq[7,1]) + (B_mat[8,2] * U_seq[7,2]) + (B_mat[8,3] * U_seq[7,3]) + (B_mat[8,4] * U_seq[7,4]) + (B_mat[8,5] * U_seq[7,5]) + (B_mat[8,6] * U_seq[7,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[7,1] - x_ref[1]) * (X_pred[7,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[7,2] - x_ref[2]) * (X_pred[7,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[7,3] - x_ref[3]) * (X_pred[7,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[7,4] - x_ref[4]) * (X_pred[7,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[7,5] - x_ref[5]) * (X_pred[7,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[7,6] - x_ref[6]) * (X_pred[7,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[7,7] - x_ref[7]) * (X_pred[7,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[7,8] - x_ref[8]) * (X_pred[7,8] - x_ref[8])) + (R_mpc[1] * U_seq[7,1] * U_seq[7,1]) + (R_mpc[2] * U_seq[7,2] * U_seq[7,2]) + (R_mpc[3] * U_seq[7,3] * U_seq[7,3]) + (R_mpc[4] * U_seq[7,4] * U_seq[7,4]) + (R_mpc[5] * U_seq[7,5] * U_seq[7,5]) + (R_mpc[6] * U_seq[7,6] * U_seq[7,6]);
IF X_pred[8,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[8,3] - 1280.0) * (X_pred[8,3] - 1280.0);
END_IF;
IF X_pred[8,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[8,6] - 3500.0) * (X_pred[8,6] - 3500.0);
END_IF;

rTerminalCost := (P_mpc[1] * (X_pred[8,1] - x_ref[1]) * (X_pred[8,1] - x_ref[1])) + (P_mpc[2] * (X_pred[8,2] - x_ref[2]) * (X_pred[8,2] - x_ref[2])) + (P_mpc[3] * (X_pred[8,3] - x_ref[3]) * (X_pred[8,3] - x_ref[3])) + (P_mpc[4] * (X_pred[8,4] - x_ref[4]) * (X_pred[8,4] - x_ref[4])) + (P_mpc[5] * (X_pred[8,5] - x_ref[5]) * (X_pred[8,5] - x_ref[5])) + (P_mpc[6] * (X_pred[8,6] - x_ref[6]) * (X_pred[8,6] - x_ref[6])) + (P_mpc[7] * (X_pred[8,7] - x_ref[7]) * (X_pred[8,7] - x_ref[7])) + (P_mpc[8] * (X_pred[8,8] - x_ref[8]) * (X_pred[8,8] - x_ref[8]));
rMPC_OptCost_J := rStageCostAccum + rTerminalCost + rSoftConstraintPenalty;

(* Iteration 1, Backward Adjoint Co-State Initialization at k = 8 *)
Lambda_adj[8,1] := 2.0 * P_mpc[1] * (X_pred[8,1] - x_ref[1]);
Lambda_adj[8,2] := 2.0 * P_mpc[2] * (X_pred[8,2] - x_ref[2]);
Lambda_adj[8,3] := 2.0 * P_mpc[3] * (X_pred[8,3] - x_ref[3]);
Lambda_adj[8,4] := 2.0 * P_mpc[4] * (X_pred[8,4] - x_ref[4]);
Lambda_adj[8,5] := 2.0 * P_mpc[5] * (X_pred[8,5] - x_ref[5]);
Lambda_adj[8,6] := 2.0 * P_mpc[6] * (X_pred[8,6] - x_ref[6]);
Lambda_adj[8,7] := 2.0 * P_mpc[7] * (X_pred[8,7] - x_ref[7]);
Lambda_adj[8,8] := 2.0 * P_mpc[8] * (X_pred[8,8] - x_ref[8]);

(* Iteration 1, Adjoint & Gradient Step k = 7 *)
Lambda_adj[7,1] := (2.0 * Q_mpc[1] * (X_pred[7,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[8,1]) + (A_mat[2,1] * Lambda_adj[8,2]) + (A_mat[3,1] * Lambda_adj[8,3]) + (A_mat[4,1] * Lambda_adj[8,4]) + (A_mat[5,1] * Lambda_adj[8,5]) + (A_mat[6,1] * Lambda_adj[8,6]) + (A_mat[7,1] * Lambda_adj[8,7]) + (A_mat[8,1] * Lambda_adj[8,8]);
Lambda_adj[7,2] := (2.0 * Q_mpc[2] * (X_pred[7,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[8,1]) + (A_mat[2,2] * Lambda_adj[8,2]) + (A_mat[3,2] * Lambda_adj[8,3]) + (A_mat[4,2] * Lambda_adj[8,4]) + (A_mat[5,2] * Lambda_adj[8,5]) + (A_mat[6,2] * Lambda_adj[8,6]) + (A_mat[7,2] * Lambda_adj[8,7]) + (A_mat[8,2] * Lambda_adj[8,8]);
Lambda_adj[7,3] := (2.0 * Q_mpc[3] * (X_pred[7,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[8,1]) + (A_mat[2,3] * Lambda_adj[8,2]) + (A_mat[3,3] * Lambda_adj[8,3]) + (A_mat[4,3] * Lambda_adj[8,4]) + (A_mat[5,3] * Lambda_adj[8,5]) + (A_mat[6,3] * Lambda_adj[8,6]) + (A_mat[7,3] * Lambda_adj[8,7]) + (A_mat[8,3] * Lambda_adj[8,8]);
Lambda_adj[7,4] := (2.0 * Q_mpc[4] * (X_pred[7,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[8,1]) + (A_mat[2,4] * Lambda_adj[8,2]) + (A_mat[3,4] * Lambda_adj[8,3]) + (A_mat[4,4] * Lambda_adj[8,4]) + (A_mat[5,4] * Lambda_adj[8,5]) + (A_mat[6,4] * Lambda_adj[8,6]) + (A_mat[7,4] * Lambda_adj[8,7]) + (A_mat[8,4] * Lambda_adj[8,8]);
Lambda_adj[7,5] := (2.0 * Q_mpc[5] * (X_pred[7,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[8,1]) + (A_mat[2,5] * Lambda_adj[8,2]) + (A_mat[3,5] * Lambda_adj[8,3]) + (A_mat[4,5] * Lambda_adj[8,4]) + (A_mat[5,5] * Lambda_adj[8,5]) + (A_mat[6,5] * Lambda_adj[8,6]) + (A_mat[7,5] * Lambda_adj[8,7]) + (A_mat[8,5] * Lambda_adj[8,8]);
Lambda_adj[7,6] := (2.0 * Q_mpc[6] * (X_pred[7,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[8,1]) + (A_mat[2,6] * Lambda_adj[8,2]) + (A_mat[3,6] * Lambda_adj[8,3]) + (A_mat[4,6] * Lambda_adj[8,4]) + (A_mat[5,6] * Lambda_adj[8,5]) + (A_mat[6,6] * Lambda_adj[8,6]) + (A_mat[7,6] * Lambda_adj[8,7]) + (A_mat[8,6] * Lambda_adj[8,8]);
Lambda_adj[7,7] := (2.0 * Q_mpc[7] * (X_pred[7,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[8,1]) + (A_mat[2,7] * Lambda_adj[8,2]) + (A_mat[3,7] * Lambda_adj[8,3]) + (A_mat[4,7] * Lambda_adj[8,4]) + (A_mat[5,7] * Lambda_adj[8,5]) + (A_mat[6,7] * Lambda_adj[8,6]) + (A_mat[7,7] * Lambda_adj[8,7]) + (A_mat[8,7] * Lambda_adj[8,8]);
Lambda_adj[7,8] := (2.0 * Q_mpc[8] * (X_pred[7,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[8,1]) + (A_mat[2,8] * Lambda_adj[8,2]) + (A_mat[3,8] * Lambda_adj[8,3]) + (A_mat[4,8] * Lambda_adj[8,4]) + (A_mat[5,8] * Lambda_adj[8,5]) + (A_mat[6,8] * Lambda_adj[8,6]) + (A_mat[7,8] * Lambda_adj[8,7]) + (A_mat[8,8] * Lambda_adj[8,8]);
Grad_U[7,1] := (2.0 * R_mpc[1] * U_seq[7,1]) + (2.0 * Rd_mpc[1] * (U_seq[7,1] - U_seq[6,1])) + (B_mat[1,1] * Lambda_adj[8,1]) + (B_mat[2,1] * Lambda_adj[8,2]) + (B_mat[3,1] * Lambda_adj[8,3]) + (B_mat[4,1] * Lambda_adj[8,4]) + (B_mat[5,1] * Lambda_adj[8,5]) + (B_mat[6,1] * Lambda_adj[8,6]) + (B_mat[7,1] * Lambda_adj[8,7]) + (B_mat[8,1] * Lambda_adj[8,8]);
U_seq[7,1] := U_seq[7,1] - (rPgdStepSize * Grad_U[7,1]);
IF U_seq[7,1] > U_max_box[1] THEN U_seq[7,1] := U_max_box[1]; END_IF;
IF U_seq[7,1] < U_min_box[1] THEN U_seq[7,1] := U_min_box[1]; END_IF;
IF (U_seq[7,1] - U_seq[6,1]) > dU_slew_max[1] THEN
    U_seq[7,1] := U_seq[6,1] + dU_slew_max[1];
ELSIF (U_seq[7,1] - U_seq[6,1]) < -dU_slew_max[1] THEN
    U_seq[7,1] := U_seq[6,1] - dU_slew_max[1];
END_IF;
Grad_U[7,2] := (2.0 * R_mpc[2] * U_seq[7,2]) + (2.0 * Rd_mpc[2] * (U_seq[7,2] - U_seq[6,2])) + (B_mat[1,2] * Lambda_adj[8,1]) + (B_mat[2,2] * Lambda_adj[8,2]) + (B_mat[3,2] * Lambda_adj[8,3]) + (B_mat[4,2] * Lambda_adj[8,4]) + (B_mat[5,2] * Lambda_adj[8,5]) + (B_mat[6,2] * Lambda_adj[8,6]) + (B_mat[7,2] * Lambda_adj[8,7]) + (B_mat[8,2] * Lambda_adj[8,8]);
U_seq[7,2] := U_seq[7,2] - (rPgdStepSize * Grad_U[7,2]);
IF U_seq[7,2] > U_max_box[2] THEN U_seq[7,2] := U_max_box[2]; END_IF;
IF U_seq[7,2] < U_min_box[2] THEN U_seq[7,2] := U_min_box[2]; END_IF;
IF (U_seq[7,2] - U_seq[6,2]) > dU_slew_max[2] THEN
    U_seq[7,2] := U_seq[6,2] + dU_slew_max[2];
ELSIF (U_seq[7,2] - U_seq[6,2]) < -dU_slew_max[2] THEN
    U_seq[7,2] := U_seq[6,2] - dU_slew_max[2];
END_IF;
Grad_U[7,3] := (2.0 * R_mpc[3] * U_seq[7,3]) + (2.0 * Rd_mpc[3] * (U_seq[7,3] - U_seq[6,3])) + (B_mat[1,3] * Lambda_adj[8,1]) + (B_mat[2,3] * Lambda_adj[8,2]) + (B_mat[3,3] * Lambda_adj[8,3]) + (B_mat[4,3] * Lambda_adj[8,4]) + (B_mat[5,3] * Lambda_adj[8,5]) + (B_mat[6,3] * Lambda_adj[8,6]) + (B_mat[7,3] * Lambda_adj[8,7]) + (B_mat[8,3] * Lambda_adj[8,8]);
U_seq[7,3] := U_seq[7,3] - (rPgdStepSize * Grad_U[7,3]);
IF U_seq[7,3] > U_max_box[3] THEN U_seq[7,3] := U_max_box[3]; END_IF;
IF U_seq[7,3] < U_min_box[3] THEN U_seq[7,3] := U_min_box[3]; END_IF;
IF (U_seq[7,3] - U_seq[6,3]) > dU_slew_max[3] THEN
    U_seq[7,3] := U_seq[6,3] + dU_slew_max[3];
ELSIF (U_seq[7,3] - U_seq[6,3]) < -dU_slew_max[3] THEN
    U_seq[7,3] := U_seq[6,3] - dU_slew_max[3];
END_IF;
Grad_U[7,4] := (2.0 * R_mpc[4] * U_seq[7,4]) + (2.0 * Rd_mpc[4] * (U_seq[7,4] - U_seq[6,4])) + (B_mat[1,4] * Lambda_adj[8,1]) + (B_mat[2,4] * Lambda_adj[8,2]) + (B_mat[3,4] * Lambda_adj[8,3]) + (B_mat[4,4] * Lambda_adj[8,4]) + (B_mat[5,4] * Lambda_adj[8,5]) + (B_mat[6,4] * Lambda_adj[8,6]) + (B_mat[7,4] * Lambda_adj[8,7]) + (B_mat[8,4] * Lambda_adj[8,8]);
U_seq[7,4] := U_seq[7,4] - (rPgdStepSize * Grad_U[7,4]);
IF U_seq[7,4] > U_max_box[4] THEN U_seq[7,4] := U_max_box[4]; END_IF;
IF U_seq[7,4] < U_min_box[4] THEN U_seq[7,4] := U_min_box[4]; END_IF;
IF (U_seq[7,4] - U_seq[6,4]) > dU_slew_max[4] THEN
    U_seq[7,4] := U_seq[6,4] + dU_slew_max[4];
ELSIF (U_seq[7,4] - U_seq[6,4]) < -dU_slew_max[4] THEN
    U_seq[7,4] := U_seq[6,4] - dU_slew_max[4];
END_IF;
Grad_U[7,5] := (2.0 * R_mpc[5] * U_seq[7,5]) + (2.0 * Rd_mpc[5] * (U_seq[7,5] - U_seq[6,5])) + (B_mat[1,5] * Lambda_adj[8,1]) + (B_mat[2,5] * Lambda_adj[8,2]) + (B_mat[3,5] * Lambda_adj[8,3]) + (B_mat[4,5] * Lambda_adj[8,4]) + (B_mat[5,5] * Lambda_adj[8,5]) + (B_mat[6,5] * Lambda_adj[8,6]) + (B_mat[7,5] * Lambda_adj[8,7]) + (B_mat[8,5] * Lambda_adj[8,8]);
U_seq[7,5] := U_seq[7,5] - (rPgdStepSize * Grad_U[7,5]);
IF U_seq[7,5] > U_max_box[5] THEN U_seq[7,5] := U_max_box[5]; END_IF;
IF U_seq[7,5] < U_min_box[5] THEN U_seq[7,5] := U_min_box[5]; END_IF;
IF (U_seq[7,5] - U_seq[6,5]) > dU_slew_max[5] THEN
    U_seq[7,5] := U_seq[6,5] + dU_slew_max[5];
ELSIF (U_seq[7,5] - U_seq[6,5]) < -dU_slew_max[5] THEN
    U_seq[7,5] := U_seq[6,5] - dU_slew_max[5];
END_IF;
Grad_U[7,6] := (2.0 * R_mpc[6] * U_seq[7,6]) + (2.0 * Rd_mpc[6] * (U_seq[7,6] - U_seq[6,6])) + (B_mat[1,6] * Lambda_adj[8,1]) + (B_mat[2,6] * Lambda_adj[8,2]) + (B_mat[3,6] * Lambda_adj[8,3]) + (B_mat[4,6] * Lambda_adj[8,4]) + (B_mat[5,6] * Lambda_adj[8,5]) + (B_mat[6,6] * Lambda_adj[8,6]) + (B_mat[7,6] * Lambda_adj[8,7]) + (B_mat[8,6] * Lambda_adj[8,8]);
U_seq[7,6] := U_seq[7,6] - (rPgdStepSize * Grad_U[7,6]);
IF U_seq[7,6] > U_max_box[6] THEN U_seq[7,6] := U_max_box[6]; END_IF;
IF U_seq[7,6] < U_min_box[6] THEN U_seq[7,6] := U_min_box[6]; END_IF;
IF (U_seq[7,6] - U_seq[6,6]) > dU_slew_max[6] THEN
    U_seq[7,6] := U_seq[6,6] + dU_slew_max[6];
ELSIF (U_seq[7,6] - U_seq[6,6]) < -dU_slew_max[6] THEN
    U_seq[7,6] := U_seq[6,6] - dU_slew_max[6];
END_IF;

(* Iteration 1, Adjoint & Gradient Step k = 6 *)
Lambda_adj[6,1] := (2.0 * Q_mpc[1] * (X_pred[6,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[7,1]) + (A_mat[2,1] * Lambda_adj[7,2]) + (A_mat[3,1] * Lambda_adj[7,3]) + (A_mat[4,1] * Lambda_adj[7,4]) + (A_mat[5,1] * Lambda_adj[7,5]) + (A_mat[6,1] * Lambda_adj[7,6]) + (A_mat[7,1] * Lambda_adj[7,7]) + (A_mat[8,1] * Lambda_adj[7,8]);
Lambda_adj[6,2] := (2.0 * Q_mpc[2] * (X_pred[6,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[7,1]) + (A_mat[2,2] * Lambda_adj[7,2]) + (A_mat[3,2] * Lambda_adj[7,3]) + (A_mat[4,2] * Lambda_adj[7,4]) + (A_mat[5,2] * Lambda_adj[7,5]) + (A_mat[6,2] * Lambda_adj[7,6]) + (A_mat[7,2] * Lambda_adj[7,7]) + (A_mat[8,2] * Lambda_adj[7,8]);
Lambda_adj[6,3] := (2.0 * Q_mpc[3] * (X_pred[6,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[7,1]) + (A_mat[2,3] * Lambda_adj[7,2]) + (A_mat[3,3] * Lambda_adj[7,3]) + (A_mat[4,3] * Lambda_adj[7,4]) + (A_mat[5,3] * Lambda_adj[7,5]) + (A_mat[6,3] * Lambda_adj[7,6]) + (A_mat[7,3] * Lambda_adj[7,7]) + (A_mat[8,3] * Lambda_adj[7,8]);
Lambda_adj[6,4] := (2.0 * Q_mpc[4] * (X_pred[6,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[7,1]) + (A_mat[2,4] * Lambda_adj[7,2]) + (A_mat[3,4] * Lambda_adj[7,3]) + (A_mat[4,4] * Lambda_adj[7,4]) + (A_mat[5,4] * Lambda_adj[7,5]) + (A_mat[6,4] * Lambda_adj[7,6]) + (A_mat[7,4] * Lambda_adj[7,7]) + (A_mat[8,4] * Lambda_adj[7,8]);
Lambda_adj[6,5] := (2.0 * Q_mpc[5] * (X_pred[6,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[7,1]) + (A_mat[2,5] * Lambda_adj[7,2]) + (A_mat[3,5] * Lambda_adj[7,3]) + (A_mat[4,5] * Lambda_adj[7,4]) + (A_mat[5,5] * Lambda_adj[7,5]) + (A_mat[6,5] * Lambda_adj[7,6]) + (A_mat[7,5] * Lambda_adj[7,7]) + (A_mat[8,5] * Lambda_adj[7,8]);
Lambda_adj[6,6] := (2.0 * Q_mpc[6] * (X_pred[6,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[7,1]) + (A_mat[2,6] * Lambda_adj[7,2]) + (A_mat[3,6] * Lambda_adj[7,3]) + (A_mat[4,6] * Lambda_adj[7,4]) + (A_mat[5,6] * Lambda_adj[7,5]) + (A_mat[6,6] * Lambda_adj[7,6]) + (A_mat[7,6] * Lambda_adj[7,7]) + (A_mat[8,6] * Lambda_adj[7,8]);
Lambda_adj[6,7] := (2.0 * Q_mpc[7] * (X_pred[6,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[7,1]) + (A_mat[2,7] * Lambda_adj[7,2]) + (A_mat[3,7] * Lambda_adj[7,3]) + (A_mat[4,7] * Lambda_adj[7,4]) + (A_mat[5,7] * Lambda_adj[7,5]) + (A_mat[6,7] * Lambda_adj[7,6]) + (A_mat[7,7] * Lambda_adj[7,7]) + (A_mat[8,7] * Lambda_adj[7,8]);
Lambda_adj[6,8] := (2.0 * Q_mpc[8] * (X_pred[6,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[7,1]) + (A_mat[2,8] * Lambda_adj[7,2]) + (A_mat[3,8] * Lambda_adj[7,3]) + (A_mat[4,8] * Lambda_adj[7,4]) + (A_mat[5,8] * Lambda_adj[7,5]) + (A_mat[6,8] * Lambda_adj[7,6]) + (A_mat[7,8] * Lambda_adj[7,7]) + (A_mat[8,8] * Lambda_adj[7,8]);
Grad_U[6,1] := (2.0 * R_mpc[1] * U_seq[6,1]) + (2.0 * Rd_mpc[1] * (U_seq[6,1] - U_seq[5,1])) + (B_mat[1,1] * Lambda_adj[7,1]) + (B_mat[2,1] * Lambda_adj[7,2]) + (B_mat[3,1] * Lambda_adj[7,3]) + (B_mat[4,1] * Lambda_adj[7,4]) + (B_mat[5,1] * Lambda_adj[7,5]) + (B_mat[6,1] * Lambda_adj[7,6]) + (B_mat[7,1] * Lambda_adj[7,7]) + (B_mat[8,1] * Lambda_adj[7,8]);
U_seq[6,1] := U_seq[6,1] - (rPgdStepSize * Grad_U[6,1]);
IF U_seq[6,1] > U_max_box[1] THEN U_seq[6,1] := U_max_box[1]; END_IF;
IF U_seq[6,1] < U_min_box[1] THEN U_seq[6,1] := U_min_box[1]; END_IF;
IF (U_seq[6,1] - U_seq[5,1]) > dU_slew_max[1] THEN
    U_seq[6,1] := U_seq[5,1] + dU_slew_max[1];
ELSIF (U_seq[6,1] - U_seq[5,1]) < -dU_slew_max[1] THEN
    U_seq[6,1] := U_seq[5,1] - dU_slew_max[1];
END_IF;
Grad_U[6,2] := (2.0 * R_mpc[2] * U_seq[6,2]) + (2.0 * Rd_mpc[2] * (U_seq[6,2] - U_seq[5,2])) + (B_mat[1,2] * Lambda_adj[7,1]) + (B_mat[2,2] * Lambda_adj[7,2]) + (B_mat[3,2] * Lambda_adj[7,3]) + (B_mat[4,2] * Lambda_adj[7,4]) + (B_mat[5,2] * Lambda_adj[7,5]) + (B_mat[6,2] * Lambda_adj[7,6]) + (B_mat[7,2] * Lambda_adj[7,7]) + (B_mat[8,2] * Lambda_adj[7,8]);
U_seq[6,2] := U_seq[6,2] - (rPgdStepSize * Grad_U[6,2]);
IF U_seq[6,2] > U_max_box[2] THEN U_seq[6,2] := U_max_box[2]; END_IF;
IF U_seq[6,2] < U_min_box[2] THEN U_seq[6,2] := U_min_box[2]; END_IF;
IF (U_seq[6,2] - U_seq[5,2]) > dU_slew_max[2] THEN
    U_seq[6,2] := U_seq[5,2] + dU_slew_max[2];
ELSIF (U_seq[6,2] - U_seq[5,2]) < -dU_slew_max[2] THEN
    U_seq[6,2] := U_seq[5,2] - dU_slew_max[2];
END_IF;
Grad_U[6,3] := (2.0 * R_mpc[3] * U_seq[6,3]) + (2.0 * Rd_mpc[3] * (U_seq[6,3] - U_seq[5,3])) + (B_mat[1,3] * Lambda_adj[7,1]) + (B_mat[2,3] * Lambda_adj[7,2]) + (B_mat[3,3] * Lambda_adj[7,3]) + (B_mat[4,3] * Lambda_adj[7,4]) + (B_mat[5,3] * Lambda_adj[7,5]) + (B_mat[6,3] * Lambda_adj[7,6]) + (B_mat[7,3] * Lambda_adj[7,7]) + (B_mat[8,3] * Lambda_adj[7,8]);
U_seq[6,3] := U_seq[6,3] - (rPgdStepSize * Grad_U[6,3]);
IF U_seq[6,3] > U_max_box[3] THEN U_seq[6,3] := U_max_box[3]; END_IF;
IF U_seq[6,3] < U_min_box[3] THEN U_seq[6,3] := U_min_box[3]; END_IF;
IF (U_seq[6,3] - U_seq[5,3]) > dU_slew_max[3] THEN
    U_seq[6,3] := U_seq[5,3] + dU_slew_max[3];
ELSIF (U_seq[6,3] - U_seq[5,3]) < -dU_slew_max[3] THEN
    U_seq[6,3] := U_seq[5,3] - dU_slew_max[3];
END_IF;
Grad_U[6,4] := (2.0 * R_mpc[4] * U_seq[6,4]) + (2.0 * Rd_mpc[4] * (U_seq[6,4] - U_seq[5,4])) + (B_mat[1,4] * Lambda_adj[7,1]) + (B_mat[2,4] * Lambda_adj[7,2]) + (B_mat[3,4] * Lambda_adj[7,3]) + (B_mat[4,4] * Lambda_adj[7,4]) + (B_mat[5,4] * Lambda_adj[7,5]) + (B_mat[6,4] * Lambda_adj[7,6]) + (B_mat[7,4] * Lambda_adj[7,7]) + (B_mat[8,4] * Lambda_adj[7,8]);
U_seq[6,4] := U_seq[6,4] - (rPgdStepSize * Grad_U[6,4]);
IF U_seq[6,4] > U_max_box[4] THEN U_seq[6,4] := U_max_box[4]; END_IF;
IF U_seq[6,4] < U_min_box[4] THEN U_seq[6,4] := U_min_box[4]; END_IF;
IF (U_seq[6,4] - U_seq[5,4]) > dU_slew_max[4] THEN
    U_seq[6,4] := U_seq[5,4] + dU_slew_max[4];
ELSIF (U_seq[6,4] - U_seq[5,4]) < -dU_slew_max[4] THEN
    U_seq[6,4] := U_seq[5,4] - dU_slew_max[4];
END_IF;
Grad_U[6,5] := (2.0 * R_mpc[5] * U_seq[6,5]) + (2.0 * Rd_mpc[5] * (U_seq[6,5] - U_seq[5,5])) + (B_mat[1,5] * Lambda_adj[7,1]) + (B_mat[2,5] * Lambda_adj[7,2]) + (B_mat[3,5] * Lambda_adj[7,3]) + (B_mat[4,5] * Lambda_adj[7,4]) + (B_mat[5,5] * Lambda_adj[7,5]) + (B_mat[6,5] * Lambda_adj[7,6]) + (B_mat[7,5] * Lambda_adj[7,7]) + (B_mat[8,5] * Lambda_adj[7,8]);
U_seq[6,5] := U_seq[6,5] - (rPgdStepSize * Grad_U[6,5]);
IF U_seq[6,5] > U_max_box[5] THEN U_seq[6,5] := U_max_box[5]; END_IF;
IF U_seq[6,5] < U_min_box[5] THEN U_seq[6,5] := U_min_box[5]; END_IF;
IF (U_seq[6,5] - U_seq[5,5]) > dU_slew_max[5] THEN
    U_seq[6,5] := U_seq[5,5] + dU_slew_max[5];
ELSIF (U_seq[6,5] - U_seq[5,5]) < -dU_slew_max[5] THEN
    U_seq[6,5] := U_seq[5,5] - dU_slew_max[5];
END_IF;
Grad_U[6,6] := (2.0 * R_mpc[6] * U_seq[6,6]) + (2.0 * Rd_mpc[6] * (U_seq[6,6] - U_seq[5,6])) + (B_mat[1,6] * Lambda_adj[7,1]) + (B_mat[2,6] * Lambda_adj[7,2]) + (B_mat[3,6] * Lambda_adj[7,3]) + (B_mat[4,6] * Lambda_adj[7,4]) + (B_mat[5,6] * Lambda_adj[7,5]) + (B_mat[6,6] * Lambda_adj[7,6]) + (B_mat[7,6] * Lambda_adj[7,7]) + (B_mat[8,6] * Lambda_adj[7,8]);
U_seq[6,6] := U_seq[6,6] - (rPgdStepSize * Grad_U[6,6]);
IF U_seq[6,6] > U_max_box[6] THEN U_seq[6,6] := U_max_box[6]; END_IF;
IF U_seq[6,6] < U_min_box[6] THEN U_seq[6,6] := U_min_box[6]; END_IF;
IF (U_seq[6,6] - U_seq[5,6]) > dU_slew_max[6] THEN
    U_seq[6,6] := U_seq[5,6] + dU_slew_max[6];
ELSIF (U_seq[6,6] - U_seq[5,6]) < -dU_slew_max[6] THEN
    U_seq[6,6] := U_seq[5,6] - dU_slew_max[6];
END_IF;

(* Iteration 1, Adjoint & Gradient Step k = 5 *)
Lambda_adj[5,1] := (2.0 * Q_mpc[1] * (X_pred[5,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[6,1]) + (A_mat[2,1] * Lambda_adj[6,2]) + (A_mat[3,1] * Lambda_adj[6,3]) + (A_mat[4,1] * Lambda_adj[6,4]) + (A_mat[5,1] * Lambda_adj[6,5]) + (A_mat[6,1] * Lambda_adj[6,6]) + (A_mat[7,1] * Lambda_adj[6,7]) + (A_mat[8,1] * Lambda_adj[6,8]);
Lambda_adj[5,2] := (2.0 * Q_mpc[2] * (X_pred[5,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[6,1]) + (A_mat[2,2] * Lambda_adj[6,2]) + (A_mat[3,2] * Lambda_adj[6,3]) + (A_mat[4,2] * Lambda_adj[6,4]) + (A_mat[5,2] * Lambda_adj[6,5]) + (A_mat[6,2] * Lambda_adj[6,6]) + (A_mat[7,2] * Lambda_adj[6,7]) + (A_mat[8,2] * Lambda_adj[6,8]);
Lambda_adj[5,3] := (2.0 * Q_mpc[3] * (X_pred[5,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[6,1]) + (A_mat[2,3] * Lambda_adj[6,2]) + (A_mat[3,3] * Lambda_adj[6,3]) + (A_mat[4,3] * Lambda_adj[6,4]) + (A_mat[5,3] * Lambda_adj[6,5]) + (A_mat[6,3] * Lambda_adj[6,6]) + (A_mat[7,3] * Lambda_adj[6,7]) + (A_mat[8,3] * Lambda_adj[6,8]);
Lambda_adj[5,4] := (2.0 * Q_mpc[4] * (X_pred[5,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[6,1]) + (A_mat[2,4] * Lambda_adj[6,2]) + (A_mat[3,4] * Lambda_adj[6,3]) + (A_mat[4,4] * Lambda_adj[6,4]) + (A_mat[5,4] * Lambda_adj[6,5]) + (A_mat[6,4] * Lambda_adj[6,6]) + (A_mat[7,4] * Lambda_adj[6,7]) + (A_mat[8,4] * Lambda_adj[6,8]);
Lambda_adj[5,5] := (2.0 * Q_mpc[5] * (X_pred[5,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[6,1]) + (A_mat[2,5] * Lambda_adj[6,2]) + (A_mat[3,5] * Lambda_adj[6,3]) + (A_mat[4,5] * Lambda_adj[6,4]) + (A_mat[5,5] * Lambda_adj[6,5]) + (A_mat[6,5] * Lambda_adj[6,6]) + (A_mat[7,5] * Lambda_adj[6,7]) + (A_mat[8,5] * Lambda_adj[6,8]);
Lambda_adj[5,6] := (2.0 * Q_mpc[6] * (X_pred[5,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[6,1]) + (A_mat[2,6] * Lambda_adj[6,2]) + (A_mat[3,6] * Lambda_adj[6,3]) + (A_mat[4,6] * Lambda_adj[6,4]) + (A_mat[5,6] * Lambda_adj[6,5]) + (A_mat[6,6] * Lambda_adj[6,6]) + (A_mat[7,6] * Lambda_adj[6,7]) + (A_mat[8,6] * Lambda_adj[6,8]);
Lambda_adj[5,7] := (2.0 * Q_mpc[7] * (X_pred[5,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[6,1]) + (A_mat[2,7] * Lambda_adj[6,2]) + (A_mat[3,7] * Lambda_adj[6,3]) + (A_mat[4,7] * Lambda_adj[6,4]) + (A_mat[5,7] * Lambda_adj[6,5]) + (A_mat[6,7] * Lambda_adj[6,6]) + (A_mat[7,7] * Lambda_adj[6,7]) + (A_mat[8,7] * Lambda_adj[6,8]);
Lambda_adj[5,8] := (2.0 * Q_mpc[8] * (X_pred[5,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[6,1]) + (A_mat[2,8] * Lambda_adj[6,2]) + (A_mat[3,8] * Lambda_adj[6,3]) + (A_mat[4,8] * Lambda_adj[6,4]) + (A_mat[5,8] * Lambda_adj[6,5]) + (A_mat[6,8] * Lambda_adj[6,6]) + (A_mat[7,8] * Lambda_adj[6,7]) + (A_mat[8,8] * Lambda_adj[6,8]);
Grad_U[5,1] := (2.0 * R_mpc[1] * U_seq[5,1]) + (2.0 * Rd_mpc[1] * (U_seq[5,1] - U_seq[4,1])) + (B_mat[1,1] * Lambda_adj[6,1]) + (B_mat[2,1] * Lambda_adj[6,2]) + (B_mat[3,1] * Lambda_adj[6,3]) + (B_mat[4,1] * Lambda_adj[6,4]) + (B_mat[5,1] * Lambda_adj[6,5]) + (B_mat[6,1] * Lambda_adj[6,6]) + (B_mat[7,1] * Lambda_adj[6,7]) + (B_mat[8,1] * Lambda_adj[6,8]);
U_seq[5,1] := U_seq[5,1] - (rPgdStepSize * Grad_U[5,1]);
IF U_seq[5,1] > U_max_box[1] THEN U_seq[5,1] := U_max_box[1]; END_IF;
IF U_seq[5,1] < U_min_box[1] THEN U_seq[5,1] := U_min_box[1]; END_IF;
IF (U_seq[5,1] - U_seq[4,1]) > dU_slew_max[1] THEN
    U_seq[5,1] := U_seq[4,1] + dU_slew_max[1];
ELSIF (U_seq[5,1] - U_seq[4,1]) < -dU_slew_max[1] THEN
    U_seq[5,1] := U_seq[4,1] - dU_slew_max[1];
END_IF;
Grad_U[5,2] := (2.0 * R_mpc[2] * U_seq[5,2]) + (2.0 * Rd_mpc[2] * (U_seq[5,2] - U_seq[4,2])) + (B_mat[1,2] * Lambda_adj[6,1]) + (B_mat[2,2] * Lambda_adj[6,2]) + (B_mat[3,2] * Lambda_adj[6,3]) + (B_mat[4,2] * Lambda_adj[6,4]) + (B_mat[5,2] * Lambda_adj[6,5]) + (B_mat[6,2] * Lambda_adj[6,6]) + (B_mat[7,2] * Lambda_adj[6,7]) + (B_mat[8,2] * Lambda_adj[6,8]);
U_seq[5,2] := U_seq[5,2] - (rPgdStepSize * Grad_U[5,2]);
IF U_seq[5,2] > U_max_box[2] THEN U_seq[5,2] := U_max_box[2]; END_IF;
IF U_seq[5,2] < U_min_box[2] THEN U_seq[5,2] := U_min_box[2]; END_IF;
IF (U_seq[5,2] - U_seq[4,2]) > dU_slew_max[2] THEN
    U_seq[5,2] := U_seq[4,2] + dU_slew_max[2];
ELSIF (U_seq[5,2] - U_seq[4,2]) < -dU_slew_max[2] THEN
    U_seq[5,2] := U_seq[4,2] - dU_slew_max[2];
END_IF;
Grad_U[5,3] := (2.0 * R_mpc[3] * U_seq[5,3]) + (2.0 * Rd_mpc[3] * (U_seq[5,3] - U_seq[4,3])) + (B_mat[1,3] * Lambda_adj[6,1]) + (B_mat[2,3] * Lambda_adj[6,2]) + (B_mat[3,3] * Lambda_adj[6,3]) + (B_mat[4,3] * Lambda_adj[6,4]) + (B_mat[5,3] * Lambda_adj[6,5]) + (B_mat[6,3] * Lambda_adj[6,6]) + (B_mat[7,3] * Lambda_adj[6,7]) + (B_mat[8,3] * Lambda_adj[6,8]);
U_seq[5,3] := U_seq[5,3] - (rPgdStepSize * Grad_U[5,3]);
IF U_seq[5,3] > U_max_box[3] THEN U_seq[5,3] := U_max_box[3]; END_IF;
IF U_seq[5,3] < U_min_box[3] THEN U_seq[5,3] := U_min_box[3]; END_IF;
IF (U_seq[5,3] - U_seq[4,3]) > dU_slew_max[3] THEN
    U_seq[5,3] := U_seq[4,3] + dU_slew_max[3];
ELSIF (U_seq[5,3] - U_seq[4,3]) < -dU_slew_max[3] THEN
    U_seq[5,3] := U_seq[4,3] - dU_slew_max[3];
END_IF;
Grad_U[5,4] := (2.0 * R_mpc[4] * U_seq[5,4]) + (2.0 * Rd_mpc[4] * (U_seq[5,4] - U_seq[4,4])) + (B_mat[1,4] * Lambda_adj[6,1]) + (B_mat[2,4] * Lambda_adj[6,2]) + (B_mat[3,4] * Lambda_adj[6,3]) + (B_mat[4,4] * Lambda_adj[6,4]) + (B_mat[5,4] * Lambda_adj[6,5]) + (B_mat[6,4] * Lambda_adj[6,6]) + (B_mat[7,4] * Lambda_adj[6,7]) + (B_mat[8,4] * Lambda_adj[6,8]);
U_seq[5,4] := U_seq[5,4] - (rPgdStepSize * Grad_U[5,4]);
IF U_seq[5,4] > U_max_box[4] THEN U_seq[5,4] := U_max_box[4]; END_IF;
IF U_seq[5,4] < U_min_box[4] THEN U_seq[5,4] := U_min_box[4]; END_IF;
IF (U_seq[5,4] - U_seq[4,4]) > dU_slew_max[4] THEN
    U_seq[5,4] := U_seq[4,4] + dU_slew_max[4];
ELSIF (U_seq[5,4] - U_seq[4,4]) < -dU_slew_max[4] THEN
    U_seq[5,4] := U_seq[4,4] - dU_slew_max[4];
END_IF;
Grad_U[5,5] := (2.0 * R_mpc[5] * U_seq[5,5]) + (2.0 * Rd_mpc[5] * (U_seq[5,5] - U_seq[4,5])) + (B_mat[1,5] * Lambda_adj[6,1]) + (B_mat[2,5] * Lambda_adj[6,2]) + (B_mat[3,5] * Lambda_adj[6,3]) + (B_mat[4,5] * Lambda_adj[6,4]) + (B_mat[5,5] * Lambda_adj[6,5]) + (B_mat[6,5] * Lambda_adj[6,6]) + (B_mat[7,5] * Lambda_adj[6,7]) + (B_mat[8,5] * Lambda_adj[6,8]);
U_seq[5,5] := U_seq[5,5] - (rPgdStepSize * Grad_U[5,5]);
IF U_seq[5,5] > U_max_box[5] THEN U_seq[5,5] := U_max_box[5]; END_IF;
IF U_seq[5,5] < U_min_box[5] THEN U_seq[5,5] := U_min_box[5]; END_IF;
IF (U_seq[5,5] - U_seq[4,5]) > dU_slew_max[5] THEN
    U_seq[5,5] := U_seq[4,5] + dU_slew_max[5];
ELSIF (U_seq[5,5] - U_seq[4,5]) < -dU_slew_max[5] THEN
    U_seq[5,5] := U_seq[4,5] - dU_slew_max[5];
END_IF;
Grad_U[5,6] := (2.0 * R_mpc[6] * U_seq[5,6]) + (2.0 * Rd_mpc[6] * (U_seq[5,6] - U_seq[4,6])) + (B_mat[1,6] * Lambda_adj[6,1]) + (B_mat[2,6] * Lambda_adj[6,2]) + (B_mat[3,6] * Lambda_adj[6,3]) + (B_mat[4,6] * Lambda_adj[6,4]) + (B_mat[5,6] * Lambda_adj[6,5]) + (B_mat[6,6] * Lambda_adj[6,6]) + (B_mat[7,6] * Lambda_adj[6,7]) + (B_mat[8,6] * Lambda_adj[6,8]);
U_seq[5,6] := U_seq[5,6] - (rPgdStepSize * Grad_U[5,6]);
IF U_seq[5,6] > U_max_box[6] THEN U_seq[5,6] := U_max_box[6]; END_IF;
IF U_seq[5,6] < U_min_box[6] THEN U_seq[5,6] := U_min_box[6]; END_IF;
IF (U_seq[5,6] - U_seq[4,6]) > dU_slew_max[6] THEN
    U_seq[5,6] := U_seq[4,6] + dU_slew_max[6];
ELSIF (U_seq[5,6] - U_seq[4,6]) < -dU_slew_max[6] THEN
    U_seq[5,6] := U_seq[4,6] - dU_slew_max[6];
END_IF;

(* Iteration 1, Adjoint & Gradient Step k = 4 *)
Lambda_adj[4,1] := (2.0 * Q_mpc[1] * (X_pred[4,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[5,1]) + (A_mat[2,1] * Lambda_adj[5,2]) + (A_mat[3,1] * Lambda_adj[5,3]) + (A_mat[4,1] * Lambda_adj[5,4]) + (A_mat[5,1] * Lambda_adj[5,5]) + (A_mat[6,1] * Lambda_adj[5,6]) + (A_mat[7,1] * Lambda_adj[5,7]) + (A_mat[8,1] * Lambda_adj[5,8]);
Lambda_adj[4,2] := (2.0 * Q_mpc[2] * (X_pred[4,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[5,1]) + (A_mat[2,2] * Lambda_adj[5,2]) + (A_mat[3,2] * Lambda_adj[5,3]) + (A_mat[4,2] * Lambda_adj[5,4]) + (A_mat[5,2] * Lambda_adj[5,5]) + (A_mat[6,2] * Lambda_adj[5,6]) + (A_mat[7,2] * Lambda_adj[5,7]) + (A_mat[8,2] * Lambda_adj[5,8]);
Lambda_adj[4,3] := (2.0 * Q_mpc[3] * (X_pred[4,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[5,1]) + (A_mat[2,3] * Lambda_adj[5,2]) + (A_mat[3,3] * Lambda_adj[5,3]) + (A_mat[4,3] * Lambda_adj[5,4]) + (A_mat[5,3] * Lambda_adj[5,5]) + (A_mat[6,3] * Lambda_adj[5,6]) + (A_mat[7,3] * Lambda_adj[5,7]) + (A_mat[8,3] * Lambda_adj[5,8]);
Lambda_adj[4,4] := (2.0 * Q_mpc[4] * (X_pred[4,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[5,1]) + (A_mat[2,4] * Lambda_adj[5,2]) + (A_mat[3,4] * Lambda_adj[5,3]) + (A_mat[4,4] * Lambda_adj[5,4]) + (A_mat[5,4] * Lambda_adj[5,5]) + (A_mat[6,4] * Lambda_adj[5,6]) + (A_mat[7,4] * Lambda_adj[5,7]) + (A_mat[8,4] * Lambda_adj[5,8]);
Lambda_adj[4,5] := (2.0 * Q_mpc[5] * (X_pred[4,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[5,1]) + (A_mat[2,5] * Lambda_adj[5,2]) + (A_mat[3,5] * Lambda_adj[5,3]) + (A_mat[4,5] * Lambda_adj[5,4]) + (A_mat[5,5] * Lambda_adj[5,5]) + (A_mat[6,5] * Lambda_adj[5,6]) + (A_mat[7,5] * Lambda_adj[5,7]) + (A_mat[8,5] * Lambda_adj[5,8]);
Lambda_adj[4,6] := (2.0 * Q_mpc[6] * (X_pred[4,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[5,1]) + (A_mat[2,6] * Lambda_adj[5,2]) + (A_mat[3,6] * Lambda_adj[5,3]) + (A_mat[4,6] * Lambda_adj[5,4]) + (A_mat[5,6] * Lambda_adj[5,5]) + (A_mat[6,6] * Lambda_adj[5,6]) + (A_mat[7,6] * Lambda_adj[5,7]) + (A_mat[8,6] * Lambda_adj[5,8]);
Lambda_adj[4,7] := (2.0 * Q_mpc[7] * (X_pred[4,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[5,1]) + (A_mat[2,7] * Lambda_adj[5,2]) + (A_mat[3,7] * Lambda_adj[5,3]) + (A_mat[4,7] * Lambda_adj[5,4]) + (A_mat[5,7] * Lambda_adj[5,5]) + (A_mat[6,7] * Lambda_adj[5,6]) + (A_mat[7,7] * Lambda_adj[5,7]) + (A_mat[8,7] * Lambda_adj[5,8]);
Lambda_adj[4,8] := (2.0 * Q_mpc[8] * (X_pred[4,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[5,1]) + (A_mat[2,8] * Lambda_adj[5,2]) + (A_mat[3,8] * Lambda_adj[5,3]) + (A_mat[4,8] * Lambda_adj[5,4]) + (A_mat[5,8] * Lambda_adj[5,5]) + (A_mat[6,8] * Lambda_adj[5,6]) + (A_mat[7,8] * Lambda_adj[5,7]) + (A_mat[8,8] * Lambda_adj[5,8]);
Grad_U[4,1] := (2.0 * R_mpc[1] * U_seq[4,1]) + (2.0 * Rd_mpc[1] * (U_seq[4,1] - U_seq[3,1])) + (B_mat[1,1] * Lambda_adj[5,1]) + (B_mat[2,1] * Lambda_adj[5,2]) + (B_mat[3,1] * Lambda_adj[5,3]) + (B_mat[4,1] * Lambda_adj[5,4]) + (B_mat[5,1] * Lambda_adj[5,5]) + (B_mat[6,1] * Lambda_adj[5,6]) + (B_mat[7,1] * Lambda_adj[5,7]) + (B_mat[8,1] * Lambda_adj[5,8]);
U_seq[4,1] := U_seq[4,1] - (rPgdStepSize * Grad_U[4,1]);
IF U_seq[4,1] > U_max_box[1] THEN U_seq[4,1] := U_max_box[1]; END_IF;
IF U_seq[4,1] < U_min_box[1] THEN U_seq[4,1] := U_min_box[1]; END_IF;
IF (U_seq[4,1] - U_seq[3,1]) > dU_slew_max[1] THEN
    U_seq[4,1] := U_seq[3,1] + dU_slew_max[1];
ELSIF (U_seq[4,1] - U_seq[3,1]) < -dU_slew_max[1] THEN
    U_seq[4,1] := U_seq[3,1] - dU_slew_max[1];
END_IF;
Grad_U[4,2] := (2.0 * R_mpc[2] * U_seq[4,2]) + (2.0 * Rd_mpc[2] * (U_seq[4,2] - U_seq[3,2])) + (B_mat[1,2] * Lambda_adj[5,1]) + (B_mat[2,2] * Lambda_adj[5,2]) + (B_mat[3,2] * Lambda_adj[5,3]) + (B_mat[4,2] * Lambda_adj[5,4]) + (B_mat[5,2] * Lambda_adj[5,5]) + (B_mat[6,2] * Lambda_adj[5,6]) + (B_mat[7,2] * Lambda_adj[5,7]) + (B_mat[8,2] * Lambda_adj[5,8]);
U_seq[4,2] := U_seq[4,2] - (rPgdStepSize * Grad_U[4,2]);
IF U_seq[4,2] > U_max_box[2] THEN U_seq[4,2] := U_max_box[2]; END_IF;
IF U_seq[4,2] < U_min_box[2] THEN U_seq[4,2] := U_min_box[2]; END_IF;
IF (U_seq[4,2] - U_seq[3,2]) > dU_slew_max[2] THEN
    U_seq[4,2] := U_seq[3,2] + dU_slew_max[2];
ELSIF (U_seq[4,2] - U_seq[3,2]) < -dU_slew_max[2] THEN
    U_seq[4,2] := U_seq[3,2] - dU_slew_max[2];
END_IF;
Grad_U[4,3] := (2.0 * R_mpc[3] * U_seq[4,3]) + (2.0 * Rd_mpc[3] * (U_seq[4,3] - U_seq[3,3])) + (B_mat[1,3] * Lambda_adj[5,1]) + (B_mat[2,3] * Lambda_adj[5,2]) + (B_mat[3,3] * Lambda_adj[5,3]) + (B_mat[4,3] * Lambda_adj[5,4]) + (B_mat[5,3] * Lambda_adj[5,5]) + (B_mat[6,3] * Lambda_adj[5,6]) + (B_mat[7,3] * Lambda_adj[5,7]) + (B_mat[8,3] * Lambda_adj[5,8]);
U_seq[4,3] := U_seq[4,3] - (rPgdStepSize * Grad_U[4,3]);
IF U_seq[4,3] > U_max_box[3] THEN U_seq[4,3] := U_max_box[3]; END_IF;
IF U_seq[4,3] < U_min_box[3] THEN U_seq[4,3] := U_min_box[3]; END_IF;
IF (U_seq[4,3] - U_seq[3,3]) > dU_slew_max[3] THEN
    U_seq[4,3] := U_seq[3,3] + dU_slew_max[3];
ELSIF (U_seq[4,3] - U_seq[3,3]) < -dU_slew_max[3] THEN
    U_seq[4,3] := U_seq[3,3] - dU_slew_max[3];
END_IF;
Grad_U[4,4] := (2.0 * R_mpc[4] * U_seq[4,4]) + (2.0 * Rd_mpc[4] * (U_seq[4,4] - U_seq[3,4])) + (B_mat[1,4] * Lambda_adj[5,1]) + (B_mat[2,4] * Lambda_adj[5,2]) + (B_mat[3,4] * Lambda_adj[5,3]) + (B_mat[4,4] * Lambda_adj[5,4]) + (B_mat[5,4] * Lambda_adj[5,5]) + (B_mat[6,4] * Lambda_adj[5,6]) + (B_mat[7,4] * Lambda_adj[5,7]) + (B_mat[8,4] * Lambda_adj[5,8]);
U_seq[4,4] := U_seq[4,4] - (rPgdStepSize * Grad_U[4,4]);
IF U_seq[4,4] > U_max_box[4] THEN U_seq[4,4] := U_max_box[4]; END_IF;
IF U_seq[4,4] < U_min_box[4] THEN U_seq[4,4] := U_min_box[4]; END_IF;
IF (U_seq[4,4] - U_seq[3,4]) > dU_slew_max[4] THEN
    U_seq[4,4] := U_seq[3,4] + dU_slew_max[4];
ELSIF (U_seq[4,4] - U_seq[3,4]) < -dU_slew_max[4] THEN
    U_seq[4,4] := U_seq[3,4] - dU_slew_max[4];
END_IF;
Grad_U[4,5] := (2.0 * R_mpc[5] * U_seq[4,5]) + (2.0 * Rd_mpc[5] * (U_seq[4,5] - U_seq[3,5])) + (B_mat[1,5] * Lambda_adj[5,1]) + (B_mat[2,5] * Lambda_adj[5,2]) + (B_mat[3,5] * Lambda_adj[5,3]) + (B_mat[4,5] * Lambda_adj[5,4]) + (B_mat[5,5] * Lambda_adj[5,5]) + (B_mat[6,5] * Lambda_adj[5,6]) + (B_mat[7,5] * Lambda_adj[5,7]) + (B_mat[8,5] * Lambda_adj[5,8]);
U_seq[4,5] := U_seq[4,5] - (rPgdStepSize * Grad_U[4,5]);
IF U_seq[4,5] > U_max_box[5] THEN U_seq[4,5] := U_max_box[5]; END_IF;
IF U_seq[4,5] < U_min_box[5] THEN U_seq[4,5] := U_min_box[5]; END_IF;
IF (U_seq[4,5] - U_seq[3,5]) > dU_slew_max[5] THEN
    U_seq[4,5] := U_seq[3,5] + dU_slew_max[5];
ELSIF (U_seq[4,5] - U_seq[3,5]) < -dU_slew_max[5] THEN
    U_seq[4,5] := U_seq[3,5] - dU_slew_max[5];
END_IF;
Grad_U[4,6] := (2.0 * R_mpc[6] * U_seq[4,6]) + (2.0 * Rd_mpc[6] * (U_seq[4,6] - U_seq[3,6])) + (B_mat[1,6] * Lambda_adj[5,1]) + (B_mat[2,6] * Lambda_adj[5,2]) + (B_mat[3,6] * Lambda_adj[5,3]) + (B_mat[4,6] * Lambda_adj[5,4]) + (B_mat[5,6] * Lambda_adj[5,5]) + (B_mat[6,6] * Lambda_adj[5,6]) + (B_mat[7,6] * Lambda_adj[5,7]) + (B_mat[8,6] * Lambda_adj[5,8]);
U_seq[4,6] := U_seq[4,6] - (rPgdStepSize * Grad_U[4,6]);
IF U_seq[4,6] > U_max_box[6] THEN U_seq[4,6] := U_max_box[6]; END_IF;
IF U_seq[4,6] < U_min_box[6] THEN U_seq[4,6] := U_min_box[6]; END_IF;
IF (U_seq[4,6] - U_seq[3,6]) > dU_slew_max[6] THEN
    U_seq[4,6] := U_seq[3,6] + dU_slew_max[6];
ELSIF (U_seq[4,6] - U_seq[3,6]) < -dU_slew_max[6] THEN
    U_seq[4,6] := U_seq[3,6] - dU_slew_max[6];
END_IF;

(* Iteration 1, Adjoint & Gradient Step k = 3 *)
Lambda_adj[3,1] := (2.0 * Q_mpc[1] * (X_pred[3,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[4,1]) + (A_mat[2,1] * Lambda_adj[4,2]) + (A_mat[3,1] * Lambda_adj[4,3]) + (A_mat[4,1] * Lambda_adj[4,4]) + (A_mat[5,1] * Lambda_adj[4,5]) + (A_mat[6,1] * Lambda_adj[4,6]) + (A_mat[7,1] * Lambda_adj[4,7]) + (A_mat[8,1] * Lambda_adj[4,8]);
Lambda_adj[3,2] := (2.0 * Q_mpc[2] * (X_pred[3,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[4,1]) + (A_mat[2,2] * Lambda_adj[4,2]) + (A_mat[3,2] * Lambda_adj[4,3]) + (A_mat[4,2] * Lambda_adj[4,4]) + (A_mat[5,2] * Lambda_adj[4,5]) + (A_mat[6,2] * Lambda_adj[4,6]) + (A_mat[7,2] * Lambda_adj[4,7]) + (A_mat[8,2] * Lambda_adj[4,8]);
Lambda_adj[3,3] := (2.0 * Q_mpc[3] * (X_pred[3,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[4,1]) + (A_mat[2,3] * Lambda_adj[4,2]) + (A_mat[3,3] * Lambda_adj[4,3]) + (A_mat[4,3] * Lambda_adj[4,4]) + (A_mat[5,3] * Lambda_adj[4,5]) + (A_mat[6,3] * Lambda_adj[4,6]) + (A_mat[7,3] * Lambda_adj[4,7]) + (A_mat[8,3] * Lambda_adj[4,8]);
Lambda_adj[3,4] := (2.0 * Q_mpc[4] * (X_pred[3,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[4,1]) + (A_mat[2,4] * Lambda_adj[4,2]) + (A_mat[3,4] * Lambda_adj[4,3]) + (A_mat[4,4] * Lambda_adj[4,4]) + (A_mat[5,4] * Lambda_adj[4,5]) + (A_mat[6,4] * Lambda_adj[4,6]) + (A_mat[7,4] * Lambda_adj[4,7]) + (A_mat[8,4] * Lambda_adj[4,8]);
Lambda_adj[3,5] := (2.0 * Q_mpc[5] * (X_pred[3,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[4,1]) + (A_mat[2,5] * Lambda_adj[4,2]) + (A_mat[3,5] * Lambda_adj[4,3]) + (A_mat[4,5] * Lambda_adj[4,4]) + (A_mat[5,5] * Lambda_adj[4,5]) + (A_mat[6,5] * Lambda_adj[4,6]) + (A_mat[7,5] * Lambda_adj[4,7]) + (A_mat[8,5] * Lambda_adj[4,8]);
Lambda_adj[3,6] := (2.0 * Q_mpc[6] * (X_pred[3,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[4,1]) + (A_mat[2,6] * Lambda_adj[4,2]) + (A_mat[3,6] * Lambda_adj[4,3]) + (A_mat[4,6] * Lambda_adj[4,4]) + (A_mat[5,6] * Lambda_adj[4,5]) + (A_mat[6,6] * Lambda_adj[4,6]) + (A_mat[7,6] * Lambda_adj[4,7]) + (A_mat[8,6] * Lambda_adj[4,8]);
Lambda_adj[3,7] := (2.0 * Q_mpc[7] * (X_pred[3,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[4,1]) + (A_mat[2,7] * Lambda_adj[4,2]) + (A_mat[3,7] * Lambda_adj[4,3]) + (A_mat[4,7] * Lambda_adj[4,4]) + (A_mat[5,7] * Lambda_adj[4,5]) + (A_mat[6,7] * Lambda_adj[4,6]) + (A_mat[7,7] * Lambda_adj[4,7]) + (A_mat[8,7] * Lambda_adj[4,8]);
Lambda_adj[3,8] := (2.0 * Q_mpc[8] * (X_pred[3,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[4,1]) + (A_mat[2,8] * Lambda_adj[4,2]) + (A_mat[3,8] * Lambda_adj[4,3]) + (A_mat[4,8] * Lambda_adj[4,4]) + (A_mat[5,8] * Lambda_adj[4,5]) + (A_mat[6,8] * Lambda_adj[4,6]) + (A_mat[7,8] * Lambda_adj[4,7]) + (A_mat[8,8] * Lambda_adj[4,8]);
Grad_U[3,1] := (2.0 * R_mpc[1] * U_seq[3,1]) + (2.0 * Rd_mpc[1] * (U_seq[3,1] - U_seq[2,1])) + (B_mat[1,1] * Lambda_adj[4,1]) + (B_mat[2,1] * Lambda_adj[4,2]) + (B_mat[3,1] * Lambda_adj[4,3]) + (B_mat[4,1] * Lambda_adj[4,4]) + (B_mat[5,1] * Lambda_adj[4,5]) + (B_mat[6,1] * Lambda_adj[4,6]) + (B_mat[7,1] * Lambda_adj[4,7]) + (B_mat[8,1] * Lambda_adj[4,8]);
U_seq[3,1] := U_seq[3,1] - (rPgdStepSize * Grad_U[3,1]);
IF U_seq[3,1] > U_max_box[1] THEN U_seq[3,1] := U_max_box[1]; END_IF;
IF U_seq[3,1] < U_min_box[1] THEN U_seq[3,1] := U_min_box[1]; END_IF;
IF (U_seq[3,1] - U_seq[2,1]) > dU_slew_max[1] THEN
    U_seq[3,1] := U_seq[2,1] + dU_slew_max[1];
ELSIF (U_seq[3,1] - U_seq[2,1]) < -dU_slew_max[1] THEN
    U_seq[3,1] := U_seq[2,1] - dU_slew_max[1];
END_IF;
Grad_U[3,2] := (2.0 * R_mpc[2] * U_seq[3,2]) + (2.0 * Rd_mpc[2] * (U_seq[3,2] - U_seq[2,2])) + (B_mat[1,2] * Lambda_adj[4,1]) + (B_mat[2,2] * Lambda_adj[4,2]) + (B_mat[3,2] * Lambda_adj[4,3]) + (B_mat[4,2] * Lambda_adj[4,4]) + (B_mat[5,2] * Lambda_adj[4,5]) + (B_mat[6,2] * Lambda_adj[4,6]) + (B_mat[7,2] * Lambda_adj[4,7]) + (B_mat[8,2] * Lambda_adj[4,8]);
U_seq[3,2] := U_seq[3,2] - (rPgdStepSize * Grad_U[3,2]);
IF U_seq[3,2] > U_max_box[2] THEN U_seq[3,2] := U_max_box[2]; END_IF;
IF U_seq[3,2] < U_min_box[2] THEN U_seq[3,2] := U_min_box[2]; END_IF;
IF (U_seq[3,2] - U_seq[2,2]) > dU_slew_max[2] THEN
    U_seq[3,2] := U_seq[2,2] + dU_slew_max[2];
ELSIF (U_seq[3,2] - U_seq[2,2]) < -dU_slew_max[2] THEN
    U_seq[3,2] := U_seq[2,2] - dU_slew_max[2];
END_IF;
Grad_U[3,3] := (2.0 * R_mpc[3] * U_seq[3,3]) + (2.0 * Rd_mpc[3] * (U_seq[3,3] - U_seq[2,3])) + (B_mat[1,3] * Lambda_adj[4,1]) + (B_mat[2,3] * Lambda_adj[4,2]) + (B_mat[3,3] * Lambda_adj[4,3]) + (B_mat[4,3] * Lambda_adj[4,4]) + (B_mat[5,3] * Lambda_adj[4,5]) + (B_mat[6,3] * Lambda_adj[4,6]) + (B_mat[7,3] * Lambda_adj[4,7]) + (B_mat[8,3] * Lambda_adj[4,8]);
U_seq[3,3] := U_seq[3,3] - (rPgdStepSize * Grad_U[3,3]);
IF U_seq[3,3] > U_max_box[3] THEN U_seq[3,3] := U_max_box[3]; END_IF;
IF U_seq[3,3] < U_min_box[3] THEN U_seq[3,3] := U_min_box[3]; END_IF;
IF (U_seq[3,3] - U_seq[2,3]) > dU_slew_max[3] THEN
    U_seq[3,3] := U_seq[2,3] + dU_slew_max[3];
ELSIF (U_seq[3,3] - U_seq[2,3]) < -dU_slew_max[3] THEN
    U_seq[3,3] := U_seq[2,3] - dU_slew_max[3];
END_IF;
Grad_U[3,4] := (2.0 * R_mpc[4] * U_seq[3,4]) + (2.0 * Rd_mpc[4] * (U_seq[3,4] - U_seq[2,4])) + (B_mat[1,4] * Lambda_adj[4,1]) + (B_mat[2,4] * Lambda_adj[4,2]) + (B_mat[3,4] * Lambda_adj[4,3]) + (B_mat[4,4] * Lambda_adj[4,4]) + (B_mat[5,4] * Lambda_adj[4,5]) + (B_mat[6,4] * Lambda_adj[4,6]) + (B_mat[7,4] * Lambda_adj[4,7]) + (B_mat[8,4] * Lambda_adj[4,8]);
U_seq[3,4] := U_seq[3,4] - (rPgdStepSize * Grad_U[3,4]);
IF U_seq[3,4] > U_max_box[4] THEN U_seq[3,4] := U_max_box[4]; END_IF;
IF U_seq[3,4] < U_min_box[4] THEN U_seq[3,4] := U_min_box[4]; END_IF;
IF (U_seq[3,4] - U_seq[2,4]) > dU_slew_max[4] THEN
    U_seq[3,4] := U_seq[2,4] + dU_slew_max[4];
ELSIF (U_seq[3,4] - U_seq[2,4]) < -dU_slew_max[4] THEN
    U_seq[3,4] := U_seq[2,4] - dU_slew_max[4];
END_IF;
Grad_U[3,5] := (2.0 * R_mpc[5] * U_seq[3,5]) + (2.0 * Rd_mpc[5] * (U_seq[3,5] - U_seq[2,5])) + (B_mat[1,5] * Lambda_adj[4,1]) + (B_mat[2,5] * Lambda_adj[4,2]) + (B_mat[3,5] * Lambda_adj[4,3]) + (B_mat[4,5] * Lambda_adj[4,4]) + (B_mat[5,5] * Lambda_adj[4,5]) + (B_mat[6,5] * Lambda_adj[4,6]) + (B_mat[7,5] * Lambda_adj[4,7]) + (B_mat[8,5] * Lambda_adj[4,8]);
U_seq[3,5] := U_seq[3,5] - (rPgdStepSize * Grad_U[3,5]);
IF U_seq[3,5] > U_max_box[5] THEN U_seq[3,5] := U_max_box[5]; END_IF;
IF U_seq[3,5] < U_min_box[5] THEN U_seq[3,5] := U_min_box[5]; END_IF;
IF (U_seq[3,5] - U_seq[2,5]) > dU_slew_max[5] THEN
    U_seq[3,5] := U_seq[2,5] + dU_slew_max[5];
ELSIF (U_seq[3,5] - U_seq[2,5]) < -dU_slew_max[5] THEN
    U_seq[3,5] := U_seq[2,5] - dU_slew_max[5];
END_IF;
Grad_U[3,6] := (2.0 * R_mpc[6] * U_seq[3,6]) + (2.0 * Rd_mpc[6] * (U_seq[3,6] - U_seq[2,6])) + (B_mat[1,6] * Lambda_adj[4,1]) + (B_mat[2,6] * Lambda_adj[4,2]) + (B_mat[3,6] * Lambda_adj[4,3]) + (B_mat[4,6] * Lambda_adj[4,4]) + (B_mat[5,6] * Lambda_adj[4,5]) + (B_mat[6,6] * Lambda_adj[4,6]) + (B_mat[7,6] * Lambda_adj[4,7]) + (B_mat[8,6] * Lambda_adj[4,8]);
U_seq[3,6] := U_seq[3,6] - (rPgdStepSize * Grad_U[3,6]);
IF U_seq[3,6] > U_max_box[6] THEN U_seq[3,6] := U_max_box[6]; END_IF;
IF U_seq[3,6] < U_min_box[6] THEN U_seq[3,6] := U_min_box[6]; END_IF;
IF (U_seq[3,6] - U_seq[2,6]) > dU_slew_max[6] THEN
    U_seq[3,6] := U_seq[2,6] + dU_slew_max[6];
ELSIF (U_seq[3,6] - U_seq[2,6]) < -dU_slew_max[6] THEN
    U_seq[3,6] := U_seq[2,6] - dU_slew_max[6];
END_IF;

(* Iteration 1, Adjoint & Gradient Step k = 2 *)
Lambda_adj[2,1] := (2.0 * Q_mpc[1] * (X_pred[2,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[3,1]) + (A_mat[2,1] * Lambda_adj[3,2]) + (A_mat[3,1] * Lambda_adj[3,3]) + (A_mat[4,1] * Lambda_adj[3,4]) + (A_mat[5,1] * Lambda_adj[3,5]) + (A_mat[6,1] * Lambda_adj[3,6]) + (A_mat[7,1] * Lambda_adj[3,7]) + (A_mat[8,1] * Lambda_adj[3,8]);
Lambda_adj[2,2] := (2.0 * Q_mpc[2] * (X_pred[2,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[3,1]) + (A_mat[2,2] * Lambda_adj[3,2]) + (A_mat[3,2] * Lambda_adj[3,3]) + (A_mat[4,2] * Lambda_adj[3,4]) + (A_mat[5,2] * Lambda_adj[3,5]) + (A_mat[6,2] * Lambda_adj[3,6]) + (A_mat[7,2] * Lambda_adj[3,7]) + (A_mat[8,2] * Lambda_adj[3,8]);
Lambda_adj[2,3] := (2.0 * Q_mpc[3] * (X_pred[2,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[3,1]) + (A_mat[2,3] * Lambda_adj[3,2]) + (A_mat[3,3] * Lambda_adj[3,3]) + (A_mat[4,3] * Lambda_adj[3,4]) + (A_mat[5,3] * Lambda_adj[3,5]) + (A_mat[6,3] * Lambda_adj[3,6]) + (A_mat[7,3] * Lambda_adj[3,7]) + (A_mat[8,3] * Lambda_adj[3,8]);
Lambda_adj[2,4] := (2.0 * Q_mpc[4] * (X_pred[2,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[3,1]) + (A_mat[2,4] * Lambda_adj[3,2]) + (A_mat[3,4] * Lambda_adj[3,3]) + (A_mat[4,4] * Lambda_adj[3,4]) + (A_mat[5,4] * Lambda_adj[3,5]) + (A_mat[6,4] * Lambda_adj[3,6]) + (A_mat[7,4] * Lambda_adj[3,7]) + (A_mat[8,4] * Lambda_adj[3,8]);
Lambda_adj[2,5] := (2.0 * Q_mpc[5] * (X_pred[2,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[3,1]) + (A_mat[2,5] * Lambda_adj[3,2]) + (A_mat[3,5] * Lambda_adj[3,3]) + (A_mat[4,5] * Lambda_adj[3,4]) + (A_mat[5,5] * Lambda_adj[3,5]) + (A_mat[6,5] * Lambda_adj[3,6]) + (A_mat[7,5] * Lambda_adj[3,7]) + (A_mat[8,5] * Lambda_adj[3,8]);
Lambda_adj[2,6] := (2.0 * Q_mpc[6] * (X_pred[2,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[3,1]) + (A_mat[2,6] * Lambda_adj[3,2]) + (A_mat[3,6] * Lambda_adj[3,3]) + (A_mat[4,6] * Lambda_adj[3,4]) + (A_mat[5,6] * Lambda_adj[3,5]) + (A_mat[6,6] * Lambda_adj[3,6]) + (A_mat[7,6] * Lambda_adj[3,7]) + (A_mat[8,6] * Lambda_adj[3,8]);
Lambda_adj[2,7] := (2.0 * Q_mpc[7] * (X_pred[2,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[3,1]) + (A_mat[2,7] * Lambda_adj[3,2]) + (A_mat[3,7] * Lambda_adj[3,3]) + (A_mat[4,7] * Lambda_adj[3,4]) + (A_mat[5,7] * Lambda_adj[3,5]) + (A_mat[6,7] * Lambda_adj[3,6]) + (A_mat[7,7] * Lambda_adj[3,7]) + (A_mat[8,7] * Lambda_adj[3,8]);
Lambda_adj[2,8] := (2.0 * Q_mpc[8] * (X_pred[2,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[3,1]) + (A_mat[2,8] * Lambda_adj[3,2]) + (A_mat[3,8] * Lambda_adj[3,3]) + (A_mat[4,8] * Lambda_adj[3,4]) + (A_mat[5,8] * Lambda_adj[3,5]) + (A_mat[6,8] * Lambda_adj[3,6]) + (A_mat[7,8] * Lambda_adj[3,7]) + (A_mat[8,8] * Lambda_adj[3,8]);
Grad_U[2,1] := (2.0 * R_mpc[1] * U_seq[2,1]) + (2.0 * Rd_mpc[1] * (U_seq[2,1] - U_seq[1,1])) + (B_mat[1,1] * Lambda_adj[3,1]) + (B_mat[2,1] * Lambda_adj[3,2]) + (B_mat[3,1] * Lambda_adj[3,3]) + (B_mat[4,1] * Lambda_adj[3,4]) + (B_mat[5,1] * Lambda_adj[3,5]) + (B_mat[6,1] * Lambda_adj[3,6]) + (B_mat[7,1] * Lambda_adj[3,7]) + (B_mat[8,1] * Lambda_adj[3,8]);
U_seq[2,1] := U_seq[2,1] - (rPgdStepSize * Grad_U[2,1]);
IF U_seq[2,1] > U_max_box[1] THEN U_seq[2,1] := U_max_box[1]; END_IF;
IF U_seq[2,1] < U_min_box[1] THEN U_seq[2,1] := U_min_box[1]; END_IF;
IF (U_seq[2,1] - U_seq[1,1]) > dU_slew_max[1] THEN
    U_seq[2,1] := U_seq[1,1] + dU_slew_max[1];
ELSIF (U_seq[2,1] - U_seq[1,1]) < -dU_slew_max[1] THEN
    U_seq[2,1] := U_seq[1,1] - dU_slew_max[1];
END_IF;
Grad_U[2,2] := (2.0 * R_mpc[2] * U_seq[2,2]) + (2.0 * Rd_mpc[2] * (U_seq[2,2] - U_seq[1,2])) + (B_mat[1,2] * Lambda_adj[3,1]) + (B_mat[2,2] * Lambda_adj[3,2]) + (B_mat[3,2] * Lambda_adj[3,3]) + (B_mat[4,2] * Lambda_adj[3,4]) + (B_mat[5,2] * Lambda_adj[3,5]) + (B_mat[6,2] * Lambda_adj[3,6]) + (B_mat[7,2] * Lambda_adj[3,7]) + (B_mat[8,2] * Lambda_adj[3,8]);
U_seq[2,2] := U_seq[2,2] - (rPgdStepSize * Grad_U[2,2]);
IF U_seq[2,2] > U_max_box[2] THEN U_seq[2,2] := U_max_box[2]; END_IF;
IF U_seq[2,2] < U_min_box[2] THEN U_seq[2,2] := U_min_box[2]; END_IF;
IF (U_seq[2,2] - U_seq[1,2]) > dU_slew_max[2] THEN
    U_seq[2,2] := U_seq[1,2] + dU_slew_max[2];
ELSIF (U_seq[2,2] - U_seq[1,2]) < -dU_slew_max[2] THEN
    U_seq[2,2] := U_seq[1,2] - dU_slew_max[2];
END_IF;
Grad_U[2,3] := (2.0 * R_mpc[3] * U_seq[2,3]) + (2.0 * Rd_mpc[3] * (U_seq[2,3] - U_seq[1,3])) + (B_mat[1,3] * Lambda_adj[3,1]) + (B_mat[2,3] * Lambda_adj[3,2]) + (B_mat[3,3] * Lambda_adj[3,3]) + (B_mat[4,3] * Lambda_adj[3,4]) + (B_mat[5,3] * Lambda_adj[3,5]) + (B_mat[6,3] * Lambda_adj[3,6]) + (B_mat[7,3] * Lambda_adj[3,7]) + (B_mat[8,3] * Lambda_adj[3,8]);
U_seq[2,3] := U_seq[2,3] - (rPgdStepSize * Grad_U[2,3]);
IF U_seq[2,3] > U_max_box[3] THEN U_seq[2,3] := U_max_box[3]; END_IF;
IF U_seq[2,3] < U_min_box[3] THEN U_seq[2,3] := U_min_box[3]; END_IF;
IF (U_seq[2,3] - U_seq[1,3]) > dU_slew_max[3] THEN
    U_seq[2,3] := U_seq[1,3] + dU_slew_max[3];
ELSIF (U_seq[2,3] - U_seq[1,3]) < -dU_slew_max[3] THEN
    U_seq[2,3] := U_seq[1,3] - dU_slew_max[3];
END_IF;
Grad_U[2,4] := (2.0 * R_mpc[4] * U_seq[2,4]) + (2.0 * Rd_mpc[4] * (U_seq[2,4] - U_seq[1,4])) + (B_mat[1,4] * Lambda_adj[3,1]) + (B_mat[2,4] * Lambda_adj[3,2]) + (B_mat[3,4] * Lambda_adj[3,3]) + (B_mat[4,4] * Lambda_adj[3,4]) + (B_mat[5,4] * Lambda_adj[3,5]) + (B_mat[6,4] * Lambda_adj[3,6]) + (B_mat[7,4] * Lambda_adj[3,7]) + (B_mat[8,4] * Lambda_adj[3,8]);
U_seq[2,4] := U_seq[2,4] - (rPgdStepSize * Grad_U[2,4]);
IF U_seq[2,4] > U_max_box[4] THEN U_seq[2,4] := U_max_box[4]; END_IF;
IF U_seq[2,4] < U_min_box[4] THEN U_seq[2,4] := U_min_box[4]; END_IF;
IF (U_seq[2,4] - U_seq[1,4]) > dU_slew_max[4] THEN
    U_seq[2,4] := U_seq[1,4] + dU_slew_max[4];
ELSIF (U_seq[2,4] - U_seq[1,4]) < -dU_slew_max[4] THEN
    U_seq[2,4] := U_seq[1,4] - dU_slew_max[4];
END_IF;
Grad_U[2,5] := (2.0 * R_mpc[5] * U_seq[2,5]) + (2.0 * Rd_mpc[5] * (U_seq[2,5] - U_seq[1,5])) + (B_mat[1,5] * Lambda_adj[3,1]) + (B_mat[2,5] * Lambda_adj[3,2]) + (B_mat[3,5] * Lambda_adj[3,3]) + (B_mat[4,5] * Lambda_adj[3,4]) + (B_mat[5,5] * Lambda_adj[3,5]) + (B_mat[6,5] * Lambda_adj[3,6]) + (B_mat[7,5] * Lambda_adj[3,7]) + (B_mat[8,5] * Lambda_adj[3,8]);
U_seq[2,5] := U_seq[2,5] - (rPgdStepSize * Grad_U[2,5]);
IF U_seq[2,5] > U_max_box[5] THEN U_seq[2,5] := U_max_box[5]; END_IF;
IF U_seq[2,5] < U_min_box[5] THEN U_seq[2,5] := U_min_box[5]; END_IF;
IF (U_seq[2,5] - U_seq[1,5]) > dU_slew_max[5] THEN
    U_seq[2,5] := U_seq[1,5] + dU_slew_max[5];
ELSIF (U_seq[2,5] - U_seq[1,5]) < -dU_slew_max[5] THEN
    U_seq[2,5] := U_seq[1,5] - dU_slew_max[5];
END_IF;
Grad_U[2,6] := (2.0 * R_mpc[6] * U_seq[2,6]) + (2.0 * Rd_mpc[6] * (U_seq[2,6] - U_seq[1,6])) + (B_mat[1,6] * Lambda_adj[3,1]) + (B_mat[2,6] * Lambda_adj[3,2]) + (B_mat[3,6] * Lambda_adj[3,3]) + (B_mat[4,6] * Lambda_adj[3,4]) + (B_mat[5,6] * Lambda_adj[3,5]) + (B_mat[6,6] * Lambda_adj[3,6]) + (B_mat[7,6] * Lambda_adj[3,7]) + (B_mat[8,6] * Lambda_adj[3,8]);
U_seq[2,6] := U_seq[2,6] - (rPgdStepSize * Grad_U[2,6]);
IF U_seq[2,6] > U_max_box[6] THEN U_seq[2,6] := U_max_box[6]; END_IF;
IF U_seq[2,6] < U_min_box[6] THEN U_seq[2,6] := U_min_box[6]; END_IF;
IF (U_seq[2,6] - U_seq[1,6]) > dU_slew_max[6] THEN
    U_seq[2,6] := U_seq[1,6] + dU_slew_max[6];
ELSIF (U_seq[2,6] - U_seq[1,6]) < -dU_slew_max[6] THEN
    U_seq[2,6] := U_seq[1,6] - dU_slew_max[6];
END_IF;

(* Iteration 1, Adjoint & Gradient Step k = 1 *)
Lambda_adj[1,1] := (2.0 * Q_mpc[1] * (X_pred[1,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[2,1]) + (A_mat[2,1] * Lambda_adj[2,2]) + (A_mat[3,1] * Lambda_adj[2,3]) + (A_mat[4,1] * Lambda_adj[2,4]) + (A_mat[5,1] * Lambda_adj[2,5]) + (A_mat[6,1] * Lambda_adj[2,6]) + (A_mat[7,1] * Lambda_adj[2,7]) + (A_mat[8,1] * Lambda_adj[2,8]);
Lambda_adj[1,2] := (2.0 * Q_mpc[2] * (X_pred[1,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[2,1]) + (A_mat[2,2] * Lambda_adj[2,2]) + (A_mat[3,2] * Lambda_adj[2,3]) + (A_mat[4,2] * Lambda_adj[2,4]) + (A_mat[5,2] * Lambda_adj[2,5]) + (A_mat[6,2] * Lambda_adj[2,6]) + (A_mat[7,2] * Lambda_adj[2,7]) + (A_mat[8,2] * Lambda_adj[2,8]);
Lambda_adj[1,3] := (2.0 * Q_mpc[3] * (X_pred[1,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[2,1]) + (A_mat[2,3] * Lambda_adj[2,2]) + (A_mat[3,3] * Lambda_adj[2,3]) + (A_mat[4,3] * Lambda_adj[2,4]) + (A_mat[5,3] * Lambda_adj[2,5]) + (A_mat[6,3] * Lambda_adj[2,6]) + (A_mat[7,3] * Lambda_adj[2,7]) + (A_mat[8,3] * Lambda_adj[2,8]);
Lambda_adj[1,4] := (2.0 * Q_mpc[4] * (X_pred[1,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[2,1]) + (A_mat[2,4] * Lambda_adj[2,2]) + (A_mat[3,4] * Lambda_adj[2,3]) + (A_mat[4,4] * Lambda_adj[2,4]) + (A_mat[5,4] * Lambda_adj[2,5]) + (A_mat[6,4] * Lambda_adj[2,6]) + (A_mat[7,4] * Lambda_adj[2,7]) + (A_mat[8,4] * Lambda_adj[2,8]);
Lambda_adj[1,5] := (2.0 * Q_mpc[5] * (X_pred[1,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[2,1]) + (A_mat[2,5] * Lambda_adj[2,2]) + (A_mat[3,5] * Lambda_adj[2,3]) + (A_mat[4,5] * Lambda_adj[2,4]) + (A_mat[5,5] * Lambda_adj[2,5]) + (A_mat[6,5] * Lambda_adj[2,6]) + (A_mat[7,5] * Lambda_adj[2,7]) + (A_mat[8,5] * Lambda_adj[2,8]);
Lambda_adj[1,6] := (2.0 * Q_mpc[6] * (X_pred[1,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[2,1]) + (A_mat[2,6] * Lambda_adj[2,2]) + (A_mat[3,6] * Lambda_adj[2,3]) + (A_mat[4,6] * Lambda_adj[2,4]) + (A_mat[5,6] * Lambda_adj[2,5]) + (A_mat[6,6] * Lambda_adj[2,6]) + (A_mat[7,6] * Lambda_adj[2,7]) + (A_mat[8,6] * Lambda_adj[2,8]);
Lambda_adj[1,7] := (2.0 * Q_mpc[7] * (X_pred[1,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[2,1]) + (A_mat[2,7] * Lambda_adj[2,2]) + (A_mat[3,7] * Lambda_adj[2,3]) + (A_mat[4,7] * Lambda_adj[2,4]) + (A_mat[5,7] * Lambda_adj[2,5]) + (A_mat[6,7] * Lambda_adj[2,6]) + (A_mat[7,7] * Lambda_adj[2,7]) + (A_mat[8,7] * Lambda_adj[2,8]);
Lambda_adj[1,8] := (2.0 * Q_mpc[8] * (X_pred[1,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[2,1]) + (A_mat[2,8] * Lambda_adj[2,2]) + (A_mat[3,8] * Lambda_adj[2,3]) + (A_mat[4,8] * Lambda_adj[2,4]) + (A_mat[5,8] * Lambda_adj[2,5]) + (A_mat[6,8] * Lambda_adj[2,6]) + (A_mat[7,8] * Lambda_adj[2,7]) + (A_mat[8,8] * Lambda_adj[2,8]);
Grad_U[1,1] := (2.0 * R_mpc[1] * U_seq[1,1]) + (2.0 * Rd_mpc[1] * (U_seq[1,1] - U_seq[0,1])) + (B_mat[1,1] * Lambda_adj[2,1]) + (B_mat[2,1] * Lambda_adj[2,2]) + (B_mat[3,1] * Lambda_adj[2,3]) + (B_mat[4,1] * Lambda_adj[2,4]) + (B_mat[5,1] * Lambda_adj[2,5]) + (B_mat[6,1] * Lambda_adj[2,6]) + (B_mat[7,1] * Lambda_adj[2,7]) + (B_mat[8,1] * Lambda_adj[2,8]);
U_seq[1,1] := U_seq[1,1] - (rPgdStepSize * Grad_U[1,1]);
IF U_seq[1,1] > U_max_box[1] THEN U_seq[1,1] := U_max_box[1]; END_IF;
IF U_seq[1,1] < U_min_box[1] THEN U_seq[1,1] := U_min_box[1]; END_IF;
IF (U_seq[1,1] - U_seq[0,1]) > dU_slew_max[1] THEN
    U_seq[1,1] := U_seq[0,1] + dU_slew_max[1];
ELSIF (U_seq[1,1] - U_seq[0,1]) < -dU_slew_max[1] THEN
    U_seq[1,1] := U_seq[0,1] - dU_slew_max[1];
END_IF;
Grad_U[1,2] := (2.0 * R_mpc[2] * U_seq[1,2]) + (2.0 * Rd_mpc[2] * (U_seq[1,2] - U_seq[0,2])) + (B_mat[1,2] * Lambda_adj[2,1]) + (B_mat[2,2] * Lambda_adj[2,2]) + (B_mat[3,2] * Lambda_adj[2,3]) + (B_mat[4,2] * Lambda_adj[2,4]) + (B_mat[5,2] * Lambda_adj[2,5]) + (B_mat[6,2] * Lambda_adj[2,6]) + (B_mat[7,2] * Lambda_adj[2,7]) + (B_mat[8,2] * Lambda_adj[2,8]);
U_seq[1,2] := U_seq[1,2] - (rPgdStepSize * Grad_U[1,2]);
IF U_seq[1,2] > U_max_box[2] THEN U_seq[1,2] := U_max_box[2]; END_IF;
IF U_seq[1,2] < U_min_box[2] THEN U_seq[1,2] := U_min_box[2]; END_IF;
IF (U_seq[1,2] - U_seq[0,2]) > dU_slew_max[2] THEN
    U_seq[1,2] := U_seq[0,2] + dU_slew_max[2];
ELSIF (U_seq[1,2] - U_seq[0,2]) < -dU_slew_max[2] THEN
    U_seq[1,2] := U_seq[0,2] - dU_slew_max[2];
END_IF;
Grad_U[1,3] := (2.0 * R_mpc[3] * U_seq[1,3]) + (2.0 * Rd_mpc[3] * (U_seq[1,3] - U_seq[0,3])) + (B_mat[1,3] * Lambda_adj[2,1]) + (B_mat[2,3] * Lambda_adj[2,2]) + (B_mat[3,3] * Lambda_adj[2,3]) + (B_mat[4,3] * Lambda_adj[2,4]) + (B_mat[5,3] * Lambda_adj[2,5]) + (B_mat[6,3] * Lambda_adj[2,6]) + (B_mat[7,3] * Lambda_adj[2,7]) + (B_mat[8,3] * Lambda_adj[2,8]);
U_seq[1,3] := U_seq[1,3] - (rPgdStepSize * Grad_U[1,3]);
IF U_seq[1,3] > U_max_box[3] THEN U_seq[1,3] := U_max_box[3]; END_IF;
IF U_seq[1,3] < U_min_box[3] THEN U_seq[1,3] := U_min_box[3]; END_IF;
IF (U_seq[1,3] - U_seq[0,3]) > dU_slew_max[3] THEN
    U_seq[1,3] := U_seq[0,3] + dU_slew_max[3];
ELSIF (U_seq[1,3] - U_seq[0,3]) < -dU_slew_max[3] THEN
    U_seq[1,3] := U_seq[0,3] - dU_slew_max[3];
END_IF;
Grad_U[1,4] := (2.0 * R_mpc[4] * U_seq[1,4]) + (2.0 * Rd_mpc[4] * (U_seq[1,4] - U_seq[0,4])) + (B_mat[1,4] * Lambda_adj[2,1]) + (B_mat[2,4] * Lambda_adj[2,2]) + (B_mat[3,4] * Lambda_adj[2,3]) + (B_mat[4,4] * Lambda_adj[2,4]) + (B_mat[5,4] * Lambda_adj[2,5]) + (B_mat[6,4] * Lambda_adj[2,6]) + (B_mat[7,4] * Lambda_adj[2,7]) + (B_mat[8,4] * Lambda_adj[2,8]);
U_seq[1,4] := U_seq[1,4] - (rPgdStepSize * Grad_U[1,4]);
IF U_seq[1,4] > U_max_box[4] THEN U_seq[1,4] := U_max_box[4]; END_IF;
IF U_seq[1,4] < U_min_box[4] THEN U_seq[1,4] := U_min_box[4]; END_IF;
IF (U_seq[1,4] - U_seq[0,4]) > dU_slew_max[4] THEN
    U_seq[1,4] := U_seq[0,4] + dU_slew_max[4];
ELSIF (U_seq[1,4] - U_seq[0,4]) < -dU_slew_max[4] THEN
    U_seq[1,4] := U_seq[0,4] - dU_slew_max[4];
END_IF;
Grad_U[1,5] := (2.0 * R_mpc[5] * U_seq[1,5]) + (2.0 * Rd_mpc[5] * (U_seq[1,5] - U_seq[0,5])) + (B_mat[1,5] * Lambda_adj[2,1]) + (B_mat[2,5] * Lambda_adj[2,2]) + (B_mat[3,5] * Lambda_adj[2,3]) + (B_mat[4,5] * Lambda_adj[2,4]) + (B_mat[5,5] * Lambda_adj[2,5]) + (B_mat[6,5] * Lambda_adj[2,6]) + (B_mat[7,5] * Lambda_adj[2,7]) + (B_mat[8,5] * Lambda_adj[2,8]);
U_seq[1,5] := U_seq[1,5] - (rPgdStepSize * Grad_U[1,5]);
IF U_seq[1,5] > U_max_box[5] THEN U_seq[1,5] := U_max_box[5]; END_IF;
IF U_seq[1,5] < U_min_box[5] THEN U_seq[1,5] := U_min_box[5]; END_IF;
IF (U_seq[1,5] - U_seq[0,5]) > dU_slew_max[5] THEN
    U_seq[1,5] := U_seq[0,5] + dU_slew_max[5];
ELSIF (U_seq[1,5] - U_seq[0,5]) < -dU_slew_max[5] THEN
    U_seq[1,5] := U_seq[0,5] - dU_slew_max[5];
END_IF;
Grad_U[1,6] := (2.0 * R_mpc[6] * U_seq[1,6]) + (2.0 * Rd_mpc[6] * (U_seq[1,6] - U_seq[0,6])) + (B_mat[1,6] * Lambda_adj[2,1]) + (B_mat[2,6] * Lambda_adj[2,2]) + (B_mat[3,6] * Lambda_adj[2,3]) + (B_mat[4,6] * Lambda_adj[2,4]) + (B_mat[5,6] * Lambda_adj[2,5]) + (B_mat[6,6] * Lambda_adj[2,6]) + (B_mat[7,6] * Lambda_adj[2,7]) + (B_mat[8,6] * Lambda_adj[2,8]);
U_seq[1,6] := U_seq[1,6] - (rPgdStepSize * Grad_U[1,6]);
IF U_seq[1,6] > U_max_box[6] THEN U_seq[1,6] := U_max_box[6]; END_IF;
IF U_seq[1,6] < U_min_box[6] THEN U_seq[1,6] := U_min_box[6]; END_IF;
IF (U_seq[1,6] - U_seq[0,6]) > dU_slew_max[6] THEN
    U_seq[1,6] := U_seq[0,6] + dU_slew_max[6];
ELSIF (U_seq[1,6] - U_seq[0,6]) < -dU_slew_max[6] THEN
    U_seq[1,6] := U_seq[0,6] - dU_slew_max[6];
END_IF;

(* Iteration 1, Adjoint & Gradient Step k = 0 *)
Lambda_adj[0,1] := (2.0 * Q_mpc[1] * (X_pred[0,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[1,1]) + (A_mat[2,1] * Lambda_adj[1,2]) + (A_mat[3,1] * Lambda_adj[1,3]) + (A_mat[4,1] * Lambda_adj[1,4]) + (A_mat[5,1] * Lambda_adj[1,5]) + (A_mat[6,1] * Lambda_adj[1,6]) + (A_mat[7,1] * Lambda_adj[1,7]) + (A_mat[8,1] * Lambda_adj[1,8]);
Lambda_adj[0,2] := (2.0 * Q_mpc[2] * (X_pred[0,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[1,1]) + (A_mat[2,2] * Lambda_adj[1,2]) + (A_mat[3,2] * Lambda_adj[1,3]) + (A_mat[4,2] * Lambda_adj[1,4]) + (A_mat[5,2] * Lambda_adj[1,5]) + (A_mat[6,2] * Lambda_adj[1,6]) + (A_mat[7,2] * Lambda_adj[1,7]) + (A_mat[8,2] * Lambda_adj[1,8]);
Lambda_adj[0,3] := (2.0 * Q_mpc[3] * (X_pred[0,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[1,1]) + (A_mat[2,3] * Lambda_adj[1,2]) + (A_mat[3,3] * Lambda_adj[1,3]) + (A_mat[4,3] * Lambda_adj[1,4]) + (A_mat[5,3] * Lambda_adj[1,5]) + (A_mat[6,3] * Lambda_adj[1,6]) + (A_mat[7,3] * Lambda_adj[1,7]) + (A_mat[8,3] * Lambda_adj[1,8]);
Lambda_adj[0,4] := (2.0 * Q_mpc[4] * (X_pred[0,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[1,1]) + (A_mat[2,4] * Lambda_adj[1,2]) + (A_mat[3,4] * Lambda_adj[1,3]) + (A_mat[4,4] * Lambda_adj[1,4]) + (A_mat[5,4] * Lambda_adj[1,5]) + (A_mat[6,4] * Lambda_adj[1,6]) + (A_mat[7,4] * Lambda_adj[1,7]) + (A_mat[8,4] * Lambda_adj[1,8]);
Lambda_adj[0,5] := (2.0 * Q_mpc[5] * (X_pred[0,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[1,1]) + (A_mat[2,5] * Lambda_adj[1,2]) + (A_mat[3,5] * Lambda_adj[1,3]) + (A_mat[4,5] * Lambda_adj[1,4]) + (A_mat[5,5] * Lambda_adj[1,5]) + (A_mat[6,5] * Lambda_adj[1,6]) + (A_mat[7,5] * Lambda_adj[1,7]) + (A_mat[8,5] * Lambda_adj[1,8]);
Lambda_adj[0,6] := (2.0 * Q_mpc[6] * (X_pred[0,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[1,1]) + (A_mat[2,6] * Lambda_adj[1,2]) + (A_mat[3,6] * Lambda_adj[1,3]) + (A_mat[4,6] * Lambda_adj[1,4]) + (A_mat[5,6] * Lambda_adj[1,5]) + (A_mat[6,6] * Lambda_adj[1,6]) + (A_mat[7,6] * Lambda_adj[1,7]) + (A_mat[8,6] * Lambda_adj[1,8]);
Lambda_adj[0,7] := (2.0 * Q_mpc[7] * (X_pred[0,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[1,1]) + (A_mat[2,7] * Lambda_adj[1,2]) + (A_mat[3,7] * Lambda_adj[1,3]) + (A_mat[4,7] * Lambda_adj[1,4]) + (A_mat[5,7] * Lambda_adj[1,5]) + (A_mat[6,7] * Lambda_adj[1,6]) + (A_mat[7,7] * Lambda_adj[1,7]) + (A_mat[8,7] * Lambda_adj[1,8]);
Lambda_adj[0,8] := (2.0 * Q_mpc[8] * (X_pred[0,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[1,1]) + (A_mat[2,8] * Lambda_adj[1,2]) + (A_mat[3,8] * Lambda_adj[1,3]) + (A_mat[4,8] * Lambda_adj[1,4]) + (A_mat[5,8] * Lambda_adj[1,5]) + (A_mat[6,8] * Lambda_adj[1,6]) + (A_mat[7,8] * Lambda_adj[1,7]) + (A_mat[8,8] * Lambda_adj[1,8]);
Grad_U[0,1] := (2.0 * R_mpc[1] * U_seq[0,1]) + (2.0 * Rd_mpc[1] * (U_seq[0,1] - u_prev[1])) + (B_mat[1,1] * Lambda_adj[1,1]) + (B_mat[2,1] * Lambda_adj[1,2]) + (B_mat[3,1] * Lambda_adj[1,3]) + (B_mat[4,1] * Lambda_adj[1,4]) + (B_mat[5,1] * Lambda_adj[1,5]) + (B_mat[6,1] * Lambda_adj[1,6]) + (B_mat[7,1] * Lambda_adj[1,7]) + (B_mat[8,1] * Lambda_adj[1,8]);
U_seq[0,1] := U_seq[0,1] - (rPgdStepSize * Grad_U[0,1]);
IF U_seq[0,1] > U_max_box[1] THEN U_seq[0,1] := U_max_box[1]; END_IF;
IF U_seq[0,1] < U_min_box[1] THEN U_seq[0,1] := U_min_box[1]; END_IF;
IF (U_seq[0,1] - u_prev[1]) > dU_slew_max[1] THEN
    U_seq[0,1] := u_prev[1] + dU_slew_max[1];
ELSIF (U_seq[0,1] - u_prev[1]) < -dU_slew_max[1] THEN
    U_seq[0,1] := u_prev[1] - dU_slew_max[1];
END_IF;
Grad_U[0,2] := (2.0 * R_mpc[2] * U_seq[0,2]) + (2.0 * Rd_mpc[2] * (U_seq[0,2] - u_prev[2])) + (B_mat[1,2] * Lambda_adj[1,1]) + (B_mat[2,2] * Lambda_adj[1,2]) + (B_mat[3,2] * Lambda_adj[1,3]) + (B_mat[4,2] * Lambda_adj[1,4]) + (B_mat[5,2] * Lambda_adj[1,5]) + (B_mat[6,2] * Lambda_adj[1,6]) + (B_mat[7,2] * Lambda_adj[1,7]) + (B_mat[8,2] * Lambda_adj[1,8]);
U_seq[0,2] := U_seq[0,2] - (rPgdStepSize * Grad_U[0,2]);
IF U_seq[0,2] > U_max_box[2] THEN U_seq[0,2] := U_max_box[2]; END_IF;
IF U_seq[0,2] < U_min_box[2] THEN U_seq[0,2] := U_min_box[2]; END_IF;
IF (U_seq[0,2] - u_prev[2]) > dU_slew_max[2] THEN
    U_seq[0,2] := u_prev[2] + dU_slew_max[2];
ELSIF (U_seq[0,2] - u_prev[2]) < -dU_slew_max[2] THEN
    U_seq[0,2] := u_prev[2] - dU_slew_max[2];
END_IF;
Grad_U[0,3] := (2.0 * R_mpc[3] * U_seq[0,3]) + (2.0 * Rd_mpc[3] * (U_seq[0,3] - u_prev[3])) + (B_mat[1,3] * Lambda_adj[1,1]) + (B_mat[2,3] * Lambda_adj[1,2]) + (B_mat[3,3] * Lambda_adj[1,3]) + (B_mat[4,3] * Lambda_adj[1,4]) + (B_mat[5,3] * Lambda_adj[1,5]) + (B_mat[6,3] * Lambda_adj[1,6]) + (B_mat[7,3] * Lambda_adj[1,7]) + (B_mat[8,3] * Lambda_adj[1,8]);
U_seq[0,3] := U_seq[0,3] - (rPgdStepSize * Grad_U[0,3]);
IF U_seq[0,3] > U_max_box[3] THEN U_seq[0,3] := U_max_box[3]; END_IF;
IF U_seq[0,3] < U_min_box[3] THEN U_seq[0,3] := U_min_box[3]; END_IF;
IF (U_seq[0,3] - u_prev[3]) > dU_slew_max[3] THEN
    U_seq[0,3] := u_prev[3] + dU_slew_max[3];
ELSIF (U_seq[0,3] - u_prev[3]) < -dU_slew_max[3] THEN
    U_seq[0,3] := u_prev[3] - dU_slew_max[3];
END_IF;
Grad_U[0,4] := (2.0 * R_mpc[4] * U_seq[0,4]) + (2.0 * Rd_mpc[4] * (U_seq[0,4] - u_prev[4])) + (B_mat[1,4] * Lambda_adj[1,1]) + (B_mat[2,4] * Lambda_adj[1,2]) + (B_mat[3,4] * Lambda_adj[1,3]) + (B_mat[4,4] * Lambda_adj[1,4]) + (B_mat[5,4] * Lambda_adj[1,5]) + (B_mat[6,4] * Lambda_adj[1,6]) + (B_mat[7,4] * Lambda_adj[1,7]) + (B_mat[8,4] * Lambda_adj[1,8]);
U_seq[0,4] := U_seq[0,4] - (rPgdStepSize * Grad_U[0,4]);
IF U_seq[0,4] > U_max_box[4] THEN U_seq[0,4] := U_max_box[4]; END_IF;
IF U_seq[0,4] < U_min_box[4] THEN U_seq[0,4] := U_min_box[4]; END_IF;
IF (U_seq[0,4] - u_prev[4]) > dU_slew_max[4] THEN
    U_seq[0,4] := u_prev[4] + dU_slew_max[4];
ELSIF (U_seq[0,4] - u_prev[4]) < -dU_slew_max[4] THEN
    U_seq[0,4] := u_prev[4] - dU_slew_max[4];
END_IF;
Grad_U[0,5] := (2.0 * R_mpc[5] * U_seq[0,5]) + (2.0 * Rd_mpc[5] * (U_seq[0,5] - u_prev[5])) + (B_mat[1,5] * Lambda_adj[1,1]) + (B_mat[2,5] * Lambda_adj[1,2]) + (B_mat[3,5] * Lambda_adj[1,3]) + (B_mat[4,5] * Lambda_adj[1,4]) + (B_mat[5,5] * Lambda_adj[1,5]) + (B_mat[6,5] * Lambda_adj[1,6]) + (B_mat[7,5] * Lambda_adj[1,7]) + (B_mat[8,5] * Lambda_adj[1,8]);
U_seq[0,5] := U_seq[0,5] - (rPgdStepSize * Grad_U[0,5]);
IF U_seq[0,5] > U_max_box[5] THEN U_seq[0,5] := U_max_box[5]; END_IF;
IF U_seq[0,5] < U_min_box[5] THEN U_seq[0,5] := U_min_box[5]; END_IF;
IF (U_seq[0,5] - u_prev[5]) > dU_slew_max[5] THEN
    U_seq[0,5] := u_prev[5] + dU_slew_max[5];
ELSIF (U_seq[0,5] - u_prev[5]) < -dU_slew_max[5] THEN
    U_seq[0,5] := u_prev[5] - dU_slew_max[5];
END_IF;
Grad_U[0,6] := (2.0 * R_mpc[6] * U_seq[0,6]) + (2.0 * Rd_mpc[6] * (U_seq[0,6] - u_prev[6])) + (B_mat[1,6] * Lambda_adj[1,1]) + (B_mat[2,6] * Lambda_adj[1,2]) + (B_mat[3,6] * Lambda_adj[1,3]) + (B_mat[4,6] * Lambda_adj[1,4]) + (B_mat[5,6] * Lambda_adj[1,5]) + (B_mat[6,6] * Lambda_adj[1,6]) + (B_mat[7,6] * Lambda_adj[1,7]) + (B_mat[8,6] * Lambda_adj[1,8]);
U_seq[0,6] := U_seq[0,6] - (rPgdStepSize * Grad_U[0,6]);
IF U_seq[0,6] > U_max_box[6] THEN U_seq[0,6] := U_max_box[6]; END_IF;
IF U_seq[0,6] < U_min_box[6] THEN U_seq[0,6] := U_min_box[6]; END_IF;
IF (U_seq[0,6] - u_prev[6]) > dU_slew_max[6] THEN
    U_seq[0,6] := u_prev[6] + dU_slew_max[6];
ELSIF (U_seq[0,6] - u_prev[6]) < -dU_slew_max[6] THEN
    U_seq[0,6] := u_prev[6] - dU_slew_max[6];
END_IF;

(* ------------------------------------------------------------------------------------------------ *)
(* --- MPC PROJECTED GRADIENT DESCENT (PGD) ITERATION 2 OF 2 (HORIZON N = 8) --- *)
(* ------------------------------------------------------------------------------------------------ *)
rStageCostAccum := 0.0;
rSoftConstraintPenalty := 0.0;

(* Iteration 2, Forward Step k = 0 -> 1 *)
X_pred[1,1] := (A_mat[1,1] * X_pred[0,1]) + (A_mat[1,2] * X_pred[0,2]) + (A_mat[1,3] * X_pred[0,3]) + (A_mat[1,4] * X_pred[0,4]) + (A_mat[1,5] * X_pred[0,5]) + (A_mat[1,6] * X_pred[0,6]) + (A_mat[1,7] * X_pred[0,7]) + (A_mat[1,8] * X_pred[0,8]) + (B_mat[1,1] * U_seq[0,1]) + (B_mat[1,2] * U_seq[0,2]) + (B_mat[1,3] * U_seq[0,3]) + (B_mat[1,4] * U_seq[0,4]) + (B_mat[1,5] * U_seq[0,5]) + (B_mat[1,6] * U_seq[0,6]);
X_pred[1,2] := (A_mat[2,1] * X_pred[0,1]) + (A_mat[2,2] * X_pred[0,2]) + (A_mat[2,3] * X_pred[0,3]) + (A_mat[2,4] * X_pred[0,4]) + (A_mat[2,5] * X_pred[0,5]) + (A_mat[2,6] * X_pred[0,6]) + (A_mat[2,7] * X_pred[0,7]) + (A_mat[2,8] * X_pred[0,8]) + (B_mat[2,1] * U_seq[0,1]) + (B_mat[2,2] * U_seq[0,2]) + (B_mat[2,3] * U_seq[0,3]) + (B_mat[2,4] * U_seq[0,4]) + (B_mat[2,5] * U_seq[0,5]) + (B_mat[2,6] * U_seq[0,6]);
X_pred[1,3] := (A_mat[3,1] * X_pred[0,1]) + (A_mat[3,2] * X_pred[0,2]) + (A_mat[3,3] * X_pred[0,3]) + (A_mat[3,4] * X_pred[0,4]) + (A_mat[3,5] * X_pred[0,5]) + (A_mat[3,6] * X_pred[0,6]) + (A_mat[3,7] * X_pred[0,7]) + (A_mat[3,8] * X_pred[0,8]) + (B_mat[3,1] * U_seq[0,1]) + (B_mat[3,2] * U_seq[0,2]) + (B_mat[3,3] * U_seq[0,3]) + (B_mat[3,4] * U_seq[0,4]) + (B_mat[3,5] * U_seq[0,5]) + (B_mat[3,6] * U_seq[0,6]);
X_pred[1,4] := (A_mat[4,1] * X_pred[0,1]) + (A_mat[4,2] * X_pred[0,2]) + (A_mat[4,3] * X_pred[0,3]) + (A_mat[4,4] * X_pred[0,4]) + (A_mat[4,5] * X_pred[0,5]) + (A_mat[4,6] * X_pred[0,6]) + (A_mat[4,7] * X_pred[0,7]) + (A_mat[4,8] * X_pred[0,8]) + (B_mat[4,1] * U_seq[0,1]) + (B_mat[4,2] * U_seq[0,2]) + (B_mat[4,3] * U_seq[0,3]) + (B_mat[4,4] * U_seq[0,4]) + (B_mat[4,5] * U_seq[0,5]) + (B_mat[4,6] * U_seq[0,6]);
X_pred[1,5] := (A_mat[5,1] * X_pred[0,1]) + (A_mat[5,2] * X_pred[0,2]) + (A_mat[5,3] * X_pred[0,3]) + (A_mat[5,4] * X_pred[0,4]) + (A_mat[5,5] * X_pred[0,5]) + (A_mat[5,6] * X_pred[0,6]) + (A_mat[5,7] * X_pred[0,7]) + (A_mat[5,8] * X_pred[0,8]) + (B_mat[5,1] * U_seq[0,1]) + (B_mat[5,2] * U_seq[0,2]) + (B_mat[5,3] * U_seq[0,3]) + (B_mat[5,4] * U_seq[0,4]) + (B_mat[5,5] * U_seq[0,5]) + (B_mat[5,6] * U_seq[0,6]);
X_pred[1,6] := (A_mat[6,1] * X_pred[0,1]) + (A_mat[6,2] * X_pred[0,2]) + (A_mat[6,3] * X_pred[0,3]) + (A_mat[6,4] * X_pred[0,4]) + (A_mat[6,5] * X_pred[0,5]) + (A_mat[6,6] * X_pred[0,6]) + (A_mat[6,7] * X_pred[0,7]) + (A_mat[6,8] * X_pred[0,8]) + (B_mat[6,1] * U_seq[0,1]) + (B_mat[6,2] * U_seq[0,2]) + (B_mat[6,3] * U_seq[0,3]) + (B_mat[6,4] * U_seq[0,4]) + (B_mat[6,5] * U_seq[0,5]) + (B_mat[6,6] * U_seq[0,6]);
X_pred[1,7] := (A_mat[7,1] * X_pred[0,1]) + (A_mat[7,2] * X_pred[0,2]) + (A_mat[7,3] * X_pred[0,3]) + (A_mat[7,4] * X_pred[0,4]) + (A_mat[7,5] * X_pred[0,5]) + (A_mat[7,6] * X_pred[0,6]) + (A_mat[7,7] * X_pred[0,7]) + (A_mat[7,8] * X_pred[0,8]) + (B_mat[7,1] * U_seq[0,1]) + (B_mat[7,2] * U_seq[0,2]) + (B_mat[7,3] * U_seq[0,3]) + (B_mat[7,4] * U_seq[0,4]) + (B_mat[7,5] * U_seq[0,5]) + (B_mat[7,6] * U_seq[0,6]);
X_pred[1,8] := (A_mat[8,1] * X_pred[0,1]) + (A_mat[8,2] * X_pred[0,2]) + (A_mat[8,3] * X_pred[0,3]) + (A_mat[8,4] * X_pred[0,4]) + (A_mat[8,5] * X_pred[0,5]) + (A_mat[8,6] * X_pred[0,6]) + (A_mat[8,7] * X_pred[0,7]) + (A_mat[8,8] * X_pred[0,8]) + (B_mat[8,1] * U_seq[0,1]) + (B_mat[8,2] * U_seq[0,2]) + (B_mat[8,3] * U_seq[0,3]) + (B_mat[8,4] * U_seq[0,4]) + (B_mat[8,5] * U_seq[0,5]) + (B_mat[8,6] * U_seq[0,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[0,1] - x_ref[1]) * (X_pred[0,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[0,2] - x_ref[2]) * (X_pred[0,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[0,3] - x_ref[3]) * (X_pred[0,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[0,4] - x_ref[4]) * (X_pred[0,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[0,5] - x_ref[5]) * (X_pred[0,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[0,6] - x_ref[6]) * (X_pred[0,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[0,7] - x_ref[7]) * (X_pred[0,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[0,8] - x_ref[8]) * (X_pred[0,8] - x_ref[8])) + (R_mpc[1] * U_seq[0,1] * U_seq[0,1]) + (R_mpc[2] * U_seq[0,2] * U_seq[0,2]) + (R_mpc[3] * U_seq[0,3] * U_seq[0,3]) + (R_mpc[4] * U_seq[0,4] * U_seq[0,4]) + (R_mpc[5] * U_seq[0,5] * U_seq[0,5]) + (R_mpc[6] * U_seq[0,6] * U_seq[0,6]);
IF X_pred[1,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[1,3] - 1280.0) * (X_pred[1,3] - 1280.0);
END_IF;
IF X_pred[1,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[1,6] - 3500.0) * (X_pred[1,6] - 3500.0);
END_IF;

(* Iteration 2, Forward Step k = 1 -> 2 *)
X_pred[2,1] := (A_mat[1,1] * X_pred[1,1]) + (A_mat[1,2] * X_pred[1,2]) + (A_mat[1,3] * X_pred[1,3]) + (A_mat[1,4] * X_pred[1,4]) + (A_mat[1,5] * X_pred[1,5]) + (A_mat[1,6] * X_pred[1,6]) + (A_mat[1,7] * X_pred[1,7]) + (A_mat[1,8] * X_pred[1,8]) + (B_mat[1,1] * U_seq[1,1]) + (B_mat[1,2] * U_seq[1,2]) + (B_mat[1,3] * U_seq[1,3]) + (B_mat[1,4] * U_seq[1,4]) + (B_mat[1,5] * U_seq[1,5]) + (B_mat[1,6] * U_seq[1,6]);
X_pred[2,2] := (A_mat[2,1] * X_pred[1,1]) + (A_mat[2,2] * X_pred[1,2]) + (A_mat[2,3] * X_pred[1,3]) + (A_mat[2,4] * X_pred[1,4]) + (A_mat[2,5] * X_pred[1,5]) + (A_mat[2,6] * X_pred[1,6]) + (A_mat[2,7] * X_pred[1,7]) + (A_mat[2,8] * X_pred[1,8]) + (B_mat[2,1] * U_seq[1,1]) + (B_mat[2,2] * U_seq[1,2]) + (B_mat[2,3] * U_seq[1,3]) + (B_mat[2,4] * U_seq[1,4]) + (B_mat[2,5] * U_seq[1,5]) + (B_mat[2,6] * U_seq[1,6]);
X_pred[2,3] := (A_mat[3,1] * X_pred[1,1]) + (A_mat[3,2] * X_pred[1,2]) + (A_mat[3,3] * X_pred[1,3]) + (A_mat[3,4] * X_pred[1,4]) + (A_mat[3,5] * X_pred[1,5]) + (A_mat[3,6] * X_pred[1,6]) + (A_mat[3,7] * X_pred[1,7]) + (A_mat[3,8] * X_pred[1,8]) + (B_mat[3,1] * U_seq[1,1]) + (B_mat[3,2] * U_seq[1,2]) + (B_mat[3,3] * U_seq[1,3]) + (B_mat[3,4] * U_seq[1,4]) + (B_mat[3,5] * U_seq[1,5]) + (B_mat[3,6] * U_seq[1,6]);
X_pred[2,4] := (A_mat[4,1] * X_pred[1,1]) + (A_mat[4,2] * X_pred[1,2]) + (A_mat[4,3] * X_pred[1,3]) + (A_mat[4,4] * X_pred[1,4]) + (A_mat[4,5] * X_pred[1,5]) + (A_mat[4,6] * X_pred[1,6]) + (A_mat[4,7] * X_pred[1,7]) + (A_mat[4,8] * X_pred[1,8]) + (B_mat[4,1] * U_seq[1,1]) + (B_mat[4,2] * U_seq[1,2]) + (B_mat[4,3] * U_seq[1,3]) + (B_mat[4,4] * U_seq[1,4]) + (B_mat[4,5] * U_seq[1,5]) + (B_mat[4,6] * U_seq[1,6]);
X_pred[2,5] := (A_mat[5,1] * X_pred[1,1]) + (A_mat[5,2] * X_pred[1,2]) + (A_mat[5,3] * X_pred[1,3]) + (A_mat[5,4] * X_pred[1,4]) + (A_mat[5,5] * X_pred[1,5]) + (A_mat[5,6] * X_pred[1,6]) + (A_mat[5,7] * X_pred[1,7]) + (A_mat[5,8] * X_pred[1,8]) + (B_mat[5,1] * U_seq[1,1]) + (B_mat[5,2] * U_seq[1,2]) + (B_mat[5,3] * U_seq[1,3]) + (B_mat[5,4] * U_seq[1,4]) + (B_mat[5,5] * U_seq[1,5]) + (B_mat[5,6] * U_seq[1,6]);
X_pred[2,6] := (A_mat[6,1] * X_pred[1,1]) + (A_mat[6,2] * X_pred[1,2]) + (A_mat[6,3] * X_pred[1,3]) + (A_mat[6,4] * X_pred[1,4]) + (A_mat[6,5] * X_pred[1,5]) + (A_mat[6,6] * X_pred[1,6]) + (A_mat[6,7] * X_pred[1,7]) + (A_mat[6,8] * X_pred[1,8]) + (B_mat[6,1] * U_seq[1,1]) + (B_mat[6,2] * U_seq[1,2]) + (B_mat[6,3] * U_seq[1,3]) + (B_mat[6,4] * U_seq[1,4]) + (B_mat[6,5] * U_seq[1,5]) + (B_mat[6,6] * U_seq[1,6]);
X_pred[2,7] := (A_mat[7,1] * X_pred[1,1]) + (A_mat[7,2] * X_pred[1,2]) + (A_mat[7,3] * X_pred[1,3]) + (A_mat[7,4] * X_pred[1,4]) + (A_mat[7,5] * X_pred[1,5]) + (A_mat[7,6] * X_pred[1,6]) + (A_mat[7,7] * X_pred[1,7]) + (A_mat[7,8] * X_pred[1,8]) + (B_mat[7,1] * U_seq[1,1]) + (B_mat[7,2] * U_seq[1,2]) + (B_mat[7,3] * U_seq[1,3]) + (B_mat[7,4] * U_seq[1,4]) + (B_mat[7,5] * U_seq[1,5]) + (B_mat[7,6] * U_seq[1,6]);
X_pred[2,8] := (A_mat[8,1] * X_pred[1,1]) + (A_mat[8,2] * X_pred[1,2]) + (A_mat[8,3] * X_pred[1,3]) + (A_mat[8,4] * X_pred[1,4]) + (A_mat[8,5] * X_pred[1,5]) + (A_mat[8,6] * X_pred[1,6]) + (A_mat[8,7] * X_pred[1,7]) + (A_mat[8,8] * X_pred[1,8]) + (B_mat[8,1] * U_seq[1,1]) + (B_mat[8,2] * U_seq[1,2]) + (B_mat[8,3] * U_seq[1,3]) + (B_mat[8,4] * U_seq[1,4]) + (B_mat[8,5] * U_seq[1,5]) + (B_mat[8,6] * U_seq[1,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[1,1] - x_ref[1]) * (X_pred[1,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[1,2] - x_ref[2]) * (X_pred[1,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[1,3] - x_ref[3]) * (X_pred[1,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[1,4] - x_ref[4]) * (X_pred[1,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[1,5] - x_ref[5]) * (X_pred[1,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[1,6] - x_ref[6]) * (X_pred[1,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[1,7] - x_ref[7]) * (X_pred[1,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[1,8] - x_ref[8]) * (X_pred[1,8] - x_ref[8])) + (R_mpc[1] * U_seq[1,1] * U_seq[1,1]) + (R_mpc[2] * U_seq[1,2] * U_seq[1,2]) + (R_mpc[3] * U_seq[1,3] * U_seq[1,3]) + (R_mpc[4] * U_seq[1,4] * U_seq[1,4]) + (R_mpc[5] * U_seq[1,5] * U_seq[1,5]) + (R_mpc[6] * U_seq[1,6] * U_seq[1,6]);
IF X_pred[2,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[2,3] - 1280.0) * (X_pred[2,3] - 1280.0);
END_IF;
IF X_pred[2,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[2,6] - 3500.0) * (X_pred[2,6] - 3500.0);
END_IF;

(* Iteration 2, Forward Step k = 2 -> 3 *)
X_pred[3,1] := (A_mat[1,1] * X_pred[2,1]) + (A_mat[1,2] * X_pred[2,2]) + (A_mat[1,3] * X_pred[2,3]) + (A_mat[1,4] * X_pred[2,4]) + (A_mat[1,5] * X_pred[2,5]) + (A_mat[1,6] * X_pred[2,6]) + (A_mat[1,7] * X_pred[2,7]) + (A_mat[1,8] * X_pred[2,8]) + (B_mat[1,1] * U_seq[2,1]) + (B_mat[1,2] * U_seq[2,2]) + (B_mat[1,3] * U_seq[2,3]) + (B_mat[1,4] * U_seq[2,4]) + (B_mat[1,5] * U_seq[2,5]) + (B_mat[1,6] * U_seq[2,6]);
X_pred[3,2] := (A_mat[2,1] * X_pred[2,1]) + (A_mat[2,2] * X_pred[2,2]) + (A_mat[2,3] * X_pred[2,3]) + (A_mat[2,4] * X_pred[2,4]) + (A_mat[2,5] * X_pred[2,5]) + (A_mat[2,6] * X_pred[2,6]) + (A_mat[2,7] * X_pred[2,7]) + (A_mat[2,8] * X_pred[2,8]) + (B_mat[2,1] * U_seq[2,1]) + (B_mat[2,2] * U_seq[2,2]) + (B_mat[2,3] * U_seq[2,3]) + (B_mat[2,4] * U_seq[2,4]) + (B_mat[2,5] * U_seq[2,5]) + (B_mat[2,6] * U_seq[2,6]);
X_pred[3,3] := (A_mat[3,1] * X_pred[2,1]) + (A_mat[3,2] * X_pred[2,2]) + (A_mat[3,3] * X_pred[2,3]) + (A_mat[3,4] * X_pred[2,4]) + (A_mat[3,5] * X_pred[2,5]) + (A_mat[3,6] * X_pred[2,6]) + (A_mat[3,7] * X_pred[2,7]) + (A_mat[3,8] * X_pred[2,8]) + (B_mat[3,1] * U_seq[2,1]) + (B_mat[3,2] * U_seq[2,2]) + (B_mat[3,3] * U_seq[2,3]) + (B_mat[3,4] * U_seq[2,4]) + (B_mat[3,5] * U_seq[2,5]) + (B_mat[3,6] * U_seq[2,6]);
X_pred[3,4] := (A_mat[4,1] * X_pred[2,1]) + (A_mat[4,2] * X_pred[2,2]) + (A_mat[4,3] * X_pred[2,3]) + (A_mat[4,4] * X_pred[2,4]) + (A_mat[4,5] * X_pred[2,5]) + (A_mat[4,6] * X_pred[2,6]) + (A_mat[4,7] * X_pred[2,7]) + (A_mat[4,8] * X_pred[2,8]) + (B_mat[4,1] * U_seq[2,1]) + (B_mat[4,2] * U_seq[2,2]) + (B_mat[4,3] * U_seq[2,3]) + (B_mat[4,4] * U_seq[2,4]) + (B_mat[4,5] * U_seq[2,5]) + (B_mat[4,6] * U_seq[2,6]);
X_pred[3,5] := (A_mat[5,1] * X_pred[2,1]) + (A_mat[5,2] * X_pred[2,2]) + (A_mat[5,3] * X_pred[2,3]) + (A_mat[5,4] * X_pred[2,4]) + (A_mat[5,5] * X_pred[2,5]) + (A_mat[5,6] * X_pred[2,6]) + (A_mat[5,7] * X_pred[2,7]) + (A_mat[5,8] * X_pred[2,8]) + (B_mat[5,1] * U_seq[2,1]) + (B_mat[5,2] * U_seq[2,2]) + (B_mat[5,3] * U_seq[2,3]) + (B_mat[5,4] * U_seq[2,4]) + (B_mat[5,5] * U_seq[2,5]) + (B_mat[5,6] * U_seq[2,6]);
X_pred[3,6] := (A_mat[6,1] * X_pred[2,1]) + (A_mat[6,2] * X_pred[2,2]) + (A_mat[6,3] * X_pred[2,3]) + (A_mat[6,4] * X_pred[2,4]) + (A_mat[6,5] * X_pred[2,5]) + (A_mat[6,6] * X_pred[2,6]) + (A_mat[6,7] * X_pred[2,7]) + (A_mat[6,8] * X_pred[2,8]) + (B_mat[6,1] * U_seq[2,1]) + (B_mat[6,2] * U_seq[2,2]) + (B_mat[6,3] * U_seq[2,3]) + (B_mat[6,4] * U_seq[2,4]) + (B_mat[6,5] * U_seq[2,5]) + (B_mat[6,6] * U_seq[2,6]);
X_pred[3,7] := (A_mat[7,1] * X_pred[2,1]) + (A_mat[7,2] * X_pred[2,2]) + (A_mat[7,3] * X_pred[2,3]) + (A_mat[7,4] * X_pred[2,4]) + (A_mat[7,5] * X_pred[2,5]) + (A_mat[7,6] * X_pred[2,6]) + (A_mat[7,7] * X_pred[2,7]) + (A_mat[7,8] * X_pred[2,8]) + (B_mat[7,1] * U_seq[2,1]) + (B_mat[7,2] * U_seq[2,2]) + (B_mat[7,3] * U_seq[2,3]) + (B_mat[7,4] * U_seq[2,4]) + (B_mat[7,5] * U_seq[2,5]) + (B_mat[7,6] * U_seq[2,6]);
X_pred[3,8] := (A_mat[8,1] * X_pred[2,1]) + (A_mat[8,2] * X_pred[2,2]) + (A_mat[8,3] * X_pred[2,3]) + (A_mat[8,4] * X_pred[2,4]) + (A_mat[8,5] * X_pred[2,5]) + (A_mat[8,6] * X_pred[2,6]) + (A_mat[8,7] * X_pred[2,7]) + (A_mat[8,8] * X_pred[2,8]) + (B_mat[8,1] * U_seq[2,1]) + (B_mat[8,2] * U_seq[2,2]) + (B_mat[8,3] * U_seq[2,3]) + (B_mat[8,4] * U_seq[2,4]) + (B_mat[8,5] * U_seq[2,5]) + (B_mat[8,6] * U_seq[2,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[2,1] - x_ref[1]) * (X_pred[2,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[2,2] - x_ref[2]) * (X_pred[2,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[2,3] - x_ref[3]) * (X_pred[2,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[2,4] - x_ref[4]) * (X_pred[2,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[2,5] - x_ref[5]) * (X_pred[2,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[2,6] - x_ref[6]) * (X_pred[2,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[2,7] - x_ref[7]) * (X_pred[2,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[2,8] - x_ref[8]) * (X_pred[2,8] - x_ref[8])) + (R_mpc[1] * U_seq[2,1] * U_seq[2,1]) + (R_mpc[2] * U_seq[2,2] * U_seq[2,2]) + (R_mpc[3] * U_seq[2,3] * U_seq[2,3]) + (R_mpc[4] * U_seq[2,4] * U_seq[2,4]) + (R_mpc[5] * U_seq[2,5] * U_seq[2,5]) + (R_mpc[6] * U_seq[2,6] * U_seq[2,6]);
IF X_pred[3,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[3,3] - 1280.0) * (X_pred[3,3] - 1280.0);
END_IF;
IF X_pred[3,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[3,6] - 3500.0) * (X_pred[3,6] - 3500.0);
END_IF;

(* Iteration 2, Forward Step k = 3 -> 4 *)
X_pred[4,1] := (A_mat[1,1] * X_pred[3,1]) + (A_mat[1,2] * X_pred[3,2]) + (A_mat[1,3] * X_pred[3,3]) + (A_mat[1,4] * X_pred[3,4]) + (A_mat[1,5] * X_pred[3,5]) + (A_mat[1,6] * X_pred[3,6]) + (A_mat[1,7] * X_pred[3,7]) + (A_mat[1,8] * X_pred[3,8]) + (B_mat[1,1] * U_seq[3,1]) + (B_mat[1,2] * U_seq[3,2]) + (B_mat[1,3] * U_seq[3,3]) + (B_mat[1,4] * U_seq[3,4]) + (B_mat[1,5] * U_seq[3,5]) + (B_mat[1,6] * U_seq[3,6]);
X_pred[4,2] := (A_mat[2,1] * X_pred[3,1]) + (A_mat[2,2] * X_pred[3,2]) + (A_mat[2,3] * X_pred[3,3]) + (A_mat[2,4] * X_pred[3,4]) + (A_mat[2,5] * X_pred[3,5]) + (A_mat[2,6] * X_pred[3,6]) + (A_mat[2,7] * X_pred[3,7]) + (A_mat[2,8] * X_pred[3,8]) + (B_mat[2,1] * U_seq[3,1]) + (B_mat[2,2] * U_seq[3,2]) + (B_mat[2,3] * U_seq[3,3]) + (B_mat[2,4] * U_seq[3,4]) + (B_mat[2,5] * U_seq[3,5]) + (B_mat[2,6] * U_seq[3,6]);
X_pred[4,3] := (A_mat[3,1] * X_pred[3,1]) + (A_mat[3,2] * X_pred[3,2]) + (A_mat[3,3] * X_pred[3,3]) + (A_mat[3,4] * X_pred[3,4]) + (A_mat[3,5] * X_pred[3,5]) + (A_mat[3,6] * X_pred[3,6]) + (A_mat[3,7] * X_pred[3,7]) + (A_mat[3,8] * X_pred[3,8]) + (B_mat[3,1] * U_seq[3,1]) + (B_mat[3,2] * U_seq[3,2]) + (B_mat[3,3] * U_seq[3,3]) + (B_mat[3,4] * U_seq[3,4]) + (B_mat[3,5] * U_seq[3,5]) + (B_mat[3,6] * U_seq[3,6]);
X_pred[4,4] := (A_mat[4,1] * X_pred[3,1]) + (A_mat[4,2] * X_pred[3,2]) + (A_mat[4,3] * X_pred[3,3]) + (A_mat[4,4] * X_pred[3,4]) + (A_mat[4,5] * X_pred[3,5]) + (A_mat[4,6] * X_pred[3,6]) + (A_mat[4,7] * X_pred[3,7]) + (A_mat[4,8] * X_pred[3,8]) + (B_mat[4,1] * U_seq[3,1]) + (B_mat[4,2] * U_seq[3,2]) + (B_mat[4,3] * U_seq[3,3]) + (B_mat[4,4] * U_seq[3,4]) + (B_mat[4,5] * U_seq[3,5]) + (B_mat[4,6] * U_seq[3,6]);
X_pred[4,5] := (A_mat[5,1] * X_pred[3,1]) + (A_mat[5,2] * X_pred[3,2]) + (A_mat[5,3] * X_pred[3,3]) + (A_mat[5,4] * X_pred[3,4]) + (A_mat[5,5] * X_pred[3,5]) + (A_mat[5,6] * X_pred[3,6]) + (A_mat[5,7] * X_pred[3,7]) + (A_mat[5,8] * X_pred[3,8]) + (B_mat[5,1] * U_seq[3,1]) + (B_mat[5,2] * U_seq[3,2]) + (B_mat[5,3] * U_seq[3,3]) + (B_mat[5,4] * U_seq[3,4]) + (B_mat[5,5] * U_seq[3,5]) + (B_mat[5,6] * U_seq[3,6]);
X_pred[4,6] := (A_mat[6,1] * X_pred[3,1]) + (A_mat[6,2] * X_pred[3,2]) + (A_mat[6,3] * X_pred[3,3]) + (A_mat[6,4] * X_pred[3,4]) + (A_mat[6,5] * X_pred[3,5]) + (A_mat[6,6] * X_pred[3,6]) + (A_mat[6,7] * X_pred[3,7]) + (A_mat[6,8] * X_pred[3,8]) + (B_mat[6,1] * U_seq[3,1]) + (B_mat[6,2] * U_seq[3,2]) + (B_mat[6,3] * U_seq[3,3]) + (B_mat[6,4] * U_seq[3,4]) + (B_mat[6,5] * U_seq[3,5]) + (B_mat[6,6] * U_seq[3,6]);
X_pred[4,7] := (A_mat[7,1] * X_pred[3,1]) + (A_mat[7,2] * X_pred[3,2]) + (A_mat[7,3] * X_pred[3,3]) + (A_mat[7,4] * X_pred[3,4]) + (A_mat[7,5] * X_pred[3,5]) + (A_mat[7,6] * X_pred[3,6]) + (A_mat[7,7] * X_pred[3,7]) + (A_mat[7,8] * X_pred[3,8]) + (B_mat[7,1] * U_seq[3,1]) + (B_mat[7,2] * U_seq[3,2]) + (B_mat[7,3] * U_seq[3,3]) + (B_mat[7,4] * U_seq[3,4]) + (B_mat[7,5] * U_seq[3,5]) + (B_mat[7,6] * U_seq[3,6]);
X_pred[4,8] := (A_mat[8,1] * X_pred[3,1]) + (A_mat[8,2] * X_pred[3,2]) + (A_mat[8,3] * X_pred[3,3]) + (A_mat[8,4] * X_pred[3,4]) + (A_mat[8,5] * X_pred[3,5]) + (A_mat[8,6] * X_pred[3,6]) + (A_mat[8,7] * X_pred[3,7]) + (A_mat[8,8] * X_pred[3,8]) + (B_mat[8,1] * U_seq[3,1]) + (B_mat[8,2] * U_seq[3,2]) + (B_mat[8,3] * U_seq[3,3]) + (B_mat[8,4] * U_seq[3,4]) + (B_mat[8,5] * U_seq[3,5]) + (B_mat[8,6] * U_seq[3,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[3,1] - x_ref[1]) * (X_pred[3,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[3,2] - x_ref[2]) * (X_pred[3,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[3,3] - x_ref[3]) * (X_pred[3,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[3,4] - x_ref[4]) * (X_pred[3,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[3,5] - x_ref[5]) * (X_pred[3,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[3,6] - x_ref[6]) * (X_pred[3,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[3,7] - x_ref[7]) * (X_pred[3,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[3,8] - x_ref[8]) * (X_pred[3,8] - x_ref[8])) + (R_mpc[1] * U_seq[3,1] * U_seq[3,1]) + (R_mpc[2] * U_seq[3,2] * U_seq[3,2]) + (R_mpc[3] * U_seq[3,3] * U_seq[3,3]) + (R_mpc[4] * U_seq[3,4] * U_seq[3,4]) + (R_mpc[5] * U_seq[3,5] * U_seq[3,5]) + (R_mpc[6] * U_seq[3,6] * U_seq[3,6]);
IF X_pred[4,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[4,3] - 1280.0) * (X_pred[4,3] - 1280.0);
END_IF;
IF X_pred[4,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[4,6] - 3500.0) * (X_pred[4,6] - 3500.0);
END_IF;

(* Iteration 2, Forward Step k = 4 -> 5 *)
X_pred[5,1] := (A_mat[1,1] * X_pred[4,1]) + (A_mat[1,2] * X_pred[4,2]) + (A_mat[1,3] * X_pred[4,3]) + (A_mat[1,4] * X_pred[4,4]) + (A_mat[1,5] * X_pred[4,5]) + (A_mat[1,6] * X_pred[4,6]) + (A_mat[1,7] * X_pred[4,7]) + (A_mat[1,8] * X_pred[4,8]) + (B_mat[1,1] * U_seq[4,1]) + (B_mat[1,2] * U_seq[4,2]) + (B_mat[1,3] * U_seq[4,3]) + (B_mat[1,4] * U_seq[4,4]) + (B_mat[1,5] * U_seq[4,5]) + (B_mat[1,6] * U_seq[4,6]);
X_pred[5,2] := (A_mat[2,1] * X_pred[4,1]) + (A_mat[2,2] * X_pred[4,2]) + (A_mat[2,3] * X_pred[4,3]) + (A_mat[2,4] * X_pred[4,4]) + (A_mat[2,5] * X_pred[4,5]) + (A_mat[2,6] * X_pred[4,6]) + (A_mat[2,7] * X_pred[4,7]) + (A_mat[2,8] * X_pred[4,8]) + (B_mat[2,1] * U_seq[4,1]) + (B_mat[2,2] * U_seq[4,2]) + (B_mat[2,3] * U_seq[4,3]) + (B_mat[2,4] * U_seq[4,4]) + (B_mat[2,5] * U_seq[4,5]) + (B_mat[2,6] * U_seq[4,6]);
X_pred[5,3] := (A_mat[3,1] * X_pred[4,1]) + (A_mat[3,2] * X_pred[4,2]) + (A_mat[3,3] * X_pred[4,3]) + (A_mat[3,4] * X_pred[4,4]) + (A_mat[3,5] * X_pred[4,5]) + (A_mat[3,6] * X_pred[4,6]) + (A_mat[3,7] * X_pred[4,7]) + (A_mat[3,8] * X_pred[4,8]) + (B_mat[3,1] * U_seq[4,1]) + (B_mat[3,2] * U_seq[4,2]) + (B_mat[3,3] * U_seq[4,3]) + (B_mat[3,4] * U_seq[4,4]) + (B_mat[3,5] * U_seq[4,5]) + (B_mat[3,6] * U_seq[4,6]);
X_pred[5,4] := (A_mat[4,1] * X_pred[4,1]) + (A_mat[4,2] * X_pred[4,2]) + (A_mat[4,3] * X_pred[4,3]) + (A_mat[4,4] * X_pred[4,4]) + (A_mat[4,5] * X_pred[4,5]) + (A_mat[4,6] * X_pred[4,6]) + (A_mat[4,7] * X_pred[4,7]) + (A_mat[4,8] * X_pred[4,8]) + (B_mat[4,1] * U_seq[4,1]) + (B_mat[4,2] * U_seq[4,2]) + (B_mat[4,3] * U_seq[4,3]) + (B_mat[4,4] * U_seq[4,4]) + (B_mat[4,5] * U_seq[4,5]) + (B_mat[4,6] * U_seq[4,6]);
X_pred[5,5] := (A_mat[5,1] * X_pred[4,1]) + (A_mat[5,2] * X_pred[4,2]) + (A_mat[5,3] * X_pred[4,3]) + (A_mat[5,4] * X_pred[4,4]) + (A_mat[5,5] * X_pred[4,5]) + (A_mat[5,6] * X_pred[4,6]) + (A_mat[5,7] * X_pred[4,7]) + (A_mat[5,8] * X_pred[4,8]) + (B_mat[5,1] * U_seq[4,1]) + (B_mat[5,2] * U_seq[4,2]) + (B_mat[5,3] * U_seq[4,3]) + (B_mat[5,4] * U_seq[4,4]) + (B_mat[5,5] * U_seq[4,5]) + (B_mat[5,6] * U_seq[4,6]);
X_pred[5,6] := (A_mat[6,1] * X_pred[4,1]) + (A_mat[6,2] * X_pred[4,2]) + (A_mat[6,3] * X_pred[4,3]) + (A_mat[6,4] * X_pred[4,4]) + (A_mat[6,5] * X_pred[4,5]) + (A_mat[6,6] * X_pred[4,6]) + (A_mat[6,7] * X_pred[4,7]) + (A_mat[6,8] * X_pred[4,8]) + (B_mat[6,1] * U_seq[4,1]) + (B_mat[6,2] * U_seq[4,2]) + (B_mat[6,3] * U_seq[4,3]) + (B_mat[6,4] * U_seq[4,4]) + (B_mat[6,5] * U_seq[4,5]) + (B_mat[6,6] * U_seq[4,6]);
X_pred[5,7] := (A_mat[7,1] * X_pred[4,1]) + (A_mat[7,2] * X_pred[4,2]) + (A_mat[7,3] * X_pred[4,3]) + (A_mat[7,4] * X_pred[4,4]) + (A_mat[7,5] * X_pred[4,5]) + (A_mat[7,6] * X_pred[4,6]) + (A_mat[7,7] * X_pred[4,7]) + (A_mat[7,8] * X_pred[4,8]) + (B_mat[7,1] * U_seq[4,1]) + (B_mat[7,2] * U_seq[4,2]) + (B_mat[7,3] * U_seq[4,3]) + (B_mat[7,4] * U_seq[4,4]) + (B_mat[7,5] * U_seq[4,5]) + (B_mat[7,6] * U_seq[4,6]);
X_pred[5,8] := (A_mat[8,1] * X_pred[4,1]) + (A_mat[8,2] * X_pred[4,2]) + (A_mat[8,3] * X_pred[4,3]) + (A_mat[8,4] * X_pred[4,4]) + (A_mat[8,5] * X_pred[4,5]) + (A_mat[8,6] * X_pred[4,6]) + (A_mat[8,7] * X_pred[4,7]) + (A_mat[8,8] * X_pred[4,8]) + (B_mat[8,1] * U_seq[4,1]) + (B_mat[8,2] * U_seq[4,2]) + (B_mat[8,3] * U_seq[4,3]) + (B_mat[8,4] * U_seq[4,4]) + (B_mat[8,5] * U_seq[4,5]) + (B_mat[8,6] * U_seq[4,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[4,1] - x_ref[1]) * (X_pred[4,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[4,2] - x_ref[2]) * (X_pred[4,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[4,3] - x_ref[3]) * (X_pred[4,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[4,4] - x_ref[4]) * (X_pred[4,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[4,5] - x_ref[5]) * (X_pred[4,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[4,6] - x_ref[6]) * (X_pred[4,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[4,7] - x_ref[7]) * (X_pred[4,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[4,8] - x_ref[8]) * (X_pred[4,8] - x_ref[8])) + (R_mpc[1] * U_seq[4,1] * U_seq[4,1]) + (R_mpc[2] * U_seq[4,2] * U_seq[4,2]) + (R_mpc[3] * U_seq[4,3] * U_seq[4,3]) + (R_mpc[4] * U_seq[4,4] * U_seq[4,4]) + (R_mpc[5] * U_seq[4,5] * U_seq[4,5]) + (R_mpc[6] * U_seq[4,6] * U_seq[4,6]);
IF X_pred[5,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[5,3] - 1280.0) * (X_pred[5,3] - 1280.0);
END_IF;
IF X_pred[5,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[5,6] - 3500.0) * (X_pred[5,6] - 3500.0);
END_IF;

(* Iteration 2, Forward Step k = 5 -> 6 *)
X_pred[6,1] := (A_mat[1,1] * X_pred[5,1]) + (A_mat[1,2] * X_pred[5,2]) + (A_mat[1,3] * X_pred[5,3]) + (A_mat[1,4] * X_pred[5,4]) + (A_mat[1,5] * X_pred[5,5]) + (A_mat[1,6] * X_pred[5,6]) + (A_mat[1,7] * X_pred[5,7]) + (A_mat[1,8] * X_pred[5,8]) + (B_mat[1,1] * U_seq[5,1]) + (B_mat[1,2] * U_seq[5,2]) + (B_mat[1,3] * U_seq[5,3]) + (B_mat[1,4] * U_seq[5,4]) + (B_mat[1,5] * U_seq[5,5]) + (B_mat[1,6] * U_seq[5,6]);
X_pred[6,2] := (A_mat[2,1] * X_pred[5,1]) + (A_mat[2,2] * X_pred[5,2]) + (A_mat[2,3] * X_pred[5,3]) + (A_mat[2,4] * X_pred[5,4]) + (A_mat[2,5] * X_pred[5,5]) + (A_mat[2,6] * X_pred[5,6]) + (A_mat[2,7] * X_pred[5,7]) + (A_mat[2,8] * X_pred[5,8]) + (B_mat[2,1] * U_seq[5,1]) + (B_mat[2,2] * U_seq[5,2]) + (B_mat[2,3] * U_seq[5,3]) + (B_mat[2,4] * U_seq[5,4]) + (B_mat[2,5] * U_seq[5,5]) + (B_mat[2,6] * U_seq[5,6]);
X_pred[6,3] := (A_mat[3,1] * X_pred[5,1]) + (A_mat[3,2] * X_pred[5,2]) + (A_mat[3,3] * X_pred[5,3]) + (A_mat[3,4] * X_pred[5,4]) + (A_mat[3,5] * X_pred[5,5]) + (A_mat[3,6] * X_pred[5,6]) + (A_mat[3,7] * X_pred[5,7]) + (A_mat[3,8] * X_pred[5,8]) + (B_mat[3,1] * U_seq[5,1]) + (B_mat[3,2] * U_seq[5,2]) + (B_mat[3,3] * U_seq[5,3]) + (B_mat[3,4] * U_seq[5,4]) + (B_mat[3,5] * U_seq[5,5]) + (B_mat[3,6] * U_seq[5,6]);
X_pred[6,4] := (A_mat[4,1] * X_pred[5,1]) + (A_mat[4,2] * X_pred[5,2]) + (A_mat[4,3] * X_pred[5,3]) + (A_mat[4,4] * X_pred[5,4]) + (A_mat[4,5] * X_pred[5,5]) + (A_mat[4,6] * X_pred[5,6]) + (A_mat[4,7] * X_pred[5,7]) + (A_mat[4,8] * X_pred[5,8]) + (B_mat[4,1] * U_seq[5,1]) + (B_mat[4,2] * U_seq[5,2]) + (B_mat[4,3] * U_seq[5,3]) + (B_mat[4,4] * U_seq[5,4]) + (B_mat[4,5] * U_seq[5,5]) + (B_mat[4,6] * U_seq[5,6]);
X_pred[6,5] := (A_mat[5,1] * X_pred[5,1]) + (A_mat[5,2] * X_pred[5,2]) + (A_mat[5,3] * X_pred[5,3]) + (A_mat[5,4] * X_pred[5,4]) + (A_mat[5,5] * X_pred[5,5]) + (A_mat[5,6] * X_pred[5,6]) + (A_mat[5,7] * X_pred[5,7]) + (A_mat[5,8] * X_pred[5,8]) + (B_mat[5,1] * U_seq[5,1]) + (B_mat[5,2] * U_seq[5,2]) + (B_mat[5,3] * U_seq[5,3]) + (B_mat[5,4] * U_seq[5,4]) + (B_mat[5,5] * U_seq[5,5]) + (B_mat[5,6] * U_seq[5,6]);
X_pred[6,6] := (A_mat[6,1] * X_pred[5,1]) + (A_mat[6,2] * X_pred[5,2]) + (A_mat[6,3] * X_pred[5,3]) + (A_mat[6,4] * X_pred[5,4]) + (A_mat[6,5] * X_pred[5,5]) + (A_mat[6,6] * X_pred[5,6]) + (A_mat[6,7] * X_pred[5,7]) + (A_mat[6,8] * X_pred[5,8]) + (B_mat[6,1] * U_seq[5,1]) + (B_mat[6,2] * U_seq[5,2]) + (B_mat[6,3] * U_seq[5,3]) + (B_mat[6,4] * U_seq[5,4]) + (B_mat[6,5] * U_seq[5,5]) + (B_mat[6,6] * U_seq[5,6]);
X_pred[6,7] := (A_mat[7,1] * X_pred[5,1]) + (A_mat[7,2] * X_pred[5,2]) + (A_mat[7,3] * X_pred[5,3]) + (A_mat[7,4] * X_pred[5,4]) + (A_mat[7,5] * X_pred[5,5]) + (A_mat[7,6] * X_pred[5,6]) + (A_mat[7,7] * X_pred[5,7]) + (A_mat[7,8] * X_pred[5,8]) + (B_mat[7,1] * U_seq[5,1]) + (B_mat[7,2] * U_seq[5,2]) + (B_mat[7,3] * U_seq[5,3]) + (B_mat[7,4] * U_seq[5,4]) + (B_mat[7,5] * U_seq[5,5]) + (B_mat[7,6] * U_seq[5,6]);
X_pred[6,8] := (A_mat[8,1] * X_pred[5,1]) + (A_mat[8,2] * X_pred[5,2]) + (A_mat[8,3] * X_pred[5,3]) + (A_mat[8,4] * X_pred[5,4]) + (A_mat[8,5] * X_pred[5,5]) + (A_mat[8,6] * X_pred[5,6]) + (A_mat[8,7] * X_pred[5,7]) + (A_mat[8,8] * X_pred[5,8]) + (B_mat[8,1] * U_seq[5,1]) + (B_mat[8,2] * U_seq[5,2]) + (B_mat[8,3] * U_seq[5,3]) + (B_mat[8,4] * U_seq[5,4]) + (B_mat[8,5] * U_seq[5,5]) + (B_mat[8,6] * U_seq[5,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[5,1] - x_ref[1]) * (X_pred[5,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[5,2] - x_ref[2]) * (X_pred[5,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[5,3] - x_ref[3]) * (X_pred[5,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[5,4] - x_ref[4]) * (X_pred[5,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[5,5] - x_ref[5]) * (X_pred[5,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[5,6] - x_ref[6]) * (X_pred[5,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[5,7] - x_ref[7]) * (X_pred[5,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[5,8] - x_ref[8]) * (X_pred[5,8] - x_ref[8])) + (R_mpc[1] * U_seq[5,1] * U_seq[5,1]) + (R_mpc[2] * U_seq[5,2] * U_seq[5,2]) + (R_mpc[3] * U_seq[5,3] * U_seq[5,3]) + (R_mpc[4] * U_seq[5,4] * U_seq[5,4]) + (R_mpc[5] * U_seq[5,5] * U_seq[5,5]) + (R_mpc[6] * U_seq[5,6] * U_seq[5,6]);
IF X_pred[6,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[6,3] - 1280.0) * (X_pred[6,3] - 1280.0);
END_IF;
IF X_pred[6,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[6,6] - 3500.0) * (X_pred[6,6] - 3500.0);
END_IF;

(* Iteration 2, Forward Step k = 6 -> 7 *)
X_pred[7,1] := (A_mat[1,1] * X_pred[6,1]) + (A_mat[1,2] * X_pred[6,2]) + (A_mat[1,3] * X_pred[6,3]) + (A_mat[1,4] * X_pred[6,4]) + (A_mat[1,5] * X_pred[6,5]) + (A_mat[1,6] * X_pred[6,6]) + (A_mat[1,7] * X_pred[6,7]) + (A_mat[1,8] * X_pred[6,8]) + (B_mat[1,1] * U_seq[6,1]) + (B_mat[1,2] * U_seq[6,2]) + (B_mat[1,3] * U_seq[6,3]) + (B_mat[1,4] * U_seq[6,4]) + (B_mat[1,5] * U_seq[6,5]) + (B_mat[1,6] * U_seq[6,6]);
X_pred[7,2] := (A_mat[2,1] * X_pred[6,1]) + (A_mat[2,2] * X_pred[6,2]) + (A_mat[2,3] * X_pred[6,3]) + (A_mat[2,4] * X_pred[6,4]) + (A_mat[2,5] * X_pred[6,5]) + (A_mat[2,6] * X_pred[6,6]) + (A_mat[2,7] * X_pred[6,7]) + (A_mat[2,8] * X_pred[6,8]) + (B_mat[2,1] * U_seq[6,1]) + (B_mat[2,2] * U_seq[6,2]) + (B_mat[2,3] * U_seq[6,3]) + (B_mat[2,4] * U_seq[6,4]) + (B_mat[2,5] * U_seq[6,5]) + (B_mat[2,6] * U_seq[6,6]);
X_pred[7,3] := (A_mat[3,1] * X_pred[6,1]) + (A_mat[3,2] * X_pred[6,2]) + (A_mat[3,3] * X_pred[6,3]) + (A_mat[3,4] * X_pred[6,4]) + (A_mat[3,5] * X_pred[6,5]) + (A_mat[3,6] * X_pred[6,6]) + (A_mat[3,7] * X_pred[6,7]) + (A_mat[3,8] * X_pred[6,8]) + (B_mat[3,1] * U_seq[6,1]) + (B_mat[3,2] * U_seq[6,2]) + (B_mat[3,3] * U_seq[6,3]) + (B_mat[3,4] * U_seq[6,4]) + (B_mat[3,5] * U_seq[6,5]) + (B_mat[3,6] * U_seq[6,6]);
X_pred[7,4] := (A_mat[4,1] * X_pred[6,1]) + (A_mat[4,2] * X_pred[6,2]) + (A_mat[4,3] * X_pred[6,3]) + (A_mat[4,4] * X_pred[6,4]) + (A_mat[4,5] * X_pred[6,5]) + (A_mat[4,6] * X_pred[6,6]) + (A_mat[4,7] * X_pred[6,7]) + (A_mat[4,8] * X_pred[6,8]) + (B_mat[4,1] * U_seq[6,1]) + (B_mat[4,2] * U_seq[6,2]) + (B_mat[4,3] * U_seq[6,3]) + (B_mat[4,4] * U_seq[6,4]) + (B_mat[4,5] * U_seq[6,5]) + (B_mat[4,6] * U_seq[6,6]);
X_pred[7,5] := (A_mat[5,1] * X_pred[6,1]) + (A_mat[5,2] * X_pred[6,2]) + (A_mat[5,3] * X_pred[6,3]) + (A_mat[5,4] * X_pred[6,4]) + (A_mat[5,5] * X_pred[6,5]) + (A_mat[5,6] * X_pred[6,6]) + (A_mat[5,7] * X_pred[6,7]) + (A_mat[5,8] * X_pred[6,8]) + (B_mat[5,1] * U_seq[6,1]) + (B_mat[5,2] * U_seq[6,2]) + (B_mat[5,3] * U_seq[6,3]) + (B_mat[5,4] * U_seq[6,4]) + (B_mat[5,5] * U_seq[6,5]) + (B_mat[5,6] * U_seq[6,6]);
X_pred[7,6] := (A_mat[6,1] * X_pred[6,1]) + (A_mat[6,2] * X_pred[6,2]) + (A_mat[6,3] * X_pred[6,3]) + (A_mat[6,4] * X_pred[6,4]) + (A_mat[6,5] * X_pred[6,5]) + (A_mat[6,6] * X_pred[6,6]) + (A_mat[6,7] * X_pred[6,7]) + (A_mat[6,8] * X_pred[6,8]) + (B_mat[6,1] * U_seq[6,1]) + (B_mat[6,2] * U_seq[6,2]) + (B_mat[6,3] * U_seq[6,3]) + (B_mat[6,4] * U_seq[6,4]) + (B_mat[6,5] * U_seq[6,5]) + (B_mat[6,6] * U_seq[6,6]);
X_pred[7,7] := (A_mat[7,1] * X_pred[6,1]) + (A_mat[7,2] * X_pred[6,2]) + (A_mat[7,3] * X_pred[6,3]) + (A_mat[7,4] * X_pred[6,4]) + (A_mat[7,5] * X_pred[6,5]) + (A_mat[7,6] * X_pred[6,6]) + (A_mat[7,7] * X_pred[6,7]) + (A_mat[7,8] * X_pred[6,8]) + (B_mat[7,1] * U_seq[6,1]) + (B_mat[7,2] * U_seq[6,2]) + (B_mat[7,3] * U_seq[6,3]) + (B_mat[7,4] * U_seq[6,4]) + (B_mat[7,5] * U_seq[6,5]) + (B_mat[7,6] * U_seq[6,6]);
X_pred[7,8] := (A_mat[8,1] * X_pred[6,1]) + (A_mat[8,2] * X_pred[6,2]) + (A_mat[8,3] * X_pred[6,3]) + (A_mat[8,4] * X_pred[6,4]) + (A_mat[8,5] * X_pred[6,5]) + (A_mat[8,6] * X_pred[6,6]) + (A_mat[8,7] * X_pred[6,7]) + (A_mat[8,8] * X_pred[6,8]) + (B_mat[8,1] * U_seq[6,1]) + (B_mat[8,2] * U_seq[6,2]) + (B_mat[8,3] * U_seq[6,3]) + (B_mat[8,4] * U_seq[6,4]) + (B_mat[8,5] * U_seq[6,5]) + (B_mat[8,6] * U_seq[6,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[6,1] - x_ref[1]) * (X_pred[6,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[6,2] - x_ref[2]) * (X_pred[6,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[6,3] - x_ref[3]) * (X_pred[6,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[6,4] - x_ref[4]) * (X_pred[6,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[6,5] - x_ref[5]) * (X_pred[6,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[6,6] - x_ref[6]) * (X_pred[6,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[6,7] - x_ref[7]) * (X_pred[6,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[6,8] - x_ref[8]) * (X_pred[6,8] - x_ref[8])) + (R_mpc[1] * U_seq[6,1] * U_seq[6,1]) + (R_mpc[2] * U_seq[6,2] * U_seq[6,2]) + (R_mpc[3] * U_seq[6,3] * U_seq[6,3]) + (R_mpc[4] * U_seq[6,4] * U_seq[6,4]) + (R_mpc[5] * U_seq[6,5] * U_seq[6,5]) + (R_mpc[6] * U_seq[6,6] * U_seq[6,6]);
IF X_pred[7,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[7,3] - 1280.0) * (X_pred[7,3] - 1280.0);
END_IF;
IF X_pred[7,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[7,6] - 3500.0) * (X_pred[7,6] - 3500.0);
END_IF;

(* Iteration 2, Forward Step k = 7 -> 8 *)
X_pred[8,1] := (A_mat[1,1] * X_pred[7,1]) + (A_mat[1,2] * X_pred[7,2]) + (A_mat[1,3] * X_pred[7,3]) + (A_mat[1,4] * X_pred[7,4]) + (A_mat[1,5] * X_pred[7,5]) + (A_mat[1,6] * X_pred[7,6]) + (A_mat[1,7] * X_pred[7,7]) + (A_mat[1,8] * X_pred[7,8]) + (B_mat[1,1] * U_seq[7,1]) + (B_mat[1,2] * U_seq[7,2]) + (B_mat[1,3] * U_seq[7,3]) + (B_mat[1,4] * U_seq[7,4]) + (B_mat[1,5] * U_seq[7,5]) + (B_mat[1,6] * U_seq[7,6]);
X_pred[8,2] := (A_mat[2,1] * X_pred[7,1]) + (A_mat[2,2] * X_pred[7,2]) + (A_mat[2,3] * X_pred[7,3]) + (A_mat[2,4] * X_pred[7,4]) + (A_mat[2,5] * X_pred[7,5]) + (A_mat[2,6] * X_pred[7,6]) + (A_mat[2,7] * X_pred[7,7]) + (A_mat[2,8] * X_pred[7,8]) + (B_mat[2,1] * U_seq[7,1]) + (B_mat[2,2] * U_seq[7,2]) + (B_mat[2,3] * U_seq[7,3]) + (B_mat[2,4] * U_seq[7,4]) + (B_mat[2,5] * U_seq[7,5]) + (B_mat[2,6] * U_seq[7,6]);
X_pred[8,3] := (A_mat[3,1] * X_pred[7,1]) + (A_mat[3,2] * X_pred[7,2]) + (A_mat[3,3] * X_pred[7,3]) + (A_mat[3,4] * X_pred[7,4]) + (A_mat[3,5] * X_pred[7,5]) + (A_mat[3,6] * X_pred[7,6]) + (A_mat[3,7] * X_pred[7,7]) + (A_mat[3,8] * X_pred[7,8]) + (B_mat[3,1] * U_seq[7,1]) + (B_mat[3,2] * U_seq[7,2]) + (B_mat[3,3] * U_seq[7,3]) + (B_mat[3,4] * U_seq[7,4]) + (B_mat[3,5] * U_seq[7,5]) + (B_mat[3,6] * U_seq[7,6]);
X_pred[8,4] := (A_mat[4,1] * X_pred[7,1]) + (A_mat[4,2] * X_pred[7,2]) + (A_mat[4,3] * X_pred[7,3]) + (A_mat[4,4] * X_pred[7,4]) + (A_mat[4,5] * X_pred[7,5]) + (A_mat[4,6] * X_pred[7,6]) + (A_mat[4,7] * X_pred[7,7]) + (A_mat[4,8] * X_pred[7,8]) + (B_mat[4,1] * U_seq[7,1]) + (B_mat[4,2] * U_seq[7,2]) + (B_mat[4,3] * U_seq[7,3]) + (B_mat[4,4] * U_seq[7,4]) + (B_mat[4,5] * U_seq[7,5]) + (B_mat[4,6] * U_seq[7,6]);
X_pred[8,5] := (A_mat[5,1] * X_pred[7,1]) + (A_mat[5,2] * X_pred[7,2]) + (A_mat[5,3] * X_pred[7,3]) + (A_mat[5,4] * X_pred[7,4]) + (A_mat[5,5] * X_pred[7,5]) + (A_mat[5,6] * X_pred[7,6]) + (A_mat[5,7] * X_pred[7,7]) + (A_mat[5,8] * X_pred[7,8]) + (B_mat[5,1] * U_seq[7,1]) + (B_mat[5,2] * U_seq[7,2]) + (B_mat[5,3] * U_seq[7,3]) + (B_mat[5,4] * U_seq[7,4]) + (B_mat[5,5] * U_seq[7,5]) + (B_mat[5,6] * U_seq[7,6]);
X_pred[8,6] := (A_mat[6,1] * X_pred[7,1]) + (A_mat[6,2] * X_pred[7,2]) + (A_mat[6,3] * X_pred[7,3]) + (A_mat[6,4] * X_pred[7,4]) + (A_mat[6,5] * X_pred[7,5]) + (A_mat[6,6] * X_pred[7,6]) + (A_mat[6,7] * X_pred[7,7]) + (A_mat[6,8] * X_pred[7,8]) + (B_mat[6,1] * U_seq[7,1]) + (B_mat[6,2] * U_seq[7,2]) + (B_mat[6,3] * U_seq[7,3]) + (B_mat[6,4] * U_seq[7,4]) + (B_mat[6,5] * U_seq[7,5]) + (B_mat[6,6] * U_seq[7,6]);
X_pred[8,7] := (A_mat[7,1] * X_pred[7,1]) + (A_mat[7,2] * X_pred[7,2]) + (A_mat[7,3] * X_pred[7,3]) + (A_mat[7,4] * X_pred[7,4]) + (A_mat[7,5] * X_pred[7,5]) + (A_mat[7,6] * X_pred[7,6]) + (A_mat[7,7] * X_pred[7,7]) + (A_mat[7,8] * X_pred[7,8]) + (B_mat[7,1] * U_seq[7,1]) + (B_mat[7,2] * U_seq[7,2]) + (B_mat[7,3] * U_seq[7,3]) + (B_mat[7,4] * U_seq[7,4]) + (B_mat[7,5] * U_seq[7,5]) + (B_mat[7,6] * U_seq[7,6]);
X_pred[8,8] := (A_mat[8,1] * X_pred[7,1]) + (A_mat[8,2] * X_pred[7,2]) + (A_mat[8,3] * X_pred[7,3]) + (A_mat[8,4] * X_pred[7,4]) + (A_mat[8,5] * X_pred[7,5]) + (A_mat[8,6] * X_pred[7,6]) + (A_mat[8,7] * X_pred[7,7]) + (A_mat[8,8] * X_pred[7,8]) + (B_mat[8,1] * U_seq[7,1]) + (B_mat[8,2] * U_seq[7,2]) + (B_mat[8,3] * U_seq[7,3]) + (B_mat[8,4] * U_seq[7,4]) + (B_mat[8,5] * U_seq[7,5]) + (B_mat[8,6] * U_seq[7,6]);
rStageCostAccum := rStageCostAccum + (Q_mpc[1] * (X_pred[7,1] - x_ref[1]) * (X_pred[7,1] - x_ref[1])) + (Q_mpc[2] * (X_pred[7,2] - x_ref[2]) * (X_pred[7,2] - x_ref[2])) + (Q_mpc[3] * (X_pred[7,3] - x_ref[3]) * (X_pred[7,3] - x_ref[3])) + (Q_mpc[4] * (X_pred[7,4] - x_ref[4]) * (X_pred[7,4] - x_ref[4])) + (Q_mpc[5] * (X_pred[7,5] - x_ref[5]) * (X_pred[7,5] - x_ref[5])) + (Q_mpc[6] * (X_pred[7,6] - x_ref[6]) * (X_pred[7,6] - x_ref[6])) + (Q_mpc[7] * (X_pred[7,7] - x_ref[7]) * (X_pred[7,7] - x_ref[7])) + (Q_mpc[8] * (X_pred[7,8] - x_ref[8]) * (X_pred[7,8] - x_ref[8])) + (R_mpc[1] * U_seq[7,1] * U_seq[7,1]) + (R_mpc[2] * U_seq[7,2] * U_seq[7,2]) + (R_mpc[3] * U_seq[7,3] * U_seq[7,3]) + (R_mpc[4] * U_seq[7,4] * U_seq[7,4]) + (R_mpc[5] * U_seq[7,5] * U_seq[7,5]) + (R_mpc[6] * U_seq[7,6] * U_seq[7,6]);
IF X_pred[8,3] > 1280.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[8,3] - 1280.0) * (X_pred[8,3] - 1280.0);
END_IF;
IF X_pred[8,6] > 3500.0 THEN
    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[8,6] - 3500.0) * (X_pred[8,6] - 3500.0);
END_IF;

rTerminalCost := (P_mpc[1] * (X_pred[8,1] - x_ref[1]) * (X_pred[8,1] - x_ref[1])) + (P_mpc[2] * (X_pred[8,2] - x_ref[2]) * (X_pred[8,2] - x_ref[2])) + (P_mpc[3] * (X_pred[8,3] - x_ref[3]) * (X_pred[8,3] - x_ref[3])) + (P_mpc[4] * (X_pred[8,4] - x_ref[4]) * (X_pred[8,4] - x_ref[4])) + (P_mpc[5] * (X_pred[8,5] - x_ref[5]) * (X_pred[8,5] - x_ref[5])) + (P_mpc[6] * (X_pred[8,6] - x_ref[6]) * (X_pred[8,6] - x_ref[6])) + (P_mpc[7] * (X_pred[8,7] - x_ref[7]) * (X_pred[8,7] - x_ref[7])) + (P_mpc[8] * (X_pred[8,8] - x_ref[8]) * (X_pred[8,8] - x_ref[8]));
rMPC_OptCost_J := rStageCostAccum + rTerminalCost + rSoftConstraintPenalty;

(* Iteration 2, Backward Adjoint Co-State Initialization at k = 8 *)
Lambda_adj[8,1] := 2.0 * P_mpc[1] * (X_pred[8,1] - x_ref[1]);
Lambda_adj[8,2] := 2.0 * P_mpc[2] * (X_pred[8,2] - x_ref[2]);
Lambda_adj[8,3] := 2.0 * P_mpc[3] * (X_pred[8,3] - x_ref[3]);
Lambda_adj[8,4] := 2.0 * P_mpc[4] * (X_pred[8,4] - x_ref[4]);
Lambda_adj[8,5] := 2.0 * P_mpc[5] * (X_pred[8,5] - x_ref[5]);
Lambda_adj[8,6] := 2.0 * P_mpc[6] * (X_pred[8,6] - x_ref[6]);
Lambda_adj[8,7] := 2.0 * P_mpc[7] * (X_pred[8,7] - x_ref[7]);
Lambda_adj[8,8] := 2.0 * P_mpc[8] * (X_pred[8,8] - x_ref[8]);

(* Iteration 2, Adjoint & Gradient Step k = 7 *)
Lambda_adj[7,1] := (2.0 * Q_mpc[1] * (X_pred[7,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[8,1]) + (A_mat[2,1] * Lambda_adj[8,2]) + (A_mat[3,1] * Lambda_adj[8,3]) + (A_mat[4,1] * Lambda_adj[8,4]) + (A_mat[5,1] * Lambda_adj[8,5]) + (A_mat[6,1] * Lambda_adj[8,6]) + (A_mat[7,1] * Lambda_adj[8,7]) + (A_mat[8,1] * Lambda_adj[8,8]);
Lambda_adj[7,2] := (2.0 * Q_mpc[2] * (X_pred[7,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[8,1]) + (A_mat[2,2] * Lambda_adj[8,2]) + (A_mat[3,2] * Lambda_adj[8,3]) + (A_mat[4,2] * Lambda_adj[8,4]) + (A_mat[5,2] * Lambda_adj[8,5]) + (A_mat[6,2] * Lambda_adj[8,6]) + (A_mat[7,2] * Lambda_adj[8,7]) + (A_mat[8,2] * Lambda_adj[8,8]);
Lambda_adj[7,3] := (2.0 * Q_mpc[3] * (X_pred[7,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[8,1]) + (A_mat[2,3] * Lambda_adj[8,2]) + (A_mat[3,3] * Lambda_adj[8,3]) + (A_mat[4,3] * Lambda_adj[8,4]) + (A_mat[5,3] * Lambda_adj[8,5]) + (A_mat[6,3] * Lambda_adj[8,6]) + (A_mat[7,3] * Lambda_adj[8,7]) + (A_mat[8,3] * Lambda_adj[8,8]);
Lambda_adj[7,4] := (2.0 * Q_mpc[4] * (X_pred[7,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[8,1]) + (A_mat[2,4] * Lambda_adj[8,2]) + (A_mat[3,4] * Lambda_adj[8,3]) + (A_mat[4,4] * Lambda_adj[8,4]) + (A_mat[5,4] * Lambda_adj[8,5]) + (A_mat[6,4] * Lambda_adj[8,6]) + (A_mat[7,4] * Lambda_adj[8,7]) + (A_mat[8,4] * Lambda_adj[8,8]);
Lambda_adj[7,5] := (2.0 * Q_mpc[5] * (X_pred[7,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[8,1]) + (A_mat[2,5] * Lambda_adj[8,2]) + (A_mat[3,5] * Lambda_adj[8,3]) + (A_mat[4,5] * Lambda_adj[8,4]) + (A_mat[5,5] * Lambda_adj[8,5]) + (A_mat[6,5] * Lambda_adj[8,6]) + (A_mat[7,5] * Lambda_adj[8,7]) + (A_mat[8,5] * Lambda_adj[8,8]);
Lambda_adj[7,6] := (2.0 * Q_mpc[6] * (X_pred[7,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[8,1]) + (A_mat[2,6] * Lambda_adj[8,2]) + (A_mat[3,6] * Lambda_adj[8,3]) + (A_mat[4,6] * Lambda_adj[8,4]) + (A_mat[5,6] * Lambda_adj[8,5]) + (A_mat[6,6] * Lambda_adj[8,6]) + (A_mat[7,6] * Lambda_adj[8,7]) + (A_mat[8,6] * Lambda_adj[8,8]);
Lambda_adj[7,7] := (2.0 * Q_mpc[7] * (X_pred[7,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[8,1]) + (A_mat[2,7] * Lambda_adj[8,2]) + (A_mat[3,7] * Lambda_adj[8,3]) + (A_mat[4,7] * Lambda_adj[8,4]) + (A_mat[5,7] * Lambda_adj[8,5]) + (A_mat[6,7] * Lambda_adj[8,6]) + (A_mat[7,7] * Lambda_adj[8,7]) + (A_mat[8,7] * Lambda_adj[8,8]);
Lambda_adj[7,8] := (2.0 * Q_mpc[8] * (X_pred[7,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[8,1]) + (A_mat[2,8] * Lambda_adj[8,2]) + (A_mat[3,8] * Lambda_adj[8,3]) + (A_mat[4,8] * Lambda_adj[8,4]) + (A_mat[5,8] * Lambda_adj[8,5]) + (A_mat[6,8] * Lambda_adj[8,6]) + (A_mat[7,8] * Lambda_adj[8,7]) + (A_mat[8,8] * Lambda_adj[8,8]);
Grad_U[7,1] := (2.0 * R_mpc[1] * U_seq[7,1]) + (2.0 * Rd_mpc[1] * (U_seq[7,1] - U_seq[6,1])) + (B_mat[1,1] * Lambda_adj[8,1]) + (B_mat[2,1] * Lambda_adj[8,2]) + (B_mat[3,1] * Lambda_adj[8,3]) + (B_mat[4,1] * Lambda_adj[8,4]) + (B_mat[5,1] * Lambda_adj[8,5]) + (B_mat[6,1] * Lambda_adj[8,6]) + (B_mat[7,1] * Lambda_adj[8,7]) + (B_mat[8,1] * Lambda_adj[8,8]);
U_seq[7,1] := U_seq[7,1] - (rPgdStepSize * Grad_U[7,1]);
IF U_seq[7,1] > U_max_box[1] THEN U_seq[7,1] := U_max_box[1]; END_IF;
IF U_seq[7,1] < U_min_box[1] THEN U_seq[7,1] := U_min_box[1]; END_IF;
IF (U_seq[7,1] - U_seq[6,1]) > dU_slew_max[1] THEN
    U_seq[7,1] := U_seq[6,1] + dU_slew_max[1];
ELSIF (U_seq[7,1] - U_seq[6,1]) < -dU_slew_max[1] THEN
    U_seq[7,1] := U_seq[6,1] - dU_slew_max[1];
END_IF;
Grad_U[7,2] := (2.0 * R_mpc[2] * U_seq[7,2]) + (2.0 * Rd_mpc[2] * (U_seq[7,2] - U_seq[6,2])) + (B_mat[1,2] * Lambda_adj[8,1]) + (B_mat[2,2] * Lambda_adj[8,2]) + (B_mat[3,2] * Lambda_adj[8,3]) + (B_mat[4,2] * Lambda_adj[8,4]) + (B_mat[5,2] * Lambda_adj[8,5]) + (B_mat[6,2] * Lambda_adj[8,6]) + (B_mat[7,2] * Lambda_adj[8,7]) + (B_mat[8,2] * Lambda_adj[8,8]);
U_seq[7,2] := U_seq[7,2] - (rPgdStepSize * Grad_U[7,2]);
IF U_seq[7,2] > U_max_box[2] THEN U_seq[7,2] := U_max_box[2]; END_IF;
IF U_seq[7,2] < U_min_box[2] THEN U_seq[7,2] := U_min_box[2]; END_IF;
IF (U_seq[7,2] - U_seq[6,2]) > dU_slew_max[2] THEN
    U_seq[7,2] := U_seq[6,2] + dU_slew_max[2];
ELSIF (U_seq[7,2] - U_seq[6,2]) < -dU_slew_max[2] THEN
    U_seq[7,2] := U_seq[6,2] - dU_slew_max[2];
END_IF;
Grad_U[7,3] := (2.0 * R_mpc[3] * U_seq[7,3]) + (2.0 * Rd_mpc[3] * (U_seq[7,3] - U_seq[6,3])) + (B_mat[1,3] * Lambda_adj[8,1]) + (B_mat[2,3] * Lambda_adj[8,2]) + (B_mat[3,3] * Lambda_adj[8,3]) + (B_mat[4,3] * Lambda_adj[8,4]) + (B_mat[5,3] * Lambda_adj[8,5]) + (B_mat[6,3] * Lambda_adj[8,6]) + (B_mat[7,3] * Lambda_adj[8,7]) + (B_mat[8,3] * Lambda_adj[8,8]);
U_seq[7,3] := U_seq[7,3] - (rPgdStepSize * Grad_U[7,3]);
IF U_seq[7,3] > U_max_box[3] THEN U_seq[7,3] := U_max_box[3]; END_IF;
IF U_seq[7,3] < U_min_box[3] THEN U_seq[7,3] := U_min_box[3]; END_IF;
IF (U_seq[7,3] - U_seq[6,3]) > dU_slew_max[3] THEN
    U_seq[7,3] := U_seq[6,3] + dU_slew_max[3];
ELSIF (U_seq[7,3] - U_seq[6,3]) < -dU_slew_max[3] THEN
    U_seq[7,3] := U_seq[6,3] - dU_slew_max[3];
END_IF;
Grad_U[7,4] := (2.0 * R_mpc[4] * U_seq[7,4]) + (2.0 * Rd_mpc[4] * (U_seq[7,4] - U_seq[6,4])) + (B_mat[1,4] * Lambda_adj[8,1]) + (B_mat[2,4] * Lambda_adj[8,2]) + (B_mat[3,4] * Lambda_adj[8,3]) + (B_mat[4,4] * Lambda_adj[8,4]) + (B_mat[5,4] * Lambda_adj[8,5]) + (B_mat[6,4] * Lambda_adj[8,6]) + (B_mat[7,4] * Lambda_adj[8,7]) + (B_mat[8,4] * Lambda_adj[8,8]);
U_seq[7,4] := U_seq[7,4] - (rPgdStepSize * Grad_U[7,4]);
IF U_seq[7,4] > U_max_box[4] THEN U_seq[7,4] := U_max_box[4]; END_IF;
IF U_seq[7,4] < U_min_box[4] THEN U_seq[7,4] := U_min_box[4]; END_IF;
IF (U_seq[7,4] - U_seq[6,4]) > dU_slew_max[4] THEN
    U_seq[7,4] := U_seq[6,4] + dU_slew_max[4];
ELSIF (U_seq[7,4] - U_seq[6,4]) < -dU_slew_max[4] THEN
    U_seq[7,4] := U_seq[6,4] - dU_slew_max[4];
END_IF;
Grad_U[7,5] := (2.0 * R_mpc[5] * U_seq[7,5]) + (2.0 * Rd_mpc[5] * (U_seq[7,5] - U_seq[6,5])) + (B_mat[1,5] * Lambda_adj[8,1]) + (B_mat[2,5] * Lambda_adj[8,2]) + (B_mat[3,5] * Lambda_adj[8,3]) + (B_mat[4,5] * Lambda_adj[8,4]) + (B_mat[5,5] * Lambda_adj[8,5]) + (B_mat[6,5] * Lambda_adj[8,6]) + (B_mat[7,5] * Lambda_adj[8,7]) + (B_mat[8,5] * Lambda_adj[8,8]);
U_seq[7,5] := U_seq[7,5] - (rPgdStepSize * Grad_U[7,5]);
IF U_seq[7,5] > U_max_box[5] THEN U_seq[7,5] := U_max_box[5]; END_IF;
IF U_seq[7,5] < U_min_box[5] THEN U_seq[7,5] := U_min_box[5]; END_IF;
IF (U_seq[7,5] - U_seq[6,5]) > dU_slew_max[5] THEN
    U_seq[7,5] := U_seq[6,5] + dU_slew_max[5];
ELSIF (U_seq[7,5] - U_seq[6,5]) < -dU_slew_max[5] THEN
    U_seq[7,5] := U_seq[6,5] - dU_slew_max[5];
END_IF;
Grad_U[7,6] := (2.0 * R_mpc[6] * U_seq[7,6]) + (2.0 * Rd_mpc[6] * (U_seq[7,6] - U_seq[6,6])) + (B_mat[1,6] * Lambda_adj[8,1]) + (B_mat[2,6] * Lambda_adj[8,2]) + (B_mat[3,6] * Lambda_adj[8,3]) + (B_mat[4,6] * Lambda_adj[8,4]) + (B_mat[5,6] * Lambda_adj[8,5]) + (B_mat[6,6] * Lambda_adj[8,6]) + (B_mat[7,6] * Lambda_adj[8,7]) + (B_mat[8,6] * Lambda_adj[8,8]);
U_seq[7,6] := U_seq[7,6] - (rPgdStepSize * Grad_U[7,6]);
IF U_seq[7,6] > U_max_box[6] THEN U_seq[7,6] := U_max_box[6]; END_IF;
IF U_seq[7,6] < U_min_box[6] THEN U_seq[7,6] := U_min_box[6]; END_IF;
IF (U_seq[7,6] - U_seq[6,6]) > dU_slew_max[6] THEN
    U_seq[7,6] := U_seq[6,6] + dU_slew_max[6];
ELSIF (U_seq[7,6] - U_seq[6,6]) < -dU_slew_max[6] THEN
    U_seq[7,6] := U_seq[6,6] - dU_slew_max[6];
END_IF;

(* Iteration 2, Adjoint & Gradient Step k = 6 *)
Lambda_adj[6,1] := (2.0 * Q_mpc[1] * (X_pred[6,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[7,1]) + (A_mat[2,1] * Lambda_adj[7,2]) + (A_mat[3,1] * Lambda_adj[7,3]) + (A_mat[4,1] * Lambda_adj[7,4]) + (A_mat[5,1] * Lambda_adj[7,5]) + (A_mat[6,1] * Lambda_adj[7,6]) + (A_mat[7,1] * Lambda_adj[7,7]) + (A_mat[8,1] * Lambda_adj[7,8]);
Lambda_adj[6,2] := (2.0 * Q_mpc[2] * (X_pred[6,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[7,1]) + (A_mat[2,2] * Lambda_adj[7,2]) + (A_mat[3,2] * Lambda_adj[7,3]) + (A_mat[4,2] * Lambda_adj[7,4]) + (A_mat[5,2] * Lambda_adj[7,5]) + (A_mat[6,2] * Lambda_adj[7,6]) + (A_mat[7,2] * Lambda_adj[7,7]) + (A_mat[8,2] * Lambda_adj[7,8]);
Lambda_adj[6,3] := (2.0 * Q_mpc[3] * (X_pred[6,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[7,1]) + (A_mat[2,3] * Lambda_adj[7,2]) + (A_mat[3,3] * Lambda_adj[7,3]) + (A_mat[4,3] * Lambda_adj[7,4]) + (A_mat[5,3] * Lambda_adj[7,5]) + (A_mat[6,3] * Lambda_adj[7,6]) + (A_mat[7,3] * Lambda_adj[7,7]) + (A_mat[8,3] * Lambda_adj[7,8]);
Lambda_adj[6,4] := (2.0 * Q_mpc[4] * (X_pred[6,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[7,1]) + (A_mat[2,4] * Lambda_adj[7,2]) + (A_mat[3,4] * Lambda_adj[7,3]) + (A_mat[4,4] * Lambda_adj[7,4]) + (A_mat[5,4] * Lambda_adj[7,5]) + (A_mat[6,4] * Lambda_adj[7,6]) + (A_mat[7,4] * Lambda_adj[7,7]) + (A_mat[8,4] * Lambda_adj[7,8]);
Lambda_adj[6,5] := (2.0 * Q_mpc[5] * (X_pred[6,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[7,1]) + (A_mat[2,5] * Lambda_adj[7,2]) + (A_mat[3,5] * Lambda_adj[7,3]) + (A_mat[4,5] * Lambda_adj[7,4]) + (A_mat[5,5] * Lambda_adj[7,5]) + (A_mat[6,5] * Lambda_adj[7,6]) + (A_mat[7,5] * Lambda_adj[7,7]) + (A_mat[8,5] * Lambda_adj[7,8]);
Lambda_adj[6,6] := (2.0 * Q_mpc[6] * (X_pred[6,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[7,1]) + (A_mat[2,6] * Lambda_adj[7,2]) + (A_mat[3,6] * Lambda_adj[7,3]) + (A_mat[4,6] * Lambda_adj[7,4]) + (A_mat[5,6] * Lambda_adj[7,5]) + (A_mat[6,6] * Lambda_adj[7,6]) + (A_mat[7,6] * Lambda_adj[7,7]) + (A_mat[8,6] * Lambda_adj[7,8]);
Lambda_adj[6,7] := (2.0 * Q_mpc[7] * (X_pred[6,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[7,1]) + (A_mat[2,7] * Lambda_adj[7,2]) + (A_mat[3,7] * Lambda_adj[7,3]) + (A_mat[4,7] * Lambda_adj[7,4]) + (A_mat[5,7] * Lambda_adj[7,5]) + (A_mat[6,7] * Lambda_adj[7,6]) + (A_mat[7,7] * Lambda_adj[7,7]) + (A_mat[8,7] * Lambda_adj[7,8]);
Lambda_adj[6,8] := (2.0 * Q_mpc[8] * (X_pred[6,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[7,1]) + (A_mat[2,8] * Lambda_adj[7,2]) + (A_mat[3,8] * Lambda_adj[7,3]) + (A_mat[4,8] * Lambda_adj[7,4]) + (A_mat[5,8] * Lambda_adj[7,5]) + (A_mat[6,8] * Lambda_adj[7,6]) + (A_mat[7,8] * Lambda_adj[7,7]) + (A_mat[8,8] * Lambda_adj[7,8]);
Grad_U[6,1] := (2.0 * R_mpc[1] * U_seq[6,1]) + (2.0 * Rd_mpc[1] * (U_seq[6,1] - U_seq[5,1])) + (B_mat[1,1] * Lambda_adj[7,1]) + (B_mat[2,1] * Lambda_adj[7,2]) + (B_mat[3,1] * Lambda_adj[7,3]) + (B_mat[4,1] * Lambda_adj[7,4]) + (B_mat[5,1] * Lambda_adj[7,5]) + (B_mat[6,1] * Lambda_adj[7,6]) + (B_mat[7,1] * Lambda_adj[7,7]) + (B_mat[8,1] * Lambda_adj[7,8]);
U_seq[6,1] := U_seq[6,1] - (rPgdStepSize * Grad_U[6,1]);
IF U_seq[6,1] > U_max_box[1] THEN U_seq[6,1] := U_max_box[1]; END_IF;
IF U_seq[6,1] < U_min_box[1] THEN U_seq[6,1] := U_min_box[1]; END_IF;
IF (U_seq[6,1] - U_seq[5,1]) > dU_slew_max[1] THEN
    U_seq[6,1] := U_seq[5,1] + dU_slew_max[1];
ELSIF (U_seq[6,1] - U_seq[5,1]) < -dU_slew_max[1] THEN
    U_seq[6,1] := U_seq[5,1] - dU_slew_max[1];
END_IF;
Grad_U[6,2] := (2.0 * R_mpc[2] * U_seq[6,2]) + (2.0 * Rd_mpc[2] * (U_seq[6,2] - U_seq[5,2])) + (B_mat[1,2] * Lambda_adj[7,1]) + (B_mat[2,2] * Lambda_adj[7,2]) + (B_mat[3,2] * Lambda_adj[7,3]) + (B_mat[4,2] * Lambda_adj[7,4]) + (B_mat[5,2] * Lambda_adj[7,5]) + (B_mat[6,2] * Lambda_adj[7,6]) + (B_mat[7,2] * Lambda_adj[7,7]) + (B_mat[8,2] * Lambda_adj[7,8]);
U_seq[6,2] := U_seq[6,2] - (rPgdStepSize * Grad_U[6,2]);
IF U_seq[6,2] > U_max_box[2] THEN U_seq[6,2] := U_max_box[2]; END_IF;
IF U_seq[6,2] < U_min_box[2] THEN U_seq[6,2] := U_min_box[2]; END_IF;
IF (U_seq[6,2] - U_seq[5,2]) > dU_slew_max[2] THEN
    U_seq[6,2] := U_seq[5,2] + dU_slew_max[2];
ELSIF (U_seq[6,2] - U_seq[5,2]) < -dU_slew_max[2] THEN
    U_seq[6,2] := U_seq[5,2] - dU_slew_max[2];
END_IF;
Grad_U[6,3] := (2.0 * R_mpc[3] * U_seq[6,3]) + (2.0 * Rd_mpc[3] * (U_seq[6,3] - U_seq[5,3])) + (B_mat[1,3] * Lambda_adj[7,1]) + (B_mat[2,3] * Lambda_adj[7,2]) + (B_mat[3,3] * Lambda_adj[7,3]) + (B_mat[4,3] * Lambda_adj[7,4]) + (B_mat[5,3] * Lambda_adj[7,5]) + (B_mat[6,3] * Lambda_adj[7,6]) + (B_mat[7,3] * Lambda_adj[7,7]) + (B_mat[8,3] * Lambda_adj[7,8]);
U_seq[6,3] := U_seq[6,3] - (rPgdStepSize * Grad_U[6,3]);
IF U_seq[6,3] > U_max_box[3] THEN U_seq[6,3] := U_max_box[3]; END_IF;
IF U_seq[6,3] < U_min_box[3] THEN U_seq[6,3] := U_min_box[3]; END_IF;
IF (U_seq[6,3] - U_seq[5,3]) > dU_slew_max[3] THEN
    U_seq[6,3] := U_seq[5,3] + dU_slew_max[3];
ELSIF (U_seq[6,3] - U_seq[5,3]) < -dU_slew_max[3] THEN
    U_seq[6,3] := U_seq[5,3] - dU_slew_max[3];
END_IF;
Grad_U[6,4] := (2.0 * R_mpc[4] * U_seq[6,4]) + (2.0 * Rd_mpc[4] * (U_seq[6,4] - U_seq[5,4])) + (B_mat[1,4] * Lambda_adj[7,1]) + (B_mat[2,4] * Lambda_adj[7,2]) + (B_mat[3,4] * Lambda_adj[7,3]) + (B_mat[4,4] * Lambda_adj[7,4]) + (B_mat[5,4] * Lambda_adj[7,5]) + (B_mat[6,4] * Lambda_adj[7,6]) + (B_mat[7,4] * Lambda_adj[7,7]) + (B_mat[8,4] * Lambda_adj[7,8]);
U_seq[6,4] := U_seq[6,4] - (rPgdStepSize * Grad_U[6,4]);
IF U_seq[6,4] > U_max_box[4] THEN U_seq[6,4] := U_max_box[4]; END_IF;
IF U_seq[6,4] < U_min_box[4] THEN U_seq[6,4] := U_min_box[4]; END_IF;
IF (U_seq[6,4] - U_seq[5,4]) > dU_slew_max[4] THEN
    U_seq[6,4] := U_seq[5,4] + dU_slew_max[4];
ELSIF (U_seq[6,4] - U_seq[5,4]) < -dU_slew_max[4] THEN
    U_seq[6,4] := U_seq[5,4] - dU_slew_max[4];
END_IF;
Grad_U[6,5] := (2.0 * R_mpc[5] * U_seq[6,5]) + (2.0 * Rd_mpc[5] * (U_seq[6,5] - U_seq[5,5])) + (B_mat[1,5] * Lambda_adj[7,1]) + (B_mat[2,5] * Lambda_adj[7,2]) + (B_mat[3,5] * Lambda_adj[7,3]) + (B_mat[4,5] * Lambda_adj[7,4]) + (B_mat[5,5] * Lambda_adj[7,5]) + (B_mat[6,5] * Lambda_adj[7,6]) + (B_mat[7,5] * Lambda_adj[7,7]) + (B_mat[8,5] * Lambda_adj[7,8]);
U_seq[6,5] := U_seq[6,5] - (rPgdStepSize * Grad_U[6,5]);
IF U_seq[6,5] > U_max_box[5] THEN U_seq[6,5] := U_max_box[5]; END_IF;
IF U_seq[6,5] < U_min_box[5] THEN U_seq[6,5] := U_min_box[5]; END_IF;
IF (U_seq[6,5] - U_seq[5,5]) > dU_slew_max[5] THEN
    U_seq[6,5] := U_seq[5,5] + dU_slew_max[5];
ELSIF (U_seq[6,5] - U_seq[5,5]) < -dU_slew_max[5] THEN
    U_seq[6,5] := U_seq[5,5] - dU_slew_max[5];
END_IF;
Grad_U[6,6] := (2.0 * R_mpc[6] * U_seq[6,6]) + (2.0 * Rd_mpc[6] * (U_seq[6,6] - U_seq[5,6])) + (B_mat[1,6] * Lambda_adj[7,1]) + (B_mat[2,6] * Lambda_adj[7,2]) + (B_mat[3,6] * Lambda_adj[7,3]) + (B_mat[4,6] * Lambda_adj[7,4]) + (B_mat[5,6] * Lambda_adj[7,5]) + (B_mat[6,6] * Lambda_adj[7,6]) + (B_mat[7,6] * Lambda_adj[7,7]) + (B_mat[8,6] * Lambda_adj[7,8]);
U_seq[6,6] := U_seq[6,6] - (rPgdStepSize * Grad_U[6,6]);
IF U_seq[6,6] > U_max_box[6] THEN U_seq[6,6] := U_max_box[6]; END_IF;
IF U_seq[6,6] < U_min_box[6] THEN U_seq[6,6] := U_min_box[6]; END_IF;
IF (U_seq[6,6] - U_seq[5,6]) > dU_slew_max[6] THEN
    U_seq[6,6] := U_seq[5,6] + dU_slew_max[6];
ELSIF (U_seq[6,6] - U_seq[5,6]) < -dU_slew_max[6] THEN
    U_seq[6,6] := U_seq[5,6] - dU_slew_max[6];
END_IF;

(* Iteration 2, Adjoint & Gradient Step k = 5 *)
Lambda_adj[5,1] := (2.0 * Q_mpc[1] * (X_pred[5,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[6,1]) + (A_mat[2,1] * Lambda_adj[6,2]) + (A_mat[3,1] * Lambda_adj[6,3]) + (A_mat[4,1] * Lambda_adj[6,4]) + (A_mat[5,1] * Lambda_adj[6,5]) + (A_mat[6,1] * Lambda_adj[6,6]) + (A_mat[7,1] * Lambda_adj[6,7]) + (A_mat[8,1] * Lambda_adj[6,8]);
Lambda_adj[5,2] := (2.0 * Q_mpc[2] * (X_pred[5,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[6,1]) + (A_mat[2,2] * Lambda_adj[6,2]) + (A_mat[3,2] * Lambda_adj[6,3]) + (A_mat[4,2] * Lambda_adj[6,4]) + (A_mat[5,2] * Lambda_adj[6,5]) + (A_mat[6,2] * Lambda_adj[6,6]) + (A_mat[7,2] * Lambda_adj[6,7]) + (A_mat[8,2] * Lambda_adj[6,8]);
Lambda_adj[5,3] := (2.0 * Q_mpc[3] * (X_pred[5,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[6,1]) + (A_mat[2,3] * Lambda_adj[6,2]) + (A_mat[3,3] * Lambda_adj[6,3]) + (A_mat[4,3] * Lambda_adj[6,4]) + (A_mat[5,3] * Lambda_adj[6,5]) + (A_mat[6,3] * Lambda_adj[6,6]) + (A_mat[7,3] * Lambda_adj[6,7]) + (A_mat[8,3] * Lambda_adj[6,8]);
Lambda_adj[5,4] := (2.0 * Q_mpc[4] * (X_pred[5,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[6,1]) + (A_mat[2,4] * Lambda_adj[6,2]) + (A_mat[3,4] * Lambda_adj[6,3]) + (A_mat[4,4] * Lambda_adj[6,4]) + (A_mat[5,4] * Lambda_adj[6,5]) + (A_mat[6,4] * Lambda_adj[6,6]) + (A_mat[7,4] * Lambda_adj[6,7]) + (A_mat[8,4] * Lambda_adj[6,8]);
Lambda_adj[5,5] := (2.0 * Q_mpc[5] * (X_pred[5,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[6,1]) + (A_mat[2,5] * Lambda_adj[6,2]) + (A_mat[3,5] * Lambda_adj[6,3]) + (A_mat[4,5] * Lambda_adj[6,4]) + (A_mat[5,5] * Lambda_adj[6,5]) + (A_mat[6,5] * Lambda_adj[6,6]) + (A_mat[7,5] * Lambda_adj[6,7]) + (A_mat[8,5] * Lambda_adj[6,8]);
Lambda_adj[5,6] := (2.0 * Q_mpc[6] * (X_pred[5,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[6,1]) + (A_mat[2,6] * Lambda_adj[6,2]) + (A_mat[3,6] * Lambda_adj[6,3]) + (A_mat[4,6] * Lambda_adj[6,4]) + (A_mat[5,6] * Lambda_adj[6,5]) + (A_mat[6,6] * Lambda_adj[6,6]) + (A_mat[7,6] * Lambda_adj[6,7]) + (A_mat[8,6] * Lambda_adj[6,8]);
Lambda_adj[5,7] := (2.0 * Q_mpc[7] * (X_pred[5,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[6,1]) + (A_mat[2,7] * Lambda_adj[6,2]) + (A_mat[3,7] * Lambda_adj[6,3]) + (A_mat[4,7] * Lambda_adj[6,4]) + (A_mat[5,7] * Lambda_adj[6,5]) + (A_mat[6,7] * Lambda_adj[6,6]) + (A_mat[7,7] * Lambda_adj[6,7]) + (A_mat[8,7] * Lambda_adj[6,8]);
Lambda_adj[5,8] := (2.0 * Q_mpc[8] * (X_pred[5,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[6,1]) + (A_mat[2,8] * Lambda_adj[6,2]) + (A_mat[3,8] * Lambda_adj[6,3]) + (A_mat[4,8] * Lambda_adj[6,4]) + (A_mat[5,8] * Lambda_adj[6,5]) + (A_mat[6,8] * Lambda_adj[6,6]) + (A_mat[7,8] * Lambda_adj[6,7]) + (A_mat[8,8] * Lambda_adj[6,8]);
Grad_U[5,1] := (2.0 * R_mpc[1] * U_seq[5,1]) + (2.0 * Rd_mpc[1] * (U_seq[5,1] - U_seq[4,1])) + (B_mat[1,1] * Lambda_adj[6,1]) + (B_mat[2,1] * Lambda_adj[6,2]) + (B_mat[3,1] * Lambda_adj[6,3]) + (B_mat[4,1] * Lambda_adj[6,4]) + (B_mat[5,1] * Lambda_adj[6,5]) + (B_mat[6,1] * Lambda_adj[6,6]) + (B_mat[7,1] * Lambda_adj[6,7]) + (B_mat[8,1] * Lambda_adj[6,8]);
U_seq[5,1] := U_seq[5,1] - (rPgdStepSize * Grad_U[5,1]);
IF U_seq[5,1] > U_max_box[1] THEN U_seq[5,1] := U_max_box[1]; END_IF;
IF U_seq[5,1] < U_min_box[1] THEN U_seq[5,1] := U_min_box[1]; END_IF;
IF (U_seq[5,1] - U_seq[4,1]) > dU_slew_max[1] THEN
    U_seq[5,1] := U_seq[4,1] + dU_slew_max[1];
ELSIF (U_seq[5,1] - U_seq[4,1]) < -dU_slew_max[1] THEN
    U_seq[5,1] := U_seq[4,1] - dU_slew_max[1];
END_IF;
Grad_U[5,2] := (2.0 * R_mpc[2] * U_seq[5,2]) + (2.0 * Rd_mpc[2] * (U_seq[5,2] - U_seq[4,2])) + (B_mat[1,2] * Lambda_adj[6,1]) + (B_mat[2,2] * Lambda_adj[6,2]) + (B_mat[3,2] * Lambda_adj[6,3]) + (B_mat[4,2] * Lambda_adj[6,4]) + (B_mat[5,2] * Lambda_adj[6,5]) + (B_mat[6,2] * Lambda_adj[6,6]) + (B_mat[7,2] * Lambda_adj[6,7]) + (B_mat[8,2] * Lambda_adj[6,8]);
U_seq[5,2] := U_seq[5,2] - (rPgdStepSize * Grad_U[5,2]);
IF U_seq[5,2] > U_max_box[2] THEN U_seq[5,2] := U_max_box[2]; END_IF;
IF U_seq[5,2] < U_min_box[2] THEN U_seq[5,2] := U_min_box[2]; END_IF;
IF (U_seq[5,2] - U_seq[4,2]) > dU_slew_max[2] THEN
    U_seq[5,2] := U_seq[4,2] + dU_slew_max[2];
ELSIF (U_seq[5,2] - U_seq[4,2]) < -dU_slew_max[2] THEN
    U_seq[5,2] := U_seq[4,2] - dU_slew_max[2];
END_IF;
Grad_U[5,3] := (2.0 * R_mpc[3] * U_seq[5,3]) + (2.0 * Rd_mpc[3] * (U_seq[5,3] - U_seq[4,3])) + (B_mat[1,3] * Lambda_adj[6,1]) + (B_mat[2,3] * Lambda_adj[6,2]) + (B_mat[3,3] * Lambda_adj[6,3]) + (B_mat[4,3] * Lambda_adj[6,4]) + (B_mat[5,3] * Lambda_adj[6,5]) + (B_mat[6,3] * Lambda_adj[6,6]) + (B_mat[7,3] * Lambda_adj[6,7]) + (B_mat[8,3] * Lambda_adj[6,8]);
U_seq[5,3] := U_seq[5,3] - (rPgdStepSize * Grad_U[5,3]);
IF U_seq[5,3] > U_max_box[3] THEN U_seq[5,3] := U_max_box[3]; END_IF;
IF U_seq[5,3] < U_min_box[3] THEN U_seq[5,3] := U_min_box[3]; END_IF;
IF (U_seq[5,3] - U_seq[4,3]) > dU_slew_max[3] THEN
    U_seq[5,3] := U_seq[4,3] + dU_slew_max[3];
ELSIF (U_seq[5,3] - U_seq[4,3]) < -dU_slew_max[3] THEN
    U_seq[5,3] := U_seq[4,3] - dU_slew_max[3];
END_IF;
Grad_U[5,4] := (2.0 * R_mpc[4] * U_seq[5,4]) + (2.0 * Rd_mpc[4] * (U_seq[5,4] - U_seq[4,4])) + (B_mat[1,4] * Lambda_adj[6,1]) + (B_mat[2,4] * Lambda_adj[6,2]) + (B_mat[3,4] * Lambda_adj[6,3]) + (B_mat[4,4] * Lambda_adj[6,4]) + (B_mat[5,4] * Lambda_adj[6,5]) + (B_mat[6,4] * Lambda_adj[6,6]) + (B_mat[7,4] * Lambda_adj[6,7]) + (B_mat[8,4] * Lambda_adj[6,8]);
U_seq[5,4] := U_seq[5,4] - (rPgdStepSize * Grad_U[5,4]);
IF U_seq[5,4] > U_max_box[4] THEN U_seq[5,4] := U_max_box[4]; END_IF;
IF U_seq[5,4] < U_min_box[4] THEN U_seq[5,4] := U_min_box[4]; END_IF;
IF (U_seq[5,4] - U_seq[4,4]) > dU_slew_max[4] THEN
    U_seq[5,4] := U_seq[4,4] + dU_slew_max[4];
ELSIF (U_seq[5,4] - U_seq[4,4]) < -dU_slew_max[4] THEN
    U_seq[5,4] := U_seq[4,4] - dU_slew_max[4];
END_IF;
Grad_U[5,5] := (2.0 * R_mpc[5] * U_seq[5,5]) + (2.0 * Rd_mpc[5] * (U_seq[5,5] - U_seq[4,5])) + (B_mat[1,5] * Lambda_adj[6,1]) + (B_mat[2,5] * Lambda_adj[6,2]) + (B_mat[3,5] * Lambda_adj[6,3]) + (B_mat[4,5] * Lambda_adj[6,4]) + (B_mat[5,5] * Lambda_adj[6,5]) + (B_mat[6,5] * Lambda_adj[6,6]) + (B_mat[7,5] * Lambda_adj[6,7]) + (B_mat[8,5] * Lambda_adj[6,8]);
U_seq[5,5] := U_seq[5,5] - (rPgdStepSize * Grad_U[5,5]);
IF U_seq[5,5] > U_max_box[5] THEN U_seq[5,5] := U_max_box[5]; END_IF;
IF U_seq[5,5] < U_min_box[5] THEN U_seq[5,5] := U_min_box[5]; END_IF;
IF (U_seq[5,5] - U_seq[4,5]) > dU_slew_max[5] THEN
    U_seq[5,5] := U_seq[4,5] + dU_slew_max[5];
ELSIF (U_seq[5,5] - U_seq[4,5]) < -dU_slew_max[5] THEN
    U_seq[5,5] := U_seq[4,5] - dU_slew_max[5];
END_IF;
Grad_U[5,6] := (2.0 * R_mpc[6] * U_seq[5,6]) + (2.0 * Rd_mpc[6] * (U_seq[5,6] - U_seq[4,6])) + (B_mat[1,6] * Lambda_adj[6,1]) + (B_mat[2,6] * Lambda_adj[6,2]) + (B_mat[3,6] * Lambda_adj[6,3]) + (B_mat[4,6] * Lambda_adj[6,4]) + (B_mat[5,6] * Lambda_adj[6,5]) + (B_mat[6,6] * Lambda_adj[6,6]) + (B_mat[7,6] * Lambda_adj[6,7]) + (B_mat[8,6] * Lambda_adj[6,8]);
U_seq[5,6] := U_seq[5,6] - (rPgdStepSize * Grad_U[5,6]);
IF U_seq[5,6] > U_max_box[6] THEN U_seq[5,6] := U_max_box[6]; END_IF;
IF U_seq[5,6] < U_min_box[6] THEN U_seq[5,6] := U_min_box[6]; END_IF;
IF (U_seq[5,6] - U_seq[4,6]) > dU_slew_max[6] THEN
    U_seq[5,6] := U_seq[4,6] + dU_slew_max[6];
ELSIF (U_seq[5,6] - U_seq[4,6]) < -dU_slew_max[6] THEN
    U_seq[5,6] := U_seq[4,6] - dU_slew_max[6];
END_IF;

(* Iteration 2, Adjoint & Gradient Step k = 4 *)
Lambda_adj[4,1] := (2.0 * Q_mpc[1] * (X_pred[4,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[5,1]) + (A_mat[2,1] * Lambda_adj[5,2]) + (A_mat[3,1] * Lambda_adj[5,3]) + (A_mat[4,1] * Lambda_adj[5,4]) + (A_mat[5,1] * Lambda_adj[5,5]) + (A_mat[6,1] * Lambda_adj[5,6]) + (A_mat[7,1] * Lambda_adj[5,7]) + (A_mat[8,1] * Lambda_adj[5,8]);
Lambda_adj[4,2] := (2.0 * Q_mpc[2] * (X_pred[4,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[5,1]) + (A_mat[2,2] * Lambda_adj[5,2]) + (A_mat[3,2] * Lambda_adj[5,3]) + (A_mat[4,2] * Lambda_adj[5,4]) + (A_mat[5,2] * Lambda_adj[5,5]) + (A_mat[6,2] * Lambda_adj[5,6]) + (A_mat[7,2] * Lambda_adj[5,7]) + (A_mat[8,2] * Lambda_adj[5,8]);
Lambda_adj[4,3] := (2.0 * Q_mpc[3] * (X_pred[4,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[5,1]) + (A_mat[2,3] * Lambda_adj[5,2]) + (A_mat[3,3] * Lambda_adj[5,3]) + (A_mat[4,3] * Lambda_adj[5,4]) + (A_mat[5,3] * Lambda_adj[5,5]) + (A_mat[6,3] * Lambda_adj[5,6]) + (A_mat[7,3] * Lambda_adj[5,7]) + (A_mat[8,3] * Lambda_adj[5,8]);
Lambda_adj[4,4] := (2.0 * Q_mpc[4] * (X_pred[4,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[5,1]) + (A_mat[2,4] * Lambda_adj[5,2]) + (A_mat[3,4] * Lambda_adj[5,3]) + (A_mat[4,4] * Lambda_adj[5,4]) + (A_mat[5,4] * Lambda_adj[5,5]) + (A_mat[6,4] * Lambda_adj[5,6]) + (A_mat[7,4] * Lambda_adj[5,7]) + (A_mat[8,4] * Lambda_adj[5,8]);
Lambda_adj[4,5] := (2.0 * Q_mpc[5] * (X_pred[4,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[5,1]) + (A_mat[2,5] * Lambda_adj[5,2]) + (A_mat[3,5] * Lambda_adj[5,3]) + (A_mat[4,5] * Lambda_adj[5,4]) + (A_mat[5,5] * Lambda_adj[5,5]) + (A_mat[6,5] * Lambda_adj[5,6]) + (A_mat[7,5] * Lambda_adj[5,7]) + (A_mat[8,5] * Lambda_adj[5,8]);
Lambda_adj[4,6] := (2.0 * Q_mpc[6] * (X_pred[4,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[5,1]) + (A_mat[2,6] * Lambda_adj[5,2]) + (A_mat[3,6] * Lambda_adj[5,3]) + (A_mat[4,6] * Lambda_adj[5,4]) + (A_mat[5,6] * Lambda_adj[5,5]) + (A_mat[6,6] * Lambda_adj[5,6]) + (A_mat[7,6] * Lambda_adj[5,7]) + (A_mat[8,6] * Lambda_adj[5,8]);
Lambda_adj[4,7] := (2.0 * Q_mpc[7] * (X_pred[4,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[5,1]) + (A_mat[2,7] * Lambda_adj[5,2]) + (A_mat[3,7] * Lambda_adj[5,3]) + (A_mat[4,7] * Lambda_adj[5,4]) + (A_mat[5,7] * Lambda_adj[5,5]) + (A_mat[6,7] * Lambda_adj[5,6]) + (A_mat[7,7] * Lambda_adj[5,7]) + (A_mat[8,7] * Lambda_adj[5,8]);
Lambda_adj[4,8] := (2.0 * Q_mpc[8] * (X_pred[4,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[5,1]) + (A_mat[2,8] * Lambda_adj[5,2]) + (A_mat[3,8] * Lambda_adj[5,3]) + (A_mat[4,8] * Lambda_adj[5,4]) + (A_mat[5,8] * Lambda_adj[5,5]) + (A_mat[6,8] * Lambda_adj[5,6]) + (A_mat[7,8] * Lambda_adj[5,7]) + (A_mat[8,8] * Lambda_adj[5,8]);
Grad_U[4,1] := (2.0 * R_mpc[1] * U_seq[4,1]) + (2.0 * Rd_mpc[1] * (U_seq[4,1] - U_seq[3,1])) + (B_mat[1,1] * Lambda_adj[5,1]) + (B_mat[2,1] * Lambda_adj[5,2]) + (B_mat[3,1] * Lambda_adj[5,3]) + (B_mat[4,1] * Lambda_adj[5,4]) + (B_mat[5,1] * Lambda_adj[5,5]) + (B_mat[6,1] * Lambda_adj[5,6]) + (B_mat[7,1] * Lambda_adj[5,7]) + (B_mat[8,1] * Lambda_adj[5,8]);
U_seq[4,1] := U_seq[4,1] - (rPgdStepSize * Grad_U[4,1]);
IF U_seq[4,1] > U_max_box[1] THEN U_seq[4,1] := U_max_box[1]; END_IF;
IF U_seq[4,1] < U_min_box[1] THEN U_seq[4,1] := U_min_box[1]; END_IF;
IF (U_seq[4,1] - U_seq[3,1]) > dU_slew_max[1] THEN
    U_seq[4,1] := U_seq[3,1] + dU_slew_max[1];
ELSIF (U_seq[4,1] - U_seq[3,1]) < -dU_slew_max[1] THEN
    U_seq[4,1] := U_seq[3,1] - dU_slew_max[1];
END_IF;
Grad_U[4,2] := (2.0 * R_mpc[2] * U_seq[4,2]) + (2.0 * Rd_mpc[2] * (U_seq[4,2] - U_seq[3,2])) + (B_mat[1,2] * Lambda_adj[5,1]) + (B_mat[2,2] * Lambda_adj[5,2]) + (B_mat[3,2] * Lambda_adj[5,3]) + (B_mat[4,2] * Lambda_adj[5,4]) + (B_mat[5,2] * Lambda_adj[5,5]) + (B_mat[6,2] * Lambda_adj[5,6]) + (B_mat[7,2] * Lambda_adj[5,7]) + (B_mat[8,2] * Lambda_adj[5,8]);
U_seq[4,2] := U_seq[4,2] - (rPgdStepSize * Grad_U[4,2]);
IF U_seq[4,2] > U_max_box[2] THEN U_seq[4,2] := U_max_box[2]; END_IF;
IF U_seq[4,2] < U_min_box[2] THEN U_seq[4,2] := U_min_box[2]; END_IF;
IF (U_seq[4,2] - U_seq[3,2]) > dU_slew_max[2] THEN
    U_seq[4,2] := U_seq[3,2] + dU_slew_max[2];
ELSIF (U_seq[4,2] - U_seq[3,2]) < -dU_slew_max[2] THEN
    U_seq[4,2] := U_seq[3,2] - dU_slew_max[2];
END_IF;
Grad_U[4,3] := (2.0 * R_mpc[3] * U_seq[4,3]) + (2.0 * Rd_mpc[3] * (U_seq[4,3] - U_seq[3,3])) + (B_mat[1,3] * Lambda_adj[5,1]) + (B_mat[2,3] * Lambda_adj[5,2]) + (B_mat[3,3] * Lambda_adj[5,3]) + (B_mat[4,3] * Lambda_adj[5,4]) + (B_mat[5,3] * Lambda_adj[5,5]) + (B_mat[6,3] * Lambda_adj[5,6]) + (B_mat[7,3] * Lambda_adj[5,7]) + (B_mat[8,3] * Lambda_adj[5,8]);
U_seq[4,3] := U_seq[4,3] - (rPgdStepSize * Grad_U[4,3]);
IF U_seq[4,3] > U_max_box[3] THEN U_seq[4,3] := U_max_box[3]; END_IF;
IF U_seq[4,3] < U_min_box[3] THEN U_seq[4,3] := U_min_box[3]; END_IF;
IF (U_seq[4,3] - U_seq[3,3]) > dU_slew_max[3] THEN
    U_seq[4,3] := U_seq[3,3] + dU_slew_max[3];
ELSIF (U_seq[4,3] - U_seq[3,3]) < -dU_slew_max[3] THEN
    U_seq[4,3] := U_seq[3,3] - dU_slew_max[3];
END_IF;
Grad_U[4,4] := (2.0 * R_mpc[4] * U_seq[4,4]) + (2.0 * Rd_mpc[4] * (U_seq[4,4] - U_seq[3,4])) + (B_mat[1,4] * Lambda_adj[5,1]) + (B_mat[2,4] * Lambda_adj[5,2]) + (B_mat[3,4] * Lambda_adj[5,3]) + (B_mat[4,4] * Lambda_adj[5,4]) + (B_mat[5,4] * Lambda_adj[5,5]) + (B_mat[6,4] * Lambda_adj[5,6]) + (B_mat[7,4] * Lambda_adj[5,7]) + (B_mat[8,4] * Lambda_adj[5,8]);
U_seq[4,4] := U_seq[4,4] - (rPgdStepSize * Grad_U[4,4]);
IF U_seq[4,4] > U_max_box[4] THEN U_seq[4,4] := U_max_box[4]; END_IF;
IF U_seq[4,4] < U_min_box[4] THEN U_seq[4,4] := U_min_box[4]; END_IF;
IF (U_seq[4,4] - U_seq[3,4]) > dU_slew_max[4] THEN
    U_seq[4,4] := U_seq[3,4] + dU_slew_max[4];
ELSIF (U_seq[4,4] - U_seq[3,4]) < -dU_slew_max[4] THEN
    U_seq[4,4] := U_seq[3,4] - dU_slew_max[4];
END_IF;
Grad_U[4,5] := (2.0 * R_mpc[5] * U_seq[4,5]) + (2.0 * Rd_mpc[5] * (U_seq[4,5] - U_seq[3,5])) + (B_mat[1,5] * Lambda_adj[5,1]) + (B_mat[2,5] * Lambda_adj[5,2]) + (B_mat[3,5] * Lambda_adj[5,3]) + (B_mat[4,5] * Lambda_adj[5,4]) + (B_mat[5,5] * Lambda_adj[5,5]) + (B_mat[6,5] * Lambda_adj[5,6]) + (B_mat[7,5] * Lambda_adj[5,7]) + (B_mat[8,5] * Lambda_adj[5,8]);
U_seq[4,5] := U_seq[4,5] - (rPgdStepSize * Grad_U[4,5]);
IF U_seq[4,5] > U_max_box[5] THEN U_seq[4,5] := U_max_box[5]; END_IF;
IF U_seq[4,5] < U_min_box[5] THEN U_seq[4,5] := U_min_box[5]; END_IF;
IF (U_seq[4,5] - U_seq[3,5]) > dU_slew_max[5] THEN
    U_seq[4,5] := U_seq[3,5] + dU_slew_max[5];
ELSIF (U_seq[4,5] - U_seq[3,5]) < -dU_slew_max[5] THEN
    U_seq[4,5] := U_seq[3,5] - dU_slew_max[5];
END_IF;
Grad_U[4,6] := (2.0 * R_mpc[6] * U_seq[4,6]) + (2.0 * Rd_mpc[6] * (U_seq[4,6] - U_seq[3,6])) + (B_mat[1,6] * Lambda_adj[5,1]) + (B_mat[2,6] * Lambda_adj[5,2]) + (B_mat[3,6] * Lambda_adj[5,3]) + (B_mat[4,6] * Lambda_adj[5,4]) + (B_mat[5,6] * Lambda_adj[5,5]) + (B_mat[6,6] * Lambda_adj[5,6]) + (B_mat[7,6] * Lambda_adj[5,7]) + (B_mat[8,6] * Lambda_adj[5,8]);
U_seq[4,6] := U_seq[4,6] - (rPgdStepSize * Grad_U[4,6]);
IF U_seq[4,6] > U_max_box[6] THEN U_seq[4,6] := U_max_box[6]; END_IF;
IF U_seq[4,6] < U_min_box[6] THEN U_seq[4,6] := U_min_box[6]; END_IF;
IF (U_seq[4,6] - U_seq[3,6]) > dU_slew_max[6] THEN
    U_seq[4,6] := U_seq[3,6] + dU_slew_max[6];
ELSIF (U_seq[4,6] - U_seq[3,6]) < -dU_slew_max[6] THEN
    U_seq[4,6] := U_seq[3,6] - dU_slew_max[6];
END_IF;

(* Iteration 2, Adjoint & Gradient Step k = 3 *)
Lambda_adj[3,1] := (2.0 * Q_mpc[1] * (X_pred[3,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[4,1]) + (A_mat[2,1] * Lambda_adj[4,2]) + (A_mat[3,1] * Lambda_adj[4,3]) + (A_mat[4,1] * Lambda_adj[4,4]) + (A_mat[5,1] * Lambda_adj[4,5]) + (A_mat[6,1] * Lambda_adj[4,6]) + (A_mat[7,1] * Lambda_adj[4,7]) + (A_mat[8,1] * Lambda_adj[4,8]);
Lambda_adj[3,2] := (2.0 * Q_mpc[2] * (X_pred[3,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[4,1]) + (A_mat[2,2] * Lambda_adj[4,2]) + (A_mat[3,2] * Lambda_adj[4,3]) + (A_mat[4,2] * Lambda_adj[4,4]) + (A_mat[5,2] * Lambda_adj[4,5]) + (A_mat[6,2] * Lambda_adj[4,6]) + (A_mat[7,2] * Lambda_adj[4,7]) + (A_mat[8,2] * Lambda_adj[4,8]);
Lambda_adj[3,3] := (2.0 * Q_mpc[3] * (X_pred[3,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[4,1]) + (A_mat[2,3] * Lambda_adj[4,2]) + (A_mat[3,3] * Lambda_adj[4,3]) + (A_mat[4,3] * Lambda_adj[4,4]) + (A_mat[5,3] * Lambda_adj[4,5]) + (A_mat[6,3] * Lambda_adj[4,6]) + (A_mat[7,3] * Lambda_adj[4,7]) + (A_mat[8,3] * Lambda_adj[4,8]);
Lambda_adj[3,4] := (2.0 * Q_mpc[4] * (X_pred[3,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[4,1]) + (A_mat[2,4] * Lambda_adj[4,2]) + (A_mat[3,4] * Lambda_adj[4,3]) + (A_mat[4,4] * Lambda_adj[4,4]) + (A_mat[5,4] * Lambda_adj[4,5]) + (A_mat[6,4] * Lambda_adj[4,6]) + (A_mat[7,4] * Lambda_adj[4,7]) + (A_mat[8,4] * Lambda_adj[4,8]);
Lambda_adj[3,5] := (2.0 * Q_mpc[5] * (X_pred[3,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[4,1]) + (A_mat[2,5] * Lambda_adj[4,2]) + (A_mat[3,5] * Lambda_adj[4,3]) + (A_mat[4,5] * Lambda_adj[4,4]) + (A_mat[5,5] * Lambda_adj[4,5]) + (A_mat[6,5] * Lambda_adj[4,6]) + (A_mat[7,5] * Lambda_adj[4,7]) + (A_mat[8,5] * Lambda_adj[4,8]);
Lambda_adj[3,6] := (2.0 * Q_mpc[6] * (X_pred[3,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[4,1]) + (A_mat[2,6] * Lambda_adj[4,2]) + (A_mat[3,6] * Lambda_adj[4,3]) + (A_mat[4,6] * Lambda_adj[4,4]) + (A_mat[5,6] * Lambda_adj[4,5]) + (A_mat[6,6] * Lambda_adj[4,6]) + (A_mat[7,6] * Lambda_adj[4,7]) + (A_mat[8,6] * Lambda_adj[4,8]);
Lambda_adj[3,7] := (2.0 * Q_mpc[7] * (X_pred[3,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[4,1]) + (A_mat[2,7] * Lambda_adj[4,2]) + (A_mat[3,7] * Lambda_adj[4,3]) + (A_mat[4,7] * Lambda_adj[4,4]) + (A_mat[5,7] * Lambda_adj[4,5]) + (A_mat[6,7] * Lambda_adj[4,6]) + (A_mat[7,7] * Lambda_adj[4,7]) + (A_mat[8,7] * Lambda_adj[4,8]);
Lambda_adj[3,8] := (2.0 * Q_mpc[8] * (X_pred[3,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[4,1]) + (A_mat[2,8] * Lambda_adj[4,2]) + (A_mat[3,8] * Lambda_adj[4,3]) + (A_mat[4,8] * Lambda_adj[4,4]) + (A_mat[5,8] * Lambda_adj[4,5]) + (A_mat[6,8] * Lambda_adj[4,6]) + (A_mat[7,8] * Lambda_adj[4,7]) + (A_mat[8,8] * Lambda_adj[4,8]);
Grad_U[3,1] := (2.0 * R_mpc[1] * U_seq[3,1]) + (2.0 * Rd_mpc[1] * (U_seq[3,1] - U_seq[2,1])) + (B_mat[1,1] * Lambda_adj[4,1]) + (B_mat[2,1] * Lambda_adj[4,2]) + (B_mat[3,1] * Lambda_adj[4,3]) + (B_mat[4,1] * Lambda_adj[4,4]) + (B_mat[5,1] * Lambda_adj[4,5]) + (B_mat[6,1] * Lambda_adj[4,6]) + (B_mat[7,1] * Lambda_adj[4,7]) + (B_mat[8,1] * Lambda_adj[4,8]);
U_seq[3,1] := U_seq[3,1] - (rPgdStepSize * Grad_U[3,1]);
IF U_seq[3,1] > U_max_box[1] THEN U_seq[3,1] := U_max_box[1]; END_IF;
IF U_seq[3,1] < U_min_box[1] THEN U_seq[3,1] := U_min_box[1]; END_IF;
IF (U_seq[3,1] - U_seq[2,1]) > dU_slew_max[1] THEN
    U_seq[3,1] := U_seq[2,1] + dU_slew_max[1];
ELSIF (U_seq[3,1] - U_seq[2,1]) < -dU_slew_max[1] THEN
    U_seq[3,1] := U_seq[2,1] - dU_slew_max[1];
END_IF;
Grad_U[3,2] := (2.0 * R_mpc[2] * U_seq[3,2]) + (2.0 * Rd_mpc[2] * (U_seq[3,2] - U_seq[2,2])) + (B_mat[1,2] * Lambda_adj[4,1]) + (B_mat[2,2] * Lambda_adj[4,2]) + (B_mat[3,2] * Lambda_adj[4,3]) + (B_mat[4,2] * Lambda_adj[4,4]) + (B_mat[5,2] * Lambda_adj[4,5]) + (B_mat[6,2] * Lambda_adj[4,6]) + (B_mat[7,2] * Lambda_adj[4,7]) + (B_mat[8,2] * Lambda_adj[4,8]);
U_seq[3,2] := U_seq[3,2] - (rPgdStepSize * Grad_U[3,2]);
IF U_seq[3,2] > U_max_box[2] THEN U_seq[3,2] := U_max_box[2]; END_IF;
IF U_seq[3,2] < U_min_box[2] THEN U_seq[3,2] := U_min_box[2]; END_IF;
IF (U_seq[3,2] - U_seq[2,2]) > dU_slew_max[2] THEN
    U_seq[3,2] := U_seq[2,2] + dU_slew_max[2];
ELSIF (U_seq[3,2] - U_seq[2,2]) < -dU_slew_max[2] THEN
    U_seq[3,2] := U_seq[2,2] - dU_slew_max[2];
END_IF;
Grad_U[3,3] := (2.0 * R_mpc[3] * U_seq[3,3]) + (2.0 * Rd_mpc[3] * (U_seq[3,3] - U_seq[2,3])) + (B_mat[1,3] * Lambda_adj[4,1]) + (B_mat[2,3] * Lambda_adj[4,2]) + (B_mat[3,3] * Lambda_adj[4,3]) + (B_mat[4,3] * Lambda_adj[4,4]) + (B_mat[5,3] * Lambda_adj[4,5]) + (B_mat[6,3] * Lambda_adj[4,6]) + (B_mat[7,3] * Lambda_adj[4,7]) + (B_mat[8,3] * Lambda_adj[4,8]);
U_seq[3,3] := U_seq[3,3] - (rPgdStepSize * Grad_U[3,3]);
IF U_seq[3,3] > U_max_box[3] THEN U_seq[3,3] := U_max_box[3]; END_IF;
IF U_seq[3,3] < U_min_box[3] THEN U_seq[3,3] := U_min_box[3]; END_IF;
IF (U_seq[3,3] - U_seq[2,3]) > dU_slew_max[3] THEN
    U_seq[3,3] := U_seq[2,3] + dU_slew_max[3];
ELSIF (U_seq[3,3] - U_seq[2,3]) < -dU_slew_max[3] THEN
    U_seq[3,3] := U_seq[2,3] - dU_slew_max[3];
END_IF;
Grad_U[3,4] := (2.0 * R_mpc[4] * U_seq[3,4]) + (2.0 * Rd_mpc[4] * (U_seq[3,4] - U_seq[2,4])) + (B_mat[1,4] * Lambda_adj[4,1]) + (B_mat[2,4] * Lambda_adj[4,2]) + (B_mat[3,4] * Lambda_adj[4,3]) + (B_mat[4,4] * Lambda_adj[4,4]) + (B_mat[5,4] * Lambda_adj[4,5]) + (B_mat[6,4] * Lambda_adj[4,6]) + (B_mat[7,4] * Lambda_adj[4,7]) + (B_mat[8,4] * Lambda_adj[4,8]);
U_seq[3,4] := U_seq[3,4] - (rPgdStepSize * Grad_U[3,4]);
IF U_seq[3,4] > U_max_box[4] THEN U_seq[3,4] := U_max_box[4]; END_IF;
IF U_seq[3,4] < U_min_box[4] THEN U_seq[3,4] := U_min_box[4]; END_IF;
IF (U_seq[3,4] - U_seq[2,4]) > dU_slew_max[4] THEN
    U_seq[3,4] := U_seq[2,4] + dU_slew_max[4];
ELSIF (U_seq[3,4] - U_seq[2,4]) < -dU_slew_max[4] THEN
    U_seq[3,4] := U_seq[2,4] - dU_slew_max[4];
END_IF;
Grad_U[3,5] := (2.0 * R_mpc[5] * U_seq[3,5]) + (2.0 * Rd_mpc[5] * (U_seq[3,5] - U_seq[2,5])) + (B_mat[1,5] * Lambda_adj[4,1]) + (B_mat[2,5] * Lambda_adj[4,2]) + (B_mat[3,5] * Lambda_adj[4,3]) + (B_mat[4,5] * Lambda_adj[4,4]) + (B_mat[5,5] * Lambda_adj[4,5]) + (B_mat[6,5] * Lambda_adj[4,6]) + (B_mat[7,5] * Lambda_adj[4,7]) + (B_mat[8,5] * Lambda_adj[4,8]);
U_seq[3,5] := U_seq[3,5] - (rPgdStepSize * Grad_U[3,5]);
IF U_seq[3,5] > U_max_box[5] THEN U_seq[3,5] := U_max_box[5]; END_IF;
IF U_seq[3,5] < U_min_box[5] THEN U_seq[3,5] := U_min_box[5]; END_IF;
IF (U_seq[3,5] - U_seq[2,5]) > dU_slew_max[5] THEN
    U_seq[3,5] := U_seq[2,5] + dU_slew_max[5];
ELSIF (U_seq[3,5] - U_seq[2,5]) < -dU_slew_max[5] THEN
    U_seq[3,5] := U_seq[2,5] - dU_slew_max[5];
END_IF;
Grad_U[3,6] := (2.0 * R_mpc[6] * U_seq[3,6]) + (2.0 * Rd_mpc[6] * (U_seq[3,6] - U_seq[2,6])) + (B_mat[1,6] * Lambda_adj[4,1]) + (B_mat[2,6] * Lambda_adj[4,2]) + (B_mat[3,6] * Lambda_adj[4,3]) + (B_mat[4,6] * Lambda_adj[4,4]) + (B_mat[5,6] * Lambda_adj[4,5]) + (B_mat[6,6] * Lambda_adj[4,6]) + (B_mat[7,6] * Lambda_adj[4,7]) + (B_mat[8,6] * Lambda_adj[4,8]);
U_seq[3,6] := U_seq[3,6] - (rPgdStepSize * Grad_U[3,6]);
IF U_seq[3,6] > U_max_box[6] THEN U_seq[3,6] := U_max_box[6]; END_IF;
IF U_seq[3,6] < U_min_box[6] THEN U_seq[3,6] := U_min_box[6]; END_IF;
IF (U_seq[3,6] - U_seq[2,6]) > dU_slew_max[6] THEN
    U_seq[3,6] := U_seq[2,6] + dU_slew_max[6];
ELSIF (U_seq[3,6] - U_seq[2,6]) < -dU_slew_max[6] THEN
    U_seq[3,6] := U_seq[2,6] - dU_slew_max[6];
END_IF;

(* Iteration 2, Adjoint & Gradient Step k = 2 *)
Lambda_adj[2,1] := (2.0 * Q_mpc[1] * (X_pred[2,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[3,1]) + (A_mat[2,1] * Lambda_adj[3,2]) + (A_mat[3,1] * Lambda_adj[3,3]) + (A_mat[4,1] * Lambda_adj[3,4]) + (A_mat[5,1] * Lambda_adj[3,5]) + (A_mat[6,1] * Lambda_adj[3,6]) + (A_mat[7,1] * Lambda_adj[3,7]) + (A_mat[8,1] * Lambda_adj[3,8]);
Lambda_adj[2,2] := (2.0 * Q_mpc[2] * (X_pred[2,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[3,1]) + (A_mat[2,2] * Lambda_adj[3,2]) + (A_mat[3,2] * Lambda_adj[3,3]) + (A_mat[4,2] * Lambda_adj[3,4]) + (A_mat[5,2] * Lambda_adj[3,5]) + (A_mat[6,2] * Lambda_adj[3,6]) + (A_mat[7,2] * Lambda_adj[3,7]) + (A_mat[8,2] * Lambda_adj[3,8]);
Lambda_adj[2,3] := (2.0 * Q_mpc[3] * (X_pred[2,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[3,1]) + (A_mat[2,3] * Lambda_adj[3,2]) + (A_mat[3,3] * Lambda_adj[3,3]) + (A_mat[4,3] * Lambda_adj[3,4]) + (A_mat[5,3] * Lambda_adj[3,5]) + (A_mat[6,3] * Lambda_adj[3,6]) + (A_mat[7,3] * Lambda_adj[3,7]) + (A_mat[8,3] * Lambda_adj[3,8]);
Lambda_adj[2,4] := (2.0 * Q_mpc[4] * (X_pred[2,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[3,1]) + (A_mat[2,4] * Lambda_adj[3,2]) + (A_mat[3,4] * Lambda_adj[3,3]) + (A_mat[4,4] * Lambda_adj[3,4]) + (A_mat[5,4] * Lambda_adj[3,5]) + (A_mat[6,4] * Lambda_adj[3,6]) + (A_mat[7,4] * Lambda_adj[3,7]) + (A_mat[8,4] * Lambda_adj[3,8]);
Lambda_adj[2,5] := (2.0 * Q_mpc[5] * (X_pred[2,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[3,1]) + (A_mat[2,5] * Lambda_adj[3,2]) + (A_mat[3,5] * Lambda_adj[3,3]) + (A_mat[4,5] * Lambda_adj[3,4]) + (A_mat[5,5] * Lambda_adj[3,5]) + (A_mat[6,5] * Lambda_adj[3,6]) + (A_mat[7,5] * Lambda_adj[3,7]) + (A_mat[8,5] * Lambda_adj[3,8]);
Lambda_adj[2,6] := (2.0 * Q_mpc[6] * (X_pred[2,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[3,1]) + (A_mat[2,6] * Lambda_adj[3,2]) + (A_mat[3,6] * Lambda_adj[3,3]) + (A_mat[4,6] * Lambda_adj[3,4]) + (A_mat[5,6] * Lambda_adj[3,5]) + (A_mat[6,6] * Lambda_adj[3,6]) + (A_mat[7,6] * Lambda_adj[3,7]) + (A_mat[8,6] * Lambda_adj[3,8]);
Lambda_adj[2,7] := (2.0 * Q_mpc[7] * (X_pred[2,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[3,1]) + (A_mat[2,7] * Lambda_adj[3,2]) + (A_mat[3,7] * Lambda_adj[3,3]) + (A_mat[4,7] * Lambda_adj[3,4]) + (A_mat[5,7] * Lambda_adj[3,5]) + (A_mat[6,7] * Lambda_adj[3,6]) + (A_mat[7,7] * Lambda_adj[3,7]) + (A_mat[8,7] * Lambda_adj[3,8]);
Lambda_adj[2,8] := (2.0 * Q_mpc[8] * (X_pred[2,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[3,1]) + (A_mat[2,8] * Lambda_adj[3,2]) + (A_mat[3,8] * Lambda_adj[3,3]) + (A_mat[4,8] * Lambda_adj[3,4]) + (A_mat[5,8] * Lambda_adj[3,5]) + (A_mat[6,8] * Lambda_adj[3,6]) + (A_mat[7,8] * Lambda_adj[3,7]) + (A_mat[8,8] * Lambda_adj[3,8]);
Grad_U[2,1] := (2.0 * R_mpc[1] * U_seq[2,1]) + (2.0 * Rd_mpc[1] * (U_seq[2,1] - U_seq[1,1])) + (B_mat[1,1] * Lambda_adj[3,1]) + (B_mat[2,1] * Lambda_adj[3,2]) + (B_mat[3,1] * Lambda_adj[3,3]) + (B_mat[4,1] * Lambda_adj[3,4]) + (B_mat[5,1] * Lambda_adj[3,5]) + (B_mat[6,1] * Lambda_adj[3,6]) + (B_mat[7,1] * Lambda_adj[3,7]) + (B_mat[8,1] * Lambda_adj[3,8]);
U_seq[2,1] := U_seq[2,1] - (rPgdStepSize * Grad_U[2,1]);
IF U_seq[2,1] > U_max_box[1] THEN U_seq[2,1] := U_max_box[1]; END_IF;
IF U_seq[2,1] < U_min_box[1] THEN U_seq[2,1] := U_min_box[1]; END_IF;
IF (U_seq[2,1] - U_seq[1,1]) > dU_slew_max[1] THEN
    U_seq[2,1] := U_seq[1,1] + dU_slew_max[1];
ELSIF (U_seq[2,1] - U_seq[1,1]) < -dU_slew_max[1] THEN
    U_seq[2,1] := U_seq[1,1] - dU_slew_max[1];
END_IF;
Grad_U[2,2] := (2.0 * R_mpc[2] * U_seq[2,2]) + (2.0 * Rd_mpc[2] * (U_seq[2,2] - U_seq[1,2])) + (B_mat[1,2] * Lambda_adj[3,1]) + (B_mat[2,2] * Lambda_adj[3,2]) + (B_mat[3,2] * Lambda_adj[3,3]) + (B_mat[4,2] * Lambda_adj[3,4]) + (B_mat[5,2] * Lambda_adj[3,5]) + (B_mat[6,2] * Lambda_adj[3,6]) + (B_mat[7,2] * Lambda_adj[3,7]) + (B_mat[8,2] * Lambda_adj[3,8]);
U_seq[2,2] := U_seq[2,2] - (rPgdStepSize * Grad_U[2,2]);
IF U_seq[2,2] > U_max_box[2] THEN U_seq[2,2] := U_max_box[2]; END_IF;
IF U_seq[2,2] < U_min_box[2] THEN U_seq[2,2] := U_min_box[2]; END_IF;
IF (U_seq[2,2] - U_seq[1,2]) > dU_slew_max[2] THEN
    U_seq[2,2] := U_seq[1,2] + dU_slew_max[2];
ELSIF (U_seq[2,2] - U_seq[1,2]) < -dU_slew_max[2] THEN
    U_seq[2,2] := U_seq[1,2] - dU_slew_max[2];
END_IF;
Grad_U[2,3] := (2.0 * R_mpc[3] * U_seq[2,3]) + (2.0 * Rd_mpc[3] * (U_seq[2,3] - U_seq[1,3])) + (B_mat[1,3] * Lambda_adj[3,1]) + (B_mat[2,3] * Lambda_adj[3,2]) + (B_mat[3,3] * Lambda_adj[3,3]) + (B_mat[4,3] * Lambda_adj[3,4]) + (B_mat[5,3] * Lambda_adj[3,5]) + (B_mat[6,3] * Lambda_adj[3,6]) + (B_mat[7,3] * Lambda_adj[3,7]) + (B_mat[8,3] * Lambda_adj[3,8]);
U_seq[2,3] := U_seq[2,3] - (rPgdStepSize * Grad_U[2,3]);
IF U_seq[2,3] > U_max_box[3] THEN U_seq[2,3] := U_max_box[3]; END_IF;
IF U_seq[2,3] < U_min_box[3] THEN U_seq[2,3] := U_min_box[3]; END_IF;
IF (U_seq[2,3] - U_seq[1,3]) > dU_slew_max[3] THEN
    U_seq[2,3] := U_seq[1,3] + dU_slew_max[3];
ELSIF (U_seq[2,3] - U_seq[1,3]) < -dU_slew_max[3] THEN
    U_seq[2,3] := U_seq[1,3] - dU_slew_max[3];
END_IF;
Grad_U[2,4] := (2.0 * R_mpc[4] * U_seq[2,4]) + (2.0 * Rd_mpc[4] * (U_seq[2,4] - U_seq[1,4])) + (B_mat[1,4] * Lambda_adj[3,1]) + (B_mat[2,4] * Lambda_adj[3,2]) + (B_mat[3,4] * Lambda_adj[3,3]) + (B_mat[4,4] * Lambda_adj[3,4]) + (B_mat[5,4] * Lambda_adj[3,5]) + (B_mat[6,4] * Lambda_adj[3,6]) + (B_mat[7,4] * Lambda_adj[3,7]) + (B_mat[8,4] * Lambda_adj[3,8]);
U_seq[2,4] := U_seq[2,4] - (rPgdStepSize * Grad_U[2,4]);
IF U_seq[2,4] > U_max_box[4] THEN U_seq[2,4] := U_max_box[4]; END_IF;
IF U_seq[2,4] < U_min_box[4] THEN U_seq[2,4] := U_min_box[4]; END_IF;
IF (U_seq[2,4] - U_seq[1,4]) > dU_slew_max[4] THEN
    U_seq[2,4] := U_seq[1,4] + dU_slew_max[4];
ELSIF (U_seq[2,4] - U_seq[1,4]) < -dU_slew_max[4] THEN
    U_seq[2,4] := U_seq[1,4] - dU_slew_max[4];
END_IF;
Grad_U[2,5] := (2.0 * R_mpc[5] * U_seq[2,5]) + (2.0 * Rd_mpc[5] * (U_seq[2,5] - U_seq[1,5])) + (B_mat[1,5] * Lambda_adj[3,1]) + (B_mat[2,5] * Lambda_adj[3,2]) + (B_mat[3,5] * Lambda_adj[3,3]) + (B_mat[4,5] * Lambda_adj[3,4]) + (B_mat[5,5] * Lambda_adj[3,5]) + (B_mat[6,5] * Lambda_adj[3,6]) + (B_mat[7,5] * Lambda_adj[3,7]) + (B_mat[8,5] * Lambda_adj[3,8]);
U_seq[2,5] := U_seq[2,5] - (rPgdStepSize * Grad_U[2,5]);
IF U_seq[2,5] > U_max_box[5] THEN U_seq[2,5] := U_max_box[5]; END_IF;
IF U_seq[2,5] < U_min_box[5] THEN U_seq[2,5] := U_min_box[5]; END_IF;
IF (U_seq[2,5] - U_seq[1,5]) > dU_slew_max[5] THEN
    U_seq[2,5] := U_seq[1,5] + dU_slew_max[5];
ELSIF (U_seq[2,5] - U_seq[1,5]) < -dU_slew_max[5] THEN
    U_seq[2,5] := U_seq[1,5] - dU_slew_max[5];
END_IF;
Grad_U[2,6] := (2.0 * R_mpc[6] * U_seq[2,6]) + (2.0 * Rd_mpc[6] * (U_seq[2,6] - U_seq[1,6])) + (B_mat[1,6] * Lambda_adj[3,1]) + (B_mat[2,6] * Lambda_adj[3,2]) + (B_mat[3,6] * Lambda_adj[3,3]) + (B_mat[4,6] * Lambda_adj[3,4]) + (B_mat[5,6] * Lambda_adj[3,5]) + (B_mat[6,6] * Lambda_adj[3,6]) + (B_mat[7,6] * Lambda_adj[3,7]) + (B_mat[8,6] * Lambda_adj[3,8]);
U_seq[2,6] := U_seq[2,6] - (rPgdStepSize * Grad_U[2,6]);
IF U_seq[2,6] > U_max_box[6] THEN U_seq[2,6] := U_max_box[6]; END_IF;
IF U_seq[2,6] < U_min_box[6] THEN U_seq[2,6] := U_min_box[6]; END_IF;
IF (U_seq[2,6] - U_seq[1,6]) > dU_slew_max[6] THEN
    U_seq[2,6] := U_seq[1,6] + dU_slew_max[6];
ELSIF (U_seq[2,6] - U_seq[1,6]) < -dU_slew_max[6] THEN
    U_seq[2,6] := U_seq[1,6] - dU_slew_max[6];
END_IF;

(* Iteration 2, Adjoint & Gradient Step k = 1 *)
Lambda_adj[1,1] := (2.0 * Q_mpc[1] * (X_pred[1,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[2,1]) + (A_mat[2,1] * Lambda_adj[2,2]) + (A_mat[3,1] * Lambda_adj[2,3]) + (A_mat[4,1] * Lambda_adj[2,4]) + (A_mat[5,1] * Lambda_adj[2,5]) + (A_mat[6,1] * Lambda_adj[2,6]) + (A_mat[7,1] * Lambda_adj[2,7]) + (A_mat[8,1] * Lambda_adj[2,8]);
Lambda_adj[1,2] := (2.0 * Q_mpc[2] * (X_pred[1,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[2,1]) + (A_mat[2,2] * Lambda_adj[2,2]) + (A_mat[3,2] * Lambda_adj[2,3]) + (A_mat[4,2] * Lambda_adj[2,4]) + (A_mat[5,2] * Lambda_adj[2,5]) + (A_mat[6,2] * Lambda_adj[2,6]) + (A_mat[7,2] * Lambda_adj[2,7]) + (A_mat[8,2] * Lambda_adj[2,8]);
Lambda_adj[1,3] := (2.0 * Q_mpc[3] * (X_pred[1,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[2,1]) + (A_mat[2,3] * Lambda_adj[2,2]) + (A_mat[3,3] * Lambda_adj[2,3]) + (A_mat[4,3] * Lambda_adj[2,4]) + (A_mat[5,3] * Lambda_adj[2,5]) + (A_mat[6,3] * Lambda_adj[2,6]) + (A_mat[7,3] * Lambda_adj[2,7]) + (A_mat[8,3] * Lambda_adj[2,8]);
Lambda_adj[1,4] := (2.0 * Q_mpc[4] * (X_pred[1,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[2,1]) + (A_mat[2,4] * Lambda_adj[2,2]) + (A_mat[3,4] * Lambda_adj[2,3]) + (A_mat[4,4] * Lambda_adj[2,4]) + (A_mat[5,4] * Lambda_adj[2,5]) + (A_mat[6,4] * Lambda_adj[2,6]) + (A_mat[7,4] * Lambda_adj[2,7]) + (A_mat[8,4] * Lambda_adj[2,8]);
Lambda_adj[1,5] := (2.0 * Q_mpc[5] * (X_pred[1,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[2,1]) + (A_mat[2,5] * Lambda_adj[2,2]) + (A_mat[3,5] * Lambda_adj[2,3]) + (A_mat[4,5] * Lambda_adj[2,4]) + (A_mat[5,5] * Lambda_adj[2,5]) + (A_mat[6,5] * Lambda_adj[2,6]) + (A_mat[7,5] * Lambda_adj[2,7]) + (A_mat[8,5] * Lambda_adj[2,8]);
Lambda_adj[1,6] := (2.0 * Q_mpc[6] * (X_pred[1,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[2,1]) + (A_mat[2,6] * Lambda_adj[2,2]) + (A_mat[3,6] * Lambda_adj[2,3]) + (A_mat[4,6] * Lambda_adj[2,4]) + (A_mat[5,6] * Lambda_adj[2,5]) + (A_mat[6,6] * Lambda_adj[2,6]) + (A_mat[7,6] * Lambda_adj[2,7]) + (A_mat[8,6] * Lambda_adj[2,8]);
Lambda_adj[1,7] := (2.0 * Q_mpc[7] * (X_pred[1,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[2,1]) + (A_mat[2,7] * Lambda_adj[2,2]) + (A_mat[3,7] * Lambda_adj[2,3]) + (A_mat[4,7] * Lambda_adj[2,4]) + (A_mat[5,7] * Lambda_adj[2,5]) + (A_mat[6,7] * Lambda_adj[2,6]) + (A_mat[7,7] * Lambda_adj[2,7]) + (A_mat[8,7] * Lambda_adj[2,8]);
Lambda_adj[1,8] := (2.0 * Q_mpc[8] * (X_pred[1,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[2,1]) + (A_mat[2,8] * Lambda_adj[2,2]) + (A_mat[3,8] * Lambda_adj[2,3]) + (A_mat[4,8] * Lambda_adj[2,4]) + (A_mat[5,8] * Lambda_adj[2,5]) + (A_mat[6,8] * Lambda_adj[2,6]) + (A_mat[7,8] * Lambda_adj[2,7]) + (A_mat[8,8] * Lambda_adj[2,8]);
Grad_U[1,1] := (2.0 * R_mpc[1] * U_seq[1,1]) + (2.0 * Rd_mpc[1] * (U_seq[1,1] - U_seq[0,1])) + (B_mat[1,1] * Lambda_adj[2,1]) + (B_mat[2,1] * Lambda_adj[2,2]) + (B_mat[3,1] * Lambda_adj[2,3]) + (B_mat[4,1] * Lambda_adj[2,4]) + (B_mat[5,1] * Lambda_adj[2,5]) + (B_mat[6,1] * Lambda_adj[2,6]) + (B_mat[7,1] * Lambda_adj[2,7]) + (B_mat[8,1] * Lambda_adj[2,8]);
U_seq[1,1] := U_seq[1,1] - (rPgdStepSize * Grad_U[1,1]);
IF U_seq[1,1] > U_max_box[1] THEN U_seq[1,1] := U_max_box[1]; END_IF;
IF U_seq[1,1] < U_min_box[1] THEN U_seq[1,1] := U_min_box[1]; END_IF;
IF (U_seq[1,1] - U_seq[0,1]) > dU_slew_max[1] THEN
    U_seq[1,1] := U_seq[0,1] + dU_slew_max[1];
ELSIF (U_seq[1,1] - U_seq[0,1]) < -dU_slew_max[1] THEN
    U_seq[1,1] := U_seq[0,1] - dU_slew_max[1];
END_IF;
Grad_U[1,2] := (2.0 * R_mpc[2] * U_seq[1,2]) + (2.0 * Rd_mpc[2] * (U_seq[1,2] - U_seq[0,2])) + (B_mat[1,2] * Lambda_adj[2,1]) + (B_mat[2,2] * Lambda_adj[2,2]) + (B_mat[3,2] * Lambda_adj[2,3]) + (B_mat[4,2] * Lambda_adj[2,4]) + (B_mat[5,2] * Lambda_adj[2,5]) + (B_mat[6,2] * Lambda_adj[2,6]) + (B_mat[7,2] * Lambda_adj[2,7]) + (B_mat[8,2] * Lambda_adj[2,8]);
U_seq[1,2] := U_seq[1,2] - (rPgdStepSize * Grad_U[1,2]);
IF U_seq[1,2] > U_max_box[2] THEN U_seq[1,2] := U_max_box[2]; END_IF;
IF U_seq[1,2] < U_min_box[2] THEN U_seq[1,2] := U_min_box[2]; END_IF;
IF (U_seq[1,2] - U_seq[0,2]) > dU_slew_max[2] THEN
    U_seq[1,2] := U_seq[0,2] + dU_slew_max[2];
ELSIF (U_seq[1,2] - U_seq[0,2]) < -dU_slew_max[2] THEN
    U_seq[1,2] := U_seq[0,2] - dU_slew_max[2];
END_IF;
Grad_U[1,3] := (2.0 * R_mpc[3] * U_seq[1,3]) + (2.0 * Rd_mpc[3] * (U_seq[1,3] - U_seq[0,3])) + (B_mat[1,3] * Lambda_adj[2,1]) + (B_mat[2,3] * Lambda_adj[2,2]) + (B_mat[3,3] * Lambda_adj[2,3]) + (B_mat[4,3] * Lambda_adj[2,4]) + (B_mat[5,3] * Lambda_adj[2,5]) + (B_mat[6,3] * Lambda_adj[2,6]) + (B_mat[7,3] * Lambda_adj[2,7]) + (B_mat[8,3] * Lambda_adj[2,8]);
U_seq[1,3] := U_seq[1,3] - (rPgdStepSize * Grad_U[1,3]);
IF U_seq[1,3] > U_max_box[3] THEN U_seq[1,3] := U_max_box[3]; END_IF;
IF U_seq[1,3] < U_min_box[3] THEN U_seq[1,3] := U_min_box[3]; END_IF;
IF (U_seq[1,3] - U_seq[0,3]) > dU_slew_max[3] THEN
    U_seq[1,3] := U_seq[0,3] + dU_slew_max[3];
ELSIF (U_seq[1,3] - U_seq[0,3]) < -dU_slew_max[3] THEN
    U_seq[1,3] := U_seq[0,3] - dU_slew_max[3];
END_IF;
Grad_U[1,4] := (2.0 * R_mpc[4] * U_seq[1,4]) + (2.0 * Rd_mpc[4] * (U_seq[1,4] - U_seq[0,4])) + (B_mat[1,4] * Lambda_adj[2,1]) + (B_mat[2,4] * Lambda_adj[2,2]) + (B_mat[3,4] * Lambda_adj[2,3]) + (B_mat[4,4] * Lambda_adj[2,4]) + (B_mat[5,4] * Lambda_adj[2,5]) + (B_mat[6,4] * Lambda_adj[2,6]) + (B_mat[7,4] * Lambda_adj[2,7]) + (B_mat[8,4] * Lambda_adj[2,8]);
U_seq[1,4] := U_seq[1,4] - (rPgdStepSize * Grad_U[1,4]);
IF U_seq[1,4] > U_max_box[4] THEN U_seq[1,4] := U_max_box[4]; END_IF;
IF U_seq[1,4] < U_min_box[4] THEN U_seq[1,4] := U_min_box[4]; END_IF;
IF (U_seq[1,4] - U_seq[0,4]) > dU_slew_max[4] THEN
    U_seq[1,4] := U_seq[0,4] + dU_slew_max[4];
ELSIF (U_seq[1,4] - U_seq[0,4]) < -dU_slew_max[4] THEN
    U_seq[1,4] := U_seq[0,4] - dU_slew_max[4];
END_IF;
Grad_U[1,5] := (2.0 * R_mpc[5] * U_seq[1,5]) + (2.0 * Rd_mpc[5] * (U_seq[1,5] - U_seq[0,5])) + (B_mat[1,5] * Lambda_adj[2,1]) + (B_mat[2,5] * Lambda_adj[2,2]) + (B_mat[3,5] * Lambda_adj[2,3]) + (B_mat[4,5] * Lambda_adj[2,4]) + (B_mat[5,5] * Lambda_adj[2,5]) + (B_mat[6,5] * Lambda_adj[2,6]) + (B_mat[7,5] * Lambda_adj[2,7]) + (B_mat[8,5] * Lambda_adj[2,8]);
U_seq[1,5] := U_seq[1,5] - (rPgdStepSize * Grad_U[1,5]);
IF U_seq[1,5] > U_max_box[5] THEN U_seq[1,5] := U_max_box[5]; END_IF;
IF U_seq[1,5] < U_min_box[5] THEN U_seq[1,5] := U_min_box[5]; END_IF;
IF (U_seq[1,5] - U_seq[0,5]) > dU_slew_max[5] THEN
    U_seq[1,5] := U_seq[0,5] + dU_slew_max[5];
ELSIF (U_seq[1,5] - U_seq[0,5]) < -dU_slew_max[5] THEN
    U_seq[1,5] := U_seq[0,5] - dU_slew_max[5];
END_IF;
Grad_U[1,6] := (2.0 * R_mpc[6] * U_seq[1,6]) + (2.0 * Rd_mpc[6] * (U_seq[1,6] - U_seq[0,6])) + (B_mat[1,6] * Lambda_adj[2,1]) + (B_mat[2,6] * Lambda_adj[2,2]) + (B_mat[3,6] * Lambda_adj[2,3]) + (B_mat[4,6] * Lambda_adj[2,4]) + (B_mat[5,6] * Lambda_adj[2,5]) + (B_mat[6,6] * Lambda_adj[2,6]) + (B_mat[7,6] * Lambda_adj[2,7]) + (B_mat[8,6] * Lambda_adj[2,8]);
U_seq[1,6] := U_seq[1,6] - (rPgdStepSize * Grad_U[1,6]);
IF U_seq[1,6] > U_max_box[6] THEN U_seq[1,6] := U_max_box[6]; END_IF;
IF U_seq[1,6] < U_min_box[6] THEN U_seq[1,6] := U_min_box[6]; END_IF;
IF (U_seq[1,6] - U_seq[0,6]) > dU_slew_max[6] THEN
    U_seq[1,6] := U_seq[0,6] + dU_slew_max[6];
ELSIF (U_seq[1,6] - U_seq[0,6]) < -dU_slew_max[6] THEN
    U_seq[1,6] := U_seq[0,6] - dU_slew_max[6];
END_IF;

(* Iteration 2, Adjoint & Gradient Step k = 0 *)
Lambda_adj[0,1] := (2.0 * Q_mpc[1] * (X_pred[0,1] - x_ref[1])) + (A_mat[1,1] * Lambda_adj[1,1]) + (A_mat[2,1] * Lambda_adj[1,2]) + (A_mat[3,1] * Lambda_adj[1,3]) + (A_mat[4,1] * Lambda_adj[1,4]) + (A_mat[5,1] * Lambda_adj[1,5]) + (A_mat[6,1] * Lambda_adj[1,6]) + (A_mat[7,1] * Lambda_adj[1,7]) + (A_mat[8,1] * Lambda_adj[1,8]);
Lambda_adj[0,2] := (2.0 * Q_mpc[2] * (X_pred[0,2] - x_ref[2])) + (A_mat[1,2] * Lambda_adj[1,1]) + (A_mat[2,2] * Lambda_adj[1,2]) + (A_mat[3,2] * Lambda_adj[1,3]) + (A_mat[4,2] * Lambda_adj[1,4]) + (A_mat[5,2] * Lambda_adj[1,5]) + (A_mat[6,2] * Lambda_adj[1,6]) + (A_mat[7,2] * Lambda_adj[1,7]) + (A_mat[8,2] * Lambda_adj[1,8]);
Lambda_adj[0,3] := (2.0 * Q_mpc[3] * (X_pred[0,3] - x_ref[3])) + (A_mat[1,3] * Lambda_adj[1,1]) + (A_mat[2,3] * Lambda_adj[1,2]) + (A_mat[3,3] * Lambda_adj[1,3]) + (A_mat[4,3] * Lambda_adj[1,4]) + (A_mat[5,3] * Lambda_adj[1,5]) + (A_mat[6,3] * Lambda_adj[1,6]) + (A_mat[7,3] * Lambda_adj[1,7]) + (A_mat[8,3] * Lambda_adj[1,8]);
Lambda_adj[0,4] := (2.0 * Q_mpc[4] * (X_pred[0,4] - x_ref[4])) + (A_mat[1,4] * Lambda_adj[1,1]) + (A_mat[2,4] * Lambda_adj[1,2]) + (A_mat[3,4] * Lambda_adj[1,3]) + (A_mat[4,4] * Lambda_adj[1,4]) + (A_mat[5,4] * Lambda_adj[1,5]) + (A_mat[6,4] * Lambda_adj[1,6]) + (A_mat[7,4] * Lambda_adj[1,7]) + (A_mat[8,4] * Lambda_adj[1,8]);
Lambda_adj[0,5] := (2.0 * Q_mpc[5] * (X_pred[0,5] - x_ref[5])) + (A_mat[1,5] * Lambda_adj[1,1]) + (A_mat[2,5] * Lambda_adj[1,2]) + (A_mat[3,5] * Lambda_adj[1,3]) + (A_mat[4,5] * Lambda_adj[1,4]) + (A_mat[5,5] * Lambda_adj[1,5]) + (A_mat[6,5] * Lambda_adj[1,6]) + (A_mat[7,5] * Lambda_adj[1,7]) + (A_mat[8,5] * Lambda_adj[1,8]);
Lambda_adj[0,6] := (2.0 * Q_mpc[6] * (X_pred[0,6] - x_ref[6])) + (A_mat[1,6] * Lambda_adj[1,1]) + (A_mat[2,6] * Lambda_adj[1,2]) + (A_mat[3,6] * Lambda_adj[1,3]) + (A_mat[4,6] * Lambda_adj[1,4]) + (A_mat[5,6] * Lambda_adj[1,5]) + (A_mat[6,6] * Lambda_adj[1,6]) + (A_mat[7,6] * Lambda_adj[1,7]) + (A_mat[8,6] * Lambda_adj[1,8]);
Lambda_adj[0,7] := (2.0 * Q_mpc[7] * (X_pred[0,7] - x_ref[7])) + (A_mat[1,7] * Lambda_adj[1,1]) + (A_mat[2,7] * Lambda_adj[1,2]) + (A_mat[3,7] * Lambda_adj[1,3]) + (A_mat[4,7] * Lambda_adj[1,4]) + (A_mat[5,7] * Lambda_adj[1,5]) + (A_mat[6,7] * Lambda_adj[1,6]) + (A_mat[7,7] * Lambda_adj[1,7]) + (A_mat[8,7] * Lambda_adj[1,8]);
Lambda_adj[0,8] := (2.0 * Q_mpc[8] * (X_pred[0,8] - x_ref[8])) + (A_mat[1,8] * Lambda_adj[1,1]) + (A_mat[2,8] * Lambda_adj[1,2]) + (A_mat[3,8] * Lambda_adj[1,3]) + (A_mat[4,8] * Lambda_adj[1,4]) + (A_mat[5,8] * Lambda_adj[1,5]) + (A_mat[6,8] * Lambda_adj[1,6]) + (A_mat[7,8] * Lambda_adj[1,7]) + (A_mat[8,8] * Lambda_adj[1,8]);
Grad_U[0,1] := (2.0 * R_mpc[1] * U_seq[0,1]) + (2.0 * Rd_mpc[1] * (U_seq[0,1] - u_prev[1])) + (B_mat[1,1] * Lambda_adj[1,1]) + (B_mat[2,1] * Lambda_adj[1,2]) + (B_mat[3,1] * Lambda_adj[1,3]) + (B_mat[4,1] * Lambda_adj[1,4]) + (B_mat[5,1] * Lambda_adj[1,5]) + (B_mat[6,1] * Lambda_adj[1,6]) + (B_mat[7,1] * Lambda_adj[1,7]) + (B_mat[8,1] * Lambda_adj[1,8]);
U_seq[0,1] := U_seq[0,1] - (rPgdStepSize * Grad_U[0,1]);
IF U_seq[0,1] > U_max_box[1] THEN U_seq[0,1] := U_max_box[1]; END_IF;
IF U_seq[0,1] < U_min_box[1] THEN U_seq[0,1] := U_min_box[1]; END_IF;
IF (U_seq[0,1] - u_prev[1]) > dU_slew_max[1] THEN
    U_seq[0,1] := u_prev[1] + dU_slew_max[1];
ELSIF (U_seq[0,1] - u_prev[1]) < -dU_slew_max[1] THEN
    U_seq[0,1] := u_prev[1] - dU_slew_max[1];
END_IF;
Grad_U[0,2] := (2.0 * R_mpc[2] * U_seq[0,2]) + (2.0 * Rd_mpc[2] * (U_seq[0,2] - u_prev[2])) + (B_mat[1,2] * Lambda_adj[1,1]) + (B_mat[2,2] * Lambda_adj[1,2]) + (B_mat[3,2] * Lambda_adj[1,3]) + (B_mat[4,2] * Lambda_adj[1,4]) + (B_mat[5,2] * Lambda_adj[1,5]) + (B_mat[6,2] * Lambda_adj[1,6]) + (B_mat[7,2] * Lambda_adj[1,7]) + (B_mat[8,2] * Lambda_adj[1,8]);
U_seq[0,2] := U_seq[0,2] - (rPgdStepSize * Grad_U[0,2]);
IF U_seq[0,2] > U_max_box[2] THEN U_seq[0,2] := U_max_box[2]; END_IF;
IF U_seq[0,2] < U_min_box[2] THEN U_seq[0,2] := U_min_box[2]; END_IF;
IF (U_seq[0,2] - u_prev[2]) > dU_slew_max[2] THEN
    U_seq[0,2] := u_prev[2] + dU_slew_max[2];
ELSIF (U_seq[0,2] - u_prev[2]) < -dU_slew_max[2] THEN
    U_seq[0,2] := u_prev[2] - dU_slew_max[2];
END_IF;
Grad_U[0,3] := (2.0 * R_mpc[3] * U_seq[0,3]) + (2.0 * Rd_mpc[3] * (U_seq[0,3] - u_prev[3])) + (B_mat[1,3] * Lambda_adj[1,1]) + (B_mat[2,3] * Lambda_adj[1,2]) + (B_mat[3,3] * Lambda_adj[1,3]) + (B_mat[4,3] * Lambda_adj[1,4]) + (B_mat[5,3] * Lambda_adj[1,5]) + (B_mat[6,3] * Lambda_adj[1,6]) + (B_mat[7,3] * Lambda_adj[1,7]) + (B_mat[8,3] * Lambda_adj[1,8]);
U_seq[0,3] := U_seq[0,3] - (rPgdStepSize * Grad_U[0,3]);
IF U_seq[0,3] > U_max_box[3] THEN U_seq[0,3] := U_max_box[3]; END_IF;
IF U_seq[0,3] < U_min_box[3] THEN U_seq[0,3] := U_min_box[3]; END_IF;
IF (U_seq[0,3] - u_prev[3]) > dU_slew_max[3] THEN
    U_seq[0,3] := u_prev[3] + dU_slew_max[3];
ELSIF (U_seq[0,3] - u_prev[3]) < -dU_slew_max[3] THEN
    U_seq[0,3] := u_prev[3] - dU_slew_max[3];
END_IF;
Grad_U[0,4] := (2.0 * R_mpc[4] * U_seq[0,4]) + (2.0 * Rd_mpc[4] * (U_seq[0,4] - u_prev[4])) + (B_mat[1,4] * Lambda_adj[1,1]) + (B_mat[2,4] * Lambda_adj[1,2]) + (B_mat[3,4] * Lambda_adj[1,3]) + (B_mat[4,4] * Lambda_adj[1,4]) + (B_mat[5,4] * Lambda_adj[1,5]) + (B_mat[6,4] * Lambda_adj[1,6]) + (B_mat[7,4] * Lambda_adj[1,7]) + (B_mat[8,4] * Lambda_adj[1,8]);
U_seq[0,4] := U_seq[0,4] - (rPgdStepSize * Grad_U[0,4]);
IF U_seq[0,4] > U_max_box[4] THEN U_seq[0,4] := U_max_box[4]; END_IF;
IF U_seq[0,4] < U_min_box[4] THEN U_seq[0,4] := U_min_box[4]; END_IF;
IF (U_seq[0,4] - u_prev[4]) > dU_slew_max[4] THEN
    U_seq[0,4] := u_prev[4] + dU_slew_max[4];
ELSIF (U_seq[0,4] - u_prev[4]) < -dU_slew_max[4] THEN
    U_seq[0,4] := u_prev[4] - dU_slew_max[4];
END_IF;
Grad_U[0,5] := (2.0 * R_mpc[5] * U_seq[0,5]) + (2.0 * Rd_mpc[5] * (U_seq[0,5] - u_prev[5])) + (B_mat[1,5] * Lambda_adj[1,1]) + (B_mat[2,5] * Lambda_adj[1,2]) + (B_mat[3,5] * Lambda_adj[1,3]) + (B_mat[4,5] * Lambda_adj[1,4]) + (B_mat[5,5] * Lambda_adj[1,5]) + (B_mat[6,5] * Lambda_adj[1,6]) + (B_mat[7,5] * Lambda_adj[1,7]) + (B_mat[8,5] * Lambda_adj[1,8]);
U_seq[0,5] := U_seq[0,5] - (rPgdStepSize * Grad_U[0,5]);
IF U_seq[0,5] > U_max_box[5] THEN U_seq[0,5] := U_max_box[5]; END_IF;
IF U_seq[0,5] < U_min_box[5] THEN U_seq[0,5] := U_min_box[5]; END_IF;
IF (U_seq[0,5] - u_prev[5]) > dU_slew_max[5] THEN
    U_seq[0,5] := u_prev[5] + dU_slew_max[5];
ELSIF (U_seq[0,5] - u_prev[5]) < -dU_slew_max[5] THEN
    U_seq[0,5] := u_prev[5] - dU_slew_max[5];
END_IF;
Grad_U[0,6] := (2.0 * R_mpc[6] * U_seq[0,6]) + (2.0 * Rd_mpc[6] * (U_seq[0,6] - u_prev[6])) + (B_mat[1,6] * Lambda_adj[1,1]) + (B_mat[2,6] * Lambda_adj[1,2]) + (B_mat[3,6] * Lambda_adj[1,3]) + (B_mat[4,6] * Lambda_adj[1,4]) + (B_mat[5,6] * Lambda_adj[1,5]) + (B_mat[6,6] * Lambda_adj[1,6]) + (B_mat[7,6] * Lambda_adj[1,7]) + (B_mat[8,6] * Lambda_adj[1,8]);
U_seq[0,6] := U_seq[0,6] - (rPgdStepSize * Grad_U[0,6]);
IF U_seq[0,6] > U_max_box[6] THEN U_seq[0,6] := U_max_box[6]; END_IF;
IF U_seq[0,6] < U_min_box[6] THEN U_seq[0,6] := U_min_box[6]; END_IF;
IF (U_seq[0,6] - u_prev[6]) > dU_slew_max[6] THEN
    U_seq[0,6] := u_prev[6] + dU_slew_max[6];
ELSIF (U_seq[0,6] - u_prev[6]) < -dU_slew_max[6] THEN
    U_seq[0,6] := u_prev[6] - dU_slew_max[6];
END_IF;

(* Step 3.3: Store Previous Control Vector for Next Scan Slew Limit *)
u_prev[1] := U_seq[0,1];
u_prev[2] := U_seq[0,2];
u_prev[3] := U_seq[0,3];
u_prev[4] := U_seq[0,4];
u_prev[5] := U_seq[0,5];
u_prev[6] := U_seq[0,6];

(* ================================================================================================== *)
(* === PHASE 3B: 24-ZONE OIL/WATER DIE THERMAL REGULATION MANIFOLDS (PID + HEAT-FLUX FEEDFORWARD)  === *)
(* ================================================================================================== *)
(* Estimate transient aluminum alloy latent + sensible heat flux during shot injection & solidification [kW] *)
IF (iPackML_State = 6) AND ((iDieCastSubState >= 8) AND (iDieCastSubState <= 12)) THEN
    (* Latent heat of fusion 389 kJ/kg + sensible delta-T across ~55 kg structural casting *)
    rShotHeatInput_kW := (MAX(1.0, rDosedShotWeight_kg) * 580.0) / MAX(5.0, rSpSolidifyHold_ms * 0.001);
ELSE
    rShotHeatInput_kW := 12.5; (* Standby die radiation & convection loss compensation [kW] *)
END_IF;

rHotOilMeanTemp_degC := 0.0;
rWaterMeanTemp_degC := 0.0;
rTotalDieThermalLoad_kW := 0.0;

(* --- Thermal Zone 1: Fixed Die Center Sprue Spreader (Hot Oil) --- *)
arrZoneMeanTemp_degC[1] := 0.5 * (arrZoneTempSupply_degC[1] + arrZoneTempReturn_degC[1]);
arrZoneThermalPower_kW[1] := arrZoneFlowRate_Lpm[1] * 0.0285 * (arrZoneTempReturn_degC[1] - arrZoneTempSupply_degC[1]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[1];
rHotOilMeanTemp_degC := rHotOilMeanTemp_degC + (arrZoneMeanTemp_degC[1] / 12.0);
IF arrZoneEnable[1] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[1] < 8.0) OR (arrZoneTempSupply_degC[1] > 325.0) THEN
        arrZoneFaultFlag[1] := TRUE;
        arrCmdZoneControl_pct[1] := 0.0;
    ELSE
        arrZoneFaultFlag[1] := FALSE;
        arrZoneFeedfwd_pct[1] := 0.18 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[1] - arrZoneMeanTemp_degC[1]) > 0.25 THEN
            arrZoneInteg[1] := arrZoneInteg[1] + (arrZoneKi[1] * (arrZoneTempSp_degC[1] - arrZoneMeanTemp_degC[1]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[1] > 45.0 THEN arrZoneInteg[1] := 45.0; END_IF;
        IF arrZoneInteg[1] < -45.0 THEN arrZoneInteg[1] := -45.0; END_IF;
        arrCmdZoneControl_pct[1] := (arrZoneKp[1] * (arrZoneTempSp_degC[1] - arrZoneMeanTemp_degC[1])) + arrZoneInteg[1] + (arrZoneKd[1] * ((arrZoneTempSp_degC[1] - arrZoneMeanTemp_degC[1]) - arrZonePrevErr[1]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[1];
        arrZonePrevErr[1] := arrZoneTempSp_degC[1] - arrZoneMeanTemp_degC[1];
        IF arrCmdZoneControl_pct[1] > 100.0 THEN arrCmdZoneControl_pct[1] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[1] < -100.0 THEN arrCmdZoneControl_pct[1] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[1] := FALSE;
    arrZoneInteg[1] := 0.0;
    arrCmdZoneControl_pct[1] := 0.0;
END_IF;

(* --- Thermal Zone 2: Fixed Die Upper Cavity Quadrant A (Hot Oil) --- *)
arrZoneMeanTemp_degC[2] := 0.5 * (arrZoneTempSupply_degC[2] + arrZoneTempReturn_degC[2]);
arrZoneThermalPower_kW[2] := arrZoneFlowRate_Lpm[2] * 0.0285 * (arrZoneTempReturn_degC[2] - arrZoneTempSupply_degC[2]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[2];
rHotOilMeanTemp_degC := rHotOilMeanTemp_degC + (arrZoneMeanTemp_degC[2] / 12.0);
IF arrZoneEnable[2] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[2] < 8.0) OR (arrZoneTempSupply_degC[2] > 325.0) THEN
        arrZoneFaultFlag[2] := TRUE;
        arrCmdZoneControl_pct[2] := 0.0;
    ELSE
        arrZoneFaultFlag[2] := FALSE;
        arrZoneFeedfwd_pct[2] := 0.18 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[2] - arrZoneMeanTemp_degC[2]) > 0.25 THEN
            arrZoneInteg[2] := arrZoneInteg[2] + (arrZoneKi[2] * (arrZoneTempSp_degC[2] - arrZoneMeanTemp_degC[2]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[2] > 45.0 THEN arrZoneInteg[2] := 45.0; END_IF;
        IF arrZoneInteg[2] < -45.0 THEN arrZoneInteg[2] := -45.0; END_IF;
        arrCmdZoneControl_pct[2] := (arrZoneKp[2] * (arrZoneTempSp_degC[2] - arrZoneMeanTemp_degC[2])) + arrZoneInteg[2] + (arrZoneKd[2] * ((arrZoneTempSp_degC[2] - arrZoneMeanTemp_degC[2]) - arrZonePrevErr[2]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[2];
        arrZonePrevErr[2] := arrZoneTempSp_degC[2] - arrZoneMeanTemp_degC[2];
        IF arrCmdZoneControl_pct[2] > 100.0 THEN arrCmdZoneControl_pct[2] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[2] < -100.0 THEN arrCmdZoneControl_pct[2] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[2] := FALSE;
    arrZoneInteg[2] := 0.0;
    arrCmdZoneControl_pct[2] := 0.0;
END_IF;

(* --- Thermal Zone 3: Fixed Die Upper Cavity Quadrant B (Hot Oil) --- *)
arrZoneMeanTemp_degC[3] := 0.5 * (arrZoneTempSupply_degC[3] + arrZoneTempReturn_degC[3]);
arrZoneThermalPower_kW[3] := arrZoneFlowRate_Lpm[3] * 0.0285 * (arrZoneTempReturn_degC[3] - arrZoneTempSupply_degC[3]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[3];
rHotOilMeanTemp_degC := rHotOilMeanTemp_degC + (arrZoneMeanTemp_degC[3] / 12.0);
IF arrZoneEnable[3] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[3] < 8.0) OR (arrZoneTempSupply_degC[3] > 325.0) THEN
        arrZoneFaultFlag[3] := TRUE;
        arrCmdZoneControl_pct[3] := 0.0;
    ELSE
        arrZoneFaultFlag[3] := FALSE;
        arrZoneFeedfwd_pct[3] := 0.18 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[3] - arrZoneMeanTemp_degC[3]) > 0.25 THEN
            arrZoneInteg[3] := arrZoneInteg[3] + (arrZoneKi[3] * (arrZoneTempSp_degC[3] - arrZoneMeanTemp_degC[3]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[3] > 45.0 THEN arrZoneInteg[3] := 45.0; END_IF;
        IF arrZoneInteg[3] < -45.0 THEN arrZoneInteg[3] := -45.0; END_IF;
        arrCmdZoneControl_pct[3] := (arrZoneKp[3] * (arrZoneTempSp_degC[3] - arrZoneMeanTemp_degC[3])) + arrZoneInteg[3] + (arrZoneKd[3] * ((arrZoneTempSp_degC[3] - arrZoneMeanTemp_degC[3]) - arrZonePrevErr[3]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[3];
        arrZonePrevErr[3] := arrZoneTempSp_degC[3] - arrZoneMeanTemp_degC[3];
        IF arrCmdZoneControl_pct[3] > 100.0 THEN arrCmdZoneControl_pct[3] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[3] < -100.0 THEN arrCmdZoneControl_pct[3] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[3] := FALSE;
    arrZoneInteg[3] := 0.0;
    arrCmdZoneControl_pct[3] := 0.0;
END_IF;

(* --- Thermal Zone 4: Fixed Die Lower Cavity Quadrant C (Hot Oil) --- *)
arrZoneMeanTemp_degC[4] := 0.5 * (arrZoneTempSupply_degC[4] + arrZoneTempReturn_degC[4]);
arrZoneThermalPower_kW[4] := arrZoneFlowRate_Lpm[4] * 0.0285 * (arrZoneTempReturn_degC[4] - arrZoneTempSupply_degC[4]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[4];
rHotOilMeanTemp_degC := rHotOilMeanTemp_degC + (arrZoneMeanTemp_degC[4] / 12.0);
IF arrZoneEnable[4] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[4] < 8.0) OR (arrZoneTempSupply_degC[4] > 325.0) THEN
        arrZoneFaultFlag[4] := TRUE;
        arrCmdZoneControl_pct[4] := 0.0;
    ELSE
        arrZoneFaultFlag[4] := FALSE;
        arrZoneFeedfwd_pct[4] := 0.18 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[4] - arrZoneMeanTemp_degC[4]) > 0.25 THEN
            arrZoneInteg[4] := arrZoneInteg[4] + (arrZoneKi[4] * (arrZoneTempSp_degC[4] - arrZoneMeanTemp_degC[4]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[4] > 45.0 THEN arrZoneInteg[4] := 45.0; END_IF;
        IF arrZoneInteg[4] < -45.0 THEN arrZoneInteg[4] := -45.0; END_IF;
        arrCmdZoneControl_pct[4] := (arrZoneKp[4] * (arrZoneTempSp_degC[4] - arrZoneMeanTemp_degC[4])) + arrZoneInteg[4] + (arrZoneKd[4] * ((arrZoneTempSp_degC[4] - arrZoneMeanTemp_degC[4]) - arrZonePrevErr[4]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[4];
        arrZonePrevErr[4] := arrZoneTempSp_degC[4] - arrZoneMeanTemp_degC[4];
        IF arrCmdZoneControl_pct[4] > 100.0 THEN arrCmdZoneControl_pct[4] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[4] < -100.0 THEN arrCmdZoneControl_pct[4] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[4] := FALSE;
    arrZoneInteg[4] := 0.0;
    arrCmdZoneControl_pct[4] := 0.0;
END_IF;

(* --- Thermal Zone 5: Fixed Die Lower Cavity Quadrant D (Hot Oil) --- *)
arrZoneMeanTemp_degC[5] := 0.5 * (arrZoneTempSupply_degC[5] + arrZoneTempReturn_degC[5]);
arrZoneThermalPower_kW[5] := arrZoneFlowRate_Lpm[5] * 0.0285 * (arrZoneTempReturn_degC[5] - arrZoneTempSupply_degC[5]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[5];
rHotOilMeanTemp_degC := rHotOilMeanTemp_degC + (arrZoneMeanTemp_degC[5] / 12.0);
IF arrZoneEnable[5] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[5] < 8.0) OR (arrZoneTempSupply_degC[5] > 325.0) THEN
        arrZoneFaultFlag[5] := TRUE;
        arrCmdZoneControl_pct[5] := 0.0;
    ELSE
        arrZoneFaultFlag[5] := FALSE;
        arrZoneFeedfwd_pct[5] := 0.18 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[5] - arrZoneMeanTemp_degC[5]) > 0.25 THEN
            arrZoneInteg[5] := arrZoneInteg[5] + (arrZoneKi[5] * (arrZoneTempSp_degC[5] - arrZoneMeanTemp_degC[5]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[5] > 45.0 THEN arrZoneInteg[5] := 45.0; END_IF;
        IF arrZoneInteg[5] < -45.0 THEN arrZoneInteg[5] := -45.0; END_IF;
        arrCmdZoneControl_pct[5] := (arrZoneKp[5] * (arrZoneTempSp_degC[5] - arrZoneMeanTemp_degC[5])) + arrZoneInteg[5] + (arrZoneKd[5] * ((arrZoneTempSp_degC[5] - arrZoneMeanTemp_degC[5]) - arrZonePrevErr[5]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[5];
        arrZonePrevErr[5] := arrZoneTempSp_degC[5] - arrZoneMeanTemp_degC[5];
        IF arrCmdZoneControl_pct[5] > 100.0 THEN arrCmdZoneControl_pct[5] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[5] < -100.0 THEN arrCmdZoneControl_pct[5] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[5] := FALSE;
    arrZoneInteg[5] := 0.0;
    arrCmdZoneControl_pct[5] := 0.0;
END_IF;

(* --- Thermal Zone 6: Fixed Die Vacuum Runner Manifold Block (Hot Oil) --- *)
arrZoneMeanTemp_degC[6] := 0.5 * (arrZoneTempSupply_degC[6] + arrZoneTempReturn_degC[6]);
arrZoneThermalPower_kW[6] := arrZoneFlowRate_Lpm[6] * 0.0285 * (arrZoneTempReturn_degC[6] - arrZoneTempSupply_degC[6]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[6];
rHotOilMeanTemp_degC := rHotOilMeanTemp_degC + (arrZoneMeanTemp_degC[6] / 12.0);
IF arrZoneEnable[6] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[6] < 8.0) OR (arrZoneTempSupply_degC[6] > 325.0) THEN
        arrZoneFaultFlag[6] := TRUE;
        arrCmdZoneControl_pct[6] := 0.0;
    ELSE
        arrZoneFaultFlag[6] := FALSE;
        arrZoneFeedfwd_pct[6] := 0.18 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[6] - arrZoneMeanTemp_degC[6]) > 0.25 THEN
            arrZoneInteg[6] := arrZoneInteg[6] + (arrZoneKi[6] * (arrZoneTempSp_degC[6] - arrZoneMeanTemp_degC[6]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[6] > 45.0 THEN arrZoneInteg[6] := 45.0; END_IF;
        IF arrZoneInteg[6] < -45.0 THEN arrZoneInteg[6] := -45.0; END_IF;
        arrCmdZoneControl_pct[6] := (arrZoneKp[6] * (arrZoneTempSp_degC[6] - arrZoneMeanTemp_degC[6])) + arrZoneInteg[6] + (arrZoneKd[6] * ((arrZoneTempSp_degC[6] - arrZoneMeanTemp_degC[6]) - arrZonePrevErr[6]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[6];
        arrZonePrevErr[6] := arrZoneTempSp_degC[6] - arrZoneMeanTemp_degC[6];
        IF arrCmdZoneControl_pct[6] > 100.0 THEN arrCmdZoneControl_pct[6] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[6] < -100.0 THEN arrCmdZoneControl_pct[6] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[6] := FALSE;
    arrZoneInteg[6] := 0.0;
    arrCmdZoneControl_pct[6] := 0.0;
END_IF;

(* --- Thermal Zone 7: Moving Die Core Slide Housing Left (Hot Oil) --- *)
arrZoneMeanTemp_degC[7] := 0.5 * (arrZoneTempSupply_degC[7] + arrZoneTempReturn_degC[7]);
arrZoneThermalPower_kW[7] := arrZoneFlowRate_Lpm[7] * 0.0285 * (arrZoneTempReturn_degC[7] - arrZoneTempSupply_degC[7]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[7];
rHotOilMeanTemp_degC := rHotOilMeanTemp_degC + (arrZoneMeanTemp_degC[7] / 12.0);
IF arrZoneEnable[7] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[7] < 8.0) OR (arrZoneTempSupply_degC[7] > 325.0) THEN
        arrZoneFaultFlag[7] := TRUE;
        arrCmdZoneControl_pct[7] := 0.0;
    ELSE
        arrZoneFaultFlag[7] := FALSE;
        arrZoneFeedfwd_pct[7] := 0.18 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[7] - arrZoneMeanTemp_degC[7]) > 0.25 THEN
            arrZoneInteg[7] := arrZoneInteg[7] + (arrZoneKi[7] * (arrZoneTempSp_degC[7] - arrZoneMeanTemp_degC[7]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[7] > 45.0 THEN arrZoneInteg[7] := 45.0; END_IF;
        IF arrZoneInteg[7] < -45.0 THEN arrZoneInteg[7] := -45.0; END_IF;
        arrCmdZoneControl_pct[7] := (arrZoneKp[7] * (arrZoneTempSp_degC[7] - arrZoneMeanTemp_degC[7])) + arrZoneInteg[7] + (arrZoneKd[7] * ((arrZoneTempSp_degC[7] - arrZoneMeanTemp_degC[7]) - arrZonePrevErr[7]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[7];
        arrZonePrevErr[7] := arrZoneTempSp_degC[7] - arrZoneMeanTemp_degC[7];
        IF arrCmdZoneControl_pct[7] > 100.0 THEN arrCmdZoneControl_pct[7] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[7] < -100.0 THEN arrCmdZoneControl_pct[7] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[7] := FALSE;
    arrZoneInteg[7] := 0.0;
    arrCmdZoneControl_pct[7] := 0.0;
END_IF;

(* --- Thermal Zone 8: Moving Die Core Slide Housing Right (Hot Oil) --- *)
arrZoneMeanTemp_degC[8] := 0.5 * (arrZoneTempSupply_degC[8] + arrZoneTempReturn_degC[8]);
arrZoneThermalPower_kW[8] := arrZoneFlowRate_Lpm[8] * 0.0285 * (arrZoneTempReturn_degC[8] - arrZoneTempSupply_degC[8]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[8];
rHotOilMeanTemp_degC := rHotOilMeanTemp_degC + (arrZoneMeanTemp_degC[8] / 12.0);
IF arrZoneEnable[8] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[8] < 8.0) OR (arrZoneTempSupply_degC[8] > 325.0) THEN
        arrZoneFaultFlag[8] := TRUE;
        arrCmdZoneControl_pct[8] := 0.0;
    ELSE
        arrZoneFaultFlag[8] := FALSE;
        arrZoneFeedfwd_pct[8] := 0.18 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[8] - arrZoneMeanTemp_degC[8]) > 0.25 THEN
            arrZoneInteg[8] := arrZoneInteg[8] + (arrZoneKi[8] * (arrZoneTempSp_degC[8] - arrZoneMeanTemp_degC[8]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[8] > 45.0 THEN arrZoneInteg[8] := 45.0; END_IF;
        IF arrZoneInteg[8] < -45.0 THEN arrZoneInteg[8] := -45.0; END_IF;
        arrCmdZoneControl_pct[8] := (arrZoneKp[8] * (arrZoneTempSp_degC[8] - arrZoneMeanTemp_degC[8])) + arrZoneInteg[8] + (arrZoneKd[8] * ((arrZoneTempSp_degC[8] - arrZoneMeanTemp_degC[8]) - arrZonePrevErr[8]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[8];
        arrZonePrevErr[8] := arrZoneTempSp_degC[8] - arrZoneMeanTemp_degC[8];
        IF arrCmdZoneControl_pct[8] > 100.0 THEN arrCmdZoneControl_pct[8] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[8] < -100.0 THEN arrCmdZoneControl_pct[8] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[8] := FALSE;
    arrZoneInteg[8] := 0.0;
    arrCmdZoneControl_pct[8] := 0.0;
END_IF;

(* --- Thermal Zone 9: Moving Die Upper Structural Rib Cavity (Hot Oil) --- *)
arrZoneMeanTemp_degC[9] := 0.5 * (arrZoneTempSupply_degC[9] + arrZoneTempReturn_degC[9]);
arrZoneThermalPower_kW[9] := arrZoneFlowRate_Lpm[9] * 0.0285 * (arrZoneTempReturn_degC[9] - arrZoneTempSupply_degC[9]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[9];
rHotOilMeanTemp_degC := rHotOilMeanTemp_degC + (arrZoneMeanTemp_degC[9] / 12.0);
IF arrZoneEnable[9] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[9] < 8.0) OR (arrZoneTempSupply_degC[9] > 325.0) THEN
        arrZoneFaultFlag[9] := TRUE;
        arrCmdZoneControl_pct[9] := 0.0;
    ELSE
        arrZoneFaultFlag[9] := FALSE;
        arrZoneFeedfwd_pct[9] := 0.18 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[9] - arrZoneMeanTemp_degC[9]) > 0.25 THEN
            arrZoneInteg[9] := arrZoneInteg[9] + (arrZoneKi[9] * (arrZoneTempSp_degC[9] - arrZoneMeanTemp_degC[9]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[9] > 45.0 THEN arrZoneInteg[9] := 45.0; END_IF;
        IF arrZoneInteg[9] < -45.0 THEN arrZoneInteg[9] := -45.0; END_IF;
        arrCmdZoneControl_pct[9] := (arrZoneKp[9] * (arrZoneTempSp_degC[9] - arrZoneMeanTemp_degC[9])) + arrZoneInteg[9] + (arrZoneKd[9] * ((arrZoneTempSp_degC[9] - arrZoneMeanTemp_degC[9]) - arrZonePrevErr[9]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[9];
        arrZonePrevErr[9] := arrZoneTempSp_degC[9] - arrZoneMeanTemp_degC[9];
        IF arrCmdZoneControl_pct[9] > 100.0 THEN arrCmdZoneControl_pct[9] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[9] < -100.0 THEN arrCmdZoneControl_pct[9] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[9] := FALSE;
    arrZoneInteg[9] := 0.0;
    arrCmdZoneControl_pct[9] := 0.0;
END_IF;

(* --- Thermal Zone 10: Moving Die Lower Structural Rib Cavity (Hot Oil) --- *)
arrZoneMeanTemp_degC[10] := 0.5 * (arrZoneTempSupply_degC[10] + arrZoneTempReturn_degC[10]);
arrZoneThermalPower_kW[10] := arrZoneFlowRate_Lpm[10] * 0.0285 * (arrZoneTempReturn_degC[10] - arrZoneTempSupply_degC[10]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[10];
rHotOilMeanTemp_degC := rHotOilMeanTemp_degC + (arrZoneMeanTemp_degC[10] / 12.0);
IF arrZoneEnable[10] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[10] < 8.0) OR (arrZoneTempSupply_degC[10] > 325.0) THEN
        arrZoneFaultFlag[10] := TRUE;
        arrCmdZoneControl_pct[10] := 0.0;
    ELSE
        arrZoneFaultFlag[10] := FALSE;
        arrZoneFeedfwd_pct[10] := 0.18 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[10] - arrZoneMeanTemp_degC[10]) > 0.25 THEN
            arrZoneInteg[10] := arrZoneInteg[10] + (arrZoneKi[10] * (arrZoneTempSp_degC[10] - arrZoneMeanTemp_degC[10]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[10] > 45.0 THEN arrZoneInteg[10] := 45.0; END_IF;
        IF arrZoneInteg[10] < -45.0 THEN arrZoneInteg[10] := -45.0; END_IF;
        arrCmdZoneControl_pct[10] := (arrZoneKp[10] * (arrZoneTempSp_degC[10] - arrZoneMeanTemp_degC[10])) + arrZoneInteg[10] + (arrZoneKd[10] * ((arrZoneTempSp_degC[10] - arrZoneMeanTemp_degC[10]) - arrZonePrevErr[10]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[10];
        arrZonePrevErr[10] := arrZoneTempSp_degC[10] - arrZoneMeanTemp_degC[10];
        IF arrCmdZoneControl_pct[10] > 100.0 THEN arrCmdZoneControl_pct[10] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[10] < -100.0 THEN arrCmdZoneControl_pct[10] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[10] := FALSE;
    arrZoneInteg[10] := 0.0;
    arrCmdZoneControl_pct[10] := 0.0;
END_IF;

(* --- Thermal Zone 11: Moving Die Ejector Box Thermal Guard (Hot Oil) --- *)
arrZoneMeanTemp_degC[11] := 0.5 * (arrZoneTempSupply_degC[11] + arrZoneTempReturn_degC[11]);
arrZoneThermalPower_kW[11] := arrZoneFlowRate_Lpm[11] * 0.0285 * (arrZoneTempReturn_degC[11] - arrZoneTempSupply_degC[11]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[11];
rHotOilMeanTemp_degC := rHotOilMeanTemp_degC + (arrZoneMeanTemp_degC[11] / 12.0);
IF arrZoneEnable[11] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[11] < 8.0) OR (arrZoneTempSupply_degC[11] > 325.0) THEN
        arrZoneFaultFlag[11] := TRUE;
        arrCmdZoneControl_pct[11] := 0.0;
    ELSE
        arrZoneFaultFlag[11] := FALSE;
        arrZoneFeedfwd_pct[11] := 0.18 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[11] - arrZoneMeanTemp_degC[11]) > 0.25 THEN
            arrZoneInteg[11] := arrZoneInteg[11] + (arrZoneKi[11] * (arrZoneTempSp_degC[11] - arrZoneMeanTemp_degC[11]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[11] > 45.0 THEN arrZoneInteg[11] := 45.0; END_IF;
        IF arrZoneInteg[11] < -45.0 THEN arrZoneInteg[11] := -45.0; END_IF;
        arrCmdZoneControl_pct[11] := (arrZoneKp[11] * (arrZoneTempSp_degC[11] - arrZoneMeanTemp_degC[11])) + arrZoneInteg[11] + (arrZoneKd[11] * ((arrZoneTempSp_degC[11] - arrZoneMeanTemp_degC[11]) - arrZonePrevErr[11]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[11];
        arrZonePrevErr[11] := arrZoneTempSp_degC[11] - arrZoneMeanTemp_degC[11];
        IF arrCmdZoneControl_pct[11] > 100.0 THEN arrCmdZoneControl_pct[11] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[11] < -100.0 THEN arrCmdZoneControl_pct[11] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[11] := FALSE;
    arrZoneInteg[11] := 0.0;
    arrCmdZoneControl_pct[11] := 0.0;
END_IF;

(* --- Thermal Zone 12: Shot Sleeve Jacket Pre-Heat Zone (Hot Oil) --- *)
arrZoneMeanTemp_degC[12] := 0.5 * (arrZoneTempSupply_degC[12] + arrZoneTempReturn_degC[12]);
arrZoneThermalPower_kW[12] := arrZoneFlowRate_Lpm[12] * 0.0285 * (arrZoneTempReturn_degC[12] - arrZoneTempSupply_degC[12]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[12];
rHotOilMeanTemp_degC := rHotOilMeanTemp_degC + (arrZoneMeanTemp_degC[12] / 12.0);
IF arrZoneEnable[12] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[12] < 8.0) OR (arrZoneTempSupply_degC[12] > 325.0) THEN
        arrZoneFaultFlag[12] := TRUE;
        arrCmdZoneControl_pct[12] := 0.0;
    ELSE
        arrZoneFaultFlag[12] := FALSE;
        arrZoneFeedfwd_pct[12] := 0.18 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[12] - arrZoneMeanTemp_degC[12]) > 0.25 THEN
            arrZoneInteg[12] := arrZoneInteg[12] + (arrZoneKi[12] * (arrZoneTempSp_degC[12] - arrZoneMeanTemp_degC[12]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[12] > 45.0 THEN arrZoneInteg[12] := 45.0; END_IF;
        IF arrZoneInteg[12] < -45.0 THEN arrZoneInteg[12] := -45.0; END_IF;
        arrCmdZoneControl_pct[12] := (arrZoneKp[12] * (arrZoneTempSp_degC[12] - arrZoneMeanTemp_degC[12])) + arrZoneInteg[12] + (arrZoneKd[12] * ((arrZoneTempSp_degC[12] - arrZoneMeanTemp_degC[12]) - arrZonePrevErr[12]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[12];
        arrZonePrevErr[12] := arrZoneTempSp_degC[12] - arrZoneMeanTemp_degC[12];
        IF arrCmdZoneControl_pct[12] > 100.0 THEN arrCmdZoneControl_pct[12] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[12] < -100.0 THEN arrCmdZoneControl_pct[12] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[12] := FALSE;
    arrZoneInteg[12] := 0.0;
    arrCmdZoneControl_pct[12] := 0.0;
END_IF;

(* --- Thermal Zone 13: Fixed Die Gate Lip Spot-Cool Circuit 1 (Water) --- *)
arrZoneMeanTemp_degC[13] := 0.5 * (arrZoneTempSupply_degC[13] + arrZoneTempReturn_degC[13]);
arrZoneThermalPower_kW[13] := arrZoneFlowRate_Lpm[13] * 0.0697 * (arrZoneTempReturn_degC[13] - arrZoneTempSupply_degC[13]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[13];
rWaterMeanTemp_degC := rWaterMeanTemp_degC + (arrZoneMeanTemp_degC[13] / 12.0);
IF arrZoneEnable[13] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[13] < 4.5) OR (arrZoneTempSupply_degC[13] > 165.0) THEN
        arrZoneFaultFlag[13] := TRUE;
        arrCmdZoneControl_pct[13] := 0.0;
    ELSE
        arrZoneFaultFlag[13] := FALSE;
        arrZoneFeedfwd_pct[13] := -0.32 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[13] - arrZoneMeanTemp_degC[13]) > 0.25 THEN
            arrZoneInteg[13] := arrZoneInteg[13] + (arrZoneKi[13] * (arrZoneTempSp_degC[13] - arrZoneMeanTemp_degC[13]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[13] > 45.0 THEN arrZoneInteg[13] := 45.0; END_IF;
        IF arrZoneInteg[13] < -45.0 THEN arrZoneInteg[13] := -45.0; END_IF;
        arrCmdZoneControl_pct[13] := (arrZoneKp[13] * (arrZoneTempSp_degC[13] - arrZoneMeanTemp_degC[13])) + arrZoneInteg[13] + (arrZoneKd[13] * ((arrZoneTempSp_degC[13] - arrZoneMeanTemp_degC[13]) - arrZonePrevErr[13]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[13];
        arrZonePrevErr[13] := arrZoneTempSp_degC[13] - arrZoneMeanTemp_degC[13];
        IF arrCmdZoneControl_pct[13] > 100.0 THEN arrCmdZoneControl_pct[13] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[13] < -100.0 THEN arrCmdZoneControl_pct[13] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[13] := FALSE;
    arrZoneInteg[13] := 0.0;
    arrCmdZoneControl_pct[13] := 0.0;
END_IF;

(* --- Thermal Zone 14: Fixed Die Gate Lip Spot-Cool Circuit 2 (Water) --- *)
arrZoneMeanTemp_degC[14] := 0.5 * (arrZoneTempSupply_degC[14] + arrZoneTempReturn_degC[14]);
arrZoneThermalPower_kW[14] := arrZoneFlowRate_Lpm[14] * 0.0697 * (arrZoneTempReturn_degC[14] - arrZoneTempSupply_degC[14]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[14];
rWaterMeanTemp_degC := rWaterMeanTemp_degC + (arrZoneMeanTemp_degC[14] / 12.0);
IF arrZoneEnable[14] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[14] < 4.5) OR (arrZoneTempSupply_degC[14] > 165.0) THEN
        arrZoneFaultFlag[14] := TRUE;
        arrCmdZoneControl_pct[14] := 0.0;
    ELSE
        arrZoneFaultFlag[14] := FALSE;
        arrZoneFeedfwd_pct[14] := -0.32 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[14] - arrZoneMeanTemp_degC[14]) > 0.25 THEN
            arrZoneInteg[14] := arrZoneInteg[14] + (arrZoneKi[14] * (arrZoneTempSp_degC[14] - arrZoneMeanTemp_degC[14]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[14] > 45.0 THEN arrZoneInteg[14] := 45.0; END_IF;
        IF arrZoneInteg[14] < -45.0 THEN arrZoneInteg[14] := -45.0; END_IF;
        arrCmdZoneControl_pct[14] := (arrZoneKp[14] * (arrZoneTempSp_degC[14] - arrZoneMeanTemp_degC[14])) + arrZoneInteg[14] + (arrZoneKd[14] * ((arrZoneTempSp_degC[14] - arrZoneMeanTemp_degC[14]) - arrZonePrevErr[14]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[14];
        arrZonePrevErr[14] := arrZoneTempSp_degC[14] - arrZoneMeanTemp_degC[14];
        IF arrCmdZoneControl_pct[14] > 100.0 THEN arrCmdZoneControl_pct[14] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[14] < -100.0 THEN arrCmdZoneControl_pct[14] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[14] := FALSE;
    arrZoneInteg[14] := 0.0;
    arrCmdZoneControl_pct[14] := 0.0;
END_IF;

(* --- Thermal Zone 15: Fixed Die Biscuit Bridge High-Flux Cool 1 (Water) --- *)
arrZoneMeanTemp_degC[15] := 0.5 * (arrZoneTempSupply_degC[15] + arrZoneTempReturn_degC[15]);
arrZoneThermalPower_kW[15] := arrZoneFlowRate_Lpm[15] * 0.0697 * (arrZoneTempReturn_degC[15] - arrZoneTempSupply_degC[15]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[15];
rWaterMeanTemp_degC := rWaterMeanTemp_degC + (arrZoneMeanTemp_degC[15] / 12.0);
IF arrZoneEnable[15] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[15] < 4.5) OR (arrZoneTempSupply_degC[15] > 165.0) THEN
        arrZoneFaultFlag[15] := TRUE;
        arrCmdZoneControl_pct[15] := 0.0;
    ELSE
        arrZoneFaultFlag[15] := FALSE;
        arrZoneFeedfwd_pct[15] := -0.32 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[15] - arrZoneMeanTemp_degC[15]) > 0.25 THEN
            arrZoneInteg[15] := arrZoneInteg[15] + (arrZoneKi[15] * (arrZoneTempSp_degC[15] - arrZoneMeanTemp_degC[15]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[15] > 45.0 THEN arrZoneInteg[15] := 45.0; END_IF;
        IF arrZoneInteg[15] < -45.0 THEN arrZoneInteg[15] := -45.0; END_IF;
        arrCmdZoneControl_pct[15] := (arrZoneKp[15] * (arrZoneTempSp_degC[15] - arrZoneMeanTemp_degC[15])) + arrZoneInteg[15] + (arrZoneKd[15] * ((arrZoneTempSp_degC[15] - arrZoneMeanTemp_degC[15]) - arrZonePrevErr[15]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[15];
        arrZonePrevErr[15] := arrZoneTempSp_degC[15] - arrZoneMeanTemp_degC[15];
        IF arrCmdZoneControl_pct[15] > 100.0 THEN arrCmdZoneControl_pct[15] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[15] < -100.0 THEN arrCmdZoneControl_pct[15] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[15] := FALSE;
    arrZoneInteg[15] := 0.0;
    arrCmdZoneControl_pct[15] := 0.0;
END_IF;

(* --- Thermal Zone 16: Fixed Die Biscuit Bridge High-Flux Cool 2 (Water) --- *)
arrZoneMeanTemp_degC[16] := 0.5 * (arrZoneTempSupply_degC[16] + arrZoneTempReturn_degC[16]);
arrZoneThermalPower_kW[16] := arrZoneFlowRate_Lpm[16] * 0.0697 * (arrZoneTempReturn_degC[16] - arrZoneTempSupply_degC[16]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[16];
rWaterMeanTemp_degC := rWaterMeanTemp_degC + (arrZoneMeanTemp_degC[16] / 12.0);
IF arrZoneEnable[16] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[16] < 4.5) OR (arrZoneTempSupply_degC[16] > 165.0) THEN
        arrZoneFaultFlag[16] := TRUE;
        arrCmdZoneControl_pct[16] := 0.0;
    ELSE
        arrZoneFaultFlag[16] := FALSE;
        arrZoneFeedfwd_pct[16] := -0.32 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[16] - arrZoneMeanTemp_degC[16]) > 0.25 THEN
            arrZoneInteg[16] := arrZoneInteg[16] + (arrZoneKi[16] * (arrZoneTempSp_degC[16] - arrZoneMeanTemp_degC[16]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[16] > 45.0 THEN arrZoneInteg[16] := 45.0; END_IF;
        IF arrZoneInteg[16] < -45.0 THEN arrZoneInteg[16] := -45.0; END_IF;
        arrCmdZoneControl_pct[16] := (arrZoneKp[16] * (arrZoneTempSp_degC[16] - arrZoneMeanTemp_degC[16])) + arrZoneInteg[16] + (arrZoneKd[16] * ((arrZoneTempSp_degC[16] - arrZoneMeanTemp_degC[16]) - arrZonePrevErr[16]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[16];
        arrZonePrevErr[16] := arrZoneTempSp_degC[16] - arrZoneMeanTemp_degC[16];
        IF arrCmdZoneControl_pct[16] > 100.0 THEN arrCmdZoneControl_pct[16] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[16] < -100.0 THEN arrCmdZoneControl_pct[16] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[16] := FALSE;
    arrZoneInteg[16] := 0.0;
    arrCmdZoneControl_pct[16] := 0.0;
END_IF;

(* --- Thermal Zone 17: Moving Die Thick Boss Pin Spot-Cool 1 (Water) --- *)
arrZoneMeanTemp_degC[17] := 0.5 * (arrZoneTempSupply_degC[17] + arrZoneTempReturn_degC[17]);
arrZoneThermalPower_kW[17] := arrZoneFlowRate_Lpm[17] * 0.0697 * (arrZoneTempReturn_degC[17] - arrZoneTempSupply_degC[17]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[17];
rWaterMeanTemp_degC := rWaterMeanTemp_degC + (arrZoneMeanTemp_degC[17] / 12.0);
IF arrZoneEnable[17] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[17] < 4.5) OR (arrZoneTempSupply_degC[17] > 165.0) THEN
        arrZoneFaultFlag[17] := TRUE;
        arrCmdZoneControl_pct[17] := 0.0;
    ELSE
        arrZoneFaultFlag[17] := FALSE;
        arrZoneFeedfwd_pct[17] := -0.32 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[17] - arrZoneMeanTemp_degC[17]) > 0.25 THEN
            arrZoneInteg[17] := arrZoneInteg[17] + (arrZoneKi[17] * (arrZoneTempSp_degC[17] - arrZoneMeanTemp_degC[17]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[17] > 45.0 THEN arrZoneInteg[17] := 45.0; END_IF;
        IF arrZoneInteg[17] < -45.0 THEN arrZoneInteg[17] := -45.0; END_IF;
        arrCmdZoneControl_pct[17] := (arrZoneKp[17] * (arrZoneTempSp_degC[17] - arrZoneMeanTemp_degC[17])) + arrZoneInteg[17] + (arrZoneKd[17] * ((arrZoneTempSp_degC[17] - arrZoneMeanTemp_degC[17]) - arrZonePrevErr[17]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[17];
        arrZonePrevErr[17] := arrZoneTempSp_degC[17] - arrZoneMeanTemp_degC[17];
        IF arrCmdZoneControl_pct[17] > 100.0 THEN arrCmdZoneControl_pct[17] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[17] < -100.0 THEN arrCmdZoneControl_pct[17] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[17] := FALSE;
    arrZoneInteg[17] := 0.0;
    arrCmdZoneControl_pct[17] := 0.0;
END_IF;

(* --- Thermal Zone 18: Moving Die Thick Boss Pin Spot-Cool 2 (Water) --- *)
arrZoneMeanTemp_degC[18] := 0.5 * (arrZoneTempSupply_degC[18] + arrZoneTempReturn_degC[18]);
arrZoneThermalPower_kW[18] := arrZoneFlowRate_Lpm[18] * 0.0697 * (arrZoneTempReturn_degC[18] - arrZoneTempSupply_degC[18]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[18];
rWaterMeanTemp_degC := rWaterMeanTemp_degC + (arrZoneMeanTemp_degC[18] / 12.0);
IF arrZoneEnable[18] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[18] < 4.5) OR (arrZoneTempSupply_degC[18] > 165.0) THEN
        arrZoneFaultFlag[18] := TRUE;
        arrCmdZoneControl_pct[18] := 0.0;
    ELSE
        arrZoneFaultFlag[18] := FALSE;
        arrZoneFeedfwd_pct[18] := -0.32 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[18] - arrZoneMeanTemp_degC[18]) > 0.25 THEN
            arrZoneInteg[18] := arrZoneInteg[18] + (arrZoneKi[18] * (arrZoneTempSp_degC[18] - arrZoneMeanTemp_degC[18]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[18] > 45.0 THEN arrZoneInteg[18] := 45.0; END_IF;
        IF arrZoneInteg[18] < -45.0 THEN arrZoneInteg[18] := -45.0; END_IF;
        arrCmdZoneControl_pct[18] := (arrZoneKp[18] * (arrZoneTempSp_degC[18] - arrZoneMeanTemp_degC[18])) + arrZoneInteg[18] + (arrZoneKd[18] * ((arrZoneTempSp_degC[18] - arrZoneMeanTemp_degC[18]) - arrZonePrevErr[18]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[18];
        arrZonePrevErr[18] := arrZoneTempSp_degC[18] - arrZoneMeanTemp_degC[18];
        IF arrCmdZoneControl_pct[18] > 100.0 THEN arrCmdZoneControl_pct[18] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[18] < -100.0 THEN arrCmdZoneControl_pct[18] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[18] := FALSE;
    arrZoneInteg[18] := 0.0;
    arrCmdZoneControl_pct[18] := 0.0;
END_IF;

(* --- Thermal Zone 19: Moving Die Thick Boss Pin Spot-Cool 3 (Water) --- *)
arrZoneMeanTemp_degC[19] := 0.5 * (arrZoneTempSupply_degC[19] + arrZoneTempReturn_degC[19]);
arrZoneThermalPower_kW[19] := arrZoneFlowRate_Lpm[19] * 0.0697 * (arrZoneTempReturn_degC[19] - arrZoneTempSupply_degC[19]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[19];
rWaterMeanTemp_degC := rWaterMeanTemp_degC + (arrZoneMeanTemp_degC[19] / 12.0);
IF arrZoneEnable[19] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[19] < 4.5) OR (arrZoneTempSupply_degC[19] > 165.0) THEN
        arrZoneFaultFlag[19] := TRUE;
        arrCmdZoneControl_pct[19] := 0.0;
    ELSE
        arrZoneFaultFlag[19] := FALSE;
        arrZoneFeedfwd_pct[19] := -0.32 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[19] - arrZoneMeanTemp_degC[19]) > 0.25 THEN
            arrZoneInteg[19] := arrZoneInteg[19] + (arrZoneKi[19] * (arrZoneTempSp_degC[19] - arrZoneMeanTemp_degC[19]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[19] > 45.0 THEN arrZoneInteg[19] := 45.0; END_IF;
        IF arrZoneInteg[19] < -45.0 THEN arrZoneInteg[19] := -45.0; END_IF;
        arrCmdZoneControl_pct[19] := (arrZoneKp[19] * (arrZoneTempSp_degC[19] - arrZoneMeanTemp_degC[19])) + arrZoneInteg[19] + (arrZoneKd[19] * ((arrZoneTempSp_degC[19] - arrZoneMeanTemp_degC[19]) - arrZonePrevErr[19]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[19];
        arrZonePrevErr[19] := arrZoneTempSp_degC[19] - arrZoneMeanTemp_degC[19];
        IF arrCmdZoneControl_pct[19] > 100.0 THEN arrCmdZoneControl_pct[19] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[19] < -100.0 THEN arrCmdZoneControl_pct[19] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[19] := FALSE;
    arrZoneInteg[19] := 0.0;
    arrCmdZoneControl_pct[19] := 0.0;
END_IF;

(* --- Thermal Zone 20: Moving Die Thick Boss Pin Spot-Cool 4 (Water) --- *)
arrZoneMeanTemp_degC[20] := 0.5 * (arrZoneTempSupply_degC[20] + arrZoneTempReturn_degC[20]);
arrZoneThermalPower_kW[20] := arrZoneFlowRate_Lpm[20] * 0.0697 * (arrZoneTempReturn_degC[20] - arrZoneTempSupply_degC[20]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[20];
rWaterMeanTemp_degC := rWaterMeanTemp_degC + (arrZoneMeanTemp_degC[20] / 12.0);
IF arrZoneEnable[20] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[20] < 4.5) OR (arrZoneTempSupply_degC[20] > 165.0) THEN
        arrZoneFaultFlag[20] := TRUE;
        arrCmdZoneControl_pct[20] := 0.0;
    ELSE
        arrZoneFaultFlag[20] := FALSE;
        arrZoneFeedfwd_pct[20] := -0.32 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[20] - arrZoneMeanTemp_degC[20]) > 0.25 THEN
            arrZoneInteg[20] := arrZoneInteg[20] + (arrZoneKi[20] * (arrZoneTempSp_degC[20] - arrZoneMeanTemp_degC[20]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[20] > 45.0 THEN arrZoneInteg[20] := 45.0; END_IF;
        IF arrZoneInteg[20] < -45.0 THEN arrZoneInteg[20] := -45.0; END_IF;
        arrCmdZoneControl_pct[20] := (arrZoneKp[20] * (arrZoneTempSp_degC[20] - arrZoneMeanTemp_degC[20])) + arrZoneInteg[20] + (arrZoneKd[20] * ((arrZoneTempSp_degC[20] - arrZoneMeanTemp_degC[20]) - arrZonePrevErr[20]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[20];
        arrZonePrevErr[20] := arrZoneTempSp_degC[20] - arrZoneMeanTemp_degC[20];
        IF arrCmdZoneControl_pct[20] > 100.0 THEN arrCmdZoneControl_pct[20] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[20] < -100.0 THEN arrCmdZoneControl_pct[20] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[20] := FALSE;
    arrZoneInteg[20] := 0.0;
    arrCmdZoneControl_pct[20] := 0.0;
END_IF;

(* --- Thermal Zone 21: Moving Die Shock Tower Node Spot-Cool 1 (Water) --- *)
arrZoneMeanTemp_degC[21] := 0.5 * (arrZoneTempSupply_degC[21] + arrZoneTempReturn_degC[21]);
arrZoneThermalPower_kW[21] := arrZoneFlowRate_Lpm[21] * 0.0697 * (arrZoneTempReturn_degC[21] - arrZoneTempSupply_degC[21]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[21];
rWaterMeanTemp_degC := rWaterMeanTemp_degC + (arrZoneMeanTemp_degC[21] / 12.0);
IF arrZoneEnable[21] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[21] < 4.5) OR (arrZoneTempSupply_degC[21] > 165.0) THEN
        arrZoneFaultFlag[21] := TRUE;
        arrCmdZoneControl_pct[21] := 0.0;
    ELSE
        arrZoneFaultFlag[21] := FALSE;
        arrZoneFeedfwd_pct[21] := -0.32 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[21] - arrZoneMeanTemp_degC[21]) > 0.25 THEN
            arrZoneInteg[21] := arrZoneInteg[21] + (arrZoneKi[21] * (arrZoneTempSp_degC[21] - arrZoneMeanTemp_degC[21]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[21] > 45.0 THEN arrZoneInteg[21] := 45.0; END_IF;
        IF arrZoneInteg[21] < -45.0 THEN arrZoneInteg[21] := -45.0; END_IF;
        arrCmdZoneControl_pct[21] := (arrZoneKp[21] * (arrZoneTempSp_degC[21] - arrZoneMeanTemp_degC[21])) + arrZoneInteg[21] + (arrZoneKd[21] * ((arrZoneTempSp_degC[21] - arrZoneMeanTemp_degC[21]) - arrZonePrevErr[21]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[21];
        arrZonePrevErr[21] := arrZoneTempSp_degC[21] - arrZoneMeanTemp_degC[21];
        IF arrCmdZoneControl_pct[21] > 100.0 THEN arrCmdZoneControl_pct[21] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[21] < -100.0 THEN arrCmdZoneControl_pct[21] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[21] := FALSE;
    arrZoneInteg[21] := 0.0;
    arrCmdZoneControl_pct[21] := 0.0;
END_IF;

(* --- Thermal Zone 22: Moving Die Shock Tower Node Spot-Cool 2 (Water) --- *)
arrZoneMeanTemp_degC[22] := 0.5 * (arrZoneTempSupply_degC[22] + arrZoneTempReturn_degC[22]);
arrZoneThermalPower_kW[22] := arrZoneFlowRate_Lpm[22] * 0.0697 * (arrZoneTempReturn_degC[22] - arrZoneTempSupply_degC[22]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[22];
rWaterMeanTemp_degC := rWaterMeanTemp_degC + (arrZoneMeanTemp_degC[22] / 12.0);
IF arrZoneEnable[22] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[22] < 4.5) OR (arrZoneTempSupply_degC[22] > 165.0) THEN
        arrZoneFaultFlag[22] := TRUE;
        arrCmdZoneControl_pct[22] := 0.0;
    ELSE
        arrZoneFaultFlag[22] := FALSE;
        arrZoneFeedfwd_pct[22] := -0.32 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[22] - arrZoneMeanTemp_degC[22]) > 0.25 THEN
            arrZoneInteg[22] := arrZoneInteg[22] + (arrZoneKi[22] * (arrZoneTempSp_degC[22] - arrZoneMeanTemp_degC[22]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[22] > 45.0 THEN arrZoneInteg[22] := 45.0; END_IF;
        IF arrZoneInteg[22] < -45.0 THEN arrZoneInteg[22] := -45.0; END_IF;
        arrCmdZoneControl_pct[22] := (arrZoneKp[22] * (arrZoneTempSp_degC[22] - arrZoneMeanTemp_degC[22])) + arrZoneInteg[22] + (arrZoneKd[22] * ((arrZoneTempSp_degC[22] - arrZoneMeanTemp_degC[22]) - arrZonePrevErr[22]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[22];
        arrZonePrevErr[22] := arrZoneTempSp_degC[22] - arrZoneMeanTemp_degC[22];
        IF arrCmdZoneControl_pct[22] > 100.0 THEN arrCmdZoneControl_pct[22] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[22] < -100.0 THEN arrCmdZoneControl_pct[22] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[22] := FALSE;
    arrZoneInteg[22] := 0.0;
    arrCmdZoneControl_pct[22] := 0.0;
END_IF;

(* --- Thermal Zone 23: Shot Plunger Tip Internal Cooling Bore (Water) --- *)
arrZoneMeanTemp_degC[23] := 0.5 * (arrZoneTempSupply_degC[23] + arrZoneTempReturn_degC[23]);
arrZoneThermalPower_kW[23] := arrZoneFlowRate_Lpm[23] * 0.0697 * (arrZoneTempReturn_degC[23] - arrZoneTempSupply_degC[23]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[23];
rWaterMeanTemp_degC := rWaterMeanTemp_degC + (arrZoneMeanTemp_degC[23] / 12.0);
IF arrZoneEnable[23] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[23] < 4.5) OR (arrZoneTempSupply_degC[23] > 165.0) THEN
        arrZoneFaultFlag[23] := TRUE;
        arrCmdZoneControl_pct[23] := 0.0;
    ELSE
        arrZoneFaultFlag[23] := FALSE;
        arrZoneFeedfwd_pct[23] := -0.32 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[23] - arrZoneMeanTemp_degC[23]) > 0.25 THEN
            arrZoneInteg[23] := arrZoneInteg[23] + (arrZoneKi[23] * (arrZoneTempSp_degC[23] - arrZoneMeanTemp_degC[23]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[23] > 45.0 THEN arrZoneInteg[23] := 45.0; END_IF;
        IF arrZoneInteg[23] < -45.0 THEN arrZoneInteg[23] := -45.0; END_IF;
        arrCmdZoneControl_pct[23] := (arrZoneKp[23] * (arrZoneTempSp_degC[23] - arrZoneMeanTemp_degC[23])) + arrZoneInteg[23] + (arrZoneKd[23] * ((arrZoneTempSp_degC[23] - arrZoneMeanTemp_degC[23]) - arrZonePrevErr[23]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[23];
        arrZonePrevErr[23] := arrZoneTempSp_degC[23] - arrZoneMeanTemp_degC[23];
        IF arrCmdZoneControl_pct[23] > 100.0 THEN arrCmdZoneControl_pct[23] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[23] < -100.0 THEN arrCmdZoneControl_pct[23] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[23] := FALSE;
    arrZoneInteg[23] := 0.0;
    arrCmdZoneControl_pct[23] := 0.0;
END_IF;

(* --- Thermal Zone 24: Shot Sleeve Pour-Hole Collar Cooling Loop (Water) --- *)
arrZoneMeanTemp_degC[24] := 0.5 * (arrZoneTempSupply_degC[24] + arrZoneTempReturn_degC[24]);
arrZoneThermalPower_kW[24] := arrZoneFlowRate_Lpm[24] * 0.0697 * (arrZoneTempReturn_degC[24] - arrZoneTempSupply_degC[24]);
rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[24];
rWaterMeanTemp_degC := rWaterMeanTemp_degC + (arrZoneMeanTemp_degC[24] / 12.0);
IF arrZoneEnable[24] AND bEnableCell THEN
    IF (arrZoneFlowRate_Lpm[24] < 4.5) OR (arrZoneTempSupply_degC[24] > 165.0) THEN
        arrZoneFaultFlag[24] := TRUE;
        arrCmdZoneControl_pct[24] := 0.0;
    ELSE
        arrZoneFaultFlag[24] := FALSE;
        arrZoneFeedfwd_pct[24] := -0.32 * rShotHeatInput_kW;
        (* PID error [deg C] *)
        IF ABS(arrZoneTempSp_degC[24] - arrZoneMeanTemp_degC[24]) > 0.25 THEN
            arrZoneInteg[24] := arrZoneInteg[24] + (arrZoneKi[24] * (arrZoneTempSp_degC[24] - arrZoneMeanTemp_degC[24]) * rCycleTime_s);
        END_IF;
        IF arrZoneInteg[24] > 45.0 THEN arrZoneInteg[24] := 45.0; END_IF;
        IF arrZoneInteg[24] < -45.0 THEN arrZoneInteg[24] := -45.0; END_IF;
        arrCmdZoneControl_pct[24] := (arrZoneKp[24] * (arrZoneTempSp_degC[24] - arrZoneMeanTemp_degC[24])) + arrZoneInteg[24] + (arrZoneKd[24] * ((arrZoneTempSp_degC[24] - arrZoneMeanTemp_degC[24]) - arrZonePrevErr[24]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[24];
        arrZonePrevErr[24] := arrZoneTempSp_degC[24] - arrZoneMeanTemp_degC[24];
        IF arrCmdZoneControl_pct[24] > 100.0 THEN arrCmdZoneControl_pct[24] := 100.0; END_IF;
        IF arrCmdZoneControl_pct[24] < -100.0 THEN arrCmdZoneControl_pct[24] := -100.0; END_IF;
    END_IF;
ELSE
    arrZoneFaultFlag[24] := FALSE;
    arrZoneInteg[24] := 0.0;
    arrCmdZoneControl_pct[24] := 0.0;
END_IF;

(* ================================================================================================== *)
(* === PHASE 4: 17-STATE DETERMINISTIC PACKML FSM & 18-STAGE GIGA-PRESS DIE CASTING SUB-FSM      === *)
(* ================================================================================================== *)

(* Step 4.1: State Dwell Timer Tracking & Master Safety Abort Preemption *)
IF iPackML_State <> iPackML_PrevState THEN
    rPackML_Dwell_ms := 0.0;
    iPackML_PrevState := iPackML_State;
ELSE
    rPackML_Dwell_ms := rPackML_Dwell_ms + rCycleTime_ms;
END_IF;

IF iDieCastSubState <> iSubState_Prev THEN
    rSubState_Dwell_ms := 0.0;
    iSubState_Prev := iDieCastSubState;
ELSE
    rSubState_Dwell_ms := rSubState_Dwell_ms + rCycleTime_ms;
END_IF;

(* Immediate preemption to ABORTING (8) on Cat 4 PL e safety breach or critical ISA-18.2 trip *)
IF (bAnyCriticalTrip OR (NOT bSafetySystemHealthy) OR bCmdAbort) AND (iPackML_State <> 8) AND (iPackML_State <> 9) THEN
    iPackML_State := 8;
    rPackML_Dwell_ms := 0.0;
END_IF;

(* Reset one-shot SPC trigger each scan *)
bSPC_TriggerUpdate := FALSE;

(* Default non-latched actuator commands prior to FSM evaluation *)
bCmdDieCloseSolenoid := FALSE;
bCmdDieOpenSolenoid := FALSE;
bCmdEjectorAdvance := FALSE;
bCmdEjectorRetract := FALSE;
bCmdCorePullsIn := FALSE;
bCmdCorePullsOut := FALSE;
bCmdLadleStartPour := FALSE;
bCmdDieSprayStart := FALSE;
bCmdRobotExtractPart := FALSE;

(* Step 4.2: ISA-TR88 17-State PackML Finite State Machine *)
CASE iPackML_State OF
    0: (* UNDEFINED -> Transition to ABORTED or STOPPED on PLC boot *)
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        rCmdClampPumpFlow_pct := 0.0;
        rCmdVacPropValve_pct := 0.0;
        bCmdVacIsoValveOpen := FALSE;
        bCmdVacPumpRun := FALSE;
        bCmdShotAccumIsoOpen := FALSE;
        IF bSafetySystemHealthy AND bEnableCell THEN
            iPackML_State := 2; (* STOPPED *)
        ELSE
            iPackML_State := 9; (* ABORTED *)
        END_IF;

    1: (* CLEARING: Depressurize intensifier, clear faults, verify Cat 4 safety reset *)
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        rCmdClampPumpFlow_pct := 0.0;
        bCmdShotAccumIsoOpen := FALSE;
        bCmdVacIsoValveOpen := FALSE;
        IF bSafetySystemHealthy AND (NOT bAnyCriticalTrip) AND (rVotedShotPress_bar < 25.0) AND (rPackML_Dwell_ms >= 250.0) THEN
            iPackML_State := 2; (* STOPPED *)
        END_IF;

    2: (* STOPPED: Safe zero-motion idle state, ratchet pawl engaged when platen open *)
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        rCmdClampPumpFlow_pct := 0.0;
        rCmdVacPropValve_pct := 0.0;
        bCmdShotAccumIsoOpen := FALSE;
        bCmdVacPumpRun := FALSE;
        IF bCmdReset AND bSafetySystemHealthy AND bEnableCell THEN
            iPackML_State := 15; (* RESETTING *)
        END_IF;

    3: (* STARTING: Spin up HPU clamp pumps, vacuum booster & verify thermal readiness *)
        rCmdClampPumpFlow_pct := 25.0;
        bCmdVacPumpRun := TRUE;
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        IF (rHydMainLinePress_bar >= 175.0) AND (rVotedAccumPress_bar >= 255.0) AND (rPackML_Dwell_ms >= 500.0) THEN
            iDieCastSubState := 0;
            rCycleElapsed_ms := 0.0;
            iPackML_State := 6; (* EXECUTE *)
        ELSIF bCmdStop THEN
            iPackML_State := 7; (* STOPPING *)
        END_IF;

    4: (* IDLE: Cell pre-charged, thermal manifolds regulating, awaiting Start *)
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        rCmdClampPumpFlow_pct := 12.0;
        bCmdVacPumpRun := TRUE;
        IF bCmdStart AND bSafetySystemHealthy AND (NOT bAnyCriticalTrip) THEN
            iPackML_State := 3; (* STARTING *)
        ELSIF bCmdStop THEN
            iPackML_State := 7; (* STOPPING *)
        END_IF;

    5: (* SUSPENDED: Waiting on external upstream melt furnace or downstream robot *)
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        rCmdClampPumpFlow_pct := 10.0;
        IF bCmdUnsuspend THEN
            iPackML_State := 14; (* UNSUSPENDING *)
        ELSIF bCmdStop THEN
            iPackML_State := 7; (* STOPPING *)
        END_IF;

    6: (* EXECUTE: 18-Stage High-Pressure Die Casting Production Sub-FSM *)
        rCycleElapsed_ms := rCycleElapsed_ms + rCycleTime_ms;
        IF bCmdStop THEN
            iPackML_State := 7; (* STOPPING *)
        ELSIF bCmdHold THEN
            iPackML_State := 10; (* HOLDING *)
        ELSIF bCmdSuspend THEN
            iPackML_State := 13; (* SUSPENDING *)
        ELSE
            CASE iDieCastSubState OF
                0: (* Stage 0: Die Spray, Release Agent Mist & Air Knife Blow-Off *)
                    rCmdShotServoValve_pct := 0.0;
                    rCmdIntensifierValve_pct := 0.0;
                    rCmdClampPumpFlow_pct := 15.0;
                    rCmdVacPropValve_pct := 0.0;
                    bCmdVacIsoValveOpen := FALSE;
                    bCmdShotAccumIsoOpen := FALSE;
                    bCmdDieSprayStart := TRUE;
                    rPeakShotVelThisCycle_mps := 0.0;
                    rPeakIntensThisCycle_bar := 0.0;
                    rMinVacuumThisCycle_mbar := 1013.25;
                    rPeakShotAccel_G := 0.0;
                    rFastShotFillTime_ms := 0.0;
                    rIntensRiseTime_ms := 0.0;
                    bIntensRiseCaptured := FALSE;
                    IF bDieSprayComplete AND bRobotExtractClear AND bEjectorHomeSwitch THEN
                        iDieCastSubState := 1;
                    END_IF;

                1: (* Stage 1: Hydraulic Side Core Pulls Insert & Lock *)
                    bCmdCorePullsIn := TRUE;
                    rCmdClampPumpFlow_pct := 45.0;
                    IF bCorePullsInLocked THEN
                        iDieCastSubState := 2;
                    END_IF;

                2: (* Stage 2: Toggle Clamping Rapid Close (Retract Mechanical Ratchet Pawl First) *)
                    IF bRatchetPawlConfirmedRetract THEN
                        bCmdDieCloseSolenoid := TRUE;
                        rCmdClampPumpFlow_pct := MAX(35.0, MIN(95.0, U_seq[0,3]));
                        IF rMovingPlatenPos_mm <= 185.0 THEN
                            rMoldProtectTimer_ms := 0.0;
                            iDieCastSubState := 3;
                        END_IF;
                    ELSE
                        rCmdClampPumpFlow_pct := 10.0;
                    END_IF;

                3: (* Stage 3: Mold Protection Low-Pressure Foreign-Object Sense *)
                    bCmdDieCloseSolenoid := TRUE;
                    rCmdClampPumpFlow_pct := 18.0;
                    rCmdClampPressRelief_bar := 35.0; (* Low-pressure mold protection [bar] *)
                    rMoldProtectTimer_ms := rMoldProtectTimer_ms + rCycleTime_ms;
                    IF rMovingPlatenPos_mm <= 4.0 THEN
                        iDieCastSubState := 4;
                    ELSIF rMoldProtectTimer_ms > 3500.0 THEN
                        (* Mold obstruction detected: retract platen safely *)
                        iPackML_State := 10; (* HOLDING *)
                    END_IF;

                4: (* Stage 4: High-Tonnage Toggle Lock-Up (45,000 kN) & Tie-Bar Balance Verify *)
                    bCmdDieCloseSolenoid := TRUE;
                    rCmdClampPumpFlow_pct := 85.0;
                    rCmdClampPressRelief_bar := 240.0;
                    IF (rVotedClampForce_kN >= (0.92 * rSpClampForce_kN)) AND (rTieBarEccentricity_pct <= 8.5) THEN
                        iDieCastSubState := 5;
                    END_IF;

                5: (* Stage 5: Arm Fast-Shot N2 Accumulator Isolation & Verify Die Lock *)
                    bCmdShotAccumIsoOpen := TRUE;
                    rCmdClampPumpFlow_pct := 25.0;
                    IF (rVotedAccumPress_bar >= 260.0) AND (rSubState_Dwell_ms >= 80.0) THEN
                        iDieCastSubState := 6;
                    END_IF;

                6: (* Stage 6: Automated Aluminum Ladle Pour & Shot Sleeve Dosing *)
                    IF bDryCycleMode THEN
                        IF rSubState_Dwell_ms >= 350.0 THEN
                            iDieCastSubState := 7;
                        END_IF;
                    ELSE
                        bCmdLadleStartPour := TRUE;
                        IF bLadlePourComplete AND (rVotedMeltTemp_degC >= 630.0) AND (rVotedMeltTemp_degC <= 725.0) THEN
                            rVacuumEvacTimer_ms := 0.0;
                            iDieCastSubState := 7;
                        END_IF;
                    END_IF;

                7: (* Stage 7: Active Mold Cavity Vacuum Evacuation (< 30 mbar) *)
                    bCmdVacPumpRun := TRUE;
                    bCmdVacIsoValveOpen := TRUE;
                    rCmdVacPropValve_pct := MAX(20.0, MIN(100.0, U_seq[0,4]));
                    rVacuumEvacTimer_ms := rVacuumEvacTimer_ms + rCycleTime_ms;
                    IF rVotedMoldVacuum_mbar < rMinVacuumThisCycle_mbar THEN
                        rMinVacuumThisCycle_mbar := rVotedMoldVacuum_mbar;
                    END_IF;
                    IF (rVotedMoldVacuum_mbar <= rSpCavityVacuum_mbar) OR bDryCycleMode THEN
                        iDieCastSubState := 8;
                    ELSIF rVacuumEvacTimer_ms > 4500.0 THEN
                        (* Vacuum seal leak detected prior to shot *)
                        iPackML_State := 10; (* HOLDING *)
                    END_IF;

                8: (* Stage 8: Shot Phase 1 - Slow Pour Shot Sleeve Fill (MPC Velocity Control) *)
                    bCmdVacIsoValveOpen := TRUE;
                    rCmdVacPropValve_pct := U_seq[0,4];
                    rCmdShotServoValve_pct := MAX(5.0, MIN(35.0, U_seq[0,1] + (18.0 * (rSlowShotTargetVel_mps - rCalcPlungerVel_mps))));
                    IF rVotedMoldVacuum_mbar < rMinVacuumThisCycle_mbar THEN
                        rMinVacuumThisCycle_mbar := rVotedMoldVacuum_mbar;
                    END_IF;
                    IF rVotedPlungerPos_mm >= rSpFastShotStartPos_mm THEN
                        iDieCastSubState := 9;
                    END_IF;

                9: (* Stage 9: Shot Phase 2 - Fast Shot Cavity Fill (10.0 m/s, >40G Acceleration) *)
                    bCmdVacIsoValveOpen := TRUE;
                    rCmdVacPropValve_pct := 100.0;
                    rFastShotFillTime_ms := rFastShotFillTime_ms + rCycleTime_ms;
                    rCmdShotServoValve_pct := MAX(25.0, MIN(100.0, U_seq[0,1] + (14.5 * (rFastShotTargetVel_mps - rCalcPlungerVel_mps))));
                    IF rCalcPlungerVel_mps > rPeakShotVelThisCycle_mps THEN
                        rPeakShotVelThisCycle_mps := rCalcPlungerVel_mps;
                    END_IF;
                    IF (rVotedPlungerPos_mm >= rSpVPTransferPos_mm) OR ((rVotedShotPress_bar >= 480.0) AND (rVotedPlungerPos_mm >= (rSpVPTransferPos_mm - 80.0))) THEN
                        iDieCastSubState := 10;
                    END_IF;

                10: (* Stage 10: V/P Switchover & Phase 3 Hydraulic Intensification Squeeze (1,200 bar) *)
                    bCmdVacIsoValveOpen := FALSE; (* Close chill-vent vacuum path upon gate freeze *)
                    rCmdVacPropValve_pct := 0.0;
                    rCmdShotServoValve_pct := MAX(0.0, MIN(40.0, U_seq[0,1]));
                    rCmdIntensifierValve_pct := MAX(15.0, MIN(100.0, U_seq[0,2] + (0.12 * (rSpIntensPress_bar - rVotedShotPress_bar))));
                    IF rVotedShotPress_bar > rPeakIntensThisCycle_bar THEN
                        rPeakIntensThisCycle_bar := rVotedShotPress_bar;
                    END_IF;
                    IF (rVotedShotPress_bar >= (0.10 * rSpIntensPress_bar)) AND (rVotedShotPress_bar < (0.90 * rSpIntensPress_bar)) AND (NOT bIntensRiseCaptured) THEN
                        rIntensRiseTime_ms := rIntensRiseTime_ms + rCycleTime_ms;
                    ELSIF rVotedShotPress_bar >= (0.90 * rSpIntensPress_bar) THEN
                        bIntensRiseCaptured := TRUE;
                    END_IF;
                    IF (rVotedShotPress_bar >= (0.95 * rSpIntensPress_bar)) OR (rSubState_Dwell_ms >= 250.0) THEN
                        iDieCastSubState := 11;
                    END_IF;

                11: (* Stage 11: Solidification Hold & 24-Zone Die Thermal Extraction *)
                    rCmdIntensifierValve_pct := MAX(10.0, MIN(100.0, U_seq[0,2] + (0.08 * (rSpIntensPress_bar - rVotedShotPress_bar))));
                    rCmdShotServoValve_pct := 5.0;
                    IF rVotedShotPress_bar > rPeakIntensThisCycle_bar THEN
                        rPeakIntensThisCycle_bar := rVotedShotPress_bar;
                    END_IF;
                    IF rSubState_Dwell_ms >= rSpSolidifyHold_ms THEN
                        rMeasuredBiscuit_mm := MAX(5.0, 1250.0 - rVotedPlungerPos_mm);
                        bSPC_TriggerUpdate := TRUE; (* Commit shot metrics to 50-shot SPC buffers *)
                        iDieCastSubState := 12;
                    END_IF;

                12: (* Stage 12: Intensifier Decompression & Hydraulic Side Core Retract *)
                    rCmdIntensifierValve_pct := 0.0;
                    rCmdShotServoValve_pct := -8.0;
                    bCmdShotAccumIsoOpen := FALSE;
                    bCmdCorePullsOut := TRUE;
                    IF (rVotedShotPress_bar <= 35.0) AND bCorePullsOutHome THEN
                        iDieCastSubState := 13;
                    END_IF;

                13: (* Stage 13: Die Breakaway & Moving Platen Daylight Opening *)
                    rCmdShotServoValve_pct := 0.0;
                    bCmdDieOpenSolenoid := TRUE;
                    rCmdClampPumpFlow_pct := 80.0;
                    IF rMovingPlatenPos_mm >= (rSpDieOpenStroke_mm - 5.0) THEN
                        iDieCastSubState := 14;
                    END_IF;

                14: (* Stage 14: Drop-Away Mechanical Safety Ratchet Pawl Engage Verification *)
                    rCmdClampPumpFlow_pct := 0.0;
                    IF bRatchetPawlConfirmedEngaged THEN
                        iDieCastSubState := 15;
                    END_IF;

                15: (* Stage 15: Hydraulic Ejector Pin Advance & Casting Stripping *)
                    bCmdEjectorAdvance := TRUE;
                    rCmdClampPumpFlow_pct := 35.0;
                    IF rEjectorPos_mm >= 145.0 THEN
                        iDieCastSubState := 16;
                    END_IF;

                16: (* Stage 16: Biscuit Shear, Plunger Home Return & Ejector Retract *)
                    bCmdEjectorRetract := TRUE;
                    rCmdShotServoValve_pct := -45.0;
                    IF (rVotedPlungerPos_mm <= 15.0) AND bEjectorHomeSwitch THEN
                        rCmdShotServoValve_pct := 0.0;
                        iDieCastSubState := 17;
                    END_IF;

                17: (* Stage 17: 6-Axis Robot Part Extraction, SPC Scrap Diverter & Cycle Complete *)
                    bCmdRobotExtractPart := TRUE;
                    IF bRobotExtractClear AND bPartPresentSensorOK THEN
                        udiShotCycleCounter := udiShotCycleCounter + 1;
                        rLastCycleTime_s := rCycleElapsed_ms * 0.001;
                        rCycleElapsed_ms := 0.0;
                        IF bAutoContinuousRun THEN
                            iDieCastSubState := 0;
                        ELSE
                            bShotCycleDone := TRUE;
                            iPackML_State := 16; (* COMPLETING *)
                        END_IF;
                    END_IF;
            END_CASE;
        END_IF;

    7: (* STOPPING: Controlled shot decompression & platen safe stop *)
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        rCmdClampPumpFlow_pct := 0.0;
        rCmdVacPropValve_pct := 0.0;
        bCmdShotAccumIsoOpen := FALSE;
        bCmdVacIsoValveOpen := FALSE;
        IF (ABS(rCalcPlungerVel_mps) < 0.02) AND (rVotedShotPress_bar < 30.0) AND (rPackML_Dwell_ms >= 200.0) THEN
            iPackML_State := 2; (* STOPPED *)
        END_IF;

    8: (* ABORTING: Immediate Cat 4 PL e safe energy dump *)
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        rCmdClampPumpFlow_pct := 0.0;
        rCmdVacPropValve_pct := 0.0;
        bCmdShotAccumIsoOpen := FALSE;
        bCmdVacIsoValveOpen := FALSE;
        bCmdVacPumpRun := FALSE;
        IF rPackML_Dwell_ms >= 100.0 THEN
            iPackML_State := 9; (* ABORTED *)
        END_IF;

    9: (* ABORTED: Latched safe state until safety healthy and Clear issued *)
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        rCmdClampPumpFlow_pct := 0.0;
        bCmdShotAccumIsoOpen := FALSE;
        IF bCmdClear AND bSafetySystemHealthy AND (NOT bAnyCriticalTrip) THEN
            iPackML_State := 1; (* CLEARING *)
        END_IF;

    10: (* HOLDING: Controlled freeze of shot cycle & intensifier bleed *)
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        rCmdClampPumpFlow_pct := 5.0;
        IF rPackML_Dwell_ms >= 150.0 THEN
            iPackML_State := 11; (* HELD *)
        END_IF;

    11: (* HELD: Operator intervention / mold protect inspection *)
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        IF bCmdUnhold AND bSafetySystemHealthy THEN
            iPackML_State := 12; (* UNHOLDING *)
        ELSIF bCmdStop THEN
            iPackML_State := 7; (* STOPPING *)
        END_IF;

    12: (* UNHOLDING: Re-establish hydraulic clamp & return to EXECUTE *)
        rCmdClampPumpFlow_pct := 25.0;
        IF rPackML_Dwell_ms >= 200.0 THEN
            iPackML_State := 6; (* EXECUTE *)
        END_IF;

    13: (* SUSPENDING: Furnace / downstream buffer hold *)
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        IF rPackML_Dwell_ms >= 150.0 THEN
            iPackML_State := 5; (* SUSPENDED *)
        END_IF;

    14: (* UNSUSPENDING: Resume production from suspended hold *)
        rCmdClampPumpFlow_pct := 25.0;
        IF rPackML_Dwell_ms >= 200.0 THEN
            iPackML_State := 6; (* EXECUTE *)
        END_IF;

    15: (* RESETTING: Home plunger, retract ejector, verify ratchet pawl *)
        rCmdShotServoValve_pct := -15.0;
        IF rVotedPlungerPos_mm <= 15.0 THEN
            rCmdShotServoValve_pct := 0.0;
            iDieCastSubState := 0;
            bShotCycleDone := FALSE;
            iPackML_State := 4; (* IDLE *)
        END_IF;

    16: (* COMPLETING: Finalize batch shot count & cool down shot sleeve *)
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        IF rPackML_Dwell_ms >= 150.0 THEN
            iPackML_State := 17; (* COMPLETE *)
        END_IF;

    17: (* COMPLETE: Batch finished, awaiting Reset *)
        rCmdShotServoValve_pct := 0.0;
        rCmdIntensifierValve_pct := 0.0;
        IF bCmdReset THEN
            iPackML_State := 15; (* RESETTING *)
        END_IF;
END_CASE;

(* ================================================================================================== *)
(* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE       === *)
(* ================================================================================================== *)

(* Step 5.1: Map Live Voted Telemetry & Diagnostics into 16-Channel ISA-18.2 PV Vector *)
arrISA_PV[1]  := rVotedClampForce_kN;       (* Clamping Force [kN] *)
arrISA_PV[2]  := rTieBarEccentricity_pct;   (* Tie-Bar Load Asymmetry [%] *)
arrISA_PV[3]  := rPeakShotVelThisCycle_mps; (* Fast-Shot Peak Velocity [m/s] *)
arrISA_PV[4]  := rVotedShotPress_bar;       (* Shot / Intensifier Hydraulic Pressure [bar] *)
arrISA_PV[5]  := rVotedMoldVacuum_mbar;     (* Active Mold Cavity Vacuum [mbar] *)
arrISA_PV[6]  := rVotedAccumPress_bar;      (* N2 Fast-Shot Accumulator Pressure [bar] *)
arrISA_PV[7]  := rVotedMeltTemp_degC;       (* Molten Aluminum Melt Temperature [deg C] *)
arrISA_PV[8]  := rHydOilTemp_degC;          (* Main HPU Reservoir Oil Temperature [deg C] *)
arrISA_PV[9]  := rHydMainLinePress_bar;     (* Main HPU Line Pressure [bar] *)
arrISA_PV[10] := rMeasuredBiscuit_mm;       (* Solidified Biscuit Thickness [mm] *)
arrISA_PV[11] := rHotOilMeanTemp_degC;      (* Hot Oil Die Manifold Mean Temp [deg C] *)
arrISA_PV[12] := rWaterMeanTemp_degC;       (* Water Spot-Cool Manifold Mean Temp [deg C] *)
arrISA_PV[13] := rShotRodBackPress_bar;     (* Shot Cylinder Rod Backpressure [bar] *)
arrISA_PV[14] := rPeakShotAccel_G;          (* Peak Fast-Shot Acceleration [G] *)
arrISA_PV[15] := rInnovNorm;                (* 8x8 Kalman Observer Innovation Norm [-] *)
arrISA_PV[16] := rLastCycleTime_s;          (* Shot-to-Shot Production Cycle Time [s] *)

udiAlarmWord_ISA_HH := 0;
udiAlarmWord_ISA_H  := 0;
udiAlarmWord_ISA_L  := 0;
udiAlarmWord_ISA_LL := 0;
bAnyCriticalTrip := FALSE;

(* --- ISA-18.2 Channel 1: Clamping Force [kN] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[1]) AND (NOT arrISA_LL_Active[1]) THEN
    arrISA_Shelved[1] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[1] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[1] >= arrISA_HH_Limit[1] THEN
    arrISA_HH_Timer_ms[1] := arrISA_HH_Timer_ms[1] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[1] >= arrISA_OnDelay_ms[1] THEN
        arrISA_HH_Active[1] := TRUE;
    END_IF;
ELSIF arrISA_PV[1] <= (arrISA_HH_Limit[1] - arrISA_Deadband[1]) THEN
    arrISA_HH_Timer_ms[1] := 0.0;
    arrISA_HH_Active[1] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[1] >= arrISA_H_Limit[1]) AND (NOT arrISA_Shelved[1]) THEN
    arrISA_H_Timer_ms[1] := arrISA_H_Timer_ms[1] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[1] >= arrISA_OnDelay_ms[1] THEN
        arrISA_H_Active[1] := TRUE;
    END_IF;
ELSIF arrISA_PV[1] <= (arrISA_H_Limit[1] - arrISA_Deadband[1]) THEN
    arrISA_H_Timer_ms[1] := 0.0;
    arrISA_H_Active[1] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[1] <= arrISA_L_Limit[1]) AND (NOT arrISA_Shelved[1]) THEN
    arrISA_L_Timer_ms[1] := arrISA_L_Timer_ms[1] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[1] >= arrISA_OnDelay_ms[1] THEN
        arrISA_L_Active[1] := TRUE;
    END_IF;
ELSIF arrISA_PV[1] >= (arrISA_L_Limit[1] + arrISA_Deadband[1]) THEN
    arrISA_L_Timer_ms[1] := 0.0;
    arrISA_L_Active[1] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[1] <= arrISA_LL_Limit[1] THEN
    arrISA_LL_Timer_ms[1] := arrISA_LL_Timer_ms[1] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[1] >= arrISA_OnDelay_ms[1] THEN
        arrISA_LL_Active[1] := TRUE;
    END_IF;
ELSIF arrISA_PV[1] >= (arrISA_LL_Limit[1] + arrISA_Deadband[1]) THEN
    arrISA_LL_Timer_ms[1] := 0.0;
    arrISA_LL_Active[1] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[1] OR arrISA_LL_Active[1] THEN
    arrISA_Priority[1] := 4; (* Critical *)
    IF iPackML_State = 6 THEN bAnyCriticalTrip := TRUE; END_IF;
ELSIF arrISA_H_Active[1] OR arrISA_L_Active[1] THEN
    arrISA_Priority[1] := 3; (* High *)
ELSE
    arrISA_Priority[1] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[1] := TRUE;
ELSIF (NOT arrISA_HH_Active[1]) AND (NOT arrISA_H_Active[1]) AND (NOT arrISA_L_Active[1]) AND (NOT arrISA_LL_Active[1]) THEN
    arrISA_Acked[1] := FALSE;
END_IF;

IF arrISA_HH_Active[1] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00000001; END_IF;
IF arrISA_H_Active[1]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00000001; END_IF;
IF arrISA_L_Active[1]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00000001; END_IF;
IF arrISA_LL_Active[1] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00000001; END_IF;

(* --- ISA-18.2 Channel 2: Tie-Bar Eccentricity [%] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[2]) AND (NOT arrISA_LL_Active[2]) THEN
    arrISA_Shelved[2] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[2] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[2] >= arrISA_HH_Limit[2] THEN
    arrISA_HH_Timer_ms[2] := arrISA_HH_Timer_ms[2] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[2] >= arrISA_OnDelay_ms[2] THEN
        arrISA_HH_Active[2] := TRUE;
    END_IF;
ELSIF arrISA_PV[2] <= (arrISA_HH_Limit[2] - arrISA_Deadband[2]) THEN
    arrISA_HH_Timer_ms[2] := 0.0;
    arrISA_HH_Active[2] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[2] >= arrISA_H_Limit[2]) AND (NOT arrISA_Shelved[2]) THEN
    arrISA_H_Timer_ms[2] := arrISA_H_Timer_ms[2] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[2] >= arrISA_OnDelay_ms[2] THEN
        arrISA_H_Active[2] := TRUE;
    END_IF;
ELSIF arrISA_PV[2] <= (arrISA_H_Limit[2] - arrISA_Deadband[2]) THEN
    arrISA_H_Timer_ms[2] := 0.0;
    arrISA_H_Active[2] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[2] <= arrISA_L_Limit[2]) AND (NOT arrISA_Shelved[2]) THEN
    arrISA_L_Timer_ms[2] := arrISA_L_Timer_ms[2] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[2] >= arrISA_OnDelay_ms[2] THEN
        arrISA_L_Active[2] := TRUE;
    END_IF;
ELSIF arrISA_PV[2] >= (arrISA_L_Limit[2] + arrISA_Deadband[2]) THEN
    arrISA_L_Timer_ms[2] := 0.0;
    arrISA_L_Active[2] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[2] <= arrISA_LL_Limit[2] THEN
    arrISA_LL_Timer_ms[2] := arrISA_LL_Timer_ms[2] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[2] >= arrISA_OnDelay_ms[2] THEN
        arrISA_LL_Active[2] := TRUE;
    END_IF;
ELSIF arrISA_PV[2] >= (arrISA_LL_Limit[2] + arrISA_Deadband[2]) THEN
    arrISA_LL_Timer_ms[2] := 0.0;
    arrISA_LL_Active[2] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[2] OR arrISA_LL_Active[2] THEN
    arrISA_Priority[2] := 4; (* Critical *)
    IF iPackML_State = 6 THEN bAnyCriticalTrip := TRUE; END_IF;
ELSIF arrISA_H_Active[2] OR arrISA_L_Active[2] THEN
    arrISA_Priority[2] := 3; (* High *)
ELSE
    arrISA_Priority[2] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[2] := TRUE;
ELSIF (NOT arrISA_HH_Active[2]) AND (NOT arrISA_H_Active[2]) AND (NOT arrISA_L_Active[2]) AND (NOT arrISA_LL_Active[2]) THEN
    arrISA_Acked[2] := FALSE;
END_IF;

IF arrISA_HH_Active[2] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00000002; END_IF;
IF arrISA_H_Active[2]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00000002; END_IF;
IF arrISA_L_Active[2]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00000002; END_IF;
IF arrISA_LL_Active[2] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00000002; END_IF;

(* --- ISA-18.2 Channel 3: Fast-Shot Velocity [m/s] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[3]) AND (NOT arrISA_LL_Active[3]) THEN
    arrISA_Shelved[3] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[3] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[3] >= arrISA_HH_Limit[3] THEN
    arrISA_HH_Timer_ms[3] := arrISA_HH_Timer_ms[3] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[3] >= arrISA_OnDelay_ms[3] THEN
        arrISA_HH_Active[3] := TRUE;
    END_IF;
ELSIF arrISA_PV[3] <= (arrISA_HH_Limit[3] - arrISA_Deadband[3]) THEN
    arrISA_HH_Timer_ms[3] := 0.0;
    arrISA_HH_Active[3] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[3] >= arrISA_H_Limit[3]) AND (NOT arrISA_Shelved[3]) THEN
    arrISA_H_Timer_ms[3] := arrISA_H_Timer_ms[3] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[3] >= arrISA_OnDelay_ms[3] THEN
        arrISA_H_Active[3] := TRUE;
    END_IF;
ELSIF arrISA_PV[3] <= (arrISA_H_Limit[3] - arrISA_Deadband[3]) THEN
    arrISA_H_Timer_ms[3] := 0.0;
    arrISA_H_Active[3] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[3] <= arrISA_L_Limit[3]) AND (NOT arrISA_Shelved[3]) THEN
    arrISA_L_Timer_ms[3] := arrISA_L_Timer_ms[3] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[3] >= arrISA_OnDelay_ms[3] THEN
        arrISA_L_Active[3] := TRUE;
    END_IF;
ELSIF arrISA_PV[3] >= (arrISA_L_Limit[3] + arrISA_Deadband[3]) THEN
    arrISA_L_Timer_ms[3] := 0.0;
    arrISA_L_Active[3] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[3] <= arrISA_LL_Limit[3] THEN
    arrISA_LL_Timer_ms[3] := arrISA_LL_Timer_ms[3] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[3] >= arrISA_OnDelay_ms[3] THEN
        arrISA_LL_Active[3] := TRUE;
    END_IF;
ELSIF arrISA_PV[3] >= (arrISA_LL_Limit[3] + arrISA_Deadband[3]) THEN
    arrISA_LL_Timer_ms[3] := 0.0;
    arrISA_LL_Active[3] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[3] OR arrISA_LL_Active[3] THEN
    arrISA_Priority[3] := 4; (* Critical *)
ELSIF arrISA_H_Active[3] OR arrISA_L_Active[3] THEN
    arrISA_Priority[3] := 3; (* High *)
ELSE
    arrISA_Priority[3] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[3] := TRUE;
ELSIF (NOT arrISA_HH_Active[3]) AND (NOT arrISA_H_Active[3]) AND (NOT arrISA_L_Active[3]) AND (NOT arrISA_LL_Active[3]) THEN
    arrISA_Acked[3] := FALSE;
END_IF;

IF arrISA_HH_Active[3] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00000004; END_IF;
IF arrISA_H_Active[3]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00000004; END_IF;
IF arrISA_L_Active[3]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00000004; END_IF;
IF arrISA_LL_Active[3] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00000004; END_IF;

(* --- ISA-18.2 Channel 4: Shot Intensifier Press [bar] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[4]) AND (NOT arrISA_LL_Active[4]) THEN
    arrISA_Shelved[4] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[4] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[4] >= arrISA_HH_Limit[4] THEN
    arrISA_HH_Timer_ms[4] := arrISA_HH_Timer_ms[4] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[4] >= arrISA_OnDelay_ms[4] THEN
        arrISA_HH_Active[4] := TRUE;
    END_IF;
ELSIF arrISA_PV[4] <= (arrISA_HH_Limit[4] - arrISA_Deadband[4]) THEN
    arrISA_HH_Timer_ms[4] := 0.0;
    arrISA_HH_Active[4] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[4] >= arrISA_H_Limit[4]) AND (NOT arrISA_Shelved[4]) THEN
    arrISA_H_Timer_ms[4] := arrISA_H_Timer_ms[4] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[4] >= arrISA_OnDelay_ms[4] THEN
        arrISA_H_Active[4] := TRUE;
    END_IF;
ELSIF arrISA_PV[4] <= (arrISA_H_Limit[4] - arrISA_Deadband[4]) THEN
    arrISA_H_Timer_ms[4] := 0.0;
    arrISA_H_Active[4] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[4] <= arrISA_L_Limit[4]) AND (NOT arrISA_Shelved[4]) THEN
    arrISA_L_Timer_ms[4] := arrISA_L_Timer_ms[4] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[4] >= arrISA_OnDelay_ms[4] THEN
        arrISA_L_Active[4] := TRUE;
    END_IF;
ELSIF arrISA_PV[4] >= (arrISA_L_Limit[4] + arrISA_Deadband[4]) THEN
    arrISA_L_Timer_ms[4] := 0.0;
    arrISA_L_Active[4] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[4] <= arrISA_LL_Limit[4] THEN
    arrISA_LL_Timer_ms[4] := arrISA_LL_Timer_ms[4] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[4] >= arrISA_OnDelay_ms[4] THEN
        arrISA_LL_Active[4] := TRUE;
    END_IF;
ELSIF arrISA_PV[4] >= (arrISA_LL_Limit[4] + arrISA_Deadband[4]) THEN
    arrISA_LL_Timer_ms[4] := 0.0;
    arrISA_LL_Active[4] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[4] OR arrISA_LL_Active[4] THEN
    arrISA_Priority[4] := 4; (* Critical *)
    IF iPackML_State = 6 THEN bAnyCriticalTrip := TRUE; END_IF;
ELSIF arrISA_H_Active[4] OR arrISA_L_Active[4] THEN
    arrISA_Priority[4] := 3; (* High *)
ELSE
    arrISA_Priority[4] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[4] := TRUE;
ELSIF (NOT arrISA_HH_Active[4]) AND (NOT arrISA_H_Active[4]) AND (NOT arrISA_L_Active[4]) AND (NOT arrISA_LL_Active[4]) THEN
    arrISA_Acked[4] := FALSE;
END_IF;

IF arrISA_HH_Active[4] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00000008; END_IF;
IF arrISA_H_Active[4]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00000008; END_IF;
IF arrISA_L_Active[4]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00000008; END_IF;
IF arrISA_LL_Active[4] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00000008; END_IF;

(* --- ISA-18.2 Channel 5: Cavity Vacuum Pressure [mbar] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[5]) AND (NOT arrISA_LL_Active[5]) THEN
    arrISA_Shelved[5] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[5] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[5] >= arrISA_HH_Limit[5] THEN
    arrISA_HH_Timer_ms[5] := arrISA_HH_Timer_ms[5] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[5] >= arrISA_OnDelay_ms[5] THEN
        arrISA_HH_Active[5] := TRUE;
    END_IF;
ELSIF arrISA_PV[5] <= (arrISA_HH_Limit[5] - arrISA_Deadband[5]) THEN
    arrISA_HH_Timer_ms[5] := 0.0;
    arrISA_HH_Active[5] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[5] >= arrISA_H_Limit[5]) AND (NOT arrISA_Shelved[5]) THEN
    arrISA_H_Timer_ms[5] := arrISA_H_Timer_ms[5] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[5] >= arrISA_OnDelay_ms[5] THEN
        arrISA_H_Active[5] := TRUE;
    END_IF;
ELSIF arrISA_PV[5] <= (arrISA_H_Limit[5] - arrISA_Deadband[5]) THEN
    arrISA_H_Timer_ms[5] := 0.0;
    arrISA_H_Active[5] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[5] <= arrISA_L_Limit[5]) AND (NOT arrISA_Shelved[5]) THEN
    arrISA_L_Timer_ms[5] := arrISA_L_Timer_ms[5] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[5] >= arrISA_OnDelay_ms[5] THEN
        arrISA_L_Active[5] := TRUE;
    END_IF;
ELSIF arrISA_PV[5] >= (arrISA_L_Limit[5] + arrISA_Deadband[5]) THEN
    arrISA_L_Timer_ms[5] := 0.0;
    arrISA_L_Active[5] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[5] <= arrISA_LL_Limit[5] THEN
    arrISA_LL_Timer_ms[5] := arrISA_LL_Timer_ms[5] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[5] >= arrISA_OnDelay_ms[5] THEN
        arrISA_LL_Active[5] := TRUE;
    END_IF;
ELSIF arrISA_PV[5] >= (arrISA_LL_Limit[5] + arrISA_Deadband[5]) THEN
    arrISA_LL_Timer_ms[5] := 0.0;
    arrISA_LL_Active[5] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[5] OR arrISA_LL_Active[5] THEN
    arrISA_Priority[5] := 4; (* Critical *)
ELSIF arrISA_H_Active[5] OR arrISA_L_Active[5] THEN
    arrISA_Priority[5] := 3; (* High *)
ELSE
    arrISA_Priority[5] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[5] := TRUE;
ELSIF (NOT arrISA_HH_Active[5]) AND (NOT arrISA_H_Active[5]) AND (NOT arrISA_L_Active[5]) AND (NOT arrISA_LL_Active[5]) THEN
    arrISA_Acked[5] := FALSE;
END_IF;

IF arrISA_HH_Active[5] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00000010; END_IF;
IF arrISA_H_Active[5]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00000010; END_IF;
IF arrISA_L_Active[5]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00000010; END_IF;
IF arrISA_LL_Active[5] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00000010; END_IF;

(* --- ISA-18.2 Channel 6: Accumulator N2 Press [bar] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[6]) AND (NOT arrISA_LL_Active[6]) THEN
    arrISA_Shelved[6] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[6] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[6] >= arrISA_HH_Limit[6] THEN
    arrISA_HH_Timer_ms[6] := arrISA_HH_Timer_ms[6] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[6] >= arrISA_OnDelay_ms[6] THEN
        arrISA_HH_Active[6] := TRUE;
    END_IF;
ELSIF arrISA_PV[6] <= (arrISA_HH_Limit[6] - arrISA_Deadband[6]) THEN
    arrISA_HH_Timer_ms[6] := 0.0;
    arrISA_HH_Active[6] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[6] >= arrISA_H_Limit[6]) AND (NOT arrISA_Shelved[6]) THEN
    arrISA_H_Timer_ms[6] := arrISA_H_Timer_ms[6] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[6] >= arrISA_OnDelay_ms[6] THEN
        arrISA_H_Active[6] := TRUE;
    END_IF;
ELSIF arrISA_PV[6] <= (arrISA_H_Limit[6] - arrISA_Deadband[6]) THEN
    arrISA_H_Timer_ms[6] := 0.0;
    arrISA_H_Active[6] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[6] <= arrISA_L_Limit[6]) AND (NOT arrISA_Shelved[6]) THEN
    arrISA_L_Timer_ms[6] := arrISA_L_Timer_ms[6] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[6] >= arrISA_OnDelay_ms[6] THEN
        arrISA_L_Active[6] := TRUE;
    END_IF;
ELSIF arrISA_PV[6] >= (arrISA_L_Limit[6] + arrISA_Deadband[6]) THEN
    arrISA_L_Timer_ms[6] := 0.0;
    arrISA_L_Active[6] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[6] <= arrISA_LL_Limit[6] THEN
    arrISA_LL_Timer_ms[6] := arrISA_LL_Timer_ms[6] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[6] >= arrISA_OnDelay_ms[6] THEN
        arrISA_LL_Active[6] := TRUE;
    END_IF;
ELSIF arrISA_PV[6] >= (arrISA_LL_Limit[6] + arrISA_Deadband[6]) THEN
    arrISA_LL_Timer_ms[6] := 0.0;
    arrISA_LL_Active[6] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[6] OR arrISA_LL_Active[6] THEN
    arrISA_Priority[6] := 4; (* Critical *)
    IF iPackML_State = 6 THEN bAnyCriticalTrip := TRUE; END_IF;
ELSIF arrISA_H_Active[6] OR arrISA_L_Active[6] THEN
    arrISA_Priority[6] := 3; (* High *)
ELSE
    arrISA_Priority[6] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[6] := TRUE;
ELSIF (NOT arrISA_HH_Active[6]) AND (NOT arrISA_H_Active[6]) AND (NOT arrISA_L_Active[6]) AND (NOT arrISA_LL_Active[6]) THEN
    arrISA_Acked[6] := FALSE;
END_IF;

IF arrISA_HH_Active[6] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00000020; END_IF;
IF arrISA_H_Active[6]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00000020; END_IF;
IF arrISA_L_Active[6]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00000020; END_IF;
IF arrISA_LL_Active[6] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00000020; END_IF;

(* --- ISA-18.2 Channel 7: Aluminum Melt Temp [deg C] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[7]) AND (NOT arrISA_LL_Active[7]) THEN
    arrISA_Shelved[7] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[7] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[7] >= arrISA_HH_Limit[7] THEN
    arrISA_HH_Timer_ms[7] := arrISA_HH_Timer_ms[7] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[7] >= arrISA_OnDelay_ms[7] THEN
        arrISA_HH_Active[7] := TRUE;
    END_IF;
ELSIF arrISA_PV[7] <= (arrISA_HH_Limit[7] - arrISA_Deadband[7]) THEN
    arrISA_HH_Timer_ms[7] := 0.0;
    arrISA_HH_Active[7] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[7] >= arrISA_H_Limit[7]) AND (NOT arrISA_Shelved[7]) THEN
    arrISA_H_Timer_ms[7] := arrISA_H_Timer_ms[7] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[7] >= arrISA_OnDelay_ms[7] THEN
        arrISA_H_Active[7] := TRUE;
    END_IF;
ELSIF arrISA_PV[7] <= (arrISA_H_Limit[7] - arrISA_Deadband[7]) THEN
    arrISA_H_Timer_ms[7] := 0.0;
    arrISA_H_Active[7] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[7] <= arrISA_L_Limit[7]) AND (NOT arrISA_Shelved[7]) THEN
    arrISA_L_Timer_ms[7] := arrISA_L_Timer_ms[7] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[7] >= arrISA_OnDelay_ms[7] THEN
        arrISA_L_Active[7] := TRUE;
    END_IF;
ELSIF arrISA_PV[7] >= (arrISA_L_Limit[7] + arrISA_Deadband[7]) THEN
    arrISA_L_Timer_ms[7] := 0.0;
    arrISA_L_Active[7] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[7] <= arrISA_LL_Limit[7] THEN
    arrISA_LL_Timer_ms[7] := arrISA_LL_Timer_ms[7] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[7] >= arrISA_OnDelay_ms[7] THEN
        arrISA_LL_Active[7] := TRUE;
    END_IF;
ELSIF arrISA_PV[7] >= (arrISA_LL_Limit[7] + arrISA_Deadband[7]) THEN
    arrISA_LL_Timer_ms[7] := 0.0;
    arrISA_LL_Active[7] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[7] OR arrISA_LL_Active[7] THEN
    arrISA_Priority[7] := 4; (* Critical *)
ELSIF arrISA_H_Active[7] OR arrISA_L_Active[7] THEN
    arrISA_Priority[7] := 3; (* High *)
ELSE
    arrISA_Priority[7] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[7] := TRUE;
ELSIF (NOT arrISA_HH_Active[7]) AND (NOT arrISA_H_Active[7]) AND (NOT arrISA_L_Active[7]) AND (NOT arrISA_LL_Active[7]) THEN
    arrISA_Acked[7] := FALSE;
END_IF;

IF arrISA_HH_Active[7] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00000040; END_IF;
IF arrISA_H_Active[7]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00000040; END_IF;
IF arrISA_L_Active[7]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00000040; END_IF;
IF arrISA_LL_Active[7] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00000040; END_IF;

(* --- ISA-18.2 Channel 8: Hydraulic Oil Temp [deg C] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[8]) AND (NOT arrISA_LL_Active[8]) THEN
    arrISA_Shelved[8] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[8] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[8] >= arrISA_HH_Limit[8] THEN
    arrISA_HH_Timer_ms[8] := arrISA_HH_Timer_ms[8] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[8] >= arrISA_OnDelay_ms[8] THEN
        arrISA_HH_Active[8] := TRUE;
    END_IF;
ELSIF arrISA_PV[8] <= (arrISA_HH_Limit[8] - arrISA_Deadband[8]) THEN
    arrISA_HH_Timer_ms[8] := 0.0;
    arrISA_HH_Active[8] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[8] >= arrISA_H_Limit[8]) AND (NOT arrISA_Shelved[8]) THEN
    arrISA_H_Timer_ms[8] := arrISA_H_Timer_ms[8] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[8] >= arrISA_OnDelay_ms[8] THEN
        arrISA_H_Active[8] := TRUE;
    END_IF;
ELSIF arrISA_PV[8] <= (arrISA_H_Limit[8] - arrISA_Deadband[8]) THEN
    arrISA_H_Timer_ms[8] := 0.0;
    arrISA_H_Active[8] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[8] <= arrISA_L_Limit[8]) AND (NOT arrISA_Shelved[8]) THEN
    arrISA_L_Timer_ms[8] := arrISA_L_Timer_ms[8] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[8] >= arrISA_OnDelay_ms[8] THEN
        arrISA_L_Active[8] := TRUE;
    END_IF;
ELSIF arrISA_PV[8] >= (arrISA_L_Limit[8] + arrISA_Deadband[8]) THEN
    arrISA_L_Timer_ms[8] := 0.0;
    arrISA_L_Active[8] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[8] <= arrISA_LL_Limit[8] THEN
    arrISA_LL_Timer_ms[8] := arrISA_LL_Timer_ms[8] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[8] >= arrISA_OnDelay_ms[8] THEN
        arrISA_LL_Active[8] := TRUE;
    END_IF;
ELSIF arrISA_PV[8] >= (arrISA_LL_Limit[8] + arrISA_Deadband[8]) THEN
    arrISA_LL_Timer_ms[8] := 0.0;
    arrISA_LL_Active[8] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[8] OR arrISA_LL_Active[8] THEN
    arrISA_Priority[8] := 4; (* Critical *)
    IF iPackML_State = 6 THEN bAnyCriticalTrip := TRUE; END_IF;
ELSIF arrISA_H_Active[8] OR arrISA_L_Active[8] THEN
    arrISA_Priority[8] := 3; (* High *)
ELSE
    arrISA_Priority[8] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[8] := TRUE;
ELSIF (NOT arrISA_HH_Active[8]) AND (NOT arrISA_H_Active[8]) AND (NOT arrISA_L_Active[8]) AND (NOT arrISA_LL_Active[8]) THEN
    arrISA_Acked[8] := FALSE;
END_IF;

IF arrISA_HH_Active[8] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00000080; END_IF;
IF arrISA_H_Active[8]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00000080; END_IF;
IF arrISA_L_Active[8]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00000080; END_IF;
IF arrISA_LL_Active[8] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00000080; END_IF;

(* --- ISA-18.2 Channel 9: HPU Main Line Press [bar] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[9]) AND (NOT arrISA_LL_Active[9]) THEN
    arrISA_Shelved[9] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[9] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[9] >= arrISA_HH_Limit[9] THEN
    arrISA_HH_Timer_ms[9] := arrISA_HH_Timer_ms[9] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[9] >= arrISA_OnDelay_ms[9] THEN
        arrISA_HH_Active[9] := TRUE;
    END_IF;
ELSIF arrISA_PV[9] <= (arrISA_HH_Limit[9] - arrISA_Deadband[9]) THEN
    arrISA_HH_Timer_ms[9] := 0.0;
    arrISA_HH_Active[9] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[9] >= arrISA_H_Limit[9]) AND (NOT arrISA_Shelved[9]) THEN
    arrISA_H_Timer_ms[9] := arrISA_H_Timer_ms[9] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[9] >= arrISA_OnDelay_ms[9] THEN
        arrISA_H_Active[9] := TRUE;
    END_IF;
ELSIF arrISA_PV[9] <= (arrISA_H_Limit[9] - arrISA_Deadband[9]) THEN
    arrISA_H_Timer_ms[9] := 0.0;
    arrISA_H_Active[9] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[9] <= arrISA_L_Limit[9]) AND (NOT arrISA_Shelved[9]) THEN
    arrISA_L_Timer_ms[9] := arrISA_L_Timer_ms[9] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[9] >= arrISA_OnDelay_ms[9] THEN
        arrISA_L_Active[9] := TRUE;
    END_IF;
ELSIF arrISA_PV[9] >= (arrISA_L_Limit[9] + arrISA_Deadband[9]) THEN
    arrISA_L_Timer_ms[9] := 0.0;
    arrISA_L_Active[9] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[9] <= arrISA_LL_Limit[9] THEN
    arrISA_LL_Timer_ms[9] := arrISA_LL_Timer_ms[9] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[9] >= arrISA_OnDelay_ms[9] THEN
        arrISA_LL_Active[9] := TRUE;
    END_IF;
ELSIF arrISA_PV[9] >= (arrISA_LL_Limit[9] + arrISA_Deadband[9]) THEN
    arrISA_LL_Timer_ms[9] := 0.0;
    arrISA_LL_Active[9] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[9] OR arrISA_LL_Active[9] THEN
    arrISA_Priority[9] := 4; (* Critical *)
    IF iPackML_State = 6 THEN bAnyCriticalTrip := TRUE; END_IF;
ELSIF arrISA_H_Active[9] OR arrISA_L_Active[9] THEN
    arrISA_Priority[9] := 3; (* High *)
ELSE
    arrISA_Priority[9] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[9] := TRUE;
ELSIF (NOT arrISA_HH_Active[9]) AND (NOT arrISA_H_Active[9]) AND (NOT arrISA_L_Active[9]) AND (NOT arrISA_LL_Active[9]) THEN
    arrISA_Acked[9] := FALSE;
END_IF;

IF arrISA_HH_Active[9] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00000100; END_IF;
IF arrISA_H_Active[9]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00000100; END_IF;
IF arrISA_L_Active[9]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00000100; END_IF;
IF arrISA_LL_Active[9] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00000100; END_IF;

(* --- ISA-18.2 Channel 10: Biscuit Thickness [mm] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[10]) AND (NOT arrISA_LL_Active[10]) THEN
    arrISA_Shelved[10] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[10] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[10] >= arrISA_HH_Limit[10] THEN
    arrISA_HH_Timer_ms[10] := arrISA_HH_Timer_ms[10] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[10] >= arrISA_OnDelay_ms[10] THEN
        arrISA_HH_Active[10] := TRUE;
    END_IF;
ELSIF arrISA_PV[10] <= (arrISA_HH_Limit[10] - arrISA_Deadband[10]) THEN
    arrISA_HH_Timer_ms[10] := 0.0;
    arrISA_HH_Active[10] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[10] >= arrISA_H_Limit[10]) AND (NOT arrISA_Shelved[10]) THEN
    arrISA_H_Timer_ms[10] := arrISA_H_Timer_ms[10] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[10] >= arrISA_OnDelay_ms[10] THEN
        arrISA_H_Active[10] := TRUE;
    END_IF;
ELSIF arrISA_PV[10] <= (arrISA_H_Limit[10] - arrISA_Deadband[10]) THEN
    arrISA_H_Timer_ms[10] := 0.0;
    arrISA_H_Active[10] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[10] <= arrISA_L_Limit[10]) AND (NOT arrISA_Shelved[10]) THEN
    arrISA_L_Timer_ms[10] := arrISA_L_Timer_ms[10] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[10] >= arrISA_OnDelay_ms[10] THEN
        arrISA_L_Active[10] := TRUE;
    END_IF;
ELSIF arrISA_PV[10] >= (arrISA_L_Limit[10] + arrISA_Deadband[10]) THEN
    arrISA_L_Timer_ms[10] := 0.0;
    arrISA_L_Active[10] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[10] <= arrISA_LL_Limit[10] THEN
    arrISA_LL_Timer_ms[10] := arrISA_LL_Timer_ms[10] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[10] >= arrISA_OnDelay_ms[10] THEN
        arrISA_LL_Active[10] := TRUE;
    END_IF;
ELSIF arrISA_PV[10] >= (arrISA_LL_Limit[10] + arrISA_Deadband[10]) THEN
    arrISA_LL_Timer_ms[10] := 0.0;
    arrISA_LL_Active[10] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[10] OR arrISA_LL_Active[10] THEN
    arrISA_Priority[10] := 4; (* Critical *)
ELSIF arrISA_H_Active[10] OR arrISA_L_Active[10] THEN
    arrISA_Priority[10] := 3; (* High *)
ELSE
    arrISA_Priority[10] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[10] := TRUE;
ELSIF (NOT arrISA_HH_Active[10]) AND (NOT arrISA_H_Active[10]) AND (NOT arrISA_L_Active[10]) AND (NOT arrISA_LL_Active[10]) THEN
    arrISA_Acked[10] := FALSE;
END_IF;

IF arrISA_HH_Active[10] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00000200; END_IF;
IF arrISA_H_Active[10]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00000200; END_IF;
IF arrISA_L_Active[10]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00000200; END_IF;
IF arrISA_LL_Active[10] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00000200; END_IF;

(* --- ISA-18.2 Channel 11: Hot Oil Manifold Mean [deg C] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[11]) AND (NOT arrISA_LL_Active[11]) THEN
    arrISA_Shelved[11] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[11] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[11] >= arrISA_HH_Limit[11] THEN
    arrISA_HH_Timer_ms[11] := arrISA_HH_Timer_ms[11] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[11] >= arrISA_OnDelay_ms[11] THEN
        arrISA_HH_Active[11] := TRUE;
    END_IF;
ELSIF arrISA_PV[11] <= (arrISA_HH_Limit[11] - arrISA_Deadband[11]) THEN
    arrISA_HH_Timer_ms[11] := 0.0;
    arrISA_HH_Active[11] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[11] >= arrISA_H_Limit[11]) AND (NOT arrISA_Shelved[11]) THEN
    arrISA_H_Timer_ms[11] := arrISA_H_Timer_ms[11] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[11] >= arrISA_OnDelay_ms[11] THEN
        arrISA_H_Active[11] := TRUE;
    END_IF;
ELSIF arrISA_PV[11] <= (arrISA_H_Limit[11] - arrISA_Deadband[11]) THEN
    arrISA_H_Timer_ms[11] := 0.0;
    arrISA_H_Active[11] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[11] <= arrISA_L_Limit[11]) AND (NOT arrISA_Shelved[11]) THEN
    arrISA_L_Timer_ms[11] := arrISA_L_Timer_ms[11] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[11] >= arrISA_OnDelay_ms[11] THEN
        arrISA_L_Active[11] := TRUE;
    END_IF;
ELSIF arrISA_PV[11] >= (arrISA_L_Limit[11] + arrISA_Deadband[11]) THEN
    arrISA_L_Timer_ms[11] := 0.0;
    arrISA_L_Active[11] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[11] <= arrISA_LL_Limit[11] THEN
    arrISA_LL_Timer_ms[11] := arrISA_LL_Timer_ms[11] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[11] >= arrISA_OnDelay_ms[11] THEN
        arrISA_LL_Active[11] := TRUE;
    END_IF;
ELSIF arrISA_PV[11] >= (arrISA_LL_Limit[11] + arrISA_Deadband[11]) THEN
    arrISA_LL_Timer_ms[11] := 0.0;
    arrISA_LL_Active[11] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[11] OR arrISA_LL_Active[11] THEN
    arrISA_Priority[11] := 4; (* Critical *)
ELSIF arrISA_H_Active[11] OR arrISA_L_Active[11] THEN
    arrISA_Priority[11] := 3; (* High *)
ELSE
    arrISA_Priority[11] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[11] := TRUE;
ELSIF (NOT arrISA_HH_Active[11]) AND (NOT arrISA_H_Active[11]) AND (NOT arrISA_L_Active[11]) AND (NOT arrISA_LL_Active[11]) THEN
    arrISA_Acked[11] := FALSE;
END_IF;

IF arrISA_HH_Active[11] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00000400; END_IF;
IF arrISA_H_Active[11]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00000400; END_IF;
IF arrISA_L_Active[11]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00000400; END_IF;
IF arrISA_LL_Active[11] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00000400; END_IF;

(* --- ISA-18.2 Channel 12: Water Manifold Mean [deg C] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[12]) AND (NOT arrISA_LL_Active[12]) THEN
    arrISA_Shelved[12] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[12] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[12] >= arrISA_HH_Limit[12] THEN
    arrISA_HH_Timer_ms[12] := arrISA_HH_Timer_ms[12] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[12] >= arrISA_OnDelay_ms[12] THEN
        arrISA_HH_Active[12] := TRUE;
    END_IF;
ELSIF arrISA_PV[12] <= (arrISA_HH_Limit[12] - arrISA_Deadband[12]) THEN
    arrISA_HH_Timer_ms[12] := 0.0;
    arrISA_HH_Active[12] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[12] >= arrISA_H_Limit[12]) AND (NOT arrISA_Shelved[12]) THEN
    arrISA_H_Timer_ms[12] := arrISA_H_Timer_ms[12] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[12] >= arrISA_OnDelay_ms[12] THEN
        arrISA_H_Active[12] := TRUE;
    END_IF;
ELSIF arrISA_PV[12] <= (arrISA_H_Limit[12] - arrISA_Deadband[12]) THEN
    arrISA_H_Timer_ms[12] := 0.0;
    arrISA_H_Active[12] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[12] <= arrISA_L_Limit[12]) AND (NOT arrISA_Shelved[12]) THEN
    arrISA_L_Timer_ms[12] := arrISA_L_Timer_ms[12] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[12] >= arrISA_OnDelay_ms[12] THEN
        arrISA_L_Active[12] := TRUE;
    END_IF;
ELSIF arrISA_PV[12] >= (arrISA_L_Limit[12] + arrISA_Deadband[12]) THEN
    arrISA_L_Timer_ms[12] := 0.0;
    arrISA_L_Active[12] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[12] <= arrISA_LL_Limit[12] THEN
    arrISA_LL_Timer_ms[12] := arrISA_LL_Timer_ms[12] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[12] >= arrISA_OnDelay_ms[12] THEN
        arrISA_LL_Active[12] := TRUE;
    END_IF;
ELSIF arrISA_PV[12] >= (arrISA_LL_Limit[12] + arrISA_Deadband[12]) THEN
    arrISA_LL_Timer_ms[12] := 0.0;
    arrISA_LL_Active[12] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[12] OR arrISA_LL_Active[12] THEN
    arrISA_Priority[12] := 4; (* Critical *)
ELSIF arrISA_H_Active[12] OR arrISA_L_Active[12] THEN
    arrISA_Priority[12] := 3; (* High *)
ELSE
    arrISA_Priority[12] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[12] := TRUE;
ELSIF (NOT arrISA_HH_Active[12]) AND (NOT arrISA_H_Active[12]) AND (NOT arrISA_L_Active[12]) AND (NOT arrISA_LL_Active[12]) THEN
    arrISA_Acked[12] := FALSE;
END_IF;

IF arrISA_HH_Active[12] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00000800; END_IF;
IF arrISA_H_Active[12]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00000800; END_IF;
IF arrISA_L_Active[12]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00000800; END_IF;
IF arrISA_LL_Active[12] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00000800; END_IF;

(* --- ISA-18.2 Channel 13: Shot Rod Back Pressure [bar] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[13]) AND (NOT arrISA_LL_Active[13]) THEN
    arrISA_Shelved[13] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[13] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[13] >= arrISA_HH_Limit[13] THEN
    arrISA_HH_Timer_ms[13] := arrISA_HH_Timer_ms[13] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[13] >= arrISA_OnDelay_ms[13] THEN
        arrISA_HH_Active[13] := TRUE;
    END_IF;
ELSIF arrISA_PV[13] <= (arrISA_HH_Limit[13] - arrISA_Deadband[13]) THEN
    arrISA_HH_Timer_ms[13] := 0.0;
    arrISA_HH_Active[13] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[13] >= arrISA_H_Limit[13]) AND (NOT arrISA_Shelved[13]) THEN
    arrISA_H_Timer_ms[13] := arrISA_H_Timer_ms[13] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[13] >= arrISA_OnDelay_ms[13] THEN
        arrISA_H_Active[13] := TRUE;
    END_IF;
ELSIF arrISA_PV[13] <= (arrISA_H_Limit[13] - arrISA_Deadband[13]) THEN
    arrISA_H_Timer_ms[13] := 0.0;
    arrISA_H_Active[13] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[13] <= arrISA_L_Limit[13]) AND (NOT arrISA_Shelved[13]) THEN
    arrISA_L_Timer_ms[13] := arrISA_L_Timer_ms[13] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[13] >= arrISA_OnDelay_ms[13] THEN
        arrISA_L_Active[13] := TRUE;
    END_IF;
ELSIF arrISA_PV[13] >= (arrISA_L_Limit[13] + arrISA_Deadband[13]) THEN
    arrISA_L_Timer_ms[13] := 0.0;
    arrISA_L_Active[13] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[13] <= arrISA_LL_Limit[13] THEN
    arrISA_LL_Timer_ms[13] := arrISA_LL_Timer_ms[13] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[13] >= arrISA_OnDelay_ms[13] THEN
        arrISA_LL_Active[13] := TRUE;
    END_IF;
ELSIF arrISA_PV[13] >= (arrISA_LL_Limit[13] + arrISA_Deadband[13]) THEN
    arrISA_LL_Timer_ms[13] := 0.0;
    arrISA_LL_Active[13] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[13] OR arrISA_LL_Active[13] THEN
    arrISA_Priority[13] := 4; (* Critical *)
    IF iPackML_State = 6 THEN bAnyCriticalTrip := TRUE; END_IF;
ELSIF arrISA_H_Active[13] OR arrISA_L_Active[13] THEN
    arrISA_Priority[13] := 3; (* High *)
ELSE
    arrISA_Priority[13] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[13] := TRUE;
ELSIF (NOT arrISA_HH_Active[13]) AND (NOT arrISA_H_Active[13]) AND (NOT arrISA_L_Active[13]) AND (NOT arrISA_LL_Active[13]) THEN
    arrISA_Acked[13] := FALSE;
END_IF;

IF arrISA_HH_Active[13] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00001000; END_IF;
IF arrISA_H_Active[13]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00001000; END_IF;
IF arrISA_L_Active[13]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00001000; END_IF;
IF arrISA_LL_Active[13] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00001000; END_IF;

(* --- ISA-18.2 Channel 14: Peak Shot Acceleration [G] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[14]) AND (NOT arrISA_LL_Active[14]) THEN
    arrISA_Shelved[14] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[14] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[14] >= arrISA_HH_Limit[14] THEN
    arrISA_HH_Timer_ms[14] := arrISA_HH_Timer_ms[14] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[14] >= arrISA_OnDelay_ms[14] THEN
        arrISA_HH_Active[14] := TRUE;
    END_IF;
ELSIF arrISA_PV[14] <= (arrISA_HH_Limit[14] - arrISA_Deadband[14]) THEN
    arrISA_HH_Timer_ms[14] := 0.0;
    arrISA_HH_Active[14] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[14] >= arrISA_H_Limit[14]) AND (NOT arrISA_Shelved[14]) THEN
    arrISA_H_Timer_ms[14] := arrISA_H_Timer_ms[14] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[14] >= arrISA_OnDelay_ms[14] THEN
        arrISA_H_Active[14] := TRUE;
    END_IF;
ELSIF arrISA_PV[14] <= (arrISA_H_Limit[14] - arrISA_Deadband[14]) THEN
    arrISA_H_Timer_ms[14] := 0.0;
    arrISA_H_Active[14] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[14] <= arrISA_L_Limit[14]) AND (NOT arrISA_Shelved[14]) THEN
    arrISA_L_Timer_ms[14] := arrISA_L_Timer_ms[14] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[14] >= arrISA_OnDelay_ms[14] THEN
        arrISA_L_Active[14] := TRUE;
    END_IF;
ELSIF arrISA_PV[14] >= (arrISA_L_Limit[14] + arrISA_Deadband[14]) THEN
    arrISA_L_Timer_ms[14] := 0.0;
    arrISA_L_Active[14] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[14] <= arrISA_LL_Limit[14] THEN
    arrISA_LL_Timer_ms[14] := arrISA_LL_Timer_ms[14] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[14] >= arrISA_OnDelay_ms[14] THEN
        arrISA_LL_Active[14] := TRUE;
    END_IF;
ELSIF arrISA_PV[14] >= (arrISA_LL_Limit[14] + arrISA_Deadband[14]) THEN
    arrISA_LL_Timer_ms[14] := 0.0;
    arrISA_LL_Active[14] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[14] OR arrISA_LL_Active[14] THEN
    arrISA_Priority[14] := 4; (* Critical *)
ELSIF arrISA_H_Active[14] OR arrISA_L_Active[14] THEN
    arrISA_Priority[14] := 3; (* High *)
ELSE
    arrISA_Priority[14] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[14] := TRUE;
ELSIF (NOT arrISA_HH_Active[14]) AND (NOT arrISA_H_Active[14]) AND (NOT arrISA_L_Active[14]) AND (NOT arrISA_LL_Active[14]) THEN
    arrISA_Acked[14] := FALSE;
END_IF;

IF arrISA_HH_Active[14] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00002000; END_IF;
IF arrISA_H_Active[14]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00002000; END_IF;
IF arrISA_L_Active[14]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00002000; END_IF;
IF arrISA_LL_Active[14] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00002000; END_IF;

(* --- ISA-18.2 Channel 15: Observer Innovation Norm [-] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[15]) AND (NOT arrISA_LL_Active[15]) THEN
    arrISA_Shelved[15] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[15] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[15] >= arrISA_HH_Limit[15] THEN
    arrISA_HH_Timer_ms[15] := arrISA_HH_Timer_ms[15] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[15] >= arrISA_OnDelay_ms[15] THEN
        arrISA_HH_Active[15] := TRUE;
    END_IF;
ELSIF arrISA_PV[15] <= (arrISA_HH_Limit[15] - arrISA_Deadband[15]) THEN
    arrISA_HH_Timer_ms[15] := 0.0;
    arrISA_HH_Active[15] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[15] >= arrISA_H_Limit[15]) AND (NOT arrISA_Shelved[15]) THEN
    arrISA_H_Timer_ms[15] := arrISA_H_Timer_ms[15] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[15] >= arrISA_OnDelay_ms[15] THEN
        arrISA_H_Active[15] := TRUE;
    END_IF;
ELSIF arrISA_PV[15] <= (arrISA_H_Limit[15] - arrISA_Deadband[15]) THEN
    arrISA_H_Timer_ms[15] := 0.0;
    arrISA_H_Active[15] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[15] <= arrISA_L_Limit[15]) AND (NOT arrISA_Shelved[15]) THEN
    arrISA_L_Timer_ms[15] := arrISA_L_Timer_ms[15] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[15] >= arrISA_OnDelay_ms[15] THEN
        arrISA_L_Active[15] := TRUE;
    END_IF;
ELSIF arrISA_PV[15] >= (arrISA_L_Limit[15] + arrISA_Deadband[15]) THEN
    arrISA_L_Timer_ms[15] := 0.0;
    arrISA_L_Active[15] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[15] <= arrISA_LL_Limit[15] THEN
    arrISA_LL_Timer_ms[15] := arrISA_LL_Timer_ms[15] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[15] >= arrISA_OnDelay_ms[15] THEN
        arrISA_LL_Active[15] := TRUE;
    END_IF;
ELSIF arrISA_PV[15] >= (arrISA_LL_Limit[15] + arrISA_Deadband[15]) THEN
    arrISA_LL_Timer_ms[15] := 0.0;
    arrISA_LL_Active[15] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[15] OR arrISA_LL_Active[15] THEN
    arrISA_Priority[15] := 4; (* Critical *)
ELSIF arrISA_H_Active[15] OR arrISA_L_Active[15] THEN
    arrISA_Priority[15] := 3; (* High *)
ELSE
    arrISA_Priority[15] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[15] := TRUE;
ELSIF (NOT arrISA_HH_Active[15]) AND (NOT arrISA_H_Active[15]) AND (NOT arrISA_L_Active[15]) AND (NOT arrISA_LL_Active[15]) THEN
    arrISA_Acked[15] := FALSE;
END_IF;

IF arrISA_HH_Active[15] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00004000; END_IF;
IF arrISA_H_Active[15]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00004000; END_IF;
IF arrISA_L_Active[15]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00004000; END_IF;
IF arrISA_LL_Active[15] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00004000; END_IF;

(* --- ISA-18.2 Channel 16: Shot-to-Shot Cycle Time [s] --- *)
IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[16]) AND (NOT arrISA_LL_Active[16]) THEN
    arrISA_Shelved[16] := TRUE;
ELSIF NOT bAlarmShelveCmd THEN
    arrISA_Shelved[16] := FALSE;
END_IF;

(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[16] >= arrISA_HH_Limit[16] THEN
    arrISA_HH_Timer_ms[16] := arrISA_HH_Timer_ms[16] + rCycleTime_ms;
    IF arrISA_HH_Timer_ms[16] >= arrISA_OnDelay_ms[16] THEN
        arrISA_HH_Active[16] := TRUE;
    END_IF;
ELSIF arrISA_PV[16] <= (arrISA_HH_Limit[16] - arrISA_Deadband[16]) THEN
    arrISA_HH_Timer_ms[16] := 0.0;
    arrISA_HH_Active[16] := FALSE;
END_IF;

(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[16] >= arrISA_H_Limit[16]) AND (NOT arrISA_Shelved[16]) THEN
    arrISA_H_Timer_ms[16] := arrISA_H_Timer_ms[16] + rCycleTime_ms;
    IF arrISA_H_Timer_ms[16] >= arrISA_OnDelay_ms[16] THEN
        arrISA_H_Active[16] := TRUE;
    END_IF;
ELSIF arrISA_PV[16] <= (arrISA_H_Limit[16] - arrISA_Deadband[16]) THEN
    arrISA_H_Timer_ms[16] := 0.0;
    arrISA_H_Active[16] := FALSE;
END_IF;

(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)
IF (arrISA_PV[16] <= arrISA_L_Limit[16]) AND (NOT arrISA_Shelved[16]) THEN
    arrISA_L_Timer_ms[16] := arrISA_L_Timer_ms[16] + rCycleTime_ms;
    IF arrISA_L_Timer_ms[16] >= arrISA_OnDelay_ms[16] THEN
        arrISA_L_Active[16] := TRUE;
    END_IF;
ELSIF arrISA_PV[16] >= (arrISA_L_Limit[16] + arrISA_Deadband[16]) THEN
    arrISA_L_Timer_ms[16] := 0.0;
    arrISA_L_Active[16] := FALSE;
END_IF;

(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)
IF arrISA_PV[16] <= arrISA_LL_Limit[16] THEN
    arrISA_LL_Timer_ms[16] := arrISA_LL_Timer_ms[16] + rCycleTime_ms;
    IF arrISA_LL_Timer_ms[16] >= arrISA_OnDelay_ms[16] THEN
        arrISA_LL_Active[16] := TRUE;
    END_IF;
ELSIF arrISA_PV[16] >= (arrISA_LL_Limit[16] + arrISA_Deadband[16]) THEN
    arrISA_LL_Timer_ms[16] := 0.0;
    arrISA_LL_Active[16] := FALSE;
END_IF;

(* Dynamic Priority Escalation & Acknowledgement State *)
IF arrISA_HH_Active[16] OR arrISA_LL_Active[16] THEN
    arrISA_Priority[16] := 4; (* Critical *)
ELSIF arrISA_H_Active[16] OR arrISA_L_Active[16] THEN
    arrISA_Priority[16] := 3; (* High *)
ELSE
    arrISA_Priority[16] := 1; (* Normal / Diagnostic *)
END_IF;

IF bAlarmAckGlobal THEN
    arrISA_Acked[16] := TRUE;
ELSIF (NOT arrISA_HH_Active[16]) AND (NOT arrISA_H_Active[16]) AND (NOT arrISA_L_Active[16]) AND (NOT arrISA_LL_Active[16]) THEN
    arrISA_Acked[16] := FALSE;
END_IF;

IF arrISA_HH_Active[16] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR 16#00008000; END_IF;
IF arrISA_H_Active[16]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR 16#00008000; END_IF;
IF arrISA_L_Active[16]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR 16#00008000; END_IF;
IF arrISA_LL_Active[16] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR 16#00008000; END_IF;

(* Step 5.2: Bit-Pack 24-Zone Die Thermal Fault Register *)
udiThermalZoneAlarmWord := 0;
IF arrZoneFaultFlag[1] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00000001; END_IF;
IF arrZoneFaultFlag[2] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00000002; END_IF;
IF arrZoneFaultFlag[3] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00000004; END_IF;
IF arrZoneFaultFlag[4] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00000008; END_IF;
IF arrZoneFaultFlag[5] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00000010; END_IF;
IF arrZoneFaultFlag[6] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00000020; END_IF;
IF arrZoneFaultFlag[7] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00000040; END_IF;
IF arrZoneFaultFlag[8] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00000080; END_IF;
IF arrZoneFaultFlag[9] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00000100; END_IF;
IF arrZoneFaultFlag[10] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00000200; END_IF;
IF arrZoneFaultFlag[11] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00000400; END_IF;
IF arrZoneFaultFlag[12] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00000800; END_IF;
IF arrZoneFaultFlag[13] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00001000; END_IF;
IF arrZoneFaultFlag[14] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00002000; END_IF;
IF arrZoneFaultFlag[15] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00004000; END_IF;
IF arrZoneFaultFlag[16] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00008000; END_IF;
IF arrZoneFaultFlag[17] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00010000; END_IF;
IF arrZoneFaultFlag[18] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00020000; END_IF;
IF arrZoneFaultFlag[19] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00040000; END_IF;
IF arrZoneFaultFlag[20] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00080000; END_IF;
IF arrZoneFaultFlag[21] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00100000; END_IF;
IF arrZoneFaultFlag[22] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00200000; END_IF;
IF arrZoneFaultFlag[23] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00400000; END_IF;
IF arrZoneFaultFlag[24] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR 16#00800000; END_IF;

(* ================================================================================================== *)
(* === PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS   === *)
(* ================================================================================================== *)

(* Step 6.1: Dual-Channel Discrepancy Supervision (Max 10.0 ms tolerance per ISO 13849-1 Cat 4) *)
IF bEStop_Ch1_NC <> bEStop_Ch2_NC THEN
    rDiscTimer_EStop_ms := rDiscTimer_EStop_ms + rCycleTime_ms;
    IF rDiscTimer_EStop_ms >= 10.0 THEN
        bSafetyFaultLatched := TRUE;
    END_IF;
ELSE
    rDiscTimer_EStop_ms := 0.0;
END_IF;

IF bOpGateClosed_Ch1 <> bOpGateClosed_Ch2 THEN
    rDiscTimer_OpGate_ms := rDiscTimer_OpGate_ms + rCycleTime_ms;
    IF rDiscTimer_OpGate_ms >= 10.0 THEN
        bSafetyFaultLatched := TRUE;
    END_IF;
ELSE
    rDiscTimer_OpGate_ms := 0.0;
END_IF;

IF bHelperGateClosed_Ch1 <> bHelperGateClosed_Ch2 THEN
    rDiscTimer_HelperGate_ms := rDiscTimer_HelperGate_ms + rCycleTime_ms;
    IF rDiscTimer_HelperGate_ms >= 10.0 THEN
        bSafetyFaultLatched := TRUE;
    END_IF;
ELSE
    rDiscTimer_HelperGate_ms := 0.0;
END_IF;

IF bLightCurtain_Ch1_OSSD <> bLightCurtain_Ch2_OSSD THEN
    rDiscTimer_LightCurtain_ms := rDiscTimer_LightCurtain_ms + rCycleTime_ms;
    IF rDiscTimer_LightCurtain_ms >= 10.0 THEN
        bSafetyFaultLatched := TRUE;
    END_IF;
ELSE
    rDiscTimer_LightCurtain_ms := 0.0;
END_IF;

(* Step 6.2: Drop-Away Mechanical Safety Ratchet Pawl Dual-Channel Verification *)
IF (bRatchetPawl_Engaged_Ch1 <> bRatchetPawl_Engaged_Ch2) OR (bRatchetPawl_Retract_Ch1 <> bRatchetPawl_Retract_Ch2) THEN
    rDiscTimer_RatchetPawl_ms := rDiscTimer_RatchetPawl_ms + rCycleTime_ms;
    IF rDiscTimer_RatchetPawl_ms >= 15.0 THEN
        bSafetyFaultLatched := TRUE;
    END_IF;
ELSE
    rDiscTimer_RatchetPawl_ms := 0.0;
END_IF;
bRatchetPawlConfirmedEngaged := bRatchetPawl_Engaged_Ch1 AND bRatchetPawl_Engaged_Ch2 AND (NOT bRatchetPawl_Retract_Ch1) AND (NOT bRatchetPawl_Retract_Ch2);
bRatchetPawlConfirmedRetract := bRatchetPawl_Retract_Ch1 AND bRatchetPawl_Retract_Ch2 AND (NOT bRatchetPawl_Engaged_Ch1) AND (NOT bRatchetPawl_Engaged_Ch2);

(* Step 6.3: External Device Monitoring (EDM) for Main HPU Contactor & Accumulator Safe Dump Valve *)
IF (NOT bOutSafety_STO_Enable) AND ((NOT bEDM_MainPumpContactor_FB) OR (NOT bEDM_ServoDumpValve_FB)) THEN
    rEDM_MonitorTimer_ms := rEDM_MonitorTimer_ms + rCycleTime_ms;
    IF rEDM_MonitorTimer_ms >= 45.0 THEN
        bSafetyFaultLatched := TRUE; (* Welded contactor or stuck dump valve detected *)
    END_IF;
ELSE
    rEDM_MonitorTimer_ms := 0.0;
END_IF;

(* Step 6.4: Cat 4 Rising-Edge Manual Safety Reset Verification *)
IF bSafetyResetPulse AND (NOT bPrevSafetyResetPulse) THEN
    IF bEStop_Ch1_NC AND bEStop_Ch2_NC AND bOpGateClosed_Ch1 AND bOpGateClosed_Ch2 AND bHelperGateClosed_Ch1 AND bHelperGateClosed_Ch2 AND bLightCurtain_Ch1_OSSD AND bLightCurtain_Ch2_OSSD AND bEDM_MainPumpContactor_FB AND bEDM_ServoDumpValve_FB THEN
        bSafetyFaultLatched := FALSE;
    END_IF;
END_IF;
bPrevSafetyResetPulse := bSafetyResetPulse;

(* Step 6.5: Compute Master PL e Safety Health & Drive Fail-Safe Outputs *)
bSafetySystemHealthy := (NOT bSafetyFaultLatched)
                    AND bEStop_Ch1_NC AND bEStop_Ch2_NC
                    AND bOpGateClosed_Ch1 AND bOpGateClosed_Ch2
                    AND bHelperGateClosed_Ch1 AND bHelperGateClosed_Ch2
                    AND bLightCurtain_Ch1_OSSD AND bLightCurtain_Ch2_OSSD;

IF bSafetySystemHealthy AND bEnableCell THEN
    bOutSafety_STO_Enable := TRUE;
    bOutSafety_SS1_ClampBrake := TRUE;
    bOutSafety_AccumSafeDump := FALSE; (* Energized-to-hold closed, fail-safe open on trip *)
    IF (iPackML_State = 6) AND (iDieCastSubState >= 2) AND (iDieCastSubState <= 13) THEN
        bOutSafety_RatchetPawlRetract := TRUE;
    ELSE
        bOutSafety_RatchetPawlRetract := FALSE; (* Drop mechanical ratchet bar when platen open/idle *)
    END_IF;
ELSE
    bOutSafety_STO_Enable := FALSE;
    bOutSafety_SS1_ClampBrake := FALSE;
    bOutSafety_RatchetPawlRetract := FALSE;
    bOutSafety_AccumSafeDump := TRUE; (* Dump N2 accumulator oil safely to tank *)
    rCmdShotServoValve_pct := 0.0;
    rCmdIntensifierValve_pct := 0.0;
    rCmdClampPumpFlow_pct := 0.0;
    bCmdShotAccumIsoOpen := FALSE;
END_IF;

(* Guard Unlock Permissive: Only allow gate unlock when zero hydraulic/kinetic energy & ratchet engaged *)
bOutSafety_GateGuardUnlock := (ABS(rCalcPlungerVel_mps) < 0.01) AND (ABS(rMovingPlatenVel_mps) < 0.01) AND (rVotedShotPress_bar < 10.0) AND (rVotedAccumPress_bar < 15.0 OR (NOT bCmdShotAccumIsoOpen)) AND ((iPackML_State = 2) OR (iPackML_State = 9) OR (iPackML_State = 4));

(* ================================================================================================== *)
(* === PHASE 7: 32-BIT BIT-PACKED TELEMETRY, ROLLING 50-SHOT SPC Cpk BUFFERS & WESTERN ELECTRIC   === *)
(* ================================================================================================== *)

(* Step 7.1: Rolling 50-Shot Circular SPC Ring Buffer Ingestion & Cpk Calculation *)
IF bSPC_TriggerUpdate THEN
    arrSPC_Biscuit_mm[iSPC_WriteIdx] := rMeasuredBiscuit_mm;
    arrSPC_IntensPress_bar[iSPC_WriteIdx] := rPeakIntensThisCycle_bar;
    arrSPC_FastShotVel_mps[iSPC_WriteIdx] := rPeakShotVelThisCycle_mps;
    arrSPC_Vacuum_mbar[iSPC_WriteIdx] := rMinVacuumThisCycle_mbar;
    arrSPC_ClampTonnage_kN[iSPC_WriteIdx] := rVotedClampForce_kN;
    iSPC_WriteIdx := (iSPC_WriteIdx + 1) MOD 50;
    IF iSPC_SampleCount < 50 THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;

    IF iSPC_SampleCount >= 5 THEN
        rSPC_Mean_Biscuit := 0.0;
        rSPC_Mean_Intens := 0.0;
        rSPC_Mean_FastVel := 0.0;
        FOR iIdx := 0 TO (iSPC_SampleCount - 1) DO
            rSPC_Mean_Biscuit := rSPC_Mean_Biscuit + arrSPC_Biscuit_mm[iIdx];
            rSPC_Mean_Intens := rSPC_Mean_Intens + arrSPC_IntensPress_bar[iIdx];
            rSPC_Mean_FastVel := rSPC_Mean_FastVel + arrSPC_FastShotVel_mps[iIdx];
        END_FOR;
        rSPC_Mean_Biscuit := rSPC_Mean_Biscuit / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Mean_Intens := rSPC_Mean_Intens / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Mean_FastVel := rSPC_Mean_FastVel / INT_TO_REAL(iSPC_SampleCount);

        rSPC_Std_Biscuit := 0.0;
        rSPC_Std_Intens := 0.0;
        rSPC_Std_FastVel := 0.0;
        FOR iIdx := 0 TO (iSPC_SampleCount - 1) DO
            rSPC_Std_Biscuit := rSPC_Std_Biscuit + ((arrSPC_Biscuit_mm[iIdx] - rSPC_Mean_Biscuit) * (arrSPC_Biscuit_mm[iIdx] - rSPC_Mean_Biscuit));
            rSPC_Std_Intens := rSPC_Std_Intens + ((arrSPC_IntensPress_bar[iIdx] - rSPC_Mean_Intens) * (arrSPC_IntensPress_bar[iIdx] - rSPC_Mean_Intens));
            rSPC_Std_FastVel := rSPC_Std_FastVel + ((arrSPC_FastShotVel_mps[iIdx] - rSPC_Mean_FastVel) * (arrSPC_FastShotVel_mps[iIdx] - rSPC_Mean_FastVel));
        END_FOR;
        rSPC_Std_Biscuit := SQRT(MAX(0.0001, rSPC_Std_Biscuit / INT_TO_REAL(iSPC_SampleCount - 1)));
        rSPC_Std_Intens := SQRT(MAX(0.0001, rSPC_Std_Intens / INT_TO_REAL(iSPC_SampleCount - 1)));
        rSPC_Std_FastVel := SQRT(MAX(0.00001, rSPC_Std_FastVel / INT_TO_REAL(iSPC_SampleCount - 1)));

        (* Cpk = MIN((USL - mu)/(3*sigma), (mu - LSL)/(3*sigma)) *)
        rSPC_Cpk_Biscuit := MIN((46.0 - rSPC_Mean_Biscuit) / (3.0 * rSPC_Std_Biscuit), (rSPC_Mean_Biscuit - 30.0) / (3.0 * rSPC_Std_Biscuit));
        rSPC_Cpk_IntensPress := MIN((1250.0 - rSPC_Mean_Intens) / (3.0 * rSPC_Std_Intens), (rSPC_Mean_Intens - 1050.0) / (3.0 * rSPC_Std_Intens));
        rSPC_Cpk_FastShotVel := MIN((10.5 - rSPC_Mean_FastVel) / (3.0 * rSPC_Std_FastVel), (rSPC_Mean_FastVel - 8.5) / (3.0 * rSPC_Std_FastVel));

        (* Western Electric Rule 1: Latest shot outside +/- 3-sigma *)
        bSPC_WERule1_Violation := (ABS(rMeasuredBiscuit_mm - rSPC_Mean_Biscuit) > (3.0 * rSPC_Std_Biscuit)) OR (ABS(rPeakIntensThisCycle_bar - rSPC_Mean_Intens) > (3.0 * rSPC_Std_Intens));

        (* Western Electric Rule 2 & 3 Check over last 9 samples when >= 10 samples available *)
        bSPC_WERule2_Violation := FALSE;
        bSPC_WERule3_Violation := FALSE;
        IF iSPC_SampleCount >= 10 THEN
            IF ((arrSPC_Biscuit_mm[(iSPC_WriteIdx + 49) MOD 50] > rSPC_Mean_Biscuit) AND (arrSPC_Biscuit_mm[(iSPC_WriteIdx + 48) MOD 50] > rSPC_Mean_Biscuit) AND (arrSPC_Biscuit_mm[(iSPC_WriteIdx + 47) MOD 50] > rSPC_Mean_Biscuit) AND (arrSPC_Biscuit_mm[(iSPC_WriteIdx + 46) MOD 50] > rSPC_Mean_Biscuit) AND (arrSPC_Biscuit_mm[(iSPC_WriteIdx + 45) MOD 50] > rSPC_Mean_Biscuit) AND (arrSPC_Biscuit_mm[(iSPC_WriteIdx + 44) MOD 50] > rSPC_Mean_Biscuit) AND (arrSPC_Biscuit_mm[(iSPC_WriteIdx + 43) MOD 50] > rSPC_Mean_Biscuit) AND (arrSPC_Biscuit_mm[(iSPC_WriteIdx + 42) MOD 50] > rSPC_Mean_Biscuit) AND (arrSPC_Biscuit_mm[(iSPC_WriteIdx + 41) MOD 50] > rSPC_Mean_Biscuit)) THEN
                bSPC_WERule2_Violation := TRUE;
            END_IF;
            IF ((arrSPC_IntensPress_bar[(iSPC_WriteIdx + 49) MOD 50] < arrSPC_IntensPress_bar[(iSPC_WriteIdx + 48) MOD 50]) AND (arrSPC_IntensPress_bar[(iSPC_WriteIdx + 48) MOD 50] < arrSPC_IntensPress_bar[(iSPC_WriteIdx + 47) MOD 50]) AND (arrSPC_IntensPress_bar[(iSPC_WriteIdx + 47) MOD 50] < arrSPC_IntensPress_bar[(iSPC_WriteIdx + 46) MOD 50]) AND (arrSPC_IntensPress_bar[(iSPC_WriteIdx + 46) MOD 50] < arrSPC_IntensPress_bar[(iSPC_WriteIdx + 45) MOD 50]) AND (arrSPC_IntensPress_bar[(iSPC_WriteIdx + 45) MOD 50] < arrSPC_IntensPress_bar[(iSPC_WriteIdx + 44) MOD 50])) THEN
                bSPC_WERule3_Violation := TRUE;
            END_IF;
        END_IF;

        (* Automated Scrap Chute Diverter Gating *)
        bCmdScrapPartDiverter := bSPC_WERule1_Violation OR (rMinVacuumThisCycle_mbar > 35.0) OR (rPeakIntensThisCycle_bar < 980.0) OR (rMeasuredBiscuit_mm < 22.0) OR (rMeasuredBiscuit_mm > 52.0);
    END_IF;
END_IF;

(* Step 7.2: 32-Bit Bit-Packed Fieldbus Telemetry Registers *)
udiStatusWord1 := 0;
IF bEnableCell                  THEN udiStatusWord1 := udiStatusWord1 OR 16#00000001; END_IF; (* Bit 0: Cell Enabled *)
IF bSafetySystemHealthy         THEN udiStatusWord1 := udiStatusWord1 OR 16#00000002; END_IF; (* Bit 1: Cat 4 Safety Healthy *)
IF bSafetyFaultLatched          THEN udiStatusWord1 := udiStatusWord1 OR 16#00000004; END_IF; (* Bit 2: Safety Fault Latched *)
IF bOutSafety_STO_Enable        THEN udiStatusWord1 := udiStatusWord1 OR 16#00000008; END_IF; (* Bit 3: Servo STO Enabled *)
IF bOutSafety_SS1_ClampBrake    THEN udiStatusWord1 := udiStatusWord1 OR 16#00000010; END_IF; (* Bit 4: Clamp SS1 Brake Released *)
IF bRatchetPawlConfirmedEngaged THEN udiStatusWord1 := udiStatusWord1 OR 16#00000020; END_IF; (* Bit 5: Mechanical Ratchet Engaged *)
IF bRatchetPawlConfirmedRetract THEN udiStatusWord1 := udiStatusWord1 OR 16#00000040; END_IF; (* Bit 6: Mechanical Ratchet Retracted *)
IF bOutSafety_GateGuardUnlock   THEN udiStatusWord1 := udiStatusWord1 OR 16#00000080; END_IF; (* Bit 7: Gate Guard Unlock Permitted *)
IF bOutSafety_AccumSafeDump     THEN udiStatusWord1 := udiStatusWord1 OR 16#00000100; END_IF; (* Bit 8: Accumulator Safe Dump Open *)
IF bDryCycleMode                THEN udiStatusWord1 := udiStatusWord1 OR 16#00000200; END_IF; (* Bit 9: Dry Cycle Mode Active *)
IF bManualJigMode               THEN udiStatusWord1 := udiStatusWord1 OR 16#00000400; END_IF; (* Bit 10: Manual Die Setup Mode *)
IF bAnyCriticalTrip             THEN udiStatusWord1 := udiStatusWord1 OR 16#00000800; END_IF; (* Bit 11: ISA-18.2 Critical Trip *)
IF (iPackML_State = 6)          THEN udiStatusWord1 := udiStatusWord1 OR 16#00001000; END_IF; (* Bit 12: PackML EXECUTE *)
IF (iPackML_State = 4)          THEN udiStatusWord1 := udiStatusWord1 OR 16#00002000; END_IF; (* Bit 13: PackML IDLE *)
IF (iPackML_State = 2)          THEN udiStatusWord1 := udiStatusWord1 OR 16#00004000; END_IF; (* Bit 14: PackML STOPPED *)
IF (iPackML_State = 9)          THEN udiStatusWord1 := udiStatusWord1 OR 16#00008000; END_IF; (* Bit 15: PackML ABORTED *)
IF (iPackML_State = 11)         THEN udiStatusWord1 := udiStatusWord1 OR 16#00010000; END_IF; (* Bit 16: PackML HELD *)
IF bCmdVacPumpRun               THEN udiStatusWord1 := udiStatusWord1 OR 16#00020000; END_IF; (* Bit 17: Vacuum Booster Running *)
IF bCmdVacIsoValveOpen          THEN udiStatusWord1 := udiStatusWord1 OR 16#00040000; END_IF; (* Bit 18: Vacuum Iso Valve Open *)
IF bCmdShotAccumIsoOpen         THEN udiStatusWord1 := udiStatusWord1 OR 16#00080000; END_IF; (* Bit 19: N2 Accumulator Armed *)
IF bCorePullsInLocked           THEN udiStatusWord1 := udiStatusWord1 OR 16#00100000; END_IF; (* Bit 20: Side Cores Locked In *)
IF bCorePullsOutHome            THEN udiStatusWord1 := udiStatusWord1 OR 16#00200000; END_IF; (* Bit 21: Side Cores Retracted *)
IF bEjectorHomeSwitch           THEN udiStatusWord1 := udiStatusWord1 OR 16#00400000; END_IF; (* Bit 22: Ejector Retracted Home *)
IF bRobotExtractClear           THEN udiStatusWord1 := udiStatusWord1 OR 16#00800000; END_IF; (* Bit 23: Extraction Robot Clear *)

udiStatusWord2 := 0;
IF arrTMR_Mode[1] = 0 THEN udiStatusWord2 := udiStatusWord2 OR 16#00000001; END_IF; (* Triad 1 2oo3 Healthy *)
IF arrTMR_Mode[1] > 0 THEN udiStatusWord2 := udiStatusWord2 OR 16#00000002; END_IF; (* Triad 1 Degraded *)
IF arrTMR_Mode[2] = 0 THEN udiStatusWord2 := udiStatusWord2 OR 16#00000004; END_IF; (* Triad 2 2oo3 Healthy *)
IF arrTMR_Mode[2] > 0 THEN udiStatusWord2 := udiStatusWord2 OR 16#00000008; END_IF; (* Triad 2 Degraded *)
IF arrTMR_Mode[3] = 0 THEN udiStatusWord2 := udiStatusWord2 OR 16#00000010; END_IF; (* Triad 3 2oo3 Healthy *)
IF arrTMR_Mode[3] > 0 THEN udiStatusWord2 := udiStatusWord2 OR 16#00000020; END_IF; (* Triad 3 Degraded *)
IF arrTMR_Mode[4] = 0 THEN udiStatusWord2 := udiStatusWord2 OR 16#00000040; END_IF; (* Triad 4 2oo3 Healthy *)
IF arrTMR_Mode[4] > 0 THEN udiStatusWord2 := udiStatusWord2 OR 16#00000080; END_IF; (* Triad 4 Degraded *)
IF arrTMR_Mode[5] = 0 THEN udiStatusWord2 := udiStatusWord2 OR 16#00000100; END_IF; (* Triad 5 2oo3 Healthy *)
IF arrTMR_Mode[5] > 0 THEN udiStatusWord2 := udiStatusWord2 OR 16#00000200; END_IF; (* Triad 5 Degraded *)
IF arrTMR_Mode[6] = 0 THEN udiStatusWord2 := udiStatusWord2 OR 16#00000400; END_IF; (* Triad 6 2oo3 Healthy *)
IF arrTMR_Mode[6] > 0 THEN udiStatusWord2 := udiStatusWord2 OR 16#00000800; END_IF; (* Triad 6 Degraded *)
IF rInnovNorm < 15.0  THEN udiStatusWord2 := udiStatusWord2 OR 16#00010000; END_IF; (* 8x8 Observer Converged *)
IF bMatricesInitialized THEN udiStatusWord2 := udiStatusWord2 OR 16#00020000; END_IF; (* State Matrices Ready *)

udiStatusWord3 := 0;
IF (iDieCastSubState = 7)  THEN udiStatusWord3 := udiStatusWord3 OR 16#00000001; END_IF; (* Active Vacuum Evac *)
IF (iDieCastSubState = 8)  THEN udiStatusWord3 := udiStatusWord3 OR 16#00000002; END_IF; (* Shot Phase 1 Slow *)
IF (iDieCastSubState = 9)  THEN udiStatusWord3 := udiStatusWord3 OR 16#00000004; END_IF; (* Shot Phase 2 Fast >40G *)
IF (iDieCastSubState = 10) THEN udiStatusWord3 := udiStatusWord3 OR 16#00000008; END_IF; (* Shot Phase 3 Intens *)
IF (iDieCastSubState = 11) THEN udiStatusWord3 := udiStatusWord3 OR 16#00000010; END_IF; (* Solidification Hold *)
IF bCmdScrapPartDiverter   THEN udiStatusWord3 := udiStatusWord3 OR 16#00000100; END_IF; (* Scrap Chute Active *)
IF bSPC_WERule1_Violation  THEN udiStatusWord3 := udiStatusWord3 OR 16#00000200; END_IF; (* SPC WE Rule 1 *)
IF bSPC_WERule2_Violation  THEN udiStatusWord3 := udiStatusWord3 OR 16#00000400; END_IF; (* SPC WE Rule 2 *)
IF bSPC_WERule3_Violation  THEN udiStatusWord3 := udiStatusWord3 OR 16#00000800; END_IF; (* SPC WE Rule 3 *)
IF rSPC_Cpk_Biscuit >= 1.33 THEN udiStatusWord3 := udiStatusWord3 OR 16#00010000; END_IF; (* Biscuit Cpk >= 1.33 *)
IF rSPC_Cpk_IntensPress >= 1.33 THEN udiStatusWord3 := udiStatusWord3 OR 16#00020000; END_IF; (* Intens Cpk >= 1.33 *)
IF rSPC_Cpk_FastShotVel >= 1.33 THEN udiStatusWord3 := udiStatusWord3 OR 16#00040000; END_IF; (* FastVel Cpk >= 1.33 *)

END_FUNCTION_BLOCK
