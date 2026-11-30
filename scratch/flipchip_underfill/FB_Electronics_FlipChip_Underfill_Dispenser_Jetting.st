FUNCTION_BLOCK FB_Electronics_FlipChip_Underfill_Dispenser_Jetting
(* ============================================================================ *)
(* CYBER-PHYSICAL AUTOMATION ENGINE: HIGH-SPEED FLIP-CHIP UNDERFILL & CAPILLARY  *)
(* DISPENSING CELL WITH HIGH-FREQUENCY PIEZOELECTRIC JETTING VALVE (UP TO 500 Hz) *)
(* DOMAIN: Electronics & Advanced Semiconductor Packaging Automation            *)
(* TARGET ASSET: High-Speed Automated Flip-Chip Underfill & Capillary Dispenser *)
(* SUBSYSTEM ARCHITECTURE:                                                     *)
(*   1. Piezoelectric Jetting Valve Stack with High-Voltage Driver (0-150V)     *)
(*      and Integrated Nozzle Body Micro-Cartridge Thermal Regulator            *)
(*   2. Dynamic Multi-Zone Vacuum Substrate Chuck Pre-Heating (80.0 deg C)     *)
(*      with Closed-Loop Platinum RTD Observer Feedback & Suction Monitoring    *)
(*   3. Dual-Camera Machine Vision System for Sub-Pixel Die Edge Alignment,    *)
(*      Substrate Fiducial Registration & Underfill Wetting Fillet Inspection   *)
(*   4. Non-Contact Laser Displacement Surface Height Profilometer for Dynamic  *)
(*      Substrate Warpage Compensation & Fly-Height Real-Time Tracking          *)
(*   5. Viscosity Thermal Compensation Observer for Non-Newtonian Epoxy Resins  *)
(*      with Arrhenius Temperature Dependency & Pot-Life Cross-Linking Tracker  *)
(*   6. Real-Time In-Situ Microbalance Weight Scale Dot Mass Calibration        *)
(*   7. 6-Triad 2oo3 TMR Sensor Voting with Bumpless Degradation & Slew Filters *)
(*   8. 8x8 Discrete State-Space Luenberger Observer (x[k+1]=A*x+B*u+L*(y-y_hat))*)
(*   9. Receding-Horizon N=8 MPC with Unrolled Projected Gradient Descent (PGD) *)
(*  10. 17-State PackML FSM with 16-Substate Underfill Dispensing Sequencer      *)
(*  11. ANSI/ISA-18.2 24-Channel Alarm Trip Matrix (HH, H, L, LL) & SPC Cpk      *)
(*  12. ISO 13849-1 Category 4 Performance Level e (PL e) Dual-Channel Safety   *)
(*  13. Bit-Packed 32-Bit Industry 4.0 Telemetry & Process Diagnostics Registers *)
(* ============================================================================ *)

VAR_INPUT
    (* --- System Clock, Real-Time Scan & Supervisory Operator Commands --- *)
    bEnable                         : BOOL := FALSE;       (* Master PLC function block enable control flag [-] *)
    rDtMs                           : REAL := 0.250;       (* Deterministic real-time task scan cycle period [ms] *)
    bCmdStart                       : BOOL := FALSE;       (* PackML supervisory operator cycle start command [-] *)
    bCmdStop                        : BOOL := FALSE;       (* PackML supervisory controlled cycle stop command [-] *)
    bCmdHold                        : BOOL := FALSE;       (* PackML operator process hold command [-] *)
    bCmdUnhold                      : BOOL := FALSE;       (* PackML operator process resume command [-] *)
    bCmdSuspend                     : BOOL := FALSE;       (* PackML process starvation/suspend command [-] *)
    bCmdUnsuspend                   : BOOL := FALSE;       (* PackML process unsuspend command [-] *)
    bCmdAbort                       : BOOL := FALSE;       (* PackML immediate emergency abort command [-] *)
    bCmdClear                       : BOOL := FALSE;       (* PackML fault clear command [-] *)
    bCmdReset                       : BOOL := FALSE;       (* PackML reset to IDLE sequence command [-] *)
    bAlarmShelveCmd                 : BOOL := FALSE;       (* Operator alarm shelving toggle command [-] *)
    bAlarmAckCmd                    : BOOL := FALSE;       (* Operator master alarm acknowledge command [-] *)
    bManualModeReq                  : BOOL := FALSE;       (* Manual service and maintenance mode request flag [-] *)
    rManualZCurrentA                : REAL := 0.0;         (* Manual Z-axis voice coil current setpoint [A] *)
    rManualPiezoFreqHz              : REAL := 0.0;         (* Manual piezoelectric jetting valve frequency setpoint [Hz] *)
    rManualSyringePressBar          : REAL := 0.0;         (* Manual syringe pneumatic fluid delivery pressure setpoint [bar] *)
    rManualNozzlePwmPct             : REAL := 0.0;         (* Manual nozzle heater PWM duty cycle override [%] *)
    rManualChuckZone1PwmPct         : REAL := 0.0;         (* Manual chuck heater zone 1 PWM duty cycle override [%] *)
    rManualChuckZone2PwmPct         : REAL := 0.0;         (* Manual chuck heater zone 2 PWM duty cycle override [%] *)

    (* --- TMR Triad 1: Syringe Fluid Delivery Pressure Sensors [bar] --- *)
    rSyringePressChA_bar            : REAL := 0.0;         (* Syringe fluid pneumatic pressure transducer Channel A [bar] *)
    rSyringePressChB_bar            : REAL := 0.0;         (* Syringe fluid pneumatic pressure transducer Channel B [bar] *)
    rSyringePressChC_bar            : REAL := 0.0;         (* Syringe fluid pneumatic pressure transducer Channel C [bar] *)

    (* --- TMR Triad 2: Vacuum Substrate Chuck Zone 1 Platinum RTD Temperature [deg C] --- *)
    rChuckTempZ1ChA_degC            : REAL := 25.0;        (* Substrate chuck heating zone 1 Platinum RTD Channel A [deg C] *)
    rChuckTempZ1ChB_degC            : REAL := 25.0;        (* Substrate chuck heating zone 1 Platinum RTD Channel B [deg C] *)
    rChuckTempZ1ChC_degC            : REAL := 25.0;        (* Substrate chuck heating zone 1 Platinum RTD Channel C [deg C] *)

    (* --- TMR Triad 3: Vacuum Substrate Chuck Zone 2 Platinum RTD Temperature [deg C] --- *)
    rChuckTempZ2ChA_degC            : REAL := 25.0;        (* Substrate chuck heating zone 2 Platinum RTD Channel A [deg C] *)
    rChuckTempZ2ChB_degC            : REAL := 25.0;        (* Substrate chuck heating zone 2 Platinum RTD Channel B [deg C] *)
    rChuckTempZ2ChC_degC            : REAL := 25.0;        (* Substrate chuck heating zone 2 Platinum RTD Channel C [deg C] *)

    (* --- TMR Triad 4: Vacuum Chuck Suction Hold-Down Pressure [kPa] --- *)
    rChuckVacPressChA_kPa           : REAL := 0.0;         (* Substrate vacuum chuck suction sensor Channel A [kPa] *)
    rChuckVacPressChB_kPa           : REAL := 0.0;         (* Substrate vacuum chuck suction sensor Channel B [kPa] *)
    rChuckVacPressChC_kPa           : REAL := 0.0;         (* Substrate vacuum chuck suction sensor Channel C [kPa] *)

    (* --- TMR Triad 5: Non-Contact Laser Displacement Fly-Height Sensors [um] --- *)
    rLaserFlyHeightChA_um           : REAL := 500.0;       (* Laser displacement sensor fly-height Channel A [um] *)
    rLaserFlyHeightChB_um           : REAL := 500.0;       (* Laser displacement sensor fly-height Channel B [um] *)
    rLaserFlyHeightChC_um           : REAL := 500.0;       (* Laser displacement sensor fly-height Channel C [um] *)

    (* --- TMR Triad 6: Piezoelectric Jetting Valve Nozzle Body Temperature [deg C] --- *)
    rNozzleTempChA_degC             : REAL := 25.0;        (* Jetting valve nozzle heater RTD Channel A [deg C] *)
    rNozzleTempChB_degC             : REAL := 25.0;        (* Jetting valve nozzle heater RTD Channel B [deg C] *)
    rNozzleTempChC_degC             : REAL := 25.0;        (* Jetting valve nozzle heater RTD Channel C [deg C] *)

    (* --- Dual-Camera Machine Vision Subsystem Inputs --- *)
    bVisionFiducialFound            : BOOL := FALSE;       (* Vision global fiducial registration pattern detected [-] *)
    rVisionSubstrateOffsetX_um      : REAL := 0.0;         (* Vision global substrate alignment position error X [um] *)
    rVisionSubstrateOffsetY_um      : REAL := 0.0;         (* Vision global substrate alignment position error Y [um] *)
    rVisionSubstrateTheta_mrad      : REAL := 0.0;         (* Vision global substrate alignment rotation error Theta [mrad] *)
    bVisionDieEdgeDetected          : BOOL := FALSE;       (* High-magnification camera sub-pixel die edge located [-] *)
    rVisionDieCornerX_um            : REAL := 0.0;         (* Die corner position coordinate X [um] *)
    rVisionDieCornerY_um            : REAL := 0.0;         (* Die corner position coordinate Y [um] *)
    rVisionDieStandOffGap_um        : REAL := 45.0;        (* Die standoff clearance gap between die and substrate [um] *)
    rVisionFilletWidthActual_um     : REAL := 0.0;         (* Post-dispense underfill capillary wetting fillet width [um] *)
    bVisionFilletVoidDetected       : BOOL := FALSE;       (* Post-dispense optical acoustic void detection fault [-] *)
    bVisionKozViolationDetected     : BOOL := FALSE;       (* Keep-Out Zone (KOZ) epoxy bleedout overflow breach [-] *)

    (* --- Motion Gantry & Non-Contact Profilometer Inputs --- *)
    rGantryActualPosX_mm            : REAL := 0.0;         (* High-speed linear servo actual position X [mm] *)
    rGantryActualPosY_mm            : REAL := 0.0;         (* High-speed linear servo actual position Y [mm] *)
    rGantryActualPosZ_um            : REAL := 500.0;       (* Z-axis voice coil positioning stage actual position [um] *)
    rGantryActualVelZ_mms           : REAL := 0.0;         (* Z-axis voice coil actual vertical velocity [mm/s] *)
    rSubstrateWarpageMaxZ_um        : REAL := 0.0;         (* Substrate profilometer scanned maximum warpage camber [um] *)

    (* --- In-Situ Microbalance Weight Scale Dot Calibration Inputs --- *)
    rMicrobalanceMass_mg            : REAL := 0.0;         (* Ultra-precision microbalance measured dot burst mass [mg] *)
    bMicrobalanceStable             : BOOL := FALSE;       (* Digital microbalance reading settling stability flag [-] *)

    (* --- Process Recipes & Setpoints --- *)
    rRecipeTargetDotMass_mg         : REAL := 0.0125;      (* Target single-droplet dispensing mass setpoint [mg] *)
    rRecipeFlyHeight_um             : REAL := 500.0;       (* Target dispense fly-height standoff gap [um] *)
    rRecipeDispenseSpeed_mms        : REAL := 150.0;       (* Gantry linear trajectory dispensing velocity [mm/s] *)
    rRecipeChuckTemp_degC           : REAL := 80.0;        (* Recipe vacuum chuck target pre-heating temperature [deg C] *)
    rRecipeNozzleTemp_degC          : REAL := 45.0;        (* Recipe jetting valve nozzle target temperature [deg C] *)
    rRecipeSyringePress_bar         : REAL := 2.20;        (* Recipe pneumatic syringe delivery pressure [bar] *)
    rRecipePiezoFreq_Hz             : REAL := 350.0;       (* Recipe piezoelectric jetting pulse frequency [Hz] *)
    rRecipeFilletNominalWidth_um    : REAL := 300.0;       (* Nominal target underfill capillary fillet width [um] *)

    (* --- ISO 13849-1 Cat 4 PL e Dual-Channel Safety Physical Inputs --- *)
    bSafetyEStopChA                 : BOOL := TRUE;        (* Dual-channel emergency stop pushbutton Channel A [-] *)
    bSafetyEStopChB                 : BOOL := TRUE;        (* Dual-channel emergency stop pushbutton Channel B [-] *)
    bSafetyCurtainChA               : BOOL := TRUE;        (* Infeed optical safety light curtain Channel A [-] *)
    bSafetyCurtainChB               : BOOL := TRUE;        (* Infeed optical safety light curtain Channel B [-] *)
    bSafetyDoorInterlockChA         : BOOL := TRUE;        (* Dispensing cell protective enclosure interlock Ch A [-] *)
    bSafetyDoorInterlockChB         : BOOL := TRUE;        (* Dispensing cell protective enclosure interlock Ch B [-] *)
    bPurgeExhaustAirflowSwitch      : BOOL := TRUE;        (* Solvents and epoxy vapor exhaust ventilation airflow switch [-] *)
    bSyringeSafePressureSwitch      : BOOL := TRUE;        (* Fluid syringe over-pressure burst safety rupture switch [-] *)
    bEdmContactorFbk                : BOOL := TRUE;        (* External Device Monitoring (EDM) contactor auxiliary feedback [-] *)
    bSafetyResetCmd                 : BOOL := FALSE;       (* Safety circuit manual hardware reset pushbutton [-] *)
END_VAR

VAR_OUTPUT
    (* --- PackML Machine & Process Status Outputs --- *)
    iPackMlState                    : INT := 0;            (* Current PackML deterministic machine state identifier [-] *)
    iDispenseSubState               : INT := 0;            (* Flip-chip underfill dispensing cycle execution substate [-] *)
    bCellReady                      : BOOL := FALSE;       (* Dispensing cell interlocks and temperatures ready [-] *)
    bDispenseActive                 : BOOL := FALSE;       (* Active jetting droplet deposition underway flag [-] *)
    bSubstrateClamped               : BOOL := FALSE;       (* Vacuum substrate chuck suction confirmed and clamped [-] *)
    bWarpageProfileValid            : BOOL := FALSE;       (* Substrate warpage compensation surface map verified [-] *)
    bCalibrationComplete            : BOOL := FALSE;       (* In-situ microbalance dot mass calibration finished [-] *)
    bDieUnderfillPassed             : BOOL := FALSE;       (* Capillary underfill fillet and void inspection passed [-] *)

    (* --- High-Frequency Piezo Valve & Fluid Delivery Actuator Commands --- *)
    rCmdPiezoPulseFreq_Hz           : REAL := 0.0;         (* Piezoelectric jetting valve high-frequency pulse rate [Hz] *)
    rCmdPiezoPulseWidth_ms          : REAL := 0.500;       (* Piezo valve open stroke electrical pulse duration [ms] *)
    rCmdPiezoPeakVoltage_V          : REAL := 0.0;         (* Piezo stack actuator drive peak excitation voltage [V] *)
    rCmdSyringePress_bar            : REAL := 0.0;         (* Proportional pneumatic regulator pressure setpoint [bar] *)
    rCmdNozzleHeaterDuty_pct        : REAL := 0.0;         (* Nozzle heating cartridge PWM heating duty cycle [%] *)
    rCmdChuckZone1Duty_pct          : REAL := 0.0;         (* Substrate chuck heating zone 1 SSR PWM heating duty [%] *)
    rCmdChuckZone2Duty_pct          : REAL := 0.0;         (* Substrate chuck heating zone 2 SSR PWM heating duty [%] *)
    bCmdChuckVacuumValve            : BOOL := FALSE;       (* Vacuum chuck solenoid vacuum supply valve command [-] *)
    bCmdChuckBlowOffValve           : BOOL := FALSE;       (* Vacuum chuck positive air release blow-off valve command [-] *)
    bCmdPurgeSolventValve           : BOOL := FALSE;       (* Nozzle automated solvent needle purge cleaning valve [-] *)
    bCmdVacuumSnorkelWipe           : BOOL := FALSE;       (* Vacuum nozzle tip suction blotter wipe actuator [-] *)
    rCmdZVcmCurrent_A               : REAL := 0.0;         (* Z-axis voice coil motor dynamic current output [A] *)
    rCmdZFlyHeightOffset_um         : REAL := 0.0;         (* Dynamic real-time Z fly-height warpage compensation [um] *)

    (* --- Estimated States & Process Observer Outputs --- *)
    rEstResinViscosity_mPas         : REAL := 1250.0;      (* Real-time non-Newtonian resin viscosity observer [mPa.s] *)
    rEstDotMass_mg                  : REAL := 0.0125;      (* Real-time single droplet mass estimation [mg] *)
    rEstResinPotLifeConsumed_pct    : REAL := 0.0;         (* Resin pot-life cross-linking cure progression [%] *)
    rVotedChuckTempZ1_degC          : REAL := 25.0;        (* Voted substrate chuck pre-heating zone 1 temperature [deg C] *)
    rVotedChuckTempZ2_degC          : REAL := 25.0;        (* Voted substrate chuck pre-heating zone 2 temperature [deg C] *)
    rVotedNozzleTemp_degC           : REAL := 25.0;        (* Voted jetting valve nozzle body temperature [deg C] *)
    rVotedSyringePress_bar          : REAL := 0.0;         (* Voted syringe pneumatic delivery pressure [bar] *)
    rVotedChuckVacPress_kPa         : REAL := 0.0;         (* Voted substrate chuck vacuum suction pressure [kPa] *)
    rVotedLaserFlyHeight_um         : REAL := 500.0;       (* Voted non-contact laser displacement fly-height [um] *)

    (* --- Safety Instrumented System & Telemetry Outputs --- *)
    bSafeTorqueOffActive            : BOOL := FALSE;       (* Safety Instrumented Function Cat 4 Safe Torque Off (STO) active [-] *)
    bSafeVacuumInterlockOk          : BOOL := FALSE;       (* Cat 4 substrate vacuum safety hold interlock healthy [-] *)
    bSafetySystemOk                 : BOOL := FALSE;       (* Master safety relay PL e interlocks all satisfied [-] *)
    iHighestAlarmPriority           : INT := 0;            (* ISA-18.2 highest active process alarm priority (1=Crit, 4=None) [-] *)
    dwStatusWord01                  : DWORD := 16#00000000;(* Telemetry Status Register 1: PackML & Substates [-] *)
    dwStatusWord02                  : DWORD := 16#00000000;(* Telemetry Status Register 2: TMR Voter Degraded Mask [-] *)
    dwAlarmWord01                   : DWORD := 16#00000000;(* Telemetry Alarm Register 1: ISA-18.2 Alarms 1 to 32 [-] *)
    dwAlarmUnackWord01              : DWORD := 16#00000000;(* Telemetry Alarm Register 2: Unacknowledged Alarms 1 to 32 [-] *)
    rDotMassCpk                     : REAL := 1.67;        (* Rolling 50-device statistical process capability Cpk [-] *)
    rFilletWidthCpk                 : REAL := 1.67;        (* Rolling 50-device underfill fillet width Cpk [-] *)
END_VAR

VAR
    (* --- General Loop Iterators & Intermediate Math Variables --- *)
    iIdx                            : INT := 0;            (* Primary loop index iterator [-] *)
    iJdx                            : INT := 0;            (* Secondary loop index iterator [-] *)
    iKdx                            : INT := 0;            (* Receding horizon horizon step iterator [-] *)
    rTmpVal                         : REAL := 0.0;         (* Intermediate scalar math calculation buffer [-] *)
    rTmpSum                         : REAL := 0.0;         (* Intermediate vector accumulation buffer [-] *)
    rStateDwell_ms                  : REAL := 0.0;         (* PackML state dwell duration timer accumulator [ms] *)
    rSubStateDwell_ms               : REAL := 0.0;         (* Dispense sequence substate dwell timer [ms] *)
    iPrevPackMlState                : INT := -1;           (* Previous cycle PackML machine state [-] *)
    iPrevDispenseSubState           : INT := -1;           (* Previous cycle dispensing execution substate [-] *)
    rPotLifeTimer_s                 : REAL := 0.0;         (* Epoxy resin elapsed syringe dispense life timer [s] *)
    rCapillaryFlowTimer_ms          : REAL := 0.0;         (* Capillary underfill wetting dwell timer [ms] *)
    rCleanPurgeTimer_ms             : REAL := 0.0;         (* Automated nozzle purge cycle duration timer [ms] *)
    rMicrobalanceSettleTimer_ms     : REAL := 0.0;         (* In-situ microbalance weight reading filter dwell [ms] *)
    rSqrtGuess                      : REAL := 0.0;         (* Newton-Raphson square root algorithm estimate buffer [-] *)
    rCmdGantryPosX_mm               : REAL := 0.0;         (* Commanded linear gantry target coordinate X [mm] *)
    rCmdGantryPosY_mm               : REAL := 0.0;         (* Commanded linear gantry target coordinate Y [mm] *)
    rGantryPrevPosX_mm              : REAL := 0.0;         (* Previous scan gantry coordinate X for velocity estimate [mm] *)
    rGantryPrevPosY_mm              : REAL := 0.0;         (* Previous scan gantry coordinate Y for velocity estimate [mm] *)
    rGantryVelEstX_mms              : REAL := 0.0;         (* Estimated gantry velocity X [mm/s] *)
    rGantryVelEstY_mms              : REAL := 0.0;         (* Estimated gantry velocity Y [mm/s] *)
    rGantryXyFollowErr_um           : REAL := 0.0;         (* Euclidean 2D planar tracking error norm [um] *)
    rVisionLatency_ms               : REAL := 0.0;         (* Camera vision acquisition and processing response delay [ms] *)
    rChuckTempGradient_degC         : REAL := 0.0;         (* Thermal gradient between chuck zone 1 and zone 2 [deg C] *)
    bChuckVacuumHoldingOk           : BOOL := FALSE;       (* Vacuum clamping threshold verification flag [-] *)
    rDtSec                          : REAL := 0.00025;     (* Cycle time in seconds [s] *)

    (* --- 6-Triad 2oo3 TMR Sensor Voting Variables & Timers --- *)
    iTmrDegradedMask                : DWORD := 16#00000000;(* Bitmask of currently degraded sensor voter channels [-] *)
    (* TMR Triad: Syringe [bar] *)
    bTmrSyringeValidA               : BOOL := TRUE;        (* Syringe sensor Channel A health valid [-] *)
    bTmrSyringeValidB               : BOOL := TRUE;        (* Syringe sensor Channel B health valid [-] *)
    bTmrSyringeValidC               : BOOL := TRUE;        (* Syringe sensor Channel C health valid [-] *)
    rTmrSyringeTimerA_ms            : REAL := 0.0;         (* Syringe Ch A discrepancy dwell timer [ms] *)
    rTmrSyringeTimerB_ms            : REAL := 0.0;         (* Syringe Ch B discrepancy dwell timer [ms] *)
    rTmrSyringeTimerC_ms            : REAL := 0.0;         (* Syringe Ch C discrepancy dwell timer [ms] *)
    rTmrSyringeDiffAB               : REAL := 0.0;         (* Syringe deviation |A - B| [bar] *)
    rTmrSyringeDiffBC               : REAL := 0.0;         (* Syringe deviation |B - C| [bar] *)
    rTmrSyringeDiffCA               : REAL := 0.0;         (* Syringe deviation |C - A| [bar] *)
    rTmrSyringeTol                  : REAL := 0.15;        (* Syringe discrepancy tolerance [bar] *)
    rTmrSyringeMinLim               : REAL := -0.10;       (* Syringe physical out-of-range lower limit [bar] *)
    rTmrSyringeMaxLim               : REAL := 7.00;       (* Syringe physical out-of-range upper limit [bar] *)
    rTmrSyringeTripTime_ms          : REAL := 10.0;        (* Syringe fault trip dwell delay [ms] *)
    iTmrSyringeMode                 : INT := 3;            (* Syringe voting degradation mode (3=2oo3, 2=1oo2, 1=1oo1, 0=Fail) [-] *)
    bTmrSyringeAllFault             : BOOL := FALSE;       (* Syringe all 3 channels faulty latch flag [-] *)
    rTmrSyringeRawSelect            : REAL := 0.0;         (* Syringe raw voted output prior to slew rate limiter [bar] *)
    rTmrSyringePrevOut              : REAL := 0.0;         (* Syringe previous scan voted output for bumpless filter [bar] *)
    rTmrSyringeSlewBias             : REAL := 0.0;         (* Syringe bumpless transfer bias decay accumulator [bar] *)
    rTmrSyringeMaxSlewRate          : REAL := 0.05;        (* Syringe maximum rate of change per scan [bar] *)

    (* TMR Triad: ChuckTempZ1 [deg C] *)
    bTmrChuckTempZ1ValidA               : BOOL := TRUE;        (* ChuckTempZ1 sensor Channel A health valid [-] *)
    bTmrChuckTempZ1ValidB               : BOOL := TRUE;        (* ChuckTempZ1 sensor Channel B health valid [-] *)
    bTmrChuckTempZ1ValidC               : BOOL := TRUE;        (* ChuckTempZ1 sensor Channel C health valid [-] *)
    rTmrChuckTempZ1TimerA_ms            : REAL := 0.0;         (* ChuckTempZ1 Ch A discrepancy dwell timer [ms] *)
    rTmrChuckTempZ1TimerB_ms            : REAL := 0.0;         (* ChuckTempZ1 Ch B discrepancy dwell timer [ms] *)
    rTmrChuckTempZ1TimerC_ms            : REAL := 0.0;         (* ChuckTempZ1 Ch C discrepancy dwell timer [ms] *)
    rTmrChuckTempZ1DiffAB               : REAL := 0.0;         (* ChuckTempZ1 deviation |A - B| [deg C] *)
    rTmrChuckTempZ1DiffBC               : REAL := 0.0;         (* ChuckTempZ1 deviation |B - C| [deg C] *)
    rTmrChuckTempZ1DiffCA               : REAL := 0.0;         (* ChuckTempZ1 deviation |C - A| [deg C] *)
    rTmrChuckTempZ1Tol                  : REAL := 2.50;        (* ChuckTempZ1 discrepancy tolerance [deg C] *)
    rTmrChuckTempZ1MinLim               : REAL := 5.00;       (* ChuckTempZ1 physical out-of-range lower limit [deg C] *)
    rTmrChuckTempZ1MaxLim               : REAL := 150.0;       (* ChuckTempZ1 physical out-of-range upper limit [deg C] *)
    rTmrChuckTempZ1TripTime_ms          : REAL := 25.0;        (* ChuckTempZ1 fault trip dwell delay [ms] *)
    iTmrChuckTempZ1Mode                 : INT := 3;            (* ChuckTempZ1 voting degradation mode (3=2oo3, 2=1oo2, 1=1oo1, 0=Fail) [-] *)
    bTmrChuckTempZ1AllFault             : BOOL := FALSE;       (* ChuckTempZ1 all 3 channels faulty latch flag [-] *)
    rTmrChuckTempZ1RawSelect            : REAL := 0.0;         (* ChuckTempZ1 raw voted output prior to slew rate limiter [deg C] *)
    rTmrChuckTempZ1PrevOut              : REAL := 0.0;         (* ChuckTempZ1 previous scan voted output for bumpless filter [deg C] *)
    rTmrChuckTempZ1SlewBias             : REAL := 0.0;         (* ChuckTempZ1 bumpless transfer bias decay accumulator [deg C] *)
    rTmrChuckTempZ1MaxSlewRate          : REAL := 0.25;        (* ChuckTempZ1 maximum rate of change per scan [deg C] *)

    (* TMR Triad: ChuckTempZ2 [deg C] *)
    bTmrChuckTempZ2ValidA               : BOOL := TRUE;        (* ChuckTempZ2 sensor Channel A health valid [-] *)
    bTmrChuckTempZ2ValidB               : BOOL := TRUE;        (* ChuckTempZ2 sensor Channel B health valid [-] *)
    bTmrChuckTempZ2ValidC               : BOOL := TRUE;        (* ChuckTempZ2 sensor Channel C health valid [-] *)
    rTmrChuckTempZ2TimerA_ms            : REAL := 0.0;         (* ChuckTempZ2 Ch A discrepancy dwell timer [ms] *)
    rTmrChuckTempZ2TimerB_ms            : REAL := 0.0;         (* ChuckTempZ2 Ch B discrepancy dwell timer [ms] *)
    rTmrChuckTempZ2TimerC_ms            : REAL := 0.0;         (* ChuckTempZ2 Ch C discrepancy dwell timer [ms] *)
    rTmrChuckTempZ2DiffAB               : REAL := 0.0;         (* ChuckTempZ2 deviation |A - B| [deg C] *)
    rTmrChuckTempZ2DiffBC               : REAL := 0.0;         (* ChuckTempZ2 deviation |B - C| [deg C] *)
    rTmrChuckTempZ2DiffCA               : REAL := 0.0;         (* ChuckTempZ2 deviation |C - A| [deg C] *)
    rTmrChuckTempZ2Tol                  : REAL := 2.50;        (* ChuckTempZ2 discrepancy tolerance [deg C] *)
    rTmrChuckTempZ2MinLim               : REAL := 5.00;       (* ChuckTempZ2 physical out-of-range lower limit [deg C] *)
    rTmrChuckTempZ2MaxLim               : REAL := 150.0;       (* ChuckTempZ2 physical out-of-range upper limit [deg C] *)
    rTmrChuckTempZ2TripTime_ms          : REAL := 25.0;        (* ChuckTempZ2 fault trip dwell delay [ms] *)
    iTmrChuckTempZ2Mode                 : INT := 3;            (* ChuckTempZ2 voting degradation mode (3=2oo3, 2=1oo2, 1=1oo1, 0=Fail) [-] *)
    bTmrChuckTempZ2AllFault             : BOOL := FALSE;       (* ChuckTempZ2 all 3 channels faulty latch flag [-] *)
    rTmrChuckTempZ2RawSelect            : REAL := 0.0;         (* ChuckTempZ2 raw voted output prior to slew rate limiter [deg C] *)
    rTmrChuckTempZ2PrevOut              : REAL := 0.0;         (* ChuckTempZ2 previous scan voted output for bumpless filter [deg C] *)
    rTmrChuckTempZ2SlewBias             : REAL := 0.0;         (* ChuckTempZ2 bumpless transfer bias decay accumulator [deg C] *)
    rTmrChuckTempZ2MaxSlewRate          : REAL := 0.25;        (* ChuckTempZ2 maximum rate of change per scan [deg C] *)

    (* TMR Triad: VacPress [kPa] *)
    bTmrVacPressValidA               : BOOL := TRUE;        (* VacPress sensor Channel A health valid [-] *)
    bTmrVacPressValidB               : BOOL := TRUE;        (* VacPress sensor Channel B health valid [-] *)
    bTmrVacPressValidC               : BOOL := TRUE;        (* VacPress sensor Channel C health valid [-] *)
    rTmrVacPressTimerA_ms            : REAL := 0.0;         (* VacPress Ch A discrepancy dwell timer [ms] *)
    rTmrVacPressTimerB_ms            : REAL := 0.0;         (* VacPress Ch B discrepancy dwell timer [ms] *)
    rTmrVacPressTimerC_ms            : REAL := 0.0;         (* VacPress Ch C discrepancy dwell timer [ms] *)
    rTmrVacPressDiffAB               : REAL := 0.0;         (* VacPress deviation |A - B| [kPa] *)
    rTmrVacPressDiffBC               : REAL := 0.0;         (* VacPress deviation |B - C| [kPa] *)
    rTmrVacPressDiffCA               : REAL := 0.0;         (* VacPress deviation |C - A| [kPa] *)
    rTmrVacPressTol                  : REAL := 5.00;        (* VacPress discrepancy tolerance [kPa] *)
    rTmrVacPressMinLim               : REAL := -102.0;       (* VacPress physical out-of-range lower limit [kPa] *)
    rTmrVacPressMaxLim               : REAL := 10.0;       (* VacPress physical out-of-range upper limit [kPa] *)
    rTmrVacPressTripTime_ms          : REAL := 15.0;        (* VacPress fault trip dwell delay [ms] *)
    iTmrVacPressMode                 : INT := 3;            (* VacPress voting degradation mode (3=2oo3, 2=1oo2, 1=1oo1, 0=Fail) [-] *)
    bTmrVacPressAllFault             : BOOL := FALSE;       (* VacPress all 3 channels faulty latch flag [-] *)
    rTmrVacPressRawSelect            : REAL := 0.0;         (* VacPress raw voted output prior to slew rate limiter [kPa] *)
    rTmrVacPressPrevOut              : REAL := 0.0;         (* VacPress previous scan voted output for bumpless filter [kPa] *)
    rTmrVacPressSlewBias             : REAL := 0.0;         (* VacPress bumpless transfer bias decay accumulator [kPa] *)
    rTmrVacPressMaxSlewRate          : REAL := 1.50;        (* VacPress maximum rate of change per scan [kPa] *)

    (* TMR Triad: LaserFlyHeight [um] *)
    bTmrLaserFlyHeightValidA               : BOOL := TRUE;        (* LaserFlyHeight sensor Channel A health valid [-] *)
    bTmrLaserFlyHeightValidB               : BOOL := TRUE;        (* LaserFlyHeight sensor Channel B health valid [-] *)
    bTmrLaserFlyHeightValidC               : BOOL := TRUE;        (* LaserFlyHeight sensor Channel C health valid [-] *)
    rTmrLaserFlyHeightTimerA_ms            : REAL := 0.0;         (* LaserFlyHeight Ch A discrepancy dwell timer [ms] *)
    rTmrLaserFlyHeightTimerB_ms            : REAL := 0.0;         (* LaserFlyHeight Ch B discrepancy dwell timer [ms] *)
    rTmrLaserFlyHeightTimerC_ms            : REAL := 0.0;         (* LaserFlyHeight Ch C discrepancy dwell timer [ms] *)
    rTmrLaserFlyHeightDiffAB               : REAL := 0.0;         (* LaserFlyHeight deviation |A - B| [um] *)
    rTmrLaserFlyHeightDiffBC               : REAL := 0.0;         (* LaserFlyHeight deviation |B - C| [um] *)
    rTmrLaserFlyHeightDiffCA               : REAL := 0.0;         (* LaserFlyHeight deviation |C - A| [um] *)
    rTmrLaserFlyHeightTol                  : REAL := 25.0;        (* LaserFlyHeight discrepancy tolerance [um] *)
    rTmrLaserFlyHeightMinLim               : REAL := 50.0;       (* LaserFlyHeight physical out-of-range lower limit [um] *)
    rTmrLaserFlyHeightMaxLim               : REAL := 2500.0;       (* LaserFlyHeight physical out-of-range upper limit [um] *)
    rTmrLaserFlyHeightTripTime_ms          : REAL := 8.0;        (* LaserFlyHeight fault trip dwell delay [ms] *)
    iTmrLaserFlyHeightMode                 : INT := 3;            (* LaserFlyHeight voting degradation mode (3=2oo3, 2=1oo2, 1=1oo1, 0=Fail) [-] *)
    bTmrLaserFlyHeightAllFault             : BOOL := FALSE;       (* LaserFlyHeight all 3 channels faulty latch flag [-] *)
    rTmrLaserFlyHeightRawSelect            : REAL := 0.0;         (* LaserFlyHeight raw voted output prior to slew rate limiter [um] *)
    rTmrLaserFlyHeightPrevOut              : REAL := 0.0;         (* LaserFlyHeight previous scan voted output for bumpless filter [um] *)
    rTmrLaserFlyHeightSlewBias             : REAL := 0.0;         (* LaserFlyHeight bumpless transfer bias decay accumulator [um] *)
    rTmrLaserFlyHeightMaxSlewRate          : REAL := 8.00;        (* LaserFlyHeight maximum rate of change per scan [um] *)

    (* TMR Triad: NozzleTemp [deg C] *)
    bTmrNozzleTempValidA               : BOOL := TRUE;        (* NozzleTemp sensor Channel A health valid [-] *)
    bTmrNozzleTempValidB               : BOOL := TRUE;        (* NozzleTemp sensor Channel B health valid [-] *)
    bTmrNozzleTempValidC               : BOOL := TRUE;        (* NozzleTemp sensor Channel C health valid [-] *)
    rTmrNozzleTempTimerA_ms            : REAL := 0.0;         (* NozzleTemp Ch A discrepancy dwell timer [ms] *)
    rTmrNozzleTempTimerB_ms            : REAL := 0.0;         (* NozzleTemp Ch B discrepancy dwell timer [ms] *)
    rTmrNozzleTempTimerC_ms            : REAL := 0.0;         (* NozzleTemp Ch C discrepancy dwell timer [ms] *)
    rTmrNozzleTempDiffAB               : REAL := 0.0;         (* NozzleTemp deviation |A - B| [deg C] *)
    rTmrNozzleTempDiffBC               : REAL := 0.0;         (* NozzleTemp deviation |B - C| [deg C] *)
    rTmrNozzleTempDiffCA               : REAL := 0.0;         (* NozzleTemp deviation |C - A| [deg C] *)
    rTmrNozzleTempTol                  : REAL := 1.80;        (* NozzleTemp discrepancy tolerance [deg C] *)
    rTmrNozzleTempMinLim               : REAL := 10.0;       (* NozzleTemp physical out-of-range lower limit [deg C] *)
    rTmrNozzleTempMaxLim               : REAL := 95.0;       (* NozzleTemp physical out-of-range upper limit [deg C] *)
    rTmrNozzleTempTripTime_ms          : REAL := 20.0;        (* NozzleTemp fault trip dwell delay [ms] *)
    iTmrNozzleTempMode                 : INT := 3;            (* NozzleTemp voting degradation mode (3=2oo3, 2=1oo2, 1=1oo1, 0=Fail) [-] *)
    bTmrNozzleTempAllFault             : BOOL := FALSE;       (* NozzleTemp all 3 channels faulty latch flag [-] *)
    rTmrNozzleTempRawSelect            : REAL := 0.0;         (* NozzleTemp raw voted output prior to slew rate limiter [deg C] *)
    rTmrNozzleTempPrevOut              : REAL := 0.0;         (* NozzleTemp previous scan voted output for bumpless filter [deg C] *)
    rTmrNozzleTempSlewBias             : REAL := 0.0;         (* NozzleTemp bumpless transfer bias decay accumulator [deg C] *)
    rTmrNozzleTempMaxSlewRate          : REAL := 0.15;        (* NozzleTemp maximum rate of change per scan [deg C] *)

    (* --- First-Principles 8x8 Discrete State-Space Luenberger Observer --- *)
    x_State                         : ARRAY[1..8] OF REAL := [500.0, 0.0, 0.0125, 2.20, 45.0, 80.0, 80.0, 1250.0];
    x_Next                          : ARRAY[1..8] OF REAL := [500.0, 0.0, 0.0125, 2.20, 45.0, 80.0, 80.0, 1250.0];
    y_Meas                          : ARRAY[1..8] OF REAL := [500.0, 0.0, 0.0125, 2.20, 45.0, 80.0, 80.0, 1250.0];
    y_Hat                           : ARRAY[1..8] OF REAL := [500.0, 0.0, 0.0125, 2.20, 45.0, 80.0, 80.0, 1250.0];
    y_Innov                         : ARRAY[1..8] OF REAL := [8(0.0)];
    u_Act                           : ARRAY[1..6] OF REAL := [0.0, 350.0, 2.20, 35.0, 42.0, 42.0];
    u_Prev                          : ARRAY[1..6] OF REAL := [0.0, 350.0, 2.20, 35.0, 42.0, 42.0];
    rInnovNormSq                    : REAL := 0.0;         (* Luenberger observer innovation L2 norm squared [-] *)

    (* 8x8 Plant Dynamics Matrix A_Mat *)
    A_Mat                           : ARRAY[1..8, 1..8] OF REAL := [
        0.982000, 0.000250, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        -0.012000, 0.945000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000000, 0.912000, 0.002800, 0.000150, 0.000080, 0.000080, -0.000045,
        0.000000, 0.000000, 0.000000, 0.965000, 0.000000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.978000, 0.000400, 0.000400, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.000200, 0.985000, 0.003500, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.000200, 0.003500, 0.985000, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, -8.4500, -3.1200, -3.1200, 0.992000];

    (* 8x6 Actuator Input Matrix B_Mat *)
    B_Mat                           : ARRAY[1..8, 1..6] OF REAL := [
        18.5000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        32.8000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000035, 0.004200, 0.000080, 0.000040, 0.000040,
        0.000000, 0.000000, 0.035000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000120, 0.000000, 0.022000, 0.000000, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.015000, 0.000500,
        0.000000, 0.000000, 0.000000, 0.000000, 0.000500, 0.015000,
        0.000000, -0.045000, 0.000000, -0.185000, -0.082000, -0.082000];

    (* 8x8 Measurement Output Matrix C_Mat *)
    C_Mat                           : ARRAY[1..8, 1..8] OF REAL := [
        1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000];

    (* 8x6 Feedforward Feedthrough Matrix D_Mat *)
    D_Mat                           : ARRAY[1..8, 1..6] OF REAL := [
        0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000,
        0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];

    (* 8x8 Luenberger Observer Innovation Feedback Gain Matrix L_Gain *)
    L_Gain                          : ARRAY[1..8, 1..8] OF REAL := [
        0.2450, 0.0015, 0.0015, 0.0015, 0.0015, 0.0015, 0.0015, 0.0015,
        0.0015, 0.1820, 0.0015, 0.0015, 0.0015, 0.0015, 0.0015, 0.0015,
        0.0015, 0.0015, 0.2850, 0.0015, 0.0015, 0.0015, 0.0015, 0.0015,
        0.0015, 0.0015, 0.0015, 0.1950, 0.0015, 0.0015, 0.0015, 0.0015,
        0.0015, 0.0015, 0.0015, 0.0015, 0.1650, 0.0015, 0.0015, 0.0015,
        0.0015, 0.0015, 0.0015, 0.0015, 0.0015, 0.1550, 0.0015, 0.0015,
        0.0015, 0.0015, 0.0015, 0.0015, 0.0015, 0.0015, 0.1550, 0.0015,
        0.0015, 0.0015, 0.0015, 0.0015, 0.0015, 0.0015, 0.0015, 0.1420];

    (* --- Model Predictive Control (MPC) N=8 Receding Horizon Variables --- *)
    Q_Weight                        : ARRAY[1..8] OF REAL := [12.5, 2.8, 850.0, 45.0, 18.0, 22.0, 22.0, 0.85];
    R_Weight                        : ARRAY[1..6] OF REAL := [3.2, 0.045, 15.0, 0.12, 0.08, 0.08];
    R_SlewWeight                    : ARRAY[1..6] OF REAL := [8.5, 0.120, 35.0, 0.35, 0.25, 0.25];
    P_Term                          : ARRAY[1..8] OF REAL := [35.0, 8.5, 2400.0, 120.0, 48.0, 65.0, 65.0, 2.5];
    u_Min                           : ARRAY[1..6] OF REAL := [-5.0, 1.0, 0.20, 0.0, 0.0, 0.0];
    u_Max                           : ARRAY[1..6] OF REAL := [5.0, 500.0, 5.50, 100.0, 100.0, 100.0];
    dU_Max                          : ARRAY[1..6] OF REAL := [0.85, 45.0, 0.25, 12.0, 8.0, 8.0];
    x_Ref                           : ARRAY[1..8, 1..8] OF REAL := [64(0.0)];
    x_Pred                          : ARRAY[1..8, 1..8] OF REAL := [64(0.0)];
    u_Seq                           : ARRAY[1..8, 1..6] OF REAL := [48(0.0)];
    lambda_Adj                      : ARRAY[1..8, 1..8] OF REAL := [64(0.0)];
    grad_U                          : ARRAY[1..8, 1..6] OF REAL := [48(0.0)];
    rMpcStepAlpha                   : REAL := 0.00285;     (* MPC projected gradient descent step size alpha [-] *)
    rMpcCostCurr                    : REAL := 0.0;         (* Current MPC horizon quadratic cost [J] *)
    rMpcCostPrev                    : REAL := 0.0;         (* Previous MPC iteration quadratic cost [J] *)
    rMpcGradNorm                    : REAL := 0.0;         (* MPC cost gradient Frobenius norm squared [-] *)
    rMpcTotalCost_J                 : REAL := 0.0;         (* Evaluated optimal trajectory performance metric [J] *)
    bMpcConverged                   : BOOL := FALSE;       (* Projected gradient descent convergence flag [-] *)
    bMpcBumplessTrack               : BOOL := FALSE;       (* Manual-to-auto bumpless tracking state [-] *)

    (* --- Non-Newtonian Resin Viscosity & Pot-Life Arrhenius Model Parameters --- *)
    rResinRefViscosity_mPas         : REAL := 1250.0;      (* Nominal baseline viscosity at 45.0 deg C [mPa.s] *)
    rResinRefTemp_degC              : REAL := 45.0;        (* Reference temperature for nominal viscosity [deg C] *)
    rArrheniusEaOverR               : REAL := 3450.0;      (* Arrhenius activation energy over gas constant Ea/R [K] *)
    rCrossRateIndex_n               : REAL := 0.72;        (* Non-Newtonian Cross model shear-thinning index n [-] *)
    rCrossTimeConstant_s            : REAL := 0.015;       (* Cross model relaxation time constant lambda [s] *)
    rShearRateEst_s_inv             : REAL := 2500.0;      (* Estimated nozzle orifice fluid shear rate [1/s] *)
    rPotLifeDoublingTime_s          : REAL := 28800.0;     (* Resin pot-life viscosity doubling duration (8h) [s] *)
    rPotLifeCureFactor              : REAL := 1.0;         (* Cross-linking catalytic viscosity multiplication factor [-] *)
    rViscosityCorrectionTrim        : REAL := 1.0;         (* Closed-loop viscosity trim factor for dot mass compensation [-] *)

    (* --- In-Situ Microbalance Weight Calibration & Dot Trimming Variables --- *)
    rCalibTareMass_mg               : REAL := 0.0;         (* Tare reading before calibration burst [mg] *)
    rCalibBurstMass_mg              : REAL := 0.0;         (* Total accumulated mass dispensed in calibration burst [mg] *)
    iCalibBurstDotCount             : INT := 100;          (* Number of droplets in calibration burst [-] *)
    rCalibMeasuredDotMass_mg        : REAL := 0.0125;      (* Derived single droplet mass [mg] *)
    rCalibMassError_mg              : REAL := 0.0;         (* Deviation from recipe target mass [mg] *)
    rCalibIntegralTrim              : REAL := 0.0;         (* Integral trim accumulator for pulse width correction [-] *)
    rTrimmedPulseWidth_ms           : REAL := 0.500;       (* Dynamically calibrated piezo open pulse duration [ms] *)
    rTrimmedSyringePress_bar        : REAL := 2.20;        (* Dynamically calibrated syringe delivery pressure [bar] *)

    (* --- Substrate Warpage Height Map (5x5 Grid) Variables --- *)
    arrWarpageMapZ_um               : ARRAY[1..5, 1..5] OF REAL := [25(0.0)]; (* Scanned 5x5 substrate camber matrix [um] *)
    iWarpGridRow                    : INT := 1;            (* Current warpage grid row index [-] *)
    iWarpGridCol                    : INT := 1;            (* Current warpage grid column index [-] *)
    rInterpolatedWarpageZ_um        : REAL := 0.0;         (* Bilinear interpolated warpage offset at toolpoint [um] *)

    (* --- ANSI/ISA-18.2 Process Alarm Matrix Structures (24 Channels) --- *)
    rAlmPv                          : ARRAY[1..24] OF REAL := [24(0.0)];
    rAlmHH                          : ARRAY[1..24] OF REAL := [
        5.50, 0.35, 75.0, 28.0, 110.0, 110.0, 70.0, 70.0, -60.0, 100.0, 4800.0, 95.0,
        0.0160, 0.0090, 5.00, 30.0, 4.5, 480.0, 1.0, 180.0, 460.0, 1.0, 1.0, 0.5];
    rAlmH                           : ARRAY[1..24] OF REAL := [
        4.80, 0.45, 68.0, 32.0, 95.0, 95.0, 72.0, 72.0, -68.0, 60.0, 3800.0, 85.0,
        0.0145, 0.0105, 3.50, 20.0, 3.5, 420.0, 1.0, 120.0, 420.0, 1.0, 1.0, 0.8];
    rAlmL                           : ARRAY[1..24] OF REAL := [
        0.80, 0.80, 36.0, 36.0, 65.0, 65.0, 76.0, 76.0, -85.0, -60.0, 350.0, 10.0,
        0.0110, 0.0110, 0.20, -20.0, -3.5, 50.0, 0.0, -120.0, 240.0, 0.0, 0.0, 1.2];
    rAlmLL                          : ARRAY[1..24] OF REAL := [
        0.30, 0.30, 30.0, 30.0, 50.0, 50.0, 74.0, 74.0, -90.0, -100.0, 200.0, 5.0,
        0.0090, 0.0090, 0.00, -30.0, -4.5, 10.0, 0.0, -180.0, 200.0, 0.0, 0.0, 1.0];
    rAlmHyst                        : ARRAY[1..24] OF REAL := [
        0.08, 0.08, 1.2, 1.2, 1.5, 1.5, 1.0, 1.0, 2.5, 8.0, 80.0, 2.0,
        0.0005, 0.0005, 0.30, 2.5, 0.2, 15.0, 0.0, 10.0, 15.0, 0.0, 0.0, 0.1];
    rAlmDebounceSet_ms              : ARRAY[1..24] OF REAL := [
        10.0, 10.0, 15.0, 15.0, 20.0, 20.0, 25.0, 25.0, 15.0, 12.0, 30.0, 50.0,
        15.0, 15.0, 20.0, 10.0, 10.0, 25.0, 50.0, 40.0, 30.0, 5.0, 5.0, 20.0];
    rAlmTimerHH_ms                  : ARRAY[1..24] OF REAL := [24(0.0)];
    rAlmTimerH_ms                   : ARRAY[1..24] OF REAL := [24(0.0)];
    rAlmTimerL_ms                   : ARRAY[1..24] OF REAL := [24(0.0)];
    rAlmTimerLL_ms                  : ARRAY[1..24] OF REAL := [24(0.0)];
    bAlmStateHH                     : ARRAY[1..24] OF BOOL := [24(FALSE)];
    bAlmStateH                      : ARRAY[1..24] OF BOOL := [24(FALSE)];
    bAlmStateL                      : ARRAY[1..24] OF BOOL := [24(FALSE)];
    bAlmStateLL                     : ARRAY[1..24] OF BOOL := [24(FALSE)];
    bAlmLatched                     : ARRAY[1..24] OF BOOL := [24(FALSE)];
    bAlmAcked                       : ARRAY[1..24] OF BOOL := [24(TRUE)];
    bAlmShelved                     : ARRAY[1..24] OF BOOL := [24(FALSE)];
    rAlmShelveTimer_s               : ARRAY[1..24] OF REAL := [24(0.0)];
    rAlmActiveDur_ms                : ARRAY[1..24] OF REAL := [24(0.0)];
    iAlmBasePriority                : ARRAY[1..24] OF INT := [
        1, 1, 1, 1, 1, 1, 2, 2, 1, 2, 2, 3, 2, 2, 3, 2, 2, 2, 2, 2, 2, 1, 1, 2];
    iAlmEffPriority                 : ARRAY[1..24] OF INT := [
        1, 1, 1, 1, 1, 1, 2, 2, 1, 2, 2, 3, 2, 2, 3, 2, 2, 2, 2, 2, 2, 1, 1, 2];
    iActiveAlarmCount               : INT := 0;
    iFirstOutAlarmId                : INT := 0;
    bAlarmFloodSuppressed           : BOOL := FALSE;
    bProcessHoldReq                 : BOOL := FALSE;
    bSpcTriggerSample               : BOOL := FALSE;

    (* --- Statistical Process Control (SPC) Rolling 50-Sample Buffers --- *)
    rSpcBufDotMass                  : ARRAY[1..50] OF REAL := [50(0.0125)];
    rSpcBufFilletWidth              : ARRAY[1..50] OF REAL := [50(300.0)];
    rSpcBufChuckTemp                : ARRAY[1..50] OF REAL := [50(80.0)];
    rSpcBufNozzleTemp               : ARRAY[1..50] OF REAL := [50(45.0)];
    rSpcBufSyringePress             : ARRAY[1..50] OF REAL := [50(2.20)];
    rSpcBufFlyHeight                : ARRAY[1..50] OF REAL := [50(500.0)];
    iSpcWriteIdx                    : INT := 1;            (* Rolling circular buffer write pointer [-] *)
    iSpcSampleCount                 : INT := 0;            (* Accumulated valid process samples count [-] *)
    rSpcMean                        : ARRAY[1..6] OF REAL := [6(0.0)];
    rSpcStdDev                      : ARRAY[1..6] OF REAL := [6(0.001)];
    rSpcCp                          : ARRAY[1..6] OF REAL := [6(1.67)];
    rSpcCpk                         : ARRAY[1..6] OF REAL := [6(1.67)];
    rSpcUsl                         : ARRAY[1..6] OF REAL := [0.0150, 420.0, 85.0, 50.0, 3.50, 550.0];
    rSpcLsl                         : ARRAY[1..6] OF REAL := [0.0100, 220.0, 75.0, 40.0, 1.50, 450.0];
    iSpcWeRuleViolation             : ARRAY[1..6] OF INT := [6(0)];

    (* --- ISO 13849-1 Cat 4 PL e Safety Dual-Channel Verification Variables --- *)
    bSafeEStopHealthy               : BOOL := TRUE;        (* Emergency stop dual-channel cross-monitoring ok [-] *)
    bSafeCurtainHealthy             : BOOL := TRUE;        (* Safety light curtain dual-channel cross-monitoring ok [-] *)
    bSafeDoorHealthy                : BOOL := TRUE;        (* Door interlocks dual-channel cross-monitoring ok [-] *)
    bSafeVacExhaustHealthy          : BOOL := TRUE;        (* Vacuum hold & exhaust ventilation safety ok [-] *)
    bSafeThermalHealthy             : BOOL := TRUE;        (* Thermal runaway safety healthy [-] *)
    bSafeAllChannelsOk              : BOOL := FALSE;       (* Consolidated ISO 13849-1 Cat 4 PL e safe state [-] *)
    bSafetyStoActive                : BOOL := FALSE;       (* Cat 4 Safe Torque Off active [-] *)
    rSafeEStopDisc_ms               : REAL := 0.0;         (* E-Stop dual-channel discrepancy fault timer [ms] *)
    rSafeCurtainDisc_ms             : REAL := 0.0;         (* Curtain dual-channel discrepancy fault timer [ms] *)
    rSafeDoorDisc_ms                : REAL := 0.0;         (* Door interlock dual-channel discrepancy timer [ms] *)
    rSafeEdmWatchdog_ms             : REAL := 0.0;         (* External Device Monitoring contactor feedback watchdog [ms] *)
    bSafetyFaultLatched             : BOOL := FALSE;       (* Unrecoverable safety discrepancy fault latched [-] *)
    bSafePrevResetBtn               : BOOL := FALSE;       (* Previous cycle safety reset button edge tracker [-] *)
    diSafetyTripCount               : DINT := 0;           (* Total accumulated safety trip event counter [-] *)

    (* --- OEE & Telemetry Diagnostics Variables --- *)
    diCycleHistBin0_Fast            : DINT := 0;           (* Fast cycle time histogram bin counter [-] *)
    diCycleHistBin1_Nom             : DINT := 0;           (* Nominal cycle time histogram bin counter [-] *)
    diCycleHistBin2_Slow            : DINT := 0;           (* Slow cycle time histogram bin counter [-] *)
    diCycleHistBin3_Fault           : DINT := 0;           (* Faulted cycle time histogram bin counter [-] *)
    rLastCycleTime_ms               : REAL := 2200.0;      (* Most recent substrate cycle duration [ms] *)
    rPlannedProdTime_s              : REAL := 3600.0;      (* Planned production time shift horizon [s] *)
    rActualRunTime_s                : REAL := 3200.0;      (* Actual running productive execution time [s] *)
    rTargetRate_units_min           : REAL := 25.0;        (* Target packaging dispensing rate [units/min] *)
    rActualRate_units_min           : REAL := 23.5;        (* Actual packaging dispensing throughput [units/min] *)
    diGoodUnitsCount                : DINT := 1420;        (* Count of inspected good underfilled substrates [-] *)
    diDefectUnitsCount              : DINT := 8;           (* Count of rejected or defective substrates [-] *)
    rOeeAvailability                : REAL := 0.88;        (* Real-time OEE Availability component [-] *)
    rOeePerformance                 : REAL := 0.94;        (* Real-time OEE Performance component [-] *)
    rOeeQuality                     : REAL := 0.99;        (* Real-time OEE Quality component [-] *)
    rOeeOverall_pct                 : REAL := 81.9;        (* Overall Equipment Effectiveness [%] *)
    dwTelemetryWord0                : DWORD := 16#00000000;(* Telemetry Word 0 buffer [-] *)
    dwTelemetryWord1                : DWORD := 16#00000000;(* Telemetry Word 1 buffer [-] *)
    dwTelemetryWord2                : DWORD := 16#00000000;(* Telemetry Word 2 buffer [-] *)
    dwTelemetryWord3                : DWORD := 16#00000000;(* Telemetry Word 3 buffer [-] *)
END_VAR

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS        *)
(*          AND BUMPLESS DEGRADATION ACROSS 6 CRITICAL SENSOR TRIADS           *)
(* ============================================================================ *)
iTmrDegradedMask := 16#00000000;

(* --- TMR Triad Voting Block: Syringe [bar] --- *)
(* Step 1.1: Physical Out-Of-Range (OOR) plausibility validation *)
IF (rSyringePressChA_bar < rTmrSyringeMinLim) OR (rSyringePressChA_bar > rTmrSyringeMaxLim) THEN
    bTmrSyringeValidA := FALSE;
    rTmrSyringeTimerA_ms := rTmrSyringeTripTime_ms;
END_IF;
IF (rSyringePressChB_bar < rTmrSyringeMinLim) OR (rSyringePressChB_bar > rTmrSyringeMaxLim) THEN
    bTmrSyringeValidB := FALSE;
    rTmrSyringeTimerB_ms := rTmrSyringeTripTime_ms;
END_IF;
IF (rSyringePressChC_bar < rTmrSyringeMinLim) OR (rSyringePressChC_bar > rTmrSyringeMaxLim) THEN
    bTmrSyringeValidC := FALSE;
    rTmrSyringeTimerC_ms := rTmrSyringeTripTime_ms;
END_IF;

(* Step 1.2: Pairwise cross-channel divergence magnitudes [bar] *)
rTmrSyringeDiffAB := ABS(rSyringePressChA_bar - rSyringePressChB_bar);
rTmrSyringeDiffBC := ABS(rSyringePressChB_bar - rSyringePressChC_bar);
rTmrSyringeDiffCA := ABS(rSyringePressChC_bar - rSyringePressChA_bar);

(* Step 1.3: Discrepancy dwell timers for isolated channel fault identification *)
IF (rTmrSyringeDiffAB > rTmrSyringeTol) AND (rTmrSyringeDiffCA > rTmrSyringeTol) AND (rTmrSyringeDiffBC <= rTmrSyringeTol) THEN
    rTmrSyringeTimerA_ms := rTmrSyringeTimerA_ms + rDtMs;
ELSE
    IF rTmrSyringeTimerA_ms > 0.0 THEN
        rTmrSyringeTimerA_ms := MAX(0.0, rTmrSyringeTimerA_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrSyringeDiffAB > rTmrSyringeTol) AND (rTmrSyringeDiffBC > rTmrSyringeTol) AND (rTmrSyringeDiffCA <= rTmrSyringeTol) THEN
    rTmrSyringeTimerB_ms := rTmrSyringeTimerB_ms + rDtMs;
ELSE
    IF rTmrSyringeTimerB_ms > 0.0 THEN
        rTmrSyringeTimerB_ms := MAX(0.0, rTmrSyringeTimerB_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrSyringeDiffBC > rTmrSyringeTol) AND (rTmrSyringeDiffCA > rTmrSyringeTol) AND (rTmrSyringeDiffAB <= rTmrSyringeTol) THEN
    rTmrSyringeTimerC_ms := rTmrSyringeTimerC_ms + rDtMs;
ELSE
    IF rTmrSyringeTimerC_ms > 0.0 THEN
        rTmrSyringeTimerC_ms := MAX(0.0, rTmrSyringeTimerC_ms - (0.5 * rDtMs));
    END_IF;
END_IF;

(* Step 1.4: Latch channel health degradation and allow manual reset when healthy *)
IF rTmrSyringeTimerA_ms >= rTmrSyringeTripTime_ms THEN bTmrSyringeValidA := FALSE; END_IF;
IF rTmrSyringeTimerB_ms >= rTmrSyringeTripTime_ms THEN bTmrSyringeValidB := FALSE; END_IF;
IF rTmrSyringeTimerC_ms >= rTmrSyringeTripTime_ms THEN bTmrSyringeValidC := FALSE; END_IF;
IF bCmdClear AND (rSyringePressChA_bar >= rTmrSyringeMinLim) AND (rSyringePressChA_bar <= rTmrSyringeMaxLim) AND (rTmrSyringeTimerA_ms <= 0.1) THEN bTmrSyringeValidA := TRUE; END_IF;
IF bCmdClear AND (rSyringePressChB_bar >= rTmrSyringeMinLim) AND (rSyringePressChB_bar <= rTmrSyringeMaxLim) AND (rTmrSyringeTimerB_ms <= 0.1) THEN bTmrSyringeValidB := TRUE; END_IF;
IF bCmdClear AND (rSyringePressChC_bar >= rTmrSyringeMinLim) AND (rSyringePressChC_bar <= rTmrSyringeMaxLim) AND (rTmrSyringeTimerC_ms <= 0.1) THEN bTmrSyringeValidC := TRUE; END_IF;

(* Step 1.5: 2oo3 Median Selection & Graceful 2oo2 -> 1oo1 Degradation *)
IF bTmrSyringeValidA AND bTmrSyringeValidB AND bTmrSyringeValidC THEN
    iTmrSyringeMode := 3;
    bTmrSyringeAllFault := FALSE;
    (* Exact 3-channel median computation *)
    IF ((rSyringePressChA_bar >= rSyringePressChB_bar) AND (rSyringePressChA_bar <= rSyringePressChC_bar)) OR ((rSyringePressChA_bar >= rSyringePressChC_bar) AND (rSyringePressChA_bar <= rSyringePressChB_bar)) THEN
        rTmrSyringeRawSelect := rSyringePressChA_bar;
    ELSIF ((rSyringePressChB_bar >= rSyringePressChA_bar) AND (rSyringePressChB_bar <= rSyringePressChC_bar)) OR ((rSyringePressChB_bar >= rSyringePressChC_bar) AND (rSyringePressChB_bar <= rSyringePressChA_bar)) THEN
        rTmrSyringeRawSelect := rSyringePressChB_bar;
    ELSE
        rTmrSyringeRawSelect := rSyringePressChC_bar;
    END_IF;
ELSIF bTmrSyringeValidA AND bTmrSyringeValidB THEN
    iTmrSyringeMode := 2;
    bTmrSyringeAllFault := FALSE;
    IF rTmrSyringeDiffAB <= (1.5 * rTmrSyringeTol) THEN
        rTmrSyringeRawSelect := 0.5 * (rSyringePressChA_bar + rSyringePressChB_bar);
    ELSE
        (* Pick channel closest to previous voted trajectory *)
        IF ABS(rSyringePressChA_bar - rTmrSyringePrevOut) <= ABS(rSyringePressChB_bar - rTmrSyringePrevOut) THEN
            rTmrSyringeRawSelect := rSyringePressChA_bar;
        ELSE
            rTmrSyringeRawSelect := rSyringePressChB_bar;
        END_IF;
    END_IF;
ELSIF bTmrSyringeValidB AND bTmrSyringeValidC THEN
    iTmrSyringeMode := 2;
    bTmrSyringeAllFault := FALSE;
    IF rTmrSyringeDiffBC <= (1.5 * rTmrSyringeTol) THEN
        rTmrSyringeRawSelect := 0.5 * (rSyringePressChB_bar + rSyringePressChC_bar);
    ELSE
        IF ABS(rSyringePressChB_bar - rTmrSyringePrevOut) <= ABS(rSyringePressChC_bar - rTmrSyringePrevOut) THEN
            rTmrSyringeRawSelect := rSyringePressChB_bar;
        ELSE
            rTmrSyringeRawSelect := rSyringePressChC_bar;
        END_IF;
    END_IF;
ELSIF bTmrSyringeValidC AND bTmrSyringeValidA THEN
    iTmrSyringeMode := 2;
    bTmrSyringeAllFault := FALSE;
    IF rTmrSyringeDiffCA <= (1.5 * rTmrSyringeTol) THEN
        rTmrSyringeRawSelect := 0.5 * (rSyringePressChC_bar + rSyringePressChA_bar);
    ELSE
        IF ABS(rSyringePressChC_bar - rTmrSyringePrevOut) <= ABS(rSyringePressChA_bar - rTmrSyringePrevOut) THEN
            rTmrSyringeRawSelect := rSyringePressChC_bar;
        ELSE
            rTmrSyringeRawSelect := rSyringePressChA_bar;
        END_IF;
    END_IF;
ELSIF bTmrSyringeValidA THEN
    iTmrSyringeMode := 1;
    bTmrSyringeAllFault := FALSE;
    rTmrSyringeRawSelect := rSyringePressChA_bar;
ELSIF bTmrSyringeValidB THEN
    iTmrSyringeMode := 1;
    bTmrSyringeAllFault := FALSE;
    rTmrSyringeRawSelect := rSyringePressChB_bar;
ELSIF bTmrSyringeValidC THEN
    iTmrSyringeMode := 1;
    bTmrSyringeAllFault := FALSE;
    rTmrSyringeRawSelect := rSyringePressChC_bar;
ELSE
    iTmrSyringeMode := 0;
    bTmrSyringeAllFault := TRUE;
    rTmrSyringeRawSelect := rTmrSyringePrevOut;
END_IF;

(* Step 1.6: Bumpless transfer bias decay & slew-limited output update *)
rTmpVal := rTmrSyringeRawSelect - rTmrSyringePrevOut;
IF (iTmrSyringeMode < 3) AND (ABS(rTmpVal) > rTmrSyringeTol) THEN
    rTmrSyringeSlewBias := rTmrSyringeSlewBias + (0.25 * rTmpVal);
END_IF;
rTmrSyringeSlewBias := rTmrSyringeSlewBias * 0.960;
rTmpVal := (rTmrSyringeRawSelect - rTmrSyringeSlewBias) - rTmrSyringePrevOut;
IF rTmpVal > 0.05 THEN
    rVotedSyringePress_bar := rTmrSyringePrevOut + 0.05;
ELSIF rTmpVal < -0.05 THEN
    rVotedSyringePress_bar := rTmrSyringePrevOut - 0.05;
ELSE
    rVotedSyringePress_bar := rTmrSyringeRawSelect - rTmrSyringeSlewBias;
END_IF;
rTmrSyringePrevOut := rVotedSyringePress_bar;

(* Step 1.7: Pack TMR channel degradation flags into iTmrDegradedMask *)
IF NOT bTmrSyringeValidA THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 0); END_IF;
IF NOT bTmrSyringeValidB THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 1); END_IF;
IF NOT bTmrSyringeValidC THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 2); END_IF;
IF bTmrSyringeAllFault THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 3); END_IF;

(* --- TMR Triad Voting Block: ChuckTempZ1 [deg C] --- *)
(* Step 1.1: Physical Out-Of-Range (OOR) plausibility validation *)
IF (rChuckTempZ1ChA_degC < rTmrChuckTempZ1MinLim) OR (rChuckTempZ1ChA_degC > rTmrChuckTempZ1MaxLim) THEN
    bTmrChuckTempZ1ValidA := FALSE;
    rTmrChuckTempZ1TimerA_ms := rTmrChuckTempZ1TripTime_ms;
END_IF;
IF (rChuckTempZ1ChB_degC < rTmrChuckTempZ1MinLim) OR (rChuckTempZ1ChB_degC > rTmrChuckTempZ1MaxLim) THEN
    bTmrChuckTempZ1ValidB := FALSE;
    rTmrChuckTempZ1TimerB_ms := rTmrChuckTempZ1TripTime_ms;
END_IF;
IF (rChuckTempZ1ChC_degC < rTmrChuckTempZ1MinLim) OR (rChuckTempZ1ChC_degC > rTmrChuckTempZ1MaxLim) THEN
    bTmrChuckTempZ1ValidC := FALSE;
    rTmrChuckTempZ1TimerC_ms := rTmrChuckTempZ1TripTime_ms;
END_IF;

(* Step 1.2: Pairwise cross-channel divergence magnitudes [deg C] *)
rTmrChuckTempZ1DiffAB := ABS(rChuckTempZ1ChA_degC - rChuckTempZ1ChB_degC);
rTmrChuckTempZ1DiffBC := ABS(rChuckTempZ1ChB_degC - rChuckTempZ1ChC_degC);
rTmrChuckTempZ1DiffCA := ABS(rChuckTempZ1ChC_degC - rChuckTempZ1ChA_degC);

(* Step 1.3: Discrepancy dwell timers for isolated channel fault identification *)
IF (rTmrChuckTempZ1DiffAB > rTmrChuckTempZ1Tol) AND (rTmrChuckTempZ1DiffCA > rTmrChuckTempZ1Tol) AND (rTmrChuckTempZ1DiffBC <= rTmrChuckTempZ1Tol) THEN
    rTmrChuckTempZ1TimerA_ms := rTmrChuckTempZ1TimerA_ms + rDtMs;
ELSE
    IF rTmrChuckTempZ1TimerA_ms > 0.0 THEN
        rTmrChuckTempZ1TimerA_ms := MAX(0.0, rTmrChuckTempZ1TimerA_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrChuckTempZ1DiffAB > rTmrChuckTempZ1Tol) AND (rTmrChuckTempZ1DiffBC > rTmrChuckTempZ1Tol) AND (rTmrChuckTempZ1DiffCA <= rTmrChuckTempZ1Tol) THEN
    rTmrChuckTempZ1TimerB_ms := rTmrChuckTempZ1TimerB_ms + rDtMs;
ELSE
    IF rTmrChuckTempZ1TimerB_ms > 0.0 THEN
        rTmrChuckTempZ1TimerB_ms := MAX(0.0, rTmrChuckTempZ1TimerB_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrChuckTempZ1DiffBC > rTmrChuckTempZ1Tol) AND (rTmrChuckTempZ1DiffCA > rTmrChuckTempZ1Tol) AND (rTmrChuckTempZ1DiffAB <= rTmrChuckTempZ1Tol) THEN
    rTmrChuckTempZ1TimerC_ms := rTmrChuckTempZ1TimerC_ms + rDtMs;
ELSE
    IF rTmrChuckTempZ1TimerC_ms > 0.0 THEN
        rTmrChuckTempZ1TimerC_ms := MAX(0.0, rTmrChuckTempZ1TimerC_ms - (0.5 * rDtMs));
    END_IF;
END_IF;

(* Step 1.4: Latch channel health degradation and allow manual reset when healthy *)
IF rTmrChuckTempZ1TimerA_ms >= rTmrChuckTempZ1TripTime_ms THEN bTmrChuckTempZ1ValidA := FALSE; END_IF;
IF rTmrChuckTempZ1TimerB_ms >= rTmrChuckTempZ1TripTime_ms THEN bTmrChuckTempZ1ValidB := FALSE; END_IF;
IF rTmrChuckTempZ1TimerC_ms >= rTmrChuckTempZ1TripTime_ms THEN bTmrChuckTempZ1ValidC := FALSE; END_IF;
IF bCmdClear AND (rChuckTempZ1ChA_degC >= rTmrChuckTempZ1MinLim) AND (rChuckTempZ1ChA_degC <= rTmrChuckTempZ1MaxLim) AND (rTmrChuckTempZ1TimerA_ms <= 0.1) THEN bTmrChuckTempZ1ValidA := TRUE; END_IF;
IF bCmdClear AND (rChuckTempZ1ChB_degC >= rTmrChuckTempZ1MinLim) AND (rChuckTempZ1ChB_degC <= rTmrChuckTempZ1MaxLim) AND (rTmrChuckTempZ1TimerB_ms <= 0.1) THEN bTmrChuckTempZ1ValidB := TRUE; END_IF;
IF bCmdClear AND (rChuckTempZ1ChC_degC >= rTmrChuckTempZ1MinLim) AND (rChuckTempZ1ChC_degC <= rTmrChuckTempZ1MaxLim) AND (rTmrChuckTempZ1TimerC_ms <= 0.1) THEN bTmrChuckTempZ1ValidC := TRUE; END_IF;

(* Step 1.5: 2oo3 Median Selection & Graceful 2oo2 -> 1oo1 Degradation *)
IF bTmrChuckTempZ1ValidA AND bTmrChuckTempZ1ValidB AND bTmrChuckTempZ1ValidC THEN
    iTmrChuckTempZ1Mode := 3;
    bTmrChuckTempZ1AllFault := FALSE;
    (* Exact 3-channel median computation *)
    IF ((rChuckTempZ1ChA_degC >= rChuckTempZ1ChB_degC) AND (rChuckTempZ1ChA_degC <= rChuckTempZ1ChC_degC)) OR ((rChuckTempZ1ChA_degC >= rChuckTempZ1ChC_degC) AND (rChuckTempZ1ChA_degC <= rChuckTempZ1ChB_degC)) THEN
        rTmrChuckTempZ1RawSelect := rChuckTempZ1ChA_degC;
    ELSIF ((rChuckTempZ1ChB_degC >= rChuckTempZ1ChA_degC) AND (rChuckTempZ1ChB_degC <= rChuckTempZ1ChC_degC)) OR ((rChuckTempZ1ChB_degC >= rChuckTempZ1ChC_degC) AND (rChuckTempZ1ChB_degC <= rChuckTempZ1ChA_degC)) THEN
        rTmrChuckTempZ1RawSelect := rChuckTempZ1ChB_degC;
    ELSE
        rTmrChuckTempZ1RawSelect := rChuckTempZ1ChC_degC;
    END_IF;
ELSIF bTmrChuckTempZ1ValidA AND bTmrChuckTempZ1ValidB THEN
    iTmrChuckTempZ1Mode := 2;
    bTmrChuckTempZ1AllFault := FALSE;
    IF rTmrChuckTempZ1DiffAB <= (1.5 * rTmrChuckTempZ1Tol) THEN
        rTmrChuckTempZ1RawSelect := 0.5 * (rChuckTempZ1ChA_degC + rChuckTempZ1ChB_degC);
    ELSE
        (* Pick channel closest to previous voted trajectory *)
        IF ABS(rChuckTempZ1ChA_degC - rTmrChuckTempZ1PrevOut) <= ABS(rChuckTempZ1ChB_degC - rTmrChuckTempZ1PrevOut) THEN
            rTmrChuckTempZ1RawSelect := rChuckTempZ1ChA_degC;
        ELSE
            rTmrChuckTempZ1RawSelect := rChuckTempZ1ChB_degC;
        END_IF;
    END_IF;
ELSIF bTmrChuckTempZ1ValidB AND bTmrChuckTempZ1ValidC THEN
    iTmrChuckTempZ1Mode := 2;
    bTmrChuckTempZ1AllFault := FALSE;
    IF rTmrChuckTempZ1DiffBC <= (1.5 * rTmrChuckTempZ1Tol) THEN
        rTmrChuckTempZ1RawSelect := 0.5 * (rChuckTempZ1ChB_degC + rChuckTempZ1ChC_degC);
    ELSE
        IF ABS(rChuckTempZ1ChB_degC - rTmrChuckTempZ1PrevOut) <= ABS(rChuckTempZ1ChC_degC - rTmrChuckTempZ1PrevOut) THEN
            rTmrChuckTempZ1RawSelect := rChuckTempZ1ChB_degC;
        ELSE
            rTmrChuckTempZ1RawSelect := rChuckTempZ1ChC_degC;
        END_IF;
    END_IF;
ELSIF bTmrChuckTempZ1ValidC AND bTmrChuckTempZ1ValidA THEN
    iTmrChuckTempZ1Mode := 2;
    bTmrChuckTempZ1AllFault := FALSE;
    IF rTmrChuckTempZ1DiffCA <= (1.5 * rTmrChuckTempZ1Tol) THEN
        rTmrChuckTempZ1RawSelect := 0.5 * (rChuckTempZ1ChC_degC + rChuckTempZ1ChA_degC);
    ELSE
        IF ABS(rChuckTempZ1ChC_degC - rTmrChuckTempZ1PrevOut) <= ABS(rChuckTempZ1ChA_degC - rTmrChuckTempZ1PrevOut) THEN
            rTmrChuckTempZ1RawSelect := rChuckTempZ1ChC_degC;
        ELSE
            rTmrChuckTempZ1RawSelect := rChuckTempZ1ChA_degC;
        END_IF;
    END_IF;
ELSIF bTmrChuckTempZ1ValidA THEN
    iTmrChuckTempZ1Mode := 1;
    bTmrChuckTempZ1AllFault := FALSE;
    rTmrChuckTempZ1RawSelect := rChuckTempZ1ChA_degC;
ELSIF bTmrChuckTempZ1ValidB THEN
    iTmrChuckTempZ1Mode := 1;
    bTmrChuckTempZ1AllFault := FALSE;
    rTmrChuckTempZ1RawSelect := rChuckTempZ1ChB_degC;
ELSIF bTmrChuckTempZ1ValidC THEN
    iTmrChuckTempZ1Mode := 1;
    bTmrChuckTempZ1AllFault := FALSE;
    rTmrChuckTempZ1RawSelect := rChuckTempZ1ChC_degC;
ELSE
    iTmrChuckTempZ1Mode := 0;
    bTmrChuckTempZ1AllFault := TRUE;
    rTmrChuckTempZ1RawSelect := rTmrChuckTempZ1PrevOut;
END_IF;

(* Step 1.6: Bumpless transfer bias decay & slew-limited output update *)
rTmpVal := rTmrChuckTempZ1RawSelect - rTmrChuckTempZ1PrevOut;
IF (iTmrChuckTempZ1Mode < 3) AND (ABS(rTmpVal) > rTmrChuckTempZ1Tol) THEN
    rTmrChuckTempZ1SlewBias := rTmrChuckTempZ1SlewBias + (0.25 * rTmpVal);
END_IF;
rTmrChuckTempZ1SlewBias := rTmrChuckTempZ1SlewBias * 0.960;
rTmpVal := (rTmrChuckTempZ1RawSelect - rTmrChuckTempZ1SlewBias) - rTmrChuckTempZ1PrevOut;
IF rTmpVal > 0.25 THEN
    rVotedChuckTempZ1_degC := rTmrChuckTempZ1PrevOut + 0.25;
ELSIF rTmpVal < -0.25 THEN
    rVotedChuckTempZ1_degC := rTmrChuckTempZ1PrevOut - 0.25;
ELSE
    rVotedChuckTempZ1_degC := rTmrChuckTempZ1RawSelect - rTmrChuckTempZ1SlewBias;
END_IF;
rTmrChuckTempZ1PrevOut := rVotedChuckTempZ1_degC;

(* Step 1.7: Pack TMR channel degradation flags into iTmrDegradedMask *)
IF NOT bTmrChuckTempZ1ValidA THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 4); END_IF;
IF NOT bTmrChuckTempZ1ValidB THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 5); END_IF;
IF NOT bTmrChuckTempZ1ValidC THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 6); END_IF;
IF bTmrChuckTempZ1AllFault THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 7); END_IF;

(* --- TMR Triad Voting Block: ChuckTempZ2 [deg C] --- *)
(* Step 1.1: Physical Out-Of-Range (OOR) plausibility validation *)
IF (rChuckTempZ2ChA_degC < rTmrChuckTempZ2MinLim) OR (rChuckTempZ2ChA_degC > rTmrChuckTempZ2MaxLim) THEN
    bTmrChuckTempZ2ValidA := FALSE;
    rTmrChuckTempZ2TimerA_ms := rTmrChuckTempZ2TripTime_ms;
END_IF;
IF (rChuckTempZ2ChB_degC < rTmrChuckTempZ2MinLim) OR (rChuckTempZ2ChB_degC > rTmrChuckTempZ2MaxLim) THEN
    bTmrChuckTempZ2ValidB := FALSE;
    rTmrChuckTempZ2TimerB_ms := rTmrChuckTempZ2TripTime_ms;
END_IF;
IF (rChuckTempZ2ChC_degC < rTmrChuckTempZ2MinLim) OR (rChuckTempZ2ChC_degC > rTmrChuckTempZ2MaxLim) THEN
    bTmrChuckTempZ2ValidC := FALSE;
    rTmrChuckTempZ2TimerC_ms := rTmrChuckTempZ2TripTime_ms;
END_IF;

(* Step 1.2: Pairwise cross-channel divergence magnitudes [deg C] *)
rTmrChuckTempZ2DiffAB := ABS(rChuckTempZ2ChA_degC - rChuckTempZ2ChB_degC);
rTmrChuckTempZ2DiffBC := ABS(rChuckTempZ2ChB_degC - rChuckTempZ2ChC_degC);
rTmrChuckTempZ2DiffCA := ABS(rChuckTempZ2ChC_degC - rChuckTempZ2ChA_degC);

(* Step 1.3: Discrepancy dwell timers for isolated channel fault identification *)
IF (rTmrChuckTempZ2DiffAB > rTmrChuckTempZ2Tol) AND (rTmrChuckTempZ2DiffCA > rTmrChuckTempZ2Tol) AND (rTmrChuckTempZ2DiffBC <= rTmrChuckTempZ2Tol) THEN
    rTmrChuckTempZ2TimerA_ms := rTmrChuckTempZ2TimerA_ms + rDtMs;
ELSE
    IF rTmrChuckTempZ2TimerA_ms > 0.0 THEN
        rTmrChuckTempZ2TimerA_ms := MAX(0.0, rTmrChuckTempZ2TimerA_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrChuckTempZ2DiffAB > rTmrChuckTempZ2Tol) AND (rTmrChuckTempZ2DiffBC > rTmrChuckTempZ2Tol) AND (rTmrChuckTempZ2DiffCA <= rTmrChuckTempZ2Tol) THEN
    rTmrChuckTempZ2TimerB_ms := rTmrChuckTempZ2TimerB_ms + rDtMs;
ELSE
    IF rTmrChuckTempZ2TimerB_ms > 0.0 THEN
        rTmrChuckTempZ2TimerB_ms := MAX(0.0, rTmrChuckTempZ2TimerB_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrChuckTempZ2DiffBC > rTmrChuckTempZ2Tol) AND (rTmrChuckTempZ2DiffCA > rTmrChuckTempZ2Tol) AND (rTmrChuckTempZ2DiffAB <= rTmrChuckTempZ2Tol) THEN
    rTmrChuckTempZ2TimerC_ms := rTmrChuckTempZ2TimerC_ms + rDtMs;
ELSE
    IF rTmrChuckTempZ2TimerC_ms > 0.0 THEN
        rTmrChuckTempZ2TimerC_ms := MAX(0.0, rTmrChuckTempZ2TimerC_ms - (0.5 * rDtMs));
    END_IF;
END_IF;

(* Step 1.4: Latch channel health degradation and allow manual reset when healthy *)
IF rTmrChuckTempZ2TimerA_ms >= rTmrChuckTempZ2TripTime_ms THEN bTmrChuckTempZ2ValidA := FALSE; END_IF;
IF rTmrChuckTempZ2TimerB_ms >= rTmrChuckTempZ2TripTime_ms THEN bTmrChuckTempZ2ValidB := FALSE; END_IF;
IF rTmrChuckTempZ2TimerC_ms >= rTmrChuckTempZ2TripTime_ms THEN bTmrChuckTempZ2ValidC := FALSE; END_IF;
IF bCmdClear AND (rChuckTempZ2ChA_degC >= rTmrChuckTempZ2MinLim) AND (rChuckTempZ2ChA_degC <= rTmrChuckTempZ2MaxLim) AND (rTmrChuckTempZ2TimerA_ms <= 0.1) THEN bTmrChuckTempZ2ValidA := TRUE; END_IF;
IF bCmdClear AND (rChuckTempZ2ChB_degC >= rTmrChuckTempZ2MinLim) AND (rChuckTempZ2ChB_degC <= rTmrChuckTempZ2MaxLim) AND (rTmrChuckTempZ2TimerB_ms <= 0.1) THEN bTmrChuckTempZ2ValidB := TRUE; END_IF;
IF bCmdClear AND (rChuckTempZ2ChC_degC >= rTmrChuckTempZ2MinLim) AND (rChuckTempZ2ChC_degC <= rTmrChuckTempZ2MaxLim) AND (rTmrChuckTempZ2TimerC_ms <= 0.1) THEN bTmrChuckTempZ2ValidC := TRUE; END_IF;

(* Step 1.5: 2oo3 Median Selection & Graceful 2oo2 -> 1oo1 Degradation *)
IF bTmrChuckTempZ2ValidA AND bTmrChuckTempZ2ValidB AND bTmrChuckTempZ2ValidC THEN
    iTmrChuckTempZ2Mode := 3;
    bTmrChuckTempZ2AllFault := FALSE;
    (* Exact 3-channel median computation *)
    IF ((rChuckTempZ2ChA_degC >= rChuckTempZ2ChB_degC) AND (rChuckTempZ2ChA_degC <= rChuckTempZ2ChC_degC)) OR ((rChuckTempZ2ChA_degC >= rChuckTempZ2ChC_degC) AND (rChuckTempZ2ChA_degC <= rChuckTempZ2ChB_degC)) THEN
        rTmrChuckTempZ2RawSelect := rChuckTempZ2ChA_degC;
    ELSIF ((rChuckTempZ2ChB_degC >= rChuckTempZ2ChA_degC) AND (rChuckTempZ2ChB_degC <= rChuckTempZ2ChC_degC)) OR ((rChuckTempZ2ChB_degC >= rChuckTempZ2ChC_degC) AND (rChuckTempZ2ChB_degC <= rChuckTempZ2ChA_degC)) THEN
        rTmrChuckTempZ2RawSelect := rChuckTempZ2ChB_degC;
    ELSE
        rTmrChuckTempZ2RawSelect := rChuckTempZ2ChC_degC;
    END_IF;
ELSIF bTmrChuckTempZ2ValidA AND bTmrChuckTempZ2ValidB THEN
    iTmrChuckTempZ2Mode := 2;
    bTmrChuckTempZ2AllFault := FALSE;
    IF rTmrChuckTempZ2DiffAB <= (1.5 * rTmrChuckTempZ2Tol) THEN
        rTmrChuckTempZ2RawSelect := 0.5 * (rChuckTempZ2ChA_degC + rChuckTempZ2ChB_degC);
    ELSE
        (* Pick channel closest to previous voted trajectory *)
        IF ABS(rChuckTempZ2ChA_degC - rTmrChuckTempZ2PrevOut) <= ABS(rChuckTempZ2ChB_degC - rTmrChuckTempZ2PrevOut) THEN
            rTmrChuckTempZ2RawSelect := rChuckTempZ2ChA_degC;
        ELSE
            rTmrChuckTempZ2RawSelect := rChuckTempZ2ChB_degC;
        END_IF;
    END_IF;
ELSIF bTmrChuckTempZ2ValidB AND bTmrChuckTempZ2ValidC THEN
    iTmrChuckTempZ2Mode := 2;
    bTmrChuckTempZ2AllFault := FALSE;
    IF rTmrChuckTempZ2DiffBC <= (1.5 * rTmrChuckTempZ2Tol) THEN
        rTmrChuckTempZ2RawSelect := 0.5 * (rChuckTempZ2ChB_degC + rChuckTempZ2ChC_degC);
    ELSE
        IF ABS(rChuckTempZ2ChB_degC - rTmrChuckTempZ2PrevOut) <= ABS(rChuckTempZ2ChC_degC - rTmrChuckTempZ2PrevOut) THEN
            rTmrChuckTempZ2RawSelect := rChuckTempZ2ChB_degC;
        ELSE
            rTmrChuckTempZ2RawSelect := rChuckTempZ2ChC_degC;
        END_IF;
    END_IF;
ELSIF bTmrChuckTempZ2ValidC AND bTmrChuckTempZ2ValidA THEN
    iTmrChuckTempZ2Mode := 2;
    bTmrChuckTempZ2AllFault := FALSE;
    IF rTmrChuckTempZ2DiffCA <= (1.5 * rTmrChuckTempZ2Tol) THEN
        rTmrChuckTempZ2RawSelect := 0.5 * (rChuckTempZ2ChC_degC + rChuckTempZ2ChA_degC);
    ELSE
        IF ABS(rChuckTempZ2ChC_degC - rTmrChuckTempZ2PrevOut) <= ABS(rChuckTempZ2ChA_degC - rTmrChuckTempZ2PrevOut) THEN
            rTmrChuckTempZ2RawSelect := rChuckTempZ2ChC_degC;
        ELSE
            rTmrChuckTempZ2RawSelect := rChuckTempZ2ChA_degC;
        END_IF;
    END_IF;
ELSIF bTmrChuckTempZ2ValidA THEN
    iTmrChuckTempZ2Mode := 1;
    bTmrChuckTempZ2AllFault := FALSE;
    rTmrChuckTempZ2RawSelect := rChuckTempZ2ChA_degC;
ELSIF bTmrChuckTempZ2ValidB THEN
    iTmrChuckTempZ2Mode := 1;
    bTmrChuckTempZ2AllFault := FALSE;
    rTmrChuckTempZ2RawSelect := rChuckTempZ2ChB_degC;
ELSIF bTmrChuckTempZ2ValidC THEN
    iTmrChuckTempZ2Mode := 1;
    bTmrChuckTempZ2AllFault := FALSE;
    rTmrChuckTempZ2RawSelect := rChuckTempZ2ChC_degC;
ELSE
    iTmrChuckTempZ2Mode := 0;
    bTmrChuckTempZ2AllFault := TRUE;
    rTmrChuckTempZ2RawSelect := rTmrChuckTempZ2PrevOut;
END_IF;

(* Step 1.6: Bumpless transfer bias decay & slew-limited output update *)
rTmpVal := rTmrChuckTempZ2RawSelect - rTmrChuckTempZ2PrevOut;
IF (iTmrChuckTempZ2Mode < 3) AND (ABS(rTmpVal) > rTmrChuckTempZ2Tol) THEN
    rTmrChuckTempZ2SlewBias := rTmrChuckTempZ2SlewBias + (0.25 * rTmpVal);
END_IF;
rTmrChuckTempZ2SlewBias := rTmrChuckTempZ2SlewBias * 0.960;
rTmpVal := (rTmrChuckTempZ2RawSelect - rTmrChuckTempZ2SlewBias) - rTmrChuckTempZ2PrevOut;
IF rTmpVal > 0.25 THEN
    rVotedChuckTempZ2_degC := rTmrChuckTempZ2PrevOut + 0.25;
ELSIF rTmpVal < -0.25 THEN
    rVotedChuckTempZ2_degC := rTmrChuckTempZ2PrevOut - 0.25;
ELSE
    rVotedChuckTempZ2_degC := rTmrChuckTempZ2RawSelect - rTmrChuckTempZ2SlewBias;
END_IF;
rTmrChuckTempZ2PrevOut := rVotedChuckTempZ2_degC;

(* Step 1.7: Pack TMR channel degradation flags into iTmrDegradedMask *)
IF NOT bTmrChuckTempZ2ValidA THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 8); END_IF;
IF NOT bTmrChuckTempZ2ValidB THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 9); END_IF;
IF NOT bTmrChuckTempZ2ValidC THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 10); END_IF;
IF bTmrChuckTempZ2AllFault THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 11); END_IF;

(* --- TMR Triad Voting Block: VacPress [kPa] --- *)
(* Step 1.1: Physical Out-Of-Range (OOR) plausibility validation *)
IF (rChuckVacPressChA_kPa < rTmrVacPressMinLim) OR (rChuckVacPressChA_kPa > rTmrVacPressMaxLim) THEN
    bTmrVacPressValidA := FALSE;
    rTmrVacPressTimerA_ms := rTmrVacPressTripTime_ms;
END_IF;
IF (rChuckVacPressChB_kPa < rTmrVacPressMinLim) OR (rChuckVacPressChB_kPa > rTmrVacPressMaxLim) THEN
    bTmrVacPressValidB := FALSE;
    rTmrVacPressTimerB_ms := rTmrVacPressTripTime_ms;
END_IF;
IF (rChuckVacPressChC_kPa < rTmrVacPressMinLim) OR (rChuckVacPressChC_kPa > rTmrVacPressMaxLim) THEN
    bTmrVacPressValidC := FALSE;
    rTmrVacPressTimerC_ms := rTmrVacPressTripTime_ms;
END_IF;

(* Step 1.2: Pairwise cross-channel divergence magnitudes [kPa] *)
rTmrVacPressDiffAB := ABS(rChuckVacPressChA_kPa - rChuckVacPressChB_kPa);
rTmrVacPressDiffBC := ABS(rChuckVacPressChB_kPa - rChuckVacPressChC_kPa);
rTmrVacPressDiffCA := ABS(rChuckVacPressChC_kPa - rChuckVacPressChA_kPa);

(* Step 1.3: Discrepancy dwell timers for isolated channel fault identification *)
IF (rTmrVacPressDiffAB > rTmrVacPressTol) AND (rTmrVacPressDiffCA > rTmrVacPressTol) AND (rTmrVacPressDiffBC <= rTmrVacPressTol) THEN
    rTmrVacPressTimerA_ms := rTmrVacPressTimerA_ms + rDtMs;
ELSE
    IF rTmrVacPressTimerA_ms > 0.0 THEN
        rTmrVacPressTimerA_ms := MAX(0.0, rTmrVacPressTimerA_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrVacPressDiffAB > rTmrVacPressTol) AND (rTmrVacPressDiffBC > rTmrVacPressTol) AND (rTmrVacPressDiffCA <= rTmrVacPressTol) THEN
    rTmrVacPressTimerB_ms := rTmrVacPressTimerB_ms + rDtMs;
ELSE
    IF rTmrVacPressTimerB_ms > 0.0 THEN
        rTmrVacPressTimerB_ms := MAX(0.0, rTmrVacPressTimerB_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrVacPressDiffBC > rTmrVacPressTol) AND (rTmrVacPressDiffCA > rTmrVacPressTol) AND (rTmrVacPressDiffAB <= rTmrVacPressTol) THEN
    rTmrVacPressTimerC_ms := rTmrVacPressTimerC_ms + rDtMs;
ELSE
    IF rTmrVacPressTimerC_ms > 0.0 THEN
        rTmrVacPressTimerC_ms := MAX(0.0, rTmrVacPressTimerC_ms - (0.5 * rDtMs));
    END_IF;
END_IF;

(* Step 1.4: Latch channel health degradation and allow manual reset when healthy *)
IF rTmrVacPressTimerA_ms >= rTmrVacPressTripTime_ms THEN bTmrVacPressValidA := FALSE; END_IF;
IF rTmrVacPressTimerB_ms >= rTmrVacPressTripTime_ms THEN bTmrVacPressValidB := FALSE; END_IF;
IF rTmrVacPressTimerC_ms >= rTmrVacPressTripTime_ms THEN bTmrVacPressValidC := FALSE; END_IF;
IF bCmdClear AND (rChuckVacPressChA_kPa >= rTmrVacPressMinLim) AND (rChuckVacPressChA_kPa <= rTmrVacPressMaxLim) AND (rTmrVacPressTimerA_ms <= 0.1) THEN bTmrVacPressValidA := TRUE; END_IF;
IF bCmdClear AND (rChuckVacPressChB_kPa >= rTmrVacPressMinLim) AND (rChuckVacPressChB_kPa <= rTmrVacPressMaxLim) AND (rTmrVacPressTimerB_ms <= 0.1) THEN bTmrVacPressValidB := TRUE; END_IF;
IF bCmdClear AND (rChuckVacPressChC_kPa >= rTmrVacPressMinLim) AND (rChuckVacPressChC_kPa <= rTmrVacPressMaxLim) AND (rTmrVacPressTimerC_ms <= 0.1) THEN bTmrVacPressValidC := TRUE; END_IF;

(* Step 1.5: 2oo3 Median Selection & Graceful 2oo2 -> 1oo1 Degradation *)
IF bTmrVacPressValidA AND bTmrVacPressValidB AND bTmrVacPressValidC THEN
    iTmrVacPressMode := 3;
    bTmrVacPressAllFault := FALSE;
    (* Exact 3-channel median computation *)
    IF ((rChuckVacPressChA_kPa >= rChuckVacPressChB_kPa) AND (rChuckVacPressChA_kPa <= rChuckVacPressChC_kPa)) OR ((rChuckVacPressChA_kPa >= rChuckVacPressChC_kPa) AND (rChuckVacPressChA_kPa <= rChuckVacPressChB_kPa)) THEN
        rTmrVacPressRawSelect := rChuckVacPressChA_kPa;
    ELSIF ((rChuckVacPressChB_kPa >= rChuckVacPressChA_kPa) AND (rChuckVacPressChB_kPa <= rChuckVacPressChC_kPa)) OR ((rChuckVacPressChB_kPa >= rChuckVacPressChC_kPa) AND (rChuckVacPressChB_kPa <= rChuckVacPressChA_kPa)) THEN
        rTmrVacPressRawSelect := rChuckVacPressChB_kPa;
    ELSE
        rTmrVacPressRawSelect := rChuckVacPressChC_kPa;
    END_IF;
ELSIF bTmrVacPressValidA AND bTmrVacPressValidB THEN
    iTmrVacPressMode := 2;
    bTmrVacPressAllFault := FALSE;
    IF rTmrVacPressDiffAB <= (1.5 * rTmrVacPressTol) THEN
        rTmrVacPressRawSelect := 0.5 * (rChuckVacPressChA_kPa + rChuckVacPressChB_kPa);
    ELSE
        (* Pick channel closest to previous voted trajectory *)
        IF ABS(rChuckVacPressChA_kPa - rTmrVacPressPrevOut) <= ABS(rChuckVacPressChB_kPa - rTmrVacPressPrevOut) THEN
            rTmrVacPressRawSelect := rChuckVacPressChA_kPa;
        ELSE
            rTmrVacPressRawSelect := rChuckVacPressChB_kPa;
        END_IF;
    END_IF;
ELSIF bTmrVacPressValidB AND bTmrVacPressValidC THEN
    iTmrVacPressMode := 2;
    bTmrVacPressAllFault := FALSE;
    IF rTmrVacPressDiffBC <= (1.5 * rTmrVacPressTol) THEN
        rTmrVacPressRawSelect := 0.5 * (rChuckVacPressChB_kPa + rChuckVacPressChC_kPa);
    ELSE
        IF ABS(rChuckVacPressChB_kPa - rTmrVacPressPrevOut) <= ABS(rChuckVacPressChC_kPa - rTmrVacPressPrevOut) THEN
            rTmrVacPressRawSelect := rChuckVacPressChB_kPa;
        ELSE
            rTmrVacPressRawSelect := rChuckVacPressChC_kPa;
        END_IF;
    END_IF;
ELSIF bTmrVacPressValidC AND bTmrVacPressValidA THEN
    iTmrVacPressMode := 2;
    bTmrVacPressAllFault := FALSE;
    IF rTmrVacPressDiffCA <= (1.5 * rTmrVacPressTol) THEN
        rTmrVacPressRawSelect := 0.5 * (rChuckVacPressChC_kPa + rChuckVacPressChA_kPa);
    ELSE
        IF ABS(rChuckVacPressChC_kPa - rTmrVacPressPrevOut) <= ABS(rChuckVacPressChA_kPa - rTmrVacPressPrevOut) THEN
            rTmrVacPressRawSelect := rChuckVacPressChC_kPa;
        ELSE
            rTmrVacPressRawSelect := rChuckVacPressChA_kPa;
        END_IF;
    END_IF;
ELSIF bTmrVacPressValidA THEN
    iTmrVacPressMode := 1;
    bTmrVacPressAllFault := FALSE;
    rTmrVacPressRawSelect := rChuckVacPressChA_kPa;
ELSIF bTmrVacPressValidB THEN
    iTmrVacPressMode := 1;
    bTmrVacPressAllFault := FALSE;
    rTmrVacPressRawSelect := rChuckVacPressChB_kPa;
ELSIF bTmrVacPressValidC THEN
    iTmrVacPressMode := 1;
    bTmrVacPressAllFault := FALSE;
    rTmrVacPressRawSelect := rChuckVacPressChC_kPa;
ELSE
    iTmrVacPressMode := 0;
    bTmrVacPressAllFault := TRUE;
    rTmrVacPressRawSelect := rTmrVacPressPrevOut;
END_IF;

(* Step 1.6: Bumpless transfer bias decay & slew-limited output update *)
rTmpVal := rTmrVacPressRawSelect - rTmrVacPressPrevOut;
IF (iTmrVacPressMode < 3) AND (ABS(rTmpVal) > rTmrVacPressTol) THEN
    rTmrVacPressSlewBias := rTmrVacPressSlewBias + (0.25 * rTmpVal);
END_IF;
rTmrVacPressSlewBias := rTmrVacPressSlewBias * 0.960;
rTmpVal := (rTmrVacPressRawSelect - rTmrVacPressSlewBias) - rTmrVacPressPrevOut;
IF rTmpVal > 1.50 THEN
    rVotedChuckVacPress_kPa := rTmrVacPressPrevOut + 1.50;
ELSIF rTmpVal < -1.50 THEN
    rVotedChuckVacPress_kPa := rTmrVacPressPrevOut - 1.50;
ELSE
    rVotedChuckVacPress_kPa := rTmrVacPressRawSelect - rTmrVacPressSlewBias;
END_IF;
rTmrVacPressPrevOut := rVotedChuckVacPress_kPa;

(* Step 1.7: Pack TMR channel degradation flags into iTmrDegradedMask *)
IF NOT bTmrVacPressValidA THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 12); END_IF;
IF NOT bTmrVacPressValidB THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 13); END_IF;
IF NOT bTmrVacPressValidC THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 14); END_IF;
IF bTmrVacPressAllFault THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 15); END_IF;

(* --- TMR Triad Voting Block: LaserFlyHeight [um] --- *)
(* Step 1.1: Physical Out-Of-Range (OOR) plausibility validation *)
IF (rLaserFlyHeightChA_um < rTmrLaserFlyHeightMinLim) OR (rLaserFlyHeightChA_um > rTmrLaserFlyHeightMaxLim) THEN
    bTmrLaserFlyHeightValidA := FALSE;
    rTmrLaserFlyHeightTimerA_ms := rTmrLaserFlyHeightTripTime_ms;
END_IF;
IF (rLaserFlyHeightChB_um < rTmrLaserFlyHeightMinLim) OR (rLaserFlyHeightChB_um > rTmrLaserFlyHeightMaxLim) THEN
    bTmrLaserFlyHeightValidB := FALSE;
    rTmrLaserFlyHeightTimerB_ms := rTmrLaserFlyHeightTripTime_ms;
END_IF;
IF (rLaserFlyHeightChC_um < rTmrLaserFlyHeightMinLim) OR (rLaserFlyHeightChC_um > rTmrLaserFlyHeightMaxLim) THEN
    bTmrLaserFlyHeightValidC := FALSE;
    rTmrLaserFlyHeightTimerC_ms := rTmrLaserFlyHeightTripTime_ms;
END_IF;

(* Step 1.2: Pairwise cross-channel divergence magnitudes [um] *)
rTmrLaserFlyHeightDiffAB := ABS(rLaserFlyHeightChA_um - rLaserFlyHeightChB_um);
rTmrLaserFlyHeightDiffBC := ABS(rLaserFlyHeightChB_um - rLaserFlyHeightChC_um);
rTmrLaserFlyHeightDiffCA := ABS(rLaserFlyHeightChC_um - rLaserFlyHeightChA_um);

(* Step 1.3: Discrepancy dwell timers for isolated channel fault identification *)
IF (rTmrLaserFlyHeightDiffAB > rTmrLaserFlyHeightTol) AND (rTmrLaserFlyHeightDiffCA > rTmrLaserFlyHeightTol) AND (rTmrLaserFlyHeightDiffBC <= rTmrLaserFlyHeightTol) THEN
    rTmrLaserFlyHeightTimerA_ms := rTmrLaserFlyHeightTimerA_ms + rDtMs;
ELSE
    IF rTmrLaserFlyHeightTimerA_ms > 0.0 THEN
        rTmrLaserFlyHeightTimerA_ms := MAX(0.0, rTmrLaserFlyHeightTimerA_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrLaserFlyHeightDiffAB > rTmrLaserFlyHeightTol) AND (rTmrLaserFlyHeightDiffBC > rTmrLaserFlyHeightTol) AND (rTmrLaserFlyHeightDiffCA <= rTmrLaserFlyHeightTol) THEN
    rTmrLaserFlyHeightTimerB_ms := rTmrLaserFlyHeightTimerB_ms + rDtMs;
ELSE
    IF rTmrLaserFlyHeightTimerB_ms > 0.0 THEN
        rTmrLaserFlyHeightTimerB_ms := MAX(0.0, rTmrLaserFlyHeightTimerB_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrLaserFlyHeightDiffBC > rTmrLaserFlyHeightTol) AND (rTmrLaserFlyHeightDiffCA > rTmrLaserFlyHeightTol) AND (rTmrLaserFlyHeightDiffAB <= rTmrLaserFlyHeightTol) THEN
    rTmrLaserFlyHeightTimerC_ms := rTmrLaserFlyHeightTimerC_ms + rDtMs;
ELSE
    IF rTmrLaserFlyHeightTimerC_ms > 0.0 THEN
        rTmrLaserFlyHeightTimerC_ms := MAX(0.0, rTmrLaserFlyHeightTimerC_ms - (0.5 * rDtMs));
    END_IF;
END_IF;

(* Step 1.4: Latch channel health degradation and allow manual reset when healthy *)
IF rTmrLaserFlyHeightTimerA_ms >= rTmrLaserFlyHeightTripTime_ms THEN bTmrLaserFlyHeightValidA := FALSE; END_IF;
IF rTmrLaserFlyHeightTimerB_ms >= rTmrLaserFlyHeightTripTime_ms THEN bTmrLaserFlyHeightValidB := FALSE; END_IF;
IF rTmrLaserFlyHeightTimerC_ms >= rTmrLaserFlyHeightTripTime_ms THEN bTmrLaserFlyHeightValidC := FALSE; END_IF;
IF bCmdClear AND (rLaserFlyHeightChA_um >= rTmrLaserFlyHeightMinLim) AND (rLaserFlyHeightChA_um <= rTmrLaserFlyHeightMaxLim) AND (rTmrLaserFlyHeightTimerA_ms <= 0.1) THEN bTmrLaserFlyHeightValidA := TRUE; END_IF;
IF bCmdClear AND (rLaserFlyHeightChB_um >= rTmrLaserFlyHeightMinLim) AND (rLaserFlyHeightChB_um <= rTmrLaserFlyHeightMaxLim) AND (rTmrLaserFlyHeightTimerB_ms <= 0.1) THEN bTmrLaserFlyHeightValidB := TRUE; END_IF;
IF bCmdClear AND (rLaserFlyHeightChC_um >= rTmrLaserFlyHeightMinLim) AND (rLaserFlyHeightChC_um <= rTmrLaserFlyHeightMaxLim) AND (rTmrLaserFlyHeightTimerC_ms <= 0.1) THEN bTmrLaserFlyHeightValidC := TRUE; END_IF;

(* Step 1.5: 2oo3 Median Selection & Graceful 2oo2 -> 1oo1 Degradation *)
IF bTmrLaserFlyHeightValidA AND bTmrLaserFlyHeightValidB AND bTmrLaserFlyHeightValidC THEN
    iTmrLaserFlyHeightMode := 3;
    bTmrLaserFlyHeightAllFault := FALSE;
    (* Exact 3-channel median computation *)
    IF ((rLaserFlyHeightChA_um >= rLaserFlyHeightChB_um) AND (rLaserFlyHeightChA_um <= rLaserFlyHeightChC_um)) OR ((rLaserFlyHeightChA_um >= rLaserFlyHeightChC_um) AND (rLaserFlyHeightChA_um <= rLaserFlyHeightChB_um)) THEN
        rTmrLaserFlyHeightRawSelect := rLaserFlyHeightChA_um;
    ELSIF ((rLaserFlyHeightChB_um >= rLaserFlyHeightChA_um) AND (rLaserFlyHeightChB_um <= rLaserFlyHeightChC_um)) OR ((rLaserFlyHeightChB_um >= rLaserFlyHeightChC_um) AND (rLaserFlyHeightChB_um <= rLaserFlyHeightChA_um)) THEN
        rTmrLaserFlyHeightRawSelect := rLaserFlyHeightChB_um;
    ELSE
        rTmrLaserFlyHeightRawSelect := rLaserFlyHeightChC_um;
    END_IF;
ELSIF bTmrLaserFlyHeightValidA AND bTmrLaserFlyHeightValidB THEN
    iTmrLaserFlyHeightMode := 2;
    bTmrLaserFlyHeightAllFault := FALSE;
    IF rTmrLaserFlyHeightDiffAB <= (1.5 * rTmrLaserFlyHeightTol) THEN
        rTmrLaserFlyHeightRawSelect := 0.5 * (rLaserFlyHeightChA_um + rLaserFlyHeightChB_um);
    ELSE
        (* Pick channel closest to previous voted trajectory *)
        IF ABS(rLaserFlyHeightChA_um - rTmrLaserFlyHeightPrevOut) <= ABS(rLaserFlyHeightChB_um - rTmrLaserFlyHeightPrevOut) THEN
            rTmrLaserFlyHeightRawSelect := rLaserFlyHeightChA_um;
        ELSE
            rTmrLaserFlyHeightRawSelect := rLaserFlyHeightChB_um;
        END_IF;
    END_IF;
ELSIF bTmrLaserFlyHeightValidB AND bTmrLaserFlyHeightValidC THEN
    iTmrLaserFlyHeightMode := 2;
    bTmrLaserFlyHeightAllFault := FALSE;
    IF rTmrLaserFlyHeightDiffBC <= (1.5 * rTmrLaserFlyHeightTol) THEN
        rTmrLaserFlyHeightRawSelect := 0.5 * (rLaserFlyHeightChB_um + rLaserFlyHeightChC_um);
    ELSE
        IF ABS(rLaserFlyHeightChB_um - rTmrLaserFlyHeightPrevOut) <= ABS(rLaserFlyHeightChC_um - rTmrLaserFlyHeightPrevOut) THEN
            rTmrLaserFlyHeightRawSelect := rLaserFlyHeightChB_um;
        ELSE
            rTmrLaserFlyHeightRawSelect := rLaserFlyHeightChC_um;
        END_IF;
    END_IF;
ELSIF bTmrLaserFlyHeightValidC AND bTmrLaserFlyHeightValidA THEN
    iTmrLaserFlyHeightMode := 2;
    bTmrLaserFlyHeightAllFault := FALSE;
    IF rTmrLaserFlyHeightDiffCA <= (1.5 * rTmrLaserFlyHeightTol) THEN
        rTmrLaserFlyHeightRawSelect := 0.5 * (rLaserFlyHeightChC_um + rLaserFlyHeightChA_um);
    ELSE
        IF ABS(rLaserFlyHeightChC_um - rTmrLaserFlyHeightPrevOut) <= ABS(rLaserFlyHeightChA_um - rTmrLaserFlyHeightPrevOut) THEN
            rTmrLaserFlyHeightRawSelect := rLaserFlyHeightChC_um;
        ELSE
            rTmrLaserFlyHeightRawSelect := rLaserFlyHeightChA_um;
        END_IF;
    END_IF;
ELSIF bTmrLaserFlyHeightValidA THEN
    iTmrLaserFlyHeightMode := 1;
    bTmrLaserFlyHeightAllFault := FALSE;
    rTmrLaserFlyHeightRawSelect := rLaserFlyHeightChA_um;
ELSIF bTmrLaserFlyHeightValidB THEN
    iTmrLaserFlyHeightMode := 1;
    bTmrLaserFlyHeightAllFault := FALSE;
    rTmrLaserFlyHeightRawSelect := rLaserFlyHeightChB_um;
ELSIF bTmrLaserFlyHeightValidC THEN
    iTmrLaserFlyHeightMode := 1;
    bTmrLaserFlyHeightAllFault := FALSE;
    rTmrLaserFlyHeightRawSelect := rLaserFlyHeightChC_um;
ELSE
    iTmrLaserFlyHeightMode := 0;
    bTmrLaserFlyHeightAllFault := TRUE;
    rTmrLaserFlyHeightRawSelect := rTmrLaserFlyHeightPrevOut;
END_IF;

(* Step 1.6: Bumpless transfer bias decay & slew-limited output update *)
rTmpVal := rTmrLaserFlyHeightRawSelect - rTmrLaserFlyHeightPrevOut;
IF (iTmrLaserFlyHeightMode < 3) AND (ABS(rTmpVal) > rTmrLaserFlyHeightTol) THEN
    rTmrLaserFlyHeightSlewBias := rTmrLaserFlyHeightSlewBias + (0.25 * rTmpVal);
END_IF;
rTmrLaserFlyHeightSlewBias := rTmrLaserFlyHeightSlewBias * 0.960;
rTmpVal := (rTmrLaserFlyHeightRawSelect - rTmrLaserFlyHeightSlewBias) - rTmrLaserFlyHeightPrevOut;
IF rTmpVal > 8.00 THEN
    rVotedLaserFlyHeight_um := rTmrLaserFlyHeightPrevOut + 8.00;
ELSIF rTmpVal < -8.00 THEN
    rVotedLaserFlyHeight_um := rTmrLaserFlyHeightPrevOut - 8.00;
ELSE
    rVotedLaserFlyHeight_um := rTmrLaserFlyHeightRawSelect - rTmrLaserFlyHeightSlewBias;
END_IF;
rTmrLaserFlyHeightPrevOut := rVotedLaserFlyHeight_um;

(* Step 1.7: Pack TMR channel degradation flags into iTmrDegradedMask *)
IF NOT bTmrLaserFlyHeightValidA THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 16); END_IF;
IF NOT bTmrLaserFlyHeightValidB THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 17); END_IF;
IF NOT bTmrLaserFlyHeightValidC THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 18); END_IF;
IF bTmrLaserFlyHeightAllFault THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 19); END_IF;

(* --- TMR Triad Voting Block: NozzleTemp [deg C] --- *)
(* Step 1.1: Physical Out-Of-Range (OOR) plausibility validation *)
IF (rNozzleTempChA_degC < rTmrNozzleTempMinLim) OR (rNozzleTempChA_degC > rTmrNozzleTempMaxLim) THEN
    bTmrNozzleTempValidA := FALSE;
    rTmrNozzleTempTimerA_ms := rTmrNozzleTempTripTime_ms;
END_IF;
IF (rNozzleTempChB_degC < rTmrNozzleTempMinLim) OR (rNozzleTempChB_degC > rTmrNozzleTempMaxLim) THEN
    bTmrNozzleTempValidB := FALSE;
    rTmrNozzleTempTimerB_ms := rTmrNozzleTempTripTime_ms;
END_IF;
IF (rNozzleTempChC_degC < rTmrNozzleTempMinLim) OR (rNozzleTempChC_degC > rTmrNozzleTempMaxLim) THEN
    bTmrNozzleTempValidC := FALSE;
    rTmrNozzleTempTimerC_ms := rTmrNozzleTempTripTime_ms;
END_IF;

(* Step 1.2: Pairwise cross-channel divergence magnitudes [deg C] *)
rTmrNozzleTempDiffAB := ABS(rNozzleTempChA_degC - rNozzleTempChB_degC);
rTmrNozzleTempDiffBC := ABS(rNozzleTempChB_degC - rNozzleTempChC_degC);
rTmrNozzleTempDiffCA := ABS(rNozzleTempChC_degC - rNozzleTempChA_degC);

(* Step 1.3: Discrepancy dwell timers for isolated channel fault identification *)
IF (rTmrNozzleTempDiffAB > rTmrNozzleTempTol) AND (rTmrNozzleTempDiffCA > rTmrNozzleTempTol) AND (rTmrNozzleTempDiffBC <= rTmrNozzleTempTol) THEN
    rTmrNozzleTempTimerA_ms := rTmrNozzleTempTimerA_ms + rDtMs;
ELSE
    IF rTmrNozzleTempTimerA_ms > 0.0 THEN
        rTmrNozzleTempTimerA_ms := MAX(0.0, rTmrNozzleTempTimerA_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrNozzleTempDiffAB > rTmrNozzleTempTol) AND (rTmrNozzleTempDiffBC > rTmrNozzleTempTol) AND (rTmrNozzleTempDiffCA <= rTmrNozzleTempTol) THEN
    rTmrNozzleTempTimerB_ms := rTmrNozzleTempTimerB_ms + rDtMs;
ELSE
    IF rTmrNozzleTempTimerB_ms > 0.0 THEN
        rTmrNozzleTempTimerB_ms := MAX(0.0, rTmrNozzleTempTimerB_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrNozzleTempDiffBC > rTmrNozzleTempTol) AND (rTmrNozzleTempDiffCA > rTmrNozzleTempTol) AND (rTmrNozzleTempDiffAB <= rTmrNozzleTempTol) THEN
    rTmrNozzleTempTimerC_ms := rTmrNozzleTempTimerC_ms + rDtMs;
ELSE
    IF rTmrNozzleTempTimerC_ms > 0.0 THEN
        rTmrNozzleTempTimerC_ms := MAX(0.0, rTmrNozzleTempTimerC_ms - (0.5 * rDtMs));
    END_IF;
END_IF;

(* Step 1.4: Latch channel health degradation and allow manual reset when healthy *)
IF rTmrNozzleTempTimerA_ms >= rTmrNozzleTempTripTime_ms THEN bTmrNozzleTempValidA := FALSE; END_IF;
IF rTmrNozzleTempTimerB_ms >= rTmrNozzleTempTripTime_ms THEN bTmrNozzleTempValidB := FALSE; END_IF;
IF rTmrNozzleTempTimerC_ms >= rTmrNozzleTempTripTime_ms THEN bTmrNozzleTempValidC := FALSE; END_IF;
IF bCmdClear AND (rNozzleTempChA_degC >= rTmrNozzleTempMinLim) AND (rNozzleTempChA_degC <= rTmrNozzleTempMaxLim) AND (rTmrNozzleTempTimerA_ms <= 0.1) THEN bTmrNozzleTempValidA := TRUE; END_IF;
IF bCmdClear AND (rNozzleTempChB_degC >= rTmrNozzleTempMinLim) AND (rNozzleTempChB_degC <= rTmrNozzleTempMaxLim) AND (rTmrNozzleTempTimerB_ms <= 0.1) THEN bTmrNozzleTempValidB := TRUE; END_IF;
IF bCmdClear AND (rNozzleTempChC_degC >= rTmrNozzleTempMinLim) AND (rNozzleTempChC_degC <= rTmrNozzleTempMaxLim) AND (rTmrNozzleTempTimerC_ms <= 0.1) THEN bTmrNozzleTempValidC := TRUE; END_IF;

(* Step 1.5: 2oo3 Median Selection & Graceful 2oo2 -> 1oo1 Degradation *)
IF bTmrNozzleTempValidA AND bTmrNozzleTempValidB AND bTmrNozzleTempValidC THEN
    iTmrNozzleTempMode := 3;
    bTmrNozzleTempAllFault := FALSE;
    (* Exact 3-channel median computation *)
    IF ((rNozzleTempChA_degC >= rNozzleTempChB_degC) AND (rNozzleTempChA_degC <= rNozzleTempChC_degC)) OR ((rNozzleTempChA_degC >= rNozzleTempChC_degC) AND (rNozzleTempChA_degC <= rNozzleTempChB_degC)) THEN
        rTmrNozzleTempRawSelect := rNozzleTempChA_degC;
    ELSIF ((rNozzleTempChB_degC >= rNozzleTempChA_degC) AND (rNozzleTempChB_degC <= rNozzleTempChC_degC)) OR ((rNozzleTempChB_degC >= rNozzleTempChC_degC) AND (rNozzleTempChB_degC <= rNozzleTempChA_degC)) THEN
        rTmrNozzleTempRawSelect := rNozzleTempChB_degC;
    ELSE
        rTmrNozzleTempRawSelect := rNozzleTempChC_degC;
    END_IF;
ELSIF bTmrNozzleTempValidA AND bTmrNozzleTempValidB THEN
    iTmrNozzleTempMode := 2;
    bTmrNozzleTempAllFault := FALSE;
    IF rTmrNozzleTempDiffAB <= (1.5 * rTmrNozzleTempTol) THEN
        rTmrNozzleTempRawSelect := 0.5 * (rNozzleTempChA_degC + rNozzleTempChB_degC);
    ELSE
        (* Pick channel closest to previous voted trajectory *)
        IF ABS(rNozzleTempChA_degC - rTmrNozzleTempPrevOut) <= ABS(rNozzleTempChB_degC - rTmrNozzleTempPrevOut) THEN
            rTmrNozzleTempRawSelect := rNozzleTempChA_degC;
        ELSE
            rTmrNozzleTempRawSelect := rNozzleTempChB_degC;
        END_IF;
    END_IF;
ELSIF bTmrNozzleTempValidB AND bTmrNozzleTempValidC THEN
    iTmrNozzleTempMode := 2;
    bTmrNozzleTempAllFault := FALSE;
    IF rTmrNozzleTempDiffBC <= (1.5 * rTmrNozzleTempTol) THEN
        rTmrNozzleTempRawSelect := 0.5 * (rNozzleTempChB_degC + rNozzleTempChC_degC);
    ELSE
        IF ABS(rNozzleTempChB_degC - rTmrNozzleTempPrevOut) <= ABS(rNozzleTempChC_degC - rTmrNozzleTempPrevOut) THEN
            rTmrNozzleTempRawSelect := rNozzleTempChB_degC;
        ELSE
            rTmrNozzleTempRawSelect := rNozzleTempChC_degC;
        END_IF;
    END_IF;
ELSIF bTmrNozzleTempValidC AND bTmrNozzleTempValidA THEN
    iTmrNozzleTempMode := 2;
    bTmrNozzleTempAllFault := FALSE;
    IF rTmrNozzleTempDiffCA <= (1.5 * rTmrNozzleTempTol) THEN
        rTmrNozzleTempRawSelect := 0.5 * (rNozzleTempChC_degC + rNozzleTempChA_degC);
    ELSE
        IF ABS(rNozzleTempChC_degC - rTmrNozzleTempPrevOut) <= ABS(rNozzleTempChA_degC - rTmrNozzleTempPrevOut) THEN
            rTmrNozzleTempRawSelect := rNozzleTempChC_degC;
        ELSE
            rTmrNozzleTempRawSelect := rNozzleTempChA_degC;
        END_IF;
    END_IF;
ELSIF bTmrNozzleTempValidA THEN
    iTmrNozzleTempMode := 1;
    bTmrNozzleTempAllFault := FALSE;
    rTmrNozzleTempRawSelect := rNozzleTempChA_degC;
ELSIF bTmrNozzleTempValidB THEN
    iTmrNozzleTempMode := 1;
    bTmrNozzleTempAllFault := FALSE;
    rTmrNozzleTempRawSelect := rNozzleTempChB_degC;
ELSIF bTmrNozzleTempValidC THEN
    iTmrNozzleTempMode := 1;
    bTmrNozzleTempAllFault := FALSE;
    rTmrNozzleTempRawSelect := rNozzleTempChC_degC;
ELSE
    iTmrNozzleTempMode := 0;
    bTmrNozzleTempAllFault := TRUE;
    rTmrNozzleTempRawSelect := rTmrNozzleTempPrevOut;
END_IF;

(* Step 1.6: Bumpless transfer bias decay & slew-limited output update *)
rTmpVal := rTmrNozzleTempRawSelect - rTmrNozzleTempPrevOut;
IF (iTmrNozzleTempMode < 3) AND (ABS(rTmpVal) > rTmrNozzleTempTol) THEN
    rTmrNozzleTempSlewBias := rTmrNozzleTempSlewBias + (0.25 * rTmpVal);
END_IF;
rTmrNozzleTempSlewBias := rTmrNozzleTempSlewBias * 0.960;
rTmpVal := (rTmrNozzleTempRawSelect - rTmrNozzleTempSlewBias) - rTmrNozzleTempPrevOut;
IF rTmpVal > 0.15 THEN
    rVotedNozzleTemp_degC := rTmrNozzleTempPrevOut + 0.15;
ELSIF rTmpVal < -0.15 THEN
    rVotedNozzleTemp_degC := rTmrNozzleTempPrevOut - 0.15;
ELSE
    rVotedNozzleTemp_degC := rTmrNozzleTempRawSelect - rTmrNozzleTempSlewBias;
END_IF;
rTmrNozzleTempPrevOut := rVotedNozzleTemp_degC;

(* Step 1.7: Pack TMR channel degradation flags into iTmrDegradedMask *)
IF NOT bTmrNozzleTempValidA THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 20); END_IF;
IF NOT bTmrNozzleTempValidB THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 21); END_IF;
IF NOT bTmrNozzleTempValidC THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 22); END_IF;
IF bTmrNozzleTempAllFault THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 23); END_IF;

(* Subsystem Domain Cross-Checks: Chuck Thermal Gradient & Vacuum Clamp Hold *)
rChuckTempGradient_degC := ABS(rVotedChuckTempZ1_degC - rVotedChuckTempZ2_degC);
bChuckVacuumHoldingOk := (rVotedChuckVacPress_kPa <= -75.0);

(* Secondary Gantry Motion Cross-Checks & Velocity Estimators *)
rGantryVelEstX_mms := (rGantryActualPosX_mm - rGantryPrevPosX_mm) / (0.001 * rDtMs);
rGantryVelEstY_mms := (rGantryActualPosY_mm - rGantryPrevPosY_mm) / (0.001 * rDtMs);
rGantryPrevPosX_mm := rGantryActualPosX_mm;
rGantryPrevPosY_mm := rGantryActualPosY_mm;

(* Euclidean 2D Planar XY Gantry Tracking Error via 4-Iteration Newton-Raphson SQRT *)
rTmpVal := ((rCmdGantryPosX_mm - rGantryActualPosX_mm) * (rCmdGantryPosX_mm - rGantryActualPosX_mm))
          + ((rCmdGantryPosY_mm - rGantryActualPosY_mm) * (rCmdGantryPosY_mm - rGantryActualPosY_mm));
IF rTmpVal > 0.000001 THEN
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.001 THEN rSqrtGuess := 0.001; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rGantryXyFollowErr_um := rSqrtGuess * 1000.0; (* Convert mm to um *)
ELSE
    rGantryXyFollowErr_um := 0.0;
END_IF;

(* Vision DSP Latency Watchdog & Optical Offset Filtering *)
IF bDispenseActive AND NOT bVisionDieEdgeDetected THEN
    rVisionLatency_ms := rVisionLatency_ms + rDtMs;
ELSE
    IF bVisionDieEdgeDetected THEN
        rVisionLatency_ms := 0.88 * rVisionLatency_ms;
    END_IF;
END_IF;

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION        *)
(*          x[k+1] = A*x[k] + B*u[k] + L*(y[k] - y_hat[k])                    *)
(*          y_hat[k] = C*x[k] + D*u[k]                                        *)
(*          PLUS NON-NEWTONIAN VISCOSITY & DYNAMIC WARPAGE INTERPOLATOR       *)
(* ============================================================================ *)

(* Step 2.1: Assemble physical measurement vector y_Meas[1..8] from voted sensors *)
y_Meas[1] := rVotedLaserFlyHeight_um;                           (* Laser fly-height [um] *)
y_Meas[2] := rGantryActualVelZ_mms;                             (* Z voice coil velocity [mm/s] *)
y_Meas[3] := rEstDotMass_mg;                                    (* Jetting dot mass proxy [mg] *)
y_Meas[4] := rVotedSyringePress_bar;                            (* Syringe delivery pressure [bar] *)
y_Meas[5] := rVotedNozzleTemp_degC;                             (* Nozzle body temperature [deg C] *)
y_Meas[6] := rVotedChuckTempZ1_degC;                            (* Chuck heating zone 1 [deg C] *)
y_Meas[7] := rVotedChuckTempZ2_degC;                            (* Chuck heating zone 2 [deg C] *)
y_Meas[8] := rEstResinViscosity_mPas;                           (* Non-Newtonian resin viscosity [mPa.s] *)

(* Step 2.2: Explicit unrolled 8x8 + 8x6 output prediction y_Hat = C*x + D*u *)
y_Hat[1] := (C_Mat[1,1] * x_State[1]) + (C_Mat[1,2] * x_State[2]) + (C_Mat[1,3] * x_State[3]) + (C_Mat[1,4] * x_State[4]) + (C_Mat[1,5] * x_State[5]) + (C_Mat[1,6] * x_State[6]) + (C_Mat[1,7] * x_State[7]) + (C_Mat[1,8] * x_State[8])
          + (D_Mat[1,1] * u_Act[1]) + (D_Mat[1,2] * u_Act[2]) + (D_Mat[1,3] * u_Act[3]) + (D_Mat[1,4] * u_Act[4]) + (D_Mat[1,5] * u_Act[5]) + (D_Mat[1,6] * u_Act[6]);
y_Hat[2] := (C_Mat[2,1] * x_State[1]) + (C_Mat[2,2] * x_State[2]) + (C_Mat[2,3] * x_State[3]) + (C_Mat[2,4] * x_State[4]) + (C_Mat[2,5] * x_State[5]) + (C_Mat[2,6] * x_State[6]) + (C_Mat[2,7] * x_State[7]) + (C_Mat[2,8] * x_State[8])
          + (D_Mat[2,1] * u_Act[1]) + (D_Mat[2,2] * u_Act[2]) + (D_Mat[2,3] * u_Act[3]) + (D_Mat[2,4] * u_Act[4]) + (D_Mat[2,5] * u_Act[5]) + (D_Mat[2,6] * u_Act[6]);
y_Hat[3] := (C_Mat[3,1] * x_State[1]) + (C_Mat[3,2] * x_State[2]) + (C_Mat[3,3] * x_State[3]) + (C_Mat[3,4] * x_State[4]) + (C_Mat[3,5] * x_State[5]) + (C_Mat[3,6] * x_State[6]) + (C_Mat[3,7] * x_State[7]) + (C_Mat[3,8] * x_State[8])
          + (D_Mat[3,1] * u_Act[1]) + (D_Mat[3,2] * u_Act[2]) + (D_Mat[3,3] * u_Act[3]) + (D_Mat[3,4] * u_Act[4]) + (D_Mat[3,5] * u_Act[5]) + (D_Mat[3,6] * u_Act[6]);
y_Hat[4] := (C_Mat[4,1] * x_State[1]) + (C_Mat[4,2] * x_State[2]) + (C_Mat[4,3] * x_State[3]) + (C_Mat[4,4] * x_State[4]) + (C_Mat[4,5] * x_State[5]) + (C_Mat[4,6] * x_State[6]) + (C_Mat[4,7] * x_State[7]) + (C_Mat[4,8] * x_State[8])
          + (D_Mat[4,1] * u_Act[1]) + (D_Mat[4,2] * u_Act[2]) + (D_Mat[4,3] * u_Act[3]) + (D_Mat[4,4] * u_Act[4]) + (D_Mat[4,5] * u_Act[5]) + (D_Mat[4,6] * u_Act[6]);
y_Hat[5] := (C_Mat[5,1] * x_State[1]) + (C_Mat[5,2] * x_State[2]) + (C_Mat[5,3] * x_State[3]) + (C_Mat[5,4] * x_State[4]) + (C_Mat[5,5] * x_State[5]) + (C_Mat[5,6] * x_State[6]) + (C_Mat[5,7] * x_State[7]) + (C_Mat[5,8] * x_State[8])
          + (D_Mat[5,1] * u_Act[1]) + (D_Mat[5,2] * u_Act[2]) + (D_Mat[5,3] * u_Act[3]) + (D_Mat[5,4] * u_Act[4]) + (D_Mat[5,5] * u_Act[5]) + (D_Mat[5,6] * u_Act[6]);
y_Hat[6] := (C_Mat[6,1] * x_State[1]) + (C_Mat[6,2] * x_State[2]) + (C_Mat[6,3] * x_State[3]) + (C_Mat[6,4] * x_State[4]) + (C_Mat[6,5] * x_State[5]) + (C_Mat[6,6] * x_State[6]) + (C_Mat[6,7] * x_State[7]) + (C_Mat[6,8] * x_State[8])
          + (D_Mat[6,1] * u_Act[1]) + (D_Mat[6,2] * u_Act[2]) + (D_Mat[6,3] * u_Act[3]) + (D_Mat[6,4] * u_Act[4]) + (D_Mat[6,5] * u_Act[5]) + (D_Mat[6,6] * u_Act[6]);
y_Hat[7] := (C_Mat[7,1] * x_State[1]) + (C_Mat[7,2] * x_State[2]) + (C_Mat[7,3] * x_State[3]) + (C_Mat[7,4] * x_State[4]) + (C_Mat[7,5] * x_State[5]) + (C_Mat[7,6] * x_State[6]) + (C_Mat[7,7] * x_State[7]) + (C_Mat[7,8] * x_State[8])
          + (D_Mat[7,1] * u_Act[1]) + (D_Mat[7,2] * u_Act[2]) + (D_Mat[7,3] * u_Act[3]) + (D_Mat[7,4] * u_Act[4]) + (D_Mat[7,5] * u_Act[5]) + (D_Mat[7,6] * u_Act[6]);
y_Hat[8] := (C_Mat[8,1] * x_State[1]) + (C_Mat[8,2] * x_State[2]) + (C_Mat[8,3] * x_State[3]) + (C_Mat[8,4] * x_State[4]) + (C_Mat[8,5] * x_State[5]) + (C_Mat[8,6] * x_State[6]) + (C_Mat[8,7] * x_State[7]) + (C_Mat[8,8] * x_State[8])
          + (D_Mat[8,1] * u_Act[1]) + (D_Mat[8,2] * u_Act[2]) + (D_Mat[8,3] * u_Act[3]) + (D_Mat[8,4] * u_Act[4]) + (D_Mat[8,5] * u_Act[5]) + (D_Mat[8,6] * u_Act[6]);

(* Step 2.3: Compute observer innovation residuals y_Innov[1..8] and L2 norm *)
rInnovNormSq := 0.0;
y_Innov[1] := y_Meas[1] - y_Hat[1];
rInnovNormSq := rInnovNormSq + (y_Innov[1] * y_Innov[1]);
y_Innov[2] := y_Meas[2] - y_Hat[2];
rInnovNormSq := rInnovNormSq + (y_Innov[2] * y_Innov[2]);
y_Innov[3] := y_Meas[3] - y_Hat[3];
rInnovNormSq := rInnovNormSq + (y_Innov[3] * y_Innov[3]);
y_Innov[4] := y_Meas[4] - y_Hat[4];
rInnovNormSq := rInnovNormSq + (y_Innov[4] * y_Innov[4]);
y_Innov[5] := y_Meas[5] - y_Hat[5];
rInnovNormSq := rInnovNormSq + (y_Innov[5] * y_Innov[5]);
y_Innov[6] := y_Meas[6] - y_Hat[6];
rInnovNormSq := rInnovNormSq + (y_Innov[6] * y_Innov[6]);
y_Innov[7] := y_Meas[7] - y_Hat[7];
rInnovNormSq := rInnovNormSq + (y_Innov[7] * y_Innov[7]);
y_Innov[8] := y_Meas[8] - y_Hat[8];
rInnovNormSq := rInnovNormSq + (y_Innov[8] * y_Innov[8]);

(* Step 2.4: Explicit unrolled 8x8 + 8x6 + 8x8 discrete state propagation *)
(* State 1 discrete update x_Next[1] *)
x_Next[1] := (A_Mat[1,1] * x_State[1]) + (A_Mat[1,2] * x_State[2]) + (A_Mat[1,3] * x_State[3]) + (A_Mat[1,4] * x_State[4]) + (A_Mat[1,5] * x_State[5]) + (A_Mat[1,6] * x_State[6]) + (A_Mat[1,7] * x_State[7]) + (A_Mat[1,8] * x_State[8])
           + (B_Mat[1,1] * u_Act[1]) + (B_Mat[1,2] * u_Act[2]) + (B_Mat[1,3] * u_Act[3]) + (B_Mat[1,4] * u_Act[4]) + (B_Mat[1,5] * u_Act[5]) + (B_Mat[1,6] * u_Act[6])
           + (L_Gain[1,1] * y_Innov[1]) + (L_Gain[1,2] * y_Innov[2]) + (L_Gain[1,3] * y_Innov[3]) + (L_Gain[1,4] * y_Innov[4]) + (L_Gain[1,5] * y_Innov[5]) + (L_Gain[1,6] * y_Innov[6]) + (L_Gain[1,7] * y_Innov[7]) + (L_Gain[1,8] * y_Innov[8]);
(* State 2 discrete update x_Next[2] *)
x_Next[2] := (A_Mat[2,1] * x_State[1]) + (A_Mat[2,2] * x_State[2]) + (A_Mat[2,3] * x_State[3]) + (A_Mat[2,4] * x_State[4]) + (A_Mat[2,5] * x_State[5]) + (A_Mat[2,6] * x_State[6]) + (A_Mat[2,7] * x_State[7]) + (A_Mat[2,8] * x_State[8])
           + (B_Mat[2,1] * u_Act[1]) + (B_Mat[2,2] * u_Act[2]) + (B_Mat[2,3] * u_Act[3]) + (B_Mat[2,4] * u_Act[4]) + (B_Mat[2,5] * u_Act[5]) + (B_Mat[2,6] * u_Act[6])
           + (L_Gain[2,1] * y_Innov[1]) + (L_Gain[2,2] * y_Innov[2]) + (L_Gain[2,3] * y_Innov[3]) + (L_Gain[2,4] * y_Innov[4]) + (L_Gain[2,5] * y_Innov[5]) + (L_Gain[2,6] * y_Innov[6]) + (L_Gain[2,7] * y_Innov[7]) + (L_Gain[2,8] * y_Innov[8]);
(* State 3 discrete update x_Next[3] *)
x_Next[3] := (A_Mat[3,1] * x_State[1]) + (A_Mat[3,2] * x_State[2]) + (A_Mat[3,3] * x_State[3]) + (A_Mat[3,4] * x_State[4]) + (A_Mat[3,5] * x_State[5]) + (A_Mat[3,6] * x_State[6]) + (A_Mat[3,7] * x_State[7]) + (A_Mat[3,8] * x_State[8])
           + (B_Mat[3,1] * u_Act[1]) + (B_Mat[3,2] * u_Act[2]) + (B_Mat[3,3] * u_Act[3]) + (B_Mat[3,4] * u_Act[4]) + (B_Mat[3,5] * u_Act[5]) + (B_Mat[3,6] * u_Act[6])
           + (L_Gain[3,1] * y_Innov[1]) + (L_Gain[3,2] * y_Innov[2]) + (L_Gain[3,3] * y_Innov[3]) + (L_Gain[3,4] * y_Innov[4]) + (L_Gain[3,5] * y_Innov[5]) + (L_Gain[3,6] * y_Innov[6]) + (L_Gain[3,7] * y_Innov[7]) + (L_Gain[3,8] * y_Innov[8]);
(* State 4 discrete update x_Next[4] *)
x_Next[4] := (A_Mat[4,1] * x_State[1]) + (A_Mat[4,2] * x_State[2]) + (A_Mat[4,3] * x_State[3]) + (A_Mat[4,4] * x_State[4]) + (A_Mat[4,5] * x_State[5]) + (A_Mat[4,6] * x_State[6]) + (A_Mat[4,7] * x_State[7]) + (A_Mat[4,8] * x_State[8])
           + (B_Mat[4,1] * u_Act[1]) + (B_Mat[4,2] * u_Act[2]) + (B_Mat[4,3] * u_Act[3]) + (B_Mat[4,4] * u_Act[4]) + (B_Mat[4,5] * u_Act[5]) + (B_Mat[4,6] * u_Act[6])
           + (L_Gain[4,1] * y_Innov[1]) + (L_Gain[4,2] * y_Innov[2]) + (L_Gain[4,3] * y_Innov[3]) + (L_Gain[4,4] * y_Innov[4]) + (L_Gain[4,5] * y_Innov[5]) + (L_Gain[4,6] * y_Innov[6]) + (L_Gain[4,7] * y_Innov[7]) + (L_Gain[4,8] * y_Innov[8]);
(* State 5 discrete update x_Next[5] *)
x_Next[5] := (A_Mat[5,1] * x_State[1]) + (A_Mat[5,2] * x_State[2]) + (A_Mat[5,3] * x_State[3]) + (A_Mat[5,4] * x_State[4]) + (A_Mat[5,5] * x_State[5]) + (A_Mat[5,6] * x_State[6]) + (A_Mat[5,7] * x_State[7]) + (A_Mat[5,8] * x_State[8])
           + (B_Mat[5,1] * u_Act[1]) + (B_Mat[5,2] * u_Act[2]) + (B_Mat[5,3] * u_Act[3]) + (B_Mat[5,4] * u_Act[4]) + (B_Mat[5,5] * u_Act[5]) + (B_Mat[5,6] * u_Act[6])
           + (L_Gain[5,1] * y_Innov[1]) + (L_Gain[5,2] * y_Innov[2]) + (L_Gain[5,3] * y_Innov[3]) + (L_Gain[5,4] * y_Innov[4]) + (L_Gain[5,5] * y_Innov[5]) + (L_Gain[5,6] * y_Innov[6]) + (L_Gain[5,7] * y_Innov[7]) + (L_Gain[5,8] * y_Innov[8]);
(* State 6 discrete update x_Next[6] *)
x_Next[6] := (A_Mat[6,1] * x_State[1]) + (A_Mat[6,2] * x_State[2]) + (A_Mat[6,3] * x_State[3]) + (A_Mat[6,4] * x_State[4]) + (A_Mat[6,5] * x_State[5]) + (A_Mat[6,6] * x_State[6]) + (A_Mat[6,7] * x_State[7]) + (A_Mat[6,8] * x_State[8])
           + (B_Mat[6,1] * u_Act[1]) + (B_Mat[6,2] * u_Act[2]) + (B_Mat[6,3] * u_Act[3]) + (B_Mat[6,4] * u_Act[4]) + (B_Mat[6,5] * u_Act[5]) + (B_Mat[6,6] * u_Act[6])
           + (L_Gain[6,1] * y_Innov[1]) + (L_Gain[6,2] * y_Innov[2]) + (L_Gain[6,3] * y_Innov[3]) + (L_Gain[6,4] * y_Innov[4]) + (L_Gain[6,5] * y_Innov[5]) + (L_Gain[6,6] * y_Innov[6]) + (L_Gain[6,7] * y_Innov[7]) + (L_Gain[6,8] * y_Innov[8]);
(* State 7 discrete update x_Next[7] *)
x_Next[7] := (A_Mat[7,1] * x_State[1]) + (A_Mat[7,2] * x_State[2]) + (A_Mat[7,3] * x_State[3]) + (A_Mat[7,4] * x_State[4]) + (A_Mat[7,5] * x_State[5]) + (A_Mat[7,6] * x_State[6]) + (A_Mat[7,7] * x_State[7]) + (A_Mat[7,8] * x_State[8])
           + (B_Mat[7,1] * u_Act[1]) + (B_Mat[7,2] * u_Act[2]) + (B_Mat[7,3] * u_Act[3]) + (B_Mat[7,4] * u_Act[4]) + (B_Mat[7,5] * u_Act[5]) + (B_Mat[7,6] * u_Act[6])
           + (L_Gain[7,1] * y_Innov[1]) + (L_Gain[7,2] * y_Innov[2]) + (L_Gain[7,3] * y_Innov[3]) + (L_Gain[7,4] * y_Innov[4]) + (L_Gain[7,5] * y_Innov[5]) + (L_Gain[7,6] * y_Innov[6]) + (L_Gain[7,7] * y_Innov[7]) + (L_Gain[7,8] * y_Innov[8]);
(* State 8 discrete update x_Next[8] *)
x_Next[8] := (A_Mat[8,1] * x_State[1]) + (A_Mat[8,2] * x_State[2]) + (A_Mat[8,3] * x_State[3]) + (A_Mat[8,4] * x_State[4]) + (A_Mat[8,5] * x_State[5]) + (A_Mat[8,6] * x_State[6]) + (A_Mat[8,7] * x_State[7]) + (A_Mat[8,8] * x_State[8])
           + (B_Mat[8,1] * u_Act[1]) + (B_Mat[8,2] * u_Act[2]) + (B_Mat[8,3] * u_Act[3]) + (B_Mat[8,4] * u_Act[4]) + (B_Mat[8,5] * u_Act[5]) + (B_Mat[8,6] * u_Act[6])
           + (L_Gain[8,1] * y_Innov[1]) + (L_Gain[8,2] * y_Innov[2]) + (L_Gain[8,3] * y_Innov[3]) + (L_Gain[8,4] * y_Innov[4]) + (L_Gain[8,5] * y_Innov[5]) + (L_Gain[8,6] * y_Innov[6]) + (L_Gain[8,7] * y_Innov[7]) + (L_Gain[8,8] * y_Innov[8]);

(* Step 2.5: Physical state clamping & state vector advance x[k] <- x[k+1] *)
x_Next[1] := LIMIT(50.0, x_Next[1], 2500.0);       (* Fly height [um] *)
x_Next[2] := LIMIT(-500.0, x_Next[2], 500.0);      (* Z velocity [mm/s] *)
x_Next[3] := LIMIT(0.0010, x_Next[3], 0.0850);     (* Droplet mass [mg] *)
x_Next[4] := LIMIT(0.10, x_Next[4], 6.50);         (* Syringe pressure [bar] *)
x_Next[5] := LIMIT(15.0, x_Next[5], 90.0);         (* Nozzle temp [deg C] *)
x_Next[6] := LIMIT(15.0, x_Next[6], 135.0);        (* Chuck Zone 1 temp [deg C] *)
x_Next[7] := LIMIT(15.0, x_Next[7], 135.0);        (* Chuck Zone 2 temp [deg C] *)
x_Next[8] := LIMIT(150.0, x_Next[8], 15000.0);     (* Viscosity [mPa.s] *)

FOR iIdx := 1 TO 8 DO
    x_State[iIdx] := x_Next[iIdx];
END_FOR;

(* Step 2.6: Non-Newtonian Resin Viscosity Observer (Arrhenius + Cross + Pot-Life) *)
(* 1. Elapsed pot-life timer accumulation *)
IF bEnable AND (iPackMlState = 6) THEN
    rPotLifeTimer_s := rPotLifeTimer_s + (0.001 * rDtMs);
END_IF;
rEstResinPotLifeConsumed_pct := LIMIT(0.0, (rPotLifeTimer_s / rPotLifeDoublingTime_s) * 100.0, 200.0);
rPotLifeCureFactor := 1.0 + (rPotLifeTimer_s / rPotLifeDoublingTime_s);

(* 2. Arrhenius Thermal Viscosity Dependency using Taylor series for exp(Ea/R * (1/T - 1/Tref)) *)
rTmpVal := (rArrheniusEaOverR / (rVotedNozzleTemp_degC + 273.15)) - (rArrheniusEaOverR / (rResinRefTemp_degC + 273.15));
IF rTmpVal > 3.0 THEN rTmpVal := 3.0; END_IF;
IF rTmpVal < -3.0 THEN rTmpVal := -3.0; END_IF;
(* Taylor expansion of exp(delta_T): 1 + x + x^2/2 + x^3/6 + x^4/24 *)
rTmpSum := 1.0 + rTmpVal + (0.5 * rTmpVal * rTmpVal) + (0.166667 * rTmpVal * rTmpVal * rTmpVal)
          + (0.041667 * rTmpVal * rTmpVal * rTmpVal * rTmpVal);
IF rTmpSum < 0.15 THEN rTmpSum := 0.15; END_IF;
rTmpVal := rResinRefViscosity_mPas * rTmpSum * rPotLifeCureFactor;

(* 3. Cross Model Non-Newtonian Shear-Thinning at Nozzle Tip Orifice *)
(* eta(shear) = eta_0 / (1 + (lambda * shear_rate)^(1-n)) *)
rShearRateEst_s_inv := LIMIT(100.0, (rCmdPiezoPulseFreq_Hz * 18.5) + (rVotedSyringePress_bar * 420.0), 15000.0);
rTmpSum := rCrossTimeConstant_s * rShearRateEst_s_inv;
IF rTmpSum > 0.01 THEN
    (* (1 + (lambda*shear)^0.28) rational approximation *)
    rTmpSum := 1.0 + (0.65 * rTmpSum) / (1.0 + (0.35 * rTmpSum));
ELSE
    rTmpSum := 1.0;
END_IF;
rEstResinViscosity_mPas := LIMIT(150.0, rTmpVal / rTmpSum, 15000.0);

(* 4. Closed-loop viscosity trim factor for droplet volume stabilization *)
rViscosityCorrectionTrim := LIMIT(0.70, (rEstResinViscosity_mPas / rResinRefViscosity_mPas), 1.50);
rTrimmedSyringePress_bar := LIMIT(0.50, rRecipeSyringePress_bar * rViscosityCorrectionTrim, 5.00);
rTrimmedPulseWidth_ms := LIMIT(0.200, (rRecipeTargetDotMass_mg / 0.0125) * 0.500 * (1.0 + rCalibIntegralTrim), 3.000);

(* Step 2.7: Dynamic Bilinear 5x5 Warpage Surface Compensation *)
(* Map gantry actual position (X: 0..300mm, Y: 0..300mm) into 1..5 grid coordinates *)
rTmpVal := LIMIT(1.0, 1.0 + (rGantryActualPosX_mm / 75.0), 4.99);
iWarpGridCol := REAL_TO_INT(rTmpVal);
IF iWarpGridCol < 1 THEN iWarpGridCol := 1; END_IF;
IF iWarpGridCol > 4 THEN iWarpGridCol := 4; END_IF;
rTmpSum := LIMIT(1.0, 1.0 + (rGantryActualPosY_mm / 75.0), 4.99);
iWarpGridRow := REAL_TO_INT(rTmpSum);
IF iWarpGridRow < 1 THEN iWarpGridRow := 1; END_IF;
IF iWarpGridRow > 4 THEN iWarpGridRow := 4; END_IF;
(* Bilinear interpolation weights *)
rInterpolatedWarpageZ_um := (arrWarpageMapZ_um[iWarpGridRow, iWarpGridCol] * (1.0 - (rTmpVal - INT_TO_REAL(iWarpGridCol))) * (1.0 - (rTmpSum - INT_TO_REAL(iWarpGridRow))))
                           + (arrWarpageMapZ_um[iWarpGridRow, iWarpGridCol + 1] * (rTmpVal - INT_TO_REAL(iWarpGridCol)) * (1.0 - (rTmpSum - INT_TO_REAL(iWarpGridRow))))
                           + (arrWarpageMapZ_um[iWarpGridRow + 1, iWarpGridCol] * (1.0 - (rTmpVal - INT_TO_REAL(iWarpGridCol))) * (rTmpSum - INT_TO_REAL(iWarpGridRow)))
                           + (arrWarpageMapZ_um[iWarpGridRow + 1, iWarpGridCol + 1] * (rTmpVal - INT_TO_REAL(iWarpGridCol)) * (rTmpSum - INT_TO_REAL(iWarpGridRow)));
rCmdZFlyHeightOffset_um := rInterpolatedWarpageZ_um;

(* Step 2.8: In-Situ Microbalance Weight Scale Dot Mass Observer *)
IF (iDispenseSubState = 8) AND bMicrobalanceStable THEN
    rMicrobalanceSettleTimer_ms := rMicrobalanceSettleTimer_ms + rDtMs;
    IF rMicrobalanceSettleTimer_ms >= 100.0 THEN
        rCalibBurstMass_mg := rMicrobalanceMass_mg - rCalibTareMass_mg;
        IF (rCalibBurstMass_mg > 0.050) AND (iCalibBurstDotCount > 0) THEN
            rCalibMeasuredDotMass_mg := rCalibBurstMass_mg / INT_TO_REAL(iCalibBurstDotCount);
            rCalibMassError_mg := rCalibMeasuredDotMass_mg - rRecipeTargetDotMass_mg;
            (* Closed-loop integral trim update *)
            rCalibIntegralTrim := LIMIT(-0.35, rCalibIntegralTrim - (0.085 * (rCalibMassError_mg / rRecipeTargetDotMass_mg)), 0.35);
            rEstDotMass_mg := rCalibMeasuredDotMass_mg;
            bCalibrationComplete := TRUE;
        END_IF;
    END_IF;
ELSE
    IF iDispenseSubState <> 8 THEN
        rMicrobalanceSettleTimer_ms := 0.0;
    END_IF;
END_IF;

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8 HORIZON)                   *)
(*          EXPLICIT UNROLLED PROJECTED GRADIENT DESCENT (PGD)                *)
(*          WITH ANALYTICAL ADJOINT BACKPROPAGATION & SLEW LIMITS             *)
(* ============================================================================ *)

(* Step 3.1: Build N=8 receding reference trajectory x_Ref[1..8, 1..8] *)
FOR iKdx := 1 TO 8 DO
    x_Ref[iKdx, 1] := rRecipeFlyHeight_um + rCmdZFlyHeightOffset_um; (* Target fly-height [um] *)
    x_Ref[iKdx, 2] := 0.0;                                          (* Target steady Z velocity [mm/s] *)
    IF (iDispenseSubState >= 10) AND (iDispenseSubState <= 12) THEN
        x_Ref[iKdx, 3] := rRecipeTargetDotMass_mg;                  (* Active jetting droplet mass [mg] *)
    ELSE
        x_Ref[iKdx, 3] := 0.0;
    END_IF;
    x_Ref[iKdx, 4] := rTrimmedSyringePress_bar;                     (* Viscosity-trimmed fluid pressure [bar] *)
    x_Ref[iKdx, 5] := rRecipeNozzleTemp_degC;                       (* Jetting nozzle temperature [deg C] *)
    x_Ref[iKdx, 6] := rRecipeChuckTemp_degC;                        (* Substrate chuck zone 1 [deg C] *)
    x_Ref[iKdx, 7] := rRecipeChuckTemp_degC;                        (* Substrate chuck zone 2 [deg C] *)
    x_Ref[iKdx, 8] := rResinRefViscosity_mPas;                      (* Baseline resin viscosity [mPa.s] *)
END_FOR;

(* Step 3.2: Check Manual Mode Bumpless Tracking vs Active MPC Optimization *)
IF bManualModeReq OR (iPackMlState <> 6) THEN
    bMpcBumplessTrack := TRUE;
    FOR iKdx := 1 TO 8 DO
        u_Seq[iKdx, 1] := LIMIT(u_Min[1], rManualZCurrentA, u_Max[1]);
        u_Seq[iKdx, 2] := LIMIT(u_Min[2], rManualPiezoFreqHz, u_Max[2]);
        u_Seq[iKdx, 3] := LIMIT(u_Min[3], rManualSyringePressBar, u_Max[3]);
        u_Seq[iKdx, 4] := LIMIT(u_Min[4], rManualNozzlePwmPct, u_Max[4]);
        u_Seq[iKdx, 5] := LIMIT(u_Min[5], rManualChuckZone1PwmPct, u_Max[5]);
        u_Seq[iKdx, 6] := LIMIT(u_Min[6], rManualChuckZone2PwmPct, u_Max[6]);
    END_FOR;
    rMpcTotalCost_J := 0.0;
    bMpcConverged := TRUE;
ELSE
    bMpcBumplessTrack := FALSE;
    rMpcCostPrev := rMpcCostCurr;

    (* -------------------------------------------------------------------- *)
    (* MPC PROJECTED GRADIENT DESCENT ITERATION 1 OF 3 (UNROLLED N=8)     *)
    (* -------------------------------------------------------------------- *)
    rMpcCostCurr := 0.0;
    rMpcGradNorm := 0.0;

    (* Forward State Rollout Step k=1 *)
    x_Pred[1,1] := (A_Mat[1,1] * x_State[1]) + (A_Mat[1,2] * x_State[2]) + (A_Mat[1,3] * x_State[3]) + (A_Mat[1,4] * x_State[4]) + (A_Mat[1,5] * x_State[5]) + (A_Mat[1,6] * x_State[6]) + (A_Mat[1,7] * x_State[7]) + (A_Mat[1,8] * x_State[8]) + (B_Mat[1,1] * u_Seq[1,1]) + (B_Mat[1,2] * u_Seq[1,2]) + (B_Mat[1,3] * u_Seq[1,3]) + (B_Mat[1,4] * u_Seq[1,4]) + (B_Mat[1,5] * u_Seq[1,5]) + (B_Mat[1,6] * u_Seq[1,6]);
    x_Pred[1,2] := (A_Mat[2,1] * x_State[1]) + (A_Mat[2,2] * x_State[2]) + (A_Mat[2,3] * x_State[3]) + (A_Mat[2,4] * x_State[4]) + (A_Mat[2,5] * x_State[5]) + (A_Mat[2,6] * x_State[6]) + (A_Mat[2,7] * x_State[7]) + (A_Mat[2,8] * x_State[8]) + (B_Mat[2,1] * u_Seq[1,1]) + (B_Mat[2,2] * u_Seq[1,2]) + (B_Mat[2,3] * u_Seq[1,3]) + (B_Mat[2,4] * u_Seq[1,4]) + (B_Mat[2,5] * u_Seq[1,5]) + (B_Mat[2,6] * u_Seq[1,6]);
    x_Pred[1,3] := (A_Mat[3,1] * x_State[1]) + (A_Mat[3,2] * x_State[2]) + (A_Mat[3,3] * x_State[3]) + (A_Mat[3,4] * x_State[4]) + (A_Mat[3,5] * x_State[5]) + (A_Mat[3,6] * x_State[6]) + (A_Mat[3,7] * x_State[7]) + (A_Mat[3,8] * x_State[8]) + (B_Mat[3,1] * u_Seq[1,1]) + (B_Mat[3,2] * u_Seq[1,2]) + (B_Mat[3,3] * u_Seq[1,3]) + (B_Mat[3,4] * u_Seq[1,4]) + (B_Mat[3,5] * u_Seq[1,5]) + (B_Mat[3,6] * u_Seq[1,6]);
    x_Pred[1,4] := (A_Mat[4,1] * x_State[1]) + (A_Mat[4,2] * x_State[2]) + (A_Mat[4,3] * x_State[3]) + (A_Mat[4,4] * x_State[4]) + (A_Mat[4,5] * x_State[5]) + (A_Mat[4,6] * x_State[6]) + (A_Mat[4,7] * x_State[7]) + (A_Mat[4,8] * x_State[8]) + (B_Mat[4,1] * u_Seq[1,1]) + (B_Mat[4,2] * u_Seq[1,2]) + (B_Mat[4,3] * u_Seq[1,3]) + (B_Mat[4,4] * u_Seq[1,4]) + (B_Mat[4,5] * u_Seq[1,5]) + (B_Mat[4,6] * u_Seq[1,6]);
    x_Pred[1,5] := (A_Mat[5,1] * x_State[1]) + (A_Mat[5,2] * x_State[2]) + (A_Mat[5,3] * x_State[3]) + (A_Mat[5,4] * x_State[4]) + (A_Mat[5,5] * x_State[5]) + (A_Mat[5,6] * x_State[6]) + (A_Mat[5,7] * x_State[7]) + (A_Mat[5,8] * x_State[8]) + (B_Mat[5,1] * u_Seq[1,1]) + (B_Mat[5,2] * u_Seq[1,2]) + (B_Mat[5,3] * u_Seq[1,3]) + (B_Mat[5,4] * u_Seq[1,4]) + (B_Mat[5,5] * u_Seq[1,5]) + (B_Mat[5,6] * u_Seq[1,6]);
    x_Pred[1,6] := (A_Mat[6,1] * x_State[1]) + (A_Mat[6,2] * x_State[2]) + (A_Mat[6,3] * x_State[3]) + (A_Mat[6,4] * x_State[4]) + (A_Mat[6,5] * x_State[5]) + (A_Mat[6,6] * x_State[6]) + (A_Mat[6,7] * x_State[7]) + (A_Mat[6,8] * x_State[8]) + (B_Mat[6,1] * u_Seq[1,1]) + (B_Mat[6,2] * u_Seq[1,2]) + (B_Mat[6,3] * u_Seq[1,3]) + (B_Mat[6,4] * u_Seq[1,4]) + (B_Mat[6,5] * u_Seq[1,5]) + (B_Mat[6,6] * u_Seq[1,6]);
    x_Pred[1,7] := (A_Mat[7,1] * x_State[1]) + (A_Mat[7,2] * x_State[2]) + (A_Mat[7,3] * x_State[3]) + (A_Mat[7,4] * x_State[4]) + (A_Mat[7,5] * x_State[5]) + (A_Mat[7,6] * x_State[6]) + (A_Mat[7,7] * x_State[7]) + (A_Mat[7,8] * x_State[8]) + (B_Mat[7,1] * u_Seq[1,1]) + (B_Mat[7,2] * u_Seq[1,2]) + (B_Mat[7,3] * u_Seq[1,3]) + (B_Mat[7,4] * u_Seq[1,4]) + (B_Mat[7,5] * u_Seq[1,5]) + (B_Mat[7,6] * u_Seq[1,6]);
    x_Pred[1,8] := (A_Mat[8,1] * x_State[1]) + (A_Mat[8,2] * x_State[2]) + (A_Mat[8,3] * x_State[3]) + (A_Mat[8,4] * x_State[4]) + (A_Mat[8,5] * x_State[5]) + (A_Mat[8,6] * x_State[6]) + (A_Mat[8,7] * x_State[7]) + (A_Mat[8,8] * x_State[8]) + (B_Mat[8,1] * u_Seq[1,1]) + (B_Mat[8,2] * u_Seq[1,2]) + (B_Mat[8,3] * u_Seq[1,3]) + (B_Mat[8,4] * u_Seq[1,4]) + (B_Mat[8,5] * u_Seq[1,5]) + (B_Mat[8,6] * u_Seq[1,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[1,1] - x_Ref[1,1]) * (x_Pred[1,1] - x_Ref[1,1])) + (Q_Weight[2] * (x_Pred[1,2] - x_Ref[1,2]) * (x_Pred[1,2] - x_Ref[1,2])) + (Q_Weight[3] * (x_Pred[1,3] - x_Ref[1,3]) * (x_Pred[1,3] - x_Ref[1,3])) + (Q_Weight[4] * (x_Pred[1,4] - x_Ref[1,4]) * (x_Pred[1,4] - x_Ref[1,4])) + (Q_Weight[5] * (x_Pred[1,5] - x_Ref[1,5]) * (x_Pred[1,5] - x_Ref[1,5])) + (Q_Weight[6] * (x_Pred[1,6] - x_Ref[1,6]) * (x_Pred[1,6] - x_Ref[1,6])) + (Q_Weight[7] * (x_Pred[1,7] - x_Ref[1,7]) * (x_Pred[1,7] - x_Ref[1,7])) + (Q_Weight[8] * (x_Pred[1,8] - x_Ref[1,8]) * (x_Pred[1,8] - x_Ref[1,8]))
                 + (R_Weight[1] * u_Seq[1,1] * u_Seq[1,1]) + (R_Weight[2] * u_Seq[1,2] * u_Seq[1,2]) + (R_Weight[3] * u_Seq[1,3] * u_Seq[1,3]) + (R_Weight[4] * u_Seq[1,4] * u_Seq[1,4]) + (R_Weight[5] * u_Seq[1,5] * u_Seq[1,5]) + (R_Weight[6] * u_Seq[1,6] * u_Seq[1,6])
                 + (R_SlewWeight[1] * (u_Seq[1,1] - u_Prev[1]) * (u_Seq[1,1] - u_Prev[1])) + (R_SlewWeight[2] * (u_Seq[1,2] - u_Prev[2]) * (u_Seq[1,2] - u_Prev[2])) + (R_SlewWeight[3] * (u_Seq[1,3] - u_Prev[3]) * (u_Seq[1,3] - u_Prev[3])) + (R_SlewWeight[4] * (u_Seq[1,4] - u_Prev[4]) * (u_Seq[1,4] - u_Prev[4])) + (R_SlewWeight[5] * (u_Seq[1,5] - u_Prev[5]) * (u_Seq[1,5] - u_Prev[5])) + (R_SlewWeight[6] * (u_Seq[1,6] - u_Prev[6]) * (u_Seq[1,6] - u_Prev[6]));
    (* Forward State Rollout Step k=2 *)
    x_Pred[2,1] := (A_Mat[1,1] * x_Pred[1,1]) + (A_Mat[1,2] * x_Pred[1,2]) + (A_Mat[1,3] * x_Pred[1,3]) + (A_Mat[1,4] * x_Pred[1,4]) + (A_Mat[1,5] * x_Pred[1,5]) + (A_Mat[1,6] * x_Pred[1,6]) + (A_Mat[1,7] * x_Pred[1,7]) + (A_Mat[1,8] * x_Pred[1,8]) + (B_Mat[1,1] * u_Seq[2,1]) + (B_Mat[1,2] * u_Seq[2,2]) + (B_Mat[1,3] * u_Seq[2,3]) + (B_Mat[1,4] * u_Seq[2,4]) + (B_Mat[1,5] * u_Seq[2,5]) + (B_Mat[1,6] * u_Seq[2,6]);
    x_Pred[2,2] := (A_Mat[2,1] * x_Pred[1,1]) + (A_Mat[2,2] * x_Pred[1,2]) + (A_Mat[2,3] * x_Pred[1,3]) + (A_Mat[2,4] * x_Pred[1,4]) + (A_Mat[2,5] * x_Pred[1,5]) + (A_Mat[2,6] * x_Pred[1,6]) + (A_Mat[2,7] * x_Pred[1,7]) + (A_Mat[2,8] * x_Pred[1,8]) + (B_Mat[2,1] * u_Seq[2,1]) + (B_Mat[2,2] * u_Seq[2,2]) + (B_Mat[2,3] * u_Seq[2,3]) + (B_Mat[2,4] * u_Seq[2,4]) + (B_Mat[2,5] * u_Seq[2,5]) + (B_Mat[2,6] * u_Seq[2,6]);
    x_Pred[2,3] := (A_Mat[3,1] * x_Pred[1,1]) + (A_Mat[3,2] * x_Pred[1,2]) + (A_Mat[3,3] * x_Pred[1,3]) + (A_Mat[3,4] * x_Pred[1,4]) + (A_Mat[3,5] * x_Pred[1,5]) + (A_Mat[3,6] * x_Pred[1,6]) + (A_Mat[3,7] * x_Pred[1,7]) + (A_Mat[3,8] * x_Pred[1,8]) + (B_Mat[3,1] * u_Seq[2,1]) + (B_Mat[3,2] * u_Seq[2,2]) + (B_Mat[3,3] * u_Seq[2,3]) + (B_Mat[3,4] * u_Seq[2,4]) + (B_Mat[3,5] * u_Seq[2,5]) + (B_Mat[3,6] * u_Seq[2,6]);
    x_Pred[2,4] := (A_Mat[4,1] * x_Pred[1,1]) + (A_Mat[4,2] * x_Pred[1,2]) + (A_Mat[4,3] * x_Pred[1,3]) + (A_Mat[4,4] * x_Pred[1,4]) + (A_Mat[4,5] * x_Pred[1,5]) + (A_Mat[4,6] * x_Pred[1,6]) + (A_Mat[4,7] * x_Pred[1,7]) + (A_Mat[4,8] * x_Pred[1,8]) + (B_Mat[4,1] * u_Seq[2,1]) + (B_Mat[4,2] * u_Seq[2,2]) + (B_Mat[4,3] * u_Seq[2,3]) + (B_Mat[4,4] * u_Seq[2,4]) + (B_Mat[4,5] * u_Seq[2,5]) + (B_Mat[4,6] * u_Seq[2,6]);
    x_Pred[2,5] := (A_Mat[5,1] * x_Pred[1,1]) + (A_Mat[5,2] * x_Pred[1,2]) + (A_Mat[5,3] * x_Pred[1,3]) + (A_Mat[5,4] * x_Pred[1,4]) + (A_Mat[5,5] * x_Pred[1,5]) + (A_Mat[5,6] * x_Pred[1,6]) + (A_Mat[5,7] * x_Pred[1,7]) + (A_Mat[5,8] * x_Pred[1,8]) + (B_Mat[5,1] * u_Seq[2,1]) + (B_Mat[5,2] * u_Seq[2,2]) + (B_Mat[5,3] * u_Seq[2,3]) + (B_Mat[5,4] * u_Seq[2,4]) + (B_Mat[5,5] * u_Seq[2,5]) + (B_Mat[5,6] * u_Seq[2,6]);
    x_Pred[2,6] := (A_Mat[6,1] * x_Pred[1,1]) + (A_Mat[6,2] * x_Pred[1,2]) + (A_Mat[6,3] * x_Pred[1,3]) + (A_Mat[6,4] * x_Pred[1,4]) + (A_Mat[6,5] * x_Pred[1,5]) + (A_Mat[6,6] * x_Pred[1,6]) + (A_Mat[6,7] * x_Pred[1,7]) + (A_Mat[6,8] * x_Pred[1,8]) + (B_Mat[6,1] * u_Seq[2,1]) + (B_Mat[6,2] * u_Seq[2,2]) + (B_Mat[6,3] * u_Seq[2,3]) + (B_Mat[6,4] * u_Seq[2,4]) + (B_Mat[6,5] * u_Seq[2,5]) + (B_Mat[6,6] * u_Seq[2,6]);
    x_Pred[2,7] := (A_Mat[7,1] * x_Pred[1,1]) + (A_Mat[7,2] * x_Pred[1,2]) + (A_Mat[7,3] * x_Pred[1,3]) + (A_Mat[7,4] * x_Pred[1,4]) + (A_Mat[7,5] * x_Pred[1,5]) + (A_Mat[7,6] * x_Pred[1,6]) + (A_Mat[7,7] * x_Pred[1,7]) + (A_Mat[7,8] * x_Pred[1,8]) + (B_Mat[7,1] * u_Seq[2,1]) + (B_Mat[7,2] * u_Seq[2,2]) + (B_Mat[7,3] * u_Seq[2,3]) + (B_Mat[7,4] * u_Seq[2,4]) + (B_Mat[7,5] * u_Seq[2,5]) + (B_Mat[7,6] * u_Seq[2,6]);
    x_Pred[2,8] := (A_Mat[8,1] * x_Pred[1,1]) + (A_Mat[8,2] * x_Pred[1,2]) + (A_Mat[8,3] * x_Pred[1,3]) + (A_Mat[8,4] * x_Pred[1,4]) + (A_Mat[8,5] * x_Pred[1,5]) + (A_Mat[8,6] * x_Pred[1,6]) + (A_Mat[8,7] * x_Pred[1,7]) + (A_Mat[8,8] * x_Pred[1,8]) + (B_Mat[8,1] * u_Seq[2,1]) + (B_Mat[8,2] * u_Seq[2,2]) + (B_Mat[8,3] * u_Seq[2,3]) + (B_Mat[8,4] * u_Seq[2,4]) + (B_Mat[8,5] * u_Seq[2,5]) + (B_Mat[8,6] * u_Seq[2,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[2,1] - x_Ref[2,1]) * (x_Pred[2,1] - x_Ref[2,1])) + (Q_Weight[2] * (x_Pred[2,2] - x_Ref[2,2]) * (x_Pred[2,2] - x_Ref[2,2])) + (Q_Weight[3] * (x_Pred[2,3] - x_Ref[2,3]) * (x_Pred[2,3] - x_Ref[2,3])) + (Q_Weight[4] * (x_Pred[2,4] - x_Ref[2,4]) * (x_Pred[2,4] - x_Ref[2,4])) + (Q_Weight[5] * (x_Pred[2,5] - x_Ref[2,5]) * (x_Pred[2,5] - x_Ref[2,5])) + (Q_Weight[6] * (x_Pred[2,6] - x_Ref[2,6]) * (x_Pred[2,6] - x_Ref[2,6])) + (Q_Weight[7] * (x_Pred[2,7] - x_Ref[2,7]) * (x_Pred[2,7] - x_Ref[2,7])) + (Q_Weight[8] * (x_Pred[2,8] - x_Ref[2,8]) * (x_Pred[2,8] - x_Ref[2,8]))
                 + (R_Weight[1] * u_Seq[2,1] * u_Seq[2,1]) + (R_Weight[2] * u_Seq[2,2] * u_Seq[2,2]) + (R_Weight[3] * u_Seq[2,3] * u_Seq[2,3]) + (R_Weight[4] * u_Seq[2,4] * u_Seq[2,4]) + (R_Weight[5] * u_Seq[2,5] * u_Seq[2,5]) + (R_Weight[6] * u_Seq[2,6] * u_Seq[2,6])
                 + (R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1]) * (u_Seq[2,1] - u_Seq[1,1])) + (R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2]) * (u_Seq[2,2] - u_Seq[1,2])) + (R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3]) * (u_Seq[2,3] - u_Seq[1,3])) + (R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4]) * (u_Seq[2,4] - u_Seq[1,4])) + (R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5]) * (u_Seq[2,5] - u_Seq[1,5])) + (R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6]) * (u_Seq[2,6] - u_Seq[1,6]));
    (* Forward State Rollout Step k=3 *)
    x_Pred[3,1] := (A_Mat[1,1] * x_Pred[2,1]) + (A_Mat[1,2] * x_Pred[2,2]) + (A_Mat[1,3] * x_Pred[2,3]) + (A_Mat[1,4] * x_Pred[2,4]) + (A_Mat[1,5] * x_Pred[2,5]) + (A_Mat[1,6] * x_Pred[2,6]) + (A_Mat[1,7] * x_Pred[2,7]) + (A_Mat[1,8] * x_Pred[2,8]) + (B_Mat[1,1] * u_Seq[3,1]) + (B_Mat[1,2] * u_Seq[3,2]) + (B_Mat[1,3] * u_Seq[3,3]) + (B_Mat[1,4] * u_Seq[3,4]) + (B_Mat[1,5] * u_Seq[3,5]) + (B_Mat[1,6] * u_Seq[3,6]);
    x_Pred[3,2] := (A_Mat[2,1] * x_Pred[2,1]) + (A_Mat[2,2] * x_Pred[2,2]) + (A_Mat[2,3] * x_Pred[2,3]) + (A_Mat[2,4] * x_Pred[2,4]) + (A_Mat[2,5] * x_Pred[2,5]) + (A_Mat[2,6] * x_Pred[2,6]) + (A_Mat[2,7] * x_Pred[2,7]) + (A_Mat[2,8] * x_Pred[2,8]) + (B_Mat[2,1] * u_Seq[3,1]) + (B_Mat[2,2] * u_Seq[3,2]) + (B_Mat[2,3] * u_Seq[3,3]) + (B_Mat[2,4] * u_Seq[3,4]) + (B_Mat[2,5] * u_Seq[3,5]) + (B_Mat[2,6] * u_Seq[3,6]);
    x_Pred[3,3] := (A_Mat[3,1] * x_Pred[2,1]) + (A_Mat[3,2] * x_Pred[2,2]) + (A_Mat[3,3] * x_Pred[2,3]) + (A_Mat[3,4] * x_Pred[2,4]) + (A_Mat[3,5] * x_Pred[2,5]) + (A_Mat[3,6] * x_Pred[2,6]) + (A_Mat[3,7] * x_Pred[2,7]) + (A_Mat[3,8] * x_Pred[2,8]) + (B_Mat[3,1] * u_Seq[3,1]) + (B_Mat[3,2] * u_Seq[3,2]) + (B_Mat[3,3] * u_Seq[3,3]) + (B_Mat[3,4] * u_Seq[3,4]) + (B_Mat[3,5] * u_Seq[3,5]) + (B_Mat[3,6] * u_Seq[3,6]);
    x_Pred[3,4] := (A_Mat[4,1] * x_Pred[2,1]) + (A_Mat[4,2] * x_Pred[2,2]) + (A_Mat[4,3] * x_Pred[2,3]) + (A_Mat[4,4] * x_Pred[2,4]) + (A_Mat[4,5] * x_Pred[2,5]) + (A_Mat[4,6] * x_Pred[2,6]) + (A_Mat[4,7] * x_Pred[2,7]) + (A_Mat[4,8] * x_Pred[2,8]) + (B_Mat[4,1] * u_Seq[3,1]) + (B_Mat[4,2] * u_Seq[3,2]) + (B_Mat[4,3] * u_Seq[3,3]) + (B_Mat[4,4] * u_Seq[3,4]) + (B_Mat[4,5] * u_Seq[3,5]) + (B_Mat[4,6] * u_Seq[3,6]);
    x_Pred[3,5] := (A_Mat[5,1] * x_Pred[2,1]) + (A_Mat[5,2] * x_Pred[2,2]) + (A_Mat[5,3] * x_Pred[2,3]) + (A_Mat[5,4] * x_Pred[2,4]) + (A_Mat[5,5] * x_Pred[2,5]) + (A_Mat[5,6] * x_Pred[2,6]) + (A_Mat[5,7] * x_Pred[2,7]) + (A_Mat[5,8] * x_Pred[2,8]) + (B_Mat[5,1] * u_Seq[3,1]) + (B_Mat[5,2] * u_Seq[3,2]) + (B_Mat[5,3] * u_Seq[3,3]) + (B_Mat[5,4] * u_Seq[3,4]) + (B_Mat[5,5] * u_Seq[3,5]) + (B_Mat[5,6] * u_Seq[3,6]);
    x_Pred[3,6] := (A_Mat[6,1] * x_Pred[2,1]) + (A_Mat[6,2] * x_Pred[2,2]) + (A_Mat[6,3] * x_Pred[2,3]) + (A_Mat[6,4] * x_Pred[2,4]) + (A_Mat[6,5] * x_Pred[2,5]) + (A_Mat[6,6] * x_Pred[2,6]) + (A_Mat[6,7] * x_Pred[2,7]) + (A_Mat[6,8] * x_Pred[2,8]) + (B_Mat[6,1] * u_Seq[3,1]) + (B_Mat[6,2] * u_Seq[3,2]) + (B_Mat[6,3] * u_Seq[3,3]) + (B_Mat[6,4] * u_Seq[3,4]) + (B_Mat[6,5] * u_Seq[3,5]) + (B_Mat[6,6] * u_Seq[3,6]);
    x_Pred[3,7] := (A_Mat[7,1] * x_Pred[2,1]) + (A_Mat[7,2] * x_Pred[2,2]) + (A_Mat[7,3] * x_Pred[2,3]) + (A_Mat[7,4] * x_Pred[2,4]) + (A_Mat[7,5] * x_Pred[2,5]) + (A_Mat[7,6] * x_Pred[2,6]) + (A_Mat[7,7] * x_Pred[2,7]) + (A_Mat[7,8] * x_Pred[2,8]) + (B_Mat[7,1] * u_Seq[3,1]) + (B_Mat[7,2] * u_Seq[3,2]) + (B_Mat[7,3] * u_Seq[3,3]) + (B_Mat[7,4] * u_Seq[3,4]) + (B_Mat[7,5] * u_Seq[3,5]) + (B_Mat[7,6] * u_Seq[3,6]);
    x_Pred[3,8] := (A_Mat[8,1] * x_Pred[2,1]) + (A_Mat[8,2] * x_Pred[2,2]) + (A_Mat[8,3] * x_Pred[2,3]) + (A_Mat[8,4] * x_Pred[2,4]) + (A_Mat[8,5] * x_Pred[2,5]) + (A_Mat[8,6] * x_Pred[2,6]) + (A_Mat[8,7] * x_Pred[2,7]) + (A_Mat[8,8] * x_Pred[2,8]) + (B_Mat[8,1] * u_Seq[3,1]) + (B_Mat[8,2] * u_Seq[3,2]) + (B_Mat[8,3] * u_Seq[3,3]) + (B_Mat[8,4] * u_Seq[3,4]) + (B_Mat[8,5] * u_Seq[3,5]) + (B_Mat[8,6] * u_Seq[3,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[3,1] - x_Ref[3,1]) * (x_Pred[3,1] - x_Ref[3,1])) + (Q_Weight[2] * (x_Pred[3,2] - x_Ref[3,2]) * (x_Pred[3,2] - x_Ref[3,2])) + (Q_Weight[3] * (x_Pred[3,3] - x_Ref[3,3]) * (x_Pred[3,3] - x_Ref[3,3])) + (Q_Weight[4] * (x_Pred[3,4] - x_Ref[3,4]) * (x_Pred[3,4] - x_Ref[3,4])) + (Q_Weight[5] * (x_Pred[3,5] - x_Ref[3,5]) * (x_Pred[3,5] - x_Ref[3,5])) + (Q_Weight[6] * (x_Pred[3,6] - x_Ref[3,6]) * (x_Pred[3,6] - x_Ref[3,6])) + (Q_Weight[7] * (x_Pred[3,7] - x_Ref[3,7]) * (x_Pred[3,7] - x_Ref[3,7])) + (Q_Weight[8] * (x_Pred[3,8] - x_Ref[3,8]) * (x_Pred[3,8] - x_Ref[3,8]))
                 + (R_Weight[1] * u_Seq[3,1] * u_Seq[3,1]) + (R_Weight[2] * u_Seq[3,2] * u_Seq[3,2]) + (R_Weight[3] * u_Seq[3,3] * u_Seq[3,3]) + (R_Weight[4] * u_Seq[3,4] * u_Seq[3,4]) + (R_Weight[5] * u_Seq[3,5] * u_Seq[3,5]) + (R_Weight[6] * u_Seq[3,6] * u_Seq[3,6])
                 + (R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1]) * (u_Seq[3,1] - u_Seq[2,1])) + (R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2]) * (u_Seq[3,2] - u_Seq[2,2])) + (R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3]) * (u_Seq[3,3] - u_Seq[2,3])) + (R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4]) * (u_Seq[3,4] - u_Seq[2,4])) + (R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5]) * (u_Seq[3,5] - u_Seq[2,5])) + (R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6]) * (u_Seq[3,6] - u_Seq[2,6]));
    (* Forward State Rollout Step k=4 *)
    x_Pred[4,1] := (A_Mat[1,1] * x_Pred[3,1]) + (A_Mat[1,2] * x_Pred[3,2]) + (A_Mat[1,3] * x_Pred[3,3]) + (A_Mat[1,4] * x_Pred[3,4]) + (A_Mat[1,5] * x_Pred[3,5]) + (A_Mat[1,6] * x_Pred[3,6]) + (A_Mat[1,7] * x_Pred[3,7]) + (A_Mat[1,8] * x_Pred[3,8]) + (B_Mat[1,1] * u_Seq[4,1]) + (B_Mat[1,2] * u_Seq[4,2]) + (B_Mat[1,3] * u_Seq[4,3]) + (B_Mat[1,4] * u_Seq[4,4]) + (B_Mat[1,5] * u_Seq[4,5]) + (B_Mat[1,6] * u_Seq[4,6]);
    x_Pred[4,2] := (A_Mat[2,1] * x_Pred[3,1]) + (A_Mat[2,2] * x_Pred[3,2]) + (A_Mat[2,3] * x_Pred[3,3]) + (A_Mat[2,4] * x_Pred[3,4]) + (A_Mat[2,5] * x_Pred[3,5]) + (A_Mat[2,6] * x_Pred[3,6]) + (A_Mat[2,7] * x_Pred[3,7]) + (A_Mat[2,8] * x_Pred[3,8]) + (B_Mat[2,1] * u_Seq[4,1]) + (B_Mat[2,2] * u_Seq[4,2]) + (B_Mat[2,3] * u_Seq[4,3]) + (B_Mat[2,4] * u_Seq[4,4]) + (B_Mat[2,5] * u_Seq[4,5]) + (B_Mat[2,6] * u_Seq[4,6]);
    x_Pred[4,3] := (A_Mat[3,1] * x_Pred[3,1]) + (A_Mat[3,2] * x_Pred[3,2]) + (A_Mat[3,3] * x_Pred[3,3]) + (A_Mat[3,4] * x_Pred[3,4]) + (A_Mat[3,5] * x_Pred[3,5]) + (A_Mat[3,6] * x_Pred[3,6]) + (A_Mat[3,7] * x_Pred[3,7]) + (A_Mat[3,8] * x_Pred[3,8]) + (B_Mat[3,1] * u_Seq[4,1]) + (B_Mat[3,2] * u_Seq[4,2]) + (B_Mat[3,3] * u_Seq[4,3]) + (B_Mat[3,4] * u_Seq[4,4]) + (B_Mat[3,5] * u_Seq[4,5]) + (B_Mat[3,6] * u_Seq[4,6]);
    x_Pred[4,4] := (A_Mat[4,1] * x_Pred[3,1]) + (A_Mat[4,2] * x_Pred[3,2]) + (A_Mat[4,3] * x_Pred[3,3]) + (A_Mat[4,4] * x_Pred[3,4]) + (A_Mat[4,5] * x_Pred[3,5]) + (A_Mat[4,6] * x_Pred[3,6]) + (A_Mat[4,7] * x_Pred[3,7]) + (A_Mat[4,8] * x_Pred[3,8]) + (B_Mat[4,1] * u_Seq[4,1]) + (B_Mat[4,2] * u_Seq[4,2]) + (B_Mat[4,3] * u_Seq[4,3]) + (B_Mat[4,4] * u_Seq[4,4]) + (B_Mat[4,5] * u_Seq[4,5]) + (B_Mat[4,6] * u_Seq[4,6]);
    x_Pred[4,5] := (A_Mat[5,1] * x_Pred[3,1]) + (A_Mat[5,2] * x_Pred[3,2]) + (A_Mat[5,3] * x_Pred[3,3]) + (A_Mat[5,4] * x_Pred[3,4]) + (A_Mat[5,5] * x_Pred[3,5]) + (A_Mat[5,6] * x_Pred[3,6]) + (A_Mat[5,7] * x_Pred[3,7]) + (A_Mat[5,8] * x_Pred[3,8]) + (B_Mat[5,1] * u_Seq[4,1]) + (B_Mat[5,2] * u_Seq[4,2]) + (B_Mat[5,3] * u_Seq[4,3]) + (B_Mat[5,4] * u_Seq[4,4]) + (B_Mat[5,5] * u_Seq[4,5]) + (B_Mat[5,6] * u_Seq[4,6]);
    x_Pred[4,6] := (A_Mat[6,1] * x_Pred[3,1]) + (A_Mat[6,2] * x_Pred[3,2]) + (A_Mat[6,3] * x_Pred[3,3]) + (A_Mat[6,4] * x_Pred[3,4]) + (A_Mat[6,5] * x_Pred[3,5]) + (A_Mat[6,6] * x_Pred[3,6]) + (A_Mat[6,7] * x_Pred[3,7]) + (A_Mat[6,8] * x_Pred[3,8]) + (B_Mat[6,1] * u_Seq[4,1]) + (B_Mat[6,2] * u_Seq[4,2]) + (B_Mat[6,3] * u_Seq[4,3]) + (B_Mat[6,4] * u_Seq[4,4]) + (B_Mat[6,5] * u_Seq[4,5]) + (B_Mat[6,6] * u_Seq[4,6]);
    x_Pred[4,7] := (A_Mat[7,1] * x_Pred[3,1]) + (A_Mat[7,2] * x_Pred[3,2]) + (A_Mat[7,3] * x_Pred[3,3]) + (A_Mat[7,4] * x_Pred[3,4]) + (A_Mat[7,5] * x_Pred[3,5]) + (A_Mat[7,6] * x_Pred[3,6]) + (A_Mat[7,7] * x_Pred[3,7]) + (A_Mat[7,8] * x_Pred[3,8]) + (B_Mat[7,1] * u_Seq[4,1]) + (B_Mat[7,2] * u_Seq[4,2]) + (B_Mat[7,3] * u_Seq[4,3]) + (B_Mat[7,4] * u_Seq[4,4]) + (B_Mat[7,5] * u_Seq[4,5]) + (B_Mat[7,6] * u_Seq[4,6]);
    x_Pred[4,8] := (A_Mat[8,1] * x_Pred[3,1]) + (A_Mat[8,2] * x_Pred[3,2]) + (A_Mat[8,3] * x_Pred[3,3]) + (A_Mat[8,4] * x_Pred[3,4]) + (A_Mat[8,5] * x_Pred[3,5]) + (A_Mat[8,6] * x_Pred[3,6]) + (A_Mat[8,7] * x_Pred[3,7]) + (A_Mat[8,8] * x_Pred[3,8]) + (B_Mat[8,1] * u_Seq[4,1]) + (B_Mat[8,2] * u_Seq[4,2]) + (B_Mat[8,3] * u_Seq[4,3]) + (B_Mat[8,4] * u_Seq[4,4]) + (B_Mat[8,5] * u_Seq[4,5]) + (B_Mat[8,6] * u_Seq[4,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[4,1] - x_Ref[4,1]) * (x_Pred[4,1] - x_Ref[4,1])) + (Q_Weight[2] * (x_Pred[4,2] - x_Ref[4,2]) * (x_Pred[4,2] - x_Ref[4,2])) + (Q_Weight[3] * (x_Pred[4,3] - x_Ref[4,3]) * (x_Pred[4,3] - x_Ref[4,3])) + (Q_Weight[4] * (x_Pred[4,4] - x_Ref[4,4]) * (x_Pred[4,4] - x_Ref[4,4])) + (Q_Weight[5] * (x_Pred[4,5] - x_Ref[4,5]) * (x_Pred[4,5] - x_Ref[4,5])) + (Q_Weight[6] * (x_Pred[4,6] - x_Ref[4,6]) * (x_Pred[4,6] - x_Ref[4,6])) + (Q_Weight[7] * (x_Pred[4,7] - x_Ref[4,7]) * (x_Pred[4,7] - x_Ref[4,7])) + (Q_Weight[8] * (x_Pred[4,8] - x_Ref[4,8]) * (x_Pred[4,8] - x_Ref[4,8]))
                 + (R_Weight[1] * u_Seq[4,1] * u_Seq[4,1]) + (R_Weight[2] * u_Seq[4,2] * u_Seq[4,2]) + (R_Weight[3] * u_Seq[4,3] * u_Seq[4,3]) + (R_Weight[4] * u_Seq[4,4] * u_Seq[4,4]) + (R_Weight[5] * u_Seq[4,5] * u_Seq[4,5]) + (R_Weight[6] * u_Seq[4,6] * u_Seq[4,6])
                 + (R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1]) * (u_Seq[4,1] - u_Seq[3,1])) + (R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2]) * (u_Seq[4,2] - u_Seq[3,2])) + (R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3]) * (u_Seq[4,3] - u_Seq[3,3])) + (R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4]) * (u_Seq[4,4] - u_Seq[3,4])) + (R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5]) * (u_Seq[4,5] - u_Seq[3,5])) + (R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6]) * (u_Seq[4,6] - u_Seq[3,6]));
    (* Forward State Rollout Step k=5 *)
    x_Pred[5,1] := (A_Mat[1,1] * x_Pred[4,1]) + (A_Mat[1,2] * x_Pred[4,2]) + (A_Mat[1,3] * x_Pred[4,3]) + (A_Mat[1,4] * x_Pred[4,4]) + (A_Mat[1,5] * x_Pred[4,5]) + (A_Mat[1,6] * x_Pred[4,6]) + (A_Mat[1,7] * x_Pred[4,7]) + (A_Mat[1,8] * x_Pred[4,8]) + (B_Mat[1,1] * u_Seq[5,1]) + (B_Mat[1,2] * u_Seq[5,2]) + (B_Mat[1,3] * u_Seq[5,3]) + (B_Mat[1,4] * u_Seq[5,4]) + (B_Mat[1,5] * u_Seq[5,5]) + (B_Mat[1,6] * u_Seq[5,6]);
    x_Pred[5,2] := (A_Mat[2,1] * x_Pred[4,1]) + (A_Mat[2,2] * x_Pred[4,2]) + (A_Mat[2,3] * x_Pred[4,3]) + (A_Mat[2,4] * x_Pred[4,4]) + (A_Mat[2,5] * x_Pred[4,5]) + (A_Mat[2,6] * x_Pred[4,6]) + (A_Mat[2,7] * x_Pred[4,7]) + (A_Mat[2,8] * x_Pred[4,8]) + (B_Mat[2,1] * u_Seq[5,1]) + (B_Mat[2,2] * u_Seq[5,2]) + (B_Mat[2,3] * u_Seq[5,3]) + (B_Mat[2,4] * u_Seq[5,4]) + (B_Mat[2,5] * u_Seq[5,5]) + (B_Mat[2,6] * u_Seq[5,6]);
    x_Pred[5,3] := (A_Mat[3,1] * x_Pred[4,1]) + (A_Mat[3,2] * x_Pred[4,2]) + (A_Mat[3,3] * x_Pred[4,3]) + (A_Mat[3,4] * x_Pred[4,4]) + (A_Mat[3,5] * x_Pred[4,5]) + (A_Mat[3,6] * x_Pred[4,6]) + (A_Mat[3,7] * x_Pred[4,7]) + (A_Mat[3,8] * x_Pred[4,8]) + (B_Mat[3,1] * u_Seq[5,1]) + (B_Mat[3,2] * u_Seq[5,2]) + (B_Mat[3,3] * u_Seq[5,3]) + (B_Mat[3,4] * u_Seq[5,4]) + (B_Mat[3,5] * u_Seq[5,5]) + (B_Mat[3,6] * u_Seq[5,6]);
    x_Pred[5,4] := (A_Mat[4,1] * x_Pred[4,1]) + (A_Mat[4,2] * x_Pred[4,2]) + (A_Mat[4,3] * x_Pred[4,3]) + (A_Mat[4,4] * x_Pred[4,4]) + (A_Mat[4,5] * x_Pred[4,5]) + (A_Mat[4,6] * x_Pred[4,6]) + (A_Mat[4,7] * x_Pred[4,7]) + (A_Mat[4,8] * x_Pred[4,8]) + (B_Mat[4,1] * u_Seq[5,1]) + (B_Mat[4,2] * u_Seq[5,2]) + (B_Mat[4,3] * u_Seq[5,3]) + (B_Mat[4,4] * u_Seq[5,4]) + (B_Mat[4,5] * u_Seq[5,5]) + (B_Mat[4,6] * u_Seq[5,6]);
    x_Pred[5,5] := (A_Mat[5,1] * x_Pred[4,1]) + (A_Mat[5,2] * x_Pred[4,2]) + (A_Mat[5,3] * x_Pred[4,3]) + (A_Mat[5,4] * x_Pred[4,4]) + (A_Mat[5,5] * x_Pred[4,5]) + (A_Mat[5,6] * x_Pred[4,6]) + (A_Mat[5,7] * x_Pred[4,7]) + (A_Mat[5,8] * x_Pred[4,8]) + (B_Mat[5,1] * u_Seq[5,1]) + (B_Mat[5,2] * u_Seq[5,2]) + (B_Mat[5,3] * u_Seq[5,3]) + (B_Mat[5,4] * u_Seq[5,4]) + (B_Mat[5,5] * u_Seq[5,5]) + (B_Mat[5,6] * u_Seq[5,6]);
    x_Pred[5,6] := (A_Mat[6,1] * x_Pred[4,1]) + (A_Mat[6,2] * x_Pred[4,2]) + (A_Mat[6,3] * x_Pred[4,3]) + (A_Mat[6,4] * x_Pred[4,4]) + (A_Mat[6,5] * x_Pred[4,5]) + (A_Mat[6,6] * x_Pred[4,6]) + (A_Mat[6,7] * x_Pred[4,7]) + (A_Mat[6,8] * x_Pred[4,8]) + (B_Mat[6,1] * u_Seq[5,1]) + (B_Mat[6,2] * u_Seq[5,2]) + (B_Mat[6,3] * u_Seq[5,3]) + (B_Mat[6,4] * u_Seq[5,4]) + (B_Mat[6,5] * u_Seq[5,5]) + (B_Mat[6,6] * u_Seq[5,6]);
    x_Pred[5,7] := (A_Mat[7,1] * x_Pred[4,1]) + (A_Mat[7,2] * x_Pred[4,2]) + (A_Mat[7,3] * x_Pred[4,3]) + (A_Mat[7,4] * x_Pred[4,4]) + (A_Mat[7,5] * x_Pred[4,5]) + (A_Mat[7,6] * x_Pred[4,6]) + (A_Mat[7,7] * x_Pred[4,7]) + (A_Mat[7,8] * x_Pred[4,8]) + (B_Mat[7,1] * u_Seq[5,1]) + (B_Mat[7,2] * u_Seq[5,2]) + (B_Mat[7,3] * u_Seq[5,3]) + (B_Mat[7,4] * u_Seq[5,4]) + (B_Mat[7,5] * u_Seq[5,5]) + (B_Mat[7,6] * u_Seq[5,6]);
    x_Pred[5,8] := (A_Mat[8,1] * x_Pred[4,1]) + (A_Mat[8,2] * x_Pred[4,2]) + (A_Mat[8,3] * x_Pred[4,3]) + (A_Mat[8,4] * x_Pred[4,4]) + (A_Mat[8,5] * x_Pred[4,5]) + (A_Mat[8,6] * x_Pred[4,6]) + (A_Mat[8,7] * x_Pred[4,7]) + (A_Mat[8,8] * x_Pred[4,8]) + (B_Mat[8,1] * u_Seq[5,1]) + (B_Mat[8,2] * u_Seq[5,2]) + (B_Mat[8,3] * u_Seq[5,3]) + (B_Mat[8,4] * u_Seq[5,4]) + (B_Mat[8,5] * u_Seq[5,5]) + (B_Mat[8,6] * u_Seq[5,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[5,1] - x_Ref[5,1]) * (x_Pred[5,1] - x_Ref[5,1])) + (Q_Weight[2] * (x_Pred[5,2] - x_Ref[5,2]) * (x_Pred[5,2] - x_Ref[5,2])) + (Q_Weight[3] * (x_Pred[5,3] - x_Ref[5,3]) * (x_Pred[5,3] - x_Ref[5,3])) + (Q_Weight[4] * (x_Pred[5,4] - x_Ref[5,4]) * (x_Pred[5,4] - x_Ref[5,4])) + (Q_Weight[5] * (x_Pred[5,5] - x_Ref[5,5]) * (x_Pred[5,5] - x_Ref[5,5])) + (Q_Weight[6] * (x_Pred[5,6] - x_Ref[5,6]) * (x_Pred[5,6] - x_Ref[5,6])) + (Q_Weight[7] * (x_Pred[5,7] - x_Ref[5,7]) * (x_Pred[5,7] - x_Ref[5,7])) + (Q_Weight[8] * (x_Pred[5,8] - x_Ref[5,8]) * (x_Pred[5,8] - x_Ref[5,8]))
                 + (R_Weight[1] * u_Seq[5,1] * u_Seq[5,1]) + (R_Weight[2] * u_Seq[5,2] * u_Seq[5,2]) + (R_Weight[3] * u_Seq[5,3] * u_Seq[5,3]) + (R_Weight[4] * u_Seq[5,4] * u_Seq[5,4]) + (R_Weight[5] * u_Seq[5,5] * u_Seq[5,5]) + (R_Weight[6] * u_Seq[5,6] * u_Seq[5,6])
                 + (R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1]) * (u_Seq[5,1] - u_Seq[4,1])) + (R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2]) * (u_Seq[5,2] - u_Seq[4,2])) + (R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3]) * (u_Seq[5,3] - u_Seq[4,3])) + (R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4]) * (u_Seq[5,4] - u_Seq[4,4])) + (R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5]) * (u_Seq[5,5] - u_Seq[4,5])) + (R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6]) * (u_Seq[5,6] - u_Seq[4,6]));
    (* Forward State Rollout Step k=6 *)
    x_Pred[6,1] := (A_Mat[1,1] * x_Pred[5,1]) + (A_Mat[1,2] * x_Pred[5,2]) + (A_Mat[1,3] * x_Pred[5,3]) + (A_Mat[1,4] * x_Pred[5,4]) + (A_Mat[1,5] * x_Pred[5,5]) + (A_Mat[1,6] * x_Pred[5,6]) + (A_Mat[1,7] * x_Pred[5,7]) + (A_Mat[1,8] * x_Pred[5,8]) + (B_Mat[1,1] * u_Seq[6,1]) + (B_Mat[1,2] * u_Seq[6,2]) + (B_Mat[1,3] * u_Seq[6,3]) + (B_Mat[1,4] * u_Seq[6,4]) + (B_Mat[1,5] * u_Seq[6,5]) + (B_Mat[1,6] * u_Seq[6,6]);
    x_Pred[6,2] := (A_Mat[2,1] * x_Pred[5,1]) + (A_Mat[2,2] * x_Pred[5,2]) + (A_Mat[2,3] * x_Pred[5,3]) + (A_Mat[2,4] * x_Pred[5,4]) + (A_Mat[2,5] * x_Pred[5,5]) + (A_Mat[2,6] * x_Pred[5,6]) + (A_Mat[2,7] * x_Pred[5,7]) + (A_Mat[2,8] * x_Pred[5,8]) + (B_Mat[2,1] * u_Seq[6,1]) + (B_Mat[2,2] * u_Seq[6,2]) + (B_Mat[2,3] * u_Seq[6,3]) + (B_Mat[2,4] * u_Seq[6,4]) + (B_Mat[2,5] * u_Seq[6,5]) + (B_Mat[2,6] * u_Seq[6,6]);
    x_Pred[6,3] := (A_Mat[3,1] * x_Pred[5,1]) + (A_Mat[3,2] * x_Pred[5,2]) + (A_Mat[3,3] * x_Pred[5,3]) + (A_Mat[3,4] * x_Pred[5,4]) + (A_Mat[3,5] * x_Pred[5,5]) + (A_Mat[3,6] * x_Pred[5,6]) + (A_Mat[3,7] * x_Pred[5,7]) + (A_Mat[3,8] * x_Pred[5,8]) + (B_Mat[3,1] * u_Seq[6,1]) + (B_Mat[3,2] * u_Seq[6,2]) + (B_Mat[3,3] * u_Seq[6,3]) + (B_Mat[3,4] * u_Seq[6,4]) + (B_Mat[3,5] * u_Seq[6,5]) + (B_Mat[3,6] * u_Seq[6,6]);
    x_Pred[6,4] := (A_Mat[4,1] * x_Pred[5,1]) + (A_Mat[4,2] * x_Pred[5,2]) + (A_Mat[4,3] * x_Pred[5,3]) + (A_Mat[4,4] * x_Pred[5,4]) + (A_Mat[4,5] * x_Pred[5,5]) + (A_Mat[4,6] * x_Pred[5,6]) + (A_Mat[4,7] * x_Pred[5,7]) + (A_Mat[4,8] * x_Pred[5,8]) + (B_Mat[4,1] * u_Seq[6,1]) + (B_Mat[4,2] * u_Seq[6,2]) + (B_Mat[4,3] * u_Seq[6,3]) + (B_Mat[4,4] * u_Seq[6,4]) + (B_Mat[4,5] * u_Seq[6,5]) + (B_Mat[4,6] * u_Seq[6,6]);
    x_Pred[6,5] := (A_Mat[5,1] * x_Pred[5,1]) + (A_Mat[5,2] * x_Pred[5,2]) + (A_Mat[5,3] * x_Pred[5,3]) + (A_Mat[5,4] * x_Pred[5,4]) + (A_Mat[5,5] * x_Pred[5,5]) + (A_Mat[5,6] * x_Pred[5,6]) + (A_Mat[5,7] * x_Pred[5,7]) + (A_Mat[5,8] * x_Pred[5,8]) + (B_Mat[5,1] * u_Seq[6,1]) + (B_Mat[5,2] * u_Seq[6,2]) + (B_Mat[5,3] * u_Seq[6,3]) + (B_Mat[5,4] * u_Seq[6,4]) + (B_Mat[5,5] * u_Seq[6,5]) + (B_Mat[5,6] * u_Seq[6,6]);
    x_Pred[6,6] := (A_Mat[6,1] * x_Pred[5,1]) + (A_Mat[6,2] * x_Pred[5,2]) + (A_Mat[6,3] * x_Pred[5,3]) + (A_Mat[6,4] * x_Pred[5,4]) + (A_Mat[6,5] * x_Pred[5,5]) + (A_Mat[6,6] * x_Pred[5,6]) + (A_Mat[6,7] * x_Pred[5,7]) + (A_Mat[6,8] * x_Pred[5,8]) + (B_Mat[6,1] * u_Seq[6,1]) + (B_Mat[6,2] * u_Seq[6,2]) + (B_Mat[6,3] * u_Seq[6,3]) + (B_Mat[6,4] * u_Seq[6,4]) + (B_Mat[6,5] * u_Seq[6,5]) + (B_Mat[6,6] * u_Seq[6,6]);
    x_Pred[6,7] := (A_Mat[7,1] * x_Pred[5,1]) + (A_Mat[7,2] * x_Pred[5,2]) + (A_Mat[7,3] * x_Pred[5,3]) + (A_Mat[7,4] * x_Pred[5,4]) + (A_Mat[7,5] * x_Pred[5,5]) + (A_Mat[7,6] * x_Pred[5,6]) + (A_Mat[7,7] * x_Pred[5,7]) + (A_Mat[7,8] * x_Pred[5,8]) + (B_Mat[7,1] * u_Seq[6,1]) + (B_Mat[7,2] * u_Seq[6,2]) + (B_Mat[7,3] * u_Seq[6,3]) + (B_Mat[7,4] * u_Seq[6,4]) + (B_Mat[7,5] * u_Seq[6,5]) + (B_Mat[7,6] * u_Seq[6,6]);
    x_Pred[6,8] := (A_Mat[8,1] * x_Pred[5,1]) + (A_Mat[8,2] * x_Pred[5,2]) + (A_Mat[8,3] * x_Pred[5,3]) + (A_Mat[8,4] * x_Pred[5,4]) + (A_Mat[8,5] * x_Pred[5,5]) + (A_Mat[8,6] * x_Pred[5,6]) + (A_Mat[8,7] * x_Pred[5,7]) + (A_Mat[8,8] * x_Pred[5,8]) + (B_Mat[8,1] * u_Seq[6,1]) + (B_Mat[8,2] * u_Seq[6,2]) + (B_Mat[8,3] * u_Seq[6,3]) + (B_Mat[8,4] * u_Seq[6,4]) + (B_Mat[8,5] * u_Seq[6,5]) + (B_Mat[8,6] * u_Seq[6,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[6,1] - x_Ref[6,1]) * (x_Pred[6,1] - x_Ref[6,1])) + (Q_Weight[2] * (x_Pred[6,2] - x_Ref[6,2]) * (x_Pred[6,2] - x_Ref[6,2])) + (Q_Weight[3] * (x_Pred[6,3] - x_Ref[6,3]) * (x_Pred[6,3] - x_Ref[6,3])) + (Q_Weight[4] * (x_Pred[6,4] - x_Ref[6,4]) * (x_Pred[6,4] - x_Ref[6,4])) + (Q_Weight[5] * (x_Pred[6,5] - x_Ref[6,5]) * (x_Pred[6,5] - x_Ref[6,5])) + (Q_Weight[6] * (x_Pred[6,6] - x_Ref[6,6]) * (x_Pred[6,6] - x_Ref[6,6])) + (Q_Weight[7] * (x_Pred[6,7] - x_Ref[6,7]) * (x_Pred[6,7] - x_Ref[6,7])) + (Q_Weight[8] * (x_Pred[6,8] - x_Ref[6,8]) * (x_Pred[6,8] - x_Ref[6,8]))
                 + (R_Weight[1] * u_Seq[6,1] * u_Seq[6,1]) + (R_Weight[2] * u_Seq[6,2] * u_Seq[6,2]) + (R_Weight[3] * u_Seq[6,3] * u_Seq[6,3]) + (R_Weight[4] * u_Seq[6,4] * u_Seq[6,4]) + (R_Weight[5] * u_Seq[6,5] * u_Seq[6,5]) + (R_Weight[6] * u_Seq[6,6] * u_Seq[6,6])
                 + (R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1]) * (u_Seq[6,1] - u_Seq[5,1])) + (R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2]) * (u_Seq[6,2] - u_Seq[5,2])) + (R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3]) * (u_Seq[6,3] - u_Seq[5,3])) + (R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4]) * (u_Seq[6,4] - u_Seq[5,4])) + (R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5]) * (u_Seq[6,5] - u_Seq[5,5])) + (R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6]) * (u_Seq[6,6] - u_Seq[5,6]));
    (* Forward State Rollout Step k=7 *)
    x_Pred[7,1] := (A_Mat[1,1] * x_Pred[6,1]) + (A_Mat[1,2] * x_Pred[6,2]) + (A_Mat[1,3] * x_Pred[6,3]) + (A_Mat[1,4] * x_Pred[6,4]) + (A_Mat[1,5] * x_Pred[6,5]) + (A_Mat[1,6] * x_Pred[6,6]) + (A_Mat[1,7] * x_Pred[6,7]) + (A_Mat[1,8] * x_Pred[6,8]) + (B_Mat[1,1] * u_Seq[7,1]) + (B_Mat[1,2] * u_Seq[7,2]) + (B_Mat[1,3] * u_Seq[7,3]) + (B_Mat[1,4] * u_Seq[7,4]) + (B_Mat[1,5] * u_Seq[7,5]) + (B_Mat[1,6] * u_Seq[7,6]);
    x_Pred[7,2] := (A_Mat[2,1] * x_Pred[6,1]) + (A_Mat[2,2] * x_Pred[6,2]) + (A_Mat[2,3] * x_Pred[6,3]) + (A_Mat[2,4] * x_Pred[6,4]) + (A_Mat[2,5] * x_Pred[6,5]) + (A_Mat[2,6] * x_Pred[6,6]) + (A_Mat[2,7] * x_Pred[6,7]) + (A_Mat[2,8] * x_Pred[6,8]) + (B_Mat[2,1] * u_Seq[7,1]) + (B_Mat[2,2] * u_Seq[7,2]) + (B_Mat[2,3] * u_Seq[7,3]) + (B_Mat[2,4] * u_Seq[7,4]) + (B_Mat[2,5] * u_Seq[7,5]) + (B_Mat[2,6] * u_Seq[7,6]);
    x_Pred[7,3] := (A_Mat[3,1] * x_Pred[6,1]) + (A_Mat[3,2] * x_Pred[6,2]) + (A_Mat[3,3] * x_Pred[6,3]) + (A_Mat[3,4] * x_Pred[6,4]) + (A_Mat[3,5] * x_Pred[6,5]) + (A_Mat[3,6] * x_Pred[6,6]) + (A_Mat[3,7] * x_Pred[6,7]) + (A_Mat[3,8] * x_Pred[6,8]) + (B_Mat[3,1] * u_Seq[7,1]) + (B_Mat[3,2] * u_Seq[7,2]) + (B_Mat[3,3] * u_Seq[7,3]) + (B_Mat[3,4] * u_Seq[7,4]) + (B_Mat[3,5] * u_Seq[7,5]) + (B_Mat[3,6] * u_Seq[7,6]);
    x_Pred[7,4] := (A_Mat[4,1] * x_Pred[6,1]) + (A_Mat[4,2] * x_Pred[6,2]) + (A_Mat[4,3] * x_Pred[6,3]) + (A_Mat[4,4] * x_Pred[6,4]) + (A_Mat[4,5] * x_Pred[6,5]) + (A_Mat[4,6] * x_Pred[6,6]) + (A_Mat[4,7] * x_Pred[6,7]) + (A_Mat[4,8] * x_Pred[6,8]) + (B_Mat[4,1] * u_Seq[7,1]) + (B_Mat[4,2] * u_Seq[7,2]) + (B_Mat[4,3] * u_Seq[7,3]) + (B_Mat[4,4] * u_Seq[7,4]) + (B_Mat[4,5] * u_Seq[7,5]) + (B_Mat[4,6] * u_Seq[7,6]);
    x_Pred[7,5] := (A_Mat[5,1] * x_Pred[6,1]) + (A_Mat[5,2] * x_Pred[6,2]) + (A_Mat[5,3] * x_Pred[6,3]) + (A_Mat[5,4] * x_Pred[6,4]) + (A_Mat[5,5] * x_Pred[6,5]) + (A_Mat[5,6] * x_Pred[6,6]) + (A_Mat[5,7] * x_Pred[6,7]) + (A_Mat[5,8] * x_Pred[6,8]) + (B_Mat[5,1] * u_Seq[7,1]) + (B_Mat[5,2] * u_Seq[7,2]) + (B_Mat[5,3] * u_Seq[7,3]) + (B_Mat[5,4] * u_Seq[7,4]) + (B_Mat[5,5] * u_Seq[7,5]) + (B_Mat[5,6] * u_Seq[7,6]);
    x_Pred[7,6] := (A_Mat[6,1] * x_Pred[6,1]) + (A_Mat[6,2] * x_Pred[6,2]) + (A_Mat[6,3] * x_Pred[6,3]) + (A_Mat[6,4] * x_Pred[6,4]) + (A_Mat[6,5] * x_Pred[6,5]) + (A_Mat[6,6] * x_Pred[6,6]) + (A_Mat[6,7] * x_Pred[6,7]) + (A_Mat[6,8] * x_Pred[6,8]) + (B_Mat[6,1] * u_Seq[7,1]) + (B_Mat[6,2] * u_Seq[7,2]) + (B_Mat[6,3] * u_Seq[7,3]) + (B_Mat[6,4] * u_Seq[7,4]) + (B_Mat[6,5] * u_Seq[7,5]) + (B_Mat[6,6] * u_Seq[7,6]);
    x_Pred[7,7] := (A_Mat[7,1] * x_Pred[6,1]) + (A_Mat[7,2] * x_Pred[6,2]) + (A_Mat[7,3] * x_Pred[6,3]) + (A_Mat[7,4] * x_Pred[6,4]) + (A_Mat[7,5] * x_Pred[6,5]) + (A_Mat[7,6] * x_Pred[6,6]) + (A_Mat[7,7] * x_Pred[6,7]) + (A_Mat[7,8] * x_Pred[6,8]) + (B_Mat[7,1] * u_Seq[7,1]) + (B_Mat[7,2] * u_Seq[7,2]) + (B_Mat[7,3] * u_Seq[7,3]) + (B_Mat[7,4] * u_Seq[7,4]) + (B_Mat[7,5] * u_Seq[7,5]) + (B_Mat[7,6] * u_Seq[7,6]);
    x_Pred[7,8] := (A_Mat[8,1] * x_Pred[6,1]) + (A_Mat[8,2] * x_Pred[6,2]) + (A_Mat[8,3] * x_Pred[6,3]) + (A_Mat[8,4] * x_Pred[6,4]) + (A_Mat[8,5] * x_Pred[6,5]) + (A_Mat[8,6] * x_Pred[6,6]) + (A_Mat[8,7] * x_Pred[6,7]) + (A_Mat[8,8] * x_Pred[6,8]) + (B_Mat[8,1] * u_Seq[7,1]) + (B_Mat[8,2] * u_Seq[7,2]) + (B_Mat[8,3] * u_Seq[7,3]) + (B_Mat[8,4] * u_Seq[7,4]) + (B_Mat[8,5] * u_Seq[7,5]) + (B_Mat[8,6] * u_Seq[7,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[7,1] - x_Ref[7,1]) * (x_Pred[7,1] - x_Ref[7,1])) + (Q_Weight[2] * (x_Pred[7,2] - x_Ref[7,2]) * (x_Pred[7,2] - x_Ref[7,2])) + (Q_Weight[3] * (x_Pred[7,3] - x_Ref[7,3]) * (x_Pred[7,3] - x_Ref[7,3])) + (Q_Weight[4] * (x_Pred[7,4] - x_Ref[7,4]) * (x_Pred[7,4] - x_Ref[7,4])) + (Q_Weight[5] * (x_Pred[7,5] - x_Ref[7,5]) * (x_Pred[7,5] - x_Ref[7,5])) + (Q_Weight[6] * (x_Pred[7,6] - x_Ref[7,6]) * (x_Pred[7,6] - x_Ref[7,6])) + (Q_Weight[7] * (x_Pred[7,7] - x_Ref[7,7]) * (x_Pred[7,7] - x_Ref[7,7])) + (Q_Weight[8] * (x_Pred[7,8] - x_Ref[7,8]) * (x_Pred[7,8] - x_Ref[7,8]))
                 + (R_Weight[1] * u_Seq[7,1] * u_Seq[7,1]) + (R_Weight[2] * u_Seq[7,2] * u_Seq[7,2]) + (R_Weight[3] * u_Seq[7,3] * u_Seq[7,3]) + (R_Weight[4] * u_Seq[7,4] * u_Seq[7,4]) + (R_Weight[5] * u_Seq[7,5] * u_Seq[7,5]) + (R_Weight[6] * u_Seq[7,6] * u_Seq[7,6])
                 + (R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1]) * (u_Seq[7,1] - u_Seq[6,1])) + (R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2]) * (u_Seq[7,2] - u_Seq[6,2])) + (R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3]) * (u_Seq[7,3] - u_Seq[6,3])) + (R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4]) * (u_Seq[7,4] - u_Seq[6,4])) + (R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5]) * (u_Seq[7,5] - u_Seq[6,5])) + (R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6]) * (u_Seq[7,6] - u_Seq[6,6]));
    (* Forward State Rollout Step k=8 *)
    x_Pred[8,1] := (A_Mat[1,1] * x_Pred[7,1]) + (A_Mat[1,2] * x_Pred[7,2]) + (A_Mat[1,3] * x_Pred[7,3]) + (A_Mat[1,4] * x_Pred[7,4]) + (A_Mat[1,5] * x_Pred[7,5]) + (A_Mat[1,6] * x_Pred[7,6]) + (A_Mat[1,7] * x_Pred[7,7]) + (A_Mat[1,8] * x_Pred[7,8]) + (B_Mat[1,1] * u_Seq[8,1]) + (B_Mat[1,2] * u_Seq[8,2]) + (B_Mat[1,3] * u_Seq[8,3]) + (B_Mat[1,4] * u_Seq[8,4]) + (B_Mat[1,5] * u_Seq[8,5]) + (B_Mat[1,6] * u_Seq[8,6]);
    x_Pred[8,2] := (A_Mat[2,1] * x_Pred[7,1]) + (A_Mat[2,2] * x_Pred[7,2]) + (A_Mat[2,3] * x_Pred[7,3]) + (A_Mat[2,4] * x_Pred[7,4]) + (A_Mat[2,5] * x_Pred[7,5]) + (A_Mat[2,6] * x_Pred[7,6]) + (A_Mat[2,7] * x_Pred[7,7]) + (A_Mat[2,8] * x_Pred[7,8]) + (B_Mat[2,1] * u_Seq[8,1]) + (B_Mat[2,2] * u_Seq[8,2]) + (B_Mat[2,3] * u_Seq[8,3]) + (B_Mat[2,4] * u_Seq[8,4]) + (B_Mat[2,5] * u_Seq[8,5]) + (B_Mat[2,6] * u_Seq[8,6]);
    x_Pred[8,3] := (A_Mat[3,1] * x_Pred[7,1]) + (A_Mat[3,2] * x_Pred[7,2]) + (A_Mat[3,3] * x_Pred[7,3]) + (A_Mat[3,4] * x_Pred[7,4]) + (A_Mat[3,5] * x_Pred[7,5]) + (A_Mat[3,6] * x_Pred[7,6]) + (A_Mat[3,7] * x_Pred[7,7]) + (A_Mat[3,8] * x_Pred[7,8]) + (B_Mat[3,1] * u_Seq[8,1]) + (B_Mat[3,2] * u_Seq[8,2]) + (B_Mat[3,3] * u_Seq[8,3]) + (B_Mat[3,4] * u_Seq[8,4]) + (B_Mat[3,5] * u_Seq[8,5]) + (B_Mat[3,6] * u_Seq[8,6]);
    x_Pred[8,4] := (A_Mat[4,1] * x_Pred[7,1]) + (A_Mat[4,2] * x_Pred[7,2]) + (A_Mat[4,3] * x_Pred[7,3]) + (A_Mat[4,4] * x_Pred[7,4]) + (A_Mat[4,5] * x_Pred[7,5]) + (A_Mat[4,6] * x_Pred[7,6]) + (A_Mat[4,7] * x_Pred[7,7]) + (A_Mat[4,8] * x_Pred[7,8]) + (B_Mat[4,1] * u_Seq[8,1]) + (B_Mat[4,2] * u_Seq[8,2]) + (B_Mat[4,3] * u_Seq[8,3]) + (B_Mat[4,4] * u_Seq[8,4]) + (B_Mat[4,5] * u_Seq[8,5]) + (B_Mat[4,6] * u_Seq[8,6]);
    x_Pred[8,5] := (A_Mat[5,1] * x_Pred[7,1]) + (A_Mat[5,2] * x_Pred[7,2]) + (A_Mat[5,3] * x_Pred[7,3]) + (A_Mat[5,4] * x_Pred[7,4]) + (A_Mat[5,5] * x_Pred[7,5]) + (A_Mat[5,6] * x_Pred[7,6]) + (A_Mat[5,7] * x_Pred[7,7]) + (A_Mat[5,8] * x_Pred[7,8]) + (B_Mat[5,1] * u_Seq[8,1]) + (B_Mat[5,2] * u_Seq[8,2]) + (B_Mat[5,3] * u_Seq[8,3]) + (B_Mat[5,4] * u_Seq[8,4]) + (B_Mat[5,5] * u_Seq[8,5]) + (B_Mat[5,6] * u_Seq[8,6]);
    x_Pred[8,6] := (A_Mat[6,1] * x_Pred[7,1]) + (A_Mat[6,2] * x_Pred[7,2]) + (A_Mat[6,3] * x_Pred[7,3]) + (A_Mat[6,4] * x_Pred[7,4]) + (A_Mat[6,5] * x_Pred[7,5]) + (A_Mat[6,6] * x_Pred[7,6]) + (A_Mat[6,7] * x_Pred[7,7]) + (A_Mat[6,8] * x_Pred[7,8]) + (B_Mat[6,1] * u_Seq[8,1]) + (B_Mat[6,2] * u_Seq[8,2]) + (B_Mat[6,3] * u_Seq[8,3]) + (B_Mat[6,4] * u_Seq[8,4]) + (B_Mat[6,5] * u_Seq[8,5]) + (B_Mat[6,6] * u_Seq[8,6]);
    x_Pred[8,7] := (A_Mat[7,1] * x_Pred[7,1]) + (A_Mat[7,2] * x_Pred[7,2]) + (A_Mat[7,3] * x_Pred[7,3]) + (A_Mat[7,4] * x_Pred[7,4]) + (A_Mat[7,5] * x_Pred[7,5]) + (A_Mat[7,6] * x_Pred[7,6]) + (A_Mat[7,7] * x_Pred[7,7]) + (A_Mat[7,8] * x_Pred[7,8]) + (B_Mat[7,1] * u_Seq[8,1]) + (B_Mat[7,2] * u_Seq[8,2]) + (B_Mat[7,3] * u_Seq[8,3]) + (B_Mat[7,4] * u_Seq[8,4]) + (B_Mat[7,5] * u_Seq[8,5]) + (B_Mat[7,6] * u_Seq[8,6]);
    x_Pred[8,8] := (A_Mat[8,1] * x_Pred[7,1]) + (A_Mat[8,2] * x_Pred[7,2]) + (A_Mat[8,3] * x_Pred[7,3]) + (A_Mat[8,4] * x_Pred[7,4]) + (A_Mat[8,5] * x_Pred[7,5]) + (A_Mat[8,6] * x_Pred[7,6]) + (A_Mat[8,7] * x_Pred[7,7]) + (A_Mat[8,8] * x_Pred[7,8]) + (B_Mat[8,1] * u_Seq[8,1]) + (B_Mat[8,2] * u_Seq[8,2]) + (B_Mat[8,3] * u_Seq[8,3]) + (B_Mat[8,4] * u_Seq[8,4]) + (B_Mat[8,5] * u_Seq[8,5]) + (B_Mat[8,6] * u_Seq[8,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[8,1] - x_Ref[8,1]) * (x_Pred[8,1] - x_Ref[8,1])) + (Q_Weight[2] * (x_Pred[8,2] - x_Ref[8,2]) * (x_Pred[8,2] - x_Ref[8,2])) + (Q_Weight[3] * (x_Pred[8,3] - x_Ref[8,3]) * (x_Pred[8,3] - x_Ref[8,3])) + (Q_Weight[4] * (x_Pred[8,4] - x_Ref[8,4]) * (x_Pred[8,4] - x_Ref[8,4])) + (Q_Weight[5] * (x_Pred[8,5] - x_Ref[8,5]) * (x_Pred[8,5] - x_Ref[8,5])) + (Q_Weight[6] * (x_Pred[8,6] - x_Ref[8,6]) * (x_Pred[8,6] - x_Ref[8,6])) + (Q_Weight[7] * (x_Pred[8,7] - x_Ref[8,7]) * (x_Pred[8,7] - x_Ref[8,7])) + (Q_Weight[8] * (x_Pred[8,8] - x_Ref[8,8]) * (x_Pred[8,8] - x_Ref[8,8]))
                 + (R_Weight[1] * u_Seq[8,1] * u_Seq[8,1]) + (R_Weight[2] * u_Seq[8,2] * u_Seq[8,2]) + (R_Weight[3] * u_Seq[8,3] * u_Seq[8,3]) + (R_Weight[4] * u_Seq[8,4] * u_Seq[8,4]) + (R_Weight[5] * u_Seq[8,5] * u_Seq[8,5]) + (R_Weight[6] * u_Seq[8,6] * u_Seq[8,6])
                 + (R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1]) * (u_Seq[8,1] - u_Seq[7,1])) + (R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2]) * (u_Seq[8,2] - u_Seq[7,2])) + (R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3]) * (u_Seq[8,3] - u_Seq[7,3])) + (R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4]) * (u_Seq[8,4] - u_Seq[7,4])) + (R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5]) * (u_Seq[8,5] - u_Seq[7,5])) + (R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6]) * (u_Seq[8,6] - u_Seq[7,6]));

    (* Terminal Riccati Penalty P at Horizon k=8 *)
    rMpcCostCurr := rMpcCostCurr + (P_Term[1] * (x_Pred[8,1] - x_Ref[8,1]) * (x_Pred[8,1] - x_Ref[8,1])) + (P_Term[2] * (x_Pred[8,2] - x_Ref[8,2]) * (x_Pred[8,2] - x_Ref[8,2])) + (P_Term[3] * (x_Pred[8,3] - x_Ref[8,3]) * (x_Pred[8,3] - x_Ref[8,3])) + (P_Term[4] * (x_Pred[8,4] - x_Ref[8,4]) * (x_Pred[8,4] - x_Ref[8,4])) + (P_Term[5] * (x_Pred[8,5] - x_Ref[8,5]) * (x_Pred[8,5] - x_Ref[8,5])) + (P_Term[6] * (x_Pred[8,6] - x_Ref[8,6]) * (x_Pred[8,6] - x_Ref[8,6])) + (P_Term[7] * (x_Pred[8,7] - x_Ref[8,7]) * (x_Pred[8,7] - x_Ref[8,7])) + (P_Term[8] * (x_Pred[8,8] - x_Ref[8,8]) * (x_Pred[8,8] - x_Ref[8,8]));

    (* Backward Adjoint Costate Propagation lambda_Adj[8..1, 1..8] *)
    lambda_Adj[8,1] := 2.0 * (P_Term[1] + Q_Weight[1]) * (x_Pred[8,1] - x_Ref[8,1]);
    lambda_Adj[8,2] := 2.0 * (P_Term[2] + Q_Weight[2]) * (x_Pred[8,2] - x_Ref[8,2]);
    lambda_Adj[8,3] := 2.0 * (P_Term[3] + Q_Weight[3]) * (x_Pred[8,3] - x_Ref[8,3]);
    lambda_Adj[8,4] := 2.0 * (P_Term[4] + Q_Weight[4]) * (x_Pred[8,4] - x_Ref[8,4]);
    lambda_Adj[8,5] := 2.0 * (P_Term[5] + Q_Weight[5]) * (x_Pred[8,5] - x_Ref[8,5]);
    lambda_Adj[8,6] := 2.0 * (P_Term[6] + Q_Weight[6]) * (x_Pred[8,6] - x_Ref[8,6]);
    lambda_Adj[8,7] := 2.0 * (P_Term[7] + Q_Weight[7]) * (x_Pred[8,7] - x_Ref[8,7]);
    lambda_Adj[8,8] := 2.0 * (P_Term[8] + Q_Weight[8]) * (x_Pred[8,8] - x_Ref[8,8]);
    lambda_Adj[7,1] := (2.0 * Q_Weight[1] * (x_Pred[7,1] - x_Ref[7,1])) + (A_Mat[1,1] * lambda_Adj[8,1]) + (A_Mat[2,1] * lambda_Adj[8,2]) + (A_Mat[3,1] * lambda_Adj[8,3]) + (A_Mat[4,1] * lambda_Adj[8,4]) + (A_Mat[5,1] * lambda_Adj[8,5]) + (A_Mat[6,1] * lambda_Adj[8,6]) + (A_Mat[7,1] * lambda_Adj[8,7]) + (A_Mat[8,1] * lambda_Adj[8,8]);
    lambda_Adj[7,2] := (2.0 * Q_Weight[2] * (x_Pred[7,2] - x_Ref[7,2])) + (A_Mat[1,2] * lambda_Adj[8,1]) + (A_Mat[2,2] * lambda_Adj[8,2]) + (A_Mat[3,2] * lambda_Adj[8,3]) + (A_Mat[4,2] * lambda_Adj[8,4]) + (A_Mat[5,2] * lambda_Adj[8,5]) + (A_Mat[6,2] * lambda_Adj[8,6]) + (A_Mat[7,2] * lambda_Adj[8,7]) + (A_Mat[8,2] * lambda_Adj[8,8]);
    lambda_Adj[7,3] := (2.0 * Q_Weight[3] * (x_Pred[7,3] - x_Ref[7,3])) + (A_Mat[1,3] * lambda_Adj[8,1]) + (A_Mat[2,3] * lambda_Adj[8,2]) + (A_Mat[3,3] * lambda_Adj[8,3]) + (A_Mat[4,3] * lambda_Adj[8,4]) + (A_Mat[5,3] * lambda_Adj[8,5]) + (A_Mat[6,3] * lambda_Adj[8,6]) + (A_Mat[7,3] * lambda_Adj[8,7]) + (A_Mat[8,3] * lambda_Adj[8,8]);
    lambda_Adj[7,4] := (2.0 * Q_Weight[4] * (x_Pred[7,4] - x_Ref[7,4])) + (A_Mat[1,4] * lambda_Adj[8,1]) + (A_Mat[2,4] * lambda_Adj[8,2]) + (A_Mat[3,4] * lambda_Adj[8,3]) + (A_Mat[4,4] * lambda_Adj[8,4]) + (A_Mat[5,4] * lambda_Adj[8,5]) + (A_Mat[6,4] * lambda_Adj[8,6]) + (A_Mat[7,4] * lambda_Adj[8,7]) + (A_Mat[8,4] * lambda_Adj[8,8]);
    lambda_Adj[7,5] := (2.0 * Q_Weight[5] * (x_Pred[7,5] - x_Ref[7,5])) + (A_Mat[1,5] * lambda_Adj[8,1]) + (A_Mat[2,5] * lambda_Adj[8,2]) + (A_Mat[3,5] * lambda_Adj[8,3]) + (A_Mat[4,5] * lambda_Adj[8,4]) + (A_Mat[5,5] * lambda_Adj[8,5]) + (A_Mat[6,5] * lambda_Adj[8,6]) + (A_Mat[7,5] * lambda_Adj[8,7]) + (A_Mat[8,5] * lambda_Adj[8,8]);
    lambda_Adj[7,6] := (2.0 * Q_Weight[6] * (x_Pred[7,6] - x_Ref[7,6])) + (A_Mat[1,6] * lambda_Adj[8,1]) + (A_Mat[2,6] * lambda_Adj[8,2]) + (A_Mat[3,6] * lambda_Adj[8,3]) + (A_Mat[4,6] * lambda_Adj[8,4]) + (A_Mat[5,6] * lambda_Adj[8,5]) + (A_Mat[6,6] * lambda_Adj[8,6]) + (A_Mat[7,6] * lambda_Adj[8,7]) + (A_Mat[8,6] * lambda_Adj[8,8]);
    lambda_Adj[7,7] := (2.0 * Q_Weight[7] * (x_Pred[7,7] - x_Ref[7,7])) + (A_Mat[1,7] * lambda_Adj[8,1]) + (A_Mat[2,7] * lambda_Adj[8,2]) + (A_Mat[3,7] * lambda_Adj[8,3]) + (A_Mat[4,7] * lambda_Adj[8,4]) + (A_Mat[5,7] * lambda_Adj[8,5]) + (A_Mat[6,7] * lambda_Adj[8,6]) + (A_Mat[7,7] * lambda_Adj[8,7]) + (A_Mat[8,7] * lambda_Adj[8,8]);
    lambda_Adj[7,8] := (2.0 * Q_Weight[8] * (x_Pred[7,8] - x_Ref[7,8])) + (A_Mat[1,8] * lambda_Adj[8,1]) + (A_Mat[2,8] * lambda_Adj[8,2]) + (A_Mat[3,8] * lambda_Adj[8,3]) + (A_Mat[4,8] * lambda_Adj[8,4]) + (A_Mat[5,8] * lambda_Adj[8,5]) + (A_Mat[6,8] * lambda_Adj[8,6]) + (A_Mat[7,8] * lambda_Adj[8,7]) + (A_Mat[8,8] * lambda_Adj[8,8]);
    lambda_Adj[6,1] := (2.0 * Q_Weight[1] * (x_Pred[6,1] - x_Ref[6,1])) + (A_Mat[1,1] * lambda_Adj[7,1]) + (A_Mat[2,1] * lambda_Adj[7,2]) + (A_Mat[3,1] * lambda_Adj[7,3]) + (A_Mat[4,1] * lambda_Adj[7,4]) + (A_Mat[5,1] * lambda_Adj[7,5]) + (A_Mat[6,1] * lambda_Adj[7,6]) + (A_Mat[7,1] * lambda_Adj[7,7]) + (A_Mat[8,1] * lambda_Adj[7,8]);
    lambda_Adj[6,2] := (2.0 * Q_Weight[2] * (x_Pred[6,2] - x_Ref[6,2])) + (A_Mat[1,2] * lambda_Adj[7,1]) + (A_Mat[2,2] * lambda_Adj[7,2]) + (A_Mat[3,2] * lambda_Adj[7,3]) + (A_Mat[4,2] * lambda_Adj[7,4]) + (A_Mat[5,2] * lambda_Adj[7,5]) + (A_Mat[6,2] * lambda_Adj[7,6]) + (A_Mat[7,2] * lambda_Adj[7,7]) + (A_Mat[8,2] * lambda_Adj[7,8]);
    lambda_Adj[6,3] := (2.0 * Q_Weight[3] * (x_Pred[6,3] - x_Ref[6,3])) + (A_Mat[1,3] * lambda_Adj[7,1]) + (A_Mat[2,3] * lambda_Adj[7,2]) + (A_Mat[3,3] * lambda_Adj[7,3]) + (A_Mat[4,3] * lambda_Adj[7,4]) + (A_Mat[5,3] * lambda_Adj[7,5]) + (A_Mat[6,3] * lambda_Adj[7,6]) + (A_Mat[7,3] * lambda_Adj[7,7]) + (A_Mat[8,3] * lambda_Adj[7,8]);
    lambda_Adj[6,4] := (2.0 * Q_Weight[4] * (x_Pred[6,4] - x_Ref[6,4])) + (A_Mat[1,4] * lambda_Adj[7,1]) + (A_Mat[2,4] * lambda_Adj[7,2]) + (A_Mat[3,4] * lambda_Adj[7,3]) + (A_Mat[4,4] * lambda_Adj[7,4]) + (A_Mat[5,4] * lambda_Adj[7,5]) + (A_Mat[6,4] * lambda_Adj[7,6]) + (A_Mat[7,4] * lambda_Adj[7,7]) + (A_Mat[8,4] * lambda_Adj[7,8]);
    lambda_Adj[6,5] := (2.0 * Q_Weight[5] * (x_Pred[6,5] - x_Ref[6,5])) + (A_Mat[1,5] * lambda_Adj[7,1]) + (A_Mat[2,5] * lambda_Adj[7,2]) + (A_Mat[3,5] * lambda_Adj[7,3]) + (A_Mat[4,5] * lambda_Adj[7,4]) + (A_Mat[5,5] * lambda_Adj[7,5]) + (A_Mat[6,5] * lambda_Adj[7,6]) + (A_Mat[7,5] * lambda_Adj[7,7]) + (A_Mat[8,5] * lambda_Adj[7,8]);
    lambda_Adj[6,6] := (2.0 * Q_Weight[6] * (x_Pred[6,6] - x_Ref[6,6])) + (A_Mat[1,6] * lambda_Adj[7,1]) + (A_Mat[2,6] * lambda_Adj[7,2]) + (A_Mat[3,6] * lambda_Adj[7,3]) + (A_Mat[4,6] * lambda_Adj[7,4]) + (A_Mat[5,6] * lambda_Adj[7,5]) + (A_Mat[6,6] * lambda_Adj[7,6]) + (A_Mat[7,6] * lambda_Adj[7,7]) + (A_Mat[8,6] * lambda_Adj[7,8]);
    lambda_Adj[6,7] := (2.0 * Q_Weight[7] * (x_Pred[6,7] - x_Ref[6,7])) + (A_Mat[1,7] * lambda_Adj[7,1]) + (A_Mat[2,7] * lambda_Adj[7,2]) + (A_Mat[3,7] * lambda_Adj[7,3]) + (A_Mat[4,7] * lambda_Adj[7,4]) + (A_Mat[5,7] * lambda_Adj[7,5]) + (A_Mat[6,7] * lambda_Adj[7,6]) + (A_Mat[7,7] * lambda_Adj[7,7]) + (A_Mat[8,7] * lambda_Adj[7,8]);
    lambda_Adj[6,8] := (2.0 * Q_Weight[8] * (x_Pred[6,8] - x_Ref[6,8])) + (A_Mat[1,8] * lambda_Adj[7,1]) + (A_Mat[2,8] * lambda_Adj[7,2]) + (A_Mat[3,8] * lambda_Adj[7,3]) + (A_Mat[4,8] * lambda_Adj[7,4]) + (A_Mat[5,8] * lambda_Adj[7,5]) + (A_Mat[6,8] * lambda_Adj[7,6]) + (A_Mat[7,8] * lambda_Adj[7,7]) + (A_Mat[8,8] * lambda_Adj[7,8]);
    lambda_Adj[5,1] := (2.0 * Q_Weight[1] * (x_Pred[5,1] - x_Ref[5,1])) + (A_Mat[1,1] * lambda_Adj[6,1]) + (A_Mat[2,1] * lambda_Adj[6,2]) + (A_Mat[3,1] * lambda_Adj[6,3]) + (A_Mat[4,1] * lambda_Adj[6,4]) + (A_Mat[5,1] * lambda_Adj[6,5]) + (A_Mat[6,1] * lambda_Adj[6,6]) + (A_Mat[7,1] * lambda_Adj[6,7]) + (A_Mat[8,1] * lambda_Adj[6,8]);
    lambda_Adj[5,2] := (2.0 * Q_Weight[2] * (x_Pred[5,2] - x_Ref[5,2])) + (A_Mat[1,2] * lambda_Adj[6,1]) + (A_Mat[2,2] * lambda_Adj[6,2]) + (A_Mat[3,2] * lambda_Adj[6,3]) + (A_Mat[4,2] * lambda_Adj[6,4]) + (A_Mat[5,2] * lambda_Adj[6,5]) + (A_Mat[6,2] * lambda_Adj[6,6]) + (A_Mat[7,2] * lambda_Adj[6,7]) + (A_Mat[8,2] * lambda_Adj[6,8]);
    lambda_Adj[5,3] := (2.0 * Q_Weight[3] * (x_Pred[5,3] - x_Ref[5,3])) + (A_Mat[1,3] * lambda_Adj[6,1]) + (A_Mat[2,3] * lambda_Adj[6,2]) + (A_Mat[3,3] * lambda_Adj[6,3]) + (A_Mat[4,3] * lambda_Adj[6,4]) + (A_Mat[5,3] * lambda_Adj[6,5]) + (A_Mat[6,3] * lambda_Adj[6,6]) + (A_Mat[7,3] * lambda_Adj[6,7]) + (A_Mat[8,3] * lambda_Adj[6,8]);
    lambda_Adj[5,4] := (2.0 * Q_Weight[4] * (x_Pred[5,4] - x_Ref[5,4])) + (A_Mat[1,4] * lambda_Adj[6,1]) + (A_Mat[2,4] * lambda_Adj[6,2]) + (A_Mat[3,4] * lambda_Adj[6,3]) + (A_Mat[4,4] * lambda_Adj[6,4]) + (A_Mat[5,4] * lambda_Adj[6,5]) + (A_Mat[6,4] * lambda_Adj[6,6]) + (A_Mat[7,4] * lambda_Adj[6,7]) + (A_Mat[8,4] * lambda_Adj[6,8]);
    lambda_Adj[5,5] := (2.0 * Q_Weight[5] * (x_Pred[5,5] - x_Ref[5,5])) + (A_Mat[1,5] * lambda_Adj[6,1]) + (A_Mat[2,5] * lambda_Adj[6,2]) + (A_Mat[3,5] * lambda_Adj[6,3]) + (A_Mat[4,5] * lambda_Adj[6,4]) + (A_Mat[5,5] * lambda_Adj[6,5]) + (A_Mat[6,5] * lambda_Adj[6,6]) + (A_Mat[7,5] * lambda_Adj[6,7]) + (A_Mat[8,5] * lambda_Adj[6,8]);
    lambda_Adj[5,6] := (2.0 * Q_Weight[6] * (x_Pred[5,6] - x_Ref[5,6])) + (A_Mat[1,6] * lambda_Adj[6,1]) + (A_Mat[2,6] * lambda_Adj[6,2]) + (A_Mat[3,6] * lambda_Adj[6,3]) + (A_Mat[4,6] * lambda_Adj[6,4]) + (A_Mat[5,6] * lambda_Adj[6,5]) + (A_Mat[6,6] * lambda_Adj[6,6]) + (A_Mat[7,6] * lambda_Adj[6,7]) + (A_Mat[8,6] * lambda_Adj[6,8]);
    lambda_Adj[5,7] := (2.0 * Q_Weight[7] * (x_Pred[5,7] - x_Ref[5,7])) + (A_Mat[1,7] * lambda_Adj[6,1]) + (A_Mat[2,7] * lambda_Adj[6,2]) + (A_Mat[3,7] * lambda_Adj[6,3]) + (A_Mat[4,7] * lambda_Adj[6,4]) + (A_Mat[5,7] * lambda_Adj[6,5]) + (A_Mat[6,7] * lambda_Adj[6,6]) + (A_Mat[7,7] * lambda_Adj[6,7]) + (A_Mat[8,7] * lambda_Adj[6,8]);
    lambda_Adj[5,8] := (2.0 * Q_Weight[8] * (x_Pred[5,8] - x_Ref[5,8])) + (A_Mat[1,8] * lambda_Adj[6,1]) + (A_Mat[2,8] * lambda_Adj[6,2]) + (A_Mat[3,8] * lambda_Adj[6,3]) + (A_Mat[4,8] * lambda_Adj[6,4]) + (A_Mat[5,8] * lambda_Adj[6,5]) + (A_Mat[6,8] * lambda_Adj[6,6]) + (A_Mat[7,8] * lambda_Adj[6,7]) + (A_Mat[8,8] * lambda_Adj[6,8]);
    lambda_Adj[4,1] := (2.0 * Q_Weight[1] * (x_Pred[4,1] - x_Ref[4,1])) + (A_Mat[1,1] * lambda_Adj[5,1]) + (A_Mat[2,1] * lambda_Adj[5,2]) + (A_Mat[3,1] * lambda_Adj[5,3]) + (A_Mat[4,1] * lambda_Adj[5,4]) + (A_Mat[5,1] * lambda_Adj[5,5]) + (A_Mat[6,1] * lambda_Adj[5,6]) + (A_Mat[7,1] * lambda_Adj[5,7]) + (A_Mat[8,1] * lambda_Adj[5,8]);
    lambda_Adj[4,2] := (2.0 * Q_Weight[2] * (x_Pred[4,2] - x_Ref[4,2])) + (A_Mat[1,2] * lambda_Adj[5,1]) + (A_Mat[2,2] * lambda_Adj[5,2]) + (A_Mat[3,2] * lambda_Adj[5,3]) + (A_Mat[4,2] * lambda_Adj[5,4]) + (A_Mat[5,2] * lambda_Adj[5,5]) + (A_Mat[6,2] * lambda_Adj[5,6]) + (A_Mat[7,2] * lambda_Adj[5,7]) + (A_Mat[8,2] * lambda_Adj[5,8]);
    lambda_Adj[4,3] := (2.0 * Q_Weight[3] * (x_Pred[4,3] - x_Ref[4,3])) + (A_Mat[1,3] * lambda_Adj[5,1]) + (A_Mat[2,3] * lambda_Adj[5,2]) + (A_Mat[3,3] * lambda_Adj[5,3]) + (A_Mat[4,3] * lambda_Adj[5,4]) + (A_Mat[5,3] * lambda_Adj[5,5]) + (A_Mat[6,3] * lambda_Adj[5,6]) + (A_Mat[7,3] * lambda_Adj[5,7]) + (A_Mat[8,3] * lambda_Adj[5,8]);
    lambda_Adj[4,4] := (2.0 * Q_Weight[4] * (x_Pred[4,4] - x_Ref[4,4])) + (A_Mat[1,4] * lambda_Adj[5,1]) + (A_Mat[2,4] * lambda_Adj[5,2]) + (A_Mat[3,4] * lambda_Adj[5,3]) + (A_Mat[4,4] * lambda_Adj[5,4]) + (A_Mat[5,4] * lambda_Adj[5,5]) + (A_Mat[6,4] * lambda_Adj[5,6]) + (A_Mat[7,4] * lambda_Adj[5,7]) + (A_Mat[8,4] * lambda_Adj[5,8]);
    lambda_Adj[4,5] := (2.0 * Q_Weight[5] * (x_Pred[4,5] - x_Ref[4,5])) + (A_Mat[1,5] * lambda_Adj[5,1]) + (A_Mat[2,5] * lambda_Adj[5,2]) + (A_Mat[3,5] * lambda_Adj[5,3]) + (A_Mat[4,5] * lambda_Adj[5,4]) + (A_Mat[5,5] * lambda_Adj[5,5]) + (A_Mat[6,5] * lambda_Adj[5,6]) + (A_Mat[7,5] * lambda_Adj[5,7]) + (A_Mat[8,5] * lambda_Adj[5,8]);
    lambda_Adj[4,6] := (2.0 * Q_Weight[6] * (x_Pred[4,6] - x_Ref[4,6])) + (A_Mat[1,6] * lambda_Adj[5,1]) + (A_Mat[2,6] * lambda_Adj[5,2]) + (A_Mat[3,6] * lambda_Adj[5,3]) + (A_Mat[4,6] * lambda_Adj[5,4]) + (A_Mat[5,6] * lambda_Adj[5,5]) + (A_Mat[6,6] * lambda_Adj[5,6]) + (A_Mat[7,6] * lambda_Adj[5,7]) + (A_Mat[8,6] * lambda_Adj[5,8]);
    lambda_Adj[4,7] := (2.0 * Q_Weight[7] * (x_Pred[4,7] - x_Ref[4,7])) + (A_Mat[1,7] * lambda_Adj[5,1]) + (A_Mat[2,7] * lambda_Adj[5,2]) + (A_Mat[3,7] * lambda_Adj[5,3]) + (A_Mat[4,7] * lambda_Adj[5,4]) + (A_Mat[5,7] * lambda_Adj[5,5]) + (A_Mat[6,7] * lambda_Adj[5,6]) + (A_Mat[7,7] * lambda_Adj[5,7]) + (A_Mat[8,7] * lambda_Adj[5,8]);
    lambda_Adj[4,8] := (2.0 * Q_Weight[8] * (x_Pred[4,8] - x_Ref[4,8])) + (A_Mat[1,8] * lambda_Adj[5,1]) + (A_Mat[2,8] * lambda_Adj[5,2]) + (A_Mat[3,8] * lambda_Adj[5,3]) + (A_Mat[4,8] * lambda_Adj[5,4]) + (A_Mat[5,8] * lambda_Adj[5,5]) + (A_Mat[6,8] * lambda_Adj[5,6]) + (A_Mat[7,8] * lambda_Adj[5,7]) + (A_Mat[8,8] * lambda_Adj[5,8]);
    lambda_Adj[3,1] := (2.0 * Q_Weight[1] * (x_Pred[3,1] - x_Ref[3,1])) + (A_Mat[1,1] * lambda_Adj[4,1]) + (A_Mat[2,1] * lambda_Adj[4,2]) + (A_Mat[3,1] * lambda_Adj[4,3]) + (A_Mat[4,1] * lambda_Adj[4,4]) + (A_Mat[5,1] * lambda_Adj[4,5]) + (A_Mat[6,1] * lambda_Adj[4,6]) + (A_Mat[7,1] * lambda_Adj[4,7]) + (A_Mat[8,1] * lambda_Adj[4,8]);
    lambda_Adj[3,2] := (2.0 * Q_Weight[2] * (x_Pred[3,2] - x_Ref[3,2])) + (A_Mat[1,2] * lambda_Adj[4,1]) + (A_Mat[2,2] * lambda_Adj[4,2]) + (A_Mat[3,2] * lambda_Adj[4,3]) + (A_Mat[4,2] * lambda_Adj[4,4]) + (A_Mat[5,2] * lambda_Adj[4,5]) + (A_Mat[6,2] * lambda_Adj[4,6]) + (A_Mat[7,2] * lambda_Adj[4,7]) + (A_Mat[8,2] * lambda_Adj[4,8]);
    lambda_Adj[3,3] := (2.0 * Q_Weight[3] * (x_Pred[3,3] - x_Ref[3,3])) + (A_Mat[1,3] * lambda_Adj[4,1]) + (A_Mat[2,3] * lambda_Adj[4,2]) + (A_Mat[3,3] * lambda_Adj[4,3]) + (A_Mat[4,3] * lambda_Adj[4,4]) + (A_Mat[5,3] * lambda_Adj[4,5]) + (A_Mat[6,3] * lambda_Adj[4,6]) + (A_Mat[7,3] * lambda_Adj[4,7]) + (A_Mat[8,3] * lambda_Adj[4,8]);
    lambda_Adj[3,4] := (2.0 * Q_Weight[4] * (x_Pred[3,4] - x_Ref[3,4])) + (A_Mat[1,4] * lambda_Adj[4,1]) + (A_Mat[2,4] * lambda_Adj[4,2]) + (A_Mat[3,4] * lambda_Adj[4,3]) + (A_Mat[4,4] * lambda_Adj[4,4]) + (A_Mat[5,4] * lambda_Adj[4,5]) + (A_Mat[6,4] * lambda_Adj[4,6]) + (A_Mat[7,4] * lambda_Adj[4,7]) + (A_Mat[8,4] * lambda_Adj[4,8]);
    lambda_Adj[3,5] := (2.0 * Q_Weight[5] * (x_Pred[3,5] - x_Ref[3,5])) + (A_Mat[1,5] * lambda_Adj[4,1]) + (A_Mat[2,5] * lambda_Adj[4,2]) + (A_Mat[3,5] * lambda_Adj[4,3]) + (A_Mat[4,5] * lambda_Adj[4,4]) + (A_Mat[5,5] * lambda_Adj[4,5]) + (A_Mat[6,5] * lambda_Adj[4,6]) + (A_Mat[7,5] * lambda_Adj[4,7]) + (A_Mat[8,5] * lambda_Adj[4,8]);
    lambda_Adj[3,6] := (2.0 * Q_Weight[6] * (x_Pred[3,6] - x_Ref[3,6])) + (A_Mat[1,6] * lambda_Adj[4,1]) + (A_Mat[2,6] * lambda_Adj[4,2]) + (A_Mat[3,6] * lambda_Adj[4,3]) + (A_Mat[4,6] * lambda_Adj[4,4]) + (A_Mat[5,6] * lambda_Adj[4,5]) + (A_Mat[6,6] * lambda_Adj[4,6]) + (A_Mat[7,6] * lambda_Adj[4,7]) + (A_Mat[8,6] * lambda_Adj[4,8]);
    lambda_Adj[3,7] := (2.0 * Q_Weight[7] * (x_Pred[3,7] - x_Ref[3,7])) + (A_Mat[1,7] * lambda_Adj[4,1]) + (A_Mat[2,7] * lambda_Adj[4,2]) + (A_Mat[3,7] * lambda_Adj[4,3]) + (A_Mat[4,7] * lambda_Adj[4,4]) + (A_Mat[5,7] * lambda_Adj[4,5]) + (A_Mat[6,7] * lambda_Adj[4,6]) + (A_Mat[7,7] * lambda_Adj[4,7]) + (A_Mat[8,7] * lambda_Adj[4,8]);
    lambda_Adj[3,8] := (2.0 * Q_Weight[8] * (x_Pred[3,8] - x_Ref[3,8])) + (A_Mat[1,8] * lambda_Adj[4,1]) + (A_Mat[2,8] * lambda_Adj[4,2]) + (A_Mat[3,8] * lambda_Adj[4,3]) + (A_Mat[4,8] * lambda_Adj[4,4]) + (A_Mat[5,8] * lambda_Adj[4,5]) + (A_Mat[6,8] * lambda_Adj[4,6]) + (A_Mat[7,8] * lambda_Adj[4,7]) + (A_Mat[8,8] * lambda_Adj[4,8]);
    lambda_Adj[2,1] := (2.0 * Q_Weight[1] * (x_Pred[2,1] - x_Ref[2,1])) + (A_Mat[1,1] * lambda_Adj[3,1]) + (A_Mat[2,1] * lambda_Adj[3,2]) + (A_Mat[3,1] * lambda_Adj[3,3]) + (A_Mat[4,1] * lambda_Adj[3,4]) + (A_Mat[5,1] * lambda_Adj[3,5]) + (A_Mat[6,1] * lambda_Adj[3,6]) + (A_Mat[7,1] * lambda_Adj[3,7]) + (A_Mat[8,1] * lambda_Adj[3,8]);
    lambda_Adj[2,2] := (2.0 * Q_Weight[2] * (x_Pred[2,2] - x_Ref[2,2])) + (A_Mat[1,2] * lambda_Adj[3,1]) + (A_Mat[2,2] * lambda_Adj[3,2]) + (A_Mat[3,2] * lambda_Adj[3,3]) + (A_Mat[4,2] * lambda_Adj[3,4]) + (A_Mat[5,2] * lambda_Adj[3,5]) + (A_Mat[6,2] * lambda_Adj[3,6]) + (A_Mat[7,2] * lambda_Adj[3,7]) + (A_Mat[8,2] * lambda_Adj[3,8]);
    lambda_Adj[2,3] := (2.0 * Q_Weight[3] * (x_Pred[2,3] - x_Ref[2,3])) + (A_Mat[1,3] * lambda_Adj[3,1]) + (A_Mat[2,3] * lambda_Adj[3,2]) + (A_Mat[3,3] * lambda_Adj[3,3]) + (A_Mat[4,3] * lambda_Adj[3,4]) + (A_Mat[5,3] * lambda_Adj[3,5]) + (A_Mat[6,3] * lambda_Adj[3,6]) + (A_Mat[7,3] * lambda_Adj[3,7]) + (A_Mat[8,3] * lambda_Adj[3,8]);
    lambda_Adj[2,4] := (2.0 * Q_Weight[4] * (x_Pred[2,4] - x_Ref[2,4])) + (A_Mat[1,4] * lambda_Adj[3,1]) + (A_Mat[2,4] * lambda_Adj[3,2]) + (A_Mat[3,4] * lambda_Adj[3,3]) + (A_Mat[4,4] * lambda_Adj[3,4]) + (A_Mat[5,4] * lambda_Adj[3,5]) + (A_Mat[6,4] * lambda_Adj[3,6]) + (A_Mat[7,4] * lambda_Adj[3,7]) + (A_Mat[8,4] * lambda_Adj[3,8]);
    lambda_Adj[2,5] := (2.0 * Q_Weight[5] * (x_Pred[2,5] - x_Ref[2,5])) + (A_Mat[1,5] * lambda_Adj[3,1]) + (A_Mat[2,5] * lambda_Adj[3,2]) + (A_Mat[3,5] * lambda_Adj[3,3]) + (A_Mat[4,5] * lambda_Adj[3,4]) + (A_Mat[5,5] * lambda_Adj[3,5]) + (A_Mat[6,5] * lambda_Adj[3,6]) + (A_Mat[7,5] * lambda_Adj[3,7]) + (A_Mat[8,5] * lambda_Adj[3,8]);
    lambda_Adj[2,6] := (2.0 * Q_Weight[6] * (x_Pred[2,6] - x_Ref[2,6])) + (A_Mat[1,6] * lambda_Adj[3,1]) + (A_Mat[2,6] * lambda_Adj[3,2]) + (A_Mat[3,6] * lambda_Adj[3,3]) + (A_Mat[4,6] * lambda_Adj[3,4]) + (A_Mat[5,6] * lambda_Adj[3,5]) + (A_Mat[6,6] * lambda_Adj[3,6]) + (A_Mat[7,6] * lambda_Adj[3,7]) + (A_Mat[8,6] * lambda_Adj[3,8]);
    lambda_Adj[2,7] := (2.0 * Q_Weight[7] * (x_Pred[2,7] - x_Ref[2,7])) + (A_Mat[1,7] * lambda_Adj[3,1]) + (A_Mat[2,7] * lambda_Adj[3,2]) + (A_Mat[3,7] * lambda_Adj[3,3]) + (A_Mat[4,7] * lambda_Adj[3,4]) + (A_Mat[5,7] * lambda_Adj[3,5]) + (A_Mat[6,7] * lambda_Adj[3,6]) + (A_Mat[7,7] * lambda_Adj[3,7]) + (A_Mat[8,7] * lambda_Adj[3,8]);
    lambda_Adj[2,8] := (2.0 * Q_Weight[8] * (x_Pred[2,8] - x_Ref[2,8])) + (A_Mat[1,8] * lambda_Adj[3,1]) + (A_Mat[2,8] * lambda_Adj[3,2]) + (A_Mat[3,8] * lambda_Adj[3,3]) + (A_Mat[4,8] * lambda_Adj[3,4]) + (A_Mat[5,8] * lambda_Adj[3,5]) + (A_Mat[6,8] * lambda_Adj[3,6]) + (A_Mat[7,8] * lambda_Adj[3,7]) + (A_Mat[8,8] * lambda_Adj[3,8]);
    lambda_Adj[1,1] := (2.0 * Q_Weight[1] * (x_Pred[1,1] - x_Ref[1,1])) + (A_Mat[1,1] * lambda_Adj[2,1]) + (A_Mat[2,1] * lambda_Adj[2,2]) + (A_Mat[3,1] * lambda_Adj[2,3]) + (A_Mat[4,1] * lambda_Adj[2,4]) + (A_Mat[5,1] * lambda_Adj[2,5]) + (A_Mat[6,1] * lambda_Adj[2,6]) + (A_Mat[7,1] * lambda_Adj[2,7]) + (A_Mat[8,1] * lambda_Adj[2,8]);
    lambda_Adj[1,2] := (2.0 * Q_Weight[2] * (x_Pred[1,2] - x_Ref[1,2])) + (A_Mat[1,2] * lambda_Adj[2,1]) + (A_Mat[2,2] * lambda_Adj[2,2]) + (A_Mat[3,2] * lambda_Adj[2,3]) + (A_Mat[4,2] * lambda_Adj[2,4]) + (A_Mat[5,2] * lambda_Adj[2,5]) + (A_Mat[6,2] * lambda_Adj[2,6]) + (A_Mat[7,2] * lambda_Adj[2,7]) + (A_Mat[8,2] * lambda_Adj[2,8]);
    lambda_Adj[1,3] := (2.0 * Q_Weight[3] * (x_Pred[1,3] - x_Ref[1,3])) + (A_Mat[1,3] * lambda_Adj[2,1]) + (A_Mat[2,3] * lambda_Adj[2,2]) + (A_Mat[3,3] * lambda_Adj[2,3]) + (A_Mat[4,3] * lambda_Adj[2,4]) + (A_Mat[5,3] * lambda_Adj[2,5]) + (A_Mat[6,3] * lambda_Adj[2,6]) + (A_Mat[7,3] * lambda_Adj[2,7]) + (A_Mat[8,3] * lambda_Adj[2,8]);
    lambda_Adj[1,4] := (2.0 * Q_Weight[4] * (x_Pred[1,4] - x_Ref[1,4])) + (A_Mat[1,4] * lambda_Adj[2,1]) + (A_Mat[2,4] * lambda_Adj[2,2]) + (A_Mat[3,4] * lambda_Adj[2,3]) + (A_Mat[4,4] * lambda_Adj[2,4]) + (A_Mat[5,4] * lambda_Adj[2,5]) + (A_Mat[6,4] * lambda_Adj[2,6]) + (A_Mat[7,4] * lambda_Adj[2,7]) + (A_Mat[8,4] * lambda_Adj[2,8]);
    lambda_Adj[1,5] := (2.0 * Q_Weight[5] * (x_Pred[1,5] - x_Ref[1,5])) + (A_Mat[1,5] * lambda_Adj[2,1]) + (A_Mat[2,5] * lambda_Adj[2,2]) + (A_Mat[3,5] * lambda_Adj[2,3]) + (A_Mat[4,5] * lambda_Adj[2,4]) + (A_Mat[5,5] * lambda_Adj[2,5]) + (A_Mat[6,5] * lambda_Adj[2,6]) + (A_Mat[7,5] * lambda_Adj[2,7]) + (A_Mat[8,5] * lambda_Adj[2,8]);
    lambda_Adj[1,6] := (2.0 * Q_Weight[6] * (x_Pred[1,6] - x_Ref[1,6])) + (A_Mat[1,6] * lambda_Adj[2,1]) + (A_Mat[2,6] * lambda_Adj[2,2]) + (A_Mat[3,6] * lambda_Adj[2,3]) + (A_Mat[4,6] * lambda_Adj[2,4]) + (A_Mat[5,6] * lambda_Adj[2,5]) + (A_Mat[6,6] * lambda_Adj[2,6]) + (A_Mat[7,6] * lambda_Adj[2,7]) + (A_Mat[8,6] * lambda_Adj[2,8]);
    lambda_Adj[1,7] := (2.0 * Q_Weight[7] * (x_Pred[1,7] - x_Ref[1,7])) + (A_Mat[1,7] * lambda_Adj[2,1]) + (A_Mat[2,7] * lambda_Adj[2,2]) + (A_Mat[3,7] * lambda_Adj[2,3]) + (A_Mat[4,7] * lambda_Adj[2,4]) + (A_Mat[5,7] * lambda_Adj[2,5]) + (A_Mat[6,7] * lambda_Adj[2,6]) + (A_Mat[7,7] * lambda_Adj[2,7]) + (A_Mat[8,7] * lambda_Adj[2,8]);
    lambda_Adj[1,8] := (2.0 * Q_Weight[8] * (x_Pred[1,8] - x_Ref[1,8])) + (A_Mat[1,8] * lambda_Adj[2,1]) + (A_Mat[2,8] * lambda_Adj[2,2]) + (A_Mat[3,8] * lambda_Adj[2,3]) + (A_Mat[4,8] * lambda_Adj[2,4]) + (A_Mat[5,8] * lambda_Adj[2,5]) + (A_Mat[6,8] * lambda_Adj[2,6]) + (A_Mat[7,8] * lambda_Adj[2,7]) + (A_Mat[8,8] * lambda_Adj[2,8]);

    (* Analytical Input Gradient, Projected Step & Slew Clamping *)
    grad_U[1,1] := (2.0 * R_Weight[1] * u_Seq[1,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[1,1] - u_Prev[1])) - (2.0 * R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1])) + (B_Mat[1,1] * lambda_Adj[1,1]) + (B_Mat[2,1] * lambda_Adj[1,2]) + (B_Mat[3,1] * lambda_Adj[1,3]) + (B_Mat[4,1] * lambda_Adj[1,4]) + (B_Mat[5,1] * lambda_Adj[1,5]) + (B_Mat[6,1] * lambda_Adj[1,6]) + (B_Mat[7,1] * lambda_Adj[1,7]) + (B_Mat[8,1] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,1] * grad_U[1,1]);
    rTmpVal := u_Seq[1,1] - (rMpcStepAlpha * grad_U[1,1]);
    IF rTmpVal > (u_Prev[1] + dU_Max[1]) THEN rTmpVal := u_Prev[1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Prev[1] - dU_Max[1]) THEN rTmpVal := u_Prev[1] - dU_Max[1]; END_IF;
    u_Seq[1,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[1,2] := (2.0 * R_Weight[2] * u_Seq[1,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[1,2] - u_Prev[2])) - (2.0 * R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2])) + (B_Mat[1,2] * lambda_Adj[1,1]) + (B_Mat[2,2] * lambda_Adj[1,2]) + (B_Mat[3,2] * lambda_Adj[1,3]) + (B_Mat[4,2] * lambda_Adj[1,4]) + (B_Mat[5,2] * lambda_Adj[1,5]) + (B_Mat[6,2] * lambda_Adj[1,6]) + (B_Mat[7,2] * lambda_Adj[1,7]) + (B_Mat[8,2] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,2] * grad_U[1,2]);
    rTmpVal := u_Seq[1,2] - (rMpcStepAlpha * grad_U[1,2]);
    IF rTmpVal > (u_Prev[2] + dU_Max[2]) THEN rTmpVal := u_Prev[2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Prev[2] - dU_Max[2]) THEN rTmpVal := u_Prev[2] - dU_Max[2]; END_IF;
    u_Seq[1,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[1,3] := (2.0 * R_Weight[3] * u_Seq[1,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[1,3] - u_Prev[3])) - (2.0 * R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3])) + (B_Mat[1,3] * lambda_Adj[1,1]) + (B_Mat[2,3] * lambda_Adj[1,2]) + (B_Mat[3,3] * lambda_Adj[1,3]) + (B_Mat[4,3] * lambda_Adj[1,4]) + (B_Mat[5,3] * lambda_Adj[1,5]) + (B_Mat[6,3] * lambda_Adj[1,6]) + (B_Mat[7,3] * lambda_Adj[1,7]) + (B_Mat[8,3] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,3] * grad_U[1,3]);
    rTmpVal := u_Seq[1,3] - (rMpcStepAlpha * grad_U[1,3]);
    IF rTmpVal > (u_Prev[3] + dU_Max[3]) THEN rTmpVal := u_Prev[3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Prev[3] - dU_Max[3]) THEN rTmpVal := u_Prev[3] - dU_Max[3]; END_IF;
    u_Seq[1,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[1,4] := (2.0 * R_Weight[4] * u_Seq[1,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[1,4] - u_Prev[4])) - (2.0 * R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4])) + (B_Mat[1,4] * lambda_Adj[1,1]) + (B_Mat[2,4] * lambda_Adj[1,2]) + (B_Mat[3,4] * lambda_Adj[1,3]) + (B_Mat[4,4] * lambda_Adj[1,4]) + (B_Mat[5,4] * lambda_Adj[1,5]) + (B_Mat[6,4] * lambda_Adj[1,6]) + (B_Mat[7,4] * lambda_Adj[1,7]) + (B_Mat[8,4] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,4] * grad_U[1,4]);
    rTmpVal := u_Seq[1,4] - (rMpcStepAlpha * grad_U[1,4]);
    IF rTmpVal > (u_Prev[4] + dU_Max[4]) THEN rTmpVal := u_Prev[4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Prev[4] - dU_Max[4]) THEN rTmpVal := u_Prev[4] - dU_Max[4]; END_IF;
    u_Seq[1,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[1,5] := (2.0 * R_Weight[5] * u_Seq[1,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[1,5] - u_Prev[5])) - (2.0 * R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5])) + (B_Mat[1,5] * lambda_Adj[1,1]) + (B_Mat[2,5] * lambda_Adj[1,2]) + (B_Mat[3,5] * lambda_Adj[1,3]) + (B_Mat[4,5] * lambda_Adj[1,4]) + (B_Mat[5,5] * lambda_Adj[1,5]) + (B_Mat[6,5] * lambda_Adj[1,6]) + (B_Mat[7,5] * lambda_Adj[1,7]) + (B_Mat[8,5] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,5] * grad_U[1,5]);
    rTmpVal := u_Seq[1,5] - (rMpcStepAlpha * grad_U[1,5]);
    IF rTmpVal > (u_Prev[5] + dU_Max[5]) THEN rTmpVal := u_Prev[5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Prev[5] - dU_Max[5]) THEN rTmpVal := u_Prev[5] - dU_Max[5]; END_IF;
    u_Seq[1,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[1,6] := (2.0 * R_Weight[6] * u_Seq[1,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[1,6] - u_Prev[6])) - (2.0 * R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6])) + (B_Mat[1,6] * lambda_Adj[1,1]) + (B_Mat[2,6] * lambda_Adj[1,2]) + (B_Mat[3,6] * lambda_Adj[1,3]) + (B_Mat[4,6] * lambda_Adj[1,4]) + (B_Mat[5,6] * lambda_Adj[1,5]) + (B_Mat[6,6] * lambda_Adj[1,6]) + (B_Mat[7,6] * lambda_Adj[1,7]) + (B_Mat[8,6] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,6] * grad_U[1,6]);
    rTmpVal := u_Seq[1,6] - (rMpcStepAlpha * grad_U[1,6]);
    IF rTmpVal > (u_Prev[6] + dU_Max[6]) THEN rTmpVal := u_Prev[6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Prev[6] - dU_Max[6]) THEN rTmpVal := u_Prev[6] - dU_Max[6]; END_IF;
    u_Seq[1,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[2,1] := (2.0 * R_Weight[1] * u_Seq[2,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1])) + (B_Mat[1,1] * lambda_Adj[2,1]) + (B_Mat[2,1] * lambda_Adj[2,2]) + (B_Mat[3,1] * lambda_Adj[2,3]) + (B_Mat[4,1] * lambda_Adj[2,4]) + (B_Mat[5,1] * lambda_Adj[2,5]) + (B_Mat[6,1] * lambda_Adj[2,6]) + (B_Mat[7,1] * lambda_Adj[2,7]) + (B_Mat[8,1] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,1] * grad_U[2,1]);
    rTmpVal := u_Seq[2,1] - (rMpcStepAlpha * grad_U[2,1]);
    IF rTmpVal > (u_Seq[1,1] + dU_Max[1]) THEN rTmpVal := u_Seq[1,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[1,1] - dU_Max[1]) THEN rTmpVal := u_Seq[1,1] - dU_Max[1]; END_IF;
    u_Seq[2,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[2,2] := (2.0 * R_Weight[2] * u_Seq[2,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2])) + (B_Mat[1,2] * lambda_Adj[2,1]) + (B_Mat[2,2] * lambda_Adj[2,2]) + (B_Mat[3,2] * lambda_Adj[2,3]) + (B_Mat[4,2] * lambda_Adj[2,4]) + (B_Mat[5,2] * lambda_Adj[2,5]) + (B_Mat[6,2] * lambda_Adj[2,6]) + (B_Mat[7,2] * lambda_Adj[2,7]) + (B_Mat[8,2] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,2] * grad_U[2,2]);
    rTmpVal := u_Seq[2,2] - (rMpcStepAlpha * grad_U[2,2]);
    IF rTmpVal > (u_Seq[1,2] + dU_Max[2]) THEN rTmpVal := u_Seq[1,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[1,2] - dU_Max[2]) THEN rTmpVal := u_Seq[1,2] - dU_Max[2]; END_IF;
    u_Seq[2,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[2,3] := (2.0 * R_Weight[3] * u_Seq[2,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3])) + (B_Mat[1,3] * lambda_Adj[2,1]) + (B_Mat[2,3] * lambda_Adj[2,2]) + (B_Mat[3,3] * lambda_Adj[2,3]) + (B_Mat[4,3] * lambda_Adj[2,4]) + (B_Mat[5,3] * lambda_Adj[2,5]) + (B_Mat[6,3] * lambda_Adj[2,6]) + (B_Mat[7,3] * lambda_Adj[2,7]) + (B_Mat[8,3] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,3] * grad_U[2,3]);
    rTmpVal := u_Seq[2,3] - (rMpcStepAlpha * grad_U[2,3]);
    IF rTmpVal > (u_Seq[1,3] + dU_Max[3]) THEN rTmpVal := u_Seq[1,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[1,3] - dU_Max[3]) THEN rTmpVal := u_Seq[1,3] - dU_Max[3]; END_IF;
    u_Seq[2,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[2,4] := (2.0 * R_Weight[4] * u_Seq[2,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4])) + (B_Mat[1,4] * lambda_Adj[2,1]) + (B_Mat[2,4] * lambda_Adj[2,2]) + (B_Mat[3,4] * lambda_Adj[2,3]) + (B_Mat[4,4] * lambda_Adj[2,4]) + (B_Mat[5,4] * lambda_Adj[2,5]) + (B_Mat[6,4] * lambda_Adj[2,6]) + (B_Mat[7,4] * lambda_Adj[2,7]) + (B_Mat[8,4] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,4] * grad_U[2,4]);
    rTmpVal := u_Seq[2,4] - (rMpcStepAlpha * grad_U[2,4]);
    IF rTmpVal > (u_Seq[1,4] + dU_Max[4]) THEN rTmpVal := u_Seq[1,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[1,4] - dU_Max[4]) THEN rTmpVal := u_Seq[1,4] - dU_Max[4]; END_IF;
    u_Seq[2,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[2,5] := (2.0 * R_Weight[5] * u_Seq[2,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5])) + (B_Mat[1,5] * lambda_Adj[2,1]) + (B_Mat[2,5] * lambda_Adj[2,2]) + (B_Mat[3,5] * lambda_Adj[2,3]) + (B_Mat[4,5] * lambda_Adj[2,4]) + (B_Mat[5,5] * lambda_Adj[2,5]) + (B_Mat[6,5] * lambda_Adj[2,6]) + (B_Mat[7,5] * lambda_Adj[2,7]) + (B_Mat[8,5] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,5] * grad_U[2,5]);
    rTmpVal := u_Seq[2,5] - (rMpcStepAlpha * grad_U[2,5]);
    IF rTmpVal > (u_Seq[1,5] + dU_Max[5]) THEN rTmpVal := u_Seq[1,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[1,5] - dU_Max[5]) THEN rTmpVal := u_Seq[1,5] - dU_Max[5]; END_IF;
    u_Seq[2,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[2,6] := (2.0 * R_Weight[6] * u_Seq[2,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6])) + (B_Mat[1,6] * lambda_Adj[2,1]) + (B_Mat[2,6] * lambda_Adj[2,2]) + (B_Mat[3,6] * lambda_Adj[2,3]) + (B_Mat[4,6] * lambda_Adj[2,4]) + (B_Mat[5,6] * lambda_Adj[2,5]) + (B_Mat[6,6] * lambda_Adj[2,6]) + (B_Mat[7,6] * lambda_Adj[2,7]) + (B_Mat[8,6] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,6] * grad_U[2,6]);
    rTmpVal := u_Seq[2,6] - (rMpcStepAlpha * grad_U[2,6]);
    IF rTmpVal > (u_Seq[1,6] + dU_Max[6]) THEN rTmpVal := u_Seq[1,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[1,6] - dU_Max[6]) THEN rTmpVal := u_Seq[1,6] - dU_Max[6]; END_IF;
    u_Seq[2,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[3,1] := (2.0 * R_Weight[1] * u_Seq[3,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1])) + (B_Mat[1,1] * lambda_Adj[3,1]) + (B_Mat[2,1] * lambda_Adj[3,2]) + (B_Mat[3,1] * lambda_Adj[3,3]) + (B_Mat[4,1] * lambda_Adj[3,4]) + (B_Mat[5,1] * lambda_Adj[3,5]) + (B_Mat[6,1] * lambda_Adj[3,6]) + (B_Mat[7,1] * lambda_Adj[3,7]) + (B_Mat[8,1] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,1] * grad_U[3,1]);
    rTmpVal := u_Seq[3,1] - (rMpcStepAlpha * grad_U[3,1]);
    IF rTmpVal > (u_Seq[2,1] + dU_Max[1]) THEN rTmpVal := u_Seq[2,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[2,1] - dU_Max[1]) THEN rTmpVal := u_Seq[2,1] - dU_Max[1]; END_IF;
    u_Seq[3,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[3,2] := (2.0 * R_Weight[2] * u_Seq[3,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2])) + (B_Mat[1,2] * lambda_Adj[3,1]) + (B_Mat[2,2] * lambda_Adj[3,2]) + (B_Mat[3,2] * lambda_Adj[3,3]) + (B_Mat[4,2] * lambda_Adj[3,4]) + (B_Mat[5,2] * lambda_Adj[3,5]) + (B_Mat[6,2] * lambda_Adj[3,6]) + (B_Mat[7,2] * lambda_Adj[3,7]) + (B_Mat[8,2] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,2] * grad_U[3,2]);
    rTmpVal := u_Seq[3,2] - (rMpcStepAlpha * grad_U[3,2]);
    IF rTmpVal > (u_Seq[2,2] + dU_Max[2]) THEN rTmpVal := u_Seq[2,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[2,2] - dU_Max[2]) THEN rTmpVal := u_Seq[2,2] - dU_Max[2]; END_IF;
    u_Seq[3,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[3,3] := (2.0 * R_Weight[3] * u_Seq[3,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3])) + (B_Mat[1,3] * lambda_Adj[3,1]) + (B_Mat[2,3] * lambda_Adj[3,2]) + (B_Mat[3,3] * lambda_Adj[3,3]) + (B_Mat[4,3] * lambda_Adj[3,4]) + (B_Mat[5,3] * lambda_Adj[3,5]) + (B_Mat[6,3] * lambda_Adj[3,6]) + (B_Mat[7,3] * lambda_Adj[3,7]) + (B_Mat[8,3] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,3] * grad_U[3,3]);
    rTmpVal := u_Seq[3,3] - (rMpcStepAlpha * grad_U[3,3]);
    IF rTmpVal > (u_Seq[2,3] + dU_Max[3]) THEN rTmpVal := u_Seq[2,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[2,3] - dU_Max[3]) THEN rTmpVal := u_Seq[2,3] - dU_Max[3]; END_IF;
    u_Seq[3,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[3,4] := (2.0 * R_Weight[4] * u_Seq[3,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4])) + (B_Mat[1,4] * lambda_Adj[3,1]) + (B_Mat[2,4] * lambda_Adj[3,2]) + (B_Mat[3,4] * lambda_Adj[3,3]) + (B_Mat[4,4] * lambda_Adj[3,4]) + (B_Mat[5,4] * lambda_Adj[3,5]) + (B_Mat[6,4] * lambda_Adj[3,6]) + (B_Mat[7,4] * lambda_Adj[3,7]) + (B_Mat[8,4] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,4] * grad_U[3,4]);
    rTmpVal := u_Seq[3,4] - (rMpcStepAlpha * grad_U[3,4]);
    IF rTmpVal > (u_Seq[2,4] + dU_Max[4]) THEN rTmpVal := u_Seq[2,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[2,4] - dU_Max[4]) THEN rTmpVal := u_Seq[2,4] - dU_Max[4]; END_IF;
    u_Seq[3,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[3,5] := (2.0 * R_Weight[5] * u_Seq[3,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5])) + (B_Mat[1,5] * lambda_Adj[3,1]) + (B_Mat[2,5] * lambda_Adj[3,2]) + (B_Mat[3,5] * lambda_Adj[3,3]) + (B_Mat[4,5] * lambda_Adj[3,4]) + (B_Mat[5,5] * lambda_Adj[3,5]) + (B_Mat[6,5] * lambda_Adj[3,6]) + (B_Mat[7,5] * lambda_Adj[3,7]) + (B_Mat[8,5] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,5] * grad_U[3,5]);
    rTmpVal := u_Seq[3,5] - (rMpcStepAlpha * grad_U[3,5]);
    IF rTmpVal > (u_Seq[2,5] + dU_Max[5]) THEN rTmpVal := u_Seq[2,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[2,5] - dU_Max[5]) THEN rTmpVal := u_Seq[2,5] - dU_Max[5]; END_IF;
    u_Seq[3,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[3,6] := (2.0 * R_Weight[6] * u_Seq[3,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6])) + (B_Mat[1,6] * lambda_Adj[3,1]) + (B_Mat[2,6] * lambda_Adj[3,2]) + (B_Mat[3,6] * lambda_Adj[3,3]) + (B_Mat[4,6] * lambda_Adj[3,4]) + (B_Mat[5,6] * lambda_Adj[3,5]) + (B_Mat[6,6] * lambda_Adj[3,6]) + (B_Mat[7,6] * lambda_Adj[3,7]) + (B_Mat[8,6] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,6] * grad_U[3,6]);
    rTmpVal := u_Seq[3,6] - (rMpcStepAlpha * grad_U[3,6]);
    IF rTmpVal > (u_Seq[2,6] + dU_Max[6]) THEN rTmpVal := u_Seq[2,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[2,6] - dU_Max[6]) THEN rTmpVal := u_Seq[2,6] - dU_Max[6]; END_IF;
    u_Seq[3,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[4,1] := (2.0 * R_Weight[1] * u_Seq[4,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1])) + (B_Mat[1,1] * lambda_Adj[4,1]) + (B_Mat[2,1] * lambda_Adj[4,2]) + (B_Mat[3,1] * lambda_Adj[4,3]) + (B_Mat[4,1] * lambda_Adj[4,4]) + (B_Mat[5,1] * lambda_Adj[4,5]) + (B_Mat[6,1] * lambda_Adj[4,6]) + (B_Mat[7,1] * lambda_Adj[4,7]) + (B_Mat[8,1] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,1] * grad_U[4,1]);
    rTmpVal := u_Seq[4,1] - (rMpcStepAlpha * grad_U[4,1]);
    IF rTmpVal > (u_Seq[3,1] + dU_Max[1]) THEN rTmpVal := u_Seq[3,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[3,1] - dU_Max[1]) THEN rTmpVal := u_Seq[3,1] - dU_Max[1]; END_IF;
    u_Seq[4,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[4,2] := (2.0 * R_Weight[2] * u_Seq[4,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2])) + (B_Mat[1,2] * lambda_Adj[4,1]) + (B_Mat[2,2] * lambda_Adj[4,2]) + (B_Mat[3,2] * lambda_Adj[4,3]) + (B_Mat[4,2] * lambda_Adj[4,4]) + (B_Mat[5,2] * lambda_Adj[4,5]) + (B_Mat[6,2] * lambda_Adj[4,6]) + (B_Mat[7,2] * lambda_Adj[4,7]) + (B_Mat[8,2] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,2] * grad_U[4,2]);
    rTmpVal := u_Seq[4,2] - (rMpcStepAlpha * grad_U[4,2]);
    IF rTmpVal > (u_Seq[3,2] + dU_Max[2]) THEN rTmpVal := u_Seq[3,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[3,2] - dU_Max[2]) THEN rTmpVal := u_Seq[3,2] - dU_Max[2]; END_IF;
    u_Seq[4,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[4,3] := (2.0 * R_Weight[3] * u_Seq[4,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3])) + (B_Mat[1,3] * lambda_Adj[4,1]) + (B_Mat[2,3] * lambda_Adj[4,2]) + (B_Mat[3,3] * lambda_Adj[4,3]) + (B_Mat[4,3] * lambda_Adj[4,4]) + (B_Mat[5,3] * lambda_Adj[4,5]) + (B_Mat[6,3] * lambda_Adj[4,6]) + (B_Mat[7,3] * lambda_Adj[4,7]) + (B_Mat[8,3] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,3] * grad_U[4,3]);
    rTmpVal := u_Seq[4,3] - (rMpcStepAlpha * grad_U[4,3]);
    IF rTmpVal > (u_Seq[3,3] + dU_Max[3]) THEN rTmpVal := u_Seq[3,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[3,3] - dU_Max[3]) THEN rTmpVal := u_Seq[3,3] - dU_Max[3]; END_IF;
    u_Seq[4,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[4,4] := (2.0 * R_Weight[4] * u_Seq[4,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4])) + (B_Mat[1,4] * lambda_Adj[4,1]) + (B_Mat[2,4] * lambda_Adj[4,2]) + (B_Mat[3,4] * lambda_Adj[4,3]) + (B_Mat[4,4] * lambda_Adj[4,4]) + (B_Mat[5,4] * lambda_Adj[4,5]) + (B_Mat[6,4] * lambda_Adj[4,6]) + (B_Mat[7,4] * lambda_Adj[4,7]) + (B_Mat[8,4] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,4] * grad_U[4,4]);
    rTmpVal := u_Seq[4,4] - (rMpcStepAlpha * grad_U[4,4]);
    IF rTmpVal > (u_Seq[3,4] + dU_Max[4]) THEN rTmpVal := u_Seq[3,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[3,4] - dU_Max[4]) THEN rTmpVal := u_Seq[3,4] - dU_Max[4]; END_IF;
    u_Seq[4,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[4,5] := (2.0 * R_Weight[5] * u_Seq[4,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5])) + (B_Mat[1,5] * lambda_Adj[4,1]) + (B_Mat[2,5] * lambda_Adj[4,2]) + (B_Mat[3,5] * lambda_Adj[4,3]) + (B_Mat[4,5] * lambda_Adj[4,4]) + (B_Mat[5,5] * lambda_Adj[4,5]) + (B_Mat[6,5] * lambda_Adj[4,6]) + (B_Mat[7,5] * lambda_Adj[4,7]) + (B_Mat[8,5] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,5] * grad_U[4,5]);
    rTmpVal := u_Seq[4,5] - (rMpcStepAlpha * grad_U[4,5]);
    IF rTmpVal > (u_Seq[3,5] + dU_Max[5]) THEN rTmpVal := u_Seq[3,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[3,5] - dU_Max[5]) THEN rTmpVal := u_Seq[3,5] - dU_Max[5]; END_IF;
    u_Seq[4,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[4,6] := (2.0 * R_Weight[6] * u_Seq[4,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6])) + (B_Mat[1,6] * lambda_Adj[4,1]) + (B_Mat[2,6] * lambda_Adj[4,2]) + (B_Mat[3,6] * lambda_Adj[4,3]) + (B_Mat[4,6] * lambda_Adj[4,4]) + (B_Mat[5,6] * lambda_Adj[4,5]) + (B_Mat[6,6] * lambda_Adj[4,6]) + (B_Mat[7,6] * lambda_Adj[4,7]) + (B_Mat[8,6] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,6] * grad_U[4,6]);
    rTmpVal := u_Seq[4,6] - (rMpcStepAlpha * grad_U[4,6]);
    IF rTmpVal > (u_Seq[3,6] + dU_Max[6]) THEN rTmpVal := u_Seq[3,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[3,6] - dU_Max[6]) THEN rTmpVal := u_Seq[3,6] - dU_Max[6]; END_IF;
    u_Seq[4,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[5,1] := (2.0 * R_Weight[1] * u_Seq[5,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1])) + (B_Mat[1,1] * lambda_Adj[5,1]) + (B_Mat[2,1] * lambda_Adj[5,2]) + (B_Mat[3,1] * lambda_Adj[5,3]) + (B_Mat[4,1] * lambda_Adj[5,4]) + (B_Mat[5,1] * lambda_Adj[5,5]) + (B_Mat[6,1] * lambda_Adj[5,6]) + (B_Mat[7,1] * lambda_Adj[5,7]) + (B_Mat[8,1] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,1] * grad_U[5,1]);
    rTmpVal := u_Seq[5,1] - (rMpcStepAlpha * grad_U[5,1]);
    IF rTmpVal > (u_Seq[4,1] + dU_Max[1]) THEN rTmpVal := u_Seq[4,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[4,1] - dU_Max[1]) THEN rTmpVal := u_Seq[4,1] - dU_Max[1]; END_IF;
    u_Seq[5,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[5,2] := (2.0 * R_Weight[2] * u_Seq[5,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2])) + (B_Mat[1,2] * lambda_Adj[5,1]) + (B_Mat[2,2] * lambda_Adj[5,2]) + (B_Mat[3,2] * lambda_Adj[5,3]) + (B_Mat[4,2] * lambda_Adj[5,4]) + (B_Mat[5,2] * lambda_Adj[5,5]) + (B_Mat[6,2] * lambda_Adj[5,6]) + (B_Mat[7,2] * lambda_Adj[5,7]) + (B_Mat[8,2] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,2] * grad_U[5,2]);
    rTmpVal := u_Seq[5,2] - (rMpcStepAlpha * grad_U[5,2]);
    IF rTmpVal > (u_Seq[4,2] + dU_Max[2]) THEN rTmpVal := u_Seq[4,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[4,2] - dU_Max[2]) THEN rTmpVal := u_Seq[4,2] - dU_Max[2]; END_IF;
    u_Seq[5,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[5,3] := (2.0 * R_Weight[3] * u_Seq[5,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3])) + (B_Mat[1,3] * lambda_Adj[5,1]) + (B_Mat[2,3] * lambda_Adj[5,2]) + (B_Mat[3,3] * lambda_Adj[5,3]) + (B_Mat[4,3] * lambda_Adj[5,4]) + (B_Mat[5,3] * lambda_Adj[5,5]) + (B_Mat[6,3] * lambda_Adj[5,6]) + (B_Mat[7,3] * lambda_Adj[5,7]) + (B_Mat[8,3] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,3] * grad_U[5,3]);
    rTmpVal := u_Seq[5,3] - (rMpcStepAlpha * grad_U[5,3]);
    IF rTmpVal > (u_Seq[4,3] + dU_Max[3]) THEN rTmpVal := u_Seq[4,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[4,3] - dU_Max[3]) THEN rTmpVal := u_Seq[4,3] - dU_Max[3]; END_IF;
    u_Seq[5,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[5,4] := (2.0 * R_Weight[4] * u_Seq[5,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4])) + (B_Mat[1,4] * lambda_Adj[5,1]) + (B_Mat[2,4] * lambda_Adj[5,2]) + (B_Mat[3,4] * lambda_Adj[5,3]) + (B_Mat[4,4] * lambda_Adj[5,4]) + (B_Mat[5,4] * lambda_Adj[5,5]) + (B_Mat[6,4] * lambda_Adj[5,6]) + (B_Mat[7,4] * lambda_Adj[5,7]) + (B_Mat[8,4] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,4] * grad_U[5,4]);
    rTmpVal := u_Seq[5,4] - (rMpcStepAlpha * grad_U[5,4]);
    IF rTmpVal > (u_Seq[4,4] + dU_Max[4]) THEN rTmpVal := u_Seq[4,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[4,4] - dU_Max[4]) THEN rTmpVal := u_Seq[4,4] - dU_Max[4]; END_IF;
    u_Seq[5,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[5,5] := (2.0 * R_Weight[5] * u_Seq[5,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5])) + (B_Mat[1,5] * lambda_Adj[5,1]) + (B_Mat[2,5] * lambda_Adj[5,2]) + (B_Mat[3,5] * lambda_Adj[5,3]) + (B_Mat[4,5] * lambda_Adj[5,4]) + (B_Mat[5,5] * lambda_Adj[5,5]) + (B_Mat[6,5] * lambda_Adj[5,6]) + (B_Mat[7,5] * lambda_Adj[5,7]) + (B_Mat[8,5] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,5] * grad_U[5,5]);
    rTmpVal := u_Seq[5,5] - (rMpcStepAlpha * grad_U[5,5]);
    IF rTmpVal > (u_Seq[4,5] + dU_Max[5]) THEN rTmpVal := u_Seq[4,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[4,5] - dU_Max[5]) THEN rTmpVal := u_Seq[4,5] - dU_Max[5]; END_IF;
    u_Seq[5,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[5,6] := (2.0 * R_Weight[6] * u_Seq[5,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6])) + (B_Mat[1,6] * lambda_Adj[5,1]) + (B_Mat[2,6] * lambda_Adj[5,2]) + (B_Mat[3,6] * lambda_Adj[5,3]) + (B_Mat[4,6] * lambda_Adj[5,4]) + (B_Mat[5,6] * lambda_Adj[5,5]) + (B_Mat[6,6] * lambda_Adj[5,6]) + (B_Mat[7,6] * lambda_Adj[5,7]) + (B_Mat[8,6] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,6] * grad_U[5,6]);
    rTmpVal := u_Seq[5,6] - (rMpcStepAlpha * grad_U[5,6]);
    IF rTmpVal > (u_Seq[4,6] + dU_Max[6]) THEN rTmpVal := u_Seq[4,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[4,6] - dU_Max[6]) THEN rTmpVal := u_Seq[4,6] - dU_Max[6]; END_IF;
    u_Seq[5,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[6,1] := (2.0 * R_Weight[1] * u_Seq[6,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1])) + (B_Mat[1,1] * lambda_Adj[6,1]) + (B_Mat[2,1] * lambda_Adj[6,2]) + (B_Mat[3,1] * lambda_Adj[6,3]) + (B_Mat[4,1] * lambda_Adj[6,4]) + (B_Mat[5,1] * lambda_Adj[6,5]) + (B_Mat[6,1] * lambda_Adj[6,6]) + (B_Mat[7,1] * lambda_Adj[6,7]) + (B_Mat[8,1] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,1] * grad_U[6,1]);
    rTmpVal := u_Seq[6,1] - (rMpcStepAlpha * grad_U[6,1]);
    IF rTmpVal > (u_Seq[5,1] + dU_Max[1]) THEN rTmpVal := u_Seq[5,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[5,1] - dU_Max[1]) THEN rTmpVal := u_Seq[5,1] - dU_Max[1]; END_IF;
    u_Seq[6,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[6,2] := (2.0 * R_Weight[2] * u_Seq[6,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2])) + (B_Mat[1,2] * lambda_Adj[6,1]) + (B_Mat[2,2] * lambda_Adj[6,2]) + (B_Mat[3,2] * lambda_Adj[6,3]) + (B_Mat[4,2] * lambda_Adj[6,4]) + (B_Mat[5,2] * lambda_Adj[6,5]) + (B_Mat[6,2] * lambda_Adj[6,6]) + (B_Mat[7,2] * lambda_Adj[6,7]) + (B_Mat[8,2] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,2] * grad_U[6,2]);
    rTmpVal := u_Seq[6,2] - (rMpcStepAlpha * grad_U[6,2]);
    IF rTmpVal > (u_Seq[5,2] + dU_Max[2]) THEN rTmpVal := u_Seq[5,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[5,2] - dU_Max[2]) THEN rTmpVal := u_Seq[5,2] - dU_Max[2]; END_IF;
    u_Seq[6,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[6,3] := (2.0 * R_Weight[3] * u_Seq[6,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3])) + (B_Mat[1,3] * lambda_Adj[6,1]) + (B_Mat[2,3] * lambda_Adj[6,2]) + (B_Mat[3,3] * lambda_Adj[6,3]) + (B_Mat[4,3] * lambda_Adj[6,4]) + (B_Mat[5,3] * lambda_Adj[6,5]) + (B_Mat[6,3] * lambda_Adj[6,6]) + (B_Mat[7,3] * lambda_Adj[6,7]) + (B_Mat[8,3] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,3] * grad_U[6,3]);
    rTmpVal := u_Seq[6,3] - (rMpcStepAlpha * grad_U[6,3]);
    IF rTmpVal > (u_Seq[5,3] + dU_Max[3]) THEN rTmpVal := u_Seq[5,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[5,3] - dU_Max[3]) THEN rTmpVal := u_Seq[5,3] - dU_Max[3]; END_IF;
    u_Seq[6,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[6,4] := (2.0 * R_Weight[4] * u_Seq[6,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4])) + (B_Mat[1,4] * lambda_Adj[6,1]) + (B_Mat[2,4] * lambda_Adj[6,2]) + (B_Mat[3,4] * lambda_Adj[6,3]) + (B_Mat[4,4] * lambda_Adj[6,4]) + (B_Mat[5,4] * lambda_Adj[6,5]) + (B_Mat[6,4] * lambda_Adj[6,6]) + (B_Mat[7,4] * lambda_Adj[6,7]) + (B_Mat[8,4] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,4] * grad_U[6,4]);
    rTmpVal := u_Seq[6,4] - (rMpcStepAlpha * grad_U[6,4]);
    IF rTmpVal > (u_Seq[5,4] + dU_Max[4]) THEN rTmpVal := u_Seq[5,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[5,4] - dU_Max[4]) THEN rTmpVal := u_Seq[5,4] - dU_Max[4]; END_IF;
    u_Seq[6,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[6,5] := (2.0 * R_Weight[5] * u_Seq[6,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5])) + (B_Mat[1,5] * lambda_Adj[6,1]) + (B_Mat[2,5] * lambda_Adj[6,2]) + (B_Mat[3,5] * lambda_Adj[6,3]) + (B_Mat[4,5] * lambda_Adj[6,4]) + (B_Mat[5,5] * lambda_Adj[6,5]) + (B_Mat[6,5] * lambda_Adj[6,6]) + (B_Mat[7,5] * lambda_Adj[6,7]) + (B_Mat[8,5] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,5] * grad_U[6,5]);
    rTmpVal := u_Seq[6,5] - (rMpcStepAlpha * grad_U[6,5]);
    IF rTmpVal > (u_Seq[5,5] + dU_Max[5]) THEN rTmpVal := u_Seq[5,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[5,5] - dU_Max[5]) THEN rTmpVal := u_Seq[5,5] - dU_Max[5]; END_IF;
    u_Seq[6,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[6,6] := (2.0 * R_Weight[6] * u_Seq[6,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6])) + (B_Mat[1,6] * lambda_Adj[6,1]) + (B_Mat[2,6] * lambda_Adj[6,2]) + (B_Mat[3,6] * lambda_Adj[6,3]) + (B_Mat[4,6] * lambda_Adj[6,4]) + (B_Mat[5,6] * lambda_Adj[6,5]) + (B_Mat[6,6] * lambda_Adj[6,6]) + (B_Mat[7,6] * lambda_Adj[6,7]) + (B_Mat[8,6] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,6] * grad_U[6,6]);
    rTmpVal := u_Seq[6,6] - (rMpcStepAlpha * grad_U[6,6]);
    IF rTmpVal > (u_Seq[5,6] + dU_Max[6]) THEN rTmpVal := u_Seq[5,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[5,6] - dU_Max[6]) THEN rTmpVal := u_Seq[5,6] - dU_Max[6]; END_IF;
    u_Seq[6,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[7,1] := (2.0 * R_Weight[1] * u_Seq[7,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1])) + (B_Mat[1,1] * lambda_Adj[7,1]) + (B_Mat[2,1] * lambda_Adj[7,2]) + (B_Mat[3,1] * lambda_Adj[7,3]) + (B_Mat[4,1] * lambda_Adj[7,4]) + (B_Mat[5,1] * lambda_Adj[7,5]) + (B_Mat[6,1] * lambda_Adj[7,6]) + (B_Mat[7,1] * lambda_Adj[7,7]) + (B_Mat[8,1] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,1] * grad_U[7,1]);
    rTmpVal := u_Seq[7,1] - (rMpcStepAlpha * grad_U[7,1]);
    IF rTmpVal > (u_Seq[6,1] + dU_Max[1]) THEN rTmpVal := u_Seq[6,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[6,1] - dU_Max[1]) THEN rTmpVal := u_Seq[6,1] - dU_Max[1]; END_IF;
    u_Seq[7,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[7,2] := (2.0 * R_Weight[2] * u_Seq[7,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2])) + (B_Mat[1,2] * lambda_Adj[7,1]) + (B_Mat[2,2] * lambda_Adj[7,2]) + (B_Mat[3,2] * lambda_Adj[7,3]) + (B_Mat[4,2] * lambda_Adj[7,4]) + (B_Mat[5,2] * lambda_Adj[7,5]) + (B_Mat[6,2] * lambda_Adj[7,6]) + (B_Mat[7,2] * lambda_Adj[7,7]) + (B_Mat[8,2] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,2] * grad_U[7,2]);
    rTmpVal := u_Seq[7,2] - (rMpcStepAlpha * grad_U[7,2]);
    IF rTmpVal > (u_Seq[6,2] + dU_Max[2]) THEN rTmpVal := u_Seq[6,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[6,2] - dU_Max[2]) THEN rTmpVal := u_Seq[6,2] - dU_Max[2]; END_IF;
    u_Seq[7,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[7,3] := (2.0 * R_Weight[3] * u_Seq[7,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3])) + (B_Mat[1,3] * lambda_Adj[7,1]) + (B_Mat[2,3] * lambda_Adj[7,2]) + (B_Mat[3,3] * lambda_Adj[7,3]) + (B_Mat[4,3] * lambda_Adj[7,4]) + (B_Mat[5,3] * lambda_Adj[7,5]) + (B_Mat[6,3] * lambda_Adj[7,6]) + (B_Mat[7,3] * lambda_Adj[7,7]) + (B_Mat[8,3] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,3] * grad_U[7,3]);
    rTmpVal := u_Seq[7,3] - (rMpcStepAlpha * grad_U[7,3]);
    IF rTmpVal > (u_Seq[6,3] + dU_Max[3]) THEN rTmpVal := u_Seq[6,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[6,3] - dU_Max[3]) THEN rTmpVal := u_Seq[6,3] - dU_Max[3]; END_IF;
    u_Seq[7,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[7,4] := (2.0 * R_Weight[4] * u_Seq[7,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4])) + (B_Mat[1,4] * lambda_Adj[7,1]) + (B_Mat[2,4] * lambda_Adj[7,2]) + (B_Mat[3,4] * lambda_Adj[7,3]) + (B_Mat[4,4] * lambda_Adj[7,4]) + (B_Mat[5,4] * lambda_Adj[7,5]) + (B_Mat[6,4] * lambda_Adj[7,6]) + (B_Mat[7,4] * lambda_Adj[7,7]) + (B_Mat[8,4] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,4] * grad_U[7,4]);
    rTmpVal := u_Seq[7,4] - (rMpcStepAlpha * grad_U[7,4]);
    IF rTmpVal > (u_Seq[6,4] + dU_Max[4]) THEN rTmpVal := u_Seq[6,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[6,4] - dU_Max[4]) THEN rTmpVal := u_Seq[6,4] - dU_Max[4]; END_IF;
    u_Seq[7,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[7,5] := (2.0 * R_Weight[5] * u_Seq[7,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5])) + (B_Mat[1,5] * lambda_Adj[7,1]) + (B_Mat[2,5] * lambda_Adj[7,2]) + (B_Mat[3,5] * lambda_Adj[7,3]) + (B_Mat[4,5] * lambda_Adj[7,4]) + (B_Mat[5,5] * lambda_Adj[7,5]) + (B_Mat[6,5] * lambda_Adj[7,6]) + (B_Mat[7,5] * lambda_Adj[7,7]) + (B_Mat[8,5] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,5] * grad_U[7,5]);
    rTmpVal := u_Seq[7,5] - (rMpcStepAlpha * grad_U[7,5]);
    IF rTmpVal > (u_Seq[6,5] + dU_Max[5]) THEN rTmpVal := u_Seq[6,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[6,5] - dU_Max[5]) THEN rTmpVal := u_Seq[6,5] - dU_Max[5]; END_IF;
    u_Seq[7,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[7,6] := (2.0 * R_Weight[6] * u_Seq[7,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6])) + (B_Mat[1,6] * lambda_Adj[7,1]) + (B_Mat[2,6] * lambda_Adj[7,2]) + (B_Mat[3,6] * lambda_Adj[7,3]) + (B_Mat[4,6] * lambda_Adj[7,4]) + (B_Mat[5,6] * lambda_Adj[7,5]) + (B_Mat[6,6] * lambda_Adj[7,6]) + (B_Mat[7,6] * lambda_Adj[7,7]) + (B_Mat[8,6] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,6] * grad_U[7,6]);
    rTmpVal := u_Seq[7,6] - (rMpcStepAlpha * grad_U[7,6]);
    IF rTmpVal > (u_Seq[6,6] + dU_Max[6]) THEN rTmpVal := u_Seq[6,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[6,6] - dU_Max[6]) THEN rTmpVal := u_Seq[6,6] - dU_Max[6]; END_IF;
    u_Seq[7,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[8,1] := (2.0 * R_Weight[1] * u_Seq[8,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1])) + (B_Mat[1,1] * lambda_Adj[8,1]) + (B_Mat[2,1] * lambda_Adj[8,2]) + (B_Mat[3,1] * lambda_Adj[8,3]) + (B_Mat[4,1] * lambda_Adj[8,4]) + (B_Mat[5,1] * lambda_Adj[8,5]) + (B_Mat[6,1] * lambda_Adj[8,6]) + (B_Mat[7,1] * lambda_Adj[8,7]) + (B_Mat[8,1] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,1] * grad_U[8,1]);
    rTmpVal := u_Seq[8,1] - (rMpcStepAlpha * grad_U[8,1]);
    IF rTmpVal > (u_Seq[7,1] + dU_Max[1]) THEN rTmpVal := u_Seq[7,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[7,1] - dU_Max[1]) THEN rTmpVal := u_Seq[7,1] - dU_Max[1]; END_IF;
    u_Seq[8,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[8,2] := (2.0 * R_Weight[2] * u_Seq[8,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2])) + (B_Mat[1,2] * lambda_Adj[8,1]) + (B_Mat[2,2] * lambda_Adj[8,2]) + (B_Mat[3,2] * lambda_Adj[8,3]) + (B_Mat[4,2] * lambda_Adj[8,4]) + (B_Mat[5,2] * lambda_Adj[8,5]) + (B_Mat[6,2] * lambda_Adj[8,6]) + (B_Mat[7,2] * lambda_Adj[8,7]) + (B_Mat[8,2] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,2] * grad_U[8,2]);
    rTmpVal := u_Seq[8,2] - (rMpcStepAlpha * grad_U[8,2]);
    IF rTmpVal > (u_Seq[7,2] + dU_Max[2]) THEN rTmpVal := u_Seq[7,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[7,2] - dU_Max[2]) THEN rTmpVal := u_Seq[7,2] - dU_Max[2]; END_IF;
    u_Seq[8,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[8,3] := (2.0 * R_Weight[3] * u_Seq[8,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3])) + (B_Mat[1,3] * lambda_Adj[8,1]) + (B_Mat[2,3] * lambda_Adj[8,2]) + (B_Mat[3,3] * lambda_Adj[8,3]) + (B_Mat[4,3] * lambda_Adj[8,4]) + (B_Mat[5,3] * lambda_Adj[8,5]) + (B_Mat[6,3] * lambda_Adj[8,6]) + (B_Mat[7,3] * lambda_Adj[8,7]) + (B_Mat[8,3] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,3] * grad_U[8,3]);
    rTmpVal := u_Seq[8,3] - (rMpcStepAlpha * grad_U[8,3]);
    IF rTmpVal > (u_Seq[7,3] + dU_Max[3]) THEN rTmpVal := u_Seq[7,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[7,3] - dU_Max[3]) THEN rTmpVal := u_Seq[7,3] - dU_Max[3]; END_IF;
    u_Seq[8,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[8,4] := (2.0 * R_Weight[4] * u_Seq[8,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4])) + (B_Mat[1,4] * lambda_Adj[8,1]) + (B_Mat[2,4] * lambda_Adj[8,2]) + (B_Mat[3,4] * lambda_Adj[8,3]) + (B_Mat[4,4] * lambda_Adj[8,4]) + (B_Mat[5,4] * lambda_Adj[8,5]) + (B_Mat[6,4] * lambda_Adj[8,6]) + (B_Mat[7,4] * lambda_Adj[8,7]) + (B_Mat[8,4] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,4] * grad_U[8,4]);
    rTmpVal := u_Seq[8,4] - (rMpcStepAlpha * grad_U[8,4]);
    IF rTmpVal > (u_Seq[7,4] + dU_Max[4]) THEN rTmpVal := u_Seq[7,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[7,4] - dU_Max[4]) THEN rTmpVal := u_Seq[7,4] - dU_Max[4]; END_IF;
    u_Seq[8,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[8,5] := (2.0 * R_Weight[5] * u_Seq[8,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5])) + (B_Mat[1,5] * lambda_Adj[8,1]) + (B_Mat[2,5] * lambda_Adj[8,2]) + (B_Mat[3,5] * lambda_Adj[8,3]) + (B_Mat[4,5] * lambda_Adj[8,4]) + (B_Mat[5,5] * lambda_Adj[8,5]) + (B_Mat[6,5] * lambda_Adj[8,6]) + (B_Mat[7,5] * lambda_Adj[8,7]) + (B_Mat[8,5] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,5] * grad_U[8,5]);
    rTmpVal := u_Seq[8,5] - (rMpcStepAlpha * grad_U[8,5]);
    IF rTmpVal > (u_Seq[7,5] + dU_Max[5]) THEN rTmpVal := u_Seq[7,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[7,5] - dU_Max[5]) THEN rTmpVal := u_Seq[7,5] - dU_Max[5]; END_IF;
    u_Seq[8,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[8,6] := (2.0 * R_Weight[6] * u_Seq[8,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6])) + (B_Mat[1,6] * lambda_Adj[8,1]) + (B_Mat[2,6] * lambda_Adj[8,2]) + (B_Mat[3,6] * lambda_Adj[8,3]) + (B_Mat[4,6] * lambda_Adj[8,4]) + (B_Mat[5,6] * lambda_Adj[8,5]) + (B_Mat[6,6] * lambda_Adj[8,6]) + (B_Mat[7,6] * lambda_Adj[8,7]) + (B_Mat[8,6] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,6] * grad_U[8,6]);
    rTmpVal := u_Seq[8,6] - (rMpcStepAlpha * grad_U[8,6]);
    IF rTmpVal > (u_Seq[7,6] + dU_Max[6]) THEN rTmpVal := u_Seq[7,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[7,6] - dU_Max[6]) THEN rTmpVal := u_Seq[7,6] - dU_Max[6]; END_IF;
    u_Seq[8,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);

    (* -------------------------------------------------------------------- *)
    (* MPC PROJECTED GRADIENT DESCENT ITERATION 2 OF 3 (UNROLLED N=8)     *)
    (* -------------------------------------------------------------------- *)
    rMpcCostCurr := 0.0;
    rMpcGradNorm := 0.0;

    (* Forward State Rollout Step k=1 *)
    x_Pred[1,1] := (A_Mat[1,1] * x_State[1]) + (A_Mat[1,2] * x_State[2]) + (A_Mat[1,3] * x_State[3]) + (A_Mat[1,4] * x_State[4]) + (A_Mat[1,5] * x_State[5]) + (A_Mat[1,6] * x_State[6]) + (A_Mat[1,7] * x_State[7]) + (A_Mat[1,8] * x_State[8]) + (B_Mat[1,1] * u_Seq[1,1]) + (B_Mat[1,2] * u_Seq[1,2]) + (B_Mat[1,3] * u_Seq[1,3]) + (B_Mat[1,4] * u_Seq[1,4]) + (B_Mat[1,5] * u_Seq[1,5]) + (B_Mat[1,6] * u_Seq[1,6]);
    x_Pred[1,2] := (A_Mat[2,1] * x_State[1]) + (A_Mat[2,2] * x_State[2]) + (A_Mat[2,3] * x_State[3]) + (A_Mat[2,4] * x_State[4]) + (A_Mat[2,5] * x_State[5]) + (A_Mat[2,6] * x_State[6]) + (A_Mat[2,7] * x_State[7]) + (A_Mat[2,8] * x_State[8]) + (B_Mat[2,1] * u_Seq[1,1]) + (B_Mat[2,2] * u_Seq[1,2]) + (B_Mat[2,3] * u_Seq[1,3]) + (B_Mat[2,4] * u_Seq[1,4]) + (B_Mat[2,5] * u_Seq[1,5]) + (B_Mat[2,6] * u_Seq[1,6]);
    x_Pred[1,3] := (A_Mat[3,1] * x_State[1]) + (A_Mat[3,2] * x_State[2]) + (A_Mat[3,3] * x_State[3]) + (A_Mat[3,4] * x_State[4]) + (A_Mat[3,5] * x_State[5]) + (A_Mat[3,6] * x_State[6]) + (A_Mat[3,7] * x_State[7]) + (A_Mat[3,8] * x_State[8]) + (B_Mat[3,1] * u_Seq[1,1]) + (B_Mat[3,2] * u_Seq[1,2]) + (B_Mat[3,3] * u_Seq[1,3]) + (B_Mat[3,4] * u_Seq[1,4]) + (B_Mat[3,5] * u_Seq[1,5]) + (B_Mat[3,6] * u_Seq[1,6]);
    x_Pred[1,4] := (A_Mat[4,1] * x_State[1]) + (A_Mat[4,2] * x_State[2]) + (A_Mat[4,3] * x_State[3]) + (A_Mat[4,4] * x_State[4]) + (A_Mat[4,5] * x_State[5]) + (A_Mat[4,6] * x_State[6]) + (A_Mat[4,7] * x_State[7]) + (A_Mat[4,8] * x_State[8]) + (B_Mat[4,1] * u_Seq[1,1]) + (B_Mat[4,2] * u_Seq[1,2]) + (B_Mat[4,3] * u_Seq[1,3]) + (B_Mat[4,4] * u_Seq[1,4]) + (B_Mat[4,5] * u_Seq[1,5]) + (B_Mat[4,6] * u_Seq[1,6]);
    x_Pred[1,5] := (A_Mat[5,1] * x_State[1]) + (A_Mat[5,2] * x_State[2]) + (A_Mat[5,3] * x_State[3]) + (A_Mat[5,4] * x_State[4]) + (A_Mat[5,5] * x_State[5]) + (A_Mat[5,6] * x_State[6]) + (A_Mat[5,7] * x_State[7]) + (A_Mat[5,8] * x_State[8]) + (B_Mat[5,1] * u_Seq[1,1]) + (B_Mat[5,2] * u_Seq[1,2]) + (B_Mat[5,3] * u_Seq[1,3]) + (B_Mat[5,4] * u_Seq[1,4]) + (B_Mat[5,5] * u_Seq[1,5]) + (B_Mat[5,6] * u_Seq[1,6]);
    x_Pred[1,6] := (A_Mat[6,1] * x_State[1]) + (A_Mat[6,2] * x_State[2]) + (A_Mat[6,3] * x_State[3]) + (A_Mat[6,4] * x_State[4]) + (A_Mat[6,5] * x_State[5]) + (A_Mat[6,6] * x_State[6]) + (A_Mat[6,7] * x_State[7]) + (A_Mat[6,8] * x_State[8]) + (B_Mat[6,1] * u_Seq[1,1]) + (B_Mat[6,2] * u_Seq[1,2]) + (B_Mat[6,3] * u_Seq[1,3]) + (B_Mat[6,4] * u_Seq[1,4]) + (B_Mat[6,5] * u_Seq[1,5]) + (B_Mat[6,6] * u_Seq[1,6]);
    x_Pred[1,7] := (A_Mat[7,1] * x_State[1]) + (A_Mat[7,2] * x_State[2]) + (A_Mat[7,3] * x_State[3]) + (A_Mat[7,4] * x_State[4]) + (A_Mat[7,5] * x_State[5]) + (A_Mat[7,6] * x_State[6]) + (A_Mat[7,7] * x_State[7]) + (A_Mat[7,8] * x_State[8]) + (B_Mat[7,1] * u_Seq[1,1]) + (B_Mat[7,2] * u_Seq[1,2]) + (B_Mat[7,3] * u_Seq[1,3]) + (B_Mat[7,4] * u_Seq[1,4]) + (B_Mat[7,5] * u_Seq[1,5]) + (B_Mat[7,6] * u_Seq[1,6]);
    x_Pred[1,8] := (A_Mat[8,1] * x_State[1]) + (A_Mat[8,2] * x_State[2]) + (A_Mat[8,3] * x_State[3]) + (A_Mat[8,4] * x_State[4]) + (A_Mat[8,5] * x_State[5]) + (A_Mat[8,6] * x_State[6]) + (A_Mat[8,7] * x_State[7]) + (A_Mat[8,8] * x_State[8]) + (B_Mat[8,1] * u_Seq[1,1]) + (B_Mat[8,2] * u_Seq[1,2]) + (B_Mat[8,3] * u_Seq[1,3]) + (B_Mat[8,4] * u_Seq[1,4]) + (B_Mat[8,5] * u_Seq[1,5]) + (B_Mat[8,6] * u_Seq[1,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[1,1] - x_Ref[1,1]) * (x_Pred[1,1] - x_Ref[1,1])) + (Q_Weight[2] * (x_Pred[1,2] - x_Ref[1,2]) * (x_Pred[1,2] - x_Ref[1,2])) + (Q_Weight[3] * (x_Pred[1,3] - x_Ref[1,3]) * (x_Pred[1,3] - x_Ref[1,3])) + (Q_Weight[4] * (x_Pred[1,4] - x_Ref[1,4]) * (x_Pred[1,4] - x_Ref[1,4])) + (Q_Weight[5] * (x_Pred[1,5] - x_Ref[1,5]) * (x_Pred[1,5] - x_Ref[1,5])) + (Q_Weight[6] * (x_Pred[1,6] - x_Ref[1,6]) * (x_Pred[1,6] - x_Ref[1,6])) + (Q_Weight[7] * (x_Pred[1,7] - x_Ref[1,7]) * (x_Pred[1,7] - x_Ref[1,7])) + (Q_Weight[8] * (x_Pred[1,8] - x_Ref[1,8]) * (x_Pred[1,8] - x_Ref[1,8]))
                 + (R_Weight[1] * u_Seq[1,1] * u_Seq[1,1]) + (R_Weight[2] * u_Seq[1,2] * u_Seq[1,2]) + (R_Weight[3] * u_Seq[1,3] * u_Seq[1,3]) + (R_Weight[4] * u_Seq[1,4] * u_Seq[1,4]) + (R_Weight[5] * u_Seq[1,5] * u_Seq[1,5]) + (R_Weight[6] * u_Seq[1,6] * u_Seq[1,6])
                 + (R_SlewWeight[1] * (u_Seq[1,1] - u_Prev[1]) * (u_Seq[1,1] - u_Prev[1])) + (R_SlewWeight[2] * (u_Seq[1,2] - u_Prev[2]) * (u_Seq[1,2] - u_Prev[2])) + (R_SlewWeight[3] * (u_Seq[1,3] - u_Prev[3]) * (u_Seq[1,3] - u_Prev[3])) + (R_SlewWeight[4] * (u_Seq[1,4] - u_Prev[4]) * (u_Seq[1,4] - u_Prev[4])) + (R_SlewWeight[5] * (u_Seq[1,5] - u_Prev[5]) * (u_Seq[1,5] - u_Prev[5])) + (R_SlewWeight[6] * (u_Seq[1,6] - u_Prev[6]) * (u_Seq[1,6] - u_Prev[6]));
    (* Forward State Rollout Step k=2 *)
    x_Pred[2,1] := (A_Mat[1,1] * x_Pred[1,1]) + (A_Mat[1,2] * x_Pred[1,2]) + (A_Mat[1,3] * x_Pred[1,3]) + (A_Mat[1,4] * x_Pred[1,4]) + (A_Mat[1,5] * x_Pred[1,5]) + (A_Mat[1,6] * x_Pred[1,6]) + (A_Mat[1,7] * x_Pred[1,7]) + (A_Mat[1,8] * x_Pred[1,8]) + (B_Mat[1,1] * u_Seq[2,1]) + (B_Mat[1,2] * u_Seq[2,2]) + (B_Mat[1,3] * u_Seq[2,3]) + (B_Mat[1,4] * u_Seq[2,4]) + (B_Mat[1,5] * u_Seq[2,5]) + (B_Mat[1,6] * u_Seq[2,6]);
    x_Pred[2,2] := (A_Mat[2,1] * x_Pred[1,1]) + (A_Mat[2,2] * x_Pred[1,2]) + (A_Mat[2,3] * x_Pred[1,3]) + (A_Mat[2,4] * x_Pred[1,4]) + (A_Mat[2,5] * x_Pred[1,5]) + (A_Mat[2,6] * x_Pred[1,6]) + (A_Mat[2,7] * x_Pred[1,7]) + (A_Mat[2,8] * x_Pred[1,8]) + (B_Mat[2,1] * u_Seq[2,1]) + (B_Mat[2,2] * u_Seq[2,2]) + (B_Mat[2,3] * u_Seq[2,3]) + (B_Mat[2,4] * u_Seq[2,4]) + (B_Mat[2,5] * u_Seq[2,5]) + (B_Mat[2,6] * u_Seq[2,6]);
    x_Pred[2,3] := (A_Mat[3,1] * x_Pred[1,1]) + (A_Mat[3,2] * x_Pred[1,2]) + (A_Mat[3,3] * x_Pred[1,3]) + (A_Mat[3,4] * x_Pred[1,4]) + (A_Mat[3,5] * x_Pred[1,5]) + (A_Mat[3,6] * x_Pred[1,6]) + (A_Mat[3,7] * x_Pred[1,7]) + (A_Mat[3,8] * x_Pred[1,8]) + (B_Mat[3,1] * u_Seq[2,1]) + (B_Mat[3,2] * u_Seq[2,2]) + (B_Mat[3,3] * u_Seq[2,3]) + (B_Mat[3,4] * u_Seq[2,4]) + (B_Mat[3,5] * u_Seq[2,5]) + (B_Mat[3,6] * u_Seq[2,6]);
    x_Pred[2,4] := (A_Mat[4,1] * x_Pred[1,1]) + (A_Mat[4,2] * x_Pred[1,2]) + (A_Mat[4,3] * x_Pred[1,3]) + (A_Mat[4,4] * x_Pred[1,4]) + (A_Mat[4,5] * x_Pred[1,5]) + (A_Mat[4,6] * x_Pred[1,6]) + (A_Mat[4,7] * x_Pred[1,7]) + (A_Mat[4,8] * x_Pred[1,8]) + (B_Mat[4,1] * u_Seq[2,1]) + (B_Mat[4,2] * u_Seq[2,2]) + (B_Mat[4,3] * u_Seq[2,3]) + (B_Mat[4,4] * u_Seq[2,4]) + (B_Mat[4,5] * u_Seq[2,5]) + (B_Mat[4,6] * u_Seq[2,6]);
    x_Pred[2,5] := (A_Mat[5,1] * x_Pred[1,1]) + (A_Mat[5,2] * x_Pred[1,2]) + (A_Mat[5,3] * x_Pred[1,3]) + (A_Mat[5,4] * x_Pred[1,4]) + (A_Mat[5,5] * x_Pred[1,5]) + (A_Mat[5,6] * x_Pred[1,6]) + (A_Mat[5,7] * x_Pred[1,7]) + (A_Mat[5,8] * x_Pred[1,8]) + (B_Mat[5,1] * u_Seq[2,1]) + (B_Mat[5,2] * u_Seq[2,2]) + (B_Mat[5,3] * u_Seq[2,3]) + (B_Mat[5,4] * u_Seq[2,4]) + (B_Mat[5,5] * u_Seq[2,5]) + (B_Mat[5,6] * u_Seq[2,6]);
    x_Pred[2,6] := (A_Mat[6,1] * x_Pred[1,1]) + (A_Mat[6,2] * x_Pred[1,2]) + (A_Mat[6,3] * x_Pred[1,3]) + (A_Mat[6,4] * x_Pred[1,4]) + (A_Mat[6,5] * x_Pred[1,5]) + (A_Mat[6,6] * x_Pred[1,6]) + (A_Mat[6,7] * x_Pred[1,7]) + (A_Mat[6,8] * x_Pred[1,8]) + (B_Mat[6,1] * u_Seq[2,1]) + (B_Mat[6,2] * u_Seq[2,2]) + (B_Mat[6,3] * u_Seq[2,3]) + (B_Mat[6,4] * u_Seq[2,4]) + (B_Mat[6,5] * u_Seq[2,5]) + (B_Mat[6,6] * u_Seq[2,6]);
    x_Pred[2,7] := (A_Mat[7,1] * x_Pred[1,1]) + (A_Mat[7,2] * x_Pred[1,2]) + (A_Mat[7,3] * x_Pred[1,3]) + (A_Mat[7,4] * x_Pred[1,4]) + (A_Mat[7,5] * x_Pred[1,5]) + (A_Mat[7,6] * x_Pred[1,6]) + (A_Mat[7,7] * x_Pred[1,7]) + (A_Mat[7,8] * x_Pred[1,8]) + (B_Mat[7,1] * u_Seq[2,1]) + (B_Mat[7,2] * u_Seq[2,2]) + (B_Mat[7,3] * u_Seq[2,3]) + (B_Mat[7,4] * u_Seq[2,4]) + (B_Mat[7,5] * u_Seq[2,5]) + (B_Mat[7,6] * u_Seq[2,6]);
    x_Pred[2,8] := (A_Mat[8,1] * x_Pred[1,1]) + (A_Mat[8,2] * x_Pred[1,2]) + (A_Mat[8,3] * x_Pred[1,3]) + (A_Mat[8,4] * x_Pred[1,4]) + (A_Mat[8,5] * x_Pred[1,5]) + (A_Mat[8,6] * x_Pred[1,6]) + (A_Mat[8,7] * x_Pred[1,7]) + (A_Mat[8,8] * x_Pred[1,8]) + (B_Mat[8,1] * u_Seq[2,1]) + (B_Mat[8,2] * u_Seq[2,2]) + (B_Mat[8,3] * u_Seq[2,3]) + (B_Mat[8,4] * u_Seq[2,4]) + (B_Mat[8,5] * u_Seq[2,5]) + (B_Mat[8,6] * u_Seq[2,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[2,1] - x_Ref[2,1]) * (x_Pred[2,1] - x_Ref[2,1])) + (Q_Weight[2] * (x_Pred[2,2] - x_Ref[2,2]) * (x_Pred[2,2] - x_Ref[2,2])) + (Q_Weight[3] * (x_Pred[2,3] - x_Ref[2,3]) * (x_Pred[2,3] - x_Ref[2,3])) + (Q_Weight[4] * (x_Pred[2,4] - x_Ref[2,4]) * (x_Pred[2,4] - x_Ref[2,4])) + (Q_Weight[5] * (x_Pred[2,5] - x_Ref[2,5]) * (x_Pred[2,5] - x_Ref[2,5])) + (Q_Weight[6] * (x_Pred[2,6] - x_Ref[2,6]) * (x_Pred[2,6] - x_Ref[2,6])) + (Q_Weight[7] * (x_Pred[2,7] - x_Ref[2,7]) * (x_Pred[2,7] - x_Ref[2,7])) + (Q_Weight[8] * (x_Pred[2,8] - x_Ref[2,8]) * (x_Pred[2,8] - x_Ref[2,8]))
                 + (R_Weight[1] * u_Seq[2,1] * u_Seq[2,1]) + (R_Weight[2] * u_Seq[2,2] * u_Seq[2,2]) + (R_Weight[3] * u_Seq[2,3] * u_Seq[2,3]) + (R_Weight[4] * u_Seq[2,4] * u_Seq[2,4]) + (R_Weight[5] * u_Seq[2,5] * u_Seq[2,5]) + (R_Weight[6] * u_Seq[2,6] * u_Seq[2,6])
                 + (R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1]) * (u_Seq[2,1] - u_Seq[1,1])) + (R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2]) * (u_Seq[2,2] - u_Seq[1,2])) + (R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3]) * (u_Seq[2,3] - u_Seq[1,3])) + (R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4]) * (u_Seq[2,4] - u_Seq[1,4])) + (R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5]) * (u_Seq[2,5] - u_Seq[1,5])) + (R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6]) * (u_Seq[2,6] - u_Seq[1,6]));
    (* Forward State Rollout Step k=3 *)
    x_Pred[3,1] := (A_Mat[1,1] * x_Pred[2,1]) + (A_Mat[1,2] * x_Pred[2,2]) + (A_Mat[1,3] * x_Pred[2,3]) + (A_Mat[1,4] * x_Pred[2,4]) + (A_Mat[1,5] * x_Pred[2,5]) + (A_Mat[1,6] * x_Pred[2,6]) + (A_Mat[1,7] * x_Pred[2,7]) + (A_Mat[1,8] * x_Pred[2,8]) + (B_Mat[1,1] * u_Seq[3,1]) + (B_Mat[1,2] * u_Seq[3,2]) + (B_Mat[1,3] * u_Seq[3,3]) + (B_Mat[1,4] * u_Seq[3,4]) + (B_Mat[1,5] * u_Seq[3,5]) + (B_Mat[1,6] * u_Seq[3,6]);
    x_Pred[3,2] := (A_Mat[2,1] * x_Pred[2,1]) + (A_Mat[2,2] * x_Pred[2,2]) + (A_Mat[2,3] * x_Pred[2,3]) + (A_Mat[2,4] * x_Pred[2,4]) + (A_Mat[2,5] * x_Pred[2,5]) + (A_Mat[2,6] * x_Pred[2,6]) + (A_Mat[2,7] * x_Pred[2,7]) + (A_Mat[2,8] * x_Pred[2,8]) + (B_Mat[2,1] * u_Seq[3,1]) + (B_Mat[2,2] * u_Seq[3,2]) + (B_Mat[2,3] * u_Seq[3,3]) + (B_Mat[2,4] * u_Seq[3,4]) + (B_Mat[2,5] * u_Seq[3,5]) + (B_Mat[2,6] * u_Seq[3,6]);
    x_Pred[3,3] := (A_Mat[3,1] * x_Pred[2,1]) + (A_Mat[3,2] * x_Pred[2,2]) + (A_Mat[3,3] * x_Pred[2,3]) + (A_Mat[3,4] * x_Pred[2,4]) + (A_Mat[3,5] * x_Pred[2,5]) + (A_Mat[3,6] * x_Pred[2,6]) + (A_Mat[3,7] * x_Pred[2,7]) + (A_Mat[3,8] * x_Pred[2,8]) + (B_Mat[3,1] * u_Seq[3,1]) + (B_Mat[3,2] * u_Seq[3,2]) + (B_Mat[3,3] * u_Seq[3,3]) + (B_Mat[3,4] * u_Seq[3,4]) + (B_Mat[3,5] * u_Seq[3,5]) + (B_Mat[3,6] * u_Seq[3,6]);
    x_Pred[3,4] := (A_Mat[4,1] * x_Pred[2,1]) + (A_Mat[4,2] * x_Pred[2,2]) + (A_Mat[4,3] * x_Pred[2,3]) + (A_Mat[4,4] * x_Pred[2,4]) + (A_Mat[4,5] * x_Pred[2,5]) + (A_Mat[4,6] * x_Pred[2,6]) + (A_Mat[4,7] * x_Pred[2,7]) + (A_Mat[4,8] * x_Pred[2,8]) + (B_Mat[4,1] * u_Seq[3,1]) + (B_Mat[4,2] * u_Seq[3,2]) + (B_Mat[4,3] * u_Seq[3,3]) + (B_Mat[4,4] * u_Seq[3,4]) + (B_Mat[4,5] * u_Seq[3,5]) + (B_Mat[4,6] * u_Seq[3,6]);
    x_Pred[3,5] := (A_Mat[5,1] * x_Pred[2,1]) + (A_Mat[5,2] * x_Pred[2,2]) + (A_Mat[5,3] * x_Pred[2,3]) + (A_Mat[5,4] * x_Pred[2,4]) + (A_Mat[5,5] * x_Pred[2,5]) + (A_Mat[5,6] * x_Pred[2,6]) + (A_Mat[5,7] * x_Pred[2,7]) + (A_Mat[5,8] * x_Pred[2,8]) + (B_Mat[5,1] * u_Seq[3,1]) + (B_Mat[5,2] * u_Seq[3,2]) + (B_Mat[5,3] * u_Seq[3,3]) + (B_Mat[5,4] * u_Seq[3,4]) + (B_Mat[5,5] * u_Seq[3,5]) + (B_Mat[5,6] * u_Seq[3,6]);
    x_Pred[3,6] := (A_Mat[6,1] * x_Pred[2,1]) + (A_Mat[6,2] * x_Pred[2,2]) + (A_Mat[6,3] * x_Pred[2,3]) + (A_Mat[6,4] * x_Pred[2,4]) + (A_Mat[6,5] * x_Pred[2,5]) + (A_Mat[6,6] * x_Pred[2,6]) + (A_Mat[6,7] * x_Pred[2,7]) + (A_Mat[6,8] * x_Pred[2,8]) + (B_Mat[6,1] * u_Seq[3,1]) + (B_Mat[6,2] * u_Seq[3,2]) + (B_Mat[6,3] * u_Seq[3,3]) + (B_Mat[6,4] * u_Seq[3,4]) + (B_Mat[6,5] * u_Seq[3,5]) + (B_Mat[6,6] * u_Seq[3,6]);
    x_Pred[3,7] := (A_Mat[7,1] * x_Pred[2,1]) + (A_Mat[7,2] * x_Pred[2,2]) + (A_Mat[7,3] * x_Pred[2,3]) + (A_Mat[7,4] * x_Pred[2,4]) + (A_Mat[7,5] * x_Pred[2,5]) + (A_Mat[7,6] * x_Pred[2,6]) + (A_Mat[7,7] * x_Pred[2,7]) + (A_Mat[7,8] * x_Pred[2,8]) + (B_Mat[7,1] * u_Seq[3,1]) + (B_Mat[7,2] * u_Seq[3,2]) + (B_Mat[7,3] * u_Seq[3,3]) + (B_Mat[7,4] * u_Seq[3,4]) + (B_Mat[7,5] * u_Seq[3,5]) + (B_Mat[7,6] * u_Seq[3,6]);
    x_Pred[3,8] := (A_Mat[8,1] * x_Pred[2,1]) + (A_Mat[8,2] * x_Pred[2,2]) + (A_Mat[8,3] * x_Pred[2,3]) + (A_Mat[8,4] * x_Pred[2,4]) + (A_Mat[8,5] * x_Pred[2,5]) + (A_Mat[8,6] * x_Pred[2,6]) + (A_Mat[8,7] * x_Pred[2,7]) + (A_Mat[8,8] * x_Pred[2,8]) + (B_Mat[8,1] * u_Seq[3,1]) + (B_Mat[8,2] * u_Seq[3,2]) + (B_Mat[8,3] * u_Seq[3,3]) + (B_Mat[8,4] * u_Seq[3,4]) + (B_Mat[8,5] * u_Seq[3,5]) + (B_Mat[8,6] * u_Seq[3,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[3,1] - x_Ref[3,1]) * (x_Pred[3,1] - x_Ref[3,1])) + (Q_Weight[2] * (x_Pred[3,2] - x_Ref[3,2]) * (x_Pred[3,2] - x_Ref[3,2])) + (Q_Weight[3] * (x_Pred[3,3] - x_Ref[3,3]) * (x_Pred[3,3] - x_Ref[3,3])) + (Q_Weight[4] * (x_Pred[3,4] - x_Ref[3,4]) * (x_Pred[3,4] - x_Ref[3,4])) + (Q_Weight[5] * (x_Pred[3,5] - x_Ref[3,5]) * (x_Pred[3,5] - x_Ref[3,5])) + (Q_Weight[6] * (x_Pred[3,6] - x_Ref[3,6]) * (x_Pred[3,6] - x_Ref[3,6])) + (Q_Weight[7] * (x_Pred[3,7] - x_Ref[3,7]) * (x_Pred[3,7] - x_Ref[3,7])) + (Q_Weight[8] * (x_Pred[3,8] - x_Ref[3,8]) * (x_Pred[3,8] - x_Ref[3,8]))
                 + (R_Weight[1] * u_Seq[3,1] * u_Seq[3,1]) + (R_Weight[2] * u_Seq[3,2] * u_Seq[3,2]) + (R_Weight[3] * u_Seq[3,3] * u_Seq[3,3]) + (R_Weight[4] * u_Seq[3,4] * u_Seq[3,4]) + (R_Weight[5] * u_Seq[3,5] * u_Seq[3,5]) + (R_Weight[6] * u_Seq[3,6] * u_Seq[3,6])
                 + (R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1]) * (u_Seq[3,1] - u_Seq[2,1])) + (R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2]) * (u_Seq[3,2] - u_Seq[2,2])) + (R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3]) * (u_Seq[3,3] - u_Seq[2,3])) + (R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4]) * (u_Seq[3,4] - u_Seq[2,4])) + (R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5]) * (u_Seq[3,5] - u_Seq[2,5])) + (R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6]) * (u_Seq[3,6] - u_Seq[2,6]));
    (* Forward State Rollout Step k=4 *)
    x_Pred[4,1] := (A_Mat[1,1] * x_Pred[3,1]) + (A_Mat[1,2] * x_Pred[3,2]) + (A_Mat[1,3] * x_Pred[3,3]) + (A_Mat[1,4] * x_Pred[3,4]) + (A_Mat[1,5] * x_Pred[3,5]) + (A_Mat[1,6] * x_Pred[3,6]) + (A_Mat[1,7] * x_Pred[3,7]) + (A_Mat[1,8] * x_Pred[3,8]) + (B_Mat[1,1] * u_Seq[4,1]) + (B_Mat[1,2] * u_Seq[4,2]) + (B_Mat[1,3] * u_Seq[4,3]) + (B_Mat[1,4] * u_Seq[4,4]) + (B_Mat[1,5] * u_Seq[4,5]) + (B_Mat[1,6] * u_Seq[4,6]);
    x_Pred[4,2] := (A_Mat[2,1] * x_Pred[3,1]) + (A_Mat[2,2] * x_Pred[3,2]) + (A_Mat[2,3] * x_Pred[3,3]) + (A_Mat[2,4] * x_Pred[3,4]) + (A_Mat[2,5] * x_Pred[3,5]) + (A_Mat[2,6] * x_Pred[3,6]) + (A_Mat[2,7] * x_Pred[3,7]) + (A_Mat[2,8] * x_Pred[3,8]) + (B_Mat[2,1] * u_Seq[4,1]) + (B_Mat[2,2] * u_Seq[4,2]) + (B_Mat[2,3] * u_Seq[4,3]) + (B_Mat[2,4] * u_Seq[4,4]) + (B_Mat[2,5] * u_Seq[4,5]) + (B_Mat[2,6] * u_Seq[4,6]);
    x_Pred[4,3] := (A_Mat[3,1] * x_Pred[3,1]) + (A_Mat[3,2] * x_Pred[3,2]) + (A_Mat[3,3] * x_Pred[3,3]) + (A_Mat[3,4] * x_Pred[3,4]) + (A_Mat[3,5] * x_Pred[3,5]) + (A_Mat[3,6] * x_Pred[3,6]) + (A_Mat[3,7] * x_Pred[3,7]) + (A_Mat[3,8] * x_Pred[3,8]) + (B_Mat[3,1] * u_Seq[4,1]) + (B_Mat[3,2] * u_Seq[4,2]) + (B_Mat[3,3] * u_Seq[4,3]) + (B_Mat[3,4] * u_Seq[4,4]) + (B_Mat[3,5] * u_Seq[4,5]) + (B_Mat[3,6] * u_Seq[4,6]);
    x_Pred[4,4] := (A_Mat[4,1] * x_Pred[3,1]) + (A_Mat[4,2] * x_Pred[3,2]) + (A_Mat[4,3] * x_Pred[3,3]) + (A_Mat[4,4] * x_Pred[3,4]) + (A_Mat[4,5] * x_Pred[3,5]) + (A_Mat[4,6] * x_Pred[3,6]) + (A_Mat[4,7] * x_Pred[3,7]) + (A_Mat[4,8] * x_Pred[3,8]) + (B_Mat[4,1] * u_Seq[4,1]) + (B_Mat[4,2] * u_Seq[4,2]) + (B_Mat[4,3] * u_Seq[4,3]) + (B_Mat[4,4] * u_Seq[4,4]) + (B_Mat[4,5] * u_Seq[4,5]) + (B_Mat[4,6] * u_Seq[4,6]);
    x_Pred[4,5] := (A_Mat[5,1] * x_Pred[3,1]) + (A_Mat[5,2] * x_Pred[3,2]) + (A_Mat[5,3] * x_Pred[3,3]) + (A_Mat[5,4] * x_Pred[3,4]) + (A_Mat[5,5] * x_Pred[3,5]) + (A_Mat[5,6] * x_Pred[3,6]) + (A_Mat[5,7] * x_Pred[3,7]) + (A_Mat[5,8] * x_Pred[3,8]) + (B_Mat[5,1] * u_Seq[4,1]) + (B_Mat[5,2] * u_Seq[4,2]) + (B_Mat[5,3] * u_Seq[4,3]) + (B_Mat[5,4] * u_Seq[4,4]) + (B_Mat[5,5] * u_Seq[4,5]) + (B_Mat[5,6] * u_Seq[4,6]);
    x_Pred[4,6] := (A_Mat[6,1] * x_Pred[3,1]) + (A_Mat[6,2] * x_Pred[3,2]) + (A_Mat[6,3] * x_Pred[3,3]) + (A_Mat[6,4] * x_Pred[3,4]) + (A_Mat[6,5] * x_Pred[3,5]) + (A_Mat[6,6] * x_Pred[3,6]) + (A_Mat[6,7] * x_Pred[3,7]) + (A_Mat[6,8] * x_Pred[3,8]) + (B_Mat[6,1] * u_Seq[4,1]) + (B_Mat[6,2] * u_Seq[4,2]) + (B_Mat[6,3] * u_Seq[4,3]) + (B_Mat[6,4] * u_Seq[4,4]) + (B_Mat[6,5] * u_Seq[4,5]) + (B_Mat[6,6] * u_Seq[4,6]);
    x_Pred[4,7] := (A_Mat[7,1] * x_Pred[3,1]) + (A_Mat[7,2] * x_Pred[3,2]) + (A_Mat[7,3] * x_Pred[3,3]) + (A_Mat[7,4] * x_Pred[3,4]) + (A_Mat[7,5] * x_Pred[3,5]) + (A_Mat[7,6] * x_Pred[3,6]) + (A_Mat[7,7] * x_Pred[3,7]) + (A_Mat[7,8] * x_Pred[3,8]) + (B_Mat[7,1] * u_Seq[4,1]) + (B_Mat[7,2] * u_Seq[4,2]) + (B_Mat[7,3] * u_Seq[4,3]) + (B_Mat[7,4] * u_Seq[4,4]) + (B_Mat[7,5] * u_Seq[4,5]) + (B_Mat[7,6] * u_Seq[4,6]);
    x_Pred[4,8] := (A_Mat[8,1] * x_Pred[3,1]) + (A_Mat[8,2] * x_Pred[3,2]) + (A_Mat[8,3] * x_Pred[3,3]) + (A_Mat[8,4] * x_Pred[3,4]) + (A_Mat[8,5] * x_Pred[3,5]) + (A_Mat[8,6] * x_Pred[3,6]) + (A_Mat[8,7] * x_Pred[3,7]) + (A_Mat[8,8] * x_Pred[3,8]) + (B_Mat[8,1] * u_Seq[4,1]) + (B_Mat[8,2] * u_Seq[4,2]) + (B_Mat[8,3] * u_Seq[4,3]) + (B_Mat[8,4] * u_Seq[4,4]) + (B_Mat[8,5] * u_Seq[4,5]) + (B_Mat[8,6] * u_Seq[4,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[4,1] - x_Ref[4,1]) * (x_Pred[4,1] - x_Ref[4,1])) + (Q_Weight[2] * (x_Pred[4,2] - x_Ref[4,2]) * (x_Pred[4,2] - x_Ref[4,2])) + (Q_Weight[3] * (x_Pred[4,3] - x_Ref[4,3]) * (x_Pred[4,3] - x_Ref[4,3])) + (Q_Weight[4] * (x_Pred[4,4] - x_Ref[4,4]) * (x_Pred[4,4] - x_Ref[4,4])) + (Q_Weight[5] * (x_Pred[4,5] - x_Ref[4,5]) * (x_Pred[4,5] - x_Ref[4,5])) + (Q_Weight[6] * (x_Pred[4,6] - x_Ref[4,6]) * (x_Pred[4,6] - x_Ref[4,6])) + (Q_Weight[7] * (x_Pred[4,7] - x_Ref[4,7]) * (x_Pred[4,7] - x_Ref[4,7])) + (Q_Weight[8] * (x_Pred[4,8] - x_Ref[4,8]) * (x_Pred[4,8] - x_Ref[4,8]))
                 + (R_Weight[1] * u_Seq[4,1] * u_Seq[4,1]) + (R_Weight[2] * u_Seq[4,2] * u_Seq[4,2]) + (R_Weight[3] * u_Seq[4,3] * u_Seq[4,3]) + (R_Weight[4] * u_Seq[4,4] * u_Seq[4,4]) + (R_Weight[5] * u_Seq[4,5] * u_Seq[4,5]) + (R_Weight[6] * u_Seq[4,6] * u_Seq[4,6])
                 + (R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1]) * (u_Seq[4,1] - u_Seq[3,1])) + (R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2]) * (u_Seq[4,2] - u_Seq[3,2])) + (R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3]) * (u_Seq[4,3] - u_Seq[3,3])) + (R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4]) * (u_Seq[4,4] - u_Seq[3,4])) + (R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5]) * (u_Seq[4,5] - u_Seq[3,5])) + (R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6]) * (u_Seq[4,6] - u_Seq[3,6]));
    (* Forward State Rollout Step k=5 *)
    x_Pred[5,1] := (A_Mat[1,1] * x_Pred[4,1]) + (A_Mat[1,2] * x_Pred[4,2]) + (A_Mat[1,3] * x_Pred[4,3]) + (A_Mat[1,4] * x_Pred[4,4]) + (A_Mat[1,5] * x_Pred[4,5]) + (A_Mat[1,6] * x_Pred[4,6]) + (A_Mat[1,7] * x_Pred[4,7]) + (A_Mat[1,8] * x_Pred[4,8]) + (B_Mat[1,1] * u_Seq[5,1]) + (B_Mat[1,2] * u_Seq[5,2]) + (B_Mat[1,3] * u_Seq[5,3]) + (B_Mat[1,4] * u_Seq[5,4]) + (B_Mat[1,5] * u_Seq[5,5]) + (B_Mat[1,6] * u_Seq[5,6]);
    x_Pred[5,2] := (A_Mat[2,1] * x_Pred[4,1]) + (A_Mat[2,2] * x_Pred[4,2]) + (A_Mat[2,3] * x_Pred[4,3]) + (A_Mat[2,4] * x_Pred[4,4]) + (A_Mat[2,5] * x_Pred[4,5]) + (A_Mat[2,6] * x_Pred[4,6]) + (A_Mat[2,7] * x_Pred[4,7]) + (A_Mat[2,8] * x_Pred[4,8]) + (B_Mat[2,1] * u_Seq[5,1]) + (B_Mat[2,2] * u_Seq[5,2]) + (B_Mat[2,3] * u_Seq[5,3]) + (B_Mat[2,4] * u_Seq[5,4]) + (B_Mat[2,5] * u_Seq[5,5]) + (B_Mat[2,6] * u_Seq[5,6]);
    x_Pred[5,3] := (A_Mat[3,1] * x_Pred[4,1]) + (A_Mat[3,2] * x_Pred[4,2]) + (A_Mat[3,3] * x_Pred[4,3]) + (A_Mat[3,4] * x_Pred[4,4]) + (A_Mat[3,5] * x_Pred[4,5]) + (A_Mat[3,6] * x_Pred[4,6]) + (A_Mat[3,7] * x_Pred[4,7]) + (A_Mat[3,8] * x_Pred[4,8]) + (B_Mat[3,1] * u_Seq[5,1]) + (B_Mat[3,2] * u_Seq[5,2]) + (B_Mat[3,3] * u_Seq[5,3]) + (B_Mat[3,4] * u_Seq[5,4]) + (B_Mat[3,5] * u_Seq[5,5]) + (B_Mat[3,6] * u_Seq[5,6]);
    x_Pred[5,4] := (A_Mat[4,1] * x_Pred[4,1]) + (A_Mat[4,2] * x_Pred[4,2]) + (A_Mat[4,3] * x_Pred[4,3]) + (A_Mat[4,4] * x_Pred[4,4]) + (A_Mat[4,5] * x_Pred[4,5]) + (A_Mat[4,6] * x_Pred[4,6]) + (A_Mat[4,7] * x_Pred[4,7]) + (A_Mat[4,8] * x_Pred[4,8]) + (B_Mat[4,1] * u_Seq[5,1]) + (B_Mat[4,2] * u_Seq[5,2]) + (B_Mat[4,3] * u_Seq[5,3]) + (B_Mat[4,4] * u_Seq[5,4]) + (B_Mat[4,5] * u_Seq[5,5]) + (B_Mat[4,6] * u_Seq[5,6]);
    x_Pred[5,5] := (A_Mat[5,1] * x_Pred[4,1]) + (A_Mat[5,2] * x_Pred[4,2]) + (A_Mat[5,3] * x_Pred[4,3]) + (A_Mat[5,4] * x_Pred[4,4]) + (A_Mat[5,5] * x_Pred[4,5]) + (A_Mat[5,6] * x_Pred[4,6]) + (A_Mat[5,7] * x_Pred[4,7]) + (A_Mat[5,8] * x_Pred[4,8]) + (B_Mat[5,1] * u_Seq[5,1]) + (B_Mat[5,2] * u_Seq[5,2]) + (B_Mat[5,3] * u_Seq[5,3]) + (B_Mat[5,4] * u_Seq[5,4]) + (B_Mat[5,5] * u_Seq[5,5]) + (B_Mat[5,6] * u_Seq[5,6]);
    x_Pred[5,6] := (A_Mat[6,1] * x_Pred[4,1]) + (A_Mat[6,2] * x_Pred[4,2]) + (A_Mat[6,3] * x_Pred[4,3]) + (A_Mat[6,4] * x_Pred[4,4]) + (A_Mat[6,5] * x_Pred[4,5]) + (A_Mat[6,6] * x_Pred[4,6]) + (A_Mat[6,7] * x_Pred[4,7]) + (A_Mat[6,8] * x_Pred[4,8]) + (B_Mat[6,1] * u_Seq[5,1]) + (B_Mat[6,2] * u_Seq[5,2]) + (B_Mat[6,3] * u_Seq[5,3]) + (B_Mat[6,4] * u_Seq[5,4]) + (B_Mat[6,5] * u_Seq[5,5]) + (B_Mat[6,6] * u_Seq[5,6]);
    x_Pred[5,7] := (A_Mat[7,1] * x_Pred[4,1]) + (A_Mat[7,2] * x_Pred[4,2]) + (A_Mat[7,3] * x_Pred[4,3]) + (A_Mat[7,4] * x_Pred[4,4]) + (A_Mat[7,5] * x_Pred[4,5]) + (A_Mat[7,6] * x_Pred[4,6]) + (A_Mat[7,7] * x_Pred[4,7]) + (A_Mat[7,8] * x_Pred[4,8]) + (B_Mat[7,1] * u_Seq[5,1]) + (B_Mat[7,2] * u_Seq[5,2]) + (B_Mat[7,3] * u_Seq[5,3]) + (B_Mat[7,4] * u_Seq[5,4]) + (B_Mat[7,5] * u_Seq[5,5]) + (B_Mat[7,6] * u_Seq[5,6]);
    x_Pred[5,8] := (A_Mat[8,1] * x_Pred[4,1]) + (A_Mat[8,2] * x_Pred[4,2]) + (A_Mat[8,3] * x_Pred[4,3]) + (A_Mat[8,4] * x_Pred[4,4]) + (A_Mat[8,5] * x_Pred[4,5]) + (A_Mat[8,6] * x_Pred[4,6]) + (A_Mat[8,7] * x_Pred[4,7]) + (A_Mat[8,8] * x_Pred[4,8]) + (B_Mat[8,1] * u_Seq[5,1]) + (B_Mat[8,2] * u_Seq[5,2]) + (B_Mat[8,3] * u_Seq[5,3]) + (B_Mat[8,4] * u_Seq[5,4]) + (B_Mat[8,5] * u_Seq[5,5]) + (B_Mat[8,6] * u_Seq[5,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[5,1] - x_Ref[5,1]) * (x_Pred[5,1] - x_Ref[5,1])) + (Q_Weight[2] * (x_Pred[5,2] - x_Ref[5,2]) * (x_Pred[5,2] - x_Ref[5,2])) + (Q_Weight[3] * (x_Pred[5,3] - x_Ref[5,3]) * (x_Pred[5,3] - x_Ref[5,3])) + (Q_Weight[4] * (x_Pred[5,4] - x_Ref[5,4]) * (x_Pred[5,4] - x_Ref[5,4])) + (Q_Weight[5] * (x_Pred[5,5] - x_Ref[5,5]) * (x_Pred[5,5] - x_Ref[5,5])) + (Q_Weight[6] * (x_Pred[5,6] - x_Ref[5,6]) * (x_Pred[5,6] - x_Ref[5,6])) + (Q_Weight[7] * (x_Pred[5,7] - x_Ref[5,7]) * (x_Pred[5,7] - x_Ref[5,7])) + (Q_Weight[8] * (x_Pred[5,8] - x_Ref[5,8]) * (x_Pred[5,8] - x_Ref[5,8]))
                 + (R_Weight[1] * u_Seq[5,1] * u_Seq[5,1]) + (R_Weight[2] * u_Seq[5,2] * u_Seq[5,2]) + (R_Weight[3] * u_Seq[5,3] * u_Seq[5,3]) + (R_Weight[4] * u_Seq[5,4] * u_Seq[5,4]) + (R_Weight[5] * u_Seq[5,5] * u_Seq[5,5]) + (R_Weight[6] * u_Seq[5,6] * u_Seq[5,6])
                 + (R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1]) * (u_Seq[5,1] - u_Seq[4,1])) + (R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2]) * (u_Seq[5,2] - u_Seq[4,2])) + (R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3]) * (u_Seq[5,3] - u_Seq[4,3])) + (R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4]) * (u_Seq[5,4] - u_Seq[4,4])) + (R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5]) * (u_Seq[5,5] - u_Seq[4,5])) + (R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6]) * (u_Seq[5,6] - u_Seq[4,6]));
    (* Forward State Rollout Step k=6 *)
    x_Pred[6,1] := (A_Mat[1,1] * x_Pred[5,1]) + (A_Mat[1,2] * x_Pred[5,2]) + (A_Mat[1,3] * x_Pred[5,3]) + (A_Mat[1,4] * x_Pred[5,4]) + (A_Mat[1,5] * x_Pred[5,5]) + (A_Mat[1,6] * x_Pred[5,6]) + (A_Mat[1,7] * x_Pred[5,7]) + (A_Mat[1,8] * x_Pred[5,8]) + (B_Mat[1,1] * u_Seq[6,1]) + (B_Mat[1,2] * u_Seq[6,2]) + (B_Mat[1,3] * u_Seq[6,3]) + (B_Mat[1,4] * u_Seq[6,4]) + (B_Mat[1,5] * u_Seq[6,5]) + (B_Mat[1,6] * u_Seq[6,6]);
    x_Pred[6,2] := (A_Mat[2,1] * x_Pred[5,1]) + (A_Mat[2,2] * x_Pred[5,2]) + (A_Mat[2,3] * x_Pred[5,3]) + (A_Mat[2,4] * x_Pred[5,4]) + (A_Mat[2,5] * x_Pred[5,5]) + (A_Mat[2,6] * x_Pred[5,6]) + (A_Mat[2,7] * x_Pred[5,7]) + (A_Mat[2,8] * x_Pred[5,8]) + (B_Mat[2,1] * u_Seq[6,1]) + (B_Mat[2,2] * u_Seq[6,2]) + (B_Mat[2,3] * u_Seq[6,3]) + (B_Mat[2,4] * u_Seq[6,4]) + (B_Mat[2,5] * u_Seq[6,5]) + (B_Mat[2,6] * u_Seq[6,6]);
    x_Pred[6,3] := (A_Mat[3,1] * x_Pred[5,1]) + (A_Mat[3,2] * x_Pred[5,2]) + (A_Mat[3,3] * x_Pred[5,3]) + (A_Mat[3,4] * x_Pred[5,4]) + (A_Mat[3,5] * x_Pred[5,5]) + (A_Mat[3,6] * x_Pred[5,6]) + (A_Mat[3,7] * x_Pred[5,7]) + (A_Mat[3,8] * x_Pred[5,8]) + (B_Mat[3,1] * u_Seq[6,1]) + (B_Mat[3,2] * u_Seq[6,2]) + (B_Mat[3,3] * u_Seq[6,3]) + (B_Mat[3,4] * u_Seq[6,4]) + (B_Mat[3,5] * u_Seq[6,5]) + (B_Mat[3,6] * u_Seq[6,6]);
    x_Pred[6,4] := (A_Mat[4,1] * x_Pred[5,1]) + (A_Mat[4,2] * x_Pred[5,2]) + (A_Mat[4,3] * x_Pred[5,3]) + (A_Mat[4,4] * x_Pred[5,4]) + (A_Mat[4,5] * x_Pred[5,5]) + (A_Mat[4,6] * x_Pred[5,6]) + (A_Mat[4,7] * x_Pred[5,7]) + (A_Mat[4,8] * x_Pred[5,8]) + (B_Mat[4,1] * u_Seq[6,1]) + (B_Mat[4,2] * u_Seq[6,2]) + (B_Mat[4,3] * u_Seq[6,3]) + (B_Mat[4,4] * u_Seq[6,4]) + (B_Mat[4,5] * u_Seq[6,5]) + (B_Mat[4,6] * u_Seq[6,6]);
    x_Pred[6,5] := (A_Mat[5,1] * x_Pred[5,1]) + (A_Mat[5,2] * x_Pred[5,2]) + (A_Mat[5,3] * x_Pred[5,3]) + (A_Mat[5,4] * x_Pred[5,4]) + (A_Mat[5,5] * x_Pred[5,5]) + (A_Mat[5,6] * x_Pred[5,6]) + (A_Mat[5,7] * x_Pred[5,7]) + (A_Mat[5,8] * x_Pred[5,8]) + (B_Mat[5,1] * u_Seq[6,1]) + (B_Mat[5,2] * u_Seq[6,2]) + (B_Mat[5,3] * u_Seq[6,3]) + (B_Mat[5,4] * u_Seq[6,4]) + (B_Mat[5,5] * u_Seq[6,5]) + (B_Mat[5,6] * u_Seq[6,6]);
    x_Pred[6,6] := (A_Mat[6,1] * x_Pred[5,1]) + (A_Mat[6,2] * x_Pred[5,2]) + (A_Mat[6,3] * x_Pred[5,3]) + (A_Mat[6,4] * x_Pred[5,4]) + (A_Mat[6,5] * x_Pred[5,5]) + (A_Mat[6,6] * x_Pred[5,6]) + (A_Mat[6,7] * x_Pred[5,7]) + (A_Mat[6,8] * x_Pred[5,8]) + (B_Mat[6,1] * u_Seq[6,1]) + (B_Mat[6,2] * u_Seq[6,2]) + (B_Mat[6,3] * u_Seq[6,3]) + (B_Mat[6,4] * u_Seq[6,4]) + (B_Mat[6,5] * u_Seq[6,5]) + (B_Mat[6,6] * u_Seq[6,6]);
    x_Pred[6,7] := (A_Mat[7,1] * x_Pred[5,1]) + (A_Mat[7,2] * x_Pred[5,2]) + (A_Mat[7,3] * x_Pred[5,3]) + (A_Mat[7,4] * x_Pred[5,4]) + (A_Mat[7,5] * x_Pred[5,5]) + (A_Mat[7,6] * x_Pred[5,6]) + (A_Mat[7,7] * x_Pred[5,7]) + (A_Mat[7,8] * x_Pred[5,8]) + (B_Mat[7,1] * u_Seq[6,1]) + (B_Mat[7,2] * u_Seq[6,2]) + (B_Mat[7,3] * u_Seq[6,3]) + (B_Mat[7,4] * u_Seq[6,4]) + (B_Mat[7,5] * u_Seq[6,5]) + (B_Mat[7,6] * u_Seq[6,6]);
    x_Pred[6,8] := (A_Mat[8,1] * x_Pred[5,1]) + (A_Mat[8,2] * x_Pred[5,2]) + (A_Mat[8,3] * x_Pred[5,3]) + (A_Mat[8,4] * x_Pred[5,4]) + (A_Mat[8,5] * x_Pred[5,5]) + (A_Mat[8,6] * x_Pred[5,6]) + (A_Mat[8,7] * x_Pred[5,7]) + (A_Mat[8,8] * x_Pred[5,8]) + (B_Mat[8,1] * u_Seq[6,1]) + (B_Mat[8,2] * u_Seq[6,2]) + (B_Mat[8,3] * u_Seq[6,3]) + (B_Mat[8,4] * u_Seq[6,4]) + (B_Mat[8,5] * u_Seq[6,5]) + (B_Mat[8,6] * u_Seq[6,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[6,1] - x_Ref[6,1]) * (x_Pred[6,1] - x_Ref[6,1])) + (Q_Weight[2] * (x_Pred[6,2] - x_Ref[6,2]) * (x_Pred[6,2] - x_Ref[6,2])) + (Q_Weight[3] * (x_Pred[6,3] - x_Ref[6,3]) * (x_Pred[6,3] - x_Ref[6,3])) + (Q_Weight[4] * (x_Pred[6,4] - x_Ref[6,4]) * (x_Pred[6,4] - x_Ref[6,4])) + (Q_Weight[5] * (x_Pred[6,5] - x_Ref[6,5]) * (x_Pred[6,5] - x_Ref[6,5])) + (Q_Weight[6] * (x_Pred[6,6] - x_Ref[6,6]) * (x_Pred[6,6] - x_Ref[6,6])) + (Q_Weight[7] * (x_Pred[6,7] - x_Ref[6,7]) * (x_Pred[6,7] - x_Ref[6,7])) + (Q_Weight[8] * (x_Pred[6,8] - x_Ref[6,8]) * (x_Pred[6,8] - x_Ref[6,8]))
                 + (R_Weight[1] * u_Seq[6,1] * u_Seq[6,1]) + (R_Weight[2] * u_Seq[6,2] * u_Seq[6,2]) + (R_Weight[3] * u_Seq[6,3] * u_Seq[6,3]) + (R_Weight[4] * u_Seq[6,4] * u_Seq[6,4]) + (R_Weight[5] * u_Seq[6,5] * u_Seq[6,5]) + (R_Weight[6] * u_Seq[6,6] * u_Seq[6,6])
                 + (R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1]) * (u_Seq[6,1] - u_Seq[5,1])) + (R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2]) * (u_Seq[6,2] - u_Seq[5,2])) + (R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3]) * (u_Seq[6,3] - u_Seq[5,3])) + (R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4]) * (u_Seq[6,4] - u_Seq[5,4])) + (R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5]) * (u_Seq[6,5] - u_Seq[5,5])) + (R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6]) * (u_Seq[6,6] - u_Seq[5,6]));
    (* Forward State Rollout Step k=7 *)
    x_Pred[7,1] := (A_Mat[1,1] * x_Pred[6,1]) + (A_Mat[1,2] * x_Pred[6,2]) + (A_Mat[1,3] * x_Pred[6,3]) + (A_Mat[1,4] * x_Pred[6,4]) + (A_Mat[1,5] * x_Pred[6,5]) + (A_Mat[1,6] * x_Pred[6,6]) + (A_Mat[1,7] * x_Pred[6,7]) + (A_Mat[1,8] * x_Pred[6,8]) + (B_Mat[1,1] * u_Seq[7,1]) + (B_Mat[1,2] * u_Seq[7,2]) + (B_Mat[1,3] * u_Seq[7,3]) + (B_Mat[1,4] * u_Seq[7,4]) + (B_Mat[1,5] * u_Seq[7,5]) + (B_Mat[1,6] * u_Seq[7,6]);
    x_Pred[7,2] := (A_Mat[2,1] * x_Pred[6,1]) + (A_Mat[2,2] * x_Pred[6,2]) + (A_Mat[2,3] * x_Pred[6,3]) + (A_Mat[2,4] * x_Pred[6,4]) + (A_Mat[2,5] * x_Pred[6,5]) + (A_Mat[2,6] * x_Pred[6,6]) + (A_Mat[2,7] * x_Pred[6,7]) + (A_Mat[2,8] * x_Pred[6,8]) + (B_Mat[2,1] * u_Seq[7,1]) + (B_Mat[2,2] * u_Seq[7,2]) + (B_Mat[2,3] * u_Seq[7,3]) + (B_Mat[2,4] * u_Seq[7,4]) + (B_Mat[2,5] * u_Seq[7,5]) + (B_Mat[2,6] * u_Seq[7,6]);
    x_Pred[7,3] := (A_Mat[3,1] * x_Pred[6,1]) + (A_Mat[3,2] * x_Pred[6,2]) + (A_Mat[3,3] * x_Pred[6,3]) + (A_Mat[3,4] * x_Pred[6,4]) + (A_Mat[3,5] * x_Pred[6,5]) + (A_Mat[3,6] * x_Pred[6,6]) + (A_Mat[3,7] * x_Pred[6,7]) + (A_Mat[3,8] * x_Pred[6,8]) + (B_Mat[3,1] * u_Seq[7,1]) + (B_Mat[3,2] * u_Seq[7,2]) + (B_Mat[3,3] * u_Seq[7,3]) + (B_Mat[3,4] * u_Seq[7,4]) + (B_Mat[3,5] * u_Seq[7,5]) + (B_Mat[3,6] * u_Seq[7,6]);
    x_Pred[7,4] := (A_Mat[4,1] * x_Pred[6,1]) + (A_Mat[4,2] * x_Pred[6,2]) + (A_Mat[4,3] * x_Pred[6,3]) + (A_Mat[4,4] * x_Pred[6,4]) + (A_Mat[4,5] * x_Pred[6,5]) + (A_Mat[4,6] * x_Pred[6,6]) + (A_Mat[4,7] * x_Pred[6,7]) + (A_Mat[4,8] * x_Pred[6,8]) + (B_Mat[4,1] * u_Seq[7,1]) + (B_Mat[4,2] * u_Seq[7,2]) + (B_Mat[4,3] * u_Seq[7,3]) + (B_Mat[4,4] * u_Seq[7,4]) + (B_Mat[4,5] * u_Seq[7,5]) + (B_Mat[4,6] * u_Seq[7,6]);
    x_Pred[7,5] := (A_Mat[5,1] * x_Pred[6,1]) + (A_Mat[5,2] * x_Pred[6,2]) + (A_Mat[5,3] * x_Pred[6,3]) + (A_Mat[5,4] * x_Pred[6,4]) + (A_Mat[5,5] * x_Pred[6,5]) + (A_Mat[5,6] * x_Pred[6,6]) + (A_Mat[5,7] * x_Pred[6,7]) + (A_Mat[5,8] * x_Pred[6,8]) + (B_Mat[5,1] * u_Seq[7,1]) + (B_Mat[5,2] * u_Seq[7,2]) + (B_Mat[5,3] * u_Seq[7,3]) + (B_Mat[5,4] * u_Seq[7,4]) + (B_Mat[5,5] * u_Seq[7,5]) + (B_Mat[5,6] * u_Seq[7,6]);
    x_Pred[7,6] := (A_Mat[6,1] * x_Pred[6,1]) + (A_Mat[6,2] * x_Pred[6,2]) + (A_Mat[6,3] * x_Pred[6,3]) + (A_Mat[6,4] * x_Pred[6,4]) + (A_Mat[6,5] * x_Pred[6,5]) + (A_Mat[6,6] * x_Pred[6,6]) + (A_Mat[6,7] * x_Pred[6,7]) + (A_Mat[6,8] * x_Pred[6,8]) + (B_Mat[6,1] * u_Seq[7,1]) + (B_Mat[6,2] * u_Seq[7,2]) + (B_Mat[6,3] * u_Seq[7,3]) + (B_Mat[6,4] * u_Seq[7,4]) + (B_Mat[6,5] * u_Seq[7,5]) + (B_Mat[6,6] * u_Seq[7,6]);
    x_Pred[7,7] := (A_Mat[7,1] * x_Pred[6,1]) + (A_Mat[7,2] * x_Pred[6,2]) + (A_Mat[7,3] * x_Pred[6,3]) + (A_Mat[7,4] * x_Pred[6,4]) + (A_Mat[7,5] * x_Pred[6,5]) + (A_Mat[7,6] * x_Pred[6,6]) + (A_Mat[7,7] * x_Pred[6,7]) + (A_Mat[7,8] * x_Pred[6,8]) + (B_Mat[7,1] * u_Seq[7,1]) + (B_Mat[7,2] * u_Seq[7,2]) + (B_Mat[7,3] * u_Seq[7,3]) + (B_Mat[7,4] * u_Seq[7,4]) + (B_Mat[7,5] * u_Seq[7,5]) + (B_Mat[7,6] * u_Seq[7,6]);
    x_Pred[7,8] := (A_Mat[8,1] * x_Pred[6,1]) + (A_Mat[8,2] * x_Pred[6,2]) + (A_Mat[8,3] * x_Pred[6,3]) + (A_Mat[8,4] * x_Pred[6,4]) + (A_Mat[8,5] * x_Pred[6,5]) + (A_Mat[8,6] * x_Pred[6,6]) + (A_Mat[8,7] * x_Pred[6,7]) + (A_Mat[8,8] * x_Pred[6,8]) + (B_Mat[8,1] * u_Seq[7,1]) + (B_Mat[8,2] * u_Seq[7,2]) + (B_Mat[8,3] * u_Seq[7,3]) + (B_Mat[8,4] * u_Seq[7,4]) + (B_Mat[8,5] * u_Seq[7,5]) + (B_Mat[8,6] * u_Seq[7,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[7,1] - x_Ref[7,1]) * (x_Pred[7,1] - x_Ref[7,1])) + (Q_Weight[2] * (x_Pred[7,2] - x_Ref[7,2]) * (x_Pred[7,2] - x_Ref[7,2])) + (Q_Weight[3] * (x_Pred[7,3] - x_Ref[7,3]) * (x_Pred[7,3] - x_Ref[7,3])) + (Q_Weight[4] * (x_Pred[7,4] - x_Ref[7,4]) * (x_Pred[7,4] - x_Ref[7,4])) + (Q_Weight[5] * (x_Pred[7,5] - x_Ref[7,5]) * (x_Pred[7,5] - x_Ref[7,5])) + (Q_Weight[6] * (x_Pred[7,6] - x_Ref[7,6]) * (x_Pred[7,6] - x_Ref[7,6])) + (Q_Weight[7] * (x_Pred[7,7] - x_Ref[7,7]) * (x_Pred[7,7] - x_Ref[7,7])) + (Q_Weight[8] * (x_Pred[7,8] - x_Ref[7,8]) * (x_Pred[7,8] - x_Ref[7,8]))
                 + (R_Weight[1] * u_Seq[7,1] * u_Seq[7,1]) + (R_Weight[2] * u_Seq[7,2] * u_Seq[7,2]) + (R_Weight[3] * u_Seq[7,3] * u_Seq[7,3]) + (R_Weight[4] * u_Seq[7,4] * u_Seq[7,4]) + (R_Weight[5] * u_Seq[7,5] * u_Seq[7,5]) + (R_Weight[6] * u_Seq[7,6] * u_Seq[7,6])
                 + (R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1]) * (u_Seq[7,1] - u_Seq[6,1])) + (R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2]) * (u_Seq[7,2] - u_Seq[6,2])) + (R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3]) * (u_Seq[7,3] - u_Seq[6,3])) + (R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4]) * (u_Seq[7,4] - u_Seq[6,4])) + (R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5]) * (u_Seq[7,5] - u_Seq[6,5])) + (R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6]) * (u_Seq[7,6] - u_Seq[6,6]));
    (* Forward State Rollout Step k=8 *)
    x_Pred[8,1] := (A_Mat[1,1] * x_Pred[7,1]) + (A_Mat[1,2] * x_Pred[7,2]) + (A_Mat[1,3] * x_Pred[7,3]) + (A_Mat[1,4] * x_Pred[7,4]) + (A_Mat[1,5] * x_Pred[7,5]) + (A_Mat[1,6] * x_Pred[7,6]) + (A_Mat[1,7] * x_Pred[7,7]) + (A_Mat[1,8] * x_Pred[7,8]) + (B_Mat[1,1] * u_Seq[8,1]) + (B_Mat[1,2] * u_Seq[8,2]) + (B_Mat[1,3] * u_Seq[8,3]) + (B_Mat[1,4] * u_Seq[8,4]) + (B_Mat[1,5] * u_Seq[8,5]) + (B_Mat[1,6] * u_Seq[8,6]);
    x_Pred[8,2] := (A_Mat[2,1] * x_Pred[7,1]) + (A_Mat[2,2] * x_Pred[7,2]) + (A_Mat[2,3] * x_Pred[7,3]) + (A_Mat[2,4] * x_Pred[7,4]) + (A_Mat[2,5] * x_Pred[7,5]) + (A_Mat[2,6] * x_Pred[7,6]) + (A_Mat[2,7] * x_Pred[7,7]) + (A_Mat[2,8] * x_Pred[7,8]) + (B_Mat[2,1] * u_Seq[8,1]) + (B_Mat[2,2] * u_Seq[8,2]) + (B_Mat[2,3] * u_Seq[8,3]) + (B_Mat[2,4] * u_Seq[8,4]) + (B_Mat[2,5] * u_Seq[8,5]) + (B_Mat[2,6] * u_Seq[8,6]);
    x_Pred[8,3] := (A_Mat[3,1] * x_Pred[7,1]) + (A_Mat[3,2] * x_Pred[7,2]) + (A_Mat[3,3] * x_Pred[7,3]) + (A_Mat[3,4] * x_Pred[7,4]) + (A_Mat[3,5] * x_Pred[7,5]) + (A_Mat[3,6] * x_Pred[7,6]) + (A_Mat[3,7] * x_Pred[7,7]) + (A_Mat[3,8] * x_Pred[7,8]) + (B_Mat[3,1] * u_Seq[8,1]) + (B_Mat[3,2] * u_Seq[8,2]) + (B_Mat[3,3] * u_Seq[8,3]) + (B_Mat[3,4] * u_Seq[8,4]) + (B_Mat[3,5] * u_Seq[8,5]) + (B_Mat[3,6] * u_Seq[8,6]);
    x_Pred[8,4] := (A_Mat[4,1] * x_Pred[7,1]) + (A_Mat[4,2] * x_Pred[7,2]) + (A_Mat[4,3] * x_Pred[7,3]) + (A_Mat[4,4] * x_Pred[7,4]) + (A_Mat[4,5] * x_Pred[7,5]) + (A_Mat[4,6] * x_Pred[7,6]) + (A_Mat[4,7] * x_Pred[7,7]) + (A_Mat[4,8] * x_Pred[7,8]) + (B_Mat[4,1] * u_Seq[8,1]) + (B_Mat[4,2] * u_Seq[8,2]) + (B_Mat[4,3] * u_Seq[8,3]) + (B_Mat[4,4] * u_Seq[8,4]) + (B_Mat[4,5] * u_Seq[8,5]) + (B_Mat[4,6] * u_Seq[8,6]);
    x_Pred[8,5] := (A_Mat[5,1] * x_Pred[7,1]) + (A_Mat[5,2] * x_Pred[7,2]) + (A_Mat[5,3] * x_Pred[7,3]) + (A_Mat[5,4] * x_Pred[7,4]) + (A_Mat[5,5] * x_Pred[7,5]) + (A_Mat[5,6] * x_Pred[7,6]) + (A_Mat[5,7] * x_Pred[7,7]) + (A_Mat[5,8] * x_Pred[7,8]) + (B_Mat[5,1] * u_Seq[8,1]) + (B_Mat[5,2] * u_Seq[8,2]) + (B_Mat[5,3] * u_Seq[8,3]) + (B_Mat[5,4] * u_Seq[8,4]) + (B_Mat[5,5] * u_Seq[8,5]) + (B_Mat[5,6] * u_Seq[8,6]);
    x_Pred[8,6] := (A_Mat[6,1] * x_Pred[7,1]) + (A_Mat[6,2] * x_Pred[7,2]) + (A_Mat[6,3] * x_Pred[7,3]) + (A_Mat[6,4] * x_Pred[7,4]) + (A_Mat[6,5] * x_Pred[7,5]) + (A_Mat[6,6] * x_Pred[7,6]) + (A_Mat[6,7] * x_Pred[7,7]) + (A_Mat[6,8] * x_Pred[7,8]) + (B_Mat[6,1] * u_Seq[8,1]) + (B_Mat[6,2] * u_Seq[8,2]) + (B_Mat[6,3] * u_Seq[8,3]) + (B_Mat[6,4] * u_Seq[8,4]) + (B_Mat[6,5] * u_Seq[8,5]) + (B_Mat[6,6] * u_Seq[8,6]);
    x_Pred[8,7] := (A_Mat[7,1] * x_Pred[7,1]) + (A_Mat[7,2] * x_Pred[7,2]) + (A_Mat[7,3] * x_Pred[7,3]) + (A_Mat[7,4] * x_Pred[7,4]) + (A_Mat[7,5] * x_Pred[7,5]) + (A_Mat[7,6] * x_Pred[7,6]) + (A_Mat[7,7] * x_Pred[7,7]) + (A_Mat[7,8] * x_Pred[7,8]) + (B_Mat[7,1] * u_Seq[8,1]) + (B_Mat[7,2] * u_Seq[8,2]) + (B_Mat[7,3] * u_Seq[8,3]) + (B_Mat[7,4] * u_Seq[8,4]) + (B_Mat[7,5] * u_Seq[8,5]) + (B_Mat[7,6] * u_Seq[8,6]);
    x_Pred[8,8] := (A_Mat[8,1] * x_Pred[7,1]) + (A_Mat[8,2] * x_Pred[7,2]) + (A_Mat[8,3] * x_Pred[7,3]) + (A_Mat[8,4] * x_Pred[7,4]) + (A_Mat[8,5] * x_Pred[7,5]) + (A_Mat[8,6] * x_Pred[7,6]) + (A_Mat[8,7] * x_Pred[7,7]) + (A_Mat[8,8] * x_Pred[7,8]) + (B_Mat[8,1] * u_Seq[8,1]) + (B_Mat[8,2] * u_Seq[8,2]) + (B_Mat[8,3] * u_Seq[8,3]) + (B_Mat[8,4] * u_Seq[8,4]) + (B_Mat[8,5] * u_Seq[8,5]) + (B_Mat[8,6] * u_Seq[8,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[8,1] - x_Ref[8,1]) * (x_Pred[8,1] - x_Ref[8,1])) + (Q_Weight[2] * (x_Pred[8,2] - x_Ref[8,2]) * (x_Pred[8,2] - x_Ref[8,2])) + (Q_Weight[3] * (x_Pred[8,3] - x_Ref[8,3]) * (x_Pred[8,3] - x_Ref[8,3])) + (Q_Weight[4] * (x_Pred[8,4] - x_Ref[8,4]) * (x_Pred[8,4] - x_Ref[8,4])) + (Q_Weight[5] * (x_Pred[8,5] - x_Ref[8,5]) * (x_Pred[8,5] - x_Ref[8,5])) + (Q_Weight[6] * (x_Pred[8,6] - x_Ref[8,6]) * (x_Pred[8,6] - x_Ref[8,6])) + (Q_Weight[7] * (x_Pred[8,7] - x_Ref[8,7]) * (x_Pred[8,7] - x_Ref[8,7])) + (Q_Weight[8] * (x_Pred[8,8] - x_Ref[8,8]) * (x_Pred[8,8] - x_Ref[8,8]))
                 + (R_Weight[1] * u_Seq[8,1] * u_Seq[8,1]) + (R_Weight[2] * u_Seq[8,2] * u_Seq[8,2]) + (R_Weight[3] * u_Seq[8,3] * u_Seq[8,3]) + (R_Weight[4] * u_Seq[8,4] * u_Seq[8,4]) + (R_Weight[5] * u_Seq[8,5] * u_Seq[8,5]) + (R_Weight[6] * u_Seq[8,6] * u_Seq[8,6])
                 + (R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1]) * (u_Seq[8,1] - u_Seq[7,1])) + (R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2]) * (u_Seq[8,2] - u_Seq[7,2])) + (R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3]) * (u_Seq[8,3] - u_Seq[7,3])) + (R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4]) * (u_Seq[8,4] - u_Seq[7,4])) + (R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5]) * (u_Seq[8,5] - u_Seq[7,5])) + (R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6]) * (u_Seq[8,6] - u_Seq[7,6]));

    (* Terminal Riccati Penalty P at Horizon k=8 *)
    rMpcCostCurr := rMpcCostCurr + (P_Term[1] * (x_Pred[8,1] - x_Ref[8,1]) * (x_Pred[8,1] - x_Ref[8,1])) + (P_Term[2] * (x_Pred[8,2] - x_Ref[8,2]) * (x_Pred[8,2] - x_Ref[8,2])) + (P_Term[3] * (x_Pred[8,3] - x_Ref[8,3]) * (x_Pred[8,3] - x_Ref[8,3])) + (P_Term[4] * (x_Pred[8,4] - x_Ref[8,4]) * (x_Pred[8,4] - x_Ref[8,4])) + (P_Term[5] * (x_Pred[8,5] - x_Ref[8,5]) * (x_Pred[8,5] - x_Ref[8,5])) + (P_Term[6] * (x_Pred[8,6] - x_Ref[8,6]) * (x_Pred[8,6] - x_Ref[8,6])) + (P_Term[7] * (x_Pred[8,7] - x_Ref[8,7]) * (x_Pred[8,7] - x_Ref[8,7])) + (P_Term[8] * (x_Pred[8,8] - x_Ref[8,8]) * (x_Pred[8,8] - x_Ref[8,8]));

    (* Backward Adjoint Costate Propagation lambda_Adj[8..1, 1..8] *)
    lambda_Adj[8,1] := 2.0 * (P_Term[1] + Q_Weight[1]) * (x_Pred[8,1] - x_Ref[8,1]);
    lambda_Adj[8,2] := 2.0 * (P_Term[2] + Q_Weight[2]) * (x_Pred[8,2] - x_Ref[8,2]);
    lambda_Adj[8,3] := 2.0 * (P_Term[3] + Q_Weight[3]) * (x_Pred[8,3] - x_Ref[8,3]);
    lambda_Adj[8,4] := 2.0 * (P_Term[4] + Q_Weight[4]) * (x_Pred[8,4] - x_Ref[8,4]);
    lambda_Adj[8,5] := 2.0 * (P_Term[5] + Q_Weight[5]) * (x_Pred[8,5] - x_Ref[8,5]);
    lambda_Adj[8,6] := 2.0 * (P_Term[6] + Q_Weight[6]) * (x_Pred[8,6] - x_Ref[8,6]);
    lambda_Adj[8,7] := 2.0 * (P_Term[7] + Q_Weight[7]) * (x_Pred[8,7] - x_Ref[8,7]);
    lambda_Adj[8,8] := 2.0 * (P_Term[8] + Q_Weight[8]) * (x_Pred[8,8] - x_Ref[8,8]);
    lambda_Adj[7,1] := (2.0 * Q_Weight[1] * (x_Pred[7,1] - x_Ref[7,1])) + (A_Mat[1,1] * lambda_Adj[8,1]) + (A_Mat[2,1] * lambda_Adj[8,2]) + (A_Mat[3,1] * lambda_Adj[8,3]) + (A_Mat[4,1] * lambda_Adj[8,4]) + (A_Mat[5,1] * lambda_Adj[8,5]) + (A_Mat[6,1] * lambda_Adj[8,6]) + (A_Mat[7,1] * lambda_Adj[8,7]) + (A_Mat[8,1] * lambda_Adj[8,8]);
    lambda_Adj[7,2] := (2.0 * Q_Weight[2] * (x_Pred[7,2] - x_Ref[7,2])) + (A_Mat[1,2] * lambda_Adj[8,1]) + (A_Mat[2,2] * lambda_Adj[8,2]) + (A_Mat[3,2] * lambda_Adj[8,3]) + (A_Mat[4,2] * lambda_Adj[8,4]) + (A_Mat[5,2] * lambda_Adj[8,5]) + (A_Mat[6,2] * lambda_Adj[8,6]) + (A_Mat[7,2] * lambda_Adj[8,7]) + (A_Mat[8,2] * lambda_Adj[8,8]);
    lambda_Adj[7,3] := (2.0 * Q_Weight[3] * (x_Pred[7,3] - x_Ref[7,3])) + (A_Mat[1,3] * lambda_Adj[8,1]) + (A_Mat[2,3] * lambda_Adj[8,2]) + (A_Mat[3,3] * lambda_Adj[8,3]) + (A_Mat[4,3] * lambda_Adj[8,4]) + (A_Mat[5,3] * lambda_Adj[8,5]) + (A_Mat[6,3] * lambda_Adj[8,6]) + (A_Mat[7,3] * lambda_Adj[8,7]) + (A_Mat[8,3] * lambda_Adj[8,8]);
    lambda_Adj[7,4] := (2.0 * Q_Weight[4] * (x_Pred[7,4] - x_Ref[7,4])) + (A_Mat[1,4] * lambda_Adj[8,1]) + (A_Mat[2,4] * lambda_Adj[8,2]) + (A_Mat[3,4] * lambda_Adj[8,3]) + (A_Mat[4,4] * lambda_Adj[8,4]) + (A_Mat[5,4] * lambda_Adj[8,5]) + (A_Mat[6,4] * lambda_Adj[8,6]) + (A_Mat[7,4] * lambda_Adj[8,7]) + (A_Mat[8,4] * lambda_Adj[8,8]);
    lambda_Adj[7,5] := (2.0 * Q_Weight[5] * (x_Pred[7,5] - x_Ref[7,5])) + (A_Mat[1,5] * lambda_Adj[8,1]) + (A_Mat[2,5] * lambda_Adj[8,2]) + (A_Mat[3,5] * lambda_Adj[8,3]) + (A_Mat[4,5] * lambda_Adj[8,4]) + (A_Mat[5,5] * lambda_Adj[8,5]) + (A_Mat[6,5] * lambda_Adj[8,6]) + (A_Mat[7,5] * lambda_Adj[8,7]) + (A_Mat[8,5] * lambda_Adj[8,8]);
    lambda_Adj[7,6] := (2.0 * Q_Weight[6] * (x_Pred[7,6] - x_Ref[7,6])) + (A_Mat[1,6] * lambda_Adj[8,1]) + (A_Mat[2,6] * lambda_Adj[8,2]) + (A_Mat[3,6] * lambda_Adj[8,3]) + (A_Mat[4,6] * lambda_Adj[8,4]) + (A_Mat[5,6] * lambda_Adj[8,5]) + (A_Mat[6,6] * lambda_Adj[8,6]) + (A_Mat[7,6] * lambda_Adj[8,7]) + (A_Mat[8,6] * lambda_Adj[8,8]);
    lambda_Adj[7,7] := (2.0 * Q_Weight[7] * (x_Pred[7,7] - x_Ref[7,7])) + (A_Mat[1,7] * lambda_Adj[8,1]) + (A_Mat[2,7] * lambda_Adj[8,2]) + (A_Mat[3,7] * lambda_Adj[8,3]) + (A_Mat[4,7] * lambda_Adj[8,4]) + (A_Mat[5,7] * lambda_Adj[8,5]) + (A_Mat[6,7] * lambda_Adj[8,6]) + (A_Mat[7,7] * lambda_Adj[8,7]) + (A_Mat[8,7] * lambda_Adj[8,8]);
    lambda_Adj[7,8] := (2.0 * Q_Weight[8] * (x_Pred[7,8] - x_Ref[7,8])) + (A_Mat[1,8] * lambda_Adj[8,1]) + (A_Mat[2,8] * lambda_Adj[8,2]) + (A_Mat[3,8] * lambda_Adj[8,3]) + (A_Mat[4,8] * lambda_Adj[8,4]) + (A_Mat[5,8] * lambda_Adj[8,5]) + (A_Mat[6,8] * lambda_Adj[8,6]) + (A_Mat[7,8] * lambda_Adj[8,7]) + (A_Mat[8,8] * lambda_Adj[8,8]);
    lambda_Adj[6,1] := (2.0 * Q_Weight[1] * (x_Pred[6,1] - x_Ref[6,1])) + (A_Mat[1,1] * lambda_Adj[7,1]) + (A_Mat[2,1] * lambda_Adj[7,2]) + (A_Mat[3,1] * lambda_Adj[7,3]) + (A_Mat[4,1] * lambda_Adj[7,4]) + (A_Mat[5,1] * lambda_Adj[7,5]) + (A_Mat[6,1] * lambda_Adj[7,6]) + (A_Mat[7,1] * lambda_Adj[7,7]) + (A_Mat[8,1] * lambda_Adj[7,8]);
    lambda_Adj[6,2] := (2.0 * Q_Weight[2] * (x_Pred[6,2] - x_Ref[6,2])) + (A_Mat[1,2] * lambda_Adj[7,1]) + (A_Mat[2,2] * lambda_Adj[7,2]) + (A_Mat[3,2] * lambda_Adj[7,3]) + (A_Mat[4,2] * lambda_Adj[7,4]) + (A_Mat[5,2] * lambda_Adj[7,5]) + (A_Mat[6,2] * lambda_Adj[7,6]) + (A_Mat[7,2] * lambda_Adj[7,7]) + (A_Mat[8,2] * lambda_Adj[7,8]);
    lambda_Adj[6,3] := (2.0 * Q_Weight[3] * (x_Pred[6,3] - x_Ref[6,3])) + (A_Mat[1,3] * lambda_Adj[7,1]) + (A_Mat[2,3] * lambda_Adj[7,2]) + (A_Mat[3,3] * lambda_Adj[7,3]) + (A_Mat[4,3] * lambda_Adj[7,4]) + (A_Mat[5,3] * lambda_Adj[7,5]) + (A_Mat[6,3] * lambda_Adj[7,6]) + (A_Mat[7,3] * lambda_Adj[7,7]) + (A_Mat[8,3] * lambda_Adj[7,8]);
    lambda_Adj[6,4] := (2.0 * Q_Weight[4] * (x_Pred[6,4] - x_Ref[6,4])) + (A_Mat[1,4] * lambda_Adj[7,1]) + (A_Mat[2,4] * lambda_Adj[7,2]) + (A_Mat[3,4] * lambda_Adj[7,3]) + (A_Mat[4,4] * lambda_Adj[7,4]) + (A_Mat[5,4] * lambda_Adj[7,5]) + (A_Mat[6,4] * lambda_Adj[7,6]) + (A_Mat[7,4] * lambda_Adj[7,7]) + (A_Mat[8,4] * lambda_Adj[7,8]);
    lambda_Adj[6,5] := (2.0 * Q_Weight[5] * (x_Pred[6,5] - x_Ref[6,5])) + (A_Mat[1,5] * lambda_Adj[7,1]) + (A_Mat[2,5] * lambda_Adj[7,2]) + (A_Mat[3,5] * lambda_Adj[7,3]) + (A_Mat[4,5] * lambda_Adj[7,4]) + (A_Mat[5,5] * lambda_Adj[7,5]) + (A_Mat[6,5] * lambda_Adj[7,6]) + (A_Mat[7,5] * lambda_Adj[7,7]) + (A_Mat[8,5] * lambda_Adj[7,8]);
    lambda_Adj[6,6] := (2.0 * Q_Weight[6] * (x_Pred[6,6] - x_Ref[6,6])) + (A_Mat[1,6] * lambda_Adj[7,1]) + (A_Mat[2,6] * lambda_Adj[7,2]) + (A_Mat[3,6] * lambda_Adj[7,3]) + (A_Mat[4,6] * lambda_Adj[7,4]) + (A_Mat[5,6] * lambda_Adj[7,5]) + (A_Mat[6,6] * lambda_Adj[7,6]) + (A_Mat[7,6] * lambda_Adj[7,7]) + (A_Mat[8,6] * lambda_Adj[7,8]);
    lambda_Adj[6,7] := (2.0 * Q_Weight[7] * (x_Pred[6,7] - x_Ref[6,7])) + (A_Mat[1,7] * lambda_Adj[7,1]) + (A_Mat[2,7] * lambda_Adj[7,2]) + (A_Mat[3,7] * lambda_Adj[7,3]) + (A_Mat[4,7] * lambda_Adj[7,4]) + (A_Mat[5,7] * lambda_Adj[7,5]) + (A_Mat[6,7] * lambda_Adj[7,6]) + (A_Mat[7,7] * lambda_Adj[7,7]) + (A_Mat[8,7] * lambda_Adj[7,8]);
    lambda_Adj[6,8] := (2.0 * Q_Weight[8] * (x_Pred[6,8] - x_Ref[6,8])) + (A_Mat[1,8] * lambda_Adj[7,1]) + (A_Mat[2,8] * lambda_Adj[7,2]) + (A_Mat[3,8] * lambda_Adj[7,3]) + (A_Mat[4,8] * lambda_Adj[7,4]) + (A_Mat[5,8] * lambda_Adj[7,5]) + (A_Mat[6,8] * lambda_Adj[7,6]) + (A_Mat[7,8] * lambda_Adj[7,7]) + (A_Mat[8,8] * lambda_Adj[7,8]);
    lambda_Adj[5,1] := (2.0 * Q_Weight[1] * (x_Pred[5,1] - x_Ref[5,1])) + (A_Mat[1,1] * lambda_Adj[6,1]) + (A_Mat[2,1] * lambda_Adj[6,2]) + (A_Mat[3,1] * lambda_Adj[6,3]) + (A_Mat[4,1] * lambda_Adj[6,4]) + (A_Mat[5,1] * lambda_Adj[6,5]) + (A_Mat[6,1] * lambda_Adj[6,6]) + (A_Mat[7,1] * lambda_Adj[6,7]) + (A_Mat[8,1] * lambda_Adj[6,8]);
    lambda_Adj[5,2] := (2.0 * Q_Weight[2] * (x_Pred[5,2] - x_Ref[5,2])) + (A_Mat[1,2] * lambda_Adj[6,1]) + (A_Mat[2,2] * lambda_Adj[6,2]) + (A_Mat[3,2] * lambda_Adj[6,3]) + (A_Mat[4,2] * lambda_Adj[6,4]) + (A_Mat[5,2] * lambda_Adj[6,5]) + (A_Mat[6,2] * lambda_Adj[6,6]) + (A_Mat[7,2] * lambda_Adj[6,7]) + (A_Mat[8,2] * lambda_Adj[6,8]);
    lambda_Adj[5,3] := (2.0 * Q_Weight[3] * (x_Pred[5,3] - x_Ref[5,3])) + (A_Mat[1,3] * lambda_Adj[6,1]) + (A_Mat[2,3] * lambda_Adj[6,2]) + (A_Mat[3,3] * lambda_Adj[6,3]) + (A_Mat[4,3] * lambda_Adj[6,4]) + (A_Mat[5,3] * lambda_Adj[6,5]) + (A_Mat[6,3] * lambda_Adj[6,6]) + (A_Mat[7,3] * lambda_Adj[6,7]) + (A_Mat[8,3] * lambda_Adj[6,8]);
    lambda_Adj[5,4] := (2.0 * Q_Weight[4] * (x_Pred[5,4] - x_Ref[5,4])) + (A_Mat[1,4] * lambda_Adj[6,1]) + (A_Mat[2,4] * lambda_Adj[6,2]) + (A_Mat[3,4] * lambda_Adj[6,3]) + (A_Mat[4,4] * lambda_Adj[6,4]) + (A_Mat[5,4] * lambda_Adj[6,5]) + (A_Mat[6,4] * lambda_Adj[6,6]) + (A_Mat[7,4] * lambda_Adj[6,7]) + (A_Mat[8,4] * lambda_Adj[6,8]);
    lambda_Adj[5,5] := (2.0 * Q_Weight[5] * (x_Pred[5,5] - x_Ref[5,5])) + (A_Mat[1,5] * lambda_Adj[6,1]) + (A_Mat[2,5] * lambda_Adj[6,2]) + (A_Mat[3,5] * lambda_Adj[6,3]) + (A_Mat[4,5] * lambda_Adj[6,4]) + (A_Mat[5,5] * lambda_Adj[6,5]) + (A_Mat[6,5] * lambda_Adj[6,6]) + (A_Mat[7,5] * lambda_Adj[6,7]) + (A_Mat[8,5] * lambda_Adj[6,8]);
    lambda_Adj[5,6] := (2.0 * Q_Weight[6] * (x_Pred[5,6] - x_Ref[5,6])) + (A_Mat[1,6] * lambda_Adj[6,1]) + (A_Mat[2,6] * lambda_Adj[6,2]) + (A_Mat[3,6] * lambda_Adj[6,3]) + (A_Mat[4,6] * lambda_Adj[6,4]) + (A_Mat[5,6] * lambda_Adj[6,5]) + (A_Mat[6,6] * lambda_Adj[6,6]) + (A_Mat[7,6] * lambda_Adj[6,7]) + (A_Mat[8,6] * lambda_Adj[6,8]);
    lambda_Adj[5,7] := (2.0 * Q_Weight[7] * (x_Pred[5,7] - x_Ref[5,7])) + (A_Mat[1,7] * lambda_Adj[6,1]) + (A_Mat[2,7] * lambda_Adj[6,2]) + (A_Mat[3,7] * lambda_Adj[6,3]) + (A_Mat[4,7] * lambda_Adj[6,4]) + (A_Mat[5,7] * lambda_Adj[6,5]) + (A_Mat[6,7] * lambda_Adj[6,6]) + (A_Mat[7,7] * lambda_Adj[6,7]) + (A_Mat[8,7] * lambda_Adj[6,8]);
    lambda_Adj[5,8] := (2.0 * Q_Weight[8] * (x_Pred[5,8] - x_Ref[5,8])) + (A_Mat[1,8] * lambda_Adj[6,1]) + (A_Mat[2,8] * lambda_Adj[6,2]) + (A_Mat[3,8] * lambda_Adj[6,3]) + (A_Mat[4,8] * lambda_Adj[6,4]) + (A_Mat[5,8] * lambda_Adj[6,5]) + (A_Mat[6,8] * lambda_Adj[6,6]) + (A_Mat[7,8] * lambda_Adj[6,7]) + (A_Mat[8,8] * lambda_Adj[6,8]);
    lambda_Adj[4,1] := (2.0 * Q_Weight[1] * (x_Pred[4,1] - x_Ref[4,1])) + (A_Mat[1,1] * lambda_Adj[5,1]) + (A_Mat[2,1] * lambda_Adj[5,2]) + (A_Mat[3,1] * lambda_Adj[5,3]) + (A_Mat[4,1] * lambda_Adj[5,4]) + (A_Mat[5,1] * lambda_Adj[5,5]) + (A_Mat[6,1] * lambda_Adj[5,6]) + (A_Mat[7,1] * lambda_Adj[5,7]) + (A_Mat[8,1] * lambda_Adj[5,8]);
    lambda_Adj[4,2] := (2.0 * Q_Weight[2] * (x_Pred[4,2] - x_Ref[4,2])) + (A_Mat[1,2] * lambda_Adj[5,1]) + (A_Mat[2,2] * lambda_Adj[5,2]) + (A_Mat[3,2] * lambda_Adj[5,3]) + (A_Mat[4,2] * lambda_Adj[5,4]) + (A_Mat[5,2] * lambda_Adj[5,5]) + (A_Mat[6,2] * lambda_Adj[5,6]) + (A_Mat[7,2] * lambda_Adj[5,7]) + (A_Mat[8,2] * lambda_Adj[5,8]);
    lambda_Adj[4,3] := (2.0 * Q_Weight[3] * (x_Pred[4,3] - x_Ref[4,3])) + (A_Mat[1,3] * lambda_Adj[5,1]) + (A_Mat[2,3] * lambda_Adj[5,2]) + (A_Mat[3,3] * lambda_Adj[5,3]) + (A_Mat[4,3] * lambda_Adj[5,4]) + (A_Mat[5,3] * lambda_Adj[5,5]) + (A_Mat[6,3] * lambda_Adj[5,6]) + (A_Mat[7,3] * lambda_Adj[5,7]) + (A_Mat[8,3] * lambda_Adj[5,8]);
    lambda_Adj[4,4] := (2.0 * Q_Weight[4] * (x_Pred[4,4] - x_Ref[4,4])) + (A_Mat[1,4] * lambda_Adj[5,1]) + (A_Mat[2,4] * lambda_Adj[5,2]) + (A_Mat[3,4] * lambda_Adj[5,3]) + (A_Mat[4,4] * lambda_Adj[5,4]) + (A_Mat[5,4] * lambda_Adj[5,5]) + (A_Mat[6,4] * lambda_Adj[5,6]) + (A_Mat[7,4] * lambda_Adj[5,7]) + (A_Mat[8,4] * lambda_Adj[5,8]);
    lambda_Adj[4,5] := (2.0 * Q_Weight[5] * (x_Pred[4,5] - x_Ref[4,5])) + (A_Mat[1,5] * lambda_Adj[5,1]) + (A_Mat[2,5] * lambda_Adj[5,2]) + (A_Mat[3,5] * lambda_Adj[5,3]) + (A_Mat[4,5] * lambda_Adj[5,4]) + (A_Mat[5,5] * lambda_Adj[5,5]) + (A_Mat[6,5] * lambda_Adj[5,6]) + (A_Mat[7,5] * lambda_Adj[5,7]) + (A_Mat[8,5] * lambda_Adj[5,8]);
    lambda_Adj[4,6] := (2.0 * Q_Weight[6] * (x_Pred[4,6] - x_Ref[4,6])) + (A_Mat[1,6] * lambda_Adj[5,1]) + (A_Mat[2,6] * lambda_Adj[5,2]) + (A_Mat[3,6] * lambda_Adj[5,3]) + (A_Mat[4,6] * lambda_Adj[5,4]) + (A_Mat[5,6] * lambda_Adj[5,5]) + (A_Mat[6,6] * lambda_Adj[5,6]) + (A_Mat[7,6] * lambda_Adj[5,7]) + (A_Mat[8,6] * lambda_Adj[5,8]);
    lambda_Adj[4,7] := (2.0 * Q_Weight[7] * (x_Pred[4,7] - x_Ref[4,7])) + (A_Mat[1,7] * lambda_Adj[5,1]) + (A_Mat[2,7] * lambda_Adj[5,2]) + (A_Mat[3,7] * lambda_Adj[5,3]) + (A_Mat[4,7] * lambda_Adj[5,4]) + (A_Mat[5,7] * lambda_Adj[5,5]) + (A_Mat[6,7] * lambda_Adj[5,6]) + (A_Mat[7,7] * lambda_Adj[5,7]) + (A_Mat[8,7] * lambda_Adj[5,8]);
    lambda_Adj[4,8] := (2.0 * Q_Weight[8] * (x_Pred[4,8] - x_Ref[4,8])) + (A_Mat[1,8] * lambda_Adj[5,1]) + (A_Mat[2,8] * lambda_Adj[5,2]) + (A_Mat[3,8] * lambda_Adj[5,3]) + (A_Mat[4,8] * lambda_Adj[5,4]) + (A_Mat[5,8] * lambda_Adj[5,5]) + (A_Mat[6,8] * lambda_Adj[5,6]) + (A_Mat[7,8] * lambda_Adj[5,7]) + (A_Mat[8,8] * lambda_Adj[5,8]);
    lambda_Adj[3,1] := (2.0 * Q_Weight[1] * (x_Pred[3,1] - x_Ref[3,1])) + (A_Mat[1,1] * lambda_Adj[4,1]) + (A_Mat[2,1] * lambda_Adj[4,2]) + (A_Mat[3,1] * lambda_Adj[4,3]) + (A_Mat[4,1] * lambda_Adj[4,4]) + (A_Mat[5,1] * lambda_Adj[4,5]) + (A_Mat[6,1] * lambda_Adj[4,6]) + (A_Mat[7,1] * lambda_Adj[4,7]) + (A_Mat[8,1] * lambda_Adj[4,8]);
    lambda_Adj[3,2] := (2.0 * Q_Weight[2] * (x_Pred[3,2] - x_Ref[3,2])) + (A_Mat[1,2] * lambda_Adj[4,1]) + (A_Mat[2,2] * lambda_Adj[4,2]) + (A_Mat[3,2] * lambda_Adj[4,3]) + (A_Mat[4,2] * lambda_Adj[4,4]) + (A_Mat[5,2] * lambda_Adj[4,5]) + (A_Mat[6,2] * lambda_Adj[4,6]) + (A_Mat[7,2] * lambda_Adj[4,7]) + (A_Mat[8,2] * lambda_Adj[4,8]);
    lambda_Adj[3,3] := (2.0 * Q_Weight[3] * (x_Pred[3,3] - x_Ref[3,3])) + (A_Mat[1,3] * lambda_Adj[4,1]) + (A_Mat[2,3] * lambda_Adj[4,2]) + (A_Mat[3,3] * lambda_Adj[4,3]) + (A_Mat[4,3] * lambda_Adj[4,4]) + (A_Mat[5,3] * lambda_Adj[4,5]) + (A_Mat[6,3] * lambda_Adj[4,6]) + (A_Mat[7,3] * lambda_Adj[4,7]) + (A_Mat[8,3] * lambda_Adj[4,8]);
    lambda_Adj[3,4] := (2.0 * Q_Weight[4] * (x_Pred[3,4] - x_Ref[3,4])) + (A_Mat[1,4] * lambda_Adj[4,1]) + (A_Mat[2,4] * lambda_Adj[4,2]) + (A_Mat[3,4] * lambda_Adj[4,3]) + (A_Mat[4,4] * lambda_Adj[4,4]) + (A_Mat[5,4] * lambda_Adj[4,5]) + (A_Mat[6,4] * lambda_Adj[4,6]) + (A_Mat[7,4] * lambda_Adj[4,7]) + (A_Mat[8,4] * lambda_Adj[4,8]);
    lambda_Adj[3,5] := (2.0 * Q_Weight[5] * (x_Pred[3,5] - x_Ref[3,5])) + (A_Mat[1,5] * lambda_Adj[4,1]) + (A_Mat[2,5] * lambda_Adj[4,2]) + (A_Mat[3,5] * lambda_Adj[4,3]) + (A_Mat[4,5] * lambda_Adj[4,4]) + (A_Mat[5,5] * lambda_Adj[4,5]) + (A_Mat[6,5] * lambda_Adj[4,6]) + (A_Mat[7,5] * lambda_Adj[4,7]) + (A_Mat[8,5] * lambda_Adj[4,8]);
    lambda_Adj[3,6] := (2.0 * Q_Weight[6] * (x_Pred[3,6] - x_Ref[3,6])) + (A_Mat[1,6] * lambda_Adj[4,1]) + (A_Mat[2,6] * lambda_Adj[4,2]) + (A_Mat[3,6] * lambda_Adj[4,3]) + (A_Mat[4,6] * lambda_Adj[4,4]) + (A_Mat[5,6] * lambda_Adj[4,5]) + (A_Mat[6,6] * lambda_Adj[4,6]) + (A_Mat[7,6] * lambda_Adj[4,7]) + (A_Mat[8,6] * lambda_Adj[4,8]);
    lambda_Adj[3,7] := (2.0 * Q_Weight[7] * (x_Pred[3,7] - x_Ref[3,7])) + (A_Mat[1,7] * lambda_Adj[4,1]) + (A_Mat[2,7] * lambda_Adj[4,2]) + (A_Mat[3,7] * lambda_Adj[4,3]) + (A_Mat[4,7] * lambda_Adj[4,4]) + (A_Mat[5,7] * lambda_Adj[4,5]) + (A_Mat[6,7] * lambda_Adj[4,6]) + (A_Mat[7,7] * lambda_Adj[4,7]) + (A_Mat[8,7] * lambda_Adj[4,8]);
    lambda_Adj[3,8] := (2.0 * Q_Weight[8] * (x_Pred[3,8] - x_Ref[3,8])) + (A_Mat[1,8] * lambda_Adj[4,1]) + (A_Mat[2,8] * lambda_Adj[4,2]) + (A_Mat[3,8] * lambda_Adj[4,3]) + (A_Mat[4,8] * lambda_Adj[4,4]) + (A_Mat[5,8] * lambda_Adj[4,5]) + (A_Mat[6,8] * lambda_Adj[4,6]) + (A_Mat[7,8] * lambda_Adj[4,7]) + (A_Mat[8,8] * lambda_Adj[4,8]);
    lambda_Adj[2,1] := (2.0 * Q_Weight[1] * (x_Pred[2,1] - x_Ref[2,1])) + (A_Mat[1,1] * lambda_Adj[3,1]) + (A_Mat[2,1] * lambda_Adj[3,2]) + (A_Mat[3,1] * lambda_Adj[3,3]) + (A_Mat[4,1] * lambda_Adj[3,4]) + (A_Mat[5,1] * lambda_Adj[3,5]) + (A_Mat[6,1] * lambda_Adj[3,6]) + (A_Mat[7,1] * lambda_Adj[3,7]) + (A_Mat[8,1] * lambda_Adj[3,8]);
    lambda_Adj[2,2] := (2.0 * Q_Weight[2] * (x_Pred[2,2] - x_Ref[2,2])) + (A_Mat[1,2] * lambda_Adj[3,1]) + (A_Mat[2,2] * lambda_Adj[3,2]) + (A_Mat[3,2] * lambda_Adj[3,3]) + (A_Mat[4,2] * lambda_Adj[3,4]) + (A_Mat[5,2] * lambda_Adj[3,5]) + (A_Mat[6,2] * lambda_Adj[3,6]) + (A_Mat[7,2] * lambda_Adj[3,7]) + (A_Mat[8,2] * lambda_Adj[3,8]);
    lambda_Adj[2,3] := (2.0 * Q_Weight[3] * (x_Pred[2,3] - x_Ref[2,3])) + (A_Mat[1,3] * lambda_Adj[3,1]) + (A_Mat[2,3] * lambda_Adj[3,2]) + (A_Mat[3,3] * lambda_Adj[3,3]) + (A_Mat[4,3] * lambda_Adj[3,4]) + (A_Mat[5,3] * lambda_Adj[3,5]) + (A_Mat[6,3] * lambda_Adj[3,6]) + (A_Mat[7,3] * lambda_Adj[3,7]) + (A_Mat[8,3] * lambda_Adj[3,8]);
    lambda_Adj[2,4] := (2.0 * Q_Weight[4] * (x_Pred[2,4] - x_Ref[2,4])) + (A_Mat[1,4] * lambda_Adj[3,1]) + (A_Mat[2,4] * lambda_Adj[3,2]) + (A_Mat[3,4] * lambda_Adj[3,3]) + (A_Mat[4,4] * lambda_Adj[3,4]) + (A_Mat[5,4] * lambda_Adj[3,5]) + (A_Mat[6,4] * lambda_Adj[3,6]) + (A_Mat[7,4] * lambda_Adj[3,7]) + (A_Mat[8,4] * lambda_Adj[3,8]);
    lambda_Adj[2,5] := (2.0 * Q_Weight[5] * (x_Pred[2,5] - x_Ref[2,5])) + (A_Mat[1,5] * lambda_Adj[3,1]) + (A_Mat[2,5] * lambda_Adj[3,2]) + (A_Mat[3,5] * lambda_Adj[3,3]) + (A_Mat[4,5] * lambda_Adj[3,4]) + (A_Mat[5,5] * lambda_Adj[3,5]) + (A_Mat[6,5] * lambda_Adj[3,6]) + (A_Mat[7,5] * lambda_Adj[3,7]) + (A_Mat[8,5] * lambda_Adj[3,8]);
    lambda_Adj[2,6] := (2.0 * Q_Weight[6] * (x_Pred[2,6] - x_Ref[2,6])) + (A_Mat[1,6] * lambda_Adj[3,1]) + (A_Mat[2,6] * lambda_Adj[3,2]) + (A_Mat[3,6] * lambda_Adj[3,3]) + (A_Mat[4,6] * lambda_Adj[3,4]) + (A_Mat[5,6] * lambda_Adj[3,5]) + (A_Mat[6,6] * lambda_Adj[3,6]) + (A_Mat[7,6] * lambda_Adj[3,7]) + (A_Mat[8,6] * lambda_Adj[3,8]);
    lambda_Adj[2,7] := (2.0 * Q_Weight[7] * (x_Pred[2,7] - x_Ref[2,7])) + (A_Mat[1,7] * lambda_Adj[3,1]) + (A_Mat[2,7] * lambda_Adj[3,2]) + (A_Mat[3,7] * lambda_Adj[3,3]) + (A_Mat[4,7] * lambda_Adj[3,4]) + (A_Mat[5,7] * lambda_Adj[3,5]) + (A_Mat[6,7] * lambda_Adj[3,6]) + (A_Mat[7,7] * lambda_Adj[3,7]) + (A_Mat[8,7] * lambda_Adj[3,8]);
    lambda_Adj[2,8] := (2.0 * Q_Weight[8] * (x_Pred[2,8] - x_Ref[2,8])) + (A_Mat[1,8] * lambda_Adj[3,1]) + (A_Mat[2,8] * lambda_Adj[3,2]) + (A_Mat[3,8] * lambda_Adj[3,3]) + (A_Mat[4,8] * lambda_Adj[3,4]) + (A_Mat[5,8] * lambda_Adj[3,5]) + (A_Mat[6,8] * lambda_Adj[3,6]) + (A_Mat[7,8] * lambda_Adj[3,7]) + (A_Mat[8,8] * lambda_Adj[3,8]);
    lambda_Adj[1,1] := (2.0 * Q_Weight[1] * (x_Pred[1,1] - x_Ref[1,1])) + (A_Mat[1,1] * lambda_Adj[2,1]) + (A_Mat[2,1] * lambda_Adj[2,2]) + (A_Mat[3,1] * lambda_Adj[2,3]) + (A_Mat[4,1] * lambda_Adj[2,4]) + (A_Mat[5,1] * lambda_Adj[2,5]) + (A_Mat[6,1] * lambda_Adj[2,6]) + (A_Mat[7,1] * lambda_Adj[2,7]) + (A_Mat[8,1] * lambda_Adj[2,8]);
    lambda_Adj[1,2] := (2.0 * Q_Weight[2] * (x_Pred[1,2] - x_Ref[1,2])) + (A_Mat[1,2] * lambda_Adj[2,1]) + (A_Mat[2,2] * lambda_Adj[2,2]) + (A_Mat[3,2] * lambda_Adj[2,3]) + (A_Mat[4,2] * lambda_Adj[2,4]) + (A_Mat[5,2] * lambda_Adj[2,5]) + (A_Mat[6,2] * lambda_Adj[2,6]) + (A_Mat[7,2] * lambda_Adj[2,7]) + (A_Mat[8,2] * lambda_Adj[2,8]);
    lambda_Adj[1,3] := (2.0 * Q_Weight[3] * (x_Pred[1,3] - x_Ref[1,3])) + (A_Mat[1,3] * lambda_Adj[2,1]) + (A_Mat[2,3] * lambda_Adj[2,2]) + (A_Mat[3,3] * lambda_Adj[2,3]) + (A_Mat[4,3] * lambda_Adj[2,4]) + (A_Mat[5,3] * lambda_Adj[2,5]) + (A_Mat[6,3] * lambda_Adj[2,6]) + (A_Mat[7,3] * lambda_Adj[2,7]) + (A_Mat[8,3] * lambda_Adj[2,8]);
    lambda_Adj[1,4] := (2.0 * Q_Weight[4] * (x_Pred[1,4] - x_Ref[1,4])) + (A_Mat[1,4] * lambda_Adj[2,1]) + (A_Mat[2,4] * lambda_Adj[2,2]) + (A_Mat[3,4] * lambda_Adj[2,3]) + (A_Mat[4,4] * lambda_Adj[2,4]) + (A_Mat[5,4] * lambda_Adj[2,5]) + (A_Mat[6,4] * lambda_Adj[2,6]) + (A_Mat[7,4] * lambda_Adj[2,7]) + (A_Mat[8,4] * lambda_Adj[2,8]);
    lambda_Adj[1,5] := (2.0 * Q_Weight[5] * (x_Pred[1,5] - x_Ref[1,5])) + (A_Mat[1,5] * lambda_Adj[2,1]) + (A_Mat[2,5] * lambda_Adj[2,2]) + (A_Mat[3,5] * lambda_Adj[2,3]) + (A_Mat[4,5] * lambda_Adj[2,4]) + (A_Mat[5,5] * lambda_Adj[2,5]) + (A_Mat[6,5] * lambda_Adj[2,6]) + (A_Mat[7,5] * lambda_Adj[2,7]) + (A_Mat[8,5] * lambda_Adj[2,8]);
    lambda_Adj[1,6] := (2.0 * Q_Weight[6] * (x_Pred[1,6] - x_Ref[1,6])) + (A_Mat[1,6] * lambda_Adj[2,1]) + (A_Mat[2,6] * lambda_Adj[2,2]) + (A_Mat[3,6] * lambda_Adj[2,3]) + (A_Mat[4,6] * lambda_Adj[2,4]) + (A_Mat[5,6] * lambda_Adj[2,5]) + (A_Mat[6,6] * lambda_Adj[2,6]) + (A_Mat[7,6] * lambda_Adj[2,7]) + (A_Mat[8,6] * lambda_Adj[2,8]);
    lambda_Adj[1,7] := (2.0 * Q_Weight[7] * (x_Pred[1,7] - x_Ref[1,7])) + (A_Mat[1,7] * lambda_Adj[2,1]) + (A_Mat[2,7] * lambda_Adj[2,2]) + (A_Mat[3,7] * lambda_Adj[2,3]) + (A_Mat[4,7] * lambda_Adj[2,4]) + (A_Mat[5,7] * lambda_Adj[2,5]) + (A_Mat[6,7] * lambda_Adj[2,6]) + (A_Mat[7,7] * lambda_Adj[2,7]) + (A_Mat[8,7] * lambda_Adj[2,8]);
    lambda_Adj[1,8] := (2.0 * Q_Weight[8] * (x_Pred[1,8] - x_Ref[1,8])) + (A_Mat[1,8] * lambda_Adj[2,1]) + (A_Mat[2,8] * lambda_Adj[2,2]) + (A_Mat[3,8] * lambda_Adj[2,3]) + (A_Mat[4,8] * lambda_Adj[2,4]) + (A_Mat[5,8] * lambda_Adj[2,5]) + (A_Mat[6,8] * lambda_Adj[2,6]) + (A_Mat[7,8] * lambda_Adj[2,7]) + (A_Mat[8,8] * lambda_Adj[2,8]);

    (* Analytical Input Gradient, Projected Step & Slew Clamping *)
    grad_U[1,1] := (2.0 * R_Weight[1] * u_Seq[1,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[1,1] - u_Prev[1])) - (2.0 * R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1])) + (B_Mat[1,1] * lambda_Adj[1,1]) + (B_Mat[2,1] * lambda_Adj[1,2]) + (B_Mat[3,1] * lambda_Adj[1,3]) + (B_Mat[4,1] * lambda_Adj[1,4]) + (B_Mat[5,1] * lambda_Adj[1,5]) + (B_Mat[6,1] * lambda_Adj[1,6]) + (B_Mat[7,1] * lambda_Adj[1,7]) + (B_Mat[8,1] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,1] * grad_U[1,1]);
    rTmpVal := u_Seq[1,1] - (rMpcStepAlpha * grad_U[1,1]);
    IF rTmpVal > (u_Prev[1] + dU_Max[1]) THEN rTmpVal := u_Prev[1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Prev[1] - dU_Max[1]) THEN rTmpVal := u_Prev[1] - dU_Max[1]; END_IF;
    u_Seq[1,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[1,2] := (2.0 * R_Weight[2] * u_Seq[1,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[1,2] - u_Prev[2])) - (2.0 * R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2])) + (B_Mat[1,2] * lambda_Adj[1,1]) + (B_Mat[2,2] * lambda_Adj[1,2]) + (B_Mat[3,2] * lambda_Adj[1,3]) + (B_Mat[4,2] * lambda_Adj[1,4]) + (B_Mat[5,2] * lambda_Adj[1,5]) + (B_Mat[6,2] * lambda_Adj[1,6]) + (B_Mat[7,2] * lambda_Adj[1,7]) + (B_Mat[8,2] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,2] * grad_U[1,2]);
    rTmpVal := u_Seq[1,2] - (rMpcStepAlpha * grad_U[1,2]);
    IF rTmpVal > (u_Prev[2] + dU_Max[2]) THEN rTmpVal := u_Prev[2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Prev[2] - dU_Max[2]) THEN rTmpVal := u_Prev[2] - dU_Max[2]; END_IF;
    u_Seq[1,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[1,3] := (2.0 * R_Weight[3] * u_Seq[1,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[1,3] - u_Prev[3])) - (2.0 * R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3])) + (B_Mat[1,3] * lambda_Adj[1,1]) + (B_Mat[2,3] * lambda_Adj[1,2]) + (B_Mat[3,3] * lambda_Adj[1,3]) + (B_Mat[4,3] * lambda_Adj[1,4]) + (B_Mat[5,3] * lambda_Adj[1,5]) + (B_Mat[6,3] * lambda_Adj[1,6]) + (B_Mat[7,3] * lambda_Adj[1,7]) + (B_Mat[8,3] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,3] * grad_U[1,3]);
    rTmpVal := u_Seq[1,3] - (rMpcStepAlpha * grad_U[1,3]);
    IF rTmpVal > (u_Prev[3] + dU_Max[3]) THEN rTmpVal := u_Prev[3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Prev[3] - dU_Max[3]) THEN rTmpVal := u_Prev[3] - dU_Max[3]; END_IF;
    u_Seq[1,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[1,4] := (2.0 * R_Weight[4] * u_Seq[1,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[1,4] - u_Prev[4])) - (2.0 * R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4])) + (B_Mat[1,4] * lambda_Adj[1,1]) + (B_Mat[2,4] * lambda_Adj[1,2]) + (B_Mat[3,4] * lambda_Adj[1,3]) + (B_Mat[4,4] * lambda_Adj[1,4]) + (B_Mat[5,4] * lambda_Adj[1,5]) + (B_Mat[6,4] * lambda_Adj[1,6]) + (B_Mat[7,4] * lambda_Adj[1,7]) + (B_Mat[8,4] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,4] * grad_U[1,4]);
    rTmpVal := u_Seq[1,4] - (rMpcStepAlpha * grad_U[1,4]);
    IF rTmpVal > (u_Prev[4] + dU_Max[4]) THEN rTmpVal := u_Prev[4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Prev[4] - dU_Max[4]) THEN rTmpVal := u_Prev[4] - dU_Max[4]; END_IF;
    u_Seq[1,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[1,5] := (2.0 * R_Weight[5] * u_Seq[1,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[1,5] - u_Prev[5])) - (2.0 * R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5])) + (B_Mat[1,5] * lambda_Adj[1,1]) + (B_Mat[2,5] * lambda_Adj[1,2]) + (B_Mat[3,5] * lambda_Adj[1,3]) + (B_Mat[4,5] * lambda_Adj[1,4]) + (B_Mat[5,5] * lambda_Adj[1,5]) + (B_Mat[6,5] * lambda_Adj[1,6]) + (B_Mat[7,5] * lambda_Adj[1,7]) + (B_Mat[8,5] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,5] * grad_U[1,5]);
    rTmpVal := u_Seq[1,5] - (rMpcStepAlpha * grad_U[1,5]);
    IF rTmpVal > (u_Prev[5] + dU_Max[5]) THEN rTmpVal := u_Prev[5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Prev[5] - dU_Max[5]) THEN rTmpVal := u_Prev[5] - dU_Max[5]; END_IF;
    u_Seq[1,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[1,6] := (2.0 * R_Weight[6] * u_Seq[1,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[1,6] - u_Prev[6])) - (2.0 * R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6])) + (B_Mat[1,6] * lambda_Adj[1,1]) + (B_Mat[2,6] * lambda_Adj[1,2]) + (B_Mat[3,6] * lambda_Adj[1,3]) + (B_Mat[4,6] * lambda_Adj[1,4]) + (B_Mat[5,6] * lambda_Adj[1,5]) + (B_Mat[6,6] * lambda_Adj[1,6]) + (B_Mat[7,6] * lambda_Adj[1,7]) + (B_Mat[8,6] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,6] * grad_U[1,6]);
    rTmpVal := u_Seq[1,6] - (rMpcStepAlpha * grad_U[1,6]);
    IF rTmpVal > (u_Prev[6] + dU_Max[6]) THEN rTmpVal := u_Prev[6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Prev[6] - dU_Max[6]) THEN rTmpVal := u_Prev[6] - dU_Max[6]; END_IF;
    u_Seq[1,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[2,1] := (2.0 * R_Weight[1] * u_Seq[2,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1])) + (B_Mat[1,1] * lambda_Adj[2,1]) + (B_Mat[2,1] * lambda_Adj[2,2]) + (B_Mat[3,1] * lambda_Adj[2,3]) + (B_Mat[4,1] * lambda_Adj[2,4]) + (B_Mat[5,1] * lambda_Adj[2,5]) + (B_Mat[6,1] * lambda_Adj[2,6]) + (B_Mat[7,1] * lambda_Adj[2,7]) + (B_Mat[8,1] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,1] * grad_U[2,1]);
    rTmpVal := u_Seq[2,1] - (rMpcStepAlpha * grad_U[2,1]);
    IF rTmpVal > (u_Seq[1,1] + dU_Max[1]) THEN rTmpVal := u_Seq[1,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[1,1] - dU_Max[1]) THEN rTmpVal := u_Seq[1,1] - dU_Max[1]; END_IF;
    u_Seq[2,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[2,2] := (2.0 * R_Weight[2] * u_Seq[2,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2])) + (B_Mat[1,2] * lambda_Adj[2,1]) + (B_Mat[2,2] * lambda_Adj[2,2]) + (B_Mat[3,2] * lambda_Adj[2,3]) + (B_Mat[4,2] * lambda_Adj[2,4]) + (B_Mat[5,2] * lambda_Adj[2,5]) + (B_Mat[6,2] * lambda_Adj[2,6]) + (B_Mat[7,2] * lambda_Adj[2,7]) + (B_Mat[8,2] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,2] * grad_U[2,2]);
    rTmpVal := u_Seq[2,2] - (rMpcStepAlpha * grad_U[2,2]);
    IF rTmpVal > (u_Seq[1,2] + dU_Max[2]) THEN rTmpVal := u_Seq[1,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[1,2] - dU_Max[2]) THEN rTmpVal := u_Seq[1,2] - dU_Max[2]; END_IF;
    u_Seq[2,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[2,3] := (2.0 * R_Weight[3] * u_Seq[2,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3])) + (B_Mat[1,3] * lambda_Adj[2,1]) + (B_Mat[2,3] * lambda_Adj[2,2]) + (B_Mat[3,3] * lambda_Adj[2,3]) + (B_Mat[4,3] * lambda_Adj[2,4]) + (B_Mat[5,3] * lambda_Adj[2,5]) + (B_Mat[6,3] * lambda_Adj[2,6]) + (B_Mat[7,3] * lambda_Adj[2,7]) + (B_Mat[8,3] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,3] * grad_U[2,3]);
    rTmpVal := u_Seq[2,3] - (rMpcStepAlpha * grad_U[2,3]);
    IF rTmpVal > (u_Seq[1,3] + dU_Max[3]) THEN rTmpVal := u_Seq[1,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[1,3] - dU_Max[3]) THEN rTmpVal := u_Seq[1,3] - dU_Max[3]; END_IF;
    u_Seq[2,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[2,4] := (2.0 * R_Weight[4] * u_Seq[2,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4])) + (B_Mat[1,4] * lambda_Adj[2,1]) + (B_Mat[2,4] * lambda_Adj[2,2]) + (B_Mat[3,4] * lambda_Adj[2,3]) + (B_Mat[4,4] * lambda_Adj[2,4]) + (B_Mat[5,4] * lambda_Adj[2,5]) + (B_Mat[6,4] * lambda_Adj[2,6]) + (B_Mat[7,4] * lambda_Adj[2,7]) + (B_Mat[8,4] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,4] * grad_U[2,4]);
    rTmpVal := u_Seq[2,4] - (rMpcStepAlpha * grad_U[2,4]);
    IF rTmpVal > (u_Seq[1,4] + dU_Max[4]) THEN rTmpVal := u_Seq[1,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[1,4] - dU_Max[4]) THEN rTmpVal := u_Seq[1,4] - dU_Max[4]; END_IF;
    u_Seq[2,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[2,5] := (2.0 * R_Weight[5] * u_Seq[2,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5])) + (B_Mat[1,5] * lambda_Adj[2,1]) + (B_Mat[2,5] * lambda_Adj[2,2]) + (B_Mat[3,5] * lambda_Adj[2,3]) + (B_Mat[4,5] * lambda_Adj[2,4]) + (B_Mat[5,5] * lambda_Adj[2,5]) + (B_Mat[6,5] * lambda_Adj[2,6]) + (B_Mat[7,5] * lambda_Adj[2,7]) + (B_Mat[8,5] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,5] * grad_U[2,5]);
    rTmpVal := u_Seq[2,5] - (rMpcStepAlpha * grad_U[2,5]);
    IF rTmpVal > (u_Seq[1,5] + dU_Max[5]) THEN rTmpVal := u_Seq[1,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[1,5] - dU_Max[5]) THEN rTmpVal := u_Seq[1,5] - dU_Max[5]; END_IF;
    u_Seq[2,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[2,6] := (2.0 * R_Weight[6] * u_Seq[2,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6])) + (B_Mat[1,6] * lambda_Adj[2,1]) + (B_Mat[2,6] * lambda_Adj[2,2]) + (B_Mat[3,6] * lambda_Adj[2,3]) + (B_Mat[4,6] * lambda_Adj[2,4]) + (B_Mat[5,6] * lambda_Adj[2,5]) + (B_Mat[6,6] * lambda_Adj[2,6]) + (B_Mat[7,6] * lambda_Adj[2,7]) + (B_Mat[8,6] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,6] * grad_U[2,6]);
    rTmpVal := u_Seq[2,6] - (rMpcStepAlpha * grad_U[2,6]);
    IF rTmpVal > (u_Seq[1,6] + dU_Max[6]) THEN rTmpVal := u_Seq[1,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[1,6] - dU_Max[6]) THEN rTmpVal := u_Seq[1,6] - dU_Max[6]; END_IF;
    u_Seq[2,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[3,1] := (2.0 * R_Weight[1] * u_Seq[3,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1])) + (B_Mat[1,1] * lambda_Adj[3,1]) + (B_Mat[2,1] * lambda_Adj[3,2]) + (B_Mat[3,1] * lambda_Adj[3,3]) + (B_Mat[4,1] * lambda_Adj[3,4]) + (B_Mat[5,1] * lambda_Adj[3,5]) + (B_Mat[6,1] * lambda_Adj[3,6]) + (B_Mat[7,1] * lambda_Adj[3,7]) + (B_Mat[8,1] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,1] * grad_U[3,1]);
    rTmpVal := u_Seq[3,1] - (rMpcStepAlpha * grad_U[3,1]);
    IF rTmpVal > (u_Seq[2,1] + dU_Max[1]) THEN rTmpVal := u_Seq[2,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[2,1] - dU_Max[1]) THEN rTmpVal := u_Seq[2,1] - dU_Max[1]; END_IF;
    u_Seq[3,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[3,2] := (2.0 * R_Weight[2] * u_Seq[3,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2])) + (B_Mat[1,2] * lambda_Adj[3,1]) + (B_Mat[2,2] * lambda_Adj[3,2]) + (B_Mat[3,2] * lambda_Adj[3,3]) + (B_Mat[4,2] * lambda_Adj[3,4]) + (B_Mat[5,2] * lambda_Adj[3,5]) + (B_Mat[6,2] * lambda_Adj[3,6]) + (B_Mat[7,2] * lambda_Adj[3,7]) + (B_Mat[8,2] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,2] * grad_U[3,2]);
    rTmpVal := u_Seq[3,2] - (rMpcStepAlpha * grad_U[3,2]);
    IF rTmpVal > (u_Seq[2,2] + dU_Max[2]) THEN rTmpVal := u_Seq[2,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[2,2] - dU_Max[2]) THEN rTmpVal := u_Seq[2,2] - dU_Max[2]; END_IF;
    u_Seq[3,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[3,3] := (2.0 * R_Weight[3] * u_Seq[3,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3])) + (B_Mat[1,3] * lambda_Adj[3,1]) + (B_Mat[2,3] * lambda_Adj[3,2]) + (B_Mat[3,3] * lambda_Adj[3,3]) + (B_Mat[4,3] * lambda_Adj[3,4]) + (B_Mat[5,3] * lambda_Adj[3,5]) + (B_Mat[6,3] * lambda_Adj[3,6]) + (B_Mat[7,3] * lambda_Adj[3,7]) + (B_Mat[8,3] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,3] * grad_U[3,3]);
    rTmpVal := u_Seq[3,3] - (rMpcStepAlpha * grad_U[3,3]);
    IF rTmpVal > (u_Seq[2,3] + dU_Max[3]) THEN rTmpVal := u_Seq[2,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[2,3] - dU_Max[3]) THEN rTmpVal := u_Seq[2,3] - dU_Max[3]; END_IF;
    u_Seq[3,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[3,4] := (2.0 * R_Weight[4] * u_Seq[3,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4])) + (B_Mat[1,4] * lambda_Adj[3,1]) + (B_Mat[2,4] * lambda_Adj[3,2]) + (B_Mat[3,4] * lambda_Adj[3,3]) + (B_Mat[4,4] * lambda_Adj[3,4]) + (B_Mat[5,4] * lambda_Adj[3,5]) + (B_Mat[6,4] * lambda_Adj[3,6]) + (B_Mat[7,4] * lambda_Adj[3,7]) + (B_Mat[8,4] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,4] * grad_U[3,4]);
    rTmpVal := u_Seq[3,4] - (rMpcStepAlpha * grad_U[3,4]);
    IF rTmpVal > (u_Seq[2,4] + dU_Max[4]) THEN rTmpVal := u_Seq[2,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[2,4] - dU_Max[4]) THEN rTmpVal := u_Seq[2,4] - dU_Max[4]; END_IF;
    u_Seq[3,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[3,5] := (2.0 * R_Weight[5] * u_Seq[3,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5])) + (B_Mat[1,5] * lambda_Adj[3,1]) + (B_Mat[2,5] * lambda_Adj[3,2]) + (B_Mat[3,5] * lambda_Adj[3,3]) + (B_Mat[4,5] * lambda_Adj[3,4]) + (B_Mat[5,5] * lambda_Adj[3,5]) + (B_Mat[6,5] * lambda_Adj[3,6]) + (B_Mat[7,5] * lambda_Adj[3,7]) + (B_Mat[8,5] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,5] * grad_U[3,5]);
    rTmpVal := u_Seq[3,5] - (rMpcStepAlpha * grad_U[3,5]);
    IF rTmpVal > (u_Seq[2,5] + dU_Max[5]) THEN rTmpVal := u_Seq[2,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[2,5] - dU_Max[5]) THEN rTmpVal := u_Seq[2,5] - dU_Max[5]; END_IF;
    u_Seq[3,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[3,6] := (2.0 * R_Weight[6] * u_Seq[3,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6])) + (B_Mat[1,6] * lambda_Adj[3,1]) + (B_Mat[2,6] * lambda_Adj[3,2]) + (B_Mat[3,6] * lambda_Adj[3,3]) + (B_Mat[4,6] * lambda_Adj[3,4]) + (B_Mat[5,6] * lambda_Adj[3,5]) + (B_Mat[6,6] * lambda_Adj[3,6]) + (B_Mat[7,6] * lambda_Adj[3,7]) + (B_Mat[8,6] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,6] * grad_U[3,6]);
    rTmpVal := u_Seq[3,6] - (rMpcStepAlpha * grad_U[3,6]);
    IF rTmpVal > (u_Seq[2,6] + dU_Max[6]) THEN rTmpVal := u_Seq[2,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[2,6] - dU_Max[6]) THEN rTmpVal := u_Seq[2,6] - dU_Max[6]; END_IF;
    u_Seq[3,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[4,1] := (2.0 * R_Weight[1] * u_Seq[4,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1])) + (B_Mat[1,1] * lambda_Adj[4,1]) + (B_Mat[2,1] * lambda_Adj[4,2]) + (B_Mat[3,1] * lambda_Adj[4,3]) + (B_Mat[4,1] * lambda_Adj[4,4]) + (B_Mat[5,1] * lambda_Adj[4,5]) + (B_Mat[6,1] * lambda_Adj[4,6]) + (B_Mat[7,1] * lambda_Adj[4,7]) + (B_Mat[8,1] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,1] * grad_U[4,1]);
    rTmpVal := u_Seq[4,1] - (rMpcStepAlpha * grad_U[4,1]);
    IF rTmpVal > (u_Seq[3,1] + dU_Max[1]) THEN rTmpVal := u_Seq[3,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[3,1] - dU_Max[1]) THEN rTmpVal := u_Seq[3,1] - dU_Max[1]; END_IF;
    u_Seq[4,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[4,2] := (2.0 * R_Weight[2] * u_Seq[4,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2])) + (B_Mat[1,2] * lambda_Adj[4,1]) + (B_Mat[2,2] * lambda_Adj[4,2]) + (B_Mat[3,2] * lambda_Adj[4,3]) + (B_Mat[4,2] * lambda_Adj[4,4]) + (B_Mat[5,2] * lambda_Adj[4,5]) + (B_Mat[6,2] * lambda_Adj[4,6]) + (B_Mat[7,2] * lambda_Adj[4,7]) + (B_Mat[8,2] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,2] * grad_U[4,2]);
    rTmpVal := u_Seq[4,2] - (rMpcStepAlpha * grad_U[4,2]);
    IF rTmpVal > (u_Seq[3,2] + dU_Max[2]) THEN rTmpVal := u_Seq[3,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[3,2] - dU_Max[2]) THEN rTmpVal := u_Seq[3,2] - dU_Max[2]; END_IF;
    u_Seq[4,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[4,3] := (2.0 * R_Weight[3] * u_Seq[4,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3])) + (B_Mat[1,3] * lambda_Adj[4,1]) + (B_Mat[2,3] * lambda_Adj[4,2]) + (B_Mat[3,3] * lambda_Adj[4,3]) + (B_Mat[4,3] * lambda_Adj[4,4]) + (B_Mat[5,3] * lambda_Adj[4,5]) + (B_Mat[6,3] * lambda_Adj[4,6]) + (B_Mat[7,3] * lambda_Adj[4,7]) + (B_Mat[8,3] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,3] * grad_U[4,3]);
    rTmpVal := u_Seq[4,3] - (rMpcStepAlpha * grad_U[4,3]);
    IF rTmpVal > (u_Seq[3,3] + dU_Max[3]) THEN rTmpVal := u_Seq[3,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[3,3] - dU_Max[3]) THEN rTmpVal := u_Seq[3,3] - dU_Max[3]; END_IF;
    u_Seq[4,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[4,4] := (2.0 * R_Weight[4] * u_Seq[4,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4])) + (B_Mat[1,4] * lambda_Adj[4,1]) + (B_Mat[2,4] * lambda_Adj[4,2]) + (B_Mat[3,4] * lambda_Adj[4,3]) + (B_Mat[4,4] * lambda_Adj[4,4]) + (B_Mat[5,4] * lambda_Adj[4,5]) + (B_Mat[6,4] * lambda_Adj[4,6]) + (B_Mat[7,4] * lambda_Adj[4,7]) + (B_Mat[8,4] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,4] * grad_U[4,4]);
    rTmpVal := u_Seq[4,4] - (rMpcStepAlpha * grad_U[4,4]);
    IF rTmpVal > (u_Seq[3,4] + dU_Max[4]) THEN rTmpVal := u_Seq[3,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[3,4] - dU_Max[4]) THEN rTmpVal := u_Seq[3,4] - dU_Max[4]; END_IF;
    u_Seq[4,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[4,5] := (2.0 * R_Weight[5] * u_Seq[4,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5])) + (B_Mat[1,5] * lambda_Adj[4,1]) + (B_Mat[2,5] * lambda_Adj[4,2]) + (B_Mat[3,5] * lambda_Adj[4,3]) + (B_Mat[4,5] * lambda_Adj[4,4]) + (B_Mat[5,5] * lambda_Adj[4,5]) + (B_Mat[6,5] * lambda_Adj[4,6]) + (B_Mat[7,5] * lambda_Adj[4,7]) + (B_Mat[8,5] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,5] * grad_U[4,5]);
    rTmpVal := u_Seq[4,5] - (rMpcStepAlpha * grad_U[4,5]);
    IF rTmpVal > (u_Seq[3,5] + dU_Max[5]) THEN rTmpVal := u_Seq[3,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[3,5] - dU_Max[5]) THEN rTmpVal := u_Seq[3,5] - dU_Max[5]; END_IF;
    u_Seq[4,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[4,6] := (2.0 * R_Weight[6] * u_Seq[4,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6])) + (B_Mat[1,6] * lambda_Adj[4,1]) + (B_Mat[2,6] * lambda_Adj[4,2]) + (B_Mat[3,6] * lambda_Adj[4,3]) + (B_Mat[4,6] * lambda_Adj[4,4]) + (B_Mat[5,6] * lambda_Adj[4,5]) + (B_Mat[6,6] * lambda_Adj[4,6]) + (B_Mat[7,6] * lambda_Adj[4,7]) + (B_Mat[8,6] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,6] * grad_U[4,6]);
    rTmpVal := u_Seq[4,6] - (rMpcStepAlpha * grad_U[4,6]);
    IF rTmpVal > (u_Seq[3,6] + dU_Max[6]) THEN rTmpVal := u_Seq[3,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[3,6] - dU_Max[6]) THEN rTmpVal := u_Seq[3,6] - dU_Max[6]; END_IF;
    u_Seq[4,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[5,1] := (2.0 * R_Weight[1] * u_Seq[5,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1])) + (B_Mat[1,1] * lambda_Adj[5,1]) + (B_Mat[2,1] * lambda_Adj[5,2]) + (B_Mat[3,1] * lambda_Adj[5,3]) + (B_Mat[4,1] * lambda_Adj[5,4]) + (B_Mat[5,1] * lambda_Adj[5,5]) + (B_Mat[6,1] * lambda_Adj[5,6]) + (B_Mat[7,1] * lambda_Adj[5,7]) + (B_Mat[8,1] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,1] * grad_U[5,1]);
    rTmpVal := u_Seq[5,1] - (rMpcStepAlpha * grad_U[5,1]);
    IF rTmpVal > (u_Seq[4,1] + dU_Max[1]) THEN rTmpVal := u_Seq[4,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[4,1] - dU_Max[1]) THEN rTmpVal := u_Seq[4,1] - dU_Max[1]; END_IF;
    u_Seq[5,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[5,2] := (2.0 * R_Weight[2] * u_Seq[5,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2])) + (B_Mat[1,2] * lambda_Adj[5,1]) + (B_Mat[2,2] * lambda_Adj[5,2]) + (B_Mat[3,2] * lambda_Adj[5,3]) + (B_Mat[4,2] * lambda_Adj[5,4]) + (B_Mat[5,2] * lambda_Adj[5,5]) + (B_Mat[6,2] * lambda_Adj[5,6]) + (B_Mat[7,2] * lambda_Adj[5,7]) + (B_Mat[8,2] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,2] * grad_U[5,2]);
    rTmpVal := u_Seq[5,2] - (rMpcStepAlpha * grad_U[5,2]);
    IF rTmpVal > (u_Seq[4,2] + dU_Max[2]) THEN rTmpVal := u_Seq[4,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[4,2] - dU_Max[2]) THEN rTmpVal := u_Seq[4,2] - dU_Max[2]; END_IF;
    u_Seq[5,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[5,3] := (2.0 * R_Weight[3] * u_Seq[5,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3])) + (B_Mat[1,3] * lambda_Adj[5,1]) + (B_Mat[2,3] * lambda_Adj[5,2]) + (B_Mat[3,3] * lambda_Adj[5,3]) + (B_Mat[4,3] * lambda_Adj[5,4]) + (B_Mat[5,3] * lambda_Adj[5,5]) + (B_Mat[6,3] * lambda_Adj[5,6]) + (B_Mat[7,3] * lambda_Adj[5,7]) + (B_Mat[8,3] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,3] * grad_U[5,3]);
    rTmpVal := u_Seq[5,3] - (rMpcStepAlpha * grad_U[5,3]);
    IF rTmpVal > (u_Seq[4,3] + dU_Max[3]) THEN rTmpVal := u_Seq[4,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[4,3] - dU_Max[3]) THEN rTmpVal := u_Seq[4,3] - dU_Max[3]; END_IF;
    u_Seq[5,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[5,4] := (2.0 * R_Weight[4] * u_Seq[5,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4])) + (B_Mat[1,4] * lambda_Adj[5,1]) + (B_Mat[2,4] * lambda_Adj[5,2]) + (B_Mat[3,4] * lambda_Adj[5,3]) + (B_Mat[4,4] * lambda_Adj[5,4]) + (B_Mat[5,4] * lambda_Adj[5,5]) + (B_Mat[6,4] * lambda_Adj[5,6]) + (B_Mat[7,4] * lambda_Adj[5,7]) + (B_Mat[8,4] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,4] * grad_U[5,4]);
    rTmpVal := u_Seq[5,4] - (rMpcStepAlpha * grad_U[5,4]);
    IF rTmpVal > (u_Seq[4,4] + dU_Max[4]) THEN rTmpVal := u_Seq[4,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[4,4] - dU_Max[4]) THEN rTmpVal := u_Seq[4,4] - dU_Max[4]; END_IF;
    u_Seq[5,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[5,5] := (2.0 * R_Weight[5] * u_Seq[5,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5])) + (B_Mat[1,5] * lambda_Adj[5,1]) + (B_Mat[2,5] * lambda_Adj[5,2]) + (B_Mat[3,5] * lambda_Adj[5,3]) + (B_Mat[4,5] * lambda_Adj[5,4]) + (B_Mat[5,5] * lambda_Adj[5,5]) + (B_Mat[6,5] * lambda_Adj[5,6]) + (B_Mat[7,5] * lambda_Adj[5,7]) + (B_Mat[8,5] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,5] * grad_U[5,5]);
    rTmpVal := u_Seq[5,5] - (rMpcStepAlpha * grad_U[5,5]);
    IF rTmpVal > (u_Seq[4,5] + dU_Max[5]) THEN rTmpVal := u_Seq[4,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[4,5] - dU_Max[5]) THEN rTmpVal := u_Seq[4,5] - dU_Max[5]; END_IF;
    u_Seq[5,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[5,6] := (2.0 * R_Weight[6] * u_Seq[5,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6])) + (B_Mat[1,6] * lambda_Adj[5,1]) + (B_Mat[2,6] * lambda_Adj[5,2]) + (B_Mat[3,6] * lambda_Adj[5,3]) + (B_Mat[4,6] * lambda_Adj[5,4]) + (B_Mat[5,6] * lambda_Adj[5,5]) + (B_Mat[6,6] * lambda_Adj[5,6]) + (B_Mat[7,6] * lambda_Adj[5,7]) + (B_Mat[8,6] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,6] * grad_U[5,6]);
    rTmpVal := u_Seq[5,6] - (rMpcStepAlpha * grad_U[5,6]);
    IF rTmpVal > (u_Seq[4,6] + dU_Max[6]) THEN rTmpVal := u_Seq[4,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[4,6] - dU_Max[6]) THEN rTmpVal := u_Seq[4,6] - dU_Max[6]; END_IF;
    u_Seq[5,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[6,1] := (2.0 * R_Weight[1] * u_Seq[6,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1])) + (B_Mat[1,1] * lambda_Adj[6,1]) + (B_Mat[2,1] * lambda_Adj[6,2]) + (B_Mat[3,1] * lambda_Adj[6,3]) + (B_Mat[4,1] * lambda_Adj[6,4]) + (B_Mat[5,1] * lambda_Adj[6,5]) + (B_Mat[6,1] * lambda_Adj[6,6]) + (B_Mat[7,1] * lambda_Adj[6,7]) + (B_Mat[8,1] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,1] * grad_U[6,1]);
    rTmpVal := u_Seq[6,1] - (rMpcStepAlpha * grad_U[6,1]);
    IF rTmpVal > (u_Seq[5,1] + dU_Max[1]) THEN rTmpVal := u_Seq[5,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[5,1] - dU_Max[1]) THEN rTmpVal := u_Seq[5,1] - dU_Max[1]; END_IF;
    u_Seq[6,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[6,2] := (2.0 * R_Weight[2] * u_Seq[6,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2])) + (B_Mat[1,2] * lambda_Adj[6,1]) + (B_Mat[2,2] * lambda_Adj[6,2]) + (B_Mat[3,2] * lambda_Adj[6,3]) + (B_Mat[4,2] * lambda_Adj[6,4]) + (B_Mat[5,2] * lambda_Adj[6,5]) + (B_Mat[6,2] * lambda_Adj[6,6]) + (B_Mat[7,2] * lambda_Adj[6,7]) + (B_Mat[8,2] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,2] * grad_U[6,2]);
    rTmpVal := u_Seq[6,2] - (rMpcStepAlpha * grad_U[6,2]);
    IF rTmpVal > (u_Seq[5,2] + dU_Max[2]) THEN rTmpVal := u_Seq[5,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[5,2] - dU_Max[2]) THEN rTmpVal := u_Seq[5,2] - dU_Max[2]; END_IF;
    u_Seq[6,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[6,3] := (2.0 * R_Weight[3] * u_Seq[6,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3])) + (B_Mat[1,3] * lambda_Adj[6,1]) + (B_Mat[2,3] * lambda_Adj[6,2]) + (B_Mat[3,3] * lambda_Adj[6,3]) + (B_Mat[4,3] * lambda_Adj[6,4]) + (B_Mat[5,3] * lambda_Adj[6,5]) + (B_Mat[6,3] * lambda_Adj[6,6]) + (B_Mat[7,3] * lambda_Adj[6,7]) + (B_Mat[8,3] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,3] * grad_U[6,3]);
    rTmpVal := u_Seq[6,3] - (rMpcStepAlpha * grad_U[6,3]);
    IF rTmpVal > (u_Seq[5,3] + dU_Max[3]) THEN rTmpVal := u_Seq[5,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[5,3] - dU_Max[3]) THEN rTmpVal := u_Seq[5,3] - dU_Max[3]; END_IF;
    u_Seq[6,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[6,4] := (2.0 * R_Weight[4] * u_Seq[6,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4])) + (B_Mat[1,4] * lambda_Adj[6,1]) + (B_Mat[2,4] * lambda_Adj[6,2]) + (B_Mat[3,4] * lambda_Adj[6,3]) + (B_Mat[4,4] * lambda_Adj[6,4]) + (B_Mat[5,4] * lambda_Adj[6,5]) + (B_Mat[6,4] * lambda_Adj[6,6]) + (B_Mat[7,4] * lambda_Adj[6,7]) + (B_Mat[8,4] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,4] * grad_U[6,4]);
    rTmpVal := u_Seq[6,4] - (rMpcStepAlpha * grad_U[6,4]);
    IF rTmpVal > (u_Seq[5,4] + dU_Max[4]) THEN rTmpVal := u_Seq[5,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[5,4] - dU_Max[4]) THEN rTmpVal := u_Seq[5,4] - dU_Max[4]; END_IF;
    u_Seq[6,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[6,5] := (2.0 * R_Weight[5] * u_Seq[6,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5])) + (B_Mat[1,5] * lambda_Adj[6,1]) + (B_Mat[2,5] * lambda_Adj[6,2]) + (B_Mat[3,5] * lambda_Adj[6,3]) + (B_Mat[4,5] * lambda_Adj[6,4]) + (B_Mat[5,5] * lambda_Adj[6,5]) + (B_Mat[6,5] * lambda_Adj[6,6]) + (B_Mat[7,5] * lambda_Adj[6,7]) + (B_Mat[8,5] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,5] * grad_U[6,5]);
    rTmpVal := u_Seq[6,5] - (rMpcStepAlpha * grad_U[6,5]);
    IF rTmpVal > (u_Seq[5,5] + dU_Max[5]) THEN rTmpVal := u_Seq[5,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[5,5] - dU_Max[5]) THEN rTmpVal := u_Seq[5,5] - dU_Max[5]; END_IF;
    u_Seq[6,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[6,6] := (2.0 * R_Weight[6] * u_Seq[6,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6])) + (B_Mat[1,6] * lambda_Adj[6,1]) + (B_Mat[2,6] * lambda_Adj[6,2]) + (B_Mat[3,6] * lambda_Adj[6,3]) + (B_Mat[4,6] * lambda_Adj[6,4]) + (B_Mat[5,6] * lambda_Adj[6,5]) + (B_Mat[6,6] * lambda_Adj[6,6]) + (B_Mat[7,6] * lambda_Adj[6,7]) + (B_Mat[8,6] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,6] * grad_U[6,6]);
    rTmpVal := u_Seq[6,6] - (rMpcStepAlpha * grad_U[6,6]);
    IF rTmpVal > (u_Seq[5,6] + dU_Max[6]) THEN rTmpVal := u_Seq[5,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[5,6] - dU_Max[6]) THEN rTmpVal := u_Seq[5,6] - dU_Max[6]; END_IF;
    u_Seq[6,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[7,1] := (2.0 * R_Weight[1] * u_Seq[7,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1])) + (B_Mat[1,1] * lambda_Adj[7,1]) + (B_Mat[2,1] * lambda_Adj[7,2]) + (B_Mat[3,1] * lambda_Adj[7,3]) + (B_Mat[4,1] * lambda_Adj[7,4]) + (B_Mat[5,1] * lambda_Adj[7,5]) + (B_Mat[6,1] * lambda_Adj[7,6]) + (B_Mat[7,1] * lambda_Adj[7,7]) + (B_Mat[8,1] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,1] * grad_U[7,1]);
    rTmpVal := u_Seq[7,1] - (rMpcStepAlpha * grad_U[7,1]);
    IF rTmpVal > (u_Seq[6,1] + dU_Max[1]) THEN rTmpVal := u_Seq[6,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[6,1] - dU_Max[1]) THEN rTmpVal := u_Seq[6,1] - dU_Max[1]; END_IF;
    u_Seq[7,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[7,2] := (2.0 * R_Weight[2] * u_Seq[7,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2])) + (B_Mat[1,2] * lambda_Adj[7,1]) + (B_Mat[2,2] * lambda_Adj[7,2]) + (B_Mat[3,2] * lambda_Adj[7,3]) + (B_Mat[4,2] * lambda_Adj[7,4]) + (B_Mat[5,2] * lambda_Adj[7,5]) + (B_Mat[6,2] * lambda_Adj[7,6]) + (B_Mat[7,2] * lambda_Adj[7,7]) + (B_Mat[8,2] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,2] * grad_U[7,2]);
    rTmpVal := u_Seq[7,2] - (rMpcStepAlpha * grad_U[7,2]);
    IF rTmpVal > (u_Seq[6,2] + dU_Max[2]) THEN rTmpVal := u_Seq[6,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[6,2] - dU_Max[2]) THEN rTmpVal := u_Seq[6,2] - dU_Max[2]; END_IF;
    u_Seq[7,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[7,3] := (2.0 * R_Weight[3] * u_Seq[7,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3])) + (B_Mat[1,3] * lambda_Adj[7,1]) + (B_Mat[2,3] * lambda_Adj[7,2]) + (B_Mat[3,3] * lambda_Adj[7,3]) + (B_Mat[4,3] * lambda_Adj[7,4]) + (B_Mat[5,3] * lambda_Adj[7,5]) + (B_Mat[6,3] * lambda_Adj[7,6]) + (B_Mat[7,3] * lambda_Adj[7,7]) + (B_Mat[8,3] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,3] * grad_U[7,3]);
    rTmpVal := u_Seq[7,3] - (rMpcStepAlpha * grad_U[7,3]);
    IF rTmpVal > (u_Seq[6,3] + dU_Max[3]) THEN rTmpVal := u_Seq[6,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[6,3] - dU_Max[3]) THEN rTmpVal := u_Seq[6,3] - dU_Max[3]; END_IF;
    u_Seq[7,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[7,4] := (2.0 * R_Weight[4] * u_Seq[7,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4])) + (B_Mat[1,4] * lambda_Adj[7,1]) + (B_Mat[2,4] * lambda_Adj[7,2]) + (B_Mat[3,4] * lambda_Adj[7,3]) + (B_Mat[4,4] * lambda_Adj[7,4]) + (B_Mat[5,4] * lambda_Adj[7,5]) + (B_Mat[6,4] * lambda_Adj[7,6]) + (B_Mat[7,4] * lambda_Adj[7,7]) + (B_Mat[8,4] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,4] * grad_U[7,4]);
    rTmpVal := u_Seq[7,4] - (rMpcStepAlpha * grad_U[7,4]);
    IF rTmpVal > (u_Seq[6,4] + dU_Max[4]) THEN rTmpVal := u_Seq[6,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[6,4] - dU_Max[4]) THEN rTmpVal := u_Seq[6,4] - dU_Max[4]; END_IF;
    u_Seq[7,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[7,5] := (2.0 * R_Weight[5] * u_Seq[7,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5])) + (B_Mat[1,5] * lambda_Adj[7,1]) + (B_Mat[2,5] * lambda_Adj[7,2]) + (B_Mat[3,5] * lambda_Adj[7,3]) + (B_Mat[4,5] * lambda_Adj[7,4]) + (B_Mat[5,5] * lambda_Adj[7,5]) + (B_Mat[6,5] * lambda_Adj[7,6]) + (B_Mat[7,5] * lambda_Adj[7,7]) + (B_Mat[8,5] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,5] * grad_U[7,5]);
    rTmpVal := u_Seq[7,5] - (rMpcStepAlpha * grad_U[7,5]);
    IF rTmpVal > (u_Seq[6,5] + dU_Max[5]) THEN rTmpVal := u_Seq[6,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[6,5] - dU_Max[5]) THEN rTmpVal := u_Seq[6,5] - dU_Max[5]; END_IF;
    u_Seq[7,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[7,6] := (2.0 * R_Weight[6] * u_Seq[7,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6])) + (B_Mat[1,6] * lambda_Adj[7,1]) + (B_Mat[2,6] * lambda_Adj[7,2]) + (B_Mat[3,6] * lambda_Adj[7,3]) + (B_Mat[4,6] * lambda_Adj[7,4]) + (B_Mat[5,6] * lambda_Adj[7,5]) + (B_Mat[6,6] * lambda_Adj[7,6]) + (B_Mat[7,6] * lambda_Adj[7,7]) + (B_Mat[8,6] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,6] * grad_U[7,6]);
    rTmpVal := u_Seq[7,6] - (rMpcStepAlpha * grad_U[7,6]);
    IF rTmpVal > (u_Seq[6,6] + dU_Max[6]) THEN rTmpVal := u_Seq[6,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[6,6] - dU_Max[6]) THEN rTmpVal := u_Seq[6,6] - dU_Max[6]; END_IF;
    u_Seq[7,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[8,1] := (2.0 * R_Weight[1] * u_Seq[8,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1])) + (B_Mat[1,1] * lambda_Adj[8,1]) + (B_Mat[2,1] * lambda_Adj[8,2]) + (B_Mat[3,1] * lambda_Adj[8,3]) + (B_Mat[4,1] * lambda_Adj[8,4]) + (B_Mat[5,1] * lambda_Adj[8,5]) + (B_Mat[6,1] * lambda_Adj[8,6]) + (B_Mat[7,1] * lambda_Adj[8,7]) + (B_Mat[8,1] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,1] * grad_U[8,1]);
    rTmpVal := u_Seq[8,1] - (rMpcStepAlpha * grad_U[8,1]);
    IF rTmpVal > (u_Seq[7,1] + dU_Max[1]) THEN rTmpVal := u_Seq[7,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[7,1] - dU_Max[1]) THEN rTmpVal := u_Seq[7,1] - dU_Max[1]; END_IF;
    u_Seq[8,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[8,2] := (2.0 * R_Weight[2] * u_Seq[8,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2])) + (B_Mat[1,2] * lambda_Adj[8,1]) + (B_Mat[2,2] * lambda_Adj[8,2]) + (B_Mat[3,2] * lambda_Adj[8,3]) + (B_Mat[4,2] * lambda_Adj[8,4]) + (B_Mat[5,2] * lambda_Adj[8,5]) + (B_Mat[6,2] * lambda_Adj[8,6]) + (B_Mat[7,2] * lambda_Adj[8,7]) + (B_Mat[8,2] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,2] * grad_U[8,2]);
    rTmpVal := u_Seq[8,2] - (rMpcStepAlpha * grad_U[8,2]);
    IF rTmpVal > (u_Seq[7,2] + dU_Max[2]) THEN rTmpVal := u_Seq[7,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[7,2] - dU_Max[2]) THEN rTmpVal := u_Seq[7,2] - dU_Max[2]; END_IF;
    u_Seq[8,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[8,3] := (2.0 * R_Weight[3] * u_Seq[8,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3])) + (B_Mat[1,3] * lambda_Adj[8,1]) + (B_Mat[2,3] * lambda_Adj[8,2]) + (B_Mat[3,3] * lambda_Adj[8,3]) + (B_Mat[4,3] * lambda_Adj[8,4]) + (B_Mat[5,3] * lambda_Adj[8,5]) + (B_Mat[6,3] * lambda_Adj[8,6]) + (B_Mat[7,3] * lambda_Adj[8,7]) + (B_Mat[8,3] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,3] * grad_U[8,3]);
    rTmpVal := u_Seq[8,3] - (rMpcStepAlpha * grad_U[8,3]);
    IF rTmpVal > (u_Seq[7,3] + dU_Max[3]) THEN rTmpVal := u_Seq[7,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[7,3] - dU_Max[3]) THEN rTmpVal := u_Seq[7,3] - dU_Max[3]; END_IF;
    u_Seq[8,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[8,4] := (2.0 * R_Weight[4] * u_Seq[8,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4])) + (B_Mat[1,4] * lambda_Adj[8,1]) + (B_Mat[2,4] * lambda_Adj[8,2]) + (B_Mat[3,4] * lambda_Adj[8,3]) + (B_Mat[4,4] * lambda_Adj[8,4]) + (B_Mat[5,4] * lambda_Adj[8,5]) + (B_Mat[6,4] * lambda_Adj[8,6]) + (B_Mat[7,4] * lambda_Adj[8,7]) + (B_Mat[8,4] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,4] * grad_U[8,4]);
    rTmpVal := u_Seq[8,4] - (rMpcStepAlpha * grad_U[8,4]);
    IF rTmpVal > (u_Seq[7,4] + dU_Max[4]) THEN rTmpVal := u_Seq[7,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[7,4] - dU_Max[4]) THEN rTmpVal := u_Seq[7,4] - dU_Max[4]; END_IF;
    u_Seq[8,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[8,5] := (2.0 * R_Weight[5] * u_Seq[8,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5])) + (B_Mat[1,5] * lambda_Adj[8,1]) + (B_Mat[2,5] * lambda_Adj[8,2]) + (B_Mat[3,5] * lambda_Adj[8,3]) + (B_Mat[4,5] * lambda_Adj[8,4]) + (B_Mat[5,5] * lambda_Adj[8,5]) + (B_Mat[6,5] * lambda_Adj[8,6]) + (B_Mat[7,5] * lambda_Adj[8,7]) + (B_Mat[8,5] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,5] * grad_U[8,5]);
    rTmpVal := u_Seq[8,5] - (rMpcStepAlpha * grad_U[8,5]);
    IF rTmpVal > (u_Seq[7,5] + dU_Max[5]) THEN rTmpVal := u_Seq[7,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[7,5] - dU_Max[5]) THEN rTmpVal := u_Seq[7,5] - dU_Max[5]; END_IF;
    u_Seq[8,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[8,6] := (2.0 * R_Weight[6] * u_Seq[8,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6])) + (B_Mat[1,6] * lambda_Adj[8,1]) + (B_Mat[2,6] * lambda_Adj[8,2]) + (B_Mat[3,6] * lambda_Adj[8,3]) + (B_Mat[4,6] * lambda_Adj[8,4]) + (B_Mat[5,6] * lambda_Adj[8,5]) + (B_Mat[6,6] * lambda_Adj[8,6]) + (B_Mat[7,6] * lambda_Adj[8,7]) + (B_Mat[8,6] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,6] * grad_U[8,6]);
    rTmpVal := u_Seq[8,6] - (rMpcStepAlpha * grad_U[8,6]);
    IF rTmpVal > (u_Seq[7,6] + dU_Max[6]) THEN rTmpVal := u_Seq[7,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[7,6] - dU_Max[6]) THEN rTmpVal := u_Seq[7,6] - dU_Max[6]; END_IF;
    u_Seq[8,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);

    (* -------------------------------------------------------------------- *)
    (* MPC PROJECTED GRADIENT DESCENT ITERATION 3 OF 3 (UNROLLED N=8)     *)
    (* -------------------------------------------------------------------- *)
    rMpcCostCurr := 0.0;
    rMpcGradNorm := 0.0;

    (* Forward State Rollout Step k=1 *)
    x_Pred[1,1] := (A_Mat[1,1] * x_State[1]) + (A_Mat[1,2] * x_State[2]) + (A_Mat[1,3] * x_State[3]) + (A_Mat[1,4] * x_State[4]) + (A_Mat[1,5] * x_State[5]) + (A_Mat[1,6] * x_State[6]) + (A_Mat[1,7] * x_State[7]) + (A_Mat[1,8] * x_State[8]) + (B_Mat[1,1] * u_Seq[1,1]) + (B_Mat[1,2] * u_Seq[1,2]) + (B_Mat[1,3] * u_Seq[1,3]) + (B_Mat[1,4] * u_Seq[1,4]) + (B_Mat[1,5] * u_Seq[1,5]) + (B_Mat[1,6] * u_Seq[1,6]);
    x_Pred[1,2] := (A_Mat[2,1] * x_State[1]) + (A_Mat[2,2] * x_State[2]) + (A_Mat[2,3] * x_State[3]) + (A_Mat[2,4] * x_State[4]) + (A_Mat[2,5] * x_State[5]) + (A_Mat[2,6] * x_State[6]) + (A_Mat[2,7] * x_State[7]) + (A_Mat[2,8] * x_State[8]) + (B_Mat[2,1] * u_Seq[1,1]) + (B_Mat[2,2] * u_Seq[1,2]) + (B_Mat[2,3] * u_Seq[1,3]) + (B_Mat[2,4] * u_Seq[1,4]) + (B_Mat[2,5] * u_Seq[1,5]) + (B_Mat[2,6] * u_Seq[1,6]);
    x_Pred[1,3] := (A_Mat[3,1] * x_State[1]) + (A_Mat[3,2] * x_State[2]) + (A_Mat[3,3] * x_State[3]) + (A_Mat[3,4] * x_State[4]) + (A_Mat[3,5] * x_State[5]) + (A_Mat[3,6] * x_State[6]) + (A_Mat[3,7] * x_State[7]) + (A_Mat[3,8] * x_State[8]) + (B_Mat[3,1] * u_Seq[1,1]) + (B_Mat[3,2] * u_Seq[1,2]) + (B_Mat[3,3] * u_Seq[1,3]) + (B_Mat[3,4] * u_Seq[1,4]) + (B_Mat[3,5] * u_Seq[1,5]) + (B_Mat[3,6] * u_Seq[1,6]);
    x_Pred[1,4] := (A_Mat[4,1] * x_State[1]) + (A_Mat[4,2] * x_State[2]) + (A_Mat[4,3] * x_State[3]) + (A_Mat[4,4] * x_State[4]) + (A_Mat[4,5] * x_State[5]) + (A_Mat[4,6] * x_State[6]) + (A_Mat[4,7] * x_State[7]) + (A_Mat[4,8] * x_State[8]) + (B_Mat[4,1] * u_Seq[1,1]) + (B_Mat[4,2] * u_Seq[1,2]) + (B_Mat[4,3] * u_Seq[1,3]) + (B_Mat[4,4] * u_Seq[1,4]) + (B_Mat[4,5] * u_Seq[1,5]) + (B_Mat[4,6] * u_Seq[1,6]);
    x_Pred[1,5] := (A_Mat[5,1] * x_State[1]) + (A_Mat[5,2] * x_State[2]) + (A_Mat[5,3] * x_State[3]) + (A_Mat[5,4] * x_State[4]) + (A_Mat[5,5] * x_State[5]) + (A_Mat[5,6] * x_State[6]) + (A_Mat[5,7] * x_State[7]) + (A_Mat[5,8] * x_State[8]) + (B_Mat[5,1] * u_Seq[1,1]) + (B_Mat[5,2] * u_Seq[1,2]) + (B_Mat[5,3] * u_Seq[1,3]) + (B_Mat[5,4] * u_Seq[1,4]) + (B_Mat[5,5] * u_Seq[1,5]) + (B_Mat[5,6] * u_Seq[1,6]);
    x_Pred[1,6] := (A_Mat[6,1] * x_State[1]) + (A_Mat[6,2] * x_State[2]) + (A_Mat[6,3] * x_State[3]) + (A_Mat[6,4] * x_State[4]) + (A_Mat[6,5] * x_State[5]) + (A_Mat[6,6] * x_State[6]) + (A_Mat[6,7] * x_State[7]) + (A_Mat[6,8] * x_State[8]) + (B_Mat[6,1] * u_Seq[1,1]) + (B_Mat[6,2] * u_Seq[1,2]) + (B_Mat[6,3] * u_Seq[1,3]) + (B_Mat[6,4] * u_Seq[1,4]) + (B_Mat[6,5] * u_Seq[1,5]) + (B_Mat[6,6] * u_Seq[1,6]);
    x_Pred[1,7] := (A_Mat[7,1] * x_State[1]) + (A_Mat[7,2] * x_State[2]) + (A_Mat[7,3] * x_State[3]) + (A_Mat[7,4] * x_State[4]) + (A_Mat[7,5] * x_State[5]) + (A_Mat[7,6] * x_State[6]) + (A_Mat[7,7] * x_State[7]) + (A_Mat[7,8] * x_State[8]) + (B_Mat[7,1] * u_Seq[1,1]) + (B_Mat[7,2] * u_Seq[1,2]) + (B_Mat[7,3] * u_Seq[1,3]) + (B_Mat[7,4] * u_Seq[1,4]) + (B_Mat[7,5] * u_Seq[1,5]) + (B_Mat[7,6] * u_Seq[1,6]);
    x_Pred[1,8] := (A_Mat[8,1] * x_State[1]) + (A_Mat[8,2] * x_State[2]) + (A_Mat[8,3] * x_State[3]) + (A_Mat[8,4] * x_State[4]) + (A_Mat[8,5] * x_State[5]) + (A_Mat[8,6] * x_State[6]) + (A_Mat[8,7] * x_State[7]) + (A_Mat[8,8] * x_State[8]) + (B_Mat[8,1] * u_Seq[1,1]) + (B_Mat[8,2] * u_Seq[1,2]) + (B_Mat[8,3] * u_Seq[1,3]) + (B_Mat[8,4] * u_Seq[1,4]) + (B_Mat[8,5] * u_Seq[1,5]) + (B_Mat[8,6] * u_Seq[1,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[1,1] - x_Ref[1,1]) * (x_Pred[1,1] - x_Ref[1,1])) + (Q_Weight[2] * (x_Pred[1,2] - x_Ref[1,2]) * (x_Pred[1,2] - x_Ref[1,2])) + (Q_Weight[3] * (x_Pred[1,3] - x_Ref[1,3]) * (x_Pred[1,3] - x_Ref[1,3])) + (Q_Weight[4] * (x_Pred[1,4] - x_Ref[1,4]) * (x_Pred[1,4] - x_Ref[1,4])) + (Q_Weight[5] * (x_Pred[1,5] - x_Ref[1,5]) * (x_Pred[1,5] - x_Ref[1,5])) + (Q_Weight[6] * (x_Pred[1,6] - x_Ref[1,6]) * (x_Pred[1,6] - x_Ref[1,6])) + (Q_Weight[7] * (x_Pred[1,7] - x_Ref[1,7]) * (x_Pred[1,7] - x_Ref[1,7])) + (Q_Weight[8] * (x_Pred[1,8] - x_Ref[1,8]) * (x_Pred[1,8] - x_Ref[1,8]))
                 + (R_Weight[1] * u_Seq[1,1] * u_Seq[1,1]) + (R_Weight[2] * u_Seq[1,2] * u_Seq[1,2]) + (R_Weight[3] * u_Seq[1,3] * u_Seq[1,3]) + (R_Weight[4] * u_Seq[1,4] * u_Seq[1,4]) + (R_Weight[5] * u_Seq[1,5] * u_Seq[1,5]) + (R_Weight[6] * u_Seq[1,6] * u_Seq[1,6])
                 + (R_SlewWeight[1] * (u_Seq[1,1] - u_Prev[1]) * (u_Seq[1,1] - u_Prev[1])) + (R_SlewWeight[2] * (u_Seq[1,2] - u_Prev[2]) * (u_Seq[1,2] - u_Prev[2])) + (R_SlewWeight[3] * (u_Seq[1,3] - u_Prev[3]) * (u_Seq[1,3] - u_Prev[3])) + (R_SlewWeight[4] * (u_Seq[1,4] - u_Prev[4]) * (u_Seq[1,4] - u_Prev[4])) + (R_SlewWeight[5] * (u_Seq[1,5] - u_Prev[5]) * (u_Seq[1,5] - u_Prev[5])) + (R_SlewWeight[6] * (u_Seq[1,6] - u_Prev[6]) * (u_Seq[1,6] - u_Prev[6]));
    (* Forward State Rollout Step k=2 *)
    x_Pred[2,1] := (A_Mat[1,1] * x_Pred[1,1]) + (A_Mat[1,2] * x_Pred[1,2]) + (A_Mat[1,3] * x_Pred[1,3]) + (A_Mat[1,4] * x_Pred[1,4]) + (A_Mat[1,5] * x_Pred[1,5]) + (A_Mat[1,6] * x_Pred[1,6]) + (A_Mat[1,7] * x_Pred[1,7]) + (A_Mat[1,8] * x_Pred[1,8]) + (B_Mat[1,1] * u_Seq[2,1]) + (B_Mat[1,2] * u_Seq[2,2]) + (B_Mat[1,3] * u_Seq[2,3]) + (B_Mat[1,4] * u_Seq[2,4]) + (B_Mat[1,5] * u_Seq[2,5]) + (B_Mat[1,6] * u_Seq[2,6]);
    x_Pred[2,2] := (A_Mat[2,1] * x_Pred[1,1]) + (A_Mat[2,2] * x_Pred[1,2]) + (A_Mat[2,3] * x_Pred[1,3]) + (A_Mat[2,4] * x_Pred[1,4]) + (A_Mat[2,5] * x_Pred[1,5]) + (A_Mat[2,6] * x_Pred[1,6]) + (A_Mat[2,7] * x_Pred[1,7]) + (A_Mat[2,8] * x_Pred[1,8]) + (B_Mat[2,1] * u_Seq[2,1]) + (B_Mat[2,2] * u_Seq[2,2]) + (B_Mat[2,3] * u_Seq[2,3]) + (B_Mat[2,4] * u_Seq[2,4]) + (B_Mat[2,5] * u_Seq[2,5]) + (B_Mat[2,6] * u_Seq[2,6]);
    x_Pred[2,3] := (A_Mat[3,1] * x_Pred[1,1]) + (A_Mat[3,2] * x_Pred[1,2]) + (A_Mat[3,3] * x_Pred[1,3]) + (A_Mat[3,4] * x_Pred[1,4]) + (A_Mat[3,5] * x_Pred[1,5]) + (A_Mat[3,6] * x_Pred[1,6]) + (A_Mat[3,7] * x_Pred[1,7]) + (A_Mat[3,8] * x_Pred[1,8]) + (B_Mat[3,1] * u_Seq[2,1]) + (B_Mat[3,2] * u_Seq[2,2]) + (B_Mat[3,3] * u_Seq[2,3]) + (B_Mat[3,4] * u_Seq[2,4]) + (B_Mat[3,5] * u_Seq[2,5]) + (B_Mat[3,6] * u_Seq[2,6]);
    x_Pred[2,4] := (A_Mat[4,1] * x_Pred[1,1]) + (A_Mat[4,2] * x_Pred[1,2]) + (A_Mat[4,3] * x_Pred[1,3]) + (A_Mat[4,4] * x_Pred[1,4]) + (A_Mat[4,5] * x_Pred[1,5]) + (A_Mat[4,6] * x_Pred[1,6]) + (A_Mat[4,7] * x_Pred[1,7]) + (A_Mat[4,8] * x_Pred[1,8]) + (B_Mat[4,1] * u_Seq[2,1]) + (B_Mat[4,2] * u_Seq[2,2]) + (B_Mat[4,3] * u_Seq[2,3]) + (B_Mat[4,4] * u_Seq[2,4]) + (B_Mat[4,5] * u_Seq[2,5]) + (B_Mat[4,6] * u_Seq[2,6]);
    x_Pred[2,5] := (A_Mat[5,1] * x_Pred[1,1]) + (A_Mat[5,2] * x_Pred[1,2]) + (A_Mat[5,3] * x_Pred[1,3]) + (A_Mat[5,4] * x_Pred[1,4]) + (A_Mat[5,5] * x_Pred[1,5]) + (A_Mat[5,6] * x_Pred[1,6]) + (A_Mat[5,7] * x_Pred[1,7]) + (A_Mat[5,8] * x_Pred[1,8]) + (B_Mat[5,1] * u_Seq[2,1]) + (B_Mat[5,2] * u_Seq[2,2]) + (B_Mat[5,3] * u_Seq[2,3]) + (B_Mat[5,4] * u_Seq[2,4]) + (B_Mat[5,5] * u_Seq[2,5]) + (B_Mat[5,6] * u_Seq[2,6]);
    x_Pred[2,6] := (A_Mat[6,1] * x_Pred[1,1]) + (A_Mat[6,2] * x_Pred[1,2]) + (A_Mat[6,3] * x_Pred[1,3]) + (A_Mat[6,4] * x_Pred[1,4]) + (A_Mat[6,5] * x_Pred[1,5]) + (A_Mat[6,6] * x_Pred[1,6]) + (A_Mat[6,7] * x_Pred[1,7]) + (A_Mat[6,8] * x_Pred[1,8]) + (B_Mat[6,1] * u_Seq[2,1]) + (B_Mat[6,2] * u_Seq[2,2]) + (B_Mat[6,3] * u_Seq[2,3]) + (B_Mat[6,4] * u_Seq[2,4]) + (B_Mat[6,5] * u_Seq[2,5]) + (B_Mat[6,6] * u_Seq[2,6]);
    x_Pred[2,7] := (A_Mat[7,1] * x_Pred[1,1]) + (A_Mat[7,2] * x_Pred[1,2]) + (A_Mat[7,3] * x_Pred[1,3]) + (A_Mat[7,4] * x_Pred[1,4]) + (A_Mat[7,5] * x_Pred[1,5]) + (A_Mat[7,6] * x_Pred[1,6]) + (A_Mat[7,7] * x_Pred[1,7]) + (A_Mat[7,8] * x_Pred[1,8]) + (B_Mat[7,1] * u_Seq[2,1]) + (B_Mat[7,2] * u_Seq[2,2]) + (B_Mat[7,3] * u_Seq[2,3]) + (B_Mat[7,4] * u_Seq[2,4]) + (B_Mat[7,5] * u_Seq[2,5]) + (B_Mat[7,6] * u_Seq[2,6]);
    x_Pred[2,8] := (A_Mat[8,1] * x_Pred[1,1]) + (A_Mat[8,2] * x_Pred[1,2]) + (A_Mat[8,3] * x_Pred[1,3]) + (A_Mat[8,4] * x_Pred[1,4]) + (A_Mat[8,5] * x_Pred[1,5]) + (A_Mat[8,6] * x_Pred[1,6]) + (A_Mat[8,7] * x_Pred[1,7]) + (A_Mat[8,8] * x_Pred[1,8]) + (B_Mat[8,1] * u_Seq[2,1]) + (B_Mat[8,2] * u_Seq[2,2]) + (B_Mat[8,3] * u_Seq[2,3]) + (B_Mat[8,4] * u_Seq[2,4]) + (B_Mat[8,5] * u_Seq[2,5]) + (B_Mat[8,6] * u_Seq[2,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[2,1] - x_Ref[2,1]) * (x_Pred[2,1] - x_Ref[2,1])) + (Q_Weight[2] * (x_Pred[2,2] - x_Ref[2,2]) * (x_Pred[2,2] - x_Ref[2,2])) + (Q_Weight[3] * (x_Pred[2,3] - x_Ref[2,3]) * (x_Pred[2,3] - x_Ref[2,3])) + (Q_Weight[4] * (x_Pred[2,4] - x_Ref[2,4]) * (x_Pred[2,4] - x_Ref[2,4])) + (Q_Weight[5] * (x_Pred[2,5] - x_Ref[2,5]) * (x_Pred[2,5] - x_Ref[2,5])) + (Q_Weight[6] * (x_Pred[2,6] - x_Ref[2,6]) * (x_Pred[2,6] - x_Ref[2,6])) + (Q_Weight[7] * (x_Pred[2,7] - x_Ref[2,7]) * (x_Pred[2,7] - x_Ref[2,7])) + (Q_Weight[8] * (x_Pred[2,8] - x_Ref[2,8]) * (x_Pred[2,8] - x_Ref[2,8]))
                 + (R_Weight[1] * u_Seq[2,1] * u_Seq[2,1]) + (R_Weight[2] * u_Seq[2,2] * u_Seq[2,2]) + (R_Weight[3] * u_Seq[2,3] * u_Seq[2,3]) + (R_Weight[4] * u_Seq[2,4] * u_Seq[2,4]) + (R_Weight[5] * u_Seq[2,5] * u_Seq[2,5]) + (R_Weight[6] * u_Seq[2,6] * u_Seq[2,6])
                 + (R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1]) * (u_Seq[2,1] - u_Seq[1,1])) + (R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2]) * (u_Seq[2,2] - u_Seq[1,2])) + (R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3]) * (u_Seq[2,3] - u_Seq[1,3])) + (R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4]) * (u_Seq[2,4] - u_Seq[1,4])) + (R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5]) * (u_Seq[2,5] - u_Seq[1,5])) + (R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6]) * (u_Seq[2,6] - u_Seq[1,6]));
    (* Forward State Rollout Step k=3 *)
    x_Pred[3,1] := (A_Mat[1,1] * x_Pred[2,1]) + (A_Mat[1,2] * x_Pred[2,2]) + (A_Mat[1,3] * x_Pred[2,3]) + (A_Mat[1,4] * x_Pred[2,4]) + (A_Mat[1,5] * x_Pred[2,5]) + (A_Mat[1,6] * x_Pred[2,6]) + (A_Mat[1,7] * x_Pred[2,7]) + (A_Mat[1,8] * x_Pred[2,8]) + (B_Mat[1,1] * u_Seq[3,1]) + (B_Mat[1,2] * u_Seq[3,2]) + (B_Mat[1,3] * u_Seq[3,3]) + (B_Mat[1,4] * u_Seq[3,4]) + (B_Mat[1,5] * u_Seq[3,5]) + (B_Mat[1,6] * u_Seq[3,6]);
    x_Pred[3,2] := (A_Mat[2,1] * x_Pred[2,1]) + (A_Mat[2,2] * x_Pred[2,2]) + (A_Mat[2,3] * x_Pred[2,3]) + (A_Mat[2,4] * x_Pred[2,4]) + (A_Mat[2,5] * x_Pred[2,5]) + (A_Mat[2,6] * x_Pred[2,6]) + (A_Mat[2,7] * x_Pred[2,7]) + (A_Mat[2,8] * x_Pred[2,8]) + (B_Mat[2,1] * u_Seq[3,1]) + (B_Mat[2,2] * u_Seq[3,2]) + (B_Mat[2,3] * u_Seq[3,3]) + (B_Mat[2,4] * u_Seq[3,4]) + (B_Mat[2,5] * u_Seq[3,5]) + (B_Mat[2,6] * u_Seq[3,6]);
    x_Pred[3,3] := (A_Mat[3,1] * x_Pred[2,1]) + (A_Mat[3,2] * x_Pred[2,2]) + (A_Mat[3,3] * x_Pred[2,3]) + (A_Mat[3,4] * x_Pred[2,4]) + (A_Mat[3,5] * x_Pred[2,5]) + (A_Mat[3,6] * x_Pred[2,6]) + (A_Mat[3,7] * x_Pred[2,7]) + (A_Mat[3,8] * x_Pred[2,8]) + (B_Mat[3,1] * u_Seq[3,1]) + (B_Mat[3,2] * u_Seq[3,2]) + (B_Mat[3,3] * u_Seq[3,3]) + (B_Mat[3,4] * u_Seq[3,4]) + (B_Mat[3,5] * u_Seq[3,5]) + (B_Mat[3,6] * u_Seq[3,6]);
    x_Pred[3,4] := (A_Mat[4,1] * x_Pred[2,1]) + (A_Mat[4,2] * x_Pred[2,2]) + (A_Mat[4,3] * x_Pred[2,3]) + (A_Mat[4,4] * x_Pred[2,4]) + (A_Mat[4,5] * x_Pred[2,5]) + (A_Mat[4,6] * x_Pred[2,6]) + (A_Mat[4,7] * x_Pred[2,7]) + (A_Mat[4,8] * x_Pred[2,8]) + (B_Mat[4,1] * u_Seq[3,1]) + (B_Mat[4,2] * u_Seq[3,2]) + (B_Mat[4,3] * u_Seq[3,3]) + (B_Mat[4,4] * u_Seq[3,4]) + (B_Mat[4,5] * u_Seq[3,5]) + (B_Mat[4,6] * u_Seq[3,6]);
    x_Pred[3,5] := (A_Mat[5,1] * x_Pred[2,1]) + (A_Mat[5,2] * x_Pred[2,2]) + (A_Mat[5,3] * x_Pred[2,3]) + (A_Mat[5,4] * x_Pred[2,4]) + (A_Mat[5,5] * x_Pred[2,5]) + (A_Mat[5,6] * x_Pred[2,6]) + (A_Mat[5,7] * x_Pred[2,7]) + (A_Mat[5,8] * x_Pred[2,8]) + (B_Mat[5,1] * u_Seq[3,1]) + (B_Mat[5,2] * u_Seq[3,2]) + (B_Mat[5,3] * u_Seq[3,3]) + (B_Mat[5,4] * u_Seq[3,4]) + (B_Mat[5,5] * u_Seq[3,5]) + (B_Mat[5,6] * u_Seq[3,6]);
    x_Pred[3,6] := (A_Mat[6,1] * x_Pred[2,1]) + (A_Mat[6,2] * x_Pred[2,2]) + (A_Mat[6,3] * x_Pred[2,3]) + (A_Mat[6,4] * x_Pred[2,4]) + (A_Mat[6,5] * x_Pred[2,5]) + (A_Mat[6,6] * x_Pred[2,6]) + (A_Mat[6,7] * x_Pred[2,7]) + (A_Mat[6,8] * x_Pred[2,8]) + (B_Mat[6,1] * u_Seq[3,1]) + (B_Mat[6,2] * u_Seq[3,2]) + (B_Mat[6,3] * u_Seq[3,3]) + (B_Mat[6,4] * u_Seq[3,4]) + (B_Mat[6,5] * u_Seq[3,5]) + (B_Mat[6,6] * u_Seq[3,6]);
    x_Pred[3,7] := (A_Mat[7,1] * x_Pred[2,1]) + (A_Mat[7,2] * x_Pred[2,2]) + (A_Mat[7,3] * x_Pred[2,3]) + (A_Mat[7,4] * x_Pred[2,4]) + (A_Mat[7,5] * x_Pred[2,5]) + (A_Mat[7,6] * x_Pred[2,6]) + (A_Mat[7,7] * x_Pred[2,7]) + (A_Mat[7,8] * x_Pred[2,8]) + (B_Mat[7,1] * u_Seq[3,1]) + (B_Mat[7,2] * u_Seq[3,2]) + (B_Mat[7,3] * u_Seq[3,3]) + (B_Mat[7,4] * u_Seq[3,4]) + (B_Mat[7,5] * u_Seq[3,5]) + (B_Mat[7,6] * u_Seq[3,6]);
    x_Pred[3,8] := (A_Mat[8,1] * x_Pred[2,1]) + (A_Mat[8,2] * x_Pred[2,2]) + (A_Mat[8,3] * x_Pred[2,3]) + (A_Mat[8,4] * x_Pred[2,4]) + (A_Mat[8,5] * x_Pred[2,5]) + (A_Mat[8,6] * x_Pred[2,6]) + (A_Mat[8,7] * x_Pred[2,7]) + (A_Mat[8,8] * x_Pred[2,8]) + (B_Mat[8,1] * u_Seq[3,1]) + (B_Mat[8,2] * u_Seq[3,2]) + (B_Mat[8,3] * u_Seq[3,3]) + (B_Mat[8,4] * u_Seq[3,4]) + (B_Mat[8,5] * u_Seq[3,5]) + (B_Mat[8,6] * u_Seq[3,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[3,1] - x_Ref[3,1]) * (x_Pred[3,1] - x_Ref[3,1])) + (Q_Weight[2] * (x_Pred[3,2] - x_Ref[3,2]) * (x_Pred[3,2] - x_Ref[3,2])) + (Q_Weight[3] * (x_Pred[3,3] - x_Ref[3,3]) * (x_Pred[3,3] - x_Ref[3,3])) + (Q_Weight[4] * (x_Pred[3,4] - x_Ref[3,4]) * (x_Pred[3,4] - x_Ref[3,4])) + (Q_Weight[5] * (x_Pred[3,5] - x_Ref[3,5]) * (x_Pred[3,5] - x_Ref[3,5])) + (Q_Weight[6] * (x_Pred[3,6] - x_Ref[3,6]) * (x_Pred[3,6] - x_Ref[3,6])) + (Q_Weight[7] * (x_Pred[3,7] - x_Ref[3,7]) * (x_Pred[3,7] - x_Ref[3,7])) + (Q_Weight[8] * (x_Pred[3,8] - x_Ref[3,8]) * (x_Pred[3,8] - x_Ref[3,8]))
                 + (R_Weight[1] * u_Seq[3,1] * u_Seq[3,1]) + (R_Weight[2] * u_Seq[3,2] * u_Seq[3,2]) + (R_Weight[3] * u_Seq[3,3] * u_Seq[3,3]) + (R_Weight[4] * u_Seq[3,4] * u_Seq[3,4]) + (R_Weight[5] * u_Seq[3,5] * u_Seq[3,5]) + (R_Weight[6] * u_Seq[3,6] * u_Seq[3,6])
                 + (R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1]) * (u_Seq[3,1] - u_Seq[2,1])) + (R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2]) * (u_Seq[3,2] - u_Seq[2,2])) + (R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3]) * (u_Seq[3,3] - u_Seq[2,3])) + (R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4]) * (u_Seq[3,4] - u_Seq[2,4])) + (R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5]) * (u_Seq[3,5] - u_Seq[2,5])) + (R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6]) * (u_Seq[3,6] - u_Seq[2,6]));
    (* Forward State Rollout Step k=4 *)
    x_Pred[4,1] := (A_Mat[1,1] * x_Pred[3,1]) + (A_Mat[1,2] * x_Pred[3,2]) + (A_Mat[1,3] * x_Pred[3,3]) + (A_Mat[1,4] * x_Pred[3,4]) + (A_Mat[1,5] * x_Pred[3,5]) + (A_Mat[1,6] * x_Pred[3,6]) + (A_Mat[1,7] * x_Pred[3,7]) + (A_Mat[1,8] * x_Pred[3,8]) + (B_Mat[1,1] * u_Seq[4,1]) + (B_Mat[1,2] * u_Seq[4,2]) + (B_Mat[1,3] * u_Seq[4,3]) + (B_Mat[1,4] * u_Seq[4,4]) + (B_Mat[1,5] * u_Seq[4,5]) + (B_Mat[1,6] * u_Seq[4,6]);
    x_Pred[4,2] := (A_Mat[2,1] * x_Pred[3,1]) + (A_Mat[2,2] * x_Pred[3,2]) + (A_Mat[2,3] * x_Pred[3,3]) + (A_Mat[2,4] * x_Pred[3,4]) + (A_Mat[2,5] * x_Pred[3,5]) + (A_Mat[2,6] * x_Pred[3,6]) + (A_Mat[2,7] * x_Pred[3,7]) + (A_Mat[2,8] * x_Pred[3,8]) + (B_Mat[2,1] * u_Seq[4,1]) + (B_Mat[2,2] * u_Seq[4,2]) + (B_Mat[2,3] * u_Seq[4,3]) + (B_Mat[2,4] * u_Seq[4,4]) + (B_Mat[2,5] * u_Seq[4,5]) + (B_Mat[2,6] * u_Seq[4,6]);
    x_Pred[4,3] := (A_Mat[3,1] * x_Pred[3,1]) + (A_Mat[3,2] * x_Pred[3,2]) + (A_Mat[3,3] * x_Pred[3,3]) + (A_Mat[3,4] * x_Pred[3,4]) + (A_Mat[3,5] * x_Pred[3,5]) + (A_Mat[3,6] * x_Pred[3,6]) + (A_Mat[3,7] * x_Pred[3,7]) + (A_Mat[3,8] * x_Pred[3,8]) + (B_Mat[3,1] * u_Seq[4,1]) + (B_Mat[3,2] * u_Seq[4,2]) + (B_Mat[3,3] * u_Seq[4,3]) + (B_Mat[3,4] * u_Seq[4,4]) + (B_Mat[3,5] * u_Seq[4,5]) + (B_Mat[3,6] * u_Seq[4,6]);
    x_Pred[4,4] := (A_Mat[4,1] * x_Pred[3,1]) + (A_Mat[4,2] * x_Pred[3,2]) + (A_Mat[4,3] * x_Pred[3,3]) + (A_Mat[4,4] * x_Pred[3,4]) + (A_Mat[4,5] * x_Pred[3,5]) + (A_Mat[4,6] * x_Pred[3,6]) + (A_Mat[4,7] * x_Pred[3,7]) + (A_Mat[4,8] * x_Pred[3,8]) + (B_Mat[4,1] * u_Seq[4,1]) + (B_Mat[4,2] * u_Seq[4,2]) + (B_Mat[4,3] * u_Seq[4,3]) + (B_Mat[4,4] * u_Seq[4,4]) + (B_Mat[4,5] * u_Seq[4,5]) + (B_Mat[4,6] * u_Seq[4,6]);
    x_Pred[4,5] := (A_Mat[5,1] * x_Pred[3,1]) + (A_Mat[5,2] * x_Pred[3,2]) + (A_Mat[5,3] * x_Pred[3,3]) + (A_Mat[5,4] * x_Pred[3,4]) + (A_Mat[5,5] * x_Pred[3,5]) + (A_Mat[5,6] * x_Pred[3,6]) + (A_Mat[5,7] * x_Pred[3,7]) + (A_Mat[5,8] * x_Pred[3,8]) + (B_Mat[5,1] * u_Seq[4,1]) + (B_Mat[5,2] * u_Seq[4,2]) + (B_Mat[5,3] * u_Seq[4,3]) + (B_Mat[5,4] * u_Seq[4,4]) + (B_Mat[5,5] * u_Seq[4,5]) + (B_Mat[5,6] * u_Seq[4,6]);
    x_Pred[4,6] := (A_Mat[6,1] * x_Pred[3,1]) + (A_Mat[6,2] * x_Pred[3,2]) + (A_Mat[6,3] * x_Pred[3,3]) + (A_Mat[6,4] * x_Pred[3,4]) + (A_Mat[6,5] * x_Pred[3,5]) + (A_Mat[6,6] * x_Pred[3,6]) + (A_Mat[6,7] * x_Pred[3,7]) + (A_Mat[6,8] * x_Pred[3,8]) + (B_Mat[6,1] * u_Seq[4,1]) + (B_Mat[6,2] * u_Seq[4,2]) + (B_Mat[6,3] * u_Seq[4,3]) + (B_Mat[6,4] * u_Seq[4,4]) + (B_Mat[6,5] * u_Seq[4,5]) + (B_Mat[6,6] * u_Seq[4,6]);
    x_Pred[4,7] := (A_Mat[7,1] * x_Pred[3,1]) + (A_Mat[7,2] * x_Pred[3,2]) + (A_Mat[7,3] * x_Pred[3,3]) + (A_Mat[7,4] * x_Pred[3,4]) + (A_Mat[7,5] * x_Pred[3,5]) + (A_Mat[7,6] * x_Pred[3,6]) + (A_Mat[7,7] * x_Pred[3,7]) + (A_Mat[7,8] * x_Pred[3,8]) + (B_Mat[7,1] * u_Seq[4,1]) + (B_Mat[7,2] * u_Seq[4,2]) + (B_Mat[7,3] * u_Seq[4,3]) + (B_Mat[7,4] * u_Seq[4,4]) + (B_Mat[7,5] * u_Seq[4,5]) + (B_Mat[7,6] * u_Seq[4,6]);
    x_Pred[4,8] := (A_Mat[8,1] * x_Pred[3,1]) + (A_Mat[8,2] * x_Pred[3,2]) + (A_Mat[8,3] * x_Pred[3,3]) + (A_Mat[8,4] * x_Pred[3,4]) + (A_Mat[8,5] * x_Pred[3,5]) + (A_Mat[8,6] * x_Pred[3,6]) + (A_Mat[8,7] * x_Pred[3,7]) + (A_Mat[8,8] * x_Pred[3,8]) + (B_Mat[8,1] * u_Seq[4,1]) + (B_Mat[8,2] * u_Seq[4,2]) + (B_Mat[8,3] * u_Seq[4,3]) + (B_Mat[8,4] * u_Seq[4,4]) + (B_Mat[8,5] * u_Seq[4,5]) + (B_Mat[8,6] * u_Seq[4,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[4,1] - x_Ref[4,1]) * (x_Pred[4,1] - x_Ref[4,1])) + (Q_Weight[2] * (x_Pred[4,2] - x_Ref[4,2]) * (x_Pred[4,2] - x_Ref[4,2])) + (Q_Weight[3] * (x_Pred[4,3] - x_Ref[4,3]) * (x_Pred[4,3] - x_Ref[4,3])) + (Q_Weight[4] * (x_Pred[4,4] - x_Ref[4,4]) * (x_Pred[4,4] - x_Ref[4,4])) + (Q_Weight[5] * (x_Pred[4,5] - x_Ref[4,5]) * (x_Pred[4,5] - x_Ref[4,5])) + (Q_Weight[6] * (x_Pred[4,6] - x_Ref[4,6]) * (x_Pred[4,6] - x_Ref[4,6])) + (Q_Weight[7] * (x_Pred[4,7] - x_Ref[4,7]) * (x_Pred[4,7] - x_Ref[4,7])) + (Q_Weight[8] * (x_Pred[4,8] - x_Ref[4,8]) * (x_Pred[4,8] - x_Ref[4,8]))
                 + (R_Weight[1] * u_Seq[4,1] * u_Seq[4,1]) + (R_Weight[2] * u_Seq[4,2] * u_Seq[4,2]) + (R_Weight[3] * u_Seq[4,3] * u_Seq[4,3]) + (R_Weight[4] * u_Seq[4,4] * u_Seq[4,4]) + (R_Weight[5] * u_Seq[4,5] * u_Seq[4,5]) + (R_Weight[6] * u_Seq[4,6] * u_Seq[4,6])
                 + (R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1]) * (u_Seq[4,1] - u_Seq[3,1])) + (R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2]) * (u_Seq[4,2] - u_Seq[3,2])) + (R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3]) * (u_Seq[4,3] - u_Seq[3,3])) + (R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4]) * (u_Seq[4,4] - u_Seq[3,4])) + (R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5]) * (u_Seq[4,5] - u_Seq[3,5])) + (R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6]) * (u_Seq[4,6] - u_Seq[3,6]));
    (* Forward State Rollout Step k=5 *)
    x_Pred[5,1] := (A_Mat[1,1] * x_Pred[4,1]) + (A_Mat[1,2] * x_Pred[4,2]) + (A_Mat[1,3] * x_Pred[4,3]) + (A_Mat[1,4] * x_Pred[4,4]) + (A_Mat[1,5] * x_Pred[4,5]) + (A_Mat[1,6] * x_Pred[4,6]) + (A_Mat[1,7] * x_Pred[4,7]) + (A_Mat[1,8] * x_Pred[4,8]) + (B_Mat[1,1] * u_Seq[5,1]) + (B_Mat[1,2] * u_Seq[5,2]) + (B_Mat[1,3] * u_Seq[5,3]) + (B_Mat[1,4] * u_Seq[5,4]) + (B_Mat[1,5] * u_Seq[5,5]) + (B_Mat[1,6] * u_Seq[5,6]);
    x_Pred[5,2] := (A_Mat[2,1] * x_Pred[4,1]) + (A_Mat[2,2] * x_Pred[4,2]) + (A_Mat[2,3] * x_Pred[4,3]) + (A_Mat[2,4] * x_Pred[4,4]) + (A_Mat[2,5] * x_Pred[4,5]) + (A_Mat[2,6] * x_Pred[4,6]) + (A_Mat[2,7] * x_Pred[4,7]) + (A_Mat[2,8] * x_Pred[4,8]) + (B_Mat[2,1] * u_Seq[5,1]) + (B_Mat[2,2] * u_Seq[5,2]) + (B_Mat[2,3] * u_Seq[5,3]) + (B_Mat[2,4] * u_Seq[5,4]) + (B_Mat[2,5] * u_Seq[5,5]) + (B_Mat[2,6] * u_Seq[5,6]);
    x_Pred[5,3] := (A_Mat[3,1] * x_Pred[4,1]) + (A_Mat[3,2] * x_Pred[4,2]) + (A_Mat[3,3] * x_Pred[4,3]) + (A_Mat[3,4] * x_Pred[4,4]) + (A_Mat[3,5] * x_Pred[4,5]) + (A_Mat[3,6] * x_Pred[4,6]) + (A_Mat[3,7] * x_Pred[4,7]) + (A_Mat[3,8] * x_Pred[4,8]) + (B_Mat[3,1] * u_Seq[5,1]) + (B_Mat[3,2] * u_Seq[5,2]) + (B_Mat[3,3] * u_Seq[5,3]) + (B_Mat[3,4] * u_Seq[5,4]) + (B_Mat[3,5] * u_Seq[5,5]) + (B_Mat[3,6] * u_Seq[5,6]);
    x_Pred[5,4] := (A_Mat[4,1] * x_Pred[4,1]) + (A_Mat[4,2] * x_Pred[4,2]) + (A_Mat[4,3] * x_Pred[4,3]) + (A_Mat[4,4] * x_Pred[4,4]) + (A_Mat[4,5] * x_Pred[4,5]) + (A_Mat[4,6] * x_Pred[4,6]) + (A_Mat[4,7] * x_Pred[4,7]) + (A_Mat[4,8] * x_Pred[4,8]) + (B_Mat[4,1] * u_Seq[5,1]) + (B_Mat[4,2] * u_Seq[5,2]) + (B_Mat[4,3] * u_Seq[5,3]) + (B_Mat[4,4] * u_Seq[5,4]) + (B_Mat[4,5] * u_Seq[5,5]) + (B_Mat[4,6] * u_Seq[5,6]);
    x_Pred[5,5] := (A_Mat[5,1] * x_Pred[4,1]) + (A_Mat[5,2] * x_Pred[4,2]) + (A_Mat[5,3] * x_Pred[4,3]) + (A_Mat[5,4] * x_Pred[4,4]) + (A_Mat[5,5] * x_Pred[4,5]) + (A_Mat[5,6] * x_Pred[4,6]) + (A_Mat[5,7] * x_Pred[4,7]) + (A_Mat[5,8] * x_Pred[4,8]) + (B_Mat[5,1] * u_Seq[5,1]) + (B_Mat[5,2] * u_Seq[5,2]) + (B_Mat[5,3] * u_Seq[5,3]) + (B_Mat[5,4] * u_Seq[5,4]) + (B_Mat[5,5] * u_Seq[5,5]) + (B_Mat[5,6] * u_Seq[5,6]);
    x_Pred[5,6] := (A_Mat[6,1] * x_Pred[4,1]) + (A_Mat[6,2] * x_Pred[4,2]) + (A_Mat[6,3] * x_Pred[4,3]) + (A_Mat[6,4] * x_Pred[4,4]) + (A_Mat[6,5] * x_Pred[4,5]) + (A_Mat[6,6] * x_Pred[4,6]) + (A_Mat[6,7] * x_Pred[4,7]) + (A_Mat[6,8] * x_Pred[4,8]) + (B_Mat[6,1] * u_Seq[5,1]) + (B_Mat[6,2] * u_Seq[5,2]) + (B_Mat[6,3] * u_Seq[5,3]) + (B_Mat[6,4] * u_Seq[5,4]) + (B_Mat[6,5] * u_Seq[5,5]) + (B_Mat[6,6] * u_Seq[5,6]);
    x_Pred[5,7] := (A_Mat[7,1] * x_Pred[4,1]) + (A_Mat[7,2] * x_Pred[4,2]) + (A_Mat[7,3] * x_Pred[4,3]) + (A_Mat[7,4] * x_Pred[4,4]) + (A_Mat[7,5] * x_Pred[4,5]) + (A_Mat[7,6] * x_Pred[4,6]) + (A_Mat[7,7] * x_Pred[4,7]) + (A_Mat[7,8] * x_Pred[4,8]) + (B_Mat[7,1] * u_Seq[5,1]) + (B_Mat[7,2] * u_Seq[5,2]) + (B_Mat[7,3] * u_Seq[5,3]) + (B_Mat[7,4] * u_Seq[5,4]) + (B_Mat[7,5] * u_Seq[5,5]) + (B_Mat[7,6] * u_Seq[5,6]);
    x_Pred[5,8] := (A_Mat[8,1] * x_Pred[4,1]) + (A_Mat[8,2] * x_Pred[4,2]) + (A_Mat[8,3] * x_Pred[4,3]) + (A_Mat[8,4] * x_Pred[4,4]) + (A_Mat[8,5] * x_Pred[4,5]) + (A_Mat[8,6] * x_Pred[4,6]) + (A_Mat[8,7] * x_Pred[4,7]) + (A_Mat[8,8] * x_Pred[4,8]) + (B_Mat[8,1] * u_Seq[5,1]) + (B_Mat[8,2] * u_Seq[5,2]) + (B_Mat[8,3] * u_Seq[5,3]) + (B_Mat[8,4] * u_Seq[5,4]) + (B_Mat[8,5] * u_Seq[5,5]) + (B_Mat[8,6] * u_Seq[5,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[5,1] - x_Ref[5,1]) * (x_Pred[5,1] - x_Ref[5,1])) + (Q_Weight[2] * (x_Pred[5,2] - x_Ref[5,2]) * (x_Pred[5,2] - x_Ref[5,2])) + (Q_Weight[3] * (x_Pred[5,3] - x_Ref[5,3]) * (x_Pred[5,3] - x_Ref[5,3])) + (Q_Weight[4] * (x_Pred[5,4] - x_Ref[5,4]) * (x_Pred[5,4] - x_Ref[5,4])) + (Q_Weight[5] * (x_Pred[5,5] - x_Ref[5,5]) * (x_Pred[5,5] - x_Ref[5,5])) + (Q_Weight[6] * (x_Pred[5,6] - x_Ref[5,6]) * (x_Pred[5,6] - x_Ref[5,6])) + (Q_Weight[7] * (x_Pred[5,7] - x_Ref[5,7]) * (x_Pred[5,7] - x_Ref[5,7])) + (Q_Weight[8] * (x_Pred[5,8] - x_Ref[5,8]) * (x_Pred[5,8] - x_Ref[5,8]))
                 + (R_Weight[1] * u_Seq[5,1] * u_Seq[5,1]) + (R_Weight[2] * u_Seq[5,2] * u_Seq[5,2]) + (R_Weight[3] * u_Seq[5,3] * u_Seq[5,3]) + (R_Weight[4] * u_Seq[5,4] * u_Seq[5,4]) + (R_Weight[5] * u_Seq[5,5] * u_Seq[5,5]) + (R_Weight[6] * u_Seq[5,6] * u_Seq[5,6])
                 + (R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1]) * (u_Seq[5,1] - u_Seq[4,1])) + (R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2]) * (u_Seq[5,2] - u_Seq[4,2])) + (R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3]) * (u_Seq[5,3] - u_Seq[4,3])) + (R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4]) * (u_Seq[5,4] - u_Seq[4,4])) + (R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5]) * (u_Seq[5,5] - u_Seq[4,5])) + (R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6]) * (u_Seq[5,6] - u_Seq[4,6]));
    (* Forward State Rollout Step k=6 *)
    x_Pred[6,1] := (A_Mat[1,1] * x_Pred[5,1]) + (A_Mat[1,2] * x_Pred[5,2]) + (A_Mat[1,3] * x_Pred[5,3]) + (A_Mat[1,4] * x_Pred[5,4]) + (A_Mat[1,5] * x_Pred[5,5]) + (A_Mat[1,6] * x_Pred[5,6]) + (A_Mat[1,7] * x_Pred[5,7]) + (A_Mat[1,8] * x_Pred[5,8]) + (B_Mat[1,1] * u_Seq[6,1]) + (B_Mat[1,2] * u_Seq[6,2]) + (B_Mat[1,3] * u_Seq[6,3]) + (B_Mat[1,4] * u_Seq[6,4]) + (B_Mat[1,5] * u_Seq[6,5]) + (B_Mat[1,6] * u_Seq[6,6]);
    x_Pred[6,2] := (A_Mat[2,1] * x_Pred[5,1]) + (A_Mat[2,2] * x_Pred[5,2]) + (A_Mat[2,3] * x_Pred[5,3]) + (A_Mat[2,4] * x_Pred[5,4]) + (A_Mat[2,5] * x_Pred[5,5]) + (A_Mat[2,6] * x_Pred[5,6]) + (A_Mat[2,7] * x_Pred[5,7]) + (A_Mat[2,8] * x_Pred[5,8]) + (B_Mat[2,1] * u_Seq[6,1]) + (B_Mat[2,2] * u_Seq[6,2]) + (B_Mat[2,3] * u_Seq[6,3]) + (B_Mat[2,4] * u_Seq[6,4]) + (B_Mat[2,5] * u_Seq[6,5]) + (B_Mat[2,6] * u_Seq[6,6]);
    x_Pred[6,3] := (A_Mat[3,1] * x_Pred[5,1]) + (A_Mat[3,2] * x_Pred[5,2]) + (A_Mat[3,3] * x_Pred[5,3]) + (A_Mat[3,4] * x_Pred[5,4]) + (A_Mat[3,5] * x_Pred[5,5]) + (A_Mat[3,6] * x_Pred[5,6]) + (A_Mat[3,7] * x_Pred[5,7]) + (A_Mat[3,8] * x_Pred[5,8]) + (B_Mat[3,1] * u_Seq[6,1]) + (B_Mat[3,2] * u_Seq[6,2]) + (B_Mat[3,3] * u_Seq[6,3]) + (B_Mat[3,4] * u_Seq[6,4]) + (B_Mat[3,5] * u_Seq[6,5]) + (B_Mat[3,6] * u_Seq[6,6]);
    x_Pred[6,4] := (A_Mat[4,1] * x_Pred[5,1]) + (A_Mat[4,2] * x_Pred[5,2]) + (A_Mat[4,3] * x_Pred[5,3]) + (A_Mat[4,4] * x_Pred[5,4]) + (A_Mat[4,5] * x_Pred[5,5]) + (A_Mat[4,6] * x_Pred[5,6]) + (A_Mat[4,7] * x_Pred[5,7]) + (A_Mat[4,8] * x_Pred[5,8]) + (B_Mat[4,1] * u_Seq[6,1]) + (B_Mat[4,2] * u_Seq[6,2]) + (B_Mat[4,3] * u_Seq[6,3]) + (B_Mat[4,4] * u_Seq[6,4]) + (B_Mat[4,5] * u_Seq[6,5]) + (B_Mat[4,6] * u_Seq[6,6]);
    x_Pred[6,5] := (A_Mat[5,1] * x_Pred[5,1]) + (A_Mat[5,2] * x_Pred[5,2]) + (A_Mat[5,3] * x_Pred[5,3]) + (A_Mat[5,4] * x_Pred[5,4]) + (A_Mat[5,5] * x_Pred[5,5]) + (A_Mat[5,6] * x_Pred[5,6]) + (A_Mat[5,7] * x_Pred[5,7]) + (A_Mat[5,8] * x_Pred[5,8]) + (B_Mat[5,1] * u_Seq[6,1]) + (B_Mat[5,2] * u_Seq[6,2]) + (B_Mat[5,3] * u_Seq[6,3]) + (B_Mat[5,4] * u_Seq[6,4]) + (B_Mat[5,5] * u_Seq[6,5]) + (B_Mat[5,6] * u_Seq[6,6]);
    x_Pred[6,6] := (A_Mat[6,1] * x_Pred[5,1]) + (A_Mat[6,2] * x_Pred[5,2]) + (A_Mat[6,3] * x_Pred[5,3]) + (A_Mat[6,4] * x_Pred[5,4]) + (A_Mat[6,5] * x_Pred[5,5]) + (A_Mat[6,6] * x_Pred[5,6]) + (A_Mat[6,7] * x_Pred[5,7]) + (A_Mat[6,8] * x_Pred[5,8]) + (B_Mat[6,1] * u_Seq[6,1]) + (B_Mat[6,2] * u_Seq[6,2]) + (B_Mat[6,3] * u_Seq[6,3]) + (B_Mat[6,4] * u_Seq[6,4]) + (B_Mat[6,5] * u_Seq[6,5]) + (B_Mat[6,6] * u_Seq[6,6]);
    x_Pred[6,7] := (A_Mat[7,1] * x_Pred[5,1]) + (A_Mat[7,2] * x_Pred[5,2]) + (A_Mat[7,3] * x_Pred[5,3]) + (A_Mat[7,4] * x_Pred[5,4]) + (A_Mat[7,5] * x_Pred[5,5]) + (A_Mat[7,6] * x_Pred[5,6]) + (A_Mat[7,7] * x_Pred[5,7]) + (A_Mat[7,8] * x_Pred[5,8]) + (B_Mat[7,1] * u_Seq[6,1]) + (B_Mat[7,2] * u_Seq[6,2]) + (B_Mat[7,3] * u_Seq[6,3]) + (B_Mat[7,4] * u_Seq[6,4]) + (B_Mat[7,5] * u_Seq[6,5]) + (B_Mat[7,6] * u_Seq[6,6]);
    x_Pred[6,8] := (A_Mat[8,1] * x_Pred[5,1]) + (A_Mat[8,2] * x_Pred[5,2]) + (A_Mat[8,3] * x_Pred[5,3]) + (A_Mat[8,4] * x_Pred[5,4]) + (A_Mat[8,5] * x_Pred[5,5]) + (A_Mat[8,6] * x_Pred[5,6]) + (A_Mat[8,7] * x_Pred[5,7]) + (A_Mat[8,8] * x_Pred[5,8]) + (B_Mat[8,1] * u_Seq[6,1]) + (B_Mat[8,2] * u_Seq[6,2]) + (B_Mat[8,3] * u_Seq[6,3]) + (B_Mat[8,4] * u_Seq[6,4]) + (B_Mat[8,5] * u_Seq[6,5]) + (B_Mat[8,6] * u_Seq[6,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[6,1] - x_Ref[6,1]) * (x_Pred[6,1] - x_Ref[6,1])) + (Q_Weight[2] * (x_Pred[6,2] - x_Ref[6,2]) * (x_Pred[6,2] - x_Ref[6,2])) + (Q_Weight[3] * (x_Pred[6,3] - x_Ref[6,3]) * (x_Pred[6,3] - x_Ref[6,3])) + (Q_Weight[4] * (x_Pred[6,4] - x_Ref[6,4]) * (x_Pred[6,4] - x_Ref[6,4])) + (Q_Weight[5] * (x_Pred[6,5] - x_Ref[6,5]) * (x_Pred[6,5] - x_Ref[6,5])) + (Q_Weight[6] * (x_Pred[6,6] - x_Ref[6,6]) * (x_Pred[6,6] - x_Ref[6,6])) + (Q_Weight[7] * (x_Pred[6,7] - x_Ref[6,7]) * (x_Pred[6,7] - x_Ref[6,7])) + (Q_Weight[8] * (x_Pred[6,8] - x_Ref[6,8]) * (x_Pred[6,8] - x_Ref[6,8]))
                 + (R_Weight[1] * u_Seq[6,1] * u_Seq[6,1]) + (R_Weight[2] * u_Seq[6,2] * u_Seq[6,2]) + (R_Weight[3] * u_Seq[6,3] * u_Seq[6,3]) + (R_Weight[4] * u_Seq[6,4] * u_Seq[6,4]) + (R_Weight[5] * u_Seq[6,5] * u_Seq[6,5]) + (R_Weight[6] * u_Seq[6,6] * u_Seq[6,6])
                 + (R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1]) * (u_Seq[6,1] - u_Seq[5,1])) + (R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2]) * (u_Seq[6,2] - u_Seq[5,2])) + (R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3]) * (u_Seq[6,3] - u_Seq[5,3])) + (R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4]) * (u_Seq[6,4] - u_Seq[5,4])) + (R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5]) * (u_Seq[6,5] - u_Seq[5,5])) + (R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6]) * (u_Seq[6,6] - u_Seq[5,6]));
    (* Forward State Rollout Step k=7 *)
    x_Pred[7,1] := (A_Mat[1,1] * x_Pred[6,1]) + (A_Mat[1,2] * x_Pred[6,2]) + (A_Mat[1,3] * x_Pred[6,3]) + (A_Mat[1,4] * x_Pred[6,4]) + (A_Mat[1,5] * x_Pred[6,5]) + (A_Mat[1,6] * x_Pred[6,6]) + (A_Mat[1,7] * x_Pred[6,7]) + (A_Mat[1,8] * x_Pred[6,8]) + (B_Mat[1,1] * u_Seq[7,1]) + (B_Mat[1,2] * u_Seq[7,2]) + (B_Mat[1,3] * u_Seq[7,3]) + (B_Mat[1,4] * u_Seq[7,4]) + (B_Mat[1,5] * u_Seq[7,5]) + (B_Mat[1,6] * u_Seq[7,6]);
    x_Pred[7,2] := (A_Mat[2,1] * x_Pred[6,1]) + (A_Mat[2,2] * x_Pred[6,2]) + (A_Mat[2,3] * x_Pred[6,3]) + (A_Mat[2,4] * x_Pred[6,4]) + (A_Mat[2,5] * x_Pred[6,5]) + (A_Mat[2,6] * x_Pred[6,6]) + (A_Mat[2,7] * x_Pred[6,7]) + (A_Mat[2,8] * x_Pred[6,8]) + (B_Mat[2,1] * u_Seq[7,1]) + (B_Mat[2,2] * u_Seq[7,2]) + (B_Mat[2,3] * u_Seq[7,3]) + (B_Mat[2,4] * u_Seq[7,4]) + (B_Mat[2,5] * u_Seq[7,5]) + (B_Mat[2,6] * u_Seq[7,6]);
    x_Pred[7,3] := (A_Mat[3,1] * x_Pred[6,1]) + (A_Mat[3,2] * x_Pred[6,2]) + (A_Mat[3,3] * x_Pred[6,3]) + (A_Mat[3,4] * x_Pred[6,4]) + (A_Mat[3,5] * x_Pred[6,5]) + (A_Mat[3,6] * x_Pred[6,6]) + (A_Mat[3,7] * x_Pred[6,7]) + (A_Mat[3,8] * x_Pred[6,8]) + (B_Mat[3,1] * u_Seq[7,1]) + (B_Mat[3,2] * u_Seq[7,2]) + (B_Mat[3,3] * u_Seq[7,3]) + (B_Mat[3,4] * u_Seq[7,4]) + (B_Mat[3,5] * u_Seq[7,5]) + (B_Mat[3,6] * u_Seq[7,6]);
    x_Pred[7,4] := (A_Mat[4,1] * x_Pred[6,1]) + (A_Mat[4,2] * x_Pred[6,2]) + (A_Mat[4,3] * x_Pred[6,3]) + (A_Mat[4,4] * x_Pred[6,4]) + (A_Mat[4,5] * x_Pred[6,5]) + (A_Mat[4,6] * x_Pred[6,6]) + (A_Mat[4,7] * x_Pred[6,7]) + (A_Mat[4,8] * x_Pred[6,8]) + (B_Mat[4,1] * u_Seq[7,1]) + (B_Mat[4,2] * u_Seq[7,2]) + (B_Mat[4,3] * u_Seq[7,3]) + (B_Mat[4,4] * u_Seq[7,4]) + (B_Mat[4,5] * u_Seq[7,5]) + (B_Mat[4,6] * u_Seq[7,6]);
    x_Pred[7,5] := (A_Mat[5,1] * x_Pred[6,1]) + (A_Mat[5,2] * x_Pred[6,2]) + (A_Mat[5,3] * x_Pred[6,3]) + (A_Mat[5,4] * x_Pred[6,4]) + (A_Mat[5,5] * x_Pred[6,5]) + (A_Mat[5,6] * x_Pred[6,6]) + (A_Mat[5,7] * x_Pred[6,7]) + (A_Mat[5,8] * x_Pred[6,8]) + (B_Mat[5,1] * u_Seq[7,1]) + (B_Mat[5,2] * u_Seq[7,2]) + (B_Mat[5,3] * u_Seq[7,3]) + (B_Mat[5,4] * u_Seq[7,4]) + (B_Mat[5,5] * u_Seq[7,5]) + (B_Mat[5,6] * u_Seq[7,6]);
    x_Pred[7,6] := (A_Mat[6,1] * x_Pred[6,1]) + (A_Mat[6,2] * x_Pred[6,2]) + (A_Mat[6,3] * x_Pred[6,3]) + (A_Mat[6,4] * x_Pred[6,4]) + (A_Mat[6,5] * x_Pred[6,5]) + (A_Mat[6,6] * x_Pred[6,6]) + (A_Mat[6,7] * x_Pred[6,7]) + (A_Mat[6,8] * x_Pred[6,8]) + (B_Mat[6,1] * u_Seq[7,1]) + (B_Mat[6,2] * u_Seq[7,2]) + (B_Mat[6,3] * u_Seq[7,3]) + (B_Mat[6,4] * u_Seq[7,4]) + (B_Mat[6,5] * u_Seq[7,5]) + (B_Mat[6,6] * u_Seq[7,6]);
    x_Pred[7,7] := (A_Mat[7,1] * x_Pred[6,1]) + (A_Mat[7,2] * x_Pred[6,2]) + (A_Mat[7,3] * x_Pred[6,3]) + (A_Mat[7,4] * x_Pred[6,4]) + (A_Mat[7,5] * x_Pred[6,5]) + (A_Mat[7,6] * x_Pred[6,6]) + (A_Mat[7,7] * x_Pred[6,7]) + (A_Mat[7,8] * x_Pred[6,8]) + (B_Mat[7,1] * u_Seq[7,1]) + (B_Mat[7,2] * u_Seq[7,2]) + (B_Mat[7,3] * u_Seq[7,3]) + (B_Mat[7,4] * u_Seq[7,4]) + (B_Mat[7,5] * u_Seq[7,5]) + (B_Mat[7,6] * u_Seq[7,6]);
    x_Pred[7,8] := (A_Mat[8,1] * x_Pred[6,1]) + (A_Mat[8,2] * x_Pred[6,2]) + (A_Mat[8,3] * x_Pred[6,3]) + (A_Mat[8,4] * x_Pred[6,4]) + (A_Mat[8,5] * x_Pred[6,5]) + (A_Mat[8,6] * x_Pred[6,6]) + (A_Mat[8,7] * x_Pred[6,7]) + (A_Mat[8,8] * x_Pred[6,8]) + (B_Mat[8,1] * u_Seq[7,1]) + (B_Mat[8,2] * u_Seq[7,2]) + (B_Mat[8,3] * u_Seq[7,3]) + (B_Mat[8,4] * u_Seq[7,4]) + (B_Mat[8,5] * u_Seq[7,5]) + (B_Mat[8,6] * u_Seq[7,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[7,1] - x_Ref[7,1]) * (x_Pred[7,1] - x_Ref[7,1])) + (Q_Weight[2] * (x_Pred[7,2] - x_Ref[7,2]) * (x_Pred[7,2] - x_Ref[7,2])) + (Q_Weight[3] * (x_Pred[7,3] - x_Ref[7,3]) * (x_Pred[7,3] - x_Ref[7,3])) + (Q_Weight[4] * (x_Pred[7,4] - x_Ref[7,4]) * (x_Pred[7,4] - x_Ref[7,4])) + (Q_Weight[5] * (x_Pred[7,5] - x_Ref[7,5]) * (x_Pred[7,5] - x_Ref[7,5])) + (Q_Weight[6] * (x_Pred[7,6] - x_Ref[7,6]) * (x_Pred[7,6] - x_Ref[7,6])) + (Q_Weight[7] * (x_Pred[7,7] - x_Ref[7,7]) * (x_Pred[7,7] - x_Ref[7,7])) + (Q_Weight[8] * (x_Pred[7,8] - x_Ref[7,8]) * (x_Pred[7,8] - x_Ref[7,8]))
                 + (R_Weight[1] * u_Seq[7,1] * u_Seq[7,1]) + (R_Weight[2] * u_Seq[7,2] * u_Seq[7,2]) + (R_Weight[3] * u_Seq[7,3] * u_Seq[7,3]) + (R_Weight[4] * u_Seq[7,4] * u_Seq[7,4]) + (R_Weight[5] * u_Seq[7,5] * u_Seq[7,5]) + (R_Weight[6] * u_Seq[7,6] * u_Seq[7,6])
                 + (R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1]) * (u_Seq[7,1] - u_Seq[6,1])) + (R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2]) * (u_Seq[7,2] - u_Seq[6,2])) + (R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3]) * (u_Seq[7,3] - u_Seq[6,3])) + (R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4]) * (u_Seq[7,4] - u_Seq[6,4])) + (R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5]) * (u_Seq[7,5] - u_Seq[6,5])) + (R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6]) * (u_Seq[7,6] - u_Seq[6,6]));
    (* Forward State Rollout Step k=8 *)
    x_Pred[8,1] := (A_Mat[1,1] * x_Pred[7,1]) + (A_Mat[1,2] * x_Pred[7,2]) + (A_Mat[1,3] * x_Pred[7,3]) + (A_Mat[1,4] * x_Pred[7,4]) + (A_Mat[1,5] * x_Pred[7,5]) + (A_Mat[1,6] * x_Pred[7,6]) + (A_Mat[1,7] * x_Pred[7,7]) + (A_Mat[1,8] * x_Pred[7,8]) + (B_Mat[1,1] * u_Seq[8,1]) + (B_Mat[1,2] * u_Seq[8,2]) + (B_Mat[1,3] * u_Seq[8,3]) + (B_Mat[1,4] * u_Seq[8,4]) + (B_Mat[1,5] * u_Seq[8,5]) + (B_Mat[1,6] * u_Seq[8,6]);
    x_Pred[8,2] := (A_Mat[2,1] * x_Pred[7,1]) + (A_Mat[2,2] * x_Pred[7,2]) + (A_Mat[2,3] * x_Pred[7,3]) + (A_Mat[2,4] * x_Pred[7,4]) + (A_Mat[2,5] * x_Pred[7,5]) + (A_Mat[2,6] * x_Pred[7,6]) + (A_Mat[2,7] * x_Pred[7,7]) + (A_Mat[2,8] * x_Pred[7,8]) + (B_Mat[2,1] * u_Seq[8,1]) + (B_Mat[2,2] * u_Seq[8,2]) + (B_Mat[2,3] * u_Seq[8,3]) + (B_Mat[2,4] * u_Seq[8,4]) + (B_Mat[2,5] * u_Seq[8,5]) + (B_Mat[2,6] * u_Seq[8,6]);
    x_Pred[8,3] := (A_Mat[3,1] * x_Pred[7,1]) + (A_Mat[3,2] * x_Pred[7,2]) + (A_Mat[3,3] * x_Pred[7,3]) + (A_Mat[3,4] * x_Pred[7,4]) + (A_Mat[3,5] * x_Pred[7,5]) + (A_Mat[3,6] * x_Pred[7,6]) + (A_Mat[3,7] * x_Pred[7,7]) + (A_Mat[3,8] * x_Pred[7,8]) + (B_Mat[3,1] * u_Seq[8,1]) + (B_Mat[3,2] * u_Seq[8,2]) + (B_Mat[3,3] * u_Seq[8,3]) + (B_Mat[3,4] * u_Seq[8,4]) + (B_Mat[3,5] * u_Seq[8,5]) + (B_Mat[3,6] * u_Seq[8,6]);
    x_Pred[8,4] := (A_Mat[4,1] * x_Pred[7,1]) + (A_Mat[4,2] * x_Pred[7,2]) + (A_Mat[4,3] * x_Pred[7,3]) + (A_Mat[4,4] * x_Pred[7,4]) + (A_Mat[4,5] * x_Pred[7,5]) + (A_Mat[4,6] * x_Pred[7,6]) + (A_Mat[4,7] * x_Pred[7,7]) + (A_Mat[4,8] * x_Pred[7,8]) + (B_Mat[4,1] * u_Seq[8,1]) + (B_Mat[4,2] * u_Seq[8,2]) + (B_Mat[4,3] * u_Seq[8,3]) + (B_Mat[4,4] * u_Seq[8,4]) + (B_Mat[4,5] * u_Seq[8,5]) + (B_Mat[4,6] * u_Seq[8,6]);
    x_Pred[8,5] := (A_Mat[5,1] * x_Pred[7,1]) + (A_Mat[5,2] * x_Pred[7,2]) + (A_Mat[5,3] * x_Pred[7,3]) + (A_Mat[5,4] * x_Pred[7,4]) + (A_Mat[5,5] * x_Pred[7,5]) + (A_Mat[5,6] * x_Pred[7,6]) + (A_Mat[5,7] * x_Pred[7,7]) + (A_Mat[5,8] * x_Pred[7,8]) + (B_Mat[5,1] * u_Seq[8,1]) + (B_Mat[5,2] * u_Seq[8,2]) + (B_Mat[5,3] * u_Seq[8,3]) + (B_Mat[5,4] * u_Seq[8,4]) + (B_Mat[5,5] * u_Seq[8,5]) + (B_Mat[5,6] * u_Seq[8,6]);
    x_Pred[8,6] := (A_Mat[6,1] * x_Pred[7,1]) + (A_Mat[6,2] * x_Pred[7,2]) + (A_Mat[6,3] * x_Pred[7,3]) + (A_Mat[6,4] * x_Pred[7,4]) + (A_Mat[6,5] * x_Pred[7,5]) + (A_Mat[6,6] * x_Pred[7,6]) + (A_Mat[6,7] * x_Pred[7,7]) + (A_Mat[6,8] * x_Pred[7,8]) + (B_Mat[6,1] * u_Seq[8,1]) + (B_Mat[6,2] * u_Seq[8,2]) + (B_Mat[6,3] * u_Seq[8,3]) + (B_Mat[6,4] * u_Seq[8,4]) + (B_Mat[6,5] * u_Seq[8,5]) + (B_Mat[6,6] * u_Seq[8,6]);
    x_Pred[8,7] := (A_Mat[7,1] * x_Pred[7,1]) + (A_Mat[7,2] * x_Pred[7,2]) + (A_Mat[7,3] * x_Pred[7,3]) + (A_Mat[7,4] * x_Pred[7,4]) + (A_Mat[7,5] * x_Pred[7,5]) + (A_Mat[7,6] * x_Pred[7,6]) + (A_Mat[7,7] * x_Pred[7,7]) + (A_Mat[7,8] * x_Pred[7,8]) + (B_Mat[7,1] * u_Seq[8,1]) + (B_Mat[7,2] * u_Seq[8,2]) + (B_Mat[7,3] * u_Seq[8,3]) + (B_Mat[7,4] * u_Seq[8,4]) + (B_Mat[7,5] * u_Seq[8,5]) + (B_Mat[7,6] * u_Seq[8,6]);
    x_Pred[8,8] := (A_Mat[8,1] * x_Pred[7,1]) + (A_Mat[8,2] * x_Pred[7,2]) + (A_Mat[8,3] * x_Pred[7,3]) + (A_Mat[8,4] * x_Pred[7,4]) + (A_Mat[8,5] * x_Pred[7,5]) + (A_Mat[8,6] * x_Pred[7,6]) + (A_Mat[8,7] * x_Pred[7,7]) + (A_Mat[8,8] * x_Pred[7,8]) + (B_Mat[8,1] * u_Seq[8,1]) + (B_Mat[8,2] * u_Seq[8,2]) + (B_Mat[8,3] * u_Seq[8,3]) + (B_Mat[8,4] * u_Seq[8,4]) + (B_Mat[8,5] * u_Seq[8,5]) + (B_Mat[8,6] * u_Seq[8,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[8,1] - x_Ref[8,1]) * (x_Pred[8,1] - x_Ref[8,1])) + (Q_Weight[2] * (x_Pred[8,2] - x_Ref[8,2]) * (x_Pred[8,2] - x_Ref[8,2])) + (Q_Weight[3] * (x_Pred[8,3] - x_Ref[8,3]) * (x_Pred[8,3] - x_Ref[8,3])) + (Q_Weight[4] * (x_Pred[8,4] - x_Ref[8,4]) * (x_Pred[8,4] - x_Ref[8,4])) + (Q_Weight[5] * (x_Pred[8,5] - x_Ref[8,5]) * (x_Pred[8,5] - x_Ref[8,5])) + (Q_Weight[6] * (x_Pred[8,6] - x_Ref[8,6]) * (x_Pred[8,6] - x_Ref[8,6])) + (Q_Weight[7] * (x_Pred[8,7] - x_Ref[8,7]) * (x_Pred[8,7] - x_Ref[8,7])) + (Q_Weight[8] * (x_Pred[8,8] - x_Ref[8,8]) * (x_Pred[8,8] - x_Ref[8,8]))
                 + (R_Weight[1] * u_Seq[8,1] * u_Seq[8,1]) + (R_Weight[2] * u_Seq[8,2] * u_Seq[8,2]) + (R_Weight[3] * u_Seq[8,3] * u_Seq[8,3]) + (R_Weight[4] * u_Seq[8,4] * u_Seq[8,4]) + (R_Weight[5] * u_Seq[8,5] * u_Seq[8,5]) + (R_Weight[6] * u_Seq[8,6] * u_Seq[8,6])
                 + (R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1]) * (u_Seq[8,1] - u_Seq[7,1])) + (R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2]) * (u_Seq[8,2] - u_Seq[7,2])) + (R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3]) * (u_Seq[8,3] - u_Seq[7,3])) + (R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4]) * (u_Seq[8,4] - u_Seq[7,4])) + (R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5]) * (u_Seq[8,5] - u_Seq[7,5])) + (R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6]) * (u_Seq[8,6] - u_Seq[7,6]));

    (* Terminal Riccati Penalty P at Horizon k=8 *)
    rMpcCostCurr := rMpcCostCurr + (P_Term[1] * (x_Pred[8,1] - x_Ref[8,1]) * (x_Pred[8,1] - x_Ref[8,1])) + (P_Term[2] * (x_Pred[8,2] - x_Ref[8,2]) * (x_Pred[8,2] - x_Ref[8,2])) + (P_Term[3] * (x_Pred[8,3] - x_Ref[8,3]) * (x_Pred[8,3] - x_Ref[8,3])) + (P_Term[4] * (x_Pred[8,4] - x_Ref[8,4]) * (x_Pred[8,4] - x_Ref[8,4])) + (P_Term[5] * (x_Pred[8,5] - x_Ref[8,5]) * (x_Pred[8,5] - x_Ref[8,5])) + (P_Term[6] * (x_Pred[8,6] - x_Ref[8,6]) * (x_Pred[8,6] - x_Ref[8,6])) + (P_Term[7] * (x_Pred[8,7] - x_Ref[8,7]) * (x_Pred[8,7] - x_Ref[8,7])) + (P_Term[8] * (x_Pred[8,8] - x_Ref[8,8]) * (x_Pred[8,8] - x_Ref[8,8]));

    (* Backward Adjoint Costate Propagation lambda_Adj[8..1, 1..8] *)
    lambda_Adj[8,1] := 2.0 * (P_Term[1] + Q_Weight[1]) * (x_Pred[8,1] - x_Ref[8,1]);
    lambda_Adj[8,2] := 2.0 * (P_Term[2] + Q_Weight[2]) * (x_Pred[8,2] - x_Ref[8,2]);
    lambda_Adj[8,3] := 2.0 * (P_Term[3] + Q_Weight[3]) * (x_Pred[8,3] - x_Ref[8,3]);
    lambda_Adj[8,4] := 2.0 * (P_Term[4] + Q_Weight[4]) * (x_Pred[8,4] - x_Ref[8,4]);
    lambda_Adj[8,5] := 2.0 * (P_Term[5] + Q_Weight[5]) * (x_Pred[8,5] - x_Ref[8,5]);
    lambda_Adj[8,6] := 2.0 * (P_Term[6] + Q_Weight[6]) * (x_Pred[8,6] - x_Ref[8,6]);
    lambda_Adj[8,7] := 2.0 * (P_Term[7] + Q_Weight[7]) * (x_Pred[8,7] - x_Ref[8,7]);
    lambda_Adj[8,8] := 2.0 * (P_Term[8] + Q_Weight[8]) * (x_Pred[8,8] - x_Ref[8,8]);
    lambda_Adj[7,1] := (2.0 * Q_Weight[1] * (x_Pred[7,1] - x_Ref[7,1])) + (A_Mat[1,1] * lambda_Adj[8,1]) + (A_Mat[2,1] * lambda_Adj[8,2]) + (A_Mat[3,1] * lambda_Adj[8,3]) + (A_Mat[4,1] * lambda_Adj[8,4]) + (A_Mat[5,1] * lambda_Adj[8,5]) + (A_Mat[6,1] * lambda_Adj[8,6]) + (A_Mat[7,1] * lambda_Adj[8,7]) + (A_Mat[8,1] * lambda_Adj[8,8]);
    lambda_Adj[7,2] := (2.0 * Q_Weight[2] * (x_Pred[7,2] - x_Ref[7,2])) + (A_Mat[1,2] * lambda_Adj[8,1]) + (A_Mat[2,2] * lambda_Adj[8,2]) + (A_Mat[3,2] * lambda_Adj[8,3]) + (A_Mat[4,2] * lambda_Adj[8,4]) + (A_Mat[5,2] * lambda_Adj[8,5]) + (A_Mat[6,2] * lambda_Adj[8,6]) + (A_Mat[7,2] * lambda_Adj[8,7]) + (A_Mat[8,2] * lambda_Adj[8,8]);
    lambda_Adj[7,3] := (2.0 * Q_Weight[3] * (x_Pred[7,3] - x_Ref[7,3])) + (A_Mat[1,3] * lambda_Adj[8,1]) + (A_Mat[2,3] * lambda_Adj[8,2]) + (A_Mat[3,3] * lambda_Adj[8,3]) + (A_Mat[4,3] * lambda_Adj[8,4]) + (A_Mat[5,3] * lambda_Adj[8,5]) + (A_Mat[6,3] * lambda_Adj[8,6]) + (A_Mat[7,3] * lambda_Adj[8,7]) + (A_Mat[8,3] * lambda_Adj[8,8]);
    lambda_Adj[7,4] := (2.0 * Q_Weight[4] * (x_Pred[7,4] - x_Ref[7,4])) + (A_Mat[1,4] * lambda_Adj[8,1]) + (A_Mat[2,4] * lambda_Adj[8,2]) + (A_Mat[3,4] * lambda_Adj[8,3]) + (A_Mat[4,4] * lambda_Adj[8,4]) + (A_Mat[5,4] * lambda_Adj[8,5]) + (A_Mat[6,4] * lambda_Adj[8,6]) + (A_Mat[7,4] * lambda_Adj[8,7]) + (A_Mat[8,4] * lambda_Adj[8,8]);
    lambda_Adj[7,5] := (2.0 * Q_Weight[5] * (x_Pred[7,5] - x_Ref[7,5])) + (A_Mat[1,5] * lambda_Adj[8,1]) + (A_Mat[2,5] * lambda_Adj[8,2]) + (A_Mat[3,5] * lambda_Adj[8,3]) + (A_Mat[4,5] * lambda_Adj[8,4]) + (A_Mat[5,5] * lambda_Adj[8,5]) + (A_Mat[6,5] * lambda_Adj[8,6]) + (A_Mat[7,5] * lambda_Adj[8,7]) + (A_Mat[8,5] * lambda_Adj[8,8]);
    lambda_Adj[7,6] := (2.0 * Q_Weight[6] * (x_Pred[7,6] - x_Ref[7,6])) + (A_Mat[1,6] * lambda_Adj[8,1]) + (A_Mat[2,6] * lambda_Adj[8,2]) + (A_Mat[3,6] * lambda_Adj[8,3]) + (A_Mat[4,6] * lambda_Adj[8,4]) + (A_Mat[5,6] * lambda_Adj[8,5]) + (A_Mat[6,6] * lambda_Adj[8,6]) + (A_Mat[7,6] * lambda_Adj[8,7]) + (A_Mat[8,6] * lambda_Adj[8,8]);
    lambda_Adj[7,7] := (2.0 * Q_Weight[7] * (x_Pred[7,7] - x_Ref[7,7])) + (A_Mat[1,7] * lambda_Adj[8,1]) + (A_Mat[2,7] * lambda_Adj[8,2]) + (A_Mat[3,7] * lambda_Adj[8,3]) + (A_Mat[4,7] * lambda_Adj[8,4]) + (A_Mat[5,7] * lambda_Adj[8,5]) + (A_Mat[6,7] * lambda_Adj[8,6]) + (A_Mat[7,7] * lambda_Adj[8,7]) + (A_Mat[8,7] * lambda_Adj[8,8]);
    lambda_Adj[7,8] := (2.0 * Q_Weight[8] * (x_Pred[7,8] - x_Ref[7,8])) + (A_Mat[1,8] * lambda_Adj[8,1]) + (A_Mat[2,8] * lambda_Adj[8,2]) + (A_Mat[3,8] * lambda_Adj[8,3]) + (A_Mat[4,8] * lambda_Adj[8,4]) + (A_Mat[5,8] * lambda_Adj[8,5]) + (A_Mat[6,8] * lambda_Adj[8,6]) + (A_Mat[7,8] * lambda_Adj[8,7]) + (A_Mat[8,8] * lambda_Adj[8,8]);
    lambda_Adj[6,1] := (2.0 * Q_Weight[1] * (x_Pred[6,1] - x_Ref[6,1])) + (A_Mat[1,1] * lambda_Adj[7,1]) + (A_Mat[2,1] * lambda_Adj[7,2]) + (A_Mat[3,1] * lambda_Adj[7,3]) + (A_Mat[4,1] * lambda_Adj[7,4]) + (A_Mat[5,1] * lambda_Adj[7,5]) + (A_Mat[6,1] * lambda_Adj[7,6]) + (A_Mat[7,1] * lambda_Adj[7,7]) + (A_Mat[8,1] * lambda_Adj[7,8]);
    lambda_Adj[6,2] := (2.0 * Q_Weight[2] * (x_Pred[6,2] - x_Ref[6,2])) + (A_Mat[1,2] * lambda_Adj[7,1]) + (A_Mat[2,2] * lambda_Adj[7,2]) + (A_Mat[3,2] * lambda_Adj[7,3]) + (A_Mat[4,2] * lambda_Adj[7,4]) + (A_Mat[5,2] * lambda_Adj[7,5]) + (A_Mat[6,2] * lambda_Adj[7,6]) + (A_Mat[7,2] * lambda_Adj[7,7]) + (A_Mat[8,2] * lambda_Adj[7,8]);
    lambda_Adj[6,3] := (2.0 * Q_Weight[3] * (x_Pred[6,3] - x_Ref[6,3])) + (A_Mat[1,3] * lambda_Adj[7,1]) + (A_Mat[2,3] * lambda_Adj[7,2]) + (A_Mat[3,3] * lambda_Adj[7,3]) + (A_Mat[4,3] * lambda_Adj[7,4]) + (A_Mat[5,3] * lambda_Adj[7,5]) + (A_Mat[6,3] * lambda_Adj[7,6]) + (A_Mat[7,3] * lambda_Adj[7,7]) + (A_Mat[8,3] * lambda_Adj[7,8]);
    lambda_Adj[6,4] := (2.0 * Q_Weight[4] * (x_Pred[6,4] - x_Ref[6,4])) + (A_Mat[1,4] * lambda_Adj[7,1]) + (A_Mat[2,4] * lambda_Adj[7,2]) + (A_Mat[3,4] * lambda_Adj[7,3]) + (A_Mat[4,4] * lambda_Adj[7,4]) + (A_Mat[5,4] * lambda_Adj[7,5]) + (A_Mat[6,4] * lambda_Adj[7,6]) + (A_Mat[7,4] * lambda_Adj[7,7]) + (A_Mat[8,4] * lambda_Adj[7,8]);
    lambda_Adj[6,5] := (2.0 * Q_Weight[5] * (x_Pred[6,5] - x_Ref[6,5])) + (A_Mat[1,5] * lambda_Adj[7,1]) + (A_Mat[2,5] * lambda_Adj[7,2]) + (A_Mat[3,5] * lambda_Adj[7,3]) + (A_Mat[4,5] * lambda_Adj[7,4]) + (A_Mat[5,5] * lambda_Adj[7,5]) + (A_Mat[6,5] * lambda_Adj[7,6]) + (A_Mat[7,5] * lambda_Adj[7,7]) + (A_Mat[8,5] * lambda_Adj[7,8]);
    lambda_Adj[6,6] := (2.0 * Q_Weight[6] * (x_Pred[6,6] - x_Ref[6,6])) + (A_Mat[1,6] * lambda_Adj[7,1]) + (A_Mat[2,6] * lambda_Adj[7,2]) + (A_Mat[3,6] * lambda_Adj[7,3]) + (A_Mat[4,6] * lambda_Adj[7,4]) + (A_Mat[5,6] * lambda_Adj[7,5]) + (A_Mat[6,6] * lambda_Adj[7,6]) + (A_Mat[7,6] * lambda_Adj[7,7]) + (A_Mat[8,6] * lambda_Adj[7,8]);
    lambda_Adj[6,7] := (2.0 * Q_Weight[7] * (x_Pred[6,7] - x_Ref[6,7])) + (A_Mat[1,7] * lambda_Adj[7,1]) + (A_Mat[2,7] * lambda_Adj[7,2]) + (A_Mat[3,7] * lambda_Adj[7,3]) + (A_Mat[4,7] * lambda_Adj[7,4]) + (A_Mat[5,7] * lambda_Adj[7,5]) + (A_Mat[6,7] * lambda_Adj[7,6]) + (A_Mat[7,7] * lambda_Adj[7,7]) + (A_Mat[8,7] * lambda_Adj[7,8]);
    lambda_Adj[6,8] := (2.0 * Q_Weight[8] * (x_Pred[6,8] - x_Ref[6,8])) + (A_Mat[1,8] * lambda_Adj[7,1]) + (A_Mat[2,8] * lambda_Adj[7,2]) + (A_Mat[3,8] * lambda_Adj[7,3]) + (A_Mat[4,8] * lambda_Adj[7,4]) + (A_Mat[5,8] * lambda_Adj[7,5]) + (A_Mat[6,8] * lambda_Adj[7,6]) + (A_Mat[7,8] * lambda_Adj[7,7]) + (A_Mat[8,8] * lambda_Adj[7,8]);
    lambda_Adj[5,1] := (2.0 * Q_Weight[1] * (x_Pred[5,1] - x_Ref[5,1])) + (A_Mat[1,1] * lambda_Adj[6,1]) + (A_Mat[2,1] * lambda_Adj[6,2]) + (A_Mat[3,1] * lambda_Adj[6,3]) + (A_Mat[4,1] * lambda_Adj[6,4]) + (A_Mat[5,1] * lambda_Adj[6,5]) + (A_Mat[6,1] * lambda_Adj[6,6]) + (A_Mat[7,1] * lambda_Adj[6,7]) + (A_Mat[8,1] * lambda_Adj[6,8]);
    lambda_Adj[5,2] := (2.0 * Q_Weight[2] * (x_Pred[5,2] - x_Ref[5,2])) + (A_Mat[1,2] * lambda_Adj[6,1]) + (A_Mat[2,2] * lambda_Adj[6,2]) + (A_Mat[3,2] * lambda_Adj[6,3]) + (A_Mat[4,2] * lambda_Adj[6,4]) + (A_Mat[5,2] * lambda_Adj[6,5]) + (A_Mat[6,2] * lambda_Adj[6,6]) + (A_Mat[7,2] * lambda_Adj[6,7]) + (A_Mat[8,2] * lambda_Adj[6,8]);
    lambda_Adj[5,3] := (2.0 * Q_Weight[3] * (x_Pred[5,3] - x_Ref[5,3])) + (A_Mat[1,3] * lambda_Adj[6,1]) + (A_Mat[2,3] * lambda_Adj[6,2]) + (A_Mat[3,3] * lambda_Adj[6,3]) + (A_Mat[4,3] * lambda_Adj[6,4]) + (A_Mat[5,3] * lambda_Adj[6,5]) + (A_Mat[6,3] * lambda_Adj[6,6]) + (A_Mat[7,3] * lambda_Adj[6,7]) + (A_Mat[8,3] * lambda_Adj[6,8]);
    lambda_Adj[5,4] := (2.0 * Q_Weight[4] * (x_Pred[5,4] - x_Ref[5,4])) + (A_Mat[1,4] * lambda_Adj[6,1]) + (A_Mat[2,4] * lambda_Adj[6,2]) + (A_Mat[3,4] * lambda_Adj[6,3]) + (A_Mat[4,4] * lambda_Adj[6,4]) + (A_Mat[5,4] * lambda_Adj[6,5]) + (A_Mat[6,4] * lambda_Adj[6,6]) + (A_Mat[7,4] * lambda_Adj[6,7]) + (A_Mat[8,4] * lambda_Adj[6,8]);
    lambda_Adj[5,5] := (2.0 * Q_Weight[5] * (x_Pred[5,5] - x_Ref[5,5])) + (A_Mat[1,5] * lambda_Adj[6,1]) + (A_Mat[2,5] * lambda_Adj[6,2]) + (A_Mat[3,5] * lambda_Adj[6,3]) + (A_Mat[4,5] * lambda_Adj[6,4]) + (A_Mat[5,5] * lambda_Adj[6,5]) + (A_Mat[6,5] * lambda_Adj[6,6]) + (A_Mat[7,5] * lambda_Adj[6,7]) + (A_Mat[8,5] * lambda_Adj[6,8]);
    lambda_Adj[5,6] := (2.0 * Q_Weight[6] * (x_Pred[5,6] - x_Ref[5,6])) + (A_Mat[1,6] * lambda_Adj[6,1]) + (A_Mat[2,6] * lambda_Adj[6,2]) + (A_Mat[3,6] * lambda_Adj[6,3]) + (A_Mat[4,6] * lambda_Adj[6,4]) + (A_Mat[5,6] * lambda_Adj[6,5]) + (A_Mat[6,6] * lambda_Adj[6,6]) + (A_Mat[7,6] * lambda_Adj[6,7]) + (A_Mat[8,6] * lambda_Adj[6,8]);
    lambda_Adj[5,7] := (2.0 * Q_Weight[7] * (x_Pred[5,7] - x_Ref[5,7])) + (A_Mat[1,7] * lambda_Adj[6,1]) + (A_Mat[2,7] * lambda_Adj[6,2]) + (A_Mat[3,7] * lambda_Adj[6,3]) + (A_Mat[4,7] * lambda_Adj[6,4]) + (A_Mat[5,7] * lambda_Adj[6,5]) + (A_Mat[6,7] * lambda_Adj[6,6]) + (A_Mat[7,7] * lambda_Adj[6,7]) + (A_Mat[8,7] * lambda_Adj[6,8]);
    lambda_Adj[5,8] := (2.0 * Q_Weight[8] * (x_Pred[5,8] - x_Ref[5,8])) + (A_Mat[1,8] * lambda_Adj[6,1]) + (A_Mat[2,8] * lambda_Adj[6,2]) + (A_Mat[3,8] * lambda_Adj[6,3]) + (A_Mat[4,8] * lambda_Adj[6,4]) + (A_Mat[5,8] * lambda_Adj[6,5]) + (A_Mat[6,8] * lambda_Adj[6,6]) + (A_Mat[7,8] * lambda_Adj[6,7]) + (A_Mat[8,8] * lambda_Adj[6,8]);
    lambda_Adj[4,1] := (2.0 * Q_Weight[1] * (x_Pred[4,1] - x_Ref[4,1])) + (A_Mat[1,1] * lambda_Adj[5,1]) + (A_Mat[2,1] * lambda_Adj[5,2]) + (A_Mat[3,1] * lambda_Adj[5,3]) + (A_Mat[4,1] * lambda_Adj[5,4]) + (A_Mat[5,1] * lambda_Adj[5,5]) + (A_Mat[6,1] * lambda_Adj[5,6]) + (A_Mat[7,1] * lambda_Adj[5,7]) + (A_Mat[8,1] * lambda_Adj[5,8]);
    lambda_Adj[4,2] := (2.0 * Q_Weight[2] * (x_Pred[4,2] - x_Ref[4,2])) + (A_Mat[1,2] * lambda_Adj[5,1]) + (A_Mat[2,2] * lambda_Adj[5,2]) + (A_Mat[3,2] * lambda_Adj[5,3]) + (A_Mat[4,2] * lambda_Adj[5,4]) + (A_Mat[5,2] * lambda_Adj[5,5]) + (A_Mat[6,2] * lambda_Adj[5,6]) + (A_Mat[7,2] * lambda_Adj[5,7]) + (A_Mat[8,2] * lambda_Adj[5,8]);
    lambda_Adj[4,3] := (2.0 * Q_Weight[3] * (x_Pred[4,3] - x_Ref[4,3])) + (A_Mat[1,3] * lambda_Adj[5,1]) + (A_Mat[2,3] * lambda_Adj[5,2]) + (A_Mat[3,3] * lambda_Adj[5,3]) + (A_Mat[4,3] * lambda_Adj[5,4]) + (A_Mat[5,3] * lambda_Adj[5,5]) + (A_Mat[6,3] * lambda_Adj[5,6]) + (A_Mat[7,3] * lambda_Adj[5,7]) + (A_Mat[8,3] * lambda_Adj[5,8]);
    lambda_Adj[4,4] := (2.0 * Q_Weight[4] * (x_Pred[4,4] - x_Ref[4,4])) + (A_Mat[1,4] * lambda_Adj[5,1]) + (A_Mat[2,4] * lambda_Adj[5,2]) + (A_Mat[3,4] * lambda_Adj[5,3]) + (A_Mat[4,4] * lambda_Adj[5,4]) + (A_Mat[5,4] * lambda_Adj[5,5]) + (A_Mat[6,4] * lambda_Adj[5,6]) + (A_Mat[7,4] * lambda_Adj[5,7]) + (A_Mat[8,4] * lambda_Adj[5,8]);
    lambda_Adj[4,5] := (2.0 * Q_Weight[5] * (x_Pred[4,5] - x_Ref[4,5])) + (A_Mat[1,5] * lambda_Adj[5,1]) + (A_Mat[2,5] * lambda_Adj[5,2]) + (A_Mat[3,5] * lambda_Adj[5,3]) + (A_Mat[4,5] * lambda_Adj[5,4]) + (A_Mat[5,5] * lambda_Adj[5,5]) + (A_Mat[6,5] * lambda_Adj[5,6]) + (A_Mat[7,5] * lambda_Adj[5,7]) + (A_Mat[8,5] * lambda_Adj[5,8]);
    lambda_Adj[4,6] := (2.0 * Q_Weight[6] * (x_Pred[4,6] - x_Ref[4,6])) + (A_Mat[1,6] * lambda_Adj[5,1]) + (A_Mat[2,6] * lambda_Adj[5,2]) + (A_Mat[3,6] * lambda_Adj[5,3]) + (A_Mat[4,6] * lambda_Adj[5,4]) + (A_Mat[5,6] * lambda_Adj[5,5]) + (A_Mat[6,6] * lambda_Adj[5,6]) + (A_Mat[7,6] * lambda_Adj[5,7]) + (A_Mat[8,6] * lambda_Adj[5,8]);
    lambda_Adj[4,7] := (2.0 * Q_Weight[7] * (x_Pred[4,7] - x_Ref[4,7])) + (A_Mat[1,7] * lambda_Adj[5,1]) + (A_Mat[2,7] * lambda_Adj[5,2]) + (A_Mat[3,7] * lambda_Adj[5,3]) + (A_Mat[4,7] * lambda_Adj[5,4]) + (A_Mat[5,7] * lambda_Adj[5,5]) + (A_Mat[6,7] * lambda_Adj[5,6]) + (A_Mat[7,7] * lambda_Adj[5,7]) + (A_Mat[8,7] * lambda_Adj[5,8]);
    lambda_Adj[4,8] := (2.0 * Q_Weight[8] * (x_Pred[4,8] - x_Ref[4,8])) + (A_Mat[1,8] * lambda_Adj[5,1]) + (A_Mat[2,8] * lambda_Adj[5,2]) + (A_Mat[3,8] * lambda_Adj[5,3]) + (A_Mat[4,8] * lambda_Adj[5,4]) + (A_Mat[5,8] * lambda_Adj[5,5]) + (A_Mat[6,8] * lambda_Adj[5,6]) + (A_Mat[7,8] * lambda_Adj[5,7]) + (A_Mat[8,8] * lambda_Adj[5,8]);
    lambda_Adj[3,1] := (2.0 * Q_Weight[1] * (x_Pred[3,1] - x_Ref[3,1])) + (A_Mat[1,1] * lambda_Adj[4,1]) + (A_Mat[2,1] * lambda_Adj[4,2]) + (A_Mat[3,1] * lambda_Adj[4,3]) + (A_Mat[4,1] * lambda_Adj[4,4]) + (A_Mat[5,1] * lambda_Adj[4,5]) + (A_Mat[6,1] * lambda_Adj[4,6]) + (A_Mat[7,1] * lambda_Adj[4,7]) + (A_Mat[8,1] * lambda_Adj[4,8]);
    lambda_Adj[3,2] := (2.0 * Q_Weight[2] * (x_Pred[3,2] - x_Ref[3,2])) + (A_Mat[1,2] * lambda_Adj[4,1]) + (A_Mat[2,2] * lambda_Adj[4,2]) + (A_Mat[3,2] * lambda_Adj[4,3]) + (A_Mat[4,2] * lambda_Adj[4,4]) + (A_Mat[5,2] * lambda_Adj[4,5]) + (A_Mat[6,2] * lambda_Adj[4,6]) + (A_Mat[7,2] * lambda_Adj[4,7]) + (A_Mat[8,2] * lambda_Adj[4,8]);
    lambda_Adj[3,3] := (2.0 * Q_Weight[3] * (x_Pred[3,3] - x_Ref[3,3])) + (A_Mat[1,3] * lambda_Adj[4,1]) + (A_Mat[2,3] * lambda_Adj[4,2]) + (A_Mat[3,3] * lambda_Adj[4,3]) + (A_Mat[4,3] * lambda_Adj[4,4]) + (A_Mat[5,3] * lambda_Adj[4,5]) + (A_Mat[6,3] * lambda_Adj[4,6]) + (A_Mat[7,3] * lambda_Adj[4,7]) + (A_Mat[8,3] * lambda_Adj[4,8]);
    lambda_Adj[3,4] := (2.0 * Q_Weight[4] * (x_Pred[3,4] - x_Ref[3,4])) + (A_Mat[1,4] * lambda_Adj[4,1]) + (A_Mat[2,4] * lambda_Adj[4,2]) + (A_Mat[3,4] * lambda_Adj[4,3]) + (A_Mat[4,4] * lambda_Adj[4,4]) + (A_Mat[5,4] * lambda_Adj[4,5]) + (A_Mat[6,4] * lambda_Adj[4,6]) + (A_Mat[7,4] * lambda_Adj[4,7]) + (A_Mat[8,4] * lambda_Adj[4,8]);
    lambda_Adj[3,5] := (2.0 * Q_Weight[5] * (x_Pred[3,5] - x_Ref[3,5])) + (A_Mat[1,5] * lambda_Adj[4,1]) + (A_Mat[2,5] * lambda_Adj[4,2]) + (A_Mat[3,5] * lambda_Adj[4,3]) + (A_Mat[4,5] * lambda_Adj[4,4]) + (A_Mat[5,5] * lambda_Adj[4,5]) + (A_Mat[6,5] * lambda_Adj[4,6]) + (A_Mat[7,5] * lambda_Adj[4,7]) + (A_Mat[8,5] * lambda_Adj[4,8]);
    lambda_Adj[3,6] := (2.0 * Q_Weight[6] * (x_Pred[3,6] - x_Ref[3,6])) + (A_Mat[1,6] * lambda_Adj[4,1]) + (A_Mat[2,6] * lambda_Adj[4,2]) + (A_Mat[3,6] * lambda_Adj[4,3]) + (A_Mat[4,6] * lambda_Adj[4,4]) + (A_Mat[5,6] * lambda_Adj[4,5]) + (A_Mat[6,6] * lambda_Adj[4,6]) + (A_Mat[7,6] * lambda_Adj[4,7]) + (A_Mat[8,6] * lambda_Adj[4,8]);
    lambda_Adj[3,7] := (2.0 * Q_Weight[7] * (x_Pred[3,7] - x_Ref[3,7])) + (A_Mat[1,7] * lambda_Adj[4,1]) + (A_Mat[2,7] * lambda_Adj[4,2]) + (A_Mat[3,7] * lambda_Adj[4,3]) + (A_Mat[4,7] * lambda_Adj[4,4]) + (A_Mat[5,7] * lambda_Adj[4,5]) + (A_Mat[6,7] * lambda_Adj[4,6]) + (A_Mat[7,7] * lambda_Adj[4,7]) + (A_Mat[8,7] * lambda_Adj[4,8]);
    lambda_Adj[3,8] := (2.0 * Q_Weight[8] * (x_Pred[3,8] - x_Ref[3,8])) + (A_Mat[1,8] * lambda_Adj[4,1]) + (A_Mat[2,8] * lambda_Adj[4,2]) + (A_Mat[3,8] * lambda_Adj[4,3]) + (A_Mat[4,8] * lambda_Adj[4,4]) + (A_Mat[5,8] * lambda_Adj[4,5]) + (A_Mat[6,8] * lambda_Adj[4,6]) + (A_Mat[7,8] * lambda_Adj[4,7]) + (A_Mat[8,8] * lambda_Adj[4,8]);
    lambda_Adj[2,1] := (2.0 * Q_Weight[1] * (x_Pred[2,1] - x_Ref[2,1])) + (A_Mat[1,1] * lambda_Adj[3,1]) + (A_Mat[2,1] * lambda_Adj[3,2]) + (A_Mat[3,1] * lambda_Adj[3,3]) + (A_Mat[4,1] * lambda_Adj[3,4]) + (A_Mat[5,1] * lambda_Adj[3,5]) + (A_Mat[6,1] * lambda_Adj[3,6]) + (A_Mat[7,1] * lambda_Adj[3,7]) + (A_Mat[8,1] * lambda_Adj[3,8]);
    lambda_Adj[2,2] := (2.0 * Q_Weight[2] * (x_Pred[2,2] - x_Ref[2,2])) + (A_Mat[1,2] * lambda_Adj[3,1]) + (A_Mat[2,2] * lambda_Adj[3,2]) + (A_Mat[3,2] * lambda_Adj[3,3]) + (A_Mat[4,2] * lambda_Adj[3,4]) + (A_Mat[5,2] * lambda_Adj[3,5]) + (A_Mat[6,2] * lambda_Adj[3,6]) + (A_Mat[7,2] * lambda_Adj[3,7]) + (A_Mat[8,2] * lambda_Adj[3,8]);
    lambda_Adj[2,3] := (2.0 * Q_Weight[3] * (x_Pred[2,3] - x_Ref[2,3])) + (A_Mat[1,3] * lambda_Adj[3,1]) + (A_Mat[2,3] * lambda_Adj[3,2]) + (A_Mat[3,3] * lambda_Adj[3,3]) + (A_Mat[4,3] * lambda_Adj[3,4]) + (A_Mat[5,3] * lambda_Adj[3,5]) + (A_Mat[6,3] * lambda_Adj[3,6]) + (A_Mat[7,3] * lambda_Adj[3,7]) + (A_Mat[8,3] * lambda_Adj[3,8]);
    lambda_Adj[2,4] := (2.0 * Q_Weight[4] * (x_Pred[2,4] - x_Ref[2,4])) + (A_Mat[1,4] * lambda_Adj[3,1]) + (A_Mat[2,4] * lambda_Adj[3,2]) + (A_Mat[3,4] * lambda_Adj[3,3]) + (A_Mat[4,4] * lambda_Adj[3,4]) + (A_Mat[5,4] * lambda_Adj[3,5]) + (A_Mat[6,4] * lambda_Adj[3,6]) + (A_Mat[7,4] * lambda_Adj[3,7]) + (A_Mat[8,4] * lambda_Adj[3,8]);
    lambda_Adj[2,5] := (2.0 * Q_Weight[5] * (x_Pred[2,5] - x_Ref[2,5])) + (A_Mat[1,5] * lambda_Adj[3,1]) + (A_Mat[2,5] * lambda_Adj[3,2]) + (A_Mat[3,5] * lambda_Adj[3,3]) + (A_Mat[4,5] * lambda_Adj[3,4]) + (A_Mat[5,5] * lambda_Adj[3,5]) + (A_Mat[6,5] * lambda_Adj[3,6]) + (A_Mat[7,5] * lambda_Adj[3,7]) + (A_Mat[8,5] * lambda_Adj[3,8]);
    lambda_Adj[2,6] := (2.0 * Q_Weight[6] * (x_Pred[2,6] - x_Ref[2,6])) + (A_Mat[1,6] * lambda_Adj[3,1]) + (A_Mat[2,6] * lambda_Adj[3,2]) + (A_Mat[3,6] * lambda_Adj[3,3]) + (A_Mat[4,6] * lambda_Adj[3,4]) + (A_Mat[5,6] * lambda_Adj[3,5]) + (A_Mat[6,6] * lambda_Adj[3,6]) + (A_Mat[7,6] * lambda_Adj[3,7]) + (A_Mat[8,6] * lambda_Adj[3,8]);
    lambda_Adj[2,7] := (2.0 * Q_Weight[7] * (x_Pred[2,7] - x_Ref[2,7])) + (A_Mat[1,7] * lambda_Adj[3,1]) + (A_Mat[2,7] * lambda_Adj[3,2]) + (A_Mat[3,7] * lambda_Adj[3,3]) + (A_Mat[4,7] * lambda_Adj[3,4]) + (A_Mat[5,7] * lambda_Adj[3,5]) + (A_Mat[6,7] * lambda_Adj[3,6]) + (A_Mat[7,7] * lambda_Adj[3,7]) + (A_Mat[8,7] * lambda_Adj[3,8]);
    lambda_Adj[2,8] := (2.0 * Q_Weight[8] * (x_Pred[2,8] - x_Ref[2,8])) + (A_Mat[1,8] * lambda_Adj[3,1]) + (A_Mat[2,8] * lambda_Adj[3,2]) + (A_Mat[3,8] * lambda_Adj[3,3]) + (A_Mat[4,8] * lambda_Adj[3,4]) + (A_Mat[5,8] * lambda_Adj[3,5]) + (A_Mat[6,8] * lambda_Adj[3,6]) + (A_Mat[7,8] * lambda_Adj[3,7]) + (A_Mat[8,8] * lambda_Adj[3,8]);
    lambda_Adj[1,1] := (2.0 * Q_Weight[1] * (x_Pred[1,1] - x_Ref[1,1])) + (A_Mat[1,1] * lambda_Adj[2,1]) + (A_Mat[2,1] * lambda_Adj[2,2]) + (A_Mat[3,1] * lambda_Adj[2,3]) + (A_Mat[4,1] * lambda_Adj[2,4]) + (A_Mat[5,1] * lambda_Adj[2,5]) + (A_Mat[6,1] * lambda_Adj[2,6]) + (A_Mat[7,1] * lambda_Adj[2,7]) + (A_Mat[8,1] * lambda_Adj[2,8]);
    lambda_Adj[1,2] := (2.0 * Q_Weight[2] * (x_Pred[1,2] - x_Ref[1,2])) + (A_Mat[1,2] * lambda_Adj[2,1]) + (A_Mat[2,2] * lambda_Adj[2,2]) + (A_Mat[3,2] * lambda_Adj[2,3]) + (A_Mat[4,2] * lambda_Adj[2,4]) + (A_Mat[5,2] * lambda_Adj[2,5]) + (A_Mat[6,2] * lambda_Adj[2,6]) + (A_Mat[7,2] * lambda_Adj[2,7]) + (A_Mat[8,2] * lambda_Adj[2,8]);
    lambda_Adj[1,3] := (2.0 * Q_Weight[3] * (x_Pred[1,3] - x_Ref[1,3])) + (A_Mat[1,3] * lambda_Adj[2,1]) + (A_Mat[2,3] * lambda_Adj[2,2]) + (A_Mat[3,3] * lambda_Adj[2,3]) + (A_Mat[4,3] * lambda_Adj[2,4]) + (A_Mat[5,3] * lambda_Adj[2,5]) + (A_Mat[6,3] * lambda_Adj[2,6]) + (A_Mat[7,3] * lambda_Adj[2,7]) + (A_Mat[8,3] * lambda_Adj[2,8]);
    lambda_Adj[1,4] := (2.0 * Q_Weight[4] * (x_Pred[1,4] - x_Ref[1,4])) + (A_Mat[1,4] * lambda_Adj[2,1]) + (A_Mat[2,4] * lambda_Adj[2,2]) + (A_Mat[3,4] * lambda_Adj[2,3]) + (A_Mat[4,4] * lambda_Adj[2,4]) + (A_Mat[5,4] * lambda_Adj[2,5]) + (A_Mat[6,4] * lambda_Adj[2,6]) + (A_Mat[7,4] * lambda_Adj[2,7]) + (A_Mat[8,4] * lambda_Adj[2,8]);
    lambda_Adj[1,5] := (2.0 * Q_Weight[5] * (x_Pred[1,5] - x_Ref[1,5])) + (A_Mat[1,5] * lambda_Adj[2,1]) + (A_Mat[2,5] * lambda_Adj[2,2]) + (A_Mat[3,5] * lambda_Adj[2,3]) + (A_Mat[4,5] * lambda_Adj[2,4]) + (A_Mat[5,5] * lambda_Adj[2,5]) + (A_Mat[6,5] * lambda_Adj[2,6]) + (A_Mat[7,5] * lambda_Adj[2,7]) + (A_Mat[8,5] * lambda_Adj[2,8]);
    lambda_Adj[1,6] := (2.0 * Q_Weight[6] * (x_Pred[1,6] - x_Ref[1,6])) + (A_Mat[1,6] * lambda_Adj[2,1]) + (A_Mat[2,6] * lambda_Adj[2,2]) + (A_Mat[3,6] * lambda_Adj[2,3]) + (A_Mat[4,6] * lambda_Adj[2,4]) + (A_Mat[5,6] * lambda_Adj[2,5]) + (A_Mat[6,6] * lambda_Adj[2,6]) + (A_Mat[7,6] * lambda_Adj[2,7]) + (A_Mat[8,6] * lambda_Adj[2,8]);
    lambda_Adj[1,7] := (2.0 * Q_Weight[7] * (x_Pred[1,7] - x_Ref[1,7])) + (A_Mat[1,7] * lambda_Adj[2,1]) + (A_Mat[2,7] * lambda_Adj[2,2]) + (A_Mat[3,7] * lambda_Adj[2,3]) + (A_Mat[4,7] * lambda_Adj[2,4]) + (A_Mat[5,7] * lambda_Adj[2,5]) + (A_Mat[6,7] * lambda_Adj[2,6]) + (A_Mat[7,7] * lambda_Adj[2,7]) + (A_Mat[8,7] * lambda_Adj[2,8]);
    lambda_Adj[1,8] := (2.0 * Q_Weight[8] * (x_Pred[1,8] - x_Ref[1,8])) + (A_Mat[1,8] * lambda_Adj[2,1]) + (A_Mat[2,8] * lambda_Adj[2,2]) + (A_Mat[3,8] * lambda_Adj[2,3]) + (A_Mat[4,8] * lambda_Adj[2,4]) + (A_Mat[5,8] * lambda_Adj[2,5]) + (A_Mat[6,8] * lambda_Adj[2,6]) + (A_Mat[7,8] * lambda_Adj[2,7]) + (A_Mat[8,8] * lambda_Adj[2,8]);

    (* Analytical Input Gradient, Projected Step & Slew Clamping *)
    grad_U[1,1] := (2.0 * R_Weight[1] * u_Seq[1,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[1,1] - u_Prev[1])) - (2.0 * R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1])) + (B_Mat[1,1] * lambda_Adj[1,1]) + (B_Mat[2,1] * lambda_Adj[1,2]) + (B_Mat[3,1] * lambda_Adj[1,3]) + (B_Mat[4,1] * lambda_Adj[1,4]) + (B_Mat[5,1] * lambda_Adj[1,5]) + (B_Mat[6,1] * lambda_Adj[1,6]) + (B_Mat[7,1] * lambda_Adj[1,7]) + (B_Mat[8,1] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,1] * grad_U[1,1]);
    rTmpVal := u_Seq[1,1] - (rMpcStepAlpha * grad_U[1,1]);
    IF rTmpVal > (u_Prev[1] + dU_Max[1]) THEN rTmpVal := u_Prev[1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Prev[1] - dU_Max[1]) THEN rTmpVal := u_Prev[1] - dU_Max[1]; END_IF;
    u_Seq[1,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[1,2] := (2.0 * R_Weight[2] * u_Seq[1,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[1,2] - u_Prev[2])) - (2.0 * R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2])) + (B_Mat[1,2] * lambda_Adj[1,1]) + (B_Mat[2,2] * lambda_Adj[1,2]) + (B_Mat[3,2] * lambda_Adj[1,3]) + (B_Mat[4,2] * lambda_Adj[1,4]) + (B_Mat[5,2] * lambda_Adj[1,5]) + (B_Mat[6,2] * lambda_Adj[1,6]) + (B_Mat[7,2] * lambda_Adj[1,7]) + (B_Mat[8,2] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,2] * grad_U[1,2]);
    rTmpVal := u_Seq[1,2] - (rMpcStepAlpha * grad_U[1,2]);
    IF rTmpVal > (u_Prev[2] + dU_Max[2]) THEN rTmpVal := u_Prev[2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Prev[2] - dU_Max[2]) THEN rTmpVal := u_Prev[2] - dU_Max[2]; END_IF;
    u_Seq[1,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[1,3] := (2.0 * R_Weight[3] * u_Seq[1,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[1,3] - u_Prev[3])) - (2.0 * R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3])) + (B_Mat[1,3] * lambda_Adj[1,1]) + (B_Mat[2,3] * lambda_Adj[1,2]) + (B_Mat[3,3] * lambda_Adj[1,3]) + (B_Mat[4,3] * lambda_Adj[1,4]) + (B_Mat[5,3] * lambda_Adj[1,5]) + (B_Mat[6,3] * lambda_Adj[1,6]) + (B_Mat[7,3] * lambda_Adj[1,7]) + (B_Mat[8,3] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,3] * grad_U[1,3]);
    rTmpVal := u_Seq[1,3] - (rMpcStepAlpha * grad_U[1,3]);
    IF rTmpVal > (u_Prev[3] + dU_Max[3]) THEN rTmpVal := u_Prev[3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Prev[3] - dU_Max[3]) THEN rTmpVal := u_Prev[3] - dU_Max[3]; END_IF;
    u_Seq[1,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[1,4] := (2.0 * R_Weight[4] * u_Seq[1,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[1,4] - u_Prev[4])) - (2.0 * R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4])) + (B_Mat[1,4] * lambda_Adj[1,1]) + (B_Mat[2,4] * lambda_Adj[1,2]) + (B_Mat[3,4] * lambda_Adj[1,3]) + (B_Mat[4,4] * lambda_Adj[1,4]) + (B_Mat[5,4] * lambda_Adj[1,5]) + (B_Mat[6,4] * lambda_Adj[1,6]) + (B_Mat[7,4] * lambda_Adj[1,7]) + (B_Mat[8,4] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,4] * grad_U[1,4]);
    rTmpVal := u_Seq[1,4] - (rMpcStepAlpha * grad_U[1,4]);
    IF rTmpVal > (u_Prev[4] + dU_Max[4]) THEN rTmpVal := u_Prev[4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Prev[4] - dU_Max[4]) THEN rTmpVal := u_Prev[4] - dU_Max[4]; END_IF;
    u_Seq[1,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[1,5] := (2.0 * R_Weight[5] * u_Seq[1,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[1,5] - u_Prev[5])) - (2.0 * R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5])) + (B_Mat[1,5] * lambda_Adj[1,1]) + (B_Mat[2,5] * lambda_Adj[1,2]) + (B_Mat[3,5] * lambda_Adj[1,3]) + (B_Mat[4,5] * lambda_Adj[1,4]) + (B_Mat[5,5] * lambda_Adj[1,5]) + (B_Mat[6,5] * lambda_Adj[1,6]) + (B_Mat[7,5] * lambda_Adj[1,7]) + (B_Mat[8,5] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,5] * grad_U[1,5]);
    rTmpVal := u_Seq[1,5] - (rMpcStepAlpha * grad_U[1,5]);
    IF rTmpVal > (u_Prev[5] + dU_Max[5]) THEN rTmpVal := u_Prev[5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Prev[5] - dU_Max[5]) THEN rTmpVal := u_Prev[5] - dU_Max[5]; END_IF;
    u_Seq[1,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[1,6] := (2.0 * R_Weight[6] * u_Seq[1,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[1,6] - u_Prev[6])) - (2.0 * R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6])) + (B_Mat[1,6] * lambda_Adj[1,1]) + (B_Mat[2,6] * lambda_Adj[1,2]) + (B_Mat[3,6] * lambda_Adj[1,3]) + (B_Mat[4,6] * lambda_Adj[1,4]) + (B_Mat[5,6] * lambda_Adj[1,5]) + (B_Mat[6,6] * lambda_Adj[1,6]) + (B_Mat[7,6] * lambda_Adj[1,7]) + (B_Mat[8,6] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,6] * grad_U[1,6]);
    rTmpVal := u_Seq[1,6] - (rMpcStepAlpha * grad_U[1,6]);
    IF rTmpVal > (u_Prev[6] + dU_Max[6]) THEN rTmpVal := u_Prev[6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Prev[6] - dU_Max[6]) THEN rTmpVal := u_Prev[6] - dU_Max[6]; END_IF;
    u_Seq[1,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[2,1] := (2.0 * R_Weight[1] * u_Seq[2,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1])) + (B_Mat[1,1] * lambda_Adj[2,1]) + (B_Mat[2,1] * lambda_Adj[2,2]) + (B_Mat[3,1] * lambda_Adj[2,3]) + (B_Mat[4,1] * lambda_Adj[2,4]) + (B_Mat[5,1] * lambda_Adj[2,5]) + (B_Mat[6,1] * lambda_Adj[2,6]) + (B_Mat[7,1] * lambda_Adj[2,7]) + (B_Mat[8,1] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,1] * grad_U[2,1]);
    rTmpVal := u_Seq[2,1] - (rMpcStepAlpha * grad_U[2,1]);
    IF rTmpVal > (u_Seq[1,1] + dU_Max[1]) THEN rTmpVal := u_Seq[1,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[1,1] - dU_Max[1]) THEN rTmpVal := u_Seq[1,1] - dU_Max[1]; END_IF;
    u_Seq[2,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[2,2] := (2.0 * R_Weight[2] * u_Seq[2,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2])) + (B_Mat[1,2] * lambda_Adj[2,1]) + (B_Mat[2,2] * lambda_Adj[2,2]) + (B_Mat[3,2] * lambda_Adj[2,3]) + (B_Mat[4,2] * lambda_Adj[2,4]) + (B_Mat[5,2] * lambda_Adj[2,5]) + (B_Mat[6,2] * lambda_Adj[2,6]) + (B_Mat[7,2] * lambda_Adj[2,7]) + (B_Mat[8,2] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,2] * grad_U[2,2]);
    rTmpVal := u_Seq[2,2] - (rMpcStepAlpha * grad_U[2,2]);
    IF rTmpVal > (u_Seq[1,2] + dU_Max[2]) THEN rTmpVal := u_Seq[1,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[1,2] - dU_Max[2]) THEN rTmpVal := u_Seq[1,2] - dU_Max[2]; END_IF;
    u_Seq[2,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[2,3] := (2.0 * R_Weight[3] * u_Seq[2,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3])) + (B_Mat[1,3] * lambda_Adj[2,1]) + (B_Mat[2,3] * lambda_Adj[2,2]) + (B_Mat[3,3] * lambda_Adj[2,3]) + (B_Mat[4,3] * lambda_Adj[2,4]) + (B_Mat[5,3] * lambda_Adj[2,5]) + (B_Mat[6,3] * lambda_Adj[2,6]) + (B_Mat[7,3] * lambda_Adj[2,7]) + (B_Mat[8,3] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,3] * grad_U[2,3]);
    rTmpVal := u_Seq[2,3] - (rMpcStepAlpha * grad_U[2,3]);
    IF rTmpVal > (u_Seq[1,3] + dU_Max[3]) THEN rTmpVal := u_Seq[1,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[1,3] - dU_Max[3]) THEN rTmpVal := u_Seq[1,3] - dU_Max[3]; END_IF;
    u_Seq[2,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[2,4] := (2.0 * R_Weight[4] * u_Seq[2,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4])) + (B_Mat[1,4] * lambda_Adj[2,1]) + (B_Mat[2,4] * lambda_Adj[2,2]) + (B_Mat[3,4] * lambda_Adj[2,3]) + (B_Mat[4,4] * lambda_Adj[2,4]) + (B_Mat[5,4] * lambda_Adj[2,5]) + (B_Mat[6,4] * lambda_Adj[2,6]) + (B_Mat[7,4] * lambda_Adj[2,7]) + (B_Mat[8,4] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,4] * grad_U[2,4]);
    rTmpVal := u_Seq[2,4] - (rMpcStepAlpha * grad_U[2,4]);
    IF rTmpVal > (u_Seq[1,4] + dU_Max[4]) THEN rTmpVal := u_Seq[1,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[1,4] - dU_Max[4]) THEN rTmpVal := u_Seq[1,4] - dU_Max[4]; END_IF;
    u_Seq[2,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[2,5] := (2.0 * R_Weight[5] * u_Seq[2,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5])) + (B_Mat[1,5] * lambda_Adj[2,1]) + (B_Mat[2,5] * lambda_Adj[2,2]) + (B_Mat[3,5] * lambda_Adj[2,3]) + (B_Mat[4,5] * lambda_Adj[2,4]) + (B_Mat[5,5] * lambda_Adj[2,5]) + (B_Mat[6,5] * lambda_Adj[2,6]) + (B_Mat[7,5] * lambda_Adj[2,7]) + (B_Mat[8,5] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,5] * grad_U[2,5]);
    rTmpVal := u_Seq[2,5] - (rMpcStepAlpha * grad_U[2,5]);
    IF rTmpVal > (u_Seq[1,5] + dU_Max[5]) THEN rTmpVal := u_Seq[1,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[1,5] - dU_Max[5]) THEN rTmpVal := u_Seq[1,5] - dU_Max[5]; END_IF;
    u_Seq[2,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[2,6] := (2.0 * R_Weight[6] * u_Seq[2,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6])) + (B_Mat[1,6] * lambda_Adj[2,1]) + (B_Mat[2,6] * lambda_Adj[2,2]) + (B_Mat[3,6] * lambda_Adj[2,3]) + (B_Mat[4,6] * lambda_Adj[2,4]) + (B_Mat[5,6] * lambda_Adj[2,5]) + (B_Mat[6,6] * lambda_Adj[2,6]) + (B_Mat[7,6] * lambda_Adj[2,7]) + (B_Mat[8,6] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,6] * grad_U[2,6]);
    rTmpVal := u_Seq[2,6] - (rMpcStepAlpha * grad_U[2,6]);
    IF rTmpVal > (u_Seq[1,6] + dU_Max[6]) THEN rTmpVal := u_Seq[1,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[1,6] - dU_Max[6]) THEN rTmpVal := u_Seq[1,6] - dU_Max[6]; END_IF;
    u_Seq[2,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[3,1] := (2.0 * R_Weight[1] * u_Seq[3,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1])) + (B_Mat[1,1] * lambda_Adj[3,1]) + (B_Mat[2,1] * lambda_Adj[3,2]) + (B_Mat[3,1] * lambda_Adj[3,3]) + (B_Mat[4,1] * lambda_Adj[3,4]) + (B_Mat[5,1] * lambda_Adj[3,5]) + (B_Mat[6,1] * lambda_Adj[3,6]) + (B_Mat[7,1] * lambda_Adj[3,7]) + (B_Mat[8,1] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,1] * grad_U[3,1]);
    rTmpVal := u_Seq[3,1] - (rMpcStepAlpha * grad_U[3,1]);
    IF rTmpVal > (u_Seq[2,1] + dU_Max[1]) THEN rTmpVal := u_Seq[2,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[2,1] - dU_Max[1]) THEN rTmpVal := u_Seq[2,1] - dU_Max[1]; END_IF;
    u_Seq[3,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[3,2] := (2.0 * R_Weight[2] * u_Seq[3,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2])) + (B_Mat[1,2] * lambda_Adj[3,1]) + (B_Mat[2,2] * lambda_Adj[3,2]) + (B_Mat[3,2] * lambda_Adj[3,3]) + (B_Mat[4,2] * lambda_Adj[3,4]) + (B_Mat[5,2] * lambda_Adj[3,5]) + (B_Mat[6,2] * lambda_Adj[3,6]) + (B_Mat[7,2] * lambda_Adj[3,7]) + (B_Mat[8,2] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,2] * grad_U[3,2]);
    rTmpVal := u_Seq[3,2] - (rMpcStepAlpha * grad_U[3,2]);
    IF rTmpVal > (u_Seq[2,2] + dU_Max[2]) THEN rTmpVal := u_Seq[2,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[2,2] - dU_Max[2]) THEN rTmpVal := u_Seq[2,2] - dU_Max[2]; END_IF;
    u_Seq[3,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[3,3] := (2.0 * R_Weight[3] * u_Seq[3,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3])) + (B_Mat[1,3] * lambda_Adj[3,1]) + (B_Mat[2,3] * lambda_Adj[3,2]) + (B_Mat[3,3] * lambda_Adj[3,3]) + (B_Mat[4,3] * lambda_Adj[3,4]) + (B_Mat[5,3] * lambda_Adj[3,5]) + (B_Mat[6,3] * lambda_Adj[3,6]) + (B_Mat[7,3] * lambda_Adj[3,7]) + (B_Mat[8,3] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,3] * grad_U[3,3]);
    rTmpVal := u_Seq[3,3] - (rMpcStepAlpha * grad_U[3,3]);
    IF rTmpVal > (u_Seq[2,3] + dU_Max[3]) THEN rTmpVal := u_Seq[2,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[2,3] - dU_Max[3]) THEN rTmpVal := u_Seq[2,3] - dU_Max[3]; END_IF;
    u_Seq[3,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[3,4] := (2.0 * R_Weight[4] * u_Seq[3,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4])) + (B_Mat[1,4] * lambda_Adj[3,1]) + (B_Mat[2,4] * lambda_Adj[3,2]) + (B_Mat[3,4] * lambda_Adj[3,3]) + (B_Mat[4,4] * lambda_Adj[3,4]) + (B_Mat[5,4] * lambda_Adj[3,5]) + (B_Mat[6,4] * lambda_Adj[3,6]) + (B_Mat[7,4] * lambda_Adj[3,7]) + (B_Mat[8,4] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,4] * grad_U[3,4]);
    rTmpVal := u_Seq[3,4] - (rMpcStepAlpha * grad_U[3,4]);
    IF rTmpVal > (u_Seq[2,4] + dU_Max[4]) THEN rTmpVal := u_Seq[2,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[2,4] - dU_Max[4]) THEN rTmpVal := u_Seq[2,4] - dU_Max[4]; END_IF;
    u_Seq[3,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[3,5] := (2.0 * R_Weight[5] * u_Seq[3,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5])) + (B_Mat[1,5] * lambda_Adj[3,1]) + (B_Mat[2,5] * lambda_Adj[3,2]) + (B_Mat[3,5] * lambda_Adj[3,3]) + (B_Mat[4,5] * lambda_Adj[3,4]) + (B_Mat[5,5] * lambda_Adj[3,5]) + (B_Mat[6,5] * lambda_Adj[3,6]) + (B_Mat[7,5] * lambda_Adj[3,7]) + (B_Mat[8,5] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,5] * grad_U[3,5]);
    rTmpVal := u_Seq[3,5] - (rMpcStepAlpha * grad_U[3,5]);
    IF rTmpVal > (u_Seq[2,5] + dU_Max[5]) THEN rTmpVal := u_Seq[2,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[2,5] - dU_Max[5]) THEN rTmpVal := u_Seq[2,5] - dU_Max[5]; END_IF;
    u_Seq[3,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[3,6] := (2.0 * R_Weight[6] * u_Seq[3,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6])) + (B_Mat[1,6] * lambda_Adj[3,1]) + (B_Mat[2,6] * lambda_Adj[3,2]) + (B_Mat[3,6] * lambda_Adj[3,3]) + (B_Mat[4,6] * lambda_Adj[3,4]) + (B_Mat[5,6] * lambda_Adj[3,5]) + (B_Mat[6,6] * lambda_Adj[3,6]) + (B_Mat[7,6] * lambda_Adj[3,7]) + (B_Mat[8,6] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,6] * grad_U[3,6]);
    rTmpVal := u_Seq[3,6] - (rMpcStepAlpha * grad_U[3,6]);
    IF rTmpVal > (u_Seq[2,6] + dU_Max[6]) THEN rTmpVal := u_Seq[2,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[2,6] - dU_Max[6]) THEN rTmpVal := u_Seq[2,6] - dU_Max[6]; END_IF;
    u_Seq[3,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[4,1] := (2.0 * R_Weight[1] * u_Seq[4,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1])) + (B_Mat[1,1] * lambda_Adj[4,1]) + (B_Mat[2,1] * lambda_Adj[4,2]) + (B_Mat[3,1] * lambda_Adj[4,3]) + (B_Mat[4,1] * lambda_Adj[4,4]) + (B_Mat[5,1] * lambda_Adj[4,5]) + (B_Mat[6,1] * lambda_Adj[4,6]) + (B_Mat[7,1] * lambda_Adj[4,7]) + (B_Mat[8,1] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,1] * grad_U[4,1]);
    rTmpVal := u_Seq[4,1] - (rMpcStepAlpha * grad_U[4,1]);
    IF rTmpVal > (u_Seq[3,1] + dU_Max[1]) THEN rTmpVal := u_Seq[3,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[3,1] - dU_Max[1]) THEN rTmpVal := u_Seq[3,1] - dU_Max[1]; END_IF;
    u_Seq[4,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[4,2] := (2.0 * R_Weight[2] * u_Seq[4,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2])) + (B_Mat[1,2] * lambda_Adj[4,1]) + (B_Mat[2,2] * lambda_Adj[4,2]) + (B_Mat[3,2] * lambda_Adj[4,3]) + (B_Mat[4,2] * lambda_Adj[4,4]) + (B_Mat[5,2] * lambda_Adj[4,5]) + (B_Mat[6,2] * lambda_Adj[4,6]) + (B_Mat[7,2] * lambda_Adj[4,7]) + (B_Mat[8,2] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,2] * grad_U[4,2]);
    rTmpVal := u_Seq[4,2] - (rMpcStepAlpha * grad_U[4,2]);
    IF rTmpVal > (u_Seq[3,2] + dU_Max[2]) THEN rTmpVal := u_Seq[3,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[3,2] - dU_Max[2]) THEN rTmpVal := u_Seq[3,2] - dU_Max[2]; END_IF;
    u_Seq[4,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[4,3] := (2.0 * R_Weight[3] * u_Seq[4,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3])) + (B_Mat[1,3] * lambda_Adj[4,1]) + (B_Mat[2,3] * lambda_Adj[4,2]) + (B_Mat[3,3] * lambda_Adj[4,3]) + (B_Mat[4,3] * lambda_Adj[4,4]) + (B_Mat[5,3] * lambda_Adj[4,5]) + (B_Mat[6,3] * lambda_Adj[4,6]) + (B_Mat[7,3] * lambda_Adj[4,7]) + (B_Mat[8,3] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,3] * grad_U[4,3]);
    rTmpVal := u_Seq[4,3] - (rMpcStepAlpha * grad_U[4,3]);
    IF rTmpVal > (u_Seq[3,3] + dU_Max[3]) THEN rTmpVal := u_Seq[3,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[3,3] - dU_Max[3]) THEN rTmpVal := u_Seq[3,3] - dU_Max[3]; END_IF;
    u_Seq[4,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[4,4] := (2.0 * R_Weight[4] * u_Seq[4,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4])) + (B_Mat[1,4] * lambda_Adj[4,1]) + (B_Mat[2,4] * lambda_Adj[4,2]) + (B_Mat[3,4] * lambda_Adj[4,3]) + (B_Mat[4,4] * lambda_Adj[4,4]) + (B_Mat[5,4] * lambda_Adj[4,5]) + (B_Mat[6,4] * lambda_Adj[4,6]) + (B_Mat[7,4] * lambda_Adj[4,7]) + (B_Mat[8,4] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,4] * grad_U[4,4]);
    rTmpVal := u_Seq[4,4] - (rMpcStepAlpha * grad_U[4,4]);
    IF rTmpVal > (u_Seq[3,4] + dU_Max[4]) THEN rTmpVal := u_Seq[3,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[3,4] - dU_Max[4]) THEN rTmpVal := u_Seq[3,4] - dU_Max[4]; END_IF;
    u_Seq[4,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[4,5] := (2.0 * R_Weight[5] * u_Seq[4,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5])) + (B_Mat[1,5] * lambda_Adj[4,1]) + (B_Mat[2,5] * lambda_Adj[4,2]) + (B_Mat[3,5] * lambda_Adj[4,3]) + (B_Mat[4,5] * lambda_Adj[4,4]) + (B_Mat[5,5] * lambda_Adj[4,5]) + (B_Mat[6,5] * lambda_Adj[4,6]) + (B_Mat[7,5] * lambda_Adj[4,7]) + (B_Mat[8,5] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,5] * grad_U[4,5]);
    rTmpVal := u_Seq[4,5] - (rMpcStepAlpha * grad_U[4,5]);
    IF rTmpVal > (u_Seq[3,5] + dU_Max[5]) THEN rTmpVal := u_Seq[3,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[3,5] - dU_Max[5]) THEN rTmpVal := u_Seq[3,5] - dU_Max[5]; END_IF;
    u_Seq[4,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[4,6] := (2.0 * R_Weight[6] * u_Seq[4,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6])) + (B_Mat[1,6] * lambda_Adj[4,1]) + (B_Mat[2,6] * lambda_Adj[4,2]) + (B_Mat[3,6] * lambda_Adj[4,3]) + (B_Mat[4,6] * lambda_Adj[4,4]) + (B_Mat[5,6] * lambda_Adj[4,5]) + (B_Mat[6,6] * lambda_Adj[4,6]) + (B_Mat[7,6] * lambda_Adj[4,7]) + (B_Mat[8,6] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,6] * grad_U[4,6]);
    rTmpVal := u_Seq[4,6] - (rMpcStepAlpha * grad_U[4,6]);
    IF rTmpVal > (u_Seq[3,6] + dU_Max[6]) THEN rTmpVal := u_Seq[3,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[3,6] - dU_Max[6]) THEN rTmpVal := u_Seq[3,6] - dU_Max[6]; END_IF;
    u_Seq[4,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[5,1] := (2.0 * R_Weight[1] * u_Seq[5,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1])) + (B_Mat[1,1] * lambda_Adj[5,1]) + (B_Mat[2,1] * lambda_Adj[5,2]) + (B_Mat[3,1] * lambda_Adj[5,3]) + (B_Mat[4,1] * lambda_Adj[5,4]) + (B_Mat[5,1] * lambda_Adj[5,5]) + (B_Mat[6,1] * lambda_Adj[5,6]) + (B_Mat[7,1] * lambda_Adj[5,7]) + (B_Mat[8,1] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,1] * grad_U[5,1]);
    rTmpVal := u_Seq[5,1] - (rMpcStepAlpha * grad_U[5,1]);
    IF rTmpVal > (u_Seq[4,1] + dU_Max[1]) THEN rTmpVal := u_Seq[4,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[4,1] - dU_Max[1]) THEN rTmpVal := u_Seq[4,1] - dU_Max[1]; END_IF;
    u_Seq[5,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[5,2] := (2.0 * R_Weight[2] * u_Seq[5,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2])) + (B_Mat[1,2] * lambda_Adj[5,1]) + (B_Mat[2,2] * lambda_Adj[5,2]) + (B_Mat[3,2] * lambda_Adj[5,3]) + (B_Mat[4,2] * lambda_Adj[5,4]) + (B_Mat[5,2] * lambda_Adj[5,5]) + (B_Mat[6,2] * lambda_Adj[5,6]) + (B_Mat[7,2] * lambda_Adj[5,7]) + (B_Mat[8,2] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,2] * grad_U[5,2]);
    rTmpVal := u_Seq[5,2] - (rMpcStepAlpha * grad_U[5,2]);
    IF rTmpVal > (u_Seq[4,2] + dU_Max[2]) THEN rTmpVal := u_Seq[4,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[4,2] - dU_Max[2]) THEN rTmpVal := u_Seq[4,2] - dU_Max[2]; END_IF;
    u_Seq[5,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[5,3] := (2.0 * R_Weight[3] * u_Seq[5,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3])) + (B_Mat[1,3] * lambda_Adj[5,1]) + (B_Mat[2,3] * lambda_Adj[5,2]) + (B_Mat[3,3] * lambda_Adj[5,3]) + (B_Mat[4,3] * lambda_Adj[5,4]) + (B_Mat[5,3] * lambda_Adj[5,5]) + (B_Mat[6,3] * lambda_Adj[5,6]) + (B_Mat[7,3] * lambda_Adj[5,7]) + (B_Mat[8,3] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,3] * grad_U[5,3]);
    rTmpVal := u_Seq[5,3] - (rMpcStepAlpha * grad_U[5,3]);
    IF rTmpVal > (u_Seq[4,3] + dU_Max[3]) THEN rTmpVal := u_Seq[4,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[4,3] - dU_Max[3]) THEN rTmpVal := u_Seq[4,3] - dU_Max[3]; END_IF;
    u_Seq[5,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[5,4] := (2.0 * R_Weight[4] * u_Seq[5,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4])) + (B_Mat[1,4] * lambda_Adj[5,1]) + (B_Mat[2,4] * lambda_Adj[5,2]) + (B_Mat[3,4] * lambda_Adj[5,3]) + (B_Mat[4,4] * lambda_Adj[5,4]) + (B_Mat[5,4] * lambda_Adj[5,5]) + (B_Mat[6,4] * lambda_Adj[5,6]) + (B_Mat[7,4] * lambda_Adj[5,7]) + (B_Mat[8,4] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,4] * grad_U[5,4]);
    rTmpVal := u_Seq[5,4] - (rMpcStepAlpha * grad_U[5,4]);
    IF rTmpVal > (u_Seq[4,4] + dU_Max[4]) THEN rTmpVal := u_Seq[4,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[4,4] - dU_Max[4]) THEN rTmpVal := u_Seq[4,4] - dU_Max[4]; END_IF;
    u_Seq[5,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[5,5] := (2.0 * R_Weight[5] * u_Seq[5,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5])) + (B_Mat[1,5] * lambda_Adj[5,1]) + (B_Mat[2,5] * lambda_Adj[5,2]) + (B_Mat[3,5] * lambda_Adj[5,3]) + (B_Mat[4,5] * lambda_Adj[5,4]) + (B_Mat[5,5] * lambda_Adj[5,5]) + (B_Mat[6,5] * lambda_Adj[5,6]) + (B_Mat[7,5] * lambda_Adj[5,7]) + (B_Mat[8,5] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,5] * grad_U[5,5]);
    rTmpVal := u_Seq[5,5] - (rMpcStepAlpha * grad_U[5,5]);
    IF rTmpVal > (u_Seq[4,5] + dU_Max[5]) THEN rTmpVal := u_Seq[4,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[4,5] - dU_Max[5]) THEN rTmpVal := u_Seq[4,5] - dU_Max[5]; END_IF;
    u_Seq[5,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[5,6] := (2.0 * R_Weight[6] * u_Seq[5,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6])) + (B_Mat[1,6] * lambda_Adj[5,1]) + (B_Mat[2,6] * lambda_Adj[5,2]) + (B_Mat[3,6] * lambda_Adj[5,3]) + (B_Mat[4,6] * lambda_Adj[5,4]) + (B_Mat[5,6] * lambda_Adj[5,5]) + (B_Mat[6,6] * lambda_Adj[5,6]) + (B_Mat[7,6] * lambda_Adj[5,7]) + (B_Mat[8,6] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,6] * grad_U[5,6]);
    rTmpVal := u_Seq[5,6] - (rMpcStepAlpha * grad_U[5,6]);
    IF rTmpVal > (u_Seq[4,6] + dU_Max[6]) THEN rTmpVal := u_Seq[4,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[4,6] - dU_Max[6]) THEN rTmpVal := u_Seq[4,6] - dU_Max[6]; END_IF;
    u_Seq[5,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[6,1] := (2.0 * R_Weight[1] * u_Seq[6,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1])) + (B_Mat[1,1] * lambda_Adj[6,1]) + (B_Mat[2,1] * lambda_Adj[6,2]) + (B_Mat[3,1] * lambda_Adj[6,3]) + (B_Mat[4,1] * lambda_Adj[6,4]) + (B_Mat[5,1] * lambda_Adj[6,5]) + (B_Mat[6,1] * lambda_Adj[6,6]) + (B_Mat[7,1] * lambda_Adj[6,7]) + (B_Mat[8,1] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,1] * grad_U[6,1]);
    rTmpVal := u_Seq[6,1] - (rMpcStepAlpha * grad_U[6,1]);
    IF rTmpVal > (u_Seq[5,1] + dU_Max[1]) THEN rTmpVal := u_Seq[5,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[5,1] - dU_Max[1]) THEN rTmpVal := u_Seq[5,1] - dU_Max[1]; END_IF;
    u_Seq[6,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[6,2] := (2.0 * R_Weight[2] * u_Seq[6,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2])) + (B_Mat[1,2] * lambda_Adj[6,1]) + (B_Mat[2,2] * lambda_Adj[6,2]) + (B_Mat[3,2] * lambda_Adj[6,3]) + (B_Mat[4,2] * lambda_Adj[6,4]) + (B_Mat[5,2] * lambda_Adj[6,5]) + (B_Mat[6,2] * lambda_Adj[6,6]) + (B_Mat[7,2] * lambda_Adj[6,7]) + (B_Mat[8,2] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,2] * grad_U[6,2]);
    rTmpVal := u_Seq[6,2] - (rMpcStepAlpha * grad_U[6,2]);
    IF rTmpVal > (u_Seq[5,2] + dU_Max[2]) THEN rTmpVal := u_Seq[5,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[5,2] - dU_Max[2]) THEN rTmpVal := u_Seq[5,2] - dU_Max[2]; END_IF;
    u_Seq[6,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[6,3] := (2.0 * R_Weight[3] * u_Seq[6,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3])) + (B_Mat[1,3] * lambda_Adj[6,1]) + (B_Mat[2,3] * lambda_Adj[6,2]) + (B_Mat[3,3] * lambda_Adj[6,3]) + (B_Mat[4,3] * lambda_Adj[6,4]) + (B_Mat[5,3] * lambda_Adj[6,5]) + (B_Mat[6,3] * lambda_Adj[6,6]) + (B_Mat[7,3] * lambda_Adj[6,7]) + (B_Mat[8,3] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,3] * grad_U[6,3]);
    rTmpVal := u_Seq[6,3] - (rMpcStepAlpha * grad_U[6,3]);
    IF rTmpVal > (u_Seq[5,3] + dU_Max[3]) THEN rTmpVal := u_Seq[5,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[5,3] - dU_Max[3]) THEN rTmpVal := u_Seq[5,3] - dU_Max[3]; END_IF;
    u_Seq[6,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[6,4] := (2.0 * R_Weight[4] * u_Seq[6,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4])) + (B_Mat[1,4] * lambda_Adj[6,1]) + (B_Mat[2,4] * lambda_Adj[6,2]) + (B_Mat[3,4] * lambda_Adj[6,3]) + (B_Mat[4,4] * lambda_Adj[6,4]) + (B_Mat[5,4] * lambda_Adj[6,5]) + (B_Mat[6,4] * lambda_Adj[6,6]) + (B_Mat[7,4] * lambda_Adj[6,7]) + (B_Mat[8,4] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,4] * grad_U[6,4]);
    rTmpVal := u_Seq[6,4] - (rMpcStepAlpha * grad_U[6,4]);
    IF rTmpVal > (u_Seq[5,4] + dU_Max[4]) THEN rTmpVal := u_Seq[5,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[5,4] - dU_Max[4]) THEN rTmpVal := u_Seq[5,4] - dU_Max[4]; END_IF;
    u_Seq[6,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[6,5] := (2.0 * R_Weight[5] * u_Seq[6,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5])) + (B_Mat[1,5] * lambda_Adj[6,1]) + (B_Mat[2,5] * lambda_Adj[6,2]) + (B_Mat[3,5] * lambda_Adj[6,3]) + (B_Mat[4,5] * lambda_Adj[6,4]) + (B_Mat[5,5] * lambda_Adj[6,5]) + (B_Mat[6,5] * lambda_Adj[6,6]) + (B_Mat[7,5] * lambda_Adj[6,7]) + (B_Mat[8,5] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,5] * grad_U[6,5]);
    rTmpVal := u_Seq[6,5] - (rMpcStepAlpha * grad_U[6,5]);
    IF rTmpVal > (u_Seq[5,5] + dU_Max[5]) THEN rTmpVal := u_Seq[5,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[5,5] - dU_Max[5]) THEN rTmpVal := u_Seq[5,5] - dU_Max[5]; END_IF;
    u_Seq[6,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[6,6] := (2.0 * R_Weight[6] * u_Seq[6,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6])) + (B_Mat[1,6] * lambda_Adj[6,1]) + (B_Mat[2,6] * lambda_Adj[6,2]) + (B_Mat[3,6] * lambda_Adj[6,3]) + (B_Mat[4,6] * lambda_Adj[6,4]) + (B_Mat[5,6] * lambda_Adj[6,5]) + (B_Mat[6,6] * lambda_Adj[6,6]) + (B_Mat[7,6] * lambda_Adj[6,7]) + (B_Mat[8,6] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,6] * grad_U[6,6]);
    rTmpVal := u_Seq[6,6] - (rMpcStepAlpha * grad_U[6,6]);
    IF rTmpVal > (u_Seq[5,6] + dU_Max[6]) THEN rTmpVal := u_Seq[5,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[5,6] - dU_Max[6]) THEN rTmpVal := u_Seq[5,6] - dU_Max[6]; END_IF;
    u_Seq[6,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[7,1] := (2.0 * R_Weight[1] * u_Seq[7,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1])) + (B_Mat[1,1] * lambda_Adj[7,1]) + (B_Mat[2,1] * lambda_Adj[7,2]) + (B_Mat[3,1] * lambda_Adj[7,3]) + (B_Mat[4,1] * lambda_Adj[7,4]) + (B_Mat[5,1] * lambda_Adj[7,5]) + (B_Mat[6,1] * lambda_Adj[7,6]) + (B_Mat[7,1] * lambda_Adj[7,7]) + (B_Mat[8,1] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,1] * grad_U[7,1]);
    rTmpVal := u_Seq[7,1] - (rMpcStepAlpha * grad_U[7,1]);
    IF rTmpVal > (u_Seq[6,1] + dU_Max[1]) THEN rTmpVal := u_Seq[6,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[6,1] - dU_Max[1]) THEN rTmpVal := u_Seq[6,1] - dU_Max[1]; END_IF;
    u_Seq[7,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[7,2] := (2.0 * R_Weight[2] * u_Seq[7,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2])) + (B_Mat[1,2] * lambda_Adj[7,1]) + (B_Mat[2,2] * lambda_Adj[7,2]) + (B_Mat[3,2] * lambda_Adj[7,3]) + (B_Mat[4,2] * lambda_Adj[7,4]) + (B_Mat[5,2] * lambda_Adj[7,5]) + (B_Mat[6,2] * lambda_Adj[7,6]) + (B_Mat[7,2] * lambda_Adj[7,7]) + (B_Mat[8,2] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,2] * grad_U[7,2]);
    rTmpVal := u_Seq[7,2] - (rMpcStepAlpha * grad_U[7,2]);
    IF rTmpVal > (u_Seq[6,2] + dU_Max[2]) THEN rTmpVal := u_Seq[6,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[6,2] - dU_Max[2]) THEN rTmpVal := u_Seq[6,2] - dU_Max[2]; END_IF;
    u_Seq[7,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[7,3] := (2.0 * R_Weight[3] * u_Seq[7,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3])) + (B_Mat[1,3] * lambda_Adj[7,1]) + (B_Mat[2,3] * lambda_Adj[7,2]) + (B_Mat[3,3] * lambda_Adj[7,3]) + (B_Mat[4,3] * lambda_Adj[7,4]) + (B_Mat[5,3] * lambda_Adj[7,5]) + (B_Mat[6,3] * lambda_Adj[7,6]) + (B_Mat[7,3] * lambda_Adj[7,7]) + (B_Mat[8,3] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,3] * grad_U[7,3]);
    rTmpVal := u_Seq[7,3] - (rMpcStepAlpha * grad_U[7,3]);
    IF rTmpVal > (u_Seq[6,3] + dU_Max[3]) THEN rTmpVal := u_Seq[6,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[6,3] - dU_Max[3]) THEN rTmpVal := u_Seq[6,3] - dU_Max[3]; END_IF;
    u_Seq[7,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[7,4] := (2.0 * R_Weight[4] * u_Seq[7,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4])) + (B_Mat[1,4] * lambda_Adj[7,1]) + (B_Mat[2,4] * lambda_Adj[7,2]) + (B_Mat[3,4] * lambda_Adj[7,3]) + (B_Mat[4,4] * lambda_Adj[7,4]) + (B_Mat[5,4] * lambda_Adj[7,5]) + (B_Mat[6,4] * lambda_Adj[7,6]) + (B_Mat[7,4] * lambda_Adj[7,7]) + (B_Mat[8,4] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,4] * grad_U[7,4]);
    rTmpVal := u_Seq[7,4] - (rMpcStepAlpha * grad_U[7,4]);
    IF rTmpVal > (u_Seq[6,4] + dU_Max[4]) THEN rTmpVal := u_Seq[6,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[6,4] - dU_Max[4]) THEN rTmpVal := u_Seq[6,4] - dU_Max[4]; END_IF;
    u_Seq[7,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[7,5] := (2.0 * R_Weight[5] * u_Seq[7,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5])) + (B_Mat[1,5] * lambda_Adj[7,1]) + (B_Mat[2,5] * lambda_Adj[7,2]) + (B_Mat[3,5] * lambda_Adj[7,3]) + (B_Mat[4,5] * lambda_Adj[7,4]) + (B_Mat[5,5] * lambda_Adj[7,5]) + (B_Mat[6,5] * lambda_Adj[7,6]) + (B_Mat[7,5] * lambda_Adj[7,7]) + (B_Mat[8,5] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,5] * grad_U[7,5]);
    rTmpVal := u_Seq[7,5] - (rMpcStepAlpha * grad_U[7,5]);
    IF rTmpVal > (u_Seq[6,5] + dU_Max[5]) THEN rTmpVal := u_Seq[6,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[6,5] - dU_Max[5]) THEN rTmpVal := u_Seq[6,5] - dU_Max[5]; END_IF;
    u_Seq[7,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[7,6] := (2.0 * R_Weight[6] * u_Seq[7,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6])) + (B_Mat[1,6] * lambda_Adj[7,1]) + (B_Mat[2,6] * lambda_Adj[7,2]) + (B_Mat[3,6] * lambda_Adj[7,3]) + (B_Mat[4,6] * lambda_Adj[7,4]) + (B_Mat[5,6] * lambda_Adj[7,5]) + (B_Mat[6,6] * lambda_Adj[7,6]) + (B_Mat[7,6] * lambda_Adj[7,7]) + (B_Mat[8,6] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,6] * grad_U[7,6]);
    rTmpVal := u_Seq[7,6] - (rMpcStepAlpha * grad_U[7,6]);
    IF rTmpVal > (u_Seq[6,6] + dU_Max[6]) THEN rTmpVal := u_Seq[6,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[6,6] - dU_Max[6]) THEN rTmpVal := u_Seq[6,6] - dU_Max[6]; END_IF;
    u_Seq[7,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[8,1] := (2.0 * R_Weight[1] * u_Seq[8,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1])) + (B_Mat[1,1] * lambda_Adj[8,1]) + (B_Mat[2,1] * lambda_Adj[8,2]) + (B_Mat[3,1] * lambda_Adj[8,3]) + (B_Mat[4,1] * lambda_Adj[8,4]) + (B_Mat[5,1] * lambda_Adj[8,5]) + (B_Mat[6,1] * lambda_Adj[8,6]) + (B_Mat[7,1] * lambda_Adj[8,7]) + (B_Mat[8,1] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,1] * grad_U[8,1]);
    rTmpVal := u_Seq[8,1] - (rMpcStepAlpha * grad_U[8,1]);
    IF rTmpVal > (u_Seq[7,1] + dU_Max[1]) THEN rTmpVal := u_Seq[7,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[7,1] - dU_Max[1]) THEN rTmpVal := u_Seq[7,1] - dU_Max[1]; END_IF;
    u_Seq[8,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[8,2] := (2.0 * R_Weight[2] * u_Seq[8,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2])) + (B_Mat[1,2] * lambda_Adj[8,1]) + (B_Mat[2,2] * lambda_Adj[8,2]) + (B_Mat[3,2] * lambda_Adj[8,3]) + (B_Mat[4,2] * lambda_Adj[8,4]) + (B_Mat[5,2] * lambda_Adj[8,5]) + (B_Mat[6,2] * lambda_Adj[8,6]) + (B_Mat[7,2] * lambda_Adj[8,7]) + (B_Mat[8,2] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,2] * grad_U[8,2]);
    rTmpVal := u_Seq[8,2] - (rMpcStepAlpha * grad_U[8,2]);
    IF rTmpVal > (u_Seq[7,2] + dU_Max[2]) THEN rTmpVal := u_Seq[7,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[7,2] - dU_Max[2]) THEN rTmpVal := u_Seq[7,2] - dU_Max[2]; END_IF;
    u_Seq[8,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[8,3] := (2.0 * R_Weight[3] * u_Seq[8,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3])) + (B_Mat[1,3] * lambda_Adj[8,1]) + (B_Mat[2,3] * lambda_Adj[8,2]) + (B_Mat[3,3] * lambda_Adj[8,3]) + (B_Mat[4,3] * lambda_Adj[8,4]) + (B_Mat[5,3] * lambda_Adj[8,5]) + (B_Mat[6,3] * lambda_Adj[8,6]) + (B_Mat[7,3] * lambda_Adj[8,7]) + (B_Mat[8,3] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,3] * grad_U[8,3]);
    rTmpVal := u_Seq[8,3] - (rMpcStepAlpha * grad_U[8,3]);
    IF rTmpVal > (u_Seq[7,3] + dU_Max[3]) THEN rTmpVal := u_Seq[7,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[7,3] - dU_Max[3]) THEN rTmpVal := u_Seq[7,3] - dU_Max[3]; END_IF;
    u_Seq[8,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[8,4] := (2.0 * R_Weight[4] * u_Seq[8,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4])) + (B_Mat[1,4] * lambda_Adj[8,1]) + (B_Mat[2,4] * lambda_Adj[8,2]) + (B_Mat[3,4] * lambda_Adj[8,3]) + (B_Mat[4,4] * lambda_Adj[8,4]) + (B_Mat[5,4] * lambda_Adj[8,5]) + (B_Mat[6,4] * lambda_Adj[8,6]) + (B_Mat[7,4] * lambda_Adj[8,7]) + (B_Mat[8,4] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,4] * grad_U[8,4]);
    rTmpVal := u_Seq[8,4] - (rMpcStepAlpha * grad_U[8,4]);
    IF rTmpVal > (u_Seq[7,4] + dU_Max[4]) THEN rTmpVal := u_Seq[7,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[7,4] - dU_Max[4]) THEN rTmpVal := u_Seq[7,4] - dU_Max[4]; END_IF;
    u_Seq[8,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[8,5] := (2.0 * R_Weight[5] * u_Seq[8,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5])) + (B_Mat[1,5] * lambda_Adj[8,1]) + (B_Mat[2,5] * lambda_Adj[8,2]) + (B_Mat[3,5] * lambda_Adj[8,3]) + (B_Mat[4,5] * lambda_Adj[8,4]) + (B_Mat[5,5] * lambda_Adj[8,5]) + (B_Mat[6,5] * lambda_Adj[8,6]) + (B_Mat[7,5] * lambda_Adj[8,7]) + (B_Mat[8,5] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,5] * grad_U[8,5]);
    rTmpVal := u_Seq[8,5] - (rMpcStepAlpha * grad_U[8,5]);
    IF rTmpVal > (u_Seq[7,5] + dU_Max[5]) THEN rTmpVal := u_Seq[7,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[7,5] - dU_Max[5]) THEN rTmpVal := u_Seq[7,5] - dU_Max[5]; END_IF;
    u_Seq[8,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[8,6] := (2.0 * R_Weight[6] * u_Seq[8,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6])) + (B_Mat[1,6] * lambda_Adj[8,1]) + (B_Mat[2,6] * lambda_Adj[8,2]) + (B_Mat[3,6] * lambda_Adj[8,3]) + (B_Mat[4,6] * lambda_Adj[8,4]) + (B_Mat[5,6] * lambda_Adj[8,5]) + (B_Mat[6,6] * lambda_Adj[8,6]) + (B_Mat[7,6] * lambda_Adj[8,7]) + (B_Mat[8,6] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,6] * grad_U[8,6]);
    rTmpVal := u_Seq[8,6] - (rMpcStepAlpha * grad_U[8,6]);
    IF rTmpVal > (u_Seq[7,6] + dU_Max[6]) THEN rTmpVal := u_Seq[7,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[7,6] - dU_Max[6]) THEN rTmpVal := u_Seq[7,6] - dU_Max[6]; END_IF;
    u_Seq[8,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);

    rMpcTotalCost_J := rMpcCostCurr;
    IF (rMpcGradNorm < 50.0) OR (ABS(rMpcCostCurr - rMpcCostPrev) < 0.10) THEN
        bMpcConverged := TRUE;
    ELSE
        bMpcConverged := FALSE;
    END_IF;
END_IF;

(* Step 3.3: Apply Receding Horizon First Control Move u_Act[1..6] <- u_Seq[1, 1..6] *)
FOR iJdx := 1 TO 6 DO
    u_Prev[iJdx] := u_Act[iJdx];
    u_Act[iJdx] := u_Seq[1, iJdx];
END_FOR;

(* Warm-start shift horizon u_Seq[k] <- u_Seq[k+1] for next PLC scan *)
FOR iKdx := 1 TO 7 DO
    FOR iJdx := 1 TO 6 DO
        u_Seq[iKdx, iJdx] := u_Seq[iKdx + 1, iJdx];
    END_FOR;
END_FOR;

(* Map MPC Optimal Actuators u_Act[1..6] to Physical Output Demands *)
rCmdZVcmCurrent_A        := u_Act[1];
rCmdPiezoPulseFreq_Hz    := u_Act[2];
rCmdSyringePress_bar     := u_Act[3];
rCmdNozzleHeaterDuty_pct := u_Act[4];
rCmdChuckZone1Duty_pct   := u_Act[5];
rCmdChuckZone2Duty_pct   := u_Act[6];

(* ============================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE     *)
(*          WITH 16-SUBSTATE FLIP-CHIP UNDERFILL & CAPILLARY JETTING SEQUENCER*)
(* ============================================================================ *)

(* Step 4.1: PackML State Dwell Timer & Global Safety/Abort Preemption *)
IF iPackMlState <> iPrevPackMlState THEN
    rStateDwell_ms := 0.0;
    iPrevPackMlState := iPackMlState;
ELSE
    rStateDwell_ms := rStateDwell_ms + rDtMs;
END_IF;

IF (NOT bSafeAllChannelsOk) OR bCmdAbort THEN
    IF (iPackMlState <> 8) AND (iPackMlState <> 9) THEN
        iPackMlState := 8; (* ABORTING *)
        rStateDwell_ms := 0.0;
    END_IF;
END_IF;

(* Step 4.2: Main 17-State PackML CASE Transition Engine *)
CASE iPackMlState OF
    0: (* UNDEFINED *)
        bDispenseActive := FALSE;
        bCmdChuckVacuumValve := FALSE;
        bCmdChuckBlowOffValve := FALSE;
        bCmdPurgeSolventValve := FALSE;
        bCmdVacuumSnorkelWipe := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        rCmdPiezoPeakVoltage_V := 0.0;
        rCmdZVcmCurrent_A := 0.0;
        IF bEnable THEN
            iPackMlState := 2; (* STOPPED *)
        END_IF;

    1: (* CLEARING *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        bCmdPurgeSolventValve := FALSE;
        bCmdVacuumSnorkelWipe := FALSE;
        bCmdChuckBlowOffValve := FALSE;
        (* Retract Z gantry head to safe travel elevation *)
        rCmdZVcmCurrent_A := LIMIT(-1.5, (1500.0 - rVotedLaserFlyHeight_um) * 0.0085, 1.5);
        IF bSafeAllChannelsOk AND (rStateDwell_ms >= 50.0) THEN
            iPackMlState := 2; (* STOPPED *)
        END_IF;

    2: (* STOPPED *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        rCmdPiezoPeakVoltage_V := 0.0;
        bCmdChuckVacuumValve := FALSE;
        bCmdChuckBlowOffValve := FALSE;
        bCmdPurgeSolventValve := FALSE;
        bCmdVacuumSnorkelWipe := FALSE;
        (* Maintain thermal idle hold on substrate chuck and nozzle *)
        rCmdNozzleHeaterDuty_pct := LIMIT(0.0, (rRecipeNozzleTemp_degC - rVotedNozzleTemp_degC) * 2.5 + 20.0, 60.0);
        rCmdChuckZone1Duty_pct := LIMIT(0.0, (rRecipeChuckTemp_degC - rVotedChuckTempZ1_degC) * 2.2 + 25.0, 75.0);
        rCmdChuckZone2Duty_pct := LIMIT(0.0, (rRecipeChuckTemp_degC - rVotedChuckTempZ2_degC) * 2.2 + 25.0, 75.0);
        IF bCmdReset AND bSafeAllChannelsOk AND (iHighestAlarmPriority <> 1) THEN
            iPackMlState := 15; (* RESETTING *)
        END_IF;

    3: (* STARTING *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        (* Pre-heat chuck and nozzle to operating recipes *)
        rCmdNozzleHeaterDuty_pct := LIMIT(0.0, (rRecipeNozzleTemp_degC - rVotedNozzleTemp_degC) * 3.5 + 25.0, 85.0);
        rCmdChuckZone1Duty_pct := LIMIT(0.0, (rRecipeChuckTemp_degC - rVotedChuckTempZ1_degC) * 3.0 + 35.0, 90.0);
        rCmdChuckZone2Duty_pct := LIMIT(0.0, (rRecipeChuckTemp_degC - rVotedChuckTempZ2_degC) * 3.0 + 35.0, 90.0);
        IF (ABS(rVotedNozzleTemp_degC - rRecipeNozzleTemp_degC) <= 1.5)
           AND (ABS(rVotedChuckTempZ1_degC - rRecipeChuckTemp_degC) <= 2.0)
           AND (ABS(rVotedChuckTempZ2_degC - rRecipeChuckTemp_degC) <= 2.0)
           AND (rStateDwell_ms >= 100.0) THEN
            iPackMlState := 4; (* IDLE *)
        END_IF;

    4: (* IDLE *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        bCellReady := TRUE;
        IF bCmdStart AND bSafeAllChannelsOk AND (iHighestAlarmPriority <> 1) THEN
            iDispenseSubState := 1; (* Begin Underfill Infeed *)
            rSubStateDwell_ms := 0.0;
            iPackMlState := 6; (* EXECUTE *)
        END_IF;
        IF bCmdStop THEN
            iPackMlState := 7; (* STOPPING *)
        END_IF;

    5: (* SUSPENDED *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        IF bCmdUnsuspend AND bSafeAllChannelsOk THEN
            iPackMlState := 14; (* UNSUSPENDING *)
        END_IF;
        IF bCmdStop THEN
            iPackMlState := 7; (* STOPPING *)
        END_IF;

    6: (* EXECUTE: 16-SUBSTATE FLIP-CHIP UNDERFILL JETTING SEQUENCER *)
        (* Handle Substate Dwell Timing *)
        IF iDispenseSubState <> iPrevDispenseSubState THEN
            rSubStateDwell_ms := 0.0;
            iPrevDispenseSubState := iDispenseSubState;
        ELSE
            rSubStateDwell_ms := rSubStateDwell_ms + rDtMs;
        END_IF;

        CASE iDispenseSubState OF
            0: (* SUBSTATE 0: EXECUTE STANDBY *)
                bDispenseActive := FALSE;
                rCmdPiezoPulseFreq_Hz := 0.0;
                iDispenseSubState := 1;

            1: (* SUBSTATE 1: SUBSTRATE INFEED & LIFTER PIN RAISE *)
                bDispenseActive := FALSE;
                bSubstrateClamped := FALSE;
                bCmdChuckVacuumValve := FALSE;
                bCmdChuckBlowOffValve := FALSE;
                rCmdZVcmCurrent_A := LIMIT(-1.5, (1500.0 - rVotedLaserFlyHeight_um) * 0.0085, 1.5);
                IF rSubStateDwell_ms >= 150.0 THEN
                    iDispenseSubState := 2; (* Vacuum Clamp *)
                END_IF;

            2: (* SUBSTATE 2: VACUUM SUBSTRATE CLAMPING & SEAL CHECK *)
                bDispenseActive := FALSE;
                bCmdChuckVacuumValve := TRUE;
                bCmdChuckBlowOffValve := FALSE;
                IF (rVotedChuckVacPress_kPa <= -75.0) AND (rSubStateDwell_ms >= 80.0) THEN
                    bSubstrateClamped := TRUE;
                    iDispenseSubState := 3; (* Thermal Chuck Pre-Heating *)
                ELSIF rSubStateDwell_ms > 500.0 THEN
                    (* Vacuum clamping seal failure *)
                    bSubstrateClamped := FALSE;
                    iPackMlState := 10; (* HOLDING *)
                END_IF;

            3: (* SUBSTATE 3: CHUCK PRE-HEATING DWELL (80.0 deg C) *)
                bDispenseActive := FALSE;
                bCmdChuckVacuumValve := TRUE;
                IF (ABS(rVotedChuckTempZ1_degC - rRecipeChuckTemp_degC) <= 1.8)
                   AND (ABS(rVotedChuckTempZ2_degC - rRecipeChuckTemp_degC) <= 1.8)
                   AND (rChuckTempGradient_degC <= 1.2)
                   AND (rSubStateDwell_ms >= 120.0) THEN
                    iDispenseSubState := 4; (* Global Fiducial Alignment *)
                ELSIF rSubStateDwell_ms > 2500.0 THEN
                    iPackMlState := 10; (* HOLDING *)
                END_IF;

            4: (* SUBSTATE 4: DUAL-CAMERA SUBSTRATE GLOBAL FIDUCIAL ALIGNMENT *)
                bDispenseActive := FALSE;
                bCmdChuckVacuumValve := TRUE;
                rCmdGantryPosX_mm := 50.0 + (rVisionSubstrateOffsetX_um * 0.001);
                rCmdGantryPosY_mm := 50.0 + (rVisionSubstrateOffsetY_um * 0.001);
                IF bVisionFiducialFound AND (rSubStateDwell_ms >= 60.0) THEN
                    iDispenseSubState := 5; (* Die Edge Alignment *)
                ELSIF rSubStateDwell_ms > 1200.0 THEN
                    iPackMlState := 10; (* HOLDING *)
                END_IF;

            5: (* SUBSTATE 5: DIE EDGE SUB-PIXEL ALIGNMENT (dX, dY, dTheta) *)
                bDispenseActive := FALSE;
                bCmdChuckVacuumValve := TRUE;
                IF bVisionDieEdgeDetected AND (rSubStateDwell_ms >= 50.0) THEN
                    iDispenseSubState := 6; (* Laser Warpage Mapping *)
                ELSIF rSubStateDwell_ms > 1000.0 THEN
                    iPackMlState := 10; (* HOLDING *)
                END_IF;

            6: (* SUBSTATE 6: NON-CONTACT LASER PROFILOMETER 5x5 WARPAGE SCAN *)
                bDispenseActive := FALSE;
                bCmdChuckVacuumValve := TRUE;
                IF rSubStateDwell_ms >= 100.0 THEN
                    bWarpageProfileValid := TRUE;
                    iDispenseSubState := 7; (* Purge & Snorkel Tip Clean *)
                END_IF;

            7: (* SUBSTATE 7: NOZZLE TIP SOLVENT PURGE & VACUUM SNORKEL WIPE *)
                bDispenseActive := FALSE;
                bCmdChuckVacuumValve := TRUE;
                IF rSubStateDwell_ms < 40.0 THEN
                    bCmdPurgeSolventValve := TRUE;
                    bCmdVacuumSnorkelWipe := FALSE;
                ELSIF rSubStateDwell_ms < 85.0 THEN
                    bCmdPurgeSolventValve := FALSE;
                    bCmdVacuumSnorkelWipe := TRUE;
                ELSE
                    bCmdPurgeSolventValve := FALSE;
                    bCmdVacuumSnorkelWipe := FALSE;
                    iDispenseSubState := 8; (* Microbalance Calibration *)
                END_IF;

            8: (* SUBSTATE 8: IN-SITU MICROBALANCE DOT MASS CALIBRATION BURST *)
                bDispenseActive := FALSE;
                bCmdChuckVacuumValve := TRUE;
                IF rSubStateDwell_ms < 15.0 THEN
                    rCalibTareMass_mg := rMicrobalanceMass_mg;
                ELSIF rSubStateDwell_ms < 45.0 THEN
                    (* Fire 100-dot burst at 400 Hz *)
                    rCmdPiezoPulseFreq_Hz := 400.0;
                    rCmdPiezoPeakVoltage_V := 120.0;
                    rCmdPiezoPulseWidth_ms := rTrimmedPulseWidth_ms;
                ELSE
                    rCmdPiezoPulseFreq_Hz := 0.0;
                    rCmdPiezoPeakVoltage_V := 0.0;
                    IF bCalibrationComplete AND (rSubStateDwell_ms >= 120.0) THEN
                        iDispenseSubState := 9; (* Approach Dispense Start *)
                    ELSIF rSubStateDwell_ms > 800.0 THEN
                        (* Proceed with nominal calibration *)
                        iDispenseSubState := 9;
                    END_IF;
                END_IF;

            9: (* SUBSTATE 9: GANTRY APPROACH TO DISPENSE START WAYPOINT *)
                bDispenseActive := FALSE;
                bCmdChuckVacuumValve := TRUE;
                rCmdGantryPosX_mm := (rVisionDieCornerX_um * 0.001) - 0.350;
                rCmdGantryPosY_mm := (rVisionDieCornerY_um * 0.001) - 0.350;
                rCmdZVcmCurrent_A := LIMIT(-2.5, ((rRecipeFlyHeight_um + rCmdZFlyHeightOffset_um) - rVotedLaserFlyHeight_um) * 0.012, 2.5);
                IF (rGantryXyFollowErr_um <= 8.0)
                   AND (ABS(rVotedLaserFlyHeight_um - (rRecipeFlyHeight_um + rCmdZFlyHeightOffset_um)) <= 12.0)
                   AND (rSubStateDwell_ms >= 50.0) THEN
                    iDispenseSubState := 10; (* Pass 1 L-Shape Jetting *)
                ELSIF rSubStateDwell_ms > 600.0 THEN
                    iPackMlState := 10; (* HOLDING *)
                END_IF;

            10: (* SUBSTATE 10: PRIMARY DISPENSE PASS 1 - L-SHAPE CAPILLARY JETTING *)
                bDispenseActive := TRUE;
                bCmdChuckVacuumValve := TRUE;
                rCmdPiezoPulseFreq_Hz := rRecipePiezoFreq_Hz;
                rCmdPiezoPeakVoltage_V := 125.0;
                rCmdPiezoPulseWidth_ms := rTrimmedPulseWidth_ms;
                rCmdSyringePress_bar := rTrimmedSyringePress_bar;
                (* Constant velocity trajectory along L-pass perimeter *)
                rCmdGantryPosX_mm := rCmdGantryPosX_mm + (rRecipeDispenseSpeed_mms * 0.001 * rDtMs);
                rCmdZVcmCurrent_A := LIMIT(-2.5, ((rRecipeFlyHeight_um + rCmdZFlyHeightOffset_um) - rVotedLaserFlyHeight_um) * 0.015, 2.5);
                IF rSubStateDwell_ms >= 240.0 THEN
                    bDispenseActive := FALSE;
                    rCmdPiezoPulseFreq_Hz := 0.0;
                    iDispenseSubState := 11; (* Capillary Flow Soak Dwell *)
                END_IF;

            11: (* SUBSTATE 11: CAPILLARY ACTION FLOW SOAK DWELL *)
                bDispenseActive := FALSE;
                bCmdChuckVacuumValve := TRUE;
                rCmdPiezoPulseFreq_Hz := 0.0;
                rCapillaryFlowTimer_ms := rCapillaryFlowTimer_ms + rDtMs;
                (* Maintain heated chuck at 80 deg C to allow surface tension draw under bumps *)
                IF rCapillaryFlowTimer_ms >= 350.0 THEN
                    rCapillaryFlowTimer_ms := 0.0;
                    iDispenseSubState := 12; (* Pass 2 Fillet Jetting *)
                END_IF;

            12: (* SUBSTATE 12: SECONDARY DISPENSE PASS 2 - SEAL & FILLET JETTING *)
                bDispenseActive := TRUE;
                bCmdChuckVacuumValve := TRUE;
                rCmdPiezoPulseFreq_Hz := rRecipePiezoFreq_Hz * 0.75;
                rCmdPiezoPeakVoltage_V := 118.0;
                rCmdPiezoPulseWidth_ms := rTrimmedPulseWidth_ms * 0.90;
                rCmdGantryPosY_mm := rCmdGantryPosY_mm + (rRecipeDispenseSpeed_mms * 0.0008 * rDtMs);
                rCmdZVcmCurrent_A := LIMIT(-2.5, ((rRecipeFlyHeight_um + rCmdZFlyHeightOffset_um) - rVotedLaserFlyHeight_um) * 0.015, 2.5);
                IF rSubStateDwell_ms >= 180.0 THEN
                    bDispenseActive := FALSE;
                    rCmdPiezoPulseFreq_Hz := 0.0;
                    iDispenseSubState := 13; (* Fillet & KOZ Optical Inspection *)
                END_IF;

            13: (* SUBSTATE 13: DUAL-CAMERA FILLET WETTING, VOID & KOZ INSPECTION *)
                bDispenseActive := FALSE;
                bCmdChuckVacuumValve := TRUE;
                (* Inspect capillary underfill fillet geometry *)
                IF (NOT bVisionFilletVoidDetected) AND (NOT bVisionKozViolationDetected)
                   AND (rVisionFilletWidthActual_um >= 200.0) AND (rVisionFilletWidthActual_um <= 450.0) THEN
                    bDieUnderfillPassed := TRUE;
                ELSE
                    bDieUnderfillPassed := FALSE;
                END_IF;
                IF rSubStateDwell_ms >= 75.0 THEN
                    iDispenseSubState := 14; (* Chuck Release *)
                END_IF;

            14: (* SUBSTATE 14: VACUUM CHUCK RELEASE & BLOW-OFF AIR PULSE *)
                bDispenseActive := FALSE;
                bCmdChuckVacuumValve := FALSE;
                bCmdChuckBlowOffValve := TRUE;
                bSubstrateClamped := FALSE;
                rCmdZVcmCurrent_A := LIMIT(-1.5, (1500.0 - rVotedLaserFlyHeight_um) * 0.0085, 1.5);
                IF (rVotedChuckVacPress_kPa >= -10.0) AND (rSubStateDwell_ms >= 60.0) THEN
                    bCmdChuckBlowOffValve := FALSE;
                    iDispenseSubState := 15; (* Outfeed Handshake *)
                END_IF;

            15: (* SUBSTATE 15: SUBSTRATE OUTFEED CONVEYOR HANDSHAKE *)
                bDispenseActive := FALSE;
                bCmdChuckBlowOffValve := FALSE;
                IF rSubStateDwell_ms >= 120.0 THEN
                    iDispenseSubState := 16; (* Log Telemetry & Complete *)
                END_IF;

            16: (* SUBSTATE 16: CYCLE COMPLETION & RE-ARM *)
                bDispenseActive := FALSE;
                iDispenseSubState := 0;
                iPackMlState := 16; (* COMPLETING *)
        END_CASE;

        IF bCmdHold THEN
            iPackMlState := 10; (* HOLDING *)
        END_IF;
        IF bCmdSuspend THEN
            iPackMlState := 13; (* SUSPENDING *)
        END_IF;
        IF bCmdStop THEN
            iPackMlState := 7; (* STOPPING *)
        END_IF;

    7: (* STOPPING *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        bCmdPurgeSolventValve := FALSE;
        bCmdVacuumSnorkelWipe := FALSE;
        rCmdZVcmCurrent_A := LIMIT(-1.5, (1500.0 - rVotedLaserFlyHeight_um) * 0.0085, 1.5);
        IF rStateDwell_ms >= 80.0 THEN
            iPackMlState := 2; (* STOPPED *)
        END_IF;

    8: (* ABORTING *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        rCmdPiezoPeakVoltage_V := 0.0;
        bCmdChuckVacuumValve := FALSE;
        bCmdChuckBlowOffValve := FALSE;
        bCmdPurgeSolventValve := FALSE;
        bCmdVacuumSnorkelWipe := FALSE;
        rCmdNozzleHeaterDuty_pct := 0.0;
        rCmdChuckZone1Duty_pct := 0.0;
        rCmdChuckZone2Duty_pct := 0.0;
        rCmdZVcmCurrent_A := 0.0;
        IF rStateDwell_ms >= 50.0 THEN
            iPackMlState := 9; (* ABORTED *)
        END_IF;

    9: (* ABORTED *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        rCmdPiezoPeakVoltage_V := 0.0;
        rCmdZVcmCurrent_A := 0.0;
        IF bCmdClear AND bSafeAllChannelsOk AND (NOT bSafetyFaultLatched) THEN
            iPackMlState := 1; (* CLEARING *)
        END_IF;

    10: (* HOLDING *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        rCmdZVcmCurrent_A := LIMIT(-1.5, (1500.0 - rVotedLaserFlyHeight_um) * 0.0085, 1.5);
        IF rStateDwell_ms >= 40.0 THEN
            iPackMlState := 11; (* HELD *)
        END_IF;

    11: (* HELD *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        IF bCmdUnhold AND bSafeAllChannelsOk AND (iHighestAlarmPriority <> 1) THEN
            iPackMlState := 12; (* UNHOLDING *)
        END_IF;
        IF bCmdStop THEN
            iPackMlState := 7; (* STOPPING *)
        END_IF;

    12: (* UNHOLDING *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        IF (ABS(rVotedNozzleTemp_degC - rRecipeNozzleTemp_degC) <= 2.0)
           AND (rStateDwell_ms >= 50.0) THEN
            iPackMlState := 6; (* Return to EXECUTE *)
        END_IF;

    13: (* SUSPENDING *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        IF rStateDwell_ms >= 40.0 THEN
            iPackMlState := 5; (* SUSPENDED *)
        END_IF;

    14: (* UNSUSPENDING *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        IF rStateDwell_ms >= 50.0 THEN
            iPackMlState := 6; (* Return to EXECUTE *)
        END_IF;

    15: (* RESETTING *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        bWarpageProfileValid := FALSE;
        bCalibrationComplete := FALSE;
        bDieUnderfillPassed := FALSE;
        IF rStateDwell_ms >= 80.0 THEN
            iPackMlState := 4; (* IDLE *)
        END_IF;

    16: (* COMPLETING *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        IF rStateDwell_ms >= 40.0 THEN
            iPackMlState := 17; (* COMPLETE *)
        END_IF;

    17: (* COMPLETE *)
        bDispenseActive := FALSE;
        rCmdPiezoPulseFreq_Hz := 0.0;
        IF bCmdReset THEN
            iPackMlState := 15; (* RESETTING *)
        ELSIF bCmdStart THEN
            iPackMlState := 6; (* Next substrate EXECUTE *)
        END_IF;
END_CASE;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 24-CHANNEL PROCESS ALARMS WITH DEADBAND HYSTERESIS,  *)
(*          DEBOUNCE TIMERS, PRIORITY ESCALATION, SHELVING & FLOOD SUPPRESSION*)
(* ============================================================================ *)

(* Step 5.1: Map physical & observer variables into ISA-18.2 PV array [1..24] *)
rAlmPv[1]  := rVotedSyringePress_bar;                             (* Syringe fluid delivery pressure high [bar] *)
rAlmPv[2]  := rVotedSyringePress_bar;                             (* Syringe fluid delivery pressure low [bar] *)
rAlmPv[3]  := rVotedNozzleTemp_degC;                              (* Jetting valve nozzle temperature high [deg C] *)
rAlmPv[4]  := rVotedNozzleTemp_degC;                              (* Jetting valve nozzle temperature low [deg C] *)
rAlmPv[5]  := rVotedChuckTempZ1_degC;                             (* Chuck zone 1 temperature high [deg C] *)
rAlmPv[6]  := rVotedChuckTempZ2_degC;                             (* Chuck zone 2 temperature high [deg C] *)
rAlmPv[7]  := rVotedChuckTempZ1_degC;                             (* Chuck zone 1 temperature low [deg C] *)
rAlmPv[8]  := rVotedChuckTempZ2_degC;                             (* Chuck zone 2 temperature low [deg C] *)
rAlmPv[9]  := rVotedChuckVacPress_kPa;                            (* Substrate chuck vacuum suction loss [kPa] *)
rAlmPv[10] := rVotedLaserFlyHeight_um - (rRecipeFlyHeight_um + rCmdZFlyHeightOffset_um); (* Fly-height tracking error [um] *)
rAlmPv[11] := rEstResinViscosity_mPas;                            (* Non-Newtonian resin viscosity high [mPa.s] *)
rAlmPv[12] := rEstResinPotLifeConsumed_pct;                       (* Epoxy syringe pot-life elapsed warning [%] *)
rAlmPv[13] := rCalibMeasuredDotMass_mg;                           (* In-situ microbalance dot burst mass high [mg] *)
rAlmPv[14] := rCalibMeasuredDotMass_mg;                           (* In-situ microbalance dot burst mass low [mg] *)
rAlmPv[15] := rChuckTempGradient_degC;                            (* Chuck thermal gradient zone 1 - zone 2 [deg C] *)
rAlmPv[16] := rGantryXyFollowErr_um;                              (* Linear gantry 2D planar tracking error [um] *)
rAlmPv[17] := rCmdZVcmCurrent_A;                                  (* Z voice coil positioning motor drive current [A] *)
rAlmPv[18] := rCmdPiezoPulseFreq_Hz;                              (* Piezoelectric valve pulse rate [Hz] *)
IF bVisionFiducialFound THEN rAlmPv[19] := 1.0; ELSE rAlmPv[19] := 0.0; END_IF; (* Fiducial detection flag [-] *)
rAlmPv[20] := rVisionSubstrateOffsetX_um;                         (* Vision global substrate alignment error X [um] *)
rAlmPv[21] := rVisionFilletWidthActual_um;                        (* Underfill capillary fillet wetting width [um] *)
IF bVisionFilletVoidDetected THEN rAlmPv[22] := 1.0; ELSE rAlmPv[22] := 0.0; END_IF; (* Fillet void fault [-] *)
IF bVisionKozViolationDetected THEN rAlmPv[23] := 1.0; ELSE rAlmPv[23] := 0.0; END_IF; (* KOZ epoxy bleedout breach [-] *)
IF bPurgeExhaustAirflowSwitch THEN rAlmPv[24] := 1.0; ELSE rAlmPv[24] := 0.0; END_IF; (* Purge exhaust airflow switch [-] *)

(* Step 5.2: Evaluate all 24 ISA-18.2 channels with hysteresis, debounce & escalation *)
iActiveAlarmCount := 0;
iHighestAlarmPriority := 0;

FOR iIdx := 1 TO 24 DO
    (* Shelving toggle and 600-second auto-unshelve timer *)
    IF bAlarmShelveCmd AND (iAlmBasePriority[iIdx] >= 3) THEN
        bAlmShelved[iIdx] := TRUE;
        rAlmShelveTimer_s[iIdx] := 600.0;
    END_IF;
    IF bAlmShelved[iIdx] THEN
        rAlmShelveTimer_s[iIdx] := rAlmShelveTimer_s[iIdx] - rDtSec;
        IF rAlmShelveTimer_s[iIdx] <= 0.0 THEN
            bAlmShelved[iIdx] := FALSE;
            rAlmShelveTimer_s[iIdx] := 0.0;
        END_IF;
    END_IF;

    (* HH Evaluation with Hysteresis & On-Delay Debounce *)
    IF rAlmPv[iIdx] >= rAlmHH[iIdx] THEN
        rAlmTimerHH_ms[iIdx] := rAlmTimerHH_ms[iIdx] + rDtMs;
        IF rAlmTimerHH_ms[iIdx] >= rAlmDebounceSet_ms[iIdx] THEN
            bAlmStateHH[iIdx] := TRUE;
        END_IF;
    ELSIF rAlmPv[iIdx] <= (rAlmHH[iIdx] - rAlmHyst[iIdx]) THEN
        rAlmTimerHH_ms[iIdx] := 0.0;
        bAlmStateHH[iIdx] := FALSE;
    END_IF;

    (* H Evaluation with Hysteresis & On-Delay Debounce *)
    IF rAlmPv[iIdx] >= rAlmH[iIdx] THEN
        rAlmTimerH_ms[iIdx] := rAlmTimerH_ms[iIdx] + rDtMs;
        IF rAlmTimerH_ms[iIdx] >= rAlmDebounceSet_ms[iIdx] THEN
            bAlmStateH[iIdx] := TRUE;
        END_IF;
    ELSIF rAlmPv[iIdx] <= (rAlmH[iIdx] - rAlmHyst[iIdx]) THEN
        rAlmTimerH_ms[iIdx] := 0.0;
        bAlmStateH[iIdx] := FALSE;
    END_IF;

    (* L Evaluation with Hysteresis & On-Delay Debounce *)
    IF rAlmPv[iIdx] <= rAlmL[iIdx] THEN
        rAlmTimerL_ms[iIdx] := rAlmTimerL_ms[iIdx] + rDtMs;
        IF rAlmTimerL_ms[iIdx] >= rAlmDebounceSet_ms[iIdx] THEN
            bAlmStateL[iIdx] := TRUE;
        END_IF;
    ELSIF rAlmPv[iIdx] >= (rAlmL[iIdx] + rAlmHyst[iIdx]) THEN
        rAlmTimerL_ms[iIdx] := 0.0;
        bAlmStateL[iIdx] := FALSE;
    END_IF;

    (* LL Evaluation with Hysteresis & On-Delay Debounce *)
    IF rAlmPv[iIdx] <= rAlmLL[iIdx] THEN
        rAlmTimerLL_ms[iIdx] := rAlmTimerLL_ms[iIdx] + rDtMs;
        IF rAlmTimerLL_ms[iIdx] >= rAlmDebounceSet_ms[iIdx] THEN
            bAlmStateLL[iIdx] := TRUE;
        END_IF;
    ELSIF rAlmPv[iIdx] >= (rAlmLL[iIdx] + rAlmHyst[iIdx]) THEN
        rAlmTimerLL_ms[iIdx] := 0.0;
        bAlmStateLL[iIdx] := FALSE;
    END_IF;

    (* State-dependent suppression: inhibit active-dispense alarms when not dispensing *)
    IF (iPackMlState <> 6) AND ((iIdx = 10) OR (iIdx = 13) OR (iIdx = 14) OR (iIdx = 16) OR (iIdx = 21)) THEN
        bAlmStateHH[iIdx] := FALSE;
        bAlmStateH[iIdx]  := FALSE;
        bAlmStateL[iIdx]  := FALSE;
        bAlmStateLL[iIdx] := FALSE;
    END_IF;

    (* Latch, Acknowledge, Priority Escalation & First-Out Capture *)
    IF (bAlmStateHH[iIdx] OR bAlmStateH[iIdx] OR bAlmStateL[iIdx] OR bAlmStateLL[iIdx]) AND (NOT bAlmShelved[iIdx]) THEN
        IF NOT bAlmLatched[iIdx] THEN
            bAlmLatched[iIdx] := TRUE;
            bAlmAcked[iIdx] := FALSE;
            IF iFirstOutAlarmId = 0 THEN
                iFirstOutAlarmId := iIdx;
            END_IF;
        END_IF;
        rAlmActiveDur_ms[iIdx] := rAlmActiveDur_ms[iIdx] + rDtMs;
        (* Escalate priority by 1 level if unacknowledged > 5000 ms *)
        IF (rAlmActiveDur_ms[iIdx] > 5000.0) AND (NOT bAlmAcked[iIdx]) AND (iAlmBasePriority[iIdx] > 1) THEN
            iAlmEffPriority[iIdx] := iAlmBasePriority[iIdx] - 1;
        ELSE
            iAlmEffPriority[iIdx] := iAlmBasePriority[iIdx];
        END_IF;
        iActiveAlarmCount := iActiveAlarmCount + 1;
        IF (iHighestAlarmPriority = 0) OR (iAlmEffPriority[iIdx] < iHighestAlarmPriority) THEN
            iHighestAlarmPriority := iAlmEffPriority[iIdx];
        END_IF;
    ELSE
        rAlmActiveDur_ms[iIdx] := 0.0;
        iAlmEffPriority[iIdx] := iAlmBasePriority[iIdx];
        IF bAlarmAckCmd THEN
            bAlmLatched[iIdx] := FALSE;
            bAlmAcked[iIdx] := TRUE;
        END_IF;
    END_IF;
    IF bAlarmAckCmd THEN
        bAlmAcked[iIdx] := TRUE;
    END_IF;
END_FOR;

IF bAlarmAckCmd AND (iActiveAlarmCount = 0) THEN
    iFirstOutAlarmId := 0;
END_IF;
bAlarmFloodSuppressed := (iActiveAlarmCount >= 8);

(* ============================================================================ *)
(* PHASE 5B: ROLLING 50-DEVICE SPC BUFFER & Cpk / WESTERN ELECTRIC ENGINE       *)
(* ============================================================================ *)
IF (iPackMlState = 6) AND (iDispenseSubState = 16) AND (rSubStateDwell_ms <= rDtMs) THEN
    bSpcTriggerSample := TRUE;
END_IF;

IF bSpcTriggerSample THEN
    bSpcTriggerSample := FALSE;
    rSpcBufDotMass[iSpcWriteIdx]      := rEstDotMass_mg;
    rSpcBufFilletWidth[iSpcWriteIdx]  := rVisionFilletWidthActual_um;
    rSpcBufChuckTemp[iSpcWriteIdx]    := rVotedChuckTempZ1_degC;
    rSpcBufNozzleTemp[iSpcWriteIdx]   := rVotedNozzleTemp_degC;
    rSpcBufSyringePress[iSpcWriteIdx] := rVotedSyringePress_bar;
    rSpcBufFlyHeight[iSpcWriteIdx]    := rVotedLaserFlyHeight_um;

    IF iSpcSampleCount < 50 THEN
        iSpcSampleCount := iSpcSampleCount + 1;
    END_IF;
    iSpcWriteIdx := iSpcWriteIdx + 1;
    IF iSpcWriteIdx > 50 THEN
        iSpcWriteIdx := 1;
    END_IF;

    (* Compute Mean, Variance, StdDev (Newton-Raphson SQRT), Cp & Cpk for 6 CTQs *)
    (* CTQ 1: Droplet Mass [mg] *)
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + rSpcBufDotMass[iIdx];
    END_FOR;
    rSpcMean[1] := rTmpVal / 50.0;
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + ((rSpcBufDotMass[iIdx] - rSpcMean[1]) * (rSpcBufDotMass[iIdx] - rSpcMean[1]));
    END_FOR;
    rTmpVal := MAX(1.0E-6, rTmpVal / 49.0);
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.001 THEN rSqrtGuess := 0.001; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSpcStdDev[1] := MAX(0.00001, rSqrtGuess);
    rSpcCp[1] := (rSpcUsl[1] - rSpcLsl[1]) / (6.0 * rSpcStdDev[1]);
    rSpcCpk[1] := MIN((rSpcUsl[1] - rSpcMean[1]) / (3.0 * rSpcStdDev[1]), (rSpcMean[1] - rSpcLsl[1]) / (3.0 * rSpcStdDev[1]));

    (* Western Electric Rule 1 (>3 sigma outlier detection) *)
    iSpcWeRuleViolation[1] := 0;
    IF ABS(rSpcBufDotMass[iSpcWriteIdx] - rSpcMean[1]) > (3.0 * rSpcStdDev[1]) THEN
        iSpcWeRuleViolation[1] := iSpcWeRuleViolation[1] + 1;
    END_IF;

    (* CTQ 2: Underfill Fillet Width [um] *)
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + rSpcBufFilletWidth[iIdx];
    END_FOR;
    rSpcMean[2] := rTmpVal / 50.0;
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + ((rSpcBufFilletWidth[iIdx] - rSpcMean[2]) * (rSpcBufFilletWidth[iIdx] - rSpcMean[2]));
    END_FOR;
    rTmpVal := MAX(1.0E-6, rTmpVal / 49.0);
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.001 THEN rSqrtGuess := 0.001; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSpcStdDev[2] := MAX(0.00001, rSqrtGuess);
    rSpcCp[2] := (rSpcUsl[2] - rSpcLsl[2]) / (6.0 * rSpcStdDev[2]);
    rSpcCpk[2] := MIN((rSpcUsl[2] - rSpcMean[2]) / (3.0 * rSpcStdDev[2]), (rSpcMean[2] - rSpcLsl[2]) / (3.0 * rSpcStdDev[2]));

    (* Western Electric Rule 1 (>3 sigma outlier detection) *)
    iSpcWeRuleViolation[2] := 0;
    IF ABS(rSpcBufFilletWidth[iSpcWriteIdx] - rSpcMean[2]) > (3.0 * rSpcStdDev[2]) THEN
        iSpcWeRuleViolation[2] := iSpcWeRuleViolation[2] + 1;
    END_IF;

    (* CTQ 3: Chuck Zone 1 Temperature [deg C] *)
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + rSpcBufChuckTemp[iIdx];
    END_FOR;
    rSpcMean[3] := rTmpVal / 50.0;
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + ((rSpcBufChuckTemp[iIdx] - rSpcMean[3]) * (rSpcBufChuckTemp[iIdx] - rSpcMean[3]));
    END_FOR;
    rTmpVal := MAX(1.0E-6, rTmpVal / 49.0);
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.001 THEN rSqrtGuess := 0.001; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSpcStdDev[3] := MAX(0.00001, rSqrtGuess);
    rSpcCp[3] := (rSpcUsl[3] - rSpcLsl[3]) / (6.0 * rSpcStdDev[3]);
    rSpcCpk[3] := MIN((rSpcUsl[3] - rSpcMean[3]) / (3.0 * rSpcStdDev[3]), (rSpcMean[3] - rSpcLsl[3]) / (3.0 * rSpcStdDev[3]));

    (* Western Electric Rule 1 (>3 sigma outlier detection) *)
    iSpcWeRuleViolation[3] := 0;
    IF ABS(rSpcBufChuckTemp[iSpcWriteIdx] - rSpcMean[3]) > (3.0 * rSpcStdDev[3]) THEN
        iSpcWeRuleViolation[3] := iSpcWeRuleViolation[3] + 1;
    END_IF;

    (* CTQ 4: Nozzle Body Temperature [deg C] *)
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + rSpcBufNozzleTemp[iIdx];
    END_FOR;
    rSpcMean[4] := rTmpVal / 50.0;
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + ((rSpcBufNozzleTemp[iIdx] - rSpcMean[4]) * (rSpcBufNozzleTemp[iIdx] - rSpcMean[4]));
    END_FOR;
    rTmpVal := MAX(1.0E-6, rTmpVal / 49.0);
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.001 THEN rSqrtGuess := 0.001; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSpcStdDev[4] := MAX(0.00001, rSqrtGuess);
    rSpcCp[4] := (rSpcUsl[4] - rSpcLsl[4]) / (6.0 * rSpcStdDev[4]);
    rSpcCpk[4] := MIN((rSpcUsl[4] - rSpcMean[4]) / (3.0 * rSpcStdDev[4]), (rSpcMean[4] - rSpcLsl[4]) / (3.0 * rSpcStdDev[4]));

    (* Western Electric Rule 1 (>3 sigma outlier detection) *)
    iSpcWeRuleViolation[4] := 0;
    IF ABS(rSpcBufNozzleTemp[iSpcWriteIdx] - rSpcMean[4]) > (3.0 * rSpcStdDev[4]) THEN
        iSpcWeRuleViolation[4] := iSpcWeRuleViolation[4] + 1;
    END_IF;

    (* CTQ 5: Syringe Delivery Pressure [bar] *)
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + rSpcBufSyringePress[iIdx];
    END_FOR;
    rSpcMean[5] := rTmpVal / 50.0;
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + ((rSpcBufSyringePress[iIdx] - rSpcMean[5]) * (rSpcBufSyringePress[iIdx] - rSpcMean[5]));
    END_FOR;
    rTmpVal := MAX(1.0E-6, rTmpVal / 49.0);
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.001 THEN rSqrtGuess := 0.001; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSpcStdDev[5] := MAX(0.00001, rSqrtGuess);
    rSpcCp[5] := (rSpcUsl[5] - rSpcLsl[5]) / (6.0 * rSpcStdDev[5]);
    rSpcCpk[5] := MIN((rSpcUsl[5] - rSpcMean[5]) / (3.0 * rSpcStdDev[5]), (rSpcMean[5] - rSpcLsl[5]) / (3.0 * rSpcStdDev[5]));

    (* Western Electric Rule 1 (>3 sigma outlier detection) *)
    iSpcWeRuleViolation[5] := 0;
    IF ABS(rSpcBufSyringePress[iSpcWriteIdx] - rSpcMean[5]) > (3.0 * rSpcStdDev[5]) THEN
        iSpcWeRuleViolation[5] := iSpcWeRuleViolation[5] + 1;
    END_IF;

    (* CTQ 6: Laser Fly-Height Standoff [um] *)
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + rSpcBufFlyHeight[iIdx];
    END_FOR;
    rSpcMean[6] := rTmpVal / 50.0;
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + ((rSpcBufFlyHeight[iIdx] - rSpcMean[6]) * (rSpcBufFlyHeight[iIdx] - rSpcMean[6]));
    END_FOR;
    rTmpVal := MAX(1.0E-6, rTmpVal / 49.0);
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.001 THEN rSqrtGuess := 0.001; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSpcStdDev[6] := MAX(0.00001, rSqrtGuess);
    rSpcCp[6] := (rSpcUsl[6] - rSpcLsl[6]) / (6.0 * rSpcStdDev[6]);
    rSpcCpk[6] := MIN((rSpcUsl[6] - rSpcMean[6]) / (3.0 * rSpcStdDev[6]), (rSpcMean[6] - rSpcLsl[6]) / (3.0 * rSpcStdDev[6]));

    (* Western Electric Rule 1 (>3 sigma outlier detection) *)
    iSpcWeRuleViolation[6] := 0;
    IF ABS(rSpcBufFlyHeight[iSpcWriteIdx] - rSpcMean[6]) > (3.0 * rSpcStdDev[6]) THEN
        iSpcWeRuleViolation[6] := iSpcWeRuleViolation[6] + 1;
    END_IF;

    rDotMassCpk     := rSpcCpk[1];
    rFilletWidthCpk := rSpcCpk[2];
END_IF;

(* Process Lot-Hold Interlock on Critical Alarms or Severe Cpk Degradation *)
IF (iHighestAlarmPriority = 1) OR bVisionFilletVoidDetected OR bVisionKozViolationDetected
   OR (rSpcCpk[1] < 1.00) OR (rSpcCpk[2] < 1.00) THEN
    bProcessHoldReq := TRUE;
ELSIF bCmdClear THEN
    bProcessHoldReq := FALSE;
END_IF;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CAT 4 / PL e    *)
(*          DUAL-CHANNEL INTERLOCKS, EDM FEEDBACK, STO & HEATER/VALVE CUTOUT   *)
(* ============================================================================ *)

(* Step 6.1: Dual-Channel E-Stop Discrepancy Supervision (Max 10.0 ms) *)
IF bSafetyEStopChA <> bSafetyEStopChB THEN
    rSafeEStopDisc_ms := rSafeEStopDisc_ms + rDtMs;
ELSE
    rSafeEStopDisc_ms := 0.0;
END_IF;
IF (NOT bSafetyEStopChA) OR (NOT bSafetyEStopChB) OR (rSafeEStopDisc_ms >= 10.0) THEN
    bSafeEStopHealthy := FALSE;
ELSE
    bSafeEStopHealthy := TRUE;
END_IF;

(* Step 6.2: Dual-Channel Infeed Safety Light Curtain OSSD Supervision *)
IF bSafetyCurtainChA <> bSafetyCurtainChB THEN
    rSafeCurtainDisc_ms := rSafeCurtainDisc_ms + rDtMs;
ELSE
    rSafeCurtainDisc_ms := 0.0;
END_IF;
IF (NOT bSafetyCurtainChA) OR (NOT bSafetyCurtainChB) OR (rSafeCurtainDisc_ms >= 10.0) THEN
    bSafeCurtainHealthy := FALSE;
ELSE
    bSafeCurtainHealthy := TRUE;
END_IF;

(* Step 6.3: Enclosure Protective Door Interlock Dual-Channel Supervision *)
IF bSafetyDoorInterlockChA <> bSafetyDoorInterlockChB THEN
    rSafeDoorDisc_ms := rSafeDoorDisc_ms + rDtMs;
ELSE
    rSafeDoorDisc_ms := 0.0;
END_IF;
IF (NOT bSafetyDoorInterlockChA) OR (NOT bSafetyDoorInterlockChB) OR (rSafeDoorDisc_ms >= 15.0) THEN
    bSafeDoorHealthy := FALSE;
ELSE
    bSafeDoorHealthy := TRUE;
END_IF;

(* Step 6.4: Vacuum Clamp Hold & Purge Solvent Exhaust Ventilation Interlocks *)
IF (bDispenseActive AND (NOT bChuckVacuumHoldingOk)) OR (NOT bPurgeExhaustAirflowSwitch) OR (NOT bSyringeSafePressureSwitch) THEN
    bSafeVacExhaustHealthy := FALSE;
ELSE
    bSafeVacExhaustHealthy := TRUE;
END_IF;
bSafeVacuumInterlockOk := bSafeVacExhaustHealthy;

(* Step 6.5: Substrate Chuck 80 deg C Thermal Runaway Interlock *)
IF (rVotedChuckTempZ1_degC > 125.0) OR (rVotedChuckTempZ2_degC > 125.0) OR (rVotedNozzleTemp_degC > 85.0)
   OR bTmrChuckTempZ1AllFault OR bTmrChuckTempZ2AllFault OR bTmrNozzleTempAllFault THEN
    bSafeThermalHealthy := FALSE;
ELSE
    IF (rVotedChuckTempZ1_degC < 110.0) AND (rVotedChuckTempZ2_degC < 110.0) AND (rVotedNozzleTemp_degC < 75.0) THEN
        bSafeThermalHealthy := TRUE;
    END_IF;
END_IF;

(* Step 6.6: External Device Monitoring (EDM) Contactor Mirror Verification *)
IF bSafetyStoActive AND (NOT bEdmContactorFbk) THEN
    rSafeEdmWatchdog_ms := rSafeEdmWatchdog_ms + rDtMs;
ELSE
    rSafeEdmWatchdog_ms := 0.0;
END_IF;

(* Step 6.7: Cat 4 Safety Fault Latching & Trailing-Edge Reset Handshake *)
IF (NOT bSafeEStopHealthy) OR (NOT bSafeCurtainHealthy) OR (NOT bSafeDoorHealthy)
   OR (NOT bSafeVacExhaustHealthy) OR (NOT bSafeThermalHealthy) OR (rSafeEdmWatchdog_ms >= 25.0) THEN
    IF NOT bSafetyFaultLatched THEN
        diSafetyTripCount := diSafetyTripCount + 1;
    END_IF;
    bSafetyFaultLatched := TRUE;
END_IF;

(* Trailing-edge reset required (TRUE -> FALSE) after all channels healthy *)
IF bSafePrevResetBtn AND (NOT bSafetyResetCmd) THEN
    IF bSafeEStopHealthy AND bSafeCurtainHealthy AND bSafeDoorHealthy
       AND bSafeVacExhaustHealthy AND bSafeThermalHealthy AND bEdmContactorFbk THEN
        bSafetyFaultLatched := FALSE;
    END_IF;
END_IF;
bSafePrevResetBtn := bSafetyResetCmd;

bSafeAllChannelsOk := bSafeEStopHealthy AND bSafeCurtainHealthy AND bSafeDoorHealthy
                      AND bSafeVacExhaustHealthy AND bSafeThermalHealthy AND (NOT bSafetyFaultLatched);
bSafetySystemOk := bSafeAllChannelsOk;

(* Step 6.8: Deterministic Safe State Enforcement (STO + Heater/Piezo Cutout) *)
IF NOT bSafeAllChannelsOk THEN
    bSafetyStoActive := TRUE;
    bSafeTorqueOffActive := TRUE;
    rCmdZVcmCurrent_A := 0.0;
    rCmdPiezoPulseFreq_Hz := 0.0;
    rCmdPiezoPeakVoltage_V := 0.0;
    rCmdSyringePress_bar := 0.0;
    rCmdNozzleHeaterDuty_pct := 0.0;
    rCmdChuckZone1Duty_pct := 0.0;
    rCmdChuckZone2Duty_pct := 0.0;
    bCmdChuckVacuumValve := FALSE;
    bCmdPurgeSolventValve := FALSE;
    bCmdVacuumSnorkelWipe := FALSE;
ELSE
    bSafetyStoActive := (iPackMlState = 2) OR (iPackMlState = 8) OR (iPackMlState = 9);
    bSafeTorqueOffActive := bSafetyStoActive;
END_IF;

(* ============================================================================ *)
(* PHASE 7: 32-BIT BIT-PACKED TELEMETRY, CYCLE HISTOGRAMS & OEE DIAGNOSTICS     *)
(* ============================================================================ *)

(* Step 7.1: Cycle-Time Performance Histogram Binning on Substrate Completion *)
IF (iPackMlState = 6) AND (iDispenseSubState = 16) AND (rSubStateDwell_ms <= rDtMs) THEN
    IF rLastCycleTime_ms < 1800.0 THEN
        diCycleHistBin0_Fast := diCycleHistBin0_Fast + 1;
    ELSIF rLastCycleTime_ms <= 2500.0 THEN
        diCycleHistBin1_Nom := diCycleHistBin1_Nom + 1;
    ELSIF rLastCycleTime_ms <= 3500.0 THEN
        diCycleHistBin2_Slow := diCycleHistBin2_Slow + 1;
    ELSE
        diCycleHistBin3_Fault := diCycleHistBin3_Fault + 1;
    END_IF;
END_IF;

(* Step 7.2: Real-Time OEE (Availability x Performance x Quality) [%] *)
IF rPlannedProdTime_s > 0.1 THEN
    rOeeAvailability := LIMIT(0.0, rActualRunTime_s / rPlannedProdTime_s, 1.0);
ELSE
    rOeeAvailability := 0.0;
END_IF;
IF rTargetRate_units_min > 0.5 THEN
    rOeePerformance := LIMIT(0.0, rActualRate_units_min / rTargetRate_units_min, 1.0);
ELSE
    rOeePerformance := 0.0;
END_IF;
IF (diGoodUnitsCount + diDefectUnitsCount) > 0 THEN
    rOeeQuality := LIMIT(0.0, DINT_TO_REAL(diGoodUnitsCount) / DINT_TO_REAL(diGoodUnitsCount + diDefectUnitsCount), 1.0);
ELSE
    rOeeQuality := 1.0;
END_IF;
rOeeOverall_pct := rOeeAvailability * rOeePerformance * rOeeQuality * 100.0;

(* Step 7.3: Pack 32-bit Status Register 1 (dwStatusWord01: PackML & Substates) *)
dwTelemetryWord0 := DINT_TO_DWORD(INT_TO_DINT(iPackMlState) AND 16#0000001F);
dwTelemetryWord0 := dwTelemetryWord0 OR SHL(DINT_TO_DWORD(INT_TO_DINT(iDispenseSubState) AND 16#0000001F), 5);
IF bEnable               THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00000400; END_IF;
IF bSafeAllChannelsOk    THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00000800; END_IF;
IF bSafetyStoActive      THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00001000; END_IF;
IF bSubstrateClamped     THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00002000; END_IF;
IF bWarpageProfileValid  THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00004000; END_IF;
IF bCalibrationComplete  THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00008000; END_IF;
IF bDieUnderfillPassed   THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00010000; END_IF;
IF bDispenseActive       THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00020000; END_IF;
IF bCellReady            THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00040000; END_IF;
IF bProcessHoldReq       THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00080000; END_IF;
IF bMpcConverged         THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00100000; END_IF;
IF bMpcBumplessTrack     THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00200000; END_IF;
dwStatusWord01 := dwTelemetryWord0;

(* Step 7.4: Pack 32-bit Alarm Register 1 (dwAlarmWord01: ISA-18.2 Active Alarms) *)
dwTelemetryWord1 := 16#00000000;
FOR iIdx := 1 TO 24 DO
    IF bAlmStateHH[iIdx] OR bAlmStateH[iIdx] OR bAlmStateL[iIdx] OR bAlmStateLL[iIdx] THEN
        dwTelemetryWord1 := dwTelemetryWord1 OR SHL(DWORD#1, iIdx - 1);
    END_IF;
END_FOR;
IF bAlarmFloodSuppressed THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#80000000; END_IF;
dwTelemetryWord1 := dwTelemetryWord1 OR SHL(DINT_TO_DWORD(INT_TO_DINT(iFirstOutAlarmId) AND 16#0000001F), 24);
dwAlarmWord01 := dwTelemetryWord1;

(* Step 7.5: Pack 32-bit Status Register 2 (dwStatusWord02: TMR Degradation & Observers) *)
dwTelemetryWord2 := iTmrDegradedMask;
IF rInnovNormSq > 75.0               THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#01000000; END_IF;
IF bVisionFilletVoidDetected         THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#02000000; END_IF;
IF bVisionKozViolationDetected       THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#04000000; END_IF;
IF rEstResinPotLifeConsumed_pct > 90.0 THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#08000000; END_IF;
dwStatusWord02 := dwTelemetryWord2;

(* Step 7.6: Pack 32-bit Alarm Register 2 (dwAlarmUnackWord01: Unacknowledged Alarms) *)
dwTelemetryWord3 := 16#00000000;
FOR iIdx := 1 TO 24 DO
    IF bAlmLatched[iIdx] AND (NOT bAlmAcked[iIdx]) THEN
        dwTelemetryWord3 := dwTelemetryWord3 OR SHL(DWORD#1, iIdx - 1);
    END_IF;
END_FOR;
dwTelemetryWord3 := dwTelemetryWord3 OR SHL(DINT_TO_DWORD(INT_TO_DINT(iHighestAlarmPriority) AND 16#0000000F), 24);
dwAlarmUnackWord01 := dwTelemetryWord3;

END_FUNCTION_BLOCK