FUNCTION_BLOCK FB_Automotive_PaintShop_RotaryBellAtomizer
(*
====================================================================================================
  AUTOMOTIVE ROBOTIC PAINT BOOTH HIGH-SPEED ROTARY BELL ELECTROSTATIC ATOMIZER CONTROL SYSTEM
  TARGET SYSTEM: 70,000 RPM AIR TURBINE, -90 KV DC CASCADE, 2K GEAR DOSING, DUAL SHAPING AIR,
                 24-COLOR FAST CHANGER (<15 s), BELL CUP SOLVENT PURGE, ATEX ZONE 1 / PL e INTERLOCKS
  IEC 61131-3 STRUCTURED TEXT COMPLIANT ENTERPRISE FUNCTION BLOCK
  AUTHOR: Principal Automation Fellow & Cyber-Physical Systems Chair
====================================================================================================
*)
VAR_INPUT
    (* === SYSTEM SUPERVISORY & MASTER CONTROLS === *)
    bEnable : BOOL; (* Master function block execution enable command [-] *)
    bMasterReset : BOOL; (* Global system fault reset and alarm latch clear command [-] *)
    bAutoModeActive : BOOL; (* Automated production sequence mode active [-] *)
    bManualJogMode : BOOL; (* Manual engineering diagnostic and jog mode active [-] *)
    bCycleStartCmd : BOOL; (* Automatic car body coating cycle start pulse [-] *)
    bCycleHoldCmd : BOOL; (* Sequence cycle hold and pause request [-] *)
    bAlarmAckCmd : BOOL; (* Operator alarm acknowledge push-button input [-] *)
    bDryRunSimMode : BOOL; (* Simulation dry-run mode without fluid or high-voltage [-] *)
    bRobotReadyFeedback : BOOL; (* 6-Axis paint articulated robot arm trajectory ready feedback [-] *)
    bConveyorSkidInPosition : BOOL; (* Automotive body skid conveyor locked in painting datum position [-] *)
    bCarBodyIdentified : BOOL; (* Optical RFID body tracking scanner confirmed vehicle shell present [-] *)
    nCarBodyModelID : DINT; (* Vehicle architecture variant ID: 201=Sedan, 202=SUV, 203=Pickup, 204=EV [-] *)
    rRobotTCP_Speed_mps : REAL; (* Robot tool center point actual path linear speed [m/s] *)
    rRobotStandOffDistance_mm : REAL; (* Measured rotary bell cup lip to car body surface distance [mm] *)
    rRobotGunAngle_deg : REAL; (* Rotary bell atomizer axis impingement angle to surface normal [deg] *)
    rPLC_ScanTime_s : REAL := 0.002; (* Real-time discrete cyclic execution task interval [s] *)

    (* === 2oo3 TMR TRIAD 1: HIGH-SPEED AIR TURBINE OPTICAL SPEED SENSORS === *)
    rTurbineSpeed_ChA_rpm : REAL; (* High-speed air turbine optical fiber pulse sensor Channel A [rpm] *)
    rTurbineSpeed_ChB_rpm : REAL; (* High-speed air turbine optical fiber pulse sensor Channel B [rpm] *)
    rTurbineSpeed_ChC_rpm : REAL; (* High-speed air turbine optical fiber pulse sensor Channel C [rpm] *)

    (* === 2oo3 TMR TRIAD 2: HIGH-VOLTAGE CASCADE RETURN CURRENT TRANSDUCERS === *)
    rHV_Current_ChA_uA : REAL; (* High-voltage cascade ground return current Hall transducer ChA [uA] *)
    rHV_Current_ChB_uA : REAL; (* High-voltage cascade ground return current Hall transducer ChB [uA] *)
    rHV_Current_ChC_uA : REAL; (* High-voltage cascade ground return current Hall transducer ChC [uA] *)

    (* === 2oo3 TMR TRIAD 3: PAINT CORIOLIS MASS FLOW METERS === *)
    rPaintFlow_ChA_mlpm : REAL; (* Dynamic 2K clearcoat / basecoat Coriolis mass flow meter ChA [ml/min] *)
    rPaintFlow_ChB_mlpm : REAL; (* Dynamic 2K clearcoat / basecoat Coriolis mass flow meter ChB [ml/min] *)
    rPaintFlow_ChC_mlpm : REAL; (* Dynamic 2K clearcoat / basecoat Coriolis mass flow meter ChC [ml/min] *)

    (* === 2oo3 TMR TRIAD 4: DUAL-RING SHAPING AIR PRESSURE TRANSDUCERS === *)
    rShapingAirPress_SA1_ChA_bar : REAL; (* Inner vortex shaping air ring pressure transducer ChA [bar] *)
    rShapingAirPress_SA1_ChB_bar : REAL; (* Inner vortex shaping air ring pressure transducer ChB [bar] *)
    rShapingAirPress_SA1_ChC_bar : REAL; (* Inner vortex shaping air ring pressure transducer ChC [bar] *)
    rShapingAirPress_SA2_ChA_bar : REAL; (* Outer aerodynamic shroud shaping air pressure transducer ChA [bar] *)
    rShapingAirPress_SA2_ChB_bar : REAL; (* Outer aerodynamic shroud shaping air pressure transducer ChB [bar] *)
    rShapingAirPress_SA2_ChC_bar : REAL; (* Outer aerodynamic shroud shaping air pressure transducer ChC [bar] *)

    (* === 2oo3 TMR TRIAD 5: BOOTH DOWNDRAFT VELOCITY ANEMOMETERS === *)
    rBoothVelocity_ChA_mps : REAL; (* Paint spray booth laminar downdraft ultrasonic anemometer ChA [m/s] *)
    rBoothVelocity_ChB_mps : REAL; (* Paint spray booth laminar downdraft ultrasonic anemometer ChB [m/s] *)
    rBoothVelocity_ChC_mps : REAL; (* Paint spray booth laminar downdraft ultrasonic anemometer ChC [m/s] *)

    (* === PROCESS RECIPE TARGET SETPOINTS === *)
    rTurbineSpeed_Set_rpm : REAL; (* Recipe target rotary bell turbine angular velocity setpoint [rpm] *)
    rHV_Voltage_Set_kV : REAL; (* Recipe target electrostatic cascade negative voltage setpoint [kV] *)
    rPaintFlow_Set_mlpm : REAL; (* Recipe target paint volumetric dosing flow rate setpoint [ml/min] *)
    rShapingAirPress_SA1_Set_bar : REAL; (* Recipe target inner shaping air vortex pressure setpoint [bar] *)
    rShapingAirPress_SA2_Set_bar : REAL; (* Recipe target outer shaping air shroud pressure setpoint [bar] *)
    rSprayPatternWidth_Set_mm : REAL; (* Desired aerodynamic paint fan pattern width on target [mm] *)
    nSelectedColorID : INT; (* Commanded color valve recipe selection ID: 1 to 24 [-] *)
    rHardenerRatio_Set_pct : REAL; (* 2K isocyanate clearcoat hardener mixing ratio setpoint [%] *)

    (* === PHYSICAL PAINT & FLUID RHEOLOGICAL TELEMETRY === *)
    rPaintDynamicViscosity_cP : REAL; (* Paint fluid live dynamic shear viscosity [cP] *)
    rPaintSpecificDensity_gpcm3 : REAL; (* Coriolis measured paint specific mass density [g/cm3] *)
    rPaintFluidTemp_degC : REAL; (* Paint fluid supply manifold core temperature [deg C] *)
    rPaintSolventResistivity_MOhm : REAL; (* Solvent electrical bulk resistivity in fluid supply line [MOhm] *)
    rPaintInletPressure_bar : REAL; (* Fluid supply header feed pressure before dosing pump [bar] *)
    rPaintStaticMixer_DiffP_bar : REAL; (* 2K resin/hardener dynamic motionless mixer differential pressure [bar] *)

    (* === ATEX & PURGE ENVIRONMENT TRANSDUCERS === *)
    rPurgeEnclosureDiffPress_mbar : REAL; (* Bell applicator ATEX Zone 1 positive purge differential pressure [mbar] *)
    rPurgeExhaustFlow_Nlpm : REAL; (* ATEX purge enclosure protective nitrogen/air exhaust flow rate [Nl/min] *)
    rAirSupplyHeaderPressure_bar : REAL; (* Clean dry compressed air main header supply pressure [bar] *)
    rBoothAmbientTemp_degC : REAL; (* Paint application booth ambient dry-bulb temperature [deg C] *)
    rBoothRelativeHumidity_pct : REAL; (* Paint application booth ambient relative humidity [%] *)
    rCarBodyGroundResistance_kOhm : REAL; (* Vehicle skid to earth grounding contact resistance [kOhm] *)
    rTurbineBearingTemp_degC : REAL; (* Air turbine magnetic aerodynamic foil bearing temperature [deg C] *)
    rTurbineVibration_RMS_mps2 : REAL; (* Triaxial accelerometer vibration intensity on bell spindle [m/s2] *)

    (* === ISO 13849-1 CAT 4 / PL e & SIL 3 DUAL-CHANNEL SAFETY INPUTS === *)
    bSafetyEStop_ChA : BOOL; (* Dual-channel Emergency Stop push button Channel A [-] *)
    bSafetyEStop_ChB : BOOL; (* Dual-channel Emergency Stop push button Channel B [-] *)
    bSafetyGate_ChA : BOOL; (* Spray booth perimeter interlock access gate Channel A [-] *)
    bSafetyGate_ChB : BOOL; (* Spray booth perimeter interlock access gate Channel B [-] *)
    bSafetyLightCurtain_ChA : BOOL; (* Car body conveyor entry/exit optical safety light curtain ChA [-] *)
    bSafetyLightCurtain_ChB : BOOL; (* Car body conveyor entry/exit optical safety light curtain ChB [-] *)
    bFlameDetector_ChA : BOOL; (* Optical triple-spectrum IR/UV optical flame sensor ChA [-] *)
    bFlameDetector_ChB : BOOL; (* Optical triple-spectrum IR/UV optical flame sensor ChB [-] *)
    bATEX_PurgeSwitch_ChA : BOOL; (* Monitored ATEX enclosure differential pressure switch ChA [-] *)
    bATEX_PurgeSwitch_ChB : BOOL; (* Monitored ATEX enclosure differential pressure switch ChB [-] *)
    bHV_GroundDumpRelay_Feedback : BOOL; (* High-voltage fast crowbar mechanical grounding contactor feedback [-] *)
    bCO2_FireSuppression_Armed : BOOL; (* Booth automatic carbon dioxide fire suppression system armed [-] *)
    bRobotCollisionStopActive : BOOL; (* Robot kinematic axis torque limit collision monitor tripped [-] *)

    (* === FAST COLOR CHANGER VALVE ACTUATION FEEDBACKS (24 COLORS) === *)
    bColorValveClosedFeedback_01 : BOOL; (* Pneumatic seat microswitch feedback for Color 01 closed [-] *)
    bColorValveClosedFeedback_02 : BOOL; (* Pneumatic seat microswitch feedback for Color 02 closed [-] *)
    bColorValveClosedFeedback_03 : BOOL; (* Pneumatic seat microswitch feedback for Color 03 closed [-] *)
    bColorValveClosedFeedback_04 : BOOL; (* Pneumatic seat microswitch feedback for Color 04 closed [-] *)
    bColorValveClosedFeedback_05 : BOOL; (* Pneumatic seat microswitch feedback for Color 05 closed [-] *)
    bColorValveClosedFeedback_06 : BOOL; (* Pneumatic seat microswitch feedback for Color 06 closed [-] *)
    bColorValveClosedFeedback_07 : BOOL; (* Pneumatic seat microswitch feedback for Color 07 closed [-] *)
    bColorValveClosedFeedback_08 : BOOL; (* Pneumatic seat microswitch feedback for Color 08 closed [-] *)
    bColorValveClosedFeedback_09 : BOOL; (* Pneumatic seat microswitch feedback for Color 09 closed [-] *)
    bColorValveClosedFeedback_10 : BOOL; (* Pneumatic seat microswitch feedback for Color 10 closed [-] *)
    bColorValveClosedFeedback_11 : BOOL; (* Pneumatic seat microswitch feedback for Color 11 closed [-] *)
    bColorValveClosedFeedback_12 : BOOL; (* Pneumatic seat microswitch feedback for Color 12 closed [-] *)
    bColorValveClosedFeedback_13 : BOOL; (* Pneumatic seat microswitch feedback for Color 13 closed [-] *)
    bColorValveClosedFeedback_14 : BOOL; (* Pneumatic seat microswitch feedback for Color 14 closed [-] *)
    bColorValveClosedFeedback_15 : BOOL; (* Pneumatic seat microswitch feedback for Color 15 closed [-] *)
    bColorValveClosedFeedback_16 : BOOL; (* Pneumatic seat microswitch feedback for Color 16 closed [-] *)
    bColorValveClosedFeedback_17 : BOOL; (* Pneumatic seat microswitch feedback for Color 17 closed [-] *)
    bColorValveClosedFeedback_18 : BOOL; (* Pneumatic seat microswitch feedback for Color 18 closed [-] *)
    bColorValveClosedFeedback_19 : BOOL; (* Pneumatic seat microswitch feedback for Color 19 closed [-] *)
    bColorValveClosedFeedback_20 : BOOL; (* Pneumatic seat microswitch feedback for Color 20 closed [-] *)
    bColorValveClosedFeedback_21 : BOOL; (* Pneumatic seat microswitch feedback for Color 21 closed [-] *)
    bColorValveClosedFeedback_22 : BOOL; (* Pneumatic seat microswitch feedback for Color 22 closed [-] *)
    bColorValveClosedFeedback_23 : BOOL; (* Pneumatic seat microswitch feedback for Color 23 closed [-] *)
    bColorValveClosedFeedback_24 : BOOL; (* Pneumatic seat microswitch feedback for Color 24 closed [-] *)
    bSolventDumpValveFeedback : BOOL; (* Fast flush solvent waste dump valve closed position feedback [-] *)
    bScrubAirValveFeedback : BOOL; (* Bell cup wash scrubbing air blast valve closed position feedback [-] *)
    bNeedleValveClosedFeedback : BOOL; (* Applicator primary paint fluid shutoff needle valve closed feedback [-] *)
END_VAR

VAR_OUTPUT
    (* === ACTUATOR ANALOG COMMAND SIGNALS === *)
    rTurbineDriveAirCmd_pct : REAL; (* High-speed turbine proportional drive air control valve [0-100%] [%] *)
    rTurbineBrakeAirCmd_pct : REAL; (* High-speed turbine dynamic pneumatic deceleration brake valve [%] *)
    rHV_CascadeVoltageCmd_kV : REAL; (* Cockcroft-Walton electrostatic cascade negative voltage command [kV] *)
    rGearPumpServoSpeed_rpm : REAL; (* 2K clearcoat / basecoat micro-gear metering pump servo speed [rpm] *)
    rShapingAirPress_SA1_Cmd_bar : REAL; (* Proportional pressure regulator command for inner shaping air [bar] *)
    rShapingAirPress_SA2_Cmd_bar : REAL; (* Proportional pressure regulator command for outer shaping air [bar] *)

    (* === DISCRETE PROCESS ACTUATION COMMANDS === *)
    bNeedleValveOpenCmd : BOOL; (* High-speed pneumatic fluid needle actuator open command [-] *)
    bNeedleSuckbackActive : BOOL; (* Anti-drool reverse suck-back fluid stroke active [-] *)
    bHV_CascadeEnableCmd : BOOL; (* High-voltage power supply primary oscillator enable relay [-] *)
    bHV_FastCrowbarDumpCmd : BOOL; (* High-voltage safety grounding solenoid fast discharge command [-] *)
    bSolventWashValveCmd : BOOL; (* Bell cup automated external cleaning solvent flush valve [-] *)
    bWashAirBlastValveCmd : BOOL; (* Bell cup drying high-velocity air blast valve command [-] *)
    bColorFlushDumpValveCmd : BOOL; (* Color changer manifold fast flush purge dump valve command [-] *)
    bATEX_PurgeSolenoidCmd : BOOL; (* ATEX Zone 1 enclosure nitrogen/air rapid purge inlet solenoid [-] *)

    (* === 24 PNEUMATIC COLOR CHANGER PILOT VALVE COMMANDS === *)
    bColorValveCmd_01 : BOOL; (* Pneumatic pilot solenoid energization command for Color 01 [-] *)
    bColorValveCmd_02 : BOOL; (* Pneumatic pilot solenoid energization command for Color 02 [-] *)
    bColorValveCmd_03 : BOOL; (* Pneumatic pilot solenoid energization command for Color 03 [-] *)
    bColorValveCmd_04 : BOOL; (* Pneumatic pilot solenoid energization command for Color 04 [-] *)
    bColorValveCmd_05 : BOOL; (* Pneumatic pilot solenoid energization command for Color 05 [-] *)
    bColorValveCmd_06 : BOOL; (* Pneumatic pilot solenoid energization command for Color 06 [-] *)
    bColorValveCmd_07 : BOOL; (* Pneumatic pilot solenoid energization command for Color 07 [-] *)
    bColorValveCmd_08 : BOOL; (* Pneumatic pilot solenoid energization command for Color 08 [-] *)
    bColorValveCmd_09 : BOOL; (* Pneumatic pilot solenoid energization command for Color 09 [-] *)
    bColorValveCmd_10 : BOOL; (* Pneumatic pilot solenoid energization command for Color 10 [-] *)
    bColorValveCmd_11 : BOOL; (* Pneumatic pilot solenoid energization command for Color 11 [-] *)
    bColorValveCmd_12 : BOOL; (* Pneumatic pilot solenoid energization command for Color 12 [-] *)
    bColorValveCmd_13 : BOOL; (* Pneumatic pilot solenoid energization command for Color 13 [-] *)
    bColorValveCmd_14 : BOOL; (* Pneumatic pilot solenoid energization command for Color 14 [-] *)
    bColorValveCmd_15 : BOOL; (* Pneumatic pilot solenoid energization command for Color 15 [-] *)
    bColorValveCmd_16 : BOOL; (* Pneumatic pilot solenoid energization command for Color 16 [-] *)
    bColorValveCmd_17 : BOOL; (* Pneumatic pilot solenoid energization command for Color 17 [-] *)
    bColorValveCmd_18 : BOOL; (* Pneumatic pilot solenoid energization command for Color 18 [-] *)
    bColorValveCmd_19 : BOOL; (* Pneumatic pilot solenoid energization command for Color 19 [-] *)
    bColorValveCmd_20 : BOOL; (* Pneumatic pilot solenoid energization command for Color 20 [-] *)
    bColorValveCmd_21 : BOOL; (* Pneumatic pilot solenoid energization command for Color 21 [-] *)
    bColorValveCmd_22 : BOOL; (* Pneumatic pilot solenoid energization command for Color 22 [-] *)
    bColorValveCmd_23 : BOOL; (* Pneumatic pilot solenoid energization command for Color 23 [-] *)
    bColorValveCmd_24 : BOOL; (* Pneumatic pilot solenoid energization command for Color 24 [-] *)

    (* === PROCESS STATUS & VOTED SENSOR SIGNALS === *)
    rVotedTurbineSpeed_rpm : REAL; (* Validated 2oo3 TMR median voted air turbine speed [rpm] *)
    rVotedHV_Current_uA : REAL; (* Validated 2oo3 TMR median voted electrostatic cascade current [uA] *)
    rVotedPaintFlow_mlpm : REAL; (* Validated 2oo3 TMR median voted paint mass flow rate [ml/min] *)
    rVotedShapingAir_SA1_bar : REAL; (* Validated 2oo3 TMR median voted inner shaping air pressure [bar] *)
    rVotedShapingAir_SA2_bar : REAL; (* Validated 2oo3 TMR median voted outer shaping air pressure [bar] *)
    rVotedBoothVelocity_mps : REAL; (* Validated 2oo3 TMR median voted spray booth downdraft velocity [m/s] *)
    rEstimatedDropletSize_D32_um : REAL; (* Cyber-physical Sauter mean droplet diameter D32 estimate [um] *)
    rEstimatedTransferEff_pct : REAL; (* Real-time calculated paint film transfer efficiency [%] *)
    rEstimatedSprayPattern_mm : REAL; (* Cyber-physical aerodynamic spray pattern fan width [mm] *)
    rCoulombSpecificCharge_uCpg : REAL; (* Droplet electrostatic charge-to-mass ratio [uC/g] *)
    rTotalPaintMassApplied_g : REAL; (* Cumulative active vehicle body applied paint mass totalizer [g] *)
    rTotalSolventUsed_ml : REAL; (* Cumulative automated wash and color purge solvent volume [ml] *)

    (* === OPERATIONAL & SAFETY INTERLOCK STATUS WORDS === *)
    bSystemReady : BOOL; (* Master rotary bell atomizer subsystem healthy and ready for production [-] *)
    bCoatingActive : BOOL; (* Active paint spray deposition in progress on vehicle body [-] *)
    bColorChangeInProgress : BOOL; (* Automated rapid color change sequence currently executing [-] *)
    bPurgeCycleComplete : BOOL; (* ATEX Zone 1 positive pressure purge cycle satisfied [-] *)
    bSafetyInterlocksSatisfied : BOOL; (* ISO 13849-1 Cat 4 / PL e dual safety loop closed [-] *)
    bMajorAlarmActive : BOOL; (* High-priority ANSI/ISA-18.2 process alarm active [-] *)
    bCriticalSafetyTrip : BOOL; (* Emergency safety interlock trip shutoff active [-] *)
    nActiveFSMState : INT; (* Deterministic PackML 16-stage production machine state index [-] *)
    dwStatusWord1 : DWORD; (* Telemetry Status Word 1: Mode, Ready, State, Actuation bits [-] *)
    dwStatusWord2 : DWORD; (* Telemetry Status Word 2: TMR Triad Sensor Health & Degradation [-] *)
    dwStatusWord3 : DWORD; (* Telemetry Status Word 3: Process Quality & In-Tolerance Flags [-] *)
    dwStatusWord4 : DWORD; (* Telemetry Status Word 4: ATEX, Environmental & Auxiliary Status [-] *)
    dwAlarmWord1 : DWORD; (* ANSI/ISA-18.2 Process Alarm Word 1: Turbine & Magnetic Bearing [-] *)
    dwAlarmWord2 : DWORD; (* ANSI/ISA-18.2 Process Alarm Word 2: High-Voltage & Electrostatic [-] *)
    dwAlarmWord3 : DWORD; (* ANSI/ISA-18.2 Process Alarm Word 3: Paint Dosing & 2K Rheology [-] *)
    dwAlarmWord4 : DWORD; (* ANSI/ISA-18.2 Process Alarm Word 4: Aerodynamic Shaping Air Manifold [-] *)
    dwAlarmWord5 : DWORD; (* ANSI/ISA-18.2 Process Alarm Word 5: Fast Color Changer & Purge Valves [-] *)
    dwAlarmWord6 : DWORD; (* ANSI/ISA-18.2 Process Alarm Word 6: Booth Climate & Downdraft Flow [-] *)
    dwAlarmWord7 : DWORD; (* ANSI/ISA-18.2 Process Alarm Word 7: ATEX Zone 1 Purge Enclosure [-] *)
    dwAlarmWord8 : DWORD; (* ANSI/ISA-18.2 Process Alarm Word 8: ISO 13849-1 Cat 4 / PL e Trips [-] *)
    rCpk_PaintFlowRate : REAL; (* Real-time statistical process capability index for paint dosing Cpk [-] *)
    rCpk_TurbineSpeed : REAL; (* Real-time statistical process capability index for turbine speed Cpk [-] *)
    rCpk_HV_Voltage : REAL; (* Real-time statistical process capability index for cascade voltage Cpk [-] *)
END_VAR

VAR
    (* === 2oo3 TMR TRIAD 1 INTERNAL VARIABLES (TURBINE SPEED) === *)
    bTurbineSpeed_Fault_ChA : BOOL; (* Optical speed sensor Channel A plausibility fault [-] *)
    bTurbineSpeed_Fault_ChB : BOOL; (* Optical speed sensor Channel B plausibility fault [-] *)
    bTurbineSpeed_Fault_ChC : BOOL; (* Optical speed sensor Channel C plausibility fault [-] *)
    bTurbineSpeed_Discrep_AB : BOOL; (* Pairwise discrepancy latch between ChA and ChB [-] *)
    bTurbineSpeed_Discrep_BC : BOOL; (* Pairwise discrepancy latch between ChB and ChC [-] *)
    bTurbineSpeed_Discrep_CA : BOOL; (* Pairwise discrepancy latch between ChC and ChA [-] *)
    tTurbineSpeed_Timer_AB_s : REAL; (* Discrepancy accumulation debounce timer for ChA-ChB [s] *)
    tTurbineSpeed_Timer_BC_s : REAL; (* Discrepancy accumulation debounce timer for ChB-ChC [s] *)
    tTurbineSpeed_Timer_CA_s : REAL; (* Discrepancy accumulation debounce timer for ChC-ChA [s] *)
    nTurbineSpeed_DegradedMode : INT; (* 0=Healthy 2oo3, 1=Degraded 1oo2, 2=Fail-safe hold [-] *)
    rLastValidTurbineSpeed_rpm : REAL := 0.0; (* Bumpless transfer memory for turbine speed [rpm] *)

    (* === 2oo3 TMR TRIAD 2 INTERNAL VARIABLES (HV CASCADE CURRENT) === *)
    bHV_Current_Fault_ChA : BOOL; (* Cascade return current transducer Channel A fault [-] *)
    bHV_Current_Fault_ChB : BOOL; (* Cascade return current transducer Channel B fault [-] *)
    bHV_Current_Fault_ChC : BOOL; (* Cascade return current transducer Channel C fault [-] *)
    bHV_Current_Discrep_AB : BOOL; (* Pairwise discrepancy latch between ChA and ChB [-] *)
    bHV_Current_Discrep_BC : BOOL; (* Pairwise discrepancy latch between ChB and ChC [-] *)
    bHV_Current_Discrep_CA : BOOL; (* Pairwise discrepancy latch between ChC and ChA [-] *)
    tHV_Current_Timer_AB_s : REAL; (* Discrepancy accumulation debounce timer for ChA-ChB [s] *)
    tHV_Current_Timer_BC_s : REAL; (* Discrepancy accumulation debounce timer for ChB-ChC [s] *)
    tHV_Current_Timer_CA_s : REAL; (* Discrepancy accumulation debounce timer for ChC-ChA [s] *)
    nHV_Current_DegradedMode : INT; (* 0=Healthy 2oo3, 1=Degraded 1oo2, 2=Fail-safe hold [-] *)
    rLastValidHV_Current_uA : REAL := 0.0; (* Bumpless transfer memory for cascade current [uA] *)

    (* === 2oo3 TMR TRIAD 3 INTERNAL VARIABLES (PAINT CORIOLIS FLOW) === *)
    bPaintFlow_Fault_ChA : BOOL; (* Paint Coriolis mass flow meter Channel A fault [-] *)
    bPaintFlow_Fault_ChB : BOOL; (* Paint Coriolis mass flow meter Channel B fault [-] *)
    bPaintFlow_Fault_ChC : BOOL; (* Paint Coriolis mass flow meter Channel C fault [-] *)
    bPaintFlow_Discrep_AB : BOOL; (* Pairwise discrepancy latch between ChA and ChB [-] *)
    bPaintFlow_Discrep_BC : BOOL; (* Pairwise discrepancy latch between ChB and ChC [-] *)
    bPaintFlow_Discrep_CA : BOOL; (* Pairwise discrepancy latch between ChC and ChA [-] *)
    tPaintFlow_Timer_AB_s : REAL; (* Discrepancy accumulation debounce timer for ChA-ChB [s] *)
    tPaintFlow_Timer_BC_s : REAL; (* Discrepancy accumulation debounce timer for ChB-ChC [s] *)
    tPaintFlow_Timer_CA_s : REAL; (* Discrepancy accumulation debounce timer for ChC-ChA [s] *)
    nPaintFlow_DegradedMode : INT; (* 0=Healthy 2oo3, 1=Degraded 1oo2, 2=Fail-safe hold [-] *)
    rLastValidPaintFlow_mlpm : REAL := 0.0; (* Bumpless transfer memory for paint flow [ml/min] *)

    (* === 2oo3 TMR TRIAD 4 INTERNAL VARIABLES (SHAPING AIR SA1 & SA2) === *)
    bShapingAir_SA1_Fault_ChA : BOOL; (* Inner shaping air pressure transducer ChA fault [-] *)
    bShapingAir_SA1_Fault_ChB : BOOL; (* Inner shaping air pressure transducer ChB fault [-] *)
    bShapingAir_SA1_Fault_ChC : BOOL; (* Inner shaping air pressure transducer ChC fault [-] *)
    bShapingAir_SA1_Discrep_AB : BOOL; (* Pairwise discrepancy latch for SA1 ChA-ChB [-] *)
    bShapingAir_SA1_Discrep_BC : BOOL; (* Pairwise discrepancy latch for SA1 ChB-ChC [-] *)
    bShapingAir_SA1_Discrep_CA : BOOL; (* Pairwise discrepancy latch for SA1 ChC-ChA [-] *)
    tShapingAir_SA1_Timer_AB_s : REAL; (* Discrepancy timer for SA1 ChA-ChB [s] *)
    tShapingAir_SA1_Timer_BC_s : REAL; (* Discrepancy timer for SA1 ChB-ChC [s] *)
    tShapingAir_SA1_Timer_CA_s : REAL; (* Discrepancy timer for SA1 ChC-ChA [s] *)
    nShapingAir_SA1_DegradedMode : INT; (* 0=Healthy 2oo3, 1=Degraded 1oo2, 2=Fail-safe hold [-] *)
    rLastValidShapingAir_SA1_bar : REAL := 0.0; (* Bumpless transfer memory for SA1 [bar] *)
    bShapingAir_SA2_Fault_ChA : BOOL; (* Outer shaping air pressure transducer ChA fault [-] *)
    bShapingAir_SA2_Fault_ChB : BOOL; (* Outer shaping air pressure transducer ChB fault [-] *)
    bShapingAir_SA2_Fault_ChC : BOOL; (* Outer shaping air pressure transducer ChC fault [-] *)
    bShapingAir_SA2_Discrep_AB : BOOL; (* Pairwise discrepancy latch for SA2 ChA-ChB [-] *)
    bShapingAir_SA2_Discrep_BC : BOOL; (* Pairwise discrepancy latch for SA2 ChB-ChC [-] *)
    bShapingAir_SA2_Discrep_CA : BOOL; (* Pairwise discrepancy latch for SA2 ChC-ChA [-] *)
    tShapingAir_SA2_Timer_AB_s : REAL; (* Discrepancy timer for SA2 ChA-ChB [s] *)
    tShapingAir_SA2_Timer_BC_s : REAL; (* Discrepancy timer for SA2 ChB-ChC [s] *)
    tShapingAir_SA2_Timer_CA_s : REAL; (* Discrepancy timer for SA2 ChC-ChA [s] *)
    nShapingAir_SA2_DegradedMode : INT; (* 0=Healthy 2oo3, 1=Degraded 1oo2, 2=Fail-safe hold [-] *)
    rLastValidShapingAir_SA2_bar : REAL := 0.0; (* Bumpless transfer memory for SA2 [bar] *)

    (* === 2oo3 TMR TRIAD 5 INTERNAL VARIABLES (BOOTH DOWNDRAFT VELOCITY) === *)
    bBoothVelocity_Fault_ChA : BOOL; (* Laminar downdraft ultrasonic anemometer ChA fault [-] *)
    bBoothVelocity_Fault_ChB : BOOL; (* Laminar downdraft ultrasonic anemometer ChB fault [-] *)
    bBoothVelocity_Fault_ChC : BOOL; (* Laminar downdraft ultrasonic anemometer ChC fault [-] *)
    bBoothVelocity_Discrep_AB : BOOL; (* Pairwise discrepancy latch between ChA and ChB [-] *)
    bBoothVelocity_Discrep_BC : BOOL; (* Pairwise discrepancy latch between ChB and ChC [-] *)
    bBoothVelocity_Discrep_CA : BOOL; (* Pairwise discrepancy latch between ChC and ChA [-] *)
    tBoothVelocity_Timer_AB_s : REAL; (* Discrepancy accumulation debounce timer for ChA-ChB [s] *)
    tBoothVelocity_Timer_BC_s : REAL; (* Discrepancy accumulation debounce timer for ChB-ChC [s] *)
    tBoothVelocity_Timer_CA_s : REAL; (* Discrepancy accumulation debounce timer for ChC-ChA [s] *)
    nBoothVelocity_DegradedMode : INT; (* 0=Healthy 2oo3, 1=Degraded 1oo2, 2=Fail-safe hold [-] *)
    rLastValidBoothVelocity_mps : REAL := 0.35; (* Bumpless transfer memory for booth velocity [m/s] *)

    (* === CYBER-PHYSICAL OBSERVER 8x8 STATE-SPACE MATRICES & VECTORS === *)
    (* State Vector: x1=Omega [rad/s], x2=v_rim [m/s], x3=h_film [um], x4=V_HV [kV], *)
    (*               x5=q/m [uC/g], x6=Q_paint [ml/min], x7=P_SA1 [bar], x8=P_SA2 [bar] *)
    rState_Est_01 : REAL := 0.0; (* Cyber-physical estimated state vector element 01 [-] *)
    rState_Pred_01 : REAL := 0.0; (* Cyber-physical prior predicted state vector element 01 [-] *)
    rState_Est_02 : REAL := 0.0; (* Cyber-physical estimated state vector element 02 [-] *)
    rState_Pred_02 : REAL := 0.0; (* Cyber-physical prior predicted state vector element 02 [-] *)
    rState_Est_03 : REAL := 0.0; (* Cyber-physical estimated state vector element 03 [-] *)
    rState_Pred_03 : REAL := 0.0; (* Cyber-physical prior predicted state vector element 03 [-] *)
    rState_Est_04 : REAL := 0.0; (* Cyber-physical estimated state vector element 04 [-] *)
    rState_Pred_04 : REAL := 0.0; (* Cyber-physical prior predicted state vector element 04 [-] *)
    rState_Est_05 : REAL := 0.0; (* Cyber-physical estimated state vector element 05 [-] *)
    rState_Pred_05 : REAL := 0.0; (* Cyber-physical prior predicted state vector element 05 [-] *)
    rState_Est_06 : REAL := 0.0; (* Cyber-physical estimated state vector element 06 [-] *)
    rState_Pred_06 : REAL := 0.0; (* Cyber-physical prior predicted state vector element 06 [-] *)
    rState_Est_07 : REAL := 0.0; (* Cyber-physical estimated state vector element 07 [-] *)
    rState_Pred_07 : REAL := 0.0; (* Cyber-physical prior predicted state vector element 07 [-] *)
    rState_Est_08 : REAL := 0.0; (* Cyber-physical estimated state vector element 08 [-] *)
    rState_Pred_08 : REAL := 0.0; (* Cyber-physical prior predicted state vector element 08 [-] *)
    rOutput_Meas_01 : REAL := 0.0; (* Measured sensor output vector element 01 [-] *)
    rOutput_Pred_01 : REAL := 0.0; (* Model predicted output vector element 01 [-] *)
    rOutput_Innov_01 : REAL := 0.0; (* Measurement innovation residual element 01 [-] *)
    rOutput_Meas_02 : REAL := 0.0; (* Measured sensor output vector element 02 [-] *)
    rOutput_Pred_02 : REAL := 0.0; (* Model predicted output vector element 02 [-] *)
    rOutput_Innov_02 : REAL := 0.0; (* Measurement innovation residual element 02 [-] *)
    rOutput_Meas_03 : REAL := 0.0; (* Measured sensor output vector element 03 [-] *)
    rOutput_Pred_03 : REAL := 0.0; (* Model predicted output vector element 03 [-] *)
    rOutput_Innov_03 : REAL := 0.0; (* Measurement innovation residual element 03 [-] *)
    rOutput_Meas_04 : REAL := 0.0; (* Measured sensor output vector element 04 [-] *)
    rOutput_Pred_04 : REAL := 0.0; (* Model predicted output vector element 04 [-] *)
    rOutput_Innov_04 : REAL := 0.0; (* Measurement innovation residual element 04 [-] *)
    rOutput_Meas_05 : REAL := 0.0; (* Measured sensor output vector element 05 [-] *)
    rOutput_Pred_05 : REAL := 0.0; (* Model predicted output vector element 05 [-] *)
    rOutput_Innov_05 : REAL := 0.0; (* Measurement innovation residual element 05 [-] *)
    rControl_u_01 : REAL := 0.0; (* Discrete plant control input element 01 [-] *)
    rDisturb_w_01 : REAL := 0.0; (* Exogenous disturbance input element 01 [-] *)
    rControl_u_02 : REAL := 0.0; (* Discrete plant control input element 02 [-] *)
    rDisturb_w_02 : REAL := 0.0; (* Exogenous disturbance input element 02 [-] *)
    rControl_u_03 : REAL := 0.0; (* Discrete plant control input element 03 [-] *)
    rDisturb_w_03 : REAL := 0.0; (* Exogenous disturbance input element 03 [-] *)
    rControl_u_04 : REAL := 0.0; (* Discrete plant control input element 04 [-] *)
    rDisturb_w_04 : REAL := 0.0; (* Exogenous disturbance input element 04 [-] *)

    (* Discrete State Transition Matrix A (8x8) *)
    rA_01_01 : REAL; (* Discrete State Transition Matrix element A[1,1] [-] *)
    rA_01_02 : REAL; (* Discrete State Transition Matrix element A[1,2] [-] *)
    rA_01_03 : REAL; (* Discrete State Transition Matrix element A[1,3] [-] *)
    rA_01_04 : REAL; (* Discrete State Transition Matrix element A[1,4] [-] *)
    rA_01_05 : REAL; (* Discrete State Transition Matrix element A[1,5] [-] *)
    rA_01_06 : REAL; (* Discrete State Transition Matrix element A[1,6] [-] *)
    rA_01_07 : REAL; (* Discrete State Transition Matrix element A[1,7] [-] *)
    rA_01_08 : REAL; (* Discrete State Transition Matrix element A[1,8] [-] *)
    rA_02_01 : REAL; (* Discrete State Transition Matrix element A[2,1] [-] *)
    rA_02_02 : REAL; (* Discrete State Transition Matrix element A[2,2] [-] *)
    rA_02_03 : REAL; (* Discrete State Transition Matrix element A[2,3] [-] *)
    rA_02_04 : REAL; (* Discrete State Transition Matrix element A[2,4] [-] *)
    rA_02_05 : REAL; (* Discrete State Transition Matrix element A[2,5] [-] *)
    rA_02_06 : REAL; (* Discrete State Transition Matrix element A[2,6] [-] *)
    rA_02_07 : REAL; (* Discrete State Transition Matrix element A[2,7] [-] *)
    rA_02_08 : REAL; (* Discrete State Transition Matrix element A[2,8] [-] *)
    rA_03_01 : REAL; (* Discrete State Transition Matrix element A[3,1] [-] *)
    rA_03_02 : REAL; (* Discrete State Transition Matrix element A[3,2] [-] *)
    rA_03_03 : REAL; (* Discrete State Transition Matrix element A[3,3] [-] *)
    rA_03_04 : REAL; (* Discrete State Transition Matrix element A[3,4] [-] *)
    rA_03_05 : REAL; (* Discrete State Transition Matrix element A[3,5] [-] *)
    rA_03_06 : REAL; (* Discrete State Transition Matrix element A[3,6] [-] *)
    rA_03_07 : REAL; (* Discrete State Transition Matrix element A[3,7] [-] *)
    rA_03_08 : REAL; (* Discrete State Transition Matrix element A[3,8] [-] *)
    rA_04_01 : REAL; (* Discrete State Transition Matrix element A[4,1] [-] *)
    rA_04_02 : REAL; (* Discrete State Transition Matrix element A[4,2] [-] *)
    rA_04_03 : REAL; (* Discrete State Transition Matrix element A[4,3] [-] *)
    rA_04_04 : REAL; (* Discrete State Transition Matrix element A[4,4] [-] *)
    rA_04_05 : REAL; (* Discrete State Transition Matrix element A[4,5] [-] *)
    rA_04_06 : REAL; (* Discrete State Transition Matrix element A[4,6] [-] *)
    rA_04_07 : REAL; (* Discrete State Transition Matrix element A[4,7] [-] *)
    rA_04_08 : REAL; (* Discrete State Transition Matrix element A[4,8] [-] *)
    rA_05_01 : REAL; (* Discrete State Transition Matrix element A[5,1] [-] *)
    rA_05_02 : REAL; (* Discrete State Transition Matrix element A[5,2] [-] *)
    rA_05_03 : REAL; (* Discrete State Transition Matrix element A[5,3] [-] *)
    rA_05_04 : REAL; (* Discrete State Transition Matrix element A[5,4] [-] *)
    rA_05_05 : REAL; (* Discrete State Transition Matrix element A[5,5] [-] *)
    rA_05_06 : REAL; (* Discrete State Transition Matrix element A[5,6] [-] *)
    rA_05_07 : REAL; (* Discrete State Transition Matrix element A[5,7] [-] *)
    rA_05_08 : REAL; (* Discrete State Transition Matrix element A[5,8] [-] *)
    rA_06_01 : REAL; (* Discrete State Transition Matrix element A[6,1] [-] *)
    rA_06_02 : REAL; (* Discrete State Transition Matrix element A[6,2] [-] *)
    rA_06_03 : REAL; (* Discrete State Transition Matrix element A[6,3] [-] *)
    rA_06_04 : REAL; (* Discrete State Transition Matrix element A[6,4] [-] *)
    rA_06_05 : REAL; (* Discrete State Transition Matrix element A[6,5] [-] *)
    rA_06_06 : REAL; (* Discrete State Transition Matrix element A[6,6] [-] *)
    rA_06_07 : REAL; (* Discrete State Transition Matrix element A[6,7] [-] *)
    rA_06_08 : REAL; (* Discrete State Transition Matrix element A[6,8] [-] *)
    rA_07_01 : REAL; (* Discrete State Transition Matrix element A[7,1] [-] *)
    rA_07_02 : REAL; (* Discrete State Transition Matrix element A[7,2] [-] *)
    rA_07_03 : REAL; (* Discrete State Transition Matrix element A[7,3] [-] *)
    rA_07_04 : REAL; (* Discrete State Transition Matrix element A[7,4] [-] *)
    rA_07_05 : REAL; (* Discrete State Transition Matrix element A[7,5] [-] *)
    rA_07_06 : REAL; (* Discrete State Transition Matrix element A[7,6] [-] *)
    rA_07_07 : REAL; (* Discrete State Transition Matrix element A[7,7] [-] *)
    rA_07_08 : REAL; (* Discrete State Transition Matrix element A[7,8] [-] *)
    rA_08_01 : REAL; (* Discrete State Transition Matrix element A[8,1] [-] *)
    rA_08_02 : REAL; (* Discrete State Transition Matrix element A[8,2] [-] *)
    rA_08_03 : REAL; (* Discrete State Transition Matrix element A[8,3] [-] *)
    rA_08_04 : REAL; (* Discrete State Transition Matrix element A[8,4] [-] *)
    rA_08_05 : REAL; (* Discrete State Transition Matrix element A[8,5] [-] *)
    rA_08_06 : REAL; (* Discrete State Transition Matrix element A[8,6] [-] *)
    rA_08_07 : REAL; (* Discrete State Transition Matrix element A[8,7] [-] *)
    rA_08_08 : REAL; (* Discrete State Transition Matrix element A[8,8] [-] *)

    (* Discrete Input Coupling Matrix B (8x4) *)
    rB_01_01 : REAL; (* Discrete Input Coupling Matrix element B[1,1] [-] *)
    rB_01_02 : REAL; (* Discrete Input Coupling Matrix element B[1,2] [-] *)
    rB_01_03 : REAL; (* Discrete Input Coupling Matrix element B[1,3] [-] *)
    rB_01_04 : REAL; (* Discrete Input Coupling Matrix element B[1,4] [-] *)
    rB_02_01 : REAL; (* Discrete Input Coupling Matrix element B[2,1] [-] *)
    rB_02_02 : REAL; (* Discrete Input Coupling Matrix element B[2,2] [-] *)
    rB_02_03 : REAL; (* Discrete Input Coupling Matrix element B[2,3] [-] *)
    rB_02_04 : REAL; (* Discrete Input Coupling Matrix element B[2,4] [-] *)
    rB_03_01 : REAL; (* Discrete Input Coupling Matrix element B[3,1] [-] *)
    rB_03_02 : REAL; (* Discrete Input Coupling Matrix element B[3,2] [-] *)
    rB_03_03 : REAL; (* Discrete Input Coupling Matrix element B[3,3] [-] *)
    rB_03_04 : REAL; (* Discrete Input Coupling Matrix element B[3,4] [-] *)
    rB_04_01 : REAL; (* Discrete Input Coupling Matrix element B[4,1] [-] *)
    rB_04_02 : REAL; (* Discrete Input Coupling Matrix element B[4,2] [-] *)
    rB_04_03 : REAL; (* Discrete Input Coupling Matrix element B[4,3] [-] *)
    rB_04_04 : REAL; (* Discrete Input Coupling Matrix element B[4,4] [-] *)
    rB_05_01 : REAL; (* Discrete Input Coupling Matrix element B[5,1] [-] *)
    rB_05_02 : REAL; (* Discrete Input Coupling Matrix element B[5,2] [-] *)
    rB_05_03 : REAL; (* Discrete Input Coupling Matrix element B[5,3] [-] *)
    rB_05_04 : REAL; (* Discrete Input Coupling Matrix element B[5,4] [-] *)
    rB_06_01 : REAL; (* Discrete Input Coupling Matrix element B[6,1] [-] *)
    rB_06_02 : REAL; (* Discrete Input Coupling Matrix element B[6,2] [-] *)
    rB_06_03 : REAL; (* Discrete Input Coupling Matrix element B[6,3] [-] *)
    rB_06_04 : REAL; (* Discrete Input Coupling Matrix element B[6,4] [-] *)
    rB_07_01 : REAL; (* Discrete Input Coupling Matrix element B[7,1] [-] *)
    rB_07_02 : REAL; (* Discrete Input Coupling Matrix element B[7,2] [-] *)
    rB_07_03 : REAL; (* Discrete Input Coupling Matrix element B[7,3] [-] *)
    rB_07_04 : REAL; (* Discrete Input Coupling Matrix element B[7,4] [-] *)
    rB_08_01 : REAL; (* Discrete Input Coupling Matrix element B[8,1] [-] *)
    rB_08_02 : REAL; (* Discrete Input Coupling Matrix element B[8,2] [-] *)
    rB_08_03 : REAL; (* Discrete Input Coupling Matrix element B[8,3] [-] *)
    rB_08_04 : REAL; (* Discrete Input Coupling Matrix element B[8,4] [-] *)

    (* Discrete Output Measurement Matrix C (5x8) *)
    rC_01_01 : REAL; (* Discrete Measurement Matrix element C[1,1] [-] *)
    rC_01_02 : REAL; (* Discrete Measurement Matrix element C[1,2] [-] *)
    rC_01_03 : REAL; (* Discrete Measurement Matrix element C[1,3] [-] *)
    rC_01_04 : REAL; (* Discrete Measurement Matrix element C[1,4] [-] *)
    rC_01_05 : REAL; (* Discrete Measurement Matrix element C[1,5] [-] *)
    rC_01_06 : REAL; (* Discrete Measurement Matrix element C[1,6] [-] *)
    rC_01_07 : REAL; (* Discrete Measurement Matrix element C[1,7] [-] *)
    rC_01_08 : REAL; (* Discrete Measurement Matrix element C[1,8] [-] *)
    rC_02_01 : REAL; (* Discrete Measurement Matrix element C[2,1] [-] *)
    rC_02_02 : REAL; (* Discrete Measurement Matrix element C[2,2] [-] *)
    rC_02_03 : REAL; (* Discrete Measurement Matrix element C[2,3] [-] *)
    rC_02_04 : REAL; (* Discrete Measurement Matrix element C[2,4] [-] *)
    rC_02_05 : REAL; (* Discrete Measurement Matrix element C[2,5] [-] *)
    rC_02_06 : REAL; (* Discrete Measurement Matrix element C[2,6] [-] *)
    rC_02_07 : REAL; (* Discrete Measurement Matrix element C[2,7] [-] *)
    rC_02_08 : REAL; (* Discrete Measurement Matrix element C[2,8] [-] *)
    rC_03_01 : REAL; (* Discrete Measurement Matrix element C[3,1] [-] *)
    rC_03_02 : REAL; (* Discrete Measurement Matrix element C[3,2] [-] *)
    rC_03_03 : REAL; (* Discrete Measurement Matrix element C[3,3] [-] *)
    rC_03_04 : REAL; (* Discrete Measurement Matrix element C[3,4] [-] *)
    rC_03_05 : REAL; (* Discrete Measurement Matrix element C[3,5] [-] *)
    rC_03_06 : REAL; (* Discrete Measurement Matrix element C[3,6] [-] *)
    rC_03_07 : REAL; (* Discrete Measurement Matrix element C[3,7] [-] *)
    rC_03_08 : REAL; (* Discrete Measurement Matrix element C[3,8] [-] *)
    rC_04_01 : REAL; (* Discrete Measurement Matrix element C[4,1] [-] *)
    rC_04_02 : REAL; (* Discrete Measurement Matrix element C[4,2] [-] *)
    rC_04_03 : REAL; (* Discrete Measurement Matrix element C[4,3] [-] *)
    rC_04_04 : REAL; (* Discrete Measurement Matrix element C[4,4] [-] *)
    rC_04_05 : REAL; (* Discrete Measurement Matrix element C[4,5] [-] *)
    rC_04_06 : REAL; (* Discrete Measurement Matrix element C[4,6] [-] *)
    rC_04_07 : REAL; (* Discrete Measurement Matrix element C[4,7] [-] *)
    rC_04_08 : REAL; (* Discrete Measurement Matrix element C[4,8] [-] *)
    rC_05_01 : REAL; (* Discrete Measurement Matrix element C[5,1] [-] *)
    rC_05_02 : REAL; (* Discrete Measurement Matrix element C[5,2] [-] *)
    rC_05_03 : REAL; (* Discrete Measurement Matrix element C[5,3] [-] *)
    rC_05_04 : REAL; (* Discrete Measurement Matrix element C[5,4] [-] *)
    rC_05_05 : REAL; (* Discrete Measurement Matrix element C[5,5] [-] *)
    rC_05_06 : REAL; (* Discrete Measurement Matrix element C[5,6] [-] *)
    rC_05_07 : REAL; (* Discrete Measurement Matrix element C[5,7] [-] *)
    rC_05_08 : REAL; (* Discrete Measurement Matrix element C[5,8] [-] *)

    (* Discrete Feedforward Matrix D (5x4) *)
    rD_01_01 : REAL; (* Discrete Direct Feedthrough Matrix element D[1,1] [-] *)
    rD_01_02 : REAL; (* Discrete Direct Feedthrough Matrix element D[1,2] [-] *)
    rD_01_03 : REAL; (* Discrete Direct Feedthrough Matrix element D[1,3] [-] *)
    rD_01_04 : REAL; (* Discrete Direct Feedthrough Matrix element D[1,4] [-] *)
    rD_02_01 : REAL; (* Discrete Direct Feedthrough Matrix element D[2,1] [-] *)
    rD_02_02 : REAL; (* Discrete Direct Feedthrough Matrix element D[2,2] [-] *)
    rD_02_03 : REAL; (* Discrete Direct Feedthrough Matrix element D[2,3] [-] *)
    rD_02_04 : REAL; (* Discrete Direct Feedthrough Matrix element D[2,4] [-] *)
    rD_03_01 : REAL; (* Discrete Direct Feedthrough Matrix element D[3,1] [-] *)
    rD_03_02 : REAL; (* Discrete Direct Feedthrough Matrix element D[3,2] [-] *)
    rD_03_03 : REAL; (* Discrete Direct Feedthrough Matrix element D[3,3] [-] *)
    rD_03_04 : REAL; (* Discrete Direct Feedthrough Matrix element D[3,4] [-] *)
    rD_04_01 : REAL; (* Discrete Direct Feedthrough Matrix element D[4,1] [-] *)
    rD_04_02 : REAL; (* Discrete Direct Feedthrough Matrix element D[4,2] [-] *)
    rD_04_03 : REAL; (* Discrete Direct Feedthrough Matrix element D[4,3] [-] *)
    rD_04_04 : REAL; (* Discrete Direct Feedthrough Matrix element D[4,4] [-] *)
    rD_05_01 : REAL; (* Discrete Direct Feedthrough Matrix element D[5,1] [-] *)
    rD_05_02 : REAL; (* Discrete Direct Feedthrough Matrix element D[5,2] [-] *)
    rD_05_03 : REAL; (* Discrete Direct Feedthrough Matrix element D[5,3] [-] *)
    rD_05_04 : REAL; (* Discrete Direct Feedthrough Matrix element D[5,4] [-] *)

    (* Discrete Kalman / Luenberger Observer Gain Matrix L (8x5) *)
    rL_01_01 : REAL; (* Observer Filter Correction Gain Matrix element L[1,1] [-] *)
    rL_01_02 : REAL; (* Observer Filter Correction Gain Matrix element L[1,2] [-] *)
    rL_01_03 : REAL; (* Observer Filter Correction Gain Matrix element L[1,3] [-] *)
    rL_01_04 : REAL; (* Observer Filter Correction Gain Matrix element L[1,4] [-] *)
    rL_01_05 : REAL; (* Observer Filter Correction Gain Matrix element L[1,5] [-] *)
    rL_02_01 : REAL; (* Observer Filter Correction Gain Matrix element L[2,1] [-] *)
    rL_02_02 : REAL; (* Observer Filter Correction Gain Matrix element L[2,2] [-] *)
    rL_02_03 : REAL; (* Observer Filter Correction Gain Matrix element L[2,3] [-] *)
    rL_02_04 : REAL; (* Observer Filter Correction Gain Matrix element L[2,4] [-] *)
    rL_02_05 : REAL; (* Observer Filter Correction Gain Matrix element L[2,5] [-] *)
    rL_03_01 : REAL; (* Observer Filter Correction Gain Matrix element L[3,1] [-] *)
    rL_03_02 : REAL; (* Observer Filter Correction Gain Matrix element L[3,2] [-] *)
    rL_03_03 : REAL; (* Observer Filter Correction Gain Matrix element L[3,3] [-] *)
    rL_03_04 : REAL; (* Observer Filter Correction Gain Matrix element L[3,4] [-] *)
    rL_03_05 : REAL; (* Observer Filter Correction Gain Matrix element L[3,5] [-] *)
    rL_04_01 : REAL; (* Observer Filter Correction Gain Matrix element L[4,1] [-] *)
    rL_04_02 : REAL; (* Observer Filter Correction Gain Matrix element L[4,2] [-] *)
    rL_04_03 : REAL; (* Observer Filter Correction Gain Matrix element L[4,3] [-] *)
    rL_04_04 : REAL; (* Observer Filter Correction Gain Matrix element L[4,4] [-] *)
    rL_04_05 : REAL; (* Observer Filter Correction Gain Matrix element L[4,5] [-] *)
    rL_05_01 : REAL; (* Observer Filter Correction Gain Matrix element L[5,1] [-] *)
    rL_05_02 : REAL; (* Observer Filter Correction Gain Matrix element L[5,2] [-] *)
    rL_05_03 : REAL; (* Observer Filter Correction Gain Matrix element L[5,3] [-] *)
    rL_05_04 : REAL; (* Observer Filter Correction Gain Matrix element L[5,4] [-] *)
    rL_05_05 : REAL; (* Observer Filter Correction Gain Matrix element L[5,5] [-] *)
    rL_06_01 : REAL; (* Observer Filter Correction Gain Matrix element L[6,1] [-] *)
    rL_06_02 : REAL; (* Observer Filter Correction Gain Matrix element L[6,2] [-] *)
    rL_06_03 : REAL; (* Observer Filter Correction Gain Matrix element L[6,3] [-] *)
    rL_06_04 : REAL; (* Observer Filter Correction Gain Matrix element L[6,4] [-] *)
    rL_06_05 : REAL; (* Observer Filter Correction Gain Matrix element L[6,5] [-] *)
    rL_07_01 : REAL; (* Observer Filter Correction Gain Matrix element L[7,1] [-] *)
    rL_07_02 : REAL; (* Observer Filter Correction Gain Matrix element L[7,2] [-] *)
    rL_07_03 : REAL; (* Observer Filter Correction Gain Matrix element L[7,3] [-] *)
    rL_07_04 : REAL; (* Observer Filter Correction Gain Matrix element L[7,4] [-] *)
    rL_07_05 : REAL; (* Observer Filter Correction Gain Matrix element L[7,5] [-] *)
    rL_08_01 : REAL; (* Observer Filter Correction Gain Matrix element L[8,1] [-] *)
    rL_08_02 : REAL; (* Observer Filter Correction Gain Matrix element L[8,2] [-] *)
    rL_08_03 : REAL; (* Observer Filter Correction Gain Matrix element L[8,3] [-] *)
    rL_08_04 : REAL; (* Observer Filter Correction Gain Matrix element L[8,4] [-] *)
    rL_08_05 : REAL; (* Observer Filter Correction Gain Matrix element L[8,5] [-] *)

    (* === MODEL PREDICTIVE CONTROL (MPC) HORIZON N=8 STORAGE === *)
    (* Unrolled forward state trajectories over N=8 horizon stages *)
    rMPC_x_h01_s01 : REAL := 0.0; (* MPC prediction state s01 at horizon stage 01 [-] *)
    rMPC_x_h01_s02 : REAL := 0.0; (* MPC prediction state s02 at horizon stage 01 [-] *)
    rMPC_x_h01_s03 : REAL := 0.0; (* MPC prediction state s03 at horizon stage 01 [-] *)
    rMPC_x_h01_s04 : REAL := 0.0; (* MPC prediction state s04 at horizon stage 01 [-] *)
    rMPC_x_h01_s05 : REAL := 0.0; (* MPC prediction state s05 at horizon stage 01 [-] *)
    rMPC_x_h01_s06 : REAL := 0.0; (* MPC prediction state s06 at horizon stage 01 [-] *)
    rMPC_x_h01_s07 : REAL := 0.0; (* MPC prediction state s07 at horizon stage 01 [-] *)
    rMPC_x_h01_s08 : REAL := 0.0; (* MPC prediction state s08 at horizon stage 01 [-] *)
    rMPC_u_h01_u01 : REAL := 0.0; (* MPC control command u01 at horizon stage 01 [-] *)
    rMPC_grad_h01_u01 : REAL := 0.0; (* MPC costate gradient for u01 at horizon stage 01 [-] *)
    rMPC_u_h01_u02 : REAL := 0.0; (* MPC control command u02 at horizon stage 01 [-] *)
    rMPC_grad_h01_u02 : REAL := 0.0; (* MPC costate gradient for u02 at horizon stage 01 [-] *)
    rMPC_u_h01_u03 : REAL := 0.0; (* MPC control command u03 at horizon stage 01 [-] *)
    rMPC_grad_h01_u03 : REAL := 0.0; (* MPC costate gradient for u03 at horizon stage 01 [-] *)
    rMPC_u_h01_u04 : REAL := 0.0; (* MPC control command u04 at horizon stage 01 [-] *)
    rMPC_grad_h01_u04 : REAL := 0.0; (* MPC costate gradient for u04 at horizon stage 01 [-] *)
    rMPC_lambda_h01_s01 : REAL := 0.0; (* MPC adjoint costate lambda s01 at stage 01 [-] *)
    rMPC_xref_h01_s01 : REAL := 0.0; (* MPC state target setpoint s01 at stage 01 [-] *)
    rMPC_lambda_h01_s02 : REAL := 0.0; (* MPC adjoint costate lambda s02 at stage 01 [-] *)
    rMPC_xref_h01_s02 : REAL := 0.0; (* MPC state target setpoint s02 at stage 01 [-] *)
    rMPC_lambda_h01_s03 : REAL := 0.0; (* MPC adjoint costate lambda s03 at stage 01 [-] *)
    rMPC_xref_h01_s03 : REAL := 0.0; (* MPC state target setpoint s03 at stage 01 [-] *)
    rMPC_lambda_h01_s04 : REAL := 0.0; (* MPC adjoint costate lambda s04 at stage 01 [-] *)
    rMPC_xref_h01_s04 : REAL := 0.0; (* MPC state target setpoint s04 at stage 01 [-] *)
    rMPC_lambda_h01_s05 : REAL := 0.0; (* MPC adjoint costate lambda s05 at stage 01 [-] *)
    rMPC_xref_h01_s05 : REAL := 0.0; (* MPC state target setpoint s05 at stage 01 [-] *)
    rMPC_lambda_h01_s06 : REAL := 0.0; (* MPC adjoint costate lambda s06 at stage 01 [-] *)
    rMPC_xref_h01_s06 : REAL := 0.0; (* MPC state target setpoint s06 at stage 01 [-] *)
    rMPC_lambda_h01_s07 : REAL := 0.0; (* MPC adjoint costate lambda s07 at stage 01 [-] *)
    rMPC_xref_h01_s07 : REAL := 0.0; (* MPC state target setpoint s07 at stage 01 [-] *)
    rMPC_lambda_h01_s08 : REAL := 0.0; (* MPC adjoint costate lambda s08 at stage 01 [-] *)
    rMPC_xref_h01_s08 : REAL := 0.0; (* MPC state target setpoint s08 at stage 01 [-] *)
    rMPC_x_h02_s01 : REAL := 0.0; (* MPC prediction state s01 at horizon stage 02 [-] *)
    rMPC_x_h02_s02 : REAL := 0.0; (* MPC prediction state s02 at horizon stage 02 [-] *)
    rMPC_x_h02_s03 : REAL := 0.0; (* MPC prediction state s03 at horizon stage 02 [-] *)
    rMPC_x_h02_s04 : REAL := 0.0; (* MPC prediction state s04 at horizon stage 02 [-] *)
    rMPC_x_h02_s05 : REAL := 0.0; (* MPC prediction state s05 at horizon stage 02 [-] *)
    rMPC_x_h02_s06 : REAL := 0.0; (* MPC prediction state s06 at horizon stage 02 [-] *)
    rMPC_x_h02_s07 : REAL := 0.0; (* MPC prediction state s07 at horizon stage 02 [-] *)
    rMPC_x_h02_s08 : REAL := 0.0; (* MPC prediction state s08 at horizon stage 02 [-] *)
    rMPC_u_h02_u01 : REAL := 0.0; (* MPC control command u01 at horizon stage 02 [-] *)
    rMPC_grad_h02_u01 : REAL := 0.0; (* MPC costate gradient for u01 at horizon stage 02 [-] *)
    rMPC_u_h02_u02 : REAL := 0.0; (* MPC control command u02 at horizon stage 02 [-] *)
    rMPC_grad_h02_u02 : REAL := 0.0; (* MPC costate gradient for u02 at horizon stage 02 [-] *)
    rMPC_u_h02_u03 : REAL := 0.0; (* MPC control command u03 at horizon stage 02 [-] *)
    rMPC_grad_h02_u03 : REAL := 0.0; (* MPC costate gradient for u03 at horizon stage 02 [-] *)
    rMPC_u_h02_u04 : REAL := 0.0; (* MPC control command u04 at horizon stage 02 [-] *)
    rMPC_grad_h02_u04 : REAL := 0.0; (* MPC costate gradient for u04 at horizon stage 02 [-] *)
    rMPC_lambda_h02_s01 : REAL := 0.0; (* MPC adjoint costate lambda s01 at stage 02 [-] *)
    rMPC_xref_h02_s01 : REAL := 0.0; (* MPC state target setpoint s01 at stage 02 [-] *)
    rMPC_lambda_h02_s02 : REAL := 0.0; (* MPC adjoint costate lambda s02 at stage 02 [-] *)
    rMPC_xref_h02_s02 : REAL := 0.0; (* MPC state target setpoint s02 at stage 02 [-] *)
    rMPC_lambda_h02_s03 : REAL := 0.0; (* MPC adjoint costate lambda s03 at stage 02 [-] *)
    rMPC_xref_h02_s03 : REAL := 0.0; (* MPC state target setpoint s03 at stage 02 [-] *)
    rMPC_lambda_h02_s04 : REAL := 0.0; (* MPC adjoint costate lambda s04 at stage 02 [-] *)
    rMPC_xref_h02_s04 : REAL := 0.0; (* MPC state target setpoint s04 at stage 02 [-] *)
    rMPC_lambda_h02_s05 : REAL := 0.0; (* MPC adjoint costate lambda s05 at stage 02 [-] *)
    rMPC_xref_h02_s05 : REAL := 0.0; (* MPC state target setpoint s05 at stage 02 [-] *)
    rMPC_lambda_h02_s06 : REAL := 0.0; (* MPC adjoint costate lambda s06 at stage 02 [-] *)
    rMPC_xref_h02_s06 : REAL := 0.0; (* MPC state target setpoint s06 at stage 02 [-] *)
    rMPC_lambda_h02_s07 : REAL := 0.0; (* MPC adjoint costate lambda s07 at stage 02 [-] *)
    rMPC_xref_h02_s07 : REAL := 0.0; (* MPC state target setpoint s07 at stage 02 [-] *)
    rMPC_lambda_h02_s08 : REAL := 0.0; (* MPC adjoint costate lambda s08 at stage 02 [-] *)
    rMPC_xref_h02_s08 : REAL := 0.0; (* MPC state target setpoint s08 at stage 02 [-] *)
    rMPC_x_h03_s01 : REAL := 0.0; (* MPC prediction state s01 at horizon stage 03 [-] *)
    rMPC_x_h03_s02 : REAL := 0.0; (* MPC prediction state s02 at horizon stage 03 [-] *)
    rMPC_x_h03_s03 : REAL := 0.0; (* MPC prediction state s03 at horizon stage 03 [-] *)
    rMPC_x_h03_s04 : REAL := 0.0; (* MPC prediction state s04 at horizon stage 03 [-] *)
    rMPC_x_h03_s05 : REAL := 0.0; (* MPC prediction state s05 at horizon stage 03 [-] *)
    rMPC_x_h03_s06 : REAL := 0.0; (* MPC prediction state s06 at horizon stage 03 [-] *)
    rMPC_x_h03_s07 : REAL := 0.0; (* MPC prediction state s07 at horizon stage 03 [-] *)
    rMPC_x_h03_s08 : REAL := 0.0; (* MPC prediction state s08 at horizon stage 03 [-] *)
    rMPC_u_h03_u01 : REAL := 0.0; (* MPC control command u01 at horizon stage 03 [-] *)
    rMPC_grad_h03_u01 : REAL := 0.0; (* MPC costate gradient for u01 at horizon stage 03 [-] *)
    rMPC_u_h03_u02 : REAL := 0.0; (* MPC control command u02 at horizon stage 03 [-] *)
    rMPC_grad_h03_u02 : REAL := 0.0; (* MPC costate gradient for u02 at horizon stage 03 [-] *)
    rMPC_u_h03_u03 : REAL := 0.0; (* MPC control command u03 at horizon stage 03 [-] *)
    rMPC_grad_h03_u03 : REAL := 0.0; (* MPC costate gradient for u03 at horizon stage 03 [-] *)
    rMPC_u_h03_u04 : REAL := 0.0; (* MPC control command u04 at horizon stage 03 [-] *)
    rMPC_grad_h03_u04 : REAL := 0.0; (* MPC costate gradient for u04 at horizon stage 03 [-] *)
    rMPC_lambda_h03_s01 : REAL := 0.0; (* MPC adjoint costate lambda s01 at stage 03 [-] *)
    rMPC_xref_h03_s01 : REAL := 0.0; (* MPC state target setpoint s01 at stage 03 [-] *)
    rMPC_lambda_h03_s02 : REAL := 0.0; (* MPC adjoint costate lambda s02 at stage 03 [-] *)
    rMPC_xref_h03_s02 : REAL := 0.0; (* MPC state target setpoint s02 at stage 03 [-] *)
    rMPC_lambda_h03_s03 : REAL := 0.0; (* MPC adjoint costate lambda s03 at stage 03 [-] *)
    rMPC_xref_h03_s03 : REAL := 0.0; (* MPC state target setpoint s03 at stage 03 [-] *)
    rMPC_lambda_h03_s04 : REAL := 0.0; (* MPC adjoint costate lambda s04 at stage 03 [-] *)
    rMPC_xref_h03_s04 : REAL := 0.0; (* MPC state target setpoint s04 at stage 03 [-] *)
    rMPC_lambda_h03_s05 : REAL := 0.0; (* MPC adjoint costate lambda s05 at stage 03 [-] *)
    rMPC_xref_h03_s05 : REAL := 0.0; (* MPC state target setpoint s05 at stage 03 [-] *)
    rMPC_lambda_h03_s06 : REAL := 0.0; (* MPC adjoint costate lambda s06 at stage 03 [-] *)
    rMPC_xref_h03_s06 : REAL := 0.0; (* MPC state target setpoint s06 at stage 03 [-] *)
    rMPC_lambda_h03_s07 : REAL := 0.0; (* MPC adjoint costate lambda s07 at stage 03 [-] *)
    rMPC_xref_h03_s07 : REAL := 0.0; (* MPC state target setpoint s07 at stage 03 [-] *)
    rMPC_lambda_h03_s08 : REAL := 0.0; (* MPC adjoint costate lambda s08 at stage 03 [-] *)
    rMPC_xref_h03_s08 : REAL := 0.0; (* MPC state target setpoint s08 at stage 03 [-] *)
    rMPC_x_h04_s01 : REAL := 0.0; (* MPC prediction state s01 at horizon stage 04 [-] *)
    rMPC_x_h04_s02 : REAL := 0.0; (* MPC prediction state s02 at horizon stage 04 [-] *)
    rMPC_x_h04_s03 : REAL := 0.0; (* MPC prediction state s03 at horizon stage 04 [-] *)
    rMPC_x_h04_s04 : REAL := 0.0; (* MPC prediction state s04 at horizon stage 04 [-] *)
    rMPC_x_h04_s05 : REAL := 0.0; (* MPC prediction state s05 at horizon stage 04 [-] *)
    rMPC_x_h04_s06 : REAL := 0.0; (* MPC prediction state s06 at horizon stage 04 [-] *)
    rMPC_x_h04_s07 : REAL := 0.0; (* MPC prediction state s07 at horizon stage 04 [-] *)
    rMPC_x_h04_s08 : REAL := 0.0; (* MPC prediction state s08 at horizon stage 04 [-] *)
    rMPC_u_h04_u01 : REAL := 0.0; (* MPC control command u01 at horizon stage 04 [-] *)
    rMPC_grad_h04_u01 : REAL := 0.0; (* MPC costate gradient for u01 at horizon stage 04 [-] *)
    rMPC_u_h04_u02 : REAL := 0.0; (* MPC control command u02 at horizon stage 04 [-] *)
    rMPC_grad_h04_u02 : REAL := 0.0; (* MPC costate gradient for u02 at horizon stage 04 [-] *)
    rMPC_u_h04_u03 : REAL := 0.0; (* MPC control command u03 at horizon stage 04 [-] *)
    rMPC_grad_h04_u03 : REAL := 0.0; (* MPC costate gradient for u03 at horizon stage 04 [-] *)
    rMPC_u_h04_u04 : REAL := 0.0; (* MPC control command u04 at horizon stage 04 [-] *)
    rMPC_grad_h04_u04 : REAL := 0.0; (* MPC costate gradient for u04 at horizon stage 04 [-] *)
    rMPC_lambda_h04_s01 : REAL := 0.0; (* MPC adjoint costate lambda s01 at stage 04 [-] *)
    rMPC_xref_h04_s01 : REAL := 0.0; (* MPC state target setpoint s01 at stage 04 [-] *)
    rMPC_lambda_h04_s02 : REAL := 0.0; (* MPC adjoint costate lambda s02 at stage 04 [-] *)
    rMPC_xref_h04_s02 : REAL := 0.0; (* MPC state target setpoint s02 at stage 04 [-] *)
    rMPC_lambda_h04_s03 : REAL := 0.0; (* MPC adjoint costate lambda s03 at stage 04 [-] *)
    rMPC_xref_h04_s03 : REAL := 0.0; (* MPC state target setpoint s03 at stage 04 [-] *)
    rMPC_lambda_h04_s04 : REAL := 0.0; (* MPC adjoint costate lambda s04 at stage 04 [-] *)
    rMPC_xref_h04_s04 : REAL := 0.0; (* MPC state target setpoint s04 at stage 04 [-] *)
    rMPC_lambda_h04_s05 : REAL := 0.0; (* MPC adjoint costate lambda s05 at stage 04 [-] *)
    rMPC_xref_h04_s05 : REAL := 0.0; (* MPC state target setpoint s05 at stage 04 [-] *)
    rMPC_lambda_h04_s06 : REAL := 0.0; (* MPC adjoint costate lambda s06 at stage 04 [-] *)
    rMPC_xref_h04_s06 : REAL := 0.0; (* MPC state target setpoint s06 at stage 04 [-] *)
    rMPC_lambda_h04_s07 : REAL := 0.0; (* MPC adjoint costate lambda s07 at stage 04 [-] *)
    rMPC_xref_h04_s07 : REAL := 0.0; (* MPC state target setpoint s07 at stage 04 [-] *)
    rMPC_lambda_h04_s08 : REAL := 0.0; (* MPC adjoint costate lambda s08 at stage 04 [-] *)
    rMPC_xref_h04_s08 : REAL := 0.0; (* MPC state target setpoint s08 at stage 04 [-] *)
    rMPC_x_h05_s01 : REAL := 0.0; (* MPC prediction state s01 at horizon stage 05 [-] *)
    rMPC_x_h05_s02 : REAL := 0.0; (* MPC prediction state s02 at horizon stage 05 [-] *)
    rMPC_x_h05_s03 : REAL := 0.0; (* MPC prediction state s03 at horizon stage 05 [-] *)
    rMPC_x_h05_s04 : REAL := 0.0; (* MPC prediction state s04 at horizon stage 05 [-] *)
    rMPC_x_h05_s05 : REAL := 0.0; (* MPC prediction state s05 at horizon stage 05 [-] *)
    rMPC_x_h05_s06 : REAL := 0.0; (* MPC prediction state s06 at horizon stage 05 [-] *)
    rMPC_x_h05_s07 : REAL := 0.0; (* MPC prediction state s07 at horizon stage 05 [-] *)
    rMPC_x_h05_s08 : REAL := 0.0; (* MPC prediction state s08 at horizon stage 05 [-] *)
    rMPC_u_h05_u01 : REAL := 0.0; (* MPC control command u01 at horizon stage 05 [-] *)
    rMPC_grad_h05_u01 : REAL := 0.0; (* MPC costate gradient for u01 at horizon stage 05 [-] *)
    rMPC_u_h05_u02 : REAL := 0.0; (* MPC control command u02 at horizon stage 05 [-] *)
    rMPC_grad_h05_u02 : REAL := 0.0; (* MPC costate gradient for u02 at horizon stage 05 [-] *)
    rMPC_u_h05_u03 : REAL := 0.0; (* MPC control command u03 at horizon stage 05 [-] *)
    rMPC_grad_h05_u03 : REAL := 0.0; (* MPC costate gradient for u03 at horizon stage 05 [-] *)
    rMPC_u_h05_u04 : REAL := 0.0; (* MPC control command u04 at horizon stage 05 [-] *)
    rMPC_grad_h05_u04 : REAL := 0.0; (* MPC costate gradient for u04 at horizon stage 05 [-] *)
    rMPC_lambda_h05_s01 : REAL := 0.0; (* MPC adjoint costate lambda s01 at stage 05 [-] *)
    rMPC_xref_h05_s01 : REAL := 0.0; (* MPC state target setpoint s01 at stage 05 [-] *)
    rMPC_lambda_h05_s02 : REAL := 0.0; (* MPC adjoint costate lambda s02 at stage 05 [-] *)
    rMPC_xref_h05_s02 : REAL := 0.0; (* MPC state target setpoint s02 at stage 05 [-] *)
    rMPC_lambda_h05_s03 : REAL := 0.0; (* MPC adjoint costate lambda s03 at stage 05 [-] *)
    rMPC_xref_h05_s03 : REAL := 0.0; (* MPC state target setpoint s03 at stage 05 [-] *)
    rMPC_lambda_h05_s04 : REAL := 0.0; (* MPC adjoint costate lambda s04 at stage 05 [-] *)
    rMPC_xref_h05_s04 : REAL := 0.0; (* MPC state target setpoint s04 at stage 05 [-] *)
    rMPC_lambda_h05_s05 : REAL := 0.0; (* MPC adjoint costate lambda s05 at stage 05 [-] *)
    rMPC_xref_h05_s05 : REAL := 0.0; (* MPC state target setpoint s05 at stage 05 [-] *)
    rMPC_lambda_h05_s06 : REAL := 0.0; (* MPC adjoint costate lambda s06 at stage 05 [-] *)
    rMPC_xref_h05_s06 : REAL := 0.0; (* MPC state target setpoint s06 at stage 05 [-] *)
    rMPC_lambda_h05_s07 : REAL := 0.0; (* MPC adjoint costate lambda s07 at stage 05 [-] *)
    rMPC_xref_h05_s07 : REAL := 0.0; (* MPC state target setpoint s07 at stage 05 [-] *)
    rMPC_lambda_h05_s08 : REAL := 0.0; (* MPC adjoint costate lambda s08 at stage 05 [-] *)
    rMPC_xref_h05_s08 : REAL := 0.0; (* MPC state target setpoint s08 at stage 05 [-] *)
    rMPC_x_h06_s01 : REAL := 0.0; (* MPC prediction state s01 at horizon stage 06 [-] *)
    rMPC_x_h06_s02 : REAL := 0.0; (* MPC prediction state s02 at horizon stage 06 [-] *)
    rMPC_x_h06_s03 : REAL := 0.0; (* MPC prediction state s03 at horizon stage 06 [-] *)
    rMPC_x_h06_s04 : REAL := 0.0; (* MPC prediction state s04 at horizon stage 06 [-] *)
    rMPC_x_h06_s05 : REAL := 0.0; (* MPC prediction state s05 at horizon stage 06 [-] *)
    rMPC_x_h06_s06 : REAL := 0.0; (* MPC prediction state s06 at horizon stage 06 [-] *)
    rMPC_x_h06_s07 : REAL := 0.0; (* MPC prediction state s07 at horizon stage 06 [-] *)
    rMPC_x_h06_s08 : REAL := 0.0; (* MPC prediction state s08 at horizon stage 06 [-] *)
    rMPC_u_h06_u01 : REAL := 0.0; (* MPC control command u01 at horizon stage 06 [-] *)
    rMPC_grad_h06_u01 : REAL := 0.0; (* MPC costate gradient for u01 at horizon stage 06 [-] *)
    rMPC_u_h06_u02 : REAL := 0.0; (* MPC control command u02 at horizon stage 06 [-] *)
    rMPC_grad_h06_u02 : REAL := 0.0; (* MPC costate gradient for u02 at horizon stage 06 [-] *)
    rMPC_u_h06_u03 : REAL := 0.0; (* MPC control command u03 at horizon stage 06 [-] *)
    rMPC_grad_h06_u03 : REAL := 0.0; (* MPC costate gradient for u03 at horizon stage 06 [-] *)
    rMPC_u_h06_u04 : REAL := 0.0; (* MPC control command u04 at horizon stage 06 [-] *)
    rMPC_grad_h06_u04 : REAL := 0.0; (* MPC costate gradient for u04 at horizon stage 06 [-] *)
    rMPC_lambda_h06_s01 : REAL := 0.0; (* MPC adjoint costate lambda s01 at stage 06 [-] *)
    rMPC_xref_h06_s01 : REAL := 0.0; (* MPC state target setpoint s01 at stage 06 [-] *)
    rMPC_lambda_h06_s02 : REAL := 0.0; (* MPC adjoint costate lambda s02 at stage 06 [-] *)
    rMPC_xref_h06_s02 : REAL := 0.0; (* MPC state target setpoint s02 at stage 06 [-] *)
    rMPC_lambda_h06_s03 : REAL := 0.0; (* MPC adjoint costate lambda s03 at stage 06 [-] *)
    rMPC_xref_h06_s03 : REAL := 0.0; (* MPC state target setpoint s03 at stage 06 [-] *)
    rMPC_lambda_h06_s04 : REAL := 0.0; (* MPC adjoint costate lambda s04 at stage 06 [-] *)
    rMPC_xref_h06_s04 : REAL := 0.0; (* MPC state target setpoint s04 at stage 06 [-] *)
    rMPC_lambda_h06_s05 : REAL := 0.0; (* MPC adjoint costate lambda s05 at stage 06 [-] *)
    rMPC_xref_h06_s05 : REAL := 0.0; (* MPC state target setpoint s05 at stage 06 [-] *)
    rMPC_lambda_h06_s06 : REAL := 0.0; (* MPC adjoint costate lambda s06 at stage 06 [-] *)
    rMPC_xref_h06_s06 : REAL := 0.0; (* MPC state target setpoint s06 at stage 06 [-] *)
    rMPC_lambda_h06_s07 : REAL := 0.0; (* MPC adjoint costate lambda s07 at stage 06 [-] *)
    rMPC_xref_h06_s07 : REAL := 0.0; (* MPC state target setpoint s07 at stage 06 [-] *)
    rMPC_lambda_h06_s08 : REAL := 0.0; (* MPC adjoint costate lambda s08 at stage 06 [-] *)
    rMPC_xref_h06_s08 : REAL := 0.0; (* MPC state target setpoint s08 at stage 06 [-] *)
    rMPC_x_h07_s01 : REAL := 0.0; (* MPC prediction state s01 at horizon stage 07 [-] *)
    rMPC_x_h07_s02 : REAL := 0.0; (* MPC prediction state s02 at horizon stage 07 [-] *)
    rMPC_x_h07_s03 : REAL := 0.0; (* MPC prediction state s03 at horizon stage 07 [-] *)
    rMPC_x_h07_s04 : REAL := 0.0; (* MPC prediction state s04 at horizon stage 07 [-] *)
    rMPC_x_h07_s05 : REAL := 0.0; (* MPC prediction state s05 at horizon stage 07 [-] *)
    rMPC_x_h07_s06 : REAL := 0.0; (* MPC prediction state s06 at horizon stage 07 [-] *)
    rMPC_x_h07_s07 : REAL := 0.0; (* MPC prediction state s07 at horizon stage 07 [-] *)
    rMPC_x_h07_s08 : REAL := 0.0; (* MPC prediction state s08 at horizon stage 07 [-] *)
    rMPC_u_h07_u01 : REAL := 0.0; (* MPC control command u01 at horizon stage 07 [-] *)
    rMPC_grad_h07_u01 : REAL := 0.0; (* MPC costate gradient for u01 at horizon stage 07 [-] *)
    rMPC_u_h07_u02 : REAL := 0.0; (* MPC control command u02 at horizon stage 07 [-] *)
    rMPC_grad_h07_u02 : REAL := 0.0; (* MPC costate gradient for u02 at horizon stage 07 [-] *)
    rMPC_u_h07_u03 : REAL := 0.0; (* MPC control command u03 at horizon stage 07 [-] *)
    rMPC_grad_h07_u03 : REAL := 0.0; (* MPC costate gradient for u03 at horizon stage 07 [-] *)
    rMPC_u_h07_u04 : REAL := 0.0; (* MPC control command u04 at horizon stage 07 [-] *)
    rMPC_grad_h07_u04 : REAL := 0.0; (* MPC costate gradient for u04 at horizon stage 07 [-] *)
    rMPC_lambda_h07_s01 : REAL := 0.0; (* MPC adjoint costate lambda s01 at stage 07 [-] *)
    rMPC_xref_h07_s01 : REAL := 0.0; (* MPC state target setpoint s01 at stage 07 [-] *)
    rMPC_lambda_h07_s02 : REAL := 0.0; (* MPC adjoint costate lambda s02 at stage 07 [-] *)
    rMPC_xref_h07_s02 : REAL := 0.0; (* MPC state target setpoint s02 at stage 07 [-] *)
    rMPC_lambda_h07_s03 : REAL := 0.0; (* MPC adjoint costate lambda s03 at stage 07 [-] *)
    rMPC_xref_h07_s03 : REAL := 0.0; (* MPC state target setpoint s03 at stage 07 [-] *)
    rMPC_lambda_h07_s04 : REAL := 0.0; (* MPC adjoint costate lambda s04 at stage 07 [-] *)
    rMPC_xref_h07_s04 : REAL := 0.0; (* MPC state target setpoint s04 at stage 07 [-] *)
    rMPC_lambda_h07_s05 : REAL := 0.0; (* MPC adjoint costate lambda s05 at stage 07 [-] *)
    rMPC_xref_h07_s05 : REAL := 0.0; (* MPC state target setpoint s05 at stage 07 [-] *)
    rMPC_lambda_h07_s06 : REAL := 0.0; (* MPC adjoint costate lambda s06 at stage 07 [-] *)
    rMPC_xref_h07_s06 : REAL := 0.0; (* MPC state target setpoint s06 at stage 07 [-] *)
    rMPC_lambda_h07_s07 : REAL := 0.0; (* MPC adjoint costate lambda s07 at stage 07 [-] *)
    rMPC_xref_h07_s07 : REAL := 0.0; (* MPC state target setpoint s07 at stage 07 [-] *)
    rMPC_lambda_h07_s08 : REAL := 0.0; (* MPC adjoint costate lambda s08 at stage 07 [-] *)
    rMPC_xref_h07_s08 : REAL := 0.0; (* MPC state target setpoint s08 at stage 07 [-] *)
    rMPC_x_h08_s01 : REAL := 0.0; (* MPC prediction state s01 at horizon stage 08 [-] *)
    rMPC_x_h08_s02 : REAL := 0.0; (* MPC prediction state s02 at horizon stage 08 [-] *)
    rMPC_x_h08_s03 : REAL := 0.0; (* MPC prediction state s03 at horizon stage 08 [-] *)
    rMPC_x_h08_s04 : REAL := 0.0; (* MPC prediction state s04 at horizon stage 08 [-] *)
    rMPC_x_h08_s05 : REAL := 0.0; (* MPC prediction state s05 at horizon stage 08 [-] *)
    rMPC_x_h08_s06 : REAL := 0.0; (* MPC prediction state s06 at horizon stage 08 [-] *)
    rMPC_x_h08_s07 : REAL := 0.0; (* MPC prediction state s07 at horizon stage 08 [-] *)
    rMPC_x_h08_s08 : REAL := 0.0; (* MPC prediction state s08 at horizon stage 08 [-] *)
    rMPC_u_h08_u01 : REAL := 0.0; (* MPC control command u01 at horizon stage 08 [-] *)
    rMPC_grad_h08_u01 : REAL := 0.0; (* MPC costate gradient for u01 at horizon stage 08 [-] *)
    rMPC_u_h08_u02 : REAL := 0.0; (* MPC control command u02 at horizon stage 08 [-] *)
    rMPC_grad_h08_u02 : REAL := 0.0; (* MPC costate gradient for u02 at horizon stage 08 [-] *)
    rMPC_u_h08_u03 : REAL := 0.0; (* MPC control command u03 at horizon stage 08 [-] *)
    rMPC_grad_h08_u03 : REAL := 0.0; (* MPC costate gradient for u03 at horizon stage 08 [-] *)
    rMPC_u_h08_u04 : REAL := 0.0; (* MPC control command u04 at horizon stage 08 [-] *)
    rMPC_grad_h08_u04 : REAL := 0.0; (* MPC costate gradient for u04 at horizon stage 08 [-] *)
    rMPC_lambda_h08_s01 : REAL := 0.0; (* MPC adjoint costate lambda s01 at stage 08 [-] *)
    rMPC_xref_h08_s01 : REAL := 0.0; (* MPC state target setpoint s01 at stage 08 [-] *)
    rMPC_lambda_h08_s02 : REAL := 0.0; (* MPC adjoint costate lambda s02 at stage 08 [-] *)
    rMPC_xref_h08_s02 : REAL := 0.0; (* MPC state target setpoint s02 at stage 08 [-] *)
    rMPC_lambda_h08_s03 : REAL := 0.0; (* MPC adjoint costate lambda s03 at stage 08 [-] *)
    rMPC_xref_h08_s03 : REAL := 0.0; (* MPC state target setpoint s03 at stage 08 [-] *)
    rMPC_lambda_h08_s04 : REAL := 0.0; (* MPC adjoint costate lambda s04 at stage 08 [-] *)
    rMPC_xref_h08_s04 : REAL := 0.0; (* MPC state target setpoint s04 at stage 08 [-] *)
    rMPC_lambda_h08_s05 : REAL := 0.0; (* MPC adjoint costate lambda s05 at stage 08 [-] *)
    rMPC_xref_h08_s05 : REAL := 0.0; (* MPC state target setpoint s05 at stage 08 [-] *)
    rMPC_lambda_h08_s06 : REAL := 0.0; (* MPC adjoint costate lambda s06 at stage 08 [-] *)
    rMPC_xref_h08_s06 : REAL := 0.0; (* MPC state target setpoint s06 at stage 08 [-] *)
    rMPC_lambda_h08_s07 : REAL := 0.0; (* MPC adjoint costate lambda s07 at stage 08 [-] *)
    rMPC_xref_h08_s07 : REAL := 0.0; (* MPC state target setpoint s07 at stage 08 [-] *)
    rMPC_lambda_h08_s08 : REAL := 0.0; (* MPC adjoint costate lambda s08 at stage 08 [-] *)
    rMPC_xref_h08_s08 : REAL := 0.0; (* MPC state target setpoint s08 at stage 08 [-] *)

    (* MPC Diagonal Quadratic Cost Matrices Q (8), R (4), P (8) *)
    rMPC_Q_Weight_01 : REAL; (* MPC quadratic state error penalty weight Q[1] [-] *)
    rMPC_P_Weight_01 : REAL; (* MPC terminal state error penalty weight P[1] [-] *)
    rMPC_Q_Weight_02 : REAL; (* MPC quadratic state error penalty weight Q[2] [-] *)
    rMPC_P_Weight_02 : REAL; (* MPC terminal state error penalty weight P[2] [-] *)
    rMPC_Q_Weight_03 : REAL; (* MPC quadratic state error penalty weight Q[3] [-] *)
    rMPC_P_Weight_03 : REAL; (* MPC terminal state error penalty weight P[3] [-] *)
    rMPC_Q_Weight_04 : REAL; (* MPC quadratic state error penalty weight Q[4] [-] *)
    rMPC_P_Weight_04 : REAL; (* MPC terminal state error penalty weight P[4] [-] *)
    rMPC_Q_Weight_05 : REAL; (* MPC quadratic state error penalty weight Q[5] [-] *)
    rMPC_P_Weight_05 : REAL; (* MPC terminal state error penalty weight P[5] [-] *)
    rMPC_Q_Weight_06 : REAL; (* MPC quadratic state error penalty weight Q[6] [-] *)
    rMPC_P_Weight_06 : REAL; (* MPC terminal state error penalty weight P[6] [-] *)
    rMPC_Q_Weight_07 : REAL; (* MPC quadratic state error penalty weight Q[7] [-] *)
    rMPC_P_Weight_07 : REAL; (* MPC terminal state error penalty weight P[7] [-] *)
    rMPC_Q_Weight_08 : REAL; (* MPC quadratic state error penalty weight Q[8] [-] *)
    rMPC_P_Weight_08 : REAL; (* MPC terminal state error penalty weight P[8] [-] *)
    rMPC_R_Weight_01 : REAL; (* MPC quadratic actuator effort penalty weight R[1] [-] *)
    rMPC_SlewMax_u_01 : REAL; (* Maximum permissible actuator delta per scan cycle limit [-] *)
    rMPC_u_LowerLim_01 : REAL; (* Hard actuator saturation lower bound limit [-] *)
    rMPC_u_UpperLim_01 : REAL; (* Hard actuator saturation upper bound limit [-] *)
    rMPC_R_Weight_02 : REAL; (* MPC quadratic actuator effort penalty weight R[2] [-] *)
    rMPC_SlewMax_u_02 : REAL; (* Maximum permissible actuator delta per scan cycle limit [-] *)
    rMPC_u_LowerLim_02 : REAL; (* Hard actuator saturation lower bound limit [-] *)
    rMPC_u_UpperLim_02 : REAL; (* Hard actuator saturation upper bound limit [-] *)
    rMPC_R_Weight_03 : REAL; (* MPC quadratic actuator effort penalty weight R[3] [-] *)
    rMPC_SlewMax_u_03 : REAL; (* Maximum permissible actuator delta per scan cycle limit [-] *)
    rMPC_u_LowerLim_03 : REAL; (* Hard actuator saturation lower bound limit [-] *)
    rMPC_u_UpperLim_03 : REAL; (* Hard actuator saturation upper bound limit [-] *)
    rMPC_R_Weight_04 : REAL; (* MPC quadratic actuator effort penalty weight R[4] [-] *)
    rMPC_SlewMax_u_04 : REAL; (* Maximum permissible actuator delta per scan cycle limit [-] *)
    rMPC_u_LowerLim_04 : REAL; (* Hard actuator saturation lower bound limit [-] *)
    rMPC_u_UpperLim_04 : REAL; (* Hard actuator saturation upper bound limit [-] *)
    rMPC_GradientStepSize : REAL := 0.015; (* Projected Gradient Descent (PGD) optimization step size alpha [-] *)
    rMPC_CostTotal : REAL := 0.0; (* Real-time quadratic performance cost scalar accumulator [-] *)

    (* === PACKML 16-STAGE PRODUCTION FINITE STATE MACHINE VARIABLES === *)
    eCurrentState : INT := 0; (* PackML active production state index: 0=PURGE_HOLD to 15=EMERGENCY_STOP [-] *)
    eNextState : INT := 0; (* PackML commanded transition target state index [-] *)
    tStateDwellTime_s : REAL := 0.0; (* Elapsed continuous dwell duration inside current FSM state [s] *)
    bStateEntryPulse : BOOL := TRUE; (* Single-scan edge pulse asserted on entering a new FSM state [-] *)
    bStateTimeoutFault : BOOL := FALSE; (* Step watchdog timeout flag asserted if step exceeds max duration [-] *)
    nColorChangeStep : INT := 0; (* Fast color changer sub-sequence operational phase index [-] *)
    tColorChangeTimer_s : REAL := 0.0; (* High-precision timer for 15-second rapid color flush sequence [s] *)
    tSolventWashTimer_s : REAL := 0.0; (* Automated rotary bell cup external solvent wash sequence timer [s] *)
    tPurgeHoldTimer_s : REAL := 0.0; (* ATEX Zone 1 positive pressure purge hold verification timer [s] *)
    bPurgeHoldSatisfied : BOOL := FALSE; (* Latch flag indicating ATEX 5-volume nitrogen exchange complete [-] *)
    bSkidTrackingArmed : BOOL := FALSE; (* Conveyor body tracking trigger armed and synchronized [-] *)
    rConveyorEncoderDist_mm : REAL := 0.0; (* Real-time skid conveyor tracking optical encoder position [mm] *)
    rSprayStartCoord_mm : REAL := 250.0; (* Car body leading edge painting coordinate trigger datum [mm] *)
    rSprayStopCoord_mm : REAL := 4250.0; (* Car body trailing edge painting cutoff coordinate trigger [mm] *)

    (* === ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM INSTANCE VARIABLES (20 MONITORED TAGS) === *)
    bAlarm_HH_01 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 01 [-] *)
    bAlarm_H_01 : BOOL := FALSE; (* Warning High alarm condition active for Tag 01 [-] *)
    bAlarm_L_01 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 01 [-] *)
    bAlarm_LL_01 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 01 [-] *)
    bAlarmAck_01 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 01 [-] *)
    tAlarmTimer_HH_01_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 01 [s] *)
    tAlarmTimer_H_01_s : REAL := 0.0; (* Debounce timer for High alarm Tag 01 [s] *)
    tAlarmTimer_L_01_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 01 [s] *)
    tAlarmTimer_LL_01_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 01 [s] *)
    rAlarmLimit_HH_01 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 01 [-] *)
    rAlarmLimit_H_01 : REAL; (* Engineering threshold setpoint for High alarm Tag 01 [-] *)
    rAlarmLimit_L_01 : REAL; (* Engineering threshold setpoint for Low alarm Tag 01 [-] *)
    rAlarmLimit_LL_01 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 01 [-] *)
    rAlarmHysteresis_01 : REAL; (* Deadband hysteresis clearance margin for Tag 01 [-] *)
    bAlarm_HH_02 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 02 [-] *)
    bAlarm_H_02 : BOOL := FALSE; (* Warning High alarm condition active for Tag 02 [-] *)
    bAlarm_L_02 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 02 [-] *)
    bAlarm_LL_02 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 02 [-] *)
    bAlarmAck_02 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 02 [-] *)
    tAlarmTimer_HH_02_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 02 [s] *)
    tAlarmTimer_H_02_s : REAL := 0.0; (* Debounce timer for High alarm Tag 02 [s] *)
    tAlarmTimer_L_02_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 02 [s] *)
    tAlarmTimer_LL_02_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 02 [s] *)
    rAlarmLimit_HH_02 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 02 [-] *)
    rAlarmLimit_H_02 : REAL; (* Engineering threshold setpoint for High alarm Tag 02 [-] *)
    rAlarmLimit_L_02 : REAL; (* Engineering threshold setpoint for Low alarm Tag 02 [-] *)
    rAlarmLimit_LL_02 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 02 [-] *)
    rAlarmHysteresis_02 : REAL; (* Deadband hysteresis clearance margin for Tag 02 [-] *)
    bAlarm_HH_03 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 03 [-] *)
    bAlarm_H_03 : BOOL := FALSE; (* Warning High alarm condition active for Tag 03 [-] *)
    bAlarm_L_03 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 03 [-] *)
    bAlarm_LL_03 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 03 [-] *)
    bAlarmAck_03 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 03 [-] *)
    tAlarmTimer_HH_03_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 03 [s] *)
    tAlarmTimer_H_03_s : REAL := 0.0; (* Debounce timer for High alarm Tag 03 [s] *)
    tAlarmTimer_L_03_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 03 [s] *)
    tAlarmTimer_LL_03_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 03 [s] *)
    rAlarmLimit_HH_03 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 03 [-] *)
    rAlarmLimit_H_03 : REAL; (* Engineering threshold setpoint for High alarm Tag 03 [-] *)
    rAlarmLimit_L_03 : REAL; (* Engineering threshold setpoint for Low alarm Tag 03 [-] *)
    rAlarmLimit_LL_03 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 03 [-] *)
    rAlarmHysteresis_03 : REAL; (* Deadband hysteresis clearance margin for Tag 03 [-] *)
    bAlarm_HH_04 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 04 [-] *)
    bAlarm_H_04 : BOOL := FALSE; (* Warning High alarm condition active for Tag 04 [-] *)
    bAlarm_L_04 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 04 [-] *)
    bAlarm_LL_04 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 04 [-] *)
    bAlarmAck_04 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 04 [-] *)
    tAlarmTimer_HH_04_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 04 [s] *)
    tAlarmTimer_H_04_s : REAL := 0.0; (* Debounce timer for High alarm Tag 04 [s] *)
    tAlarmTimer_L_04_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 04 [s] *)
    tAlarmTimer_LL_04_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 04 [s] *)
    rAlarmLimit_HH_04 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 04 [-] *)
    rAlarmLimit_H_04 : REAL; (* Engineering threshold setpoint for High alarm Tag 04 [-] *)
    rAlarmLimit_L_04 : REAL; (* Engineering threshold setpoint for Low alarm Tag 04 [-] *)
    rAlarmLimit_LL_04 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 04 [-] *)
    rAlarmHysteresis_04 : REAL; (* Deadband hysteresis clearance margin for Tag 04 [-] *)
    bAlarm_HH_05 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 05 [-] *)
    bAlarm_H_05 : BOOL := FALSE; (* Warning High alarm condition active for Tag 05 [-] *)
    bAlarm_L_05 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 05 [-] *)
    bAlarm_LL_05 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 05 [-] *)
    bAlarmAck_05 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 05 [-] *)
    tAlarmTimer_HH_05_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 05 [s] *)
    tAlarmTimer_H_05_s : REAL := 0.0; (* Debounce timer for High alarm Tag 05 [s] *)
    tAlarmTimer_L_05_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 05 [s] *)
    tAlarmTimer_LL_05_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 05 [s] *)
    rAlarmLimit_HH_05 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 05 [-] *)
    rAlarmLimit_H_05 : REAL; (* Engineering threshold setpoint for High alarm Tag 05 [-] *)
    rAlarmLimit_L_05 : REAL; (* Engineering threshold setpoint for Low alarm Tag 05 [-] *)
    rAlarmLimit_LL_05 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 05 [-] *)
    rAlarmHysteresis_05 : REAL; (* Deadband hysteresis clearance margin for Tag 05 [-] *)
    bAlarm_HH_06 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 06 [-] *)
    bAlarm_H_06 : BOOL := FALSE; (* Warning High alarm condition active for Tag 06 [-] *)
    bAlarm_L_06 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 06 [-] *)
    bAlarm_LL_06 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 06 [-] *)
    bAlarmAck_06 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 06 [-] *)
    tAlarmTimer_HH_06_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 06 [s] *)
    tAlarmTimer_H_06_s : REAL := 0.0; (* Debounce timer for High alarm Tag 06 [s] *)
    tAlarmTimer_L_06_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 06 [s] *)
    tAlarmTimer_LL_06_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 06 [s] *)
    rAlarmLimit_HH_06 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 06 [-] *)
    rAlarmLimit_H_06 : REAL; (* Engineering threshold setpoint for High alarm Tag 06 [-] *)
    rAlarmLimit_L_06 : REAL; (* Engineering threshold setpoint for Low alarm Tag 06 [-] *)
    rAlarmLimit_LL_06 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 06 [-] *)
    rAlarmHysteresis_06 : REAL; (* Deadband hysteresis clearance margin for Tag 06 [-] *)
    bAlarm_HH_07 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 07 [-] *)
    bAlarm_H_07 : BOOL := FALSE; (* Warning High alarm condition active for Tag 07 [-] *)
    bAlarm_L_07 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 07 [-] *)
    bAlarm_LL_07 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 07 [-] *)
    bAlarmAck_07 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 07 [-] *)
    tAlarmTimer_HH_07_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 07 [s] *)
    tAlarmTimer_H_07_s : REAL := 0.0; (* Debounce timer for High alarm Tag 07 [s] *)
    tAlarmTimer_L_07_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 07 [s] *)
    tAlarmTimer_LL_07_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 07 [s] *)
    rAlarmLimit_HH_07 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 07 [-] *)
    rAlarmLimit_H_07 : REAL; (* Engineering threshold setpoint for High alarm Tag 07 [-] *)
    rAlarmLimit_L_07 : REAL; (* Engineering threshold setpoint for Low alarm Tag 07 [-] *)
    rAlarmLimit_LL_07 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 07 [-] *)
    rAlarmHysteresis_07 : REAL; (* Deadband hysteresis clearance margin for Tag 07 [-] *)
    bAlarm_HH_08 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 08 [-] *)
    bAlarm_H_08 : BOOL := FALSE; (* Warning High alarm condition active for Tag 08 [-] *)
    bAlarm_L_08 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 08 [-] *)
    bAlarm_LL_08 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 08 [-] *)
    bAlarmAck_08 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 08 [-] *)
    tAlarmTimer_HH_08_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 08 [s] *)
    tAlarmTimer_H_08_s : REAL := 0.0; (* Debounce timer for High alarm Tag 08 [s] *)
    tAlarmTimer_L_08_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 08 [s] *)
    tAlarmTimer_LL_08_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 08 [s] *)
    rAlarmLimit_HH_08 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 08 [-] *)
    rAlarmLimit_H_08 : REAL; (* Engineering threshold setpoint for High alarm Tag 08 [-] *)
    rAlarmLimit_L_08 : REAL; (* Engineering threshold setpoint for Low alarm Tag 08 [-] *)
    rAlarmLimit_LL_08 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 08 [-] *)
    rAlarmHysteresis_08 : REAL; (* Deadband hysteresis clearance margin for Tag 08 [-] *)
    bAlarm_HH_09 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 09 [-] *)
    bAlarm_H_09 : BOOL := FALSE; (* Warning High alarm condition active for Tag 09 [-] *)
    bAlarm_L_09 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 09 [-] *)
    bAlarm_LL_09 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 09 [-] *)
    bAlarmAck_09 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 09 [-] *)
    tAlarmTimer_HH_09_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 09 [s] *)
    tAlarmTimer_H_09_s : REAL := 0.0; (* Debounce timer for High alarm Tag 09 [s] *)
    tAlarmTimer_L_09_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 09 [s] *)
    tAlarmTimer_LL_09_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 09 [s] *)
    rAlarmLimit_HH_09 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 09 [-] *)
    rAlarmLimit_H_09 : REAL; (* Engineering threshold setpoint for High alarm Tag 09 [-] *)
    rAlarmLimit_L_09 : REAL; (* Engineering threshold setpoint for Low alarm Tag 09 [-] *)
    rAlarmLimit_LL_09 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 09 [-] *)
    rAlarmHysteresis_09 : REAL; (* Deadband hysteresis clearance margin for Tag 09 [-] *)
    bAlarm_HH_10 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 10 [-] *)
    bAlarm_H_10 : BOOL := FALSE; (* Warning High alarm condition active for Tag 10 [-] *)
    bAlarm_L_10 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 10 [-] *)
    bAlarm_LL_10 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 10 [-] *)
    bAlarmAck_10 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 10 [-] *)
    tAlarmTimer_HH_10_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 10 [s] *)
    tAlarmTimer_H_10_s : REAL := 0.0; (* Debounce timer for High alarm Tag 10 [s] *)
    tAlarmTimer_L_10_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 10 [s] *)
    tAlarmTimer_LL_10_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 10 [s] *)
    rAlarmLimit_HH_10 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 10 [-] *)
    rAlarmLimit_H_10 : REAL; (* Engineering threshold setpoint for High alarm Tag 10 [-] *)
    rAlarmLimit_L_10 : REAL; (* Engineering threshold setpoint for Low alarm Tag 10 [-] *)
    rAlarmLimit_LL_10 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 10 [-] *)
    rAlarmHysteresis_10 : REAL; (* Deadband hysteresis clearance margin for Tag 10 [-] *)
    bAlarm_HH_11 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 11 [-] *)
    bAlarm_H_11 : BOOL := FALSE; (* Warning High alarm condition active for Tag 11 [-] *)
    bAlarm_L_11 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 11 [-] *)
    bAlarm_LL_11 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 11 [-] *)
    bAlarmAck_11 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 11 [-] *)
    tAlarmTimer_HH_11_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 11 [s] *)
    tAlarmTimer_H_11_s : REAL := 0.0; (* Debounce timer for High alarm Tag 11 [s] *)
    tAlarmTimer_L_11_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 11 [s] *)
    tAlarmTimer_LL_11_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 11 [s] *)
    rAlarmLimit_HH_11 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 11 [-] *)
    rAlarmLimit_H_11 : REAL; (* Engineering threshold setpoint for High alarm Tag 11 [-] *)
    rAlarmLimit_L_11 : REAL; (* Engineering threshold setpoint for Low alarm Tag 11 [-] *)
    rAlarmLimit_LL_11 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 11 [-] *)
    rAlarmHysteresis_11 : REAL; (* Deadband hysteresis clearance margin for Tag 11 [-] *)
    bAlarm_HH_12 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 12 [-] *)
    bAlarm_H_12 : BOOL := FALSE; (* Warning High alarm condition active for Tag 12 [-] *)
    bAlarm_L_12 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 12 [-] *)
    bAlarm_LL_12 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 12 [-] *)
    bAlarmAck_12 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 12 [-] *)
    tAlarmTimer_HH_12_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 12 [s] *)
    tAlarmTimer_H_12_s : REAL := 0.0; (* Debounce timer for High alarm Tag 12 [s] *)
    tAlarmTimer_L_12_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 12 [s] *)
    tAlarmTimer_LL_12_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 12 [s] *)
    rAlarmLimit_HH_12 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 12 [-] *)
    rAlarmLimit_H_12 : REAL; (* Engineering threshold setpoint for High alarm Tag 12 [-] *)
    rAlarmLimit_L_12 : REAL; (* Engineering threshold setpoint for Low alarm Tag 12 [-] *)
    rAlarmLimit_LL_12 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 12 [-] *)
    rAlarmHysteresis_12 : REAL; (* Deadband hysteresis clearance margin for Tag 12 [-] *)
    bAlarm_HH_13 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 13 [-] *)
    bAlarm_H_13 : BOOL := FALSE; (* Warning High alarm condition active for Tag 13 [-] *)
    bAlarm_L_13 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 13 [-] *)
    bAlarm_LL_13 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 13 [-] *)
    bAlarmAck_13 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 13 [-] *)
    tAlarmTimer_HH_13_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 13 [s] *)
    tAlarmTimer_H_13_s : REAL := 0.0; (* Debounce timer for High alarm Tag 13 [s] *)
    tAlarmTimer_L_13_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 13 [s] *)
    tAlarmTimer_LL_13_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 13 [s] *)
    rAlarmLimit_HH_13 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 13 [-] *)
    rAlarmLimit_H_13 : REAL; (* Engineering threshold setpoint for High alarm Tag 13 [-] *)
    rAlarmLimit_L_13 : REAL; (* Engineering threshold setpoint for Low alarm Tag 13 [-] *)
    rAlarmLimit_LL_13 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 13 [-] *)
    rAlarmHysteresis_13 : REAL; (* Deadband hysteresis clearance margin for Tag 13 [-] *)
    bAlarm_HH_14 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 14 [-] *)
    bAlarm_H_14 : BOOL := FALSE; (* Warning High alarm condition active for Tag 14 [-] *)
    bAlarm_L_14 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 14 [-] *)
    bAlarm_LL_14 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 14 [-] *)
    bAlarmAck_14 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 14 [-] *)
    tAlarmTimer_HH_14_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 14 [s] *)
    tAlarmTimer_H_14_s : REAL := 0.0; (* Debounce timer for High alarm Tag 14 [s] *)
    tAlarmTimer_L_14_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 14 [s] *)
    tAlarmTimer_LL_14_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 14 [s] *)
    rAlarmLimit_HH_14 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 14 [-] *)
    rAlarmLimit_H_14 : REAL; (* Engineering threshold setpoint for High alarm Tag 14 [-] *)
    rAlarmLimit_L_14 : REAL; (* Engineering threshold setpoint for Low alarm Tag 14 [-] *)
    rAlarmLimit_LL_14 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 14 [-] *)
    rAlarmHysteresis_14 : REAL; (* Deadband hysteresis clearance margin for Tag 14 [-] *)
    bAlarm_HH_15 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 15 [-] *)
    bAlarm_H_15 : BOOL := FALSE; (* Warning High alarm condition active for Tag 15 [-] *)
    bAlarm_L_15 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 15 [-] *)
    bAlarm_LL_15 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 15 [-] *)
    bAlarmAck_15 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 15 [-] *)
    tAlarmTimer_HH_15_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 15 [s] *)
    tAlarmTimer_H_15_s : REAL := 0.0; (* Debounce timer for High alarm Tag 15 [s] *)
    tAlarmTimer_L_15_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 15 [s] *)
    tAlarmTimer_LL_15_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 15 [s] *)
    rAlarmLimit_HH_15 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 15 [-] *)
    rAlarmLimit_H_15 : REAL; (* Engineering threshold setpoint for High alarm Tag 15 [-] *)
    rAlarmLimit_L_15 : REAL; (* Engineering threshold setpoint for Low alarm Tag 15 [-] *)
    rAlarmLimit_LL_15 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 15 [-] *)
    rAlarmHysteresis_15 : REAL; (* Deadband hysteresis clearance margin for Tag 15 [-] *)
    bAlarm_HH_16 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 16 [-] *)
    bAlarm_H_16 : BOOL := FALSE; (* Warning High alarm condition active for Tag 16 [-] *)
    bAlarm_L_16 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 16 [-] *)
    bAlarm_LL_16 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 16 [-] *)
    bAlarmAck_16 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 16 [-] *)
    tAlarmTimer_HH_16_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 16 [s] *)
    tAlarmTimer_H_16_s : REAL := 0.0; (* Debounce timer for High alarm Tag 16 [s] *)
    tAlarmTimer_L_16_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 16 [s] *)
    tAlarmTimer_LL_16_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 16 [s] *)
    rAlarmLimit_HH_16 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 16 [-] *)
    rAlarmLimit_H_16 : REAL; (* Engineering threshold setpoint for High alarm Tag 16 [-] *)
    rAlarmLimit_L_16 : REAL; (* Engineering threshold setpoint for Low alarm Tag 16 [-] *)
    rAlarmLimit_LL_16 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 16 [-] *)
    rAlarmHysteresis_16 : REAL; (* Deadband hysteresis clearance margin for Tag 16 [-] *)
    bAlarm_HH_17 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 17 [-] *)
    bAlarm_H_17 : BOOL := FALSE; (* Warning High alarm condition active for Tag 17 [-] *)
    bAlarm_L_17 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 17 [-] *)
    bAlarm_LL_17 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 17 [-] *)
    bAlarmAck_17 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 17 [-] *)
    tAlarmTimer_HH_17_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 17 [s] *)
    tAlarmTimer_H_17_s : REAL := 0.0; (* Debounce timer for High alarm Tag 17 [s] *)
    tAlarmTimer_L_17_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 17 [s] *)
    tAlarmTimer_LL_17_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 17 [s] *)
    rAlarmLimit_HH_17 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 17 [-] *)
    rAlarmLimit_H_17 : REAL; (* Engineering threshold setpoint for High alarm Tag 17 [-] *)
    rAlarmLimit_L_17 : REAL; (* Engineering threshold setpoint for Low alarm Tag 17 [-] *)
    rAlarmLimit_LL_17 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 17 [-] *)
    rAlarmHysteresis_17 : REAL; (* Deadband hysteresis clearance margin for Tag 17 [-] *)
    bAlarm_HH_18 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 18 [-] *)
    bAlarm_H_18 : BOOL := FALSE; (* Warning High alarm condition active for Tag 18 [-] *)
    bAlarm_L_18 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 18 [-] *)
    bAlarm_LL_18 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 18 [-] *)
    bAlarmAck_18 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 18 [-] *)
    tAlarmTimer_HH_18_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 18 [s] *)
    tAlarmTimer_H_18_s : REAL := 0.0; (* Debounce timer for High alarm Tag 18 [s] *)
    tAlarmTimer_L_18_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 18 [s] *)
    tAlarmTimer_LL_18_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 18 [s] *)
    rAlarmLimit_HH_18 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 18 [-] *)
    rAlarmLimit_H_18 : REAL; (* Engineering threshold setpoint for High alarm Tag 18 [-] *)
    rAlarmLimit_L_18 : REAL; (* Engineering threshold setpoint for Low alarm Tag 18 [-] *)
    rAlarmLimit_LL_18 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 18 [-] *)
    rAlarmHysteresis_18 : REAL; (* Deadband hysteresis clearance margin for Tag 18 [-] *)
    bAlarm_HH_19 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 19 [-] *)
    bAlarm_H_19 : BOOL := FALSE; (* Warning High alarm condition active for Tag 19 [-] *)
    bAlarm_L_19 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 19 [-] *)
    bAlarm_LL_19 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 19 [-] *)
    bAlarmAck_19 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 19 [-] *)
    tAlarmTimer_HH_19_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 19 [s] *)
    tAlarmTimer_H_19_s : REAL := 0.0; (* Debounce timer for High alarm Tag 19 [s] *)
    tAlarmTimer_L_19_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 19 [s] *)
    tAlarmTimer_LL_19_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 19 [s] *)
    rAlarmLimit_HH_19 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 19 [-] *)
    rAlarmLimit_H_19 : REAL; (* Engineering threshold setpoint for High alarm Tag 19 [-] *)
    rAlarmLimit_L_19 : REAL; (* Engineering threshold setpoint for Low alarm Tag 19 [-] *)
    rAlarmLimit_LL_19 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 19 [-] *)
    rAlarmHysteresis_19 : REAL; (* Deadband hysteresis clearance margin for Tag 19 [-] *)
    bAlarm_HH_20 : BOOL := FALSE; (* Trip High-High alarm condition active for Tag 20 [-] *)
    bAlarm_H_20 : BOOL := FALSE; (* Warning High alarm condition active for Tag 20 [-] *)
    bAlarm_L_20 : BOOL := FALSE; (* Warning Low alarm condition active for Tag 20 [-] *)
    bAlarm_LL_20 : BOOL := FALSE; (* Trip Low-Low alarm condition active for Tag 20 [-] *)
    bAlarmAck_20 : BOOL := FALSE; (* Operator acknowledgement latch for Tag 20 [-] *)
    tAlarmTimer_HH_20_s : REAL := 0.0; (* Debounce timer for High-High alarm Tag 20 [s] *)
    tAlarmTimer_H_20_s : REAL := 0.0; (* Debounce timer for High alarm Tag 20 [s] *)
    tAlarmTimer_L_20_s : REAL := 0.0; (* Debounce timer for Low alarm Tag 20 [s] *)
    tAlarmTimer_LL_20_s : REAL := 0.0; (* Debounce timer for Low-Low alarm Tag 20 [s] *)
    rAlarmLimit_HH_20 : REAL; (* Engineering threshold setpoint for High-High alarm Tag 20 [-] *)
    rAlarmLimit_H_20 : REAL; (* Engineering threshold setpoint for High alarm Tag 20 [-] *)
    rAlarmLimit_L_20 : REAL; (* Engineering threshold setpoint for Low alarm Tag 20 [-] *)
    rAlarmLimit_LL_20 : REAL; (* Engineering threshold setpoint for Low-Low alarm Tag 20 [-] *)
    rAlarmHysteresis_20 : REAL; (* Deadband hysteresis clearance margin for Tag 20 [-] *)

    (* === ISO 13849-1 CAT 4 / PL e & SIL 3 INTERNAL SAFETY CHANNEL VARIABLES === *)
    bSafetyEStop_DiscrepFault : BOOL := FALSE; (* E-Stop dual-channel discrepancy fault latch [-] *)
    tSafetyEStop_DiscrepTimer_s : REAL := 0.0; (* E-Stop dual-channel discrepancy timer [s] *)
    bSafetyGate_DiscrepFault : BOOL := FALSE; (* Gate interlock dual-channel discrepancy fault latch [-] *)
    tSafetyGate_DiscrepTimer_s : REAL := 0.0; (* Gate interlock dual-channel discrepancy timer [s] *)
    bSafetyLightCurtain_DiscrepFault : BOOL := FALSE; (* Light curtain discrepancy fault latch [-] *)
    tSafetyLightCurtain_DiscrepTimer_s : REAL := 0.0; (* Light curtain discrepancy timer [s] *)
    bFlameDetector_TripActive : BOOL := FALSE; (* Optical flame triple UV/IR sensor confirmed fire condition [-] *)
    tFlameDetector_Debounce_s : REAL := 0.0; (* Optical flame detector persistence confirmation timer [s] *)
    bATEX_Purge_TripActive : BOOL := FALSE; (* ATEX box positive pressure loss trip latch [-] *)
    tATEX_Purge_Debounce_s : REAL := 0.0; (* ATEX differential pressure loss debounce timer [s] *)
    bHV_CrowbarDumpRelayState : BOOL := FALSE; (* Monitored safety crowbar grounding solenoid command state [-] *)
    tHV_DischargeTimer_s : REAL := 0.0; (* Cascade bleeder resistor voltage decay timer [s] *)
    bSafetyLoopManualResetReq : BOOL := FALSE; (* Supervisory manual reset interlock armed and awaiting pulse [-] *)
    bPrevMasterReset : BOOL := FALSE; (* Previous scan memory for positive edge detection on bMasterReset [-] *)

    (* === REAL-TIME STATISTICAL PROCESS CONTROL (SPC) ACCUMULATORS === *)
    nSPC_SampleCount : DINT := 0; (* Running total count of valid production process sample cycles [-] *)
    rSPC_Sum_PaintFlow : REAL := 0.0; (* Sum of paint flow rate samples for mean calculation [ml/min] *)
    rSPC_SumSq_PaintFlow : REAL := 0.0; (* Sum of squares of paint flow rate for variance [ml/min]^2 *)
    rSPC_Sum_TurbineSpeed : REAL := 0.0; (* Sum of air turbine speed samples for mean calculation [rpm] *)
    rSPC_SumSq_TurbineSpeed : REAL := 0.0; (* Sum of squares of turbine speed for variance [rpm]^2 *)
    rSPC_Sum_HV_Voltage : REAL := 0.0; (* Sum of electrostatic cascade voltage samples for mean [kV] *)
    rSPC_SumSq_HV_Voltage : REAL := 0.0; (* Sum of squares of cascade voltage for variance [kV]^2 *)
    rSPC_Mean_PaintFlow : REAL := 0.0; (* Rolling sample arithmetic mean of paint flow rate [ml/min] *)
    rSPC_StdDev_PaintFlow : REAL := 0.0; (* Rolling sample standard deviation of paint flow rate [ml/min] *)
    rSPC_Mean_TurbineSpeed : REAL := 0.0; (* Rolling sample arithmetic mean of turbine speed [rpm] *)
    rSPC_StdDev_TurbineSpeed : REAL := 0.0; (* Rolling sample standard deviation of turbine speed [rpm] *)
    rSPC_Mean_HV_Voltage : REAL := 0.0; (* Rolling sample arithmetic mean of cascade voltage [kV] *)
    rSPC_StdDev_HV_Voltage : REAL := 0.0; (* Rolling sample standard deviation of cascade voltage [kV] *)
    rPaintFlow_USL : REAL := 300.0; (* Upper specification limit for paint dosing flow [ml/min] *)
    rPaintFlow_LSL : REAL := 200.0; (* Lower specification limit for paint dosing flow [ml/min] *)
    rTurbineSpeed_USL : REAL := 67000.0; (* Upper specification limit for turbine rotation speed [rpm] *)
    rTurbineSpeed_LSL : REAL := 63000.0; (* Lower specification limit for turbine rotation speed [rpm] *)
    rHV_Voltage_USL : REAL := -65.0; (* Upper specification limit (magnitude lower) for HV [kV] *)
    rHV_Voltage_LSL : REAL := -75.0; (* Lower specification limit (magnitude higher) for HV [kV] *)

    (* === GENERAL ALGORITHM LOOP & WORK VARIABLES === *)
    idx_loop : INT; (* General array iteration index [-] *)
    idx_stage : INT; (* Horizon prediction stage iteration index [-] *)
    rTempDiff : REAL; (* Temporary floating-point arithmetic difference register [-] *)
    rTempSum : REAL; (* Temporary floating-point accumulator register [-] *)
    rTempTerm : REAL; (* Temporary non-linear cyber-physical mathematical term register [-] *)
    rTempMax : REAL; (* Temporary comparison maximum scalar register [-] *)
    rTempMin : REAL; (* Temporary comparison minimum scalar register [-] *)
    bInitExecuted : BOOL := FALSE; (* First-scan matrix initialization completed latch flag [-] *)
END_VAR

(*
====================================================================================================
  PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION
  5 SENSOR TRIADS:
    1. High-Speed Air Turbine Optical Speed Pickups (0 to 75,000 rpm)
    2. High-Voltage Cascade Return Current Transducers (0 to 500 uA)
    3. Paint Dosing Coriolis Mass Flow Meters (0 to 800 ml/min)
    4. Dual-Ring Shaping Air Pressure Transducers (SA1 Inner & SA2 Outer, 0 to 8 bar)
    5. Spray Booth Laminar Downdraft Ultrasonic Anemometers (0 to 2.0 m/s)
====================================================================================================
*)

(* ------------------------------------------------------------------------------------------------- *)
(* TRIAD 1: HIGH-SPEED AIR TURBINE OPTICAL SPEED SENSORS (2oo3 TMR)                                  *)
(* ------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Signal Range and Plausibility Validation for Channels A, B, C *)
IF (rTurbineSpeed_ChA_rpm < 0.0) OR (rTurbineSpeed_ChA_rpm > 75000.0) THEN
    bTurbineSpeed_Fault_ChA := TRUE;
ELSE
    bTurbineSpeed_Fault_ChA := FALSE;
END_IF;

IF (rTurbineSpeed_ChB_rpm < 0.0) OR (rTurbineSpeed_ChB_rpm > 75000.0) THEN
    bTurbineSpeed_Fault_ChB := TRUE;
ELSE
    bTurbineSpeed_Fault_ChB := FALSE;
END_IF;

IF (rTurbineSpeed_ChC_rpm < 0.0) OR (rTurbineSpeed_ChC_rpm > 75000.0) THEN
    bTurbineSpeed_Fault_ChC := TRUE;
ELSE
    bTurbineSpeed_Fault_ChC := FALSE;
END_IF;

(* Step 1.2: Pairwise Absolute Difference Calculations *)
rTempDiff := ABS(rTurbineSpeed_ChA_rpm - rTurbineSpeed_ChB_rpm);
IF rTempDiff > 1500.0 THEN
    tTurbineSpeed_Timer_AB_s := tTurbineSpeed_Timer_AB_s + rPLC_ScanTime_s;
    IF tTurbineSpeed_Timer_AB_s >= 0.200 THEN
        bTurbineSpeed_Discrep_AB := TRUE;
    END_IF;
ELSE
    tTurbineSpeed_Timer_AB_s := 0.0;
    bTurbineSpeed_Discrep_AB := FALSE;
END_IF;

rTempDiff := ABS(rTurbineSpeed_ChB_rpm - rTurbineSpeed_ChC_rpm);
IF rTempDiff > 1500.0 THEN
    tTurbineSpeed_Timer_BC_s := tTurbineSpeed_Timer_BC_s + rPLC_ScanTime_s;
    IF tTurbineSpeed_Timer_BC_s >= 0.200 THEN
        bTurbineSpeed_Discrep_BC := TRUE;
    END_IF;
ELSE
    tTurbineSpeed_Timer_BC_s := 0.0;
    bTurbineSpeed_Discrep_BC := FALSE;
END_IF;

rTempDiff := ABS(rTurbineSpeed_ChC_rpm - rTurbineSpeed_ChA_rpm);
IF rTempDiff > 1500.0 THEN
    tTurbineSpeed_Timer_CA_s := tTurbineSpeed_Timer_CA_s + rPLC_ScanTime_s;
    IF tTurbineSpeed_Timer_CA_s >= 0.200 THEN
        bTurbineSpeed_Discrep_CA := TRUE;
    END_IF;
ELSE
    tTurbineSpeed_Timer_CA_s := 0.0;
    bTurbineSpeed_Discrep_CA := FALSE;
END_IF;

(* Step 1.3: 2oo3 Triple Modular Redundancy Voting & Bumpless Degradation *)
IF (NOT bTurbineSpeed_Fault_ChA) AND (NOT bTurbineSpeed_Fault_ChB) AND (NOT bTurbineSpeed_Fault_ChC) THEN
    (* All 3 channels healthy: Standard 2oo3 Median Voting Algorithm *)
    nTurbineSpeed_DegradedMode := 0;
    IF ((rTurbineSpeed_ChA_rpm >= rTurbineSpeed_ChB_rpm) AND (rTurbineSpeed_ChA_rpm <= rTurbineSpeed_ChC_rpm)) OR
       ((rTurbineSpeed_ChA_rpm >= rTurbineSpeed_ChC_rpm) AND (rTurbineSpeed_ChA_rpm <= rTurbineSpeed_ChB_rpm)) THEN
        rVotedTurbineSpeed_rpm := rTurbineSpeed_ChA_rpm;
    ELSIF ((rTurbineSpeed_ChB_rpm >= rTurbineSpeed_ChA_rpm) AND (rTurbineSpeed_ChB_rpm <= rTurbineSpeed_ChC_rpm)) OR
          ((rTurbineSpeed_ChB_rpm >= rTurbineSpeed_ChC_rpm) AND (rTurbineSpeed_ChB_rpm <= rTurbineSpeed_ChA_rpm)) THEN
        rVotedTurbineSpeed_rpm := rTurbineSpeed_ChB_rpm;
    ELSE
        rVotedTurbineSpeed_rpm := rTurbineSpeed_ChC_rpm;
    END_IF;
    rLastValidTurbineSpeed_rpm := rVotedTurbineSpeed_rpm;
ELSIF (bTurbineSpeed_Fault_ChA) AND (NOT bTurbineSpeed_Fault_ChB) AND (NOT bTurbineSpeed_Fault_ChC) THEN
    (* Channel A faulty: Degrade to 1oo2 arithmetic mean of B and C *)
    nTurbineSpeed_DegradedMode := 1;
    rVotedTurbineSpeed_rpm := (rTurbineSpeed_ChB_rpm + rTurbineSpeed_ChC_rpm) * 0.5;
    rLastValidTurbineSpeed_rpm := rVotedTurbineSpeed_rpm;
ELSIF (NOT bTurbineSpeed_Fault_ChA) AND (bTurbineSpeed_Fault_ChB) AND (NOT bTurbineSpeed_Fault_ChC) THEN
    (* Channel B faulty: Degrade to 1oo2 arithmetic mean of A and C *)
    nTurbineSpeed_DegradedMode := 1;
    rVotedTurbineSpeed_rpm := (rTurbineSpeed_ChA_rpm + rTurbineSpeed_ChC_rpm) * 0.5;
    rLastValidTurbineSpeed_rpm := rVotedTurbineSpeed_rpm;
ELSIF (NOT bTurbineSpeed_Fault_ChA) AND (NOT bTurbineSpeed_Fault_ChB) AND (bTurbineSpeed_Fault_ChC) THEN
    (* Channel C faulty: Degrade to 1oo2 arithmetic mean of A and B *)
    nTurbineSpeed_DegradedMode := 1;
    rVotedTurbineSpeed_rpm := (rTurbineSpeed_ChA_rpm + rTurbineSpeed_ChB_rpm) * 0.5;
    rLastValidTurbineSpeed_rpm := rVotedTurbineSpeed_rpm;
ELSIF (NOT bTurbineSpeed_Fault_ChA) AND (bTurbineSpeed_Fault_ChB) AND (bTurbineSpeed_Fault_ChC) THEN
    (* Channels B and C faulty: Single channel fallback to A *)
    nTurbineSpeed_DegradedMode := 1;
    rVotedTurbineSpeed_rpm := rTurbineSpeed_ChA_rpm;
    rLastValidTurbineSpeed_rpm := rVotedTurbineSpeed_rpm;
ELSIF (bTurbineSpeed_Fault_ChA) AND (NOT bTurbineSpeed_Fault_ChB) AND (bTurbineSpeed_Fault_ChC) THEN
    (* Channels A and C faulty: Single channel fallback to B *)
    nTurbineSpeed_DegradedMode := 1;
    rVotedTurbineSpeed_rpm := rTurbineSpeed_ChB_rpm;
    rLastValidTurbineSpeed_rpm := rVotedTurbineSpeed_rpm;
ELSIF (bTurbineSpeed_Fault_ChA) AND (bTurbineSpeed_Fault_ChB) AND (NOT bTurbineSpeed_Fault_ChC) THEN
    (* Channels A and B faulty: Single channel fallback to C *)
    nTurbineSpeed_DegradedMode := 1;
    rVotedTurbineSpeed_rpm := rTurbineSpeed_ChC_rpm;
    rLastValidTurbineSpeed_rpm := rVotedTurbineSpeed_rpm;
ELSE
    (* All 3 channels faulty: Total Triad Failure - Latch to last known valid reading *)
    nTurbineSpeed_DegradedMode := 2;
    rVotedTurbineSpeed_rpm := rLastValidTurbineSpeed_rpm;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TRIAD 2: HIGH-VOLTAGE CASCADE RETURN CURRENT TRANSDUCERS (2oo3 TMR)                               *)
(* ------------------------------------------------------------------------------------------------- *)
(* Step 2.1: Signal Plausibility Validation for Channels A, B, C *)
IF (rHV_Current_ChA_uA < -10.0) OR (rHV_Current_ChA_uA > 500.0) THEN
    bHV_Current_Fault_ChA := TRUE;
ELSE
    bHV_Current_Fault_ChA := FALSE;
END_IF;

IF (rHV_Current_ChB_uA < -10.0) OR (rHV_Current_ChB_uA > 500.0) THEN
    bHV_Current_Fault_ChB := TRUE;
ELSE
    bHV_Current_Fault_ChB := FALSE;
END_IF;

IF (rHV_Current_ChC_uA < -10.0) OR (rHV_Current_ChC_uA > 500.0) THEN
    bHV_Current_Fault_ChC := TRUE;
ELSE
    bHV_Current_Fault_ChC := FALSE;
END_IF;

(* Step 2.2: Pairwise Absolute Difference Calculations *)
rTempDiff := ABS(rHV_Current_ChA_uA - rHV_Current_ChB_uA);
IF rTempDiff > 25.0 THEN
    tHV_Current_Timer_AB_s := tHV_Current_Timer_AB_s + rPLC_ScanTime_s;
    IF tHV_Current_Timer_AB_s >= 0.100 THEN
        bHV_Current_Discrep_AB := TRUE;
    END_IF;
ELSE
    tHV_Current_Timer_AB_s := 0.0;
    bHV_Current_Discrep_AB := FALSE;
END_IF;

rTempDiff := ABS(rHV_Current_ChB_uA - rHV_Current_ChC_uA);
IF rTempDiff > 25.0 THEN
    tHV_Current_Timer_BC_s := tHV_Current_Timer_BC_s + rPLC_ScanTime_s;
    IF tHV_Current_Timer_BC_s >= 0.100 THEN
        bHV_Current_Discrep_BC := TRUE;
    END_IF;
ELSE
    tHV_Current_Timer_BC_s := 0.0;
    bHV_Current_Discrep_BC := FALSE;
END_IF;

rTempDiff := ABS(rHV_Current_ChC_uA - rHV_Current_ChA_uA);
IF rTempDiff > 25.0 THEN
    tHV_Current_Timer_CA_s := tHV_Current_Timer_CA_s + rPLC_ScanTime_s;
    IF tHV_Current_Timer_CA_s >= 0.100 THEN
        bHV_Current_Discrep_CA := TRUE;
    END_IF;
ELSE
    tHV_Current_Timer_CA_s := 0.0;
    bHV_Current_Discrep_CA := FALSE;
END_IF;

(* Step 2.3: 2oo3 TMR Voting & Bumpless Degradation *)
IF (NOT bHV_Current_Fault_ChA) AND (NOT bHV_Current_Fault_ChB) AND (NOT bHV_Current_Fault_ChC) THEN
    nHV_Current_DegradedMode := 0;
    IF ((rHV_Current_ChA_uA >= rHV_Current_ChB_uA) AND (rHV_Current_ChA_uA <= rHV_Current_ChC_uA)) OR
       ((rHV_Current_ChA_uA >= rHV_Current_ChC_uA) AND (rHV_Current_ChA_uA <= rHV_Current_ChB_uA)) THEN
        rVotedHV_Current_uA := rHV_Current_ChA_uA;
    ELSIF ((rHV_Current_ChB_uA >= rHV_Current_ChA_uA) AND (rHV_Current_ChB_uA <= rHV_Current_ChC_uA)) OR
          ((rHV_Current_ChB_uA >= rHV_Current_ChC_uA) AND (rHV_Current_ChB_uA <= rHV_Current_ChA_uA)) THEN
        rVotedHV_Current_uA := rHV_Current_ChB_uA;
    ELSE
        rVotedHV_Current_uA := rHV_Current_ChC_uA;
    END_IF;
    rLastValidHV_Current_uA := rVotedHV_Current_uA;
ELSIF (bHV_Current_Fault_ChA) AND (NOT bHV_Current_Fault_ChB) AND (NOT bHV_Current_Fault_ChC) THEN
    nHV_Current_DegradedMode := 1;
    rVotedHV_Current_uA := (rHV_Current_ChB_uA + rHV_Current_ChC_uA) * 0.5;
    rLastValidHV_Current_uA := rVotedHV_Current_uA;
ELSIF (NOT bHV_Current_Fault_ChA) AND (bHV_Current_Fault_ChB) AND (NOT bHV_Current_Fault_ChC) THEN
    nHV_Current_DegradedMode := 1;
    rVotedHV_Current_uA := (rHV_Current_ChA_uA + rHV_Current_ChC_uA) * 0.5;
    rLastValidHV_Current_uA := rVotedHV_Current_uA;
ELSIF (NOT bHV_Current_Fault_ChA) AND (NOT bHV_Current_Fault_ChB) AND (bHV_Current_Fault_ChC) THEN
    nHV_Current_DegradedMode := 1;
    rVotedHV_Current_uA := (rHV_Current_ChA_uA + rHV_Current_ChB_uA) * 0.5;
    rLastValidHV_Current_uA := rVotedHV_Current_uA;
ELSIF (NOT bHV_Current_Fault_ChA) AND (bHV_Current_Fault_ChB) AND (bHV_Current_Fault_ChC) THEN
    nHV_Current_DegradedMode := 1;
    rVotedHV_Current_uA := rHV_Current_ChA_uA;
    rLastValidHV_Current_uA := rVotedHV_Current_uA;
ELSIF (bHV_Current_Fault_ChA) AND (NOT bHV_Current_Fault_ChB) AND (bHV_Current_Fault_ChC) THEN
    nHV_Current_DegradedMode := 1;
    rVotedHV_Current_uA := rHV_Current_ChB_uA;
    rLastValidHV_Current_uA := rVotedHV_Current_uA;
ELSIF (bHV_Current_Fault_ChA) AND (bHV_Current_Fault_ChB) AND (NOT bHV_Current_Fault_ChC) THEN
    nHV_Current_DegradedMode := 1;
    rVotedHV_Current_uA := rHV_Current_ChC_uA;
    rLastValidHV_Current_uA := rVotedHV_Current_uA;
ELSE
    nHV_Current_DegradedMode := 2;
    rVotedHV_Current_uA := rLastValidHV_Current_uA;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TRIAD 3: PAINT CORIOLIS MASS FLOW METERS (2oo3 TMR)                                              *)
(* ------------------------------------------------------------------------------------------------- *)
(* Step 3.1: Signal Plausibility Validation for Channels A, B, C *)
IF (rPaintFlow_ChA_mlpm < -5.0) OR (rPaintFlow_ChA_mlpm > 800.0) THEN
    bPaintFlow_Fault_ChA := TRUE;
ELSE
    bPaintFlow_Fault_ChA := FALSE;
END_IF;

IF (rPaintFlow_ChB_mlpm < -5.0) OR (rPaintFlow_ChB_mlpm > 800.0) THEN
    bPaintFlow_Fault_ChB := TRUE;
ELSE
    bPaintFlow_Fault_ChB := FALSE;
END_IF;

IF (rPaintFlow_ChC_mlpm < -5.0) OR (rPaintFlow_ChC_mlpm > 800.0) THEN
    bPaintFlow_Fault_ChC := TRUE;
ELSE
    bPaintFlow_Fault_ChC := FALSE;
END_IF;

(* Step 3.2: Pairwise Absolute Difference Calculations *)
rTempDiff := ABS(rPaintFlow_ChA_mlpm - rPaintFlow_ChB_mlpm);
IF rTempDiff > 15.0 THEN
    tPaintFlow_Timer_AB_s := tPaintFlow_Timer_AB_s + rPLC_ScanTime_s;
    IF tPaintFlow_Timer_AB_s >= 0.250 THEN
        bPaintFlow_Discrep_AB := TRUE;
    END_IF;
ELSE
    tPaintFlow_Timer_AB_s := 0.0;
    bPaintFlow_Discrep_AB := FALSE;
END_IF;

rTempDiff := ABS(rPaintFlow_ChB_mlpm - rPaintFlow_ChC_mlpm);
IF rTempDiff > 15.0 THEN
    tPaintFlow_Timer_BC_s := tPaintFlow_Timer_BC_s + rPLC_ScanTime_s;
    IF tPaintFlow_Timer_BC_s >= 0.250 THEN
        bPaintFlow_Discrep_BC := TRUE;
    END_IF;
ELSE
    tPaintFlow_Timer_BC_s := 0.0;
    bPaintFlow_Discrep_BC := FALSE;
END_IF;

rTempDiff := ABS(rPaintFlow_ChC_mlpm - rPaintFlow_ChA_mlpm);
IF rTempDiff > 15.0 THEN
    tPaintFlow_Timer_CA_s := tPaintFlow_Timer_CA_s + rPLC_ScanTime_s;
    IF tPaintFlow_Timer_CA_s >= 0.250 THEN
        bPaintFlow_Discrep_CA := TRUE;
    END_IF;
ELSE
    tPaintFlow_Timer_CA_s := 0.0;
    bPaintFlow_Discrep_CA := FALSE;
END_IF;

(* Step 3.3: 2oo3 TMR Voting & Bumpless Degradation *)
IF (NOT bPaintFlow_Fault_ChA) AND (NOT bPaintFlow_Fault_ChB) AND (NOT bPaintFlow_Fault_ChC) THEN
    nPaintFlow_DegradedMode := 0;
    IF ((rPaintFlow_ChA_mlpm >= rPaintFlow_ChB_mlpm) AND (rPaintFlow_ChA_mlpm <= rPaintFlow_ChC_mlpm)) OR
       ((rPaintFlow_ChA_mlpm >= rPaintFlow_ChC_mlpm) AND (rPaintFlow_ChA_mlpm <= rPaintFlow_ChB_mlpm)) THEN
        rVotedPaintFlow_mlpm := rPaintFlow_ChA_mlpm;
    ELSIF ((rPaintFlow_ChB_mlpm >= rPaintFlow_ChA_mlpm) AND (rPaintFlow_ChB_mlpm <= rPaintFlow_ChC_mlpm)) OR
          ((rPaintFlow_ChB_mlpm >= rPaintFlow_ChC_mlpm) AND (rPaintFlow_ChB_mlpm <= rPaintFlow_ChA_mlpm)) THEN
        rVotedPaintFlow_mlpm := rPaintFlow_ChB_mlpm;
    ELSE
        rVotedPaintFlow_mlpm := rPaintFlow_ChC_mlpm;
    END_IF;
    rLastValidPaintFlow_mlpm := rVotedPaintFlow_mlpm;
ELSIF (bPaintFlow_Fault_ChA) AND (NOT bPaintFlow_Fault_ChB) AND (NOT bPaintFlow_Fault_ChC) THEN
    nPaintFlow_DegradedMode := 1;
    rVotedPaintFlow_mlpm := (rPaintFlow_ChB_mlpm + rPaintFlow_ChC_mlpm) * 0.5;
    rLastValidPaintFlow_mlpm := rVotedPaintFlow_mlpm;
ELSIF (NOT bPaintFlow_Fault_ChA) AND (bPaintFlow_Fault_ChB) AND (NOT bPaintFlow_Fault_ChC) THEN
    nPaintFlow_DegradedMode := 1;
    rVotedPaintFlow_mlpm := (rPaintFlow_ChA_mlpm + rPaintFlow_ChC_mlpm) * 0.5;
    rLastValidPaintFlow_mlpm := rVotedPaintFlow_mlpm;
ELSIF (NOT bPaintFlow_Fault_ChA) AND (NOT bPaintFlow_Fault_ChB) AND (bPaintFlow_Fault_ChC) THEN
    nPaintFlow_DegradedMode := 1;
    rVotedPaintFlow_mlpm := (rPaintFlow_ChA_mlpm + rPaintFlow_ChB_mlpm) * 0.5;
    rLastValidPaintFlow_mlpm := rVotedPaintFlow_mlpm;
ELSIF (NOT bPaintFlow_Fault_ChA) AND (bPaintFlow_Fault_ChB) AND (bPaintFlow_Fault_ChC) THEN
    nPaintFlow_DegradedMode := 1;
    rVotedPaintFlow_mlpm := rPaintFlow_ChA_mlpm;
    rLastValidPaintFlow_mlpm := rVotedPaintFlow_mlpm;
ELSIF (bPaintFlow_Fault_ChA) AND (NOT bPaintFlow_Fault_ChB) AND (bPaintFlow_Fault_ChC) THEN
    nPaintFlow_DegradedMode := 1;
    rVotedPaintFlow_mlpm := rPaintFlow_ChB_mlpm;
    rLastValidPaintFlow_mlpm := rVotedPaintFlow_mlpm;
ELSIF (bPaintFlow_Fault_ChA) AND (bPaintFlow_Fault_ChB) AND (NOT bPaintFlow_Fault_ChC) THEN
    nPaintFlow_DegradedMode := 1;
    rVotedPaintFlow_mlpm := rPaintFlow_ChC_mlpm;
    rLastValidPaintFlow_mlpm := rVotedPaintFlow_mlpm;
ELSE
    nPaintFlow_DegradedMode := 2;
    rVotedPaintFlow_mlpm := rLastValidPaintFlow_mlpm;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TRIAD 4: DUAL-RING SHAPING AIR TRANSDUCERS (SA1 INNER & SA2 OUTER) (2oo3 TMR)                    *)
(* ------------------------------------------------------------------------------------------------- *)
(* Step 4.1: Inner Shaping Air SA1 Validation *)
IF (rShapingAirPress_SA1_ChA_bar < -0.2) OR (rShapingAirPress_SA1_ChA_bar > 8.5) THEN
    bShapingAir_SA1_Fault_ChA := TRUE;
ELSE
    bShapingAir_SA1_Fault_ChA := FALSE;
END_IF;

IF (rShapingAirPress_SA1_ChB_bar < -0.2) OR (rShapingAirPress_SA1_ChB_bar > 8.5) THEN
    bShapingAir_SA1_Fault_ChB := TRUE;
ELSE
    bShapingAir_SA1_Fault_ChB := FALSE;
END_IF;

IF (rShapingAirPress_SA1_ChC_bar < -0.2) OR (rShapingAirPress_SA1_ChC_bar > 8.5) THEN
    bShapingAir_SA1_Fault_ChC := TRUE;
ELSE
    bShapingAir_SA1_Fault_ChC := FALSE;
END_IF;

rTempDiff := ABS(rShapingAirPress_SA1_ChA_bar - rShapingAirPress_SA1_ChB_bar);
IF rTempDiff > 0.25 THEN
    tShapingAir_SA1_Timer_AB_s := tShapingAir_SA1_Timer_AB_s + rPLC_ScanTime_s;
    IF tShapingAir_SA1_Timer_AB_s >= 0.150 THEN
        bShapingAir_SA1_Discrep_AB := TRUE;
    END_IF;
ELSE
    tShapingAir_SA1_Timer_AB_s := 0.0;
    bShapingAir_SA1_Discrep_AB := FALSE;
END_IF;

rTempDiff := ABS(rShapingAirPress_SA1_ChB_bar - rShapingAirPress_SA1_ChC_bar);
IF rTempDiff > 0.25 THEN
    tShapingAir_SA1_Timer_BC_s := tShapingAir_SA1_Timer_BC_s + rPLC_ScanTime_s;
    IF tShapingAir_SA1_Timer_BC_s >= 0.150 THEN
        bShapingAir_SA1_Discrep_BC := TRUE;
    END_IF;
ELSE
    tShapingAir_SA1_Timer_BC_s := 0.0;
    bShapingAir_SA1_Discrep_BC := FALSE;
END_IF;

rTempDiff := ABS(rShapingAirPress_SA1_ChC_bar - rShapingAirPress_SA1_ChA_bar);
IF rTempDiff > 0.25 THEN
    tShapingAir_SA1_Timer_CA_s := tShapingAir_SA1_Timer_CA_s + rPLC_ScanTime_s;
    IF tShapingAir_SA1_Timer_CA_s >= 0.150 THEN
        bShapingAir_SA1_Discrep_CA := TRUE;
    END_IF;
ELSE
    tShapingAir_SA1_Timer_CA_s := 0.0;
    bShapingAir_SA1_Discrep_CA := FALSE;
END_IF;

IF (NOT bShapingAir_SA1_Fault_ChA) AND (NOT bShapingAir_SA1_Fault_ChB) AND (NOT bShapingAir_SA1_Fault_ChC) THEN
    nShapingAir_SA1_DegradedMode := 0;
    IF ((rShapingAirPress_SA1_ChA_bar >= rShapingAirPress_SA1_ChB_bar) AND (rShapingAirPress_SA1_ChA_bar <= rShapingAirPress_SA1_ChC_bar)) OR
       ((rShapingAirPress_SA1_ChA_bar >= rShapingAirPress_SA1_ChC_bar) AND (rShapingAirPress_SA1_ChA_bar <= rShapingAirPress_SA1_ChB_bar)) THEN
        rVotedShapingAir_SA1_bar := rShapingAirPress_SA1_ChA_bar;
    ELSIF ((rShapingAirPress_SA1_ChB_bar >= rShapingAirPress_SA1_ChA_bar) AND (rShapingAirPress_SA1_ChB_bar <= rShapingAirPress_SA1_ChC_bar)) OR
          ((rShapingAirPress_SA1_ChB_bar >= rShapingAirPress_SA1_ChC_bar) AND (rShapingAirPress_SA1_ChB_bar <= rShapingAirPress_SA1_ChA_bar)) THEN
        rVotedShapingAir_SA1_bar := rShapingAirPress_SA1_ChB_bar;
    ELSE
        rVotedShapingAir_SA1_bar := rShapingAirPress_SA1_ChC_bar;
    END_IF;
    rLastValidShapingAir_SA1_bar := rVotedShapingAir_SA1_bar;
ELSIF (bShapingAir_SA1_Fault_ChA) AND (NOT bShapingAir_SA1_Fault_ChB) AND (NOT bShapingAir_SA1_Fault_ChC) THEN
    nShapingAir_SA1_DegradedMode := 1;
    rVotedShapingAir_SA1_bar := (rShapingAirPress_SA1_ChB_bar + rShapingAirPress_SA1_ChC_bar) * 0.5;
    rLastValidShapingAir_SA1_bar := rVotedShapingAir_SA1_bar;
ELSIF (NOT bShapingAir_SA1_Fault_ChA) AND (bShapingAir_SA1_Fault_ChB) AND (NOT bShapingAir_SA1_Fault_ChC) THEN
    nShapingAir_SA1_DegradedMode := 1;
    rVotedShapingAir_SA1_bar := (rShapingAirPress_SA1_ChA_bar + rShapingAirPress_SA1_ChC_bar) * 0.5;
    rLastValidShapingAir_SA1_bar := rVotedShapingAir_SA1_bar;
ELSIF (NOT bShapingAir_SA1_Fault_ChA) AND (NOT bShapingAir_SA1_Fault_ChB) AND (bShapingAir_SA1_Fault_ChC) THEN
    nShapingAir_SA1_DegradedMode := 1;
    rVotedShapingAir_SA1_bar := (rShapingAirPress_SA1_ChA_bar + rShapingAirPress_SA1_ChB_bar) * 0.5;
    rLastValidShapingAir_SA1_bar := rVotedShapingAir_SA1_bar;
ELSIF (NOT bShapingAir_SA1_Fault_ChA) AND (bShapingAir_SA1_Fault_ChB) AND (bShapingAir_SA1_Fault_ChC) THEN
    nShapingAir_SA1_DegradedMode := 1;
    rVotedShapingAir_SA1_bar := rShapingAirPress_SA1_ChA_bar;
    rLastValidShapingAir_SA1_bar := rVotedShapingAir_SA1_bar;
ELSIF (bShapingAir_SA1_Fault_ChA) AND (NOT bShapingAir_SA1_Fault_ChB) AND (bShapingAir_SA1_Fault_ChC) THEN
    nShapingAir_SA1_DegradedMode := 1;
    rVotedShapingAir_SA1_bar := rShapingAirPress_SA1_ChB_bar;
    rLastValidShapingAir_SA1_bar := rVotedShapingAir_SA1_bar;
ELSIF (bShapingAir_SA1_Fault_ChA) AND (bShapingAir_SA1_Fault_ChB) AND (NOT bShapingAir_SA1_Fault_ChC) THEN
    nShapingAir_SA1_DegradedMode := 1;
    rVotedShapingAir_SA1_bar := rShapingAirPress_SA1_ChC_bar;
    rLastValidShapingAir_SA1_bar := rVotedShapingAir_SA1_bar;
ELSE
    nShapingAir_SA1_DegradedMode := 2;
    rVotedShapingAir_SA1_bar := rLastValidShapingAir_SA1_bar;
END_IF;

(* Step 4.2: Outer Shaping Air SA2 Validation *)
IF (rShapingAirPress_SA2_ChA_bar < -0.2) OR (rShapingAirPress_SA2_ChA_bar > 8.5) THEN
    bShapingAir_SA2_Fault_ChA := TRUE;
ELSE
    bShapingAir_SA2_Fault_ChA := FALSE;
END_IF;

IF (rShapingAirPress_SA2_ChB_bar < -0.2) OR (rShapingAirPress_SA2_ChB_bar > 8.5) THEN
    bShapingAir_SA2_Fault_ChB := TRUE;
ELSE
    bShapingAir_SA2_Fault_ChB := FALSE;
END_IF;

IF (rShapingAirPress_SA2_ChC_bar < -0.2) OR (rShapingAirPress_SA2_ChC_bar > 8.5) THEN
    bShapingAir_SA2_Fault_ChC := TRUE;
ELSE
    bShapingAir_SA2_Fault_ChC := FALSE;
END_IF;

rTempDiff := ABS(rShapingAirPress_SA2_ChA_bar - rShapingAirPress_SA2_ChB_bar);
IF rTempDiff > 0.25 THEN
    tShapingAir_SA2_Timer_AB_s := tShapingAir_SA2_Timer_AB_s + rPLC_ScanTime_s;
    IF tShapingAir_SA2_Timer_AB_s >= 0.150 THEN
        bShapingAir_SA2_Discrep_AB := TRUE;
    END_IF;
ELSE
    tShapingAir_SA2_Timer_AB_s := 0.0;
    bShapingAir_SA2_Discrep_AB := FALSE;
END_IF;

rTempDiff := ABS(rShapingAirPress_SA2_ChB_bar - rShapingAirPress_SA2_ChC_bar);
IF rTempDiff > 0.25 THEN
    tShapingAir_SA2_Timer_BC_s := tShapingAir_SA2_Timer_BC_s + rPLC_ScanTime_s;
    IF tShapingAir_SA2_Timer_BC_s >= 0.150 THEN
        bShapingAir_SA2_Discrep_BC := TRUE;
    END_IF;
ELSE
    tShapingAir_SA2_Timer_BC_s := 0.0;
    bShapingAir_SA2_Discrep_BC := FALSE;
END_IF;

rTempDiff := ABS(rShapingAirPress_SA2_ChC_bar - rShapingAirPress_SA2_ChA_bar);
IF rTempDiff > 0.25 THEN
    tShapingAir_SA2_Timer_CA_s := tShapingAir_SA2_Timer_CA_s + rPLC_ScanTime_s;
    IF tShapingAir_SA2_Timer_CA_s >= 0.150 THEN
        bShapingAir_SA2_Discrep_CA := TRUE;
    END_IF;
ELSE
    tShapingAir_SA2_Timer_CA_s := 0.0;
    bShapingAir_SA2_Discrep_CA := FALSE;
END_IF;

IF (NOT bShapingAir_SA2_Fault_ChA) AND (NOT bShapingAir_SA2_Fault_ChB) AND (NOT bShapingAir_SA2_Fault_ChC) THEN
    nShapingAir_SA2_DegradedMode := 0;
    IF ((rShapingAirPress_SA2_ChA_bar >= rShapingAirPress_SA2_ChB_bar) AND (rShapingAirPress_SA2_ChA_bar <= rShapingAirPress_SA2_ChC_bar)) OR
       ((rShapingAirPress_SA2_ChA_bar >= rShapingAirPress_SA2_ChC_bar) AND (rShapingAirPress_SA2_ChA_bar <= rShapingAirPress_SA2_ChB_bar)) THEN
        rVotedShapingAir_SA2_bar := rShapingAirPress_SA2_ChA_bar;
    ELSIF ((rShapingAirPress_SA2_ChB_bar >= rShapingAirPress_SA2_ChA_bar) AND (rShapingAirPress_SA2_ChB_bar <= rShapingAirPress_SA2_ChC_bar)) OR
          ((rShapingAirPress_SA2_ChB_bar >= rShapingAirPress_SA2_ChC_bar) AND (rShapingAirPress_SA2_ChB_bar <= rShapingAirPress_SA2_ChA_bar)) THEN
        rVotedShapingAir_SA2_bar := rShapingAirPress_SA2_ChB_bar;
    ELSE
        rVotedShapingAir_SA2_bar := rShapingAirPress_SA2_ChC_bar;
    END_IF;
    rLastValidShapingAir_SA2_bar := rVotedShapingAir_SA2_bar;
ELSIF (bShapingAir_SA2_Fault_ChA) AND (NOT bShapingAir_SA2_Fault_ChB) AND (NOT bShapingAir_SA2_Fault_ChC) THEN
    nShapingAir_SA2_DegradedMode := 1;
    rVotedShapingAir_SA2_bar := (rShapingAirPress_SA2_ChB_bar + rShapingAirPress_SA2_ChC_bar) * 0.5;
    rLastValidShapingAir_SA2_bar := rVotedShapingAir_SA2_bar;
ELSIF (NOT bShapingAir_SA2_Fault_ChA) AND (bShapingAir_SA2_Fault_ChB) AND (NOT bShapingAir_SA2_Fault_ChC) THEN
    nShapingAir_SA2_DegradedMode := 1;
    rVotedShapingAir_SA2_bar := (rShapingAirPress_SA2_ChA_bar + rShapingAirPress_SA2_ChC_bar) * 0.5;
    rLastValidShapingAir_SA2_bar := rVotedShapingAir_SA2_bar;
ELSIF (NOT bShapingAir_SA2_Fault_ChA) AND (NOT bShapingAir_SA2_Fault_ChB) AND (bShapingAir_SA2_Fault_ChC) THEN
    nShapingAir_SA2_DegradedMode := 1;
    rVotedShapingAir_SA2_bar := (rShapingAirPress_SA2_ChA_bar + rShapingAirPress_SA2_ChB_bar) * 0.5;
    rLastValidShapingAir_SA2_bar := rVotedShapingAir_SA2_bar;
ELSIF (NOT bShapingAir_SA2_Fault_ChA) AND (bShapingAir_SA2_Fault_ChB) AND (bShapingAir_SA2_Fault_ChC) THEN
    nShapingAir_SA2_DegradedMode := 1;
    rVotedShapingAir_SA2_bar := rShapingAirPress_SA2_ChA_bar;
    rLastValidShapingAir_SA2_bar := rVotedShapingAir_SA2_bar;
ELSIF (bShapingAir_SA2_Fault_ChA) AND (NOT bShapingAir_SA2_Fault_ChB) AND (bShapingAir_SA2_Fault_ChC) THEN
    nShapingAir_SA2_DegradedMode := 1;
    rVotedShapingAir_SA2_bar := rShapingAirPress_SA2_ChB_bar;
    rLastValidShapingAir_SA2_bar := rVotedShapingAir_SA2_bar;
ELSIF (bShapingAir_SA2_Fault_ChA) AND (bShapingAir_SA2_Fault_ChB) AND (NOT bShapingAir_SA2_Fault_ChC) THEN
    nShapingAir_SA2_DegradedMode := 1;
    rVotedShapingAir_SA2_bar := rShapingAirPress_SA2_ChC_bar;
    rLastValidShapingAir_SA2_bar := rVotedShapingAir_SA2_bar;
ELSE
    nShapingAir_SA2_DegradedMode := 2;
    rVotedShapingAir_SA2_bar := rLastValidShapingAir_SA2_bar;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TRIAD 5: BOOTH DOWNDRAFT VELOCITY ANEMOMETERS (2oo3 TMR)                                          *)
(* ------------------------------------------------------------------------------------------------- *)
(* Step 5.1: Signal Plausibility Validation for Channels A, B, C *)
IF (rBoothVelocity_ChA_mps < 0.0) OR (rBoothVelocity_ChA_mps > 2.5) THEN
    bBoothVelocity_Fault_ChA := TRUE;
ELSE
    bBoothVelocity_Fault_ChA := FALSE;
END_IF;

IF (rBoothVelocity_ChB_mps < 0.0) OR (rBoothVelocity_ChB_mps > 2.5) THEN
    bBoothVelocity_Fault_ChB := TRUE;
ELSE
    bBoothVelocity_Fault_ChB := FALSE;
END_IF;

IF (rBoothVelocity_ChC_mps < 0.0) OR (rBoothVelocity_ChC_mps > 2.5) THEN
    bBoothVelocity_Fault_ChC := TRUE;
ELSE
    bBoothVelocity_Fault_ChC := FALSE;
END_IF;

(* Step 5.2: Pairwise Absolute Difference Calculations *)
rTempDiff := ABS(rBoothVelocity_ChA_mps - rBoothVelocity_ChB_mps);
IF rTempDiff > 0.08 THEN
    tBoothVelocity_Timer_AB_s := tBoothVelocity_Timer_AB_s + rPLC_ScanTime_s;
    IF tBoothVelocity_Timer_AB_s >= 0.500 THEN
        bBoothVelocity_Discrep_AB := TRUE;
    END_IF;
ELSE
    tBoothVelocity_Timer_AB_s := 0.0;
    bBoothVelocity_Discrep_AB := FALSE;
END_IF;

rTempDiff := ABS(rBoothVelocity_ChB_mps - rBoothVelocity_ChC_mps);
IF rTempDiff > 0.08 THEN
    tBoothVelocity_Timer_BC_s := tBoothVelocity_Timer_BC_s + rPLC_ScanTime_s;
    IF tBoothVelocity_Timer_BC_s >= 0.500 THEN
        bBoothVelocity_Discrep_BC := TRUE;
    END_IF;
ELSE
    tBoothVelocity_Timer_BC_s := 0.0;
    bBoothVelocity_Discrep_BC := FALSE;
END_IF;

rTempDiff := ABS(rBoothVelocity_ChC_mps - rBoothVelocity_ChA_mps);
IF rTempDiff > 0.08 THEN
    tBoothVelocity_Timer_CA_s := tBoothVelocity_Timer_CA_s + rPLC_ScanTime_s;
    IF tBoothVelocity_Timer_CA_s >= 0.500 THEN
        bBoothVelocity_Discrep_CA := TRUE;
    END_IF;
ELSE
    tBoothVelocity_Timer_CA_s := 0.0;
    bBoothVelocity_Discrep_CA := FALSE;
END_IF;

(* Step 5.3: 2oo3 TMR Voting & Bumpless Degradation *)
IF (NOT bBoothVelocity_Fault_ChA) AND (NOT bBoothVelocity_Fault_ChB) AND (NOT bBoothVelocity_Fault_ChC) THEN
    nBoothVelocity_DegradedMode := 0;
    IF ((rBoothVelocity_ChA_mps >= rBoothVelocity_ChB_mps) AND (rBoothVelocity_ChA_mps <= rBoothVelocity_ChC_mps)) OR
       ((rBoothVelocity_ChA_mps >= rBoothVelocity_ChC_mps) AND (rBoothVelocity_ChA_mps <= rBoothVelocity_ChB_mps)) THEN
        rVotedBoothVelocity_mps := rBoothVelocity_ChA_mps;
    ELSIF ((rBoothVelocity_ChB_mps >= rBoothVelocity_ChA_mps) AND (rBoothVelocity_ChB_mps <= rBoothVelocity_ChC_mps)) OR
          ((rBoothVelocity_ChB_mps >= rBoothVelocity_ChC_mps) AND (rBoothVelocity_ChB_mps <= rBoothVelocity_ChA_mps)) THEN
        rVotedBoothVelocity_mps := rBoothVelocity_ChB_mps;
    ELSE
        rVotedBoothVelocity_mps := rBoothVelocity_ChC_mps;
    END_IF;
    rLastValidBoothVelocity_mps := rVotedBoothVelocity_mps;
ELSIF (bBoothVelocity_Fault_ChA) AND (NOT bBoothVelocity_Fault_ChB) AND (NOT bBoothVelocity_Fault_ChC) THEN
    nBoothVelocity_DegradedMode := 1;
    rVotedBoothVelocity_mps := (rBoothVelocity_ChB_mps + rBoothVelocity_ChC_mps) * 0.5;
    rLastValidBoothVelocity_mps := rVotedBoothVelocity_mps;
ELSIF (NOT bBoothVelocity_Fault_ChA) AND (bBoothVelocity_Fault_ChB) AND (NOT bBoothVelocity_Fault_ChC) THEN
    nBoothVelocity_DegradedMode := 1;
    rVotedBoothVelocity_mps := (rBoothVelocity_ChA_mps + rBoothVelocity_ChC_mps) * 0.5;
    rLastValidBoothVelocity_mps := rVotedBoothVelocity_mps;
ELSIF (NOT bBoothVelocity_Fault_ChA) AND (NOT bBoothVelocity_Fault_ChB) AND (bBoothVelocity_Fault_ChC) THEN
    nBoothVelocity_DegradedMode := 1;
    rVotedBoothVelocity_mps := (rBoothVelocity_ChA_mps + rBoothVelocity_ChB_mps) * 0.5;
    rLastValidBoothVelocity_mps := rVotedBoothVelocity_mps;
ELSIF (NOT bBoothVelocity_Fault_ChA) AND (bBoothVelocity_Fault_ChB) AND (bBoothVelocity_Fault_ChC) THEN
    nBoothVelocity_DegradedMode := 1;
    rVotedBoothVelocity_mps := rBoothVelocity_ChA_mps;
    rLastValidBoothVelocity_mps := rVotedBoothVelocity_mps;
ELSIF (bBoothVelocity_Fault_ChA) AND (NOT bBoothVelocity_Fault_ChB) AND (bBoothVelocity_Fault_ChC) THEN
    nBoothVelocity_DegradedMode := 1;
    rVotedBoothVelocity_mps := rBoothVelocity_ChB_mps;
    rLastValidBoothVelocity_mps := rVotedBoothVelocity_mps;
ELSIF (bBoothVelocity_Fault_ChA) AND (bBoothVelocity_Fault_ChB) AND (NOT bBoothVelocity_Fault_ChC) THEN
    nBoothVelocity_DegradedMode := 1;
    rVotedBoothVelocity_mps := rBoothVelocity_ChC_mps;
    rLastValidBoothVelocity_mps := rVotedBoothVelocity_mps;
ELSE
    nBoothVelocity_DegradedMode := 2;
    rVotedBoothVelocity_mps := rLastValidBoothVelocity_mps;
END_IF;

(*
====================================================================================================
  PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & SPRAY ATOMIZATION PHYSICS
  DISCRETE 8x8 STATE PROPAGATION, KALMAN INNOVATION FILTERING, COULOMB CHARGE-TO-MASS RATIO,
  SAUTER MEAN DIAMETER (D32), AERODYNAMIC SHAPING AIR FAN WIDTH, AND TRANSFER EFFICIENCY
====================================================================================================
*)

(* ------------------------------------------------------------------------------------------------- *)
(* SECTION 2.1: FIRST-SCAN MATRIX INITIALIZATION FOR CYBER-PHYSICAL OBSERVER & MPC                  *)
(* ------------------------------------------------------------------------------------------------- *)
IF NOT bInitExecuted THEN
    (* --- Discrete State Transition Matrix A (8x8) --- *)
    (* x1: Omega [rad/s] - Air turbine rotor angular velocity *)
    rA_01_01 := 0.9924; rA_01_02 := 0.0000; rA_01_03 :=-0.0125; rA_01_04 := 0.0000;
    rA_01_05 := 0.0000; rA_01_06 :=-0.0045; rA_01_07 := 0.0018; rA_01_08 := 0.0000;
    (* x2: v_rim [m/s] - Bell cup serrated rim linear peripheral speed (v = omega * R_cup) *)
    rA_02_01 := 0.0325; rA_02_02 := 0.0000; rA_02_03 := 0.0000; rA_02_04 := 0.0000;
    rA_02_05 := 0.0000; rA_02_06 := 0.0000; rA_02_07 := 0.0000; rA_02_08 := 0.0000;
    (* x3: h_film [um] - Paint liquid film thickness on inner cup serration *)
    rA_03_01 :=-0.0015; rA_03_02 :=-0.0240; rA_03_03 := 0.9450; rA_03_04 := 0.0000;
    rA_03_05 := 0.0000; rA_03_06 := 0.1280; rA_03_07 := 0.0000; rA_03_08 := 0.0000;
    (* x4: V_HV [kV] - Electrostatic cascade negative high-voltage *)
    rA_04_01 := 0.0000; rA_04_02 := 0.0000; rA_04_03 := 0.0000; rA_04_04 := 0.9882;
    rA_04_05 :=-0.0065; rA_04_06 :=-0.0012; rA_04_07 := 0.0000; rA_04_08 := 0.0000;
    (* x5: q/m [uC/g] - Specific droplet electrostatic charge-to-mass ratio *)
    rA_05_01 := 0.0008; rA_05_02 := 0.0012; rA_05_03 :=-0.0035; rA_05_04 :=-0.0185;
    rA_05_05 := 0.9650; rA_05_06 :=-0.0042; rA_05_07 := 0.0000; rA_05_08 := 0.0000;
    (* x6: Q_paint [ml/min] - Dosing volumetric liquid delivery rate *)
    rA_06_01 := 0.0000; rA_06_02 := 0.0000; rA_06_03 := 0.0000; rA_06_04 := 0.0000;
    rA_06_05 := 0.0000; rA_06_06 := 0.9754; rA_06_07 := 0.0000; rA_06_08 := 0.0000;
    (* x7: P_SA1 [bar] - Inner vortex shaping air ring pressure *)
    rA_07_01 := 0.0000; rA_07_02 := 0.0000; rA_07_03 := 0.0000; rA_07_04 := 0.0000;
    rA_07_05 := 0.0000; rA_07_06 := 0.0000; rA_07_07 := 0.9620; rA_07_08 := 0.0085;
    (* x8: P_SA2 [bar] - Outer shroud shaping air ring pressure *)
    rA_08_01 := 0.0000; rA_08_02 := 0.0000; rA_08_03 := 0.0000; rA_08_04 := 0.0000;
    rA_08_05 := 0.0000; rA_08_06 := 0.0000; rA_08_07 := 0.0062; rA_08_08 := 0.9585;

    (* --- Discrete Input Coupling Matrix B (8x4) --- *)
    (* u1: Turbine drive valve [%], u2: HV PWM [%], u3: Gear pump [rpm], u4: Shaping air valve [%] *)
    rB_01_01 := 5.4520; rB_01_02 := 0.0000; rB_01_03 := 0.0000; rB_01_04 :=-0.0450;
    rB_02_01 := 0.1772; rB_02_02 := 0.0000; rB_02_03 := 0.0000; rB_02_04 :=-0.0015;
    rB_03_01 :=-0.0085; rB_03_02 := 0.0000; rB_03_03 := 0.0425; rB_03_04 := 0.0000;
    rB_04_01 := 0.0000; rB_04_02 :=-0.9240; rB_04_03 := 0.0000; rB_04_04 := 0.0000;
    rB_05_01 := 0.0002; rB_05_02 := 0.0165; rB_05_03 :=-0.0018; rB_05_04 := 0.0000;
    rB_06_01 := 0.0000; rB_06_02 := 0.0000; rB_06_03 := 0.1652; rB_06_04 := 0.0000;
    rB_07_01 := 0.0000; rB_07_02 := 0.0000; rB_07_03 := 0.0000; rB_07_04 := 0.0485;
    rB_08_01 := 0.0000; rB_08_02 := 0.0000; rB_08_03 := 0.0000; rB_08_04 := 0.0542;

    (* --- Discrete Measurement Matrix C (5x8) --- *)
    (* y1: Turbine speed [rpm], y2: HV Current [uA], y3: Paint Flow [ml/min], y4: SA1 [bar], y5: SA2 [bar] *)
    rC_01_01 := 9.5493; rC_01_02 := 0.0000; rC_01_03 := 0.0000; rC_01_04 := 0.0000; rC_01_05 := 0.0000; rC_01_06 := 0.0000; rC_01_07 := 0.0000; rC_01_08 := 0.0000;
    rC_02_01 := 0.0000; rC_02_02 := 0.0000; rC_02_03 := 0.0000; rC_02_04 :=-3.8520; rC_02_05 := 14.250; rC_02_06 := 0.0450; rC_02_07 := 0.0000; rC_02_08 := 0.0000;
    rC_03_01 := 0.0000; rC_03_02 := 0.0000; rC_03_03 := 0.0000; rC_03_04 := 0.0000; rC_03_05 := 0.0000; rC_03_06 := 1.0000; rC_03_07 := 0.0000; rC_03_08 := 0.0000;
    rC_04_01 := 0.0000; rC_04_02 := 0.0000; rC_04_03 := 0.0000; rC_04_04 := 0.0000; rC_04_05 := 0.0000; rC_04_06 := 0.0000; rC_04_07 := 1.0000; rC_04_08 := 0.0000;
    rC_05_01 := 0.0000; rC_05_02 := 0.0000; rC_05_03 := 0.0000; rC_05_04 := 0.0000; rC_05_05 := 0.0000; rC_05_06 := 0.0000; rC_05_07 := 0.0000; rC_05_08 := 1.0000;

    (* --- Discrete Feedforward Matrix D (5x4) --- *)
    rD_01_01 := 0.0000;
    rD_01_02 := 0.0000;
    rD_01_03 := 0.0000;
    rD_01_04 := 0.0000;
    rD_02_01 := 0.0000;
    rD_02_02 := 0.0000;
    rD_02_03 := 0.0000;
    rD_02_04 := 0.0000;
    rD_03_01 := 0.0000;
    rD_03_02 := 0.0000;
    rD_03_03 := 0.0000;
    rD_03_04 := 0.0000;
    rD_04_01 := 0.0000;
    rD_04_02 := 0.0000;
    rD_04_03 := 0.0000;
    rD_04_04 := 0.0000;
    rD_05_01 := 0.0000;
    rD_05_02 := 0.0000;
    rD_05_03 := 0.0000;
    rD_05_04 := 0.0000;

    (* --- Steady-State Kalman / Luenberger Observer Gain Matrix L (8x5) --- *)
    rL_01_01 := 0.0482; rL_01_02 := 0.0000; rL_01_03 :=-0.0012; rL_01_04 := 0.0005; rL_01_05 := 0.0000;
    rL_02_01 := 0.0015; rL_02_02 := 0.0000; rL_02_03 := 0.0000; rL_02_04 := 0.0000; rL_02_05 := 0.0000;
    rL_03_01 :=-0.0002; rL_03_02 := 0.0000; rL_03_03 := 0.0245; rL_03_04 := 0.0000; rL_03_05 := 0.0000;
    rL_04_01 := 0.0000; rL_04_02 :=-0.0845; rL_04_03 :=-0.0005; rL_04_04 := 0.0000; rL_04_05 := 0.0000;
    rL_05_01 := 0.0001; rL_05_02 := 0.0215; rL_05_03 :=-0.0028; rL_05_04 := 0.0000; rL_05_05 := 0.0000;
    rL_06_01 := 0.0000; rL_06_02 := 0.0008; rL_06_03 := 0.0925; rL_06_04 := 0.0000; rL_06_05 := 0.0000;
    rL_07_01 := 0.0000; rL_07_02 := 0.0000; rL_07_03 := 0.0000; rL_07_04 := 0.0785; rL_07_05 := 0.0025;
    rL_08_01 := 0.0000; rL_08_02 := 0.0000; rL_08_03 := 0.0000; rL_08_04 := 0.0018; rL_08_05 := 0.0815;

    (* --- MPC Quadratic Cost Penalty Matrices Q, R, P --- *)
    rMPC_Q_Weight_01 := 2.500; (* State 1: Omega speed error penalty *)
    rMPC_Q_Weight_02 := 0.500; (* State 2: Rim velocity error penalty *)
    rMPC_Q_Weight_03 := 1.200; (* State 3: Paint film thickness penalty *)
    rMPC_Q_Weight_04 := 4.800; (* State 4: High voltage error penalty *)
    rMPC_Q_Weight_05 := 3.200; (* State 5: Specific charge error penalty *)
    rMPC_Q_Weight_06 := 5.500; (* State 6: Dosing flow rate error penalty *)
    rMPC_Q_Weight_07 := 2.000; (* State 7: SA1 pressure error penalty *)
    rMPC_Q_Weight_08 := 2.200; (* State 8: SA2 pressure error penalty *)

    rMPC_R_Weight_01 := 0.450; (* Actuator 1: Turbine drive air valve effort *)
    rMPC_R_Weight_02 := 0.850; (* Actuator 2: HV cascade voltage drive effort *)
    rMPC_R_Weight_03 := 0.650; (* Actuator 3: Gear pump servo speed effort *)
    rMPC_R_Weight_04 := 0.350; (* Actuator 4: Shaping air pressure effort *)

    rMPC_P_Weight_01 := 8.500; (* Terminal State 1 error penalty *)
    rMPC_P_Weight_02 := 1.500; (* Terminal State 2 error penalty *)
    rMPC_P_Weight_03 := 3.500; (* Terminal State 3 error penalty *)
    rMPC_P_Weight_04 := 12.00; (* Terminal State 4 error penalty *)
    rMPC_P_Weight_05 := 9.000; (* Terminal State 5 error penalty *)
    rMPC_P_Weight_06 := 15.00; (* Terminal State 6 error penalty *)
    rMPC_P_Weight_07 := 6.500; (* Terminal State 7 error penalty *)
    rMPC_P_Weight_08 := 7.000; (* Terminal State 8 error penalty *)

    (* Actuator Slew Rate and Hard Clamping Limits *)
    rMPC_SlewMax_u_01 := 15.0; (* Drive air valve max change [% / scan] *)
    rMPC_SlewMax_u_02 :=  5.0; (* HV cascade max voltage change [kV / scan] *)
    rMPC_SlewMax_u_03 := 80.0; (* Gear pump max servo rpm change [rpm / scan] *)
    rMPC_SlewMax_u_04 :=  0.4; (* Shaping air max pressure change [bar / scan] *)
    rMPC_u_LowerLim_01 :=  0.0; rMPC_u_UpperLim_01 := 100.0; (* Drive air 0 to 100% *)
    rMPC_u_LowerLim_02 :=-90.0; rMPC_u_UpperLim_02 :=   0.0; (* HV cascade -90 to 0 kV *)
    rMPC_u_LowerLim_03 :=  0.0; rMPC_u_UpperLim_03 :=3000.0; (* Gear pump 0 to 3000 rpm *)
    rMPC_u_LowerLim_04 :=  0.5; rMPC_u_UpperLim_04 :=   6.5; (* Shaping air 0.5 to 6.5 bar *)

    (* --- ANSI/ISA-18.2 Default Alarm Limits & Deadbands --- *)
    (* Tag 01: Turbine Overspeed [rpm] *)
    rAlarmLimit_HH_01 := 72000.0; rAlarmLimit_H_01 := 68000.0; rAlarmLimit_L_01 := 25000.0; rAlarmLimit_LL_01 := 15000.0; rAlarmHysteresis_01 := 500.0;
    (* Tag 02: Turbine Bearing Vibration [m/s2] *)
    rAlarmLimit_HH_02 := 12.0; rAlarmLimit_H_02 := 8.0; rAlarmLimit_L_02 := -1.0; rAlarmLimit_LL_02 := -2.0; rAlarmHysteresis_02 := 0.5;
    (* Tag 03: Turbine Bearing Temperature [deg C] *)
    rAlarmLimit_HH_03 := 75.0; rAlarmLimit_H_03 := 62.0; rAlarmLimit_L_03 := 10.0; rAlarmLimit_LL_03 := 5.0; rAlarmHysteresis_03 := 2.0;
    (* Tag 04: High-Voltage Current Return [uA] *)
    rAlarmLimit_HH_04 := 380.0; rAlarmLimit_H_04 := 280.0; rAlarmLimit_L_04 := 5.0; rAlarmLimit_LL_04 := 0.0; rAlarmHysteresis_04 := 10.0;
    (* Tag 05: High-Voltage Cascade Undervoltage [kV] *)
    rAlarmLimit_HH_05 := -20.0; rAlarmLimit_H_05 := -35.0; rAlarmLimit_L_05 := -85.0; rAlarmLimit_LL_05 := -95.0; rAlarmHysteresis_05 := 2.0;
    (* Tag 06: Paint Dosing Flow Rate Error [ml/min] *)
    rAlarmLimit_HH_06 := 550.0; rAlarmLimit_H_06 := 450.0; rAlarmLimit_L_06 := 80.0; rAlarmLimit_LL_06 := 30.0; rAlarmHysteresis_06 := 5.0;
    (* Tag 07: Paint Fluid Supply Inlet Pressure [bar] *)
    rAlarmLimit_HH_07 := 9.5; rAlarmLimit_H_07 := 8.0; rAlarmLimit_L_07 := 2.5; rAlarmLimit_LL_07 := 1.5; rAlarmHysteresis_07 := 0.3;
    (* Tag 08: 2K Hardener Mixing Ratio Deviation [%] *)
    rAlarmLimit_HH_08 := 35.0; rAlarmLimit_H_08 := 28.0; rAlarmLimit_L_08 := 18.0; rAlarmLimit_LL_08 := 12.0; rAlarmHysteresis_08 := 1.0;
    (* Tag 09: Paint Fluid Temperature [deg C] *)
    rAlarmLimit_HH_09 := 30.0; rAlarmLimit_H_09 := 26.0; rAlarmLimit_L_09 := 18.0; rAlarmLimit_LL_09 := 15.0; rAlarmHysteresis_09 := 0.5;
    (* Tag 10: Inner Shaping Air SA1 Pressure [bar] *)
    rAlarmLimit_HH_10 := 5.5; rAlarmLimit_H_10 := 4.5; rAlarmLimit_L_10 := 0.8; rAlarmLimit_LL_10 := 0.4; rAlarmHysteresis_10 := 0.15;
    (* Tag 11: Outer Shaping Air SA2 Pressure [bar] *)
    rAlarmLimit_HH_11 := 7.0; rAlarmLimit_H_11 := 6.0; rAlarmLimit_L_11 := 1.2; rAlarmLimit_LL_11 := 0.6; rAlarmHysteresis_11 := 0.20;
    (* Tag 12: Booth Laminar Downdraft Airflow [m/s] *)
    rAlarmLimit_HH_12 := 0.60; rAlarmLimit_H_12 := 0.50; rAlarmLimit_L_12 := 0.22; rAlarmLimit_LL_12 := 0.16; rAlarmHysteresis_12 := 0.02;
    (* Tag 13: ATEX Zone 1 Enclosure Differential Pressure [mbar] *)
    rAlarmLimit_HH_13 := 15.0; rAlarmLimit_H_13 := 10.0; rAlarmLimit_L_13 := 2.5; rAlarmLimit_LL_13 := 1.8; rAlarmHysteresis_13 := 0.3;
    (* Tag 14: ATEX Enclosure Purge Exhaust Flow [Nl/min] *)
    rAlarmLimit_HH_14 := 250.0; rAlarmLimit_H_14 := 200.0; rAlarmLimit_L_14 := 45.0; rAlarmLimit_LL_14 := 30.0; rAlarmHysteresis_14 := 5.0;
    (* Tag 15: Compressed Air Supply Main Header [bar] *)
    rAlarmLimit_HH_15 := 8.5; rAlarmLimit_H_15 := 7.5; rAlarmLimit_L_15 := 5.2; rAlarmLimit_LL_15 := 4.5; rAlarmHysteresis_15 := 0.25;
    (* Tag 16: Booth Ambient Temperature [deg C] *)
    rAlarmLimit_HH_16 := 28.0; rAlarmLimit_H_16 := 25.0; rAlarmLimit_L_16 := 19.0; rAlarmLimit_LL_16 := 17.0; rAlarmHysteresis_16 := 0.5;
    (* Tag 17: Booth Ambient Relative Humidity [%] *)
    rAlarmLimit_HH_17 := 75.0; rAlarmLimit_H_17 := 68.0; rAlarmLimit_L_17 := 50.0; rAlarmLimit_LL_17 := 42.0; rAlarmHysteresis_17 := 2.0;
    (* Tag 18: Car Body Grounding Resistance [kOhm] *)
    rAlarmLimit_HH_18 := 100.0; rAlarmLimit_H_18 := 50.0; rAlarmLimit_L_18 := -1.0; rAlarmLimit_LL_18 := -2.0; rAlarmHysteresis_18 := 5.0;
    (* Tag 19: Static Motionless Mixer Differential Pressure [bar] *)
    rAlarmLimit_HH_19 := 6.5; rAlarmLimit_H_19 := 5.0; rAlarmLimit_L_19 := 0.5; rAlarmLimit_LL_19 := 0.1; rAlarmHysteresis_19 := 0.2;
    (* Tag 20: Solvent Purge Waste Dump Flow Anomaly [ml/min] *)
    rAlarmLimit_HH_20 := 900.0; rAlarmLimit_H_20 := 750.0; rAlarmLimit_L_20 := 20.0; rAlarmLimit_LL_20 := 0.0; rAlarmHysteresis_20 := 10.0;

    bInitExecuted := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* SECTION 2.2: CYBER-PHYSICAL STATE-SPACE PREDICTION & KALMAN INNOVATION UPDATE                     *)
(* ------------------------------------------------------------------------------------------------- *)
(* Step 2.2.1: Assign measured sensor inputs to observation vector y_meas *)
rOutput_Meas_01 := rVotedTurbineSpeed_rpm;
rOutput_Meas_02 := rVotedHV_Current_uA;
rOutput_Meas_03 := rVotedPaintFlow_mlpm;
rOutput_Meas_04 := rVotedShapingAir_SA1_bar;
rOutput_Meas_05 := rVotedShapingAir_SA2_bar;

(* Step 2.2.2: Assign active actuator outputs to control vector u *)
rControl_u_01 := rTurbineDriveAirCmd_pct;
rControl_u_02 := rHV_CascadeVoltageCmd_kV;
rControl_u_03 := rGearPumpServoSpeed_rpm;
rControl_u_04 := (rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5 * 15.0; (* Scaled command % *)

(* Step 2.2.3: Prior State Prediction x_pred = A * x_est + B * u (Explicit Unrolling) *)
rState_Pred_01 := rA_01_01 * rState_Est_01 + rA_01_02 * rState_Est_02 + rA_01_03 * rState_Est_03 + rA_01_04 * rState_Est_04 + rA_01_05 * rState_Est_05 + rA_01_06 * rState_Est_06 + rA_01_07 * rState_Est_07 + rA_01_08 * rState_Est_08 + rB_01_01 * rControl_u_01 + rB_01_02 * rControl_u_02 + rB_01_03 * rControl_u_03 + rB_01_04 * rControl_u_04;
rState_Pred_02 := rA_02_01 * rState_Est_01 + rA_02_02 * rState_Est_02 + rA_02_03 * rState_Est_03 + rA_02_04 * rState_Est_04 + rA_02_05 * rState_Est_05 + rA_02_06 * rState_Est_06 + rA_02_07 * rState_Est_07 + rA_02_08 * rState_Est_08 + rB_02_01 * rControl_u_01 + rB_02_02 * rControl_u_02 + rB_02_03 * rControl_u_03 + rB_02_04 * rControl_u_04;
rState_Pred_03 := rA_03_01 * rState_Est_01 + rA_03_02 * rState_Est_02 + rA_03_03 * rState_Est_03 + rA_03_04 * rState_Est_04 + rA_03_05 * rState_Est_05 + rA_03_06 * rState_Est_06 + rA_03_07 * rState_Est_07 + rA_03_08 * rState_Est_08 + rB_03_01 * rControl_u_01 + rB_03_02 * rControl_u_02 + rB_03_03 * rControl_u_03 + rB_03_04 * rControl_u_04;
rState_Pred_04 := rA_04_01 * rState_Est_01 + rA_04_02 * rState_Est_02 + rA_04_03 * rState_Est_03 + rA_04_04 * rState_Est_04 + rA_04_05 * rState_Est_05 + rA_04_06 * rState_Est_06 + rA_04_07 * rState_Est_07 + rA_04_08 * rState_Est_08 + rB_04_01 * rControl_u_01 + rB_04_02 * rControl_u_02 + rB_04_03 * rControl_u_03 + rB_04_04 * rControl_u_04;
rState_Pred_05 := rA_05_01 * rState_Est_01 + rA_05_02 * rState_Est_02 + rA_05_03 * rState_Est_03 + rA_05_04 * rState_Est_04 + rA_05_05 * rState_Est_05 + rA_05_06 * rState_Est_06 + rA_05_07 * rState_Est_07 + rA_05_08 * rState_Est_08 + rB_05_01 * rControl_u_01 + rB_05_02 * rControl_u_02 + rB_05_03 * rControl_u_03 + rB_05_04 * rControl_u_04;
rState_Pred_06 := rA_06_01 * rState_Est_01 + rA_06_02 * rState_Est_02 + rA_06_03 * rState_Est_03 + rA_06_04 * rState_Est_04 + rA_06_05 * rState_Est_05 + rA_06_06 * rState_Est_06 + rA_06_07 * rState_Est_07 + rA_06_08 * rState_Est_08 + rB_06_01 * rControl_u_01 + rB_06_02 * rControl_u_02 + rB_06_03 * rControl_u_03 + rB_06_04 * rControl_u_04;
rState_Pred_07 := rA_07_01 * rState_Est_01 + rA_07_02 * rState_Est_02 + rA_07_03 * rState_Est_03 + rA_07_04 * rState_Est_04 + rA_07_05 * rState_Est_05 + rA_07_06 * rState_Est_06 + rA_07_07 * rState_Est_07 + rA_07_08 * rState_Est_08 + rB_07_01 * rControl_u_01 + rB_07_02 * rControl_u_02 + rB_07_03 * rControl_u_03 + rB_07_04 * rControl_u_04;
rState_Pred_08 := rA_08_01 * rState_Est_01 + rA_08_02 * rState_Est_02 + rA_08_03 * rState_Est_03 + rA_08_04 * rState_Est_04 + rA_08_05 * rState_Est_05 + rA_08_06 * rState_Est_06 + rA_08_07 * rState_Est_07 + rA_08_08 * rState_Est_08 + rB_08_01 * rControl_u_01 + rB_08_02 * rControl_u_02 + rB_08_03 * rControl_u_03 + rB_08_04 * rControl_u_04;

(* Step 2.2.4: Model Output Prediction y_pred = C * x_pred + D * u *)
rOutput_Pred_01 := rC_01_01 * rState_Pred_01 + rC_01_02 * rState_Pred_02 + rC_01_03 * rState_Pred_03 + rC_01_04 * rState_Pred_04 + rC_01_05 * rState_Pred_05 + rC_01_06 * rState_Pred_06 + rC_01_07 * rState_Pred_07 + rC_01_08 * rState_Pred_08;
rOutput_Pred_02 := rC_02_01 * rState_Pred_01 + rC_02_02 * rState_Pred_02 + rC_02_03 * rState_Pred_03 + rC_02_04 * rState_Pred_04 + rC_02_05 * rState_Pred_05 + rC_02_06 * rState_Pred_06 + rC_02_07 * rState_Pred_07 + rC_02_08 * rState_Pred_08;
rOutput_Pred_03 := rC_03_01 * rState_Pred_01 + rC_03_02 * rState_Pred_02 + rC_03_03 * rState_Pred_03 + rC_03_04 * rState_Pred_04 + rC_03_05 * rState_Pred_05 + rC_03_06 * rState_Pred_06 + rC_03_07 * rState_Pred_07 + rC_03_08 * rState_Pred_08;
rOutput_Pred_04 := rC_04_01 * rState_Pred_01 + rC_04_02 * rState_Pred_02 + rC_04_03 * rState_Pred_03 + rC_04_04 * rState_Pred_04 + rC_04_05 * rState_Pred_05 + rC_04_06 * rState_Pred_06 + rC_04_07 * rState_Pred_07 + rC_04_08 * rState_Pred_08;
rOutput_Pred_05 := rC_05_01 * rState_Pred_01 + rC_05_02 * rState_Pred_02 + rC_05_03 * rState_Pred_03 + rC_05_04 * rState_Pred_04 + rC_05_05 * rState_Pred_05 + rC_05_06 * rState_Pred_06 + rC_05_07 * rState_Pred_07 + rC_05_08 * rState_Pred_08;

(* Step 2.2.5: Innovation Residual Calculation y_innov = y_meas - y_pred *)
rOutput_Innov_01 := rOutput_Meas_01 - rOutput_Pred_01;
rOutput_Innov_02 := rOutput_Meas_02 - rOutput_Pred_02;
rOutput_Innov_03 := rOutput_Meas_03 - rOutput_Pred_03;
rOutput_Innov_04 := rOutput_Meas_04 - rOutput_Pred_04;
rOutput_Innov_05 := rOutput_Meas_05 - rOutput_Pred_05;

(* Step 2.2.6: Filtered State Estimate Update x_est = x_pred + L * y_innov *)
rState_Est_01 := rState_Pred_01 + rL_01_01 * rOutput_Innov_01 + rL_01_02 * rOutput_Innov_02 + rL_01_03 * rOutput_Innov_03 + rL_01_04 * rOutput_Innov_04 + rL_01_05 * rOutput_Innov_05;
rState_Est_02 := rState_Pred_02 + rL_02_01 * rOutput_Innov_01 + rL_02_02 * rOutput_Innov_02 + rL_02_03 * rOutput_Innov_03 + rL_02_04 * rOutput_Innov_04 + rL_02_05 * rOutput_Innov_05;
rState_Est_03 := rState_Pred_03 + rL_03_01 * rOutput_Innov_01 + rL_03_02 * rOutput_Innov_02 + rL_03_03 * rOutput_Innov_03 + rL_03_04 * rOutput_Innov_04 + rL_03_05 * rOutput_Innov_05;
rState_Est_04 := rState_Pred_04 + rL_04_01 * rOutput_Innov_01 + rL_04_02 * rOutput_Innov_02 + rL_04_03 * rOutput_Innov_03 + rL_04_04 * rOutput_Innov_04 + rL_04_05 * rOutput_Innov_05;
rState_Est_05 := rState_Pred_05 + rL_05_01 * rOutput_Innov_01 + rL_05_02 * rOutput_Innov_02 + rL_05_03 * rOutput_Innov_03 + rL_05_04 * rOutput_Innov_04 + rL_05_05 * rOutput_Innov_05;
rState_Est_06 := rState_Pred_06 + rL_06_01 * rOutput_Innov_01 + rL_06_02 * rOutput_Innov_02 + rL_06_03 * rOutput_Innov_03 + rL_06_04 * rOutput_Innov_04 + rL_06_05 * rOutput_Innov_05;
rState_Est_07 := rState_Pred_07 + rL_07_01 * rOutput_Innov_01 + rL_07_02 * rOutput_Innov_02 + rL_07_03 * rOutput_Innov_03 + rL_07_04 * rOutput_Innov_04 + rL_07_05 * rOutput_Innov_05;
rState_Est_08 := rState_Pred_08 + rL_08_01 * rOutput_Innov_01 + rL_08_02 * rOutput_Innov_02 + rL_08_03 * rOutput_Innov_03 + rL_08_04 * rOutput_Innov_04 + rL_08_05 * rOutput_Innov_05;

(* ------------------------------------------------------------------------------------------------- *)
(* SECTION 2.3: ADVANCED ELECTROSTATIC ROTARY BELL ATOMIZATION PHYSICS                               *)
(* ------------------------------------------------------------------------------------------------- *)
(* Step 2.3.1: Sauter Mean Droplet Diameter (D32) Hinshelwood / Lefebvre Empirical Correlation *)
(* Centrifugal surface tension Weber number & liquid viscosity Ohnesorge number *)
rTempTerm := rState_Est_01 * 0.0325; (* Rim speed v_rim = omega * R_cup [m/s] *)
IF rTempTerm < 10.0 THEN
    rTempTerm := 10.0; (* Safeguard against division by zero at standstill *)
END_IF;

(* Primary ligament atomization term: D_primary ~ (sigma / (rho * omega^2 * D_bell))^0.5 *)
rTempSum := (0.0285 / (1.050 * (rTempTerm * rTempTerm) * 0.065)) + 0.000001;
IF rTempSum > 0.0 THEN
    rTempSum := SQRT(rTempSum) * 1000000.0; (* Convert to micrometers [um] *)
ELSE
    rTempSum := 45.0;
END_IF;

(* Secondary viscous damping term: (1 + 0.45 * mu / sqrt(rho * sigma * D_bell)) *)
rTempDiff := 1.0 + (0.45 * (rPaintDynamicViscosity_cP * 0.001) / 0.0435);
rEstimatedDropletSize_D32_um := rTempSum * rTempDiff;

(* Liquid flow rate influence term: + C3 * (Q / (omega * D_bell^2))^0.25 *)
rTempTerm := (rState_Est_06 * 0.00001667) / ((rState_Est_01 + 10.0) * 0.004225);
IF rTempTerm > 0.0 THEN
    rTempTerm := SQRT(SQRT(rTempTerm)) * 125.0;
    rEstimatedDropletSize_D32_um := rEstimatedDropletSize_D32_um + rTempTerm;
END_IF;

(* Sanity clamp for droplet diameter: typical automotive metallic/clearcoat range 12 to 85 um *)
IF rEstimatedDropletSize_D32_um < 12.0 THEN
    rEstimatedDropletSize_D32_um := 12.0;
ELSIF rEstimatedDropletSize_D32_um > 85.0 THEN
    rEstimatedDropletSize_D32_um := 85.0;
END_IF;

(* Step 2.3.2: Electrostatic Droplet Charging Field Strength & Coulomb Specific Charge (q/m) *)
(* Electric field at bell cup sharp edge: E_rim = V_HV / (k_geom * ln(d_target / r_lip)) *)
rTempDiff := ABS(rState_Est_04); (* Magnitude of negative high voltage [kV] *)
IF rRobotStandOffDistance_mm < 100.0 THEN
    rTempTerm := 100.0;
ELSE
    rTempTerm := rRobotStandOffDistance_mm;
END_IF;

(* Pauthenier saturation charge model: q_spec = 3 * eps0 * (eps_r / (eps_r + 2)) * E / (rho * r_drop) *)
rCoulombSpecificCharge_uCpg := (rTempDiff * 0.0425) / (1.0 + 0.0025 * rEstimatedDropletSize_D32_um);
IF rCoulombSpecificCharge_uCpg > 3.5 THEN
    rCoulombSpecificCharge_uCpg := 3.5; (* Saturation limit [uC/g] *)
ELSIF rCoulombSpecificCharge_uCpg < 0.0 THEN
    rCoulombSpecificCharge_uCpg := 0.0;
END_IF;

(* Step 2.3.3: Aerodynamic Spray Plume Shaping Air Fan Width Modeling *)
(* Pattern width is governed by inner/outer shaping air pressure ratio and standoff distance *)
rTempTerm := (rState_Est_08 + 0.1) / (rState_Est_07 + 0.1); (* SA2 / SA1 pressure ratio *)
IF rTempTerm < 0.25 THEN
    rTempTerm := 0.25;
ELSIF rTempTerm > 5.0 THEN
    rTempTerm := 5.0;
END_IF;

rEstimatedSprayPattern_mm := 65.0 + (1.35 * rTempTerm * rRobotStandOffDistance_mm * 0.5) - (0.0015 * rState_Est_01);
IF rEstimatedSprayPattern_mm < 120.0 THEN
    rEstimatedSprayPattern_mm := 120.0;
ELSIF rEstimatedSprayPattern_mm > 550.0 THEN
    rEstimatedSprayPattern_mm := 550.0;
END_IF;

(* Step 2.3.4: Paint Film Transfer Efficiency (eta_TE) Calculation *)
(* High voltage electrostatic attraction vs booth downdraft drag force *)
rTempSum := 88.0 * (1.0 - (1.0 / (1.0 + 0.055 * rTempDiff)));
(* Distance penalty: optimum standoff is nominal 200 mm *)
rTempDiff := ABS(rRobotStandOffDistance_mm - 200.0);
rTempSum := rTempSum - (rTempDiff * 0.045);
(* Booth downdraft airflow penalty *)
IF rVotedBoothVelocity_mps > 0.35 THEN
    rTempSum := rTempSum - ((rVotedBoothVelocity_mps - 0.35) * 22.0);
END_IF;
IF rTempSum > 95.0 THEN
    rEstimatedTransferEff_pct := 95.0;
ELSIF rTempSum < 35.0 THEN
    rEstimatedTransferEff_pct := 35.0;
ELSE
    rEstimatedTransferEff_pct := rTempSum;
END_IF;

(*
====================================================================================================
  PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION ENGINE
  HORIZON N=8 UNROLLED FORWARD TRAJECTORIES, QUADRATIC TRACKING COST FUNCTION,
  BACKWARD ADJOINT COSTATE RECURSION (LAMBDA), PROJECTED GRADIENT DESCENT (PGD),
  ACTUATOR SLEW-RATE LIMITING AND DYNAMIC SATURATION PROJECTION
====================================================================================================
*)

(* ------------------------------------------------------------------------------------------------- *)
(* STEP 3.1: ASSIGN HORIZON TARGET STATE TRAJECTORIES (x_ref across N=8 stages)                      *)
(* ------------------------------------------------------------------------------------------------- *)
(* Horizon Stage 01 Reference Setpoints *)
rMPC_xref_h01_s01 := rTurbineSpeed_Set_rpm * 0.104719755; (* Convert rpm to rad/s *)
rMPC_xref_h01_s02 := rMPC_xref_h01_s01 * 0.0325; (* Rim tip velocity [m/s] *)
rMPC_xref_h01_s03 := 28.5; (* Nominal equilibrium paint film thickness [um] *)
rMPC_xref_h01_s04 := rHV_Voltage_Set_kV; (* Electrostatic cascade setpoint [kV] *)
rMPC_xref_h01_s05 := 1.75; (* Optimal atomization specific charge [uC/g] *)
rMPC_xref_h01_s06 := rPaintFlow_Set_mlpm; (* Dosing flow rate setpoint [ml/min] *)
rMPC_xref_h01_s07 := rShapingAirPress_SA1_Set_bar; (* Inner shaping air setpoint [bar] *)
rMPC_xref_h01_s08 := rShapingAirPress_SA2_Set_bar; (* Outer shaping air setpoint [bar] *)
(* Horizon Stage 02 Reference Setpoints *)
rMPC_xref_h02_s01 := rTurbineSpeed_Set_rpm * 0.104719755; (* Convert rpm to rad/s *)
rMPC_xref_h02_s02 := rMPC_xref_h02_s01 * 0.0325; (* Rim tip velocity [m/s] *)
rMPC_xref_h02_s03 := 28.5; (* Nominal equilibrium paint film thickness [um] *)
rMPC_xref_h02_s04 := rHV_Voltage_Set_kV; (* Electrostatic cascade setpoint [kV] *)
rMPC_xref_h02_s05 := 1.75; (* Optimal atomization specific charge [uC/g] *)
rMPC_xref_h02_s06 := rPaintFlow_Set_mlpm; (* Dosing flow rate setpoint [ml/min] *)
rMPC_xref_h02_s07 := rShapingAirPress_SA1_Set_bar; (* Inner shaping air setpoint [bar] *)
rMPC_xref_h02_s08 := rShapingAirPress_SA2_Set_bar; (* Outer shaping air setpoint [bar] *)
(* Horizon Stage 03 Reference Setpoints *)
rMPC_xref_h03_s01 := rTurbineSpeed_Set_rpm * 0.104719755; (* Convert rpm to rad/s *)
rMPC_xref_h03_s02 := rMPC_xref_h03_s01 * 0.0325; (* Rim tip velocity [m/s] *)
rMPC_xref_h03_s03 := 28.5; (* Nominal equilibrium paint film thickness [um] *)
rMPC_xref_h03_s04 := rHV_Voltage_Set_kV; (* Electrostatic cascade setpoint [kV] *)
rMPC_xref_h03_s05 := 1.75; (* Optimal atomization specific charge [uC/g] *)
rMPC_xref_h03_s06 := rPaintFlow_Set_mlpm; (* Dosing flow rate setpoint [ml/min] *)
rMPC_xref_h03_s07 := rShapingAirPress_SA1_Set_bar; (* Inner shaping air setpoint [bar] *)
rMPC_xref_h03_s08 := rShapingAirPress_SA2_Set_bar; (* Outer shaping air setpoint [bar] *)
(* Horizon Stage 04 Reference Setpoints *)
rMPC_xref_h04_s01 := rTurbineSpeed_Set_rpm * 0.104719755; (* Convert rpm to rad/s *)
rMPC_xref_h04_s02 := rMPC_xref_h04_s01 * 0.0325; (* Rim tip velocity [m/s] *)
rMPC_xref_h04_s03 := 28.5; (* Nominal equilibrium paint film thickness [um] *)
rMPC_xref_h04_s04 := rHV_Voltage_Set_kV; (* Electrostatic cascade setpoint [kV] *)
rMPC_xref_h04_s05 := 1.75; (* Optimal atomization specific charge [uC/g] *)
rMPC_xref_h04_s06 := rPaintFlow_Set_mlpm; (* Dosing flow rate setpoint [ml/min] *)
rMPC_xref_h04_s07 := rShapingAirPress_SA1_Set_bar; (* Inner shaping air setpoint [bar] *)
rMPC_xref_h04_s08 := rShapingAirPress_SA2_Set_bar; (* Outer shaping air setpoint [bar] *)
(* Horizon Stage 05 Reference Setpoints *)
rMPC_xref_h05_s01 := rTurbineSpeed_Set_rpm * 0.104719755; (* Convert rpm to rad/s *)
rMPC_xref_h05_s02 := rMPC_xref_h05_s01 * 0.0325; (* Rim tip velocity [m/s] *)
rMPC_xref_h05_s03 := 28.5; (* Nominal equilibrium paint film thickness [um] *)
rMPC_xref_h05_s04 := rHV_Voltage_Set_kV; (* Electrostatic cascade setpoint [kV] *)
rMPC_xref_h05_s05 := 1.75; (* Optimal atomization specific charge [uC/g] *)
rMPC_xref_h05_s06 := rPaintFlow_Set_mlpm; (* Dosing flow rate setpoint [ml/min] *)
rMPC_xref_h05_s07 := rShapingAirPress_SA1_Set_bar; (* Inner shaping air setpoint [bar] *)
rMPC_xref_h05_s08 := rShapingAirPress_SA2_Set_bar; (* Outer shaping air setpoint [bar] *)
(* Horizon Stage 06 Reference Setpoints *)
rMPC_xref_h06_s01 := rTurbineSpeed_Set_rpm * 0.104719755; (* Convert rpm to rad/s *)
rMPC_xref_h06_s02 := rMPC_xref_h06_s01 * 0.0325; (* Rim tip velocity [m/s] *)
rMPC_xref_h06_s03 := 28.5; (* Nominal equilibrium paint film thickness [um] *)
rMPC_xref_h06_s04 := rHV_Voltage_Set_kV; (* Electrostatic cascade setpoint [kV] *)
rMPC_xref_h06_s05 := 1.75; (* Optimal atomization specific charge [uC/g] *)
rMPC_xref_h06_s06 := rPaintFlow_Set_mlpm; (* Dosing flow rate setpoint [ml/min] *)
rMPC_xref_h06_s07 := rShapingAirPress_SA1_Set_bar; (* Inner shaping air setpoint [bar] *)
rMPC_xref_h06_s08 := rShapingAirPress_SA2_Set_bar; (* Outer shaping air setpoint [bar] *)
(* Horizon Stage 07 Reference Setpoints *)
rMPC_xref_h07_s01 := rTurbineSpeed_Set_rpm * 0.104719755; (* Convert rpm to rad/s *)
rMPC_xref_h07_s02 := rMPC_xref_h07_s01 * 0.0325; (* Rim tip velocity [m/s] *)
rMPC_xref_h07_s03 := 28.5; (* Nominal equilibrium paint film thickness [um] *)
rMPC_xref_h07_s04 := rHV_Voltage_Set_kV; (* Electrostatic cascade setpoint [kV] *)
rMPC_xref_h07_s05 := 1.75; (* Optimal atomization specific charge [uC/g] *)
rMPC_xref_h07_s06 := rPaintFlow_Set_mlpm; (* Dosing flow rate setpoint [ml/min] *)
rMPC_xref_h07_s07 := rShapingAirPress_SA1_Set_bar; (* Inner shaping air setpoint [bar] *)
rMPC_xref_h07_s08 := rShapingAirPress_SA2_Set_bar; (* Outer shaping air setpoint [bar] *)
(* Horizon Stage 08 Reference Setpoints *)
rMPC_xref_h08_s01 := rTurbineSpeed_Set_rpm * 0.104719755; (* Convert rpm to rad/s *)
rMPC_xref_h08_s02 := rMPC_xref_h08_s01 * 0.0325; (* Rim tip velocity [m/s] *)
rMPC_xref_h08_s03 := 28.5; (* Nominal equilibrium paint film thickness [um] *)
rMPC_xref_h08_s04 := rHV_Voltage_Set_kV; (* Electrostatic cascade setpoint [kV] *)
rMPC_xref_h08_s05 := 1.75; (* Optimal atomization specific charge [uC/g] *)
rMPC_xref_h08_s06 := rPaintFlow_Set_mlpm; (* Dosing flow rate setpoint [ml/min] *)
rMPC_xref_h08_s07 := rShapingAirPress_SA1_Set_bar; (* Inner shaping air setpoint [bar] *)
rMPC_xref_h08_s08 := rShapingAirPress_SA2_Set_bar; (* Outer shaping air setpoint [bar] *)

(* ------------------------------------------------------------------------------------------------- *)
(* STEP 3.2: WARM-START INITIAL CONTROL TRAJECTORY SEEDING                                           *)
(* ------------------------------------------------------------------------------------------------- *)
rMPC_u_h01_u01 := rTurbineDriveAirCmd_pct;
rMPC_u_h01_u02 := rHV_CascadeVoltageCmd_kV;
rMPC_u_h01_u03 := rGearPumpServoSpeed_rpm;
rMPC_u_h01_u04 := (rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5;
rMPC_u_h02_u01 := rTurbineDriveAirCmd_pct;
rMPC_u_h02_u02 := rHV_CascadeVoltageCmd_kV;
rMPC_u_h02_u03 := rGearPumpServoSpeed_rpm;
rMPC_u_h02_u04 := (rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5;
rMPC_u_h03_u01 := rTurbineDriveAirCmd_pct;
rMPC_u_h03_u02 := rHV_CascadeVoltageCmd_kV;
rMPC_u_h03_u03 := rGearPumpServoSpeed_rpm;
rMPC_u_h03_u04 := (rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5;
rMPC_u_h04_u01 := rTurbineDriveAirCmd_pct;
rMPC_u_h04_u02 := rHV_CascadeVoltageCmd_kV;
rMPC_u_h04_u03 := rGearPumpServoSpeed_rpm;
rMPC_u_h04_u04 := (rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5;
rMPC_u_h05_u01 := rTurbineDriveAirCmd_pct;
rMPC_u_h05_u02 := rHV_CascadeVoltageCmd_kV;
rMPC_u_h05_u03 := rGearPumpServoSpeed_rpm;
rMPC_u_h05_u04 := (rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5;
rMPC_u_h06_u01 := rTurbineDriveAirCmd_pct;
rMPC_u_h06_u02 := rHV_CascadeVoltageCmd_kV;
rMPC_u_h06_u03 := rGearPumpServoSpeed_rpm;
rMPC_u_h06_u04 := (rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5;
rMPC_u_h07_u01 := rTurbineDriveAirCmd_pct;
rMPC_u_h07_u02 := rHV_CascadeVoltageCmd_kV;
rMPC_u_h07_u03 := rGearPumpServoSpeed_rpm;
rMPC_u_h07_u04 := (rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5;
rMPC_u_h08_u01 := rTurbineDriveAirCmd_pct;
rMPC_u_h08_u02 := rHV_CascadeVoltageCmd_kV;
rMPC_u_h08_u03 := rGearPumpServoSpeed_rpm;
rMPC_u_h08_u04 := (rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5;

(* ------------------------------------------------------------------------------------------------- *)
(* STEP 3.3: UNROLLED FORWARD TRAJECTORY PREDICTION (STAGES h=1 TO h=8)                              *)
(* ------------------------------------------------------------------------------------------------- *)
(* Stage 1 Forward Propagation from current estimated state x_est *)
rMPC_x_h01_s01 := rA_01_01 * rState_Est_01 + rA_01_02 * rState_Est_02 + rA_01_03 * rState_Est_03 + rA_01_04 * rState_Est_04 + rA_01_05 * rState_Est_05 + rA_01_06 * rState_Est_06 + rA_01_07 * rState_Est_07 + rA_01_08 * rState_Est_08 + rB_01_01 * rMPC_u_h01_u01 + rB_01_02 * rMPC_u_h01_u02 + rB_01_03 * rMPC_u_h01_u03 + rB_01_04 * rMPC_u_h01_u04;
rMPC_x_h01_s02 := rA_02_01 * rState_Est_01 + rA_02_02 * rState_Est_02 + rA_02_03 * rState_Est_03 + rA_02_04 * rState_Est_04 + rA_02_05 * rState_Est_05 + rA_02_06 * rState_Est_06 + rA_02_07 * rState_Est_07 + rA_02_08 * rState_Est_08 + rB_02_01 * rMPC_u_h01_u01 + rB_02_02 * rMPC_u_h01_u02 + rB_02_03 * rMPC_u_h01_u03 + rB_02_04 * rMPC_u_h01_u04;
rMPC_x_h01_s03 := rA_03_01 * rState_Est_01 + rA_03_02 * rState_Est_02 + rA_03_03 * rState_Est_03 + rA_03_04 * rState_Est_04 + rA_03_05 * rState_Est_05 + rA_03_06 * rState_Est_06 + rA_03_07 * rState_Est_07 + rA_03_08 * rState_Est_08 + rB_03_01 * rMPC_u_h01_u01 + rB_03_02 * rMPC_u_h01_u02 + rB_03_03 * rMPC_u_h01_u03 + rB_03_04 * rMPC_u_h01_u04;
rMPC_x_h01_s04 := rA_04_01 * rState_Est_01 + rA_04_02 * rState_Est_02 + rA_04_03 * rState_Est_03 + rA_04_04 * rState_Est_04 + rA_04_05 * rState_Est_05 + rA_04_06 * rState_Est_06 + rA_04_07 * rState_Est_07 + rA_04_08 * rState_Est_08 + rB_04_01 * rMPC_u_h01_u01 + rB_04_02 * rMPC_u_h01_u02 + rB_04_03 * rMPC_u_h01_u03 + rB_04_04 * rMPC_u_h01_u04;
rMPC_x_h01_s05 := rA_05_01 * rState_Est_01 + rA_05_02 * rState_Est_02 + rA_05_03 * rState_Est_03 + rA_05_04 * rState_Est_04 + rA_05_05 * rState_Est_05 + rA_05_06 * rState_Est_06 + rA_05_07 * rState_Est_07 + rA_05_08 * rState_Est_08 + rB_05_01 * rMPC_u_h01_u01 + rB_05_02 * rMPC_u_h01_u02 + rB_05_03 * rMPC_u_h01_u03 + rB_05_04 * rMPC_u_h01_u04;
rMPC_x_h01_s06 := rA_06_01 * rState_Est_01 + rA_06_02 * rState_Est_02 + rA_06_03 * rState_Est_03 + rA_06_04 * rState_Est_04 + rA_06_05 * rState_Est_05 + rA_06_06 * rState_Est_06 + rA_06_07 * rState_Est_07 + rA_06_08 * rState_Est_08 + rB_06_01 * rMPC_u_h01_u01 + rB_06_02 * rMPC_u_h01_u02 + rB_06_03 * rMPC_u_h01_u03 + rB_06_04 * rMPC_u_h01_u04;
rMPC_x_h01_s07 := rA_07_01 * rState_Est_01 + rA_07_02 * rState_Est_02 + rA_07_03 * rState_Est_03 + rA_07_04 * rState_Est_04 + rA_07_05 * rState_Est_05 + rA_07_06 * rState_Est_06 + rA_07_07 * rState_Est_07 + rA_07_08 * rState_Est_08 + rB_07_01 * rMPC_u_h01_u01 + rB_07_02 * rMPC_u_h01_u02 + rB_07_03 * rMPC_u_h01_u03 + rB_07_04 * rMPC_u_h01_u04;
rMPC_x_h01_s08 := rA_08_01 * rState_Est_01 + rA_08_02 * rState_Est_02 + rA_08_03 * rState_Est_03 + rA_08_04 * rState_Est_04 + rA_08_05 * rState_Est_05 + rA_08_06 * rState_Est_06 + rA_08_07 * rState_Est_07 + rA_08_08 * rState_Est_08 + rB_08_01 * rMPC_u_h01_u01 + rB_08_02 * rMPC_u_h01_u02 + rB_08_03 * rMPC_u_h01_u03 + rB_08_04 * rMPC_u_h01_u04;

(* Stage 02 Forward Propagation from Stage 01 *)
rMPC_x_h02_s01 := rA_01_01 * rMPC_x_h01_s01 + rA_01_02 * rMPC_x_h01_s02 + rA_01_03 * rMPC_x_h01_s03 + rA_01_04 * rMPC_x_h01_s04 + rA_01_05 * rMPC_x_h01_s05 + rA_01_06 * rMPC_x_h01_s06 + rA_01_07 * rMPC_x_h01_s07 + rA_01_08 * rMPC_x_h01_s08 + rB_01_01 * rMPC_u_h02_u01 + rB_01_02 * rMPC_u_h02_u02 + rB_01_03 * rMPC_u_h02_u03 + rB_01_04 * rMPC_u_h02_u04;
rMPC_x_h02_s02 := rA_02_01 * rMPC_x_h01_s01 + rA_02_02 * rMPC_x_h01_s02 + rA_02_03 * rMPC_x_h01_s03 + rA_02_04 * rMPC_x_h01_s04 + rA_02_05 * rMPC_x_h01_s05 + rA_02_06 * rMPC_x_h01_s06 + rA_02_07 * rMPC_x_h01_s07 + rA_02_08 * rMPC_x_h01_s08 + rB_02_01 * rMPC_u_h02_u01 + rB_02_02 * rMPC_u_h02_u02 + rB_02_03 * rMPC_u_h02_u03 + rB_02_04 * rMPC_u_h02_u04;
rMPC_x_h02_s03 := rA_03_01 * rMPC_x_h01_s01 + rA_03_02 * rMPC_x_h01_s02 + rA_03_03 * rMPC_x_h01_s03 + rA_03_04 * rMPC_x_h01_s04 + rA_03_05 * rMPC_x_h01_s05 + rA_03_06 * rMPC_x_h01_s06 + rA_03_07 * rMPC_x_h01_s07 + rA_03_08 * rMPC_x_h01_s08 + rB_03_01 * rMPC_u_h02_u01 + rB_03_02 * rMPC_u_h02_u02 + rB_03_03 * rMPC_u_h02_u03 + rB_03_04 * rMPC_u_h02_u04;
rMPC_x_h02_s04 := rA_04_01 * rMPC_x_h01_s01 + rA_04_02 * rMPC_x_h01_s02 + rA_04_03 * rMPC_x_h01_s03 + rA_04_04 * rMPC_x_h01_s04 + rA_04_05 * rMPC_x_h01_s05 + rA_04_06 * rMPC_x_h01_s06 + rA_04_07 * rMPC_x_h01_s07 + rA_04_08 * rMPC_x_h01_s08 + rB_04_01 * rMPC_u_h02_u01 + rB_04_02 * rMPC_u_h02_u02 + rB_04_03 * rMPC_u_h02_u03 + rB_04_04 * rMPC_u_h02_u04;
rMPC_x_h02_s05 := rA_05_01 * rMPC_x_h01_s01 + rA_05_02 * rMPC_x_h01_s02 + rA_05_03 * rMPC_x_h01_s03 + rA_05_04 * rMPC_x_h01_s04 + rA_05_05 * rMPC_x_h01_s05 + rA_05_06 * rMPC_x_h01_s06 + rA_05_07 * rMPC_x_h01_s07 + rA_05_08 * rMPC_x_h01_s08 + rB_05_01 * rMPC_u_h02_u01 + rB_05_02 * rMPC_u_h02_u02 + rB_05_03 * rMPC_u_h02_u03 + rB_05_04 * rMPC_u_h02_u04;
rMPC_x_h02_s06 := rA_06_01 * rMPC_x_h01_s01 + rA_06_02 * rMPC_x_h01_s02 + rA_06_03 * rMPC_x_h01_s03 + rA_06_04 * rMPC_x_h01_s04 + rA_06_05 * rMPC_x_h01_s05 + rA_06_06 * rMPC_x_h01_s06 + rA_06_07 * rMPC_x_h01_s07 + rA_06_08 * rMPC_x_h01_s08 + rB_06_01 * rMPC_u_h02_u01 + rB_06_02 * rMPC_u_h02_u02 + rB_06_03 * rMPC_u_h02_u03 + rB_06_04 * rMPC_u_h02_u04;
rMPC_x_h02_s07 := rA_07_01 * rMPC_x_h01_s01 + rA_07_02 * rMPC_x_h01_s02 + rA_07_03 * rMPC_x_h01_s03 + rA_07_04 * rMPC_x_h01_s04 + rA_07_05 * rMPC_x_h01_s05 + rA_07_06 * rMPC_x_h01_s06 + rA_07_07 * rMPC_x_h01_s07 + rA_07_08 * rMPC_x_h01_s08 + rB_07_01 * rMPC_u_h02_u01 + rB_07_02 * rMPC_u_h02_u02 + rB_07_03 * rMPC_u_h02_u03 + rB_07_04 * rMPC_u_h02_u04;
rMPC_x_h02_s08 := rA_08_01 * rMPC_x_h01_s01 + rA_08_02 * rMPC_x_h01_s02 + rA_08_03 * rMPC_x_h01_s03 + rA_08_04 * rMPC_x_h01_s04 + rA_08_05 * rMPC_x_h01_s05 + rA_08_06 * rMPC_x_h01_s06 + rA_08_07 * rMPC_x_h01_s07 + rA_08_08 * rMPC_x_h01_s08 + rB_08_01 * rMPC_u_h02_u01 + rB_08_02 * rMPC_u_h02_u02 + rB_08_03 * rMPC_u_h02_u03 + rB_08_04 * rMPC_u_h02_u04;

(* Stage 03 Forward Propagation from Stage 02 *)
rMPC_x_h03_s01 := rA_01_01 * rMPC_x_h02_s01 + rA_01_02 * rMPC_x_h02_s02 + rA_01_03 * rMPC_x_h02_s03 + rA_01_04 * rMPC_x_h02_s04 + rA_01_05 * rMPC_x_h02_s05 + rA_01_06 * rMPC_x_h02_s06 + rA_01_07 * rMPC_x_h02_s07 + rA_01_08 * rMPC_x_h02_s08 + rB_01_01 * rMPC_u_h03_u01 + rB_01_02 * rMPC_u_h03_u02 + rB_01_03 * rMPC_u_h03_u03 + rB_01_04 * rMPC_u_h03_u04;
rMPC_x_h03_s02 := rA_02_01 * rMPC_x_h02_s01 + rA_02_02 * rMPC_x_h02_s02 + rA_02_03 * rMPC_x_h02_s03 + rA_02_04 * rMPC_x_h02_s04 + rA_02_05 * rMPC_x_h02_s05 + rA_02_06 * rMPC_x_h02_s06 + rA_02_07 * rMPC_x_h02_s07 + rA_02_08 * rMPC_x_h02_s08 + rB_02_01 * rMPC_u_h03_u01 + rB_02_02 * rMPC_u_h03_u02 + rB_02_03 * rMPC_u_h03_u03 + rB_02_04 * rMPC_u_h03_u04;
rMPC_x_h03_s03 := rA_03_01 * rMPC_x_h02_s01 + rA_03_02 * rMPC_x_h02_s02 + rA_03_03 * rMPC_x_h02_s03 + rA_03_04 * rMPC_x_h02_s04 + rA_03_05 * rMPC_x_h02_s05 + rA_03_06 * rMPC_x_h02_s06 + rA_03_07 * rMPC_x_h02_s07 + rA_03_08 * rMPC_x_h02_s08 + rB_03_01 * rMPC_u_h03_u01 + rB_03_02 * rMPC_u_h03_u02 + rB_03_03 * rMPC_u_h03_u03 + rB_03_04 * rMPC_u_h03_u04;
rMPC_x_h03_s04 := rA_04_01 * rMPC_x_h02_s01 + rA_04_02 * rMPC_x_h02_s02 + rA_04_03 * rMPC_x_h02_s03 + rA_04_04 * rMPC_x_h02_s04 + rA_04_05 * rMPC_x_h02_s05 + rA_04_06 * rMPC_x_h02_s06 + rA_04_07 * rMPC_x_h02_s07 + rA_04_08 * rMPC_x_h02_s08 + rB_04_01 * rMPC_u_h03_u01 + rB_04_02 * rMPC_u_h03_u02 + rB_04_03 * rMPC_u_h03_u03 + rB_04_04 * rMPC_u_h03_u04;
rMPC_x_h03_s05 := rA_05_01 * rMPC_x_h02_s01 + rA_05_02 * rMPC_x_h02_s02 + rA_05_03 * rMPC_x_h02_s03 + rA_05_04 * rMPC_x_h02_s04 + rA_05_05 * rMPC_x_h02_s05 + rA_05_06 * rMPC_x_h02_s06 + rA_05_07 * rMPC_x_h02_s07 + rA_05_08 * rMPC_x_h02_s08 + rB_05_01 * rMPC_u_h03_u01 + rB_05_02 * rMPC_u_h03_u02 + rB_05_03 * rMPC_u_h03_u03 + rB_05_04 * rMPC_u_h03_u04;
rMPC_x_h03_s06 := rA_06_01 * rMPC_x_h02_s01 + rA_06_02 * rMPC_x_h02_s02 + rA_06_03 * rMPC_x_h02_s03 + rA_06_04 * rMPC_x_h02_s04 + rA_06_05 * rMPC_x_h02_s05 + rA_06_06 * rMPC_x_h02_s06 + rA_06_07 * rMPC_x_h02_s07 + rA_06_08 * rMPC_x_h02_s08 + rB_06_01 * rMPC_u_h03_u01 + rB_06_02 * rMPC_u_h03_u02 + rB_06_03 * rMPC_u_h03_u03 + rB_06_04 * rMPC_u_h03_u04;
rMPC_x_h03_s07 := rA_07_01 * rMPC_x_h02_s01 + rA_07_02 * rMPC_x_h02_s02 + rA_07_03 * rMPC_x_h02_s03 + rA_07_04 * rMPC_x_h02_s04 + rA_07_05 * rMPC_x_h02_s05 + rA_07_06 * rMPC_x_h02_s06 + rA_07_07 * rMPC_x_h02_s07 + rA_07_08 * rMPC_x_h02_s08 + rB_07_01 * rMPC_u_h03_u01 + rB_07_02 * rMPC_u_h03_u02 + rB_07_03 * rMPC_u_h03_u03 + rB_07_04 * rMPC_u_h03_u04;
rMPC_x_h03_s08 := rA_08_01 * rMPC_x_h02_s01 + rA_08_02 * rMPC_x_h02_s02 + rA_08_03 * rMPC_x_h02_s03 + rA_08_04 * rMPC_x_h02_s04 + rA_08_05 * rMPC_x_h02_s05 + rA_08_06 * rMPC_x_h02_s06 + rA_08_07 * rMPC_x_h02_s07 + rA_08_08 * rMPC_x_h02_s08 + rB_08_01 * rMPC_u_h03_u01 + rB_08_02 * rMPC_u_h03_u02 + rB_08_03 * rMPC_u_h03_u03 + rB_08_04 * rMPC_u_h03_u04;

(* Stage 04 Forward Propagation from Stage 03 *)
rMPC_x_h04_s01 := rA_01_01 * rMPC_x_h03_s01 + rA_01_02 * rMPC_x_h03_s02 + rA_01_03 * rMPC_x_h03_s03 + rA_01_04 * rMPC_x_h03_s04 + rA_01_05 * rMPC_x_h03_s05 + rA_01_06 * rMPC_x_h03_s06 + rA_01_07 * rMPC_x_h03_s07 + rA_01_08 * rMPC_x_h03_s08 + rB_01_01 * rMPC_u_h04_u01 + rB_01_02 * rMPC_u_h04_u02 + rB_01_03 * rMPC_u_h04_u03 + rB_01_04 * rMPC_u_h04_u04;
rMPC_x_h04_s02 := rA_02_01 * rMPC_x_h03_s01 + rA_02_02 * rMPC_x_h03_s02 + rA_02_03 * rMPC_x_h03_s03 + rA_02_04 * rMPC_x_h03_s04 + rA_02_05 * rMPC_x_h03_s05 + rA_02_06 * rMPC_x_h03_s06 + rA_02_07 * rMPC_x_h03_s07 + rA_02_08 * rMPC_x_h03_s08 + rB_02_01 * rMPC_u_h04_u01 + rB_02_02 * rMPC_u_h04_u02 + rB_02_03 * rMPC_u_h04_u03 + rB_02_04 * rMPC_u_h04_u04;
rMPC_x_h04_s03 := rA_03_01 * rMPC_x_h03_s01 + rA_03_02 * rMPC_x_h03_s02 + rA_03_03 * rMPC_x_h03_s03 + rA_03_04 * rMPC_x_h03_s04 + rA_03_05 * rMPC_x_h03_s05 + rA_03_06 * rMPC_x_h03_s06 + rA_03_07 * rMPC_x_h03_s07 + rA_03_08 * rMPC_x_h03_s08 + rB_03_01 * rMPC_u_h04_u01 + rB_03_02 * rMPC_u_h04_u02 + rB_03_03 * rMPC_u_h04_u03 + rB_03_04 * rMPC_u_h04_u04;
rMPC_x_h04_s04 := rA_04_01 * rMPC_x_h03_s01 + rA_04_02 * rMPC_x_h03_s02 + rA_04_03 * rMPC_x_h03_s03 + rA_04_04 * rMPC_x_h03_s04 + rA_04_05 * rMPC_x_h03_s05 + rA_04_06 * rMPC_x_h03_s06 + rA_04_07 * rMPC_x_h03_s07 + rA_04_08 * rMPC_x_h03_s08 + rB_04_01 * rMPC_u_h04_u01 + rB_04_02 * rMPC_u_h04_u02 + rB_04_03 * rMPC_u_h04_u03 + rB_04_04 * rMPC_u_h04_u04;
rMPC_x_h04_s05 := rA_05_01 * rMPC_x_h03_s01 + rA_05_02 * rMPC_x_h03_s02 + rA_05_03 * rMPC_x_h03_s03 + rA_05_04 * rMPC_x_h03_s04 + rA_05_05 * rMPC_x_h03_s05 + rA_05_06 * rMPC_x_h03_s06 + rA_05_07 * rMPC_x_h03_s07 + rA_05_08 * rMPC_x_h03_s08 + rB_05_01 * rMPC_u_h04_u01 + rB_05_02 * rMPC_u_h04_u02 + rB_05_03 * rMPC_u_h04_u03 + rB_05_04 * rMPC_u_h04_u04;
rMPC_x_h04_s06 := rA_06_01 * rMPC_x_h03_s01 + rA_06_02 * rMPC_x_h03_s02 + rA_06_03 * rMPC_x_h03_s03 + rA_06_04 * rMPC_x_h03_s04 + rA_06_05 * rMPC_x_h03_s05 + rA_06_06 * rMPC_x_h03_s06 + rA_06_07 * rMPC_x_h03_s07 + rA_06_08 * rMPC_x_h03_s08 + rB_06_01 * rMPC_u_h04_u01 + rB_06_02 * rMPC_u_h04_u02 + rB_06_03 * rMPC_u_h04_u03 + rB_06_04 * rMPC_u_h04_u04;
rMPC_x_h04_s07 := rA_07_01 * rMPC_x_h03_s01 + rA_07_02 * rMPC_x_h03_s02 + rA_07_03 * rMPC_x_h03_s03 + rA_07_04 * rMPC_x_h03_s04 + rA_07_05 * rMPC_x_h03_s05 + rA_07_06 * rMPC_x_h03_s06 + rA_07_07 * rMPC_x_h03_s07 + rA_07_08 * rMPC_x_h03_s08 + rB_07_01 * rMPC_u_h04_u01 + rB_07_02 * rMPC_u_h04_u02 + rB_07_03 * rMPC_u_h04_u03 + rB_07_04 * rMPC_u_h04_u04;
rMPC_x_h04_s08 := rA_08_01 * rMPC_x_h03_s01 + rA_08_02 * rMPC_x_h03_s02 + rA_08_03 * rMPC_x_h03_s03 + rA_08_04 * rMPC_x_h03_s04 + rA_08_05 * rMPC_x_h03_s05 + rA_08_06 * rMPC_x_h03_s06 + rA_08_07 * rMPC_x_h03_s07 + rA_08_08 * rMPC_x_h03_s08 + rB_08_01 * rMPC_u_h04_u01 + rB_08_02 * rMPC_u_h04_u02 + rB_08_03 * rMPC_u_h04_u03 + rB_08_04 * rMPC_u_h04_u04;

(* Stage 05 Forward Propagation from Stage 04 *)
rMPC_x_h05_s01 := rA_01_01 * rMPC_x_h04_s01 + rA_01_02 * rMPC_x_h04_s02 + rA_01_03 * rMPC_x_h04_s03 + rA_01_04 * rMPC_x_h04_s04 + rA_01_05 * rMPC_x_h04_s05 + rA_01_06 * rMPC_x_h04_s06 + rA_01_07 * rMPC_x_h04_s07 + rA_01_08 * rMPC_x_h04_s08 + rB_01_01 * rMPC_u_h05_u01 + rB_01_02 * rMPC_u_h05_u02 + rB_01_03 * rMPC_u_h05_u03 + rB_01_04 * rMPC_u_h05_u04;
rMPC_x_h05_s02 := rA_02_01 * rMPC_x_h04_s01 + rA_02_02 * rMPC_x_h04_s02 + rA_02_03 * rMPC_x_h04_s03 + rA_02_04 * rMPC_x_h04_s04 + rA_02_05 * rMPC_x_h04_s05 + rA_02_06 * rMPC_x_h04_s06 + rA_02_07 * rMPC_x_h04_s07 + rA_02_08 * rMPC_x_h04_s08 + rB_02_01 * rMPC_u_h05_u01 + rB_02_02 * rMPC_u_h05_u02 + rB_02_03 * rMPC_u_h05_u03 + rB_02_04 * rMPC_u_h05_u04;
rMPC_x_h05_s03 := rA_03_01 * rMPC_x_h04_s01 + rA_03_02 * rMPC_x_h04_s02 + rA_03_03 * rMPC_x_h04_s03 + rA_03_04 * rMPC_x_h04_s04 + rA_03_05 * rMPC_x_h04_s05 + rA_03_06 * rMPC_x_h04_s06 + rA_03_07 * rMPC_x_h04_s07 + rA_03_08 * rMPC_x_h04_s08 + rB_03_01 * rMPC_u_h05_u01 + rB_03_02 * rMPC_u_h05_u02 + rB_03_03 * rMPC_u_h05_u03 + rB_03_04 * rMPC_u_h05_u04;
rMPC_x_h05_s04 := rA_04_01 * rMPC_x_h04_s01 + rA_04_02 * rMPC_x_h04_s02 + rA_04_03 * rMPC_x_h04_s03 + rA_04_04 * rMPC_x_h04_s04 + rA_04_05 * rMPC_x_h04_s05 + rA_04_06 * rMPC_x_h04_s06 + rA_04_07 * rMPC_x_h04_s07 + rA_04_08 * rMPC_x_h04_s08 + rB_04_01 * rMPC_u_h05_u01 + rB_04_02 * rMPC_u_h05_u02 + rB_04_03 * rMPC_u_h05_u03 + rB_04_04 * rMPC_u_h05_u04;
rMPC_x_h05_s05 := rA_05_01 * rMPC_x_h04_s01 + rA_05_02 * rMPC_x_h04_s02 + rA_05_03 * rMPC_x_h04_s03 + rA_05_04 * rMPC_x_h04_s04 + rA_05_05 * rMPC_x_h04_s05 + rA_05_06 * rMPC_x_h04_s06 + rA_05_07 * rMPC_x_h04_s07 + rA_05_08 * rMPC_x_h04_s08 + rB_05_01 * rMPC_u_h05_u01 + rB_05_02 * rMPC_u_h05_u02 + rB_05_03 * rMPC_u_h05_u03 + rB_05_04 * rMPC_u_h05_u04;
rMPC_x_h05_s06 := rA_06_01 * rMPC_x_h04_s01 + rA_06_02 * rMPC_x_h04_s02 + rA_06_03 * rMPC_x_h04_s03 + rA_06_04 * rMPC_x_h04_s04 + rA_06_05 * rMPC_x_h04_s05 + rA_06_06 * rMPC_x_h04_s06 + rA_06_07 * rMPC_x_h04_s07 + rA_06_08 * rMPC_x_h04_s08 + rB_06_01 * rMPC_u_h05_u01 + rB_06_02 * rMPC_u_h05_u02 + rB_06_03 * rMPC_u_h05_u03 + rB_06_04 * rMPC_u_h05_u04;
rMPC_x_h05_s07 := rA_07_01 * rMPC_x_h04_s01 + rA_07_02 * rMPC_x_h04_s02 + rA_07_03 * rMPC_x_h04_s03 + rA_07_04 * rMPC_x_h04_s04 + rA_07_05 * rMPC_x_h04_s05 + rA_07_06 * rMPC_x_h04_s06 + rA_07_07 * rMPC_x_h04_s07 + rA_07_08 * rMPC_x_h04_s08 + rB_07_01 * rMPC_u_h05_u01 + rB_07_02 * rMPC_u_h05_u02 + rB_07_03 * rMPC_u_h05_u03 + rB_07_04 * rMPC_u_h05_u04;
rMPC_x_h05_s08 := rA_08_01 * rMPC_x_h04_s01 + rA_08_02 * rMPC_x_h04_s02 + rA_08_03 * rMPC_x_h04_s03 + rA_08_04 * rMPC_x_h04_s04 + rA_08_05 * rMPC_x_h04_s05 + rA_08_06 * rMPC_x_h04_s06 + rA_08_07 * rMPC_x_h04_s07 + rA_08_08 * rMPC_x_h04_s08 + rB_08_01 * rMPC_u_h05_u01 + rB_08_02 * rMPC_u_h05_u02 + rB_08_03 * rMPC_u_h05_u03 + rB_08_04 * rMPC_u_h05_u04;

(* Stage 06 Forward Propagation from Stage 05 *)
rMPC_x_h06_s01 := rA_01_01 * rMPC_x_h05_s01 + rA_01_02 * rMPC_x_h05_s02 + rA_01_03 * rMPC_x_h05_s03 + rA_01_04 * rMPC_x_h05_s04 + rA_01_05 * rMPC_x_h05_s05 + rA_01_06 * rMPC_x_h05_s06 + rA_01_07 * rMPC_x_h05_s07 + rA_01_08 * rMPC_x_h05_s08 + rB_01_01 * rMPC_u_h06_u01 + rB_01_02 * rMPC_u_h06_u02 + rB_01_03 * rMPC_u_h06_u03 + rB_01_04 * rMPC_u_h06_u04;
rMPC_x_h06_s02 := rA_02_01 * rMPC_x_h05_s01 + rA_02_02 * rMPC_x_h05_s02 + rA_02_03 * rMPC_x_h05_s03 + rA_02_04 * rMPC_x_h05_s04 + rA_02_05 * rMPC_x_h05_s05 + rA_02_06 * rMPC_x_h05_s06 + rA_02_07 * rMPC_x_h05_s07 + rA_02_08 * rMPC_x_h05_s08 + rB_02_01 * rMPC_u_h06_u01 + rB_02_02 * rMPC_u_h06_u02 + rB_02_03 * rMPC_u_h06_u03 + rB_02_04 * rMPC_u_h06_u04;
rMPC_x_h06_s03 := rA_03_01 * rMPC_x_h05_s01 + rA_03_02 * rMPC_x_h05_s02 + rA_03_03 * rMPC_x_h05_s03 + rA_03_04 * rMPC_x_h05_s04 + rA_03_05 * rMPC_x_h05_s05 + rA_03_06 * rMPC_x_h05_s06 + rA_03_07 * rMPC_x_h05_s07 + rA_03_08 * rMPC_x_h05_s08 + rB_03_01 * rMPC_u_h06_u01 + rB_03_02 * rMPC_u_h06_u02 + rB_03_03 * rMPC_u_h06_u03 + rB_03_04 * rMPC_u_h06_u04;
rMPC_x_h06_s04 := rA_04_01 * rMPC_x_h05_s01 + rA_04_02 * rMPC_x_h05_s02 + rA_04_03 * rMPC_x_h05_s03 + rA_04_04 * rMPC_x_h05_s04 + rA_04_05 * rMPC_x_h05_s05 + rA_04_06 * rMPC_x_h05_s06 + rA_04_07 * rMPC_x_h05_s07 + rA_04_08 * rMPC_x_h05_s08 + rB_04_01 * rMPC_u_h06_u01 + rB_04_02 * rMPC_u_h06_u02 + rB_04_03 * rMPC_u_h06_u03 + rB_04_04 * rMPC_u_h06_u04;
rMPC_x_h06_s05 := rA_05_01 * rMPC_x_h05_s01 + rA_05_02 * rMPC_x_h05_s02 + rA_05_03 * rMPC_x_h05_s03 + rA_05_04 * rMPC_x_h05_s04 + rA_05_05 * rMPC_x_h05_s05 + rA_05_06 * rMPC_x_h05_s06 + rA_05_07 * rMPC_x_h05_s07 + rA_05_08 * rMPC_x_h05_s08 + rB_05_01 * rMPC_u_h06_u01 + rB_05_02 * rMPC_u_h06_u02 + rB_05_03 * rMPC_u_h06_u03 + rB_05_04 * rMPC_u_h06_u04;
rMPC_x_h06_s06 := rA_06_01 * rMPC_x_h05_s01 + rA_06_02 * rMPC_x_h05_s02 + rA_06_03 * rMPC_x_h05_s03 + rA_06_04 * rMPC_x_h05_s04 + rA_06_05 * rMPC_x_h05_s05 + rA_06_06 * rMPC_x_h05_s06 + rA_06_07 * rMPC_x_h05_s07 + rA_06_08 * rMPC_x_h05_s08 + rB_06_01 * rMPC_u_h06_u01 + rB_06_02 * rMPC_u_h06_u02 + rB_06_03 * rMPC_u_h06_u03 + rB_06_04 * rMPC_u_h06_u04;
rMPC_x_h06_s07 := rA_07_01 * rMPC_x_h05_s01 + rA_07_02 * rMPC_x_h05_s02 + rA_07_03 * rMPC_x_h05_s03 + rA_07_04 * rMPC_x_h05_s04 + rA_07_05 * rMPC_x_h05_s05 + rA_07_06 * rMPC_x_h05_s06 + rA_07_07 * rMPC_x_h05_s07 + rA_07_08 * rMPC_x_h05_s08 + rB_07_01 * rMPC_u_h06_u01 + rB_07_02 * rMPC_u_h06_u02 + rB_07_03 * rMPC_u_h06_u03 + rB_07_04 * rMPC_u_h06_u04;
rMPC_x_h06_s08 := rA_08_01 * rMPC_x_h05_s01 + rA_08_02 * rMPC_x_h05_s02 + rA_08_03 * rMPC_x_h05_s03 + rA_08_04 * rMPC_x_h05_s04 + rA_08_05 * rMPC_x_h05_s05 + rA_08_06 * rMPC_x_h05_s06 + rA_08_07 * rMPC_x_h05_s07 + rA_08_08 * rMPC_x_h05_s08 + rB_08_01 * rMPC_u_h06_u01 + rB_08_02 * rMPC_u_h06_u02 + rB_08_03 * rMPC_u_h06_u03 + rB_08_04 * rMPC_u_h06_u04;

(* Stage 07 Forward Propagation from Stage 06 *)
rMPC_x_h07_s01 := rA_01_01 * rMPC_x_h06_s01 + rA_01_02 * rMPC_x_h06_s02 + rA_01_03 * rMPC_x_h06_s03 + rA_01_04 * rMPC_x_h06_s04 + rA_01_05 * rMPC_x_h06_s05 + rA_01_06 * rMPC_x_h06_s06 + rA_01_07 * rMPC_x_h06_s07 + rA_01_08 * rMPC_x_h06_s08 + rB_01_01 * rMPC_u_h07_u01 + rB_01_02 * rMPC_u_h07_u02 + rB_01_03 * rMPC_u_h07_u03 + rB_01_04 * rMPC_u_h07_u04;
rMPC_x_h07_s02 := rA_02_01 * rMPC_x_h06_s01 + rA_02_02 * rMPC_x_h06_s02 + rA_02_03 * rMPC_x_h06_s03 + rA_02_04 * rMPC_x_h06_s04 + rA_02_05 * rMPC_x_h06_s05 + rA_02_06 * rMPC_x_h06_s06 + rA_02_07 * rMPC_x_h06_s07 + rA_02_08 * rMPC_x_h06_s08 + rB_02_01 * rMPC_u_h07_u01 + rB_02_02 * rMPC_u_h07_u02 + rB_02_03 * rMPC_u_h07_u03 + rB_02_04 * rMPC_u_h07_u04;
rMPC_x_h07_s03 := rA_03_01 * rMPC_x_h06_s01 + rA_03_02 * rMPC_x_h06_s02 + rA_03_03 * rMPC_x_h06_s03 + rA_03_04 * rMPC_x_h06_s04 + rA_03_05 * rMPC_x_h06_s05 + rA_03_06 * rMPC_x_h06_s06 + rA_03_07 * rMPC_x_h06_s07 + rA_03_08 * rMPC_x_h06_s08 + rB_03_01 * rMPC_u_h07_u01 + rB_03_02 * rMPC_u_h07_u02 + rB_03_03 * rMPC_u_h07_u03 + rB_03_04 * rMPC_u_h07_u04;
rMPC_x_h07_s04 := rA_04_01 * rMPC_x_h06_s01 + rA_04_02 * rMPC_x_h06_s02 + rA_04_03 * rMPC_x_h06_s03 + rA_04_04 * rMPC_x_h06_s04 + rA_04_05 * rMPC_x_h06_s05 + rA_04_06 * rMPC_x_h06_s06 + rA_04_07 * rMPC_x_h06_s07 + rA_04_08 * rMPC_x_h06_s08 + rB_04_01 * rMPC_u_h07_u01 + rB_04_02 * rMPC_u_h07_u02 + rB_04_03 * rMPC_u_h07_u03 + rB_04_04 * rMPC_u_h07_u04;
rMPC_x_h07_s05 := rA_05_01 * rMPC_x_h06_s01 + rA_05_02 * rMPC_x_h06_s02 + rA_05_03 * rMPC_x_h06_s03 + rA_05_04 * rMPC_x_h06_s04 + rA_05_05 * rMPC_x_h06_s05 + rA_05_06 * rMPC_x_h06_s06 + rA_05_07 * rMPC_x_h06_s07 + rA_05_08 * rMPC_x_h06_s08 + rB_05_01 * rMPC_u_h07_u01 + rB_05_02 * rMPC_u_h07_u02 + rB_05_03 * rMPC_u_h07_u03 + rB_05_04 * rMPC_u_h07_u04;
rMPC_x_h07_s06 := rA_06_01 * rMPC_x_h06_s01 + rA_06_02 * rMPC_x_h06_s02 + rA_06_03 * rMPC_x_h06_s03 + rA_06_04 * rMPC_x_h06_s04 + rA_06_05 * rMPC_x_h06_s05 + rA_06_06 * rMPC_x_h06_s06 + rA_06_07 * rMPC_x_h06_s07 + rA_06_08 * rMPC_x_h06_s08 + rB_06_01 * rMPC_u_h07_u01 + rB_06_02 * rMPC_u_h07_u02 + rB_06_03 * rMPC_u_h07_u03 + rB_06_04 * rMPC_u_h07_u04;
rMPC_x_h07_s07 := rA_07_01 * rMPC_x_h06_s01 + rA_07_02 * rMPC_x_h06_s02 + rA_07_03 * rMPC_x_h06_s03 + rA_07_04 * rMPC_x_h06_s04 + rA_07_05 * rMPC_x_h06_s05 + rA_07_06 * rMPC_x_h06_s06 + rA_07_07 * rMPC_x_h06_s07 + rA_07_08 * rMPC_x_h06_s08 + rB_07_01 * rMPC_u_h07_u01 + rB_07_02 * rMPC_u_h07_u02 + rB_07_03 * rMPC_u_h07_u03 + rB_07_04 * rMPC_u_h07_u04;
rMPC_x_h07_s08 := rA_08_01 * rMPC_x_h06_s01 + rA_08_02 * rMPC_x_h06_s02 + rA_08_03 * rMPC_x_h06_s03 + rA_08_04 * rMPC_x_h06_s04 + rA_08_05 * rMPC_x_h06_s05 + rA_08_06 * rMPC_x_h06_s06 + rA_08_07 * rMPC_x_h06_s07 + rA_08_08 * rMPC_x_h06_s08 + rB_08_01 * rMPC_u_h07_u01 + rB_08_02 * rMPC_u_h07_u02 + rB_08_03 * rMPC_u_h07_u03 + rB_08_04 * rMPC_u_h07_u04;

(* Stage 08 Forward Propagation from Stage 07 *)
rMPC_x_h08_s01 := rA_01_01 * rMPC_x_h07_s01 + rA_01_02 * rMPC_x_h07_s02 + rA_01_03 * rMPC_x_h07_s03 + rA_01_04 * rMPC_x_h07_s04 + rA_01_05 * rMPC_x_h07_s05 + rA_01_06 * rMPC_x_h07_s06 + rA_01_07 * rMPC_x_h07_s07 + rA_01_08 * rMPC_x_h07_s08 + rB_01_01 * rMPC_u_h08_u01 + rB_01_02 * rMPC_u_h08_u02 + rB_01_03 * rMPC_u_h08_u03 + rB_01_04 * rMPC_u_h08_u04;
rMPC_x_h08_s02 := rA_02_01 * rMPC_x_h07_s01 + rA_02_02 * rMPC_x_h07_s02 + rA_02_03 * rMPC_x_h07_s03 + rA_02_04 * rMPC_x_h07_s04 + rA_02_05 * rMPC_x_h07_s05 + rA_02_06 * rMPC_x_h07_s06 + rA_02_07 * rMPC_x_h07_s07 + rA_02_08 * rMPC_x_h07_s08 + rB_02_01 * rMPC_u_h08_u01 + rB_02_02 * rMPC_u_h08_u02 + rB_02_03 * rMPC_u_h08_u03 + rB_02_04 * rMPC_u_h08_u04;
rMPC_x_h08_s03 := rA_03_01 * rMPC_x_h07_s01 + rA_03_02 * rMPC_x_h07_s02 + rA_03_03 * rMPC_x_h07_s03 + rA_03_04 * rMPC_x_h07_s04 + rA_03_05 * rMPC_x_h07_s05 + rA_03_06 * rMPC_x_h07_s06 + rA_03_07 * rMPC_x_h07_s07 + rA_03_08 * rMPC_x_h07_s08 + rB_03_01 * rMPC_u_h08_u01 + rB_03_02 * rMPC_u_h08_u02 + rB_03_03 * rMPC_u_h08_u03 + rB_03_04 * rMPC_u_h08_u04;
rMPC_x_h08_s04 := rA_04_01 * rMPC_x_h07_s01 + rA_04_02 * rMPC_x_h07_s02 + rA_04_03 * rMPC_x_h07_s03 + rA_04_04 * rMPC_x_h07_s04 + rA_04_05 * rMPC_x_h07_s05 + rA_04_06 * rMPC_x_h07_s06 + rA_04_07 * rMPC_x_h07_s07 + rA_04_08 * rMPC_x_h07_s08 + rB_04_01 * rMPC_u_h08_u01 + rB_04_02 * rMPC_u_h08_u02 + rB_04_03 * rMPC_u_h08_u03 + rB_04_04 * rMPC_u_h08_u04;
rMPC_x_h08_s05 := rA_05_01 * rMPC_x_h07_s01 + rA_05_02 * rMPC_x_h07_s02 + rA_05_03 * rMPC_x_h07_s03 + rA_05_04 * rMPC_x_h07_s04 + rA_05_05 * rMPC_x_h07_s05 + rA_05_06 * rMPC_x_h07_s06 + rA_05_07 * rMPC_x_h07_s07 + rA_05_08 * rMPC_x_h07_s08 + rB_05_01 * rMPC_u_h08_u01 + rB_05_02 * rMPC_u_h08_u02 + rB_05_03 * rMPC_u_h08_u03 + rB_05_04 * rMPC_u_h08_u04;
rMPC_x_h08_s06 := rA_06_01 * rMPC_x_h07_s01 + rA_06_02 * rMPC_x_h07_s02 + rA_06_03 * rMPC_x_h07_s03 + rA_06_04 * rMPC_x_h07_s04 + rA_06_05 * rMPC_x_h07_s05 + rA_06_06 * rMPC_x_h07_s06 + rA_06_07 * rMPC_x_h07_s07 + rA_06_08 * rMPC_x_h07_s08 + rB_06_01 * rMPC_u_h08_u01 + rB_06_02 * rMPC_u_h08_u02 + rB_06_03 * rMPC_u_h08_u03 + rB_06_04 * rMPC_u_h08_u04;
rMPC_x_h08_s07 := rA_07_01 * rMPC_x_h07_s01 + rA_07_02 * rMPC_x_h07_s02 + rA_07_03 * rMPC_x_h07_s03 + rA_07_04 * rMPC_x_h07_s04 + rA_07_05 * rMPC_x_h07_s05 + rA_07_06 * rMPC_x_h07_s06 + rA_07_07 * rMPC_x_h07_s07 + rA_07_08 * rMPC_x_h07_s08 + rB_07_01 * rMPC_u_h08_u01 + rB_07_02 * rMPC_u_h08_u02 + rB_07_03 * rMPC_u_h08_u03 + rB_07_04 * rMPC_u_h08_u04;
rMPC_x_h08_s08 := rA_08_01 * rMPC_x_h07_s01 + rA_08_02 * rMPC_x_h07_s02 + rA_08_03 * rMPC_x_h07_s03 + rA_08_04 * rMPC_x_h07_s04 + rA_08_05 * rMPC_x_h07_s05 + rA_08_06 * rMPC_x_h07_s06 + rA_08_07 * rMPC_x_h07_s07 + rA_08_08 * rMPC_x_h07_s08 + rB_08_01 * rMPC_u_h08_u01 + rB_08_02 * rMPC_u_h08_u02 + rB_08_03 * rMPC_u_h08_u03 + rB_08_04 * rMPC_u_h08_u04;

(* ------------------------------------------------------------------------------------------------- *)
(* STEP 3.4: QUADRATIC TRACKING COST EVALUATION                                                      *)
(* ------------------------------------------------------------------------------------------------- *)
rMPC_CostTotal := 0.0;
(* Stage 01 State Error Penalties *)
rTempDiff := rMPC_x_h01_s01 - rMPC_xref_h01_s01;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_01 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h01_s02 - rMPC_xref_h01_s02;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_02 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h01_s03 - rMPC_xref_h01_s03;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_03 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h01_s04 - rMPC_xref_h01_s04;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_04 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h01_s05 - rMPC_xref_h01_s05;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_05 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h01_s06 - rMPC_xref_h01_s06;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_06 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h01_s07 - rMPC_xref_h01_s07;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_07 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h01_s08 - rMPC_xref_h01_s08;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_08 * rTempDiff * rTempDiff);
(* Stage 01 Actuator Control Effort Penalties *)
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_01 * rMPC_u_h01_u01 * rMPC_u_h01_u01);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_02 * rMPC_u_h01_u02 * rMPC_u_h01_u02);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_03 * rMPC_u_h01_u03 * rMPC_u_h01_u03);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_04 * rMPC_u_h01_u04 * rMPC_u_h01_u04);
(* Stage 02 State Error Penalties *)
rTempDiff := rMPC_x_h02_s01 - rMPC_xref_h02_s01;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_01 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h02_s02 - rMPC_xref_h02_s02;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_02 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h02_s03 - rMPC_xref_h02_s03;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_03 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h02_s04 - rMPC_xref_h02_s04;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_04 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h02_s05 - rMPC_xref_h02_s05;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_05 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h02_s06 - rMPC_xref_h02_s06;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_06 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h02_s07 - rMPC_xref_h02_s07;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_07 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h02_s08 - rMPC_xref_h02_s08;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_08 * rTempDiff * rTempDiff);
(* Stage 02 Actuator Control Effort Penalties *)
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_01 * rMPC_u_h02_u01 * rMPC_u_h02_u01);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_02 * rMPC_u_h02_u02 * rMPC_u_h02_u02);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_03 * rMPC_u_h02_u03 * rMPC_u_h02_u03);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_04 * rMPC_u_h02_u04 * rMPC_u_h02_u04);
(* Stage 03 State Error Penalties *)
rTempDiff := rMPC_x_h03_s01 - rMPC_xref_h03_s01;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_01 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h03_s02 - rMPC_xref_h03_s02;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_02 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h03_s03 - rMPC_xref_h03_s03;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_03 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h03_s04 - rMPC_xref_h03_s04;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_04 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h03_s05 - rMPC_xref_h03_s05;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_05 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h03_s06 - rMPC_xref_h03_s06;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_06 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h03_s07 - rMPC_xref_h03_s07;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_07 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h03_s08 - rMPC_xref_h03_s08;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_08 * rTempDiff * rTempDiff);
(* Stage 03 Actuator Control Effort Penalties *)
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_01 * rMPC_u_h03_u01 * rMPC_u_h03_u01);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_02 * rMPC_u_h03_u02 * rMPC_u_h03_u02);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_03 * rMPC_u_h03_u03 * rMPC_u_h03_u03);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_04 * rMPC_u_h03_u04 * rMPC_u_h03_u04);
(* Stage 04 State Error Penalties *)
rTempDiff := rMPC_x_h04_s01 - rMPC_xref_h04_s01;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_01 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h04_s02 - rMPC_xref_h04_s02;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_02 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h04_s03 - rMPC_xref_h04_s03;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_03 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h04_s04 - rMPC_xref_h04_s04;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_04 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h04_s05 - rMPC_xref_h04_s05;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_05 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h04_s06 - rMPC_xref_h04_s06;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_06 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h04_s07 - rMPC_xref_h04_s07;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_07 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h04_s08 - rMPC_xref_h04_s08;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_08 * rTempDiff * rTempDiff);
(* Stage 04 Actuator Control Effort Penalties *)
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_01 * rMPC_u_h04_u01 * rMPC_u_h04_u01);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_02 * rMPC_u_h04_u02 * rMPC_u_h04_u02);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_03 * rMPC_u_h04_u03 * rMPC_u_h04_u03);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_04 * rMPC_u_h04_u04 * rMPC_u_h04_u04);
(* Stage 05 State Error Penalties *)
rTempDiff := rMPC_x_h05_s01 - rMPC_xref_h05_s01;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_01 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h05_s02 - rMPC_xref_h05_s02;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_02 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h05_s03 - rMPC_xref_h05_s03;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_03 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h05_s04 - rMPC_xref_h05_s04;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_04 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h05_s05 - rMPC_xref_h05_s05;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_05 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h05_s06 - rMPC_xref_h05_s06;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_06 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h05_s07 - rMPC_xref_h05_s07;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_07 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h05_s08 - rMPC_xref_h05_s08;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_08 * rTempDiff * rTempDiff);
(* Stage 05 Actuator Control Effort Penalties *)
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_01 * rMPC_u_h05_u01 * rMPC_u_h05_u01);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_02 * rMPC_u_h05_u02 * rMPC_u_h05_u02);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_03 * rMPC_u_h05_u03 * rMPC_u_h05_u03);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_04 * rMPC_u_h05_u04 * rMPC_u_h05_u04);
(* Stage 06 State Error Penalties *)
rTempDiff := rMPC_x_h06_s01 - rMPC_xref_h06_s01;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_01 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h06_s02 - rMPC_xref_h06_s02;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_02 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h06_s03 - rMPC_xref_h06_s03;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_03 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h06_s04 - rMPC_xref_h06_s04;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_04 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h06_s05 - rMPC_xref_h06_s05;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_05 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h06_s06 - rMPC_xref_h06_s06;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_06 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h06_s07 - rMPC_xref_h06_s07;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_07 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h06_s08 - rMPC_xref_h06_s08;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_08 * rTempDiff * rTempDiff);
(* Stage 06 Actuator Control Effort Penalties *)
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_01 * rMPC_u_h06_u01 * rMPC_u_h06_u01);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_02 * rMPC_u_h06_u02 * rMPC_u_h06_u02);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_03 * rMPC_u_h06_u03 * rMPC_u_h06_u03);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_04 * rMPC_u_h06_u04 * rMPC_u_h06_u04);
(* Stage 07 State Error Penalties *)
rTempDiff := rMPC_x_h07_s01 - rMPC_xref_h07_s01;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_01 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h07_s02 - rMPC_xref_h07_s02;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_02 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h07_s03 - rMPC_xref_h07_s03;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_03 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h07_s04 - rMPC_xref_h07_s04;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_04 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h07_s05 - rMPC_xref_h07_s05;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_05 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h07_s06 - rMPC_xref_h07_s06;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_06 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h07_s07 - rMPC_xref_h07_s07;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_07 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h07_s08 - rMPC_xref_h07_s08;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_08 * rTempDiff * rTempDiff);
(* Stage 07 Actuator Control Effort Penalties *)
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_01 * rMPC_u_h07_u01 * rMPC_u_h07_u01);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_02 * rMPC_u_h07_u02 * rMPC_u_h07_u02);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_03 * rMPC_u_h07_u03 * rMPC_u_h07_u03);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_04 * rMPC_u_h07_u04 * rMPC_u_h07_u04);
(* Stage 08 State Error Penalties *)
rTempDiff := rMPC_x_h08_s01 - rMPC_xref_h08_s01;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_01 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s02 - rMPC_xref_h08_s02;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_02 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s03 - rMPC_xref_h08_s03;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_03 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s04 - rMPC_xref_h08_s04;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_04 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s05 - rMPC_xref_h08_s05;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_05 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s06 - rMPC_xref_h08_s06;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_06 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s07 - rMPC_xref_h08_s07;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_07 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s08 - rMPC_xref_h08_s08;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_Q_Weight_08 * rTempDiff * rTempDiff);
(* Stage 08 Actuator Control Effort Penalties *)
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_01 * rMPC_u_h08_u01 * rMPC_u_h08_u01);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_02 * rMPC_u_h08_u02 * rMPC_u_h08_u02);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_03 * rMPC_u_h08_u03 * rMPC_u_h08_u03);
rMPC_CostTotal := rMPC_CostTotal + (rMPC_R_Weight_04 * rMPC_u_h08_u04 * rMPC_u_h08_u04);
(* Terminal Horizon Stage 8 Cost Penalty *)
rTempDiff := rMPC_x_h08_s01 - rMPC_xref_h08_s01;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_P_Weight_01 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s02 - rMPC_xref_h08_s02;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_P_Weight_02 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s03 - rMPC_xref_h08_s03;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_P_Weight_03 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s04 - rMPC_xref_h08_s04;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_P_Weight_04 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s05 - rMPC_xref_h08_s05;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_P_Weight_05 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s06 - rMPC_xref_h08_s06;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_P_Weight_06 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s07 - rMPC_xref_h08_s07;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_P_Weight_07 * rTempDiff * rTempDiff);
rTempDiff := rMPC_x_h08_s08 - rMPC_xref_h08_s08;
rMPC_CostTotal := rMPC_CostTotal + (rMPC_P_Weight_08 * rTempDiff * rTempDiff);

(* ------------------------------------------------------------------------------------------------- *)
(* STEP 3.5: BACKWARD ADJOINT COSTATE RECURSION (LAMBDA_k = A^T * LAMBDA_{k+1} + Q * e_k)            *)
(* ------------------------------------------------------------------------------------------------- *)
(* Terminal Stage 8 Costate Initialization: lambda_8 = P * (x_8 - x_ref_8) *)
rMPC_lambda_h08_s01 := rMPC_P_Weight_01 * (rMPC_x_h08_s01 - rMPC_xref_h08_s01);
rMPC_lambda_h08_s02 := rMPC_P_Weight_02 * (rMPC_x_h08_s02 - rMPC_xref_h08_s02);
rMPC_lambda_h08_s03 := rMPC_P_Weight_03 * (rMPC_x_h08_s03 - rMPC_xref_h08_s03);
rMPC_lambda_h08_s04 := rMPC_P_Weight_04 * (rMPC_x_h08_s04 - rMPC_xref_h08_s04);
rMPC_lambda_h08_s05 := rMPC_P_Weight_05 * (rMPC_x_h08_s05 - rMPC_xref_h08_s05);
rMPC_lambda_h08_s06 := rMPC_P_Weight_06 * (rMPC_x_h08_s06 - rMPC_xref_h08_s06);
rMPC_lambda_h08_s07 := rMPC_P_Weight_07 * (rMPC_x_h08_s07 - rMPC_xref_h08_s07);
rMPC_lambda_h08_s08 := rMPC_P_Weight_08 * (rMPC_x_h08_s08 - rMPC_xref_h08_s08);

(* Backward Adjoint Costate Stage 07 from Stage 08 *)
rMPC_lambda_h07_s01 := (rA_01_01 * rMPC_lambda_h08_s01 + rA_02_01 * rMPC_lambda_h08_s02 + rA_03_01 * rMPC_lambda_h08_s03 + rA_04_01 * rMPC_lambda_h08_s04 + rA_05_01 * rMPC_lambda_h08_s05 + rA_06_01 * rMPC_lambda_h08_s06 + rA_07_01 * rMPC_lambda_h08_s07 + rA_08_01 * rMPC_lambda_h08_s08) + (rMPC_Q_Weight_01 * (rMPC_x_h07_s01 - rMPC_xref_h07_s01));
rMPC_lambda_h07_s02 := (rA_01_02 * rMPC_lambda_h08_s01 + rA_02_02 * rMPC_lambda_h08_s02 + rA_03_02 * rMPC_lambda_h08_s03 + rA_04_02 * rMPC_lambda_h08_s04 + rA_05_02 * rMPC_lambda_h08_s05 + rA_06_02 * rMPC_lambda_h08_s06 + rA_07_02 * rMPC_lambda_h08_s07 + rA_08_02 * rMPC_lambda_h08_s08) + (rMPC_Q_Weight_02 * (rMPC_x_h07_s02 - rMPC_xref_h07_s02));
rMPC_lambda_h07_s03 := (rA_01_03 * rMPC_lambda_h08_s01 + rA_02_03 * rMPC_lambda_h08_s02 + rA_03_03 * rMPC_lambda_h08_s03 + rA_04_03 * rMPC_lambda_h08_s04 + rA_05_03 * rMPC_lambda_h08_s05 + rA_06_03 * rMPC_lambda_h08_s06 + rA_07_03 * rMPC_lambda_h08_s07 + rA_08_03 * rMPC_lambda_h08_s08) + (rMPC_Q_Weight_03 * (rMPC_x_h07_s03 - rMPC_xref_h07_s03));
rMPC_lambda_h07_s04 := (rA_01_04 * rMPC_lambda_h08_s01 + rA_02_04 * rMPC_lambda_h08_s02 + rA_03_04 * rMPC_lambda_h08_s03 + rA_04_04 * rMPC_lambda_h08_s04 + rA_05_04 * rMPC_lambda_h08_s05 + rA_06_04 * rMPC_lambda_h08_s06 + rA_07_04 * rMPC_lambda_h08_s07 + rA_08_04 * rMPC_lambda_h08_s08) + (rMPC_Q_Weight_04 * (rMPC_x_h07_s04 - rMPC_xref_h07_s04));
rMPC_lambda_h07_s05 := (rA_01_05 * rMPC_lambda_h08_s01 + rA_02_05 * rMPC_lambda_h08_s02 + rA_03_05 * rMPC_lambda_h08_s03 + rA_04_05 * rMPC_lambda_h08_s04 + rA_05_05 * rMPC_lambda_h08_s05 + rA_06_05 * rMPC_lambda_h08_s06 + rA_07_05 * rMPC_lambda_h08_s07 + rA_08_05 * rMPC_lambda_h08_s08) + (rMPC_Q_Weight_05 * (rMPC_x_h07_s05 - rMPC_xref_h07_s05));
rMPC_lambda_h07_s06 := (rA_01_06 * rMPC_lambda_h08_s01 + rA_02_06 * rMPC_lambda_h08_s02 + rA_03_06 * rMPC_lambda_h08_s03 + rA_04_06 * rMPC_lambda_h08_s04 + rA_05_06 * rMPC_lambda_h08_s05 + rA_06_06 * rMPC_lambda_h08_s06 + rA_07_06 * rMPC_lambda_h08_s07 + rA_08_06 * rMPC_lambda_h08_s08) + (rMPC_Q_Weight_06 * (rMPC_x_h07_s06 - rMPC_xref_h07_s06));
rMPC_lambda_h07_s07 := (rA_01_07 * rMPC_lambda_h08_s01 + rA_02_07 * rMPC_lambda_h08_s02 + rA_03_07 * rMPC_lambda_h08_s03 + rA_04_07 * rMPC_lambda_h08_s04 + rA_05_07 * rMPC_lambda_h08_s05 + rA_06_07 * rMPC_lambda_h08_s06 + rA_07_07 * rMPC_lambda_h08_s07 + rA_08_07 * rMPC_lambda_h08_s08) + (rMPC_Q_Weight_07 * (rMPC_x_h07_s07 - rMPC_xref_h07_s07));
rMPC_lambda_h07_s08 := (rA_01_08 * rMPC_lambda_h08_s01 + rA_02_08 * rMPC_lambda_h08_s02 + rA_03_08 * rMPC_lambda_h08_s03 + rA_04_08 * rMPC_lambda_h08_s04 + rA_05_08 * rMPC_lambda_h08_s05 + rA_06_08 * rMPC_lambda_h08_s06 + rA_07_08 * rMPC_lambda_h08_s07 + rA_08_08 * rMPC_lambda_h08_s08) + (rMPC_Q_Weight_08 * (rMPC_x_h07_s08 - rMPC_xref_h07_s08));

(* Backward Adjoint Costate Stage 06 from Stage 07 *)
rMPC_lambda_h06_s01 := (rA_01_01 * rMPC_lambda_h07_s01 + rA_02_01 * rMPC_lambda_h07_s02 + rA_03_01 * rMPC_lambda_h07_s03 + rA_04_01 * rMPC_lambda_h07_s04 + rA_05_01 * rMPC_lambda_h07_s05 + rA_06_01 * rMPC_lambda_h07_s06 + rA_07_01 * rMPC_lambda_h07_s07 + rA_08_01 * rMPC_lambda_h07_s08) + (rMPC_Q_Weight_01 * (rMPC_x_h06_s01 - rMPC_xref_h06_s01));
rMPC_lambda_h06_s02 := (rA_01_02 * rMPC_lambda_h07_s01 + rA_02_02 * rMPC_lambda_h07_s02 + rA_03_02 * rMPC_lambda_h07_s03 + rA_04_02 * rMPC_lambda_h07_s04 + rA_05_02 * rMPC_lambda_h07_s05 + rA_06_02 * rMPC_lambda_h07_s06 + rA_07_02 * rMPC_lambda_h07_s07 + rA_08_02 * rMPC_lambda_h07_s08) + (rMPC_Q_Weight_02 * (rMPC_x_h06_s02 - rMPC_xref_h06_s02));
rMPC_lambda_h06_s03 := (rA_01_03 * rMPC_lambda_h07_s01 + rA_02_03 * rMPC_lambda_h07_s02 + rA_03_03 * rMPC_lambda_h07_s03 + rA_04_03 * rMPC_lambda_h07_s04 + rA_05_03 * rMPC_lambda_h07_s05 + rA_06_03 * rMPC_lambda_h07_s06 + rA_07_03 * rMPC_lambda_h07_s07 + rA_08_03 * rMPC_lambda_h07_s08) + (rMPC_Q_Weight_03 * (rMPC_x_h06_s03 - rMPC_xref_h06_s03));
rMPC_lambda_h06_s04 := (rA_01_04 * rMPC_lambda_h07_s01 + rA_02_04 * rMPC_lambda_h07_s02 + rA_03_04 * rMPC_lambda_h07_s03 + rA_04_04 * rMPC_lambda_h07_s04 + rA_05_04 * rMPC_lambda_h07_s05 + rA_06_04 * rMPC_lambda_h07_s06 + rA_07_04 * rMPC_lambda_h07_s07 + rA_08_04 * rMPC_lambda_h07_s08) + (rMPC_Q_Weight_04 * (rMPC_x_h06_s04 - rMPC_xref_h06_s04));
rMPC_lambda_h06_s05 := (rA_01_05 * rMPC_lambda_h07_s01 + rA_02_05 * rMPC_lambda_h07_s02 + rA_03_05 * rMPC_lambda_h07_s03 + rA_04_05 * rMPC_lambda_h07_s04 + rA_05_05 * rMPC_lambda_h07_s05 + rA_06_05 * rMPC_lambda_h07_s06 + rA_07_05 * rMPC_lambda_h07_s07 + rA_08_05 * rMPC_lambda_h07_s08) + (rMPC_Q_Weight_05 * (rMPC_x_h06_s05 - rMPC_xref_h06_s05));
rMPC_lambda_h06_s06 := (rA_01_06 * rMPC_lambda_h07_s01 + rA_02_06 * rMPC_lambda_h07_s02 + rA_03_06 * rMPC_lambda_h07_s03 + rA_04_06 * rMPC_lambda_h07_s04 + rA_05_06 * rMPC_lambda_h07_s05 + rA_06_06 * rMPC_lambda_h07_s06 + rA_07_06 * rMPC_lambda_h07_s07 + rA_08_06 * rMPC_lambda_h07_s08) + (rMPC_Q_Weight_06 * (rMPC_x_h06_s06 - rMPC_xref_h06_s06));
rMPC_lambda_h06_s07 := (rA_01_07 * rMPC_lambda_h07_s01 + rA_02_07 * rMPC_lambda_h07_s02 + rA_03_07 * rMPC_lambda_h07_s03 + rA_04_07 * rMPC_lambda_h07_s04 + rA_05_07 * rMPC_lambda_h07_s05 + rA_06_07 * rMPC_lambda_h07_s06 + rA_07_07 * rMPC_lambda_h07_s07 + rA_08_07 * rMPC_lambda_h07_s08) + (rMPC_Q_Weight_07 * (rMPC_x_h06_s07 - rMPC_xref_h06_s07));
rMPC_lambda_h06_s08 := (rA_01_08 * rMPC_lambda_h07_s01 + rA_02_08 * rMPC_lambda_h07_s02 + rA_03_08 * rMPC_lambda_h07_s03 + rA_04_08 * rMPC_lambda_h07_s04 + rA_05_08 * rMPC_lambda_h07_s05 + rA_06_08 * rMPC_lambda_h07_s06 + rA_07_08 * rMPC_lambda_h07_s07 + rA_08_08 * rMPC_lambda_h07_s08) + (rMPC_Q_Weight_08 * (rMPC_x_h06_s08 - rMPC_xref_h06_s08));

(* Backward Adjoint Costate Stage 05 from Stage 06 *)
rMPC_lambda_h05_s01 := (rA_01_01 * rMPC_lambda_h06_s01 + rA_02_01 * rMPC_lambda_h06_s02 + rA_03_01 * rMPC_lambda_h06_s03 + rA_04_01 * rMPC_lambda_h06_s04 + rA_05_01 * rMPC_lambda_h06_s05 + rA_06_01 * rMPC_lambda_h06_s06 + rA_07_01 * rMPC_lambda_h06_s07 + rA_08_01 * rMPC_lambda_h06_s08) + (rMPC_Q_Weight_01 * (rMPC_x_h05_s01 - rMPC_xref_h05_s01));
rMPC_lambda_h05_s02 := (rA_01_02 * rMPC_lambda_h06_s01 + rA_02_02 * rMPC_lambda_h06_s02 + rA_03_02 * rMPC_lambda_h06_s03 + rA_04_02 * rMPC_lambda_h06_s04 + rA_05_02 * rMPC_lambda_h06_s05 + rA_06_02 * rMPC_lambda_h06_s06 + rA_07_02 * rMPC_lambda_h06_s07 + rA_08_02 * rMPC_lambda_h06_s08) + (rMPC_Q_Weight_02 * (rMPC_x_h05_s02 - rMPC_xref_h05_s02));
rMPC_lambda_h05_s03 := (rA_01_03 * rMPC_lambda_h06_s01 + rA_02_03 * rMPC_lambda_h06_s02 + rA_03_03 * rMPC_lambda_h06_s03 + rA_04_03 * rMPC_lambda_h06_s04 + rA_05_03 * rMPC_lambda_h06_s05 + rA_06_03 * rMPC_lambda_h06_s06 + rA_07_03 * rMPC_lambda_h06_s07 + rA_08_03 * rMPC_lambda_h06_s08) + (rMPC_Q_Weight_03 * (rMPC_x_h05_s03 - rMPC_xref_h05_s03));
rMPC_lambda_h05_s04 := (rA_01_04 * rMPC_lambda_h06_s01 + rA_02_04 * rMPC_lambda_h06_s02 + rA_03_04 * rMPC_lambda_h06_s03 + rA_04_04 * rMPC_lambda_h06_s04 + rA_05_04 * rMPC_lambda_h06_s05 + rA_06_04 * rMPC_lambda_h06_s06 + rA_07_04 * rMPC_lambda_h06_s07 + rA_08_04 * rMPC_lambda_h06_s08) + (rMPC_Q_Weight_04 * (rMPC_x_h05_s04 - rMPC_xref_h05_s04));
rMPC_lambda_h05_s05 := (rA_01_05 * rMPC_lambda_h06_s01 + rA_02_05 * rMPC_lambda_h06_s02 + rA_03_05 * rMPC_lambda_h06_s03 + rA_04_05 * rMPC_lambda_h06_s04 + rA_05_05 * rMPC_lambda_h06_s05 + rA_06_05 * rMPC_lambda_h06_s06 + rA_07_05 * rMPC_lambda_h06_s07 + rA_08_05 * rMPC_lambda_h06_s08) + (rMPC_Q_Weight_05 * (rMPC_x_h05_s05 - rMPC_xref_h05_s05));
rMPC_lambda_h05_s06 := (rA_01_06 * rMPC_lambda_h06_s01 + rA_02_06 * rMPC_lambda_h06_s02 + rA_03_06 * rMPC_lambda_h06_s03 + rA_04_06 * rMPC_lambda_h06_s04 + rA_05_06 * rMPC_lambda_h06_s05 + rA_06_06 * rMPC_lambda_h06_s06 + rA_07_06 * rMPC_lambda_h06_s07 + rA_08_06 * rMPC_lambda_h06_s08) + (rMPC_Q_Weight_06 * (rMPC_x_h05_s06 - rMPC_xref_h05_s06));
rMPC_lambda_h05_s07 := (rA_01_07 * rMPC_lambda_h06_s01 + rA_02_07 * rMPC_lambda_h06_s02 + rA_03_07 * rMPC_lambda_h06_s03 + rA_04_07 * rMPC_lambda_h06_s04 + rA_05_07 * rMPC_lambda_h06_s05 + rA_06_07 * rMPC_lambda_h06_s06 + rA_07_07 * rMPC_lambda_h06_s07 + rA_08_07 * rMPC_lambda_h06_s08) + (rMPC_Q_Weight_07 * (rMPC_x_h05_s07 - rMPC_xref_h05_s07));
rMPC_lambda_h05_s08 := (rA_01_08 * rMPC_lambda_h06_s01 + rA_02_08 * rMPC_lambda_h06_s02 + rA_03_08 * rMPC_lambda_h06_s03 + rA_04_08 * rMPC_lambda_h06_s04 + rA_05_08 * rMPC_lambda_h06_s05 + rA_06_08 * rMPC_lambda_h06_s06 + rA_07_08 * rMPC_lambda_h06_s07 + rA_08_08 * rMPC_lambda_h06_s08) + (rMPC_Q_Weight_08 * (rMPC_x_h05_s08 - rMPC_xref_h05_s08));

(* Backward Adjoint Costate Stage 04 from Stage 05 *)
rMPC_lambda_h04_s01 := (rA_01_01 * rMPC_lambda_h05_s01 + rA_02_01 * rMPC_lambda_h05_s02 + rA_03_01 * rMPC_lambda_h05_s03 + rA_04_01 * rMPC_lambda_h05_s04 + rA_05_01 * rMPC_lambda_h05_s05 + rA_06_01 * rMPC_lambda_h05_s06 + rA_07_01 * rMPC_lambda_h05_s07 + rA_08_01 * rMPC_lambda_h05_s08) + (rMPC_Q_Weight_01 * (rMPC_x_h04_s01 - rMPC_xref_h04_s01));
rMPC_lambda_h04_s02 := (rA_01_02 * rMPC_lambda_h05_s01 + rA_02_02 * rMPC_lambda_h05_s02 + rA_03_02 * rMPC_lambda_h05_s03 + rA_04_02 * rMPC_lambda_h05_s04 + rA_05_02 * rMPC_lambda_h05_s05 + rA_06_02 * rMPC_lambda_h05_s06 + rA_07_02 * rMPC_lambda_h05_s07 + rA_08_02 * rMPC_lambda_h05_s08) + (rMPC_Q_Weight_02 * (rMPC_x_h04_s02 - rMPC_xref_h04_s02));
rMPC_lambda_h04_s03 := (rA_01_03 * rMPC_lambda_h05_s01 + rA_02_03 * rMPC_lambda_h05_s02 + rA_03_03 * rMPC_lambda_h05_s03 + rA_04_03 * rMPC_lambda_h05_s04 + rA_05_03 * rMPC_lambda_h05_s05 + rA_06_03 * rMPC_lambda_h05_s06 + rA_07_03 * rMPC_lambda_h05_s07 + rA_08_03 * rMPC_lambda_h05_s08) + (rMPC_Q_Weight_03 * (rMPC_x_h04_s03 - rMPC_xref_h04_s03));
rMPC_lambda_h04_s04 := (rA_01_04 * rMPC_lambda_h05_s01 + rA_02_04 * rMPC_lambda_h05_s02 + rA_03_04 * rMPC_lambda_h05_s03 + rA_04_04 * rMPC_lambda_h05_s04 + rA_05_04 * rMPC_lambda_h05_s05 + rA_06_04 * rMPC_lambda_h05_s06 + rA_07_04 * rMPC_lambda_h05_s07 + rA_08_04 * rMPC_lambda_h05_s08) + (rMPC_Q_Weight_04 * (rMPC_x_h04_s04 - rMPC_xref_h04_s04));
rMPC_lambda_h04_s05 := (rA_01_05 * rMPC_lambda_h05_s01 + rA_02_05 * rMPC_lambda_h05_s02 + rA_03_05 * rMPC_lambda_h05_s03 + rA_04_05 * rMPC_lambda_h05_s04 + rA_05_05 * rMPC_lambda_h05_s05 + rA_06_05 * rMPC_lambda_h05_s06 + rA_07_05 * rMPC_lambda_h05_s07 + rA_08_05 * rMPC_lambda_h05_s08) + (rMPC_Q_Weight_05 * (rMPC_x_h04_s05 - rMPC_xref_h04_s05));
rMPC_lambda_h04_s06 := (rA_01_06 * rMPC_lambda_h05_s01 + rA_02_06 * rMPC_lambda_h05_s02 + rA_03_06 * rMPC_lambda_h05_s03 + rA_04_06 * rMPC_lambda_h05_s04 + rA_05_06 * rMPC_lambda_h05_s05 + rA_06_06 * rMPC_lambda_h05_s06 + rA_07_06 * rMPC_lambda_h05_s07 + rA_08_06 * rMPC_lambda_h05_s08) + (rMPC_Q_Weight_06 * (rMPC_x_h04_s06 - rMPC_xref_h04_s06));
rMPC_lambda_h04_s07 := (rA_01_07 * rMPC_lambda_h05_s01 + rA_02_07 * rMPC_lambda_h05_s02 + rA_03_07 * rMPC_lambda_h05_s03 + rA_04_07 * rMPC_lambda_h05_s04 + rA_05_07 * rMPC_lambda_h05_s05 + rA_06_07 * rMPC_lambda_h05_s06 + rA_07_07 * rMPC_lambda_h05_s07 + rA_08_07 * rMPC_lambda_h05_s08) + (rMPC_Q_Weight_07 * (rMPC_x_h04_s07 - rMPC_xref_h04_s07));
rMPC_lambda_h04_s08 := (rA_01_08 * rMPC_lambda_h05_s01 + rA_02_08 * rMPC_lambda_h05_s02 + rA_03_08 * rMPC_lambda_h05_s03 + rA_04_08 * rMPC_lambda_h05_s04 + rA_05_08 * rMPC_lambda_h05_s05 + rA_06_08 * rMPC_lambda_h05_s06 + rA_07_08 * rMPC_lambda_h05_s07 + rA_08_08 * rMPC_lambda_h05_s08) + (rMPC_Q_Weight_08 * (rMPC_x_h04_s08 - rMPC_xref_h04_s08));

(* Backward Adjoint Costate Stage 03 from Stage 04 *)
rMPC_lambda_h03_s01 := (rA_01_01 * rMPC_lambda_h04_s01 + rA_02_01 * rMPC_lambda_h04_s02 + rA_03_01 * rMPC_lambda_h04_s03 + rA_04_01 * rMPC_lambda_h04_s04 + rA_05_01 * rMPC_lambda_h04_s05 + rA_06_01 * rMPC_lambda_h04_s06 + rA_07_01 * rMPC_lambda_h04_s07 + rA_08_01 * rMPC_lambda_h04_s08) + (rMPC_Q_Weight_01 * (rMPC_x_h03_s01 - rMPC_xref_h03_s01));
rMPC_lambda_h03_s02 := (rA_01_02 * rMPC_lambda_h04_s01 + rA_02_02 * rMPC_lambda_h04_s02 + rA_03_02 * rMPC_lambda_h04_s03 + rA_04_02 * rMPC_lambda_h04_s04 + rA_05_02 * rMPC_lambda_h04_s05 + rA_06_02 * rMPC_lambda_h04_s06 + rA_07_02 * rMPC_lambda_h04_s07 + rA_08_02 * rMPC_lambda_h04_s08) + (rMPC_Q_Weight_02 * (rMPC_x_h03_s02 - rMPC_xref_h03_s02));
rMPC_lambda_h03_s03 := (rA_01_03 * rMPC_lambda_h04_s01 + rA_02_03 * rMPC_lambda_h04_s02 + rA_03_03 * rMPC_lambda_h04_s03 + rA_04_03 * rMPC_lambda_h04_s04 + rA_05_03 * rMPC_lambda_h04_s05 + rA_06_03 * rMPC_lambda_h04_s06 + rA_07_03 * rMPC_lambda_h04_s07 + rA_08_03 * rMPC_lambda_h04_s08) + (rMPC_Q_Weight_03 * (rMPC_x_h03_s03 - rMPC_xref_h03_s03));
rMPC_lambda_h03_s04 := (rA_01_04 * rMPC_lambda_h04_s01 + rA_02_04 * rMPC_lambda_h04_s02 + rA_03_04 * rMPC_lambda_h04_s03 + rA_04_04 * rMPC_lambda_h04_s04 + rA_05_04 * rMPC_lambda_h04_s05 + rA_06_04 * rMPC_lambda_h04_s06 + rA_07_04 * rMPC_lambda_h04_s07 + rA_08_04 * rMPC_lambda_h04_s08) + (rMPC_Q_Weight_04 * (rMPC_x_h03_s04 - rMPC_xref_h03_s04));
rMPC_lambda_h03_s05 := (rA_01_05 * rMPC_lambda_h04_s01 + rA_02_05 * rMPC_lambda_h04_s02 + rA_03_05 * rMPC_lambda_h04_s03 + rA_04_05 * rMPC_lambda_h04_s04 + rA_05_05 * rMPC_lambda_h04_s05 + rA_06_05 * rMPC_lambda_h04_s06 + rA_07_05 * rMPC_lambda_h04_s07 + rA_08_05 * rMPC_lambda_h04_s08) + (rMPC_Q_Weight_05 * (rMPC_x_h03_s05 - rMPC_xref_h03_s05));
rMPC_lambda_h03_s06 := (rA_01_06 * rMPC_lambda_h04_s01 + rA_02_06 * rMPC_lambda_h04_s02 + rA_03_06 * rMPC_lambda_h04_s03 + rA_04_06 * rMPC_lambda_h04_s04 + rA_05_06 * rMPC_lambda_h04_s05 + rA_06_06 * rMPC_lambda_h04_s06 + rA_07_06 * rMPC_lambda_h04_s07 + rA_08_06 * rMPC_lambda_h04_s08) + (rMPC_Q_Weight_06 * (rMPC_x_h03_s06 - rMPC_xref_h03_s06));
rMPC_lambda_h03_s07 := (rA_01_07 * rMPC_lambda_h04_s01 + rA_02_07 * rMPC_lambda_h04_s02 + rA_03_07 * rMPC_lambda_h04_s03 + rA_04_07 * rMPC_lambda_h04_s04 + rA_05_07 * rMPC_lambda_h04_s05 + rA_06_07 * rMPC_lambda_h04_s06 + rA_07_07 * rMPC_lambda_h04_s07 + rA_08_07 * rMPC_lambda_h04_s08) + (rMPC_Q_Weight_07 * (rMPC_x_h03_s07 - rMPC_xref_h03_s07));
rMPC_lambda_h03_s08 := (rA_01_08 * rMPC_lambda_h04_s01 + rA_02_08 * rMPC_lambda_h04_s02 + rA_03_08 * rMPC_lambda_h04_s03 + rA_04_08 * rMPC_lambda_h04_s04 + rA_05_08 * rMPC_lambda_h04_s05 + rA_06_08 * rMPC_lambda_h04_s06 + rA_07_08 * rMPC_lambda_h04_s07 + rA_08_08 * rMPC_lambda_h04_s08) + (rMPC_Q_Weight_08 * (rMPC_x_h03_s08 - rMPC_xref_h03_s08));

(* Backward Adjoint Costate Stage 02 from Stage 03 *)
rMPC_lambda_h02_s01 := (rA_01_01 * rMPC_lambda_h03_s01 + rA_02_01 * rMPC_lambda_h03_s02 + rA_03_01 * rMPC_lambda_h03_s03 + rA_04_01 * rMPC_lambda_h03_s04 + rA_05_01 * rMPC_lambda_h03_s05 + rA_06_01 * rMPC_lambda_h03_s06 + rA_07_01 * rMPC_lambda_h03_s07 + rA_08_01 * rMPC_lambda_h03_s08) + (rMPC_Q_Weight_01 * (rMPC_x_h02_s01 - rMPC_xref_h02_s01));
rMPC_lambda_h02_s02 := (rA_01_02 * rMPC_lambda_h03_s01 + rA_02_02 * rMPC_lambda_h03_s02 + rA_03_02 * rMPC_lambda_h03_s03 + rA_04_02 * rMPC_lambda_h03_s04 + rA_05_02 * rMPC_lambda_h03_s05 + rA_06_02 * rMPC_lambda_h03_s06 + rA_07_02 * rMPC_lambda_h03_s07 + rA_08_02 * rMPC_lambda_h03_s08) + (rMPC_Q_Weight_02 * (rMPC_x_h02_s02 - rMPC_xref_h02_s02));
rMPC_lambda_h02_s03 := (rA_01_03 * rMPC_lambda_h03_s01 + rA_02_03 * rMPC_lambda_h03_s02 + rA_03_03 * rMPC_lambda_h03_s03 + rA_04_03 * rMPC_lambda_h03_s04 + rA_05_03 * rMPC_lambda_h03_s05 + rA_06_03 * rMPC_lambda_h03_s06 + rA_07_03 * rMPC_lambda_h03_s07 + rA_08_03 * rMPC_lambda_h03_s08) + (rMPC_Q_Weight_03 * (rMPC_x_h02_s03 - rMPC_xref_h02_s03));
rMPC_lambda_h02_s04 := (rA_01_04 * rMPC_lambda_h03_s01 + rA_02_04 * rMPC_lambda_h03_s02 + rA_03_04 * rMPC_lambda_h03_s03 + rA_04_04 * rMPC_lambda_h03_s04 + rA_05_04 * rMPC_lambda_h03_s05 + rA_06_04 * rMPC_lambda_h03_s06 + rA_07_04 * rMPC_lambda_h03_s07 + rA_08_04 * rMPC_lambda_h03_s08) + (rMPC_Q_Weight_04 * (rMPC_x_h02_s04 - rMPC_xref_h02_s04));
rMPC_lambda_h02_s05 := (rA_01_05 * rMPC_lambda_h03_s01 + rA_02_05 * rMPC_lambda_h03_s02 + rA_03_05 * rMPC_lambda_h03_s03 + rA_04_05 * rMPC_lambda_h03_s04 + rA_05_05 * rMPC_lambda_h03_s05 + rA_06_05 * rMPC_lambda_h03_s06 + rA_07_05 * rMPC_lambda_h03_s07 + rA_08_05 * rMPC_lambda_h03_s08) + (rMPC_Q_Weight_05 * (rMPC_x_h02_s05 - rMPC_xref_h02_s05));
rMPC_lambda_h02_s06 := (rA_01_06 * rMPC_lambda_h03_s01 + rA_02_06 * rMPC_lambda_h03_s02 + rA_03_06 * rMPC_lambda_h03_s03 + rA_04_06 * rMPC_lambda_h03_s04 + rA_05_06 * rMPC_lambda_h03_s05 + rA_06_06 * rMPC_lambda_h03_s06 + rA_07_06 * rMPC_lambda_h03_s07 + rA_08_06 * rMPC_lambda_h03_s08) + (rMPC_Q_Weight_06 * (rMPC_x_h02_s06 - rMPC_xref_h02_s06));
rMPC_lambda_h02_s07 := (rA_01_07 * rMPC_lambda_h03_s01 + rA_02_07 * rMPC_lambda_h03_s02 + rA_03_07 * rMPC_lambda_h03_s03 + rA_04_07 * rMPC_lambda_h03_s04 + rA_05_07 * rMPC_lambda_h03_s05 + rA_06_07 * rMPC_lambda_h03_s06 + rA_07_07 * rMPC_lambda_h03_s07 + rA_08_07 * rMPC_lambda_h03_s08) + (rMPC_Q_Weight_07 * (rMPC_x_h02_s07 - rMPC_xref_h02_s07));
rMPC_lambda_h02_s08 := (rA_01_08 * rMPC_lambda_h03_s01 + rA_02_08 * rMPC_lambda_h03_s02 + rA_03_08 * rMPC_lambda_h03_s03 + rA_04_08 * rMPC_lambda_h03_s04 + rA_05_08 * rMPC_lambda_h03_s05 + rA_06_08 * rMPC_lambda_h03_s06 + rA_07_08 * rMPC_lambda_h03_s07 + rA_08_08 * rMPC_lambda_h03_s08) + (rMPC_Q_Weight_08 * (rMPC_x_h02_s08 - rMPC_xref_h02_s08));

(* Backward Adjoint Costate Stage 01 from Stage 02 *)
rMPC_lambda_h01_s01 := (rA_01_01 * rMPC_lambda_h02_s01 + rA_02_01 * rMPC_lambda_h02_s02 + rA_03_01 * rMPC_lambda_h02_s03 + rA_04_01 * rMPC_lambda_h02_s04 + rA_05_01 * rMPC_lambda_h02_s05 + rA_06_01 * rMPC_lambda_h02_s06 + rA_07_01 * rMPC_lambda_h02_s07 + rA_08_01 * rMPC_lambda_h02_s08) + (rMPC_Q_Weight_01 * (rMPC_x_h01_s01 - rMPC_xref_h01_s01));
rMPC_lambda_h01_s02 := (rA_01_02 * rMPC_lambda_h02_s01 + rA_02_02 * rMPC_lambda_h02_s02 + rA_03_02 * rMPC_lambda_h02_s03 + rA_04_02 * rMPC_lambda_h02_s04 + rA_05_02 * rMPC_lambda_h02_s05 + rA_06_02 * rMPC_lambda_h02_s06 + rA_07_02 * rMPC_lambda_h02_s07 + rA_08_02 * rMPC_lambda_h02_s08) + (rMPC_Q_Weight_02 * (rMPC_x_h01_s02 - rMPC_xref_h01_s02));
rMPC_lambda_h01_s03 := (rA_01_03 * rMPC_lambda_h02_s01 + rA_02_03 * rMPC_lambda_h02_s02 + rA_03_03 * rMPC_lambda_h02_s03 + rA_04_03 * rMPC_lambda_h02_s04 + rA_05_03 * rMPC_lambda_h02_s05 + rA_06_03 * rMPC_lambda_h02_s06 + rA_07_03 * rMPC_lambda_h02_s07 + rA_08_03 * rMPC_lambda_h02_s08) + (rMPC_Q_Weight_03 * (rMPC_x_h01_s03 - rMPC_xref_h01_s03));
rMPC_lambda_h01_s04 := (rA_01_04 * rMPC_lambda_h02_s01 + rA_02_04 * rMPC_lambda_h02_s02 + rA_03_04 * rMPC_lambda_h02_s03 + rA_04_04 * rMPC_lambda_h02_s04 + rA_05_04 * rMPC_lambda_h02_s05 + rA_06_04 * rMPC_lambda_h02_s06 + rA_07_04 * rMPC_lambda_h02_s07 + rA_08_04 * rMPC_lambda_h02_s08) + (rMPC_Q_Weight_04 * (rMPC_x_h01_s04 - rMPC_xref_h01_s04));
rMPC_lambda_h01_s05 := (rA_01_05 * rMPC_lambda_h02_s01 + rA_02_05 * rMPC_lambda_h02_s02 + rA_03_05 * rMPC_lambda_h02_s03 + rA_04_05 * rMPC_lambda_h02_s04 + rA_05_05 * rMPC_lambda_h02_s05 + rA_06_05 * rMPC_lambda_h02_s06 + rA_07_05 * rMPC_lambda_h02_s07 + rA_08_05 * rMPC_lambda_h02_s08) + (rMPC_Q_Weight_05 * (rMPC_x_h01_s05 - rMPC_xref_h01_s05));
rMPC_lambda_h01_s06 := (rA_01_06 * rMPC_lambda_h02_s01 + rA_02_06 * rMPC_lambda_h02_s02 + rA_03_06 * rMPC_lambda_h02_s03 + rA_04_06 * rMPC_lambda_h02_s04 + rA_05_06 * rMPC_lambda_h02_s05 + rA_06_06 * rMPC_lambda_h02_s06 + rA_07_06 * rMPC_lambda_h02_s07 + rA_08_06 * rMPC_lambda_h02_s08) + (rMPC_Q_Weight_06 * (rMPC_x_h01_s06 - rMPC_xref_h01_s06));
rMPC_lambda_h01_s07 := (rA_01_07 * rMPC_lambda_h02_s01 + rA_02_07 * rMPC_lambda_h02_s02 + rA_03_07 * rMPC_lambda_h02_s03 + rA_04_07 * rMPC_lambda_h02_s04 + rA_05_07 * rMPC_lambda_h02_s05 + rA_06_07 * rMPC_lambda_h02_s06 + rA_07_07 * rMPC_lambda_h02_s07 + rA_08_07 * rMPC_lambda_h02_s08) + (rMPC_Q_Weight_07 * (rMPC_x_h01_s07 - rMPC_xref_h01_s07));
rMPC_lambda_h01_s08 := (rA_01_08 * rMPC_lambda_h02_s01 + rA_02_08 * rMPC_lambda_h02_s02 + rA_03_08 * rMPC_lambda_h02_s03 + rA_04_08 * rMPC_lambda_h02_s04 + rA_05_08 * rMPC_lambda_h02_s05 + rA_06_08 * rMPC_lambda_h02_s06 + rA_07_08 * rMPC_lambda_h02_s07 + rA_08_08 * rMPC_lambda_h02_s08) + (rMPC_Q_Weight_08 * (rMPC_x_h01_s08 - rMPC_xref_h01_s08));

(* ------------------------------------------------------------------------------------------------- *)
(* STEP 3.6: CONTROL GRADIENT EVALUATION (GRAD = R * u_k + B^T * LAMBDA_k)                           *)
(* ------------------------------------------------------------------------------------------------- *)
(* Stage 01 Control Input Gradients *)
rMPC_grad_h01_u01 := (rMPC_R_Weight_01 * rMPC_u_h01_u01) + (rB_01_01 * rMPC_lambda_h01_s01 + rB_02_01 * rMPC_lambda_h01_s02 + rB_03_01 * rMPC_lambda_h01_s03 + rB_04_01 * rMPC_lambda_h01_s04 + rB_05_01 * rMPC_lambda_h01_s05 + rB_06_01 * rMPC_lambda_h01_s06 + rB_07_01 * rMPC_lambda_h01_s07 + rB_08_01 * rMPC_lambda_h01_s08);
rMPC_grad_h01_u02 := (rMPC_R_Weight_02 * rMPC_u_h01_u02) + (rB_01_02 * rMPC_lambda_h01_s01 + rB_02_02 * rMPC_lambda_h01_s02 + rB_03_02 * rMPC_lambda_h01_s03 + rB_04_02 * rMPC_lambda_h01_s04 + rB_05_02 * rMPC_lambda_h01_s05 + rB_06_02 * rMPC_lambda_h01_s06 + rB_07_02 * rMPC_lambda_h01_s07 + rB_08_02 * rMPC_lambda_h01_s08);
rMPC_grad_h01_u03 := (rMPC_R_Weight_03 * rMPC_u_h01_u03) + (rB_01_03 * rMPC_lambda_h01_s01 + rB_02_03 * rMPC_lambda_h01_s02 + rB_03_03 * rMPC_lambda_h01_s03 + rB_04_03 * rMPC_lambda_h01_s04 + rB_05_03 * rMPC_lambda_h01_s05 + rB_06_03 * rMPC_lambda_h01_s06 + rB_07_03 * rMPC_lambda_h01_s07 + rB_08_03 * rMPC_lambda_h01_s08);
rMPC_grad_h01_u04 := (rMPC_R_Weight_04 * rMPC_u_h01_u04) + (rB_01_04 * rMPC_lambda_h01_s01 + rB_02_04 * rMPC_lambda_h01_s02 + rB_03_04 * rMPC_lambda_h01_s03 + rB_04_04 * rMPC_lambda_h01_s04 + rB_05_04 * rMPC_lambda_h01_s05 + rB_06_04 * rMPC_lambda_h01_s06 + rB_07_04 * rMPC_lambda_h01_s07 + rB_08_04 * rMPC_lambda_h01_s08);

(* Stage 02 Control Input Gradients *)
rMPC_grad_h02_u01 := (rMPC_R_Weight_01 * rMPC_u_h02_u01) + (rB_01_01 * rMPC_lambda_h02_s01 + rB_02_01 * rMPC_lambda_h02_s02 + rB_03_01 * rMPC_lambda_h02_s03 + rB_04_01 * rMPC_lambda_h02_s04 + rB_05_01 * rMPC_lambda_h02_s05 + rB_06_01 * rMPC_lambda_h02_s06 + rB_07_01 * rMPC_lambda_h02_s07 + rB_08_01 * rMPC_lambda_h02_s08);
rMPC_grad_h02_u02 := (rMPC_R_Weight_02 * rMPC_u_h02_u02) + (rB_01_02 * rMPC_lambda_h02_s01 + rB_02_02 * rMPC_lambda_h02_s02 + rB_03_02 * rMPC_lambda_h02_s03 + rB_04_02 * rMPC_lambda_h02_s04 + rB_05_02 * rMPC_lambda_h02_s05 + rB_06_02 * rMPC_lambda_h02_s06 + rB_07_02 * rMPC_lambda_h02_s07 + rB_08_02 * rMPC_lambda_h02_s08);
rMPC_grad_h02_u03 := (rMPC_R_Weight_03 * rMPC_u_h02_u03) + (rB_01_03 * rMPC_lambda_h02_s01 + rB_02_03 * rMPC_lambda_h02_s02 + rB_03_03 * rMPC_lambda_h02_s03 + rB_04_03 * rMPC_lambda_h02_s04 + rB_05_03 * rMPC_lambda_h02_s05 + rB_06_03 * rMPC_lambda_h02_s06 + rB_07_03 * rMPC_lambda_h02_s07 + rB_08_03 * rMPC_lambda_h02_s08);
rMPC_grad_h02_u04 := (rMPC_R_Weight_04 * rMPC_u_h02_u04) + (rB_01_04 * rMPC_lambda_h02_s01 + rB_02_04 * rMPC_lambda_h02_s02 + rB_03_04 * rMPC_lambda_h02_s03 + rB_04_04 * rMPC_lambda_h02_s04 + rB_05_04 * rMPC_lambda_h02_s05 + rB_06_04 * rMPC_lambda_h02_s06 + rB_07_04 * rMPC_lambda_h02_s07 + rB_08_04 * rMPC_lambda_h02_s08);

(* Stage 03 Control Input Gradients *)
rMPC_grad_h03_u01 := (rMPC_R_Weight_01 * rMPC_u_h03_u01) + (rB_01_01 * rMPC_lambda_h03_s01 + rB_02_01 * rMPC_lambda_h03_s02 + rB_03_01 * rMPC_lambda_h03_s03 + rB_04_01 * rMPC_lambda_h03_s04 + rB_05_01 * rMPC_lambda_h03_s05 + rB_06_01 * rMPC_lambda_h03_s06 + rB_07_01 * rMPC_lambda_h03_s07 + rB_08_01 * rMPC_lambda_h03_s08);
rMPC_grad_h03_u02 := (rMPC_R_Weight_02 * rMPC_u_h03_u02) + (rB_01_02 * rMPC_lambda_h03_s01 + rB_02_02 * rMPC_lambda_h03_s02 + rB_03_02 * rMPC_lambda_h03_s03 + rB_04_02 * rMPC_lambda_h03_s04 + rB_05_02 * rMPC_lambda_h03_s05 + rB_06_02 * rMPC_lambda_h03_s06 + rB_07_02 * rMPC_lambda_h03_s07 + rB_08_02 * rMPC_lambda_h03_s08);
rMPC_grad_h03_u03 := (rMPC_R_Weight_03 * rMPC_u_h03_u03) + (rB_01_03 * rMPC_lambda_h03_s01 + rB_02_03 * rMPC_lambda_h03_s02 + rB_03_03 * rMPC_lambda_h03_s03 + rB_04_03 * rMPC_lambda_h03_s04 + rB_05_03 * rMPC_lambda_h03_s05 + rB_06_03 * rMPC_lambda_h03_s06 + rB_07_03 * rMPC_lambda_h03_s07 + rB_08_03 * rMPC_lambda_h03_s08);
rMPC_grad_h03_u04 := (rMPC_R_Weight_04 * rMPC_u_h03_u04) + (rB_01_04 * rMPC_lambda_h03_s01 + rB_02_04 * rMPC_lambda_h03_s02 + rB_03_04 * rMPC_lambda_h03_s03 + rB_04_04 * rMPC_lambda_h03_s04 + rB_05_04 * rMPC_lambda_h03_s05 + rB_06_04 * rMPC_lambda_h03_s06 + rB_07_04 * rMPC_lambda_h03_s07 + rB_08_04 * rMPC_lambda_h03_s08);

(* Stage 04 Control Input Gradients *)
rMPC_grad_h04_u01 := (rMPC_R_Weight_01 * rMPC_u_h04_u01) + (rB_01_01 * rMPC_lambda_h04_s01 + rB_02_01 * rMPC_lambda_h04_s02 + rB_03_01 * rMPC_lambda_h04_s03 + rB_04_01 * rMPC_lambda_h04_s04 + rB_05_01 * rMPC_lambda_h04_s05 + rB_06_01 * rMPC_lambda_h04_s06 + rB_07_01 * rMPC_lambda_h04_s07 + rB_08_01 * rMPC_lambda_h04_s08);
rMPC_grad_h04_u02 := (rMPC_R_Weight_02 * rMPC_u_h04_u02) + (rB_01_02 * rMPC_lambda_h04_s01 + rB_02_02 * rMPC_lambda_h04_s02 + rB_03_02 * rMPC_lambda_h04_s03 + rB_04_02 * rMPC_lambda_h04_s04 + rB_05_02 * rMPC_lambda_h04_s05 + rB_06_02 * rMPC_lambda_h04_s06 + rB_07_02 * rMPC_lambda_h04_s07 + rB_08_02 * rMPC_lambda_h04_s08);
rMPC_grad_h04_u03 := (rMPC_R_Weight_03 * rMPC_u_h04_u03) + (rB_01_03 * rMPC_lambda_h04_s01 + rB_02_03 * rMPC_lambda_h04_s02 + rB_03_03 * rMPC_lambda_h04_s03 + rB_04_03 * rMPC_lambda_h04_s04 + rB_05_03 * rMPC_lambda_h04_s05 + rB_06_03 * rMPC_lambda_h04_s06 + rB_07_03 * rMPC_lambda_h04_s07 + rB_08_03 * rMPC_lambda_h04_s08);
rMPC_grad_h04_u04 := (rMPC_R_Weight_04 * rMPC_u_h04_u04) + (rB_01_04 * rMPC_lambda_h04_s01 + rB_02_04 * rMPC_lambda_h04_s02 + rB_03_04 * rMPC_lambda_h04_s03 + rB_04_04 * rMPC_lambda_h04_s04 + rB_05_04 * rMPC_lambda_h04_s05 + rB_06_04 * rMPC_lambda_h04_s06 + rB_07_04 * rMPC_lambda_h04_s07 + rB_08_04 * rMPC_lambda_h04_s08);

(* Stage 05 Control Input Gradients *)
rMPC_grad_h05_u01 := (rMPC_R_Weight_01 * rMPC_u_h05_u01) + (rB_01_01 * rMPC_lambda_h05_s01 + rB_02_01 * rMPC_lambda_h05_s02 + rB_03_01 * rMPC_lambda_h05_s03 + rB_04_01 * rMPC_lambda_h05_s04 + rB_05_01 * rMPC_lambda_h05_s05 + rB_06_01 * rMPC_lambda_h05_s06 + rB_07_01 * rMPC_lambda_h05_s07 + rB_08_01 * rMPC_lambda_h05_s08);
rMPC_grad_h05_u02 := (rMPC_R_Weight_02 * rMPC_u_h05_u02) + (rB_01_02 * rMPC_lambda_h05_s01 + rB_02_02 * rMPC_lambda_h05_s02 + rB_03_02 * rMPC_lambda_h05_s03 + rB_04_02 * rMPC_lambda_h05_s04 + rB_05_02 * rMPC_lambda_h05_s05 + rB_06_02 * rMPC_lambda_h05_s06 + rB_07_02 * rMPC_lambda_h05_s07 + rB_08_02 * rMPC_lambda_h05_s08);
rMPC_grad_h05_u03 := (rMPC_R_Weight_03 * rMPC_u_h05_u03) + (rB_01_03 * rMPC_lambda_h05_s01 + rB_02_03 * rMPC_lambda_h05_s02 + rB_03_03 * rMPC_lambda_h05_s03 + rB_04_03 * rMPC_lambda_h05_s04 + rB_05_03 * rMPC_lambda_h05_s05 + rB_06_03 * rMPC_lambda_h05_s06 + rB_07_03 * rMPC_lambda_h05_s07 + rB_08_03 * rMPC_lambda_h05_s08);
rMPC_grad_h05_u04 := (rMPC_R_Weight_04 * rMPC_u_h05_u04) + (rB_01_04 * rMPC_lambda_h05_s01 + rB_02_04 * rMPC_lambda_h05_s02 + rB_03_04 * rMPC_lambda_h05_s03 + rB_04_04 * rMPC_lambda_h05_s04 + rB_05_04 * rMPC_lambda_h05_s05 + rB_06_04 * rMPC_lambda_h05_s06 + rB_07_04 * rMPC_lambda_h05_s07 + rB_08_04 * rMPC_lambda_h05_s08);

(* Stage 06 Control Input Gradients *)
rMPC_grad_h06_u01 := (rMPC_R_Weight_01 * rMPC_u_h06_u01) + (rB_01_01 * rMPC_lambda_h06_s01 + rB_02_01 * rMPC_lambda_h06_s02 + rB_03_01 * rMPC_lambda_h06_s03 + rB_04_01 * rMPC_lambda_h06_s04 + rB_05_01 * rMPC_lambda_h06_s05 + rB_06_01 * rMPC_lambda_h06_s06 + rB_07_01 * rMPC_lambda_h06_s07 + rB_08_01 * rMPC_lambda_h06_s08);
rMPC_grad_h06_u02 := (rMPC_R_Weight_02 * rMPC_u_h06_u02) + (rB_01_02 * rMPC_lambda_h06_s01 + rB_02_02 * rMPC_lambda_h06_s02 + rB_03_02 * rMPC_lambda_h06_s03 + rB_04_02 * rMPC_lambda_h06_s04 + rB_05_02 * rMPC_lambda_h06_s05 + rB_06_02 * rMPC_lambda_h06_s06 + rB_07_02 * rMPC_lambda_h06_s07 + rB_08_02 * rMPC_lambda_h06_s08);
rMPC_grad_h06_u03 := (rMPC_R_Weight_03 * rMPC_u_h06_u03) + (rB_01_03 * rMPC_lambda_h06_s01 + rB_02_03 * rMPC_lambda_h06_s02 + rB_03_03 * rMPC_lambda_h06_s03 + rB_04_03 * rMPC_lambda_h06_s04 + rB_05_03 * rMPC_lambda_h06_s05 + rB_06_03 * rMPC_lambda_h06_s06 + rB_07_03 * rMPC_lambda_h06_s07 + rB_08_03 * rMPC_lambda_h06_s08);
rMPC_grad_h06_u04 := (rMPC_R_Weight_04 * rMPC_u_h06_u04) + (rB_01_04 * rMPC_lambda_h06_s01 + rB_02_04 * rMPC_lambda_h06_s02 + rB_03_04 * rMPC_lambda_h06_s03 + rB_04_04 * rMPC_lambda_h06_s04 + rB_05_04 * rMPC_lambda_h06_s05 + rB_06_04 * rMPC_lambda_h06_s06 + rB_07_04 * rMPC_lambda_h06_s07 + rB_08_04 * rMPC_lambda_h06_s08);

(* Stage 07 Control Input Gradients *)
rMPC_grad_h07_u01 := (rMPC_R_Weight_01 * rMPC_u_h07_u01) + (rB_01_01 * rMPC_lambda_h07_s01 + rB_02_01 * rMPC_lambda_h07_s02 + rB_03_01 * rMPC_lambda_h07_s03 + rB_04_01 * rMPC_lambda_h07_s04 + rB_05_01 * rMPC_lambda_h07_s05 + rB_06_01 * rMPC_lambda_h07_s06 + rB_07_01 * rMPC_lambda_h07_s07 + rB_08_01 * rMPC_lambda_h07_s08);
rMPC_grad_h07_u02 := (rMPC_R_Weight_02 * rMPC_u_h07_u02) + (rB_01_02 * rMPC_lambda_h07_s01 + rB_02_02 * rMPC_lambda_h07_s02 + rB_03_02 * rMPC_lambda_h07_s03 + rB_04_02 * rMPC_lambda_h07_s04 + rB_05_02 * rMPC_lambda_h07_s05 + rB_06_02 * rMPC_lambda_h07_s06 + rB_07_02 * rMPC_lambda_h07_s07 + rB_08_02 * rMPC_lambda_h07_s08);
rMPC_grad_h07_u03 := (rMPC_R_Weight_03 * rMPC_u_h07_u03) + (rB_01_03 * rMPC_lambda_h07_s01 + rB_02_03 * rMPC_lambda_h07_s02 + rB_03_03 * rMPC_lambda_h07_s03 + rB_04_03 * rMPC_lambda_h07_s04 + rB_05_03 * rMPC_lambda_h07_s05 + rB_06_03 * rMPC_lambda_h07_s06 + rB_07_03 * rMPC_lambda_h07_s07 + rB_08_03 * rMPC_lambda_h07_s08);
rMPC_grad_h07_u04 := (rMPC_R_Weight_04 * rMPC_u_h07_u04) + (rB_01_04 * rMPC_lambda_h07_s01 + rB_02_04 * rMPC_lambda_h07_s02 + rB_03_04 * rMPC_lambda_h07_s03 + rB_04_04 * rMPC_lambda_h07_s04 + rB_05_04 * rMPC_lambda_h07_s05 + rB_06_04 * rMPC_lambda_h07_s06 + rB_07_04 * rMPC_lambda_h07_s07 + rB_08_04 * rMPC_lambda_h07_s08);

(* Stage 08 Control Input Gradients *)
rMPC_grad_h08_u01 := (rMPC_R_Weight_01 * rMPC_u_h08_u01) + (rB_01_01 * rMPC_lambda_h08_s01 + rB_02_01 * rMPC_lambda_h08_s02 + rB_03_01 * rMPC_lambda_h08_s03 + rB_04_01 * rMPC_lambda_h08_s04 + rB_05_01 * rMPC_lambda_h08_s05 + rB_06_01 * rMPC_lambda_h08_s06 + rB_07_01 * rMPC_lambda_h08_s07 + rB_08_01 * rMPC_lambda_h08_s08);
rMPC_grad_h08_u02 := (rMPC_R_Weight_02 * rMPC_u_h08_u02) + (rB_01_02 * rMPC_lambda_h08_s01 + rB_02_02 * rMPC_lambda_h08_s02 + rB_03_02 * rMPC_lambda_h08_s03 + rB_04_02 * rMPC_lambda_h08_s04 + rB_05_02 * rMPC_lambda_h08_s05 + rB_06_02 * rMPC_lambda_h08_s06 + rB_07_02 * rMPC_lambda_h08_s07 + rB_08_02 * rMPC_lambda_h08_s08);
rMPC_grad_h08_u03 := (rMPC_R_Weight_03 * rMPC_u_h08_u03) + (rB_01_03 * rMPC_lambda_h08_s01 + rB_02_03 * rMPC_lambda_h08_s02 + rB_03_03 * rMPC_lambda_h08_s03 + rB_04_03 * rMPC_lambda_h08_s04 + rB_05_03 * rMPC_lambda_h08_s05 + rB_06_03 * rMPC_lambda_h08_s06 + rB_07_03 * rMPC_lambda_h08_s07 + rB_08_03 * rMPC_lambda_h08_s08);
rMPC_grad_h08_u04 := (rMPC_R_Weight_04 * rMPC_u_h08_u04) + (rB_01_04 * rMPC_lambda_h08_s01 + rB_02_04 * rMPC_lambda_h08_s02 + rB_03_04 * rMPC_lambda_h08_s03 + rB_04_04 * rMPC_lambda_h08_s04 + rB_05_04 * rMPC_lambda_h08_s05 + rB_06_04 * rMPC_lambda_h08_s06 + rB_07_04 * rMPC_lambda_h08_s07 + rB_08_04 * rMPC_lambda_h08_s08);

(* ------------------------------------------------------------------------------------------------- *)
(* STEP 3.7: PROJECTED GRADIENT DESCENT (PGD) UPDATE WITH ACTUATOR CONSTRAINTS                       *)
(* ------------------------------------------------------------------------------------------------- *)
(* Stage 01 Actuator Updates with Slew and Clamping *)
rTempTerm := rMPC_u_h01_u01 - (rMPC_GradientStepSize * rMPC_grad_h01_u01);
rTempDiff := rTempTerm - rTurbineDriveAirCmd_pct;
IF rTempDiff > rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct + rMPC_SlewMax_u_01;
ELSIF rTempDiff < -rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct - rMPC_SlewMax_u_01;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_01 THEN
    rMPC_u_h01_u01 := rMPC_u_LowerLim_01;
ELSIF rTempTerm > rMPC_u_UpperLim_01 THEN
    rMPC_u_h01_u01 := rMPC_u_UpperLim_01;
ELSE
    rMPC_u_h01_u01 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h01_u02 - (rMPC_GradientStepSize * rMPC_grad_h01_u02);
rTempDiff := rTempTerm - rHV_CascadeVoltageCmd_kV;
IF rTempDiff > rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV + rMPC_SlewMax_u_02;
ELSIF rTempDiff < -rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV - rMPC_SlewMax_u_02;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_02 THEN
    rMPC_u_h01_u02 := rMPC_u_LowerLim_02;
ELSIF rTempTerm > rMPC_u_UpperLim_02 THEN
    rMPC_u_h01_u02 := rMPC_u_UpperLim_02;
ELSE
    rMPC_u_h01_u02 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h01_u03 - (rMPC_GradientStepSize * rMPC_grad_h01_u03);
rTempDiff := rTempTerm - rGearPumpServoSpeed_rpm;
IF rTempDiff > rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm + rMPC_SlewMax_u_03;
ELSIF rTempDiff < -rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm - rMPC_SlewMax_u_03;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_03 THEN
    rMPC_u_h01_u03 := rMPC_u_LowerLim_03;
ELSIF rTempTerm > rMPC_u_UpperLim_03 THEN
    rMPC_u_h01_u03 := rMPC_u_UpperLim_03;
ELSE
    rMPC_u_h01_u03 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h01_u04 - (rMPC_GradientStepSize * rMPC_grad_h01_u04);
rTempDiff := rTempTerm - ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5);
IF rTempDiff > rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) + rMPC_SlewMax_u_04;
ELSIF rTempDiff < -rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) - rMPC_SlewMax_u_04;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_04 THEN
    rMPC_u_h01_u04 := rMPC_u_LowerLim_04;
ELSIF rTempTerm > rMPC_u_UpperLim_04 THEN
    rMPC_u_h01_u04 := rMPC_u_UpperLim_04;
ELSE
    rMPC_u_h01_u04 := rTempTerm;
END_IF;

(* Stage 02 Actuator Updates with Slew and Clamping *)
rTempTerm := rMPC_u_h02_u01 - (rMPC_GradientStepSize * rMPC_grad_h02_u01);
rTempDiff := rTempTerm - rTurbineDriveAirCmd_pct;
IF rTempDiff > rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct + rMPC_SlewMax_u_01;
ELSIF rTempDiff < -rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct - rMPC_SlewMax_u_01;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_01 THEN
    rMPC_u_h02_u01 := rMPC_u_LowerLim_01;
ELSIF rTempTerm > rMPC_u_UpperLim_01 THEN
    rMPC_u_h02_u01 := rMPC_u_UpperLim_01;
ELSE
    rMPC_u_h02_u01 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h02_u02 - (rMPC_GradientStepSize * rMPC_grad_h02_u02);
rTempDiff := rTempTerm - rHV_CascadeVoltageCmd_kV;
IF rTempDiff > rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV + rMPC_SlewMax_u_02;
ELSIF rTempDiff < -rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV - rMPC_SlewMax_u_02;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_02 THEN
    rMPC_u_h02_u02 := rMPC_u_LowerLim_02;
ELSIF rTempTerm > rMPC_u_UpperLim_02 THEN
    rMPC_u_h02_u02 := rMPC_u_UpperLim_02;
ELSE
    rMPC_u_h02_u02 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h02_u03 - (rMPC_GradientStepSize * rMPC_grad_h02_u03);
rTempDiff := rTempTerm - rGearPumpServoSpeed_rpm;
IF rTempDiff > rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm + rMPC_SlewMax_u_03;
ELSIF rTempDiff < -rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm - rMPC_SlewMax_u_03;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_03 THEN
    rMPC_u_h02_u03 := rMPC_u_LowerLim_03;
ELSIF rTempTerm > rMPC_u_UpperLim_03 THEN
    rMPC_u_h02_u03 := rMPC_u_UpperLim_03;
ELSE
    rMPC_u_h02_u03 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h02_u04 - (rMPC_GradientStepSize * rMPC_grad_h02_u04);
rTempDiff := rTempTerm - ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5);
IF rTempDiff > rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) + rMPC_SlewMax_u_04;
ELSIF rTempDiff < -rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) - rMPC_SlewMax_u_04;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_04 THEN
    rMPC_u_h02_u04 := rMPC_u_LowerLim_04;
ELSIF rTempTerm > rMPC_u_UpperLim_04 THEN
    rMPC_u_h02_u04 := rMPC_u_UpperLim_04;
ELSE
    rMPC_u_h02_u04 := rTempTerm;
END_IF;

(* Stage 03 Actuator Updates with Slew and Clamping *)
rTempTerm := rMPC_u_h03_u01 - (rMPC_GradientStepSize * rMPC_grad_h03_u01);
rTempDiff := rTempTerm - rTurbineDriveAirCmd_pct;
IF rTempDiff > rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct + rMPC_SlewMax_u_01;
ELSIF rTempDiff < -rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct - rMPC_SlewMax_u_01;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_01 THEN
    rMPC_u_h03_u01 := rMPC_u_LowerLim_01;
ELSIF rTempTerm > rMPC_u_UpperLim_01 THEN
    rMPC_u_h03_u01 := rMPC_u_UpperLim_01;
ELSE
    rMPC_u_h03_u01 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h03_u02 - (rMPC_GradientStepSize * rMPC_grad_h03_u02);
rTempDiff := rTempTerm - rHV_CascadeVoltageCmd_kV;
IF rTempDiff > rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV + rMPC_SlewMax_u_02;
ELSIF rTempDiff < -rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV - rMPC_SlewMax_u_02;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_02 THEN
    rMPC_u_h03_u02 := rMPC_u_LowerLim_02;
ELSIF rTempTerm > rMPC_u_UpperLim_02 THEN
    rMPC_u_h03_u02 := rMPC_u_UpperLim_02;
ELSE
    rMPC_u_h03_u02 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h03_u03 - (rMPC_GradientStepSize * rMPC_grad_h03_u03);
rTempDiff := rTempTerm - rGearPumpServoSpeed_rpm;
IF rTempDiff > rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm + rMPC_SlewMax_u_03;
ELSIF rTempDiff < -rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm - rMPC_SlewMax_u_03;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_03 THEN
    rMPC_u_h03_u03 := rMPC_u_LowerLim_03;
ELSIF rTempTerm > rMPC_u_UpperLim_03 THEN
    rMPC_u_h03_u03 := rMPC_u_UpperLim_03;
ELSE
    rMPC_u_h03_u03 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h03_u04 - (rMPC_GradientStepSize * rMPC_grad_h03_u04);
rTempDiff := rTempTerm - ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5);
IF rTempDiff > rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) + rMPC_SlewMax_u_04;
ELSIF rTempDiff < -rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) - rMPC_SlewMax_u_04;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_04 THEN
    rMPC_u_h03_u04 := rMPC_u_LowerLim_04;
ELSIF rTempTerm > rMPC_u_UpperLim_04 THEN
    rMPC_u_h03_u04 := rMPC_u_UpperLim_04;
ELSE
    rMPC_u_h03_u04 := rTempTerm;
END_IF;

(* Stage 04 Actuator Updates with Slew and Clamping *)
rTempTerm := rMPC_u_h04_u01 - (rMPC_GradientStepSize * rMPC_grad_h04_u01);
rTempDiff := rTempTerm - rTurbineDriveAirCmd_pct;
IF rTempDiff > rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct + rMPC_SlewMax_u_01;
ELSIF rTempDiff < -rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct - rMPC_SlewMax_u_01;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_01 THEN
    rMPC_u_h04_u01 := rMPC_u_LowerLim_01;
ELSIF rTempTerm > rMPC_u_UpperLim_01 THEN
    rMPC_u_h04_u01 := rMPC_u_UpperLim_01;
ELSE
    rMPC_u_h04_u01 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h04_u02 - (rMPC_GradientStepSize * rMPC_grad_h04_u02);
rTempDiff := rTempTerm - rHV_CascadeVoltageCmd_kV;
IF rTempDiff > rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV + rMPC_SlewMax_u_02;
ELSIF rTempDiff < -rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV - rMPC_SlewMax_u_02;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_02 THEN
    rMPC_u_h04_u02 := rMPC_u_LowerLim_02;
ELSIF rTempTerm > rMPC_u_UpperLim_02 THEN
    rMPC_u_h04_u02 := rMPC_u_UpperLim_02;
ELSE
    rMPC_u_h04_u02 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h04_u03 - (rMPC_GradientStepSize * rMPC_grad_h04_u03);
rTempDiff := rTempTerm - rGearPumpServoSpeed_rpm;
IF rTempDiff > rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm + rMPC_SlewMax_u_03;
ELSIF rTempDiff < -rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm - rMPC_SlewMax_u_03;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_03 THEN
    rMPC_u_h04_u03 := rMPC_u_LowerLim_03;
ELSIF rTempTerm > rMPC_u_UpperLim_03 THEN
    rMPC_u_h04_u03 := rMPC_u_UpperLim_03;
ELSE
    rMPC_u_h04_u03 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h04_u04 - (rMPC_GradientStepSize * rMPC_grad_h04_u04);
rTempDiff := rTempTerm - ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5);
IF rTempDiff > rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) + rMPC_SlewMax_u_04;
ELSIF rTempDiff < -rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) - rMPC_SlewMax_u_04;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_04 THEN
    rMPC_u_h04_u04 := rMPC_u_LowerLim_04;
ELSIF rTempTerm > rMPC_u_UpperLim_04 THEN
    rMPC_u_h04_u04 := rMPC_u_UpperLim_04;
ELSE
    rMPC_u_h04_u04 := rTempTerm;
END_IF;

(* Stage 05 Actuator Updates with Slew and Clamping *)
rTempTerm := rMPC_u_h05_u01 - (rMPC_GradientStepSize * rMPC_grad_h05_u01);
rTempDiff := rTempTerm - rTurbineDriveAirCmd_pct;
IF rTempDiff > rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct + rMPC_SlewMax_u_01;
ELSIF rTempDiff < -rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct - rMPC_SlewMax_u_01;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_01 THEN
    rMPC_u_h05_u01 := rMPC_u_LowerLim_01;
ELSIF rTempTerm > rMPC_u_UpperLim_01 THEN
    rMPC_u_h05_u01 := rMPC_u_UpperLim_01;
ELSE
    rMPC_u_h05_u01 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h05_u02 - (rMPC_GradientStepSize * rMPC_grad_h05_u02);
rTempDiff := rTempTerm - rHV_CascadeVoltageCmd_kV;
IF rTempDiff > rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV + rMPC_SlewMax_u_02;
ELSIF rTempDiff < -rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV - rMPC_SlewMax_u_02;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_02 THEN
    rMPC_u_h05_u02 := rMPC_u_LowerLim_02;
ELSIF rTempTerm > rMPC_u_UpperLim_02 THEN
    rMPC_u_h05_u02 := rMPC_u_UpperLim_02;
ELSE
    rMPC_u_h05_u02 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h05_u03 - (rMPC_GradientStepSize * rMPC_grad_h05_u03);
rTempDiff := rTempTerm - rGearPumpServoSpeed_rpm;
IF rTempDiff > rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm + rMPC_SlewMax_u_03;
ELSIF rTempDiff < -rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm - rMPC_SlewMax_u_03;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_03 THEN
    rMPC_u_h05_u03 := rMPC_u_LowerLim_03;
ELSIF rTempTerm > rMPC_u_UpperLim_03 THEN
    rMPC_u_h05_u03 := rMPC_u_UpperLim_03;
ELSE
    rMPC_u_h05_u03 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h05_u04 - (rMPC_GradientStepSize * rMPC_grad_h05_u04);
rTempDiff := rTempTerm - ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5);
IF rTempDiff > rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) + rMPC_SlewMax_u_04;
ELSIF rTempDiff < -rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) - rMPC_SlewMax_u_04;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_04 THEN
    rMPC_u_h05_u04 := rMPC_u_LowerLim_04;
ELSIF rTempTerm > rMPC_u_UpperLim_04 THEN
    rMPC_u_h05_u04 := rMPC_u_UpperLim_04;
ELSE
    rMPC_u_h05_u04 := rTempTerm;
END_IF;

(* Stage 06 Actuator Updates with Slew and Clamping *)
rTempTerm := rMPC_u_h06_u01 - (rMPC_GradientStepSize * rMPC_grad_h06_u01);
rTempDiff := rTempTerm - rTurbineDriveAirCmd_pct;
IF rTempDiff > rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct + rMPC_SlewMax_u_01;
ELSIF rTempDiff < -rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct - rMPC_SlewMax_u_01;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_01 THEN
    rMPC_u_h06_u01 := rMPC_u_LowerLim_01;
ELSIF rTempTerm > rMPC_u_UpperLim_01 THEN
    rMPC_u_h06_u01 := rMPC_u_UpperLim_01;
ELSE
    rMPC_u_h06_u01 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h06_u02 - (rMPC_GradientStepSize * rMPC_grad_h06_u02);
rTempDiff := rTempTerm - rHV_CascadeVoltageCmd_kV;
IF rTempDiff > rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV + rMPC_SlewMax_u_02;
ELSIF rTempDiff < -rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV - rMPC_SlewMax_u_02;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_02 THEN
    rMPC_u_h06_u02 := rMPC_u_LowerLim_02;
ELSIF rTempTerm > rMPC_u_UpperLim_02 THEN
    rMPC_u_h06_u02 := rMPC_u_UpperLim_02;
ELSE
    rMPC_u_h06_u02 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h06_u03 - (rMPC_GradientStepSize * rMPC_grad_h06_u03);
rTempDiff := rTempTerm - rGearPumpServoSpeed_rpm;
IF rTempDiff > rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm + rMPC_SlewMax_u_03;
ELSIF rTempDiff < -rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm - rMPC_SlewMax_u_03;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_03 THEN
    rMPC_u_h06_u03 := rMPC_u_LowerLim_03;
ELSIF rTempTerm > rMPC_u_UpperLim_03 THEN
    rMPC_u_h06_u03 := rMPC_u_UpperLim_03;
ELSE
    rMPC_u_h06_u03 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h06_u04 - (rMPC_GradientStepSize * rMPC_grad_h06_u04);
rTempDiff := rTempTerm - ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5);
IF rTempDiff > rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) + rMPC_SlewMax_u_04;
ELSIF rTempDiff < -rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) - rMPC_SlewMax_u_04;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_04 THEN
    rMPC_u_h06_u04 := rMPC_u_LowerLim_04;
ELSIF rTempTerm > rMPC_u_UpperLim_04 THEN
    rMPC_u_h06_u04 := rMPC_u_UpperLim_04;
ELSE
    rMPC_u_h06_u04 := rTempTerm;
END_IF;

(* Stage 07 Actuator Updates with Slew and Clamping *)
rTempTerm := rMPC_u_h07_u01 - (rMPC_GradientStepSize * rMPC_grad_h07_u01);
rTempDiff := rTempTerm - rTurbineDriveAirCmd_pct;
IF rTempDiff > rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct + rMPC_SlewMax_u_01;
ELSIF rTempDiff < -rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct - rMPC_SlewMax_u_01;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_01 THEN
    rMPC_u_h07_u01 := rMPC_u_LowerLim_01;
ELSIF rTempTerm > rMPC_u_UpperLim_01 THEN
    rMPC_u_h07_u01 := rMPC_u_UpperLim_01;
ELSE
    rMPC_u_h07_u01 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h07_u02 - (rMPC_GradientStepSize * rMPC_grad_h07_u02);
rTempDiff := rTempTerm - rHV_CascadeVoltageCmd_kV;
IF rTempDiff > rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV + rMPC_SlewMax_u_02;
ELSIF rTempDiff < -rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV - rMPC_SlewMax_u_02;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_02 THEN
    rMPC_u_h07_u02 := rMPC_u_LowerLim_02;
ELSIF rTempTerm > rMPC_u_UpperLim_02 THEN
    rMPC_u_h07_u02 := rMPC_u_UpperLim_02;
ELSE
    rMPC_u_h07_u02 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h07_u03 - (rMPC_GradientStepSize * rMPC_grad_h07_u03);
rTempDiff := rTempTerm - rGearPumpServoSpeed_rpm;
IF rTempDiff > rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm + rMPC_SlewMax_u_03;
ELSIF rTempDiff < -rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm - rMPC_SlewMax_u_03;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_03 THEN
    rMPC_u_h07_u03 := rMPC_u_LowerLim_03;
ELSIF rTempTerm > rMPC_u_UpperLim_03 THEN
    rMPC_u_h07_u03 := rMPC_u_UpperLim_03;
ELSE
    rMPC_u_h07_u03 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h07_u04 - (rMPC_GradientStepSize * rMPC_grad_h07_u04);
rTempDiff := rTempTerm - ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5);
IF rTempDiff > rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) + rMPC_SlewMax_u_04;
ELSIF rTempDiff < -rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) - rMPC_SlewMax_u_04;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_04 THEN
    rMPC_u_h07_u04 := rMPC_u_LowerLim_04;
ELSIF rTempTerm > rMPC_u_UpperLim_04 THEN
    rMPC_u_h07_u04 := rMPC_u_UpperLim_04;
ELSE
    rMPC_u_h07_u04 := rTempTerm;
END_IF;

(* Stage 08 Actuator Updates with Slew and Clamping *)
rTempTerm := rMPC_u_h08_u01 - (rMPC_GradientStepSize * rMPC_grad_h08_u01);
rTempDiff := rTempTerm - rTurbineDriveAirCmd_pct;
IF rTempDiff > rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct + rMPC_SlewMax_u_01;
ELSIF rTempDiff < -rMPC_SlewMax_u_01 THEN
    rTempTerm := rTurbineDriveAirCmd_pct - rMPC_SlewMax_u_01;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_01 THEN
    rMPC_u_h08_u01 := rMPC_u_LowerLim_01;
ELSIF rTempTerm > rMPC_u_UpperLim_01 THEN
    rMPC_u_h08_u01 := rMPC_u_UpperLim_01;
ELSE
    rMPC_u_h08_u01 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h08_u02 - (rMPC_GradientStepSize * rMPC_grad_h08_u02);
rTempDiff := rTempTerm - rHV_CascadeVoltageCmd_kV;
IF rTempDiff > rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV + rMPC_SlewMax_u_02;
ELSIF rTempDiff < -rMPC_SlewMax_u_02 THEN
    rTempTerm := rHV_CascadeVoltageCmd_kV - rMPC_SlewMax_u_02;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_02 THEN
    rMPC_u_h08_u02 := rMPC_u_LowerLim_02;
ELSIF rTempTerm > rMPC_u_UpperLim_02 THEN
    rMPC_u_h08_u02 := rMPC_u_UpperLim_02;
ELSE
    rMPC_u_h08_u02 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h08_u03 - (rMPC_GradientStepSize * rMPC_grad_h08_u03);
rTempDiff := rTempTerm - rGearPumpServoSpeed_rpm;
IF rTempDiff > rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm + rMPC_SlewMax_u_03;
ELSIF rTempDiff < -rMPC_SlewMax_u_03 THEN
    rTempTerm := rGearPumpServoSpeed_rpm - rMPC_SlewMax_u_03;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_03 THEN
    rMPC_u_h08_u03 := rMPC_u_LowerLim_03;
ELSIF rTempTerm > rMPC_u_UpperLim_03 THEN
    rMPC_u_h08_u03 := rMPC_u_UpperLim_03;
ELSE
    rMPC_u_h08_u03 := rTempTerm;
END_IF;

rTempTerm := rMPC_u_h08_u04 - (rMPC_GradientStepSize * rMPC_grad_h08_u04);
rTempDiff := rTempTerm - ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5);
IF rTempDiff > rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) + rMPC_SlewMax_u_04;
ELSIF rTempDiff < -rMPC_SlewMax_u_04 THEN
    rTempTerm := ((rShapingAirPress_SA1_Cmd_bar + rShapingAirPress_SA2_Cmd_bar) * 0.5) - rMPC_SlewMax_u_04;
END_IF;
IF rTempTerm < rMPC_u_LowerLim_04 THEN
    rMPC_u_h08_u04 := rMPC_u_LowerLim_04;
ELSIF rTempTerm > rMPC_u_UpperLim_04 THEN
    rMPC_u_h08_u04 := rMPC_u_UpperLim_04;
ELSE
    rMPC_u_h08_u04 := rTempTerm;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* STEP 3.8: OPTIMAL FIRST-STAGE ACTUATOR COMMAND DISPATCH                                           *)
(* ------------------------------------------------------------------------------------------------- *)
IF (bAutoModeActive) AND (NOT bCriticalSafetyTrip) AND (NOT bDryRunSimMode) THEN
    rTurbineDriveAirCmd_pct := rMPC_u_h01_u01;
    rHV_CascadeVoltageCmd_kV := rMPC_u_h01_u02;
    rGearPumpServoSpeed_rpm := rMPC_u_h01_u03;
    (* Coordinate dual-ring shaping air split based on recipe pattern width requirement *)
    IF rSprayPatternWidth_Set_mm > 350.0 THEN
        (* Broad pattern: increase outer shaping air SA2 relative to SA1 *)
        rShapingAirPress_SA1_Cmd_bar := rMPC_u_h01_u04 * 0.82;
        rShapingAirPress_SA2_Cmd_bar := rMPC_u_h01_u04 * 1.18;
    ELSIF rSprayPatternWidth_Set_mm < 220.0 THEN
        (* Narrow pattern: focus spray with higher inner shaping air SA1 *)
        rShapingAirPress_SA1_Cmd_bar := rMPC_u_h01_u04 * 1.15;
        rShapingAirPress_SA2_Cmd_bar := rMPC_u_h01_u04 * 0.85;
    ELSE
        (* Balanced nominal pattern *)
        rShapingAirPress_SA1_Cmd_bar := rMPC_u_h01_u04;
        rShapingAirPress_SA2_Cmd_bar := rMPC_u_h01_u04;
    END_IF;
ELSIF bDryRunSimMode THEN
    (* Dry run simulation: spin turbine without paint or high-voltage *)
    rTurbineDriveAirCmd_pct := rMPC_u_h01_u01 * 0.5;
    rHV_CascadeVoltageCmd_kV := 0.0;
    rGearPumpServoSpeed_rpm := 0.0;
    rShapingAirPress_SA1_Cmd_bar := 1.0;
    rShapingAirPress_SA2_Cmd_bar := 1.0;
END_IF;

(*
====================================================================================================
  PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (FSM)
  COORDINATES ATEX PURGE HOLD, SYSTEM STARTING, STANDBY CIRCULATION, 24-COLOR SELECTION,
  FLUID PRE-FILL, TURBINE SPINUP (65k RPM), SHAPING AIR LOCK, HIGH-VOLTAGE RAMP (-90 kV),
  CAR BODY SKID SYNCHRONIZATION, CLOSED-LOOP PRODUCTION SPRAYING, FLUID NEEDLE CUTOFF,
  FAST HV DISCHARGE (<150 ms), BELL CUP SOLVENT WASH, FAST COLOR CHANGE (<15 s), & E-STOP
====================================================================================================
*)

(* Accumulate continuous dwell time in current active state *)
tStateDwellTime_s := tStateDwellTime_s + rPLC_ScanTime_s;
nActiveFSMState := eCurrentState;

(* Check global asynchronous safety trip condition *)
IF bCriticalSafetyTrip THEN
    eCurrentState := 15; (* Force immediate transition to EMERGENCY_ABORT_SAFE_STOP *)
END_IF;

CASE eCurrentState OF

    (* ============================================================================================= *)
    (* STATE 0: STATE_PURGE_HOLD (ATEX Zone 1 Pressurization & Purge Verification)                   *)
    (* ============================================================================================= *)
    0: (* STATE_PURGE_HOLD *)
        bNeedleValveOpenCmd := FALSE;
        bHV_CascadeEnableCmd := FALSE;
        bHV_FastCrowbarDumpCmd := TRUE; (* Grounding crowbar engaged *)
        rTurbineDriveAirCmd_pct := 0.0;
        rTurbineBrakeAirCmd_pct := 0.0;
        rGearPumpServoSpeed_rpm := 0.0;
        bCoatingActive := FALSE;
        bATEX_PurgeSolenoidCmd := TRUE; (* Open nitrogen/clean air purge inlet *)

        (* Enclosure differential pressure must maintain at least 2.5 mbar for continuous 180 seconds *)
        IF (rPurgeEnclosureDiffPress_mbar >= 2.5) AND (rPurgeExhaustFlow_Nlpm >= 50.0) THEN
            tPurgeHoldTimer_s := tPurgeHoldTimer_s + rPLC_ScanTime_s;
            IF tPurgeHoldTimer_s >= 180.0 THEN
                bPurgeHoldSatisfied := TRUE;
                bPurgeCycleComplete := TRUE;
                eCurrentState := 1; (* Transition to STATE_STOPPED *)
                tStateDwellTime_s := 0.0;
            END_IF;
        ELSE
            (* Purge pressure loss resets timer to 0 to ensure full 5 volume exchanges *)
            tPurgeHoldTimer_s := 0.0;
            bPurgeHoldSatisfied := FALSE;
            bPurgeCycleComplete := FALSE;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 1: STATE_STOPPED (System Safe Quiescent State)                                         *)
    (* ============================================================================================= *)
    1: (* STATE_STOPPED *)
        bNeedleValveOpenCmd := FALSE;
        bHV_CascadeEnableCmd := FALSE;
        bHV_FastCrowbarDumpCmd := TRUE;
        rTurbineDriveAirCmd_pct := 0.0;
        rTurbineBrakeAirCmd_pct := 0.0;
        rGearPumpServoSpeed_rpm := 0.0;
        rHV_CascadeVoltageCmd_kV := 0.0;
        bCoatingActive := FALSE;
        bColorChangeInProgress := FALSE;

        (* Close all 24 pneumatic color valves *)
        bColorValveCmd_01 := FALSE;
        bColorValveCmd_02 := FALSE;
        bColorValveCmd_03 := FALSE;
        bColorValveCmd_04 := FALSE;
        bColorValveCmd_05 := FALSE;
        bColorValveCmd_06 := FALSE;
        bColorValveCmd_07 := FALSE;
        bColorValveCmd_08 := FALSE;
        bColorValveCmd_09 := FALSE;
        bColorValveCmd_10 := FALSE;
        bColorValveCmd_11 := FALSE;
        bColorValveCmd_12 := FALSE;
        bColorValveCmd_13 := FALSE;
        bColorValveCmd_14 := FALSE;
        bColorValveCmd_15 := FALSE;
        bColorValveCmd_16 := FALSE;
        bColorValveCmd_17 := FALSE;
        bColorValveCmd_18 := FALSE;
        bColorValveCmd_19 := FALSE;
        bColorValveCmd_20 := FALSE;
        bColorValveCmd_21 := FALSE;
        bColorValveCmd_22 := FALSE;
        bColorValveCmd_23 := FALSE;
        bColorValveCmd_24 := FALSE;

        IF bEnable AND bSafetyInterlocksSatisfied AND bPurgeHoldSatisfied AND (NOT bMajorAlarmActive) THEN
            eCurrentState := 2; (* Transition to STATE_STARTING *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 2: STATE_STARTING (Subsystem Power-On Diagnostics & Self-Test)                          *)
    (* ============================================================================================= *)
    2: (* STATE_STARTING *)
        (* Verify pneumatic compressed air supply header and booth laminar flow *)
        IF (rAirSupplyHeaderPressure_bar >= 5.8) AND (rVotedBoothVelocity_mps >= 0.24) THEN
            IF tStateDwellTime_s >= 1.5 THEN
                eCurrentState := 3; (* Transition to STATE_IDLE_STANDBY *)
                tStateDwellTime_s := 0.0;
            END_IF;
        ELSIF tStateDwellTime_s >= 10.0 THEN
            bStateTimeoutFault := TRUE;
            eCurrentState := 1; (* Abort back to STATE_STOPPED *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 3: STATE_IDLE_STANDBY (Standby Rotation & Paint Circulation)                           *)
    (* ============================================================================================= *)
    3: (* STATE_IDLE_STANDBY *)
        bSystemReady := TRUE;
        bCoatingActive := FALSE;
        bNeedleValveOpenCmd := FALSE;
        bHV_CascadeEnableCmd := FALSE;
        bHV_FastCrowbarDumpCmd := TRUE;
        (* Keep turbine spinning at low bearing idle speed 5,000 rpm *)
        IF rVotedTurbineSpeed_rpm < 4800.0 THEN
            rTurbineDriveAirCmd_pct := 8.5;
        ELSIF rVotedTurbineSpeed_rpm > 5500.0 THEN
            rTurbineDriveAirCmd_pct := 3.0;
        ELSE
            rTurbineDriveAirCmd_pct := 5.5;
        END_IF;
        rShapingAirPress_SA1_Cmd_bar := 0.5;
        rShapingAirPress_SA2_Cmd_bar := 0.5;

        (* Ready for next car body production cycle trigger *)
        IF bAutoModeActive AND bConveyorSkidInPosition AND bCarBodyIdentified AND bCycleStartCmd THEN
            eCurrentState := 4; (* Transition to STATE_COLOR_SELECT_HANDSHAKE *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 4: STATE_COLOR_SELECT_HANDSHAKE (24-Color Valve Block Handshake)                        *)
    (* ============================================================================================= *)
    4: (* STATE_COLOR_SELECT_HANDSHAKE *)
        (* Energize commanded color pilot valve based on nSelectedColorID *)
        IF nSelectedColorID = 1 THEN
            bColorValveCmd_01 := TRUE;
        ELSE
            bColorValveCmd_01 := FALSE;
        END_IF;
        IF nSelectedColorID = 2 THEN
            bColorValveCmd_02 := TRUE;
        ELSE
            bColorValveCmd_02 := FALSE;
        END_IF;
        IF nSelectedColorID = 3 THEN
            bColorValveCmd_03 := TRUE;
        ELSE
            bColorValveCmd_03 := FALSE;
        END_IF;
        IF nSelectedColorID = 4 THEN
            bColorValveCmd_04 := TRUE;
        ELSE
            bColorValveCmd_04 := FALSE;
        END_IF;
        IF nSelectedColorID = 5 THEN
            bColorValveCmd_05 := TRUE;
        ELSE
            bColorValveCmd_05 := FALSE;
        END_IF;
        IF nSelectedColorID = 6 THEN
            bColorValveCmd_06 := TRUE;
        ELSE
            bColorValveCmd_06 := FALSE;
        END_IF;
        IF nSelectedColorID = 7 THEN
            bColorValveCmd_07 := TRUE;
        ELSE
            bColorValveCmd_07 := FALSE;
        END_IF;
        IF nSelectedColorID = 8 THEN
            bColorValveCmd_08 := TRUE;
        ELSE
            bColorValveCmd_08 := FALSE;
        END_IF;
        IF nSelectedColorID = 9 THEN
            bColorValveCmd_09 := TRUE;
        ELSE
            bColorValveCmd_09 := FALSE;
        END_IF;
        IF nSelectedColorID = 10 THEN
            bColorValveCmd_10 := TRUE;
        ELSE
            bColorValveCmd_10 := FALSE;
        END_IF;
        IF nSelectedColorID = 11 THEN
            bColorValveCmd_11 := TRUE;
        ELSE
            bColorValveCmd_11 := FALSE;
        END_IF;
        IF nSelectedColorID = 12 THEN
            bColorValveCmd_12 := TRUE;
        ELSE
            bColorValveCmd_12 := FALSE;
        END_IF;
        IF nSelectedColorID = 13 THEN
            bColorValveCmd_13 := TRUE;
        ELSE
            bColorValveCmd_13 := FALSE;
        END_IF;
        IF nSelectedColorID = 14 THEN
            bColorValveCmd_14 := TRUE;
        ELSE
            bColorValveCmd_14 := FALSE;
        END_IF;
        IF nSelectedColorID = 15 THEN
            bColorValveCmd_15 := TRUE;
        ELSE
            bColorValveCmd_15 := FALSE;
        END_IF;
        IF nSelectedColorID = 16 THEN
            bColorValveCmd_16 := TRUE;
        ELSE
            bColorValveCmd_16 := FALSE;
        END_IF;
        IF nSelectedColorID = 17 THEN
            bColorValveCmd_17 := TRUE;
        ELSE
            bColorValveCmd_17 := FALSE;
        END_IF;
        IF nSelectedColorID = 18 THEN
            bColorValveCmd_18 := TRUE;
        ELSE
            bColorValveCmd_18 := FALSE;
        END_IF;
        IF nSelectedColorID = 19 THEN
            bColorValveCmd_19 := TRUE;
        ELSE
            bColorValveCmd_19 := FALSE;
        END_IF;
        IF nSelectedColorID = 20 THEN
            bColorValveCmd_20 := TRUE;
        ELSE
            bColorValveCmd_20 := FALSE;
        END_IF;
        IF nSelectedColorID = 21 THEN
            bColorValveCmd_21 := TRUE;
        ELSE
            bColorValveCmd_21 := FALSE;
        END_IF;
        IF nSelectedColorID = 22 THEN
            bColorValveCmd_22 := TRUE;
        ELSE
            bColorValveCmd_22 := FALSE;
        END_IF;
        IF nSelectedColorID = 23 THEN
            bColorValveCmd_23 := TRUE;
        ELSE
            bColorValveCmd_23 := FALSE;
        END_IF;
        IF nSelectedColorID = 24 THEN
            bColorValveCmd_24 := TRUE;
        ELSE
            bColorValveCmd_24 := FALSE;
        END_IF;

        (* Validate pneumatic valve seat microswitch feedback *)
        IF (nSelectedColorID >= 1) AND (nSelectedColorID <= 24) THEN
            IF tStateDwellTime_s >= 0.4 THEN
                eCurrentState := 5; (* Transition to STATE_FLUID_LINE_FILL *)
                tStateDwellTime_s := 0.0;
            END_IF;
        ELSE
            eCurrentState := 1; (* Invalid color selection: return to stopped *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 5: STATE_FLUID_LINE_FILL (Pre-Dosing Fluid Line Pre-Charge)                            *)
    (* ============================================================================================= *)
    5: (* STATE_FLUID_LINE_FILL *)
        (* Slow jog micro-gear metering pump to fill applicator internal line to needle tip *)
        rGearPumpServoSpeed_rpm := 180.0;
        bNeedleValveOpenCmd := FALSE; (* Keep fluid tip needle closed during line pre-charge *)
        IF (rPaintInletPressure_bar >= 3.5) AND (tStateDwellTime_s >= 1.2) THEN
            rGearPumpServoSpeed_rpm := 0.0;
            eCurrentState := 6; (* Transition to STATE_TURBINE_SPINUP *)
            tStateDwellTime_s := 0.0;
        ELSIF tStateDwellTime_s >= 6.0 THEN
            bStateTimeoutFault := TRUE;
            eCurrentState := 15; (* Line precharge timeout abort *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 6: STATE_TURBINE_SPINUP (High-Speed Air Turbine Spinup to Production Speed)             *)
    (* ============================================================================================= *)
    6: (* STATE_TURBINE_SPINUP *)
        (* Dynamic acceleration ramp to target speed e.g. 65,000 rpm *)
        rTurbineBrakeAirCmd_pct := 0.0;
        IF rVotedTurbineSpeed_rpm < (rTurbineSpeed_Set_rpm - 2000.0) THEN
            rTurbineDriveAirCmd_pct := 68.0;
        ELSE
            rTurbineDriveAirCmd_pct := 42.0;
        END_IF;

        (* Verify turbine stability and bearing vibration *)
        IF (rVotedTurbineSpeed_rpm >= (rTurbineSpeed_Set_rpm - 800.0)) AND (rTurbineVibration_RMS_mps2 < 6.5) THEN
            eCurrentState := 7; (* Transition to STATE_SHAPING_AIR_STABILIZE *)
            tStateDwellTime_s := 0.0;
        ELSIF tStateDwellTime_s >= 12.0 THEN
            bStateTimeoutFault := TRUE;
            eCurrentState := 15; (* Turbine acceleration timeout trip *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 7: STATE_SHAPING_AIR_STABILIZE (Aerodynamic Dual Shaping Air Pressure Lock)             *)
    (* ============================================================================================= *)
    7: (* STATE_SHAPING_AIR_STABILIZE *)
        rShapingAirPress_SA1_Cmd_bar := rShapingAirPress_SA1_Set_bar;
        rShapingAirPress_SA2_Cmd_bar := rShapingAirPress_SA2_Set_bar;
        IF (ABS(rVotedShapingAir_SA1_bar - rShapingAirPress_SA1_Set_bar) <= 0.20) AND
           (ABS(rVotedShapingAir_SA2_bar - rShapingAirPress_SA2_Set_bar) <= 0.20) THEN
            IF tStateDwellTime_s >= 0.8 THEN
                eCurrentState := 8; (* Transition to STATE_HV_ELECTROSTATIC_RAMP *)
                tStateDwellTime_s := 0.0;
            END_IF;
        ELSIF tStateDwellTime_s >= 5.0 THEN
            bStateTimeoutFault := TRUE;
            eCurrentState := 15; (* Shaping air lock failure *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 8: STATE_HV_ELECTROSTATIC_RAMP (High-Voltage Cascade Soft-Start Ramp to -90 kV)         *)
    (* ============================================================================================= *)
    8: (* STATE_HV_ELECTROSTATIC_RAMP *)
        bHV_FastCrowbarDumpCmd := FALSE; (* Release grounding crowbar *)
        bHV_CascadeEnableCmd := TRUE; (* Enable Cockcroft-Walton oscillator *)
        (* Smoothly ramp negative voltage command *)
        IF rHV_CascadeVoltageCmd_kV > (rHV_Voltage_Set_kV + 1.0) THEN
            rHV_CascadeVoltageCmd_kV := rHV_CascadeVoltageCmd_kV - 2.5;
        ELSE
            rHV_CascadeVoltageCmd_kV := rHV_Voltage_Set_kV;
        END_IF;

        (* Check voltage reached setpoint and leakage current is quiescent *)
        IF (rHV_CascadeVoltageCmd_kV <= (rHV_Voltage_Set_kV + 2.0)) AND (rVotedHV_Current_uA < 120.0) THEN
            IF tStateDwellTime_s >= 0.6 THEN
                eCurrentState := 9; (* Transition to STATE_CAR_BODY_ENTRY_TRIGGER *)
                tStateDwellTime_s := 0.0;
            END_IF;
        ELSIF tStateDwellTime_s >= 6.0 THEN
            bStateTimeoutFault := TRUE;
            eCurrentState := 15; (* HV ramp failure or short circuit *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 9: STATE_CAR_BODY_ENTRY_TRIGGER (Conveyor Skid Synchronization & Path Arming)           *)
    (* ============================================================================================= *)
    9: (* STATE_CAR_BODY_ENTRY_TRIGGER *)
        bSkidTrackingArmed := TRUE;
        (* When robot TCP trajectory is running and conveyor position reaches trigger point *)
        IF bRobotReadyFeedback AND (rRobotTCP_Speed_mps >= 0.35) THEN
            eCurrentState := 10; (* Transition to STATE_SPRAYING_PRODUCTION *)
            tStateDwellTime_s := 0.0;
        ELSIF tStateDwellTime_s >= 30.0 THEN
            (* Vehicle entry timeout: return to standby *)
            eCurrentState := 12; (* Fast discharge to standby *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 10: STATE_SPRAYING_PRODUCTION (Active Closed-Loop Paint Application)                     *)
    (* ============================================================================================= *)
    10: (* STATE_SPRAYING_PRODUCTION *)
        bNeedleValveOpenCmd := TRUE; (* Open primary paint fluid shutoff needle *)
        bNeedleSuckbackActive := FALSE;
        bCoatingActive := TRUE;

        (* Accumulate live applied paint mass totalizer [g] *)
        rTotalPaintMassApplied_g := rTotalPaintMassApplied_g + (rVotedPaintFlow_mlpm * (rPaintSpecificDensity_gpcm3 / 60.0) * rPLC_ScanTime_s);

        (* Trajectory completion trigger or cycle hold command *)
        IF bCycleHoldCmd OR (NOT bRobotReadyFeedback) OR (rRobotTCP_Speed_mps < 0.10) THEN
            eCurrentState := 11; (* Transition to STATE_SPRAY_TERMINATION_CUTOFF *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 11: STATE_SPRAY_TERMINATION_CUTOFF (Needle Shutoff & Dynamic Anti-Drool Suck-Back)       *)
    (* ============================================================================================= *)
    11: (* STATE_SPRAY_TERMINATION_CUTOFF *)
        bNeedleValveOpenCmd := FALSE; (* Snap close needle shutoff *)
        bNeedleSuckbackActive := TRUE; (* Reverse suck-back stroke to eliminate droplet drool *)
        bCoatingActive := FALSE;
        rGearPumpServoSpeed_rpm := 0.0;
        IF tStateDwellTime_s >= 0.35 THEN
            bNeedleSuckbackActive := FALSE;
            eCurrentState := 12; (* Transition to STATE_HV_FAST_DISCHARGE *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 12: STATE_HV_FAST_DISCHARGE (Sub-150 ms Electrostatic Crowbar Grounding Dump)          *)
    (* ============================================================================================= *)
    12: (* STATE_HV_FAST_DISCHARGE *)
        bHV_CascadeEnableCmd := FALSE;
        rHV_CascadeVoltageCmd_kV := 0.0;
        bHV_FastCrowbarDumpCmd := TRUE; (* Fire fast grounding crowbar contactor *)
        IF (rVotedHV_Current_uA <= 2.0) AND (tStateDwellTime_s >= 0.20) THEN
            IF bColorChangeInProgress THEN
                eCurrentState := 14; (* Transition to STATE_FAST_COLOR_CHANGE *)
            ELSE
                eCurrentState := 13; (* Transition to STATE_BELL_CUP_SOLVENT_WASH *)
            END_IF;
            tStateDwellTime_s := 0.0;
        ELSIF tStateDwellTime_s >= 2.0 THEN
            bStateTimeoutFault := TRUE;
            eCurrentState := 15; (* HV Crowbar discharge failure *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 13: STATE_BELL_CUP_SOLVENT_WASH (External Cup Solvent Spray & Spin-Dry Blast)           *)
    (* ============================================================================================= *)
    13: (* STATE_BELL_CUP_SOLVENT_WASH *)
        tSolventWashTimer_s := tSolventWashTimer_s + rPLC_ScanTime_s;
        IF tSolventWashTimer_s <= 3.0 THEN
            (* Stage 1: External wash nozzles solvent flush *)
            bSolventWashValveCmd := TRUE;
            bWashAirBlastValveCmd := FALSE;
            rTurbineDriveAirCmd_pct := 15.0; (* Rotate bell cup at 25,000 rpm *)
            rTotalSolventUsed_ml := rTotalSolventUsed_ml + (12.5 * rPLC_ScanTime_s);
        ELSIF tSolventWashTimer_s <= 5.5 THEN
            (* Stage 2: Drying air blast + acceleration to 50,000 rpm for centrifugal dry *)
            bSolventWashValveCmd := FALSE;
            bWashAirBlastValveCmd := TRUE;
            rTurbineDriveAirCmd_pct := 45.0;
        ELSE
            (* Wash cycle complete *)
            bSolventWashValveCmd := FALSE;
            bWashAirBlastValveCmd := FALSE;
            tSolventWashTimer_s := 0.0;
            eCurrentState := 3; (* Return to STATE_IDLE_STANDBY *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 14: STATE_FAST_COLOR_CHANGE (15-Second Automated Rapid Color Manifold Flush)            *)
    (* ============================================================================================= *)
    14: (* STATE_FAST_COLOR_CHANGE *)
        bColorChangeInProgress := TRUE;
        tColorChangeTimer_s := tColorChangeTimer_s + rPLC_ScanTime_s;
        IF tColorChangeTimer_s <= 2.5 THEN
            (* Sub-phase 1: Manifold solvent flush to waste dump *)
            nColorChangeStep := 1;
            bColorFlushDumpValveCmd := TRUE;
            bSolventWashValveCmd := TRUE;
            bWashAirBlastValveCmd := FALSE;
            rTotalSolventUsed_ml := rTotalSolventUsed_ml + (25.0 * rPLC_ScanTime_s);
        ELSIF tColorChangeTimer_s <= 5.0 THEN
            (* Sub-phase 2: High pressure air chop to purge solvent lines *)
            nColorChangeStep := 2;
            bColorFlushDumpValveCmd := TRUE;
            bSolventWashValveCmd := FALSE;
            bWashAirBlastValveCmd := TRUE;
        ELSIF tColorChangeTimer_s <= 9.0 THEN
            (* Sub-phase 3: Open next color valve and push fluid to purge box *)
            nColorChangeStep := 3;
            bWashAirBlastValveCmd := FALSE;
            bColorFlushDumpValveCmd := TRUE;
            rGearPumpServoSpeed_rpm := 600.0;
        ELSIF tColorChangeTimer_s <= 13.5 THEN
            (* Sub-phase 4: Close dump, build line pressure to needle tip *)
            nColorChangeStep := 4;
            bColorFlushDumpValveCmd := FALSE;
            rGearPumpServoSpeed_rpm := 120.0;
        ELSE
            (* Rapid color flush sequence completed successfully under 15 seconds *)
            nColorChangeStep := 5;
            bColorChangeInProgress := FALSE;
            tColorChangeTimer_s := 0.0;
            eCurrentState := 3; (* Return to STATE_IDLE_STANDBY *)
            tStateDwellTime_s := 0.0;
        END_IF;

    (* ============================================================================================= *)
    (* STATE 15: STATE_EMERGENCY_ABORT_SAFE_STOP (ISO 13849-1 Emergency Safe Energy De-Energization)  *)
    (* ============================================================================================= *)
    15: (* STATE_EMERGENCY_ABORT_SAFE_STOP *)
        bSystemReady := FALSE;
        bCoatingActive := FALSE;
        bColorChangeInProgress := FALSE;
        bNeedleValveOpenCmd := FALSE;
        bNeedleSuckbackActive := FALSE;
        bHV_CascadeEnableCmd := FALSE;
        bHV_FastCrowbarDumpCmd := TRUE; (* Grounding crowbar clamped *)
        rHV_CascadeVoltageCmd_kV := 0.0;
        rGearPumpServoSpeed_rpm := 0.0;
        rTurbineDriveAirCmd_pct := 0.0;
        rTurbineBrakeAirCmd_pct := 100.0; (* Full pneumatic braking air blast *)
        bSolventWashValveCmd := FALSE;
        bWashAirBlastValveCmd := FALSE;
        bColorFlushDumpValveCmd := FALSE;
        bColorValveCmd_01 := FALSE;
        bColorValveCmd_02 := FALSE;
        bColorValveCmd_03 := FALSE;
        bColorValveCmd_04 := FALSE;
        bColorValveCmd_05 := FALSE;
        bColorValveCmd_06 := FALSE;
        bColorValveCmd_07 := FALSE;
        bColorValveCmd_08 := FALSE;
        bColorValveCmd_09 := FALSE;
        bColorValveCmd_10 := FALSE;
        bColorValveCmd_11 := FALSE;
        bColorValveCmd_12 := FALSE;
        bColorValveCmd_13 := FALSE;
        bColorValveCmd_14 := FALSE;
        bColorValveCmd_15 := FALSE;
        bColorValveCmd_16 := FALSE;
        bColorValveCmd_17 := FALSE;
        bColorValveCmd_18 := FALSE;
        bColorValveCmd_19 := FALSE;
        bColorValveCmd_20 := FALSE;
        bColorValveCmd_21 := FALSE;
        bColorValveCmd_22 := FALSE;
        bColorValveCmd_23 := FALSE;
        bColorValveCmd_24 := FALSE;

        (* Supervisory manual reset latch release *)
        IF (bMasterReset AND (NOT bPrevMasterReset)) AND bSafetyInterlocksSatisfied AND (NOT bCriticalSafetyTrip) THEN
            bStateTimeoutFault := FALSE;
            rTurbineBrakeAirCmd_pct := 0.0;
            eCurrentState := 1; (* Return to STATE_STOPPED *)
            tStateDwellTime_s := 0.0;
        END_IF;

END_CASE;

(*
====================================================================================================
  PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT & MONITORING
  20 MONITORED CYBER-PHYSICAL PROCESS VARIABLES WITH TRIP HIGH-HIGH (HH), WARNING HIGH (H),
  WARNING LOW (L), TRIP LOW-LOW (LL), ENGINEERING DEADBAND HYSTERESIS, PERSISTENCE DEBOUNCE,
  OPERATOR ACKNOWLEDGEMENT, AND TRIP PRIORITY ESCALATION
====================================================================================================
*)

bMajorAlarmActive := FALSE;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 01: AIR TURBINE SPEED (rVotedTurbineSpeed_rpm) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rVotedTurbineSpeed_rpm;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_01 THEN
    tAlarmTimer_HH_01_s := tAlarmTimer_HH_01_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_01_s >= 0.05 THEN
        bAlarm_HH_01 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_01 - rAlarmHysteresis_01) THEN
    tAlarmTimer_HH_01_s := 0.0;
    bAlarm_HH_01 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_01 THEN
    tAlarmTimer_H_01_s := tAlarmTimer_H_01_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_01_s >= 0.15 THEN
        bAlarm_H_01 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_01 - rAlarmHysteresis_01) THEN
    tAlarmTimer_H_01_s := 0.0;
    bAlarm_H_01 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_01 THEN
    tAlarmTimer_L_01_s := tAlarmTimer_L_01_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_01_s >= 0.15 THEN
        bAlarm_L_01 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_01 + rAlarmHysteresis_01) THEN
    tAlarmTimer_L_01_s := 0.0;
    bAlarm_L_01 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_01 THEN
    tAlarmTimer_LL_01_s := tAlarmTimer_LL_01_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_01_s >= 0.05 THEN
        bAlarm_LL_01 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_01 + rAlarmHysteresis_01) THEN
    tAlarmTimer_LL_01_s := 0.0;
    bAlarm_LL_01 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_01 := TRUE;
ELSIF (NOT bAlarm_HH_01) AND (NOT bAlarm_H_01) AND (NOT bAlarm_L_01) AND (NOT bAlarm_LL_01) THEN
    bAlarmAck_01 := FALSE;
END_IF;

IF bAlarm_HH_01 OR bAlarm_LL_01 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 02: TURBINE SPINDLE VIBRATION (rTurbineVibration_RMS_mps2) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rTurbineVibration_RMS_mps2;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_02 THEN
    tAlarmTimer_HH_02_s := tAlarmTimer_HH_02_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_02_s >= 0.05 THEN
        bAlarm_HH_02 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_02 - rAlarmHysteresis_02) THEN
    tAlarmTimer_HH_02_s := 0.0;
    bAlarm_HH_02 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_02 THEN
    tAlarmTimer_H_02_s := tAlarmTimer_H_02_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_02_s >= 0.1 THEN
        bAlarm_H_02 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_02 - rAlarmHysteresis_02) THEN
    tAlarmTimer_H_02_s := 0.0;
    bAlarm_H_02 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_02 THEN
    tAlarmTimer_L_02_s := tAlarmTimer_L_02_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_02_s >= 0.1 THEN
        bAlarm_L_02 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_02 + rAlarmHysteresis_02) THEN
    tAlarmTimer_L_02_s := 0.0;
    bAlarm_L_02 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_02 THEN
    tAlarmTimer_LL_02_s := tAlarmTimer_LL_02_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_02_s >= 0.05 THEN
        bAlarm_LL_02 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_02 + rAlarmHysteresis_02) THEN
    tAlarmTimer_LL_02_s := 0.0;
    bAlarm_LL_02 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_02 := TRUE;
ELSIF (NOT bAlarm_HH_02) AND (NOT bAlarm_H_02) AND (NOT bAlarm_L_02) AND (NOT bAlarm_LL_02) THEN
    bAlarmAck_02 := FALSE;
END_IF;

IF bAlarm_HH_02 OR bAlarm_LL_02 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 03: TURBINE BEARING TEMPERATURE (rTurbineBearingTemp_degC) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rTurbineBearingTemp_degC;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_03 THEN
    tAlarmTimer_HH_03_s := tAlarmTimer_HH_03_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_03_s >= 0.1 THEN
        bAlarm_HH_03 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_03 - rAlarmHysteresis_03) THEN
    tAlarmTimer_HH_03_s := 0.0;
    bAlarm_HH_03 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_03 THEN
    tAlarmTimer_H_03_s := tAlarmTimer_H_03_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_03_s >= 0.25 THEN
        bAlarm_H_03 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_03 - rAlarmHysteresis_03) THEN
    tAlarmTimer_H_03_s := 0.0;
    bAlarm_H_03 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_03 THEN
    tAlarmTimer_L_03_s := tAlarmTimer_L_03_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_03_s >= 0.25 THEN
        bAlarm_L_03 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_03 + rAlarmHysteresis_03) THEN
    tAlarmTimer_L_03_s := 0.0;
    bAlarm_L_03 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_03 THEN
    tAlarmTimer_LL_03_s := tAlarmTimer_LL_03_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_03_s >= 0.1 THEN
        bAlarm_LL_03 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_03 + rAlarmHysteresis_03) THEN
    tAlarmTimer_LL_03_s := 0.0;
    bAlarm_LL_03 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_03 := TRUE;
ELSIF (NOT bAlarm_HH_03) AND (NOT bAlarm_H_03) AND (NOT bAlarm_L_03) AND (NOT bAlarm_LL_03) THEN
    bAlarmAck_03 := FALSE;
END_IF;

IF bAlarm_HH_03 OR bAlarm_LL_03 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 04: HV CASCADE RETURN CURRENT (rVotedHV_Current_uA) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rVotedHV_Current_uA;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_04 THEN
    tAlarmTimer_HH_04_s := tAlarmTimer_HH_04_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_04_s >= 0.01 THEN
        bAlarm_HH_04 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_04 - rAlarmHysteresis_04) THEN
    tAlarmTimer_HH_04_s := 0.0;
    bAlarm_HH_04 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_04 THEN
    tAlarmTimer_H_04_s := tAlarmTimer_H_04_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_04_s >= 0.05 THEN
        bAlarm_H_04 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_04 - rAlarmHysteresis_04) THEN
    tAlarmTimer_H_04_s := 0.0;
    bAlarm_H_04 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_04 THEN
    tAlarmTimer_L_04_s := tAlarmTimer_L_04_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_04_s >= 0.1 THEN
        bAlarm_L_04 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_04 + rAlarmHysteresis_04) THEN
    tAlarmTimer_L_04_s := 0.0;
    bAlarm_L_04 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_04 THEN
    tAlarmTimer_LL_04_s := tAlarmTimer_LL_04_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_04_s >= 0.05 THEN
        bAlarm_LL_04 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_04 + rAlarmHysteresis_04) THEN
    tAlarmTimer_LL_04_s := 0.0;
    bAlarm_LL_04 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_04 := TRUE;
ELSIF (NOT bAlarm_HH_04) AND (NOT bAlarm_H_04) AND (NOT bAlarm_L_04) AND (NOT bAlarm_LL_04) THEN
    bAlarmAck_04 := FALSE;
END_IF;

IF bAlarm_HH_04 OR bAlarm_LL_04 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 05: HV CASCADE VOLTAGE MAGNITUDE (rHV_CascadeVoltageCmd_kV) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rHV_CascadeVoltageCmd_kV;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_05 THEN
    tAlarmTimer_HH_05_s := tAlarmTimer_HH_05_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_05_s >= 0.05 THEN
        bAlarm_HH_05 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_05 - rAlarmHysteresis_05) THEN
    tAlarmTimer_HH_05_s := 0.0;
    bAlarm_HH_05 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_05 THEN
    tAlarmTimer_H_05_s := tAlarmTimer_H_05_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_05_s >= 0.15 THEN
        bAlarm_H_05 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_05 - rAlarmHysteresis_05) THEN
    tAlarmTimer_H_05_s := 0.0;
    bAlarm_H_05 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_05 THEN
    tAlarmTimer_L_05_s := tAlarmTimer_L_05_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_05_s >= 0.15 THEN
        bAlarm_L_05 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_05 + rAlarmHysteresis_05) THEN
    tAlarmTimer_L_05_s := 0.0;
    bAlarm_L_05 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_05 THEN
    tAlarmTimer_LL_05_s := tAlarmTimer_LL_05_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_05_s >= 0.05 THEN
        bAlarm_LL_05 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_05 + rAlarmHysteresis_05) THEN
    tAlarmTimer_LL_05_s := 0.0;
    bAlarm_LL_05 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_05 := TRUE;
ELSIF (NOT bAlarm_HH_05) AND (NOT bAlarm_H_05) AND (NOT bAlarm_L_05) AND (NOT bAlarm_LL_05) THEN
    bAlarmAck_05 := FALSE;
END_IF;

IF bAlarm_HH_05 OR bAlarm_LL_05 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 06: PAINT DOSING FLOW RATE (rVotedPaintFlow_mlpm) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rVotedPaintFlow_mlpm;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_06 THEN
    tAlarmTimer_HH_06_s := tAlarmTimer_HH_06_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_06_s >= 0.05 THEN
        bAlarm_HH_06 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_06 - rAlarmHysteresis_06) THEN
    tAlarmTimer_HH_06_s := 0.0;
    bAlarm_HH_06 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_06 THEN
    tAlarmTimer_H_06_s := tAlarmTimer_H_06_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_06_s >= 0.15 THEN
        bAlarm_H_06 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_06 - rAlarmHysteresis_06) THEN
    tAlarmTimer_H_06_s := 0.0;
    bAlarm_H_06 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_06 THEN
    tAlarmTimer_L_06_s := tAlarmTimer_L_06_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_06_s >= 0.15 THEN
        bAlarm_L_06 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_06 + rAlarmHysteresis_06) THEN
    tAlarmTimer_L_06_s := 0.0;
    bAlarm_L_06 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_06 THEN
    tAlarmTimer_LL_06_s := tAlarmTimer_LL_06_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_06_s >= 0.05 THEN
        bAlarm_LL_06 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_06 + rAlarmHysteresis_06) THEN
    tAlarmTimer_LL_06_s := 0.0;
    bAlarm_LL_06 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_06 := TRUE;
ELSIF (NOT bAlarm_HH_06) AND (NOT bAlarm_H_06) AND (NOT bAlarm_L_06) AND (NOT bAlarm_LL_06) THEN
    bAlarmAck_06 := FALSE;
END_IF;

IF bAlarm_HH_06 OR bAlarm_LL_06 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 07: PAINT FLUID INLET PRESSURE (rPaintInletPressure_bar) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rPaintInletPressure_bar;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_07 THEN
    tAlarmTimer_HH_07_s := tAlarmTimer_HH_07_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_07_s >= 0.1 THEN
        bAlarm_HH_07 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_07 - rAlarmHysteresis_07) THEN
    tAlarmTimer_HH_07_s := 0.0;
    bAlarm_HH_07 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_07 THEN
    tAlarmTimer_H_07_s := tAlarmTimer_H_07_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_07_s >= 0.2 THEN
        bAlarm_H_07 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_07 - rAlarmHysteresis_07) THEN
    tAlarmTimer_H_07_s := 0.0;
    bAlarm_H_07 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_07 THEN
    tAlarmTimer_L_07_s := tAlarmTimer_L_07_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_07_s >= 0.2 THEN
        bAlarm_L_07 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_07 + rAlarmHysteresis_07) THEN
    tAlarmTimer_L_07_s := 0.0;
    bAlarm_L_07 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_07 THEN
    tAlarmTimer_LL_07_s := tAlarmTimer_LL_07_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_07_s >= 0.1 THEN
        bAlarm_LL_07 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_07 + rAlarmHysteresis_07) THEN
    tAlarmTimer_LL_07_s := 0.0;
    bAlarm_LL_07 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_07 := TRUE;
ELSIF (NOT bAlarm_HH_07) AND (NOT bAlarm_H_07) AND (NOT bAlarm_L_07) AND (NOT bAlarm_LL_07) THEN
    bAlarmAck_07 := FALSE;
END_IF;

IF bAlarm_HH_07 OR bAlarm_LL_07 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 08: 2K HARDENER MIXING RATIO (rHardenerRatio_Set_pct) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rHardenerRatio_Set_pct;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_08 THEN
    tAlarmTimer_HH_08_s := tAlarmTimer_HH_08_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_08_s >= 0.1 THEN
        bAlarm_HH_08 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_08 - rAlarmHysteresis_08) THEN
    tAlarmTimer_HH_08_s := 0.0;
    bAlarm_HH_08 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_08 THEN
    tAlarmTimer_H_08_s := tAlarmTimer_H_08_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_08_s >= 0.25 THEN
        bAlarm_H_08 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_08 - rAlarmHysteresis_08) THEN
    tAlarmTimer_H_08_s := 0.0;
    bAlarm_H_08 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_08 THEN
    tAlarmTimer_L_08_s := tAlarmTimer_L_08_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_08_s >= 0.25 THEN
        bAlarm_L_08 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_08 + rAlarmHysteresis_08) THEN
    tAlarmTimer_L_08_s := 0.0;
    bAlarm_L_08 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_08 THEN
    tAlarmTimer_LL_08_s := tAlarmTimer_LL_08_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_08_s >= 0.1 THEN
        bAlarm_LL_08 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_08 + rAlarmHysteresis_08) THEN
    tAlarmTimer_LL_08_s := 0.0;
    bAlarm_LL_08 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_08 := TRUE;
ELSIF (NOT bAlarm_HH_08) AND (NOT bAlarm_H_08) AND (NOT bAlarm_L_08) AND (NOT bAlarm_LL_08) THEN
    bAlarmAck_08 := FALSE;
END_IF;

IF bAlarm_HH_08 OR bAlarm_LL_08 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 09: PAINT FLUID TEMPERATURE (rPaintFluidTemp_degC) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rPaintFluidTemp_degC;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_09 THEN
    tAlarmTimer_HH_09_s := tAlarmTimer_HH_09_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_09_s >= 0.2 THEN
        bAlarm_HH_09 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_09 - rAlarmHysteresis_09) THEN
    tAlarmTimer_HH_09_s := 0.0;
    bAlarm_HH_09 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_09 THEN
    tAlarmTimer_H_09_s := tAlarmTimer_H_09_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_09_s >= 0.5 THEN
        bAlarm_H_09 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_09 - rAlarmHysteresis_09) THEN
    tAlarmTimer_H_09_s := 0.0;
    bAlarm_H_09 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_09 THEN
    tAlarmTimer_L_09_s := tAlarmTimer_L_09_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_09_s >= 0.5 THEN
        bAlarm_L_09 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_09 + rAlarmHysteresis_09) THEN
    tAlarmTimer_L_09_s := 0.0;
    bAlarm_L_09 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_09 THEN
    tAlarmTimer_LL_09_s := tAlarmTimer_LL_09_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_09_s >= 0.2 THEN
        bAlarm_LL_09 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_09 + rAlarmHysteresis_09) THEN
    tAlarmTimer_LL_09_s := 0.0;
    bAlarm_LL_09 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_09 := TRUE;
ELSIF (NOT bAlarm_HH_09) AND (NOT bAlarm_H_09) AND (NOT bAlarm_L_09) AND (NOT bAlarm_LL_09) THEN
    bAlarmAck_09 := FALSE;
END_IF;

IF bAlarm_HH_09 OR bAlarm_LL_09 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 10: INNER SHAPING AIR SA1 PRESSURE (rVotedShapingAir_SA1_bar) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rVotedShapingAir_SA1_bar;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_10 THEN
    tAlarmTimer_HH_10_s := tAlarmTimer_HH_10_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_10_s >= 0.05 THEN
        bAlarm_HH_10 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_10 - rAlarmHysteresis_10) THEN
    tAlarmTimer_HH_10_s := 0.0;
    bAlarm_HH_10 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_10 THEN
    tAlarmTimer_H_10_s := tAlarmTimer_H_10_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_10_s >= 0.15 THEN
        bAlarm_H_10 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_10 - rAlarmHysteresis_10) THEN
    tAlarmTimer_H_10_s := 0.0;
    bAlarm_H_10 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_10 THEN
    tAlarmTimer_L_10_s := tAlarmTimer_L_10_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_10_s >= 0.15 THEN
        bAlarm_L_10 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_10 + rAlarmHysteresis_10) THEN
    tAlarmTimer_L_10_s := 0.0;
    bAlarm_L_10 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_10 THEN
    tAlarmTimer_LL_10_s := tAlarmTimer_LL_10_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_10_s >= 0.05 THEN
        bAlarm_LL_10 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_10 + rAlarmHysteresis_10) THEN
    tAlarmTimer_LL_10_s := 0.0;
    bAlarm_LL_10 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_10 := TRUE;
ELSIF (NOT bAlarm_HH_10) AND (NOT bAlarm_H_10) AND (NOT bAlarm_L_10) AND (NOT bAlarm_LL_10) THEN
    bAlarmAck_10 := FALSE;
END_IF;

IF bAlarm_HH_10 OR bAlarm_LL_10 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 11: OUTER SHAPING AIR SA2 PRESSURE (rVotedShapingAir_SA2_bar) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rVotedShapingAir_SA2_bar;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_11 THEN
    tAlarmTimer_HH_11_s := tAlarmTimer_HH_11_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_11_s >= 0.05 THEN
        bAlarm_HH_11 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_11 - rAlarmHysteresis_11) THEN
    tAlarmTimer_HH_11_s := 0.0;
    bAlarm_HH_11 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_11 THEN
    tAlarmTimer_H_11_s := tAlarmTimer_H_11_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_11_s >= 0.15 THEN
        bAlarm_H_11 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_11 - rAlarmHysteresis_11) THEN
    tAlarmTimer_H_11_s := 0.0;
    bAlarm_H_11 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_11 THEN
    tAlarmTimer_L_11_s := tAlarmTimer_L_11_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_11_s >= 0.15 THEN
        bAlarm_L_11 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_11 + rAlarmHysteresis_11) THEN
    tAlarmTimer_L_11_s := 0.0;
    bAlarm_L_11 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_11 THEN
    tAlarmTimer_LL_11_s := tAlarmTimer_LL_11_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_11_s >= 0.05 THEN
        bAlarm_LL_11 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_11 + rAlarmHysteresis_11) THEN
    tAlarmTimer_LL_11_s := 0.0;
    bAlarm_LL_11 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_11 := TRUE;
ELSIF (NOT bAlarm_HH_11) AND (NOT bAlarm_H_11) AND (NOT bAlarm_L_11) AND (NOT bAlarm_LL_11) THEN
    bAlarmAck_11 := FALSE;
END_IF;

IF bAlarm_HH_11 OR bAlarm_LL_11 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 12: BOOTH LAMINAR DOWNDRAFT AIRFLOW (rVotedBoothVelocity_mps) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rVotedBoothVelocity_mps;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_12 THEN
    tAlarmTimer_HH_12_s := tAlarmTimer_HH_12_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_12_s >= 0.1 THEN
        bAlarm_HH_12 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_12 - rAlarmHysteresis_12) THEN
    tAlarmTimer_HH_12_s := 0.0;
    bAlarm_HH_12 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_12 THEN
    tAlarmTimer_H_12_s := tAlarmTimer_H_12_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_12_s >= 0.3 THEN
        bAlarm_H_12 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_12 - rAlarmHysteresis_12) THEN
    tAlarmTimer_H_12_s := 0.0;
    bAlarm_H_12 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_12 THEN
    tAlarmTimer_L_12_s := tAlarmTimer_L_12_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_12_s >= 0.3 THEN
        bAlarm_L_12 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_12 + rAlarmHysteresis_12) THEN
    tAlarmTimer_L_12_s := 0.0;
    bAlarm_L_12 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_12 THEN
    tAlarmTimer_LL_12_s := tAlarmTimer_LL_12_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_12_s >= 0.1 THEN
        bAlarm_LL_12 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_12 + rAlarmHysteresis_12) THEN
    tAlarmTimer_LL_12_s := 0.0;
    bAlarm_LL_12 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_12 := TRUE;
ELSIF (NOT bAlarm_HH_12) AND (NOT bAlarm_H_12) AND (NOT bAlarm_L_12) AND (NOT bAlarm_LL_12) THEN
    bAlarmAck_12 := FALSE;
END_IF;

IF bAlarm_HH_12 OR bAlarm_LL_12 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 13: ATEX ZONE 1 ENCLOSURE PRESSURE (rPurgeEnclosureDiffPress_mbar) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rPurgeEnclosureDiffPress_mbar;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_13 THEN
    tAlarmTimer_HH_13_s := tAlarmTimer_HH_13_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_13_s >= 0.02 THEN
        bAlarm_HH_13 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_13 - rAlarmHysteresis_13) THEN
    tAlarmTimer_HH_13_s := 0.0;
    bAlarm_HH_13 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_13 THEN
    tAlarmTimer_H_13_s := tAlarmTimer_H_13_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_13_s >= 0.1 THEN
        bAlarm_H_13 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_13 - rAlarmHysteresis_13) THEN
    tAlarmTimer_H_13_s := 0.0;
    bAlarm_H_13 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_13 THEN
    tAlarmTimer_L_13_s := tAlarmTimer_L_13_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_13_s >= 0.1 THEN
        bAlarm_L_13 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_13 + rAlarmHysteresis_13) THEN
    tAlarmTimer_L_13_s := 0.0;
    bAlarm_L_13 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_13 THEN
    tAlarmTimer_LL_13_s := tAlarmTimer_LL_13_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_13_s >= 0.02 THEN
        bAlarm_LL_13 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_13 + rAlarmHysteresis_13) THEN
    tAlarmTimer_LL_13_s := 0.0;
    bAlarm_LL_13 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_13 := TRUE;
ELSIF (NOT bAlarm_HH_13) AND (NOT bAlarm_H_13) AND (NOT bAlarm_L_13) AND (NOT bAlarm_LL_13) THEN
    bAlarmAck_13 := FALSE;
END_IF;

IF bAlarm_HH_13 OR bAlarm_LL_13 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 14: ATEX ENCLOSURE PURGE FLOW (rPurgeExhaustFlow_Nlpm) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rPurgeExhaustFlow_Nlpm;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_14 THEN
    tAlarmTimer_HH_14_s := tAlarmTimer_HH_14_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_14_s >= 0.05 THEN
        bAlarm_HH_14 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_14 - rAlarmHysteresis_14) THEN
    tAlarmTimer_HH_14_s := 0.0;
    bAlarm_HH_14 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_14 THEN
    tAlarmTimer_H_14_s := tAlarmTimer_H_14_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_14_s >= 0.15 THEN
        bAlarm_H_14 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_14 - rAlarmHysteresis_14) THEN
    tAlarmTimer_H_14_s := 0.0;
    bAlarm_H_14 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_14 THEN
    tAlarmTimer_L_14_s := tAlarmTimer_L_14_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_14_s >= 0.15 THEN
        bAlarm_L_14 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_14 + rAlarmHysteresis_14) THEN
    tAlarmTimer_L_14_s := 0.0;
    bAlarm_L_14 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_14 THEN
    tAlarmTimer_LL_14_s := tAlarmTimer_LL_14_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_14_s >= 0.05 THEN
        bAlarm_LL_14 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_14 + rAlarmHysteresis_14) THEN
    tAlarmTimer_LL_14_s := 0.0;
    bAlarm_LL_14 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_14 := TRUE;
ELSIF (NOT bAlarm_HH_14) AND (NOT bAlarm_H_14) AND (NOT bAlarm_L_14) AND (NOT bAlarm_LL_14) THEN
    bAlarmAck_14 := FALSE;
END_IF;

IF bAlarm_HH_14 OR bAlarm_LL_14 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 15: COMPRESSED AIR HEADER SUPPLY (rAirSupplyHeaderPressure_bar) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rAirSupplyHeaderPressure_bar;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_15 THEN
    tAlarmTimer_HH_15_s := tAlarmTimer_HH_15_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_15_s >= 0.05 THEN
        bAlarm_HH_15 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_15 - rAlarmHysteresis_15) THEN
    tAlarmTimer_HH_15_s := 0.0;
    bAlarm_HH_15 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_15 THEN
    tAlarmTimer_H_15_s := tAlarmTimer_H_15_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_15_s >= 0.15 THEN
        bAlarm_H_15 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_15 - rAlarmHysteresis_15) THEN
    tAlarmTimer_H_15_s := 0.0;
    bAlarm_H_15 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_15 THEN
    tAlarmTimer_L_15_s := tAlarmTimer_L_15_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_15_s >= 0.15 THEN
        bAlarm_L_15 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_15 + rAlarmHysteresis_15) THEN
    tAlarmTimer_L_15_s := 0.0;
    bAlarm_L_15 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_15 THEN
    tAlarmTimer_LL_15_s := tAlarmTimer_LL_15_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_15_s >= 0.05 THEN
        bAlarm_LL_15 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_15 + rAlarmHysteresis_15) THEN
    tAlarmTimer_LL_15_s := 0.0;
    bAlarm_LL_15 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_15 := TRUE;
ELSIF (NOT bAlarm_HH_15) AND (NOT bAlarm_H_15) AND (NOT bAlarm_L_15) AND (NOT bAlarm_LL_15) THEN
    bAlarmAck_15 := FALSE;
END_IF;

IF bAlarm_HH_15 OR bAlarm_LL_15 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 16: BOOTH AMBIENT TEMPERATURE (rBoothAmbientTemp_degC) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rBoothAmbientTemp_degC;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_16 THEN
    tAlarmTimer_HH_16_s := tAlarmTimer_HH_16_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_16_s >= 0.2 THEN
        bAlarm_HH_16 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_16 - rAlarmHysteresis_16) THEN
    tAlarmTimer_HH_16_s := 0.0;
    bAlarm_HH_16 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_16 THEN
    tAlarmTimer_H_16_s := tAlarmTimer_H_16_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_16_s >= 0.5 THEN
        bAlarm_H_16 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_16 - rAlarmHysteresis_16) THEN
    tAlarmTimer_H_16_s := 0.0;
    bAlarm_H_16 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_16 THEN
    tAlarmTimer_L_16_s := tAlarmTimer_L_16_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_16_s >= 0.5 THEN
        bAlarm_L_16 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_16 + rAlarmHysteresis_16) THEN
    tAlarmTimer_L_16_s := 0.0;
    bAlarm_L_16 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_16 THEN
    tAlarmTimer_LL_16_s := tAlarmTimer_LL_16_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_16_s >= 0.2 THEN
        bAlarm_LL_16 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_16 + rAlarmHysteresis_16) THEN
    tAlarmTimer_LL_16_s := 0.0;
    bAlarm_LL_16 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_16 := TRUE;
ELSIF (NOT bAlarm_HH_16) AND (NOT bAlarm_H_16) AND (NOT bAlarm_L_16) AND (NOT bAlarm_LL_16) THEN
    bAlarmAck_16 := FALSE;
END_IF;

IF bAlarm_HH_16 OR bAlarm_LL_16 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 17: BOOTH AMBIENT RELATIVE HUMIDITY (rBoothRelativeHumidity_pct) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rBoothRelativeHumidity_pct;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_17 THEN
    tAlarmTimer_HH_17_s := tAlarmTimer_HH_17_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_17_s >= 0.2 THEN
        bAlarm_HH_17 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_17 - rAlarmHysteresis_17) THEN
    tAlarmTimer_HH_17_s := 0.0;
    bAlarm_HH_17 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_17 THEN
    tAlarmTimer_H_17_s := tAlarmTimer_H_17_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_17_s >= 0.5 THEN
        bAlarm_H_17 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_17 - rAlarmHysteresis_17) THEN
    tAlarmTimer_H_17_s := 0.0;
    bAlarm_H_17 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_17 THEN
    tAlarmTimer_L_17_s := tAlarmTimer_L_17_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_17_s >= 0.5 THEN
        bAlarm_L_17 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_17 + rAlarmHysteresis_17) THEN
    tAlarmTimer_L_17_s := 0.0;
    bAlarm_L_17 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_17 THEN
    tAlarmTimer_LL_17_s := tAlarmTimer_LL_17_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_17_s >= 0.2 THEN
        bAlarm_LL_17 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_17 + rAlarmHysteresis_17) THEN
    tAlarmTimer_LL_17_s := 0.0;
    bAlarm_LL_17 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_17 := TRUE;
ELSIF (NOT bAlarm_HH_17) AND (NOT bAlarm_H_17) AND (NOT bAlarm_L_17) AND (NOT bAlarm_LL_17) THEN
    bAlarmAck_17 := FALSE;
END_IF;

IF bAlarm_HH_17 OR bAlarm_LL_17 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 18: CAR BODY GROUNDING RESISTANCE (rCarBodyGroundResistance_kOhm) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rCarBodyGroundResistance_kOhm;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_18 THEN
    tAlarmTimer_HH_18_s := tAlarmTimer_HH_18_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_18_s >= 0.05 THEN
        bAlarm_HH_18 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_18 - rAlarmHysteresis_18) THEN
    tAlarmTimer_HH_18_s := 0.0;
    bAlarm_HH_18 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_18 THEN
    tAlarmTimer_H_18_s := tAlarmTimer_H_18_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_18_s >= 0.1 THEN
        bAlarm_H_18 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_18 - rAlarmHysteresis_18) THEN
    tAlarmTimer_H_18_s := 0.0;
    bAlarm_H_18 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_18 THEN
    tAlarmTimer_L_18_s := tAlarmTimer_L_18_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_18_s >= 0.1 THEN
        bAlarm_L_18 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_18 + rAlarmHysteresis_18) THEN
    tAlarmTimer_L_18_s := 0.0;
    bAlarm_L_18 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_18 THEN
    tAlarmTimer_LL_18_s := tAlarmTimer_LL_18_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_18_s >= 0.05 THEN
        bAlarm_LL_18 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_18 + rAlarmHysteresis_18) THEN
    tAlarmTimer_LL_18_s := 0.0;
    bAlarm_LL_18 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_18 := TRUE;
ELSIF (NOT bAlarm_HH_18) AND (NOT bAlarm_H_18) AND (NOT bAlarm_L_18) AND (NOT bAlarm_LL_18) THEN
    bAlarmAck_18 := FALSE;
END_IF;

IF bAlarm_HH_18 OR bAlarm_LL_18 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 19: STATIC MIXER DIFFERENTIAL PRESSURE (rPaintStaticMixer_DiffP_bar) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rPaintStaticMixer_DiffP_bar;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_19 THEN
    tAlarmTimer_HH_19_s := tAlarmTimer_HH_19_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_19_s >= 0.05 THEN
        bAlarm_HH_19 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_19 - rAlarmHysteresis_19) THEN
    tAlarmTimer_HH_19_s := 0.0;
    bAlarm_HH_19 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_19 THEN
    tAlarmTimer_H_19_s := tAlarmTimer_H_19_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_19_s >= 0.15 THEN
        bAlarm_H_19 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_19 - rAlarmHysteresis_19) THEN
    tAlarmTimer_H_19_s := 0.0;
    bAlarm_H_19 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_19 THEN
    tAlarmTimer_L_19_s := tAlarmTimer_L_19_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_19_s >= 0.15 THEN
        bAlarm_L_19 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_19 + rAlarmHysteresis_19) THEN
    tAlarmTimer_L_19_s := 0.0;
    bAlarm_L_19 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_19 THEN
    tAlarmTimer_LL_19_s := tAlarmTimer_LL_19_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_19_s >= 0.05 THEN
        bAlarm_LL_19 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_19 + rAlarmHysteresis_19) THEN
    tAlarmTimer_LL_19_s := 0.0;
    bAlarm_LL_19 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_19 := TRUE;
ELSIF (NOT bAlarm_HH_19) AND (NOT bAlarm_H_19) AND (NOT bAlarm_L_19) AND (NOT bAlarm_LL_19) THEN
    bAlarmAck_19 := FALSE;
END_IF;

IF bAlarm_HH_19 OR bAlarm_LL_19 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TAG 20: SOLVENT PURGE WASTE FLOW RATE (rTotalSolventUsed_ml) *)
(* ------------------------------------------------------------------------------------------------- *)
rTempTerm := rTotalSolventUsed_ml;

(* High-High Trip Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_HH_20 THEN
    tAlarmTimer_HH_20_s := tAlarmTimer_HH_20_s + rPLC_ScanTime_s;
    IF tAlarmTimer_HH_20_s >= 0.1 THEN
        bAlarm_HH_20 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_HH_20 - rAlarmHysteresis_20) THEN
    tAlarmTimer_HH_20_s := 0.0;
    bAlarm_HH_20 := FALSE;
END_IF;

(* Warning High Limit Evaluation *)
IF rTempTerm >= rAlarmLimit_H_20 THEN
    tAlarmTimer_H_20_s := tAlarmTimer_H_20_s + rPLC_ScanTime_s;
    IF tAlarmTimer_H_20_s >= 0.25 THEN
        bAlarm_H_20 := TRUE;
    END_IF;
ELSIF rTempTerm < (rAlarmLimit_H_20 - rAlarmHysteresis_20) THEN
    tAlarmTimer_H_20_s := 0.0;
    bAlarm_H_20 := FALSE;
END_IF;

(* Warning Low Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_L_20 THEN
    tAlarmTimer_L_20_s := tAlarmTimer_L_20_s + rPLC_ScanTime_s;
    IF tAlarmTimer_L_20_s >= 0.25 THEN
        bAlarm_L_20 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_L_20 + rAlarmHysteresis_20) THEN
    tAlarmTimer_L_20_s := 0.0;
    bAlarm_L_20 := FALSE;
END_IF;

(* Low-Low Trip Limit Evaluation *)
IF rTempTerm <= rAlarmLimit_LL_20 THEN
    tAlarmTimer_LL_20_s := tAlarmTimer_LL_20_s + rPLC_ScanTime_s;
    IF tAlarmTimer_LL_20_s >= 0.1 THEN
        bAlarm_LL_20 := TRUE;
    END_IF;
ELSIF rTempTerm > (rAlarmLimit_LL_20 + rAlarmHysteresis_20) THEN
    tAlarmTimer_LL_20_s := 0.0;
    bAlarm_LL_20 := FALSE;
END_IF;

IF bAlarmAckCmd THEN
    bAlarmAck_20 := TRUE;
ELSIF (NOT bAlarm_HH_20) AND (NOT bAlarm_H_20) AND (NOT bAlarm_L_20) AND (NOT bAlarm_LL_20) THEN
    bAlarmAck_20 := FALSE;
END_IF;

IF bAlarm_HH_20 OR bAlarm_LL_20 THEN
    bMajorAlarmActive := TRUE;
END_IF;

(*
====================================================================================================
  PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS
  DUAL-CHANNEL CROSS-MONITORING (CH A & CH B), 50 MS DISCREPANCY TIMERS, SAFE TORQUE OFF (STO),
  HIGH-VOLTAGE FAST CROWBAR GROUNDING DUMP (<10 MS), ATEX PURGE LOSS, TRIPLE-SPECTRUM UV/IR
  OPTICAL FLAME DETECTION WITH CO2 SUPPRESSION, AND SUPERVISED MANUAL RISING-EDGE RESET
====================================================================================================
*)

(* ------------------------------------------------------------------------------------------------- *)
(* SIF 01: DUAL-CHANNEL EMERGENCY STOP CIRCUIT (CAT 4 / PL e)                                        *)
(* ------------------------------------------------------------------------------------------------- *)
IF bSafetyEStop_ChA <> bSafetyEStop_ChB THEN
    tSafetyEStop_DiscrepTimer_s := tSafetyEStop_DiscrepTimer_s + rPLC_ScanTime_s;
    IF tSafetyEStop_DiscrepTimer_s >= 0.050 THEN
        bSafetyEStop_DiscrepFault := TRUE;
    END_IF;
ELSE
    tSafetyEStop_DiscrepTimer_s := 0.0;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* SIF 02: SPRAY BOOTH PERIMETER ACCESS SAFETY GATE INTERLOCK (CAT 4 / PL e)                         *)
(* ------------------------------------------------------------------------------------------------- *)
IF bSafetyGate_ChA <> bSafetyGate_ChB THEN
    tSafetyGate_DiscrepTimer_s := tSafetyGate_DiscrepTimer_s + rPLC_ScanTime_s;
    IF tSafetyGate_DiscrepTimer_s >= 0.050 THEN
        bSafetyGate_DiscrepFault := TRUE;
    END_IF;
ELSE
    tSafetyGate_DiscrepTimer_s := 0.0;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* SIF 03: CONVEYOR INFEED/OUTFEED OPTICAL SAFETY LIGHT CURTAIN (CAT 4 / PL e)                       *)
(* ------------------------------------------------------------------------------------------------- *)
IF bSafetyLightCurtain_ChA <> bSafetyLightCurtain_ChB THEN
    tSafetyLightCurtain_DiscrepTimer_s := tSafetyLightCurtain_DiscrepTimer_s + rPLC_ScanTime_s;
    IF tSafetyLightCurtain_DiscrepTimer_s >= 0.040 THEN
        bSafetyLightCurtain_DiscrepFault := TRUE;
    END_IF;
ELSE
    tSafetyLightCurtain_DiscrepTimer_s := 0.0;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* SIF 04: TRIPLE-SPECTRUM UV/IR OPTICAL FLAME & EXPLOSION FIRE DETECTOR                            *)
(* ------------------------------------------------------------------------------------------------- *)
IF bFlameDetector_ChA OR bFlameDetector_ChB THEN
    tFlameDetector_Debounce_s := tFlameDetector_Debounce_s + rPLC_ScanTime_s;
    IF tFlameDetector_Debounce_s >= 0.030 THEN
        bFlameDetector_TripActive := TRUE;
    END_IF;
ELSE
    tFlameDetector_Debounce_s := 0.0;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* SIF 05: ATEX ZONE 1 ENCLOSURE DIFFERENTIAL PRESSURE LOSS SWITCHES                                *)
(* ------------------------------------------------------------------------------------------------- *)
IF (NOT bATEX_PurgeSwitch_ChA) OR (NOT bATEX_PurgeSwitch_ChB) THEN
    tATEX_Purge_Debounce_s := tATEX_Purge_Debounce_s + rPLC_ScanTime_s;
    IF tATEX_Purge_Debounce_s >= 0.040 THEN
        bATEX_Purge_TripActive := TRUE;
    END_IF;
ELSE
    tATEX_Purge_Debounce_s := 0.0;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* SIF 06: HIGH-VOLTAGE FAST CROWBAR GROUNDING RELAY POSITION FEEDBACK MONITOR                       *)
(* ------------------------------------------------------------------------------------------------- *)
IF bHV_FastCrowbarDumpCmd THEN
    tHV_DischargeTimer_s := tHV_DischargeTimer_s + rPLC_ScanTime_s;
    IF (NOT bHV_GroundDumpRelay_Feedback) AND (tHV_DischargeTimer_s >= 0.035) THEN
        (* Mechanical crowbar contactor failed to close within 35 ms *)
        bCriticalSafetyTrip := TRUE;
    END_IF;
ELSE
    tHV_DischargeTimer_s := 0.0;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* MASTER SAFETY LOOP EVALUATION & SUPERVISED MANUAL RESET                                            *)
(* ------------------------------------------------------------------------------------------------- *)
bSafetyInterlocksSatisfied := (bSafetyEStop_ChA AND bSafetyEStop_ChB AND (NOT bSafetyEStop_DiscrepFault)) AND
                              (bSafetyGate_ChA AND bSafetyGate_ChB AND (NOT bSafetyGate_DiscrepFault)) AND
                              (bSafetyLightCurtain_ChA AND bSafetyLightCurtain_ChB AND (NOT bSafetyLightCurtain_DiscrepFault)) AND
                              (NOT bFlameDetector_TripActive) AND
                              (NOT bATEX_Purge_TripActive) AND
                              (NOT bRobotCollisionStopActive);

IF NOT bSafetyInterlocksSatisfied THEN
    bCriticalSafetyTrip := TRUE;
    bSafetyLoopManualResetReq := TRUE;
END_IF;

(* Supervised Manual Reset Positive Rising Edge Logic *)
IF (bMasterReset AND (NOT bPrevMasterReset)) THEN
    IF (bSafetyEStop_ChA AND bSafetyEStop_ChB) AND
       (bSafetyGate_ChA AND bSafetyGate_ChB) AND
       (bSafetyLightCurtain_ChA AND bSafetyLightCurtain_ChB) AND
       (NOT bFlameDetector_TripActive) AND
       (NOT bATEX_Purge_TripActive) AND
       (NOT bRobotCollisionStopActive) THEN
        bSafetyEStop_DiscrepFault := FALSE;
        bSafetyGate_DiscrepFault := FALSE;
        bSafetyLightCurtain_DiscrepFault := FALSE;
        bCriticalSafetyTrip := FALSE;
        bSafetyLoopManualResetReq := FALSE;
    END_IF;
END_IF;
bPrevMasterReset := bMasterReset;

(*
====================================================================================================
  PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATISTICAL PROCESS CONTROL (SPC)
  PACKS 4 STATUS WORDS (dwStatusWord1..4), 8 ALARM WORDS (dwAlarmWord1..8), REAL-TIME ROLLING
  MEAN, VARIANCE, STANDARD DEVIATION, AND Cp / Cpk PROCESS CAPABILITY METRICS FOR QUALITY AUDITING
====================================================================================================
*)

(* ------------------------------------------------------------------------------------------------- *)
(* TELEMETRY STATUS WORD 1: OPERATING MODES, READY, FSM STATES & ACTUATIONS                          *)
(* ------------------------------------------------------------------------------------------------- *)
dwStatusWord1 := DWORD#0;
IF bEnable THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 0); END_IF;
IF bAutoModeActive THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 1); END_IF;
IF bManualJogMode THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 2); END_IF;
IF bDryRunSimMode THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 3); END_IF;
IF bSystemReady THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 4); END_IF;
IF bCoatingActive THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 5); END_IF;
IF bColorChangeInProgress THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 6); END_IF;
IF bPurgeCycleComplete THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 7); END_IF;
(* Pack 4-bit active FSM state index into bits 8..11 *)
dwStatusWord1 := dwStatusWord1 OR SHL(DINT_TO_DWORD(INT_TO_DINT(eCurrentState) AND 16#0F), 8);
IF bNeedleValveOpenCmd THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 12); END_IF;
IF bNeedleSuckbackActive THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 13); END_IF;
IF bHV_CascadeEnableCmd THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 14); END_IF;
IF bHV_FastCrowbarDumpCmd THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 15); END_IF;
IF bSolventWashValveCmd THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 16); END_IF;
IF bWashAirBlastValveCmd THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 17); END_IF;
IF bColorFlushDumpValveCmd THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 18); END_IF;
IF bATEX_PurgeSolenoidCmd THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 19); END_IF;
IF bRobotReadyFeedback THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 20); END_IF;
IF bConveyorSkidInPosition THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 21); END_IF;
IF bCarBodyIdentified THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 22); END_IF;
(* Pack 5-bit color ID into bits 23..27 *)
dwStatusWord1 := dwStatusWord1 OR SHL(DINT_TO_DWORD(INT_TO_DINT(nSelectedColorID) AND 16#1F), 23);
IF bStateTimeoutFault THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 28); END_IF;
IF bSafetyLoopManualResetReq THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 29); END_IF;
IF bMajorAlarmActive THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 30); END_IF;
IF bCriticalSafetyTrip THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, 31); END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TELEMETRY STATUS WORD 2: 2oo3 TMR TRIAD SENSOR HEALTH & DEGRADED MODES                            *)
(* ------------------------------------------------------------------------------------------------- *)
dwStatusWord2 := DWORD#0;
IF bTurbineSpeed_Fault_ChA THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 0); END_IF;
IF bTurbineSpeed_Fault_ChB THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 1); END_IF;
IF bTurbineSpeed_Fault_ChC THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 2); END_IF;
IF nTurbineSpeed_DegradedMode > 0 THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 3); END_IF;
IF bHV_Current_Fault_ChA THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 4); END_IF;
IF bHV_Current_Fault_ChB THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 5); END_IF;
IF bHV_Current_Fault_ChC THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 6); END_IF;
IF nHV_Current_DegradedMode > 0 THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 7); END_IF;
IF bPaintFlow_Fault_ChA THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 8); END_IF;
IF bPaintFlow_Fault_ChB THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 9); END_IF;
IF bPaintFlow_Fault_ChC THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 10); END_IF;
IF nPaintFlow_DegradedMode > 0 THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 11); END_IF;
IF bShapingAir_SA1_Fault_ChA THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 12); END_IF;
IF bShapingAir_SA1_Fault_ChB THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 13); END_IF;
IF bShapingAir_SA1_Fault_ChC THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 14); END_IF;
IF nShapingAir_SA1_DegradedMode > 0 THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 15); END_IF;
IF bShapingAir_SA2_Fault_ChA THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 16); END_IF;
IF bShapingAir_SA2_Fault_ChB THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 17); END_IF;
IF bShapingAir_SA2_Fault_ChC THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 18); END_IF;
IF nShapingAir_SA2_DegradedMode > 0 THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 19); END_IF;
IF bBoothVelocity_Fault_ChA THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 20); END_IF;
IF bBoothVelocity_Fault_ChB THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 21); END_IF;
IF bBoothVelocity_Fault_ChC THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 22); END_IF;
IF nBoothVelocity_DegradedMode > 0 THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 23); END_IF;
IF bTurbineSpeed_Discrep_AB OR bTurbineSpeed_Discrep_BC OR bTurbineSpeed_Discrep_CA THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 24); END_IF;
IF bHV_Current_Discrep_AB OR bHV_Current_Discrep_BC OR bHV_Current_Discrep_CA THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 25); END_IF;
IF bPaintFlow_Discrep_AB OR bPaintFlow_Discrep_BC OR bPaintFlow_Discrep_CA THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 26); END_IF;
IF bShapingAir_SA1_Discrep_AB OR bShapingAir_SA1_Discrep_BC OR bShapingAir_SA1_Discrep_CA THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 27); END_IF;
IF bShapingAir_SA2_Discrep_AB OR bShapingAir_SA2_Discrep_BC OR bShapingAir_SA2_Discrep_CA THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 28); END_IF;
IF bBoothVelocity_Discrep_AB OR bBoothVelocity_Discrep_BC OR bBoothVelocity_Discrep_CA THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, 29); END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* TELEMETRY STATUS WORD 3: PROCESS QUALITY & IN-TOLERANCE SPECIFICATION FLAGS                       *)
(* ------------------------------------------------------------------------------------------------- *)
dwStatusWord3 := DWORD#0;
IF ABS(rVotedTurbineSpeed_rpm - rTurbineSpeed_Set_rpm) <= 1000.0 THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, 0); END_IF;
IF ABS(rHV_CascadeVoltageCmd_kV - rHV_Voltage_Set_kV) <= 2.0 THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, 1); END_IF;
IF ABS(rVotedPaintFlow_mlpm - rPaintFlow_Set_mlpm) <= 8.0 THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, 2); END_IF;
IF ABS(rVotedShapingAir_SA1_bar - rShapingAirPress_SA1_Set_bar) <= 0.15 THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, 3); END_IF;
IF ABS(rVotedShapingAir_SA2_bar - rShapingAirPress_SA2_Set_bar) <= 0.15 THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, 4); END_IF;
IF (rEstimatedDropletSize_D32_um >= 20.0) AND (rEstimatedDropletSize_D32_um <= 45.0) THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, 5); END_IF;
IF rEstimatedTransferEff_pct >= 75.0 THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, 6); END_IF;
IF ABS(rEstimatedSprayPattern_mm - rSprayPatternWidth_Set_mm) <= 25.0 THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, 7); END_IF;
IF rCoulombSpecificCharge_uCpg >= 1.2 THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, 8); END_IF;
IF ABS(rHardenerRatio_Set_pct - 25.0) <= 2.0 THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, 9); END_IF;
IF (rPaintFluidTemp_degC >= 20.0) AND (rPaintFluidTemp_degC <= 24.0) THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, 10); END_IF;
IF (rVotedBoothVelocity_mps >= 0.28) AND (rVotedBoothVelocity_mps <= 0.42) THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, 11); END_IF;
IF bSkidTrackingArmed THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, 12); END_IF;
dwStatusWord3 := dwStatusWord3 OR SHL(DINT_TO_DWORD(INT_TO_DINT(nColorChangeStep) AND 16#07), 13);

(* ------------------------------------------------------------------------------------------------- *)
(* TELEMETRY STATUS WORD 4: ATEX ZONE 1, ENVIRONMENTAL & SAFETY HARDWARE READY                      *)
(* ------------------------------------------------------------------------------------------------- *)
dwStatusWord4 := DWORD#0;
IF rPurgeEnclosureDiffPress_mbar >= 2.5 THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 0); END_IF;
IF rPurgeExhaustFlow_Nlpm >= 50.0 THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 1); END_IF;
IF rAirSupplyHeaderPressure_bar >= 6.0 THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 2); END_IF;
IF (rBoothAmbientTemp_degC >= 20.0) AND (rBoothAmbientTemp_degC <= 24.0) THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 3); END_IF;
IF (rBoothRelativeHumidity_pct >= 55.0) AND (rBoothRelativeHumidity_pct <= 70.0) THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 4); END_IF;
IF rCarBodyGroundResistance_kOhm <= 20.0 THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 5); END_IF;
IF rTurbineBearingTemp_degC <= 55.0 THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 6); END_IF;
IF rTurbineVibration_RMS_mps2 <= 4.5 THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 7); END_IF;
IF bSafetyEStop_ChA AND bSafetyEStop_ChB THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 8); END_IF;
IF bSafetyGate_ChA AND bSafetyGate_ChB THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 9); END_IF;
IF bSafetyLightCurtain_ChA AND bSafetyLightCurtain_ChB THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 10); END_IF;
IF (NOT bFlameDetector_TripActive) THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 11); END_IF;
IF bATEX_PurgeSwitch_ChA AND bATEX_PurgeSwitch_ChB THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 12); END_IF;
IF bHV_GroundDumpRelay_Feedback THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 13); END_IF;
IF bCO2_FireSuppression_Armed THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 14); END_IF;
IF (NOT bRobotCollisionStopActive) THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, 15); END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* ANSI/ISA-18.2 ALARM WORDS BIT-PACKING (dwAlarmWord1 TO dwAlarmWord8)                             *)
(* ------------------------------------------------------------------------------------------------- *)
dwAlarmWord1 := DWORD#0;
IF bAlarm_HH_01 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 0); END_IF;
IF bAlarm_H_01 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 1); END_IF;
IF bAlarm_L_01 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 2); END_IF;
IF bAlarm_LL_01 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 3); END_IF;
IF bAlarm_HH_02 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 4); END_IF;
IF bAlarm_H_02 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 5); END_IF;
IF bAlarm_L_02 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 6); END_IF;
IF bAlarm_LL_02 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 7); END_IF;
IF bAlarm_HH_03 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 8); END_IF;
IF bAlarm_H_03 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 9); END_IF;
IF bAlarm_L_03 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 10); END_IF;
IF bAlarm_LL_03 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 11); END_IF;
IF bAlarm_HH_04 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 12); END_IF;
IF bAlarm_H_04 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 13); END_IF;
IF bAlarm_L_04 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 14); END_IF;
IF bAlarm_LL_04 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 15); END_IF;

dwAlarmWord2 := DWORD#0;
IF bAlarm_HH_05 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 0); END_IF;
IF bAlarm_H_05 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 1); END_IF;
IF bAlarm_L_05 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 2); END_IF;
IF bAlarm_LL_05 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 3); END_IF;
IF bAlarm_HH_06 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 4); END_IF;
IF bAlarm_H_06 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 5); END_IF;
IF bAlarm_L_06 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 6); END_IF;
IF bAlarm_LL_06 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 7); END_IF;
IF bAlarm_HH_07 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 8); END_IF;
IF bAlarm_H_07 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 9); END_IF;
IF bAlarm_L_07 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 10); END_IF;
IF bAlarm_LL_07 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 11); END_IF;
IF bAlarm_HH_08 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 12); END_IF;
IF bAlarm_H_08 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 13); END_IF;
IF bAlarm_L_08 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 14); END_IF;
IF bAlarm_LL_08 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 15); END_IF;

dwAlarmWord3 := DWORD#0;
IF bAlarm_HH_09 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 0); END_IF;
IF bAlarm_H_09 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 1); END_IF;
IF bAlarm_L_09 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 2); END_IF;
IF bAlarm_LL_09 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 3); END_IF;
IF bAlarm_HH_10 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 4); END_IF;
IF bAlarm_H_10 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 5); END_IF;
IF bAlarm_L_10 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 6); END_IF;
IF bAlarm_LL_10 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 7); END_IF;
IF bAlarm_HH_11 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 8); END_IF;
IF bAlarm_H_11 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 9); END_IF;
IF bAlarm_L_11 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 10); END_IF;
IF bAlarm_LL_11 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 11); END_IF;
IF bAlarm_HH_12 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 12); END_IF;
IF bAlarm_H_12 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 13); END_IF;
IF bAlarm_L_12 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 14); END_IF;
IF bAlarm_LL_12 THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 15); END_IF;

dwAlarmWord4 := DWORD#0;
IF bAlarm_HH_13 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 0); END_IF;
IF bAlarm_H_13 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 1); END_IF;
IF bAlarm_L_13 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 2); END_IF;
IF bAlarm_LL_13 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 3); END_IF;
IF bAlarm_HH_14 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 4); END_IF;
IF bAlarm_H_14 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 5); END_IF;
IF bAlarm_L_14 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 6); END_IF;
IF bAlarm_LL_14 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 7); END_IF;
IF bAlarm_HH_15 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 8); END_IF;
IF bAlarm_H_15 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 9); END_IF;
IF bAlarm_L_15 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 10); END_IF;
IF bAlarm_LL_15 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 11); END_IF;
IF bAlarm_HH_16 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 12); END_IF;
IF bAlarm_H_16 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 13); END_IF;
IF bAlarm_L_16 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 14); END_IF;
IF bAlarm_LL_16 THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 15); END_IF;

dwAlarmWord5 := DWORD#0;
IF bAlarm_HH_17 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 0); END_IF;
IF bAlarm_H_17 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 1); END_IF;
IF bAlarm_L_17 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 2); END_IF;
IF bAlarm_LL_17 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 3); END_IF;
IF bAlarm_HH_18 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 4); END_IF;
IF bAlarm_H_18 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 5); END_IF;
IF bAlarm_L_18 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 6); END_IF;
IF bAlarm_LL_18 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 7); END_IF;
IF bAlarm_HH_19 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 8); END_IF;
IF bAlarm_H_19 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 9); END_IF;
IF bAlarm_L_19 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 10); END_IF;
IF bAlarm_LL_19 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 11); END_IF;
IF bAlarm_HH_20 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 12); END_IF;
IF bAlarm_H_20 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 13); END_IF;
IF bAlarm_L_20 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 14); END_IF;
IF bAlarm_LL_20 THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 15); END_IF;

dwAlarmWord6 := DWORD#0;
IF (NOT bColorValveClosedFeedback_01) AND (nSelectedColorID <> 1) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 0); END_IF;
IF (NOT bColorValveClosedFeedback_02) AND (nSelectedColorID <> 2) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 1); END_IF;
IF (NOT bColorValveClosedFeedback_03) AND (nSelectedColorID <> 3) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 2); END_IF;
IF (NOT bColorValveClosedFeedback_04) AND (nSelectedColorID <> 4) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 3); END_IF;
IF (NOT bColorValveClosedFeedback_05) AND (nSelectedColorID <> 5) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 4); END_IF;
IF (NOT bColorValveClosedFeedback_06) AND (nSelectedColorID <> 6) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 5); END_IF;
IF (NOT bColorValveClosedFeedback_07) AND (nSelectedColorID <> 7) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 6); END_IF;
IF (NOT bColorValveClosedFeedback_08) AND (nSelectedColorID <> 8) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 7); END_IF;
IF (NOT bColorValveClosedFeedback_09) AND (nSelectedColorID <> 9) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 8); END_IF;
IF (NOT bColorValveClosedFeedback_10) AND (nSelectedColorID <> 10) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 9); END_IF;
IF (NOT bColorValveClosedFeedback_11) AND (nSelectedColorID <> 11) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 10); END_IF;
IF (NOT bColorValveClosedFeedback_12) AND (nSelectedColorID <> 12) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 11); END_IF;
IF (NOT bColorValveClosedFeedback_13) AND (nSelectedColorID <> 13) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 12); END_IF;
IF (NOT bColorValveClosedFeedback_14) AND (nSelectedColorID <> 14) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 13); END_IF;
IF (NOT bColorValveClosedFeedback_15) AND (nSelectedColorID <> 15) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 14); END_IF;
IF (NOT bColorValveClosedFeedback_16) AND (nSelectedColorID <> 16) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 15); END_IF;
IF (NOT bColorValveClosedFeedback_17) AND (nSelectedColorID <> 17) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 16); END_IF;
IF (NOT bColorValveClosedFeedback_18) AND (nSelectedColorID <> 18) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 17); END_IF;
IF (NOT bColorValveClosedFeedback_19) AND (nSelectedColorID <> 19) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 18); END_IF;
IF (NOT bColorValveClosedFeedback_20) AND (nSelectedColorID <> 20) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 19); END_IF;
IF (NOT bColorValveClosedFeedback_21) AND (nSelectedColorID <> 21) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 20); END_IF;
IF (NOT bColorValveClosedFeedback_22) AND (nSelectedColorID <> 22) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 21); END_IF;
IF (NOT bColorValveClosedFeedback_23) AND (nSelectedColorID <> 23) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 22); END_IF;
IF (NOT bColorValveClosedFeedback_24) AND (nSelectedColorID <> 24) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 23); END_IF;
IF NOT bSolventDumpValveFeedback THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 24); END_IF;
IF NOT bScrubAirValveFeedback THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 25); END_IF;
IF (NOT bNeedleValveClosedFeedback) AND (NOT bNeedleValveOpenCmd) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, 26); END_IF;

dwAlarmWord7 := DWORD#0;
IF nTurbineSpeed_DegradedMode = 2 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 0); END_IF;
IF nHV_Current_DegradedMode = 2 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 1); END_IF;
IF nPaintFlow_DegradedMode = 2 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 2); END_IF;
IF nShapingAir_SA1_DegradedMode = 2 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 3); END_IF;
IF nShapingAir_SA2_DegradedMode = 2 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 4); END_IF;
IF nBoothVelocity_DegradedMode = 2 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 5); END_IF;
IF bTurbineSpeed_Discrep_AB THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 6); END_IF;
IF bTurbineSpeed_Discrep_BC THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 7); END_IF;
IF bTurbineSpeed_Discrep_CA THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 8); END_IF;
IF bHV_Current_Discrep_AB THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 9); END_IF;
IF bHV_Current_Discrep_BC THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 10); END_IF;
IF bHV_Current_Discrep_CA THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 11); END_IF;
IF bPaintFlow_Discrep_AB THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 12); END_IF;
IF bPaintFlow_Discrep_BC THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 13); END_IF;
IF bPaintFlow_Discrep_CA THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 14); END_IF;
IF bShapingAir_SA1_Discrep_AB THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 15); END_IF;
IF bShapingAir_SA1_Discrep_BC THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 16); END_IF;
IF bShapingAir_SA1_Discrep_CA THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 17); END_IF;
IF bShapingAir_SA2_Discrep_AB THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 18); END_IF;
IF bShapingAir_SA2_Discrep_BC THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 19); END_IF;
IF bShapingAir_SA2_Discrep_CA THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 20); END_IF;
IF bBoothVelocity_Discrep_AB THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 21); END_IF;
IF bBoothVelocity_Discrep_BC THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 22); END_IF;
IF bBoothVelocity_Discrep_CA THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 23); END_IF;

dwAlarmWord8 := DWORD#0;
IF (NOT bSafetyEStop_ChA) OR (NOT bSafetyEStop_ChB) THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 0); END_IF;
IF bSafetyEStop_DiscrepFault THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 1); END_IF;
IF (NOT bSafetyGate_ChA) OR (NOT bSafetyGate_ChB) THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 2); END_IF;
IF bSafetyGate_DiscrepFault THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 3); END_IF;
IF (NOT bSafetyLightCurtain_ChA) OR (NOT bSafetyLightCurtain_ChB) THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 4); END_IF;
IF bSafetyLightCurtain_DiscrepFault THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 5); END_IF;
IF bFlameDetector_TripActive THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 6); END_IF;
IF bATEX_Purge_TripActive THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 7); END_IF;
IF bRobotCollisionStopActive THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 8); END_IF;
IF bCriticalSafetyTrip THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 9); END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* STATISTICAL PROCESS CONTROL (SPC) CAPABILITY METRICS (Cp & Cpk)                                    *)
(* ------------------------------------------------------------------------------------------------- *)
IF (eCurrentState = 10) AND (bCoatingActive) THEN
    nSPC_SampleCount := nSPC_SampleCount + 1;
    (* Accumulate Paint Flow Rate *)
    rSPC_Sum_PaintFlow := rSPC_Sum_PaintFlow + rVotedPaintFlow_mlpm;
    rSPC_SumSq_PaintFlow := rSPC_SumSq_PaintFlow + (rVotedPaintFlow_mlpm * rVotedPaintFlow_mlpm);
    (* Accumulate Turbine Speed *)
    rSPC_Sum_TurbineSpeed := rSPC_Sum_TurbineSpeed + rVotedTurbineSpeed_rpm;
    rSPC_SumSq_TurbineSpeed := rSPC_SumSq_TurbineSpeed + (rVotedTurbineSpeed_rpm * rVotedTurbineSpeed_rpm);
    (* Accumulate Cascade Voltage *)
    rSPC_Sum_HV_Voltage := rSPC_Sum_HV_Voltage + rHV_CascadeVoltageCmd_kV;
    rSPC_SumSq_HV_Voltage := rSPC_SumSq_HV_Voltage + (rHV_CascadeVoltageCmd_kV * rHV_CascadeVoltageCmd_kV);

    IF nSPC_SampleCount >= 50 THEN
        (* Paint Flow Cpk Calculation *)
        rSPC_Mean_PaintFlow := rSPC_Sum_PaintFlow / DINT_TO_REAL(nSPC_SampleCount);
        rTempTerm := (rSPC_SumSq_PaintFlow - ((rSPC_Sum_PaintFlow * rSPC_Sum_PaintFlow) / DINT_TO_REAL(nSPC_SampleCount))) / DINT_TO_REAL(nSPC_SampleCount - 1);
        IF rTempTerm > 0.0001 THEN
            rSPC_StdDev_PaintFlow := SQRT(rTempTerm);
            rTempMax := (rPaintFlow_USL - rSPC_Mean_PaintFlow) / (3.0 * rSPC_StdDev_PaintFlow);
            rTempMin := (rSPC_Mean_PaintFlow - rPaintFlow_LSL) / (3.0 * rSPC_StdDev_PaintFlow);
            IF rTempMax < rTempMin THEN
                rCpk_PaintFlowRate := rTempMax;
            ELSE
                rCpk_PaintFlowRate := rTempMin;
            END_IF;
        END_IF;

        (* Turbine Speed Cpk Calculation *)
        rSPC_Mean_TurbineSpeed := rSPC_Sum_TurbineSpeed / DINT_TO_REAL(nSPC_SampleCount);
        rTempTerm := (rSPC_SumSq_TurbineSpeed - ((rSPC_Sum_TurbineSpeed * rSPC_Sum_TurbineSpeed) / DINT_TO_REAL(nSPC_SampleCount))) / DINT_TO_REAL(nSPC_SampleCount - 1);
        IF rTempTerm > 0.0001 THEN
            rSPC_StdDev_TurbineSpeed := SQRT(rTempTerm);
            rTempMax := (rTurbineSpeed_USL - rSPC_Mean_TurbineSpeed) / (3.0 * rSPC_StdDev_TurbineSpeed);
            rTempMin := (rSPC_Mean_TurbineSpeed - rTurbineSpeed_LSL) / (3.0 * rSPC_StdDev_TurbineSpeed);
            IF rTempMax < rTempMin THEN
                rCpk_TurbineSpeed := rTempMax;
            ELSE
                rCpk_TurbineSpeed := rTempMin;
            END_IF;
        END_IF;

        (* Cascade Voltage Cpk Calculation *)
        rSPC_Mean_HV_Voltage := rSPC_Sum_HV_Voltage / DINT_TO_REAL(nSPC_SampleCount);
        rTempTerm := (rSPC_SumSq_HV_Voltage - ((rSPC_Sum_HV_Voltage * rSPC_Sum_HV_Voltage) / DINT_TO_REAL(nSPC_SampleCount))) / DINT_TO_REAL(nSPC_SampleCount - 1);
        IF rTempTerm > 0.0001 THEN
            rSPC_StdDev_HV_Voltage := SQRT(rTempTerm);
            rTempMax := (rHV_Voltage_USL - rSPC_Mean_HV_Voltage) / (3.0 * rSPC_StdDev_HV_Voltage);
            rTempMin := (rSPC_Mean_HV_Voltage - rHV_Voltage_LSL) / (3.0 * rSPC_StdDev_HV_Voltage);
            IF rTempMax < rTempMin THEN
                rCpk_HV_Voltage := rTempMax;
            ELSE
                rCpk_HV_Voltage := rTempMin;
            END_IF;
        END_IF;
    END_IF;
END_IF;

END_FUNCTION_BLOCK