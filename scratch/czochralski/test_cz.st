FUNCTION_BLOCK FB_Semiconductor_Czochralski_12InchIngotPuller
(*
=========================================================================================
  LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - ADVANCED SEMICONDUCTOR SYNTHETIC DATASET
  SYSTEM: AUTOMATED 12-INCH (300 mm) MONOCRYSTALLINE SILICON CZOCHRALSKI INGOT PULLER
  STANDARDS: IEC 61131-3, ANSI/ISA-18.2, ISO 13849-1 Cat 4 / PL e, SEMI E10, SEMI E30 (GEM)
  THERMODYNAMIC DOMAIN: HIGH-VACUUM CZOCHRALSKI INDUCTION/GRAPHITE RESISTANCE MELT DYNAMICS
  MATHEMATICAL CORE: 8x8 DISCRETE STATE-SPACE STEFAN-MULLINS OBSERVER, UNROLLED RECEDING-HORIZON
                     MODEL PREDICTIVE CONTROL (MPC N=8, 2 PGD ITERATIONS), 2oo3 TMR DISCREPANCY
                     VOTING (7 SENSOR TRIADS), 17-STAGE PACKML FSM WITH 12 UNROLLED GROWTH PHASES
=========================================================================================
*)

VAR_INPUT
    (* --- SYSTEM MASTER SUPERVISION & PERMISSIVES --- *)
    bMasterEnable                 : BOOL;        (* System master execution enable permissive [1=Enable, 0=Inhibit] *)
    bMasterReset                  : BOOL;        (* System global fault and alarm acknowledge reset [pulse] *)
    bAutoModeSelected             : BOOL;        (* Operating mode selection [1=Automated Growth, 0=Manual Maintenance] *)
    bRecipeStartCommand           : BOOL;        (* Operator or MES trigger to begin crystal pulling recipe [pulse] *)
    bRecipeAbortCommand           : BOOL;        (* Emergency or operator abort command [pulse] *)
    bEmergencyStopChannelA        : BOOL;        (* Dual-channel hardware E-stop loop Channel A [0=Tripped, 1=Healthy] *)
    bEmergencyStopChannelB        : BOOL;        (* Dual-channel hardware E-stop loop Channel B [0=Tripped, 1=Healthy] *)
    bUpperChamberInterlockChA     : BOOL;        (* Isolation gate valve safety interlock switch Ch A [0=Open, 1=Locked] *)
    bUpperChamberInterlockChB     : BOOL;        (* Isolation gate valve safety interlock switch Ch B [0=Open, 1=Locked] *)
    bFurnacePurgePermissive       : BOOL;        (* Argon line pressure and exhaust permissive [1=Permitted] *)

    (* --- SENSOR TRIAD 1: MELT SURFACE OPTICAL TWO-COLOR PYROMETERS --- *)
    rPyrometerMeltTemp_ChA        : REAL;        (* Dual-color infrared pyrometer Head A reading [deg C] *)
    rPyrometerMeltTemp_ChB        : REAL;        (* Dual-color infrared pyrometer Head B reading [deg C] *)
    rPyrometerMeltTemp_ChC        : REAL;        (* Dual-color infrared pyrometer Head C reading [deg C] *)
    rPyrometerSignalIntensity_ChA : REAL;        (* Optical signal intensity Head A [0.0..100.0 %] *)
    rPyrometerSignalIntensity_ChB : REAL;        (* Optical signal intensity Head B [0.0..100.0 %] *)
    rPyrometerSignalIntensity_ChC : REAL;        (* Optical signal intensity Head C [0.0..100.0 %] *)
    bPyrometerOpticalFault_ChA    : BOOL;        (* Optical obstruction / soot detection Head A [1=Fault] *)
    bPyrometerOpticalFault_ChB    : BOOL;        (* Optical obstruction / soot detection Head B [1=Fault] *)
    bPyrometerOpticalFault_ChC    : BOOL;        (* Optical obstruction / soot detection Head C [1=Fault] *)

    (* --- SENSOR TRIAD 2: GRAPHITE RESISTANCE HEATER TOP ZONE THERMOCOUPLES (TYPE B) --- *)
    rHeaterTempTop_ChA            : REAL;        (* Top heater zone Type B thermocouple Ch A [deg C] *)
    rHeaterTempTop_ChB            : REAL;        (* Top heater zone Type B thermocouple Ch B [deg C] *)
    rHeaterTempTop_ChC            : REAL;        (* Top heater zone Type B thermocouple Ch C [deg C] *)
    bHeaterTopTcBurnout_ChA       : BOOL;        (* Top zone TC wire burnout alarm Ch A [1=Alarm] *)
    bHeaterTopTcBurnout_ChB       : BOOL;        (* Top zone TC wire burnout alarm Ch B [1=Alarm] *)
    bHeaterTopTcBurnout_ChC       : BOOL;        (* Top zone TC wire burnout alarm Ch C [1=Alarm] *)

    (* --- SENSOR TRIAD 3: GRAPHITE RESISTANCE HEATER MID CORE THERMOCOUPLES (TYPE B) --- *)
    rHeaterTempMid_ChA            : REAL;        (* Middle heater core Type B thermocouple Ch A [deg C] *)
    rHeaterTempMid_ChB            : REAL;        (* Middle heater core Type B thermocouple Ch B [deg C] *)
    rHeaterTempMid_ChC            : REAL;        (* Middle heater core Type B thermocouple Ch C [deg C] *)
    bHeaterTcBurnout_ChA          : BOOL;        (* Middle core TC wire burnout alarm Ch A [1=Alarm] *)
    bHeaterTcBurnout_ChB          : BOOL;        (* Middle core TC wire burnout alarm Ch B [1=Alarm] *)
    bHeaterTcBurnout_ChC          : BOOL;        (* Middle core TC wire burnout alarm Ch C [1=Alarm] *)

    (* --- SENSOR TRIAD 4: GRAPHITE RESISTANCE HEATER BOTTOM ZONE THERMOCOUPLES (TYPE B) --- *)
    rHeaterTempBot_ChA            : REAL;        (* Bottom heater zone Type B thermocouple Ch A [deg C] *)
    rHeaterTempBot_ChB            : REAL;        (* Bottom heater zone Type B thermocouple Ch B [deg C] *)
    rHeaterTempBot_ChC            : REAL;        (* Bottom heater zone Type B thermocouple Ch C [deg C] *)
    bHeaterBotTcBurnout_ChA       : BOOL;        (* Bottom zone TC wire burnout alarm Ch A [1=Alarm] *)
    bHeaterBotTcBurnout_ChB       : BOOL;        (* Bottom zone TC wire burnout alarm Ch B [1=Alarm] *)
    bHeaterBotTcBurnout_ChC       : BOOL;        (* Bottom zone TC wire burnout alarm Ch C [1=Alarm] *)

    (* --- SENSOR TRIAD 5: VACUUM CAPACITANCE DIAPHRAGM GAUGES --- *)
    rChamberVacuum_ChA            : REAL;        (* Vacuum capacitance manometer transducer Ch A [mbar] *)
    rChamberVacuum_ChB            : REAL;        (* Vacuum capacitance manometer transducer Ch B [mbar] *)
    rChamberVacuum_ChC            : REAL;        (* Vacuum capacitance manometer transducer Ch C [mbar] *)
    bVacuumGaugeHealthy_ChA       : BOOL;        (* Vacuum transducer Ch A self-diagnostics healthy [1=Healthy] *)
    bVacuumGaugeHealthy_ChB       : BOOL;        (* Vacuum transducer Ch B self-diagnostics healthy [1=Healthy] *)
    bVacuumGaugeHealthy_ChC       : BOOL;        (* Vacuum transducer Ch C self-diagnostics healthy [1=Healthy] *)

    (* --- SENSOR TRIAD 6: SEED PULL LIFT LINEAR OPTICAL ENCODERS --- *)
    rSeedLiftPos_ChA              : REAL;        (* High-precision absolute optical linear scale Ch A [mm] *)
    rSeedLiftPos_ChB              : REAL;        (* High-precision absolute optical linear scale Ch B [mm] *)
    rSeedLiftPos_ChC              : REAL;        (* High-precision absolute optical linear scale Ch C [mm] *)
    rSeedLiftVelocity_ChA         : REAL;        (* Seed pull axial vertical velocity Ch A [mm/h] *)
    rSeedLiftVelocity_ChB         : REAL;        (* Seed pull axial vertical velocity Ch B [mm/h] *)
    rSeedLiftVelocity_ChC         : REAL;        (* Seed pull axial vertical velocity Ch C [mm/h] *)
    bSeedEncoderFault_ChA         : BOOL;        (* Optical scale Ch A loss of count or line break [1=Fault] *)
    bSeedEncoderFault_ChB         : BOOL;        (* Optical scale Ch B loss of count or line break [1=Fault] *)
    bSeedEncoderFault_ChC         : BOOL;        (* Optical scale Ch C loss of count or line break [1=Fault] *)

    (* --- SENSOR TRIAD 7: CRUCIBLE WEIGHING BEAM LOAD CELLS --- *)
    rCrucibleWeight_ChA           : REAL;        (* Heavy-capacity quartz crucible load cell Ch A [kg] *)
    rCrucibleWeight_ChB           : REAL;        (* Heavy-capacity quartz crucible load cell Ch B [kg] *)
    rCrucibleWeight_ChC           : REAL;        (* Heavy-capacity quartz crucible load cell Ch C [kg] *)
    bLoadCellExcitationFail_ChA   : BOOL;        (* Load cell bridge excitation voltage drop Ch A [1=Fault] *)
    bLoadCellExcitationFail_ChB   : BOOL;        (* Load cell bridge excitation voltage drop Ch B [1=Fault] *)
    bLoadCellExcitationFail_ChC   : BOOL;        (* Load cell bridge excitation voltage drop Ch C [1=Fault] *)

    (* --- CRUCIBLE DRIVE & ROTATION KINEMATICS --- *)
    rCrucibleLiftPosActual        : REAL;        (* Crucible pedestal vertical axial position [mm] *)
    rCrucibleLiftVelocityActual   : REAL;        (* Crucible vertical feed displacement rate [mm/h] *)
    rCrucibleRotationActual       : REAL;        (* Crucible counter-rotation angular speed [rpm] *)
    rSeedRotationActual           : REAL;        (* Seed crystal pull rod rotation speed [rpm] *)
    rCrucibleLiftDriveTorque      : REAL;        (* Crucible vertical ball screw drive torque [%] *)
    rSeedLiftDriveTorque          : REAL;        (* Seed cable capstan winch servo drive torque [%] *)

    (* --- OPTICAL CCD CAMERA & MENISCUS DIAMETER SENSORS --- *)
    rCCD_DiameterMeas_ChA         : REAL;        (* High-speed linescan CCD camera diameter reading Ch A [mm] *)
    rCCD_DiameterMeas_ChB         : REAL;        (* High-speed linescan CCD camera diameter reading Ch B [mm] *)
    rMeniscusHeightOptical_mm     : REAL;        (* Optical bright-ring triangulation meniscus height [mm] *)
    rMeniscusContactAngle_deg     : REAL;        (* Triangulated solid-liquid-gas wetting contact angle [deg] *)
    bCCD_ImageValid_ChA           : BOOL;        (* Video edge processing algorithm lock flag Ch A [1=Valid] *)
    bCCD_ImageValid_ChB           : BOOL;        (* Video edge processing algorithm lock flag Ch B [1=Valid] *)

    (* --- TRANSVERSE CUSP MAGNETIC FIELD SYSTEM --- *)
    rCuspCoilUpperCurrentActual   : REAL;        (* Superconducting Cusp upper Helmholtz coil current [A] *)
    rCuspCoilLowerCurrentActual   : REAL;        (* Superconducting Cusp lower Helmholtz coil current [A] *)
    rCuspMagneticCenterFlux_T     : REAL;        (* Magnetic field density at crucible melt center [T] *)
    rCuspCryostatTempK            : REAL;        (* Superconducting magnet liquid helium cryostat temperature [K] *)
    bCuspCryoQuenchAlarm          : BOOL;        (* Superconducting coil premature thermal quench alarm [1=Alarm] *)

    (* --- ARGON PURGE & EXHAUST SYSTEM --- *)
    rArgonMassFlowActual_sccm     : REAL;        (* Thermal mass flow controller (MFC) argon purge flow [sccm] *)
    rArgonSupplyPressure_bar      : REAL;        (* Argon bulk gas delivery header pressure [bar] *)
    rFurnaceExhaustPressure_mbar  : REAL;        (* Foreline pressure downstream of dry vacuum pump [mbar] *)
    bArgonLowPressureSwitch       : BOOL;        (* Pressure switch interlock on inert gas manifold [1=Healthy] *)

    (* --- DOUBLE-WALLED COOLING WATER CIRCUIT --- *)
    rCoolingWaterFlowTotal_Lmin   : REAL;        (* Total primary furnace jacket deionized water flow [L/min] *)
    rCoolingWaterFlowCrucible_Lmin: REAL;        (* Crucible bottom shaft cooling loop flow rate [L/min] *)
    rCoolingWaterFlowHeater_Lmin  : REAL;        (* Graphite electrode power feedthrough cooling flow [L/min] *)
    rCoolingWaterTempSupply_C     : REAL;        (* Main deionized water supply header temperature [deg C] *)
    rCoolingWaterTempReturn_C     : REAL;        (* Main furnace jacket return cooling water temperature [deg C] *)
    rCoolingWaterPressureSupply   : REAL;        (* DI water supply header inlet pressure [bar] *)
    bCoolingWaterFlowSwitchOk     : BOOL;        (* Safety magnetic paddle flow switch summary [1=Flow Ok] *)

    (* --- 12-INCH INGOT RECIPE TARGET SPECIFICATIONS --- *)
    rRecipeTargetDiameter_mm      : REAL;        (* Target monocrystalline body cylinder diameter [mm] *)
    rRecipeCrownAngle_deg         : REAL;        (* Target shoulder crown cone flare expansion angle [deg] *)
    rRecipeTargetBodyLength_mm    : REAL;        (* Final cylindrical main body target length [mm] *)
    rRecipeTailTaperLength_mm     : REAL;        (* Tail-out conical tapering transition length [mm] *)
    rRecipeNeckDiameterTarget_mm  : REAL;        (* Dash dislocation-free neck target diameter [mm] *)
    rRecipeNeckLengthTarget_mm    : REAL;        (* Dash dislocation annihilation minimum neck length [mm] *)
    rRecipeTargetPullSpeed_mm_h   : REAL;        (* Baseline steady-state crystal pulling velocity [mm/h] *)
    rRecipeTargetCrucibleRpm      : REAL;        (* Baseline crucible counter-rotation speed [rpm] *)
    rRecipeTargetSeedRpm          : REAL;        (* Baseline seed crystal rotation speed [rpm] *)
    rRecipeTargetOxygen_ppma      : REAL;        (* Target interstitial oxygen concentration [ppma] *)
    rRecipeMaxDiameterTolerance_mm: REAL;        (* Maximum allowed body diameter deviation tolerance [mm] *)
END_VAR

VAR_OUTPUT
    (* --- THREE-PHASE 1,500 kW GRAPHITE HEATER CONTROL --- *)
    rHeaterPowerSetpoint_kW       : REAL;        (* Graphite resistance heater active power setpoint [kW] *)
    rHeaterThyristorFiringAngle_deg: REAL;       (* Phase-angle SCR thyristor trigger firing angle [deg] *)
    rHeaterPWM_DutyCycle_pct      : REAL;        (* Digital burst-firing thyristor duty cycle [%] *)
    bHeaterMainContactorTrip      : BOOL;        (* High-speed vacuum circuit breaker trip command [1=Trip] *)
    bHeaterCrowbarShuntActive     : BOOL;        (* Crowbar rapid energy discharge shunt firing [1=Active] *)

    (* --- SEED PULL & CRUCIBLE LIFT SERVO COMMANDS --- *)
    rSeedLiftVelocityCmd_mm_h     : REAL;        (* Seed pull servo drive commanded velocity [mm/h] *)
    rCrucibleLiftVelocityCmd_mm_h : REAL;        (* Crucible lift servo drive commanded velocity [mm/h] *)
    rSeedRotationVelocityCmd_rpm  : REAL;        (* Seed crystal pull rod rotation speed command [rpm] *)
    rCrucibleRotationVelocityCmd_rpm: REAL;      (* Quartz crucible rotation speed command [rpm] *)
    bSeedDriveBrakeRelease        : BOOL;        (* Seed pull elevator failsafe electromagnetic brake release [1=Release] *)
    bCrucibleDriveBrakeRelease    : BOOL;        (* Crucible elevator failsafe electromagnetic brake release [1=Release] *)

    (* --- CUSP MAGNETIC FIELD & VACUUM THROTTLE ACTUATORS --- *)
    rCuspUpperCoilCurrentCmd_A    : REAL;        (* Superconducting Cusp upper coil current setpoint [A] *)
    rCuspLowerCoilCurrentCmd_A    : REAL;        (* Superconducting Cusp lower coil current setpoint [A] *)
    rArgonMassFlowCmd_sccm        : REAL;        (* Thermal MFC argon mass flow rate setpoint [sccm] *)
    rVacuumThrottleValvePos_pct   : REAL;        (* Downstream foreline throttle pendulum valve position [%] *)
    bVacuumRoughingValveCmd       : BOOL;        (* Primary chamber mechanical roughing valve solenoid [1=Open] *)
    bTurboMolecularPumpValveCmd   : BOOL;        (* High-vacuum turbo molecular pump gate valve [1=Open] *)
    bIsolationGateValveCmd        : BOOL;        (* Upper ingot receiving chamber isolation gate valve [1=Open] *)
    bArgonEmergencyPurgeValveCmd  : BOOL;        (* Fail-safe high-volume argon purge injection valve [1=Open] *)

    (* --- 2oo3 TMR CONVERGED SYNTHETIC PROCESS SIGNALS --- *)
    rVotedMeltSurfaceTemp_C       : REAL;        (* 2oo3 TMR voted melt surface pyrometer temperature [deg C] *)
    rVotedHeaterTempTop_C         : REAL;        (* 2oo3 TMR voted graphite heater top zone temperature [deg C] *)
    rVotedHeaterTemp_C            : REAL;        (* 2oo3 TMR voted graphite heater core temperature [deg C] *)
    rVotedHeaterTempBot_C         : REAL;        (* 2oo3 TMR voted graphite heater bottom zone temperature [deg C] *)
    rVotedChamberVacuum_mbar      : REAL;        (* 2oo3 TMR voted furnace chamber vacuum level [mbar] *)
    rVotedSeedPosition_mm         : REAL;        (* 2oo3 TMR voted absolute seed vertical position [mm] *)
    rVotedSeedVelocity_mm_h       : REAL;        (* 2oo3 TMR voted seed vertical velocity [mm/h] *)
    rVotedCrucibleWeight_kg       : REAL;        (* 2oo3 TMR voted crucible and silicon charge weight [kg] *)
    rVotedDiameter_mm             : REAL;        (* Converged multi-sensor optical ingot diameter [mm] *)

    (* --- CYBER-PHYSICAL STATE-SPACE OBSERVER ESTIMATES --- *)
    rEstimatedDiameter_mm         : REAL;        (* Luenberger observer estimated crystal diameter [mm] *)
    rEstimatedPullVelocity_mm_h   : REAL;        (* Observer filtered true crystal growth pull speed [mm/h] *)
    rEstimatedMeniscusHeight_mm   : REAL;        (* Observer dynamic meniscus capillary height [mm] *)
    rEstimatedBulkMeltTemp_C      : REAL;        (* Stefan thermal model bulk liquid silicon temperature [deg C] *)
    rEstimatedSolidAxialGrad_K_mm : REAL;        (* Ingot solid-liquid interface axial thermal gradient Gs [K/mm] *)
    rEstimatedCrucibleDrop_mm     : REAL;        (* Computed melt free surface level drop relative to coil [mm] *)
    rEstimatedOxygenContent_ppma  : REAL;        (* Interstitial oxygen dissolution & transport estimate [ppma] *)
    rEstimatedCuspDampingFactor   : REAL;        (* Hartmann magnetic melt flow damping coefficient [-] *)
    rVoronkovDefectRatio          : REAL;        (* Voronkov point defect v/Gs ratio [mm2/min/K] *)
    bVacancyDefectDominant        : BOOL;        (* Crystal defect regime flag [1=Vacancy/COP, 0=Interstitial/A-swirl] *)
    rCalculatedThermalStress_MPa  : REAL;        (* Ingot thermal stress tensor principal component [MPa] *)
    rMarangoniNumber              : REAL;        (* Thermocapillary surface tension Marangoni number [-] *)
    rHartmannNumber               : REAL;        (* Superconducting magnetic field Hartmann damping number [-] *)
    rGrashofNumber                : REAL;        (* Thermal buoyancy natural convection Grashof number [-] *)

    (* --- PROCESS MONITORING & INGOT TOTALIZERS --- *)
    rCurrentIngotLength_mm        : REAL;        (* Accumulated pulled crystal body length [mm] *)
    rCurrentCrystalWeight_kg      : REAL;        (* Solidified crystal ingot total mass [kg] *)
    rRemainingSiliconMelt_kg      : REAL;        (* Residual liquid silicon inventory in crucible [kg] *)
    rActualSolidificationRate_kg_h: REAL;        (* Instantaneous mass crystallization rate [kg/h] *)
    rDiameterTrackingError_mm     : REAL;        (* Deviation between setpoint and estimated diameter [mm] *)
    rSPC_DiameterMean_mm          : REAL;        (* Rolling 300-point along-length diameter mean [mm] *)
    rSPC_DiameterStdDev_mm        : REAL;        (* Rolling 300-point along-length diameter sigma [mm] *)
    rSPC_DiameterCp               : REAL;        (* Potential process capability index Cp [-] *)
    rSPC_DiameterCpk              : REAL;        (* Demonstrated process capability index Cpk [-] *)

    (* --- PACKML FSM & ALARM TELEMETRY --- *)
    iPackMLState                  : INT;         (* PackML deterministic state code [1..17] *)
    iCrystalPullingPhase          : INT;         (* Crystal growth detailed sequential sub-phase [1..12] *)
    bProcessExecuting             : BOOL;        (* High-level recipe execution active [1=Executing] *)
    bProcessComplete              : BOOL;        (* Ingot growth recipe completed and cool [1=Complete] *)
    bProcessAborted               : BOOL;        (* Recipe execution aborted due to fault [1=Aborted] *)
    bSafetyLoopHealthy            : BOOL;        (* ISO 13849-1 Cat 4 PL e dual-channel loop healthy [1=Healthy] *)
    dwStatusWord1                 : DWORD;       (* System supervisory packed telemetry bitfield 1 *)
    dwStatusWord2                 : DWORD;       (* Process actuator packed telemetry bitfield 2 *)
    dwStatusWord3                 : DWORD;       (* MPC state-space observer packed telemetry bitfield 3 *)
    dwStatusWord4                 : DWORD;       (* Quality SPC and safety packed telemetry bitfield 4 *)
    dwAlarmWord1                  : DWORD;       (* ISA-18.2 Critical High-High trip alarms bitfield 1 *)
    dwAlarmWord2                  : DWORD;       (* ISA-18.2 Warning High process alarms bitfield 2 *)
    dwAlarmWord3                  : DWORD;       (* ISA-18.2 Warning Low process alarms bitfield 3 *)
    dwAlarmWord4                  : DWORD;       (* ISA-18.2 Critical Low-Low trip alarms bitfield 4 *)
    dwAlarmWord5                  : DWORD;       (* Sensor TMR degradation alarms bitfield 5 *)
    dwAlarmWord6                  : DWORD;       (* Thermal & vacuum interlock alarms bitfield 6 *)
    dwAlarmWord7                  : DWORD;       (* Drive & axis motion alarms bitfield 7 *)
    dwAlarmWord8                  : DWORD;       (* Quality, structure loss & defect alarms bitfield 8 *)
END_VAR

VAR
    (* ========================================================================= *)
    (* 1. DISCRETE STATE-SPACE CYBER-PHYSICAL MODEL MATRICES & VECTORS (8x8)     *)
    (* States: x1=D [mm], x2=v_pull [mm/h], x3=h_men [mm], x4=T_melt [C],       *)
    (*         x5=Gs [K/mm], x6=z_c [mm], x7=Oi [ppma], x8=xi_B [-]              *)
    (* Inputs: u1=P_heat [kW], u2=v_cmd [mm/h], u3=v_cruc [mm/h], u4=I_cusp [A]  *)
    (* ========================================================================= *)
    rA_1_1                       : REAL;        (* State transition matrix element A[1,1] *)
    rA_1_2                       : REAL;        (* State transition matrix element A[1,2] *)
    rA_1_3                       : REAL;        (* State transition matrix element A[1,3] *)
    rA_1_4                       : REAL;        (* State transition matrix element A[1,4] *)
    rA_1_5                       : REAL;        (* State transition matrix element A[1,5] *)
    rA_1_6                       : REAL;        (* State transition matrix element A[1,6] *)
    rA_1_7                       : REAL;        (* State transition matrix element A[1,7] *)
    rA_1_8                       : REAL;        (* State transition matrix element A[1,8] *)
    rA_2_1                       : REAL;        (* State transition matrix element A[2,1] *)
    rA_2_2                       : REAL;        (* State transition matrix element A[2,2] *)
    rA_2_3                       : REAL;        (* State transition matrix element A[2,3] *)
    rA_2_4                       : REAL;        (* State transition matrix element A[2,4] *)
    rA_2_5                       : REAL;        (* State transition matrix element A[2,5] *)
    rA_2_6                       : REAL;        (* State transition matrix element A[2,6] *)
    rA_2_7                       : REAL;        (* State transition matrix element A[2,7] *)
    rA_2_8                       : REAL;        (* State transition matrix element A[2,8] *)
    rA_3_1                       : REAL;        (* State transition matrix element A[3,1] *)
    rA_3_2                       : REAL;        (* State transition matrix element A[3,2] *)
    rA_3_3                       : REAL;        (* State transition matrix element A[3,3] *)
    rA_3_4                       : REAL;        (* State transition matrix element A[3,4] *)
    rA_3_5                       : REAL;        (* State transition matrix element A[3,5] *)
    rA_3_6                       : REAL;        (* State transition matrix element A[3,6] *)
    rA_3_7                       : REAL;        (* State transition matrix element A[3,7] *)
    rA_3_8                       : REAL;        (* State transition matrix element A[3,8] *)
    rA_4_1                       : REAL;        (* State transition matrix element A[4,1] *)
    rA_4_2                       : REAL;        (* State transition matrix element A[4,2] *)
    rA_4_3                       : REAL;        (* State transition matrix element A[4,3] *)
    rA_4_4                       : REAL;        (* State transition matrix element A[4,4] *)
    rA_4_5                       : REAL;        (* State transition matrix element A[4,5] *)
    rA_4_6                       : REAL;        (* State transition matrix element A[4,6] *)
    rA_4_7                       : REAL;        (* State transition matrix element A[4,7] *)
    rA_4_8                       : REAL;        (* State transition matrix element A[4,8] *)
    rA_5_1                       : REAL;        (* State transition matrix element A[5,1] *)
    rA_5_2                       : REAL;        (* State transition matrix element A[5,2] *)
    rA_5_3                       : REAL;        (* State transition matrix element A[5,3] *)
    rA_5_4                       : REAL;        (* State transition matrix element A[5,4] *)
    rA_5_5                       : REAL;        (* State transition matrix element A[5,5] *)
    rA_5_6                       : REAL;        (* State transition matrix element A[5,6] *)
    rA_5_7                       : REAL;        (* State transition matrix element A[5,7] *)
    rA_5_8                       : REAL;        (* State transition matrix element A[5,8] *)
    rA_6_1                       : REAL;        (* State transition matrix element A[6,1] *)
    rA_6_2                       : REAL;        (* State transition matrix element A[6,2] *)
    rA_6_3                       : REAL;        (* State transition matrix element A[6,3] *)
    rA_6_4                       : REAL;        (* State transition matrix element A[6,4] *)
    rA_6_5                       : REAL;        (* State transition matrix element A[6,5] *)
    rA_6_6                       : REAL;        (* State transition matrix element A[6,6] *)
    rA_6_7                       : REAL;        (* State transition matrix element A[6,7] *)
    rA_6_8                       : REAL;        (* State transition matrix element A[6,8] *)
    rA_7_1                       : REAL;        (* State transition matrix element A[7,1] *)
    rA_7_2                       : REAL;        (* State transition matrix element A[7,2] *)
    rA_7_3                       : REAL;        (* State transition matrix element A[7,3] *)
    rA_7_4                       : REAL;        (* State transition matrix element A[7,4] *)
    rA_7_5                       : REAL;        (* State transition matrix element A[7,5] *)
    rA_7_6                       : REAL;        (* State transition matrix element A[7,6] *)
    rA_7_7                       : REAL;        (* State transition matrix element A[7,7] *)
    rA_7_8                       : REAL;        (* State transition matrix element A[7,8] *)
    rA_8_1                       : REAL;        (* State transition matrix element A[8,1] *)
    rA_8_2                       : REAL;        (* State transition matrix element A[8,2] *)
    rA_8_3                       : REAL;        (* State transition matrix element A[8,3] *)
    rA_8_4                       : REAL;        (* State transition matrix element A[8,4] *)
    rA_8_5                       : REAL;        (* State transition matrix element A[8,5] *)
    rA_8_6                       : REAL;        (* State transition matrix element A[8,6] *)
    rA_8_7                       : REAL;        (* State transition matrix element A[8,7] *)
    rA_8_8                       : REAL;        (* State transition matrix element A[8,8] *)
    rB_1_1                       : REAL;        (* Input coupling matrix element B[1,1] *)
    rB_1_2                       : REAL;        (* Input coupling matrix element B[1,2] *)
    rB_1_3                       : REAL;        (* Input coupling matrix element B[1,3] *)
    rB_1_4                       : REAL;        (* Input coupling matrix element B[1,4] *)
    rB_2_1                       : REAL;        (* Input coupling matrix element B[2,1] *)
    rB_2_2                       : REAL;        (* Input coupling matrix element B[2,2] *)
    rB_2_3                       : REAL;        (* Input coupling matrix element B[2,3] *)
    rB_2_4                       : REAL;        (* Input coupling matrix element B[2,4] *)
    rB_3_1                       : REAL;        (* Input coupling matrix element B[3,1] *)
    rB_3_2                       : REAL;        (* Input coupling matrix element B[3,2] *)
    rB_3_3                       : REAL;        (* Input coupling matrix element B[3,3] *)
    rB_3_4                       : REAL;        (* Input coupling matrix element B[3,4] *)
    rB_4_1                       : REAL;        (* Input coupling matrix element B[4,1] *)
    rB_4_2                       : REAL;        (* Input coupling matrix element B[4,2] *)
    rB_4_3                       : REAL;        (* Input coupling matrix element B[4,3] *)
    rB_4_4                       : REAL;        (* Input coupling matrix element B[4,4] *)
    rB_5_1                       : REAL;        (* Input coupling matrix element B[5,1] *)
    rB_5_2                       : REAL;        (* Input coupling matrix element B[5,2] *)
    rB_5_3                       : REAL;        (* Input coupling matrix element B[5,3] *)
    rB_5_4                       : REAL;        (* Input coupling matrix element B[5,4] *)
    rB_6_1                       : REAL;        (* Input coupling matrix element B[6,1] *)
    rB_6_2                       : REAL;        (* Input coupling matrix element B[6,2] *)
    rB_6_3                       : REAL;        (* Input coupling matrix element B[6,3] *)
    rB_6_4                       : REAL;        (* Input coupling matrix element B[6,4] *)
    rB_7_1                       : REAL;        (* Input coupling matrix element B[7,1] *)
    rB_7_2                       : REAL;        (* Input coupling matrix element B[7,2] *)
    rB_7_3                       : REAL;        (* Input coupling matrix element B[7,3] *)
    rB_7_4                       : REAL;        (* Input coupling matrix element B[7,4] *)
    rB_8_1                       : REAL;        (* Input coupling matrix element B[8,1] *)
    rB_8_2                       : REAL;        (* Input coupling matrix element B[8,2] *)
    rB_8_3                       : REAL;        (* Input coupling matrix element B[8,3] *)
    rB_8_4                       : REAL;        (* Input coupling matrix element B[8,4] *)
    rC_1_1                       : REAL;        (* Output measurement matrix element C[1,1] *)
    rC_1_2                       : REAL;        (* Output measurement matrix element C[1,2] *)
    rC_1_3                       : REAL;        (* Output measurement matrix element C[1,3] *)
    rC_1_4                       : REAL;        (* Output measurement matrix element C[1,4] *)
    rC_1_5                       : REAL;        (* Output measurement matrix element C[1,5] *)
    rC_1_6                       : REAL;        (* Output measurement matrix element C[1,6] *)
    rC_1_7                       : REAL;        (* Output measurement matrix element C[1,7] *)
    rC_1_8                       : REAL;        (* Output measurement matrix element C[1,8] *)
    rC_2_1                       : REAL;        (* Output measurement matrix element C[2,1] *)
    rC_2_2                       : REAL;        (* Output measurement matrix element C[2,2] *)
    rC_2_3                       : REAL;        (* Output measurement matrix element C[2,3] *)
    rC_2_4                       : REAL;        (* Output measurement matrix element C[2,4] *)
    rC_2_5                       : REAL;        (* Output measurement matrix element C[2,5] *)
    rC_2_6                       : REAL;        (* Output measurement matrix element C[2,6] *)
    rC_2_7                       : REAL;        (* Output measurement matrix element C[2,7] *)
    rC_2_8                       : REAL;        (* Output measurement matrix element C[2,8] *)
    rC_3_1                       : REAL;        (* Output measurement matrix element C[3,1] *)
    rC_3_2                       : REAL;        (* Output measurement matrix element C[3,2] *)
    rC_3_3                       : REAL;        (* Output measurement matrix element C[3,3] *)
    rC_3_4                       : REAL;        (* Output measurement matrix element C[3,4] *)
    rC_3_5                       : REAL;        (* Output measurement matrix element C[3,5] *)
    rC_3_6                       : REAL;        (* Output measurement matrix element C[3,6] *)
    rC_3_7                       : REAL;        (* Output measurement matrix element C[3,7] *)
    rC_3_8                       : REAL;        (* Output measurement matrix element C[3,8] *)
    rC_4_1                       : REAL;        (* Output measurement matrix element C[4,1] *)
    rC_4_2                       : REAL;        (* Output measurement matrix element C[4,2] *)
    rC_4_3                       : REAL;        (* Output measurement matrix element C[4,3] *)
    rC_4_4                       : REAL;        (* Output measurement matrix element C[4,4] *)
    rC_4_5                       : REAL;        (* Output measurement matrix element C[4,5] *)
    rC_4_6                       : REAL;        (* Output measurement matrix element C[4,6] *)
    rC_4_7                       : REAL;        (* Output measurement matrix element C[4,7] *)
    rC_4_8                       : REAL;        (* Output measurement matrix element C[4,8] *)
    rC_5_1                       : REAL;        (* Output measurement matrix element C[5,1] *)
    rC_5_2                       : REAL;        (* Output measurement matrix element C[5,2] *)
    rC_5_3                       : REAL;        (* Output measurement matrix element C[5,3] *)
    rC_5_4                       : REAL;        (* Output measurement matrix element C[5,4] *)
    rC_5_5                       : REAL;        (* Output measurement matrix element C[5,5] *)
    rC_5_6                       : REAL;        (* Output measurement matrix element C[5,6] *)
    rC_5_7                       : REAL;        (* Output measurement matrix element C[5,7] *)
    rC_5_8                       : REAL;        (* Output measurement matrix element C[5,8] *)
    rC_6_1                       : REAL;        (* Output measurement matrix element C[6,1] *)
    rC_6_2                       : REAL;        (* Output measurement matrix element C[6,2] *)
    rC_6_3                       : REAL;        (* Output measurement matrix element C[6,3] *)
    rC_6_4                       : REAL;        (* Output measurement matrix element C[6,4] *)
    rC_6_5                       : REAL;        (* Output measurement matrix element C[6,5] *)
    rC_6_6                       : REAL;        (* Output measurement matrix element C[6,6] *)
    rC_6_7                       : REAL;        (* Output measurement matrix element C[6,7] *)
    rC_6_8                       : REAL;        (* Output measurement matrix element C[6,8] *)
    rC_7_1                       : REAL;        (* Output measurement matrix element C[7,1] *)
    rC_7_2                       : REAL;        (* Output measurement matrix element C[7,2] *)
    rC_7_3                       : REAL;        (* Output measurement matrix element C[7,3] *)
    rC_7_4                       : REAL;        (* Output measurement matrix element C[7,4] *)
    rC_7_5                       : REAL;        (* Output measurement matrix element C[7,5] *)
    rC_7_6                       : REAL;        (* Output measurement matrix element C[7,6] *)
    rC_7_7                       : REAL;        (* Output measurement matrix element C[7,7] *)
    rC_7_8                       : REAL;        (* Output measurement matrix element C[7,8] *)
    rC_8_1                       : REAL;        (* Output measurement matrix element C[8,1] *)
    rC_8_2                       : REAL;        (* Output measurement matrix element C[8,2] *)
    rC_8_3                       : REAL;        (* Output measurement matrix element C[8,3] *)
    rC_8_4                       : REAL;        (* Output measurement matrix element C[8,4] *)
    rC_8_5                       : REAL;        (* Output measurement matrix element C[8,5] *)
    rC_8_6                       : REAL;        (* Output measurement matrix element C[8,6] *)
    rC_8_7                       : REAL;        (* Output measurement matrix element C[8,7] *)
    rC_8_8                       : REAL;        (* Output measurement matrix element C[8,8] *)
    rD_1_1                       : REAL;        (* Feedforward transmission matrix element D[1,1] *)
    rD_1_2                       : REAL;        (* Feedforward transmission matrix element D[1,2] *)
    rD_1_3                       : REAL;        (* Feedforward transmission matrix element D[1,3] *)
    rD_1_4                       : REAL;        (* Feedforward transmission matrix element D[1,4] *)
    rD_2_1                       : REAL;        (* Feedforward transmission matrix element D[2,1] *)
    rD_2_2                       : REAL;        (* Feedforward transmission matrix element D[2,2] *)
    rD_2_3                       : REAL;        (* Feedforward transmission matrix element D[2,3] *)
    rD_2_4                       : REAL;        (* Feedforward transmission matrix element D[2,4] *)
    rD_3_1                       : REAL;        (* Feedforward transmission matrix element D[3,1] *)
    rD_3_2                       : REAL;        (* Feedforward transmission matrix element D[3,2] *)
    rD_3_3                       : REAL;        (* Feedforward transmission matrix element D[3,3] *)
    rD_3_4                       : REAL;        (* Feedforward transmission matrix element D[3,4] *)
    rD_4_1                       : REAL;        (* Feedforward transmission matrix element D[4,1] *)
    rD_4_2                       : REAL;        (* Feedforward transmission matrix element D[4,2] *)
    rD_4_3                       : REAL;        (* Feedforward transmission matrix element D[4,3] *)
    rD_4_4                       : REAL;        (* Feedforward transmission matrix element D[4,4] *)
    rD_5_1                       : REAL;        (* Feedforward transmission matrix element D[5,1] *)
    rD_5_2                       : REAL;        (* Feedforward transmission matrix element D[5,2] *)
    rD_5_3                       : REAL;        (* Feedforward transmission matrix element D[5,3] *)
    rD_5_4                       : REAL;        (* Feedforward transmission matrix element D[5,4] *)
    rD_6_1                       : REAL;        (* Feedforward transmission matrix element D[6,1] *)
    rD_6_2                       : REAL;        (* Feedforward transmission matrix element D[6,2] *)
    rD_6_3                       : REAL;        (* Feedforward transmission matrix element D[6,3] *)
    rD_6_4                       : REAL;        (* Feedforward transmission matrix element D[6,4] *)
    rD_7_1                       : REAL;        (* Feedforward transmission matrix element D[7,1] *)
    rD_7_2                       : REAL;        (* Feedforward transmission matrix element D[7,2] *)
    rD_7_3                       : REAL;        (* Feedforward transmission matrix element D[7,3] *)
    rD_7_4                       : REAL;        (* Feedforward transmission matrix element D[7,4] *)
    rD_8_1                       : REAL;        (* Feedforward transmission matrix element D[8,1] *)
    rD_8_2                       : REAL;        (* Feedforward transmission matrix element D[8,2] *)
    rD_8_3                       : REAL;        (* Feedforward transmission matrix element D[8,3] *)
    rD_8_4                       : REAL;        (* Feedforward transmission matrix element D[8,4] *)
    rL_Gain_1_1                  : REAL;        (* Luenberger observer innovation gain L[1,1] *)
    rL_Gain_1_2                  : REAL;        (* Luenberger observer innovation gain L[1,2] *)
    rL_Gain_1_3                  : REAL;        (* Luenberger observer innovation gain L[1,3] *)
    rL_Gain_1_4                  : REAL;        (* Luenberger observer innovation gain L[1,4] *)
    rL_Gain_1_5                  : REAL;        (* Luenberger observer innovation gain L[1,5] *)
    rL_Gain_1_6                  : REAL;        (* Luenberger observer innovation gain L[1,6] *)
    rL_Gain_1_7                  : REAL;        (* Luenberger observer innovation gain L[1,7] *)
    rL_Gain_1_8                  : REAL;        (* Luenberger observer innovation gain L[1,8] *)
    rL_Gain_2_1                  : REAL;        (* Luenberger observer innovation gain L[2,1] *)
    rL_Gain_2_2                  : REAL;        (* Luenberger observer innovation gain L[2,2] *)
    rL_Gain_2_3                  : REAL;        (* Luenberger observer innovation gain L[2,3] *)
    rL_Gain_2_4                  : REAL;        (* Luenberger observer innovation gain L[2,4] *)
    rL_Gain_2_5                  : REAL;        (* Luenberger observer innovation gain L[2,5] *)
    rL_Gain_2_6                  : REAL;        (* Luenberger observer innovation gain L[2,6] *)
    rL_Gain_2_7                  : REAL;        (* Luenberger observer innovation gain L[2,7] *)
    rL_Gain_2_8                  : REAL;        (* Luenberger observer innovation gain L[2,8] *)
    rL_Gain_3_1                  : REAL;        (* Luenberger observer innovation gain L[3,1] *)
    rL_Gain_3_2                  : REAL;        (* Luenberger observer innovation gain L[3,2] *)
    rL_Gain_3_3                  : REAL;        (* Luenberger observer innovation gain L[3,3] *)
    rL_Gain_3_4                  : REAL;        (* Luenberger observer innovation gain L[3,4] *)
    rL_Gain_3_5                  : REAL;        (* Luenberger observer innovation gain L[3,5] *)
    rL_Gain_3_6                  : REAL;        (* Luenberger observer innovation gain L[3,6] *)
    rL_Gain_3_7                  : REAL;        (* Luenberger observer innovation gain L[3,7] *)
    rL_Gain_3_8                  : REAL;        (* Luenberger observer innovation gain L[3,8] *)
    rL_Gain_4_1                  : REAL;        (* Luenberger observer innovation gain L[4,1] *)
    rL_Gain_4_2                  : REAL;        (* Luenberger observer innovation gain L[4,2] *)
    rL_Gain_4_3                  : REAL;        (* Luenberger observer innovation gain L[4,3] *)
    rL_Gain_4_4                  : REAL;        (* Luenberger observer innovation gain L[4,4] *)
    rL_Gain_4_5                  : REAL;        (* Luenberger observer innovation gain L[4,5] *)
    rL_Gain_4_6                  : REAL;        (* Luenberger observer innovation gain L[4,6] *)
    rL_Gain_4_7                  : REAL;        (* Luenberger observer innovation gain L[4,7] *)
    rL_Gain_4_8                  : REAL;        (* Luenberger observer innovation gain L[4,8] *)
    rL_Gain_5_1                  : REAL;        (* Luenberger observer innovation gain L[5,1] *)
    rL_Gain_5_2                  : REAL;        (* Luenberger observer innovation gain L[5,2] *)
    rL_Gain_5_3                  : REAL;        (* Luenberger observer innovation gain L[5,3] *)
    rL_Gain_5_4                  : REAL;        (* Luenberger observer innovation gain L[5,4] *)
    rL_Gain_5_5                  : REAL;        (* Luenberger observer innovation gain L[5,5] *)
    rL_Gain_5_6                  : REAL;        (* Luenberger observer innovation gain L[5,6] *)
    rL_Gain_5_7                  : REAL;        (* Luenberger observer innovation gain L[5,7] *)
    rL_Gain_5_8                  : REAL;        (* Luenberger observer innovation gain L[5,8] *)
    rL_Gain_6_1                  : REAL;        (* Luenberger observer innovation gain L[6,1] *)
    rL_Gain_6_2                  : REAL;        (* Luenberger observer innovation gain L[6,2] *)
    rL_Gain_6_3                  : REAL;        (* Luenberger observer innovation gain L[6,3] *)
    rL_Gain_6_4                  : REAL;        (* Luenberger observer innovation gain L[6,4] *)
    rL_Gain_6_5                  : REAL;        (* Luenberger observer innovation gain L[6,5] *)
    rL_Gain_6_6                  : REAL;        (* Luenberger observer innovation gain L[6,6] *)
    rL_Gain_6_7                  : REAL;        (* Luenberger observer innovation gain L[6,7] *)
    rL_Gain_6_8                  : REAL;        (* Luenberger observer innovation gain L[6,8] *)
    rL_Gain_7_1                  : REAL;        (* Luenberger observer innovation gain L[7,1] *)
    rL_Gain_7_2                  : REAL;        (* Luenberger observer innovation gain L[7,2] *)
    rL_Gain_7_3                  : REAL;        (* Luenberger observer innovation gain L[7,3] *)
    rL_Gain_7_4                  : REAL;        (* Luenberger observer innovation gain L[7,4] *)
    rL_Gain_7_5                  : REAL;        (* Luenberger observer innovation gain L[7,5] *)
    rL_Gain_7_6                  : REAL;        (* Luenberger observer innovation gain L[7,6] *)
    rL_Gain_7_7                  : REAL;        (* Luenberger observer innovation gain L[7,7] *)
    rL_Gain_7_8                  : REAL;        (* Luenberger observer innovation gain L[7,8] *)
    rL_Gain_8_1                  : REAL;        (* Luenberger observer innovation gain L[8,1] *)
    rL_Gain_8_2                  : REAL;        (* Luenberger observer innovation gain L[8,2] *)
    rL_Gain_8_3                  : REAL;        (* Luenberger observer innovation gain L[8,3] *)
    rL_Gain_8_4                  : REAL;        (* Luenberger observer innovation gain L[8,4] *)
    rL_Gain_8_5                  : REAL;        (* Luenberger observer innovation gain L[8,5] *)
    rL_Gain_8_6                  : REAL;        (* Luenberger observer innovation gain L[8,6] *)
    rL_Gain_8_7                  : REAL;        (* Luenberger observer innovation gain L[8,7] *)
    rL_Gain_8_8                  : REAL;        (* Luenberger observer innovation gain L[8,8] *)
    rX_State_1                     : REAL;        (* Physical state vector element x[1] *)
    rX_Hat_1                       : REAL;        (* Observer state estimate x_hat[1] *)
    rX_Pred_1                      : REAL;        (* One-step priori state prediction x_pred[1] *)
    rY_Meas_1                      : REAL;        (* Voted plant measurement vector y_meas[1] *)
    rY_Model_1                     : REAL;        (* Model output vector y_model[1] *)
    rInnov_1                       : REAL;        (* Observer innovation error residual innov[1] *)
    rX_State_2                     : REAL;        (* Physical state vector element x[2] *)
    rX_Hat_2                       : REAL;        (* Observer state estimate x_hat[2] *)
    rX_Pred_2                      : REAL;        (* One-step priori state prediction x_pred[2] *)
    rY_Meas_2                      : REAL;        (* Voted plant measurement vector y_meas[2] *)
    rY_Model_2                     : REAL;        (* Model output vector y_model[2] *)
    rInnov_2                       : REAL;        (* Observer innovation error residual innov[2] *)
    rX_State_3                     : REAL;        (* Physical state vector element x[3] *)
    rX_Hat_3                       : REAL;        (* Observer state estimate x_hat[3] *)
    rX_Pred_3                      : REAL;        (* One-step priori state prediction x_pred[3] *)
    rY_Meas_3                      : REAL;        (* Voted plant measurement vector y_meas[3] *)
    rY_Model_3                     : REAL;        (* Model output vector y_model[3] *)
    rInnov_3                       : REAL;        (* Observer innovation error residual innov[3] *)
    rX_State_4                     : REAL;        (* Physical state vector element x[4] *)
    rX_Hat_4                       : REAL;        (* Observer state estimate x_hat[4] *)
    rX_Pred_4                      : REAL;        (* One-step priori state prediction x_pred[4] *)
    rY_Meas_4                      : REAL;        (* Voted plant measurement vector y_meas[4] *)
    rY_Model_4                     : REAL;        (* Model output vector y_model[4] *)
    rInnov_4                       : REAL;        (* Observer innovation error residual innov[4] *)
    rX_State_5                     : REAL;        (* Physical state vector element x[5] *)
    rX_Hat_5                       : REAL;        (* Observer state estimate x_hat[5] *)
    rX_Pred_5                      : REAL;        (* One-step priori state prediction x_pred[5] *)
    rY_Meas_5                      : REAL;        (* Voted plant measurement vector y_meas[5] *)
    rY_Model_5                     : REAL;        (* Model output vector y_model[5] *)
    rInnov_5                       : REAL;        (* Observer innovation error residual innov[5] *)
    rX_State_6                     : REAL;        (* Physical state vector element x[6] *)
    rX_Hat_6                       : REAL;        (* Observer state estimate x_hat[6] *)
    rX_Pred_6                      : REAL;        (* One-step priori state prediction x_pred[6] *)
    rY_Meas_6                      : REAL;        (* Voted plant measurement vector y_meas[6] *)
    rY_Model_6                     : REAL;        (* Model output vector y_model[6] *)
    rInnov_6                       : REAL;        (* Observer innovation error residual innov[6] *)
    rX_State_7                     : REAL;        (* Physical state vector element x[7] *)
    rX_Hat_7                       : REAL;        (* Observer state estimate x_hat[7] *)
    rX_Pred_7                      : REAL;        (* One-step priori state prediction x_pred[7] *)
    rY_Meas_7                      : REAL;        (* Voted plant measurement vector y_meas[7] *)
    rY_Model_7                     : REAL;        (* Model output vector y_model[7] *)
    rInnov_7                       : REAL;        (* Observer innovation error residual innov[7] *)
    rX_State_8                     : REAL;        (* Physical state vector element x[8] *)
    rX_Hat_8                       : REAL;        (* Observer state estimate x_hat[8] *)
    rX_Pred_8                      : REAL;        (* One-step priori state prediction x_pred[8] *)
    rY_Meas_8                      : REAL;        (* Voted plant measurement vector y_meas[8] *)
    rY_Model_8                     : REAL;        (* Model output vector y_model[8] *)
    rInnov_8                       : REAL;        (* Observer innovation error residual innov[8] *)
    rU_Ctrl_1                      : REAL;        (* Control input vector u[1] *)
    rU_Prev_1                      : REAL;        (* Previous step control input u_prev[1] *)
    rU_Ctrl_2                      : REAL;        (* Control input vector u[2] *)
    rU_Prev_2                      : REAL;        (* Previous step control input u_prev[2] *)
    rU_Ctrl_3                      : REAL;        (* Control input vector u[3] *)
    rU_Prev_3                      : REAL;        (* Previous step control input u_prev[3] *)
    rU_Ctrl_4                      : REAL;        (* Control input vector u[4] *)
    rU_Prev_4                      : REAL;        (* Previous step control input u_prev[4] *)

    (* --- PHYSICAL THERMAL & SILICON MATERIAL CONSTANTS --- *)
    rConst_Rho_Solid_kg_m3        : REAL := 2330.0;     (* Solid monocrystalline silicon density [kg/m3] *)
    rConst_Rho_Liquid_kg_m3       : REAL := 2570.0;     (* Molten silicon liquid density at Tm [kg/m3] *)
    rConst_LatentHeat_J_kg        : REAL := 1800000.0;  (* Latent heat of silicon crystallization Lf [J/kg] *)
    rConst_SolidThermCond_W_mK    : REAL := 22.0;       (* Thermal conductivity of solid silicon ks [W/mK] *)
    rConst_LiquidThermCond_W_mK   : REAL := 67.0;       (* Thermal conductivity of liquid silicon km [W/mK] *)
    rConst_MeltingPoint_C         : REAL := 1414.0;     (* Silicon melting equilibrium point Tm [deg C] *)
    rConst_SurfaceTension_N_m     : REAL := 0.732;      (* Molten silicon liquid-vapor surface tension gamma [N/m] *)
    rConst_GrowthContactAngle_deg : REAL := 11.0;       (* Meniscus equilibrium wetting contact angle theta_c [deg] *)
    rConst_Gravity_m_s2           : REAL := 9.80665;    (* Standard gravitational acceleration g [m/s2] *)
    rConst_VoronkovCrit_mm2_min_K : REAL := 0.134;      (* Critical Voronkov v/Gs defect boundary [mm2/min/K] *)
    rConst_DiffusivityOxygen_cm2_s: REAL := 0.00005;    (* Liquid diffusion coefficient of oxygen [cm2/s] *)
    rConst_SegregCoeffOxygen      : REAL := 1.25;       (* Equilibrium segregation coefficient of oxygen ko [-] *)
    rConst_SamplePeriod_sec       : REAL := 0.100;      (* Real-time discrete control task scan period [s] *)
    rConst_ThermalExpCoeff_1_K    : REAL := 0.0000045;  (* High-temperature silicon thermal expansion alpha [1/K] *)
    rConst_YoungsModulus_GPa      : REAL := 160.0;      (* Silicon single-crystal Young's modulus E [GPa] *)
    rConst_PoissonRatio           : REAL := 0.22;       (* Silicon Poisson's ratio nu [-] *)
    rConst_DynamicViscosity_Pa_s  : REAL := 0.00075;    (* Molten silicon liquid dynamic viscosity mu [Pa*s] *)
    rConst_ElecConductivity_S_m   : REAL := 1250000.0;  (* Molten silicon electrical conductivity sigma_e [S/m] *)

    (* ========================================================================= *)
    (* 2. MODEL PREDICTIVE CONTROL (MPC) RECURSIVE HORIZON (N=8) VARIABLES       *)
    (* ========================================================================= *)
    rMPC_X_0_1                     : REAL;        (* MPC horizon step 0 predicted state 1 *)
    rMPC_X_Ref_0_1                 : REAL;        (* MPC horizon step 0 reference state 1 *)
    rMPC_Lambda_0_1                : REAL;        (* MPC horizon step 0 adjoint costate 1 *)
    rMPC_X_0_2                     : REAL;        (* MPC horizon step 0 predicted state 2 *)
    rMPC_X_Ref_0_2                 : REAL;        (* MPC horizon step 0 reference state 2 *)
    rMPC_Lambda_0_2                : REAL;        (* MPC horizon step 0 adjoint costate 2 *)
    rMPC_X_0_3                     : REAL;        (* MPC horizon step 0 predicted state 3 *)
    rMPC_X_Ref_0_3                 : REAL;        (* MPC horizon step 0 reference state 3 *)
    rMPC_Lambda_0_3                : REAL;        (* MPC horizon step 0 adjoint costate 3 *)
    rMPC_X_0_4                     : REAL;        (* MPC horizon step 0 predicted state 4 *)
    rMPC_X_Ref_0_4                 : REAL;        (* MPC horizon step 0 reference state 4 *)
    rMPC_Lambda_0_4                : REAL;        (* MPC horizon step 0 adjoint costate 4 *)
    rMPC_X_0_5                     : REAL;        (* MPC horizon step 0 predicted state 5 *)
    rMPC_X_Ref_0_5                 : REAL;        (* MPC horizon step 0 reference state 5 *)
    rMPC_Lambda_0_5                : REAL;        (* MPC horizon step 0 adjoint costate 5 *)
    rMPC_X_0_6                     : REAL;        (* MPC horizon step 0 predicted state 6 *)
    rMPC_X_Ref_0_6                 : REAL;        (* MPC horizon step 0 reference state 6 *)
    rMPC_Lambda_0_6                : REAL;        (* MPC horizon step 0 adjoint costate 6 *)
    rMPC_X_0_7                     : REAL;        (* MPC horizon step 0 predicted state 7 *)
    rMPC_X_Ref_0_7                 : REAL;        (* MPC horizon step 0 reference state 7 *)
    rMPC_Lambda_0_7                : REAL;        (* MPC horizon step 0 adjoint costate 7 *)
    rMPC_X_0_8                     : REAL;        (* MPC horizon step 0 predicted state 8 *)
    rMPC_X_Ref_0_8                 : REAL;        (* MPC horizon step 0 reference state 8 *)
    rMPC_Lambda_0_8                : REAL;        (* MPC horizon step 0 adjoint costate 8 *)
    rMPC_X_1_1                     : REAL;        (* MPC horizon step 1 predicted state 1 *)
    rMPC_X_Ref_1_1                 : REAL;        (* MPC horizon step 1 reference state 1 *)
    rMPC_Lambda_1_1                : REAL;        (* MPC horizon step 1 adjoint costate 1 *)
    rMPC_X_1_2                     : REAL;        (* MPC horizon step 1 predicted state 2 *)
    rMPC_X_Ref_1_2                 : REAL;        (* MPC horizon step 1 reference state 2 *)
    rMPC_Lambda_1_2                : REAL;        (* MPC horizon step 1 adjoint costate 2 *)
    rMPC_X_1_3                     : REAL;        (* MPC horizon step 1 predicted state 3 *)
    rMPC_X_Ref_1_3                 : REAL;        (* MPC horizon step 1 reference state 3 *)
    rMPC_Lambda_1_3                : REAL;        (* MPC horizon step 1 adjoint costate 3 *)
    rMPC_X_1_4                     : REAL;        (* MPC horizon step 1 predicted state 4 *)
    rMPC_X_Ref_1_4                 : REAL;        (* MPC horizon step 1 reference state 4 *)
    rMPC_Lambda_1_4                : REAL;        (* MPC horizon step 1 adjoint costate 4 *)
    rMPC_X_1_5                     : REAL;        (* MPC horizon step 1 predicted state 5 *)
    rMPC_X_Ref_1_5                 : REAL;        (* MPC horizon step 1 reference state 5 *)
    rMPC_Lambda_1_5                : REAL;        (* MPC horizon step 1 adjoint costate 5 *)
    rMPC_X_1_6                     : REAL;        (* MPC horizon step 1 predicted state 6 *)
    rMPC_X_Ref_1_6                 : REAL;        (* MPC horizon step 1 reference state 6 *)
    rMPC_Lambda_1_6                : REAL;        (* MPC horizon step 1 adjoint costate 6 *)
    rMPC_X_1_7                     : REAL;        (* MPC horizon step 1 predicted state 7 *)
    rMPC_X_Ref_1_7                 : REAL;        (* MPC horizon step 1 reference state 7 *)
    rMPC_Lambda_1_7                : REAL;        (* MPC horizon step 1 adjoint costate 7 *)
    rMPC_X_1_8                     : REAL;        (* MPC horizon step 1 predicted state 8 *)
    rMPC_X_Ref_1_8                 : REAL;        (* MPC horizon step 1 reference state 8 *)
    rMPC_Lambda_1_8                : REAL;        (* MPC horizon step 1 adjoint costate 8 *)
    rMPC_X_2_1                     : REAL;        (* MPC horizon step 2 predicted state 1 *)
    rMPC_X_Ref_2_1                 : REAL;        (* MPC horizon step 2 reference state 1 *)
    rMPC_Lambda_2_1                : REAL;        (* MPC horizon step 2 adjoint costate 1 *)
    rMPC_X_2_2                     : REAL;        (* MPC horizon step 2 predicted state 2 *)
    rMPC_X_Ref_2_2                 : REAL;        (* MPC horizon step 2 reference state 2 *)
    rMPC_Lambda_2_2                : REAL;        (* MPC horizon step 2 adjoint costate 2 *)
    rMPC_X_2_3                     : REAL;        (* MPC horizon step 2 predicted state 3 *)
    rMPC_X_Ref_2_3                 : REAL;        (* MPC horizon step 2 reference state 3 *)
    rMPC_Lambda_2_3                : REAL;        (* MPC horizon step 2 adjoint costate 3 *)
    rMPC_X_2_4                     : REAL;        (* MPC horizon step 2 predicted state 4 *)
    rMPC_X_Ref_2_4                 : REAL;        (* MPC horizon step 2 reference state 4 *)
    rMPC_Lambda_2_4                : REAL;        (* MPC horizon step 2 adjoint costate 4 *)
    rMPC_X_2_5                     : REAL;        (* MPC horizon step 2 predicted state 5 *)
    rMPC_X_Ref_2_5                 : REAL;        (* MPC horizon step 2 reference state 5 *)
    rMPC_Lambda_2_5                : REAL;        (* MPC horizon step 2 adjoint costate 5 *)
    rMPC_X_2_6                     : REAL;        (* MPC horizon step 2 predicted state 6 *)
    rMPC_X_Ref_2_6                 : REAL;        (* MPC horizon step 2 reference state 6 *)
    rMPC_Lambda_2_6                : REAL;        (* MPC horizon step 2 adjoint costate 6 *)
    rMPC_X_2_7                     : REAL;        (* MPC horizon step 2 predicted state 7 *)
    rMPC_X_Ref_2_7                 : REAL;        (* MPC horizon step 2 reference state 7 *)
    rMPC_Lambda_2_7                : REAL;        (* MPC horizon step 2 adjoint costate 7 *)
    rMPC_X_2_8                     : REAL;        (* MPC horizon step 2 predicted state 8 *)
    rMPC_X_Ref_2_8                 : REAL;        (* MPC horizon step 2 reference state 8 *)
    rMPC_Lambda_2_8                : REAL;        (* MPC horizon step 2 adjoint costate 8 *)
    rMPC_X_3_1                     : REAL;        (* MPC horizon step 3 predicted state 1 *)
    rMPC_X_Ref_3_1                 : REAL;        (* MPC horizon step 3 reference state 1 *)
    rMPC_Lambda_3_1                : REAL;        (* MPC horizon step 3 adjoint costate 1 *)
    rMPC_X_3_2                     : REAL;        (* MPC horizon step 3 predicted state 2 *)
    rMPC_X_Ref_3_2                 : REAL;        (* MPC horizon step 3 reference state 2 *)
    rMPC_Lambda_3_2                : REAL;        (* MPC horizon step 3 adjoint costate 2 *)
    rMPC_X_3_3                     : REAL;        (* MPC horizon step 3 predicted state 3 *)
    rMPC_X_Ref_3_3                 : REAL;        (* MPC horizon step 3 reference state 3 *)
    rMPC_Lambda_3_3                : REAL;        (* MPC horizon step 3 adjoint costate 3 *)
    rMPC_X_3_4                     : REAL;        (* MPC horizon step 3 predicted state 4 *)
    rMPC_X_Ref_3_4                 : REAL;        (* MPC horizon step 3 reference state 4 *)
    rMPC_Lambda_3_4                : REAL;        (* MPC horizon step 3 adjoint costate 4 *)
    rMPC_X_3_5                     : REAL;        (* MPC horizon step 3 predicted state 5 *)
    rMPC_X_Ref_3_5                 : REAL;        (* MPC horizon step 3 reference state 5 *)
    rMPC_Lambda_3_5                : REAL;        (* MPC horizon step 3 adjoint costate 5 *)
    rMPC_X_3_6                     : REAL;        (* MPC horizon step 3 predicted state 6 *)
    rMPC_X_Ref_3_6                 : REAL;        (* MPC horizon step 3 reference state 6 *)
    rMPC_Lambda_3_6                : REAL;        (* MPC horizon step 3 adjoint costate 6 *)
    rMPC_X_3_7                     : REAL;        (* MPC horizon step 3 predicted state 7 *)
    rMPC_X_Ref_3_7                 : REAL;        (* MPC horizon step 3 reference state 7 *)
    rMPC_Lambda_3_7                : REAL;        (* MPC horizon step 3 adjoint costate 7 *)
    rMPC_X_3_8                     : REAL;        (* MPC horizon step 3 predicted state 8 *)
    rMPC_X_Ref_3_8                 : REAL;        (* MPC horizon step 3 reference state 8 *)
    rMPC_Lambda_3_8                : REAL;        (* MPC horizon step 3 adjoint costate 8 *)
    rMPC_X_4_1                     : REAL;        (* MPC horizon step 4 predicted state 1 *)
    rMPC_X_Ref_4_1                 : REAL;        (* MPC horizon step 4 reference state 1 *)
    rMPC_Lambda_4_1                : REAL;        (* MPC horizon step 4 adjoint costate 1 *)
    rMPC_X_4_2                     : REAL;        (* MPC horizon step 4 predicted state 2 *)
    rMPC_X_Ref_4_2                 : REAL;        (* MPC horizon step 4 reference state 2 *)
    rMPC_Lambda_4_2                : REAL;        (* MPC horizon step 4 adjoint costate 2 *)
    rMPC_X_4_3                     : REAL;        (* MPC horizon step 4 predicted state 3 *)
    rMPC_X_Ref_4_3                 : REAL;        (* MPC horizon step 4 reference state 3 *)
    rMPC_Lambda_4_3                : REAL;        (* MPC horizon step 4 adjoint costate 3 *)
    rMPC_X_4_4                     : REAL;        (* MPC horizon step 4 predicted state 4 *)
    rMPC_X_Ref_4_4                 : REAL;        (* MPC horizon step 4 reference state 4 *)
    rMPC_Lambda_4_4                : REAL;        (* MPC horizon step 4 adjoint costate 4 *)
    rMPC_X_4_5                     : REAL;        (* MPC horizon step 4 predicted state 5 *)
    rMPC_X_Ref_4_5                 : REAL;        (* MPC horizon step 4 reference state 5 *)
    rMPC_Lambda_4_5                : REAL;        (* MPC horizon step 4 adjoint costate 5 *)
    rMPC_X_4_6                     : REAL;        (* MPC horizon step 4 predicted state 6 *)
    rMPC_X_Ref_4_6                 : REAL;        (* MPC horizon step 4 reference state 6 *)
    rMPC_Lambda_4_6                : REAL;        (* MPC horizon step 4 adjoint costate 6 *)
    rMPC_X_4_7                     : REAL;        (* MPC horizon step 4 predicted state 7 *)
    rMPC_X_Ref_4_7                 : REAL;        (* MPC horizon step 4 reference state 7 *)
    rMPC_Lambda_4_7                : REAL;        (* MPC horizon step 4 adjoint costate 7 *)
    rMPC_X_4_8                     : REAL;        (* MPC horizon step 4 predicted state 8 *)
    rMPC_X_Ref_4_8                 : REAL;        (* MPC horizon step 4 reference state 8 *)
    rMPC_Lambda_4_8                : REAL;        (* MPC horizon step 4 adjoint costate 8 *)
    rMPC_X_5_1                     : REAL;        (* MPC horizon step 5 predicted state 1 *)
    rMPC_X_Ref_5_1                 : REAL;        (* MPC horizon step 5 reference state 1 *)
    rMPC_Lambda_5_1                : REAL;        (* MPC horizon step 5 adjoint costate 1 *)
    rMPC_X_5_2                     : REAL;        (* MPC horizon step 5 predicted state 2 *)
    rMPC_X_Ref_5_2                 : REAL;        (* MPC horizon step 5 reference state 2 *)
    rMPC_Lambda_5_2                : REAL;        (* MPC horizon step 5 adjoint costate 2 *)
    rMPC_X_5_3                     : REAL;        (* MPC horizon step 5 predicted state 3 *)
    rMPC_X_Ref_5_3                 : REAL;        (* MPC horizon step 5 reference state 3 *)
    rMPC_Lambda_5_3                : REAL;        (* MPC horizon step 5 adjoint costate 3 *)
    rMPC_X_5_4                     : REAL;        (* MPC horizon step 5 predicted state 4 *)
    rMPC_X_Ref_5_4                 : REAL;        (* MPC horizon step 5 reference state 4 *)
    rMPC_Lambda_5_4                : REAL;        (* MPC horizon step 5 adjoint costate 4 *)
    rMPC_X_5_5                     : REAL;        (* MPC horizon step 5 predicted state 5 *)
    rMPC_X_Ref_5_5                 : REAL;        (* MPC horizon step 5 reference state 5 *)
    rMPC_Lambda_5_5                : REAL;        (* MPC horizon step 5 adjoint costate 5 *)
    rMPC_X_5_6                     : REAL;        (* MPC horizon step 5 predicted state 6 *)
    rMPC_X_Ref_5_6                 : REAL;        (* MPC horizon step 5 reference state 6 *)
    rMPC_Lambda_5_6                : REAL;        (* MPC horizon step 5 adjoint costate 6 *)
    rMPC_X_5_7                     : REAL;        (* MPC horizon step 5 predicted state 7 *)
    rMPC_X_Ref_5_7                 : REAL;        (* MPC horizon step 5 reference state 7 *)
    rMPC_Lambda_5_7                : REAL;        (* MPC horizon step 5 adjoint costate 7 *)
    rMPC_X_5_8                     : REAL;        (* MPC horizon step 5 predicted state 8 *)
    rMPC_X_Ref_5_8                 : REAL;        (* MPC horizon step 5 reference state 8 *)
    rMPC_Lambda_5_8                : REAL;        (* MPC horizon step 5 adjoint costate 8 *)
    rMPC_X_6_1                     : REAL;        (* MPC horizon step 6 predicted state 1 *)
    rMPC_X_Ref_6_1                 : REAL;        (* MPC horizon step 6 reference state 1 *)
    rMPC_Lambda_6_1                : REAL;        (* MPC horizon step 6 adjoint costate 1 *)
    rMPC_X_6_2                     : REAL;        (* MPC horizon step 6 predicted state 2 *)
    rMPC_X_Ref_6_2                 : REAL;        (* MPC horizon step 6 reference state 2 *)
    rMPC_Lambda_6_2                : REAL;        (* MPC horizon step 6 adjoint costate 2 *)
    rMPC_X_6_3                     : REAL;        (* MPC horizon step 6 predicted state 3 *)
    rMPC_X_Ref_6_3                 : REAL;        (* MPC horizon step 6 reference state 3 *)
    rMPC_Lambda_6_3                : REAL;        (* MPC horizon step 6 adjoint costate 3 *)
    rMPC_X_6_4                     : REAL;        (* MPC horizon step 6 predicted state 4 *)
    rMPC_X_Ref_6_4                 : REAL;        (* MPC horizon step 6 reference state 4 *)
    rMPC_Lambda_6_4                : REAL;        (* MPC horizon step 6 adjoint costate 4 *)
    rMPC_X_6_5                     : REAL;        (* MPC horizon step 6 predicted state 5 *)
    rMPC_X_Ref_6_5                 : REAL;        (* MPC horizon step 6 reference state 5 *)
    rMPC_Lambda_6_5                : REAL;        (* MPC horizon step 6 adjoint costate 5 *)
    rMPC_X_6_6                     : REAL;        (* MPC horizon step 6 predicted state 6 *)
    rMPC_X_Ref_6_6                 : REAL;        (* MPC horizon step 6 reference state 6 *)
    rMPC_Lambda_6_6                : REAL;        (* MPC horizon step 6 adjoint costate 6 *)
    rMPC_X_6_7                     : REAL;        (* MPC horizon step 6 predicted state 7 *)
    rMPC_X_Ref_6_7                 : REAL;        (* MPC horizon step 6 reference state 7 *)
    rMPC_Lambda_6_7                : REAL;        (* MPC horizon step 6 adjoint costate 7 *)
    rMPC_X_6_8                     : REAL;        (* MPC horizon step 6 predicted state 8 *)
    rMPC_X_Ref_6_8                 : REAL;        (* MPC horizon step 6 reference state 8 *)
    rMPC_Lambda_6_8                : REAL;        (* MPC horizon step 6 adjoint costate 8 *)
    rMPC_X_7_1                     : REAL;        (* MPC horizon step 7 predicted state 1 *)
    rMPC_X_Ref_7_1                 : REAL;        (* MPC horizon step 7 reference state 1 *)
    rMPC_Lambda_7_1                : REAL;        (* MPC horizon step 7 adjoint costate 1 *)
    rMPC_X_7_2                     : REAL;        (* MPC horizon step 7 predicted state 2 *)
    rMPC_X_Ref_7_2                 : REAL;        (* MPC horizon step 7 reference state 2 *)
    rMPC_Lambda_7_2                : REAL;        (* MPC horizon step 7 adjoint costate 2 *)
    rMPC_X_7_3                     : REAL;        (* MPC horizon step 7 predicted state 3 *)
    rMPC_X_Ref_7_3                 : REAL;        (* MPC horizon step 7 reference state 3 *)
    rMPC_Lambda_7_3                : REAL;        (* MPC horizon step 7 adjoint costate 3 *)
    rMPC_X_7_4                     : REAL;        (* MPC horizon step 7 predicted state 4 *)
    rMPC_X_Ref_7_4                 : REAL;        (* MPC horizon step 7 reference state 4 *)
    rMPC_Lambda_7_4                : REAL;        (* MPC horizon step 7 adjoint costate 4 *)
    rMPC_X_7_5                     : REAL;        (* MPC horizon step 7 predicted state 5 *)
    rMPC_X_Ref_7_5                 : REAL;        (* MPC horizon step 7 reference state 5 *)
    rMPC_Lambda_7_5                : REAL;        (* MPC horizon step 7 adjoint costate 5 *)
    rMPC_X_7_6                     : REAL;        (* MPC horizon step 7 predicted state 6 *)
    rMPC_X_Ref_7_6                 : REAL;        (* MPC horizon step 7 reference state 6 *)
    rMPC_Lambda_7_6                : REAL;        (* MPC horizon step 7 adjoint costate 6 *)
    rMPC_X_7_7                     : REAL;        (* MPC horizon step 7 predicted state 7 *)
    rMPC_X_Ref_7_7                 : REAL;        (* MPC horizon step 7 reference state 7 *)
    rMPC_Lambda_7_7                : REAL;        (* MPC horizon step 7 adjoint costate 7 *)
    rMPC_X_7_8                     : REAL;        (* MPC horizon step 7 predicted state 8 *)
    rMPC_X_Ref_7_8                 : REAL;        (* MPC horizon step 7 reference state 8 *)
    rMPC_Lambda_7_8                : REAL;        (* MPC horizon step 7 adjoint costate 8 *)
    rMPC_X_8_1                     : REAL;        (* MPC horizon step 8 predicted state 1 *)
    rMPC_X_Ref_8_1                 : REAL;        (* MPC horizon step 8 reference state 1 *)
    rMPC_Lambda_8_1                : REAL;        (* MPC horizon step 8 adjoint costate 1 *)
    rMPC_X_8_2                     : REAL;        (* MPC horizon step 8 predicted state 2 *)
    rMPC_X_Ref_8_2                 : REAL;        (* MPC horizon step 8 reference state 2 *)
    rMPC_Lambda_8_2                : REAL;        (* MPC horizon step 8 adjoint costate 2 *)
    rMPC_X_8_3                     : REAL;        (* MPC horizon step 8 predicted state 3 *)
    rMPC_X_Ref_8_3                 : REAL;        (* MPC horizon step 8 reference state 3 *)
    rMPC_Lambda_8_3                : REAL;        (* MPC horizon step 8 adjoint costate 3 *)
    rMPC_X_8_4                     : REAL;        (* MPC horizon step 8 predicted state 4 *)
    rMPC_X_Ref_8_4                 : REAL;        (* MPC horizon step 8 reference state 4 *)
    rMPC_Lambda_8_4                : REAL;        (* MPC horizon step 8 adjoint costate 4 *)
    rMPC_X_8_5                     : REAL;        (* MPC horizon step 8 predicted state 5 *)
    rMPC_X_Ref_8_5                 : REAL;        (* MPC horizon step 8 reference state 5 *)
    rMPC_Lambda_8_5                : REAL;        (* MPC horizon step 8 adjoint costate 5 *)
    rMPC_X_8_6                     : REAL;        (* MPC horizon step 8 predicted state 6 *)
    rMPC_X_Ref_8_6                 : REAL;        (* MPC horizon step 8 reference state 6 *)
    rMPC_Lambda_8_6                : REAL;        (* MPC horizon step 8 adjoint costate 6 *)
    rMPC_X_8_7                     : REAL;        (* MPC horizon step 8 predicted state 7 *)
    rMPC_X_Ref_8_7                 : REAL;        (* MPC horizon step 8 reference state 7 *)
    rMPC_Lambda_8_7                : REAL;        (* MPC horizon step 8 adjoint costate 7 *)
    rMPC_X_8_8                     : REAL;        (* MPC horizon step 8 predicted state 8 *)
    rMPC_X_Ref_8_8                 : REAL;        (* MPC horizon step 8 reference state 8 *)
    rMPC_Lambda_8_8                : REAL;        (* MPC horizon step 8 adjoint costate 8 *)
    rMPC_U_0_1                     : REAL;        (* MPC horizon step 0 control input 1 *)
    rMPC_Grad_0_1                  : REAL;        (* MPC horizon step 0 cost gradient input 1 *)
    rMPC_DeltaU_0_1                : REAL;        (* MPC horizon step 0 rate-of-change input 1 *)
    rMPC_U_0_2                     : REAL;        (* MPC horizon step 0 control input 2 *)
    rMPC_Grad_0_2                  : REAL;        (* MPC horizon step 0 cost gradient input 2 *)
    rMPC_DeltaU_0_2                : REAL;        (* MPC horizon step 0 rate-of-change input 2 *)
    rMPC_U_0_3                     : REAL;        (* MPC horizon step 0 control input 3 *)
    rMPC_Grad_0_3                  : REAL;        (* MPC horizon step 0 cost gradient input 3 *)
    rMPC_DeltaU_0_3                : REAL;        (* MPC horizon step 0 rate-of-change input 3 *)
    rMPC_U_0_4                     : REAL;        (* MPC horizon step 0 control input 4 *)
    rMPC_Grad_0_4                  : REAL;        (* MPC horizon step 0 cost gradient input 4 *)
    rMPC_DeltaU_0_4                : REAL;        (* MPC horizon step 0 rate-of-change input 4 *)
    rMPC_U_1_1                     : REAL;        (* MPC horizon step 1 control input 1 *)
    rMPC_Grad_1_1                  : REAL;        (* MPC horizon step 1 cost gradient input 1 *)
    rMPC_DeltaU_1_1                : REAL;        (* MPC horizon step 1 rate-of-change input 1 *)
    rMPC_U_1_2                     : REAL;        (* MPC horizon step 1 control input 2 *)
    rMPC_Grad_1_2                  : REAL;        (* MPC horizon step 1 cost gradient input 2 *)
    rMPC_DeltaU_1_2                : REAL;        (* MPC horizon step 1 rate-of-change input 2 *)
    rMPC_U_1_3                     : REAL;        (* MPC horizon step 1 control input 3 *)
    rMPC_Grad_1_3                  : REAL;        (* MPC horizon step 1 cost gradient input 3 *)
    rMPC_DeltaU_1_3                : REAL;        (* MPC horizon step 1 rate-of-change input 3 *)
    rMPC_U_1_4                     : REAL;        (* MPC horizon step 1 control input 4 *)
    rMPC_Grad_1_4                  : REAL;        (* MPC horizon step 1 cost gradient input 4 *)
    rMPC_DeltaU_1_4                : REAL;        (* MPC horizon step 1 rate-of-change input 4 *)
    rMPC_U_2_1                     : REAL;        (* MPC horizon step 2 control input 1 *)
    rMPC_Grad_2_1                  : REAL;        (* MPC horizon step 2 cost gradient input 1 *)
    rMPC_DeltaU_2_1                : REAL;        (* MPC horizon step 2 rate-of-change input 1 *)
    rMPC_U_2_2                     : REAL;        (* MPC horizon step 2 control input 2 *)
    rMPC_Grad_2_2                  : REAL;        (* MPC horizon step 2 cost gradient input 2 *)
    rMPC_DeltaU_2_2                : REAL;        (* MPC horizon step 2 rate-of-change input 2 *)
    rMPC_U_2_3                     : REAL;        (* MPC horizon step 2 control input 3 *)
    rMPC_Grad_2_3                  : REAL;        (* MPC horizon step 2 cost gradient input 3 *)
    rMPC_DeltaU_2_3                : REAL;        (* MPC horizon step 2 rate-of-change input 3 *)
    rMPC_U_2_4                     : REAL;        (* MPC horizon step 2 control input 4 *)
    rMPC_Grad_2_4                  : REAL;        (* MPC horizon step 2 cost gradient input 4 *)
    rMPC_DeltaU_2_4                : REAL;        (* MPC horizon step 2 rate-of-change input 4 *)
    rMPC_U_3_1                     : REAL;        (* MPC horizon step 3 control input 1 *)
    rMPC_Grad_3_1                  : REAL;        (* MPC horizon step 3 cost gradient input 1 *)
    rMPC_DeltaU_3_1                : REAL;        (* MPC horizon step 3 rate-of-change input 1 *)
    rMPC_U_3_2                     : REAL;        (* MPC horizon step 3 control input 2 *)
    rMPC_Grad_3_2                  : REAL;        (* MPC horizon step 3 cost gradient input 2 *)
    rMPC_DeltaU_3_2                : REAL;        (* MPC horizon step 3 rate-of-change input 2 *)
    rMPC_U_3_3                     : REAL;        (* MPC horizon step 3 control input 3 *)
    rMPC_Grad_3_3                  : REAL;        (* MPC horizon step 3 cost gradient input 3 *)
    rMPC_DeltaU_3_3                : REAL;        (* MPC horizon step 3 rate-of-change input 3 *)
    rMPC_U_3_4                     : REAL;        (* MPC horizon step 3 control input 4 *)
    rMPC_Grad_3_4                  : REAL;        (* MPC horizon step 3 cost gradient input 4 *)
    rMPC_DeltaU_3_4                : REAL;        (* MPC horizon step 3 rate-of-change input 4 *)
    rMPC_U_4_1                     : REAL;        (* MPC horizon step 4 control input 1 *)
    rMPC_Grad_4_1                  : REAL;        (* MPC horizon step 4 cost gradient input 1 *)
    rMPC_DeltaU_4_1                : REAL;        (* MPC horizon step 4 rate-of-change input 1 *)
    rMPC_U_4_2                     : REAL;        (* MPC horizon step 4 control input 2 *)
    rMPC_Grad_4_2                  : REAL;        (* MPC horizon step 4 cost gradient input 2 *)
    rMPC_DeltaU_4_2                : REAL;        (* MPC horizon step 4 rate-of-change input 2 *)
    rMPC_U_4_3                     : REAL;        (* MPC horizon step 4 control input 3 *)
    rMPC_Grad_4_3                  : REAL;        (* MPC horizon step 4 cost gradient input 3 *)
    rMPC_DeltaU_4_3                : REAL;        (* MPC horizon step 4 rate-of-change input 3 *)
    rMPC_U_4_4                     : REAL;        (* MPC horizon step 4 control input 4 *)
    rMPC_Grad_4_4                  : REAL;        (* MPC horizon step 4 cost gradient input 4 *)
    rMPC_DeltaU_4_4                : REAL;        (* MPC horizon step 4 rate-of-change input 4 *)
    rMPC_U_5_1                     : REAL;        (* MPC horizon step 5 control input 1 *)
    rMPC_Grad_5_1                  : REAL;        (* MPC horizon step 5 cost gradient input 1 *)
    rMPC_DeltaU_5_1                : REAL;        (* MPC horizon step 5 rate-of-change input 1 *)
    rMPC_U_5_2                     : REAL;        (* MPC horizon step 5 control input 2 *)
    rMPC_Grad_5_2                  : REAL;        (* MPC horizon step 5 cost gradient input 2 *)
    rMPC_DeltaU_5_2                : REAL;        (* MPC horizon step 5 rate-of-change input 2 *)
    rMPC_U_5_3                     : REAL;        (* MPC horizon step 5 control input 3 *)
    rMPC_Grad_5_3                  : REAL;        (* MPC horizon step 5 cost gradient input 3 *)
    rMPC_DeltaU_5_3                : REAL;        (* MPC horizon step 5 rate-of-change input 3 *)
    rMPC_U_5_4                     : REAL;        (* MPC horizon step 5 control input 4 *)
    rMPC_Grad_5_4                  : REAL;        (* MPC horizon step 5 cost gradient input 4 *)
    rMPC_DeltaU_5_4                : REAL;        (* MPC horizon step 5 rate-of-change input 4 *)
    rMPC_U_6_1                     : REAL;        (* MPC horizon step 6 control input 1 *)
    rMPC_Grad_6_1                  : REAL;        (* MPC horizon step 6 cost gradient input 1 *)
    rMPC_DeltaU_6_1                : REAL;        (* MPC horizon step 6 rate-of-change input 1 *)
    rMPC_U_6_2                     : REAL;        (* MPC horizon step 6 control input 2 *)
    rMPC_Grad_6_2                  : REAL;        (* MPC horizon step 6 cost gradient input 2 *)
    rMPC_DeltaU_6_2                : REAL;        (* MPC horizon step 6 rate-of-change input 2 *)
    rMPC_U_6_3                     : REAL;        (* MPC horizon step 6 control input 3 *)
    rMPC_Grad_6_3                  : REAL;        (* MPC horizon step 6 cost gradient input 3 *)
    rMPC_DeltaU_6_3                : REAL;        (* MPC horizon step 6 rate-of-change input 3 *)
    rMPC_U_6_4                     : REAL;        (* MPC horizon step 6 control input 4 *)
    rMPC_Grad_6_4                  : REAL;        (* MPC horizon step 6 cost gradient input 4 *)
    rMPC_DeltaU_6_4                : REAL;        (* MPC horizon step 6 rate-of-change input 4 *)
    rMPC_U_7_1                     : REAL;        (* MPC horizon step 7 control input 1 *)
    rMPC_Grad_7_1                  : REAL;        (* MPC horizon step 7 cost gradient input 1 *)
    rMPC_DeltaU_7_1                : REAL;        (* MPC horizon step 7 rate-of-change input 1 *)
    rMPC_U_7_2                     : REAL;        (* MPC horizon step 7 control input 2 *)
    rMPC_Grad_7_2                  : REAL;        (* MPC horizon step 7 cost gradient input 2 *)
    rMPC_DeltaU_7_2                : REAL;        (* MPC horizon step 7 rate-of-change input 2 *)
    rMPC_U_7_3                     : REAL;        (* MPC horizon step 7 control input 3 *)
    rMPC_Grad_7_3                  : REAL;        (* MPC horizon step 7 cost gradient input 3 *)
    rMPC_DeltaU_7_3                : REAL;        (* MPC horizon step 7 rate-of-change input 3 *)
    rMPC_U_7_4                     : REAL;        (* MPC horizon step 7 control input 4 *)
    rMPC_Grad_7_4                  : REAL;        (* MPC horizon step 7 cost gradient input 4 *)
    rMPC_DeltaU_7_4                : REAL;        (* MPC horizon step 7 rate-of-change input 4 *)
    rMPC_Q_Diag_1                  : REAL;        (* MPC state tracking penalty weight Q[1,1] *)
    rMPC_P_Diag_1                  : REAL;        (* MPC terminal state penalty weight P[1,1] *)
    rMPC_Q_Diag_2                  : REAL;        (* MPC state tracking penalty weight Q[2,2] *)
    rMPC_P_Diag_2                  : REAL;        (* MPC terminal state penalty weight P[2,2] *)
    rMPC_Q_Diag_3                  : REAL;        (* MPC state tracking penalty weight Q[3,3] *)
    rMPC_P_Diag_3                  : REAL;        (* MPC terminal state penalty weight P[3,3] *)
    rMPC_Q_Diag_4                  : REAL;        (* MPC state tracking penalty weight Q[4,4] *)
    rMPC_P_Diag_4                  : REAL;        (* MPC terminal state penalty weight P[4,4] *)
    rMPC_Q_Diag_5                  : REAL;        (* MPC state tracking penalty weight Q[5,5] *)
    rMPC_P_Diag_5                  : REAL;        (* MPC terminal state penalty weight P[5,5] *)
    rMPC_Q_Diag_6                  : REAL;        (* MPC state tracking penalty weight Q[6,6] *)
    rMPC_P_Diag_6                  : REAL;        (* MPC terminal state penalty weight P[6,6] *)
    rMPC_Q_Diag_7                  : REAL;        (* MPC state tracking penalty weight Q[7,7] *)
    rMPC_P_Diag_7                  : REAL;        (* MPC terminal state penalty weight P[7,7] *)
    rMPC_Q_Diag_8                  : REAL;        (* MPC state tracking penalty weight Q[8,8] *)
    rMPC_P_Diag_8                  : REAL;        (* MPC terminal state penalty weight P[8,8] *)
    rMPC_R_Diag_1                  : REAL;        (* MPC actuator effort penalty weight R[1,1] *)
    rMPC_RDelta_Diag_1             : REAL;        (* MPC actuator slew rate penalty weight R_delta[1,1] *)
    rMPC_R_Diag_2                  : REAL;        (* MPC actuator effort penalty weight R[2,2] *)
    rMPC_RDelta_Diag_2             : REAL;        (* MPC actuator slew rate penalty weight R_delta[2,2] *)
    rMPC_R_Diag_3                  : REAL;        (* MPC actuator effort penalty weight R[3,3] *)
    rMPC_RDelta_Diag_3             : REAL;        (* MPC actuator slew rate penalty weight R_delta[3,3] *)
    rMPC_R_Diag_4                  : REAL;        (* MPC actuator effort penalty weight R[4,4] *)
    rMPC_RDelta_Diag_4             : REAL;        (* MPC actuator slew rate penalty weight R_delta[4,4] *)
    rMPC_AlphaPGD                 : REAL := 0.015;      (* Projected gradient descent step size alpha [-] *)
    rMPC_TotalCost                : REAL;               (* Evaluated quadratic objective cost J [-] *)
    rMPC_StateCost                : REAL;               (* Evaluated state tracking error cost J_state [-] *)
    rMPC_InputCost                : REAL;               (* Evaluated control effort cost J_input [-] *)

    (* ========================================================================= *)
    (* 3. SENSOR TRIAD 2oo3 TMR INTERNAL TIMERS & DIAGNOSTICS (7 TRIADS)         *)
    (* ========================================================================= *)
    (* --- 2oo3 Triad: Pyrometer --- *)
    rPyrometer_DevAB                    : REAL;        (* Pairwise absolute discrepancy Ch A - Ch B *)
    rPyrometer_DevBC                    : REAL;        (* Pairwise absolute discrepancy Ch B - Ch C *)
    rPyrometer_DevCA                    : REAL;        (* Pairwise absolute discrepancy Ch C - Ch A *)
    rPyrometer_MaxDevAllowed            : REAL;        (* Maximum permissive deviation threshold *)
    tPyrometer_DiscrepancyTimerAB       : TON;         (* Discrepancy persistence debounce timer AB *)
    tPyrometer_DiscrepancyTimerBC       : TON;         (* Discrepancy persistence debounce timer BC *)
    tPyrometer_DiscrepancyTimerCA       : TON;         (* Discrepancy persistence debounce timer CA *)
    bPyrometer_ChA_Healthy              : BOOL;        (* Channel A validated health status *)
    bPyrometer_ChB_Healthy              : BOOL;        (* Channel B validated health status *)
    bPyrometer_ChC_Healthy              : BOOL;        (* Channel C validated health status *)
    iPyrometer_HealthyChannelCount      : INT;         (* Number of currently healthy channels [0..3] *)
    bPyrometer_DegradedOperation        : BOOL;        (* Operates on 1oo2 or 1oo1 fallback mode *)
    bPyrometer_CompleteFailure          : BOOL;        (* All channels failed trip permissive *)
    rPyrometer_VotedOutput              : REAL;        (* Bumpless voted result *)
    rPyrometer_PrevOutput               : REAL;        (* Previous execution voted result *)
    rPyrometer_SlewLimit                : REAL;        (* Maximum allowed output slew rate per cycle *)
    (* --- 2oo3 Triad: HeaterTCTop --- *)
    rHeaterTCTop_DevAB                    : REAL;        (* Pairwise absolute discrepancy Ch A - Ch B *)
    rHeaterTCTop_DevBC                    : REAL;        (* Pairwise absolute discrepancy Ch B - Ch C *)
    rHeaterTCTop_DevCA                    : REAL;        (* Pairwise absolute discrepancy Ch C - Ch A *)
    rHeaterTCTop_MaxDevAllowed            : REAL;        (* Maximum permissive deviation threshold *)
    tHeaterTCTop_DiscrepancyTimerAB       : TON;         (* Discrepancy persistence debounce timer AB *)
    tHeaterTCTop_DiscrepancyTimerBC       : TON;         (* Discrepancy persistence debounce timer BC *)
    tHeaterTCTop_DiscrepancyTimerCA       : TON;         (* Discrepancy persistence debounce timer CA *)
    bHeaterTCTop_ChA_Healthy              : BOOL;        (* Channel A validated health status *)
    bHeaterTCTop_ChB_Healthy              : BOOL;        (* Channel B validated health status *)
    bHeaterTCTop_ChC_Healthy              : BOOL;        (* Channel C validated health status *)
    iHeaterTCTop_HealthyChannelCount      : INT;         (* Number of currently healthy channels [0..3] *)
    bHeaterTCTop_DegradedOperation        : BOOL;        (* Operates on 1oo2 or 1oo1 fallback mode *)
    bHeaterTCTop_CompleteFailure          : BOOL;        (* All channels failed trip permissive *)
    rHeaterTCTop_VotedOutput              : REAL;        (* Bumpless voted result *)
    rHeaterTCTop_PrevOutput               : REAL;        (* Previous execution voted result *)
    rHeaterTCTop_SlewLimit                : REAL;        (* Maximum allowed output slew rate per cycle *)
    (* --- 2oo3 Triad: HeaterTC --- *)
    rHeaterTC_DevAB                    : REAL;        (* Pairwise absolute discrepancy Ch A - Ch B *)
    rHeaterTC_DevBC                    : REAL;        (* Pairwise absolute discrepancy Ch B - Ch C *)
    rHeaterTC_DevCA                    : REAL;        (* Pairwise absolute discrepancy Ch C - Ch A *)
    rHeaterTC_MaxDevAllowed            : REAL;        (* Maximum permissive deviation threshold *)
    tHeaterTC_DiscrepancyTimerAB       : TON;         (* Discrepancy persistence debounce timer AB *)
    tHeaterTC_DiscrepancyTimerBC       : TON;         (* Discrepancy persistence debounce timer BC *)
    tHeaterTC_DiscrepancyTimerCA       : TON;         (* Discrepancy persistence debounce timer CA *)
    bHeaterTC_ChA_Healthy              : BOOL;        (* Channel A validated health status *)
    bHeaterTC_ChB_Healthy              : BOOL;        (* Channel B validated health status *)
    bHeaterTC_ChC_Healthy              : BOOL;        (* Channel C validated health status *)
    iHeaterTC_HealthyChannelCount      : INT;         (* Number of currently healthy channels [0..3] *)
    bHeaterTC_DegradedOperation        : BOOL;        (* Operates on 1oo2 or 1oo1 fallback mode *)
    bHeaterTC_CompleteFailure          : BOOL;        (* All channels failed trip permissive *)
    rHeaterTC_VotedOutput              : REAL;        (* Bumpless voted result *)
    rHeaterTC_PrevOutput               : REAL;        (* Previous execution voted result *)
    rHeaterTC_SlewLimit                : REAL;        (* Maximum allowed output slew rate per cycle *)
    (* --- 2oo3 Triad: HeaterTCBot --- *)
    rHeaterTCBot_DevAB                    : REAL;        (* Pairwise absolute discrepancy Ch A - Ch B *)
    rHeaterTCBot_DevBC                    : REAL;        (* Pairwise absolute discrepancy Ch B - Ch C *)
    rHeaterTCBot_DevCA                    : REAL;        (* Pairwise absolute discrepancy Ch C - Ch A *)
    rHeaterTCBot_MaxDevAllowed            : REAL;        (* Maximum permissive deviation threshold *)
    tHeaterTCBot_DiscrepancyTimerAB       : TON;         (* Discrepancy persistence debounce timer AB *)
    tHeaterTCBot_DiscrepancyTimerBC       : TON;         (* Discrepancy persistence debounce timer BC *)
    tHeaterTCBot_DiscrepancyTimerCA       : TON;         (* Discrepancy persistence debounce timer CA *)
    bHeaterTCBot_ChA_Healthy              : BOOL;        (* Channel A validated health status *)
    bHeaterTCBot_ChB_Healthy              : BOOL;        (* Channel B validated health status *)
    bHeaterTCBot_ChC_Healthy              : BOOL;        (* Channel C validated health status *)
    iHeaterTCBot_HealthyChannelCount      : INT;         (* Number of currently healthy channels [0..3] *)
    bHeaterTCBot_DegradedOperation        : BOOL;        (* Operates on 1oo2 or 1oo1 fallback mode *)
    bHeaterTCBot_CompleteFailure          : BOOL;        (* All channels failed trip permissive *)
    rHeaterTCBot_VotedOutput              : REAL;        (* Bumpless voted result *)
    rHeaterTCBot_PrevOutput               : REAL;        (* Previous execution voted result *)
    rHeaterTCBot_SlewLimit                : REAL;        (* Maximum allowed output slew rate per cycle *)
    (* --- 2oo3 Triad: Vacuum --- *)
    rVacuum_DevAB                    : REAL;        (* Pairwise absolute discrepancy Ch A - Ch B *)
    rVacuum_DevBC                    : REAL;        (* Pairwise absolute discrepancy Ch B - Ch C *)
    rVacuum_DevCA                    : REAL;        (* Pairwise absolute discrepancy Ch C - Ch A *)
    rVacuum_MaxDevAllowed            : REAL;        (* Maximum permissive deviation threshold *)
    tVacuum_DiscrepancyTimerAB       : TON;         (* Discrepancy persistence debounce timer AB *)
    tVacuum_DiscrepancyTimerBC       : TON;         (* Discrepancy persistence debounce timer BC *)
    tVacuum_DiscrepancyTimerCA       : TON;         (* Discrepancy persistence debounce timer CA *)
    bVacuum_ChA_Healthy              : BOOL;        (* Channel A validated health status *)
    bVacuum_ChB_Healthy              : BOOL;        (* Channel B validated health status *)
    bVacuum_ChC_Healthy              : BOOL;        (* Channel C validated health status *)
    iVacuum_HealthyChannelCount      : INT;         (* Number of currently healthy channels [0..3] *)
    bVacuum_DegradedOperation        : BOOL;        (* Operates on 1oo2 or 1oo1 fallback mode *)
    bVacuum_CompleteFailure          : BOOL;        (* All channels failed trip permissive *)
    rVacuum_VotedOutput              : REAL;        (* Bumpless voted result *)
    rVacuum_PrevOutput               : REAL;        (* Previous execution voted result *)
    rVacuum_SlewLimit                : REAL;        (* Maximum allowed output slew rate per cycle *)
    (* --- 2oo3 Triad: SeedEncoder --- *)
    rSeedEncoder_DevAB                    : REAL;        (* Pairwise absolute discrepancy Ch A - Ch B *)
    rSeedEncoder_DevBC                    : REAL;        (* Pairwise absolute discrepancy Ch B - Ch C *)
    rSeedEncoder_DevCA                    : REAL;        (* Pairwise absolute discrepancy Ch C - Ch A *)
    rSeedEncoder_MaxDevAllowed            : REAL;        (* Maximum permissive deviation threshold *)
    tSeedEncoder_DiscrepancyTimerAB       : TON;         (* Discrepancy persistence debounce timer AB *)
    tSeedEncoder_DiscrepancyTimerBC       : TON;         (* Discrepancy persistence debounce timer BC *)
    tSeedEncoder_DiscrepancyTimerCA       : TON;         (* Discrepancy persistence debounce timer CA *)
    bSeedEncoder_ChA_Healthy              : BOOL;        (* Channel A validated health status *)
    bSeedEncoder_ChB_Healthy              : BOOL;        (* Channel B validated health status *)
    bSeedEncoder_ChC_Healthy              : BOOL;        (* Channel C validated health status *)
    iSeedEncoder_HealthyChannelCount      : INT;         (* Number of currently healthy channels [0..3] *)
    bSeedEncoder_DegradedOperation        : BOOL;        (* Operates on 1oo2 or 1oo1 fallback mode *)
    bSeedEncoder_CompleteFailure          : BOOL;        (* All channels failed trip permissive *)
    rSeedEncoder_VotedOutput              : REAL;        (* Bumpless voted result *)
    rSeedEncoder_PrevOutput               : REAL;        (* Previous execution voted result *)
    rSeedEncoder_SlewLimit                : REAL;        (* Maximum allowed output slew rate per cycle *)
    (* --- 2oo3 Triad: LoadCell --- *)
    rLoadCell_DevAB                    : REAL;        (* Pairwise absolute discrepancy Ch A - Ch B *)
    rLoadCell_DevBC                    : REAL;        (* Pairwise absolute discrepancy Ch B - Ch C *)
    rLoadCell_DevCA                    : REAL;        (* Pairwise absolute discrepancy Ch C - Ch A *)
    rLoadCell_MaxDevAllowed            : REAL;        (* Maximum permissive deviation threshold *)
    tLoadCell_DiscrepancyTimerAB       : TON;         (* Discrepancy persistence debounce timer AB *)
    tLoadCell_DiscrepancyTimerBC       : TON;         (* Discrepancy persistence debounce timer BC *)
    tLoadCell_DiscrepancyTimerCA       : TON;         (* Discrepancy persistence debounce timer CA *)
    bLoadCell_ChA_Healthy              : BOOL;        (* Channel A validated health status *)
    bLoadCell_ChB_Healthy              : BOOL;        (* Channel B validated health status *)
    bLoadCell_ChC_Healthy              : BOOL;        (* Channel C validated health status *)
    iLoadCell_HealthyChannelCount      : INT;         (* Number of currently healthy channels [0..3] *)
    bLoadCell_DegradedOperation        : BOOL;        (* Operates on 1oo2 or 1oo1 fallback mode *)
    bLoadCell_CompleteFailure          : BOOL;        (* All channels failed trip permissive *)
    rLoadCell_VotedOutput              : REAL;        (* Bumpless voted result *)
    rLoadCell_PrevOutput               : REAL;        (* Previous execution voted result *)
    rLoadCell_SlewLimit                : REAL;        (* Maximum allowed output slew rate per cycle *)

    (* ========================================================================= *)
    (* 4. 17-STAGE DETERMINISTIC PACKML FSM STATE ENUMS & TIMERS                 *)
    (* ========================================================================= *)
    ePackMLStateCurrent           : INT := 1;           (* Current PackML machine state [1..17] *)
    ePackMLStatePrevious          : INT := 1;           (* Previous PackML machine state [1..17] *)
    tPackMLStateDwellTimer        : TON;                (* Dwell timer in active PackML state *)
    timeStateDwellDuration        : TIME := T#2S;       (* Target dwell duration for current state *)
    bPackMLStateComplete          : BOOL;               (* Current state logic execution complete *)
    iCrystalPhaseCurrent          : INT := 1;           (* Detailed growth phase inside EXECUTE [1..12] *)
    iCrystalPhasePrevious         : INT := 1;           (* Previous growth phase inside EXECUTE [1..12] *)
    tCrystalPhaseDwellTimer       : TON;                (* Dwell timer for active crystal phase *)
    timePhaseDwellDuration        : TIME := T#5S;       (* Target dwell duration for active phase *)
    bCrystalPhaseComplete         : BOOL;               (* Active crystal growth phase complete flag *)
    bPhase1_PermissiveSatisfied    : BOOL;        (* Growth phase 1 entry permissives verified *)
    bPhase1_HoldConditionActive   : BOOL;        (* Growth phase 1 parameter out-of-spec hold *)
    rPhase1_PhaseElapsedMinutes   : REAL;        (* Growth phase 1 continuous elapsed run time [min] *)
    bPhase2_PermissiveSatisfied    : BOOL;        (* Growth phase 2 entry permissives verified *)
    bPhase2_HoldConditionActive   : BOOL;        (* Growth phase 2 parameter out-of-spec hold *)
    rPhase2_PhaseElapsedMinutes   : REAL;        (* Growth phase 2 continuous elapsed run time [min] *)
    bPhase3_PermissiveSatisfied    : BOOL;        (* Growth phase 3 entry permissives verified *)
    bPhase3_HoldConditionActive   : BOOL;        (* Growth phase 3 parameter out-of-spec hold *)
    rPhase3_PhaseElapsedMinutes   : REAL;        (* Growth phase 3 continuous elapsed run time [min] *)
    bPhase4_PermissiveSatisfied    : BOOL;        (* Growth phase 4 entry permissives verified *)
    bPhase4_HoldConditionActive   : BOOL;        (* Growth phase 4 parameter out-of-spec hold *)
    rPhase4_PhaseElapsedMinutes   : REAL;        (* Growth phase 4 continuous elapsed run time [min] *)
    bPhase5_PermissiveSatisfied    : BOOL;        (* Growth phase 5 entry permissives verified *)
    bPhase5_HoldConditionActive   : BOOL;        (* Growth phase 5 parameter out-of-spec hold *)
    rPhase5_PhaseElapsedMinutes   : REAL;        (* Growth phase 5 continuous elapsed run time [min] *)
    bPhase6_PermissiveSatisfied    : BOOL;        (* Growth phase 6 entry permissives verified *)
    bPhase6_HoldConditionActive   : BOOL;        (* Growth phase 6 parameter out-of-spec hold *)
    rPhase6_PhaseElapsedMinutes   : REAL;        (* Growth phase 6 continuous elapsed run time [min] *)
    bPhase7_PermissiveSatisfied    : BOOL;        (* Growth phase 7 entry permissives verified *)
    bPhase7_HoldConditionActive   : BOOL;        (* Growth phase 7 parameter out-of-spec hold *)
    rPhase7_PhaseElapsedMinutes   : REAL;        (* Growth phase 7 continuous elapsed run time [min] *)
    bPhase8_PermissiveSatisfied    : BOOL;        (* Growth phase 8 entry permissives verified *)
    bPhase8_HoldConditionActive   : BOOL;        (* Growth phase 8 parameter out-of-spec hold *)
    rPhase8_PhaseElapsedMinutes   : REAL;        (* Growth phase 8 continuous elapsed run time [min] *)
    bPhase9_PermissiveSatisfied    : BOOL;        (* Growth phase 9 entry permissives verified *)
    bPhase9_HoldConditionActive   : BOOL;        (* Growth phase 9 parameter out-of-spec hold *)
    rPhase9_PhaseElapsedMinutes   : REAL;        (* Growth phase 9 continuous elapsed run time [min] *)
    bPhase10_PermissiveSatisfied    : BOOL;        (* Growth phase 10 entry permissives verified *)
    bPhase10_HoldConditionActive   : BOOL;        (* Growth phase 10 parameter out-of-spec hold *)
    rPhase10_PhaseElapsedMinutes   : REAL;        (* Growth phase 10 continuous elapsed run time [min] *)
    bPhase11_PermissiveSatisfied    : BOOL;        (* Growth phase 11 entry permissives verified *)
    bPhase11_HoldConditionActive   : BOOL;        (* Growth phase 11 parameter out-of-spec hold *)
    rPhase11_PhaseElapsedMinutes   : REAL;        (* Growth phase 11 continuous elapsed run time [min] *)
    bPhase12_PermissiveSatisfied    : BOOL;        (* Growth phase 12 entry permissives verified *)
    bPhase12_HoldConditionActive   : BOOL;        (* Growth phase 12 parameter out-of-spec hold *)
    rPhase12_PhaseElapsedMinutes   : REAL;        (* Growth phase 12 continuous elapsed run time [min] *)

    (* ========================================================================= *)
    (* 5. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM STATES & DEBOUNCE               *)
    (* ========================================================================= *)
    (* Alarm: MeltTempRunaway (Melt temperature above runaway threshold) [deg C] *)
    rAlarm_MeltTempRunaway_HH_Limit         : REAL;        (* Critical High-High trip setpoint [deg C] *)
    rAlarm_MeltTempRunaway_H_Limit          : REAL;        (* Warning High advisory setpoint [deg C] *)
    rAlarm_MeltTempRunaway_L_Limit          : REAL;        (* Warning Low advisory setpoint [deg C] *)
    rAlarm_MeltTempRunaway_LL_Limit         : REAL;        (* Critical Low-Low trip setpoint [deg C] *)
    rAlarm_MeltTempRunaway_Deadband         : REAL;        (* Hysteresis clearing deadband [deg C] *)
    bAlarm_MeltTempRunaway_HH_Active        : BOOL;        (* High-High alarm latched status *)
    bAlarm_MeltTempRunaway_H_Active         : BOOL;        (* High alarm latched status *)
    bAlarm_MeltTempRunaway_L_Active         : BOOL;        (* Low alarm latched status *)
    bAlarm_MeltTempRunaway_LL_Active        : BOOL;        (* Low-Low alarm latched status *)
    bAlarm_MeltTempRunaway_Ack              : BOOL;        (* Alarm operator acknowledge flag *)
    tAlarm_MeltTempRunaway_HH_Debounce      : TON;         (* High-High qualification debounce timer *)
    tAlarm_MeltTempRunaway_LL_Debounce      : TON;         (* Low-Low qualification debounce timer *)
    (* Alarm: MeltTempFreeze (Melt temperature below freezing meniscus risk) [deg C] *)
    rAlarm_MeltTempFreeze_HH_Limit         : REAL;        (* Critical High-High trip setpoint [deg C] *)
    rAlarm_MeltTempFreeze_H_Limit          : REAL;        (* Warning High advisory setpoint [deg C] *)
    rAlarm_MeltTempFreeze_L_Limit          : REAL;        (* Warning Low advisory setpoint [deg C] *)
    rAlarm_MeltTempFreeze_LL_Limit         : REAL;        (* Critical Low-Low trip setpoint [deg C] *)
    rAlarm_MeltTempFreeze_Deadband         : REAL;        (* Hysteresis clearing deadband [deg C] *)
    bAlarm_MeltTempFreeze_HH_Active        : BOOL;        (* High-High alarm latched status *)
    bAlarm_MeltTempFreeze_H_Active         : BOOL;        (* High alarm latched status *)
    bAlarm_MeltTempFreeze_L_Active         : BOOL;        (* Low alarm latched status *)
    bAlarm_MeltTempFreeze_LL_Active        : BOOL;        (* Low-Low alarm latched status *)
    bAlarm_MeltTempFreeze_Ack              : BOOL;        (* Alarm operator acknowledge flag *)
    tAlarm_MeltTempFreeze_HH_Debounce      : TON;         (* High-High qualification debounce timer *)
    tAlarm_MeltTempFreeze_LL_Debounce      : TON;         (* Low-Low qualification debounce timer *)
    (* Alarm: ChamberVacuumLoss (Chamber vacuum level loss / pressure rise) [mbar] *)
    rAlarm_ChamberVacuumLoss_HH_Limit         : REAL;        (* Critical High-High trip setpoint [mbar] *)
    rAlarm_ChamberVacuumLoss_H_Limit          : REAL;        (* Warning High advisory setpoint [mbar] *)
    rAlarm_ChamberVacuumLoss_L_Limit          : REAL;        (* Warning Low advisory setpoint [mbar] *)
    rAlarm_ChamberVacuumLoss_LL_Limit         : REAL;        (* Critical Low-Low trip setpoint [mbar] *)
    rAlarm_ChamberVacuumLoss_Deadband         : REAL;        (* Hysteresis clearing deadband [mbar] *)
    bAlarm_ChamberVacuumLoss_HH_Active        : BOOL;        (* High-High alarm latched status *)
    bAlarm_ChamberVacuumLoss_H_Active         : BOOL;        (* High alarm latched status *)
    bAlarm_ChamberVacuumLoss_L_Active         : BOOL;        (* Low alarm latched status *)
    bAlarm_ChamberVacuumLoss_LL_Active        : BOOL;        (* Low-Low alarm latched status *)
    bAlarm_ChamberVacuumLoss_Ack              : BOOL;        (* Alarm operator acknowledge flag *)
    tAlarm_ChamberVacuumLoss_HH_Debounce      : TON;         (* High-High qualification debounce timer *)
    tAlarm_ChamberVacuumLoss_LL_Debounce      : TON;         (* Low-Low qualification debounce timer *)
    (* Alarm: DiameterHighDev (Ingot body diameter positive deviation) [mm] *)
    rAlarm_DiameterHighDev_HH_Limit         : REAL;        (* Critical High-High trip setpoint [mm] *)
    rAlarm_DiameterHighDev_H_Limit          : REAL;        (* Warning High advisory setpoint [mm] *)
    rAlarm_DiameterHighDev_L_Limit          : REAL;        (* Warning Low advisory setpoint [mm] *)
    rAlarm_DiameterHighDev_LL_Limit         : REAL;        (* Critical Low-Low trip setpoint [mm] *)
    rAlarm_DiameterHighDev_Deadband         : REAL;        (* Hysteresis clearing deadband [mm] *)
    bAlarm_DiameterHighDev_HH_Active        : BOOL;        (* High-High alarm latched status *)
    bAlarm_DiameterHighDev_H_Active         : BOOL;        (* High alarm latched status *)
    bAlarm_DiameterHighDev_L_Active         : BOOL;        (* Low alarm latched status *)
    bAlarm_DiameterHighDev_LL_Active        : BOOL;        (* Low-Low alarm latched status *)
    bAlarm_DiameterHighDev_Ack              : BOOL;        (* Alarm operator acknowledge flag *)
    tAlarm_DiameterHighDev_HH_Debounce      : TON;         (* High-High qualification debounce timer *)
    tAlarm_DiameterHighDev_LL_Debounce      : TON;         (* Low-Low qualification debounce timer *)
    (* Alarm: DiameterLowDev (Ingot body diameter negative necking deviation) [mm] *)
    rAlarm_DiameterLowDev_HH_Limit         : REAL;        (* Critical High-High trip setpoint [mm] *)
    rAlarm_DiameterLowDev_H_Limit          : REAL;        (* Warning High advisory setpoint [mm] *)
    rAlarm_DiameterLowDev_L_Limit          : REAL;        (* Warning Low advisory setpoint [mm] *)
    rAlarm_DiameterLowDev_LL_Limit         : REAL;        (* Critical Low-Low trip setpoint [mm] *)
    rAlarm_DiameterLowDev_Deadband         : REAL;        (* Hysteresis clearing deadband [mm] *)
    bAlarm_DiameterLowDev_HH_Active        : BOOL;        (* High-High alarm latched status *)
    bAlarm_DiameterLowDev_H_Active         : BOOL;        (* High alarm latched status *)
    bAlarm_DiameterLowDev_L_Active         : BOOL;        (* Low alarm latched status *)
    bAlarm_DiameterLowDev_LL_Active        : BOOL;        (* Low-Low alarm latched status *)
    bAlarm_DiameterLowDev_Ack              : BOOL;        (* Alarm operator acknowledge flag *)
    tAlarm_DiameterLowDev_HH_Debounce      : TON;         (* High-High qualification debounce timer *)
    tAlarm_DiameterLowDev_LL_Debounce      : TON;         (* Low-Low qualification debounce timer *)
    (* Alarm: CoolingFlowLoss (Chamber jacket cooling water total flow loss) [L/min] *)
    rAlarm_CoolingFlowLoss_HH_Limit         : REAL;        (* Critical High-High trip setpoint [L/min] *)
    rAlarm_CoolingFlowLoss_H_Limit          : REAL;        (* Warning High advisory setpoint [L/min] *)
    rAlarm_CoolingFlowLoss_L_Limit          : REAL;        (* Warning Low advisory setpoint [L/min] *)
    rAlarm_CoolingFlowLoss_LL_Limit         : REAL;        (* Critical Low-Low trip setpoint [L/min] *)
    rAlarm_CoolingFlowLoss_Deadband         : REAL;        (* Hysteresis clearing deadband [L/min] *)
    bAlarm_CoolingFlowLoss_HH_Active        : BOOL;        (* High-High alarm latched status *)
    bAlarm_CoolingFlowLoss_H_Active         : BOOL;        (* High alarm latched status *)
    bAlarm_CoolingFlowLoss_L_Active         : BOOL;        (* Low alarm latched status *)
    bAlarm_CoolingFlowLoss_LL_Active        : BOOL;        (* Low-Low alarm latched status *)
    bAlarm_CoolingFlowLoss_Ack              : BOOL;        (* Alarm operator acknowledge flag *)
    tAlarm_CoolingFlowLoss_HH_Debounce      : TON;         (* High-High qualification debounce timer *)
    tAlarm_CoolingFlowLoss_LL_Debounce      : TON;         (* Low-Low qualification debounce timer *)
    (* Alarm: SeedDriveTorqueOver (Seed lift servo motor excessive torque load) [%] *)
    rAlarm_SeedDriveTorqueOver_HH_Limit         : REAL;        (* Critical High-High trip setpoint [%] *)
    rAlarm_SeedDriveTorqueOver_H_Limit          : REAL;        (* Warning High advisory setpoint [%] *)
    rAlarm_SeedDriveTorqueOver_L_Limit          : REAL;        (* Warning Low advisory setpoint [%] *)
    rAlarm_SeedDriveTorqueOver_LL_Limit         : REAL;        (* Critical Low-Low trip setpoint [%] *)
    rAlarm_SeedDriveTorqueOver_Deadband         : REAL;        (* Hysteresis clearing deadband [%] *)
    bAlarm_SeedDriveTorqueOver_HH_Active        : BOOL;        (* High-High alarm latched status *)
    bAlarm_SeedDriveTorqueOver_H_Active         : BOOL;        (* High alarm latched status *)
    bAlarm_SeedDriveTorqueOver_L_Active         : BOOL;        (* Low alarm latched status *)
    bAlarm_SeedDriveTorqueOver_LL_Active        : BOOL;        (* Low-Low alarm latched status *)
    bAlarm_SeedDriveTorqueOver_Ack              : BOOL;        (* Alarm operator acknowledge flag *)
    tAlarm_SeedDriveTorqueOver_HH_Debounce      : TON;         (* High-High qualification debounce timer *)
    tAlarm_SeedDriveTorqueOver_LL_Debounce      : TON;         (* Low-Low qualification debounce timer *)
    (* Alarm: StructureLossDislocation (Ingot single-crystal structure loss / slip) [%] *)
    rAlarm_StructureLossDislocation_HH_Limit         : REAL;        (* Critical High-High trip setpoint [%] *)
    rAlarm_StructureLossDislocation_H_Limit          : REAL;        (* Warning High advisory setpoint [%] *)
    rAlarm_StructureLossDislocation_L_Limit          : REAL;        (* Warning Low advisory setpoint [%] *)
    rAlarm_StructureLossDislocation_LL_Limit         : REAL;        (* Critical Low-Low trip setpoint [%] *)
    rAlarm_StructureLossDislocation_Deadband         : REAL;        (* Hysteresis clearing deadband [%] *)
    bAlarm_StructureLossDislocation_HH_Active        : BOOL;        (* High-High alarm latched status *)
    bAlarm_StructureLossDislocation_H_Active         : BOOL;        (* High alarm latched status *)
    bAlarm_StructureLossDislocation_L_Active         : BOOL;        (* Low alarm latched status *)
    bAlarm_StructureLossDislocation_LL_Active        : BOOL;        (* Low-Low alarm latched status *)
    bAlarm_StructureLossDislocation_Ack              : BOOL;        (* Alarm operator acknowledge flag *)
    tAlarm_StructureLossDislocation_HH_Debounce      : TON;         (* High-High qualification debounce timer *)
    tAlarm_StructureLossDislocation_LL_Debounce      : TON;         (* Low-Low qualification debounce timer *)

    (* ========================================================================= *)
    (* 6. ISO 13849-1 CATEGORY 4 PL e SAFETY INSTRUMENTED FUNCTIONS (SIF)       *)
    (* ========================================================================= *)
    bSIF1_ChamberOverpressureTrip : BOOL;        (* SIF 1: Vacuum chamber burst disc overpressure trip *)
    bSIF2_HeaterEmergencyCrowbar  : BOOL;        (* SIF 2: 1,500 kW graphite heater emergency shunt crowbar *)
    bSIF3_WaterCollapseInterlock  : BOOL;        (* SIF 3: Water cooling jacket breach & steam risk lockout *)
    bSIF4_ArgonEmergencyPurgeTrip : BOOL;        (* SIF 4: Ingress mitigation high-flow argon inert purge *)
    bSIF5_GateValveLockoutTrip    : BOOL;        (* SIF 5: Ingot receiver isolation gate valve motion interlock *)
    bSIF6_HardwareEStopDualChTrip : BOOL;        (* SIF 6: SIL 3 hardwired Emergency Stop dual-channel loop *)
    tSafetyDiscrepancyTimerChA_B  : TON;         (* Dual-channel hardware discrepancy cross-check timer *)
    tSafetyResetHoldTimer         : TON;         (* Manual safety reset deliberate hold qualification timer *)
    bSafetyManualResetRequired    : BOOL;        (* Latched safety shutdown requiring manual maintenance reset *)
    bSafetyCircuitArmed           : BOOL;        (* Cat 4 safety channels energized and armed *)

    (* ========================================================================= *)
    (* 7. STATISTICAL PROCESS CONTROL (SPC) 300-POINT CIRCULAR BUFFER ARRAYS     *)
    (* ========================================================================= *)
    aDiameterHistoryBuffer        : ARRAY[1..300] OF REAL; (* Rolling 300-point along-length diameter buffer [mm] *)
    aOxygenHistoryBuffer          : ARRAY[1..100] OF REAL; (* Rolling 100-point interstitial oxygen buffer [ppma] *)
    iDiameterBufferHeadIdx        : INT := 1;           (* Buffer write head pointer index [1..300] *)
    iOxygenBufferHeadIdx          : INT := 1;           (* Buffer write head pointer index [1..100] *)
    iDiameterBufferCount          : INT := 0;           (* Populated buffer sample count [0..300] *)
    rDiameterRunningSum           : REAL := 0.0;        (* Running sum accumulator for diameter samples [mm] *)
    rDiameterRunningSumSq         : REAL := 0.0;        (* Running sum of squared differences for variance [mm2] *)
    rSPC_USL_mm                   : REAL := 300.5;      (* Upper specification limit for ingot diameter [mm] *)
    rSPC_LSL_mm                   : REAL := 299.5;      (* Lower specification limit for ingot diameter [mm] *)
    rSPC_Target_mm                : REAL := 300.0;      (* Nominal diameter process target [mm] *)

    (* ========================================================================= *)
    (* 8. PROCESS OEE TOTALIZERS, CYCLE TIMERS & UTILITY REGISTERS               *)
    (* ========================================================================= *)
    rOEE_TotalCampaignSeconds     : REAL := 0.0;        (* Total furnace operation seconds in current run [s] *)
    rOEE_ActiveGrowthSeconds      : REAL := 0.0;        (* Total productive single-crystal growth seconds [s] *)
    rOEE_SuspendedSeconds         : REAL := 0.0;        (* Total recipe hold / suspension seconds [s] *)
    rOEE_TotalPowerConsumed_kWh   : REAL := 0.0;        (* Cumulative electrical energy consumption [kWh] *)
    rOEE_TotalArgonConsumed_m3    : REAL := 0.0;        (* Cumulative argon gas purge volume consumed [m3] *)
    rOEE_CrystalYieldRatio        : REAL := 0.0;        (* Yield ratio of usable cylindrical body to charge mass [-] *)
    iLoopCounterIndex             : INT;                (* General iteration loop index counter *)
    rTempCalcVar1                 : REAL;               (* General purpose mathematical intermediate variable 1 *)
    rTempCalcVar2                 : REAL;               (* General purpose mathematical intermediate variable 2 *)
    rTempCalcVar3                 : REAL;               (* General purpose mathematical intermediate variable 3 *)
    rTempCalcVar4                 : REAL;               (* General purpose mathematical intermediate variable 4 *)
    bFirstScanInitialized         : BOOL := FALSE;      (* First-cycle cold start initialization complete flag *)
END_VAR

(*
=========================================================================================
  PHASE 1: COLD START INITIALIZATION & SYSTEM MATRICES PARAMETERIZATION
=========================================================================================
*)
IF NOT bFirstScanInitialized THEN
    (* Initialize Discrete State-Space Model Matrices (A 8x8, B 8x4, C 8x8, D 8x4) *)
    (* Silicon physical growth model linearized around 12-inch (300 mm) pulling operating point *)
    rA_1_1 := 0.9982;
    rA_1_2 := -0.0125;
    rA_1_3 := 0.0450;
    rA_1_4 := -0.0380;
    rA_1_5 := 0.0000;
    rA_1_6 := 0.0000;
    rA_1_7 := 0.0000;
    rA_1_8 := 0.0000;
    rA_2_1 := 0.0000;
    rA_2_2 := 0.9850;
    rA_2_3 := 0.0000;
    rA_2_4 := 0.0000;
    rA_2_5 := 0.0000;
    rA_2_6 := 0.0000;
    rA_2_7 := 0.0000;
    rA_2_8 := 0.0000;
    rA_3_1 := 0.0000;
    rA_3_2 := 0.0085;
    rA_3_3 := 0.9720;
    rA_3_4 := -0.0055;
    rA_3_5 := 0.0000;
    rA_3_6 := 0.0000;
    rA_3_7 := 0.0000;
    rA_3_8 := 0.0000;
    rA_4_1 := 0.0000;
    rA_4_2 := 0.0000;
    rA_4_3 := 0.0000;
    rA_4_4 := 0.9940;
    rA_4_5 := 0.0000;
    rA_4_6 := 0.0000;
    rA_4_7 := 0.0000;
    rA_4_8 := 0.0120;
    rA_5_1 := 0.0000;
    rA_5_2 := -0.0180;
    rA_5_3 := 0.0000;
    rA_5_4 := -0.0240;
    rA_5_5 := 0.9910;
    rA_5_6 := 0.0000;
    rA_5_7 := 0.0000;
    rA_5_8 := 0.0000;
    rA_6_1 := 0.0000;
    rA_6_2 := 0.0062;
    rA_6_3 := 0.0000;
    rA_6_4 := 0.0000;
    rA_6_5 := 0.0000;
    rA_6_6 := 0.9995;
    rA_6_7 := 0.0000;
    rA_6_8 := 0.0000;
    rA_7_1 := 0.0000;
    rA_7_2 := 0.0000;
    rA_7_3 := 0.0000;
    rA_7_4 := 0.0000;
    rA_7_5 := 0.0000;
    rA_7_6 := 0.0000;
    rA_7_7 := 0.9970;
    rA_7_8 := -0.0150;
    rA_8_1 := 0.0000;
    rA_8_2 := 0.0000;
    rA_8_3 := 0.0000;
    rA_8_4 := 0.0000;
    rA_8_5 := 0.0000;
    rA_8_6 := 0.0000;
    rA_8_7 := 0.0000;
    rA_8_8 := 0.9890;
    rB_1_1 := 0.0000;
    rB_1_2 := -0.0280;
    rB_1_3 := 0.0000;
    rB_1_4 := 0.0000;
    rB_2_1 := 0.0000;
    rB_2_2 := 0.1500;
    rB_2_3 := 0.0000;
    rB_2_4 := 0.0000;
    rB_3_1 := 0.0000;
    rB_3_2 := 0.0000;
    rB_3_3 := 0.0000;
    rB_3_4 := 0.0000;
    rB_4_1 := 0.0450;
    rB_4_2 := 0.0000;
    rB_4_3 := 0.0000;
    rB_4_4 := 0.0000;
    rB_5_1 := 0.0000;
    rB_5_2 := 0.0000;
    rB_5_3 := 0.0000;
    rB_5_4 := 0.0000;
    rB_6_1 := 0.0000;
    rB_6_2 := 0.0000;
    rB_6_3 := 0.0850;
    rB_6_4 := 0.0000;
    rB_7_1 := 0.0000;
    rB_7_2 := 0.0000;
    rB_7_3 := 0.0000;
    rB_7_4 := -0.0320;
    rB_8_1 := 0.0000;
    rB_8_2 := 0.0000;
    rB_8_3 := 0.0000;
    rB_8_4 := 0.0650;
    rC_1_1 := 1.0000;
    rC_1_2 := 0.0000;
    rC_1_3 := 0.0000;
    rC_1_4 := 0.0000;
    rC_1_5 := 0.0000;
    rC_1_6 := 0.0000;
    rC_1_7 := 0.0000;
    rC_1_8 := 0.0000;
    rC_2_1 := 0.0000;
    rC_2_2 := 1.0000;
    rC_2_3 := 0.0000;
    rC_2_4 := 0.0000;
    rC_2_5 := 0.0000;
    rC_2_6 := 0.0000;
    rC_2_7 := 0.0000;
    rC_2_8 := 0.0000;
    rC_3_1 := 0.0000;
    rC_3_2 := 0.0000;
    rC_3_3 := 1.0000;
    rC_3_4 := 0.0000;
    rC_3_5 := 0.0000;
    rC_3_6 := 0.0000;
    rC_3_7 := 0.0000;
    rC_3_8 := 0.0000;
    rC_4_1 := 0.0000;
    rC_4_2 := 0.0000;
    rC_4_3 := 0.0000;
    rC_4_4 := 1.0000;
    rC_4_5 := 0.0000;
    rC_4_6 := 0.0000;
    rC_4_7 := 0.0000;
    rC_4_8 := 0.0000;
    rC_5_1 := 0.0000;
    rC_5_2 := 0.0000;
    rC_5_3 := 0.0000;
    rC_5_4 := 0.0000;
    rC_5_5 := 1.0000;
    rC_5_6 := 0.0000;
    rC_5_7 := 0.0000;
    rC_5_8 := 0.0000;
    rC_6_1 := 0.0000;
    rC_6_2 := 0.0000;
    rC_6_3 := 0.0000;
    rC_6_4 := 0.0000;
    rC_6_5 := 0.0000;
    rC_6_6 := 1.0000;
    rC_6_7 := 0.0000;
    rC_6_8 := 0.0000;
    rC_7_1 := 0.0000;
    rC_7_2 := 0.0000;
    rC_7_3 := 0.0000;
    rC_7_4 := 0.0000;
    rC_7_5 := 0.0000;
    rC_7_6 := 0.0000;
    rC_7_7 := 1.0000;
    rC_7_8 := 0.0000;
    rC_8_1 := 0.0000;
    rC_8_2 := 0.0000;
    rC_8_3 := 0.0000;
    rC_8_4 := 0.0000;
    rC_8_5 := 0.0000;
    rC_8_6 := 0.0000;
    rC_8_7 := 0.0000;
    rC_8_8 := 1.0000;
    rD_1_1 := 0.0000;
    rD_1_2 := 0.0000;
    rD_1_3 := 0.0000;
    rD_1_4 := 0.0000;
    rD_2_1 := 0.0000;
    rD_2_2 := 0.0000;
    rD_2_3 := 0.0000;
    rD_2_4 := 0.0000;
    rD_3_1 := 0.0000;
    rD_3_2 := 0.0000;
    rD_3_3 := 0.0000;
    rD_3_4 := 0.0000;
    rD_4_1 := 0.0000;
    rD_4_2 := 0.0000;
    rD_4_3 := 0.0000;
    rD_4_4 := 0.0000;
    rD_5_1 := 0.0000;
    rD_5_2 := 0.0000;
    rD_5_3 := 0.0000;
    rD_5_4 := 0.0000;
    rD_6_1 := 0.0000;
    rD_6_2 := 0.0000;
    rD_6_3 := 0.0000;
    rD_6_4 := 0.0000;
    rD_7_1 := 0.0000;
    rD_7_2 := 0.0000;
    rD_7_3 := 0.0000;
    rD_7_4 := 0.0000;
    rD_8_1 := 0.0000;
    rD_8_2 := 0.0000;
    rD_8_3 := 0.0000;
    rD_8_4 := 0.0000;
    rL_Gain_1_1 := 0.1250;
    rL_Gain_1_2 := 0.0000;
    rL_Gain_1_3 := 0.0000;
    rL_Gain_1_4 := 0.0000;
    rL_Gain_1_5 := 0.0000;
    rL_Gain_1_6 := 0.0000;
    rL_Gain_1_7 := 0.0000;
    rL_Gain_1_8 := 0.0000;
    rL_Gain_2_1 := 0.0000;
    rL_Gain_2_2 := 0.0950;
    rL_Gain_2_3 := 0.0000;
    rL_Gain_2_4 := 0.0000;
    rL_Gain_2_5 := 0.0000;
    rL_Gain_2_6 := 0.0000;
    rL_Gain_2_7 := 0.0000;
    rL_Gain_2_8 := 0.0000;
    rL_Gain_3_1 := 0.0000;
    rL_Gain_3_2 := 0.0000;
    rL_Gain_3_3 := 0.0820;
    rL_Gain_3_4 := 0.0000;
    rL_Gain_3_5 := 0.0000;
    rL_Gain_3_6 := 0.0000;
    rL_Gain_3_7 := 0.0000;
    rL_Gain_3_8 := 0.0000;
    rL_Gain_4_1 := 0.0000;
    rL_Gain_4_2 := 0.0000;
    rL_Gain_4_3 := 0.0000;
    rL_Gain_4_4 := 0.1100;
    rL_Gain_4_5 := 0.0000;
    rL_Gain_4_6 := 0.0000;
    rL_Gain_4_7 := 0.0000;
    rL_Gain_4_8 := 0.0000;
    rL_Gain_5_1 := 0.0000;
    rL_Gain_5_2 := 0.0000;
    rL_Gain_5_3 := 0.0000;
    rL_Gain_5_4 := 0.0000;
    rL_Gain_5_5 := 0.0750;
    rL_Gain_5_6 := 0.0000;
    rL_Gain_5_7 := 0.0000;
    rL_Gain_5_8 := 0.0000;
    rL_Gain_6_1 := 0.0000;
    rL_Gain_6_2 := 0.0000;
    rL_Gain_6_3 := 0.0000;
    rL_Gain_6_4 := 0.0000;
    rL_Gain_6_5 := 0.0000;
    rL_Gain_6_6 := 0.0500;
    rL_Gain_6_7 := 0.0000;
    rL_Gain_6_8 := 0.0000;
    rL_Gain_7_1 := 0.0000;
    rL_Gain_7_2 := 0.0000;
    rL_Gain_7_3 := 0.0000;
    rL_Gain_7_4 := 0.0000;
    rL_Gain_7_5 := 0.0000;
    rL_Gain_7_6 := 0.0000;
    rL_Gain_7_7 := 0.0400;
    rL_Gain_7_8 := 0.0000;
    rL_Gain_8_1 := 0.0000;
    rL_Gain_8_2 := 0.0000;
    rL_Gain_8_3 := 0.0000;
    rL_Gain_8_4 := 0.0000;
    rL_Gain_8_5 := 0.0000;
    rL_Gain_8_6 := 0.0000;
    rL_Gain_8_7 := 0.0000;
    rL_Gain_8_8 := 0.0600;
    rMPC_Q_Diag_1 := 150.000;
    rMPC_P_Diag_1 := 300.000;
    rMPC_Q_Diag_2 := 10.000;
    rMPC_P_Diag_2 := 20.000;
    rMPC_Q_Diag_3 := 45.000;
    rMPC_P_Diag_3 := 90.000;
    rMPC_Q_Diag_4 := 85.000;
    rMPC_P_Diag_4 := 170.000;
    rMPC_Q_Diag_5 := 20.000;
    rMPC_P_Diag_5 := 40.000;
    rMPC_Q_Diag_6 := 5.000;
    rMPC_P_Diag_6 := 10.000;
    rMPC_Q_Diag_7 := 15.000;
    rMPC_P_Diag_7 := 30.000;
    rMPC_Q_Diag_8 := 8.000;
    rMPC_P_Diag_8 := 16.000;
    rMPC_R_Diag_1 := 0.080;
    rMPC_RDelta_Diag_1 := 0.250;
    rMPC_R_Diag_2 := 0.150;
    rMPC_RDelta_Diag_2 := 0.450;
    rMPC_R_Diag_3 := 0.120;
    rMPC_RDelta_Diag_3 := 0.350;
    rMPC_R_Diag_4 := 0.050;
    rMPC_RDelta_Diag_4 := 0.100;
    (* Initialize ISA-18.2 Process Alarm Trip Points *)
    rAlarm_MeltTempRunaway_HH_Limit := 1550.0;    (* Critical thermal trip [deg C] *)
    rAlarm_MeltTempRunaway_H_Limit  := 1520.0;    (* High temperature advisory [deg C] *)
    rAlarm_MeltTempRunaway_Deadband := 5.0;       (* Clearing deadband [deg C] *)
    rAlarm_MeltTempFreeze_L_Limit   := 1420.0;    (* Low temperature advisory [deg C] *)
    rAlarm_MeltTempFreeze_LL_Limit  := 1414.5;    (* Meniscus freeze-up trip [deg C] *)
    rAlarm_MeltTempFreeze_Deadband  := 3.0;       (* Clearing deadband [deg C] *)
    rAlarm_ChamberVacuumLoss_HH_Limit := 25.0;    (* Gross vacuum breach [mbar] *)
    rAlarm_ChamberVacuumLoss_H_Limit  := 1.0;     (* Crystal pulling vacuum loss [mbar] *)
    rAlarm_ChamberVacuumLoss_Deadband := 0.1;     (* Vacuum clearing deadband [mbar] *)
    rAlarm_DiameterHighDev_HH_Limit := 2.5;       (* Ingot bulge diameter HH [mm] *)
    rAlarm_DiameterHighDev_H_Limit  := 0.8;       (* Ingot bulge diameter H [mm] *)
    rAlarm_DiameterLowDev_L_Limit   := -0.8;      (* Ingot necking diameter L [mm] *)
    rAlarm_DiameterLowDev_LL_Limit  := -2.5;      (* Ingot necking diameter LL [mm] *)
    rAlarm_DiameterHighDev_Deadband := 0.2;       (* Ingot diameter deadband [mm] *)
    rAlarm_CoolingFlowLoss_L_Limit  := 450.0;     (* Low water flow advisory [L/min] *)
    rAlarm_CoolingFlowLoss_LL_Limit := 380.0;     (* Critical cooling loss trip [L/min] *)
    rAlarm_CoolingFlowLoss_Deadband := 15.0;      (* Water flow deadband [L/min] *)
    rAlarm_SeedDriveTorqueOver_H_Limit  := 85.0;  (* Warning seed torque [%] *)
    rAlarm_SeedDriveTorqueOver_HH_Limit := 98.0;  (* Seed drive overload trip [%] *)
    rAlarm_SeedDriveTorqueOver_Deadband := 5.0;   (* Torque deadband [%] *)
    rAlarm_StructureLossDislocation_H_Limit := 50.0; (* Dislocation ripple alert [%] *)
    rAlarm_StructureLossDislocation_HH_Limit:= 80.0; (* Loss of single crystal structure trip [%] *)
    rAlarm_StructureLossDislocation_Deadband:= 10.0; (* Structure deadband [%] *)
    rX_State_1 := 300.0;    (* Initial diameter [mm] *)
    rX_State_2 := 85.0;     (* Initial pull velocity [mm/h] *)
    rX_State_3 := 6.5;      (* Initial meniscus height [mm] *)
    rX_State_4 := 1425.0;   (* Initial melt bulk temp [deg C] *)
    rX_State_5 := 32.0;     (* Initial axial thermal gradient Gs [K/mm] *)
    rX_State_6 := 0.0;      (* Initial crucible drop [mm] *)
    rX_State_7 := 18.5;     (* Initial interstitial oxygen [ppma] *)
    rX_State_8 := 0.85;     (* Initial magnetic damping factor [-] *)
    rX_Hat_1 := rX_State_1;
    rX_Pred_1 := rX_State_1;
    rX_Hat_2 := rX_State_2;
    rX_Pred_2 := rX_State_2;
    rX_Hat_3 := rX_State_3;
    rX_Pred_3 := rX_State_3;
    rX_Hat_4 := rX_State_4;
    rX_Pred_4 := rX_State_4;
    rX_Hat_5 := rX_State_5;
    rX_Pred_5 := rX_State_5;
    rX_Hat_6 := rX_State_6;
    rX_Pred_6 := rX_State_6;
    rX_Hat_7 := rX_State_7;
    rX_Pred_7 := rX_State_7;
    rX_Hat_8 := rX_State_8;
    rX_Pred_8 := rX_State_8;
    bFirstScanInitialized := TRUE;
END_IF;

(*
=========================================================================================
  PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS FAILOVER
=========================================================================================
*)
(* --- 2oo3 TRIAD: Melt Surface Two-Color Optical Pyrometers [deg C] --- *)
rPyrometer_MaxDevAllowed := 15.00;
rPyrometer_SlewLimit := 5.00;
rPyrometer_DevAB := ABS(rPyrometerMeltTemp_ChA - rPyrometerMeltTemp_ChB);
rPyrometer_DevBC := ABS(rPyrometerMeltTemp_ChB - rPyrometerMeltTemp_ChC);
rPyrometer_DevCA := ABS(rPyrometerMeltTemp_ChC - rPyrometerMeltTemp_ChA);

tPyrometer_DiscrepancyTimerAB(IN := (rPyrometer_DevAB > rPyrometer_MaxDevAllowed) OR bPyrometerOpticalFault_ChA OR bPyrometerOpticalFault_ChB, PT := T#500MS);
tPyrometer_DiscrepancyTimerBC(IN := (rPyrometer_DevBC > rPyrometer_MaxDevAllowed) OR bPyrometerOpticalFault_ChB OR bPyrometerOpticalFault_ChC, PT := T#500MS);
tPyrometer_DiscrepancyTimerCA(IN := (rPyrometer_DevCA > rPyrometer_MaxDevAllowed) OR bPyrometerOpticalFault_ChC OR bPyrometerOpticalFault_ChA, PT := T#500MS);

bPyrometer_ChA_Healthy := (NOT bPyrometerOpticalFault_ChA) AND NOT (tPyrometer_DiscrepancyTimerAB.Q AND tPyrometer_DiscrepancyTimerCA.Q);
bPyrometer_ChB_Healthy := (NOT bPyrometerOpticalFault_ChB) AND NOT (tPyrometer_DiscrepancyTimerAB.Q AND tPyrometer_DiscrepancyTimerBC.Q);
bPyrometer_ChC_Healthy := (NOT bPyrometerOpticalFault_ChC) AND NOT (tPyrometer_DiscrepancyTimerBC.Q AND tPyrometer_DiscrepancyTimerCA.Q);

iPyrometer_HealthyChannelCount := 0;
IF bPyrometer_ChA_Healthy THEN iPyrometer_HealthyChannelCount := iPyrometer_HealthyChannelCount + 1; END_IF;
IF bPyrometer_ChB_Healthy THEN iPyrometer_HealthyChannelCount := iPyrometer_HealthyChannelCount + 1; END_IF;
IF bPyrometer_ChC_Healthy THEN iPyrometer_HealthyChannelCount := iPyrometer_HealthyChannelCount + 1; END_IF;

IF iPyrometer_HealthyChannelCount = 3 THEN
    IF (rPyrometerMeltTemp_ChA >= rPyrometerMeltTemp_ChB AND rPyrometerMeltTemp_ChA <= rPyrometerMeltTemp_ChC) OR (rPyrometerMeltTemp_ChA >= rPyrometerMeltTemp_ChC AND rPyrometerMeltTemp_ChA <= rPyrometerMeltTemp_ChB) THEN
        rTempCalcVar1 := rPyrometerMeltTemp_ChA;
    ELSIF (rPyrometerMeltTemp_ChB >= rPyrometerMeltTemp_ChA AND rPyrometerMeltTemp_ChB <= rPyrometerMeltTemp_ChC) OR (rPyrometerMeltTemp_ChB >= rPyrometerMeltTemp_ChC AND rPyrometerMeltTemp_ChB <= rPyrometerMeltTemp_ChA) THEN
        rTempCalcVar1 := rPyrometerMeltTemp_ChB;
    ELSE
        rTempCalcVar1 := rPyrometerMeltTemp_ChC;
    END_IF;
    bPyrometer_DegradedOperation := FALSE;
    bPyrometer_CompleteFailure := FALSE;
ELSIF iPyrometer_HealthyChannelCount = 2 THEN
    IF bPyrometer_ChA_Healthy AND bPyrometer_ChB_Healthy THEN
        rTempCalcVar1 := (rPyrometerMeltTemp_ChA + rPyrometerMeltTemp_ChB) * 0.5;
    ELSIF bPyrometer_ChB_Healthy AND bPyrometer_ChC_Healthy THEN
        rTempCalcVar1 := (rPyrometerMeltTemp_ChB + rPyrometerMeltTemp_ChC) * 0.5;
    ELSE
        rTempCalcVar1 := (rPyrometerMeltTemp_ChA + rPyrometerMeltTemp_ChC) * 0.5;
    END_IF;
    bPyrometer_DegradedOperation := TRUE;
    bPyrometer_CompleteFailure := FALSE;
ELSIF iPyrometer_HealthyChannelCount = 1 THEN
    IF bPyrometer_ChA_Healthy THEN
        rTempCalcVar1 := rPyrometerMeltTemp_ChA;
    ELSIF bPyrometer_ChB_Healthy THEN
        rTempCalcVar1 := rPyrometerMeltTemp_ChB;
    ELSE
        rTempCalcVar1 := rPyrometerMeltTemp_ChC;
    END_IF;
    bPyrometer_DegradedOperation := TRUE;
    bPyrometer_CompleteFailure := FALSE;
ELSE
    rTempCalcVar1 := rPyrometer_PrevOutput;
    bPyrometer_DegradedOperation := TRUE;
    bPyrometer_CompleteFailure := TRUE;
END_IF;

IF (rTempCalcVar1 - rPyrometer_PrevOutput) > rPyrometer_SlewLimit THEN
    rPyrometer_VotedOutput := rPyrometer_PrevOutput + rPyrometer_SlewLimit;
ELSIF (rTempCalcVar1 - rPyrometer_PrevOutput) < -rPyrometer_SlewLimit THEN
    rPyrometer_VotedOutput := rPyrometer_PrevOutput - rPyrometer_SlewLimit;
ELSE
    rPyrometer_VotedOutput := rTempCalcVar1;
END_IF;
rPyrometer_PrevOutput := rPyrometer_VotedOutput;
rVotedMeltSurfaceTemp_C := rPyrometer_VotedOutput;

(* --- 2oo3 TRIAD: Graphite Heater Top Zone Thermocouples Type B [deg C] --- *)
rHeaterTCTop_MaxDevAllowed := 30.00;
rHeaterTCTop_SlewLimit := 10.00;
rHeaterTCTop_DevAB := ABS(rHeaterTempTop_ChA - rHeaterTempTop_ChB);
rHeaterTCTop_DevBC := ABS(rHeaterTempTop_ChB - rHeaterTempTop_ChC);
rHeaterTCTop_DevCA := ABS(rHeaterTempTop_ChC - rHeaterTempTop_ChA);

tHeaterTCTop_DiscrepancyTimerAB(IN := (rHeaterTCTop_DevAB > rHeaterTCTop_MaxDevAllowed) OR bHeaterTopTcBurnout_ChA OR bHeaterTopTcBurnout_ChB, PT := T#1000MS);
tHeaterTCTop_DiscrepancyTimerBC(IN := (rHeaterTCTop_DevBC > rHeaterTCTop_MaxDevAllowed) OR bHeaterTopTcBurnout_ChB OR bHeaterTopTcBurnout_ChC, PT := T#1000MS);
tHeaterTCTop_DiscrepancyTimerCA(IN := (rHeaterTCTop_DevCA > rHeaterTCTop_MaxDevAllowed) OR bHeaterTopTcBurnout_ChC OR bHeaterTopTcBurnout_ChA, PT := T#1000MS);

bHeaterTCTop_ChA_Healthy := (NOT bHeaterTopTcBurnout_ChA) AND NOT (tHeaterTCTop_DiscrepancyTimerAB.Q AND tHeaterTCTop_DiscrepancyTimerCA.Q);
bHeaterTCTop_ChB_Healthy := (NOT bHeaterTopTcBurnout_ChB) AND NOT (tHeaterTCTop_DiscrepancyTimerAB.Q AND tHeaterTCTop_DiscrepancyTimerBC.Q);
bHeaterTCTop_ChC_Healthy := (NOT bHeaterTopTcBurnout_ChC) AND NOT (tHeaterTCTop_DiscrepancyTimerBC.Q AND tHeaterTCTop_DiscrepancyTimerCA.Q);

iHeaterTCTop_HealthyChannelCount := 0;
IF bHeaterTCTop_ChA_Healthy THEN iHeaterTCTop_HealthyChannelCount := iHeaterTCTop_HealthyChannelCount + 1; END_IF;
IF bHeaterTCTop_ChB_Healthy THEN iHeaterTCTop_HealthyChannelCount := iHeaterTCTop_HealthyChannelCount + 1; END_IF;
IF bHeaterTCTop_ChC_Healthy THEN iHeaterTCTop_HealthyChannelCount := iHeaterTCTop_HealthyChannelCount + 1; END_IF;

IF iHeaterTCTop_HealthyChannelCount = 3 THEN
    IF (rHeaterTempTop_ChA >= rHeaterTempTop_ChB AND rHeaterTempTop_ChA <= rHeaterTempTop_ChC) OR (rHeaterTempTop_ChA >= rHeaterTempTop_ChC AND rHeaterTempTop_ChA <= rHeaterTempTop_ChB) THEN
        rTempCalcVar1 := rHeaterTempTop_ChA;
    ELSIF (rHeaterTempTop_ChB >= rHeaterTempTop_ChA AND rHeaterTempTop_ChB <= rHeaterTempTop_ChC) OR (rHeaterTempTop_ChB >= rHeaterTempTop_ChC AND rHeaterTempTop_ChB <= rHeaterTempTop_ChA) THEN
        rTempCalcVar1 := rHeaterTempTop_ChB;
    ELSE
        rTempCalcVar1 := rHeaterTempTop_ChC;
    END_IF;
    bHeaterTCTop_DegradedOperation := FALSE;
    bHeaterTCTop_CompleteFailure := FALSE;
ELSIF iHeaterTCTop_HealthyChannelCount = 2 THEN
    IF bHeaterTCTop_ChA_Healthy AND bHeaterTCTop_ChB_Healthy THEN
        rTempCalcVar1 := (rHeaterTempTop_ChA + rHeaterTempTop_ChB) * 0.5;
    ELSIF bHeaterTCTop_ChB_Healthy AND bHeaterTCTop_ChC_Healthy THEN
        rTempCalcVar1 := (rHeaterTempTop_ChB + rHeaterTempTop_ChC) * 0.5;
    ELSE
        rTempCalcVar1 := (rHeaterTempTop_ChA + rHeaterTempTop_ChC) * 0.5;
    END_IF;
    bHeaterTCTop_DegradedOperation := TRUE;
    bHeaterTCTop_CompleteFailure := FALSE;
ELSIF iHeaterTCTop_HealthyChannelCount = 1 THEN
    IF bHeaterTCTop_ChA_Healthy THEN
        rTempCalcVar1 := rHeaterTempTop_ChA;
    ELSIF bHeaterTCTop_ChB_Healthy THEN
        rTempCalcVar1 := rHeaterTempTop_ChB;
    ELSE
        rTempCalcVar1 := rHeaterTempTop_ChC;
    END_IF;
    bHeaterTCTop_DegradedOperation := TRUE;
    bHeaterTCTop_CompleteFailure := FALSE;
ELSE
    rTempCalcVar1 := rHeaterTCTop_PrevOutput;
    bHeaterTCTop_DegradedOperation := TRUE;
    bHeaterTCTop_CompleteFailure := TRUE;
END_IF;

IF (rTempCalcVar1 - rHeaterTCTop_PrevOutput) > rHeaterTCTop_SlewLimit THEN
    rHeaterTCTop_VotedOutput := rHeaterTCTop_PrevOutput + rHeaterTCTop_SlewLimit;
ELSIF (rTempCalcVar1 - rHeaterTCTop_PrevOutput) < -rHeaterTCTop_SlewLimit THEN
    rHeaterTCTop_VotedOutput := rHeaterTCTop_PrevOutput - rHeaterTCTop_SlewLimit;
ELSE
    rHeaterTCTop_VotedOutput := rTempCalcVar1;
END_IF;
rHeaterTCTop_PrevOutput := rHeaterTCTop_VotedOutput;
rVotedHeaterTempTop_C := rHeaterTCTop_VotedOutput;

(* --- 2oo3 TRIAD: Graphite Heater Core Middle Zone Thermocouples Type B [deg C] --- *)
rHeaterTC_MaxDevAllowed := 25.00;
rHeaterTC_SlewLimit := 10.00;
rHeaterTC_DevAB := ABS(rHeaterTempMid_ChA - rHeaterTempMid_ChB);
rHeaterTC_DevBC := ABS(rHeaterTempMid_ChB - rHeaterTempMid_ChC);
rHeaterTC_DevCA := ABS(rHeaterTempMid_ChC - rHeaterTempMid_ChA);

tHeaterTC_DiscrepancyTimerAB(IN := (rHeaterTC_DevAB > rHeaterTC_MaxDevAllowed) OR bHeaterTcBurnout_ChA OR bHeaterTcBurnout_ChB, PT := T#1000MS);
tHeaterTC_DiscrepancyTimerBC(IN := (rHeaterTC_DevBC > rHeaterTC_MaxDevAllowed) OR bHeaterTcBurnout_ChB OR bHeaterTcBurnout_ChC, PT := T#1000MS);
tHeaterTC_DiscrepancyTimerCA(IN := (rHeaterTC_DevCA > rHeaterTC_MaxDevAllowed) OR bHeaterTcBurnout_ChC OR bHeaterTcBurnout_ChA, PT := T#1000MS);

bHeaterTC_ChA_Healthy := (NOT bHeaterTcBurnout_ChA) AND NOT (tHeaterTC_DiscrepancyTimerAB.Q AND tHeaterTC_DiscrepancyTimerCA.Q);
bHeaterTC_ChB_Healthy := (NOT bHeaterTcBurnout_ChB) AND NOT (tHeaterTC_DiscrepancyTimerAB.Q AND tHeaterTC_DiscrepancyTimerBC.Q);
bHeaterTC_ChC_Healthy := (NOT bHeaterTcBurnout_ChC) AND NOT (tHeaterTC_DiscrepancyTimerBC.Q AND tHeaterTC_DiscrepancyTimerCA.Q);

iHeaterTC_HealthyChannelCount := 0;
IF bHeaterTC_ChA_Healthy THEN iHeaterTC_HealthyChannelCount := iHeaterTC_HealthyChannelCount + 1; END_IF;
IF bHeaterTC_ChB_Healthy THEN iHeaterTC_HealthyChannelCount := iHeaterTC_HealthyChannelCount + 1; END_IF;
IF bHeaterTC_ChC_Healthy THEN iHeaterTC_HealthyChannelCount := iHeaterTC_HealthyChannelCount + 1; END_IF;

IF iHeaterTC_HealthyChannelCount = 3 THEN
    IF (rHeaterTempMid_ChA >= rHeaterTempMid_ChB AND rHeaterTempMid_ChA <= rHeaterTempMid_ChC) OR (rHeaterTempMid_ChA >= rHeaterTempMid_ChC AND rHeaterTempMid_ChA <= rHeaterTempMid_ChB) THEN
        rTempCalcVar1 := rHeaterTempMid_ChA;
    ELSIF (rHeaterTempMid_ChB >= rHeaterTempMid_ChA AND rHeaterTempMid_ChB <= rHeaterTempMid_ChC) OR (rHeaterTempMid_ChB >= rHeaterTempMid_ChC AND rHeaterTempMid_ChB <= rHeaterTempMid_ChA) THEN
        rTempCalcVar1 := rHeaterTempMid_ChB;
    ELSE
        rTempCalcVar1 := rHeaterTempMid_ChC;
    END_IF;
    bHeaterTC_DegradedOperation := FALSE;
    bHeaterTC_CompleteFailure := FALSE;
ELSIF iHeaterTC_HealthyChannelCount = 2 THEN
    IF bHeaterTC_ChA_Healthy AND bHeaterTC_ChB_Healthy THEN
        rTempCalcVar1 := (rHeaterTempMid_ChA + rHeaterTempMid_ChB) * 0.5;
    ELSIF bHeaterTC_ChB_Healthy AND bHeaterTC_ChC_Healthy THEN
        rTempCalcVar1 := (rHeaterTempMid_ChB + rHeaterTempMid_ChC) * 0.5;
    ELSE
        rTempCalcVar1 := (rHeaterTempMid_ChA + rHeaterTempMid_ChC) * 0.5;
    END_IF;
    bHeaterTC_DegradedOperation := TRUE;
    bHeaterTC_CompleteFailure := FALSE;
ELSIF iHeaterTC_HealthyChannelCount = 1 THEN
    IF bHeaterTC_ChA_Healthy THEN
        rTempCalcVar1 := rHeaterTempMid_ChA;
    ELSIF bHeaterTC_ChB_Healthy THEN
        rTempCalcVar1 := rHeaterTempMid_ChB;
    ELSE
        rTempCalcVar1 := rHeaterTempMid_ChC;
    END_IF;
    bHeaterTC_DegradedOperation := TRUE;
    bHeaterTC_CompleteFailure := FALSE;
ELSE
    rTempCalcVar1 := rHeaterTC_PrevOutput;
    bHeaterTC_DegradedOperation := TRUE;
    bHeaterTC_CompleteFailure := TRUE;
END_IF;

IF (rTempCalcVar1 - rHeaterTC_PrevOutput) > rHeaterTC_SlewLimit THEN
    rHeaterTC_VotedOutput := rHeaterTC_PrevOutput + rHeaterTC_SlewLimit;
ELSIF (rTempCalcVar1 - rHeaterTC_PrevOutput) < -rHeaterTC_SlewLimit THEN
    rHeaterTC_VotedOutput := rHeaterTC_PrevOutput - rHeaterTC_SlewLimit;
ELSE
    rHeaterTC_VotedOutput := rTempCalcVar1;
END_IF;
rHeaterTC_PrevOutput := rHeaterTC_VotedOutput;
rVotedHeaterTemp_C := rHeaterTC_VotedOutput;

(* --- 2oo3 TRIAD: Graphite Heater Bottom Zone Thermocouples Type B [deg C] --- *)
rHeaterTCBot_MaxDevAllowed := 30.00;
rHeaterTCBot_SlewLimit := 10.00;
rHeaterTCBot_DevAB := ABS(rHeaterTempBot_ChA - rHeaterTempBot_ChB);
rHeaterTCBot_DevBC := ABS(rHeaterTempBot_ChB - rHeaterTempBot_ChC);
rHeaterTCBot_DevCA := ABS(rHeaterTempBot_ChC - rHeaterTempBot_ChA);

tHeaterTCBot_DiscrepancyTimerAB(IN := (rHeaterTCBot_DevAB > rHeaterTCBot_MaxDevAllowed) OR bHeaterBotTcBurnout_ChA OR bHeaterBotTcBurnout_ChB, PT := T#1000MS);
tHeaterTCBot_DiscrepancyTimerBC(IN := (rHeaterTCBot_DevBC > rHeaterTCBot_MaxDevAllowed) OR bHeaterBotTcBurnout_ChB OR bHeaterBotTcBurnout_ChC, PT := T#1000MS);
tHeaterTCBot_DiscrepancyTimerCA(IN := (rHeaterTCBot_DevCA > rHeaterTCBot_MaxDevAllowed) OR bHeaterBotTcBurnout_ChC OR bHeaterBotTcBurnout_ChA, PT := T#1000MS);

bHeaterTCBot_ChA_Healthy := (NOT bHeaterBotTcBurnout_ChA) AND NOT (tHeaterTCBot_DiscrepancyTimerAB.Q AND tHeaterTCBot_DiscrepancyTimerCA.Q);
bHeaterTCBot_ChB_Healthy := (NOT bHeaterBotTcBurnout_ChB) AND NOT (tHeaterTCBot_DiscrepancyTimerAB.Q AND tHeaterTCBot_DiscrepancyTimerBC.Q);
bHeaterTCBot_ChC_Healthy := (NOT bHeaterBotTcBurnout_ChC) AND NOT (tHeaterTCBot_DiscrepancyTimerBC.Q AND tHeaterTCBot_DiscrepancyTimerCA.Q);

iHeaterTCBot_HealthyChannelCount := 0;
IF bHeaterTCBot_ChA_Healthy THEN iHeaterTCBot_HealthyChannelCount := iHeaterTCBot_HealthyChannelCount + 1; END_IF;
IF bHeaterTCBot_ChB_Healthy THEN iHeaterTCBot_HealthyChannelCount := iHeaterTCBot_HealthyChannelCount + 1; END_IF;
IF bHeaterTCBot_ChC_Healthy THEN iHeaterTCBot_HealthyChannelCount := iHeaterTCBot_HealthyChannelCount + 1; END_IF;

IF iHeaterTCBot_HealthyChannelCount = 3 THEN
    IF (rHeaterTempBot_ChA >= rHeaterTempBot_ChB AND rHeaterTempBot_ChA <= rHeaterTempBot_ChC) OR (rHeaterTempBot_ChA >= rHeaterTempBot_ChC AND rHeaterTempBot_ChA <= rHeaterTempBot_ChB) THEN
        rTempCalcVar1 := rHeaterTempBot_ChA;
    ELSIF (rHeaterTempBot_ChB >= rHeaterTempBot_ChA AND rHeaterTempBot_ChB <= rHeaterTempBot_ChC) OR (rHeaterTempBot_ChB >= rHeaterTempBot_ChC AND rHeaterTempBot_ChB <= rHeaterTempBot_ChA) THEN
        rTempCalcVar1 := rHeaterTempBot_ChB;
    ELSE
        rTempCalcVar1 := rHeaterTempBot_ChC;
    END_IF;
    bHeaterTCBot_DegradedOperation := FALSE;
    bHeaterTCBot_CompleteFailure := FALSE;
ELSIF iHeaterTCBot_HealthyChannelCount = 2 THEN
    IF bHeaterTCBot_ChA_Healthy AND bHeaterTCBot_ChB_Healthy THEN
        rTempCalcVar1 := (rHeaterTempBot_ChA + rHeaterTempBot_ChB) * 0.5;
    ELSIF bHeaterTCBot_ChB_Healthy AND bHeaterTCBot_ChC_Healthy THEN
        rTempCalcVar1 := (rHeaterTempBot_ChB + rHeaterTempBot_ChC) * 0.5;
    ELSE
        rTempCalcVar1 := (rHeaterTempBot_ChA + rHeaterTempBot_ChC) * 0.5;
    END_IF;
    bHeaterTCBot_DegradedOperation := TRUE;
    bHeaterTCBot_CompleteFailure := FALSE;
ELSIF iHeaterTCBot_HealthyChannelCount = 1 THEN
    IF bHeaterTCBot_ChA_Healthy THEN
        rTempCalcVar1 := rHeaterTempBot_ChA;
    ELSIF bHeaterTCBot_ChB_Healthy THEN
        rTempCalcVar1 := rHeaterTempBot_ChB;
    ELSE
        rTempCalcVar1 := rHeaterTempBot_ChC;
    END_IF;
    bHeaterTCBot_DegradedOperation := TRUE;
    bHeaterTCBot_CompleteFailure := FALSE;
ELSE
    rTempCalcVar1 := rHeaterTCBot_PrevOutput;
    bHeaterTCBot_DegradedOperation := TRUE;
    bHeaterTCBot_CompleteFailure := TRUE;
END_IF;

IF (rTempCalcVar1 - rHeaterTCBot_PrevOutput) > rHeaterTCBot_SlewLimit THEN
    rHeaterTCBot_VotedOutput := rHeaterTCBot_PrevOutput + rHeaterTCBot_SlewLimit;
ELSIF (rTempCalcVar1 - rHeaterTCBot_PrevOutput) < -rHeaterTCBot_SlewLimit THEN
    rHeaterTCBot_VotedOutput := rHeaterTCBot_PrevOutput - rHeaterTCBot_SlewLimit;
ELSE
    rHeaterTCBot_VotedOutput := rTempCalcVar1;
END_IF;
rHeaterTCBot_PrevOutput := rHeaterTCBot_VotedOutput;
rVotedHeaterTempBot_C := rHeaterTCBot_VotedOutput;

(* --- 2oo3 TRIAD: Vacuum Capacitance Diaphragm Gauges [mbar] --- *)
rVacuum_MaxDevAllowed := 0.25;
rVacuum_SlewLimit := 0.50;
rVacuum_DevAB := ABS(rChamberVacuum_ChA - rChamberVacuum_ChB);
rVacuum_DevBC := ABS(rChamberVacuum_ChB - rChamberVacuum_ChC);
rVacuum_DevCA := ABS(rChamberVacuum_ChC - rChamberVacuum_ChA);

tVacuum_DiscrepancyTimerAB(IN := (rVacuum_DevAB > rVacuum_MaxDevAllowed) OR (NOT bVacuumGaugeHealthy_ChA) OR (NOT bVacuumGaugeHealthy_ChB), PT := T#500MS);
tVacuum_DiscrepancyTimerBC(IN := (rVacuum_DevBC > rVacuum_MaxDevAllowed) OR (NOT bVacuumGaugeHealthy_ChB) OR (NOT bVacuumGaugeHealthy_ChC), PT := T#500MS);
tVacuum_DiscrepancyTimerCA(IN := (rVacuum_DevCA > rVacuum_MaxDevAllowed) OR (NOT bVacuumGaugeHealthy_ChC) OR (NOT bVacuumGaugeHealthy_ChA), PT := T#500MS);

bVacuum_ChA_Healthy := (NOT (NOT bVacuumGaugeHealthy_ChA)) AND NOT (tVacuum_DiscrepancyTimerAB.Q AND tVacuum_DiscrepancyTimerCA.Q);
bVacuum_ChB_Healthy := (NOT (NOT bVacuumGaugeHealthy_ChB)) AND NOT (tVacuum_DiscrepancyTimerAB.Q AND tVacuum_DiscrepancyTimerBC.Q);
bVacuum_ChC_Healthy := (NOT (NOT bVacuumGaugeHealthy_ChC)) AND NOT (tVacuum_DiscrepancyTimerBC.Q AND tVacuum_DiscrepancyTimerCA.Q);

iVacuum_HealthyChannelCount := 0;
IF bVacuum_ChA_Healthy THEN iVacuum_HealthyChannelCount := iVacuum_HealthyChannelCount + 1; END_IF;
IF bVacuum_ChB_Healthy THEN iVacuum_HealthyChannelCount := iVacuum_HealthyChannelCount + 1; END_IF;
IF bVacuum_ChC_Healthy THEN iVacuum_HealthyChannelCount := iVacuum_HealthyChannelCount + 1; END_IF;

IF iVacuum_HealthyChannelCount = 3 THEN
    IF (rChamberVacuum_ChA >= rChamberVacuum_ChB AND rChamberVacuum_ChA <= rChamberVacuum_ChC) OR (rChamberVacuum_ChA >= rChamberVacuum_ChC AND rChamberVacuum_ChA <= rChamberVacuum_ChB) THEN
        rTempCalcVar1 := rChamberVacuum_ChA;
    ELSIF (rChamberVacuum_ChB >= rChamberVacuum_ChA AND rChamberVacuum_ChB <= rChamberVacuum_ChC) OR (rChamberVacuum_ChB >= rChamberVacuum_ChC AND rChamberVacuum_ChB <= rChamberVacuum_ChA) THEN
        rTempCalcVar1 := rChamberVacuum_ChB;
    ELSE
        rTempCalcVar1 := rChamberVacuum_ChC;
    END_IF;
    bVacuum_DegradedOperation := FALSE;
    bVacuum_CompleteFailure := FALSE;
ELSIF iVacuum_HealthyChannelCount = 2 THEN
    IF bVacuum_ChA_Healthy AND bVacuum_ChB_Healthy THEN
        rTempCalcVar1 := (rChamberVacuum_ChA + rChamberVacuum_ChB) * 0.5;
    ELSIF bVacuum_ChB_Healthy AND bVacuum_ChC_Healthy THEN
        rTempCalcVar1 := (rChamberVacuum_ChB + rChamberVacuum_ChC) * 0.5;
    ELSE
        rTempCalcVar1 := (rChamberVacuum_ChA + rChamberVacuum_ChC) * 0.5;
    END_IF;
    bVacuum_DegradedOperation := TRUE;
    bVacuum_CompleteFailure := FALSE;
ELSIF iVacuum_HealthyChannelCount = 1 THEN
    IF bVacuum_ChA_Healthy THEN
        rTempCalcVar1 := rChamberVacuum_ChA;
    ELSIF bVacuum_ChB_Healthy THEN
        rTempCalcVar1 := rChamberVacuum_ChB;
    ELSE
        rTempCalcVar1 := rChamberVacuum_ChC;
    END_IF;
    bVacuum_DegradedOperation := TRUE;
    bVacuum_CompleteFailure := FALSE;
ELSE
    rTempCalcVar1 := rVacuum_PrevOutput;
    bVacuum_DegradedOperation := TRUE;
    bVacuum_CompleteFailure := TRUE;
END_IF;

IF (rTempCalcVar1 - rVacuum_PrevOutput) > rVacuum_SlewLimit THEN
    rVacuum_VotedOutput := rVacuum_PrevOutput + rVacuum_SlewLimit;
ELSIF (rTempCalcVar1 - rVacuum_PrevOutput) < -rVacuum_SlewLimit THEN
    rVacuum_VotedOutput := rVacuum_PrevOutput - rVacuum_SlewLimit;
ELSE
    rVacuum_VotedOutput := rTempCalcVar1;
END_IF;
rVacuum_PrevOutput := rVacuum_VotedOutput;
rVotedChamberVacuum_mbar := rVacuum_VotedOutput;

(* --- 2oo3 TRIAD: Seed Pull Lift Optical Linear Scales [mm] --- *)
rSeedEncoder_MaxDevAllowed := 0.15;
rSeedEncoder_SlewLimit := 2.00;
rSeedEncoder_DevAB := ABS(rSeedLiftPos_ChA - rSeedLiftPos_ChB);
rSeedEncoder_DevBC := ABS(rSeedLiftPos_ChB - rSeedLiftPos_ChC);
rSeedEncoder_DevCA := ABS(rSeedLiftPos_ChC - rSeedLiftPos_ChA);

tSeedEncoder_DiscrepancyTimerAB(IN := (rSeedEncoder_DevAB > rSeedEncoder_MaxDevAllowed) OR bSeedEncoderFault_ChA OR bSeedEncoderFault_ChB, PT := T#300MS);
tSeedEncoder_DiscrepancyTimerBC(IN := (rSeedEncoder_DevBC > rSeedEncoder_MaxDevAllowed) OR bSeedEncoderFault_ChB OR bSeedEncoderFault_ChC, PT := T#300MS);
tSeedEncoder_DiscrepancyTimerCA(IN := (rSeedEncoder_DevCA > rSeedEncoder_MaxDevAllowed) OR bSeedEncoderFault_ChC OR bSeedEncoderFault_ChA, PT := T#300MS);

bSeedEncoder_ChA_Healthy := (NOT bSeedEncoderFault_ChA) AND NOT (tSeedEncoder_DiscrepancyTimerAB.Q AND tSeedEncoder_DiscrepancyTimerCA.Q);
bSeedEncoder_ChB_Healthy := (NOT bSeedEncoderFault_ChB) AND NOT (tSeedEncoder_DiscrepancyTimerAB.Q AND tSeedEncoder_DiscrepancyTimerBC.Q);
bSeedEncoder_ChC_Healthy := (NOT bSeedEncoderFault_ChC) AND NOT (tSeedEncoder_DiscrepancyTimerBC.Q AND tSeedEncoder_DiscrepancyTimerCA.Q);

iSeedEncoder_HealthyChannelCount := 0;
IF bSeedEncoder_ChA_Healthy THEN iSeedEncoder_HealthyChannelCount := iSeedEncoder_HealthyChannelCount + 1; END_IF;
IF bSeedEncoder_ChB_Healthy THEN iSeedEncoder_HealthyChannelCount := iSeedEncoder_HealthyChannelCount + 1; END_IF;
IF bSeedEncoder_ChC_Healthy THEN iSeedEncoder_HealthyChannelCount := iSeedEncoder_HealthyChannelCount + 1; END_IF;

IF iSeedEncoder_HealthyChannelCount = 3 THEN
    IF (rSeedLiftPos_ChA >= rSeedLiftPos_ChB AND rSeedLiftPos_ChA <= rSeedLiftPos_ChC) OR (rSeedLiftPos_ChA >= rSeedLiftPos_ChC AND rSeedLiftPos_ChA <= rSeedLiftPos_ChB) THEN
        rTempCalcVar1 := rSeedLiftPos_ChA;
    ELSIF (rSeedLiftPos_ChB >= rSeedLiftPos_ChA AND rSeedLiftPos_ChB <= rSeedLiftPos_ChC) OR (rSeedLiftPos_ChB >= rSeedLiftPos_ChC AND rSeedLiftPos_ChB <= rSeedLiftPos_ChA) THEN
        rTempCalcVar1 := rSeedLiftPos_ChB;
    ELSE
        rTempCalcVar1 := rSeedLiftPos_ChC;
    END_IF;
    bSeedEncoder_DegradedOperation := FALSE;
    bSeedEncoder_CompleteFailure := FALSE;
ELSIF iSeedEncoder_HealthyChannelCount = 2 THEN
    IF bSeedEncoder_ChA_Healthy AND bSeedEncoder_ChB_Healthy THEN
        rTempCalcVar1 := (rSeedLiftPos_ChA + rSeedLiftPos_ChB) * 0.5;
    ELSIF bSeedEncoder_ChB_Healthy AND bSeedEncoder_ChC_Healthy THEN
        rTempCalcVar1 := (rSeedLiftPos_ChB + rSeedLiftPos_ChC) * 0.5;
    ELSE
        rTempCalcVar1 := (rSeedLiftPos_ChA + rSeedLiftPos_ChC) * 0.5;
    END_IF;
    bSeedEncoder_DegradedOperation := TRUE;
    bSeedEncoder_CompleteFailure := FALSE;
ELSIF iSeedEncoder_HealthyChannelCount = 1 THEN
    IF bSeedEncoder_ChA_Healthy THEN
        rTempCalcVar1 := rSeedLiftPos_ChA;
    ELSIF bSeedEncoder_ChB_Healthy THEN
        rTempCalcVar1 := rSeedLiftPos_ChB;
    ELSE
        rTempCalcVar1 := rSeedLiftPos_ChC;
    END_IF;
    bSeedEncoder_DegradedOperation := TRUE;
    bSeedEncoder_CompleteFailure := FALSE;
ELSE
    rTempCalcVar1 := rSeedEncoder_PrevOutput;
    bSeedEncoder_DegradedOperation := TRUE;
    bSeedEncoder_CompleteFailure := TRUE;
END_IF;

IF (rTempCalcVar1 - rSeedEncoder_PrevOutput) > rSeedEncoder_SlewLimit THEN
    rSeedEncoder_VotedOutput := rSeedEncoder_PrevOutput + rSeedEncoder_SlewLimit;
ELSIF (rTempCalcVar1 - rSeedEncoder_PrevOutput) < -rSeedEncoder_SlewLimit THEN
    rSeedEncoder_VotedOutput := rSeedEncoder_PrevOutput - rSeedEncoder_SlewLimit;
ELSE
    rSeedEncoder_VotedOutput := rTempCalcVar1;
END_IF;
rSeedEncoder_PrevOutput := rSeedEncoder_VotedOutput;
rVotedSeedPosition_mm := rSeedEncoder_VotedOutput;

(* --- 2oo3 TRIAD: Crucible Weighing Beam Load Cells [kg] --- *)
rLoadCell_MaxDevAllowed := 2.00;
rLoadCell_SlewLimit := 1.00;
rLoadCell_DevAB := ABS(rCrucibleWeight_ChA - rCrucibleWeight_ChB);
rLoadCell_DevBC := ABS(rCrucibleWeight_ChB - rCrucibleWeight_ChC);
rLoadCell_DevCA := ABS(rCrucibleWeight_ChC - rCrucibleWeight_ChA);

tLoadCell_DiscrepancyTimerAB(IN := (rLoadCell_DevAB > rLoadCell_MaxDevAllowed) OR bLoadCellExcitationFail_ChA OR bLoadCellExcitationFail_ChB, PT := T#500MS);
tLoadCell_DiscrepancyTimerBC(IN := (rLoadCell_DevBC > rLoadCell_MaxDevAllowed) OR bLoadCellExcitationFail_ChB OR bLoadCellExcitationFail_ChC, PT := T#500MS);
tLoadCell_DiscrepancyTimerCA(IN := (rLoadCell_DevCA > rLoadCell_MaxDevAllowed) OR bLoadCellExcitationFail_ChC OR bLoadCellExcitationFail_ChA, PT := T#500MS);

bLoadCell_ChA_Healthy := (NOT bLoadCellExcitationFail_ChA) AND NOT (tLoadCell_DiscrepancyTimerAB.Q AND tLoadCell_DiscrepancyTimerCA.Q);
bLoadCell_ChB_Healthy := (NOT bLoadCellExcitationFail_ChB) AND NOT (tLoadCell_DiscrepancyTimerAB.Q AND tLoadCell_DiscrepancyTimerBC.Q);
bLoadCell_ChC_Healthy := (NOT bLoadCellExcitationFail_ChC) AND NOT (tLoadCell_DiscrepancyTimerBC.Q AND tLoadCell_DiscrepancyTimerCA.Q);

iLoadCell_HealthyChannelCount := 0;
IF bLoadCell_ChA_Healthy THEN iLoadCell_HealthyChannelCount := iLoadCell_HealthyChannelCount + 1; END_IF;
IF bLoadCell_ChB_Healthy THEN iLoadCell_HealthyChannelCount := iLoadCell_HealthyChannelCount + 1; END_IF;
IF bLoadCell_ChC_Healthy THEN iLoadCell_HealthyChannelCount := iLoadCell_HealthyChannelCount + 1; END_IF;

IF iLoadCell_HealthyChannelCount = 3 THEN
    IF (rCrucibleWeight_ChA >= rCrucibleWeight_ChB AND rCrucibleWeight_ChA <= rCrucibleWeight_ChC) OR (rCrucibleWeight_ChA >= rCrucibleWeight_ChC AND rCrucibleWeight_ChA <= rCrucibleWeight_ChB) THEN
        rTempCalcVar1 := rCrucibleWeight_ChA;
    ELSIF (rCrucibleWeight_ChB >= rCrucibleWeight_ChA AND rCrucibleWeight_ChB <= rCrucibleWeight_ChC) OR (rCrucibleWeight_ChB >= rCrucibleWeight_ChC AND rCrucibleWeight_ChB <= rCrucibleWeight_ChA) THEN
        rTempCalcVar1 := rCrucibleWeight_ChB;
    ELSE
        rTempCalcVar1 := rCrucibleWeight_ChC;
    END_IF;
    bLoadCell_DegradedOperation := FALSE;
    bLoadCell_CompleteFailure := FALSE;
ELSIF iLoadCell_HealthyChannelCount = 2 THEN
    IF bLoadCell_ChA_Healthy AND bLoadCell_ChB_Healthy THEN
        rTempCalcVar1 := (rCrucibleWeight_ChA + rCrucibleWeight_ChB) * 0.5;
    ELSIF bLoadCell_ChB_Healthy AND bLoadCell_ChC_Healthy THEN
        rTempCalcVar1 := (rCrucibleWeight_ChB + rCrucibleWeight_ChC) * 0.5;
    ELSE
        rTempCalcVar1 := (rCrucibleWeight_ChA + rCrucibleWeight_ChC) * 0.5;
    END_IF;
    bLoadCell_DegradedOperation := TRUE;
    bLoadCell_CompleteFailure := FALSE;
ELSIF iLoadCell_HealthyChannelCount = 1 THEN
    IF bLoadCell_ChA_Healthy THEN
        rTempCalcVar1 := rCrucibleWeight_ChA;
    ELSIF bLoadCell_ChB_Healthy THEN
        rTempCalcVar1 := rCrucibleWeight_ChB;
    ELSE
        rTempCalcVar1 := rCrucibleWeight_ChC;
    END_IF;
    bLoadCell_DegradedOperation := TRUE;
    bLoadCell_CompleteFailure := FALSE;
ELSE
    rTempCalcVar1 := rLoadCell_PrevOutput;
    bLoadCell_DegradedOperation := TRUE;
    bLoadCell_CompleteFailure := TRUE;
END_IF;

IF (rTempCalcVar1 - rLoadCell_PrevOutput) > rLoadCell_SlewLimit THEN
    rLoadCell_VotedOutput := rLoadCell_PrevOutput + rLoadCell_SlewLimit;
ELSIF (rTempCalcVar1 - rLoadCell_PrevOutput) < -rLoadCell_SlewLimit THEN
    rLoadCell_VotedOutput := rLoadCell_PrevOutput - rLoadCell_SlewLimit;
ELSE
    rLoadCell_VotedOutput := rTempCalcVar1;
END_IF;
rLoadCell_PrevOutput := rLoadCell_VotedOutput;
rVotedCrucibleWeight_kg := rLoadCell_VotedOutput;

(* --- MULTI-SENSOR OPTICAL INGOT DIAMETER CONVERGENCE --- *)
IF bCCD_ImageValid_ChA AND bCCD_ImageValid_ChB THEN
    IF ABS(rCCD_DiameterMeas_ChA - rCCD_DiameterMeas_ChB) < 1.0 THEN
        rVotedDiameter_mm := (rCCD_DiameterMeas_ChA + rCCD_DiameterMeas_ChB) * 0.5;
    ELSE
        rVotedDiameter_mm := rCCD_DiameterMeas_ChA;
    END_IF;
ELSIF bCCD_ImageValid_ChA THEN
    rVotedDiameter_mm := rCCD_DiameterMeas_ChA;
ELSIF bCCD_ImageValid_ChB THEN
    rVotedDiameter_mm := rCCD_DiameterMeas_ChB;
ELSE
    rVotedDiameter_mm := rEstimatedDiameter_mm;  (* Fallback to state observer *)
END_IF;

(*
=========================================================================================
  PHASE 3: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE OBSERVER & THERMAL SOLIDIFICATION
=========================================================================================
*)
(* Step 1: Assign Plant Measurement Vector y_meas from 2oo3 TMR Converged Signals *)
rY_Meas_1 := rVotedDiameter_mm;             (* y1: Ingot body diameter [mm] *)
rY_Meas_2 := rVotedSeedVelocity_mm_h;       (* y2: Crystal pull velocity [mm/h] *)
rY_Meas_3 := rMeniscusHeightOptical_mm;     (* y3: Optical meniscus height [mm] *)
rY_Meas_4 := rVotedMeltSurfaceTemp_C;       (* y4: Pyrometer melt temperature [deg C] *)
rY_Meas_5 := rEstimatedSolidAxialGrad_K_mm; (* y5: Interface axial thermal gradient [K/mm] *)
rY_Meas_6 := rCrucibleLiftPosActual;        (* y6: Crucible vertical displacement [mm] *)
rY_Meas_7 := rRecipeTargetOxygen_ppma;      (* y7: Target interstitial oxygen [ppma] *)
rY_Meas_8 := rCuspMagneticCenterFlux_T;     (* y8: Center magnetic flux density [T] *)

(* Step 2: Assign Plant Control Input Vector u *)
rU_Ctrl_1 := rHeaterPowerSetpoint_kW;       (* u1: Graphite heater thyristor active power [kW] *)
rU_Ctrl_2 := rSeedLiftVelocityCmd_mm_h;     (* u2: Seed pull elevator velocity command [mm/h] *)
rU_Ctrl_3 := rCrucibleLiftVelocityCmd_mm_h; (* u3: Crucible lift elevator velocity command [mm/h] *)
rU_Ctrl_4 := rCuspUpperCoilCurrentCmd_A;    (* u4: Superconducting Cusp magnet coil current [A] *)

(* Step 3: Unrolled 8x8 State-Space Priori Propagation (x_pred = A*x + B*u) *)
(* State 1: Ingot Body Diameter D [mm] *)
rX_Pred_1 :=
    (rA_1_1 * rX_State_1)
  + (rA_1_2 * rX_State_2)
  + (rA_1_3 * rX_State_3)
  + (rA_1_4 * rX_State_4)
  + (rA_1_5 * rX_State_5)
  + (rA_1_6 * rX_State_6)
  + (rA_1_7 * rX_State_7)
  + (rA_1_8 * rX_State_8)
  + (rB_1_1 * rU_Ctrl_1)
  + (rB_1_2 * rU_Ctrl_2)
  + (rB_1_3 * rU_Ctrl_3)
  + (rB_1_4 * rU_Ctrl_4);

(* State 2: Crystal Pull Velocity v_pull [mm/h] *)
rX_Pred_2 :=
    (rA_2_1 * rX_State_1)
  + (rA_2_2 * rX_State_2)
  + (rA_2_3 * rX_State_3)
  + (rA_2_4 * rX_State_4)
  + (rA_2_5 * rX_State_5)
  + (rA_2_6 * rX_State_6)
  + (rA_2_7 * rX_State_7)
  + (rA_2_8 * rX_State_8)
  + (rB_2_1 * rU_Ctrl_1)
  + (rB_2_2 * rU_Ctrl_2)
  + (rB_2_3 * rU_Ctrl_3)
  + (rB_2_4 * rU_Ctrl_4);

(* State 3: Meniscus Capillary Height h_men [mm] *)
rX_Pred_3 :=
    (rA_3_1 * rX_State_1)
  + (rA_3_2 * rX_State_2)
  + (rA_3_3 * rX_State_3)
  + (rA_3_4 * rX_State_4)
  + (rA_3_5 * rX_State_5)
  + (rA_3_6 * rX_State_6)
  + (rA_3_7 * rX_State_7)
  + (rA_3_8 * rX_State_8)
  + (rB_3_1 * rU_Ctrl_1)
  + (rB_3_2 * rU_Ctrl_2)
  + (rB_3_3 * rU_Ctrl_3)
  + (rB_3_4 * rU_Ctrl_4);

(* State 4: Bulk Liquid Melt Temperature T_melt [deg C] *)
rX_Pred_4 :=
    (rA_4_1 * rX_State_1)
  + (rA_4_2 * rX_State_2)
  + (rA_4_3 * rX_State_3)
  + (rA_4_4 * rX_State_4)
  + (rA_4_5 * rX_State_5)
  + (rA_4_6 * rX_State_6)
  + (rA_4_7 * rX_State_7)
  + (rA_4_8 * rX_State_8)
  + (rB_4_1 * rU_Ctrl_1)
  + (rB_4_2 * rU_Ctrl_2)
  + (rB_4_3 * rU_Ctrl_3)
  + (rB_4_4 * rU_Ctrl_4);

(* State 5: Solid-Liquid Axial Thermal Gradient Gs [K/mm] *)
rX_Pred_5 :=
    (rA_5_1 * rX_State_1)
  + (rA_5_2 * rX_State_2)
  + (rA_5_3 * rX_State_3)
  + (rA_5_4 * rX_State_4)
  + (rA_5_5 * rX_State_5)
  + (rA_5_6 * rX_State_6)
  + (rA_5_7 * rX_State_7)
  + (rA_5_8 * rX_State_8)
  + (rB_5_1 * rU_Ctrl_1)
  + (rB_5_2 * rU_Ctrl_2)
  + (rB_5_3 * rU_Ctrl_3)
  + (rB_5_4 * rU_Ctrl_4);

(* State 6: Crucible Melt Level Drop z_c [mm] *)
rX_Pred_6 :=
    (rA_6_1 * rX_State_1)
  + (rA_6_2 * rX_State_2)
  + (rA_6_3 * rX_State_3)
  + (rA_6_4 * rX_State_4)
  + (rA_6_5 * rX_State_5)
  + (rA_6_6 * rX_State_6)
  + (rA_6_7 * rX_State_7)
  + (rA_6_8 * rX_State_8)
  + (rB_6_1 * rU_Ctrl_1)
  + (rB_6_2 * rU_Ctrl_2)
  + (rB_6_3 * rU_Ctrl_3)
  + (rB_6_4 * rU_Ctrl_4);

(* State 7: Interstitial Oxygen Concentration Oi [ppma] *)
rX_Pred_7 :=
    (rA_7_1 * rX_State_1)
  + (rA_7_2 * rX_State_2)
  + (rA_7_3 * rX_State_3)
  + (rA_7_4 * rX_State_4)
  + (rA_7_5 * rX_State_5)
  + (rA_7_6 * rX_State_6)
  + (rA_7_7 * rX_State_7)
  + (rA_7_8 * rX_State_8)
  + (rB_7_1 * rU_Ctrl_1)
  + (rB_7_2 * rU_Ctrl_2)
  + (rB_7_3 * rU_Ctrl_3)
  + (rB_7_4 * rU_Ctrl_4);

(* State 8: Cusp Magnetic Melt Damping Factor xi_B [-] *)
rX_Pred_8 :=
    (rA_8_1 * rX_State_1)
  + (rA_8_2 * rX_State_2)
  + (rA_8_3 * rX_State_3)
  + (rA_8_4 * rX_State_4)
  + (rA_8_5 * rX_State_5)
  + (rA_8_6 * rX_State_6)
  + (rA_8_7 * rX_State_7)
  + (rA_8_8 * rX_State_8)
  + (rB_8_1 * rU_Ctrl_1)
  + (rB_8_2 * rU_Ctrl_2)
  + (rB_8_3 * rU_Ctrl_3)
  + (rB_8_4 * rU_Ctrl_4);

(* Step 4: Unrolled 8x8 Measurement Output Propagation (y_model = C*x_pred + D*u) *)
rY_Model_1 :=
    (rC_1_1 * rX_Pred_1)
  + (rC_1_2 * rX_Pred_2)
  + (rC_1_3 * rX_Pred_3)
  + (rC_1_4 * rX_Pred_4)
  + (rC_1_5 * rX_Pred_5)
  + (rC_1_6 * rX_Pred_6)
  + (rC_1_7 * rX_Pred_7)
  + (rC_1_8 * rX_Pred_8)
  + (rD_1_1 * rU_Ctrl_1)
  + (rD_1_2 * rU_Ctrl_2)
  + (rD_1_3 * rU_Ctrl_3)
  + (rD_1_4 * rU_Ctrl_4);

rY_Model_2 :=
    (rC_2_1 * rX_Pred_1)
  + (rC_2_2 * rX_Pred_2)
  + (rC_2_3 * rX_Pred_3)
  + (rC_2_4 * rX_Pred_4)
  + (rC_2_5 * rX_Pred_5)
  + (rC_2_6 * rX_Pred_6)
  + (rC_2_7 * rX_Pred_7)
  + (rC_2_8 * rX_Pred_8)
  + (rD_2_1 * rU_Ctrl_1)
  + (rD_2_2 * rU_Ctrl_2)
  + (rD_2_3 * rU_Ctrl_3)
  + (rD_2_4 * rU_Ctrl_4);

rY_Model_3 :=
    (rC_3_1 * rX_Pred_1)
  + (rC_3_2 * rX_Pred_2)
  + (rC_3_3 * rX_Pred_3)
  + (rC_3_4 * rX_Pred_4)
  + (rC_3_5 * rX_Pred_5)
  + (rC_3_6 * rX_Pred_6)
  + (rC_3_7 * rX_Pred_7)
  + (rC_3_8 * rX_Pred_8)
  + (rD_3_1 * rU_Ctrl_1)
  + (rD_3_2 * rU_Ctrl_2)
  + (rD_3_3 * rU_Ctrl_3)
  + (rD_3_4 * rU_Ctrl_4);

rY_Model_4 :=
    (rC_4_1 * rX_Pred_1)
  + (rC_4_2 * rX_Pred_2)
  + (rC_4_3 * rX_Pred_3)
  + (rC_4_4 * rX_Pred_4)
  + (rC_4_5 * rX_Pred_5)
  + (rC_4_6 * rX_Pred_6)
  + (rC_4_7 * rX_Pred_7)
  + (rC_4_8 * rX_Pred_8)
  + (rD_4_1 * rU_Ctrl_1)
  + (rD_4_2 * rU_Ctrl_2)
  + (rD_4_3 * rU_Ctrl_3)
  + (rD_4_4 * rU_Ctrl_4);

rY_Model_5 :=
    (rC_5_1 * rX_Pred_1)
  + (rC_5_2 * rX_Pred_2)
  + (rC_5_3 * rX_Pred_3)
  + (rC_5_4 * rX_Pred_4)
  + (rC_5_5 * rX_Pred_5)
  + (rC_5_6 * rX_Pred_6)
  + (rC_5_7 * rX_Pred_7)
  + (rC_5_8 * rX_Pred_8)
  + (rD_5_1 * rU_Ctrl_1)
  + (rD_5_2 * rU_Ctrl_2)
  + (rD_5_3 * rU_Ctrl_3)
  + (rD_5_4 * rU_Ctrl_4);

rY_Model_6 :=
    (rC_6_1 * rX_Pred_1)
  + (rC_6_2 * rX_Pred_2)
  + (rC_6_3 * rX_Pred_3)
  + (rC_6_4 * rX_Pred_4)
  + (rC_6_5 * rX_Pred_5)
  + (rC_6_6 * rX_Pred_6)
  + (rC_6_7 * rX_Pred_7)
  + (rC_6_8 * rX_Pred_8)
  + (rD_6_1 * rU_Ctrl_1)
  + (rD_6_2 * rU_Ctrl_2)
  + (rD_6_3 * rU_Ctrl_3)
  + (rD_6_4 * rU_Ctrl_4);

rY_Model_7 :=
    (rC_7_1 * rX_Pred_1)
  + (rC_7_2 * rX_Pred_2)
  + (rC_7_3 * rX_Pred_3)
  + (rC_7_4 * rX_Pred_4)
  + (rC_7_5 * rX_Pred_5)
  + (rC_7_6 * rX_Pred_6)
  + (rC_7_7 * rX_Pred_7)
  + (rC_7_8 * rX_Pred_8)
  + (rD_7_1 * rU_Ctrl_1)
  + (rD_7_2 * rU_Ctrl_2)
  + (rD_7_3 * rU_Ctrl_3)
  + (rD_7_4 * rU_Ctrl_4);

rY_Model_8 :=
    (rC_8_1 * rX_Pred_1)
  + (rC_8_2 * rX_Pred_2)
  + (rC_8_3 * rX_Pred_3)
  + (rC_8_4 * rX_Pred_4)
  + (rC_8_5 * rX_Pred_5)
  + (rC_8_6 * rX_Pred_6)
  + (rC_8_7 * rX_Pred_7)
  + (rC_8_8 * rX_Pred_8)
  + (rD_8_1 * rU_Ctrl_1)
  + (rD_8_2 * rU_Ctrl_2)
  + (rD_8_3 * rU_Ctrl_3)
  + (rD_8_4 * rU_Ctrl_4);

(* Step 5: Observer Innovation Residual Calculation (e = y_meas - y_model) *)
rInnov_1 := rY_Meas_1 - rY_Model_1;
rInnov_2 := rY_Meas_2 - rY_Model_2;
rInnov_3 := rY_Meas_3 - rY_Model_3;
rInnov_4 := rY_Meas_4 - rY_Model_4;
rInnov_5 := rY_Meas_5 - rY_Model_5;
rInnov_6 := rY_Meas_6 - rY_Model_6;
rInnov_7 := rY_Meas_7 - rY_Model_7;
rInnov_8 := rY_Meas_8 - rY_Model_8;

(* Step 6: Unrolled Luenberger Kalman Filter State Correction (x_hat = x_pred + L*innov) *)
rX_Hat_1 := rX_Pred_1
  + (rL_Gain_1_1 * rInnov_1)
  + (rL_Gain_1_2 * rInnov_2)
  + (rL_Gain_1_3 * rInnov_3)
  + (rL_Gain_1_4 * rInnov_4)
  + (rL_Gain_1_5 * rInnov_5)
  + (rL_Gain_1_6 * rInnov_6)
  + (rL_Gain_1_7 * rInnov_7)
  + (rL_Gain_1_8 * rInnov_8);
rX_State_1 := rX_Hat_1;

rX_Hat_2 := rX_Pred_2
  + (rL_Gain_2_1 * rInnov_1)
  + (rL_Gain_2_2 * rInnov_2)
  + (rL_Gain_2_3 * rInnov_3)
  + (rL_Gain_2_4 * rInnov_4)
  + (rL_Gain_2_5 * rInnov_5)
  + (rL_Gain_2_6 * rInnov_6)
  + (rL_Gain_2_7 * rInnov_7)
  + (rL_Gain_2_8 * rInnov_8);
rX_State_2 := rX_Hat_2;

rX_Hat_3 := rX_Pred_3
  + (rL_Gain_3_1 * rInnov_1)
  + (rL_Gain_3_2 * rInnov_2)
  + (rL_Gain_3_3 * rInnov_3)
  + (rL_Gain_3_4 * rInnov_4)
  + (rL_Gain_3_5 * rInnov_5)
  + (rL_Gain_3_6 * rInnov_6)
  + (rL_Gain_3_7 * rInnov_7)
  + (rL_Gain_3_8 * rInnov_8);
rX_State_3 := rX_Hat_3;

rX_Hat_4 := rX_Pred_4
  + (rL_Gain_4_1 * rInnov_1)
  + (rL_Gain_4_2 * rInnov_2)
  + (rL_Gain_4_3 * rInnov_3)
  + (rL_Gain_4_4 * rInnov_4)
  + (rL_Gain_4_5 * rInnov_5)
  + (rL_Gain_4_6 * rInnov_6)
  + (rL_Gain_4_7 * rInnov_7)
  + (rL_Gain_4_8 * rInnov_8);
rX_State_4 := rX_Hat_4;

rX_Hat_5 := rX_Pred_5
  + (rL_Gain_5_1 * rInnov_1)
  + (rL_Gain_5_2 * rInnov_2)
  + (rL_Gain_5_3 * rInnov_3)
  + (rL_Gain_5_4 * rInnov_4)
  + (rL_Gain_5_5 * rInnov_5)
  + (rL_Gain_5_6 * rInnov_6)
  + (rL_Gain_5_7 * rInnov_7)
  + (rL_Gain_5_8 * rInnov_8);
rX_State_5 := rX_Hat_5;

rX_Hat_6 := rX_Pred_6
  + (rL_Gain_6_1 * rInnov_1)
  + (rL_Gain_6_2 * rInnov_2)
  + (rL_Gain_6_3 * rInnov_3)
  + (rL_Gain_6_4 * rInnov_4)
  + (rL_Gain_6_5 * rInnov_5)
  + (rL_Gain_6_6 * rInnov_6)
  + (rL_Gain_6_7 * rInnov_7)
  + (rL_Gain_6_8 * rInnov_8);
rX_State_6 := rX_Hat_6;

rX_Hat_7 := rX_Pred_7
  + (rL_Gain_7_1 * rInnov_1)
  + (rL_Gain_7_2 * rInnov_2)
  + (rL_Gain_7_3 * rInnov_3)
  + (rL_Gain_7_4 * rInnov_4)
  + (rL_Gain_7_5 * rInnov_5)
  + (rL_Gain_7_6 * rInnov_6)
  + (rL_Gain_7_7 * rInnov_7)
  + (rL_Gain_7_8 * rInnov_8);
rX_State_7 := rX_Hat_7;

rX_Hat_8 := rX_Pred_8
  + (rL_Gain_8_1 * rInnov_1)
  + (rL_Gain_8_2 * rInnov_2)
  + (rL_Gain_8_3 * rInnov_3)
  + (rL_Gain_8_4 * rInnov_4)
  + (rL_Gain_8_5 * rInnov_5)
  + (rL_Gain_8_6 * rInnov_6)
  + (rL_Gain_8_7 * rInnov_7)
  + (rL_Gain_8_8 * rInnov_8);
rX_State_8 := rX_Hat_8;

(* Step 7: Real-Time Physical Saturation & Boundary Clamping *)
IF rX_State_1 < 1.0 THEN rX_State_1 := 1.0; ELSIF rX_State_1 > 350.0 THEN rX_State_1 := 350.0; END_IF;
IF rX_State_2 < 0.0 THEN rX_State_2 := 0.0; ELSIF rX_State_2 > 600.0 THEN rX_State_2 := 600.0; END_IF;
IF rX_State_3 < 0.5 THEN rX_State_3 := 0.5; ELSIF rX_State_3 > 25.0 THEN rX_State_3 := 25.0; END_IF;
IF rX_State_4 < 1400.0 THEN rX_State_4 := 1400.0; ELSIF rX_State_4 > 1650.0 THEN rX_State_4 := 1650.0; END_IF;
IF rX_State_5 < 5.0 THEN rX_State_5 := 5.0; ELSIF rX_State_5 > 150.0 THEN rX_State_5 := 150.0; END_IF;
IF rX_State_7 < 2.0 THEN rX_State_7 := 2.0; ELSIF rX_State_7 > 45.0 THEN rX_State_7 := 45.0; END_IF;
IF rX_State_8 < 0.0 THEN rX_State_8 := 0.0; ELSIF rX_State_8 > 1.0 THEN rX_State_8 := 1.0; END_IF;

rEstimatedDiameter_mm         := rX_State_1;
rEstimatedPullVelocity_mm_h   := rX_State_2;
rEstimatedMeniscusHeight_mm   := rX_State_3;
rEstimatedBulkMeltTemp_C      := rX_State_4;
rEstimatedSolidAxialGrad_K_mm := rX_State_5;
rEstimatedCrucibleDrop_mm     := rX_State_6;
rEstimatedOxygenContent_ppma  := rX_State_7;
rEstimatedCuspDampingFactor   := rX_State_8;

(* ========================================================================= *)
(* Step 8: STEFAN PHASE TRANSITION SOLID-LIQUID INTERFACE THERMAL BALANCE     *)
(* ks * Gs - km * Gm = rho_s * Lf * v_growth                                 *)
(* ========================================================================= *)
rTempCalcVar1 := (rEstimatedBulkMeltTemp_C - rConst_MeltingPoint_C) / 12.5; (* Liquid gradient Gm [K/mm] *)
IF rTempCalcVar1 < 0.1 THEN rTempCalcVar1 := 0.1; END_IF;

rTempCalcVar2 := rConst_SolidThermCond_W_mK * (rEstimatedSolidAxialGrad_K_mm * 1000.0); (* [W/m2] *)
rTempCalcVar3 := rConst_LiquidThermCond_W_mK * (rTempCalcVar1 * 1000.0); (* [W/m2] *)
rTempCalcVar4 := rTempCalcVar2 - rTempCalcVar3; (* Net latent heat flux [W/m2] *)
IF rTempCalcVar4 < 0.0 THEN rTempCalcVar4 := 0.0; END_IF;

rTempCalcVar1 := rTempCalcVar4 / (rConst_Rho_Solid_kg_m3 * rConst_LatentHeat_J_kg); (* [m/s] *)
rActualSolidificationRate_kg_h := (rTempCalcVar1 * 3600000.0); (* Temporary conversion to mm/h *)

rActualSolidificationRate_kg_h :=
    rConst_Rho_Solid_kg_m3
  * 3.14159265
  * ((rEstimatedDiameter_mm * 0.0005) * (rEstimatedDiameter_mm * 0.0005))
  * (rActualSolidificationRate_kg_h * 0.001); (* Solidification rate [kg/h] *)

(* ========================================================================= *)
(* Step 9: HURLE-MULLINS-SEKERKA MORPHOLOGICAL INTERFACE STABILITY CRITERION *)
(* ========================================================================= *)
rTempCalcVar1 := 0.85; (* Liquidus slope factor for dopant / oxygen [K/ppma] *)
rTempCalcVar2 := (rTempCalcVar1 * rEstimatedOxygenContent_ppma * (1.0 - rConst_SegregCoeffOxygen)) / (rConst_SegregCoeffOxygen * rConst_DiffusivityOxygen_cm2_s * 100.0);
rTempCalcVar3 := (rConst_SolidThermCond_W_mK + rConst_LiquidThermCond_W_mK) / (2.0 * rConst_LiquidThermCond_W_mK);
rTempCalcVar4 := rTempCalcVar2 * rTempCalcVar3; (* Stability critical ratio [K*s/mm2] *)

(* ========================================================================= *)
(* Step 10: VORONKOV POINT DEFECT REGIME CALCULATION (v / Gs)                *)
(* ========================================================================= *)
rTempCalcVar1 := rEstimatedPullVelocity_mm_h / 60.0; (* [mm/min] *)
IF rEstimatedSolidAxialGrad_K_mm > 0.5 THEN
    rVoronkovDefectRatio := rTempCalcVar1 / rEstimatedSolidAxialGrad_K_mm; (* [mm2/min/K] *)
ELSE
    rVoronkovDefectRatio := 0.134;
END_IF;

IF rVoronkovDefectRatio > rConst_VoronkovCrit_mm2_min_K THEN
    bVacancyDefectDominant := TRUE;   (* Vacancy-rich COP regime *)
ELSE
    bVacancyDefectDominant := FALSE;  (* Interstitial-rich A/B swirl regime *)
END_IF;

(* ========================================================================= *)
(* Step 11: DYNAMIC LAPLACE-YOUNG CAPILLARY MENISCUS PROFILE                *)
(* ========================================================================= *)
rTempCalcVar1 := SQRT((2.0 * rConst_SurfaceTension_N_m) / (rConst_Rho_Liquid_kg_m3 * rConst_Gravity_m_s2)) * 1000.0; (* Capillary length [mm] *)
rTempCalcVar2 := rTempCalcVar1 * SQRT(1.0 - SIN(rConst_GrowthContactAngle_deg * 3.14159265 / 180.0)); (* h_eq [mm] *)
rDiameterTrackingError_mm := rRecipeTargetDiameter_mm - rEstimatedDiameter_mm;

(* ========================================================================= *)
(* Step 12: CRUCIBLE MELT LEVEL DROP & MASS BALANCE COMPENSATION             *)
(* ========================================================================= *)
rTempCalcVar1 := (rEstimatedDiameter_mm * 0.5) / 406.4; (* Ratio R_xtal / R_cruc *)
rTempCalcVar2 := (rConst_Rho_Solid_kg_m3 / rConst_Rho_Liquid_kg_m3) * (rTempCalcVar1 * rTempCalcVar1);
rCrucibleLiftVelocityCmd_mm_h := rEstimatedPullVelocity_mm_h * (rTempCalcVar2 / (1.0 - rTempCalcVar2));

rCurrentIngotLength_mm := rVotedSeedPosition_mm;
rCurrentCrystalWeight_kg :=
    rConst_Rho_Solid_kg_m3
  * 3.14159265
  * ((rEstimatedDiameter_mm * 0.0005) * (rEstimatedDiameter_mm * 0.0005))
  * (rCurrentIngotLength_mm * 0.001);
rRemainingSiliconMelt_kg := rVotedCrucibleWeight_kg - 85.0;
IF rRemainingSiliconMelt_kg < 0.0 THEN rRemainingSiliconMelt_kg := 0.0; END_IF;

(* ========================================================================= *)
(* Step 13: CZOCHRALSKI HYDRODYNAMIC TRANSPORT DIMENSIONLESS NUMBERS         *)
(* Marangoni Number (Ma), Hartmann Number (Ha), Grashof Number (Gr)          *)
(* ========================================================================= *)
(* Marangoni Number: Ma = (-dgamma/dT * deltaT * L) / (mu * alpha) *)
(* For silicon: dgamma/dT = -0.00028 N/(m*K), deltaT = T_melt - Tm *)
rTempCalcVar1 := ABS(rEstimatedBulkMeltTemp_C - rConst_MeltingPoint_C); (* Delta T [K] *)
rTempCalcVar2 := (0.00028 * rTempCalcVar1 * 0.4064) / (rConst_DynamicViscosity_Pa_s * 0.000025); (* Thermal diffusivity alpha = 2.5e-5 m2/s *)
rMarangoniNumber := rTempCalcVar2;

(* Hartmann Number: Ha = B0 * R_crucible * SQRT(sigma_e / mu) *)
(* Quantifies magnetic Lorentz damping against buoyant/thermocapillary melt eddies *)
rTempCalcVar3 := SQRT(rConst_ElecConductivity_S_m / rConst_DynamicViscosity_Pa_s); (* SQRT(1.25e6 / 7.5e-4) = 40,824 *)
rHartmannNumber := rCuspMagneticCenterFlux_T * 0.4064 * rTempCalcVar3;

(* Grashof Number: Gr = (g * beta * deltaT * R_c^3) / nu^2 *)
(* Kinematic viscosity nu = mu / rho_L = 7.5e-4 / 2570 = 2.92e-7 m2/s *)
(* Volumetric thermal expansion beta = 1.4e-4 1/K *)
rTempCalcVar4 := (rConst_Gravity_m_s2 * 0.00014 * rTempCalcVar1 * (0.4064 * 0.4064 * 0.4064)) / (0.000000292 * 0.000000292);
rGrashofNumber := rTempCalcVar4;

(* ========================================================================= *)
(* Step 14: INGOT THERMO-MECHANICAL ELASTIC STRESS & DISLOCATION CRACK RISK   *)
(* Thermal stress: sigma_th = (E * alpha_th / (1 - nu)) * Delta_T_radial      *)
(* Prevents thermal stress fracture during shoulder flaring and tail-out     *)
(* ========================================================================= *)
(* Estimated radial temperature difference across 300 mm ingot core-to-surface *)
rTempCalcVar1 := rEstimatedSolidAxialGrad_K_mm * (rEstimatedDiameter_mm * 0.12); (* Radial Delta T [K] *)
rTempCalcVar2 := (rConst_YoungsModulus_GPa * 1000.0 * rConst_ThermalExpCoeff_1_K) / (1.0 - rConst_PoissonRatio); (* Elastic factor [MPa/K] *)
rCalculatedThermalStress_MPa := rTempCalcVar2 * rTempCalcVar1; (* Principal thermal stress [MPa] *)

(* Critical resolved shear stress for silicon {111}<110> slip systems ~ 35.0 MPa at 1000 C *)
IF rCalculatedThermalStress_MPa > 35.0 THEN
    bAlarm_StructureLossDislocation_H_Active := TRUE;
END_IF;

(*
=========================================================================================
  PHASE 4: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8) WITH 2 UNROLLED PGD ITERATIONS
=========================================================================================
*)
(* Set Horizon N=8 Reference Trajectories x_ref based on Active Recipe Setpoints *)
(* Horizon Step 0 Reference Vector *)
rMPC_X_Ref_0_1 := rRecipeTargetDiameter_mm;        (* Target Diameter: 300.0 mm *)
rMPC_X_Ref_0_2 := rRecipeTargetPullSpeed_mm_h;     (* Baseline Pull Speed: 85.0 mm/h *)
rMPC_X_Ref_0_3 := 6.85;                             (* Equilibrium Meniscus Height: 6.85 mm *)
rMPC_X_Ref_0_4 := 1424.0;                           (* Target Bulk Melt Temp: 1424.0 C *)
rMPC_X_Ref_0_5 := 32.5;                             (* Target Interface Gradient Gs: 32.5 K/mm *)
rMPC_X_Ref_0_6 := 0.0;                              (* Target Interface Level Deviation: 0.0 mm *)
rMPC_X_Ref_0_7 := rRecipeTargetOxygen_ppma;         (* Target Oxygen Content: 18.0 ppma *)
rMPC_X_Ref_0_8 := 0.85;                             (* Target Magnetic Damping Factor *)

(* Horizon Step 1 Reference Vector *)
rMPC_X_Ref_1_1 := rRecipeTargetDiameter_mm;        (* Target Diameter: 300.0 mm *)
rMPC_X_Ref_1_2 := rRecipeTargetPullSpeed_mm_h;     (* Baseline Pull Speed: 85.0 mm/h *)
rMPC_X_Ref_1_3 := 6.85;                             (* Equilibrium Meniscus Height: 6.85 mm *)
rMPC_X_Ref_1_4 := 1424.0;                           (* Target Bulk Melt Temp: 1424.0 C *)
rMPC_X_Ref_1_5 := 32.5;                             (* Target Interface Gradient Gs: 32.5 K/mm *)
rMPC_X_Ref_1_6 := 0.0;                              (* Target Interface Level Deviation: 0.0 mm *)
rMPC_X_Ref_1_7 := rRecipeTargetOxygen_ppma;         (* Target Oxygen Content: 18.0 ppma *)
rMPC_X_Ref_1_8 := 0.85;                             (* Target Magnetic Damping Factor *)

(* Horizon Step 2 Reference Vector *)
rMPC_X_Ref_2_1 := rRecipeTargetDiameter_mm;        (* Target Diameter: 300.0 mm *)
rMPC_X_Ref_2_2 := rRecipeTargetPullSpeed_mm_h;     (* Baseline Pull Speed: 85.0 mm/h *)
rMPC_X_Ref_2_3 := 6.85;                             (* Equilibrium Meniscus Height: 6.85 mm *)
rMPC_X_Ref_2_4 := 1424.0;                           (* Target Bulk Melt Temp: 1424.0 C *)
rMPC_X_Ref_2_5 := 32.5;                             (* Target Interface Gradient Gs: 32.5 K/mm *)
rMPC_X_Ref_2_6 := 0.0;                              (* Target Interface Level Deviation: 0.0 mm *)
rMPC_X_Ref_2_7 := rRecipeTargetOxygen_ppma;         (* Target Oxygen Content: 18.0 ppma *)
rMPC_X_Ref_2_8 := 0.85;                             (* Target Magnetic Damping Factor *)

(* Horizon Step 3 Reference Vector *)
rMPC_X_Ref_3_1 := rRecipeTargetDiameter_mm;        (* Target Diameter: 300.0 mm *)
rMPC_X_Ref_3_2 := rRecipeTargetPullSpeed_mm_h;     (* Baseline Pull Speed: 85.0 mm/h *)
rMPC_X_Ref_3_3 := 6.85;                             (* Equilibrium Meniscus Height: 6.85 mm *)
rMPC_X_Ref_3_4 := 1424.0;                           (* Target Bulk Melt Temp: 1424.0 C *)
rMPC_X_Ref_3_5 := 32.5;                             (* Target Interface Gradient Gs: 32.5 K/mm *)
rMPC_X_Ref_3_6 := 0.0;                              (* Target Interface Level Deviation: 0.0 mm *)
rMPC_X_Ref_3_7 := rRecipeTargetOxygen_ppma;         (* Target Oxygen Content: 18.0 ppma *)
rMPC_X_Ref_3_8 := 0.85;                             (* Target Magnetic Damping Factor *)

(* Horizon Step 4 Reference Vector *)
rMPC_X_Ref_4_1 := rRecipeTargetDiameter_mm;        (* Target Diameter: 300.0 mm *)
rMPC_X_Ref_4_2 := rRecipeTargetPullSpeed_mm_h;     (* Baseline Pull Speed: 85.0 mm/h *)
rMPC_X_Ref_4_3 := 6.85;                             (* Equilibrium Meniscus Height: 6.85 mm *)
rMPC_X_Ref_4_4 := 1424.0;                           (* Target Bulk Melt Temp: 1424.0 C *)
rMPC_X_Ref_4_5 := 32.5;                             (* Target Interface Gradient Gs: 32.5 K/mm *)
rMPC_X_Ref_4_6 := 0.0;                              (* Target Interface Level Deviation: 0.0 mm *)
rMPC_X_Ref_4_7 := rRecipeTargetOxygen_ppma;         (* Target Oxygen Content: 18.0 ppma *)
rMPC_X_Ref_4_8 := 0.85;                             (* Target Magnetic Damping Factor *)

(* Horizon Step 5 Reference Vector *)
rMPC_X_Ref_5_1 := rRecipeTargetDiameter_mm;        (* Target Diameter: 300.0 mm *)
rMPC_X_Ref_5_2 := rRecipeTargetPullSpeed_mm_h;     (* Baseline Pull Speed: 85.0 mm/h *)
rMPC_X_Ref_5_3 := 6.85;                             (* Equilibrium Meniscus Height: 6.85 mm *)
rMPC_X_Ref_5_4 := 1424.0;                           (* Target Bulk Melt Temp: 1424.0 C *)
rMPC_X_Ref_5_5 := 32.5;                             (* Target Interface Gradient Gs: 32.5 K/mm *)
rMPC_X_Ref_5_6 := 0.0;                              (* Target Interface Level Deviation: 0.0 mm *)
rMPC_X_Ref_5_7 := rRecipeTargetOxygen_ppma;         (* Target Oxygen Content: 18.0 ppma *)
rMPC_X_Ref_5_8 := 0.85;                             (* Target Magnetic Damping Factor *)

(* Horizon Step 6 Reference Vector *)
rMPC_X_Ref_6_1 := rRecipeTargetDiameter_mm;        (* Target Diameter: 300.0 mm *)
rMPC_X_Ref_6_2 := rRecipeTargetPullSpeed_mm_h;     (* Baseline Pull Speed: 85.0 mm/h *)
rMPC_X_Ref_6_3 := 6.85;                             (* Equilibrium Meniscus Height: 6.85 mm *)
rMPC_X_Ref_6_4 := 1424.0;                           (* Target Bulk Melt Temp: 1424.0 C *)
rMPC_X_Ref_6_5 := 32.5;                             (* Target Interface Gradient Gs: 32.5 K/mm *)
rMPC_X_Ref_6_6 := 0.0;                              (* Target Interface Level Deviation: 0.0 mm *)
rMPC_X_Ref_6_7 := rRecipeTargetOxygen_ppma;         (* Target Oxygen Content: 18.0 ppma *)
rMPC_X_Ref_6_8 := 0.85;                             (* Target Magnetic Damping Factor *)

(* Horizon Step 7 Reference Vector *)
rMPC_X_Ref_7_1 := rRecipeTargetDiameter_mm;        (* Target Diameter: 300.0 mm *)
rMPC_X_Ref_7_2 := rRecipeTargetPullSpeed_mm_h;     (* Baseline Pull Speed: 85.0 mm/h *)
rMPC_X_Ref_7_3 := 6.85;                             (* Equilibrium Meniscus Height: 6.85 mm *)
rMPC_X_Ref_7_4 := 1424.0;                           (* Target Bulk Melt Temp: 1424.0 C *)
rMPC_X_Ref_7_5 := 32.5;                             (* Target Interface Gradient Gs: 32.5 K/mm *)
rMPC_X_Ref_7_6 := 0.0;                              (* Target Interface Level Deviation: 0.0 mm *)
rMPC_X_Ref_7_7 := rRecipeTargetOxygen_ppma;         (* Target Oxygen Content: 18.0 ppma *)
rMPC_X_Ref_7_8 := 0.85;                             (* Target Magnetic Damping Factor *)

(* Horizon Step 8 Reference Vector *)
rMPC_X_Ref_8_1 := rRecipeTargetDiameter_mm;        (* Target Diameter: 300.0 mm *)
rMPC_X_Ref_8_2 := rRecipeTargetPullSpeed_mm_h;     (* Baseline Pull Speed: 85.0 mm/h *)
rMPC_X_Ref_8_3 := 6.85;                             (* Equilibrium Meniscus Height: 6.85 mm *)
rMPC_X_Ref_8_4 := 1424.0;                           (* Target Bulk Melt Temp: 1424.0 C *)
rMPC_X_Ref_8_5 := 32.5;                             (* Target Interface Gradient Gs: 32.5 K/mm *)
rMPC_X_Ref_8_6 := 0.0;                              (* Target Interface Level Deviation: 0.0 mm *)
rMPC_X_Ref_8_7 := rRecipeTargetOxygen_ppma;         (* Target Oxygen Content: 18.0 ppma *)
rMPC_X_Ref_8_8 := 0.85;                             (* Target Magnetic Damping Factor *)

(* Horizon Initial State Step 0 Initialized from Cyber-Physical Observer Estimates *)
rMPC_X_0_1 := rX_Hat_1;
rMPC_X_0_2 := rX_Hat_2;
rMPC_X_0_3 := rX_Hat_3;
rMPC_X_0_4 := rX_Hat_4;
rMPC_X_0_5 := rX_Hat_5;
rMPC_X_0_6 := rX_Hat_6;
rMPC_X_0_7 := rX_Hat_7;
rMPC_X_0_8 := rX_Hat_8;

(* ========================================================================= *)
(* MPC PGD ITERATION 1: COARSE TRAJECTORY OPTIMIZATION                       *)
(* ========================================================================= *)
(* Step 4.1.1: Forward State Trajectory Prediction (Iteration 1) *)
(* --- Horizon Forward Prediction Step k = 0 -> 1 --- *)
rMPC_X_1_1 :=
    (rA_1_1 * rMPC_X_0_1)
  + (rA_1_2 * rMPC_X_0_2)
  + (rA_1_3 * rMPC_X_0_3)
  + (rA_1_4 * rMPC_X_0_4)
  + (rA_1_5 * rMPC_X_0_5)
  + (rA_1_6 * rMPC_X_0_6)
  + (rA_1_7 * rMPC_X_0_7)
  + (rA_1_8 * rMPC_X_0_8)
  + (rB_1_1 * rMPC_U_0_1)
  + (rB_1_2 * rMPC_U_0_2)
  + (rB_1_3 * rMPC_U_0_3)
  + (rB_1_4 * rMPC_U_0_4);
rMPC_X_1_2 :=
    (rA_2_1 * rMPC_X_0_1)
  + (rA_2_2 * rMPC_X_0_2)
  + (rA_2_3 * rMPC_X_0_3)
  + (rA_2_4 * rMPC_X_0_4)
  + (rA_2_5 * rMPC_X_0_5)
  + (rA_2_6 * rMPC_X_0_6)
  + (rA_2_7 * rMPC_X_0_7)
  + (rA_2_8 * rMPC_X_0_8)
  + (rB_2_1 * rMPC_U_0_1)
  + (rB_2_2 * rMPC_U_0_2)
  + (rB_2_3 * rMPC_U_0_3)
  + (rB_2_4 * rMPC_U_0_4);
rMPC_X_1_3 :=
    (rA_3_1 * rMPC_X_0_1)
  + (rA_3_2 * rMPC_X_0_2)
  + (rA_3_3 * rMPC_X_0_3)
  + (rA_3_4 * rMPC_X_0_4)
  + (rA_3_5 * rMPC_X_0_5)
  + (rA_3_6 * rMPC_X_0_6)
  + (rA_3_7 * rMPC_X_0_7)
  + (rA_3_8 * rMPC_X_0_8)
  + (rB_3_1 * rMPC_U_0_1)
  + (rB_3_2 * rMPC_U_0_2)
  + (rB_3_3 * rMPC_U_0_3)
  + (rB_3_4 * rMPC_U_0_4);
rMPC_X_1_4 :=
    (rA_4_1 * rMPC_X_0_1)
  + (rA_4_2 * rMPC_X_0_2)
  + (rA_4_3 * rMPC_X_0_3)
  + (rA_4_4 * rMPC_X_0_4)
  + (rA_4_5 * rMPC_X_0_5)
  + (rA_4_6 * rMPC_X_0_6)
  + (rA_4_7 * rMPC_X_0_7)
  + (rA_4_8 * rMPC_X_0_8)
  + (rB_4_1 * rMPC_U_0_1)
  + (rB_4_2 * rMPC_U_0_2)
  + (rB_4_3 * rMPC_U_0_3)
  + (rB_4_4 * rMPC_U_0_4);
rMPC_X_1_5 :=
    (rA_5_1 * rMPC_X_0_1)
  + (rA_5_2 * rMPC_X_0_2)
  + (rA_5_3 * rMPC_X_0_3)
  + (rA_5_4 * rMPC_X_0_4)
  + (rA_5_5 * rMPC_X_0_5)
  + (rA_5_6 * rMPC_X_0_6)
  + (rA_5_7 * rMPC_X_0_7)
  + (rA_5_8 * rMPC_X_0_8)
  + (rB_5_1 * rMPC_U_0_1)
  + (rB_5_2 * rMPC_U_0_2)
  + (rB_5_3 * rMPC_U_0_3)
  + (rB_5_4 * rMPC_U_0_4);
rMPC_X_1_6 :=
    (rA_6_1 * rMPC_X_0_1)
  + (rA_6_2 * rMPC_X_0_2)
  + (rA_6_3 * rMPC_X_0_3)
  + (rA_6_4 * rMPC_X_0_4)
  + (rA_6_5 * rMPC_X_0_5)
  + (rA_6_6 * rMPC_X_0_6)
  + (rA_6_7 * rMPC_X_0_7)
  + (rA_6_8 * rMPC_X_0_8)
  + (rB_6_1 * rMPC_U_0_1)
  + (rB_6_2 * rMPC_U_0_2)
  + (rB_6_3 * rMPC_U_0_3)
  + (rB_6_4 * rMPC_U_0_4);
rMPC_X_1_7 :=
    (rA_7_1 * rMPC_X_0_1)
  + (rA_7_2 * rMPC_X_0_2)
  + (rA_7_3 * rMPC_X_0_3)
  + (rA_7_4 * rMPC_X_0_4)
  + (rA_7_5 * rMPC_X_0_5)
  + (rA_7_6 * rMPC_X_0_6)
  + (rA_7_7 * rMPC_X_0_7)
  + (rA_7_8 * rMPC_X_0_8)
  + (rB_7_1 * rMPC_U_0_1)
  + (rB_7_2 * rMPC_U_0_2)
  + (rB_7_3 * rMPC_U_0_3)
  + (rB_7_4 * rMPC_U_0_4);
rMPC_X_1_8 :=
    (rA_8_1 * rMPC_X_0_1)
  + (rA_8_2 * rMPC_X_0_2)
  + (rA_8_3 * rMPC_X_0_3)
  + (rA_8_4 * rMPC_X_0_4)
  + (rA_8_5 * rMPC_X_0_5)
  + (rA_8_6 * rMPC_X_0_6)
  + (rA_8_7 * rMPC_X_0_7)
  + (rA_8_8 * rMPC_X_0_8)
  + (rB_8_1 * rMPC_U_0_1)
  + (rB_8_2 * rMPC_U_0_2)
  + (rB_8_3 * rMPC_U_0_3)
  + (rB_8_4 * rMPC_U_0_4);

(* --- Horizon Forward Prediction Step k = 1 -> 2 --- *)
rMPC_X_2_1 :=
    (rA_1_1 * rMPC_X_1_1)
  + (rA_1_2 * rMPC_X_1_2)
  + (rA_1_3 * rMPC_X_1_3)
  + (rA_1_4 * rMPC_X_1_4)
  + (rA_1_5 * rMPC_X_1_5)
  + (rA_1_6 * rMPC_X_1_6)
  + (rA_1_7 * rMPC_X_1_7)
  + (rA_1_8 * rMPC_X_1_8)
  + (rB_1_1 * rMPC_U_1_1)
  + (rB_1_2 * rMPC_U_1_2)
  + (rB_1_3 * rMPC_U_1_3)
  + (rB_1_4 * rMPC_U_1_4);
rMPC_X_2_2 :=
    (rA_2_1 * rMPC_X_1_1)
  + (rA_2_2 * rMPC_X_1_2)
  + (rA_2_3 * rMPC_X_1_3)
  + (rA_2_4 * rMPC_X_1_4)
  + (rA_2_5 * rMPC_X_1_5)
  + (rA_2_6 * rMPC_X_1_6)
  + (rA_2_7 * rMPC_X_1_7)
  + (rA_2_8 * rMPC_X_1_8)
  + (rB_2_1 * rMPC_U_1_1)
  + (rB_2_2 * rMPC_U_1_2)
  + (rB_2_3 * rMPC_U_1_3)
  + (rB_2_4 * rMPC_U_1_4);
rMPC_X_2_3 :=
    (rA_3_1 * rMPC_X_1_1)
  + (rA_3_2 * rMPC_X_1_2)
  + (rA_3_3 * rMPC_X_1_3)
  + (rA_3_4 * rMPC_X_1_4)
  + (rA_3_5 * rMPC_X_1_5)
  + (rA_3_6 * rMPC_X_1_6)
  + (rA_3_7 * rMPC_X_1_7)
  + (rA_3_8 * rMPC_X_1_8)
  + (rB_3_1 * rMPC_U_1_1)
  + (rB_3_2 * rMPC_U_1_2)
  + (rB_3_3 * rMPC_U_1_3)
  + (rB_3_4 * rMPC_U_1_4);
rMPC_X_2_4 :=
    (rA_4_1 * rMPC_X_1_1)
  + (rA_4_2 * rMPC_X_1_2)
  + (rA_4_3 * rMPC_X_1_3)
  + (rA_4_4 * rMPC_X_1_4)
  + (rA_4_5 * rMPC_X_1_5)
  + (rA_4_6 * rMPC_X_1_6)
  + (rA_4_7 * rMPC_X_1_7)
  + (rA_4_8 * rMPC_X_1_8)
  + (rB_4_1 * rMPC_U_1_1)
  + (rB_4_2 * rMPC_U_1_2)
  + (rB_4_3 * rMPC_U_1_3)
  + (rB_4_4 * rMPC_U_1_4);
rMPC_X_2_5 :=
    (rA_5_1 * rMPC_X_1_1)
  + (rA_5_2 * rMPC_X_1_2)
  + (rA_5_3 * rMPC_X_1_3)
  + (rA_5_4 * rMPC_X_1_4)
  + (rA_5_5 * rMPC_X_1_5)
  + (rA_5_6 * rMPC_X_1_6)
  + (rA_5_7 * rMPC_X_1_7)
  + (rA_5_8 * rMPC_X_1_8)
  + (rB_5_1 * rMPC_U_1_1)
  + (rB_5_2 * rMPC_U_1_2)
  + (rB_5_3 * rMPC_U_1_3)
  + (rB_5_4 * rMPC_U_1_4);
rMPC_X_2_6 :=
    (rA_6_1 * rMPC_X_1_1)
  + (rA_6_2 * rMPC_X_1_2)
  + (rA_6_3 * rMPC_X_1_3)
  + (rA_6_4 * rMPC_X_1_4)
  + (rA_6_5 * rMPC_X_1_5)
  + (rA_6_6 * rMPC_X_1_6)
  + (rA_6_7 * rMPC_X_1_7)
  + (rA_6_8 * rMPC_X_1_8)
  + (rB_6_1 * rMPC_U_1_1)
  + (rB_6_2 * rMPC_U_1_2)
  + (rB_6_3 * rMPC_U_1_3)
  + (rB_6_4 * rMPC_U_1_4);
rMPC_X_2_7 :=
    (rA_7_1 * rMPC_X_1_1)
  + (rA_7_2 * rMPC_X_1_2)
  + (rA_7_3 * rMPC_X_1_3)
  + (rA_7_4 * rMPC_X_1_4)
  + (rA_7_5 * rMPC_X_1_5)
  + (rA_7_6 * rMPC_X_1_6)
  + (rA_7_7 * rMPC_X_1_7)
  + (rA_7_8 * rMPC_X_1_8)
  + (rB_7_1 * rMPC_U_1_1)
  + (rB_7_2 * rMPC_U_1_2)
  + (rB_7_3 * rMPC_U_1_3)
  + (rB_7_4 * rMPC_U_1_4);
rMPC_X_2_8 :=
    (rA_8_1 * rMPC_X_1_1)
  + (rA_8_2 * rMPC_X_1_2)
  + (rA_8_3 * rMPC_X_1_3)
  + (rA_8_4 * rMPC_X_1_4)
  + (rA_8_5 * rMPC_X_1_5)
  + (rA_8_6 * rMPC_X_1_6)
  + (rA_8_7 * rMPC_X_1_7)
  + (rA_8_8 * rMPC_X_1_8)
  + (rB_8_1 * rMPC_U_1_1)
  + (rB_8_2 * rMPC_U_1_2)
  + (rB_8_3 * rMPC_U_1_3)
  + (rB_8_4 * rMPC_U_1_4);

(* --- Horizon Forward Prediction Step k = 2 -> 3 --- *)
rMPC_X_3_1 :=
    (rA_1_1 * rMPC_X_2_1)
  + (rA_1_2 * rMPC_X_2_2)
  + (rA_1_3 * rMPC_X_2_3)
  + (rA_1_4 * rMPC_X_2_4)
  + (rA_1_5 * rMPC_X_2_5)
  + (rA_1_6 * rMPC_X_2_6)
  + (rA_1_7 * rMPC_X_2_7)
  + (rA_1_8 * rMPC_X_2_8)
  + (rB_1_1 * rMPC_U_2_1)
  + (rB_1_2 * rMPC_U_2_2)
  + (rB_1_3 * rMPC_U_2_3)
  + (rB_1_4 * rMPC_U_2_4);
rMPC_X_3_2 :=
    (rA_2_1 * rMPC_X_2_1)
  + (rA_2_2 * rMPC_X_2_2)
  + (rA_2_3 * rMPC_X_2_3)
  + (rA_2_4 * rMPC_X_2_4)
  + (rA_2_5 * rMPC_X_2_5)
  + (rA_2_6 * rMPC_X_2_6)
  + (rA_2_7 * rMPC_X_2_7)
  + (rA_2_8 * rMPC_X_2_8)
  + (rB_2_1 * rMPC_U_2_1)
  + (rB_2_2 * rMPC_U_2_2)
  + (rB_2_3 * rMPC_U_2_3)
  + (rB_2_4 * rMPC_U_2_4);
rMPC_X_3_3 :=
    (rA_3_1 * rMPC_X_2_1)
  + (rA_3_2 * rMPC_X_2_2)
  + (rA_3_3 * rMPC_X_2_3)
  + (rA_3_4 * rMPC_X_2_4)
  + (rA_3_5 * rMPC_X_2_5)
  + (rA_3_6 * rMPC_X_2_6)
  + (rA_3_7 * rMPC_X_2_7)
  + (rA_3_8 * rMPC_X_2_8)
  + (rB_3_1 * rMPC_U_2_1)
  + (rB_3_2 * rMPC_U_2_2)
  + (rB_3_3 * rMPC_U_2_3)
  + (rB_3_4 * rMPC_U_2_4);
rMPC_X_3_4 :=
    (rA_4_1 * rMPC_X_2_1)
  + (rA_4_2 * rMPC_X_2_2)
  + (rA_4_3 * rMPC_X_2_3)
  + (rA_4_4 * rMPC_X_2_4)
  + (rA_4_5 * rMPC_X_2_5)
  + (rA_4_6 * rMPC_X_2_6)
  + (rA_4_7 * rMPC_X_2_7)
  + (rA_4_8 * rMPC_X_2_8)
  + (rB_4_1 * rMPC_U_2_1)
  + (rB_4_2 * rMPC_U_2_2)
  + (rB_4_3 * rMPC_U_2_3)
  + (rB_4_4 * rMPC_U_2_4);
rMPC_X_3_5 :=
    (rA_5_1 * rMPC_X_2_1)
  + (rA_5_2 * rMPC_X_2_2)
  + (rA_5_3 * rMPC_X_2_3)
  + (rA_5_4 * rMPC_X_2_4)
  + (rA_5_5 * rMPC_X_2_5)
  + (rA_5_6 * rMPC_X_2_6)
  + (rA_5_7 * rMPC_X_2_7)
  + (rA_5_8 * rMPC_X_2_8)
  + (rB_5_1 * rMPC_U_2_1)
  + (rB_5_2 * rMPC_U_2_2)
  + (rB_5_3 * rMPC_U_2_3)
  + (rB_5_4 * rMPC_U_2_4);
rMPC_X_3_6 :=
    (rA_6_1 * rMPC_X_2_1)
  + (rA_6_2 * rMPC_X_2_2)
  + (rA_6_3 * rMPC_X_2_3)
  + (rA_6_4 * rMPC_X_2_4)
  + (rA_6_5 * rMPC_X_2_5)
  + (rA_6_6 * rMPC_X_2_6)
  + (rA_6_7 * rMPC_X_2_7)
  + (rA_6_8 * rMPC_X_2_8)
  + (rB_6_1 * rMPC_U_2_1)
  + (rB_6_2 * rMPC_U_2_2)
  + (rB_6_3 * rMPC_U_2_3)
  + (rB_6_4 * rMPC_U_2_4);
rMPC_X_3_7 :=
    (rA_7_1 * rMPC_X_2_1)
  + (rA_7_2 * rMPC_X_2_2)
  + (rA_7_3 * rMPC_X_2_3)
  + (rA_7_4 * rMPC_X_2_4)
  + (rA_7_5 * rMPC_X_2_5)
  + (rA_7_6 * rMPC_X_2_6)
  + (rA_7_7 * rMPC_X_2_7)
  + (rA_7_8 * rMPC_X_2_8)
  + (rB_7_1 * rMPC_U_2_1)
  + (rB_7_2 * rMPC_U_2_2)
  + (rB_7_3 * rMPC_U_2_3)
  + (rB_7_4 * rMPC_U_2_4);
rMPC_X_3_8 :=
    (rA_8_1 * rMPC_X_2_1)
  + (rA_8_2 * rMPC_X_2_2)
  + (rA_8_3 * rMPC_X_2_3)
  + (rA_8_4 * rMPC_X_2_4)
  + (rA_8_5 * rMPC_X_2_5)
  + (rA_8_6 * rMPC_X_2_6)
  + (rA_8_7 * rMPC_X_2_7)
  + (rA_8_8 * rMPC_X_2_8)
  + (rB_8_1 * rMPC_U_2_1)
  + (rB_8_2 * rMPC_U_2_2)
  + (rB_8_3 * rMPC_U_2_3)
  + (rB_8_4 * rMPC_U_2_4);

(* --- Horizon Forward Prediction Step k = 3 -> 4 --- *)
rMPC_X_4_1 :=
    (rA_1_1 * rMPC_X_3_1)
  + (rA_1_2 * rMPC_X_3_2)
  + (rA_1_3 * rMPC_X_3_3)
  + (rA_1_4 * rMPC_X_3_4)
  + (rA_1_5 * rMPC_X_3_5)
  + (rA_1_6 * rMPC_X_3_6)
  + (rA_1_7 * rMPC_X_3_7)
  + (rA_1_8 * rMPC_X_3_8)
  + (rB_1_1 * rMPC_U_3_1)
  + (rB_1_2 * rMPC_U_3_2)
  + (rB_1_3 * rMPC_U_3_3)
  + (rB_1_4 * rMPC_U_3_4);
rMPC_X_4_2 :=
    (rA_2_1 * rMPC_X_3_1)
  + (rA_2_2 * rMPC_X_3_2)
  + (rA_2_3 * rMPC_X_3_3)
  + (rA_2_4 * rMPC_X_3_4)
  + (rA_2_5 * rMPC_X_3_5)
  + (rA_2_6 * rMPC_X_3_6)
  + (rA_2_7 * rMPC_X_3_7)
  + (rA_2_8 * rMPC_X_3_8)
  + (rB_2_1 * rMPC_U_3_1)
  + (rB_2_2 * rMPC_U_3_2)
  + (rB_2_3 * rMPC_U_3_3)
  + (rB_2_4 * rMPC_U_3_4);
rMPC_X_4_3 :=
    (rA_3_1 * rMPC_X_3_1)
  + (rA_3_2 * rMPC_X_3_2)
  + (rA_3_3 * rMPC_X_3_3)
  + (rA_3_4 * rMPC_X_3_4)
  + (rA_3_5 * rMPC_X_3_5)
  + (rA_3_6 * rMPC_X_3_6)
  + (rA_3_7 * rMPC_X_3_7)
  + (rA_3_8 * rMPC_X_3_8)
  + (rB_3_1 * rMPC_U_3_1)
  + (rB_3_2 * rMPC_U_3_2)
  + (rB_3_3 * rMPC_U_3_3)
  + (rB_3_4 * rMPC_U_3_4);
rMPC_X_4_4 :=
    (rA_4_1 * rMPC_X_3_1)
  + (rA_4_2 * rMPC_X_3_2)
  + (rA_4_3 * rMPC_X_3_3)
  + (rA_4_4 * rMPC_X_3_4)
  + (rA_4_5 * rMPC_X_3_5)
  + (rA_4_6 * rMPC_X_3_6)
  + (rA_4_7 * rMPC_X_3_7)
  + (rA_4_8 * rMPC_X_3_8)
  + (rB_4_1 * rMPC_U_3_1)
  + (rB_4_2 * rMPC_U_3_2)
  + (rB_4_3 * rMPC_U_3_3)
  + (rB_4_4 * rMPC_U_3_4);
rMPC_X_4_5 :=
    (rA_5_1 * rMPC_X_3_1)
  + (rA_5_2 * rMPC_X_3_2)
  + (rA_5_3 * rMPC_X_3_3)
  + (rA_5_4 * rMPC_X_3_4)
  + (rA_5_5 * rMPC_X_3_5)
  + (rA_5_6 * rMPC_X_3_6)
  + (rA_5_7 * rMPC_X_3_7)
  + (rA_5_8 * rMPC_X_3_8)
  + (rB_5_1 * rMPC_U_3_1)
  + (rB_5_2 * rMPC_U_3_2)
  + (rB_5_3 * rMPC_U_3_3)
  + (rB_5_4 * rMPC_U_3_4);
rMPC_X_4_6 :=
    (rA_6_1 * rMPC_X_3_1)
  + (rA_6_2 * rMPC_X_3_2)
  + (rA_6_3 * rMPC_X_3_3)
  + (rA_6_4 * rMPC_X_3_4)
  + (rA_6_5 * rMPC_X_3_5)
  + (rA_6_6 * rMPC_X_3_6)
  + (rA_6_7 * rMPC_X_3_7)
  + (rA_6_8 * rMPC_X_3_8)
  + (rB_6_1 * rMPC_U_3_1)
  + (rB_6_2 * rMPC_U_3_2)
  + (rB_6_3 * rMPC_U_3_3)
  + (rB_6_4 * rMPC_U_3_4);
rMPC_X_4_7 :=
    (rA_7_1 * rMPC_X_3_1)
  + (rA_7_2 * rMPC_X_3_2)
  + (rA_7_3 * rMPC_X_3_3)
  + (rA_7_4 * rMPC_X_3_4)
  + (rA_7_5 * rMPC_X_3_5)
  + (rA_7_6 * rMPC_X_3_6)
  + (rA_7_7 * rMPC_X_3_7)
  + (rA_7_8 * rMPC_X_3_8)
  + (rB_7_1 * rMPC_U_3_1)
  + (rB_7_2 * rMPC_U_3_2)
  + (rB_7_3 * rMPC_U_3_3)
  + (rB_7_4 * rMPC_U_3_4);
rMPC_X_4_8 :=
    (rA_8_1 * rMPC_X_3_1)
  + (rA_8_2 * rMPC_X_3_2)
  + (rA_8_3 * rMPC_X_3_3)
  + (rA_8_4 * rMPC_X_3_4)
  + (rA_8_5 * rMPC_X_3_5)
  + (rA_8_6 * rMPC_X_3_6)
  + (rA_8_7 * rMPC_X_3_7)
  + (rA_8_8 * rMPC_X_3_8)
  + (rB_8_1 * rMPC_U_3_1)
  + (rB_8_2 * rMPC_U_3_2)
  + (rB_8_3 * rMPC_U_3_3)
  + (rB_8_4 * rMPC_U_3_4);

(* --- Horizon Forward Prediction Step k = 4 -> 5 --- *)
rMPC_X_5_1 :=
    (rA_1_1 * rMPC_X_4_1)
  + (rA_1_2 * rMPC_X_4_2)
  + (rA_1_3 * rMPC_X_4_3)
  + (rA_1_4 * rMPC_X_4_4)
  + (rA_1_5 * rMPC_X_4_5)
  + (rA_1_6 * rMPC_X_4_6)
  + (rA_1_7 * rMPC_X_4_7)
  + (rA_1_8 * rMPC_X_4_8)
  + (rB_1_1 * rMPC_U_4_1)
  + (rB_1_2 * rMPC_U_4_2)
  + (rB_1_3 * rMPC_U_4_3)
  + (rB_1_4 * rMPC_U_4_4);
rMPC_X_5_2 :=
    (rA_2_1 * rMPC_X_4_1)
  + (rA_2_2 * rMPC_X_4_2)
  + (rA_2_3 * rMPC_X_4_3)
  + (rA_2_4 * rMPC_X_4_4)
  + (rA_2_5 * rMPC_X_4_5)
  + (rA_2_6 * rMPC_X_4_6)
  + (rA_2_7 * rMPC_X_4_7)
  + (rA_2_8 * rMPC_X_4_8)
  + (rB_2_1 * rMPC_U_4_1)
  + (rB_2_2 * rMPC_U_4_2)
  + (rB_2_3 * rMPC_U_4_3)
  + (rB_2_4 * rMPC_U_4_4);
rMPC_X_5_3 :=
    (rA_3_1 * rMPC_X_4_1)
  + (rA_3_2 * rMPC_X_4_2)
  + (rA_3_3 * rMPC_X_4_3)
  + (rA_3_4 * rMPC_X_4_4)
  + (rA_3_5 * rMPC_X_4_5)
  + (rA_3_6 * rMPC_X_4_6)
  + (rA_3_7 * rMPC_X_4_7)
  + (rA_3_8 * rMPC_X_4_8)
  + (rB_3_1 * rMPC_U_4_1)
  + (rB_3_2 * rMPC_U_4_2)
  + (rB_3_3 * rMPC_U_4_3)
  + (rB_3_4 * rMPC_U_4_4);
rMPC_X_5_4 :=
    (rA_4_1 * rMPC_X_4_1)
  + (rA_4_2 * rMPC_X_4_2)
  + (rA_4_3 * rMPC_X_4_3)
  + (rA_4_4 * rMPC_X_4_4)
  + (rA_4_5 * rMPC_X_4_5)
  + (rA_4_6 * rMPC_X_4_6)
  + (rA_4_7 * rMPC_X_4_7)
  + (rA_4_8 * rMPC_X_4_8)
  + (rB_4_1 * rMPC_U_4_1)
  + (rB_4_2 * rMPC_U_4_2)
  + (rB_4_3 * rMPC_U_4_3)
  + (rB_4_4 * rMPC_U_4_4);
rMPC_X_5_5 :=
    (rA_5_1 * rMPC_X_4_1)
  + (rA_5_2 * rMPC_X_4_2)
  + (rA_5_3 * rMPC_X_4_3)
  + (rA_5_4 * rMPC_X_4_4)
  + (rA_5_5 * rMPC_X_4_5)
  + (rA_5_6 * rMPC_X_4_6)
  + (rA_5_7 * rMPC_X_4_7)
  + (rA_5_8 * rMPC_X_4_8)
  + (rB_5_1 * rMPC_U_4_1)
  + (rB_5_2 * rMPC_U_4_2)
  + (rB_5_3 * rMPC_U_4_3)
  + (rB_5_4 * rMPC_U_4_4);
rMPC_X_5_6 :=
    (rA_6_1 * rMPC_X_4_1)
  + (rA_6_2 * rMPC_X_4_2)
  + (rA_6_3 * rMPC_X_4_3)
  + (rA_6_4 * rMPC_X_4_4)
  + (rA_6_5 * rMPC_X_4_5)
  + (rA_6_6 * rMPC_X_4_6)
  + (rA_6_7 * rMPC_X_4_7)
  + (rA_6_8 * rMPC_X_4_8)
  + (rB_6_1 * rMPC_U_4_1)
  + (rB_6_2 * rMPC_U_4_2)
  + (rB_6_3 * rMPC_U_4_3)
  + (rB_6_4 * rMPC_U_4_4);
rMPC_X_5_7 :=
    (rA_7_1 * rMPC_X_4_1)
  + (rA_7_2 * rMPC_X_4_2)
  + (rA_7_3 * rMPC_X_4_3)
  + (rA_7_4 * rMPC_X_4_4)
  + (rA_7_5 * rMPC_X_4_5)
  + (rA_7_6 * rMPC_X_4_6)
  + (rA_7_7 * rMPC_X_4_7)
  + (rA_7_8 * rMPC_X_4_8)
  + (rB_7_1 * rMPC_U_4_1)
  + (rB_7_2 * rMPC_U_4_2)
  + (rB_7_3 * rMPC_U_4_3)
  + (rB_7_4 * rMPC_U_4_4);
rMPC_X_5_8 :=
    (rA_8_1 * rMPC_X_4_1)
  + (rA_8_2 * rMPC_X_4_2)
  + (rA_8_3 * rMPC_X_4_3)
  + (rA_8_4 * rMPC_X_4_4)
  + (rA_8_5 * rMPC_X_4_5)
  + (rA_8_6 * rMPC_X_4_6)
  + (rA_8_7 * rMPC_X_4_7)
  + (rA_8_8 * rMPC_X_4_8)
  + (rB_8_1 * rMPC_U_4_1)
  + (rB_8_2 * rMPC_U_4_2)
  + (rB_8_3 * rMPC_U_4_3)
  + (rB_8_4 * rMPC_U_4_4);

(* --- Horizon Forward Prediction Step k = 5 -> 6 --- *)
rMPC_X_6_1 :=
    (rA_1_1 * rMPC_X_5_1)
  + (rA_1_2 * rMPC_X_5_2)
  + (rA_1_3 * rMPC_X_5_3)
  + (rA_1_4 * rMPC_X_5_4)
  + (rA_1_5 * rMPC_X_5_5)
  + (rA_1_6 * rMPC_X_5_6)
  + (rA_1_7 * rMPC_X_5_7)
  + (rA_1_8 * rMPC_X_5_8)
  + (rB_1_1 * rMPC_U_5_1)
  + (rB_1_2 * rMPC_U_5_2)
  + (rB_1_3 * rMPC_U_5_3)
  + (rB_1_4 * rMPC_U_5_4);
rMPC_X_6_2 :=
    (rA_2_1 * rMPC_X_5_1)
  + (rA_2_2 * rMPC_X_5_2)
  + (rA_2_3 * rMPC_X_5_3)
  + (rA_2_4 * rMPC_X_5_4)
  + (rA_2_5 * rMPC_X_5_5)
  + (rA_2_6 * rMPC_X_5_6)
  + (rA_2_7 * rMPC_X_5_7)
  + (rA_2_8 * rMPC_X_5_8)
  + (rB_2_1 * rMPC_U_5_1)
  + (rB_2_2 * rMPC_U_5_2)
  + (rB_2_3 * rMPC_U_5_3)
  + (rB_2_4 * rMPC_U_5_4);
rMPC_X_6_3 :=
    (rA_3_1 * rMPC_X_5_1)
  + (rA_3_2 * rMPC_X_5_2)
  + (rA_3_3 * rMPC_X_5_3)
  + (rA_3_4 * rMPC_X_5_4)
  + (rA_3_5 * rMPC_X_5_5)
  + (rA_3_6 * rMPC_X_5_6)
  + (rA_3_7 * rMPC_X_5_7)
  + (rA_3_8 * rMPC_X_5_8)
  + (rB_3_1 * rMPC_U_5_1)
  + (rB_3_2 * rMPC_U_5_2)
  + (rB_3_3 * rMPC_U_5_3)
  + (rB_3_4 * rMPC_U_5_4);
rMPC_X_6_4 :=
    (rA_4_1 * rMPC_X_5_1)
  + (rA_4_2 * rMPC_X_5_2)
  + (rA_4_3 * rMPC_X_5_3)
  + (rA_4_4 * rMPC_X_5_4)
  + (rA_4_5 * rMPC_X_5_5)
  + (rA_4_6 * rMPC_X_5_6)
  + (rA_4_7 * rMPC_X_5_7)
  + (rA_4_8 * rMPC_X_5_8)
  + (rB_4_1 * rMPC_U_5_1)
  + (rB_4_2 * rMPC_U_5_2)
  + (rB_4_3 * rMPC_U_5_3)
  + (rB_4_4 * rMPC_U_5_4);
rMPC_X_6_5 :=
    (rA_5_1 * rMPC_X_5_1)
  + (rA_5_2 * rMPC_X_5_2)
  + (rA_5_3 * rMPC_X_5_3)
  + (rA_5_4 * rMPC_X_5_4)
  + (rA_5_5 * rMPC_X_5_5)
  + (rA_5_6 * rMPC_X_5_6)
  + (rA_5_7 * rMPC_X_5_7)
  + (rA_5_8 * rMPC_X_5_8)
  + (rB_5_1 * rMPC_U_5_1)
  + (rB_5_2 * rMPC_U_5_2)
  + (rB_5_3 * rMPC_U_5_3)
  + (rB_5_4 * rMPC_U_5_4);
rMPC_X_6_6 :=
    (rA_6_1 * rMPC_X_5_1)
  + (rA_6_2 * rMPC_X_5_2)
  + (rA_6_3 * rMPC_X_5_3)
  + (rA_6_4 * rMPC_X_5_4)
  + (rA_6_5 * rMPC_X_5_5)
  + (rA_6_6 * rMPC_X_5_6)
  + (rA_6_7 * rMPC_X_5_7)
  + (rA_6_8 * rMPC_X_5_8)
  + (rB_6_1 * rMPC_U_5_1)
  + (rB_6_2 * rMPC_U_5_2)
  + (rB_6_3 * rMPC_U_5_3)
  + (rB_6_4 * rMPC_U_5_4);
rMPC_X_6_7 :=
    (rA_7_1 * rMPC_X_5_1)
  + (rA_7_2 * rMPC_X_5_2)
  + (rA_7_3 * rMPC_X_5_3)
  + (rA_7_4 * rMPC_X_5_4)
  + (rA_7_5 * rMPC_X_5_5)
  + (rA_7_6 * rMPC_X_5_6)
  + (rA_7_7 * rMPC_X_5_7)
  + (rA_7_8 * rMPC_X_5_8)
  + (rB_7_1 * rMPC_U_5_1)
  + (rB_7_2 * rMPC_U_5_2)
  + (rB_7_3 * rMPC_U_5_3)
  + (rB_7_4 * rMPC_U_5_4);
rMPC_X_6_8 :=
    (rA_8_1 * rMPC_X_5_1)
  + (rA_8_2 * rMPC_X_5_2)
  + (rA_8_3 * rMPC_X_5_3)
  + (rA_8_4 * rMPC_X_5_4)
  + (rA_8_5 * rMPC_X_5_5)
  + (rA_8_6 * rMPC_X_5_6)
  + (rA_8_7 * rMPC_X_5_7)
  + (rA_8_8 * rMPC_X_5_8)
  + (rB_8_1 * rMPC_U_5_1)
  + (rB_8_2 * rMPC_U_5_2)
  + (rB_8_3 * rMPC_U_5_3)
  + (rB_8_4 * rMPC_U_5_4);

(* --- Horizon Forward Prediction Step k = 6 -> 7 --- *)
rMPC_X_7_1 :=
    (rA_1_1 * rMPC_X_6_1)
  + (rA_1_2 * rMPC_X_6_2)
  + (rA_1_3 * rMPC_X_6_3)
  + (rA_1_4 * rMPC_X_6_4)
  + (rA_1_5 * rMPC_X_6_5)
  + (rA_1_6 * rMPC_X_6_6)
  + (rA_1_7 * rMPC_X_6_7)
  + (rA_1_8 * rMPC_X_6_8)
  + (rB_1_1 * rMPC_U_6_1)
  + (rB_1_2 * rMPC_U_6_2)
  + (rB_1_3 * rMPC_U_6_3)
  + (rB_1_4 * rMPC_U_6_4);
rMPC_X_7_2 :=
    (rA_2_1 * rMPC_X_6_1)
  + (rA_2_2 * rMPC_X_6_2)
  + (rA_2_3 * rMPC_X_6_3)
  + (rA_2_4 * rMPC_X_6_4)
  + (rA_2_5 * rMPC_X_6_5)
  + (rA_2_6 * rMPC_X_6_6)
  + (rA_2_7 * rMPC_X_6_7)
  + (rA_2_8 * rMPC_X_6_8)
  + (rB_2_1 * rMPC_U_6_1)
  + (rB_2_2 * rMPC_U_6_2)
  + (rB_2_3 * rMPC_U_6_3)
  + (rB_2_4 * rMPC_U_6_4);
rMPC_X_7_3 :=
    (rA_3_1 * rMPC_X_6_1)
  + (rA_3_2 * rMPC_X_6_2)
  + (rA_3_3 * rMPC_X_6_3)
  + (rA_3_4 * rMPC_X_6_4)
  + (rA_3_5 * rMPC_X_6_5)
  + (rA_3_6 * rMPC_X_6_6)
  + (rA_3_7 * rMPC_X_6_7)
  + (rA_3_8 * rMPC_X_6_8)
  + (rB_3_1 * rMPC_U_6_1)
  + (rB_3_2 * rMPC_U_6_2)
  + (rB_3_3 * rMPC_U_6_3)
  + (rB_3_4 * rMPC_U_6_4);
rMPC_X_7_4 :=
    (rA_4_1 * rMPC_X_6_1)
  + (rA_4_2 * rMPC_X_6_2)
  + (rA_4_3 * rMPC_X_6_3)
  + (rA_4_4 * rMPC_X_6_4)
  + (rA_4_5 * rMPC_X_6_5)
  + (rA_4_6 * rMPC_X_6_6)
  + (rA_4_7 * rMPC_X_6_7)
  + (rA_4_8 * rMPC_X_6_8)
  + (rB_4_1 * rMPC_U_6_1)
  + (rB_4_2 * rMPC_U_6_2)
  + (rB_4_3 * rMPC_U_6_3)
  + (rB_4_4 * rMPC_U_6_4);
rMPC_X_7_5 :=
    (rA_5_1 * rMPC_X_6_1)
  + (rA_5_2 * rMPC_X_6_2)
  + (rA_5_3 * rMPC_X_6_3)
  + (rA_5_4 * rMPC_X_6_4)
  + (rA_5_5 * rMPC_X_6_5)
  + (rA_5_6 * rMPC_X_6_6)
  + (rA_5_7 * rMPC_X_6_7)
  + (rA_5_8 * rMPC_X_6_8)
  + (rB_5_1 * rMPC_U_6_1)
  + (rB_5_2 * rMPC_U_6_2)
  + (rB_5_3 * rMPC_U_6_3)
  + (rB_5_4 * rMPC_U_6_4);
rMPC_X_7_6 :=
    (rA_6_1 * rMPC_X_6_1)
  + (rA_6_2 * rMPC_X_6_2)
  + (rA_6_3 * rMPC_X_6_3)
  + (rA_6_4 * rMPC_X_6_4)
  + (rA_6_5 * rMPC_X_6_5)
  + (rA_6_6 * rMPC_X_6_6)
  + (rA_6_7 * rMPC_X_6_7)
  + (rA_6_8 * rMPC_X_6_8)
  + (rB_6_1 * rMPC_U_6_1)
  + (rB_6_2 * rMPC_U_6_2)
  + (rB_6_3 * rMPC_U_6_3)
  + (rB_6_4 * rMPC_U_6_4);
rMPC_X_7_7 :=
    (rA_7_1 * rMPC_X_6_1)
  + (rA_7_2 * rMPC_X_6_2)
  + (rA_7_3 * rMPC_X_6_3)
  + (rA_7_4 * rMPC_X_6_4)
  + (rA_7_5 * rMPC_X_6_5)
  + (rA_7_6 * rMPC_X_6_6)
  + (rA_7_7 * rMPC_X_6_7)
  + (rA_7_8 * rMPC_X_6_8)
  + (rB_7_1 * rMPC_U_6_1)
  + (rB_7_2 * rMPC_U_6_2)
  + (rB_7_3 * rMPC_U_6_3)
  + (rB_7_4 * rMPC_U_6_4);
rMPC_X_7_8 :=
    (rA_8_1 * rMPC_X_6_1)
  + (rA_8_2 * rMPC_X_6_2)
  + (rA_8_3 * rMPC_X_6_3)
  + (rA_8_4 * rMPC_X_6_4)
  + (rA_8_5 * rMPC_X_6_5)
  + (rA_8_6 * rMPC_X_6_6)
  + (rA_8_7 * rMPC_X_6_7)
  + (rA_8_8 * rMPC_X_6_8)
  + (rB_8_1 * rMPC_U_6_1)
  + (rB_8_2 * rMPC_U_6_2)
  + (rB_8_3 * rMPC_U_6_3)
  + (rB_8_4 * rMPC_U_6_4);

(* --- Horizon Forward Prediction Step k = 7 -> 8 --- *)
rMPC_X_8_1 :=
    (rA_1_1 * rMPC_X_7_1)
  + (rA_1_2 * rMPC_X_7_2)
  + (rA_1_3 * rMPC_X_7_3)
  + (rA_1_4 * rMPC_X_7_4)
  + (rA_1_5 * rMPC_X_7_5)
  + (rA_1_6 * rMPC_X_7_6)
  + (rA_1_7 * rMPC_X_7_7)
  + (rA_1_8 * rMPC_X_7_8)
  + (rB_1_1 * rMPC_U_7_1)
  + (rB_1_2 * rMPC_U_7_2)
  + (rB_1_3 * rMPC_U_7_3)
  + (rB_1_4 * rMPC_U_7_4);
rMPC_X_8_2 :=
    (rA_2_1 * rMPC_X_7_1)
  + (rA_2_2 * rMPC_X_7_2)
  + (rA_2_3 * rMPC_X_7_3)
  + (rA_2_4 * rMPC_X_7_4)
  + (rA_2_5 * rMPC_X_7_5)
  + (rA_2_6 * rMPC_X_7_6)
  + (rA_2_7 * rMPC_X_7_7)
  + (rA_2_8 * rMPC_X_7_8)
  + (rB_2_1 * rMPC_U_7_1)
  + (rB_2_2 * rMPC_U_7_2)
  + (rB_2_3 * rMPC_U_7_3)
  + (rB_2_4 * rMPC_U_7_4);
rMPC_X_8_3 :=
    (rA_3_1 * rMPC_X_7_1)
  + (rA_3_2 * rMPC_X_7_2)
  + (rA_3_3 * rMPC_X_7_3)
  + (rA_3_4 * rMPC_X_7_4)
  + (rA_3_5 * rMPC_X_7_5)
  + (rA_3_6 * rMPC_X_7_6)
  + (rA_3_7 * rMPC_X_7_7)
  + (rA_3_8 * rMPC_X_7_8)
  + (rB_3_1 * rMPC_U_7_1)
  + (rB_3_2 * rMPC_U_7_2)
  + (rB_3_3 * rMPC_U_7_3)
  + (rB_3_4 * rMPC_U_7_4);
rMPC_X_8_4 :=
    (rA_4_1 * rMPC_X_7_1)
  + (rA_4_2 * rMPC_X_7_2)
  + (rA_4_3 * rMPC_X_7_3)
  + (rA_4_4 * rMPC_X_7_4)
  + (rA_4_5 * rMPC_X_7_5)
  + (rA_4_6 * rMPC_X_7_6)
  + (rA_4_7 * rMPC_X_7_7)
  + (rA_4_8 * rMPC_X_7_8)
  + (rB_4_1 * rMPC_U_7_1)
  + (rB_4_2 * rMPC_U_7_2)
  + (rB_4_3 * rMPC_U_7_3)
  + (rB_4_4 * rMPC_U_7_4);
rMPC_X_8_5 :=
    (rA_5_1 * rMPC_X_7_1)
  + (rA_5_2 * rMPC_X_7_2)
  + (rA_5_3 * rMPC_X_7_3)
  + (rA_5_4 * rMPC_X_7_4)
  + (rA_5_5 * rMPC_X_7_5)
  + (rA_5_6 * rMPC_X_7_6)
  + (rA_5_7 * rMPC_X_7_7)
  + (rA_5_8 * rMPC_X_7_8)
  + (rB_5_1 * rMPC_U_7_1)
  + (rB_5_2 * rMPC_U_7_2)
  + (rB_5_3 * rMPC_U_7_3)
  + (rB_5_4 * rMPC_U_7_4);
rMPC_X_8_6 :=
    (rA_6_1 * rMPC_X_7_1)
  + (rA_6_2 * rMPC_X_7_2)
  + (rA_6_3 * rMPC_X_7_3)
  + (rA_6_4 * rMPC_X_7_4)
  + (rA_6_5 * rMPC_X_7_5)
  + (rA_6_6 * rMPC_X_7_6)
  + (rA_6_7 * rMPC_X_7_7)
  + (rA_6_8 * rMPC_X_7_8)
  + (rB_6_1 * rMPC_U_7_1)
  + (rB_6_2 * rMPC_U_7_2)
  + (rB_6_3 * rMPC_U_7_3)
  + (rB_6_4 * rMPC_U_7_4);
rMPC_X_8_7 :=
    (rA_7_1 * rMPC_X_7_1)
  + (rA_7_2 * rMPC_X_7_2)
  + (rA_7_3 * rMPC_X_7_3)
  + (rA_7_4 * rMPC_X_7_4)
  + (rA_7_5 * rMPC_X_7_5)
  + (rA_7_6 * rMPC_X_7_6)
  + (rA_7_7 * rMPC_X_7_7)
  + (rA_7_8 * rMPC_X_7_8)
  + (rB_7_1 * rMPC_U_7_1)
  + (rB_7_2 * rMPC_U_7_2)
  + (rB_7_3 * rMPC_U_7_3)
  + (rB_7_4 * rMPC_U_7_4);
rMPC_X_8_8 :=
    (rA_8_1 * rMPC_X_7_1)
  + (rA_8_2 * rMPC_X_7_2)
  + (rA_8_3 * rMPC_X_7_3)
  + (rA_8_4 * rMPC_X_7_4)
  + (rA_8_5 * rMPC_X_7_5)
  + (rA_8_6 * rMPC_X_7_6)
  + (rA_8_7 * rMPC_X_7_7)
  + (rA_8_8 * rMPC_X_7_8)
  + (rB_8_1 * rMPC_U_7_1)
  + (rB_8_2 * rMPC_U_7_2)
  + (rB_8_3 * rMPC_U_7_3)
  + (rB_8_4 * rMPC_U_7_4);

(* Step 4.1.2: Quadratic Cost Function Evaluation (Iteration 1) *)
rMPC_StateCost := 0.0;
rMPC_InputCost := 0.0;
(* Step 0 Stage Tracking Cost *)
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_1 * (rMPC_X_0_1 - rMPC_X_Ref_0_1) * (rMPC_X_0_1 - rMPC_X_Ref_0_1));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_2 * (rMPC_X_0_2 - rMPC_X_Ref_0_2) * (rMPC_X_0_2 - rMPC_X_Ref_0_2));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_3 * (rMPC_X_0_3 - rMPC_X_Ref_0_3) * (rMPC_X_0_3 - rMPC_X_Ref_0_3));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_4 * (rMPC_X_0_4 - rMPC_X_Ref_0_4) * (rMPC_X_0_4 - rMPC_X_Ref_0_4));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_5 * (rMPC_X_0_5 - rMPC_X_Ref_0_5) * (rMPC_X_0_5 - rMPC_X_Ref_0_5));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_6 * (rMPC_X_0_6 - rMPC_X_Ref_0_6) * (rMPC_X_0_6 - rMPC_X_Ref_0_6));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_7 * (rMPC_X_0_7 - rMPC_X_Ref_0_7) * (rMPC_X_0_7 - rMPC_X_Ref_0_7));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_8 * (rMPC_X_0_8 - rMPC_X_Ref_0_8) * (rMPC_X_0_8 - rMPC_X_Ref_0_8));
(* Step 0 Actuator Effort Cost *)
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_1 * rMPC_U_0_1 * rMPC_U_0_1);
rMPC_DeltaU_0_1 := rMPC_U_0_1 - rU_Prev_1;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_0_1 * rMPC_DeltaU_0_1);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_2 * rMPC_U_0_2 * rMPC_U_0_2);
rMPC_DeltaU_0_2 := rMPC_U_0_2 - rU_Prev_2;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_0_2 * rMPC_DeltaU_0_2);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_3 * rMPC_U_0_3 * rMPC_U_0_3);
rMPC_DeltaU_0_3 := rMPC_U_0_3 - rU_Prev_3;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_0_3 * rMPC_DeltaU_0_3);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_4 * rMPC_U_0_4 * rMPC_U_0_4);
rMPC_DeltaU_0_4 := rMPC_U_0_4 - rU_Prev_4;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_0_4 * rMPC_DeltaU_0_4);

(* Step 1 Stage Tracking Cost *)
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_1 * (rMPC_X_1_1 - rMPC_X_Ref_1_1) * (rMPC_X_1_1 - rMPC_X_Ref_1_1));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_2 * (rMPC_X_1_2 - rMPC_X_Ref_1_2) * (rMPC_X_1_2 - rMPC_X_Ref_1_2));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_3 * (rMPC_X_1_3 - rMPC_X_Ref_1_3) * (rMPC_X_1_3 - rMPC_X_Ref_1_3));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_4 * (rMPC_X_1_4 - rMPC_X_Ref_1_4) * (rMPC_X_1_4 - rMPC_X_Ref_1_4));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_5 * (rMPC_X_1_5 - rMPC_X_Ref_1_5) * (rMPC_X_1_5 - rMPC_X_Ref_1_5));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_6 * (rMPC_X_1_6 - rMPC_X_Ref_1_6) * (rMPC_X_1_6 - rMPC_X_Ref_1_6));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_7 * (rMPC_X_1_7 - rMPC_X_Ref_1_7) * (rMPC_X_1_7 - rMPC_X_Ref_1_7));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_8 * (rMPC_X_1_8 - rMPC_X_Ref_1_8) * (rMPC_X_1_8 - rMPC_X_Ref_1_8));
(* Step 1 Actuator Effort Cost *)
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_1 * rMPC_U_1_1 * rMPC_U_1_1);
rMPC_DeltaU_1_1 := rMPC_U_1_1 - rMPC_U_0_1;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_1_1 * rMPC_DeltaU_1_1);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_2 * rMPC_U_1_2 * rMPC_U_1_2);
rMPC_DeltaU_1_2 := rMPC_U_1_2 - rMPC_U_0_2;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_1_2 * rMPC_DeltaU_1_2);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_3 * rMPC_U_1_3 * rMPC_U_1_3);
rMPC_DeltaU_1_3 := rMPC_U_1_3 - rMPC_U_0_3;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_1_3 * rMPC_DeltaU_1_3);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_4 * rMPC_U_1_4 * rMPC_U_1_4);
rMPC_DeltaU_1_4 := rMPC_U_1_4 - rMPC_U_0_4;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_1_4 * rMPC_DeltaU_1_4);

(* Step 2 Stage Tracking Cost *)
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_1 * (rMPC_X_2_1 - rMPC_X_Ref_2_1) * (rMPC_X_2_1 - rMPC_X_Ref_2_1));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_2 * (rMPC_X_2_2 - rMPC_X_Ref_2_2) * (rMPC_X_2_2 - rMPC_X_Ref_2_2));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_3 * (rMPC_X_2_3 - rMPC_X_Ref_2_3) * (rMPC_X_2_3 - rMPC_X_Ref_2_3));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_4 * (rMPC_X_2_4 - rMPC_X_Ref_2_4) * (rMPC_X_2_4 - rMPC_X_Ref_2_4));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_5 * (rMPC_X_2_5 - rMPC_X_Ref_2_5) * (rMPC_X_2_5 - rMPC_X_Ref_2_5));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_6 * (rMPC_X_2_6 - rMPC_X_Ref_2_6) * (rMPC_X_2_6 - rMPC_X_Ref_2_6));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_7 * (rMPC_X_2_7 - rMPC_X_Ref_2_7) * (rMPC_X_2_7 - rMPC_X_Ref_2_7));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_8 * (rMPC_X_2_8 - rMPC_X_Ref_2_8) * (rMPC_X_2_8 - rMPC_X_Ref_2_8));
(* Step 2 Actuator Effort Cost *)
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_1 * rMPC_U_2_1 * rMPC_U_2_1);
rMPC_DeltaU_2_1 := rMPC_U_2_1 - rMPC_U_1_1;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_2_1 * rMPC_DeltaU_2_1);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_2 * rMPC_U_2_2 * rMPC_U_2_2);
rMPC_DeltaU_2_2 := rMPC_U_2_2 - rMPC_U_1_2;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_2_2 * rMPC_DeltaU_2_2);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_3 * rMPC_U_2_3 * rMPC_U_2_3);
rMPC_DeltaU_2_3 := rMPC_U_2_3 - rMPC_U_1_3;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_2_3 * rMPC_DeltaU_2_3);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_4 * rMPC_U_2_4 * rMPC_U_2_4);
rMPC_DeltaU_2_4 := rMPC_U_2_4 - rMPC_U_1_4;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_2_4 * rMPC_DeltaU_2_4);

(* Step 3 Stage Tracking Cost *)
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_1 * (rMPC_X_3_1 - rMPC_X_Ref_3_1) * (rMPC_X_3_1 - rMPC_X_Ref_3_1));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_2 * (rMPC_X_3_2 - rMPC_X_Ref_3_2) * (rMPC_X_3_2 - rMPC_X_Ref_3_2));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_3 * (rMPC_X_3_3 - rMPC_X_Ref_3_3) * (rMPC_X_3_3 - rMPC_X_Ref_3_3));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_4 * (rMPC_X_3_4 - rMPC_X_Ref_3_4) * (rMPC_X_3_4 - rMPC_X_Ref_3_4));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_5 * (rMPC_X_3_5 - rMPC_X_Ref_3_5) * (rMPC_X_3_5 - rMPC_X_Ref_3_5));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_6 * (rMPC_X_3_6 - rMPC_X_Ref_3_6) * (rMPC_X_3_6 - rMPC_X_Ref_3_6));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_7 * (rMPC_X_3_7 - rMPC_X_Ref_3_7) * (rMPC_X_3_7 - rMPC_X_Ref_3_7));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_8 * (rMPC_X_3_8 - rMPC_X_Ref_3_8) * (rMPC_X_3_8 - rMPC_X_Ref_3_8));
(* Step 3 Actuator Effort Cost *)
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_1 * rMPC_U_3_1 * rMPC_U_3_1);
rMPC_DeltaU_3_1 := rMPC_U_3_1 - rMPC_U_2_1;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_3_1 * rMPC_DeltaU_3_1);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_2 * rMPC_U_3_2 * rMPC_U_3_2);
rMPC_DeltaU_3_2 := rMPC_U_3_2 - rMPC_U_2_2;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_3_2 * rMPC_DeltaU_3_2);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_3 * rMPC_U_3_3 * rMPC_U_3_3);
rMPC_DeltaU_3_3 := rMPC_U_3_3 - rMPC_U_2_3;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_3_3 * rMPC_DeltaU_3_3);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_4 * rMPC_U_3_4 * rMPC_U_3_4);
rMPC_DeltaU_3_4 := rMPC_U_3_4 - rMPC_U_2_4;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_3_4 * rMPC_DeltaU_3_4);

(* Step 4 Stage Tracking Cost *)
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_1 * (rMPC_X_4_1 - rMPC_X_Ref_4_1) * (rMPC_X_4_1 - rMPC_X_Ref_4_1));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_2 * (rMPC_X_4_2 - rMPC_X_Ref_4_2) * (rMPC_X_4_2 - rMPC_X_Ref_4_2));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_3 * (rMPC_X_4_3 - rMPC_X_Ref_4_3) * (rMPC_X_4_3 - rMPC_X_Ref_4_3));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_4 * (rMPC_X_4_4 - rMPC_X_Ref_4_4) * (rMPC_X_4_4 - rMPC_X_Ref_4_4));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_5 * (rMPC_X_4_5 - rMPC_X_Ref_4_5) * (rMPC_X_4_5 - rMPC_X_Ref_4_5));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_6 * (rMPC_X_4_6 - rMPC_X_Ref_4_6) * (rMPC_X_4_6 - rMPC_X_Ref_4_6));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_7 * (rMPC_X_4_7 - rMPC_X_Ref_4_7) * (rMPC_X_4_7 - rMPC_X_Ref_4_7));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_8 * (rMPC_X_4_8 - rMPC_X_Ref_4_8) * (rMPC_X_4_8 - rMPC_X_Ref_4_8));
(* Step 4 Actuator Effort Cost *)
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_1 * rMPC_U_4_1 * rMPC_U_4_1);
rMPC_DeltaU_4_1 := rMPC_U_4_1 - rMPC_U_3_1;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_4_1 * rMPC_DeltaU_4_1);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_2 * rMPC_U_4_2 * rMPC_U_4_2);
rMPC_DeltaU_4_2 := rMPC_U_4_2 - rMPC_U_3_2;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_4_2 * rMPC_DeltaU_4_2);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_3 * rMPC_U_4_3 * rMPC_U_4_3);
rMPC_DeltaU_4_3 := rMPC_U_4_3 - rMPC_U_3_3;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_4_3 * rMPC_DeltaU_4_3);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_4 * rMPC_U_4_4 * rMPC_U_4_4);
rMPC_DeltaU_4_4 := rMPC_U_4_4 - rMPC_U_3_4;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_4_4 * rMPC_DeltaU_4_4);

(* Step 5 Stage Tracking Cost *)
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_1 * (rMPC_X_5_1 - rMPC_X_Ref_5_1) * (rMPC_X_5_1 - rMPC_X_Ref_5_1));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_2 * (rMPC_X_5_2 - rMPC_X_Ref_5_2) * (rMPC_X_5_2 - rMPC_X_Ref_5_2));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_3 * (rMPC_X_5_3 - rMPC_X_Ref_5_3) * (rMPC_X_5_3 - rMPC_X_Ref_5_3));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_4 * (rMPC_X_5_4 - rMPC_X_Ref_5_4) * (rMPC_X_5_4 - rMPC_X_Ref_5_4));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_5 * (rMPC_X_5_5 - rMPC_X_Ref_5_5) * (rMPC_X_5_5 - rMPC_X_Ref_5_5));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_6 * (rMPC_X_5_6 - rMPC_X_Ref_5_6) * (rMPC_X_5_6 - rMPC_X_Ref_5_6));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_7 * (rMPC_X_5_7 - rMPC_X_Ref_5_7) * (rMPC_X_5_7 - rMPC_X_Ref_5_7));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_8 * (rMPC_X_5_8 - rMPC_X_Ref_5_8) * (rMPC_X_5_8 - rMPC_X_Ref_5_8));
(* Step 5 Actuator Effort Cost *)
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_1 * rMPC_U_5_1 * rMPC_U_5_1);
rMPC_DeltaU_5_1 := rMPC_U_5_1 - rMPC_U_4_1;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_5_1 * rMPC_DeltaU_5_1);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_2 * rMPC_U_5_2 * rMPC_U_5_2);
rMPC_DeltaU_5_2 := rMPC_U_5_2 - rMPC_U_4_2;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_5_2 * rMPC_DeltaU_5_2);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_3 * rMPC_U_5_3 * rMPC_U_5_3);
rMPC_DeltaU_5_3 := rMPC_U_5_3 - rMPC_U_4_3;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_5_3 * rMPC_DeltaU_5_3);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_4 * rMPC_U_5_4 * rMPC_U_5_4);
rMPC_DeltaU_5_4 := rMPC_U_5_4 - rMPC_U_4_4;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_5_4 * rMPC_DeltaU_5_4);

(* Step 6 Stage Tracking Cost *)
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_1 * (rMPC_X_6_1 - rMPC_X_Ref_6_1) * (rMPC_X_6_1 - rMPC_X_Ref_6_1));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_2 * (rMPC_X_6_2 - rMPC_X_Ref_6_2) * (rMPC_X_6_2 - rMPC_X_Ref_6_2));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_3 * (rMPC_X_6_3 - rMPC_X_Ref_6_3) * (rMPC_X_6_3 - rMPC_X_Ref_6_3));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_4 * (rMPC_X_6_4 - rMPC_X_Ref_6_4) * (rMPC_X_6_4 - rMPC_X_Ref_6_4));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_5 * (rMPC_X_6_5 - rMPC_X_Ref_6_5) * (rMPC_X_6_5 - rMPC_X_Ref_6_5));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_6 * (rMPC_X_6_6 - rMPC_X_Ref_6_6) * (rMPC_X_6_6 - rMPC_X_Ref_6_6));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_7 * (rMPC_X_6_7 - rMPC_X_Ref_6_7) * (rMPC_X_6_7 - rMPC_X_Ref_6_7));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_8 * (rMPC_X_6_8 - rMPC_X_Ref_6_8) * (rMPC_X_6_8 - rMPC_X_Ref_6_8));
(* Step 6 Actuator Effort Cost *)
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_1 * rMPC_U_6_1 * rMPC_U_6_1);
rMPC_DeltaU_6_1 := rMPC_U_6_1 - rMPC_U_5_1;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_6_1 * rMPC_DeltaU_6_1);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_2 * rMPC_U_6_2 * rMPC_U_6_2);
rMPC_DeltaU_6_2 := rMPC_U_6_2 - rMPC_U_5_2;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_6_2 * rMPC_DeltaU_6_2);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_3 * rMPC_U_6_3 * rMPC_U_6_3);
rMPC_DeltaU_6_3 := rMPC_U_6_3 - rMPC_U_5_3;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_6_3 * rMPC_DeltaU_6_3);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_4 * rMPC_U_6_4 * rMPC_U_6_4);
rMPC_DeltaU_6_4 := rMPC_U_6_4 - rMPC_U_5_4;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_6_4 * rMPC_DeltaU_6_4);

(* Step 7 Stage Tracking Cost *)
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_1 * (rMPC_X_7_1 - rMPC_X_Ref_7_1) * (rMPC_X_7_1 - rMPC_X_Ref_7_1));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_2 * (rMPC_X_7_2 - rMPC_X_Ref_7_2) * (rMPC_X_7_2 - rMPC_X_Ref_7_2));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_3 * (rMPC_X_7_3 - rMPC_X_Ref_7_3) * (rMPC_X_7_3 - rMPC_X_Ref_7_3));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_4 * (rMPC_X_7_4 - rMPC_X_Ref_7_4) * (rMPC_X_7_4 - rMPC_X_Ref_7_4));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_5 * (rMPC_X_7_5 - rMPC_X_Ref_7_5) * (rMPC_X_7_5 - rMPC_X_Ref_7_5));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_6 * (rMPC_X_7_6 - rMPC_X_Ref_7_6) * (rMPC_X_7_6 - rMPC_X_Ref_7_6));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_7 * (rMPC_X_7_7 - rMPC_X_Ref_7_7) * (rMPC_X_7_7 - rMPC_X_Ref_7_7));
rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_8 * (rMPC_X_7_8 - rMPC_X_Ref_7_8) * (rMPC_X_7_8 - rMPC_X_Ref_7_8));
(* Step 7 Actuator Effort Cost *)
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_1 * rMPC_U_7_1 * rMPC_U_7_1);
rMPC_DeltaU_7_1 := rMPC_U_7_1 - rMPC_U_6_1;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_7_1 * rMPC_DeltaU_7_1);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_2 * rMPC_U_7_2 * rMPC_U_7_2);
rMPC_DeltaU_7_2 := rMPC_U_7_2 - rMPC_U_6_2;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_7_2 * rMPC_DeltaU_7_2);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_3 * rMPC_U_7_3 * rMPC_U_7_3);
rMPC_DeltaU_7_3 := rMPC_U_7_3 - rMPC_U_6_3;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_7_3 * rMPC_DeltaU_7_3);
rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_4 * rMPC_U_7_4 * rMPC_U_7_4);
rMPC_DeltaU_7_4 := rMPC_U_7_4 - rMPC_U_6_4;
rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_7_4 * rMPC_DeltaU_7_4);

rMPC_StateCost := rMPC_StateCost + (rMPC_P_Diag_1 * (rMPC_X_8_1 - rMPC_X_Ref_8_1) * (rMPC_X_8_1 - rMPC_X_Ref_8_1));
rMPC_StateCost := rMPC_StateCost + (rMPC_P_Diag_2 * (rMPC_X_8_2 - rMPC_X_Ref_8_2) * (rMPC_X_8_2 - rMPC_X_Ref_8_2));
rMPC_StateCost := rMPC_StateCost + (rMPC_P_Diag_3 * (rMPC_X_8_3 - rMPC_X_Ref_8_3) * (rMPC_X_8_3 - rMPC_X_Ref_8_3));
rMPC_StateCost := rMPC_StateCost + (rMPC_P_Diag_4 * (rMPC_X_8_4 - rMPC_X_Ref_8_4) * (rMPC_X_8_4 - rMPC_X_Ref_8_4));
rMPC_StateCost := rMPC_StateCost + (rMPC_P_Diag_5 * (rMPC_X_8_5 - rMPC_X_Ref_8_5) * (rMPC_X_8_5 - rMPC_X_Ref_8_5));
rMPC_StateCost := rMPC_StateCost + (rMPC_P_Diag_6 * (rMPC_X_8_6 - rMPC_X_Ref_8_6) * (rMPC_X_8_6 - rMPC_X_Ref_8_6));
rMPC_StateCost := rMPC_StateCost + (rMPC_P_Diag_7 * (rMPC_X_8_7 - rMPC_X_Ref_8_7) * (rMPC_X_8_7 - rMPC_X_Ref_8_7));
rMPC_StateCost := rMPC_StateCost + (rMPC_P_Diag_8 * (rMPC_X_8_8 - rMPC_X_Ref_8_8) * (rMPC_X_8_8 - rMPC_X_Ref_8_8));
rMPC_TotalCost := rMPC_StateCost + rMPC_InputCost;

(* Step 4.1.3: Terminal Costate Boundary Condition (Iteration 1) *)
rMPC_Lambda_8_1 := rMPC_P_Diag_1 * (rMPC_X_8_1 - rMPC_X_Ref_8_1);
rMPC_Lambda_8_2 := rMPC_P_Diag_2 * (rMPC_X_8_2 - rMPC_X_Ref_8_2);
rMPC_Lambda_8_3 := rMPC_P_Diag_3 * (rMPC_X_8_3 - rMPC_X_Ref_8_3);
rMPC_Lambda_8_4 := rMPC_P_Diag_4 * (rMPC_X_8_4 - rMPC_X_Ref_8_4);
rMPC_Lambda_8_5 := rMPC_P_Diag_5 * (rMPC_X_8_5 - rMPC_X_Ref_8_5);
rMPC_Lambda_8_6 := rMPC_P_Diag_6 * (rMPC_X_8_6 - rMPC_X_Ref_8_6);
rMPC_Lambda_8_7 := rMPC_P_Diag_7 * (rMPC_X_8_7 - rMPC_X_Ref_8_7);
rMPC_Lambda_8_8 := rMPC_P_Diag_8 * (rMPC_X_8_8 - rMPC_X_Ref_8_8);

(* Step 4.1.4: Backward Adjoint Costate Recursion (Iteration 1) *)
(* --- Horizon Backward Costate Step k = 7 --- *)
rMPC_Lambda_7_1 :=
    (rA_1_1 * rMPC_Lambda_8_1)
  + (rA_2_1 * rMPC_Lambda_8_2)
  + (rA_3_1 * rMPC_Lambda_8_3)
  + (rA_4_1 * rMPC_Lambda_8_4)
  + (rA_5_1 * rMPC_Lambda_8_5)
  + (rA_6_1 * rMPC_Lambda_8_6)
  + (rA_7_1 * rMPC_Lambda_8_7)
  + (rA_8_1 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_7_1 - rMPC_X_Ref_7_1));
rMPC_Lambda_7_2 :=
    (rA_1_2 * rMPC_Lambda_8_1)
  + (rA_2_2 * rMPC_Lambda_8_2)
  + (rA_3_2 * rMPC_Lambda_8_3)
  + (rA_4_2 * rMPC_Lambda_8_4)
  + (rA_5_2 * rMPC_Lambda_8_5)
  + (rA_6_2 * rMPC_Lambda_8_6)
  + (rA_7_2 * rMPC_Lambda_8_7)
  + (rA_8_2 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_7_2 - rMPC_X_Ref_7_2));
rMPC_Lambda_7_3 :=
    (rA_1_3 * rMPC_Lambda_8_1)
  + (rA_2_3 * rMPC_Lambda_8_2)
  + (rA_3_3 * rMPC_Lambda_8_3)
  + (rA_4_3 * rMPC_Lambda_8_4)
  + (rA_5_3 * rMPC_Lambda_8_5)
  + (rA_6_3 * rMPC_Lambda_8_6)
  + (rA_7_3 * rMPC_Lambda_8_7)
  + (rA_8_3 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_7_3 - rMPC_X_Ref_7_3));
rMPC_Lambda_7_4 :=
    (rA_1_4 * rMPC_Lambda_8_1)
  + (rA_2_4 * rMPC_Lambda_8_2)
  + (rA_3_4 * rMPC_Lambda_8_3)
  + (rA_4_4 * rMPC_Lambda_8_4)
  + (rA_5_4 * rMPC_Lambda_8_5)
  + (rA_6_4 * rMPC_Lambda_8_6)
  + (rA_7_4 * rMPC_Lambda_8_7)
  + (rA_8_4 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_7_4 - rMPC_X_Ref_7_4));
rMPC_Lambda_7_5 :=
    (rA_1_5 * rMPC_Lambda_8_1)
  + (rA_2_5 * rMPC_Lambda_8_2)
  + (rA_3_5 * rMPC_Lambda_8_3)
  + (rA_4_5 * rMPC_Lambda_8_4)
  + (rA_5_5 * rMPC_Lambda_8_5)
  + (rA_6_5 * rMPC_Lambda_8_6)
  + (rA_7_5 * rMPC_Lambda_8_7)
  + (rA_8_5 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_7_5 - rMPC_X_Ref_7_5));
rMPC_Lambda_7_6 :=
    (rA_1_6 * rMPC_Lambda_8_1)
  + (rA_2_6 * rMPC_Lambda_8_2)
  + (rA_3_6 * rMPC_Lambda_8_3)
  + (rA_4_6 * rMPC_Lambda_8_4)
  + (rA_5_6 * rMPC_Lambda_8_5)
  + (rA_6_6 * rMPC_Lambda_8_6)
  + (rA_7_6 * rMPC_Lambda_8_7)
  + (rA_8_6 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_7_6 - rMPC_X_Ref_7_6));
rMPC_Lambda_7_7 :=
    (rA_1_7 * rMPC_Lambda_8_1)
  + (rA_2_7 * rMPC_Lambda_8_2)
  + (rA_3_7 * rMPC_Lambda_8_3)
  + (rA_4_7 * rMPC_Lambda_8_4)
  + (rA_5_7 * rMPC_Lambda_8_5)
  + (rA_6_7 * rMPC_Lambda_8_6)
  + (rA_7_7 * rMPC_Lambda_8_7)
  + (rA_8_7 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_7_7 - rMPC_X_Ref_7_7));
rMPC_Lambda_7_8 :=
    (rA_1_8 * rMPC_Lambda_8_1)
  + (rA_2_8 * rMPC_Lambda_8_2)
  + (rA_3_8 * rMPC_Lambda_8_3)
  + (rA_4_8 * rMPC_Lambda_8_4)
  + (rA_5_8 * rMPC_Lambda_8_5)
  + (rA_6_8 * rMPC_Lambda_8_6)
  + (rA_7_8 * rMPC_Lambda_8_7)
  + (rA_8_8 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_7_8 - rMPC_X_Ref_7_8));

(* --- Horizon Backward Costate Step k = 6 --- *)
rMPC_Lambda_6_1 :=
    (rA_1_1 * rMPC_Lambda_7_1)
  + (rA_2_1 * rMPC_Lambda_7_2)
  + (rA_3_1 * rMPC_Lambda_7_3)
  + (rA_4_1 * rMPC_Lambda_7_4)
  + (rA_5_1 * rMPC_Lambda_7_5)
  + (rA_6_1 * rMPC_Lambda_7_6)
  + (rA_7_1 * rMPC_Lambda_7_7)
  + (rA_8_1 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_6_1 - rMPC_X_Ref_6_1));
rMPC_Lambda_6_2 :=
    (rA_1_2 * rMPC_Lambda_7_1)
  + (rA_2_2 * rMPC_Lambda_7_2)
  + (rA_3_2 * rMPC_Lambda_7_3)
  + (rA_4_2 * rMPC_Lambda_7_4)
  + (rA_5_2 * rMPC_Lambda_7_5)
  + (rA_6_2 * rMPC_Lambda_7_6)
  + (rA_7_2 * rMPC_Lambda_7_7)
  + (rA_8_2 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_6_2 - rMPC_X_Ref_6_2));
rMPC_Lambda_6_3 :=
    (rA_1_3 * rMPC_Lambda_7_1)
  + (rA_2_3 * rMPC_Lambda_7_2)
  + (rA_3_3 * rMPC_Lambda_7_3)
  + (rA_4_3 * rMPC_Lambda_7_4)
  + (rA_5_3 * rMPC_Lambda_7_5)
  + (rA_6_3 * rMPC_Lambda_7_6)
  + (rA_7_3 * rMPC_Lambda_7_7)
  + (rA_8_3 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_6_3 - rMPC_X_Ref_6_3));
rMPC_Lambda_6_4 :=
    (rA_1_4 * rMPC_Lambda_7_1)
  + (rA_2_4 * rMPC_Lambda_7_2)
  + (rA_3_4 * rMPC_Lambda_7_3)
  + (rA_4_4 * rMPC_Lambda_7_4)
  + (rA_5_4 * rMPC_Lambda_7_5)
  + (rA_6_4 * rMPC_Lambda_7_6)
  + (rA_7_4 * rMPC_Lambda_7_7)
  + (rA_8_4 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_6_4 - rMPC_X_Ref_6_4));
rMPC_Lambda_6_5 :=
    (rA_1_5 * rMPC_Lambda_7_1)
  + (rA_2_5 * rMPC_Lambda_7_2)
  + (rA_3_5 * rMPC_Lambda_7_3)
  + (rA_4_5 * rMPC_Lambda_7_4)
  + (rA_5_5 * rMPC_Lambda_7_5)
  + (rA_6_5 * rMPC_Lambda_7_6)
  + (rA_7_5 * rMPC_Lambda_7_7)
  + (rA_8_5 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_6_5 - rMPC_X_Ref_6_5));
rMPC_Lambda_6_6 :=
    (rA_1_6 * rMPC_Lambda_7_1)
  + (rA_2_6 * rMPC_Lambda_7_2)
  + (rA_3_6 * rMPC_Lambda_7_3)
  + (rA_4_6 * rMPC_Lambda_7_4)
  + (rA_5_6 * rMPC_Lambda_7_5)
  + (rA_6_6 * rMPC_Lambda_7_6)
  + (rA_7_6 * rMPC_Lambda_7_7)
  + (rA_8_6 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_6_6 - rMPC_X_Ref_6_6));
rMPC_Lambda_6_7 :=
    (rA_1_7 * rMPC_Lambda_7_1)
  + (rA_2_7 * rMPC_Lambda_7_2)
  + (rA_3_7 * rMPC_Lambda_7_3)
  + (rA_4_7 * rMPC_Lambda_7_4)
  + (rA_5_7 * rMPC_Lambda_7_5)
  + (rA_6_7 * rMPC_Lambda_7_6)
  + (rA_7_7 * rMPC_Lambda_7_7)
  + (rA_8_7 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_6_7 - rMPC_X_Ref_6_7));
rMPC_Lambda_6_8 :=
    (rA_1_8 * rMPC_Lambda_7_1)
  + (rA_2_8 * rMPC_Lambda_7_2)
  + (rA_3_8 * rMPC_Lambda_7_3)
  + (rA_4_8 * rMPC_Lambda_7_4)
  + (rA_5_8 * rMPC_Lambda_7_5)
  + (rA_6_8 * rMPC_Lambda_7_6)
  + (rA_7_8 * rMPC_Lambda_7_7)
  + (rA_8_8 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_6_8 - rMPC_X_Ref_6_8));

(* --- Horizon Backward Costate Step k = 5 --- *)
rMPC_Lambda_5_1 :=
    (rA_1_1 * rMPC_Lambda_6_1)
  + (rA_2_1 * rMPC_Lambda_6_2)
  + (rA_3_1 * rMPC_Lambda_6_3)
  + (rA_4_1 * rMPC_Lambda_6_4)
  + (rA_5_1 * rMPC_Lambda_6_5)
  + (rA_6_1 * rMPC_Lambda_6_6)
  + (rA_7_1 * rMPC_Lambda_6_7)
  + (rA_8_1 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_5_1 - rMPC_X_Ref_5_1));
rMPC_Lambda_5_2 :=
    (rA_1_2 * rMPC_Lambda_6_1)
  + (rA_2_2 * rMPC_Lambda_6_2)
  + (rA_3_2 * rMPC_Lambda_6_3)
  + (rA_4_2 * rMPC_Lambda_6_4)
  + (rA_5_2 * rMPC_Lambda_6_5)
  + (rA_6_2 * rMPC_Lambda_6_6)
  + (rA_7_2 * rMPC_Lambda_6_7)
  + (rA_8_2 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_5_2 - rMPC_X_Ref_5_2));
rMPC_Lambda_5_3 :=
    (rA_1_3 * rMPC_Lambda_6_1)
  + (rA_2_3 * rMPC_Lambda_6_2)
  + (rA_3_3 * rMPC_Lambda_6_3)
  + (rA_4_3 * rMPC_Lambda_6_4)
  + (rA_5_3 * rMPC_Lambda_6_5)
  + (rA_6_3 * rMPC_Lambda_6_6)
  + (rA_7_3 * rMPC_Lambda_6_7)
  + (rA_8_3 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_5_3 - rMPC_X_Ref_5_3));
rMPC_Lambda_5_4 :=
    (rA_1_4 * rMPC_Lambda_6_1)
  + (rA_2_4 * rMPC_Lambda_6_2)
  + (rA_3_4 * rMPC_Lambda_6_3)
  + (rA_4_4 * rMPC_Lambda_6_4)
  + (rA_5_4 * rMPC_Lambda_6_5)
  + (rA_6_4 * rMPC_Lambda_6_6)
  + (rA_7_4 * rMPC_Lambda_6_7)
  + (rA_8_4 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_5_4 - rMPC_X_Ref_5_4));
rMPC_Lambda_5_5 :=
    (rA_1_5 * rMPC_Lambda_6_1)
  + (rA_2_5 * rMPC_Lambda_6_2)
  + (rA_3_5 * rMPC_Lambda_6_3)
  + (rA_4_5 * rMPC_Lambda_6_4)
  + (rA_5_5 * rMPC_Lambda_6_5)
  + (rA_6_5 * rMPC_Lambda_6_6)
  + (rA_7_5 * rMPC_Lambda_6_7)
  + (rA_8_5 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_5_5 - rMPC_X_Ref_5_5));
rMPC_Lambda_5_6 :=
    (rA_1_6 * rMPC_Lambda_6_1)
  + (rA_2_6 * rMPC_Lambda_6_2)
  + (rA_3_6 * rMPC_Lambda_6_3)
  + (rA_4_6 * rMPC_Lambda_6_4)
  + (rA_5_6 * rMPC_Lambda_6_5)
  + (rA_6_6 * rMPC_Lambda_6_6)
  + (rA_7_6 * rMPC_Lambda_6_7)
  + (rA_8_6 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_5_6 - rMPC_X_Ref_5_6));
rMPC_Lambda_5_7 :=
    (rA_1_7 * rMPC_Lambda_6_1)
  + (rA_2_7 * rMPC_Lambda_6_2)
  + (rA_3_7 * rMPC_Lambda_6_3)
  + (rA_4_7 * rMPC_Lambda_6_4)
  + (rA_5_7 * rMPC_Lambda_6_5)
  + (rA_6_7 * rMPC_Lambda_6_6)
  + (rA_7_7 * rMPC_Lambda_6_7)
  + (rA_8_7 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_5_7 - rMPC_X_Ref_5_7));
rMPC_Lambda_5_8 :=
    (rA_1_8 * rMPC_Lambda_6_1)
  + (rA_2_8 * rMPC_Lambda_6_2)
  + (rA_3_8 * rMPC_Lambda_6_3)
  + (rA_4_8 * rMPC_Lambda_6_4)
  + (rA_5_8 * rMPC_Lambda_6_5)
  + (rA_6_8 * rMPC_Lambda_6_6)
  + (rA_7_8 * rMPC_Lambda_6_7)
  + (rA_8_8 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_5_8 - rMPC_X_Ref_5_8));

(* --- Horizon Backward Costate Step k = 4 --- *)
rMPC_Lambda_4_1 :=
    (rA_1_1 * rMPC_Lambda_5_1)
  + (rA_2_1 * rMPC_Lambda_5_2)
  + (rA_3_1 * rMPC_Lambda_5_3)
  + (rA_4_1 * rMPC_Lambda_5_4)
  + (rA_5_1 * rMPC_Lambda_5_5)
  + (rA_6_1 * rMPC_Lambda_5_6)
  + (rA_7_1 * rMPC_Lambda_5_7)
  + (rA_8_1 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_4_1 - rMPC_X_Ref_4_1));
rMPC_Lambda_4_2 :=
    (rA_1_2 * rMPC_Lambda_5_1)
  + (rA_2_2 * rMPC_Lambda_5_2)
  + (rA_3_2 * rMPC_Lambda_5_3)
  + (rA_4_2 * rMPC_Lambda_5_4)
  + (rA_5_2 * rMPC_Lambda_5_5)
  + (rA_6_2 * rMPC_Lambda_5_6)
  + (rA_7_2 * rMPC_Lambda_5_7)
  + (rA_8_2 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_4_2 - rMPC_X_Ref_4_2));
rMPC_Lambda_4_3 :=
    (rA_1_3 * rMPC_Lambda_5_1)
  + (rA_2_3 * rMPC_Lambda_5_2)
  + (rA_3_3 * rMPC_Lambda_5_3)
  + (rA_4_3 * rMPC_Lambda_5_4)
  + (rA_5_3 * rMPC_Lambda_5_5)
  + (rA_6_3 * rMPC_Lambda_5_6)
  + (rA_7_3 * rMPC_Lambda_5_7)
  + (rA_8_3 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_4_3 - rMPC_X_Ref_4_3));
rMPC_Lambda_4_4 :=
    (rA_1_4 * rMPC_Lambda_5_1)
  + (rA_2_4 * rMPC_Lambda_5_2)
  + (rA_3_4 * rMPC_Lambda_5_3)
  + (rA_4_4 * rMPC_Lambda_5_4)
  + (rA_5_4 * rMPC_Lambda_5_5)
  + (rA_6_4 * rMPC_Lambda_5_6)
  + (rA_7_4 * rMPC_Lambda_5_7)
  + (rA_8_4 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_4_4 - rMPC_X_Ref_4_4));
rMPC_Lambda_4_5 :=
    (rA_1_5 * rMPC_Lambda_5_1)
  + (rA_2_5 * rMPC_Lambda_5_2)
  + (rA_3_5 * rMPC_Lambda_5_3)
  + (rA_4_5 * rMPC_Lambda_5_4)
  + (rA_5_5 * rMPC_Lambda_5_5)
  + (rA_6_5 * rMPC_Lambda_5_6)
  + (rA_7_5 * rMPC_Lambda_5_7)
  + (rA_8_5 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_4_5 - rMPC_X_Ref_4_5));
rMPC_Lambda_4_6 :=
    (rA_1_6 * rMPC_Lambda_5_1)
  + (rA_2_6 * rMPC_Lambda_5_2)
  + (rA_3_6 * rMPC_Lambda_5_3)
  + (rA_4_6 * rMPC_Lambda_5_4)
  + (rA_5_6 * rMPC_Lambda_5_5)
  + (rA_6_6 * rMPC_Lambda_5_6)
  + (rA_7_6 * rMPC_Lambda_5_7)
  + (rA_8_6 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_4_6 - rMPC_X_Ref_4_6));
rMPC_Lambda_4_7 :=
    (rA_1_7 * rMPC_Lambda_5_1)
  + (rA_2_7 * rMPC_Lambda_5_2)
  + (rA_3_7 * rMPC_Lambda_5_3)
  + (rA_4_7 * rMPC_Lambda_5_4)
  + (rA_5_7 * rMPC_Lambda_5_5)
  + (rA_6_7 * rMPC_Lambda_5_6)
  + (rA_7_7 * rMPC_Lambda_5_7)
  + (rA_8_7 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_4_7 - rMPC_X_Ref_4_7));
rMPC_Lambda_4_8 :=
    (rA_1_8 * rMPC_Lambda_5_1)
  + (rA_2_8 * rMPC_Lambda_5_2)
  + (rA_3_8 * rMPC_Lambda_5_3)
  + (rA_4_8 * rMPC_Lambda_5_4)
  + (rA_5_8 * rMPC_Lambda_5_5)
  + (rA_6_8 * rMPC_Lambda_5_6)
  + (rA_7_8 * rMPC_Lambda_5_7)
  + (rA_8_8 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_4_8 - rMPC_X_Ref_4_8));

(* --- Horizon Backward Costate Step k = 3 --- *)
rMPC_Lambda_3_1 :=
    (rA_1_1 * rMPC_Lambda_4_1)
  + (rA_2_1 * rMPC_Lambda_4_2)
  + (rA_3_1 * rMPC_Lambda_4_3)
  + (rA_4_1 * rMPC_Lambda_4_4)
  + (rA_5_1 * rMPC_Lambda_4_5)
  + (rA_6_1 * rMPC_Lambda_4_6)
  + (rA_7_1 * rMPC_Lambda_4_7)
  + (rA_8_1 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_3_1 - rMPC_X_Ref_3_1));
rMPC_Lambda_3_2 :=
    (rA_1_2 * rMPC_Lambda_4_1)
  + (rA_2_2 * rMPC_Lambda_4_2)
  + (rA_3_2 * rMPC_Lambda_4_3)
  + (rA_4_2 * rMPC_Lambda_4_4)
  + (rA_5_2 * rMPC_Lambda_4_5)
  + (rA_6_2 * rMPC_Lambda_4_6)
  + (rA_7_2 * rMPC_Lambda_4_7)
  + (rA_8_2 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_3_2 - rMPC_X_Ref_3_2));
rMPC_Lambda_3_3 :=
    (rA_1_3 * rMPC_Lambda_4_1)
  + (rA_2_3 * rMPC_Lambda_4_2)
  + (rA_3_3 * rMPC_Lambda_4_3)
  + (rA_4_3 * rMPC_Lambda_4_4)
  + (rA_5_3 * rMPC_Lambda_4_5)
  + (rA_6_3 * rMPC_Lambda_4_6)
  + (rA_7_3 * rMPC_Lambda_4_7)
  + (rA_8_3 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_3_3 - rMPC_X_Ref_3_3));
rMPC_Lambda_3_4 :=
    (rA_1_4 * rMPC_Lambda_4_1)
  + (rA_2_4 * rMPC_Lambda_4_2)
  + (rA_3_4 * rMPC_Lambda_4_3)
  + (rA_4_4 * rMPC_Lambda_4_4)
  + (rA_5_4 * rMPC_Lambda_4_5)
  + (rA_6_4 * rMPC_Lambda_4_6)
  + (rA_7_4 * rMPC_Lambda_4_7)
  + (rA_8_4 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_3_4 - rMPC_X_Ref_3_4));
rMPC_Lambda_3_5 :=
    (rA_1_5 * rMPC_Lambda_4_1)
  + (rA_2_5 * rMPC_Lambda_4_2)
  + (rA_3_5 * rMPC_Lambda_4_3)
  + (rA_4_5 * rMPC_Lambda_4_4)
  + (rA_5_5 * rMPC_Lambda_4_5)
  + (rA_6_5 * rMPC_Lambda_4_6)
  + (rA_7_5 * rMPC_Lambda_4_7)
  + (rA_8_5 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_3_5 - rMPC_X_Ref_3_5));
rMPC_Lambda_3_6 :=
    (rA_1_6 * rMPC_Lambda_4_1)
  + (rA_2_6 * rMPC_Lambda_4_2)
  + (rA_3_6 * rMPC_Lambda_4_3)
  + (rA_4_6 * rMPC_Lambda_4_4)
  + (rA_5_6 * rMPC_Lambda_4_5)
  + (rA_6_6 * rMPC_Lambda_4_6)
  + (rA_7_6 * rMPC_Lambda_4_7)
  + (rA_8_6 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_3_6 - rMPC_X_Ref_3_6));
rMPC_Lambda_3_7 :=
    (rA_1_7 * rMPC_Lambda_4_1)
  + (rA_2_7 * rMPC_Lambda_4_2)
  + (rA_3_7 * rMPC_Lambda_4_3)
  + (rA_4_7 * rMPC_Lambda_4_4)
  + (rA_5_7 * rMPC_Lambda_4_5)
  + (rA_6_7 * rMPC_Lambda_4_6)
  + (rA_7_7 * rMPC_Lambda_4_7)
  + (rA_8_7 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_3_7 - rMPC_X_Ref_3_7));
rMPC_Lambda_3_8 :=
    (rA_1_8 * rMPC_Lambda_4_1)
  + (rA_2_8 * rMPC_Lambda_4_2)
  + (rA_3_8 * rMPC_Lambda_4_3)
  + (rA_4_8 * rMPC_Lambda_4_4)
  + (rA_5_8 * rMPC_Lambda_4_5)
  + (rA_6_8 * rMPC_Lambda_4_6)
  + (rA_7_8 * rMPC_Lambda_4_7)
  + (rA_8_8 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_3_8 - rMPC_X_Ref_3_8));

(* --- Horizon Backward Costate Step k = 2 --- *)
rMPC_Lambda_2_1 :=
    (rA_1_1 * rMPC_Lambda_3_1)
  + (rA_2_1 * rMPC_Lambda_3_2)
  + (rA_3_1 * rMPC_Lambda_3_3)
  + (rA_4_1 * rMPC_Lambda_3_4)
  + (rA_5_1 * rMPC_Lambda_3_5)
  + (rA_6_1 * rMPC_Lambda_3_6)
  + (rA_7_1 * rMPC_Lambda_3_7)
  + (rA_8_1 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_2_1 - rMPC_X_Ref_2_1));
rMPC_Lambda_2_2 :=
    (rA_1_2 * rMPC_Lambda_3_1)
  + (rA_2_2 * rMPC_Lambda_3_2)
  + (rA_3_2 * rMPC_Lambda_3_3)
  + (rA_4_2 * rMPC_Lambda_3_4)
  + (rA_5_2 * rMPC_Lambda_3_5)
  + (rA_6_2 * rMPC_Lambda_3_6)
  + (rA_7_2 * rMPC_Lambda_3_7)
  + (rA_8_2 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_2_2 - rMPC_X_Ref_2_2));
rMPC_Lambda_2_3 :=
    (rA_1_3 * rMPC_Lambda_3_1)
  + (rA_2_3 * rMPC_Lambda_3_2)
  + (rA_3_3 * rMPC_Lambda_3_3)
  + (rA_4_3 * rMPC_Lambda_3_4)
  + (rA_5_3 * rMPC_Lambda_3_5)
  + (rA_6_3 * rMPC_Lambda_3_6)
  + (rA_7_3 * rMPC_Lambda_3_7)
  + (rA_8_3 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_2_3 - rMPC_X_Ref_2_3));
rMPC_Lambda_2_4 :=
    (rA_1_4 * rMPC_Lambda_3_1)
  + (rA_2_4 * rMPC_Lambda_3_2)
  + (rA_3_4 * rMPC_Lambda_3_3)
  + (rA_4_4 * rMPC_Lambda_3_4)
  + (rA_5_4 * rMPC_Lambda_3_5)
  + (rA_6_4 * rMPC_Lambda_3_6)
  + (rA_7_4 * rMPC_Lambda_3_7)
  + (rA_8_4 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_2_4 - rMPC_X_Ref_2_4));
rMPC_Lambda_2_5 :=
    (rA_1_5 * rMPC_Lambda_3_1)
  + (rA_2_5 * rMPC_Lambda_3_2)
  + (rA_3_5 * rMPC_Lambda_3_3)
  + (rA_4_5 * rMPC_Lambda_3_4)
  + (rA_5_5 * rMPC_Lambda_3_5)
  + (rA_6_5 * rMPC_Lambda_3_6)
  + (rA_7_5 * rMPC_Lambda_3_7)
  + (rA_8_5 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_2_5 - rMPC_X_Ref_2_5));
rMPC_Lambda_2_6 :=
    (rA_1_6 * rMPC_Lambda_3_1)
  + (rA_2_6 * rMPC_Lambda_3_2)
  + (rA_3_6 * rMPC_Lambda_3_3)
  + (rA_4_6 * rMPC_Lambda_3_4)
  + (rA_5_6 * rMPC_Lambda_3_5)
  + (rA_6_6 * rMPC_Lambda_3_6)
  + (rA_7_6 * rMPC_Lambda_3_7)
  + (rA_8_6 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_2_6 - rMPC_X_Ref_2_6));
rMPC_Lambda_2_7 :=
    (rA_1_7 * rMPC_Lambda_3_1)
  + (rA_2_7 * rMPC_Lambda_3_2)
  + (rA_3_7 * rMPC_Lambda_3_3)
  + (rA_4_7 * rMPC_Lambda_3_4)
  + (rA_5_7 * rMPC_Lambda_3_5)
  + (rA_6_7 * rMPC_Lambda_3_6)
  + (rA_7_7 * rMPC_Lambda_3_7)
  + (rA_8_7 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_2_7 - rMPC_X_Ref_2_7));
rMPC_Lambda_2_8 :=
    (rA_1_8 * rMPC_Lambda_3_1)
  + (rA_2_8 * rMPC_Lambda_3_2)
  + (rA_3_8 * rMPC_Lambda_3_3)
  + (rA_4_8 * rMPC_Lambda_3_4)
  + (rA_5_8 * rMPC_Lambda_3_5)
  + (rA_6_8 * rMPC_Lambda_3_6)
  + (rA_7_8 * rMPC_Lambda_3_7)
  + (rA_8_8 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_2_8 - rMPC_X_Ref_2_8));

(* --- Horizon Backward Costate Step k = 1 --- *)
rMPC_Lambda_1_1 :=
    (rA_1_1 * rMPC_Lambda_2_1)
  + (rA_2_1 * rMPC_Lambda_2_2)
  + (rA_3_1 * rMPC_Lambda_2_3)
  + (rA_4_1 * rMPC_Lambda_2_4)
  + (rA_5_1 * rMPC_Lambda_2_5)
  + (rA_6_1 * rMPC_Lambda_2_6)
  + (rA_7_1 * rMPC_Lambda_2_7)
  + (rA_8_1 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_1_1 - rMPC_X_Ref_1_1));
rMPC_Lambda_1_2 :=
    (rA_1_2 * rMPC_Lambda_2_1)
  + (rA_2_2 * rMPC_Lambda_2_2)
  + (rA_3_2 * rMPC_Lambda_2_3)
  + (rA_4_2 * rMPC_Lambda_2_4)
  + (rA_5_2 * rMPC_Lambda_2_5)
  + (rA_6_2 * rMPC_Lambda_2_6)
  + (rA_7_2 * rMPC_Lambda_2_7)
  + (rA_8_2 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_1_2 - rMPC_X_Ref_1_2));
rMPC_Lambda_1_3 :=
    (rA_1_3 * rMPC_Lambda_2_1)
  + (rA_2_3 * rMPC_Lambda_2_2)
  + (rA_3_3 * rMPC_Lambda_2_3)
  + (rA_4_3 * rMPC_Lambda_2_4)
  + (rA_5_3 * rMPC_Lambda_2_5)
  + (rA_6_3 * rMPC_Lambda_2_6)
  + (rA_7_3 * rMPC_Lambda_2_7)
  + (rA_8_3 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_1_3 - rMPC_X_Ref_1_3));
rMPC_Lambda_1_4 :=
    (rA_1_4 * rMPC_Lambda_2_1)
  + (rA_2_4 * rMPC_Lambda_2_2)
  + (rA_3_4 * rMPC_Lambda_2_3)
  + (rA_4_4 * rMPC_Lambda_2_4)
  + (rA_5_4 * rMPC_Lambda_2_5)
  + (rA_6_4 * rMPC_Lambda_2_6)
  + (rA_7_4 * rMPC_Lambda_2_7)
  + (rA_8_4 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_1_4 - rMPC_X_Ref_1_4));
rMPC_Lambda_1_5 :=
    (rA_1_5 * rMPC_Lambda_2_1)
  + (rA_2_5 * rMPC_Lambda_2_2)
  + (rA_3_5 * rMPC_Lambda_2_3)
  + (rA_4_5 * rMPC_Lambda_2_4)
  + (rA_5_5 * rMPC_Lambda_2_5)
  + (rA_6_5 * rMPC_Lambda_2_6)
  + (rA_7_5 * rMPC_Lambda_2_7)
  + (rA_8_5 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_1_5 - rMPC_X_Ref_1_5));
rMPC_Lambda_1_6 :=
    (rA_1_6 * rMPC_Lambda_2_1)
  + (rA_2_6 * rMPC_Lambda_2_2)
  + (rA_3_6 * rMPC_Lambda_2_3)
  + (rA_4_6 * rMPC_Lambda_2_4)
  + (rA_5_6 * rMPC_Lambda_2_5)
  + (rA_6_6 * rMPC_Lambda_2_6)
  + (rA_7_6 * rMPC_Lambda_2_7)
  + (rA_8_6 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_1_6 - rMPC_X_Ref_1_6));
rMPC_Lambda_1_7 :=
    (rA_1_7 * rMPC_Lambda_2_1)
  + (rA_2_7 * rMPC_Lambda_2_2)
  + (rA_3_7 * rMPC_Lambda_2_3)
  + (rA_4_7 * rMPC_Lambda_2_4)
  + (rA_5_7 * rMPC_Lambda_2_5)
  + (rA_6_7 * rMPC_Lambda_2_6)
  + (rA_7_7 * rMPC_Lambda_2_7)
  + (rA_8_7 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_1_7 - rMPC_X_Ref_1_7));
rMPC_Lambda_1_8 :=
    (rA_1_8 * rMPC_Lambda_2_1)
  + (rA_2_8 * rMPC_Lambda_2_2)
  + (rA_3_8 * rMPC_Lambda_2_3)
  + (rA_4_8 * rMPC_Lambda_2_4)
  + (rA_5_8 * rMPC_Lambda_2_5)
  + (rA_6_8 * rMPC_Lambda_2_6)
  + (rA_7_8 * rMPC_Lambda_2_7)
  + (rA_8_8 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_1_8 - rMPC_X_Ref_1_8));

(* --- Horizon Backward Costate Step k = 0 --- *)
rMPC_Lambda_0_1 :=
    (rA_1_1 * rMPC_Lambda_1_1)
  + (rA_2_1 * rMPC_Lambda_1_2)
  + (rA_3_1 * rMPC_Lambda_1_3)
  + (rA_4_1 * rMPC_Lambda_1_4)
  + (rA_5_1 * rMPC_Lambda_1_5)
  + (rA_6_1 * rMPC_Lambda_1_6)
  + (rA_7_1 * rMPC_Lambda_1_7)
  + (rA_8_1 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_0_1 - rMPC_X_Ref_0_1));
rMPC_Lambda_0_2 :=
    (rA_1_2 * rMPC_Lambda_1_1)
  + (rA_2_2 * rMPC_Lambda_1_2)
  + (rA_3_2 * rMPC_Lambda_1_3)
  + (rA_4_2 * rMPC_Lambda_1_4)
  + (rA_5_2 * rMPC_Lambda_1_5)
  + (rA_6_2 * rMPC_Lambda_1_6)
  + (rA_7_2 * rMPC_Lambda_1_7)
  + (rA_8_2 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_0_2 - rMPC_X_Ref_0_2));
rMPC_Lambda_0_3 :=
    (rA_1_3 * rMPC_Lambda_1_1)
  + (rA_2_3 * rMPC_Lambda_1_2)
  + (rA_3_3 * rMPC_Lambda_1_3)
  + (rA_4_3 * rMPC_Lambda_1_4)
  + (rA_5_3 * rMPC_Lambda_1_5)
  + (rA_6_3 * rMPC_Lambda_1_6)
  + (rA_7_3 * rMPC_Lambda_1_7)
  + (rA_8_3 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_0_3 - rMPC_X_Ref_0_3));
rMPC_Lambda_0_4 :=
    (rA_1_4 * rMPC_Lambda_1_1)
  + (rA_2_4 * rMPC_Lambda_1_2)
  + (rA_3_4 * rMPC_Lambda_1_3)
  + (rA_4_4 * rMPC_Lambda_1_4)
  + (rA_5_4 * rMPC_Lambda_1_5)
  + (rA_6_4 * rMPC_Lambda_1_6)
  + (rA_7_4 * rMPC_Lambda_1_7)
  + (rA_8_4 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_0_4 - rMPC_X_Ref_0_4));
rMPC_Lambda_0_5 :=
    (rA_1_5 * rMPC_Lambda_1_1)
  + (rA_2_5 * rMPC_Lambda_1_2)
  + (rA_3_5 * rMPC_Lambda_1_3)
  + (rA_4_5 * rMPC_Lambda_1_4)
  + (rA_5_5 * rMPC_Lambda_1_5)
  + (rA_6_5 * rMPC_Lambda_1_6)
  + (rA_7_5 * rMPC_Lambda_1_7)
  + (rA_8_5 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_0_5 - rMPC_X_Ref_0_5));
rMPC_Lambda_0_6 :=
    (rA_1_6 * rMPC_Lambda_1_1)
  + (rA_2_6 * rMPC_Lambda_1_2)
  + (rA_3_6 * rMPC_Lambda_1_3)
  + (rA_4_6 * rMPC_Lambda_1_4)
  + (rA_5_6 * rMPC_Lambda_1_5)
  + (rA_6_6 * rMPC_Lambda_1_6)
  + (rA_7_6 * rMPC_Lambda_1_7)
  + (rA_8_6 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_0_6 - rMPC_X_Ref_0_6));
rMPC_Lambda_0_7 :=
    (rA_1_7 * rMPC_Lambda_1_1)
  + (rA_2_7 * rMPC_Lambda_1_2)
  + (rA_3_7 * rMPC_Lambda_1_3)
  + (rA_4_7 * rMPC_Lambda_1_4)
  + (rA_5_7 * rMPC_Lambda_1_5)
  + (rA_6_7 * rMPC_Lambda_1_6)
  + (rA_7_7 * rMPC_Lambda_1_7)
  + (rA_8_7 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_0_7 - rMPC_X_Ref_0_7));
rMPC_Lambda_0_8 :=
    (rA_1_8 * rMPC_Lambda_1_1)
  + (rA_2_8 * rMPC_Lambda_1_2)
  + (rA_3_8 * rMPC_Lambda_1_3)
  + (rA_4_8 * rMPC_Lambda_1_4)
  + (rA_5_8 * rMPC_Lambda_1_5)
  + (rA_6_8 * rMPC_Lambda_1_6)
  + (rA_7_8 * rMPC_Lambda_1_7)
  + (rA_8_8 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_0_8 - rMPC_X_Ref_0_8));

(* Step 4.1.5: PGD Gradient Updates & Clamping (Iteration 1) *)
(* Control Gradient & Step k = 0 *)
rMPC_Grad_0_1 :=
    (rB_1_1 * rMPC_Lambda_1_1)
  + (rB_2_1 * rMPC_Lambda_1_2)
  + (rB_3_1 * rMPC_Lambda_1_3)
  + (rB_4_1 * rMPC_Lambda_1_4)
  + (rB_5_1 * rMPC_Lambda_1_5)
  + (rB_6_1 * rMPC_Lambda_1_6)
  + (rB_7_1 * rMPC_Lambda_1_7)
  + (rB_8_1 * rMPC_Lambda_1_8)
  + (rMPC_R_Diag_1 * rMPC_U_0_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_0_1);
rMPC_U_0_1 := rMPC_U_0_1 - (rMPC_AlphaPGD * rMPC_Grad_0_1);

rMPC_Grad_0_2 :=
    (rB_1_2 * rMPC_Lambda_1_1)
  + (rB_2_2 * rMPC_Lambda_1_2)
  + (rB_3_2 * rMPC_Lambda_1_3)
  + (rB_4_2 * rMPC_Lambda_1_4)
  + (rB_5_2 * rMPC_Lambda_1_5)
  + (rB_6_2 * rMPC_Lambda_1_6)
  + (rB_7_2 * rMPC_Lambda_1_7)
  + (rB_8_2 * rMPC_Lambda_1_8)
  + (rMPC_R_Diag_2 * rMPC_U_0_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_0_2);
rMPC_U_0_2 := rMPC_U_0_2 - (rMPC_AlphaPGD * rMPC_Grad_0_2);

rMPC_Grad_0_3 :=
    (rB_1_3 * rMPC_Lambda_1_1)
  + (rB_2_3 * rMPC_Lambda_1_2)
  + (rB_3_3 * rMPC_Lambda_1_3)
  + (rB_4_3 * rMPC_Lambda_1_4)
  + (rB_5_3 * rMPC_Lambda_1_5)
  + (rB_6_3 * rMPC_Lambda_1_6)
  + (rB_7_3 * rMPC_Lambda_1_7)
  + (rB_8_3 * rMPC_Lambda_1_8)
  + (rMPC_R_Diag_3 * rMPC_U_0_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_0_3);
rMPC_U_0_3 := rMPC_U_0_3 - (rMPC_AlphaPGD * rMPC_Grad_0_3);

rMPC_Grad_0_4 :=
    (rB_1_4 * rMPC_Lambda_1_1)
  + (rB_2_4 * rMPC_Lambda_1_2)
  + (rB_3_4 * rMPC_Lambda_1_3)
  + (rB_4_4 * rMPC_Lambda_1_4)
  + (rB_5_4 * rMPC_Lambda_1_5)
  + (rB_6_4 * rMPC_Lambda_1_6)
  + (rB_7_4 * rMPC_Lambda_1_7)
  + (rB_8_4 * rMPC_Lambda_1_8)
  + (rMPC_R_Diag_4 * rMPC_U_0_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_0_4);
rMPC_U_0_4 := rMPC_U_0_4 - (rMPC_AlphaPGD * rMPC_Grad_0_4);

IF rMPC_U_0_1 < 0.0 THEN rMPC_U_0_1 := 0.0; ELSIF rMPC_U_0_1 > 1500.0 THEN rMPC_U_0_1 := 1500.0; END_IF;
IF rMPC_U_0_2 < 0.0 THEN rMPC_U_0_2 := 0.0; ELSIF rMPC_U_0_2 > 500.0 THEN rMPC_U_0_2 := 500.0; END_IF;
IF rMPC_U_0_3 < 0.0 THEN rMPC_U_0_3 := 0.0; ELSIF rMPC_U_0_3 > 200.0 THEN rMPC_U_0_3 := 200.0; END_IF;
IF rMPC_U_0_4 < 0.0 THEN rMPC_U_0_4 := 0.0; ELSIF rMPC_U_0_4 > 800.0 THEN rMPC_U_0_4 := 800.0; END_IF;

(* Control Gradient & Step k = 1 *)
rMPC_Grad_1_1 :=
    (rB_1_1 * rMPC_Lambda_2_1)
  + (rB_2_1 * rMPC_Lambda_2_2)
  + (rB_3_1 * rMPC_Lambda_2_3)
  + (rB_4_1 * rMPC_Lambda_2_4)
  + (rB_5_1 * rMPC_Lambda_2_5)
  + (rB_6_1 * rMPC_Lambda_2_6)
  + (rB_7_1 * rMPC_Lambda_2_7)
  + (rB_8_1 * rMPC_Lambda_2_8)
  + (rMPC_R_Diag_1 * rMPC_U_1_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_1_1);
rMPC_U_1_1 := rMPC_U_1_1 - (rMPC_AlphaPGD * rMPC_Grad_1_1);

rMPC_Grad_1_2 :=
    (rB_1_2 * rMPC_Lambda_2_1)
  + (rB_2_2 * rMPC_Lambda_2_2)
  + (rB_3_2 * rMPC_Lambda_2_3)
  + (rB_4_2 * rMPC_Lambda_2_4)
  + (rB_5_2 * rMPC_Lambda_2_5)
  + (rB_6_2 * rMPC_Lambda_2_6)
  + (rB_7_2 * rMPC_Lambda_2_7)
  + (rB_8_2 * rMPC_Lambda_2_8)
  + (rMPC_R_Diag_2 * rMPC_U_1_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_1_2);
rMPC_U_1_2 := rMPC_U_1_2 - (rMPC_AlphaPGD * rMPC_Grad_1_2);

rMPC_Grad_1_3 :=
    (rB_1_3 * rMPC_Lambda_2_1)
  + (rB_2_3 * rMPC_Lambda_2_2)
  + (rB_3_3 * rMPC_Lambda_2_3)
  + (rB_4_3 * rMPC_Lambda_2_4)
  + (rB_5_3 * rMPC_Lambda_2_5)
  + (rB_6_3 * rMPC_Lambda_2_6)
  + (rB_7_3 * rMPC_Lambda_2_7)
  + (rB_8_3 * rMPC_Lambda_2_8)
  + (rMPC_R_Diag_3 * rMPC_U_1_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_1_3);
rMPC_U_1_3 := rMPC_U_1_3 - (rMPC_AlphaPGD * rMPC_Grad_1_3);

rMPC_Grad_1_4 :=
    (rB_1_4 * rMPC_Lambda_2_1)
  + (rB_2_4 * rMPC_Lambda_2_2)
  + (rB_3_4 * rMPC_Lambda_2_3)
  + (rB_4_4 * rMPC_Lambda_2_4)
  + (rB_5_4 * rMPC_Lambda_2_5)
  + (rB_6_4 * rMPC_Lambda_2_6)
  + (rB_7_4 * rMPC_Lambda_2_7)
  + (rB_8_4 * rMPC_Lambda_2_8)
  + (rMPC_R_Diag_4 * rMPC_U_1_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_1_4);
rMPC_U_1_4 := rMPC_U_1_4 - (rMPC_AlphaPGD * rMPC_Grad_1_4);

IF rMPC_U_1_1 < 0.0 THEN rMPC_U_1_1 := 0.0; ELSIF rMPC_U_1_1 > 1500.0 THEN rMPC_U_1_1 := 1500.0; END_IF;
IF rMPC_U_1_2 < 0.0 THEN rMPC_U_1_2 := 0.0; ELSIF rMPC_U_1_2 > 500.0 THEN rMPC_U_1_2 := 500.0; END_IF;
IF rMPC_U_1_3 < 0.0 THEN rMPC_U_1_3 := 0.0; ELSIF rMPC_U_1_3 > 200.0 THEN rMPC_U_1_3 := 200.0; END_IF;
IF rMPC_U_1_4 < 0.0 THEN rMPC_U_1_4 := 0.0; ELSIF rMPC_U_1_4 > 800.0 THEN rMPC_U_1_4 := 800.0; END_IF;

(* Control Gradient & Step k = 2 *)
rMPC_Grad_2_1 :=
    (rB_1_1 * rMPC_Lambda_3_1)
  + (rB_2_1 * rMPC_Lambda_3_2)
  + (rB_3_1 * rMPC_Lambda_3_3)
  + (rB_4_1 * rMPC_Lambda_3_4)
  + (rB_5_1 * rMPC_Lambda_3_5)
  + (rB_6_1 * rMPC_Lambda_3_6)
  + (rB_7_1 * rMPC_Lambda_3_7)
  + (rB_8_1 * rMPC_Lambda_3_8)
  + (rMPC_R_Diag_1 * rMPC_U_2_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_2_1);
rMPC_U_2_1 := rMPC_U_2_1 - (rMPC_AlphaPGD * rMPC_Grad_2_1);

rMPC_Grad_2_2 :=
    (rB_1_2 * rMPC_Lambda_3_1)
  + (rB_2_2 * rMPC_Lambda_3_2)
  + (rB_3_2 * rMPC_Lambda_3_3)
  + (rB_4_2 * rMPC_Lambda_3_4)
  + (rB_5_2 * rMPC_Lambda_3_5)
  + (rB_6_2 * rMPC_Lambda_3_6)
  + (rB_7_2 * rMPC_Lambda_3_7)
  + (rB_8_2 * rMPC_Lambda_3_8)
  + (rMPC_R_Diag_2 * rMPC_U_2_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_2_2);
rMPC_U_2_2 := rMPC_U_2_2 - (rMPC_AlphaPGD * rMPC_Grad_2_2);

rMPC_Grad_2_3 :=
    (rB_1_3 * rMPC_Lambda_3_1)
  + (rB_2_3 * rMPC_Lambda_3_2)
  + (rB_3_3 * rMPC_Lambda_3_3)
  + (rB_4_3 * rMPC_Lambda_3_4)
  + (rB_5_3 * rMPC_Lambda_3_5)
  + (rB_6_3 * rMPC_Lambda_3_6)
  + (rB_7_3 * rMPC_Lambda_3_7)
  + (rB_8_3 * rMPC_Lambda_3_8)
  + (rMPC_R_Diag_3 * rMPC_U_2_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_2_3);
rMPC_U_2_3 := rMPC_U_2_3 - (rMPC_AlphaPGD * rMPC_Grad_2_3);

rMPC_Grad_2_4 :=
    (rB_1_4 * rMPC_Lambda_3_1)
  + (rB_2_4 * rMPC_Lambda_3_2)
  + (rB_3_4 * rMPC_Lambda_3_3)
  + (rB_4_4 * rMPC_Lambda_3_4)
  + (rB_5_4 * rMPC_Lambda_3_5)
  + (rB_6_4 * rMPC_Lambda_3_6)
  + (rB_7_4 * rMPC_Lambda_3_7)
  + (rB_8_4 * rMPC_Lambda_3_8)
  + (rMPC_R_Diag_4 * rMPC_U_2_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_2_4);
rMPC_U_2_4 := rMPC_U_2_4 - (rMPC_AlphaPGD * rMPC_Grad_2_4);

IF rMPC_U_2_1 < 0.0 THEN rMPC_U_2_1 := 0.0; ELSIF rMPC_U_2_1 > 1500.0 THEN rMPC_U_2_1 := 1500.0; END_IF;
IF rMPC_U_2_2 < 0.0 THEN rMPC_U_2_2 := 0.0; ELSIF rMPC_U_2_2 > 500.0 THEN rMPC_U_2_2 := 500.0; END_IF;
IF rMPC_U_2_3 < 0.0 THEN rMPC_U_2_3 := 0.0; ELSIF rMPC_U_2_3 > 200.0 THEN rMPC_U_2_3 := 200.0; END_IF;
IF rMPC_U_2_4 < 0.0 THEN rMPC_U_2_4 := 0.0; ELSIF rMPC_U_2_4 > 800.0 THEN rMPC_U_2_4 := 800.0; END_IF;

(* Control Gradient & Step k = 3 *)
rMPC_Grad_3_1 :=
    (rB_1_1 * rMPC_Lambda_4_1)
  + (rB_2_1 * rMPC_Lambda_4_2)
  + (rB_3_1 * rMPC_Lambda_4_3)
  + (rB_4_1 * rMPC_Lambda_4_4)
  + (rB_5_1 * rMPC_Lambda_4_5)
  + (rB_6_1 * rMPC_Lambda_4_6)
  + (rB_7_1 * rMPC_Lambda_4_7)
  + (rB_8_1 * rMPC_Lambda_4_8)
  + (rMPC_R_Diag_1 * rMPC_U_3_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_3_1);
rMPC_U_3_1 := rMPC_U_3_1 - (rMPC_AlphaPGD * rMPC_Grad_3_1);

rMPC_Grad_3_2 :=
    (rB_1_2 * rMPC_Lambda_4_1)
  + (rB_2_2 * rMPC_Lambda_4_2)
  + (rB_3_2 * rMPC_Lambda_4_3)
  + (rB_4_2 * rMPC_Lambda_4_4)
  + (rB_5_2 * rMPC_Lambda_4_5)
  + (rB_6_2 * rMPC_Lambda_4_6)
  + (rB_7_2 * rMPC_Lambda_4_7)
  + (rB_8_2 * rMPC_Lambda_4_8)
  + (rMPC_R_Diag_2 * rMPC_U_3_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_3_2);
rMPC_U_3_2 := rMPC_U_3_2 - (rMPC_AlphaPGD * rMPC_Grad_3_2);

rMPC_Grad_3_3 :=
    (rB_1_3 * rMPC_Lambda_4_1)
  + (rB_2_3 * rMPC_Lambda_4_2)
  + (rB_3_3 * rMPC_Lambda_4_3)
  + (rB_4_3 * rMPC_Lambda_4_4)
  + (rB_5_3 * rMPC_Lambda_4_5)
  + (rB_6_3 * rMPC_Lambda_4_6)
  + (rB_7_3 * rMPC_Lambda_4_7)
  + (rB_8_3 * rMPC_Lambda_4_8)
  + (rMPC_R_Diag_3 * rMPC_U_3_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_3_3);
rMPC_U_3_3 := rMPC_U_3_3 - (rMPC_AlphaPGD * rMPC_Grad_3_3);

rMPC_Grad_3_4 :=
    (rB_1_4 * rMPC_Lambda_4_1)
  + (rB_2_4 * rMPC_Lambda_4_2)
  + (rB_3_4 * rMPC_Lambda_4_3)
  + (rB_4_4 * rMPC_Lambda_4_4)
  + (rB_5_4 * rMPC_Lambda_4_5)
  + (rB_6_4 * rMPC_Lambda_4_6)
  + (rB_7_4 * rMPC_Lambda_4_7)
  + (rB_8_4 * rMPC_Lambda_4_8)
  + (rMPC_R_Diag_4 * rMPC_U_3_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_3_4);
rMPC_U_3_4 := rMPC_U_3_4 - (rMPC_AlphaPGD * rMPC_Grad_3_4);

IF rMPC_U_3_1 < 0.0 THEN rMPC_U_3_1 := 0.0; ELSIF rMPC_U_3_1 > 1500.0 THEN rMPC_U_3_1 := 1500.0; END_IF;
IF rMPC_U_3_2 < 0.0 THEN rMPC_U_3_2 := 0.0; ELSIF rMPC_U_3_2 > 500.0 THEN rMPC_U_3_2 := 500.0; END_IF;
IF rMPC_U_3_3 < 0.0 THEN rMPC_U_3_3 := 0.0; ELSIF rMPC_U_3_3 > 200.0 THEN rMPC_U_3_3 := 200.0; END_IF;
IF rMPC_U_3_4 < 0.0 THEN rMPC_U_3_4 := 0.0; ELSIF rMPC_U_3_4 > 800.0 THEN rMPC_U_3_4 := 800.0; END_IF;

(* Control Gradient & Step k = 4 *)
rMPC_Grad_4_1 :=
    (rB_1_1 * rMPC_Lambda_5_1)
  + (rB_2_1 * rMPC_Lambda_5_2)
  + (rB_3_1 * rMPC_Lambda_5_3)
  + (rB_4_1 * rMPC_Lambda_5_4)
  + (rB_5_1 * rMPC_Lambda_5_5)
  + (rB_6_1 * rMPC_Lambda_5_6)
  + (rB_7_1 * rMPC_Lambda_5_7)
  + (rB_8_1 * rMPC_Lambda_5_8)
  + (rMPC_R_Diag_1 * rMPC_U_4_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_4_1);
rMPC_U_4_1 := rMPC_U_4_1 - (rMPC_AlphaPGD * rMPC_Grad_4_1);

rMPC_Grad_4_2 :=
    (rB_1_2 * rMPC_Lambda_5_1)
  + (rB_2_2 * rMPC_Lambda_5_2)
  + (rB_3_2 * rMPC_Lambda_5_3)
  + (rB_4_2 * rMPC_Lambda_5_4)
  + (rB_5_2 * rMPC_Lambda_5_5)
  + (rB_6_2 * rMPC_Lambda_5_6)
  + (rB_7_2 * rMPC_Lambda_5_7)
  + (rB_8_2 * rMPC_Lambda_5_8)
  + (rMPC_R_Diag_2 * rMPC_U_4_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_4_2);
rMPC_U_4_2 := rMPC_U_4_2 - (rMPC_AlphaPGD * rMPC_Grad_4_2);

rMPC_Grad_4_3 :=
    (rB_1_3 * rMPC_Lambda_5_1)
  + (rB_2_3 * rMPC_Lambda_5_2)
  + (rB_3_3 * rMPC_Lambda_5_3)
  + (rB_4_3 * rMPC_Lambda_5_4)
  + (rB_5_3 * rMPC_Lambda_5_5)
  + (rB_6_3 * rMPC_Lambda_5_6)
  + (rB_7_3 * rMPC_Lambda_5_7)
  + (rB_8_3 * rMPC_Lambda_5_8)
  + (rMPC_R_Diag_3 * rMPC_U_4_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_4_3);
rMPC_U_4_3 := rMPC_U_4_3 - (rMPC_AlphaPGD * rMPC_Grad_4_3);

rMPC_Grad_4_4 :=
    (rB_1_4 * rMPC_Lambda_5_1)
  + (rB_2_4 * rMPC_Lambda_5_2)
  + (rB_3_4 * rMPC_Lambda_5_3)
  + (rB_4_4 * rMPC_Lambda_5_4)
  + (rB_5_4 * rMPC_Lambda_5_5)
  + (rB_6_4 * rMPC_Lambda_5_6)
  + (rB_7_4 * rMPC_Lambda_5_7)
  + (rB_8_4 * rMPC_Lambda_5_8)
  + (rMPC_R_Diag_4 * rMPC_U_4_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_4_4);
rMPC_U_4_4 := rMPC_U_4_4 - (rMPC_AlphaPGD * rMPC_Grad_4_4);

IF rMPC_U_4_1 < 0.0 THEN rMPC_U_4_1 := 0.0; ELSIF rMPC_U_4_1 > 1500.0 THEN rMPC_U_4_1 := 1500.0; END_IF;
IF rMPC_U_4_2 < 0.0 THEN rMPC_U_4_2 := 0.0; ELSIF rMPC_U_4_2 > 500.0 THEN rMPC_U_4_2 := 500.0; END_IF;
IF rMPC_U_4_3 < 0.0 THEN rMPC_U_4_3 := 0.0; ELSIF rMPC_U_4_3 > 200.0 THEN rMPC_U_4_3 := 200.0; END_IF;
IF rMPC_U_4_4 < 0.0 THEN rMPC_U_4_4 := 0.0; ELSIF rMPC_U_4_4 > 800.0 THEN rMPC_U_4_4 := 800.0; END_IF;

(* Control Gradient & Step k = 5 *)
rMPC_Grad_5_1 :=
    (rB_1_1 * rMPC_Lambda_6_1)
  + (rB_2_1 * rMPC_Lambda_6_2)
  + (rB_3_1 * rMPC_Lambda_6_3)
  + (rB_4_1 * rMPC_Lambda_6_4)
  + (rB_5_1 * rMPC_Lambda_6_5)
  + (rB_6_1 * rMPC_Lambda_6_6)
  + (rB_7_1 * rMPC_Lambda_6_7)
  + (rB_8_1 * rMPC_Lambda_6_8)
  + (rMPC_R_Diag_1 * rMPC_U_5_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_5_1);
rMPC_U_5_1 := rMPC_U_5_1 - (rMPC_AlphaPGD * rMPC_Grad_5_1);

rMPC_Grad_5_2 :=
    (rB_1_2 * rMPC_Lambda_6_1)
  + (rB_2_2 * rMPC_Lambda_6_2)
  + (rB_3_2 * rMPC_Lambda_6_3)
  + (rB_4_2 * rMPC_Lambda_6_4)
  + (rB_5_2 * rMPC_Lambda_6_5)
  + (rB_6_2 * rMPC_Lambda_6_6)
  + (rB_7_2 * rMPC_Lambda_6_7)
  + (rB_8_2 * rMPC_Lambda_6_8)
  + (rMPC_R_Diag_2 * rMPC_U_5_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_5_2);
rMPC_U_5_2 := rMPC_U_5_2 - (rMPC_AlphaPGD * rMPC_Grad_5_2);

rMPC_Grad_5_3 :=
    (rB_1_3 * rMPC_Lambda_6_1)
  + (rB_2_3 * rMPC_Lambda_6_2)
  + (rB_3_3 * rMPC_Lambda_6_3)
  + (rB_4_3 * rMPC_Lambda_6_4)
  + (rB_5_3 * rMPC_Lambda_6_5)
  + (rB_6_3 * rMPC_Lambda_6_6)
  + (rB_7_3 * rMPC_Lambda_6_7)
  + (rB_8_3 * rMPC_Lambda_6_8)
  + (rMPC_R_Diag_3 * rMPC_U_5_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_5_3);
rMPC_U_5_3 := rMPC_U_5_3 - (rMPC_AlphaPGD * rMPC_Grad_5_3);

rMPC_Grad_5_4 :=
    (rB_1_4 * rMPC_Lambda_6_1)
  + (rB_2_4 * rMPC_Lambda_6_2)
  + (rB_3_4 * rMPC_Lambda_6_3)
  + (rB_4_4 * rMPC_Lambda_6_4)
  + (rB_5_4 * rMPC_Lambda_6_5)
  + (rB_6_4 * rMPC_Lambda_6_6)
  + (rB_7_4 * rMPC_Lambda_6_7)
  + (rB_8_4 * rMPC_Lambda_6_8)
  + (rMPC_R_Diag_4 * rMPC_U_5_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_5_4);
rMPC_U_5_4 := rMPC_U_5_4 - (rMPC_AlphaPGD * rMPC_Grad_5_4);

IF rMPC_U_5_1 < 0.0 THEN rMPC_U_5_1 := 0.0; ELSIF rMPC_U_5_1 > 1500.0 THEN rMPC_U_5_1 := 1500.0; END_IF;
IF rMPC_U_5_2 < 0.0 THEN rMPC_U_5_2 := 0.0; ELSIF rMPC_U_5_2 > 500.0 THEN rMPC_U_5_2 := 500.0; END_IF;
IF rMPC_U_5_3 < 0.0 THEN rMPC_U_5_3 := 0.0; ELSIF rMPC_U_5_3 > 200.0 THEN rMPC_U_5_3 := 200.0; END_IF;
IF rMPC_U_5_4 < 0.0 THEN rMPC_U_5_4 := 0.0; ELSIF rMPC_U_5_4 > 800.0 THEN rMPC_U_5_4 := 800.0; END_IF;

(* Control Gradient & Step k = 6 *)
rMPC_Grad_6_1 :=
    (rB_1_1 * rMPC_Lambda_7_1)
  + (rB_2_1 * rMPC_Lambda_7_2)
  + (rB_3_1 * rMPC_Lambda_7_3)
  + (rB_4_1 * rMPC_Lambda_7_4)
  + (rB_5_1 * rMPC_Lambda_7_5)
  + (rB_6_1 * rMPC_Lambda_7_6)
  + (rB_7_1 * rMPC_Lambda_7_7)
  + (rB_8_1 * rMPC_Lambda_7_8)
  + (rMPC_R_Diag_1 * rMPC_U_6_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_6_1);
rMPC_U_6_1 := rMPC_U_6_1 - (rMPC_AlphaPGD * rMPC_Grad_6_1);

rMPC_Grad_6_2 :=
    (rB_1_2 * rMPC_Lambda_7_1)
  + (rB_2_2 * rMPC_Lambda_7_2)
  + (rB_3_2 * rMPC_Lambda_7_3)
  + (rB_4_2 * rMPC_Lambda_7_4)
  + (rB_5_2 * rMPC_Lambda_7_5)
  + (rB_6_2 * rMPC_Lambda_7_6)
  + (rB_7_2 * rMPC_Lambda_7_7)
  + (rB_8_2 * rMPC_Lambda_7_8)
  + (rMPC_R_Diag_2 * rMPC_U_6_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_6_2);
rMPC_U_6_2 := rMPC_U_6_2 - (rMPC_AlphaPGD * rMPC_Grad_6_2);

rMPC_Grad_6_3 :=
    (rB_1_3 * rMPC_Lambda_7_1)
  + (rB_2_3 * rMPC_Lambda_7_2)
  + (rB_3_3 * rMPC_Lambda_7_3)
  + (rB_4_3 * rMPC_Lambda_7_4)
  + (rB_5_3 * rMPC_Lambda_7_5)
  + (rB_6_3 * rMPC_Lambda_7_6)
  + (rB_7_3 * rMPC_Lambda_7_7)
  + (rB_8_3 * rMPC_Lambda_7_8)
  + (rMPC_R_Diag_3 * rMPC_U_6_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_6_3);
rMPC_U_6_3 := rMPC_U_6_3 - (rMPC_AlphaPGD * rMPC_Grad_6_3);

rMPC_Grad_6_4 :=
    (rB_1_4 * rMPC_Lambda_7_1)
  + (rB_2_4 * rMPC_Lambda_7_2)
  + (rB_3_4 * rMPC_Lambda_7_3)
  + (rB_4_4 * rMPC_Lambda_7_4)
  + (rB_5_4 * rMPC_Lambda_7_5)
  + (rB_6_4 * rMPC_Lambda_7_6)
  + (rB_7_4 * rMPC_Lambda_7_7)
  + (rB_8_4 * rMPC_Lambda_7_8)
  + (rMPC_R_Diag_4 * rMPC_U_6_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_6_4);
rMPC_U_6_4 := rMPC_U_6_4 - (rMPC_AlphaPGD * rMPC_Grad_6_4);

IF rMPC_U_6_1 < 0.0 THEN rMPC_U_6_1 := 0.0; ELSIF rMPC_U_6_1 > 1500.0 THEN rMPC_U_6_1 := 1500.0; END_IF;
IF rMPC_U_6_2 < 0.0 THEN rMPC_U_6_2 := 0.0; ELSIF rMPC_U_6_2 > 500.0 THEN rMPC_U_6_2 := 500.0; END_IF;
IF rMPC_U_6_3 < 0.0 THEN rMPC_U_6_3 := 0.0; ELSIF rMPC_U_6_3 > 200.0 THEN rMPC_U_6_3 := 200.0; END_IF;
IF rMPC_U_6_4 < 0.0 THEN rMPC_U_6_4 := 0.0; ELSIF rMPC_U_6_4 > 800.0 THEN rMPC_U_6_4 := 800.0; END_IF;

(* Control Gradient & Step k = 7 *)
rMPC_Grad_7_1 :=
    (rB_1_1 * rMPC_Lambda_8_1)
  + (rB_2_1 * rMPC_Lambda_8_2)
  + (rB_3_1 * rMPC_Lambda_8_3)
  + (rB_4_1 * rMPC_Lambda_8_4)
  + (rB_5_1 * rMPC_Lambda_8_5)
  + (rB_6_1 * rMPC_Lambda_8_6)
  + (rB_7_1 * rMPC_Lambda_8_7)
  + (rB_8_1 * rMPC_Lambda_8_8)
  + (rMPC_R_Diag_1 * rMPC_U_7_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_7_1);
rMPC_U_7_1 := rMPC_U_7_1 - (rMPC_AlphaPGD * rMPC_Grad_7_1);

rMPC_Grad_7_2 :=
    (rB_1_2 * rMPC_Lambda_8_1)
  + (rB_2_2 * rMPC_Lambda_8_2)
  + (rB_3_2 * rMPC_Lambda_8_3)
  + (rB_4_2 * rMPC_Lambda_8_4)
  + (rB_5_2 * rMPC_Lambda_8_5)
  + (rB_6_2 * rMPC_Lambda_8_6)
  + (rB_7_2 * rMPC_Lambda_8_7)
  + (rB_8_2 * rMPC_Lambda_8_8)
  + (rMPC_R_Diag_2 * rMPC_U_7_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_7_2);
rMPC_U_7_2 := rMPC_U_7_2 - (rMPC_AlphaPGD * rMPC_Grad_7_2);

rMPC_Grad_7_3 :=
    (rB_1_3 * rMPC_Lambda_8_1)
  + (rB_2_3 * rMPC_Lambda_8_2)
  + (rB_3_3 * rMPC_Lambda_8_3)
  + (rB_4_3 * rMPC_Lambda_8_4)
  + (rB_5_3 * rMPC_Lambda_8_5)
  + (rB_6_3 * rMPC_Lambda_8_6)
  + (rB_7_3 * rMPC_Lambda_8_7)
  + (rB_8_3 * rMPC_Lambda_8_8)
  + (rMPC_R_Diag_3 * rMPC_U_7_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_7_3);
rMPC_U_7_3 := rMPC_U_7_3 - (rMPC_AlphaPGD * rMPC_Grad_7_3);

rMPC_Grad_7_4 :=
    (rB_1_4 * rMPC_Lambda_8_1)
  + (rB_2_4 * rMPC_Lambda_8_2)
  + (rB_3_4 * rMPC_Lambda_8_3)
  + (rB_4_4 * rMPC_Lambda_8_4)
  + (rB_5_4 * rMPC_Lambda_8_5)
  + (rB_6_4 * rMPC_Lambda_8_6)
  + (rB_7_4 * rMPC_Lambda_8_7)
  + (rB_8_4 * rMPC_Lambda_8_8)
  + (rMPC_R_Diag_4 * rMPC_U_7_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_7_4);
rMPC_U_7_4 := rMPC_U_7_4 - (rMPC_AlphaPGD * rMPC_Grad_7_4);

IF rMPC_U_7_1 < 0.0 THEN rMPC_U_7_1 := 0.0; ELSIF rMPC_U_7_1 > 1500.0 THEN rMPC_U_7_1 := 1500.0; END_IF;
IF rMPC_U_7_2 < 0.0 THEN rMPC_U_7_2 := 0.0; ELSIF rMPC_U_7_2 > 500.0 THEN rMPC_U_7_2 := 500.0; END_IF;
IF rMPC_U_7_3 < 0.0 THEN rMPC_U_7_3 := 0.0; ELSIF rMPC_U_7_3 > 200.0 THEN rMPC_U_7_3 := 200.0; END_IF;
IF rMPC_U_7_4 < 0.0 THEN rMPC_U_7_4 := 0.0; ELSIF rMPC_U_7_4 > 800.0 THEN rMPC_U_7_4 := 800.0; END_IF;

(* ========================================================================= *)
(* MPC PGD ITERATION 2: FINE RESOLUTION CONVERGENCE RECURSION                *)
(* ========================================================================= *)
(* Step 4.2.1: Re-Forward State Trajectory Prediction (Iteration 2) *)
(* --- Horizon Re-Forward Prediction Step k = 0 -> 1 --- *)
rMPC_X_1_1 :=
    (rA_1_1 * rMPC_X_0_1)
  + (rA_1_2 * rMPC_X_0_2)
  + (rA_1_3 * rMPC_X_0_3)
  + (rA_1_4 * rMPC_X_0_4)
  + (rA_1_5 * rMPC_X_0_5)
  + (rA_1_6 * rMPC_X_0_6)
  + (rA_1_7 * rMPC_X_0_7)
  + (rA_1_8 * rMPC_X_0_8)
  + (rB_1_1 * rMPC_U_0_1)
  + (rB_1_2 * rMPC_U_0_2)
  + (rB_1_3 * rMPC_U_0_3)
  + (rB_1_4 * rMPC_U_0_4);
rMPC_X_1_2 :=
    (rA_2_1 * rMPC_X_0_1)
  + (rA_2_2 * rMPC_X_0_2)
  + (rA_2_3 * rMPC_X_0_3)
  + (rA_2_4 * rMPC_X_0_4)
  + (rA_2_5 * rMPC_X_0_5)
  + (rA_2_6 * rMPC_X_0_6)
  + (rA_2_7 * rMPC_X_0_7)
  + (rA_2_8 * rMPC_X_0_8)
  + (rB_2_1 * rMPC_U_0_1)
  + (rB_2_2 * rMPC_U_0_2)
  + (rB_2_3 * rMPC_U_0_3)
  + (rB_2_4 * rMPC_U_0_4);
rMPC_X_1_3 :=
    (rA_3_1 * rMPC_X_0_1)
  + (rA_3_2 * rMPC_X_0_2)
  + (rA_3_3 * rMPC_X_0_3)
  + (rA_3_4 * rMPC_X_0_4)
  + (rA_3_5 * rMPC_X_0_5)
  + (rA_3_6 * rMPC_X_0_6)
  + (rA_3_7 * rMPC_X_0_7)
  + (rA_3_8 * rMPC_X_0_8)
  + (rB_3_1 * rMPC_U_0_1)
  + (rB_3_2 * rMPC_U_0_2)
  + (rB_3_3 * rMPC_U_0_3)
  + (rB_3_4 * rMPC_U_0_4);
rMPC_X_1_4 :=
    (rA_4_1 * rMPC_X_0_1)
  + (rA_4_2 * rMPC_X_0_2)
  + (rA_4_3 * rMPC_X_0_3)
  + (rA_4_4 * rMPC_X_0_4)
  + (rA_4_5 * rMPC_X_0_5)
  + (rA_4_6 * rMPC_X_0_6)
  + (rA_4_7 * rMPC_X_0_7)
  + (rA_4_8 * rMPC_X_0_8)
  + (rB_4_1 * rMPC_U_0_1)
  + (rB_4_2 * rMPC_U_0_2)
  + (rB_4_3 * rMPC_U_0_3)
  + (rB_4_4 * rMPC_U_0_4);
rMPC_X_1_5 :=
    (rA_5_1 * rMPC_X_0_1)
  + (rA_5_2 * rMPC_X_0_2)
  + (rA_5_3 * rMPC_X_0_3)
  + (rA_5_4 * rMPC_X_0_4)
  + (rA_5_5 * rMPC_X_0_5)
  + (rA_5_6 * rMPC_X_0_6)
  + (rA_5_7 * rMPC_X_0_7)
  + (rA_5_8 * rMPC_X_0_8)
  + (rB_5_1 * rMPC_U_0_1)
  + (rB_5_2 * rMPC_U_0_2)
  + (rB_5_3 * rMPC_U_0_3)
  + (rB_5_4 * rMPC_U_0_4);
rMPC_X_1_6 :=
    (rA_6_1 * rMPC_X_0_1)
  + (rA_6_2 * rMPC_X_0_2)
  + (rA_6_3 * rMPC_X_0_3)
  + (rA_6_4 * rMPC_X_0_4)
  + (rA_6_5 * rMPC_X_0_5)
  + (rA_6_6 * rMPC_X_0_6)
  + (rA_6_7 * rMPC_X_0_7)
  + (rA_6_8 * rMPC_X_0_8)
  + (rB_6_1 * rMPC_U_0_1)
  + (rB_6_2 * rMPC_U_0_2)
  + (rB_6_3 * rMPC_U_0_3)
  + (rB_6_4 * rMPC_U_0_4);
rMPC_X_1_7 :=
    (rA_7_1 * rMPC_X_0_1)
  + (rA_7_2 * rMPC_X_0_2)
  + (rA_7_3 * rMPC_X_0_3)
  + (rA_7_4 * rMPC_X_0_4)
  + (rA_7_5 * rMPC_X_0_5)
  + (rA_7_6 * rMPC_X_0_6)
  + (rA_7_7 * rMPC_X_0_7)
  + (rA_7_8 * rMPC_X_0_8)
  + (rB_7_1 * rMPC_U_0_1)
  + (rB_7_2 * rMPC_U_0_2)
  + (rB_7_3 * rMPC_U_0_3)
  + (rB_7_4 * rMPC_U_0_4);
rMPC_X_1_8 :=
    (rA_8_1 * rMPC_X_0_1)
  + (rA_8_2 * rMPC_X_0_2)
  + (rA_8_3 * rMPC_X_0_3)
  + (rA_8_4 * rMPC_X_0_4)
  + (rA_8_5 * rMPC_X_0_5)
  + (rA_8_6 * rMPC_X_0_6)
  + (rA_8_7 * rMPC_X_0_7)
  + (rA_8_8 * rMPC_X_0_8)
  + (rB_8_1 * rMPC_U_0_1)
  + (rB_8_2 * rMPC_U_0_2)
  + (rB_8_3 * rMPC_U_0_3)
  + (rB_8_4 * rMPC_U_0_4);

(* --- Horizon Re-Forward Prediction Step k = 1 -> 2 --- *)
rMPC_X_2_1 :=
    (rA_1_1 * rMPC_X_1_1)
  + (rA_1_2 * rMPC_X_1_2)
  + (rA_1_3 * rMPC_X_1_3)
  + (rA_1_4 * rMPC_X_1_4)
  + (rA_1_5 * rMPC_X_1_5)
  + (rA_1_6 * rMPC_X_1_6)
  + (rA_1_7 * rMPC_X_1_7)
  + (rA_1_8 * rMPC_X_1_8)
  + (rB_1_1 * rMPC_U_1_1)
  + (rB_1_2 * rMPC_U_1_2)
  + (rB_1_3 * rMPC_U_1_3)
  + (rB_1_4 * rMPC_U_1_4);
rMPC_X_2_2 :=
    (rA_2_1 * rMPC_X_1_1)
  + (rA_2_2 * rMPC_X_1_2)
  + (rA_2_3 * rMPC_X_1_3)
  + (rA_2_4 * rMPC_X_1_4)
  + (rA_2_5 * rMPC_X_1_5)
  + (rA_2_6 * rMPC_X_1_6)
  + (rA_2_7 * rMPC_X_1_7)
  + (rA_2_8 * rMPC_X_1_8)
  + (rB_2_1 * rMPC_U_1_1)
  + (rB_2_2 * rMPC_U_1_2)
  + (rB_2_3 * rMPC_U_1_3)
  + (rB_2_4 * rMPC_U_1_4);
rMPC_X_2_3 :=
    (rA_3_1 * rMPC_X_1_1)
  + (rA_3_2 * rMPC_X_1_2)
  + (rA_3_3 * rMPC_X_1_3)
  + (rA_3_4 * rMPC_X_1_4)
  + (rA_3_5 * rMPC_X_1_5)
  + (rA_3_6 * rMPC_X_1_6)
  + (rA_3_7 * rMPC_X_1_7)
  + (rA_3_8 * rMPC_X_1_8)
  + (rB_3_1 * rMPC_U_1_1)
  + (rB_3_2 * rMPC_U_1_2)
  + (rB_3_3 * rMPC_U_1_3)
  + (rB_3_4 * rMPC_U_1_4);
rMPC_X_2_4 :=
    (rA_4_1 * rMPC_X_1_1)
  + (rA_4_2 * rMPC_X_1_2)
  + (rA_4_3 * rMPC_X_1_3)
  + (rA_4_4 * rMPC_X_1_4)
  + (rA_4_5 * rMPC_X_1_5)
  + (rA_4_6 * rMPC_X_1_6)
  + (rA_4_7 * rMPC_X_1_7)
  + (rA_4_8 * rMPC_X_1_8)
  + (rB_4_1 * rMPC_U_1_1)
  + (rB_4_2 * rMPC_U_1_2)
  + (rB_4_3 * rMPC_U_1_3)
  + (rB_4_4 * rMPC_U_1_4);
rMPC_X_2_5 :=
    (rA_5_1 * rMPC_X_1_1)
  + (rA_5_2 * rMPC_X_1_2)
  + (rA_5_3 * rMPC_X_1_3)
  + (rA_5_4 * rMPC_X_1_4)
  + (rA_5_5 * rMPC_X_1_5)
  + (rA_5_6 * rMPC_X_1_6)
  + (rA_5_7 * rMPC_X_1_7)
  + (rA_5_8 * rMPC_X_1_8)
  + (rB_5_1 * rMPC_U_1_1)
  + (rB_5_2 * rMPC_U_1_2)
  + (rB_5_3 * rMPC_U_1_3)
  + (rB_5_4 * rMPC_U_1_4);
rMPC_X_2_6 :=
    (rA_6_1 * rMPC_X_1_1)
  + (rA_6_2 * rMPC_X_1_2)
  + (rA_6_3 * rMPC_X_1_3)
  + (rA_6_4 * rMPC_X_1_4)
  + (rA_6_5 * rMPC_X_1_5)
  + (rA_6_6 * rMPC_X_1_6)
  + (rA_6_7 * rMPC_X_1_7)
  + (rA_6_8 * rMPC_X_1_8)
  + (rB_6_1 * rMPC_U_1_1)
  + (rB_6_2 * rMPC_U_1_2)
  + (rB_6_3 * rMPC_U_1_3)
  + (rB_6_4 * rMPC_U_1_4);
rMPC_X_2_7 :=
    (rA_7_1 * rMPC_X_1_1)
  + (rA_7_2 * rMPC_X_1_2)
  + (rA_7_3 * rMPC_X_1_3)
  + (rA_7_4 * rMPC_X_1_4)
  + (rA_7_5 * rMPC_X_1_5)
  + (rA_7_6 * rMPC_X_1_6)
  + (rA_7_7 * rMPC_X_1_7)
  + (rA_7_8 * rMPC_X_1_8)
  + (rB_7_1 * rMPC_U_1_1)
  + (rB_7_2 * rMPC_U_1_2)
  + (rB_7_3 * rMPC_U_1_3)
  + (rB_7_4 * rMPC_U_1_4);
rMPC_X_2_8 :=
    (rA_8_1 * rMPC_X_1_1)
  + (rA_8_2 * rMPC_X_1_2)
  + (rA_8_3 * rMPC_X_1_3)
  + (rA_8_4 * rMPC_X_1_4)
  + (rA_8_5 * rMPC_X_1_5)
  + (rA_8_6 * rMPC_X_1_6)
  + (rA_8_7 * rMPC_X_1_7)
  + (rA_8_8 * rMPC_X_1_8)
  + (rB_8_1 * rMPC_U_1_1)
  + (rB_8_2 * rMPC_U_1_2)
  + (rB_8_3 * rMPC_U_1_3)
  + (rB_8_4 * rMPC_U_1_4);

(* --- Horizon Re-Forward Prediction Step k = 2 -> 3 --- *)
rMPC_X_3_1 :=
    (rA_1_1 * rMPC_X_2_1)
  + (rA_1_2 * rMPC_X_2_2)
  + (rA_1_3 * rMPC_X_2_3)
  + (rA_1_4 * rMPC_X_2_4)
  + (rA_1_5 * rMPC_X_2_5)
  + (rA_1_6 * rMPC_X_2_6)
  + (rA_1_7 * rMPC_X_2_7)
  + (rA_1_8 * rMPC_X_2_8)
  + (rB_1_1 * rMPC_U_2_1)
  + (rB_1_2 * rMPC_U_2_2)
  + (rB_1_3 * rMPC_U_2_3)
  + (rB_1_4 * rMPC_U_2_4);
rMPC_X_3_2 :=
    (rA_2_1 * rMPC_X_2_1)
  + (rA_2_2 * rMPC_X_2_2)
  + (rA_2_3 * rMPC_X_2_3)
  + (rA_2_4 * rMPC_X_2_4)
  + (rA_2_5 * rMPC_X_2_5)
  + (rA_2_6 * rMPC_X_2_6)
  + (rA_2_7 * rMPC_X_2_7)
  + (rA_2_8 * rMPC_X_2_8)
  + (rB_2_1 * rMPC_U_2_1)
  + (rB_2_2 * rMPC_U_2_2)
  + (rB_2_3 * rMPC_U_2_3)
  + (rB_2_4 * rMPC_U_2_4);
rMPC_X_3_3 :=
    (rA_3_1 * rMPC_X_2_1)
  + (rA_3_2 * rMPC_X_2_2)
  + (rA_3_3 * rMPC_X_2_3)
  + (rA_3_4 * rMPC_X_2_4)
  + (rA_3_5 * rMPC_X_2_5)
  + (rA_3_6 * rMPC_X_2_6)
  + (rA_3_7 * rMPC_X_2_7)
  + (rA_3_8 * rMPC_X_2_8)
  + (rB_3_1 * rMPC_U_2_1)
  + (rB_3_2 * rMPC_U_2_2)
  + (rB_3_3 * rMPC_U_2_3)
  + (rB_3_4 * rMPC_U_2_4);
rMPC_X_3_4 :=
    (rA_4_1 * rMPC_X_2_1)
  + (rA_4_2 * rMPC_X_2_2)
  + (rA_4_3 * rMPC_X_2_3)
  + (rA_4_4 * rMPC_X_2_4)
  + (rA_4_5 * rMPC_X_2_5)
  + (rA_4_6 * rMPC_X_2_6)
  + (rA_4_7 * rMPC_X_2_7)
  + (rA_4_8 * rMPC_X_2_8)
  + (rB_4_1 * rMPC_U_2_1)
  + (rB_4_2 * rMPC_U_2_2)
  + (rB_4_3 * rMPC_U_2_3)
  + (rB_4_4 * rMPC_U_2_4);
rMPC_X_3_5 :=
    (rA_5_1 * rMPC_X_2_1)
  + (rA_5_2 * rMPC_X_2_2)
  + (rA_5_3 * rMPC_X_2_3)
  + (rA_5_4 * rMPC_X_2_4)
  + (rA_5_5 * rMPC_X_2_5)
  + (rA_5_6 * rMPC_X_2_6)
  + (rA_5_7 * rMPC_X_2_7)
  + (rA_5_8 * rMPC_X_2_8)
  + (rB_5_1 * rMPC_U_2_1)
  + (rB_5_2 * rMPC_U_2_2)
  + (rB_5_3 * rMPC_U_2_3)
  + (rB_5_4 * rMPC_U_2_4);
rMPC_X_3_6 :=
    (rA_6_1 * rMPC_X_2_1)
  + (rA_6_2 * rMPC_X_2_2)
  + (rA_6_3 * rMPC_X_2_3)
  + (rA_6_4 * rMPC_X_2_4)
  + (rA_6_5 * rMPC_X_2_5)
  + (rA_6_6 * rMPC_X_2_6)
  + (rA_6_7 * rMPC_X_2_7)
  + (rA_6_8 * rMPC_X_2_8)
  + (rB_6_1 * rMPC_U_2_1)
  + (rB_6_2 * rMPC_U_2_2)
  + (rB_6_3 * rMPC_U_2_3)
  + (rB_6_4 * rMPC_U_2_4);
rMPC_X_3_7 :=
    (rA_7_1 * rMPC_X_2_1)
  + (rA_7_2 * rMPC_X_2_2)
  + (rA_7_3 * rMPC_X_2_3)
  + (rA_7_4 * rMPC_X_2_4)
  + (rA_7_5 * rMPC_X_2_5)
  + (rA_7_6 * rMPC_X_2_6)
  + (rA_7_7 * rMPC_X_2_7)
  + (rA_7_8 * rMPC_X_2_8)
  + (rB_7_1 * rMPC_U_2_1)
  + (rB_7_2 * rMPC_U_2_2)
  + (rB_7_3 * rMPC_U_2_3)
  + (rB_7_4 * rMPC_U_2_4);
rMPC_X_3_8 :=
    (rA_8_1 * rMPC_X_2_1)
  + (rA_8_2 * rMPC_X_2_2)
  + (rA_8_3 * rMPC_X_2_3)
  + (rA_8_4 * rMPC_X_2_4)
  + (rA_8_5 * rMPC_X_2_5)
  + (rA_8_6 * rMPC_X_2_6)
  + (rA_8_7 * rMPC_X_2_7)
  + (rA_8_8 * rMPC_X_2_8)
  + (rB_8_1 * rMPC_U_2_1)
  + (rB_8_2 * rMPC_U_2_2)
  + (rB_8_3 * rMPC_U_2_3)
  + (rB_8_4 * rMPC_U_2_4);

(* --- Horizon Re-Forward Prediction Step k = 3 -> 4 --- *)
rMPC_X_4_1 :=
    (rA_1_1 * rMPC_X_3_1)
  + (rA_1_2 * rMPC_X_3_2)
  + (rA_1_3 * rMPC_X_3_3)
  + (rA_1_4 * rMPC_X_3_4)
  + (rA_1_5 * rMPC_X_3_5)
  + (rA_1_6 * rMPC_X_3_6)
  + (rA_1_7 * rMPC_X_3_7)
  + (rA_1_8 * rMPC_X_3_8)
  + (rB_1_1 * rMPC_U_3_1)
  + (rB_1_2 * rMPC_U_3_2)
  + (rB_1_3 * rMPC_U_3_3)
  + (rB_1_4 * rMPC_U_3_4);
rMPC_X_4_2 :=
    (rA_2_1 * rMPC_X_3_1)
  + (rA_2_2 * rMPC_X_3_2)
  + (rA_2_3 * rMPC_X_3_3)
  + (rA_2_4 * rMPC_X_3_4)
  + (rA_2_5 * rMPC_X_3_5)
  + (rA_2_6 * rMPC_X_3_6)
  + (rA_2_7 * rMPC_X_3_7)
  + (rA_2_8 * rMPC_X_3_8)
  + (rB_2_1 * rMPC_U_3_1)
  + (rB_2_2 * rMPC_U_3_2)
  + (rB_2_3 * rMPC_U_3_3)
  + (rB_2_4 * rMPC_U_3_4);
rMPC_X_4_3 :=
    (rA_3_1 * rMPC_X_3_1)
  + (rA_3_2 * rMPC_X_3_2)
  + (rA_3_3 * rMPC_X_3_3)
  + (rA_3_4 * rMPC_X_3_4)
  + (rA_3_5 * rMPC_X_3_5)
  + (rA_3_6 * rMPC_X_3_6)
  + (rA_3_7 * rMPC_X_3_7)
  + (rA_3_8 * rMPC_X_3_8)
  + (rB_3_1 * rMPC_U_3_1)
  + (rB_3_2 * rMPC_U_3_2)
  + (rB_3_3 * rMPC_U_3_3)
  + (rB_3_4 * rMPC_U_3_4);
rMPC_X_4_4 :=
    (rA_4_1 * rMPC_X_3_1)
  + (rA_4_2 * rMPC_X_3_2)
  + (rA_4_3 * rMPC_X_3_3)
  + (rA_4_4 * rMPC_X_3_4)
  + (rA_4_5 * rMPC_X_3_5)
  + (rA_4_6 * rMPC_X_3_6)
  + (rA_4_7 * rMPC_X_3_7)
  + (rA_4_8 * rMPC_X_3_8)
  + (rB_4_1 * rMPC_U_3_1)
  + (rB_4_2 * rMPC_U_3_2)
  + (rB_4_3 * rMPC_U_3_3)
  + (rB_4_4 * rMPC_U_3_4);
rMPC_X_4_5 :=
    (rA_5_1 * rMPC_X_3_1)
  + (rA_5_2 * rMPC_X_3_2)
  + (rA_5_3 * rMPC_X_3_3)
  + (rA_5_4 * rMPC_X_3_4)
  + (rA_5_5 * rMPC_X_3_5)
  + (rA_5_6 * rMPC_X_3_6)
  + (rA_5_7 * rMPC_X_3_7)
  + (rA_5_8 * rMPC_X_3_8)
  + (rB_5_1 * rMPC_U_3_1)
  + (rB_5_2 * rMPC_U_3_2)
  + (rB_5_3 * rMPC_U_3_3)
  + (rB_5_4 * rMPC_U_3_4);
rMPC_X_4_6 :=
    (rA_6_1 * rMPC_X_3_1)
  + (rA_6_2 * rMPC_X_3_2)
  + (rA_6_3 * rMPC_X_3_3)
  + (rA_6_4 * rMPC_X_3_4)
  + (rA_6_5 * rMPC_X_3_5)
  + (rA_6_6 * rMPC_X_3_6)
  + (rA_6_7 * rMPC_X_3_7)
  + (rA_6_8 * rMPC_X_3_8)
  + (rB_6_1 * rMPC_U_3_1)
  + (rB_6_2 * rMPC_U_3_2)
  + (rB_6_3 * rMPC_U_3_3)
  + (rB_6_4 * rMPC_U_3_4);
rMPC_X_4_7 :=
    (rA_7_1 * rMPC_X_3_1)
  + (rA_7_2 * rMPC_X_3_2)
  + (rA_7_3 * rMPC_X_3_3)
  + (rA_7_4 * rMPC_X_3_4)
  + (rA_7_5 * rMPC_X_3_5)
  + (rA_7_6 * rMPC_X_3_6)
  + (rA_7_7 * rMPC_X_3_7)
  + (rA_7_8 * rMPC_X_3_8)
  + (rB_7_1 * rMPC_U_3_1)
  + (rB_7_2 * rMPC_U_3_2)
  + (rB_7_3 * rMPC_U_3_3)
  + (rB_7_4 * rMPC_U_3_4);
rMPC_X_4_8 :=
    (rA_8_1 * rMPC_X_3_1)
  + (rA_8_2 * rMPC_X_3_2)
  + (rA_8_3 * rMPC_X_3_3)
  + (rA_8_4 * rMPC_X_3_4)
  + (rA_8_5 * rMPC_X_3_5)
  + (rA_8_6 * rMPC_X_3_6)
  + (rA_8_7 * rMPC_X_3_7)
  + (rA_8_8 * rMPC_X_3_8)
  + (rB_8_1 * rMPC_U_3_1)
  + (rB_8_2 * rMPC_U_3_2)
  + (rB_8_3 * rMPC_U_3_3)
  + (rB_8_4 * rMPC_U_3_4);

(* --- Horizon Re-Forward Prediction Step k = 4 -> 5 --- *)
rMPC_X_5_1 :=
    (rA_1_1 * rMPC_X_4_1)
  + (rA_1_2 * rMPC_X_4_2)
  + (rA_1_3 * rMPC_X_4_3)
  + (rA_1_4 * rMPC_X_4_4)
  + (rA_1_5 * rMPC_X_4_5)
  + (rA_1_6 * rMPC_X_4_6)
  + (rA_1_7 * rMPC_X_4_7)
  + (rA_1_8 * rMPC_X_4_8)
  + (rB_1_1 * rMPC_U_4_1)
  + (rB_1_2 * rMPC_U_4_2)
  + (rB_1_3 * rMPC_U_4_3)
  + (rB_1_4 * rMPC_U_4_4);
rMPC_X_5_2 :=
    (rA_2_1 * rMPC_X_4_1)
  + (rA_2_2 * rMPC_X_4_2)
  + (rA_2_3 * rMPC_X_4_3)
  + (rA_2_4 * rMPC_X_4_4)
  + (rA_2_5 * rMPC_X_4_5)
  + (rA_2_6 * rMPC_X_4_6)
  + (rA_2_7 * rMPC_X_4_7)
  + (rA_2_8 * rMPC_X_4_8)
  + (rB_2_1 * rMPC_U_4_1)
  + (rB_2_2 * rMPC_U_4_2)
  + (rB_2_3 * rMPC_U_4_3)
  + (rB_2_4 * rMPC_U_4_4);
rMPC_X_5_3 :=
    (rA_3_1 * rMPC_X_4_1)
  + (rA_3_2 * rMPC_X_4_2)
  + (rA_3_3 * rMPC_X_4_3)
  + (rA_3_4 * rMPC_X_4_4)
  + (rA_3_5 * rMPC_X_4_5)
  + (rA_3_6 * rMPC_X_4_6)
  + (rA_3_7 * rMPC_X_4_7)
  + (rA_3_8 * rMPC_X_4_8)
  + (rB_3_1 * rMPC_U_4_1)
  + (rB_3_2 * rMPC_U_4_2)
  + (rB_3_3 * rMPC_U_4_3)
  + (rB_3_4 * rMPC_U_4_4);
rMPC_X_5_4 :=
    (rA_4_1 * rMPC_X_4_1)
  + (rA_4_2 * rMPC_X_4_2)
  + (rA_4_3 * rMPC_X_4_3)
  + (rA_4_4 * rMPC_X_4_4)
  + (rA_4_5 * rMPC_X_4_5)
  + (rA_4_6 * rMPC_X_4_6)
  + (rA_4_7 * rMPC_X_4_7)
  + (rA_4_8 * rMPC_X_4_8)
  + (rB_4_1 * rMPC_U_4_1)
  + (rB_4_2 * rMPC_U_4_2)
  + (rB_4_3 * rMPC_U_4_3)
  + (rB_4_4 * rMPC_U_4_4);
rMPC_X_5_5 :=
    (rA_5_1 * rMPC_X_4_1)
  + (rA_5_2 * rMPC_X_4_2)
  + (rA_5_3 * rMPC_X_4_3)
  + (rA_5_4 * rMPC_X_4_4)
  + (rA_5_5 * rMPC_X_4_5)
  + (rA_5_6 * rMPC_X_4_6)
  + (rA_5_7 * rMPC_X_4_7)
  + (rA_5_8 * rMPC_X_4_8)
  + (rB_5_1 * rMPC_U_4_1)
  + (rB_5_2 * rMPC_U_4_2)
  + (rB_5_3 * rMPC_U_4_3)
  + (rB_5_4 * rMPC_U_4_4);
rMPC_X_5_6 :=
    (rA_6_1 * rMPC_X_4_1)
  + (rA_6_2 * rMPC_X_4_2)
  + (rA_6_3 * rMPC_X_4_3)
  + (rA_6_4 * rMPC_X_4_4)
  + (rA_6_5 * rMPC_X_4_5)
  + (rA_6_6 * rMPC_X_4_6)
  + (rA_6_7 * rMPC_X_4_7)
  + (rA_6_8 * rMPC_X_4_8)
  + (rB_6_1 * rMPC_U_4_1)
  + (rB_6_2 * rMPC_U_4_2)
  + (rB_6_3 * rMPC_U_4_3)
  + (rB_6_4 * rMPC_U_4_4);
rMPC_X_5_7 :=
    (rA_7_1 * rMPC_X_4_1)
  + (rA_7_2 * rMPC_X_4_2)
  + (rA_7_3 * rMPC_X_4_3)
  + (rA_7_4 * rMPC_X_4_4)
  + (rA_7_5 * rMPC_X_4_5)
  + (rA_7_6 * rMPC_X_4_6)
  + (rA_7_7 * rMPC_X_4_7)
  + (rA_7_8 * rMPC_X_4_8)
  + (rB_7_1 * rMPC_U_4_1)
  + (rB_7_2 * rMPC_U_4_2)
  + (rB_7_3 * rMPC_U_4_3)
  + (rB_7_4 * rMPC_U_4_4);
rMPC_X_5_8 :=
    (rA_8_1 * rMPC_X_4_1)
  + (rA_8_2 * rMPC_X_4_2)
  + (rA_8_3 * rMPC_X_4_3)
  + (rA_8_4 * rMPC_X_4_4)
  + (rA_8_5 * rMPC_X_4_5)
  + (rA_8_6 * rMPC_X_4_6)
  + (rA_8_7 * rMPC_X_4_7)
  + (rA_8_8 * rMPC_X_4_8)
  + (rB_8_1 * rMPC_U_4_1)
  + (rB_8_2 * rMPC_U_4_2)
  + (rB_8_3 * rMPC_U_4_3)
  + (rB_8_4 * rMPC_U_4_4);

(* --- Horizon Re-Forward Prediction Step k = 5 -> 6 --- *)
rMPC_X_6_1 :=
    (rA_1_1 * rMPC_X_5_1)
  + (rA_1_2 * rMPC_X_5_2)
  + (rA_1_3 * rMPC_X_5_3)
  + (rA_1_4 * rMPC_X_5_4)
  + (rA_1_5 * rMPC_X_5_5)
  + (rA_1_6 * rMPC_X_5_6)
  + (rA_1_7 * rMPC_X_5_7)
  + (rA_1_8 * rMPC_X_5_8)
  + (rB_1_1 * rMPC_U_5_1)
  + (rB_1_2 * rMPC_U_5_2)
  + (rB_1_3 * rMPC_U_5_3)
  + (rB_1_4 * rMPC_U_5_4);
rMPC_X_6_2 :=
    (rA_2_1 * rMPC_X_5_1)
  + (rA_2_2 * rMPC_X_5_2)
  + (rA_2_3 * rMPC_X_5_3)
  + (rA_2_4 * rMPC_X_5_4)
  + (rA_2_5 * rMPC_X_5_5)
  + (rA_2_6 * rMPC_X_5_6)
  + (rA_2_7 * rMPC_X_5_7)
  + (rA_2_8 * rMPC_X_5_8)
  + (rB_2_1 * rMPC_U_5_1)
  + (rB_2_2 * rMPC_U_5_2)
  + (rB_2_3 * rMPC_U_5_3)
  + (rB_2_4 * rMPC_U_5_4);
rMPC_X_6_3 :=
    (rA_3_1 * rMPC_X_5_1)
  + (rA_3_2 * rMPC_X_5_2)
  + (rA_3_3 * rMPC_X_5_3)
  + (rA_3_4 * rMPC_X_5_4)
  + (rA_3_5 * rMPC_X_5_5)
  + (rA_3_6 * rMPC_X_5_6)
  + (rA_3_7 * rMPC_X_5_7)
  + (rA_3_8 * rMPC_X_5_8)
  + (rB_3_1 * rMPC_U_5_1)
  + (rB_3_2 * rMPC_U_5_2)
  + (rB_3_3 * rMPC_U_5_3)
  + (rB_3_4 * rMPC_U_5_4);
rMPC_X_6_4 :=
    (rA_4_1 * rMPC_X_5_1)
  + (rA_4_2 * rMPC_X_5_2)
  + (rA_4_3 * rMPC_X_5_3)
  + (rA_4_4 * rMPC_X_5_4)
  + (rA_4_5 * rMPC_X_5_5)
  + (rA_4_6 * rMPC_X_5_6)
  + (rA_4_7 * rMPC_X_5_7)
  + (rA_4_8 * rMPC_X_5_8)
  + (rB_4_1 * rMPC_U_5_1)
  + (rB_4_2 * rMPC_U_5_2)
  + (rB_4_3 * rMPC_U_5_3)
  + (rB_4_4 * rMPC_U_5_4);
rMPC_X_6_5 :=
    (rA_5_1 * rMPC_X_5_1)
  + (rA_5_2 * rMPC_X_5_2)
  + (rA_5_3 * rMPC_X_5_3)
  + (rA_5_4 * rMPC_X_5_4)
  + (rA_5_5 * rMPC_X_5_5)
  + (rA_5_6 * rMPC_X_5_6)
  + (rA_5_7 * rMPC_X_5_7)
  + (rA_5_8 * rMPC_X_5_8)
  + (rB_5_1 * rMPC_U_5_1)
  + (rB_5_2 * rMPC_U_5_2)
  + (rB_5_3 * rMPC_U_5_3)
  + (rB_5_4 * rMPC_U_5_4);
rMPC_X_6_6 :=
    (rA_6_1 * rMPC_X_5_1)
  + (rA_6_2 * rMPC_X_5_2)
  + (rA_6_3 * rMPC_X_5_3)
  + (rA_6_4 * rMPC_X_5_4)
  + (rA_6_5 * rMPC_X_5_5)
  + (rA_6_6 * rMPC_X_5_6)
  + (rA_6_7 * rMPC_X_5_7)
  + (rA_6_8 * rMPC_X_5_8)
  + (rB_6_1 * rMPC_U_5_1)
  + (rB_6_2 * rMPC_U_5_2)
  + (rB_6_3 * rMPC_U_5_3)
  + (rB_6_4 * rMPC_U_5_4);
rMPC_X_6_7 :=
    (rA_7_1 * rMPC_X_5_1)
  + (rA_7_2 * rMPC_X_5_2)
  + (rA_7_3 * rMPC_X_5_3)
  + (rA_7_4 * rMPC_X_5_4)
  + (rA_7_5 * rMPC_X_5_5)
  + (rA_7_6 * rMPC_X_5_6)
  + (rA_7_7 * rMPC_X_5_7)
  + (rA_7_8 * rMPC_X_5_8)
  + (rB_7_1 * rMPC_U_5_1)
  + (rB_7_2 * rMPC_U_5_2)
  + (rB_7_3 * rMPC_U_5_3)
  + (rB_7_4 * rMPC_U_5_4);
rMPC_X_6_8 :=
    (rA_8_1 * rMPC_X_5_1)
  + (rA_8_2 * rMPC_X_5_2)
  + (rA_8_3 * rMPC_X_5_3)
  + (rA_8_4 * rMPC_X_5_4)
  + (rA_8_5 * rMPC_X_5_5)
  + (rA_8_6 * rMPC_X_5_6)
  + (rA_8_7 * rMPC_X_5_7)
  + (rA_8_8 * rMPC_X_5_8)
  + (rB_8_1 * rMPC_U_5_1)
  + (rB_8_2 * rMPC_U_5_2)
  + (rB_8_3 * rMPC_U_5_3)
  + (rB_8_4 * rMPC_U_5_4);

(* --- Horizon Re-Forward Prediction Step k = 6 -> 7 --- *)
rMPC_X_7_1 :=
    (rA_1_1 * rMPC_X_6_1)
  + (rA_1_2 * rMPC_X_6_2)
  + (rA_1_3 * rMPC_X_6_3)
  + (rA_1_4 * rMPC_X_6_4)
  + (rA_1_5 * rMPC_X_6_5)
  + (rA_1_6 * rMPC_X_6_6)
  + (rA_1_7 * rMPC_X_6_7)
  + (rA_1_8 * rMPC_X_6_8)
  + (rB_1_1 * rMPC_U_6_1)
  + (rB_1_2 * rMPC_U_6_2)
  + (rB_1_3 * rMPC_U_6_3)
  + (rB_1_4 * rMPC_U_6_4);
rMPC_X_7_2 :=
    (rA_2_1 * rMPC_X_6_1)
  + (rA_2_2 * rMPC_X_6_2)
  + (rA_2_3 * rMPC_X_6_3)
  + (rA_2_4 * rMPC_X_6_4)
  + (rA_2_5 * rMPC_X_6_5)
  + (rA_2_6 * rMPC_X_6_6)
  + (rA_2_7 * rMPC_X_6_7)
  + (rA_2_8 * rMPC_X_6_8)
  + (rB_2_1 * rMPC_U_6_1)
  + (rB_2_2 * rMPC_U_6_2)
  + (rB_2_3 * rMPC_U_6_3)
  + (rB_2_4 * rMPC_U_6_4);
rMPC_X_7_3 :=
    (rA_3_1 * rMPC_X_6_1)
  + (rA_3_2 * rMPC_X_6_2)
  + (rA_3_3 * rMPC_X_6_3)
  + (rA_3_4 * rMPC_X_6_4)
  + (rA_3_5 * rMPC_X_6_5)
  + (rA_3_6 * rMPC_X_6_6)
  + (rA_3_7 * rMPC_X_6_7)
  + (rA_3_8 * rMPC_X_6_8)
  + (rB_3_1 * rMPC_U_6_1)
  + (rB_3_2 * rMPC_U_6_2)
  + (rB_3_3 * rMPC_U_6_3)
  + (rB_3_4 * rMPC_U_6_4);
rMPC_X_7_4 :=
    (rA_4_1 * rMPC_X_6_1)
  + (rA_4_2 * rMPC_X_6_2)
  + (rA_4_3 * rMPC_X_6_3)
  + (rA_4_4 * rMPC_X_6_4)
  + (rA_4_5 * rMPC_X_6_5)
  + (rA_4_6 * rMPC_X_6_6)
  + (rA_4_7 * rMPC_X_6_7)
  + (rA_4_8 * rMPC_X_6_8)
  + (rB_4_1 * rMPC_U_6_1)
  + (rB_4_2 * rMPC_U_6_2)
  + (rB_4_3 * rMPC_U_6_3)
  + (rB_4_4 * rMPC_U_6_4);
rMPC_X_7_5 :=
    (rA_5_1 * rMPC_X_6_1)
  + (rA_5_2 * rMPC_X_6_2)
  + (rA_5_3 * rMPC_X_6_3)
  + (rA_5_4 * rMPC_X_6_4)
  + (rA_5_5 * rMPC_X_6_5)
  + (rA_5_6 * rMPC_X_6_6)
  + (rA_5_7 * rMPC_X_6_7)
  + (rA_5_8 * rMPC_X_6_8)
  + (rB_5_1 * rMPC_U_6_1)
  + (rB_5_2 * rMPC_U_6_2)
  + (rB_5_3 * rMPC_U_6_3)
  + (rB_5_4 * rMPC_U_6_4);
rMPC_X_7_6 :=
    (rA_6_1 * rMPC_X_6_1)
  + (rA_6_2 * rMPC_X_6_2)
  + (rA_6_3 * rMPC_X_6_3)
  + (rA_6_4 * rMPC_X_6_4)
  + (rA_6_5 * rMPC_X_6_5)
  + (rA_6_6 * rMPC_X_6_6)
  + (rA_6_7 * rMPC_X_6_7)
  + (rA_6_8 * rMPC_X_6_8)
  + (rB_6_1 * rMPC_U_6_1)
  + (rB_6_2 * rMPC_U_6_2)
  + (rB_6_3 * rMPC_U_6_3)
  + (rB_6_4 * rMPC_U_6_4);
rMPC_X_7_7 :=
    (rA_7_1 * rMPC_X_6_1)
  + (rA_7_2 * rMPC_X_6_2)
  + (rA_7_3 * rMPC_X_6_3)
  + (rA_7_4 * rMPC_X_6_4)
  + (rA_7_5 * rMPC_X_6_5)
  + (rA_7_6 * rMPC_X_6_6)
  + (rA_7_7 * rMPC_X_6_7)
  + (rA_7_8 * rMPC_X_6_8)
  + (rB_7_1 * rMPC_U_6_1)
  + (rB_7_2 * rMPC_U_6_2)
  + (rB_7_3 * rMPC_U_6_3)
  + (rB_7_4 * rMPC_U_6_4);
rMPC_X_7_8 :=
    (rA_8_1 * rMPC_X_6_1)
  + (rA_8_2 * rMPC_X_6_2)
  + (rA_8_3 * rMPC_X_6_3)
  + (rA_8_4 * rMPC_X_6_4)
  + (rA_8_5 * rMPC_X_6_5)
  + (rA_8_6 * rMPC_X_6_6)
  + (rA_8_7 * rMPC_X_6_7)
  + (rA_8_8 * rMPC_X_6_8)
  + (rB_8_1 * rMPC_U_6_1)
  + (rB_8_2 * rMPC_U_6_2)
  + (rB_8_3 * rMPC_U_6_3)
  + (rB_8_4 * rMPC_U_6_4);

(* --- Horizon Re-Forward Prediction Step k = 7 -> 8 --- *)
rMPC_X_8_1 :=
    (rA_1_1 * rMPC_X_7_1)
  + (rA_1_2 * rMPC_X_7_2)
  + (rA_1_3 * rMPC_X_7_3)
  + (rA_1_4 * rMPC_X_7_4)
  + (rA_1_5 * rMPC_X_7_5)
  + (rA_1_6 * rMPC_X_7_6)
  + (rA_1_7 * rMPC_X_7_7)
  + (rA_1_8 * rMPC_X_7_8)
  + (rB_1_1 * rMPC_U_7_1)
  + (rB_1_2 * rMPC_U_7_2)
  + (rB_1_3 * rMPC_U_7_3)
  + (rB_1_4 * rMPC_U_7_4);
rMPC_X_8_2 :=
    (rA_2_1 * rMPC_X_7_1)
  + (rA_2_2 * rMPC_X_7_2)
  + (rA_2_3 * rMPC_X_7_3)
  + (rA_2_4 * rMPC_X_7_4)
  + (rA_2_5 * rMPC_X_7_5)
  + (rA_2_6 * rMPC_X_7_6)
  + (rA_2_7 * rMPC_X_7_7)
  + (rA_2_8 * rMPC_X_7_8)
  + (rB_2_1 * rMPC_U_7_1)
  + (rB_2_2 * rMPC_U_7_2)
  + (rB_2_3 * rMPC_U_7_3)
  + (rB_2_4 * rMPC_U_7_4);
rMPC_X_8_3 :=
    (rA_3_1 * rMPC_X_7_1)
  + (rA_3_2 * rMPC_X_7_2)
  + (rA_3_3 * rMPC_X_7_3)
  + (rA_3_4 * rMPC_X_7_4)
  + (rA_3_5 * rMPC_X_7_5)
  + (rA_3_6 * rMPC_X_7_6)
  + (rA_3_7 * rMPC_X_7_7)
  + (rA_3_8 * rMPC_X_7_8)
  + (rB_3_1 * rMPC_U_7_1)
  + (rB_3_2 * rMPC_U_7_2)
  + (rB_3_3 * rMPC_U_7_3)
  + (rB_3_4 * rMPC_U_7_4);
rMPC_X_8_4 :=
    (rA_4_1 * rMPC_X_7_1)
  + (rA_4_2 * rMPC_X_7_2)
  + (rA_4_3 * rMPC_X_7_3)
  + (rA_4_4 * rMPC_X_7_4)
  + (rA_4_5 * rMPC_X_7_5)
  + (rA_4_6 * rMPC_X_7_6)
  + (rA_4_7 * rMPC_X_7_7)
  + (rA_4_8 * rMPC_X_7_8)
  + (rB_4_1 * rMPC_U_7_1)
  + (rB_4_2 * rMPC_U_7_2)
  + (rB_4_3 * rMPC_U_7_3)
  + (rB_4_4 * rMPC_U_7_4);
rMPC_X_8_5 :=
    (rA_5_1 * rMPC_X_7_1)
  + (rA_5_2 * rMPC_X_7_2)
  + (rA_5_3 * rMPC_X_7_3)
  + (rA_5_4 * rMPC_X_7_4)
  + (rA_5_5 * rMPC_X_7_5)
  + (rA_5_6 * rMPC_X_7_6)
  + (rA_5_7 * rMPC_X_7_7)
  + (rA_5_8 * rMPC_X_7_8)
  + (rB_5_1 * rMPC_U_7_1)
  + (rB_5_2 * rMPC_U_7_2)
  + (rB_5_3 * rMPC_U_7_3)
  + (rB_5_4 * rMPC_U_7_4);
rMPC_X_8_6 :=
    (rA_6_1 * rMPC_X_7_1)
  + (rA_6_2 * rMPC_X_7_2)
  + (rA_6_3 * rMPC_X_7_3)
  + (rA_6_4 * rMPC_X_7_4)
  + (rA_6_5 * rMPC_X_7_5)
  + (rA_6_6 * rMPC_X_7_6)
  + (rA_6_7 * rMPC_X_7_7)
  + (rA_6_8 * rMPC_X_7_8)
  + (rB_6_1 * rMPC_U_7_1)
  + (rB_6_2 * rMPC_U_7_2)
  + (rB_6_3 * rMPC_U_7_3)
  + (rB_6_4 * rMPC_U_7_4);
rMPC_X_8_7 :=
    (rA_7_1 * rMPC_X_7_1)
  + (rA_7_2 * rMPC_X_7_2)
  + (rA_7_3 * rMPC_X_7_3)
  + (rA_7_4 * rMPC_X_7_4)
  + (rA_7_5 * rMPC_X_7_5)
  + (rA_7_6 * rMPC_X_7_6)
  + (rA_7_7 * rMPC_X_7_7)
  + (rA_7_8 * rMPC_X_7_8)
  + (rB_7_1 * rMPC_U_7_1)
  + (rB_7_2 * rMPC_U_7_2)
  + (rB_7_3 * rMPC_U_7_3)
  + (rB_7_4 * rMPC_U_7_4);
rMPC_X_8_8 :=
    (rA_8_1 * rMPC_X_7_1)
  + (rA_8_2 * rMPC_X_7_2)
  + (rA_8_3 * rMPC_X_7_3)
  + (rA_8_4 * rMPC_X_7_4)
  + (rA_8_5 * rMPC_X_7_5)
  + (rA_8_6 * rMPC_X_7_6)
  + (rA_8_7 * rMPC_X_7_7)
  + (rA_8_8 * rMPC_X_7_8)
  + (rB_8_1 * rMPC_U_7_1)
  + (rB_8_2 * rMPC_U_7_2)
  + (rB_8_3 * rMPC_U_7_3)
  + (rB_8_4 * rMPC_U_7_4);

(* Step 4.2.2: Terminal Costate Re-Evaluation (Iteration 2) *)
rMPC_Lambda_8_1 := rMPC_P_Diag_1 * (rMPC_X_8_1 - rMPC_X_Ref_8_1);
rMPC_Lambda_8_2 := rMPC_P_Diag_2 * (rMPC_X_8_2 - rMPC_X_Ref_8_2);
rMPC_Lambda_8_3 := rMPC_P_Diag_3 * (rMPC_X_8_3 - rMPC_X_Ref_8_3);
rMPC_Lambda_8_4 := rMPC_P_Diag_4 * (rMPC_X_8_4 - rMPC_X_Ref_8_4);
rMPC_Lambda_8_5 := rMPC_P_Diag_5 * (rMPC_X_8_5 - rMPC_X_Ref_8_5);
rMPC_Lambda_8_6 := rMPC_P_Diag_6 * (rMPC_X_8_6 - rMPC_X_Ref_8_6);
rMPC_Lambda_8_7 := rMPC_P_Diag_7 * (rMPC_X_8_7 - rMPC_X_Ref_8_7);
rMPC_Lambda_8_8 := rMPC_P_Diag_8 * (rMPC_X_8_8 - rMPC_X_Ref_8_8);

(* Step 4.2.3: Second Backward Adjoint Costate Recursion (Iteration 2) *)
(* --- Horizon Re-Backward Costate Step k = 7 --- *)
rMPC_Lambda_7_1 :=
    (rA_1_1 * rMPC_Lambda_8_1)
  + (rA_2_1 * rMPC_Lambda_8_2)
  + (rA_3_1 * rMPC_Lambda_8_3)
  + (rA_4_1 * rMPC_Lambda_8_4)
  + (rA_5_1 * rMPC_Lambda_8_5)
  + (rA_6_1 * rMPC_Lambda_8_6)
  + (rA_7_1 * rMPC_Lambda_8_7)
  + (rA_8_1 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_7_1 - rMPC_X_Ref_7_1));
rMPC_Lambda_7_2 :=
    (rA_1_2 * rMPC_Lambda_8_1)
  + (rA_2_2 * rMPC_Lambda_8_2)
  + (rA_3_2 * rMPC_Lambda_8_3)
  + (rA_4_2 * rMPC_Lambda_8_4)
  + (rA_5_2 * rMPC_Lambda_8_5)
  + (rA_6_2 * rMPC_Lambda_8_6)
  + (rA_7_2 * rMPC_Lambda_8_7)
  + (rA_8_2 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_7_2 - rMPC_X_Ref_7_2));
rMPC_Lambda_7_3 :=
    (rA_1_3 * rMPC_Lambda_8_1)
  + (rA_2_3 * rMPC_Lambda_8_2)
  + (rA_3_3 * rMPC_Lambda_8_3)
  + (rA_4_3 * rMPC_Lambda_8_4)
  + (rA_5_3 * rMPC_Lambda_8_5)
  + (rA_6_3 * rMPC_Lambda_8_6)
  + (rA_7_3 * rMPC_Lambda_8_7)
  + (rA_8_3 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_7_3 - rMPC_X_Ref_7_3));
rMPC_Lambda_7_4 :=
    (rA_1_4 * rMPC_Lambda_8_1)
  + (rA_2_4 * rMPC_Lambda_8_2)
  + (rA_3_4 * rMPC_Lambda_8_3)
  + (rA_4_4 * rMPC_Lambda_8_4)
  + (rA_5_4 * rMPC_Lambda_8_5)
  + (rA_6_4 * rMPC_Lambda_8_6)
  + (rA_7_4 * rMPC_Lambda_8_7)
  + (rA_8_4 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_7_4 - rMPC_X_Ref_7_4));
rMPC_Lambda_7_5 :=
    (rA_1_5 * rMPC_Lambda_8_1)
  + (rA_2_5 * rMPC_Lambda_8_2)
  + (rA_3_5 * rMPC_Lambda_8_3)
  + (rA_4_5 * rMPC_Lambda_8_4)
  + (rA_5_5 * rMPC_Lambda_8_5)
  + (rA_6_5 * rMPC_Lambda_8_6)
  + (rA_7_5 * rMPC_Lambda_8_7)
  + (rA_8_5 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_7_5 - rMPC_X_Ref_7_5));
rMPC_Lambda_7_6 :=
    (rA_1_6 * rMPC_Lambda_8_1)
  + (rA_2_6 * rMPC_Lambda_8_2)
  + (rA_3_6 * rMPC_Lambda_8_3)
  + (rA_4_6 * rMPC_Lambda_8_4)
  + (rA_5_6 * rMPC_Lambda_8_5)
  + (rA_6_6 * rMPC_Lambda_8_6)
  + (rA_7_6 * rMPC_Lambda_8_7)
  + (rA_8_6 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_7_6 - rMPC_X_Ref_7_6));
rMPC_Lambda_7_7 :=
    (rA_1_7 * rMPC_Lambda_8_1)
  + (rA_2_7 * rMPC_Lambda_8_2)
  + (rA_3_7 * rMPC_Lambda_8_3)
  + (rA_4_7 * rMPC_Lambda_8_4)
  + (rA_5_7 * rMPC_Lambda_8_5)
  + (rA_6_7 * rMPC_Lambda_8_6)
  + (rA_7_7 * rMPC_Lambda_8_7)
  + (rA_8_7 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_7_7 - rMPC_X_Ref_7_7));
rMPC_Lambda_7_8 :=
    (rA_1_8 * rMPC_Lambda_8_1)
  + (rA_2_8 * rMPC_Lambda_8_2)
  + (rA_3_8 * rMPC_Lambda_8_3)
  + (rA_4_8 * rMPC_Lambda_8_4)
  + (rA_5_8 * rMPC_Lambda_8_5)
  + (rA_6_8 * rMPC_Lambda_8_6)
  + (rA_7_8 * rMPC_Lambda_8_7)
  + (rA_8_8 * rMPC_Lambda_8_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_7_8 - rMPC_X_Ref_7_8));

(* --- Horizon Re-Backward Costate Step k = 6 --- *)
rMPC_Lambda_6_1 :=
    (rA_1_1 * rMPC_Lambda_7_1)
  + (rA_2_1 * rMPC_Lambda_7_2)
  + (rA_3_1 * rMPC_Lambda_7_3)
  + (rA_4_1 * rMPC_Lambda_7_4)
  + (rA_5_1 * rMPC_Lambda_7_5)
  + (rA_6_1 * rMPC_Lambda_7_6)
  + (rA_7_1 * rMPC_Lambda_7_7)
  + (rA_8_1 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_6_1 - rMPC_X_Ref_6_1));
rMPC_Lambda_6_2 :=
    (rA_1_2 * rMPC_Lambda_7_1)
  + (rA_2_2 * rMPC_Lambda_7_2)
  + (rA_3_2 * rMPC_Lambda_7_3)
  + (rA_4_2 * rMPC_Lambda_7_4)
  + (rA_5_2 * rMPC_Lambda_7_5)
  + (rA_6_2 * rMPC_Lambda_7_6)
  + (rA_7_2 * rMPC_Lambda_7_7)
  + (rA_8_2 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_6_2 - rMPC_X_Ref_6_2));
rMPC_Lambda_6_3 :=
    (rA_1_3 * rMPC_Lambda_7_1)
  + (rA_2_3 * rMPC_Lambda_7_2)
  + (rA_3_3 * rMPC_Lambda_7_3)
  + (rA_4_3 * rMPC_Lambda_7_4)
  + (rA_5_3 * rMPC_Lambda_7_5)
  + (rA_6_3 * rMPC_Lambda_7_6)
  + (rA_7_3 * rMPC_Lambda_7_7)
  + (rA_8_3 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_6_3 - rMPC_X_Ref_6_3));
rMPC_Lambda_6_4 :=
    (rA_1_4 * rMPC_Lambda_7_1)
  + (rA_2_4 * rMPC_Lambda_7_2)
  + (rA_3_4 * rMPC_Lambda_7_3)
  + (rA_4_4 * rMPC_Lambda_7_4)
  + (rA_5_4 * rMPC_Lambda_7_5)
  + (rA_6_4 * rMPC_Lambda_7_6)
  + (rA_7_4 * rMPC_Lambda_7_7)
  + (rA_8_4 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_6_4 - rMPC_X_Ref_6_4));
rMPC_Lambda_6_5 :=
    (rA_1_5 * rMPC_Lambda_7_1)
  + (rA_2_5 * rMPC_Lambda_7_2)
  + (rA_3_5 * rMPC_Lambda_7_3)
  + (rA_4_5 * rMPC_Lambda_7_4)
  + (rA_5_5 * rMPC_Lambda_7_5)
  + (rA_6_5 * rMPC_Lambda_7_6)
  + (rA_7_5 * rMPC_Lambda_7_7)
  + (rA_8_5 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_6_5 - rMPC_X_Ref_6_5));
rMPC_Lambda_6_6 :=
    (rA_1_6 * rMPC_Lambda_7_1)
  + (rA_2_6 * rMPC_Lambda_7_2)
  + (rA_3_6 * rMPC_Lambda_7_3)
  + (rA_4_6 * rMPC_Lambda_7_4)
  + (rA_5_6 * rMPC_Lambda_7_5)
  + (rA_6_6 * rMPC_Lambda_7_6)
  + (rA_7_6 * rMPC_Lambda_7_7)
  + (rA_8_6 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_6_6 - rMPC_X_Ref_6_6));
rMPC_Lambda_6_7 :=
    (rA_1_7 * rMPC_Lambda_7_1)
  + (rA_2_7 * rMPC_Lambda_7_2)
  + (rA_3_7 * rMPC_Lambda_7_3)
  + (rA_4_7 * rMPC_Lambda_7_4)
  + (rA_5_7 * rMPC_Lambda_7_5)
  + (rA_6_7 * rMPC_Lambda_7_6)
  + (rA_7_7 * rMPC_Lambda_7_7)
  + (rA_8_7 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_6_7 - rMPC_X_Ref_6_7));
rMPC_Lambda_6_8 :=
    (rA_1_8 * rMPC_Lambda_7_1)
  + (rA_2_8 * rMPC_Lambda_7_2)
  + (rA_3_8 * rMPC_Lambda_7_3)
  + (rA_4_8 * rMPC_Lambda_7_4)
  + (rA_5_8 * rMPC_Lambda_7_5)
  + (rA_6_8 * rMPC_Lambda_7_6)
  + (rA_7_8 * rMPC_Lambda_7_7)
  + (rA_8_8 * rMPC_Lambda_7_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_6_8 - rMPC_X_Ref_6_8));

(* --- Horizon Re-Backward Costate Step k = 5 --- *)
rMPC_Lambda_5_1 :=
    (rA_1_1 * rMPC_Lambda_6_1)
  + (rA_2_1 * rMPC_Lambda_6_2)
  + (rA_3_1 * rMPC_Lambda_6_3)
  + (rA_4_1 * rMPC_Lambda_6_4)
  + (rA_5_1 * rMPC_Lambda_6_5)
  + (rA_6_1 * rMPC_Lambda_6_6)
  + (rA_7_1 * rMPC_Lambda_6_7)
  + (rA_8_1 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_5_1 - rMPC_X_Ref_5_1));
rMPC_Lambda_5_2 :=
    (rA_1_2 * rMPC_Lambda_6_1)
  + (rA_2_2 * rMPC_Lambda_6_2)
  + (rA_3_2 * rMPC_Lambda_6_3)
  + (rA_4_2 * rMPC_Lambda_6_4)
  + (rA_5_2 * rMPC_Lambda_6_5)
  + (rA_6_2 * rMPC_Lambda_6_6)
  + (rA_7_2 * rMPC_Lambda_6_7)
  + (rA_8_2 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_5_2 - rMPC_X_Ref_5_2));
rMPC_Lambda_5_3 :=
    (rA_1_3 * rMPC_Lambda_6_1)
  + (rA_2_3 * rMPC_Lambda_6_2)
  + (rA_3_3 * rMPC_Lambda_6_3)
  + (rA_4_3 * rMPC_Lambda_6_4)
  + (rA_5_3 * rMPC_Lambda_6_5)
  + (rA_6_3 * rMPC_Lambda_6_6)
  + (rA_7_3 * rMPC_Lambda_6_7)
  + (rA_8_3 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_5_3 - rMPC_X_Ref_5_3));
rMPC_Lambda_5_4 :=
    (rA_1_4 * rMPC_Lambda_6_1)
  + (rA_2_4 * rMPC_Lambda_6_2)
  + (rA_3_4 * rMPC_Lambda_6_3)
  + (rA_4_4 * rMPC_Lambda_6_4)
  + (rA_5_4 * rMPC_Lambda_6_5)
  + (rA_6_4 * rMPC_Lambda_6_6)
  + (rA_7_4 * rMPC_Lambda_6_7)
  + (rA_8_4 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_5_4 - rMPC_X_Ref_5_4));
rMPC_Lambda_5_5 :=
    (rA_1_5 * rMPC_Lambda_6_1)
  + (rA_2_5 * rMPC_Lambda_6_2)
  + (rA_3_5 * rMPC_Lambda_6_3)
  + (rA_4_5 * rMPC_Lambda_6_4)
  + (rA_5_5 * rMPC_Lambda_6_5)
  + (rA_6_5 * rMPC_Lambda_6_6)
  + (rA_7_5 * rMPC_Lambda_6_7)
  + (rA_8_5 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_5_5 - rMPC_X_Ref_5_5));
rMPC_Lambda_5_6 :=
    (rA_1_6 * rMPC_Lambda_6_1)
  + (rA_2_6 * rMPC_Lambda_6_2)
  + (rA_3_6 * rMPC_Lambda_6_3)
  + (rA_4_6 * rMPC_Lambda_6_4)
  + (rA_5_6 * rMPC_Lambda_6_5)
  + (rA_6_6 * rMPC_Lambda_6_6)
  + (rA_7_6 * rMPC_Lambda_6_7)
  + (rA_8_6 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_5_6 - rMPC_X_Ref_5_6));
rMPC_Lambda_5_7 :=
    (rA_1_7 * rMPC_Lambda_6_1)
  + (rA_2_7 * rMPC_Lambda_6_2)
  + (rA_3_7 * rMPC_Lambda_6_3)
  + (rA_4_7 * rMPC_Lambda_6_4)
  + (rA_5_7 * rMPC_Lambda_6_5)
  + (rA_6_7 * rMPC_Lambda_6_6)
  + (rA_7_7 * rMPC_Lambda_6_7)
  + (rA_8_7 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_5_7 - rMPC_X_Ref_5_7));
rMPC_Lambda_5_8 :=
    (rA_1_8 * rMPC_Lambda_6_1)
  + (rA_2_8 * rMPC_Lambda_6_2)
  + (rA_3_8 * rMPC_Lambda_6_3)
  + (rA_4_8 * rMPC_Lambda_6_4)
  + (rA_5_8 * rMPC_Lambda_6_5)
  + (rA_6_8 * rMPC_Lambda_6_6)
  + (rA_7_8 * rMPC_Lambda_6_7)
  + (rA_8_8 * rMPC_Lambda_6_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_5_8 - rMPC_X_Ref_5_8));

(* --- Horizon Re-Backward Costate Step k = 4 --- *)
rMPC_Lambda_4_1 :=
    (rA_1_1 * rMPC_Lambda_5_1)
  + (rA_2_1 * rMPC_Lambda_5_2)
  + (rA_3_1 * rMPC_Lambda_5_3)
  + (rA_4_1 * rMPC_Lambda_5_4)
  + (rA_5_1 * rMPC_Lambda_5_5)
  + (rA_6_1 * rMPC_Lambda_5_6)
  + (rA_7_1 * rMPC_Lambda_5_7)
  + (rA_8_1 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_4_1 - rMPC_X_Ref_4_1));
rMPC_Lambda_4_2 :=
    (rA_1_2 * rMPC_Lambda_5_1)
  + (rA_2_2 * rMPC_Lambda_5_2)
  + (rA_3_2 * rMPC_Lambda_5_3)
  + (rA_4_2 * rMPC_Lambda_5_4)
  + (rA_5_2 * rMPC_Lambda_5_5)
  + (rA_6_2 * rMPC_Lambda_5_6)
  + (rA_7_2 * rMPC_Lambda_5_7)
  + (rA_8_2 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_4_2 - rMPC_X_Ref_4_2));
rMPC_Lambda_4_3 :=
    (rA_1_3 * rMPC_Lambda_5_1)
  + (rA_2_3 * rMPC_Lambda_5_2)
  + (rA_3_3 * rMPC_Lambda_5_3)
  + (rA_4_3 * rMPC_Lambda_5_4)
  + (rA_5_3 * rMPC_Lambda_5_5)
  + (rA_6_3 * rMPC_Lambda_5_6)
  + (rA_7_3 * rMPC_Lambda_5_7)
  + (rA_8_3 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_4_3 - rMPC_X_Ref_4_3));
rMPC_Lambda_4_4 :=
    (rA_1_4 * rMPC_Lambda_5_1)
  + (rA_2_4 * rMPC_Lambda_5_2)
  + (rA_3_4 * rMPC_Lambda_5_3)
  + (rA_4_4 * rMPC_Lambda_5_4)
  + (rA_5_4 * rMPC_Lambda_5_5)
  + (rA_6_4 * rMPC_Lambda_5_6)
  + (rA_7_4 * rMPC_Lambda_5_7)
  + (rA_8_4 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_4_4 - rMPC_X_Ref_4_4));
rMPC_Lambda_4_5 :=
    (rA_1_5 * rMPC_Lambda_5_1)
  + (rA_2_5 * rMPC_Lambda_5_2)
  + (rA_3_5 * rMPC_Lambda_5_3)
  + (rA_4_5 * rMPC_Lambda_5_4)
  + (rA_5_5 * rMPC_Lambda_5_5)
  + (rA_6_5 * rMPC_Lambda_5_6)
  + (rA_7_5 * rMPC_Lambda_5_7)
  + (rA_8_5 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_4_5 - rMPC_X_Ref_4_5));
rMPC_Lambda_4_6 :=
    (rA_1_6 * rMPC_Lambda_5_1)
  + (rA_2_6 * rMPC_Lambda_5_2)
  + (rA_3_6 * rMPC_Lambda_5_3)
  + (rA_4_6 * rMPC_Lambda_5_4)
  + (rA_5_6 * rMPC_Lambda_5_5)
  + (rA_6_6 * rMPC_Lambda_5_6)
  + (rA_7_6 * rMPC_Lambda_5_7)
  + (rA_8_6 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_4_6 - rMPC_X_Ref_4_6));
rMPC_Lambda_4_7 :=
    (rA_1_7 * rMPC_Lambda_5_1)
  + (rA_2_7 * rMPC_Lambda_5_2)
  + (rA_3_7 * rMPC_Lambda_5_3)
  + (rA_4_7 * rMPC_Lambda_5_4)
  + (rA_5_7 * rMPC_Lambda_5_5)
  + (rA_6_7 * rMPC_Lambda_5_6)
  + (rA_7_7 * rMPC_Lambda_5_7)
  + (rA_8_7 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_4_7 - rMPC_X_Ref_4_7));
rMPC_Lambda_4_8 :=
    (rA_1_8 * rMPC_Lambda_5_1)
  + (rA_2_8 * rMPC_Lambda_5_2)
  + (rA_3_8 * rMPC_Lambda_5_3)
  + (rA_4_8 * rMPC_Lambda_5_4)
  + (rA_5_8 * rMPC_Lambda_5_5)
  + (rA_6_8 * rMPC_Lambda_5_6)
  + (rA_7_8 * rMPC_Lambda_5_7)
  + (rA_8_8 * rMPC_Lambda_5_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_4_8 - rMPC_X_Ref_4_8));

(* --- Horizon Re-Backward Costate Step k = 3 --- *)
rMPC_Lambda_3_1 :=
    (rA_1_1 * rMPC_Lambda_4_1)
  + (rA_2_1 * rMPC_Lambda_4_2)
  + (rA_3_1 * rMPC_Lambda_4_3)
  + (rA_4_1 * rMPC_Lambda_4_4)
  + (rA_5_1 * rMPC_Lambda_4_5)
  + (rA_6_1 * rMPC_Lambda_4_6)
  + (rA_7_1 * rMPC_Lambda_4_7)
  + (rA_8_1 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_3_1 - rMPC_X_Ref_3_1));
rMPC_Lambda_3_2 :=
    (rA_1_2 * rMPC_Lambda_4_1)
  + (rA_2_2 * rMPC_Lambda_4_2)
  + (rA_3_2 * rMPC_Lambda_4_3)
  + (rA_4_2 * rMPC_Lambda_4_4)
  + (rA_5_2 * rMPC_Lambda_4_5)
  + (rA_6_2 * rMPC_Lambda_4_6)
  + (rA_7_2 * rMPC_Lambda_4_7)
  + (rA_8_2 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_3_2 - rMPC_X_Ref_3_2));
rMPC_Lambda_3_3 :=
    (rA_1_3 * rMPC_Lambda_4_1)
  + (rA_2_3 * rMPC_Lambda_4_2)
  + (rA_3_3 * rMPC_Lambda_4_3)
  + (rA_4_3 * rMPC_Lambda_4_4)
  + (rA_5_3 * rMPC_Lambda_4_5)
  + (rA_6_3 * rMPC_Lambda_4_6)
  + (rA_7_3 * rMPC_Lambda_4_7)
  + (rA_8_3 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_3_3 - rMPC_X_Ref_3_3));
rMPC_Lambda_3_4 :=
    (rA_1_4 * rMPC_Lambda_4_1)
  + (rA_2_4 * rMPC_Lambda_4_2)
  + (rA_3_4 * rMPC_Lambda_4_3)
  + (rA_4_4 * rMPC_Lambda_4_4)
  + (rA_5_4 * rMPC_Lambda_4_5)
  + (rA_6_4 * rMPC_Lambda_4_6)
  + (rA_7_4 * rMPC_Lambda_4_7)
  + (rA_8_4 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_3_4 - rMPC_X_Ref_3_4));
rMPC_Lambda_3_5 :=
    (rA_1_5 * rMPC_Lambda_4_1)
  + (rA_2_5 * rMPC_Lambda_4_2)
  + (rA_3_5 * rMPC_Lambda_4_3)
  + (rA_4_5 * rMPC_Lambda_4_4)
  + (rA_5_5 * rMPC_Lambda_4_5)
  + (rA_6_5 * rMPC_Lambda_4_6)
  + (rA_7_5 * rMPC_Lambda_4_7)
  + (rA_8_5 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_3_5 - rMPC_X_Ref_3_5));
rMPC_Lambda_3_6 :=
    (rA_1_6 * rMPC_Lambda_4_1)
  + (rA_2_6 * rMPC_Lambda_4_2)
  + (rA_3_6 * rMPC_Lambda_4_3)
  + (rA_4_6 * rMPC_Lambda_4_4)
  + (rA_5_6 * rMPC_Lambda_4_5)
  + (rA_6_6 * rMPC_Lambda_4_6)
  + (rA_7_6 * rMPC_Lambda_4_7)
  + (rA_8_6 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_3_6 - rMPC_X_Ref_3_6));
rMPC_Lambda_3_7 :=
    (rA_1_7 * rMPC_Lambda_4_1)
  + (rA_2_7 * rMPC_Lambda_4_2)
  + (rA_3_7 * rMPC_Lambda_4_3)
  + (rA_4_7 * rMPC_Lambda_4_4)
  + (rA_5_7 * rMPC_Lambda_4_5)
  + (rA_6_7 * rMPC_Lambda_4_6)
  + (rA_7_7 * rMPC_Lambda_4_7)
  + (rA_8_7 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_3_7 - rMPC_X_Ref_3_7));
rMPC_Lambda_3_8 :=
    (rA_1_8 * rMPC_Lambda_4_1)
  + (rA_2_8 * rMPC_Lambda_4_2)
  + (rA_3_8 * rMPC_Lambda_4_3)
  + (rA_4_8 * rMPC_Lambda_4_4)
  + (rA_5_8 * rMPC_Lambda_4_5)
  + (rA_6_8 * rMPC_Lambda_4_6)
  + (rA_7_8 * rMPC_Lambda_4_7)
  + (rA_8_8 * rMPC_Lambda_4_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_3_8 - rMPC_X_Ref_3_8));

(* --- Horizon Re-Backward Costate Step k = 2 --- *)
rMPC_Lambda_2_1 :=
    (rA_1_1 * rMPC_Lambda_3_1)
  + (rA_2_1 * rMPC_Lambda_3_2)
  + (rA_3_1 * rMPC_Lambda_3_3)
  + (rA_4_1 * rMPC_Lambda_3_4)
  + (rA_5_1 * rMPC_Lambda_3_5)
  + (rA_6_1 * rMPC_Lambda_3_6)
  + (rA_7_1 * rMPC_Lambda_3_7)
  + (rA_8_1 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_2_1 - rMPC_X_Ref_2_1));
rMPC_Lambda_2_2 :=
    (rA_1_2 * rMPC_Lambda_3_1)
  + (rA_2_2 * rMPC_Lambda_3_2)
  + (rA_3_2 * rMPC_Lambda_3_3)
  + (rA_4_2 * rMPC_Lambda_3_4)
  + (rA_5_2 * rMPC_Lambda_3_5)
  + (rA_6_2 * rMPC_Lambda_3_6)
  + (rA_7_2 * rMPC_Lambda_3_7)
  + (rA_8_2 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_2_2 - rMPC_X_Ref_2_2));
rMPC_Lambda_2_3 :=
    (rA_1_3 * rMPC_Lambda_3_1)
  + (rA_2_3 * rMPC_Lambda_3_2)
  + (rA_3_3 * rMPC_Lambda_3_3)
  + (rA_4_3 * rMPC_Lambda_3_4)
  + (rA_5_3 * rMPC_Lambda_3_5)
  + (rA_6_3 * rMPC_Lambda_3_6)
  + (rA_7_3 * rMPC_Lambda_3_7)
  + (rA_8_3 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_2_3 - rMPC_X_Ref_2_3));
rMPC_Lambda_2_4 :=
    (rA_1_4 * rMPC_Lambda_3_1)
  + (rA_2_4 * rMPC_Lambda_3_2)
  + (rA_3_4 * rMPC_Lambda_3_3)
  + (rA_4_4 * rMPC_Lambda_3_4)
  + (rA_5_4 * rMPC_Lambda_3_5)
  + (rA_6_4 * rMPC_Lambda_3_6)
  + (rA_7_4 * rMPC_Lambda_3_7)
  + (rA_8_4 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_2_4 - rMPC_X_Ref_2_4));
rMPC_Lambda_2_5 :=
    (rA_1_5 * rMPC_Lambda_3_1)
  + (rA_2_5 * rMPC_Lambda_3_2)
  + (rA_3_5 * rMPC_Lambda_3_3)
  + (rA_4_5 * rMPC_Lambda_3_4)
  + (rA_5_5 * rMPC_Lambda_3_5)
  + (rA_6_5 * rMPC_Lambda_3_6)
  + (rA_7_5 * rMPC_Lambda_3_7)
  + (rA_8_5 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_2_5 - rMPC_X_Ref_2_5));
rMPC_Lambda_2_6 :=
    (rA_1_6 * rMPC_Lambda_3_1)
  + (rA_2_6 * rMPC_Lambda_3_2)
  + (rA_3_6 * rMPC_Lambda_3_3)
  + (rA_4_6 * rMPC_Lambda_3_4)
  + (rA_5_6 * rMPC_Lambda_3_5)
  + (rA_6_6 * rMPC_Lambda_3_6)
  + (rA_7_6 * rMPC_Lambda_3_7)
  + (rA_8_6 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_2_6 - rMPC_X_Ref_2_6));
rMPC_Lambda_2_7 :=
    (rA_1_7 * rMPC_Lambda_3_1)
  + (rA_2_7 * rMPC_Lambda_3_2)
  + (rA_3_7 * rMPC_Lambda_3_3)
  + (rA_4_7 * rMPC_Lambda_3_4)
  + (rA_5_7 * rMPC_Lambda_3_5)
  + (rA_6_7 * rMPC_Lambda_3_6)
  + (rA_7_7 * rMPC_Lambda_3_7)
  + (rA_8_7 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_2_7 - rMPC_X_Ref_2_7));
rMPC_Lambda_2_8 :=
    (rA_1_8 * rMPC_Lambda_3_1)
  + (rA_2_8 * rMPC_Lambda_3_2)
  + (rA_3_8 * rMPC_Lambda_3_3)
  + (rA_4_8 * rMPC_Lambda_3_4)
  + (rA_5_8 * rMPC_Lambda_3_5)
  + (rA_6_8 * rMPC_Lambda_3_6)
  + (rA_7_8 * rMPC_Lambda_3_7)
  + (rA_8_8 * rMPC_Lambda_3_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_2_8 - rMPC_X_Ref_2_8));

(* --- Horizon Re-Backward Costate Step k = 1 --- *)
rMPC_Lambda_1_1 :=
    (rA_1_1 * rMPC_Lambda_2_1)
  + (rA_2_1 * rMPC_Lambda_2_2)
  + (rA_3_1 * rMPC_Lambda_2_3)
  + (rA_4_1 * rMPC_Lambda_2_4)
  + (rA_5_1 * rMPC_Lambda_2_5)
  + (rA_6_1 * rMPC_Lambda_2_6)
  + (rA_7_1 * rMPC_Lambda_2_7)
  + (rA_8_1 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_1_1 - rMPC_X_Ref_1_1));
rMPC_Lambda_1_2 :=
    (rA_1_2 * rMPC_Lambda_2_1)
  + (rA_2_2 * rMPC_Lambda_2_2)
  + (rA_3_2 * rMPC_Lambda_2_3)
  + (rA_4_2 * rMPC_Lambda_2_4)
  + (rA_5_2 * rMPC_Lambda_2_5)
  + (rA_6_2 * rMPC_Lambda_2_6)
  + (rA_7_2 * rMPC_Lambda_2_7)
  + (rA_8_2 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_1_2 - rMPC_X_Ref_1_2));
rMPC_Lambda_1_3 :=
    (rA_1_3 * rMPC_Lambda_2_1)
  + (rA_2_3 * rMPC_Lambda_2_2)
  + (rA_3_3 * rMPC_Lambda_2_3)
  + (rA_4_3 * rMPC_Lambda_2_4)
  + (rA_5_3 * rMPC_Lambda_2_5)
  + (rA_6_3 * rMPC_Lambda_2_6)
  + (rA_7_3 * rMPC_Lambda_2_7)
  + (rA_8_3 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_1_3 - rMPC_X_Ref_1_3));
rMPC_Lambda_1_4 :=
    (rA_1_4 * rMPC_Lambda_2_1)
  + (rA_2_4 * rMPC_Lambda_2_2)
  + (rA_3_4 * rMPC_Lambda_2_3)
  + (rA_4_4 * rMPC_Lambda_2_4)
  + (rA_5_4 * rMPC_Lambda_2_5)
  + (rA_6_4 * rMPC_Lambda_2_6)
  + (rA_7_4 * rMPC_Lambda_2_7)
  + (rA_8_4 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_1_4 - rMPC_X_Ref_1_4));
rMPC_Lambda_1_5 :=
    (rA_1_5 * rMPC_Lambda_2_1)
  + (rA_2_5 * rMPC_Lambda_2_2)
  + (rA_3_5 * rMPC_Lambda_2_3)
  + (rA_4_5 * rMPC_Lambda_2_4)
  + (rA_5_5 * rMPC_Lambda_2_5)
  + (rA_6_5 * rMPC_Lambda_2_6)
  + (rA_7_5 * rMPC_Lambda_2_7)
  + (rA_8_5 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_1_5 - rMPC_X_Ref_1_5));
rMPC_Lambda_1_6 :=
    (rA_1_6 * rMPC_Lambda_2_1)
  + (rA_2_6 * rMPC_Lambda_2_2)
  + (rA_3_6 * rMPC_Lambda_2_3)
  + (rA_4_6 * rMPC_Lambda_2_4)
  + (rA_5_6 * rMPC_Lambda_2_5)
  + (rA_6_6 * rMPC_Lambda_2_6)
  + (rA_7_6 * rMPC_Lambda_2_7)
  + (rA_8_6 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_1_6 - rMPC_X_Ref_1_6));
rMPC_Lambda_1_7 :=
    (rA_1_7 * rMPC_Lambda_2_1)
  + (rA_2_7 * rMPC_Lambda_2_2)
  + (rA_3_7 * rMPC_Lambda_2_3)
  + (rA_4_7 * rMPC_Lambda_2_4)
  + (rA_5_7 * rMPC_Lambda_2_5)
  + (rA_6_7 * rMPC_Lambda_2_6)
  + (rA_7_7 * rMPC_Lambda_2_7)
  + (rA_8_7 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_1_7 - rMPC_X_Ref_1_7));
rMPC_Lambda_1_8 :=
    (rA_1_8 * rMPC_Lambda_2_1)
  + (rA_2_8 * rMPC_Lambda_2_2)
  + (rA_3_8 * rMPC_Lambda_2_3)
  + (rA_4_8 * rMPC_Lambda_2_4)
  + (rA_5_8 * rMPC_Lambda_2_5)
  + (rA_6_8 * rMPC_Lambda_2_6)
  + (rA_7_8 * rMPC_Lambda_2_7)
  + (rA_8_8 * rMPC_Lambda_2_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_1_8 - rMPC_X_Ref_1_8));

(* --- Horizon Re-Backward Costate Step k = 0 --- *)
rMPC_Lambda_0_1 :=
    (rA_1_1 * rMPC_Lambda_1_1)
  + (rA_2_1 * rMPC_Lambda_1_2)
  + (rA_3_1 * rMPC_Lambda_1_3)
  + (rA_4_1 * rMPC_Lambda_1_4)
  + (rA_5_1 * rMPC_Lambda_1_5)
  + (rA_6_1 * rMPC_Lambda_1_6)
  + (rA_7_1 * rMPC_Lambda_1_7)
  + (rA_8_1 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_1 * (rMPC_X_0_1 - rMPC_X_Ref_0_1));
rMPC_Lambda_0_2 :=
    (rA_1_2 * rMPC_Lambda_1_1)
  + (rA_2_2 * rMPC_Lambda_1_2)
  + (rA_3_2 * rMPC_Lambda_1_3)
  + (rA_4_2 * rMPC_Lambda_1_4)
  + (rA_5_2 * rMPC_Lambda_1_5)
  + (rA_6_2 * rMPC_Lambda_1_6)
  + (rA_7_2 * rMPC_Lambda_1_7)
  + (rA_8_2 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_2 * (rMPC_X_0_2 - rMPC_X_Ref_0_2));
rMPC_Lambda_0_3 :=
    (rA_1_3 * rMPC_Lambda_1_1)
  + (rA_2_3 * rMPC_Lambda_1_2)
  + (rA_3_3 * rMPC_Lambda_1_3)
  + (rA_4_3 * rMPC_Lambda_1_4)
  + (rA_5_3 * rMPC_Lambda_1_5)
  + (rA_6_3 * rMPC_Lambda_1_6)
  + (rA_7_3 * rMPC_Lambda_1_7)
  + (rA_8_3 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_3 * (rMPC_X_0_3 - rMPC_X_Ref_0_3));
rMPC_Lambda_0_4 :=
    (rA_1_4 * rMPC_Lambda_1_1)
  + (rA_2_4 * rMPC_Lambda_1_2)
  + (rA_3_4 * rMPC_Lambda_1_3)
  + (rA_4_4 * rMPC_Lambda_1_4)
  + (rA_5_4 * rMPC_Lambda_1_5)
  + (rA_6_4 * rMPC_Lambda_1_6)
  + (rA_7_4 * rMPC_Lambda_1_7)
  + (rA_8_4 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_4 * (rMPC_X_0_4 - rMPC_X_Ref_0_4));
rMPC_Lambda_0_5 :=
    (rA_1_5 * rMPC_Lambda_1_1)
  + (rA_2_5 * rMPC_Lambda_1_2)
  + (rA_3_5 * rMPC_Lambda_1_3)
  + (rA_4_5 * rMPC_Lambda_1_4)
  + (rA_5_5 * rMPC_Lambda_1_5)
  + (rA_6_5 * rMPC_Lambda_1_6)
  + (rA_7_5 * rMPC_Lambda_1_7)
  + (rA_8_5 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_5 * (rMPC_X_0_5 - rMPC_X_Ref_0_5));
rMPC_Lambda_0_6 :=
    (rA_1_6 * rMPC_Lambda_1_1)
  + (rA_2_6 * rMPC_Lambda_1_2)
  + (rA_3_6 * rMPC_Lambda_1_3)
  + (rA_4_6 * rMPC_Lambda_1_4)
  + (rA_5_6 * rMPC_Lambda_1_5)
  + (rA_6_6 * rMPC_Lambda_1_6)
  + (rA_7_6 * rMPC_Lambda_1_7)
  + (rA_8_6 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_6 * (rMPC_X_0_6 - rMPC_X_Ref_0_6));
rMPC_Lambda_0_7 :=
    (rA_1_7 * rMPC_Lambda_1_1)
  + (rA_2_7 * rMPC_Lambda_1_2)
  + (rA_3_7 * rMPC_Lambda_1_3)
  + (rA_4_7 * rMPC_Lambda_1_4)
  + (rA_5_7 * rMPC_Lambda_1_5)
  + (rA_6_7 * rMPC_Lambda_1_6)
  + (rA_7_7 * rMPC_Lambda_1_7)
  + (rA_8_7 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_7 * (rMPC_X_0_7 - rMPC_X_Ref_0_7));
rMPC_Lambda_0_8 :=
    (rA_1_8 * rMPC_Lambda_1_1)
  + (rA_2_8 * rMPC_Lambda_1_2)
  + (rA_3_8 * rMPC_Lambda_1_3)
  + (rA_4_8 * rMPC_Lambda_1_4)
  + (rA_5_8 * rMPC_Lambda_1_5)
  + (rA_6_8 * rMPC_Lambda_1_6)
  + (rA_7_8 * rMPC_Lambda_1_7)
  + (rA_8_8 * rMPC_Lambda_1_8)
  + (rMPC_Q_Diag_8 * (rMPC_X_0_8 - rMPC_X_Ref_0_8));

(* Step 4.2.4: Second Fine Gradient Updates & Clamping (Iteration 2) *)
(* Re-Calculated Control Gradient & Fine Step k = 0 *)
rMPC_Grad_0_1 :=
    (rB_1_1 * rMPC_Lambda_1_1)
  + (rB_2_1 * rMPC_Lambda_1_2)
  + (rB_3_1 * rMPC_Lambda_1_3)
  + (rB_4_1 * rMPC_Lambda_1_4)
  + (rB_5_1 * rMPC_Lambda_1_5)
  + (rB_6_1 * rMPC_Lambda_1_6)
  + (rB_7_1 * rMPC_Lambda_1_7)
  + (rB_8_1 * rMPC_Lambda_1_8)
  + (rMPC_R_Diag_1 * rMPC_U_0_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_0_1);
rMPC_U_0_1 := rMPC_U_0_1 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_0_1);

rMPC_Grad_0_2 :=
    (rB_1_2 * rMPC_Lambda_1_1)
  + (rB_2_2 * rMPC_Lambda_1_2)
  + (rB_3_2 * rMPC_Lambda_1_3)
  + (rB_4_2 * rMPC_Lambda_1_4)
  + (rB_5_2 * rMPC_Lambda_1_5)
  + (rB_6_2 * rMPC_Lambda_1_6)
  + (rB_7_2 * rMPC_Lambda_1_7)
  + (rB_8_2 * rMPC_Lambda_1_8)
  + (rMPC_R_Diag_2 * rMPC_U_0_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_0_2);
rMPC_U_0_2 := rMPC_U_0_2 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_0_2);

rMPC_Grad_0_3 :=
    (rB_1_3 * rMPC_Lambda_1_1)
  + (rB_2_3 * rMPC_Lambda_1_2)
  + (rB_3_3 * rMPC_Lambda_1_3)
  + (rB_4_3 * rMPC_Lambda_1_4)
  + (rB_5_3 * rMPC_Lambda_1_5)
  + (rB_6_3 * rMPC_Lambda_1_6)
  + (rB_7_3 * rMPC_Lambda_1_7)
  + (rB_8_3 * rMPC_Lambda_1_8)
  + (rMPC_R_Diag_3 * rMPC_U_0_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_0_3);
rMPC_U_0_3 := rMPC_U_0_3 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_0_3);

rMPC_Grad_0_4 :=
    (rB_1_4 * rMPC_Lambda_1_1)
  + (rB_2_4 * rMPC_Lambda_1_2)
  + (rB_3_4 * rMPC_Lambda_1_3)
  + (rB_4_4 * rMPC_Lambda_1_4)
  + (rB_5_4 * rMPC_Lambda_1_5)
  + (rB_6_4 * rMPC_Lambda_1_6)
  + (rB_7_4 * rMPC_Lambda_1_7)
  + (rB_8_4 * rMPC_Lambda_1_8)
  + (rMPC_R_Diag_4 * rMPC_U_0_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_0_4);
rMPC_U_0_4 := rMPC_U_0_4 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_0_4);

IF rMPC_U_0_1 < 0.0 THEN rMPC_U_0_1 := 0.0; ELSIF rMPC_U_0_1 > 1500.0 THEN rMPC_U_0_1 := 1500.0; END_IF;
IF rMPC_U_0_2 < 0.0 THEN rMPC_U_0_2 := 0.0; ELSIF rMPC_U_0_2 > 500.0 THEN rMPC_U_0_2 := 500.0; END_IF;
IF rMPC_U_0_3 < 0.0 THEN rMPC_U_0_3 := 0.0; ELSIF rMPC_U_0_3 > 200.0 THEN rMPC_U_0_3 := 200.0; END_IF;
IF rMPC_U_0_4 < 0.0 THEN rMPC_U_0_4 := 0.0; ELSIF rMPC_U_0_4 > 800.0 THEN rMPC_U_0_4 := 800.0; END_IF;

(* Re-Calculated Control Gradient & Fine Step k = 1 *)
rMPC_Grad_1_1 :=
    (rB_1_1 * rMPC_Lambda_2_1)
  + (rB_2_1 * rMPC_Lambda_2_2)
  + (rB_3_1 * rMPC_Lambda_2_3)
  + (rB_4_1 * rMPC_Lambda_2_4)
  + (rB_5_1 * rMPC_Lambda_2_5)
  + (rB_6_1 * rMPC_Lambda_2_6)
  + (rB_7_1 * rMPC_Lambda_2_7)
  + (rB_8_1 * rMPC_Lambda_2_8)
  + (rMPC_R_Diag_1 * rMPC_U_1_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_1_1);
rMPC_U_1_1 := rMPC_U_1_1 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_1_1);

rMPC_Grad_1_2 :=
    (rB_1_2 * rMPC_Lambda_2_1)
  + (rB_2_2 * rMPC_Lambda_2_2)
  + (rB_3_2 * rMPC_Lambda_2_3)
  + (rB_4_2 * rMPC_Lambda_2_4)
  + (rB_5_2 * rMPC_Lambda_2_5)
  + (rB_6_2 * rMPC_Lambda_2_6)
  + (rB_7_2 * rMPC_Lambda_2_7)
  + (rB_8_2 * rMPC_Lambda_2_8)
  + (rMPC_R_Diag_2 * rMPC_U_1_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_1_2);
rMPC_U_1_2 := rMPC_U_1_2 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_1_2);

rMPC_Grad_1_3 :=
    (rB_1_3 * rMPC_Lambda_2_1)
  + (rB_2_3 * rMPC_Lambda_2_2)
  + (rB_3_3 * rMPC_Lambda_2_3)
  + (rB_4_3 * rMPC_Lambda_2_4)
  + (rB_5_3 * rMPC_Lambda_2_5)
  + (rB_6_3 * rMPC_Lambda_2_6)
  + (rB_7_3 * rMPC_Lambda_2_7)
  + (rB_8_3 * rMPC_Lambda_2_8)
  + (rMPC_R_Diag_3 * rMPC_U_1_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_1_3);
rMPC_U_1_3 := rMPC_U_1_3 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_1_3);

rMPC_Grad_1_4 :=
    (rB_1_4 * rMPC_Lambda_2_1)
  + (rB_2_4 * rMPC_Lambda_2_2)
  + (rB_3_4 * rMPC_Lambda_2_3)
  + (rB_4_4 * rMPC_Lambda_2_4)
  + (rB_5_4 * rMPC_Lambda_2_5)
  + (rB_6_4 * rMPC_Lambda_2_6)
  + (rB_7_4 * rMPC_Lambda_2_7)
  + (rB_8_4 * rMPC_Lambda_2_8)
  + (rMPC_R_Diag_4 * rMPC_U_1_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_1_4);
rMPC_U_1_4 := rMPC_U_1_4 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_1_4);

IF rMPC_U_1_1 < 0.0 THEN rMPC_U_1_1 := 0.0; ELSIF rMPC_U_1_1 > 1500.0 THEN rMPC_U_1_1 := 1500.0; END_IF;
IF rMPC_U_1_2 < 0.0 THEN rMPC_U_1_2 := 0.0; ELSIF rMPC_U_1_2 > 500.0 THEN rMPC_U_1_2 := 500.0; END_IF;
IF rMPC_U_1_3 < 0.0 THEN rMPC_U_1_3 := 0.0; ELSIF rMPC_U_1_3 > 200.0 THEN rMPC_U_1_3 := 200.0; END_IF;
IF rMPC_U_1_4 < 0.0 THEN rMPC_U_1_4 := 0.0; ELSIF rMPC_U_1_4 > 800.0 THEN rMPC_U_1_4 := 800.0; END_IF;

(* Re-Calculated Control Gradient & Fine Step k = 2 *)
rMPC_Grad_2_1 :=
    (rB_1_1 * rMPC_Lambda_3_1)
  + (rB_2_1 * rMPC_Lambda_3_2)
  + (rB_3_1 * rMPC_Lambda_3_3)
  + (rB_4_1 * rMPC_Lambda_3_4)
  + (rB_5_1 * rMPC_Lambda_3_5)
  + (rB_6_1 * rMPC_Lambda_3_6)
  + (rB_7_1 * rMPC_Lambda_3_7)
  + (rB_8_1 * rMPC_Lambda_3_8)
  + (rMPC_R_Diag_1 * rMPC_U_2_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_2_1);
rMPC_U_2_1 := rMPC_U_2_1 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_2_1);

rMPC_Grad_2_2 :=
    (rB_1_2 * rMPC_Lambda_3_1)
  + (rB_2_2 * rMPC_Lambda_3_2)
  + (rB_3_2 * rMPC_Lambda_3_3)
  + (rB_4_2 * rMPC_Lambda_3_4)
  + (rB_5_2 * rMPC_Lambda_3_5)
  + (rB_6_2 * rMPC_Lambda_3_6)
  + (rB_7_2 * rMPC_Lambda_3_7)
  + (rB_8_2 * rMPC_Lambda_3_8)
  + (rMPC_R_Diag_2 * rMPC_U_2_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_2_2);
rMPC_U_2_2 := rMPC_U_2_2 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_2_2);

rMPC_Grad_2_3 :=
    (rB_1_3 * rMPC_Lambda_3_1)
  + (rB_2_3 * rMPC_Lambda_3_2)
  + (rB_3_3 * rMPC_Lambda_3_3)
  + (rB_4_3 * rMPC_Lambda_3_4)
  + (rB_5_3 * rMPC_Lambda_3_5)
  + (rB_6_3 * rMPC_Lambda_3_6)
  + (rB_7_3 * rMPC_Lambda_3_7)
  + (rB_8_3 * rMPC_Lambda_3_8)
  + (rMPC_R_Diag_3 * rMPC_U_2_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_2_3);
rMPC_U_2_3 := rMPC_U_2_3 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_2_3);

rMPC_Grad_2_4 :=
    (rB_1_4 * rMPC_Lambda_3_1)
  + (rB_2_4 * rMPC_Lambda_3_2)
  + (rB_3_4 * rMPC_Lambda_3_3)
  + (rB_4_4 * rMPC_Lambda_3_4)
  + (rB_5_4 * rMPC_Lambda_3_5)
  + (rB_6_4 * rMPC_Lambda_3_6)
  + (rB_7_4 * rMPC_Lambda_3_7)
  + (rB_8_4 * rMPC_Lambda_3_8)
  + (rMPC_R_Diag_4 * rMPC_U_2_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_2_4);
rMPC_U_2_4 := rMPC_U_2_4 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_2_4);

IF rMPC_U_2_1 < 0.0 THEN rMPC_U_2_1 := 0.0; ELSIF rMPC_U_2_1 > 1500.0 THEN rMPC_U_2_1 := 1500.0; END_IF;
IF rMPC_U_2_2 < 0.0 THEN rMPC_U_2_2 := 0.0; ELSIF rMPC_U_2_2 > 500.0 THEN rMPC_U_2_2 := 500.0; END_IF;
IF rMPC_U_2_3 < 0.0 THEN rMPC_U_2_3 := 0.0; ELSIF rMPC_U_2_3 > 200.0 THEN rMPC_U_2_3 := 200.0; END_IF;
IF rMPC_U_2_4 < 0.0 THEN rMPC_U_2_4 := 0.0; ELSIF rMPC_U_2_4 > 800.0 THEN rMPC_U_2_4 := 800.0; END_IF;

(* Re-Calculated Control Gradient & Fine Step k = 3 *)
rMPC_Grad_3_1 :=
    (rB_1_1 * rMPC_Lambda_4_1)
  + (rB_2_1 * rMPC_Lambda_4_2)
  + (rB_3_1 * rMPC_Lambda_4_3)
  + (rB_4_1 * rMPC_Lambda_4_4)
  + (rB_5_1 * rMPC_Lambda_4_5)
  + (rB_6_1 * rMPC_Lambda_4_6)
  + (rB_7_1 * rMPC_Lambda_4_7)
  + (rB_8_1 * rMPC_Lambda_4_8)
  + (rMPC_R_Diag_1 * rMPC_U_3_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_3_1);
rMPC_U_3_1 := rMPC_U_3_1 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_3_1);

rMPC_Grad_3_2 :=
    (rB_1_2 * rMPC_Lambda_4_1)
  + (rB_2_2 * rMPC_Lambda_4_2)
  + (rB_3_2 * rMPC_Lambda_4_3)
  + (rB_4_2 * rMPC_Lambda_4_4)
  + (rB_5_2 * rMPC_Lambda_4_5)
  + (rB_6_2 * rMPC_Lambda_4_6)
  + (rB_7_2 * rMPC_Lambda_4_7)
  + (rB_8_2 * rMPC_Lambda_4_8)
  + (rMPC_R_Diag_2 * rMPC_U_3_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_3_2);
rMPC_U_3_2 := rMPC_U_3_2 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_3_2);

rMPC_Grad_3_3 :=
    (rB_1_3 * rMPC_Lambda_4_1)
  + (rB_2_3 * rMPC_Lambda_4_2)
  + (rB_3_3 * rMPC_Lambda_4_3)
  + (rB_4_3 * rMPC_Lambda_4_4)
  + (rB_5_3 * rMPC_Lambda_4_5)
  + (rB_6_3 * rMPC_Lambda_4_6)
  + (rB_7_3 * rMPC_Lambda_4_7)
  + (rB_8_3 * rMPC_Lambda_4_8)
  + (rMPC_R_Diag_3 * rMPC_U_3_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_3_3);
rMPC_U_3_3 := rMPC_U_3_3 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_3_3);

rMPC_Grad_3_4 :=
    (rB_1_4 * rMPC_Lambda_4_1)
  + (rB_2_4 * rMPC_Lambda_4_2)
  + (rB_3_4 * rMPC_Lambda_4_3)
  + (rB_4_4 * rMPC_Lambda_4_4)
  + (rB_5_4 * rMPC_Lambda_4_5)
  + (rB_6_4 * rMPC_Lambda_4_6)
  + (rB_7_4 * rMPC_Lambda_4_7)
  + (rB_8_4 * rMPC_Lambda_4_8)
  + (rMPC_R_Diag_4 * rMPC_U_3_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_3_4);
rMPC_U_3_4 := rMPC_U_3_4 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_3_4);

IF rMPC_U_3_1 < 0.0 THEN rMPC_U_3_1 := 0.0; ELSIF rMPC_U_3_1 > 1500.0 THEN rMPC_U_3_1 := 1500.0; END_IF;
IF rMPC_U_3_2 < 0.0 THEN rMPC_U_3_2 := 0.0; ELSIF rMPC_U_3_2 > 500.0 THEN rMPC_U_3_2 := 500.0; END_IF;
IF rMPC_U_3_3 < 0.0 THEN rMPC_U_3_3 := 0.0; ELSIF rMPC_U_3_3 > 200.0 THEN rMPC_U_3_3 := 200.0; END_IF;
IF rMPC_U_3_4 < 0.0 THEN rMPC_U_3_4 := 0.0; ELSIF rMPC_U_3_4 > 800.0 THEN rMPC_U_3_4 := 800.0; END_IF;

(* Re-Calculated Control Gradient & Fine Step k = 4 *)
rMPC_Grad_4_1 :=
    (rB_1_1 * rMPC_Lambda_5_1)
  + (rB_2_1 * rMPC_Lambda_5_2)
  + (rB_3_1 * rMPC_Lambda_5_3)
  + (rB_4_1 * rMPC_Lambda_5_4)
  + (rB_5_1 * rMPC_Lambda_5_5)
  + (rB_6_1 * rMPC_Lambda_5_6)
  + (rB_7_1 * rMPC_Lambda_5_7)
  + (rB_8_1 * rMPC_Lambda_5_8)
  + (rMPC_R_Diag_1 * rMPC_U_4_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_4_1);
rMPC_U_4_1 := rMPC_U_4_1 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_4_1);

rMPC_Grad_4_2 :=
    (rB_1_2 * rMPC_Lambda_5_1)
  + (rB_2_2 * rMPC_Lambda_5_2)
  + (rB_3_2 * rMPC_Lambda_5_3)
  + (rB_4_2 * rMPC_Lambda_5_4)
  + (rB_5_2 * rMPC_Lambda_5_5)
  + (rB_6_2 * rMPC_Lambda_5_6)
  + (rB_7_2 * rMPC_Lambda_5_7)
  + (rB_8_2 * rMPC_Lambda_5_8)
  + (rMPC_R_Diag_2 * rMPC_U_4_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_4_2);
rMPC_U_4_2 := rMPC_U_4_2 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_4_2);

rMPC_Grad_4_3 :=
    (rB_1_3 * rMPC_Lambda_5_1)
  + (rB_2_3 * rMPC_Lambda_5_2)
  + (rB_3_3 * rMPC_Lambda_5_3)
  + (rB_4_3 * rMPC_Lambda_5_4)
  + (rB_5_3 * rMPC_Lambda_5_5)
  + (rB_6_3 * rMPC_Lambda_5_6)
  + (rB_7_3 * rMPC_Lambda_5_7)
  + (rB_8_3 * rMPC_Lambda_5_8)
  + (rMPC_R_Diag_3 * rMPC_U_4_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_4_3);
rMPC_U_4_3 := rMPC_U_4_3 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_4_3);

rMPC_Grad_4_4 :=
    (rB_1_4 * rMPC_Lambda_5_1)
  + (rB_2_4 * rMPC_Lambda_5_2)
  + (rB_3_4 * rMPC_Lambda_5_3)
  + (rB_4_4 * rMPC_Lambda_5_4)
  + (rB_5_4 * rMPC_Lambda_5_5)
  + (rB_6_4 * rMPC_Lambda_5_6)
  + (rB_7_4 * rMPC_Lambda_5_7)
  + (rB_8_4 * rMPC_Lambda_5_8)
  + (rMPC_R_Diag_4 * rMPC_U_4_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_4_4);
rMPC_U_4_4 := rMPC_U_4_4 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_4_4);

IF rMPC_U_4_1 < 0.0 THEN rMPC_U_4_1 := 0.0; ELSIF rMPC_U_4_1 > 1500.0 THEN rMPC_U_4_1 := 1500.0; END_IF;
IF rMPC_U_4_2 < 0.0 THEN rMPC_U_4_2 := 0.0; ELSIF rMPC_U_4_2 > 500.0 THEN rMPC_U_4_2 := 500.0; END_IF;
IF rMPC_U_4_3 < 0.0 THEN rMPC_U_4_3 := 0.0; ELSIF rMPC_U_4_3 > 200.0 THEN rMPC_U_4_3 := 200.0; END_IF;
IF rMPC_U_4_4 < 0.0 THEN rMPC_U_4_4 := 0.0; ELSIF rMPC_U_4_4 > 800.0 THEN rMPC_U_4_4 := 800.0; END_IF;

(* Re-Calculated Control Gradient & Fine Step k = 5 *)
rMPC_Grad_5_1 :=
    (rB_1_1 * rMPC_Lambda_6_1)
  + (rB_2_1 * rMPC_Lambda_6_2)
  + (rB_3_1 * rMPC_Lambda_6_3)
  + (rB_4_1 * rMPC_Lambda_6_4)
  + (rB_5_1 * rMPC_Lambda_6_5)
  + (rB_6_1 * rMPC_Lambda_6_6)
  + (rB_7_1 * rMPC_Lambda_6_7)
  + (rB_8_1 * rMPC_Lambda_6_8)
  + (rMPC_R_Diag_1 * rMPC_U_5_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_5_1);
rMPC_U_5_1 := rMPC_U_5_1 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_5_1);

rMPC_Grad_5_2 :=
    (rB_1_2 * rMPC_Lambda_6_1)
  + (rB_2_2 * rMPC_Lambda_6_2)
  + (rB_3_2 * rMPC_Lambda_6_3)
  + (rB_4_2 * rMPC_Lambda_6_4)
  + (rB_5_2 * rMPC_Lambda_6_5)
  + (rB_6_2 * rMPC_Lambda_6_6)
  + (rB_7_2 * rMPC_Lambda_6_7)
  + (rB_8_2 * rMPC_Lambda_6_8)
  + (rMPC_R_Diag_2 * rMPC_U_5_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_5_2);
rMPC_U_5_2 := rMPC_U_5_2 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_5_2);

rMPC_Grad_5_3 :=
    (rB_1_3 * rMPC_Lambda_6_1)
  + (rB_2_3 * rMPC_Lambda_6_2)
  + (rB_3_3 * rMPC_Lambda_6_3)
  + (rB_4_3 * rMPC_Lambda_6_4)
  + (rB_5_3 * rMPC_Lambda_6_5)
  + (rB_6_3 * rMPC_Lambda_6_6)
  + (rB_7_3 * rMPC_Lambda_6_7)
  + (rB_8_3 * rMPC_Lambda_6_8)
  + (rMPC_R_Diag_3 * rMPC_U_5_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_5_3);
rMPC_U_5_3 := rMPC_U_5_3 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_5_3);

rMPC_Grad_5_4 :=
    (rB_1_4 * rMPC_Lambda_6_1)
  + (rB_2_4 * rMPC_Lambda_6_2)
  + (rB_3_4 * rMPC_Lambda_6_3)
  + (rB_4_4 * rMPC_Lambda_6_4)
  + (rB_5_4 * rMPC_Lambda_6_5)
  + (rB_6_4 * rMPC_Lambda_6_6)
  + (rB_7_4 * rMPC_Lambda_6_7)
  + (rB_8_4 * rMPC_Lambda_6_8)
  + (rMPC_R_Diag_4 * rMPC_U_5_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_5_4);
rMPC_U_5_4 := rMPC_U_5_4 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_5_4);

IF rMPC_U_5_1 < 0.0 THEN rMPC_U_5_1 := 0.0; ELSIF rMPC_U_5_1 > 1500.0 THEN rMPC_U_5_1 := 1500.0; END_IF;
IF rMPC_U_5_2 < 0.0 THEN rMPC_U_5_2 := 0.0; ELSIF rMPC_U_5_2 > 500.0 THEN rMPC_U_5_2 := 500.0; END_IF;
IF rMPC_U_5_3 < 0.0 THEN rMPC_U_5_3 := 0.0; ELSIF rMPC_U_5_3 > 200.0 THEN rMPC_U_5_3 := 200.0; END_IF;
IF rMPC_U_5_4 < 0.0 THEN rMPC_U_5_4 := 0.0; ELSIF rMPC_U_5_4 > 800.0 THEN rMPC_U_5_4 := 800.0; END_IF;

(* Re-Calculated Control Gradient & Fine Step k = 6 *)
rMPC_Grad_6_1 :=
    (rB_1_1 * rMPC_Lambda_7_1)
  + (rB_2_1 * rMPC_Lambda_7_2)
  + (rB_3_1 * rMPC_Lambda_7_3)
  + (rB_4_1 * rMPC_Lambda_7_4)
  + (rB_5_1 * rMPC_Lambda_7_5)
  + (rB_6_1 * rMPC_Lambda_7_6)
  + (rB_7_1 * rMPC_Lambda_7_7)
  + (rB_8_1 * rMPC_Lambda_7_8)
  + (rMPC_R_Diag_1 * rMPC_U_6_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_6_1);
rMPC_U_6_1 := rMPC_U_6_1 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_6_1);

rMPC_Grad_6_2 :=
    (rB_1_2 * rMPC_Lambda_7_1)
  + (rB_2_2 * rMPC_Lambda_7_2)
  + (rB_3_2 * rMPC_Lambda_7_3)
  + (rB_4_2 * rMPC_Lambda_7_4)
  + (rB_5_2 * rMPC_Lambda_7_5)
  + (rB_6_2 * rMPC_Lambda_7_6)
  + (rB_7_2 * rMPC_Lambda_7_7)
  + (rB_8_2 * rMPC_Lambda_7_8)
  + (rMPC_R_Diag_2 * rMPC_U_6_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_6_2);
rMPC_U_6_2 := rMPC_U_6_2 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_6_2);

rMPC_Grad_6_3 :=
    (rB_1_3 * rMPC_Lambda_7_1)
  + (rB_2_3 * rMPC_Lambda_7_2)
  + (rB_3_3 * rMPC_Lambda_7_3)
  + (rB_4_3 * rMPC_Lambda_7_4)
  + (rB_5_3 * rMPC_Lambda_7_5)
  + (rB_6_3 * rMPC_Lambda_7_6)
  + (rB_7_3 * rMPC_Lambda_7_7)
  + (rB_8_3 * rMPC_Lambda_7_8)
  + (rMPC_R_Diag_3 * rMPC_U_6_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_6_3);
rMPC_U_6_3 := rMPC_U_6_3 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_6_3);

rMPC_Grad_6_4 :=
    (rB_1_4 * rMPC_Lambda_7_1)
  + (rB_2_4 * rMPC_Lambda_7_2)
  + (rB_3_4 * rMPC_Lambda_7_3)
  + (rB_4_4 * rMPC_Lambda_7_4)
  + (rB_5_4 * rMPC_Lambda_7_5)
  + (rB_6_4 * rMPC_Lambda_7_6)
  + (rB_7_4 * rMPC_Lambda_7_7)
  + (rB_8_4 * rMPC_Lambda_7_8)
  + (rMPC_R_Diag_4 * rMPC_U_6_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_6_4);
rMPC_U_6_4 := rMPC_U_6_4 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_6_4);

IF rMPC_U_6_1 < 0.0 THEN rMPC_U_6_1 := 0.0; ELSIF rMPC_U_6_1 > 1500.0 THEN rMPC_U_6_1 := 1500.0; END_IF;
IF rMPC_U_6_2 < 0.0 THEN rMPC_U_6_2 := 0.0; ELSIF rMPC_U_6_2 > 500.0 THEN rMPC_U_6_2 := 500.0; END_IF;
IF rMPC_U_6_3 < 0.0 THEN rMPC_U_6_3 := 0.0; ELSIF rMPC_U_6_3 > 200.0 THEN rMPC_U_6_3 := 200.0; END_IF;
IF rMPC_U_6_4 < 0.0 THEN rMPC_U_6_4 := 0.0; ELSIF rMPC_U_6_4 > 800.0 THEN rMPC_U_6_4 := 800.0; END_IF;

(* Re-Calculated Control Gradient & Fine Step k = 7 *)
rMPC_Grad_7_1 :=
    (rB_1_1 * rMPC_Lambda_8_1)
  + (rB_2_1 * rMPC_Lambda_8_2)
  + (rB_3_1 * rMPC_Lambda_8_3)
  + (rB_4_1 * rMPC_Lambda_8_4)
  + (rB_5_1 * rMPC_Lambda_8_5)
  + (rB_6_1 * rMPC_Lambda_8_6)
  + (rB_7_1 * rMPC_Lambda_8_7)
  + (rB_8_1 * rMPC_Lambda_8_8)
  + (rMPC_R_Diag_1 * rMPC_U_7_1)
  + (rMPC_RDelta_Diag_1 * rMPC_DeltaU_7_1);
rMPC_U_7_1 := rMPC_U_7_1 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_7_1);

rMPC_Grad_7_2 :=
    (rB_1_2 * rMPC_Lambda_8_1)
  + (rB_2_2 * rMPC_Lambda_8_2)
  + (rB_3_2 * rMPC_Lambda_8_3)
  + (rB_4_2 * rMPC_Lambda_8_4)
  + (rB_5_2 * rMPC_Lambda_8_5)
  + (rB_6_2 * rMPC_Lambda_8_6)
  + (rB_7_2 * rMPC_Lambda_8_7)
  + (rB_8_2 * rMPC_Lambda_8_8)
  + (rMPC_R_Diag_2 * rMPC_U_7_2)
  + (rMPC_RDelta_Diag_2 * rMPC_DeltaU_7_2);
rMPC_U_7_2 := rMPC_U_7_2 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_7_2);

rMPC_Grad_7_3 :=
    (rB_1_3 * rMPC_Lambda_8_1)
  + (rB_2_3 * rMPC_Lambda_8_2)
  + (rB_3_3 * rMPC_Lambda_8_3)
  + (rB_4_3 * rMPC_Lambda_8_4)
  + (rB_5_3 * rMPC_Lambda_8_5)
  + (rB_6_3 * rMPC_Lambda_8_6)
  + (rB_7_3 * rMPC_Lambda_8_7)
  + (rB_8_3 * rMPC_Lambda_8_8)
  + (rMPC_R_Diag_3 * rMPC_U_7_3)
  + (rMPC_RDelta_Diag_3 * rMPC_DeltaU_7_3);
rMPC_U_7_3 := rMPC_U_7_3 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_7_3);

rMPC_Grad_7_4 :=
    (rB_1_4 * rMPC_Lambda_8_1)
  + (rB_2_4 * rMPC_Lambda_8_2)
  + (rB_3_4 * rMPC_Lambda_8_3)
  + (rB_4_4 * rMPC_Lambda_8_4)
  + (rB_5_4 * rMPC_Lambda_8_5)
  + (rB_6_4 * rMPC_Lambda_8_6)
  + (rB_7_4 * rMPC_Lambda_8_7)
  + (rB_8_4 * rMPC_Lambda_8_8)
  + (rMPC_R_Diag_4 * rMPC_U_7_4)
  + (rMPC_RDelta_Diag_4 * rMPC_DeltaU_7_4);
rMPC_U_7_4 := rMPC_U_7_4 - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_7_4);

IF rMPC_U_7_1 < 0.0 THEN rMPC_U_7_1 := 0.0; ELSIF rMPC_U_7_1 > 1500.0 THEN rMPC_U_7_1 := 1500.0; END_IF;
IF rMPC_U_7_2 < 0.0 THEN rMPC_U_7_2 := 0.0; ELSIF rMPC_U_7_2 > 500.0 THEN rMPC_U_7_2 := 500.0; END_IF;
IF rMPC_U_7_3 < 0.0 THEN rMPC_U_7_3 := 0.0; ELSIF rMPC_U_7_3 > 200.0 THEN rMPC_U_7_3 := 200.0; END_IF;
IF rMPC_U_7_4 < 0.0 THEN rMPC_U_7_4 := 0.0; ELSIF rMPC_U_7_4 > 800.0 THEN rMPC_U_7_4 := 800.0; END_IF;

(* ========================================================================= *)
(* Step 4.3: RECEDING-HORIZON ACTUATOR COMMITMENT (u[0] -> ACTUATORS)        *)
(* ========================================================================= *)
rTempCalcVar1 := rMPC_U_0_1 - rU_Prev_1;
IF rTempCalcVar1 > 0.50 THEN
    rHeaterPowerSetpoint_kW := rU_Prev_1 + 0.50;
ELSIF rTempCalcVar1 < -0.50 THEN
    rHeaterPowerSetpoint_kW := rU_Prev_1 - 0.50;
ELSE
    rHeaterPowerSetpoint_kW := rMPC_U_0_1;
END_IF;
rU_Prev_1 := rHeaterPowerSetpoint_kW;

rTempCalcVar2 := rMPC_U_0_2 - rU_Prev_2;
IF rTempCalcVar2 > 0.15 THEN
    rSeedLiftVelocityCmd_mm_h := rU_Prev_2 + 0.15;
ELSIF rTempCalcVar2 < -0.15 THEN
    rSeedLiftVelocityCmd_mm_h := rU_Prev_2 - 0.15;
ELSE
    rSeedLiftVelocityCmd_mm_h := rMPC_U_0_2;
END_IF;
rU_Prev_2 := rSeedLiftVelocityCmd_mm_h;

rCrucibleLiftVelocityCmd_mm_h := rMPC_U_0_3;
rU_Prev_3 := rCrucibleLiftVelocityCmd_mm_h;

rCuspUpperCoilCurrentCmd_A := rMPC_U_0_4;
rCuspLowerCoilCurrentCmd_A := rMPC_U_0_4;
rU_Prev_4 := rMPC_U_0_4;

IF rHeaterPowerSetpoint_kW > 10.0 THEN
    rTempCalcVar1 := rHeaterPowerSetpoint_kW / 1500.0;
    IF rTempCalcVar1 > 1.0 THEN rTempCalcVar1 := 1.0; END_IF;
    rHeaterPWM_DutyCycle_pct := rTempCalcVar1 * 100.0;
    rHeaterThyristorFiringAngle_deg := (1.0 - rTempCalcVar1) * 90.0;
ELSE
    rHeaterPWM_DutyCycle_pct := 0.0;
    rHeaterThyristorFiringAngle_deg := 180.0;
END_IF;

(*
=========================================================================================
  PHASE 5: DETERMINISTIC 17-STAGE PACKML FSM WITH 12 UNROLLED CRYSTAL GROWTH SUB-PHASES
=========================================================================================
*)
(* PackML State Dwell Timer Execution *)
tPackMLStateDwellTimer(IN := (ePackMLStateCurrent = ePackMLStatePrevious), PT := timeStateDwellDuration);
ePackMLStatePrevious := ePackMLStateCurrent;
iPackMLState := ePackMLStateCurrent;

CASE ePackMLStateCurrent OF
    1: (* --- 1: STOPPED --- *)
        bProcessExecuting := FALSE;
        bProcessComplete  := FALSE;
        bProcessAborted   := FALSE;
        bSeedDriveBrakeRelease     := FALSE; (* Electromagnetic brake engaged *)
        bCrucibleDriveBrakeRelease := FALSE; (* Electromagnetic brake engaged *)
        bVacuumRoughingValveCmd    := FALSE;
        bTurboMolecularPumpValveCmd:= FALSE;
        rSeedLiftVelocityCmd_mm_h  := 0.0;
        rCrucibleLiftVelocityCmd_mm_h := 0.0;
        rSeedRotationVelocityCmd_rpm  := 0.0;
        rCrucibleRotationVelocityCmd_rpm := 0.0;
        rHeaterPowerSetpoint_kW    := 0.0;
        rCuspUpperCoilCurrentCmd_A := 0.0;
        rCuspLowerCoilCurrentCmd_A := 0.0;
        IF bMasterReset AND bSafetyLoopHealthy THEN
            timeStateDwellDuration := T#1S;
            ePackMLStateCurrent := 17; (* Transition to RESETTING *)
        END_IF;

    17: (* --- 17: RESETTING --- *)
        bProcessExecuting := FALSE;
        (* Initialize auxiliary systems, verify cooling water flow *)
        IF bCoolingWaterFlowSwitchOk AND bArgonLowPressureSwitch THEN
            IF tPackMLStateDwellTimer.Q THEN
                timeStateDwellDuration := T#2S;
                ePackMLStateCurrent := 3; (* Transition to IDLE *)
            END_IF;
        ELSE
            ePackMLStateCurrent := 1; (* Abort reset back to STOPPED *)
        END_IF;

    3: (* --- 3: IDLE --- *)
        bProcessExecuting := FALSE;
        bProcessComplete  := FALSE;
        bProcessAborted   := FALSE;
        IF bAutoModeSelected AND bMasterEnable AND bRecipeStartCommand AND bSafetyLoopHealthy THEN
            timeStateDwellDuration := T#2S;
            ePackMLStateCurrent := 2; (* Transition to STARTING *)
        END_IF;

    2: (* --- 2: STARTING --- *)
        bProcessExecuting := TRUE;
        bSeedDriveBrakeRelease     := TRUE;
        bCrucibleDriveBrakeRelease := TRUE;
        (* Verify all sensor triads healthy and initial chamber vacuum *)
        IF (iPyrometer_HealthyChannelCount >= 2) AND (iHeaterTC_HealthyChannelCount >= 2) AND (iVacuum_HealthyChannelCount >= 2) THEN
            IF tPackMLStateDwellTimer.Q THEN
                iCrystalPhaseCurrent := 1; (* Initialize to Crystal Growth Sub-Phase 1 *)
                timeStateDwellDuration := T#5S;
                ePackMLStateCurrent := 10; (* Transition to EXECUTE *)
            END_IF;
        END_IF;

    10: (* --- 10: EXECUTE (PRODUCTION CRYSTAL PULLING AUTOMATION) --- *)
        bProcessExecuting := TRUE;
        iCrystalPullingPhase := iCrystalPhaseCurrent;
        tCrystalPhaseDwellTimer(IN := (iCrystalPhaseCurrent = iCrystalPhasePrevious), PT := timePhaseDwellDuration);
        iCrystalPhasePrevious := iCrystalPhaseCurrent;

        (* 12-STAGE NESTED CRYSTAL GROWTH SUB-PHASE MACHINE *)
        CASE iCrystalPhaseCurrent OF
            1: (* Sub-Phase 1: Chamber Roughing & Turbo Molecular Pump High Vacuum *)
                bVacuumRoughingValveCmd     := TRUE;
                bTurboMolecularPumpValveCmd := (rVotedChamberVacuum_mbar < 0.1);
                rArgonMassFlowCmd_sccm      := 500.0; (* Base purge *)
                rVacuumThrottleValvePos_pct := 100.0;
                rHeaterPowerSetpoint_kW     := 50.0;  (* Bakeout warm-up *)
                rSeedRotationVelocityCmd_rpm   := 0.0;
                rCrucibleRotationVelocityCmd_rpm := 0.0;
                IF (rVotedChamberVacuum_mbar < 0.005) AND tCrystalPhaseDwellTimer.Q THEN
                    timePhaseDwellDuration := T#10S;
                    iCrystalPhaseCurrent := 2; (* Advance to Melt-Down *)
                END_IF;

            2: (* Sub-Phase 2: Poly-Silicon Melt-Down 1,420 C *)
                bVacuumRoughingValveCmd     := TRUE;
                bTurboMolecularPumpValveCmd := TRUE;
                rArgonMassFlowCmd_sccm      := 2500.0; (* Flush SiO volatile vapors *)
                rVacuumThrottleValvePos_pct := 35.0;   (* Regulate furnace pressure to 15 mbar *)
                rHeaterPowerSetpoint_kW     := 1250.0; (* 1.25 MW high-power melting ramp *)
                rCrucibleRotationVelocityCmd_rpm := 5.0; (* Slow melt rotation *)
                rSeedRotationVelocityCmd_rpm   := 0.0;
                rCuspUpperCoilCurrentCmd_A  := 200.0;  (* 0.2 T melt stabilization *)
                rCuspLowerCoilCurrentCmd_A  := 200.0;
                IF (rVotedMeltSurfaceTemp_C >= 1445.0) AND (rVotedCrucibleWeight_kg > 50.0) AND tCrystalPhaseDwellTimer.Q THEN
                    timePhaseDwellDuration := T#15S;
                    iCrystalPhaseCurrent := 3; (* Advance to Stabilization Dwell *)
                END_IF;

            3: (* Sub-Phase 3: Temperature Stabilization Dwell & Superheat Soak *)
                rHeaterPowerSetpoint_kW     := 680.0;  (* Steady-state idle power *)
                rCrucibleRotationVelocityCmd_rpm := 8.0;
                rSeedRotationVelocityCmd_rpm   := 15.0; (* Seed rod pre-rotation *)
                rCuspUpperCoilCurrentCmd_A  := 400.0;  (* 0.4 T transverse damping *)
                rCuspLowerCoilCurrentCmd_A  := 400.0;
                IF (ABS(rVotedMeltSurfaceTemp_C - 1425.0) < 3.0) AND tCrystalPhaseDwellTimer.Q THEN
                    timePhaseDwellDuration := T#10S;
                    iCrystalPhaseCurrent := 4; (* Advance to Seed Dip *)
                END_IF;

            4: (* Sub-Phase 4: Seed Crystal Dip & Thermal Wetting *)
                rCrucibleRotationVelocityCmd_rpm := 10.0;
                rSeedRotationVelocityCmd_rpm   := 18.0; (* Counter-rotation *)
                rSeedLiftVelocityCmd_mm_h   := -120.0; (* Lower seed towards melt *)
                (* Detect meniscus contact via optical pyrometer brightness surge or load cell tension *)
                IF (rMeniscusHeightOptical_mm > 1.5) OR (rVotedMeltSurfaceTemp_C < 1422.0) THEN
                    rSeedLiftVelocityCmd_mm_h := 0.0; (* Halt seed lowering *)
                    IF tCrystalPhaseDwellTimer.Q THEN
                        timePhaseDwellDuration := T#15S;
                        iCrystalPhaseCurrent := 5; (* Advance to Dash Necking *)
                    END_IF;
                END_IF;

            5: (* Sub-Phase 5: Dash Necking 3 mm Diameter Dislocation Filter *)
                (* Pull rapidly at 350-450 mm/h to neck down crystal diameter to ~3 mm *)
                (* Propagates dislocations out to crystal surface along {111} slip planes *)
                rRecipeTargetDiameter_mm    := 3.2;   (* Neck target diameter [mm] *)
                rRecipeTargetPullSpeed_mm_h := 380.0; (* Fast pull rate [mm/h] *)
                rHeaterPowerSetpoint_kW     := 675.0;
                rCrucibleRotationVelocityCmd_rpm := 12.0;
                rSeedRotationVelocityCmd_rpm   := 20.0;
                IF (rCurrentIngotLength_mm >= rRecipeNeckLengthTarget_mm) AND (rEstimatedDiameter_mm <= 4.0) THEN
                    timePhaseDwellDuration := T#10S;
                    iCrystalPhaseCurrent := 6; (* Advance to Crown / Shoulder Expansion *)
                END_IF;

            6: (* Sub-Phase 6: Crown / Shoulder Expansion to 300 mm *)
                (* Decelerate pull velocity and trim heater power to flare crystal out to 305 mm *)
                rRecipeTargetDiameter_mm    := 305.0; (* Slight oversize for machining grind *)
                rRecipeTargetPullSpeed_mm_h := 45.0;  (* Slow pull rate for radial growth *)
                rHeaterPowerSetpoint_kW     := 655.0; (* Lower power to encourage crystallization *)
                rCrucibleRotationVelocityCmd_rpm := 10.0;
                rSeedRotationVelocityCmd_rpm   := 16.0;
                IF (rEstimatedDiameter_mm >= 298.0) AND tCrystalPhaseDwellTimer.Q THEN
                    timePhaseDwellDuration := T#10S;
                    iCrystalPhaseCurrent := 7; (* Advance to Shoulder-to-Body Transition *)
                END_IF;

            7: (* Sub-Phase 7: Shoulder-to-Body Roll-Over Transition *)
                (* Smooth fillet knee transition from conical shoulder to vertical cylinder *)
                rRecipeTargetDiameter_mm    := 300.0; (* Target 12-inch body diameter [mm] *)
                rRecipeTargetPullSpeed_mm_h := 70.0;  (* Ramp pull speed towards steady state *)
                rHeaterPowerSetpoint_kW     := 662.0;
                rCrucibleRotationVelocityCmd_rpm := 8.0;
                rSeedRotationVelocityCmd_rpm   := 14.0;
                IF (ABS(rEstimatedDiameter_mm - 300.0) < 1.0) AND tCrystalPhaseDwellTimer.Q THEN
                    timePhaseDwellDuration := T#20S;
                    iCrystalPhaseCurrent := 8; (* Advance to Main Body Pulling *)
                END_IF;

            8: (* Sub-Phase 8: Main Body Steady-State Crystal Pulling *)
                (* Maintain tight diameter regulation 300.0 +/- 0.2 mm, Voronkov v/Gs control, Oi control *)
                rRecipeTargetDiameter_mm    := 300.0;
                rRecipeTargetPullSpeed_mm_h := 85.0;  (* Nominal crystal growth pull velocity *)
                rCrucibleRotationVelocityCmd_rpm := 8.5;
                rSeedRotationVelocityCmd_rpm   := 12.0;
                rCuspUpperCoilCurrentCmd_A  := 550.0; (* High magnetic damping for turbulent suppression *)
                rCuspLowerCoilCurrentCmd_A  := 550.0;
                IF (rCurrentIngotLength_mm >= rRecipeTargetBodyLength_mm) OR (rRemainingSiliconMelt_kg < 25.0) THEN
                    timePhaseDwellDuration := T#15S;
                    iCrystalPhaseCurrent := 9; (* Advance to Tail-Out Tapering *)
                END_IF;

            9: (* Sub-Phase 9: Tail-Out Tapering & Thermal Separation *)
                (* Accelerate pull velocity and increase power to smoothly taper diameter to zero *)
                (* Prevents thermal shock slip dislocations from propagating back into ingot body *)
                rRecipeTargetDiameter_mm    := 10.0;
                rRecipeTargetPullSpeed_mm_h := 220.0; (* Accelerated pull *)
                rHeaterPowerSetpoint_kW     := 720.0; (* Higher power to detach meniscus *)
                IF (rEstimatedDiameter_mm <= 15.0) OR (rMeniscusHeightOptical_mm < 0.5) THEN
                    rSeedLiftVelocityCmd_mm_h := 300.0; (* Rapid lift to separate crystal from melt *)
                    IF tCrystalPhaseDwellTimer.Q THEN
                        timePhaseDwellDuration := T#20S;
                        iCrystalPhaseCurrent := 10; (* Advance to Ingot Cooling *)
                    END_IF;
                END_IF;

            10: (* Sub-Phase 10: Ingot Cooling in Upper Receiving Chamber *)
                rHeaterPowerSetpoint_kW     := 150.0; (* Ramp down main furnace heater *)
                rSeedLiftVelocityCmd_mm_h   := 500.0; (* Fast lift crystal into upper chamber *)
                rSeedRotationVelocityCmd_rpm:= 2.0;   (* Slow rotation for symmetric radiation cooling *)
                rCrucibleRotationVelocityCmd_rpm := 0.0;
                rCuspUpperCoilCurrentCmd_A  := 0.0;
                rCuspLowerCoilCurrentCmd_A  := 0.0;
                IF (rVotedSeedPosition_mm >= 2800.0) AND tCrystalPhaseDwellTimer.Q THEN
                    timePhaseDwellDuration := T#10S;
                    iCrystalPhaseCurrent := 11; (* Advance to Gate Valve Lock *)
                END_IF;

            11: (* Sub-Phase 11: Isolation Gate Valve Lock & Vacuum Sealing *)
                rSeedLiftVelocityCmd_mm_h   := 0.0;
                rSeedRotationVelocityCmd_rpm:= 0.0;
                bIsolationGateValveCmd      := FALSE; (* Close isolation gate valve *)
                IF bUpperChamberInterlockChA AND bUpperChamberInterlockChB THEN
                    IF tCrystalPhaseDwellTimer.Q THEN
                        timePhaseDwellDuration := T#10S;
                        iCrystalPhaseCurrent := 12; (* Advance to Unloading Handshake *)
                    END_IF;
                END_IF;

            12: (* Sub-Phase 12: Ingot Unloading Handshake with Overhead Crane *)
                bProcessComplete := TRUE;
                IF tCrystalPhaseDwellTimer.Q THEN
                    timeStateDwellDuration := T#5S;
                    ePackMLStateCurrent := 11; (* Transition to COMPLETING *)
                END_IF;
        END_CASE;

        (* Abort Guard inside EXECUTE *)
        IF bRecipeAbortCommand OR (NOT bSafetyLoopHealthy) OR bAlarm_MeltTempRunaway_HH_Active OR bAlarm_CoolingFlowLoss_LL_Active THEN
            ePackMLStateCurrent := 13; (* Transition to ABORTING *)
        END_IF;

    11: (* --- 11: COMPLETING --- *)
        bProcessExecuting := FALSE;
        bProcessComplete  := TRUE;
        rHeaterPowerSetpoint_kW := 0.0;
        IF tPackMLStateDwellTimer.Q THEN
            timeStateDwellDuration := T#2S;
            ePackMLStateCurrent := 12; (* Transition to COMPLETE *)
        END_IF;

    12: (* --- 12: COMPLETE --- *)
        bProcessExecuting := FALSE;
        bProcessComplete  := TRUE;
        IF bMasterReset THEN
            timeStateDwellDuration := T#2S;
            ePackMLStateCurrent := 17; (* Transition to RESETTING *)
        END_IF;

    4: (* --- 4: SUSPENDING --- *)
        rSeedLiftVelocityCmd_mm_h := 0.0;
        IF tPackMLStateDwellTimer.Q THEN
            ePackMLStateCurrent := 5; (* Transition to SUSPENDED *)
        END_IF;

    5: (* --- 5: SUSPENDED --- *)
        rSeedLiftVelocityCmd_mm_h := 0.0;
        IF bMasterReset AND bSafetyLoopHealthy THEN
            ePackMLStateCurrent := 6; (* Transition to UNSUSPENDING *)
        END_IF;

    6: (* --- 6: UNSUSPENDING --- *)
        IF tPackMLStateDwellTimer.Q THEN
            ePackMLStateCurrent := 10; (* Return to EXECUTE *)
        END_IF;

    7: (* --- 7: HOLDING --- *)
        rSeedLiftVelocityCmd_mm_h := 0.0;
        IF tPackMLStateDwellTimer.Q THEN
            ePackMLStateCurrent := 8; (* Transition to HELD *)
        END_IF;

    8: (* --- 8: HELD --- *)
        rSeedLiftVelocityCmd_mm_h := 0.0;
        IF bRecipeStartCommand THEN
            ePackMLStateCurrent := 9; (* Transition to UNHOLDING *)
        END_IF;

    9: (* --- 9: UNHOLDING --- *)
        IF tPackMLStateDwellTimer.Q THEN
            ePackMLStateCurrent := 10; (* Return to EXECUTE *)
        END_IF;

    13: (* --- 13: ABORTING --- *)
        bProcessExecuting := FALSE;
        bProcessAborted   := TRUE;
        rHeaterPowerSetpoint_kW := 0.0;
        rSeedLiftVelocityCmd_mm_h := 0.0;
        rCrucibleLiftVelocityCmd_mm_h := 0.0;
        rSeedRotationVelocityCmd_rpm := 0.0;
        rCrucibleRotationVelocityCmd_rpm := 0.0;
        bHeaterCrowbarShuntActive := TRUE;
        IF tPackMLStateDwellTimer.Q THEN
            timeStateDwellDuration := T#2S;
            ePackMLStateCurrent := 14; (* Transition to ABORTED *)
        END_IF;

    14: (* --- 14: ABORTED --- *)
        bProcessExecuting := FALSE;
        bProcessAborted   := TRUE;
        IF bMasterReset AND bSafetyLoopHealthy THEN
            timeStateDwellDuration := T#2S;
            ePackMLStateCurrent := 15; (* Transition to CLEARING *)
        END_IF;

    15: (* --- 15: CLEARING --- *)
        bHeaterCrowbarShuntActive := FALSE;
        IF tPackMLStateDwellTimer.Q THEN
            timeStateDwellDuration := T#2S;
            ePackMLStateCurrent := 1; (* Transition to STOPPED *)
        END_IF;

    16: (* --- 16: STOPPING --- *)
        rSeedLiftVelocityCmd_mm_h := 0.0;
        rCrucibleLiftVelocityCmd_mm_h := 0.0;
        IF tPackMLStateDwellTimer.Q THEN
            timeStateDwellDuration := T#2S;
            ePackMLStateCurrent := 1; (* Transition to STOPPED *)
        END_IF;
END_CASE;

(*
=========================================================================================
  PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE
=========================================================================================
*)
(* --- 1. MELT TEMPERATURE RUNAWAY TRIP (HH / H) --- *)
tAlarm_MeltTempRunaway_HH_Debounce(IN := (rVotedMeltSurfaceTemp_C > rAlarm_MeltTempRunaway_HH_Limit), PT := T#200MS);
IF tAlarm_MeltTempRunaway_HH_Debounce.Q THEN
    bAlarm_MeltTempRunaway_HH_Active := TRUE;
ELSIF (rVotedMeltSurfaceTemp_C < (rAlarm_MeltTempRunaway_HH_Limit - rAlarm_MeltTempRunaway_Deadband)) AND bAlarm_MeltTempRunaway_Ack THEN
    bAlarm_MeltTempRunaway_HH_Active := FALSE;
END_IF;

IF (rVotedMeltSurfaceTemp_C > rAlarm_MeltTempRunaway_H_Limit) THEN
    bAlarm_MeltTempRunaway_H_Active := TRUE;
ELSIF (rVotedMeltSurfaceTemp_C < (rAlarm_MeltTempRunaway_H_Limit - rAlarm_MeltTempRunaway_Deadband)) THEN
    bAlarm_MeltTempRunaway_H_Active := FALSE;
END_IF;

(* --- 2. MELT FREEZING MENISCUS COLLAPSE TRIP (LL / L) --- *)
tAlarm_MeltTempFreeze_LL_Debounce(IN := (rVotedMeltSurfaceTemp_C < rAlarm_MeltTempFreeze_LL_Limit), PT := T#300MS);
IF tAlarm_MeltTempFreeze_LL_Debounce.Q THEN
    bAlarm_MeltTempFreeze_LL_Active := TRUE;
ELSIF (rVotedMeltSurfaceTemp_C > (rAlarm_MeltTempFreeze_LL_Limit + rAlarm_MeltTempFreeze_Deadband)) AND bAlarm_MeltTempFreeze_Ack THEN
    bAlarm_MeltTempFreeze_LL_Active := FALSE;
END_IF;

IF (rVotedMeltSurfaceTemp_C < rAlarm_MeltTempFreeze_L_Limit) THEN
    bAlarm_MeltTempFreeze_L_Active := TRUE;
ELSIF (rVotedMeltSurfaceTemp_C > (rAlarm_MeltTempFreeze_L_Limit + rAlarm_MeltTempFreeze_Deadband)) THEN
    bAlarm_MeltTempFreeze_L_Active := FALSE;
END_IF;

(* --- 3. CHAMBER VACUUM LOSS (HH / H) --- *)
tAlarm_ChamberVacuumLoss_HH_Debounce(IN := (rVotedChamberVacuum_mbar > rAlarm_ChamberVacuumLoss_HH_Limit), PT := T#500MS);
IF tAlarm_ChamberVacuumLoss_HH_Debounce.Q THEN
    bAlarm_ChamberVacuumLoss_HH_Active := TRUE;
ELSIF (rVotedChamberVacuum_mbar < (rAlarm_ChamberVacuumLoss_HH_Limit - rAlarm_ChamberVacuumLoss_Deadband)) AND bAlarm_ChamberVacuumLoss_Ack THEN
    bAlarm_ChamberVacuumLoss_HH_Active := FALSE;
END_IF;

IF (rVotedChamberVacuum_mbar > rAlarm_ChamberVacuumLoss_H_Limit) THEN
    bAlarm_ChamberVacuumLoss_H_Active := TRUE;
ELSIF (rVotedChamberVacuum_mbar < (rAlarm_ChamberVacuumLoss_H_Limit - rAlarm_ChamberVacuumLoss_Deadband)) THEN
    bAlarm_ChamberVacuumLoss_H_Active := FALSE;
END_IF;

(* --- 4. INGOT DIAMETER HIGH DEVIATION (HH / H) --- *)
tAlarm_DiameterHighDev_HH_Debounce(IN := (rDiameterTrackingError_mm < -rAlarm_DiameterHighDev_HH_Limit), PT := T#1000MS);
IF tAlarm_DiameterHighDev_HH_Debounce.Q THEN
    bAlarm_DiameterHighDev_HH_Active := TRUE;
ELSIF (rDiameterTrackingError_mm > -(rAlarm_DiameterHighDev_HH_Limit - rAlarm_DiameterHighDev_Deadband)) AND bAlarm_DiameterHighDev_Ack THEN
    bAlarm_DiameterHighDev_HH_Active := FALSE;
END_IF;

IF (rDiameterTrackingError_mm < -rAlarm_DiameterHighDev_H_Limit) THEN
    bAlarm_DiameterHighDev_H_Active := TRUE;
ELSIF (rDiameterTrackingError_mm > -(rAlarm_DiameterHighDev_H_Limit - rAlarm_DiameterHighDev_Deadband)) THEN
    bAlarm_DiameterHighDev_H_Active := FALSE;
END_IF;

(* --- 5. INGOT DIAMETER LOW DEVIATION (LL / L) --- *)
tAlarm_DiameterLowDev_LL_Debounce(IN := (rDiameterTrackingError_mm > -rAlarm_DiameterLowDev_LL_Limit), PT := T#1000MS);
IF tAlarm_DiameterLowDev_LL_Debounce.Q THEN
    bAlarm_DiameterLowDev_LL_Active := TRUE;
ELSIF (rDiameterTrackingError_mm < -(rAlarm_DiameterLowDev_LL_Limit + rAlarm_DiameterHighDev_Deadband)) AND bAlarm_DiameterLowDev_Ack THEN
    bAlarm_DiameterLowDev_LL_Active := FALSE;
END_IF;

IF (rDiameterTrackingError_mm > -rAlarm_DiameterLowDev_L_Limit) THEN
    bAlarm_DiameterLowDev_L_Active := TRUE;
ELSIF (rDiameterTrackingError_mm < -(rAlarm_DiameterLowDev_L_Limit + rAlarm_DiameterHighDev_Deadband)) THEN
    bAlarm_DiameterLowDev_L_Active := FALSE;
END_IF;

(* --- 6. COOLING WATER FLOW LOSS TRIP (LL / L) --- *)
tAlarm_CoolingFlowLoss_LL_Debounce(IN := (rCoolingWaterFlowTotal_Lmin < rAlarm_CoolingFlowLoss_LL_Limit), PT := T#300MS);
IF tAlarm_CoolingFlowLoss_LL_Debounce.Q THEN
    bAlarm_CoolingFlowLoss_LL_Active := TRUE;
ELSIF (rCoolingWaterFlowTotal_Lmin > (rAlarm_CoolingFlowLoss_LL_Limit + rAlarm_CoolingFlowLoss_Deadband)) AND bAlarm_CoolingFlowLoss_Ack THEN
    bAlarm_CoolingFlowLoss_LL_Active := FALSE;
END_IF;

IF (rCoolingWaterFlowTotal_Lmin < rAlarm_CoolingFlowLoss_L_Limit) THEN
    bAlarm_CoolingFlowLoss_L_Active := TRUE;
ELSIF (rCoolingWaterFlowTotal_Lmin > (rAlarm_CoolingFlowLoss_L_Limit + rAlarm_CoolingFlowLoss_Deadband)) THEN
    bAlarm_CoolingFlowLoss_L_Active := FALSE;
END_IF;

(* --- 7. SEED DRIVE SERVO OVER-TORQUE (HH / H) --- *)
tAlarm_SeedDriveTorqueOver_HH_Debounce(IN := (rSeedLiftDriveTorque > rAlarm_SeedDriveTorqueOver_HH_Limit), PT := T#500MS);
IF tAlarm_SeedDriveTorqueOver_HH_Debounce.Q THEN
    bAlarm_SeedDriveTorqueOver_HH_Active := TRUE;
ELSIF (rSeedLiftDriveTorque < (rAlarm_SeedDriveTorqueOver_HH_Limit - rAlarm_SeedDriveTorqueOver_Deadband)) AND bAlarm_SeedDriveTorqueOver_Ack THEN
    bAlarm_SeedDriveTorqueOver_HH_Active := FALSE;
END_IF;

IF (rSeedLiftDriveTorque > rAlarm_SeedDriveTorqueOver_H_Limit) THEN
    bAlarm_SeedDriveTorqueOver_H_Active := TRUE;
ELSIF (rSeedLiftDriveTorque < (rAlarm_SeedDriveTorqueOver_H_Limit - rAlarm_SeedDriveTorqueOver_Deadband)) THEN
    bAlarm_SeedDriveTorqueOver_H_Active := FALSE;
END_IF;

(* --- 8. SINGLE-CRYSTAL STRUCTURE LOSS / DISLOCATION SLIP (HH / H) --- *)
tAlarm_StructureLossDislocation_HH_Debounce(IN := (rMeniscusContactAngle_deg > 25.0) OR (NOT bCCD_ImageValid_ChA AND NOT bCCD_ImageValid_ChB), PT := T#2000MS);
IF tAlarm_StructureLossDislocation_HH_Debounce.Q THEN
    bAlarm_StructureLossDislocation_HH_Active := TRUE;
ELSIF bAlarm_StructureLossDislocation_Ack THEN
    bAlarm_StructureLossDislocation_HH_Active := FALSE;
END_IF;

(* Global Operator Alarm Acknowledge Clearing *)
IF bMasterReset THEN
    bAlarm_MeltTempRunaway_Ack := TRUE;
    bAlarm_MeltTempFreeze_Ack  := TRUE;
    bAlarm_ChamberVacuumLoss_Ack := TRUE;
    bAlarm_DiameterHighDev_Ack := TRUE;
    bAlarm_DiameterLowDev_Ack  := TRUE;
    bAlarm_CoolingFlowLoss_Ack := TRUE;
    bAlarm_SeedDriveTorqueOver_Ack := TRUE;
    bAlarm_StructureLossDislocation_Ack := TRUE;
ELSE
    bAlarm_MeltTempRunaway_Ack := FALSE;
    bAlarm_MeltTempFreeze_Ack  := FALSE;
    bAlarm_ChamberVacuumLoss_Ack := FALSE;
    bAlarm_DiameterHighDev_Ack := FALSE;
    bAlarm_DiameterLowDev_Ack  := FALSE;
    bAlarm_CoolingFlowLoss_Ack := FALSE;
    bAlarm_SeedDriveTorqueOver_Ack := FALSE;
    bAlarm_StructureLossDislocation_Ack := FALSE;
END_IF;

(*
=========================================================================================
  PHASE 7: ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED FUNCTIONS (SIF)
=========================================================================================
*)
(* Dual-Channel Hardware Emergency Stop Cross-Channel Discrepancy Debounce *)
tSafetyDiscrepancyTimerChA_B(
    IN := (bEmergencyStopChannelA XOR bEmergencyStopChannelB),
    PT := T#250MS
);

IF tSafetyDiscrepancyTimerChA_B.Q THEN
    bSafetyManualResetRequired := TRUE; (* Lockout on wiring fault or contact discrepancy *)
END_IF;

IF (NOT bEmergencyStopChannelA) OR (NOT bEmergencyStopChannelB) THEN
    bSIF6_HardwareEStopDualChTrip := TRUE;
    bSafetyManualResetRequired   := TRUE;
ELSE
    bSIF6_HardwareEStopDualChTrip := FALSE;
END_IF;

(* SIF 1: Vacuum Chamber Overpressure Burst Protection *)
(* Tripped if chamber absolute pressure exceeds atmospheric threshold (> 1050 mbar) *)
IF (rVotedChamberVacuum_mbar > 1050.0) THEN
    bSIF1_ChamberOverpressureTrip := TRUE;
    bSafetyManualResetRequired   := TRUE;
ELSE
    bSIF1_ChamberOverpressureTrip := FALSE;
END_IF;

(* SIF 2: 1,500 kW Graphite Heater Vacuum Breaker Contactor & SCR Crowbar Shunt *)
IF bSIF6_HardwareEStopDualChTrip OR bSIF1_ChamberOverpressureTrip OR bAlarm_MeltTempRunaway_HH_Active OR (NOT bCoolingWaterFlowSwitchOk) THEN
    bHeaterMainContactorTrip  := TRUE;  (* Force open primary medium-voltage vacuum contactor *)
    bHeaterCrowbarShuntActive := TRUE;  (* Fire SCR crowbar to dump inductive energy in < 10 ms *)
    rHeaterPowerSetpoint_kW   := 0.0;
    bSIF2_HeaterEmergencyCrowbar := TRUE;
ELSE
    bHeaterMainContactorTrip  := FALSE;
    bHeaterCrowbarShuntActive := FALSE;
    bSIF2_HeaterEmergencyCrowbar := FALSE;
END_IF;

(* SIF 3: Water Cooling Jacket Steam Explosion Risk Interlock *)
(* Prevents catastrophic steam generation if inner furnace water jacket collapses into 1,450 C melt *)
IF (rCoolingWaterFlowTotal_Lmin < 350.0) OR (rCoolingWaterTempReturn_C > 65.0) THEN
    bSIF3_WaterCollapseInterlock := TRUE;
    bSafetyManualResetRequired  := TRUE;
    bHeaterMainContactorTrip    := TRUE;
ELSE
    bSIF3_WaterCollapseInterlock := FALSE;
END_IF;

(* SIF 4: Atmospheric Ingress Mitigation Inert Gas Flood *)
(* Injects 5,000 sccm argon blanket if vacuum is lost while silicon melt is liquid *)
IF (rVotedChamberVacuum_mbar > 20.0) AND (rVotedMeltSurfaceTemp_C > 1400.0) THEN
    bArgonEmergencyPurgeValveCmd := TRUE; (* Open emergency flood solenoid *)
    bSIF4_ArgonEmergencyPurgeTrip:= TRUE;
ELSE
    bArgonEmergencyPurgeValveCmd := FALSE;
    bSIF4_ArgonEmergencyPurgeTrip:= FALSE;
END_IF;

(* SIF 5: Gate Valve Mechanical Ingot Anti-Shear Safety Lock *)
(* Prevents physical closure of 400 mm gate valve if seed shaft or crystal ingot is across seal plane *)
IF (rVotedSeedPosition_mm < 2700.0) AND (rVotedSeedPosition_mm > 50.0) THEN
    bSIF5_GateValveLockoutTrip := TRUE; (* Ingot crosses gate throat: INHIBIT GATE CLOSURE *)
ELSE
    bSIF5_GateValveLockoutTrip := FALSE;
END_IF;

(* Deliberate 2.0-Second Manual Hold Required for Safety Circuit Reset *)
tSafetyResetHoldTimer(
    IN := bMasterReset AND bEmergencyStopChannelA AND bEmergencyStopChannelB AND (NOT tSafetyDiscrepancyTimerChA_B.Q) AND (NOT bSIF1_ChamberOverpressureTrip) AND (NOT bSIF3_WaterCollapseInterlock),
    PT := T#2000MS
);

IF tSafetyResetHoldTimer.Q THEN
    bSafetyManualResetRequired := FALSE; (* Reset latched fault *)
END_IF;

(* Master Safety Circuit Summary *)
bSafetyLoopHealthy :=
    bEmergencyStopChannelA
AND bEmergencyStopChannelB
AND (NOT tSafetyDiscrepancyTimerChA_B.Q)
AND (NOT bSafetyManualResetRequired)
AND (NOT bSIF1_ChamberOverpressureTrip)
AND (NOT bSIF3_WaterCollapseInterlock);

bSafetyCircuitArmed := bSafetyLoopHealthy;

(*
=========================================================================================
  PHASE 8: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, SPC BUFFERING & OEE TOTALIZATION
=========================================================================================
*)
(* Step 8.1: Rolling 300-Point Along-Length Diameter SPC Buffer Execution *)
(* Sample buffered every 100ms or 0.1 mm growth step during Phase 8 main body growth *)
IF (iCrystalPullingPhase = 8) AND bProcessExecuting THEN
    aDiameterHistoryBuffer[iDiameterBufferHeadIdx] := rEstimatedDiameter_mm;
    iDiameterBufferHeadIdx := iDiameterBufferHeadIdx + 1;
    IF iDiameterBufferHeadIdx > 300 THEN
        iDiameterBufferHeadIdx := 1; (* Wrap circular buffer pointer *)
    END_IF;
    IF iDiameterBufferCount < 300 THEN
        iDiameterBufferCount := iDiameterBufferCount + 1;
    END_IF;
END_IF;

(* Calculate Rolling Mean Diameter (mu) *)
rDiameterRunningSum := 0.0;
IF iDiameterBufferCount > 0 THEN
    FOR iLoopCounterIndex := 1 TO 300 DO
        IF iLoopCounterIndex <= iDiameterBufferCount THEN
            rDiameterRunningSum := rDiameterRunningSum + aDiameterHistoryBuffer[iLoopCounterIndex];
        END_IF;
    END_FOR;
    rSPC_DiameterMean_mm := rDiameterRunningSum / INT_TO_REAL(iDiameterBufferCount);
ELSE
    rSPC_DiameterMean_mm := rRecipeTargetDiameter_mm;
END_IF;

(* Calculate Rolling Variance & Standard Deviation (sigma) *)
rDiameterRunningSumSq := 0.0;
IF iDiameterBufferCount > 1 THEN
    FOR iLoopCounterIndex := 1 TO 300 DO
        IF iLoopCounterIndex <= iDiameterBufferCount THEN
            rTempCalcVar1 := aDiameterHistoryBuffer[iLoopCounterIndex] - rSPC_DiameterMean_mm;
            rDiameterRunningSumSq := rDiameterRunningSumSq + (rTempCalcVar1 * rTempCalcVar1);
        END_IF;
    END_FOR;
    rTempCalcVar2 := rDiameterRunningSumSq / INT_TO_REAL(iDiameterBufferCount - 1); (* Sample variance *)
    IF rTempCalcVar2 > 0.000001 THEN
        rSPC_DiameterStdDev_mm := SQRT(rTempCalcVar2);
    ELSE
        rSPC_DiameterStdDev_mm := 0.001;
    END_IF;
ELSE
    rSPC_DiameterStdDev_mm := 0.010;
END_IF;

(* Calculate Process Capability Indices Cp and Cpk *)
(* USL = 300.5 mm, LSL = 299.5 mm (Tolerance = +/- 0.5 mm) *)
IF rSPC_DiameterStdDev_mm > 0.0001 THEN
    rSPC_DiameterCp := (rSPC_USL_mm - rSPC_LSL_mm) / (6.0 * rSPC_DiameterStdDev_mm);
    rTempCalcVar3 := (rSPC_USL_mm - rSPC_DiameterMean_mm) / (3.0 * rSPC_DiameterStdDev_mm); (* Cpu *)
    rTempCalcVar4 := (rSPC_DiameterMean_mm - rSPC_LSL_mm) / (3.0 * rSPC_DiameterStdDev_mm); (* Cpl *)
    IF rTempCalcVar3 < rTempCalcVar4 THEN
        rSPC_DiameterCpk := rTempCalcVar3;
    ELSE
        rSPC_DiameterCpk := rTempCalcVar4;
    END_IF;
ELSE
    rSPC_DiameterCp  := 2.00;
    rSPC_DiameterCpk := 2.00;
END_IF;

(* Step 8.2: Rolling 100-Point Oxygen History Buffer Execution *)
IF (iCrystalPullingPhase = 8) AND bProcessExecuting THEN
    aOxygenHistoryBuffer[iOxygenBufferHeadIdx] := rEstimatedOxygenContent_ppma;
    iOxygenBufferHeadIdx := iOxygenBufferHeadIdx + 1;
    IF iOxygenBufferHeadIdx > 100 THEN
        iOxygenBufferHeadIdx := 1;
    END_IF;
END_IF;

(* Step 8.3: SEMI E10 Equipment Reliability & OEE Totalizers *)
rOEE_TotalCampaignSeconds := rOEE_TotalCampaignSeconds + rConst_SamplePeriod_sec;
IF bProcessExecuting THEN
    rOEE_ActiveGrowthSeconds := rOEE_ActiveGrowthSeconds + rConst_SamplePeriod_sec;
ELSIF (ePackMLStateCurrent = 5) OR (ePackMLStateCurrent = 8) THEN
    rOEE_SuspendedSeconds := rOEE_SuspendedSeconds + rConst_SamplePeriod_sec;
END_IF;

(* Energy & Gas Utility Accumulators *)
rOEE_TotalPowerConsumed_kWh := rOEE_TotalPowerConsumed_kWh + (rHeaterPowerSetpoint_kW * (rConst_SamplePeriod_sec / 3600.0));
rOEE_TotalArgonConsumed_m3  := rOEE_TotalArgonConsumed_m3  + (rArgonMassFlowActual_sccm * (rConst_SamplePeriod_sec / 60000000.0));

(* Single-Crystal Mass Yield Calculation *)
IF (rCurrentCrystalWeight_kg + rRemainingSiliconMelt_kg) > 10.0 THEN
    rOEE_CrystalYieldRatio := rCurrentCrystalWeight_kg / (rCurrentCrystalWeight_kg + rRemainingSiliconMelt_kg);
ELSE
    rOEE_CrystalYieldRatio := 0.0;
END_IF;

(* Step 8.4: 32-Bit Bit-Packed Industrial Telemetry Status Words *)
(* --- dwStatusWord1: System & Operating State --- *)
dwStatusWord1 := 16#00000000;
IF bMasterEnable              THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF bAutoModeSelected          THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF bProcessExecuting          THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF bProcessComplete           THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;
IF bProcessAborted            THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;
IF bVacuumRoughingValveCmd    THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF bTurboMolecularPumpValveCmdTHEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF bIsolationGateValveCmd     THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;
IF (ePackMLStateCurrent = 10)  THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;
IF (ePackMLStateCurrent = 3)   THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;
IF (ePackMLStateCurrent = 1)   THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;
IF bFirstScanInitialized      THEN dwStatusWord1 := dwStatusWord1 OR 16#80000000; END_IF;

(* --- dwStatusWord2: Crystal Growth Phase & Magnetics --- *)
dwStatusWord2 := INT_TO_DWORD(iCrystalPullingPhase);
IF (rCuspMagneticCenterFlux_T > 0.05) THEN dwStatusWord2 := dwStatusWord2 OR 16#00010000; END_IF;
IF bVacancyDefectDominant             THEN dwStatusWord2 := dwStatusWord2 OR 16#00020000; END_IF;
IF (rCrucibleRotationVelocityCmd_rpm > 1.0) THEN dwStatusWord2 := dwStatusWord2 OR 16#00040000; END_IF;
IF (rSeedRotationVelocityCmd_rpm > 1.0)     THEN dwStatusWord2 := dwStatusWord2 OR 16#00080000; END_IF;
IF (rArgonMassFlowActual_sccm > 100.0)      THEN dwStatusWord2 := dwStatusWord2 OR 16#00100000; END_IF;

(* --- dwStatusWord3: Drives & Power Thyristor Status --- *)
dwStatusWord3 := 16#00000000;
IF bSeedDriveBrakeRelease       THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;
IF bCrucibleDriveBrakeRelease   THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;
IF (rHeaterPowerSetpoint_kW > 1.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;
IF bHeaterCrowbarShuntActive    THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;
IF bHeaterMainContactorTrip     THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;

(* --- dwStatusWord4: Safety & Utility Subsystems --- *)
dwStatusWord4 := 16#00000000;
IF bSafetyLoopHealthy           THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF bSafetyCircuitArmed          THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF bCoolingWaterFlowSwitchOk    THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF bArgonLowPressureSwitch      THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;
IF bArgonEmergencyPurgeValveCmd THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF;

(* Step 8.5: 32-Bit Bit-Packed ISA-18.2 Process Alarm Words *)
(* --- dwAlarmWord1: Critical High-High (HH) Trips --- *)
dwAlarmWord1 := 16#00000000;
IF bAlarm_MeltTempRunaway_HH_Active      THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;
IF bAlarm_ChamberVacuumLoss_HH_Active    THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;
IF bAlarm_DiameterHighDev_HH_Active      THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;
IF bAlarm_SeedDriveTorqueOver_HH_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;
IF bAlarm_StructureLossDislocation_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;

(* --- dwAlarmWord2: Warning High (H) Alerts --- *)
dwAlarmWord2 := 16#00000000;
IF bAlarm_MeltTempRunaway_H_Active       THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;
IF bAlarm_ChamberVacuumLoss_H_Active     THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;
IF bAlarm_DiameterHighDev_H_Active       THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;
IF bAlarm_SeedDriveTorqueOver_H_Active   THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;

(* --- dwAlarmWord3: Warning Low (L) Alerts --- *)
dwAlarmWord3 := 16#00000000;
IF bAlarm_MeltTempFreeze_L_Active        THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; END_IF;
IF bAlarm_DiameterLowDev_L_Active        THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; END_IF;
IF bAlarm_CoolingFlowLoss_L_Active       THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; END_IF;

(* --- dwAlarmWord4: Critical Low-Low (LL) Trips --- *)
dwAlarmWord4 := 16#00000000;
IF bAlarm_MeltTempFreeze_LL_Active       THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; END_IF;
IF bAlarm_DiameterLowDev_LL_Active       THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; END_IF;
IF bAlarm_CoolingFlowLoss_LL_Active      THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; END_IF;

(* --- dwAlarmWord5: Sensor TMR Degradation Alarms --- *)
dwAlarmWord5 := 16#00000000;
IF bPyrometer_DegradedOperation          THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; END_IF;
IF bPyrometer_CompleteFailure            THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; END_IF;
IF bHeaterTC_DegradedOperation           THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000004; END_IF;
IF bHeaterTC_CompleteFailure             THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000008; END_IF;
IF bVacuum_DegradedOperation             THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000010; END_IF;
IF bVacuum_CompleteFailure               THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000020; END_IF;
IF bSeedEncoder_DegradedOperation        THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000040; END_IF;
IF bSeedEncoder_CompleteFailure          THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000080; END_IF;
IF bLoadCell_DegradedOperation           THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000100; END_IF;
IF bLoadCell_CompleteFailure             THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000200; END_IF;

(* --- dwAlarmWord6: Thermal & Vacuum Emergency Interlocks --- *)
dwAlarmWord6 := 16#00000000;
IF bSIF1_ChamberOverpressureTrip         THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;
IF bSIF2_HeaterEmergencyCrowbar          THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF;
IF bSIF3_WaterCollapseInterlock          THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; END_IF;
IF bSIF4_ArgonEmergencyPurgeTrip         THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000008; END_IF;
IF bSIF5_GateValveLockoutTrip            THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000010; END_IF;
IF bSIF6_HardwareEStopDualChTrip         THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000020; END_IF;

(* --- dwAlarmWord7: Axis & Hardware Alarms --- *)
dwAlarmWord7 := 16#00000000;
IF bCuspCryoQuenchAlarm                  THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF;
IF (NOT bCoolingWaterFlowSwitchOk)       THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; END_IF;
IF (NOT bArgonLowPressureSwitch)         THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000004; END_IF;

(* --- dwAlarmWord8: Quality & Crystallographic Structure Alarms --- *)
dwAlarmWord8 := 16#00000000;
IF (rSPC_DiameterCpk < 1.33)             THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;
IF (rSPC_DiameterCpk < 1.00)             THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF;
IF (rEstimatedOxygenContent_ppma > 22.0) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;
IF (rEstimatedOxygenContent_ppma < 14.0) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; END_IF;

END_FUNCTION_BLOCK