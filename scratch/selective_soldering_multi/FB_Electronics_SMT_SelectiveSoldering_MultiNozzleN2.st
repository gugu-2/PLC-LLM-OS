FUNCTION_BLOCK FB_Electronics_SMT_SelectiveSoldering_MultiNozzleN2
(*
 ====================================================================================================================
 LUMINA ADVANCED INDUSTRIAL CYBER-PHYSICAL AUTOMATION ENGINE - ELECTRONICS PACKAGING SUITE
 IN-LINE MULTI-NOZZLE MINI-WAVE SELECTIVE SOLDERING MACHINE CONTROL ARCHITECTURE
 DUAL-POT ELECTROMAGNETIC PUMP SOLDER WAVE DYNAMICS (SAC305 & SN100C ALLOY INTEGRATION)
 HIGH-PURITY HEATED NITROGEN INERTING TUNNEL & SHROUD (RESIDUAL OXYGEN O2 < 20.0 [ppm])
 MULTI-AXIS SERVO GANTRY MICRO-FLUXING DROP-JET DISPENSER (30..150 [um] DROPLET DIAMETER)
 BOTTOM-SIDE IR PCB PRE-HEATING CLOSED-LOOP THERMAL BALANCING WITH NON-CONTACT PYROMETRY
 DYNAMIC SOLDER WAVE HEIGHT DUAL-POT LASER TRIANGULATION METROLOGY (+/- 0.02 [mm] RESOLUTION)
 FUNCTIONAL SAFETY: ISO 13849-1 CATEGORY 4 PERFORMANCE LEVEL e / IEC 62061 SIL 3 INTERLOCKS
 ====================================================================================================================
 INDUSTRY DOMAIN: Electronics & SMT Packaging (High-Reliability Automotive, Aerospace & Mission-Critical Class 3)
 SYSTEM IDENTIFIER: SMT-TH-SELECTIVE-SOLD-MULTI-NOZZLE-N2-CELL-01
 DETERMINISTIC CONTROLLER TASK SCAN CYCLE (Ts): 2.500 [ms] (400.0 [Hz] Deterministic Real-Time Loop)
 DESIGN AUTHORITY: Principal Automation Fellow & Cyber-Physical Systems Chair (V7 Max-Persona Protocol)
 ====================================================================================================================
 CYBER-PHYSICAL PROCESS PHENOMENOLOGY & MECHANICAL COUPLING:
 1. Dual Independent Solder Pots & High-Frequency Electromagnetic Induction Pumps:
    - Pot 1: Primary Lead-Free SAC305 Alloy (96.5% Sn, 3.0% Ag, 0.5% Cu; Solidus 217.0 [deg C], Liquidus 220.0 [deg C]).
      Equipped with Multi-Nozzle Array (6.0 [mm], 8.0 [mm], and 12.0 [mm] outer diameter wettable chrome-alloy nozzles).
      Integrated 3.60 [kW] multi-zone immersion heating elements and precision electromagnetic pulse induction pump
      providing pulse-free laminar solder dome upflow without mechanical seal friction or impeller erosion.
    - Pot 2: Fine-Pitch Lead-Free SN100C Alloy (Sn-0.7Cu-0.05Ni+Ge; Solidus/Liquidus 227.0 [deg C] eutectic).
      Equipped with Micro-Nozzle Array (2.5 [mm], 3.5 [mm], and 4.5 [mm] nozzles) for high-density 0.50 [mm] pitch
      connectors, backplane headers, and shielded ground tabs with minimal thermal bridging risk.
 2. Dynamic Solder Wave Height Laser Triangulation Metrology:
    - Dual high-frequency blue laser optical displacement sensors (wavelength 405 [nm], 2.0 [kHz] sampling rate)
      monitoring vertical solder dome crest height above nozzle lip with +/- 0.02 [mm] repeatability.
    - Dynamic feedback to electromagnetic pump pulse-width / frequency generator eliminates wave height sag
      caused by bath level drawdown, alloy dross accumulation, or nozzle thermal expansion.
 3. High-Purity Heated Nitrogen Inerting Tunnel & Micro-Porous Shroud:
    - Continuous inert gas shroud enveloping molten solder wave with heated nitrogen (280.0..300.0 [deg C]) at
      controlled flow rates (30.0..90.0 [l/min]) to suppress stannous/stannic oxide formation.
    - Dual redundant zirconia solid electrolyte ceramic oxygen analyzers continuously verify residual O2 < 20.0 [ppm].
    - Lowers interfacial surface tension from 0.550 [N/m] to 0.460 [N/m], accelerating capillary barrel fill kinetics.
 4. Multi-Axis Servo Gantry Micro-Fluxing Drop-Jet Dispenser:
    - High-speed Cartesian X-Y-Z gantry positioning drop-on-demand piezoelectric micro-dispenser.
    - Generates 30 to 150 [um] calibrated micro-droplets at up to 400.0 [Hz] ejection frequency directly onto
      through-hole barrel pads without overspray, atomized misting, or ionic contamination on adjacent SMD components.
 5. Bottom-Side Closed-Loop Quartz Infrared PCB Pre-Heating:
    - Multi-zone medium-wave quartz IR lamp array (14 lamps, 14.0 [kW] total) providing zoned bottom heating.
    - Closed-loop thermal balancing using high-speed optical infrared pyrometer triad monitoring top-side barrel pad
      temperature, ensuring uniform preheat soak ramp (1.5..2.5 [deg C/s]) to target 110.0..125.0 [deg C].
 6. Automated Surface Dross De-Oxidation Skimmer & Solder Replenishment Wire Feed:
    - Servo-driven mechanical dross skimmer arm executes periodic automated sweeps across bath surface into
      isolated dross collection bin, preventing nozzle contamination.
    - Motorized wire feeder adds solid alloy wire based on continuous laser bath level tracking.
 7. Functional Safety & Failsafe Pot Drop Protection:
    - Dual-channel Cat 4 PL e interlocks monitor E-Stop buttons, safety light curtains, enclosure door interlocks,
      exhaust ventilation differential pressure, and nitrogen overpressure relief.
    - Failsafe pneumatic/gravity motorized solder pot drop-down mechanism retracts molten pots > 60.0 [mm] within 150 [ms]
      upon safety trip to prevent PCB burning and catastrophic fire hazard.
 ====================================================================================================================
 *)

VAR_INPUT
    (* ================================================================================================================ *)
    (* SECTION 1: MASTER SUPERVISORY & MES AUTOMATION CONTROL COMMANDS                                                  *)
    (* ================================================================================================================ *)
    bMasterSystemEnable : BOOL; (* Master automation station enable and power bus permissive [boolean] *)
    bStartAutoSequenceCmd : BOOL; (* Supervisory MES / Operator push command to initiate automated cycle [boolean] *)
    bPauseAutoSequenceCmd : BOOL; (* Supervisory pause command to temporarily hold gantry and conveyor motion [boolean] *)
    bResumeAutoSequenceCmd : BOOL; (* Resume sequence execution from paused hold state [boolean] *)
    bAbortAutoSequenceCmd : BOOL; (* Immediate controlled abort of sequence and safe gantry retract [boolean] *)
    bResetAllFaultsCmd : BOOL; (* Master alarm acknowledge and fault latch reset command [boolean] *)
    bManualServiceModeEnable : BOOL; (* Permissive command for manual maintenance jog and calibration [boolean] *)
    bDrossSkimmerManualTrigger : BOOL; (* Manual trigger command for automated dross scraping sweep [boolean] *)
    bFluxPurgeRoutineTrigger : BOOL; (* Trigger automated drop-jet flux dispenser purge and cleaning sequence [boolean] *)
    bSolderWireFeedManualPot1 : BOOL; (* Manual jog feed command for Pot 1 solder replenishment wire [boolean] *)
    bSolderWireFeedManualPot2 : BOOL; (* Manual jog feed command for Pot 2 solder replenishment wire [boolean] *)
    bNitrogenPurgeHighFlowCmd : BOOL; (* Operator command for high-velocity nitrogen tunnel purge blanket [boolean] *)
    bBypassPreheatWaitSafety : BOOL; (* Maintenance override command for PCB preheat thermal soak dwell [boolean] *)
    bSMEMA_InfeedBoardAvailable : BOOL; (* Upstream conveyor SMEMA / IPC-HERMES-9852 board available signal [boolean] *)
    bSMEMA_OutfeedMachineReady : BOOL; (* Downstream AOI inspection SMEMA / IPC-HERMES-9852 ready to accept signal [boolean] *)
    rControllerScanPeriodMs : REAL := 2.500; (* Deterministic controller task scan cycle period [ms] *)

    (* ================================================================================================================ *)
    (* SECTION 2: RECIPE PARAMETERS & TARGET PROCESS SETPOINTS                                                         *)
    (* ================================================================================================================ *)
    rSet_Pot1_Temperature_degC : REAL := 285.0; (* Pot 1 SAC305 target molten alloy temperature setpoint [deg C] *)
    rSet_Pot2_Temperature_degC : REAL := 275.0; (* Pot 2 SN100C target molten alloy temperature setpoint [deg C] *)
    rSet_WaveHeightPot1_mm : REAL := 3.50; (* Pot 1 solder wave dome target height above nozzle lip [mm] *)
    rSet_WaveHeightPot2_mm : REAL := 2.80; (* Pot 2 solder wave dome target height above nozzle lip [mm] *)
    rSet_NitrogenFlowRate_lpm : REAL := 45.0; (* Nitrogen shroud target mass flow rate [l/min] *)
    rSet_NitrogenShroudTemp_degC : REAL := 290.0; (* Pre-heated nitrogen shroud gas target temperature [deg C] *)
    rSet_PreheatBottomTargetTemp_degC : REAL := 135.0; (* Bottom quartz IR radiant heater target temperature [deg C] *)
    rSet_PreheatTopTargetTemp_degC : REAL := 115.0; (* Top-side PCB through-hole pad target soak temperature [deg C] *)
    rSet_FluxDispensePressure_bar : REAL := 1.85; (* Micro-fluxer fluid delivery manifold pressure setpoint [bar] *)
    rSet_FluxDropletFrequency_Hz : REAL := 250.0; (* Piezo drop-jet micro-droplet ejection frequency [Hz] *)
    rSet_FluxVolumePerDot_nL : REAL := 8.50; (* Calibrated flux volume per dispensed micro-dot [nL] *)
    rSet_SolderingContactTime_s : REAL := 2.20; (* Point-to-point solder wave dwell / contact time [s] *)
    rSet_DragSolderingSpeed_mmpers : REAL := 6.50; (* Continuous drag soldering linear traverse velocity [mm/s] *)
    rSet_PeelOffAngle_deg : REAL := 6.00; (* Coordinated gantry peel-off snap departure angle [deg] *)
    rSet_BoardThickness_mm : REAL := 1.60; (* Nominal PCB substrate thickness [mm] *)
    rSet_CopperLayerCount : REAL := 8.0; (* Total internal copper layer count of active PCB recipe [count] *)

    (* ================================================================================================================ *)
    (* SECTION 3: 2oo3 REDUNDANT SENSOR TRIAD INPUTS (7 CRITICAL TRIADS = 21 ANALOG SIGNALS)                          *)
    (* ================================================================================================================ *)
    (* Triad 1: Solder Pot 1 SAC305 Molten Bath Temperature Thermocouples [deg C] *)
    rTMR_Pot1_Temp_ChA : REAL; (* Pot 1 temperature sensor channel A [deg C] *)
    rTMR_Pot1_Temp_ChB : REAL; (* Pot 1 temperature sensor channel B [deg C] *)
    rTMR_Pot1_Temp_ChC : REAL; (* Pot 1 temperature sensor channel C [deg C] *)
    bTMR_Pot1_Temp_Valid_ChA : BOOL := TRUE; (* Pot 1 temperature channel A electrical health validity [boolean] *)
    bTMR_Pot1_Temp_Valid_ChB : BOOL := TRUE; (* Pot 1 temperature channel B electrical health validity [boolean] *)
    bTMR_Pot1_Temp_Valid_ChC : BOOL := TRUE; (* Pot 1 temperature channel C electrical health validity [boolean] *)

    (* Triad 2: Solder Pot 2 SN100C Molten Bath Temperature Thermocouples [deg C] *)
    rTMR_Pot2_Temp_ChA : REAL; (* Pot 2 temperature sensor channel A [deg C] *)
    rTMR_Pot2_Temp_ChB : REAL; (* Pot 2 temperature sensor channel B [deg C] *)
    rTMR_Pot2_Temp_ChC : REAL; (* Pot 2 temperature sensor channel C [deg C] *)
    bTMR_Pot2_Temp_Valid_ChA : BOOL := TRUE; (* Pot 2 temperature channel A electrical health validity [boolean] *)
    bTMR_Pot2_Temp_Valid_ChB : BOOL := TRUE; (* Pot 2 temperature channel B electrical health validity [boolean] *)
    bTMR_Pot2_Temp_Valid_ChC : BOOL := TRUE; (* Pot 2 temperature channel C electrical health validity [boolean] *)

    (* Triad 3: Pot 1 Solder Wave Dynamic Height Laser Triangulation Sensors [mm] *)
    rTMR_Wave1_Height_ChA : REAL; (* Pot 1 solder wave laser triangulator channel A [mm] *)
    rTMR_Wave1_Height_ChB : REAL; (* Pot 1 solder wave laser triangulator channel B [mm] *)
    rTMR_Wave1_Height_ChC : REAL; (* Pot 1 solder wave laser triangulator channel C [mm] *)
    bTMR_Wave1_Height_Valid_ChA : BOOL := TRUE; (* Pot 1 wave laser channel A validity [boolean] *)
    bTMR_Wave1_Height_Valid_ChB : BOOL := TRUE; (* Pot 1 wave laser channel B validity [boolean] *)
    bTMR_Wave1_Height_Valid_ChC : BOOL := TRUE; (* Pot 1 wave laser channel C validity [boolean] *)

    (* Triad 4: Pot 2 Solder Wave Dynamic Height Laser Triangulation Sensors [mm] *)
    rTMR_Wave2_Height_ChA : REAL; (* Pot 2 solder wave laser triangulator channel A [mm] *)
    rTMR_Wave2_Height_ChB : REAL; (* Pot 2 solder wave laser triangulator channel B [mm] *)
    rTMR_Wave2_Height_ChC : REAL; (* Pot 2 solder wave laser triangulator channel C [mm] *)
    bTMR_Wave2_Height_Valid_ChA : BOOL := TRUE; (* Pot 2 wave laser channel A validity [boolean] *)
    bTMR_Wave2_Height_Valid_ChB : BOOL := TRUE; (* Pot 2 wave laser channel B validity [boolean] *)
    bTMR_Wave2_Height_Valid_ChC : BOOL := TRUE; (* Pot 2 wave laser channel C validity [boolean] *)

    (* Triad 5: High-Purity Nitrogen Inerting Tunnel Zirconia Residual Oxygen Sensors [ppm] *)
    rTMR_N2_Oxygen_ChA : REAL; (* Nitrogen tunnel trace O2 analyzer channel A [ppm] *)
    rTMR_N2_Oxygen_ChB : REAL; (* Nitrogen tunnel trace O2 analyzer channel B [ppm] *)
    rTMR_N2_Oxygen_ChC : REAL; (* Nitrogen tunnel trace O2 analyzer channel C [ppm] *)
    bTMR_N2_Oxygen_Valid_ChA : BOOL := TRUE; (* Nitrogen O2 analyzer channel A validity [boolean] *)
    bTMR_N2_Oxygen_Valid_ChB : BOOL := TRUE; (* Nitrogen O2 analyzer channel B validity [boolean] *)
    bTMR_N2_Oxygen_Valid_ChC : BOOL := TRUE; (* Nitrogen O2 analyzer channel C validity [boolean] *)

    (* Triad 6: Bottom-Side IR PCB Pre-Heating Closed-Loop Pyrometers [deg C] *)
    rTMR_Preheat_Temp_ChA : REAL; (* Pre-heat infrared pyrometer channel A [deg C] *)
    rTMR_Preheat_Temp_ChB : REAL; (* Pre-heat infrared pyrometer channel B [deg C] *)
    rTMR_Preheat_Temp_ChC : REAL; (* Pre-heat infrared pyrometer channel C [deg C] *)
    bTMR_Preheat_Temp_Valid_ChA : BOOL := TRUE; (* Pre-heat pyrometer channel A validity [boolean] *)
    bTMR_Preheat_Temp_Valid_ChB : BOOL := TRUE; (* Pre-heat pyrometer channel B validity [boolean] *)
    bTMR_Preheat_Temp_Valid_ChC : BOOL := TRUE; (* Pre-heat pyrometer channel C validity [boolean] *)

    (* Triad 7: Micro-Fluxing Fluid Manifold Pressure Transducers [bar] *)
    rTMR_Flux_Pressure_ChA : REAL; (* Micro-fluxer fluid line pressure transducer channel A [bar] *)
    rTMR_Flux_Pressure_ChB : REAL; (* Micro-fluxer fluid line pressure transducer channel B [bar] *)
    rTMR_Flux_Pressure_ChC : REAL; (* Micro-fluxer fluid line pressure transducer channel C [bar] *)
    bTMR_Flux_Pressure_Valid_ChA : BOOL := TRUE; (* Flux pressure transducer channel A validity [boolean] *)
    bTMR_Flux_Pressure_Valid_ChB : BOOL := TRUE; (* Flux pressure transducer channel B validity [boolean] *)
    bTMR_Flux_Pressure_Valid_ChC : BOOL := TRUE; (* Flux pressure transducer channel C validity [boolean] *)

    (* ================================================================================================================ *)
    (* SECTION 4: ISO 13849-1 CATEGORY 4 PL e SAFETY DUAL-CHANNEL HARDWARE INPUTS                                       *)
    (* ================================================================================================================ *)
    bEmergencyStop_ChA : BOOL; (* Emergency stop dual-channel push-button circuit contact A [boolean] *)
    bEmergencyStop_ChB : BOOL; (* Emergency stop dual-channel push-button circuit contact B [boolean] *)
    bSafetyFrontDoor_ChA : BOOL; (* Front maintenance enclosure door safety switch contact A [boolean] *)
    bSafetyFrontDoor_ChB : BOOL; (* Front maintenance enclosure door safety switch contact B [boolean] *)
    bSafetyRearDoor_ChA : BOOL; (* Rear service access door safety switch contact A [boolean] *)
    bSafetyRearDoor_ChB : BOOL; (* Rear service access door safety switch contact B [boolean] *)
    bNitrogenTunnelOverpressure_ChA : BOOL; (* Nitrogen tunnel burst disc / overpressure switch contact A [boolean] *)
    bNitrogenTunnelOverpressure_ChB : BOOL; (* Nitrogen tunnel burst disc / overpressure switch contact B [boolean] *)
    bExhaustVentilationAirflow_ChA : BOOL; (* Fume exhaust duct differential airflow switch contact A [boolean] *)
    bExhaustVentilationAirflow_ChB : BOOL; (* Fume exhaust duct differential airflow switch contact B [boolean] *)
    bSafePotDropConfirm_ChA : BOOL; (* Failsafe solder pot drop mechanism retracted limit switch contact A [boolean] *)
    bSafePotDropConfirm_ChB : BOOL; (* Failsafe solder pot drop mechanism retracted limit switch contact B [boolean] *)
    bServoDriveSTO_Feedback_ChA : BOOL; (* Multi-axis servo gantry Safe Torque Off (STO) feedback contact A [boolean] *)
    bServoDriveSTO_Feedback_ChB : BOOL; (* Multi-axis servo gantry Safe Torque Off (STO) feedback contact B [boolean] *)
    bImmersionHeaterContactorEDM_ChA : BOOL; (* Solder bath heater safety contactor EDM mirror contact A [boolean] *)
    bImmersionHeaterContactorEDM_ChB : BOOL; (* Solder bath heater safety contactor EDM mirror contact B [boolean] *)

    (* ================================================================================================================ *)
    (* SECTION 5: DISCRETE ACTUATOR AUXILIARY FEEDBACK & INTERLOCK SIGNALS                                             *)
    (* ================================================================================================================ *)
    bPCB_InfeedConveyorPE1_Detect : BOOL; (* Optical photo-eye 1 at infeed conveyor entrance [boolean] *)
    bPCB_InfeedConveyorPE2_Stop : BOOL; (* Optical photo-eye 2 at selective soldering active nest stop position [boolean] *)
    bPCB_OutfeedConveyorPE3_Exit : BOOL; (* Optical photo-eye 3 at outfeed tunnel transfer position [boolean] *)
    bPCB_ClampedPositionSwitch : BOOL; (* Pneumatic edge clamp cylinder fully engaged confirmation switch [boolean] *)
    bPCB_UnclampedPositionSwitch : BOOL; (* Pneumatic edge clamp cylinder fully retracted confirmation switch [boolean] *)
    bFiducialVisionAlignedOk : BOOL; (* Upstream machine vision fiducial offset correction valid signal [boolean] *)
    rFiducialOffsetX_mm : REAL; (* Vision measured PCB alignment X-axis offset [mm] *)
    rFiducialOffsetY_mm : REAL; (* Vision measured PCB alignment Y-axis offset [mm] *)
    rFiducialOffsetTheta_deg : REAL; (* Vision measured PCB alignment rotational angular offset [deg] *)
    bPot1_BathLevelLaserLow : BOOL; (* Solder Pot 1 alloy bath level minimum warning switch [boolean] *)
    bPot2_BathLevelLaserLow : BOOL; (* Solder Pot 2 alloy bath level minimum warning switch [boolean] *)
    bDrossSkimmerHomeSwitch : BOOL; (* Automated dross skimmer arm parked at home position limit [boolean] *)
    bDrossSkimmerEndSwitch : BOOL; (* Automated dross skimmer arm full stroke end limit switch [boolean] *)
    bDropJetDropletDetectedPulse : BOOL; (* Optical drop sensor verification pulse per ejected droplet [boolean] *)
    rGantryActualPosX_mm : REAL; (* Multi-axis Cartesian gantry actual X position feedback [mm] *)
    rGantryActualPosY_mm : REAL; (* Multi-axis Cartesian gantry actual Y position feedback [mm] *)
    rGantryActualPosZ_mm : REAL; (* Multi-axis Cartesian gantry actual Z position feedback [mm] *)
    rGantryActualPosTilt_deg : REAL; (* Robotic wrist actual peel-off tilt orientation angle feedback [deg] *)
END_VAR

VAR_OUTPUT
    (* ================================================================================================================ *)
    (* SECTION 1: MASTER AUTOMATION STATUS & SMEMA HANDSHAKE SIGNALS                                                    *)
    (* ================================================================================================================ *)
    bSystemReadyToOperate : BOOL; (* Station fully primed, temperatures nominal, and ready for production [boolean] *)
    bAutoSequenceActive : BOOL; (* Automated selective soldering cycle currently executing [boolean] *)
    bAutoSequenceComplete : BOOL; (* Current PCB soldering cycle completed successfully [boolean] *)
    bAutoSequencePaused : BOOL; (* Station in pause / hold condition awaiting resume command [boolean] *)
    bSafetySystemInterlocked : BOOL; (* Safety circuit tripped or EDM discrepancy latched [boolean] *)
    bCriticalAlarmLatched : BOOL; (* Unacknowledged ISA-18.2 Priority 1 emergency trip alarm active [boolean] *)
    bWarningAlarmActive : BOOL; (* ISA-18.2 Priority 2 or 3 process warning alarm active [boolean] *)
    bSMEMA_InfeedMachineReady : BOOL; (* SMEMA / HERMES ready to receive PCB from upstream machine signal [boolean] *)
    bSMEMA_OutfeedBoardAvailable : BOOL; (* SMEMA / HERMES board available for downstream AOI transfer signal [boolean] *)
    iActivePackMLState : INT; (* Current active OMAC PackML state index (0..16) [state] *)
    sActivePackMLStateName : STRING(32); (* Current active OMAC PackML state textual descriptor [string] *)
    rActiveStateElapsedTime_s : REAL; (* Monotonic dwell elapsed timer in active PackML state [s] *)
    udiTotalBoardsProcessedCount : UDINT; (* Cumulative total good boards processed across production run [boards] *)
    udiTotalBoardsRejectedCount : UDINT; (* Cumulative total boards flagged out-of-spec or aborted [boards] *)
    rCycleTimeLastBoard_s : REAL; (* Measured dry cycle time of last completed PCB panel [s] *)

    (* ================================================================================================================ *)
    (* SECTION 2: PROCESS ACTUATION COMMANDS & CLOSED-LOOP CONTROL OUTPUTS                                             *)
    (* ================================================================================================================ *)
    rPot1_PumpSpeedCmd_rpm : REAL; (* Pot 1 electromagnetic induction pump drive target frequency/speed [rpm] *)
    rPot2_PumpSpeedCmd_rpm : REAL; (* Pot 2 electromagnetic induction pump drive target frequency/speed [rpm] *)
    rPot1_HeaterPowerCmd_pct : REAL; (* Pot 1 primary immersion heating elements PWM duty command [%] *)
    rPot2_HeaterPowerCmd_pct : REAL; (* Pot 2 secondary immersion heating elements PWM duty command [%] *)
    rNitrogenMassFlowValveCmd_pct : REAL; (* Proportional mass flow controller valve opening target [%] *)
    rNitrogenShroudHeaterCmd_pct : REAL; (* Nitrogen gas pre-heater element PWM duty command [%] *)
    rPreheatBottomQuartzDuty_pct : REAL; (* Bottom-side medium-wave quartz IR lamp array power duty [%] *)
    rPreheatTopQuartzDuty_pct : REAL; (* Top-side short-wave quartz IR radiant lamp array power duty [%] *)
    rDropJetPiezoVoltageCmd_V : REAL; (* Piezo drop-jet micro-dispenser actuator pulse peak voltage [V] *)
    rDropJetFrequencyCmd_Hz : REAL; (* Piezo drop-jet micro-dispenser active droplet firing frequency [Hz] *)
    bDropJetEjectionEnable : BOOL; (* High-speed enable trigger for drop-on-demand flux jetting [boolean] *)
    bPot1_WaveMotorEnable : BOOL; (* Solder Pot 1 electromagnetic wave pump contactor enable [boolean] *)
    bPot2_WaveMotorEnable : BOOL; (* Solder Pot 2 electromagnetic wave pump contactor enable [boolean] *)
    bPCB_ClampingSolenoidCmd : BOOL; (* Pneumatic edge clamp cylinder solenoid energize command [boolean] *)
    bInfeedConveyorRunCmd : BOOL; (* Variable speed infeed conveyor motor drive run command [boolean] *)
    bOutfeedConveyorRunCmd : BOOL; (* Variable speed outfeed conveyor motor drive run command [boolean] *)
    bCoolingFanArrayCmd : BOOL; (* Post-soldering high-velocity convective cooling blower fan command [boolean] *)
    bExhaustBoosterFanCmd : BOOL; (* Fume extraction exhaust booster ventilation fan run command [boolean] *)
    bDrossSkimmerMotorCmd : BOOL; (* Automated dross scraper servo arm sweep drive command [boolean] *)
    bSolderWireFeedMotorPot1 : BOOL; (* Solder wire feeder drive motor for Pot 1 SAC305 replenish [boolean] *)
    bSolderWireFeedMotorPot2 : BOOL; (* Solder wire feeder drive motor for Pot 2 SN100C replenish [boolean] *)
    bSafePotDropActuatorCmd : BOOL; (* Failsafe solder pot drop pneumatic solenoid de-energize / release [boolean] *)

    (* ================================================================================================================ *)
    (* SECTION 3: 2oo3 VOTED PROCESS VALUES & RESIDUAL OBSERVATION TELEMETRY                                            *)
    (* ================================================================================================================ *)
    rVoted_Pot1_Temperature_degC : REAL; (* 2oo3 TMR arbitrated Molten SAC305 bath bulk temperature [deg C] *)
    rVoted_Pot2_Temperature_degC : REAL; (* 2oo3 TMR arbitrated Molten SN100C bath bulk temperature [deg C] *)
    rVoted_Wave1_Height_mm : REAL; (* 2oo3 TMR arbitrated Pot 1 dynamic solder wave dome height [mm] *)
    rVoted_Wave2_Height_mm : REAL; (* 2oo3 TMR arbitrated Pot 2 dynamic solder wave dome height [mm] *)
    rVoted_N2_Oxygen_ppm : REAL; (* 2oo3 TMR arbitrated residual oxygen concentration in nitrogen shroud [ppm] *)
    rVoted_Preheat_Temp_degC : REAL; (* 2oo3 TMR arbitrated PCB top-side joint preheat temperature [deg C] *)
    rVoted_Flux_Pressure_bar : REAL; (* 2oo3 TMR arbitrated micro-fluxer fluid line pressure [bar] *)
    bPot1_AtSolderingTemp : BOOL; (* Pot 1 temperature within +/- 2.5 deg C of recipe setpoint [boolean] *)
    bPot2_AtSolderingTemp : BOOL; (* Pot 2 temperature within +/- 2.5 deg C of recipe setpoint [boolean] *)
    bWaveHeightLockedPot1 : BOOL; (* Pot 1 solder wave height locked within +/- 0.05 mm tolerance [boolean] *)
    bWaveHeightLockedPot2 : BOOL; (* Pot 2 solder wave height locked within +/- 0.05 mm tolerance [boolean] *)
    bNitrogenInertingAchieved : BOOL; (* Tunnel residual oxygen validated < 20.0 ppm [boolean] *)
    bPreheatThermalTargetMet : BOOL; (* Top-side PCB pad soak temperature reached target >= 115 deg C [boolean] *)

    (* ================================================================================================================ *)
    (* SECTION 4: 32-BIT BIT-PACKED TELEMETRY WORDS & STATISTICAL PROCESS CONTROL (SPC)                                *)
    (* ================================================================================================================ *)
    dwStatusWord1 : DWORD; (* Telemetry status word 1: PackML state, sequence progress, interlocks [bitfield] *)
    dwStatusWord2 : DWORD; (* Telemetry status word 2: Physical actuator outputs & solenoid states [bitfield] *)
    dwStatusWord3 : DWORD; (* Telemetry status word 3: TMR sensor triads degraded health modes [bitfield] *)
    dwStatusWord4 : DWORD; (* Telemetry status word 4: SMEMA, conveyor optical photo-eyes & vision flags [bitfield] *)
    dwAlarmWord1 : DWORD; (* Alarm telemetry register 1: Channels 1 to 4 trip bitfield [bitfield] *)
    dwAlarmWord2 : DWORD; (* Alarm telemetry register 2: Channels 5 to 8 trip bitfield [bitfield] *)
    dwAlarmWord3 : DWORD; (* Alarm telemetry register 3: Channels 9 to 12 trip bitfield [bitfield] *)
    dwAlarmWord4 : DWORD; (* Alarm telemetry register 4: Channels 13 to 16 trip bitfield [bitfield] *)
    dwAlarmWord5 : DWORD; (* Alarm telemetry register 5: Channels 17 to 20 trip bitfield [bitfield] *)
    dwAlarmWord6 : DWORD; (* Alarm telemetry register 6: Channels 21 to 24 trip bitfield [bitfield] *)
    dwSafetyDiagWord : DWORD; (* Safety instrumented system dual-channel discrepancy bitfield [bitfield] *)
    rSPC_WaveHeight_Cpk : REAL; (* Real-time 50-board rolling Cpk process capability for wave height [cpk] *)
    rSPC_Pot1Temp_Cpk : REAL; (* Real-time 50-board rolling Cpk process capability for Pot 1 temperature [cpk] *)
    rSPC_PreheatTemp_Cpk : REAL; (* Real-time 50-board rolling Cpk process capability for PCB preheat [cpk] *)
    rSPC_NitrogenO2_Cpk : REAL; (* Real-time 50-board rolling Cpk process capability for residual oxygen [cpk] *)
END_VAR

VAR
    (* ================================================================================================================ *)
    (* INTERNAL ARCHITECTURE SECTION 1: 2oo3 TMR SENSOR VOTING STRUCTURES & DEGRADATION TIMERS                          *)
    (* ================================================================================================================ *)
    (* Triad Pot1 Internal TMR Voting Variables *)
    rTMR_Pot1_DiffAB : REAL; (* Absolute discrepancy between channel A and channel B *)
    rTMR_Pot1_DiffBC : REAL; (* Absolute discrepancy between channel B and channel C *)
    rTMR_Pot1_DiffCA : REAL; (* Absolute discrepancy between channel C and channel A *)
    bTMR_Pot1_PairAB_Ok : BOOL; (* Channel pair A-B within tolerance window [boolean] *)
    bTMR_Pot1_PairBC_Ok : BOOL; (* Channel pair B-C within tolerance window [boolean] *)
    bTMR_Pot1_PairCA_Ok : BOOL; (* Channel pair C-A within tolerance window [boolean] *)
    rTMR_Pot1_DiscrepTimer_s : REAL; (* Channel disagreement accumulated dwell timer [s] *)
    iPot1_DegradedModeState : INT; (* Active TMR mode: 3=3oo3 Healthy, 2=2oo3 Degraded, 1=1oo2 Simplex, 0=Failsafe *)
    rPot1_VotedFiltered : REAL; (* Exponentially smoothed voted signal value *)
    rPot1_PrevVotedVal : REAL; (* Prior scan cycle voted value for slew-rate limiting *)

    (* Triad Pot2 Internal TMR Voting Variables *)
    rTMR_Pot2_DiffAB : REAL; (* Absolute discrepancy between channel A and channel B *)
    rTMR_Pot2_DiffBC : REAL; (* Absolute discrepancy between channel B and channel C *)
    rTMR_Pot2_DiffCA : REAL; (* Absolute discrepancy between channel C and channel A *)
    bTMR_Pot2_PairAB_Ok : BOOL; (* Channel pair A-B within tolerance window [boolean] *)
    bTMR_Pot2_PairBC_Ok : BOOL; (* Channel pair B-C within tolerance window [boolean] *)
    bTMR_Pot2_PairCA_Ok : BOOL; (* Channel pair C-A within tolerance window [boolean] *)
    rTMR_Pot2_DiscrepTimer_s : REAL; (* Channel disagreement accumulated dwell timer [s] *)
    iPot2_DegradedModeState : INT; (* Active TMR mode: 3=3oo3 Healthy, 2=2oo3 Degraded, 1=1oo2 Simplex, 0=Failsafe *)
    rPot2_VotedFiltered : REAL; (* Exponentially smoothed voted signal value *)
    rPot2_PrevVotedVal : REAL; (* Prior scan cycle voted value for slew-rate limiting *)

    (* Triad Wave1 Internal TMR Voting Variables *)
    rTMR_Wave1_DiffAB : REAL; (* Absolute discrepancy between channel A and channel B *)
    rTMR_Wave1_DiffBC : REAL; (* Absolute discrepancy between channel B and channel C *)
    rTMR_Wave1_DiffCA : REAL; (* Absolute discrepancy between channel C and channel A *)
    bTMR_Wave1_PairAB_Ok : BOOL; (* Channel pair A-B within tolerance window [boolean] *)
    bTMR_Wave1_PairBC_Ok : BOOL; (* Channel pair B-C within tolerance window [boolean] *)
    bTMR_Wave1_PairCA_Ok : BOOL; (* Channel pair C-A within tolerance window [boolean] *)
    rTMR_Wave1_DiscrepTimer_s : REAL; (* Channel disagreement accumulated dwell timer [s] *)
    iWave1_DegradedModeState : INT; (* Active TMR mode: 3=3oo3 Healthy, 2=2oo3 Degraded, 1=1oo2 Simplex, 0=Failsafe *)
    rWave1_VotedFiltered : REAL; (* Exponentially smoothed voted signal value *)
    rWave1_PrevVotedVal : REAL; (* Prior scan cycle voted value for slew-rate limiting *)

    (* Triad Wave2 Internal TMR Voting Variables *)
    rTMR_Wave2_DiffAB : REAL; (* Absolute discrepancy between channel A and channel B *)
    rTMR_Wave2_DiffBC : REAL; (* Absolute discrepancy between channel B and channel C *)
    rTMR_Wave2_DiffCA : REAL; (* Absolute discrepancy between channel C and channel A *)
    bTMR_Wave2_PairAB_Ok : BOOL; (* Channel pair A-B within tolerance window [boolean] *)
    bTMR_Wave2_PairBC_Ok : BOOL; (* Channel pair B-C within tolerance window [boolean] *)
    bTMR_Wave2_PairCA_Ok : BOOL; (* Channel pair C-A within tolerance window [boolean] *)
    rTMR_Wave2_DiscrepTimer_s : REAL; (* Channel disagreement accumulated dwell timer [s] *)
    iWave2_DegradedModeState : INT; (* Active TMR mode: 3=3oo3 Healthy, 2=2oo3 Degraded, 1=1oo2 Simplex, 0=Failsafe *)
    rWave2_VotedFiltered : REAL; (* Exponentially smoothed voted signal value *)
    rWave2_PrevVotedVal : REAL; (* Prior scan cycle voted value for slew-rate limiting *)

    (* Triad N2O2 Internal TMR Voting Variables *)
    rTMR_N2O2_DiffAB : REAL; (* Absolute discrepancy between channel A and channel B *)
    rTMR_N2O2_DiffBC : REAL; (* Absolute discrepancy between channel B and channel C *)
    rTMR_N2O2_DiffCA : REAL; (* Absolute discrepancy between channel C and channel A *)
    bTMR_N2O2_PairAB_Ok : BOOL; (* Channel pair A-B within tolerance window [boolean] *)
    bTMR_N2O2_PairBC_Ok : BOOL; (* Channel pair B-C within tolerance window [boolean] *)
    bTMR_N2O2_PairCA_Ok : BOOL; (* Channel pair C-A within tolerance window [boolean] *)
    rTMR_N2O2_DiscrepTimer_s : REAL; (* Channel disagreement accumulated dwell timer [s] *)
    iN2O2_DegradedModeState : INT; (* Active TMR mode: 3=3oo3 Healthy, 2=2oo3 Degraded, 1=1oo2 Simplex, 0=Failsafe *)
    rN2O2_VotedFiltered : REAL; (* Exponentially smoothed voted signal value *)
    rN2O2_PrevVotedVal : REAL; (* Prior scan cycle voted value for slew-rate limiting *)

    (* Triad Preheat Internal TMR Voting Variables *)
    rTMR_Preheat_DiffAB : REAL; (* Absolute discrepancy between channel A and channel B *)
    rTMR_Preheat_DiffBC : REAL; (* Absolute discrepancy between channel B and channel C *)
    rTMR_Preheat_DiffCA : REAL; (* Absolute discrepancy between channel C and channel A *)
    bTMR_Preheat_PairAB_Ok : BOOL; (* Channel pair A-B within tolerance window [boolean] *)
    bTMR_Preheat_PairBC_Ok : BOOL; (* Channel pair B-C within tolerance window [boolean] *)
    bTMR_Preheat_PairCA_Ok : BOOL; (* Channel pair C-A within tolerance window [boolean] *)
    rTMR_Preheat_DiscrepTimer_s : REAL; (* Channel disagreement accumulated dwell timer [s] *)
    iPreheat_DegradedModeState : INT; (* Active TMR mode: 3=3oo3 Healthy, 2=2oo3 Degraded, 1=1oo2 Simplex, 0=Failsafe *)
    rPreheat_VotedFiltered : REAL; (* Exponentially smoothed voted signal value *)
    rPreheat_PrevVotedVal : REAL; (* Prior scan cycle voted value for slew-rate limiting *)

    (* Triad FluxP Internal TMR Voting Variables *)
    rTMR_FluxP_DiffAB : REAL; (* Absolute discrepancy between channel A and channel B *)
    rTMR_FluxP_DiffBC : REAL; (* Absolute discrepancy between channel B and channel C *)
    rTMR_FluxP_DiffCA : REAL; (* Absolute discrepancy between channel C and channel A *)
    bTMR_FluxP_PairAB_Ok : BOOL; (* Channel pair A-B within tolerance window [boolean] *)
    bTMR_FluxP_PairBC_Ok : BOOL; (* Channel pair B-C within tolerance window [boolean] *)
    bTMR_FluxP_PairCA_Ok : BOOL; (* Channel pair C-A within tolerance window [boolean] *)
    rTMR_FluxP_DiscrepTimer_s : REAL; (* Channel disagreement accumulated dwell timer [s] *)
    iFluxP_DegradedModeState : INT; (* Active TMR mode: 3=3oo3 Healthy, 2=2oo3 Degraded, 1=1oo2 Simplex, 0=Failsafe *)
    rFluxP_VotedFiltered : REAL; (* Exponentially smoothed voted signal value *)
    rFluxP_PrevVotedVal : REAL; (* Prior scan cycle voted value for slew-rate limiting *)

    (* ================================================================================================================ *)
    (* INTERNAL ARCHITECTURE SECTION 2: 8x8 DISCRETE STATE-SPACE CYBER-PHYSICAL MATRICES & OBSERVER                      *)
    (* ================================================================================================================ *)
    (* State Vector x (8 dimensions): *)
    (* x[1] = rStateX_1: Pot 1 Solder Wave Dynamic Crest Height deviation [mm] *)
    (* x[2] = rStateX_2: Pot 2 Solder Wave Dynamic Crest Height deviation [mm] *)
    (* x[3] = rStateX_3: Solder Pot 1 SAC305 Molten Bulk Bath Temperature [deg C] *)
    (* x[4] = rStateX_4: Solder Pot 2 SN100C Molten Bulk Bath Temperature [deg C] *)
    (* x[5] = rStateX_5: Plated Through-Hole Joint Interfacial Temperature [deg C] *)
    (* x[6] = rStateX_6: Capillary Meniscus Barrel Fill Height [mm] *)
    (* x[7] = rStateX_7: Nitrogen Shroud Local Residual Oxygen Concentration [ppm] *)
    (* x[8] = rStateX_8: Micro-Fluxing Drop-Jet Droplet Velocity [m/s] *)
    rStateX_1 : REAL := 0.0; (* Discrete process state estimate x[1] *)
    rStateX_Next_1 : REAL := 0.0; (* One-step-ahead state propagation x_next[1] *)
    rStateX_Ref_1 : REAL := 0.0; (* Dynamic target reference setpoint for state x[1] *)
    rMeasResidual_y_1 : REAL := 0.0; (* Innovation error residual between measured and predicted y[1] *)
    rOutputY_Est_1 : REAL := 0.0; (* Observer estimated output y_hat[1] *)
    rStateX_2 : REAL := 0.0; (* Discrete process state estimate x[2] *)
    rStateX_Next_2 : REAL := 0.0; (* One-step-ahead state propagation x_next[2] *)
    rStateX_Ref_2 : REAL := 0.0; (* Dynamic target reference setpoint for state x[2] *)
    rMeasResidual_y_2 : REAL := 0.0; (* Innovation error residual between measured and predicted y[2] *)
    rOutputY_Est_2 : REAL := 0.0; (* Observer estimated output y_hat[2] *)
    rStateX_3 : REAL := 0.0; (* Discrete process state estimate x[3] *)
    rStateX_Next_3 : REAL := 0.0; (* One-step-ahead state propagation x_next[3] *)
    rStateX_Ref_3 : REAL := 0.0; (* Dynamic target reference setpoint for state x[3] *)
    rMeasResidual_y_3 : REAL := 0.0; (* Innovation error residual between measured and predicted y[3] *)
    rOutputY_Est_3 : REAL := 0.0; (* Observer estimated output y_hat[3] *)
    rStateX_4 : REAL := 0.0; (* Discrete process state estimate x[4] *)
    rStateX_Next_4 : REAL := 0.0; (* One-step-ahead state propagation x_next[4] *)
    rStateX_Ref_4 : REAL := 0.0; (* Dynamic target reference setpoint for state x[4] *)
    rMeasResidual_y_4 : REAL := 0.0; (* Innovation error residual between measured and predicted y[4] *)
    rOutputY_Est_4 : REAL := 0.0; (* Observer estimated output y_hat[4] *)
    rStateX_5 : REAL := 0.0; (* Discrete process state estimate x[5] *)
    rStateX_Next_5 : REAL := 0.0; (* One-step-ahead state propagation x_next[5] *)
    rStateX_Ref_5 : REAL := 0.0; (* Dynamic target reference setpoint for state x[5] *)
    rMeasResidual_y_5 : REAL := 0.0; (* Innovation error residual between measured and predicted y[5] *)
    rOutputY_Est_5 : REAL := 0.0; (* Observer estimated output y_hat[5] *)
    rStateX_6 : REAL := 0.0; (* Discrete process state estimate x[6] *)
    rStateX_Next_6 : REAL := 0.0; (* One-step-ahead state propagation x_next[6] *)
    rStateX_Ref_6 : REAL := 0.0; (* Dynamic target reference setpoint for state x[6] *)
    rMeasResidual_y_6 : REAL := 0.0; (* Innovation error residual between measured and predicted y[6] *)
    rOutputY_Est_6 : REAL := 0.0; (* Observer estimated output y_hat[6] *)
    rStateX_7 : REAL := 0.0; (* Discrete process state estimate x[7] *)
    rStateX_Next_7 : REAL := 0.0; (* One-step-ahead state propagation x_next[7] *)
    rStateX_Ref_7 : REAL := 0.0; (* Dynamic target reference setpoint for state x[7] *)
    rMeasResidual_y_7 : REAL := 0.0; (* Innovation error residual between measured and predicted y[7] *)
    rOutputY_Est_7 : REAL := 0.0; (* Observer estimated output y_hat[7] *)
    rStateX_8 : REAL := 0.0; (* Discrete process state estimate x[8] *)
    rStateX_Next_8 : REAL := 0.0; (* One-step-ahead state propagation x_next[8] *)
    rStateX_Ref_8 : REAL := 0.0; (* Dynamic target reference setpoint for state x[8] *)
    rMeasResidual_y_8 : REAL := 0.0; (* Innovation error residual between measured and predicted y[8] *)
    rOutputY_Est_8 : REAL := 0.0; (* Observer estimated output y_hat[8] *)

    (* Control Vector u (4 dimensions): *)
    (* u[1] = rControlU_1: Pot 1 Electromagnetic Wave Pump Frequency/Speed [rpm] *)
    (* u[2] = rControlU_2: Pot 2 Electromagnetic Wave Pump Frequency/Speed [rpm] *)
    (* u[3] = rControlU_3: Pot 1 & Pot 2 Immersion Heater Power Duty Cycle [%] *)
    (* u[4] = rControlU_4: Nitrogen Inerting Shroud Mass Flow Delivery Rate [l/min] *)
    rControlU_1 : REAL := 0.0; (* Active controller command u[1] *)
    rControlU_Prev_1 : REAL := 0.0; (* Prior scan control input u_prev[1] *)
    rControlU_Delta_1 : REAL := 0.0; (* Dynamic control rate of change delta_u[1] *)
    rControlU_Min_1 : REAL := 0.0; (* Physical lower actuator saturation limit u_min[1] *)
    rControlU_Max_1 : REAL := 0.0; (* Physical upper actuator saturation limit u_max[1] *)
    rControlU_MaxRate_1 : REAL := 0.0; (* Physical actuator slew rate limit per second [units/s] *)
    rControlU_2 : REAL := 0.0; (* Active controller command u[2] *)
    rControlU_Prev_2 : REAL := 0.0; (* Prior scan control input u_prev[2] *)
    rControlU_Delta_2 : REAL := 0.0; (* Dynamic control rate of change delta_u[2] *)
    rControlU_Min_2 : REAL := 0.0; (* Physical lower actuator saturation limit u_min[2] *)
    rControlU_Max_2 : REAL := 0.0; (* Physical upper actuator saturation limit u_max[2] *)
    rControlU_MaxRate_2 : REAL := 0.0; (* Physical actuator slew rate limit per second [units/s] *)
    rControlU_3 : REAL := 0.0; (* Active controller command u[3] *)
    rControlU_Prev_3 : REAL := 0.0; (* Prior scan control input u_prev[3] *)
    rControlU_Delta_3 : REAL := 0.0; (* Dynamic control rate of change delta_u[3] *)
    rControlU_Min_3 : REAL := 0.0; (* Physical lower actuator saturation limit u_min[3] *)
    rControlU_Max_3 : REAL := 0.0; (* Physical upper actuator saturation limit u_max[3] *)
    rControlU_MaxRate_3 : REAL := 0.0; (* Physical actuator slew rate limit per second [units/s] *)
    rControlU_4 : REAL := 0.0; (* Active controller command u[4] *)
    rControlU_Prev_4 : REAL := 0.0; (* Prior scan control input u_prev[4] *)
    rControlU_Delta_4 : REAL := 0.0; (* Dynamic control rate of change delta_u[4] *)
    rControlU_Min_4 : REAL := 0.0; (* Physical lower actuator saturation limit u_min[4] *)
    rControlU_Max_4 : REAL := 0.0; (* Physical upper actuator saturation limit u_max[4] *)
    rControlU_MaxRate_4 : REAL := 0.0; (* Physical actuator slew rate limit per second [units/s] *)

    (* Discrete State Transition Matrix A (8x8) *)
    rMatrixA_1_1 : REAL := 0.0; (* State transition parameter A[1,1] *)
    rMatrixA_1_2 : REAL := 0.0; (* State transition parameter A[1,2] *)
    rMatrixA_1_3 : REAL := 0.0; (* State transition parameter A[1,3] *)
    rMatrixA_1_4 : REAL := 0.0; (* State transition parameter A[1,4] *)
    rMatrixA_1_5 : REAL := 0.0; (* State transition parameter A[1,5] *)
    rMatrixA_1_6 : REAL := 0.0; (* State transition parameter A[1,6] *)
    rMatrixA_1_7 : REAL := 0.0; (* State transition parameter A[1,7] *)
    rMatrixA_1_8 : REAL := 0.0; (* State transition parameter A[1,8] *)
    rMatrixA_2_1 : REAL := 0.0; (* State transition parameter A[2,1] *)
    rMatrixA_2_2 : REAL := 0.0; (* State transition parameter A[2,2] *)
    rMatrixA_2_3 : REAL := 0.0; (* State transition parameter A[2,3] *)
    rMatrixA_2_4 : REAL := 0.0; (* State transition parameter A[2,4] *)
    rMatrixA_2_5 : REAL := 0.0; (* State transition parameter A[2,5] *)
    rMatrixA_2_6 : REAL := 0.0; (* State transition parameter A[2,6] *)
    rMatrixA_2_7 : REAL := 0.0; (* State transition parameter A[2,7] *)
    rMatrixA_2_8 : REAL := 0.0; (* State transition parameter A[2,8] *)
    rMatrixA_3_1 : REAL := 0.0; (* State transition parameter A[3,1] *)
    rMatrixA_3_2 : REAL := 0.0; (* State transition parameter A[3,2] *)
    rMatrixA_3_3 : REAL := 0.0; (* State transition parameter A[3,3] *)
    rMatrixA_3_4 : REAL := 0.0; (* State transition parameter A[3,4] *)
    rMatrixA_3_5 : REAL := 0.0; (* State transition parameter A[3,5] *)
    rMatrixA_3_6 : REAL := 0.0; (* State transition parameter A[3,6] *)
    rMatrixA_3_7 : REAL := 0.0; (* State transition parameter A[3,7] *)
    rMatrixA_3_8 : REAL := 0.0; (* State transition parameter A[3,8] *)
    rMatrixA_4_1 : REAL := 0.0; (* State transition parameter A[4,1] *)
    rMatrixA_4_2 : REAL := 0.0; (* State transition parameter A[4,2] *)
    rMatrixA_4_3 : REAL := 0.0; (* State transition parameter A[4,3] *)
    rMatrixA_4_4 : REAL := 0.0; (* State transition parameter A[4,4] *)
    rMatrixA_4_5 : REAL := 0.0; (* State transition parameter A[4,5] *)
    rMatrixA_4_6 : REAL := 0.0; (* State transition parameter A[4,6] *)
    rMatrixA_4_7 : REAL := 0.0; (* State transition parameter A[4,7] *)
    rMatrixA_4_8 : REAL := 0.0; (* State transition parameter A[4,8] *)
    rMatrixA_5_1 : REAL := 0.0; (* State transition parameter A[5,1] *)
    rMatrixA_5_2 : REAL := 0.0; (* State transition parameter A[5,2] *)
    rMatrixA_5_3 : REAL := 0.0; (* State transition parameter A[5,3] *)
    rMatrixA_5_4 : REAL := 0.0; (* State transition parameter A[5,4] *)
    rMatrixA_5_5 : REAL := 0.0; (* State transition parameter A[5,5] *)
    rMatrixA_5_6 : REAL := 0.0; (* State transition parameter A[5,6] *)
    rMatrixA_5_7 : REAL := 0.0; (* State transition parameter A[5,7] *)
    rMatrixA_5_8 : REAL := 0.0; (* State transition parameter A[5,8] *)
    rMatrixA_6_1 : REAL := 0.0; (* State transition parameter A[6,1] *)
    rMatrixA_6_2 : REAL := 0.0; (* State transition parameter A[6,2] *)
    rMatrixA_6_3 : REAL := 0.0; (* State transition parameter A[6,3] *)
    rMatrixA_6_4 : REAL := 0.0; (* State transition parameter A[6,4] *)
    rMatrixA_6_5 : REAL := 0.0; (* State transition parameter A[6,5] *)
    rMatrixA_6_6 : REAL := 0.0; (* State transition parameter A[6,6] *)
    rMatrixA_6_7 : REAL := 0.0; (* State transition parameter A[6,7] *)
    rMatrixA_6_8 : REAL := 0.0; (* State transition parameter A[6,8] *)
    rMatrixA_7_1 : REAL := 0.0; (* State transition parameter A[7,1] *)
    rMatrixA_7_2 : REAL := 0.0; (* State transition parameter A[7,2] *)
    rMatrixA_7_3 : REAL := 0.0; (* State transition parameter A[7,3] *)
    rMatrixA_7_4 : REAL := 0.0; (* State transition parameter A[7,4] *)
    rMatrixA_7_5 : REAL := 0.0; (* State transition parameter A[7,5] *)
    rMatrixA_7_6 : REAL := 0.0; (* State transition parameter A[7,6] *)
    rMatrixA_7_7 : REAL := 0.0; (* State transition parameter A[7,7] *)
    rMatrixA_7_8 : REAL := 0.0; (* State transition parameter A[7,8] *)
    rMatrixA_8_1 : REAL := 0.0; (* State transition parameter A[8,1] *)
    rMatrixA_8_2 : REAL := 0.0; (* State transition parameter A[8,2] *)
    rMatrixA_8_3 : REAL := 0.0; (* State transition parameter A[8,3] *)
    rMatrixA_8_4 : REAL := 0.0; (* State transition parameter A[8,4] *)
    rMatrixA_8_5 : REAL := 0.0; (* State transition parameter A[8,5] *)
    rMatrixA_8_6 : REAL := 0.0; (* State transition parameter A[8,6] *)
    rMatrixA_8_7 : REAL := 0.0; (* State transition parameter A[8,7] *)
    rMatrixA_8_8 : REAL := 0.0; (* State transition parameter A[8,8] *)

    (* Input Coupling Matrix B (8x4) *)
    rMatrixB_1_1 : REAL := 0.0; (* Input gain parameter B[1,1] *)
    rMatrixB_1_2 : REAL := 0.0; (* Input gain parameter B[1,2] *)
    rMatrixB_1_3 : REAL := 0.0; (* Input gain parameter B[1,3] *)
    rMatrixB_1_4 : REAL := 0.0; (* Input gain parameter B[1,4] *)
    rMatrixB_2_1 : REAL := 0.0; (* Input gain parameter B[2,1] *)
    rMatrixB_2_2 : REAL := 0.0; (* Input gain parameter B[2,2] *)
    rMatrixB_2_3 : REAL := 0.0; (* Input gain parameter B[2,3] *)
    rMatrixB_2_4 : REAL := 0.0; (* Input gain parameter B[2,4] *)
    rMatrixB_3_1 : REAL := 0.0; (* Input gain parameter B[3,1] *)
    rMatrixB_3_2 : REAL := 0.0; (* Input gain parameter B[3,2] *)
    rMatrixB_3_3 : REAL := 0.0; (* Input gain parameter B[3,3] *)
    rMatrixB_3_4 : REAL := 0.0; (* Input gain parameter B[3,4] *)
    rMatrixB_4_1 : REAL := 0.0; (* Input gain parameter B[4,1] *)
    rMatrixB_4_2 : REAL := 0.0; (* Input gain parameter B[4,2] *)
    rMatrixB_4_3 : REAL := 0.0; (* Input gain parameter B[4,3] *)
    rMatrixB_4_4 : REAL := 0.0; (* Input gain parameter B[4,4] *)
    rMatrixB_5_1 : REAL := 0.0; (* Input gain parameter B[5,1] *)
    rMatrixB_5_2 : REAL := 0.0; (* Input gain parameter B[5,2] *)
    rMatrixB_5_3 : REAL := 0.0; (* Input gain parameter B[5,3] *)
    rMatrixB_5_4 : REAL := 0.0; (* Input gain parameter B[5,4] *)
    rMatrixB_6_1 : REAL := 0.0; (* Input gain parameter B[6,1] *)
    rMatrixB_6_2 : REAL := 0.0; (* Input gain parameter B[6,2] *)
    rMatrixB_6_3 : REAL := 0.0; (* Input gain parameter B[6,3] *)
    rMatrixB_6_4 : REAL := 0.0; (* Input gain parameter B[6,4] *)
    rMatrixB_7_1 : REAL := 0.0; (* Input gain parameter B[7,1] *)
    rMatrixB_7_2 : REAL := 0.0; (* Input gain parameter B[7,2] *)
    rMatrixB_7_3 : REAL := 0.0; (* Input gain parameter B[7,3] *)
    rMatrixB_7_4 : REAL := 0.0; (* Input gain parameter B[7,4] *)
    rMatrixB_8_1 : REAL := 0.0; (* Input gain parameter B[8,1] *)
    rMatrixB_8_2 : REAL := 0.0; (* Input gain parameter B[8,2] *)
    rMatrixB_8_3 : REAL := 0.0; (* Input gain parameter B[8,3] *)
    rMatrixB_8_4 : REAL := 0.0; (* Input gain parameter B[8,4] *)

    (* Output Measurement Matrix C (8x8) *)
    rMatrixC_1_1 : REAL := 0.0; (* Output measurement matrix C[1,1] *)
    rMatrixC_1_2 : REAL := 0.0; (* Output measurement matrix C[1,2] *)
    rMatrixC_1_3 : REAL := 0.0; (* Output measurement matrix C[1,3] *)
    rMatrixC_1_4 : REAL := 0.0; (* Output measurement matrix C[1,4] *)
    rMatrixC_1_5 : REAL := 0.0; (* Output measurement matrix C[1,5] *)
    rMatrixC_1_6 : REAL := 0.0; (* Output measurement matrix C[1,6] *)
    rMatrixC_1_7 : REAL := 0.0; (* Output measurement matrix C[1,7] *)
    rMatrixC_1_8 : REAL := 0.0; (* Output measurement matrix C[1,8] *)
    rMatrixC_2_1 : REAL := 0.0; (* Output measurement matrix C[2,1] *)
    rMatrixC_2_2 : REAL := 0.0; (* Output measurement matrix C[2,2] *)
    rMatrixC_2_3 : REAL := 0.0; (* Output measurement matrix C[2,3] *)
    rMatrixC_2_4 : REAL := 0.0; (* Output measurement matrix C[2,4] *)
    rMatrixC_2_5 : REAL := 0.0; (* Output measurement matrix C[2,5] *)
    rMatrixC_2_6 : REAL := 0.0; (* Output measurement matrix C[2,6] *)
    rMatrixC_2_7 : REAL := 0.0; (* Output measurement matrix C[2,7] *)
    rMatrixC_2_8 : REAL := 0.0; (* Output measurement matrix C[2,8] *)
    rMatrixC_3_1 : REAL := 0.0; (* Output measurement matrix C[3,1] *)
    rMatrixC_3_2 : REAL := 0.0; (* Output measurement matrix C[3,2] *)
    rMatrixC_3_3 : REAL := 0.0; (* Output measurement matrix C[3,3] *)
    rMatrixC_3_4 : REAL := 0.0; (* Output measurement matrix C[3,4] *)
    rMatrixC_3_5 : REAL := 0.0; (* Output measurement matrix C[3,5] *)
    rMatrixC_3_6 : REAL := 0.0; (* Output measurement matrix C[3,6] *)
    rMatrixC_3_7 : REAL := 0.0; (* Output measurement matrix C[3,7] *)
    rMatrixC_3_8 : REAL := 0.0; (* Output measurement matrix C[3,8] *)
    rMatrixC_4_1 : REAL := 0.0; (* Output measurement matrix C[4,1] *)
    rMatrixC_4_2 : REAL := 0.0; (* Output measurement matrix C[4,2] *)
    rMatrixC_4_3 : REAL := 0.0; (* Output measurement matrix C[4,3] *)
    rMatrixC_4_4 : REAL := 0.0; (* Output measurement matrix C[4,4] *)
    rMatrixC_4_5 : REAL := 0.0; (* Output measurement matrix C[4,5] *)
    rMatrixC_4_6 : REAL := 0.0; (* Output measurement matrix C[4,6] *)
    rMatrixC_4_7 : REAL := 0.0; (* Output measurement matrix C[4,7] *)
    rMatrixC_4_8 : REAL := 0.0; (* Output measurement matrix C[4,8] *)
    rMatrixC_5_1 : REAL := 0.0; (* Output measurement matrix C[5,1] *)
    rMatrixC_5_2 : REAL := 0.0; (* Output measurement matrix C[5,2] *)
    rMatrixC_5_3 : REAL := 0.0; (* Output measurement matrix C[5,3] *)
    rMatrixC_5_4 : REAL := 0.0; (* Output measurement matrix C[5,4] *)
    rMatrixC_5_5 : REAL := 0.0; (* Output measurement matrix C[5,5] *)
    rMatrixC_5_6 : REAL := 0.0; (* Output measurement matrix C[5,6] *)
    rMatrixC_5_7 : REAL := 0.0; (* Output measurement matrix C[5,7] *)
    rMatrixC_5_8 : REAL := 0.0; (* Output measurement matrix C[5,8] *)
    rMatrixC_6_1 : REAL := 0.0; (* Output measurement matrix C[6,1] *)
    rMatrixC_6_2 : REAL := 0.0; (* Output measurement matrix C[6,2] *)
    rMatrixC_6_3 : REAL := 0.0; (* Output measurement matrix C[6,3] *)
    rMatrixC_6_4 : REAL := 0.0; (* Output measurement matrix C[6,4] *)
    rMatrixC_6_5 : REAL := 0.0; (* Output measurement matrix C[6,5] *)
    rMatrixC_6_6 : REAL := 0.0; (* Output measurement matrix C[6,6] *)
    rMatrixC_6_7 : REAL := 0.0; (* Output measurement matrix C[6,7] *)
    rMatrixC_6_8 : REAL := 0.0; (* Output measurement matrix C[6,8] *)
    rMatrixC_7_1 : REAL := 0.0; (* Output measurement matrix C[7,1] *)
    rMatrixC_7_2 : REAL := 0.0; (* Output measurement matrix C[7,2] *)
    rMatrixC_7_3 : REAL := 0.0; (* Output measurement matrix C[7,3] *)
    rMatrixC_7_4 : REAL := 0.0; (* Output measurement matrix C[7,4] *)
    rMatrixC_7_5 : REAL := 0.0; (* Output measurement matrix C[7,5] *)
    rMatrixC_7_6 : REAL := 0.0; (* Output measurement matrix C[7,6] *)
    rMatrixC_7_7 : REAL := 0.0; (* Output measurement matrix C[7,7] *)
    rMatrixC_7_8 : REAL := 0.0; (* Output measurement matrix C[7,8] *)
    rMatrixC_8_1 : REAL := 0.0; (* Output measurement matrix C[8,1] *)
    rMatrixC_8_2 : REAL := 0.0; (* Output measurement matrix C[8,2] *)
    rMatrixC_8_3 : REAL := 0.0; (* Output measurement matrix C[8,3] *)
    rMatrixC_8_4 : REAL := 0.0; (* Output measurement matrix C[8,4] *)
    rMatrixC_8_5 : REAL := 0.0; (* Output measurement matrix C[8,5] *)
    rMatrixC_8_6 : REAL := 0.0; (* Output measurement matrix C[8,6] *)
    rMatrixC_8_7 : REAL := 0.0; (* Output measurement matrix C[8,7] *)
    rMatrixC_8_8 : REAL := 0.0; (* Output measurement matrix C[8,8] *)

    (* Direct Feedthrough Matrix D (8x4) *)
    rMatrixD_1_1 : REAL := 0.0; (* Direct feedthrough parameter D[1,1] *)
    rMatrixD_1_2 : REAL := 0.0; (* Direct feedthrough parameter D[1,2] *)
    rMatrixD_1_3 : REAL := 0.0; (* Direct feedthrough parameter D[1,3] *)
    rMatrixD_1_4 : REAL := 0.0; (* Direct feedthrough parameter D[1,4] *)
    rMatrixD_2_1 : REAL := 0.0; (* Direct feedthrough parameter D[2,1] *)
    rMatrixD_2_2 : REAL := 0.0; (* Direct feedthrough parameter D[2,2] *)
    rMatrixD_2_3 : REAL := 0.0; (* Direct feedthrough parameter D[2,3] *)
    rMatrixD_2_4 : REAL := 0.0; (* Direct feedthrough parameter D[2,4] *)
    rMatrixD_3_1 : REAL := 0.0; (* Direct feedthrough parameter D[3,1] *)
    rMatrixD_3_2 : REAL := 0.0; (* Direct feedthrough parameter D[3,2] *)
    rMatrixD_3_3 : REAL := 0.0; (* Direct feedthrough parameter D[3,3] *)
    rMatrixD_3_4 : REAL := 0.0; (* Direct feedthrough parameter D[3,4] *)
    rMatrixD_4_1 : REAL := 0.0; (* Direct feedthrough parameter D[4,1] *)
    rMatrixD_4_2 : REAL := 0.0; (* Direct feedthrough parameter D[4,2] *)
    rMatrixD_4_3 : REAL := 0.0; (* Direct feedthrough parameter D[4,3] *)
    rMatrixD_4_4 : REAL := 0.0; (* Direct feedthrough parameter D[4,4] *)
    rMatrixD_5_1 : REAL := 0.0; (* Direct feedthrough parameter D[5,1] *)
    rMatrixD_5_2 : REAL := 0.0; (* Direct feedthrough parameter D[5,2] *)
    rMatrixD_5_3 : REAL := 0.0; (* Direct feedthrough parameter D[5,3] *)
    rMatrixD_5_4 : REAL := 0.0; (* Direct feedthrough parameter D[5,4] *)
    rMatrixD_6_1 : REAL := 0.0; (* Direct feedthrough parameter D[6,1] *)
    rMatrixD_6_2 : REAL := 0.0; (* Direct feedthrough parameter D[6,2] *)
    rMatrixD_6_3 : REAL := 0.0; (* Direct feedthrough parameter D[6,3] *)
    rMatrixD_6_4 : REAL := 0.0; (* Direct feedthrough parameter D[6,4] *)
    rMatrixD_7_1 : REAL := 0.0; (* Direct feedthrough parameter D[7,1] *)
    rMatrixD_7_2 : REAL := 0.0; (* Direct feedthrough parameter D[7,2] *)
    rMatrixD_7_3 : REAL := 0.0; (* Direct feedthrough parameter D[7,3] *)
    rMatrixD_7_4 : REAL := 0.0; (* Direct feedthrough parameter D[7,4] *)
    rMatrixD_8_1 : REAL := 0.0; (* Direct feedthrough parameter D[8,1] *)
    rMatrixD_8_2 : REAL := 0.0; (* Direct feedthrough parameter D[8,2] *)
    rMatrixD_8_3 : REAL := 0.0; (* Direct feedthrough parameter D[8,3] *)
    rMatrixD_8_4 : REAL := 0.0; (* Direct feedthrough parameter D[8,4] *)

    (* Luenberger Observer Gain Matrix L (8x8) *)
    rMatrixL_1_1 : REAL := 0.0; (* Observer feedback gain L[1,1] *)
    rMatrixL_1_2 : REAL := 0.0; (* Observer feedback gain L[1,2] *)
    rMatrixL_1_3 : REAL := 0.0; (* Observer feedback gain L[1,3] *)
    rMatrixL_1_4 : REAL := 0.0; (* Observer feedback gain L[1,4] *)
    rMatrixL_1_5 : REAL := 0.0; (* Observer feedback gain L[1,5] *)
    rMatrixL_1_6 : REAL := 0.0; (* Observer feedback gain L[1,6] *)
    rMatrixL_1_7 : REAL := 0.0; (* Observer feedback gain L[1,7] *)
    rMatrixL_1_8 : REAL := 0.0; (* Observer feedback gain L[1,8] *)
    rMatrixL_2_1 : REAL := 0.0; (* Observer feedback gain L[2,1] *)
    rMatrixL_2_2 : REAL := 0.0; (* Observer feedback gain L[2,2] *)
    rMatrixL_2_3 : REAL := 0.0; (* Observer feedback gain L[2,3] *)
    rMatrixL_2_4 : REAL := 0.0; (* Observer feedback gain L[2,4] *)
    rMatrixL_2_5 : REAL := 0.0; (* Observer feedback gain L[2,5] *)
    rMatrixL_2_6 : REAL := 0.0; (* Observer feedback gain L[2,6] *)
    rMatrixL_2_7 : REAL := 0.0; (* Observer feedback gain L[2,7] *)
    rMatrixL_2_8 : REAL := 0.0; (* Observer feedback gain L[2,8] *)
    rMatrixL_3_1 : REAL := 0.0; (* Observer feedback gain L[3,1] *)
    rMatrixL_3_2 : REAL := 0.0; (* Observer feedback gain L[3,2] *)
    rMatrixL_3_3 : REAL := 0.0; (* Observer feedback gain L[3,3] *)
    rMatrixL_3_4 : REAL := 0.0; (* Observer feedback gain L[3,4] *)
    rMatrixL_3_5 : REAL := 0.0; (* Observer feedback gain L[3,5] *)
    rMatrixL_3_6 : REAL := 0.0; (* Observer feedback gain L[3,6] *)
    rMatrixL_3_7 : REAL := 0.0; (* Observer feedback gain L[3,7] *)
    rMatrixL_3_8 : REAL := 0.0; (* Observer feedback gain L[3,8] *)
    rMatrixL_4_1 : REAL := 0.0; (* Observer feedback gain L[4,1] *)
    rMatrixL_4_2 : REAL := 0.0; (* Observer feedback gain L[4,2] *)
    rMatrixL_4_3 : REAL := 0.0; (* Observer feedback gain L[4,3] *)
    rMatrixL_4_4 : REAL := 0.0; (* Observer feedback gain L[4,4] *)
    rMatrixL_4_5 : REAL := 0.0; (* Observer feedback gain L[4,5] *)
    rMatrixL_4_6 : REAL := 0.0; (* Observer feedback gain L[4,6] *)
    rMatrixL_4_7 : REAL := 0.0; (* Observer feedback gain L[4,7] *)
    rMatrixL_4_8 : REAL := 0.0; (* Observer feedback gain L[4,8] *)
    rMatrixL_5_1 : REAL := 0.0; (* Observer feedback gain L[5,1] *)
    rMatrixL_5_2 : REAL := 0.0; (* Observer feedback gain L[5,2] *)
    rMatrixL_5_3 : REAL := 0.0; (* Observer feedback gain L[5,3] *)
    rMatrixL_5_4 : REAL := 0.0; (* Observer feedback gain L[5,4] *)
    rMatrixL_5_5 : REAL := 0.0; (* Observer feedback gain L[5,5] *)
    rMatrixL_5_6 : REAL := 0.0; (* Observer feedback gain L[5,6] *)
    rMatrixL_5_7 : REAL := 0.0; (* Observer feedback gain L[5,7] *)
    rMatrixL_5_8 : REAL := 0.0; (* Observer feedback gain L[5,8] *)
    rMatrixL_6_1 : REAL := 0.0; (* Observer feedback gain L[6,1] *)
    rMatrixL_6_2 : REAL := 0.0; (* Observer feedback gain L[6,2] *)
    rMatrixL_6_3 : REAL := 0.0; (* Observer feedback gain L[6,3] *)
    rMatrixL_6_4 : REAL := 0.0; (* Observer feedback gain L[6,4] *)
    rMatrixL_6_5 : REAL := 0.0; (* Observer feedback gain L[6,5] *)
    rMatrixL_6_6 : REAL := 0.0; (* Observer feedback gain L[6,6] *)
    rMatrixL_6_7 : REAL := 0.0; (* Observer feedback gain L[6,7] *)
    rMatrixL_6_8 : REAL := 0.0; (* Observer feedback gain L[6,8] *)
    rMatrixL_7_1 : REAL := 0.0; (* Observer feedback gain L[7,1] *)
    rMatrixL_7_2 : REAL := 0.0; (* Observer feedback gain L[7,2] *)
    rMatrixL_7_3 : REAL := 0.0; (* Observer feedback gain L[7,3] *)
    rMatrixL_7_4 : REAL := 0.0; (* Observer feedback gain L[7,4] *)
    rMatrixL_7_5 : REAL := 0.0; (* Observer feedback gain L[7,5] *)
    rMatrixL_7_6 : REAL := 0.0; (* Observer feedback gain L[7,6] *)
    rMatrixL_7_7 : REAL := 0.0; (* Observer feedback gain L[7,7] *)
    rMatrixL_7_8 : REAL := 0.0; (* Observer feedback gain L[7,8] *)
    rMatrixL_8_1 : REAL := 0.0; (* Observer feedback gain L[8,1] *)
    rMatrixL_8_2 : REAL := 0.0; (* Observer feedback gain L[8,2] *)
    rMatrixL_8_3 : REAL := 0.0; (* Observer feedback gain L[8,3] *)
    rMatrixL_8_4 : REAL := 0.0; (* Observer feedback gain L[8,4] *)
    rMatrixL_8_5 : REAL := 0.0; (* Observer feedback gain L[8,5] *)
    rMatrixL_8_6 : REAL := 0.0; (* Observer feedback gain L[8,6] *)
    rMatrixL_8_7 : REAL := 0.0; (* Observer feedback gain L[8,7] *)
    rMatrixL_8_8 : REAL := 0.0; (* Observer feedback gain L[8,8] *)

    (* Young-Laplace Surface Tension & Capillary Wetting Physical Constants *)
    rPhysicalSurfaceTension_Gamma_Npm : REAL := 0.465; (* Molten SAC305 surface tension under N2 [N/m] *)
    rDynamicContactAngle_Theta_deg : REAL := 28.5; (* Dynamic wetting equilibrium contact angle [deg] *)
    rMoltenSolderDensity_Rho_kgm3 : REAL := 7400.0; (* SAC305 liquid alloy mass density [kg/m3] *)
    rCapillaryBarrelRadius_r_m : REAL := 0.00045; (* Plated through-hole nominal internal radius [m] *)
    rGravity_g_ms2 : REAL := 9.80665; (* Gravitational acceleration constant [m/s2] *)
    rTheoreticalCapillaryHeight_mm : REAL := 0.0; (* Computed Young-Laplace max equilibrium climb height [mm] *)

    (* ================================================================================================================ *)
    (* INTERNAL ARCHITECTURE SECTION 3: MODEL PREDICTIVE CONTROL (MPC) HORIZON N=8 BUFFERS                               *)
    (* ================================================================================================================ *)
    rMPC_StepSizeAlpha : REAL := 0.0125; (* Projected Gradient Descent iteration step size parameter *)
    rWeightQ_1_1 : REAL := 0.0; (* MPC state error quadratic penalty Q[1,1] *)
    rWeightP_1_1 : REAL := 0.0; (* MPC terminal state penalty P[1,1] *)
    rWeightQ_2_2 : REAL := 0.0; (* MPC state error quadratic penalty Q[2,2] *)
    rWeightP_2_2 : REAL := 0.0; (* MPC terminal state penalty P[2,2] *)
    rWeightQ_3_3 : REAL := 0.0; (* MPC state error quadratic penalty Q[3,3] *)
    rWeightP_3_3 : REAL := 0.0; (* MPC terminal state penalty P[3,3] *)
    rWeightQ_4_4 : REAL := 0.0; (* MPC state error quadratic penalty Q[4,4] *)
    rWeightP_4_4 : REAL := 0.0; (* MPC terminal state penalty P[4,4] *)
    rWeightQ_5_5 : REAL := 0.0; (* MPC state error quadratic penalty Q[5,5] *)
    rWeightP_5_5 : REAL := 0.0; (* MPC terminal state penalty P[5,5] *)
    rWeightQ_6_6 : REAL := 0.0; (* MPC state error quadratic penalty Q[6,6] *)
    rWeightP_6_6 : REAL := 0.0; (* MPC terminal state penalty P[6,6] *)
    rWeightQ_7_7 : REAL := 0.0; (* MPC state error quadratic penalty Q[7,7] *)
    rWeightP_7_7 : REAL := 0.0; (* MPC terminal state penalty P[7,7] *)
    rWeightQ_8_8 : REAL := 0.0; (* MPC state error quadratic penalty Q[8,8] *)
    rWeightP_8_8 : REAL := 0.0; (* MPC terminal state penalty P[8,8] *)
    rWeightR_1_1 : REAL := 0.0; (* MPC control rate quadratic penalty R[1,1] *)
    rWeightR_2_2 : REAL := 0.0; (* MPC control rate quadratic penalty R[2,2] *)
    rWeightR_3_3 : REAL := 0.0; (* MPC control rate quadratic penalty R[3,3] *)
    rWeightR_4_4 : REAL := 0.0; (* MPC control rate quadratic penalty R[4,4] *)

    rPredX_h0_s1 : REAL := 0.0; (* Predicted state s=1 at horizon stage h=0 *)
    rPredX_h0_s2 : REAL := 0.0; (* Predicted state s=2 at horizon stage h=0 *)
    rPredX_h0_s3 : REAL := 0.0; (* Predicted state s=3 at horizon stage h=0 *)
    rPredX_h0_s4 : REAL := 0.0; (* Predicted state s=4 at horizon stage h=0 *)
    rPredX_h0_s5 : REAL := 0.0; (* Predicted state s=5 at horizon stage h=0 *)
    rPredX_h0_s6 : REAL := 0.0; (* Predicted state s=6 at horizon stage h=0 *)
    rPredX_h0_s7 : REAL := 0.0; (* Predicted state s=7 at horizon stage h=0 *)
    rPredX_h0_s8 : REAL := 0.0; (* Predicted state s=8 at horizon stage h=0 *)
    rPredX_h1_s1 : REAL := 0.0; (* Predicted state s=1 at horizon stage h=1 *)
    rPredX_h1_s2 : REAL := 0.0; (* Predicted state s=2 at horizon stage h=1 *)
    rPredX_h1_s3 : REAL := 0.0; (* Predicted state s=3 at horizon stage h=1 *)
    rPredX_h1_s4 : REAL := 0.0; (* Predicted state s=4 at horizon stage h=1 *)
    rPredX_h1_s5 : REAL := 0.0; (* Predicted state s=5 at horizon stage h=1 *)
    rPredX_h1_s6 : REAL := 0.0; (* Predicted state s=6 at horizon stage h=1 *)
    rPredX_h1_s7 : REAL := 0.0; (* Predicted state s=7 at horizon stage h=1 *)
    rPredX_h1_s8 : REAL := 0.0; (* Predicted state s=8 at horizon stage h=1 *)
    rPredX_h2_s1 : REAL := 0.0; (* Predicted state s=1 at horizon stage h=2 *)
    rPredX_h2_s2 : REAL := 0.0; (* Predicted state s=2 at horizon stage h=2 *)
    rPredX_h2_s3 : REAL := 0.0; (* Predicted state s=3 at horizon stage h=2 *)
    rPredX_h2_s4 : REAL := 0.0; (* Predicted state s=4 at horizon stage h=2 *)
    rPredX_h2_s5 : REAL := 0.0; (* Predicted state s=5 at horizon stage h=2 *)
    rPredX_h2_s6 : REAL := 0.0; (* Predicted state s=6 at horizon stage h=2 *)
    rPredX_h2_s7 : REAL := 0.0; (* Predicted state s=7 at horizon stage h=2 *)
    rPredX_h2_s8 : REAL := 0.0; (* Predicted state s=8 at horizon stage h=2 *)
    rPredX_h3_s1 : REAL := 0.0; (* Predicted state s=1 at horizon stage h=3 *)
    rPredX_h3_s2 : REAL := 0.0; (* Predicted state s=2 at horizon stage h=3 *)
    rPredX_h3_s3 : REAL := 0.0; (* Predicted state s=3 at horizon stage h=3 *)
    rPredX_h3_s4 : REAL := 0.0; (* Predicted state s=4 at horizon stage h=3 *)
    rPredX_h3_s5 : REAL := 0.0; (* Predicted state s=5 at horizon stage h=3 *)
    rPredX_h3_s6 : REAL := 0.0; (* Predicted state s=6 at horizon stage h=3 *)
    rPredX_h3_s7 : REAL := 0.0; (* Predicted state s=7 at horizon stage h=3 *)
    rPredX_h3_s8 : REAL := 0.0; (* Predicted state s=8 at horizon stage h=3 *)
    rPredX_h4_s1 : REAL := 0.0; (* Predicted state s=1 at horizon stage h=4 *)
    rPredX_h4_s2 : REAL := 0.0; (* Predicted state s=2 at horizon stage h=4 *)
    rPredX_h4_s3 : REAL := 0.0; (* Predicted state s=3 at horizon stage h=4 *)
    rPredX_h4_s4 : REAL := 0.0; (* Predicted state s=4 at horizon stage h=4 *)
    rPredX_h4_s5 : REAL := 0.0; (* Predicted state s=5 at horizon stage h=4 *)
    rPredX_h4_s6 : REAL := 0.0; (* Predicted state s=6 at horizon stage h=4 *)
    rPredX_h4_s7 : REAL := 0.0; (* Predicted state s=7 at horizon stage h=4 *)
    rPredX_h4_s8 : REAL := 0.0; (* Predicted state s=8 at horizon stage h=4 *)
    rPredX_h5_s1 : REAL := 0.0; (* Predicted state s=1 at horizon stage h=5 *)
    rPredX_h5_s2 : REAL := 0.0; (* Predicted state s=2 at horizon stage h=5 *)
    rPredX_h5_s3 : REAL := 0.0; (* Predicted state s=3 at horizon stage h=5 *)
    rPredX_h5_s4 : REAL := 0.0; (* Predicted state s=4 at horizon stage h=5 *)
    rPredX_h5_s5 : REAL := 0.0; (* Predicted state s=5 at horizon stage h=5 *)
    rPredX_h5_s6 : REAL := 0.0; (* Predicted state s=6 at horizon stage h=5 *)
    rPredX_h5_s7 : REAL := 0.0; (* Predicted state s=7 at horizon stage h=5 *)
    rPredX_h5_s8 : REAL := 0.0; (* Predicted state s=8 at horizon stage h=5 *)
    rPredX_h6_s1 : REAL := 0.0; (* Predicted state s=1 at horizon stage h=6 *)
    rPredX_h6_s2 : REAL := 0.0; (* Predicted state s=2 at horizon stage h=6 *)
    rPredX_h6_s3 : REAL := 0.0; (* Predicted state s=3 at horizon stage h=6 *)
    rPredX_h6_s4 : REAL := 0.0; (* Predicted state s=4 at horizon stage h=6 *)
    rPredX_h6_s5 : REAL := 0.0; (* Predicted state s=5 at horizon stage h=6 *)
    rPredX_h6_s6 : REAL := 0.0; (* Predicted state s=6 at horizon stage h=6 *)
    rPredX_h6_s7 : REAL := 0.0; (* Predicted state s=7 at horizon stage h=6 *)
    rPredX_h6_s8 : REAL := 0.0; (* Predicted state s=8 at horizon stage h=6 *)
    rPredX_h7_s1 : REAL := 0.0; (* Predicted state s=1 at horizon stage h=7 *)
    rPredX_h7_s2 : REAL := 0.0; (* Predicted state s=2 at horizon stage h=7 *)
    rPredX_h7_s3 : REAL := 0.0; (* Predicted state s=3 at horizon stage h=7 *)
    rPredX_h7_s4 : REAL := 0.0; (* Predicted state s=4 at horizon stage h=7 *)
    rPredX_h7_s5 : REAL := 0.0; (* Predicted state s=5 at horizon stage h=7 *)
    rPredX_h7_s6 : REAL := 0.0; (* Predicted state s=6 at horizon stage h=7 *)
    rPredX_h7_s7 : REAL := 0.0; (* Predicted state s=7 at horizon stage h=7 *)
    rPredX_h7_s8 : REAL := 0.0; (* Predicted state s=8 at horizon stage h=7 *)
    rPredX_h8_s1 : REAL := 0.0; (* Predicted state s=1 at horizon stage h=8 *)
    rPredX_h8_s2 : REAL := 0.0; (* Predicted state s=2 at horizon stage h=8 *)
    rPredX_h8_s3 : REAL := 0.0; (* Predicted state s=3 at horizon stage h=8 *)
    rPredX_h8_s4 : REAL := 0.0; (* Predicted state s=4 at horizon stage h=8 *)
    rPredX_h8_s5 : REAL := 0.0; (* Predicted state s=5 at horizon stage h=8 *)
    rPredX_h8_s6 : REAL := 0.0; (* Predicted state s=6 at horizon stage h=8 *)
    rPredX_h8_s7 : REAL := 0.0; (* Predicted state s=7 at horizon stage h=8 *)
    rPredX_h8_s8 : REAL := 0.0; (* Predicted state s=8 at horizon stage h=8 *)

    rPredU_h0_m1 : REAL := 0.0; (* Control input m=1 trajectory at horizon stage h=0 *)
    rGradJ_h0_m1 : REAL := 0.0; (* Cost function gradient w.r.t control input m=1 at stage h=0 *)
    rPredU_h0_m2 : REAL := 0.0; (* Control input m=2 trajectory at horizon stage h=0 *)
    rGradJ_h0_m2 : REAL := 0.0; (* Cost function gradient w.r.t control input m=2 at stage h=0 *)
    rPredU_h0_m3 : REAL := 0.0; (* Control input m=3 trajectory at horizon stage h=0 *)
    rGradJ_h0_m3 : REAL := 0.0; (* Cost function gradient w.r.t control input m=3 at stage h=0 *)
    rPredU_h0_m4 : REAL := 0.0; (* Control input m=4 trajectory at horizon stage h=0 *)
    rGradJ_h0_m4 : REAL := 0.0; (* Cost function gradient w.r.t control input m=4 at stage h=0 *)
    rPredU_h1_m1 : REAL := 0.0; (* Control input m=1 trajectory at horizon stage h=1 *)
    rGradJ_h1_m1 : REAL := 0.0; (* Cost function gradient w.r.t control input m=1 at stage h=1 *)
    rPredU_h1_m2 : REAL := 0.0; (* Control input m=2 trajectory at horizon stage h=1 *)
    rGradJ_h1_m2 : REAL := 0.0; (* Cost function gradient w.r.t control input m=2 at stage h=1 *)
    rPredU_h1_m3 : REAL := 0.0; (* Control input m=3 trajectory at horizon stage h=1 *)
    rGradJ_h1_m3 : REAL := 0.0; (* Cost function gradient w.r.t control input m=3 at stage h=1 *)
    rPredU_h1_m4 : REAL := 0.0; (* Control input m=4 trajectory at horizon stage h=1 *)
    rGradJ_h1_m4 : REAL := 0.0; (* Cost function gradient w.r.t control input m=4 at stage h=1 *)
    rPredU_h2_m1 : REAL := 0.0; (* Control input m=1 trajectory at horizon stage h=2 *)
    rGradJ_h2_m1 : REAL := 0.0; (* Cost function gradient w.r.t control input m=1 at stage h=2 *)
    rPredU_h2_m2 : REAL := 0.0; (* Control input m=2 trajectory at horizon stage h=2 *)
    rGradJ_h2_m2 : REAL := 0.0; (* Cost function gradient w.r.t control input m=2 at stage h=2 *)
    rPredU_h2_m3 : REAL := 0.0; (* Control input m=3 trajectory at horizon stage h=2 *)
    rGradJ_h2_m3 : REAL := 0.0; (* Cost function gradient w.r.t control input m=3 at stage h=2 *)
    rPredU_h2_m4 : REAL := 0.0; (* Control input m=4 trajectory at horizon stage h=2 *)
    rGradJ_h2_m4 : REAL := 0.0; (* Cost function gradient w.r.t control input m=4 at stage h=2 *)
    rPredU_h3_m1 : REAL := 0.0; (* Control input m=1 trajectory at horizon stage h=3 *)
    rGradJ_h3_m1 : REAL := 0.0; (* Cost function gradient w.r.t control input m=1 at stage h=3 *)
    rPredU_h3_m2 : REAL := 0.0; (* Control input m=2 trajectory at horizon stage h=3 *)
    rGradJ_h3_m2 : REAL := 0.0; (* Cost function gradient w.r.t control input m=2 at stage h=3 *)
    rPredU_h3_m3 : REAL := 0.0; (* Control input m=3 trajectory at horizon stage h=3 *)
    rGradJ_h3_m3 : REAL := 0.0; (* Cost function gradient w.r.t control input m=3 at stage h=3 *)
    rPredU_h3_m4 : REAL := 0.0; (* Control input m=4 trajectory at horizon stage h=3 *)
    rGradJ_h3_m4 : REAL := 0.0; (* Cost function gradient w.r.t control input m=4 at stage h=3 *)
    rPredU_h4_m1 : REAL := 0.0; (* Control input m=1 trajectory at horizon stage h=4 *)
    rGradJ_h4_m1 : REAL := 0.0; (* Cost function gradient w.r.t control input m=1 at stage h=4 *)
    rPredU_h4_m2 : REAL := 0.0; (* Control input m=2 trajectory at horizon stage h=4 *)
    rGradJ_h4_m2 : REAL := 0.0; (* Cost function gradient w.r.t control input m=2 at stage h=4 *)
    rPredU_h4_m3 : REAL := 0.0; (* Control input m=3 trajectory at horizon stage h=4 *)
    rGradJ_h4_m3 : REAL := 0.0; (* Cost function gradient w.r.t control input m=3 at stage h=4 *)
    rPredU_h4_m4 : REAL := 0.0; (* Control input m=4 trajectory at horizon stage h=4 *)
    rGradJ_h4_m4 : REAL := 0.0; (* Cost function gradient w.r.t control input m=4 at stage h=4 *)
    rPredU_h5_m1 : REAL := 0.0; (* Control input m=1 trajectory at horizon stage h=5 *)
    rGradJ_h5_m1 : REAL := 0.0; (* Cost function gradient w.r.t control input m=1 at stage h=5 *)
    rPredU_h5_m2 : REAL := 0.0; (* Control input m=2 trajectory at horizon stage h=5 *)
    rGradJ_h5_m2 : REAL := 0.0; (* Cost function gradient w.r.t control input m=2 at stage h=5 *)
    rPredU_h5_m3 : REAL := 0.0; (* Control input m=3 trajectory at horizon stage h=5 *)
    rGradJ_h5_m3 : REAL := 0.0; (* Cost function gradient w.r.t control input m=3 at stage h=5 *)
    rPredU_h5_m4 : REAL := 0.0; (* Control input m=4 trajectory at horizon stage h=5 *)
    rGradJ_h5_m4 : REAL := 0.0; (* Cost function gradient w.r.t control input m=4 at stage h=5 *)
    rPredU_h6_m1 : REAL := 0.0; (* Control input m=1 trajectory at horizon stage h=6 *)
    rGradJ_h6_m1 : REAL := 0.0; (* Cost function gradient w.r.t control input m=1 at stage h=6 *)
    rPredU_h6_m2 : REAL := 0.0; (* Control input m=2 trajectory at horizon stage h=6 *)
    rGradJ_h6_m2 : REAL := 0.0; (* Cost function gradient w.r.t control input m=2 at stage h=6 *)
    rPredU_h6_m3 : REAL := 0.0; (* Control input m=3 trajectory at horizon stage h=6 *)
    rGradJ_h6_m3 : REAL := 0.0; (* Cost function gradient w.r.t control input m=3 at stage h=6 *)
    rPredU_h6_m4 : REAL := 0.0; (* Control input m=4 trajectory at horizon stage h=6 *)
    rGradJ_h6_m4 : REAL := 0.0; (* Cost function gradient w.r.t control input m=4 at stage h=6 *)
    rPredU_h7_m1 : REAL := 0.0; (* Control input m=1 trajectory at horizon stage h=7 *)
    rGradJ_h7_m1 : REAL := 0.0; (* Cost function gradient w.r.t control input m=1 at stage h=7 *)
    rPredU_h7_m2 : REAL := 0.0; (* Control input m=2 trajectory at horizon stage h=7 *)
    rGradJ_h7_m2 : REAL := 0.0; (* Cost function gradient w.r.t control input m=2 at stage h=7 *)
    rPredU_h7_m3 : REAL := 0.0; (* Control input m=3 trajectory at horizon stage h=7 *)
    rGradJ_h7_m3 : REAL := 0.0; (* Cost function gradient w.r.t control input m=3 at stage h=7 *)
    rPredU_h7_m4 : REAL := 0.0; (* Control input m=4 trajectory at horizon stage h=7 *)
    rGradJ_h7_m4 : REAL := 0.0; (* Cost function gradient w.r.t control input m=4 at stage h=7 *)

    rCostateLambda_h0_s1 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=0, state s=1 *)
    rCostateLambda_h0_s2 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=0, state s=2 *)
    rCostateLambda_h0_s3 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=0, state s=3 *)
    rCostateLambda_h0_s4 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=0, state s=4 *)
    rCostateLambda_h0_s5 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=0, state s=5 *)
    rCostateLambda_h0_s6 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=0, state s=6 *)
    rCostateLambda_h0_s7 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=0, state s=7 *)
    rCostateLambda_h0_s8 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=0, state s=8 *)
    rCostateLambda_h1_s1 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=1, state s=1 *)
    rCostateLambda_h1_s2 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=1, state s=2 *)
    rCostateLambda_h1_s3 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=1, state s=3 *)
    rCostateLambda_h1_s4 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=1, state s=4 *)
    rCostateLambda_h1_s5 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=1, state s=5 *)
    rCostateLambda_h1_s6 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=1, state s=6 *)
    rCostateLambda_h1_s7 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=1, state s=7 *)
    rCostateLambda_h1_s8 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=1, state s=8 *)
    rCostateLambda_h2_s1 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=2, state s=1 *)
    rCostateLambda_h2_s2 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=2, state s=2 *)
    rCostateLambda_h2_s3 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=2, state s=3 *)
    rCostateLambda_h2_s4 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=2, state s=4 *)
    rCostateLambda_h2_s5 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=2, state s=5 *)
    rCostateLambda_h2_s6 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=2, state s=6 *)
    rCostateLambda_h2_s7 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=2, state s=7 *)
    rCostateLambda_h2_s8 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=2, state s=8 *)
    rCostateLambda_h3_s1 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=3, state s=1 *)
    rCostateLambda_h3_s2 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=3, state s=2 *)
    rCostateLambda_h3_s3 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=3, state s=3 *)
    rCostateLambda_h3_s4 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=3, state s=4 *)
    rCostateLambda_h3_s5 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=3, state s=5 *)
    rCostateLambda_h3_s6 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=3, state s=6 *)
    rCostateLambda_h3_s7 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=3, state s=7 *)
    rCostateLambda_h3_s8 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=3, state s=8 *)
    rCostateLambda_h4_s1 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=4, state s=1 *)
    rCostateLambda_h4_s2 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=4, state s=2 *)
    rCostateLambda_h4_s3 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=4, state s=3 *)
    rCostateLambda_h4_s4 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=4, state s=4 *)
    rCostateLambda_h4_s5 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=4, state s=5 *)
    rCostateLambda_h4_s6 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=4, state s=6 *)
    rCostateLambda_h4_s7 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=4, state s=7 *)
    rCostateLambda_h4_s8 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=4, state s=8 *)
    rCostateLambda_h5_s1 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=5, state s=1 *)
    rCostateLambda_h5_s2 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=5, state s=2 *)
    rCostateLambda_h5_s3 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=5, state s=3 *)
    rCostateLambda_h5_s4 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=5, state s=4 *)
    rCostateLambda_h5_s5 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=5, state s=5 *)
    rCostateLambda_h5_s6 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=5, state s=6 *)
    rCostateLambda_h5_s7 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=5, state s=7 *)
    rCostateLambda_h5_s8 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=5, state s=8 *)
    rCostateLambda_h6_s1 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=6, state s=1 *)
    rCostateLambda_h6_s2 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=6, state s=2 *)
    rCostateLambda_h6_s3 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=6, state s=3 *)
    rCostateLambda_h6_s4 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=6, state s=4 *)
    rCostateLambda_h6_s5 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=6, state s=5 *)
    rCostateLambda_h6_s6 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=6, state s=6 *)
    rCostateLambda_h6_s7 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=6, state s=7 *)
    rCostateLambda_h6_s8 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=6, state s=8 *)
    rCostateLambda_h7_s1 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=7, state s=1 *)
    rCostateLambda_h7_s2 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=7, state s=2 *)
    rCostateLambda_h7_s3 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=7, state s=3 *)
    rCostateLambda_h7_s4 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=7, state s=4 *)
    rCostateLambda_h7_s5 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=7, state s=5 *)
    rCostateLambda_h7_s6 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=7, state s=6 *)
    rCostateLambda_h7_s7 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=7, state s=7 *)
    rCostateLambda_h7_s8 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=7, state s=8 *)
    rCostateLambda_h8_s1 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=8, state s=1 *)
    rCostateLambda_h8_s2 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=8, state s=2 *)
    rCostateLambda_h8_s3 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=8, state s=3 *)
    rCostateLambda_h8_s4 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=8, state s=4 *)
    rCostateLambda_h8_s5 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=8, state s=5 *)
    rCostateLambda_h8_s6 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=8, state s=6 *)
    rCostateLambda_h8_s7 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=8, state s=7 *)
    rCostateLambda_h8_s8 : REAL := 0.0; (* Backward adjoint costate lambda at stage h=8, state s=8 *)

    (* ================================================================================================================ *)
    (* INTERNAL ARCHITECTURE SECTION 4: 17-STAGE OMAC PackML FINITE STATE MACHINE VARIABLES                               *)
    (* ================================================================================================================ *)
    iPackML_PreviousState : INT := -1; (* Previous scan PackML state memory for edge detection *)
    bPackML_StateEntryTrigger : BOOL := FALSE; (* Single-cycle pulse upon transition into a new state *)
    rPackML_StageDwellTimer_s : REAL := 0.0; (* High-precision state dwell timer [s] *)
    rPackML_StateTimeoutLimit_s : REAL := 60.0; (* Supervisory state timeout limit before abort [s] *)
    bPackML_SubStageComplete : BOOL := FALSE; (* Internal sub-sequence complete handshake [boolean] *)
    iSolderingPassCounter : INT := 0; (* Count of soldered joints or passes executed on current board *)
    iTotalJointsInRecipe : INT := 14; (* Total programmed selective joints in active board recipe *)

    (* ================================================================================================================ *)
    (* INTERNAL ARCHITECTURE SECTION 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ENGINE VARIABLES                           *)
    (* ================================================================================================================ *)
    (* Master Alarm Configuration Thresholds & Trip Constants *)
    rAlarm_Pot1_Temp_HH_degC : REAL := 305.0; (* Pot 1 temperature critical high-high trip limit [deg C] *)
    rAlarm_Pot1_Temp_H_degC : REAL := 295.0; (* Pot 1 temperature high warning limit [deg C] *)
    rAlarm_Pot1_Temp_L_degC : REAL := 275.0; (* Pot 1 temperature low warning limit [deg C] *)
    rAlarm_Pot1_Temp_LL_degC : REAL := 265.0; (* Pot 1 temperature critical low-low trip limit [deg C] *)
    rAlarm_Pot1_Temp_Deadband_degC : REAL := 2.50; (* Pot 1 temperature alarm deadband hysteresis [deg C] *)

    rAlarm_Pot2_Temp_HH_degC : REAL := 295.0; (* Pot 2 temperature critical high-high trip limit [deg C] *)
    rAlarm_Pot2_Temp_H_degC : REAL := 285.0; (* Pot 2 temperature high warning limit [deg C] *)
    rAlarm_Pot2_Temp_L_degC : REAL := 265.0; (* Pot 2 temperature low warning limit [deg C] *)
    rAlarm_Pot2_Temp_LL_degC : REAL := 255.0; (* Pot 2 temperature critical low-low trip limit [deg C] *)
    rAlarm_Pot2_Temp_Deadband_degC : REAL := 2.50; (* Pot 2 temperature alarm deadband hysteresis [deg C] *)

    rAlarm_Wave1_Height_HH_mm : REAL := 0.60; (* Pot 1 wave height positive critical deviation [mm] *)
    rAlarm_Wave1_Height_H_mm : REAL := 0.35; (* Pot 1 wave height positive warning deviation [mm] *)
    rAlarm_Wave1_Height_L_mm : REAL := -0.35; (* Pot 1 wave height negative warning deviation [mm] *)
    rAlarm_Wave1_Height_LL_mm : REAL := -0.60; (* Pot 1 wave height negative critical deviation [mm] *)
    rAlarm_Wave1_Height_Deadband_mm : REAL := 0.05; (* Pot 1 wave height alarm hysteresis deadband [mm] *)

    rAlarm_Wave2_Height_HH_mm : REAL := 0.60; (* Pot 2 wave height positive critical deviation [mm] *)
    rAlarm_Wave2_Height_H_mm : REAL := 0.35; (* Pot 2 wave height positive warning deviation [mm] *)
    rAlarm_Wave2_Height_L_mm : REAL := -0.35; (* Pot 2 wave height negative warning deviation [mm] *)
    rAlarm_Wave2_Height_LL_mm : REAL := -0.60; (* Pot 2 wave height negative critical deviation [mm] *)
    rAlarm_Wave2_Height_Deadband_mm : REAL := 0.05; (* Pot 2 wave height alarm hysteresis deadband [mm] *)

    rAlarm_N2_Oxygen_HH_ppm : REAL := 35.0; (* Nitrogen tunnel critical high oxygen excursion [ppm] *)
    rAlarm_N2_Oxygen_H_ppm : REAL := 20.0; (* Nitrogen tunnel warning high oxygen excursion [ppm] *)
    rAlarm_N2_Oxygen_Deadband_ppm : REAL := 2.0; (* Nitrogen tunnel oxygen deadband hysteresis [ppm] *)

    rAlarm_Preheat_Temp_HH_degC : REAL := 155.0; (* PCB preheat critical over-temperature limit [deg C] *)
    rAlarm_Preheat_Temp_H_degC : REAL := 135.0; (* PCB preheat warning high temperature limit [deg C] *)
    rAlarm_Preheat_Temp_L_degC : REAL := 95.0; (* PCB preheat warning low temperature limit [deg C] *)
    rAlarm_Preheat_Temp_LL_degC : REAL := 80.0; (* PCB preheat critical low soak abort limit [deg C] *)
    rAlarm_Preheat_Temp_Deadband_degC : REAL := 3.0; (* PCB preheat alarm deadband hysteresis [deg C] *)

    rAlarm_Flux_Pressure_HH_bar : REAL := 2.40; (* Drop-jet fluid manifold critical over-pressure [bar] *)
    rAlarm_Flux_Pressure_H_bar : REAL := 2.10; (* Drop-jet fluid manifold warning high pressure [bar] *)
    rAlarm_Flux_Pressure_L_bar : REAL := 1.60; (* Drop-jet fluid manifold warning low pressure [bar] *)
    rAlarm_Flux_Pressure_LL_bar : REAL := 1.30; (* Drop-jet fluid manifold critical starvation pressure [bar] *)
    rAlarm_Flux_Pressure_Deadband_bar : REAL := 0.05; (* Drop-jet pressure deadband hysteresis [bar] *)

    (* Alarm Channel 1 Variables *)
    bAlarm_RawCondition_Ch1 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch1 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch1 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch1 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch1 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch1 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 2 Variables *)
    bAlarm_RawCondition_Ch2 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch2 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch2 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch2 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch2 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch2 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 3 Variables *)
    bAlarm_RawCondition_Ch3 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch3 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch3 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch3 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch3 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch3 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 4 Variables *)
    bAlarm_RawCondition_Ch4 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch4 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch4 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch4 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch4 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch4 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 5 Variables *)
    bAlarm_RawCondition_Ch5 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch5 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch5 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch5 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch5 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch5 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 6 Variables *)
    bAlarm_RawCondition_Ch6 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch6 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch6 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch6 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch6 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch6 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 7 Variables *)
    bAlarm_RawCondition_Ch7 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch7 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch7 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch7 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch7 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch7 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 8 Variables *)
    bAlarm_RawCondition_Ch8 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch8 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch8 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch8 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch8 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch8 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 9 Variables *)
    bAlarm_RawCondition_Ch9 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch9 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch9 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch9 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch9 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch9 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 10 Variables *)
    bAlarm_RawCondition_Ch10 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch10 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch10 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch10 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch10 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch10 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 11 Variables *)
    bAlarm_RawCondition_Ch11 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch11 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch11 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch11 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch11 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch11 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 12 Variables *)
    bAlarm_RawCondition_Ch12 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch12 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch12 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch12 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch12 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch12 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 13 Variables *)
    bAlarm_RawCondition_Ch13 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch13 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch13 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch13 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch13 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch13 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 14 Variables *)
    bAlarm_RawCondition_Ch14 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch14 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch14 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch14 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch14 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch14 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 15 Variables *)
    bAlarm_RawCondition_Ch15 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch15 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch15 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch15 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch15 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch15 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 16 Variables *)
    bAlarm_RawCondition_Ch16 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch16 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch16 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch16 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch16 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch16 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 17 Variables *)
    bAlarm_RawCondition_Ch17 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch17 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch17 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch17 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch17 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch17 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 18 Variables *)
    bAlarm_RawCondition_Ch18 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch18 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch18 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch18 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch18 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch18 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 19 Variables *)
    bAlarm_RawCondition_Ch19 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch19 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch19 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch19 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch19 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch19 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 20 Variables *)
    bAlarm_RawCondition_Ch20 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch20 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch20 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch20 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch20 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch20 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 21 Variables *)
    bAlarm_RawCondition_Ch21 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch21 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch21 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch21 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch21 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch21 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 22 Variables *)
    bAlarm_RawCondition_Ch22 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch22 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch22 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch22 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch22 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch22 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 23 Variables *)
    bAlarm_RawCondition_Ch23 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch23 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch23 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch23 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch23 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch23 : BOOL := FALSE; (* Individual channel acknowledge pulse *)
    (* Alarm Channel 24 Variables *)
    bAlarm_RawCondition_Ch24 : BOOL := FALSE; (* Active trip condition prior to debounce *)
    rAlarm_OnDebounceTimer_Ch24 : REAL := 0.0; (* Accumulated ON debounce delay timer [s] *)
    rAlarm_OffDebounceTimer_Ch24 : REAL := 0.0; (* Accumulated OFF dropout debounce delay timer [s] *)
    bAlarm_DebouncedActive_Ch24 : BOOL := FALSE; (* Filtered active alarm state *)
    bAlarm_Latched_Ch24 : BOOL := FALSE; (* Latching alarm memory pending operator acknowledge *)
    bAlarm_AcknowledgeCmd_Ch24 : BOOL := FALSE; (* Individual channel acknowledge pulse *)

    (* ================================================================================================================ *)
    (* INTERNAL ARCHITECTURE SECTION 6: ISO 13849-1 CATEGORY 4 PL e SAFETY SYSTEM TIMERS & COILS                        *)
    (* ================================================================================================================ *)
    rSafety_EStop_DiscrepancyTimer_s : REAL := 0.0; (* Dual-channel discrepancy accumulation timer [s] *)
    bSafety_DualChannelHealthy_EStop : BOOL := TRUE; (* Evaluated dual-channel hardware health [boolean] *)
    bSafety_ChannelDiscrepancyFault_EStop : BOOL := FALSE; (* Channel timing discrepancy fault latched [boolean] *)
    rSafety_FrontDoor_DiscrepancyTimer_s : REAL := 0.0; (* Dual-channel discrepancy accumulation timer [s] *)
    bSafety_DualChannelHealthy_FrontDoor : BOOL := TRUE; (* Evaluated dual-channel hardware health [boolean] *)
    bSafety_ChannelDiscrepancyFault_FrontDoor : BOOL := FALSE; (* Channel timing discrepancy fault latched [boolean] *)
    rSafety_RearDoor_DiscrepancyTimer_s : REAL := 0.0; (* Dual-channel discrepancy accumulation timer [s] *)
    bSafety_DualChannelHealthy_RearDoor : BOOL := TRUE; (* Evaluated dual-channel hardware health [boolean] *)
    bSafety_ChannelDiscrepancyFault_RearDoor : BOOL := FALSE; (* Channel timing discrepancy fault latched [boolean] *)
    rSafety_N2Overpres_DiscrepancyTimer_s : REAL := 0.0; (* Dual-channel discrepancy accumulation timer [s] *)
    bSafety_DualChannelHealthy_N2Overpres : BOOL := TRUE; (* Evaluated dual-channel hardware health [boolean] *)
    bSafety_ChannelDiscrepancyFault_N2Overpres : BOOL := FALSE; (* Channel timing discrepancy fault latched [boolean] *)
    rSafety_ExhaustAir_DiscrepancyTimer_s : REAL := 0.0; (* Dual-channel discrepancy accumulation timer [s] *)
    bSafety_DualChannelHealthy_ExhaustAir : BOOL := TRUE; (* Evaluated dual-channel hardware health [boolean] *)
    bSafety_ChannelDiscrepancyFault_ExhaustAir : BOOL := FALSE; (* Channel timing discrepancy fault latched [boolean] *)
    rSafety_PotDrop_DiscrepancyTimer_s : REAL := 0.0; (* Dual-channel discrepancy accumulation timer [s] *)
    bSafety_DualChannelHealthy_PotDrop : BOOL := TRUE; (* Evaluated dual-channel hardware health [boolean] *)
    bSafety_ChannelDiscrepancyFault_PotDrop : BOOL := FALSE; (* Channel timing discrepancy fault latched [boolean] *)
    rSafety_ServoSTO_DiscrepancyTimer_s : REAL := 0.0; (* Dual-channel discrepancy accumulation timer [s] *)
    bSafety_DualChannelHealthy_ServoSTO : BOOL := TRUE; (* Evaluated dual-channel hardware health [boolean] *)
    bSafety_ChannelDiscrepancyFault_ServoSTO : BOOL := FALSE; (* Channel timing discrepancy fault latched [boolean] *)
    rSafety_HeaterEDM_DiscrepancyTimer_s : REAL := 0.0; (* Dual-channel discrepancy accumulation timer [s] *)
    bSafety_DualChannelHealthy_HeaterEDM : BOOL := TRUE; (* Evaluated dual-channel hardware health [boolean] *)
    bSafety_ChannelDiscrepancyFault_HeaterEDM : BOOL := FALSE; (* Channel timing discrepancy fault latched [boolean] *)
    bSafety_Cat4_PLe_Tripped : BOOL := FALSE; (* Master safety interlock trip status *)
    bSafety_EDM_FailureLatched : BOOL := FALSE; (* External Device Monitoring contactor weld latch *)

    (* ================================================================================================================ *)
    (* INTERNAL ARCHITECTURE SECTION 7: ROLLING 50-BOARD STATISTICAL PROCESS CONTROL (SPC) BUFFERS                      *)
    (* ================================================================================================================ *)
    iSPC_RingBufferIndex : INT := 0; (* Current circular FIFO pointer for 50-board sample history *)
    bSPC_BufferPrimedFull : BOOL := FALSE; (* Ring buffer contains >= 50 valid production boards *)
    udiSPC_TotalSampleCount : UDINT := 0; (* Running total sample count for Welford algorithm *)
    rSPC_WaveHeight_Buffer : ARRAY[0..49] OF REAL; (* FIFO buffer of solder wave height measurements [mm] *)
    rSPC_Pot1Temp_Buffer : ARRAY[0..49] OF REAL; (* FIFO buffer of Pot 1 temperature measurements [deg C] *)
    rSPC_PreheatTemp_Buffer : ARRAY[0..49] OF REAL; (* FIFO buffer of PCB preheat soak measurements [deg C] *)
    rSPC_NitrogenO2_Buffer : ARRAY[0..49] OF REAL; (* FIFO buffer of residual oxygen measurements [ppm] *)
    rSPC_WaveHeight_Mean : REAL := 0.0; (* Rolling sample mean of solder wave height [mm] *)
    rSPC_WaveHeight_Variance : REAL := 0.0; (* Rolling sample variance of solder wave height [mm2] *)
    rSPC_WaveHeight_StdDev : REAL := 0.0; (* Rolling sample standard deviation [mm] *)
    rSPC_Pot1Temp_Mean : REAL := 0.0; (* Rolling sample mean of Pot 1 temperature [deg C] *)
    rSPC_Pot1Temp_Variance : REAL := 0.0; (* Rolling sample variance of Pot 1 temperature [(deg C)2] *)
    rSPC_Pot1Temp_StdDev : REAL := 0.0; (* Rolling sample standard deviation [deg C] *)
    rSPC_PreheatTemp_Mean : REAL := 0.0; (* Rolling sample mean of PCB preheat temperature [deg C] *)
    rSPC_PreheatTemp_Variance : REAL := 0.0; (* Rolling sample variance of PCB preheat temperature [(deg C)2] *)
    rSPC_PreheatTemp_StdDev : REAL := 0.0; (* Rolling sample standard deviation [deg C] *)
    rSPC_NitrogenO2_Mean : REAL := 0.0; (* Rolling sample mean of residual oxygen [ppm] *)
    rSPC_NitrogenO2_Variance : REAL := 0.0; (* Rolling sample variance of residual oxygen [ppm2] *)
    rSPC_NitrogenO2_StdDev : REAL := 0.0; (* Rolling sample standard deviation [ppm] *)
    dwTmpWord : DWORD := 16#00000000; (* Temporary accumulator register for bit packing *)
    iLoopIdx : INT := 0; (* General purpose iteration loop counter *)
    rWelfordM2 : REAL := 0.0; (* Welford algorithm sum of squared differences accumulator *)
    rDiffDelta : REAL := 0.0; (* Welford step difference term *)
    rDiffDelta2 : REAL := 0.0; (* Welford second difference term *)
END_VAR

(* ==================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)
(* ==================================================================================================================== *)
(* Deterministic 2oo3 Triple Modular Redundancy (TMR) arbitration executing across 7 critical sensor triads:            *)
(*   Triad 1: Solder Pot 1 SAC305 Molten Bath Temperature Thermocouples [deg C]                                         *)
(*   Triad 2: Solder Pot 2 SN100C Molten Bath Temperature Thermocouples [deg C]                                         *)
(*   Triad 3: Pot 1 Solder Wave Dynamic Height Laser Triangulation Sensors [mm]                                         *)
(*   Triad 4: Pot 2 Solder Wave Dynamic Height Laser Triangulation Sensors [mm]                                         *)
(*   Triad 5: High-Purity Heated Nitrogen Inerting Tunnel Zirconia Residual Oxygen Analyzers [ppm]                      *)
(*   Triad 6: Bottom-Side IR PCB Pre-Heating Closed-Loop Pyrometers [deg C]                                             *)
(*   Triad 7: Micro-Fluxing Fluid Manifold Pressure Transducers [bar]                                                   *)
(* ==================================================================================================================== *)

(* -------------------------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SENSOR ARBITRATION: POT 1 SAC305 SOLDER POT MOLTEN BATH TEMPERATURE [deg C] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Channel Plausibility Range & Hardware Diagnostic Qualification *)
IF (rTMR_Pot1_Temp_ChA < 150.0) OR (rTMR_Pot1_Temp_ChA > 350.0) THEN bTMR_Pot1_Temp_Valid_ChA := FALSE; END_IF;
IF (rTMR_Pot1_Temp_ChB < 150.0) OR (rTMR_Pot1_Temp_ChB > 350.0) THEN bTMR_Pot1_Temp_Valid_ChB := FALSE; END_IF;
IF (rTMR_Pot1_Temp_ChC < 150.0) OR (rTMR_Pot1_Temp_ChC > 350.0) THEN bTMR_Pot1_Temp_Valid_ChC := FALSE; END_IF;

(* Step 2: Inter-Channel Absolute Discrepancy Evaluation *)
IF (bTMR_Pot1_Temp_Valid_ChA AND bTMR_Pot1_Temp_Valid_ChB) THEN
    rTMR_Pot1_DiffAB := ABS(rTMR_Pot1_Temp_ChA - rTMR_Pot1_Temp_ChB);
    bTMR_Pot1_PairAB_Ok := (rTMR_Pot1_DiffAB <= 4.50);
ELSE
    rTMR_Pot1_DiffAB := 999.9;
    bTMR_Pot1_PairAB_Ok := FALSE;
END_IF;

IF (bTMR_Pot1_Temp_Valid_ChB AND bTMR_Pot1_Temp_Valid_ChC) THEN
    rTMR_Pot1_DiffBC := ABS(rTMR_Pot1_Temp_ChB - rTMR_Pot1_Temp_ChC);
    bTMR_Pot1_PairBC_Ok := (rTMR_Pot1_DiffBC <= 4.50);
ELSE
    rTMR_Pot1_DiffBC := 999.9;
    bTMR_Pot1_PairBC_Ok := FALSE;
END_IF;

IF (bTMR_Pot1_Temp_Valid_ChC AND bTMR_Pot1_Temp_Valid_ChA) THEN
    rTMR_Pot1_DiffCA := ABS(rTMR_Pot1_Temp_ChC - rTMR_Pot1_Temp_ChA);
    bTMR_Pot1_PairCA_Ok := (rTMR_Pot1_DiffCA <= 4.50);
ELSE
    rTMR_Pot1_DiffCA := 999.9;
    bTMR_Pot1_PairCA_Ok := FALSE;
END_IF;

(* Step 3: 2oo3 Median Voting & Bumpless Degradation Hierarchy *)
IF (bTMR_Pot1_Temp_Valid_ChA AND bTMR_Pot1_Temp_Valid_ChB AND bTMR_Pot1_Temp_Valid_ChC) THEN
    IF (bTMR_Pot1_PairAB_Ok AND bTMR_Pot1_PairBC_Ok AND bTMR_Pot1_PairCA_Ok) THEN
        (* Full 3oo3 Concordance: Select Mid-Value Median *)
        IF ((rTMR_Pot1_Temp_ChA >= rTMR_Pot1_Temp_ChB AND rTMR_Pot1_Temp_ChA <= rTMR_Pot1_Temp_ChC) OR (rTMR_Pot1_Temp_ChA >= rTMR_Pot1_Temp_ChC AND rTMR_Pot1_Temp_ChA <= rTMR_Pot1_Temp_ChB)) THEN
            rVoted_Pot1_Temperature_degC := rTMR_Pot1_Temp_ChA;
        ELSIF ((rTMR_Pot1_Temp_ChB >= rTMR_Pot1_Temp_ChA AND rTMR_Pot1_Temp_ChB <= rTMR_Pot1_Temp_ChC) OR (rTMR_Pot1_Temp_ChB >= rTMR_Pot1_Temp_ChC AND rTMR_Pot1_Temp_ChB <= rTMR_Pot1_Temp_ChA)) THEN
            rVoted_Pot1_Temperature_degC := rTMR_Pot1_Temp_ChB;
        ELSE
            rVoted_Pot1_Temperature_degC := rTMR_Pot1_Temp_ChC;
        END_IF;
        iPot1_DegradedModeState := 3; (* Mode 3: 3oo3 Fully Redundant Healthy *)
        rTMR_Pot1_DiscrepTimer_s := 0.0;
    ELSIF (bTMR_Pot1_PairAB_Ok) THEN
        (* Channel C Discrepant: Degrade to 2oo3 Pair AB Mean *)
        rVoted_Pot1_Temperature_degC := (rTMR_Pot1_Temp_ChA + rTMR_Pot1_Temp_ChB) / 2.0;
        iPot1_DegradedModeState := 2; (* Mode 2: Degraded 2oo3 *)
        rTMR_Pot1_DiscrepTimer_s := rTMR_Pot1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_Pot1_PairBC_Ok) THEN
        (* Channel A Discrepant: Degrade to 2oo3 Pair BC Mean *)
        rVoted_Pot1_Temperature_degC := (rTMR_Pot1_Temp_ChB + rTMR_Pot1_Temp_ChC) / 2.0;
        iPot1_DegradedModeState := 2;
        rTMR_Pot1_DiscrepTimer_s := rTMR_Pot1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_Pot1_PairCA_Ok) THEN
        (* Channel B Discrepant: Degrade to 2oo3 Pair CA Mean *)
        rVoted_Pot1_Temperature_degC := (rTMR_Pot1_Temp_ChC + rTMR_Pot1_Temp_ChA) / 2.0;
        iPot1_DegradedModeState := 2;
        rTMR_Pot1_DiscrepTimer_s := rTMR_Pot1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSE
        (* All Pairs Disagree: Triad Complete Discrepancy *)
        rTMR_Pot1_DiscrepTimer_s := rTMR_Pot1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Pot1_DiscrepTimer_s >= 1.200) THEN
            rVoted_Pot1_Temperature_degC := 285.0; (* Failsafe trip setpoint *)
            iPot1_DegradedModeState := 0; (* Mode 0: Failsafe Tripped *)
        ELSE
            rVoted_Pot1_Temperature_degC := (rTMR_Pot1_Temp_ChA + rTMR_Pot1_Temp_ChB + rTMR_Pot1_Temp_ChC) / 3.0; (* Hold provisional average *)
            iPot1_DegradedModeState := 2;
        END_IF;
    END_IF;
ELSIF (bTMR_Pot1_Temp_Valid_ChA AND bTMR_Pot1_Temp_Valid_ChB) THEN
    (* Only ChA and ChB Valid: 1oo2 Redundancy *)
    IF (bTMR_Pot1_PairAB_Ok) THEN
        rVoted_Pot1_Temperature_degC := (rTMR_Pot1_Temp_ChA + rTMR_Pot1_Temp_ChB) / 2.0;
        iPot1_DegradedModeState := 2;
    ELSE
        rTMR_Pot1_DiscrepTimer_s := rTMR_Pot1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Pot1_DiscrepTimer_s >= 1.200) THEN
            rVoted_Pot1_Temperature_degC := 285.0;
            iPot1_DegradedModeState := 0;
        ELSE
            rVoted_Pot1_Temperature_degC := rTMR_Pot1_Temp_ChA;
            iPot1_DegradedModeState := 1; (* Simplex ChA *)
        END_IF;
    END_IF;
ELSIF (bTMR_Pot1_Temp_Valid_ChB AND bTMR_Pot1_Temp_Valid_ChC) THEN
    IF (bTMR_Pot1_PairBC_Ok) THEN
        rVoted_Pot1_Temperature_degC := (rTMR_Pot1_Temp_ChB + rTMR_Pot1_Temp_ChC) / 2.0;
        iPot1_DegradedModeState := 2;
    ELSE
        rTMR_Pot1_DiscrepTimer_s := rTMR_Pot1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Pot1_DiscrepTimer_s >= 1.200) THEN
            rVoted_Pot1_Temperature_degC := 285.0;
            iPot1_DegradedModeState := 0;
        ELSE
            rVoted_Pot1_Temperature_degC := rTMR_Pot1_Temp_ChB;
            iPot1_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_Pot1_Temp_Valid_ChC AND bTMR_Pot1_Temp_Valid_ChA) THEN
    IF (bTMR_Pot1_PairCA_Ok) THEN
        rVoted_Pot1_Temperature_degC := (rTMR_Pot1_Temp_ChC + rTMR_Pot1_Temp_ChA) / 2.0;
        iPot1_DegradedModeState := 2;
    ELSE
        rTMR_Pot1_DiscrepTimer_s := rTMR_Pot1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Pot1_DiscrepTimer_s >= 1.200) THEN
            rVoted_Pot1_Temperature_degC := 285.0;
            iPot1_DegradedModeState := 0;
        ELSE
            rVoted_Pot1_Temperature_degC := rTMR_Pot1_Temp_ChC;
            iPot1_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_Pot1_Temp_Valid_ChA) THEN
    rVoted_Pot1_Temperature_degC := rTMR_Pot1_Temp_ChA; iPot1_DegradedModeState := 1;
ELSIF (bTMR_Pot1_Temp_Valid_ChB) THEN
    rVoted_Pot1_Temperature_degC := rTMR_Pot1_Temp_ChB; iPot1_DegradedModeState := 1;
ELSIF (bTMR_Pot1_Temp_Valid_ChC) THEN
    rVoted_Pot1_Temperature_degC := rTMR_Pot1_Temp_ChC; iPot1_DegradedModeState := 1;
ELSE
    rVoted_Pot1_Temperature_degC := 285.0; iPot1_DegradedModeState := 0; (* Zero valid channels *)
END_IF;

(* Step 4: Actuator-Safe Dynamic Slew Rate Clamping *)
IF (rVoted_Pot1_Temperature_degC - rPot1_PrevVotedVal > (25.0 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_Pot1_Temperature_degC := rPot1_PrevVotedVal + (25.0 * (rControllerScanPeriodMs / 1000.0));
ELSIF (rVoted_Pot1_Temperature_degC - rPot1_PrevVotedVal < (-25.0 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_Pot1_Temperature_degC := rPot1_PrevVotedVal - (25.0 * (rControllerScanPeriodMs / 1000.0));
END_IF;
rPot1_PrevVotedVal := rVoted_Pot1_Temperature_degC;

(* Step 5: First-Order Exponential Smoothing Filter *)
rPot1_VotedFiltered := (0.080 * rVoted_Pot1_Temperature_degC) + ((1.0 - 0.080) * rPot1_VotedFiltered);
rVoted_Pot1_Temperature_degC := rPot1_VotedFiltered;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SENSOR ARBITRATION: POT 2 SN100C SOLDER POT MOLTEN BATH TEMPERATURE [deg C] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Channel Plausibility Range & Hardware Diagnostic Qualification *)
IF (rTMR_Pot2_Temp_ChA < 150.0) OR (rTMR_Pot2_Temp_ChA > 350.0) THEN bTMR_Pot2_Temp_Valid_ChA := FALSE; END_IF;
IF (rTMR_Pot2_Temp_ChB < 150.0) OR (rTMR_Pot2_Temp_ChB > 350.0) THEN bTMR_Pot2_Temp_Valid_ChB := FALSE; END_IF;
IF (rTMR_Pot2_Temp_ChC < 150.0) OR (rTMR_Pot2_Temp_ChC > 350.0) THEN bTMR_Pot2_Temp_Valid_ChC := FALSE; END_IF;

(* Step 2: Inter-Channel Absolute Discrepancy Evaluation *)
IF (bTMR_Pot2_Temp_Valid_ChA AND bTMR_Pot2_Temp_Valid_ChB) THEN
    rTMR_Pot2_DiffAB := ABS(rTMR_Pot2_Temp_ChA - rTMR_Pot2_Temp_ChB);
    bTMR_Pot2_PairAB_Ok := (rTMR_Pot2_DiffAB <= 4.50);
ELSE
    rTMR_Pot2_DiffAB := 999.9;
    bTMR_Pot2_PairAB_Ok := FALSE;
END_IF;

IF (bTMR_Pot2_Temp_Valid_ChB AND bTMR_Pot2_Temp_Valid_ChC) THEN
    rTMR_Pot2_DiffBC := ABS(rTMR_Pot2_Temp_ChB - rTMR_Pot2_Temp_ChC);
    bTMR_Pot2_PairBC_Ok := (rTMR_Pot2_DiffBC <= 4.50);
ELSE
    rTMR_Pot2_DiffBC := 999.9;
    bTMR_Pot2_PairBC_Ok := FALSE;
END_IF;

IF (bTMR_Pot2_Temp_Valid_ChC AND bTMR_Pot2_Temp_Valid_ChA) THEN
    rTMR_Pot2_DiffCA := ABS(rTMR_Pot2_Temp_ChC - rTMR_Pot2_Temp_ChA);
    bTMR_Pot2_PairCA_Ok := (rTMR_Pot2_DiffCA <= 4.50);
ELSE
    rTMR_Pot2_DiffCA := 999.9;
    bTMR_Pot2_PairCA_Ok := FALSE;
END_IF;

(* Step 3: 2oo3 Median Voting & Bumpless Degradation Hierarchy *)
IF (bTMR_Pot2_Temp_Valid_ChA AND bTMR_Pot2_Temp_Valid_ChB AND bTMR_Pot2_Temp_Valid_ChC) THEN
    IF (bTMR_Pot2_PairAB_Ok AND bTMR_Pot2_PairBC_Ok AND bTMR_Pot2_PairCA_Ok) THEN
        (* Full 3oo3 Concordance: Select Mid-Value Median *)
        IF ((rTMR_Pot2_Temp_ChA >= rTMR_Pot2_Temp_ChB AND rTMR_Pot2_Temp_ChA <= rTMR_Pot2_Temp_ChC) OR (rTMR_Pot2_Temp_ChA >= rTMR_Pot2_Temp_ChC AND rTMR_Pot2_Temp_ChA <= rTMR_Pot2_Temp_ChB)) THEN
            rVoted_Pot2_Temperature_degC := rTMR_Pot2_Temp_ChA;
        ELSIF ((rTMR_Pot2_Temp_ChB >= rTMR_Pot2_Temp_ChA AND rTMR_Pot2_Temp_ChB <= rTMR_Pot2_Temp_ChC) OR (rTMR_Pot2_Temp_ChB >= rTMR_Pot2_Temp_ChC AND rTMR_Pot2_Temp_ChB <= rTMR_Pot2_Temp_ChA)) THEN
            rVoted_Pot2_Temperature_degC := rTMR_Pot2_Temp_ChB;
        ELSE
            rVoted_Pot2_Temperature_degC := rTMR_Pot2_Temp_ChC;
        END_IF;
        iPot2_DegradedModeState := 3; (* Mode 3: 3oo3 Fully Redundant Healthy *)
        rTMR_Pot2_DiscrepTimer_s := 0.0;
    ELSIF (bTMR_Pot2_PairAB_Ok) THEN
        (* Channel C Discrepant: Degrade to 2oo3 Pair AB Mean *)
        rVoted_Pot2_Temperature_degC := (rTMR_Pot2_Temp_ChA + rTMR_Pot2_Temp_ChB) / 2.0;
        iPot2_DegradedModeState := 2; (* Mode 2: Degraded 2oo3 *)
        rTMR_Pot2_DiscrepTimer_s := rTMR_Pot2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_Pot2_PairBC_Ok) THEN
        (* Channel A Discrepant: Degrade to 2oo3 Pair BC Mean *)
        rVoted_Pot2_Temperature_degC := (rTMR_Pot2_Temp_ChB + rTMR_Pot2_Temp_ChC) / 2.0;
        iPot2_DegradedModeState := 2;
        rTMR_Pot2_DiscrepTimer_s := rTMR_Pot2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_Pot2_PairCA_Ok) THEN
        (* Channel B Discrepant: Degrade to 2oo3 Pair CA Mean *)
        rVoted_Pot2_Temperature_degC := (rTMR_Pot2_Temp_ChC + rTMR_Pot2_Temp_ChA) / 2.0;
        iPot2_DegradedModeState := 2;
        rTMR_Pot2_DiscrepTimer_s := rTMR_Pot2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSE
        (* All Pairs Disagree: Triad Complete Discrepancy *)
        rTMR_Pot2_DiscrepTimer_s := rTMR_Pot2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Pot2_DiscrepTimer_s >= 1.200) THEN
            rVoted_Pot2_Temperature_degC := 275.0; (* Failsafe trip setpoint *)
            iPot2_DegradedModeState := 0; (* Mode 0: Failsafe Tripped *)
        ELSE
            rVoted_Pot2_Temperature_degC := (rTMR_Pot2_Temp_ChA + rTMR_Pot2_Temp_ChB + rTMR_Pot2_Temp_ChC) / 3.0; (* Hold provisional average *)
            iPot2_DegradedModeState := 2;
        END_IF;
    END_IF;
ELSIF (bTMR_Pot2_Temp_Valid_ChA AND bTMR_Pot2_Temp_Valid_ChB) THEN
    (* Only ChA and ChB Valid: 1oo2 Redundancy *)
    IF (bTMR_Pot2_PairAB_Ok) THEN
        rVoted_Pot2_Temperature_degC := (rTMR_Pot2_Temp_ChA + rTMR_Pot2_Temp_ChB) / 2.0;
        iPot2_DegradedModeState := 2;
    ELSE
        rTMR_Pot2_DiscrepTimer_s := rTMR_Pot2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Pot2_DiscrepTimer_s >= 1.200) THEN
            rVoted_Pot2_Temperature_degC := 275.0;
            iPot2_DegradedModeState := 0;
        ELSE
            rVoted_Pot2_Temperature_degC := rTMR_Pot2_Temp_ChA;
            iPot2_DegradedModeState := 1; (* Simplex ChA *)
        END_IF;
    END_IF;
ELSIF (bTMR_Pot2_Temp_Valid_ChB AND bTMR_Pot2_Temp_Valid_ChC) THEN
    IF (bTMR_Pot2_PairBC_Ok) THEN
        rVoted_Pot2_Temperature_degC := (rTMR_Pot2_Temp_ChB + rTMR_Pot2_Temp_ChC) / 2.0;
        iPot2_DegradedModeState := 2;
    ELSE
        rTMR_Pot2_DiscrepTimer_s := rTMR_Pot2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Pot2_DiscrepTimer_s >= 1.200) THEN
            rVoted_Pot2_Temperature_degC := 275.0;
            iPot2_DegradedModeState := 0;
        ELSE
            rVoted_Pot2_Temperature_degC := rTMR_Pot2_Temp_ChB;
            iPot2_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_Pot2_Temp_Valid_ChC AND bTMR_Pot2_Temp_Valid_ChA) THEN
    IF (bTMR_Pot2_PairCA_Ok) THEN
        rVoted_Pot2_Temperature_degC := (rTMR_Pot2_Temp_ChC + rTMR_Pot2_Temp_ChA) / 2.0;
        iPot2_DegradedModeState := 2;
    ELSE
        rTMR_Pot2_DiscrepTimer_s := rTMR_Pot2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Pot2_DiscrepTimer_s >= 1.200) THEN
            rVoted_Pot2_Temperature_degC := 275.0;
            iPot2_DegradedModeState := 0;
        ELSE
            rVoted_Pot2_Temperature_degC := rTMR_Pot2_Temp_ChC;
            iPot2_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_Pot2_Temp_Valid_ChA) THEN
    rVoted_Pot2_Temperature_degC := rTMR_Pot2_Temp_ChA; iPot2_DegradedModeState := 1;
ELSIF (bTMR_Pot2_Temp_Valid_ChB) THEN
    rVoted_Pot2_Temperature_degC := rTMR_Pot2_Temp_ChB; iPot2_DegradedModeState := 1;
ELSIF (bTMR_Pot2_Temp_Valid_ChC) THEN
    rVoted_Pot2_Temperature_degC := rTMR_Pot2_Temp_ChC; iPot2_DegradedModeState := 1;
ELSE
    rVoted_Pot2_Temperature_degC := 275.0; iPot2_DegradedModeState := 0; (* Zero valid channels *)
END_IF;

(* Step 4: Actuator-Safe Dynamic Slew Rate Clamping *)
IF (rVoted_Pot2_Temperature_degC - rPot2_PrevVotedVal > (25.0 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_Pot2_Temperature_degC := rPot2_PrevVotedVal + (25.0 * (rControllerScanPeriodMs / 1000.0));
ELSIF (rVoted_Pot2_Temperature_degC - rPot2_PrevVotedVal < (-25.0 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_Pot2_Temperature_degC := rPot2_PrevVotedVal - (25.0 * (rControllerScanPeriodMs / 1000.0));
END_IF;
rPot2_PrevVotedVal := rVoted_Pot2_Temperature_degC;

(* Step 5: First-Order Exponential Smoothing Filter *)
rPot2_VotedFiltered := (0.080 * rVoted_Pot2_Temperature_degC) + ((1.0 - 0.080) * rPot2_VotedFiltered);
rVoted_Pot2_Temperature_degC := rPot2_VotedFiltered;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SENSOR ARBITRATION: POT 1 SOLDER WAVE DYNAMIC HEIGHT LASER TRIANGULATION [mm] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Channel Plausibility Range & Hardware Diagnostic Qualification *)
IF (rTMR_Wave1_Height_ChA < 0.0) OR (rTMR_Wave1_Height_ChA > 10.0) THEN bTMR_Wave1_Height_Valid_ChA := FALSE; END_IF;
IF (rTMR_Wave1_Height_ChB < 0.0) OR (rTMR_Wave1_Height_ChB > 10.0) THEN bTMR_Wave1_Height_Valid_ChB := FALSE; END_IF;
IF (rTMR_Wave1_Height_ChC < 0.0) OR (rTMR_Wave1_Height_ChC > 10.0) THEN bTMR_Wave1_Height_Valid_ChC := FALSE; END_IF;

(* Step 2: Inter-Channel Absolute Discrepancy Evaluation *)
IF (bTMR_Wave1_Height_Valid_ChA AND bTMR_Wave1_Height_Valid_ChB) THEN
    rTMR_Wave1_DiffAB := ABS(rTMR_Wave1_Height_ChA - rTMR_Wave1_Height_ChB);
    bTMR_Wave1_PairAB_Ok := (rTMR_Wave1_DiffAB <= 0.15);
ELSE
    rTMR_Wave1_DiffAB := 999.9;
    bTMR_Wave1_PairAB_Ok := FALSE;
END_IF;

IF (bTMR_Wave1_Height_Valid_ChB AND bTMR_Wave1_Height_Valid_ChC) THEN
    rTMR_Wave1_DiffBC := ABS(rTMR_Wave1_Height_ChB - rTMR_Wave1_Height_ChC);
    bTMR_Wave1_PairBC_Ok := (rTMR_Wave1_DiffBC <= 0.15);
ELSE
    rTMR_Wave1_DiffBC := 999.9;
    bTMR_Wave1_PairBC_Ok := FALSE;
END_IF;

IF (bTMR_Wave1_Height_Valid_ChC AND bTMR_Wave1_Height_Valid_ChA) THEN
    rTMR_Wave1_DiffCA := ABS(rTMR_Wave1_Height_ChC - rTMR_Wave1_Height_ChA);
    bTMR_Wave1_PairCA_Ok := (rTMR_Wave1_DiffCA <= 0.15);
ELSE
    rTMR_Wave1_DiffCA := 999.9;
    bTMR_Wave1_PairCA_Ok := FALSE;
END_IF;

(* Step 3: 2oo3 Median Voting & Bumpless Degradation Hierarchy *)
IF (bTMR_Wave1_Height_Valid_ChA AND bTMR_Wave1_Height_Valid_ChB AND bTMR_Wave1_Height_Valid_ChC) THEN
    IF (bTMR_Wave1_PairAB_Ok AND bTMR_Wave1_PairBC_Ok AND bTMR_Wave1_PairCA_Ok) THEN
        (* Full 3oo3 Concordance: Select Mid-Value Median *)
        IF ((rTMR_Wave1_Height_ChA >= rTMR_Wave1_Height_ChB AND rTMR_Wave1_Height_ChA <= rTMR_Wave1_Height_ChC) OR (rTMR_Wave1_Height_ChA >= rTMR_Wave1_Height_ChC AND rTMR_Wave1_Height_ChA <= rTMR_Wave1_Height_ChB)) THEN
            rVoted_Wave1_Height_mm := rTMR_Wave1_Height_ChA;
        ELSIF ((rTMR_Wave1_Height_ChB >= rTMR_Wave1_Height_ChA AND rTMR_Wave1_Height_ChB <= rTMR_Wave1_Height_ChC) OR (rTMR_Wave1_Height_ChB >= rTMR_Wave1_Height_ChC AND rTMR_Wave1_Height_ChB <= rTMR_Wave1_Height_ChA)) THEN
            rVoted_Wave1_Height_mm := rTMR_Wave1_Height_ChB;
        ELSE
            rVoted_Wave1_Height_mm := rTMR_Wave1_Height_ChC;
        END_IF;
        iWave1_DegradedModeState := 3; (* Mode 3: 3oo3 Fully Redundant Healthy *)
        rTMR_Wave1_DiscrepTimer_s := 0.0;
    ELSIF (bTMR_Wave1_PairAB_Ok) THEN
        (* Channel C Discrepant: Degrade to 2oo3 Pair AB Mean *)
        rVoted_Wave1_Height_mm := (rTMR_Wave1_Height_ChA + rTMR_Wave1_Height_ChB) / 2.0;
        iWave1_DegradedModeState := 2; (* Mode 2: Degraded 2oo3 *)
        rTMR_Wave1_DiscrepTimer_s := rTMR_Wave1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_Wave1_PairBC_Ok) THEN
        (* Channel A Discrepant: Degrade to 2oo3 Pair BC Mean *)
        rVoted_Wave1_Height_mm := (rTMR_Wave1_Height_ChB + rTMR_Wave1_Height_ChC) / 2.0;
        iWave1_DegradedModeState := 2;
        rTMR_Wave1_DiscrepTimer_s := rTMR_Wave1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_Wave1_PairCA_Ok) THEN
        (* Channel B Discrepant: Degrade to 2oo3 Pair CA Mean *)
        rVoted_Wave1_Height_mm := (rTMR_Wave1_Height_ChC + rTMR_Wave1_Height_ChA) / 2.0;
        iWave1_DegradedModeState := 2;
        rTMR_Wave1_DiscrepTimer_s := rTMR_Wave1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSE
        (* All Pairs Disagree: Triad Complete Discrepancy *)
        rTMR_Wave1_DiscrepTimer_s := rTMR_Wave1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Wave1_DiscrepTimer_s >= 0.350) THEN
            rVoted_Wave1_Height_mm := 3.50; (* Failsafe trip setpoint *)
            iWave1_DegradedModeState := 0; (* Mode 0: Failsafe Tripped *)
        ELSE
            rVoted_Wave1_Height_mm := (rTMR_Wave1_Height_ChA + rTMR_Wave1_Height_ChB + rTMR_Wave1_Height_ChC) / 3.0; (* Hold provisional average *)
            iWave1_DegradedModeState := 2;
        END_IF;
    END_IF;
ELSIF (bTMR_Wave1_Height_Valid_ChA AND bTMR_Wave1_Height_Valid_ChB) THEN
    (* Only ChA and ChB Valid: 1oo2 Redundancy *)
    IF (bTMR_Wave1_PairAB_Ok) THEN
        rVoted_Wave1_Height_mm := (rTMR_Wave1_Height_ChA + rTMR_Wave1_Height_ChB) / 2.0;
        iWave1_DegradedModeState := 2;
    ELSE
        rTMR_Wave1_DiscrepTimer_s := rTMR_Wave1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Wave1_DiscrepTimer_s >= 0.350) THEN
            rVoted_Wave1_Height_mm := 3.50;
            iWave1_DegradedModeState := 0;
        ELSE
            rVoted_Wave1_Height_mm := rTMR_Wave1_Height_ChA;
            iWave1_DegradedModeState := 1; (* Simplex ChA *)
        END_IF;
    END_IF;
ELSIF (bTMR_Wave1_Height_Valid_ChB AND bTMR_Wave1_Height_Valid_ChC) THEN
    IF (bTMR_Wave1_PairBC_Ok) THEN
        rVoted_Wave1_Height_mm := (rTMR_Wave1_Height_ChB + rTMR_Wave1_Height_ChC) / 2.0;
        iWave1_DegradedModeState := 2;
    ELSE
        rTMR_Wave1_DiscrepTimer_s := rTMR_Wave1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Wave1_DiscrepTimer_s >= 0.350) THEN
            rVoted_Wave1_Height_mm := 3.50;
            iWave1_DegradedModeState := 0;
        ELSE
            rVoted_Wave1_Height_mm := rTMR_Wave1_Height_ChB;
            iWave1_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_Wave1_Height_Valid_ChC AND bTMR_Wave1_Height_Valid_ChA) THEN
    IF (bTMR_Wave1_PairCA_Ok) THEN
        rVoted_Wave1_Height_mm := (rTMR_Wave1_Height_ChC + rTMR_Wave1_Height_ChA) / 2.0;
        iWave1_DegradedModeState := 2;
    ELSE
        rTMR_Wave1_DiscrepTimer_s := rTMR_Wave1_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Wave1_DiscrepTimer_s >= 0.350) THEN
            rVoted_Wave1_Height_mm := 3.50;
            iWave1_DegradedModeState := 0;
        ELSE
            rVoted_Wave1_Height_mm := rTMR_Wave1_Height_ChC;
            iWave1_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_Wave1_Height_Valid_ChA) THEN
    rVoted_Wave1_Height_mm := rTMR_Wave1_Height_ChA; iWave1_DegradedModeState := 1;
ELSIF (bTMR_Wave1_Height_Valid_ChB) THEN
    rVoted_Wave1_Height_mm := rTMR_Wave1_Height_ChB; iWave1_DegradedModeState := 1;
ELSIF (bTMR_Wave1_Height_Valid_ChC) THEN
    rVoted_Wave1_Height_mm := rTMR_Wave1_Height_ChC; iWave1_DegradedModeState := 1;
ELSE
    rVoted_Wave1_Height_mm := 3.50; iWave1_DegradedModeState := 0; (* Zero valid channels *)
END_IF;

(* Step 4: Actuator-Safe Dynamic Slew Rate Clamping *)
IF (rVoted_Wave1_Height_mm - rWave1_PrevVotedVal > (5.0 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_Wave1_Height_mm := rWave1_PrevVotedVal + (5.0 * (rControllerScanPeriodMs / 1000.0));
ELSIF (rVoted_Wave1_Height_mm - rWave1_PrevVotedVal < (-5.0 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_Wave1_Height_mm := rWave1_PrevVotedVal - (5.0 * (rControllerScanPeriodMs / 1000.0));
END_IF;
rWave1_PrevVotedVal := rVoted_Wave1_Height_mm;

(* Step 5: First-Order Exponential Smoothing Filter *)
rWave1_VotedFiltered := (0.150 * rVoted_Wave1_Height_mm) + ((1.0 - 0.150) * rWave1_VotedFiltered);
rVoted_Wave1_Height_mm := rWave1_VotedFiltered;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SENSOR ARBITRATION: POT 2 SOLDER WAVE DYNAMIC HEIGHT LASER TRIANGULATION [mm] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Channel Plausibility Range & Hardware Diagnostic Qualification *)
IF (rTMR_Wave2_Height_ChA < 0.0) OR (rTMR_Wave2_Height_ChA > 10.0) THEN bTMR_Wave2_Height_Valid_ChA := FALSE; END_IF;
IF (rTMR_Wave2_Height_ChB < 0.0) OR (rTMR_Wave2_Height_ChB > 10.0) THEN bTMR_Wave2_Height_Valid_ChB := FALSE; END_IF;
IF (rTMR_Wave2_Height_ChC < 0.0) OR (rTMR_Wave2_Height_ChC > 10.0) THEN bTMR_Wave2_Height_Valid_ChC := FALSE; END_IF;

(* Step 2: Inter-Channel Absolute Discrepancy Evaluation *)
IF (bTMR_Wave2_Height_Valid_ChA AND bTMR_Wave2_Height_Valid_ChB) THEN
    rTMR_Wave2_DiffAB := ABS(rTMR_Wave2_Height_ChA - rTMR_Wave2_Height_ChB);
    bTMR_Wave2_PairAB_Ok := (rTMR_Wave2_DiffAB <= 0.15);
ELSE
    rTMR_Wave2_DiffAB := 999.9;
    bTMR_Wave2_PairAB_Ok := FALSE;
END_IF;

IF (bTMR_Wave2_Height_Valid_ChB AND bTMR_Wave2_Height_Valid_ChC) THEN
    rTMR_Wave2_DiffBC := ABS(rTMR_Wave2_Height_ChB - rTMR_Wave2_Height_ChC);
    bTMR_Wave2_PairBC_Ok := (rTMR_Wave2_DiffBC <= 0.15);
ELSE
    rTMR_Wave2_DiffBC := 999.9;
    bTMR_Wave2_PairBC_Ok := FALSE;
END_IF;

IF (bTMR_Wave2_Height_Valid_ChC AND bTMR_Wave2_Height_Valid_ChA) THEN
    rTMR_Wave2_DiffCA := ABS(rTMR_Wave2_Height_ChC - rTMR_Wave2_Height_ChA);
    bTMR_Wave2_PairCA_Ok := (rTMR_Wave2_DiffCA <= 0.15);
ELSE
    rTMR_Wave2_DiffCA := 999.9;
    bTMR_Wave2_PairCA_Ok := FALSE;
END_IF;

(* Step 3: 2oo3 Median Voting & Bumpless Degradation Hierarchy *)
IF (bTMR_Wave2_Height_Valid_ChA AND bTMR_Wave2_Height_Valid_ChB AND bTMR_Wave2_Height_Valid_ChC) THEN
    IF (bTMR_Wave2_PairAB_Ok AND bTMR_Wave2_PairBC_Ok AND bTMR_Wave2_PairCA_Ok) THEN
        (* Full 3oo3 Concordance: Select Mid-Value Median *)
        IF ((rTMR_Wave2_Height_ChA >= rTMR_Wave2_Height_ChB AND rTMR_Wave2_Height_ChA <= rTMR_Wave2_Height_ChC) OR (rTMR_Wave2_Height_ChA >= rTMR_Wave2_Height_ChC AND rTMR_Wave2_Height_ChA <= rTMR_Wave2_Height_ChB)) THEN
            rVoted_Wave2_Height_mm := rTMR_Wave2_Height_ChA;
        ELSIF ((rTMR_Wave2_Height_ChB >= rTMR_Wave2_Height_ChA AND rTMR_Wave2_Height_ChB <= rTMR_Wave2_Height_ChC) OR (rTMR_Wave2_Height_ChB >= rTMR_Wave2_Height_ChC AND rTMR_Wave2_Height_ChB <= rTMR_Wave2_Height_ChA)) THEN
            rVoted_Wave2_Height_mm := rTMR_Wave2_Height_ChB;
        ELSE
            rVoted_Wave2_Height_mm := rTMR_Wave2_Height_ChC;
        END_IF;
        iWave2_DegradedModeState := 3; (* Mode 3: 3oo3 Fully Redundant Healthy *)
        rTMR_Wave2_DiscrepTimer_s := 0.0;
    ELSIF (bTMR_Wave2_PairAB_Ok) THEN
        (* Channel C Discrepant: Degrade to 2oo3 Pair AB Mean *)
        rVoted_Wave2_Height_mm := (rTMR_Wave2_Height_ChA + rTMR_Wave2_Height_ChB) / 2.0;
        iWave2_DegradedModeState := 2; (* Mode 2: Degraded 2oo3 *)
        rTMR_Wave2_DiscrepTimer_s := rTMR_Wave2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_Wave2_PairBC_Ok) THEN
        (* Channel A Discrepant: Degrade to 2oo3 Pair BC Mean *)
        rVoted_Wave2_Height_mm := (rTMR_Wave2_Height_ChB + rTMR_Wave2_Height_ChC) / 2.0;
        iWave2_DegradedModeState := 2;
        rTMR_Wave2_DiscrepTimer_s := rTMR_Wave2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_Wave2_PairCA_Ok) THEN
        (* Channel B Discrepant: Degrade to 2oo3 Pair CA Mean *)
        rVoted_Wave2_Height_mm := (rTMR_Wave2_Height_ChC + rTMR_Wave2_Height_ChA) / 2.0;
        iWave2_DegradedModeState := 2;
        rTMR_Wave2_DiscrepTimer_s := rTMR_Wave2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSE
        (* All Pairs Disagree: Triad Complete Discrepancy *)
        rTMR_Wave2_DiscrepTimer_s := rTMR_Wave2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Wave2_DiscrepTimer_s >= 0.350) THEN
            rVoted_Wave2_Height_mm := 2.80; (* Failsafe trip setpoint *)
            iWave2_DegradedModeState := 0; (* Mode 0: Failsafe Tripped *)
        ELSE
            rVoted_Wave2_Height_mm := (rTMR_Wave2_Height_ChA + rTMR_Wave2_Height_ChB + rTMR_Wave2_Height_ChC) / 3.0; (* Hold provisional average *)
            iWave2_DegradedModeState := 2;
        END_IF;
    END_IF;
ELSIF (bTMR_Wave2_Height_Valid_ChA AND bTMR_Wave2_Height_Valid_ChB) THEN
    (* Only ChA and ChB Valid: 1oo2 Redundancy *)
    IF (bTMR_Wave2_PairAB_Ok) THEN
        rVoted_Wave2_Height_mm := (rTMR_Wave2_Height_ChA + rTMR_Wave2_Height_ChB) / 2.0;
        iWave2_DegradedModeState := 2;
    ELSE
        rTMR_Wave2_DiscrepTimer_s := rTMR_Wave2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Wave2_DiscrepTimer_s >= 0.350) THEN
            rVoted_Wave2_Height_mm := 2.80;
            iWave2_DegradedModeState := 0;
        ELSE
            rVoted_Wave2_Height_mm := rTMR_Wave2_Height_ChA;
            iWave2_DegradedModeState := 1; (* Simplex ChA *)
        END_IF;
    END_IF;
ELSIF (bTMR_Wave2_Height_Valid_ChB AND bTMR_Wave2_Height_Valid_ChC) THEN
    IF (bTMR_Wave2_PairBC_Ok) THEN
        rVoted_Wave2_Height_mm := (rTMR_Wave2_Height_ChB + rTMR_Wave2_Height_ChC) / 2.0;
        iWave2_DegradedModeState := 2;
    ELSE
        rTMR_Wave2_DiscrepTimer_s := rTMR_Wave2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Wave2_DiscrepTimer_s >= 0.350) THEN
            rVoted_Wave2_Height_mm := 2.80;
            iWave2_DegradedModeState := 0;
        ELSE
            rVoted_Wave2_Height_mm := rTMR_Wave2_Height_ChB;
            iWave2_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_Wave2_Height_Valid_ChC AND bTMR_Wave2_Height_Valid_ChA) THEN
    IF (bTMR_Wave2_PairCA_Ok) THEN
        rVoted_Wave2_Height_mm := (rTMR_Wave2_Height_ChC + rTMR_Wave2_Height_ChA) / 2.0;
        iWave2_DegradedModeState := 2;
    ELSE
        rTMR_Wave2_DiscrepTimer_s := rTMR_Wave2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Wave2_DiscrepTimer_s >= 0.350) THEN
            rVoted_Wave2_Height_mm := 2.80;
            iWave2_DegradedModeState := 0;
        ELSE
            rVoted_Wave2_Height_mm := rTMR_Wave2_Height_ChC;
            iWave2_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_Wave2_Height_Valid_ChA) THEN
    rVoted_Wave2_Height_mm := rTMR_Wave2_Height_ChA; iWave2_DegradedModeState := 1;
ELSIF (bTMR_Wave2_Height_Valid_ChB) THEN
    rVoted_Wave2_Height_mm := rTMR_Wave2_Height_ChB; iWave2_DegradedModeState := 1;
ELSIF (bTMR_Wave2_Height_Valid_ChC) THEN
    rVoted_Wave2_Height_mm := rTMR_Wave2_Height_ChC; iWave2_DegradedModeState := 1;
ELSE
    rVoted_Wave2_Height_mm := 2.80; iWave2_DegradedModeState := 0; (* Zero valid channels *)
END_IF;

(* Step 4: Actuator-Safe Dynamic Slew Rate Clamping *)
IF (rVoted_Wave2_Height_mm - rWave2_PrevVotedVal > (5.0 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_Wave2_Height_mm := rWave2_PrevVotedVal + (5.0 * (rControllerScanPeriodMs / 1000.0));
ELSIF (rVoted_Wave2_Height_mm - rWave2_PrevVotedVal < (-5.0 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_Wave2_Height_mm := rWave2_PrevVotedVal - (5.0 * (rControllerScanPeriodMs / 1000.0));
END_IF;
rWave2_PrevVotedVal := rVoted_Wave2_Height_mm;

(* Step 5: First-Order Exponential Smoothing Filter *)
rWave2_VotedFiltered := (0.150 * rVoted_Wave2_Height_mm) + ((1.0 - 0.150) * rWave2_VotedFiltered);
rVoted_Wave2_Height_mm := rWave2_VotedFiltered;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SENSOR ARBITRATION: NITROGEN INERTING TUNNEL RESIDUAL OXYGEN CONCENTRATION [ppm] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Channel Plausibility Range & Hardware Diagnostic Qualification *)
IF (rTMR_N2_Oxygen_ChA < 0.0) OR (rTMR_N2_Oxygen_ChA > 100.0) THEN bTMR_N2_Oxygen_Valid_ChA := FALSE; END_IF;
IF (rTMR_N2_Oxygen_ChB < 0.0) OR (rTMR_N2_Oxygen_ChB > 100.0) THEN bTMR_N2_Oxygen_Valid_ChB := FALSE; END_IF;
IF (rTMR_N2_Oxygen_ChC < 0.0) OR (rTMR_N2_Oxygen_ChC > 100.0) THEN bTMR_N2_Oxygen_Valid_ChC := FALSE; END_IF;

(* Step 2: Inter-Channel Absolute Discrepancy Evaluation *)
IF (bTMR_N2_Oxygen_Valid_ChA AND bTMR_N2_Oxygen_Valid_ChB) THEN
    rTMR_N2O2_DiffAB := ABS(rTMR_N2_Oxygen_ChA - rTMR_N2_Oxygen_ChB);
    bTMR_N2O2_PairAB_Ok := (rTMR_N2O2_DiffAB <= 3.50);
ELSE
    rTMR_N2O2_DiffAB := 999.9;
    bTMR_N2O2_PairAB_Ok := FALSE;
END_IF;

IF (bTMR_N2_Oxygen_Valid_ChB AND bTMR_N2_Oxygen_Valid_ChC) THEN
    rTMR_N2O2_DiffBC := ABS(rTMR_N2_Oxygen_ChB - rTMR_N2_Oxygen_ChC);
    bTMR_N2O2_PairBC_Ok := (rTMR_N2O2_DiffBC <= 3.50);
ELSE
    rTMR_N2O2_DiffBC := 999.9;
    bTMR_N2O2_PairBC_Ok := FALSE;
END_IF;

IF (bTMR_N2_Oxygen_Valid_ChC AND bTMR_N2_Oxygen_Valid_ChA) THEN
    rTMR_N2O2_DiffCA := ABS(rTMR_N2_Oxygen_ChC - rTMR_N2_Oxygen_ChA);
    bTMR_N2O2_PairCA_Ok := (rTMR_N2O2_DiffCA <= 3.50);
ELSE
    rTMR_N2O2_DiffCA := 999.9;
    bTMR_N2O2_PairCA_Ok := FALSE;
END_IF;

(* Step 3: 2oo3 Median Voting & Bumpless Degradation Hierarchy *)
IF (bTMR_N2_Oxygen_Valid_ChA AND bTMR_N2_Oxygen_Valid_ChB AND bTMR_N2_Oxygen_Valid_ChC) THEN
    IF (bTMR_N2O2_PairAB_Ok AND bTMR_N2O2_PairBC_Ok AND bTMR_N2O2_PairCA_Ok) THEN
        (* Full 3oo3 Concordance: Select Mid-Value Median *)
        IF ((rTMR_N2_Oxygen_ChA >= rTMR_N2_Oxygen_ChB AND rTMR_N2_Oxygen_ChA <= rTMR_N2_Oxygen_ChC) OR (rTMR_N2_Oxygen_ChA >= rTMR_N2_Oxygen_ChC AND rTMR_N2_Oxygen_ChA <= rTMR_N2_Oxygen_ChB)) THEN
            rVoted_N2_Oxygen_ppm := rTMR_N2_Oxygen_ChA;
        ELSIF ((rTMR_N2_Oxygen_ChB >= rTMR_N2_Oxygen_ChA AND rTMR_N2_Oxygen_ChB <= rTMR_N2_Oxygen_ChC) OR (rTMR_N2_Oxygen_ChB >= rTMR_N2_Oxygen_ChC AND rTMR_N2_Oxygen_ChB <= rTMR_N2_Oxygen_ChA)) THEN
            rVoted_N2_Oxygen_ppm := rTMR_N2_Oxygen_ChB;
        ELSE
            rVoted_N2_Oxygen_ppm := rTMR_N2_Oxygen_ChC;
        END_IF;
        iN2O2_DegradedModeState := 3; (* Mode 3: 3oo3 Fully Redundant Healthy *)
        rTMR_N2O2_DiscrepTimer_s := 0.0;
    ELSIF (bTMR_N2O2_PairAB_Ok) THEN
        (* Channel C Discrepant: Degrade to 2oo3 Pair AB Mean *)
        rVoted_N2_Oxygen_ppm := (rTMR_N2_Oxygen_ChA + rTMR_N2_Oxygen_ChB) / 2.0;
        iN2O2_DegradedModeState := 2; (* Mode 2: Degraded 2oo3 *)
        rTMR_N2O2_DiscrepTimer_s := rTMR_N2O2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_N2O2_PairBC_Ok) THEN
        (* Channel A Discrepant: Degrade to 2oo3 Pair BC Mean *)
        rVoted_N2_Oxygen_ppm := (rTMR_N2_Oxygen_ChB + rTMR_N2_Oxygen_ChC) / 2.0;
        iN2O2_DegradedModeState := 2;
        rTMR_N2O2_DiscrepTimer_s := rTMR_N2O2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_N2O2_PairCA_Ok) THEN
        (* Channel B Discrepant: Degrade to 2oo3 Pair CA Mean *)
        rVoted_N2_Oxygen_ppm := (rTMR_N2_Oxygen_ChC + rTMR_N2_Oxygen_ChA) / 2.0;
        iN2O2_DegradedModeState := 2;
        rTMR_N2O2_DiscrepTimer_s := rTMR_N2O2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSE
        (* All Pairs Disagree: Triad Complete Discrepancy *)
        rTMR_N2O2_DiscrepTimer_s := rTMR_N2O2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_N2O2_DiscrepTimer_s >= 1.500) THEN
            rVoted_N2_Oxygen_ppm := 15.0; (* Failsafe trip setpoint *)
            iN2O2_DegradedModeState := 0; (* Mode 0: Failsafe Tripped *)
        ELSE
            rVoted_N2_Oxygen_ppm := (rTMR_N2_Oxygen_ChA + rTMR_N2_Oxygen_ChB + rTMR_N2_Oxygen_ChC) / 3.0; (* Hold provisional average *)
            iN2O2_DegradedModeState := 2;
        END_IF;
    END_IF;
ELSIF (bTMR_N2_Oxygen_Valid_ChA AND bTMR_N2_Oxygen_Valid_ChB) THEN
    (* Only ChA and ChB Valid: 1oo2 Redundancy *)
    IF (bTMR_N2O2_PairAB_Ok) THEN
        rVoted_N2_Oxygen_ppm := (rTMR_N2_Oxygen_ChA + rTMR_N2_Oxygen_ChB) / 2.0;
        iN2O2_DegradedModeState := 2;
    ELSE
        rTMR_N2O2_DiscrepTimer_s := rTMR_N2O2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_N2O2_DiscrepTimer_s >= 1.500) THEN
            rVoted_N2_Oxygen_ppm := 15.0;
            iN2O2_DegradedModeState := 0;
        ELSE
            rVoted_N2_Oxygen_ppm := rTMR_N2_Oxygen_ChA;
            iN2O2_DegradedModeState := 1; (* Simplex ChA *)
        END_IF;
    END_IF;
ELSIF (bTMR_N2_Oxygen_Valid_ChB AND bTMR_N2_Oxygen_Valid_ChC) THEN
    IF (bTMR_N2O2_PairBC_Ok) THEN
        rVoted_N2_Oxygen_ppm := (rTMR_N2_Oxygen_ChB + rTMR_N2_Oxygen_ChC) / 2.0;
        iN2O2_DegradedModeState := 2;
    ELSE
        rTMR_N2O2_DiscrepTimer_s := rTMR_N2O2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_N2O2_DiscrepTimer_s >= 1.500) THEN
            rVoted_N2_Oxygen_ppm := 15.0;
            iN2O2_DegradedModeState := 0;
        ELSE
            rVoted_N2_Oxygen_ppm := rTMR_N2_Oxygen_ChB;
            iN2O2_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_N2_Oxygen_Valid_ChC AND bTMR_N2_Oxygen_Valid_ChA) THEN
    IF (bTMR_N2O2_PairCA_Ok) THEN
        rVoted_N2_Oxygen_ppm := (rTMR_N2_Oxygen_ChC + rTMR_N2_Oxygen_ChA) / 2.0;
        iN2O2_DegradedModeState := 2;
    ELSE
        rTMR_N2O2_DiscrepTimer_s := rTMR_N2O2_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_N2O2_DiscrepTimer_s >= 1.500) THEN
            rVoted_N2_Oxygen_ppm := 15.0;
            iN2O2_DegradedModeState := 0;
        ELSE
            rVoted_N2_Oxygen_ppm := rTMR_N2_Oxygen_ChC;
            iN2O2_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_N2_Oxygen_Valid_ChA) THEN
    rVoted_N2_Oxygen_ppm := rTMR_N2_Oxygen_ChA; iN2O2_DegradedModeState := 1;
ELSIF (bTMR_N2_Oxygen_Valid_ChB) THEN
    rVoted_N2_Oxygen_ppm := rTMR_N2_Oxygen_ChB; iN2O2_DegradedModeState := 1;
ELSIF (bTMR_N2_Oxygen_Valid_ChC) THEN
    rVoted_N2_Oxygen_ppm := rTMR_N2_Oxygen_ChC; iN2O2_DegradedModeState := 1;
ELSE
    rVoted_N2_Oxygen_ppm := 15.0; iN2O2_DegradedModeState := 0; (* Zero valid channels *)
END_IF;

(* Step 4: Actuator-Safe Dynamic Slew Rate Clamping *)
IF (rVoted_N2_Oxygen_ppm - rN2O2_PrevVotedVal > (15.0 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_N2_Oxygen_ppm := rN2O2_PrevVotedVal + (15.0 * (rControllerScanPeriodMs / 1000.0));
ELSIF (rVoted_N2_Oxygen_ppm - rN2O2_PrevVotedVal < (-15.0 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_N2_Oxygen_ppm := rN2O2_PrevVotedVal - (15.0 * (rControllerScanPeriodMs / 1000.0));
END_IF;
rN2O2_PrevVotedVal := rVoted_N2_Oxygen_ppm;

(* Step 5: First-Order Exponential Smoothing Filter *)
rN2O2_VotedFiltered := (0.060 * rVoted_N2_Oxygen_ppm) + ((1.0 - 0.060) * rN2O2_VotedFiltered);
rVoted_N2_Oxygen_ppm := rN2O2_VotedFiltered;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SENSOR ARBITRATION: BOTTOM-SIDE IR PCB PRE-HEATING CLOSED-LOOP PYROMETERS [deg C] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Channel Plausibility Range & Hardware Diagnostic Qualification *)
IF (rTMR_Preheat_Temp_ChA < 20.0) OR (rTMR_Preheat_Temp_ChA > 220.0) THEN bTMR_Preheat_Temp_Valid_ChA := FALSE; END_IF;
IF (rTMR_Preheat_Temp_ChB < 20.0) OR (rTMR_Preheat_Temp_ChB > 220.0) THEN bTMR_Preheat_Temp_Valid_ChB := FALSE; END_IF;
IF (rTMR_Preheat_Temp_ChC < 20.0) OR (rTMR_Preheat_Temp_ChC > 220.0) THEN bTMR_Preheat_Temp_Valid_ChC := FALSE; END_IF;

(* Step 2: Inter-Channel Absolute Discrepancy Evaluation *)
IF (bTMR_Preheat_Temp_Valid_ChA AND bTMR_Preheat_Temp_Valid_ChB) THEN
    rTMR_Preheat_DiffAB := ABS(rTMR_Preheat_Temp_ChA - rTMR_Preheat_Temp_ChB);
    bTMR_Preheat_PairAB_Ok := (rTMR_Preheat_DiffAB <= 5.00);
ELSE
    rTMR_Preheat_DiffAB := 999.9;
    bTMR_Preheat_PairAB_Ok := FALSE;
END_IF;

IF (bTMR_Preheat_Temp_Valid_ChB AND bTMR_Preheat_Temp_Valid_ChC) THEN
    rTMR_Preheat_DiffBC := ABS(rTMR_Preheat_Temp_ChB - rTMR_Preheat_Temp_ChC);
    bTMR_Preheat_PairBC_Ok := (rTMR_Preheat_DiffBC <= 5.00);
ELSE
    rTMR_Preheat_DiffBC := 999.9;
    bTMR_Preheat_PairBC_Ok := FALSE;
END_IF;

IF (bTMR_Preheat_Temp_Valid_ChC AND bTMR_Preheat_Temp_Valid_ChA) THEN
    rTMR_Preheat_DiffCA := ABS(rTMR_Preheat_Temp_ChC - rTMR_Preheat_Temp_ChA);
    bTMR_Preheat_PairCA_Ok := (rTMR_Preheat_DiffCA <= 5.00);
ELSE
    rTMR_Preheat_DiffCA := 999.9;
    bTMR_Preheat_PairCA_Ok := FALSE;
END_IF;

(* Step 3: 2oo3 Median Voting & Bumpless Degradation Hierarchy *)
IF (bTMR_Preheat_Temp_Valid_ChA AND bTMR_Preheat_Temp_Valid_ChB AND bTMR_Preheat_Temp_Valid_ChC) THEN
    IF (bTMR_Preheat_PairAB_Ok AND bTMR_Preheat_PairBC_Ok AND bTMR_Preheat_PairCA_Ok) THEN
        (* Full 3oo3 Concordance: Select Mid-Value Median *)
        IF ((rTMR_Preheat_Temp_ChA >= rTMR_Preheat_Temp_ChB AND rTMR_Preheat_Temp_ChA <= rTMR_Preheat_Temp_ChC) OR (rTMR_Preheat_Temp_ChA >= rTMR_Preheat_Temp_ChC AND rTMR_Preheat_Temp_ChA <= rTMR_Preheat_Temp_ChB)) THEN
            rVoted_Preheat_Temp_degC := rTMR_Preheat_Temp_ChA;
        ELSIF ((rTMR_Preheat_Temp_ChB >= rTMR_Preheat_Temp_ChA AND rTMR_Preheat_Temp_ChB <= rTMR_Preheat_Temp_ChC) OR (rTMR_Preheat_Temp_ChB >= rTMR_Preheat_Temp_ChC AND rTMR_Preheat_Temp_ChB <= rTMR_Preheat_Temp_ChA)) THEN
            rVoted_Preheat_Temp_degC := rTMR_Preheat_Temp_ChB;
        ELSE
            rVoted_Preheat_Temp_degC := rTMR_Preheat_Temp_ChC;
        END_IF;
        iPreheat_DegradedModeState := 3; (* Mode 3: 3oo3 Fully Redundant Healthy *)
        rTMR_Preheat_DiscrepTimer_s := 0.0;
    ELSIF (bTMR_Preheat_PairAB_Ok) THEN
        (* Channel C Discrepant: Degrade to 2oo3 Pair AB Mean *)
        rVoted_Preheat_Temp_degC := (rTMR_Preheat_Temp_ChA + rTMR_Preheat_Temp_ChB) / 2.0;
        iPreheat_DegradedModeState := 2; (* Mode 2: Degraded 2oo3 *)
        rTMR_Preheat_DiscrepTimer_s := rTMR_Preheat_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_Preheat_PairBC_Ok) THEN
        (* Channel A Discrepant: Degrade to 2oo3 Pair BC Mean *)
        rVoted_Preheat_Temp_degC := (rTMR_Preheat_Temp_ChB + rTMR_Preheat_Temp_ChC) / 2.0;
        iPreheat_DegradedModeState := 2;
        rTMR_Preheat_DiscrepTimer_s := rTMR_Preheat_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_Preheat_PairCA_Ok) THEN
        (* Channel B Discrepant: Degrade to 2oo3 Pair CA Mean *)
        rVoted_Preheat_Temp_degC := (rTMR_Preheat_Temp_ChC + rTMR_Preheat_Temp_ChA) / 2.0;
        iPreheat_DegradedModeState := 2;
        rTMR_Preheat_DiscrepTimer_s := rTMR_Preheat_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSE
        (* All Pairs Disagree: Triad Complete Discrepancy *)
        rTMR_Preheat_DiscrepTimer_s := rTMR_Preheat_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Preheat_DiscrepTimer_s >= 0.800) THEN
            rVoted_Preheat_Temp_degC := 115.0; (* Failsafe trip setpoint *)
            iPreheat_DegradedModeState := 0; (* Mode 0: Failsafe Tripped *)
        ELSE
            rVoted_Preheat_Temp_degC := (rTMR_Preheat_Temp_ChA + rTMR_Preheat_Temp_ChB + rTMR_Preheat_Temp_ChC) / 3.0; (* Hold provisional average *)
            iPreheat_DegradedModeState := 2;
        END_IF;
    END_IF;
ELSIF (bTMR_Preheat_Temp_Valid_ChA AND bTMR_Preheat_Temp_Valid_ChB) THEN
    (* Only ChA and ChB Valid: 1oo2 Redundancy *)
    IF (bTMR_Preheat_PairAB_Ok) THEN
        rVoted_Preheat_Temp_degC := (rTMR_Preheat_Temp_ChA + rTMR_Preheat_Temp_ChB) / 2.0;
        iPreheat_DegradedModeState := 2;
    ELSE
        rTMR_Preheat_DiscrepTimer_s := rTMR_Preheat_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Preheat_DiscrepTimer_s >= 0.800) THEN
            rVoted_Preheat_Temp_degC := 115.0;
            iPreheat_DegradedModeState := 0;
        ELSE
            rVoted_Preheat_Temp_degC := rTMR_Preheat_Temp_ChA;
            iPreheat_DegradedModeState := 1; (* Simplex ChA *)
        END_IF;
    END_IF;
ELSIF (bTMR_Preheat_Temp_Valid_ChB AND bTMR_Preheat_Temp_Valid_ChC) THEN
    IF (bTMR_Preheat_PairBC_Ok) THEN
        rVoted_Preheat_Temp_degC := (rTMR_Preheat_Temp_ChB + rTMR_Preheat_Temp_ChC) / 2.0;
        iPreheat_DegradedModeState := 2;
    ELSE
        rTMR_Preheat_DiscrepTimer_s := rTMR_Preheat_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Preheat_DiscrepTimer_s >= 0.800) THEN
            rVoted_Preheat_Temp_degC := 115.0;
            iPreheat_DegradedModeState := 0;
        ELSE
            rVoted_Preheat_Temp_degC := rTMR_Preheat_Temp_ChB;
            iPreheat_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_Preheat_Temp_Valid_ChC AND bTMR_Preheat_Temp_Valid_ChA) THEN
    IF (bTMR_Preheat_PairCA_Ok) THEN
        rVoted_Preheat_Temp_degC := (rTMR_Preheat_Temp_ChC + rTMR_Preheat_Temp_ChA) / 2.0;
        iPreheat_DegradedModeState := 2;
    ELSE
        rTMR_Preheat_DiscrepTimer_s := rTMR_Preheat_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_Preheat_DiscrepTimer_s >= 0.800) THEN
            rVoted_Preheat_Temp_degC := 115.0;
            iPreheat_DegradedModeState := 0;
        ELSE
            rVoted_Preheat_Temp_degC := rTMR_Preheat_Temp_ChC;
            iPreheat_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_Preheat_Temp_Valid_ChA) THEN
    rVoted_Preheat_Temp_degC := rTMR_Preheat_Temp_ChA; iPreheat_DegradedModeState := 1;
ELSIF (bTMR_Preheat_Temp_Valid_ChB) THEN
    rVoted_Preheat_Temp_degC := rTMR_Preheat_Temp_ChB; iPreheat_DegradedModeState := 1;
ELSIF (bTMR_Preheat_Temp_Valid_ChC) THEN
    rVoted_Preheat_Temp_degC := rTMR_Preheat_Temp_ChC; iPreheat_DegradedModeState := 1;
ELSE
    rVoted_Preheat_Temp_degC := 115.0; iPreheat_DegradedModeState := 0; (* Zero valid channels *)
END_IF;

(* Step 4: Actuator-Safe Dynamic Slew Rate Clamping *)
IF (rVoted_Preheat_Temp_degC - rPreheat_PrevVotedVal > (35.0 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_Preheat_Temp_degC := rPreheat_PrevVotedVal + (35.0 * (rControllerScanPeriodMs / 1000.0));
ELSIF (rVoted_Preheat_Temp_degC - rPreheat_PrevVotedVal < (-35.0 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_Preheat_Temp_degC := rPreheat_PrevVotedVal - (35.0 * (rControllerScanPeriodMs / 1000.0));
END_IF;
rPreheat_PrevVotedVal := rVoted_Preheat_Temp_degC;

(* Step 5: First-Order Exponential Smoothing Filter *)
rPreheat_VotedFiltered := (0.100 * rVoted_Preheat_Temp_degC) + ((1.0 - 0.100) * rPreheat_VotedFiltered);
rVoted_Preheat_Temp_degC := rPreheat_VotedFiltered;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SENSOR ARBITRATION: MICRO-FLUXING FLUID MANIFOLD PRESSURE TRANSDUCERS [bar] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Channel Plausibility Range & Hardware Diagnostic Qualification *)
IF (rTMR_Flux_Pressure_ChA < 0.5) OR (rTMR_Flux_Pressure_ChA > 5.0) THEN bTMR_Flux_Pressure_Valid_ChA := FALSE; END_IF;
IF (rTMR_Flux_Pressure_ChB < 0.5) OR (rTMR_Flux_Pressure_ChB > 5.0) THEN bTMR_Flux_Pressure_Valid_ChB := FALSE; END_IF;
IF (rTMR_Flux_Pressure_ChC < 0.5) OR (rTMR_Flux_Pressure_ChC > 5.0) THEN bTMR_Flux_Pressure_Valid_ChC := FALSE; END_IF;

(* Step 2: Inter-Channel Absolute Discrepancy Evaluation *)
IF (bTMR_Flux_Pressure_Valid_ChA AND bTMR_Flux_Pressure_Valid_ChB) THEN
    rTMR_FluxP_DiffAB := ABS(rTMR_Flux_Pressure_ChA - rTMR_Flux_Pressure_ChB);
    bTMR_FluxP_PairAB_Ok := (rTMR_FluxP_DiffAB <= 0.12);
ELSE
    rTMR_FluxP_DiffAB := 999.9;
    bTMR_FluxP_PairAB_Ok := FALSE;
END_IF;

IF (bTMR_Flux_Pressure_Valid_ChB AND bTMR_Flux_Pressure_Valid_ChC) THEN
    rTMR_FluxP_DiffBC := ABS(rTMR_Flux_Pressure_ChB - rTMR_Flux_Pressure_ChC);
    bTMR_FluxP_PairBC_Ok := (rTMR_FluxP_DiffBC <= 0.12);
ELSE
    rTMR_FluxP_DiffBC := 999.9;
    bTMR_FluxP_PairBC_Ok := FALSE;
END_IF;

IF (bTMR_Flux_Pressure_Valid_ChC AND bTMR_Flux_Pressure_Valid_ChA) THEN
    rTMR_FluxP_DiffCA := ABS(rTMR_Flux_Pressure_ChC - rTMR_Flux_Pressure_ChA);
    bTMR_FluxP_PairCA_Ok := (rTMR_FluxP_DiffCA <= 0.12);
ELSE
    rTMR_FluxP_DiffCA := 999.9;
    bTMR_FluxP_PairCA_Ok := FALSE;
END_IF;

(* Step 3: 2oo3 Median Voting & Bumpless Degradation Hierarchy *)
IF (bTMR_Flux_Pressure_Valid_ChA AND bTMR_Flux_Pressure_Valid_ChB AND bTMR_Flux_Pressure_Valid_ChC) THEN
    IF (bTMR_FluxP_PairAB_Ok AND bTMR_FluxP_PairBC_Ok AND bTMR_FluxP_PairCA_Ok) THEN
        (* Full 3oo3 Concordance: Select Mid-Value Median *)
        IF ((rTMR_Flux_Pressure_ChA >= rTMR_Flux_Pressure_ChB AND rTMR_Flux_Pressure_ChA <= rTMR_Flux_Pressure_ChC) OR (rTMR_Flux_Pressure_ChA >= rTMR_Flux_Pressure_ChC AND rTMR_Flux_Pressure_ChA <= rTMR_Flux_Pressure_ChB)) THEN
            rVoted_Flux_Pressure_bar := rTMR_Flux_Pressure_ChA;
        ELSIF ((rTMR_Flux_Pressure_ChB >= rTMR_Flux_Pressure_ChA AND rTMR_Flux_Pressure_ChB <= rTMR_Flux_Pressure_ChC) OR (rTMR_Flux_Pressure_ChB >= rTMR_Flux_Pressure_ChC AND rTMR_Flux_Pressure_ChB <= rTMR_Flux_Pressure_ChA)) THEN
            rVoted_Flux_Pressure_bar := rTMR_Flux_Pressure_ChB;
        ELSE
            rVoted_Flux_Pressure_bar := rTMR_Flux_Pressure_ChC;
        END_IF;
        iFluxP_DegradedModeState := 3; (* Mode 3: 3oo3 Fully Redundant Healthy *)
        rTMR_FluxP_DiscrepTimer_s := 0.0;
    ELSIF (bTMR_FluxP_PairAB_Ok) THEN
        (* Channel C Discrepant: Degrade to 2oo3 Pair AB Mean *)
        rVoted_Flux_Pressure_bar := (rTMR_Flux_Pressure_ChA + rTMR_Flux_Pressure_ChB) / 2.0;
        iFluxP_DegradedModeState := 2; (* Mode 2: Degraded 2oo3 *)
        rTMR_FluxP_DiscrepTimer_s := rTMR_FluxP_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_FluxP_PairBC_Ok) THEN
        (* Channel A Discrepant: Degrade to 2oo3 Pair BC Mean *)
        rVoted_Flux_Pressure_bar := (rTMR_Flux_Pressure_ChB + rTMR_Flux_Pressure_ChC) / 2.0;
        iFluxP_DegradedModeState := 2;
        rTMR_FluxP_DiscrepTimer_s := rTMR_FluxP_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSIF (bTMR_FluxP_PairCA_Ok) THEN
        (* Channel B Discrepant: Degrade to 2oo3 Pair CA Mean *)
        rVoted_Flux_Pressure_bar := (rTMR_Flux_Pressure_ChC + rTMR_Flux_Pressure_ChA) / 2.0;
        iFluxP_DegradedModeState := 2;
        rTMR_FluxP_DiscrepTimer_s := rTMR_FluxP_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
    ELSE
        (* All Pairs Disagree: Triad Complete Discrepancy *)
        rTMR_FluxP_DiscrepTimer_s := rTMR_FluxP_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_FluxP_DiscrepTimer_s >= 0.500) THEN
            rVoted_Flux_Pressure_bar := 1.85; (* Failsafe trip setpoint *)
            iFluxP_DegradedModeState := 0; (* Mode 0: Failsafe Tripped *)
        ELSE
            rVoted_Flux_Pressure_bar := (rTMR_Flux_Pressure_ChA + rTMR_Flux_Pressure_ChB + rTMR_Flux_Pressure_ChC) / 3.0; (* Hold provisional average *)
            iFluxP_DegradedModeState := 2;
        END_IF;
    END_IF;
ELSIF (bTMR_Flux_Pressure_Valid_ChA AND bTMR_Flux_Pressure_Valid_ChB) THEN
    (* Only ChA and ChB Valid: 1oo2 Redundancy *)
    IF (bTMR_FluxP_PairAB_Ok) THEN
        rVoted_Flux_Pressure_bar := (rTMR_Flux_Pressure_ChA + rTMR_Flux_Pressure_ChB) / 2.0;
        iFluxP_DegradedModeState := 2;
    ELSE
        rTMR_FluxP_DiscrepTimer_s := rTMR_FluxP_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_FluxP_DiscrepTimer_s >= 0.500) THEN
            rVoted_Flux_Pressure_bar := 1.85;
            iFluxP_DegradedModeState := 0;
        ELSE
            rVoted_Flux_Pressure_bar := rTMR_Flux_Pressure_ChA;
            iFluxP_DegradedModeState := 1; (* Simplex ChA *)
        END_IF;
    END_IF;
ELSIF (bTMR_Flux_Pressure_Valid_ChB AND bTMR_Flux_Pressure_Valid_ChC) THEN
    IF (bTMR_FluxP_PairBC_Ok) THEN
        rVoted_Flux_Pressure_bar := (rTMR_Flux_Pressure_ChB + rTMR_Flux_Pressure_ChC) / 2.0;
        iFluxP_DegradedModeState := 2;
    ELSE
        rTMR_FluxP_DiscrepTimer_s := rTMR_FluxP_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_FluxP_DiscrepTimer_s >= 0.500) THEN
            rVoted_Flux_Pressure_bar := 1.85;
            iFluxP_DegradedModeState := 0;
        ELSE
            rVoted_Flux_Pressure_bar := rTMR_Flux_Pressure_ChB;
            iFluxP_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_Flux_Pressure_Valid_ChC AND bTMR_Flux_Pressure_Valid_ChA) THEN
    IF (bTMR_FluxP_PairCA_Ok) THEN
        rVoted_Flux_Pressure_bar := (rTMR_Flux_Pressure_ChC + rTMR_Flux_Pressure_ChA) / 2.0;
        iFluxP_DegradedModeState := 2;
    ELSE
        rTMR_FluxP_DiscrepTimer_s := rTMR_FluxP_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);
        IF (rTMR_FluxP_DiscrepTimer_s >= 0.500) THEN
            rVoted_Flux_Pressure_bar := 1.85;
            iFluxP_DegradedModeState := 0;
        ELSE
            rVoted_Flux_Pressure_bar := rTMR_Flux_Pressure_ChC;
            iFluxP_DegradedModeState := 1;
        END_IF;
    END_IF;
ELSIF (bTMR_Flux_Pressure_Valid_ChA) THEN
    rVoted_Flux_Pressure_bar := rTMR_Flux_Pressure_ChA; iFluxP_DegradedModeState := 1;
ELSIF (bTMR_Flux_Pressure_Valid_ChB) THEN
    rVoted_Flux_Pressure_bar := rTMR_Flux_Pressure_ChB; iFluxP_DegradedModeState := 1;
ELSIF (bTMR_Flux_Pressure_Valid_ChC) THEN
    rVoted_Flux_Pressure_bar := rTMR_Flux_Pressure_ChC; iFluxP_DegradedModeState := 1;
ELSE
    rVoted_Flux_Pressure_bar := 1.85; iFluxP_DegradedModeState := 0; (* Zero valid channels *)
END_IF;

(* Step 4: Actuator-Safe Dynamic Slew Rate Clamping *)
IF (rVoted_Flux_Pressure_bar - rFluxP_PrevVotedVal > (2.5 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_Flux_Pressure_bar := rFluxP_PrevVotedVal + (2.5 * (rControllerScanPeriodMs / 1000.0));
ELSIF (rVoted_Flux_Pressure_bar - rFluxP_PrevVotedVal < (-2.5 * (rControllerScanPeriodMs / 1000.0))) THEN
    rVoted_Flux_Pressure_bar := rFluxP_PrevVotedVal - (2.5 * (rControllerScanPeriodMs / 1000.0));
END_IF;
rFluxP_PrevVotedVal := rVoted_Flux_Pressure_bar;

(* Step 5: First-Order Exponential Smoothing Filter *)
rFluxP_VotedFiltered := (0.120 * rVoted_Flux_Pressure_bar) + ((1.0 - 0.120) * rFluxP_VotedFiltered);
rVoted_Flux_Pressure_bar := rFluxP_VotedFiltered;

(* Process Stability Flag Evaluations *)
bPot1_AtSolderingTemp := (ABS(rVoted_Pot1_Temperature_degC - rSet_Pot1_Temperature_degC) <= 2.50);
bPot2_AtSolderingTemp := (ABS(rVoted_Pot2_Temperature_degC - rSet_Pot2_Temperature_degC) <= 2.50);
bWaveHeightLockedPot1 := (ABS(rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm) <= 0.050);
bWaveHeightLockedPot2 := (ABS(rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm) <= 0.050);
bNitrogenInertingAchieved := (rVoted_N2_Oxygen_ppm < 20.0);
bPreheatThermalTargetMet := (rVoted_Preheat_Temp_degC >= rSet_PreheatTopTargetTemp_degC);

(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & HYDRODYNAMIC OBSERVER                              *)
(* ==================================================================================================================== *)
(* Real-time first-principles cyber-physical observer executing at deterministic 2.500 [ms] PLC cycle period.            *)
(* Process State Vector x (8 dimensions):                                                                              *)
(*   x[1] = rStateX_1: Pot 1 Solder Wave Dynamic Crest Height deviation [mm]                                           *)
(*   x[2] = rStateX_2: Pot 2 Solder Wave Dynamic Crest Height deviation [mm]                                           *)
(*   x[3] = rStateX_3: Solder Pot 1 SAC305 Molten Bulk Bath Temperature [deg C]                                        *)
(*   x[4] = rStateX_4: Solder Pot 2 SN100C Molten Bulk Bath Temperature [deg C]                                        *)
(*   x[5] = rStateX_5: Plated Through-Hole Joint Interfacial Temperature [deg C]                                       *)
(*   x[6] = rStateX_6: Capillary Meniscus Barrel Fill Height [mm]                                                         *)
(*   x[7] = rStateX_7: Nitrogen Shroud Local Residual Oxygen Concentration [ppm]                                        *)
(*   x[8] = rStateX_8: Micro-Fluxing Drop-Jet Droplet Velocity [m/s]                                                   *)
(*                                                                                                                      *)
(* Control Vector u (4 dimensions):                                                                                     *)
(*   u[1] = rControlU_1: Pot 1 Electromagnetic Wave Pump Frequency/Speed [rpm]                                         *)
(*   u[2] = rControlU_2: Pot 2 Electromagnetic Wave Pump Frequency/Speed [rpm]                                         *)
(*   u[3] = rControlU_3: Pot 1 & Pot 2 Immersion Heater Power Duty Cycle [%]                                            *)
(*   u[4] = rControlU_4: Nitrogen Inerting Shroud Mass Flow Delivery Rate [l/min]                                      *)
(* ==================================================================================================================== *)

(* Step 1: Discrete State-Space Model Matrix Definitions (Discrete Ts = 0.0025 s) *)
(* System Matrix A (8x8): Cyber-Physical Dynamic Coupling & Decay Modes *)
rMatrixA_1_1 := 0.98250;
rMatrixA_1_2 := 0.00000;
rMatrixA_1_3 := 0.00015;
rMatrixA_1_4 := 0.00000;
rMatrixA_1_5 := 0.00000;
rMatrixA_1_6 := 0.00720;
rMatrixA_1_7 := -0.00004;
rMatrixA_1_8 := 0.00000;
rMatrixA_2_1 := 0.00000;
rMatrixA_2_2 := 0.98400;
rMatrixA_2_3 := 0.00000;
rMatrixA_2_4 := 0.00012;
rMatrixA_2_5 := 0.00000;
rMatrixA_2_6 := 0.00680;
rMatrixA_2_7 := -0.00004;
rMatrixA_2_8 := 0.00000;
rMatrixA_3_1 := 0.00000;
rMatrixA_3_2 := 0.00000;
rMatrixA_3_3 := 0.99720;
rMatrixA_3_4 := 0.00000;
rMatrixA_3_5 := 0.00000;
rMatrixA_3_6 := 0.00000;
rMatrixA_3_7 := 0.00000;
rMatrixA_3_8 := 0.00000;
rMatrixA_4_1 := 0.00000;
rMatrixA_4_2 := 0.00000;
rMatrixA_4_3 := 0.00000;
rMatrixA_4_4 := 0.99680;
rMatrixA_4_5 := 0.00000;
rMatrixA_4_6 := 0.00000;
rMatrixA_4_7 := 0.00000;
rMatrixA_4_8 := 0.00000;
rMatrixA_5_1 := 0.00350;
rMatrixA_5_2 := 0.00320;
rMatrixA_5_3 := 0.01180;
rMatrixA_5_4 := 0.00950;
rMatrixA_5_5 := 0.97650;
rMatrixA_5_6 := 0.00000;
rMatrixA_5_7 := 0.00000;
rMatrixA_5_8 := 0.00000;
rMatrixA_6_1 := 0.04800;
rMatrixA_6_2 := 0.04500;
rMatrixA_6_3 := 0.00160;
rMatrixA_6_4 := 0.00150;
rMatrixA_6_5 := 0.01350;
rMatrixA_6_6 := 0.95800;
rMatrixA_6_7 := -0.00110;
rMatrixA_6_8 := 0.00000;
rMatrixA_7_1 := 0.00000;
rMatrixA_7_2 := 0.00000;
rMatrixA_7_3 := 0.00000;
rMatrixA_7_4 := 0.00000;
rMatrixA_7_5 := 0.00000;
rMatrixA_7_6 := 0.00000;
rMatrixA_7_7 := 0.96200;
rMatrixA_7_8 := 0.00000;
rMatrixA_8_1 := 0.00000;
rMatrixA_8_2 := 0.00000;
rMatrixA_8_3 := 0.00000;
rMatrixA_8_4 := 0.00000;
rMatrixA_8_5 := 0.00000;
rMatrixA_8_6 := 0.00000;
rMatrixA_8_7 := 0.00000;
rMatrixA_8_8 := 0.88500;

(* Input Coupling Matrix B (8x4): Actuator Gain Influence *)
rMatrixB_1_1 := 0.00310;
rMatrixB_1_2 := 0.00000;
rMatrixB_1_3 := 0.00000;
rMatrixB_1_4 := 0.00012;
rMatrixB_2_1 := 0.00000;
rMatrixB_2_2 := 0.00280;
rMatrixB_2_3 := 0.00000;
rMatrixB_2_4 := 0.00010;
rMatrixB_3_1 := 0.00000;
rMatrixB_3_2 := 0.00000;
rMatrixB_3_3 := 0.04250;
rMatrixB_3_4 := 0.00000;
rMatrixB_4_1 := 0.00000;
rMatrixB_4_2 := 0.00000;
rMatrixB_4_3 := 0.03950;
rMatrixB_4_4 := 0.00000;
rMatrixB_5_1 := 0.00000;
rMatrixB_5_2 := 0.00000;
rMatrixB_5_3 := 0.03450;
rMatrixB_5_4 := 0.00000;
rMatrixB_6_1 := 0.00120;
rMatrixB_6_2 := 0.00110;
rMatrixB_6_3 := 0.00080;
rMatrixB_6_4 := 0.00045;
rMatrixB_7_1 := 0.00000;
rMatrixB_7_2 := 0.00000;
rMatrixB_7_3 := 0.00000;
rMatrixB_7_4 := -0.05200;
rMatrixB_8_1 := 0.00000;
rMatrixB_8_2 := 0.00000;
rMatrixB_8_3 := 0.00000;
rMatrixB_8_4 := 0.00000;

(* Output Matrix C (8x8): Direct State Observation Mapping *)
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
rMatrixC_3_3 := 1.00000;
rMatrixC_3_4 := 0.00000;
rMatrixC_3_5 := 0.00000;
rMatrixC_3_6 := 0.00000;
rMatrixC_3_7 := 0.00000;
rMatrixC_3_8 := 0.00000;
rMatrixC_4_1 := 0.00000;
rMatrixC_4_2 := 0.00000;
rMatrixC_4_3 := 0.00000;
rMatrixC_4_4 := 1.00000;
rMatrixC_4_5 := 0.00000;
rMatrixC_4_6 := 0.00000;
rMatrixC_4_7 := 0.00000;
rMatrixC_4_8 := 0.00000;
rMatrixC_5_1 := 0.00000;
rMatrixC_5_2 := 0.00000;
rMatrixC_5_3 := 0.00000;
rMatrixC_5_4 := 0.00000;
rMatrixC_5_5 := 1.00000;
rMatrixC_5_6 := 0.00000;
rMatrixC_5_7 := 0.00000;
rMatrixC_5_8 := 0.00000;
rMatrixC_6_1 := 0.00000;
rMatrixC_6_2 := 0.00000;
rMatrixC_6_3 := 0.00000;
rMatrixC_6_4 := 0.00000;
rMatrixC_6_5 := 0.00000;
rMatrixC_6_6 := 1.00000;
rMatrixC_6_7 := 0.00000;
rMatrixC_6_8 := 0.00000;
rMatrixC_7_1 := 0.00000;
rMatrixC_7_2 := 0.00000;
rMatrixC_7_3 := 0.00000;
rMatrixC_7_4 := 0.00000;
rMatrixC_7_5 := 0.00000;
rMatrixC_7_6 := 0.00000;
rMatrixC_7_7 := 1.00000;
rMatrixC_7_8 := 0.00000;
rMatrixC_8_1 := 0.00000;
rMatrixC_8_2 := 0.00000;
rMatrixC_8_3 := 0.00000;
rMatrixC_8_4 := 0.00000;
rMatrixC_8_5 := 0.00000;
rMatrixC_8_6 := 0.00000;
rMatrixC_8_7 := 0.00000;
rMatrixC_8_8 := 1.00000;

(* Direct Feedthrough Matrix D (8x4): Zero Direct Feedthrough *)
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
rMatrixD_5_1 := 0.00000;
rMatrixD_5_2 := 0.00000;
rMatrixD_5_3 := 0.00000;
rMatrixD_5_4 := 0.00000;
rMatrixD_6_1 := 0.00000;
rMatrixD_6_2 := 0.00000;
rMatrixD_6_3 := 0.00000;
rMatrixD_6_4 := 0.00000;
rMatrixD_7_1 := 0.00000;
rMatrixD_7_2 := 0.00000;
rMatrixD_7_3 := 0.00000;
rMatrixD_7_4 := 0.00000;
rMatrixD_8_1 := 0.00000;
rMatrixD_8_2 := 0.00000;
rMatrixD_8_3 := 0.00000;
rMatrixD_8_4 := 0.00000;

(* Luenberger Observer Gain Matrix L (8x8): Innovation Error Feedback *)
rMatrixL_1_1 := 0.28500;
rMatrixL_1_2 := 0.00000;
rMatrixL_1_3 := 0.00000;
rMatrixL_1_4 := 0.00000;
rMatrixL_1_5 := 0.00000;
rMatrixL_1_6 := 0.00000;
rMatrixL_1_7 := 0.00000;
rMatrixL_1_8 := 0.00000;
rMatrixL_2_1 := 0.00000;
rMatrixL_2_2 := 0.28000;
rMatrixL_2_3 := 0.00000;
rMatrixL_2_4 := 0.00000;
rMatrixL_2_5 := 0.00000;
rMatrixL_2_6 := 0.00000;
rMatrixL_2_7 := 0.00000;
rMatrixL_2_8 := 0.00000;
rMatrixL_3_1 := 0.00000;
rMatrixL_3_2 := 0.00000;
rMatrixL_3_3 := 0.14500;
rMatrixL_3_4 := 0.00000;
rMatrixL_3_5 := 0.00000;
rMatrixL_3_6 := 0.00000;
rMatrixL_3_7 := 0.00000;
rMatrixL_3_8 := 0.00000;
rMatrixL_4_1 := 0.00000;
rMatrixL_4_2 := 0.00000;
rMatrixL_4_3 := 0.00000;
rMatrixL_4_4 := 0.14000;
rMatrixL_4_5 := 0.00000;
rMatrixL_4_6 := 0.00000;
rMatrixL_4_7 := 0.00000;
rMatrixL_4_8 := 0.00000;
rMatrixL_5_1 := 0.00000;
rMatrixL_5_2 := 0.00000;
rMatrixL_5_3 := 0.00000;
rMatrixL_5_4 := 0.00000;
rMatrixL_5_5 := 0.22000;
rMatrixL_5_6 := 0.00000;
rMatrixL_5_7 := 0.00000;
rMatrixL_5_8 := 0.00000;
rMatrixL_6_1 := 0.00000;
rMatrixL_6_2 := 0.00000;
rMatrixL_6_3 := 0.00000;
rMatrixL_6_4 := 0.00000;
rMatrixL_6_5 := 0.00000;
rMatrixL_6_6 := 0.18500;
rMatrixL_6_7 := 0.00000;
rMatrixL_6_8 := 0.00000;
rMatrixL_7_1 := 0.00000;
rMatrixL_7_2 := 0.00000;
rMatrixL_7_3 := 0.00000;
rMatrixL_7_4 := 0.00000;
rMatrixL_7_5 := 0.00000;
rMatrixL_7_6 := 0.00000;
rMatrixL_7_7 := 0.16500;
rMatrixL_7_8 := 0.00000;
rMatrixL_8_1 := 0.00000;
rMatrixL_8_2 := 0.00000;
rMatrixL_8_3 := 0.00000;
rMatrixL_8_4 := 0.00000;
rMatrixL_8_5 := 0.00000;
rMatrixL_8_6 := 0.00000;
rMatrixL_8_7 := 0.00000;
rMatrixL_8_8 := 0.31000;

(* Step 2: Compute Estimated Measurement Output y_hat = C * x + D * u *)
rOutputY_Est_1 := (rMatrixC_1_1 * rStateX_1)
    + (rMatrixC_1_2 * rStateX_2)
    + (rMatrixC_1_3 * rStateX_3)
    + (rMatrixC_1_4 * rStateX_4)
    + (rMatrixC_1_5 * rStateX_5)
    + (rMatrixC_1_6 * rStateX_6)
    + (rMatrixC_1_7 * rStateX_7)
    + (rMatrixC_1_8 * rStateX_8)
    + (rMatrixD_1_1 * rControlU_1)
    + (rMatrixD_1_2 * rControlU_2)
    + (rMatrixD_1_3 * rControlU_3)
    + (rMatrixD_1_4 * rControlU_4)
;
rOutputY_Est_2 := (rMatrixC_2_1 * rStateX_1)
    + (rMatrixC_2_2 * rStateX_2)
    + (rMatrixC_2_3 * rStateX_3)
    + (rMatrixC_2_4 * rStateX_4)
    + (rMatrixC_2_5 * rStateX_5)
    + (rMatrixC_2_6 * rStateX_6)
    + (rMatrixC_2_7 * rStateX_7)
    + (rMatrixC_2_8 * rStateX_8)
    + (rMatrixD_2_1 * rControlU_1)
    + (rMatrixD_2_2 * rControlU_2)
    + (rMatrixD_2_3 * rControlU_3)
    + (rMatrixD_2_4 * rControlU_4)
;
rOutputY_Est_3 := (rMatrixC_3_1 * rStateX_1)
    + (rMatrixC_3_2 * rStateX_2)
    + (rMatrixC_3_3 * rStateX_3)
    + (rMatrixC_3_4 * rStateX_4)
    + (rMatrixC_3_5 * rStateX_5)
    + (rMatrixC_3_6 * rStateX_6)
    + (rMatrixC_3_7 * rStateX_7)
    + (rMatrixC_3_8 * rStateX_8)
    + (rMatrixD_3_1 * rControlU_1)
    + (rMatrixD_3_2 * rControlU_2)
    + (rMatrixD_3_3 * rControlU_3)
    + (rMatrixD_3_4 * rControlU_4)
;
rOutputY_Est_4 := (rMatrixC_4_1 * rStateX_1)
    + (rMatrixC_4_2 * rStateX_2)
    + (rMatrixC_4_3 * rStateX_3)
    + (rMatrixC_4_4 * rStateX_4)
    + (rMatrixC_4_5 * rStateX_5)
    + (rMatrixC_4_6 * rStateX_6)
    + (rMatrixC_4_7 * rStateX_7)
    + (rMatrixC_4_8 * rStateX_8)
    + (rMatrixD_4_1 * rControlU_1)
    + (rMatrixD_4_2 * rControlU_2)
    + (rMatrixD_4_3 * rControlU_3)
    + (rMatrixD_4_4 * rControlU_4)
;
rOutputY_Est_5 := (rMatrixC_5_1 * rStateX_1)
    + (rMatrixC_5_2 * rStateX_2)
    + (rMatrixC_5_3 * rStateX_3)
    + (rMatrixC_5_4 * rStateX_4)
    + (rMatrixC_5_5 * rStateX_5)
    + (rMatrixC_5_6 * rStateX_6)
    + (rMatrixC_5_7 * rStateX_7)
    + (rMatrixC_5_8 * rStateX_8)
    + (rMatrixD_5_1 * rControlU_1)
    + (rMatrixD_5_2 * rControlU_2)
    + (rMatrixD_5_3 * rControlU_3)
    + (rMatrixD_5_4 * rControlU_4)
;
rOutputY_Est_6 := (rMatrixC_6_1 * rStateX_1)
    + (rMatrixC_6_2 * rStateX_2)
    + (rMatrixC_6_3 * rStateX_3)
    + (rMatrixC_6_4 * rStateX_4)
    + (rMatrixC_6_5 * rStateX_5)
    + (rMatrixC_6_6 * rStateX_6)
    + (rMatrixC_6_7 * rStateX_7)
    + (rMatrixC_6_8 * rStateX_8)
    + (rMatrixD_6_1 * rControlU_1)
    + (rMatrixD_6_2 * rControlU_2)
    + (rMatrixD_6_3 * rControlU_3)
    + (rMatrixD_6_4 * rControlU_4)
;
rOutputY_Est_7 := (rMatrixC_7_1 * rStateX_1)
    + (rMatrixC_7_2 * rStateX_2)
    + (rMatrixC_7_3 * rStateX_3)
    + (rMatrixC_7_4 * rStateX_4)
    + (rMatrixC_7_5 * rStateX_5)
    + (rMatrixC_7_6 * rStateX_6)
    + (rMatrixC_7_7 * rStateX_7)
    + (rMatrixC_7_8 * rStateX_8)
    + (rMatrixD_7_1 * rControlU_1)
    + (rMatrixD_7_2 * rControlU_2)
    + (rMatrixD_7_3 * rControlU_3)
    + (rMatrixD_7_4 * rControlU_4)
;
rOutputY_Est_8 := (rMatrixC_8_1 * rStateX_1)
    + (rMatrixC_8_2 * rStateX_2)
    + (rMatrixC_8_3 * rStateX_3)
    + (rMatrixC_8_4 * rStateX_4)
    + (rMatrixC_8_5 * rStateX_5)
    + (rMatrixC_8_6 * rStateX_6)
    + (rMatrixC_8_7 * rStateX_7)
    + (rMatrixC_8_8 * rStateX_8)
    + (rMatrixD_8_1 * rControlU_1)
    + (rMatrixD_8_2 * rControlU_2)
    + (rMatrixD_8_3 * rControlU_3)
    + (rMatrixD_8_4 * rControlU_4)
;

(* Step 3: Measured Process Innovation Vector from 2oo3 Arbitrated Sensors *)
rMeasResidual_y_1 := rVoted_Wave1_Height_mm - rOutputY_Est_1;
rMeasResidual_y_2 := rVoted_Wave2_Height_mm - rOutputY_Est_2;
rMeasResidual_y_3 := rVoted_Pot1_Temperature_degC - rOutputY_Est_3;
rMeasResidual_y_4 := rVoted_Pot2_Temperature_degC - rOutputY_Est_4;
rMeasResidual_y_5 := rVoted_Preheat_Temp_degC - rOutputY_Est_5;
(* Capillary Meniscus Barrel Fill Height Approximation *)
rMeasResidual_y_6 := (rStateX_6 * 0.92 + rVoted_Wave1_Height_mm * 0.08) - rOutputY_Est_6;
rMeasResidual_y_7 := rVoted_N2_Oxygen_ppm - rOutputY_Est_7;
rMeasResidual_y_8 := (rSet_FluxDropletFrequency_Hz * 0.034) - rOutputY_Est_8;

(* Step 4: First-Principles Young-Laplace Capillary Wetting Dynamics *)
(* Equilibrium Capillary Rise: h_eq = (2 * gamma * cos(theta)) / (rho * g * r) *)
IF (rVoted_N2_Oxygen_ppm < 20.0) THEN
    (* High-purity nitrogen reduces surface tension and oxidation skin *)
    rPhysicalSurfaceTension_Gamma_Npm := 0.465; (* Wetting surface tension [N/m] *)
    rDynamicContactAngle_Theta_deg := 26.5; (* Improved contact angle under N2 [deg] *)
ELSE
    (* Oxygen presence forms stannous oxide skin, degrading wetting *)
    rPhysicalSurfaceTension_Gamma_Npm := 0.540;
    rDynamicContactAngle_Theta_deg := 48.0;
END_IF;
rTheoreticalCapillaryHeight_mm := (2.0 * rPhysicalSurfaceTension_Gamma_Npm * COS(rDynamicContactAngle_Theta_deg * 3.14159265 / 180.0))
    / (rMoltenSolderDensity_Rho_kgm3 * rGravity_g_ms2 * rCapillaryBarrelRadius_r_m) * 1000.0;

(* Step 5: Discrete State Propagation x[k+1] = A * x[k] + B * u[k] + L * e[k] *)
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
    + (rMatrixL_1_1 * rMeasResidual_y_1)
    + (rMatrixL_1_2 * rMeasResidual_y_2)
    + (rMatrixL_1_3 * rMeasResidual_y_3)
    + (rMatrixL_1_4 * rMeasResidual_y_4)
    + (rMatrixL_1_5 * rMeasResidual_y_5)
    + (rMatrixL_1_6 * rMeasResidual_y_6)
    + (rMatrixL_1_7 * rMeasResidual_y_7)
    + (rMatrixL_1_8 * rMeasResidual_y_8)
;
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
    + (rMatrixL_2_1 * rMeasResidual_y_1)
    + (rMatrixL_2_2 * rMeasResidual_y_2)
    + (rMatrixL_2_3 * rMeasResidual_y_3)
    + (rMatrixL_2_4 * rMeasResidual_y_4)
    + (rMatrixL_2_5 * rMeasResidual_y_5)
    + (rMatrixL_2_6 * rMeasResidual_y_6)
    + (rMatrixL_2_7 * rMeasResidual_y_7)
    + (rMatrixL_2_8 * rMeasResidual_y_8)
;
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
    + (rMatrixL_3_1 * rMeasResidual_y_1)
    + (rMatrixL_3_2 * rMeasResidual_y_2)
    + (rMatrixL_3_3 * rMeasResidual_y_3)
    + (rMatrixL_3_4 * rMeasResidual_y_4)
    + (rMatrixL_3_5 * rMeasResidual_y_5)
    + (rMatrixL_3_6 * rMeasResidual_y_6)
    + (rMatrixL_3_7 * rMeasResidual_y_7)
    + (rMatrixL_3_8 * rMeasResidual_y_8)
;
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
    + (rMatrixL_4_1 * rMeasResidual_y_1)
    + (rMatrixL_4_2 * rMeasResidual_y_2)
    + (rMatrixL_4_3 * rMeasResidual_y_3)
    + (rMatrixL_4_4 * rMeasResidual_y_4)
    + (rMatrixL_4_5 * rMeasResidual_y_5)
    + (rMatrixL_4_6 * rMeasResidual_y_6)
    + (rMatrixL_4_7 * rMeasResidual_y_7)
    + (rMatrixL_4_8 * rMeasResidual_y_8)
;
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
    + (rMatrixL_5_1 * rMeasResidual_y_1)
    + (rMatrixL_5_2 * rMeasResidual_y_2)
    + (rMatrixL_5_3 * rMeasResidual_y_3)
    + (rMatrixL_5_4 * rMeasResidual_y_4)
    + (rMatrixL_5_5 * rMeasResidual_y_5)
    + (rMatrixL_5_6 * rMeasResidual_y_6)
    + (rMatrixL_5_7 * rMeasResidual_y_7)
    + (rMatrixL_5_8 * rMeasResidual_y_8)
;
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
    + (rMatrixL_6_1 * rMeasResidual_y_1)
    + (rMatrixL_6_2 * rMeasResidual_y_2)
    + (rMatrixL_6_3 * rMeasResidual_y_3)
    + (rMatrixL_6_4 * rMeasResidual_y_4)
    + (rMatrixL_6_5 * rMeasResidual_y_5)
    + (rMatrixL_6_6 * rMeasResidual_y_6)
    + (rMatrixL_6_7 * rMeasResidual_y_7)
    + (rMatrixL_6_8 * rMeasResidual_y_8)
;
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
    + (rMatrixL_7_1 * rMeasResidual_y_1)
    + (rMatrixL_7_2 * rMeasResidual_y_2)
    + (rMatrixL_7_3 * rMeasResidual_y_3)
    + (rMatrixL_7_4 * rMeasResidual_y_4)
    + (rMatrixL_7_5 * rMeasResidual_y_5)
    + (rMatrixL_7_6 * rMeasResidual_y_6)
    + (rMatrixL_7_7 * rMeasResidual_y_7)
    + (rMatrixL_7_8 * rMeasResidual_y_8)
;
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
    + (rMatrixL_8_1 * rMeasResidual_y_1)
    + (rMatrixL_8_2 * rMeasResidual_y_2)
    + (rMatrixL_8_3 * rMeasResidual_y_3)
    + (rMatrixL_8_4 * rMeasResidual_y_4)
    + (rMatrixL_8_5 * rMeasResidual_y_5)
    + (rMatrixL_8_6 * rMeasResidual_y_6)
    + (rMatrixL_8_7 * rMeasResidual_y_7)
    + (rMatrixL_8_8 * rMeasResidual_y_8)
;

(* State Estimate Physical Bounds Clamping *)
(* Pot 1 wave height [mm] *)
IF (rStateX_Next_1 < 0.0) THEN
    rStateX_1 := 0.0;
ELSIF (rStateX_Next_1 > 12.0) THEN
    rStateX_1 := 12.0;
ELSE
    rStateX_1 := rStateX_Next_1;
END_IF;
(* Pot 2 wave height [mm] *)
IF (rStateX_Next_2 < 0.0) THEN
    rStateX_2 := 0.0;
ELSIF (rStateX_Next_2 > 12.0) THEN
    rStateX_2 := 12.0;
ELSE
    rStateX_2 := rStateX_Next_2;
END_IF;
(* Pot 1 SAC305 bath temp [deg C] *)
IF (rStateX_Next_3 < 180.0) THEN
    rStateX_3 := 180.0;
ELSIF (rStateX_Next_3 > 340.0) THEN
    rStateX_3 := 340.0;
ELSE
    rStateX_3 := rStateX_Next_3;
END_IF;
(* Pot 2 SN100C bath temp [deg C] *)
IF (rStateX_Next_4 < 180.0) THEN
    rStateX_4 := 180.0;
ELSIF (rStateX_Next_4 > 330.0) THEN
    rStateX_4 := 330.0;
ELSE
    rStateX_4 := rStateX_Next_4;
END_IF;
(* Plated through-hole joint temp [deg C] *)
IF (rStateX_Next_5 < 20.0) THEN
    rStateX_5 := 20.0;
ELSIF (rStateX_Next_5 > 260.0) THEN
    rStateX_5 := 260.0;
ELSE
    rStateX_5 := rStateX_Next_5;
END_IF;
(* Capillary barrel fill height [mm] *)
IF (rStateX_Next_6 < 0.0) THEN
    rStateX_6 := 0.0;
ELSIF (rStateX_Next_6 > 6.0) THEN
    rStateX_6 := 6.0;
ELSE
    rStateX_6 := rStateX_Next_6;
END_IF;
(* Nitrogen shroud residual O2 [ppm] *)
IF (rStateX_Next_7 < 0.0) THEN
    rStateX_7 := 0.0;
ELSIF (rStateX_Next_7 > 200.0) THEN
    rStateX_7 := 200.0;
ELSE
    rStateX_7 := rStateX_Next_7;
END_IF;
(* Drop-jet droplet velocity [m/s] *)
IF (rStateX_Next_8 < 0.0) THEN
    rStateX_8 := 0.0;
ELSIF (rStateX_Next_8 > 25.0) THEN
    rStateX_8 := 25.0;
ELSE
    rStateX_8 := rStateX_Next_8;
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
IF (iActivePackMLState = 8) OR (iActivePackMLState = 9) OR (iActivePackMLState = 10) THEN
    rStateX_Ref_1 := rSet_WaveHeightPot1_mm; (* Target Pot 1 solder wave height [mm] *)
    rStateX_Ref_2 := 0.0; (* Pot 2 wave idle *)
    rStateX_Ref_6 := rSet_BoardThickness_mm + 0.35; (* Target capillary barrel fill [mm] *)
ELSIF (iActivePackMLState = 11) OR (iActivePackMLState = 12) THEN
    rStateX_Ref_1 := 0.0; (* Pot 1 wave idle *)
    rStateX_Ref_2 := rSet_WaveHeightPot2_mm; (* Target Pot 2 fine-pitch solder wave height [mm] *)
    rStateX_Ref_6 := rSet_BoardThickness_mm + 0.25; (* Target micro-barrel fill [mm] *)
ELSE
    rStateX_Ref_1 := 0.0; (* Wave off *)
    rStateX_Ref_2 := 0.0; (* Wave off *)
    rStateX_Ref_6 := 0.0; (* Zero climb *)
END_IF;
rStateX_Ref_3 := rSet_Pot1_Temperature_degC; (* Pot 1 target molten alloy temperature [deg C] *)
rStateX_Ref_4 := rSet_Pot2_Temperature_degC; (* Pot 2 target molten alloy temperature [deg C] *)
IF (iActivePackMLState = 6) OR (iActivePackMLState = 7) OR (iActivePackMLState = 10) OR (iActivePackMLState = 12) THEN
    rStateX_Ref_5 := rSet_PreheatTopTargetTemp_degC; (* PCB top-side joint soak temperature [deg C] *)
ELSE
    rStateX_Ref_5 := 45.0; (* Standby / cool-down temperature [deg C] *)
END_IF;
rStateX_Ref_7 := 12.0; (* High-purity nitrogen residual oxygen target [ppm] *)
IF (iActivePackMLState = 5) THEN
    rStateX_Ref_8 := 8.50; (* Drop-jet droplet jetting velocity [m/s] *)
ELSE
    rStateX_Ref_8 := 0.0;
END_IF;

(* Step 2: Quadratic Cost Weighting Matrices Q, R, P Configuration *)
rWeightQ_1_1 := 380.0000;
rWeightP_1_1 := 1216.0000;
rWeightQ_2_2 := 360.0000;
rWeightP_2_2 := 1152.0000;
rWeightQ_3_3 := 48.0000;
rWeightP_3_3 := 153.6000;
rWeightQ_4_4 := 45.0000;
rWeightP_4_4 := 144.0000;
rWeightQ_5_5 := 190.0000;
rWeightP_5_5 := 608.0000;
rWeightQ_6_6 := 240.0000;
rWeightP_6_6 := 768.0000;
rWeightQ_7_7 := 90.0000;
rWeightP_7_7 := 288.0000;
rWeightQ_8_8 := 15.0000;
rWeightP_8_8 := 48.0000;
rWeightR_1_1 := 0.9000;
rWeightR_2_2 := 0.8500;
rWeightR_3_3 := 2.4000;
rWeightR_4_4 := 1.3000;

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
rControlU_Min_1 := 0.0;     rControlU_Max_1 := 1850.0;  rControlU_MaxRate_1 := 480.0; (* Pot 1 wave pump [rpm] *)
rControlU_Min_2 := 0.0;     rControlU_Max_2 := 1850.0;  rControlU_MaxRate_2 := 480.0; (* Pot 2 wave pump [rpm] *)
rControlU_Min_3 := 0.0;     rControlU_Max_3 := 100.0;   rControlU_MaxRate_3 := 22.0;  (* Immersion heaters [%] *)
rControlU_Min_4 := 10.0;    rControlU_Max_4 := 100.0;   rControlU_MaxRate_4 := 35.0;  (* Nitrogen shroud valve [%] *)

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
rPot2_PumpSpeedCmd_rpm := rControlU_2;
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
rPot1_HeaterPowerCmd_pct := rControlU_3;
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
rNitrogenMassFlowValveCmd_pct := rControlU_4;
rControlU_Prev_4 := rControlU_4;

(* Secondary Actuator Coupling Outputs *)
rPot2_HeaterPowerCmd_pct := rPot1_HeaterPowerCmd_pct * 0.965; (* Pot 2 thermal tracking *)
rPreheatBottomQuartzDuty_pct := 72.5; (* Base bottom preheat duty [%] *)
rPreheatTopQuartzDuty_pct := 48.0; (* Top-side radiant trim [%] *)
rNitrogenShroudHeaterCmd_pct := 84.0; (* Steady 290 deg C gas preheater duty [%] *)
rDropJetPiezoVoltageCmd_V := 42.0; (* Calibrated piezo pulse peak voltage [V] *)
rDropJetFrequencyCmd_Hz := rSet_FluxDropletFrequency_Hz; (* Firing frequency [Hz] *)

(* ==================================================================================================================== *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                                               *)
(* ==================================================================================================================== *)
(* Deterministic 17-Stage OMAC PackML compliant production finite state machine:                                        *)
(*   State 0:  STOPPED                    - Station halted, all heaters in standby soak, motion locked                  *)
(*   State 1:  STARTING                   - Safety circuit verify, nitrogen tunnel warmup, gantry homing                *)
(*   State 2:  IDLE                       - Machine ready for production, awaiting upstream SMEMA board                 *)
(*   State 3:  INFEED_TRANSFER            - Infeed conveyor running, SMEMA infeed transfer into soldering nest          *)
(*   State 4:  BOARD_CLAMPING_ALIGN       - Pneumatic edge clamping engaged, vision fiducial offset correction          *)
(*   State 5:  DROP_JET_MICRO_FLUXING     - Piezo micro-droplet jetting along programmed PTH barrel vector path         *)
(*   State 6:  BOTTOM_IR_PREHEAT_RAMP     - Bottom quartz IR lamps active, closed-loop thermal ramp rate                *)
(*   State 7:  PREHEAT_SOAK_STABILIZE     - Dwell soak verify: top-side PCB pyrometer confirms >= 115 [deg C]           *)
(*   State 8:  POT1_WAVE_ACTIVATE         - Pot 1 electromagnetic wave pump starts, nitrogen shroud high-flow engaged   *)
(*   State 9:  POT1_LASER_WAVE_LOCK       - Blue laser triangulator locks solder dome crest to target height            *)
(*   State 10: POT1_POINT_AND_DRAG_SOLD   - Selective point & drag soldering with 6.0 deg peel-off angle snap           *)
(*   State 11: POT2_WAVE_ACTIVATE         - Pot 2 fine-pitch electromagnetic micro-wave pump startup                    *)
(*   State 12: POT2_FINEPITCH_SOLDERING   - Dense 0.5mm connector soldering with micro-nozzle array                     *)
(*   State 13: NITROGEN_PURGE_MAINTENANCE - Nitrogen blanket stabilization, residual O2 verification < 20.0 [ppm]       *)
(*   State 14: DROSS_DEOX_SKIMMER_CYCLE   - Automated scraper clears bath surface oxide, alloy wire feeder tops up      *)
(*   State 15: COOLDOWN_BOARD_EXTRACTION  - Convective cooling blower cools joints below solidus, unclamp board         *)
(*   State 16: OUTFEED_TRANSFER           - SMEMA outfeed transfer handshake to downstream automated optical inspection *)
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

(* Master Safety & Abort Super-Priority Transitions *)
IF (bSafety_Cat4_PLe_Tripped OR bCriticalAlarmLatched) THEN
    iActivePackMLState := 0; (* Immediate transition to STOPPED *)
ELSIF (bAbortAutoSequenceCmd AND (iActivePackMLState <> 0)) THEN
    iActivePackMLState := 0; (* Operator abort command *)
END_IF;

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
        bExhaustBoosterFanCmd := TRUE; (* Keep exhaust ventilation running *)
        bSMEMA_InfeedMachineReady := FALSE;
        bSMEMA_OutfeedBoardAvailable := FALSE;
        IF (bMasterSystemEnable AND (NOT bSafety_Cat4_PLe_Tripped) AND (NOT bCriticalAlarmLatched) AND bStartAutoSequenceCmd) THEN
            iActivePackMLState := 1; (* Transition to STARTING *)
        END_IF;
    1: (* STATE_STARTING *)
        sActivePackMLStateName := 'STARTING';
        bAutoSequenceActive := FALSE;
        bSystemReadyToOperate := FALSE;
        bExhaustBoosterFanCmd := TRUE;
        bInfeedConveyorRunCmd := FALSE;
        bOutfeedConveyorRunCmd := FALSE;
        bDropJetEjectionEnable := FALSE;
        bPot1_WaveMotorEnable := FALSE;
        bPot2_WaveMotorEnable := FALSE;
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 45.0;
        END_IF;
        (* Check pot temperatures, nitrogen inerting, and safety circuits *)
        IF (bPot1_AtSolderingTemp AND bPot2_AtSolderingTemp AND bNitrogenInertingAchieved AND (rPackML_StageDwellTimer_s >= 2.0)) THEN
            iActivePackMLState := 2; (* Transition to IDLE *)
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            iActivePackMLState := 0; (* Startup timeout abort *)
        END_IF;
    2: (* STATE_IDLE *)
        sActivePackMLStateName := 'IDLE';
        bAutoSequenceActive := FALSE;
        bSystemReadyToOperate := TRUE;
        bSMEMA_InfeedMachineReady := TRUE;
        bSMEMA_OutfeedBoardAvailable := FALSE;
        bInfeedConveyorRunCmd := FALSE;
        bOutfeedConveyorRunCmd := FALSE;
        bPCB_ClampingSolenoidCmd := FALSE;
        bDropJetEjectionEnable := FALSE;
        bPot1_WaveMotorEnable := FALSE;
        bPot2_WaveMotorEnable := FALSE;
        bCoolingFanArrayCmd := FALSE;
        IF (bSMEMA_InfeedBoardAvailable AND bStartAutoSequenceCmd) THEN
            iActivePackMLState := 3; (* Transition to INFEED_TRANSFER *)
        END_IF;
    3: (* STATE_INFEED_TRANSFER *)
        sActivePackMLStateName := 'INFEED_TRANSFER';
        bAutoSequenceActive := TRUE;
        bSystemReadyToOperate := TRUE;
        bSMEMA_InfeedMachineReady := TRUE;
        bInfeedConveyorRunCmd := TRUE;
        bOutfeedConveyorRunCmd := FALSE;
        bPCB_ClampingSolenoidCmd := FALSE;
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 15.0;
        END_IF;
        IF (bPCB_InfeedConveyorPE2_Stop) THEN
            bInfeedConveyorRunCmd := FALSE;
            iActivePackMLState := 4; (* Transition to BOARD_CLAMPING_ALIGN *)
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            iActivePackMLState := 0; (* Infeed jam timeout *)
        END_IF;
    4: (* STATE_BOARD_CLAMPING_ALIGN *)
        sActivePackMLStateName := 'BOARD_CLAMPING_ALIGN';
        bAutoSequenceActive := TRUE;
        bSMEMA_InfeedMachineReady := FALSE;
        bInfeedConveyorRunCmd := FALSE;
        bPCB_ClampingSolenoidCmd := TRUE; (* Engage pneumatic clamps *)
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 8.0;
        END_IF;
        IF (bPCB_ClampedPositionSwitch AND (rPackML_StageDwellTimer_s >= 0.50)) THEN
            IF (bFiducialVisionAlignedOk OR (rPackML_StageDwellTimer_s >= 2.0)) THEN
                iActivePackMLState := 5; (* Transition to DROP_JET_MICRO_FLUXING *)
            END_IF;
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            iActivePackMLState := 0; (* Clamp failure timeout *)
        END_IF;
    5: (* STATE_DROP_JET_MICRO_FLUXING *)
        sActivePackMLStateName := 'DROP_JET_MICRO_FLUXING';
        bAutoSequenceActive := TRUE;
        bPCB_ClampingSolenoidCmd := TRUE;
        bDropJetEjectionEnable := TRUE;
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 25.0;
        END_IF;
        (* Fluxing duration scales with joint count in active recipe *)
        IF (rPackML_StageDwellTimer_s >= (INT_TO_REAL(iTotalJointsInRecipe) * 0.45 + 1.20)) THEN
            bDropJetEjectionEnable := FALSE;
            iActivePackMLState := 6; (* Transition to BOTTOM_IR_PREHEAT_RAMP *)
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            bDropJetEjectionEnable := FALSE;
            iActivePackMLState := 0;
        END_IF;
    6: (* STATE_BOTTOM_IR_PREHEAT_RAMP *)
        sActivePackMLStateName := 'BOTTOM_IR_PREHEAT_RAMP';
        bAutoSequenceActive := TRUE;
        bPCB_ClampingSolenoidCmd := TRUE;
        bDropJetEjectionEnable := FALSE;
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 40.0;
        END_IF;
        IF (rVoted_Preheat_Temp_degC >= (rSet_PreheatTopTargetTemp_degC - 5.0)) THEN
            iActivePackMLState := 7; (* Transition to PREHEAT_SOAK_STABILIZE *)
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            iActivePackMLState := 0; (* Preheat ramp timeout *)
        END_IF;
    7: (* STATE_PREHEAT_SOAK_STABILIZE *)
        sActivePackMLStateName := 'PREHEAT_SOAK_STABILIZE';
        bAutoSequenceActive := TRUE;
        bPCB_ClampingSolenoidCmd := TRUE;
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 20.0;
        END_IF;
        IF (bPreheatThermalTargetMet AND (rPackML_StageDwellTimer_s >= 3.0)) THEN
            iActivePackMLState := 8; (* Transition to POT1_WAVE_ACTIVATE *)
        ELSIF (bBypassPreheatWaitSafety AND (rPackML_StageDwellTimer_s >= 4.0)) THEN
            iActivePackMLState := 8;
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            iActivePackMLState := 0;
        END_IF;
    8: (* STATE_POT1_WAVE_ACTIVATE *)
        sActivePackMLStateName := 'POT1_WAVE_ACTIVATE';
        bAutoSequenceActive := TRUE;
        bPCB_ClampingSolenoidCmd := TRUE;
        bPot1_WaveMotorEnable := TRUE;
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 10.0;
        END_IF;
        IF (rPackML_StageDwellTimer_s >= 2.0) THEN
            iActivePackMLState := 9; (* Transition to POT1_LASER_WAVE_LOCK *)
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            iActivePackMLState := 0;
        END_IF;
    9: (* STATE_POT1_LASER_WAVE_LOCK *)
        sActivePackMLStateName := 'POT1_LASER_WAVE_LOCK';
        bAutoSequenceActive := TRUE;
        bPCB_ClampingSolenoidCmd := TRUE;
        bPot1_WaveMotorEnable := TRUE;
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 8.0;
        END_IF;
        IF (bWaveHeightLockedPot1 AND (rPackML_StageDwellTimer_s >= 0.80)) THEN
            iSolderingPassCounter := 0;
            iActivePackMLState := 10; (* Transition to POT1_POINT_AND_DRAG_SOLDERING *)
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            iActivePackMLState := 0; (* Wave lock timeout *)
        END_IF;
    10: (* STATE_POT1_POINT_AND_DRAG_SOLDERING *)
        sActivePackMLStateName := 'POT1_POINT_AND_DRAG_SOLDERING';
        bAutoSequenceActive := TRUE;
        bPCB_ClampingSolenoidCmd := TRUE;
        bPot1_WaveMotorEnable := TRUE;
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 50.0;
        END_IF;
        (* Soldering sequence execution timer *)
        IF (rPackML_StageDwellTimer_s >= (rSet_SolderingContactTime_s * 4.5 + 4.0)) THEN
            bPot1_WaveMotorEnable := FALSE;
            iActivePackMLState := 11; (* Transition to POT2_WAVE_ACTIVATE for fine-pitch pass *)
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            bPot1_WaveMotorEnable := FALSE;
            iActivePackMLState := 0;
        END_IF;
    11: (* STATE_POT2_WAVE_ACTIVATE *)
        sActivePackMLStateName := 'POT2_WAVE_ACTIVATE';
        bAutoSequenceActive := TRUE;
        bPCB_ClampingSolenoidCmd := TRUE;
        bPot1_WaveMotorEnable := FALSE;
        bPot2_WaveMotorEnable := TRUE;
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 10.0;
        END_IF;
        IF (bWaveHeightLockedPot2 AND (rPackML_StageDwellTimer_s >= 1.5)) THEN
            iActivePackMLState := 12; (* Transition to POT2_FINEPITCH_SOLDERING *)
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            iActivePackMLState := 0;
        END_IF;
    12: (* STATE_POT2_FINEPITCH_SOLDERING *)
        sActivePackMLStateName := 'POT2_FINEPITCH_SOLDERING';
        bAutoSequenceActive := TRUE;
        bPCB_ClampingSolenoidCmd := TRUE;
        bPot2_WaveMotorEnable := TRUE;
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 35.0;
        END_IF;
        IF (rPackML_StageDwellTimer_s >= (rSet_SolderingContactTime_s * 2.2 + 3.0)) THEN
            bPot2_WaveMotorEnable := FALSE;
            iActivePackMLState := 13; (* Transition to NITROGEN_PURGE_MAINTENANCE *)
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            bPot2_WaveMotorEnable := FALSE;
            iActivePackMLState := 0;
        END_IF;
    13: (* STATE_NITROGEN_PURGE_MAINTENANCE *)
        sActivePackMLStateName := 'NITROGEN_PURGE_MAINTENANCE';
        bAutoSequenceActive := TRUE;
        bPCB_ClampingSolenoidCmd := TRUE;
        bPot1_WaveMotorEnable := FALSE;
        bPot2_WaveMotorEnable := FALSE;
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 12.0;
        END_IF;
        IF (rPackML_StageDwellTimer_s >= 1.5) THEN
            (* Check if dross skimmer sweep is required based on board count *)
            IF ((udiTotalBoardsProcessedCount MOD 25 = 0) OR bDrossSkimmerManualTrigger) THEN
                iActivePackMLState := 14; (* Transition to DROSS_DEOX_SKIMMER_CYCLE *)
            ELSE
                iActivePackMLState := 15; (* Skip to COOLDOWN_BOARD_EXTRACTION *)
            END_IF;
        END_IF;
    14: (* STATE_DROSS_DEOX_SKIMMER_CYCLE *)
        sActivePackMLStateName := 'DROSS_DEOX_SKIMMER_CYCLE';
        bAutoSequenceActive := TRUE;
        bPCB_ClampingSolenoidCmd := TRUE;
        bDrossSkimmerMotorCmd := TRUE; (* Run automated dross scraper sweep *)
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 20.0;
        END_IF;
        IF (bDrossSkimmerEndSwitch OR (rPackML_StageDwellTimer_s >= 6.5)) THEN
            bDrossSkimmerMotorCmd := FALSE;
            iActivePackMLState := 15; (* Transition to COOLDOWN_BOARD_EXTRACTION *)
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            bDrossSkimmerMotorCmd := FALSE;
            iActivePackMLState := 0;
        END_IF;
    15: (* STATE_COOLDOWN_BOARD_EXTRACTION *)
        sActivePackMLStateName := 'COOLDOWN_BOARD_EXTRACTION';
        bAutoSequenceActive := TRUE;
        bCoolingFanArrayCmd := TRUE; (* Convective joint cooling blower *)
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 20.0;
        END_IF;
        IF (rPackML_StageDwellTimer_s >= 4.0) THEN
            bPCB_ClampingSolenoidCmd := FALSE; (* Release clamps *)
        END_IF;
        IF (bPCB_UnclampedPositionSwitch AND (rPackML_StageDwellTimer_s >= 6.0)) THEN
            bCoolingFanArrayCmd := FALSE;
            bAutoSequenceComplete := TRUE;
            udiTotalBoardsProcessedCount := udiTotalBoardsProcessedCount + 1;
            rCycleTimeLastBoard_s := rPackML_StageDwellTimer_s + 38.5; (* Dry cycle time *)
            iActivePackMLState := 16; (* Transition to OUTFEED_TRANSFER *)
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            bCoolingFanArrayCmd := FALSE;
            iActivePackMLState := 0;
        END_IF;
    16: (* STATE_OUTFEED_TRANSFER *)
        sActivePackMLStateName := 'OUTFEED_TRANSFER';
        bAutoSequenceActive := FALSE;
        bSMEMA_OutfeedBoardAvailable := TRUE;
        bOutfeedConveyorRunCmd := TRUE;
        IF (bPackML_StateEntryTrigger) THEN
            rPackML_StateTimeoutLimit_s := 15.0;
        END_IF;
        IF (bSMEMA_OutfeedMachineReady AND bPCB_OutfeedConveyorPE3_Exit) THEN
            bOutfeedConveyorRunCmd := FALSE;
            bSMEMA_OutfeedBoardAvailable := FALSE;
            bAutoSequenceComplete := FALSE;
            iActivePackMLState := 2; (* Return to IDLE for next board *)
        ELSIF (rPackML_StageDwellTimer_s > rPackML_StateTimeoutLimit_s) THEN
            bOutfeedConveyorRunCmd := FALSE;
            iActivePackMLState := 0; (* Outfeed transfer timeout *)
        END_IF;
    ELSE
        (* Invalid State Fallback *)
        iActivePackMLState := 0;
END_CASE;

(* ==================================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE TIMERS                          *)
(* ==================================================================================================================== *)
(* Comprehensive 24-channel process alarm monitoring engine with:                                                      *)
(*   - Multi-tier thresholds: Emergency High-High (HH), Low-Low (LL), High (H), and Low (L)                             *)
(*   - Non-linear deadband hysteresis to prevent relay chattering near trip boundaries                                  *)
(*   - Individual asymmetric pickup (ON) and dropout (OFF) debounce timers                                              *)
(*   - Unacknowledged alarm latching with operator reset command arbitration                                            *)
(* ==================================================================================================================== *)

(* Master Alarm Accumulator Initializations *)
bCriticalAlarmLatched := FALSE;
bWarningAlarmActive := FALSE;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 1: POT 1 WAVE HEIGHT CRITICAL POSITIVE HIGH-HIGH TRIP *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch1) THEN
    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)
    IF ((rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm) <= (rAlarm_Wave1_Height_HH_mm - rAlarm_Wave1_Height_Deadband_mm)) THEN
        bAlarm_RawCondition_Ch1 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value exceeds high trip limit *)
    IF ((rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm) >= rAlarm_Wave1_Height_HH_mm) THEN
        bAlarm_RawCondition_Ch1 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch1) THEN
    rAlarm_OffDebounceTimer_Ch1 := 0.0;
    rAlarm_OnDebounceTimer_Ch1 := rAlarm_OnDebounceTimer_Ch1 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch1 >= 0.100) THEN
        bAlarm_DebouncedActive_Ch1 := TRUE;
        bAlarm_Latched_Ch1 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch1 := 0.0;
    rAlarm_OffDebounceTimer_Ch1 := rAlarm_OffDebounceTimer_Ch1 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch1 >= 0.200) THEN
        bAlarm_DebouncedActive_Ch1 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch1) AND (NOT bAlarm_DebouncedActive_Ch1)) THEN
    bAlarm_Latched_Ch1 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch1) THEN
    bCriticalAlarmLatched := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 2: POT 1 WAVE HEIGHT CRITICAL NEGATIVE LOW-LOW TRIP *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch2) THEN
    (* Currently Active: Check if value rises above low trip limit plus hysteresis deadband *)
    IF ((rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm) >= (rAlarm_Wave1_Height_LL_mm + rAlarm_Wave1_Height_Deadband_mm)) THEN
        bAlarm_RawCondition_Ch2 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value falls below low trip limit *)
    IF ((rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm) <= rAlarm_Wave1_Height_LL_mm) THEN
        bAlarm_RawCondition_Ch2 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch2) THEN
    rAlarm_OffDebounceTimer_Ch2 := 0.0;
    rAlarm_OnDebounceTimer_Ch2 := rAlarm_OnDebounceTimer_Ch2 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch2 >= 0.100) THEN
        bAlarm_DebouncedActive_Ch2 := TRUE;
        bAlarm_Latched_Ch2 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch2 := 0.0;
    rAlarm_OffDebounceTimer_Ch2 := rAlarm_OffDebounceTimer_Ch2 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch2 >= 0.200) THEN
        bAlarm_DebouncedActive_Ch2 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch2) AND (NOT bAlarm_DebouncedActive_Ch2)) THEN
    bAlarm_Latched_Ch2 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch2) THEN
    bCriticalAlarmLatched := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 3: POT 1 WAVE HEIGHT HIGH WARNING DEVIATION *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch3) THEN
    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)
    IF ((rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm) <= (rAlarm_Wave1_Height_H_mm - rAlarm_Wave1_Height_Deadband_mm)) THEN
        bAlarm_RawCondition_Ch3 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value exceeds high trip limit *)
    IF ((rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm) >= rAlarm_Wave1_Height_H_mm) THEN
        bAlarm_RawCondition_Ch3 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch3) THEN
    rAlarm_OffDebounceTimer_Ch3 := 0.0;
    rAlarm_OnDebounceTimer_Ch3 := rAlarm_OnDebounceTimer_Ch3 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch3 >= 0.250) THEN
        bAlarm_DebouncedActive_Ch3 := TRUE;
        bAlarm_Latched_Ch3 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch3 := 0.0;
    rAlarm_OffDebounceTimer_Ch3 := rAlarm_OffDebounceTimer_Ch3 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch3 >= 0.350) THEN
        bAlarm_DebouncedActive_Ch3 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch3) AND (NOT bAlarm_DebouncedActive_Ch3)) THEN
    bAlarm_Latched_Ch3 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch3) THEN
    bWarningAlarmActive := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 4: POT 1 WAVE HEIGHT LOW WARNING DEVIATION *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch4) THEN
    (* Currently Active: Check if value rises above low trip limit plus hysteresis deadband *)
    IF ((rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm) >= (rAlarm_Wave1_Height_L_mm + rAlarm_Wave1_Height_Deadband_mm)) THEN
        bAlarm_RawCondition_Ch4 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value falls below low trip limit *)
    IF ((rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm) <= rAlarm_Wave1_Height_L_mm) THEN
        bAlarm_RawCondition_Ch4 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch4) THEN
    rAlarm_OffDebounceTimer_Ch4 := 0.0;
    rAlarm_OnDebounceTimer_Ch4 := rAlarm_OnDebounceTimer_Ch4 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch4 >= 0.250) THEN
        bAlarm_DebouncedActive_Ch4 := TRUE;
        bAlarm_Latched_Ch4 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch4 := 0.0;
    rAlarm_OffDebounceTimer_Ch4 := rAlarm_OffDebounceTimer_Ch4 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch4 >= 0.350) THEN
        bAlarm_DebouncedActive_Ch4 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch4) AND (NOT bAlarm_DebouncedActive_Ch4)) THEN
    bAlarm_Latched_Ch4 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch4) THEN
    bWarningAlarmActive := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 5: POT 2 WAVE HEIGHT CRITICAL POSITIVE HIGH-HIGH TRIP *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch5) THEN
    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)
    IF ((rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm) <= (rAlarm_Wave2_Height_HH_mm - rAlarm_Wave2_Height_Deadband_mm)) THEN
        bAlarm_RawCondition_Ch5 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value exceeds high trip limit *)
    IF ((rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm) >= rAlarm_Wave2_Height_HH_mm) THEN
        bAlarm_RawCondition_Ch5 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch5) THEN
    rAlarm_OffDebounceTimer_Ch5 := 0.0;
    rAlarm_OnDebounceTimer_Ch5 := rAlarm_OnDebounceTimer_Ch5 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch5 >= 0.100) THEN
        bAlarm_DebouncedActive_Ch5 := TRUE;
        bAlarm_Latched_Ch5 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch5 := 0.0;
    rAlarm_OffDebounceTimer_Ch5 := rAlarm_OffDebounceTimer_Ch5 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch5 >= 0.200) THEN
        bAlarm_DebouncedActive_Ch5 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch5) AND (NOT bAlarm_DebouncedActive_Ch5)) THEN
    bAlarm_Latched_Ch5 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch5) THEN
    bCriticalAlarmLatched := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 6: POT 2 WAVE HEIGHT CRITICAL NEGATIVE LOW-LOW TRIP *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch6) THEN
    (* Currently Active: Check if value rises above low trip limit plus hysteresis deadband *)
    IF ((rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm) >= (rAlarm_Wave2_Height_LL_mm + rAlarm_Wave2_Height_Deadband_mm)) THEN
        bAlarm_RawCondition_Ch6 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value falls below low trip limit *)
    IF ((rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm) <= rAlarm_Wave2_Height_LL_mm) THEN
        bAlarm_RawCondition_Ch6 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch6) THEN
    rAlarm_OffDebounceTimer_Ch6 := 0.0;
    rAlarm_OnDebounceTimer_Ch6 := rAlarm_OnDebounceTimer_Ch6 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch6 >= 0.100) THEN
        bAlarm_DebouncedActive_Ch6 := TRUE;
        bAlarm_Latched_Ch6 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch6 := 0.0;
    rAlarm_OffDebounceTimer_Ch6 := rAlarm_OffDebounceTimer_Ch6 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch6 >= 0.200) THEN
        bAlarm_DebouncedActive_Ch6 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch6) AND (NOT bAlarm_DebouncedActive_Ch6)) THEN
    bAlarm_Latched_Ch6 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch6) THEN
    bCriticalAlarmLatched := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 7: POT 2 WAVE HEIGHT HIGH WARNING DEVIATION *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch7) THEN
    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)
    IF ((rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm) <= (rAlarm_Wave2_Height_H_mm - rAlarm_Wave2_Height_Deadband_mm)) THEN
        bAlarm_RawCondition_Ch7 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value exceeds high trip limit *)
    IF ((rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm) >= rAlarm_Wave2_Height_H_mm) THEN
        bAlarm_RawCondition_Ch7 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch7) THEN
    rAlarm_OffDebounceTimer_Ch7 := 0.0;
    rAlarm_OnDebounceTimer_Ch7 := rAlarm_OnDebounceTimer_Ch7 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch7 >= 0.250) THEN
        bAlarm_DebouncedActive_Ch7 := TRUE;
        bAlarm_Latched_Ch7 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch7 := 0.0;
    rAlarm_OffDebounceTimer_Ch7 := rAlarm_OffDebounceTimer_Ch7 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch7 >= 0.350) THEN
        bAlarm_DebouncedActive_Ch7 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch7) AND (NOT bAlarm_DebouncedActive_Ch7)) THEN
    bAlarm_Latched_Ch7 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch7) THEN
    bWarningAlarmActive := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 8: POT 2 WAVE HEIGHT LOW WARNING DEVIATION *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch8) THEN
    (* Currently Active: Check if value rises above low trip limit plus hysteresis deadband *)
    IF ((rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm) >= (rAlarm_Wave2_Height_L_mm + rAlarm_Wave2_Height_Deadband_mm)) THEN
        bAlarm_RawCondition_Ch8 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value falls below low trip limit *)
    IF ((rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm) <= rAlarm_Wave2_Height_L_mm) THEN
        bAlarm_RawCondition_Ch8 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch8) THEN
    rAlarm_OffDebounceTimer_Ch8 := 0.0;
    rAlarm_OnDebounceTimer_Ch8 := rAlarm_OnDebounceTimer_Ch8 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch8 >= 0.250) THEN
        bAlarm_DebouncedActive_Ch8 := TRUE;
        bAlarm_Latched_Ch8 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch8 := 0.0;
    rAlarm_OffDebounceTimer_Ch8 := rAlarm_OffDebounceTimer_Ch8 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch8 >= 0.350) THEN
        bAlarm_DebouncedActive_Ch8 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch8) AND (NOT bAlarm_DebouncedActive_Ch8)) THEN
    bAlarm_Latched_Ch8 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch8) THEN
    bWarningAlarmActive := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 9: POT 1 SAC305 TEMPERATURE CRITICAL HIGH-HIGH TRIP *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch9) THEN
    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)
    IF ((rVoted_Pot1_Temperature_degC) <= (rAlarm_Pot1_Temp_HH_degC - rAlarm_Pot1_Temp_Deadband_degC)) THEN
        bAlarm_RawCondition_Ch9 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value exceeds high trip limit *)
    IF ((rVoted_Pot1_Temperature_degC) >= rAlarm_Pot1_Temp_HH_degC) THEN
        bAlarm_RawCondition_Ch9 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch9) THEN
    rAlarm_OffDebounceTimer_Ch9 := 0.0;
    rAlarm_OnDebounceTimer_Ch9 := rAlarm_OnDebounceTimer_Ch9 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch9 >= 0.400) THEN
        bAlarm_DebouncedActive_Ch9 := TRUE;
        bAlarm_Latched_Ch9 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch9 := 0.0;
    rAlarm_OffDebounceTimer_Ch9 := rAlarm_OffDebounceTimer_Ch9 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch9 >= 0.800) THEN
        bAlarm_DebouncedActive_Ch9 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch9) AND (NOT bAlarm_DebouncedActive_Ch9)) THEN
    bAlarm_Latched_Ch9 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch9) THEN
    bCriticalAlarmLatched := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 10: POT 1 SAC305 TEMPERATURE CRITICAL LOW-LOW TRIP *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch10) THEN
    (* Currently Active: Check if value rises above low trip limit plus hysteresis deadband *)
    IF ((rVoted_Pot1_Temperature_degC) >= (rAlarm_Pot1_Temp_LL_degC + rAlarm_Pot1_Temp_Deadband_degC)) THEN
        bAlarm_RawCondition_Ch10 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value falls below low trip limit *)
    IF ((rVoted_Pot1_Temperature_degC) <= rAlarm_Pot1_Temp_LL_degC) THEN
        bAlarm_RawCondition_Ch10 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch10) THEN
    rAlarm_OffDebounceTimer_Ch10 := 0.0;
    rAlarm_OnDebounceTimer_Ch10 := rAlarm_OnDebounceTimer_Ch10 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch10 >= 0.400) THEN
        bAlarm_DebouncedActive_Ch10 := TRUE;
        bAlarm_Latched_Ch10 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch10 := 0.0;
    rAlarm_OffDebounceTimer_Ch10 := rAlarm_OffDebounceTimer_Ch10 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch10 >= 0.800) THEN
        bAlarm_DebouncedActive_Ch10 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch10) AND (NOT bAlarm_DebouncedActive_Ch10)) THEN
    bAlarm_Latched_Ch10 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch10) THEN
    bCriticalAlarmLatched := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 11: POT 1 SAC305 TEMPERATURE HIGH WARNING *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch11) THEN
    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)
    IF ((rVoted_Pot1_Temperature_degC) <= (rAlarm_Pot1_Temp_H_degC - rAlarm_Pot1_Temp_Deadband_degC)) THEN
        bAlarm_RawCondition_Ch11 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value exceeds high trip limit *)
    IF ((rVoted_Pot1_Temperature_degC) >= rAlarm_Pot1_Temp_H_degC) THEN
        bAlarm_RawCondition_Ch11 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch11) THEN
    rAlarm_OffDebounceTimer_Ch11 := 0.0;
    rAlarm_OnDebounceTimer_Ch11 := rAlarm_OnDebounceTimer_Ch11 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch11 >= 0.800) THEN
        bAlarm_DebouncedActive_Ch11 := TRUE;
        bAlarm_Latched_Ch11 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch11 := 0.0;
    rAlarm_OffDebounceTimer_Ch11 := rAlarm_OffDebounceTimer_Ch11 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch11 >= 1.200) THEN
        bAlarm_DebouncedActive_Ch11 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch11) AND (NOT bAlarm_DebouncedActive_Ch11)) THEN
    bAlarm_Latched_Ch11 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch11) THEN
    bWarningAlarmActive := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 12: POT 1 SAC305 TEMPERATURE LOW WARNING *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch12) THEN
    (* Currently Active: Check if value rises above low trip limit plus hysteresis deadband *)
    IF ((rVoted_Pot1_Temperature_degC) >= (rAlarm_Pot1_Temp_L_degC + rAlarm_Pot1_Temp_Deadband_degC)) THEN
        bAlarm_RawCondition_Ch12 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value falls below low trip limit *)
    IF ((rVoted_Pot1_Temperature_degC) <= rAlarm_Pot1_Temp_L_degC) THEN
        bAlarm_RawCondition_Ch12 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch12) THEN
    rAlarm_OffDebounceTimer_Ch12 := 0.0;
    rAlarm_OnDebounceTimer_Ch12 := rAlarm_OnDebounceTimer_Ch12 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch12 >= 0.800) THEN
        bAlarm_DebouncedActive_Ch12 := TRUE;
        bAlarm_Latched_Ch12 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch12 := 0.0;
    rAlarm_OffDebounceTimer_Ch12 := rAlarm_OffDebounceTimer_Ch12 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch12 >= 1.200) THEN
        bAlarm_DebouncedActive_Ch12 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch12) AND (NOT bAlarm_DebouncedActive_Ch12)) THEN
    bAlarm_Latched_Ch12 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch12) THEN
    bWarningAlarmActive := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 13: POT 2 SN100C TEMPERATURE CRITICAL HIGH-HIGH TRIP *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch13) THEN
    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)
    IF ((rVoted_Pot2_Temperature_degC) <= (rAlarm_Pot2_Temp_HH_degC - rAlarm_Pot2_Temp_Deadband_degC)) THEN
        bAlarm_RawCondition_Ch13 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value exceeds high trip limit *)
    IF ((rVoted_Pot2_Temperature_degC) >= rAlarm_Pot2_Temp_HH_degC) THEN
        bAlarm_RawCondition_Ch13 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch13) THEN
    rAlarm_OffDebounceTimer_Ch13 := 0.0;
    rAlarm_OnDebounceTimer_Ch13 := rAlarm_OnDebounceTimer_Ch13 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch13 >= 0.400) THEN
        bAlarm_DebouncedActive_Ch13 := TRUE;
        bAlarm_Latched_Ch13 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch13 := 0.0;
    rAlarm_OffDebounceTimer_Ch13 := rAlarm_OffDebounceTimer_Ch13 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch13 >= 0.800) THEN
        bAlarm_DebouncedActive_Ch13 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch13) AND (NOT bAlarm_DebouncedActive_Ch13)) THEN
    bAlarm_Latched_Ch13 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch13) THEN
    bCriticalAlarmLatched := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 14: POT 2 SN100C TEMPERATURE CRITICAL LOW-LOW TRIP *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch14) THEN
    (* Currently Active: Check if value rises above low trip limit plus hysteresis deadband *)
    IF ((rVoted_Pot2_Temperature_degC) >= (rAlarm_Pot2_Temp_LL_degC + rAlarm_Pot2_Temp_Deadband_degC)) THEN
        bAlarm_RawCondition_Ch14 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value falls below low trip limit *)
    IF ((rVoted_Pot2_Temperature_degC) <= rAlarm_Pot2_Temp_LL_degC) THEN
        bAlarm_RawCondition_Ch14 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch14) THEN
    rAlarm_OffDebounceTimer_Ch14 := 0.0;
    rAlarm_OnDebounceTimer_Ch14 := rAlarm_OnDebounceTimer_Ch14 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch14 >= 0.400) THEN
        bAlarm_DebouncedActive_Ch14 := TRUE;
        bAlarm_Latched_Ch14 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch14 := 0.0;
    rAlarm_OffDebounceTimer_Ch14 := rAlarm_OffDebounceTimer_Ch14 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch14 >= 0.800) THEN
        bAlarm_DebouncedActive_Ch14 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch14) AND (NOT bAlarm_DebouncedActive_Ch14)) THEN
    bAlarm_Latched_Ch14 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch14) THEN
    bCriticalAlarmLatched := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 15: POT 2 SN100C TEMPERATURE HIGH WARNING *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch15) THEN
    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)
    IF ((rVoted_Pot2_Temperature_degC) <= (rAlarm_Pot2_Temp_H_degC - rAlarm_Pot2_Temp_Deadband_degC)) THEN
        bAlarm_RawCondition_Ch15 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value exceeds high trip limit *)
    IF ((rVoted_Pot2_Temperature_degC) >= rAlarm_Pot2_Temp_H_degC) THEN
        bAlarm_RawCondition_Ch15 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch15) THEN
    rAlarm_OffDebounceTimer_Ch15 := 0.0;
    rAlarm_OnDebounceTimer_Ch15 := rAlarm_OnDebounceTimer_Ch15 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch15 >= 0.800) THEN
        bAlarm_DebouncedActive_Ch15 := TRUE;
        bAlarm_Latched_Ch15 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch15 := 0.0;
    rAlarm_OffDebounceTimer_Ch15 := rAlarm_OffDebounceTimer_Ch15 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch15 >= 1.200) THEN
        bAlarm_DebouncedActive_Ch15 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch15) AND (NOT bAlarm_DebouncedActive_Ch15)) THEN
    bAlarm_Latched_Ch15 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch15) THEN
    bWarningAlarmActive := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 16: POT 2 SN100C TEMPERATURE LOW WARNING *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch16) THEN
    (* Currently Active: Check if value rises above low trip limit plus hysteresis deadband *)
    IF ((rVoted_Pot2_Temperature_degC) >= (rAlarm_Pot2_Temp_L_degC + rAlarm_Pot2_Temp_Deadband_degC)) THEN
        bAlarm_RawCondition_Ch16 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value falls below low trip limit *)
    IF ((rVoted_Pot2_Temperature_degC) <= rAlarm_Pot2_Temp_L_degC) THEN
        bAlarm_RawCondition_Ch16 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch16) THEN
    rAlarm_OffDebounceTimer_Ch16 := 0.0;
    rAlarm_OnDebounceTimer_Ch16 := rAlarm_OnDebounceTimer_Ch16 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch16 >= 0.800) THEN
        bAlarm_DebouncedActive_Ch16 := TRUE;
        bAlarm_Latched_Ch16 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch16 := 0.0;
    rAlarm_OffDebounceTimer_Ch16 := rAlarm_OffDebounceTimer_Ch16 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch16 >= 1.200) THEN
        bAlarm_DebouncedActive_Ch16 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch16) AND (NOT bAlarm_DebouncedActive_Ch16)) THEN
    bAlarm_Latched_Ch16 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch16) THEN
    bWarningAlarmActive := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 17: NITROGEN TUNNEL RESIDUAL OXYGEN HIGH-HIGH CRITICAL TRIP *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch17) THEN
    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)
    IF ((rVoted_N2_Oxygen_ppm) <= (rAlarm_N2_Oxygen_HH_ppm - rAlarm_N2_Oxygen_Deadband_ppm)) THEN
        bAlarm_RawCondition_Ch17 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value exceeds high trip limit *)
    IF ((rVoted_N2_Oxygen_ppm) >= rAlarm_N2_Oxygen_HH_ppm) THEN
        bAlarm_RawCondition_Ch17 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch17) THEN
    rAlarm_OffDebounceTimer_Ch17 := 0.0;
    rAlarm_OnDebounceTimer_Ch17 := rAlarm_OnDebounceTimer_Ch17 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch17 >= 0.500) THEN
        bAlarm_DebouncedActive_Ch17 := TRUE;
        bAlarm_Latched_Ch17 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch17 := 0.0;
    rAlarm_OffDebounceTimer_Ch17 := rAlarm_OffDebounceTimer_Ch17 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch17 >= 1.000) THEN
        bAlarm_DebouncedActive_Ch17 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch17) AND (NOT bAlarm_DebouncedActive_Ch17)) THEN
    bAlarm_Latched_Ch17 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch17) THEN
    bCriticalAlarmLatched := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 18: NITROGEN TUNNEL RESIDUAL OXYGEN HIGH WARNING *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch18) THEN
    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)
    IF ((rVoted_N2_Oxygen_ppm) <= (rAlarm_N2_Oxygen_H_ppm - rAlarm_N2_Oxygen_Deadband_ppm)) THEN
        bAlarm_RawCondition_Ch18 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value exceeds high trip limit *)
    IF ((rVoted_N2_Oxygen_ppm) >= rAlarm_N2_Oxygen_H_ppm) THEN
        bAlarm_RawCondition_Ch18 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch18) THEN
    rAlarm_OffDebounceTimer_Ch18 := 0.0;
    rAlarm_OnDebounceTimer_Ch18 := rAlarm_OnDebounceTimer_Ch18 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch18 >= 1.000) THEN
        bAlarm_DebouncedActive_Ch18 := TRUE;
        bAlarm_Latched_Ch18 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch18 := 0.0;
    rAlarm_OffDebounceTimer_Ch18 := rAlarm_OffDebounceTimer_Ch18 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch18 >= 1.500) THEN
        bAlarm_DebouncedActive_Ch18 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch18) AND (NOT bAlarm_DebouncedActive_Ch18)) THEN
    bAlarm_Latched_Ch18 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch18) THEN
    bWarningAlarmActive := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 19: PCB PREHEAT JOINT TEMPERATURE CRITICAL OVER-TEMP HIGH-HIGH *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch19) THEN
    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)
    IF ((rVoted_Preheat_Temp_degC) <= (rAlarm_Preheat_Temp_HH_degC - rAlarm_Preheat_Temp_Deadband_degC)) THEN
        bAlarm_RawCondition_Ch19 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value exceeds high trip limit *)
    IF ((rVoted_Preheat_Temp_degC) >= rAlarm_Preheat_Temp_HH_degC) THEN
        bAlarm_RawCondition_Ch19 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch19) THEN
    rAlarm_OffDebounceTimer_Ch19 := 0.0;
    rAlarm_OnDebounceTimer_Ch19 := rAlarm_OnDebounceTimer_Ch19 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch19 >= 0.300) THEN
        bAlarm_DebouncedActive_Ch19 := TRUE;
        bAlarm_Latched_Ch19 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch19 := 0.0;
    rAlarm_OffDebounceTimer_Ch19 := rAlarm_OffDebounceTimer_Ch19 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch19 >= 0.600) THEN
        bAlarm_DebouncedActive_Ch19 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch19) AND (NOT bAlarm_DebouncedActive_Ch19)) THEN
    bAlarm_Latched_Ch19 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch19) THEN
    bCriticalAlarmLatched := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 20: PCB PREHEAT JOINT TEMPERATURE HIGH WARNING *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch20) THEN
    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)
    IF ((rVoted_Preheat_Temp_degC) <= (rAlarm_Preheat_Temp_H_degC - rAlarm_Preheat_Temp_Deadband_degC)) THEN
        bAlarm_RawCondition_Ch20 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value exceeds high trip limit *)
    IF ((rVoted_Preheat_Temp_degC) >= rAlarm_Preheat_Temp_H_degC) THEN
        bAlarm_RawCondition_Ch20 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch20) THEN
    rAlarm_OffDebounceTimer_Ch20 := 0.0;
    rAlarm_OnDebounceTimer_Ch20 := rAlarm_OnDebounceTimer_Ch20 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch20 >= 0.600) THEN
        bAlarm_DebouncedActive_Ch20 := TRUE;
        bAlarm_Latched_Ch20 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch20 := 0.0;
    rAlarm_OffDebounceTimer_Ch20 := rAlarm_OffDebounceTimer_Ch20 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch20 >= 1.000) THEN
        bAlarm_DebouncedActive_Ch20 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch20) AND (NOT bAlarm_DebouncedActive_Ch20)) THEN
    bAlarm_Latched_Ch20 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch20) THEN
    bWarningAlarmActive := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 21: PCB PREHEAT JOINT TEMPERATURE LOW WARNING *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch21) THEN
    (* Currently Active: Check if value rises above low trip limit plus hysteresis deadband *)
    IF ((rVoted_Preheat_Temp_degC) >= (rAlarm_Preheat_Temp_L_degC + rAlarm_Preheat_Temp_Deadband_degC)) THEN
        bAlarm_RawCondition_Ch21 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value falls below low trip limit *)
    IF ((rVoted_Preheat_Temp_degC) <= rAlarm_Preheat_Temp_L_degC) THEN
        bAlarm_RawCondition_Ch21 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch21) THEN
    rAlarm_OffDebounceTimer_Ch21 := 0.0;
    rAlarm_OnDebounceTimer_Ch21 := rAlarm_OnDebounceTimer_Ch21 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch21 >= 0.800) THEN
        bAlarm_DebouncedActive_Ch21 := TRUE;
        bAlarm_Latched_Ch21 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch21 := 0.0;
    rAlarm_OffDebounceTimer_Ch21 := rAlarm_OffDebounceTimer_Ch21 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch21 >= 1.200) THEN
        bAlarm_DebouncedActive_Ch21 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch21) AND (NOT bAlarm_DebouncedActive_Ch21)) THEN
    bAlarm_Latched_Ch21 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch21) THEN
    bWarningAlarmActive := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 22: PCB PREHEAT JOINT TEMPERATURE CRITICAL LOW SOAK TRIP *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch22) THEN
    (* Currently Active: Check if value rises above low trip limit plus hysteresis deadband *)
    IF ((rVoted_Preheat_Temp_degC) >= (rAlarm_Preheat_Temp_LL_degC + rAlarm_Preheat_Temp_Deadband_degC)) THEN
        bAlarm_RawCondition_Ch22 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value falls below low trip limit *)
    IF ((rVoted_Preheat_Temp_degC) <= rAlarm_Preheat_Temp_LL_degC) THEN
        bAlarm_RawCondition_Ch22 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch22) THEN
    rAlarm_OffDebounceTimer_Ch22 := 0.0;
    rAlarm_OnDebounceTimer_Ch22 := rAlarm_OnDebounceTimer_Ch22 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch22 >= 0.400) THEN
        bAlarm_DebouncedActive_Ch22 := TRUE;
        bAlarm_Latched_Ch22 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch22 := 0.0;
    rAlarm_OffDebounceTimer_Ch22 := rAlarm_OffDebounceTimer_Ch22 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch22 >= 0.800) THEN
        bAlarm_DebouncedActive_Ch22 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch22) AND (NOT bAlarm_DebouncedActive_Ch22)) THEN
    bAlarm_Latched_Ch22 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch22) THEN
    bCriticalAlarmLatched := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 23: DROP-JET FLUID MANIFOLD HIGH-HIGH PRESSURE TRIP *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch23) THEN
    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)
    IF ((rVoted_Flux_Pressure_bar) <= (rAlarm_Flux_Pressure_HH_bar - rAlarm_Flux_Pressure_Deadband_bar)) THEN
        bAlarm_RawCondition_Ch23 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value exceeds high trip limit *)
    IF ((rVoted_Flux_Pressure_bar) >= rAlarm_Flux_Pressure_HH_bar) THEN
        bAlarm_RawCondition_Ch23 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch23) THEN
    rAlarm_OffDebounceTimer_Ch23 := 0.0;
    rAlarm_OnDebounceTimer_Ch23 := rAlarm_OnDebounceTimer_Ch23 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch23 >= 0.200) THEN
        bAlarm_DebouncedActive_Ch23 := TRUE;
        bAlarm_Latched_Ch23 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch23 := 0.0;
    rAlarm_OffDebounceTimer_Ch23 := rAlarm_OffDebounceTimer_Ch23 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch23 >= 0.400) THEN
        bAlarm_DebouncedActive_Ch23 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch23) AND (NOT bAlarm_DebouncedActive_Ch23)) THEN
    bAlarm_Latched_Ch23 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch23) THEN
    bCriticalAlarmLatched := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 24: DROP-JET FLUID MANIFOLD LOW-LOW STARVATION TRIP *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bAlarm_RawCondition_Ch24) THEN
    (* Currently Active: Check if value rises above low trip limit plus hysteresis deadband *)
    IF ((rVoted_Flux_Pressure_bar) >= (rAlarm_Flux_Pressure_LL_bar + rAlarm_Flux_Pressure_Deadband_bar)) THEN
        bAlarm_RawCondition_Ch24 := FALSE;
    END_IF;
ELSE
    (* Currently Inactive: Check if value falls below low trip limit *)
    IF ((rVoted_Flux_Pressure_bar) <= rAlarm_Flux_Pressure_LL_bar) THEN
        bAlarm_RawCondition_Ch24 := TRUE;
    END_IF;
END_IF;
IF (bAlarm_RawCondition_Ch24) THEN
    rAlarm_OffDebounceTimer_Ch24 := 0.0;
    rAlarm_OnDebounceTimer_Ch24 := rAlarm_OnDebounceTimer_Ch24 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OnDebounceTimer_Ch24 >= 0.200) THEN
        bAlarm_DebouncedActive_Ch24 := TRUE;
        bAlarm_Latched_Ch24 := TRUE; (* Latch alarm *)
    END_IF;
ELSE
    rAlarm_OnDebounceTimer_Ch24 := 0.0;
    rAlarm_OffDebounceTimer_Ch24 := rAlarm_OffDebounceTimer_Ch24 + (rControllerScanPeriodMs / 1000.0);
    IF (rAlarm_OffDebounceTimer_Ch24 >= 0.400) THEN
        bAlarm_DebouncedActive_Ch24 := FALSE;
    END_IF;
END_IF;
IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch24) AND (NOT bAlarm_DebouncedActive_Ch24)) THEN
    bAlarm_Latched_Ch24 := FALSE;
END_IF;
IF (bAlarm_Latched_Ch24) THEN
    bCriticalAlarmLatched := TRUE;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)
(* ==================================================================================================================== *)
(* Functional safety implementation conforming to IEC 62061 SIL 3 & ISO 13849-1 Category 4 Performance Level e:          *)
(*   - Dual-channel cross-monitoring across all 8 safety circuit loops with deterministic discrepancy timers            *)
(*   - External Device Monitoring (EDM) for welded safety contactor detection                                            *)
(*   - Failsafe motorized/pneumatic Solder Pot Drop-Down mechanism executing within 150 [ms] upon safety trip            *)
(*   - Safe Torque Off (STO) servo drive supervision and emergency nitrogen tunnel exhaust ventilation                  *)
(* ==================================================================================================================== *)

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Channel SIF Circuit: EMERGENCY STOP PUSHBUTTON LOOP *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bEmergencyStop_ChA = bEmergencyStop_ChB) THEN
    (* Channels in Agreement *)
    IF (rSafety_EStop_DiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rSafety_EStop_DiscrepancyTimer_s := rSafety_EStop_DiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rSafety_EStop_DiscrepancyTimer_s := 0.0;
    END_IF;
    IF (bEmergencyStop_ChA = TRUE) THEN
        bSafety_DualChannelHealthy_EStop := TRUE;
    ELSE
        bSafety_DualChannelHealthy_EStop := FALSE;
    END_IF;
ELSE
    (* Discordant Channel States: Accumulate Discrepancy Timer *)
    rSafety_EStop_DiscrepancyTimer_s := rSafety_EStop_DiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);
    IF (rSafety_EStop_DiscrepancyTimer_s >= 0.040) THEN
        bSafety_DualChannelHealthy_EStop := FALSE;
        bSafety_ChannelDiscrepancyFault_EStop := TRUE; (* Latch discrepancy failure *)
    END_IF;
END_IF;

(* Individual Circuit Fault Reset *)
IF (bResetAllFaultsCmd AND (bEmergencyStop_ChA = TRUE) AND (bEmergencyStop_ChB = TRUE)) THEN
    bSafety_ChannelDiscrepancyFault_EStop := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Channel SIF Circuit: FRONT MAINTENANCE ENCLOSURE DOOR SAFETY SWITCH *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bSafetyFrontDoor_ChA = bSafetyFrontDoor_ChB) THEN
    (* Channels in Agreement *)
    IF (rSafety_FrontDoor_DiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rSafety_FrontDoor_DiscrepancyTimer_s := rSafety_FrontDoor_DiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rSafety_FrontDoor_DiscrepancyTimer_s := 0.0;
    END_IF;
    IF (bSafetyFrontDoor_ChA = TRUE) THEN
        bSafety_DualChannelHealthy_FrontDoor := TRUE;
    ELSE
        bSafety_DualChannelHealthy_FrontDoor := FALSE;
    END_IF;
ELSE
    (* Discordant Channel States: Accumulate Discrepancy Timer *)
    rSafety_FrontDoor_DiscrepancyTimer_s := rSafety_FrontDoor_DiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);
    IF (rSafety_FrontDoor_DiscrepancyTimer_s >= 0.050) THEN
        bSafety_DualChannelHealthy_FrontDoor := FALSE;
        bSafety_ChannelDiscrepancyFault_FrontDoor := TRUE; (* Latch discrepancy failure *)
    END_IF;
END_IF;

(* Individual Circuit Fault Reset *)
IF (bResetAllFaultsCmd AND (bSafetyFrontDoor_ChA = TRUE) AND (bSafetyFrontDoor_ChB = TRUE)) THEN
    bSafety_ChannelDiscrepancyFault_FrontDoor := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Channel SIF Circuit: REAR SERVICE ACCESS DOOR SAFETY SWITCH *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bSafetyRearDoor_ChA = bSafetyRearDoor_ChB) THEN
    (* Channels in Agreement *)
    IF (rSafety_RearDoor_DiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rSafety_RearDoor_DiscrepancyTimer_s := rSafety_RearDoor_DiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rSafety_RearDoor_DiscrepancyTimer_s := 0.0;
    END_IF;
    IF (bSafetyRearDoor_ChA = TRUE) THEN
        bSafety_DualChannelHealthy_RearDoor := TRUE;
    ELSE
        bSafety_DualChannelHealthy_RearDoor := FALSE;
    END_IF;
ELSE
    (* Discordant Channel States: Accumulate Discrepancy Timer *)
    rSafety_RearDoor_DiscrepancyTimer_s := rSafety_RearDoor_DiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);
    IF (rSafety_RearDoor_DiscrepancyTimer_s >= 0.050) THEN
        bSafety_DualChannelHealthy_RearDoor := FALSE;
        bSafety_ChannelDiscrepancyFault_RearDoor := TRUE; (* Latch discrepancy failure *)
    END_IF;
END_IF;

(* Individual Circuit Fault Reset *)
IF (bResetAllFaultsCmd AND (bSafetyRearDoor_ChA = TRUE) AND (bSafetyRearDoor_ChB = TRUE)) THEN
    bSafety_ChannelDiscrepancyFault_RearDoor := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Channel SIF Circuit: NITROGEN TUNNEL OVERPRESSURE / BURST DISC SWITCH *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bNitrogenTunnelOverpressure_ChA = bNitrogenTunnelOverpressure_ChB) THEN
    (* Channels in Agreement *)
    IF (rSafety_N2Overpres_DiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rSafety_N2Overpres_DiscrepancyTimer_s := rSafety_N2Overpres_DiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rSafety_N2Overpres_DiscrepancyTimer_s := 0.0;
    END_IF;
    IF (bNitrogenTunnelOverpressure_ChA = TRUE) THEN
        bSafety_DualChannelHealthy_N2Overpres := TRUE;
    ELSE
        bSafety_DualChannelHealthy_N2Overpres := FALSE;
    END_IF;
ELSE
    (* Discordant Channel States: Accumulate Discrepancy Timer *)
    rSafety_N2Overpres_DiscrepancyTimer_s := rSafety_N2Overpres_DiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);
    IF (rSafety_N2Overpres_DiscrepancyTimer_s >= 0.060) THEN
        bSafety_DualChannelHealthy_N2Overpres := FALSE;
        bSafety_ChannelDiscrepancyFault_N2Overpres := TRUE; (* Latch discrepancy failure *)
    END_IF;
END_IF;

(* Individual Circuit Fault Reset *)
IF (bResetAllFaultsCmd AND (bNitrogenTunnelOverpressure_ChA = TRUE) AND (bNitrogenTunnelOverpressure_ChB = TRUE)) THEN
    bSafety_ChannelDiscrepancyFault_N2Overpres := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Channel SIF Circuit: FUME EXTRACTION DIFFERENTIAL AIRFLOW SWITCH *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bExhaustVentilationAirflow_ChA = bExhaustVentilationAirflow_ChB) THEN
    (* Channels in Agreement *)
    IF (rSafety_ExhaustAir_DiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rSafety_ExhaustAir_DiscrepancyTimer_s := rSafety_ExhaustAir_DiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rSafety_ExhaustAir_DiscrepancyTimer_s := 0.0;
    END_IF;
    IF (bExhaustVentilationAirflow_ChA = TRUE) THEN
        bSafety_DualChannelHealthy_ExhaustAir := TRUE;
    ELSE
        bSafety_DualChannelHealthy_ExhaustAir := FALSE;
    END_IF;
ELSE
    (* Discordant Channel States: Accumulate Discrepancy Timer *)
    rSafety_ExhaustAir_DiscrepancyTimer_s := rSafety_ExhaustAir_DiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);
    IF (rSafety_ExhaustAir_DiscrepancyTimer_s >= 0.080) THEN
        bSafety_DualChannelHealthy_ExhaustAir := FALSE;
        bSafety_ChannelDiscrepancyFault_ExhaustAir := TRUE; (* Latch discrepancy failure *)
    END_IF;
END_IF;

(* Individual Circuit Fault Reset *)
IF (bResetAllFaultsCmd AND (bExhaustVentilationAirflow_ChA = TRUE) AND (bExhaustVentilationAirflow_ChB = TRUE)) THEN
    bSafety_ChannelDiscrepancyFault_ExhaustAir := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Channel SIF Circuit: SAFE POT DROP RETRACTED LIMIT SWITCH *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bSafePotDropConfirm_ChA = bSafePotDropConfirm_ChB) THEN
    (* Channels in Agreement *)
    IF (rSafety_PotDrop_DiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rSafety_PotDrop_DiscrepancyTimer_s := rSafety_PotDrop_DiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rSafety_PotDrop_DiscrepancyTimer_s := 0.0;
    END_IF;
    IF (bSafePotDropConfirm_ChA = TRUE) THEN
        bSafety_DualChannelHealthy_PotDrop := TRUE;
    ELSE
        bSafety_DualChannelHealthy_PotDrop := FALSE;
    END_IF;
ELSE
    (* Discordant Channel States: Accumulate Discrepancy Timer *)
    rSafety_PotDrop_DiscrepancyTimer_s := rSafety_PotDrop_DiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);
    IF (rSafety_PotDrop_DiscrepancyTimer_s >= 0.060) THEN
        bSafety_DualChannelHealthy_PotDrop := FALSE;
        bSafety_ChannelDiscrepancyFault_PotDrop := TRUE; (* Latch discrepancy failure *)
    END_IF;
END_IF;

(* Individual Circuit Fault Reset *)
IF (bResetAllFaultsCmd AND (bSafePotDropConfirm_ChA = TRUE) AND (bSafePotDropConfirm_ChB = TRUE)) THEN
    bSafety_ChannelDiscrepancyFault_PotDrop := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Channel SIF Circuit: MULTI-AXIS SERVO GANTRY STO FEEDBACK *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bServoDriveSTO_Feedback_ChA = bServoDriveSTO_Feedback_ChB) THEN
    (* Channels in Agreement *)
    IF (rSafety_ServoSTO_DiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rSafety_ServoSTO_DiscrepancyTimer_s := rSafety_ServoSTO_DiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rSafety_ServoSTO_DiscrepancyTimer_s := 0.0;
    END_IF;
    IF (bServoDriveSTO_Feedback_ChA = TRUE) THEN
        bSafety_DualChannelHealthy_ServoSTO := TRUE;
    ELSE
        bSafety_DualChannelHealthy_ServoSTO := FALSE;
    END_IF;
ELSE
    (* Discordant Channel States: Accumulate Discrepancy Timer *)
    rSafety_ServoSTO_DiscrepancyTimer_s := rSafety_ServoSTO_DiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);
    IF (rSafety_ServoSTO_DiscrepancyTimer_s >= 0.050) THEN
        bSafety_DualChannelHealthy_ServoSTO := FALSE;
        bSafety_ChannelDiscrepancyFault_ServoSTO := TRUE; (* Latch discrepancy failure *)
    END_IF;
END_IF;

(* Individual Circuit Fault Reset *)
IF (bResetAllFaultsCmd AND (bServoDriveSTO_Feedback_ChA = TRUE) AND (bServoDriveSTO_Feedback_ChB = TRUE)) THEN
    bSafety_ChannelDiscrepancyFault_ServoSTO := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Dual-Channel SIF Circuit: IMMERSION HEATER SAFETY CONTACTOR EDM MIRROR CONTACTS *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (bImmersionHeaterContactorEDM_ChA = bImmersionHeaterContactorEDM_ChB) THEN
    (* Channels in Agreement *)
    IF (rSafety_HeaterEDM_DiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN
        rSafety_HeaterEDM_DiscrepancyTimer_s := rSafety_HeaterEDM_DiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);
    ELSE
        rSafety_HeaterEDM_DiscrepancyTimer_s := 0.0;
    END_IF;
    IF (bImmersionHeaterContactorEDM_ChA = TRUE) THEN
        bSafety_DualChannelHealthy_HeaterEDM := TRUE;
    ELSE
        bSafety_DualChannelHealthy_HeaterEDM := FALSE;
    END_IF;
ELSE
    (* Discordant Channel States: Accumulate Discrepancy Timer *)
    rSafety_HeaterEDM_DiscrepancyTimer_s := rSafety_HeaterEDM_DiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);
    IF (rSafety_HeaterEDM_DiscrepancyTimer_s >= 0.100) THEN
        bSafety_DualChannelHealthy_HeaterEDM := FALSE;
        bSafety_ChannelDiscrepancyFault_HeaterEDM := TRUE; (* Latch discrepancy failure *)
    END_IF;
END_IF;

(* Individual Circuit Fault Reset *)
IF (bResetAllFaultsCmd AND (bImmersionHeaterContactorEDM_ChA = TRUE) AND (bImmersionHeaterContactorEDM_ChB = TRUE)) THEN
    bSafety_ChannelDiscrepancyFault_HeaterEDM := FALSE;
END_IF;

(* Master Safety System Trip Aggregation & Failsafe Execution *)
IF (NOT bSafety_DualChannelHealthy_EStop) OR
   (NOT bSafety_DualChannelHealthy_FrontDoor) OR
   (NOT bSafety_DualChannelHealthy_RearDoor) OR
   (NOT bSafety_DualChannelHealthy_N2Overpres) OR
   (NOT bSafety_DualChannelHealthy_ExhaustAir) OR
   (NOT bSafety_DualChannelHealthy_PotDrop) OR
   (NOT bSafety_DualChannelHealthy_ServoSTO) OR
   (NOT bSafety_DualChannelHealthy_HeaterEDM) OR
   bSafety_ChannelDiscrepancyFault_EStop OR
   bSafety_ChannelDiscrepancyFault_FrontDoor OR
   bSafety_ChannelDiscrepancyFault_RearDoor OR
   bSafety_ChannelDiscrepancyFault_N2Overpres OR
   bSafety_ChannelDiscrepancyFault_ExhaustAir OR
   bSafety_ChannelDiscrepancyFault_PotDrop OR
   bSafety_ChannelDiscrepancyFault_ServoSTO OR
   bSafety_ChannelDiscrepancyFault_HeaterEDM THEN
    bSafety_Cat4_PLe_Tripped := TRUE;
    bSafetySystemInterlocked := TRUE;
    (* Failsafe Pot Drop Mechanism: De-energize pneumatic holding valve, gravity drops pots > 60 mm within 150 ms *)
    bSafePotDropActuatorCmd := TRUE;
    bPot1_WaveMotorEnable := FALSE;
    bPot2_WaveMotorEnable := FALSE;
    rPot1_HeaterPowerCmd_pct := 0.0;
    rPot2_HeaterPowerCmd_pct := 0.0;
    rPreheatBottomQuartzDuty_pct := 0.0;
    rPreheatTopQuartzDuty_pct := 0.0;
    bDropJetEjectionEnable := FALSE;
    bInfeedConveyorRunCmd := FALSE;
    bOutfeedConveyorRunCmd := FALSE;
    bExhaustBoosterFanCmd := TRUE; (* Maintain full fume exhaust *)
ELSE
    IF (bResetAllFaultsCmd) THEN
        bSafety_Cat4_PLe_Tripped := FALSE;
        bSafetySystemInterlocked := FALSE;
        bSafePotDropActuatorCmd := FALSE;
    END_IF;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATISTICAL PROCESS CONTROL (SPC)                    *)
(* ==================================================================================================================== *)
(* Real-time assembly of IEEE 32-bit packed industrial telemetry registers for SCADA/MES connectivity:                  *)
(*   - dwStatusWord1..4: System automation state, active actuators, TMR health, SMEMA / IPC-HERMES flags                *)
(*   - dwAlarmWord1..6: Bit-packed ISA-18.2 trip status, latched alarms, and preventive maintenance alerts              *)
(*   - dwSafetyDiagWord: Cat 4 PL e dual-channel loop health and discrepancy status bitfield                            *)
(*   - Online 50-Board Rolling SPC Engine: Mean, variance, standard deviation, Cp, Cpu, Cpl, and Cpk capability        *)
(* ==================================================================================================================== *)

(* Step 1: Bit-Packing System Automation Status Words 1 to 4 *)
dwStatusWord1 := 16#00000000;
IF (bSystemReadyToOperate) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF (bAutoSequenceActive) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF (bAutoSequenceComplete) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF (bAutoSequencePaused) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;
IF (bSafetySystemInterlocked) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;
IF (bCriticalAlarmLatched) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF (bWarningAlarmActive) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF (bPot1_AtSolderingTemp) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;
IF (bPot2_AtSolderingTemp) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;
IF (bWaveHeightLockedPot1) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;
IF (bWaveHeightLockedPot2) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;
IF (bNitrogenInertingAchieved) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF;
IF (bPreheatThermalTargetMet) THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF;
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
IF (bSolderWireFeedMotorPot1) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF;
IF (bSolderWireFeedMotorPot2) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF;
IF (bSafePotDropActuatorCmd) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF;

dwStatusWord3 := 16#00000000;
dwStatusWord3 := dwStatusWord3 OR SHL(INT_TO_DWORD(iPot1_DegradedModeState), 0);
dwStatusWord3 := dwStatusWord3 OR SHL(INT_TO_DWORD(iPot2_DegradedModeState), 3);
dwStatusWord3 := dwStatusWord3 OR SHL(INT_TO_DWORD(iWave1_DegradedModeState), 6);
dwStatusWord3 := dwStatusWord3 OR SHL(INT_TO_DWORD(iWave2_DegradedModeState), 9);
dwStatusWord3 := dwStatusWord3 OR SHL(INT_TO_DWORD(iN2O2_DegradedModeState), 12);
dwStatusWord3 := dwStatusWord3 OR SHL(INT_TO_DWORD(iPreheat_DegradedModeState), 15);
dwStatusWord3 := dwStatusWord3 OR SHL(INT_TO_DWORD(iFluxP_DegradedModeState), 18);

dwStatusWord4 := 16#00000000;
IF (bPCB_InfeedConveyorPE1_Detect) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF (bPCB_InfeedConveyorPE2_Stop) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF (bPCB_OutfeedConveyorPE3_Exit) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF (bPCB_ClampedPositionSwitch) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;
IF (bPCB_UnclampedPositionSwitch) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF;
IF (bFiducialVisionAlignedOk) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF;
IF (bPot1_BathLevelLaserLow) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF;
IF (bPot2_BathLevelLaserLow) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000080; END_IF;
IF (bDrossSkimmerHomeSwitch) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000100; END_IF;
IF (bDrossSkimmerEndSwitch) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000200; END_IF;
IF (bDropJetDropletDetectedPulse) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000400; END_IF;
IF (bSMEMA_InfeedBoardAvailable) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000800; END_IF;
IF (bSMEMA_InfeedMachineReady) THEN dwStatusWord4 := dwStatusWord4 OR 16#00001000; END_IF;
IF (bSMEMA_OutfeedBoardAvailable) THEN dwStatusWord4 := dwStatusWord4 OR 16#00002000; END_IF;
IF (bSMEMA_OutfeedMachineReady) THEN dwStatusWord4 := dwStatusWord4 OR 16#00004000; END_IF;

(* Step 2: Bit-Packing ISA-18.2 Process Alarm Registers 1 to 6 *)
dwAlarmWord1 := 16#00000000;
IF (bAlarm_DebouncedActive_Ch1) THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 0); END_IF;
IF (bAlarm_Latched_Ch1) THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 1); END_IF;
IF (bAlarm_DebouncedActive_Ch2) THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 2); END_IF;
IF (bAlarm_Latched_Ch2) THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 3); END_IF;
IF (bAlarm_DebouncedActive_Ch3) THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 4); END_IF;
IF (bAlarm_Latched_Ch3) THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 5); END_IF;
IF (bAlarm_DebouncedActive_Ch4) THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 6); END_IF;
IF (bAlarm_Latched_Ch4) THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 7); END_IF;

dwAlarmWord2 := 16#00000000;
IF (bAlarm_DebouncedActive_Ch5) THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 0); END_IF;
IF (bAlarm_Latched_Ch5) THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 1); END_IF;
IF (bAlarm_DebouncedActive_Ch6) THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 2); END_IF;
IF (bAlarm_Latched_Ch6) THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 3); END_IF;
IF (bAlarm_DebouncedActive_Ch7) THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 4); END_IF;
IF (bAlarm_Latched_Ch7) THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 5); END_IF;
IF (bAlarm_DebouncedActive_Ch8) THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 6); END_IF;
IF (bAlarm_Latched_Ch8) THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 7); END_IF;

dwAlarmWord3 := 16#00000000;
IF (bAlarm_DebouncedActive_Ch9) THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#00000001, 0); END_IF;
IF (bAlarm_Latched_Ch9) THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#00000001, 1); END_IF;
IF (bAlarm_DebouncedActive_Ch10) THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#00000001, 2); END_IF;
IF (bAlarm_Latched_Ch10) THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#00000001, 3); END_IF;
IF (bAlarm_DebouncedActive_Ch11) THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#00000001, 4); END_IF;
IF (bAlarm_Latched_Ch11) THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#00000001, 5); END_IF;
IF (bAlarm_DebouncedActive_Ch12) THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#00000001, 6); END_IF;
IF (bAlarm_Latched_Ch12) THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#00000001, 7); END_IF;

dwAlarmWord4 := 16#00000000;
IF (bAlarm_DebouncedActive_Ch13) THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#00000001, 0); END_IF;
IF (bAlarm_Latched_Ch13) THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#00000001, 1); END_IF;
IF (bAlarm_DebouncedActive_Ch14) THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#00000001, 2); END_IF;
IF (bAlarm_Latched_Ch14) THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#00000001, 3); END_IF;
IF (bAlarm_DebouncedActive_Ch15) THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#00000001, 4); END_IF;
IF (bAlarm_Latched_Ch15) THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#00000001, 5); END_IF;
IF (bAlarm_DebouncedActive_Ch16) THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#00000001, 6); END_IF;
IF (bAlarm_Latched_Ch16) THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#00000001, 7); END_IF;

dwAlarmWord5 := 16#00000000;
IF (bAlarm_DebouncedActive_Ch17) THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#16#00000001, 0); END_IF;
IF (bAlarm_Latched_Ch17) THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#16#00000001, 1); END_IF;
IF (bAlarm_DebouncedActive_Ch18) THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#16#00000001, 2); END_IF;
IF (bAlarm_Latched_Ch18) THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#16#00000001, 3); END_IF;
IF (bAlarm_DebouncedActive_Ch19) THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#16#00000001, 4); END_IF;
IF (bAlarm_Latched_Ch19) THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#16#00000001, 5); END_IF;
IF (bAlarm_DebouncedActive_Ch20) THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#16#00000001, 6); END_IF;
IF (bAlarm_Latched_Ch20) THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#16#00000001, 7); END_IF;

dwAlarmWord6 := 16#00000000;
IF (bAlarm_DebouncedActive_Ch21) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#16#00000001, 0); END_IF;
IF (bAlarm_Latched_Ch21) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#16#00000001, 1); END_IF;
IF (bAlarm_DebouncedActive_Ch22) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#16#00000001, 2); END_IF;
IF (bAlarm_Latched_Ch22) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#16#00000001, 3); END_IF;
IF (bAlarm_DebouncedActive_Ch23) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#16#00000001, 4); END_IF;
IF (bAlarm_Latched_Ch23) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#16#00000001, 5); END_IF;
IF (bAlarm_DebouncedActive_Ch24) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#16#00000001, 6); END_IF;
IF (bAlarm_Latched_Ch24) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#16#00000001, 7); END_IF;

(* Step 3: Bit-Packing ISO 13849-1 Cat 4 PL e Safety Diagnostics Word *)
dwSafetyDiagWord := 16#00000000;
IF (bSafety_DualChannelHealthy_EStop) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000001; END_IF;
IF (bSafety_ChannelDiscrepancyFault_EStop) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000002; END_IF;
IF (bSafety_DualChannelHealthy_FrontDoor) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000004; END_IF;
IF (bSafety_ChannelDiscrepancyFault_FrontDoor) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000008; END_IF;
IF (bSafety_DualChannelHealthy_RearDoor) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000010; END_IF;
IF (bSafety_ChannelDiscrepancyFault_RearDoor) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000020; END_IF;
IF (bSafety_DualChannelHealthy_N2Overpres) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000040; END_IF;
IF (bSafety_ChannelDiscrepancyFault_N2Overpres) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000080; END_IF;
IF (bSafety_DualChannelHealthy_ExhaustAir) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000100; END_IF;
IF (bSafety_ChannelDiscrepancyFault_ExhaustAir) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000200; END_IF;
IF (bSafety_DualChannelHealthy_PotDrop) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000400; END_IF;
IF (bSafety_ChannelDiscrepancyFault_PotDrop) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000800; END_IF;
IF (bSafety_DualChannelHealthy_ServoSTO) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00001000; END_IF;
IF (bSafety_ChannelDiscrepancyFault_ServoSTO) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00002000; END_IF;
IF (bSafety_DualChannelHealthy_HeaterEDM) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00004000; END_IF;
IF (bSafety_ChannelDiscrepancyFault_HeaterEDM) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00008000; END_IF;
IF (bSafety_Cat4_PLe_Tripped) THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00010000; END_IF;

(* Step 4: 50-Board Rolling Statistical Process Control (SPC) Capability Engine *)
IF (bPackML_StateEntryTrigger AND (iActivePackMLState = 16)) THEN
    (* New Board Completed: Insert Active Values into 50-Board Ring Buffer *)
    rSPC_WaveHeight_Buffer[iSPC_RingBufferIndex] := rVoted_Wave1_Height_mm;
    rSPC_Pot1Temp_Buffer[iSPC_RingBufferIndex] := rVoted_Pot1_Temperature_degC;
    rSPC_PreheatTemp_Buffer[iSPC_RingBufferIndex] := rVoted_Preheat_Temp_degC;
    rSPC_NitrogenO2_Buffer[iSPC_RingBufferIndex] := rVoted_N2_Oxygen_ppm;
    
    iSPC_RingBufferIndex := iSPC_RingBufferIndex + 1;
    IF (iSPC_RingBufferIndex >= 50) THEN
        iSPC_RingBufferIndex := 0;
        bSPC_BufferPrimedFull := TRUE;
    END_IF;
    udiSPC_TotalSampleCount := udiSPC_TotalSampleCount + 1;

    (* Calculate Rolling Mean across 50-Board History *)
    rSPC_WaveHeight_Mean := 0.0;
    rSPC_Pot1Temp_Mean := 0.0;
    rSPC_PreheatTemp_Mean := 0.0;
    rSPC_NitrogenO2_Mean := 0.0;
    FOR iLoopIdx := 0 TO 49 DO
        rSPC_WaveHeight_Mean := rSPC_WaveHeight_Mean + rSPC_WaveHeight_Buffer[iLoopIdx];
        rSPC_Pot1Temp_Mean := rSPC_Pot1Temp_Mean + rSPC_Pot1Temp_Buffer[iLoopIdx];
        rSPC_PreheatTemp_Mean := rSPC_PreheatTemp_Mean + rSPC_PreheatTemp_Buffer[iLoopIdx];
        rSPC_NitrogenO2_Mean := rSPC_NitrogenO2_Mean + rSPC_NitrogenO2_Buffer[iLoopIdx];
    END_FOR;
    rSPC_WaveHeight_Mean := rSPC_WaveHeight_Mean / 50.0;
    rSPC_Pot1Temp_Mean := rSPC_Pot1Temp_Mean / 50.0;
    rSPC_PreheatTemp_Mean := rSPC_PreheatTemp_Mean / 50.0;
    rSPC_NitrogenO2_Mean := rSPC_NitrogenO2_Mean / 50.0;

    (* Calculate Rolling Variance and Standard Deviation *)
    rSPC_WaveHeight_Variance := 0.0;
    rSPC_Pot1Temp_Variance := 0.0;
    rSPC_PreheatTemp_Variance := 0.0;
    rSPC_NitrogenO2_Variance := 0.0;
    FOR iLoopIdx := 0 TO 49 DO
        rDiffDelta := rSPC_WaveHeight_Buffer[iLoopIdx] - rSPC_WaveHeight_Mean;
        rSPC_WaveHeight_Variance := rSPC_WaveHeight_Variance + (rDiffDelta * rDiffDelta);
        
        rDiffDelta := rSPC_Pot1Temp_Buffer[iLoopIdx] - rSPC_Pot1Temp_Mean;
        rSPC_Pot1Temp_Variance := rSPC_Pot1Temp_Variance + (rDiffDelta * rDiffDelta);
        
        rDiffDelta := rSPC_PreheatTemp_Buffer[iLoopIdx] - rSPC_PreheatTemp_Mean;
        rSPC_PreheatTemp_Variance := rSPC_PreheatTemp_Variance + (rDiffDelta * rDiffDelta);
        
        rDiffDelta := rSPC_NitrogenO2_Buffer[iLoopIdx] - rSPC_NitrogenO2_Mean;
        rSPC_NitrogenO2_Variance := rSPC_NitrogenO2_Variance + (rDiffDelta * rDiffDelta);
    END_FOR;
    rSPC_WaveHeight_Variance := rSPC_WaveHeight_Variance / 49.0;
    rSPC_Pot1Temp_Variance := rSPC_Pot1Temp_Variance / 49.0;
    rSPC_PreheatTemp_Variance := rSPC_PreheatTemp_Variance / 49.0;
    rSPC_NitrogenO2_Variance := rSPC_NitrogenO2_Variance / 49.0;

    rSPC_WaveHeight_StdDev := SQRT(rSPC_WaveHeight_Variance);
    rSPC_Pot1Temp_StdDev := SQRT(rSPC_Pot1Temp_Variance);
    rSPC_PreheatTemp_StdDev := SQRT(rSPC_PreheatTemp_Variance);
    rSPC_NitrogenO2_StdDev := SQRT(rSPC_NitrogenO2_Variance);

    (* Compute Cpk Capability for Solder Wave Height (Tolerance: Setpoint +/- 0.40 mm) *)
    IF (rSPC_WaveHeight_StdDev > 0.0010) THEN
        rDiffDelta := ((rSet_WaveHeightPot1_mm + 0.40) - rSPC_WaveHeight_Mean) / (3.0 * rSPC_WaveHeight_StdDev); (* Cpu *)
        rDiffDelta2 := (rSPC_WaveHeight_Mean - (rSet_WaveHeightPot1_mm - 0.40)) / (3.0 * rSPC_WaveHeight_StdDev); (* Cpl *)
        IF (rDiffDelta < rDiffDelta2) THEN
            rSPC_WaveHeight_Cpk := rDiffDelta;
        ELSE
            rSPC_WaveHeight_Cpk := rDiffDelta2;
        END_IF;
    ELSE
        rSPC_WaveHeight_Cpk := 2.50;
    END_IF;

    (* Compute Cpk Capability for Pot 1 Temperature (Tolerance: Setpoint +/- 10.0 deg C) *)
    IF (rSPC_Pot1Temp_StdDev > 0.010) THEN
        rDiffDelta := ((rSet_Pot1_Temperature_degC + 10.0) - rSPC_Pot1Temp_Mean) / (3.0 * rSPC_Pot1Temp_StdDev);
        rDiffDelta2 := (rSPC_Pot1Temp_Mean - (rSet_Pot1_Temperature_degC - 10.0)) / (3.0 * rSPC_Pot1Temp_StdDev);
        IF (rDiffDelta < rDiffDelta2) THEN
            rSPC_Pot1Temp_Cpk := rDiffDelta;
        ELSE
            rSPC_Pot1Temp_Cpk := rDiffDelta2;
        END_IF;
    ELSE
        rSPC_Pot1Temp_Cpk := 2.50;
    END_IF;

    (* Compute Cpk Capability for PCB Preheat Soak Temp (Tolerance: Setpoint +/- 15.0 deg C) *)
    IF (rSPC_PreheatTemp_StdDev > 0.010) THEN
        rDiffDelta := ((rSet_PreheatTopTargetTemp_degC + 15.0) - rSPC_PreheatTemp_Mean) / (3.0 * rSPC_PreheatTemp_StdDev);
        rDiffDelta2 := (rSPC_PreheatTemp_Mean - (rSet_PreheatTopTargetTemp_degC - 15.0)) / (3.0 * rSPC_PreheatTemp_StdDev);
        IF (rDiffDelta < rDiffDelta2) THEN
            rSPC_PreheatTemp_Cpk := rDiffDelta;
        ELSE
            rSPC_PreheatTemp_Cpk := rDiffDelta2;
        END_IF;
    ELSE
            rSPC_PreheatTemp_Cpk := 2.50;
    END_IF;

    (* Compute Cpk Capability for Nitrogen Residual Oxygen (Upper Spec Limit = 20.0 ppm) *)
    IF (rSPC_NitrogenO2_StdDev > 0.010) THEN
        rSPC_NitrogenO2_Cpk := (20.0 - rSPC_NitrogenO2_Mean) / (3.0 * rSPC_NitrogenO2_StdDev);
    ELSE
        rSPC_NitrogenO2_Cpk := 2.50;
    END_IF;
END_IF;

END_FUNCTION_BLOCK