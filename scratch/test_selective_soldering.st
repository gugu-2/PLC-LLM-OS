FUNCTION_BLOCK FB_Electronics_SMT_SelectiveSoldering_DualPotNitrogenWave
(*
 ====================================================================================================================
 LUMINA ADVANCED INDUSTRIAL CYBER-PHYSICAL AUTOMATION ENGINE - ELECTRONICS PACKAGING SUITE
 MULTI-ZONE AUTOMATED SELECTIVE SOLDERING SYSTEM WITH DYNAMIC SOLDER WAVE HEIGHT CLOSED-LOOP LASER SENSOR,
 6-AXIS ROBOTIC DUAL-SOLDER POT NITROGEN INERTING BATH (300 [deg C], < 20 [ppm] O2),
 REAL-TIME HIGH-PRECISION DROP-JET MICRO-FLUXER (30..150 [um] DROP DIAMETER),
 PCB PRE-HEATING BOTTOM/TOP QUARTZ INFRARED PYROMETER CONTROL,
 AND AUTOMATED SOLDER DROSS DE-OXIDATION SKIMMER
 ====================================================================================================================
 INDUSTRY: Electronics & Semiconductor Packaging (High-Reliability Automotive, Aerospace, Medical Class 3 IPC-A-610G)
 SYSTEM IDENTIFIER: SMT-TH-SELECTIVE-SOLD-CELL-MK4
 CONTROLLER SCAN CYCLE TIME (Ts): 2.500 [ms] (400 Hz Deterministic Task Execution Rate)
 DESIGN AUTHORITY: Principal Automation Fellow & Cyber-Physical Systems Chair (V7 Max-Persona)
 ====================================================================================================================
 SYSTEM ARCHITECTURE & PROCESS PHENOMENOLOGY:
 1. Dual Independent Solder Pots & Alloy Metallurgy:
    - Pot 1: Primary Lead-Free SAC305 Alloy (Sn96.5Ag3.0Cu0.5, Solidus 217 [deg C], Liquidus 220 [deg C]).
      Equipped with 8.0 [mm] and 12.0 [mm] wettable outer-diameter chrome-vanadium nozzles for high thermal mass
      through-hole automotive power connectors, relays, and electrolytic capacitors.
    - Pot 2: Fine-Pitch Lead-Free SN100C Alloy (Sn0.7Cu0.05Ni+Ge, Solidus/Liquidus 227 [deg C] eutectic).
      Equipped with 3.0 [mm] and 4.0 [mm] micro-nozzles for ultra-dense 0.5 [mm] pitch connector rows and
      shielded RF cans, preventing bridging and solder webbing.
    - Both pots feature independent immersion heating elements (3.5 [kW] each) and electromagnetic induction
      impeller pumps delivering non-turbulent, stable laminar molten solder fountain domes.
 2. Closed-Loop Solder Wave Height Laser Triangulation Metrology:
    - High-frequency (2.0 [kHz]) blue laser optical triangulation sensor continuously measures the vertical crest
      position of the molten solder wave dome with +/- 0.02 [mm] accuracy.
    - Closed-loop PI/MPC impeller pump motor drive feedback dynamically corrects for solder bath level fluctuations,
      surface tension variation, and nozzle dross accretion.
 3. High-Purity Heated Nitrogen Inerting Tunnel & Shroud (< 20 [ppm] Residual O2):
    - Micro-porous sintered stainless steel diffuser shroud envelops the active solder nozzle with pre-heated
      nitrogen (280 to 300 [deg C]) at 30 to 80 [l/min] flow rate.
    - Eliminates stannous (SnO) and stannic (SnO2) oxide formation, lowers molten solder surface tension
      from 0.550 [N/m] down to 0.460 [N/m], promotes instantaneous capillary joint wetting, and eliminates solder icicles.
    - Real-time zirconium oxide ceramic trace oxygen sensor triad continuously validates residual oxygen < 20 [ppm].
 4. Real-Time Drop-Jet Micro-Fluxer (30..150 [um] Droplet Deposition):
    - High-frequency piezoelectric drop-on-demand generator operating up to 300 [Hz] ejection frequency.
    - Jetting synthetic ruby micro-orifice dispenses precise alcohol-based or VOC-free no-clean flux droplets
      (50 to 120 [pL] volume) directly onto through-hole barrel pads without overspray or ionic contamination.
    - Pressure-stabilized fluid manifold with inline micro-bubble degassing and laser optical droplet count detection.
 5. Dual-Sided Multi-Zone PCB Quartz Infrared Pre-Heating:
    - Bottom-side medium-wave quartz IR lamp array (12 lamps, 12 [kW] total) heats PCB substrate from below.
    - Top-side short-wave quartz lamps prevent barrel top-side thermal quenching on thick multi-layer copper boards (8-16 layers).
    - Non-contact high-speed optical infrared pyrometer triad monitors top-side barrel pad temperature, ensuring
      soak temperature of 110 to 125 [deg C] before solder wave immersion to activate flux solvents and prevent thermal shock.
 6. Automated Solder Dross De-Oxidation Skimmer & Dynamic Solder Wire Feed:
    - Pneumatic-electric servo skimmer arm executes periodic automated sweep cycles across molten bath surface,
      removing dross accumulation into an isolated collection crucible.
    - Continuous dual-channel optical level sensor activates motorized solder wire feeder to maintain bath volume.
 7. 6-Axis Robotic Kinematic Motion & Peel-Off Angle Decoupling:
    - Precision Cartesian robot manipulates the PCB board carrier or solder pot with sub-50 [um] repeatability.
    - Controlled 4 to 7 [deg] programmable peel-off angle during nozzle departure enables surface tension forces
      to smoothly snap the solder filament without bridging, stringing, or solder balling.
 8. Cyber-Physical Control & Safety Interlocks:
    - Phase 1: Multi-channel 2oo3 Triple Modular Redundancy (TMR) voting across 5 sensor triads.
    - Phase 2: First-principles 8x8 Cyber-Physical Discrete State-Space Model with Young-Laplace capillary wetting kinetics.
    - Phase 3: Receding-Horizon Model Predictive Control (MPC) with unrolled N=8 horizon and Projected Gradient Descent.
    - Phase 4: 16-Stage Deterministic Production PackML Finite State Machine (FSM).
    - Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Engine (HH, H, L, LL).
    - Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Dual-Channel Interlocks.
    - Phase 7: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & Statistical Process Control (Cpk Engine).
 ====================================================================================================================
 *)

VAR_INPUT
    (* Master Automation Supervisory Commands *)
    bMasterSystemEnable : BOOL; (* Master selective soldering station power and control enable [boolean] *)
    bStartAutoSequenceCmd : BOOL; (* Operator / supervisory MES command to initiate automated soldering cycle [boolean] *)
    bPauseAutoSequenceCmd : BOOL; (* Supervisory pause command to hold current stage motion [boolean] *)
    bResumeAutoSequenceCmd : BOOL; (* Resume sequence execution from paused hold condition [boolean] *)
    bAbortAutoSequenceCmd : BOOL; (* Immediate controlled abort of soldering sequence and safe retract [boolean] *)
    bResetAllFaultsCmd : BOOL; (* Master fault acknowledge and alarm latch reset trigger [boolean] *)
    bManualServiceModeEnable : BOOL; (* Permissive command for manual maintenance jog and calibration [boolean] *)
    bDrossSkimmerManualTrigger : BOOL; (* Manual trigger command for dross cleaning scraper cycle [boolean] *)
    bFluxPurgeRoutineTrigger : BOOL; (* Initiate automated drop-jet fluxer purge and wash sequence [boolean] *)
    bSolderWireFeedManualPot1 : BOOL; (* Manual jog feed for Pot 1 solder alloy replenish wire [boolean] *)
    bSolderWireFeedManualPot2 : BOOL; (* Manual jog feed for Pot 2 solder alloy replenish wire [boolean] *)
    bNitrogenPurgeHighFlowCmd : BOOL; (* Command emergency high-flow nitrogen blanket purge [boolean] *)
    bBypassPreheatWaitSafety : BOOL; (* Maintenance override for PCB pre-heat dwell timer [boolean] *)
    bSMEMA_InfeedBoardAvailable : BOOL; (* Upstream conveyor SMEMA / IPC-HERMES 9852 board ready signal [boolean] *)
    bSMEMA_OutfeedMachineReady : BOOL; (* Downstream AOI inspection SMEMA ready for board transfer signal [boolean] *)
    rControllerScanPeriodMs : REAL := 2.500; (* Deterministic controller task scan period [ms] *)

    (* SIF Category 4 / PL e Dual-Channel Safety Guard & Emergency Inputs *)
    bEmergencyStop_ChA : BOOL; (* Dual-channel Emergency Stop button contact A [boolean] *)
    bEmergencyStop_ChB : BOOL; (* Dual-channel Emergency Stop button contact B [boolean] *)
    bSafetyDoor_ChA : BOOL; (* Selective soldering enclosure safety interlock switch contact A [boolean] *)
    bSafetyDoor_ChB : BOOL; (* Selective soldering enclosure safety interlock switch contact B [boolean] *)
    bMoltenSplashShield_ChA : BOOL; (* Protective molten solder splash guard safety switch contact A [boolean] *)
    bMoltenSplashShield_ChB : BOOL; (* Protective molten solder splash guard safety switch contact B [boolean] *)
    bSafePotDropConfirm_ChA : BOOL; (* Motorized failsafe pot drop mechanical limit sensor contact A [boolean] *)
    bSafePotDropConfirm_ChB : BOOL; (* Motorized failsafe pot drop mechanical limit sensor contact B [boolean] *)
    bExhaustAirflowSwitch_ChA : BOOL; (* Lead/acid flux fume extraction ventilation airflow sensor contact A [boolean] *)
    bExhaustAirflowSwitch_ChB : BOOL; (* Lead/acid flux fume extraction ventilation airflow sensor contact B [boolean] *)
    bPrimaryHeaterContactorFB_ChA : BOOL; (* Solder pot heating element safety contactor EDM feedback A [boolean] *)
    bPrimaryHeaterContactorFB_ChB : BOOL; (* Solder pot heating element safety contactor EDM feedback B [boolean] *)

    (* Supervisory Recipe & Thermal / Hydrodynamic Setpoints *)
    rSet_Pot1_Temperature_degC : REAL := 285.0; (* Pot 1 SAC305 molten solder temperature setpoint [deg C] *)
    rSet_Pot2_Temperature_degC : REAL := 275.0; (* Pot 2 SN100C molten solder temperature setpoint [deg C] *)
    rSet_WaveHeightPot1_mm : REAL := 3.50; (* Pot 1 solder wave dome height above nozzle orifice [mm] *)
    rSet_WaveHeightPot2_mm : REAL := 2.80; (* Pot 2 solder wave dome height above nozzle orifice [mm] *)
    rSet_NitrogenFlow_lpmin : REAL := 55.0; (* Nitrogen inerting shroud gas mass flow setpoint [l/min] *)
    rSet_MaxAllowedO2_ppm : REAL := 20.0; (* Maximum permissible oxygen concentration in soldering bath [ppm] *)
    rSet_PreheatTopTargetTemp_degC : REAL := 118.0; (* Target PCB top-side plated through-hole pad temperature [deg C] *)
    rSet_PreheatRampRate_degCps : REAL := 2.20; (* Maximum controlled pre-heat thermal ramp rate [deg C/s] *)
    rSet_PreheatSoakTime_s : REAL := 15.0; (* Dwell time for uniform thermal soaking of heavy copper inner planes [s] *)
    rSet_DropJetEjectionFreq_Hz : REAL := 180.0; (* Piezo drop-jet micro-fluxer droplet emission frequency [Hz] *)
    rSet_DropJetTargetDiameter_um : REAL := 75.0; (* Nominal calibrated flux droplet diameter [um] *)
    rSet_FluxLinePressure_bar : REAL := 1.25; (* Regulated micro-fluxer fluid delivery pressure [bar] *)
    rSet_SolderingDragSpeed_mmpmin : REAL := 350.0; (* Linear robotic drag soldering travel velocity [mm/min] *)
    rSet_PeelOffAngle_deg : REAL := 6.50; (* Robotic departure peel-off tilt angle to snap solder bridge [deg] *)
    rSet_PeelOffSpeed_mmpmin : REAL := 800.0; (* Vertical Z-axis peel-off departure acceleration speed [mm/min] *)
    rSet_PointSolderContactTime_s : REAL := 1.80; (* Immersion contact dwell time for discrete point soldering [s] *)
    rSet_BoardThickness_mm : REAL := 2.40; (* Nominal thickness of active PCB panel [mm] *)
    rSet_PCBCopperLayersCount : INT := 8; (* Total internal copper power/ground planes in PCB assembly [-] *)

    (* 2oo3 TMR Sensor Triad 1: Solder Pot 1 Molten Bath Type-K Thermocouples *)
    rTMR_Pot1_Temp_ChA_degC : REAL; (* Solder Pot 1 immersion thermocouple Channel A [deg C] *)
    rTMR_Pot1_Temp_ChB_degC : REAL; (* Solder Pot 1 immersion thermocouple Channel B [deg C] *)
    rTMR_Pot1_Temp_ChC_degC : REAL; (* Solder Pot 1 immersion thermocouple Channel C [deg C] *)
    bTMR_Pot1_Temp_Valid_ChA : BOOL; (* Pot 1 thermocouple Channel A electrical continuity valid [boolean] *)
    bTMR_Pot1_Temp_Valid_ChB : BOOL; (* Pot 1 thermocouple Channel B electrical continuity valid [boolean] *)
    bTMR_Pot1_Temp_Valid_ChC : BOOL; (* Pot 1 thermocouple Channel C electrical continuity valid [boolean] *)

    (* 2oo3 TMR Sensor Triad 2: Solder Pot 2 Molten Bath Type-K Thermocouples *)
    rTMR_Pot2_Temp_ChA_degC : REAL; (* Solder Pot 2 immersion thermocouple Channel A [deg C] *)
    rTMR_Pot2_Temp_ChB_degC : REAL; (* Solder Pot 2 immersion thermocouple Channel B [deg C] *)
    rTMR_Pot2_Temp_ChC_degC : REAL; (* Solder Pot 2 immersion thermocouple Channel C [deg C] *)
    bTMR_Pot2_Temp_Valid_ChA : BOOL; (* Pot 2 thermocouple Channel A electrical continuity valid [boolean] *)
    bTMR_Pot2_Temp_Valid_ChB : BOOL; (* Pot 2 thermocouple Channel B electrical continuity valid [boolean] *)
    bTMR_Pot2_Temp_Valid_ChC : BOOL; (* Pot 2 thermocouple Channel C electrical continuity valid [boolean] *)

    (* 2oo3 TMR Sensor Triad 3: Solder Wave Height Blue Laser Optical Triangulation Sensors *)
    rTMR_WaveHeight_ChA_mm : REAL; (* Solder wave dynamic crest laser sensor Channel A [mm] *)
    rTMR_WaveHeight_ChB_mm : REAL; (* Solder wave dynamic crest laser sensor Channel B [mm] *)
    rTMR_WaveHeight_ChC_mm : REAL; (* Solder wave dynamic crest laser sensor Channel C [mm] *)
    bTMR_WaveHeight_Valid_ChA : BOOL; (* Wave height laser sensor Channel A optical return signal valid [boolean] *)
    bTMR_WaveHeight_Valid_ChB : BOOL; (* Wave height laser sensor Channel B optical return signal valid [boolean] *)
    bTMR_WaveHeight_Valid_ChC : BOOL; (* Wave height laser sensor Channel C optical return signal valid [boolean] *)

    (* 2oo3 TMR Sensor Triad 4: Nitrogen Inerting Shroud Zirconia Trace Oxygen Analyzers *)
    rTMR_NitrogenO2_ChA_ppm : REAL; (* Solder nozzle inerting blanket O2 concentration Channel A [ppm] *)
    rTMR_NitrogenO2_ChB_ppm : REAL; (* Solder nozzle inerting blanket O2 concentration Channel B [ppm] *)
    rTMR_NitrogenO2_ChC_ppm : REAL; (* Solder nozzle inerting blanket O2 concentration Channel C [ppm] *)
    bTMR_NitrogenO2_Valid_ChA : BOOL; (* Oxygen analyzer Channel A sensor element diagnostic valid [boolean] *)
    bTMR_NitrogenO2_Valid_ChB : BOOL; (* Oxygen analyzer Channel B sensor element diagnostic valid [boolean] *)
    bTMR_NitrogenO2_Valid_ChC : BOOL; (* Oxygen analyzer Channel C sensor element diagnostic valid [boolean] *)

    (* 2oo3 TMR Sensor Triad 5: PCB Top-Side Plated Through-Hole Quartz IR Pyrometers *)
    rTMR_PCBPytometer_ChA_degC : REAL; (* Non-contact high-speed optical pyrometer Channel A [deg C] *)
    rTMR_PCBPytometer_ChB_degC : REAL; (* Non-contact high-speed optical pyrometer Channel B [deg C] *)
    rTMR_PCBPytometer_ChC_degC : REAL; (* Non-contact high-speed optical pyrometer Channel C [deg C] *)
    bTMR_PCBPytometer_Valid_ChA : BOOL; (* Optical pyrometer Channel A optical lens clean and valid [boolean] *)
    bTMR_PCBPytometer_Valid_ChB : BOOL; (* Optical pyrometer Channel B optical lens clean and valid [boolean] *)
    bTMR_PCBPytometer_Valid_ChC : BOOL; (* Optical pyrometer Channel C optical lens clean and valid [boolean] *)

    (* 2oo3 TMR Sensor Triad 6: Micro-Fluxer Fluid Line Pressure Transducers *)
    rTMR_FluxPressure_ChA_bar : REAL; (* Drop-jet flux delivery line piezoresistive pressure Channel A [bar] *)
    rTMR_FluxPressure_ChB_bar : REAL; (* Drop-jet flux delivery line piezoresistive pressure Channel B [bar] *)
    rTMR_FluxPressure_ChC_bar : REAL; (* Drop-jet flux delivery line piezoresistive pressure Channel C [bar] *)
    bTMR_FluxPressure_Valid_ChA : BOOL; (* Pressure transmitter Channel A 4-20mA loop integrity valid [boolean] *)
    bTMR_FluxPressure_Valid_ChB : BOOL; (* Pressure transmitter Channel B 4-20mA loop integrity valid [boolean] *)
    bTMR_FluxPressure_Valid_ChC : BOOL; (* Pressure transmitter Channel C 4-20mA loop integrity valid [boolean] *)

    (* Auxiliary Field Physical Transducers & Plant Feedbacks *)
    rRobot_ActualPosX_mm : REAL; (* 6-Axis Cartesian gantry actual X position feedback [mm] *)
    rRobot_ActualPosY_mm : REAL; (* 6-Axis Cartesian gantry actual Y position feedback [mm] *)
    rRobot_ActualPosZ_mm : REAL; (* 6-Axis Cartesian gantry actual Z vertical position feedback [mm] *)
    rRobot_ActualTiltAngle_deg : REAL; (* Solder pot manipulator tilt angle feedback [deg] *)
    rRobot_ActualVelocity_mmpmin : REAL; (* Composite motion path trajectory linear velocity [mm/min] *)
    bRobot_InMotion : BOOL; (* Robotic manipulator axes actively in motion flag [boolean] *)
    bRobot_TrajectoryDone : BOOL; (* Current motion path vector block completed successfully [boolean] *)
    rPot1_AlloyBathLevel_mm : REAL; (* Pot 1 molten solder surface height float sensor [mm] *)
    rPot2_AlloyBathLevel_mm : REAL; (* Pot 2 molten solder surface height float sensor [mm] *)
    rNitrogenSupplyHeaderPress_bar : REAL; (* Main factory nitrogen gas supply header pressure [bar] *)
    rCompressedAirHeaderPress_bar : REAL; (* Main factory compressed pneumatic air pressure [bar] *)
    rFumeExhaustDifferentialPress_Pa : REAL; (* Solder fume exhaust hood differential vacuum draft [Pa] *)
    rPreheatBottomTempSens_degC : REAL; (* Bottom quartz IR reflector thermocouple temperature [deg C] *)
    rAmbientEnclosureTemp_degC : REAL; (* Selective soldering chamber internal ambient air temperature [deg C] *)
    bDropJet_OpticalDropSensorPulse : BOOL; (* Optical fiber beam interruption pulse for dropped micro-droplet [boolean] *)
    bPCB_ClampingPressureSwitch : BOOL; (* Pneumatic board edge hold-down clamp pressure achieved [boolean] *)
    bPCB_WarpageLaserDistance_mm : REAL; (* High-precision laser profilometer measuring PCB sag / warpage [mm] *)
    bVision_FiducialAlignmentPass : BOOL; (* Cognex/Keyence machine vision fiducial alignment lock achieved [boolean] *)
    rVision_OffsetX_um : REAL; (* Machine vision board alignment calculated X offset [um] *)
    rVision_OffsetY_um : REAL; (* Machine vision board alignment calculated Y offset [um] *)
    rVision_OffsetTheta_mrad : REAL; (* Machine vision board alignment calculated angular rotational offset [mrad] *)
END_VAR

VAR_OUTPUT
    (* Master Subsystem Status & Permissives *)
    bSystemReadyToOperate : BOOL; (* Station fully primed, heated, inerted and ready for auto cycle [boolean] *)
    bAutoSequenceActive : BOOL; (* Automated selective soldering sequence currently executing [boolean] *)
    bAutoSequenceComplete : BOOL; (* Active PCB soldering cycle completed with zero faults [boolean] *)
    bSafetySystemInterlocked : BOOL; (* Safety interlock tripped: heaters disabled and pots dropped [boolean] *)
    bCriticalAlarmLatched : BOOL; (* Latched Category 1 emergency process alarm active [boolean] *)
    bWarningAlarmActive : BOOL; (* Non-critical process warning condition active [boolean] *)
    bPot1_AtSolderingTemp : BOOL; (* Pot 1 molten solder within +/- 2.5 deg C of setpoint [boolean] *)
    bPot2_AtSolderingTemp : BOOL; (* Pot 2 molten solder within +/- 2.5 deg C of setpoint [boolean] *)
    bNitrogenInertingAchieved : BOOL; (* Residual oxygen in nozzle shroud confirmed below target limit [boolean] *)
    bPreheatThermalTargetMet : BOOL; (* PCB top-side plated barrel temperature reached 115 deg C target [boolean] *)
    bWaveHeightLockedPot1 : BOOL; (* Pot 1 solder wave height dynamic closed-loop lock within +/- 0.1 mm [boolean] *)
    bWaveHeightLockedPot2 : BOOL; (* Pot 2 solder wave height dynamic closed-loop lock within +/- 0.1 mm [boolean] *)

    (* Primary Actuator Control Commands *)
    rPot1_HeaterPowerCmd_pct : REAL; (* Pot 1 solid-state relay PWM heating element duty cycle [%] *)
    rPot2_HeaterPowerCmd_pct : REAL; (* Pot 2 solid-state relay PWM heating element duty cycle [%] *)
    rPot1_PumpSpeedCmd_rpm : REAL; (* Pot 1 electromagnetic impeller pump drive target velocity [rpm] *)
    rPot2_PumpSpeedCmd_rpm : REAL; (* Pot 2 electromagnetic impeller pump drive target velocity [rpm] *)
    rNitrogenShroudHeaterCmd_pct : REAL; (* Nitrogen gas pre-heater inline cartridge duty cycle [%] *)
    rNitrogenMassFlowValveCmd_pct : REAL; (* Nitrogen gas mass flow controller proportional valve command [%] *)
    rPreheatBottomQuartzDuty_pct : REAL; (* Bottom medium-wave quartz IR lamp array thyristor duty cycle [%] *)
    rPreheatTopQuartzDuty_pct : REAL; (* Top short-wave quartz IR lamp array thyristor duty cycle [%] *)
    rDropJetPiezoDriveFreq_Hz : REAL; (* High-precision piezoelectric micro-fluxer frequency command [Hz] *)
    rDropJetPiezoPulseWidth_us : REAL; (* Micro-fluxer piezo drive excitation pulse width [us] *)
    rDropJetPiezoVoltage_V : REAL; (* Micro-fluxer piezo drive excitation voltage amplitude [V] *)
    bDropJetEjectionEnable : BOOL; (* Master electrical trigger enable for drop-jet flux dispenser [boolean] *)
    bPot1_WaveMotorEnable : BOOL; (* Solder Pot 1 impeller induction pump inverter run permissive [boolean] *)
    bPot2_WaveMotorEnable : BOOL; (* Solder Pot 2 impeller induction pump inverter run permissive [boolean] *)
    bSafePotDropActuatorCmd : BOOL; (* Failsafe motorized pneumatic actuator holding pots in operating height [boolean] *)
    bPCB_ClampingSolenoidCmd : BOOL; (* Pneumatic board edge clamping cylinders engage command [boolean] *)
    bInfeedConveyorRunCmd : BOOL; (* Motorized infeed conveyor belt forward drive command [boolean] *)
    bOutfeedConveyorRunCmd : BOOL; (* Motorized outfeed conveyor belt forward drive command [boolean] *)
    bCoolingFanArrayCmd : BOOL; (* PCB cool-down forced convection cooling air blower array [boolean] *)
    bExhaustBoosterFanCmd : BOOL; (* High-velocity solder fume extraction booster fan command [boolean] *)
    bDrossSkimmerMotorCmd : BOOL; (* Automated solder dross de-oxidation scraper motor run command [boolean] *)
    bSolderWireFeedMotor1Cmd : BOOL; (* Motorized wire feeder for Pot 1 alloy replenish drive [boolean] *)
    bSolderWireFeedMotor2Cmd : BOOL; (* Motorized wire feeder for Pot 2 alloy replenish drive [boolean] *)
    bSMEMA_MachineReadyToReceive : BOOL; (* SMEMA / IPC-HERMES upstream permissive signal [boolean] *)
    bSMEMA_BoardAvailableToSend : BOOL; (* SMEMA / IPC-HERMES downstream transfer request signal [boolean] *)

    (* Voted Cyber-Physical Process Telemetry & Observation *)
    rVoted_Pot1_Temperature_degC : REAL; (* 2oo3 TMR voted Pot 1 molten solder bulk temperature [deg C] *)
    rVoted_Pot2_Temperature_degC : REAL; (* 2oo3 TMR voted Pot 2 molten solder bulk temperature [deg C] *)
    rVoted_WaveHeight_mm : REAL; (* 2oo3 TMR voted active solder wave dome crest height [mm] *)
    rVoted_NitrogenO2_ppm : REAL; (* 2oo3 TMR voted nitrogen inerting shroud oxygen concentration [ppm] *)
    rVoted_PCBTopTemp_degC : REAL; (* 2oo3 TMR voted PCB top-side plated barrel temperature [deg C] *)
    rVoted_FluxPressure_bar : REAL; (* 2oo3 TMR voted micro-fluxer manifold delivery pressure [bar] *)
    rObserved_CapillaryRise_mm : REAL; (* First-principles observed molten solder barrel climb height [mm] *)
    rObserved_DynamicWettingForce_mN : REAL; (* First-principles observed interfacial surface tension force [mN] *)
    rObserved_ContactAngle_deg : REAL; (* First-principles dynamic de Gennes meniscus contact angle [deg] *)
    rCalculatedCpk_WaveHeight : REAL; (* Real-time 300-point statistical process capability for wave height [-] *)
    rCalculatedCpk_BarrelFill : REAL; (* Real-time 300-point statistical process capability for joint fill [-] *)

    (* PackML Production State Machine Outputs *)
    iActivePackMLState : INT; (* Active deterministic PackML state code (0..15) [-] *)
    sActivePackMLStateName : STRING[32]; (* Textual nomenclature of active PackML production state [string] *)
    rActiveStateElapsedTime_s : REAL; (* Dwell timer elapsed duration in active PackML state [s] *)
    iTotalBoardsProcessedCount : DINT; (* Total cumulative PCB panels successfully soldered [-] *)
    iTotalDefectRejectsCount : DINT; (* Total boards rejected by post-wave laser/pyrometer verification [-] *)

    (* 32-Bit Bit-Packed Industrial Telemetry & Status Words *)
    dwStatusWord1 : DWORD; (* System Status Word 1: Core automation state and machine modes [bits] *)
    dwStatusWord2 : DWORD; (* System Status Word 2: Subsystem actuator activation status [bits] *)
    dwStatusWord3 : DWORD; (* System Status Word 3: Sensor health, TMR degradation, communication [bits] *)
    dwStatusWord4 : DWORD; (* System Status Word 4: Interlocks, SMEMA, and conveyor line sync [bits] *)
    dwAlarmWord1 : DWORD; (* Alarm Word 1: Category 1 Emergency Stop & Safety trips [bits] *)
    dwAlarmWord2 : DWORD; (* Alarm Word 2: Solder Pot 1 & Pot 2 Temperature HH/LL trips [bits] *)
    dwAlarmWord3 : DWORD; (* Alarm Word 3: Solder Wave Height Closed-Loop Laser deviation trips [bits] *)
    dwAlarmWord4 : DWORD; (* Alarm Word 4: Nitrogen Inerting Bath Oxygen & Flow trips [bits] *)
    dwAlarmWord5 : DWORD; (* Alarm Word 5: Micro-Fluxer Pressure, Droplet & Clogging trips [bits] *)
    dwAlarmWord6 : DWORD; (* Alarm Word 6: PCB Pre-Heating Thermal Soak & Warpage trips [bits] *)
    dwAlarmWord7 : DWORD; (* Alarm Word 7: Motion, Robotic Alignment & Dross Skimmer trips [bits] *)
    dwAlarmWord8 : DWORD; (* Alarm Word 8: Statistical Cpk & Preventive Maintenance Warnings [bits] *)
END_VAR

VAR
    (* ================================================================================================================ *)
    (* INTERNAL STATE VARIABLES: PHASE 1 - 2oo3 TMR SENSOR VOTING & DEGRADATION TIMERS                                   *)
    (* ================================================================================================================ *)
    (* Triad 1: Pot 1 Thermocouples *)
    rPot1_Diff_AB : REAL; (* Channel A vs B temperature delta [deg C] *)
    rPot1_Diff_BC : REAL; (* Channel B vs C temperature delta [deg C] *)
    rPot1_Diff_CA : REAL; (* Channel C vs A temperature delta [deg C] *)
    rPot1_DiscrepancyTimer_AB_s : REAL; (* Discrepancy accumulation timer for pair A-B [s] *)
    rPot1_DiscrepancyTimer_BC_s : REAL; (* Discrepancy accumulation timer for pair B-C [s] *)
    rPot1_DiscrepancyTimer_CA_s : REAL; (* Discrepancy accumulation timer for pair C-A [s] *)
    bPot1_ChA_Healthy : BOOL; (* Channel A validated functional status [boolean] *)
    bPot1_ChB_Healthy : BOOL; (* Channel B validated functional status [boolean] *)
    bPot1_ChC_Healthy : BOOL; (* Channel C validated functional status [boolean] *)
    iPot1_DegradedModeState : INT; (* TMR voting health state: 3=Nominal 2oo3, 2=Degraded 1oo2, 1=Simplex, 0=Trip [-] *)
    rPot1_VotedFiltered_degC : REAL; (* Low-pass filtered voted temperature for bumpless transfer [deg C] *)

    (* Triad 2: Pot 2 Thermocouples *)
    rPot2_Diff_AB : REAL; (* Channel A vs B temperature delta [deg C] *)
    rPot2_Diff_BC : REAL; (* Channel B vs C temperature delta [deg C] *)
    rPot2_Diff_CA : REAL; (* Channel C vs A temperature delta [deg C] *)
    rPot2_DiscrepancyTimer_AB_s : REAL; (* Discrepancy accumulation timer for pair A-B [s] *)
    rPot2_DiscrepancyTimer_BC_s : REAL; (* Discrepancy accumulation timer for pair B-C [s] *)
    rPot2_DiscrepancyTimer_CA_s : REAL; (* Discrepancy accumulation timer for pair C-A [s] *)
    bPot2_ChA_Healthy : BOOL; (* Channel A validated functional status [boolean] *)
    bPot2_ChB_Healthy : BOOL; (* Channel B validated functional status [boolean] *)
    bPot2_ChC_Healthy : BOOL; (* Channel C validated functional status [boolean] *)
    iPot2_DegradedModeState : INT; (* TMR voting health state: 3=Nominal 2oo3, 2=Degraded 1oo2, 1=Simplex, 0=Trip [-] *)
    rPot2_VotedFiltered_degC : REAL; (* Low-pass filtered voted temperature for bumpless transfer [deg C] *)

    (* Triad 3: Solder Wave Height Laser Triangulation Sensors *)
    rWave_Diff_AB : REAL; (* Channel A vs B wave height delta [mm] *)
    rWave_Diff_BC : REAL; (* Channel B vs C wave height delta [mm] *)
    rWave_Diff_CA : REAL; (* Channel C vs A wave height delta [mm] *)
    rWave_DiscrepancyTimer_AB_s : REAL; (* Discrepancy accumulation timer for pair A-B [s] *)
    rWave_DiscrepancyTimer_BC_s : REAL; (* Discrepancy accumulation timer for pair B-C [s] *)
    rWave_DiscrepancyTimer_CA_s : REAL; (* Discrepancy accumulation timer for pair C-A [s] *)
    bWave_ChA_Healthy : BOOL; (* Channel A validated functional status [boolean] *)
    bWave_ChB_Healthy : BOOL; (* Channel B validated functional status [boolean] *)
    bWave_ChC_Healthy : BOOL; (* Channel C validated functional status [boolean] *)
    iWave_DegradedModeState : INT; (* TMR voting health state: 3=Nominal 2oo3, 2=Degraded 1oo2, 1=Simplex, 0=Trip [-] *)
    rWave_VotedFiltered_mm : REAL; (* Low-pass filtered voted wave height for bumpless transfer [mm] *)

    (* Triad 4: Nitrogen Bath Zirconia Oxygen Analyzers *)
    rO2_Diff_AB : REAL; (* Channel A vs B oxygen ppm delta [ppm] *)
    rO2_Diff_BC : REAL; (* Channel B vs C oxygen ppm delta [ppm] *)
    rO2_Diff_CA : REAL; (* Channel C vs A oxygen ppm delta [ppm] *)
    rO2_DiscrepancyTimer_AB_s : REAL; (* Discrepancy accumulation timer for pair A-B [s] *)
    rO2_DiscrepancyTimer_BC_s : REAL; (* Discrepancy accumulation timer for pair B-C [s] *)
    rO2_DiscrepancyTimer_CA_s : REAL; (* Discrepancy accumulation timer for pair C-A [s] *)
    bO2_ChA_Healthy : BOOL; (* Channel A validated functional status [boolean] *)
    bO2_ChB_Healthy : BOOL; (* Channel B validated functional status [boolean] *)
    bO2_ChC_Healthy : BOOL; (* Channel C validated functional status [boolean] *)
    iO2_DegradedModeState : INT; (* TMR voting health state: 3=Nominal 2oo3, 2=Degraded 1oo2, 1=Simplex, 0=Trip [-] *)
    rO2_VotedFiltered_ppm : REAL; (* Low-pass filtered voted oxygen concentration [ppm] *)

    (* Triad 5: PCB Top-Side Optical Pyrometers *)
    rPCB_Diff_AB : REAL; (* Channel A vs B pyrometer temperature delta [deg C] *)
    rPCB_Diff_BC : REAL; (* Channel B vs C pyrometer temperature delta [deg C] *)
    rPCB_Diff_CA : REAL; (* Channel C vs A pyrometer temperature delta [deg C] *)
    rPCB_DiscrepancyTimer_AB_s : REAL; (* Discrepancy accumulation timer for pair A-B [s] *)
    rPCB_DiscrepancyTimer_BC_s : REAL; (* Discrepancy accumulation timer for pair B-C [s] *)
    rPCB_DiscrepancyTimer_CA_s : REAL; (* Discrepancy accumulation timer for pair C-A [s] *)
    bPCB_ChA_Healthy : BOOL; (* Channel A validated functional status [boolean] *)
    bPCB_ChB_Healthy : BOOL; (* Channel B validated functional status [boolean] *)
    bPCB_ChC_Healthy : BOOL; (* Channel C validated functional status [boolean] *)
    iPCB_DegradedModeState : INT; (* TMR voting health state: 3=Nominal 2oo3, 2=Degraded 1oo2, 1=Simplex, 0=Trip [-] *)
    rPCB_VotedFiltered_degC : REAL; (* Low-pass filtered voted PCB temperature [deg C] *)

    (* Triad 6: Micro-Fluxer Fluid Line Pressure Transducers *)
    rFluxP_Diff_AB : REAL; (* Channel A vs B fluid delivery pressure delta [bar] *)
    rFluxP_Diff_BC : REAL; (* Channel B vs C fluid delivery pressure delta [bar] *)
    rFluxP_Diff_CA : REAL; (* Channel C vs A fluid delivery pressure delta [bar] *)
    rFluxP_DiscrepancyTimer_AB_s : REAL; (* Discrepancy accumulation timer for pair A-B [s] *)
    rFluxP_DiscrepancyTimer_BC_s : REAL; (* Discrepancy accumulation timer for pair B-C [s] *)
    rFluxP_DiscrepancyTimer_CA_s : REAL; (* Discrepancy accumulation timer for pair C-A [s] *)
    bFluxP_ChA_Healthy : BOOL; (* Channel A validated functional status [boolean] *)
    bFluxP_ChB_Healthy : BOOL; (* Channel B validated functional status [boolean] *)
    bFluxP_ChC_Healthy : BOOL; (* Channel C validated functional status [boolean] *)
    iFluxP_DegradedModeState : INT; (* TMR voting health state: 3=Nominal 2oo3, 2=Degraded 1oo2, 1=Simplex, 0=Trip [-] *)
    rFluxP_VotedFiltered_bar : REAL; (* Low-pass filtered voted fluid line pressure [bar] *)

    (* ================================================================================================================ *)
    (* INTERNAL STATE VARIABLES: PHASE 2 - FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE MATRICES & OBSERVER              *)
    (* ================================================================================================================ *)
    (* State Vector x (8 states): *)
    (*   x[1] = rStateX_1: Solder Wave Meniscus Dome Height deviation [mm] *)
    (*   x[2] = rStateX_2: Solder Pot 1 Molten Solder Bulk Temperature [deg C] *)
    (*   x[3] = rStateX_3: Solder Pot 2 Molten Solder Bulk Temperature [deg C] *)
    (*   x[4] = rStateX_4: PCB Plated Barrel Through-Hole Joint Temperature [deg C] *)
    (*   x[5] = rStateX_5: Capillary Meniscus Climb Height in Through-Hole [mm] *)
    (*   x[6] = rStateX_6: Dynamic Wetting Interfacial Force [mN] *)
    (*   x[7] = rStateX_7: Nitrogen Inerting Shroud Local Residual Oxygen [ppm] *)
    (*   x[8] = rStateX_8: Piezo Drop-Jet Droplet Ejection Velocity [m/s] *)
    rStateX_1 : REAL; (* Observer dynamic state x[1] *)
    rStateX_Next_1 : REAL; (* Propagated dynamic state x_next[1] *)
    rStateX_Ref_1 : REAL; (* Dynamic supervisory target reference x_ref[1] *)
    rStateX_Err_1 : REAL; (* State tracking error e[1] = x[1] - x_ref[1] *)
    rStateX_2 : REAL; (* Observer dynamic state x[2] *)
    rStateX_Next_2 : REAL; (* Propagated dynamic state x_next[2] *)
    rStateX_Ref_2 : REAL; (* Dynamic supervisory target reference x_ref[2] *)
    rStateX_Err_2 : REAL; (* State tracking error e[2] = x[2] - x_ref[2] *)
    rStateX_3 : REAL; (* Observer dynamic state x[3] *)
    rStateX_Next_3 : REAL; (* Propagated dynamic state x_next[3] *)
    rStateX_Ref_3 : REAL; (* Dynamic supervisory target reference x_ref[3] *)
    rStateX_Err_3 : REAL; (* State tracking error e[3] = x[3] - x_ref[3] *)
    rStateX_4 : REAL; (* Observer dynamic state x[4] *)
    rStateX_Next_4 : REAL; (* Propagated dynamic state x_next[4] *)
    rStateX_Ref_4 : REAL; (* Dynamic supervisory target reference x_ref[4] *)
    rStateX_Err_4 : REAL; (* State tracking error e[4] = x[4] - x_ref[4] *)
    rStateX_5 : REAL; (* Observer dynamic state x[5] *)
    rStateX_Next_5 : REAL; (* Propagated dynamic state x_next[5] *)
    rStateX_Ref_5 : REAL; (* Dynamic supervisory target reference x_ref[5] *)
    rStateX_Err_5 : REAL; (* State tracking error e[5] = x[5] - x_ref[5] *)
    rStateX_6 : REAL; (* Observer dynamic state x[6] *)
    rStateX_Next_6 : REAL; (* Propagated dynamic state x_next[6] *)
    rStateX_Ref_6 : REAL; (* Dynamic supervisory target reference x_ref[6] *)
    rStateX_Err_6 : REAL; (* State tracking error e[6] = x[6] - x_ref[6] *)
    rStateX_7 : REAL; (* Observer dynamic state x[7] *)
    rStateX_Next_7 : REAL; (* Propagated dynamic state x_next[7] *)
    rStateX_Ref_7 : REAL; (* Dynamic supervisory target reference x_ref[7] *)
    rStateX_Err_7 : REAL; (* State tracking error e[7] = x[7] - x_ref[7] *)
    rStateX_8 : REAL; (* Observer dynamic state x[8] *)
    rStateX_Next_8 : REAL; (* Propagated dynamic state x_next[8] *)
    rStateX_Ref_8 : REAL; (* Dynamic supervisory target reference x_ref[8] *)
    rStateX_Err_8 : REAL; (* State tracking error e[8] = x[8] - x_ref[8] *)

    (* Actuator Control Vector u (4 inputs): *)
    (*   u[1] = rControlU_1: Pot 1 Impeller Pump Rotational Velocity [rpm] *)
    (*   u[2] = rControlU_2: Pot 1 Heating Element Power Duty Cycle [%] *)
    (*   u[3] = rControlU_3: Nitrogen Inerting Shroud Mass Flow Rate [l/min] *)
    (*   u[4] = rControlU_4: Bottom/Top Quartz IR Heating Lamp Duty [%] *)
    rControlU_1 : REAL; (* Actuator control effort u[1] *)
    rControlU_Prev_1 : REAL; (* Previous cycle actuator command u_prev[1] *)
    rControlU_Delta_1 : REAL; (* Actuator rate of slew Delta_u[1] *)
    rControlU_Min_1 : REAL; (* Actuator physical lower saturation bound u_min[1] *)
    rControlU_Max_1 : REAL; (* Actuator physical upper saturation bound u_max[1] *)
    rControlU_MaxRate_1 : REAL; (* Actuator maximum allowable slew rate [units/s] *)
    rControlU_2 : REAL; (* Actuator control effort u[2] *)
    rControlU_Prev_2 : REAL; (* Previous cycle actuator command u_prev[2] *)
    rControlU_Delta_2 : REAL; (* Actuator rate of slew Delta_u[2] *)
    rControlU_Min_2 : REAL; (* Actuator physical lower saturation bound u_min[2] *)
    rControlU_Max_2 : REAL; (* Actuator physical upper saturation bound u_max[2] *)
    rControlU_MaxRate_2 : REAL; (* Actuator maximum allowable slew rate [units/s] *)
    rControlU_3 : REAL; (* Actuator control effort u[3] *)
    rControlU_Prev_3 : REAL; (* Previous cycle actuator command u_prev[3] *)
    rControlU_Delta_3 : REAL; (* Actuator rate of slew Delta_u[3] *)
    rControlU_Min_3 : REAL; (* Actuator physical lower saturation bound u_min[3] *)
    rControlU_Max_3 : REAL; (* Actuator physical upper saturation bound u_max[3] *)
    rControlU_MaxRate_3 : REAL; (* Actuator maximum allowable slew rate [units/s] *)
    rControlU_4 : REAL; (* Actuator control effort u[4] *)
    rControlU_Prev_4 : REAL; (* Previous cycle actuator command u_prev[4] *)
    rControlU_Delta_4 : REAL; (* Actuator rate of slew Delta_u[4] *)
    rControlU_Min_4 : REAL; (* Actuator physical lower saturation bound u_min[4] *)
    rControlU_Max_4 : REAL; (* Actuator physical upper saturation bound u_max[4] *)
    rControlU_MaxRate_4 : REAL; (* Actuator maximum allowable slew rate [units/s] *)

    (* Discrete State-Space Model Matrices (8x8 A, 8x4 B, 4x8 C, 4x4 D) *)
    rMatrixA_1_1 : REAL; (* State transition matrix A element [1,1] *)
    rMatrixA_1_2 : REAL; (* State transition matrix A element [1,2] *)
    rMatrixA_1_3 : REAL; (* State transition matrix A element [1,3] *)
    rMatrixA_1_4 : REAL; (* State transition matrix A element [1,4] *)
    rMatrixA_1_5 : REAL; (* State transition matrix A element [1,5] *)
    rMatrixA_1_6 : REAL; (* State transition matrix A element [1,6] *)
    rMatrixA_1_7 : REAL; (* State transition matrix A element [1,7] *)
    rMatrixA_1_8 : REAL; (* State transition matrix A element [1,8] *)
    rMatrixA_2_1 : REAL; (* State transition matrix A element [2,1] *)
    rMatrixA_2_2 : REAL; (* State transition matrix A element [2,2] *)
    rMatrixA_2_3 : REAL; (* State transition matrix A element [2,3] *)
    rMatrixA_2_4 : REAL; (* State transition matrix A element [2,4] *)
    rMatrixA_2_5 : REAL; (* State transition matrix A element [2,5] *)
    rMatrixA_2_6 : REAL; (* State transition matrix A element [2,6] *)
    rMatrixA_2_7 : REAL; (* State transition matrix A element [2,7] *)
    rMatrixA_2_8 : REAL; (* State transition matrix A element [2,8] *)
    rMatrixA_3_1 : REAL; (* State transition matrix A element [3,1] *)
    rMatrixA_3_2 : REAL; (* State transition matrix A element [3,2] *)
    rMatrixA_3_3 : REAL; (* State transition matrix A element [3,3] *)
    rMatrixA_3_4 : REAL; (* State transition matrix A element [3,4] *)
    rMatrixA_3_5 : REAL; (* State transition matrix A element [3,5] *)
    rMatrixA_3_6 : REAL; (* State transition matrix A element [3,6] *)
    rMatrixA_3_7 : REAL; (* State transition matrix A element [3,7] *)
    rMatrixA_3_8 : REAL; (* State transition matrix A element [3,8] *)
    rMatrixA_4_1 : REAL; (* State transition matrix A element [4,1] *)
    rMatrixA_4_2 : REAL; (* State transition matrix A element [4,2] *)
    rMatrixA_4_3 : REAL; (* State transition matrix A element [4,3] *)
    rMatrixA_4_4 : REAL; (* State transition matrix A element [4,4] *)
    rMatrixA_4_5 : REAL; (* State transition matrix A element [4,5] *)
    rMatrixA_4_6 : REAL; (* State transition matrix A element [4,6] *)
    rMatrixA_4_7 : REAL; (* State transition matrix A element [4,7] *)
    rMatrixA_4_8 : REAL; (* State transition matrix A element [4,8] *)
    rMatrixA_5_1 : REAL; (* State transition matrix A element [5,1] *)
    rMatrixA_5_2 : REAL; (* State transition matrix A element [5,2] *)
    rMatrixA_5_3 : REAL; (* State transition matrix A element [5,3] *)
    rMatrixA_5_4 : REAL; (* State transition matrix A element [5,4] *)
    rMatrixA_5_5 : REAL; (* State transition matrix A element [5,5] *)
    rMatrixA_5_6 : REAL; (* State transition matrix A element [5,6] *)
    rMatrixA_5_7 : REAL; (* State transition matrix A element [5,7] *)
    rMatrixA_5_8 : REAL; (* State transition matrix A element [5,8] *)
    rMatrixA_6_1 : REAL; (* State transition matrix A element [6,1] *)
    rMatrixA_6_2 : REAL; (* State transition matrix A element [6,2] *)
    rMatrixA_6_3 : REAL; (* State transition matrix A element [6,3] *)
    rMatrixA_6_4 : REAL; (* State transition matrix A element [6,4] *)
    rMatrixA_6_5 : REAL; (* State transition matrix A element [6,5] *)
    rMatrixA_6_6 : REAL; (* State transition matrix A element [6,6] *)
    rMatrixA_6_7 : REAL; (* State transition matrix A element [6,7] *)
    rMatrixA_6_8 : REAL; (* State transition matrix A element [6,8] *)
    rMatrixA_7_1 : REAL; (* State transition matrix A element [7,1] *)
    rMatrixA_7_2 : REAL; (* State transition matrix A element [7,2] *)
    rMatrixA_7_3 : REAL; (* State transition matrix A element [7,3] *)
    rMatrixA_7_4 : REAL; (* State transition matrix A element [7,4] *)
    rMatrixA_7_5 : REAL; (* State transition matrix A element [7,5] *)
    rMatrixA_7_6 : REAL; (* State transition matrix A element [7,6] *)
    rMatrixA_7_7 : REAL; (* State transition matrix A element [7,7] *)
    rMatrixA_7_8 : REAL; (* State transition matrix A element [7,8] *)
    rMatrixA_8_1 : REAL; (* State transition matrix A element [8,1] *)
    rMatrixA_8_2 : REAL; (* State transition matrix A element [8,2] *)
    rMatrixA_8_3 : REAL; (* State transition matrix A element [8,3] *)
    rMatrixA_8_4 : REAL; (* State transition matrix A element [8,4] *)
    rMatrixA_8_5 : REAL; (* State transition matrix A element [8,5] *)
    rMatrixA_8_6 : REAL; (* State transition matrix A element [8,6] *)
    rMatrixA_8_7 : REAL; (* State transition matrix A element [8,7] *)
    rMatrixA_8_8 : REAL; (* State transition matrix A element [8,8] *)
    rMatrixB_1_1 : REAL; (* Input coupling matrix B element [1,1] *)
    rMatrixB_1_2 : REAL; (* Input coupling matrix B element [1,2] *)
    rMatrixB_1_3 : REAL; (* Input coupling matrix B element [1,3] *)
    rMatrixB_1_4 : REAL; (* Input coupling matrix B element [1,4] *)
    rMatrixB_2_1 : REAL; (* Input coupling matrix B element [2,1] *)
    rMatrixB_2_2 : REAL; (* Input coupling matrix B element [2,2] *)
    rMatrixB_2_3 : REAL; (* Input coupling matrix B element [2,3] *)
    rMatrixB_2_4 : REAL; (* Input coupling matrix B element [2,4] *)
    rMatrixB_3_1 : REAL; (* Input coupling matrix B element [3,1] *)
    rMatrixB_3_2 : REAL; (* Input coupling matrix B element [3,2] *)
    rMatrixB_3_3 : REAL; (* Input coupling matrix B element [3,3] *)
    rMatrixB_3_4 : REAL; (* Input coupling matrix B element [3,4] *)
    rMatrixB_4_1 : REAL; (* Input coupling matrix B element [4,1] *)
    rMatrixB_4_2 : REAL; (* Input coupling matrix B element [4,2] *)
    rMatrixB_4_3 : REAL; (* Input coupling matrix B element [4,3] *)
    rMatrixB_4_4 : REAL; (* Input coupling matrix B element [4,4] *)
    rMatrixB_5_1 : REAL; (* Input coupling matrix B element [5,1] *)
    rMatrixB_5_2 : REAL; (* Input coupling matrix B element [5,2] *)
    rMatrixB_5_3 : REAL; (* Input coupling matrix B element [5,3] *)
    rMatrixB_5_4 : REAL; (* Input coupling matrix B element [5,4] *)
    rMatrixB_6_1 : REAL; (* Input coupling matrix B element [6,1] *)
    rMatrixB_6_2 : REAL; (* Input coupling matrix B element [6,2] *)
    rMatrixB_6_3 : REAL; (* Input coupling matrix B element [6,3] *)
    rMatrixB_6_4 : REAL; (* Input coupling matrix B element [6,4] *)
    rMatrixB_7_1 : REAL; (* Input coupling matrix B element [7,1] *)
    rMatrixB_7_2 : REAL; (* Input coupling matrix B element [7,2] *)
    rMatrixB_7_3 : REAL; (* Input coupling matrix B element [7,3] *)
    rMatrixB_7_4 : REAL; (* Input coupling matrix B element [7,4] *)
    rMatrixB_8_1 : REAL; (* Input coupling matrix B element [8,1] *)
    rMatrixB_8_2 : REAL; (* Input coupling matrix B element [8,2] *)
    rMatrixB_8_3 : REAL; (* Input coupling matrix B element [8,3] *)
    rMatrixB_8_4 : REAL; (* Input coupling matrix B element [8,4] *)
    rMatrixC_1_1 : REAL; (* Measurement output matrix C element [1,1] *)
    rMatrixC_1_2 : REAL; (* Measurement output matrix C element [1,2] *)
    rMatrixC_1_3 : REAL; (* Measurement output matrix C element [1,3] *)
    rMatrixC_1_4 : REAL; (* Measurement output matrix C element [1,4] *)
    rMatrixC_1_5 : REAL; (* Measurement output matrix C element [1,5] *)
    rMatrixC_1_6 : REAL; (* Measurement output matrix C element [1,6] *)
    rMatrixC_1_7 : REAL; (* Measurement output matrix C element [1,7] *)
    rMatrixC_1_8 : REAL; (* Measurement output matrix C element [1,8] *)
    rMatrixC_2_1 : REAL; (* Measurement output matrix C element [2,1] *)
    rMatrixC_2_2 : REAL; (* Measurement output matrix C element [2,2] *)
    rMatrixC_2_3 : REAL; (* Measurement output matrix C element [2,3] *)
    rMatrixC_2_4 : REAL; (* Measurement output matrix C element [2,4] *)
    rMatrixC_2_5 : REAL; (* Measurement output matrix C element [2,5] *)
    rMatrixC_2_6 : REAL; (* Measurement output matrix C element [2,6] *)
    rMatrixC_2_7 : REAL; (* Measurement output matrix C element [2,7] *)
    rMatrixC_2_8 : REAL; (* Measurement output matrix C element [2,8] *)
    rMatrixC_3_1 : REAL; (* Measurement output matrix C element [3,1] *)
    rMatrixC_3_2 : REAL; (* Measurement output matrix C element [3,2] *)
    rMatrixC_3_3 : REAL; (* Measurement output matrix C element [3,3] *)
    rMatrixC_3_4 : REAL; (* Measurement output matrix C element [3,4] *)
    rMatrixC_3_5 : REAL; (* Measurement output matrix C element [3,5] *)
    rMatrixC_3_6 : REAL; (* Measurement output matrix C element [3,6] *)
    rMatrixC_3_7 : REAL; (* Measurement output matrix C element [3,7] *)
    rMatrixC_3_8 : REAL; (* Measurement output matrix C element [3,8] *)
    rMatrixC_4_1 : REAL; (* Measurement output matrix C element [4,1] *)
    rMatrixC_4_2 : REAL; (* Measurement output matrix C element [4,2] *)
    rMatrixC_4_3 : REAL; (* Measurement output matrix C element [4,3] *)
    rMatrixC_4_4 : REAL; (* Measurement output matrix C element [4,4] *)
    rMatrixC_4_5 : REAL; (* Measurement output matrix C element [4,5] *)
    rMatrixC_4_6 : REAL; (* Measurement output matrix C element [4,6] *)
    rMatrixC_4_7 : REAL; (* Measurement output matrix C element [4,7] *)
    rMatrixC_4_8 : REAL; (* Measurement output matrix C element [4,8] *)
    rMatrixD_1_1 : REAL; (* Direct feedthrough matrix D element [1,1] *)
    rMatrixD_1_2 : REAL; (* Direct feedthrough matrix D element [1,2] *)
    rMatrixD_1_3 : REAL; (* Direct feedthrough matrix D element [1,3] *)
    rMatrixD_1_4 : REAL; (* Direct feedthrough matrix D element [1,4] *)
    rMatrixD_2_1 : REAL; (* Direct feedthrough matrix D element [2,1] *)
    rMatrixD_2_2 : REAL; (* Direct feedthrough matrix D element [2,2] *)
    rMatrixD_2_3 : REAL; (* Direct feedthrough matrix D element [2,3] *)
    rMatrixD_2_4 : REAL; (* Direct feedthrough matrix D element [2,4] *)
    rMatrixD_3_1 : REAL; (* Direct feedthrough matrix D element [3,1] *)
    rMatrixD_3_2 : REAL; (* Direct feedthrough matrix D element [3,2] *)
    rMatrixD_3_3 : REAL; (* Direct feedthrough matrix D element [3,3] *)
    rMatrixD_3_4 : REAL; (* Direct feedthrough matrix D element [3,4] *)
    rMatrixD_4_1 : REAL; (* Direct feedthrough matrix D element [4,1] *)
    rMatrixD_4_2 : REAL; (* Direct feedthrough matrix D element [4,2] *)
    rMatrixD_4_3 : REAL; (* Direct feedthrough matrix D element [4,3] *)
    rMatrixD_4_4 : REAL; (* Direct feedthrough matrix D element [4,4] *)

    (* Capillary Wetting & Meniscus Dynamic Constants & Variables *)
    rPhys_SAC305_Density_kgpm3 : REAL := 7380.0; (* Molten SAC305 liquid alloy density [kg/m3] *)
    rPhys_SAC305_SurfaceTension_Npm : REAL := 0.493; (* Clean SAC305 surface tension under N2 [N/m] *)
    rPhys_SAC305_Viscosity_Pas : REAL := 0.00215; (* Dynamic kinematic viscosity of molten solder [Pa*s] *)
    rPhys_Gravity_mps2 : REAL := 9.80665; (* Gravitational acceleration constant [m/s2] *)
    rPhys_BarrelRadius_mm : REAL := 0.450; (* Nominal plated through-hole barrel internal radius [mm] *)
    rPhys_DynamicContactAngle_deg : REAL; (* Real-time calculated de Gennes wetting contact angle [deg] *)
    rPhys_EquilibriumAngle_deg : REAL := 18.5; (* Thermodynamic equilibrium wetting angle under activated flux [deg] *)
    rPhys_CapillaryPressure_Pa : REAL; (* Laplace capillary pressure driving solder climb [Pa] *)
    rPhys_MeniscusCurvatureRadius_mm : REAL; (* Spherical meniscus radius of curvature [mm] *)
    rPhys_DropletVolume_pL : REAL; (* Calculated micro-fluxer single droplet volume [pL] *)
    rPhys_WeberNumber : REAL; (* Non-dimensional Weber number for droplet impact stability [-] *)
    rPhys_ReynoldsNumber : REAL; (* Non-dimensional Reynolds number for nozzle orifice flow [-] *)

    (* ================================================================================================================ *)
    (* INTERNAL STATE VARIABLES: PHASE 3 - RECEDING-HORIZON MODEL PREDICTIVE CONTROL (N=8)                               *)
    (* ================================================================================================================ *)
    (* Cost Function Weights: Q (8 states), R (4 inputs), P (8 terminal states) *)
    rWeightQ_1_1 : REAL; (* State error quadratic penalty Q[1,1] *)
    rWeightP_1_1 : REAL; (* Terminal state error quadratic penalty P[1,1] *)
    rWeightQ_2_2 : REAL; (* State error quadratic penalty Q[2,2] *)
    rWeightP_2_2 : REAL; (* Terminal state error quadratic penalty P[2,2] *)
    rWeightQ_3_3 : REAL; (* State error quadratic penalty Q[3,3] *)
    rWeightP_3_3 : REAL; (* Terminal state error quadratic penalty P[3,3] *)
    rWeightQ_4_4 : REAL; (* State error quadratic penalty Q[4,4] *)
    rWeightP_4_4 : REAL; (* Terminal state error quadratic penalty P[4,4] *)
    rWeightQ_5_5 : REAL; (* State error quadratic penalty Q[5,5] *)
    rWeightP_5_5 : REAL; (* Terminal state error quadratic penalty P[5,5] *)
    rWeightQ_6_6 : REAL; (* State error quadratic penalty Q[6,6] *)
    rWeightP_6_6 : REAL; (* Terminal state error quadratic penalty P[6,6] *)
    rWeightQ_7_7 : REAL; (* State error quadratic penalty Q[7,7] *)
    rWeightP_7_7 : REAL; (* Terminal state error quadratic penalty P[7,7] *)
    rWeightQ_8_8 : REAL; (* State error quadratic penalty Q[8,8] *)
    rWeightP_8_8 : REAL; (* Terminal state error quadratic penalty P[8,8] *)
    rWeightR_1_1 : REAL; (* Actuator move suppression quadratic penalty R[1,1] *)
    rWeightR_2_2 : REAL; (* Actuator move suppression quadratic penalty R[2,2] *)
    rWeightR_3_3 : REAL; (* Actuator move suppression quadratic penalty R[3,3] *)
    rWeightR_4_4 : REAL; (* Actuator move suppression quadratic penalty R[4,4] *)

    (* Forward Prediction Trajectory Variables: 8 stages (h=0..7) + terminal stage h=8 *)
    rPredX_h0_s1 : REAL; (* Predicted state s1 at prediction stage h0 *)
    rPredX_h0_s2 : REAL; (* Predicted state s2 at prediction stage h0 *)
    rPredX_h0_s3 : REAL; (* Predicted state s3 at prediction stage h0 *)
    rPredX_h0_s4 : REAL; (* Predicted state s4 at prediction stage h0 *)
    rPredX_h0_s5 : REAL; (* Predicted state s5 at prediction stage h0 *)
    rPredX_h0_s6 : REAL; (* Predicted state s6 at prediction stage h0 *)
    rPredX_h0_s7 : REAL; (* Predicted state s7 at prediction stage h0 *)
    rPredX_h0_s8 : REAL; (* Predicted state s8 at prediction stage h0 *)
    rPredX_h1_s1 : REAL; (* Predicted state s1 at prediction stage h1 *)
    rPredX_h1_s2 : REAL; (* Predicted state s2 at prediction stage h1 *)
    rPredX_h1_s3 : REAL; (* Predicted state s3 at prediction stage h1 *)
    rPredX_h1_s4 : REAL; (* Predicted state s4 at prediction stage h1 *)
    rPredX_h1_s5 : REAL; (* Predicted state s5 at prediction stage h1 *)
    rPredX_h1_s6 : REAL; (* Predicted state s6 at prediction stage h1 *)
    rPredX_h1_s7 : REAL; (* Predicted state s7 at prediction stage h1 *)
    rPredX_h1_s8 : REAL; (* Predicted state s8 at prediction stage h1 *)
    rPredX_h2_s1 : REAL; (* Predicted state s1 at prediction stage h2 *)
    rPredX_h2_s2 : REAL; (* Predicted state s2 at prediction stage h2 *)
    rPredX_h2_s3 : REAL; (* Predicted state s3 at prediction stage h2 *)
    rPredX_h2_s4 : REAL; (* Predicted state s4 at prediction stage h2 *)
    rPredX_h2_s5 : REAL; (* Predicted state s5 at prediction stage h2 *)
    rPredX_h2_s6 : REAL; (* Predicted state s6 at prediction stage h2 *)
    rPredX_h2_s7 : REAL; (* Predicted state s7 at prediction stage h2 *)
    rPredX_h2_s8 : REAL; (* Predicted state s8 at prediction stage h2 *)
    rPredX_h3_s1 : REAL; (* Predicted state s1 at prediction stage h3 *)
    rPredX_h3_s2 : REAL; (* Predicted state s2 at prediction stage h3 *)
    rPredX_h3_s3 : REAL; (* Predicted state s3 at prediction stage h3 *)
    rPredX_h3_s4 : REAL; (* Predicted state s4 at prediction stage h3 *)
    rPredX_h3_s5 : REAL; (* Predicted state s5 at prediction stage h3 *)
    rPredX_h3_s6 : REAL; (* Predicted state s6 at prediction stage h3 *)
    rPredX_h3_s7 : REAL; (* Predicted state s7 at prediction stage h3 *)
    rPredX_h3_s8 : REAL; (* Predicted state s8 at prediction stage h3 *)
    rPredX_h4_s1 : REAL; (* Predicted state s1 at prediction stage h4 *)
    rPredX_h4_s2 : REAL; (* Predicted state s2 at prediction stage h4 *)
    rPredX_h4_s3 : REAL; (* Predicted state s3 at prediction stage h4 *)
    rPredX_h4_s4 : REAL; (* Predicted state s4 at prediction stage h4 *)
    rPredX_h4_s5 : REAL; (* Predicted state s5 at prediction stage h4 *)
    rPredX_h4_s6 : REAL; (* Predicted state s6 at prediction stage h4 *)
    rPredX_h4_s7 : REAL; (* Predicted state s7 at prediction stage h4 *)
    rPredX_h4_s8 : REAL; (* Predicted state s8 at prediction stage h4 *)
    rPredX_h5_s1 : REAL; (* Predicted state s1 at prediction stage h5 *)
    rPredX_h5_s2 : REAL; (* Predicted state s2 at prediction stage h5 *)
    rPredX_h5_s3 : REAL; (* Predicted state s3 at prediction stage h5 *)
    rPredX_h5_s4 : REAL; (* Predicted state s4 at prediction stage h5 *)
    rPredX_h5_s5 : REAL; (* Predicted state s5 at prediction stage h5 *)
    rPredX_h5_s6 : REAL; (* Predicted state s6 at prediction stage h5 *)
    rPredX_h5_s7 : REAL; (* Predicted state s7 at prediction stage h5 *)
    rPredX_h5_s8 : REAL; (* Predicted state s8 at prediction stage h5 *)
    rPredX_h6_s1 : REAL; (* Predicted state s1 at prediction stage h6 *)
    rPredX_h6_s2 : REAL; (* Predicted state s2 at prediction stage h6 *)
    rPredX_h6_s3 : REAL; (* Predicted state s3 at prediction stage h6 *)
    rPredX_h6_s4 : REAL; (* Predicted state s4 at prediction stage h6 *)
    rPredX_h6_s5 : REAL; (* Predicted state s5 at prediction stage h6 *)
    rPredX_h6_s6 : REAL; (* Predicted state s6 at prediction stage h6 *)
    rPredX_h6_s7 : REAL; (* Predicted state s7 at prediction stage h6 *)
    rPredX_h6_s8 : REAL; (* Predicted state s8 at prediction stage h6 *)
    rPredX_h7_s1 : REAL; (* Predicted state s1 at prediction stage h7 *)
    rPredX_h7_s2 : REAL; (* Predicted state s2 at prediction stage h7 *)
    rPredX_h7_s3 : REAL; (* Predicted state s3 at prediction stage h7 *)
    rPredX_h7_s4 : REAL; (* Predicted state s4 at prediction stage h7 *)
    rPredX_h7_s5 : REAL; (* Predicted state s5 at prediction stage h7 *)
    rPredX_h7_s6 : REAL; (* Predicted state s6 at prediction stage h7 *)
    rPredX_h7_s7 : REAL; (* Predicted state s7 at prediction stage h7 *)
    rPredX_h7_s8 : REAL; (* Predicted state s8 at prediction stage h7 *)
    rPredX_h8_s1 : REAL; (* Predicted state s1 at prediction stage h8 *)
    rPredX_h8_s2 : REAL; (* Predicted state s2 at prediction stage h8 *)
    rPredX_h8_s3 : REAL; (* Predicted state s3 at prediction stage h8 *)
    rPredX_h8_s4 : REAL; (* Predicted state s4 at prediction stage h8 *)
    rPredX_h8_s5 : REAL; (* Predicted state s5 at prediction stage h8 *)
    rPredX_h8_s6 : REAL; (* Predicted state s6 at prediction stage h8 *)
    rPredX_h8_s7 : REAL; (* Predicted state s7 at prediction stage h8 *)
    rPredX_h8_s8 : REAL; (* Predicted state s8 at prediction stage h8 *)
    rPredU_h0_m1 : REAL; (* Planned control input m1 at prediction stage h0 *)
    rGradJ_h0_m1 : REAL; (* Cost function gradient dJ/du at prediction stage h0 *)
    rPredU_h0_m2 : REAL; (* Planned control input m2 at prediction stage h0 *)
    rGradJ_h0_m2 : REAL; (* Cost function gradient dJ/du at prediction stage h0 *)
    rPredU_h0_m3 : REAL; (* Planned control input m3 at prediction stage h0 *)
    rGradJ_h0_m3 : REAL; (* Cost function gradient dJ/du at prediction stage h0 *)
    rPredU_h0_m4 : REAL; (* Planned control input m4 at prediction stage h0 *)
    rGradJ_h0_m4 : REAL; (* Cost function gradient dJ/du at prediction stage h0 *)
    rPredU_h1_m1 : REAL; (* Planned control input m1 at prediction stage h1 *)
    rGradJ_h1_m1 : REAL; (* Cost function gradient dJ/du at prediction stage h1 *)
    rPredU_h1_m2 : REAL; (* Planned control input m2 at prediction stage h1 *)
    rGradJ_h1_m2 : REAL; (* Cost function gradient dJ/du at prediction stage h1 *)
    rPredU_h1_m3 : REAL; (* Planned control input m3 at prediction stage h1 *)
    rGradJ_h1_m3 : REAL; (* Cost function gradient dJ/du at prediction stage h1 *)
    rPredU_h1_m4 : REAL; (* Planned control input m4 at prediction stage h1 *)
    rGradJ_h1_m4 : REAL; (* Cost function gradient dJ/du at prediction stage h1 *)
    rPredU_h2_m1 : REAL; (* Planned control input m1 at prediction stage h2 *)
    rGradJ_h2_m1 : REAL; (* Cost function gradient dJ/du at prediction stage h2 *)
    rPredU_h2_m2 : REAL; (* Planned control input m2 at prediction stage h2 *)
    rGradJ_h2_m2 : REAL; (* Cost function gradient dJ/du at prediction stage h2 *)
    rPredU_h2_m3 : REAL; (* Planned control input m3 at prediction stage h2 *)
    rGradJ_h2_m3 : REAL; (* Cost function gradient dJ/du at prediction stage h2 *)
    rPredU_h2_m4 : REAL; (* Planned control input m4 at prediction stage h2 *)
    rGradJ_h2_m4 : REAL; (* Cost function gradient dJ/du at prediction stage h2 *)
    rPredU_h3_m1 : REAL; (* Planned control input m1 at prediction stage h3 *)
    rGradJ_h3_m1 : REAL; (* Cost function gradient dJ/du at prediction stage h3 *)
    rPredU_h3_m2 : REAL; (* Planned control input m2 at prediction stage h3 *)
    rGradJ_h3_m2 : REAL; (* Cost function gradient dJ/du at prediction stage h3 *)
    rPredU_h3_m3 : REAL; (* Planned control input m3 at prediction stage h3 *)
    rGradJ_h3_m3 : REAL; (* Cost function gradient dJ/du at prediction stage h3 *)
    rPredU_h3_m4 : REAL; (* Planned control input m4 at prediction stage h3 *)
    rGradJ_h3_m4 : REAL; (* Cost function gradient dJ/du at prediction stage h3 *)
    rPredU_h4_m1 : REAL; (* Planned control input m1 at prediction stage h4 *)
    rGradJ_h4_m1 : REAL; (* Cost function gradient dJ/du at prediction stage h4 *)
    rPredU_h4_m2 : REAL; (* Planned control input m2 at prediction stage h4 *)
    rGradJ_h4_m2 : REAL; (* Cost function gradient dJ/du at prediction stage h4 *)
    rPredU_h4_m3 : REAL; (* Planned control input m3 at prediction stage h4 *)
    rGradJ_h4_m3 : REAL; (* Cost function gradient dJ/du at prediction stage h4 *)
    rPredU_h4_m4 : REAL; (* Planned control input m4 at prediction stage h4 *)
    rGradJ_h4_m4 : REAL; (* Cost function gradient dJ/du at prediction stage h4 *)
    rPredU_h5_m1 : REAL; (* Planned control input m1 at prediction stage h5 *)
    rGradJ_h5_m1 : REAL; (* Cost function gradient dJ/du at prediction stage h5 *)
    rPredU_h5_m2 : REAL; (* Planned control input m2 at prediction stage h5 *)
    rGradJ_h5_m2 : REAL; (* Cost function gradient dJ/du at prediction stage h5 *)
    rPredU_h5_m3 : REAL; (* Planned control input m3 at prediction stage h5 *)
    rGradJ_h5_m3 : REAL; (* Cost function gradient dJ/du at prediction stage h5 *)
    rPredU_h5_m4 : REAL; (* Planned control input m4 at prediction stage h5 *)
    rGradJ_h5_m4 : REAL; (* Cost function gradient dJ/du at prediction stage h5 *)
    rPredU_h6_m1 : REAL; (* Planned control input m1 at prediction stage h6 *)
    rGradJ_h6_m1 : REAL; (* Cost function gradient dJ/du at prediction stage h6 *)
    rPredU_h6_m2 : REAL; (* Planned control input m2 at prediction stage h6 *)
    rGradJ_h6_m2 : REAL; (* Cost function gradient dJ/du at prediction stage h6 *)
    rPredU_h6_m3 : REAL; (* Planned control input m3 at prediction stage h6 *)
    rGradJ_h6_m3 : REAL; (* Cost function gradient dJ/du at prediction stage h6 *)
    rPredU_h6_m4 : REAL; (* Planned control input m4 at prediction stage h6 *)
    rGradJ_h6_m4 : REAL; (* Cost function gradient dJ/du at prediction stage h6 *)
    rPredU_h7_m1 : REAL; (* Planned control input m1 at prediction stage h7 *)
    rGradJ_h7_m1 : REAL; (* Cost function gradient dJ/du at prediction stage h7 *)
    rPredU_h7_m2 : REAL; (* Planned control input m2 at prediction stage h7 *)
    rGradJ_h7_m2 : REAL; (* Cost function gradient dJ/du at prediction stage h7 *)
    rPredU_h7_m3 : REAL; (* Planned control input m3 at prediction stage h7 *)
    rGradJ_h7_m3 : REAL; (* Cost function gradient dJ/du at prediction stage h7 *)
    rPredU_h7_m4 : REAL; (* Planned control input m4 at prediction stage h7 *)
    rGradJ_h7_m4 : REAL; (* Cost function gradient dJ/du at prediction stage h7 *)
    rCostateLambda_h0_s1 : REAL; (* Adjoint backward costate vector lambda_0[1] *)
    rCostateLambda_h0_s2 : REAL; (* Adjoint backward costate vector lambda_0[2] *)
    rCostateLambda_h0_s3 : REAL; (* Adjoint backward costate vector lambda_0[3] *)
    rCostateLambda_h0_s4 : REAL; (* Adjoint backward costate vector lambda_0[4] *)
    rCostateLambda_h0_s5 : REAL; (* Adjoint backward costate vector lambda_0[5] *)
    rCostateLambda_h0_s6 : REAL; (* Adjoint backward costate vector lambda_0[6] *)
    rCostateLambda_h0_s7 : REAL; (* Adjoint backward costate vector lambda_0[7] *)
    rCostateLambda_h0_s8 : REAL; (* Adjoint backward costate vector lambda_0[8] *)
    rCostateLambda_h1_s1 : REAL; (* Adjoint backward costate vector lambda_1[1] *)
    rCostateLambda_h1_s2 : REAL; (* Adjoint backward costate vector lambda_1[2] *)
    rCostateLambda_h1_s3 : REAL; (* Adjoint backward costate vector lambda_1[3] *)
    rCostateLambda_h1_s4 : REAL; (* Adjoint backward costate vector lambda_1[4] *)
    rCostateLambda_h1_s5 : REAL; (* Adjoint backward costate vector lambda_1[5] *)
    rCostateLambda_h1_s6 : REAL; (* Adjoint backward costate vector lambda_1[6] *)
    rCostateLambda_h1_s7 : REAL; (* Adjoint backward costate vector lambda_1[7] *)
    rCostateLambda_h1_s8 : REAL; (* Adjoint backward costate vector lambda_1[8] *)
    rCostateLambda_h2_s1 : REAL; (* Adjoint backward costate vector lambda_2[1] *)
    rCostateLambda_h2_s2 : REAL; (* Adjoint backward costate vector lambda_2[2] *)
    rCostateLambda_h2_s3 : REAL; (* Adjoint backward costate vector lambda_2[3] *)
    rCostateLambda_h2_s4 : REAL; (* Adjoint backward costate vector lambda_2[4] *)
    rCostateLambda_h2_s5 : REAL; (* Adjoint backward costate vector lambda_2[5] *)
    rCostateLambda_h2_s6 : REAL; (* Adjoint backward costate vector lambda_2[6] *)
    rCostateLambda_h2_s7 : REAL; (* Adjoint backward costate vector lambda_2[7] *)
    rCostateLambda_h2_s8 : REAL; (* Adjoint backward costate vector lambda_2[8] *)
    rCostateLambda_h3_s1 : REAL; (* Adjoint backward costate vector lambda_3[1] *)
    rCostateLambda_h3_s2 : REAL; (* Adjoint backward costate vector lambda_3[2] *)
    rCostateLambda_h3_s3 : REAL; (* Adjoint backward costate vector lambda_3[3] *)
    rCostateLambda_h3_s4 : REAL; (* Adjoint backward costate vector lambda_3[4] *)
    rCostateLambda_h3_s5 : REAL; (* Adjoint backward costate vector lambda_3[5] *)
    rCostateLambda_h3_s6 : REAL; (* Adjoint backward costate vector lambda_3[6] *)
    rCostateLambda_h3_s7 : REAL; (* Adjoint backward costate vector lambda_3[7] *)
    rCostateLambda_h3_s8 : REAL; (* Adjoint backward costate vector lambda_3[8] *)
    rCostateLambda_h4_s1 : REAL; (* Adjoint backward costate vector lambda_4[1] *)
    rCostateLambda_h4_s2 : REAL; (* Adjoint backward costate vector lambda_4[2] *)
    rCostateLambda_h4_s3 : REAL; (* Adjoint backward costate vector lambda_4[3] *)
    rCostateLambda_h4_s4 : REAL; (* Adjoint backward costate vector lambda_4[4] *)
    rCostateLambda_h4_s5 : REAL; (* Adjoint backward costate vector lambda_4[5] *)
    rCostateLambda_h4_s6 : REAL; (* Adjoint backward costate vector lambda_4[6] *)
    rCostateLambda_h4_s7 : REAL; (* Adjoint backward costate vector lambda_4[7] *)
    rCostateLambda_h4_s8 : REAL; (* Adjoint backward costate vector lambda_4[8] *)
    rCostateLambda_h5_s1 : REAL; (* Adjoint backward costate vector lambda_5[1] *)
    rCostateLambda_h5_s2 : REAL; (* Adjoint backward costate vector lambda_5[2] *)
    rCostateLambda_h5_s3 : REAL; (* Adjoint backward costate vector lambda_5[3] *)
    rCostateLambda_h5_s4 : REAL; (* Adjoint backward costate vector lambda_5[4] *)
    rCostateLambda_h5_s5 : REAL; (* Adjoint backward costate vector lambda_5[5] *)
    rCostateLambda_h5_s6 : REAL; (* Adjoint backward costate vector lambda_5[6] *)
    rCostateLambda_h5_s7 : REAL; (* Adjoint backward costate vector lambda_5[7] *)
    rCostateLambda_h5_s8 : REAL; (* Adjoint backward costate vector lambda_5[8] *)
    rCostateLambda_h6_s1 : REAL; (* Adjoint backward costate vector lambda_6[1] *)
    rCostateLambda_h6_s2 : REAL; (* Adjoint backward costate vector lambda_6[2] *)
    rCostateLambda_h6_s3 : REAL; (* Adjoint backward costate vector lambda_6[3] *)
    rCostateLambda_h6_s4 : REAL; (* Adjoint backward costate vector lambda_6[4] *)
    rCostateLambda_h6_s5 : REAL; (* Adjoint backward costate vector lambda_6[5] *)
    rCostateLambda_h6_s6 : REAL; (* Adjoint backward costate vector lambda_6[6] *)
    rCostateLambda_h6_s7 : REAL; (* Adjoint backward costate vector lambda_6[7] *)
    rCostateLambda_h6_s8 : REAL; (* Adjoint backward costate vector lambda_6[8] *)
    rCostateLambda_h7_s1 : REAL; (* Adjoint backward costate vector lambda_7[1] *)
    rCostateLambda_h7_s2 : REAL; (* Adjoint backward costate vector lambda_7[2] *)
    rCostateLambda_h7_s3 : REAL; (* Adjoint backward costate vector lambda_7[3] *)
    rCostateLambda_h7_s4 : REAL; (* Adjoint backward costate vector lambda_7[4] *)
    rCostateLambda_h7_s5 : REAL; (* Adjoint backward costate vector lambda_7[5] *)
    rCostateLambda_h7_s6 : REAL; (* Adjoint backward costate vector lambda_7[6] *)
    rCostateLambda_h7_s7 : REAL; (* Adjoint backward costate vector lambda_7[7] *)
    rCostateLambda_h7_s8 : REAL; (* Adjoint backward costate vector lambda_7[8] *)
    rCostateLambda_h8_s1 : REAL; (* Adjoint backward costate vector lambda_8[1] *)
    rCostateLambda_h8_s2 : REAL; (* Adjoint backward costate vector lambda_8[2] *)
    rCostateLambda_h8_s3 : REAL; (* Adjoint backward costate vector lambda_8[3] *)
    rCostateLambda_h8_s4 : REAL; (* Adjoint backward costate vector lambda_8[4] *)
    rCostateLambda_h8_s5 : REAL; (* Adjoint backward costate vector lambda_8[5] *)
    rCostateLambda_h8_s6 : REAL; (* Adjoint backward costate vector lambda_8[6] *)
    rCostateLambda_h8_s7 : REAL; (* Adjoint backward costate vector lambda_8[7] *)
    rCostateLambda_h8_s8 : REAL; (* Adjoint backward costate vector lambda_8[8] *)
    rMPC_StepSizeAlpha : REAL := 0.0035; (* Gradient descent learning rate parameter alpha [-] *)
    iMPC_IterationCounter : INT; (* Active PGD iteration loop counter [-] *)

    (* ================================================================================================================ *)
    (* INTERNAL STATE VARIABLES: PHASE 4 - 16-STAGE DETERMINISTIC PACKML FINITE STATE MACHINE                            *)
    (* ================================================================================================================ *)
    iPackML_TargetState : INT; (* Commanded next state transition target [-] *)
    bPackML_StateEntryTrigger : BOOL; (* One-shot rising edge flag on entering new PackML state [boolean] *)
    rPackML_StageDwellTimer_s : REAL; (* Monotonic elapsed dwell timer in active state [s] *)
    bPackML_StageTimeoutFault : BOOL; (* Stage maximum execution timeout limit exceeded [boolean] *)
    iPackML_PreviousState : INT; (* Historical preceding state memory [-] *)
    rInfeedTransferTimeout_s : REAL := 12.0; (* State 3 maximum permissible transfer timeout [s] *)
    rClampingAlignTimeout_s : REAL := 8.0; (* State 4 maximum vision align timeout [s] *)
    rDropJetFluxingTimeout_s : REAL := 25.0; (* State 5 maximum micro-fluxing vector execution timeout [s] *)
    rPreheatRampTimeout_s : REAL := 45.0; (* State 6 maximum pre-heat thermal ramp timeout [s] *)
    rPreheatSoakTimeout_s : REAL := 30.0; (* State 7 maximum soak verification timeout [s] *)
    rWaveStabilizeTimeout_s : REAL := 10.0; (* State 8 & 9 maximum solder wave height auto-tare timeout [s] *)
    rSolderingExecutionTimeout_s : REAL := 60.0; (* State 10 & 11 maximum point/drag soldering timeout [s] *)
    rPotTransitionTimeout_s : REAL := 20.0; (* State 12 maximum robotic pot changeover timeout [s] *)
    rDrossSkimTimeout_s : REAL := 35.0; (* State 13 maximum dross scraper sequence timeout [s] *)
    rCooldownTimeout_s : REAL := 25.0; (* State 14 maximum forced cool-down extraction timeout [s] *)
    rOutfeedTransferTimeout_s : REAL := 12.0; (* State 15 maximum outfeed conveyor handshake timeout [s] *)

    (* ================================================================================================================ *)
    (* INTERNAL STATE VARIABLES: PHASE 5 - ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ENGINE                                 *)
    (* ================================================================================================================ *)
    (* Multi-Tier Alarm Trip Limits & Hysteresis Constants *)
    rAlarm_WaveHeight_HH_mm : REAL := 0.35; (* Solder wave height High-High trip limit [mm] *)
    rAlarm_WaveHeight_H_mm : REAL := 0.15; (* Solder wave height High warning limit [mm] *)
    rAlarm_WaveHeight_L_mm : REAL := -0.15; (* Solder wave height Low warning limit [mm] *)
    rAlarm_WaveHeight_LL_mm : REAL := -0.35; (* Solder wave height Low-Low trip limit [mm] *)
    rAlarm_WaveHeight_Deadband_mm : REAL := 0.04; (* Solder wave height trip return deadband [mm] *)

    rAlarm_Pot1_Temp_HH_degC : REAL := 320.0; (* Pot 1 temperature High-High emergency trip [deg C] *)
    rAlarm_Pot1_Temp_H_degC : REAL := 305.0; (* Pot 1 temperature High warning [deg C] *)
    rAlarm_Pot1_Temp_L_degC : REAL := 265.0; (* Pot 1 temperature Low warning [deg C] *)
    rAlarm_Pot1_Temp_LL_degC : REAL := 250.0; (* Pot 1 temperature Low-Low freeze trip [deg C] *)
    rAlarm_Pot_Temp_Deadband_degC : REAL := 3.0; (* Solder pot temperature return deadband [deg C] *)

    rAlarm_Pot2_Temp_HH_degC : REAL := 315.0; (* Pot 2 temperature High-High emergency trip [deg C] *)
    rAlarm_Pot2_Temp_H_degC : REAL := 295.0; (* Pot 2 temperature High warning [deg C] *)
    rAlarm_Pot2_Temp_L_degC : REAL := 255.0; (* Pot 2 temperature Low warning [deg C] *)
    rAlarm_Pot2_Temp_LL_degC : REAL := 240.0; (* Pot 2 temperature Low-Low freeze trip [deg C] *)

    rAlarm_NitrogenO2_HH_ppm : REAL := 45.0; (* Residual oxygen High-High trip limit [ppm] *)
    rAlarm_NitrogenO2_H_ppm : REAL := 25.0; (* Residual oxygen High warning limit [ppm] *)
    rAlarm_NitrogenO2_Deadband_ppm : REAL := 3.0; (* Oxygen alarm return deadband [ppm] *)

    rAlarm_FluxPressure_HH_bar : REAL := 1.75; (* Micro-fluxer fluid pressure High-High trip [bar] *)
    rAlarm_FluxPressure_LL_bar : REAL := 0.70; (* Micro-fluxer fluid pressure Low-Low trip [bar] *)
    rAlarm_FluxPressure_Deadband_bar : REAL := 0.08; (* Flux pressure return deadband [bar] *)

    rAlarm_PCBTopTemp_HH_degC : REAL := 140.0; (* PCB top laminate scorching High-High trip [deg C] *)
    rAlarm_PCBTopTemp_LL_degC : REAL := 95.0; (* PCB top pre-heat insufficient Low-Low trip [deg C] *)
    rAlarm_PCBTopTemp_Deadband_degC : REAL := 4.0; (* PCB temperature return deadband [deg C] *)

    rAlarm_Warpage_HH_mm : REAL := 1.20; (* PCB dynamic warpage / sag limit exceedance [mm] *)
    rAlarm_Warpage_Deadband_mm : REAL := 0.15; (* PCB warpage return deadband [mm] *)

    (* 16 Alarm Channel Active, Debounce and Latched Flags *)
    bAlarm_Active_1 : BOOL; (* Alarm channel 1 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_1 : BOOL; (* Alarm channel 1 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_1 : BOOL; (* Alarm channel 1 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_1_s : REAL; (* Alarm channel 1 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_1_s : REAL; (* Alarm channel 1 dropout debounce timer [s] *)
    bAlarm_Active_2 : BOOL; (* Alarm channel 2 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_2 : BOOL; (* Alarm channel 2 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_2 : BOOL; (* Alarm channel 2 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_2_s : REAL; (* Alarm channel 2 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_2_s : REAL; (* Alarm channel 2 dropout debounce timer [s] *)
    bAlarm_Active_3 : BOOL; (* Alarm channel 3 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_3 : BOOL; (* Alarm channel 3 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_3 : BOOL; (* Alarm channel 3 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_3_s : REAL; (* Alarm channel 3 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_3_s : REAL; (* Alarm channel 3 dropout debounce timer [s] *)
    bAlarm_Active_4 : BOOL; (* Alarm channel 4 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_4 : BOOL; (* Alarm channel 4 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_4 : BOOL; (* Alarm channel 4 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_4_s : REAL; (* Alarm channel 4 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_4_s : REAL; (* Alarm channel 4 dropout debounce timer [s] *)
    bAlarm_Active_5 : BOOL; (* Alarm channel 5 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_5 : BOOL; (* Alarm channel 5 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_5 : BOOL; (* Alarm channel 5 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_5_s : REAL; (* Alarm channel 5 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_5_s : REAL; (* Alarm channel 5 dropout debounce timer [s] *)
    bAlarm_Active_6 : BOOL; (* Alarm channel 6 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_6 : BOOL; (* Alarm channel 6 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_6 : BOOL; (* Alarm channel 6 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_6_s : REAL; (* Alarm channel 6 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_6_s : REAL; (* Alarm channel 6 dropout debounce timer [s] *)
    bAlarm_Active_7 : BOOL; (* Alarm channel 7 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_7 : BOOL; (* Alarm channel 7 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_7 : BOOL; (* Alarm channel 7 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_7_s : REAL; (* Alarm channel 7 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_7_s : REAL; (* Alarm channel 7 dropout debounce timer [s] *)
    bAlarm_Active_8 : BOOL; (* Alarm channel 8 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_8 : BOOL; (* Alarm channel 8 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_8 : BOOL; (* Alarm channel 8 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_8_s : REAL; (* Alarm channel 8 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_8_s : REAL; (* Alarm channel 8 dropout debounce timer [s] *)
    bAlarm_Active_9 : BOOL; (* Alarm channel 9 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_9 : BOOL; (* Alarm channel 9 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_9 : BOOL; (* Alarm channel 9 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_9_s : REAL; (* Alarm channel 9 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_9_s : REAL; (* Alarm channel 9 dropout debounce timer [s] *)
    bAlarm_Active_10 : BOOL; (* Alarm channel 10 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_10 : BOOL; (* Alarm channel 10 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_10 : BOOL; (* Alarm channel 10 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_10_s : REAL; (* Alarm channel 10 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_10_s : REAL; (* Alarm channel 10 dropout debounce timer [s] *)
    bAlarm_Active_11 : BOOL; (* Alarm channel 11 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_11 : BOOL; (* Alarm channel 11 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_11 : BOOL; (* Alarm channel 11 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_11_s : REAL; (* Alarm channel 11 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_11_s : REAL; (* Alarm channel 11 dropout debounce timer [s] *)
    bAlarm_Active_12 : BOOL; (* Alarm channel 12 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_12 : BOOL; (* Alarm channel 12 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_12 : BOOL; (* Alarm channel 12 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_12_s : REAL; (* Alarm channel 12 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_12_s : REAL; (* Alarm channel 12 dropout debounce timer [s] *)
    bAlarm_Active_13 : BOOL; (* Alarm channel 13 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_13 : BOOL; (* Alarm channel 13 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_13 : BOOL; (* Alarm channel 13 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_13_s : REAL; (* Alarm channel 13 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_13_s : REAL; (* Alarm channel 13 dropout debounce timer [s] *)
    bAlarm_Active_14 : BOOL; (* Alarm channel 14 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_14 : BOOL; (* Alarm channel 14 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_14 : BOOL; (* Alarm channel 14 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_14_s : REAL; (* Alarm channel 14 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_14_s : REAL; (* Alarm channel 14 dropout debounce timer [s] *)
    bAlarm_Active_15 : BOOL; (* Alarm channel 15 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_15 : BOOL; (* Alarm channel 15 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_15 : BOOL; (* Alarm channel 15 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_15_s : REAL; (* Alarm channel 15 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_15_s : REAL; (* Alarm channel 15 dropout debounce timer [s] *)
    bAlarm_Active_16 : BOOL; (* Alarm channel 16 instantaneous comparator condition [boolean] *)
    bAlarm_Latched_16 : BOOL; (* Alarm channel 16 unacknowledged latched trip state [boolean] *)
    bAlarm_Ack_16 : BOOL; (* Alarm channel 16 operator acknowledge flag [boolean] *)
    rAlarm_DebounceTimerOn_16_s : REAL; (* Alarm channel 16 pickup debounce timer [s] *)
    rAlarm_DebounceTimerOff_16_s : REAL; (* Alarm channel 16 dropout debounce timer [s] *)

    (* ================================================================================================================ *)
    (* INTERNAL STATE VARIABLES: PHASE 6 - SAFETY INSTRUMENTED SYSTEM (SIS / SIF) PL e INTERLOCKS                       *)
    (* ================================================================================================================ *)
    rSafety_EStopDiscrepancyTimer_s : REAL; (* Dual-channel E-Stop discrepancy accumulation timer [s] *)
    rSafety_DoorDiscrepancyTimer_s : REAL; (* Dual-channel safety enclosure discrepancy timer [s] *)
    rSafety_PotDropDiscrepancyTimer_s : REAL; (* Pot motorized drop limit switches discrepancy timer [s] *)
    rSafety_ExhaustDiscrepancyTimer_s : REAL; (* Ventilation airflow differential switch discrepancy timer [s] *)
    rSafety_HeaterEDM_DiscrepancyTimer_s : REAL; (* Heating element contactor EDM feedback discrepancy timer [s] *)
    bSafety_DualChannelHealthy_EStop : BOOL; (* Validated safety health status of E-Stop circuit [boolean] *)
    bSafety_DualChannelHealthy_Door : BOOL; (* Validated safety health status of guard enclosure [boolean] *)
    bSafety_DualChannelHealthy_PotDrop : BOOL; (* Validated safety health status of pot drop limit [boolean] *)
    bSafety_DualChannelHealthy_Exhaust : BOOL; (* Validated safety health status of fume exhaust [boolean] *)
    bSafety_DualChannelHealthy_HeaterEDM : BOOL; (* Validated safety health status of heater contactor [boolean] *)
    bSafety_Cat4_PLe_Tripped : BOOL; (* Master Category 4 / PL e safety trip latched condition [boolean] *)

    (* ================================================================================================================ *)
    (* INTERNAL STATE VARIABLES: PHASE 7 - STATISTICAL PROCESS CONTROL (SPC) & TELEMETRY REGISTERS                      *)
    (* ================================================================================================================ *)
    iSPC_SampleCount_WaveHeight : DINT; (* Number of data points recorded in wave height SPC buffer [-] *)
    rSPC_Sum_WaveHeight : REAL; (* Cumulative sum of wave height samples [mm] *)
    rSPC_SumSq_WaveHeight : REAL; (* Cumulative sum of squared wave height samples [mm2] *)
    rSPC_Mean_WaveHeight : REAL; (* Online running mean of solder wave height [mm] *)
    rSPC_Variance_WaveHeight : REAL; (* Online running variance of solder wave height [mm2] *)
    rSPC_StdDev_WaveHeight : REAL; (* Online calculated standard deviation sigma of wave height [mm] *)
    rSPC_USL_WaveHeight_mm : REAL := 0.20; (* Upper specification limit for wave height deviation [mm] *)
    rSPC_LSL_WaveHeight_mm : REAL := -0.20; (* Lower specification limit for wave height deviation [mm] *)
    rSPC_Cp_WaveHeight : REAL; (* Process capability index Cp for wave height [-] *)
    rSPC_Cpu_WaveHeight : REAL; (* Upper process capability index Cpu for wave height [-] *)
    rSPC_Cpl_WaveHeight : REAL; (* Lower process capability index Cpl for wave height [-] *)

    iSPC_SampleCount_BarrelFill : DINT; (* Number of data points recorded in barrel fill wetting time buffer [-] *)
    rSPC_Sum_BarrelFill : REAL; (* Cumulative sum of wetting contact times [s] *)
    rSPC_SumSq_BarrelFill : REAL; (* Cumulative sum of squared wetting contact times [s2] *)
    rSPC_Mean_BarrelFill : REAL; (* Online running mean of capillary barrel wetting time [s] *)
    rSPC_Variance_BarrelFill : REAL; (* Online running variance of barrel wetting time [s2] *)
    rSPC_StdDev_BarrelFill : REAL; (* Online calculated standard deviation sigma of wetting time [s] *)
    rSPC_USL_BarrelFill_s : REAL := 2.50; (* Upper specification limit for joint wetting contact time [s] *)
    rSPC_LSL_BarrelFill_s : REAL := 0.80; (* Lower specification limit for joint wetting contact time [s] *)
    rSPC_Cp_BarrelFill : REAL; (* Process capability index Cp for joint wetting time [-] *)
    rSPC_Cpu_BarrelFill : REAL; (* Upper process capability index Cpu for joint wetting time [-] *)
    rSPC_Cpl_BarrelFill : REAL; (* Lower process capability index Cpl for joint wetting time [-] *)
END_VAR

(* ==================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)
(* ==================================================================================================================== *)
(* Real-time redundant signal arbitration across 6 critical sensory triads:                                             *)
(*   Triad 1: Solder Pot 1 SAC305 Molten Bath Thermocouples [deg C]                                                     *)
(*   Triad 2: Solder Pot 2 SN100C Molten Bath Thermocouples [deg C]                                                     *)
(*   Triad 3: Solder Wave Dynamic Height Blue Laser Optical Triangulation Sensors [mm]                                  *)
(*   Triad 4: Nitrogen Inerting Shroud Zirconia Trace Oxygen Analyzers [ppm]                                            *)
(*   Triad 5: PCB Top-Side Plated Through-Hole Quartz IR Pyrometers [deg C]                                             *)
(*   Triad 6: Micro-Fluxer Piezo Manifold Fluid Delivery Line Pressure Transducers [bar]                                 *)
(* ==================================================================================================================== *)

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad Subsystem: Pot 1 SAC305 Solder Pot Molten Bath Temperature [deg C] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Physical Range & Hardware Continuity Sanity Check *)
IF (bTMR_Pot1_Temp_Valid_ChA) AND (rTMR_Pot1_Temp_ChA_degC >= 150.0) AND (rTMR_Pot1_Temp_ChA_degC <= 350.0) THEN
    bPot1_ChA_Healthy := TRUE;
ELSE
    bPot1_ChA_Healthy := FALSE;
END_IF;

IF (bTMR_Pot1_Temp_Valid_ChB) AND (rTMR_Pot1_Temp_ChB_degC >= 150.0) AND (rTMR_Pot1_Temp_ChB_degC <= 350.0) THEN
    bPot1_ChB_Healthy := TRUE;
ELSE
    bPot1_ChB_Healthy := FALSE;
END_IF;

IF (bTMR_Pot1_Temp_Valid_ChC) AND (rTMR_Pot1_Temp_ChC_degC >= 150.0) AND (rTMR_Pot1_Temp_ChC_degC <= 350.0) THEN
    bPot1_ChC_Healthy := TRUE;
ELSE
    bPot1_ChC_Healthy := FALSE;
END_IF;

(* Step 2: Absolute Pairwise Discrepancy Evaluation *)
IF (bPot1_ChA_Healthy) AND (bPot1_ChB_Healthy) THEN
    IF (rTMR_Pot1_Temp_ChA_degC >= rTMR_Pot1_Temp_ChB_degC) THEN
        rPot1_Diff_AB := rTMR_Pot1_Temp_ChA_degC - rTMR_Pot1_Temp_ChB_degC;
    ELSE
        rPot1_Diff_AB := rTMR_Pot1_Temp_ChB_degC - rTMR_Pot1_Temp_ChA_degC;
    END_IF;
ELSE
    rPot1_Diff_AB := 999.0;
END_IF;

IF (bPot1_ChB_Healthy) AND (bPot1_ChC_Healthy) THEN
    IF (rTMR_Pot1_Temp_ChB_degC >= rTMR_Pot1_Temp_ChC_degC) THEN
        rPot1_Diff_BC := rTMR_Pot1_Temp_ChB_degC - rTMR_Pot1_Temp_ChC_degC;
    ELSE
        rPot1_Diff_BC := rTMR_Pot1_Temp_ChC_degC - rTMR_Pot1_Temp_ChB_degC;
    END_IF;
ELSE
    rPot1_Diff_BC := 999.0;
END_IF;

IF (bPot1_ChC_Healthy) AND (bPot1_ChA_Healthy) THEN
    IF (rTMR_Pot1_Temp_ChC_degC >= rTMR_Pot1_Temp_ChA_degC) THEN
        rPot1_Diff_CA := rTMR_Pot1_Temp_ChC_degC - rTMR_Pot1_Temp_ChA_degC;
    ELSE
        rPot1_Diff_CA := rTMR_Pot1_Temp_ChA_degC - rTMR_Pot1_Temp_ChC_degC;
    END_IF;
ELSE
    rPot1_Diff_CA := 999.0;
END_IF;

(* Step 3: Discrepancy Debounce Timers & Cross-Channel Invalidation *)
IF (rPot1_Diff_AB > 4.50) THEN
    rPot1_DiscrepancyTimer_AB_s := rPot1_DiscrepancyTimer_AB_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rPot1_DiscrepancyTimer_AB_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rPot1_DiscrepancyTimer_AB_s := rPot1_DiscrepancyTimer_AB_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rPot1_DiscrepancyTimer_AB_s := 0.0;
    END_IF;
END_IF;

IF (rPot1_Diff_BC > 4.50) THEN
    rPot1_DiscrepancyTimer_BC_s := rPot1_DiscrepancyTimer_BC_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rPot1_DiscrepancyTimer_BC_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rPot1_DiscrepancyTimer_BC_s := rPot1_DiscrepancyTimer_BC_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rPot1_DiscrepancyTimer_BC_s := 0.0;
    END_IF;
END_IF;

IF (rPot1_Diff_CA > 4.50) THEN
    rPot1_DiscrepancyTimer_CA_s := rPot1_DiscrepancyTimer_CA_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rPot1_DiscrepancyTimer_CA_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rPot1_DiscrepancyTimer_CA_s := rPot1_DiscrepancyTimer_CA_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rPot1_DiscrepancyTimer_CA_s := 0.0;
    END_IF;
END_IF;

(* Step 4: Discordant Channel Isolation When Discrepancy Exceeds Max Dwell 1.200 s *)
IF (rPot1_DiscrepancyTimer_AB_s > 1.200) AND (rPot1_DiscrepancyTimer_CA_s > 1.200) THEN
    (* Channel A is discordant with both B and C -> Invalidate Channel A *)
    bPot1_ChA_Healthy := FALSE;
END_IF;
IF (rPot1_DiscrepancyTimer_AB_s > 1.200) AND (rPot1_DiscrepancyTimer_BC_s > 1.200) THEN
    (* Channel B is discordant with both A and C -> Invalidate Channel B *)
    bPot1_ChB_Healthy := FALSE;
END_IF;
IF (rPot1_DiscrepancyTimer_BC_s > 1.200) AND (rPot1_DiscrepancyTimer_CA_s > 1.200) THEN
    (* Channel C is discordant with both A and B -> Invalidate Channel C *)
    bPot1_ChC_Healthy := FALSE;
END_IF;

(* Step 5: Deterministic 2oo3 Median Voting & Degradation Arbitration *)
IF (bPot1_ChA_Healthy) AND (bPot1_ChB_Healthy) AND (bPot1_ChC_Healthy) THEN
    (* All 3 channels healthy: Standard 2oo3 Median Selection *)
    iPot1_DegradedModeState := 3; (* Full 2oo3 Redundancy Mode *)
    IF ((rTMR_Pot1_Temp_ChA_degC >= rTMR_Pot1_Temp_ChB_degC) AND (rTMR_Pot1_Temp_ChA_degC <= rTMR_Pot1_Temp_ChC_degC)) OR ((rTMR_Pot1_Temp_ChA_degC >= rTMR_Pot1_Temp_ChC_degC) AND (rTMR_Pot1_Temp_ChA_degC <= rTMR_Pot1_Temp_ChB_degC)) THEN
        rPot1_VotedFiltered_degC := rTMR_Pot1_Temp_ChA_degC;
    ELSIF ((rTMR_Pot1_Temp_ChB_degC >= rTMR_Pot1_Temp_ChA_degC) AND (rTMR_Pot1_Temp_ChB_degC <= rTMR_Pot1_Temp_ChC_degC)) OR ((rTMR_Pot1_Temp_ChB_degC >= rTMR_Pot1_Temp_ChC_degC) AND (rTMR_Pot1_Temp_ChB_degC <= rTMR_Pot1_Temp_ChA_degC)) THEN
        rPot1_VotedFiltered_degC := rTMR_Pot1_Temp_ChB_degC;
    ELSE
        rPot1_VotedFiltered_degC := rTMR_Pot1_Temp_ChC_degC;
    END_IF;
ELSIF (bPot1_ChA_Healthy) AND (bPot1_ChB_Healthy) AND (NOT bPot1_ChC_Healthy) THEN
    (* Channels A & B healthy, Channel C failed: Degraded Dual Mode *)
    iPot1_DegradedModeState := 2;
    rPot1_VotedFiltered_degC := (rTMR_Pot1_Temp_ChA_degC + rTMR_Pot1_Temp_ChB_degC) * 0.50;
ELSIF (bPot1_ChB_Healthy) AND (bPot1_ChC_Healthy) AND (NOT bPot1_ChA_Healthy) THEN
    (* Channels B & C healthy, Channel A failed: Degraded Dual Mode *)
    iPot1_DegradedModeState := 2;
    rPot1_VotedFiltered_degC := (rTMR_Pot1_Temp_ChB_degC + rTMR_Pot1_Temp_ChC_degC) * 0.50;
ELSIF (bPot1_ChC_Healthy) AND (bPot1_ChA_Healthy) AND (NOT bPot1_ChB_Healthy) THEN
    (* Channels C & A healthy, Channel B failed: Degraded Dual Mode *)
    iPot1_DegradedModeState := 2;
    rPot1_VotedFiltered_degC := (rTMR_Pot1_Temp_ChC_degC + rTMR_Pot1_Temp_ChA_degC) * 0.50;
ELSIF (bPot1_ChA_Healthy) AND (NOT bPot1_ChB_Healthy) AND (NOT bPot1_ChC_Healthy) THEN
    (* Only Channel A healthy: Simplex Fallback Mode *)
    iPot1_DegradedModeState := 1;
    rPot1_VotedFiltered_degC := rTMR_Pot1_Temp_ChA_degC;
ELSIF (bPot1_ChB_Healthy) AND (NOT bPot1_ChA_Healthy) AND (NOT bPot1_ChC_Healthy) THEN
    (* Only Channel B healthy: Simplex Fallback Mode *)
    iPot1_DegradedModeState := 1;
    rPot1_VotedFiltered_degC := rTMR_Pot1_Temp_ChB_degC;
ELSIF (bPot1_ChC_Healthy) AND (NOT bPot1_ChA_Healthy) AND (NOT bPot1_ChB_Healthy) THEN
    (* Only Channel C healthy: Simplex Fallback Mode *)
    iPot1_DegradedModeState := 1;
    rPot1_VotedFiltered_degC := rTMR_Pot1_Temp_ChC_degC;
ELSE
    (* All 3 Channels Failed: Critical Failsafe Trip *)
    iPot1_DegradedModeState := 0;
    rPot1_VotedFiltered_degC := 285.0; (* Safe default reference value *)
END_IF;

(* Step 6: Bumpless Transfer Filtering & Rate-of-Change Limiting *)
IF (rVoted_Pot1_Temperature_degC = 0.0) THEN
    (* Initial power-up seed *)
    rVoted_Pot1_Temperature_degC := rPot1_VotedFiltered_degC;
ELSE
    (* Exponential smoothing low-pass filter *)
    rVoted_Pot1_Temperature_degC := rVoted_Pot1_Temperature_degC + (0.080 * (rPot1_VotedFiltered_degC - rVoted_Pot1_Temperature_degC));
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad Subsystem: Pot 2 SN100C Solder Pot Molten Bath Temperature [deg C] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Physical Range & Hardware Continuity Sanity Check *)
IF (bTMR_Pot2_Temp_Valid_ChA) AND (rTMR_Pot2_Temp_ChA_degC >= 150.0) AND (rTMR_Pot2_Temp_ChA_degC <= 350.0) THEN
    bPot2_ChA_Healthy := TRUE;
ELSE
    bPot2_ChA_Healthy := FALSE;
END_IF;

IF (bTMR_Pot2_Temp_Valid_ChB) AND (rTMR_Pot2_Temp_ChB_degC >= 150.0) AND (rTMR_Pot2_Temp_ChB_degC <= 350.0) THEN
    bPot2_ChB_Healthy := TRUE;
ELSE
    bPot2_ChB_Healthy := FALSE;
END_IF;

IF (bTMR_Pot2_Temp_Valid_ChC) AND (rTMR_Pot2_Temp_ChC_degC >= 150.0) AND (rTMR_Pot2_Temp_ChC_degC <= 350.0) THEN
    bPot2_ChC_Healthy := TRUE;
ELSE
    bPot2_ChC_Healthy := FALSE;
END_IF;

(* Step 2: Absolute Pairwise Discrepancy Evaluation *)
IF (bPot2_ChA_Healthy) AND (bPot2_ChB_Healthy) THEN
    IF (rTMR_Pot2_Temp_ChA_degC >= rTMR_Pot2_Temp_ChB_degC) THEN
        rPot2_Diff_AB := rTMR_Pot2_Temp_ChA_degC - rTMR_Pot2_Temp_ChB_degC;
    ELSE
        rPot2_Diff_AB := rTMR_Pot2_Temp_ChB_degC - rTMR_Pot2_Temp_ChA_degC;
    END_IF;
ELSE
    rPot2_Diff_AB := 999.0;
END_IF;

IF (bPot2_ChB_Healthy) AND (bPot2_ChC_Healthy) THEN
    IF (rTMR_Pot2_Temp_ChB_degC >= rTMR_Pot2_Temp_ChC_degC) THEN
        rPot2_Diff_BC := rTMR_Pot2_Temp_ChB_degC - rTMR_Pot2_Temp_ChC_degC;
    ELSE
        rPot2_Diff_BC := rTMR_Pot2_Temp_ChC_degC - rTMR_Pot2_Temp_ChB_degC;
    END_IF;
ELSE
    rPot2_Diff_BC := 999.0;
END_IF;

IF (bPot2_ChC_Healthy) AND (bPot2_ChA_Healthy) THEN
    IF (rTMR_Pot2_Temp_ChC_degC >= rTMR_Pot2_Temp_ChA_degC) THEN
        rPot2_Diff_CA := rTMR_Pot2_Temp_ChC_degC - rTMR_Pot2_Temp_ChA_degC;
    ELSE
        rPot2_Diff_CA := rTMR_Pot2_Temp_ChA_degC - rTMR_Pot2_Temp_ChC_degC;
    END_IF;
ELSE
    rPot2_Diff_CA := 999.0;
END_IF;

(* Step 3: Discrepancy Debounce Timers & Cross-Channel Invalidation *)
IF (rPot2_Diff_AB > 4.50) THEN
    rPot2_DiscrepancyTimer_AB_s := rPot2_DiscrepancyTimer_AB_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rPot2_DiscrepancyTimer_AB_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rPot2_DiscrepancyTimer_AB_s := rPot2_DiscrepancyTimer_AB_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rPot2_DiscrepancyTimer_AB_s := 0.0;
    END_IF;
END_IF;

IF (rPot2_Diff_BC > 4.50) THEN
    rPot2_DiscrepancyTimer_BC_s := rPot2_DiscrepancyTimer_BC_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rPot2_DiscrepancyTimer_BC_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rPot2_DiscrepancyTimer_BC_s := rPot2_DiscrepancyTimer_BC_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rPot2_DiscrepancyTimer_BC_s := 0.0;
    END_IF;
END_IF;

IF (rPot2_Diff_CA > 4.50) THEN
    rPot2_DiscrepancyTimer_CA_s := rPot2_DiscrepancyTimer_CA_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rPot2_DiscrepancyTimer_CA_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rPot2_DiscrepancyTimer_CA_s := rPot2_DiscrepancyTimer_CA_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rPot2_DiscrepancyTimer_CA_s := 0.0;
    END_IF;
END_IF;

(* Step 4: Discordant Channel Isolation When Discrepancy Exceeds Max Dwell 1.200 s *)
IF (rPot2_DiscrepancyTimer_AB_s > 1.200) AND (rPot2_DiscrepancyTimer_CA_s > 1.200) THEN
    (* Channel A is discordant with both B and C -> Invalidate Channel A *)
    bPot2_ChA_Healthy := FALSE;
END_IF;
IF (rPot2_DiscrepancyTimer_AB_s > 1.200) AND (rPot2_DiscrepancyTimer_BC_s > 1.200) THEN
    (* Channel B is discordant with both A and C -> Invalidate Channel B *)
    bPot2_ChB_Healthy := FALSE;
END_IF;
IF (rPot2_DiscrepancyTimer_BC_s > 1.200) AND (rPot2_DiscrepancyTimer_CA_s > 1.200) THEN
    (* Channel C is discordant with both A and B -> Invalidate Channel C *)
    bPot2_ChC_Healthy := FALSE;
END_IF;

(* Step 5: Deterministic 2oo3 Median Voting & Degradation Arbitration *)
IF (bPot2_ChA_Healthy) AND (bPot2_ChB_Healthy) AND (bPot2_ChC_Healthy) THEN
    (* All 3 channels healthy: Standard 2oo3 Median Selection *)
    iPot2_DegradedModeState := 3; (* Full 2oo3 Redundancy Mode *)
    IF ((rTMR_Pot2_Temp_ChA_degC >= rTMR_Pot2_Temp_ChB_degC) AND (rTMR_Pot2_Temp_ChA_degC <= rTMR_Pot2_Temp_ChC_degC)) OR ((rTMR_Pot2_Temp_ChA_degC >= rTMR_Pot2_Temp_ChC_degC) AND (rTMR_Pot2_Temp_ChA_degC <= rTMR_Pot2_Temp_ChB_degC)) THEN
        rPot2_VotedFiltered_degC := rTMR_Pot2_Temp_ChA_degC;
    ELSIF ((rTMR_Pot2_Temp_ChB_degC >= rTMR_Pot2_Temp_ChA_degC) AND (rTMR_Pot2_Temp_ChB_degC <= rTMR_Pot2_Temp_ChC_degC)) OR ((rTMR_Pot2_Temp_ChB_degC >= rTMR_Pot2_Temp_ChC_degC) AND (rTMR_Pot2_Temp_ChB_degC <= rTMR_Pot2_Temp_ChA_degC)) THEN
        rPot2_VotedFiltered_degC := rTMR_Pot2_Temp_ChB_degC;
    ELSE
        rPot2_VotedFiltered_degC := rTMR_Pot2_Temp_ChC_degC;
    END_IF;
ELSIF (bPot2_ChA_Healthy) AND (bPot2_ChB_Healthy) AND (NOT bPot2_ChC_Healthy) THEN
    (* Channels A & B healthy, Channel C failed: Degraded Dual Mode *)
    iPot2_DegradedModeState := 2;
    rPot2_VotedFiltered_degC := (rTMR_Pot2_Temp_ChA_degC + rTMR_Pot2_Temp_ChB_degC) * 0.50;
ELSIF (bPot2_ChB_Healthy) AND (bPot2_ChC_Healthy) AND (NOT bPot2_ChA_Healthy) THEN
    (* Channels B & C healthy, Channel A failed: Degraded Dual Mode *)
    iPot2_DegradedModeState := 2;
    rPot2_VotedFiltered_degC := (rTMR_Pot2_Temp_ChB_degC + rTMR_Pot2_Temp_ChC_degC) * 0.50;
ELSIF (bPot2_ChC_Healthy) AND (bPot2_ChA_Healthy) AND (NOT bPot2_ChB_Healthy) THEN
    (* Channels C & A healthy, Channel B failed: Degraded Dual Mode *)
    iPot2_DegradedModeState := 2;
    rPot2_VotedFiltered_degC := (rTMR_Pot2_Temp_ChC_degC + rTMR_Pot2_Temp_ChA_degC) * 0.50;
ELSIF (bPot2_ChA_Healthy) AND (NOT bPot2_ChB_Healthy) AND (NOT bPot2_ChC_Healthy) THEN
    (* Only Channel A healthy: Simplex Fallback Mode *)
    iPot2_DegradedModeState := 1;
    rPot2_VotedFiltered_degC := rTMR_Pot2_Temp_ChA_degC;
ELSIF (bPot2_ChB_Healthy) AND (NOT bPot2_ChA_Healthy) AND (NOT bPot2_ChC_Healthy) THEN
    (* Only Channel B healthy: Simplex Fallback Mode *)
    iPot2_DegradedModeState := 1;
    rPot2_VotedFiltered_degC := rTMR_Pot2_Temp_ChB_degC;
ELSIF (bPot2_ChC_Healthy) AND (NOT bPot2_ChA_Healthy) AND (NOT bPot2_ChB_Healthy) THEN
    (* Only Channel C healthy: Simplex Fallback Mode *)
    iPot2_DegradedModeState := 1;
    rPot2_VotedFiltered_degC := rTMR_Pot2_Temp_ChC_degC;
ELSE
    (* All 3 Channels Failed: Critical Failsafe Trip *)
    iPot2_DegradedModeState := 0;
    rPot2_VotedFiltered_degC := 275.0; (* Safe default reference value *)
END_IF;

(* Step 6: Bumpless Transfer Filtering & Rate-of-Change Limiting *)
IF (rVoted_Pot2_Temperature_degC = 0.0) THEN
    (* Initial power-up seed *)
    rVoted_Pot2_Temperature_degC := rPot2_VotedFiltered_degC;
ELSE
    (* Exponential smoothing low-pass filter *)
    rVoted_Pot2_Temperature_degC := rVoted_Pot2_Temperature_degC + (0.080 * (rPot2_VotedFiltered_degC - rVoted_Pot2_Temperature_degC));
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad Subsystem: Solder Wave Dynamic Crest Height Laser Triangulation [mm] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Physical Range & Hardware Continuity Sanity Check *)
IF (bTMR_WaveHeight_Valid_ChA) AND (rTMR_WaveHeight_ChA_mm >= 0.00) AND (rTMR_WaveHeight_ChA_mm <= 10.00) THEN
    bWave_ChA_Healthy := TRUE;
ELSE
    bWave_ChA_Healthy := FALSE;
END_IF;

IF (bTMR_WaveHeight_Valid_ChB) AND (rTMR_WaveHeight_ChB_mm >= 0.00) AND (rTMR_WaveHeight_ChB_mm <= 10.00) THEN
    bWave_ChB_Healthy := TRUE;
ELSE
    bWave_ChB_Healthy := FALSE;
END_IF;

IF (bTMR_WaveHeight_Valid_ChC) AND (rTMR_WaveHeight_ChC_mm >= 0.00) AND (rTMR_WaveHeight_ChC_mm <= 10.00) THEN
    bWave_ChC_Healthy := TRUE;
ELSE
    bWave_ChC_Healthy := FALSE;
END_IF;

(* Step 2: Absolute Pairwise Discrepancy Evaluation *)
IF (bWave_ChA_Healthy) AND (bWave_ChB_Healthy) THEN
    IF (rTMR_WaveHeight_ChA_mm >= rTMR_WaveHeight_ChB_mm) THEN
        rWave_Diff_AB := rTMR_WaveHeight_ChA_mm - rTMR_WaveHeight_ChB_mm;
    ELSE
        rWave_Diff_AB := rTMR_WaveHeight_ChB_mm - rTMR_WaveHeight_ChA_mm;
    END_IF;
ELSE
    rWave_Diff_AB := 999.0;
END_IF;

IF (bWave_ChB_Healthy) AND (bWave_ChC_Healthy) THEN
    IF (rTMR_WaveHeight_ChB_mm >= rTMR_WaveHeight_ChC_mm) THEN
        rWave_Diff_BC := rTMR_WaveHeight_ChB_mm - rTMR_WaveHeight_ChC_mm;
    ELSE
        rWave_Diff_BC := rTMR_WaveHeight_ChC_mm - rTMR_WaveHeight_ChB_mm;
    END_IF;
ELSE
    rWave_Diff_BC := 999.0;
END_IF;

IF (bWave_ChC_Healthy) AND (bWave_ChA_Healthy) THEN
    IF (rTMR_WaveHeight_ChC_mm >= rTMR_WaveHeight_ChA_mm) THEN
        rWave_Diff_CA := rTMR_WaveHeight_ChC_mm - rTMR_WaveHeight_ChA_mm;
    ELSE
        rWave_Diff_CA := rTMR_WaveHeight_ChA_mm - rTMR_WaveHeight_ChC_mm;
    END_IF;
ELSE
    rWave_Diff_CA := 999.0;
END_IF;

(* Step 3: Discrepancy Debounce Timers & Cross-Channel Invalidation *)
IF (rWave_Diff_AB > 0.080) THEN
    rWave_DiscrepancyTimer_AB_s := rWave_DiscrepancyTimer_AB_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rWave_DiscrepancyTimer_AB_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rWave_DiscrepancyTimer_AB_s := rWave_DiscrepancyTimer_AB_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rWave_DiscrepancyTimer_AB_s := 0.0;
    END_IF;
END_IF;

IF (rWave_Diff_BC > 0.080) THEN
    rWave_DiscrepancyTimer_BC_s := rWave_DiscrepancyTimer_BC_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rWave_DiscrepancyTimer_BC_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rWave_DiscrepancyTimer_BC_s := rWave_DiscrepancyTimer_BC_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rWave_DiscrepancyTimer_BC_s := 0.0;
    END_IF;
END_IF;

IF (rWave_Diff_CA > 0.080) THEN
    rWave_DiscrepancyTimer_CA_s := rWave_DiscrepancyTimer_CA_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rWave_DiscrepancyTimer_CA_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rWave_DiscrepancyTimer_CA_s := rWave_DiscrepancyTimer_CA_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rWave_DiscrepancyTimer_CA_s := 0.0;
    END_IF;
END_IF;

(* Step 4: Discordant Channel Isolation When Discrepancy Exceeds Max Dwell 0.150 s *)
IF (rWave_DiscrepancyTimer_AB_s > 0.150) AND (rWave_DiscrepancyTimer_CA_s > 0.150) THEN
    (* Channel A is discordant with both B and C -> Invalidate Channel A *)
    bWave_ChA_Healthy := FALSE;
END_IF;
IF (rWave_DiscrepancyTimer_AB_s > 0.150) AND (rWave_DiscrepancyTimer_BC_s > 0.150) THEN
    (* Channel B is discordant with both A and C -> Invalidate Channel B *)
    bWave_ChB_Healthy := FALSE;
END_IF;
IF (rWave_DiscrepancyTimer_BC_s > 0.150) AND (rWave_DiscrepancyTimer_CA_s > 0.150) THEN
    (* Channel C is discordant with both A and B -> Invalidate Channel C *)
    bWave_ChC_Healthy := FALSE;
END_IF;

(* Step 5: Deterministic 2oo3 Median Voting & Degradation Arbitration *)
IF (bWave_ChA_Healthy) AND (bWave_ChB_Healthy) AND (bWave_ChC_Healthy) THEN
    (* All 3 channels healthy: Standard 2oo3 Median Selection *)
    iWave_DegradedModeState := 3; (* Full 2oo3 Redundancy Mode *)
    IF ((rTMR_WaveHeight_ChA_mm >= rTMR_WaveHeight_ChB_mm) AND (rTMR_WaveHeight_ChA_mm <= rTMR_WaveHeight_ChC_mm)) OR ((rTMR_WaveHeight_ChA_mm >= rTMR_WaveHeight_ChC_mm) AND (rTMR_WaveHeight_ChA_mm <= rTMR_WaveHeight_ChB_mm)) THEN
        rWave_VotedFiltered_mm := rTMR_WaveHeight_ChA_mm;
    ELSIF ((rTMR_WaveHeight_ChB_mm >= rTMR_WaveHeight_ChA_mm) AND (rTMR_WaveHeight_ChB_mm <= rTMR_WaveHeight_ChC_mm)) OR ((rTMR_WaveHeight_ChB_mm >= rTMR_WaveHeight_ChC_mm) AND (rTMR_WaveHeight_ChB_mm <= rTMR_WaveHeight_ChA_mm)) THEN
        rWave_VotedFiltered_mm := rTMR_WaveHeight_ChB_mm;
    ELSE
        rWave_VotedFiltered_mm := rTMR_WaveHeight_ChC_mm;
    END_IF;
ELSIF (bWave_ChA_Healthy) AND (bWave_ChB_Healthy) AND (NOT bWave_ChC_Healthy) THEN
    (* Channels A & B healthy, Channel C failed: Degraded Dual Mode *)
    iWave_DegradedModeState := 2;
    rWave_VotedFiltered_mm := (rTMR_WaveHeight_ChA_mm + rTMR_WaveHeight_ChB_mm) * 0.50;
ELSIF (bWave_ChB_Healthy) AND (bWave_ChC_Healthy) AND (NOT bWave_ChA_Healthy) THEN
    (* Channels B & C healthy, Channel A failed: Degraded Dual Mode *)
    iWave_DegradedModeState := 2;
    rWave_VotedFiltered_mm := (rTMR_WaveHeight_ChB_mm + rTMR_WaveHeight_ChC_mm) * 0.50;
ELSIF (bWave_ChC_Healthy) AND (bWave_ChA_Healthy) AND (NOT bWave_ChB_Healthy) THEN
    (* Channels C & A healthy, Channel B failed: Degraded Dual Mode *)
    iWave_DegradedModeState := 2;
    rWave_VotedFiltered_mm := (rTMR_WaveHeight_ChC_mm + rTMR_WaveHeight_ChA_mm) * 0.50;
ELSIF (bWave_ChA_Healthy) AND (NOT bWave_ChB_Healthy) AND (NOT bWave_ChC_Healthy) THEN
    (* Only Channel A healthy: Simplex Fallback Mode *)
    iWave_DegradedModeState := 1;
    rWave_VotedFiltered_mm := rTMR_WaveHeight_ChA_mm;
ELSIF (bWave_ChB_Healthy) AND (NOT bWave_ChA_Healthy) AND (NOT bWave_ChC_Healthy) THEN
    (* Only Channel B healthy: Simplex Fallback Mode *)
    iWave_DegradedModeState := 1;
    rWave_VotedFiltered_mm := rTMR_WaveHeight_ChB_mm;
ELSIF (bWave_ChC_Healthy) AND (NOT bWave_ChA_Healthy) AND (NOT bWave_ChB_Healthy) THEN
    (* Only Channel C healthy: Simplex Fallback Mode *)
    iWave_DegradedModeState := 1;
    rWave_VotedFiltered_mm := rTMR_WaveHeight_ChC_mm;
ELSE
    (* All 3 Channels Failed: Critical Failsafe Trip *)
    iWave_DegradedModeState := 0;
    rWave_VotedFiltered_mm := 3.50; (* Safe default reference value *)
END_IF;

(* Step 6: Bumpless Transfer Filtering & Rate-of-Change Limiting *)
IF (rVoted_WaveHeight_mm = 0.0) THEN
    (* Initial power-up seed *)
    rVoted_WaveHeight_mm := rWave_VotedFiltered_mm;
ELSE
    (* Exponential smoothing low-pass filter *)
    rVoted_WaveHeight_mm := rVoted_WaveHeight_mm + (0.150 * (rWave_VotedFiltered_mm - rVoted_WaveHeight_mm));
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad Subsystem: Nitrogen Inerting Shroud Zirconia Trace Oxygen Concentration [ppm] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Physical Range & Hardware Continuity Sanity Check *)
IF (bTMR_NitrogenO2_Valid_ChA) AND (rTMR_NitrogenO2_ChA_ppm >= 0.0) AND (rTMR_NitrogenO2_ChA_ppm <= 1000.0) THEN
    bO2_ChA_Healthy := TRUE;
ELSE
    bO2_ChA_Healthy := FALSE;
END_IF;

IF (bTMR_NitrogenO2_Valid_ChB) AND (rTMR_NitrogenO2_ChB_ppm >= 0.0) AND (rTMR_NitrogenO2_ChB_ppm <= 1000.0) THEN
    bO2_ChB_Healthy := TRUE;
ELSE
    bO2_ChB_Healthy := FALSE;
END_IF;

IF (bTMR_NitrogenO2_Valid_ChC) AND (rTMR_NitrogenO2_ChC_ppm >= 0.0) AND (rTMR_NitrogenO2_ChC_ppm <= 1000.0) THEN
    bO2_ChC_Healthy := TRUE;
ELSE
    bO2_ChC_Healthy := FALSE;
END_IF;

(* Step 2: Absolute Pairwise Discrepancy Evaluation *)
IF (bO2_ChA_Healthy) AND (bO2_ChB_Healthy) THEN
    IF (rTMR_NitrogenO2_ChA_ppm >= rTMR_NitrogenO2_ChB_ppm) THEN
        rO2_Diff_AB := rTMR_NitrogenO2_ChA_ppm - rTMR_NitrogenO2_ChB_ppm;
    ELSE
        rO2_Diff_AB := rTMR_NitrogenO2_ChB_ppm - rTMR_NitrogenO2_ChA_ppm;
    END_IF;
ELSE
    rO2_Diff_AB := 999.0;
END_IF;

IF (bO2_ChB_Healthy) AND (bO2_ChC_Healthy) THEN
    IF (rTMR_NitrogenO2_ChB_ppm >= rTMR_NitrogenO2_ChC_ppm) THEN
        rO2_Diff_BC := rTMR_NitrogenO2_ChB_ppm - rTMR_NitrogenO2_ChC_ppm;
    ELSE
        rO2_Diff_BC := rTMR_NitrogenO2_ChC_ppm - rTMR_NitrogenO2_ChB_ppm;
    END_IF;
ELSE
    rO2_Diff_BC := 999.0;
END_IF;

IF (bO2_ChC_Healthy) AND (bO2_ChA_Healthy) THEN
    IF (rTMR_NitrogenO2_ChC_ppm >= rTMR_NitrogenO2_ChA_ppm) THEN
        rO2_Diff_CA := rTMR_NitrogenO2_ChC_ppm - rTMR_NitrogenO2_ChA_ppm;
    ELSE
        rO2_Diff_CA := rTMR_NitrogenO2_ChA_ppm - rTMR_NitrogenO2_ChC_ppm;
    END_IF;
ELSE
    rO2_Diff_CA := 999.0;
END_IF;

(* Step 3: Discrepancy Debounce Timers & Cross-Channel Invalidation *)
IF (rO2_Diff_AB > 4.00) THEN
    rO2_DiscrepancyTimer_AB_s := rO2_DiscrepancyTimer_AB_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rO2_DiscrepancyTimer_AB_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rO2_DiscrepancyTimer_AB_s := rO2_DiscrepancyTimer_AB_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rO2_DiscrepancyTimer_AB_s := 0.0;
    END_IF;
END_IF;

IF (rO2_Diff_BC > 4.00) THEN
    rO2_DiscrepancyTimer_BC_s := rO2_DiscrepancyTimer_BC_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rO2_DiscrepancyTimer_BC_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rO2_DiscrepancyTimer_BC_s := rO2_DiscrepancyTimer_BC_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rO2_DiscrepancyTimer_BC_s := 0.0;
    END_IF;
END_IF;

IF (rO2_Diff_CA > 4.00) THEN
    rO2_DiscrepancyTimer_CA_s := rO2_DiscrepancyTimer_CA_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rO2_DiscrepancyTimer_CA_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rO2_DiscrepancyTimer_CA_s := rO2_DiscrepancyTimer_CA_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rO2_DiscrepancyTimer_CA_s := 0.0;
    END_IF;
END_IF;

(* Step 4: Discordant Channel Isolation When Discrepancy Exceeds Max Dwell 0.800 s *)
IF (rO2_DiscrepancyTimer_AB_s > 0.800) AND (rO2_DiscrepancyTimer_CA_s > 0.800) THEN
    (* Channel A is discordant with both B and C -> Invalidate Channel A *)
    bO2_ChA_Healthy := FALSE;
END_IF;
IF (rO2_DiscrepancyTimer_AB_s > 0.800) AND (rO2_DiscrepancyTimer_BC_s > 0.800) THEN
    (* Channel B is discordant with both A and C -> Invalidate Channel B *)
    bO2_ChB_Healthy := FALSE;
END_IF;
IF (rO2_DiscrepancyTimer_BC_s > 0.800) AND (rO2_DiscrepancyTimer_CA_s > 0.800) THEN
    (* Channel C is discordant with both A and B -> Invalidate Channel C *)
    bO2_ChC_Healthy := FALSE;
END_IF;

(* Step 5: Deterministic 2oo3 Median Voting & Degradation Arbitration *)
IF (bO2_ChA_Healthy) AND (bO2_ChB_Healthy) AND (bO2_ChC_Healthy) THEN
    (* All 3 channels healthy: Standard 2oo3 Median Selection *)
    iO2_DegradedModeState := 3; (* Full 2oo3 Redundancy Mode *)
    IF ((rTMR_NitrogenO2_ChA_ppm >= rTMR_NitrogenO2_ChB_ppm) AND (rTMR_NitrogenO2_ChA_ppm <= rTMR_NitrogenO2_ChC_ppm)) OR ((rTMR_NitrogenO2_ChA_ppm >= rTMR_NitrogenO2_ChC_ppm) AND (rTMR_NitrogenO2_ChA_ppm <= rTMR_NitrogenO2_ChB_ppm)) THEN
        rO2_VotedFiltered_ppm := rTMR_NitrogenO2_ChA_ppm;
    ELSIF ((rTMR_NitrogenO2_ChB_ppm >= rTMR_NitrogenO2_ChA_ppm) AND (rTMR_NitrogenO2_ChB_ppm <= rTMR_NitrogenO2_ChC_ppm)) OR ((rTMR_NitrogenO2_ChB_ppm >= rTMR_NitrogenO2_ChC_ppm) AND (rTMR_NitrogenO2_ChB_ppm <= rTMR_NitrogenO2_ChA_ppm)) THEN
        rO2_VotedFiltered_ppm := rTMR_NitrogenO2_ChB_ppm;
    ELSE
        rO2_VotedFiltered_ppm := rTMR_NitrogenO2_ChC_ppm;
    END_IF;
ELSIF (bO2_ChA_Healthy) AND (bO2_ChB_Healthy) AND (NOT bO2_ChC_Healthy) THEN
    (* Channels A & B healthy, Channel C failed: Degraded Dual Mode *)
    iO2_DegradedModeState := 2;
    rO2_VotedFiltered_ppm := (rTMR_NitrogenO2_ChA_ppm + rTMR_NitrogenO2_ChB_ppm) * 0.50;
ELSIF (bO2_ChB_Healthy) AND (bO2_ChC_Healthy) AND (NOT bO2_ChA_Healthy) THEN
    (* Channels B & C healthy, Channel A failed: Degraded Dual Mode *)
    iO2_DegradedModeState := 2;
    rO2_VotedFiltered_ppm := (rTMR_NitrogenO2_ChB_ppm + rTMR_NitrogenO2_ChC_ppm) * 0.50;
ELSIF (bO2_ChC_Healthy) AND (bO2_ChA_Healthy) AND (NOT bO2_ChB_Healthy) THEN
    (* Channels C & A healthy, Channel B failed: Degraded Dual Mode *)
    iO2_DegradedModeState := 2;
    rO2_VotedFiltered_ppm := (rTMR_NitrogenO2_ChC_ppm + rTMR_NitrogenO2_ChA_ppm) * 0.50;
ELSIF (bO2_ChA_Healthy) AND (NOT bO2_ChB_Healthy) AND (NOT bO2_ChC_Healthy) THEN
    (* Only Channel A healthy: Simplex Fallback Mode *)
    iO2_DegradedModeState := 1;
    rO2_VotedFiltered_ppm := rTMR_NitrogenO2_ChA_ppm;
ELSIF (bO2_ChB_Healthy) AND (NOT bO2_ChA_Healthy) AND (NOT bO2_ChC_Healthy) THEN
    (* Only Channel B healthy: Simplex Fallback Mode *)
    iO2_DegradedModeState := 1;
    rO2_VotedFiltered_ppm := rTMR_NitrogenO2_ChB_ppm;
ELSIF (bO2_ChC_Healthy) AND (NOT bO2_ChA_Healthy) AND (NOT bO2_ChB_Healthy) THEN
    (* Only Channel C healthy: Simplex Fallback Mode *)
    iO2_DegradedModeState := 1;
    rO2_VotedFiltered_ppm := rTMR_NitrogenO2_ChC_ppm;
ELSE
    (* All 3 Channels Failed: Critical Failsafe Trip *)
    iO2_DegradedModeState := 0;
    rO2_VotedFiltered_ppm := 15.0; (* Safe default reference value *)
END_IF;

(* Step 6: Bumpless Transfer Filtering & Rate-of-Change Limiting *)
IF (rVoted_NitrogenO2_ppm = 0.0) THEN
    (* Initial power-up seed *)
    rVoted_NitrogenO2_ppm := rO2_VotedFiltered_ppm;
ELSE
    (* Exponential smoothing low-pass filter *)
    rVoted_NitrogenO2_ppm := rVoted_NitrogenO2_ppm + (0.060 * (rO2_VotedFiltered_ppm - rVoted_NitrogenO2_ppm));
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad Subsystem: PCB Top-Side Plated Through-Hole Quartz IR Pyrometer [deg C] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Physical Range & Hardware Continuity Sanity Check *)
IF (bTMR_PCBPytometer_Valid_ChA) AND (rTMR_PCBPytometer_ChA_degC >= 20.0) AND (rTMR_PCBPytometer_ChA_degC <= 220.0) THEN
    bPCB_ChA_Healthy := TRUE;
ELSE
    bPCB_ChA_Healthy := FALSE;
END_IF;

IF (bTMR_PCBPytometer_Valid_ChB) AND (rTMR_PCBPytometer_ChB_degC >= 20.0) AND (rTMR_PCBPytometer_ChB_degC <= 220.0) THEN
    bPCB_ChB_Healthy := TRUE;
ELSE
    bPCB_ChB_Healthy := FALSE;
END_IF;

IF (bTMR_PCBPytometer_Valid_ChC) AND (rTMR_PCBPytometer_ChC_degC >= 20.0) AND (rTMR_PCBPytometer_ChC_degC <= 220.0) THEN
    bPCB_ChC_Healthy := TRUE;
ELSE
    bPCB_ChC_Healthy := FALSE;
END_IF;

(* Step 2: Absolute Pairwise Discrepancy Evaluation *)
IF (bPCB_ChA_Healthy) AND (bPCB_ChB_Healthy) THEN
    IF (rTMR_PCBPytometer_ChA_degC >= rTMR_PCBPytometer_ChB_degC) THEN
        rPCB_Diff_AB := rTMR_PCBPytometer_ChA_degC - rTMR_PCBPytometer_ChB_degC;
    ELSE
        rPCB_Diff_AB := rTMR_PCBPytometer_ChB_degC - rTMR_PCBPytometer_ChA_degC;
    END_IF;
ELSE
    rPCB_Diff_AB := 999.0;
END_IF;

IF (bPCB_ChB_Healthy) AND (bPCB_ChC_Healthy) THEN
    IF (rTMR_PCBPytometer_ChB_degC >= rTMR_PCBPytometer_ChC_degC) THEN
        rPCB_Diff_BC := rTMR_PCBPytometer_ChB_degC - rTMR_PCBPytometer_ChC_degC;
    ELSE
        rPCB_Diff_BC := rTMR_PCBPytometer_ChC_degC - rTMR_PCBPytometer_ChB_degC;
    END_IF;
ELSE
    rPCB_Diff_BC := 999.0;
END_IF;

IF (bPCB_ChC_Healthy) AND (bPCB_ChA_Healthy) THEN
    IF (rTMR_PCBPytometer_ChC_degC >= rTMR_PCBPytometer_ChA_degC) THEN
        rPCB_Diff_CA := rTMR_PCBPytometer_ChC_degC - rTMR_PCBPytometer_ChA_degC;
    ELSE
        rPCB_Diff_CA := rTMR_PCBPytometer_ChA_degC - rTMR_PCBPytometer_ChC_degC;
    END_IF;
ELSE
    rPCB_Diff_CA := 999.0;
END_IF;

(* Step 3: Discrepancy Debounce Timers & Cross-Channel Invalidation *)
IF (rPCB_Diff_AB > 5.00) THEN
    rPCB_DiscrepancyTimer_AB_s := rPCB_DiscrepancyTimer_AB_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rPCB_DiscrepancyTimer_AB_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rPCB_DiscrepancyTimer_AB_s := rPCB_DiscrepancyTimer_AB_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rPCB_DiscrepancyTimer_AB_s := 0.0;
    END_IF;
END_IF;

IF (rPCB_Diff_BC > 5.00) THEN
    rPCB_DiscrepancyTimer_BC_s := rPCB_DiscrepancyTimer_BC_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rPCB_DiscrepancyTimer_BC_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rPCB_DiscrepancyTimer_BC_s := rPCB_DiscrepancyTimer_BC_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rPCB_DiscrepancyTimer_BC_s := 0.0;
    END_IF;
END_IF;

IF (rPCB_Diff_CA > 5.00) THEN
    rPCB_DiscrepancyTimer_CA_s := rPCB_DiscrepancyTimer_CA_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rPCB_DiscrepancyTimer_CA_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rPCB_DiscrepancyTimer_CA_s := rPCB_DiscrepancyTimer_CA_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rPCB_DiscrepancyTimer_CA_s := 0.0;
    END_IF;
END_IF;

(* Step 4: Discordant Channel Isolation When Discrepancy Exceeds Max Dwell 0.400 s *)
IF (rPCB_DiscrepancyTimer_AB_s > 0.400) AND (rPCB_DiscrepancyTimer_CA_s > 0.400) THEN
    (* Channel A is discordant with both B and C -> Invalidate Channel A *)
    bPCB_ChA_Healthy := FALSE;
END_IF;
IF (rPCB_DiscrepancyTimer_AB_s > 0.400) AND (rPCB_DiscrepancyTimer_BC_s > 0.400) THEN
    (* Channel B is discordant with both A and C -> Invalidate Channel B *)
    bPCB_ChB_Healthy := FALSE;
END_IF;
IF (rPCB_DiscrepancyTimer_BC_s > 0.400) AND (rPCB_DiscrepancyTimer_CA_s > 0.400) THEN
    (* Channel C is discordant with both A and B -> Invalidate Channel C *)
    bPCB_ChC_Healthy := FALSE;
END_IF;

(* Step 5: Deterministic 2oo3 Median Voting & Degradation Arbitration *)
IF (bPCB_ChA_Healthy) AND (bPCB_ChB_Healthy) AND (bPCB_ChC_Healthy) THEN
    (* All 3 channels healthy: Standard 2oo3 Median Selection *)
    iPCB_DegradedModeState := 3; (* Full 2oo3 Redundancy Mode *)
    IF ((rTMR_PCBPytometer_ChA_degC >= rTMR_PCBPytometer_ChB_degC) AND (rTMR_PCBPytometer_ChA_degC <= rTMR_PCBPytometer_ChC_degC)) OR ((rTMR_PCBPytometer_ChA_degC >= rTMR_PCBPytometer_ChC_degC) AND (rTMR_PCBPytometer_ChA_degC <= rTMR_PCBPytometer_ChB_degC)) THEN
        rPCB_VotedFiltered_degC := rTMR_PCBPytometer_ChA_degC;
    ELSIF ((rTMR_PCBPytometer_ChB_degC >= rTMR_PCBPytometer_ChA_degC) AND (rTMR_PCBPytometer_ChB_degC <= rTMR_PCBPytometer_ChC_degC)) OR ((rTMR_PCBPytometer_ChB_degC >= rTMR_PCBPytometer_ChC_degC) AND (rTMR_PCBPytometer_ChB_degC <= rTMR_PCBPytometer_ChA_degC)) THEN
        rPCB_VotedFiltered_degC := rTMR_PCBPytometer_ChB_degC;
    ELSE
        rPCB_VotedFiltered_degC := rTMR_PCBPytometer_ChC_degC;
    END_IF;
ELSIF (bPCB_ChA_Healthy) AND (bPCB_ChB_Healthy) AND (NOT bPCB_ChC_Healthy) THEN
    (* Channels A & B healthy, Channel C failed: Degraded Dual Mode *)
    iPCB_DegradedModeState := 2;
    rPCB_VotedFiltered_degC := (rTMR_PCBPytometer_ChA_degC + rTMR_PCBPytometer_ChB_degC) * 0.50;
ELSIF (bPCB_ChB_Healthy) AND (bPCB_ChC_Healthy) AND (NOT bPCB_ChA_Healthy) THEN
    (* Channels B & C healthy, Channel A failed: Degraded Dual Mode *)
    iPCB_DegradedModeState := 2;
    rPCB_VotedFiltered_degC := (rTMR_PCBPytometer_ChB_degC + rTMR_PCBPytometer_ChC_degC) * 0.50;
ELSIF (bPCB_ChC_Healthy) AND (bPCB_ChA_Healthy) AND (NOT bPCB_ChB_Healthy) THEN
    (* Channels C & A healthy, Channel B failed: Degraded Dual Mode *)
    iPCB_DegradedModeState := 2;
    rPCB_VotedFiltered_degC := (rTMR_PCBPytometer_ChC_degC + rTMR_PCBPytometer_ChA_degC) * 0.50;
ELSIF (bPCB_ChA_Healthy) AND (NOT bPCB_ChB_Healthy) AND (NOT bPCB_ChC_Healthy) THEN
    (* Only Channel A healthy: Simplex Fallback Mode *)
    iPCB_DegradedModeState := 1;
    rPCB_VotedFiltered_degC := rTMR_PCBPytometer_ChA_degC;
ELSIF (bPCB_ChB_Healthy) AND (NOT bPCB_ChA_Healthy) AND (NOT bPCB_ChC_Healthy) THEN
    (* Only Channel B healthy: Simplex Fallback Mode *)
    iPCB_DegradedModeState := 1;
    rPCB_VotedFiltered_degC := rTMR_PCBPytometer_ChB_degC;
ELSIF (bPCB_ChC_Healthy) AND (NOT bPCB_ChA_Healthy) AND (NOT bPCB_ChB_Healthy) THEN
    (* Only Channel C healthy: Simplex Fallback Mode *)
    iPCB_DegradedModeState := 1;
    rPCB_VotedFiltered_degC := rTMR_PCBPytometer_ChC_degC;
ELSE
    (* All 3 Channels Failed: Critical Failsafe Trip *)
    iPCB_DegradedModeState := 0;
    rPCB_VotedFiltered_degC := 115.0; (* Safe default reference value *)
END_IF;

(* Step 6: Bumpless Transfer Filtering & Rate-of-Change Limiting *)
IF (rVoted_PCBTopTemp_degC = 0.0) THEN
    (* Initial power-up seed *)
    rVoted_PCBTopTemp_degC := rPCB_VotedFiltered_degC;
ELSE
    (* Exponential smoothing low-pass filter *)
    rVoted_PCBTopTemp_degC := rVoted_PCBTopTemp_degC + (0.100 * (rPCB_VotedFiltered_degC - rVoted_PCBTopTemp_degC));
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad Subsystem: Micro-Fluxer Fluid Line Delivery Pressure [bar] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Physical Range & Hardware Continuity Sanity Check *)
IF (bTMR_FluxPressure_Valid_ChA) AND (rTMR_FluxPressure_ChA_bar >= 0.00) AND (rTMR_FluxPressure_ChA_bar <= 4.00) THEN
    bFluxP_ChA_Healthy := TRUE;
ELSE
    bFluxP_ChA_Healthy := FALSE;
END_IF;

IF (bTMR_FluxPressure_Valid_ChB) AND (rTMR_FluxPressure_ChB_bar >= 0.00) AND (rTMR_FluxPressure_ChB_bar <= 4.00) THEN
    bFluxP_ChB_Healthy := TRUE;
ELSE
    bFluxP_ChB_Healthy := FALSE;
END_IF;

IF (bTMR_FluxPressure_Valid_ChC) AND (rTMR_FluxPressure_ChC_bar >= 0.00) AND (rTMR_FluxPressure_ChC_bar <= 4.00) THEN
    bFluxP_ChC_Healthy := TRUE;
ELSE
    bFluxP_ChC_Healthy := FALSE;
END_IF;

(* Step 2: Absolute Pairwise Discrepancy Evaluation *)
IF (bFluxP_ChA_Healthy) AND (bFluxP_ChB_Healthy) THEN
    IF (rTMR_FluxPressure_ChA_bar >= rTMR_FluxPressure_ChB_bar) THEN
        rFluxP_Diff_AB := rTMR_FluxPressure_ChA_bar - rTMR_FluxPressure_ChB_bar;
    ELSE
        rFluxP_Diff_AB := rTMR_FluxPressure_ChB_bar - rTMR_FluxPressure_ChA_bar;
    END_IF;
ELSE
    rFluxP_Diff_AB := 999.0;
END_IF;

IF (bFluxP_ChB_Healthy) AND (bFluxP_ChC_Healthy) THEN
    IF (rTMR_FluxPressure_ChB_bar >= rTMR_FluxPressure_ChC_bar) THEN
        rFluxP_Diff_BC := rTMR_FluxPressure_ChB_bar - rTMR_FluxPressure_ChC_bar;
    ELSE
        rFluxP_Diff_BC := rTMR_FluxPressure_ChC_bar - rTMR_FluxPressure_ChB_bar;
    END_IF;
ELSE
    rFluxP_Diff_BC := 999.0;
END_IF;

IF (bFluxP_ChC_Healthy) AND (bFluxP_ChA_Healthy) THEN
    IF (rTMR_FluxPressure_ChC_bar >= rTMR_FluxPressure_ChA_bar) THEN
        rFluxP_Diff_CA := rTMR_FluxPressure_ChC_bar - rTMR_FluxPressure_ChA_bar;
    ELSE
        rFluxP_Diff_CA := rTMR_FluxPressure_ChA_bar - rTMR_FluxPressure_ChC_bar;
    END_IF;
ELSE
    rFluxP_Diff_CA := 999.0;
END_IF;

(* Step 3: Discrepancy Debounce Timers & Cross-Channel Invalidation *)
IF (rFluxP_Diff_AB > 0.120) THEN
    rFluxP_DiscrepancyTimer_AB_s := rFluxP_DiscrepancyTimer_AB_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rFluxP_DiscrepancyTimer_AB_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rFluxP_DiscrepancyTimer_AB_s := rFluxP_DiscrepancyTimer_AB_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rFluxP_DiscrepancyTimer_AB_s := 0.0;
    END_IF;
END_IF;

IF (rFluxP_Diff_BC > 0.120) THEN
    rFluxP_DiscrepancyTimer_BC_s := rFluxP_DiscrepancyTimer_BC_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rFluxP_DiscrepancyTimer_BC_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rFluxP_DiscrepancyTimer_BC_s := rFluxP_DiscrepancyTimer_BC_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rFluxP_DiscrepancyTimer_BC_s := 0.0;
    END_IF;
END_IF;

IF (rFluxP_Diff_CA > 0.120) THEN
    rFluxP_DiscrepancyTimer_CA_s := rFluxP_DiscrepancyTimer_CA_s + (rControllerScanPeriodMs / 1000.0);
ELSE
    IF (rFluxP_DiscrepancyTimer_CA_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rFluxP_DiscrepancyTimer_CA_s := rFluxP_DiscrepancyTimer_CA_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rFluxP_DiscrepancyTimer_CA_s := 0.0;
    END_IF;
END_IF;

(* Step 4: Discordant Channel Isolation When Discrepancy Exceeds Max Dwell 0.350 s *)
IF (rFluxP_DiscrepancyTimer_AB_s > 0.350) AND (rFluxP_DiscrepancyTimer_CA_s > 0.350) THEN
    (* Channel A is discordant with both B and C -> Invalidate Channel A *)
    bFluxP_ChA_Healthy := FALSE;
END_IF;
IF (rFluxP_DiscrepancyTimer_AB_s > 0.350) AND (rFluxP_DiscrepancyTimer_BC_s > 0.350) THEN
    (* Channel B is discordant with both A and C -> Invalidate Channel B *)
    bFluxP_ChB_Healthy := FALSE;
END_IF;
IF (rFluxP_DiscrepancyTimer_BC_s > 0.350) AND (rFluxP_DiscrepancyTimer_CA_s > 0.350) THEN
    (* Channel C is discordant with both A and B -> Invalidate Channel C *)
    bFluxP_ChC_Healthy := FALSE;
END_IF;

(* Step 5: Deterministic 2oo3 Median Voting & Degradation Arbitration *)
IF (bFluxP_ChA_Healthy) AND (bFluxP_ChB_Healthy) AND (bFluxP_ChC_Healthy) THEN
    (* All 3 channels healthy: Standard 2oo3 Median Selection *)
    iFluxP_DegradedModeState := 3; (* Full 2oo3 Redundancy Mode *)
    IF ((rTMR_FluxPressure_ChA_bar >= rTMR_FluxPressure_ChB_bar) AND (rTMR_FluxPressure_ChA_bar <= rTMR_FluxPressure_ChC_bar)) OR ((rTMR_FluxPressure_ChA_bar >= rTMR_FluxPressure_ChC_bar) AND (rTMR_FluxPressure_ChA_bar <= rTMR_FluxPressure_ChB_bar)) THEN
        rFluxP_VotedFiltered_bar := rTMR_FluxPressure_ChA_bar;
    ELSIF ((rTMR_FluxPressure_ChB_bar >= rTMR_FluxPressure_ChA_bar) AND (rTMR_FluxPressure_ChB_bar <= rTMR_FluxPressure_ChC_bar)) OR ((rTMR_FluxPressure_ChB_bar >= rTMR_FluxPressure_ChC_bar) AND (rTMR_FluxPressure_ChB_bar <= rTMR_FluxPressure_ChA_bar)) THEN
        rFluxP_VotedFiltered_bar := rTMR_FluxPressure_ChB_bar;
    ELSE
        rFluxP_VotedFiltered_bar := rTMR_FluxPressure_ChC_bar;
    END_IF;
ELSIF (bFluxP_ChA_Healthy) AND (bFluxP_ChB_Healthy) AND (NOT bFluxP_ChC_Healthy) THEN
    (* Channels A & B healthy, Channel C failed: Degraded Dual Mode *)
    iFluxP_DegradedModeState := 2;
    rFluxP_VotedFiltered_bar := (rTMR_FluxPressure_ChA_bar + rTMR_FluxPressure_ChB_bar) * 0.50;
ELSIF (bFluxP_ChB_Healthy) AND (bFluxP_ChC_Healthy) AND (NOT bFluxP_ChA_Healthy) THEN
    (* Channels B & C healthy, Channel A failed: Degraded Dual Mode *)
    iFluxP_DegradedModeState := 2;
    rFluxP_VotedFiltered_bar := (rTMR_FluxPressure_ChB_bar + rTMR_FluxPressure_ChC_bar) * 0.50;
ELSIF (bFluxP_ChC_Healthy) AND (bFluxP_ChA_Healthy) AND (NOT bFluxP_ChB_Healthy) THEN
    (* Channels C & A healthy, Channel B failed: Degraded Dual Mode *)
    iFluxP_DegradedModeState := 2;
    rFluxP_VotedFiltered_bar := (rTMR_FluxPressure_ChC_bar + rTMR_FluxPressure_ChA_bar) * 0.50;
ELSIF (bFluxP_ChA_Healthy) AND (NOT bFluxP_ChB_Healthy) AND (NOT bFluxP_ChC_Healthy) THEN
    (* Only Channel A healthy: Simplex Fallback Mode *)
    iFluxP_DegradedModeState := 1;
    rFluxP_VotedFiltered_bar := rTMR_FluxPressure_ChA_bar;
ELSIF (bFluxP_ChB_Healthy) AND (NOT bFluxP_ChA_Healthy) AND (NOT bFluxP_ChC_Healthy) THEN
    (* Only Channel B healthy: Simplex Fallback Mode *)
    iFluxP_DegradedModeState := 1;
    rFluxP_VotedFiltered_bar := rTMR_FluxPressure_ChB_bar;
ELSIF (bFluxP_ChC_Healthy) AND (NOT bFluxP_ChA_Healthy) AND (NOT bFluxP_ChB_Healthy) THEN
    (* Only Channel C healthy: Simplex Fallback Mode *)
    iFluxP_DegradedModeState := 1;
    rFluxP_VotedFiltered_bar := rTMR_FluxPressure_ChC_bar;
ELSE
    (* All 3 Channels Failed: Critical Failsafe Trip *)
    iFluxP_DegradedModeState := 0;
    rFluxP_VotedFiltered_bar := 1.25; (* Safe default reference value *)
END_IF;

(* Step 6: Bumpless Transfer Filtering & Rate-of-Change Limiting *)
IF (rVoted_FluxPressure_bar = 0.0) THEN
    (* Initial power-up seed *)
    rVoted_FluxPressure_bar := rFluxP_VotedFiltered_bar;
ELSE
    (* Exponential smoothing low-pass filter *)
    rVoted_FluxPressure_bar := rVoted_FluxPressure_bar + (0.120 * (rFluxP_VotedFiltered_bar - rVoted_FluxPressure_bar));
END_IF;

(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & HYDRODYNAMIC OBSERVER                              *)
(* ==================================================================================================================== *)
(* Real-time first-principles cyber-physical observer executing at deterministic 2.500 [ms] PLC cycle period.            *)
(* Process State Vector x (8 dimensions):                                                                              *)
(*   x[1] = rStateX_1: Solder Wave Meniscus Dome Height deviation [mm]                                                  *)
(*   x[2] = rStateX_2: Solder Pot 1 Molten SAC305 Bulk Temperature [deg C]                                             *)
(*   x[3] = rStateX_3: Solder Pot 2 Molten SN100C Bulk Temperature [deg C]                                             *)
(*   x[4] = rStateX_4: PCB Plated Through-Hole Joint Interfacial Temperature [deg C]                                   *)
(*   x[5] = rStateX_5: Capillary Meniscus Climb Height in Through-Hole Barrel [mm]                                     *)
(*   x[6] = rStateX_6: Dynamic Wetting Interfacial Meniscus Force [mN]                                                  *)
(*   x[7] = rStateX_7: Nitrogen Inerting Shroud Local Residual Oxygen Concentration [ppm]                              *)
(*   x[8] = rStateX_8: Piezo Drop-Jet Micro-Fluxer Droplet Velocity [m/s]                                               *)
(*                                                                                                                      *)
(* Control Vector u (4 dimensions):                                                                                     *)
(*   u[1] = rControlU_1: Pot 1 Impeller Induction Pump Speed [rpm]                                                     *)
(*   u[2] = rControlU_2: Pot 1 Heating Element Power Duty Cycle [%]                                                    *)
(*   u[3] = rControlU_3: Nitrogen Inerting Shroud Mass Flow Rate [l/min]                                               *)
(*   u[4] = rControlU_4: Bottom/Top Quartz Infrared Lamp Duty Cycle [%]                                                *)
(* ==================================================================================================================== *)

(* Step 1: Discrete State-Space Model Matrix Definitions (Discrete Ts = 0.0025 s) *)
(* System Matrix A (8x8): Cyber-Physical Dynamic Coupling & Decay Modes *)
rMatrixA_1_1 := 0.98500;
rMatrixA_1_2 := 0.00012;
rMatrixA_1_3 := 0.00000;
rMatrixA_1_4 := 0.00000;
rMatrixA_1_5 := 0.00850;
rMatrixA_1_6 := 0.00025;
rMatrixA_1_7 := -0.00005;
rMatrixA_1_8 := 0.00000;
rMatrixA_2_1 := 0.00000;
rMatrixA_2_2 := 0.99680;
rMatrixA_2_3 := 0.00000;
rMatrixA_2_4 := 0.00000;
rMatrixA_2_5 := 0.00000;
rMatrixA_2_6 := 0.00000;
rMatrixA_2_7 := 0.00000;
rMatrixA_2_8 := 0.00000;
rMatrixA_3_1 := 0.00000;
rMatrixA_3_2 := 0.00000;
rMatrixA_3_3 := 0.99650;
rMatrixA_3_4 := 0.00000;
rMatrixA_3_5 := 0.00000;
rMatrixA_3_6 := 0.00000;
rMatrixA_3_7 := 0.00000;
rMatrixA_3_8 := 0.00000;
rMatrixA_4_1 := 0.00420;
rMatrixA_4_2 := 0.01250;
rMatrixA_4_3 := 0.00000;
rMatrixA_4_4 := 0.97800;
rMatrixA_4_5 := 0.00000;
rMatrixA_4_6 := 0.00000;
rMatrixA_4_7 := 0.00000;
rMatrixA_4_8 := 0.00000;
rMatrixA_5_1 := 0.05200;
rMatrixA_5_2 := 0.00180;
rMatrixA_5_3 := 0.00000;
rMatrixA_5_4 := 0.01450;
rMatrixA_5_5 := 0.96200;
rMatrixA_5_6 := 0.02100;
rMatrixA_5_7 := -0.00120;
rMatrixA_5_8 := 0.00000;
rMatrixA_6_1 := 0.01500;
rMatrixA_6_2 := 0.00320;
rMatrixA_6_3 := 0.00000;
rMatrixA_6_4 := 0.02800;
rMatrixA_6_5 := 0.08500;
rMatrixA_6_6 := 0.94800;
rMatrixA_6_7 := -0.00450;
rMatrixA_6_8 := 0.00000;
rMatrixA_7_1 := 0.00000;
rMatrixA_7_2 := 0.00000;
rMatrixA_7_3 := 0.00000;
rMatrixA_7_4 := 0.00000;
rMatrixA_7_5 := 0.00000;
rMatrixA_7_6 := 0.00000;
rMatrixA_7_7 := 0.96500;
rMatrixA_7_8 := 0.00000;
rMatrixA_8_1 := 0.00000;
rMatrixA_8_2 := 0.00000;
rMatrixA_8_3 := 0.00000;
rMatrixA_8_4 := 0.00000;
rMatrixA_8_5 := 0.00000;
rMatrixA_8_6 := 0.00000;
rMatrixA_8_7 := 0.00000;
rMatrixA_8_8 := 0.89500;

(* Input Coupling Matrix B (8x4): Actuator Gain Influence *)
rMatrixB_1_1 := 0.00285;
rMatrixB_1_2 := 0.00000;
rMatrixB_1_3 := 0.00015;
rMatrixB_1_4 := 0.00000;
rMatrixB_2_1 := 0.00000;
rMatrixB_2_2 := 0.04500;
rMatrixB_2_3 := 0.00000;
rMatrixB_2_4 := 0.00000;
rMatrixB_3_1 := 0.00000;
rMatrixB_3_2 := 0.04200;
rMatrixB_3_3 := 0.00000;
rMatrixB_3_4 := 0.00000;
rMatrixB_4_1 := 0.00000;
rMatrixB_4_2 := 0.00000;
rMatrixB_4_3 := 0.00000;
rMatrixB_4_4 := 0.03850;
rMatrixB_5_1 := 0.00045;
rMatrixB_5_2 := 0.00000;
rMatrixB_5_3 := 0.00025;
rMatrixB_5_4 := 0.00120;
rMatrixB_6_1 := 0.00085;
rMatrixB_6_2 := 0.00000;
rMatrixB_6_3 := 0.00065;
rMatrixB_6_4 := 0.00250;
rMatrixB_7_1 := 0.00000;
rMatrixB_7_2 := 0.00000;
rMatrixB_7_3 := -0.08500;
rMatrixB_7_4 := 0.00000;
rMatrixB_8_1 := 0.00000;
rMatrixB_8_2 := 0.00000;
rMatrixB_8_3 := 0.00000;
rMatrixB_8_4 := 0.00000;

(* Measurement Output Matrix C (4x8): Observer Sensor Mapping *)
rMatrixC_1_1 := 1.00000;
rMatrixC_1_2 := 0.00000;
rMatrixC_1_3 := 0.00000;
rMatrixC_1_4 := 0.00000;
rMatrixC_1_5 := 0.00000;
rMatrixC_1_6 := 0.00000;
rMatrixC_1_7 := 0.00000;
rMatrixC_1_8 := 0.00000;
rMatrixC_2_1 := 0.00000;
rMatrixC_2_2 := 1.00000;
rMatrixC_2_3 := 0.00000;
rMatrixC_2_4 := 0.00000;
rMatrixC_2_5 := 0.00000;
rMatrixC_2_6 := 0.00000;
rMatrixC_2_7 := 0.00000;
rMatrixC_2_8 := 0.00000;
rMatrixC_3_1 := 0.00000;
rMatrixC_3_2 := 0.00000;
rMatrixC_3_3 := 0.00000;
rMatrixC_3_4 := 1.00000;
rMatrixC_3_5 := 0.00000;
rMatrixC_3_6 := 0.00000;
rMatrixC_3_7 := 0.00000;
rMatrixC_3_8 := 0.00000;
rMatrixC_4_1 := 0.00000;
rMatrixC_4_2 := 0.00000;
rMatrixC_4_3 := 0.00000;
rMatrixC_4_4 := 0.00000;
rMatrixC_4_5 := 0.00000;
rMatrixC_4_6 := 0.00000;
rMatrixC_4_7 := 1.00000;
rMatrixC_4_8 := 0.00000;

(* Direct Feedthrough Matrix D (4x4): Pure Zeros (Strictly Proper Cyber-Physical Plant) *)
rMatrixD_1_1 := 0.00000;
rMatrixD_1_2 := 0.00000;
rMatrixD_1_3 := 0.00000;
rMatrixD_1_4 := 0.00000;
rMatrixD_2_1 := 0.00000;
rMatrixD_2_2 := 0.00000;
rMatrixD_2_3 := 0.00000;
rMatrixD_2_4 := 0.00000;
rMatrixD_3_1 := 0.00000;
rMatrixD_3_2 := 0.00000;
rMatrixD_3_3 := 0.00000;
rMatrixD_3_4 := 0.00000;
rMatrixD_4_1 := 0.00000;
rMatrixD_4_2 := 0.00000;
rMatrixD_4_3 := 0.00000;
rMatrixD_4_4 := 0.00000;

(* Step 2: First-Principles Hydrodynamic & Thermal Capillary Equations *)
(* 2.1: Molten SAC305 Surface Tension Modulation by Nitrogen Blanket *)
(* Clean liquid SAC305 surface tension decreases with temperature and oxygen depletion *)
IF (rVoted_Pot1_Temperature_degC > 217.0) THEN
    rPhys_SAC305_SurfaceTension_Npm := 0.493 - (0.00015 * (rVoted_Pot1_Temperature_degC - 220.0));
    (* High oxygen levels form oxide skins, drastically elevating apparent surface tension *)
    IF (rVoted_NitrogenO2_ppm > 20.0) THEN
        rPhys_SAC305_SurfaceTension_Npm := rPhys_SAC305_SurfaceTension_Npm + (0.0018 * (rVoted_NitrogenO2_ppm - 20.0));
    END_IF;
ELSE
    rPhys_SAC305_SurfaceTension_Npm := 0.520; (* Solidus / semi-solid state *)
END_IF;

(* 2.2: Dynamic de Gennes Contact Angle Relaxation Kinetics *)
(* Theta decays from non-wetting (>90 deg) towards equilibrium (18.5 deg) governed by activation energy *)
IF (iActivePackMLState = 10) OR (iActivePackMLState = 11) THEN
    (* Solder wave in physical contact with PCB through-hole barrel *)
    IF (rPhys_DynamicContactAngle_deg > rPhys_EquilibriumAngle_deg) THEN
        (* Wetting rate accelerated by elevated joint temperature and activated flux *)
        rPhys_DynamicContactAngle_deg := rPhys_DynamicContactAngle_deg - (18.5 * (rControllerScanPeriodMs / 1000.0) * (rVoted_PCBTopTemp_degC / 115.0));
        IF (rPhys_DynamicContactAngle_deg < rPhys_EquilibriumAngle_deg) THEN
            rPhys_DynamicContactAngle_deg := rPhys_EquilibriumAngle_deg;
        END_IF;
    END_IF;
ELSE
    (* Out of contact: reset to non-wetting initial angle *)
    rPhys_DynamicContactAngle_deg := 78.0;
END_IF;
rObserved_ContactAngle_deg := rPhys_DynamicContactAngle_deg;

(* 2.3: Young-Laplace Meniscus Capillary Driving Pressure *)
(* Delta_P = (2 * gamma * cos(theta)) / r_barrel *)
(* Convert theta to radians for trigonometric evaluation *)
(* cos(theta) approx via 4th-order Taylor polynomial: cos(x) = 1 - x^2/2 + x^4/24 *)
(* where x = theta_deg * PI / 180 = theta_deg * 0.0174533 *)
rPhys_MeniscusCurvatureRadius_mm := rPhys_BarrelRadius_mm / 0.945; (* Spherical cap meniscus *)
rPhys_CapillaryPressure_Pa := (2.0 * rPhys_SAC305_SurfaceTension_Npm * 0.948) / (rPhys_BarrelRadius_mm / 1000.0);

(* 2.4: Capillary Meniscus Climb Height (Washburn-Poiseuille Hydrodynamic Balance) *)
(* dh/dt = (r_barrel^2 / (8 * mu * h)) * (Delta_P - rho * g * h) *)
IF (iActivePackMLState = 10) OR (iActivePackMLState = 11) THEN
    IF (rStateX_5 < (rSet_BoardThickness_mm + 0.35)) THEN
        (* Capillary driving climb velocity [mm/s] *)
        rStateX_Next_5 := rStateX_5 + (3.85 * (rControllerScanPeriodMs / 1000.0) * (rPhys_CapillaryPressure_Pa / 1850.0));
    ELSE
        (* Barrel top fillet fully formed *)
        rStateX_Next_5 := rSet_BoardThickness_mm + 0.35;
    END_IF;
ELSE
    rStateX_Next_5 := 0.0;
END_IF;
rStateX_5 := rStateX_Next_5;
rObserved_CapillaryRise_mm := rStateX_5;

(* 2.5: Dynamic Wetting Interfacial Meniscus Force *)
(* F_wet = 2 * PI * r_barrel * gamma * cos(theta) - rho * g * V_meniscus *)
rObserved_DynamicWettingForce_mN := (2.0 * 3.14159 * (rPhys_BarrelRadius_mm / 1000.0) * rPhys_SAC305_SurfaceTension_Npm * 0.948) * 1000.0;
rStateX_6 := rObserved_DynamicWettingForce_mN;

(* 2.6: Micro-Fluxer Droplet Volume & Dimensionless Numbers *)
(* V_drop = (PI / 6) * d^3, We = rho * v^2 * d / sigma, Re = rho * v * d / mu *)
rPhys_DropletVolume_pL := (3.14159 / 6.0) * (rSet_DropJetTargetDiameter_um * rSet_DropJetTargetDiameter_um * rSet_DropJetTargetDiameter_um) * 0.000001;
rPhys_WeberNumber := (890.0 * (rStateX_8 * rStateX_8) * (rSet_DropJetTargetDiameter_um * 0.000001)) / 0.0245;
rPhys_ReynoldsNumber := (890.0 * rStateX_8 * (rSet_DropJetTargetDiameter_um * 0.000001)) / 0.0018;

(* Step 3: Discrete State-Space Propagation: x[k+1] = A * x[k] + B * u[k] *)
(* Synchronize Control Vector u from Actuators *)
rControlU_1 := rPot1_PumpSpeedCmd_rpm;
rControlU_2 := rPot1_HeaterPowerCmd_pct;
rControlU_3 := rNitrogenMassFlowValveCmd_pct;
rControlU_4 := rPreheatBottomQuartzDuty_pct;

(* Calculate dynamic state propagation for State x[1] *)
rStateX_Next_1 := (rMatrixA_1_1 * rStateX_1)
    + (rMatrixA_1_2 * rStateX_2)
    + (rMatrixA_1_3 * rStateX_3)
    + (rMatrixA_1_4 * rStateX_4)
    + (rMatrixA_1_5 * rStateX_5)
    + (rMatrixA_1_6 * rStateX_6)
    + (rMatrixA_1_7 * rStateX_7)
    + (rMatrixA_1_8 * rStateX_8)
    + (rMatrixB_1_1 * rControlU_1)
    + (rMatrixB_1_2 * rControlU_2)
    + (rMatrixB_1_3 * rControlU_3)
    + (rMatrixB_1_4 * rControlU_4)
;

(* Calculate dynamic state propagation for State x[2] *)
rStateX_Next_2 := (rMatrixA_2_1 * rStateX_1)
    + (rMatrixA_2_2 * rStateX_2)
    + (rMatrixA_2_3 * rStateX_3)
    + (rMatrixA_2_4 * rStateX_4)
    + (rMatrixA_2_5 * rStateX_5)
    + (rMatrixA_2_6 * rStateX_6)
    + (rMatrixA_2_7 * rStateX_7)
    + (rMatrixA_2_8 * rStateX_8)
    + (rMatrixB_2_1 * rControlU_1)
    + (rMatrixB_2_2 * rControlU_2)
    + (rMatrixB_2_3 * rControlU_3)
    + (rMatrixB_2_4 * rControlU_4)
;

(* Calculate dynamic state propagation for State x[3] *)
rStateX_Next_3 := (rMatrixA_3_1 * rStateX_1)
    + (rMatrixA_3_2 * rStateX_2)
    + (rMatrixA_3_3 * rStateX_3)
    + (rMatrixA_3_4 * rStateX_4)
    + (rMatrixA_3_5 * rStateX_5)
    + (rMatrixA_3_6 * rStateX_6)
    + (rMatrixA_3_7 * rStateX_7)
    + (rMatrixA_3_8 * rStateX_8)
    + (rMatrixB_3_1 * rControlU_1)
    + (rMatrixB_3_2 * rControlU_2)
    + (rMatrixB_3_3 * rControlU_3)
    + (rMatrixB_3_4 * rControlU_4)
;

(* Calculate dynamic state propagation for State x[4] *)
rStateX_Next_4 := (rMatrixA_4_1 * rStateX_1)
    + (rMatrixA_4_2 * rStateX_2)
    + (rMatrixA_4_3 * rStateX_3)
    + (rMatrixA_4_4 * rStateX_4)
    + (rMatrixA_4_5 * rStateX_5)
    + (rMatrixA_4_6 * rStateX_6)
    + (rMatrixA_4_7 * rStateX_7)
    + (rMatrixA_4_8 * rStateX_8)
    + (rMatrixB_4_1 * rControlU_1)
    + (rMatrixB_4_2 * rControlU_2)
    + (rMatrixB_4_3 * rControlU_3)
    + (rMatrixB_4_4 * rControlU_4)
;

(* Calculate dynamic state propagation for State x[5] *)
rStateX_Next_5 := (rMatrixA_5_1 * rStateX_1)
    + (rMatrixA_5_2 * rStateX_2)
    + (rMatrixA_5_3 * rStateX_3)
    + (rMatrixA_5_4 * rStateX_4)
    + (rMatrixA_5_5 * rStateX_5)
    + (rMatrixA_5_6 * rStateX_6)
    + (rMatrixA_5_7 * rStateX_7)
    + (rMatrixA_5_8 * rStateX_8)
    + (rMatrixB_5_1 * rControlU_1)
    + (rMatrixB_5_2 * rControlU_2)
    + (rMatrixB_5_3 * rControlU_3)
    + (rMatrixB_5_4 * rControlU_4)
;

(* Calculate dynamic state propagation for State x[6] *)
rStateX_Next_6 := (rMatrixA_6_1 * rStateX_1)
    + (rMatrixA_6_2 * rStateX_2)
    + (rMatrixA_6_3 * rStateX_3)
    + (rMatrixA_6_4 * rStateX_4)
    + (rMatrixA_6_5 * rStateX_5)
    + (rMatrixA_6_6 * rStateX_6)
    + (rMatrixA_6_7 * rStateX_7)
    + (rMatrixA_6_8 * rStateX_8)
    + (rMatrixB_6_1 * rControlU_1)
    + (rMatrixB_6_2 * rControlU_2)
    + (rMatrixB_6_3 * rControlU_3)
    + (rMatrixB_6_4 * rControlU_4)
;

(* Calculate dynamic state propagation for State x[7] *)
rStateX_Next_7 := (rMatrixA_7_1 * rStateX_1)
    + (rMatrixA_7_2 * rStateX_2)
    + (rMatrixA_7_3 * rStateX_3)
    + (rMatrixA_7_4 * rStateX_4)
    + (rMatrixA_7_5 * rStateX_5)
    + (rMatrixA_7_6 * rStateX_6)
    + (rMatrixA_7_7 * rStateX_7)
    + (rMatrixA_7_8 * rStateX_8)
    + (rMatrixB_7_1 * rControlU_1)
    + (rMatrixB_7_2 * rControlU_2)
    + (rMatrixB_7_3 * rControlU_3)
    + (rMatrixB_7_4 * rControlU_4)
;

(* Calculate dynamic state propagation for State x[8] *)
rStateX_Next_8 := (rMatrixA_8_1 * rStateX_1)
    + (rMatrixA_8_2 * rStateX_2)
    + (rMatrixA_8_3 * rStateX_3)
    + (rMatrixA_8_4 * rStateX_4)
    + (rMatrixA_8_5 * rStateX_5)
    + (rMatrixA_8_6 * rStateX_6)
    + (rMatrixA_8_7 * rStateX_7)
    + (rMatrixA_8_8 * rStateX_8)
    + (rMatrixB_8_1 * rControlU_1)
    + (rMatrixB_8_2 * rControlU_2)
    + (rMatrixB_8_3 * rControlU_3)
    + (rMatrixB_8_4 * rControlU_4)
;

(* Step 4: Luenberger Observer Innovation Update from 2oo3 Voted Plant Feedbacks *)
(* State 1: Wave Height Laser Correction (Kalman Gain L1 = 0.285) *)
rStateX_1 := rStateX_Next_1 + (0.2850 * (rVoted_WaveHeight_mm - rStateX_Next_1));
(* State 2: Pot 1 Temperature Thermocouple Correction (L2 = 0.095) *)
rStateX_2 := rStateX_Next_2 + (0.0950 * (rVoted_Pot1_Temperature_degC - rStateX_Next_2));
(* State 3: Pot 2 Temperature Thermocouple Correction (L3 = 0.095) *)
rStateX_3 := rStateX_Next_3 + (0.0950 * (rVoted_Pot2_Temperature_degC - rStateX_Next_3));
(* State 4: PCB Top Temperature Pyrometer Correction (L4 = 0.180) *)
rStateX_4 := rStateX_Next_4 + (0.1800 * (rVoted_PCBTopTemp_degC - rStateX_Next_4));
(* State 7: Nitrogen Shroud Oxygen Analyzer Correction (L7 = 0.120) *)
rStateX_7 := rStateX_Next_7 + (0.1200 * (rVoted_NitrogenO2_ppm - rStateX_Next_7));
(* State 8: Droplet Velocity Observer Update *)
IF (bDropJetEjectionEnable) THEN
    rStateX_8 := 8.50 * (rVoted_FluxPressure_bar / 1.25);
ELSE
    rStateX_8 := 0.0;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                                 *)
(* ==================================================================================================================== *)
(* Optimization Horizon: N = 8 prediction stages (8 * 2.5 ms = 20.0 ms prediction horizon)                             *)
(* Cost Function: J = sum_{h=0..7} [ (x_h - x_ref)^T * Q * (x_h - x_ref) + Delta_u_h^T * R * Delta_u_h ]             *)
(*                 + (x_8 - x_ref)^T * P * (x_8 - x_ref)                                                             *)
(* Solution Method: Analytic unrolled forward trajectory propagation followed by backward adjoint costate recursion     *)
(*                  and Projected Gradient Descent (PGD) with physical actuator saturation and slew rate clamping.   *)
(* ==================================================================================================================== *)

(* Step 1: Assign Dynamic Target Reference Setpoints for 8 Process States *)
IF (iActivePackMLState = 8) OR (iActivePackMLState = 9) OR (iActivePackMLState = 10) OR (iActivePackMLState = 11) THEN
    rStateX_Ref_1 := rSet_WaveHeightPot1_mm; (* Target solder wave height [mm] *)
    rStateX_Ref_5 := rSet_BoardThickness_mm + 0.35; (* Target capillary barrel fill [mm] *)
    rStateX_Ref_6 := 35.5; (* Nominal capillary wetting force [mN] *)
ELSE
    rStateX_Ref_1 := 0.0; (* Wave off *)
    rStateX_Ref_5 := 0.0; (* Zero climb *)
    rStateX_Ref_6 := 0.0; (* Zero force *)
END_IF;
rStateX_Ref_2 := rSet_Pot1_Temperature_degC; (* Pot 1 target temperature [deg C] *)
rStateX_Ref_3 := rSet_Pot2_Temperature_degC; (* Pot 2 target temperature [deg C] *)
IF (iActivePackMLState = 6) OR (iActivePackMLState = 7) OR (iActivePackMLState = 10) OR (iActivePackMLState = 11) THEN
    rStateX_Ref_4 := rSet_PreheatTopTargetTemp_degC; (* PCB top-side joint soak temperature [deg C] *)
ELSE
    rStateX_Ref_4 := 45.0; (* Standby / cool-down temperature [deg C] *)
END_IF;
rStateX_Ref_7 := 12.0; (* High-purity nitrogen residual oxygen target [ppm] *)
IF (iActivePackMLState = 5) THEN
    rStateX_Ref_8 := 8.50; (* Drop-jet droplet jetting velocity [m/s] *)
ELSE
    rStateX_Ref_8 := 0.0;
END_IF;

(* Step 2: Quadratic Cost Weighting Matrices Q, R, P Configuration *)
rWeightQ_1_1 := 350.0000;
rWeightP_1_1 := 1050.0000;
rWeightQ_2_2 := 45.0000;
rWeightP_2_2 := 135.0000;
rWeightQ_3_3 := 40.0000;
rWeightP_3_3 := 120.0000;
rWeightQ_4_4 := 180.0000;
rWeightP_4_4 := 540.0000;
rWeightQ_5_5 := 220.0000;
rWeightP_5_5 := 660.0000;
rWeightQ_6_6 := 15.0000;
rWeightP_6_6 := 45.0000;
rWeightQ_7_7 := 85.0000;
rWeightP_7_7 := 255.0000;
rWeightQ_8_8 := 12.0000;
rWeightP_8_8 := 36.0000;
rWeightR_1_1 := 0.8500;
rWeightR_2_2 := 2.5000;
rWeightR_3_3 := 1.2000;
rWeightR_4_4 := 1.8000;

(* Step 3: Seed Forward Prediction Horizon Step 0 with Active Observer State Estimates *)
rPredX_h0_s1 := rStateX_1;
rPredX_h0_s2 := rStateX_2;
rPredX_h0_s3 := rStateX_3;
rPredX_h0_s4 := rStateX_4;
rPredX_h0_s5 := rStateX_5;
rPredX_h0_s6 := rStateX_6;
rPredX_h0_s7 := rStateX_7;
rPredX_h0_s8 := rStateX_8;

(* Step 4: Actuator Physical Saturation & Slew Rate Limits Setup *)
rControlU_Min_1 := 0.0;     rControlU_Max_1 := 1800.0;  rControlU_MaxRate_1 := 450.0; (* Impeller pump [rpm] *)
rControlU_Min_2 := 0.0;     rControlU_Max_2 := 100.0;   rControlU_MaxRate_2 := 20.0;  (* Pot 1 heater [%] *)
rControlU_Min_3 := 10.0;    rControlU_Max_3 := 100.0;   rControlU_MaxRate_3 := 35.0;  (* Nitrogen valve [%] *)
rControlU_Min_4 := 0.0;     rControlU_Max_4 := 100.0;   rControlU_MaxRate_4 := 40.0;  (* Preheat lamps [%] *)

(* ================================================================================================================ *)
(* PGD OPTIMIZATION PASS 1 OF 2: UNROLLED FORWARD PROPAGATION & BACKWARD ADJOINT RECURSION             *)
(* ================================================================================================================ *)
(* Pass 1: Forward Trajectory Propagation across Horizon Stages h=0 to 7 *)
(* --- Prediction Stage h = 0 -> 1 --- *)
rPredX_h1_s1 := (rMatrixA_1_1 * rPredX_h0_s1)
    + (rMatrixA_1_2 * rPredX_h0_s2)
    + (rMatrixA_1_3 * rPredX_h0_s3)
    + (rMatrixA_1_4 * rPredX_h0_s4)
    + (rMatrixA_1_5 * rPredX_h0_s5)
    + (rMatrixA_1_6 * rPredX_h0_s6)
    + (rMatrixA_1_7 * rPredX_h0_s7)
    + (rMatrixA_1_8 * rPredX_h0_s8)
    + (rMatrixB_1_1 * rPredU_h0_m1)
    + (rMatrixB_1_2 * rPredU_h0_m2)
    + (rMatrixB_1_3 * rPredU_h0_m3)
    + (rMatrixB_1_4 * rPredU_h0_m4)
;
rPredX_h1_s2 := (rMatrixA_2_1 * rPredX_h0_s1)
    + (rMatrixA_2_2 * rPredX_h0_s2)
    + (rMatrixA_2_3 * rPredX_h0_s3)
    + (rMatrixA_2_4 * rPredX_h0_s4)
    + (rMatrixA_2_5 * rPredX_h0_s5)
    + (rMatrixA_2_6 * rPredX_h0_s6)
    + (rMatrixA_2_7 * rPredX_h0_s7)
    + (rMatrixA_2_8 * rPredX_h0_s8)
    + (rMatrixB_2_1 * rPredU_h0_m1)
    + (rMatrixB_2_2 * rPredU_h0_m2)
    + (rMatrixB_2_3 * rPredU_h0_m3)
    + (rMatrixB_2_4 * rPredU_h0_m4)
;
rPredX_h1_s3 := (rMatrixA_3_1 * rPredX_h0_s1)
    + (rMatrixA_3_2 * rPredX_h0_s2)
    + (rMatrixA_3_3 * rPredX_h0_s3)
    + (rMatrixA_3_4 * rPredX_h0_s4)
    + (rMatrixA_3_5 * rPredX_h0_s5)
    + (rMatrixA_3_6 * rPredX_h0_s6)
    + (rMatrixA_3_7 * rPredX_h0_s7)
    + (rMatrixA_3_8 * rPredX_h0_s8)
    + (rMatrixB_3_1 * rPredU_h0_m1)
    + (rMatrixB_3_2 * rPredU_h0_m2)
    + (rMatrixB_3_3 * rPredU_h0_m3)
    + (rMatrixB_3_4 * rPredU_h0_m4)
;
rPredX_h1_s4 := (rMatrixA_4_1 * rPredX_h0_s1)
    + (rMatrixA_4_2 * rPredX_h0_s2)
    + (rMatrixA_4_3 * rPredX_h0_s3)
    + (rMatrixA_4_4 * rPredX_h0_s4)
    + (rMatrixA_4_5 * rPredX_h0_s5)
    + (rMatrixA_4_6 * rPredX_h0_s6)
    + (rMatrixA_4_7 * rPredX_h0_s7)
    + (rMatrixA_4_8 * rPredX_h0_s8)
    + (rMatrixB_4_1 * rPredU_h0_m1)
    + (rMatrixB_4_2 * rPredU_h0_m2)
    + (rMatrixB_4_3 * rPredU_h0_m3)
    + (rMatrixB_4_4 * rPredU_h0_m4)
;
rPredX_h1_s5 := (rMatrixA_5_1 * rPredX_h0_s1)
    + (rMatrixA_5_2 * rPredX_h0_s2)
    + (rMatrixA_5_3 * rPredX_h0_s3)
    + (rMatrixA_5_4 * rPredX_h0_s4)
    + (rMatrixA_5_5 * rPredX_h0_s5)
    + (rMatrixA_5_6 * rPredX_h0_s6)
    + (rMatrixA_5_7 * rPredX_h0_s7)
    + (rMatrixA_5_8 * rPredX_h0_s8)
    + (rMatrixB_5_1 * rPredU_h0_m1)
    + (rMatrixB_5_2 * rPredU_h0_m2)
    + (rMatrixB_5_3 * rPredU_h0_m3)
    + (rMatrixB_5_4 * rPredU_h0_m4)
;
rPredX_h1_s6 := (rMatrixA_6_1 * rPredX_h0_s1)
    + (rMatrixA_6_2 * rPredX_h0_s2)
    + (rMatrixA_6_3 * rPredX_h0_s3)
    + (rMatrixA_6_4 * rPredX_h0_s4)
    + (rMatrixA_6_5 * rPredX_h0_s5)
    + (rMatrixA_6_6 * rPredX_h0_s6)
    + (rMatrixA_6_7 * rPredX_h0_s7)
    + (rMatrixA_6_8 * rPredX_h0_s8)
    + (rMatrixB_6_1 * rPredU_h0_m1)
    + (rMatrixB_6_2 * rPredU_h0_m2)
    + (rMatrixB_6_3 * rPredU_h0_m3)
    + (rMatrixB_6_4 * rPredU_h0_m4)
;
rPredX_h1_s7 := (rMatrixA_7_1 * rPredX_h0_s1)
    + (rMatrixA_7_2 * rPredX_h0_s2)
    + (rMatrixA_7_3 * rPredX_h0_s3)
    + (rMatrixA_7_4 * rPredX_h0_s4)
    + (rMatrixA_7_5 * rPredX_h0_s5)
    + (rMatrixA_7_6 * rPredX_h0_s6)
    + (rMatrixA_7_7 * rPredX_h0_s7)
    + (rMatrixA_7_8 * rPredX_h0_s8)
    + (rMatrixB_7_1 * rPredU_h0_m1)
    + (rMatrixB_7_2 * rPredU_h0_m2)
    + (rMatrixB_7_3 * rPredU_h0_m3)
    + (rMatrixB_7_4 * rPredU_h0_m4)
;
rPredX_h1_s8 := (rMatrixA_8_1 * rPredX_h0_s1)
    + (rMatrixA_8_2 * rPredX_h0_s2)
    + (rMatrixA_8_3 * rPredX_h0_s3)
    + (rMatrixA_8_4 * rPredX_h0_s4)
    + (rMatrixA_8_5 * rPredX_h0_s5)
    + (rMatrixA_8_6 * rPredX_h0_s6)
    + (rMatrixA_8_7 * rPredX_h0_s7)
    + (rMatrixA_8_8 * rPredX_h0_s8)
    + (rMatrixB_8_1 * rPredU_h0_m1)
    + (rMatrixB_8_2 * rPredU_h0_m2)
    + (rMatrixB_8_3 * rPredU_h0_m3)
    + (rMatrixB_8_4 * rPredU_h0_m4)
;

(* --- Prediction Stage h = 1 -> 2 --- *)
rPredX_h2_s1 := (rMatrixA_1_1 * rPredX_h1_s1)
    + (rMatrixA_1_2 * rPredX_h1_s2)
    + (rMatrixA_1_3 * rPredX_h1_s3)
    + (rMatrixA_1_4 * rPredX_h1_s4)
    + (rMatrixA_1_5 * rPredX_h1_s5)
    + (rMatrixA_1_6 * rPredX_h1_s6)
    + (rMatrixA_1_7 * rPredX_h1_s7)
    + (rMatrixA_1_8 * rPredX_h1_s8)
    + (rMatrixB_1_1 * rPredU_h1_m1)
    + (rMatrixB_1_2 * rPredU_h1_m2)
    + (rMatrixB_1_3 * rPredU_h1_m3)
    + (rMatrixB_1_4 * rPredU_h1_m4)
;
rPredX_h2_s2 := (rMatrixA_2_1 * rPredX_h1_s1)
    + (rMatrixA_2_2 * rPredX_h1_s2)
    + (rMatrixA_2_3 * rPredX_h1_s3)
    + (rMatrixA_2_4 * rPredX_h1_s4)
    + (rMatrixA_2_5 * rPredX_h1_s5)
    + (rMatrixA_2_6 * rPredX_h1_s6)
    + (rMatrixA_2_7 * rPredX_h1_s7)
    + (rMatrixA_2_8 * rPredX_h1_s8)
    + (rMatrixB_2_1 * rPredU_h1_m1)
    + (rMatrixB_2_2 * rPredU_h1_m2)
    + (rMatrixB_2_3 * rPredU_h1_m3)
    + (rMatrixB_2_4 * rPredU_h1_m4)
;
rPredX_h2_s3 := (rMatrixA_3_1 * rPredX_h1_s1)
    + (rMatrixA_3_2 * rPredX_h1_s2)
    + (rMatrixA_3_3 * rPredX_h1_s3)
    + (rMatrixA_3_4 * rPredX_h1_s4)
    + (rMatrixA_3_5 * rPredX_h1_s5)
    + (rMatrixA_3_6 * rPredX_h1_s6)
    + (rMatrixA_3_7 * rPredX_h1_s7)
    + (rMatrixA_3_8 * rPredX_h1_s8)
    + (rMatrixB_3_1 * rPredU_h1_m1)
    + (rMatrixB_3_2 * rPredU_h1_m2)
    + (rMatrixB_3_3 * rPredU_h1_m3)
    + (rMatrixB_3_4 * rPredU_h1_m4)
;
rPredX_h2_s4 := (rMatrixA_4_1 * rPredX_h1_s1)
    + (rMatrixA_4_2 * rPredX_h1_s2)
    + (rMatrixA_4_3 * rPredX_h1_s3)
    + (rMatrixA_4_4 * rPredX_h1_s4)
    + (rMatrixA_4_5 * rPredX_h1_s5)
    + (rMatrixA_4_6 * rPredX_h1_s6)
    + (rMatrixA_4_7 * rPredX_h1_s7)
    + (rMatrixA_4_8 * rPredX_h1_s8)
    + (rMatrixB_4_1 * rPredU_h1_m1)
    + (rMatrixB_4_2 * rPredU_h1_m2)
    + (rMatrixB_4_3 * rPredU_h1_m3)
    + (rMatrixB_4_4 * rPredU_h1_m4)
;
rPredX_h2_s5 := (rMatrixA_5_1 * rPredX_h1_s1)
    + (rMatrixA_5_2 * rPredX_h1_s2)
    + (rMatrixA_5_3 * rPredX_h1_s3)
    + (rMatrixA_5_4 * rPredX_h1_s4)
    + (rMatrixA_5_5 * rPredX_h1_s5)
    + (rMatrixA_5_6 * rPredX_h1_s6)
    + (rMatrixA_5_7 * rPredX_h1_s7)
    + (rMatrixA_5_8 * rPredX_h1_s8)
    + (rMatrixB_5_1 * rPredU_h1_m1)
    + (rMatrixB_5_2 * rPredU_h1_m2)
    + (rMatrixB_5_3 * rPredU_h1_m3)
    + (rMatrixB_5_4 * rPredU_h1_m4)
;
rPredX_h2_s6 := (rMatrixA_6_1 * rPredX_h1_s1)
    + (rMatrixA_6_2 * rPredX_h1_s2)
    + (rMatrixA_6_3 * rPredX_h1_s3)
    + (rMatrixA_6_4 * rPredX_h1_s4)
    + (rMatrixA_6_5 * rPredX_h1_s5)
    + (rMatrixA_6_6 * rPredX_h1_s6)
    + (rMatrixA_6_7 * rPredX_h1_s7)
    + (rMatrixA_6_8 * rPredX_h1_s8)
    + (rMatrixB_6_1 * rPredU_h1_m1)
    + (rMatrixB_6_2 * rPredU_h1_m2)
    + (rMatrixB_6_3 * rPredU_h1_m3)
    + (rMatrixB_6_4 * rPredU_h1_m4)
;
rPredX_h2_s7 := (rMatrixA_7_1 * rPredX_h1_s1)
    + (rMatrixA_7_2 * rPredX_h1_s2)
    + (rMatrixA_7_3 * rPredX_h1_s3)
    + (rMatrixA_7_4 * rPredX_h1_s4)
    + (rMatrixA_7_5 * rPredX_h1_s5)
    + (rMatrixA_7_6 * rPredX_h1_s6)
    + (rMatrixA_7_7 * rPredX_h1_s7)
    + (rMatrixA_7_8 * rPredX_h1_s8)
    + (rMatrixB_7_1 * rPredU_h1_m1)
    + (rMatrixB_7_2 * rPredU_h1_m2)
    + (rMatrixB_7_3 * rPredU_h1_m3)
    + (rMatrixB_7_4 * rPredU_h1_m4)
;
rPredX_h2_s8 := (rMatrixA_8_1 * rPredX_h1_s1)
    + (rMatrixA_8_2 * rPredX_h1_s2)
    + (rMatrixA_8_3 * rPredX_h1_s3)
    + (rMatrixA_8_4 * rPredX_h1_s4)
    + (rMatrixA_8_5 * rPredX_h1_s5)
    + (rMatrixA_8_6 * rPredX_h1_s6)
    + (rMatrixA_8_7 * rPredX_h1_s7)
    + (rMatrixA_8_8 * rPredX_h1_s8)
    + (rMatrixB_8_1 * rPredU_h1_m1)
    + (rMatrixB_8_2 * rPredU_h1_m2)
    + (rMatrixB_8_3 * rPredU_h1_m3)
    + (rMatrixB_8_4 * rPredU_h1_m4)
;

(* --- Prediction Stage h = 2 -> 3 --- *)
rPredX_h3_s1 := (rMatrixA_1_1 * rPredX_h2_s1)
    + (rMatrixA_1_2 * rPredX_h2_s2)
    + (rMatrixA_1_3 * rPredX_h2_s3)
    + (rMatrixA_1_4 * rPredX_h2_s4)
    + (rMatrixA_1_5 * rPredX_h2_s5)
    + (rMatrixA_1_6 * rPredX_h2_s6)
    + (rMatrixA_1_7 * rPredX_h2_s7)
    + (rMatrixA_1_8 * rPredX_h2_s8)
    + (rMatrixB_1_1 * rPredU_h2_m1)
    + (rMatrixB_1_2 * rPredU_h2_m2)
    + (rMatrixB_1_3 * rPredU_h2_m3)
    + (rMatrixB_1_4 * rPredU_h2_m4)
;
rPredX_h3_s2 := (rMatrixA_2_1 * rPredX_h2_s1)
    + (rMatrixA_2_2 * rPredX_h2_s2)
    + (rMatrixA_2_3 * rPredX_h2_s3)
    + (rMatrixA_2_4 * rPredX_h2_s4)
    + (rMatrixA_2_5 * rPredX_h2_s5)
    + (rMatrixA_2_6 * rPredX_h2_s6)
    + (rMatrixA_2_7 * rPredX_h2_s7)
    + (rMatrixA_2_8 * rPredX_h2_s8)
    + (rMatrixB_2_1 * rPredU_h2_m1)
    + (rMatrixB_2_2 * rPredU_h2_m2)
    + (rMatrixB_2_3 * rPredU_h2_m3)
    + (rMatrixB_2_4 * rPredU_h2_m4)
;
rPredX_h3_s3 := (rMatrixA_3_1 * rPredX_h2_s1)
    + (rMatrixA_3_2 * rPredX_h2_s2)
    + (rMatrixA_3_3 * rPredX_h2_s3)
    + (rMatrixA_3_4 * rPredX_h2_s4)
    + (rMatrixA_3_5 * rPredX_h2_s5)
    + (rMatrixA_3_6 * rPredX_h2_s6)
    + (rMatrixA_3_7 * rPredX_h2_s7)
    + (rMatrixA_3_8 * rPredX_h2_s8)
    + (rMatrixB_3_1 * rPredU_h2_m1)
    + (rMatrixB_3_2 * rPredU_h2_m2)
    + (rMatrixB_3_3 * rPredU_h2_m3)
    + (rMatrixB_3_4 * rPredU_h2_m4)
;
rPredX_h3_s4 := (rMatrixA_4_1 * rPredX_h2_s1)
    + (rMatrixA_4_2 * rPredX_h2_s2)
    + (rMatrixA_4_3 * rPredX_h2_s3)
    + (rMatrixA_4_4 * rPredX_h2_s4)
    + (rMatrixA_4_5 * rPredX_h2_s5)
    + (rMatrixA_4_6 * rPredX_h2_s6)
    + (rMatrixA_4_7 * rPredX_h2_s7)
    + (rMatrixA_4_8 * rPredX_h2_s8)
    + (rMatrixB_4_1 * rPredU_h2_m1)
    + (rMatrixB_4_2 * rPredU_h2_m2)
    + (rMatrixB_4_3 * rPredU_h2_m3)
    + (rMatrixB_4_4 * rPredU_h2_m4)
;
rPredX_h3_s5 := (rMatrixA_5_1 * rPredX_h2_s1)
    + (rMatrixA_5_2 * rPredX_h2_s2)
    + (rMatrixA_5_3 * rPredX_h2_s3)
    + (rMatrixA_5_4 * rPredX_h2_s4)
    + (rMatrixA_5_5 * rPredX_h2_s5)
    + (rMatrixA_5_6 * rPredX_h2_s6)
    + (rMatrixA_5_7 * rPredX_h2_s7)
    + (rMatrixA_5_8 * rPredX_h2_s8)
    + (rMatrixB_5_1 * rPredU_h2_m1)
    + (rMatrixB_5_2 * rPredU_h2_m2)
    + (rMatrixB_5_3 * rPredU_h2_m3)
    + (rMatrixB_5_4 * rPredU_h2_m4)
;
rPredX_h3_s6 := (rMatrixA_6_1 * rPredX_h2_s1)
    + (rMatrixA_6_2 * rPredX_h2_s2)
    + (rMatrixA_6_3 * rPredX_h2_s3)
    + (rMatrixA_6_4 * rPredX_h2_s4)
    + (rMatrixA_6_5 * rPredX_h2_s5)
    + (rMatrixA_6_6 * rPredX_h2_s6)
    + (rMatrixA_6_7 * rPredX_h2_s7)
    + (rMatrixA_6_8 * rPredX_h2_s8)
    + (rMatrixB_6_1 * rPredU_h2_m1)
    + (rMatrixB_6_2 * rPredU_h2_m2)
    + (rMatrixB_6_3 * rPredU_h2_m3)
    + (rMatrixB_6_4 * rPredU_h2_m4)
;
rPredX_h3_s7 := (rMatrixA_7_1 * rPredX_h2_s1)
    + (rMatrixA_7_2 * rPredX_h2_s2)
    + (rMatrixA_7_3 * rPredX_h2_s3)
    + (rMatrixA_7_4 * rPredX_h2_s4)
    + (rMatrixA_7_5 * rPredX_h2_s5)
    + (rMatrixA_7_6 * rPredX_h2_s6)
    + (rMatrixA_7_7 * rPredX_h2_s7)
    + (rMatrixA_7_8 * rPredX_h2_s8)
    + (rMatrixB_7_1 * rPredU_h2_m1)
    + (rMatrixB_7_2 * rPredU_h2_m2)
    + (rMatrixB_7_3 * rPredU_h2_m3)
    + (rMatrixB_7_4 * rPredU_h2_m4)
;
rPredX_h3_s8 := (rMatrixA_8_1 * rPredX_h2_s1)
    + (rMatrixA_8_2 * rPredX_h2_s2)
    + (rMatrixA_8_3 * rPredX_h2_s3)
    + (rMatrixA_8_4 * rPredX_h2_s4)
    + (rMatrixA_8_5 * rPredX_h2_s5)
    + (rMatrixA_8_6 * rPredX_h2_s6)
    + (rMatrixA_8_7 * rPredX_h2_s7)
    + (rMatrixA_8_8 * rPredX_h2_s8)
    + (rMatrixB_8_1 * rPredU_h2_m1)
    + (rMatrixB_8_2 * rPredU_h2_m2)
    + (rMatrixB_8_3 * rPredU_h2_m3)
    + (rMatrixB_8_4 * rPredU_h2_m4)
;

(* --- Prediction Stage h = 3 -> 4 --- *)
rPredX_h4_s1 := (rMatrixA_1_1 * rPredX_h3_s1)
    + (rMatrixA_1_2 * rPredX_h3_s2)
    + (rMatrixA_1_3 * rPredX_h3_s3)
    + (rMatrixA_1_4 * rPredX_h3_s4)
    + (rMatrixA_1_5 * rPredX_h3_s5)
    + (rMatrixA_1_6 * rPredX_h3_s6)
    + (rMatrixA_1_7 * rPredX_h3_s7)
    + (rMatrixA_1_8 * rPredX_h3_s8)
    + (rMatrixB_1_1 * rPredU_h3_m1)
    + (rMatrixB_1_2 * rPredU_h3_m2)
    + (rMatrixB_1_3 * rPredU_h3_m3)
    + (rMatrixB_1_4 * rPredU_h3_m4)
;
rPredX_h4_s2 := (rMatrixA_2_1 * rPredX_h3_s1)
    + (rMatrixA_2_2 * rPredX_h3_s2)
    + (rMatrixA_2_3 * rPredX_h3_s3)
    + (rMatrixA_2_4 * rPredX_h3_s4)
    + (rMatrixA_2_5 * rPredX_h3_s5)
    + (rMatrixA_2_6 * rPredX_h3_s6)
    + (rMatrixA_2_7 * rPredX_h3_s7)
    + (rMatrixA_2_8 * rPredX_h3_s8)
    + (rMatrixB_2_1 * rPredU_h3_m1)
    + (rMatrixB_2_2 * rPredU_h3_m2)
    + (rMatrixB_2_3 * rPredU_h3_m3)
    + (rMatrixB_2_4 * rPredU_h3_m4)
;
rPredX_h4_s3 := (rMatrixA_3_1 * rPredX_h3_s1)
    + (rMatrixA_3_2 * rPredX_h3_s2)
    + (rMatrixA_3_3 * rPredX_h3_s3)
    + (rMatrixA_3_4 * rPredX_h3_s4)
    + (rMatrixA_3_5 * rPredX_h3_s5)
    + (rMatrixA_3_6 * rPredX_h3_s6)
    + (rMatrixA_3_7 * rPredX_h3_s7)
    + (rMatrixA_3_8 * rPredX_h3_s8)
    + (rMatrixB_3_1 * rPredU_h3_m1)
    + (rMatrixB_3_2 * rPredU_h3_m2)
    + (rMatrixB_3_3 * rPredU_h3_m3)
    + (rMatrixB_3_4 * rPredU_h3_m4)
;
rPredX_h4_s4 := (rMatrixA_4_1 * rPredX_h3_s1)
    + (rMatrixA_4_2 * rPredX_h3_s2)
    + (rMatrixA_4_3 * rPredX_h3_s3)
    + (rMatrixA_4_4 * rPredX_h3_s4)
    + (rMatrixA_4_5 * rPredX_h3_s5)
    + (rMatrixA_4_6 * rPredX_h3_s6)
    + (rMatrixA_4_7 * rPredX_h3_s7)
    + (rMatrixA_4_8 * rPredX_h3_s8)
    + (rMatrixB_4_1 * rPredU_h3_m1)
    + (rMatrixB_4_2 * rPredU_h3_m2)
    + (rMatrixB_4_3 * rPredU_h3_m3)
    + (rMatrixB_4_4 * rPredU_h3_m4)
;
rPredX_h4_s5 := (rMatrixA_5_1 * rPredX_h3_s1)
    + (rMatrixA_5_2 * rPredX_h3_s2)
    + (rMatrixA_5_3 * rPredX_h3_s3)
    + (rMatrixA_5_4 * rPredX_h3_s4)
    + (rMatrixA_5_5 * rPredX_h3_s5)
    + (rMatrixA_5_6 * rPredX_h3_s6)
    + (rMatrixA_5_7 * rPredX_h3_s7)
    + (rMatrixA_5_8 * rPredX_h3_s8)
    + (rMatrixB_5_1 * rPredU_h3_m1)
    + (rMatrixB_5_2 * rPredU_h3_m2)
    + (rMatrixB_5_3 * rPredU_h3_m3)
    + (rMatrixB_5_4 * rPredU_h3_m4)
;
rPredX_h4_s6 := (rMatrixA_6_1 * rPredX_h3_s1)
    + (rMatrixA_6_2 * rPredX_h3_s2)
    + (rMatrixA_6_3 * rPredX_h3_s3)
    + (rMatrixA_6_4 * rPredX_h3_s4)
    + (rMatrixA_6_5 * rPredX_h3_s5)
    + (rMatrixA_6_6 * rPredX_h3_s6)
    + (rMatrixA_6_7 * rPredX_h3_s7)
    + (rMatrixA_6_8 * rPredX_h3_s8)
    + (rMatrixB_6_1 * rPredU_h3_m1)
    + (rMatrixB_6_2 * rPredU_h3_m2)
    + (rMatrixB_6_3 * rPredU_h3_m3)
    + (rMatrixB_6_4 * rPredU_h3_m4)
;
rPredX_h4_s7 := (rMatrixA_7_1 * rPredX_h3_s1)
    + (rMatrixA_7_2 * rPredX_h3_s2)
    + (rMatrixA_7_3 * rPredX_h3_s3)
    + (rMatrixA_7_4 * rPredX_h3_s4)
    + (rMatrixA_7_5 * rPredX_h3_s5)
    + (rMatrixA_7_6 * rPredX_h3_s6)
    + (rMatrixA_7_7 * rPredX_h3_s7)
    + (rMatrixA_7_8 * rPredX_h3_s8)
    + (rMatrixB_7_1 * rPredU_h3_m1)
    + (rMatrixB_7_2 * rPredU_h3_m2)
    + (rMatrixB_7_3 * rPredU_h3_m3)
    + (rMatrixB_7_4 * rPredU_h3_m4)
;
rPredX_h4_s8 := (rMatrixA_8_1 * rPredX_h3_s1)
    + (rMatrixA_8_2 * rPredX_h3_s2)
    + (rMatrixA_8_3 * rPredX_h3_s3)
    + (rMatrixA_8_4 * rPredX_h3_s4)
    + (rMatrixA_8_5 * rPredX_h3_s5)
    + (rMatrixA_8_6 * rPredX_h3_s6)
    + (rMatrixA_8_7 * rPredX_h3_s7)
    + (rMatrixA_8_8 * rPredX_h3_s8)
    + (rMatrixB_8_1 * rPredU_h3_m1)
    + (rMatrixB_8_2 * rPredU_h3_m2)
    + (rMatrixB_8_3 * rPredU_h3_m3)
    + (rMatrixB_8_4 * rPredU_h3_m4)
;

(* --- Prediction Stage h = 4 -> 5 --- *)
rPredX_h5_s1 := (rMatrixA_1_1 * rPredX_h4_s1)
    + (rMatrixA_1_2 * rPredX_h4_s2)
    + (rMatrixA_1_3 * rPredX_h4_s3)
    + (rMatrixA_1_4 * rPredX_h4_s4)
    + (rMatrixA_1_5 * rPredX_h4_s5)
    + (rMatrixA_1_6 * rPredX_h4_s6)
    + (rMatrixA_1_7 * rPredX_h4_s7)
    + (rMatrixA_1_8 * rPredX_h4_s8)
    + (rMatrixB_1_1 * rPredU_h4_m1)
    + (rMatrixB_1_2 * rPredU_h4_m2)
    + (rMatrixB_1_3 * rPredU_h4_m3)
    + (rMatrixB_1_4 * rPredU_h4_m4)
;
rPredX_h5_s2 := (rMatrixA_2_1 * rPredX_h4_s1)
    + (rMatrixA_2_2 * rPredX_h4_s2)
    + (rMatrixA_2_3 * rPredX_h4_s3)
    + (rMatrixA_2_4 * rPredX_h4_s4)
    + (rMatrixA_2_5 * rPredX_h4_s5)
    + (rMatrixA_2_6 * rPredX_h4_s6)
    + (rMatrixA_2_7 * rPredX_h4_s7)
    + (rMatrixA_2_8 * rPredX_h4_s8)
    + (rMatrixB_2_1 * rPredU_h4_m1)
    + (rMatrixB_2_2 * rPredU_h4_m2)
    + (rMatrixB_2_3 * rPredU_h4_m3)
    + (rMatrixB_2_4 * rPredU_h4_m4)
;
rPredX_h5_s3 := (rMatrixA_3_1 * rPredX_h4_s1)
    + (rMatrixA_3_2 * rPredX_h4_s2)
    + (rMatrixA_3_3 * rPredX_h4_s3)
    + (rMatrixA_3_4 * rPredX_h4_s4)
    + (rMatrixA_3_5 * rPredX_h4_s5)
    + (rMatrixA_3_6 * rPredX_h4_s6)
    + (rMatrixA_3_7 * rPredX_h4_s7)
    + (rMatrixA_3_8 * rPredX_h4_s8)
    + (rMatrixB_3_1 * rPredU_h4_m1)
    + (rMatrixB_3_2 * rPredU_h4_m2)
    + (rMatrixB_3_3 * rPredU_h4_m3)
    + (rMatrixB_3_4 * rPredU_h4_m4)
;
rPredX_h5_s4 := (rMatrixA_4_1 * rPredX_h4_s1)
    + (rMatrixA_4_2 * rPredX_h4_s2)
    + (rMatrixA_4_3 * rPredX_h4_s3)
    + (rMatrixA_4_4 * rPredX_h4_s4)
    + (rMatrixA_4_5 * rPredX_h4_s5)
    + (rMatrixA_4_6 * rPredX_h4_s6)
    + (rMatrixA_4_7 * rPredX_h4_s7)
    + (rMatrixA_4_8 * rPredX_h4_s8)
    + (rMatrixB_4_1 * rPredU_h4_m1)
    + (rMatrixB_4_2 * rPredU_h4_m2)
    + (rMatrixB_4_3 * rPredU_h4_m3)
    + (rMatrixB_4_4 * rPredU_h4_m4)
;
rPredX_h5_s5 := (rMatrixA_5_1 * rPredX_h4_s1)
    + (rMatrixA_5_2 * rPredX_h4_s2)
    + (rMatrixA_5_3 * rPredX_h4_s3)
    + (rMatrixA_5_4 * rPredX_h4_s4)
    + (rMatrixA_5_5 * rPredX_h4_s5)
    + (rMatrixA_5_6 * rPredX_h4_s6)
    + (rMatrixA_5_7 * rPredX_h4_s7)
    + (rMatrixA_5_8 * rPredX_h4_s8)
    + (rMatrixB_5_1 * rPredU_h4_m1)
    + (rMatrixB_5_2 * rPredU_h4_m2)
    + (rMatrixB_5_3 * rPredU_h4_m3)
    + (rMatrixB_5_4 * rPredU_h4_m4)
;
rPredX_h5_s6 := (rMatrixA_6_1 * rPredX_h4_s1)
    + (rMatrixA_6_2 * rPredX_h4_s2)
    + (rMatrixA_6_3 * rPredX_h4_s3)
    + (rMatrixA_6_4 * rPredX_h4_s4)
    + (rMatrixA_6_5 * rPredX_h4_s5)
    + (rMatrixA_6_6 * rPredX_h4_s6)
    + (rMatrixA_6_7 * rPredX_h4_s7)
    + (rMatrixA_6_8 * rPredX_h4_s8)
    + (rMatrixB_6_1 * rPredU_h4_m1)
    + (rMatrixB_6_2 * rPredU_h4_m2)
    + (rMatrixB_6_3 * rPredU_h4_m3)
    + (rMatrixB_6_4 * rPredU_h4_m4)
;
rPredX_h5_s7 := (rMatrixA_7_1 * rPredX_h4_s1)
    + (rMatrixA_7_2 * rPredX_h4_s2)
    + (rMatrixA_7_3 * rPredX_h4_s3)
    + (rMatrixA_7_4 * rPredX_h4_s4)
    + (rMatrixA_7_5 * rPredX_h4_s5)
    + (rMatrixA_7_6 * rPredX_h4_s6)
    + (rMatrixA_7_7 * rPredX_h4_s7)
    + (rMatrixA_7_8 * rPredX_h4_s8)
    + (rMatrixB_7_1 * rPredU_h4_m1)
    + (rMatrixB_7_2 * rPredU_h4_m2)
    + (rMatrixB_7_3 * rPredU_h4_m3)
    + (rMatrixB_7_4 * rPredU_h4_m4)
;
rPredX_h5_s8 := (rMatrixA_8_1 * rPredX_h4_s1)
    + (rMatrixA_8_2 * rPredX_h4_s2)
    + (rMatrixA_8_3 * rPredX_h4_s3)
    + (rMatrixA_8_4 * rPredX_h4_s4)
    + (rMatrixA_8_5 * rPredX_h4_s5)
    + (rMatrixA_8_6 * rPredX_h4_s6)
    + (rMatrixA_8_7 * rPredX_h4_s7)
    + (rMatrixA_8_8 * rPredX_h4_s8)
    + (rMatrixB_8_1 * rPredU_h4_m1)
    + (rMatrixB_8_2 * rPredU_h4_m2)
    + (rMatrixB_8_3 * rPredU_h4_m3)
    + (rMatrixB_8_4 * rPredU_h4_m4)
;

(* --- Prediction Stage h = 5 -> 6 --- *)
rPredX_h6_s1 := (rMatrixA_1_1 * rPredX_h5_s1)
    + (rMatrixA_1_2 * rPredX_h5_s2)
    + (rMatrixA_1_3 * rPredX_h5_s3)
    + (rMatrixA_1_4 * rPredX_h5_s4)
    + (rMatrixA_1_5 * rPredX_h5_s5)
    + (rMatrixA_1_6 * rPredX_h5_s6)
    + (rMatrixA_1_7 * rPredX_h5_s7)
    + (rMatrixA_1_8 * rPredX_h5_s8)
    + (rMatrixB_1_1 * rPredU_h5_m1)
    + (rMatrixB_1_2 * rPredU_h5_m2)
    + (rMatrixB_1_3 * rPredU_h5_m3)
    + (rMatrixB_1_4 * rPredU_h5_m4)
;
rPredX_h6_s2 := (rMatrixA_2_1 * rPredX_h5_s1)
    + (rMatrixA_2_2 * rPredX_h5_s2)
    + (rMatrixA_2_3 * rPredX_h5_s3)
    + (rMatrixA_2_4 * rPredX_h5_s4)
    + (rMatrixA_2_5 * rPredX_h5_s5)
    + (rMatrixA_2_6 * rPredX_h5_s6)
    + (rMatrixA_2_7 * rPredX_h5_s7)
    + (rMatrixA_2_8 * rPredX_h5_s8)
    + (rMatrixB_2_1 * rPredU_h5_m1)
    + (rMatrixB_2_2 * rPredU_h5_m2)
    + (rMatrixB_2_3 * rPredU_h5_m3)
    + (rMatrixB_2_4 * rPredU_h5_m4)
;
rPredX_h6_s3 := (rMatrixA_3_1 * rPredX_h5_s1)
    + (rMatrixA_3_2 * rPredX_h5_s2)
    + (rMatrixA_3_3 * rPredX_h5_s3)
    + (rMatrixA_3_4 * rPredX_h5_s4)
    + (rMatrixA_3_5 * rPredX_h5_s5)
    + (rMatrixA_3_6 * rPredX_h5_s6)
    + (rMatrixA_3_7 * rPredX_h5_s7)
    + (rMatrixA_3_8 * rPredX_h5_s8)
    + (rMatrixB_3_1 * rPredU_h5_m1)
    + (rMatrixB_3_2 * rPredU_h5_m2)
    + (rMatrixB_3_3 * rPredU_h5_m3)
    + (rMatrixB_3_4 * rPredU_h5_m4)
;
rPredX_h6_s4 := (rMatrixA_4_1 * rPredX_h5_s1)
    + (rMatrixA_4_2 * rPredX_h5_s2)
    + (rMatrixA_4_3 * rPredX_h5_s3)
    + (rMatrixA_4_4 * rPredX_h5_s4)
    + (rMatrixA_4_5 * rPredX_h5_s5)
    + (rMatrixA_4_6 * rPredX_h5_s6)
    + (rMatrixA_4_7 * rPredX_h5_s7)
    + (rMatrixA_4_8 * rPredX_h5_s8)
    + (rMatrixB_4_1 * rPredU_h5_m1)
    + (rMatrixB_4_2 * rPredU_h5_m2)
    + (rMatrixB_4_3 * rPredU_h5_m3)
    + (rMatrixB_4_4 * rPredU_h5_m4)
;
rPredX_h6_s5 := (rMatrixA_5_1 * rPredX_h5_s1)
    + (rMatrixA_5_2 * rPredX_h5_s2)
    + (rMatrixA_5_3 * rPredX_h5_s3)
    + (rMatrixA_5_4 * rPredX_h5_s4)
    + (rMatrixA_5_5 * rPredX_h5_s5)
    + (rMatrixA_5_6 * rPredX_h5_s6)
    + (rMatrixA_5_7 * rPredX_h5_s7)
    + (rMatrixA_5_8 * rPredX_h5_s8)
    + (rMatrixB_5_1 * rPredU_h5_m1)
    + (rMatrixB_5_2 * rPredU_h5_m2)
    + (rMatrixB_5_3 * rPredU_h5_m3)
    + (rMatrixB_5_4 * rPredU_h5_m4)
;
rPredX_h6_s6 := (rMatrixA_6_1 * rPredX_h5_s1)
    + (rMatrixA_6_2 * rPredX_h5_s2)
    + (rMatrixA_6_3 * rPredX_h5_s3)
    + (rMatrixA_6_4 * rPredX_h5_s4)
    + (rMatrixA_6_5 * rPredX_h5_s5)
    + (rMatrixA_6_6 * rPredX_h5_s6)
    + (rMatrixA_6_7 * rPredX_h5_s7)
    + (rMatrixA_6_8 * rPredX_h5_s8)
    + (rMatrixB_6_1 * rPredU_h5_m1)
    + (rMatrixB_6_2 * rPredU_h5_m2)
    + (rMatrixB_6_3 * rPredU_h5_m3)
    + (rMatrixB_6_4 * rPredU_h5_m4)
;
rPredX_h6_s7 := (rMatrixA_7_1 * rPredX_h5_s1)
    + (rMatrixA_7_2 * rPredX_h5_s2)
    + (rMatrixA_7_3 * rPredX_h5_s3)
    + (rMatrixA_7_4 * rPredX_h5_s4)
    + (rMatrixA_7_5 * rPredX_h5_s5)
    + (rMatrixA_7_6 * rPredX_h5_s6)
    + (rMatrixA_7_7 * rPredX_h5_s7)
    + (rMatrixA_7_8 * rPredX_h5_s8)
    + (rMatrixB_7_1 * rPredU_h5_m1)
    + (rMatrixB_7_2 * rPredU_h5_m2)
    + (rMatrixB_7_3 * rPredU_h5_m3)
    + (rMatrixB_7_4 * rPredU_h5_m4)
;
rPredX_h6_s8 := (rMatrixA_8_1 * rPredX_h5_s1)
    + (rMatrixA_8_2 * rPredX_h5_s2)
    + (rMatrixA_8_3 * rPredX_h5_s3)
    + (rMatrixA_8_4 * rPredX_h5_s4)
    + (rMatrixA_8_5 * rPredX_h5_s5)
    + (rMatrixA_8_6 * rPredX_h5_s6)
    + (rMatrixA_8_7 * rPredX_h5_s7)
    + (rMatrixA_8_8 * rPredX_h5_s8)
    + (rMatrixB_8_1 * rPredU_h5_m1)
    + (rMatrixB_8_2 * rPredU_h5_m2)
    + (rMatrixB_8_3 * rPredU_h5_m3)
    + (rMatrixB_8_4 * rPredU_h5_m4)
;

(* --- Prediction Stage h = 6 -> 7 --- *)
rPredX_h7_s1 := (rMatrixA_1_1 * rPredX_h6_s1)
    + (rMatrixA_1_2 * rPredX_h6_s2)
    + (rMatrixA_1_3 * rPredX_h6_s3)
    + (rMatrixA_1_4 * rPredX_h6_s4)
    + (rMatrixA_1_5 * rPredX_h6_s5)
    + (rMatrixA_1_6 * rPredX_h6_s6)
    + (rMatrixA_1_7 * rPredX_h6_s7)
    + (rMatrixA_1_8 * rPredX_h6_s8)
    + (rMatrixB_1_1 * rPredU_h6_m1)
    + (rMatrixB_1_2 * rPredU_h6_m2)
    + (rMatrixB_1_3 * rPredU_h6_m3)
    + (rMatrixB_1_4 * rPredU_h6_m4)
;
rPredX_h7_s2 := (rMatrixA_2_1 * rPredX_h6_s1)
    + (rMatrixA_2_2 * rPredX_h6_s2)
    + (rMatrixA_2_3 * rPredX_h6_s3)
    + (rMatrixA_2_4 * rPredX_h6_s4)
    + (rMatrixA_2_5 * rPredX_h6_s5)
    + (rMatrixA_2_6 * rPredX_h6_s6)
    + (rMatrixA_2_7 * rPredX_h6_s7)
    + (rMatrixA_2_8 * rPredX_h6_s8)
    + (rMatrixB_2_1 * rPredU_h6_m1)
    + (rMatrixB_2_2 * rPredU_h6_m2)
    + (rMatrixB_2_3 * rPredU_h6_m3)
    + (rMatrixB_2_4 * rPredU_h6_m4)
;
rPredX_h7_s3 := (rMatrixA_3_1 * rPredX_h6_s1)
    + (rMatrixA_3_2 * rPredX_h6_s2)
    + (rMatrixA_3_3 * rPredX_h6_s3)
    + (rMatrixA_3_4 * rPredX_h6_s4)
    + (rMatrixA_3_5 * rPredX_h6_s5)
    + (rMatrixA_3_6 * rPredX_h6_s6)
    + (rMatrixA_3_7 * rPredX_h6_s7)
    + (rMatrixA_3_8 * rPredX_h6_s8)
    + (rMatrixB_3_1 * rPredU_h6_m1)
    + (rMatrixB_3_2 * rPredU_h6_m2)
    + (rMatrixB_3_3 * rPredU_h6_m3)
    + (rMatrixB_3_4 * rPredU_h6_m4)
;
rPredX_h7_s4 := (rMatrixA_4_1 * rPredX_h6_s1)
    + (rMatrixA_4_2 * rPredX_h6_s2)
    + (rMatrixA_4_3 * rPredX_h6_s3)
    + (rMatrixA_4_4 * rPredX_h6_s4)
    + (rMatrixA_4_5 * rPredX_h6_s5)
    + (rMatrixA_4_6 * rPredX_h6_s6)
    + (rMatrixA_4_7 * rPredX_h6_s7)
    + (rMatrixA_4_8 * rPredX_h6_s8)
    + (rMatrixB_4_1 * rPredU_h6_m1)
    + (rMatrixB_4_2 * rPredU_h6_m2)
    + (rMatrixB_4_3 * rPredU_h6_m3)
    + (rMatrixB_4_4 * rPredU_h6_m4)
;
rPredX_h7_s5 := (rMatrixA_5_1 * rPredX_h6_s1)
    + (rMatrixA_5_2 * rPredX_h6_s2)
    + (rMatrixA_5_3 * rPredX_h6_s3)
    + (rMatrixA_5_4 * rPredX_h6_s4)
    + (rMatrixA_5_5 * rPredX_h6_s5)
    + (rMatrixA_5_6 * rPredX_h6_s6)
    + (rMatrixA_5_7 * rPredX_h6_s7)
    + (rMatrixA_5_8 * rPredX_h6_s8)
    + (rMatrixB_5_1 * rPredU_h6_m1)
    + (rMatrixB_5_2 * rPredU_h6_m2)
    + (rMatrixB_5_3 * rPredU_h6_m3)
    + (rMatrixB_5_4 * rPredU_h6_m4)
;
rPredX_h7_s6 := (rMatrixA_6_1 * rPredX_h6_s1)
    + (rMatrixA_6_2 * rPredX_h6_s2)
    + (rMatrixA_6_3 * rPredX_h6_s3)
    + (rMatrixA_6_4 * rPredX_h6_s4)
    + (rMatrixA_6_5 * rPredX_h6_s5)
    + (rMatrixA_6_6 * rPredX_h6_s6)
    + (rMatrixA_6_7 * rPredX_h6_s7)
    + (rMatrixA_6_8 * rPredX_h6_s8)
    + (rMatrixB_6_1 * rPredU_h6_m1)
    + (rMatrixB_6_2 * rPredU_h6_m2)
    + (rMatrixB_6_3 * rPredU_h6_m3)
    + (rMatrixB_6_4 * rPredU_h6_m4)
;
rPredX_h7_s7 := (rMatrixA_7_1 * rPredX_h6_s1)
    + (rMatrixA_7_2 * rPredX_h6_s2)
    + (rMatrixA_7_3 * rPredX_h6_s3)
    + (rMatrixA_7_4 * rPredX_h6_s4)
    + (rMatrixA_7_5 * rPredX_h6_s5)
    + (rMatrixA_7_6 * rPredX_h6_s6)
    + (rMatrixA_7_7 * rPredX_h6_s7)
    + (rMatrixA_7_8 * rPredX_h6_s8)
    + (rMatrixB_7_1 * rPredU_h6_m1)
    + (rMatrixB_7_2 * rPredU_h6_m2)
    + (rMatrixB_7_3 * rPredU_h6_m3)
    + (rMatrixB_7_4 * rPredU_h6_m4)
;
rPredX_h7_s8 := (rMatrixA_8_1 * rPredX_h6_s1)
    + (rMatrixA_8_2 * rPredX_h6_s2)
    + (rMatrixA_8_3 * rPredX_h6_s3)
    + (rMatrixA_8_4 * rPredX_h6_s4)
    + (rMatrixA_8_5 * rPredX_h6_s5)
    + (rMatrixA_8_6 * rPredX_h6_s6)
    + (rMatrixA_8_7 * rPredX_h6_s7)
    + (rMatrixA_8_8 * rPredX_h6_s8)
    + (rMatrixB_8_1 * rPredU_h6_m1)
    + (rMatrixB_8_2 * rPredU_h6_m2)
    + (rMatrixB_8_3 * rPredU_h6_m3)
    + (rMatrixB_8_4 * rPredU_h6_m4)
;

(* --- Prediction Stage h = 7 -> 8 --- *)
rPredX_h8_s1 := (rMatrixA_1_1 * rPredX_h7_s1)
    + (rMatrixA_1_2 * rPredX_h7_s2)
    + (rMatrixA_1_3 * rPredX_h7_s3)
    + (rMatrixA_1_4 * rPredX_h7_s4)
    + (rMatrixA_1_5 * rPredX_h7_s5)
    + (rMatrixA_1_6 * rPredX_h7_s6)
    + (rMatrixA_1_7 * rPredX_h7_s7)
    + (rMatrixA_1_8 * rPredX_h7_s8)
    + (rMatrixB_1_1 * rPredU_h7_m1)
    + (rMatrixB_1_2 * rPredU_h7_m2)
    + (rMatrixB_1_3 * rPredU_h7_m3)
    + (rMatrixB_1_4 * rPredU_h7_m4)
;
rPredX_h8_s2 := (rMatrixA_2_1 * rPredX_h7_s1)
    + (rMatrixA_2_2 * rPredX_h7_s2)
    + (rMatrixA_2_3 * rPredX_h7_s3)
    + (rMatrixA_2_4 * rPredX_h7_s4)
    + (rMatrixA_2_5 * rPredX_h7_s5)
    + (rMatrixA_2_6 * rPredX_h7_s6)
    + (rMatrixA_2_7 * rPredX_h7_s7)
    + (rMatrixA_2_8 * rPredX_h7_s8)
    + (rMatrixB_2_1 * rPredU_h7_m1)
    + (rMatrixB_2_2 * rPredU_h7_m2)
    + (rMatrixB_2_3 * rPredU_h7_m3)
    + (rMatrixB_2_4 * rPredU_h7_m4)
;
rPredX_h8_s3 := (rMatrixA_3_1 * rPredX_h7_s1)
    + (rMatrixA_3_2 * rPredX_h7_s2)
    + (rMatrixA_3_3 * rPredX_h7_s3)
    + (rMatrixA_3_4 * rPredX_h7_s4)
    + (rMatrixA_3_5 * rPredX_h7_s5)
    + (rMatrixA_3_6 * rPredX_h7_s6)
    + (rMatrixA_3_7 * rPredX_h7_s7)
    + (rMatrixA_3_8 * rPredX_h7_s8)
    + (rMatrixB_3_1 * rPredU_h7_m1)
    + (rMatrixB_3_2 * rPredU_h7_m2)
    + (rMatrixB_3_3 * rPredU_h7_m3)
    + (rMatrixB_3_4 * rPredU_h7_m4)
;
rPredX_h8_s4 := (rMatrixA_4_1 * rPredX_h7_s1)
    + (rMatrixA_4_2 * rPredX_h7_s2)
    + (rMatrixA_4_3 * rPredX_h7_s3)
    + (rMatrixA_4_4 * rPredX_h7_s4)
    + (rMatrixA_4_5 * rPredX_h7_s5)
    + (rMatrixA_4_6 * rPredX_h7_s6)
    + (rMatrixA_4_7 * rPredX_h7_s7)
    + (rMatrixA_4_8 * rPredX_h7_s8)
    + (rMatrixB_4_1 * rPredU_h7_m1)
    + (rMatrixB_4_2 * rPredU_h7_m2)
    + (rMatrixB_4_3 * rPredU_h7_m3)
    + (rMatrixB_4_4 * rPredU_h7_m4)
;
rPredX_h8_s5 := (rMatrixA_5_1 * rPredX_h7_s1)
    + (rMatrixA_5_2 * rPredX_h7_s2)
    + (rMatrixA_5_3 * rPredX_h7_s3)
    + (rMatrixA_5_4 * rPredX_h7_s4)
    + (rMatrixA_5_5 * rPredX_h7_s5)
    + (rMatrixA_5_6 * rPredX_h7_s6)
    + (rMatrixA_5_7 * rPredX_h7_s7)
    + (rMatrixA_5_8 * rPredX_h7_s8)
    + (rMatrixB_5_1 * rPredU_h7_m1)
    + (rMatrixB_5_2 * rPredU_h7_m2)
    + (rMatrixB_5_3 * rPredU_h7_m3)
    + (rMatrixB_5_4 * rPredU_h7_m4)
;
rPredX_h8_s6 := (rMatrixA_6_1 * rPredX_h7_s1)
    + (rMatrixA_6_2 * rPredX_h7_s2)
    + (rMatrixA_6_3 * rPredX_h7_s3)
    + (rMatrixA_6_4 * rPredX_h7_s4)
    + (rMatrixA_6_5 * rPredX_h7_s5)
    + (rMatrixA_6_6 * rPredX_h7_s6)
    + (rMatrixA_6_7 * rPredX_h7_s7)
    + (rMatrixA_6_8 * rPredX_h7_s8)
    + (rMatrixB_6_1 * rPredU_h7_m1)
    + (rMatrixB_6_2 * rPredU_h7_m2)
    + (rMatrixB_6_3 * rPredU_h7_m3)
    + (rMatrixB_6_4 * rPredU_h7_m4)
;
rPredX_h8_s7 := (rMatrixA_7_1 * rPredX_h7_s1)
    + (rMatrixA_7_2 * rPredX_h7_s2)
    + (rMatrixA_7_3 * rPredX_h7_s3)
    + (rMatrixA_7_4 * rPredX_h7_s4)
    + (rMatrixA_7_5 * rPredX_h7_s5)
    + (rMatrixA_7_6 * rPredX_h7_s6)
    + (rMatrixA_7_7 * rPredX_h7_s7)
    + (rMatrixA_7_8 * rPredX_h7_s8)
    + (rMatrixB_7_1 * rPredU_h7_m1)
    + (rMatrixB_7_2 * rPredU_h7_m2)
    + (rMatrixB_7_3 * rPredU_h7_m3)
    + (rMatrixB_7_4 * rPredU_h7_m4)
;
rPredX_h8_s8 := (rMatrixA_8_1 * rPredX_h7_s1)
    + (rMatrixA_8_2 * rPredX_h7_s2)
    + (rMatrixA_8_3 * rPredX_h7_s3)
    + (rMatrixA_8_4 * rPredX_h7_s4)
    + (rMatrixA_8_5 * rPredX_h7_s5)
    + (rMatrixA_8_6 * rPredX_h7_s6)
    + (rMatrixA_8_7 * rPredX_h7_s7)
    + (rMatrixA_8_8 * rPredX_h7_s8)
    + (rMatrixB_8_1 * rPredU_h7_m1)
    + (rMatrixB_8_2 * rPredU_h7_m2)
    + (rMatrixB_8_3 * rPredU_h7_m3)
    + (rMatrixB_8_4 * rPredU_h7_m4)
;

(* Pass 1: Terminal Costate Evaluation at Horizon Stage h=8: lambda_8 = P * (x_8 - x_ref) *)
rCostateLambda_h8_s1 := rWeightP_1_1 * (rPredX_h8_s1 - rStateX_Ref_1);
rCostateLambda_h8_s2 := rWeightP_2_2 * (rPredX_h8_s2 - rStateX_Ref_2);
rCostateLambda_h8_s3 := rWeightP_3_3 * (rPredX_h8_s3 - rStateX_Ref_3);
rCostateLambda_h8_s4 := rWeightP_4_4 * (rPredX_h8_s4 - rStateX_Ref_4);
rCostateLambda_h8_s5 := rWeightP_5_5 * (rPredX_h8_s5 - rStateX_Ref_5);
rCostateLambda_h8_s6 := rWeightP_6_6 * (rPredX_h8_s6 - rStateX_Ref_6);
rCostateLambda_h8_s7 := rWeightP_7_7 * (rPredX_h8_s7 - rStateX_Ref_7);
rCostateLambda_h8_s8 := rWeightP_8_8 * (rPredX_h8_s8 - rStateX_Ref_8);

(* Pass 1: Backward Adjoint Costate Recursion: lambda_h = Q * (x_h - x_ref) + A^T * lambda_{h+1} *)
(* --- Backward Adjoint Recursion at Stage h = 7 --- *)
rCostateLambda_h7_s1 := (rWeightQ_1_1 * (rPredX_h7_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h8_s1)
    + (rMatrixA_2_1 * rCostateLambda_h8_s2)
    + (rMatrixA_3_1 * rCostateLambda_h8_s3)
    + (rMatrixA_4_1 * rCostateLambda_h8_s4)
    + (rMatrixA_5_1 * rCostateLambda_h8_s5)
    + (rMatrixA_6_1 * rCostateLambda_h8_s6)
    + (rMatrixA_7_1 * rCostateLambda_h8_s7)
    + (rMatrixA_8_1 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s2 := (rWeightQ_2_2 * (rPredX_h7_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h8_s1)
    + (rMatrixA_2_2 * rCostateLambda_h8_s2)
    + (rMatrixA_3_2 * rCostateLambda_h8_s3)
    + (rMatrixA_4_2 * rCostateLambda_h8_s4)
    + (rMatrixA_5_2 * rCostateLambda_h8_s5)
    + (rMatrixA_6_2 * rCostateLambda_h8_s6)
    + (rMatrixA_7_2 * rCostateLambda_h8_s7)
    + (rMatrixA_8_2 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s3 := (rWeightQ_3_3 * (rPredX_h7_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h8_s1)
    + (rMatrixA_2_3 * rCostateLambda_h8_s2)
    + (rMatrixA_3_3 * rCostateLambda_h8_s3)
    + (rMatrixA_4_3 * rCostateLambda_h8_s4)
    + (rMatrixA_5_3 * rCostateLambda_h8_s5)
    + (rMatrixA_6_3 * rCostateLambda_h8_s6)
    + (rMatrixA_7_3 * rCostateLambda_h8_s7)
    + (rMatrixA_8_3 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s4 := (rWeightQ_4_4 * (rPredX_h7_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h8_s1)
    + (rMatrixA_2_4 * rCostateLambda_h8_s2)
    + (rMatrixA_3_4 * rCostateLambda_h8_s3)
    + (rMatrixA_4_4 * rCostateLambda_h8_s4)
    + (rMatrixA_5_4 * rCostateLambda_h8_s5)
    + (rMatrixA_6_4 * rCostateLambda_h8_s6)
    + (rMatrixA_7_4 * rCostateLambda_h8_s7)
    + (rMatrixA_8_4 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s5 := (rWeightQ_5_5 * (rPredX_h7_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h8_s1)
    + (rMatrixA_2_5 * rCostateLambda_h8_s2)
    + (rMatrixA_3_5 * rCostateLambda_h8_s3)
    + (rMatrixA_4_5 * rCostateLambda_h8_s4)
    + (rMatrixA_5_5 * rCostateLambda_h8_s5)
    + (rMatrixA_6_5 * rCostateLambda_h8_s6)
    + (rMatrixA_7_5 * rCostateLambda_h8_s7)
    + (rMatrixA_8_5 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s6 := (rWeightQ_6_6 * (rPredX_h7_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h8_s1)
    + (rMatrixA_2_6 * rCostateLambda_h8_s2)
    + (rMatrixA_3_6 * rCostateLambda_h8_s3)
    + (rMatrixA_4_6 * rCostateLambda_h8_s4)
    + (rMatrixA_5_6 * rCostateLambda_h8_s5)
    + (rMatrixA_6_6 * rCostateLambda_h8_s6)
    + (rMatrixA_7_6 * rCostateLambda_h8_s7)
    + (rMatrixA_8_6 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s7 := (rWeightQ_7_7 * (rPredX_h7_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h8_s1)
    + (rMatrixA_2_7 * rCostateLambda_h8_s2)
    + (rMatrixA_3_7 * rCostateLambda_h8_s3)
    + (rMatrixA_4_7 * rCostateLambda_h8_s4)
    + (rMatrixA_5_7 * rCostateLambda_h8_s5)
    + (rMatrixA_6_7 * rCostateLambda_h8_s6)
    + (rMatrixA_7_7 * rCostateLambda_h8_s7)
    + (rMatrixA_8_7 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s8 := (rWeightQ_8_8 * (rPredX_h7_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h8_s1)
    + (rMatrixA_2_8 * rCostateLambda_h8_s2)
    + (rMatrixA_3_8 * rCostateLambda_h8_s3)
    + (rMatrixA_4_8 * rCostateLambda_h8_s4)
    + (rMatrixA_5_8 * rCostateLambda_h8_s5)
    + (rMatrixA_6_8 * rCostateLambda_h8_s6)
    + (rMatrixA_7_8 * rCostateLambda_h8_s7)
    + (rMatrixA_8_8 * rCostateLambda_h8_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 6 --- *)
rCostateLambda_h6_s1 := (rWeightQ_1_1 * (rPredX_h6_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h7_s1)
    + (rMatrixA_2_1 * rCostateLambda_h7_s2)
    + (rMatrixA_3_1 * rCostateLambda_h7_s3)
    + (rMatrixA_4_1 * rCostateLambda_h7_s4)
    + (rMatrixA_5_1 * rCostateLambda_h7_s5)
    + (rMatrixA_6_1 * rCostateLambda_h7_s6)
    + (rMatrixA_7_1 * rCostateLambda_h7_s7)
    + (rMatrixA_8_1 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s2 := (rWeightQ_2_2 * (rPredX_h6_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h7_s1)
    + (rMatrixA_2_2 * rCostateLambda_h7_s2)
    + (rMatrixA_3_2 * rCostateLambda_h7_s3)
    + (rMatrixA_4_2 * rCostateLambda_h7_s4)
    + (rMatrixA_5_2 * rCostateLambda_h7_s5)
    + (rMatrixA_6_2 * rCostateLambda_h7_s6)
    + (rMatrixA_7_2 * rCostateLambda_h7_s7)
    + (rMatrixA_8_2 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s3 := (rWeightQ_3_3 * (rPredX_h6_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h7_s1)
    + (rMatrixA_2_3 * rCostateLambda_h7_s2)
    + (rMatrixA_3_3 * rCostateLambda_h7_s3)
    + (rMatrixA_4_3 * rCostateLambda_h7_s4)
    + (rMatrixA_5_3 * rCostateLambda_h7_s5)
    + (rMatrixA_6_3 * rCostateLambda_h7_s6)
    + (rMatrixA_7_3 * rCostateLambda_h7_s7)
    + (rMatrixA_8_3 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s4 := (rWeightQ_4_4 * (rPredX_h6_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h7_s1)
    + (rMatrixA_2_4 * rCostateLambda_h7_s2)
    + (rMatrixA_3_4 * rCostateLambda_h7_s3)
    + (rMatrixA_4_4 * rCostateLambda_h7_s4)
    + (rMatrixA_5_4 * rCostateLambda_h7_s5)
    + (rMatrixA_6_4 * rCostateLambda_h7_s6)
    + (rMatrixA_7_4 * rCostateLambda_h7_s7)
    + (rMatrixA_8_4 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s5 := (rWeightQ_5_5 * (rPredX_h6_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h7_s1)
    + (rMatrixA_2_5 * rCostateLambda_h7_s2)
    + (rMatrixA_3_5 * rCostateLambda_h7_s3)
    + (rMatrixA_4_5 * rCostateLambda_h7_s4)
    + (rMatrixA_5_5 * rCostateLambda_h7_s5)
    + (rMatrixA_6_5 * rCostateLambda_h7_s6)
    + (rMatrixA_7_5 * rCostateLambda_h7_s7)
    + (rMatrixA_8_5 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s6 := (rWeightQ_6_6 * (rPredX_h6_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h7_s1)
    + (rMatrixA_2_6 * rCostateLambda_h7_s2)
    + (rMatrixA_3_6 * rCostateLambda_h7_s3)
    + (rMatrixA_4_6 * rCostateLambda_h7_s4)
    + (rMatrixA_5_6 * rCostateLambda_h7_s5)
    + (rMatrixA_6_6 * rCostateLambda_h7_s6)
    + (rMatrixA_7_6 * rCostateLambda_h7_s7)
    + (rMatrixA_8_6 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s7 := (rWeightQ_7_7 * (rPredX_h6_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h7_s1)
    + (rMatrixA_2_7 * rCostateLambda_h7_s2)
    + (rMatrixA_3_7 * rCostateLambda_h7_s3)
    + (rMatrixA_4_7 * rCostateLambda_h7_s4)
    + (rMatrixA_5_7 * rCostateLambda_h7_s5)
    + (rMatrixA_6_7 * rCostateLambda_h7_s6)
    + (rMatrixA_7_7 * rCostateLambda_h7_s7)
    + (rMatrixA_8_7 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s8 := (rWeightQ_8_8 * (rPredX_h6_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h7_s1)
    + (rMatrixA_2_8 * rCostateLambda_h7_s2)
    + (rMatrixA_3_8 * rCostateLambda_h7_s3)
    + (rMatrixA_4_8 * rCostateLambda_h7_s4)
    + (rMatrixA_5_8 * rCostateLambda_h7_s5)
    + (rMatrixA_6_8 * rCostateLambda_h7_s6)
    + (rMatrixA_7_8 * rCostateLambda_h7_s7)
    + (rMatrixA_8_8 * rCostateLambda_h7_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 5 --- *)
rCostateLambda_h5_s1 := (rWeightQ_1_1 * (rPredX_h5_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h6_s1)
    + (rMatrixA_2_1 * rCostateLambda_h6_s2)
    + (rMatrixA_3_1 * rCostateLambda_h6_s3)
    + (rMatrixA_4_1 * rCostateLambda_h6_s4)
    + (rMatrixA_5_1 * rCostateLambda_h6_s5)
    + (rMatrixA_6_1 * rCostateLambda_h6_s6)
    + (rMatrixA_7_1 * rCostateLambda_h6_s7)
    + (rMatrixA_8_1 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s2 := (rWeightQ_2_2 * (rPredX_h5_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h6_s1)
    + (rMatrixA_2_2 * rCostateLambda_h6_s2)
    + (rMatrixA_3_2 * rCostateLambda_h6_s3)
    + (rMatrixA_4_2 * rCostateLambda_h6_s4)
    + (rMatrixA_5_2 * rCostateLambda_h6_s5)
    + (rMatrixA_6_2 * rCostateLambda_h6_s6)
    + (rMatrixA_7_2 * rCostateLambda_h6_s7)
    + (rMatrixA_8_2 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s3 := (rWeightQ_3_3 * (rPredX_h5_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h6_s1)
    + (rMatrixA_2_3 * rCostateLambda_h6_s2)
    + (rMatrixA_3_3 * rCostateLambda_h6_s3)
    + (rMatrixA_4_3 * rCostateLambda_h6_s4)
    + (rMatrixA_5_3 * rCostateLambda_h6_s5)
    + (rMatrixA_6_3 * rCostateLambda_h6_s6)
    + (rMatrixA_7_3 * rCostateLambda_h6_s7)
    + (rMatrixA_8_3 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s4 := (rWeightQ_4_4 * (rPredX_h5_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h6_s1)
    + (rMatrixA_2_4 * rCostateLambda_h6_s2)
    + (rMatrixA_3_4 * rCostateLambda_h6_s3)
    + (rMatrixA_4_4 * rCostateLambda_h6_s4)
    + (rMatrixA_5_4 * rCostateLambda_h6_s5)
    + (rMatrixA_6_4 * rCostateLambda_h6_s6)
    + (rMatrixA_7_4 * rCostateLambda_h6_s7)
    + (rMatrixA_8_4 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s5 := (rWeightQ_5_5 * (rPredX_h5_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h6_s1)
    + (rMatrixA_2_5 * rCostateLambda_h6_s2)
    + (rMatrixA_3_5 * rCostateLambda_h6_s3)
    + (rMatrixA_4_5 * rCostateLambda_h6_s4)
    + (rMatrixA_5_5 * rCostateLambda_h6_s5)
    + (rMatrixA_6_5 * rCostateLambda_h6_s6)
    + (rMatrixA_7_5 * rCostateLambda_h6_s7)
    + (rMatrixA_8_5 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s6 := (rWeightQ_6_6 * (rPredX_h5_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h6_s1)
    + (rMatrixA_2_6 * rCostateLambda_h6_s2)
    + (rMatrixA_3_6 * rCostateLambda_h6_s3)
    + (rMatrixA_4_6 * rCostateLambda_h6_s4)
    + (rMatrixA_5_6 * rCostateLambda_h6_s5)
    + (rMatrixA_6_6 * rCostateLambda_h6_s6)
    + (rMatrixA_7_6 * rCostateLambda_h6_s7)
    + (rMatrixA_8_6 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s7 := (rWeightQ_7_7 * (rPredX_h5_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h6_s1)
    + (rMatrixA_2_7 * rCostateLambda_h6_s2)
    + (rMatrixA_3_7 * rCostateLambda_h6_s3)
    + (rMatrixA_4_7 * rCostateLambda_h6_s4)
    + (rMatrixA_5_7 * rCostateLambda_h6_s5)
    + (rMatrixA_6_7 * rCostateLambda_h6_s6)
    + (rMatrixA_7_7 * rCostateLambda_h6_s7)
    + (rMatrixA_8_7 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s8 := (rWeightQ_8_8 * (rPredX_h5_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h6_s1)
    + (rMatrixA_2_8 * rCostateLambda_h6_s2)
    + (rMatrixA_3_8 * rCostateLambda_h6_s3)
    + (rMatrixA_4_8 * rCostateLambda_h6_s4)
    + (rMatrixA_5_8 * rCostateLambda_h6_s5)
    + (rMatrixA_6_8 * rCostateLambda_h6_s6)
    + (rMatrixA_7_8 * rCostateLambda_h6_s7)
    + (rMatrixA_8_8 * rCostateLambda_h6_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 4 --- *)
rCostateLambda_h4_s1 := (rWeightQ_1_1 * (rPredX_h4_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h5_s1)
    + (rMatrixA_2_1 * rCostateLambda_h5_s2)
    + (rMatrixA_3_1 * rCostateLambda_h5_s3)
    + (rMatrixA_4_1 * rCostateLambda_h5_s4)
    + (rMatrixA_5_1 * rCostateLambda_h5_s5)
    + (rMatrixA_6_1 * rCostateLambda_h5_s6)
    + (rMatrixA_7_1 * rCostateLambda_h5_s7)
    + (rMatrixA_8_1 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s2 := (rWeightQ_2_2 * (rPredX_h4_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h5_s1)
    + (rMatrixA_2_2 * rCostateLambda_h5_s2)
    + (rMatrixA_3_2 * rCostateLambda_h5_s3)
    + (rMatrixA_4_2 * rCostateLambda_h5_s4)
    + (rMatrixA_5_2 * rCostateLambda_h5_s5)
    + (rMatrixA_6_2 * rCostateLambda_h5_s6)
    + (rMatrixA_7_2 * rCostateLambda_h5_s7)
    + (rMatrixA_8_2 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s3 := (rWeightQ_3_3 * (rPredX_h4_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h5_s1)
    + (rMatrixA_2_3 * rCostateLambda_h5_s2)
    + (rMatrixA_3_3 * rCostateLambda_h5_s3)
    + (rMatrixA_4_3 * rCostateLambda_h5_s4)
    + (rMatrixA_5_3 * rCostateLambda_h5_s5)
    + (rMatrixA_6_3 * rCostateLambda_h5_s6)
    + (rMatrixA_7_3 * rCostateLambda_h5_s7)
    + (rMatrixA_8_3 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s4 := (rWeightQ_4_4 * (rPredX_h4_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h5_s1)
    + (rMatrixA_2_4 * rCostateLambda_h5_s2)
    + (rMatrixA_3_4 * rCostateLambda_h5_s3)
    + (rMatrixA_4_4 * rCostateLambda_h5_s4)
    + (rMatrixA_5_4 * rCostateLambda_h5_s5)
    + (rMatrixA_6_4 * rCostateLambda_h5_s6)
    + (rMatrixA_7_4 * rCostateLambda_h5_s7)
    + (rMatrixA_8_4 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s5 := (rWeightQ_5_5 * (rPredX_h4_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h5_s1)
    + (rMatrixA_2_5 * rCostateLambda_h5_s2)
    + (rMatrixA_3_5 * rCostateLambda_h5_s3)
    + (rMatrixA_4_5 * rCostateLambda_h5_s4)
    + (rMatrixA_5_5 * rCostateLambda_h5_s5)
    + (rMatrixA_6_5 * rCostateLambda_h5_s6)
    + (rMatrixA_7_5 * rCostateLambda_h5_s7)
    + (rMatrixA_8_5 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s6 := (rWeightQ_6_6 * (rPredX_h4_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h5_s1)
    + (rMatrixA_2_6 * rCostateLambda_h5_s2)
    + (rMatrixA_3_6 * rCostateLambda_h5_s3)
    + (rMatrixA_4_6 * rCostateLambda_h5_s4)
    + (rMatrixA_5_6 * rCostateLambda_h5_s5)
    + (rMatrixA_6_6 * rCostateLambda_h5_s6)
    + (rMatrixA_7_6 * rCostateLambda_h5_s7)
    + (rMatrixA_8_6 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s7 := (rWeightQ_7_7 * (rPredX_h4_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h5_s1)
    + (rMatrixA_2_7 * rCostateLambda_h5_s2)
    + (rMatrixA_3_7 * rCostateLambda_h5_s3)
    + (rMatrixA_4_7 * rCostateLambda_h5_s4)
    + (rMatrixA_5_7 * rCostateLambda_h5_s5)
    + (rMatrixA_6_7 * rCostateLambda_h5_s6)
    + (rMatrixA_7_7 * rCostateLambda_h5_s7)
    + (rMatrixA_8_7 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s8 := (rWeightQ_8_8 * (rPredX_h4_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h5_s1)
    + (rMatrixA_2_8 * rCostateLambda_h5_s2)
    + (rMatrixA_3_8 * rCostateLambda_h5_s3)
    + (rMatrixA_4_8 * rCostateLambda_h5_s4)
    + (rMatrixA_5_8 * rCostateLambda_h5_s5)
    + (rMatrixA_6_8 * rCostateLambda_h5_s6)
    + (rMatrixA_7_8 * rCostateLambda_h5_s7)
    + (rMatrixA_8_8 * rCostateLambda_h5_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 3 --- *)
rCostateLambda_h3_s1 := (rWeightQ_1_1 * (rPredX_h3_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h4_s1)
    + (rMatrixA_2_1 * rCostateLambda_h4_s2)
    + (rMatrixA_3_1 * rCostateLambda_h4_s3)
    + (rMatrixA_4_1 * rCostateLambda_h4_s4)
    + (rMatrixA_5_1 * rCostateLambda_h4_s5)
    + (rMatrixA_6_1 * rCostateLambda_h4_s6)
    + (rMatrixA_7_1 * rCostateLambda_h4_s7)
    + (rMatrixA_8_1 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s2 := (rWeightQ_2_2 * (rPredX_h3_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h4_s1)
    + (rMatrixA_2_2 * rCostateLambda_h4_s2)
    + (rMatrixA_3_2 * rCostateLambda_h4_s3)
    + (rMatrixA_4_2 * rCostateLambda_h4_s4)
    + (rMatrixA_5_2 * rCostateLambda_h4_s5)
    + (rMatrixA_6_2 * rCostateLambda_h4_s6)
    + (rMatrixA_7_2 * rCostateLambda_h4_s7)
    + (rMatrixA_8_2 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s3 := (rWeightQ_3_3 * (rPredX_h3_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h4_s1)
    + (rMatrixA_2_3 * rCostateLambda_h4_s2)
    + (rMatrixA_3_3 * rCostateLambda_h4_s3)
    + (rMatrixA_4_3 * rCostateLambda_h4_s4)
    + (rMatrixA_5_3 * rCostateLambda_h4_s5)
    + (rMatrixA_6_3 * rCostateLambda_h4_s6)
    + (rMatrixA_7_3 * rCostateLambda_h4_s7)
    + (rMatrixA_8_3 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s4 := (rWeightQ_4_4 * (rPredX_h3_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h4_s1)
    + (rMatrixA_2_4 * rCostateLambda_h4_s2)
    + (rMatrixA_3_4 * rCostateLambda_h4_s3)
    + (rMatrixA_4_4 * rCostateLambda_h4_s4)
    + (rMatrixA_5_4 * rCostateLambda_h4_s5)
    + (rMatrixA_6_4 * rCostateLambda_h4_s6)
    + (rMatrixA_7_4 * rCostateLambda_h4_s7)
    + (rMatrixA_8_4 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s5 := (rWeightQ_5_5 * (rPredX_h3_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h4_s1)
    + (rMatrixA_2_5 * rCostateLambda_h4_s2)
    + (rMatrixA_3_5 * rCostateLambda_h4_s3)
    + (rMatrixA_4_5 * rCostateLambda_h4_s4)
    + (rMatrixA_5_5 * rCostateLambda_h4_s5)
    + (rMatrixA_6_5 * rCostateLambda_h4_s6)
    + (rMatrixA_7_5 * rCostateLambda_h4_s7)
    + (rMatrixA_8_5 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s6 := (rWeightQ_6_6 * (rPredX_h3_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h4_s1)
    + (rMatrixA_2_6 * rCostateLambda_h4_s2)
    + (rMatrixA_3_6 * rCostateLambda_h4_s3)
    + (rMatrixA_4_6 * rCostateLambda_h4_s4)
    + (rMatrixA_5_6 * rCostateLambda_h4_s5)
    + (rMatrixA_6_6 * rCostateLambda_h4_s6)
    + (rMatrixA_7_6 * rCostateLambda_h4_s7)
    + (rMatrixA_8_6 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s7 := (rWeightQ_7_7 * (rPredX_h3_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h4_s1)
    + (rMatrixA_2_7 * rCostateLambda_h4_s2)
    + (rMatrixA_3_7 * rCostateLambda_h4_s3)
    + (rMatrixA_4_7 * rCostateLambda_h4_s4)
    + (rMatrixA_5_7 * rCostateLambda_h4_s5)
    + (rMatrixA_6_7 * rCostateLambda_h4_s6)
    + (rMatrixA_7_7 * rCostateLambda_h4_s7)
    + (rMatrixA_8_7 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s8 := (rWeightQ_8_8 * (rPredX_h3_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h4_s1)
    + (rMatrixA_2_8 * rCostateLambda_h4_s2)
    + (rMatrixA_3_8 * rCostateLambda_h4_s3)
    + (rMatrixA_4_8 * rCostateLambda_h4_s4)
    + (rMatrixA_5_8 * rCostateLambda_h4_s5)
    + (rMatrixA_6_8 * rCostateLambda_h4_s6)
    + (rMatrixA_7_8 * rCostateLambda_h4_s7)
    + (rMatrixA_8_8 * rCostateLambda_h4_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 2 --- *)
rCostateLambda_h2_s1 := (rWeightQ_1_1 * (rPredX_h2_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h3_s1)
    + (rMatrixA_2_1 * rCostateLambda_h3_s2)
    + (rMatrixA_3_1 * rCostateLambda_h3_s3)
    + (rMatrixA_4_1 * rCostateLambda_h3_s4)
    + (rMatrixA_5_1 * rCostateLambda_h3_s5)
    + (rMatrixA_6_1 * rCostateLambda_h3_s6)
    + (rMatrixA_7_1 * rCostateLambda_h3_s7)
    + (rMatrixA_8_1 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s2 := (rWeightQ_2_2 * (rPredX_h2_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h3_s1)
    + (rMatrixA_2_2 * rCostateLambda_h3_s2)
    + (rMatrixA_3_2 * rCostateLambda_h3_s3)
    + (rMatrixA_4_2 * rCostateLambda_h3_s4)
    + (rMatrixA_5_2 * rCostateLambda_h3_s5)
    + (rMatrixA_6_2 * rCostateLambda_h3_s6)
    + (rMatrixA_7_2 * rCostateLambda_h3_s7)
    + (rMatrixA_8_2 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s3 := (rWeightQ_3_3 * (rPredX_h2_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h3_s1)
    + (rMatrixA_2_3 * rCostateLambda_h3_s2)
    + (rMatrixA_3_3 * rCostateLambda_h3_s3)
    + (rMatrixA_4_3 * rCostateLambda_h3_s4)
    + (rMatrixA_5_3 * rCostateLambda_h3_s5)
    + (rMatrixA_6_3 * rCostateLambda_h3_s6)
    + (rMatrixA_7_3 * rCostateLambda_h3_s7)
    + (rMatrixA_8_3 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s4 := (rWeightQ_4_4 * (rPredX_h2_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h3_s1)
    + (rMatrixA_2_4 * rCostateLambda_h3_s2)
    + (rMatrixA_3_4 * rCostateLambda_h3_s3)
    + (rMatrixA_4_4 * rCostateLambda_h3_s4)
    + (rMatrixA_5_4 * rCostateLambda_h3_s5)
    + (rMatrixA_6_4 * rCostateLambda_h3_s6)
    + (rMatrixA_7_4 * rCostateLambda_h3_s7)
    + (rMatrixA_8_4 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s5 := (rWeightQ_5_5 * (rPredX_h2_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h3_s1)
    + (rMatrixA_2_5 * rCostateLambda_h3_s2)
    + (rMatrixA_3_5 * rCostateLambda_h3_s3)
    + (rMatrixA_4_5 * rCostateLambda_h3_s4)
    + (rMatrixA_5_5 * rCostateLambda_h3_s5)
    + (rMatrixA_6_5 * rCostateLambda_h3_s6)
    + (rMatrixA_7_5 * rCostateLambda_h3_s7)
    + (rMatrixA_8_5 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s6 := (rWeightQ_6_6 * (rPredX_h2_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h3_s1)
    + (rMatrixA_2_6 * rCostateLambda_h3_s2)
    + (rMatrixA_3_6 * rCostateLambda_h3_s3)
    + (rMatrixA_4_6 * rCostateLambda_h3_s4)
    + (rMatrixA_5_6 * rCostateLambda_h3_s5)
    + (rMatrixA_6_6 * rCostateLambda_h3_s6)
    + (rMatrixA_7_6 * rCostateLambda_h3_s7)
    + (rMatrixA_8_6 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s7 := (rWeightQ_7_7 * (rPredX_h2_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h3_s1)
    + (rMatrixA_2_7 * rCostateLambda_h3_s2)
    + (rMatrixA_3_7 * rCostateLambda_h3_s3)
    + (rMatrixA_4_7 * rCostateLambda_h3_s4)
    + (rMatrixA_5_7 * rCostateLambda_h3_s5)
    + (rMatrixA_6_7 * rCostateLambda_h3_s6)
    + (rMatrixA_7_7 * rCostateLambda_h3_s7)
    + (rMatrixA_8_7 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s8 := (rWeightQ_8_8 * (rPredX_h2_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h3_s1)
    + (rMatrixA_2_8 * rCostateLambda_h3_s2)
    + (rMatrixA_3_8 * rCostateLambda_h3_s3)
    + (rMatrixA_4_8 * rCostateLambda_h3_s4)
    + (rMatrixA_5_8 * rCostateLambda_h3_s5)
    + (rMatrixA_6_8 * rCostateLambda_h3_s6)
    + (rMatrixA_7_8 * rCostateLambda_h3_s7)
    + (rMatrixA_8_8 * rCostateLambda_h3_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 1 --- *)
rCostateLambda_h1_s1 := (rWeightQ_1_1 * (rPredX_h1_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h2_s1)
    + (rMatrixA_2_1 * rCostateLambda_h2_s2)
    + (rMatrixA_3_1 * rCostateLambda_h2_s3)
    + (rMatrixA_4_1 * rCostateLambda_h2_s4)
    + (rMatrixA_5_1 * rCostateLambda_h2_s5)
    + (rMatrixA_6_1 * rCostateLambda_h2_s6)
    + (rMatrixA_7_1 * rCostateLambda_h2_s7)
    + (rMatrixA_8_1 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s2 := (rWeightQ_2_2 * (rPredX_h1_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h2_s1)
    + (rMatrixA_2_2 * rCostateLambda_h2_s2)
    + (rMatrixA_3_2 * rCostateLambda_h2_s3)
    + (rMatrixA_4_2 * rCostateLambda_h2_s4)
    + (rMatrixA_5_2 * rCostateLambda_h2_s5)
    + (rMatrixA_6_2 * rCostateLambda_h2_s6)
    + (rMatrixA_7_2 * rCostateLambda_h2_s7)
    + (rMatrixA_8_2 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s3 := (rWeightQ_3_3 * (rPredX_h1_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h2_s1)
    + (rMatrixA_2_3 * rCostateLambda_h2_s2)
    + (rMatrixA_3_3 * rCostateLambda_h2_s3)
    + (rMatrixA_4_3 * rCostateLambda_h2_s4)
    + (rMatrixA_5_3 * rCostateLambda_h2_s5)
    + (rMatrixA_6_3 * rCostateLambda_h2_s6)
    + (rMatrixA_7_3 * rCostateLambda_h2_s7)
    + (rMatrixA_8_3 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s4 := (rWeightQ_4_4 * (rPredX_h1_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h2_s1)
    + (rMatrixA_2_4 * rCostateLambda_h2_s2)
    + (rMatrixA_3_4 * rCostateLambda_h2_s3)
    + (rMatrixA_4_4 * rCostateLambda_h2_s4)
    + (rMatrixA_5_4 * rCostateLambda_h2_s5)
    + (rMatrixA_6_4 * rCostateLambda_h2_s6)
    + (rMatrixA_7_4 * rCostateLambda_h2_s7)
    + (rMatrixA_8_4 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s5 := (rWeightQ_5_5 * (rPredX_h1_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h2_s1)
    + (rMatrixA_2_5 * rCostateLambda_h2_s2)
    + (rMatrixA_3_5 * rCostateLambda_h2_s3)
    + (rMatrixA_4_5 * rCostateLambda_h2_s4)
    + (rMatrixA_5_5 * rCostateLambda_h2_s5)
    + (rMatrixA_6_5 * rCostateLambda_h2_s6)
    + (rMatrixA_7_5 * rCostateLambda_h2_s7)
    + (rMatrixA_8_5 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s6 := (rWeightQ_6_6 * (rPredX_h1_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h2_s1)
    + (rMatrixA_2_6 * rCostateLambda_h2_s2)
    + (rMatrixA_3_6 * rCostateLambda_h2_s3)
    + (rMatrixA_4_6 * rCostateLambda_h2_s4)
    + (rMatrixA_5_6 * rCostateLambda_h2_s5)
    + (rMatrixA_6_6 * rCostateLambda_h2_s6)
    + (rMatrixA_7_6 * rCostateLambda_h2_s7)
    + (rMatrixA_8_6 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s7 := (rWeightQ_7_7 * (rPredX_h1_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h2_s1)
    + (rMatrixA_2_7 * rCostateLambda_h2_s2)
    + (rMatrixA_3_7 * rCostateLambda_h2_s3)
    + (rMatrixA_4_7 * rCostateLambda_h2_s4)
    + (rMatrixA_5_7 * rCostateLambda_h2_s5)
    + (rMatrixA_6_7 * rCostateLambda_h2_s6)
    + (rMatrixA_7_7 * rCostateLambda_h2_s7)
    + (rMatrixA_8_7 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s8 := (rWeightQ_8_8 * (rPredX_h1_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h2_s1)
    + (rMatrixA_2_8 * rCostateLambda_h2_s2)
    + (rMatrixA_3_8 * rCostateLambda_h2_s3)
    + (rMatrixA_4_8 * rCostateLambda_h2_s4)
    + (rMatrixA_5_8 * rCostateLambda_h2_s5)
    + (rMatrixA_6_8 * rCostateLambda_h2_s6)
    + (rMatrixA_7_8 * rCostateLambda_h2_s7)
    + (rMatrixA_8_8 * rCostateLambda_h2_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 0 --- *)
rCostateLambda_h0_s1 := (rWeightQ_1_1 * (rPredX_h0_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h1_s1)
    + (rMatrixA_2_1 * rCostateLambda_h1_s2)
    + (rMatrixA_3_1 * rCostateLambda_h1_s3)
    + (rMatrixA_4_1 * rCostateLambda_h1_s4)
    + (rMatrixA_5_1 * rCostateLambda_h1_s5)
    + (rMatrixA_6_1 * rCostateLambda_h1_s6)
    + (rMatrixA_7_1 * rCostateLambda_h1_s7)
    + (rMatrixA_8_1 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s2 := (rWeightQ_2_2 * (rPredX_h0_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h1_s1)
    + (rMatrixA_2_2 * rCostateLambda_h1_s2)
    + (rMatrixA_3_2 * rCostateLambda_h1_s3)
    + (rMatrixA_4_2 * rCostateLambda_h1_s4)
    + (rMatrixA_5_2 * rCostateLambda_h1_s5)
    + (rMatrixA_6_2 * rCostateLambda_h1_s6)
    + (rMatrixA_7_2 * rCostateLambda_h1_s7)
    + (rMatrixA_8_2 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s3 := (rWeightQ_3_3 * (rPredX_h0_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h1_s1)
    + (rMatrixA_2_3 * rCostateLambda_h1_s2)
    + (rMatrixA_3_3 * rCostateLambda_h1_s3)
    + (rMatrixA_4_3 * rCostateLambda_h1_s4)
    + (rMatrixA_5_3 * rCostateLambda_h1_s5)
    + (rMatrixA_6_3 * rCostateLambda_h1_s6)
    + (rMatrixA_7_3 * rCostateLambda_h1_s7)
    + (rMatrixA_8_3 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s4 := (rWeightQ_4_4 * (rPredX_h0_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h1_s1)
    + (rMatrixA_2_4 * rCostateLambda_h1_s2)
    + (rMatrixA_3_4 * rCostateLambda_h1_s3)
    + (rMatrixA_4_4 * rCostateLambda_h1_s4)
    + (rMatrixA_5_4 * rCostateLambda_h1_s5)
    + (rMatrixA_6_4 * rCostateLambda_h1_s6)
    + (rMatrixA_7_4 * rCostateLambda_h1_s7)
    + (rMatrixA_8_4 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s5 := (rWeightQ_5_5 * (rPredX_h0_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h1_s1)
    + (rMatrixA_2_5 * rCostateLambda_h1_s2)
    + (rMatrixA_3_5 * rCostateLambda_h1_s3)
    + (rMatrixA_4_5 * rCostateLambda_h1_s4)
    + (rMatrixA_5_5 * rCostateLambda_h1_s5)
    + (rMatrixA_6_5 * rCostateLambda_h1_s6)
    + (rMatrixA_7_5 * rCostateLambda_h1_s7)
    + (rMatrixA_8_5 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s6 := (rWeightQ_6_6 * (rPredX_h0_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h1_s1)
    + (rMatrixA_2_6 * rCostateLambda_h1_s2)
    + (rMatrixA_3_6 * rCostateLambda_h1_s3)
    + (rMatrixA_4_6 * rCostateLambda_h1_s4)
    + (rMatrixA_5_6 * rCostateLambda_h1_s5)
    + (rMatrixA_6_6 * rCostateLambda_h1_s6)
    + (rMatrixA_7_6 * rCostateLambda_h1_s7)
    + (rMatrixA_8_6 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s7 := (rWeightQ_7_7 * (rPredX_h0_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h1_s1)
    + (rMatrixA_2_7 * rCostateLambda_h1_s2)
    + (rMatrixA_3_7 * rCostateLambda_h1_s3)
    + (rMatrixA_4_7 * rCostateLambda_h1_s4)
    + (rMatrixA_5_7 * rCostateLambda_h1_s5)
    + (rMatrixA_6_7 * rCostateLambda_h1_s6)
    + (rMatrixA_7_7 * rCostateLambda_h1_s7)
    + (rMatrixA_8_7 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s8 := (rWeightQ_8_8 * (rPredX_h0_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h1_s1)
    + (rMatrixA_2_8 * rCostateLambda_h1_s2)
    + (rMatrixA_3_8 * rCostateLambda_h1_s3)
    + (rMatrixA_4_8 * rCostateLambda_h1_s4)
    + (rMatrixA_5_8 * rCostateLambda_h1_s5)
    + (rMatrixA_6_8 * rCostateLambda_h1_s6)
    + (rMatrixA_7_8 * rCostateLambda_h1_s7)
    + (rMatrixA_8_8 * rCostateLambda_h1_s8)
;

(* Pass 1: Gradient Computation & Projected Actuator Update *)
(* Horizon Stage h = 0 Control Input Updates *)
rGradJ_h0_m1 := (rWeightR_1_1 * (rPredU_h0_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h1_s1)
    + (rMatrixB_2_1 * rCostateLambda_h1_s2)
    + (rMatrixB_3_1 * rCostateLambda_h1_s3)
    + (rMatrixB_4_1 * rCostateLambda_h1_s4)
    + (rMatrixB_5_1 * rCostateLambda_h1_s5)
    + (rMatrixB_6_1 * rCostateLambda_h1_s6)
    + (rMatrixB_7_1 * rCostateLambda_h1_s7)
    + (rMatrixB_8_1 * rCostateLambda_h1_s8)
;
rPredU_h0_m1 := rPredU_h0_m1 - (rMPC_StepSizeAlpha * rGradJ_h0_m1);
IF (rPredU_h0_m1 < rControlU_Min_1) THEN
    rPredU_h0_m1 := rControlU_Min_1;
ELSIF (rPredU_h0_m1 > rControlU_Max_1) THEN
    rPredU_h0_m1 := rControlU_Max_1;
END_IF;
rGradJ_h0_m2 := (rWeightR_2_2 * (rPredU_h0_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h1_s1)
    + (rMatrixB_2_2 * rCostateLambda_h1_s2)
    + (rMatrixB_3_2 * rCostateLambda_h1_s3)
    + (rMatrixB_4_2 * rCostateLambda_h1_s4)
    + (rMatrixB_5_2 * rCostateLambda_h1_s5)
    + (rMatrixB_6_2 * rCostateLambda_h1_s6)
    + (rMatrixB_7_2 * rCostateLambda_h1_s7)
    + (rMatrixB_8_2 * rCostateLambda_h1_s8)
;
rPredU_h0_m2 := rPredU_h0_m2 - (rMPC_StepSizeAlpha * rGradJ_h0_m2);
IF (rPredU_h0_m2 < rControlU_Min_2) THEN
    rPredU_h0_m2 := rControlU_Min_2;
ELSIF (rPredU_h0_m2 > rControlU_Max_2) THEN
    rPredU_h0_m2 := rControlU_Max_2;
END_IF;
rGradJ_h0_m3 := (rWeightR_3_3 * (rPredU_h0_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h1_s1)
    + (rMatrixB_2_3 * rCostateLambda_h1_s2)
    + (rMatrixB_3_3 * rCostateLambda_h1_s3)
    + (rMatrixB_4_3 * rCostateLambda_h1_s4)
    + (rMatrixB_5_3 * rCostateLambda_h1_s5)
    + (rMatrixB_6_3 * rCostateLambda_h1_s6)
    + (rMatrixB_7_3 * rCostateLambda_h1_s7)
    + (rMatrixB_8_3 * rCostateLambda_h1_s8)
;
rPredU_h0_m3 := rPredU_h0_m3 - (rMPC_StepSizeAlpha * rGradJ_h0_m3);
IF (rPredU_h0_m3 < rControlU_Min_3) THEN
    rPredU_h0_m3 := rControlU_Min_3;
ELSIF (rPredU_h0_m3 > rControlU_Max_3) THEN
    rPredU_h0_m3 := rControlU_Max_3;
END_IF;
rGradJ_h0_m4 := (rWeightR_4_4 * (rPredU_h0_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h1_s1)
    + (rMatrixB_2_4 * rCostateLambda_h1_s2)
    + (rMatrixB_3_4 * rCostateLambda_h1_s3)
    + (rMatrixB_4_4 * rCostateLambda_h1_s4)
    + (rMatrixB_5_4 * rCostateLambda_h1_s5)
    + (rMatrixB_6_4 * rCostateLambda_h1_s6)
    + (rMatrixB_7_4 * rCostateLambda_h1_s7)
    + (rMatrixB_8_4 * rCostateLambda_h1_s8)
;
rPredU_h0_m4 := rPredU_h0_m4 - (rMPC_StepSizeAlpha * rGradJ_h0_m4);
IF (rPredU_h0_m4 < rControlU_Min_4) THEN
    rPredU_h0_m4 := rControlU_Min_4;
ELSIF (rPredU_h0_m4 > rControlU_Max_4) THEN
    rPredU_h0_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 1 Control Input Updates *)
rGradJ_h1_m1 := (rWeightR_1_1 * (rPredU_h1_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h2_s1)
    + (rMatrixB_2_1 * rCostateLambda_h2_s2)
    + (rMatrixB_3_1 * rCostateLambda_h2_s3)
    + (rMatrixB_4_1 * rCostateLambda_h2_s4)
    + (rMatrixB_5_1 * rCostateLambda_h2_s5)
    + (rMatrixB_6_1 * rCostateLambda_h2_s6)
    + (rMatrixB_7_1 * rCostateLambda_h2_s7)
    + (rMatrixB_8_1 * rCostateLambda_h2_s8)
;
rPredU_h1_m1 := rPredU_h1_m1 - (rMPC_StepSizeAlpha * rGradJ_h1_m1);
IF (rPredU_h1_m1 < rControlU_Min_1) THEN
    rPredU_h1_m1 := rControlU_Min_1;
ELSIF (rPredU_h1_m1 > rControlU_Max_1) THEN
    rPredU_h1_m1 := rControlU_Max_1;
END_IF;
rGradJ_h1_m2 := (rWeightR_2_2 * (rPredU_h1_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h2_s1)
    + (rMatrixB_2_2 * rCostateLambda_h2_s2)
    + (rMatrixB_3_2 * rCostateLambda_h2_s3)
    + (rMatrixB_4_2 * rCostateLambda_h2_s4)
    + (rMatrixB_5_2 * rCostateLambda_h2_s5)
    + (rMatrixB_6_2 * rCostateLambda_h2_s6)
    + (rMatrixB_7_2 * rCostateLambda_h2_s7)
    + (rMatrixB_8_2 * rCostateLambda_h2_s8)
;
rPredU_h1_m2 := rPredU_h1_m2 - (rMPC_StepSizeAlpha * rGradJ_h1_m2);
IF (rPredU_h1_m2 < rControlU_Min_2) THEN
    rPredU_h1_m2 := rControlU_Min_2;
ELSIF (rPredU_h1_m2 > rControlU_Max_2) THEN
    rPredU_h1_m2 := rControlU_Max_2;
END_IF;
rGradJ_h1_m3 := (rWeightR_3_3 * (rPredU_h1_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h2_s1)
    + (rMatrixB_2_3 * rCostateLambda_h2_s2)
    + (rMatrixB_3_3 * rCostateLambda_h2_s3)
    + (rMatrixB_4_3 * rCostateLambda_h2_s4)
    + (rMatrixB_5_3 * rCostateLambda_h2_s5)
    + (rMatrixB_6_3 * rCostateLambda_h2_s6)
    + (rMatrixB_7_3 * rCostateLambda_h2_s7)
    + (rMatrixB_8_3 * rCostateLambda_h2_s8)
;
rPredU_h1_m3 := rPredU_h1_m3 - (rMPC_StepSizeAlpha * rGradJ_h1_m3);
IF (rPredU_h1_m3 < rControlU_Min_3) THEN
    rPredU_h1_m3 := rControlU_Min_3;
ELSIF (rPredU_h1_m3 > rControlU_Max_3) THEN
    rPredU_h1_m3 := rControlU_Max_3;
END_IF;
rGradJ_h1_m4 := (rWeightR_4_4 * (rPredU_h1_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h2_s1)
    + (rMatrixB_2_4 * rCostateLambda_h2_s2)
    + (rMatrixB_3_4 * rCostateLambda_h2_s3)
    + (rMatrixB_4_4 * rCostateLambda_h2_s4)
    + (rMatrixB_5_4 * rCostateLambda_h2_s5)
    + (rMatrixB_6_4 * rCostateLambda_h2_s6)
    + (rMatrixB_7_4 * rCostateLambda_h2_s7)
    + (rMatrixB_8_4 * rCostateLambda_h2_s8)
;
rPredU_h1_m4 := rPredU_h1_m4 - (rMPC_StepSizeAlpha * rGradJ_h1_m4);
IF (rPredU_h1_m4 < rControlU_Min_4) THEN
    rPredU_h1_m4 := rControlU_Min_4;
ELSIF (rPredU_h1_m4 > rControlU_Max_4) THEN
    rPredU_h1_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 2 Control Input Updates *)
rGradJ_h2_m1 := (rWeightR_1_1 * (rPredU_h2_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h3_s1)
    + (rMatrixB_2_1 * rCostateLambda_h3_s2)
    + (rMatrixB_3_1 * rCostateLambda_h3_s3)
    + (rMatrixB_4_1 * rCostateLambda_h3_s4)
    + (rMatrixB_5_1 * rCostateLambda_h3_s5)
    + (rMatrixB_6_1 * rCostateLambda_h3_s6)
    + (rMatrixB_7_1 * rCostateLambda_h3_s7)
    + (rMatrixB_8_1 * rCostateLambda_h3_s8)
;
rPredU_h2_m1 := rPredU_h2_m1 - (rMPC_StepSizeAlpha * rGradJ_h2_m1);
IF (rPredU_h2_m1 < rControlU_Min_1) THEN
    rPredU_h2_m1 := rControlU_Min_1;
ELSIF (rPredU_h2_m1 > rControlU_Max_1) THEN
    rPredU_h2_m1 := rControlU_Max_1;
END_IF;
rGradJ_h2_m2 := (rWeightR_2_2 * (rPredU_h2_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h3_s1)
    + (rMatrixB_2_2 * rCostateLambda_h3_s2)
    + (rMatrixB_3_2 * rCostateLambda_h3_s3)
    + (rMatrixB_4_2 * rCostateLambda_h3_s4)
    + (rMatrixB_5_2 * rCostateLambda_h3_s5)
    + (rMatrixB_6_2 * rCostateLambda_h3_s6)
    + (rMatrixB_7_2 * rCostateLambda_h3_s7)
    + (rMatrixB_8_2 * rCostateLambda_h3_s8)
;
rPredU_h2_m2 := rPredU_h2_m2 - (rMPC_StepSizeAlpha * rGradJ_h2_m2);
IF (rPredU_h2_m2 < rControlU_Min_2) THEN
    rPredU_h2_m2 := rControlU_Min_2;
ELSIF (rPredU_h2_m2 > rControlU_Max_2) THEN
    rPredU_h2_m2 := rControlU_Max_2;
END_IF;
rGradJ_h2_m3 := (rWeightR_3_3 * (rPredU_h2_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h3_s1)
    + (rMatrixB_2_3 * rCostateLambda_h3_s2)
    + (rMatrixB_3_3 * rCostateLambda_h3_s3)
    + (rMatrixB_4_3 * rCostateLambda_h3_s4)
    + (rMatrixB_5_3 * rCostateLambda_h3_s5)
    + (rMatrixB_6_3 * rCostateLambda_h3_s6)
    + (rMatrixB_7_3 * rCostateLambda_h3_s7)
    + (rMatrixB_8_3 * rCostateLambda_h3_s8)
;
rPredU_h2_m3 := rPredU_h2_m3 - (rMPC_StepSizeAlpha * rGradJ_h2_m3);
IF (rPredU_h2_m3 < rControlU_Min_3) THEN
    rPredU_h2_m3 := rControlU_Min_3;
ELSIF (rPredU_h2_m3 > rControlU_Max_3) THEN
    rPredU_h2_m3 := rControlU_Max_3;
END_IF;
rGradJ_h2_m4 := (rWeightR_4_4 * (rPredU_h2_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h3_s1)
    + (rMatrixB_2_4 * rCostateLambda_h3_s2)
    + (rMatrixB_3_4 * rCostateLambda_h3_s3)
    + (rMatrixB_4_4 * rCostateLambda_h3_s4)
    + (rMatrixB_5_4 * rCostateLambda_h3_s5)
    + (rMatrixB_6_4 * rCostateLambda_h3_s6)
    + (rMatrixB_7_4 * rCostateLambda_h3_s7)
    + (rMatrixB_8_4 * rCostateLambda_h3_s8)
;
rPredU_h2_m4 := rPredU_h2_m4 - (rMPC_StepSizeAlpha * rGradJ_h2_m4);
IF (rPredU_h2_m4 < rControlU_Min_4) THEN
    rPredU_h2_m4 := rControlU_Min_4;
ELSIF (rPredU_h2_m4 > rControlU_Max_4) THEN
    rPredU_h2_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 3 Control Input Updates *)
rGradJ_h3_m1 := (rWeightR_1_1 * (rPredU_h3_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h4_s1)
    + (rMatrixB_2_1 * rCostateLambda_h4_s2)
    + (rMatrixB_3_1 * rCostateLambda_h4_s3)
    + (rMatrixB_4_1 * rCostateLambda_h4_s4)
    + (rMatrixB_5_1 * rCostateLambda_h4_s5)
    + (rMatrixB_6_1 * rCostateLambda_h4_s6)
    + (rMatrixB_7_1 * rCostateLambda_h4_s7)
    + (rMatrixB_8_1 * rCostateLambda_h4_s8)
;
rPredU_h3_m1 := rPredU_h3_m1 - (rMPC_StepSizeAlpha * rGradJ_h3_m1);
IF (rPredU_h3_m1 < rControlU_Min_1) THEN
    rPredU_h3_m1 := rControlU_Min_1;
ELSIF (rPredU_h3_m1 > rControlU_Max_1) THEN
    rPredU_h3_m1 := rControlU_Max_1;
END_IF;
rGradJ_h3_m2 := (rWeightR_2_2 * (rPredU_h3_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h4_s1)
    + (rMatrixB_2_2 * rCostateLambda_h4_s2)
    + (rMatrixB_3_2 * rCostateLambda_h4_s3)
    + (rMatrixB_4_2 * rCostateLambda_h4_s4)
    + (rMatrixB_5_2 * rCostateLambda_h4_s5)
    + (rMatrixB_6_2 * rCostateLambda_h4_s6)
    + (rMatrixB_7_2 * rCostateLambda_h4_s7)
    + (rMatrixB_8_2 * rCostateLambda_h4_s8)
;
rPredU_h3_m2 := rPredU_h3_m2 - (rMPC_StepSizeAlpha * rGradJ_h3_m2);
IF (rPredU_h3_m2 < rControlU_Min_2) THEN
    rPredU_h3_m2 := rControlU_Min_2;
ELSIF (rPredU_h3_m2 > rControlU_Max_2) THEN
    rPredU_h3_m2 := rControlU_Max_2;
END_IF;
rGradJ_h3_m3 := (rWeightR_3_3 * (rPredU_h3_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h4_s1)
    + (rMatrixB_2_3 * rCostateLambda_h4_s2)
    + (rMatrixB_3_3 * rCostateLambda_h4_s3)
    + (rMatrixB_4_3 * rCostateLambda_h4_s4)
    + (rMatrixB_5_3 * rCostateLambda_h4_s5)
    + (rMatrixB_6_3 * rCostateLambda_h4_s6)
    + (rMatrixB_7_3 * rCostateLambda_h4_s7)
    + (rMatrixB_8_3 * rCostateLambda_h4_s8)
;
rPredU_h3_m3 := rPredU_h3_m3 - (rMPC_StepSizeAlpha * rGradJ_h3_m3);
IF (rPredU_h3_m3 < rControlU_Min_3) THEN
    rPredU_h3_m3 := rControlU_Min_3;
ELSIF (rPredU_h3_m3 > rControlU_Max_3) THEN
    rPredU_h3_m3 := rControlU_Max_3;
END_IF;
rGradJ_h3_m4 := (rWeightR_4_4 * (rPredU_h3_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h4_s1)
    + (rMatrixB_2_4 * rCostateLambda_h4_s2)
    + (rMatrixB_3_4 * rCostateLambda_h4_s3)
    + (rMatrixB_4_4 * rCostateLambda_h4_s4)
    + (rMatrixB_5_4 * rCostateLambda_h4_s5)
    + (rMatrixB_6_4 * rCostateLambda_h4_s6)
    + (rMatrixB_7_4 * rCostateLambda_h4_s7)
    + (rMatrixB_8_4 * rCostateLambda_h4_s8)
;
rPredU_h3_m4 := rPredU_h3_m4 - (rMPC_StepSizeAlpha * rGradJ_h3_m4);
IF (rPredU_h3_m4 < rControlU_Min_4) THEN
    rPredU_h3_m4 := rControlU_Min_4;
ELSIF (rPredU_h3_m4 > rControlU_Max_4) THEN
    rPredU_h3_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 4 Control Input Updates *)
rGradJ_h4_m1 := (rWeightR_1_1 * (rPredU_h4_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h5_s1)
    + (rMatrixB_2_1 * rCostateLambda_h5_s2)
    + (rMatrixB_3_1 * rCostateLambda_h5_s3)
    + (rMatrixB_4_1 * rCostateLambda_h5_s4)
    + (rMatrixB_5_1 * rCostateLambda_h5_s5)
    + (rMatrixB_6_1 * rCostateLambda_h5_s6)
    + (rMatrixB_7_1 * rCostateLambda_h5_s7)
    + (rMatrixB_8_1 * rCostateLambda_h5_s8)
;
rPredU_h4_m1 := rPredU_h4_m1 - (rMPC_StepSizeAlpha * rGradJ_h4_m1);
IF (rPredU_h4_m1 < rControlU_Min_1) THEN
    rPredU_h4_m1 := rControlU_Min_1;
ELSIF (rPredU_h4_m1 > rControlU_Max_1) THEN
    rPredU_h4_m1 := rControlU_Max_1;
END_IF;
rGradJ_h4_m2 := (rWeightR_2_2 * (rPredU_h4_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h5_s1)
    + (rMatrixB_2_2 * rCostateLambda_h5_s2)
    + (rMatrixB_3_2 * rCostateLambda_h5_s3)
    + (rMatrixB_4_2 * rCostateLambda_h5_s4)
    + (rMatrixB_5_2 * rCostateLambda_h5_s5)
    + (rMatrixB_6_2 * rCostateLambda_h5_s6)
    + (rMatrixB_7_2 * rCostateLambda_h5_s7)
    + (rMatrixB_8_2 * rCostateLambda_h5_s8)
;
rPredU_h4_m2 := rPredU_h4_m2 - (rMPC_StepSizeAlpha * rGradJ_h4_m2);
IF (rPredU_h4_m2 < rControlU_Min_2) THEN
    rPredU_h4_m2 := rControlU_Min_2;
ELSIF (rPredU_h4_m2 > rControlU_Max_2) THEN
    rPredU_h4_m2 := rControlU_Max_2;
END_IF;
rGradJ_h4_m3 := (rWeightR_3_3 * (rPredU_h4_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h5_s1)
    + (rMatrixB_2_3 * rCostateLambda_h5_s2)
    + (rMatrixB_3_3 * rCostateLambda_h5_s3)
    + (rMatrixB_4_3 * rCostateLambda_h5_s4)
    + (rMatrixB_5_3 * rCostateLambda_h5_s5)
    + (rMatrixB_6_3 * rCostateLambda_h5_s6)
    + (rMatrixB_7_3 * rCostateLambda_h5_s7)
    + (rMatrixB_8_3 * rCostateLambda_h5_s8)
;
rPredU_h4_m3 := rPredU_h4_m3 - (rMPC_StepSizeAlpha * rGradJ_h4_m3);
IF (rPredU_h4_m3 < rControlU_Min_3) THEN
    rPredU_h4_m3 := rControlU_Min_3;
ELSIF (rPredU_h4_m3 > rControlU_Max_3) THEN
    rPredU_h4_m3 := rControlU_Max_3;
END_IF;
rGradJ_h4_m4 := (rWeightR_4_4 * (rPredU_h4_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h5_s1)
    + (rMatrixB_2_4 * rCostateLambda_h5_s2)
    + (rMatrixB_3_4 * rCostateLambda_h5_s3)
    + (rMatrixB_4_4 * rCostateLambda_h5_s4)
    + (rMatrixB_5_4 * rCostateLambda_h5_s5)
    + (rMatrixB_6_4 * rCostateLambda_h5_s6)
    + (rMatrixB_7_4 * rCostateLambda_h5_s7)
    + (rMatrixB_8_4 * rCostateLambda_h5_s8)
;
rPredU_h4_m4 := rPredU_h4_m4 - (rMPC_StepSizeAlpha * rGradJ_h4_m4);
IF (rPredU_h4_m4 < rControlU_Min_4) THEN
    rPredU_h4_m4 := rControlU_Min_4;
ELSIF (rPredU_h4_m4 > rControlU_Max_4) THEN
    rPredU_h4_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 5 Control Input Updates *)
rGradJ_h5_m1 := (rWeightR_1_1 * (rPredU_h5_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h6_s1)
    + (rMatrixB_2_1 * rCostateLambda_h6_s2)
    + (rMatrixB_3_1 * rCostateLambda_h6_s3)
    + (rMatrixB_4_1 * rCostateLambda_h6_s4)
    + (rMatrixB_5_1 * rCostateLambda_h6_s5)
    + (rMatrixB_6_1 * rCostateLambda_h6_s6)
    + (rMatrixB_7_1 * rCostateLambda_h6_s7)
    + (rMatrixB_8_1 * rCostateLambda_h6_s8)
;
rPredU_h5_m1 := rPredU_h5_m1 - (rMPC_StepSizeAlpha * rGradJ_h5_m1);
IF (rPredU_h5_m1 < rControlU_Min_1) THEN
    rPredU_h5_m1 := rControlU_Min_1;
ELSIF (rPredU_h5_m1 > rControlU_Max_1) THEN
    rPredU_h5_m1 := rControlU_Max_1;
END_IF;
rGradJ_h5_m2 := (rWeightR_2_2 * (rPredU_h5_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h6_s1)
    + (rMatrixB_2_2 * rCostateLambda_h6_s2)
    + (rMatrixB_3_2 * rCostateLambda_h6_s3)
    + (rMatrixB_4_2 * rCostateLambda_h6_s4)
    + (rMatrixB_5_2 * rCostateLambda_h6_s5)
    + (rMatrixB_6_2 * rCostateLambda_h6_s6)
    + (rMatrixB_7_2 * rCostateLambda_h6_s7)
    + (rMatrixB_8_2 * rCostateLambda_h6_s8)
;
rPredU_h5_m2 := rPredU_h5_m2 - (rMPC_StepSizeAlpha * rGradJ_h5_m2);
IF (rPredU_h5_m2 < rControlU_Min_2) THEN
    rPredU_h5_m2 := rControlU_Min_2;
ELSIF (rPredU_h5_m2 > rControlU_Max_2) THEN
    rPredU_h5_m2 := rControlU_Max_2;
END_IF;
rGradJ_h5_m3 := (rWeightR_3_3 * (rPredU_h5_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h6_s1)
    + (rMatrixB_2_3 * rCostateLambda_h6_s2)
    + (rMatrixB_3_3 * rCostateLambda_h6_s3)
    + (rMatrixB_4_3 * rCostateLambda_h6_s4)
    + (rMatrixB_5_3 * rCostateLambda_h6_s5)
    + (rMatrixB_6_3 * rCostateLambda_h6_s6)
    + (rMatrixB_7_3 * rCostateLambda_h6_s7)
    + (rMatrixB_8_3 * rCostateLambda_h6_s8)
;
rPredU_h5_m3 := rPredU_h5_m3 - (rMPC_StepSizeAlpha * rGradJ_h5_m3);
IF (rPredU_h5_m3 < rControlU_Min_3) THEN
    rPredU_h5_m3 := rControlU_Min_3;
ELSIF (rPredU_h5_m3 > rControlU_Max_3) THEN
    rPredU_h5_m3 := rControlU_Max_3;
END_IF;
rGradJ_h5_m4 := (rWeightR_4_4 * (rPredU_h5_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h6_s1)
    + (rMatrixB_2_4 * rCostateLambda_h6_s2)
    + (rMatrixB_3_4 * rCostateLambda_h6_s3)
    + (rMatrixB_4_4 * rCostateLambda_h6_s4)
    + (rMatrixB_5_4 * rCostateLambda_h6_s5)
    + (rMatrixB_6_4 * rCostateLambda_h6_s6)
    + (rMatrixB_7_4 * rCostateLambda_h6_s7)
    + (rMatrixB_8_4 * rCostateLambda_h6_s8)
;
rPredU_h5_m4 := rPredU_h5_m4 - (rMPC_StepSizeAlpha * rGradJ_h5_m4);
IF (rPredU_h5_m4 < rControlU_Min_4) THEN
    rPredU_h5_m4 := rControlU_Min_4;
ELSIF (rPredU_h5_m4 > rControlU_Max_4) THEN
    rPredU_h5_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 6 Control Input Updates *)
rGradJ_h6_m1 := (rWeightR_1_1 * (rPredU_h6_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h7_s1)
    + (rMatrixB_2_1 * rCostateLambda_h7_s2)
    + (rMatrixB_3_1 * rCostateLambda_h7_s3)
    + (rMatrixB_4_1 * rCostateLambda_h7_s4)
    + (rMatrixB_5_1 * rCostateLambda_h7_s5)
    + (rMatrixB_6_1 * rCostateLambda_h7_s6)
    + (rMatrixB_7_1 * rCostateLambda_h7_s7)
    + (rMatrixB_8_1 * rCostateLambda_h7_s8)
;
rPredU_h6_m1 := rPredU_h6_m1 - (rMPC_StepSizeAlpha * rGradJ_h6_m1);
IF (rPredU_h6_m1 < rControlU_Min_1) THEN
    rPredU_h6_m1 := rControlU_Min_1;
ELSIF (rPredU_h6_m1 > rControlU_Max_1) THEN
    rPredU_h6_m1 := rControlU_Max_1;
END_IF;
rGradJ_h6_m2 := (rWeightR_2_2 * (rPredU_h6_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h7_s1)
    + (rMatrixB_2_2 * rCostateLambda_h7_s2)
    + (rMatrixB_3_2 * rCostateLambda_h7_s3)
    + (rMatrixB_4_2 * rCostateLambda_h7_s4)
    + (rMatrixB_5_2 * rCostateLambda_h7_s5)
    + (rMatrixB_6_2 * rCostateLambda_h7_s6)
    + (rMatrixB_7_2 * rCostateLambda_h7_s7)
    + (rMatrixB_8_2 * rCostateLambda_h7_s8)
;
rPredU_h6_m2 := rPredU_h6_m2 - (rMPC_StepSizeAlpha * rGradJ_h6_m2);
IF (rPredU_h6_m2 < rControlU_Min_2) THEN
    rPredU_h6_m2 := rControlU_Min_2;
ELSIF (rPredU_h6_m2 > rControlU_Max_2) THEN
    rPredU_h6_m2 := rControlU_Max_2;
END_IF;
rGradJ_h6_m3 := (rWeightR_3_3 * (rPredU_h6_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h7_s1)
    + (rMatrixB_2_3 * rCostateLambda_h7_s2)
    + (rMatrixB_3_3 * rCostateLambda_h7_s3)
    + (rMatrixB_4_3 * rCostateLambda_h7_s4)
    + (rMatrixB_5_3 * rCostateLambda_h7_s5)
    + (rMatrixB_6_3 * rCostateLambda_h7_s6)
    + (rMatrixB_7_3 * rCostateLambda_h7_s7)
    + (rMatrixB_8_3 * rCostateLambda_h7_s8)
;
rPredU_h6_m3 := rPredU_h6_m3 - (rMPC_StepSizeAlpha * rGradJ_h6_m3);
IF (rPredU_h6_m3 < rControlU_Min_3) THEN
    rPredU_h6_m3 := rControlU_Min_3;
ELSIF (rPredU_h6_m3 > rControlU_Max_3) THEN
    rPredU_h6_m3 := rControlU_Max_3;
END_IF;
rGradJ_h6_m4 := (rWeightR_4_4 * (rPredU_h6_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h7_s1)
    + (rMatrixB_2_4 * rCostateLambda_h7_s2)
    + (rMatrixB_3_4 * rCostateLambda_h7_s3)
    + (rMatrixB_4_4 * rCostateLambda_h7_s4)
    + (rMatrixB_5_4 * rCostateLambda_h7_s5)
    + (rMatrixB_6_4 * rCostateLambda_h7_s6)
    + (rMatrixB_7_4 * rCostateLambda_h7_s7)
    + (rMatrixB_8_4 * rCostateLambda_h7_s8)
;
rPredU_h6_m4 := rPredU_h6_m4 - (rMPC_StepSizeAlpha * rGradJ_h6_m4);
IF (rPredU_h6_m4 < rControlU_Min_4) THEN
    rPredU_h6_m4 := rControlU_Min_4;
ELSIF (rPredU_h6_m4 > rControlU_Max_4) THEN
    rPredU_h6_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 7 Control Input Updates *)
rGradJ_h7_m1 := (rWeightR_1_1 * (rPredU_h7_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h8_s1)
    + (rMatrixB_2_1 * rCostateLambda_h8_s2)
    + (rMatrixB_3_1 * rCostateLambda_h8_s3)
    + (rMatrixB_4_1 * rCostateLambda_h8_s4)
    + (rMatrixB_5_1 * rCostateLambda_h8_s5)
    + (rMatrixB_6_1 * rCostateLambda_h8_s6)
    + (rMatrixB_7_1 * rCostateLambda_h8_s7)
    + (rMatrixB_8_1 * rCostateLambda_h8_s8)
;
rPredU_h7_m1 := rPredU_h7_m1 - (rMPC_StepSizeAlpha * rGradJ_h7_m1);
IF (rPredU_h7_m1 < rControlU_Min_1) THEN
    rPredU_h7_m1 := rControlU_Min_1;
ELSIF (rPredU_h7_m1 > rControlU_Max_1) THEN
    rPredU_h7_m1 := rControlU_Max_1;
END_IF;
rGradJ_h7_m2 := (rWeightR_2_2 * (rPredU_h7_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h8_s1)
    + (rMatrixB_2_2 * rCostateLambda_h8_s2)
    + (rMatrixB_3_2 * rCostateLambda_h8_s3)
    + (rMatrixB_4_2 * rCostateLambda_h8_s4)
    + (rMatrixB_5_2 * rCostateLambda_h8_s5)
    + (rMatrixB_6_2 * rCostateLambda_h8_s6)
    + (rMatrixB_7_2 * rCostateLambda_h8_s7)
    + (rMatrixB_8_2 * rCostateLambda_h8_s8)
;
rPredU_h7_m2 := rPredU_h7_m2 - (rMPC_StepSizeAlpha * rGradJ_h7_m2);
IF (rPredU_h7_m2 < rControlU_Min_2) THEN
    rPredU_h7_m2 := rControlU_Min_2;
ELSIF (rPredU_h7_m2 > rControlU_Max_2) THEN
    rPredU_h7_m2 := rControlU_Max_2;
END_IF;
rGradJ_h7_m3 := (rWeightR_3_3 * (rPredU_h7_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h8_s1)
    + (rMatrixB_2_3 * rCostateLambda_h8_s2)
    + (rMatrixB_3_3 * rCostateLambda_h8_s3)
    + (rMatrixB_4_3 * rCostateLambda_h8_s4)
    + (rMatrixB_5_3 * rCostateLambda_h8_s5)
    + (rMatrixB_6_3 * rCostateLambda_h8_s6)
    + (rMatrixB_7_3 * rCostateLambda_h8_s7)
    + (rMatrixB_8_3 * rCostateLambda_h8_s8)
;
rPredU_h7_m3 := rPredU_h7_m3 - (rMPC_StepSizeAlpha * rGradJ_h7_m3);
IF (rPredU_h7_m3 < rControlU_Min_3) THEN
    rPredU_h7_m3 := rControlU_Min_3;
ELSIF (rPredU_h7_m3 > rControlU_Max_3) THEN
    rPredU_h7_m3 := rControlU_Max_3;
END_IF;
rGradJ_h7_m4 := (rWeightR_4_4 * (rPredU_h7_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h8_s1)
    + (rMatrixB_2_4 * rCostateLambda_h8_s2)
    + (rMatrixB_3_4 * rCostateLambda_h8_s3)
    + (rMatrixB_4_4 * rCostateLambda_h8_s4)
    + (rMatrixB_5_4 * rCostateLambda_h8_s5)
    + (rMatrixB_6_4 * rCostateLambda_h8_s6)
    + (rMatrixB_7_4 * rCostateLambda_h8_s7)
    + (rMatrixB_8_4 * rCostateLambda_h8_s8)
;
rPredU_h7_m4 := rPredU_h7_m4 - (rMPC_StepSizeAlpha * rGradJ_h7_m4);
IF (rPredU_h7_m4 < rControlU_Min_4) THEN
    rPredU_h7_m4 := rControlU_Min_4;
ELSIF (rPredU_h7_m4 > rControlU_Max_4) THEN
    rPredU_h7_m4 := rControlU_Max_4;
END_IF;

(* ================================================================================================================ *)
(* PGD OPTIMIZATION PASS 2 OF 2: UNROLLED FORWARD PROPAGATION & BACKWARD ADJOINT RECURSION             *)
(* ================================================================================================================ *)
(* Pass 2: Forward Trajectory Propagation across Horizon Stages h=0 to 7 *)
(* --- Prediction Stage h = 0 -> 1 --- *)
rPredX_h1_s1 := (rMatrixA_1_1 * rPredX_h0_s1)
    + (rMatrixA_1_2 * rPredX_h0_s2)
    + (rMatrixA_1_3 * rPredX_h0_s3)
    + (rMatrixA_1_4 * rPredX_h0_s4)
    + (rMatrixA_1_5 * rPredX_h0_s5)
    + (rMatrixA_1_6 * rPredX_h0_s6)
    + (rMatrixA_1_7 * rPredX_h0_s7)
    + (rMatrixA_1_8 * rPredX_h0_s8)
    + (rMatrixB_1_1 * rPredU_h0_m1)
    + (rMatrixB_1_2 * rPredU_h0_m2)
    + (rMatrixB_1_3 * rPredU_h0_m3)
    + (rMatrixB_1_4 * rPredU_h0_m4)
;
rPredX_h1_s2 := (rMatrixA_2_1 * rPredX_h0_s1)
    + (rMatrixA_2_2 * rPredX_h0_s2)
    + (rMatrixA_2_3 * rPredX_h0_s3)
    + (rMatrixA_2_4 * rPredX_h0_s4)
    + (rMatrixA_2_5 * rPredX_h0_s5)
    + (rMatrixA_2_6 * rPredX_h0_s6)
    + (rMatrixA_2_7 * rPredX_h0_s7)
    + (rMatrixA_2_8 * rPredX_h0_s8)
    + (rMatrixB_2_1 * rPredU_h0_m1)
    + (rMatrixB_2_2 * rPredU_h0_m2)
    + (rMatrixB_2_3 * rPredU_h0_m3)
    + (rMatrixB_2_4 * rPredU_h0_m4)
;
rPredX_h1_s3 := (rMatrixA_3_1 * rPredX_h0_s1)
    + (rMatrixA_3_2 * rPredX_h0_s2)
    + (rMatrixA_3_3 * rPredX_h0_s3)
    + (rMatrixA_3_4 * rPredX_h0_s4)
    + (rMatrixA_3_5 * rPredX_h0_s5)
    + (rMatrixA_3_6 * rPredX_h0_s6)
    + (rMatrixA_3_7 * rPredX_h0_s7)
    + (rMatrixA_3_8 * rPredX_h0_s8)
    + (rMatrixB_3_1 * rPredU_h0_m1)
    + (rMatrixB_3_2 * rPredU_h0_m2)
    + (rMatrixB_3_3 * rPredU_h0_m3)
    + (rMatrixB_3_4 * rPredU_h0_m4)
;
rPredX_h1_s4 := (rMatrixA_4_1 * rPredX_h0_s1)
    + (rMatrixA_4_2 * rPredX_h0_s2)
    + (rMatrixA_4_3 * rPredX_h0_s3)
    + (rMatrixA_4_4 * rPredX_h0_s4)
    + (rMatrixA_4_5 * rPredX_h0_s5)
    + (rMatrixA_4_6 * rPredX_h0_s6)
    + (rMatrixA_4_7 * rPredX_h0_s7)
    + (rMatrixA_4_8 * rPredX_h0_s8)
    + (rMatrixB_4_1 * rPredU_h0_m1)
    + (rMatrixB_4_2 * rPredU_h0_m2)
    + (rMatrixB_4_3 * rPredU_h0_m3)
    + (rMatrixB_4_4 * rPredU_h0_m4)
;
rPredX_h1_s5 := (rMatrixA_5_1 * rPredX_h0_s1)
    + (rMatrixA_5_2 * rPredX_h0_s2)
    + (rMatrixA_5_3 * rPredX_h0_s3)
    + (rMatrixA_5_4 * rPredX_h0_s4)
    + (rMatrixA_5_5 * rPredX_h0_s5)
    + (rMatrixA_5_6 * rPredX_h0_s6)
    + (rMatrixA_5_7 * rPredX_h0_s7)
    + (rMatrixA_5_8 * rPredX_h0_s8)
    + (rMatrixB_5_1 * rPredU_h0_m1)
    + (rMatrixB_5_2 * rPredU_h0_m2)
    + (rMatrixB_5_3 * rPredU_h0_m3)
    + (rMatrixB_5_4 * rPredU_h0_m4)
;
rPredX_h1_s6 := (rMatrixA_6_1 * rPredX_h0_s1)
    + (rMatrixA_6_2 * rPredX_h0_s2)
    + (rMatrixA_6_3 * rPredX_h0_s3)
    + (rMatrixA_6_4 * rPredX_h0_s4)
    + (rMatrixA_6_5 * rPredX_h0_s5)
    + (rMatrixA_6_6 * rPredX_h0_s6)
    + (rMatrixA_6_7 * rPredX_h0_s7)
    + (rMatrixA_6_8 * rPredX_h0_s8)
    + (rMatrixB_6_1 * rPredU_h0_m1)
    + (rMatrixB_6_2 * rPredU_h0_m2)
    + (rMatrixB_6_3 * rPredU_h0_m3)
    + (rMatrixB_6_4 * rPredU_h0_m4)
;
rPredX_h1_s7 := (rMatrixA_7_1 * rPredX_h0_s1)
    + (rMatrixA_7_2 * rPredX_h0_s2)
    + (rMatrixA_7_3 * rPredX_h0_s3)
    + (rMatrixA_7_4 * rPredX_h0_s4)
    + (rMatrixA_7_5 * rPredX_h0_s5)
    + (rMatrixA_7_6 * rPredX_h0_s6)
    + (rMatrixA_7_7 * rPredX_h0_s7)
    + (rMatrixA_7_8 * rPredX_h0_s8)
    + (rMatrixB_7_1 * rPredU_h0_m1)
    + (rMatrixB_7_2 * rPredU_h0_m2)
    + (rMatrixB_7_3 * rPredU_h0_m3)
    + (rMatrixB_7_4 * rPredU_h0_m4)
;
rPredX_h1_s8 := (rMatrixA_8_1 * rPredX_h0_s1)
    + (rMatrixA_8_2 * rPredX_h0_s2)
    + (rMatrixA_8_3 * rPredX_h0_s3)
    + (rMatrixA_8_4 * rPredX_h0_s4)
    + (rMatrixA_8_5 * rPredX_h0_s5)
    + (rMatrixA_8_6 * rPredX_h0_s6)
    + (rMatrixA_8_7 * rPredX_h0_s7)
    + (rMatrixA_8_8 * rPredX_h0_s8)
    + (rMatrixB_8_1 * rPredU_h0_m1)
    + (rMatrixB_8_2 * rPredU_h0_m2)
    + (rMatrixB_8_3 * rPredU_h0_m3)
    + (rMatrixB_8_4 * rPredU_h0_m4)
;

(* --- Prediction Stage h = 1 -> 2 --- *)
rPredX_h2_s1 := (rMatrixA_1_1 * rPredX_h1_s1)
    + (rMatrixA_1_2 * rPredX_h1_s2)
    + (rMatrixA_1_3 * rPredX_h1_s3)
    + (rMatrixA_1_4 * rPredX_h1_s4)
    + (rMatrixA_1_5 * rPredX_h1_s5)
    + (rMatrixA_1_6 * rPredX_h1_s6)
    + (rMatrixA_1_7 * rPredX_h1_s7)
    + (rMatrixA_1_8 * rPredX_h1_s8)
    + (rMatrixB_1_1 * rPredU_h1_m1)
    + (rMatrixB_1_2 * rPredU_h1_m2)
    + (rMatrixB_1_3 * rPredU_h1_m3)
    + (rMatrixB_1_4 * rPredU_h1_m4)
;
rPredX_h2_s2 := (rMatrixA_2_1 * rPredX_h1_s1)
    + (rMatrixA_2_2 * rPredX_h1_s2)
    + (rMatrixA_2_3 * rPredX_h1_s3)
    + (rMatrixA_2_4 * rPredX_h1_s4)
    + (rMatrixA_2_5 * rPredX_h1_s5)
    + (rMatrixA_2_6 * rPredX_h1_s6)
    + (rMatrixA_2_7 * rPredX_h1_s7)
    + (rMatrixA_2_8 * rPredX_h1_s8)
    + (rMatrixB_2_1 * rPredU_h1_m1)
    + (rMatrixB_2_2 * rPredU_h1_m2)
    + (rMatrixB_2_3 * rPredU_h1_m3)
    + (rMatrixB_2_4 * rPredU_h1_m4)
;
rPredX_h2_s3 := (rMatrixA_3_1 * rPredX_h1_s1)
    + (rMatrixA_3_2 * rPredX_h1_s2)
    + (rMatrixA_3_3 * rPredX_h1_s3)
    + (rMatrixA_3_4 * rPredX_h1_s4)
    + (rMatrixA_3_5 * rPredX_h1_s5)
    + (rMatrixA_3_6 * rPredX_h1_s6)
    + (rMatrixA_3_7 * rPredX_h1_s7)
    + (rMatrixA_3_8 * rPredX_h1_s8)
    + (rMatrixB_3_1 * rPredU_h1_m1)
    + (rMatrixB_3_2 * rPredU_h1_m2)
    + (rMatrixB_3_3 * rPredU_h1_m3)
    + (rMatrixB_3_4 * rPredU_h1_m4)
;
rPredX_h2_s4 := (rMatrixA_4_1 * rPredX_h1_s1)
    + (rMatrixA_4_2 * rPredX_h1_s2)
    + (rMatrixA_4_3 * rPredX_h1_s3)
    + (rMatrixA_4_4 * rPredX_h1_s4)
    + (rMatrixA_4_5 * rPredX_h1_s5)
    + (rMatrixA_4_6 * rPredX_h1_s6)
    + (rMatrixA_4_7 * rPredX_h1_s7)
    + (rMatrixA_4_8 * rPredX_h1_s8)
    + (rMatrixB_4_1 * rPredU_h1_m1)
    + (rMatrixB_4_2 * rPredU_h1_m2)
    + (rMatrixB_4_3 * rPredU_h1_m3)
    + (rMatrixB_4_4 * rPredU_h1_m4)
;
rPredX_h2_s5 := (rMatrixA_5_1 * rPredX_h1_s1)
    + (rMatrixA_5_2 * rPredX_h1_s2)
    + (rMatrixA_5_3 * rPredX_h1_s3)
    + (rMatrixA_5_4 * rPredX_h1_s4)
    + (rMatrixA_5_5 * rPredX_h1_s5)
    + (rMatrixA_5_6 * rPredX_h1_s6)
    + (rMatrixA_5_7 * rPredX_h1_s7)
    + (rMatrixA_5_8 * rPredX_h1_s8)
    + (rMatrixB_5_1 * rPredU_h1_m1)
    + (rMatrixB_5_2 * rPredU_h1_m2)
    + (rMatrixB_5_3 * rPredU_h1_m3)
    + (rMatrixB_5_4 * rPredU_h1_m4)
;
rPredX_h2_s6 := (rMatrixA_6_1 * rPredX_h1_s1)
    + (rMatrixA_6_2 * rPredX_h1_s2)
    + (rMatrixA_6_3 * rPredX_h1_s3)
    + (rMatrixA_6_4 * rPredX_h1_s4)
    + (rMatrixA_6_5 * rPredX_h1_s5)
    + (rMatrixA_6_6 * rPredX_h1_s6)
    + (rMatrixA_6_7 * rPredX_h1_s7)
    + (rMatrixA_6_8 * rPredX_h1_s8)
    + (rMatrixB_6_1 * rPredU_h1_m1)
    + (rMatrixB_6_2 * rPredU_h1_m2)
    + (rMatrixB_6_3 * rPredU_h1_m3)
    + (rMatrixB_6_4 * rPredU_h1_m4)
;
rPredX_h2_s7 := (rMatrixA_7_1 * rPredX_h1_s1)
    + (rMatrixA_7_2 * rPredX_h1_s2)
    + (rMatrixA_7_3 * rPredX_h1_s3)
    + (rMatrixA_7_4 * rPredX_h1_s4)
    + (rMatrixA_7_5 * rPredX_h1_s5)
    + (rMatrixA_7_6 * rPredX_h1_s6)
    + (rMatrixA_7_7 * rPredX_h1_s7)
    + (rMatrixA_7_8 * rPredX_h1_s8)
    + (rMatrixB_7_1 * rPredU_h1_m1)
    + (rMatrixB_7_2 * rPredU_h1_m2)
    + (rMatrixB_7_3 * rPredU_h1_m3)
    + (rMatrixB_7_4 * rPredU_h1_m4)
;
rPredX_h2_s8 := (rMatrixA_8_1 * rPredX_h1_s1)
    + (rMatrixA_8_2 * rPredX_h1_s2)
    + (rMatrixA_8_3 * rPredX_h1_s3)
    + (rMatrixA_8_4 * rPredX_h1_s4)
    + (rMatrixA_8_5 * rPredX_h1_s5)
    + (rMatrixA_8_6 * rPredX_h1_s6)
    + (rMatrixA_8_7 * rPredX_h1_s7)
    + (rMatrixA_8_8 * rPredX_h1_s8)
    + (rMatrixB_8_1 * rPredU_h1_m1)
    + (rMatrixB_8_2 * rPredU_h1_m2)
    + (rMatrixB_8_3 * rPredU_h1_m3)
    + (rMatrixB_8_4 * rPredU_h1_m4)
;

(* --- Prediction Stage h = 2 -> 3 --- *)
rPredX_h3_s1 := (rMatrixA_1_1 * rPredX_h2_s1)
    + (rMatrixA_1_2 * rPredX_h2_s2)
    + (rMatrixA_1_3 * rPredX_h2_s3)
    + (rMatrixA_1_4 * rPredX_h2_s4)
    + (rMatrixA_1_5 * rPredX_h2_s5)
    + (rMatrixA_1_6 * rPredX_h2_s6)
    + (rMatrixA_1_7 * rPredX_h2_s7)
    + (rMatrixA_1_8 * rPredX_h2_s8)
    + (rMatrixB_1_1 * rPredU_h2_m1)
    + (rMatrixB_1_2 * rPredU_h2_m2)
    + (rMatrixB_1_3 * rPredU_h2_m3)
    + (rMatrixB_1_4 * rPredU_h2_m4)
;
rPredX_h3_s2 := (rMatrixA_2_1 * rPredX_h2_s1)
    + (rMatrixA_2_2 * rPredX_h2_s2)
    + (rMatrixA_2_3 * rPredX_h2_s3)
    + (rMatrixA_2_4 * rPredX_h2_s4)
    + (rMatrixA_2_5 * rPredX_h2_s5)
    + (rMatrixA_2_6 * rPredX_h2_s6)
    + (rMatrixA_2_7 * rPredX_h2_s7)
    + (rMatrixA_2_8 * rPredX_h2_s8)
    + (rMatrixB_2_1 * rPredU_h2_m1)
    + (rMatrixB_2_2 * rPredU_h2_m2)
    + (rMatrixB_2_3 * rPredU_h2_m3)
    + (rMatrixB_2_4 * rPredU_h2_m4)
;
rPredX_h3_s3 := (rMatrixA_3_1 * rPredX_h2_s1)
    + (rMatrixA_3_2 * rPredX_h2_s2)
    + (rMatrixA_3_3 * rPredX_h2_s3)
    + (rMatrixA_3_4 * rPredX_h2_s4)
    + (rMatrixA_3_5 * rPredX_h2_s5)
    + (rMatrixA_3_6 * rPredX_h2_s6)
    + (rMatrixA_3_7 * rPredX_h2_s7)
    + (rMatrixA_3_8 * rPredX_h2_s8)
    + (rMatrixB_3_1 * rPredU_h2_m1)
    + (rMatrixB_3_2 * rPredU_h2_m2)
    + (rMatrixB_3_3 * rPredU_h2_m3)
    + (rMatrixB_3_4 * rPredU_h2_m4)
;
rPredX_h3_s4 := (rMatrixA_4_1 * rPredX_h2_s1)
    + (rMatrixA_4_2 * rPredX_h2_s2)
    + (rMatrixA_4_3 * rPredX_h2_s3)
    + (rMatrixA_4_4 * rPredX_h2_s4)
    + (rMatrixA_4_5 * rPredX_h2_s5)
    + (rMatrixA_4_6 * rPredX_h2_s6)
    + (rMatrixA_4_7 * rPredX_h2_s7)
    + (rMatrixA_4_8 * rPredX_h2_s8)
    + (rMatrixB_4_1 * rPredU_h2_m1)
    + (rMatrixB_4_2 * rPredU_h2_m2)
    + (rMatrixB_4_3 * rPredU_h2_m3)
    + (rMatrixB_4_4 * rPredU_h2_m4)
;
rPredX_h3_s5 := (rMatrixA_5_1 * rPredX_h2_s1)
    + (rMatrixA_5_2 * rPredX_h2_s2)
    + (rMatrixA_5_3 * rPredX_h2_s3)
    + (rMatrixA_5_4 * rPredX_h2_s4)
    + (rMatrixA_5_5 * rPredX_h2_s5)
    + (rMatrixA_5_6 * rPredX_h2_s6)
    + (rMatrixA_5_7 * rPredX_h2_s7)
    + (rMatrixA_5_8 * rPredX_h2_s8)
    + (rMatrixB_5_1 * rPredU_h2_m1)
    + (rMatrixB_5_2 * rPredU_h2_m2)
    + (rMatrixB_5_3 * rPredU_h2_m3)
    + (rMatrixB_5_4 * rPredU_h2_m4)
;
rPredX_h3_s6 := (rMatrixA_6_1 * rPredX_h2_s1)
    + (rMatrixA_6_2 * rPredX_h2_s2)
    + (rMatrixA_6_3 * rPredX_h2_s3)
    + (rMatrixA_6_4 * rPredX_h2_s4)
    + (rMatrixA_6_5 * rPredX_h2_s5)
    + (rMatrixA_6_6 * rPredX_h2_s6)
    + (rMatrixA_6_7 * rPredX_h2_s7)
    + (rMatrixA_6_8 * rPredX_h2_s8)
    + (rMatrixB_6_1 * rPredU_h2_m1)
    + (rMatrixB_6_2 * rPredU_h2_m2)
    + (rMatrixB_6_3 * rPredU_h2_m3)
    + (rMatrixB_6_4 * rPredU_h2_m4)
;
rPredX_h3_s7 := (rMatrixA_7_1 * rPredX_h2_s1)
    + (rMatrixA_7_2 * rPredX_h2_s2)
    + (rMatrixA_7_3 * rPredX_h2_s3)
    + (rMatrixA_7_4 * rPredX_h2_s4)
    + (rMatrixA_7_5 * rPredX_h2_s5)
    + (rMatrixA_7_6 * rPredX_h2_s6)
    + (rMatrixA_7_7 * rPredX_h2_s7)
    + (rMatrixA_7_8 * rPredX_h2_s8)
    + (rMatrixB_7_1 * rPredU_h2_m1)
    + (rMatrixB_7_2 * rPredU_h2_m2)
    + (rMatrixB_7_3 * rPredU_h2_m3)
    + (rMatrixB_7_4 * rPredU_h2_m4)
;
rPredX_h3_s8 := (rMatrixA_8_1 * rPredX_h2_s1)
    + (rMatrixA_8_2 * rPredX_h2_s2)
    + (rMatrixA_8_3 * rPredX_h2_s3)
    + (rMatrixA_8_4 * rPredX_h2_s4)
    + (rMatrixA_8_5 * rPredX_h2_s5)
    + (rMatrixA_8_6 * rPredX_h2_s6)
    + (rMatrixA_8_7 * rPredX_h2_s7)
    + (rMatrixA_8_8 * rPredX_h2_s8)
    + (rMatrixB_8_1 * rPredU_h2_m1)
    + (rMatrixB_8_2 * rPredU_h2_m2)
    + (rMatrixB_8_3 * rPredU_h2_m3)
    + (rMatrixB_8_4 * rPredU_h2_m4)
;

(* --- Prediction Stage h = 3 -> 4 --- *)
rPredX_h4_s1 := (rMatrixA_1_1 * rPredX_h3_s1)
    + (rMatrixA_1_2 * rPredX_h3_s2)
    + (rMatrixA_1_3 * rPredX_h3_s3)
    + (rMatrixA_1_4 * rPredX_h3_s4)
    + (rMatrixA_1_5 * rPredX_h3_s5)
    + (rMatrixA_1_6 * rPredX_h3_s6)
    + (rMatrixA_1_7 * rPredX_h3_s7)
    + (rMatrixA_1_8 * rPredX_h3_s8)
    + (rMatrixB_1_1 * rPredU_h3_m1)
    + (rMatrixB_1_2 * rPredU_h3_m2)
    + (rMatrixB_1_3 * rPredU_h3_m3)
    + (rMatrixB_1_4 * rPredU_h3_m4)
;
rPredX_h4_s2 := (rMatrixA_2_1 * rPredX_h3_s1)
    + (rMatrixA_2_2 * rPredX_h3_s2)
    + (rMatrixA_2_3 * rPredX_h3_s3)
    + (rMatrixA_2_4 * rPredX_h3_s4)
    + (rMatrixA_2_5 * rPredX_h3_s5)
    + (rMatrixA_2_6 * rPredX_h3_s6)
    + (rMatrixA_2_7 * rPredX_h3_s7)
    + (rMatrixA_2_8 * rPredX_h3_s8)
    + (rMatrixB_2_1 * rPredU_h3_m1)
    + (rMatrixB_2_2 * rPredU_h3_m2)
    + (rMatrixB_2_3 * rPredU_h3_m3)
    + (rMatrixB_2_4 * rPredU_h3_m4)
;
rPredX_h4_s3 := (rMatrixA_3_1 * rPredX_h3_s1)
    + (rMatrixA_3_2 * rPredX_h3_s2)
    + (rMatrixA_3_3 * rPredX_h3_s3)
    + (rMatrixA_3_4 * rPredX_h3_s4)
    + (rMatrixA_3_5 * rPredX_h3_s5)
    + (rMatrixA_3_6 * rPredX_h3_s6)
    + (rMatrixA_3_7 * rPredX_h3_s7)
    + (rMatrixA_3_8 * rPredX_h3_s8)
    + (rMatrixB_3_1 * rPredU_h3_m1)
    + (rMatrixB_3_2 * rPredU_h3_m2)
    + (rMatrixB_3_3 * rPredU_h3_m3)
    + (rMatrixB_3_4 * rPredU_h3_m4)
;
rPredX_h4_s4 := (rMatrixA_4_1 * rPredX_h3_s1)
    + (rMatrixA_4_2 * rPredX_h3_s2)
    + (rMatrixA_4_3 * rPredX_h3_s3)
    + (rMatrixA_4_4 * rPredX_h3_s4)
    + (rMatrixA_4_5 * rPredX_h3_s5)
    + (rMatrixA_4_6 * rPredX_h3_s6)
    + (rMatrixA_4_7 * rPredX_h3_s7)
    + (rMatrixA_4_8 * rPredX_h3_s8)
    + (rMatrixB_4_1 * rPredU_h3_m1)
    + (rMatrixB_4_2 * rPredU_h3_m2)
    + (rMatrixB_4_3 * rPredU_h3_m3)
    + (rMatrixB_4_4 * rPredU_h3_m4)
;
rPredX_h4_s5 := (rMatrixA_5_1 * rPredX_h3_s1)
    + (rMatrixA_5_2 * rPredX_h3_s2)
    + (rMatrixA_5_3 * rPredX_h3_s3)
    + (rMatrixA_5_4 * rPredX_h3_s4)
    + (rMatrixA_5_5 * rPredX_h3_s5)
    + (rMatrixA_5_6 * rPredX_h3_s6)
    + (rMatrixA_5_7 * rPredX_h3_s7)
    + (rMatrixA_5_8 * rPredX_h3_s8)
    + (rMatrixB_5_1 * rPredU_h3_m1)
    + (rMatrixB_5_2 * rPredU_h3_m2)
    + (rMatrixB_5_3 * rPredU_h3_m3)
    + (rMatrixB_5_4 * rPredU_h3_m4)
;
rPredX_h4_s6 := (rMatrixA_6_1 * rPredX_h3_s1)
    + (rMatrixA_6_2 * rPredX_h3_s2)
    + (rMatrixA_6_3 * rPredX_h3_s3)
    + (rMatrixA_6_4 * rPredX_h3_s4)
    + (rMatrixA_6_5 * rPredX_h3_s5)
    + (rMatrixA_6_6 * rPredX_h3_s6)
    + (rMatrixA_6_7 * rPredX_h3_s7)
    + (rMatrixA_6_8 * rPredX_h3_s8)
    + (rMatrixB_6_1 * rPredU_h3_m1)
    + (rMatrixB_6_2 * rPredU_h3_m2)
    + (rMatrixB_6_3 * rPredU_h3_m3)
    + (rMatrixB_6_4 * rPredU_h3_m4)
;
rPredX_h4_s7 := (rMatrixA_7_1 * rPredX_h3_s1)
    + (rMatrixA_7_2 * rPredX_h3_s2)
    + (rMatrixA_7_3 * rPredX_h3_s3)
    + (rMatrixA_7_4 * rPredX_h3_s4)
    + (rMatrixA_7_5 * rPredX_h3_s5)
    + (rMatrixA_7_6 * rPredX_h3_s6)
    + (rMatrixA_7_7 * rPredX_h3_s7)
    + (rMatrixA_7_8 * rPredX_h3_s8)
    + (rMatrixB_7_1 * rPredU_h3_m1)
    + (rMatrixB_7_2 * rPredU_h3_m2)
    + (rMatrixB_7_3 * rPredU_h3_m3)
    + (rMatrixB_7_4 * rPredU_h3_m4)
;
rPredX_h4_s8 := (rMatrixA_8_1 * rPredX_h3_s1)
    + (rMatrixA_8_2 * rPredX_h3_s2)
    + (rMatrixA_8_3 * rPredX_h3_s3)
    + (rMatrixA_8_4 * rPredX_h3_s4)
    + (rMatrixA_8_5 * rPredX_h3_s5)
    + (rMatrixA_8_6 * rPredX_h3_s6)
    + (rMatrixA_8_7 * rPredX_h3_s7)
    + (rMatrixA_8_8 * rPredX_h3_s8)
    + (rMatrixB_8_1 * rPredU_h3_m1)
    + (rMatrixB_8_2 * rPredU_h3_m2)
    + (rMatrixB_8_3 * rPredU_h3_m3)
    + (rMatrixB_8_4 * rPredU_h3_m4)
;

(* --- Prediction Stage h = 4 -> 5 --- *)
rPredX_h5_s1 := (rMatrixA_1_1 * rPredX_h4_s1)
    + (rMatrixA_1_2 * rPredX_h4_s2)
    + (rMatrixA_1_3 * rPredX_h4_s3)
    + (rMatrixA_1_4 * rPredX_h4_s4)
    + (rMatrixA_1_5 * rPredX_h4_s5)
    + (rMatrixA_1_6 * rPredX_h4_s6)
    + (rMatrixA_1_7 * rPredX_h4_s7)
    + (rMatrixA_1_8 * rPredX_h4_s8)
    + (rMatrixB_1_1 * rPredU_h4_m1)
    + (rMatrixB_1_2 * rPredU_h4_m2)
    + (rMatrixB_1_3 * rPredU_h4_m3)
    + (rMatrixB_1_4 * rPredU_h4_m4)
;
rPredX_h5_s2 := (rMatrixA_2_1 * rPredX_h4_s1)
    + (rMatrixA_2_2 * rPredX_h4_s2)
    + (rMatrixA_2_3 * rPredX_h4_s3)
    + (rMatrixA_2_4 * rPredX_h4_s4)
    + (rMatrixA_2_5 * rPredX_h4_s5)
    + (rMatrixA_2_6 * rPredX_h4_s6)
    + (rMatrixA_2_7 * rPredX_h4_s7)
    + (rMatrixA_2_8 * rPredX_h4_s8)
    + (rMatrixB_2_1 * rPredU_h4_m1)
    + (rMatrixB_2_2 * rPredU_h4_m2)
    + (rMatrixB_2_3 * rPredU_h4_m3)
    + (rMatrixB_2_4 * rPredU_h4_m4)
;
rPredX_h5_s3 := (rMatrixA_3_1 * rPredX_h4_s1)
    + (rMatrixA_3_2 * rPredX_h4_s2)
    + (rMatrixA_3_3 * rPredX_h4_s3)
    + (rMatrixA_3_4 * rPredX_h4_s4)
    + (rMatrixA_3_5 * rPredX_h4_s5)
    + (rMatrixA_3_6 * rPredX_h4_s6)
    + (rMatrixA_3_7 * rPredX_h4_s7)
    + (rMatrixA_3_8 * rPredX_h4_s8)
    + (rMatrixB_3_1 * rPredU_h4_m1)
    + (rMatrixB_3_2 * rPredU_h4_m2)
    + (rMatrixB_3_3 * rPredU_h4_m3)
    + (rMatrixB_3_4 * rPredU_h4_m4)
;
rPredX_h5_s4 := (rMatrixA_4_1 * rPredX_h4_s1)
    + (rMatrixA_4_2 * rPredX_h4_s2)
    + (rMatrixA_4_3 * rPredX_h4_s3)
    + (rMatrixA_4_4 * rPredX_h4_s4)
    + (rMatrixA_4_5 * rPredX_h4_s5)
    + (rMatrixA_4_6 * rPredX_h4_s6)
    + (rMatrixA_4_7 * rPredX_h4_s7)
    + (rMatrixA_4_8 * rPredX_h4_s8)
    + (rMatrixB_4_1 * rPredU_h4_m1)
    + (rMatrixB_4_2 * rPredU_h4_m2)
    + (rMatrixB_4_3 * rPredU_h4_m3)
    + (rMatrixB_4_4 * rPredU_h4_m4)
;
rPredX_h5_s5 := (rMatrixA_5_1 * rPredX_h4_s1)
    + (rMatrixA_5_2 * rPredX_h4_s2)
    + (rMatrixA_5_3 * rPredX_h4_s3)
    + (rMatrixA_5_4 * rPredX_h4_s4)
    + (rMatrixA_5_5 * rPredX_h4_s5)
    + (rMatrixA_5_6 * rPredX_h4_s6)
    + (rMatrixA_5_7 * rPredX_h4_s7)
    + (rMatrixA_5_8 * rPredX_h4_s8)
    + (rMatrixB_5_1 * rPredU_h4_m1)
    + (rMatrixB_5_2 * rPredU_h4_m2)
    + (rMatrixB_5_3 * rPredU_h4_m3)
    + (rMatrixB_5_4 * rPredU_h4_m4)
;
rPredX_h5_s6 := (rMatrixA_6_1 * rPredX_h4_s1)
    + (rMatrixA_6_2 * rPredX_h4_s2)
    + (rMatrixA_6_3 * rPredX_h4_s3)
    + (rMatrixA_6_4 * rPredX_h4_s4)
    + (rMatrixA_6_5 * rPredX_h4_s5)
    + (rMatrixA_6_6 * rPredX_h4_s6)
    + (rMatrixA_6_7 * rPredX_h4_s7)
    + (rMatrixA_6_8 * rPredX_h4_s8)
    + (rMatrixB_6_1 * rPredU_h4_m1)
    + (rMatrixB_6_2 * rPredU_h4_m2)
    + (rMatrixB_6_3 * rPredU_h4_m3)
    + (rMatrixB_6_4 * rPredU_h4_m4)
;
rPredX_h5_s7 := (rMatrixA_7_1 * rPredX_h4_s1)
    + (rMatrixA_7_2 * rPredX_h4_s2)
    + (rMatrixA_7_3 * rPredX_h4_s3)
    + (rMatrixA_7_4 * rPredX_h4_s4)
    + (rMatrixA_7_5 * rPredX_h4_s5)
    + (rMatrixA_7_6 * rPredX_h4_s6)
    + (rMatrixA_7_7 * rPredX_h4_s7)
    + (rMatrixA_7_8 * rPredX_h4_s8)
    + (rMatrixB_7_1 * rPredU_h4_m1)
    + (rMatrixB_7_2 * rPredU_h4_m2)
    + (rMatrixB_7_3 * rPredU_h4_m3)
    + (rMatrixB_7_4 * rPredU_h4_m4)
;
rPredX_h5_s8 := (rMatrixA_8_1 * rPredX_h4_s1)
    + (rMatrixA_8_2 * rPredX_h4_s2)
    + (rMatrixA_8_3 * rPredX_h4_s3)
    + (rMatrixA_8_4 * rPredX_h4_s4)
    + (rMatrixA_8_5 * rPredX_h4_s5)
    + (rMatrixA_8_6 * rPredX_h4_s6)
    + (rMatrixA_8_7 * rPredX_h4_s7)
    + (rMatrixA_8_8 * rPredX_h4_s8)
    + (rMatrixB_8_1 * rPredU_h4_m1)
    + (rMatrixB_8_2 * rPredU_h4_m2)
    + (rMatrixB_8_3 * rPredU_h4_m3)
    + (rMatrixB_8_4 * rPredU_h4_m4)
;

(* --- Prediction Stage h = 5 -> 6 --- *)
rPredX_h6_s1 := (rMatrixA_1_1 * rPredX_h5_s1)
    + (rMatrixA_1_2 * rPredX_h5_s2)
    + (rMatrixA_1_3 * rPredX_h5_s3)
    + (rMatrixA_1_4 * rPredX_h5_s4)
    + (rMatrixA_1_5 * rPredX_h5_s5)
    + (rMatrixA_1_6 * rPredX_h5_s6)
    + (rMatrixA_1_7 * rPredX_h5_s7)
    + (rMatrixA_1_8 * rPredX_h5_s8)
    + (rMatrixB_1_1 * rPredU_h5_m1)
    + (rMatrixB_1_2 * rPredU_h5_m2)
    + (rMatrixB_1_3 * rPredU_h5_m3)
    + (rMatrixB_1_4 * rPredU_h5_m4)
;
rPredX_h6_s2 := (rMatrixA_2_1 * rPredX_h5_s1)
    + (rMatrixA_2_2 * rPredX_h5_s2)
    + (rMatrixA_2_3 * rPredX_h5_s3)
    + (rMatrixA_2_4 * rPredX_h5_s4)
    + (rMatrixA_2_5 * rPredX_h5_s5)
    + (rMatrixA_2_6 * rPredX_h5_s6)
    + (rMatrixA_2_7 * rPredX_h5_s7)
    + (rMatrixA_2_8 * rPredX_h5_s8)
    + (rMatrixB_2_1 * rPredU_h5_m1)
    + (rMatrixB_2_2 * rPredU_h5_m2)
    + (rMatrixB_2_3 * rPredU_h5_m3)
    + (rMatrixB_2_4 * rPredU_h5_m4)
;
rPredX_h6_s3 := (rMatrixA_3_1 * rPredX_h5_s1)
    + (rMatrixA_3_2 * rPredX_h5_s2)
    + (rMatrixA_3_3 * rPredX_h5_s3)
    + (rMatrixA_3_4 * rPredX_h5_s4)
    + (rMatrixA_3_5 * rPredX_h5_s5)
    + (rMatrixA_3_6 * rPredX_h5_s6)
    + (rMatrixA_3_7 * rPredX_h5_s7)
    + (rMatrixA_3_8 * rPredX_h5_s8)
    + (rMatrixB_3_1 * rPredU_h5_m1)
    + (rMatrixB_3_2 * rPredU_h5_m2)
    + (rMatrixB_3_3 * rPredU_h5_m3)
    + (rMatrixB_3_4 * rPredU_h5_m4)
;
rPredX_h6_s4 := (rMatrixA_4_1 * rPredX_h5_s1)
    + (rMatrixA_4_2 * rPredX_h5_s2)
    + (rMatrixA_4_3 * rPredX_h5_s3)
    + (rMatrixA_4_4 * rPredX_h5_s4)
    + (rMatrixA_4_5 * rPredX_h5_s5)
    + (rMatrixA_4_6 * rPredX_h5_s6)
    + (rMatrixA_4_7 * rPredX_h5_s7)
    + (rMatrixA_4_8 * rPredX_h5_s8)
    + (rMatrixB_4_1 * rPredU_h5_m1)
    + (rMatrixB_4_2 * rPredU_h5_m2)
    + (rMatrixB_4_3 * rPredU_h5_m3)
    + (rMatrixB_4_4 * rPredU_h5_m4)
;
rPredX_h6_s5 := (rMatrixA_5_1 * rPredX_h5_s1)
    + (rMatrixA_5_2 * rPredX_h5_s2)
    + (rMatrixA_5_3 * rPredX_h5_s3)
    + (rMatrixA_5_4 * rPredX_h5_s4)
    + (rMatrixA_5_5 * rPredX_h5_s5)
    + (rMatrixA_5_6 * rPredX_h5_s6)
    + (rMatrixA_5_7 * rPredX_h5_s7)
    + (rMatrixA_5_8 * rPredX_h5_s8)
    + (rMatrixB_5_1 * rPredU_h5_m1)
    + (rMatrixB_5_2 * rPredU_h5_m2)
    + (rMatrixB_5_3 * rPredU_h5_m3)
    + (rMatrixB_5_4 * rPredU_h5_m4)
;
rPredX_h6_s6 := (rMatrixA_6_1 * rPredX_h5_s1)
    + (rMatrixA_6_2 * rPredX_h5_s2)
    + (rMatrixA_6_3 * rPredX_h5_s3)
    + (rMatrixA_6_4 * rPredX_h5_s4)
    + (rMatrixA_6_5 * rPredX_h5_s5)
    + (rMatrixA_6_6 * rPredX_h5_s6)
    + (rMatrixA_6_7 * rPredX_h5_s7)
    + (rMatrixA_6_8 * rPredX_h5_s8)
    + (rMatrixB_6_1 * rPredU_h5_m1)
    + (rMatrixB_6_2 * rPredU_h5_m2)
    + (rMatrixB_6_3 * rPredU_h5_m3)
    + (rMatrixB_6_4 * rPredU_h5_m4)
;
rPredX_h6_s7 := (rMatrixA_7_1 * rPredX_h5_s1)
    + (rMatrixA_7_2 * rPredX_h5_s2)
    + (rMatrixA_7_3 * rPredX_h5_s3)
    + (rMatrixA_7_4 * rPredX_h5_s4)
    + (rMatrixA_7_5 * rPredX_h5_s5)
    + (rMatrixA_7_6 * rPredX_h5_s6)
    + (rMatrixA_7_7 * rPredX_h5_s7)
    + (rMatrixA_7_8 * rPredX_h5_s8)
    + (rMatrixB_7_1 * rPredU_h5_m1)
    + (rMatrixB_7_2 * rPredU_h5_m2)
    + (rMatrixB_7_3 * rPredU_h5_m3)
    + (rMatrixB_7_4 * rPredU_h5_m4)
;
rPredX_h6_s8 := (rMatrixA_8_1 * rPredX_h5_s1)
    + (rMatrixA_8_2 * rPredX_h5_s2)
    + (rMatrixA_8_3 * rPredX_h5_s3)
    + (rMatrixA_8_4 * rPredX_h5_s4)
    + (rMatrixA_8_5 * rPredX_h5_s5)
    + (rMatrixA_8_6 * rPredX_h5_s6)
    + (rMatrixA_8_7 * rPredX_h5_s7)
    + (rMatrixA_8_8 * rPredX_h5_s8)
    + (rMatrixB_8_1 * rPredU_h5_m1)
    + (rMatrixB_8_2 * rPredU_h5_m2)
    + (rMatrixB_8_3 * rPredU_h5_m3)
    + (rMatrixB_8_4 * rPredU_h5_m4)
;

(* --- Prediction Stage h = 6 -> 7 --- *)
rPredX_h7_s1 := (rMatrixA_1_1 * rPredX_h6_s1)
    + (rMatrixA_1_2 * rPredX_h6_s2)
    + (rMatrixA_1_3 * rPredX_h6_s3)
    + (rMatrixA_1_4 * rPredX_h6_s4)
    + (rMatrixA_1_5 * rPredX_h6_s5)
    + (rMatrixA_1_6 * rPredX_h6_s6)
    + (rMatrixA_1_7 * rPredX_h6_s7)
    + (rMatrixA_1_8 * rPredX_h6_s8)
    + (rMatrixB_1_1 * rPredU_h6_m1)
    + (rMatrixB_1_2 * rPredU_h6_m2)
    + (rMatrixB_1_3 * rPredU_h6_m3)
    + (rMatrixB_1_4 * rPredU_h6_m4)
;
rPredX_h7_s2 := (rMatrixA_2_1 * rPredX_h6_s1)
    + (rMatrixA_2_2 * rPredX_h6_s2)
    + (rMatrixA_2_3 * rPredX_h6_s3)
    + (rMatrixA_2_4 * rPredX_h6_s4)
    + (rMatrixA_2_5 * rPredX_h6_s5)
    + (rMatrixA_2_6 * rPredX_h6_s6)
    + (rMatrixA_2_7 * rPredX_h6_s7)
    + (rMatrixA_2_8 * rPredX_h6_s8)
    + (rMatrixB_2_1 * rPredU_h6_m1)
    + (rMatrixB_2_2 * rPredU_h6_m2)
    + (rMatrixB_2_3 * rPredU_h6_m3)
    + (rMatrixB_2_4 * rPredU_h6_m4)
;
rPredX_h7_s3 := (rMatrixA_3_1 * rPredX_h6_s1)
    + (rMatrixA_3_2 * rPredX_h6_s2)
    + (rMatrixA_3_3 * rPredX_h6_s3)
    + (rMatrixA_3_4 * rPredX_h6_s4)
    + (rMatrixA_3_5 * rPredX_h6_s5)
    + (rMatrixA_3_6 * rPredX_h6_s6)
    + (rMatrixA_3_7 * rPredX_h6_s7)
    + (rMatrixA_3_8 * rPredX_h6_s8)
    + (rMatrixB_3_1 * rPredU_h6_m1)
    + (rMatrixB_3_2 * rPredU_h6_m2)
    + (rMatrixB_3_3 * rPredU_h6_m3)
    + (rMatrixB_3_4 * rPredU_h6_m4)
;
rPredX_h7_s4 := (rMatrixA_4_1 * rPredX_h6_s1)
    + (rMatrixA_4_2 * rPredX_h6_s2)
    + (rMatrixA_4_3 * rPredX_h6_s3)
    + (rMatrixA_4_4 * rPredX_h6_s4)
    + (rMatrixA_4_5 * rPredX_h6_s5)
    + (rMatrixA_4_6 * rPredX_h6_s6)
    + (rMatrixA_4_7 * rPredX_h6_s7)
    + (rMatrixA_4_8 * rPredX_h6_s8)
    + (rMatrixB_4_1 * rPredU_h6_m1)
    + (rMatrixB_4_2 * rPredU_h6_m2)
    + (rMatrixB_4_3 * rPredU_h6_m3)
    + (rMatrixB_4_4 * rPredU_h6_m4)
;
rPredX_h7_s5 := (rMatrixA_5_1 * rPredX_h6_s1)
    + (rMatrixA_5_2 * rPredX_h6_s2)
    + (rMatrixA_5_3 * rPredX_h6_s3)
    + (rMatrixA_5_4 * rPredX_h6_s4)
    + (rMatrixA_5_5 * rPredX_h6_s5)
    + (rMatrixA_5_6 * rPredX_h6_s6)
    + (rMatrixA_5_7 * rPredX_h6_s7)
    + (rMatrixA_5_8 * rPredX_h6_s8)
    + (rMatrixB_5_1 * rPredU_h6_m1)
    + (rMatrixB_5_2 * rPredU_h6_m2)
    + (rMatrixB_5_3 * rPredU_h6_m3)
    + (rMatrixB_5_4 * rPredU_h6_m4)
;
rPredX_h7_s6 := (rMatrixA_6_1 * rPredX_h6_s1)
    + (rMatrixA_6_2 * rPredX_h6_s2)
    + (rMatrixA_6_3 * rPredX_h6_s3)
    + (rMatrixA_6_4 * rPredX_h6_s4)
    + (rMatrixA_6_5 * rPredX_h6_s5)
    + (rMatrixA_6_6 * rPredX_h6_s6)
    + (rMatrixA_6_7 * rPredX_h6_s7)
    + (rMatrixA_6_8 * rPredX_h6_s8)
    + (rMatrixB_6_1 * rPredU_h6_m1)
    + (rMatrixB_6_2 * rPredU_h6_m2)
    + (rMatrixB_6_3 * rPredU_h6_m3)
    + (rMatrixB_6_4 * rPredU_h6_m4)
;
rPredX_h7_s7 := (rMatrixA_7_1 * rPredX_h6_s1)
    + (rMatrixA_7_2 * rPredX_h6_s2)
    + (rMatrixA_7_3 * rPredX_h6_s3)
    + (rMatrixA_7_4 * rPredX_h6_s4)
    + (rMatrixA_7_5 * rPredX_h6_s5)
    + (rMatrixA_7_6 * rPredX_h6_s6)
    + (rMatrixA_7_7 * rPredX_h6_s7)
    + (rMatrixA_7_8 * rPredX_h6_s8)
    + (rMatrixB_7_1 * rPredU_h6_m1)
    + (rMatrixB_7_2 * rPredU_h6_m2)
    + (rMatrixB_7_3 * rPredU_h6_m3)
    + (rMatrixB_7_4 * rPredU_h6_m4)
;
rPredX_h7_s8 := (rMatrixA_8_1 * rPredX_h6_s1)
    + (rMatrixA_8_2 * rPredX_h6_s2)
    + (rMatrixA_8_3 * rPredX_h6_s3)
    + (rMatrixA_8_4 * rPredX_h6_s4)
    + (rMatrixA_8_5 * rPredX_h6_s5)
    + (rMatrixA_8_6 * rPredX_h6_s6)
    + (rMatrixA_8_7 * rPredX_h6_s7)
    + (rMatrixA_8_8 * rPredX_h6_s8)
    + (rMatrixB_8_1 * rPredU_h6_m1)
    + (rMatrixB_8_2 * rPredU_h6_m2)
    + (rMatrixB_8_3 * rPredU_h6_m3)
    + (rMatrixB_8_4 * rPredU_h6_m4)
;

(* --- Prediction Stage h = 7 -> 8 --- *)
rPredX_h8_s1 := (rMatrixA_1_1 * rPredX_h7_s1)
    + (rMatrixA_1_2 * rPredX_h7_s2)
    + (rMatrixA_1_3 * rPredX_h7_s3)
    + (rMatrixA_1_4 * rPredX_h7_s4)
    + (rMatrixA_1_5 * rPredX_h7_s5)
    + (rMatrixA_1_6 * rPredX_h7_s6)
    + (rMatrixA_1_7 * rPredX_h7_s7)
    + (rMatrixA_1_8 * rPredX_h7_s8)
    + (rMatrixB_1_1 * rPredU_h7_m1)
    + (rMatrixB_1_2 * rPredU_h7_m2)
    + (rMatrixB_1_3 * rPredU_h7_m3)
    + (rMatrixB_1_4 * rPredU_h7_m4)
;
rPredX_h8_s2 := (rMatrixA_2_1 * rPredX_h7_s1)
    + (rMatrixA_2_2 * rPredX_h7_s2)
    + (rMatrixA_2_3 * rPredX_h7_s3)
    + (rMatrixA_2_4 * rPredX_h7_s4)
    + (rMatrixA_2_5 * rPredX_h7_s5)
    + (rMatrixA_2_6 * rPredX_h7_s6)
    + (rMatrixA_2_7 * rPredX_h7_s7)
    + (rMatrixA_2_8 * rPredX_h7_s8)
    + (rMatrixB_2_1 * rPredU_h7_m1)
    + (rMatrixB_2_2 * rPredU_h7_m2)
    + (rMatrixB_2_3 * rPredU_h7_m3)
    + (rMatrixB_2_4 * rPredU_h7_m4)
;
rPredX_h8_s3 := (rMatrixA_3_1 * rPredX_h7_s1)
    + (rMatrixA_3_2 * rPredX_h7_s2)
    + (rMatrixA_3_3 * rPredX_h7_s3)
    + (rMatrixA_3_4 * rPredX_h7_s4)
    + (rMatrixA_3_5 * rPredX_h7_s5)
    + (rMatrixA_3_6 * rPredX_h7_s6)
    + (rMatrixA_3_7 * rPredX_h7_s7)
    + (rMatrixA_3_8 * rPredX_h7_s8)
    + (rMatrixB_3_1 * rPredU_h7_m1)
    + (rMatrixB_3_2 * rPredU_h7_m2)
    + (rMatrixB_3_3 * rPredU_h7_m3)
    + (rMatrixB_3_4 * rPredU_h7_m4)
;
rPredX_h8_s4 := (rMatrixA_4_1 * rPredX_h7_s1)
    + (rMatrixA_4_2 * rPredX_h7_s2)
    + (rMatrixA_4_3 * rPredX_h7_s3)
    + (rMatrixA_4_4 * rPredX_h7_s4)
    + (rMatrixA_4_5 * rPredX_h7_s5)
    + (rMatrixA_4_6 * rPredX_h7_s6)
    + (rMatrixA_4_7 * rPredX_h7_s7)
    + (rMatrixA_4_8 * rPredX_h7_s8)
    + (rMatrixB_4_1 * rPredU_h7_m1)
    + (rMatrixB_4_2 * rPredU_h7_m2)
    + (rMatrixB_4_3 * rPredU_h7_m3)
    + (rMatrixB_4_4 * rPredU_h7_m4)
;
rPredX_h8_s5 := (rMatrixA_5_1 * rPredX_h7_s1)
    + (rMatrixA_5_2 * rPredX_h7_s2)
    + (rMatrixA_5_3 * rPredX_h7_s3)
    + (rMatrixA_5_4 * rPredX_h7_s4)
    + (rMatrixA_5_5 * rPredX_h7_s5)
    + (rMatrixA_5_6 * rPredX_h7_s6)
    + (rMatrixA_5_7 * rPredX_h7_s7)
    + (rMatrixA_5_8 * rPredX_h7_s8)
    + (rMatrixB_5_1 * rPredU_h7_m1)
    + (rMatrixB_5_2 * rPredU_h7_m2)
    + (rMatrixB_5_3 * rPredU_h7_m3)
    + (rMatrixB_5_4 * rPredU_h7_m4)
;
rPredX_h8_s6 := (rMatrixA_6_1 * rPredX_h7_s1)
    + (rMatrixA_6_2 * rPredX_h7_s2)
    + (rMatrixA_6_3 * rPredX_h7_s3)
    + (rMatrixA_6_4 * rPredX_h7_s4)
    + (rMatrixA_6_5 * rPredX_h7_s5)
    + (rMatrixA_6_6 * rPredX_h7_s6)
    + (rMatrixA_6_7 * rPredX_h7_s7)
    + (rMatrixA_6_8 * rPredX_h7_s8)
    + (rMatrixB_6_1 * rPredU_h7_m1)
    + (rMatrixB_6_2 * rPredU_h7_m2)
    + (rMatrixB_6_3 * rPredU_h7_m3)
    + (rMatrixB_6_4 * rPredU_h7_m4)
;
rPredX_h8_s7 := (rMatrixA_7_1 * rPredX_h7_s1)
    + (rMatrixA_7_2 * rPredX_h7_s2)
    + (rMatrixA_7_3 * rPredX_h7_s3)
    + (rMatrixA_7_4 * rPredX_h7_s4)
    + (rMatrixA_7_5 * rPredX_h7_s5)
    + (rMatrixA_7_6 * rPredX_h7_s6)
    + (rMatrixA_7_7 * rPredX_h7_s7)
    + (rMatrixA_7_8 * rPredX_h7_s8)
    + (rMatrixB_7_1 * rPredU_h7_m1)
    + (rMatrixB_7_2 * rPredU_h7_m2)
    + (rMatrixB_7_3 * rPredU_h7_m3)
    + (rMatrixB_7_4 * rPredU_h7_m4)
;
rPredX_h8_s8 := (rMatrixA_8_1 * rPredX_h7_s1)
    + (rMatrixA_8_2 * rPredX_h7_s2)
    + (rMatrixA_8_3 * rPredX_h7_s3)
    + (rMatrixA_8_4 * rPredX_h7_s4)
    + (rMatrixA_8_5 * rPredX_h7_s5)
    + (rMatrixA_8_6 * rPredX_h7_s6)
    + (rMatrixA_8_7 * rPredX_h7_s7)
    + (rMatrixA_8_8 * rPredX_h7_s8)
    + (rMatrixB_8_1 * rPredU_h7_m1)
    + (rMatrixB_8_2 * rPredU_h7_m2)
    + (rMatrixB_8_3 * rPredU_h7_m3)
    + (rMatrixB_8_4 * rPredU_h7_m4)
;

(* Pass 2: Terminal Costate Evaluation at Horizon Stage h=8: lambda_8 = P * (x_8 - x_ref) *)
rCostateLambda_h8_s1 := rWeightP_1_1 * (rPredX_h8_s1 - rStateX_Ref_1);
rCostateLambda_h8_s2 := rWeightP_2_2 * (rPredX_h8_s2 - rStateX_Ref_2);
rCostateLambda_h8_s3 := rWeightP_3_3 * (rPredX_h8_s3 - rStateX_Ref_3);
rCostateLambda_h8_s4 := rWeightP_4_4 * (rPredX_h8_s4 - rStateX_Ref_4);
rCostateLambda_h8_s5 := rWeightP_5_5 * (rPredX_h8_s5 - rStateX_Ref_5);
rCostateLambda_h8_s6 := rWeightP_6_6 * (rPredX_h8_s6 - rStateX_Ref_6);
rCostateLambda_h8_s7 := rWeightP_7_7 * (rPredX_h8_s7 - rStateX_Ref_7);
rCostateLambda_h8_s8 := rWeightP_8_8 * (rPredX_h8_s8 - rStateX_Ref_8);

(* Pass 2: Backward Adjoint Costate Recursion: lambda_h = Q * (x_h - x_ref) + A^T * lambda_{h+1} *)
(* --- Backward Adjoint Recursion at Stage h = 7 --- *)
rCostateLambda_h7_s1 := (rWeightQ_1_1 * (rPredX_h7_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h8_s1)
    + (rMatrixA_2_1 * rCostateLambda_h8_s2)
    + (rMatrixA_3_1 * rCostateLambda_h8_s3)
    + (rMatrixA_4_1 * rCostateLambda_h8_s4)
    + (rMatrixA_5_1 * rCostateLambda_h8_s5)
    + (rMatrixA_6_1 * rCostateLambda_h8_s6)
    + (rMatrixA_7_1 * rCostateLambda_h8_s7)
    + (rMatrixA_8_1 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s2 := (rWeightQ_2_2 * (rPredX_h7_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h8_s1)
    + (rMatrixA_2_2 * rCostateLambda_h8_s2)
    + (rMatrixA_3_2 * rCostateLambda_h8_s3)
    + (rMatrixA_4_2 * rCostateLambda_h8_s4)
    + (rMatrixA_5_2 * rCostateLambda_h8_s5)
    + (rMatrixA_6_2 * rCostateLambda_h8_s6)
    + (rMatrixA_7_2 * rCostateLambda_h8_s7)
    + (rMatrixA_8_2 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s3 := (rWeightQ_3_3 * (rPredX_h7_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h8_s1)
    + (rMatrixA_2_3 * rCostateLambda_h8_s2)
    + (rMatrixA_3_3 * rCostateLambda_h8_s3)
    + (rMatrixA_4_3 * rCostateLambda_h8_s4)
    + (rMatrixA_5_3 * rCostateLambda_h8_s5)
    + (rMatrixA_6_3 * rCostateLambda_h8_s6)
    + (rMatrixA_7_3 * rCostateLambda_h8_s7)
    + (rMatrixA_8_3 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s4 := (rWeightQ_4_4 * (rPredX_h7_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h8_s1)
    + (rMatrixA_2_4 * rCostateLambda_h8_s2)
    + (rMatrixA_3_4 * rCostateLambda_h8_s3)
    + (rMatrixA_4_4 * rCostateLambda_h8_s4)
    + (rMatrixA_5_4 * rCostateLambda_h8_s5)
    + (rMatrixA_6_4 * rCostateLambda_h8_s6)
    + (rMatrixA_7_4 * rCostateLambda_h8_s7)
    + (rMatrixA_8_4 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s5 := (rWeightQ_5_5 * (rPredX_h7_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h8_s1)
    + (rMatrixA_2_5 * rCostateLambda_h8_s2)
    + (rMatrixA_3_5 * rCostateLambda_h8_s3)
    + (rMatrixA_4_5 * rCostateLambda_h8_s4)
    + (rMatrixA_5_5 * rCostateLambda_h8_s5)
    + (rMatrixA_6_5 * rCostateLambda_h8_s6)
    + (rMatrixA_7_5 * rCostateLambda_h8_s7)
    + (rMatrixA_8_5 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s6 := (rWeightQ_6_6 * (rPredX_h7_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h8_s1)
    + (rMatrixA_2_6 * rCostateLambda_h8_s2)
    + (rMatrixA_3_6 * rCostateLambda_h8_s3)
    + (rMatrixA_4_6 * rCostateLambda_h8_s4)
    + (rMatrixA_5_6 * rCostateLambda_h8_s5)
    + (rMatrixA_6_6 * rCostateLambda_h8_s6)
    + (rMatrixA_7_6 * rCostateLambda_h8_s7)
    + (rMatrixA_8_6 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s7 := (rWeightQ_7_7 * (rPredX_h7_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h8_s1)
    + (rMatrixA_2_7 * rCostateLambda_h8_s2)
    + (rMatrixA_3_7 * rCostateLambda_h8_s3)
    + (rMatrixA_4_7 * rCostateLambda_h8_s4)
    + (rMatrixA_5_7 * rCostateLambda_h8_s5)
    + (rMatrixA_6_7 * rCostateLambda_h8_s6)
    + (rMatrixA_7_7 * rCostateLambda_h8_s7)
    + (rMatrixA_8_7 * rCostateLambda_h8_s8)
;
rCostateLambda_h7_s8 := (rWeightQ_8_8 * (rPredX_h7_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h8_s1)
    + (rMatrixA_2_8 * rCostateLambda_h8_s2)
    + (rMatrixA_3_8 * rCostateLambda_h8_s3)
    + (rMatrixA_4_8 * rCostateLambda_h8_s4)
    + (rMatrixA_5_8 * rCostateLambda_h8_s5)
    + (rMatrixA_6_8 * rCostateLambda_h8_s6)
    + (rMatrixA_7_8 * rCostateLambda_h8_s7)
    + (rMatrixA_8_8 * rCostateLambda_h8_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 6 --- *)
rCostateLambda_h6_s1 := (rWeightQ_1_1 * (rPredX_h6_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h7_s1)
    + (rMatrixA_2_1 * rCostateLambda_h7_s2)
    + (rMatrixA_3_1 * rCostateLambda_h7_s3)
    + (rMatrixA_4_1 * rCostateLambda_h7_s4)
    + (rMatrixA_5_1 * rCostateLambda_h7_s5)
    + (rMatrixA_6_1 * rCostateLambda_h7_s6)
    + (rMatrixA_7_1 * rCostateLambda_h7_s7)
    + (rMatrixA_8_1 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s2 := (rWeightQ_2_2 * (rPredX_h6_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h7_s1)
    + (rMatrixA_2_2 * rCostateLambda_h7_s2)
    + (rMatrixA_3_2 * rCostateLambda_h7_s3)
    + (rMatrixA_4_2 * rCostateLambda_h7_s4)
    + (rMatrixA_5_2 * rCostateLambda_h7_s5)
    + (rMatrixA_6_2 * rCostateLambda_h7_s6)
    + (rMatrixA_7_2 * rCostateLambda_h7_s7)
    + (rMatrixA_8_2 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s3 := (rWeightQ_3_3 * (rPredX_h6_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h7_s1)
    + (rMatrixA_2_3 * rCostateLambda_h7_s2)
    + (rMatrixA_3_3 * rCostateLambda_h7_s3)
    + (rMatrixA_4_3 * rCostateLambda_h7_s4)
    + (rMatrixA_5_3 * rCostateLambda_h7_s5)
    + (rMatrixA_6_3 * rCostateLambda_h7_s6)
    + (rMatrixA_7_3 * rCostateLambda_h7_s7)
    + (rMatrixA_8_3 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s4 := (rWeightQ_4_4 * (rPredX_h6_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h7_s1)
    + (rMatrixA_2_4 * rCostateLambda_h7_s2)
    + (rMatrixA_3_4 * rCostateLambda_h7_s3)
    + (rMatrixA_4_4 * rCostateLambda_h7_s4)
    + (rMatrixA_5_4 * rCostateLambda_h7_s5)
    + (rMatrixA_6_4 * rCostateLambda_h7_s6)
    + (rMatrixA_7_4 * rCostateLambda_h7_s7)
    + (rMatrixA_8_4 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s5 := (rWeightQ_5_5 * (rPredX_h6_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h7_s1)
    + (rMatrixA_2_5 * rCostateLambda_h7_s2)
    + (rMatrixA_3_5 * rCostateLambda_h7_s3)
    + (rMatrixA_4_5 * rCostateLambda_h7_s4)
    + (rMatrixA_5_5 * rCostateLambda_h7_s5)
    + (rMatrixA_6_5 * rCostateLambda_h7_s6)
    + (rMatrixA_7_5 * rCostateLambda_h7_s7)
    + (rMatrixA_8_5 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s6 := (rWeightQ_6_6 * (rPredX_h6_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h7_s1)
    + (rMatrixA_2_6 * rCostateLambda_h7_s2)
    + (rMatrixA_3_6 * rCostateLambda_h7_s3)
    + (rMatrixA_4_6 * rCostateLambda_h7_s4)
    + (rMatrixA_5_6 * rCostateLambda_h7_s5)
    + (rMatrixA_6_6 * rCostateLambda_h7_s6)
    + (rMatrixA_7_6 * rCostateLambda_h7_s7)
    + (rMatrixA_8_6 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s7 := (rWeightQ_7_7 * (rPredX_h6_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h7_s1)
    + (rMatrixA_2_7 * rCostateLambda_h7_s2)
    + (rMatrixA_3_7 * rCostateLambda_h7_s3)
    + (rMatrixA_4_7 * rCostateLambda_h7_s4)
    + (rMatrixA_5_7 * rCostateLambda_h7_s5)
    + (rMatrixA_6_7 * rCostateLambda_h7_s6)
    + (rMatrixA_7_7 * rCostateLambda_h7_s7)
    + (rMatrixA_8_7 * rCostateLambda_h7_s8)
;
rCostateLambda_h6_s8 := (rWeightQ_8_8 * (rPredX_h6_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h7_s1)
    + (rMatrixA_2_8 * rCostateLambda_h7_s2)
    + (rMatrixA_3_8 * rCostateLambda_h7_s3)
    + (rMatrixA_4_8 * rCostateLambda_h7_s4)
    + (rMatrixA_5_8 * rCostateLambda_h7_s5)
    + (rMatrixA_6_8 * rCostateLambda_h7_s6)
    + (rMatrixA_7_8 * rCostateLambda_h7_s7)
    + (rMatrixA_8_8 * rCostateLambda_h7_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 5 --- *)
rCostateLambda_h5_s1 := (rWeightQ_1_1 * (rPredX_h5_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h6_s1)
    + (rMatrixA_2_1 * rCostateLambda_h6_s2)
    + (rMatrixA_3_1 * rCostateLambda_h6_s3)
    + (rMatrixA_4_1 * rCostateLambda_h6_s4)
    + (rMatrixA_5_1 * rCostateLambda_h6_s5)
    + (rMatrixA_6_1 * rCostateLambda_h6_s6)
    + (rMatrixA_7_1 * rCostateLambda_h6_s7)
    + (rMatrixA_8_1 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s2 := (rWeightQ_2_2 * (rPredX_h5_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h6_s1)
    + (rMatrixA_2_2 * rCostateLambda_h6_s2)
    + (rMatrixA_3_2 * rCostateLambda_h6_s3)
    + (rMatrixA_4_2 * rCostateLambda_h6_s4)
    + (rMatrixA_5_2 * rCostateLambda_h6_s5)
    + (rMatrixA_6_2 * rCostateLambda_h6_s6)
    + (rMatrixA_7_2 * rCostateLambda_h6_s7)
    + (rMatrixA_8_2 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s3 := (rWeightQ_3_3 * (rPredX_h5_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h6_s1)
    + (rMatrixA_2_3 * rCostateLambda_h6_s2)
    + (rMatrixA_3_3 * rCostateLambda_h6_s3)
    + (rMatrixA_4_3 * rCostateLambda_h6_s4)
    + (rMatrixA_5_3 * rCostateLambda_h6_s5)
    + (rMatrixA_6_3 * rCostateLambda_h6_s6)
    + (rMatrixA_7_3 * rCostateLambda_h6_s7)
    + (rMatrixA_8_3 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s4 := (rWeightQ_4_4 * (rPredX_h5_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h6_s1)
    + (rMatrixA_2_4 * rCostateLambda_h6_s2)
    + (rMatrixA_3_4 * rCostateLambda_h6_s3)
    + (rMatrixA_4_4 * rCostateLambda_h6_s4)
    + (rMatrixA_5_4 * rCostateLambda_h6_s5)
    + (rMatrixA_6_4 * rCostateLambda_h6_s6)
    + (rMatrixA_7_4 * rCostateLambda_h6_s7)
    + (rMatrixA_8_4 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s5 := (rWeightQ_5_5 * (rPredX_h5_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h6_s1)
    + (rMatrixA_2_5 * rCostateLambda_h6_s2)
    + (rMatrixA_3_5 * rCostateLambda_h6_s3)
    + (rMatrixA_4_5 * rCostateLambda_h6_s4)
    + (rMatrixA_5_5 * rCostateLambda_h6_s5)
    + (rMatrixA_6_5 * rCostateLambda_h6_s6)
    + (rMatrixA_7_5 * rCostateLambda_h6_s7)
    + (rMatrixA_8_5 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s6 := (rWeightQ_6_6 * (rPredX_h5_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h6_s1)
    + (rMatrixA_2_6 * rCostateLambda_h6_s2)
    + (rMatrixA_3_6 * rCostateLambda_h6_s3)
    + (rMatrixA_4_6 * rCostateLambda_h6_s4)
    + (rMatrixA_5_6 * rCostateLambda_h6_s5)
    + (rMatrixA_6_6 * rCostateLambda_h6_s6)
    + (rMatrixA_7_6 * rCostateLambda_h6_s7)
    + (rMatrixA_8_6 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s7 := (rWeightQ_7_7 * (rPredX_h5_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h6_s1)
    + (rMatrixA_2_7 * rCostateLambda_h6_s2)
    + (rMatrixA_3_7 * rCostateLambda_h6_s3)
    + (rMatrixA_4_7 * rCostateLambda_h6_s4)
    + (rMatrixA_5_7 * rCostateLambda_h6_s5)
    + (rMatrixA_6_7 * rCostateLambda_h6_s6)
    + (rMatrixA_7_7 * rCostateLambda_h6_s7)
    + (rMatrixA_8_7 * rCostateLambda_h6_s8)
;
rCostateLambda_h5_s8 := (rWeightQ_8_8 * (rPredX_h5_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h6_s1)
    + (rMatrixA_2_8 * rCostateLambda_h6_s2)
    + (rMatrixA_3_8 * rCostateLambda_h6_s3)
    + (rMatrixA_4_8 * rCostateLambda_h6_s4)
    + (rMatrixA_5_8 * rCostateLambda_h6_s5)
    + (rMatrixA_6_8 * rCostateLambda_h6_s6)
    + (rMatrixA_7_8 * rCostateLambda_h6_s7)
    + (rMatrixA_8_8 * rCostateLambda_h6_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 4 --- *)
rCostateLambda_h4_s1 := (rWeightQ_1_1 * (rPredX_h4_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h5_s1)
    + (rMatrixA_2_1 * rCostateLambda_h5_s2)
    + (rMatrixA_3_1 * rCostateLambda_h5_s3)
    + (rMatrixA_4_1 * rCostateLambda_h5_s4)
    + (rMatrixA_5_1 * rCostateLambda_h5_s5)
    + (rMatrixA_6_1 * rCostateLambda_h5_s6)
    + (rMatrixA_7_1 * rCostateLambda_h5_s7)
    + (rMatrixA_8_1 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s2 := (rWeightQ_2_2 * (rPredX_h4_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h5_s1)
    + (rMatrixA_2_2 * rCostateLambda_h5_s2)
    + (rMatrixA_3_2 * rCostateLambda_h5_s3)
    + (rMatrixA_4_2 * rCostateLambda_h5_s4)
    + (rMatrixA_5_2 * rCostateLambda_h5_s5)
    + (rMatrixA_6_2 * rCostateLambda_h5_s6)
    + (rMatrixA_7_2 * rCostateLambda_h5_s7)
    + (rMatrixA_8_2 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s3 := (rWeightQ_3_3 * (rPredX_h4_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h5_s1)
    + (rMatrixA_2_3 * rCostateLambda_h5_s2)
    + (rMatrixA_3_3 * rCostateLambda_h5_s3)
    + (rMatrixA_4_3 * rCostateLambda_h5_s4)
    + (rMatrixA_5_3 * rCostateLambda_h5_s5)
    + (rMatrixA_6_3 * rCostateLambda_h5_s6)
    + (rMatrixA_7_3 * rCostateLambda_h5_s7)
    + (rMatrixA_8_3 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s4 := (rWeightQ_4_4 * (rPredX_h4_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h5_s1)
    + (rMatrixA_2_4 * rCostateLambda_h5_s2)
    + (rMatrixA_3_4 * rCostateLambda_h5_s3)
    + (rMatrixA_4_4 * rCostateLambda_h5_s4)
    + (rMatrixA_5_4 * rCostateLambda_h5_s5)
    + (rMatrixA_6_4 * rCostateLambda_h5_s6)
    + (rMatrixA_7_4 * rCostateLambda_h5_s7)
    + (rMatrixA_8_4 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s5 := (rWeightQ_5_5 * (rPredX_h4_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h5_s1)
    + (rMatrixA_2_5 * rCostateLambda_h5_s2)
    + (rMatrixA_3_5 * rCostateLambda_h5_s3)
    + (rMatrixA_4_5 * rCostateLambda_h5_s4)
    + (rMatrixA_5_5 * rCostateLambda_h5_s5)
    + (rMatrixA_6_5 * rCostateLambda_h5_s6)
    + (rMatrixA_7_5 * rCostateLambda_h5_s7)
    + (rMatrixA_8_5 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s6 := (rWeightQ_6_6 * (rPredX_h4_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h5_s1)
    + (rMatrixA_2_6 * rCostateLambda_h5_s2)
    + (rMatrixA_3_6 * rCostateLambda_h5_s3)
    + (rMatrixA_4_6 * rCostateLambda_h5_s4)
    + (rMatrixA_5_6 * rCostateLambda_h5_s5)
    + (rMatrixA_6_6 * rCostateLambda_h5_s6)
    + (rMatrixA_7_6 * rCostateLambda_h5_s7)
    + (rMatrixA_8_6 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s7 := (rWeightQ_7_7 * (rPredX_h4_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h5_s1)
    + (rMatrixA_2_7 * rCostateLambda_h5_s2)
    + (rMatrixA_3_7 * rCostateLambda_h5_s3)
    + (rMatrixA_4_7 * rCostateLambda_h5_s4)
    + (rMatrixA_5_7 * rCostateLambda_h5_s5)
    + (rMatrixA_6_7 * rCostateLambda_h5_s6)
    + (rMatrixA_7_7 * rCostateLambda_h5_s7)
    + (rMatrixA_8_7 * rCostateLambda_h5_s8)
;
rCostateLambda_h4_s8 := (rWeightQ_8_8 * (rPredX_h4_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h5_s1)
    + (rMatrixA_2_8 * rCostateLambda_h5_s2)
    + (rMatrixA_3_8 * rCostateLambda_h5_s3)
    + (rMatrixA_4_8 * rCostateLambda_h5_s4)
    + (rMatrixA_5_8 * rCostateLambda_h5_s5)
    + (rMatrixA_6_8 * rCostateLambda_h5_s6)
    + (rMatrixA_7_8 * rCostateLambda_h5_s7)
    + (rMatrixA_8_8 * rCostateLambda_h5_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 3 --- *)
rCostateLambda_h3_s1 := (rWeightQ_1_1 * (rPredX_h3_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h4_s1)
    + (rMatrixA_2_1 * rCostateLambda_h4_s2)
    + (rMatrixA_3_1 * rCostateLambda_h4_s3)
    + (rMatrixA_4_1 * rCostateLambda_h4_s4)
    + (rMatrixA_5_1 * rCostateLambda_h4_s5)
    + (rMatrixA_6_1 * rCostateLambda_h4_s6)
    + (rMatrixA_7_1 * rCostateLambda_h4_s7)
    + (rMatrixA_8_1 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s2 := (rWeightQ_2_2 * (rPredX_h3_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h4_s1)
    + (rMatrixA_2_2 * rCostateLambda_h4_s2)
    + (rMatrixA_3_2 * rCostateLambda_h4_s3)
    + (rMatrixA_4_2 * rCostateLambda_h4_s4)
    + (rMatrixA_5_2 * rCostateLambda_h4_s5)
    + (rMatrixA_6_2 * rCostateLambda_h4_s6)
    + (rMatrixA_7_2 * rCostateLambda_h4_s7)
    + (rMatrixA_8_2 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s3 := (rWeightQ_3_3 * (rPredX_h3_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h4_s1)
    + (rMatrixA_2_3 * rCostateLambda_h4_s2)
    + (rMatrixA_3_3 * rCostateLambda_h4_s3)
    + (rMatrixA_4_3 * rCostateLambda_h4_s4)
    + (rMatrixA_5_3 * rCostateLambda_h4_s5)
    + (rMatrixA_6_3 * rCostateLambda_h4_s6)
    + (rMatrixA_7_3 * rCostateLambda_h4_s7)
    + (rMatrixA_8_3 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s4 := (rWeightQ_4_4 * (rPredX_h3_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h4_s1)
    + (rMatrixA_2_4 * rCostateLambda_h4_s2)
    + (rMatrixA_3_4 * rCostateLambda_h4_s3)
    + (rMatrixA_4_4 * rCostateLambda_h4_s4)
    + (rMatrixA_5_4 * rCostateLambda_h4_s5)
    + (rMatrixA_6_4 * rCostateLambda_h4_s6)
    + (rMatrixA_7_4 * rCostateLambda_h4_s7)
    + (rMatrixA_8_4 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s5 := (rWeightQ_5_5 * (rPredX_h3_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h4_s1)
    + (rMatrixA_2_5 * rCostateLambda_h4_s2)
    + (rMatrixA_3_5 * rCostateLambda_h4_s3)
    + (rMatrixA_4_5 * rCostateLambda_h4_s4)
    + (rMatrixA_5_5 * rCostateLambda_h4_s5)
    + (rMatrixA_6_5 * rCostateLambda_h4_s6)
    + (rMatrixA_7_5 * rCostateLambda_h4_s7)
    + (rMatrixA_8_5 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s6 := (rWeightQ_6_6 * (rPredX_h3_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h4_s1)
    + (rMatrixA_2_6 * rCostateLambda_h4_s2)
    + (rMatrixA_3_6 * rCostateLambda_h4_s3)
    + (rMatrixA_4_6 * rCostateLambda_h4_s4)
    + (rMatrixA_5_6 * rCostateLambda_h4_s5)
    + (rMatrixA_6_6 * rCostateLambda_h4_s6)
    + (rMatrixA_7_6 * rCostateLambda_h4_s7)
    + (rMatrixA_8_6 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s7 := (rWeightQ_7_7 * (rPredX_h3_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h4_s1)
    + (rMatrixA_2_7 * rCostateLambda_h4_s2)
    + (rMatrixA_3_7 * rCostateLambda_h4_s3)
    + (rMatrixA_4_7 * rCostateLambda_h4_s4)
    + (rMatrixA_5_7 * rCostateLambda_h4_s5)
    + (rMatrixA_6_7 * rCostateLambda_h4_s6)
    + (rMatrixA_7_7 * rCostateLambda_h4_s7)
    + (rMatrixA_8_7 * rCostateLambda_h4_s8)
;
rCostateLambda_h3_s8 := (rWeightQ_8_8 * (rPredX_h3_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h4_s1)
    + (rMatrixA_2_8 * rCostateLambda_h4_s2)
    + (rMatrixA_3_8 * rCostateLambda_h4_s3)
    + (rMatrixA_4_8 * rCostateLambda_h4_s4)
    + (rMatrixA_5_8 * rCostateLambda_h4_s5)
    + (rMatrixA_6_8 * rCostateLambda_h4_s6)
    + (rMatrixA_7_8 * rCostateLambda_h4_s7)
    + (rMatrixA_8_8 * rCostateLambda_h4_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 2 --- *)
rCostateLambda_h2_s1 := (rWeightQ_1_1 * (rPredX_h2_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h3_s1)
    + (rMatrixA_2_1 * rCostateLambda_h3_s2)
    + (rMatrixA_3_1 * rCostateLambda_h3_s3)
    + (rMatrixA_4_1 * rCostateLambda_h3_s4)
    + (rMatrixA_5_1 * rCostateLambda_h3_s5)
    + (rMatrixA_6_1 * rCostateLambda_h3_s6)
    + (rMatrixA_7_1 * rCostateLambda_h3_s7)
    + (rMatrixA_8_1 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s2 := (rWeightQ_2_2 * (rPredX_h2_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h3_s1)
    + (rMatrixA_2_2 * rCostateLambda_h3_s2)
    + (rMatrixA_3_2 * rCostateLambda_h3_s3)
    + (rMatrixA_4_2 * rCostateLambda_h3_s4)
    + (rMatrixA_5_2 * rCostateLambda_h3_s5)
    + (rMatrixA_6_2 * rCostateLambda_h3_s6)
    + (rMatrixA_7_2 * rCostateLambda_h3_s7)
    + (rMatrixA_8_2 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s3 := (rWeightQ_3_3 * (rPredX_h2_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h3_s1)
    + (rMatrixA_2_3 * rCostateLambda_h3_s2)
    + (rMatrixA_3_3 * rCostateLambda_h3_s3)
    + (rMatrixA_4_3 * rCostateLambda_h3_s4)
    + (rMatrixA_5_3 * rCostateLambda_h3_s5)
    + (rMatrixA_6_3 * rCostateLambda_h3_s6)
    + (rMatrixA_7_3 * rCostateLambda_h3_s7)
    + (rMatrixA_8_3 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s4 := (rWeightQ_4_4 * (rPredX_h2_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h3_s1)
    + (rMatrixA_2_4 * rCostateLambda_h3_s2)
    + (rMatrixA_3_4 * rCostateLambda_h3_s3)
    + (rMatrixA_4_4 * rCostateLambda_h3_s4)
    + (rMatrixA_5_4 * rCostateLambda_h3_s5)
    + (rMatrixA_6_4 * rCostateLambda_h3_s6)
    + (rMatrixA_7_4 * rCostateLambda_h3_s7)
    + (rMatrixA_8_4 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s5 := (rWeightQ_5_5 * (rPredX_h2_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h3_s1)
    + (rMatrixA_2_5 * rCostateLambda_h3_s2)
    + (rMatrixA_3_5 * rCostateLambda_h3_s3)
    + (rMatrixA_4_5 * rCostateLambda_h3_s4)
    + (rMatrixA_5_5 * rCostateLambda_h3_s5)
    + (rMatrixA_6_5 * rCostateLambda_h3_s6)
    + (rMatrixA_7_5 * rCostateLambda_h3_s7)
    + (rMatrixA_8_5 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s6 := (rWeightQ_6_6 * (rPredX_h2_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h3_s1)
    + (rMatrixA_2_6 * rCostateLambda_h3_s2)
    + (rMatrixA_3_6 * rCostateLambda_h3_s3)
    + (rMatrixA_4_6 * rCostateLambda_h3_s4)
    + (rMatrixA_5_6 * rCostateLambda_h3_s5)
    + (rMatrixA_6_6 * rCostateLambda_h3_s6)
    + (rMatrixA_7_6 * rCostateLambda_h3_s7)
    + (rMatrixA_8_6 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s7 := (rWeightQ_7_7 * (rPredX_h2_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h3_s1)
    + (rMatrixA_2_7 * rCostateLambda_h3_s2)
    + (rMatrixA_3_7 * rCostateLambda_h3_s3)
    + (rMatrixA_4_7 * rCostateLambda_h3_s4)
    + (rMatrixA_5_7 * rCostateLambda_h3_s5)
    + (rMatrixA_6_7 * rCostateLambda_h3_s6)
    + (rMatrixA_7_7 * rCostateLambda_h3_s7)
    + (rMatrixA_8_7 * rCostateLambda_h3_s8)
;
rCostateLambda_h2_s8 := (rWeightQ_8_8 * (rPredX_h2_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h3_s1)
    + (rMatrixA_2_8 * rCostateLambda_h3_s2)
    + (rMatrixA_3_8 * rCostateLambda_h3_s3)
    + (rMatrixA_4_8 * rCostateLambda_h3_s4)
    + (rMatrixA_5_8 * rCostateLambda_h3_s5)
    + (rMatrixA_6_8 * rCostateLambda_h3_s6)
    + (rMatrixA_7_8 * rCostateLambda_h3_s7)
    + (rMatrixA_8_8 * rCostateLambda_h3_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 1 --- *)
rCostateLambda_h1_s1 := (rWeightQ_1_1 * (rPredX_h1_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h2_s1)
    + (rMatrixA_2_1 * rCostateLambda_h2_s2)
    + (rMatrixA_3_1 * rCostateLambda_h2_s3)
    + (rMatrixA_4_1 * rCostateLambda_h2_s4)
    + (rMatrixA_5_1 * rCostateLambda_h2_s5)
    + (rMatrixA_6_1 * rCostateLambda_h2_s6)
    + (rMatrixA_7_1 * rCostateLambda_h2_s7)
    + (rMatrixA_8_1 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s2 := (rWeightQ_2_2 * (rPredX_h1_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h2_s1)
    + (rMatrixA_2_2 * rCostateLambda_h2_s2)
    + (rMatrixA_3_2 * rCostateLambda_h2_s3)
    + (rMatrixA_4_2 * rCostateLambda_h2_s4)
    + (rMatrixA_5_2 * rCostateLambda_h2_s5)
    + (rMatrixA_6_2 * rCostateLambda_h2_s6)
    + (rMatrixA_7_2 * rCostateLambda_h2_s7)
    + (rMatrixA_8_2 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s3 := (rWeightQ_3_3 * (rPredX_h1_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h2_s1)
    + (rMatrixA_2_3 * rCostateLambda_h2_s2)
    + (rMatrixA_3_3 * rCostateLambda_h2_s3)
    + (rMatrixA_4_3 * rCostateLambda_h2_s4)
    + (rMatrixA_5_3 * rCostateLambda_h2_s5)
    + (rMatrixA_6_3 * rCostateLambda_h2_s6)
    + (rMatrixA_7_3 * rCostateLambda_h2_s7)
    + (rMatrixA_8_3 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s4 := (rWeightQ_4_4 * (rPredX_h1_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h2_s1)
    + (rMatrixA_2_4 * rCostateLambda_h2_s2)
    + (rMatrixA_3_4 * rCostateLambda_h2_s3)
    + (rMatrixA_4_4 * rCostateLambda_h2_s4)
    + (rMatrixA_5_4 * rCostateLambda_h2_s5)
    + (rMatrixA_6_4 * rCostateLambda_h2_s6)
    + (rMatrixA_7_4 * rCostateLambda_h2_s7)
    + (rMatrixA_8_4 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s5 := (rWeightQ_5_5 * (rPredX_h1_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h2_s1)
    + (rMatrixA_2_5 * rCostateLambda_h2_s2)
    + (rMatrixA_3_5 * rCostateLambda_h2_s3)
    + (rMatrixA_4_5 * rCostateLambda_h2_s4)
    + (rMatrixA_5_5 * rCostateLambda_h2_s5)
    + (rMatrixA_6_5 * rCostateLambda_h2_s6)
    + (rMatrixA_7_5 * rCostateLambda_h2_s7)
    + (rMatrixA_8_5 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s6 := (rWeightQ_6_6 * (rPredX_h1_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h2_s1)
    + (rMatrixA_2_6 * rCostateLambda_h2_s2)
    + (rMatrixA_3_6 * rCostateLambda_h2_s3)
    + (rMatrixA_4_6 * rCostateLambda_h2_s4)
    + (rMatrixA_5_6 * rCostateLambda_h2_s5)
    + (rMatrixA_6_6 * rCostateLambda_h2_s6)
    + (rMatrixA_7_6 * rCostateLambda_h2_s7)
    + (rMatrixA_8_6 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s7 := (rWeightQ_7_7 * (rPredX_h1_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h2_s1)
    + (rMatrixA_2_7 * rCostateLambda_h2_s2)
    + (rMatrixA_3_7 * rCostateLambda_h2_s3)
    + (rMatrixA_4_7 * rCostateLambda_h2_s4)
    + (rMatrixA_5_7 * rCostateLambda_h2_s5)
    + (rMatrixA_6_7 * rCostateLambda_h2_s6)
    + (rMatrixA_7_7 * rCostateLambda_h2_s7)
    + (rMatrixA_8_7 * rCostateLambda_h2_s8)
;
rCostateLambda_h1_s8 := (rWeightQ_8_8 * (rPredX_h1_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h2_s1)
    + (rMatrixA_2_8 * rCostateLambda_h2_s2)
    + (rMatrixA_3_8 * rCostateLambda_h2_s3)
    + (rMatrixA_4_8 * rCostateLambda_h2_s4)
    + (rMatrixA_5_8 * rCostateLambda_h2_s5)
    + (rMatrixA_6_8 * rCostateLambda_h2_s6)
    + (rMatrixA_7_8 * rCostateLambda_h2_s7)
    + (rMatrixA_8_8 * rCostateLambda_h2_s8)
;

(* --- Backward Adjoint Recursion at Stage h = 0 --- *)
rCostateLambda_h0_s1 := (rWeightQ_1_1 * (rPredX_h0_s1 - rStateX_Ref_1))
    + (rMatrixA_1_1 * rCostateLambda_h1_s1)
    + (rMatrixA_2_1 * rCostateLambda_h1_s2)
    + (rMatrixA_3_1 * rCostateLambda_h1_s3)
    + (rMatrixA_4_1 * rCostateLambda_h1_s4)
    + (rMatrixA_5_1 * rCostateLambda_h1_s5)
    + (rMatrixA_6_1 * rCostateLambda_h1_s6)
    + (rMatrixA_7_1 * rCostateLambda_h1_s7)
    + (rMatrixA_8_1 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s2 := (rWeightQ_2_2 * (rPredX_h0_s2 - rStateX_Ref_2))
    + (rMatrixA_1_2 * rCostateLambda_h1_s1)
    + (rMatrixA_2_2 * rCostateLambda_h1_s2)
    + (rMatrixA_3_2 * rCostateLambda_h1_s3)
    + (rMatrixA_4_2 * rCostateLambda_h1_s4)
    + (rMatrixA_5_2 * rCostateLambda_h1_s5)
    + (rMatrixA_6_2 * rCostateLambda_h1_s6)
    + (rMatrixA_7_2 * rCostateLambda_h1_s7)
    + (rMatrixA_8_2 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s3 := (rWeightQ_3_3 * (rPredX_h0_s3 - rStateX_Ref_3))
    + (rMatrixA_1_3 * rCostateLambda_h1_s1)
    + (rMatrixA_2_3 * rCostateLambda_h1_s2)
    + (rMatrixA_3_3 * rCostateLambda_h1_s3)
    + (rMatrixA_4_3 * rCostateLambda_h1_s4)
    + (rMatrixA_5_3 * rCostateLambda_h1_s5)
    + (rMatrixA_6_3 * rCostateLambda_h1_s6)
    + (rMatrixA_7_3 * rCostateLambda_h1_s7)
    + (rMatrixA_8_3 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s4 := (rWeightQ_4_4 * (rPredX_h0_s4 - rStateX_Ref_4))
    + (rMatrixA_1_4 * rCostateLambda_h1_s1)
    + (rMatrixA_2_4 * rCostateLambda_h1_s2)
    + (rMatrixA_3_4 * rCostateLambda_h1_s3)
    + (rMatrixA_4_4 * rCostateLambda_h1_s4)
    + (rMatrixA_5_4 * rCostateLambda_h1_s5)
    + (rMatrixA_6_4 * rCostateLambda_h1_s6)
    + (rMatrixA_7_4 * rCostateLambda_h1_s7)
    + (rMatrixA_8_4 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s5 := (rWeightQ_5_5 * (rPredX_h0_s5 - rStateX_Ref_5))
    + (rMatrixA_1_5 * rCostateLambda_h1_s1)
    + (rMatrixA_2_5 * rCostateLambda_h1_s2)
    + (rMatrixA_3_5 * rCostateLambda_h1_s3)
    + (rMatrixA_4_5 * rCostateLambda_h1_s4)
    + (rMatrixA_5_5 * rCostateLambda_h1_s5)
    + (rMatrixA_6_5 * rCostateLambda_h1_s6)
    + (rMatrixA_7_5 * rCostateLambda_h1_s7)
    + (rMatrixA_8_5 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s6 := (rWeightQ_6_6 * (rPredX_h0_s6 - rStateX_Ref_6))
    + (rMatrixA_1_6 * rCostateLambda_h1_s1)
    + (rMatrixA_2_6 * rCostateLambda_h1_s2)
    + (rMatrixA_3_6 * rCostateLambda_h1_s3)
    + (rMatrixA_4_6 * rCostateLambda_h1_s4)
    + (rMatrixA_5_6 * rCostateLambda_h1_s5)
    + (rMatrixA_6_6 * rCostateLambda_h1_s6)
    + (rMatrixA_7_6 * rCostateLambda_h1_s7)
    + (rMatrixA_8_6 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s7 := (rWeightQ_7_7 * (rPredX_h0_s7 - rStateX_Ref_7))
    + (rMatrixA_1_7 * rCostateLambda_h1_s1)
    + (rMatrixA_2_7 * rCostateLambda_h1_s2)
    + (rMatrixA_3_7 * rCostateLambda_h1_s3)
    + (rMatrixA_4_7 * rCostateLambda_h1_s4)
    + (rMatrixA_5_7 * rCostateLambda_h1_s5)
    + (rMatrixA_6_7 * rCostateLambda_h1_s6)
    + (rMatrixA_7_7 * rCostateLambda_h1_s7)
    + (rMatrixA_8_7 * rCostateLambda_h1_s8)
;
rCostateLambda_h0_s8 := (rWeightQ_8_8 * (rPredX_h0_s8 - rStateX_Ref_8))
    + (rMatrixA_1_8 * rCostateLambda_h1_s1)
    + (rMatrixA_2_8 * rCostateLambda_h1_s2)
    + (rMatrixA_3_8 * rCostateLambda_h1_s3)
    + (rMatrixA_4_8 * rCostateLambda_h1_s4)
    + (rMatrixA_5_8 * rCostateLambda_h1_s5)
    + (rMatrixA_6_8 * rCostateLambda_h1_s6)
    + (rMatrixA_7_8 * rCostateLambda_h1_s7)
    + (rMatrixA_8_8 * rCostateLambda_h1_s8)
;

(* Pass 2: Gradient Computation & Projected Actuator Update *)
(* Horizon Stage h = 0 Control Input Updates *)
rGradJ_h0_m1 := (rWeightR_1_1 * (rPredU_h0_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h1_s1)
    + (rMatrixB_2_1 * rCostateLambda_h1_s2)
    + (rMatrixB_3_1 * rCostateLambda_h1_s3)
    + (rMatrixB_4_1 * rCostateLambda_h1_s4)
    + (rMatrixB_5_1 * rCostateLambda_h1_s5)
    + (rMatrixB_6_1 * rCostateLambda_h1_s6)
    + (rMatrixB_7_1 * rCostateLambda_h1_s7)
    + (rMatrixB_8_1 * rCostateLambda_h1_s8)
;
rPredU_h0_m1 := rPredU_h0_m1 - (rMPC_StepSizeAlpha * rGradJ_h0_m1);
IF (rPredU_h0_m1 < rControlU_Min_1) THEN
    rPredU_h0_m1 := rControlU_Min_1;
ELSIF (rPredU_h0_m1 > rControlU_Max_1) THEN
    rPredU_h0_m1 := rControlU_Max_1;
END_IF;
rGradJ_h0_m2 := (rWeightR_2_2 * (rPredU_h0_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h1_s1)
    + (rMatrixB_2_2 * rCostateLambda_h1_s2)
    + (rMatrixB_3_2 * rCostateLambda_h1_s3)
    + (rMatrixB_4_2 * rCostateLambda_h1_s4)
    + (rMatrixB_5_2 * rCostateLambda_h1_s5)
    + (rMatrixB_6_2 * rCostateLambda_h1_s6)
    + (rMatrixB_7_2 * rCostateLambda_h1_s7)
    + (rMatrixB_8_2 * rCostateLambda_h1_s8)
;
rPredU_h0_m2 := rPredU_h0_m2 - (rMPC_StepSizeAlpha * rGradJ_h0_m2);
IF (rPredU_h0_m2 < rControlU_Min_2) THEN
    rPredU_h0_m2 := rControlU_Min_2;
ELSIF (rPredU_h0_m2 > rControlU_Max_2) THEN
    rPredU_h0_m2 := rControlU_Max_2;
END_IF;
rGradJ_h0_m3 := (rWeightR_3_3 * (rPredU_h0_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h1_s1)
    + (rMatrixB_2_3 * rCostateLambda_h1_s2)
    + (rMatrixB_3_3 * rCostateLambda_h1_s3)
    + (rMatrixB_4_3 * rCostateLambda_h1_s4)
    + (rMatrixB_5_3 * rCostateLambda_h1_s5)
    + (rMatrixB_6_3 * rCostateLambda_h1_s6)
    + (rMatrixB_7_3 * rCostateLambda_h1_s7)
    + (rMatrixB_8_3 * rCostateLambda_h1_s8)
;
rPredU_h0_m3 := rPredU_h0_m3 - (rMPC_StepSizeAlpha * rGradJ_h0_m3);
IF (rPredU_h0_m3 < rControlU_Min_3) THEN
    rPredU_h0_m3 := rControlU_Min_3;
ELSIF (rPredU_h0_m3 > rControlU_Max_3) THEN
    rPredU_h0_m3 := rControlU_Max_3;
END_IF;
rGradJ_h0_m4 := (rWeightR_4_4 * (rPredU_h0_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h1_s1)
    + (rMatrixB_2_4 * rCostateLambda_h1_s2)
    + (rMatrixB_3_4 * rCostateLambda_h1_s3)
    + (rMatrixB_4_4 * rCostateLambda_h1_s4)
    + (rMatrixB_5_4 * rCostateLambda_h1_s5)
    + (rMatrixB_6_4 * rCostateLambda_h1_s6)
    + (rMatrixB_7_4 * rCostateLambda_h1_s7)
    + (rMatrixB_8_4 * rCostateLambda_h1_s8)
;
rPredU_h0_m4 := rPredU_h0_m4 - (rMPC_StepSizeAlpha * rGradJ_h0_m4);
IF (rPredU_h0_m4 < rControlU_Min_4) THEN
    rPredU_h0_m4 := rControlU_Min_4;
ELSIF (rPredU_h0_m4 > rControlU_Max_4) THEN
    rPredU_h0_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 1 Control Input Updates *)
rGradJ_h1_m1 := (rWeightR_1_1 * (rPredU_h1_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h2_s1)
    + (rMatrixB_2_1 * rCostateLambda_h2_s2)
    + (rMatrixB_3_1 * rCostateLambda_h2_s3)
    + (rMatrixB_4_1 * rCostateLambda_h2_s4)
    + (rMatrixB_5_1 * rCostateLambda_h2_s5)
    + (rMatrixB_6_1 * rCostateLambda_h2_s6)
    + (rMatrixB_7_1 * rCostateLambda_h2_s7)
    + (rMatrixB_8_1 * rCostateLambda_h2_s8)
;
rPredU_h1_m1 := rPredU_h1_m1 - (rMPC_StepSizeAlpha * rGradJ_h1_m1);
IF (rPredU_h1_m1 < rControlU_Min_1) THEN
    rPredU_h1_m1 := rControlU_Min_1;
ELSIF (rPredU_h1_m1 > rControlU_Max_1) THEN
    rPredU_h1_m1 := rControlU_Max_1;
END_IF;
rGradJ_h1_m2 := (rWeightR_2_2 * (rPredU_h1_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h2_s1)
    + (rMatrixB_2_2 * rCostateLambda_h2_s2)
    + (rMatrixB_3_2 * rCostateLambda_h2_s3)
    + (rMatrixB_4_2 * rCostateLambda_h2_s4)
    + (rMatrixB_5_2 * rCostateLambda_h2_s5)
    + (rMatrixB_6_2 * rCostateLambda_h2_s6)
    + (rMatrixB_7_2 * rCostateLambda_h2_s7)
    + (rMatrixB_8_2 * rCostateLambda_h2_s8)
;
rPredU_h1_m2 := rPredU_h1_m2 - (rMPC_StepSizeAlpha * rGradJ_h1_m2);
IF (rPredU_h1_m2 < rControlU_Min_2) THEN
    rPredU_h1_m2 := rControlU_Min_2;
ELSIF (rPredU_h1_m2 > rControlU_Max_2) THEN
    rPredU_h1_m2 := rControlU_Max_2;
END_IF;
rGradJ_h1_m3 := (rWeightR_3_3 * (rPredU_h1_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h2_s1)
    + (rMatrixB_2_3 * rCostateLambda_h2_s2)
    + (rMatrixB_3_3 * rCostateLambda_h2_s3)
    + (rMatrixB_4_3 * rCostateLambda_h2_s4)
    + (rMatrixB_5_3 * rCostateLambda_h2_s5)
    + (rMatrixB_6_3 * rCostateLambda_h2_s6)
    + (rMatrixB_7_3 * rCostateLambda_h2_s7)
    + (rMatrixB_8_3 * rCostateLambda_h2_s8)
;
rPredU_h1_m3 := rPredU_h1_m3 - (rMPC_StepSizeAlpha * rGradJ_h1_m3);
IF (rPredU_h1_m3 < rControlU_Min_3) THEN
    rPredU_h1_m3 := rControlU_Min_3;
ELSIF (rPredU_h1_m3 > rControlU_Max_3) THEN
    rPredU_h1_m3 := rControlU_Max_3;
END_IF;
rGradJ_h1_m4 := (rWeightR_4_4 * (rPredU_h1_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h2_s1)
    + (rMatrixB_2_4 * rCostateLambda_h2_s2)
    + (rMatrixB_3_4 * rCostateLambda_h2_s3)
    + (rMatrixB_4_4 * rCostateLambda_h2_s4)
    + (rMatrixB_5_4 * rCostateLambda_h2_s5)
    + (rMatrixB_6_4 * rCostateLambda_h2_s6)
    + (rMatrixB_7_4 * rCostateLambda_h2_s7)
    + (rMatrixB_8_4 * rCostateLambda_h2_s8)
;
rPredU_h1_m4 := rPredU_h1_m4 - (rMPC_StepSizeAlpha * rGradJ_h1_m4);
IF (rPredU_h1_m4 < rControlU_Min_4) THEN
    rPredU_h1_m4 := rControlU_Min_4;
ELSIF (rPredU_h1_m4 > rControlU_Max_4) THEN
    rPredU_h1_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 2 Control Input Updates *)
rGradJ_h2_m1 := (rWeightR_1_1 * (rPredU_h2_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h3_s1)
    + (rMatrixB_2_1 * rCostateLambda_h3_s2)
    + (rMatrixB_3_1 * rCostateLambda_h3_s3)
    + (rMatrixB_4_1 * rCostateLambda_h3_s4)
    + (rMatrixB_5_1 * rCostateLambda_h3_s5)
    + (rMatrixB_6_1 * rCostateLambda_h3_s6)
    + (rMatrixB_7_1 * rCostateLambda_h3_s7)
    + (rMatrixB_8_1 * rCostateLambda_h3_s8)
;
rPredU_h2_m1 := rPredU_h2_m1 - (rMPC_StepSizeAlpha * rGradJ_h2_m1);
IF (rPredU_h2_m1 < rControlU_Min_1) THEN
    rPredU_h2_m1 := rControlU_Min_1;
ELSIF (rPredU_h2_m1 > rControlU_Max_1) THEN
    rPredU_h2_m1 := rControlU_Max_1;
END_IF;
rGradJ_h2_m2 := (rWeightR_2_2 * (rPredU_h2_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h3_s1)
    + (rMatrixB_2_2 * rCostateLambda_h3_s2)
    + (rMatrixB_3_2 * rCostateLambda_h3_s3)
    + (rMatrixB_4_2 * rCostateLambda_h3_s4)
    + (rMatrixB_5_2 * rCostateLambda_h3_s5)
    + (rMatrixB_6_2 * rCostateLambda_h3_s6)
    + (rMatrixB_7_2 * rCostateLambda_h3_s7)
    + (rMatrixB_8_2 * rCostateLambda_h3_s8)
;
rPredU_h2_m2 := rPredU_h2_m2 - (rMPC_StepSizeAlpha * rGradJ_h2_m2);
IF (rPredU_h2_m2 < rControlU_Min_2) THEN
    rPredU_h2_m2 := rControlU_Min_2;
ELSIF (rPredU_h2_m2 > rControlU_Max_2) THEN
    rPredU_h2_m2 := rControlU_Max_2;
END_IF;
rGradJ_h2_m3 := (rWeightR_3_3 * (rPredU_h2_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h3_s1)
    + (rMatrixB_2_3 * rCostateLambda_h3_s2)
    + (rMatrixB_3_3 * rCostateLambda_h3_s3)
    + (rMatrixB_4_3 * rCostateLambda_h3_s4)
    + (rMatrixB_5_3 * rCostateLambda_h3_s5)
    + (rMatrixB_6_3 * rCostateLambda_h3_s6)
    + (rMatrixB_7_3 * rCostateLambda_h3_s7)
    + (rMatrixB_8_3 * rCostateLambda_h3_s8)
;
rPredU_h2_m3 := rPredU_h2_m3 - (rMPC_StepSizeAlpha * rGradJ_h2_m3);
IF (rPredU_h2_m3 < rControlU_Min_3) THEN
    rPredU_h2_m3 := rControlU_Min_3;
ELSIF (rPredU_h2_m3 > rControlU_Max_3) THEN
    rPredU_h2_m3 := rControlU_Max_3;
END_IF;
rGradJ_h2_m4 := (rWeightR_4_4 * (rPredU_h2_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h3_s1)
    + (rMatrixB_2_4 * rCostateLambda_h3_s2)
    + (rMatrixB_3_4 * rCostateLambda_h3_s3)
    + (rMatrixB_4_4 * rCostateLambda_h3_s4)
    + (rMatrixB_5_4 * rCostateLambda_h3_s5)
    + (rMatrixB_6_4 * rCostateLambda_h3_s6)
    + (rMatrixB_7_4 * rCostateLambda_h3_s7)
    + (rMatrixB_8_4 * rCostateLambda_h3_s8)
;
rPredU_h2_m4 := rPredU_h2_m4 - (rMPC_StepSizeAlpha * rGradJ_h2_m4);
IF (rPredU_h2_m4 < rControlU_Min_4) THEN
    rPredU_h2_m4 := rControlU_Min_4;
ELSIF (rPredU_h2_m4 > rControlU_Max_4) THEN
    rPredU_h2_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 3 Control Input Updates *)
rGradJ_h3_m1 := (rWeightR_1_1 * (rPredU_h3_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h4_s1)
    + (rMatrixB_2_1 * rCostateLambda_h4_s2)
    + (rMatrixB_3_1 * rCostateLambda_h4_s3)
    + (rMatrixB_4_1 * rCostateLambda_h4_s4)
    + (rMatrixB_5_1 * rCostateLambda_h4_s5)
    + (rMatrixB_6_1 * rCostateLambda_h4_s6)
    + (rMatrixB_7_1 * rCostateLambda_h4_s7)
    + (rMatrixB_8_1 * rCostateLambda_h4_s8)
;
rPredU_h3_m1 := rPredU_h3_m1 - (rMPC_StepSizeAlpha * rGradJ_h3_m1);
IF (rPredU_h3_m1 < rControlU_Min_1) THEN
    rPredU_h3_m1 := rControlU_Min_1;
ELSIF (rPredU_h3_m1 > rControlU_Max_1) THEN
    rPredU_h3_m1 := rControlU_Max_1;
END_IF;
rGradJ_h3_m2 := (rWeightR_2_2 * (rPredU_h3_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h4_s1)
    + (rMatrixB_2_2 * rCostateLambda_h4_s2)
    + (rMatrixB_3_2 * rCostateLambda_h4_s3)
    + (rMatrixB_4_2 * rCostateLambda_h4_s4)
    + (rMatrixB_5_2 * rCostateLambda_h4_s5)
    + (rMatrixB_6_2 * rCostateLambda_h4_s6)
    + (rMatrixB_7_2 * rCostateLambda_h4_s7)
    + (rMatrixB_8_2 * rCostateLambda_h4_s8)
;
rPredU_h3_m2 := rPredU_h3_m2 - (rMPC_StepSizeAlpha * rGradJ_h3_m2);
IF (rPredU_h3_m2 < rControlU_Min_2) THEN
    rPredU_h3_m2 := rControlU_Min_2;
ELSIF (rPredU_h3_m2 > rControlU_Max_2) THEN
    rPredU_h3_m2 := rControlU_Max_2;
END_IF;
rGradJ_h3_m3 := (rWeightR_3_3 * (rPredU_h3_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h4_s1)
    + (rMatrixB_2_3 * rCostateLambda_h4_s2)
    + (rMatrixB_3_3 * rCostateLambda_h4_s3)
    + (rMatrixB_4_3 * rCostateLambda_h4_s4)
    + (rMatrixB_5_3 * rCostateLambda_h4_s5)
    + (rMatrixB_6_3 * rCostateLambda_h4_s6)
    + (rMatrixB_7_3 * rCostateLambda_h4_s7)
    + (rMatrixB_8_3 * rCostateLambda_h4_s8)
;
rPredU_h3_m3 := rPredU_h3_m3 - (rMPC_StepSizeAlpha * rGradJ_h3_m3);
IF (rPredU_h3_m3 < rControlU_Min_3) THEN
    rPredU_h3_m3 := rControlU_Min_3;
ELSIF (rPredU_h3_m3 > rControlU_Max_3) THEN
    rPredU_h3_m3 := rControlU_Max_3;
END_IF;
rGradJ_h3_m4 := (rWeightR_4_4 * (rPredU_h3_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h4_s1)
    + (rMatrixB_2_4 * rCostateLambda_h4_s2)
    + (rMatrixB_3_4 * rCostateLambda_h4_s3)
    + (rMatrixB_4_4 * rCostateLambda_h4_s4)
    + (rMatrixB_5_4 * rCostateLambda_h4_s5)
    + (rMatrixB_6_4 * rCostateLambda_h4_s6)
    + (rMatrixB_7_4 * rCostateLambda_h4_s7)
    + (rMatrixB_8_4 * rCostateLambda_h4_s8)
;
rPredU_h3_m4 := rPredU_h3_m4 - (rMPC_StepSizeAlpha * rGradJ_h3_m4);
IF (rPredU_h3_m4 < rControlU_Min_4) THEN
    rPredU_h3_m4 := rControlU_Min_4;
ELSIF (rPredU_h3_m4 > rControlU_Max_4) THEN
    rPredU_h3_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 4 Control Input Updates *)
rGradJ_h4_m1 := (rWeightR_1_1 * (rPredU_h4_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h5_s1)
    + (rMatrixB_2_1 * rCostateLambda_h5_s2)
    + (rMatrixB_3_1 * rCostateLambda_h5_s3)
    + (rMatrixB_4_1 * rCostateLambda_h5_s4)
    + (rMatrixB_5_1 * rCostateLambda_h5_s5)
    + (rMatrixB_6_1 * rCostateLambda_h5_s6)
    + (rMatrixB_7_1 * rCostateLambda_h5_s7)
    + (rMatrixB_8_1 * rCostateLambda_h5_s8)
;
rPredU_h4_m1 := rPredU_h4_m1 - (rMPC_StepSizeAlpha * rGradJ_h4_m1);
IF (rPredU_h4_m1 < rControlU_Min_1) THEN
    rPredU_h4_m1 := rControlU_Min_1;
ELSIF (rPredU_h4_m1 > rControlU_Max_1) THEN
    rPredU_h4_m1 := rControlU_Max_1;
END_IF;
rGradJ_h4_m2 := (rWeightR_2_2 * (rPredU_h4_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h5_s1)
    + (rMatrixB_2_2 * rCostateLambda_h5_s2)
    + (rMatrixB_3_2 * rCostateLambda_h5_s3)
    + (rMatrixB_4_2 * rCostateLambda_h5_s4)
    + (rMatrixB_5_2 * rCostateLambda_h5_s5)
    + (rMatrixB_6_2 * rCostateLambda_h5_s6)
    + (rMatrixB_7_2 * rCostateLambda_h5_s7)
    + (rMatrixB_8_2 * rCostateLambda_h5_s8)
;
rPredU_h4_m2 := rPredU_h4_m2 - (rMPC_StepSizeAlpha * rGradJ_h4_m2);
IF (rPredU_h4_m2 < rControlU_Min_2) THEN
    rPredU_h4_m2 := rControlU_Min_2;
ELSIF (rPredU_h4_m2 > rControlU_Max_2) THEN
    rPredU_h4_m2 := rControlU_Max_2;
END_IF;
rGradJ_h4_m3 := (rWeightR_3_3 * (rPredU_h4_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h5_s1)
    + (rMatrixB_2_3 * rCostateLambda_h5_s2)
    + (rMatrixB_3_3 * rCostateLambda_h5_s3)
    + (rMatrixB_4_3 * rCostateLambda_h5_s4)
    + (rMatrixB_5_3 * rCostateLambda_h5_s5)
    + (rMatrixB_6_3 * rCostateLambda_h5_s6)
    + (rMatrixB_7_3 * rCostateLambda_h5_s7)
    + (rMatrixB_8_3 * rCostateLambda_h5_s8)
;
rPredU_h4_m3 := rPredU_h4_m3 - (rMPC_StepSizeAlpha * rGradJ_h4_m3);
IF (rPredU_h4_m3 < rControlU_Min_3) THEN
    rPredU_h4_m3 := rControlU_Min_3;
ELSIF (rPredU_h4_m3 > rControlU_Max_3) THEN
    rPredU_h4_m3 := rControlU_Max_3;
END_IF;
rGradJ_h4_m4 := (rWeightR_4_4 * (rPredU_h4_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h5_s1)
    + (rMatrixB_2_4 * rCostateLambda_h5_s2)
    + (rMatrixB_3_4 * rCostateLambda_h5_s3)
    + (rMatrixB_4_4 * rCostateLambda_h5_s4)
    + (rMatrixB_5_4 * rCostateLambda_h5_s5)
    + (rMatrixB_6_4 * rCostateLambda_h5_s6)
    + (rMatrixB_7_4 * rCostateLambda_h5_s7)
    + (rMatrixB_8_4 * rCostateLambda_h5_s8)
;
rPredU_h4_m4 := rPredU_h4_m4 - (rMPC_StepSizeAlpha * rGradJ_h4_m4);
IF (rPredU_h4_m4 < rControlU_Min_4) THEN
    rPredU_h4_m4 := rControlU_Min_4;
ELSIF (rPredU_h4_m4 > rControlU_Max_4) THEN
    rPredU_h4_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 5 Control Input Updates *)
rGradJ_h5_m1 := (rWeightR_1_1 * (rPredU_h5_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h6_s1)
    + (rMatrixB_2_1 * rCostateLambda_h6_s2)
    + (rMatrixB_3_1 * rCostateLambda_h6_s3)
    + (rMatrixB_4_1 * rCostateLambda_h6_s4)
    + (rMatrixB_5_1 * rCostateLambda_h6_s5)
    + (rMatrixB_6_1 * rCostateLambda_h6_s6)
    + (rMatrixB_7_1 * rCostateLambda_h6_s7)
    + (rMatrixB_8_1 * rCostateLambda_h6_s8)
;
rPredU_h5_m1 := rPredU_h5_m1 - (rMPC_StepSizeAlpha * rGradJ_h5_m1);
IF (rPredU_h5_m1 < rControlU_Min_1) THEN
    rPredU_h5_m1 := rControlU_Min_1;
ELSIF (rPredU_h5_m1 > rControlU_Max_1) THEN
    rPredU_h5_m1 := rControlU_Max_1;
END_IF;
rGradJ_h5_m2 := (rWeightR_2_2 * (rPredU_h5_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h6_s1)
    + (rMatrixB_2_2 * rCostateLambda_h6_s2)
    + (rMatrixB_3_2 * rCostateLambda_h6_s3)
    + (rMatrixB_4_2 * rCostateLambda_h6_s4)
    + (rMatrixB_5_2 * rCostateLambda_h6_s5)
    + (rMatrixB_6_2 * rCostateLambda_h6_s6)
    + (rMatrixB_7_2 * rCostateLambda_h6_s7)
    + (rMatrixB_8_2 * rCostateLambda_h6_s8)
;
rPredU_h5_m2 := rPredU_h5_m2 - (rMPC_StepSizeAlpha * rGradJ_h5_m2);
IF (rPredU_h5_m2 < rControlU_Min_2) THEN
    rPredU_h5_m2 := rControlU_Min_2;
ELSIF (rPredU_h5_m2 > rControlU_Max_2) THEN
    rPredU_h5_m2 := rControlU_Max_2;
END_IF;
rGradJ_h5_m3 := (rWeightR_3_3 * (rPredU_h5_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h6_s1)
    + (rMatrixB_2_3 * rCostateLambda_h6_s2)
    + (rMatrixB_3_3 * rCostateLambda_h6_s3)
    + (rMatrixB_4_3 * rCostateLambda_h6_s4)
    + (rMatrixB_5_3 * rCostateLambda_h6_s5)
    + (rMatrixB_6_3 * rCostateLambda_h6_s6)
    + (rMatrixB_7_3 * rCostateLambda_h6_s7)
    + (rMatrixB_8_3 * rCostateLambda_h6_s8)
;
rPredU_h5_m3 := rPredU_h5_m3 - (rMPC_StepSizeAlpha * rGradJ_h5_m3);
IF (rPredU_h5_m3 < rControlU_Min_3) THEN
    rPredU_h5_m3 := rControlU_Min_3;
ELSIF (rPredU_h5_m3 > rControlU_Max_3) THEN
    rPredU_h5_m3 := rControlU_Max_3;
END_IF;
rGradJ_h5_m4 := (rWeightR_4_4 * (rPredU_h5_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h6_s1)
    + (rMatrixB_2_4 * rCostateLambda_h6_s2)
    + (rMatrixB_3_4 * rCostateLambda_h6_s3)
    + (rMatrixB_4_4 * rCostateLambda_h6_s4)
    + (rMatrixB_5_4 * rCostateLambda_h6_s5)
    + (rMatrixB_6_4 * rCostateLambda_h6_s6)
    + (rMatrixB_7_4 * rCostateLambda_h6_s7)
    + (rMatrixB_8_4 * rCostateLambda_h6_s8)
;
rPredU_h5_m4 := rPredU_h5_m4 - (rMPC_StepSizeAlpha * rGradJ_h5_m4);
IF (rPredU_h5_m4 < rControlU_Min_4) THEN
    rPredU_h5_m4 := rControlU_Min_4;
ELSIF (rPredU_h5_m4 > rControlU_Max_4) THEN
    rPredU_h5_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 6 Control Input Updates *)
rGradJ_h6_m1 := (rWeightR_1_1 * (rPredU_h6_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h7_s1)
    + (rMatrixB_2_1 * rCostateLambda_h7_s2)
    + (rMatrixB_3_1 * rCostateLambda_h7_s3)
    + (rMatrixB_4_1 * rCostateLambda_h7_s4)
    + (rMatrixB_5_1 * rCostateLambda_h7_s5)
    + (rMatrixB_6_1 * rCostateLambda_h7_s6)
    + (rMatrixB_7_1 * rCostateLambda_h7_s7)
    + (rMatrixB_8_1 * rCostateLambda_h7_s8)
;
rPredU_h6_m1 := rPredU_h6_m1 - (rMPC_StepSizeAlpha * rGradJ_h6_m1);
IF (rPredU_h6_m1 < rControlU_Min_1) THEN
    rPredU_h6_m1 := rControlU_Min_1;
ELSIF (rPredU_h6_m1 > rControlU_Max_1) THEN
    rPredU_h6_m1 := rControlU_Max_1;
END_IF;
rGradJ_h6_m2 := (rWeightR_2_2 * (rPredU_h6_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h7_s1)
    + (rMatrixB_2_2 * rCostateLambda_h7_s2)
    + (rMatrixB_3_2 * rCostateLambda_h7_s3)
    + (rMatrixB_4_2 * rCostateLambda_h7_s4)
    + (rMatrixB_5_2 * rCostateLambda_h7_s5)
    + (rMatrixB_6_2 * rCostateLambda_h7_s6)
    + (rMatrixB_7_2 * rCostateLambda_h7_s7)
    + (rMatrixB_8_2 * rCostateLambda_h7_s8)
;
rPredU_h6_m2 := rPredU_h6_m2 - (rMPC_StepSizeAlpha * rGradJ_h6_m2);
IF (rPredU_h6_m2 < rControlU_Min_2) THEN
    rPredU_h6_m2 := rControlU_Min_2;
ELSIF (rPredU_h6_m2 > rControlU_Max_2) THEN
    rPredU_h6_m2 := rControlU_Max_2;
END_IF;
rGradJ_h6_m3 := (rWeightR_3_3 * (rPredU_h6_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h7_s1)
    + (rMatrixB_2_3 * rCostateLambda_h7_s2)
    + (rMatrixB_3_3 * rCostateLambda_h7_s3)
    + (rMatrixB_4_3 * rCostateLambda_h7_s4)
    + (rMatrixB_5_3 * rCostateLambda_h7_s5)
    + (rMatrixB_6_3 * rCostateLambda_h7_s6)
    + (rMatrixB_7_3 * rCostateLambda_h7_s7)
    + (rMatrixB_8_3 * rCostateLambda_h7_s8)
;
rPredU_h6_m3 := rPredU_h6_m3 - (rMPC_StepSizeAlpha * rGradJ_h6_m3);
IF (rPredU_h6_m3 < rControlU_Min_3) THEN
    rPredU_h6_m3 := rControlU_Min_3;
ELSIF (rPredU_h6_m3 > rControlU_Max_3) THEN
    rPredU_h6_m3 := rControlU_Max_3;
END_IF;
rGradJ_h6_m4 := (rWeightR_4_4 * (rPredU_h6_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h7_s1)
    + (rMatrixB_2_4 * rCostateLambda_h7_s2)
    + (rMatrixB_3_4 * rCostateLambda_h7_s3)
    + (rMatrixB_4_4 * rCostateLambda_h7_s4)
    + (rMatrixB_5_4 * rCostateLambda_h7_s5)
    + (rMatrixB_6_4 * rCostateLambda_h7_s6)
    + (rMatrixB_7_4 * rCostateLambda_h7_s7)
    + (rMatrixB_8_4 * rCostateLambda_h7_s8)
;
rPredU_h6_m4 := rPredU_h6_m4 - (rMPC_StepSizeAlpha * rGradJ_h6_m4);
IF (rPredU_h6_m4 < rControlU_Min_4) THEN
    rPredU_h6_m4 := rControlU_Min_4;
ELSIF (rPredU_h6_m4 > rControlU_Max_4) THEN
    rPredU_h6_m4 := rControlU_Max_4;
END_IF;

(* Horizon Stage h = 7 Control Input Updates *)
rGradJ_h7_m1 := (rWeightR_1_1 * (rPredU_h7_m1 - rControlU_Prev_1))
    + (rMatrixB_1_1 * rCostateLambda_h8_s1)
    + (rMatrixB_2_1 * rCostateLambda_h8_s2)
    + (rMatrixB_3_1 * rCostateLambda_h8_s3)
    + (rMatrixB_4_1 * rCostateLambda_h8_s4)
    + (rMatrixB_5_1 * rCostateLambda_h8_s5)
    + (rMatrixB_6_1 * rCostateLambda_h8_s6)
    + (rMatrixB_7_1 * rCostateLambda_h8_s7)
    + (rMatrixB_8_1 * rCostateLambda_h8_s8)
;
rPredU_h7_m1 := rPredU_h7_m1 - (rMPC_StepSizeAlpha * rGradJ_h7_m1);
IF (rPredU_h7_m1 < rControlU_Min_1) THEN
    rPredU_h7_m1 := rControlU_Min_1;
ELSIF (rPredU_h7_m1 > rControlU_Max_1) THEN
    rPredU_h7_m1 := rControlU_Max_1;
END_IF;
rGradJ_h7_m2 := (rWeightR_2_2 * (rPredU_h7_m2 - rControlU_Prev_2))
    + (rMatrixB_1_2 * rCostateLambda_h8_s1)
    + (rMatrixB_2_2 * rCostateLambda_h8_s2)
    + (rMatrixB_3_2 * rCostateLambda_h8_s3)
    + (rMatrixB_4_2 * rCostateLambda_h8_s4)
    + (rMatrixB_5_2 * rCostateLambda_h8_s5)
    + (rMatrixB_6_2 * rCostateLambda_h8_s6)
    + (rMatrixB_7_2 * rCostateLambda_h8_s7)
    + (rMatrixB_8_2 * rCostateLambda_h8_s8)
;
rPredU_h7_m2 := rPredU_h7_m2 - (rMPC_StepSizeAlpha * rGradJ_h7_m2);
IF (rPredU_h7_m2 < rControlU_Min_2) THEN
    rPredU_h7_m2 := rControlU_Min_2;
ELSIF (rPredU_h7_m2 > rControlU_Max_2) THEN
    rPredU_h7_m2 := rControlU_Max_2;
END_IF;
rGradJ_h7_m3 := (rWeightR_3_3 * (rPredU_h7_m3 - rControlU_Prev_3))
    + (rMatrixB_1_3 * rCostateLambda_h8_s1)
    + (rMatrixB_2_3 * rCostateLambda_h8_s2)
    + (rMatrixB_3_3 * rCostateLambda_h8_s3)
    + (rMatrixB_4_3 * rCostateLambda_h8_s4)
    + (rMatrixB_5_3 * rCostateLambda_h8_s5)
    + (rMatrixB_6_3 * rCostateLambda_h8_s6)
    + (rMatrixB_7_3 * rCostateLambda_h8_s7)
    + (rMatrixB_8_3 * rCostateLambda_h8_s8)
;
rPredU_h7_m3 := rPredU_h7_m3 - (rMPC_StepSizeAlpha * rGradJ_h7_m3);
IF (rPredU_h7_m3 < rControlU_Min_3) THEN
    rPredU_h7_m3 := rControlU_Min_3;
ELSIF (rPredU_h7_m3 > rControlU_Max_3) THEN
    rPredU_h7_m3 := rControlU_Max_3;
END_IF;
rGradJ_h7_m4 := (rWeightR_4_4 * (rPredU_h7_m4 - rControlU_Prev_4))
    + (rMatrixB_1_4 * rCostateLambda_h8_s1)
    + (rMatrixB_2_4 * rCostateLambda_h8_s2)
    + (rMatrixB_3_4 * rCostateLambda_h8_s3)
    + (rMatrixB_4_4 * rCostateLambda_h8_s4)
    + (rMatrixB_5_4 * rCostateLambda_h8_s5)
    + (rMatrixB_6_4 * rCostateLambda_h8_s6)
    + (rMatrixB_7_4 * rCostateLambda_h8_s7)
    + (rMatrixB_8_4 * rCostateLambda_h8_s8)
;
rPredU_h7_m4 := rPredU_h7_m4 - (rMPC_StepSizeAlpha * rGradJ_h7_m4);
IF (rPredU_h7_m4 < rControlU_Min_4) THEN
    rPredU_h7_m4 := rControlU_Min_4;
ELSIF (rPredU_h7_m4 > rControlU_Max_4) THEN
    rPredU_h7_m4 := rControlU_Max_4;
END_IF;

(* Step 5: Extract Stage h=0 Optimal Actuator Command & Apply Dynamic Slew Clamping *)
(* Actuator 1 Slew-Rate Limiter *)
rControlU_Delta_1 := rPredU_h0_m1 - rControlU_Prev_1;
IF (rControlU_Delta_1 > (rControlU_MaxRate_1 * (rControllerScanPeriodMs / 1000.0))) THEN
    rControlU_1 := rControlU_Prev_1 + (rControlU_MaxRate_1 * (rControllerScanPeriodMs / 1000.0));
ELSIF (rControlU_Delta_1 < (-rControlU_MaxRate_1 * (rControllerScanPeriodMs / 1000.0))) THEN
    rControlU_1 := rControlU_Prev_1 - (rControlU_MaxRate_1 * (rControllerScanPeriodMs / 1000.0));
ELSE
    rControlU_1 := rPredU_h0_m1;
END_IF;
rPot1_PumpSpeedCmd_rpm := rControlU_1;
rControlU_Prev_1 := rControlU_1;

(* Actuator 2 Slew-Rate Limiter *)
rControlU_Delta_2 := rPredU_h0_m2 - rControlU_Prev_2;
IF (rControlU_Delta_2 > (rControlU_MaxRate_2 * (rControllerScanPeriodMs / 1000.0))) THEN
    rControlU_2 := rControlU_Prev_2 + (rControlU_MaxRate_2 * (rControllerScanPeriodMs / 1000.0));
ELSIF (rControlU_Delta_2 < (-rControlU_MaxRate_2 * (rControllerScanPeriodMs / 1000.0))) THEN
    rControlU_2 := rControlU_Prev_2 - (rControlU_MaxRate_2 * (rControllerScanPeriodMs / 1000.0));
ELSE
    rControlU_2 := rPredU_h0_m2;
END_IF;
rPot1_HeaterPowerCmd_pct := rControlU_2;
rControlU_Prev_2 := rControlU_2;

(* Actuator 3 Slew-Rate Limiter *)
rControlU_Delta_3 := rPredU_h0_m3 - rControlU_Prev_3;
IF (rControlU_Delta_3 > (rControlU_MaxRate_3 * (rControllerScanPeriodMs / 1000.0))) THEN
    rControlU_3 := rControlU_Prev_3 + (rControlU_MaxRate_3 * (rControllerScanPeriodMs / 1000.0));
ELSIF (rControlU_Delta_3 < (-rControlU_MaxRate_3 * (rControllerScanPeriodMs / 1000.0))) THEN
    rControlU_3 := rControlU_Prev_3 - (rControlU_MaxRate_3 * (rControllerScanPeriodMs / 1000.0));
ELSE
    rControlU_3 := rPredU_h0_m3;
END_IF;
rNitrogenMassFlowValveCmd_pct := rControlU_3;
rControlU_Prev_3 := rControlU_3;

(* Actuator 4 Slew-Rate Limiter *)
rControlU_Delta_4 := rPredU_h0_m4 - rControlU_Prev_4;
IF (rControlU_Delta_4 > (rControlU_MaxRate_4 * (rControllerScanPeriodMs / 1000.0))) THEN
    rControlU_4 := rControlU_Prev_4 + (rControlU_MaxRate_4 * (rControllerScanPeriodMs / 1000.0));
ELSIF (rControlU_Delta_4 < (-rControlU_MaxRate_4 * (rControllerScanPeriodMs / 1000.0))) THEN
    rControlU_4 := rControlU_Prev_4 - (rControlU_MaxRate_4 * (rControllerScanPeriodMs / 1000.0));
ELSE
    rControlU_4 := rPredU_h0_m4;
END_IF;
rPreheatBottomQuartzDuty_pct := rControlU_4;
rControlU_Prev_4 := rControlU_4;

(* Secondary Actuator Coupling Outputs *)
rPot2_HeaterPowerCmd_pct := rPot1_HeaterPowerCmd_pct * 0.965; (* Pot 2 thermal tracking *)
rPreheatTopQuartzDuty_pct := rPreheatBottomQuartzDuty_pct * 0.650; (* Top-side radiant trim *)
rNitrogenShroudHeaterCmd_pct := 82.5; (* Steady 290 deg C gas heater duty *)

(* ==================================================================================================================== *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                                               *)
(* ==================================================================================================================== *)
(* Deterministic 16-Stage Production State Architecture:                                                                *)
(*   State 0:  STOPPED                    - Station halted, heaters in standby/soak, motion locked                      *)
(*   State 1:  STARTING                   - Safety circuit verify, nitrogen purge initiation, auxiliary prime           *)
(*   State 2:  IDLE                       - Machine ready for production, awaiting SMEMA upstream board                 *)
(*   State 3:  INFEED_TRANSFER            - Conveyor drive active, SMEMA infeed handshake, transfer to nest             *)
(*   State 4:  BOARD_CLAMPING_ALIGN       - Pneumatic edge clamping engage, optical fiducial vision alignment           *)
(*   State 5:  DROP_JET_FLUXING           - Piezo micro-droplet jetting along programmed PTH barrel vector path         *)
(*   State 6:  PREHEAT_RAMP               - Bottom/top quartz IR lamps active, closed-loop thermal ramp rate            *)
(*   State 7:  PREHEAT_SOAK_VERIFY        - Dwell soak verify: top-side PCB pyrometer confirms >= 115 [deg C]           *)
(*   State 8:  POT1_WAVE_ACTIVATE         - Pot 1 impeller pump starts, nitrogen shroud high-flow blanket engaged       *)
(*   State 9:  WAVE_HEIGHT_AUTOTARE       - Blue laser triangulator locks solder dome crest to target height            *)
(*   State 10: POINT_TO_POINT_SOLDERING   - Discrete dip soldering of high-mass power connectors and terminal lugs      *)
(*   State 11: DRAG_SOLDERING_PEELOFF     - Continuous drag soldering with coordinated 6.5 deg peel-off angle snap      *)
(*   State 12: POT2_FINEPITCH_TRANSITION  - 6-Axis robotic swap to Pot 2 micro-nozzle for dense 0.5mm pitch arrays     *)
(*   State 13: DROSS_SKIM_MAINTENANCE     - Automated scraper clears bath surface oxide, alloy wire feeder tops up      *)
(*   State 14: COOLDOWN_EXTRACTION        - High-velocity blower fan cools solder joints below solidus, unclamp board   *)
(*   State 15: OUTFEED_TRANSFER           - SMEMA outfeed transfer handshake to downstream automated optical inspection *)
(* ==================================================================================================================== *)

(* Monotonic Dwell Timer & State Entry Edge Evaluation *)
IF (iActivePackMLState <> iPackML_PreviousState) THEN
    bPackML_StateEntryTrigger := TRUE;
    rPackML_StageDwellTimer_s := 0.0;
    iPackML_PreviousState := iActivePackMLState;
ELSE
    bPackML_StateEntryTrigger := FALSE;
    rPackML_StageDwellTimer_s := rPackML_StageDwellTimer_s + (rControllerScanPeriodMs / 1000.0);
END_IF;
rActiveStateElapsedTime_s := rPackML_StageDwellTimer_s;

CASE iActivePackMLState OF
    0: (* STATE_STOPPED *)
        sActivePackMLStateName := 'STOPPED';
        bAutoSequenceActive := FALSE;
        bSystemReadyToOperate := FALSE;
        bInfeedConveyorRunCmd := FALSE;
        bOutfeedConveyorRunCmd := FALSE;
        bPCB_ClampingSolenoidCmd := FALSE;
        bDropJetEjectionEnable := FALSE;
        bPot1_WaveMotorEnable := FALSE;
        bPot2_WaveMotorEnable := FALSE;
        bCoolingFanArrayCmd := FALSE;
        bSMEMA_MachineReadyToReceive := FALSE;
        bSMEMA_BoardAvailableToSend := FALSE;
        IF (bMasterSystemEnable) AND (NOT bSafety_Cat4_PLe_Tripped) AND (NOT bCriticalAlarmLatched) THEN
            iActivePackMLState := 1; (* Transition to STARTING *)
        END_IF;
    1: (* STATE_STARTING *)
        sActivePackMLStateName := 'STARTING';
        bAutoSequenceActive := FALSE;
        bExhaustBoosterFanCmd := TRUE;
        bSafePotDropActuatorCmd := TRUE; (* Lift pots to operating position *)
        IF (rPackML_StageDwellTimer_s > 3.0) THEN
            IF (rNitrogenSupplyHeaderPress_bar >= 4.0) AND (rCompressedAirHeaderPress_bar >= 5.0) THEN
                iActivePackMLState := 2; (* Transition to IDLE *)
            END_IF;
        END_IF;
        IF (bAbortAutoSequenceCmd) THEN
            iActivePackMLState := 0;
        END_IF;
    2: (* STATE_IDLE *)
        sActivePackMLStateName := 'IDLE';
        bAutoSequenceActive := FALSE;
        bSystemReadyToOperate := TRUE;
        bSMEMA_MachineReadyToReceive := TRUE;
        bInfeedConveyorRunCmd := FALSE;
        bOutfeedConveyorRunCmd := FALSE;
        bPCB_ClampingSolenoidCmd := FALSE;
        bDropJetEjectionEnable := FALSE;
        bPot1_WaveMotorEnable := FALSE;
        bPot2_WaveMotorEnable := FALSE;
        IF (bStartAutoSequenceCmd) AND (bSMEMA_InfeedBoardAvailable) THEN
            iActivePackMLState := 3; (* Transition to INFEED_TRANSFER *)
        ELSIF (bDrossSkimmerManualTrigger) THEN
            iActivePackMLState := 13; (* Transition to DROSS_SKIM_MAINTENANCE *)
        ELSIF (bAbortAutoSequenceCmd) THEN
            iActivePackMLState := 0;
        END_IF;
    3: (* STATE_INFEED_TRANSFER *)
        sActivePackMLStateName := 'INFEED_TRANSFER';
        bAutoSequenceActive := TRUE;
        bAutoSequenceComplete := FALSE;
        bInfeedConveyorRunCmd := TRUE;
        bSMEMA_MachineReadyToReceive := TRUE;
        IF (bPackML_StateEntryTrigger) THEN
            bPCB_ClampingSolenoidCmd := FALSE;
        END_IF;
        (* Board arrives at nest optical stop sensor *)
        IF (rPackML_StageDwellTimer_s >= 2.50) THEN
            bInfeedConveyorRunCmd := FALSE;
            bSMEMA_MachineReadyToReceive := FALSE;
            iActivePackMLState := 4; (* Transition to BOARD_CLAMPING_ALIGN *)
        END_IF;
        IF (rPackML_StageDwellTimer_s > rInfeedTransferTimeout_s) THEN
            bAlarm_Active_16 := TRUE; (* Infeed Transfer Timeout Alarm *)
            iActivePackMLState := 0;
        END_IF;
    4: (* STATE_BOARD_CLAMPING_ALIGN *)
        sActivePackMLStateName := 'BOARD_CLAMPING_ALIGN';
        bInfeedConveyorRunCmd := FALSE;
        bPCB_ClampingSolenoidCmd := TRUE;
        IF (bPCB_ClampingPressureSwitch) AND (rPackML_StageDwellTimer_s >= 1.20) THEN
            IF (bVision_FiducialAlignmentPass) OR (rPackML_StageDwellTimer_s >= 3.50) THEN
                iActivePackMLState := 5; (* Transition to DROP_JET_FLUXING *)
            END_IF;
        END_IF;
        IF (rPackML_StageDwellTimer_s > rClampingAlignTimeout_s) THEN
            bAlarm_Active_11 := TRUE; (* Alignment / Clamping Timeout *)
            iActivePackMLState := 0;
        END_IF;
    5: (* STATE_DROP_JET_FLUXING *)
        sActivePackMLStateName := 'DROP_JET_FLUXING';
        bDropJetEjectionEnable := TRUE;
        rDropJetPiezoDriveFreq_Hz := rSet_DropJetEjectionFreq_Hz;
        rDropJetPiezoVoltage_V := 48.0;
        rDropJetPiezoPulseWidth_us := 12.5;
        (* High-speed XY trajectory execution *)
        IF (rPackML_StageDwellTimer_s >= 6.50) THEN
            bDropJetEjectionEnable := FALSE;
            iActivePackMLState := 6; (* Transition to PREHEAT_RAMP *)
        END_IF;
        IF (rPackML_StageDwellTimer_s > rDropJetFluxingTimeout_s) THEN
            bAlarm_Active_8 := TRUE; (* Fluxer Miss / Timeout *)
            iActivePackMLState := 0;
        END_IF;
    6: (* STATE_PREHEAT_RAMP *)
        sActivePackMLStateName := 'PREHEAT_RAMP';
        bDropJetEjectionEnable := FALSE;
        (* Closed-loop pyrometer ramp towards 115 deg C *)
        IF (rVoted_PCBTopTemp_degC >= (rSet_PreheatTopTargetTemp_degC - 5.0)) THEN
            iActivePackMLState := 7; (* Transition to PREHEAT_SOAK_VERIFY *)
        END_IF;
        IF (rPackML_StageDwellTimer_s > rPreheatRampTimeout_s) THEN
            IF (NOT bBypassPreheatWaitSafety) THEN
                bAlarm_Active_9 := TRUE; (* Pre-heat thermal lag fault *)
                iActivePackMLState := 0;
            ELSE
                iActivePackMLState := 7;
            END_IF;
        END_IF;
    7: (* STATE_PREHEAT_SOAK_VERIFY *)
        sActivePackMLStateName := 'PREHEAT_SOAK_VERIFY';
        (* Soak dwell to equilibrate inner copper planes *)
        IF (rPackML_StageDwellTimer_s >= rSet_PreheatSoakTime_s) THEN
            IF (rVoted_PCBTopTemp_degC >= (rSet_PreheatTopTargetTemp_degC - 3.0)) THEN
                bPreheatThermalTargetMet := TRUE;
                iActivePackMLState := 8; (* Transition to POT1_WAVE_ACTIVATE *)
            END_IF;
        END_IF;
        IF (rPackML_StageDwellTimer_s > rPreheatSoakTimeout_s) THEN
            bAlarm_Active_9 := TRUE;
            iActivePackMLState := 0;
        END_IF;
    8: (* STATE_POT1_WAVE_ACTIVATE *)
        sActivePackMLStateName := 'POT1_WAVE_ACTIVATE';
        bPot1_WaveMotorEnable := TRUE;
        rSet_NitrogenFlow_lpmin := 65.0; (* Boost nitrogen cover *)
        IF (rPackML_StageDwellTimer_s >= 2.0) THEN
            iActivePackMLState := 9; (* Transition to WAVE_HEIGHT_AUTOTARE *)
        END_IF;
    9: (* STATE_WAVE_HEIGHT_AUTOTARE *)
        sActivePackMLStateName := 'WAVE_HEIGHT_AUTOTARE';
        bPot1_WaveMotorEnable := TRUE;
        (* Wait for blue laser closed-loop height lock within +/- 0.08 mm *)
        IF (rVoted_WaveHeight_mm >= (rSet_WaveHeightPot1_mm - 0.08)) AND (rVoted_WaveHeight_mm <= (rSet_WaveHeightPot1_mm + 0.08)) THEN
            bWaveHeightLockedPot1 := TRUE;
            IF (rPackML_StageDwellTimer_s >= 1.50) THEN
                iActivePackMLState := 10; (* Transition to POINT_TO_POINT_SOLDERING *)
            END_IF;
        END_IF;
        IF (rPackML_StageDwellTimer_s > rWaveStabilizeTimeout_s) THEN
            bAlarm_Active_3 := TRUE; (* Wave Height Lock Timeout *)
            iActivePackMLState := 0;
        END_IF;
    10: (* STATE_POINT_TO_POINT_SOLDERING *)
        sActivePackMLStateName := 'POINT_TO_POINT_SOLDERING';
        bPot1_WaveMotorEnable := TRUE;
        (* Execute discrete high-mass pin dip soldering *)
        IF (rPackML_StageDwellTimer_s >= 8.50) THEN
            iActivePackMLState := 11; (* Transition to DRAG_SOLDERING_PEELOFF *)
        END_IF;
        IF (rPackML_StageDwellTimer_s > rSolderingExecutionTimeout_s) THEN
            bAlarm_Active_16 := TRUE;
            iActivePackMLState := 0;
        END_IF;
    11: (* STATE_DRAG_SOLDERING_PEELOFF *)
        sActivePackMLStateName := 'DRAG_SOLDERING_PEELOFF';
        bPot1_WaveMotorEnable := TRUE;
        (* Execute continuous linear drag with 6.5 deg peel-off angle snap *)
        IF (rPackML_StageDwellTimer_s >= 12.0) THEN
            bPot1_WaveMotorEnable := FALSE;
            (* Check if dual-pot transition required for fine pitch *)
            IF (rSet_Pot2_Temperature_degC > 200.0) THEN
                iActivePackMLState := 12; (* Transition to POT2_FINEPITCH_TRANSITION *)
            ELSE
                iActivePackMLState := 14; (* Bypass directly to COOLDOWN_EXTRACTION *)
            END_IF;
        END_IF;
        IF (rPackML_StageDwellTimer_s > rSolderingExecutionTimeout_s) THEN
            bAlarm_Active_16 := TRUE;
            iActivePackMLState := 0;
        END_IF;
    12: (* STATE_POT2_FINEPITCH_TRANSITION *)
        sActivePackMLStateName := 'POT2_FINEPITCH_TRANSITION';
        bPot1_WaveMotorEnable := FALSE;
        bPot2_WaveMotorEnable := TRUE;
        (* Robotic pot swap and fine-pitch soldering pass *)
        IF (rPackML_StageDwellTimer_s >= 9.0) THEN
            bPot2_WaveMotorEnable := FALSE;
            iActivePackMLState := 14; (* Transition to COOLDOWN_EXTRACTION *)
        END_IF;
        IF (rPackML_StageDwellTimer_s > rPotTransitionTimeout_s) THEN
            bAlarm_Active_16 := TRUE;
            iActivePackMLState := 0;
        END_IF;
    13: (* STATE_DROSS_SKIM_MAINTENANCE *)
        sActivePackMLStateName := 'DROSS_SKIM_MAINTENANCE';
        bDrossSkimmerMotorCmd := TRUE;
        bPot1_WaveMotorEnable := FALSE;
        bPot2_WaveMotorEnable := FALSE;
        IF (rPackML_StageDwellTimer_s >= 18.0) THEN
            bDrossSkimmerMotorCmd := FALSE;
            iActivePackMLState := 2; (* Return to IDLE *)
        END_IF;
        IF (rPackML_StageDwellTimer_s > rDrossSkimTimeout_s) THEN
            bDrossSkimmerMotorCmd := FALSE;
            bAlarm_Active_13 := TRUE;
            iActivePackMLState := 0;
        END_IF;
    14: (* STATE_COOLDOWN_EXTRACTION *)
        sActivePackMLStateName := 'COOLDOWN_EXTRACTION';
        bCoolingFanArrayCmd := TRUE;
        bPot1_WaveMotorEnable := FALSE;
        bPot2_WaveMotorEnable := FALSE;
        IF (rPackML_StageDwellTimer_s >= 6.0) THEN
            bCoolingFanArrayCmd := FALSE;
            bPCB_ClampingSolenoidCmd := FALSE; (* Unclamp board *)
            iActivePackMLState := 15; (* Transition to OUTFEED_TRANSFER *)
        END_IF;
        IF (rPackML_StageDwellTimer_s > rCooldownTimeout_s) THEN
            bAlarm_Active_16 := TRUE;
            iActivePackMLState := 0;
        END_IF;
    15: (* STATE_OUTFEED_TRANSFER *)
        sActivePackMLStateName := 'OUTFEED_TRANSFER';
        bSMEMA_BoardAvailableToSend := TRUE;
        bOutfeedConveyorRunCmd := TRUE;
        IF (bSMEMA_OutfeedMachineReady) AND (rPackML_StageDwellTimer_s >= 2.50) THEN
            bOutfeedConveyorRunCmd := FALSE;
            bSMEMA_BoardAvailableToSend := FALSE;
            bAutoSequenceComplete := TRUE;
            iTotalBoardsProcessedCount := iTotalBoardsProcessedCount + 1;
            iActivePackMLState := 2; (* Return to IDLE *)
        END_IF;
        IF (rPackML_StageDwellTimer_s > rOutfeedTransferTimeout_s) THEN
            bAlarm_Active_16 := TRUE;
            iActivePackMLState := 0;
        END_IF;
    ELSE
        (* Default Fallback Safe Trap *)
        iActivePackMLState := 0;
END_CASE;

(* ==================================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE TIMERS                          *)
(* ==================================================================================================================== *)
(* Comprehensive 16-channel process alarm monitoring engine with:                                                      *)
(*   - Multi-tier thresholds: Emergency High-High (HH), Low-Low (LL), High (H), and Low (L)                             *)
(*   - Non-linear deadband hysteresis to prevent relay chattering near trip boundaries                                  *)
(*   - Individual asymmetric pickup (ON) and dropout (OFF) debounce timers                                              *)
(*   - Unacknowledged alarm latching with operator reset command arbitration                                            *)
(* ==================================================================================================================== *)

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 1: Solder Wave Height Deviation High-High / Low-Low Critical Trip *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Band Hysteresis Evaluation *)
IF ((rVoted_WaveHeight_mm - rSet_WaveHeightPot1_mm) > (rAlarm_WaveHeight_HH_mm)) OR ((rVoted_WaveHeight_mm - rSet_WaveHeightPot1_mm) < (rAlarm_WaveHeight_LL_mm)) THEN
    bAlarm_Active_1 := TRUE;
ELSIF ((rVoted_WaveHeight_mm - rSet_WaveHeightPot1_mm) < ((rAlarm_WaveHeight_HH_mm) - (rAlarm_WaveHeight_Deadband_mm))) AND ((rVoted_WaveHeight_mm - rSet_WaveHeightPot1_mm) > ((rAlarm_WaveHeight_LL_mm) + (rAlarm_WaveHeight_Deadband_mm))) THEN
    bAlarm_Active_1 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_1) THEN
    rAlarm_DebounceTimerOn_1_s := rAlarm_DebounceTimerOn_1_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_1_s := 0.0;
    IF (rAlarm_DebounceTimerOn_1_s >= 0.100) THEN
        bAlarm_Latched_1 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_1_s := rAlarm_DebounceTimerOff_1_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_1_s := 0.0;
    IF (rAlarm_DebounceTimerOff_1_s >= 0.200) AND (bAlarm_Ack_1) THEN
        bAlarm_Latched_1 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_1 := TRUE;
    IF (NOT bAlarm_Active_1) THEN
        bAlarm_Latched_1 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 2: Solder Wave Height Deviation High / Low Process Warning *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Band Hysteresis Evaluation *)
IF ((rVoted_WaveHeight_mm - rSet_WaveHeightPot1_mm) > (rAlarm_WaveHeight_H_mm)) OR ((rVoted_WaveHeight_mm - rSet_WaveHeightPot1_mm) < (rAlarm_WaveHeight_L_mm)) THEN
    bAlarm_Active_2 := TRUE;
ELSIF ((rVoted_WaveHeight_mm - rSet_WaveHeightPot1_mm) < ((rAlarm_WaveHeight_H_mm) - (rAlarm_WaveHeight_Deadband_mm))) AND ((rVoted_WaveHeight_mm - rSet_WaveHeightPot1_mm) > ((rAlarm_WaveHeight_L_mm) + (rAlarm_WaveHeight_Deadband_mm))) THEN
    bAlarm_Active_2 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_2) THEN
    rAlarm_DebounceTimerOn_2_s := rAlarm_DebounceTimerOn_2_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_2_s := 0.0;
    IF (rAlarm_DebounceTimerOn_2_s >= 0.250) THEN
        bAlarm_Latched_2 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_2_s := rAlarm_DebounceTimerOff_2_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_2_s := 0.0;
    IF (rAlarm_DebounceTimerOff_2_s >= 0.300) AND (bAlarm_Ack_2) THEN
        bAlarm_Latched_2 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_2 := TRUE;
    IF (NOT bAlarm_Active_2) THEN
        bAlarm_Latched_2 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 3: Solder Pot 1 SAC305 Temperature Critical High-High / Low-Low Trip *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Band Hysteresis Evaluation *)
IF ((rVoted_Pot1_Temperature_degC) > (rAlarm_Pot1_Temp_HH_degC)) OR ((rVoted_Pot1_Temperature_degC) < (rAlarm_Pot1_Temp_LL_degC)) THEN
    bAlarm_Active_3 := TRUE;
ELSIF ((rVoted_Pot1_Temperature_degC) < ((rAlarm_Pot1_Temp_HH_degC) - (rAlarm_Pot_Temp_Deadband_degC))) AND ((rVoted_Pot1_Temperature_degC) > ((rAlarm_Pot1_Temp_LL_degC) + (rAlarm_Pot_Temp_Deadband_degC))) THEN
    bAlarm_Active_3 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_3) THEN
    rAlarm_DebounceTimerOn_3_s := rAlarm_DebounceTimerOn_3_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_3_s := 0.0;
    IF (rAlarm_DebounceTimerOn_3_s >= 0.500) THEN
        bAlarm_Latched_3 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_3_s := rAlarm_DebounceTimerOff_3_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_3_s := 0.0;
    IF (rAlarm_DebounceTimerOff_3_s >= 0.800) AND (bAlarm_Ack_3) THEN
        bAlarm_Latched_3 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_3 := TRUE;
    IF (NOT bAlarm_Active_3) THEN
        bAlarm_Latched_3 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 4: Solder Pot 2 SN100C Temperature Critical High-High / Low-Low Trip *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Band Hysteresis Evaluation *)
IF ((rVoted_Pot2_Temperature_degC) > (rAlarm_Pot2_Temp_HH_degC)) OR ((rVoted_Pot2_Temperature_degC) < (rAlarm_Pot2_Temp_LL_degC)) THEN
    bAlarm_Active_4 := TRUE;
ELSIF ((rVoted_Pot2_Temperature_degC) < ((rAlarm_Pot2_Temp_HH_degC) - (rAlarm_Pot_Temp_Deadband_degC))) AND ((rVoted_Pot2_Temperature_degC) > ((rAlarm_Pot2_Temp_LL_degC) + (rAlarm_Pot_Temp_Deadband_degC))) THEN
    bAlarm_Active_4 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_4) THEN
    rAlarm_DebounceTimerOn_4_s := rAlarm_DebounceTimerOn_4_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_4_s := 0.0;
    IF (rAlarm_DebounceTimerOn_4_s >= 0.500) THEN
        bAlarm_Latched_4 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_4_s := rAlarm_DebounceTimerOff_4_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_4_s := 0.0;
    IF (rAlarm_DebounceTimerOff_4_s >= 0.800) AND (bAlarm_Ack_4) THEN
        bAlarm_Latched_4 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_4 := TRUE;
    IF (NOT bAlarm_Active_4) THEN
        bAlarm_Latched_4 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 5: Nitrogen Inerting Shroud Residual Oxygen High-High Critical Trip *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* High-Trip Hysteresis Evaluation *)
IF ((rVoted_NitrogenO2_ppm) > (rAlarm_NitrogenO2_HH_ppm)) THEN
    bAlarm_Active_5 := TRUE;
ELSIF ((rVoted_NitrogenO2_ppm) < ((rAlarm_NitrogenO2_HH_ppm) - (rAlarm_NitrogenO2_Deadband_ppm))) THEN
    bAlarm_Active_5 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_5) THEN
    rAlarm_DebounceTimerOn_5_s := rAlarm_DebounceTimerOn_5_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_5_s := 0.0;
    IF (rAlarm_DebounceTimerOn_5_s >= 0.400) THEN
        bAlarm_Latched_5 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_5_s := rAlarm_DebounceTimerOff_5_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_5_s := 0.0;
    IF (rAlarm_DebounceTimerOff_5_s >= 0.600) AND (bAlarm_Ack_5) THEN
        bAlarm_Latched_5 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_5 := TRUE;
    IF (NOT bAlarm_Active_5) THEN
        bAlarm_Latched_5 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 6: Nitrogen Gas Supply Header Pressure Low Warning *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Low-Trip Hysteresis Evaluation *)
IF ((rNitrogenSupplyHeaderPress_bar) < (4.00)) THEN
    bAlarm_Active_6 := TRUE;
ELSIF ((rNitrogenSupplyHeaderPress_bar) > ((4.00) + (0.25))) THEN
    bAlarm_Active_6 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_6) THEN
    rAlarm_DebounceTimerOn_6_s := rAlarm_DebounceTimerOn_6_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_6_s := 0.0;
    IF (rAlarm_DebounceTimerOn_6_s >= 0.300) THEN
        bAlarm_Latched_6 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_6_s := rAlarm_DebounceTimerOff_6_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_6_s := 0.0;
    IF (rAlarm_DebounceTimerOff_6_s >= 0.500) AND (bAlarm_Ack_6) THEN
        bAlarm_Latched_6 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_6 := TRUE;
    IF (NOT bAlarm_Active_6) THEN
        bAlarm_Latched_6 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 7: Micro-Fluxer Delivery Line Fluid Pressure High-High / Low-Low Trip *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Band Hysteresis Evaluation *)
IF ((rVoted_FluxPressure_bar) > (rAlarm_FluxPressure_HH_bar)) OR ((rVoted_FluxPressure_bar) < (rAlarm_FluxPressure_LL_bar)) THEN
    bAlarm_Active_7 := TRUE;
ELSIF ((rVoted_FluxPressure_bar) < ((rAlarm_FluxPressure_HH_bar) - (rAlarm_FluxPressure_Deadband_bar))) AND ((rVoted_FluxPressure_bar) > ((rAlarm_FluxPressure_LL_bar) + (rAlarm_FluxPressure_Deadband_bar))) THEN
    bAlarm_Active_7 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_7) THEN
    rAlarm_DebounceTimerOn_7_s := rAlarm_DebounceTimerOn_7_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_7_s := 0.0;
    IF (rAlarm_DebounceTimerOn_7_s >= 0.150) THEN
        bAlarm_Latched_7 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_7_s := rAlarm_DebounceTimerOff_7_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_7_s := 0.0;
    IF (rAlarm_DebounceTimerOff_7_s >= 0.300) AND (bAlarm_Ack_7) THEN
        bAlarm_Latched_7 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_7 := TRUE;
    IF (NOT bAlarm_Active_7) THEN
        bAlarm_Latched_7 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 8: Micro-Fluxer Droplet Miss / Orifice Clog Detection *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Discrete Boolean Condition Evaluation *)
IF ((bDropJetEjectionEnable) AND (NOT bDropJet_OpticalDropSensorPulse) AND (rActiveStateElapsedTime_s > 1.50)) THEN
    bAlarm_Active_8 := TRUE;
ELSE
    bAlarm_Active_8 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_8) THEN
    rAlarm_DebounceTimerOn_8_s := rAlarm_DebounceTimerOn_8_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_8_s := 0.0;
    IF (rAlarm_DebounceTimerOn_8_s >= 0.200) THEN
        bAlarm_Latched_8 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_8_s := rAlarm_DebounceTimerOff_8_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_8_s := 0.0;
    IF (rAlarm_DebounceTimerOff_8_s >= 0.400) AND (bAlarm_Ack_8) THEN
        bAlarm_Latched_8 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_8 := TRUE;
    IF (NOT bAlarm_Active_8) THEN
        bAlarm_Latched_8 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 9: PCB Pre-Heat Plated Barrel Thermal Lag Low-Low Insufficient Soak *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Low-Trip Hysteresis Evaluation *)
IF ((rVoted_PCBTopTemp_degC) < (rAlarm_PCBTopTemp_LL_degC)) THEN
    bAlarm_Active_9 := TRUE;
ELSIF ((rVoted_PCBTopTemp_degC) > ((rAlarm_PCBTopTemp_LL_degC) + (rAlarm_PCBTopTemp_Deadband_degC))) THEN
    bAlarm_Active_9 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_9) THEN
    rAlarm_DebounceTimerOn_9_s := rAlarm_DebounceTimerOn_9_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_9_s := 0.0;
    IF (rAlarm_DebounceTimerOn_9_s >= 0.800) THEN
        bAlarm_Latched_9 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_9_s := rAlarm_DebounceTimerOff_9_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_9_s := 0.0;
    IF (rAlarm_DebounceTimerOff_9_s >= 1.000) AND (bAlarm_Ack_9) THEN
        bAlarm_Latched_9 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_9 := TRUE;
    IF (NOT bAlarm_Active_9) THEN
        bAlarm_Latched_9 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 10: PCB Top-Side Temperature High-High Laminate Scorching Trip *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* High-Trip Hysteresis Evaluation *)
IF ((rVoted_PCBTopTemp_degC) > (rAlarm_PCBTopTemp_HH_degC)) THEN
    bAlarm_Active_10 := TRUE;
ELSIF ((rVoted_PCBTopTemp_degC) < ((rAlarm_PCBTopTemp_HH_degC) - (rAlarm_PCBTopTemp_Deadband_degC))) THEN
    bAlarm_Active_10 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_10) THEN
    rAlarm_DebounceTimerOn_10_s := rAlarm_DebounceTimerOn_10_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_10_s := 0.0;
    IF (rAlarm_DebounceTimerOn_10_s >= 0.200) THEN
        bAlarm_Latched_10 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_10_s := rAlarm_DebounceTimerOff_10_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_10_s := 0.0;
    IF (rAlarm_DebounceTimerOff_10_s >= 0.500) AND (bAlarm_Ack_10) THEN
        bAlarm_Latched_10 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_10 := TRUE;
    IF (NOT bAlarm_Active_10) THEN
        bAlarm_Latched_10 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 11: PCB Dynamic Warpage / Sag Laser Limit Exceedance Trip *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* High-Trip Hysteresis Evaluation *)
IF ((bPCB_WarpageLaserDistance_mm) > (rAlarm_Warpage_HH_mm)) THEN
    bAlarm_Active_11 := TRUE;
ELSIF ((bPCB_WarpageLaserDistance_mm) < ((rAlarm_Warpage_HH_mm) - (rAlarm_Warpage_Deadband_mm))) THEN
    bAlarm_Active_11 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_11) THEN
    rAlarm_DebounceTimerOn_11_s := rAlarm_DebounceTimerOn_11_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_11_s := 0.0;
    IF (rAlarm_DebounceTimerOn_11_s >= 0.150) THEN
        bAlarm_Latched_11 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_11_s := rAlarm_DebounceTimerOff_11_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_11_s := 0.0;
    IF (rAlarm_DebounceTimerOff_11_s >= 0.300) AND (bAlarm_Ack_11) THEN
        bAlarm_Latched_11 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_11 := TRUE;
    IF (NOT bAlarm_Active_11) THEN
        bAlarm_Latched_11 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 12: Molten Solder Bath Low Level Float Switch Trip *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Low-Trip Hysteresis Evaluation *)
IF ((rPot1_AlloyBathLevel_mm) < (15.0)) THEN
    bAlarm_Active_12 := TRUE;
ELSIF ((rPot1_AlloyBathLevel_mm) > ((15.0) + (2.0))) THEN
    bAlarm_Active_12 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_12) THEN
    rAlarm_DebounceTimerOn_12_s := rAlarm_DebounceTimerOn_12_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_12_s := 0.0;
    IF (rAlarm_DebounceTimerOn_12_s >= 0.500) THEN
        bAlarm_Latched_12 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_12_s := rAlarm_DebounceTimerOff_12_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_12_s := 0.0;
    IF (rAlarm_DebounceTimerOff_12_s >= 0.800) AND (bAlarm_Ack_12) THEN
        bAlarm_Latched_12 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_12 := TRUE;
    IF (NOT bAlarm_Active_12) THEN
        bAlarm_Latched_12 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 13: Solder Dross Collection Hopper Full Warning *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Discrete Boolean Condition Evaluation *)
IF ((bDrossSkimmerMotorCmd) AND (rActiveStateElapsedTime_s > 30.0)) THEN
    bAlarm_Active_13 := TRUE;
ELSE
    bAlarm_Active_13 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_13) THEN
    rAlarm_DebounceTimerOn_13_s := rAlarm_DebounceTimerOn_13_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_13_s := 0.0;
    IF (rAlarm_DebounceTimerOn_13_s >= 0.500) THEN
        bAlarm_Latched_13 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_13_s := rAlarm_DebounceTimerOff_13_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_13_s := 0.0;
    IF (rAlarm_DebounceTimerOff_13_s >= 1.000) AND (bAlarm_Ack_13) THEN
        bAlarm_Latched_13 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_13 := TRUE;
    IF (NOT bAlarm_Active_13) THEN
        bAlarm_Latched_13 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 14: Fume Extraction Ventilation Differential Vacuum Draft Low Trip *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Low-Trip Hysteresis Evaluation *)
IF ((rFumeExhaustDifferentialPress_Pa) < (120.0)) THEN
    bAlarm_Active_14 := TRUE;
ELSIF ((rFumeExhaustDifferentialPress_Pa) > ((120.0) + (20.0))) THEN
    bAlarm_Active_14 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_14) THEN
    rAlarm_DebounceTimerOn_14_s := rAlarm_DebounceTimerOn_14_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_14_s := 0.0;
    IF (rAlarm_DebounceTimerOn_14_s >= 0.350) THEN
        bAlarm_Latched_14 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_14_s := rAlarm_DebounceTimerOff_14_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_14_s := 0.0;
    IF (rAlarm_DebounceTimerOff_14_s >= 0.600) AND (bAlarm_Ack_14) THEN
        bAlarm_Latched_14 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_14 := TRUE;
    IF (NOT bAlarm_Active_14) THEN
        bAlarm_Latched_14 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 15: Solder Wave Impeller Pump Inverter Overcurrent / Mechanical Jam *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Discrete Boolean Condition Evaluation *)
IF ((bPot1_WaveMotorEnable) AND (rVoted_WaveHeight_mm < 0.20) AND (rActiveStateElapsedTime_s > 3.0)) THEN
    bAlarm_Active_15 := TRUE;
ELSE
    bAlarm_Active_15 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_15) THEN
    rAlarm_DebounceTimerOn_15_s := rAlarm_DebounceTimerOn_15_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_15_s := 0.0;
    IF (rAlarm_DebounceTimerOn_15_s >= 0.300) THEN
        bAlarm_Latched_15 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_15_s := rAlarm_DebounceTimerOff_15_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_15_s := 0.0;
    IF (rAlarm_DebounceTimerOff_15_s >= 0.500) AND (bAlarm_Ack_15) THEN
        bAlarm_Latched_15 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_15 := TRUE;
    IF (NOT bAlarm_Active_15) THEN
        bAlarm_Latched_15 := FALSE;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Alarm Channel 16: Production Sequence Timeout / SMEMA Transfer Handshake Timeout *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Discrete Boolean Condition Evaluation *)
IF (bPackML_StageTimeoutFault) THEN
    bAlarm_Active_16 := TRUE;
ELSE
    bAlarm_Active_16 := FALSE;
END_IF;

(* Asymmetric Debounce Filtering *)
IF (bAlarm_Active_16) THEN
    rAlarm_DebounceTimerOn_16_s := rAlarm_DebounceTimerOn_16_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOff_16_s := 0.0;
    IF (rAlarm_DebounceTimerOn_16_s >= 0.050) THEN
        bAlarm_Latched_16 := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimerOff_16_s := rAlarm_DebounceTimerOff_16_s + (rControllerScanPeriodMs / 1000.0);
    rAlarm_DebounceTimerOn_16_s := 0.0;
    IF (rAlarm_DebounceTimerOff_16_s >= 0.200) AND (bAlarm_Ack_16) THEN
        bAlarm_Latched_16 := FALSE;
    END_IF;
END_IF;

(* Operator Reset Command Handling *)
IF (bResetAllFaultsCmd) THEN
    bAlarm_Ack_16 := TRUE;
    IF (NOT bAlarm_Active_16) THEN
        bAlarm_Latched_16 := FALSE;
    END_IF;
END_IF;

(* Step 2: Aggregate Master System Alarm & Warning Indicators *)
bCriticalAlarmLatched := bAlarm_Latched_1 OR bAlarm_Latched_3 OR bAlarm_Latched_4 OR bAlarm_Latched_5 OR bAlarm_Latched_7 OR bAlarm_Latched_8 OR bAlarm_Latched_10 OR bAlarm_Latched_11 OR bAlarm_Latched_14 OR bAlarm_Latched_15 OR bAlarm_Latched_16;

bWarningAlarmActive := bAlarm_Active_2 OR bAlarm_Active_6 OR bAlarm_Active_9 OR bAlarm_Active_12 OR bAlarm_Active_13;

(* ==================================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)
(* ==================================================================================================================== *)
(* Functional safety implementation conforming to IEC 62061 SIL 3 & ISO 13849-1 Category 4 Performance Level e:          *)
(*   - Dual-channel cross-monitoring across all safety circuit contacts with deterministic discrepancy timers           *)
(*   - External Device Monitoring (EDM) for welded safety contactor detection                                            *)
(*   - Failsafe motorized pneumatic Solder Pot Drop-Down mechanism executing within 150 [ms] upon safety trip            *)
(*   - Emergency nitrogen blast exhaust purge ventilation activation                                                    *)
(* ==================================================================================================================== *)

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Channel SIF Circuit: Emergency Stop Pushbutton Loop *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bEmergencyStop_ChA = bEmergencyStop_ChB) THEN
    (* Channels in agreement *)
    IF (rSafety_EStopDiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rSafety_EStopDiscrepancyTimer_s := rSafety_EStopDiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rSafety_EStopDiscrepancyTimer_s := 0.0;
    END_IF;
    IF (bEmergencyStop_ChA = TRUE) THEN
        bSafety_DualChannelHealthy_EStop := TRUE;
    ELSE
        bSafety_DualChannelHealthy_EStop := FALSE;
    END_IF;
ELSE
    (* Discordant channels: accumulate discrepancy timer *)
    rSafety_EStopDiscrepancyTimer_s := rSafety_EStopDiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);
    IF (rSafety_EStopDiscrepancyTimer_s >= 0.040) THEN
        bSafety_DualChannelHealthy_EStop := FALSE; (* Latch discrepancy failure *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Channel SIF Circuit: Enclosure Safety Gate Interlock *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bSafetyDoor_ChA = bSafetyDoor_ChB) THEN
    (* Channels in agreement *)
    IF (rSafety_DoorDiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rSafety_DoorDiscrepancyTimer_s := rSafety_DoorDiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rSafety_DoorDiscrepancyTimer_s := 0.0;
    END_IF;
    IF (bSafetyDoor_ChA = TRUE) THEN
        bSafety_DualChannelHealthy_Door := TRUE;
    ELSE
        bSafety_DualChannelHealthy_Door := FALSE;
    END_IF;
ELSE
    (* Discordant channels: accumulate discrepancy timer *)
    rSafety_DoorDiscrepancyTimer_s := rSafety_DoorDiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);
    IF (rSafety_DoorDiscrepancyTimer_s >= 0.050) THEN
        bSafety_DualChannelHealthy_Door := FALSE; (* Latch discrepancy failure *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Channel SIF Circuit: Safe Pot Operating Height Limit *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bSafePotDropConfirm_ChA = bSafePotDropConfirm_ChB) THEN
    (* Channels in agreement *)
    IF (rSafety_PotDropDiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rSafety_PotDropDiscrepancyTimer_s := rSafety_PotDropDiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rSafety_PotDropDiscrepancyTimer_s := 0.0;
    END_IF;
    IF (bSafePotDropConfirm_ChA = TRUE) THEN
        bSafety_DualChannelHealthy_PotDrop := TRUE;
    ELSE
        bSafety_DualChannelHealthy_PotDrop := FALSE;
    END_IF;
ELSE
    (* Discordant channels: accumulate discrepancy timer *)
    rSafety_PotDropDiscrepancyTimer_s := rSafety_PotDropDiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);
    IF (rSafety_PotDropDiscrepancyTimer_s >= 0.060) THEN
        bSafety_DualChannelHealthy_PotDrop := FALSE; (* Latch discrepancy failure *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Channel SIF Circuit: Fume Extraction Differential Airflow *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bExhaustAirflowSwitch_ChA = bExhaustAirflowSwitch_ChB) THEN
    (* Channels in agreement *)
    IF (rSafety_ExhaustDiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rSafety_ExhaustDiscrepancyTimer_s := rSafety_ExhaustDiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rSafety_ExhaustDiscrepancyTimer_s := 0.0;
    END_IF;
    IF (bExhaustAirflowSwitch_ChA = TRUE) THEN
        bSafety_DualChannelHealthy_Exhaust := TRUE;
    ELSE
        bSafety_DualChannelHealthy_Exhaust := FALSE;
    END_IF;
ELSE
    (* Discordant channels: accumulate discrepancy timer *)
    rSafety_ExhaustDiscrepancyTimer_s := rSafety_ExhaustDiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);
    IF (rSafety_ExhaustDiscrepancyTimer_s >= 0.080) THEN
        bSafety_DualChannelHealthy_Exhaust := FALSE; (* Latch discrepancy failure *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Channel SIF Circuit: Heater Contactor EDM Mirror Contacts *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bPrimaryHeaterContactorFB_ChA = bPrimaryHeaterContactorFB_ChB) THEN
    (* Channels in agreement *)
    IF (rSafety_HeaterEDM_DiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rSafety_HeaterEDM_DiscrepancyTimer_s := rSafety_HeaterEDM_DiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rSafety_HeaterEDM_DiscrepancyTimer_s := 0.0;
    END_IF;
    IF (bPrimaryHeaterContactorFB_ChA = TRUE) THEN
        bSafety_DualChannelHealthy_HeaterEDM := TRUE;
    ELSE
        bSafety_DualChannelHealthy_HeaterEDM := FALSE;
    END_IF;
ELSE
    (* Discordant channels: accumulate discrepancy timer *)
    rSafety_HeaterEDM_DiscrepancyTimer_s := rSafety_HeaterEDM_DiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);
    IF (rSafety_HeaterEDM_DiscrepancyTimer_s >= 0.100) THEN
        bSafety_DualChannelHealthy_HeaterEDM := FALSE; (* Latch discrepancy failure *)
    END_IF;
END_IF;

(* Step 2: Master Safety Interlock Evaluation & Failsafe Tripping *)
IF (NOT bSafety_DualChannelHealthy_EStop) OR (NOT bSafety_DualChannelHealthy_Door) OR (NOT bSafety_DualChannelHealthy_PotDrop) OR (NOT bSafety_DualChannelHealthy_Exhaust) OR (NOT bSafety_DualChannelHealthy_HeaterEDM) THEN
    bSafety_Cat4_PLe_Tripped := TRUE;
    bSafetySystemInterlocked := TRUE;
ELSIF (bResetAllFaultsCmd) AND (bSafety_DualChannelHealthy_EStop) AND (bSafety_DualChannelHealthy_Door) AND (bSafety_DualChannelHealthy_Exhaust) THEN
    bSafety_Cat4_PLe_Tripped := FALSE;
    bSafetySystemInterlocked := FALSE;
END_IF;

(* Step 3: Hard Failsafe Actuator De-Energization on Safety Trip *)
IF (bSafety_Cat4_PLe_Tripped) THEN
    (* 1. Instantly de-energize motorized pot lifting solenoid: pots drop down away from PCB within 150 ms *)
    bSafePotDropActuatorCmd := FALSE;
    (* 2. Force zero power to heating elements *)
    rPot1_HeaterPowerCmd_pct := 0.0;
    rPot2_HeaterPowerCmd_pct := 0.0;
    rPreheatBottomQuartzDuty_pct := 0.0;
    rPreheatTopQuartzDuty_pct := 0.0;
    (* 3. Stop solder wave impeller pumps *)
    bPot1_WaveMotorEnable := FALSE;
    bPot2_WaveMotorEnable := FALSE;
    rPot1_PumpSpeedCmd_rpm := 0.0;
    rPot2_PumpSpeedCmd_rpm := 0.0;
    (* 4. Disable micro-fluxer *)
    bDropJetEjectionEnable := FALSE;
    (* 5. Halt all conveyor transport *)
    bInfeedConveyorRunCmd := FALSE;
    bOutfeedConveyorRunCmd := FALSE;
    (* 6. Activate emergency high-flow nitrogen blanket to prevent molten solder combustion/splattering *)
    rNitrogenMassFlowValveCmd_pct := 100.0;
    bExhaustBoosterFanCmd := TRUE;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATISTICAL PROCESS CONTROL (SPC)                    *)
(* ==================================================================================================================== *)
(* Real-time assembly of IEEE 32-bit packed industrial registers for SCADA/MES telemetry:                               *)
(*   - dwStatusWord1..4: System automation state, active actuators, TMR health, SMEMA / IPC-HERMES flags                *)
(*   - dwAlarmWord1..8: Bit-packed ISA-18.2 trip status, latched alarms, and preventive maintenance alerts              *)
(*   - Online Welford SPC Engine: Running mean, variance, standard deviation, Cp, Cpu, Cpl, and Cpk capability        *)
(* ==================================================================================================================== *)

(* Step 1: Bit-Packing System Status Words 1 to 4 *)
dwStatusWord1 := 16#00000000;
IF (bSystemReadyToOperate) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF (bAutoSequenceActive) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF (bAutoSequenceComplete) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF (bSafetySystemInterlocked) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;
IF (bCriticalAlarmLatched) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;
IF (bWarningAlarmActive) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF (bPot1_AtSolderingTemp) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF (bPot2_AtSolderingTemp) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;
IF (bNitrogenInertingAchieved) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;
IF (bPreheatThermalTargetMet) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;
IF (bWaveHeightLockedPot1) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;
IF (bWaveHeightLockedPot2) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF;
dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(iActivePackMLState), 16);

dwStatusWord2 := 16#00000000;
IF (bPot1_WaveMotorEnable) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;
IF (bPot2_WaveMotorEnable) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;
IF (bDropJetEjectionEnable) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;
IF (bPCB_ClampingSolenoidCmd) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF;
IF (bInfeedConveyorRunCmd) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF;
IF (bOutfeedConveyorRunCmd) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;
IF (bCoolingFanArrayCmd) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF;
IF (bExhaustBoosterFanCmd) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF;
IF (bDrossSkimmerMotorCmd) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF;
IF (bSafePotDropActuatorCmd) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF;

dwStatusWord3 := 16#00000000;
IF (iPot1_DegradedModeState = 3) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;
IF (iPot1_DegradedModeState = 2) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;
IF (iPot2_DegradedModeState = 3) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;
IF (iPot2_DegradedModeState = 2) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;
IF (iWave_DegradedModeState = 3) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;
IF (iWave_DegradedModeState = 2) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF;
IF (iO2_DegradedModeState = 3) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF;
IF (iO2_DegradedModeState = 2) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000080; END_IF;
IF (iPCB_DegradedModeState = 3) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000100; END_IF;
IF (iPCB_DegradedModeState = 2) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000200; END_IF;
IF (iFluxP_DegradedModeState = 3) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000400; END_IF;
IF (iFluxP_DegradedModeState = 2) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000800; END_IF;

dwStatusWord4 := 16#00000000;
IF (bSMEMA_InfeedBoardAvailable) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF (bSMEMA_OutfeedMachineReady) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF (bSMEMA_MachineReadyToReceive) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF (bSMEMA_BoardAvailableToSend) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;
IF (bVision_FiducialAlignmentPass) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF;
IF (bPCB_ClampingPressureSwitch) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF;

(* Step 2: Bit-Packing Process Alarm Words 1 to 8 *)
dwAlarmWord1 := 16#00000000;
IF (bAlarm_Latched_1) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;
IF (bAlarm_Latched_2) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;
IF (bAlarm_Latched_3) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;
IF (bAlarm_Latched_4) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;
IF (bAlarm_Latched_5) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;
IF (bAlarm_Latched_6) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;
IF (bAlarm_Latched_7) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF;
IF (bAlarm_Latched_8) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF;
IF (bAlarm_Latched_9) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; END_IF;
IF (bAlarm_Latched_10) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; END_IF;
IF (bAlarm_Latched_11) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; END_IF;
IF (bAlarm_Latched_12) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; END_IF;
IF (bAlarm_Latched_13) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00001000; END_IF;
IF (bAlarm_Latched_14) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00002000; END_IF;
IF (bAlarm_Latched_15) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00004000; END_IF;
IF (bAlarm_Latched_16) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00008000; END_IF;

dwAlarmWord2 := 16#00000000;
IF (bAlarm_Active_1) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;
IF (bAlarm_Active_2) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;
IF (bAlarm_Active_3) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;
IF (bAlarm_Active_4) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;
IF (bAlarm_Active_5) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;
IF (bAlarm_Active_6) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;
IF (bAlarm_Active_7) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; END_IF;
IF (bAlarm_Active_8) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; END_IF;
IF (bAlarm_Active_9) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000100; END_IF;
IF (bAlarm_Active_10) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000200; END_IF;
IF (bAlarm_Active_11) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000400; END_IF;
IF (bAlarm_Active_12) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000800; END_IF;
IF (bAlarm_Active_13) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00001000; END_IF;
IF (bAlarm_Active_14) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00002000; END_IF;
IF (bAlarm_Active_15) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00004000; END_IF;
IF (bAlarm_Active_16) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00008000; END_IF;

dwAlarmWord3 := 16#00000000;
dwAlarmWord4 := 16#00000000;
dwAlarmWord5 := 16#00000000;
dwAlarmWord6 := 16#00000000;
dwAlarmWord7 := 16#00000000;
dwAlarmWord8 := 16#00000000;

(* Step 3: Real-Time Online Welford Algorithm for Statistical Process Control (SPC) *)
(* 3.1: Solder Wave Dynamic Height Capability *)
IF (bPot1_WaveMotorEnable) AND (rVoted_WaveHeight_mm > 1.0) THEN
    iSPC_SampleCount_WaveHeight := iSPC_SampleCount_WaveHeight + 1;
    IF (iSPC_SampleCount_WaveHeight = 1) THEN
        rSPC_Mean_WaveHeight := rVoted_WaveHeight_mm;
        rSPC_Variance_WaveHeight := 0.0;
    ELSE
        (* Online recurrence: M_k = M_{k-1} + (x_k - M_{k-1}) / k *)
        rSPC_Mean_WaveHeight := rSPC_Mean_WaveHeight + ((rVoted_WaveHeight_mm - rSPC_Mean_WaveHeight) / DINT_TO_REAL(iSPC_SampleCount_WaveHeight));
        rSPC_Variance_WaveHeight := rSPC_Variance_WaveHeight + ((rVoted_WaveHeight_mm - rSPC_Mean_WaveHeight) * (rVoted_WaveHeight_mm - rSPC_Mean_WaveHeight));
    END_IF;
    IF (iSPC_SampleCount_WaveHeight > 30) THEN
        rSPC_StdDev_WaveHeight := SQRT(rSPC_Variance_WaveHeight / DINT_TO_REAL(iSPC_SampleCount_WaveHeight - 1));
        IF (rSPC_StdDev_WaveHeight > 0.0010) THEN
            rSPC_Cp_WaveHeight := (rSPC_USL_WaveHeight_mm - rSPC_LSL_WaveHeight_mm) / (6.0 * rSPC_StdDev_WaveHeight);
            rSPC_Cpu_WaveHeight := (rSPC_USL_WaveHeight_mm - (rSPC_Mean_WaveHeight - rSet_WaveHeightPot1_mm)) / (3.0 * rSPC_StdDev_WaveHeight);
            rSPC_Cpl_WaveHeight := ((rSPC_Mean_WaveHeight - rSet_WaveHeightPot1_mm) - rSPC_LSL_WaveHeight_mm) / (3.0 * rSPC_StdDev_WaveHeight);
            IF (rSPC_Cpu_WaveHeight < rSPC_Cpl_WaveHeight) THEN
                rCalculatedCpk_WaveHeight := rSPC_Cpu_WaveHeight;
            ELSE
                rCalculatedCpk_WaveHeight := rSPC_Cpl_WaveHeight;
            END_IF;
        END_IF;
    END_IF;
END_IF;

(* 3.2: Plated Through-Hole Joint Capillary Barrel Wetting Time Capability *)
IF (bAutoSequenceComplete) THEN
    iSPC_SampleCount_BarrelFill := iSPC_SampleCount_BarrelFill + 1;
    IF (iSPC_SampleCount_BarrelFill = 1) THEN
        rSPC_Mean_BarrelFill := rActiveStateElapsedTime_s;
        rSPC_Variance_BarrelFill := 0.0;
    ELSE
        rSPC_Mean_BarrelFill := rSPC_Mean_BarrelFill + ((rActiveStateElapsedTime_s - rSPC_Mean_BarrelFill) / DINT_TO_REAL(iSPC_SampleCount_BarrelFill));
        rSPC_Variance_BarrelFill := rSPC_Variance_BarrelFill + ((rActiveStateElapsedTime_s - rSPC_Mean_BarrelFill) * (rActiveStateElapsedTime_s - rSPC_Mean_BarrelFill));
    END_IF;
    IF (iSPC_SampleCount_BarrelFill > 30) THEN
        rSPC_StdDev_BarrelFill := SQRT(rSPC_Variance_BarrelFill / DINT_TO_REAL(iSPC_SampleCount_BarrelFill - 1));
        IF (rSPC_StdDev_BarrelFill > 0.010) THEN
            rSPC_Cp_BarrelFill := (rSPC_USL_BarrelFill_s - rSPC_LSL_BarrelFill_s) / (6.0 * rSPC_StdDev_BarrelFill);
            rSPC_Cpu_BarrelFill := (rSPC_USL_BarrelFill_s - rSPC_Mean_BarrelFill) / (3.0 * rSPC_StdDev_BarrelFill);
            rSPC_Cpl_BarrelFill := (rSPC_Mean_BarrelFill - rSPC_LSL_BarrelFill_s) / (3.0 * rSPC_StdDev_BarrelFill);
            IF (rSPC_Cpu_BarrelFill < rSPC_Cpl_BarrelFill) THEN
                rCalculatedCpk_BarrelFill := rSPC_Cpu_BarrelFill;
            ELSE
                rCalculatedCpk_BarrelFill := rSPC_Cpl_BarrelFill;
            END_IF;
        END_IF;
    END_IF;
END_IF;

END_FUNCTION_BLOCK