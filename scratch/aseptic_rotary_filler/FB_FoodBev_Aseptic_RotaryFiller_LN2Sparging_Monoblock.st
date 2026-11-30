FUNCTION_BLOCK FB_FoodBev_Aseptic_RotaryFiller_LN2Sparging_Monoblock
(* ============================================================================ *)
(* V7 CYBER-PHYSICAL ARCHITECTURE: 60-VALVE ROTARY ASEPTIC FILLER & LN2 MONOBLOCK *)
(* Domain       : Food & Beverage Aseptic Packaging (Dairy, Juices, Cold Teas)  *)
(* Machine Asset: 60-Valve High-Speed Rotary Aseptic Carousel Filler with        *)
(*                Integrated Liquid Nitrogen (LN2) Droplet Headspace Sparging    *)
(* Rated Speed  : 60,000 Bottles/Hour (1,000 bpm, 16.67 rev/min Turret)         *)
(* Dosing System: Electromagnetic Inductive Flowmeters & High-Speed Pneumatic    *)
(*                Ceramic Rotary Piston Dosing Valves (+/- 0.25% Precision)     *)
(* Cryo Sparging: Sub-Cooled Liquid Nitrogen Micro-Droplet Cryo Dosing (-196 deg C)*)
(*                Headspace Inerting (Residual O2 < 0.5%) & Bottle Rigidifying  *)
(* Hygiene      : ISO Class 5 Isolator (+45 Pa Sterile Overpressure, HEPA/VHP)  *)
(* Sanitation   : Fully Automated 16-Step CIP/SIP Loop with Fo Sterilization Hold*)
(* Safety       : ISO 13849-1 Category 4 PL e Guard & Cryo Emergency Dump SIF   *)
(* Controls     : IEC 61131-3 ST, 2oo3 TMR Voting, 8x8 State-Space Luenberger   *)
(*                Observer, Unrolled N=8 Receding-Horizon MPC with PGD,         *)
(*                17-State OMAC PackML FSM, ANSI/ISA-18.2 Alarms & 50-Bottle SPC*)
(* ============================================================================ *)

VAR_INPUT
    (* --- Cyclic Task & Clock Timing --- *)
    rScanTime_ms                 : REAL := 1.0;        (* PLC deterministic cyclic execution period [ms] *)
    bSysFirstScan                : BOOL := FALSE;      (* First PLC scan initialization trigger pulse *)
    bSystemClock1Hz              : BOOL := FALSE;      (* 1.0 Hz diagnostic clock pulse *)
    bSystemClock10Hz             : BOOL := FALSE;      (* 10.0 Hz high-frequency telemetry clock pulse *)

    (* --- PackML & Operator HMI Supervisory Commands --- *)
    iCmdUnitMode                 : INT := 1;           (* PackML Mode: 1=Production, 2=Maintenance, 3=Manual, 4=CIP_SIP, 5=DryCal *)
    bCmdStart                    : BOOL := FALSE;      (* PackML Start command *)
    bCmdStop                     : BOOL := FALSE;      (* PackML Stop command *)
    bCmdHold                     : BOOL := FALSE;      (* PackML Hold command *)
    bCmdUnhold                   : BOOL := FALSE;      (* PackML Unhold command *)
    bCmdSuspend                  : BOOL := FALSE;      (* PackML Suspend (starvation/backlog) command *)
    bCmdUnsuspend                : BOOL := FALSE;      (* PackML Unsuspend command *)
    bCmdAbort                    : BOOL := FALSE;      (* PackML Abort command *)
    bCmdClear                    : BOOL := FALSE;      (* PackML Clear faults command *)
    bCmdReset                    : BOOL := FALSE;      (* PackML Reset command *)
    bCmdComplete                 : BOOL := FALSE;      (* PackML Batch Complete command *)
    bCmdAlarmAckAll              : BOOL := FALSE;      (* ISA-18.2 Global alarm acknowledge command *)
    bCmdAlarmShelveEn            : BOOL := FALSE;      (* ISA-18.2 Alarm shelving authorization flag *)
    bCmdMPCEnable                : BOOL := TRUE;       (* Receding-Horizon MPC closed-loop control enable *)
    bCmdCIPStart                 : BOOL := FALSE;      (* Initiate automated 16-step CIP/SIP sequence *)
    bCmdCIPAbort                 : BOOL := FALSE;      (* Abort active CIP/SIP sanitation sequence *)
    bCmdResetSPCBuffers          : BOOL := FALSE;      (* Flush and re-initialize rolling 50-bottle SPC buffers *)
    bCmdManualJog                : BOOL := FALSE;      (* Turret Safe Limited Speed (SLS) jog request *)
    bCmdLN2DosingEnable          : BOOL := TRUE;       (* Liquid nitrogen cryogenic injection enable *)
    bCmdSterileBarrierOverride   : BOOL := FALSE;      (* Maintenance cleanroom isolator barrier override *)

    (* --- Production Recipe & Process Setpoints --- *)
    rSpLineSpeed_bph             : REAL := 60000.0;    (* Master nominal monoblock line speed [bph] *)
    rSpFillVolume_mL             : REAL := 500.0;      (* Target bottle nominal liquid fill volume [mL] *)
    rSpFillTolerance_mL          : REAL := 2.5;        (* Acceptance fill volume tolerance limit (+/-) [mL] *)
    rSpTankPressure_bar          : REAL := 2.20;       (* Product aseptic supply reservoir pressure setpoint [bar] *)
    rSpTankTemp_degC             : REAL := 4.0;        (* Product filling temperature setpoint [deg C] *)
    rSpIsolatorDiffPress_Pa      : REAL := 45.0;       (* Aseptic cleanroom isolator differential overpressure [Pa] *)
    rSpLN2DoseMass_mg            : REAL := 45.0;       (* Cryogenic liquid nitrogen target dose mass [mg/bottle] *)
    rSpLN2PulseDuration_ms       : REAL := 18.0;       (* Base LN2 cryogenic high-speed solenoid pulse width [ms] *)
    rSpLN2HeaderPress_bar        : REAL := 0.85;       (* Vacuum-jacketed cryogenic LN2 manifold header pressure [bar] *)
    rSpHeadspacePress_bar        : REAL := 1.25;       (* Post-cap target bottle internal rigidification pressure [bar] *)
    rSpHeadspaceO2Max_pct        : REAL := 0.50;       (* Maximum allowable residual headspace oxygen concentration [%] *)
    rSpCIPWashTemp_degC          : REAL := 85.0;       (* Caustic soda hot circulation temperature setpoint [deg C] *)
    rSpSIPSteamTemp_degC         : REAL := 121.1;      (* SIP saturated steam sterilization temperature setpoint [deg C] *)
    rSpSIPHoldTime_s             : REAL := 1800.0;     (* Saturated steam sterilization minimum hold dwell time [s] *)
    rSpSIPFoTarget_min           : REAL := 30.0;       (* Cumulative equivalent thermal lethality Fo target [min] *)
    rSpDummyCupAirPress_bar      : REAL := 5.0;        (* CIP dummy cup pneumatic clamping air pressure [bar] *)
    rSpBottlePitch_mm            : REAL := 146.6;      (* Carousel bottle center-to-center pitch distance [mm] *)
    rSpBottleHeight_mm           : REAL := 210.0;      (* Target PET bottle nominal container height [mm] *)

    (* --- TMR Triad 1: Product Aseptic Tank Pressure [bar] --- *)
    rTankPress_ChA_bar           : REAL := 2.20;       (* Tank pressure sensor channel A [bar] *)
    rTankPress_ChB_bar           : REAL := 2.20;       (* Tank pressure sensor channel B [bar] *)
    rTankPress_ChC_bar           : REAL := 2.20;       (* Tank pressure sensor channel C [bar] *)
    bTankPress_OkA               : BOOL := TRUE;       (* Health status transmitter A *)
    bTankPress_OkB               : BOOL := TRUE;       (* Health status transmitter B *)
    bTankPress_OkC               : BOOL := TRUE;       (* Health status transmitter C *)

    (* --- TMR Triad 2: Product Aseptic Tank Temperature [deg C] --- *)
    rTankTemp_ChA_degC           : REAL := 4.0;        (* Product temp sensor channel A [deg C] *)
    rTankTemp_ChB_degC           : REAL := 4.0;        (* Product temp sensor channel B [deg C] *)
    rTankTemp_ChC_degC           : REAL := 4.0;        (* Product temp sensor channel C [deg C] *)
    bTankTemp_OkA                : BOOL := TRUE;       (* Health status RTD channel A *)
    bTankTemp_OkB                : BOOL := TRUE;       (* Health status RTD channel B *)
    bTankTemp_OkC                : BOOL := TRUE;       (* Health status RTD channel C *)

    (* --- TMR Triad 3: Aseptic Isolator Differential Overpressure [Pa] --- *)
    rIsolatorPress_ChA_Pa        : REAL := 45.0;       (* Isolator overpressure channel A [Pa] *)
    rIsolatorPress_ChB_Pa        : REAL := 45.0;       (* Isolator overpressure channel B [Pa] *)
    rIsolatorPress_ChC_Pa        : REAL := 45.0;       (* Isolator overpressure channel C [Pa] *)
    bIsolatorPress_OkA           : BOOL := TRUE;       (* Health status DP transmitter A *)
    bIsolatorPress_OkB           : BOOL := TRUE;       (* Health status DP transmitter B *)
    bIsolatorPress_OkC           : BOOL := TRUE;       (* Health status DP transmitter C *)

    (* --- TMR Triad 4: LN2 Vacuum-Jacketed Header Supply Pressure [bar] --- *)
    rLN2HeaderPress_ChA_bar      : REAL := 0.85;       (* Cryo LN2 header pressure channel A [bar] *)
    rLN2HeaderPress_ChB_bar      : REAL := 0.85;       (* Cryo LN2 header pressure channel B [bar] *)
    rLN2HeaderPress_ChC_bar      : REAL := 0.85;       (* Cryo LN2 header pressure channel C [bar] *)
    bLN2HeaderPress_OkA          : BOOL := TRUE;       (* Health status cryo sensor A *)
    bLN2HeaderPress_OkB          : BOOL := TRUE;       (* Health status cryo sensor B *)
    bLN2HeaderPress_OkC          : BOOL := TRUE;       (* Health status cryo sensor C *)

    (* --- TMR Triad 5: Post-Cap Headspace Internal Bottle Pressure [bar] --- *)
    rPostCapHeadspace_ChA_bar    : REAL := 1.25;       (* Acoustic inspection pressure channel A [bar] *)
    rPostCapHeadspace_ChB_bar    : REAL := 1.25;       (* Acoustic inspection pressure channel B [bar] *)
    rPostCapHeadspace_ChC_bar    : REAL := 1.25;       (* Acoustic inspection pressure channel C [bar] *)
    bPostCapHeadspace_OkA        : BOOL := TRUE;       (* Health status inspection sensor A *)
    bPostCapHeadspace_OkB        : BOOL := TRUE;       (* Health status inspection sensor B *)
    bPostCapHeadspace_OkC        : BOOL := TRUE;       (* Health status inspection sensor C *)

    (* --- TMR Triad 6: CIP/SIP Sanitation Return Line Temperature [deg C] --- *)
    rCIPReturnTemp_ChA_degC      : REAL := 20.0;       (* CIP return temp sensor channel A [deg C] *)
    rCIPReturnTemp_ChB_degC      : REAL := 20.0;       (* CIP return temp sensor channel B [deg C] *)
    rCIPReturnTemp_ChC_degC      : REAL := 20.0;       (* CIP return temp sensor channel C [deg C] *)
    bCIPReturnTemp_OkA           : BOOL := TRUE;       (* Health status sanitary RTD channel A *)
    bCIPReturnTemp_OkB           : BOOL := TRUE;       (* Health status sanitary RTD channel B *)
    bCIPReturnTemp_OkC           : BOOL := TRUE;       (* Health status sanitary RTD channel C *)

    (* --- Auxiliary Process Transmitters & Dynamic Measurements --- *)
    rInfeedBottleFlow_bph        : REAL := 60000.0;    (* Upstream infeed starwheel optical counter [bph] *)
    rDownstreamCapperSpeed_bph   : REAL := 60000.0;    (* Downstream monoblock rotary capper speed [bph] *)
    rCarouselEncoder_deg         : REAL := 0.0;        (* High-resolution carousel electronic cam encoder [deg] *)
    rCarouselSpeed_rpm           : REAL := 16.6667;    (* Rotary carousel actual turret rotational speed [rpm] *)
    rLN2SupplyTankLevel_pct      : REAL := 78.5;       (* Cryogenic bulk vacuum tank liquid level [%] *)
    rLN2DosingTemp_degK          : REAL := 77.3;       (* Dosing nozzle cryogenic temperature [K] *)
    rLaserHeadspaceO2_pct        : REAL := 0.22;       (* Downstream non-invasive laser spectroscopy O2 [%] *)
    rCIPConductivity_mS_cm       : REAL := 0.12;       (* CIP return line toroidal conductivity [mS/cm] *)
    rCIPFlowRate_m3_h            : REAL := 0.0;        (* CIP circulation loop magnetic flowmeter [m3/h] *)
    rDummyCupSealAir_bar         : REAL := 0.0;        (* Pneumatic dummy cup engagement air pressure [bar] *)
    rHEPAFilterDiffPress_Pa      : REAL := 142.0;      (* Isolator sterile HEPA intake filter differential pressure [Pa] *)
    rVHPConcentration_ppm        : REAL := 0.0;        (* Vaporized hydrogen peroxide sterilizing gas [ppm] *)
    rSteamSupplyPress_bar        : REAL := 3.2;        (* Saturated culinary steam utility supply pressure [bar] *)
    rProductSupplyFlow_m3_h      : REAL := 30.0;       (* Product supply feed header magnetic flowmeter [m3/h] *)

    (* --- ISO 13849-1 Category 4 PL e Safety Dual-Channel Inputs --- *)
    bSafetyEStop_ChA             : BOOL := TRUE;       (* Dual-channel emergency stop circuit A *)
    bSafetyEStop_ChB             : BOOL := TRUE;       (* Dual-channel emergency stop circuit B *)
    bSafetyGuardDoors_ChA        : BOOL := TRUE;       (* Isolator transparent safety door interlock A *)
    bSafetyGuardDoors_ChB        : BOOL := TRUE;       (* Isolator transparent safety door interlock B *)
    bSafetyGlovePorts_ChA        : BOOL := TRUE;       (* Isolator glove-port proximity sensor A *)
    bSafetyGlovePorts_ChB        : BOOL := TRUE;       (* Isolator glove-port proximity sensor B *)
    bSafetyCryoBarrier_ChA       : BOOL := TRUE;       (* Cryogenic liquid nitrogen containment barrier A *)
    bSafetyCryoBarrier_ChB       : BOOL := TRUE;       (* Cryogenic liquid nitrogen containment barrier B *)
    bSafetyPneuDump_ChA          : BOOL := TRUE;       (* Pneumatic safety exhaust dump valve monitor A *)
    bSafetyPneuDump_ChB          : BOOL := TRUE;       (* Pneumatic safety exhaust dump valve monitor B *)
    bSafetyEDM_Contactor1        : BOOL := TRUE;       (* External device monitoring feedback contactor 1 *)
    bSafetyEDM_Contactor2        : BOOL := TRUE;       (* External device monitoring feedback contactor 2 *)
    bSafetyResetButton           : BOOL := FALSE;      (* Operator manual safety reset pushbutton *)
END_VAR

VAR_OUTPUT
    (* --- Motion & Carousel Servo Turret Demands --- *)
    rOutTurretSpeedCmd_rpm       : REAL := 0.0;        (* Carousel main turret servo VFD speed demand [rpm] *)
    rOutTurretTorqueLimit_Nm     : REAL := 1250.0;     (* Carousel main drive active torque limit [Nm] *)
    rOutProductModulatingValve_pct: REAL := 0.0;       (* Aseptic product supply modulating valve demand [%] *)
    rOutProductChillerTrim_pct   : REAL := 0.0;        (* Product sanitary heat exchanger glycol trim demand [%] *)
    rOutLN2CryoPressureReg_pct   : REAL := 0.0;        (* LN2 vacuum-jacketed proportional pressure regulator [%] *)
    rOutLN2PulseWidth_ms         : REAL := 18.0;       (* Dynamic cryogenic micro-droplet injection pulse [ms] *)
    rOutLN2DosingPhase_deg       : REAL := 12.5;       (* Carousel electronic cam synchronization phase offset [deg] *)
    rOutIsolatorBlowerSpeed_pct  : REAL := 65.0;       (* Sterile laminar airflow isolator fan VFD speed demand [%] *)
    rOutCIPSupplyPumpSpeed_pct   : REAL := 0.0;        (* CIP centrifugal feed pump VFD demand [%] *)
    rOutCIPReturnPumpSpeed_pct   : REAL := 0.0;        (* CIP sanitary scavenge return pump VFD demand [%] *)
    rOutCIPSteamModValve_pct     : REAL := 0.0;        (* CIP/SIP saturated steam sanitary control valve demand [%] *)

    (* --- Digital Actuation, Solenoids & Valves --- *)
    bOutDummyCupExtend           : BOOL := FALSE;      (* Solenoid command to extend pneumatic dummy cups *)
    bOutDummyCupRetract          : BOOL := TRUE;       (* Solenoid command to retract pneumatic dummy cups *)
    bOutSanitaryDrainValve       : BOOL := FALSE;      (* CIP sanitary drain / steam trap diversion valve *)
    bOutProductInletValve        : BOOL := FALSE;      (* Main aseptic product isolation valve *)
    bOutCIPSupplyValve           : BOOL := FALSE;      (* CIP cleaning fluid supply isolation valve *)
    bOutCIPReturnValve           : BOOL := FALSE;      (* CIP cleaning fluid return routing valve *)
    bOutSIPSteamInletValve       : BOOL := FALSE;      (* SIP saturated steam barrier supply valve *)
    bOutSterileAirPurgeValve     : BOOL := FALSE;      (* Sterile air / N2 vessel blanket overpressure valve *)
    bOutLN2EmergencyShutoff      : BOOL := FALSE;      (* Cryogenic emergency safety isolation shutoff valve *)
    bOutRejectDiverter           : BOOL := FALSE;      (* High-speed starwheel bottle rejection pneumatic ram *)

    (* --- Category 4 PL e Safety Channel Status Flags --- *)
    bOutSIF_STO_Healthy          : BOOL := FALSE;      (* Category 4 PL e Safe Torque Off energization enable *)
    bOutSIF_PneuDump_Energized   : BOOL := FALSE;      (* Category 4 PL e pneumatic safety dump valve energize *)
    bOutSIF_SafetyFault          : BOOL := FALSE;      (* Category 4 PL e safety trip active latched flag *)

    (* --- 32-Bit Bit-Packed Telemetry & Diagnostic Registers --- *)
    dwOutStatusWord_01           : DWORD := 16#00000000; (* Master monoblock operational status bits *)
    dwOutStatusWord_02           : DWORD := 16#00000000; (* Subsystems, CIP, and MPC operational flags *)
    dwOutPackML_Word             : DWORD := 16#00000000; (* OMAC PackML 17-state bitfield *)
    dwOutAlarmWord_01            : DWORD := 16#00000000; (* ANSI/ISA-18.2 Process alarms 1 to 32 *)
    dwOutAlarmWord_02            : DWORD := 16#00000000; (* Secondary process & sensor diagnostic alarms *)
    dwOutFaultWord_01            : DWORD := 16#00000000; (* Critical equipment fault bitfield *)
    dwOutSafetyWord_01           : DWORD := 16#00000000; (* ISO 13849-1 Cat 4 PL e safety interlock status *)
    dwOutValvesHealthy_01_30     : DWORD := 16#3FFFFFFF; (* Health status bits for valves 1 to 30 *)
    dwOutValvesHealthy_31_60     : DWORD := 16#3FFFFFFF; (* Health status bits for valves 31 to 60 *)

    (* --- Quality, Sterility & Statistical Process Control KPIs --- *)
    rOutActualBPH                : REAL := 0.0;        (* Instantaneous monoblock line speed [bph] *)
    rOutMeanFillVolume_mL        : REAL := 500.0;      (* Rolling 50-bottle SPC mean fill volume [mL] *)
    rOutSigmaFillVolume_mL       : REAL := 0.45;       (* Rolling 50-bottle fill volume standard deviation [mL] *)
    rOutCpkFillVolume            : REAL := 1.85;       (* Rolling 50-bottle fill volume process capability Cpk *)
    rOutCpkHeadspacePress        : REAL := 1.62;       (* Rolling 50-bottle headspace pressure Cpk *)
    rOutCpkHeadspaceO2           : REAL := 1.94;       (* Rolling 50-bottle headspace residual O2 Cpk *)
    rOutSIPAccumulatedFo_min     : REAL := 0.0;        (* Real-time accumulated sterilizing lethality Fo [min] *)
    rOutCIPCycleElapsed_s        : REAL := 0.0;        (* Elapsed duration in current CIP/SIP step [s] *)
    iOutCurrentCIPStep           : INT := 0;           (* Current active step in 16-step CIP/SIP sequence *)
    udiTotalBottlesProduced      : UDINT := 0;         (* Lifetime successful bottle counter *)
    udiTotalBottlesRejected      : UDINT := 0;         (* Lifetime defective bottle reject counter *)
    rOutRejectRate_pct           : REAL := 0.0;        (* Instantaneous bottle reject rate [%] *)
END_VAR

VAR
    (* ======================================================================== *)
    (* INTERNAL STATE VARIABLES, MATRICES, ARRAYS & CONTROLLER BUFFERS          *)
    (* ======================================================================== *)
    bObsInitialized              : BOOL := FALSE;      (* Luenberger observer initialized flag *)
    rRampSpeedTarget_bph         : REAL := 0.0;        (* Speed ramp generator current setpoint [bph] *)
    rTempA                       : REAL := 0.0;        (* Scratch intermediate math register A *)
    rTempB                       : REAL := 0.0;        (* Scratch intermediate math register B *)
    rTempC                       : REAL := 0.0;        (* Scratch intermediate math register C *)
    rTempD                       : REAL := 0.0;        (* Scratch intermediate math register D *)
    iLoopIdx                     : INT := 0;           (* Loop iterator index *)
    iSubIdx                      : INT := 0;           (* Secondary loop index *)
    iValveIdx                    : INT := 0;           (* Valve array index *)

    (* --- PackML Finite State Machine Variables --- *)
    ePackMLState                 : INT := 2;           (* 1=Cleared, 2=Stopped, 3=Starting, 4=Idle, 5=Suspended, 6=Execute, etc. *)
    ePackMLPrevState             : INT := 2;           (* Previous PackML state for transition detection *)
    rStateDwellTimer_s           : REAL := 0.0;        (* Current PackML state dwell duration [s] *)
    rExecuteDwellTimer_s         : REAL := 0.0;        (* Dwell duration in EXECUTE state [s] *)
    bStateCompleteReq            : BOOL := FALSE;      (* Internal transition completion request *)

    (* --- CIP/SIP 16-Step Automated Sanitization Sequencer --- *)
    iCIPStep                     : INT := 0;           (* 0=Off, 1=DummyCupsIn, 2=PreRinse, 3=CausticWash, etc. *)
    rCIPStepTimer_s              : REAL := 0.0;        (* Dwell timer in active CIP step [s] *)
    rSIPAccumFo_min              : REAL := 0.0;        (* Accumulated thermal lethality Fo [min] *)
    bCIPSequenceActive           : BOOL := FALSE;      (* CIP/SIP sequence in-progress flag *)
    bCIPSequenceComplete         : BOOL := FALSE;      (* CIP/SIP sequence successfully finished *)
    bCIPSequenceFault            : BOOL := FALSE;      (* CIP/SIP sequence aborted due to thermal/conductivity fault *)

    (* --- Discrete State-Space Matrices & Observer (8 States, 6 Inputs, 6 Measurements) --- *)
    A_mat                        : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A (Ts=1ms) *)
    B_mat                        : ARRAY[1..8, 1..6] OF REAL; (* Discrete input coupling matrix B *)
    C_mat                        : ARRAY[1..6, 1..8] OF REAL; (* Discrete measurement output matrix C *)
    D_mat                        : ARRAY[1..6, 1..6] OF REAL; (* Discrete direct feedthrough matrix D *)
    L_obs                        : ARRAY[1..8, 1..6] OF REAL; (* Luenberger state estimator gain matrix L *)
    x_state                      : ARRAY[1..8] OF REAL;       (* Estimated physical cyber-physical state vector *)
    x_pred                       : ARRAY[1..8] OF REAL;       (* Prior state prediction vector *)
    y_est                        : ARRAY[1..6] OF REAL;       (* Estimated sensor output vector *)
    y_innov                      : ARRAY[1..6] OF REAL;       (* Measurement innovation / residual vector *)
    y_meas                       : ARRAY[1..6] OF REAL;       (* TMR voted real-time sensor measurements *)

    (* --- Receding-Horizon Model Predictive Control (MPC N=8) --- *)
    Q_mpc                        : ARRAY[1..8, 1..8] OF REAL; (* Quadratic state deviation penalty matrix Q *)
    R_mpc                        : ARRAY[1..6, 1..6] OF REAL; (* Actuator control effort penalty matrix R *)
    P_term                       : ARRAY[1..8, 1..8] OF REAL; (* Terminal Riccati state cost matrix P *)
    x_ref_ss                     : ARRAY[1..8] OF REAL;       (* Steady-state reference state vector *)
    x_ref_hor                    : ARRAY[0..8, 1..8] OF REAL; (* Reference state trajectory across horizon N=8 *)
    u_ref_hor                    : ARRAY[0..7, 1..6] OF REAL; (* Reference actuator trajectory across horizon *)
    x_horizon                    : ARRAY[0..8, 1..8] OF REAL; (* Rollout predicted state trajectory *)
    u_seq                        : ARRAY[0..7, 1..6] OF REAL; (* Control sequence trajectory u_0 .. u_7 *)
    lambda_adj                   : ARRAY[0..8, 1..8] OF REAL; (* Adjoint co-state backpropagation trajectory *)
    grad_u                       : ARRAY[0..7, 1..6] OF REAL; (* Gradient of cost with respect to inputs *)
    u_curr                       : ARRAY[1..6] OF REAL;       (* Current optimal control move u[k] *)
    u_prev                       : ARRAY[1..6] OF REAL;       (* Previous scan control move u[k-1] *)
    u_min_lim                    : ARRAY[1..6] OF REAL;       (* Actuator hard lower saturation limits *)
    u_max_lim                    : ARRAY[1..6] OF REAL;       (* Actuator hard upper saturation limits *)
    du_slew_lim                  : ARRAY[1..6] OF REAL;       (* Actuator maximum slew-rate per 1ms scan *)
    rMPC_StepSize                : REAL := 0.042;      (* Projected gradient descent step size alpha *)
    rMPC_CostTotal               : REAL := 0.0;        (* Total scalar quadratic cost J across horizon *)
    rMPC_GradNorm                : REAL := 0.0;        (* Euclidean norm of gradient ||grad_u|| *)

    (* --- TMR 2oo3 Sensor Voting Structures (6 Sensor Triads) --- *)
    rTMR_TankPress_Voted        : REAL := 0.0;        (* Voted robust median measurement [bar] *)
    rTMR_TankPress_Tol          : REAL := 0.10;       (* Discrepancy trip threshold [bar] *)
    rTMR_TankPress_TimerAB_ms   : REAL := 0.0;        (* Persistent discrepancy timer AB [ms] *)
    rTMR_TankPress_TimerBC_ms   : REAL := 0.0;        (* Persistent discrepancy timer BC [ms] *)
    rTMR_TankPress_TimerAC_ms   : REAL := 0.0;        (* Persistent discrepancy timer AC [ms] *)
    bTMR_TankPress_FltA         : BOOL := FALSE;      (* Isolated fault channel A *)
    bTMR_TankPress_FltB         : BOOL := FALSE;      (* Isolated fault channel B *)
    bTMR_TankPress_FltC         : BOOL := FALSE;      (* Isolated fault channel C *)
    bTMR_TankPress_Degraded     : BOOL := FALSE;      (* 2oo3 degraded to 1oo2 operating mode *)
    bTMR_TankPress_Tripped      : BOOL := FALSE;      (* Total loss of redundancy / triad fail *)
    rTMR_TankTemp_Voted        : REAL := 0.0;        (* Voted robust median measurement [degC] *)
    rTMR_TankTemp_Tol          : REAL := 0.10;       (* Discrepancy trip threshold [degC] *)
    rTMR_TankTemp_TimerAB_ms   : REAL := 0.0;        (* Persistent discrepancy timer AB [ms] *)
    rTMR_TankTemp_TimerBC_ms   : REAL := 0.0;        (* Persistent discrepancy timer BC [ms] *)
    rTMR_TankTemp_TimerAC_ms   : REAL := 0.0;        (* Persistent discrepancy timer AC [ms] *)
    bTMR_TankTemp_FltA         : BOOL := FALSE;      (* Isolated fault channel A *)
    bTMR_TankTemp_FltB         : BOOL := FALSE;      (* Isolated fault channel B *)
    bTMR_TankTemp_FltC         : BOOL := FALSE;      (* Isolated fault channel C *)
    bTMR_TankTemp_Degraded     : BOOL := FALSE;      (* 2oo3 degraded to 1oo2 operating mode *)
    bTMR_TankTemp_Tripped      : BOOL := FALSE;      (* Total loss of redundancy / triad fail *)
    rTMR_IsolatorPress_Voted        : REAL := 0.0;        (* Voted robust median measurement [Pa] *)
    rTMR_IsolatorPress_Tol          : REAL := 0.10;       (* Discrepancy trip threshold [Pa] *)
    rTMR_IsolatorPress_TimerAB_ms   : REAL := 0.0;        (* Persistent discrepancy timer AB [ms] *)
    rTMR_IsolatorPress_TimerBC_ms   : REAL := 0.0;        (* Persistent discrepancy timer BC [ms] *)
    rTMR_IsolatorPress_TimerAC_ms   : REAL := 0.0;        (* Persistent discrepancy timer AC [ms] *)
    bTMR_IsolatorPress_FltA         : BOOL := FALSE;      (* Isolated fault channel A *)
    bTMR_IsolatorPress_FltB         : BOOL := FALSE;      (* Isolated fault channel B *)
    bTMR_IsolatorPress_FltC         : BOOL := FALSE;      (* Isolated fault channel C *)
    bTMR_IsolatorPress_Degraded     : BOOL := FALSE;      (* 2oo3 degraded to 1oo2 operating mode *)
    bTMR_IsolatorPress_Tripped      : BOOL := FALSE;      (* Total loss of redundancy / triad fail *)
    rTMR_LN2HeaderPress_Voted        : REAL := 0.0;        (* Voted robust median measurement [bar] *)
    rTMR_LN2HeaderPress_Tol          : REAL := 0.10;       (* Discrepancy trip threshold [bar] *)
    rTMR_LN2HeaderPress_TimerAB_ms   : REAL := 0.0;        (* Persistent discrepancy timer AB [ms] *)
    rTMR_LN2HeaderPress_TimerBC_ms   : REAL := 0.0;        (* Persistent discrepancy timer BC [ms] *)
    rTMR_LN2HeaderPress_TimerAC_ms   : REAL := 0.0;        (* Persistent discrepancy timer AC [ms] *)
    bTMR_LN2HeaderPress_FltA         : BOOL := FALSE;      (* Isolated fault channel A *)
    bTMR_LN2HeaderPress_FltB         : BOOL := FALSE;      (* Isolated fault channel B *)
    bTMR_LN2HeaderPress_FltC         : BOOL := FALSE;      (* Isolated fault channel C *)
    bTMR_LN2HeaderPress_Degraded     : BOOL := FALSE;      (* 2oo3 degraded to 1oo2 operating mode *)
    bTMR_LN2HeaderPress_Tripped      : BOOL := FALSE;      (* Total loss of redundancy / triad fail *)
    rTMR_PostCapHeadspace_Voted        : REAL := 0.0;        (* Voted robust median measurement [bar] *)
    rTMR_PostCapHeadspace_Tol          : REAL := 0.10;       (* Discrepancy trip threshold [bar] *)
    rTMR_PostCapHeadspace_TimerAB_ms   : REAL := 0.0;        (* Persistent discrepancy timer AB [ms] *)
    rTMR_PostCapHeadspace_TimerBC_ms   : REAL := 0.0;        (* Persistent discrepancy timer BC [ms] *)
    rTMR_PostCapHeadspace_TimerAC_ms   : REAL := 0.0;        (* Persistent discrepancy timer AC [ms] *)
    bTMR_PostCapHeadspace_FltA         : BOOL := FALSE;      (* Isolated fault channel A *)
    bTMR_PostCapHeadspace_FltB         : BOOL := FALSE;      (* Isolated fault channel B *)
    bTMR_PostCapHeadspace_FltC         : BOOL := FALSE;      (* Isolated fault channel C *)
    bTMR_PostCapHeadspace_Degraded     : BOOL := FALSE;      (* 2oo3 degraded to 1oo2 operating mode *)
    bTMR_PostCapHeadspace_Tripped      : BOOL := FALSE;      (* Total loss of redundancy / triad fail *)
    rTMR_CIPReturnTemp_Voted        : REAL := 0.0;        (* Voted robust median measurement [degC] *)
    rTMR_CIPReturnTemp_Tol          : REAL := 0.10;       (* Discrepancy trip threshold [degC] *)
    rTMR_CIPReturnTemp_TimerAB_ms   : REAL := 0.0;        (* Persistent discrepancy timer AB [ms] *)
    rTMR_CIPReturnTemp_TimerBC_ms   : REAL := 0.0;        (* Persistent discrepancy timer BC [ms] *)
    rTMR_CIPReturnTemp_TimerAC_ms   : REAL := 0.0;        (* Persistent discrepancy timer AC [ms] *)
    bTMR_CIPReturnTemp_FltA         : BOOL := FALSE;      (* Isolated fault channel A *)
    bTMR_CIPReturnTemp_FltB         : BOOL := FALSE;      (* Isolated fault channel B *)
    bTMR_CIPReturnTemp_FltC         : BOOL := FALSE;      (* Isolated fault channel C *)
    bTMR_CIPReturnTemp_Degraded     : BOOL := FALSE;      (* 2oo3 degraded to 1oo2 operating mode *)
    bTMR_CIPReturnTemp_Tripped      : BOOL := FALSE;      (* Total loss of redundancy / triad fail *)

    (* --- 60-Valve Carousel Kinematic & Dosing Parameters --- *)
    rValveFillOffset_ms          : ARRAY[1..60] OF REAL; (* Individual valve timing calibration trim [ms] *)
    rValveDeliveredVol_mL        : ARRAY[1..60] OF REAL; (* Dynamic delivered fill volume per valve [mL] *)
    rValvePistonPos_mm           : ARRAY[1..60] OF REAL; (* Ceramic rotary piston stroke position [mm] *)
    rValveFlowRate_mL_s          : ARRAY[1..60] OF REAL; (* Instantaneous magnetic flow rate [mL/s] *)
    rValveAngleOffset_deg        : ARRAY[1..60] OF REAL; (* Turret angular mounting pitch offset [deg] *)
    rValveIntegralErr_mL         : ARRAY[1..60] OF REAL; (* Long-term drift volume bias integrator [mL] *)
    bValveActive                 : ARRAY[1..60] OF BOOL; (* Valve currently in active filling sector *)
    bValveHealthy                : ARRAY[1..60] OF BOOL; (* Individual valve health flag *)
    bValveFault                  : ARRAY[1..60] OF BOOL; (* Individual valve metering fault flag *)
    udiValveCycleCount           : ARRAY[1..60] OF UDINT;(* Individual filling valve cycle counter *)

    (* --- ANSI/ISA-18.2 Process Alarms (16 Master Process Channels) --- *)
    bAlm_TankPress_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_TankPress_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_TankPress_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_TankPress_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_TankPress_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_TankPress_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_TankPress_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_TankPress_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_TankPress_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_TankPress_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_TankTemp_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_TankTemp_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_TankTemp_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_TankTemp_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_TankTemp_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_TankTemp_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_TankTemp_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_TankTemp_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_TankTemp_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_TankTemp_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_IsolatorPress_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_IsolatorPress_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_IsolatorPress_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_IsolatorPress_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_IsolatorPress_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_IsolatorPress_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_IsolatorPress_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_IsolatorPress_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_IsolatorPress_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_IsolatorPress_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_LN2Press_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_LN2Press_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_LN2Press_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_LN2Press_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_LN2Press_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_LN2Press_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_LN2Press_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_LN2Press_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_LN2Press_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_LN2Press_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_HeadPress_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_HeadPress_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_HeadPress_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_HeadPress_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_HeadPress_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_HeadPress_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_HeadPress_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_HeadPress_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_HeadPress_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_HeadPress_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_HeadO2_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_HeadO2_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_HeadO2_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_HeadO2_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_HeadO2_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_HeadO2_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_HeadO2_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_HeadO2_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_HeadO2_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_HeadO2_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_CIPTemp_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_CIPTemp_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_CIPTemp_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_CIPTemp_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_CIPTemp_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_CIPTemp_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_CIPTemp_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_CIPTemp_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_CIPTemp_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_CIPTemp_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_CIPCond_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_CIPCond_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_CIPCond_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_CIPCond_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_CIPCond_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_CIPCond_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_CIPCond_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_CIPCond_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_CIPCond_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_CIPCond_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_DummyCupAir_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_DummyCupAir_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_DummyCupAir_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_DummyCupAir_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_DummyCupAir_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_DummyCupAir_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_DummyCupAir_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_DummyCupAir_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_DummyCupAir_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_DummyCupAir_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_HEPADP_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_HEPADP_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_HEPADP_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_HEPADP_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_HEPADP_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_HEPADP_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_HEPADP_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_HEPADP_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_HEPADP_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_HEPADP_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_VHPConc_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_VHPConc_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_VHPConc_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_VHPConc_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_VHPConc_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_VHPConc_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_VHPConc_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_VHPConc_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_VHPConc_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_VHPConc_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_SteamPress_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_SteamPress_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_SteamPress_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_SteamPress_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_SteamPress_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_SteamPress_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_SteamPress_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_SteamPress_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_SteamPress_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_SteamPress_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_InfeedFlow_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_InfeedFlow_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_InfeedFlow_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_InfeedFlow_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_InfeedFlow_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_InfeedFlow_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_InfeedFlow_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_InfeedFlow_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_InfeedFlow_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_InfeedFlow_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_CapperSpd_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_CapperSpd_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_CapperSpd_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_CapperSpd_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_CapperSpd_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_CapperSpd_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_CapperSpd_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_CapperSpd_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_CapperSpd_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_CapperSpd_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_LN2Level_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_LN2Level_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_LN2Level_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_LN2Level_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_LN2Level_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_LN2Level_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_LN2Level_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_LN2Level_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_LN2Level_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_LN2Level_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)
    bAlm_TurretTrq_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_TurretTrq_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_TurretTrq_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_TurretTrq_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_TurretTrq_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_TurretTrq_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_TurretTrq_DebHH_ms        : REAL := 0.0;        (* High-High debounce timer [ms] *)
    rAlm_TurretTrq_DebH_ms         : REAL := 0.0;        (* High debounce timer [ms] *)
    rAlm_TurretTrq_DebL_ms         : REAL := 0.0;        (* Low debounce timer [ms] *)
    rAlm_TurretTrq_DebLL_ms        : REAL := 0.0;        (* Low-Low debounce timer [ms] *)

    (* --- Individual 60-Valve ISA-18.2 Defect & Reject Alarm Flags --- *)
    bAlm_V01_VolHH             : BOOL := FALSE;      (* Valve 01 Overfill volume HH trip *)
    bAlm_V01_VolLL             : BOOL := FALSE;      (* Valve 01 Underfill volume LL trip *)
    bAlm_V01_PistonJam         : BOOL := FALSE;      (* Valve 01 Ceramic piston kinematic jam *)
    bAlm_V01_DripLeak          : BOOL := FALSE;      (* Valve 01 Nozzle drip / seal leak *)
    bOutV01_RejectFlag         : BOOL := FALSE;      (* Valve 01 Downstream starwheel reject flag *)
    rV01_PeakDose_mL           : REAL := 500.0;      (* Valve 01 Peak captured dose [mL] *)
    bAlm_V02_VolHH             : BOOL := FALSE;      (* Valve 02 Overfill volume HH trip *)
    bAlm_V02_VolLL             : BOOL := FALSE;      (* Valve 02 Underfill volume LL trip *)
    bAlm_V02_PistonJam         : BOOL := FALSE;      (* Valve 02 Ceramic piston kinematic jam *)
    bAlm_V02_DripLeak          : BOOL := FALSE;      (* Valve 02 Nozzle drip / seal leak *)
    bOutV02_RejectFlag         : BOOL := FALSE;      (* Valve 02 Downstream starwheel reject flag *)
    rV02_PeakDose_mL           : REAL := 500.0;      (* Valve 02 Peak captured dose [mL] *)
    bAlm_V03_VolHH             : BOOL := FALSE;      (* Valve 03 Overfill volume HH trip *)
    bAlm_V03_VolLL             : BOOL := FALSE;      (* Valve 03 Underfill volume LL trip *)
    bAlm_V03_PistonJam         : BOOL := FALSE;      (* Valve 03 Ceramic piston kinematic jam *)
    bAlm_V03_DripLeak          : BOOL := FALSE;      (* Valve 03 Nozzle drip / seal leak *)
    bOutV03_RejectFlag         : BOOL := FALSE;      (* Valve 03 Downstream starwheel reject flag *)
    rV03_PeakDose_mL           : REAL := 500.0;      (* Valve 03 Peak captured dose [mL] *)
    bAlm_V04_VolHH             : BOOL := FALSE;      (* Valve 04 Overfill volume HH trip *)
    bAlm_V04_VolLL             : BOOL := FALSE;      (* Valve 04 Underfill volume LL trip *)
    bAlm_V04_PistonJam         : BOOL := FALSE;      (* Valve 04 Ceramic piston kinematic jam *)
    bAlm_V04_DripLeak          : BOOL := FALSE;      (* Valve 04 Nozzle drip / seal leak *)
    bOutV04_RejectFlag         : BOOL := FALSE;      (* Valve 04 Downstream starwheel reject flag *)
    rV04_PeakDose_mL           : REAL := 500.0;      (* Valve 04 Peak captured dose [mL] *)
    bAlm_V05_VolHH             : BOOL := FALSE;      (* Valve 05 Overfill volume HH trip *)
    bAlm_V05_VolLL             : BOOL := FALSE;      (* Valve 05 Underfill volume LL trip *)
    bAlm_V05_PistonJam         : BOOL := FALSE;      (* Valve 05 Ceramic piston kinematic jam *)
    bAlm_V05_DripLeak          : BOOL := FALSE;      (* Valve 05 Nozzle drip / seal leak *)
    bOutV05_RejectFlag         : BOOL := FALSE;      (* Valve 05 Downstream starwheel reject flag *)
    rV05_PeakDose_mL           : REAL := 500.0;      (* Valve 05 Peak captured dose [mL] *)
    bAlm_V06_VolHH             : BOOL := FALSE;      (* Valve 06 Overfill volume HH trip *)
    bAlm_V06_VolLL             : BOOL := FALSE;      (* Valve 06 Underfill volume LL trip *)
    bAlm_V06_PistonJam         : BOOL := FALSE;      (* Valve 06 Ceramic piston kinematic jam *)
    bAlm_V06_DripLeak          : BOOL := FALSE;      (* Valve 06 Nozzle drip / seal leak *)
    bOutV06_RejectFlag         : BOOL := FALSE;      (* Valve 06 Downstream starwheel reject flag *)
    rV06_PeakDose_mL           : REAL := 500.0;      (* Valve 06 Peak captured dose [mL] *)
    bAlm_V07_VolHH             : BOOL := FALSE;      (* Valve 07 Overfill volume HH trip *)
    bAlm_V07_VolLL             : BOOL := FALSE;      (* Valve 07 Underfill volume LL trip *)
    bAlm_V07_PistonJam         : BOOL := FALSE;      (* Valve 07 Ceramic piston kinematic jam *)
    bAlm_V07_DripLeak          : BOOL := FALSE;      (* Valve 07 Nozzle drip / seal leak *)
    bOutV07_RejectFlag         : BOOL := FALSE;      (* Valve 07 Downstream starwheel reject flag *)
    rV07_PeakDose_mL           : REAL := 500.0;      (* Valve 07 Peak captured dose [mL] *)
    bAlm_V08_VolHH             : BOOL := FALSE;      (* Valve 08 Overfill volume HH trip *)
    bAlm_V08_VolLL             : BOOL := FALSE;      (* Valve 08 Underfill volume LL trip *)
    bAlm_V08_PistonJam         : BOOL := FALSE;      (* Valve 08 Ceramic piston kinematic jam *)
    bAlm_V08_DripLeak          : BOOL := FALSE;      (* Valve 08 Nozzle drip / seal leak *)
    bOutV08_RejectFlag         : BOOL := FALSE;      (* Valve 08 Downstream starwheel reject flag *)
    rV08_PeakDose_mL           : REAL := 500.0;      (* Valve 08 Peak captured dose [mL] *)
    bAlm_V09_VolHH             : BOOL := FALSE;      (* Valve 09 Overfill volume HH trip *)
    bAlm_V09_VolLL             : BOOL := FALSE;      (* Valve 09 Underfill volume LL trip *)
    bAlm_V09_PistonJam         : BOOL := FALSE;      (* Valve 09 Ceramic piston kinematic jam *)
    bAlm_V09_DripLeak          : BOOL := FALSE;      (* Valve 09 Nozzle drip / seal leak *)
    bOutV09_RejectFlag         : BOOL := FALSE;      (* Valve 09 Downstream starwheel reject flag *)
    rV09_PeakDose_mL           : REAL := 500.0;      (* Valve 09 Peak captured dose [mL] *)
    bAlm_V10_VolHH             : BOOL := FALSE;      (* Valve 10 Overfill volume HH trip *)
    bAlm_V10_VolLL             : BOOL := FALSE;      (* Valve 10 Underfill volume LL trip *)
    bAlm_V10_PistonJam         : BOOL := FALSE;      (* Valve 10 Ceramic piston kinematic jam *)
    bAlm_V10_DripLeak          : BOOL := FALSE;      (* Valve 10 Nozzle drip / seal leak *)
    bOutV10_RejectFlag         : BOOL := FALSE;      (* Valve 10 Downstream starwheel reject flag *)
    rV10_PeakDose_mL           : REAL := 500.0;      (* Valve 10 Peak captured dose [mL] *)
    bAlm_V11_VolHH             : BOOL := FALSE;      (* Valve 11 Overfill volume HH trip *)
    bAlm_V11_VolLL             : BOOL := FALSE;      (* Valve 11 Underfill volume LL trip *)
    bAlm_V11_PistonJam         : BOOL := FALSE;      (* Valve 11 Ceramic piston kinematic jam *)
    bAlm_V11_DripLeak          : BOOL := FALSE;      (* Valve 11 Nozzle drip / seal leak *)
    bOutV11_RejectFlag         : BOOL := FALSE;      (* Valve 11 Downstream starwheel reject flag *)
    rV11_PeakDose_mL           : REAL := 500.0;      (* Valve 11 Peak captured dose [mL] *)
    bAlm_V12_VolHH             : BOOL := FALSE;      (* Valve 12 Overfill volume HH trip *)
    bAlm_V12_VolLL             : BOOL := FALSE;      (* Valve 12 Underfill volume LL trip *)
    bAlm_V12_PistonJam         : BOOL := FALSE;      (* Valve 12 Ceramic piston kinematic jam *)
    bAlm_V12_DripLeak          : BOOL := FALSE;      (* Valve 12 Nozzle drip / seal leak *)
    bOutV12_RejectFlag         : BOOL := FALSE;      (* Valve 12 Downstream starwheel reject flag *)
    rV12_PeakDose_mL           : REAL := 500.0;      (* Valve 12 Peak captured dose [mL] *)
    bAlm_V13_VolHH             : BOOL := FALSE;      (* Valve 13 Overfill volume HH trip *)
    bAlm_V13_VolLL             : BOOL := FALSE;      (* Valve 13 Underfill volume LL trip *)
    bAlm_V13_PistonJam         : BOOL := FALSE;      (* Valve 13 Ceramic piston kinematic jam *)
    bAlm_V13_DripLeak          : BOOL := FALSE;      (* Valve 13 Nozzle drip / seal leak *)
    bOutV13_RejectFlag         : BOOL := FALSE;      (* Valve 13 Downstream starwheel reject flag *)
    rV13_PeakDose_mL           : REAL := 500.0;      (* Valve 13 Peak captured dose [mL] *)
    bAlm_V14_VolHH             : BOOL := FALSE;      (* Valve 14 Overfill volume HH trip *)
    bAlm_V14_VolLL             : BOOL := FALSE;      (* Valve 14 Underfill volume LL trip *)
    bAlm_V14_PistonJam         : BOOL := FALSE;      (* Valve 14 Ceramic piston kinematic jam *)
    bAlm_V14_DripLeak          : BOOL := FALSE;      (* Valve 14 Nozzle drip / seal leak *)
    bOutV14_RejectFlag         : BOOL := FALSE;      (* Valve 14 Downstream starwheel reject flag *)
    rV14_PeakDose_mL           : REAL := 500.0;      (* Valve 14 Peak captured dose [mL] *)
    bAlm_V15_VolHH             : BOOL := FALSE;      (* Valve 15 Overfill volume HH trip *)
    bAlm_V15_VolLL             : BOOL := FALSE;      (* Valve 15 Underfill volume LL trip *)
    bAlm_V15_PistonJam         : BOOL := FALSE;      (* Valve 15 Ceramic piston kinematic jam *)
    bAlm_V15_DripLeak          : BOOL := FALSE;      (* Valve 15 Nozzle drip / seal leak *)
    bOutV15_RejectFlag         : BOOL := FALSE;      (* Valve 15 Downstream starwheel reject flag *)
    rV15_PeakDose_mL           : REAL := 500.0;      (* Valve 15 Peak captured dose [mL] *)
    bAlm_V16_VolHH             : BOOL := FALSE;      (* Valve 16 Overfill volume HH trip *)
    bAlm_V16_VolLL             : BOOL := FALSE;      (* Valve 16 Underfill volume LL trip *)
    bAlm_V16_PistonJam         : BOOL := FALSE;      (* Valve 16 Ceramic piston kinematic jam *)
    bAlm_V16_DripLeak          : BOOL := FALSE;      (* Valve 16 Nozzle drip / seal leak *)
    bOutV16_RejectFlag         : BOOL := FALSE;      (* Valve 16 Downstream starwheel reject flag *)
    rV16_PeakDose_mL           : REAL := 500.0;      (* Valve 16 Peak captured dose [mL] *)
    bAlm_V17_VolHH             : BOOL := FALSE;      (* Valve 17 Overfill volume HH trip *)
    bAlm_V17_VolLL             : BOOL := FALSE;      (* Valve 17 Underfill volume LL trip *)
    bAlm_V17_PistonJam         : BOOL := FALSE;      (* Valve 17 Ceramic piston kinematic jam *)
    bAlm_V17_DripLeak          : BOOL := FALSE;      (* Valve 17 Nozzle drip / seal leak *)
    bOutV17_RejectFlag         : BOOL := FALSE;      (* Valve 17 Downstream starwheel reject flag *)
    rV17_PeakDose_mL           : REAL := 500.0;      (* Valve 17 Peak captured dose [mL] *)
    bAlm_V18_VolHH             : BOOL := FALSE;      (* Valve 18 Overfill volume HH trip *)
    bAlm_V18_VolLL             : BOOL := FALSE;      (* Valve 18 Underfill volume LL trip *)
    bAlm_V18_PistonJam         : BOOL := FALSE;      (* Valve 18 Ceramic piston kinematic jam *)
    bAlm_V18_DripLeak          : BOOL := FALSE;      (* Valve 18 Nozzle drip / seal leak *)
    bOutV18_RejectFlag         : BOOL := FALSE;      (* Valve 18 Downstream starwheel reject flag *)
    rV18_PeakDose_mL           : REAL := 500.0;      (* Valve 18 Peak captured dose [mL] *)
    bAlm_V19_VolHH             : BOOL := FALSE;      (* Valve 19 Overfill volume HH trip *)
    bAlm_V19_VolLL             : BOOL := FALSE;      (* Valve 19 Underfill volume LL trip *)
    bAlm_V19_PistonJam         : BOOL := FALSE;      (* Valve 19 Ceramic piston kinematic jam *)
    bAlm_V19_DripLeak          : BOOL := FALSE;      (* Valve 19 Nozzle drip / seal leak *)
    bOutV19_RejectFlag         : BOOL := FALSE;      (* Valve 19 Downstream starwheel reject flag *)
    rV19_PeakDose_mL           : REAL := 500.0;      (* Valve 19 Peak captured dose [mL] *)
    bAlm_V20_VolHH             : BOOL := FALSE;      (* Valve 20 Overfill volume HH trip *)
    bAlm_V20_VolLL             : BOOL := FALSE;      (* Valve 20 Underfill volume LL trip *)
    bAlm_V20_PistonJam         : BOOL := FALSE;      (* Valve 20 Ceramic piston kinematic jam *)
    bAlm_V20_DripLeak          : BOOL := FALSE;      (* Valve 20 Nozzle drip / seal leak *)
    bOutV20_RejectFlag         : BOOL := FALSE;      (* Valve 20 Downstream starwheel reject flag *)
    rV20_PeakDose_mL           : REAL := 500.0;      (* Valve 20 Peak captured dose [mL] *)
    bAlm_V21_VolHH             : BOOL := FALSE;      (* Valve 21 Overfill volume HH trip *)
    bAlm_V21_VolLL             : BOOL := FALSE;      (* Valve 21 Underfill volume LL trip *)
    bAlm_V21_PistonJam         : BOOL := FALSE;      (* Valve 21 Ceramic piston kinematic jam *)
    bAlm_V21_DripLeak          : BOOL := FALSE;      (* Valve 21 Nozzle drip / seal leak *)
    bOutV21_RejectFlag         : BOOL := FALSE;      (* Valve 21 Downstream starwheel reject flag *)
    rV21_PeakDose_mL           : REAL := 500.0;      (* Valve 21 Peak captured dose [mL] *)
    bAlm_V22_VolHH             : BOOL := FALSE;      (* Valve 22 Overfill volume HH trip *)
    bAlm_V22_VolLL             : BOOL := FALSE;      (* Valve 22 Underfill volume LL trip *)
    bAlm_V22_PistonJam         : BOOL := FALSE;      (* Valve 22 Ceramic piston kinematic jam *)
    bAlm_V22_DripLeak          : BOOL := FALSE;      (* Valve 22 Nozzle drip / seal leak *)
    bOutV22_RejectFlag         : BOOL := FALSE;      (* Valve 22 Downstream starwheel reject flag *)
    rV22_PeakDose_mL           : REAL := 500.0;      (* Valve 22 Peak captured dose [mL] *)
    bAlm_V23_VolHH             : BOOL := FALSE;      (* Valve 23 Overfill volume HH trip *)
    bAlm_V23_VolLL             : BOOL := FALSE;      (* Valve 23 Underfill volume LL trip *)
    bAlm_V23_PistonJam         : BOOL := FALSE;      (* Valve 23 Ceramic piston kinematic jam *)
    bAlm_V23_DripLeak          : BOOL := FALSE;      (* Valve 23 Nozzle drip / seal leak *)
    bOutV23_RejectFlag         : BOOL := FALSE;      (* Valve 23 Downstream starwheel reject flag *)
    rV23_PeakDose_mL           : REAL := 500.0;      (* Valve 23 Peak captured dose [mL] *)
    bAlm_V24_VolHH             : BOOL := FALSE;      (* Valve 24 Overfill volume HH trip *)
    bAlm_V24_VolLL             : BOOL := FALSE;      (* Valve 24 Underfill volume LL trip *)
    bAlm_V24_PistonJam         : BOOL := FALSE;      (* Valve 24 Ceramic piston kinematic jam *)
    bAlm_V24_DripLeak          : BOOL := FALSE;      (* Valve 24 Nozzle drip / seal leak *)
    bOutV24_RejectFlag         : BOOL := FALSE;      (* Valve 24 Downstream starwheel reject flag *)
    rV24_PeakDose_mL           : REAL := 500.0;      (* Valve 24 Peak captured dose [mL] *)
    bAlm_V25_VolHH             : BOOL := FALSE;      (* Valve 25 Overfill volume HH trip *)
    bAlm_V25_VolLL             : BOOL := FALSE;      (* Valve 25 Underfill volume LL trip *)
    bAlm_V25_PistonJam         : BOOL := FALSE;      (* Valve 25 Ceramic piston kinematic jam *)
    bAlm_V25_DripLeak          : BOOL := FALSE;      (* Valve 25 Nozzle drip / seal leak *)
    bOutV25_RejectFlag         : BOOL := FALSE;      (* Valve 25 Downstream starwheel reject flag *)
    rV25_PeakDose_mL           : REAL := 500.0;      (* Valve 25 Peak captured dose [mL] *)
    bAlm_V26_VolHH             : BOOL := FALSE;      (* Valve 26 Overfill volume HH trip *)
    bAlm_V26_VolLL             : BOOL := FALSE;      (* Valve 26 Underfill volume LL trip *)
    bAlm_V26_PistonJam         : BOOL := FALSE;      (* Valve 26 Ceramic piston kinematic jam *)
    bAlm_V26_DripLeak          : BOOL := FALSE;      (* Valve 26 Nozzle drip / seal leak *)
    bOutV26_RejectFlag         : BOOL := FALSE;      (* Valve 26 Downstream starwheel reject flag *)
    rV26_PeakDose_mL           : REAL := 500.0;      (* Valve 26 Peak captured dose [mL] *)
    bAlm_V27_VolHH             : BOOL := FALSE;      (* Valve 27 Overfill volume HH trip *)
    bAlm_V27_VolLL             : BOOL := FALSE;      (* Valve 27 Underfill volume LL trip *)
    bAlm_V27_PistonJam         : BOOL := FALSE;      (* Valve 27 Ceramic piston kinematic jam *)
    bAlm_V27_DripLeak          : BOOL := FALSE;      (* Valve 27 Nozzle drip / seal leak *)
    bOutV27_RejectFlag         : BOOL := FALSE;      (* Valve 27 Downstream starwheel reject flag *)
    rV27_PeakDose_mL           : REAL := 500.0;      (* Valve 27 Peak captured dose [mL] *)
    bAlm_V28_VolHH             : BOOL := FALSE;      (* Valve 28 Overfill volume HH trip *)
    bAlm_V28_VolLL             : BOOL := FALSE;      (* Valve 28 Underfill volume LL trip *)
    bAlm_V28_PistonJam         : BOOL := FALSE;      (* Valve 28 Ceramic piston kinematic jam *)
    bAlm_V28_DripLeak          : BOOL := FALSE;      (* Valve 28 Nozzle drip / seal leak *)
    bOutV28_RejectFlag         : BOOL := FALSE;      (* Valve 28 Downstream starwheel reject flag *)
    rV28_PeakDose_mL           : REAL := 500.0;      (* Valve 28 Peak captured dose [mL] *)
    bAlm_V29_VolHH             : BOOL := FALSE;      (* Valve 29 Overfill volume HH trip *)
    bAlm_V29_VolLL             : BOOL := FALSE;      (* Valve 29 Underfill volume LL trip *)
    bAlm_V29_PistonJam         : BOOL := FALSE;      (* Valve 29 Ceramic piston kinematic jam *)
    bAlm_V29_DripLeak          : BOOL := FALSE;      (* Valve 29 Nozzle drip / seal leak *)
    bOutV29_RejectFlag         : BOOL := FALSE;      (* Valve 29 Downstream starwheel reject flag *)
    rV29_PeakDose_mL           : REAL := 500.0;      (* Valve 29 Peak captured dose [mL] *)
    bAlm_V30_VolHH             : BOOL := FALSE;      (* Valve 30 Overfill volume HH trip *)
    bAlm_V30_VolLL             : BOOL := FALSE;      (* Valve 30 Underfill volume LL trip *)
    bAlm_V30_PistonJam         : BOOL := FALSE;      (* Valve 30 Ceramic piston kinematic jam *)
    bAlm_V30_DripLeak          : BOOL := FALSE;      (* Valve 30 Nozzle drip / seal leak *)
    bOutV30_RejectFlag         : BOOL := FALSE;      (* Valve 30 Downstream starwheel reject flag *)
    rV30_PeakDose_mL           : REAL := 500.0;      (* Valve 30 Peak captured dose [mL] *)
    bAlm_V31_VolHH             : BOOL := FALSE;      (* Valve 31 Overfill volume HH trip *)
    bAlm_V31_VolLL             : BOOL := FALSE;      (* Valve 31 Underfill volume LL trip *)
    bAlm_V31_PistonJam         : BOOL := FALSE;      (* Valve 31 Ceramic piston kinematic jam *)
    bAlm_V31_DripLeak          : BOOL := FALSE;      (* Valve 31 Nozzle drip / seal leak *)
    bOutV31_RejectFlag         : BOOL := FALSE;      (* Valve 31 Downstream starwheel reject flag *)
    rV31_PeakDose_mL           : REAL := 500.0;      (* Valve 31 Peak captured dose [mL] *)
    bAlm_V32_VolHH             : BOOL := FALSE;      (* Valve 32 Overfill volume HH trip *)
    bAlm_V32_VolLL             : BOOL := FALSE;      (* Valve 32 Underfill volume LL trip *)
    bAlm_V32_PistonJam         : BOOL := FALSE;      (* Valve 32 Ceramic piston kinematic jam *)
    bAlm_V32_DripLeak          : BOOL := FALSE;      (* Valve 32 Nozzle drip / seal leak *)
    bOutV32_RejectFlag         : BOOL := FALSE;      (* Valve 32 Downstream starwheel reject flag *)
    rV32_PeakDose_mL           : REAL := 500.0;      (* Valve 32 Peak captured dose [mL] *)
    bAlm_V33_VolHH             : BOOL := FALSE;      (* Valve 33 Overfill volume HH trip *)
    bAlm_V33_VolLL             : BOOL := FALSE;      (* Valve 33 Underfill volume LL trip *)
    bAlm_V33_PistonJam         : BOOL := FALSE;      (* Valve 33 Ceramic piston kinematic jam *)
    bAlm_V33_DripLeak          : BOOL := FALSE;      (* Valve 33 Nozzle drip / seal leak *)
    bOutV33_RejectFlag         : BOOL := FALSE;      (* Valve 33 Downstream starwheel reject flag *)
    rV33_PeakDose_mL           : REAL := 500.0;      (* Valve 33 Peak captured dose [mL] *)
    bAlm_V34_VolHH             : BOOL := FALSE;      (* Valve 34 Overfill volume HH trip *)
    bAlm_V34_VolLL             : BOOL := FALSE;      (* Valve 34 Underfill volume LL trip *)
    bAlm_V34_PistonJam         : BOOL := FALSE;      (* Valve 34 Ceramic piston kinematic jam *)
    bAlm_V34_DripLeak          : BOOL := FALSE;      (* Valve 34 Nozzle drip / seal leak *)
    bOutV34_RejectFlag         : BOOL := FALSE;      (* Valve 34 Downstream starwheel reject flag *)
    rV34_PeakDose_mL           : REAL := 500.0;      (* Valve 34 Peak captured dose [mL] *)
    bAlm_V35_VolHH             : BOOL := FALSE;      (* Valve 35 Overfill volume HH trip *)
    bAlm_V35_VolLL             : BOOL := FALSE;      (* Valve 35 Underfill volume LL trip *)
    bAlm_V35_PistonJam         : BOOL := FALSE;      (* Valve 35 Ceramic piston kinematic jam *)
    bAlm_V35_DripLeak          : BOOL := FALSE;      (* Valve 35 Nozzle drip / seal leak *)
    bOutV35_RejectFlag         : BOOL := FALSE;      (* Valve 35 Downstream starwheel reject flag *)
    rV35_PeakDose_mL           : REAL := 500.0;      (* Valve 35 Peak captured dose [mL] *)
    bAlm_V36_VolHH             : BOOL := FALSE;      (* Valve 36 Overfill volume HH trip *)
    bAlm_V36_VolLL             : BOOL := FALSE;      (* Valve 36 Underfill volume LL trip *)
    bAlm_V36_PistonJam         : BOOL := FALSE;      (* Valve 36 Ceramic piston kinematic jam *)
    bAlm_V36_DripLeak          : BOOL := FALSE;      (* Valve 36 Nozzle drip / seal leak *)
    bOutV36_RejectFlag         : BOOL := FALSE;      (* Valve 36 Downstream starwheel reject flag *)
    rV36_PeakDose_mL           : REAL := 500.0;      (* Valve 36 Peak captured dose [mL] *)
    bAlm_V37_VolHH             : BOOL := FALSE;      (* Valve 37 Overfill volume HH trip *)
    bAlm_V37_VolLL             : BOOL := FALSE;      (* Valve 37 Underfill volume LL trip *)
    bAlm_V37_PistonJam         : BOOL := FALSE;      (* Valve 37 Ceramic piston kinematic jam *)
    bAlm_V37_DripLeak          : BOOL := FALSE;      (* Valve 37 Nozzle drip / seal leak *)
    bOutV37_RejectFlag         : BOOL := FALSE;      (* Valve 37 Downstream starwheel reject flag *)
    rV37_PeakDose_mL           : REAL := 500.0;      (* Valve 37 Peak captured dose [mL] *)
    bAlm_V38_VolHH             : BOOL := FALSE;      (* Valve 38 Overfill volume HH trip *)
    bAlm_V38_VolLL             : BOOL := FALSE;      (* Valve 38 Underfill volume LL trip *)
    bAlm_V38_PistonJam         : BOOL := FALSE;      (* Valve 38 Ceramic piston kinematic jam *)
    bAlm_V38_DripLeak          : BOOL := FALSE;      (* Valve 38 Nozzle drip / seal leak *)
    bOutV38_RejectFlag         : BOOL := FALSE;      (* Valve 38 Downstream starwheel reject flag *)
    rV38_PeakDose_mL           : REAL := 500.0;      (* Valve 38 Peak captured dose [mL] *)
    bAlm_V39_VolHH             : BOOL := FALSE;      (* Valve 39 Overfill volume HH trip *)
    bAlm_V39_VolLL             : BOOL := FALSE;      (* Valve 39 Underfill volume LL trip *)
    bAlm_V39_PistonJam         : BOOL := FALSE;      (* Valve 39 Ceramic piston kinematic jam *)
    bAlm_V39_DripLeak          : BOOL := FALSE;      (* Valve 39 Nozzle drip / seal leak *)
    bOutV39_RejectFlag         : BOOL := FALSE;      (* Valve 39 Downstream starwheel reject flag *)
    rV39_PeakDose_mL           : REAL := 500.0;      (* Valve 39 Peak captured dose [mL] *)
    bAlm_V40_VolHH             : BOOL := FALSE;      (* Valve 40 Overfill volume HH trip *)
    bAlm_V40_VolLL             : BOOL := FALSE;      (* Valve 40 Underfill volume LL trip *)
    bAlm_V40_PistonJam         : BOOL := FALSE;      (* Valve 40 Ceramic piston kinematic jam *)
    bAlm_V40_DripLeak          : BOOL := FALSE;      (* Valve 40 Nozzle drip / seal leak *)
    bOutV40_RejectFlag         : BOOL := FALSE;      (* Valve 40 Downstream starwheel reject flag *)
    rV40_PeakDose_mL           : REAL := 500.0;      (* Valve 40 Peak captured dose [mL] *)
    bAlm_V41_VolHH             : BOOL := FALSE;      (* Valve 41 Overfill volume HH trip *)
    bAlm_V41_VolLL             : BOOL := FALSE;      (* Valve 41 Underfill volume LL trip *)
    bAlm_V41_PistonJam         : BOOL := FALSE;      (* Valve 41 Ceramic piston kinematic jam *)
    bAlm_V41_DripLeak          : BOOL := FALSE;      (* Valve 41 Nozzle drip / seal leak *)
    bOutV41_RejectFlag         : BOOL := FALSE;      (* Valve 41 Downstream starwheel reject flag *)
    rV41_PeakDose_mL           : REAL := 500.0;      (* Valve 41 Peak captured dose [mL] *)
    bAlm_V42_VolHH             : BOOL := FALSE;      (* Valve 42 Overfill volume HH trip *)
    bAlm_V42_VolLL             : BOOL := FALSE;      (* Valve 42 Underfill volume LL trip *)
    bAlm_V42_PistonJam         : BOOL := FALSE;      (* Valve 42 Ceramic piston kinematic jam *)
    bAlm_V42_DripLeak          : BOOL := FALSE;      (* Valve 42 Nozzle drip / seal leak *)
    bOutV42_RejectFlag         : BOOL := FALSE;      (* Valve 42 Downstream starwheel reject flag *)
    rV42_PeakDose_mL           : REAL := 500.0;      (* Valve 42 Peak captured dose [mL] *)
    bAlm_V43_VolHH             : BOOL := FALSE;      (* Valve 43 Overfill volume HH trip *)
    bAlm_V43_VolLL             : BOOL := FALSE;      (* Valve 43 Underfill volume LL trip *)
    bAlm_V43_PistonJam         : BOOL := FALSE;      (* Valve 43 Ceramic piston kinematic jam *)
    bAlm_V43_DripLeak          : BOOL := FALSE;      (* Valve 43 Nozzle drip / seal leak *)
    bOutV43_RejectFlag         : BOOL := FALSE;      (* Valve 43 Downstream starwheel reject flag *)
    rV43_PeakDose_mL           : REAL := 500.0;      (* Valve 43 Peak captured dose [mL] *)
    bAlm_V44_VolHH             : BOOL := FALSE;      (* Valve 44 Overfill volume HH trip *)
    bAlm_V44_VolLL             : BOOL := FALSE;      (* Valve 44 Underfill volume LL trip *)
    bAlm_V44_PistonJam         : BOOL := FALSE;      (* Valve 44 Ceramic piston kinematic jam *)
    bAlm_V44_DripLeak          : BOOL := FALSE;      (* Valve 44 Nozzle drip / seal leak *)
    bOutV44_RejectFlag         : BOOL := FALSE;      (* Valve 44 Downstream starwheel reject flag *)
    rV44_PeakDose_mL           : REAL := 500.0;      (* Valve 44 Peak captured dose [mL] *)
    bAlm_V45_VolHH             : BOOL := FALSE;      (* Valve 45 Overfill volume HH trip *)
    bAlm_V45_VolLL             : BOOL := FALSE;      (* Valve 45 Underfill volume LL trip *)
    bAlm_V45_PistonJam         : BOOL := FALSE;      (* Valve 45 Ceramic piston kinematic jam *)
    bAlm_V45_DripLeak          : BOOL := FALSE;      (* Valve 45 Nozzle drip / seal leak *)
    bOutV45_RejectFlag         : BOOL := FALSE;      (* Valve 45 Downstream starwheel reject flag *)
    rV45_PeakDose_mL           : REAL := 500.0;      (* Valve 45 Peak captured dose [mL] *)
    bAlm_V46_VolHH             : BOOL := FALSE;      (* Valve 46 Overfill volume HH trip *)
    bAlm_V46_VolLL             : BOOL := FALSE;      (* Valve 46 Underfill volume LL trip *)
    bAlm_V46_PistonJam         : BOOL := FALSE;      (* Valve 46 Ceramic piston kinematic jam *)
    bAlm_V46_DripLeak          : BOOL := FALSE;      (* Valve 46 Nozzle drip / seal leak *)
    bOutV46_RejectFlag         : BOOL := FALSE;      (* Valve 46 Downstream starwheel reject flag *)
    rV46_PeakDose_mL           : REAL := 500.0;      (* Valve 46 Peak captured dose [mL] *)
    bAlm_V47_VolHH             : BOOL := FALSE;      (* Valve 47 Overfill volume HH trip *)
    bAlm_V47_VolLL             : BOOL := FALSE;      (* Valve 47 Underfill volume LL trip *)
    bAlm_V47_PistonJam         : BOOL := FALSE;      (* Valve 47 Ceramic piston kinematic jam *)
    bAlm_V47_DripLeak          : BOOL := FALSE;      (* Valve 47 Nozzle drip / seal leak *)
    bOutV47_RejectFlag         : BOOL := FALSE;      (* Valve 47 Downstream starwheel reject flag *)
    rV47_PeakDose_mL           : REAL := 500.0;      (* Valve 47 Peak captured dose [mL] *)
    bAlm_V48_VolHH             : BOOL := FALSE;      (* Valve 48 Overfill volume HH trip *)
    bAlm_V48_VolLL             : BOOL := FALSE;      (* Valve 48 Underfill volume LL trip *)
    bAlm_V48_PistonJam         : BOOL := FALSE;      (* Valve 48 Ceramic piston kinematic jam *)
    bAlm_V48_DripLeak          : BOOL := FALSE;      (* Valve 48 Nozzle drip / seal leak *)
    bOutV48_RejectFlag         : BOOL := FALSE;      (* Valve 48 Downstream starwheel reject flag *)
    rV48_PeakDose_mL           : REAL := 500.0;      (* Valve 48 Peak captured dose [mL] *)
    bAlm_V49_VolHH             : BOOL := FALSE;      (* Valve 49 Overfill volume HH trip *)
    bAlm_V49_VolLL             : BOOL := FALSE;      (* Valve 49 Underfill volume LL trip *)
    bAlm_V49_PistonJam         : BOOL := FALSE;      (* Valve 49 Ceramic piston kinematic jam *)
    bAlm_V49_DripLeak          : BOOL := FALSE;      (* Valve 49 Nozzle drip / seal leak *)
    bOutV49_RejectFlag         : BOOL := FALSE;      (* Valve 49 Downstream starwheel reject flag *)
    rV49_PeakDose_mL           : REAL := 500.0;      (* Valve 49 Peak captured dose [mL] *)
    bAlm_V50_VolHH             : BOOL := FALSE;      (* Valve 50 Overfill volume HH trip *)
    bAlm_V50_VolLL             : BOOL := FALSE;      (* Valve 50 Underfill volume LL trip *)
    bAlm_V50_PistonJam         : BOOL := FALSE;      (* Valve 50 Ceramic piston kinematic jam *)
    bAlm_V50_DripLeak          : BOOL := FALSE;      (* Valve 50 Nozzle drip / seal leak *)
    bOutV50_RejectFlag         : BOOL := FALSE;      (* Valve 50 Downstream starwheel reject flag *)
    rV50_PeakDose_mL           : REAL := 500.0;      (* Valve 50 Peak captured dose [mL] *)
    bAlm_V51_VolHH             : BOOL := FALSE;      (* Valve 51 Overfill volume HH trip *)
    bAlm_V51_VolLL             : BOOL := FALSE;      (* Valve 51 Underfill volume LL trip *)
    bAlm_V51_PistonJam         : BOOL := FALSE;      (* Valve 51 Ceramic piston kinematic jam *)
    bAlm_V51_DripLeak          : BOOL := FALSE;      (* Valve 51 Nozzle drip / seal leak *)
    bOutV51_RejectFlag         : BOOL := FALSE;      (* Valve 51 Downstream starwheel reject flag *)
    rV51_PeakDose_mL           : REAL := 500.0;      (* Valve 51 Peak captured dose [mL] *)
    bAlm_V52_VolHH             : BOOL := FALSE;      (* Valve 52 Overfill volume HH trip *)
    bAlm_V52_VolLL             : BOOL := FALSE;      (* Valve 52 Underfill volume LL trip *)
    bAlm_V52_PistonJam         : BOOL := FALSE;      (* Valve 52 Ceramic piston kinematic jam *)
    bAlm_V52_DripLeak          : BOOL := FALSE;      (* Valve 52 Nozzle drip / seal leak *)
    bOutV52_RejectFlag         : BOOL := FALSE;      (* Valve 52 Downstream starwheel reject flag *)
    rV52_PeakDose_mL           : REAL := 500.0;      (* Valve 52 Peak captured dose [mL] *)
    bAlm_V53_VolHH             : BOOL := FALSE;      (* Valve 53 Overfill volume HH trip *)
    bAlm_V53_VolLL             : BOOL := FALSE;      (* Valve 53 Underfill volume LL trip *)
    bAlm_V53_PistonJam         : BOOL := FALSE;      (* Valve 53 Ceramic piston kinematic jam *)
    bAlm_V53_DripLeak          : BOOL := FALSE;      (* Valve 53 Nozzle drip / seal leak *)
    bOutV53_RejectFlag         : BOOL := FALSE;      (* Valve 53 Downstream starwheel reject flag *)
    rV53_PeakDose_mL           : REAL := 500.0;      (* Valve 53 Peak captured dose [mL] *)
    bAlm_V54_VolHH             : BOOL := FALSE;      (* Valve 54 Overfill volume HH trip *)
    bAlm_V54_VolLL             : BOOL := FALSE;      (* Valve 54 Underfill volume LL trip *)
    bAlm_V54_PistonJam         : BOOL := FALSE;      (* Valve 54 Ceramic piston kinematic jam *)
    bAlm_V54_DripLeak          : BOOL := FALSE;      (* Valve 54 Nozzle drip / seal leak *)
    bOutV54_RejectFlag         : BOOL := FALSE;      (* Valve 54 Downstream starwheel reject flag *)
    rV54_PeakDose_mL           : REAL := 500.0;      (* Valve 54 Peak captured dose [mL] *)
    bAlm_V55_VolHH             : BOOL := FALSE;      (* Valve 55 Overfill volume HH trip *)
    bAlm_V55_VolLL             : BOOL := FALSE;      (* Valve 55 Underfill volume LL trip *)
    bAlm_V55_PistonJam         : BOOL := FALSE;      (* Valve 55 Ceramic piston kinematic jam *)
    bAlm_V55_DripLeak          : BOOL := FALSE;      (* Valve 55 Nozzle drip / seal leak *)
    bOutV55_RejectFlag         : BOOL := FALSE;      (* Valve 55 Downstream starwheel reject flag *)
    rV55_PeakDose_mL           : REAL := 500.0;      (* Valve 55 Peak captured dose [mL] *)
    bAlm_V56_VolHH             : BOOL := FALSE;      (* Valve 56 Overfill volume HH trip *)
    bAlm_V56_VolLL             : BOOL := FALSE;      (* Valve 56 Underfill volume LL trip *)
    bAlm_V56_PistonJam         : BOOL := FALSE;      (* Valve 56 Ceramic piston kinematic jam *)
    bAlm_V56_DripLeak          : BOOL := FALSE;      (* Valve 56 Nozzle drip / seal leak *)
    bOutV56_RejectFlag         : BOOL := FALSE;      (* Valve 56 Downstream starwheel reject flag *)
    rV56_PeakDose_mL           : REAL := 500.0;      (* Valve 56 Peak captured dose [mL] *)
    bAlm_V57_VolHH             : BOOL := FALSE;      (* Valve 57 Overfill volume HH trip *)
    bAlm_V57_VolLL             : BOOL := FALSE;      (* Valve 57 Underfill volume LL trip *)
    bAlm_V57_PistonJam         : BOOL := FALSE;      (* Valve 57 Ceramic piston kinematic jam *)
    bAlm_V57_DripLeak          : BOOL := FALSE;      (* Valve 57 Nozzle drip / seal leak *)
    bOutV57_RejectFlag         : BOOL := FALSE;      (* Valve 57 Downstream starwheel reject flag *)
    rV57_PeakDose_mL           : REAL := 500.0;      (* Valve 57 Peak captured dose [mL] *)
    bAlm_V58_VolHH             : BOOL := FALSE;      (* Valve 58 Overfill volume HH trip *)
    bAlm_V58_VolLL             : BOOL := FALSE;      (* Valve 58 Underfill volume LL trip *)
    bAlm_V58_PistonJam         : BOOL := FALSE;      (* Valve 58 Ceramic piston kinematic jam *)
    bAlm_V58_DripLeak          : BOOL := FALSE;      (* Valve 58 Nozzle drip / seal leak *)
    bOutV58_RejectFlag         : BOOL := FALSE;      (* Valve 58 Downstream starwheel reject flag *)
    rV58_PeakDose_mL           : REAL := 500.0;      (* Valve 58 Peak captured dose [mL] *)
    bAlm_V59_VolHH             : BOOL := FALSE;      (* Valve 59 Overfill volume HH trip *)
    bAlm_V59_VolLL             : BOOL := FALSE;      (* Valve 59 Underfill volume LL trip *)
    bAlm_V59_PistonJam         : BOOL := FALSE;      (* Valve 59 Ceramic piston kinematic jam *)
    bAlm_V59_DripLeak          : BOOL := FALSE;      (* Valve 59 Nozzle drip / seal leak *)
    bOutV59_RejectFlag         : BOOL := FALSE;      (* Valve 59 Downstream starwheel reject flag *)
    rV59_PeakDose_mL           : REAL := 500.0;      (* Valve 59 Peak captured dose [mL] *)
    bAlm_V60_VolHH             : BOOL := FALSE;      (* Valve 60 Overfill volume HH trip *)
    bAlm_V60_VolLL             : BOOL := FALSE;      (* Valve 60 Underfill volume LL trip *)
    bAlm_V60_PistonJam         : BOOL := FALSE;      (* Valve 60 Ceramic piston kinematic jam *)
    bAlm_V60_DripLeak          : BOOL := FALSE;      (* Valve 60 Nozzle drip / seal leak *)
    bOutV60_RejectFlag         : BOOL := FALSE;      (* Valve 60 Downstream starwheel reject flag *)
    rV60_PeakDose_mL           : REAL := 500.0;      (* Valve 60 Peak captured dose [mL] *)

    (* --- ISO 13849-1 Category 4 PL e Safety State Variables --- *)
    rSafetyDiscrepTimerEStop_ms  : REAL := 0.0;        (* Dual-channel discrepancy timer E-Stop [ms] *)
    rSafetyDiscrepTimerDoors_ms  : REAL := 0.0;        (* Dual-channel discrepancy timer doors [ms] *)
    rSafetyDiscrepTimerGloves_ms : REAL := 0.0;        (* Dual-channel discrepancy timer gloves [ms] *)
    rSafetyDiscrepTimerCryo_ms   : REAL := 0.0;        (* Dual-channel discrepancy timer cryo barrier [ms] *)
    rSafetyDiscrepTimerPneu_ms   : REAL := 0.0;        (* Dual-channel discrepancy timer dump valve [ms] *)
    rSafetyEDMTimer_ms           : REAL := 0.0;        (* External contactor monitoring timer [ms] *)
    bSafetyCircuitHealthy        : BOOL := FALSE;      (* Unified dual-channel safety circuit status *)
    bSafetyLatchedTrip           : BOOL := FALSE;      (* Master safety trip latched state *)
    bSafetyResetPermissive       : BOOL := FALSE;      (* Safety reset button permissive condition *)
    bSIF_SafetyFault             : BOOL := FALSE;      (* Unified internal safety trip flag *)

    (* --- Rolling 50-Bottle Statistical Process Control (SPC) Ring Buffers --- *)
    spc_buf_volume               : ARRAY[1..50] OF REAL; (* Fill volume buffer [mL] *)
    spc_buf_ln2_mass             : ARRAY[1..50] OF REAL; (* Liquid nitrogen dosed mass buffer [mg] *)
    spc_buf_headspace_p          : ARRAY[1..50] OF REAL; (* Post-cap headspace pressure buffer [bar] *)
    spc_buf_o2_residual          : ARRAY[1..50] OF REAL; (* Headspace residual O2 buffer [%] *)
    iSPC_HeadPtr                 : INT := 1;           (* Ring buffer circular insertion pointer *)
    bSPC_BufferFilled            : BOOL := FALSE;      (* Full 50-sample population accumulated *)
    iSPC_SampleCount             : INT := 0;           (* Total valid samples in ring buffer *)
    rSPC_Vol_Sum                 : REAL := 0.0;        (* Unrolled sum of volume samples [mL] *)
    rSPC_Vol_SumSq               : REAL := 0.0;        (* Unrolled sum of squares for volume *)
    rSPC_LN2_Sum                 : REAL := 0.0;        (* Unrolled sum of LN2 mass samples [mg] *)
    rSPC_LN2_SumSq               : REAL := 0.0;        (* Unrolled sum of squares for LN2 mass *)
    rSPC_Press_Sum               : REAL := 0.0;        (* Unrolled sum of pressure samples [bar] *)
    rSPC_Press_SumSq             : REAL := 0.0;        (* Unrolled sum of squares for pressure *)
    rSPC_O2_Sum                  : REAL := 0.0;        (* Unrolled sum of O2 residual samples [%] *)
    rSPC_O2_SumSq                : REAL := 0.0;        (* Unrolled sum of squares for O2 residual *)
    bNelsonRule1_Triggered       : BOOL := FALSE;      (* Point beyond 3-sigma limits *)
    bNelsonRule2_Triggered       : BOOL := FALSE;      (* 9 consecutive points on same side of mean *)
    bNelsonRule3_Triggered       : BOOL := FALSE;      (* 6 consecutive points steadily increasing/decreasing *)
END_VAR

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS       *)
(* ============================================================================ *)

(* ---------------------------------------------------------------------------- *)
(* TMR 2oo3 Triad 1: Product Aseptic Tank Pressure [bar] *)
(* ---------------------------------------------------------------------------- *)
rTMR_TankPress_Tol := 0.1500; (* Discrepancy threshold [bar] *)
(* Step 1: Hardware transmitter health + physical plausibility range gating [0.00 .. 6.00 bar] *)
IF (NOT bTankPress_OkA) OR (rTankPress_ChA_bar < 0.0000) OR (rTankPress_ChA_bar > 6.0000) THEN
    bTMR_TankPress_FltA := TRUE;
ELSE
    bTMR_TankPress_FltA := FALSE;
END_IF;
IF (NOT bTankPress_OkB) OR (rTankPress_ChB_bar < 0.0000) OR (rTankPress_ChB_bar > 6.0000) THEN
    bTMR_TankPress_FltB := TRUE;
ELSE
    bTMR_TankPress_FltB := FALSE;
END_IF;
IF (NOT bTankPress_OkC) OR (rTankPress_ChC_bar < 0.0000) OR (rTankPress_ChC_bar > 6.0000) THEN
    bTMR_TankPress_FltC := TRUE;
ELSE
    bTMR_TankPress_FltC := FALSE;
END_IF;

(* Step 2: Pairwise discrepancy timers (AB, BC, AC) with 150.0 [ms] persistency *)
IF (NOT bTMR_TankPress_FltA) AND (NOT bTMR_TankPress_FltB) THEN
    IF ABS(rTankPress_ChA_bar - rTankPress_ChB_bar) > rTMR_TankPress_Tol THEN
        rTMR_TankPress_TimerAB_ms := rTMR_TankPress_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_TankPress_TimerAB_ms > 0.0 THEN
            rTMR_TankPress_TimerAB_ms := MAX(0.0, rTMR_TankPress_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_TankPress_TimerAB_ms := 150.0;
END_IF;

IF (NOT bTMR_TankPress_FltB) AND (NOT bTMR_TankPress_FltC) THEN
    IF ABS(rTankPress_ChB_bar - rTankPress_ChC_bar) > rTMR_TankPress_Tol THEN
        rTMR_TankPress_TimerBC_ms := rTMR_TankPress_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_TankPress_TimerBC_ms > 0.0 THEN
            rTMR_TankPress_TimerBC_ms := MAX(0.0, rTMR_TankPress_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_TankPress_TimerBC_ms := 150.0;
END_IF;

IF (NOT bTMR_TankPress_FltA) AND (NOT bTMR_TankPress_FltC) THEN
    IF ABS(rTankPress_ChA_bar - rTankPress_ChC_bar) > rTMR_TankPress_Tol THEN
        rTMR_TankPress_TimerAC_ms := rTMR_TankPress_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_TankPress_TimerAC_ms > 0.0 THEN
            rTMR_TankPress_TimerAC_ms := MAX(0.0, rTMR_TankPress_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_TankPress_TimerAC_ms := 150.0;
END_IF;

(* Step 3: Drift fault isolation via persistent discrepancy correlation *)
IF (rTMR_TankPress_TimerAB_ms >= 150.0) AND (rTMR_TankPress_TimerAC_ms >= 150.0) AND (rTMR_TankPress_TimerBC_ms < 150.0) THEN
    bTMR_TankPress_FltA := TRUE;
ELSIF (rTMR_TankPress_TimerAB_ms >= 150.0) AND (rTMR_TankPress_TimerBC_ms >= 150.0) AND (rTMR_TankPress_TimerAC_ms < 150.0) THEN
    bTMR_TankPress_FltB := TRUE;
ELSIF (rTMR_TankPress_TimerAC_ms >= 150.0) AND (rTMR_TankPress_TimerBC_ms >= 150.0) AND (rTMR_TankPress_TimerAB_ms < 150.0) THEN
    bTMR_TankPress_FltC := TRUE;
END_IF;

(* Step 4 & 5: Median-of-3 Selection & Bumpless Degradation to 1oo2 or Safe State *)
IF (NOT bTMR_TankPress_FltA) AND (NOT bTMR_TankPress_FltB) AND (NOT bTMR_TankPress_FltC) THEN
    (* All 3 channels fully healthy: Compute exact analytical median *)
    bTMR_TankPress_Degraded := FALSE;
    bTMR_TankPress_Tripped  := FALSE;
    IF ((rTankPress_ChA_bar >= rTankPress_ChB_bar) AND (rTankPress_ChA_bar <= rTankPress_ChC_bar)) OR ((rTankPress_ChA_bar >= rTankPress_ChC_bar) AND (rTankPress_ChA_bar <= rTankPress_ChB_bar)) THEN
        rTMR_TankPress_Voted := rTankPress_ChA_bar;
    ELSIF ((rTankPress_ChB_bar >= rTankPress_ChA_bar) AND (rTankPress_ChB_bar <= rTankPress_ChC_bar)) OR ((rTankPress_ChB_bar >= rTankPress_ChC_bar) AND (rTankPress_ChB_bar <= rTankPress_ChA_bar)) THEN
        rTMR_TankPress_Voted := rTankPress_ChB_bar;
    ELSE
        rTMR_TankPress_Voted := rTankPress_ChC_bar;
    END_IF;
ELSIF (NOT bTMR_TankPress_FltA) AND (NOT bTMR_TankPress_FltB) THEN
    (* Channel C failed: Degrade to 1oo2 average of A and B *)
    bTMR_TankPress_Degraded := TRUE;
    bTMR_TankPress_Tripped  := FALSE;
    rTMR_TankPress_Voted := 0.5 * (rTankPress_ChA_bar + rTankPress_ChB_bar);
ELSIF (NOT bTMR_TankPress_FltB) AND (NOT bTMR_TankPress_FltC) THEN
    (* Channel A failed: Degrade to 1oo2 average of B and C *)
    bTMR_TankPress_Degraded := TRUE;
    bTMR_TankPress_Tripped  := FALSE;
    rTMR_TankPress_Voted := 0.5 * (rTankPress_ChB_bar + rTankPress_ChC_bar);
ELSIF (NOT bTMR_TankPress_FltA) AND (NOT bTMR_TankPress_FltC) THEN
    (* Channel B failed: Degrade to 1oo2 average of A and C *)
    bTMR_TankPress_Degraded := TRUE;
    bTMR_TankPress_Tripped  := FALSE;
    rTMR_TankPress_Voted := 0.5 * (rTankPress_ChA_bar + rTankPress_ChC_bar);
ELSIF (NOT bTMR_TankPress_FltA) THEN
    (* Double failure: Degrade to single remaining Channel A *)
    bTMR_TankPress_Degraded := TRUE;
    bTMR_TankPress_Tripped  := FALSE;
    rTMR_TankPress_Voted := rTankPress_ChA_bar;
ELSIF (NOT bTMR_TankPress_FltB) THEN
    (* Double failure: Degrade to single remaining Channel B *)
    bTMR_TankPress_Degraded := TRUE;
    bTMR_TankPress_Tripped  := FALSE;
    rTMR_TankPress_Voted := rTankPress_ChB_bar;
ELSIF (NOT bTMR_TankPress_FltC) THEN
    (* Double failure: Degrade to single remaining Channel C *)
    bTMR_TankPress_Degraded := TRUE;
    bTMR_TankPress_Tripped  := FALSE;
    rTMR_TankPress_Voted := rTankPress_ChC_bar;
ELSE
    (* Complete loss of triad redundancy: Fail-safe holding *)
    bTMR_TankPress_Degraded := TRUE;
    bTMR_TankPress_Tripped  := TRUE;
    rTMR_TankPress_Voted := 2.2000;
END_IF;
y_meas[1] := rTMR_TankPress_Voted;

(* ---------------------------------------------------------------------------- *)
(* TMR 2oo3 Triad 2: Product Aseptic Tank Temperature [deg C] *)
(* ---------------------------------------------------------------------------- *)
rTMR_TankTemp_Tol := 1.2000; (* Discrepancy threshold [deg C] *)
(* Step 1: Hardware transmitter health + physical plausibility range gating [0.00 .. 150.00 deg C] *)
IF (NOT bTankTemp_OkA) OR (rTankTemp_ChA_degC < 0.0000) OR (rTankTemp_ChA_degC > 150.0000) THEN
    bTMR_TankTemp_FltA := TRUE;
ELSE
    bTMR_TankTemp_FltA := FALSE;
END_IF;
IF (NOT bTankTemp_OkB) OR (rTankTemp_ChB_degC < 0.0000) OR (rTankTemp_ChB_degC > 150.0000) THEN
    bTMR_TankTemp_FltB := TRUE;
ELSE
    bTMR_TankTemp_FltB := FALSE;
END_IF;
IF (NOT bTankTemp_OkC) OR (rTankTemp_ChC_degC < 0.0000) OR (rTankTemp_ChC_degC > 150.0000) THEN
    bTMR_TankTemp_FltC := TRUE;
ELSE
    bTMR_TankTemp_FltC := FALSE;
END_IF;

(* Step 2: Pairwise discrepancy timers (AB, BC, AC) with 200.0 [ms] persistency *)
IF (NOT bTMR_TankTemp_FltA) AND (NOT bTMR_TankTemp_FltB) THEN
    IF ABS(rTankTemp_ChA_degC - rTankTemp_ChB_degC) > rTMR_TankTemp_Tol THEN
        rTMR_TankTemp_TimerAB_ms := rTMR_TankTemp_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_TankTemp_TimerAB_ms > 0.0 THEN
            rTMR_TankTemp_TimerAB_ms := MAX(0.0, rTMR_TankTemp_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_TankTemp_TimerAB_ms := 200.0;
END_IF;

IF (NOT bTMR_TankTemp_FltB) AND (NOT bTMR_TankTemp_FltC) THEN
    IF ABS(rTankTemp_ChB_degC - rTankTemp_ChC_degC) > rTMR_TankTemp_Tol THEN
        rTMR_TankTemp_TimerBC_ms := rTMR_TankTemp_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_TankTemp_TimerBC_ms > 0.0 THEN
            rTMR_TankTemp_TimerBC_ms := MAX(0.0, rTMR_TankTemp_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_TankTemp_TimerBC_ms := 200.0;
END_IF;

IF (NOT bTMR_TankTemp_FltA) AND (NOT bTMR_TankTemp_FltC) THEN
    IF ABS(rTankTemp_ChA_degC - rTankTemp_ChC_degC) > rTMR_TankTemp_Tol THEN
        rTMR_TankTemp_TimerAC_ms := rTMR_TankTemp_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_TankTemp_TimerAC_ms > 0.0 THEN
            rTMR_TankTemp_TimerAC_ms := MAX(0.0, rTMR_TankTemp_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_TankTemp_TimerAC_ms := 200.0;
END_IF;

(* Step 3: Drift fault isolation via persistent discrepancy correlation *)
IF (rTMR_TankTemp_TimerAB_ms >= 200.0) AND (rTMR_TankTemp_TimerAC_ms >= 200.0) AND (rTMR_TankTemp_TimerBC_ms < 200.0) THEN
    bTMR_TankTemp_FltA := TRUE;
ELSIF (rTMR_TankTemp_TimerAB_ms >= 200.0) AND (rTMR_TankTemp_TimerBC_ms >= 200.0) AND (rTMR_TankTemp_TimerAC_ms < 200.0) THEN
    bTMR_TankTemp_FltB := TRUE;
ELSIF (rTMR_TankTemp_TimerAC_ms >= 200.0) AND (rTMR_TankTemp_TimerBC_ms >= 200.0) AND (rTMR_TankTemp_TimerAB_ms < 200.0) THEN
    bTMR_TankTemp_FltC := TRUE;
END_IF;

(* Step 4 & 5: Median-of-3 Selection & Bumpless Degradation to 1oo2 or Safe State *)
IF (NOT bTMR_TankTemp_FltA) AND (NOT bTMR_TankTemp_FltB) AND (NOT bTMR_TankTemp_FltC) THEN
    (* All 3 channels fully healthy: Compute exact analytical median *)
    bTMR_TankTemp_Degraded := FALSE;
    bTMR_TankTemp_Tripped  := FALSE;
    IF ((rTankTemp_ChA_degC >= rTankTemp_ChB_degC) AND (rTankTemp_ChA_degC <= rTankTemp_ChC_degC)) OR ((rTankTemp_ChA_degC >= rTankTemp_ChC_degC) AND (rTankTemp_ChA_degC <= rTankTemp_ChB_degC)) THEN
        rTMR_TankTemp_Voted := rTankTemp_ChA_degC;
    ELSIF ((rTankTemp_ChB_degC >= rTankTemp_ChA_degC) AND (rTankTemp_ChB_degC <= rTankTemp_ChC_degC)) OR ((rTankTemp_ChB_degC >= rTankTemp_ChC_degC) AND (rTankTemp_ChB_degC <= rTankTemp_ChA_degC)) THEN
        rTMR_TankTemp_Voted := rTankTemp_ChB_degC;
    ELSE
        rTMR_TankTemp_Voted := rTankTemp_ChC_degC;
    END_IF;
ELSIF (NOT bTMR_TankTemp_FltA) AND (NOT bTMR_TankTemp_FltB) THEN
    (* Channel C failed: Degrade to 1oo2 average of A and B *)
    bTMR_TankTemp_Degraded := TRUE;
    bTMR_TankTemp_Tripped  := FALSE;
    rTMR_TankTemp_Voted := 0.5 * (rTankTemp_ChA_degC + rTankTemp_ChB_degC);
ELSIF (NOT bTMR_TankTemp_FltB) AND (NOT bTMR_TankTemp_FltC) THEN
    (* Channel A failed: Degrade to 1oo2 average of B and C *)
    bTMR_TankTemp_Degraded := TRUE;
    bTMR_TankTemp_Tripped  := FALSE;
    rTMR_TankTemp_Voted := 0.5 * (rTankTemp_ChB_degC + rTankTemp_ChC_degC);
ELSIF (NOT bTMR_TankTemp_FltA) AND (NOT bTMR_TankTemp_FltC) THEN
    (* Channel B failed: Degrade to 1oo2 average of A and C *)
    bTMR_TankTemp_Degraded := TRUE;
    bTMR_TankTemp_Tripped  := FALSE;
    rTMR_TankTemp_Voted := 0.5 * (rTankTemp_ChA_degC + rTankTemp_ChC_degC);
ELSIF (NOT bTMR_TankTemp_FltA) THEN
    (* Double failure: Degrade to single remaining Channel A *)
    bTMR_TankTemp_Degraded := TRUE;
    bTMR_TankTemp_Tripped  := FALSE;
    rTMR_TankTemp_Voted := rTankTemp_ChA_degC;
ELSIF (NOT bTMR_TankTemp_FltB) THEN
    (* Double failure: Degrade to single remaining Channel B *)
    bTMR_TankTemp_Degraded := TRUE;
    bTMR_TankTemp_Tripped  := FALSE;
    rTMR_TankTemp_Voted := rTankTemp_ChB_degC;
ELSIF (NOT bTMR_TankTemp_FltC) THEN
    (* Double failure: Degrade to single remaining Channel C *)
    bTMR_TankTemp_Degraded := TRUE;
    bTMR_TankTemp_Tripped  := FALSE;
    rTMR_TankTemp_Voted := rTankTemp_ChC_degC;
ELSE
    (* Complete loss of triad redundancy: Fail-safe holding *)
    bTMR_TankTemp_Degraded := TRUE;
    bTMR_TankTemp_Tripped  := TRUE;
    rTMR_TankTemp_Voted := 4.0000;
END_IF;
y_meas[2] := rTMR_TankTemp_Voted;

(* ---------------------------------------------------------------------------- *)
(* TMR 2oo3 Triad 3: Aseptic Isolator Differential Pressure [Pa] *)
(* ---------------------------------------------------------------------------- *)
rTMR_IsolatorPress_Tol := 4.0000; (* Discrepancy threshold [Pa] *)
(* Step 1: Hardware transmitter health + physical plausibility range gating [0.00 .. 120.00 Pa] *)
IF (NOT bIsolatorPress_OkA) OR (rIsolatorPress_ChA_Pa < 0.0000) OR (rIsolatorPress_ChA_Pa > 120.0000) THEN
    bTMR_IsolatorPress_FltA := TRUE;
ELSE
    bTMR_IsolatorPress_FltA := FALSE;
END_IF;
IF (NOT bIsolatorPress_OkB) OR (rIsolatorPress_ChB_Pa < 0.0000) OR (rIsolatorPress_ChB_Pa > 120.0000) THEN
    bTMR_IsolatorPress_FltB := TRUE;
ELSE
    bTMR_IsolatorPress_FltB := FALSE;
END_IF;
IF (NOT bIsolatorPress_OkC) OR (rIsolatorPress_ChC_Pa < 0.0000) OR (rIsolatorPress_ChC_Pa > 120.0000) THEN
    bTMR_IsolatorPress_FltC := TRUE;
ELSE
    bTMR_IsolatorPress_FltC := FALSE;
END_IF;

(* Step 2: Pairwise discrepancy timers (AB, BC, AC) with 100.0 [ms] persistency *)
IF (NOT bTMR_IsolatorPress_FltA) AND (NOT bTMR_IsolatorPress_FltB) THEN
    IF ABS(rIsolatorPress_ChA_Pa - rIsolatorPress_ChB_Pa) > rTMR_IsolatorPress_Tol THEN
        rTMR_IsolatorPress_TimerAB_ms := rTMR_IsolatorPress_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_IsolatorPress_TimerAB_ms > 0.0 THEN
            rTMR_IsolatorPress_TimerAB_ms := MAX(0.0, rTMR_IsolatorPress_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_IsolatorPress_TimerAB_ms := 100.0;
END_IF;

IF (NOT bTMR_IsolatorPress_FltB) AND (NOT bTMR_IsolatorPress_FltC) THEN
    IF ABS(rIsolatorPress_ChB_Pa - rIsolatorPress_ChC_Pa) > rTMR_IsolatorPress_Tol THEN
        rTMR_IsolatorPress_TimerBC_ms := rTMR_IsolatorPress_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_IsolatorPress_TimerBC_ms > 0.0 THEN
            rTMR_IsolatorPress_TimerBC_ms := MAX(0.0, rTMR_IsolatorPress_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_IsolatorPress_TimerBC_ms := 100.0;
END_IF;

IF (NOT bTMR_IsolatorPress_FltA) AND (NOT bTMR_IsolatorPress_FltC) THEN
    IF ABS(rIsolatorPress_ChA_Pa - rIsolatorPress_ChC_Pa) > rTMR_IsolatorPress_Tol THEN
        rTMR_IsolatorPress_TimerAC_ms := rTMR_IsolatorPress_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_IsolatorPress_TimerAC_ms > 0.0 THEN
            rTMR_IsolatorPress_TimerAC_ms := MAX(0.0, rTMR_IsolatorPress_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_IsolatorPress_TimerAC_ms := 100.0;
END_IF;

(* Step 3: Drift fault isolation via persistent discrepancy correlation *)
IF (rTMR_IsolatorPress_TimerAB_ms >= 100.0) AND (rTMR_IsolatorPress_TimerAC_ms >= 100.0) AND (rTMR_IsolatorPress_TimerBC_ms < 100.0) THEN
    bTMR_IsolatorPress_FltA := TRUE;
ELSIF (rTMR_IsolatorPress_TimerAB_ms >= 100.0) AND (rTMR_IsolatorPress_TimerBC_ms >= 100.0) AND (rTMR_IsolatorPress_TimerAC_ms < 100.0) THEN
    bTMR_IsolatorPress_FltB := TRUE;
ELSIF (rTMR_IsolatorPress_TimerAC_ms >= 100.0) AND (rTMR_IsolatorPress_TimerBC_ms >= 100.0) AND (rTMR_IsolatorPress_TimerAB_ms < 100.0) THEN
    bTMR_IsolatorPress_FltC := TRUE;
END_IF;

(* Step 4 & 5: Median-of-3 Selection & Bumpless Degradation to 1oo2 or Safe State *)
IF (NOT bTMR_IsolatorPress_FltA) AND (NOT bTMR_IsolatorPress_FltB) AND (NOT bTMR_IsolatorPress_FltC) THEN
    (* All 3 channels fully healthy: Compute exact analytical median *)
    bTMR_IsolatorPress_Degraded := FALSE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    IF ((rIsolatorPress_ChA_Pa >= rIsolatorPress_ChB_Pa) AND (rIsolatorPress_ChA_Pa <= rIsolatorPress_ChC_Pa)) OR ((rIsolatorPress_ChA_Pa >= rIsolatorPress_ChC_Pa) AND (rIsolatorPress_ChA_Pa <= rIsolatorPress_ChB_Pa)) THEN
        rTMR_IsolatorPress_Voted := rIsolatorPress_ChA_Pa;
    ELSIF ((rIsolatorPress_ChB_Pa >= rIsolatorPress_ChA_Pa) AND (rIsolatorPress_ChB_Pa <= rIsolatorPress_ChC_Pa)) OR ((rIsolatorPress_ChB_Pa >= rIsolatorPress_ChC_Pa) AND (rIsolatorPress_ChB_Pa <= rIsolatorPress_ChA_Pa)) THEN
        rTMR_IsolatorPress_Voted := rIsolatorPress_ChB_Pa;
    ELSE
        rTMR_IsolatorPress_Voted := rIsolatorPress_ChC_Pa;
    END_IF;
ELSIF (NOT bTMR_IsolatorPress_FltA) AND (NOT bTMR_IsolatorPress_FltB) THEN
    (* Channel C failed: Degrade to 1oo2 average of A and B *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    rTMR_IsolatorPress_Voted := 0.5 * (rIsolatorPress_ChA_Pa + rIsolatorPress_ChB_Pa);
ELSIF (NOT bTMR_IsolatorPress_FltB) AND (NOT bTMR_IsolatorPress_FltC) THEN
    (* Channel A failed: Degrade to 1oo2 average of B and C *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    rTMR_IsolatorPress_Voted := 0.5 * (rIsolatorPress_ChB_Pa + rIsolatorPress_ChC_Pa);
ELSIF (NOT bTMR_IsolatorPress_FltA) AND (NOT bTMR_IsolatorPress_FltC) THEN
    (* Channel B failed: Degrade to 1oo2 average of A and C *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    rTMR_IsolatorPress_Voted := 0.5 * (rIsolatorPress_ChA_Pa + rIsolatorPress_ChC_Pa);
ELSIF (NOT bTMR_IsolatorPress_FltA) THEN
    (* Double failure: Degrade to single remaining Channel A *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    rTMR_IsolatorPress_Voted := rIsolatorPress_ChA_Pa;
ELSIF (NOT bTMR_IsolatorPress_FltB) THEN
    (* Double failure: Degrade to single remaining Channel B *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    rTMR_IsolatorPress_Voted := rIsolatorPress_ChB_Pa;
ELSIF (NOT bTMR_IsolatorPress_FltC) THEN
    (* Double failure: Degrade to single remaining Channel C *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    rTMR_IsolatorPress_Voted := rIsolatorPress_ChC_Pa;
ELSE
    (* Complete loss of triad redundancy: Fail-safe holding *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := TRUE;
    rTMR_IsolatorPress_Voted := 45.0000;
END_IF;
y_meas[3] := rTMR_IsolatorPress_Voted;

(* ---------------------------------------------------------------------------- *)
(* TMR 2oo3 Triad 4: LN2 Cryogenic Header Pressure [bar] *)
(* ---------------------------------------------------------------------------- *)
rTMR_LN2HeaderPress_Tol := 0.1200; (* Discrepancy threshold [bar] *)
(* Step 1: Hardware transmitter health + physical plausibility range gating [0.00 .. 4.00 bar] *)
IF (NOT bLN2HeaderPress_OkA) OR (rLN2HeaderPress_ChA_bar < 0.0000) OR (rLN2HeaderPress_ChA_bar > 4.0000) THEN
    bTMR_LN2HeaderPress_FltA := TRUE;
ELSE
    bTMR_LN2HeaderPress_FltA := FALSE;
END_IF;
IF (NOT bLN2HeaderPress_OkB) OR (rLN2HeaderPress_ChB_bar < 0.0000) OR (rLN2HeaderPress_ChB_bar > 4.0000) THEN
    bTMR_LN2HeaderPress_FltB := TRUE;
ELSE
    bTMR_LN2HeaderPress_FltB := FALSE;
END_IF;
IF (NOT bLN2HeaderPress_OkC) OR (rLN2HeaderPress_ChC_bar < 0.0000) OR (rLN2HeaderPress_ChC_bar > 4.0000) THEN
    bTMR_LN2HeaderPress_FltC := TRUE;
ELSE
    bTMR_LN2HeaderPress_FltC := FALSE;
END_IF;

(* Step 2: Pairwise discrepancy timers (AB, BC, AC) with 120.0 [ms] persistency *)
IF (NOT bTMR_LN2HeaderPress_FltA) AND (NOT bTMR_LN2HeaderPress_FltB) THEN
    IF ABS(rLN2HeaderPress_ChA_bar - rLN2HeaderPress_ChB_bar) > rTMR_LN2HeaderPress_Tol THEN
        rTMR_LN2HeaderPress_TimerAB_ms := rTMR_LN2HeaderPress_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_LN2HeaderPress_TimerAB_ms > 0.0 THEN
            rTMR_LN2HeaderPress_TimerAB_ms := MAX(0.0, rTMR_LN2HeaderPress_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_LN2HeaderPress_TimerAB_ms := 120.0;
END_IF;

IF (NOT bTMR_LN2HeaderPress_FltB) AND (NOT bTMR_LN2HeaderPress_FltC) THEN
    IF ABS(rLN2HeaderPress_ChB_bar - rLN2HeaderPress_ChC_bar) > rTMR_LN2HeaderPress_Tol THEN
        rTMR_LN2HeaderPress_TimerBC_ms := rTMR_LN2HeaderPress_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_LN2HeaderPress_TimerBC_ms > 0.0 THEN
            rTMR_LN2HeaderPress_TimerBC_ms := MAX(0.0, rTMR_LN2HeaderPress_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_LN2HeaderPress_TimerBC_ms := 120.0;
END_IF;

IF (NOT bTMR_LN2HeaderPress_FltA) AND (NOT bTMR_LN2HeaderPress_FltC) THEN
    IF ABS(rLN2HeaderPress_ChA_bar - rLN2HeaderPress_ChC_bar) > rTMR_LN2HeaderPress_Tol THEN
        rTMR_LN2HeaderPress_TimerAC_ms := rTMR_LN2HeaderPress_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_LN2HeaderPress_TimerAC_ms > 0.0 THEN
            rTMR_LN2HeaderPress_TimerAC_ms := MAX(0.0, rTMR_LN2HeaderPress_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_LN2HeaderPress_TimerAC_ms := 120.0;
END_IF;

(* Step 3: Drift fault isolation via persistent discrepancy correlation *)
IF (rTMR_LN2HeaderPress_TimerAB_ms >= 120.0) AND (rTMR_LN2HeaderPress_TimerAC_ms >= 120.0) AND (rTMR_LN2HeaderPress_TimerBC_ms < 120.0) THEN
    bTMR_LN2HeaderPress_FltA := TRUE;
ELSIF (rTMR_LN2HeaderPress_TimerAB_ms >= 120.0) AND (rTMR_LN2HeaderPress_TimerBC_ms >= 120.0) AND (rTMR_LN2HeaderPress_TimerAC_ms < 120.0) THEN
    bTMR_LN2HeaderPress_FltB := TRUE;
ELSIF (rTMR_LN2HeaderPress_TimerAC_ms >= 120.0) AND (rTMR_LN2HeaderPress_TimerBC_ms >= 120.0) AND (rTMR_LN2HeaderPress_TimerAB_ms < 120.0) THEN
    bTMR_LN2HeaderPress_FltC := TRUE;
END_IF;

(* Step 4 & 5: Median-of-3 Selection & Bumpless Degradation to 1oo2 or Safe State *)
IF (NOT bTMR_LN2HeaderPress_FltA) AND (NOT bTMR_LN2HeaderPress_FltB) AND (NOT bTMR_LN2HeaderPress_FltC) THEN
    (* All 3 channels fully healthy: Compute exact analytical median *)
    bTMR_LN2HeaderPress_Degraded := FALSE;
    bTMR_LN2HeaderPress_Tripped  := FALSE;
    IF ((rLN2HeaderPress_ChA_bar >= rLN2HeaderPress_ChB_bar) AND (rLN2HeaderPress_ChA_bar <= rLN2HeaderPress_ChC_bar)) OR ((rLN2HeaderPress_ChA_bar >= rLN2HeaderPress_ChC_bar) AND (rLN2HeaderPress_ChA_bar <= rLN2HeaderPress_ChB_bar)) THEN
        rTMR_LN2HeaderPress_Voted := rLN2HeaderPress_ChA_bar;
    ELSIF ((rLN2HeaderPress_ChB_bar >= rLN2HeaderPress_ChA_bar) AND (rLN2HeaderPress_ChB_bar <= rLN2HeaderPress_ChC_bar)) OR ((rLN2HeaderPress_ChB_bar >= rLN2HeaderPress_ChC_bar) AND (rLN2HeaderPress_ChB_bar <= rLN2HeaderPress_ChA_bar)) THEN
        rTMR_LN2HeaderPress_Voted := rLN2HeaderPress_ChB_bar;
    ELSE
        rTMR_LN2HeaderPress_Voted := rLN2HeaderPress_ChC_bar;
    END_IF;
ELSIF (NOT bTMR_LN2HeaderPress_FltA) AND (NOT bTMR_LN2HeaderPress_FltB) THEN
    (* Channel C failed: Degrade to 1oo2 average of A and B *)
    bTMR_LN2HeaderPress_Degraded := TRUE;
    bTMR_LN2HeaderPress_Tripped  := FALSE;
    rTMR_LN2HeaderPress_Voted := 0.5 * (rLN2HeaderPress_ChA_bar + rLN2HeaderPress_ChB_bar);
ELSIF (NOT bTMR_LN2HeaderPress_FltB) AND (NOT bTMR_LN2HeaderPress_FltC) THEN
    (* Channel A failed: Degrade to 1oo2 average of B and C *)
    bTMR_LN2HeaderPress_Degraded := TRUE;
    bTMR_LN2HeaderPress_Tripped  := FALSE;
    rTMR_LN2HeaderPress_Voted := 0.5 * (rLN2HeaderPress_ChB_bar + rLN2HeaderPress_ChC_bar);
ELSIF (NOT bTMR_LN2HeaderPress_FltA) AND (NOT bTMR_LN2HeaderPress_FltC) THEN
    (* Channel B failed: Degrade to 1oo2 average of A and C *)
    bTMR_LN2HeaderPress_Degraded := TRUE;
    bTMR_LN2HeaderPress_Tripped  := FALSE;
    rTMR_LN2HeaderPress_Voted := 0.5 * (rLN2HeaderPress_ChA_bar + rLN2HeaderPress_ChC_bar);
ELSIF (NOT bTMR_LN2HeaderPress_FltA) THEN
    (* Double failure: Degrade to single remaining Channel A *)
    bTMR_LN2HeaderPress_Degraded := TRUE;
    bTMR_LN2HeaderPress_Tripped  := FALSE;
    rTMR_LN2HeaderPress_Voted := rLN2HeaderPress_ChA_bar;
ELSIF (NOT bTMR_LN2HeaderPress_FltB) THEN
    (* Double failure: Degrade to single remaining Channel B *)
    bTMR_LN2HeaderPress_Degraded := TRUE;
    bTMR_LN2HeaderPress_Tripped  := FALSE;
    rTMR_LN2HeaderPress_Voted := rLN2HeaderPress_ChB_bar;
ELSIF (NOT bTMR_LN2HeaderPress_FltC) THEN
    (* Double failure: Degrade to single remaining Channel C *)
    bTMR_LN2HeaderPress_Degraded := TRUE;
    bTMR_LN2HeaderPress_Tripped  := FALSE;
    rTMR_LN2HeaderPress_Voted := rLN2HeaderPress_ChC_bar;
ELSE
    (* Complete loss of triad redundancy: Fail-safe holding *)
    bTMR_LN2HeaderPress_Degraded := TRUE;
    bTMR_LN2HeaderPress_Tripped  := TRUE;
    rTMR_LN2HeaderPress_Voted := 0.8500;
END_IF;
y_meas[4] := rTMR_LN2HeaderPress_Voted;

(* ---------------------------------------------------------------------------- *)
(* TMR 2oo3 Triad 5: Post-Cap Headspace Internal Pressure [bar] *)
(* ---------------------------------------------------------------------------- *)
rTMR_PostCapHeadspace_Tol := 0.1800; (* Discrepancy threshold [bar] *)
(* Step 1: Hardware transmitter health + physical plausibility range gating [0.00 .. 3.50 bar] *)
IF (NOT bPostCapHeadspace_OkA) OR (rPostCapHeadspace_ChA_bar < 0.0000) OR (rPostCapHeadspace_ChA_bar > 3.5000) THEN
    bTMR_PostCapHeadspace_FltA := TRUE;
ELSE
    bTMR_PostCapHeadspace_FltA := FALSE;
END_IF;
IF (NOT bPostCapHeadspace_OkB) OR (rPostCapHeadspace_ChB_bar < 0.0000) OR (rPostCapHeadspace_ChB_bar > 3.5000) THEN
    bTMR_PostCapHeadspace_FltB := TRUE;
ELSE
    bTMR_PostCapHeadspace_FltB := FALSE;
END_IF;
IF (NOT bPostCapHeadspace_OkC) OR (rPostCapHeadspace_ChC_bar < 0.0000) OR (rPostCapHeadspace_ChC_bar > 3.5000) THEN
    bTMR_PostCapHeadspace_FltC := TRUE;
ELSE
    bTMR_PostCapHeadspace_FltC := FALSE;
END_IF;

(* Step 2: Pairwise discrepancy timers (AB, BC, AC) with 100.0 [ms] persistency *)
IF (NOT bTMR_PostCapHeadspace_FltA) AND (NOT bTMR_PostCapHeadspace_FltB) THEN
    IF ABS(rPostCapHeadspace_ChA_bar - rPostCapHeadspace_ChB_bar) > rTMR_PostCapHeadspace_Tol THEN
        rTMR_PostCapHeadspace_TimerAB_ms := rTMR_PostCapHeadspace_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_PostCapHeadspace_TimerAB_ms > 0.0 THEN
            rTMR_PostCapHeadspace_TimerAB_ms := MAX(0.0, rTMR_PostCapHeadspace_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_PostCapHeadspace_TimerAB_ms := 100.0;
END_IF;

IF (NOT bTMR_PostCapHeadspace_FltB) AND (NOT bTMR_PostCapHeadspace_FltC) THEN
    IF ABS(rPostCapHeadspace_ChB_bar - rPostCapHeadspace_ChC_bar) > rTMR_PostCapHeadspace_Tol THEN
        rTMR_PostCapHeadspace_TimerBC_ms := rTMR_PostCapHeadspace_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_PostCapHeadspace_TimerBC_ms > 0.0 THEN
            rTMR_PostCapHeadspace_TimerBC_ms := MAX(0.0, rTMR_PostCapHeadspace_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_PostCapHeadspace_TimerBC_ms := 100.0;
END_IF;

IF (NOT bTMR_PostCapHeadspace_FltA) AND (NOT bTMR_PostCapHeadspace_FltC) THEN
    IF ABS(rPostCapHeadspace_ChA_bar - rPostCapHeadspace_ChC_bar) > rTMR_PostCapHeadspace_Tol THEN
        rTMR_PostCapHeadspace_TimerAC_ms := rTMR_PostCapHeadspace_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_PostCapHeadspace_TimerAC_ms > 0.0 THEN
            rTMR_PostCapHeadspace_TimerAC_ms := MAX(0.0, rTMR_PostCapHeadspace_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_PostCapHeadspace_TimerAC_ms := 100.0;
END_IF;

(* Step 3: Drift fault isolation via persistent discrepancy correlation *)
IF (rTMR_PostCapHeadspace_TimerAB_ms >= 100.0) AND (rTMR_PostCapHeadspace_TimerAC_ms >= 100.0) AND (rTMR_PostCapHeadspace_TimerBC_ms < 100.0) THEN
    bTMR_PostCapHeadspace_FltA := TRUE;
ELSIF (rTMR_PostCapHeadspace_TimerAB_ms >= 100.0) AND (rTMR_PostCapHeadspace_TimerBC_ms >= 100.0) AND (rTMR_PostCapHeadspace_TimerAC_ms < 100.0) THEN
    bTMR_PostCapHeadspace_FltB := TRUE;
ELSIF (rTMR_PostCapHeadspace_TimerAC_ms >= 100.0) AND (rTMR_PostCapHeadspace_TimerBC_ms >= 100.0) AND (rTMR_PostCapHeadspace_TimerAB_ms < 100.0) THEN
    bTMR_PostCapHeadspace_FltC := TRUE;
END_IF;

(* Step 4 & 5: Median-of-3 Selection & Bumpless Degradation to 1oo2 or Safe State *)
IF (NOT bTMR_PostCapHeadspace_FltA) AND (NOT bTMR_PostCapHeadspace_FltB) AND (NOT bTMR_PostCapHeadspace_FltC) THEN
    (* All 3 channels fully healthy: Compute exact analytical median *)
    bTMR_PostCapHeadspace_Degraded := FALSE;
    bTMR_PostCapHeadspace_Tripped  := FALSE;
    IF ((rPostCapHeadspace_ChA_bar >= rPostCapHeadspace_ChB_bar) AND (rPostCapHeadspace_ChA_bar <= rPostCapHeadspace_ChC_bar)) OR ((rPostCapHeadspace_ChA_bar >= rPostCapHeadspace_ChC_bar) AND (rPostCapHeadspace_ChA_bar <= rPostCapHeadspace_ChB_bar)) THEN
        rTMR_PostCapHeadspace_Voted := rPostCapHeadspace_ChA_bar;
    ELSIF ((rPostCapHeadspace_ChB_bar >= rPostCapHeadspace_ChA_bar) AND (rPostCapHeadspace_ChB_bar <= rPostCapHeadspace_ChC_bar)) OR ((rPostCapHeadspace_ChB_bar >= rPostCapHeadspace_ChC_bar) AND (rPostCapHeadspace_ChB_bar <= rPostCapHeadspace_ChA_bar)) THEN
        rTMR_PostCapHeadspace_Voted := rPostCapHeadspace_ChB_bar;
    ELSE
        rTMR_PostCapHeadspace_Voted := rPostCapHeadspace_ChC_bar;
    END_IF;
ELSIF (NOT bTMR_PostCapHeadspace_FltA) AND (NOT bTMR_PostCapHeadspace_FltB) THEN
    (* Channel C failed: Degrade to 1oo2 average of A and B *)
    bTMR_PostCapHeadspace_Degraded := TRUE;
    bTMR_PostCapHeadspace_Tripped  := FALSE;
    rTMR_PostCapHeadspace_Voted := 0.5 * (rPostCapHeadspace_ChA_bar + rPostCapHeadspace_ChB_bar);
ELSIF (NOT bTMR_PostCapHeadspace_FltB) AND (NOT bTMR_PostCapHeadspace_FltC) THEN
    (* Channel A failed: Degrade to 1oo2 average of B and C *)
    bTMR_PostCapHeadspace_Degraded := TRUE;
    bTMR_PostCapHeadspace_Tripped  := FALSE;
    rTMR_PostCapHeadspace_Voted := 0.5 * (rPostCapHeadspace_ChB_bar + rPostCapHeadspace_ChC_bar);
ELSIF (NOT bTMR_PostCapHeadspace_FltA) AND (NOT bTMR_PostCapHeadspace_FltC) THEN
    (* Channel B failed: Degrade to 1oo2 average of A and C *)
    bTMR_PostCapHeadspace_Degraded := TRUE;
    bTMR_PostCapHeadspace_Tripped  := FALSE;
    rTMR_PostCapHeadspace_Voted := 0.5 * (rPostCapHeadspace_ChA_bar + rPostCapHeadspace_ChC_bar);
ELSIF (NOT bTMR_PostCapHeadspace_FltA) THEN
    (* Double failure: Degrade to single remaining Channel A *)
    bTMR_PostCapHeadspace_Degraded := TRUE;
    bTMR_PostCapHeadspace_Tripped  := FALSE;
    rTMR_PostCapHeadspace_Voted := rPostCapHeadspace_ChA_bar;
ELSIF (NOT bTMR_PostCapHeadspace_FltB) THEN
    (* Double failure: Degrade to single remaining Channel B *)
    bTMR_PostCapHeadspace_Degraded := TRUE;
    bTMR_PostCapHeadspace_Tripped  := FALSE;
    rTMR_PostCapHeadspace_Voted := rPostCapHeadspace_ChB_bar;
ELSIF (NOT bTMR_PostCapHeadspace_FltC) THEN
    (* Double failure: Degrade to single remaining Channel C *)
    bTMR_PostCapHeadspace_Degraded := TRUE;
    bTMR_PostCapHeadspace_Tripped  := FALSE;
    rTMR_PostCapHeadspace_Voted := rPostCapHeadspace_ChC_bar;
ELSE
    (* Complete loss of triad redundancy: Fail-safe holding *)
    bTMR_PostCapHeadspace_Degraded := TRUE;
    bTMR_PostCapHeadspace_Tripped  := TRUE;
    rTMR_PostCapHeadspace_Voted := 1.2500;
END_IF;
y_meas[5] := rTMR_PostCapHeadspace_Voted;

(* ---------------------------------------------------------------------------- *)
(* TMR 2oo3 Triad 6: CIP/SIP Sanitation Return Line Temperature [deg C] *)
(* ---------------------------------------------------------------------------- *)
rTMR_CIPReturnTemp_Tol := 1.5000; (* Discrepancy threshold [deg C] *)
(* Step 1: Hardware transmitter health + physical plausibility range gating [0.00 .. 160.00 deg C] *)
IF (NOT bCIPReturnTemp_OkA) OR (rCIPReturnTemp_ChA_degC < 0.0000) OR (rCIPReturnTemp_ChA_degC > 160.0000) THEN
    bTMR_CIPReturnTemp_FltA := TRUE;
ELSE
    bTMR_CIPReturnTemp_FltA := FALSE;
END_IF;
IF (NOT bCIPReturnTemp_OkB) OR (rCIPReturnTemp_ChB_degC < 0.0000) OR (rCIPReturnTemp_ChB_degC > 160.0000) THEN
    bTMR_CIPReturnTemp_FltB := TRUE;
ELSE
    bTMR_CIPReturnTemp_FltB := FALSE;
END_IF;
IF (NOT bCIPReturnTemp_OkC) OR (rCIPReturnTemp_ChC_degC < 0.0000) OR (rCIPReturnTemp_ChC_degC > 160.0000) THEN
    bTMR_CIPReturnTemp_FltC := TRUE;
ELSE
    bTMR_CIPReturnTemp_FltC := FALSE;
END_IF;

(* Step 2: Pairwise discrepancy timers (AB, BC, AC) with 250.0 [ms] persistency *)
IF (NOT bTMR_CIPReturnTemp_FltA) AND (NOT bTMR_CIPReturnTemp_FltB) THEN
    IF ABS(rCIPReturnTemp_ChA_degC - rCIPReturnTemp_ChB_degC) > rTMR_CIPReturnTemp_Tol THEN
        rTMR_CIPReturnTemp_TimerAB_ms := rTMR_CIPReturnTemp_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_CIPReturnTemp_TimerAB_ms > 0.0 THEN
            rTMR_CIPReturnTemp_TimerAB_ms := MAX(0.0, rTMR_CIPReturnTemp_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_CIPReturnTemp_TimerAB_ms := 250.0;
END_IF;

IF (NOT bTMR_CIPReturnTemp_FltB) AND (NOT bTMR_CIPReturnTemp_FltC) THEN
    IF ABS(rCIPReturnTemp_ChB_degC - rCIPReturnTemp_ChC_degC) > rTMR_CIPReturnTemp_Tol THEN
        rTMR_CIPReturnTemp_TimerBC_ms := rTMR_CIPReturnTemp_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_CIPReturnTemp_TimerBC_ms > 0.0 THEN
            rTMR_CIPReturnTemp_TimerBC_ms := MAX(0.0, rTMR_CIPReturnTemp_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_CIPReturnTemp_TimerBC_ms := 250.0;
END_IF;

IF (NOT bTMR_CIPReturnTemp_FltA) AND (NOT bTMR_CIPReturnTemp_FltC) THEN
    IF ABS(rCIPReturnTemp_ChA_degC - rCIPReturnTemp_ChC_degC) > rTMR_CIPReturnTemp_Tol THEN
        rTMR_CIPReturnTemp_TimerAC_ms := rTMR_CIPReturnTemp_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_CIPReturnTemp_TimerAC_ms > 0.0 THEN
            rTMR_CIPReturnTemp_TimerAC_ms := MAX(0.0, rTMR_CIPReturnTemp_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_CIPReturnTemp_TimerAC_ms := 250.0;
END_IF;

(* Step 3: Drift fault isolation via persistent discrepancy correlation *)
IF (rTMR_CIPReturnTemp_TimerAB_ms >= 250.0) AND (rTMR_CIPReturnTemp_TimerAC_ms >= 250.0) AND (rTMR_CIPReturnTemp_TimerBC_ms < 250.0) THEN
    bTMR_CIPReturnTemp_FltA := TRUE;
ELSIF (rTMR_CIPReturnTemp_TimerAB_ms >= 250.0) AND (rTMR_CIPReturnTemp_TimerBC_ms >= 250.0) AND (rTMR_CIPReturnTemp_TimerAC_ms < 250.0) THEN
    bTMR_CIPReturnTemp_FltB := TRUE;
ELSIF (rTMR_CIPReturnTemp_TimerAC_ms >= 250.0) AND (rTMR_CIPReturnTemp_TimerBC_ms >= 250.0) AND (rTMR_CIPReturnTemp_TimerAB_ms < 250.0) THEN
    bTMR_CIPReturnTemp_FltC := TRUE;
END_IF;

(* Step 4 & 5: Median-of-3 Selection & Bumpless Degradation to 1oo2 or Safe State *)
IF (NOT bTMR_CIPReturnTemp_FltA) AND (NOT bTMR_CIPReturnTemp_FltB) AND (NOT bTMR_CIPReturnTemp_FltC) THEN
    (* All 3 channels fully healthy: Compute exact analytical median *)
    bTMR_CIPReturnTemp_Degraded := FALSE;
    bTMR_CIPReturnTemp_Tripped  := FALSE;
    IF ((rCIPReturnTemp_ChA_degC >= rCIPReturnTemp_ChB_degC) AND (rCIPReturnTemp_ChA_degC <= rCIPReturnTemp_ChC_degC)) OR ((rCIPReturnTemp_ChA_degC >= rCIPReturnTemp_ChC_degC) AND (rCIPReturnTemp_ChA_degC <= rCIPReturnTemp_ChB_degC)) THEN
        rTMR_CIPReturnTemp_Voted := rCIPReturnTemp_ChA_degC;
    ELSIF ((rCIPReturnTemp_ChB_degC >= rCIPReturnTemp_ChA_degC) AND (rCIPReturnTemp_ChB_degC <= rCIPReturnTemp_ChC_degC)) OR ((rCIPReturnTemp_ChB_degC >= rCIPReturnTemp_ChC_degC) AND (rCIPReturnTemp_ChB_degC <= rCIPReturnTemp_ChA_degC)) THEN
        rTMR_CIPReturnTemp_Voted := rCIPReturnTemp_ChB_degC;
    ELSE
        rTMR_CIPReturnTemp_Voted := rCIPReturnTemp_ChC_degC;
    END_IF;
ELSIF (NOT bTMR_CIPReturnTemp_FltA) AND (NOT bTMR_CIPReturnTemp_FltB) THEN
    (* Channel C failed: Degrade to 1oo2 average of A and B *)
    bTMR_CIPReturnTemp_Degraded := TRUE;
    bTMR_CIPReturnTemp_Tripped  := FALSE;
    rTMR_CIPReturnTemp_Voted := 0.5 * (rCIPReturnTemp_ChA_degC + rCIPReturnTemp_ChB_degC);
ELSIF (NOT bTMR_CIPReturnTemp_FltB) AND (NOT bTMR_CIPReturnTemp_FltC) THEN
    (* Channel A failed: Degrade to 1oo2 average of B and C *)
    bTMR_CIPReturnTemp_Degraded := TRUE;
    bTMR_CIPReturnTemp_Tripped  := FALSE;
    rTMR_CIPReturnTemp_Voted := 0.5 * (rCIPReturnTemp_ChB_degC + rCIPReturnTemp_ChC_degC);
ELSIF (NOT bTMR_CIPReturnTemp_FltA) AND (NOT bTMR_CIPReturnTemp_FltC) THEN
    (* Channel B failed: Degrade to 1oo2 average of A and C *)
    bTMR_CIPReturnTemp_Degraded := TRUE;
    bTMR_CIPReturnTemp_Tripped  := FALSE;
    rTMR_CIPReturnTemp_Voted := 0.5 * (rCIPReturnTemp_ChA_degC + rCIPReturnTemp_ChC_degC);
ELSIF (NOT bTMR_CIPReturnTemp_FltA) THEN
    (* Double failure: Degrade to single remaining Channel A *)
    bTMR_CIPReturnTemp_Degraded := TRUE;
    bTMR_CIPReturnTemp_Tripped  := FALSE;
    rTMR_CIPReturnTemp_Voted := rCIPReturnTemp_ChA_degC;
ELSIF (NOT bTMR_CIPReturnTemp_FltB) THEN
    (* Double failure: Degrade to single remaining Channel B *)
    bTMR_CIPReturnTemp_Degraded := TRUE;
    bTMR_CIPReturnTemp_Tripped  := FALSE;
    rTMR_CIPReturnTemp_Voted := rCIPReturnTemp_ChB_degC;
ELSIF (NOT bTMR_CIPReturnTemp_FltC) THEN
    (* Double failure: Degrade to single remaining Channel C *)
    bTMR_CIPReturnTemp_Degraded := TRUE;
    bTMR_CIPReturnTemp_Tripped  := FALSE;
    rTMR_CIPReturnTemp_Voted := rCIPReturnTemp_ChC_degC;
ELSE
    (* Complete loss of triad redundancy: Fail-safe holding *)
    bTMR_CIPReturnTemp_Degraded := TRUE;
    bTMR_CIPReturnTemp_Tripped  := TRUE;
    rTMR_CIPReturnTemp_Voted := 20.0000;
END_IF;
y_meas[6] := rTMR_CIPReturnTemp_Voted;

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES 8x8 STATE-SPACE OBSERVER & 60-VALVE KINEMATICS    *)
(* ============================================================================ *)
(* --- 2.1 One-Time Discrete State-Space Matrix Initialization (Ts = 1.0 ms) --- *)
IF bSysFirstScan OR (NOT bObsInitialized) THEN
    (* Discrete Matrix A [8x8]: State Transition Dynamics *)
    A_mat[1, 1] := 0.9942;
    A_mat[1, 2] := 0.0001;
    A_mat[1, 3] := -0.0015;
    A_mat[1, 4] := 0.0000;
    A_mat[1, 5] := 0.0000;
    A_mat[1, 6] := 0.0000;
    A_mat[1, 7] := 0.0000;
    A_mat[1, 8] := 0.0000;
    A_mat[2, 1] := 0.0002;
    A_mat[2, 2] := 0.9982;
    A_mat[2, 3] := 0.0000;
    A_mat[2, 4] := 0.0000;
    A_mat[2, 5] := 0.0000;
    A_mat[2, 6] := 0.0000;
    A_mat[2, 7] := 0.0000;
    A_mat[2, 8] := 0.0001;
    A_mat[3, 1] := 0.0125;
    A_mat[3, 2] := -0.0032;
    A_mat[3, 3] := 0.9650;
    A_mat[3, 4] := 0.0000;
    A_mat[3, 5] := 0.0000;
    A_mat[3, 6] := 0.0000;
    A_mat[3, 7] := 0.0000;
    A_mat[3, 8] := 0.0000;
    A_mat[4, 1] := 0.0000;
    A_mat[4, 2] := 0.0000;
    A_mat[4, 3] := 0.0000;
    A_mat[4, 4] := 0.9890;
    A_mat[4, 5] := -0.0028;
    A_mat[4, 6] := 0.0000;
    A_mat[4, 7] := 0.0000;
    A_mat[4, 8] := 0.0000;
    A_mat[5, 1] := 0.0000;
    A_mat[5, 2] := 0.0000;
    A_mat[5, 3] := 0.0000;
    A_mat[5, 4] := 0.0385;
    A_mat[5, 5] := 0.9720;
    A_mat[5, 6] := 0.0000;
    A_mat[5, 7] := 0.0000;
    A_mat[5, 8] := 0.0000;
    A_mat[6, 1] := 0.0000;
    A_mat[6, 2] := 0.0000;
    A_mat[6, 3] := 0.0000;
    A_mat[6, 4] := 0.0082;
    A_mat[6, 5] := 0.0450;
    A_mat[6, 6] := 0.9810;
    A_mat[6, 7] := 0.0000;
    A_mat[6, 8] := 0.0000;
    A_mat[7, 1] := 0.0000;
    A_mat[7, 2] := 0.0000;
    A_mat[7, 3] := 0.0000;
    A_mat[7, 4] := 0.0000;
    A_mat[7, 5] := 0.0000;
    A_mat[7, 6] := 0.0000;
    A_mat[7, 7] := 0.9915;
    A_mat[7, 8] := 0.0000;
    A_mat[8, 1] := 0.0000;
    A_mat[8, 2] := 0.0008;
    A_mat[8, 3] := 0.0000;
    A_mat[8, 4] := 0.0000;
    A_mat[8, 5] := 0.0000;
    A_mat[8, 6] := 0.0000;
    A_mat[8, 7] := 0.0000;
    A_mat[8, 8] := 0.9998;

    B_mat[1, 1] := 0.0210;
    B_mat[1, 2] := 0.0000;
    B_mat[1, 3] := -0.0008;
    B_mat[1, 4] := 0.0000;
    B_mat[1, 5] := 0.0000;
    B_mat[1, 6] := 0.0000;
    B_mat[2, 1] := 0.0000;
    B_mat[2, 2] := -0.0185;
    B_mat[2, 3] := 0.0000;
    B_mat[2, 4] := 0.0000;
    B_mat[2, 5] := 0.0000;
    B_mat[2, 6] := 0.0000;
    B_mat[3, 1] := 0.0045;
    B_mat[3, 2] := 0.0000;
    B_mat[3, 3] := 0.0420;
    B_mat[3, 4] := 0.0000;
    B_mat[3, 5] := 0.0000;
    B_mat[3, 6] := 0.0000;
    B_mat[4, 1] := 0.0000;
    B_mat[4, 2] := 0.0000;
    B_mat[4, 3] := 0.0000;
    B_mat[4, 4] := -0.0012;
    B_mat[4, 5] := 0.0285;
    B_mat[4, 6] := 0.0000;
    B_mat[5, 1] := 0.0000;
    B_mat[5, 2] := 0.0000;
    B_mat[5, 3] := 0.0000;
    B_mat[5, 4] := 0.0820;
    B_mat[5, 5] := 0.0150;
    B_mat[5, 6] := 0.0000;
    B_mat[6, 1] := 0.0000;
    B_mat[6, 2] := 0.0000;
    B_mat[6, 3] := 0.0000;
    B_mat[6, 4] := 0.0340;
    B_mat[6, 5] := 0.0085;
    B_mat[6, 6] := 0.0000;
    B_mat[7, 1] := 0.0000;
    B_mat[7, 2] := 0.0000;
    B_mat[7, 3] := 0.0000;
    B_mat[7, 4] := 0.0000;
    B_mat[7, 5] := 0.0000;
    B_mat[7, 6] := 0.0380;
    B_mat[8, 1] := 0.0000;
    B_mat[8, 2] := 0.0002;
    B_mat[8, 3] := 0.0000;
    B_mat[8, 4] := 0.0000;
    B_mat[8, 5] := 0.0000;
    B_mat[8, 6] := 0.0000;

    C_mat[1, 1] := 1.0000;
    C_mat[1, 2] := 0.0000;
    C_mat[1, 3] := 0.0000;
    C_mat[1, 4] := 0.0000;
    C_mat[1, 5] := 0.0000;
    C_mat[1, 6] := 0.0000;
    C_mat[1, 7] := 0.0000;
    C_mat[1, 8] := 0.0000;
    C_mat[2, 1] := 0.0000;
    C_mat[2, 2] := 1.0000;
    C_mat[2, 3] := 0.0000;
    C_mat[2, 4] := 0.0000;
    C_mat[2, 5] := 0.0000;
    C_mat[2, 6] := 0.0000;
    C_mat[2, 7] := 0.0000;
    C_mat[2, 8] := 0.0000;
    C_mat[3, 1] := 0.0000;
    C_mat[3, 2] := 0.0000;
    C_mat[3, 3] := 0.0000;
    C_mat[3, 4] := 0.0000;
    C_mat[3, 5] := 0.0000;
    C_mat[3, 6] := 0.0000;
    C_mat[3, 7] := 1.0000;
    C_mat[3, 8] := 0.0000;
    C_mat[4, 1] := 0.0000;
    C_mat[4, 2] := 0.0000;
    C_mat[4, 3] := 0.0000;
    C_mat[4, 4] := 1.0000;
    C_mat[4, 5] := 0.0000;
    C_mat[4, 6] := 0.0000;
    C_mat[4, 7] := 0.0000;
    C_mat[4, 8] := 0.0000;
    C_mat[5, 1] := 0.0000;
    C_mat[5, 2] := 0.0000;
    C_mat[5, 3] := 0.0000;
    C_mat[5, 4] := 0.0000;
    C_mat[5, 5] := 0.0000;
    C_mat[5, 6] := 1.0000;
    C_mat[5, 7] := 0.0000;
    C_mat[5, 8] := 0.0000;
    C_mat[6, 1] := 0.0000;
    C_mat[6, 2] := 0.9200;
    C_mat[6, 3] := 0.0000;
    C_mat[6, 4] := 0.0000;
    C_mat[6, 5] := 0.0000;
    C_mat[6, 6] := 0.0000;
    C_mat[6, 7] := 0.0000;
    C_mat[6, 8] := 0.0550;

    D_mat[1, 1] := 0.0000;
    D_mat[1, 2] := 0.0000;
    D_mat[1, 3] := 0.0000;
    D_mat[1, 4] := 0.0000;
    D_mat[1, 5] := 0.0000;
    D_mat[1, 6] := 0.0000;
    D_mat[2, 1] := 0.0000;
    D_mat[2, 2] := 0.0000;
    D_mat[2, 3] := 0.0000;
    D_mat[2, 4] := 0.0000;
    D_mat[2, 5] := 0.0000;
    D_mat[2, 6] := 0.0000;
    D_mat[3, 1] := 0.0000;
    D_mat[3, 2] := 0.0000;
    D_mat[3, 3] := 0.0000;
    D_mat[3, 4] := 0.0000;
    D_mat[3, 5] := 0.0000;
    D_mat[3, 6] := 0.0015;
    D_mat[4, 1] := 0.0000;
    D_mat[4, 2] := 0.0000;
    D_mat[4, 3] := 0.0000;
    D_mat[4, 4] := 0.0000;
    D_mat[4, 5] := 0.0020;
    D_mat[4, 6] := 0.0000;
    D_mat[5, 1] := 0.0000;
    D_mat[5, 2] := 0.0000;
    D_mat[5, 3] := 0.0000;
    D_mat[5, 4] := 0.0010;
    D_mat[5, 5] := 0.0000;
    D_mat[5, 6] := 0.0000;
    D_mat[6, 1] := 0.0000;
    D_mat[6, 2] := 0.0000;
    D_mat[6, 3] := 0.0000;
    D_mat[6, 4] := 0.0000;
    D_mat[6, 5] := 0.0000;
    D_mat[6, 6] := 0.0000;

    L_obs[1, 1] := 0.3400;
    L_obs[1, 2] := 0.0000;
    L_obs[1, 3] := 0.0000;
    L_obs[1, 4] := 0.0000;
    L_obs[1, 5] := 0.0000;
    L_obs[1, 6] := 0.0000;
    L_obs[2, 1] := 0.0000;
    L_obs[2, 2] := 0.2800;
    L_obs[2, 3] := 0.0000;
    L_obs[2, 4] := 0.0000;
    L_obs[2, 5] := 0.0000;
    L_obs[2, 6] := 0.0000;
    L_obs[3, 1] := 0.0450;
    L_obs[3, 2] := -0.0120;
    L_obs[3, 3] := 0.0000;
    L_obs[3, 4] := 0.0000;
    L_obs[3, 5] := 0.0000;
    L_obs[3, 6] := 0.0000;
    L_obs[4, 1] := 0.0000;
    L_obs[4, 2] := 0.0000;
    L_obs[4, 3] := 0.0000;
    L_obs[4, 4] := 0.3100;
    L_obs[4, 5] := 0.0000;
    L_obs[4, 6] := 0.0000;
    L_obs[5, 1] := 0.0000;
    L_obs[5, 2] := 0.0000;
    L_obs[5, 3] := 0.0000;
    L_obs[5, 4] := 0.0850;
    L_obs[5, 5] := 0.0420;
    L_obs[5, 6] := 0.0000;
    L_obs[6, 1] := 0.0000;
    L_obs[6, 2] := 0.0000;
    L_obs[6, 3] := 0.0000;
    L_obs[6, 4] := 0.0180;
    L_obs[6, 5] := 0.3600;
    L_obs[6, 6] := 0.0000;
    L_obs[7, 1] := 0.0000;
    L_obs[7, 2] := 0.0000;
    L_obs[7, 3] := 0.3800;
    L_obs[7, 4] := 0.0000;
    L_obs[7, 5] := 0.0000;
    L_obs[7, 6] := 0.0000;
    L_obs[8, 1] := 0.0000;
    L_obs[8, 2] := 0.0025;
    L_obs[8, 3] := 0.0000;
    L_obs[8, 4] := 0.0000;
    L_obs[8, 5] := 0.0000;
    L_obs[8, 6] := 0.0520;

    (* Initial state seed *)
    x_state[1] := rSpTankPressure_bar;      (* Manifold pressure [bar] *)
    x_state[2] := rSpTankTemp_degC;          (* Manifold temp [deg C] *)
    x_state[3] := 0.0;                       (* Fill volume deviation [mL] *)
    x_state[4] := rSpLN2HeaderPress_bar;     (* LN2 cryo pressure [bar] *)
    x_state[5] := rSpLN2DoseMass_mg;         (* Headspace N2 dose mass [mg] *)
    x_state[6] := rSpHeadspacePress_bar;     (* Post-cap bottle pressure [bar] *)
    x_state[7] := rSpIsolatorDiffPress_Pa;   (* Isolator overpressure [Pa] *)
    x_state[8] := 0.0;                       (* Lethality rate Fo [min/s] *)

    (* Initialize 60 filling valve angular pitch offsets (360 deg / 60 = 6.0 deg) *)
    rValveAngleOffset_deg[1] := 0.0;
    rValveFillOffset_ms[1] := 0.0;
    rValveDeliveredVol_mL[1] := 0.0;
    rValvePistonPos_mm[1] := 0.0;
    rValveFlowRate_mL_s[1] := 0.0;
    rValveIntegralErr_mL[1] := 0.0;
    bValveActive[1] := FALSE;
    bValveHealthy[1] := TRUE;
    bValveFault[1] := FALSE;
    udiValveCycleCount[1] := 0;
    rValveAngleOffset_deg[2] := 6.0;
    rValveFillOffset_ms[2] := 0.0;
    rValveDeliveredVol_mL[2] := 0.0;
    rValvePistonPos_mm[2] := 0.0;
    rValveFlowRate_mL_s[2] := 0.0;
    rValveIntegralErr_mL[2] := 0.0;
    bValveActive[2] := FALSE;
    bValveHealthy[2] := TRUE;
    bValveFault[2] := FALSE;
    udiValveCycleCount[2] := 0;
    rValveAngleOffset_deg[3] := 12.0;
    rValveFillOffset_ms[3] := 0.0;
    rValveDeliveredVol_mL[3] := 0.0;
    rValvePistonPos_mm[3] := 0.0;
    rValveFlowRate_mL_s[3] := 0.0;
    rValveIntegralErr_mL[3] := 0.0;
    bValveActive[3] := FALSE;
    bValveHealthy[3] := TRUE;
    bValveFault[3] := FALSE;
    udiValveCycleCount[3] := 0;
    rValveAngleOffset_deg[4] := 18.0;
    rValveFillOffset_ms[4] := 0.0;
    rValveDeliveredVol_mL[4] := 0.0;
    rValvePistonPos_mm[4] := 0.0;
    rValveFlowRate_mL_s[4] := 0.0;
    rValveIntegralErr_mL[4] := 0.0;
    bValveActive[4] := FALSE;
    bValveHealthy[4] := TRUE;
    bValveFault[4] := FALSE;
    udiValveCycleCount[4] := 0;
    rValveAngleOffset_deg[5] := 24.0;
    rValveFillOffset_ms[5] := 0.0;
    rValveDeliveredVol_mL[5] := 0.0;
    rValvePistonPos_mm[5] := 0.0;
    rValveFlowRate_mL_s[5] := 0.0;
    rValveIntegralErr_mL[5] := 0.0;
    bValveActive[5] := FALSE;
    bValveHealthy[5] := TRUE;
    bValveFault[5] := FALSE;
    udiValveCycleCount[5] := 0;
    rValveAngleOffset_deg[6] := 30.0;
    rValveFillOffset_ms[6] := 0.0;
    rValveDeliveredVol_mL[6] := 0.0;
    rValvePistonPos_mm[6] := 0.0;
    rValveFlowRate_mL_s[6] := 0.0;
    rValveIntegralErr_mL[6] := 0.0;
    bValveActive[6] := FALSE;
    bValveHealthy[6] := TRUE;
    bValveFault[6] := FALSE;
    udiValveCycleCount[6] := 0;
    rValveAngleOffset_deg[7] := 36.0;
    rValveFillOffset_ms[7] := 0.0;
    rValveDeliveredVol_mL[7] := 0.0;
    rValvePistonPos_mm[7] := 0.0;
    rValveFlowRate_mL_s[7] := 0.0;
    rValveIntegralErr_mL[7] := 0.0;
    bValveActive[7] := FALSE;
    bValveHealthy[7] := TRUE;
    bValveFault[7] := FALSE;
    udiValveCycleCount[7] := 0;
    rValveAngleOffset_deg[8] := 42.0;
    rValveFillOffset_ms[8] := 0.0;
    rValveDeliveredVol_mL[8] := 0.0;
    rValvePistonPos_mm[8] := 0.0;
    rValveFlowRate_mL_s[8] := 0.0;
    rValveIntegralErr_mL[8] := 0.0;
    bValveActive[8] := FALSE;
    bValveHealthy[8] := TRUE;
    bValveFault[8] := FALSE;
    udiValveCycleCount[8] := 0;
    rValveAngleOffset_deg[9] := 48.0;
    rValveFillOffset_ms[9] := 0.0;
    rValveDeliveredVol_mL[9] := 0.0;
    rValvePistonPos_mm[9] := 0.0;
    rValveFlowRate_mL_s[9] := 0.0;
    rValveIntegralErr_mL[9] := 0.0;
    bValveActive[9] := FALSE;
    bValveHealthy[9] := TRUE;
    bValveFault[9] := FALSE;
    udiValveCycleCount[9] := 0;
    rValveAngleOffset_deg[10] := 54.0;
    rValveFillOffset_ms[10] := 0.0;
    rValveDeliveredVol_mL[10] := 0.0;
    rValvePistonPos_mm[10] := 0.0;
    rValveFlowRate_mL_s[10] := 0.0;
    rValveIntegralErr_mL[10] := 0.0;
    bValveActive[10] := FALSE;
    bValveHealthy[10] := TRUE;
    bValveFault[10] := FALSE;
    udiValveCycleCount[10] := 0;
    rValveAngleOffset_deg[11] := 60.0;
    rValveFillOffset_ms[11] := 0.0;
    rValveDeliveredVol_mL[11] := 0.0;
    rValvePistonPos_mm[11] := 0.0;
    rValveFlowRate_mL_s[11] := 0.0;
    rValveIntegralErr_mL[11] := 0.0;
    bValveActive[11] := FALSE;
    bValveHealthy[11] := TRUE;
    bValveFault[11] := FALSE;
    udiValveCycleCount[11] := 0;
    rValveAngleOffset_deg[12] := 66.0;
    rValveFillOffset_ms[12] := 0.0;
    rValveDeliveredVol_mL[12] := 0.0;
    rValvePistonPos_mm[12] := 0.0;
    rValveFlowRate_mL_s[12] := 0.0;
    rValveIntegralErr_mL[12] := 0.0;
    bValveActive[12] := FALSE;
    bValveHealthy[12] := TRUE;
    bValveFault[12] := FALSE;
    udiValveCycleCount[12] := 0;
    rValveAngleOffset_deg[13] := 72.0;
    rValveFillOffset_ms[13] := 0.0;
    rValveDeliveredVol_mL[13] := 0.0;
    rValvePistonPos_mm[13] := 0.0;
    rValveFlowRate_mL_s[13] := 0.0;
    rValveIntegralErr_mL[13] := 0.0;
    bValveActive[13] := FALSE;
    bValveHealthy[13] := TRUE;
    bValveFault[13] := FALSE;
    udiValveCycleCount[13] := 0;
    rValveAngleOffset_deg[14] := 78.0;
    rValveFillOffset_ms[14] := 0.0;
    rValveDeliveredVol_mL[14] := 0.0;
    rValvePistonPos_mm[14] := 0.0;
    rValveFlowRate_mL_s[14] := 0.0;
    rValveIntegralErr_mL[14] := 0.0;
    bValveActive[14] := FALSE;
    bValveHealthy[14] := TRUE;
    bValveFault[14] := FALSE;
    udiValveCycleCount[14] := 0;
    rValveAngleOffset_deg[15] := 84.0;
    rValveFillOffset_ms[15] := 0.0;
    rValveDeliveredVol_mL[15] := 0.0;
    rValvePistonPos_mm[15] := 0.0;
    rValveFlowRate_mL_s[15] := 0.0;
    rValveIntegralErr_mL[15] := 0.0;
    bValveActive[15] := FALSE;
    bValveHealthy[15] := TRUE;
    bValveFault[15] := FALSE;
    udiValveCycleCount[15] := 0;
    rValveAngleOffset_deg[16] := 90.0;
    rValveFillOffset_ms[16] := 0.0;
    rValveDeliveredVol_mL[16] := 0.0;
    rValvePistonPos_mm[16] := 0.0;
    rValveFlowRate_mL_s[16] := 0.0;
    rValveIntegralErr_mL[16] := 0.0;
    bValveActive[16] := FALSE;
    bValveHealthy[16] := TRUE;
    bValveFault[16] := FALSE;
    udiValveCycleCount[16] := 0;
    rValveAngleOffset_deg[17] := 96.0;
    rValveFillOffset_ms[17] := 0.0;
    rValveDeliveredVol_mL[17] := 0.0;
    rValvePistonPos_mm[17] := 0.0;
    rValveFlowRate_mL_s[17] := 0.0;
    rValveIntegralErr_mL[17] := 0.0;
    bValveActive[17] := FALSE;
    bValveHealthy[17] := TRUE;
    bValveFault[17] := FALSE;
    udiValveCycleCount[17] := 0;
    rValveAngleOffset_deg[18] := 102.0;
    rValveFillOffset_ms[18] := 0.0;
    rValveDeliveredVol_mL[18] := 0.0;
    rValvePistonPos_mm[18] := 0.0;
    rValveFlowRate_mL_s[18] := 0.0;
    rValveIntegralErr_mL[18] := 0.0;
    bValveActive[18] := FALSE;
    bValveHealthy[18] := TRUE;
    bValveFault[18] := FALSE;
    udiValveCycleCount[18] := 0;
    rValveAngleOffset_deg[19] := 108.0;
    rValveFillOffset_ms[19] := 0.0;
    rValveDeliveredVol_mL[19] := 0.0;
    rValvePistonPos_mm[19] := 0.0;
    rValveFlowRate_mL_s[19] := 0.0;
    rValveIntegralErr_mL[19] := 0.0;
    bValveActive[19] := FALSE;
    bValveHealthy[19] := TRUE;
    bValveFault[19] := FALSE;
    udiValveCycleCount[19] := 0;
    rValveAngleOffset_deg[20] := 114.0;
    rValveFillOffset_ms[20] := 0.0;
    rValveDeliveredVol_mL[20] := 0.0;
    rValvePistonPos_mm[20] := 0.0;
    rValveFlowRate_mL_s[20] := 0.0;
    rValveIntegralErr_mL[20] := 0.0;
    bValveActive[20] := FALSE;
    bValveHealthy[20] := TRUE;
    bValveFault[20] := FALSE;
    udiValveCycleCount[20] := 0;
    rValveAngleOffset_deg[21] := 120.0;
    rValveFillOffset_ms[21] := 0.0;
    rValveDeliveredVol_mL[21] := 0.0;
    rValvePistonPos_mm[21] := 0.0;
    rValveFlowRate_mL_s[21] := 0.0;
    rValveIntegralErr_mL[21] := 0.0;
    bValveActive[21] := FALSE;
    bValveHealthy[21] := TRUE;
    bValveFault[21] := FALSE;
    udiValveCycleCount[21] := 0;
    rValveAngleOffset_deg[22] := 126.0;
    rValveFillOffset_ms[22] := 0.0;
    rValveDeliveredVol_mL[22] := 0.0;
    rValvePistonPos_mm[22] := 0.0;
    rValveFlowRate_mL_s[22] := 0.0;
    rValveIntegralErr_mL[22] := 0.0;
    bValveActive[22] := FALSE;
    bValveHealthy[22] := TRUE;
    bValveFault[22] := FALSE;
    udiValveCycleCount[22] := 0;
    rValveAngleOffset_deg[23] := 132.0;
    rValveFillOffset_ms[23] := 0.0;
    rValveDeliveredVol_mL[23] := 0.0;
    rValvePistonPos_mm[23] := 0.0;
    rValveFlowRate_mL_s[23] := 0.0;
    rValveIntegralErr_mL[23] := 0.0;
    bValveActive[23] := FALSE;
    bValveHealthy[23] := TRUE;
    bValveFault[23] := FALSE;
    udiValveCycleCount[23] := 0;
    rValveAngleOffset_deg[24] := 138.0;
    rValveFillOffset_ms[24] := 0.0;
    rValveDeliveredVol_mL[24] := 0.0;
    rValvePistonPos_mm[24] := 0.0;
    rValveFlowRate_mL_s[24] := 0.0;
    rValveIntegralErr_mL[24] := 0.0;
    bValveActive[24] := FALSE;
    bValveHealthy[24] := TRUE;
    bValveFault[24] := FALSE;
    udiValveCycleCount[24] := 0;
    rValveAngleOffset_deg[25] := 144.0;
    rValveFillOffset_ms[25] := 0.0;
    rValveDeliveredVol_mL[25] := 0.0;
    rValvePistonPos_mm[25] := 0.0;
    rValveFlowRate_mL_s[25] := 0.0;
    rValveIntegralErr_mL[25] := 0.0;
    bValveActive[25] := FALSE;
    bValveHealthy[25] := TRUE;
    bValveFault[25] := FALSE;
    udiValveCycleCount[25] := 0;
    rValveAngleOffset_deg[26] := 150.0;
    rValveFillOffset_ms[26] := 0.0;
    rValveDeliveredVol_mL[26] := 0.0;
    rValvePistonPos_mm[26] := 0.0;
    rValveFlowRate_mL_s[26] := 0.0;
    rValveIntegralErr_mL[26] := 0.0;
    bValveActive[26] := FALSE;
    bValveHealthy[26] := TRUE;
    bValveFault[26] := FALSE;
    udiValveCycleCount[26] := 0;
    rValveAngleOffset_deg[27] := 156.0;
    rValveFillOffset_ms[27] := 0.0;
    rValveDeliveredVol_mL[27] := 0.0;
    rValvePistonPos_mm[27] := 0.0;
    rValveFlowRate_mL_s[27] := 0.0;
    rValveIntegralErr_mL[27] := 0.0;
    bValveActive[27] := FALSE;
    bValveHealthy[27] := TRUE;
    bValveFault[27] := FALSE;
    udiValveCycleCount[27] := 0;
    rValveAngleOffset_deg[28] := 162.0;
    rValveFillOffset_ms[28] := 0.0;
    rValveDeliveredVol_mL[28] := 0.0;
    rValvePistonPos_mm[28] := 0.0;
    rValveFlowRate_mL_s[28] := 0.0;
    rValveIntegralErr_mL[28] := 0.0;
    bValveActive[28] := FALSE;
    bValveHealthy[28] := TRUE;
    bValveFault[28] := FALSE;
    udiValveCycleCount[28] := 0;
    rValveAngleOffset_deg[29] := 168.0;
    rValveFillOffset_ms[29] := 0.0;
    rValveDeliveredVol_mL[29] := 0.0;
    rValvePistonPos_mm[29] := 0.0;
    rValveFlowRate_mL_s[29] := 0.0;
    rValveIntegralErr_mL[29] := 0.0;
    bValveActive[29] := FALSE;
    bValveHealthy[29] := TRUE;
    bValveFault[29] := FALSE;
    udiValveCycleCount[29] := 0;
    rValveAngleOffset_deg[30] := 174.0;
    rValveFillOffset_ms[30] := 0.0;
    rValveDeliveredVol_mL[30] := 0.0;
    rValvePistonPos_mm[30] := 0.0;
    rValveFlowRate_mL_s[30] := 0.0;
    rValveIntegralErr_mL[30] := 0.0;
    bValveActive[30] := FALSE;
    bValveHealthy[30] := TRUE;
    bValveFault[30] := FALSE;
    udiValveCycleCount[30] := 0;
    rValveAngleOffset_deg[31] := 180.0;
    rValveFillOffset_ms[31] := 0.0;
    rValveDeliveredVol_mL[31] := 0.0;
    rValvePistonPos_mm[31] := 0.0;
    rValveFlowRate_mL_s[31] := 0.0;
    rValveIntegralErr_mL[31] := 0.0;
    bValveActive[31] := FALSE;
    bValveHealthy[31] := TRUE;
    bValveFault[31] := FALSE;
    udiValveCycleCount[31] := 0;
    rValveAngleOffset_deg[32] := 186.0;
    rValveFillOffset_ms[32] := 0.0;
    rValveDeliveredVol_mL[32] := 0.0;
    rValvePistonPos_mm[32] := 0.0;
    rValveFlowRate_mL_s[32] := 0.0;
    rValveIntegralErr_mL[32] := 0.0;
    bValveActive[32] := FALSE;
    bValveHealthy[32] := TRUE;
    bValveFault[32] := FALSE;
    udiValveCycleCount[32] := 0;
    rValveAngleOffset_deg[33] := 192.0;
    rValveFillOffset_ms[33] := 0.0;
    rValveDeliveredVol_mL[33] := 0.0;
    rValvePistonPos_mm[33] := 0.0;
    rValveFlowRate_mL_s[33] := 0.0;
    rValveIntegralErr_mL[33] := 0.0;
    bValveActive[33] := FALSE;
    bValveHealthy[33] := TRUE;
    bValveFault[33] := FALSE;
    udiValveCycleCount[33] := 0;
    rValveAngleOffset_deg[34] := 198.0;
    rValveFillOffset_ms[34] := 0.0;
    rValveDeliveredVol_mL[34] := 0.0;
    rValvePistonPos_mm[34] := 0.0;
    rValveFlowRate_mL_s[34] := 0.0;
    rValveIntegralErr_mL[34] := 0.0;
    bValveActive[34] := FALSE;
    bValveHealthy[34] := TRUE;
    bValveFault[34] := FALSE;
    udiValveCycleCount[34] := 0;
    rValveAngleOffset_deg[35] := 204.0;
    rValveFillOffset_ms[35] := 0.0;
    rValveDeliveredVol_mL[35] := 0.0;
    rValvePistonPos_mm[35] := 0.0;
    rValveFlowRate_mL_s[35] := 0.0;
    rValveIntegralErr_mL[35] := 0.0;
    bValveActive[35] := FALSE;
    bValveHealthy[35] := TRUE;
    bValveFault[35] := FALSE;
    udiValveCycleCount[35] := 0;
    rValveAngleOffset_deg[36] := 210.0;
    rValveFillOffset_ms[36] := 0.0;
    rValveDeliveredVol_mL[36] := 0.0;
    rValvePistonPos_mm[36] := 0.0;
    rValveFlowRate_mL_s[36] := 0.0;
    rValveIntegralErr_mL[36] := 0.0;
    bValveActive[36] := FALSE;
    bValveHealthy[36] := TRUE;
    bValveFault[36] := FALSE;
    udiValveCycleCount[36] := 0;
    rValveAngleOffset_deg[37] := 216.0;
    rValveFillOffset_ms[37] := 0.0;
    rValveDeliveredVol_mL[37] := 0.0;
    rValvePistonPos_mm[37] := 0.0;
    rValveFlowRate_mL_s[37] := 0.0;
    rValveIntegralErr_mL[37] := 0.0;
    bValveActive[37] := FALSE;
    bValveHealthy[37] := TRUE;
    bValveFault[37] := FALSE;
    udiValveCycleCount[37] := 0;
    rValveAngleOffset_deg[38] := 222.0;
    rValveFillOffset_ms[38] := 0.0;
    rValveDeliveredVol_mL[38] := 0.0;
    rValvePistonPos_mm[38] := 0.0;
    rValveFlowRate_mL_s[38] := 0.0;
    rValveIntegralErr_mL[38] := 0.0;
    bValveActive[38] := FALSE;
    bValveHealthy[38] := TRUE;
    bValveFault[38] := FALSE;
    udiValveCycleCount[38] := 0;
    rValveAngleOffset_deg[39] := 228.0;
    rValveFillOffset_ms[39] := 0.0;
    rValveDeliveredVol_mL[39] := 0.0;
    rValvePistonPos_mm[39] := 0.0;
    rValveFlowRate_mL_s[39] := 0.0;
    rValveIntegralErr_mL[39] := 0.0;
    bValveActive[39] := FALSE;
    bValveHealthy[39] := TRUE;
    bValveFault[39] := FALSE;
    udiValveCycleCount[39] := 0;
    rValveAngleOffset_deg[40] := 234.0;
    rValveFillOffset_ms[40] := 0.0;
    rValveDeliveredVol_mL[40] := 0.0;
    rValvePistonPos_mm[40] := 0.0;
    rValveFlowRate_mL_s[40] := 0.0;
    rValveIntegralErr_mL[40] := 0.0;
    bValveActive[40] := FALSE;
    bValveHealthy[40] := TRUE;
    bValveFault[40] := FALSE;
    udiValveCycleCount[40] := 0;
    rValveAngleOffset_deg[41] := 240.0;
    rValveFillOffset_ms[41] := 0.0;
    rValveDeliveredVol_mL[41] := 0.0;
    rValvePistonPos_mm[41] := 0.0;
    rValveFlowRate_mL_s[41] := 0.0;
    rValveIntegralErr_mL[41] := 0.0;
    bValveActive[41] := FALSE;
    bValveHealthy[41] := TRUE;
    bValveFault[41] := FALSE;
    udiValveCycleCount[41] := 0;
    rValveAngleOffset_deg[42] := 246.0;
    rValveFillOffset_ms[42] := 0.0;
    rValveDeliveredVol_mL[42] := 0.0;
    rValvePistonPos_mm[42] := 0.0;
    rValveFlowRate_mL_s[42] := 0.0;
    rValveIntegralErr_mL[42] := 0.0;
    bValveActive[42] := FALSE;
    bValveHealthy[42] := TRUE;
    bValveFault[42] := FALSE;
    udiValveCycleCount[42] := 0;
    rValveAngleOffset_deg[43] := 252.0;
    rValveFillOffset_ms[43] := 0.0;
    rValveDeliveredVol_mL[43] := 0.0;
    rValvePistonPos_mm[43] := 0.0;
    rValveFlowRate_mL_s[43] := 0.0;
    rValveIntegralErr_mL[43] := 0.0;
    bValveActive[43] := FALSE;
    bValveHealthy[43] := TRUE;
    bValveFault[43] := FALSE;
    udiValveCycleCount[43] := 0;
    rValveAngleOffset_deg[44] := 258.0;
    rValveFillOffset_ms[44] := 0.0;
    rValveDeliveredVol_mL[44] := 0.0;
    rValvePistonPos_mm[44] := 0.0;
    rValveFlowRate_mL_s[44] := 0.0;
    rValveIntegralErr_mL[44] := 0.0;
    bValveActive[44] := FALSE;
    bValveHealthy[44] := TRUE;
    bValveFault[44] := FALSE;
    udiValveCycleCount[44] := 0;
    rValveAngleOffset_deg[45] := 264.0;
    rValveFillOffset_ms[45] := 0.0;
    rValveDeliveredVol_mL[45] := 0.0;
    rValvePistonPos_mm[45] := 0.0;
    rValveFlowRate_mL_s[45] := 0.0;
    rValveIntegralErr_mL[45] := 0.0;
    bValveActive[45] := FALSE;
    bValveHealthy[45] := TRUE;
    bValveFault[45] := FALSE;
    udiValveCycleCount[45] := 0;
    rValveAngleOffset_deg[46] := 270.0;
    rValveFillOffset_ms[46] := 0.0;
    rValveDeliveredVol_mL[46] := 0.0;
    rValvePistonPos_mm[46] := 0.0;
    rValveFlowRate_mL_s[46] := 0.0;
    rValveIntegralErr_mL[46] := 0.0;
    bValveActive[46] := FALSE;
    bValveHealthy[46] := TRUE;
    bValveFault[46] := FALSE;
    udiValveCycleCount[46] := 0;
    rValveAngleOffset_deg[47] := 276.0;
    rValveFillOffset_ms[47] := 0.0;
    rValveDeliveredVol_mL[47] := 0.0;
    rValvePistonPos_mm[47] := 0.0;
    rValveFlowRate_mL_s[47] := 0.0;
    rValveIntegralErr_mL[47] := 0.0;
    bValveActive[47] := FALSE;
    bValveHealthy[47] := TRUE;
    bValveFault[47] := FALSE;
    udiValveCycleCount[47] := 0;
    rValveAngleOffset_deg[48] := 282.0;
    rValveFillOffset_ms[48] := 0.0;
    rValveDeliveredVol_mL[48] := 0.0;
    rValvePistonPos_mm[48] := 0.0;
    rValveFlowRate_mL_s[48] := 0.0;
    rValveIntegralErr_mL[48] := 0.0;
    bValveActive[48] := FALSE;
    bValveHealthy[48] := TRUE;
    bValveFault[48] := FALSE;
    udiValveCycleCount[48] := 0;
    rValveAngleOffset_deg[49] := 288.0;
    rValveFillOffset_ms[49] := 0.0;
    rValveDeliveredVol_mL[49] := 0.0;
    rValvePistonPos_mm[49] := 0.0;
    rValveFlowRate_mL_s[49] := 0.0;
    rValveIntegralErr_mL[49] := 0.0;
    bValveActive[49] := FALSE;
    bValveHealthy[49] := TRUE;
    bValveFault[49] := FALSE;
    udiValveCycleCount[49] := 0;
    rValveAngleOffset_deg[50] := 294.0;
    rValveFillOffset_ms[50] := 0.0;
    rValveDeliveredVol_mL[50] := 0.0;
    rValvePistonPos_mm[50] := 0.0;
    rValveFlowRate_mL_s[50] := 0.0;
    rValveIntegralErr_mL[50] := 0.0;
    bValveActive[50] := FALSE;
    bValveHealthy[50] := TRUE;
    bValveFault[50] := FALSE;
    udiValveCycleCount[50] := 0;
    rValveAngleOffset_deg[51] := 300.0;
    rValveFillOffset_ms[51] := 0.0;
    rValveDeliveredVol_mL[51] := 0.0;
    rValvePistonPos_mm[51] := 0.0;
    rValveFlowRate_mL_s[51] := 0.0;
    rValveIntegralErr_mL[51] := 0.0;
    bValveActive[51] := FALSE;
    bValveHealthy[51] := TRUE;
    bValveFault[51] := FALSE;
    udiValveCycleCount[51] := 0;
    rValveAngleOffset_deg[52] := 306.0;
    rValveFillOffset_ms[52] := 0.0;
    rValveDeliveredVol_mL[52] := 0.0;
    rValvePistonPos_mm[52] := 0.0;
    rValveFlowRate_mL_s[52] := 0.0;
    rValveIntegralErr_mL[52] := 0.0;
    bValveActive[52] := FALSE;
    bValveHealthy[52] := TRUE;
    bValveFault[52] := FALSE;
    udiValveCycleCount[52] := 0;
    rValveAngleOffset_deg[53] := 312.0;
    rValveFillOffset_ms[53] := 0.0;
    rValveDeliveredVol_mL[53] := 0.0;
    rValvePistonPos_mm[53] := 0.0;
    rValveFlowRate_mL_s[53] := 0.0;
    rValveIntegralErr_mL[53] := 0.0;
    bValveActive[53] := FALSE;
    bValveHealthy[53] := TRUE;
    bValveFault[53] := FALSE;
    udiValveCycleCount[53] := 0;
    rValveAngleOffset_deg[54] := 318.0;
    rValveFillOffset_ms[54] := 0.0;
    rValveDeliveredVol_mL[54] := 0.0;
    rValvePistonPos_mm[54] := 0.0;
    rValveFlowRate_mL_s[54] := 0.0;
    rValveIntegralErr_mL[54] := 0.0;
    bValveActive[54] := FALSE;
    bValveHealthy[54] := TRUE;
    bValveFault[54] := FALSE;
    udiValveCycleCount[54] := 0;
    rValveAngleOffset_deg[55] := 324.0;
    rValveFillOffset_ms[55] := 0.0;
    rValveDeliveredVol_mL[55] := 0.0;
    rValvePistonPos_mm[55] := 0.0;
    rValveFlowRate_mL_s[55] := 0.0;
    rValveIntegralErr_mL[55] := 0.0;
    bValveActive[55] := FALSE;
    bValveHealthy[55] := TRUE;
    bValveFault[55] := FALSE;
    udiValveCycleCount[55] := 0;
    rValveAngleOffset_deg[56] := 330.0;
    rValveFillOffset_ms[56] := 0.0;
    rValveDeliveredVol_mL[56] := 0.0;
    rValvePistonPos_mm[56] := 0.0;
    rValveFlowRate_mL_s[56] := 0.0;
    rValveIntegralErr_mL[56] := 0.0;
    bValveActive[56] := FALSE;
    bValveHealthy[56] := TRUE;
    bValveFault[56] := FALSE;
    udiValveCycleCount[56] := 0;
    rValveAngleOffset_deg[57] := 336.0;
    rValveFillOffset_ms[57] := 0.0;
    rValveDeliveredVol_mL[57] := 0.0;
    rValvePistonPos_mm[57] := 0.0;
    rValveFlowRate_mL_s[57] := 0.0;
    rValveIntegralErr_mL[57] := 0.0;
    bValveActive[57] := FALSE;
    bValveHealthy[57] := TRUE;
    bValveFault[57] := FALSE;
    udiValveCycleCount[57] := 0;
    rValveAngleOffset_deg[58] := 342.0;
    rValveFillOffset_ms[58] := 0.0;
    rValveDeliveredVol_mL[58] := 0.0;
    rValvePistonPos_mm[58] := 0.0;
    rValveFlowRate_mL_s[58] := 0.0;
    rValveIntegralErr_mL[58] := 0.0;
    bValveActive[58] := FALSE;
    bValveHealthy[58] := TRUE;
    bValveFault[58] := FALSE;
    udiValveCycleCount[58] := 0;
    rValveAngleOffset_deg[59] := 348.0;
    rValveFillOffset_ms[59] := 0.0;
    rValveDeliveredVol_mL[59] := 0.0;
    rValvePistonPos_mm[59] := 0.0;
    rValveFlowRate_mL_s[59] := 0.0;
    rValveIntegralErr_mL[59] := 0.0;
    bValveActive[59] := FALSE;
    bValveHealthy[59] := TRUE;
    bValveFault[59] := FALSE;
    udiValveCycleCount[59] := 0;
    rValveAngleOffset_deg[60] := 354.0;
    rValveFillOffset_ms[60] := 0.0;
    rValveDeliveredVol_mL[60] := 0.0;
    rValvePistonPos_mm[60] := 0.0;
    rValveFlowRate_mL_s[60] := 0.0;
    rValveIntegralErr_mL[60] := 0.0;
    bValveActive[60] := FALSE;
    bValveHealthy[60] := TRUE;
    bValveFault[60] := FALSE;
    udiValveCycleCount[60] := 0;

    bObsInitialized := TRUE;
END_IF;

(* --- 2.2 Unrolled Luenberger Observer State Estimation --- *)
(* Step 1: Estimated measurement y_est[1..6] = C * x_state + D * u_curr *)
y_est[1] := (C_mat[1, 1] * x_state[1]) + (C_mat[1, 2] * x_state[2]) + (C_mat[1, 3] * x_state[3]) + (C_mat[1, 4] * x_state[4]) + (C_mat[1, 5] * x_state[5]) + (C_mat[1, 6] * x_state[6]) + (C_mat[1, 7] * x_state[7]) + (C_mat[1, 8] * x_state[8]) + (D_mat[1, 1] * u_curr[1]) + (D_mat[1, 2] * u_curr[2]) + (D_mat[1, 3] * u_curr[3]) + (D_mat[1, 4] * u_curr[4]) + (D_mat[1, 5] * u_curr[5]) + (D_mat[1, 6] * u_curr[6]);
y_est[2] := (C_mat[2, 1] * x_state[1]) + (C_mat[2, 2] * x_state[2]) + (C_mat[2, 3] * x_state[3]) + (C_mat[2, 4] * x_state[4]) + (C_mat[2, 5] * x_state[5]) + (C_mat[2, 6] * x_state[6]) + (C_mat[2, 7] * x_state[7]) + (C_mat[2, 8] * x_state[8]) + (D_mat[2, 1] * u_curr[1]) + (D_mat[2, 2] * u_curr[2]) + (D_mat[2, 3] * u_curr[3]) + (D_mat[2, 4] * u_curr[4]) + (D_mat[2, 5] * u_curr[5]) + (D_mat[2, 6] * u_curr[6]);
y_est[3] := (C_mat[3, 1] * x_state[1]) + (C_mat[3, 2] * x_state[2]) + (C_mat[3, 3] * x_state[3]) + (C_mat[3, 4] * x_state[4]) + (C_mat[3, 5] * x_state[5]) + (C_mat[3, 6] * x_state[6]) + (C_mat[3, 7] * x_state[7]) + (C_mat[3, 8] * x_state[8]) + (D_mat[3, 1] * u_curr[1]) + (D_mat[3, 2] * u_curr[2]) + (D_mat[3, 3] * u_curr[3]) + (D_mat[3, 4] * u_curr[4]) + (D_mat[3, 5] * u_curr[5]) + (D_mat[3, 6] * u_curr[6]);
y_est[4] := (C_mat[4, 1] * x_state[1]) + (C_mat[4, 2] * x_state[2]) + (C_mat[4, 3] * x_state[3]) + (C_mat[4, 4] * x_state[4]) + (C_mat[4, 5] * x_state[5]) + (C_mat[4, 6] * x_state[6]) + (C_mat[4, 7] * x_state[7]) + (C_mat[4, 8] * x_state[8]) + (D_mat[4, 1] * u_curr[1]) + (D_mat[4, 2] * u_curr[2]) + (D_mat[4, 3] * u_curr[3]) + (D_mat[4, 4] * u_curr[4]) + (D_mat[4, 5] * u_curr[5]) + (D_mat[4, 6] * u_curr[6]);
y_est[5] := (C_mat[5, 1] * x_state[1]) + (C_mat[5, 2] * x_state[2]) + (C_mat[5, 3] * x_state[3]) + (C_mat[5, 4] * x_state[4]) + (C_mat[5, 5] * x_state[5]) + (C_mat[5, 6] * x_state[6]) + (C_mat[5, 7] * x_state[7]) + (C_mat[5, 8] * x_state[8]) + (D_mat[5, 1] * u_curr[1]) + (D_mat[5, 2] * u_curr[2]) + (D_mat[5, 3] * u_curr[3]) + (D_mat[5, 4] * u_curr[4]) + (D_mat[5, 5] * u_curr[5]) + (D_mat[5, 6] * u_curr[6]);
y_est[6] := (C_mat[6, 1] * x_state[1]) + (C_mat[6, 2] * x_state[2]) + (C_mat[6, 3] * x_state[3]) + (C_mat[6, 4] * x_state[4]) + (C_mat[6, 5] * x_state[5]) + (C_mat[6, 6] * x_state[6]) + (C_mat[6, 7] * x_state[7]) + (C_mat[6, 8] * x_state[8]) + (D_mat[6, 1] * u_curr[1]) + (D_mat[6, 2] * u_curr[2]) + (D_mat[6, 3] * u_curr[3]) + (D_mat[6, 4] * u_curr[4]) + (D_mat[6, 5] * u_curr[5]) + (D_mat[6, 6] * u_curr[6]);

(* Step 2: Measurement innovation residual y_innov[1..6] = y_meas - y_est *)
y_innov[1] := y_meas[1] - y_est[1];
y_innov[2] := y_meas[2] - y_est[2];
y_innov[3] := y_meas[3] - y_est[3];
y_innov[4] := y_meas[4] - y_est[4];
y_innov[5] := y_meas[5] - y_est[5];
y_innov[6] := y_meas[6] - y_est[6];

(* Step 3: Prior state prediction x_pred[1..8] = A * x_state + B * u_curr *)
x_pred[1] := (A_mat[1, 1] * x_state[1]) + (A_mat[1, 2] * x_state[2]) + (A_mat[1, 3] * x_state[3]) + (A_mat[1, 4] * x_state[4]) + (A_mat[1, 5] * x_state[5]) + (A_mat[1, 6] * x_state[6]) + (A_mat[1, 7] * x_state[7]) + (A_mat[1, 8] * x_state[8]) + (B_mat[1, 1] * u_curr[1]) + (B_mat[1, 2] * u_curr[2]) + (B_mat[1, 3] * u_curr[3]) + (B_mat[1, 4] * u_curr[4]) + (B_mat[1, 5] * u_curr[5]) + (B_mat[1, 6] * u_curr[6]);
x_pred[2] := (A_mat[2, 1] * x_state[1]) + (A_mat[2, 2] * x_state[2]) + (A_mat[2, 3] * x_state[3]) + (A_mat[2, 4] * x_state[4]) + (A_mat[2, 5] * x_state[5]) + (A_mat[2, 6] * x_state[6]) + (A_mat[2, 7] * x_state[7]) + (A_mat[2, 8] * x_state[8]) + (B_mat[2, 1] * u_curr[1]) + (B_mat[2, 2] * u_curr[2]) + (B_mat[2, 3] * u_curr[3]) + (B_mat[2, 4] * u_curr[4]) + (B_mat[2, 5] * u_curr[5]) + (B_mat[2, 6] * u_curr[6]);
x_pred[3] := (A_mat[3, 1] * x_state[1]) + (A_mat[3, 2] * x_state[2]) + (A_mat[3, 3] * x_state[3]) + (A_mat[3, 4] * x_state[4]) + (A_mat[3, 5] * x_state[5]) + (A_mat[3, 6] * x_state[6]) + (A_mat[3, 7] * x_state[7]) + (A_mat[3, 8] * x_state[8]) + (B_mat[3, 1] * u_curr[1]) + (B_mat[3, 2] * u_curr[2]) + (B_mat[3, 3] * u_curr[3]) + (B_mat[3, 4] * u_curr[4]) + (B_mat[3, 5] * u_curr[5]) + (B_mat[3, 6] * u_curr[6]);
x_pred[4] := (A_mat[4, 1] * x_state[1]) + (A_mat[4, 2] * x_state[2]) + (A_mat[4, 3] * x_state[3]) + (A_mat[4, 4] * x_state[4]) + (A_mat[4, 5] * x_state[5]) + (A_mat[4, 6] * x_state[6]) + (A_mat[4, 7] * x_state[7]) + (A_mat[4, 8] * x_state[8]) + (B_mat[4, 1] * u_curr[1]) + (B_mat[4, 2] * u_curr[2]) + (B_mat[4, 3] * u_curr[3]) + (B_mat[4, 4] * u_curr[4]) + (B_mat[4, 5] * u_curr[5]) + (B_mat[4, 6] * u_curr[6]);
x_pred[5] := (A_mat[5, 1] * x_state[1]) + (A_mat[5, 2] * x_state[2]) + (A_mat[5, 3] * x_state[3]) + (A_mat[5, 4] * x_state[4]) + (A_mat[5, 5] * x_state[5]) + (A_mat[5, 6] * x_state[6]) + (A_mat[5, 7] * x_state[7]) + (A_mat[5, 8] * x_state[8]) + (B_mat[5, 1] * u_curr[1]) + (B_mat[5, 2] * u_curr[2]) + (B_mat[5, 3] * u_curr[3]) + (B_mat[5, 4] * u_curr[4]) + (B_mat[5, 5] * u_curr[5]) + (B_mat[5, 6] * u_curr[6]);
x_pred[6] := (A_mat[6, 1] * x_state[1]) + (A_mat[6, 2] * x_state[2]) + (A_mat[6, 3] * x_state[3]) + (A_mat[6, 4] * x_state[4]) + (A_mat[6, 5] * x_state[5]) + (A_mat[6, 6] * x_state[6]) + (A_mat[6, 7] * x_state[7]) + (A_mat[6, 8] * x_state[8]) + (B_mat[6, 1] * u_curr[1]) + (B_mat[6, 2] * u_curr[2]) + (B_mat[6, 3] * u_curr[3]) + (B_mat[6, 4] * u_curr[4]) + (B_mat[6, 5] * u_curr[5]) + (B_mat[6, 6] * u_curr[6]);
x_pred[7] := (A_mat[7, 1] * x_state[1]) + (A_mat[7, 2] * x_state[2]) + (A_mat[7, 3] * x_state[3]) + (A_mat[7, 4] * x_state[4]) + (A_mat[7, 5] * x_state[5]) + (A_mat[7, 6] * x_state[6]) + (A_mat[7, 7] * x_state[7]) + (A_mat[7, 8] * x_state[8]) + (B_mat[7, 1] * u_curr[1]) + (B_mat[7, 2] * u_curr[2]) + (B_mat[7, 3] * u_curr[3]) + (B_mat[7, 4] * u_curr[4]) + (B_mat[7, 5] * u_curr[5]) + (B_mat[7, 6] * u_curr[6]);
x_pred[8] := (A_mat[8, 1] * x_state[1]) + (A_mat[8, 2] * x_state[2]) + (A_mat[8, 3] * x_state[3]) + (A_mat[8, 4] * x_state[4]) + (A_mat[8, 5] * x_state[5]) + (A_mat[8, 6] * x_state[6]) + (A_mat[8, 7] * x_state[7]) + (A_mat[8, 8] * x_state[8]) + (B_mat[8, 1] * u_curr[1]) + (B_mat[8, 2] * u_curr[2]) + (B_mat[8, 3] * u_curr[3]) + (B_mat[8, 4] * u_curr[4]) + (B_mat[8, 5] * u_curr[5]) + (B_mat[8, 6] * u_curr[6]);

(* Step 4: A-Posteriori State Update x_state[1..8] = x_pred + L * y_innov *)
x_state[1] := x_pred[1] + (L_obs[1, 1] * y_innov[1]) + (L_obs[1, 2] * y_innov[2]) + (L_obs[1, 3] * y_innov[3]) + (L_obs[1, 4] * y_innov[4]) + (L_obs[1, 5] * y_innov[5]) + (L_obs[1, 6] * y_innov[6]);
x_state[2] := x_pred[2] + (L_obs[2, 1] * y_innov[1]) + (L_obs[2, 2] * y_innov[2]) + (L_obs[2, 3] * y_innov[3]) + (L_obs[2, 4] * y_innov[4]) + (L_obs[2, 5] * y_innov[5]) + (L_obs[2, 6] * y_innov[6]);
x_state[3] := x_pred[3] + (L_obs[3, 1] * y_innov[1]) + (L_obs[3, 2] * y_innov[2]) + (L_obs[3, 3] * y_innov[3]) + (L_obs[3, 4] * y_innov[4]) + (L_obs[3, 5] * y_innov[5]) + (L_obs[3, 6] * y_innov[6]);
x_state[4] := x_pred[4] + (L_obs[4, 1] * y_innov[1]) + (L_obs[4, 2] * y_innov[2]) + (L_obs[4, 3] * y_innov[3]) + (L_obs[4, 4] * y_innov[4]) + (L_obs[4, 5] * y_innov[5]) + (L_obs[4, 6] * y_innov[6]);
x_state[5] := x_pred[5] + (L_obs[5, 1] * y_innov[1]) + (L_obs[5, 2] * y_innov[2]) + (L_obs[5, 3] * y_innov[3]) + (L_obs[5, 4] * y_innov[4]) + (L_obs[5, 5] * y_innov[5]) + (L_obs[5, 6] * y_innov[6]);
x_state[6] := x_pred[6] + (L_obs[6, 1] * y_innov[1]) + (L_obs[6, 2] * y_innov[2]) + (L_obs[6, 3] * y_innov[3]) + (L_obs[6, 4] * y_innov[4]) + (L_obs[6, 5] * y_innov[5]) + (L_obs[6, 6] * y_innov[6]);
x_state[7] := x_pred[7] + (L_obs[7, 1] * y_innov[1]) + (L_obs[7, 2] * y_innov[2]) + (L_obs[7, 3] * y_innov[3]) + (L_obs[7, 4] * y_innov[4]) + (L_obs[7, 5] * y_innov[5]) + (L_obs[7, 6] * y_innov[6]);
x_state[8] := x_pred[8] + (L_obs[8, 1] * y_innov[1]) + (L_obs[8, 2] * y_innov[2]) + (L_obs[8, 3] * y_innov[3]) + (L_obs[8, 4] * y_innov[4]) + (L_obs[8, 5] * y_innov[5]) + (L_obs[8, 6] * y_innov[6]);

(* --- 2.3 Individual 60-Valve Kinematic & Dynamic Metering Observers --- *)
(* Turret rotary speed: 16.6667 rpm = 100.0 deg/s at nominal 60,000 bph line speed *)
(* Active filling cam sector: 30.0 deg to 270.0 deg (240 deg filling window = 2.40 seconds) *)
FOR iValveIdx := 1 TO 60 DO
    (* Compute instantaneous turret angular position for valve [deg] *)
    rTempA := rCarouselEncoder_deg + rValveAngleOffset_deg[iValveIdx];
    WHILE rTempA >= 360.0 DO
        rTempA := rTempA - 360.0;
    END_WHILE;
    WHILE rTempA < 0.0 DO
        rTempA := rTempA + 360.0;
    END_WHILE;

    (* Check if valve is inside active filling sector [30.0 deg .. 270.0 deg] *)
    IF (rTempA >= 30.0) AND (rTempA <= 270.0) AND (ePackMLState = 6) THEN
        IF NOT bValveActive[iValveIdx] THEN
            (* Valve entered filling sector: Start filling cycle *)
            bValveActive[iValveIdx] := TRUE;
            rValveDeliveredVol_mL[iValveIdx] := 0.0;
            rValvePistonPos_mm[iValveIdx] := 0.0;
            udiValveCycleCount[iValveIdx] := udiValveCycleCount[iValveIdx] + 1;
        END_IF;

        (* Dynamic flow rate based on manifold pressure x_state[1] and piston velocity *)
        (* Nominal volumetric flow rate ~ 208.3 mL/s across 2.4 s window *)
        rTempB := SQRT(MAX(0.1, x_state[1] / 2.20)); (* Pressure square-root orifice scaling *)
        rValveFlowRate_mL_s[iValveIdx] := 208.33 * rTempB * (1.0 + (rValveFillOffset_ms[iValveIdx] * 0.002));
        rValveDeliveredVol_mL[iValveIdx] := rValveDeliveredVol_mL[iValveIdx] + (rValveFlowRate_mL_s[iValveIdx] * (rScanTime_ms * 0.001));
        rValvePistonPos_mm[iValveIdx] := (rValveDeliveredVol_mL[iValveIdx] / rSpFillVolume_mL) * 75.0; (* 75 mm stroke *)
    ELSE
        IF bValveActive[iValveIdx] THEN
            (* Valve exited filling sector: Finalize dosing and update drift correction *)
            bValveActive[iValveIdx] := FALSE;
            rTempC := rValveDeliveredVol_mL[iValveIdx] - rSpFillVolume_mL;
            rValveIntegralErr_mL[iValveIdx] := (0.95 * rValveIntegralErr_mL[iValveIdx]) + (0.05 * rTempC);
            (* Adaptive micro-trim offset adjustment [ms] *)
            rValveFillOffset_ms[iValveIdx] := LIMIT(-15.0, rValveFillOffset_ms[iValveIdx] - (0.45 * rValveIntegralErr_mL[iValveIdx]), 15.0);
            (* Individual valve health and tolerance monitoring *)
            IF ABS(rTempC) > (2.0 * rSpFillTolerance_mL) THEN
                bValveFault[iValveIdx] := TRUE;
                bValveHealthy[iValveIdx] := FALSE;
            ELSE
                bValveFault[iValveIdx] := FALSE;
                bValveHealthy[iValveIdx] := TRUE;
            END_IF;
        END_IF;
        rValveFlowRate_mL_s[iValveIdx] := 0.0;
    END_IF;
END_FOR;

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD & ACTUATOR SLEW LIMITS *)
(* ============================================================================ *)
(* --- 3.1 Initialize MPC Weighting Matrices Q [8x8], R [6x6], P_term [8x8] --- *)
IF bSysFirstScan THEN
    Q_mpc[1, 1] := 25.0000;
    Q_mpc[1, 2] := 0.0000;
    Q_mpc[1, 3] := 0.0000;
    Q_mpc[1, 4] := 0.0000;
    Q_mpc[1, 5] := 0.0000;
    Q_mpc[1, 6] := 0.0000;
    Q_mpc[1, 7] := 0.0000;
    Q_mpc[1, 8] := 0.0000;
    Q_mpc[2, 1] := 0.0000;
    Q_mpc[2, 2] := 15.0000;
    Q_mpc[2, 3] := 0.0000;
    Q_mpc[2, 4] := 0.0000;
    Q_mpc[2, 5] := 0.0000;
    Q_mpc[2, 6] := 0.0000;
    Q_mpc[2, 7] := 0.0000;
    Q_mpc[2, 8] := 0.0000;
    Q_mpc[3, 1] := 0.0000;
    Q_mpc[3, 2] := 0.0000;
    Q_mpc[3, 3] := 40.0000;
    Q_mpc[3, 4] := 0.0000;
    Q_mpc[3, 5] := 0.0000;
    Q_mpc[3, 6] := 0.0000;
    Q_mpc[3, 7] := 0.0000;
    Q_mpc[3, 8] := 0.0000;
    Q_mpc[4, 1] := 0.0000;
    Q_mpc[4, 2] := 0.0000;
    Q_mpc[4, 3] := 0.0000;
    Q_mpc[4, 4] := 30.0000;
    Q_mpc[4, 5] := 0.0000;
    Q_mpc[4, 6] := 0.0000;
    Q_mpc[4, 7] := 0.0000;
    Q_mpc[4, 8] := 0.0000;
    Q_mpc[5, 1] := 0.0000;
    Q_mpc[5, 2] := 0.0000;
    Q_mpc[5, 3] := 0.0000;
    Q_mpc[5, 4] := 0.0000;
    Q_mpc[5, 5] := 35.0000;
    Q_mpc[5, 6] := 0.0000;
    Q_mpc[5, 7] := 0.0000;
    Q_mpc[5, 8] := 0.0000;
    Q_mpc[6, 1] := 0.0000;
    Q_mpc[6, 2] := 0.0000;
    Q_mpc[6, 3] := 0.0000;
    Q_mpc[6, 4] := 0.0000;
    Q_mpc[6, 5] := 0.0000;
    Q_mpc[6, 6] := 28.0000;
    Q_mpc[6, 7] := 0.0000;
    Q_mpc[6, 8] := 0.0000;
    Q_mpc[7, 1] := 0.0000;
    Q_mpc[7, 2] := 0.0000;
    Q_mpc[7, 3] := 0.0000;
    Q_mpc[7, 4] := 0.0000;
    Q_mpc[7, 5] := 0.0000;
    Q_mpc[7, 6] := 0.0000;
    Q_mpc[7, 7] := 18.0000;
    Q_mpc[7, 8] := 0.0000;
    Q_mpc[8, 1] := 0.0000;
    Q_mpc[8, 2] := 0.0000;
    Q_mpc[8, 3] := 0.0000;
    Q_mpc[8, 4] := 0.0000;
    Q_mpc[8, 5] := 0.0000;
    Q_mpc[8, 6] := 0.0000;
    Q_mpc[8, 7] := 0.0000;
    Q_mpc[8, 8] := 10.0000;

    R_mpc[1, 1] := 0.1200;
    R_mpc[1, 2] := 0.0000;
    R_mpc[1, 3] := 0.0000;
    R_mpc[1, 4] := 0.0000;
    R_mpc[1, 5] := 0.0000;
    R_mpc[1, 6] := 0.0000;
    R_mpc[2, 1] := 0.0000;
    R_mpc[2, 2] := 0.2000;
    R_mpc[2, 3] := 0.0000;
    R_mpc[2, 4] := 0.0000;
    R_mpc[2, 5] := 0.0000;
    R_mpc[2, 6] := 0.0000;
    R_mpc[3, 1] := 0.0000;
    R_mpc[3, 2] := 0.0000;
    R_mpc[3, 3] := 0.1500;
    R_mpc[3, 4] := 0.0000;
    R_mpc[3, 5] := 0.0000;
    R_mpc[3, 6] := 0.0000;
    R_mpc[4, 1] := 0.0000;
    R_mpc[4, 2] := 0.0000;
    R_mpc[4, 3] := 0.0000;
    R_mpc[4, 4] := 0.2500;
    R_mpc[4, 5] := 0.0000;
    R_mpc[4, 6] := 0.0000;
    R_mpc[5, 1] := 0.0000;
    R_mpc[5, 2] := 0.0000;
    R_mpc[5, 3] := 0.0000;
    R_mpc[5, 4] := 0.0000;
    R_mpc[5, 5] := 0.1800;
    R_mpc[5, 6] := 0.0000;
    R_mpc[6, 1] := 0.0000;
    R_mpc[6, 2] := 0.0000;
    R_mpc[6, 3] := 0.0000;
    R_mpc[6, 4] := 0.0000;
    R_mpc[6, 5] := 0.0000;
    R_mpc[6, 6] := 0.1000;

    P_term[1, 1] := 42.0000;
    P_term[1, 2] := 0.0000;
    P_term[1, 3] := 0.0000;
    P_term[1, 4] := 0.0000;
    P_term[1, 5] := 0.0000;
    P_term[1, 6] := 0.0000;
    P_term[1, 7] := 0.0000;
    P_term[1, 8] := 0.0000;
    P_term[2, 1] := 0.0000;
    P_term[2, 2] := 24.0000;
    P_term[2, 3] := 0.0000;
    P_term[2, 4] := 0.0000;
    P_term[2, 5] := 0.0000;
    P_term[2, 6] := 0.0000;
    P_term[2, 7] := 0.0000;
    P_term[2, 8] := 0.0000;
    P_term[3, 1] := 0.0000;
    P_term[3, 2] := 0.0000;
    P_term[3, 3] := 68.0000;
    P_term[3, 4] := 0.0000;
    P_term[3, 5] := 0.0000;
    P_term[3, 6] := 0.0000;
    P_term[3, 7] := 0.0000;
    P_term[3, 8] := 0.0000;
    P_term[4, 1] := 0.0000;
    P_term[4, 2] := 0.0000;
    P_term[4, 3] := 0.0000;
    P_term[4, 4] := 52.0000;
    P_term[4, 5] := 0.0000;
    P_term[4, 6] := 0.0000;
    P_term[4, 7] := 0.0000;
    P_term[4, 8] := 0.0000;
    P_term[5, 1] := 0.0000;
    P_term[5, 2] := 0.0000;
    P_term[5, 3] := 0.0000;
    P_term[5, 4] := 0.0000;
    P_term[5, 5] := 60.0000;
    P_term[5, 6] := 0.0000;
    P_term[5, 7] := 0.0000;
    P_term[5, 8] := 0.0000;
    P_term[6, 1] := 0.0000;
    P_term[6, 2] := 0.0000;
    P_term[6, 3] := 0.0000;
    P_term[6, 4] := 0.0000;
    P_term[6, 5] := 0.0000;
    P_term[6, 6] := 48.0000;
    P_term[6, 7] := 0.0000;
    P_term[6, 8] := 0.0000;
    P_term[7, 1] := 0.0000;
    P_term[7, 2] := 0.0000;
    P_term[7, 3] := 0.0000;
    P_term[7, 4] := 0.0000;
    P_term[7, 5] := 0.0000;
    P_term[7, 6] := 0.0000;
    P_term[7, 7] := 30.0000;
    P_term[7, 8] := 0.0000;
    P_term[8, 1] := 0.0000;
    P_term[8, 2] := 0.0000;
    P_term[8, 3] := 0.0000;
    P_term[8, 4] := 0.0000;
    P_term[8, 5] := 0.0000;
    P_term[8, 6] := 0.0000;
    P_term[8, 7] := 0.0000;
    P_term[8, 8] := 16.0000;

    (* Cross-coupling penalties for aseptic pressure, dosing & rigidification *)
    Q_mpc[1, 3] := 2.5000; Q_mpc[3, 1] := 2.5000;
    Q_mpc[4, 5] := 3.2000; Q_mpc[5, 4] := 3.2000;
    Q_mpc[5, 6] := 4.8000; Q_mpc[6, 5] := 4.8000;
    P_term[1, 3] := 4.0000; P_term[3, 1] := 4.0000;
    P_term[4, 5] := 5.2000; P_term[5, 4] := 5.2000;
    P_term[5, 6] := 7.5000; P_term[6, 5] := 7.5000;

    (* Actuator physical saturation bounds & slew rate limits per 1 ms scan *)
    u_min_lim[1] := 0.0;    u_max_lim[1] := 100.0; du_slew_lim[1] := 3.0;  (* Product valve [%] *)
    u_min_lim[2] := 0.0;    u_max_lim[2] := 100.0; du_slew_lim[2] := 2.5;  (* Chiller trim [%] *)
    u_min_lim[3] := -15.0;  u_max_lim[3] := 15.0;  du_slew_lim[3] := 0.8;  (* Global fill offset [ms] *)
    u_min_lim[4] := 5.0;    u_max_lim[4] := 45.0;  du_slew_lim[4] := 1.2;  (* LN2 pulse duration [ms] *)
    u_min_lim[5] := 0.0;    u_max_lim[5] := 100.0; du_slew_lim[5] := 2.0;  (* LN2 pressure reg [%] *)
    u_min_lim[6] := 20.0;   u_max_lim[6] := 100.0; du_slew_lim[6] := 1.5;  (* Isolator blower [%] *)
END_IF;

(* --- 3.2 Build Target Reference Trajectory x_ref_ss[1..8] & Horizon Arrays --- *)
x_ref_ss[1] := rSpTankPressure_bar;        (* Target aseptic tank pressure [bar] *)
x_ref_ss[2] := rSpTankTemp_degC;            (* Target product temperature [deg C] *)
x_ref_ss[3] := 0.0;                         (* Zero liquid fill volume error [mL] *)
x_ref_ss[4] := rSpLN2HeaderPress_bar;       (* Target LN2 header pressure [bar] *)
x_ref_ss[5] := rSpLN2DoseMass_mg;           (* Target cryogenic dose mass [mg] *)
x_ref_ss[6] := rSpHeadspacePress_bar;       (* Target bottle rigidification [bar] *)
x_ref_ss[7] := rSpIsolatorDiffPress_Pa;     (* Target isolator overpressure [Pa] *)
x_ref_ss[8] := 0.0;                         (* Sterility rate base offset *)

x_ref_hor[0, 1] := x_ref_ss[1];
x_ref_hor[0, 2] := x_ref_ss[2];
x_ref_hor[0, 3] := x_ref_ss[3];
x_ref_hor[0, 4] := x_ref_ss[4];
x_ref_hor[0, 5] := x_ref_ss[5];
x_ref_hor[0, 6] := x_ref_ss[6];
x_ref_hor[0, 7] := x_ref_ss[7];
x_ref_hor[0, 8] := x_ref_ss[8];
x_ref_hor[1, 1] := x_ref_ss[1];
x_ref_hor[1, 2] := x_ref_ss[2];
x_ref_hor[1, 3] := x_ref_ss[3];
x_ref_hor[1, 4] := x_ref_ss[4];
x_ref_hor[1, 5] := x_ref_ss[5];
x_ref_hor[1, 6] := x_ref_ss[6];
x_ref_hor[1, 7] := x_ref_ss[7];
x_ref_hor[1, 8] := x_ref_ss[8];
x_ref_hor[2, 1] := x_ref_ss[1];
x_ref_hor[2, 2] := x_ref_ss[2];
x_ref_hor[2, 3] := x_ref_ss[3];
x_ref_hor[2, 4] := x_ref_ss[4];
x_ref_hor[2, 5] := x_ref_ss[5];
x_ref_hor[2, 6] := x_ref_ss[6];
x_ref_hor[2, 7] := x_ref_ss[7];
x_ref_hor[2, 8] := x_ref_ss[8];
x_ref_hor[3, 1] := x_ref_ss[1];
x_ref_hor[3, 2] := x_ref_ss[2];
x_ref_hor[3, 3] := x_ref_ss[3];
x_ref_hor[3, 4] := x_ref_ss[4];
x_ref_hor[3, 5] := x_ref_ss[5];
x_ref_hor[3, 6] := x_ref_ss[6];
x_ref_hor[3, 7] := x_ref_ss[7];
x_ref_hor[3, 8] := x_ref_ss[8];
x_ref_hor[4, 1] := x_ref_ss[1];
x_ref_hor[4, 2] := x_ref_ss[2];
x_ref_hor[4, 3] := x_ref_ss[3];
x_ref_hor[4, 4] := x_ref_ss[4];
x_ref_hor[4, 5] := x_ref_ss[5];
x_ref_hor[4, 6] := x_ref_ss[6];
x_ref_hor[4, 7] := x_ref_ss[7];
x_ref_hor[4, 8] := x_ref_ss[8];
x_ref_hor[5, 1] := x_ref_ss[1];
x_ref_hor[5, 2] := x_ref_ss[2];
x_ref_hor[5, 3] := x_ref_ss[3];
x_ref_hor[5, 4] := x_ref_ss[4];
x_ref_hor[5, 5] := x_ref_ss[5];
x_ref_hor[5, 6] := x_ref_ss[6];
x_ref_hor[5, 7] := x_ref_ss[7];
x_ref_hor[5, 8] := x_ref_ss[8];
x_ref_hor[6, 1] := x_ref_ss[1];
x_ref_hor[6, 2] := x_ref_ss[2];
x_ref_hor[6, 3] := x_ref_ss[3];
x_ref_hor[6, 4] := x_ref_ss[4];
x_ref_hor[6, 5] := x_ref_ss[5];
x_ref_hor[6, 6] := x_ref_ss[6];
x_ref_hor[6, 7] := x_ref_ss[7];
x_ref_hor[6, 8] := x_ref_ss[8];
x_ref_hor[7, 1] := x_ref_ss[1];
x_ref_hor[7, 2] := x_ref_ss[2];
x_ref_hor[7, 3] := x_ref_ss[3];
x_ref_hor[7, 4] := x_ref_ss[4];
x_ref_hor[7, 5] := x_ref_ss[5];
x_ref_hor[7, 6] := x_ref_ss[6];
x_ref_hor[7, 7] := x_ref_ss[7];
x_ref_hor[7, 8] := x_ref_ss[8];
x_ref_hor[8, 1] := x_ref_ss[1];
x_ref_hor[8, 2] := x_ref_ss[2];
x_ref_hor[8, 3] := x_ref_ss[3];
x_ref_hor[8, 4] := x_ref_ss[4];
x_ref_hor[8, 5] := x_ref_ss[5];
x_ref_hor[8, 6] := x_ref_ss[6];
x_ref_hor[8, 7] := x_ref_ss[7];
x_ref_hor[8, 8] := x_ref_ss[8];

u_ref_hor[0, 1] := LIMIT(10.0, rSpTankPressure_bar * 24.5, 85.0);
u_ref_hor[0, 2] := LIMIT(5.0, (25.0 - rSpTankTemp_degC) * 3.2, 75.0);
u_ref_hor[0, 3] := 0.0;
u_ref_hor[0, 4] := rSpLN2PulseDuration_ms;
u_ref_hor[0, 5] := LIMIT(15.0, rSpLN2HeaderPress_bar * 52.0, 85.0);
u_ref_hor[0, 6] := LIMIT(40.0, rSpIsolatorDiffPress_Pa * 1.45, 90.0);
u_ref_hor[1, 1] := LIMIT(10.0, rSpTankPressure_bar * 24.5, 85.0);
u_ref_hor[1, 2] := LIMIT(5.0, (25.0 - rSpTankTemp_degC) * 3.2, 75.0);
u_ref_hor[1, 3] := 0.0;
u_ref_hor[1, 4] := rSpLN2PulseDuration_ms;
u_ref_hor[1, 5] := LIMIT(15.0, rSpLN2HeaderPress_bar * 52.0, 85.0);
u_ref_hor[1, 6] := LIMIT(40.0, rSpIsolatorDiffPress_Pa * 1.45, 90.0);
u_ref_hor[2, 1] := LIMIT(10.0, rSpTankPressure_bar * 24.5, 85.0);
u_ref_hor[2, 2] := LIMIT(5.0, (25.0 - rSpTankTemp_degC) * 3.2, 75.0);
u_ref_hor[2, 3] := 0.0;
u_ref_hor[2, 4] := rSpLN2PulseDuration_ms;
u_ref_hor[2, 5] := LIMIT(15.0, rSpLN2HeaderPress_bar * 52.0, 85.0);
u_ref_hor[2, 6] := LIMIT(40.0, rSpIsolatorDiffPress_Pa * 1.45, 90.0);
u_ref_hor[3, 1] := LIMIT(10.0, rSpTankPressure_bar * 24.5, 85.0);
u_ref_hor[3, 2] := LIMIT(5.0, (25.0 - rSpTankTemp_degC) * 3.2, 75.0);
u_ref_hor[3, 3] := 0.0;
u_ref_hor[3, 4] := rSpLN2PulseDuration_ms;
u_ref_hor[3, 5] := LIMIT(15.0, rSpLN2HeaderPress_bar * 52.0, 85.0);
u_ref_hor[3, 6] := LIMIT(40.0, rSpIsolatorDiffPress_Pa * 1.45, 90.0);
u_ref_hor[4, 1] := LIMIT(10.0, rSpTankPressure_bar * 24.5, 85.0);
u_ref_hor[4, 2] := LIMIT(5.0, (25.0 - rSpTankTemp_degC) * 3.2, 75.0);
u_ref_hor[4, 3] := 0.0;
u_ref_hor[4, 4] := rSpLN2PulseDuration_ms;
u_ref_hor[4, 5] := LIMIT(15.0, rSpLN2HeaderPress_bar * 52.0, 85.0);
u_ref_hor[4, 6] := LIMIT(40.0, rSpIsolatorDiffPress_Pa * 1.45, 90.0);
u_ref_hor[5, 1] := LIMIT(10.0, rSpTankPressure_bar * 24.5, 85.0);
u_ref_hor[5, 2] := LIMIT(5.0, (25.0 - rSpTankTemp_degC) * 3.2, 75.0);
u_ref_hor[5, 3] := 0.0;
u_ref_hor[5, 4] := rSpLN2PulseDuration_ms;
u_ref_hor[5, 5] := LIMIT(15.0, rSpLN2HeaderPress_bar * 52.0, 85.0);
u_ref_hor[5, 6] := LIMIT(40.0, rSpIsolatorDiffPress_Pa * 1.45, 90.0);
u_ref_hor[6, 1] := LIMIT(10.0, rSpTankPressure_bar * 24.5, 85.0);
u_ref_hor[6, 2] := LIMIT(5.0, (25.0 - rSpTankTemp_degC) * 3.2, 75.0);
u_ref_hor[6, 3] := 0.0;
u_ref_hor[6, 4] := rSpLN2PulseDuration_ms;
u_ref_hor[6, 5] := LIMIT(15.0, rSpLN2HeaderPress_bar * 52.0, 85.0);
u_ref_hor[6, 6] := LIMIT(40.0, rSpIsolatorDiffPress_Pa * 1.45, 90.0);
u_ref_hor[7, 1] := LIMIT(10.0, rSpTankPressure_bar * 24.5, 85.0);
u_ref_hor[7, 2] := LIMIT(5.0, (25.0 - rSpTankTemp_degC) * 3.2, 75.0);
u_ref_hor[7, 3] := 0.0;
u_ref_hor[7, 4] := rSpLN2PulseDuration_ms;
u_ref_hor[7, 5] := LIMIT(15.0, rSpLN2HeaderPress_bar * 52.0, 85.0);
u_ref_hor[7, 6] := LIMIT(40.0, rSpIsolatorDiffPress_Pa * 1.45, 90.0);

(* --- 3.3 Execute Unrolled N=8 Receding-Horizon MPC Optimization --- *)
IF bCmdMPCEnable AND (NOT bSIF_SafetyFault) AND bOutSIF_STO_Healthy AND ((ePackMLState = 5) OR (ePackMLState = 6) OR (ePackMLState = 7) OR (ePackMLState = 10)) THEN
    (* Warm-start shift control sequence u_seq[0..7] from previous scan *)
    u_seq[0, 1] := u_seq[1, 1];
    u_seq[0, 2] := u_seq[1, 2];
    u_seq[0, 3] := u_seq[1, 3];
    u_seq[0, 4] := u_seq[1, 4];
    u_seq[0, 5] := u_seq[1, 5];
    u_seq[0, 6] := u_seq[1, 6];
    u_seq[1, 1] := u_seq[2, 1];
    u_seq[1, 2] := u_seq[2, 2];
    u_seq[1, 3] := u_seq[2, 3];
    u_seq[1, 4] := u_seq[2, 4];
    u_seq[1, 5] := u_seq[2, 5];
    u_seq[1, 6] := u_seq[2, 6];
    u_seq[2, 1] := u_seq[3, 1];
    u_seq[2, 2] := u_seq[3, 2];
    u_seq[2, 3] := u_seq[3, 3];
    u_seq[2, 4] := u_seq[3, 4];
    u_seq[2, 5] := u_seq[3, 5];
    u_seq[2, 6] := u_seq[3, 6];
    u_seq[3, 1] := u_seq[4, 1];
    u_seq[3, 2] := u_seq[4, 2];
    u_seq[3, 3] := u_seq[4, 3];
    u_seq[3, 4] := u_seq[4, 4];
    u_seq[3, 5] := u_seq[4, 5];
    u_seq[3, 6] := u_seq[4, 6];
    u_seq[4, 1] := u_seq[5, 1];
    u_seq[4, 2] := u_seq[5, 2];
    u_seq[4, 3] := u_seq[5, 3];
    u_seq[4, 4] := u_seq[5, 4];
    u_seq[4, 5] := u_seq[5, 5];
    u_seq[4, 6] := u_seq[5, 6];
    u_seq[5, 1] := u_seq[6, 1];
    u_seq[5, 2] := u_seq[6, 2];
    u_seq[5, 3] := u_seq[6, 3];
    u_seq[5, 4] := u_seq[6, 4];
    u_seq[5, 5] := u_seq[6, 5];
    u_seq[5, 6] := u_seq[6, 6];
    u_seq[6, 1] := u_seq[7, 1];
    u_seq[6, 2] := u_seq[7, 2];
    u_seq[6, 3] := u_seq[7, 3];
    u_seq[6, 4] := u_seq[7, 4];
    u_seq[6, 5] := u_seq[7, 5];
    u_seq[6, 6] := u_seq[7, 6];
    u_seq[7, 1] := u_seq[6, 1];
    u_seq[7, 2] := u_seq[6, 2];
    u_seq[7, 3] := u_seq[6, 3];
    u_seq[7, 4] := u_seq[6, 4];
    u_seq[7, 5] := u_seq[6, 5];
    u_seq[7, 6] := u_seq[6, 6];

    (* Load current observer state into horizon node k=0 *)
    x_horizon[0, 1] := x_state[1];
    x_horizon[0, 2] := x_state[2];
    x_horizon[0, 3] := x_state[3];
    x_horizon[0, 4] := x_state[4];
    x_horizon[0, 5] := x_state[5];
    x_horizon[0, 6] := x_state[6];
    x_horizon[0, 7] := x_state[7];
    x_horizon[0, 8] := x_state[8];

    (* === Pass 1: Forward Prediction Rollout (k=0..7) === *)
    x_horizon[1, 1] := (A_mat[1, 1] * x_horizon[0, 1]) + (A_mat[1, 2] * x_horizon[0, 2]) + (A_mat[1, 3] * x_horizon[0, 3]) + (A_mat[1, 4] * x_horizon[0, 4]) + (A_mat[1, 5] * x_horizon[0, 5]) + (A_mat[1, 6] * x_horizon[0, 6]) + (A_mat[1, 7] * x_horizon[0, 7]) + (A_mat[1, 8] * x_horizon[0, 8]) + (B_mat[1, 1] * u_seq[0, 1]) + (B_mat[1, 2] * u_seq[0, 2]) + (B_mat[1, 3] * u_seq[0, 3]) + (B_mat[1, 4] * u_seq[0, 4]) + (B_mat[1, 5] * u_seq[0, 5]) + (B_mat[1, 6] * u_seq[0, 6]);
    x_horizon[1, 2] := (A_mat[2, 1] * x_horizon[0, 1]) + (A_mat[2, 2] * x_horizon[0, 2]) + (A_mat[2, 3] * x_horizon[0, 3]) + (A_mat[2, 4] * x_horizon[0, 4]) + (A_mat[2, 5] * x_horizon[0, 5]) + (A_mat[2, 6] * x_horizon[0, 6]) + (A_mat[2, 7] * x_horizon[0, 7]) + (A_mat[2, 8] * x_horizon[0, 8]) + (B_mat[2, 1] * u_seq[0, 1]) + (B_mat[2, 2] * u_seq[0, 2]) + (B_mat[2, 3] * u_seq[0, 3]) + (B_mat[2, 4] * u_seq[0, 4]) + (B_mat[2, 5] * u_seq[0, 5]) + (B_mat[2, 6] * u_seq[0, 6]);
    x_horizon[1, 3] := (A_mat[3, 1] * x_horizon[0, 1]) + (A_mat[3, 2] * x_horizon[0, 2]) + (A_mat[3, 3] * x_horizon[0, 3]) + (A_mat[3, 4] * x_horizon[0, 4]) + (A_mat[3, 5] * x_horizon[0, 5]) + (A_mat[3, 6] * x_horizon[0, 6]) + (A_mat[3, 7] * x_horizon[0, 7]) + (A_mat[3, 8] * x_horizon[0, 8]) + (B_mat[3, 1] * u_seq[0, 1]) + (B_mat[3, 2] * u_seq[0, 2]) + (B_mat[3, 3] * u_seq[0, 3]) + (B_mat[3, 4] * u_seq[0, 4]) + (B_mat[3, 5] * u_seq[0, 5]) + (B_mat[3, 6] * u_seq[0, 6]);
    x_horizon[1, 4] := (A_mat[4, 1] * x_horizon[0, 1]) + (A_mat[4, 2] * x_horizon[0, 2]) + (A_mat[4, 3] * x_horizon[0, 3]) + (A_mat[4, 4] * x_horizon[0, 4]) + (A_mat[4, 5] * x_horizon[0, 5]) + (A_mat[4, 6] * x_horizon[0, 6]) + (A_mat[4, 7] * x_horizon[0, 7]) + (A_mat[4, 8] * x_horizon[0, 8]) + (B_mat[4, 1] * u_seq[0, 1]) + (B_mat[4, 2] * u_seq[0, 2]) + (B_mat[4, 3] * u_seq[0, 3]) + (B_mat[4, 4] * u_seq[0, 4]) + (B_mat[4, 5] * u_seq[0, 5]) + (B_mat[4, 6] * u_seq[0, 6]);
    x_horizon[1, 5] := (A_mat[5, 1] * x_horizon[0, 1]) + (A_mat[5, 2] * x_horizon[0, 2]) + (A_mat[5, 3] * x_horizon[0, 3]) + (A_mat[5, 4] * x_horizon[0, 4]) + (A_mat[5, 5] * x_horizon[0, 5]) + (A_mat[5, 6] * x_horizon[0, 6]) + (A_mat[5, 7] * x_horizon[0, 7]) + (A_mat[5, 8] * x_horizon[0, 8]) + (B_mat[5, 1] * u_seq[0, 1]) + (B_mat[5, 2] * u_seq[0, 2]) + (B_mat[5, 3] * u_seq[0, 3]) + (B_mat[5, 4] * u_seq[0, 4]) + (B_mat[5, 5] * u_seq[0, 5]) + (B_mat[5, 6] * u_seq[0, 6]);
    x_horizon[1, 6] := (A_mat[6, 1] * x_horizon[0, 1]) + (A_mat[6, 2] * x_horizon[0, 2]) + (A_mat[6, 3] * x_horizon[0, 3]) + (A_mat[6, 4] * x_horizon[0, 4]) + (A_mat[6, 5] * x_horizon[0, 5]) + (A_mat[6, 6] * x_horizon[0, 6]) + (A_mat[6, 7] * x_horizon[0, 7]) + (A_mat[6, 8] * x_horizon[0, 8]) + (B_mat[6, 1] * u_seq[0, 1]) + (B_mat[6, 2] * u_seq[0, 2]) + (B_mat[6, 3] * u_seq[0, 3]) + (B_mat[6, 4] * u_seq[0, 4]) + (B_mat[6, 5] * u_seq[0, 5]) + (B_mat[6, 6] * u_seq[0, 6]);
    x_horizon[1, 7] := (A_mat[7, 1] * x_horizon[0, 1]) + (A_mat[7, 2] * x_horizon[0, 2]) + (A_mat[7, 3] * x_horizon[0, 3]) + (A_mat[7, 4] * x_horizon[0, 4]) + (A_mat[7, 5] * x_horizon[0, 5]) + (A_mat[7, 6] * x_horizon[0, 6]) + (A_mat[7, 7] * x_horizon[0, 7]) + (A_mat[7, 8] * x_horizon[0, 8]) + (B_mat[7, 1] * u_seq[0, 1]) + (B_mat[7, 2] * u_seq[0, 2]) + (B_mat[7, 3] * u_seq[0, 3]) + (B_mat[7, 4] * u_seq[0, 4]) + (B_mat[7, 5] * u_seq[0, 5]) + (B_mat[7, 6] * u_seq[0, 6]);
    x_horizon[1, 8] := (A_mat[8, 1] * x_horizon[0, 1]) + (A_mat[8, 2] * x_horizon[0, 2]) + (A_mat[8, 3] * x_horizon[0, 3]) + (A_mat[8, 4] * x_horizon[0, 4]) + (A_mat[8, 5] * x_horizon[0, 5]) + (A_mat[8, 6] * x_horizon[0, 6]) + (A_mat[8, 7] * x_horizon[0, 7]) + (A_mat[8, 8] * x_horizon[0, 8]) + (B_mat[8, 1] * u_seq[0, 1]) + (B_mat[8, 2] * u_seq[0, 2]) + (B_mat[8, 3] * u_seq[0, 3]) + (B_mat[8, 4] * u_seq[0, 4]) + (B_mat[8, 5] * u_seq[0, 5]) + (B_mat[8, 6] * u_seq[0, 6]);
    x_horizon[2, 1] := (A_mat[1, 1] * x_horizon[1, 1]) + (A_mat[1, 2] * x_horizon[1, 2]) + (A_mat[1, 3] * x_horizon[1, 3]) + (A_mat[1, 4] * x_horizon[1, 4]) + (A_mat[1, 5] * x_horizon[1, 5]) + (A_mat[1, 6] * x_horizon[1, 6]) + (A_mat[1, 7] * x_horizon[1, 7]) + (A_mat[1, 8] * x_horizon[1, 8]) + (B_mat[1, 1] * u_seq[1, 1]) + (B_mat[1, 2] * u_seq[1, 2]) + (B_mat[1, 3] * u_seq[1, 3]) + (B_mat[1, 4] * u_seq[1, 4]) + (B_mat[1, 5] * u_seq[1, 5]) + (B_mat[1, 6] * u_seq[1, 6]);
    x_horizon[2, 2] := (A_mat[2, 1] * x_horizon[1, 1]) + (A_mat[2, 2] * x_horizon[1, 2]) + (A_mat[2, 3] * x_horizon[1, 3]) + (A_mat[2, 4] * x_horizon[1, 4]) + (A_mat[2, 5] * x_horizon[1, 5]) + (A_mat[2, 6] * x_horizon[1, 6]) + (A_mat[2, 7] * x_horizon[1, 7]) + (A_mat[2, 8] * x_horizon[1, 8]) + (B_mat[2, 1] * u_seq[1, 1]) + (B_mat[2, 2] * u_seq[1, 2]) + (B_mat[2, 3] * u_seq[1, 3]) + (B_mat[2, 4] * u_seq[1, 4]) + (B_mat[2, 5] * u_seq[1, 5]) + (B_mat[2, 6] * u_seq[1, 6]);
    x_horizon[2, 3] := (A_mat[3, 1] * x_horizon[1, 1]) + (A_mat[3, 2] * x_horizon[1, 2]) + (A_mat[3, 3] * x_horizon[1, 3]) + (A_mat[3, 4] * x_horizon[1, 4]) + (A_mat[3, 5] * x_horizon[1, 5]) + (A_mat[3, 6] * x_horizon[1, 6]) + (A_mat[3, 7] * x_horizon[1, 7]) + (A_mat[3, 8] * x_horizon[1, 8]) + (B_mat[3, 1] * u_seq[1, 1]) + (B_mat[3, 2] * u_seq[1, 2]) + (B_mat[3, 3] * u_seq[1, 3]) + (B_mat[3, 4] * u_seq[1, 4]) + (B_mat[3, 5] * u_seq[1, 5]) + (B_mat[3, 6] * u_seq[1, 6]);
    x_horizon[2, 4] := (A_mat[4, 1] * x_horizon[1, 1]) + (A_mat[4, 2] * x_horizon[1, 2]) + (A_mat[4, 3] * x_horizon[1, 3]) + (A_mat[4, 4] * x_horizon[1, 4]) + (A_mat[4, 5] * x_horizon[1, 5]) + (A_mat[4, 6] * x_horizon[1, 6]) + (A_mat[4, 7] * x_horizon[1, 7]) + (A_mat[4, 8] * x_horizon[1, 8]) + (B_mat[4, 1] * u_seq[1, 1]) + (B_mat[4, 2] * u_seq[1, 2]) + (B_mat[4, 3] * u_seq[1, 3]) + (B_mat[4, 4] * u_seq[1, 4]) + (B_mat[4, 5] * u_seq[1, 5]) + (B_mat[4, 6] * u_seq[1, 6]);
    x_horizon[2, 5] := (A_mat[5, 1] * x_horizon[1, 1]) + (A_mat[5, 2] * x_horizon[1, 2]) + (A_mat[5, 3] * x_horizon[1, 3]) + (A_mat[5, 4] * x_horizon[1, 4]) + (A_mat[5, 5] * x_horizon[1, 5]) + (A_mat[5, 6] * x_horizon[1, 6]) + (A_mat[5, 7] * x_horizon[1, 7]) + (A_mat[5, 8] * x_horizon[1, 8]) + (B_mat[5, 1] * u_seq[1, 1]) + (B_mat[5, 2] * u_seq[1, 2]) + (B_mat[5, 3] * u_seq[1, 3]) + (B_mat[5, 4] * u_seq[1, 4]) + (B_mat[5, 5] * u_seq[1, 5]) + (B_mat[5, 6] * u_seq[1, 6]);
    x_horizon[2, 6] := (A_mat[6, 1] * x_horizon[1, 1]) + (A_mat[6, 2] * x_horizon[1, 2]) + (A_mat[6, 3] * x_horizon[1, 3]) + (A_mat[6, 4] * x_horizon[1, 4]) + (A_mat[6, 5] * x_horizon[1, 5]) + (A_mat[6, 6] * x_horizon[1, 6]) + (A_mat[6, 7] * x_horizon[1, 7]) + (A_mat[6, 8] * x_horizon[1, 8]) + (B_mat[6, 1] * u_seq[1, 1]) + (B_mat[6, 2] * u_seq[1, 2]) + (B_mat[6, 3] * u_seq[1, 3]) + (B_mat[6, 4] * u_seq[1, 4]) + (B_mat[6, 5] * u_seq[1, 5]) + (B_mat[6, 6] * u_seq[1, 6]);
    x_horizon[2, 7] := (A_mat[7, 1] * x_horizon[1, 1]) + (A_mat[7, 2] * x_horizon[1, 2]) + (A_mat[7, 3] * x_horizon[1, 3]) + (A_mat[7, 4] * x_horizon[1, 4]) + (A_mat[7, 5] * x_horizon[1, 5]) + (A_mat[7, 6] * x_horizon[1, 6]) + (A_mat[7, 7] * x_horizon[1, 7]) + (A_mat[7, 8] * x_horizon[1, 8]) + (B_mat[7, 1] * u_seq[1, 1]) + (B_mat[7, 2] * u_seq[1, 2]) + (B_mat[7, 3] * u_seq[1, 3]) + (B_mat[7, 4] * u_seq[1, 4]) + (B_mat[7, 5] * u_seq[1, 5]) + (B_mat[7, 6] * u_seq[1, 6]);
    x_horizon[2, 8] := (A_mat[8, 1] * x_horizon[1, 1]) + (A_mat[8, 2] * x_horizon[1, 2]) + (A_mat[8, 3] * x_horizon[1, 3]) + (A_mat[8, 4] * x_horizon[1, 4]) + (A_mat[8, 5] * x_horizon[1, 5]) + (A_mat[8, 6] * x_horizon[1, 6]) + (A_mat[8, 7] * x_horizon[1, 7]) + (A_mat[8, 8] * x_horizon[1, 8]) + (B_mat[8, 1] * u_seq[1, 1]) + (B_mat[8, 2] * u_seq[1, 2]) + (B_mat[8, 3] * u_seq[1, 3]) + (B_mat[8, 4] * u_seq[1, 4]) + (B_mat[8, 5] * u_seq[1, 5]) + (B_mat[8, 6] * u_seq[1, 6]);
    x_horizon[3, 1] := (A_mat[1, 1] * x_horizon[2, 1]) + (A_mat[1, 2] * x_horizon[2, 2]) + (A_mat[1, 3] * x_horizon[2, 3]) + (A_mat[1, 4] * x_horizon[2, 4]) + (A_mat[1, 5] * x_horizon[2, 5]) + (A_mat[1, 6] * x_horizon[2, 6]) + (A_mat[1, 7] * x_horizon[2, 7]) + (A_mat[1, 8] * x_horizon[2, 8]) + (B_mat[1, 1] * u_seq[2, 1]) + (B_mat[1, 2] * u_seq[2, 2]) + (B_mat[1, 3] * u_seq[2, 3]) + (B_mat[1, 4] * u_seq[2, 4]) + (B_mat[1, 5] * u_seq[2, 5]) + (B_mat[1, 6] * u_seq[2, 6]);
    x_horizon[3, 2] := (A_mat[2, 1] * x_horizon[2, 1]) + (A_mat[2, 2] * x_horizon[2, 2]) + (A_mat[2, 3] * x_horizon[2, 3]) + (A_mat[2, 4] * x_horizon[2, 4]) + (A_mat[2, 5] * x_horizon[2, 5]) + (A_mat[2, 6] * x_horizon[2, 6]) + (A_mat[2, 7] * x_horizon[2, 7]) + (A_mat[2, 8] * x_horizon[2, 8]) + (B_mat[2, 1] * u_seq[2, 1]) + (B_mat[2, 2] * u_seq[2, 2]) + (B_mat[2, 3] * u_seq[2, 3]) + (B_mat[2, 4] * u_seq[2, 4]) + (B_mat[2, 5] * u_seq[2, 5]) + (B_mat[2, 6] * u_seq[2, 6]);
    x_horizon[3, 3] := (A_mat[3, 1] * x_horizon[2, 1]) + (A_mat[3, 2] * x_horizon[2, 2]) + (A_mat[3, 3] * x_horizon[2, 3]) + (A_mat[3, 4] * x_horizon[2, 4]) + (A_mat[3, 5] * x_horizon[2, 5]) + (A_mat[3, 6] * x_horizon[2, 6]) + (A_mat[3, 7] * x_horizon[2, 7]) + (A_mat[3, 8] * x_horizon[2, 8]) + (B_mat[3, 1] * u_seq[2, 1]) + (B_mat[3, 2] * u_seq[2, 2]) + (B_mat[3, 3] * u_seq[2, 3]) + (B_mat[3, 4] * u_seq[2, 4]) + (B_mat[3, 5] * u_seq[2, 5]) + (B_mat[3, 6] * u_seq[2, 6]);
    x_horizon[3, 4] := (A_mat[4, 1] * x_horizon[2, 1]) + (A_mat[4, 2] * x_horizon[2, 2]) + (A_mat[4, 3] * x_horizon[2, 3]) + (A_mat[4, 4] * x_horizon[2, 4]) + (A_mat[4, 5] * x_horizon[2, 5]) + (A_mat[4, 6] * x_horizon[2, 6]) + (A_mat[4, 7] * x_horizon[2, 7]) + (A_mat[4, 8] * x_horizon[2, 8]) + (B_mat[4, 1] * u_seq[2, 1]) + (B_mat[4, 2] * u_seq[2, 2]) + (B_mat[4, 3] * u_seq[2, 3]) + (B_mat[4, 4] * u_seq[2, 4]) + (B_mat[4, 5] * u_seq[2, 5]) + (B_mat[4, 6] * u_seq[2, 6]);
    x_horizon[3, 5] := (A_mat[5, 1] * x_horizon[2, 1]) + (A_mat[5, 2] * x_horizon[2, 2]) + (A_mat[5, 3] * x_horizon[2, 3]) + (A_mat[5, 4] * x_horizon[2, 4]) + (A_mat[5, 5] * x_horizon[2, 5]) + (A_mat[5, 6] * x_horizon[2, 6]) + (A_mat[5, 7] * x_horizon[2, 7]) + (A_mat[5, 8] * x_horizon[2, 8]) + (B_mat[5, 1] * u_seq[2, 1]) + (B_mat[5, 2] * u_seq[2, 2]) + (B_mat[5, 3] * u_seq[2, 3]) + (B_mat[5, 4] * u_seq[2, 4]) + (B_mat[5, 5] * u_seq[2, 5]) + (B_mat[5, 6] * u_seq[2, 6]);
    x_horizon[3, 6] := (A_mat[6, 1] * x_horizon[2, 1]) + (A_mat[6, 2] * x_horizon[2, 2]) + (A_mat[6, 3] * x_horizon[2, 3]) + (A_mat[6, 4] * x_horizon[2, 4]) + (A_mat[6, 5] * x_horizon[2, 5]) + (A_mat[6, 6] * x_horizon[2, 6]) + (A_mat[6, 7] * x_horizon[2, 7]) + (A_mat[6, 8] * x_horizon[2, 8]) + (B_mat[6, 1] * u_seq[2, 1]) + (B_mat[6, 2] * u_seq[2, 2]) + (B_mat[6, 3] * u_seq[2, 3]) + (B_mat[6, 4] * u_seq[2, 4]) + (B_mat[6, 5] * u_seq[2, 5]) + (B_mat[6, 6] * u_seq[2, 6]);
    x_horizon[3, 7] := (A_mat[7, 1] * x_horizon[2, 1]) + (A_mat[7, 2] * x_horizon[2, 2]) + (A_mat[7, 3] * x_horizon[2, 3]) + (A_mat[7, 4] * x_horizon[2, 4]) + (A_mat[7, 5] * x_horizon[2, 5]) + (A_mat[7, 6] * x_horizon[2, 6]) + (A_mat[7, 7] * x_horizon[2, 7]) + (A_mat[7, 8] * x_horizon[2, 8]) + (B_mat[7, 1] * u_seq[2, 1]) + (B_mat[7, 2] * u_seq[2, 2]) + (B_mat[7, 3] * u_seq[2, 3]) + (B_mat[7, 4] * u_seq[2, 4]) + (B_mat[7, 5] * u_seq[2, 5]) + (B_mat[7, 6] * u_seq[2, 6]);
    x_horizon[3, 8] := (A_mat[8, 1] * x_horizon[2, 1]) + (A_mat[8, 2] * x_horizon[2, 2]) + (A_mat[8, 3] * x_horizon[2, 3]) + (A_mat[8, 4] * x_horizon[2, 4]) + (A_mat[8, 5] * x_horizon[2, 5]) + (A_mat[8, 6] * x_horizon[2, 6]) + (A_mat[8, 7] * x_horizon[2, 7]) + (A_mat[8, 8] * x_horizon[2, 8]) + (B_mat[8, 1] * u_seq[2, 1]) + (B_mat[8, 2] * u_seq[2, 2]) + (B_mat[8, 3] * u_seq[2, 3]) + (B_mat[8, 4] * u_seq[2, 4]) + (B_mat[8, 5] * u_seq[2, 5]) + (B_mat[8, 6] * u_seq[2, 6]);
    x_horizon[4, 1] := (A_mat[1, 1] * x_horizon[3, 1]) + (A_mat[1, 2] * x_horizon[3, 2]) + (A_mat[1, 3] * x_horizon[3, 3]) + (A_mat[1, 4] * x_horizon[3, 4]) + (A_mat[1, 5] * x_horizon[3, 5]) + (A_mat[1, 6] * x_horizon[3, 6]) + (A_mat[1, 7] * x_horizon[3, 7]) + (A_mat[1, 8] * x_horizon[3, 8]) + (B_mat[1, 1] * u_seq[3, 1]) + (B_mat[1, 2] * u_seq[3, 2]) + (B_mat[1, 3] * u_seq[3, 3]) + (B_mat[1, 4] * u_seq[3, 4]) + (B_mat[1, 5] * u_seq[3, 5]) + (B_mat[1, 6] * u_seq[3, 6]);
    x_horizon[4, 2] := (A_mat[2, 1] * x_horizon[3, 1]) + (A_mat[2, 2] * x_horizon[3, 2]) + (A_mat[2, 3] * x_horizon[3, 3]) + (A_mat[2, 4] * x_horizon[3, 4]) + (A_mat[2, 5] * x_horizon[3, 5]) + (A_mat[2, 6] * x_horizon[3, 6]) + (A_mat[2, 7] * x_horizon[3, 7]) + (A_mat[2, 8] * x_horizon[3, 8]) + (B_mat[2, 1] * u_seq[3, 1]) + (B_mat[2, 2] * u_seq[3, 2]) + (B_mat[2, 3] * u_seq[3, 3]) + (B_mat[2, 4] * u_seq[3, 4]) + (B_mat[2, 5] * u_seq[3, 5]) + (B_mat[2, 6] * u_seq[3, 6]);
    x_horizon[4, 3] := (A_mat[3, 1] * x_horizon[3, 1]) + (A_mat[3, 2] * x_horizon[3, 2]) + (A_mat[3, 3] * x_horizon[3, 3]) + (A_mat[3, 4] * x_horizon[3, 4]) + (A_mat[3, 5] * x_horizon[3, 5]) + (A_mat[3, 6] * x_horizon[3, 6]) + (A_mat[3, 7] * x_horizon[3, 7]) + (A_mat[3, 8] * x_horizon[3, 8]) + (B_mat[3, 1] * u_seq[3, 1]) + (B_mat[3, 2] * u_seq[3, 2]) + (B_mat[3, 3] * u_seq[3, 3]) + (B_mat[3, 4] * u_seq[3, 4]) + (B_mat[3, 5] * u_seq[3, 5]) + (B_mat[3, 6] * u_seq[3, 6]);
    x_horizon[4, 4] := (A_mat[4, 1] * x_horizon[3, 1]) + (A_mat[4, 2] * x_horizon[3, 2]) + (A_mat[4, 3] * x_horizon[3, 3]) + (A_mat[4, 4] * x_horizon[3, 4]) + (A_mat[4, 5] * x_horizon[3, 5]) + (A_mat[4, 6] * x_horizon[3, 6]) + (A_mat[4, 7] * x_horizon[3, 7]) + (A_mat[4, 8] * x_horizon[3, 8]) + (B_mat[4, 1] * u_seq[3, 1]) + (B_mat[4, 2] * u_seq[3, 2]) + (B_mat[4, 3] * u_seq[3, 3]) + (B_mat[4, 4] * u_seq[3, 4]) + (B_mat[4, 5] * u_seq[3, 5]) + (B_mat[4, 6] * u_seq[3, 6]);
    x_horizon[4, 5] := (A_mat[5, 1] * x_horizon[3, 1]) + (A_mat[5, 2] * x_horizon[3, 2]) + (A_mat[5, 3] * x_horizon[3, 3]) + (A_mat[5, 4] * x_horizon[3, 4]) + (A_mat[5, 5] * x_horizon[3, 5]) + (A_mat[5, 6] * x_horizon[3, 6]) + (A_mat[5, 7] * x_horizon[3, 7]) + (A_mat[5, 8] * x_horizon[3, 8]) + (B_mat[5, 1] * u_seq[3, 1]) + (B_mat[5, 2] * u_seq[3, 2]) + (B_mat[5, 3] * u_seq[3, 3]) + (B_mat[5, 4] * u_seq[3, 4]) + (B_mat[5, 5] * u_seq[3, 5]) + (B_mat[5, 6] * u_seq[3, 6]);
    x_horizon[4, 6] := (A_mat[6, 1] * x_horizon[3, 1]) + (A_mat[6, 2] * x_horizon[3, 2]) + (A_mat[6, 3] * x_horizon[3, 3]) + (A_mat[6, 4] * x_horizon[3, 4]) + (A_mat[6, 5] * x_horizon[3, 5]) + (A_mat[6, 6] * x_horizon[3, 6]) + (A_mat[6, 7] * x_horizon[3, 7]) + (A_mat[6, 8] * x_horizon[3, 8]) + (B_mat[6, 1] * u_seq[3, 1]) + (B_mat[6, 2] * u_seq[3, 2]) + (B_mat[6, 3] * u_seq[3, 3]) + (B_mat[6, 4] * u_seq[3, 4]) + (B_mat[6, 5] * u_seq[3, 5]) + (B_mat[6, 6] * u_seq[3, 6]);
    x_horizon[4, 7] := (A_mat[7, 1] * x_horizon[3, 1]) + (A_mat[7, 2] * x_horizon[3, 2]) + (A_mat[7, 3] * x_horizon[3, 3]) + (A_mat[7, 4] * x_horizon[3, 4]) + (A_mat[7, 5] * x_horizon[3, 5]) + (A_mat[7, 6] * x_horizon[3, 6]) + (A_mat[7, 7] * x_horizon[3, 7]) + (A_mat[7, 8] * x_horizon[3, 8]) + (B_mat[7, 1] * u_seq[3, 1]) + (B_mat[7, 2] * u_seq[3, 2]) + (B_mat[7, 3] * u_seq[3, 3]) + (B_mat[7, 4] * u_seq[3, 4]) + (B_mat[7, 5] * u_seq[3, 5]) + (B_mat[7, 6] * u_seq[3, 6]);
    x_horizon[4, 8] := (A_mat[8, 1] * x_horizon[3, 1]) + (A_mat[8, 2] * x_horizon[3, 2]) + (A_mat[8, 3] * x_horizon[3, 3]) + (A_mat[8, 4] * x_horizon[3, 4]) + (A_mat[8, 5] * x_horizon[3, 5]) + (A_mat[8, 6] * x_horizon[3, 6]) + (A_mat[8, 7] * x_horizon[3, 7]) + (A_mat[8, 8] * x_horizon[3, 8]) + (B_mat[8, 1] * u_seq[3, 1]) + (B_mat[8, 2] * u_seq[3, 2]) + (B_mat[8, 3] * u_seq[3, 3]) + (B_mat[8, 4] * u_seq[3, 4]) + (B_mat[8, 5] * u_seq[3, 5]) + (B_mat[8, 6] * u_seq[3, 6]);
    x_horizon[5, 1] := (A_mat[1, 1] * x_horizon[4, 1]) + (A_mat[1, 2] * x_horizon[4, 2]) + (A_mat[1, 3] * x_horizon[4, 3]) + (A_mat[1, 4] * x_horizon[4, 4]) + (A_mat[1, 5] * x_horizon[4, 5]) + (A_mat[1, 6] * x_horizon[4, 6]) + (A_mat[1, 7] * x_horizon[4, 7]) + (A_mat[1, 8] * x_horizon[4, 8]) + (B_mat[1, 1] * u_seq[4, 1]) + (B_mat[1, 2] * u_seq[4, 2]) + (B_mat[1, 3] * u_seq[4, 3]) + (B_mat[1, 4] * u_seq[4, 4]) + (B_mat[1, 5] * u_seq[4, 5]) + (B_mat[1, 6] * u_seq[4, 6]);
    x_horizon[5, 2] := (A_mat[2, 1] * x_horizon[4, 1]) + (A_mat[2, 2] * x_horizon[4, 2]) + (A_mat[2, 3] * x_horizon[4, 3]) + (A_mat[2, 4] * x_horizon[4, 4]) + (A_mat[2, 5] * x_horizon[4, 5]) + (A_mat[2, 6] * x_horizon[4, 6]) + (A_mat[2, 7] * x_horizon[4, 7]) + (A_mat[2, 8] * x_horizon[4, 8]) + (B_mat[2, 1] * u_seq[4, 1]) + (B_mat[2, 2] * u_seq[4, 2]) + (B_mat[2, 3] * u_seq[4, 3]) + (B_mat[2, 4] * u_seq[4, 4]) + (B_mat[2, 5] * u_seq[4, 5]) + (B_mat[2, 6] * u_seq[4, 6]);
    x_horizon[5, 3] := (A_mat[3, 1] * x_horizon[4, 1]) + (A_mat[3, 2] * x_horizon[4, 2]) + (A_mat[3, 3] * x_horizon[4, 3]) + (A_mat[3, 4] * x_horizon[4, 4]) + (A_mat[3, 5] * x_horizon[4, 5]) + (A_mat[3, 6] * x_horizon[4, 6]) + (A_mat[3, 7] * x_horizon[4, 7]) + (A_mat[3, 8] * x_horizon[4, 8]) + (B_mat[3, 1] * u_seq[4, 1]) + (B_mat[3, 2] * u_seq[4, 2]) + (B_mat[3, 3] * u_seq[4, 3]) + (B_mat[3, 4] * u_seq[4, 4]) + (B_mat[3, 5] * u_seq[4, 5]) + (B_mat[3, 6] * u_seq[4, 6]);
    x_horizon[5, 4] := (A_mat[4, 1] * x_horizon[4, 1]) + (A_mat[4, 2] * x_horizon[4, 2]) + (A_mat[4, 3] * x_horizon[4, 3]) + (A_mat[4, 4] * x_horizon[4, 4]) + (A_mat[4, 5] * x_horizon[4, 5]) + (A_mat[4, 6] * x_horizon[4, 6]) + (A_mat[4, 7] * x_horizon[4, 7]) + (A_mat[4, 8] * x_horizon[4, 8]) + (B_mat[4, 1] * u_seq[4, 1]) + (B_mat[4, 2] * u_seq[4, 2]) + (B_mat[4, 3] * u_seq[4, 3]) + (B_mat[4, 4] * u_seq[4, 4]) + (B_mat[4, 5] * u_seq[4, 5]) + (B_mat[4, 6] * u_seq[4, 6]);
    x_horizon[5, 5] := (A_mat[5, 1] * x_horizon[4, 1]) + (A_mat[5, 2] * x_horizon[4, 2]) + (A_mat[5, 3] * x_horizon[4, 3]) + (A_mat[5, 4] * x_horizon[4, 4]) + (A_mat[5, 5] * x_horizon[4, 5]) + (A_mat[5, 6] * x_horizon[4, 6]) + (A_mat[5, 7] * x_horizon[4, 7]) + (A_mat[5, 8] * x_horizon[4, 8]) + (B_mat[5, 1] * u_seq[4, 1]) + (B_mat[5, 2] * u_seq[4, 2]) + (B_mat[5, 3] * u_seq[4, 3]) + (B_mat[5, 4] * u_seq[4, 4]) + (B_mat[5, 5] * u_seq[4, 5]) + (B_mat[5, 6] * u_seq[4, 6]);
    x_horizon[5, 6] := (A_mat[6, 1] * x_horizon[4, 1]) + (A_mat[6, 2] * x_horizon[4, 2]) + (A_mat[6, 3] * x_horizon[4, 3]) + (A_mat[6, 4] * x_horizon[4, 4]) + (A_mat[6, 5] * x_horizon[4, 5]) + (A_mat[6, 6] * x_horizon[4, 6]) + (A_mat[6, 7] * x_horizon[4, 7]) + (A_mat[6, 8] * x_horizon[4, 8]) + (B_mat[6, 1] * u_seq[4, 1]) + (B_mat[6, 2] * u_seq[4, 2]) + (B_mat[6, 3] * u_seq[4, 3]) + (B_mat[6, 4] * u_seq[4, 4]) + (B_mat[6, 5] * u_seq[4, 5]) + (B_mat[6, 6] * u_seq[4, 6]);
    x_horizon[5, 7] := (A_mat[7, 1] * x_horizon[4, 1]) + (A_mat[7, 2] * x_horizon[4, 2]) + (A_mat[7, 3] * x_horizon[4, 3]) + (A_mat[7, 4] * x_horizon[4, 4]) + (A_mat[7, 5] * x_horizon[4, 5]) + (A_mat[7, 6] * x_horizon[4, 6]) + (A_mat[7, 7] * x_horizon[4, 7]) + (A_mat[7, 8] * x_horizon[4, 8]) + (B_mat[7, 1] * u_seq[4, 1]) + (B_mat[7, 2] * u_seq[4, 2]) + (B_mat[7, 3] * u_seq[4, 3]) + (B_mat[7, 4] * u_seq[4, 4]) + (B_mat[7, 5] * u_seq[4, 5]) + (B_mat[7, 6] * u_seq[4, 6]);
    x_horizon[5, 8] := (A_mat[8, 1] * x_horizon[4, 1]) + (A_mat[8, 2] * x_horizon[4, 2]) + (A_mat[8, 3] * x_horizon[4, 3]) + (A_mat[8, 4] * x_horizon[4, 4]) + (A_mat[8, 5] * x_horizon[4, 5]) + (A_mat[8, 6] * x_horizon[4, 6]) + (A_mat[8, 7] * x_horizon[4, 7]) + (A_mat[8, 8] * x_horizon[4, 8]) + (B_mat[8, 1] * u_seq[4, 1]) + (B_mat[8, 2] * u_seq[4, 2]) + (B_mat[8, 3] * u_seq[4, 3]) + (B_mat[8, 4] * u_seq[4, 4]) + (B_mat[8, 5] * u_seq[4, 5]) + (B_mat[8, 6] * u_seq[4, 6]);
    x_horizon[6, 1] := (A_mat[1, 1] * x_horizon[5, 1]) + (A_mat[1, 2] * x_horizon[5, 2]) + (A_mat[1, 3] * x_horizon[5, 3]) + (A_mat[1, 4] * x_horizon[5, 4]) + (A_mat[1, 5] * x_horizon[5, 5]) + (A_mat[1, 6] * x_horizon[5, 6]) + (A_mat[1, 7] * x_horizon[5, 7]) + (A_mat[1, 8] * x_horizon[5, 8]) + (B_mat[1, 1] * u_seq[5, 1]) + (B_mat[1, 2] * u_seq[5, 2]) + (B_mat[1, 3] * u_seq[5, 3]) + (B_mat[1, 4] * u_seq[5, 4]) + (B_mat[1, 5] * u_seq[5, 5]) + (B_mat[1, 6] * u_seq[5, 6]);
    x_horizon[6, 2] := (A_mat[2, 1] * x_horizon[5, 1]) + (A_mat[2, 2] * x_horizon[5, 2]) + (A_mat[2, 3] * x_horizon[5, 3]) + (A_mat[2, 4] * x_horizon[5, 4]) + (A_mat[2, 5] * x_horizon[5, 5]) + (A_mat[2, 6] * x_horizon[5, 6]) + (A_mat[2, 7] * x_horizon[5, 7]) + (A_mat[2, 8] * x_horizon[5, 8]) + (B_mat[2, 1] * u_seq[5, 1]) + (B_mat[2, 2] * u_seq[5, 2]) + (B_mat[2, 3] * u_seq[5, 3]) + (B_mat[2, 4] * u_seq[5, 4]) + (B_mat[2, 5] * u_seq[5, 5]) + (B_mat[2, 6] * u_seq[5, 6]);
    x_horizon[6, 3] := (A_mat[3, 1] * x_horizon[5, 1]) + (A_mat[3, 2] * x_horizon[5, 2]) + (A_mat[3, 3] * x_horizon[5, 3]) + (A_mat[3, 4] * x_horizon[5, 4]) + (A_mat[3, 5] * x_horizon[5, 5]) + (A_mat[3, 6] * x_horizon[5, 6]) + (A_mat[3, 7] * x_horizon[5, 7]) + (A_mat[3, 8] * x_horizon[5, 8]) + (B_mat[3, 1] * u_seq[5, 1]) + (B_mat[3, 2] * u_seq[5, 2]) + (B_mat[3, 3] * u_seq[5, 3]) + (B_mat[3, 4] * u_seq[5, 4]) + (B_mat[3, 5] * u_seq[5, 5]) + (B_mat[3, 6] * u_seq[5, 6]);
    x_horizon[6, 4] := (A_mat[4, 1] * x_horizon[5, 1]) + (A_mat[4, 2] * x_horizon[5, 2]) + (A_mat[4, 3] * x_horizon[5, 3]) + (A_mat[4, 4] * x_horizon[5, 4]) + (A_mat[4, 5] * x_horizon[5, 5]) + (A_mat[4, 6] * x_horizon[5, 6]) + (A_mat[4, 7] * x_horizon[5, 7]) + (A_mat[4, 8] * x_horizon[5, 8]) + (B_mat[4, 1] * u_seq[5, 1]) + (B_mat[4, 2] * u_seq[5, 2]) + (B_mat[4, 3] * u_seq[5, 3]) + (B_mat[4, 4] * u_seq[5, 4]) + (B_mat[4, 5] * u_seq[5, 5]) + (B_mat[4, 6] * u_seq[5, 6]);
    x_horizon[6, 5] := (A_mat[5, 1] * x_horizon[5, 1]) + (A_mat[5, 2] * x_horizon[5, 2]) + (A_mat[5, 3] * x_horizon[5, 3]) + (A_mat[5, 4] * x_horizon[5, 4]) + (A_mat[5, 5] * x_horizon[5, 5]) + (A_mat[5, 6] * x_horizon[5, 6]) + (A_mat[5, 7] * x_horizon[5, 7]) + (A_mat[5, 8] * x_horizon[5, 8]) + (B_mat[5, 1] * u_seq[5, 1]) + (B_mat[5, 2] * u_seq[5, 2]) + (B_mat[5, 3] * u_seq[5, 3]) + (B_mat[5, 4] * u_seq[5, 4]) + (B_mat[5, 5] * u_seq[5, 5]) + (B_mat[5, 6] * u_seq[5, 6]);
    x_horizon[6, 6] := (A_mat[6, 1] * x_horizon[5, 1]) + (A_mat[6, 2] * x_horizon[5, 2]) + (A_mat[6, 3] * x_horizon[5, 3]) + (A_mat[6, 4] * x_horizon[5, 4]) + (A_mat[6, 5] * x_horizon[5, 5]) + (A_mat[6, 6] * x_horizon[5, 6]) + (A_mat[6, 7] * x_horizon[5, 7]) + (A_mat[6, 8] * x_horizon[5, 8]) + (B_mat[6, 1] * u_seq[5, 1]) + (B_mat[6, 2] * u_seq[5, 2]) + (B_mat[6, 3] * u_seq[5, 3]) + (B_mat[6, 4] * u_seq[5, 4]) + (B_mat[6, 5] * u_seq[5, 5]) + (B_mat[6, 6] * u_seq[5, 6]);
    x_horizon[6, 7] := (A_mat[7, 1] * x_horizon[5, 1]) + (A_mat[7, 2] * x_horizon[5, 2]) + (A_mat[7, 3] * x_horizon[5, 3]) + (A_mat[7, 4] * x_horizon[5, 4]) + (A_mat[7, 5] * x_horizon[5, 5]) + (A_mat[7, 6] * x_horizon[5, 6]) + (A_mat[7, 7] * x_horizon[5, 7]) + (A_mat[7, 8] * x_horizon[5, 8]) + (B_mat[7, 1] * u_seq[5, 1]) + (B_mat[7, 2] * u_seq[5, 2]) + (B_mat[7, 3] * u_seq[5, 3]) + (B_mat[7, 4] * u_seq[5, 4]) + (B_mat[7, 5] * u_seq[5, 5]) + (B_mat[7, 6] * u_seq[5, 6]);
    x_horizon[6, 8] := (A_mat[8, 1] * x_horizon[5, 1]) + (A_mat[8, 2] * x_horizon[5, 2]) + (A_mat[8, 3] * x_horizon[5, 3]) + (A_mat[8, 4] * x_horizon[5, 4]) + (A_mat[8, 5] * x_horizon[5, 5]) + (A_mat[8, 6] * x_horizon[5, 6]) + (A_mat[8, 7] * x_horizon[5, 7]) + (A_mat[8, 8] * x_horizon[5, 8]) + (B_mat[8, 1] * u_seq[5, 1]) + (B_mat[8, 2] * u_seq[5, 2]) + (B_mat[8, 3] * u_seq[5, 3]) + (B_mat[8, 4] * u_seq[5, 4]) + (B_mat[8, 5] * u_seq[5, 5]) + (B_mat[8, 6] * u_seq[5, 6]);
    x_horizon[7, 1] := (A_mat[1, 1] * x_horizon[6, 1]) + (A_mat[1, 2] * x_horizon[6, 2]) + (A_mat[1, 3] * x_horizon[6, 3]) + (A_mat[1, 4] * x_horizon[6, 4]) + (A_mat[1, 5] * x_horizon[6, 5]) + (A_mat[1, 6] * x_horizon[6, 6]) + (A_mat[1, 7] * x_horizon[6, 7]) + (A_mat[1, 8] * x_horizon[6, 8]) + (B_mat[1, 1] * u_seq[6, 1]) + (B_mat[1, 2] * u_seq[6, 2]) + (B_mat[1, 3] * u_seq[6, 3]) + (B_mat[1, 4] * u_seq[6, 4]) + (B_mat[1, 5] * u_seq[6, 5]) + (B_mat[1, 6] * u_seq[6, 6]);
    x_horizon[7, 2] := (A_mat[2, 1] * x_horizon[6, 1]) + (A_mat[2, 2] * x_horizon[6, 2]) + (A_mat[2, 3] * x_horizon[6, 3]) + (A_mat[2, 4] * x_horizon[6, 4]) + (A_mat[2, 5] * x_horizon[6, 5]) + (A_mat[2, 6] * x_horizon[6, 6]) + (A_mat[2, 7] * x_horizon[6, 7]) + (A_mat[2, 8] * x_horizon[6, 8]) + (B_mat[2, 1] * u_seq[6, 1]) + (B_mat[2, 2] * u_seq[6, 2]) + (B_mat[2, 3] * u_seq[6, 3]) + (B_mat[2, 4] * u_seq[6, 4]) + (B_mat[2, 5] * u_seq[6, 5]) + (B_mat[2, 6] * u_seq[6, 6]);
    x_horizon[7, 3] := (A_mat[3, 1] * x_horizon[6, 1]) + (A_mat[3, 2] * x_horizon[6, 2]) + (A_mat[3, 3] * x_horizon[6, 3]) + (A_mat[3, 4] * x_horizon[6, 4]) + (A_mat[3, 5] * x_horizon[6, 5]) + (A_mat[3, 6] * x_horizon[6, 6]) + (A_mat[3, 7] * x_horizon[6, 7]) + (A_mat[3, 8] * x_horizon[6, 8]) + (B_mat[3, 1] * u_seq[6, 1]) + (B_mat[3, 2] * u_seq[6, 2]) + (B_mat[3, 3] * u_seq[6, 3]) + (B_mat[3, 4] * u_seq[6, 4]) + (B_mat[3, 5] * u_seq[6, 5]) + (B_mat[3, 6] * u_seq[6, 6]);
    x_horizon[7, 4] := (A_mat[4, 1] * x_horizon[6, 1]) + (A_mat[4, 2] * x_horizon[6, 2]) + (A_mat[4, 3] * x_horizon[6, 3]) + (A_mat[4, 4] * x_horizon[6, 4]) + (A_mat[4, 5] * x_horizon[6, 5]) + (A_mat[4, 6] * x_horizon[6, 6]) + (A_mat[4, 7] * x_horizon[6, 7]) + (A_mat[4, 8] * x_horizon[6, 8]) + (B_mat[4, 1] * u_seq[6, 1]) + (B_mat[4, 2] * u_seq[6, 2]) + (B_mat[4, 3] * u_seq[6, 3]) + (B_mat[4, 4] * u_seq[6, 4]) + (B_mat[4, 5] * u_seq[6, 5]) + (B_mat[4, 6] * u_seq[6, 6]);
    x_horizon[7, 5] := (A_mat[5, 1] * x_horizon[6, 1]) + (A_mat[5, 2] * x_horizon[6, 2]) + (A_mat[5, 3] * x_horizon[6, 3]) + (A_mat[5, 4] * x_horizon[6, 4]) + (A_mat[5, 5] * x_horizon[6, 5]) + (A_mat[5, 6] * x_horizon[6, 6]) + (A_mat[5, 7] * x_horizon[6, 7]) + (A_mat[5, 8] * x_horizon[6, 8]) + (B_mat[5, 1] * u_seq[6, 1]) + (B_mat[5, 2] * u_seq[6, 2]) + (B_mat[5, 3] * u_seq[6, 3]) + (B_mat[5, 4] * u_seq[6, 4]) + (B_mat[5, 5] * u_seq[6, 5]) + (B_mat[5, 6] * u_seq[6, 6]);
    x_horizon[7, 6] := (A_mat[6, 1] * x_horizon[6, 1]) + (A_mat[6, 2] * x_horizon[6, 2]) + (A_mat[6, 3] * x_horizon[6, 3]) + (A_mat[6, 4] * x_horizon[6, 4]) + (A_mat[6, 5] * x_horizon[6, 5]) + (A_mat[6, 6] * x_horizon[6, 6]) + (A_mat[6, 7] * x_horizon[6, 7]) + (A_mat[6, 8] * x_horizon[6, 8]) + (B_mat[6, 1] * u_seq[6, 1]) + (B_mat[6, 2] * u_seq[6, 2]) + (B_mat[6, 3] * u_seq[6, 3]) + (B_mat[6, 4] * u_seq[6, 4]) + (B_mat[6, 5] * u_seq[6, 5]) + (B_mat[6, 6] * u_seq[6, 6]);
    x_horizon[7, 7] := (A_mat[7, 1] * x_horizon[6, 1]) + (A_mat[7, 2] * x_horizon[6, 2]) + (A_mat[7, 3] * x_horizon[6, 3]) + (A_mat[7, 4] * x_horizon[6, 4]) + (A_mat[7, 5] * x_horizon[6, 5]) + (A_mat[7, 6] * x_horizon[6, 6]) + (A_mat[7, 7] * x_horizon[6, 7]) + (A_mat[7, 8] * x_horizon[6, 8]) + (B_mat[7, 1] * u_seq[6, 1]) + (B_mat[7, 2] * u_seq[6, 2]) + (B_mat[7, 3] * u_seq[6, 3]) + (B_mat[7, 4] * u_seq[6, 4]) + (B_mat[7, 5] * u_seq[6, 5]) + (B_mat[7, 6] * u_seq[6, 6]);
    x_horizon[7, 8] := (A_mat[8, 1] * x_horizon[6, 1]) + (A_mat[8, 2] * x_horizon[6, 2]) + (A_mat[8, 3] * x_horizon[6, 3]) + (A_mat[8, 4] * x_horizon[6, 4]) + (A_mat[8, 5] * x_horizon[6, 5]) + (A_mat[8, 6] * x_horizon[6, 6]) + (A_mat[8, 7] * x_horizon[6, 7]) + (A_mat[8, 8] * x_horizon[6, 8]) + (B_mat[8, 1] * u_seq[6, 1]) + (B_mat[8, 2] * u_seq[6, 2]) + (B_mat[8, 3] * u_seq[6, 3]) + (B_mat[8, 4] * u_seq[6, 4]) + (B_mat[8, 5] * u_seq[6, 5]) + (B_mat[8, 6] * u_seq[6, 6]);
    x_horizon[8, 1] := (A_mat[1, 1] * x_horizon[7, 1]) + (A_mat[1, 2] * x_horizon[7, 2]) + (A_mat[1, 3] * x_horizon[7, 3]) + (A_mat[1, 4] * x_horizon[7, 4]) + (A_mat[1, 5] * x_horizon[7, 5]) + (A_mat[1, 6] * x_horizon[7, 6]) + (A_mat[1, 7] * x_horizon[7, 7]) + (A_mat[1, 8] * x_horizon[7, 8]) + (B_mat[1, 1] * u_seq[7, 1]) + (B_mat[1, 2] * u_seq[7, 2]) + (B_mat[1, 3] * u_seq[7, 3]) + (B_mat[1, 4] * u_seq[7, 4]) + (B_mat[1, 5] * u_seq[7, 5]) + (B_mat[1, 6] * u_seq[7, 6]);
    x_horizon[8, 2] := (A_mat[2, 1] * x_horizon[7, 1]) + (A_mat[2, 2] * x_horizon[7, 2]) + (A_mat[2, 3] * x_horizon[7, 3]) + (A_mat[2, 4] * x_horizon[7, 4]) + (A_mat[2, 5] * x_horizon[7, 5]) + (A_mat[2, 6] * x_horizon[7, 6]) + (A_mat[2, 7] * x_horizon[7, 7]) + (A_mat[2, 8] * x_horizon[7, 8]) + (B_mat[2, 1] * u_seq[7, 1]) + (B_mat[2, 2] * u_seq[7, 2]) + (B_mat[2, 3] * u_seq[7, 3]) + (B_mat[2, 4] * u_seq[7, 4]) + (B_mat[2, 5] * u_seq[7, 5]) + (B_mat[2, 6] * u_seq[7, 6]);
    x_horizon[8, 3] := (A_mat[3, 1] * x_horizon[7, 1]) + (A_mat[3, 2] * x_horizon[7, 2]) + (A_mat[3, 3] * x_horizon[7, 3]) + (A_mat[3, 4] * x_horizon[7, 4]) + (A_mat[3, 5] * x_horizon[7, 5]) + (A_mat[3, 6] * x_horizon[7, 6]) + (A_mat[3, 7] * x_horizon[7, 7]) + (A_mat[3, 8] * x_horizon[7, 8]) + (B_mat[3, 1] * u_seq[7, 1]) + (B_mat[3, 2] * u_seq[7, 2]) + (B_mat[3, 3] * u_seq[7, 3]) + (B_mat[3, 4] * u_seq[7, 4]) + (B_mat[3, 5] * u_seq[7, 5]) + (B_mat[3, 6] * u_seq[7, 6]);
    x_horizon[8, 4] := (A_mat[4, 1] * x_horizon[7, 1]) + (A_mat[4, 2] * x_horizon[7, 2]) + (A_mat[4, 3] * x_horizon[7, 3]) + (A_mat[4, 4] * x_horizon[7, 4]) + (A_mat[4, 5] * x_horizon[7, 5]) + (A_mat[4, 6] * x_horizon[7, 6]) + (A_mat[4, 7] * x_horizon[7, 7]) + (A_mat[4, 8] * x_horizon[7, 8]) + (B_mat[4, 1] * u_seq[7, 1]) + (B_mat[4, 2] * u_seq[7, 2]) + (B_mat[4, 3] * u_seq[7, 3]) + (B_mat[4, 4] * u_seq[7, 4]) + (B_mat[4, 5] * u_seq[7, 5]) + (B_mat[4, 6] * u_seq[7, 6]);
    x_horizon[8, 5] := (A_mat[5, 1] * x_horizon[7, 1]) + (A_mat[5, 2] * x_horizon[7, 2]) + (A_mat[5, 3] * x_horizon[7, 3]) + (A_mat[5, 4] * x_horizon[7, 4]) + (A_mat[5, 5] * x_horizon[7, 5]) + (A_mat[5, 6] * x_horizon[7, 6]) + (A_mat[5, 7] * x_horizon[7, 7]) + (A_mat[5, 8] * x_horizon[7, 8]) + (B_mat[5, 1] * u_seq[7, 1]) + (B_mat[5, 2] * u_seq[7, 2]) + (B_mat[5, 3] * u_seq[7, 3]) + (B_mat[5, 4] * u_seq[7, 4]) + (B_mat[5, 5] * u_seq[7, 5]) + (B_mat[5, 6] * u_seq[7, 6]);
    x_horizon[8, 6] := (A_mat[6, 1] * x_horizon[7, 1]) + (A_mat[6, 2] * x_horizon[7, 2]) + (A_mat[6, 3] * x_horizon[7, 3]) + (A_mat[6, 4] * x_horizon[7, 4]) + (A_mat[6, 5] * x_horizon[7, 5]) + (A_mat[6, 6] * x_horizon[7, 6]) + (A_mat[6, 7] * x_horizon[7, 7]) + (A_mat[6, 8] * x_horizon[7, 8]) + (B_mat[6, 1] * u_seq[7, 1]) + (B_mat[6, 2] * u_seq[7, 2]) + (B_mat[6, 3] * u_seq[7, 3]) + (B_mat[6, 4] * u_seq[7, 4]) + (B_mat[6, 5] * u_seq[7, 5]) + (B_mat[6, 6] * u_seq[7, 6]);
    x_horizon[8, 7] := (A_mat[7, 1] * x_horizon[7, 1]) + (A_mat[7, 2] * x_horizon[7, 2]) + (A_mat[7, 3] * x_horizon[7, 3]) + (A_mat[7, 4] * x_horizon[7, 4]) + (A_mat[7, 5] * x_horizon[7, 5]) + (A_mat[7, 6] * x_horizon[7, 6]) + (A_mat[7, 7] * x_horizon[7, 7]) + (A_mat[7, 8] * x_horizon[7, 8]) + (B_mat[7, 1] * u_seq[7, 1]) + (B_mat[7, 2] * u_seq[7, 2]) + (B_mat[7, 3] * u_seq[7, 3]) + (B_mat[7, 4] * u_seq[7, 4]) + (B_mat[7, 5] * u_seq[7, 5]) + (B_mat[7, 6] * u_seq[7, 6]);
    x_horizon[8, 8] := (A_mat[8, 1] * x_horizon[7, 1]) + (A_mat[8, 2] * x_horizon[7, 2]) + (A_mat[8, 3] * x_horizon[7, 3]) + (A_mat[8, 4] * x_horizon[7, 4]) + (A_mat[8, 5] * x_horizon[7, 5]) + (A_mat[8, 6] * x_horizon[7, 6]) + (A_mat[8, 7] * x_horizon[7, 7]) + (A_mat[8, 8] * x_horizon[7, 8]) + (B_mat[8, 1] * u_seq[7, 1]) + (B_mat[8, 2] * u_seq[7, 2]) + (B_mat[8, 3] * u_seq[7, 3]) + (B_mat[8, 4] * u_seq[7, 4]) + (B_mat[8, 5] * u_seq[7, 5]) + (B_mat[8, 6] * u_seq[7, 6]);

    (* === Terminal Adjoint Co-State lambda_adj[8, 1..8] = P_term * (x[8] - xref[8]) === *)
    lambda_adj[8, 1] := (P_term[1, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[1, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[1, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[1, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[1, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[1, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[1, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[1, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 2] := (P_term[2, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[2, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[2, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[2, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[2, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[2, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[2, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[2, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 3] := (P_term[3, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[3, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[3, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[3, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[3, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[3, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[3, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[3, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 4] := (P_term[4, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[4, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[4, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[4, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[4, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[4, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[4, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[4, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 5] := (P_term[5, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[5, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[5, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[5, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[5, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[5, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[5, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[5, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 6] := (P_term[6, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[6, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[6, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[6, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[6, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[6, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[6, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[6, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 7] := (P_term[7, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[7, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[7, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[7, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[7, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[7, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[7, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[7, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 8] := (P_term[8, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[8, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[8, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[8, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[8, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[8, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[8, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[8, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));

    (* === Backward Co-State Propagation (k=7..0), Gradient & Projected Gradient Update === *)
    lambda_adj[7, 1] := (Q_mpc[1, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[1, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[1, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[1, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[1, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[1, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[1, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[1, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 1] * lambda_adj[8, 1]) + (A_mat[2, 1] * lambda_adj[8, 2]) + (A_mat[3, 1] * lambda_adj[8, 3]) + (A_mat[4, 1] * lambda_adj[8, 4]) + (A_mat[5, 1] * lambda_adj[8, 5]) + (A_mat[6, 1] * lambda_adj[8, 6]) + (A_mat[7, 1] * lambda_adj[8, 7]) + (A_mat[8, 1] * lambda_adj[8, 8]);
    lambda_adj[7, 2] := (Q_mpc[2, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[2, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[2, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[2, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[2, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[2, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[2, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[2, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 2] * lambda_adj[8, 1]) + (A_mat[2, 2] * lambda_adj[8, 2]) + (A_mat[3, 2] * lambda_adj[8, 3]) + (A_mat[4, 2] * lambda_adj[8, 4]) + (A_mat[5, 2] * lambda_adj[8, 5]) + (A_mat[6, 2] * lambda_adj[8, 6]) + (A_mat[7, 2] * lambda_adj[8, 7]) + (A_mat[8, 2] * lambda_adj[8, 8]);
    lambda_adj[7, 3] := (Q_mpc[3, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[3, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[3, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[3, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[3, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[3, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[3, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[3, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 3] * lambda_adj[8, 1]) + (A_mat[2, 3] * lambda_adj[8, 2]) + (A_mat[3, 3] * lambda_adj[8, 3]) + (A_mat[4, 3] * lambda_adj[8, 4]) + (A_mat[5, 3] * lambda_adj[8, 5]) + (A_mat[6, 3] * lambda_adj[8, 6]) + (A_mat[7, 3] * lambda_adj[8, 7]) + (A_mat[8, 3] * lambda_adj[8, 8]);
    lambda_adj[7, 4] := (Q_mpc[4, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[4, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[4, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[4, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[4, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[4, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[4, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[4, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 4] * lambda_adj[8, 1]) + (A_mat[2, 4] * lambda_adj[8, 2]) + (A_mat[3, 4] * lambda_adj[8, 3]) + (A_mat[4, 4] * lambda_adj[8, 4]) + (A_mat[5, 4] * lambda_adj[8, 5]) + (A_mat[6, 4] * lambda_adj[8, 6]) + (A_mat[7, 4] * lambda_adj[8, 7]) + (A_mat[8, 4] * lambda_adj[8, 8]);
    lambda_adj[7, 5] := (Q_mpc[5, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[5, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[5, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[5, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[5, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[5, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[5, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[5, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 5] * lambda_adj[8, 1]) + (A_mat[2, 5] * lambda_adj[8, 2]) + (A_mat[3, 5] * lambda_adj[8, 3]) + (A_mat[4, 5] * lambda_adj[8, 4]) + (A_mat[5, 5] * lambda_adj[8, 5]) + (A_mat[6, 5] * lambda_adj[8, 6]) + (A_mat[7, 5] * lambda_adj[8, 7]) + (A_mat[8, 5] * lambda_adj[8, 8]);
    lambda_adj[7, 6] := (Q_mpc[6, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[6, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[6, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[6, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[6, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[6, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[6, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[6, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 6] * lambda_adj[8, 1]) + (A_mat[2, 6] * lambda_adj[8, 2]) + (A_mat[3, 6] * lambda_adj[8, 3]) + (A_mat[4, 6] * lambda_adj[8, 4]) + (A_mat[5, 6] * lambda_adj[8, 5]) + (A_mat[6, 6] * lambda_adj[8, 6]) + (A_mat[7, 6] * lambda_adj[8, 7]) + (A_mat[8, 6] * lambda_adj[8, 8]);
    lambda_adj[7, 7] := (Q_mpc[7, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[7, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[7, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[7, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[7, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[7, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[7, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[7, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 7] * lambda_adj[8, 1]) + (A_mat[2, 7] * lambda_adj[8, 2]) + (A_mat[3, 7] * lambda_adj[8, 3]) + (A_mat[4, 7] * lambda_adj[8, 4]) + (A_mat[5, 7] * lambda_adj[8, 5]) + (A_mat[6, 7] * lambda_adj[8, 6]) + (A_mat[7, 7] * lambda_adj[8, 7]) + (A_mat[8, 7] * lambda_adj[8, 8]);
    lambda_adj[7, 8] := (Q_mpc[8, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[8, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[8, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[8, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[8, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[8, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[8, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[8, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 8] * lambda_adj[8, 1]) + (A_mat[2, 8] * lambda_adj[8, 2]) + (A_mat[3, 8] * lambda_adj[8, 3]) + (A_mat[4, 8] * lambda_adj[8, 4]) + (A_mat[5, 8] * lambda_adj[8, 5]) + (A_mat[6, 8] * lambda_adj[8, 6]) + (A_mat[7, 8] * lambda_adj[8, 7]) + (A_mat[8, 8] * lambda_adj[8, 8]);
    grad_u[7, 1] := (B_mat[1, 1] * lambda_adj[8, 1]) + (B_mat[2, 1] * lambda_adj[8, 2]) + (B_mat[3, 1] * lambda_adj[8, 3]) + (B_mat[4, 1] * lambda_adj[8, 4]) + (B_mat[5, 1] * lambda_adj[8, 5]) + (B_mat[6, 1] * lambda_adj[8, 6]) + (B_mat[7, 1] * lambda_adj[8, 7]) + (B_mat[8, 1] * lambda_adj[8, 8]) + (R_mpc[1, 1] * (u_seq[7, 1] - u_ref_hor[7, 1])) + (R_mpc[1, 2] * (u_seq[7, 2] - u_ref_hor[7, 2])) + (R_mpc[1, 3] * (u_seq[7, 3] - u_ref_hor[7, 3])) + (R_mpc[1, 4] * (u_seq[7, 4] - u_ref_hor[7, 4])) + (R_mpc[1, 5] * (u_seq[7, 5] - u_ref_hor[7, 5])) + (R_mpc[1, 6] * (u_seq[7, 6] - u_ref_hor[7, 6]));
    u_seq[7, 1] := LIMIT(u_min_lim[1], u_seq[7, 1] - (rMPC_StepSize * grad_u[7, 1]), u_max_lim[1]);
    grad_u[7, 2] := (B_mat[1, 2] * lambda_adj[8, 1]) + (B_mat[2, 2] * lambda_adj[8, 2]) + (B_mat[3, 2] * lambda_adj[8, 3]) + (B_mat[4, 2] * lambda_adj[8, 4]) + (B_mat[5, 2] * lambda_adj[8, 5]) + (B_mat[6, 2] * lambda_adj[8, 6]) + (B_mat[7, 2] * lambda_adj[8, 7]) + (B_mat[8, 2] * lambda_adj[8, 8]) + (R_mpc[2, 1] * (u_seq[7, 1] - u_ref_hor[7, 1])) + (R_mpc[2, 2] * (u_seq[7, 2] - u_ref_hor[7, 2])) + (R_mpc[2, 3] * (u_seq[7, 3] - u_ref_hor[7, 3])) + (R_mpc[2, 4] * (u_seq[7, 4] - u_ref_hor[7, 4])) + (R_mpc[2, 5] * (u_seq[7, 5] - u_ref_hor[7, 5])) + (R_mpc[2, 6] * (u_seq[7, 6] - u_ref_hor[7, 6]));
    u_seq[7, 2] := LIMIT(u_min_lim[2], u_seq[7, 2] - (rMPC_StepSize * grad_u[7, 2]), u_max_lim[2]);
    grad_u[7, 3] := (B_mat[1, 3] * lambda_adj[8, 1]) + (B_mat[2, 3] * lambda_adj[8, 2]) + (B_mat[3, 3] * lambda_adj[8, 3]) + (B_mat[4, 3] * lambda_adj[8, 4]) + (B_mat[5, 3] * lambda_adj[8, 5]) + (B_mat[6, 3] * lambda_adj[8, 6]) + (B_mat[7, 3] * lambda_adj[8, 7]) + (B_mat[8, 3] * lambda_adj[8, 8]) + (R_mpc[3, 1] * (u_seq[7, 1] - u_ref_hor[7, 1])) + (R_mpc[3, 2] * (u_seq[7, 2] - u_ref_hor[7, 2])) + (R_mpc[3, 3] * (u_seq[7, 3] - u_ref_hor[7, 3])) + (R_mpc[3, 4] * (u_seq[7, 4] - u_ref_hor[7, 4])) + (R_mpc[3, 5] * (u_seq[7, 5] - u_ref_hor[7, 5])) + (R_mpc[3, 6] * (u_seq[7, 6] - u_ref_hor[7, 6]));
    u_seq[7, 3] := LIMIT(u_min_lim[3], u_seq[7, 3] - (rMPC_StepSize * grad_u[7, 3]), u_max_lim[3]);
    grad_u[7, 4] := (B_mat[1, 4] * lambda_adj[8, 1]) + (B_mat[2, 4] * lambda_adj[8, 2]) + (B_mat[3, 4] * lambda_adj[8, 3]) + (B_mat[4, 4] * lambda_adj[8, 4]) + (B_mat[5, 4] * lambda_adj[8, 5]) + (B_mat[6, 4] * lambda_adj[8, 6]) + (B_mat[7, 4] * lambda_adj[8, 7]) + (B_mat[8, 4] * lambda_adj[8, 8]) + (R_mpc[4, 1] * (u_seq[7, 1] - u_ref_hor[7, 1])) + (R_mpc[4, 2] * (u_seq[7, 2] - u_ref_hor[7, 2])) + (R_mpc[4, 3] * (u_seq[7, 3] - u_ref_hor[7, 3])) + (R_mpc[4, 4] * (u_seq[7, 4] - u_ref_hor[7, 4])) + (R_mpc[4, 5] * (u_seq[7, 5] - u_ref_hor[7, 5])) + (R_mpc[4, 6] * (u_seq[7, 6] - u_ref_hor[7, 6]));
    u_seq[7, 4] := LIMIT(u_min_lim[4], u_seq[7, 4] - (rMPC_StepSize * grad_u[7, 4]), u_max_lim[4]);
    grad_u[7, 5] := (B_mat[1, 5] * lambda_adj[8, 1]) + (B_mat[2, 5] * lambda_adj[8, 2]) + (B_mat[3, 5] * lambda_adj[8, 3]) + (B_mat[4, 5] * lambda_adj[8, 4]) + (B_mat[5, 5] * lambda_adj[8, 5]) + (B_mat[6, 5] * lambda_adj[8, 6]) + (B_mat[7, 5] * lambda_adj[8, 7]) + (B_mat[8, 5] * lambda_adj[8, 8]) + (R_mpc[5, 1] * (u_seq[7, 1] - u_ref_hor[7, 1])) + (R_mpc[5, 2] * (u_seq[7, 2] - u_ref_hor[7, 2])) + (R_mpc[5, 3] * (u_seq[7, 3] - u_ref_hor[7, 3])) + (R_mpc[5, 4] * (u_seq[7, 4] - u_ref_hor[7, 4])) + (R_mpc[5, 5] * (u_seq[7, 5] - u_ref_hor[7, 5])) + (R_mpc[5, 6] * (u_seq[7, 6] - u_ref_hor[7, 6]));
    u_seq[7, 5] := LIMIT(u_min_lim[5], u_seq[7, 5] - (rMPC_StepSize * grad_u[7, 5]), u_max_lim[5]);
    grad_u[7, 6] := (B_mat[1, 6] * lambda_adj[8, 1]) + (B_mat[2, 6] * lambda_adj[8, 2]) + (B_mat[3, 6] * lambda_adj[8, 3]) + (B_mat[4, 6] * lambda_adj[8, 4]) + (B_mat[5, 6] * lambda_adj[8, 5]) + (B_mat[6, 6] * lambda_adj[8, 6]) + (B_mat[7, 6] * lambda_adj[8, 7]) + (B_mat[8, 6] * lambda_adj[8, 8]) + (R_mpc[6, 1] * (u_seq[7, 1] - u_ref_hor[7, 1])) + (R_mpc[6, 2] * (u_seq[7, 2] - u_ref_hor[7, 2])) + (R_mpc[6, 3] * (u_seq[7, 3] - u_ref_hor[7, 3])) + (R_mpc[6, 4] * (u_seq[7, 4] - u_ref_hor[7, 4])) + (R_mpc[6, 5] * (u_seq[7, 5] - u_ref_hor[7, 5])) + (R_mpc[6, 6] * (u_seq[7, 6] - u_ref_hor[7, 6]));
    u_seq[7, 6] := LIMIT(u_min_lim[6], u_seq[7, 6] - (rMPC_StepSize * grad_u[7, 6]), u_max_lim[6]);
    lambda_adj[6, 1] := (Q_mpc[1, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[1, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[1, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[1, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[1, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[1, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[1, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[1, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 1] * lambda_adj[7, 1]) + (A_mat[2, 1] * lambda_adj[7, 2]) + (A_mat[3, 1] * lambda_adj[7, 3]) + (A_mat[4, 1] * lambda_adj[7, 4]) + (A_mat[5, 1] * lambda_adj[7, 5]) + (A_mat[6, 1] * lambda_adj[7, 6]) + (A_mat[7, 1] * lambda_adj[7, 7]) + (A_mat[8, 1] * lambda_adj[7, 8]);
    lambda_adj[6, 2] := (Q_mpc[2, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[2, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[2, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[2, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[2, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[2, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[2, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[2, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 2] * lambda_adj[7, 1]) + (A_mat[2, 2] * lambda_adj[7, 2]) + (A_mat[3, 2] * lambda_adj[7, 3]) + (A_mat[4, 2] * lambda_adj[7, 4]) + (A_mat[5, 2] * lambda_adj[7, 5]) + (A_mat[6, 2] * lambda_adj[7, 6]) + (A_mat[7, 2] * lambda_adj[7, 7]) + (A_mat[8, 2] * lambda_adj[7, 8]);
    lambda_adj[6, 3] := (Q_mpc[3, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[3, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[3, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[3, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[3, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[3, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[3, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[3, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 3] * lambda_adj[7, 1]) + (A_mat[2, 3] * lambda_adj[7, 2]) + (A_mat[3, 3] * lambda_adj[7, 3]) + (A_mat[4, 3] * lambda_adj[7, 4]) + (A_mat[5, 3] * lambda_adj[7, 5]) + (A_mat[6, 3] * lambda_adj[7, 6]) + (A_mat[7, 3] * lambda_adj[7, 7]) + (A_mat[8, 3] * lambda_adj[7, 8]);
    lambda_adj[6, 4] := (Q_mpc[4, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[4, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[4, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[4, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[4, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[4, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[4, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[4, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 4] * lambda_adj[7, 1]) + (A_mat[2, 4] * lambda_adj[7, 2]) + (A_mat[3, 4] * lambda_adj[7, 3]) + (A_mat[4, 4] * lambda_adj[7, 4]) + (A_mat[5, 4] * lambda_adj[7, 5]) + (A_mat[6, 4] * lambda_adj[7, 6]) + (A_mat[7, 4] * lambda_adj[7, 7]) + (A_mat[8, 4] * lambda_adj[7, 8]);
    lambda_adj[6, 5] := (Q_mpc[5, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[5, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[5, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[5, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[5, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[5, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[5, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[5, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 5] * lambda_adj[7, 1]) + (A_mat[2, 5] * lambda_adj[7, 2]) + (A_mat[3, 5] * lambda_adj[7, 3]) + (A_mat[4, 5] * lambda_adj[7, 4]) + (A_mat[5, 5] * lambda_adj[7, 5]) + (A_mat[6, 5] * lambda_adj[7, 6]) + (A_mat[7, 5] * lambda_adj[7, 7]) + (A_mat[8, 5] * lambda_adj[7, 8]);
    lambda_adj[6, 6] := (Q_mpc[6, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[6, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[6, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[6, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[6, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[6, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[6, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[6, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 6] * lambda_adj[7, 1]) + (A_mat[2, 6] * lambda_adj[7, 2]) + (A_mat[3, 6] * lambda_adj[7, 3]) + (A_mat[4, 6] * lambda_adj[7, 4]) + (A_mat[5, 6] * lambda_adj[7, 5]) + (A_mat[6, 6] * lambda_adj[7, 6]) + (A_mat[7, 6] * lambda_adj[7, 7]) + (A_mat[8, 6] * lambda_adj[7, 8]);
    lambda_adj[6, 7] := (Q_mpc[7, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[7, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[7, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[7, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[7, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[7, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[7, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[7, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 7] * lambda_adj[7, 1]) + (A_mat[2, 7] * lambda_adj[7, 2]) + (A_mat[3, 7] * lambda_adj[7, 3]) + (A_mat[4, 7] * lambda_adj[7, 4]) + (A_mat[5, 7] * lambda_adj[7, 5]) + (A_mat[6, 7] * lambda_adj[7, 6]) + (A_mat[7, 7] * lambda_adj[7, 7]) + (A_mat[8, 7] * lambda_adj[7, 8]);
    lambda_adj[6, 8] := (Q_mpc[8, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[8, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[8, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[8, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[8, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[8, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[8, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[8, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 8] * lambda_adj[7, 1]) + (A_mat[2, 8] * lambda_adj[7, 2]) + (A_mat[3, 8] * lambda_adj[7, 3]) + (A_mat[4, 8] * lambda_adj[7, 4]) + (A_mat[5, 8] * lambda_adj[7, 5]) + (A_mat[6, 8] * lambda_adj[7, 6]) + (A_mat[7, 8] * lambda_adj[7, 7]) + (A_mat[8, 8] * lambda_adj[7, 8]);
    grad_u[6, 1] := (B_mat[1, 1] * lambda_adj[7, 1]) + (B_mat[2, 1] * lambda_adj[7, 2]) + (B_mat[3, 1] * lambda_adj[7, 3]) + (B_mat[4, 1] * lambda_adj[7, 4]) + (B_mat[5, 1] * lambda_adj[7, 5]) + (B_mat[6, 1] * lambda_adj[7, 6]) + (B_mat[7, 1] * lambda_adj[7, 7]) + (B_mat[8, 1] * lambda_adj[7, 8]) + (R_mpc[1, 1] * (u_seq[6, 1] - u_ref_hor[6, 1])) + (R_mpc[1, 2] * (u_seq[6, 2] - u_ref_hor[6, 2])) + (R_mpc[1, 3] * (u_seq[6, 3] - u_ref_hor[6, 3])) + (R_mpc[1, 4] * (u_seq[6, 4] - u_ref_hor[6, 4])) + (R_mpc[1, 5] * (u_seq[6, 5] - u_ref_hor[6, 5])) + (R_mpc[1, 6] * (u_seq[6, 6] - u_ref_hor[6, 6]));
    u_seq[6, 1] := LIMIT(u_min_lim[1], u_seq[6, 1] - (rMPC_StepSize * grad_u[6, 1]), u_max_lim[1]);
    grad_u[6, 2] := (B_mat[1, 2] * lambda_adj[7, 1]) + (B_mat[2, 2] * lambda_adj[7, 2]) + (B_mat[3, 2] * lambda_adj[7, 3]) + (B_mat[4, 2] * lambda_adj[7, 4]) + (B_mat[5, 2] * lambda_adj[7, 5]) + (B_mat[6, 2] * lambda_adj[7, 6]) + (B_mat[7, 2] * lambda_adj[7, 7]) + (B_mat[8, 2] * lambda_adj[7, 8]) + (R_mpc[2, 1] * (u_seq[6, 1] - u_ref_hor[6, 1])) + (R_mpc[2, 2] * (u_seq[6, 2] - u_ref_hor[6, 2])) + (R_mpc[2, 3] * (u_seq[6, 3] - u_ref_hor[6, 3])) + (R_mpc[2, 4] * (u_seq[6, 4] - u_ref_hor[6, 4])) + (R_mpc[2, 5] * (u_seq[6, 5] - u_ref_hor[6, 5])) + (R_mpc[2, 6] * (u_seq[6, 6] - u_ref_hor[6, 6]));
    u_seq[6, 2] := LIMIT(u_min_lim[2], u_seq[6, 2] - (rMPC_StepSize * grad_u[6, 2]), u_max_lim[2]);
    grad_u[6, 3] := (B_mat[1, 3] * lambda_adj[7, 1]) + (B_mat[2, 3] * lambda_adj[7, 2]) + (B_mat[3, 3] * lambda_adj[7, 3]) + (B_mat[4, 3] * lambda_adj[7, 4]) + (B_mat[5, 3] * lambda_adj[7, 5]) + (B_mat[6, 3] * lambda_adj[7, 6]) + (B_mat[7, 3] * lambda_adj[7, 7]) + (B_mat[8, 3] * lambda_adj[7, 8]) + (R_mpc[3, 1] * (u_seq[6, 1] - u_ref_hor[6, 1])) + (R_mpc[3, 2] * (u_seq[6, 2] - u_ref_hor[6, 2])) + (R_mpc[3, 3] * (u_seq[6, 3] - u_ref_hor[6, 3])) + (R_mpc[3, 4] * (u_seq[6, 4] - u_ref_hor[6, 4])) + (R_mpc[3, 5] * (u_seq[6, 5] - u_ref_hor[6, 5])) + (R_mpc[3, 6] * (u_seq[6, 6] - u_ref_hor[6, 6]));
    u_seq[6, 3] := LIMIT(u_min_lim[3], u_seq[6, 3] - (rMPC_StepSize * grad_u[6, 3]), u_max_lim[3]);
    grad_u[6, 4] := (B_mat[1, 4] * lambda_adj[7, 1]) + (B_mat[2, 4] * lambda_adj[7, 2]) + (B_mat[3, 4] * lambda_adj[7, 3]) + (B_mat[4, 4] * lambda_adj[7, 4]) + (B_mat[5, 4] * lambda_adj[7, 5]) + (B_mat[6, 4] * lambda_adj[7, 6]) + (B_mat[7, 4] * lambda_adj[7, 7]) + (B_mat[8, 4] * lambda_adj[7, 8]) + (R_mpc[4, 1] * (u_seq[6, 1] - u_ref_hor[6, 1])) + (R_mpc[4, 2] * (u_seq[6, 2] - u_ref_hor[6, 2])) + (R_mpc[4, 3] * (u_seq[6, 3] - u_ref_hor[6, 3])) + (R_mpc[4, 4] * (u_seq[6, 4] - u_ref_hor[6, 4])) + (R_mpc[4, 5] * (u_seq[6, 5] - u_ref_hor[6, 5])) + (R_mpc[4, 6] * (u_seq[6, 6] - u_ref_hor[6, 6]));
    u_seq[6, 4] := LIMIT(u_min_lim[4], u_seq[6, 4] - (rMPC_StepSize * grad_u[6, 4]), u_max_lim[4]);
    grad_u[6, 5] := (B_mat[1, 5] * lambda_adj[7, 1]) + (B_mat[2, 5] * lambda_adj[7, 2]) + (B_mat[3, 5] * lambda_adj[7, 3]) + (B_mat[4, 5] * lambda_adj[7, 4]) + (B_mat[5, 5] * lambda_adj[7, 5]) + (B_mat[6, 5] * lambda_adj[7, 6]) + (B_mat[7, 5] * lambda_adj[7, 7]) + (B_mat[8, 5] * lambda_adj[7, 8]) + (R_mpc[5, 1] * (u_seq[6, 1] - u_ref_hor[6, 1])) + (R_mpc[5, 2] * (u_seq[6, 2] - u_ref_hor[6, 2])) + (R_mpc[5, 3] * (u_seq[6, 3] - u_ref_hor[6, 3])) + (R_mpc[5, 4] * (u_seq[6, 4] - u_ref_hor[6, 4])) + (R_mpc[5, 5] * (u_seq[6, 5] - u_ref_hor[6, 5])) + (R_mpc[5, 6] * (u_seq[6, 6] - u_ref_hor[6, 6]));
    u_seq[6, 5] := LIMIT(u_min_lim[5], u_seq[6, 5] - (rMPC_StepSize * grad_u[6, 5]), u_max_lim[5]);
    grad_u[6, 6] := (B_mat[1, 6] * lambda_adj[7, 1]) + (B_mat[2, 6] * lambda_adj[7, 2]) + (B_mat[3, 6] * lambda_adj[7, 3]) + (B_mat[4, 6] * lambda_adj[7, 4]) + (B_mat[5, 6] * lambda_adj[7, 5]) + (B_mat[6, 6] * lambda_adj[7, 6]) + (B_mat[7, 6] * lambda_adj[7, 7]) + (B_mat[8, 6] * lambda_adj[7, 8]) + (R_mpc[6, 1] * (u_seq[6, 1] - u_ref_hor[6, 1])) + (R_mpc[6, 2] * (u_seq[6, 2] - u_ref_hor[6, 2])) + (R_mpc[6, 3] * (u_seq[6, 3] - u_ref_hor[6, 3])) + (R_mpc[6, 4] * (u_seq[6, 4] - u_ref_hor[6, 4])) + (R_mpc[6, 5] * (u_seq[6, 5] - u_ref_hor[6, 5])) + (R_mpc[6, 6] * (u_seq[6, 6] - u_ref_hor[6, 6]));
    u_seq[6, 6] := LIMIT(u_min_lim[6], u_seq[6, 6] - (rMPC_StepSize * grad_u[6, 6]), u_max_lim[6]);
    lambda_adj[5, 1] := (Q_mpc[1, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[1, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[1, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[1, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[1, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[1, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[1, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[1, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 1] * lambda_adj[6, 1]) + (A_mat[2, 1] * lambda_adj[6, 2]) + (A_mat[3, 1] * lambda_adj[6, 3]) + (A_mat[4, 1] * lambda_adj[6, 4]) + (A_mat[5, 1] * lambda_adj[6, 5]) + (A_mat[6, 1] * lambda_adj[6, 6]) + (A_mat[7, 1] * lambda_adj[6, 7]) + (A_mat[8, 1] * lambda_adj[6, 8]);
    lambda_adj[5, 2] := (Q_mpc[2, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[2, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[2, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[2, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[2, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[2, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[2, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[2, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 2] * lambda_adj[6, 1]) + (A_mat[2, 2] * lambda_adj[6, 2]) + (A_mat[3, 2] * lambda_adj[6, 3]) + (A_mat[4, 2] * lambda_adj[6, 4]) + (A_mat[5, 2] * lambda_adj[6, 5]) + (A_mat[6, 2] * lambda_adj[6, 6]) + (A_mat[7, 2] * lambda_adj[6, 7]) + (A_mat[8, 2] * lambda_adj[6, 8]);
    lambda_adj[5, 3] := (Q_mpc[3, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[3, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[3, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[3, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[3, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[3, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[3, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[3, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 3] * lambda_adj[6, 1]) + (A_mat[2, 3] * lambda_adj[6, 2]) + (A_mat[3, 3] * lambda_adj[6, 3]) + (A_mat[4, 3] * lambda_adj[6, 4]) + (A_mat[5, 3] * lambda_adj[6, 5]) + (A_mat[6, 3] * lambda_adj[6, 6]) + (A_mat[7, 3] * lambda_adj[6, 7]) + (A_mat[8, 3] * lambda_adj[6, 8]);
    lambda_adj[5, 4] := (Q_mpc[4, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[4, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[4, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[4, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[4, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[4, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[4, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[4, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 4] * lambda_adj[6, 1]) + (A_mat[2, 4] * lambda_adj[6, 2]) + (A_mat[3, 4] * lambda_adj[6, 3]) + (A_mat[4, 4] * lambda_adj[6, 4]) + (A_mat[5, 4] * lambda_adj[6, 5]) + (A_mat[6, 4] * lambda_adj[6, 6]) + (A_mat[7, 4] * lambda_adj[6, 7]) + (A_mat[8, 4] * lambda_adj[6, 8]);
    lambda_adj[5, 5] := (Q_mpc[5, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[5, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[5, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[5, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[5, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[5, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[5, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[5, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 5] * lambda_adj[6, 1]) + (A_mat[2, 5] * lambda_adj[6, 2]) + (A_mat[3, 5] * lambda_adj[6, 3]) + (A_mat[4, 5] * lambda_adj[6, 4]) + (A_mat[5, 5] * lambda_adj[6, 5]) + (A_mat[6, 5] * lambda_adj[6, 6]) + (A_mat[7, 5] * lambda_adj[6, 7]) + (A_mat[8, 5] * lambda_adj[6, 8]);
    lambda_adj[5, 6] := (Q_mpc[6, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[6, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[6, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[6, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[6, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[6, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[6, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[6, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 6] * lambda_adj[6, 1]) + (A_mat[2, 6] * lambda_adj[6, 2]) + (A_mat[3, 6] * lambda_adj[6, 3]) + (A_mat[4, 6] * lambda_adj[6, 4]) + (A_mat[5, 6] * lambda_adj[6, 5]) + (A_mat[6, 6] * lambda_adj[6, 6]) + (A_mat[7, 6] * lambda_adj[6, 7]) + (A_mat[8, 6] * lambda_adj[6, 8]);
    lambda_adj[5, 7] := (Q_mpc[7, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[7, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[7, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[7, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[7, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[7, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[7, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[7, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 7] * lambda_adj[6, 1]) + (A_mat[2, 7] * lambda_adj[6, 2]) + (A_mat[3, 7] * lambda_adj[6, 3]) + (A_mat[4, 7] * lambda_adj[6, 4]) + (A_mat[5, 7] * lambda_adj[6, 5]) + (A_mat[6, 7] * lambda_adj[6, 6]) + (A_mat[7, 7] * lambda_adj[6, 7]) + (A_mat[8, 7] * lambda_adj[6, 8]);
    lambda_adj[5, 8] := (Q_mpc[8, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[8, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[8, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[8, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[8, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[8, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[8, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[8, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 8] * lambda_adj[6, 1]) + (A_mat[2, 8] * lambda_adj[6, 2]) + (A_mat[3, 8] * lambda_adj[6, 3]) + (A_mat[4, 8] * lambda_adj[6, 4]) + (A_mat[5, 8] * lambda_adj[6, 5]) + (A_mat[6, 8] * lambda_adj[6, 6]) + (A_mat[7, 8] * lambda_adj[6, 7]) + (A_mat[8, 8] * lambda_adj[6, 8]);
    grad_u[5, 1] := (B_mat[1, 1] * lambda_adj[6, 1]) + (B_mat[2, 1] * lambda_adj[6, 2]) + (B_mat[3, 1] * lambda_adj[6, 3]) + (B_mat[4, 1] * lambda_adj[6, 4]) + (B_mat[5, 1] * lambda_adj[6, 5]) + (B_mat[6, 1] * lambda_adj[6, 6]) + (B_mat[7, 1] * lambda_adj[6, 7]) + (B_mat[8, 1] * lambda_adj[6, 8]) + (R_mpc[1, 1] * (u_seq[5, 1] - u_ref_hor[5, 1])) + (R_mpc[1, 2] * (u_seq[5, 2] - u_ref_hor[5, 2])) + (R_mpc[1, 3] * (u_seq[5, 3] - u_ref_hor[5, 3])) + (R_mpc[1, 4] * (u_seq[5, 4] - u_ref_hor[5, 4])) + (R_mpc[1, 5] * (u_seq[5, 5] - u_ref_hor[5, 5])) + (R_mpc[1, 6] * (u_seq[5, 6] - u_ref_hor[5, 6]));
    u_seq[5, 1] := LIMIT(u_min_lim[1], u_seq[5, 1] - (rMPC_StepSize * grad_u[5, 1]), u_max_lim[1]);
    grad_u[5, 2] := (B_mat[1, 2] * lambda_adj[6, 1]) + (B_mat[2, 2] * lambda_adj[6, 2]) + (B_mat[3, 2] * lambda_adj[6, 3]) + (B_mat[4, 2] * lambda_adj[6, 4]) + (B_mat[5, 2] * lambda_adj[6, 5]) + (B_mat[6, 2] * lambda_adj[6, 6]) + (B_mat[7, 2] * lambda_adj[6, 7]) + (B_mat[8, 2] * lambda_adj[6, 8]) + (R_mpc[2, 1] * (u_seq[5, 1] - u_ref_hor[5, 1])) + (R_mpc[2, 2] * (u_seq[5, 2] - u_ref_hor[5, 2])) + (R_mpc[2, 3] * (u_seq[5, 3] - u_ref_hor[5, 3])) + (R_mpc[2, 4] * (u_seq[5, 4] - u_ref_hor[5, 4])) + (R_mpc[2, 5] * (u_seq[5, 5] - u_ref_hor[5, 5])) + (R_mpc[2, 6] * (u_seq[5, 6] - u_ref_hor[5, 6]));
    u_seq[5, 2] := LIMIT(u_min_lim[2], u_seq[5, 2] - (rMPC_StepSize * grad_u[5, 2]), u_max_lim[2]);
    grad_u[5, 3] := (B_mat[1, 3] * lambda_adj[6, 1]) + (B_mat[2, 3] * lambda_adj[6, 2]) + (B_mat[3, 3] * lambda_adj[6, 3]) + (B_mat[4, 3] * lambda_adj[6, 4]) + (B_mat[5, 3] * lambda_adj[6, 5]) + (B_mat[6, 3] * lambda_adj[6, 6]) + (B_mat[7, 3] * lambda_adj[6, 7]) + (B_mat[8, 3] * lambda_adj[6, 8]) + (R_mpc[3, 1] * (u_seq[5, 1] - u_ref_hor[5, 1])) + (R_mpc[3, 2] * (u_seq[5, 2] - u_ref_hor[5, 2])) + (R_mpc[3, 3] * (u_seq[5, 3] - u_ref_hor[5, 3])) + (R_mpc[3, 4] * (u_seq[5, 4] - u_ref_hor[5, 4])) + (R_mpc[3, 5] * (u_seq[5, 5] - u_ref_hor[5, 5])) + (R_mpc[3, 6] * (u_seq[5, 6] - u_ref_hor[5, 6]));
    u_seq[5, 3] := LIMIT(u_min_lim[3], u_seq[5, 3] - (rMPC_StepSize * grad_u[5, 3]), u_max_lim[3]);
    grad_u[5, 4] := (B_mat[1, 4] * lambda_adj[6, 1]) + (B_mat[2, 4] * lambda_adj[6, 2]) + (B_mat[3, 4] * lambda_adj[6, 3]) + (B_mat[4, 4] * lambda_adj[6, 4]) + (B_mat[5, 4] * lambda_adj[6, 5]) + (B_mat[6, 4] * lambda_adj[6, 6]) + (B_mat[7, 4] * lambda_adj[6, 7]) + (B_mat[8, 4] * lambda_adj[6, 8]) + (R_mpc[4, 1] * (u_seq[5, 1] - u_ref_hor[5, 1])) + (R_mpc[4, 2] * (u_seq[5, 2] - u_ref_hor[5, 2])) + (R_mpc[4, 3] * (u_seq[5, 3] - u_ref_hor[5, 3])) + (R_mpc[4, 4] * (u_seq[5, 4] - u_ref_hor[5, 4])) + (R_mpc[4, 5] * (u_seq[5, 5] - u_ref_hor[5, 5])) + (R_mpc[4, 6] * (u_seq[5, 6] - u_ref_hor[5, 6]));
    u_seq[5, 4] := LIMIT(u_min_lim[4], u_seq[5, 4] - (rMPC_StepSize * grad_u[5, 4]), u_max_lim[4]);
    grad_u[5, 5] := (B_mat[1, 5] * lambda_adj[6, 1]) + (B_mat[2, 5] * lambda_adj[6, 2]) + (B_mat[3, 5] * lambda_adj[6, 3]) + (B_mat[4, 5] * lambda_adj[6, 4]) + (B_mat[5, 5] * lambda_adj[6, 5]) + (B_mat[6, 5] * lambda_adj[6, 6]) + (B_mat[7, 5] * lambda_adj[6, 7]) + (B_mat[8, 5] * lambda_adj[6, 8]) + (R_mpc[5, 1] * (u_seq[5, 1] - u_ref_hor[5, 1])) + (R_mpc[5, 2] * (u_seq[5, 2] - u_ref_hor[5, 2])) + (R_mpc[5, 3] * (u_seq[5, 3] - u_ref_hor[5, 3])) + (R_mpc[5, 4] * (u_seq[5, 4] - u_ref_hor[5, 4])) + (R_mpc[5, 5] * (u_seq[5, 5] - u_ref_hor[5, 5])) + (R_mpc[5, 6] * (u_seq[5, 6] - u_ref_hor[5, 6]));
    u_seq[5, 5] := LIMIT(u_min_lim[5], u_seq[5, 5] - (rMPC_StepSize * grad_u[5, 5]), u_max_lim[5]);
    grad_u[5, 6] := (B_mat[1, 6] * lambda_adj[6, 1]) + (B_mat[2, 6] * lambda_adj[6, 2]) + (B_mat[3, 6] * lambda_adj[6, 3]) + (B_mat[4, 6] * lambda_adj[6, 4]) + (B_mat[5, 6] * lambda_adj[6, 5]) + (B_mat[6, 6] * lambda_adj[6, 6]) + (B_mat[7, 6] * lambda_adj[6, 7]) + (B_mat[8, 6] * lambda_adj[6, 8]) + (R_mpc[6, 1] * (u_seq[5, 1] - u_ref_hor[5, 1])) + (R_mpc[6, 2] * (u_seq[5, 2] - u_ref_hor[5, 2])) + (R_mpc[6, 3] * (u_seq[5, 3] - u_ref_hor[5, 3])) + (R_mpc[6, 4] * (u_seq[5, 4] - u_ref_hor[5, 4])) + (R_mpc[6, 5] * (u_seq[5, 5] - u_ref_hor[5, 5])) + (R_mpc[6, 6] * (u_seq[5, 6] - u_ref_hor[5, 6]));
    u_seq[5, 6] := LIMIT(u_min_lim[6], u_seq[5, 6] - (rMPC_StepSize * grad_u[5, 6]), u_max_lim[6]);
    lambda_adj[4, 1] := (Q_mpc[1, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[1, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[1, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[1, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[1, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[1, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[1, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[1, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 1] * lambda_adj[5, 1]) + (A_mat[2, 1] * lambda_adj[5, 2]) + (A_mat[3, 1] * lambda_adj[5, 3]) + (A_mat[4, 1] * lambda_adj[5, 4]) + (A_mat[5, 1] * lambda_adj[5, 5]) + (A_mat[6, 1] * lambda_adj[5, 6]) + (A_mat[7, 1] * lambda_adj[5, 7]) + (A_mat[8, 1] * lambda_adj[5, 8]);
    lambda_adj[4, 2] := (Q_mpc[2, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[2, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[2, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[2, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[2, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[2, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[2, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[2, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 2] * lambda_adj[5, 1]) + (A_mat[2, 2] * lambda_adj[5, 2]) + (A_mat[3, 2] * lambda_adj[5, 3]) + (A_mat[4, 2] * lambda_adj[5, 4]) + (A_mat[5, 2] * lambda_adj[5, 5]) + (A_mat[6, 2] * lambda_adj[5, 6]) + (A_mat[7, 2] * lambda_adj[5, 7]) + (A_mat[8, 2] * lambda_adj[5, 8]);
    lambda_adj[4, 3] := (Q_mpc[3, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[3, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[3, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[3, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[3, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[3, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[3, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[3, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 3] * lambda_adj[5, 1]) + (A_mat[2, 3] * lambda_adj[5, 2]) + (A_mat[3, 3] * lambda_adj[5, 3]) + (A_mat[4, 3] * lambda_adj[5, 4]) + (A_mat[5, 3] * lambda_adj[5, 5]) + (A_mat[6, 3] * lambda_adj[5, 6]) + (A_mat[7, 3] * lambda_adj[5, 7]) + (A_mat[8, 3] * lambda_adj[5, 8]);
    lambda_adj[4, 4] := (Q_mpc[4, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[4, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[4, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[4, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[4, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[4, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[4, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[4, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 4] * lambda_adj[5, 1]) + (A_mat[2, 4] * lambda_adj[5, 2]) + (A_mat[3, 4] * lambda_adj[5, 3]) + (A_mat[4, 4] * lambda_adj[5, 4]) + (A_mat[5, 4] * lambda_adj[5, 5]) + (A_mat[6, 4] * lambda_adj[5, 6]) + (A_mat[7, 4] * lambda_adj[5, 7]) + (A_mat[8, 4] * lambda_adj[5, 8]);
    lambda_adj[4, 5] := (Q_mpc[5, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[5, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[5, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[5, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[5, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[5, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[5, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[5, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 5] * lambda_adj[5, 1]) + (A_mat[2, 5] * lambda_adj[5, 2]) + (A_mat[3, 5] * lambda_adj[5, 3]) + (A_mat[4, 5] * lambda_adj[5, 4]) + (A_mat[5, 5] * lambda_adj[5, 5]) + (A_mat[6, 5] * lambda_adj[5, 6]) + (A_mat[7, 5] * lambda_adj[5, 7]) + (A_mat[8, 5] * lambda_adj[5, 8]);
    lambda_adj[4, 6] := (Q_mpc[6, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[6, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[6, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[6, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[6, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[6, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[6, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[6, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 6] * lambda_adj[5, 1]) + (A_mat[2, 6] * lambda_adj[5, 2]) + (A_mat[3, 6] * lambda_adj[5, 3]) + (A_mat[4, 6] * lambda_adj[5, 4]) + (A_mat[5, 6] * lambda_adj[5, 5]) + (A_mat[6, 6] * lambda_adj[5, 6]) + (A_mat[7, 6] * lambda_adj[5, 7]) + (A_mat[8, 6] * lambda_adj[5, 8]);
    lambda_adj[4, 7] := (Q_mpc[7, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[7, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[7, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[7, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[7, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[7, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[7, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[7, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 7] * lambda_adj[5, 1]) + (A_mat[2, 7] * lambda_adj[5, 2]) + (A_mat[3, 7] * lambda_adj[5, 3]) + (A_mat[4, 7] * lambda_adj[5, 4]) + (A_mat[5, 7] * lambda_adj[5, 5]) + (A_mat[6, 7] * lambda_adj[5, 6]) + (A_mat[7, 7] * lambda_adj[5, 7]) + (A_mat[8, 7] * lambda_adj[5, 8]);
    lambda_adj[4, 8] := (Q_mpc[8, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[8, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[8, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[8, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[8, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[8, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[8, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[8, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 8] * lambda_adj[5, 1]) + (A_mat[2, 8] * lambda_adj[5, 2]) + (A_mat[3, 8] * lambda_adj[5, 3]) + (A_mat[4, 8] * lambda_adj[5, 4]) + (A_mat[5, 8] * lambda_adj[5, 5]) + (A_mat[6, 8] * lambda_adj[5, 6]) + (A_mat[7, 8] * lambda_adj[5, 7]) + (A_mat[8, 8] * lambda_adj[5, 8]);
    grad_u[4, 1] := (B_mat[1, 1] * lambda_adj[5, 1]) + (B_mat[2, 1] * lambda_adj[5, 2]) + (B_mat[3, 1] * lambda_adj[5, 3]) + (B_mat[4, 1] * lambda_adj[5, 4]) + (B_mat[5, 1] * lambda_adj[5, 5]) + (B_mat[6, 1] * lambda_adj[5, 6]) + (B_mat[7, 1] * lambda_adj[5, 7]) + (B_mat[8, 1] * lambda_adj[5, 8]) + (R_mpc[1, 1] * (u_seq[4, 1] - u_ref_hor[4, 1])) + (R_mpc[1, 2] * (u_seq[4, 2] - u_ref_hor[4, 2])) + (R_mpc[1, 3] * (u_seq[4, 3] - u_ref_hor[4, 3])) + (R_mpc[1, 4] * (u_seq[4, 4] - u_ref_hor[4, 4])) + (R_mpc[1, 5] * (u_seq[4, 5] - u_ref_hor[4, 5])) + (R_mpc[1, 6] * (u_seq[4, 6] - u_ref_hor[4, 6]));
    u_seq[4, 1] := LIMIT(u_min_lim[1], u_seq[4, 1] - (rMPC_StepSize * grad_u[4, 1]), u_max_lim[1]);
    grad_u[4, 2] := (B_mat[1, 2] * lambda_adj[5, 1]) + (B_mat[2, 2] * lambda_adj[5, 2]) + (B_mat[3, 2] * lambda_adj[5, 3]) + (B_mat[4, 2] * lambda_adj[5, 4]) + (B_mat[5, 2] * lambda_adj[5, 5]) + (B_mat[6, 2] * lambda_adj[5, 6]) + (B_mat[7, 2] * lambda_adj[5, 7]) + (B_mat[8, 2] * lambda_adj[5, 8]) + (R_mpc[2, 1] * (u_seq[4, 1] - u_ref_hor[4, 1])) + (R_mpc[2, 2] * (u_seq[4, 2] - u_ref_hor[4, 2])) + (R_mpc[2, 3] * (u_seq[4, 3] - u_ref_hor[4, 3])) + (R_mpc[2, 4] * (u_seq[4, 4] - u_ref_hor[4, 4])) + (R_mpc[2, 5] * (u_seq[4, 5] - u_ref_hor[4, 5])) + (R_mpc[2, 6] * (u_seq[4, 6] - u_ref_hor[4, 6]));
    u_seq[4, 2] := LIMIT(u_min_lim[2], u_seq[4, 2] - (rMPC_StepSize * grad_u[4, 2]), u_max_lim[2]);
    grad_u[4, 3] := (B_mat[1, 3] * lambda_adj[5, 1]) + (B_mat[2, 3] * lambda_adj[5, 2]) + (B_mat[3, 3] * lambda_adj[5, 3]) + (B_mat[4, 3] * lambda_adj[5, 4]) + (B_mat[5, 3] * lambda_adj[5, 5]) + (B_mat[6, 3] * lambda_adj[5, 6]) + (B_mat[7, 3] * lambda_adj[5, 7]) + (B_mat[8, 3] * lambda_adj[5, 8]) + (R_mpc[3, 1] * (u_seq[4, 1] - u_ref_hor[4, 1])) + (R_mpc[3, 2] * (u_seq[4, 2] - u_ref_hor[4, 2])) + (R_mpc[3, 3] * (u_seq[4, 3] - u_ref_hor[4, 3])) + (R_mpc[3, 4] * (u_seq[4, 4] - u_ref_hor[4, 4])) + (R_mpc[3, 5] * (u_seq[4, 5] - u_ref_hor[4, 5])) + (R_mpc[3, 6] * (u_seq[4, 6] - u_ref_hor[4, 6]));
    u_seq[4, 3] := LIMIT(u_min_lim[3], u_seq[4, 3] - (rMPC_StepSize * grad_u[4, 3]), u_max_lim[3]);
    grad_u[4, 4] := (B_mat[1, 4] * lambda_adj[5, 1]) + (B_mat[2, 4] * lambda_adj[5, 2]) + (B_mat[3, 4] * lambda_adj[5, 3]) + (B_mat[4, 4] * lambda_adj[5, 4]) + (B_mat[5, 4] * lambda_adj[5, 5]) + (B_mat[6, 4] * lambda_adj[5, 6]) + (B_mat[7, 4] * lambda_adj[5, 7]) + (B_mat[8, 4] * lambda_adj[5, 8]) + (R_mpc[4, 1] * (u_seq[4, 1] - u_ref_hor[4, 1])) + (R_mpc[4, 2] * (u_seq[4, 2] - u_ref_hor[4, 2])) + (R_mpc[4, 3] * (u_seq[4, 3] - u_ref_hor[4, 3])) + (R_mpc[4, 4] * (u_seq[4, 4] - u_ref_hor[4, 4])) + (R_mpc[4, 5] * (u_seq[4, 5] - u_ref_hor[4, 5])) + (R_mpc[4, 6] * (u_seq[4, 6] - u_ref_hor[4, 6]));
    u_seq[4, 4] := LIMIT(u_min_lim[4], u_seq[4, 4] - (rMPC_StepSize * grad_u[4, 4]), u_max_lim[4]);
    grad_u[4, 5] := (B_mat[1, 5] * lambda_adj[5, 1]) + (B_mat[2, 5] * lambda_adj[5, 2]) + (B_mat[3, 5] * lambda_adj[5, 3]) + (B_mat[4, 5] * lambda_adj[5, 4]) + (B_mat[5, 5] * lambda_adj[5, 5]) + (B_mat[6, 5] * lambda_adj[5, 6]) + (B_mat[7, 5] * lambda_adj[5, 7]) + (B_mat[8, 5] * lambda_adj[5, 8]) + (R_mpc[5, 1] * (u_seq[4, 1] - u_ref_hor[4, 1])) + (R_mpc[5, 2] * (u_seq[4, 2] - u_ref_hor[4, 2])) + (R_mpc[5, 3] * (u_seq[4, 3] - u_ref_hor[4, 3])) + (R_mpc[5, 4] * (u_seq[4, 4] - u_ref_hor[4, 4])) + (R_mpc[5, 5] * (u_seq[4, 5] - u_ref_hor[4, 5])) + (R_mpc[5, 6] * (u_seq[4, 6] - u_ref_hor[4, 6]));
    u_seq[4, 5] := LIMIT(u_min_lim[5], u_seq[4, 5] - (rMPC_StepSize * grad_u[4, 5]), u_max_lim[5]);
    grad_u[4, 6] := (B_mat[1, 6] * lambda_adj[5, 1]) + (B_mat[2, 6] * lambda_adj[5, 2]) + (B_mat[3, 6] * lambda_adj[5, 3]) + (B_mat[4, 6] * lambda_adj[5, 4]) + (B_mat[5, 6] * lambda_adj[5, 5]) + (B_mat[6, 6] * lambda_adj[5, 6]) + (B_mat[7, 6] * lambda_adj[5, 7]) + (B_mat[8, 6] * lambda_adj[5, 8]) + (R_mpc[6, 1] * (u_seq[4, 1] - u_ref_hor[4, 1])) + (R_mpc[6, 2] * (u_seq[4, 2] - u_ref_hor[4, 2])) + (R_mpc[6, 3] * (u_seq[4, 3] - u_ref_hor[4, 3])) + (R_mpc[6, 4] * (u_seq[4, 4] - u_ref_hor[4, 4])) + (R_mpc[6, 5] * (u_seq[4, 5] - u_ref_hor[4, 5])) + (R_mpc[6, 6] * (u_seq[4, 6] - u_ref_hor[4, 6]));
    u_seq[4, 6] := LIMIT(u_min_lim[6], u_seq[4, 6] - (rMPC_StepSize * grad_u[4, 6]), u_max_lim[6]);
    lambda_adj[3, 1] := (Q_mpc[1, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[1, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[1, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[1, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[1, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[1, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[1, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[1, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 1] * lambda_adj[4, 1]) + (A_mat[2, 1] * lambda_adj[4, 2]) + (A_mat[3, 1] * lambda_adj[4, 3]) + (A_mat[4, 1] * lambda_adj[4, 4]) + (A_mat[5, 1] * lambda_adj[4, 5]) + (A_mat[6, 1] * lambda_adj[4, 6]) + (A_mat[7, 1] * lambda_adj[4, 7]) + (A_mat[8, 1] * lambda_adj[4, 8]);
    lambda_adj[3, 2] := (Q_mpc[2, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[2, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[2, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[2, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[2, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[2, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[2, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[2, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 2] * lambda_adj[4, 1]) + (A_mat[2, 2] * lambda_adj[4, 2]) + (A_mat[3, 2] * lambda_adj[4, 3]) + (A_mat[4, 2] * lambda_adj[4, 4]) + (A_mat[5, 2] * lambda_adj[4, 5]) + (A_mat[6, 2] * lambda_adj[4, 6]) + (A_mat[7, 2] * lambda_adj[4, 7]) + (A_mat[8, 2] * lambda_adj[4, 8]);
    lambda_adj[3, 3] := (Q_mpc[3, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[3, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[3, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[3, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[3, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[3, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[3, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[3, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 3] * lambda_adj[4, 1]) + (A_mat[2, 3] * lambda_adj[4, 2]) + (A_mat[3, 3] * lambda_adj[4, 3]) + (A_mat[4, 3] * lambda_adj[4, 4]) + (A_mat[5, 3] * lambda_adj[4, 5]) + (A_mat[6, 3] * lambda_adj[4, 6]) + (A_mat[7, 3] * lambda_adj[4, 7]) + (A_mat[8, 3] * lambda_adj[4, 8]);
    lambda_adj[3, 4] := (Q_mpc[4, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[4, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[4, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[4, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[4, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[4, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[4, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[4, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 4] * lambda_adj[4, 1]) + (A_mat[2, 4] * lambda_adj[4, 2]) + (A_mat[3, 4] * lambda_adj[4, 3]) + (A_mat[4, 4] * lambda_adj[4, 4]) + (A_mat[5, 4] * lambda_adj[4, 5]) + (A_mat[6, 4] * lambda_adj[4, 6]) + (A_mat[7, 4] * lambda_adj[4, 7]) + (A_mat[8, 4] * lambda_adj[4, 8]);
    lambda_adj[3, 5] := (Q_mpc[5, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[5, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[5, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[5, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[5, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[5, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[5, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[5, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 5] * lambda_adj[4, 1]) + (A_mat[2, 5] * lambda_adj[4, 2]) + (A_mat[3, 5] * lambda_adj[4, 3]) + (A_mat[4, 5] * lambda_adj[4, 4]) + (A_mat[5, 5] * lambda_adj[4, 5]) + (A_mat[6, 5] * lambda_adj[4, 6]) + (A_mat[7, 5] * lambda_adj[4, 7]) + (A_mat[8, 5] * lambda_adj[4, 8]);
    lambda_adj[3, 6] := (Q_mpc[6, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[6, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[6, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[6, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[6, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[6, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[6, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[6, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 6] * lambda_adj[4, 1]) + (A_mat[2, 6] * lambda_adj[4, 2]) + (A_mat[3, 6] * lambda_adj[4, 3]) + (A_mat[4, 6] * lambda_adj[4, 4]) + (A_mat[5, 6] * lambda_adj[4, 5]) + (A_mat[6, 6] * lambda_adj[4, 6]) + (A_mat[7, 6] * lambda_adj[4, 7]) + (A_mat[8, 6] * lambda_adj[4, 8]);
    lambda_adj[3, 7] := (Q_mpc[7, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[7, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[7, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[7, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[7, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[7, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[7, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[7, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 7] * lambda_adj[4, 1]) + (A_mat[2, 7] * lambda_adj[4, 2]) + (A_mat[3, 7] * lambda_adj[4, 3]) + (A_mat[4, 7] * lambda_adj[4, 4]) + (A_mat[5, 7] * lambda_adj[4, 5]) + (A_mat[6, 7] * lambda_adj[4, 6]) + (A_mat[7, 7] * lambda_adj[4, 7]) + (A_mat[8, 7] * lambda_adj[4, 8]);
    lambda_adj[3, 8] := (Q_mpc[8, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[8, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[8, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[8, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[8, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[8, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[8, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[8, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 8] * lambda_adj[4, 1]) + (A_mat[2, 8] * lambda_adj[4, 2]) + (A_mat[3, 8] * lambda_adj[4, 3]) + (A_mat[4, 8] * lambda_adj[4, 4]) + (A_mat[5, 8] * lambda_adj[4, 5]) + (A_mat[6, 8] * lambda_adj[4, 6]) + (A_mat[7, 8] * lambda_adj[4, 7]) + (A_mat[8, 8] * lambda_adj[4, 8]);
    grad_u[3, 1] := (B_mat[1, 1] * lambda_adj[4, 1]) + (B_mat[2, 1] * lambda_adj[4, 2]) + (B_mat[3, 1] * lambda_adj[4, 3]) + (B_mat[4, 1] * lambda_adj[4, 4]) + (B_mat[5, 1] * lambda_adj[4, 5]) + (B_mat[6, 1] * lambda_adj[4, 6]) + (B_mat[7, 1] * lambda_adj[4, 7]) + (B_mat[8, 1] * lambda_adj[4, 8]) + (R_mpc[1, 1] * (u_seq[3, 1] - u_ref_hor[3, 1])) + (R_mpc[1, 2] * (u_seq[3, 2] - u_ref_hor[3, 2])) + (R_mpc[1, 3] * (u_seq[3, 3] - u_ref_hor[3, 3])) + (R_mpc[1, 4] * (u_seq[3, 4] - u_ref_hor[3, 4])) + (R_mpc[1, 5] * (u_seq[3, 5] - u_ref_hor[3, 5])) + (R_mpc[1, 6] * (u_seq[3, 6] - u_ref_hor[3, 6]));
    u_seq[3, 1] := LIMIT(u_min_lim[1], u_seq[3, 1] - (rMPC_StepSize * grad_u[3, 1]), u_max_lim[1]);
    grad_u[3, 2] := (B_mat[1, 2] * lambda_adj[4, 1]) + (B_mat[2, 2] * lambda_adj[4, 2]) + (B_mat[3, 2] * lambda_adj[4, 3]) + (B_mat[4, 2] * lambda_adj[4, 4]) + (B_mat[5, 2] * lambda_adj[4, 5]) + (B_mat[6, 2] * lambda_adj[4, 6]) + (B_mat[7, 2] * lambda_adj[4, 7]) + (B_mat[8, 2] * lambda_adj[4, 8]) + (R_mpc[2, 1] * (u_seq[3, 1] - u_ref_hor[3, 1])) + (R_mpc[2, 2] * (u_seq[3, 2] - u_ref_hor[3, 2])) + (R_mpc[2, 3] * (u_seq[3, 3] - u_ref_hor[3, 3])) + (R_mpc[2, 4] * (u_seq[3, 4] - u_ref_hor[3, 4])) + (R_mpc[2, 5] * (u_seq[3, 5] - u_ref_hor[3, 5])) + (R_mpc[2, 6] * (u_seq[3, 6] - u_ref_hor[3, 6]));
    u_seq[3, 2] := LIMIT(u_min_lim[2], u_seq[3, 2] - (rMPC_StepSize * grad_u[3, 2]), u_max_lim[2]);
    grad_u[3, 3] := (B_mat[1, 3] * lambda_adj[4, 1]) + (B_mat[2, 3] * lambda_adj[4, 2]) + (B_mat[3, 3] * lambda_adj[4, 3]) + (B_mat[4, 3] * lambda_adj[4, 4]) + (B_mat[5, 3] * lambda_adj[4, 5]) + (B_mat[6, 3] * lambda_adj[4, 6]) + (B_mat[7, 3] * lambda_adj[4, 7]) + (B_mat[8, 3] * lambda_adj[4, 8]) + (R_mpc[3, 1] * (u_seq[3, 1] - u_ref_hor[3, 1])) + (R_mpc[3, 2] * (u_seq[3, 2] - u_ref_hor[3, 2])) + (R_mpc[3, 3] * (u_seq[3, 3] - u_ref_hor[3, 3])) + (R_mpc[3, 4] * (u_seq[3, 4] - u_ref_hor[3, 4])) + (R_mpc[3, 5] * (u_seq[3, 5] - u_ref_hor[3, 5])) + (R_mpc[3, 6] * (u_seq[3, 6] - u_ref_hor[3, 6]));
    u_seq[3, 3] := LIMIT(u_min_lim[3], u_seq[3, 3] - (rMPC_StepSize * grad_u[3, 3]), u_max_lim[3]);
    grad_u[3, 4] := (B_mat[1, 4] * lambda_adj[4, 1]) + (B_mat[2, 4] * lambda_adj[4, 2]) + (B_mat[3, 4] * lambda_adj[4, 3]) + (B_mat[4, 4] * lambda_adj[4, 4]) + (B_mat[5, 4] * lambda_adj[4, 5]) + (B_mat[6, 4] * lambda_adj[4, 6]) + (B_mat[7, 4] * lambda_adj[4, 7]) + (B_mat[8, 4] * lambda_adj[4, 8]) + (R_mpc[4, 1] * (u_seq[3, 1] - u_ref_hor[3, 1])) + (R_mpc[4, 2] * (u_seq[3, 2] - u_ref_hor[3, 2])) + (R_mpc[4, 3] * (u_seq[3, 3] - u_ref_hor[3, 3])) + (R_mpc[4, 4] * (u_seq[3, 4] - u_ref_hor[3, 4])) + (R_mpc[4, 5] * (u_seq[3, 5] - u_ref_hor[3, 5])) + (R_mpc[4, 6] * (u_seq[3, 6] - u_ref_hor[3, 6]));
    u_seq[3, 4] := LIMIT(u_min_lim[4], u_seq[3, 4] - (rMPC_StepSize * grad_u[3, 4]), u_max_lim[4]);
    grad_u[3, 5] := (B_mat[1, 5] * lambda_adj[4, 1]) + (B_mat[2, 5] * lambda_adj[4, 2]) + (B_mat[3, 5] * lambda_adj[4, 3]) + (B_mat[4, 5] * lambda_adj[4, 4]) + (B_mat[5, 5] * lambda_adj[4, 5]) + (B_mat[6, 5] * lambda_adj[4, 6]) + (B_mat[7, 5] * lambda_adj[4, 7]) + (B_mat[8, 5] * lambda_adj[4, 8]) + (R_mpc[5, 1] * (u_seq[3, 1] - u_ref_hor[3, 1])) + (R_mpc[5, 2] * (u_seq[3, 2] - u_ref_hor[3, 2])) + (R_mpc[5, 3] * (u_seq[3, 3] - u_ref_hor[3, 3])) + (R_mpc[5, 4] * (u_seq[3, 4] - u_ref_hor[3, 4])) + (R_mpc[5, 5] * (u_seq[3, 5] - u_ref_hor[3, 5])) + (R_mpc[5, 6] * (u_seq[3, 6] - u_ref_hor[3, 6]));
    u_seq[3, 5] := LIMIT(u_min_lim[5], u_seq[3, 5] - (rMPC_StepSize * grad_u[3, 5]), u_max_lim[5]);
    grad_u[3, 6] := (B_mat[1, 6] * lambda_adj[4, 1]) + (B_mat[2, 6] * lambda_adj[4, 2]) + (B_mat[3, 6] * lambda_adj[4, 3]) + (B_mat[4, 6] * lambda_adj[4, 4]) + (B_mat[5, 6] * lambda_adj[4, 5]) + (B_mat[6, 6] * lambda_adj[4, 6]) + (B_mat[7, 6] * lambda_adj[4, 7]) + (B_mat[8, 6] * lambda_adj[4, 8]) + (R_mpc[6, 1] * (u_seq[3, 1] - u_ref_hor[3, 1])) + (R_mpc[6, 2] * (u_seq[3, 2] - u_ref_hor[3, 2])) + (R_mpc[6, 3] * (u_seq[3, 3] - u_ref_hor[3, 3])) + (R_mpc[6, 4] * (u_seq[3, 4] - u_ref_hor[3, 4])) + (R_mpc[6, 5] * (u_seq[3, 5] - u_ref_hor[3, 5])) + (R_mpc[6, 6] * (u_seq[3, 6] - u_ref_hor[3, 6]));
    u_seq[3, 6] := LIMIT(u_min_lim[6], u_seq[3, 6] - (rMPC_StepSize * grad_u[3, 6]), u_max_lim[6]);
    lambda_adj[2, 1] := (Q_mpc[1, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[1, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[1, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[1, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[1, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[1, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[1, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[1, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 1] * lambda_adj[3, 1]) + (A_mat[2, 1] * lambda_adj[3, 2]) + (A_mat[3, 1] * lambda_adj[3, 3]) + (A_mat[4, 1] * lambda_adj[3, 4]) + (A_mat[5, 1] * lambda_adj[3, 5]) + (A_mat[6, 1] * lambda_adj[3, 6]) + (A_mat[7, 1] * lambda_adj[3, 7]) + (A_mat[8, 1] * lambda_adj[3, 8]);
    lambda_adj[2, 2] := (Q_mpc[2, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[2, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[2, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[2, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[2, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[2, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[2, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[2, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 2] * lambda_adj[3, 1]) + (A_mat[2, 2] * lambda_adj[3, 2]) + (A_mat[3, 2] * lambda_adj[3, 3]) + (A_mat[4, 2] * lambda_adj[3, 4]) + (A_mat[5, 2] * lambda_adj[3, 5]) + (A_mat[6, 2] * lambda_adj[3, 6]) + (A_mat[7, 2] * lambda_adj[3, 7]) + (A_mat[8, 2] * lambda_adj[3, 8]);
    lambda_adj[2, 3] := (Q_mpc[3, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[3, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[3, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[3, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[3, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[3, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[3, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[3, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 3] * lambda_adj[3, 1]) + (A_mat[2, 3] * lambda_adj[3, 2]) + (A_mat[3, 3] * lambda_adj[3, 3]) + (A_mat[4, 3] * lambda_adj[3, 4]) + (A_mat[5, 3] * lambda_adj[3, 5]) + (A_mat[6, 3] * lambda_adj[3, 6]) + (A_mat[7, 3] * lambda_adj[3, 7]) + (A_mat[8, 3] * lambda_adj[3, 8]);
    lambda_adj[2, 4] := (Q_mpc[4, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[4, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[4, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[4, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[4, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[4, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[4, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[4, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 4] * lambda_adj[3, 1]) + (A_mat[2, 4] * lambda_adj[3, 2]) + (A_mat[3, 4] * lambda_adj[3, 3]) + (A_mat[4, 4] * lambda_adj[3, 4]) + (A_mat[5, 4] * lambda_adj[3, 5]) + (A_mat[6, 4] * lambda_adj[3, 6]) + (A_mat[7, 4] * lambda_adj[3, 7]) + (A_mat[8, 4] * lambda_adj[3, 8]);
    lambda_adj[2, 5] := (Q_mpc[5, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[5, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[5, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[5, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[5, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[5, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[5, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[5, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 5] * lambda_adj[3, 1]) + (A_mat[2, 5] * lambda_adj[3, 2]) + (A_mat[3, 5] * lambda_adj[3, 3]) + (A_mat[4, 5] * lambda_adj[3, 4]) + (A_mat[5, 5] * lambda_adj[3, 5]) + (A_mat[6, 5] * lambda_adj[3, 6]) + (A_mat[7, 5] * lambda_adj[3, 7]) + (A_mat[8, 5] * lambda_adj[3, 8]);
    lambda_adj[2, 6] := (Q_mpc[6, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[6, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[6, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[6, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[6, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[6, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[6, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[6, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 6] * lambda_adj[3, 1]) + (A_mat[2, 6] * lambda_adj[3, 2]) + (A_mat[3, 6] * lambda_adj[3, 3]) + (A_mat[4, 6] * lambda_adj[3, 4]) + (A_mat[5, 6] * lambda_adj[3, 5]) + (A_mat[6, 6] * lambda_adj[3, 6]) + (A_mat[7, 6] * lambda_adj[3, 7]) + (A_mat[8, 6] * lambda_adj[3, 8]);
    lambda_adj[2, 7] := (Q_mpc[7, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[7, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[7, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[7, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[7, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[7, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[7, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[7, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 7] * lambda_adj[3, 1]) + (A_mat[2, 7] * lambda_adj[3, 2]) + (A_mat[3, 7] * lambda_adj[3, 3]) + (A_mat[4, 7] * lambda_adj[3, 4]) + (A_mat[5, 7] * lambda_adj[3, 5]) + (A_mat[6, 7] * lambda_adj[3, 6]) + (A_mat[7, 7] * lambda_adj[3, 7]) + (A_mat[8, 7] * lambda_adj[3, 8]);
    lambda_adj[2, 8] := (Q_mpc[8, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[8, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[8, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[8, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[8, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[8, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[8, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[8, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 8] * lambda_adj[3, 1]) + (A_mat[2, 8] * lambda_adj[3, 2]) + (A_mat[3, 8] * lambda_adj[3, 3]) + (A_mat[4, 8] * lambda_adj[3, 4]) + (A_mat[5, 8] * lambda_adj[3, 5]) + (A_mat[6, 8] * lambda_adj[3, 6]) + (A_mat[7, 8] * lambda_adj[3, 7]) + (A_mat[8, 8] * lambda_adj[3, 8]);
    grad_u[2, 1] := (B_mat[1, 1] * lambda_adj[3, 1]) + (B_mat[2, 1] * lambda_adj[3, 2]) + (B_mat[3, 1] * lambda_adj[3, 3]) + (B_mat[4, 1] * lambda_adj[3, 4]) + (B_mat[5, 1] * lambda_adj[3, 5]) + (B_mat[6, 1] * lambda_adj[3, 6]) + (B_mat[7, 1] * lambda_adj[3, 7]) + (B_mat[8, 1] * lambda_adj[3, 8]) + (R_mpc[1, 1] * (u_seq[2, 1] - u_ref_hor[2, 1])) + (R_mpc[1, 2] * (u_seq[2, 2] - u_ref_hor[2, 2])) + (R_mpc[1, 3] * (u_seq[2, 3] - u_ref_hor[2, 3])) + (R_mpc[1, 4] * (u_seq[2, 4] - u_ref_hor[2, 4])) + (R_mpc[1, 5] * (u_seq[2, 5] - u_ref_hor[2, 5])) + (R_mpc[1, 6] * (u_seq[2, 6] - u_ref_hor[2, 6]));
    u_seq[2, 1] := LIMIT(u_min_lim[1], u_seq[2, 1] - (rMPC_StepSize * grad_u[2, 1]), u_max_lim[1]);
    grad_u[2, 2] := (B_mat[1, 2] * lambda_adj[3, 1]) + (B_mat[2, 2] * lambda_adj[3, 2]) + (B_mat[3, 2] * lambda_adj[3, 3]) + (B_mat[4, 2] * lambda_adj[3, 4]) + (B_mat[5, 2] * lambda_adj[3, 5]) + (B_mat[6, 2] * lambda_adj[3, 6]) + (B_mat[7, 2] * lambda_adj[3, 7]) + (B_mat[8, 2] * lambda_adj[3, 8]) + (R_mpc[2, 1] * (u_seq[2, 1] - u_ref_hor[2, 1])) + (R_mpc[2, 2] * (u_seq[2, 2] - u_ref_hor[2, 2])) + (R_mpc[2, 3] * (u_seq[2, 3] - u_ref_hor[2, 3])) + (R_mpc[2, 4] * (u_seq[2, 4] - u_ref_hor[2, 4])) + (R_mpc[2, 5] * (u_seq[2, 5] - u_ref_hor[2, 5])) + (R_mpc[2, 6] * (u_seq[2, 6] - u_ref_hor[2, 6]));
    u_seq[2, 2] := LIMIT(u_min_lim[2], u_seq[2, 2] - (rMPC_StepSize * grad_u[2, 2]), u_max_lim[2]);
    grad_u[2, 3] := (B_mat[1, 3] * lambda_adj[3, 1]) + (B_mat[2, 3] * lambda_adj[3, 2]) + (B_mat[3, 3] * lambda_adj[3, 3]) + (B_mat[4, 3] * lambda_adj[3, 4]) + (B_mat[5, 3] * lambda_adj[3, 5]) + (B_mat[6, 3] * lambda_adj[3, 6]) + (B_mat[7, 3] * lambda_adj[3, 7]) + (B_mat[8, 3] * lambda_adj[3, 8]) + (R_mpc[3, 1] * (u_seq[2, 1] - u_ref_hor[2, 1])) + (R_mpc[3, 2] * (u_seq[2, 2] - u_ref_hor[2, 2])) + (R_mpc[3, 3] * (u_seq[2, 3] - u_ref_hor[2, 3])) + (R_mpc[3, 4] * (u_seq[2, 4] - u_ref_hor[2, 4])) + (R_mpc[3, 5] * (u_seq[2, 5] - u_ref_hor[2, 5])) + (R_mpc[3, 6] * (u_seq[2, 6] - u_ref_hor[2, 6]));
    u_seq[2, 3] := LIMIT(u_min_lim[3], u_seq[2, 3] - (rMPC_StepSize * grad_u[2, 3]), u_max_lim[3]);
    grad_u[2, 4] := (B_mat[1, 4] * lambda_adj[3, 1]) + (B_mat[2, 4] * lambda_adj[3, 2]) + (B_mat[3, 4] * lambda_adj[3, 3]) + (B_mat[4, 4] * lambda_adj[3, 4]) + (B_mat[5, 4] * lambda_adj[3, 5]) + (B_mat[6, 4] * lambda_adj[3, 6]) + (B_mat[7, 4] * lambda_adj[3, 7]) + (B_mat[8, 4] * lambda_adj[3, 8]) + (R_mpc[4, 1] * (u_seq[2, 1] - u_ref_hor[2, 1])) + (R_mpc[4, 2] * (u_seq[2, 2] - u_ref_hor[2, 2])) + (R_mpc[4, 3] * (u_seq[2, 3] - u_ref_hor[2, 3])) + (R_mpc[4, 4] * (u_seq[2, 4] - u_ref_hor[2, 4])) + (R_mpc[4, 5] * (u_seq[2, 5] - u_ref_hor[2, 5])) + (R_mpc[4, 6] * (u_seq[2, 6] - u_ref_hor[2, 6]));
    u_seq[2, 4] := LIMIT(u_min_lim[4], u_seq[2, 4] - (rMPC_StepSize * grad_u[2, 4]), u_max_lim[4]);
    grad_u[2, 5] := (B_mat[1, 5] * lambda_adj[3, 1]) + (B_mat[2, 5] * lambda_adj[3, 2]) + (B_mat[3, 5] * lambda_adj[3, 3]) + (B_mat[4, 5] * lambda_adj[3, 4]) + (B_mat[5, 5] * lambda_adj[3, 5]) + (B_mat[6, 5] * lambda_adj[3, 6]) + (B_mat[7, 5] * lambda_adj[3, 7]) + (B_mat[8, 5] * lambda_adj[3, 8]) + (R_mpc[5, 1] * (u_seq[2, 1] - u_ref_hor[2, 1])) + (R_mpc[5, 2] * (u_seq[2, 2] - u_ref_hor[2, 2])) + (R_mpc[5, 3] * (u_seq[2, 3] - u_ref_hor[2, 3])) + (R_mpc[5, 4] * (u_seq[2, 4] - u_ref_hor[2, 4])) + (R_mpc[5, 5] * (u_seq[2, 5] - u_ref_hor[2, 5])) + (R_mpc[5, 6] * (u_seq[2, 6] - u_ref_hor[2, 6]));
    u_seq[2, 5] := LIMIT(u_min_lim[5], u_seq[2, 5] - (rMPC_StepSize * grad_u[2, 5]), u_max_lim[5]);
    grad_u[2, 6] := (B_mat[1, 6] * lambda_adj[3, 1]) + (B_mat[2, 6] * lambda_adj[3, 2]) + (B_mat[3, 6] * lambda_adj[3, 3]) + (B_mat[4, 6] * lambda_adj[3, 4]) + (B_mat[5, 6] * lambda_adj[3, 5]) + (B_mat[6, 6] * lambda_adj[3, 6]) + (B_mat[7, 6] * lambda_adj[3, 7]) + (B_mat[8, 6] * lambda_adj[3, 8]) + (R_mpc[6, 1] * (u_seq[2, 1] - u_ref_hor[2, 1])) + (R_mpc[6, 2] * (u_seq[2, 2] - u_ref_hor[2, 2])) + (R_mpc[6, 3] * (u_seq[2, 3] - u_ref_hor[2, 3])) + (R_mpc[6, 4] * (u_seq[2, 4] - u_ref_hor[2, 4])) + (R_mpc[6, 5] * (u_seq[2, 5] - u_ref_hor[2, 5])) + (R_mpc[6, 6] * (u_seq[2, 6] - u_ref_hor[2, 6]));
    u_seq[2, 6] := LIMIT(u_min_lim[6], u_seq[2, 6] - (rMPC_StepSize * grad_u[2, 6]), u_max_lim[6]);
    lambda_adj[1, 1] := (Q_mpc[1, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[1, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[1, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[1, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[1, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[1, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[1, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[1, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 1] * lambda_adj[2, 1]) + (A_mat[2, 1] * lambda_adj[2, 2]) + (A_mat[3, 1] * lambda_adj[2, 3]) + (A_mat[4, 1] * lambda_adj[2, 4]) + (A_mat[5, 1] * lambda_adj[2, 5]) + (A_mat[6, 1] * lambda_adj[2, 6]) + (A_mat[7, 1] * lambda_adj[2, 7]) + (A_mat[8, 1] * lambda_adj[2, 8]);
    lambda_adj[1, 2] := (Q_mpc[2, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[2, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[2, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[2, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[2, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[2, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[2, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[2, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 2] * lambda_adj[2, 1]) + (A_mat[2, 2] * lambda_adj[2, 2]) + (A_mat[3, 2] * lambda_adj[2, 3]) + (A_mat[4, 2] * lambda_adj[2, 4]) + (A_mat[5, 2] * lambda_adj[2, 5]) + (A_mat[6, 2] * lambda_adj[2, 6]) + (A_mat[7, 2] * lambda_adj[2, 7]) + (A_mat[8, 2] * lambda_adj[2, 8]);
    lambda_adj[1, 3] := (Q_mpc[3, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[3, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[3, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[3, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[3, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[3, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[3, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[3, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 3] * lambda_adj[2, 1]) + (A_mat[2, 3] * lambda_adj[2, 2]) + (A_mat[3, 3] * lambda_adj[2, 3]) + (A_mat[4, 3] * lambda_adj[2, 4]) + (A_mat[5, 3] * lambda_adj[2, 5]) + (A_mat[6, 3] * lambda_adj[2, 6]) + (A_mat[7, 3] * lambda_adj[2, 7]) + (A_mat[8, 3] * lambda_adj[2, 8]);
    lambda_adj[1, 4] := (Q_mpc[4, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[4, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[4, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[4, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[4, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[4, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[4, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[4, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 4] * lambda_adj[2, 1]) + (A_mat[2, 4] * lambda_adj[2, 2]) + (A_mat[3, 4] * lambda_adj[2, 3]) + (A_mat[4, 4] * lambda_adj[2, 4]) + (A_mat[5, 4] * lambda_adj[2, 5]) + (A_mat[6, 4] * lambda_adj[2, 6]) + (A_mat[7, 4] * lambda_adj[2, 7]) + (A_mat[8, 4] * lambda_adj[2, 8]);
    lambda_adj[1, 5] := (Q_mpc[5, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[5, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[5, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[5, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[5, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[5, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[5, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[5, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 5] * lambda_adj[2, 1]) + (A_mat[2, 5] * lambda_adj[2, 2]) + (A_mat[3, 5] * lambda_adj[2, 3]) + (A_mat[4, 5] * lambda_adj[2, 4]) + (A_mat[5, 5] * lambda_adj[2, 5]) + (A_mat[6, 5] * lambda_adj[2, 6]) + (A_mat[7, 5] * lambda_adj[2, 7]) + (A_mat[8, 5] * lambda_adj[2, 8]);
    lambda_adj[1, 6] := (Q_mpc[6, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[6, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[6, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[6, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[6, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[6, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[6, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[6, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 6] * lambda_adj[2, 1]) + (A_mat[2, 6] * lambda_adj[2, 2]) + (A_mat[3, 6] * lambda_adj[2, 3]) + (A_mat[4, 6] * lambda_adj[2, 4]) + (A_mat[5, 6] * lambda_adj[2, 5]) + (A_mat[6, 6] * lambda_adj[2, 6]) + (A_mat[7, 6] * lambda_adj[2, 7]) + (A_mat[8, 6] * lambda_adj[2, 8]);
    lambda_adj[1, 7] := (Q_mpc[7, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[7, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[7, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[7, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[7, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[7, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[7, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[7, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 7] * lambda_adj[2, 1]) + (A_mat[2, 7] * lambda_adj[2, 2]) + (A_mat[3, 7] * lambda_adj[2, 3]) + (A_mat[4, 7] * lambda_adj[2, 4]) + (A_mat[5, 7] * lambda_adj[2, 5]) + (A_mat[6, 7] * lambda_adj[2, 6]) + (A_mat[7, 7] * lambda_adj[2, 7]) + (A_mat[8, 7] * lambda_adj[2, 8]);
    lambda_adj[1, 8] := (Q_mpc[8, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[8, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[8, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[8, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[8, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[8, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[8, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[8, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 8] * lambda_adj[2, 1]) + (A_mat[2, 8] * lambda_adj[2, 2]) + (A_mat[3, 8] * lambda_adj[2, 3]) + (A_mat[4, 8] * lambda_adj[2, 4]) + (A_mat[5, 8] * lambda_adj[2, 5]) + (A_mat[6, 8] * lambda_adj[2, 6]) + (A_mat[7, 8] * lambda_adj[2, 7]) + (A_mat[8, 8] * lambda_adj[2, 8]);
    grad_u[1, 1] := (B_mat[1, 1] * lambda_adj[2, 1]) + (B_mat[2, 1] * lambda_adj[2, 2]) + (B_mat[3, 1] * lambda_adj[2, 3]) + (B_mat[4, 1] * lambda_adj[2, 4]) + (B_mat[5, 1] * lambda_adj[2, 5]) + (B_mat[6, 1] * lambda_adj[2, 6]) + (B_mat[7, 1] * lambda_adj[2, 7]) + (B_mat[8, 1] * lambda_adj[2, 8]) + (R_mpc[1, 1] * (u_seq[1, 1] - u_ref_hor[1, 1])) + (R_mpc[1, 2] * (u_seq[1, 2] - u_ref_hor[1, 2])) + (R_mpc[1, 3] * (u_seq[1, 3] - u_ref_hor[1, 3])) + (R_mpc[1, 4] * (u_seq[1, 4] - u_ref_hor[1, 4])) + (R_mpc[1, 5] * (u_seq[1, 5] - u_ref_hor[1, 5])) + (R_mpc[1, 6] * (u_seq[1, 6] - u_ref_hor[1, 6]));
    u_seq[1, 1] := LIMIT(u_min_lim[1], u_seq[1, 1] - (rMPC_StepSize * grad_u[1, 1]), u_max_lim[1]);
    grad_u[1, 2] := (B_mat[1, 2] * lambda_adj[2, 1]) + (B_mat[2, 2] * lambda_adj[2, 2]) + (B_mat[3, 2] * lambda_adj[2, 3]) + (B_mat[4, 2] * lambda_adj[2, 4]) + (B_mat[5, 2] * lambda_adj[2, 5]) + (B_mat[6, 2] * lambda_adj[2, 6]) + (B_mat[7, 2] * lambda_adj[2, 7]) + (B_mat[8, 2] * lambda_adj[2, 8]) + (R_mpc[2, 1] * (u_seq[1, 1] - u_ref_hor[1, 1])) + (R_mpc[2, 2] * (u_seq[1, 2] - u_ref_hor[1, 2])) + (R_mpc[2, 3] * (u_seq[1, 3] - u_ref_hor[1, 3])) + (R_mpc[2, 4] * (u_seq[1, 4] - u_ref_hor[1, 4])) + (R_mpc[2, 5] * (u_seq[1, 5] - u_ref_hor[1, 5])) + (R_mpc[2, 6] * (u_seq[1, 6] - u_ref_hor[1, 6]));
    u_seq[1, 2] := LIMIT(u_min_lim[2], u_seq[1, 2] - (rMPC_StepSize * grad_u[1, 2]), u_max_lim[2]);
    grad_u[1, 3] := (B_mat[1, 3] * lambda_adj[2, 1]) + (B_mat[2, 3] * lambda_adj[2, 2]) + (B_mat[3, 3] * lambda_adj[2, 3]) + (B_mat[4, 3] * lambda_adj[2, 4]) + (B_mat[5, 3] * lambda_adj[2, 5]) + (B_mat[6, 3] * lambda_adj[2, 6]) + (B_mat[7, 3] * lambda_adj[2, 7]) + (B_mat[8, 3] * lambda_adj[2, 8]) + (R_mpc[3, 1] * (u_seq[1, 1] - u_ref_hor[1, 1])) + (R_mpc[3, 2] * (u_seq[1, 2] - u_ref_hor[1, 2])) + (R_mpc[3, 3] * (u_seq[1, 3] - u_ref_hor[1, 3])) + (R_mpc[3, 4] * (u_seq[1, 4] - u_ref_hor[1, 4])) + (R_mpc[3, 5] * (u_seq[1, 5] - u_ref_hor[1, 5])) + (R_mpc[3, 6] * (u_seq[1, 6] - u_ref_hor[1, 6]));
    u_seq[1, 3] := LIMIT(u_min_lim[3], u_seq[1, 3] - (rMPC_StepSize * grad_u[1, 3]), u_max_lim[3]);
    grad_u[1, 4] := (B_mat[1, 4] * lambda_adj[2, 1]) + (B_mat[2, 4] * lambda_adj[2, 2]) + (B_mat[3, 4] * lambda_adj[2, 3]) + (B_mat[4, 4] * lambda_adj[2, 4]) + (B_mat[5, 4] * lambda_adj[2, 5]) + (B_mat[6, 4] * lambda_adj[2, 6]) + (B_mat[7, 4] * lambda_adj[2, 7]) + (B_mat[8, 4] * lambda_adj[2, 8]) + (R_mpc[4, 1] * (u_seq[1, 1] - u_ref_hor[1, 1])) + (R_mpc[4, 2] * (u_seq[1, 2] - u_ref_hor[1, 2])) + (R_mpc[4, 3] * (u_seq[1, 3] - u_ref_hor[1, 3])) + (R_mpc[4, 4] * (u_seq[1, 4] - u_ref_hor[1, 4])) + (R_mpc[4, 5] * (u_seq[1, 5] - u_ref_hor[1, 5])) + (R_mpc[4, 6] * (u_seq[1, 6] - u_ref_hor[1, 6]));
    u_seq[1, 4] := LIMIT(u_min_lim[4], u_seq[1, 4] - (rMPC_StepSize * grad_u[1, 4]), u_max_lim[4]);
    grad_u[1, 5] := (B_mat[1, 5] * lambda_adj[2, 1]) + (B_mat[2, 5] * lambda_adj[2, 2]) + (B_mat[3, 5] * lambda_adj[2, 3]) + (B_mat[4, 5] * lambda_adj[2, 4]) + (B_mat[5, 5] * lambda_adj[2, 5]) + (B_mat[6, 5] * lambda_adj[2, 6]) + (B_mat[7, 5] * lambda_adj[2, 7]) + (B_mat[8, 5] * lambda_adj[2, 8]) + (R_mpc[5, 1] * (u_seq[1, 1] - u_ref_hor[1, 1])) + (R_mpc[5, 2] * (u_seq[1, 2] - u_ref_hor[1, 2])) + (R_mpc[5, 3] * (u_seq[1, 3] - u_ref_hor[1, 3])) + (R_mpc[5, 4] * (u_seq[1, 4] - u_ref_hor[1, 4])) + (R_mpc[5, 5] * (u_seq[1, 5] - u_ref_hor[1, 5])) + (R_mpc[5, 6] * (u_seq[1, 6] - u_ref_hor[1, 6]));
    u_seq[1, 5] := LIMIT(u_min_lim[5], u_seq[1, 5] - (rMPC_StepSize * grad_u[1, 5]), u_max_lim[5]);
    grad_u[1, 6] := (B_mat[1, 6] * lambda_adj[2, 1]) + (B_mat[2, 6] * lambda_adj[2, 2]) + (B_mat[3, 6] * lambda_adj[2, 3]) + (B_mat[4, 6] * lambda_adj[2, 4]) + (B_mat[5, 6] * lambda_adj[2, 5]) + (B_mat[6, 6] * lambda_adj[2, 6]) + (B_mat[7, 6] * lambda_adj[2, 7]) + (B_mat[8, 6] * lambda_adj[2, 8]) + (R_mpc[6, 1] * (u_seq[1, 1] - u_ref_hor[1, 1])) + (R_mpc[6, 2] * (u_seq[1, 2] - u_ref_hor[1, 2])) + (R_mpc[6, 3] * (u_seq[1, 3] - u_ref_hor[1, 3])) + (R_mpc[6, 4] * (u_seq[1, 4] - u_ref_hor[1, 4])) + (R_mpc[6, 5] * (u_seq[1, 5] - u_ref_hor[1, 5])) + (R_mpc[6, 6] * (u_seq[1, 6] - u_ref_hor[1, 6]));
    u_seq[1, 6] := LIMIT(u_min_lim[6], u_seq[1, 6] - (rMPC_StepSize * grad_u[1, 6]), u_max_lim[6]);
    lambda_adj[0, 1] := (Q_mpc[1, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[1, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[1, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[1, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[1, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[1, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[1, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[1, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 1] * lambda_adj[1, 1]) + (A_mat[2, 1] * lambda_adj[1, 2]) + (A_mat[3, 1] * lambda_adj[1, 3]) + (A_mat[4, 1] * lambda_adj[1, 4]) + (A_mat[5, 1] * lambda_adj[1, 5]) + (A_mat[6, 1] * lambda_adj[1, 6]) + (A_mat[7, 1] * lambda_adj[1, 7]) + (A_mat[8, 1] * lambda_adj[1, 8]);
    lambda_adj[0, 2] := (Q_mpc[2, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[2, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[2, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[2, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[2, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[2, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[2, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[2, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 2] * lambda_adj[1, 1]) + (A_mat[2, 2] * lambda_adj[1, 2]) + (A_mat[3, 2] * lambda_adj[1, 3]) + (A_mat[4, 2] * lambda_adj[1, 4]) + (A_mat[5, 2] * lambda_adj[1, 5]) + (A_mat[6, 2] * lambda_adj[1, 6]) + (A_mat[7, 2] * lambda_adj[1, 7]) + (A_mat[8, 2] * lambda_adj[1, 8]);
    lambda_adj[0, 3] := (Q_mpc[3, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[3, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[3, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[3, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[3, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[3, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[3, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[3, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 3] * lambda_adj[1, 1]) + (A_mat[2, 3] * lambda_adj[1, 2]) + (A_mat[3, 3] * lambda_adj[1, 3]) + (A_mat[4, 3] * lambda_adj[1, 4]) + (A_mat[5, 3] * lambda_adj[1, 5]) + (A_mat[6, 3] * lambda_adj[1, 6]) + (A_mat[7, 3] * lambda_adj[1, 7]) + (A_mat[8, 3] * lambda_adj[1, 8]);
    lambda_adj[0, 4] := (Q_mpc[4, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[4, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[4, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[4, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[4, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[4, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[4, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[4, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 4] * lambda_adj[1, 1]) + (A_mat[2, 4] * lambda_adj[1, 2]) + (A_mat[3, 4] * lambda_adj[1, 3]) + (A_mat[4, 4] * lambda_adj[1, 4]) + (A_mat[5, 4] * lambda_adj[1, 5]) + (A_mat[6, 4] * lambda_adj[1, 6]) + (A_mat[7, 4] * lambda_adj[1, 7]) + (A_mat[8, 4] * lambda_adj[1, 8]);
    lambda_adj[0, 5] := (Q_mpc[5, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[5, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[5, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[5, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[5, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[5, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[5, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[5, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 5] * lambda_adj[1, 1]) + (A_mat[2, 5] * lambda_adj[1, 2]) + (A_mat[3, 5] * lambda_adj[1, 3]) + (A_mat[4, 5] * lambda_adj[1, 4]) + (A_mat[5, 5] * lambda_adj[1, 5]) + (A_mat[6, 5] * lambda_adj[1, 6]) + (A_mat[7, 5] * lambda_adj[1, 7]) + (A_mat[8, 5] * lambda_adj[1, 8]);
    lambda_adj[0, 6] := (Q_mpc[6, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[6, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[6, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[6, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[6, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[6, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[6, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[6, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 6] * lambda_adj[1, 1]) + (A_mat[2, 6] * lambda_adj[1, 2]) + (A_mat[3, 6] * lambda_adj[1, 3]) + (A_mat[4, 6] * lambda_adj[1, 4]) + (A_mat[5, 6] * lambda_adj[1, 5]) + (A_mat[6, 6] * lambda_adj[1, 6]) + (A_mat[7, 6] * lambda_adj[1, 7]) + (A_mat[8, 6] * lambda_adj[1, 8]);
    lambda_adj[0, 7] := (Q_mpc[7, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[7, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[7, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[7, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[7, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[7, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[7, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[7, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 7] * lambda_adj[1, 1]) + (A_mat[2, 7] * lambda_adj[1, 2]) + (A_mat[3, 7] * lambda_adj[1, 3]) + (A_mat[4, 7] * lambda_adj[1, 4]) + (A_mat[5, 7] * lambda_adj[1, 5]) + (A_mat[6, 7] * lambda_adj[1, 6]) + (A_mat[7, 7] * lambda_adj[1, 7]) + (A_mat[8, 7] * lambda_adj[1, 8]);
    lambda_adj[0, 8] := (Q_mpc[8, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[8, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[8, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[8, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[8, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[8, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[8, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[8, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 8] * lambda_adj[1, 1]) + (A_mat[2, 8] * lambda_adj[1, 2]) + (A_mat[3, 8] * lambda_adj[1, 3]) + (A_mat[4, 8] * lambda_adj[1, 4]) + (A_mat[5, 8] * lambda_adj[1, 5]) + (A_mat[6, 8] * lambda_adj[1, 6]) + (A_mat[7, 8] * lambda_adj[1, 7]) + (A_mat[8, 8] * lambda_adj[1, 8]);
    grad_u[0, 1] := (B_mat[1, 1] * lambda_adj[1, 1]) + (B_mat[2, 1] * lambda_adj[1, 2]) + (B_mat[3, 1] * lambda_adj[1, 3]) + (B_mat[4, 1] * lambda_adj[1, 4]) + (B_mat[5, 1] * lambda_adj[1, 5]) + (B_mat[6, 1] * lambda_adj[1, 6]) + (B_mat[7, 1] * lambda_adj[1, 7]) + (B_mat[8, 1] * lambda_adj[1, 8]) + (R_mpc[1, 1] * (u_seq[0, 1] - u_ref_hor[0, 1])) + (R_mpc[1, 2] * (u_seq[0, 2] - u_ref_hor[0, 2])) + (R_mpc[1, 3] * (u_seq[0, 3] - u_ref_hor[0, 3])) + (R_mpc[1, 4] * (u_seq[0, 4] - u_ref_hor[0, 4])) + (R_mpc[1, 5] * (u_seq[0, 5] - u_ref_hor[0, 5])) + (R_mpc[1, 6] * (u_seq[0, 6] - u_ref_hor[0, 6]));
    u_seq[0, 1] := LIMIT(u_min_lim[1], u_seq[0, 1] - (rMPC_StepSize * grad_u[0, 1]), u_max_lim[1]);
    grad_u[0, 2] := (B_mat[1, 2] * lambda_adj[1, 1]) + (B_mat[2, 2] * lambda_adj[1, 2]) + (B_mat[3, 2] * lambda_adj[1, 3]) + (B_mat[4, 2] * lambda_adj[1, 4]) + (B_mat[5, 2] * lambda_adj[1, 5]) + (B_mat[6, 2] * lambda_adj[1, 6]) + (B_mat[7, 2] * lambda_adj[1, 7]) + (B_mat[8, 2] * lambda_adj[1, 8]) + (R_mpc[2, 1] * (u_seq[0, 1] - u_ref_hor[0, 1])) + (R_mpc[2, 2] * (u_seq[0, 2] - u_ref_hor[0, 2])) + (R_mpc[2, 3] * (u_seq[0, 3] - u_ref_hor[0, 3])) + (R_mpc[2, 4] * (u_seq[0, 4] - u_ref_hor[0, 4])) + (R_mpc[2, 5] * (u_seq[0, 5] - u_ref_hor[0, 5])) + (R_mpc[2, 6] * (u_seq[0, 6] - u_ref_hor[0, 6]));
    u_seq[0, 2] := LIMIT(u_min_lim[2], u_seq[0, 2] - (rMPC_StepSize * grad_u[0, 2]), u_max_lim[2]);
    grad_u[0, 3] := (B_mat[1, 3] * lambda_adj[1, 1]) + (B_mat[2, 3] * lambda_adj[1, 2]) + (B_mat[3, 3] * lambda_adj[1, 3]) + (B_mat[4, 3] * lambda_adj[1, 4]) + (B_mat[5, 3] * lambda_adj[1, 5]) + (B_mat[6, 3] * lambda_adj[1, 6]) + (B_mat[7, 3] * lambda_adj[1, 7]) + (B_mat[8, 3] * lambda_adj[1, 8]) + (R_mpc[3, 1] * (u_seq[0, 1] - u_ref_hor[0, 1])) + (R_mpc[3, 2] * (u_seq[0, 2] - u_ref_hor[0, 2])) + (R_mpc[3, 3] * (u_seq[0, 3] - u_ref_hor[0, 3])) + (R_mpc[3, 4] * (u_seq[0, 4] - u_ref_hor[0, 4])) + (R_mpc[3, 5] * (u_seq[0, 5] - u_ref_hor[0, 5])) + (R_mpc[3, 6] * (u_seq[0, 6] - u_ref_hor[0, 6]));
    u_seq[0, 3] := LIMIT(u_min_lim[3], u_seq[0, 3] - (rMPC_StepSize * grad_u[0, 3]), u_max_lim[3]);
    grad_u[0, 4] := (B_mat[1, 4] * lambda_adj[1, 1]) + (B_mat[2, 4] * lambda_adj[1, 2]) + (B_mat[3, 4] * lambda_adj[1, 3]) + (B_mat[4, 4] * lambda_adj[1, 4]) + (B_mat[5, 4] * lambda_adj[1, 5]) + (B_mat[6, 4] * lambda_adj[1, 6]) + (B_mat[7, 4] * lambda_adj[1, 7]) + (B_mat[8, 4] * lambda_adj[1, 8]) + (R_mpc[4, 1] * (u_seq[0, 1] - u_ref_hor[0, 1])) + (R_mpc[4, 2] * (u_seq[0, 2] - u_ref_hor[0, 2])) + (R_mpc[4, 3] * (u_seq[0, 3] - u_ref_hor[0, 3])) + (R_mpc[4, 4] * (u_seq[0, 4] - u_ref_hor[0, 4])) + (R_mpc[4, 5] * (u_seq[0, 5] - u_ref_hor[0, 5])) + (R_mpc[4, 6] * (u_seq[0, 6] - u_ref_hor[0, 6]));
    u_seq[0, 4] := LIMIT(u_min_lim[4], u_seq[0, 4] - (rMPC_StepSize * grad_u[0, 4]), u_max_lim[4]);
    grad_u[0, 5] := (B_mat[1, 5] * lambda_adj[1, 1]) + (B_mat[2, 5] * lambda_adj[1, 2]) + (B_mat[3, 5] * lambda_adj[1, 3]) + (B_mat[4, 5] * lambda_adj[1, 4]) + (B_mat[5, 5] * lambda_adj[1, 5]) + (B_mat[6, 5] * lambda_adj[1, 6]) + (B_mat[7, 5] * lambda_adj[1, 7]) + (B_mat[8, 5] * lambda_adj[1, 8]) + (R_mpc[5, 1] * (u_seq[0, 1] - u_ref_hor[0, 1])) + (R_mpc[5, 2] * (u_seq[0, 2] - u_ref_hor[0, 2])) + (R_mpc[5, 3] * (u_seq[0, 3] - u_ref_hor[0, 3])) + (R_mpc[5, 4] * (u_seq[0, 4] - u_ref_hor[0, 4])) + (R_mpc[5, 5] * (u_seq[0, 5] - u_ref_hor[0, 5])) + (R_mpc[5, 6] * (u_seq[0, 6] - u_ref_hor[0, 6]));
    u_seq[0, 5] := LIMIT(u_min_lim[5], u_seq[0, 5] - (rMPC_StepSize * grad_u[0, 5]), u_max_lim[5]);
    grad_u[0, 6] := (B_mat[1, 6] * lambda_adj[1, 1]) + (B_mat[2, 6] * lambda_adj[1, 2]) + (B_mat[3, 6] * lambda_adj[1, 3]) + (B_mat[4, 6] * lambda_adj[1, 4]) + (B_mat[5, 6] * lambda_adj[1, 5]) + (B_mat[6, 6] * lambda_adj[1, 6]) + (B_mat[7, 6] * lambda_adj[1, 7]) + (B_mat[8, 6] * lambda_adj[1, 8]) + (R_mpc[6, 1] * (u_seq[0, 1] - u_ref_hor[0, 1])) + (R_mpc[6, 2] * (u_seq[0, 2] - u_ref_hor[0, 2])) + (R_mpc[6, 3] * (u_seq[0, 3] - u_ref_hor[0, 3])) + (R_mpc[6, 4] * (u_seq[0, 4] - u_ref_hor[0, 4])) + (R_mpc[6, 5] * (u_seq[0, 5] - u_ref_hor[0, 5])) + (R_mpc[6, 6] * (u_seq[0, 6] - u_ref_hor[0, 6]));
    u_seq[0, 6] := LIMIT(u_min_lim[6], u_seq[0, 6] - (rMPC_StepSize * grad_u[0, 6]), u_max_lim[6]);

    (* === Pass 2: Forward Re-Evaluation After Gradient Step & Horizon Slew Projection === *)
    x_horizon[1, 1] := (A_mat[1, 1] * x_horizon[0, 1]) + (A_mat[1, 2] * x_horizon[0, 2]) + (A_mat[1, 3] * x_horizon[0, 3]) + (A_mat[1, 4] * x_horizon[0, 4]) + (A_mat[1, 5] * x_horizon[0, 5]) + (A_mat[1, 6] * x_horizon[0, 6]) + (A_mat[1, 7] * x_horizon[0, 7]) + (A_mat[1, 8] * x_horizon[0, 8]) + (B_mat[1, 1] * u_seq[0, 1]) + (B_mat[1, 2] * u_seq[0, 2]) + (B_mat[1, 3] * u_seq[0, 3]) + (B_mat[1, 4] * u_seq[0, 4]) + (B_mat[1, 5] * u_seq[0, 5]) + (B_mat[1, 6] * u_seq[0, 6]);
    x_horizon[1, 2] := (A_mat[2, 1] * x_horizon[0, 1]) + (A_mat[2, 2] * x_horizon[0, 2]) + (A_mat[2, 3] * x_horizon[0, 3]) + (A_mat[2, 4] * x_horizon[0, 4]) + (A_mat[2, 5] * x_horizon[0, 5]) + (A_mat[2, 6] * x_horizon[0, 6]) + (A_mat[2, 7] * x_horizon[0, 7]) + (A_mat[2, 8] * x_horizon[0, 8]) + (B_mat[2, 1] * u_seq[0, 1]) + (B_mat[2, 2] * u_seq[0, 2]) + (B_mat[2, 3] * u_seq[0, 3]) + (B_mat[2, 4] * u_seq[0, 4]) + (B_mat[2, 5] * u_seq[0, 5]) + (B_mat[2, 6] * u_seq[0, 6]);
    x_horizon[1, 3] := (A_mat[3, 1] * x_horizon[0, 1]) + (A_mat[3, 2] * x_horizon[0, 2]) + (A_mat[3, 3] * x_horizon[0, 3]) + (A_mat[3, 4] * x_horizon[0, 4]) + (A_mat[3, 5] * x_horizon[0, 5]) + (A_mat[3, 6] * x_horizon[0, 6]) + (A_mat[3, 7] * x_horizon[0, 7]) + (A_mat[3, 8] * x_horizon[0, 8]) + (B_mat[3, 1] * u_seq[0, 1]) + (B_mat[3, 2] * u_seq[0, 2]) + (B_mat[3, 3] * u_seq[0, 3]) + (B_mat[3, 4] * u_seq[0, 4]) + (B_mat[3, 5] * u_seq[0, 5]) + (B_mat[3, 6] * u_seq[0, 6]);
    x_horizon[1, 4] := (A_mat[4, 1] * x_horizon[0, 1]) + (A_mat[4, 2] * x_horizon[0, 2]) + (A_mat[4, 3] * x_horizon[0, 3]) + (A_mat[4, 4] * x_horizon[0, 4]) + (A_mat[4, 5] * x_horizon[0, 5]) + (A_mat[4, 6] * x_horizon[0, 6]) + (A_mat[4, 7] * x_horizon[0, 7]) + (A_mat[4, 8] * x_horizon[0, 8]) + (B_mat[4, 1] * u_seq[0, 1]) + (B_mat[4, 2] * u_seq[0, 2]) + (B_mat[4, 3] * u_seq[0, 3]) + (B_mat[4, 4] * u_seq[0, 4]) + (B_mat[4, 5] * u_seq[0, 5]) + (B_mat[4, 6] * u_seq[0, 6]);
    x_horizon[1, 5] := (A_mat[5, 1] * x_horizon[0, 1]) + (A_mat[5, 2] * x_horizon[0, 2]) + (A_mat[5, 3] * x_horizon[0, 3]) + (A_mat[5, 4] * x_horizon[0, 4]) + (A_mat[5, 5] * x_horizon[0, 5]) + (A_mat[5, 6] * x_horizon[0, 6]) + (A_mat[5, 7] * x_horizon[0, 7]) + (A_mat[5, 8] * x_horizon[0, 8]) + (B_mat[5, 1] * u_seq[0, 1]) + (B_mat[5, 2] * u_seq[0, 2]) + (B_mat[5, 3] * u_seq[0, 3]) + (B_mat[5, 4] * u_seq[0, 4]) + (B_mat[5, 5] * u_seq[0, 5]) + (B_mat[5, 6] * u_seq[0, 6]);
    x_horizon[1, 6] := (A_mat[6, 1] * x_horizon[0, 1]) + (A_mat[6, 2] * x_horizon[0, 2]) + (A_mat[6, 3] * x_horizon[0, 3]) + (A_mat[6, 4] * x_horizon[0, 4]) + (A_mat[6, 5] * x_horizon[0, 5]) + (A_mat[6, 6] * x_horizon[0, 6]) + (A_mat[6, 7] * x_horizon[0, 7]) + (A_mat[6, 8] * x_horizon[0, 8]) + (B_mat[6, 1] * u_seq[0, 1]) + (B_mat[6, 2] * u_seq[0, 2]) + (B_mat[6, 3] * u_seq[0, 3]) + (B_mat[6, 4] * u_seq[0, 4]) + (B_mat[6, 5] * u_seq[0, 5]) + (B_mat[6, 6] * u_seq[0, 6]);
    x_horizon[1, 7] := (A_mat[7, 1] * x_horizon[0, 1]) + (A_mat[7, 2] * x_horizon[0, 2]) + (A_mat[7, 3] * x_horizon[0, 3]) + (A_mat[7, 4] * x_horizon[0, 4]) + (A_mat[7, 5] * x_horizon[0, 5]) + (A_mat[7, 6] * x_horizon[0, 6]) + (A_mat[7, 7] * x_horizon[0, 7]) + (A_mat[7, 8] * x_horizon[0, 8]) + (B_mat[7, 1] * u_seq[0, 1]) + (B_mat[7, 2] * u_seq[0, 2]) + (B_mat[7, 3] * u_seq[0, 3]) + (B_mat[7, 4] * u_seq[0, 4]) + (B_mat[7, 5] * u_seq[0, 5]) + (B_mat[7, 6] * u_seq[0, 6]);
    x_horizon[1, 8] := (A_mat[8, 1] * x_horizon[0, 1]) + (A_mat[8, 2] * x_horizon[0, 2]) + (A_mat[8, 3] * x_horizon[0, 3]) + (A_mat[8, 4] * x_horizon[0, 4]) + (A_mat[8, 5] * x_horizon[0, 5]) + (A_mat[8, 6] * x_horizon[0, 6]) + (A_mat[8, 7] * x_horizon[0, 7]) + (A_mat[8, 8] * x_horizon[0, 8]) + (B_mat[8, 1] * u_seq[0, 1]) + (B_mat[8, 2] * u_seq[0, 2]) + (B_mat[8, 3] * u_seq[0, 3]) + (B_mat[8, 4] * u_seq[0, 4]) + (B_mat[8, 5] * u_seq[0, 5]) + (B_mat[8, 6] * u_seq[0, 6]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[1, 1] - u_seq[0, 1], du_slew_lim[1]);
    u_seq[1, 1] := LIMIT(u_min_lim[1], u_seq[0, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[1, 2] - u_seq[0, 2], du_slew_lim[2]);
    u_seq[1, 2] := LIMIT(u_min_lim[2], u_seq[0, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[1, 3] - u_seq[0, 3], du_slew_lim[3]);
    u_seq[1, 3] := LIMIT(u_min_lim[3], u_seq[0, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[1, 4] - u_seq[0, 4], du_slew_lim[4]);
    u_seq[1, 4] := LIMIT(u_min_lim[4], u_seq[0, 4] + rTempA, u_max_lim[4]);
    rTempA := LIMIT(-du_slew_lim[5], u_seq[1, 5] - u_seq[0, 5], du_slew_lim[5]);
    u_seq[1, 5] := LIMIT(u_min_lim[5], u_seq[0, 5] + rTempA, u_max_lim[5]);
    rTempA := LIMIT(-du_slew_lim[6], u_seq[1, 6] - u_seq[0, 6], du_slew_lim[6]);
    u_seq[1, 6] := LIMIT(u_min_lim[6], u_seq[0, 6] + rTempA, u_max_lim[6]);
    x_horizon[2, 1] := (A_mat[1, 1] * x_horizon[1, 1]) + (A_mat[1, 2] * x_horizon[1, 2]) + (A_mat[1, 3] * x_horizon[1, 3]) + (A_mat[1, 4] * x_horizon[1, 4]) + (A_mat[1, 5] * x_horizon[1, 5]) + (A_mat[1, 6] * x_horizon[1, 6]) + (A_mat[1, 7] * x_horizon[1, 7]) + (A_mat[1, 8] * x_horizon[1, 8]) + (B_mat[1, 1] * u_seq[1, 1]) + (B_mat[1, 2] * u_seq[1, 2]) + (B_mat[1, 3] * u_seq[1, 3]) + (B_mat[1, 4] * u_seq[1, 4]) + (B_mat[1, 5] * u_seq[1, 5]) + (B_mat[1, 6] * u_seq[1, 6]);
    x_horizon[2, 2] := (A_mat[2, 1] * x_horizon[1, 1]) + (A_mat[2, 2] * x_horizon[1, 2]) + (A_mat[2, 3] * x_horizon[1, 3]) + (A_mat[2, 4] * x_horizon[1, 4]) + (A_mat[2, 5] * x_horizon[1, 5]) + (A_mat[2, 6] * x_horizon[1, 6]) + (A_mat[2, 7] * x_horizon[1, 7]) + (A_mat[2, 8] * x_horizon[1, 8]) + (B_mat[2, 1] * u_seq[1, 1]) + (B_mat[2, 2] * u_seq[1, 2]) + (B_mat[2, 3] * u_seq[1, 3]) + (B_mat[2, 4] * u_seq[1, 4]) + (B_mat[2, 5] * u_seq[1, 5]) + (B_mat[2, 6] * u_seq[1, 6]);
    x_horizon[2, 3] := (A_mat[3, 1] * x_horizon[1, 1]) + (A_mat[3, 2] * x_horizon[1, 2]) + (A_mat[3, 3] * x_horizon[1, 3]) + (A_mat[3, 4] * x_horizon[1, 4]) + (A_mat[3, 5] * x_horizon[1, 5]) + (A_mat[3, 6] * x_horizon[1, 6]) + (A_mat[3, 7] * x_horizon[1, 7]) + (A_mat[3, 8] * x_horizon[1, 8]) + (B_mat[3, 1] * u_seq[1, 1]) + (B_mat[3, 2] * u_seq[1, 2]) + (B_mat[3, 3] * u_seq[1, 3]) + (B_mat[3, 4] * u_seq[1, 4]) + (B_mat[3, 5] * u_seq[1, 5]) + (B_mat[3, 6] * u_seq[1, 6]);
    x_horizon[2, 4] := (A_mat[4, 1] * x_horizon[1, 1]) + (A_mat[4, 2] * x_horizon[1, 2]) + (A_mat[4, 3] * x_horizon[1, 3]) + (A_mat[4, 4] * x_horizon[1, 4]) + (A_mat[4, 5] * x_horizon[1, 5]) + (A_mat[4, 6] * x_horizon[1, 6]) + (A_mat[4, 7] * x_horizon[1, 7]) + (A_mat[4, 8] * x_horizon[1, 8]) + (B_mat[4, 1] * u_seq[1, 1]) + (B_mat[4, 2] * u_seq[1, 2]) + (B_mat[4, 3] * u_seq[1, 3]) + (B_mat[4, 4] * u_seq[1, 4]) + (B_mat[4, 5] * u_seq[1, 5]) + (B_mat[4, 6] * u_seq[1, 6]);
    x_horizon[2, 5] := (A_mat[5, 1] * x_horizon[1, 1]) + (A_mat[5, 2] * x_horizon[1, 2]) + (A_mat[5, 3] * x_horizon[1, 3]) + (A_mat[5, 4] * x_horizon[1, 4]) + (A_mat[5, 5] * x_horizon[1, 5]) + (A_mat[5, 6] * x_horizon[1, 6]) + (A_mat[5, 7] * x_horizon[1, 7]) + (A_mat[5, 8] * x_horizon[1, 8]) + (B_mat[5, 1] * u_seq[1, 1]) + (B_mat[5, 2] * u_seq[1, 2]) + (B_mat[5, 3] * u_seq[1, 3]) + (B_mat[5, 4] * u_seq[1, 4]) + (B_mat[5, 5] * u_seq[1, 5]) + (B_mat[5, 6] * u_seq[1, 6]);
    x_horizon[2, 6] := (A_mat[6, 1] * x_horizon[1, 1]) + (A_mat[6, 2] * x_horizon[1, 2]) + (A_mat[6, 3] * x_horizon[1, 3]) + (A_mat[6, 4] * x_horizon[1, 4]) + (A_mat[6, 5] * x_horizon[1, 5]) + (A_mat[6, 6] * x_horizon[1, 6]) + (A_mat[6, 7] * x_horizon[1, 7]) + (A_mat[6, 8] * x_horizon[1, 8]) + (B_mat[6, 1] * u_seq[1, 1]) + (B_mat[6, 2] * u_seq[1, 2]) + (B_mat[6, 3] * u_seq[1, 3]) + (B_mat[6, 4] * u_seq[1, 4]) + (B_mat[6, 5] * u_seq[1, 5]) + (B_mat[6, 6] * u_seq[1, 6]);
    x_horizon[2, 7] := (A_mat[7, 1] * x_horizon[1, 1]) + (A_mat[7, 2] * x_horizon[1, 2]) + (A_mat[7, 3] * x_horizon[1, 3]) + (A_mat[7, 4] * x_horizon[1, 4]) + (A_mat[7, 5] * x_horizon[1, 5]) + (A_mat[7, 6] * x_horizon[1, 6]) + (A_mat[7, 7] * x_horizon[1, 7]) + (A_mat[7, 8] * x_horizon[1, 8]) + (B_mat[7, 1] * u_seq[1, 1]) + (B_mat[7, 2] * u_seq[1, 2]) + (B_mat[7, 3] * u_seq[1, 3]) + (B_mat[7, 4] * u_seq[1, 4]) + (B_mat[7, 5] * u_seq[1, 5]) + (B_mat[7, 6] * u_seq[1, 6]);
    x_horizon[2, 8] := (A_mat[8, 1] * x_horizon[1, 1]) + (A_mat[8, 2] * x_horizon[1, 2]) + (A_mat[8, 3] * x_horizon[1, 3]) + (A_mat[8, 4] * x_horizon[1, 4]) + (A_mat[8, 5] * x_horizon[1, 5]) + (A_mat[8, 6] * x_horizon[1, 6]) + (A_mat[8, 7] * x_horizon[1, 7]) + (A_mat[8, 8] * x_horizon[1, 8]) + (B_mat[8, 1] * u_seq[1, 1]) + (B_mat[8, 2] * u_seq[1, 2]) + (B_mat[8, 3] * u_seq[1, 3]) + (B_mat[8, 4] * u_seq[1, 4]) + (B_mat[8, 5] * u_seq[1, 5]) + (B_mat[8, 6] * u_seq[1, 6]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[2, 1] - u_seq[1, 1], du_slew_lim[1]);
    u_seq[2, 1] := LIMIT(u_min_lim[1], u_seq[1, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[2, 2] - u_seq[1, 2], du_slew_lim[2]);
    u_seq[2, 2] := LIMIT(u_min_lim[2], u_seq[1, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[2, 3] - u_seq[1, 3], du_slew_lim[3]);
    u_seq[2, 3] := LIMIT(u_min_lim[3], u_seq[1, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[2, 4] - u_seq[1, 4], du_slew_lim[4]);
    u_seq[2, 4] := LIMIT(u_min_lim[4], u_seq[1, 4] + rTempA, u_max_lim[4]);
    rTempA := LIMIT(-du_slew_lim[5], u_seq[2, 5] - u_seq[1, 5], du_slew_lim[5]);
    u_seq[2, 5] := LIMIT(u_min_lim[5], u_seq[1, 5] + rTempA, u_max_lim[5]);
    rTempA := LIMIT(-du_slew_lim[6], u_seq[2, 6] - u_seq[1, 6], du_slew_lim[6]);
    u_seq[2, 6] := LIMIT(u_min_lim[6], u_seq[1, 6] + rTempA, u_max_lim[6]);
    x_horizon[3, 1] := (A_mat[1, 1] * x_horizon[2, 1]) + (A_mat[1, 2] * x_horizon[2, 2]) + (A_mat[1, 3] * x_horizon[2, 3]) + (A_mat[1, 4] * x_horizon[2, 4]) + (A_mat[1, 5] * x_horizon[2, 5]) + (A_mat[1, 6] * x_horizon[2, 6]) + (A_mat[1, 7] * x_horizon[2, 7]) + (A_mat[1, 8] * x_horizon[2, 8]) + (B_mat[1, 1] * u_seq[2, 1]) + (B_mat[1, 2] * u_seq[2, 2]) + (B_mat[1, 3] * u_seq[2, 3]) + (B_mat[1, 4] * u_seq[2, 4]) + (B_mat[1, 5] * u_seq[2, 5]) + (B_mat[1, 6] * u_seq[2, 6]);
    x_horizon[3, 2] := (A_mat[2, 1] * x_horizon[2, 1]) + (A_mat[2, 2] * x_horizon[2, 2]) + (A_mat[2, 3] * x_horizon[2, 3]) + (A_mat[2, 4] * x_horizon[2, 4]) + (A_mat[2, 5] * x_horizon[2, 5]) + (A_mat[2, 6] * x_horizon[2, 6]) + (A_mat[2, 7] * x_horizon[2, 7]) + (A_mat[2, 8] * x_horizon[2, 8]) + (B_mat[2, 1] * u_seq[2, 1]) + (B_mat[2, 2] * u_seq[2, 2]) + (B_mat[2, 3] * u_seq[2, 3]) + (B_mat[2, 4] * u_seq[2, 4]) + (B_mat[2, 5] * u_seq[2, 5]) + (B_mat[2, 6] * u_seq[2, 6]);
    x_horizon[3, 3] := (A_mat[3, 1] * x_horizon[2, 1]) + (A_mat[3, 2] * x_horizon[2, 2]) + (A_mat[3, 3] * x_horizon[2, 3]) + (A_mat[3, 4] * x_horizon[2, 4]) + (A_mat[3, 5] * x_horizon[2, 5]) + (A_mat[3, 6] * x_horizon[2, 6]) + (A_mat[3, 7] * x_horizon[2, 7]) + (A_mat[3, 8] * x_horizon[2, 8]) + (B_mat[3, 1] * u_seq[2, 1]) + (B_mat[3, 2] * u_seq[2, 2]) + (B_mat[3, 3] * u_seq[2, 3]) + (B_mat[3, 4] * u_seq[2, 4]) + (B_mat[3, 5] * u_seq[2, 5]) + (B_mat[3, 6] * u_seq[2, 6]);
    x_horizon[3, 4] := (A_mat[4, 1] * x_horizon[2, 1]) + (A_mat[4, 2] * x_horizon[2, 2]) + (A_mat[4, 3] * x_horizon[2, 3]) + (A_mat[4, 4] * x_horizon[2, 4]) + (A_mat[4, 5] * x_horizon[2, 5]) + (A_mat[4, 6] * x_horizon[2, 6]) + (A_mat[4, 7] * x_horizon[2, 7]) + (A_mat[4, 8] * x_horizon[2, 8]) + (B_mat[4, 1] * u_seq[2, 1]) + (B_mat[4, 2] * u_seq[2, 2]) + (B_mat[4, 3] * u_seq[2, 3]) + (B_mat[4, 4] * u_seq[2, 4]) + (B_mat[4, 5] * u_seq[2, 5]) + (B_mat[4, 6] * u_seq[2, 6]);
    x_horizon[3, 5] := (A_mat[5, 1] * x_horizon[2, 1]) + (A_mat[5, 2] * x_horizon[2, 2]) + (A_mat[5, 3] * x_horizon[2, 3]) + (A_mat[5, 4] * x_horizon[2, 4]) + (A_mat[5, 5] * x_horizon[2, 5]) + (A_mat[5, 6] * x_horizon[2, 6]) + (A_mat[5, 7] * x_horizon[2, 7]) + (A_mat[5, 8] * x_horizon[2, 8]) + (B_mat[5, 1] * u_seq[2, 1]) + (B_mat[5, 2] * u_seq[2, 2]) + (B_mat[5, 3] * u_seq[2, 3]) + (B_mat[5, 4] * u_seq[2, 4]) + (B_mat[5, 5] * u_seq[2, 5]) + (B_mat[5, 6] * u_seq[2, 6]);
    x_horizon[3, 6] := (A_mat[6, 1] * x_horizon[2, 1]) + (A_mat[6, 2] * x_horizon[2, 2]) + (A_mat[6, 3] * x_horizon[2, 3]) + (A_mat[6, 4] * x_horizon[2, 4]) + (A_mat[6, 5] * x_horizon[2, 5]) + (A_mat[6, 6] * x_horizon[2, 6]) + (A_mat[6, 7] * x_horizon[2, 7]) + (A_mat[6, 8] * x_horizon[2, 8]) + (B_mat[6, 1] * u_seq[2, 1]) + (B_mat[6, 2] * u_seq[2, 2]) + (B_mat[6, 3] * u_seq[2, 3]) + (B_mat[6, 4] * u_seq[2, 4]) + (B_mat[6, 5] * u_seq[2, 5]) + (B_mat[6, 6] * u_seq[2, 6]);
    x_horizon[3, 7] := (A_mat[7, 1] * x_horizon[2, 1]) + (A_mat[7, 2] * x_horizon[2, 2]) + (A_mat[7, 3] * x_horizon[2, 3]) + (A_mat[7, 4] * x_horizon[2, 4]) + (A_mat[7, 5] * x_horizon[2, 5]) + (A_mat[7, 6] * x_horizon[2, 6]) + (A_mat[7, 7] * x_horizon[2, 7]) + (A_mat[7, 8] * x_horizon[2, 8]) + (B_mat[7, 1] * u_seq[2, 1]) + (B_mat[7, 2] * u_seq[2, 2]) + (B_mat[7, 3] * u_seq[2, 3]) + (B_mat[7, 4] * u_seq[2, 4]) + (B_mat[7, 5] * u_seq[2, 5]) + (B_mat[7, 6] * u_seq[2, 6]);
    x_horizon[3, 8] := (A_mat[8, 1] * x_horizon[2, 1]) + (A_mat[8, 2] * x_horizon[2, 2]) + (A_mat[8, 3] * x_horizon[2, 3]) + (A_mat[8, 4] * x_horizon[2, 4]) + (A_mat[8, 5] * x_horizon[2, 5]) + (A_mat[8, 6] * x_horizon[2, 6]) + (A_mat[8, 7] * x_horizon[2, 7]) + (A_mat[8, 8] * x_horizon[2, 8]) + (B_mat[8, 1] * u_seq[2, 1]) + (B_mat[8, 2] * u_seq[2, 2]) + (B_mat[8, 3] * u_seq[2, 3]) + (B_mat[8, 4] * u_seq[2, 4]) + (B_mat[8, 5] * u_seq[2, 5]) + (B_mat[8, 6] * u_seq[2, 6]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[3, 1] - u_seq[2, 1], du_slew_lim[1]);
    u_seq[3, 1] := LIMIT(u_min_lim[1], u_seq[2, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[3, 2] - u_seq[2, 2], du_slew_lim[2]);
    u_seq[3, 2] := LIMIT(u_min_lim[2], u_seq[2, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[3, 3] - u_seq[2, 3], du_slew_lim[3]);
    u_seq[3, 3] := LIMIT(u_min_lim[3], u_seq[2, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[3, 4] - u_seq[2, 4], du_slew_lim[4]);
    u_seq[3, 4] := LIMIT(u_min_lim[4], u_seq[2, 4] + rTempA, u_max_lim[4]);
    rTempA := LIMIT(-du_slew_lim[5], u_seq[3, 5] - u_seq[2, 5], du_slew_lim[5]);
    u_seq[3, 5] := LIMIT(u_min_lim[5], u_seq[2, 5] + rTempA, u_max_lim[5]);
    rTempA := LIMIT(-du_slew_lim[6], u_seq[3, 6] - u_seq[2, 6], du_slew_lim[6]);
    u_seq[3, 6] := LIMIT(u_min_lim[6], u_seq[2, 6] + rTempA, u_max_lim[6]);
    x_horizon[4, 1] := (A_mat[1, 1] * x_horizon[3, 1]) + (A_mat[1, 2] * x_horizon[3, 2]) + (A_mat[1, 3] * x_horizon[3, 3]) + (A_mat[1, 4] * x_horizon[3, 4]) + (A_mat[1, 5] * x_horizon[3, 5]) + (A_mat[1, 6] * x_horizon[3, 6]) + (A_mat[1, 7] * x_horizon[3, 7]) + (A_mat[1, 8] * x_horizon[3, 8]) + (B_mat[1, 1] * u_seq[3, 1]) + (B_mat[1, 2] * u_seq[3, 2]) + (B_mat[1, 3] * u_seq[3, 3]) + (B_mat[1, 4] * u_seq[3, 4]) + (B_mat[1, 5] * u_seq[3, 5]) + (B_mat[1, 6] * u_seq[3, 6]);
    x_horizon[4, 2] := (A_mat[2, 1] * x_horizon[3, 1]) + (A_mat[2, 2] * x_horizon[3, 2]) + (A_mat[2, 3] * x_horizon[3, 3]) + (A_mat[2, 4] * x_horizon[3, 4]) + (A_mat[2, 5] * x_horizon[3, 5]) + (A_mat[2, 6] * x_horizon[3, 6]) + (A_mat[2, 7] * x_horizon[3, 7]) + (A_mat[2, 8] * x_horizon[3, 8]) + (B_mat[2, 1] * u_seq[3, 1]) + (B_mat[2, 2] * u_seq[3, 2]) + (B_mat[2, 3] * u_seq[3, 3]) + (B_mat[2, 4] * u_seq[3, 4]) + (B_mat[2, 5] * u_seq[3, 5]) + (B_mat[2, 6] * u_seq[3, 6]);
    x_horizon[4, 3] := (A_mat[3, 1] * x_horizon[3, 1]) + (A_mat[3, 2] * x_horizon[3, 2]) + (A_mat[3, 3] * x_horizon[3, 3]) + (A_mat[3, 4] * x_horizon[3, 4]) + (A_mat[3, 5] * x_horizon[3, 5]) + (A_mat[3, 6] * x_horizon[3, 6]) + (A_mat[3, 7] * x_horizon[3, 7]) + (A_mat[3, 8] * x_horizon[3, 8]) + (B_mat[3, 1] * u_seq[3, 1]) + (B_mat[3, 2] * u_seq[3, 2]) + (B_mat[3, 3] * u_seq[3, 3]) + (B_mat[3, 4] * u_seq[3, 4]) + (B_mat[3, 5] * u_seq[3, 5]) + (B_mat[3, 6] * u_seq[3, 6]);
    x_horizon[4, 4] := (A_mat[4, 1] * x_horizon[3, 1]) + (A_mat[4, 2] * x_horizon[3, 2]) + (A_mat[4, 3] * x_horizon[3, 3]) + (A_mat[4, 4] * x_horizon[3, 4]) + (A_mat[4, 5] * x_horizon[3, 5]) + (A_mat[4, 6] * x_horizon[3, 6]) + (A_mat[4, 7] * x_horizon[3, 7]) + (A_mat[4, 8] * x_horizon[3, 8]) + (B_mat[4, 1] * u_seq[3, 1]) + (B_mat[4, 2] * u_seq[3, 2]) + (B_mat[4, 3] * u_seq[3, 3]) + (B_mat[4, 4] * u_seq[3, 4]) + (B_mat[4, 5] * u_seq[3, 5]) + (B_mat[4, 6] * u_seq[3, 6]);
    x_horizon[4, 5] := (A_mat[5, 1] * x_horizon[3, 1]) + (A_mat[5, 2] * x_horizon[3, 2]) + (A_mat[5, 3] * x_horizon[3, 3]) + (A_mat[5, 4] * x_horizon[3, 4]) + (A_mat[5, 5] * x_horizon[3, 5]) + (A_mat[5, 6] * x_horizon[3, 6]) + (A_mat[5, 7] * x_horizon[3, 7]) + (A_mat[5, 8] * x_horizon[3, 8]) + (B_mat[5, 1] * u_seq[3, 1]) + (B_mat[5, 2] * u_seq[3, 2]) + (B_mat[5, 3] * u_seq[3, 3]) + (B_mat[5, 4] * u_seq[3, 4]) + (B_mat[5, 5] * u_seq[3, 5]) + (B_mat[5, 6] * u_seq[3, 6]);
    x_horizon[4, 6] := (A_mat[6, 1] * x_horizon[3, 1]) + (A_mat[6, 2] * x_horizon[3, 2]) + (A_mat[6, 3] * x_horizon[3, 3]) + (A_mat[6, 4] * x_horizon[3, 4]) + (A_mat[6, 5] * x_horizon[3, 5]) + (A_mat[6, 6] * x_horizon[3, 6]) + (A_mat[6, 7] * x_horizon[3, 7]) + (A_mat[6, 8] * x_horizon[3, 8]) + (B_mat[6, 1] * u_seq[3, 1]) + (B_mat[6, 2] * u_seq[3, 2]) + (B_mat[6, 3] * u_seq[3, 3]) + (B_mat[6, 4] * u_seq[3, 4]) + (B_mat[6, 5] * u_seq[3, 5]) + (B_mat[6, 6] * u_seq[3, 6]);
    x_horizon[4, 7] := (A_mat[7, 1] * x_horizon[3, 1]) + (A_mat[7, 2] * x_horizon[3, 2]) + (A_mat[7, 3] * x_horizon[3, 3]) + (A_mat[7, 4] * x_horizon[3, 4]) + (A_mat[7, 5] * x_horizon[3, 5]) + (A_mat[7, 6] * x_horizon[3, 6]) + (A_mat[7, 7] * x_horizon[3, 7]) + (A_mat[7, 8] * x_horizon[3, 8]) + (B_mat[7, 1] * u_seq[3, 1]) + (B_mat[7, 2] * u_seq[3, 2]) + (B_mat[7, 3] * u_seq[3, 3]) + (B_mat[7, 4] * u_seq[3, 4]) + (B_mat[7, 5] * u_seq[3, 5]) + (B_mat[7, 6] * u_seq[3, 6]);
    x_horizon[4, 8] := (A_mat[8, 1] * x_horizon[3, 1]) + (A_mat[8, 2] * x_horizon[3, 2]) + (A_mat[8, 3] * x_horizon[3, 3]) + (A_mat[8, 4] * x_horizon[3, 4]) + (A_mat[8, 5] * x_horizon[3, 5]) + (A_mat[8, 6] * x_horizon[3, 6]) + (A_mat[8, 7] * x_horizon[3, 7]) + (A_mat[8, 8] * x_horizon[3, 8]) + (B_mat[8, 1] * u_seq[3, 1]) + (B_mat[8, 2] * u_seq[3, 2]) + (B_mat[8, 3] * u_seq[3, 3]) + (B_mat[8, 4] * u_seq[3, 4]) + (B_mat[8, 5] * u_seq[3, 5]) + (B_mat[8, 6] * u_seq[3, 6]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[4, 1] - u_seq[3, 1], du_slew_lim[1]);
    u_seq[4, 1] := LIMIT(u_min_lim[1], u_seq[3, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[4, 2] - u_seq[3, 2], du_slew_lim[2]);
    u_seq[4, 2] := LIMIT(u_min_lim[2], u_seq[3, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[4, 3] - u_seq[3, 3], du_slew_lim[3]);
    u_seq[4, 3] := LIMIT(u_min_lim[3], u_seq[3, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[4, 4] - u_seq[3, 4], du_slew_lim[4]);
    u_seq[4, 4] := LIMIT(u_min_lim[4], u_seq[3, 4] + rTempA, u_max_lim[4]);
    rTempA := LIMIT(-du_slew_lim[5], u_seq[4, 5] - u_seq[3, 5], du_slew_lim[5]);
    u_seq[4, 5] := LIMIT(u_min_lim[5], u_seq[3, 5] + rTempA, u_max_lim[5]);
    rTempA := LIMIT(-du_slew_lim[6], u_seq[4, 6] - u_seq[3, 6], du_slew_lim[6]);
    u_seq[4, 6] := LIMIT(u_min_lim[6], u_seq[3, 6] + rTempA, u_max_lim[6]);
    x_horizon[5, 1] := (A_mat[1, 1] * x_horizon[4, 1]) + (A_mat[1, 2] * x_horizon[4, 2]) + (A_mat[1, 3] * x_horizon[4, 3]) + (A_mat[1, 4] * x_horizon[4, 4]) + (A_mat[1, 5] * x_horizon[4, 5]) + (A_mat[1, 6] * x_horizon[4, 6]) + (A_mat[1, 7] * x_horizon[4, 7]) + (A_mat[1, 8] * x_horizon[4, 8]) + (B_mat[1, 1] * u_seq[4, 1]) + (B_mat[1, 2] * u_seq[4, 2]) + (B_mat[1, 3] * u_seq[4, 3]) + (B_mat[1, 4] * u_seq[4, 4]) + (B_mat[1, 5] * u_seq[4, 5]) + (B_mat[1, 6] * u_seq[4, 6]);
    x_horizon[5, 2] := (A_mat[2, 1] * x_horizon[4, 1]) + (A_mat[2, 2] * x_horizon[4, 2]) + (A_mat[2, 3] * x_horizon[4, 3]) + (A_mat[2, 4] * x_horizon[4, 4]) + (A_mat[2, 5] * x_horizon[4, 5]) + (A_mat[2, 6] * x_horizon[4, 6]) + (A_mat[2, 7] * x_horizon[4, 7]) + (A_mat[2, 8] * x_horizon[4, 8]) + (B_mat[2, 1] * u_seq[4, 1]) + (B_mat[2, 2] * u_seq[4, 2]) + (B_mat[2, 3] * u_seq[4, 3]) + (B_mat[2, 4] * u_seq[4, 4]) + (B_mat[2, 5] * u_seq[4, 5]) + (B_mat[2, 6] * u_seq[4, 6]);
    x_horizon[5, 3] := (A_mat[3, 1] * x_horizon[4, 1]) + (A_mat[3, 2] * x_horizon[4, 2]) + (A_mat[3, 3] * x_horizon[4, 3]) + (A_mat[3, 4] * x_horizon[4, 4]) + (A_mat[3, 5] * x_horizon[4, 5]) + (A_mat[3, 6] * x_horizon[4, 6]) + (A_mat[3, 7] * x_horizon[4, 7]) + (A_mat[3, 8] * x_horizon[4, 8]) + (B_mat[3, 1] * u_seq[4, 1]) + (B_mat[3, 2] * u_seq[4, 2]) + (B_mat[3, 3] * u_seq[4, 3]) + (B_mat[3, 4] * u_seq[4, 4]) + (B_mat[3, 5] * u_seq[4, 5]) + (B_mat[3, 6] * u_seq[4, 6]);
    x_horizon[5, 4] := (A_mat[4, 1] * x_horizon[4, 1]) + (A_mat[4, 2] * x_horizon[4, 2]) + (A_mat[4, 3] * x_horizon[4, 3]) + (A_mat[4, 4] * x_horizon[4, 4]) + (A_mat[4, 5] * x_horizon[4, 5]) + (A_mat[4, 6] * x_horizon[4, 6]) + (A_mat[4, 7] * x_horizon[4, 7]) + (A_mat[4, 8] * x_horizon[4, 8]) + (B_mat[4, 1] * u_seq[4, 1]) + (B_mat[4, 2] * u_seq[4, 2]) + (B_mat[4, 3] * u_seq[4, 3]) + (B_mat[4, 4] * u_seq[4, 4]) + (B_mat[4, 5] * u_seq[4, 5]) + (B_mat[4, 6] * u_seq[4, 6]);
    x_horizon[5, 5] := (A_mat[5, 1] * x_horizon[4, 1]) + (A_mat[5, 2] * x_horizon[4, 2]) + (A_mat[5, 3] * x_horizon[4, 3]) + (A_mat[5, 4] * x_horizon[4, 4]) + (A_mat[5, 5] * x_horizon[4, 5]) + (A_mat[5, 6] * x_horizon[4, 6]) + (A_mat[5, 7] * x_horizon[4, 7]) + (A_mat[5, 8] * x_horizon[4, 8]) + (B_mat[5, 1] * u_seq[4, 1]) + (B_mat[5, 2] * u_seq[4, 2]) + (B_mat[5, 3] * u_seq[4, 3]) + (B_mat[5, 4] * u_seq[4, 4]) + (B_mat[5, 5] * u_seq[4, 5]) + (B_mat[5, 6] * u_seq[4, 6]);
    x_horizon[5, 6] := (A_mat[6, 1] * x_horizon[4, 1]) + (A_mat[6, 2] * x_horizon[4, 2]) + (A_mat[6, 3] * x_horizon[4, 3]) + (A_mat[6, 4] * x_horizon[4, 4]) + (A_mat[6, 5] * x_horizon[4, 5]) + (A_mat[6, 6] * x_horizon[4, 6]) + (A_mat[6, 7] * x_horizon[4, 7]) + (A_mat[6, 8] * x_horizon[4, 8]) + (B_mat[6, 1] * u_seq[4, 1]) + (B_mat[6, 2] * u_seq[4, 2]) + (B_mat[6, 3] * u_seq[4, 3]) + (B_mat[6, 4] * u_seq[4, 4]) + (B_mat[6, 5] * u_seq[4, 5]) + (B_mat[6, 6] * u_seq[4, 6]);
    x_horizon[5, 7] := (A_mat[7, 1] * x_horizon[4, 1]) + (A_mat[7, 2] * x_horizon[4, 2]) + (A_mat[7, 3] * x_horizon[4, 3]) + (A_mat[7, 4] * x_horizon[4, 4]) + (A_mat[7, 5] * x_horizon[4, 5]) + (A_mat[7, 6] * x_horizon[4, 6]) + (A_mat[7, 7] * x_horizon[4, 7]) + (A_mat[7, 8] * x_horizon[4, 8]) + (B_mat[7, 1] * u_seq[4, 1]) + (B_mat[7, 2] * u_seq[4, 2]) + (B_mat[7, 3] * u_seq[4, 3]) + (B_mat[7, 4] * u_seq[4, 4]) + (B_mat[7, 5] * u_seq[4, 5]) + (B_mat[7, 6] * u_seq[4, 6]);
    x_horizon[5, 8] := (A_mat[8, 1] * x_horizon[4, 1]) + (A_mat[8, 2] * x_horizon[4, 2]) + (A_mat[8, 3] * x_horizon[4, 3]) + (A_mat[8, 4] * x_horizon[4, 4]) + (A_mat[8, 5] * x_horizon[4, 5]) + (A_mat[8, 6] * x_horizon[4, 6]) + (A_mat[8, 7] * x_horizon[4, 7]) + (A_mat[8, 8] * x_horizon[4, 8]) + (B_mat[8, 1] * u_seq[4, 1]) + (B_mat[8, 2] * u_seq[4, 2]) + (B_mat[8, 3] * u_seq[4, 3]) + (B_mat[8, 4] * u_seq[4, 4]) + (B_mat[8, 5] * u_seq[4, 5]) + (B_mat[8, 6] * u_seq[4, 6]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[5, 1] - u_seq[4, 1], du_slew_lim[1]);
    u_seq[5, 1] := LIMIT(u_min_lim[1], u_seq[4, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[5, 2] - u_seq[4, 2], du_slew_lim[2]);
    u_seq[5, 2] := LIMIT(u_min_lim[2], u_seq[4, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[5, 3] - u_seq[4, 3], du_slew_lim[3]);
    u_seq[5, 3] := LIMIT(u_min_lim[3], u_seq[4, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[5, 4] - u_seq[4, 4], du_slew_lim[4]);
    u_seq[5, 4] := LIMIT(u_min_lim[4], u_seq[4, 4] + rTempA, u_max_lim[4]);
    rTempA := LIMIT(-du_slew_lim[5], u_seq[5, 5] - u_seq[4, 5], du_slew_lim[5]);
    u_seq[5, 5] := LIMIT(u_min_lim[5], u_seq[4, 5] + rTempA, u_max_lim[5]);
    rTempA := LIMIT(-du_slew_lim[6], u_seq[5, 6] - u_seq[4, 6], du_slew_lim[6]);
    u_seq[5, 6] := LIMIT(u_min_lim[6], u_seq[4, 6] + rTempA, u_max_lim[6]);
    x_horizon[6, 1] := (A_mat[1, 1] * x_horizon[5, 1]) + (A_mat[1, 2] * x_horizon[5, 2]) + (A_mat[1, 3] * x_horizon[5, 3]) + (A_mat[1, 4] * x_horizon[5, 4]) + (A_mat[1, 5] * x_horizon[5, 5]) + (A_mat[1, 6] * x_horizon[5, 6]) + (A_mat[1, 7] * x_horizon[5, 7]) + (A_mat[1, 8] * x_horizon[5, 8]) + (B_mat[1, 1] * u_seq[5, 1]) + (B_mat[1, 2] * u_seq[5, 2]) + (B_mat[1, 3] * u_seq[5, 3]) + (B_mat[1, 4] * u_seq[5, 4]) + (B_mat[1, 5] * u_seq[5, 5]) + (B_mat[1, 6] * u_seq[5, 6]);
    x_horizon[6, 2] := (A_mat[2, 1] * x_horizon[5, 1]) + (A_mat[2, 2] * x_horizon[5, 2]) + (A_mat[2, 3] * x_horizon[5, 3]) + (A_mat[2, 4] * x_horizon[5, 4]) + (A_mat[2, 5] * x_horizon[5, 5]) + (A_mat[2, 6] * x_horizon[5, 6]) + (A_mat[2, 7] * x_horizon[5, 7]) + (A_mat[2, 8] * x_horizon[5, 8]) + (B_mat[2, 1] * u_seq[5, 1]) + (B_mat[2, 2] * u_seq[5, 2]) + (B_mat[2, 3] * u_seq[5, 3]) + (B_mat[2, 4] * u_seq[5, 4]) + (B_mat[2, 5] * u_seq[5, 5]) + (B_mat[2, 6] * u_seq[5, 6]);
    x_horizon[6, 3] := (A_mat[3, 1] * x_horizon[5, 1]) + (A_mat[3, 2] * x_horizon[5, 2]) + (A_mat[3, 3] * x_horizon[5, 3]) + (A_mat[3, 4] * x_horizon[5, 4]) + (A_mat[3, 5] * x_horizon[5, 5]) + (A_mat[3, 6] * x_horizon[5, 6]) + (A_mat[3, 7] * x_horizon[5, 7]) + (A_mat[3, 8] * x_horizon[5, 8]) + (B_mat[3, 1] * u_seq[5, 1]) + (B_mat[3, 2] * u_seq[5, 2]) + (B_mat[3, 3] * u_seq[5, 3]) + (B_mat[3, 4] * u_seq[5, 4]) + (B_mat[3, 5] * u_seq[5, 5]) + (B_mat[3, 6] * u_seq[5, 6]);
    x_horizon[6, 4] := (A_mat[4, 1] * x_horizon[5, 1]) + (A_mat[4, 2] * x_horizon[5, 2]) + (A_mat[4, 3] * x_horizon[5, 3]) + (A_mat[4, 4] * x_horizon[5, 4]) + (A_mat[4, 5] * x_horizon[5, 5]) + (A_mat[4, 6] * x_horizon[5, 6]) + (A_mat[4, 7] * x_horizon[5, 7]) + (A_mat[4, 8] * x_horizon[5, 8]) + (B_mat[4, 1] * u_seq[5, 1]) + (B_mat[4, 2] * u_seq[5, 2]) + (B_mat[4, 3] * u_seq[5, 3]) + (B_mat[4, 4] * u_seq[5, 4]) + (B_mat[4, 5] * u_seq[5, 5]) + (B_mat[4, 6] * u_seq[5, 6]);
    x_horizon[6, 5] := (A_mat[5, 1] * x_horizon[5, 1]) + (A_mat[5, 2] * x_horizon[5, 2]) + (A_mat[5, 3] * x_horizon[5, 3]) + (A_mat[5, 4] * x_horizon[5, 4]) + (A_mat[5, 5] * x_horizon[5, 5]) + (A_mat[5, 6] * x_horizon[5, 6]) + (A_mat[5, 7] * x_horizon[5, 7]) + (A_mat[5, 8] * x_horizon[5, 8]) + (B_mat[5, 1] * u_seq[5, 1]) + (B_mat[5, 2] * u_seq[5, 2]) + (B_mat[5, 3] * u_seq[5, 3]) + (B_mat[5, 4] * u_seq[5, 4]) + (B_mat[5, 5] * u_seq[5, 5]) + (B_mat[5, 6] * u_seq[5, 6]);
    x_horizon[6, 6] := (A_mat[6, 1] * x_horizon[5, 1]) + (A_mat[6, 2] * x_horizon[5, 2]) + (A_mat[6, 3] * x_horizon[5, 3]) + (A_mat[6, 4] * x_horizon[5, 4]) + (A_mat[6, 5] * x_horizon[5, 5]) + (A_mat[6, 6] * x_horizon[5, 6]) + (A_mat[6, 7] * x_horizon[5, 7]) + (A_mat[6, 8] * x_horizon[5, 8]) + (B_mat[6, 1] * u_seq[5, 1]) + (B_mat[6, 2] * u_seq[5, 2]) + (B_mat[6, 3] * u_seq[5, 3]) + (B_mat[6, 4] * u_seq[5, 4]) + (B_mat[6, 5] * u_seq[5, 5]) + (B_mat[6, 6] * u_seq[5, 6]);
    x_horizon[6, 7] := (A_mat[7, 1] * x_horizon[5, 1]) + (A_mat[7, 2] * x_horizon[5, 2]) + (A_mat[7, 3] * x_horizon[5, 3]) + (A_mat[7, 4] * x_horizon[5, 4]) + (A_mat[7, 5] * x_horizon[5, 5]) + (A_mat[7, 6] * x_horizon[5, 6]) + (A_mat[7, 7] * x_horizon[5, 7]) + (A_mat[7, 8] * x_horizon[5, 8]) + (B_mat[7, 1] * u_seq[5, 1]) + (B_mat[7, 2] * u_seq[5, 2]) + (B_mat[7, 3] * u_seq[5, 3]) + (B_mat[7, 4] * u_seq[5, 4]) + (B_mat[7, 5] * u_seq[5, 5]) + (B_mat[7, 6] * u_seq[5, 6]);
    x_horizon[6, 8] := (A_mat[8, 1] * x_horizon[5, 1]) + (A_mat[8, 2] * x_horizon[5, 2]) + (A_mat[8, 3] * x_horizon[5, 3]) + (A_mat[8, 4] * x_horizon[5, 4]) + (A_mat[8, 5] * x_horizon[5, 5]) + (A_mat[8, 6] * x_horizon[5, 6]) + (A_mat[8, 7] * x_horizon[5, 7]) + (A_mat[8, 8] * x_horizon[5, 8]) + (B_mat[8, 1] * u_seq[5, 1]) + (B_mat[8, 2] * u_seq[5, 2]) + (B_mat[8, 3] * u_seq[5, 3]) + (B_mat[8, 4] * u_seq[5, 4]) + (B_mat[8, 5] * u_seq[5, 5]) + (B_mat[8, 6] * u_seq[5, 6]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[6, 1] - u_seq[5, 1], du_slew_lim[1]);
    u_seq[6, 1] := LIMIT(u_min_lim[1], u_seq[5, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[6, 2] - u_seq[5, 2], du_slew_lim[2]);
    u_seq[6, 2] := LIMIT(u_min_lim[2], u_seq[5, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[6, 3] - u_seq[5, 3], du_slew_lim[3]);
    u_seq[6, 3] := LIMIT(u_min_lim[3], u_seq[5, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[6, 4] - u_seq[5, 4], du_slew_lim[4]);
    u_seq[6, 4] := LIMIT(u_min_lim[4], u_seq[5, 4] + rTempA, u_max_lim[4]);
    rTempA := LIMIT(-du_slew_lim[5], u_seq[6, 5] - u_seq[5, 5], du_slew_lim[5]);
    u_seq[6, 5] := LIMIT(u_min_lim[5], u_seq[5, 5] + rTempA, u_max_lim[5]);
    rTempA := LIMIT(-du_slew_lim[6], u_seq[6, 6] - u_seq[5, 6], du_slew_lim[6]);
    u_seq[6, 6] := LIMIT(u_min_lim[6], u_seq[5, 6] + rTempA, u_max_lim[6]);
    x_horizon[7, 1] := (A_mat[1, 1] * x_horizon[6, 1]) + (A_mat[1, 2] * x_horizon[6, 2]) + (A_mat[1, 3] * x_horizon[6, 3]) + (A_mat[1, 4] * x_horizon[6, 4]) + (A_mat[1, 5] * x_horizon[6, 5]) + (A_mat[1, 6] * x_horizon[6, 6]) + (A_mat[1, 7] * x_horizon[6, 7]) + (A_mat[1, 8] * x_horizon[6, 8]) + (B_mat[1, 1] * u_seq[6, 1]) + (B_mat[1, 2] * u_seq[6, 2]) + (B_mat[1, 3] * u_seq[6, 3]) + (B_mat[1, 4] * u_seq[6, 4]) + (B_mat[1, 5] * u_seq[6, 5]) + (B_mat[1, 6] * u_seq[6, 6]);
    x_horizon[7, 2] := (A_mat[2, 1] * x_horizon[6, 1]) + (A_mat[2, 2] * x_horizon[6, 2]) + (A_mat[2, 3] * x_horizon[6, 3]) + (A_mat[2, 4] * x_horizon[6, 4]) + (A_mat[2, 5] * x_horizon[6, 5]) + (A_mat[2, 6] * x_horizon[6, 6]) + (A_mat[2, 7] * x_horizon[6, 7]) + (A_mat[2, 8] * x_horizon[6, 8]) + (B_mat[2, 1] * u_seq[6, 1]) + (B_mat[2, 2] * u_seq[6, 2]) + (B_mat[2, 3] * u_seq[6, 3]) + (B_mat[2, 4] * u_seq[6, 4]) + (B_mat[2, 5] * u_seq[6, 5]) + (B_mat[2, 6] * u_seq[6, 6]);
    x_horizon[7, 3] := (A_mat[3, 1] * x_horizon[6, 1]) + (A_mat[3, 2] * x_horizon[6, 2]) + (A_mat[3, 3] * x_horizon[6, 3]) + (A_mat[3, 4] * x_horizon[6, 4]) + (A_mat[3, 5] * x_horizon[6, 5]) + (A_mat[3, 6] * x_horizon[6, 6]) + (A_mat[3, 7] * x_horizon[6, 7]) + (A_mat[3, 8] * x_horizon[6, 8]) + (B_mat[3, 1] * u_seq[6, 1]) + (B_mat[3, 2] * u_seq[6, 2]) + (B_mat[3, 3] * u_seq[6, 3]) + (B_mat[3, 4] * u_seq[6, 4]) + (B_mat[3, 5] * u_seq[6, 5]) + (B_mat[3, 6] * u_seq[6, 6]);
    x_horizon[7, 4] := (A_mat[4, 1] * x_horizon[6, 1]) + (A_mat[4, 2] * x_horizon[6, 2]) + (A_mat[4, 3] * x_horizon[6, 3]) + (A_mat[4, 4] * x_horizon[6, 4]) + (A_mat[4, 5] * x_horizon[6, 5]) + (A_mat[4, 6] * x_horizon[6, 6]) + (A_mat[4, 7] * x_horizon[6, 7]) + (A_mat[4, 8] * x_horizon[6, 8]) + (B_mat[4, 1] * u_seq[6, 1]) + (B_mat[4, 2] * u_seq[6, 2]) + (B_mat[4, 3] * u_seq[6, 3]) + (B_mat[4, 4] * u_seq[6, 4]) + (B_mat[4, 5] * u_seq[6, 5]) + (B_mat[4, 6] * u_seq[6, 6]);
    x_horizon[7, 5] := (A_mat[5, 1] * x_horizon[6, 1]) + (A_mat[5, 2] * x_horizon[6, 2]) + (A_mat[5, 3] * x_horizon[6, 3]) + (A_mat[5, 4] * x_horizon[6, 4]) + (A_mat[5, 5] * x_horizon[6, 5]) + (A_mat[5, 6] * x_horizon[6, 6]) + (A_mat[5, 7] * x_horizon[6, 7]) + (A_mat[5, 8] * x_horizon[6, 8]) + (B_mat[5, 1] * u_seq[6, 1]) + (B_mat[5, 2] * u_seq[6, 2]) + (B_mat[5, 3] * u_seq[6, 3]) + (B_mat[5, 4] * u_seq[6, 4]) + (B_mat[5, 5] * u_seq[6, 5]) + (B_mat[5, 6] * u_seq[6, 6]);
    x_horizon[7, 6] := (A_mat[6, 1] * x_horizon[6, 1]) + (A_mat[6, 2] * x_horizon[6, 2]) + (A_mat[6, 3] * x_horizon[6, 3]) + (A_mat[6, 4] * x_horizon[6, 4]) + (A_mat[6, 5] * x_horizon[6, 5]) + (A_mat[6, 6] * x_horizon[6, 6]) + (A_mat[6, 7] * x_horizon[6, 7]) + (A_mat[6, 8] * x_horizon[6, 8]) + (B_mat[6, 1] * u_seq[6, 1]) + (B_mat[6, 2] * u_seq[6, 2]) + (B_mat[6, 3] * u_seq[6, 3]) + (B_mat[6, 4] * u_seq[6, 4]) + (B_mat[6, 5] * u_seq[6, 5]) + (B_mat[6, 6] * u_seq[6, 6]);
    x_horizon[7, 7] := (A_mat[7, 1] * x_horizon[6, 1]) + (A_mat[7, 2] * x_horizon[6, 2]) + (A_mat[7, 3] * x_horizon[6, 3]) + (A_mat[7, 4] * x_horizon[6, 4]) + (A_mat[7, 5] * x_horizon[6, 5]) + (A_mat[7, 6] * x_horizon[6, 6]) + (A_mat[7, 7] * x_horizon[6, 7]) + (A_mat[7, 8] * x_horizon[6, 8]) + (B_mat[7, 1] * u_seq[6, 1]) + (B_mat[7, 2] * u_seq[6, 2]) + (B_mat[7, 3] * u_seq[6, 3]) + (B_mat[7, 4] * u_seq[6, 4]) + (B_mat[7, 5] * u_seq[6, 5]) + (B_mat[7, 6] * u_seq[6, 6]);
    x_horizon[7, 8] := (A_mat[8, 1] * x_horizon[6, 1]) + (A_mat[8, 2] * x_horizon[6, 2]) + (A_mat[8, 3] * x_horizon[6, 3]) + (A_mat[8, 4] * x_horizon[6, 4]) + (A_mat[8, 5] * x_horizon[6, 5]) + (A_mat[8, 6] * x_horizon[6, 6]) + (A_mat[8, 7] * x_horizon[6, 7]) + (A_mat[8, 8] * x_horizon[6, 8]) + (B_mat[8, 1] * u_seq[6, 1]) + (B_mat[8, 2] * u_seq[6, 2]) + (B_mat[8, 3] * u_seq[6, 3]) + (B_mat[8, 4] * u_seq[6, 4]) + (B_mat[8, 5] * u_seq[6, 5]) + (B_mat[8, 6] * u_seq[6, 6]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[7, 1] - u_seq[6, 1], du_slew_lim[1]);
    u_seq[7, 1] := LIMIT(u_min_lim[1], u_seq[6, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[7, 2] - u_seq[6, 2], du_slew_lim[2]);
    u_seq[7, 2] := LIMIT(u_min_lim[2], u_seq[6, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[7, 3] - u_seq[6, 3], du_slew_lim[3]);
    u_seq[7, 3] := LIMIT(u_min_lim[3], u_seq[6, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[7, 4] - u_seq[6, 4], du_slew_lim[4]);
    u_seq[7, 4] := LIMIT(u_min_lim[4], u_seq[6, 4] + rTempA, u_max_lim[4]);
    rTempA := LIMIT(-du_slew_lim[5], u_seq[7, 5] - u_seq[6, 5], du_slew_lim[5]);
    u_seq[7, 5] := LIMIT(u_min_lim[5], u_seq[6, 5] + rTempA, u_max_lim[5]);
    rTempA := LIMIT(-du_slew_lim[6], u_seq[7, 6] - u_seq[6, 6], du_slew_lim[6]);
    u_seq[7, 6] := LIMIT(u_min_lim[6], u_seq[6, 6] + rTempA, u_max_lim[6]);
    x_horizon[8, 1] := (A_mat[1, 1] * x_horizon[7, 1]) + (A_mat[1, 2] * x_horizon[7, 2]) + (A_mat[1, 3] * x_horizon[7, 3]) + (A_mat[1, 4] * x_horizon[7, 4]) + (A_mat[1, 5] * x_horizon[7, 5]) + (A_mat[1, 6] * x_horizon[7, 6]) + (A_mat[1, 7] * x_horizon[7, 7]) + (A_mat[1, 8] * x_horizon[7, 8]) + (B_mat[1, 1] * u_seq[7, 1]) + (B_mat[1, 2] * u_seq[7, 2]) + (B_mat[1, 3] * u_seq[7, 3]) + (B_mat[1, 4] * u_seq[7, 4]) + (B_mat[1, 5] * u_seq[7, 5]) + (B_mat[1, 6] * u_seq[7, 6]);
    x_horizon[8, 2] := (A_mat[2, 1] * x_horizon[7, 1]) + (A_mat[2, 2] * x_horizon[7, 2]) + (A_mat[2, 3] * x_horizon[7, 3]) + (A_mat[2, 4] * x_horizon[7, 4]) + (A_mat[2, 5] * x_horizon[7, 5]) + (A_mat[2, 6] * x_horizon[7, 6]) + (A_mat[2, 7] * x_horizon[7, 7]) + (A_mat[2, 8] * x_horizon[7, 8]) + (B_mat[2, 1] * u_seq[7, 1]) + (B_mat[2, 2] * u_seq[7, 2]) + (B_mat[2, 3] * u_seq[7, 3]) + (B_mat[2, 4] * u_seq[7, 4]) + (B_mat[2, 5] * u_seq[7, 5]) + (B_mat[2, 6] * u_seq[7, 6]);
    x_horizon[8, 3] := (A_mat[3, 1] * x_horizon[7, 1]) + (A_mat[3, 2] * x_horizon[7, 2]) + (A_mat[3, 3] * x_horizon[7, 3]) + (A_mat[3, 4] * x_horizon[7, 4]) + (A_mat[3, 5] * x_horizon[7, 5]) + (A_mat[3, 6] * x_horizon[7, 6]) + (A_mat[3, 7] * x_horizon[7, 7]) + (A_mat[3, 8] * x_horizon[7, 8]) + (B_mat[3, 1] * u_seq[7, 1]) + (B_mat[3, 2] * u_seq[7, 2]) + (B_mat[3, 3] * u_seq[7, 3]) + (B_mat[3, 4] * u_seq[7, 4]) + (B_mat[3, 5] * u_seq[7, 5]) + (B_mat[3, 6] * u_seq[7, 6]);
    x_horizon[8, 4] := (A_mat[4, 1] * x_horizon[7, 1]) + (A_mat[4, 2] * x_horizon[7, 2]) + (A_mat[4, 3] * x_horizon[7, 3]) + (A_mat[4, 4] * x_horizon[7, 4]) + (A_mat[4, 5] * x_horizon[7, 5]) + (A_mat[4, 6] * x_horizon[7, 6]) + (A_mat[4, 7] * x_horizon[7, 7]) + (A_mat[4, 8] * x_horizon[7, 8]) + (B_mat[4, 1] * u_seq[7, 1]) + (B_mat[4, 2] * u_seq[7, 2]) + (B_mat[4, 3] * u_seq[7, 3]) + (B_mat[4, 4] * u_seq[7, 4]) + (B_mat[4, 5] * u_seq[7, 5]) + (B_mat[4, 6] * u_seq[7, 6]);
    x_horizon[8, 5] := (A_mat[5, 1] * x_horizon[7, 1]) + (A_mat[5, 2] * x_horizon[7, 2]) + (A_mat[5, 3] * x_horizon[7, 3]) + (A_mat[5, 4] * x_horizon[7, 4]) + (A_mat[5, 5] * x_horizon[7, 5]) + (A_mat[5, 6] * x_horizon[7, 6]) + (A_mat[5, 7] * x_horizon[7, 7]) + (A_mat[5, 8] * x_horizon[7, 8]) + (B_mat[5, 1] * u_seq[7, 1]) + (B_mat[5, 2] * u_seq[7, 2]) + (B_mat[5, 3] * u_seq[7, 3]) + (B_mat[5, 4] * u_seq[7, 4]) + (B_mat[5, 5] * u_seq[7, 5]) + (B_mat[5, 6] * u_seq[7, 6]);
    x_horizon[8, 6] := (A_mat[6, 1] * x_horizon[7, 1]) + (A_mat[6, 2] * x_horizon[7, 2]) + (A_mat[6, 3] * x_horizon[7, 3]) + (A_mat[6, 4] * x_horizon[7, 4]) + (A_mat[6, 5] * x_horizon[7, 5]) + (A_mat[6, 6] * x_horizon[7, 6]) + (A_mat[6, 7] * x_horizon[7, 7]) + (A_mat[6, 8] * x_horizon[7, 8]) + (B_mat[6, 1] * u_seq[7, 1]) + (B_mat[6, 2] * u_seq[7, 2]) + (B_mat[6, 3] * u_seq[7, 3]) + (B_mat[6, 4] * u_seq[7, 4]) + (B_mat[6, 5] * u_seq[7, 5]) + (B_mat[6, 6] * u_seq[7, 6]);
    x_horizon[8, 7] := (A_mat[7, 1] * x_horizon[7, 1]) + (A_mat[7, 2] * x_horizon[7, 2]) + (A_mat[7, 3] * x_horizon[7, 3]) + (A_mat[7, 4] * x_horizon[7, 4]) + (A_mat[7, 5] * x_horizon[7, 5]) + (A_mat[7, 6] * x_horizon[7, 6]) + (A_mat[7, 7] * x_horizon[7, 7]) + (A_mat[7, 8] * x_horizon[7, 8]) + (B_mat[7, 1] * u_seq[7, 1]) + (B_mat[7, 2] * u_seq[7, 2]) + (B_mat[7, 3] * u_seq[7, 3]) + (B_mat[7, 4] * u_seq[7, 4]) + (B_mat[7, 5] * u_seq[7, 5]) + (B_mat[7, 6] * u_seq[7, 6]);
    x_horizon[8, 8] := (A_mat[8, 1] * x_horizon[7, 1]) + (A_mat[8, 2] * x_horizon[7, 2]) + (A_mat[8, 3] * x_horizon[7, 3]) + (A_mat[8, 4] * x_horizon[7, 4]) + (A_mat[8, 5] * x_horizon[7, 5]) + (A_mat[8, 6] * x_horizon[7, 6]) + (A_mat[8, 7] * x_horizon[7, 7]) + (A_mat[8, 8] * x_horizon[7, 8]) + (B_mat[8, 1] * u_seq[7, 1]) + (B_mat[8, 2] * u_seq[7, 2]) + (B_mat[8, 3] * u_seq[7, 3]) + (B_mat[8, 4] * u_seq[7, 4]) + (B_mat[8, 5] * u_seq[7, 5]) + (B_mat[8, 6] * u_seq[7, 6]);

    (* === Evaluate Final N=8 Quadratic Cost J & Gradient Norm === *)
    rMPC_CostTotal := 0.0;
    rMPC_GradNorm := 0.0;
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1]) * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[2, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2]) * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[3, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3]) * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[4, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4]) * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[5, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5]) * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[6, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6]) * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[7, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7]) * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[8, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8]) * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (R_mpc[1, 1] * (u_seq[0, 1] - u_ref_hor[0, 1]) * (u_seq[0, 1] - u_ref_hor[0, 1])) + (R_mpc[2, 2] * (u_seq[0, 2] - u_ref_hor[0, 2]) * (u_seq[0, 2] - u_ref_hor[0, 2])) + (R_mpc[3, 3] * (u_seq[0, 3] - u_ref_hor[0, 3]) * (u_seq[0, 3] - u_ref_hor[0, 3])) + (R_mpc[4, 4] * (u_seq[0, 4] - u_ref_hor[0, 4]) * (u_seq[0, 4] - u_ref_hor[0, 4])) + (R_mpc[5, 5] * (u_seq[0, 5] - u_ref_hor[0, 5]) * (u_seq[0, 5] - u_ref_hor[0, 5])) + (R_mpc[6, 6] * (u_seq[0, 6] - u_ref_hor[0, 6]) * (u_seq[0, 6] - u_ref_hor[0, 6]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[0, 1] * grad_u[0, 1]) + (grad_u[0, 2] * grad_u[0, 2]) + (grad_u[0, 3] * grad_u[0, 3]) + (grad_u[0, 4] * grad_u[0, 4]) + (grad_u[0, 5] * grad_u[0, 5]) + (grad_u[0, 6] * grad_u[0, 6]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1]) * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[2, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2]) * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[3, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3]) * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[4, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4]) * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[5, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5]) * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[6, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6]) * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[7, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7]) * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[8, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8]) * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (R_mpc[1, 1] * (u_seq[1, 1] - u_ref_hor[1, 1]) * (u_seq[1, 1] - u_ref_hor[1, 1])) + (R_mpc[2, 2] * (u_seq[1, 2] - u_ref_hor[1, 2]) * (u_seq[1, 2] - u_ref_hor[1, 2])) + (R_mpc[3, 3] * (u_seq[1, 3] - u_ref_hor[1, 3]) * (u_seq[1, 3] - u_ref_hor[1, 3])) + (R_mpc[4, 4] * (u_seq[1, 4] - u_ref_hor[1, 4]) * (u_seq[1, 4] - u_ref_hor[1, 4])) + (R_mpc[5, 5] * (u_seq[1, 5] - u_ref_hor[1, 5]) * (u_seq[1, 5] - u_ref_hor[1, 5])) + (R_mpc[6, 6] * (u_seq[1, 6] - u_ref_hor[1, 6]) * (u_seq[1, 6] - u_ref_hor[1, 6]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[1, 1] * grad_u[1, 1]) + (grad_u[1, 2] * grad_u[1, 2]) + (grad_u[1, 3] * grad_u[1, 3]) + (grad_u[1, 4] * grad_u[1, 4]) + (grad_u[1, 5] * grad_u[1, 5]) + (grad_u[1, 6] * grad_u[1, 6]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1]) * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[2, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2]) * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[3, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3]) * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[4, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4]) * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[5, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5]) * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[6, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6]) * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[7, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7]) * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[8, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8]) * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (R_mpc[1, 1] * (u_seq[2, 1] - u_ref_hor[2, 1]) * (u_seq[2, 1] - u_ref_hor[2, 1])) + (R_mpc[2, 2] * (u_seq[2, 2] - u_ref_hor[2, 2]) * (u_seq[2, 2] - u_ref_hor[2, 2])) + (R_mpc[3, 3] * (u_seq[2, 3] - u_ref_hor[2, 3]) * (u_seq[2, 3] - u_ref_hor[2, 3])) + (R_mpc[4, 4] * (u_seq[2, 4] - u_ref_hor[2, 4]) * (u_seq[2, 4] - u_ref_hor[2, 4])) + (R_mpc[5, 5] * (u_seq[2, 5] - u_ref_hor[2, 5]) * (u_seq[2, 5] - u_ref_hor[2, 5])) + (R_mpc[6, 6] * (u_seq[2, 6] - u_ref_hor[2, 6]) * (u_seq[2, 6] - u_ref_hor[2, 6]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[2, 1] * grad_u[2, 1]) + (grad_u[2, 2] * grad_u[2, 2]) + (grad_u[2, 3] * grad_u[2, 3]) + (grad_u[2, 4] * grad_u[2, 4]) + (grad_u[2, 5] * grad_u[2, 5]) + (grad_u[2, 6] * grad_u[2, 6]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1]) * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[2, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2]) * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[3, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3]) * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[4, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4]) * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[5, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5]) * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[6, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6]) * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[7, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7]) * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[8, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8]) * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (R_mpc[1, 1] * (u_seq[3, 1] - u_ref_hor[3, 1]) * (u_seq[3, 1] - u_ref_hor[3, 1])) + (R_mpc[2, 2] * (u_seq[3, 2] - u_ref_hor[3, 2]) * (u_seq[3, 2] - u_ref_hor[3, 2])) + (R_mpc[3, 3] * (u_seq[3, 3] - u_ref_hor[3, 3]) * (u_seq[3, 3] - u_ref_hor[3, 3])) + (R_mpc[4, 4] * (u_seq[3, 4] - u_ref_hor[3, 4]) * (u_seq[3, 4] - u_ref_hor[3, 4])) + (R_mpc[5, 5] * (u_seq[3, 5] - u_ref_hor[3, 5]) * (u_seq[3, 5] - u_ref_hor[3, 5])) + (R_mpc[6, 6] * (u_seq[3, 6] - u_ref_hor[3, 6]) * (u_seq[3, 6] - u_ref_hor[3, 6]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[3, 1] * grad_u[3, 1]) + (grad_u[3, 2] * grad_u[3, 2]) + (grad_u[3, 3] * grad_u[3, 3]) + (grad_u[3, 4] * grad_u[3, 4]) + (grad_u[3, 5] * grad_u[3, 5]) + (grad_u[3, 6] * grad_u[3, 6]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1]) * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[2, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2]) * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[3, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3]) * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[4, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4]) * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[5, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5]) * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[6, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6]) * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[7, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7]) * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[8, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8]) * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (R_mpc[1, 1] * (u_seq[4, 1] - u_ref_hor[4, 1]) * (u_seq[4, 1] - u_ref_hor[4, 1])) + (R_mpc[2, 2] * (u_seq[4, 2] - u_ref_hor[4, 2]) * (u_seq[4, 2] - u_ref_hor[4, 2])) + (R_mpc[3, 3] * (u_seq[4, 3] - u_ref_hor[4, 3]) * (u_seq[4, 3] - u_ref_hor[4, 3])) + (R_mpc[4, 4] * (u_seq[4, 4] - u_ref_hor[4, 4]) * (u_seq[4, 4] - u_ref_hor[4, 4])) + (R_mpc[5, 5] * (u_seq[4, 5] - u_ref_hor[4, 5]) * (u_seq[4, 5] - u_ref_hor[4, 5])) + (R_mpc[6, 6] * (u_seq[4, 6] - u_ref_hor[4, 6]) * (u_seq[4, 6] - u_ref_hor[4, 6]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[4, 1] * grad_u[4, 1]) + (grad_u[4, 2] * grad_u[4, 2]) + (grad_u[4, 3] * grad_u[4, 3]) + (grad_u[4, 4] * grad_u[4, 4]) + (grad_u[4, 5] * grad_u[4, 5]) + (grad_u[4, 6] * grad_u[4, 6]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1]) * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[2, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2]) * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[3, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3]) * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[4, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4]) * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[5, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5]) * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[6, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6]) * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[7, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7]) * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[8, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8]) * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (R_mpc[1, 1] * (u_seq[5, 1] - u_ref_hor[5, 1]) * (u_seq[5, 1] - u_ref_hor[5, 1])) + (R_mpc[2, 2] * (u_seq[5, 2] - u_ref_hor[5, 2]) * (u_seq[5, 2] - u_ref_hor[5, 2])) + (R_mpc[3, 3] * (u_seq[5, 3] - u_ref_hor[5, 3]) * (u_seq[5, 3] - u_ref_hor[5, 3])) + (R_mpc[4, 4] * (u_seq[5, 4] - u_ref_hor[5, 4]) * (u_seq[5, 4] - u_ref_hor[5, 4])) + (R_mpc[5, 5] * (u_seq[5, 5] - u_ref_hor[5, 5]) * (u_seq[5, 5] - u_ref_hor[5, 5])) + (R_mpc[6, 6] * (u_seq[5, 6] - u_ref_hor[5, 6]) * (u_seq[5, 6] - u_ref_hor[5, 6]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[5, 1] * grad_u[5, 1]) + (grad_u[5, 2] * grad_u[5, 2]) + (grad_u[5, 3] * grad_u[5, 3]) + (grad_u[5, 4] * grad_u[5, 4]) + (grad_u[5, 5] * grad_u[5, 5]) + (grad_u[5, 6] * grad_u[5, 6]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1]) * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[2, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2]) * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[3, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3]) * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[4, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4]) * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[5, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5]) * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[6, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6]) * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[7, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7]) * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[8, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8]) * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (R_mpc[1, 1] * (u_seq[6, 1] - u_ref_hor[6, 1]) * (u_seq[6, 1] - u_ref_hor[6, 1])) + (R_mpc[2, 2] * (u_seq[6, 2] - u_ref_hor[6, 2]) * (u_seq[6, 2] - u_ref_hor[6, 2])) + (R_mpc[3, 3] * (u_seq[6, 3] - u_ref_hor[6, 3]) * (u_seq[6, 3] - u_ref_hor[6, 3])) + (R_mpc[4, 4] * (u_seq[6, 4] - u_ref_hor[6, 4]) * (u_seq[6, 4] - u_ref_hor[6, 4])) + (R_mpc[5, 5] * (u_seq[6, 5] - u_ref_hor[6, 5]) * (u_seq[6, 5] - u_ref_hor[6, 5])) + (R_mpc[6, 6] * (u_seq[6, 6] - u_ref_hor[6, 6]) * (u_seq[6, 6] - u_ref_hor[6, 6]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[6, 1] * grad_u[6, 1]) + (grad_u[6, 2] * grad_u[6, 2]) + (grad_u[6, 3] * grad_u[6, 3]) + (grad_u[6, 4] * grad_u[6, 4]) + (grad_u[6, 5] * grad_u[6, 5]) + (grad_u[6, 6] * grad_u[6, 6]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1]) * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[2, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2]) * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[3, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3]) * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[4, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4]) * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[5, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5]) * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[6, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6]) * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[7, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7]) * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[8, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8]) * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (R_mpc[1, 1] * (u_seq[7, 1] - u_ref_hor[7, 1]) * (u_seq[7, 1] - u_ref_hor[7, 1])) + (R_mpc[2, 2] * (u_seq[7, 2] - u_ref_hor[7, 2]) * (u_seq[7, 2] - u_ref_hor[7, 2])) + (R_mpc[3, 3] * (u_seq[7, 3] - u_ref_hor[7, 3]) * (u_seq[7, 3] - u_ref_hor[7, 3])) + (R_mpc[4, 4] * (u_seq[7, 4] - u_ref_hor[7, 4]) * (u_seq[7, 4] - u_ref_hor[7, 4])) + (R_mpc[5, 5] * (u_seq[7, 5] - u_ref_hor[7, 5]) * (u_seq[7, 5] - u_ref_hor[7, 5])) + (R_mpc[6, 6] * (u_seq[7, 6] - u_ref_hor[7, 6]) * (u_seq[7, 6] - u_ref_hor[7, 6]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[7, 1] * grad_u[7, 1]) + (grad_u[7, 2] * grad_u[7, 2]) + (grad_u[7, 3] * grad_u[7, 3]) + (grad_u[7, 4] * grad_u[7, 4]) + (grad_u[7, 5] * grad_u[7, 5]) + (grad_u[7, 6] * grad_u[7, 6]);
    rMPC_CostTotal := rMPC_CostTotal + (P_term[1, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1]) * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[2, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2]) * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[3, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3]) * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[4, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4]) * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[5, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5]) * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[6, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6]) * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[7, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7]) * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[8, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]) * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    rMPC_GradNorm := SQRT(MAX(0.0, rMPC_GradNorm));

    (* === Apply Slew-Rate Clamping to First Optimal Move u_seq[0, 1..6] === *)
    u_prev[1] := u_curr[1];
    rTempA := LIMIT(-du_slew_lim[1], u_seq[0, 1] - u_prev[1], du_slew_lim[1]);
    u_curr[1] := LIMIT(u_min_lim[1], u_prev[1] + rTempA, u_max_lim[1]);
    u_prev[2] := u_curr[2];
    rTempA := LIMIT(-du_slew_lim[2], u_seq[0, 2] - u_prev[2], du_slew_lim[2]);
    u_curr[2] := LIMIT(u_min_lim[2], u_prev[2] + rTempA, u_max_lim[2]);
    u_prev[3] := u_curr[3];
    rTempA := LIMIT(-du_slew_lim[3], u_seq[0, 3] - u_prev[3], du_slew_lim[3]);
    u_curr[3] := LIMIT(u_min_lim[3], u_prev[3] + rTempA, u_max_lim[3]);
    u_prev[4] := u_curr[4];
    rTempA := LIMIT(-du_slew_lim[4], u_seq[0, 4] - u_prev[4], du_slew_lim[4]);
    u_curr[4] := LIMIT(u_min_lim[4], u_prev[4] + rTempA, u_max_lim[4]);
    u_prev[5] := u_curr[5];
    rTempA := LIMIT(-du_slew_lim[5], u_seq[0, 5] - u_prev[5], du_slew_lim[5]);
    u_curr[5] := LIMIT(u_min_lim[5], u_prev[5] + rTempA, u_max_lim[5]);
    u_prev[6] := u_curr[6];
    rTempA := LIMIT(-du_slew_lim[6], u_seq[0, 6] - u_prev[6], du_slew_lim[6]);
    u_curr[6] := LIMIT(u_min_lim[6], u_prev[6] + rTempA, u_max_lim[6]);
ELSE
    (* Bumpless Fallback Classical PID & Safe Holding *)
    u_prev[1] := u_curr[1];
    u_prev[2] := u_curr[2];
    u_prev[3] := u_curr[3];
    u_prev[4] := u_curr[4];
    u_prev[5] := u_curr[5];
    u_prev[6] := u_curr[6];
    IF (ePackMLState = 6) OR (ePackMLState = 5) THEN
        u_curr[1] := LIMIT(u_min_lim[1], 42.0 * (rSpTankPressure_bar - rTMR_TankPress_Voted) + 50.0, u_max_lim[1]);
        u_curr[2] := LIMIT(u_min_lim[2], 12.0 * (rTMR_TankTemp_Voted - rSpTankTemp_degC) + 35.0, u_max_lim[2]);
        u_curr[3] := LIMIT(u_min_lim[3], -0.85 * x_state[3], u_max_lim[3]);
        u_curr[4] := LIMIT(u_min_lim[4], rSpLN2PulseDuration_ms + 2.5 * (rSpHeadspacePress_bar - rTMR_PostCapHeadspace_Voted), u_max_lim[4]);
        u_curr[5] := LIMIT(u_min_lim[5], 38.0 * (rSpLN2HeaderPress_bar - rTMR_LN2HeaderPress_Voted) + 45.0, u_max_lim[5]);
        u_curr[6] := LIMIT(u_min_lim[6], 1.25 * (rSpIsolatorDiffPress_Pa - rTMR_IsolatorPress_Voted) + 65.0, u_max_lim[6]);
    ELSE
        u_curr[1] := 0.0;
        u_curr[2] := 0.0;
        u_curr[3] := 0.0;
        u_curr[4] := 0.0;
        u_curr[5] := 0.0;
        u_curr[6] := 0.0;
    END_IF;
    u_seq[0, 1] := u_curr[1];
    u_seq[0, 2] := u_curr[2];
    u_seq[0, 3] := u_curr[3];
    u_seq[0, 4] := u_curr[4];
    u_seq[0, 5] := u_curr[5];
    u_seq[0, 6] := u_curr[6];
    u_seq[1, 1] := u_curr[1];
    u_seq[1, 2] := u_curr[2];
    u_seq[1, 3] := u_curr[3];
    u_seq[1, 4] := u_curr[4];
    u_seq[1, 5] := u_curr[5];
    u_seq[1, 6] := u_curr[6];
    u_seq[2, 1] := u_curr[1];
    u_seq[2, 2] := u_curr[2];
    u_seq[2, 3] := u_curr[3];
    u_seq[2, 4] := u_curr[4];
    u_seq[2, 5] := u_curr[5];
    u_seq[2, 6] := u_curr[6];
    u_seq[3, 1] := u_curr[1];
    u_seq[3, 2] := u_curr[2];
    u_seq[3, 3] := u_curr[3];
    u_seq[3, 4] := u_curr[4];
    u_seq[3, 5] := u_curr[5];
    u_seq[3, 6] := u_curr[6];
    u_seq[4, 1] := u_curr[1];
    u_seq[4, 2] := u_curr[2];
    u_seq[4, 3] := u_curr[3];
    u_seq[4, 4] := u_curr[4];
    u_seq[4, 5] := u_curr[5];
    u_seq[4, 6] := u_curr[6];
    u_seq[5, 1] := u_curr[1];
    u_seq[5, 2] := u_curr[2];
    u_seq[5, 3] := u_curr[3];
    u_seq[5, 4] := u_curr[4];
    u_seq[5, 5] := u_curr[5];
    u_seq[5, 6] := u_curr[6];
    u_seq[6, 1] := u_curr[1];
    u_seq[6, 2] := u_curr[2];
    u_seq[6, 3] := u_curr[3];
    u_seq[6, 4] := u_curr[4];
    u_seq[6, 5] := u_curr[5];
    u_seq[6, 6] := u_curr[6];
    u_seq[7, 1] := u_curr[1];
    u_seq[7, 2] := u_curr[2];
    u_seq[7, 3] := u_curr[3];
    u_seq[7, 4] := u_curr[4];
    u_seq[7, 5] := u_curr[5];
    u_seq[7, 6] := u_curr[6];
END_IF;

(* --- 3.4 Map Optimal Control Vector u_curr[1..6] to Physical Actuator Demands --- *)
rOutProductModulatingValve_pct := u_curr[1];
rOutProductChillerTrim_pct     := u_curr[2];
rOutLN2PulseWidth_ms           := u_curr[4];
rOutLN2CryoPressureReg_pct     := u_curr[5];
rOutIsolatorBlowerSpeed_pct    := u_curr[6];

(* Dynamic phase offset adjustment based on turret line speed *)
rOutLN2DosingPhase_deg := 12.5 + (0.00015 * rRampSpeedTarget_bph);

(* ============================================================================ *)
(* PHASE 4: 17-STAGE OMAC PackML FSM & 16-STEP CIP/SIP SANITATION SEQUENCER     *)
(* ============================================================================ *)

(* --- 4.1 Speed Ramp Generator & Turret Velocity Profiler --- *)
IF (ePackMLState = 6) THEN
    (* EXECUTE State: Ramp to full production line speed [bph] *)
    IF rRampSpeedTarget_bph < rSpLineSpeed_bph THEN
        rRampSpeedTarget_bph := MIN(rSpLineSpeed_bph, rRampSpeedTarget_bph + (2500.0 * (rScanTime_ms * 0.001)));
    ELSIF rRampSpeedTarget_bph > rSpLineSpeed_bph THEN
        rRampSpeedTarget_bph := MAX(rSpLineSpeed_bph, rRampSpeedTarget_bph - (4000.0 * (rScanTime_ms * 0.001)));
    END_IF;
ELSIF (ePackMLState = 3) THEN
    (* STARTING State: Slow synchronization speed 6,000 bph *)
    rRampSpeedTarget_bph := MIN(6000.0, rRampSpeedTarget_bph + (1500.0 * (rScanTime_ms * 0.001)));
ELSIF (ePackMLState = 5) THEN
    (* SUSPENDED State: Creep speed 2,500 bph to avoid starwheel jams *)
    rRampSpeedTarget_bph := MAX(2500.0, rRampSpeedTarget_bph - (3000.0 * (rScanTime_ms * 0.001)));
ELSIF (ePackMLState = 7) OR (ePackMLState = 10) OR (ePackMLState = 13) THEN
    (* STOPPING / HOLDING / SUSPENDING: Decelerate controlled *)
    rRampSpeedTarget_bph := MAX(0.0, rRampSpeedTarget_bph - (5000.0 * (rScanTime_ms * 0.001)));
ELSIF (ePackMLState = 8) THEN
    (* ABORTING: Fast mechanical emergency stop deceleration *)
    rRampSpeedTarget_bph := MAX(0.0, rRampSpeedTarget_bph - (12000.0 * (rScanTime_ms * 0.001)));
ELSE
    rRampSpeedTarget_bph := 0.0;
END_IF;

(* Convert line speed [bph] to carousel turret angular speed [rpm] *)
(* 60 valves on turret PCD: 1 full revolution = 60 bottles *)
(* rpm = (bph / 60) / 60 = bph / 3600.0 *)
rOutTurretSpeedCmd_rpm := rRampSpeedTarget_bph / 3600.0;
rOutActualBPH := rCarouselSpeed_rpm * 3600.0;

(* --- 4.2 State Dwell Timers & State Change Event Logging --- *)
IF ePackMLState <> ePackMLPrevState THEN
    rStateDwellTimer_s := 0.0;
    ePackMLPrevState := ePackMLState;
ELSE
    rStateDwellTimer_s := rStateDwellTimer_s + (rScanTime_ms * 0.001);
END_IF;

(* --- 4.3 OMAC PackML 17-State Deterministic Transition Engine --- *)
CASE ePackMLState OF
    1: (* CLEARED *)
        IF bCmdReset THEN
            ePackMLState := 15; (* RESETTING *)
        END_IF;

    2: (* STOPPED *)
        IF bCmdReset THEN
            ePackMLState := 15; (* RESETTING *)
        END_IF;

    3: (* STARTING *)
        (* Verify isolator overpressure and product supply before releasing to EXECUTE *)
        IF (rStateDwellTimer_s >= 4.0) AND (rTMR_IsolatorPress_Voted >= 30.0) AND (rTMR_TankPress_Voted >= 1.5) THEN
            ePackMLState := 6; (* EXECUTE *)
        ELSIF bCmdStop THEN
            ePackMLState := 7; (* STOPPING *)
        ELSIF bCmdAbort OR bSIF_SafetyFault THEN
            ePackMLState := 8; (* ABORTING *)
        END_IF;

    4: (* IDLE *)
        IF bCmdStart AND (NOT bSIF_SafetyFault) AND bOutSIF_STO_Healthy THEN
            ePackMLState := 3; (* STARTING *)
        ELSIF bCmdStop THEN
            ePackMLState := 7; (* STOPPING *)
        ELSIF bCmdAbort OR bSIF_SafetyFault THEN
            ePackMLState := 8; (* ABORTING *)
        END_IF;

    5: (* SUSPENDED *)
        (* Recover when infeed bottle flow resumes and downstream capper backup clears *)
        IF (rInfeedBottleFlow_bph >= 45000.0) AND (rDownstreamCapperSpeed_bph >= 50000.0) AND (bCmdUnsuspend OR (rStateDwellTimer_s >= 3.0)) THEN
            ePackMLState := 14; (* UNSUSPENDING *)
        ELSIF bCmdStop THEN
            ePackMLState := 7; (* STOPPING *)
        ELSIF bCmdAbort OR bSIF_SafetyFault THEN
            ePackMLState := 8; (* ABORTING *)
        END_IF;

    6: (* EXECUTE *)
        rExecuteDwellTimer_s := rExecuteDwellTimer_s + (rScanTime_ms * 0.001);
        (* Monitor infeed bottle starvation or capper backlog *)
        IF (rInfeedBottleFlow_bph < 20000.0) OR (rDownstreamCapperSpeed_bph < 20000.0) OR bCmdSuspend THEN
            ePackMLState := 13; (* SUSPENDING *)
        ELSIF bCmdHold THEN
            ePackMLState := 10; (* HOLDING *)
        ELSIF bCmdStop THEN
            ePackMLState := 7; (* STOPPING *)
        ELSIF bCmdAbort OR bSIF_SafetyFault THEN
            ePackMLState := 8; (* ABORTING *)
        ELSIF bCmdComplete THEN
            ePackMLState := 16; (* COMPLETING *)
        END_IF;

    7: (* STOPPING *)
        IF (rRampSpeedTarget_bph <= 50.0) AND (rStateDwellTimer_s >= 2.0) THEN
            ePackMLState := 2; (* STOPPED *)
        ELSIF bCmdAbort OR bSIF_SafetyFault THEN
            ePackMLState := 8; (* ABORTING *)
        END_IF;

    8: (* ABORTING *)
        IF (rRampSpeedTarget_bph <= 10.0) AND (rStateDwellTimer_s >= 1.5) THEN
            ePackMLState := 9; (* ABORTED *)
        END_IF;

    9: (* ABORTED *)
        IF bCmdClear AND (NOT bSIF_SafetyFault) THEN
            ePackMLState := 1; (* CLEARED *)
        END_IF;

    10: (* HOLDING *)
        IF (rRampSpeedTarget_bph <= 50.0) AND (rStateDwellTimer_s >= 2.0) THEN
            ePackMLState := 11; (* HELD *)
        ELSIF bCmdAbort OR bSIF_SafetyFault THEN
            ePackMLState := 8; (* ABORTING *)
        END_IF;

    11: (* HELD *)
        IF bCmdUnhold THEN
            ePackMLState := 12; (* UNHOLDING *)
        ELSIF bCmdStop THEN
            ePackMLState := 7; (* STOPPING *)
        ELSIF bCmdAbort OR bSIF_SafetyFault THEN
            ePackMLState := 8; (* ABORTING *)
        END_IF;

    12: (* UNHOLDING *)
        IF rStateDwellTimer_s >= 3.0 THEN
            ePackMLState := 6; (* Return to EXECUTE *)
        ELSIF bCmdAbort OR bSIF_SafetyFault THEN
            ePackMLState := 8; (* ABORTING *)
        END_IF;

    13: (* SUSPENDING *)
        IF (rRampSpeedTarget_bph <= 3000.0) AND (rStateDwellTimer_s >= 2.0) THEN
            ePackMLState := 5; (* SUSPENDED *)
        ELSIF bCmdAbort OR bSIF_SafetyFault THEN
            ePackMLState := 8; (* ABORTING *)
        END_IF;

    14: (* UNSUSPENDING *)
        IF rStateDwellTimer_s >= 2.5 THEN
            ePackMLState := 6; (* Return to EXECUTE *)
        ELSIF bCmdAbort OR bSIF_SafetyFault THEN
            ePackMLState := 8; (* ABORTING *)
        END_IF;

    15: (* RESETTING *)
        IF rStateDwellTimer_s >= 3.0 THEN
            ePackMLState := 4; (* IDLE *)
        ELSIF bCmdAbort OR bSIF_SafetyFault THEN
            ePackMLState := 8; (* ABORTING *)
        END_IF;

    16: (* COMPLETING *)
        IF (rRampSpeedTarget_bph <= 50.0) AND (rStateDwellTimer_s >= 4.0) THEN
            ePackMLState := 17; (* COMPLETE *)
        ELSIF bCmdAbort OR bSIF_SafetyFault THEN
            ePackMLState := 8; (* ABORTING *)
        END_IF;

    17: (* COMPLETE *)
        IF bCmdReset THEN
            ePackMLState := 15; (* RESETTING *)
        END_IF;
END_CASE;

(* --- 4.4 Automated 16-Step CIP/SIP Sanitation Sequencer --- *)
IF bCmdCIPStart AND (ePackMLState = 4) AND (iCIPStep = 0) THEN
    bCIPSequenceActive := TRUE;
    bCIPSequenceComplete := FALSE;
    bCIPSequenceFault := FALSE;
    rSIPAccumFo_min := 0.0;
    iCIPStep := 1;
    rCIPStepTimer_s := 0.0;
ELSIF bCmdCIPAbort OR bSIF_SafetyFault THEN
    bCIPSequenceActive := FALSE;
    bCIPSequenceFault := TRUE;
    iCIPStep := 0;
    rCIPStepTimer_s := 0.0;
END_IF;

IF bCIPSequenceActive THEN
    rCIPStepTimer_s := rCIPStepTimer_s + (rScanTime_ms * 0.001);
    rOutCIPCycleElapsed_s := rCIPStepTimer_s;
    iOutCurrentCIPStep := iCIPStep;

    CASE iCIPStep OF
        1: (* Step 1: Pneumatic Dummy Cup Engagement *)
            bOutDummyCupExtend := TRUE;
            bOutDummyCupRetract := FALSE;
            IF (rDummyCupSealAir_bar >= 4.5) AND (rCIPStepTimer_s >= 20.0) THEN
                iCIPStep := 2;
                rCIPStepTimer_s := 0.0;
            END_IF;

        2: (* Step 2: Cold Pre-Rinse with Ambient Purified Water *)
            bOutCIPSupplyValve := TRUE;
            bOutCIPReturnValve := TRUE;
            rOutCIPSupplyPumpSpeed_pct := 75.0;
            rOutCIPReturnPumpSpeed_pct := 80.0;
            IF (rCIPStepTimer_s >= 180.0) AND (rCIPFlowRate_m3_h >= 22.0) THEN
                iCIPStep := 3;
                rCIPStepTimer_s := 0.0;
            END_IF;

        3: (* Step 3: Hot Caustic Soda Circulation (1.5% NaOH at 85 deg C) *)
            rOutCIPSupplyPumpSpeed_pct := 85.0;
            rOutCIPReturnPumpSpeed_pct := 90.0;
            IF (rTMR_CIPReturnTemp_Voted >= 80.0) AND (rCIPConductivity_mS_cm >= 65.0) AND (rCIPStepTimer_s >= 600.0) THEN
                iCIPStep := 4;
                rCIPStepTimer_s := 0.0;
            END_IF;

        4: (* Step 4: Intermediate Pure Water Rinse *)
            rOutCIPSupplyPumpSpeed_pct := 70.0;
            rOutCIPReturnPumpSpeed_pct := 75.0;
            IF (rCIPConductivity_mS_cm <= 5.0) AND (rCIPStepTimer_s >= 300.0) THEN
                iCIPStep := 5;
                rCIPStepTimer_s := 0.0;
            END_IF;

        5: (* Step 5: Nitric Acid Sanitization Wash (1.0% HNO3 at 65 deg C) *)
            rOutCIPSupplyPumpSpeed_pct := 80.0;
            rOutCIPReturnPumpSpeed_pct := 85.0;
            IF (rTMR_CIPReturnTemp_Voted >= 60.0) AND (rCIPStepTimer_s >= 450.0) THEN
                iCIPStep := 6;
                rCIPStepTimer_s := 0.0;
            END_IF;

        6: (* Step 6: Final Sterile Water Rinse *)
            rOutCIPSupplyPumpSpeed_pct := 75.0;
            rOutCIPReturnPumpSpeed_pct := 80.0;
            IF (rCIPConductivity_mS_cm <= 1.5) AND (rCIPStepTimer_s >= 300.0) THEN
                iCIPStep := 7;
                rCIPStepTimer_s := 0.0;
            END_IF;

        7: (* Step 7: Sanitary Drain & Blow-Down with Sterile N2 *)
            rOutCIPSupplyPumpSpeed_pct := 0.0;
            rOutCIPReturnPumpSpeed_pct := 0.0;
            bOutSanitaryDrainValve := TRUE;
            bOutSterileAirPurgeValve := TRUE;
            IF rCIPStepTimer_s >= 60.0 THEN
                bOutSanitaryDrainValve := FALSE;
                bOutSterileAirPurgeValve := FALSE;
                iCIPStep := 8;
                rCIPStepTimer_s := 0.0;
            END_IF;

        8: (* Step 8: Saturated Steam Heating Phase (Ramp to 121.1 deg C) *)
            bOutSIPSteamInletValve := TRUE;
            rOutCIPSteamModValve_pct := 65.0;
            IF rTMR_CIPReturnTemp_Voted >= 121.1 THEN
                iCIPStep := 9;
                rCIPStepTimer_s := 0.0;
            END_IF;

        9: (* Step 9: Saturated Steam Sterilization Hold (Fo >= 30 min) *)
            bOutSIPSteamInletValve := TRUE;
            rOutCIPSteamModValve_pct := LIMIT(10.0, 45.0 + (122.5 - rTMR_CIPReturnTemp_Voted) * 8.0, 95.0);
            (* Cumulative thermal lethality Fo accumulation: Fo = Fo + 10^((T - 121.1)/10) * dt_min *)
            IF rTMR_CIPReturnTemp_Voted >= 100.0 THEN
                rTempA := (rTMR_CIPReturnTemp_Voted - 121.1) / 10.0;
                rTempB := EXPT(10.0, rTempA); (* Lethality rate L *)
                rSIPAccumFo_min := rSIPAccumFo_min + (rTempB * (rScanTime_ms / 60000.0));
            END_IF;
            rOutSIPAccumulatedFo_min := rSIPAccumFo_min;
            IF (rCIPStepTimer_s >= rSpSIPHoldTime_s) AND (rSIPAccumFo_min >= rSpSIPFoTarget_min) THEN
                bOutSIPSteamInletValve := FALSE;
                rOutCIPSteamModValve_pct := 0.0;
                iCIPStep := 10;
                rCIPStepTimer_s := 0.0;
            END_IF;

        10: (* Step 10: Steam Condensate Evacuation & Steam Trap Integrity Check *)
            bOutSanitaryDrainValve := TRUE;
            IF rCIPStepTimer_s >= 120.0 THEN
                bOutSanitaryDrainValve := FALSE;
                iCIPStep := 11;
                rCIPStepTimer_s := 0.0;
            END_IF;

        11: (* Step 11: Sterile Air / N2 Overpressure Cooling *)
            bOutSterileAirPurgeValve := TRUE;
            IF (rTMR_CIPReturnTemp_Voted <= 32.0) AND (rCIPStepTimer_s >= 600.0) THEN
                bOutSterileAirPurgeValve := FALSE;
                iCIPStep := 12;
                rCIPStepTimer_s := 0.0;
            END_IF;

        12: (* Step 12: Aseptic Isolator VHP Fogging & Disinfection *)
            IF (rVHPConcentration_ppm >= 250.0) AND (rCIPStepTimer_s >= 900.0) THEN
                iCIPStep := 13;
                rCIPStepTimer_s := 0.0;
            END_IF;

        13: (* Step 13: VHP Aeration & Catalytic Elimination *)
            rOutIsolatorBlowerSpeed_pct := 100.0;
            IF (rVHPConcentration_ppm <= 0.5) AND (rCIPStepTimer_s >= 600.0) THEN
                iCIPStep := 14;
                rCIPStepTimer_s := 0.0;
            END_IF;

        14: (* Step 14: Pneumatic Dummy Cup Retraction *)
            bOutDummyCupExtend := FALSE;
            bOutDummyCupRetract := TRUE;
            IF rCIPStepTimer_s >= 60.0 THEN
                iCIPStep := 15;
                rCIPStepTimer_s := 0.0;
            END_IF;

        15: (* Step 15: Aseptic Product Line Priming *)
            bOutProductInletValve := TRUE;
            rOutProductModulatingValve_pct := 45.0;
            IF (rTMR_TankPress_Voted >= 2.0) AND (rCIPStepTimer_s >= 120.0) THEN
                iCIPStep := 16;
                rCIPStepTimer_s := 0.0;
            END_IF;

        16: (* Step 16: CIP/SIP Sanitation Complete *)
            bCIPSequenceActive := FALSE;
            bCIPSequenceComplete := TRUE;
            iCIPStep := 0;
    END_CASE;
END_IF;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND & DEBOUNCE    *)
(* ============================================================================ *)

(* --- ISA-18.2 Alarm Channel: Product Aseptic Tank Pressure [bar] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_TankPress_Shelved := TRUE;
ELSE
    bAlm_TankPress_Shelved := FALSE;
END_IF;

IF (NOT bAlm_TankPress_Shelved) THEN
    IF (rTMR_TankPress_Voted >= 3.2000) THEN
        rAlm_TankPress_DebHH_ms := rAlm_TankPress_DebHH_ms + rScanTime_ms;
        IF rAlm_TankPress_DebHH_ms >= 50.0 THEN
            bAlm_TankPress_HH := TRUE;
            bAlm_TankPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_TankPress_Voted <= (3.2000 - 0.0500)) THEN
        rAlm_TankPress_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_TankPress_HH := FALSE;
        END_IF;
    END_IF;

    IF (rTMR_TankPress_Voted >= 2.6000) THEN
        rAlm_TankPress_DebH_ms := rAlm_TankPress_DebH_ms + rScanTime_ms;
        IF rAlm_TankPress_DebH_ms >= 150.0 THEN
            bAlm_TankPress_H := TRUE;
            bAlm_TankPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_TankPress_Voted <= (2.6000 - 0.0500)) THEN
        rAlm_TankPress_DebH_ms := 0.0;
        bAlm_TankPress_H := FALSE;
    END_IF;

    IF (rTMR_TankPress_Voted <= 1.8000) THEN
        rAlm_TankPress_DebL_ms := rAlm_TankPress_DebL_ms + rScanTime_ms;
        IF rAlm_TankPress_DebL_ms >= 150.0 THEN
            bAlm_TankPress_L := TRUE;
            bAlm_TankPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_TankPress_Voted >= (1.8000 + 0.0500)) THEN
        rAlm_TankPress_DebL_ms := 0.0;
        bAlm_TankPress_L := FALSE;
    END_IF;
    IF (rTMR_TankPress_Voted <= 1.2000) THEN
        rAlm_TankPress_DebLL_ms := rAlm_TankPress_DebLL_ms + rScanTime_ms;
        IF rAlm_TankPress_DebLL_ms >= 50.0 THEN
            bAlm_TankPress_LL := TRUE;
            bAlm_TankPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_TankPress_Voted >= (1.2000 + 0.0500)) THEN
        rAlm_TankPress_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_TankPress_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_TankPress_HH := FALSE; bAlm_TankPress_H := FALSE;
    bAlm_TankPress_L := FALSE;  bAlm_TankPress_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_TankPress_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Product Aseptic Tank Temperature [deg C] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_TankTemp_Shelved := TRUE;
ELSE
    bAlm_TankTemp_Shelved := FALSE;
END_IF;

IF (NOT bAlm_TankTemp_Shelved) THEN
    IF (rTMR_TankTemp_Voted >= 12.0000) THEN
        rAlm_TankTemp_DebHH_ms := rAlm_TankTemp_DebHH_ms + rScanTime_ms;
        IF rAlm_TankTemp_DebHH_ms >= 100.0 THEN
            bAlm_TankTemp_HH := TRUE;
            bAlm_TankTemp_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_TankTemp_Voted <= (12.0000 - 0.5000)) THEN
        rAlm_TankTemp_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_TankTemp_HH := FALSE;
        END_IF;
    END_IF;

    IF (rTMR_TankTemp_Voted >= 8.0000) THEN
        rAlm_TankTemp_DebH_ms := rAlm_TankTemp_DebH_ms + rScanTime_ms;
        IF rAlm_TankTemp_DebH_ms >= 300.0 THEN
            bAlm_TankTemp_H := TRUE;
            bAlm_TankTemp_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_TankTemp_Voted <= (8.0000 - 0.5000)) THEN
        rAlm_TankTemp_DebH_ms := 0.0;
        bAlm_TankTemp_H := FALSE;
    END_IF;

    IF (rTMR_TankTemp_Voted <= 1.5000) THEN
        rAlm_TankTemp_DebL_ms := rAlm_TankTemp_DebL_ms + rScanTime_ms;
        IF rAlm_TankTemp_DebL_ms >= 300.0 THEN
            bAlm_TankTemp_L := TRUE;
            bAlm_TankTemp_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_TankTemp_Voted >= (1.5000 + 0.5000)) THEN
        rAlm_TankTemp_DebL_ms := 0.0;
        bAlm_TankTemp_L := FALSE;
    END_IF;
    IF (rTMR_TankTemp_Voted <= 0.5000) THEN
        rAlm_TankTemp_DebLL_ms := rAlm_TankTemp_DebLL_ms + rScanTime_ms;
        IF rAlm_TankTemp_DebLL_ms >= 100.0 THEN
            bAlm_TankTemp_LL := TRUE;
            bAlm_TankTemp_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_TankTemp_Voted >= (0.5000 + 0.5000)) THEN
        rAlm_TankTemp_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_TankTemp_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_TankTemp_HH := FALSE; bAlm_TankTemp_H := FALSE;
    bAlm_TankTemp_L := FALSE;  bAlm_TankTemp_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_TankTemp_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Aseptic Isolator Differential Overpressure [Pa] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_IsolatorPress_Shelved := TRUE;
ELSE
    bAlm_IsolatorPress_Shelved := FALSE;
END_IF;

IF (NOT bAlm_IsolatorPress_Shelved) THEN
    IF (rTMR_IsolatorPress_Voted >= 85.0000) THEN
        rAlm_IsolatorPress_DebHH_ms := rAlm_IsolatorPress_DebHH_ms + rScanTime_ms;
        IF rAlm_IsolatorPress_DebHH_ms >= 50.0 THEN
            bAlm_IsolatorPress_HH := TRUE;
            bAlm_IsolatorPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_IsolatorPress_Voted <= (85.0000 - 2.0000)) THEN
        rAlm_IsolatorPress_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_IsolatorPress_HH := FALSE;
        END_IF;
    END_IF;

    IF (rTMR_IsolatorPress_Voted >= 65.0000) THEN
        rAlm_IsolatorPress_DebH_ms := rAlm_IsolatorPress_DebH_ms + rScanTime_ms;
        IF rAlm_IsolatorPress_DebH_ms >= 100.0 THEN
            bAlm_IsolatorPress_H := TRUE;
            bAlm_IsolatorPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_IsolatorPress_Voted <= (65.0000 - 2.0000)) THEN
        rAlm_IsolatorPress_DebH_ms := 0.0;
        bAlm_IsolatorPress_H := FALSE;
    END_IF;

    IF (rTMR_IsolatorPress_Voted <= 25.0000) THEN
        rAlm_IsolatorPress_DebL_ms := rAlm_IsolatorPress_DebL_ms + rScanTime_ms;
        IF rAlm_IsolatorPress_DebL_ms >= 100.0 THEN
            bAlm_IsolatorPress_L := TRUE;
            bAlm_IsolatorPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_IsolatorPress_Voted >= (25.0000 + 2.0000)) THEN
        rAlm_IsolatorPress_DebL_ms := 0.0;
        bAlm_IsolatorPress_L := FALSE;
    END_IF;
    IF (rTMR_IsolatorPress_Voted <= 15.0000) THEN
        rAlm_IsolatorPress_DebLL_ms := rAlm_IsolatorPress_DebLL_ms + rScanTime_ms;
        IF rAlm_IsolatorPress_DebLL_ms >= 50.0 THEN
            bAlm_IsolatorPress_LL := TRUE;
            bAlm_IsolatorPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_IsolatorPress_Voted >= (15.0000 + 2.0000)) THEN
        rAlm_IsolatorPress_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_IsolatorPress_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_IsolatorPress_HH := FALSE; bAlm_IsolatorPress_H := FALSE;
    bAlm_IsolatorPress_L := FALSE;  bAlm_IsolatorPress_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_IsolatorPress_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: LN2 Cryogenic Header Supply Pressure [bar] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_LN2Press_Shelved := TRUE;
ELSE
    bAlm_LN2Press_Shelved := FALSE;
END_IF;

IF (NOT bAlm_LN2Press_Shelved) THEN
    IF (rTMR_LN2HeaderPress_Voted >= 1.6000) THEN
        rAlm_LN2Press_DebHH_ms := rAlm_LN2Press_DebHH_ms + rScanTime_ms;
        IF rAlm_LN2Press_DebHH_ms >= 80.0 THEN
            bAlm_LN2Press_HH := TRUE;
            bAlm_LN2Press_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_LN2HeaderPress_Voted <= (1.6000 - 0.0400)) THEN
        rAlm_LN2Press_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_LN2Press_HH := FALSE;
        END_IF;
    END_IF;

    IF (rTMR_LN2HeaderPress_Voted >= 1.2000) THEN
        rAlm_LN2Press_DebH_ms := rAlm_LN2Press_DebH_ms + rScanTime_ms;
        IF rAlm_LN2Press_DebH_ms >= 200.0 THEN
            bAlm_LN2Press_H := TRUE;
            bAlm_LN2Press_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_LN2HeaderPress_Voted <= (1.2000 - 0.0400)) THEN
        rAlm_LN2Press_DebH_ms := 0.0;
        bAlm_LN2Press_H := FALSE;
    END_IF;

    IF (rTMR_LN2HeaderPress_Voted <= 0.5500) THEN
        rAlm_LN2Press_DebL_ms := rAlm_LN2Press_DebL_ms + rScanTime_ms;
        IF rAlm_LN2Press_DebL_ms >= 200.0 THEN
            bAlm_LN2Press_L := TRUE;
            bAlm_LN2Press_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_LN2HeaderPress_Voted >= (0.5500 + 0.0400)) THEN
        rAlm_LN2Press_DebL_ms := 0.0;
        bAlm_LN2Press_L := FALSE;
    END_IF;
    IF (rTMR_LN2HeaderPress_Voted <= 0.3500) THEN
        rAlm_LN2Press_DebLL_ms := rAlm_LN2Press_DebLL_ms + rScanTime_ms;
        IF rAlm_LN2Press_DebLL_ms >= 80.0 THEN
            bAlm_LN2Press_LL := TRUE;
            bAlm_LN2Press_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_LN2HeaderPress_Voted >= (0.3500 + 0.0400)) THEN
        rAlm_LN2Press_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_LN2Press_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_LN2Press_HH := FALSE; bAlm_LN2Press_H := FALSE;
    bAlm_LN2Press_L := FALSE;  bAlm_LN2Press_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_LN2Press_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Post-Cap Internal Bottle Pressure [bar] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_HeadPress_Shelved := TRUE;
ELSE
    bAlm_HeadPress_Shelved := FALSE;
END_IF;

IF (NOT bAlm_HeadPress_Shelved) THEN
    IF (rTMR_PostCapHeadspace_Voted >= 2.2000) THEN
        rAlm_HeadPress_DebHH_ms := rAlm_HeadPress_DebHH_ms + rScanTime_ms;
        IF rAlm_HeadPress_DebHH_ms >= 30.0 THEN
            bAlm_HeadPress_HH := TRUE;
            bAlm_HeadPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_PostCapHeadspace_Voted <= (2.2000 - 0.0500)) THEN
        rAlm_HeadPress_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_HeadPress_HH := FALSE;
        END_IF;
    END_IF;

    IF (rTMR_PostCapHeadspace_Voted >= 1.7000) THEN
        rAlm_HeadPress_DebH_ms := rAlm_HeadPress_DebH_ms + rScanTime_ms;
        IF rAlm_HeadPress_DebH_ms >= 100.0 THEN
            bAlm_HeadPress_H := TRUE;
            bAlm_HeadPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_PostCapHeadspace_Voted <= (1.7000 - 0.0500)) THEN
        rAlm_HeadPress_DebH_ms := 0.0;
        bAlm_HeadPress_H := FALSE;
    END_IF;

    IF (rTMR_PostCapHeadspace_Voted <= 0.8500) THEN
        rAlm_HeadPress_DebL_ms := rAlm_HeadPress_DebL_ms + rScanTime_ms;
        IF rAlm_HeadPress_DebL_ms >= 100.0 THEN
            bAlm_HeadPress_L := TRUE;
            bAlm_HeadPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_PostCapHeadspace_Voted >= (0.8500 + 0.0500)) THEN
        rAlm_HeadPress_DebL_ms := 0.0;
        bAlm_HeadPress_L := FALSE;
    END_IF;
    IF (rTMR_PostCapHeadspace_Voted <= 0.5000) THEN
        rAlm_HeadPress_DebLL_ms := rAlm_HeadPress_DebLL_ms + rScanTime_ms;
        IF rAlm_HeadPress_DebLL_ms >= 30.0 THEN
            bAlm_HeadPress_LL := TRUE;
            bAlm_HeadPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_PostCapHeadspace_Voted >= (0.5000 + 0.0500)) THEN
        rAlm_HeadPress_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_HeadPress_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_HeadPress_HH := FALSE; bAlm_HeadPress_H := FALSE;
    bAlm_HeadPress_L := FALSE;  bAlm_HeadPress_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_HeadPress_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Residual Headspace Oxygen Concentration [%] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_HeadO2_Shelved := TRUE;
ELSE
    bAlm_HeadO2_Shelved := FALSE;
END_IF;

IF (NOT bAlm_HeadO2_Shelved) THEN
    IF (rLaserHeadspaceO2_pct >= 1.2000) THEN
        rAlm_HeadO2_DebHH_ms := rAlm_HeadO2_DebHH_ms + rScanTime_ms;
        IF rAlm_HeadO2_DebHH_ms >= 50.0 THEN
            bAlm_HeadO2_HH := TRUE;
            bAlm_HeadO2_Ack := FALSE;
        END_IF;
    ELSIF (rLaserHeadspaceO2_pct <= (1.2000 - 0.0300)) THEN
        rAlm_HeadO2_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_HeadO2_HH := FALSE;
        END_IF;
    END_IF;

    IF (rLaserHeadspaceO2_pct >= 0.5000) THEN
        rAlm_HeadO2_DebH_ms := rAlm_HeadO2_DebH_ms + rScanTime_ms;
        IF rAlm_HeadO2_DebH_ms >= 150.0 THEN
            bAlm_HeadO2_H := TRUE;
            bAlm_HeadO2_Ack := FALSE;
        END_IF;
    ELSIF (rLaserHeadspaceO2_pct <= (0.5000 - 0.0300)) THEN
        rAlm_HeadO2_DebH_ms := 0.0;
        bAlm_HeadO2_H := FALSE;
    END_IF;

    IF (rLaserHeadspaceO2_pct <= -0.1000) THEN
        rAlm_HeadO2_DebL_ms := rAlm_HeadO2_DebL_ms + rScanTime_ms;
        IF rAlm_HeadO2_DebL_ms >= 150.0 THEN
            bAlm_HeadO2_L := TRUE;
            bAlm_HeadO2_Ack := FALSE;
        END_IF;
    ELSIF (rLaserHeadspaceO2_pct >= (-0.1000 + 0.0300)) THEN
        rAlm_HeadO2_DebL_ms := 0.0;
        bAlm_HeadO2_L := FALSE;
    END_IF;
    IF (rLaserHeadspaceO2_pct <= -0.5000) THEN
        rAlm_HeadO2_DebLL_ms := rAlm_HeadO2_DebLL_ms + rScanTime_ms;
        IF rAlm_HeadO2_DebLL_ms >= 50.0 THEN
            bAlm_HeadO2_LL := TRUE;
            bAlm_HeadO2_Ack := FALSE;
        END_IF;
    ELSIF (rLaserHeadspaceO2_pct >= (-0.5000 + 0.0300)) THEN
        rAlm_HeadO2_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_HeadO2_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_HeadO2_HH := FALSE; bAlm_HeadO2_H := FALSE;
    bAlm_HeadO2_L := FALSE;  bAlm_HeadO2_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_HeadO2_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: CIP/SIP Return Line Temperature [deg C] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_CIPTemp_Shelved := TRUE;
ELSE
    bAlm_CIPTemp_Shelved := FALSE;
END_IF;

IF (NOT bAlm_CIPTemp_Shelved) THEN
    IF (rTMR_CIPReturnTemp_Voted >= 140.0000) THEN
        rAlm_CIPTemp_DebHH_ms := rAlm_CIPTemp_DebHH_ms + rScanTime_ms;
        IF rAlm_CIPTemp_DebHH_ms >= 200.0 THEN
            bAlm_CIPTemp_HH := TRUE;
            bAlm_CIPTemp_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_CIPReturnTemp_Voted <= (140.0000 - 1.5000)) THEN
        rAlm_CIPTemp_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_CIPTemp_HH := FALSE;
        END_IF;
    END_IF;

    IF (rTMR_CIPReturnTemp_Voted >= 125.0000) THEN
        rAlm_CIPTemp_DebH_ms := rAlm_CIPTemp_DebH_ms + rScanTime_ms;
        IF rAlm_CIPTemp_DebH_ms >= 500.0 THEN
            bAlm_CIPTemp_H := TRUE;
            bAlm_CIPTemp_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_CIPReturnTemp_Voted <= (125.0000 - 1.5000)) THEN
        rAlm_CIPTemp_DebH_ms := 0.0;
        bAlm_CIPTemp_H := FALSE;
    END_IF;

    IF (rTMR_CIPReturnTemp_Voted <= 15.0000) THEN
        rAlm_CIPTemp_DebL_ms := rAlm_CIPTemp_DebL_ms + rScanTime_ms;
        IF rAlm_CIPTemp_DebL_ms >= 500.0 THEN
            bAlm_CIPTemp_L := TRUE;
            bAlm_CIPTemp_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_CIPReturnTemp_Voted >= (15.0000 + 1.5000)) THEN
        rAlm_CIPTemp_DebL_ms := 0.0;
        bAlm_CIPTemp_L := FALSE;
    END_IF;
    IF (rTMR_CIPReturnTemp_Voted <= 8.0000) THEN
        rAlm_CIPTemp_DebLL_ms := rAlm_CIPTemp_DebLL_ms + rScanTime_ms;
        IF rAlm_CIPTemp_DebLL_ms >= 200.0 THEN
            bAlm_CIPTemp_LL := TRUE;
            bAlm_CIPTemp_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_CIPReturnTemp_Voted >= (8.0000 + 1.5000)) THEN
        rAlm_CIPTemp_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_CIPTemp_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_CIPTemp_HH := FALSE; bAlm_CIPTemp_H := FALSE;
    bAlm_CIPTemp_L := FALSE;  bAlm_CIPTemp_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_CIPTemp_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: CIP Return Cleaning Conductivity [mS/cm] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_CIPCond_Shelved := TRUE;
ELSE
    bAlm_CIPCond_Shelved := FALSE;
END_IF;

IF (NOT bAlm_CIPCond_Shelved) THEN
    IF (rCIPConductivity_mS_cm >= 120.0000) THEN
        rAlm_CIPCond_DebHH_ms := rAlm_CIPCond_DebHH_ms + rScanTime_ms;
        IF rAlm_CIPCond_DebHH_ms >= 300.0 THEN
            bAlm_CIPCond_HH := TRUE;
            bAlm_CIPCond_Ack := FALSE;
        END_IF;
    ELSIF (rCIPConductivity_mS_cm <= (120.0000 - 2.0000)) THEN
        rAlm_CIPCond_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_CIPCond_HH := FALSE;
        END_IF;
    END_IF;

    IF (rCIPConductivity_mS_cm >= 95.0000) THEN
        rAlm_CIPCond_DebH_ms := rAlm_CIPCond_DebH_ms + rScanTime_ms;
        IF rAlm_CIPCond_DebH_ms >= 800.0 THEN
            bAlm_CIPCond_H := TRUE;
            bAlm_CIPCond_Ack := FALSE;
        END_IF;
    ELSIF (rCIPConductivity_mS_cm <= (95.0000 - 2.0000)) THEN
        rAlm_CIPCond_DebH_ms := 0.0;
        bAlm_CIPCond_H := FALSE;
    END_IF;

    IF (rCIPConductivity_mS_cm <= 50.0000) THEN
        rAlm_CIPCond_DebL_ms := rAlm_CIPCond_DebL_ms + rScanTime_ms;
        IF rAlm_CIPCond_DebL_ms >= 800.0 THEN
            bAlm_CIPCond_L := TRUE;
            bAlm_CIPCond_Ack := FALSE;
        END_IF;
    ELSIF (rCIPConductivity_mS_cm >= (50.0000 + 2.0000)) THEN
        rAlm_CIPCond_DebL_ms := 0.0;
        bAlm_CIPCond_L := FALSE;
    END_IF;
    IF (rCIPConductivity_mS_cm <= 25.0000) THEN
        rAlm_CIPCond_DebLL_ms := rAlm_CIPCond_DebLL_ms + rScanTime_ms;
        IF rAlm_CIPCond_DebLL_ms >= 300.0 THEN
            bAlm_CIPCond_LL := TRUE;
            bAlm_CIPCond_Ack := FALSE;
        END_IF;
    ELSIF (rCIPConductivity_mS_cm >= (25.0000 + 2.0000)) THEN
        rAlm_CIPCond_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_CIPCond_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_CIPCond_HH := FALSE; bAlm_CIPCond_H := FALSE;
    bAlm_CIPCond_L := FALSE;  bAlm_CIPCond_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_CIPCond_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Pneumatic Dummy Cup Clamping Pressure [bar] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_DummyCupAir_Shelved := TRUE;
ELSE
    bAlm_DummyCupAir_Shelved := FALSE;
END_IF;

IF (NOT bAlm_DummyCupAir_Shelved) THEN
    IF (rDummyCupSealAir_bar >= 7.0000) THEN
        rAlm_DummyCupAir_DebHH_ms := rAlm_DummyCupAir_DebHH_ms + rScanTime_ms;
        IF rAlm_DummyCupAir_DebHH_ms >= 100.0 THEN
            bAlm_DummyCupAir_HH := TRUE;
            bAlm_DummyCupAir_Ack := FALSE;
        END_IF;
    ELSIF (rDummyCupSealAir_bar <= (7.0000 - 0.1500)) THEN
        rAlm_DummyCupAir_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_DummyCupAir_HH := FALSE;
        END_IF;
    END_IF;

    IF (rDummyCupSealAir_bar >= 6.2000) THEN
        rAlm_DummyCupAir_DebH_ms := rAlm_DummyCupAir_DebH_ms + rScanTime_ms;
        IF rAlm_DummyCupAir_DebH_ms >= 300.0 THEN
            bAlm_DummyCupAir_H := TRUE;
            bAlm_DummyCupAir_Ack := FALSE;
        END_IF;
    ELSIF (rDummyCupSealAir_bar <= (6.2000 - 0.1500)) THEN
        rAlm_DummyCupAir_DebH_ms := 0.0;
        bAlm_DummyCupAir_H := FALSE;
    END_IF;

    IF (rDummyCupSealAir_bar <= 4.0000) THEN
        rAlm_DummyCupAir_DebL_ms := rAlm_DummyCupAir_DebL_ms + rScanTime_ms;
        IF rAlm_DummyCupAir_DebL_ms >= 300.0 THEN
            bAlm_DummyCupAir_L := TRUE;
            bAlm_DummyCupAir_Ack := FALSE;
        END_IF;
    ELSIF (rDummyCupSealAir_bar >= (4.0000 + 0.1500)) THEN
        rAlm_DummyCupAir_DebL_ms := 0.0;
        bAlm_DummyCupAir_L := FALSE;
    END_IF;
    IF (rDummyCupSealAir_bar <= 3.2000) THEN
        rAlm_DummyCupAir_DebLL_ms := rAlm_DummyCupAir_DebLL_ms + rScanTime_ms;
        IF rAlm_DummyCupAir_DebLL_ms >= 100.0 THEN
            bAlm_DummyCupAir_LL := TRUE;
            bAlm_DummyCupAir_Ack := FALSE;
        END_IF;
    ELSIF (rDummyCupSealAir_bar >= (3.2000 + 0.1500)) THEN
        rAlm_DummyCupAir_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_DummyCupAir_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_DummyCupAir_HH := FALSE; bAlm_DummyCupAir_H := FALSE;
    bAlm_DummyCupAir_L := FALSE;  bAlm_DummyCupAir_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_DummyCupAir_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Isolator Sterile HEPA Filter Differential Pressure [Pa] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_HEPADP_Shelved := TRUE;
ELSE
    bAlm_HEPADP_Shelved := FALSE;
END_IF;

IF (NOT bAlm_HEPADP_Shelved) THEN
    IF (rHEPAFilterDiffPress_Pa >= 250.0000) THEN
        rAlm_HEPADP_DebHH_ms := rAlm_HEPADP_DebHH_ms + rScanTime_ms;
        IF rAlm_HEPADP_DebHH_ms >= 500.0 THEN
            bAlm_HEPADP_HH := TRUE;
            bAlm_HEPADP_Ack := FALSE;
        END_IF;
    ELSIF (rHEPAFilterDiffPress_Pa <= (250.0000 - 5.0000)) THEN
        rAlm_HEPADP_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_HEPADP_HH := FALSE;
        END_IF;
    END_IF;

    IF (rHEPAFilterDiffPress_Pa >= 200.0000) THEN
        rAlm_HEPADP_DebH_ms := rAlm_HEPADP_DebH_ms + rScanTime_ms;
        IF rAlm_HEPADP_DebH_ms >= 1500.0 THEN
            bAlm_HEPADP_H := TRUE;
            bAlm_HEPADP_Ack := FALSE;
        END_IF;
    ELSIF (rHEPAFilterDiffPress_Pa <= (200.0000 - 5.0000)) THEN
        rAlm_HEPADP_DebH_ms := 0.0;
        bAlm_HEPADP_H := FALSE;
    END_IF;

    IF (rHEPAFilterDiffPress_Pa <= 80.0000) THEN
        rAlm_HEPADP_DebL_ms := rAlm_HEPADP_DebL_ms + rScanTime_ms;
        IF rAlm_HEPADP_DebL_ms >= 1500.0 THEN
            bAlm_HEPADP_L := TRUE;
            bAlm_HEPADP_Ack := FALSE;
        END_IF;
    ELSIF (rHEPAFilterDiffPress_Pa >= (80.0000 + 5.0000)) THEN
        rAlm_HEPADP_DebL_ms := 0.0;
        bAlm_HEPADP_L := FALSE;
    END_IF;
    IF (rHEPAFilterDiffPress_Pa <= 50.0000) THEN
        rAlm_HEPADP_DebLL_ms := rAlm_HEPADP_DebLL_ms + rScanTime_ms;
        IF rAlm_HEPADP_DebLL_ms >= 500.0 THEN
            bAlm_HEPADP_LL := TRUE;
            bAlm_HEPADP_Ack := FALSE;
        END_IF;
    ELSIF (rHEPAFilterDiffPress_Pa >= (50.0000 + 5.0000)) THEN
        rAlm_HEPADP_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_HEPADP_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_HEPADP_HH := FALSE; bAlm_HEPADP_H := FALSE;
    bAlm_HEPADP_L := FALSE;  bAlm_HEPADP_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_HEPADP_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Vaporized H2O2 Sterilization Concentration [ppm] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_VHPConc_Shelved := TRUE;
ELSE
    bAlm_VHPConc_Shelved := FALSE;
END_IF;

IF (NOT bAlm_VHPConc_Shelved) THEN
    IF (rVHPConcentration_ppm >= 450.0000) THEN
        rAlm_VHPConc_DebHH_ms := rAlm_VHPConc_DebHH_ms + rScanTime_ms;
        IF rAlm_VHPConc_DebHH_ms >= 200.0 THEN
            bAlm_VHPConc_HH := TRUE;
            bAlm_VHPConc_Ack := FALSE;
        END_IF;
    ELSIF (rVHPConcentration_ppm <= (450.0000 - 10.0000)) THEN
        rAlm_VHPConc_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_VHPConc_HH := FALSE;
        END_IF;
    END_IF;

    IF (rVHPConcentration_ppm >= 350.0000) THEN
        rAlm_VHPConc_DebH_ms := rAlm_VHPConc_DebH_ms + rScanTime_ms;
        IF rAlm_VHPConc_DebH_ms >= 600.0 THEN
            bAlm_VHPConc_H := TRUE;
            bAlm_VHPConc_Ack := FALSE;
        END_IF;
    ELSIF (rVHPConcentration_ppm <= (350.0000 - 10.0000)) THEN
        rAlm_VHPConc_DebH_ms := 0.0;
        bAlm_VHPConc_H := FALSE;
    END_IF;

    IF (rVHPConcentration_ppm <= 150.0000) THEN
        rAlm_VHPConc_DebL_ms := rAlm_VHPConc_DebL_ms + rScanTime_ms;
        IF rAlm_VHPConc_DebL_ms >= 600.0 THEN
            bAlm_VHPConc_L := TRUE;
            bAlm_VHPConc_Ack := FALSE;
        END_IF;
    ELSIF (rVHPConcentration_ppm >= (150.0000 + 10.0000)) THEN
        rAlm_VHPConc_DebL_ms := 0.0;
        bAlm_VHPConc_L := FALSE;
    END_IF;
    IF (rVHPConcentration_ppm <= 50.0000) THEN
        rAlm_VHPConc_DebLL_ms := rAlm_VHPConc_DebLL_ms + rScanTime_ms;
        IF rAlm_VHPConc_DebLL_ms >= 200.0 THEN
            bAlm_VHPConc_LL := TRUE;
            bAlm_VHPConc_Ack := FALSE;
        END_IF;
    ELSIF (rVHPConcentration_ppm >= (50.0000 + 10.0000)) THEN
        rAlm_VHPConc_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_VHPConc_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_VHPConc_HH := FALSE; bAlm_VHPConc_H := FALSE;
    bAlm_VHPConc_L := FALSE;  bAlm_VHPConc_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_VHPConc_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Saturated Culinary Steam Utility Pressure [bar] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_SteamPress_Shelved := TRUE;
ELSE
    bAlm_SteamPress_Shelved := FALSE;
END_IF;

IF (NOT bAlm_SteamPress_Shelved) THEN
    IF (rSteamSupplyPress_bar >= 4.5000) THEN
        rAlm_SteamPress_DebHH_ms := rAlm_SteamPress_DebHH_ms + rScanTime_ms;
        IF rAlm_SteamPress_DebHH_ms >= 100.0 THEN
            bAlm_SteamPress_HH := TRUE;
            bAlm_SteamPress_Ack := FALSE;
        END_IF;
    ELSIF (rSteamSupplyPress_bar <= (4.5000 - 0.1000)) THEN
        rAlm_SteamPress_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_SteamPress_HH := FALSE;
        END_IF;
    END_IF;

    IF (rSteamSupplyPress_bar >= 3.8000) THEN
        rAlm_SteamPress_DebH_ms := rAlm_SteamPress_DebH_ms + rScanTime_ms;
        IF rAlm_SteamPress_DebH_ms >= 300.0 THEN
            bAlm_SteamPress_H := TRUE;
            bAlm_SteamPress_Ack := FALSE;
        END_IF;
    ELSIF (rSteamSupplyPress_bar <= (3.8000 - 0.1000)) THEN
        rAlm_SteamPress_DebH_ms := 0.0;
        bAlm_SteamPress_H := FALSE;
    END_IF;

    IF (rSteamSupplyPress_bar <= 2.2000) THEN
        rAlm_SteamPress_DebL_ms := rAlm_SteamPress_DebL_ms + rScanTime_ms;
        IF rAlm_SteamPress_DebL_ms >= 300.0 THEN
            bAlm_SteamPress_L := TRUE;
            bAlm_SteamPress_Ack := FALSE;
        END_IF;
    ELSIF (rSteamSupplyPress_bar >= (2.2000 + 0.1000)) THEN
        rAlm_SteamPress_DebL_ms := 0.0;
        bAlm_SteamPress_L := FALSE;
    END_IF;
    IF (rSteamSupplyPress_bar <= 1.8000) THEN
        rAlm_SteamPress_DebLL_ms := rAlm_SteamPress_DebLL_ms + rScanTime_ms;
        IF rAlm_SteamPress_DebLL_ms >= 100.0 THEN
            bAlm_SteamPress_LL := TRUE;
            bAlm_SteamPress_Ack := FALSE;
        END_IF;
    ELSIF (rSteamSupplyPress_bar >= (1.8000 + 0.1000)) THEN
        rAlm_SteamPress_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_SteamPress_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_SteamPress_HH := FALSE; bAlm_SteamPress_H := FALSE;
    bAlm_SteamPress_L := FALSE;  bAlm_SteamPress_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_SteamPress_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Infeed Starwheel Optical Bottle Flow [bph] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_InfeedFlow_Shelved := TRUE;
ELSE
    bAlm_InfeedFlow_Shelved := FALSE;
END_IF;

IF (NOT bAlm_InfeedFlow_Shelved) THEN
    IF (rInfeedBottleFlow_bph >= 65000.0000) THEN
        rAlm_InfeedFlow_DebHH_ms := rAlm_InfeedFlow_DebHH_ms + rScanTime_ms;
        IF rAlm_InfeedFlow_DebHH_ms >= 100.0 THEN
            bAlm_InfeedFlow_HH := TRUE;
            bAlm_InfeedFlow_Ack := FALSE;
        END_IF;
    ELSIF (rInfeedBottleFlow_bph <= (65000.0000 - 1000.0000)) THEN
        rAlm_InfeedFlow_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_InfeedFlow_HH := FALSE;
        END_IF;
    END_IF;

    IF (rInfeedBottleFlow_bph >= 62000.0000) THEN
        rAlm_InfeedFlow_DebH_ms := rAlm_InfeedFlow_DebH_ms + rScanTime_ms;
        IF rAlm_InfeedFlow_DebH_ms >= 400.0 THEN
            bAlm_InfeedFlow_H := TRUE;
            bAlm_InfeedFlow_Ack := FALSE;
        END_IF;
    ELSIF (rInfeedBottleFlow_bph <= (62000.0000 - 1000.0000)) THEN
        rAlm_InfeedFlow_DebH_ms := 0.0;
        bAlm_InfeedFlow_H := FALSE;
    END_IF;

    IF (rInfeedBottleFlow_bph <= 30000.0000) THEN
        rAlm_InfeedFlow_DebL_ms := rAlm_InfeedFlow_DebL_ms + rScanTime_ms;
        IF rAlm_InfeedFlow_DebL_ms >= 400.0 THEN
            bAlm_InfeedFlow_L := TRUE;
            bAlm_InfeedFlow_Ack := FALSE;
        END_IF;
    ELSIF (rInfeedBottleFlow_bph >= (30000.0000 + 1000.0000)) THEN
        rAlm_InfeedFlow_DebL_ms := 0.0;
        bAlm_InfeedFlow_L := FALSE;
    END_IF;
    IF (rInfeedBottleFlow_bph <= 15000.0000) THEN
        rAlm_InfeedFlow_DebLL_ms := rAlm_InfeedFlow_DebLL_ms + rScanTime_ms;
        IF rAlm_InfeedFlow_DebLL_ms >= 100.0 THEN
            bAlm_InfeedFlow_LL := TRUE;
            bAlm_InfeedFlow_Ack := FALSE;
        END_IF;
    ELSIF (rInfeedBottleFlow_bph >= (15000.0000 + 1000.0000)) THEN
        rAlm_InfeedFlow_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_InfeedFlow_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_InfeedFlow_HH := FALSE; bAlm_InfeedFlow_H := FALSE;
    bAlm_InfeedFlow_L := FALSE;  bAlm_InfeedFlow_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_InfeedFlow_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Downstream Rotary Capper Synchronized Speed [bph] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_CapperSpd_Shelved := TRUE;
ELSE
    bAlm_CapperSpd_Shelved := FALSE;
END_IF;

IF (NOT bAlm_CapperSpd_Shelved) THEN
    IF (rDownstreamCapperSpeed_bph >= 65000.0000) THEN
        rAlm_CapperSpd_DebHH_ms := rAlm_CapperSpd_DebHH_ms + rScanTime_ms;
        IF rAlm_CapperSpd_DebHH_ms >= 100.0 THEN
            bAlm_CapperSpd_HH := TRUE;
            bAlm_CapperSpd_Ack := FALSE;
        END_IF;
    ELSIF (rDownstreamCapperSpeed_bph <= (65000.0000 - 1000.0000)) THEN
        rAlm_CapperSpd_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_CapperSpd_HH := FALSE;
        END_IF;
    END_IF;

    IF (rDownstreamCapperSpeed_bph >= 62000.0000) THEN
        rAlm_CapperSpd_DebH_ms := rAlm_CapperSpd_DebH_ms + rScanTime_ms;
        IF rAlm_CapperSpd_DebH_ms >= 400.0 THEN
            bAlm_CapperSpd_H := TRUE;
            bAlm_CapperSpd_Ack := FALSE;
        END_IF;
    ELSIF (rDownstreamCapperSpeed_bph <= (62000.0000 - 1000.0000)) THEN
        rAlm_CapperSpd_DebH_ms := 0.0;
        bAlm_CapperSpd_H := FALSE;
    END_IF;

    IF (rDownstreamCapperSpeed_bph <= 30000.0000) THEN
        rAlm_CapperSpd_DebL_ms := rAlm_CapperSpd_DebL_ms + rScanTime_ms;
        IF rAlm_CapperSpd_DebL_ms >= 400.0 THEN
            bAlm_CapperSpd_L := TRUE;
            bAlm_CapperSpd_Ack := FALSE;
        END_IF;
    ELSIF (rDownstreamCapperSpeed_bph >= (30000.0000 + 1000.0000)) THEN
        rAlm_CapperSpd_DebL_ms := 0.0;
        bAlm_CapperSpd_L := FALSE;
    END_IF;
    IF (rDownstreamCapperSpeed_bph <= 15000.0000) THEN
        rAlm_CapperSpd_DebLL_ms := rAlm_CapperSpd_DebLL_ms + rScanTime_ms;
        IF rAlm_CapperSpd_DebLL_ms >= 100.0 THEN
            bAlm_CapperSpd_LL := TRUE;
            bAlm_CapperSpd_Ack := FALSE;
        END_IF;
    ELSIF (rDownstreamCapperSpeed_bph >= (15000.0000 + 1000.0000)) THEN
        rAlm_CapperSpd_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_CapperSpd_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_CapperSpd_HH := FALSE; bAlm_CapperSpd_H := FALSE;
    bAlm_CapperSpd_L := FALSE;  bAlm_CapperSpd_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_CapperSpd_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Bulk Liquid Nitrogen Tank Level [%] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_LN2Level_Shelved := TRUE;
ELSE
    bAlm_LN2Level_Shelved := FALSE;
END_IF;

IF (NOT bAlm_LN2Level_Shelved) THEN
    IF (rLN2SupplyTankLevel_pct >= 95.0000) THEN
        rAlm_LN2Level_DebHH_ms := rAlm_LN2Level_DebHH_ms + rScanTime_ms;
        IF rAlm_LN2Level_DebHH_ms >= 500.0 THEN
            bAlm_LN2Level_HH := TRUE;
            bAlm_LN2Level_Ack := FALSE;
        END_IF;
    ELSIF (rLN2SupplyTankLevel_pct <= (95.0000 - 1.5000)) THEN
        rAlm_LN2Level_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_LN2Level_HH := FALSE;
        END_IF;
    END_IF;

    IF (rLN2SupplyTankLevel_pct >= 90.0000) THEN
        rAlm_LN2Level_DebH_ms := rAlm_LN2Level_DebH_ms + rScanTime_ms;
        IF rAlm_LN2Level_DebH_ms >= 2000.0 THEN
            bAlm_LN2Level_H := TRUE;
            bAlm_LN2Level_Ack := FALSE;
        END_IF;
    ELSIF (rLN2SupplyTankLevel_pct <= (90.0000 - 1.5000)) THEN
        rAlm_LN2Level_DebH_ms := 0.0;
        bAlm_LN2Level_H := FALSE;
    END_IF;

    IF (rLN2SupplyTankLevel_pct <= 25.0000) THEN
        rAlm_LN2Level_DebL_ms := rAlm_LN2Level_DebL_ms + rScanTime_ms;
        IF rAlm_LN2Level_DebL_ms >= 2000.0 THEN
            bAlm_LN2Level_L := TRUE;
            bAlm_LN2Level_Ack := FALSE;
        END_IF;
    ELSIF (rLN2SupplyTankLevel_pct >= (25.0000 + 1.5000)) THEN
        rAlm_LN2Level_DebL_ms := 0.0;
        bAlm_LN2Level_L := FALSE;
    END_IF;
    IF (rLN2SupplyTankLevel_pct <= 15.0000) THEN
        rAlm_LN2Level_DebLL_ms := rAlm_LN2Level_DebLL_ms + rScanTime_ms;
        IF rAlm_LN2Level_DebLL_ms >= 500.0 THEN
            bAlm_LN2Level_LL := TRUE;
            bAlm_LN2Level_Ack := FALSE;
        END_IF;
    ELSIF (rLN2SupplyTankLevel_pct >= (15.0000 + 1.5000)) THEN
        rAlm_LN2Level_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_LN2Level_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_LN2Level_HH := FALSE; bAlm_LN2Level_H := FALSE;
    bAlm_LN2Level_L := FALSE;  bAlm_LN2Level_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_LN2Level_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Carousel Main Drive Turret Servo Torque [Nm] --- *)
IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN
    bAlm_TurretTrq_Shelved := TRUE;
ELSE
    bAlm_TurretTrq_Shelved := FALSE;
END_IF;

IF (NOT bAlm_TurretTrq_Shelved) THEN
    IF ((rCarouselSpeed_rpm * 75.0) >= 1800.0000) THEN
        rAlm_TurretTrq_DebHH_ms := rAlm_TurretTrq_DebHH_ms + rScanTime_ms;
        IF rAlm_TurretTrq_DebHH_ms >= 20.0 THEN
            bAlm_TurretTrq_HH := TRUE;
            bAlm_TurretTrq_Ack := FALSE;
        END_IF;
    ELSIF ((rCarouselSpeed_rpm * 75.0) <= (1800.0000 - 35.0000)) THEN
        rAlm_TurretTrq_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_TurretTrq_HH := FALSE;
        END_IF;
    END_IF;

    IF ((rCarouselSpeed_rpm * 75.0) >= 1450.0000) THEN
        rAlm_TurretTrq_DebH_ms := rAlm_TurretTrq_DebH_ms + rScanTime_ms;
        IF rAlm_TurretTrq_DebH_ms >= 80.0 THEN
            bAlm_TurretTrq_H := TRUE;
            bAlm_TurretTrq_Ack := FALSE;
        END_IF;
    ELSIF ((rCarouselSpeed_rpm * 75.0) <= (1450.0000 - 35.0000)) THEN
        rAlm_TurretTrq_DebH_ms := 0.0;
        bAlm_TurretTrq_H := FALSE;
    END_IF;

    IF ((rCarouselSpeed_rpm * 75.0) <= -200.0000) THEN
        rAlm_TurretTrq_DebL_ms := rAlm_TurretTrq_DebL_ms + rScanTime_ms;
        IF rAlm_TurretTrq_DebL_ms >= 80.0 THEN
            bAlm_TurretTrq_L := TRUE;
            bAlm_TurretTrq_Ack := FALSE;
        END_IF;
    ELSIF ((rCarouselSpeed_rpm * 75.0) >= (-200.0000 + 35.0000)) THEN
        rAlm_TurretTrq_DebL_ms := 0.0;
        bAlm_TurretTrq_L := FALSE;
    END_IF;
    IF ((rCarouselSpeed_rpm * 75.0) <= -500.0000) THEN
        rAlm_TurretTrq_DebLL_ms := rAlm_TurretTrq_DebLL_ms + rScanTime_ms;
        IF rAlm_TurretTrq_DebLL_ms >= 20.0 THEN
            bAlm_TurretTrq_LL := TRUE;
            bAlm_TurretTrq_Ack := FALSE;
        END_IF;
    ELSIF ((rCarouselSpeed_rpm * 75.0) >= (-500.0000 + 35.0000)) THEN
        rAlm_TurretTrq_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_TurretTrq_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_TurretTrq_HH := FALSE; bAlm_TurretTrq_H := FALSE;
    bAlm_TurretTrq_L := FALSE;  bAlm_TurretTrq_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_TurretTrq_Ack := TRUE;
END_IF;

(* --- 5.2 Individual 60-Valve Dosing Defect, Health & Reject Monitoring --- *)
bOutRejectDiverter := FALSE;
(* Carousel Valve 01 Performance & Quality Diagnostics *)
bOutV01_RejectFlag := FALSE;
rV01_PeakDose_mL := rValveDeliveredVol_mL[1];
IF (NOT bValveActive[1]) AND (ePackMLState = 6) THEN
    bAlm_V01_VolHH := rValveDeliveredVol_mL[1] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V01_VolLL := (rValveDeliveredVol_mL[1] > 10.0) AND (rValveDeliveredVol_mL[1] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V01_PistonJam := (rValveDeliveredVol_mL[1] > 50.0) AND (rValvePistonPos_mm[1] < 70.0);
    bAlm_V01_DripLeak := rValveFlowRate_mL_s[1] > 1.2;
    IF bAlm_V01_VolHH OR bAlm_V01_VolLL OR bAlm_V01_PistonJam OR bAlm_V01_DripLeak THEN
        bOutV01_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 02 Performance & Quality Diagnostics *)
bOutV02_RejectFlag := FALSE;
rV02_PeakDose_mL := rValveDeliveredVol_mL[2];
IF (NOT bValveActive[2]) AND (ePackMLState = 6) THEN
    bAlm_V02_VolHH := rValveDeliveredVol_mL[2] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V02_VolLL := (rValveDeliveredVol_mL[2] > 10.0) AND (rValveDeliveredVol_mL[2] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V02_PistonJam := (rValveDeliveredVol_mL[2] > 50.0) AND (rValvePistonPos_mm[2] < 70.0);
    bAlm_V02_DripLeak := rValveFlowRate_mL_s[2] > 1.2;
    IF bAlm_V02_VolHH OR bAlm_V02_VolLL OR bAlm_V02_PistonJam OR bAlm_V02_DripLeak THEN
        bOutV02_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 03 Performance & Quality Diagnostics *)
bOutV03_RejectFlag := FALSE;
rV03_PeakDose_mL := rValveDeliveredVol_mL[3];
IF (NOT bValveActive[3]) AND (ePackMLState = 6) THEN
    bAlm_V03_VolHH := rValveDeliveredVol_mL[3] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V03_VolLL := (rValveDeliveredVol_mL[3] > 10.0) AND (rValveDeliveredVol_mL[3] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V03_PistonJam := (rValveDeliveredVol_mL[3] > 50.0) AND (rValvePistonPos_mm[3] < 70.0);
    bAlm_V03_DripLeak := rValveFlowRate_mL_s[3] > 1.2;
    IF bAlm_V03_VolHH OR bAlm_V03_VolLL OR bAlm_V03_PistonJam OR bAlm_V03_DripLeak THEN
        bOutV03_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 04 Performance & Quality Diagnostics *)
bOutV04_RejectFlag := FALSE;
rV04_PeakDose_mL := rValveDeliveredVol_mL[4];
IF (NOT bValveActive[4]) AND (ePackMLState = 6) THEN
    bAlm_V04_VolHH := rValveDeliveredVol_mL[4] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V04_VolLL := (rValveDeliveredVol_mL[4] > 10.0) AND (rValveDeliveredVol_mL[4] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V04_PistonJam := (rValveDeliveredVol_mL[4] > 50.0) AND (rValvePistonPos_mm[4] < 70.0);
    bAlm_V04_DripLeak := rValveFlowRate_mL_s[4] > 1.2;
    IF bAlm_V04_VolHH OR bAlm_V04_VolLL OR bAlm_V04_PistonJam OR bAlm_V04_DripLeak THEN
        bOutV04_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 05 Performance & Quality Diagnostics *)
bOutV05_RejectFlag := FALSE;
rV05_PeakDose_mL := rValveDeliveredVol_mL[5];
IF (NOT bValveActive[5]) AND (ePackMLState = 6) THEN
    bAlm_V05_VolHH := rValveDeliveredVol_mL[5] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V05_VolLL := (rValveDeliveredVol_mL[5] > 10.0) AND (rValveDeliveredVol_mL[5] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V05_PistonJam := (rValveDeliveredVol_mL[5] > 50.0) AND (rValvePistonPos_mm[5] < 70.0);
    bAlm_V05_DripLeak := rValveFlowRate_mL_s[5] > 1.2;
    IF bAlm_V05_VolHH OR bAlm_V05_VolLL OR bAlm_V05_PistonJam OR bAlm_V05_DripLeak THEN
        bOutV05_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 06 Performance & Quality Diagnostics *)
bOutV06_RejectFlag := FALSE;
rV06_PeakDose_mL := rValveDeliveredVol_mL[6];
IF (NOT bValveActive[6]) AND (ePackMLState = 6) THEN
    bAlm_V06_VolHH := rValveDeliveredVol_mL[6] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V06_VolLL := (rValveDeliveredVol_mL[6] > 10.0) AND (rValveDeliveredVol_mL[6] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V06_PistonJam := (rValveDeliveredVol_mL[6] > 50.0) AND (rValvePistonPos_mm[6] < 70.0);
    bAlm_V06_DripLeak := rValveFlowRate_mL_s[6] > 1.2;
    IF bAlm_V06_VolHH OR bAlm_V06_VolLL OR bAlm_V06_PistonJam OR bAlm_V06_DripLeak THEN
        bOutV06_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 07 Performance & Quality Diagnostics *)
bOutV07_RejectFlag := FALSE;
rV07_PeakDose_mL := rValveDeliveredVol_mL[7];
IF (NOT bValveActive[7]) AND (ePackMLState = 6) THEN
    bAlm_V07_VolHH := rValveDeliveredVol_mL[7] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V07_VolLL := (rValveDeliveredVol_mL[7] > 10.0) AND (rValveDeliveredVol_mL[7] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V07_PistonJam := (rValveDeliveredVol_mL[7] > 50.0) AND (rValvePistonPos_mm[7] < 70.0);
    bAlm_V07_DripLeak := rValveFlowRate_mL_s[7] > 1.2;
    IF bAlm_V07_VolHH OR bAlm_V07_VolLL OR bAlm_V07_PistonJam OR bAlm_V07_DripLeak THEN
        bOutV07_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 08 Performance & Quality Diagnostics *)
bOutV08_RejectFlag := FALSE;
rV08_PeakDose_mL := rValveDeliveredVol_mL[8];
IF (NOT bValveActive[8]) AND (ePackMLState = 6) THEN
    bAlm_V08_VolHH := rValveDeliveredVol_mL[8] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V08_VolLL := (rValveDeliveredVol_mL[8] > 10.0) AND (rValveDeliveredVol_mL[8] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V08_PistonJam := (rValveDeliveredVol_mL[8] > 50.0) AND (rValvePistonPos_mm[8] < 70.0);
    bAlm_V08_DripLeak := rValveFlowRate_mL_s[8] > 1.2;
    IF bAlm_V08_VolHH OR bAlm_V08_VolLL OR bAlm_V08_PistonJam OR bAlm_V08_DripLeak THEN
        bOutV08_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 09 Performance & Quality Diagnostics *)
bOutV09_RejectFlag := FALSE;
rV09_PeakDose_mL := rValveDeliveredVol_mL[9];
IF (NOT bValveActive[9]) AND (ePackMLState = 6) THEN
    bAlm_V09_VolHH := rValveDeliveredVol_mL[9] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V09_VolLL := (rValveDeliveredVol_mL[9] > 10.0) AND (rValveDeliveredVol_mL[9] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V09_PistonJam := (rValveDeliveredVol_mL[9] > 50.0) AND (rValvePistonPos_mm[9] < 70.0);
    bAlm_V09_DripLeak := rValveFlowRate_mL_s[9] > 1.2;
    IF bAlm_V09_VolHH OR bAlm_V09_VolLL OR bAlm_V09_PistonJam OR bAlm_V09_DripLeak THEN
        bOutV09_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 10 Performance & Quality Diagnostics *)
bOutV10_RejectFlag := FALSE;
rV10_PeakDose_mL := rValveDeliveredVol_mL[10];
IF (NOT bValveActive[10]) AND (ePackMLState = 6) THEN
    bAlm_V10_VolHH := rValveDeliveredVol_mL[10] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V10_VolLL := (rValveDeliveredVol_mL[10] > 10.0) AND (rValveDeliveredVol_mL[10] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V10_PistonJam := (rValveDeliveredVol_mL[10] > 50.0) AND (rValvePistonPos_mm[10] < 70.0);
    bAlm_V10_DripLeak := rValveFlowRate_mL_s[10] > 1.2;
    IF bAlm_V10_VolHH OR bAlm_V10_VolLL OR bAlm_V10_PistonJam OR bAlm_V10_DripLeak THEN
        bOutV10_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 11 Performance & Quality Diagnostics *)
bOutV11_RejectFlag := FALSE;
rV11_PeakDose_mL := rValveDeliveredVol_mL[11];
IF (NOT bValveActive[11]) AND (ePackMLState = 6) THEN
    bAlm_V11_VolHH := rValveDeliveredVol_mL[11] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V11_VolLL := (rValveDeliveredVol_mL[11] > 10.0) AND (rValveDeliveredVol_mL[11] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V11_PistonJam := (rValveDeliveredVol_mL[11] > 50.0) AND (rValvePistonPos_mm[11] < 70.0);
    bAlm_V11_DripLeak := rValveFlowRate_mL_s[11] > 1.2;
    IF bAlm_V11_VolHH OR bAlm_V11_VolLL OR bAlm_V11_PistonJam OR bAlm_V11_DripLeak THEN
        bOutV11_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 12 Performance & Quality Diagnostics *)
bOutV12_RejectFlag := FALSE;
rV12_PeakDose_mL := rValveDeliveredVol_mL[12];
IF (NOT bValveActive[12]) AND (ePackMLState = 6) THEN
    bAlm_V12_VolHH := rValveDeliveredVol_mL[12] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V12_VolLL := (rValveDeliveredVol_mL[12] > 10.0) AND (rValveDeliveredVol_mL[12] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V12_PistonJam := (rValveDeliveredVol_mL[12] > 50.0) AND (rValvePistonPos_mm[12] < 70.0);
    bAlm_V12_DripLeak := rValveFlowRate_mL_s[12] > 1.2;
    IF bAlm_V12_VolHH OR bAlm_V12_VolLL OR bAlm_V12_PistonJam OR bAlm_V12_DripLeak THEN
        bOutV12_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 13 Performance & Quality Diagnostics *)
bOutV13_RejectFlag := FALSE;
rV13_PeakDose_mL := rValveDeliveredVol_mL[13];
IF (NOT bValveActive[13]) AND (ePackMLState = 6) THEN
    bAlm_V13_VolHH := rValveDeliveredVol_mL[13] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V13_VolLL := (rValveDeliveredVol_mL[13] > 10.0) AND (rValveDeliveredVol_mL[13] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V13_PistonJam := (rValveDeliveredVol_mL[13] > 50.0) AND (rValvePistonPos_mm[13] < 70.0);
    bAlm_V13_DripLeak := rValveFlowRate_mL_s[13] > 1.2;
    IF bAlm_V13_VolHH OR bAlm_V13_VolLL OR bAlm_V13_PistonJam OR bAlm_V13_DripLeak THEN
        bOutV13_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 14 Performance & Quality Diagnostics *)
bOutV14_RejectFlag := FALSE;
rV14_PeakDose_mL := rValveDeliveredVol_mL[14];
IF (NOT bValveActive[14]) AND (ePackMLState = 6) THEN
    bAlm_V14_VolHH := rValveDeliveredVol_mL[14] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V14_VolLL := (rValveDeliveredVol_mL[14] > 10.0) AND (rValveDeliveredVol_mL[14] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V14_PistonJam := (rValveDeliveredVol_mL[14] > 50.0) AND (rValvePistonPos_mm[14] < 70.0);
    bAlm_V14_DripLeak := rValveFlowRate_mL_s[14] > 1.2;
    IF bAlm_V14_VolHH OR bAlm_V14_VolLL OR bAlm_V14_PistonJam OR bAlm_V14_DripLeak THEN
        bOutV14_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 15 Performance & Quality Diagnostics *)
bOutV15_RejectFlag := FALSE;
rV15_PeakDose_mL := rValveDeliveredVol_mL[15];
IF (NOT bValveActive[15]) AND (ePackMLState = 6) THEN
    bAlm_V15_VolHH := rValveDeliveredVol_mL[15] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V15_VolLL := (rValveDeliveredVol_mL[15] > 10.0) AND (rValveDeliveredVol_mL[15] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V15_PistonJam := (rValveDeliveredVol_mL[15] > 50.0) AND (rValvePistonPos_mm[15] < 70.0);
    bAlm_V15_DripLeak := rValveFlowRate_mL_s[15] > 1.2;
    IF bAlm_V15_VolHH OR bAlm_V15_VolLL OR bAlm_V15_PistonJam OR bAlm_V15_DripLeak THEN
        bOutV15_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 16 Performance & Quality Diagnostics *)
bOutV16_RejectFlag := FALSE;
rV16_PeakDose_mL := rValveDeliveredVol_mL[16];
IF (NOT bValveActive[16]) AND (ePackMLState = 6) THEN
    bAlm_V16_VolHH := rValveDeliveredVol_mL[16] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V16_VolLL := (rValveDeliveredVol_mL[16] > 10.0) AND (rValveDeliveredVol_mL[16] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V16_PistonJam := (rValveDeliveredVol_mL[16] > 50.0) AND (rValvePistonPos_mm[16] < 70.0);
    bAlm_V16_DripLeak := rValveFlowRate_mL_s[16] > 1.2;
    IF bAlm_V16_VolHH OR bAlm_V16_VolLL OR bAlm_V16_PistonJam OR bAlm_V16_DripLeak THEN
        bOutV16_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 17 Performance & Quality Diagnostics *)
bOutV17_RejectFlag := FALSE;
rV17_PeakDose_mL := rValveDeliveredVol_mL[17];
IF (NOT bValveActive[17]) AND (ePackMLState = 6) THEN
    bAlm_V17_VolHH := rValveDeliveredVol_mL[17] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V17_VolLL := (rValveDeliveredVol_mL[17] > 10.0) AND (rValveDeliveredVol_mL[17] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V17_PistonJam := (rValveDeliveredVol_mL[17] > 50.0) AND (rValvePistonPos_mm[17] < 70.0);
    bAlm_V17_DripLeak := rValveFlowRate_mL_s[17] > 1.2;
    IF bAlm_V17_VolHH OR bAlm_V17_VolLL OR bAlm_V17_PistonJam OR bAlm_V17_DripLeak THEN
        bOutV17_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 18 Performance & Quality Diagnostics *)
bOutV18_RejectFlag := FALSE;
rV18_PeakDose_mL := rValveDeliveredVol_mL[18];
IF (NOT bValveActive[18]) AND (ePackMLState = 6) THEN
    bAlm_V18_VolHH := rValveDeliveredVol_mL[18] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V18_VolLL := (rValveDeliveredVol_mL[18] > 10.0) AND (rValveDeliveredVol_mL[18] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V18_PistonJam := (rValveDeliveredVol_mL[18] > 50.0) AND (rValvePistonPos_mm[18] < 70.0);
    bAlm_V18_DripLeak := rValveFlowRate_mL_s[18] > 1.2;
    IF bAlm_V18_VolHH OR bAlm_V18_VolLL OR bAlm_V18_PistonJam OR bAlm_V18_DripLeak THEN
        bOutV18_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 19 Performance & Quality Diagnostics *)
bOutV19_RejectFlag := FALSE;
rV19_PeakDose_mL := rValveDeliveredVol_mL[19];
IF (NOT bValveActive[19]) AND (ePackMLState = 6) THEN
    bAlm_V19_VolHH := rValveDeliveredVol_mL[19] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V19_VolLL := (rValveDeliveredVol_mL[19] > 10.0) AND (rValveDeliveredVol_mL[19] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V19_PistonJam := (rValveDeliveredVol_mL[19] > 50.0) AND (rValvePistonPos_mm[19] < 70.0);
    bAlm_V19_DripLeak := rValveFlowRate_mL_s[19] > 1.2;
    IF bAlm_V19_VolHH OR bAlm_V19_VolLL OR bAlm_V19_PistonJam OR bAlm_V19_DripLeak THEN
        bOutV19_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 20 Performance & Quality Diagnostics *)
bOutV20_RejectFlag := FALSE;
rV20_PeakDose_mL := rValveDeliveredVol_mL[20];
IF (NOT bValveActive[20]) AND (ePackMLState = 6) THEN
    bAlm_V20_VolHH := rValveDeliveredVol_mL[20] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V20_VolLL := (rValveDeliveredVol_mL[20] > 10.0) AND (rValveDeliveredVol_mL[20] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V20_PistonJam := (rValveDeliveredVol_mL[20] > 50.0) AND (rValvePistonPos_mm[20] < 70.0);
    bAlm_V20_DripLeak := rValveFlowRate_mL_s[20] > 1.2;
    IF bAlm_V20_VolHH OR bAlm_V20_VolLL OR bAlm_V20_PistonJam OR bAlm_V20_DripLeak THEN
        bOutV20_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 21 Performance & Quality Diagnostics *)
bOutV21_RejectFlag := FALSE;
rV21_PeakDose_mL := rValveDeliveredVol_mL[21];
IF (NOT bValveActive[21]) AND (ePackMLState = 6) THEN
    bAlm_V21_VolHH := rValveDeliveredVol_mL[21] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V21_VolLL := (rValveDeliveredVol_mL[21] > 10.0) AND (rValveDeliveredVol_mL[21] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V21_PistonJam := (rValveDeliveredVol_mL[21] > 50.0) AND (rValvePistonPos_mm[21] < 70.0);
    bAlm_V21_DripLeak := rValveFlowRate_mL_s[21] > 1.2;
    IF bAlm_V21_VolHH OR bAlm_V21_VolLL OR bAlm_V21_PistonJam OR bAlm_V21_DripLeak THEN
        bOutV21_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 22 Performance & Quality Diagnostics *)
bOutV22_RejectFlag := FALSE;
rV22_PeakDose_mL := rValveDeliveredVol_mL[22];
IF (NOT bValveActive[22]) AND (ePackMLState = 6) THEN
    bAlm_V22_VolHH := rValveDeliveredVol_mL[22] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V22_VolLL := (rValveDeliveredVol_mL[22] > 10.0) AND (rValveDeliveredVol_mL[22] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V22_PistonJam := (rValveDeliveredVol_mL[22] > 50.0) AND (rValvePistonPos_mm[22] < 70.0);
    bAlm_V22_DripLeak := rValveFlowRate_mL_s[22] > 1.2;
    IF bAlm_V22_VolHH OR bAlm_V22_VolLL OR bAlm_V22_PistonJam OR bAlm_V22_DripLeak THEN
        bOutV22_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 23 Performance & Quality Diagnostics *)
bOutV23_RejectFlag := FALSE;
rV23_PeakDose_mL := rValveDeliveredVol_mL[23];
IF (NOT bValveActive[23]) AND (ePackMLState = 6) THEN
    bAlm_V23_VolHH := rValveDeliveredVol_mL[23] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V23_VolLL := (rValveDeliveredVol_mL[23] > 10.0) AND (rValveDeliveredVol_mL[23] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V23_PistonJam := (rValveDeliveredVol_mL[23] > 50.0) AND (rValvePistonPos_mm[23] < 70.0);
    bAlm_V23_DripLeak := rValveFlowRate_mL_s[23] > 1.2;
    IF bAlm_V23_VolHH OR bAlm_V23_VolLL OR bAlm_V23_PistonJam OR bAlm_V23_DripLeak THEN
        bOutV23_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 24 Performance & Quality Diagnostics *)
bOutV24_RejectFlag := FALSE;
rV24_PeakDose_mL := rValveDeliveredVol_mL[24];
IF (NOT bValveActive[24]) AND (ePackMLState = 6) THEN
    bAlm_V24_VolHH := rValveDeliveredVol_mL[24] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V24_VolLL := (rValveDeliveredVol_mL[24] > 10.0) AND (rValveDeliveredVol_mL[24] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V24_PistonJam := (rValveDeliveredVol_mL[24] > 50.0) AND (rValvePistonPos_mm[24] < 70.0);
    bAlm_V24_DripLeak := rValveFlowRate_mL_s[24] > 1.2;
    IF bAlm_V24_VolHH OR bAlm_V24_VolLL OR bAlm_V24_PistonJam OR bAlm_V24_DripLeak THEN
        bOutV24_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 25 Performance & Quality Diagnostics *)
bOutV25_RejectFlag := FALSE;
rV25_PeakDose_mL := rValveDeliveredVol_mL[25];
IF (NOT bValveActive[25]) AND (ePackMLState = 6) THEN
    bAlm_V25_VolHH := rValveDeliveredVol_mL[25] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V25_VolLL := (rValveDeliveredVol_mL[25] > 10.0) AND (rValveDeliveredVol_mL[25] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V25_PistonJam := (rValveDeliveredVol_mL[25] > 50.0) AND (rValvePistonPos_mm[25] < 70.0);
    bAlm_V25_DripLeak := rValveFlowRate_mL_s[25] > 1.2;
    IF bAlm_V25_VolHH OR bAlm_V25_VolLL OR bAlm_V25_PistonJam OR bAlm_V25_DripLeak THEN
        bOutV25_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 26 Performance & Quality Diagnostics *)
bOutV26_RejectFlag := FALSE;
rV26_PeakDose_mL := rValveDeliveredVol_mL[26];
IF (NOT bValveActive[26]) AND (ePackMLState = 6) THEN
    bAlm_V26_VolHH := rValveDeliveredVol_mL[26] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V26_VolLL := (rValveDeliveredVol_mL[26] > 10.0) AND (rValveDeliveredVol_mL[26] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V26_PistonJam := (rValveDeliveredVol_mL[26] > 50.0) AND (rValvePistonPos_mm[26] < 70.0);
    bAlm_V26_DripLeak := rValveFlowRate_mL_s[26] > 1.2;
    IF bAlm_V26_VolHH OR bAlm_V26_VolLL OR bAlm_V26_PistonJam OR bAlm_V26_DripLeak THEN
        bOutV26_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 27 Performance & Quality Diagnostics *)
bOutV27_RejectFlag := FALSE;
rV27_PeakDose_mL := rValveDeliveredVol_mL[27];
IF (NOT bValveActive[27]) AND (ePackMLState = 6) THEN
    bAlm_V27_VolHH := rValveDeliveredVol_mL[27] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V27_VolLL := (rValveDeliveredVol_mL[27] > 10.0) AND (rValveDeliveredVol_mL[27] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V27_PistonJam := (rValveDeliveredVol_mL[27] > 50.0) AND (rValvePistonPos_mm[27] < 70.0);
    bAlm_V27_DripLeak := rValveFlowRate_mL_s[27] > 1.2;
    IF bAlm_V27_VolHH OR bAlm_V27_VolLL OR bAlm_V27_PistonJam OR bAlm_V27_DripLeak THEN
        bOutV27_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 28 Performance & Quality Diagnostics *)
bOutV28_RejectFlag := FALSE;
rV28_PeakDose_mL := rValveDeliveredVol_mL[28];
IF (NOT bValveActive[28]) AND (ePackMLState = 6) THEN
    bAlm_V28_VolHH := rValveDeliveredVol_mL[28] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V28_VolLL := (rValveDeliveredVol_mL[28] > 10.0) AND (rValveDeliveredVol_mL[28] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V28_PistonJam := (rValveDeliveredVol_mL[28] > 50.0) AND (rValvePistonPos_mm[28] < 70.0);
    bAlm_V28_DripLeak := rValveFlowRate_mL_s[28] > 1.2;
    IF bAlm_V28_VolHH OR bAlm_V28_VolLL OR bAlm_V28_PistonJam OR bAlm_V28_DripLeak THEN
        bOutV28_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 29 Performance & Quality Diagnostics *)
bOutV29_RejectFlag := FALSE;
rV29_PeakDose_mL := rValveDeliveredVol_mL[29];
IF (NOT bValveActive[29]) AND (ePackMLState = 6) THEN
    bAlm_V29_VolHH := rValveDeliveredVol_mL[29] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V29_VolLL := (rValveDeliveredVol_mL[29] > 10.0) AND (rValveDeliveredVol_mL[29] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V29_PistonJam := (rValveDeliveredVol_mL[29] > 50.0) AND (rValvePistonPos_mm[29] < 70.0);
    bAlm_V29_DripLeak := rValveFlowRate_mL_s[29] > 1.2;
    IF bAlm_V29_VolHH OR bAlm_V29_VolLL OR bAlm_V29_PistonJam OR bAlm_V29_DripLeak THEN
        bOutV29_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 30 Performance & Quality Diagnostics *)
bOutV30_RejectFlag := FALSE;
rV30_PeakDose_mL := rValveDeliveredVol_mL[30];
IF (NOT bValveActive[30]) AND (ePackMLState = 6) THEN
    bAlm_V30_VolHH := rValveDeliveredVol_mL[30] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V30_VolLL := (rValveDeliveredVol_mL[30] > 10.0) AND (rValveDeliveredVol_mL[30] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V30_PistonJam := (rValveDeliveredVol_mL[30] > 50.0) AND (rValvePistonPos_mm[30] < 70.0);
    bAlm_V30_DripLeak := rValveFlowRate_mL_s[30] > 1.2;
    IF bAlm_V30_VolHH OR bAlm_V30_VolLL OR bAlm_V30_PistonJam OR bAlm_V30_DripLeak THEN
        bOutV30_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 31 Performance & Quality Diagnostics *)
bOutV31_RejectFlag := FALSE;
rV31_PeakDose_mL := rValveDeliveredVol_mL[31];
IF (NOT bValveActive[31]) AND (ePackMLState = 6) THEN
    bAlm_V31_VolHH := rValveDeliveredVol_mL[31] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V31_VolLL := (rValveDeliveredVol_mL[31] > 10.0) AND (rValveDeliveredVol_mL[31] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V31_PistonJam := (rValveDeliveredVol_mL[31] > 50.0) AND (rValvePistonPos_mm[31] < 70.0);
    bAlm_V31_DripLeak := rValveFlowRate_mL_s[31] > 1.2;
    IF bAlm_V31_VolHH OR bAlm_V31_VolLL OR bAlm_V31_PistonJam OR bAlm_V31_DripLeak THEN
        bOutV31_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 32 Performance & Quality Diagnostics *)
bOutV32_RejectFlag := FALSE;
rV32_PeakDose_mL := rValveDeliveredVol_mL[32];
IF (NOT bValveActive[32]) AND (ePackMLState = 6) THEN
    bAlm_V32_VolHH := rValveDeliveredVol_mL[32] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V32_VolLL := (rValveDeliveredVol_mL[32] > 10.0) AND (rValveDeliveredVol_mL[32] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V32_PistonJam := (rValveDeliveredVol_mL[32] > 50.0) AND (rValvePistonPos_mm[32] < 70.0);
    bAlm_V32_DripLeak := rValveFlowRate_mL_s[32] > 1.2;
    IF bAlm_V32_VolHH OR bAlm_V32_VolLL OR bAlm_V32_PistonJam OR bAlm_V32_DripLeak THEN
        bOutV32_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 33 Performance & Quality Diagnostics *)
bOutV33_RejectFlag := FALSE;
rV33_PeakDose_mL := rValveDeliveredVol_mL[33];
IF (NOT bValveActive[33]) AND (ePackMLState = 6) THEN
    bAlm_V33_VolHH := rValveDeliveredVol_mL[33] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V33_VolLL := (rValveDeliveredVol_mL[33] > 10.0) AND (rValveDeliveredVol_mL[33] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V33_PistonJam := (rValveDeliveredVol_mL[33] > 50.0) AND (rValvePistonPos_mm[33] < 70.0);
    bAlm_V33_DripLeak := rValveFlowRate_mL_s[33] > 1.2;
    IF bAlm_V33_VolHH OR bAlm_V33_VolLL OR bAlm_V33_PistonJam OR bAlm_V33_DripLeak THEN
        bOutV33_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 34 Performance & Quality Diagnostics *)
bOutV34_RejectFlag := FALSE;
rV34_PeakDose_mL := rValveDeliveredVol_mL[34];
IF (NOT bValveActive[34]) AND (ePackMLState = 6) THEN
    bAlm_V34_VolHH := rValveDeliveredVol_mL[34] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V34_VolLL := (rValveDeliveredVol_mL[34] > 10.0) AND (rValveDeliveredVol_mL[34] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V34_PistonJam := (rValveDeliveredVol_mL[34] > 50.0) AND (rValvePistonPos_mm[34] < 70.0);
    bAlm_V34_DripLeak := rValveFlowRate_mL_s[34] > 1.2;
    IF bAlm_V34_VolHH OR bAlm_V34_VolLL OR bAlm_V34_PistonJam OR bAlm_V34_DripLeak THEN
        bOutV34_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 35 Performance & Quality Diagnostics *)
bOutV35_RejectFlag := FALSE;
rV35_PeakDose_mL := rValveDeliveredVol_mL[35];
IF (NOT bValveActive[35]) AND (ePackMLState = 6) THEN
    bAlm_V35_VolHH := rValveDeliveredVol_mL[35] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V35_VolLL := (rValveDeliveredVol_mL[35] > 10.0) AND (rValveDeliveredVol_mL[35] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V35_PistonJam := (rValveDeliveredVol_mL[35] > 50.0) AND (rValvePistonPos_mm[35] < 70.0);
    bAlm_V35_DripLeak := rValveFlowRate_mL_s[35] > 1.2;
    IF bAlm_V35_VolHH OR bAlm_V35_VolLL OR bAlm_V35_PistonJam OR bAlm_V35_DripLeak THEN
        bOutV35_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 36 Performance & Quality Diagnostics *)
bOutV36_RejectFlag := FALSE;
rV36_PeakDose_mL := rValveDeliveredVol_mL[36];
IF (NOT bValveActive[36]) AND (ePackMLState = 6) THEN
    bAlm_V36_VolHH := rValveDeliveredVol_mL[36] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V36_VolLL := (rValveDeliveredVol_mL[36] > 10.0) AND (rValveDeliveredVol_mL[36] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V36_PistonJam := (rValveDeliveredVol_mL[36] > 50.0) AND (rValvePistonPos_mm[36] < 70.0);
    bAlm_V36_DripLeak := rValveFlowRate_mL_s[36] > 1.2;
    IF bAlm_V36_VolHH OR bAlm_V36_VolLL OR bAlm_V36_PistonJam OR bAlm_V36_DripLeak THEN
        bOutV36_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 37 Performance & Quality Diagnostics *)
bOutV37_RejectFlag := FALSE;
rV37_PeakDose_mL := rValveDeliveredVol_mL[37];
IF (NOT bValveActive[37]) AND (ePackMLState = 6) THEN
    bAlm_V37_VolHH := rValveDeliveredVol_mL[37] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V37_VolLL := (rValveDeliveredVol_mL[37] > 10.0) AND (rValveDeliveredVol_mL[37] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V37_PistonJam := (rValveDeliveredVol_mL[37] > 50.0) AND (rValvePistonPos_mm[37] < 70.0);
    bAlm_V37_DripLeak := rValveFlowRate_mL_s[37] > 1.2;
    IF bAlm_V37_VolHH OR bAlm_V37_VolLL OR bAlm_V37_PistonJam OR bAlm_V37_DripLeak THEN
        bOutV37_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 38 Performance & Quality Diagnostics *)
bOutV38_RejectFlag := FALSE;
rV38_PeakDose_mL := rValveDeliveredVol_mL[38];
IF (NOT bValveActive[38]) AND (ePackMLState = 6) THEN
    bAlm_V38_VolHH := rValveDeliveredVol_mL[38] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V38_VolLL := (rValveDeliveredVol_mL[38] > 10.0) AND (rValveDeliveredVol_mL[38] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V38_PistonJam := (rValveDeliveredVol_mL[38] > 50.0) AND (rValvePistonPos_mm[38] < 70.0);
    bAlm_V38_DripLeak := rValveFlowRate_mL_s[38] > 1.2;
    IF bAlm_V38_VolHH OR bAlm_V38_VolLL OR bAlm_V38_PistonJam OR bAlm_V38_DripLeak THEN
        bOutV38_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 39 Performance & Quality Diagnostics *)
bOutV39_RejectFlag := FALSE;
rV39_PeakDose_mL := rValveDeliveredVol_mL[39];
IF (NOT bValveActive[39]) AND (ePackMLState = 6) THEN
    bAlm_V39_VolHH := rValveDeliveredVol_mL[39] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V39_VolLL := (rValveDeliveredVol_mL[39] > 10.0) AND (rValveDeliveredVol_mL[39] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V39_PistonJam := (rValveDeliveredVol_mL[39] > 50.0) AND (rValvePistonPos_mm[39] < 70.0);
    bAlm_V39_DripLeak := rValveFlowRate_mL_s[39] > 1.2;
    IF bAlm_V39_VolHH OR bAlm_V39_VolLL OR bAlm_V39_PistonJam OR bAlm_V39_DripLeak THEN
        bOutV39_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 40 Performance & Quality Diagnostics *)
bOutV40_RejectFlag := FALSE;
rV40_PeakDose_mL := rValveDeliveredVol_mL[40];
IF (NOT bValveActive[40]) AND (ePackMLState = 6) THEN
    bAlm_V40_VolHH := rValveDeliveredVol_mL[40] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V40_VolLL := (rValveDeliveredVol_mL[40] > 10.0) AND (rValveDeliveredVol_mL[40] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V40_PistonJam := (rValveDeliveredVol_mL[40] > 50.0) AND (rValvePistonPos_mm[40] < 70.0);
    bAlm_V40_DripLeak := rValveFlowRate_mL_s[40] > 1.2;
    IF bAlm_V40_VolHH OR bAlm_V40_VolLL OR bAlm_V40_PistonJam OR bAlm_V40_DripLeak THEN
        bOutV40_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 41 Performance & Quality Diagnostics *)
bOutV41_RejectFlag := FALSE;
rV41_PeakDose_mL := rValveDeliveredVol_mL[41];
IF (NOT bValveActive[41]) AND (ePackMLState = 6) THEN
    bAlm_V41_VolHH := rValveDeliveredVol_mL[41] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V41_VolLL := (rValveDeliveredVol_mL[41] > 10.0) AND (rValveDeliveredVol_mL[41] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V41_PistonJam := (rValveDeliveredVol_mL[41] > 50.0) AND (rValvePistonPos_mm[41] < 70.0);
    bAlm_V41_DripLeak := rValveFlowRate_mL_s[41] > 1.2;
    IF bAlm_V41_VolHH OR bAlm_V41_VolLL OR bAlm_V41_PistonJam OR bAlm_V41_DripLeak THEN
        bOutV41_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 42 Performance & Quality Diagnostics *)
bOutV42_RejectFlag := FALSE;
rV42_PeakDose_mL := rValveDeliveredVol_mL[42];
IF (NOT bValveActive[42]) AND (ePackMLState = 6) THEN
    bAlm_V42_VolHH := rValveDeliveredVol_mL[42] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V42_VolLL := (rValveDeliveredVol_mL[42] > 10.0) AND (rValveDeliveredVol_mL[42] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V42_PistonJam := (rValveDeliveredVol_mL[42] > 50.0) AND (rValvePistonPos_mm[42] < 70.0);
    bAlm_V42_DripLeak := rValveFlowRate_mL_s[42] > 1.2;
    IF bAlm_V42_VolHH OR bAlm_V42_VolLL OR bAlm_V42_PistonJam OR bAlm_V42_DripLeak THEN
        bOutV42_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 43 Performance & Quality Diagnostics *)
bOutV43_RejectFlag := FALSE;
rV43_PeakDose_mL := rValveDeliveredVol_mL[43];
IF (NOT bValveActive[43]) AND (ePackMLState = 6) THEN
    bAlm_V43_VolHH := rValveDeliveredVol_mL[43] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V43_VolLL := (rValveDeliveredVol_mL[43] > 10.0) AND (rValveDeliveredVol_mL[43] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V43_PistonJam := (rValveDeliveredVol_mL[43] > 50.0) AND (rValvePistonPos_mm[43] < 70.0);
    bAlm_V43_DripLeak := rValveFlowRate_mL_s[43] > 1.2;
    IF bAlm_V43_VolHH OR bAlm_V43_VolLL OR bAlm_V43_PistonJam OR bAlm_V43_DripLeak THEN
        bOutV43_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 44 Performance & Quality Diagnostics *)
bOutV44_RejectFlag := FALSE;
rV44_PeakDose_mL := rValveDeliveredVol_mL[44];
IF (NOT bValveActive[44]) AND (ePackMLState = 6) THEN
    bAlm_V44_VolHH := rValveDeliveredVol_mL[44] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V44_VolLL := (rValveDeliveredVol_mL[44] > 10.0) AND (rValveDeliveredVol_mL[44] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V44_PistonJam := (rValveDeliveredVol_mL[44] > 50.0) AND (rValvePistonPos_mm[44] < 70.0);
    bAlm_V44_DripLeak := rValveFlowRate_mL_s[44] > 1.2;
    IF bAlm_V44_VolHH OR bAlm_V44_VolLL OR bAlm_V44_PistonJam OR bAlm_V44_DripLeak THEN
        bOutV44_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 45 Performance & Quality Diagnostics *)
bOutV45_RejectFlag := FALSE;
rV45_PeakDose_mL := rValveDeliveredVol_mL[45];
IF (NOT bValveActive[45]) AND (ePackMLState = 6) THEN
    bAlm_V45_VolHH := rValveDeliveredVol_mL[45] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V45_VolLL := (rValveDeliveredVol_mL[45] > 10.0) AND (rValveDeliveredVol_mL[45] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V45_PistonJam := (rValveDeliveredVol_mL[45] > 50.0) AND (rValvePistonPos_mm[45] < 70.0);
    bAlm_V45_DripLeak := rValveFlowRate_mL_s[45] > 1.2;
    IF bAlm_V45_VolHH OR bAlm_V45_VolLL OR bAlm_V45_PistonJam OR bAlm_V45_DripLeak THEN
        bOutV45_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 46 Performance & Quality Diagnostics *)
bOutV46_RejectFlag := FALSE;
rV46_PeakDose_mL := rValveDeliveredVol_mL[46];
IF (NOT bValveActive[46]) AND (ePackMLState = 6) THEN
    bAlm_V46_VolHH := rValveDeliveredVol_mL[46] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V46_VolLL := (rValveDeliveredVol_mL[46] > 10.0) AND (rValveDeliveredVol_mL[46] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V46_PistonJam := (rValveDeliveredVol_mL[46] > 50.0) AND (rValvePistonPos_mm[46] < 70.0);
    bAlm_V46_DripLeak := rValveFlowRate_mL_s[46] > 1.2;
    IF bAlm_V46_VolHH OR bAlm_V46_VolLL OR bAlm_V46_PistonJam OR bAlm_V46_DripLeak THEN
        bOutV46_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 47 Performance & Quality Diagnostics *)
bOutV47_RejectFlag := FALSE;
rV47_PeakDose_mL := rValveDeliveredVol_mL[47];
IF (NOT bValveActive[47]) AND (ePackMLState = 6) THEN
    bAlm_V47_VolHH := rValveDeliveredVol_mL[47] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V47_VolLL := (rValveDeliveredVol_mL[47] > 10.0) AND (rValveDeliveredVol_mL[47] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V47_PistonJam := (rValveDeliveredVol_mL[47] > 50.0) AND (rValvePistonPos_mm[47] < 70.0);
    bAlm_V47_DripLeak := rValveFlowRate_mL_s[47] > 1.2;
    IF bAlm_V47_VolHH OR bAlm_V47_VolLL OR bAlm_V47_PistonJam OR bAlm_V47_DripLeak THEN
        bOutV47_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 48 Performance & Quality Diagnostics *)
bOutV48_RejectFlag := FALSE;
rV48_PeakDose_mL := rValveDeliveredVol_mL[48];
IF (NOT bValveActive[48]) AND (ePackMLState = 6) THEN
    bAlm_V48_VolHH := rValveDeliveredVol_mL[48] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V48_VolLL := (rValveDeliveredVol_mL[48] > 10.0) AND (rValveDeliveredVol_mL[48] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V48_PistonJam := (rValveDeliveredVol_mL[48] > 50.0) AND (rValvePistonPos_mm[48] < 70.0);
    bAlm_V48_DripLeak := rValveFlowRate_mL_s[48] > 1.2;
    IF bAlm_V48_VolHH OR bAlm_V48_VolLL OR bAlm_V48_PistonJam OR bAlm_V48_DripLeak THEN
        bOutV48_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 49 Performance & Quality Diagnostics *)
bOutV49_RejectFlag := FALSE;
rV49_PeakDose_mL := rValveDeliveredVol_mL[49];
IF (NOT bValveActive[49]) AND (ePackMLState = 6) THEN
    bAlm_V49_VolHH := rValveDeliveredVol_mL[49] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V49_VolLL := (rValveDeliveredVol_mL[49] > 10.0) AND (rValveDeliveredVol_mL[49] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V49_PistonJam := (rValveDeliveredVol_mL[49] > 50.0) AND (rValvePistonPos_mm[49] < 70.0);
    bAlm_V49_DripLeak := rValveFlowRate_mL_s[49] > 1.2;
    IF bAlm_V49_VolHH OR bAlm_V49_VolLL OR bAlm_V49_PistonJam OR bAlm_V49_DripLeak THEN
        bOutV49_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 50 Performance & Quality Diagnostics *)
bOutV50_RejectFlag := FALSE;
rV50_PeakDose_mL := rValveDeliveredVol_mL[50];
IF (NOT bValveActive[50]) AND (ePackMLState = 6) THEN
    bAlm_V50_VolHH := rValveDeliveredVol_mL[50] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V50_VolLL := (rValveDeliveredVol_mL[50] > 10.0) AND (rValveDeliveredVol_mL[50] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V50_PistonJam := (rValveDeliveredVol_mL[50] > 50.0) AND (rValvePistonPos_mm[50] < 70.0);
    bAlm_V50_DripLeak := rValveFlowRate_mL_s[50] > 1.2;
    IF bAlm_V50_VolHH OR bAlm_V50_VolLL OR bAlm_V50_PistonJam OR bAlm_V50_DripLeak THEN
        bOutV50_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 51 Performance & Quality Diagnostics *)
bOutV51_RejectFlag := FALSE;
rV51_PeakDose_mL := rValveDeliveredVol_mL[51];
IF (NOT bValveActive[51]) AND (ePackMLState = 6) THEN
    bAlm_V51_VolHH := rValveDeliveredVol_mL[51] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V51_VolLL := (rValveDeliveredVol_mL[51] > 10.0) AND (rValveDeliveredVol_mL[51] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V51_PistonJam := (rValveDeliveredVol_mL[51] > 50.0) AND (rValvePistonPos_mm[51] < 70.0);
    bAlm_V51_DripLeak := rValveFlowRate_mL_s[51] > 1.2;
    IF bAlm_V51_VolHH OR bAlm_V51_VolLL OR bAlm_V51_PistonJam OR bAlm_V51_DripLeak THEN
        bOutV51_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 52 Performance & Quality Diagnostics *)
bOutV52_RejectFlag := FALSE;
rV52_PeakDose_mL := rValveDeliveredVol_mL[52];
IF (NOT bValveActive[52]) AND (ePackMLState = 6) THEN
    bAlm_V52_VolHH := rValveDeliveredVol_mL[52] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V52_VolLL := (rValveDeliveredVol_mL[52] > 10.0) AND (rValveDeliveredVol_mL[52] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V52_PistonJam := (rValveDeliveredVol_mL[52] > 50.0) AND (rValvePistonPos_mm[52] < 70.0);
    bAlm_V52_DripLeak := rValveFlowRate_mL_s[52] > 1.2;
    IF bAlm_V52_VolHH OR bAlm_V52_VolLL OR bAlm_V52_PistonJam OR bAlm_V52_DripLeak THEN
        bOutV52_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 53 Performance & Quality Diagnostics *)
bOutV53_RejectFlag := FALSE;
rV53_PeakDose_mL := rValveDeliveredVol_mL[53];
IF (NOT bValveActive[53]) AND (ePackMLState = 6) THEN
    bAlm_V53_VolHH := rValveDeliveredVol_mL[53] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V53_VolLL := (rValveDeliveredVol_mL[53] > 10.0) AND (rValveDeliveredVol_mL[53] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V53_PistonJam := (rValveDeliveredVol_mL[53] > 50.0) AND (rValvePistonPos_mm[53] < 70.0);
    bAlm_V53_DripLeak := rValveFlowRate_mL_s[53] > 1.2;
    IF bAlm_V53_VolHH OR bAlm_V53_VolLL OR bAlm_V53_PistonJam OR bAlm_V53_DripLeak THEN
        bOutV53_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 54 Performance & Quality Diagnostics *)
bOutV54_RejectFlag := FALSE;
rV54_PeakDose_mL := rValveDeliveredVol_mL[54];
IF (NOT bValveActive[54]) AND (ePackMLState = 6) THEN
    bAlm_V54_VolHH := rValveDeliveredVol_mL[54] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V54_VolLL := (rValveDeliveredVol_mL[54] > 10.0) AND (rValveDeliveredVol_mL[54] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V54_PistonJam := (rValveDeliveredVol_mL[54] > 50.0) AND (rValvePistonPos_mm[54] < 70.0);
    bAlm_V54_DripLeak := rValveFlowRate_mL_s[54] > 1.2;
    IF bAlm_V54_VolHH OR bAlm_V54_VolLL OR bAlm_V54_PistonJam OR bAlm_V54_DripLeak THEN
        bOutV54_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 55 Performance & Quality Diagnostics *)
bOutV55_RejectFlag := FALSE;
rV55_PeakDose_mL := rValveDeliveredVol_mL[55];
IF (NOT bValveActive[55]) AND (ePackMLState = 6) THEN
    bAlm_V55_VolHH := rValveDeliveredVol_mL[55] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V55_VolLL := (rValveDeliveredVol_mL[55] > 10.0) AND (rValveDeliveredVol_mL[55] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V55_PistonJam := (rValveDeliveredVol_mL[55] > 50.0) AND (rValvePistonPos_mm[55] < 70.0);
    bAlm_V55_DripLeak := rValveFlowRate_mL_s[55] > 1.2;
    IF bAlm_V55_VolHH OR bAlm_V55_VolLL OR bAlm_V55_PistonJam OR bAlm_V55_DripLeak THEN
        bOutV55_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 56 Performance & Quality Diagnostics *)
bOutV56_RejectFlag := FALSE;
rV56_PeakDose_mL := rValveDeliveredVol_mL[56];
IF (NOT bValveActive[56]) AND (ePackMLState = 6) THEN
    bAlm_V56_VolHH := rValveDeliveredVol_mL[56] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V56_VolLL := (rValveDeliveredVol_mL[56] > 10.0) AND (rValveDeliveredVol_mL[56] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V56_PistonJam := (rValveDeliveredVol_mL[56] > 50.0) AND (rValvePistonPos_mm[56] < 70.0);
    bAlm_V56_DripLeak := rValveFlowRate_mL_s[56] > 1.2;
    IF bAlm_V56_VolHH OR bAlm_V56_VolLL OR bAlm_V56_PistonJam OR bAlm_V56_DripLeak THEN
        bOutV56_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 57 Performance & Quality Diagnostics *)
bOutV57_RejectFlag := FALSE;
rV57_PeakDose_mL := rValveDeliveredVol_mL[57];
IF (NOT bValveActive[57]) AND (ePackMLState = 6) THEN
    bAlm_V57_VolHH := rValveDeliveredVol_mL[57] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V57_VolLL := (rValveDeliveredVol_mL[57] > 10.0) AND (rValveDeliveredVol_mL[57] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V57_PistonJam := (rValveDeliveredVol_mL[57] > 50.0) AND (rValvePistonPos_mm[57] < 70.0);
    bAlm_V57_DripLeak := rValveFlowRate_mL_s[57] > 1.2;
    IF bAlm_V57_VolHH OR bAlm_V57_VolLL OR bAlm_V57_PistonJam OR bAlm_V57_DripLeak THEN
        bOutV57_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 58 Performance & Quality Diagnostics *)
bOutV58_RejectFlag := FALSE;
rV58_PeakDose_mL := rValveDeliveredVol_mL[58];
IF (NOT bValveActive[58]) AND (ePackMLState = 6) THEN
    bAlm_V58_VolHH := rValveDeliveredVol_mL[58] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V58_VolLL := (rValveDeliveredVol_mL[58] > 10.0) AND (rValveDeliveredVol_mL[58] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V58_PistonJam := (rValveDeliveredVol_mL[58] > 50.0) AND (rValvePistonPos_mm[58] < 70.0);
    bAlm_V58_DripLeak := rValveFlowRate_mL_s[58] > 1.2;
    IF bAlm_V58_VolHH OR bAlm_V58_VolLL OR bAlm_V58_PistonJam OR bAlm_V58_DripLeak THEN
        bOutV58_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 59 Performance & Quality Diagnostics *)
bOutV59_RejectFlag := FALSE;
rV59_PeakDose_mL := rValveDeliveredVol_mL[59];
IF (NOT bValveActive[59]) AND (ePackMLState = 6) THEN
    bAlm_V59_VolHH := rValveDeliveredVol_mL[59] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V59_VolLL := (rValveDeliveredVol_mL[59] > 10.0) AND (rValveDeliveredVol_mL[59] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V59_PistonJam := (rValveDeliveredVol_mL[59] > 50.0) AND (rValvePistonPos_mm[59] < 70.0);
    bAlm_V59_DripLeak := rValveFlowRate_mL_s[59] > 1.2;
    IF bAlm_V59_VolHH OR bAlm_V59_VolLL OR bAlm_V59_PistonJam OR bAlm_V59_DripLeak THEN
        bOutV59_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Carousel Valve 60 Performance & Quality Diagnostics *)
bOutV60_RejectFlag := FALSE;
rV60_PeakDose_mL := rValveDeliveredVol_mL[60];
IF (NOT bValveActive[60]) AND (ePackMLState = 6) THEN
    bAlm_V60_VolHH := rValveDeliveredVol_mL[60] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));
    bAlm_V60_VolLL := (rValveDeliveredVol_mL[60] > 10.0) AND (rValveDeliveredVol_mL[60] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));
    bAlm_V60_PistonJam := (rValveDeliveredVol_mL[60] > 50.0) AND (rValvePistonPos_mm[60] < 70.0);
    bAlm_V60_DripLeak := rValveFlowRate_mL_s[60] > 1.2;
    IF bAlm_V60_VolHH OR bAlm_V60_VolLL OR bAlm_V60_PistonJam OR bAlm_V60_DripLeak THEN
        bOutV60_RejectFlag := TRUE;
        bOutRejectDiverter := TRUE;
        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
    ELSE
        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
    END_IF;
END_IF;

(* Update instantaneous production reject rate KPI [%] *)
rOutRejectRate_pct := (UDINT_TO_REAL(udiTotalBottlesRejected) / MAX(1.0, UDINT_TO_REAL(udiTotalBottlesProduced + udiTotalBottlesRejected))) * 100.0;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CAT 4 PL e       *)
(* ============================================================================ *)

(* --- 6.1 Dual-Channel Discrepancy Monitoring (Max 50 ms - 200 ms) --- *)
(* SIF 1: Emergency Stop Pushbuttons (ChA vs ChB) *)
IF bSafetyEStop_ChA <> bSafetyEStop_ChB THEN
    rSafetyDiscrepTimerEStop_ms := rSafetyDiscrepTimerEStop_ms + rScanTime_ms;
    IF rSafetyDiscrepTimerEStop_ms >= 50.0 THEN
        bSafetyLatchedTrip := TRUE;
    END_IF;
ELSE
    rSafetyDiscrepTimerEStop_ms := 0.0;
END_IF;

(* SIF 2: Isolator Transparent Safety Doors (ChA vs ChB) *)
IF bSafetyGuardDoors_ChA <> bSafetyGuardDoors_ChB THEN
    rSafetyDiscrepTimerDoors_ms := rSafetyDiscrepTimerDoors_ms + rScanTime_ms;
    IF rSafetyDiscrepTimerDoors_ms >= 50.0 THEN
        bSafetyLatchedTrip := TRUE;
    END_IF;
ELSE
    rSafetyDiscrepTimerDoors_ms := 0.0;
END_IF;

(* SIF 3: Isolator Glove-Port Interlocks (ChA vs ChB) *)
IF bSafetyGlovePorts_ChA <> bSafetyGlovePorts_ChB THEN
    rSafetyDiscrepTimerGloves_ms := rSafetyDiscrepTimerGloves_ms + rScanTime_ms;
    IF rSafetyDiscrepTimerGloves_ms >= 100.0 THEN
        bSafetyLatchedTrip := TRUE;
    END_IF;
ELSE
    rSafetyDiscrepTimerGloves_ms := 0.0;
END_IF;

(* SIF 4: LN2 Cryogenic Pipe Containment Barrier (ChA vs ChB) *)
IF bSafetyCryoBarrier_ChA <> bSafetyCryoBarrier_ChB THEN
    rSafetyDiscrepTimerCryo_ms := rSafetyDiscrepTimerCryo_ms + rScanTime_ms;
    IF rSafetyDiscrepTimerCryo_ms >= 100.0 THEN
        bSafetyLatchedTrip := TRUE;
    END_IF;
ELSE
    rSafetyDiscrepTimerCryo_ms := 0.0;
END_IF;

(* SIF 5: Pneumatic Safety Exhaust Dump Valve Monitor (ChA vs ChB) *)
IF bSafetyPneuDump_ChA <> bSafetyPneuDump_ChB THEN
    rSafetyDiscrepTimerPneu_ms := rSafetyDiscrepTimerPneu_ms + rScanTime_ms;
    IF rSafetyDiscrepTimerPneu_ms >= 150.0 THEN
        bSafetyLatchedTrip := TRUE;
    END_IF;
ELSE
    rSafetyDiscrepTimerPneu_ms := 0.0;
END_IF;

(* SIF 6: External Device Monitoring (EDM) Contactor Feedback *)
IF bSafetyEDM_Contactor1 <> bSafetyEDM_Contactor2 THEN
    rSafetyEDMTimer_ms := rSafetyEDMTimer_ms + rScanTime_ms;
    IF rSafetyEDMTimer_ms >= 200.0 THEN
        bSafetyLatchedTrip := TRUE;
    END_IF;
ELSE
    rSafetyEDMTimer_ms := 0.0;
END_IF;

(* Direct Contact Opening Check (Active-Low Fail-Safe) *)
IF (NOT bSafetyEStop_ChA) OR (NOT bSafetyEStop_ChB) OR
   ((NOT bSafetyGuardDoors_ChA) AND (NOT bCmdSterileBarrierOverride)) OR
   ((NOT bSafetyGuardDoors_ChB) AND (NOT bCmdSterileBarrierOverride)) OR
   (NOT bSafetyGlovePorts_ChA) OR (NOT bSafetyGlovePorts_ChB) OR
   (NOT bSafetyCryoBarrier_ChA) OR (NOT bSafetyCryoBarrier_ChB) THEN
    bSafetyLatchedTrip := TRUE;
END_IF;

(* --- 6.2 Manual Safety Reset Logic & Permissive Evaluation --- *)
bSafetyCircuitHealthy := bSafetyEStop_ChA AND bSafetyEStop_ChB AND
                        (bSafetyGuardDoors_ChA OR bCmdSterileBarrierOverride) AND
                        (bSafetyGuardDoors_ChB OR bCmdSterileBarrierOverride) AND
                        bSafetyGlovePorts_ChA AND bSafetyGlovePorts_ChB AND
                        bSafetyCryoBarrier_ChA AND bSafetyCryoBarrier_ChB AND
                        bSafetyPneuDump_ChA AND bSafetyPneuDump_ChB AND
                        bSafetyEDM_Contactor1 AND bSafetyEDM_Contactor2;

bSafetyResetPermissive := bSafetyCircuitHealthy AND (rRampSpeedTarget_bph <= 0.0);

IF bSafetyResetPermissive AND bSafetyResetButton THEN
    bSafetyLatchedTrip := FALSE;
END_IF;

(* --- 6.3 Safe State Actuation Outputs --- *)
bSIF_SafetyFault := bSafetyLatchedTrip;
bOutSIF_SafetyFault := bSafetyLatchedTrip;

IF NOT bSafetyLatchedTrip THEN
    bOutSIF_STO_Healthy := TRUE;
    bOutSIF_PneuDump_Energized := TRUE;
    bOutLN2EmergencyShutoff := TRUE;
ELSE
    (* Trip all safety actuators to fail-safe de-energized states *)
    bOutSIF_STO_Healthy := FALSE;
    bOutSIF_PneuDump_Energized := FALSE;
    bOutLN2EmergencyShutoff := FALSE;
    bOutProductInletValve := FALSE;
    bOutSIPSteamInletValve := FALSE;
END_IF;

(* ============================================================================ *)
(* PHASE 7: 32-BIT INDUSTRIAL TELEMETRY & 50-BOTTLE ROLLING SPC Cpk / TRENDS    *)
(* ============================================================================ *)

(* --- 7.1 Bit-Packed Operational Status & PackML Registers --- *)
dwOutPackML_Word := SHL(INT_TO_DWORD(ePackMLState), 0) OR
                    SHL(INT_TO_DWORD(iCmdUnitMode), 8) OR
                    SHL(INT_TO_DWORD(iCIPStep), 16);

dwOutStatusWord_01 := 16#00000000;
IF ePackMLState = 6 THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00000001; END_IF;
IF ePackMLState = 4 THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00000002; END_IF;
IF ePackMLState = 5 THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00000004; END_IF;
IF ePackMLState = 11 THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00000008; END_IF;
IF ePackMLState = 2 THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00000010; END_IF;
IF ePackMLState = 9 THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00000020; END_IF;
IF bCIPSequenceActive THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00000040; END_IF;
IF bCIPSequenceComplete THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00000080; END_IF;
IF bCmdMPCEnable THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00000100; END_IF;
IF bCmdLN2DosingEnable THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00000200; END_IF;
IF bOutRejectDiverter THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00000400; END_IF;
IF bSafetyCircuitHealthy THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00000800; END_IF;
IF bOutSIF_STO_Healthy THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00001000; END_IF;
IF bOutSIF_PneuDump_Energized THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00002000; END_IF;
IF bOutLN2EmergencyShutoff THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00004000; END_IF;
IF bNelsonRule1_Triggered THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00010000; END_IF;
IF bNelsonRule2_Triggered THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00020000; END_IF;
IF bNelsonRule3_Triggered THEN dwOutStatusWord_01 := dwOutStatusWord_01 OR 16#00040000; END_IF;

(* Pack 32-Bit Alarm Words *)
dwOutAlarmWord_01 := 16#00000000;
IF bAlm_TankPress_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00000001; END_IF;
IF bAlm_TankPress_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00000002; END_IF;
IF bAlm_TankTemp_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00000004; END_IF;
IF bAlm_TankTemp_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00000008; END_IF;
IF bAlm_IsolatorPress_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00000010; END_IF;
IF bAlm_IsolatorPress_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00000020; END_IF;
IF bAlm_LN2Press_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00000040; END_IF;
IF bAlm_LN2Press_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00000080; END_IF;
IF bAlm_HeadPress_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00000100; END_IF;
IF bAlm_HeadPress_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00000200; END_IF;
IF bAlm_HeadO2_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00000400; END_IF;
IF bAlm_HeadO2_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00000800; END_IF;
IF bAlm_CIPTemp_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00001000; END_IF;
IF bAlm_CIPTemp_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00002000; END_IF;
IF bAlm_CIPCond_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00004000; END_IF;
IF bAlm_CIPCond_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00008000; END_IF;
IF bAlm_DummyCupAir_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00010000; END_IF;
IF bAlm_DummyCupAir_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00020000; END_IF;
IF bAlm_HEPADP_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00040000; END_IF;
IF bAlm_HEPADP_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00080000; END_IF;
IF bAlm_VHPConc_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00100000; END_IF;
IF bAlm_VHPConc_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00200000; END_IF;
IF bAlm_SteamPress_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00400000; END_IF;
IF bAlm_SteamPress_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#00800000; END_IF;
IF bAlm_InfeedFlow_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#01000000; END_IF;
IF bAlm_InfeedFlow_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#02000000; END_IF;
IF bAlm_CapperSpd_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#04000000; END_IF;
IF bAlm_CapperSpd_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#08000000; END_IF;
IF bAlm_LN2Level_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#10000000; END_IF;
IF bAlm_LN2Level_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#20000000; END_IF;
IF bAlm_TurretTrq_HH THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#40000000; END_IF;
IF bAlm_TurretTrq_LL THEN dwOutAlarmWord_01 := dwOutAlarmWord_01 OR 16#80000000; END_IF;

(* Pack Valve Health Registers (30 Valves Per DWORD) *)
dwOutValvesHealthy_01_30 := 16#00000000;
IF bValveHealthy[1] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00000001; END_IF;
IF bValveHealthy[2] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00000002; END_IF;
IF bValveHealthy[3] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00000004; END_IF;
IF bValveHealthy[4] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00000008; END_IF;
IF bValveHealthy[5] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00000010; END_IF;
IF bValveHealthy[6] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00000020; END_IF;
IF bValveHealthy[7] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00000040; END_IF;
IF bValveHealthy[8] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00000080; END_IF;
IF bValveHealthy[9] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00000100; END_IF;
IF bValveHealthy[10] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00000200; END_IF;
IF bValveHealthy[11] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00000400; END_IF;
IF bValveHealthy[12] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00000800; END_IF;
IF bValveHealthy[13] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00001000; END_IF;
IF bValveHealthy[14] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00002000; END_IF;
IF bValveHealthy[15] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00004000; END_IF;
IF bValveHealthy[16] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00008000; END_IF;
IF bValveHealthy[17] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00010000; END_IF;
IF bValveHealthy[18] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00020000; END_IF;
IF bValveHealthy[19] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00040000; END_IF;
IF bValveHealthy[20] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00080000; END_IF;
IF bValveHealthy[21] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00100000; END_IF;
IF bValveHealthy[22] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00200000; END_IF;
IF bValveHealthy[23] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00400000; END_IF;
IF bValveHealthy[24] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#00800000; END_IF;
IF bValveHealthy[25] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#01000000; END_IF;
IF bValveHealthy[26] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#02000000; END_IF;
IF bValveHealthy[27] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#04000000; END_IF;
IF bValveHealthy[28] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#08000000; END_IF;
IF bValveHealthy[29] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#10000000; END_IF;
IF bValveHealthy[30] THEN dwOutValvesHealthy_01_30 := dwOutValvesHealthy_01_30 OR 16#20000000; END_IF;

dwOutValvesHealthy_31_60 := 16#00000000;
IF bValveHealthy[31] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00000001; END_IF;
IF bValveHealthy[32] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00000002; END_IF;
IF bValveHealthy[33] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00000004; END_IF;
IF bValveHealthy[34] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00000008; END_IF;
IF bValveHealthy[35] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00000010; END_IF;
IF bValveHealthy[36] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00000020; END_IF;
IF bValveHealthy[37] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00000040; END_IF;
IF bValveHealthy[38] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00000080; END_IF;
IF bValveHealthy[39] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00000100; END_IF;
IF bValveHealthy[40] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00000200; END_IF;
IF bValveHealthy[41] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00000400; END_IF;
IF bValveHealthy[42] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00000800; END_IF;
IF bValveHealthy[43] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00001000; END_IF;
IF bValveHealthy[44] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00002000; END_IF;
IF bValveHealthy[45] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00004000; END_IF;
IF bValveHealthy[46] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00008000; END_IF;
IF bValveHealthy[47] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00010000; END_IF;
IF bValveHealthy[48] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00020000; END_IF;
IF bValveHealthy[49] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00040000; END_IF;
IF bValveHealthy[50] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00080000; END_IF;
IF bValveHealthy[51] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00100000; END_IF;
IF bValveHealthy[52] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00200000; END_IF;
IF bValveHealthy[53] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00400000; END_IF;
IF bValveHealthy[54] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#00800000; END_IF;
IF bValveHealthy[55] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#01000000; END_IF;
IF bValveHealthy[56] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#02000000; END_IF;
IF bValveHealthy[57] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#04000000; END_IF;
IF bValveHealthy[58] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#08000000; END_IF;
IF bValveHealthy[59] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#10000000; END_IF;
IF bValveHealthy[60] THEN dwOutValvesHealthy_31_60 := dwOutValvesHealthy_31_60 OR 16#20000000; END_IF;

(* --- 7.2 Rolling 50-Bottle Statistical Process Control (SPC) Ring Buffers --- *)
IF bCmdResetSPCBuffers THEN
    iSPC_HeadPtr := 1;
    iSPC_SampleCount := 0;
    bSPC_BufferFilled := FALSE;
    FOR iLoopIdx := 1 TO 50 DO
        spc_buf_volume[iLoopIdx] := rSpFillVolume_mL;
        spc_buf_ln2_mass[iLoopIdx] := rSpLN2DoseMass_mg;
        spc_buf_headspace_p[iLoopIdx] := rSpHeadspacePress_bar;
        spc_buf_o2_residual[iLoopIdx] := 0.20;
    END_FOR;
END_IF;

(* Ingest New Container Quality Metrics on Successful Dose Exit *)
IF (ePackMLState = 6) AND (rCarouselSpeed_rpm > 1.0) THEN
    spc_buf_volume[iSPC_HeadPtr] := x_state[3] + rSpFillVolume_mL;
    spc_buf_ln2_mass[iSPC_HeadPtr] := x_state[5];
    spc_buf_headspace_p[iSPC_HeadPtr] := x_state[6];
    spc_buf_o2_residual[iSPC_HeadPtr] := rLaserHeadspaceO2_pct;

    iSPC_HeadPtr := iSPC_HeadPtr + 1;
    IF iSPC_HeadPtr > 50 THEN
        iSPC_HeadPtr := 1;
        bSPC_BufferFilled := TRUE;
    END_IF;
    IF NOT bSPC_BufferFilled THEN
        iSPC_SampleCount := MIN(50, iSPC_SampleCount + 1);
    ELSE
        iSPC_SampleCount := 50;
    END_IF;
END_IF;

(* Evaluate Population Statistics across Rolling 50-Bottle Ring Buffer *)
rSPC_Vol_Sum := 0.0; rSPC_Vol_SumSq := 0.0;
rSPC_LN2_Sum := 0.0; rSPC_LN2_SumSq := 0.0;
rSPC_Press_Sum := 0.0; rSPC_Press_SumSq := 0.0;
rSPC_O2_Sum := 0.0; rSPC_O2_SumSq := 0.0;

FOR iLoopIdx := 1 TO 50 DO
    rTempA := spc_buf_volume[iLoopIdx];
    rSPC_Vol_Sum := rSPC_Vol_Sum + rTempA;
    rSPC_Vol_SumSq := rSPC_Vol_SumSq + (rTempA * rTempA);

    rTempB := spc_buf_ln2_mass[iLoopIdx];
    rSPC_LN2_Sum := rSPC_LN2_Sum + rTempB;
    rSPC_LN2_SumSq := rSPC_LN2_SumSq + (rTempB * rTempB);

    rTempC := spc_buf_headspace_p[iLoopIdx];
    rSPC_Press_Sum := rSPC_Press_Sum + rTempC;
    rSPC_Press_SumSq := rSPC_Press_SumSq + (rTempC * rTempC);

    rTempD := spc_buf_o2_residual[iLoopIdx];
    rSPC_O2_Sum := rSPC_O2_Sum + rTempD;
    rSPC_O2_SumSq := rSPC_O2_SumSq + (rTempD * rTempD);
END_FOR;

(* Fill Volume Capability Cpk Evaluation (USL = Sp + Tol, LSL = Sp - Tol) *)
rOutMeanFillVolume_mL := rSPC_Vol_Sum / 50.0;
rTempA := (rSPC_Vol_SumSq - ((rSPC_Vol_Sum * rSPC_Vol_Sum) / 50.0)) / 49.0;
rOutSigmaFillVolume_mL := SQRT(MAX(0.00001, rTempA));
rTempB := (rSpFillVolume_mL + rSpFillTolerance_mL) - rOutMeanFillVolume_mL; (* USL delta *)
rTempC := rOutMeanFillVolume_mL - (rSpFillVolume_mL - rSpFillTolerance_mL); (* LSL delta *)
rOutCpkFillVolume := MIN(rTempB / (3.0 * MAX(0.001, rOutSigmaFillVolume_mL)), rTempC / (3.0 * MAX(0.001, rOutSigmaFillVolume_mL)));

(* Headspace Pressure Capability Cpk (Target 1.25 bar, USL 1.65, LSL 0.85) *)
rTempA := rSPC_Press_Sum / 50.0;
rTempB := (rSPC_Press_SumSq - ((rSPC_Press_Sum * rSPC_Press_Sum) / 50.0)) / 49.0;
rTempC := SQRT(MAX(0.00001, rTempB));
rOutCpkHeadspacePress := MIN((1.65 - rTempA) / (3.0 * MAX(0.001, rTempC)), (rTempA - 0.85) / (3.0 * MAX(0.001, rTempC)));

(* Residual O2 Capability Cpk (Target 0.22%, USL 0.50%, LSL 0.00%) *)
rTempA := rSPC_O2_Sum / 50.0;
rTempB := (rSPC_O2_SumSq - ((rSPC_O2_Sum * rSPC_O2_Sum) / 50.0)) / 49.0;
rTempC := SQRT(MAX(0.00001, rTempB));
rOutCpkHeadspaceO2 := (0.50 - rTempA) / (3.0 * MAX(0.001, rTempC));

(* Nelson Rule 1: One sample beyond 3-sigma limits *)
rTempA := spc_buf_volume[MAX(1, iSPC_HeadPtr - 1)];
IF ABS(rTempA - rOutMeanFillVolume_mL) > (3.0 * rOutSigmaFillVolume_mL) THEN
    bNelsonRule1_Triggered := TRUE;
ELSE
    bNelsonRule1_Triggered := FALSE;
END_IF;

(* Nelson Rule 2: Nine consecutive samples on the same side of center line *)
bNelsonRule2_Triggered := TRUE;
FOR iLoopIdx := 1 TO 9 DO
    iSubIdx := iSPC_HeadPtr - iLoopIdx;
    IF iSubIdx < 1 THEN iSubIdx := iSubIdx + 50; END_IF;
    IF spc_buf_volume[iSubIdx] < rOutMeanFillVolume_mL THEN
        bNelsonRule2_Triggered := FALSE;
    END_IF;
END_FOR;

(* Nelson Rule 3: Six consecutive samples steadily increasing or decreasing *)
bNelsonRule3_Triggered := TRUE;
FOR iLoopIdx := 1 TO 5 DO
    iSubIdx := iSPC_HeadPtr - iLoopIdx;
    IF iSubIdx < 1 THEN iSubIdx := iSubIdx + 50; END_IF;
    rTempA := spc_buf_volume[iSubIdx];
    iSubIdx := iSubIdx - 1;
    IF iSubIdx < 1 THEN iSubIdx := iSubIdx + 50; END_IF;
    rTempB := spc_buf_volume[iSubIdx];
    IF rTempA <= rTempB THEN
        bNelsonRule3_Triggered := FALSE;
    END_IF;
END_FOR;

END_FUNCTION_BLOCK