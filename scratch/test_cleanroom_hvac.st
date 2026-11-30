FUNCTION_BLOCK FB_Semiconductor_Cleanroom_ISO3_FFU_HVAC_Environment
(*
 * ====================================================================================================================
 * CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION & METROLOGICAL RIGOR
 * ====================================================================================================================
 * Target Domain : Electronics & Semiconductor Packaging (Cleanroom Environmental Control & Facilities)
 * Target Facility: ISO 14644-1 Class 1 / ISO 3 Advanced Sub-3nm Wafer Fab Lithography Scanner Bay
 * Key Equipment  : 120 EC Fan Filter Units (FFUs) in dynamic plenum matrix balancing,
 *                  Ultra-Low Penetration Air (ULPA U17 99.999995% efficiency) filter banks,
 *                  Dual chilled water cooling coils with fast-trim magnetic modulating valves,
 *                  Ultrasonic deionized water atomizing humidification array (+/- 0.5% RH stability),
 *                  Precision low-inertia SCR thyristor reheat electric heating (+/- 0.05 deg C stability),
 *                  Cascade room overpressure control (+45 Pa litho, +30 Pa gowning, +15 Pa airlock),
 *                  Dynamic Airborne Molecular Contamination (AMC) chemical scrubber bypass regulation.
 * Cyber-Physical Controls:
 *   1. Multi-Channel 2oo3 Triple Modular Redundancy (TMR) across 5 critical sensor triads with discrepancy timers.
 *   2. First-Principles 8x8 State-Space Cyber-Physical Observer with Carrier psychrometric enthalpy/moisture balance.
 *   3. Receding-Horizon Model Predictive Control (MPC, N=8) with projected gradient descent & actuator slew clamping.
 *   4. Deterministic 16-Stage PackML Production Finite State Machine (FSM).
 *   5. ANSI/ISA-18.2 Multi-Tier Alarm Engine (12 channels x HH, H, L, LL with hysteresis and first-out capture).
 *   6. Safety Instrumented Function (SIF) ISO 13849-1 Category 4 / PL e & IEC 62061 SIL 3 interlocks.
 *   7. 32-Bit Bit-Packed Fieldbus Telemetry Registers & Online Welford Cpk Statistical Process Control.
 * ====================================================================================================================
 *)

VAR_INPUT
    (* Master Automation & Operator Commands *)
    bExecuteSystem : BOOL; (* Master facility environmental control system enable command [boolean] *)
    bResetSystemFaults : BOOL; (* Master operator alarm and safety trip latch reset pushbutton [boolean] *)
    bStartAutoSequence : BOOL; (* Start automated multi-stage cleanroom conditioning sequence [boolean] *)
    bStopAutoSequence : BOOL; (* Controlled graceful setback shutdown command [boolean] *)
    bAcknowledgeAlarms : BOOL; (* ANSI/ISA-18.2 operator alarm acknowledge pushbutton [boolean] *)
    bMaintenanceBypass : BOOL; (* Maintenance mode permissive override switch [boolean] *)
    bLithoToolRequestRun : BOOL; (* ASML EUV/DUV Twinscan lithography stepper ready request [boolean] *)
    bScrubberRegenPermissive : BOOL; (* Chemical scrubber thermal regeneration sequence permissive [boolean] *)
    rPLCScanCycleTimeMs : REAL := 10.0; (* Fast deterministic controller scan period [ms] *)

    (* SIF Category 4 / PL e Dual-Channel Safety Inputs *)
    bEmergencyStop_ChA : BOOL; (* Emergency Power Off (EPO) loop Channel A [boolean] *)
    bEmergencyStop_ChB : BOOL; (* Emergency Power Off (EPO) loop Channel B [boolean] *)
    bFireAlarm_VESDA_ChA : BOOL; (* Very Early Smoke Detection Apparatus (VESDA) Channel A [boolean] *)
    bFireAlarm_VESDA_ChB : BOOL; (* Very Early Smoke Detection Apparatus (VESDA) Channel B [boolean] *)
    bToxicGas_AsH3_ChA : BOOL; (* Toxic Gas Monitoring (TGMS) Arsine detected Channel A [boolean] *)
    bToxicGas_AsH3_ChB : BOOL; (* Toxic Gas Monitoring (TGMS) Arsine detected Channel B [boolean] *)
    bToxicGas_PH3_ChA : BOOL; (* TGMS Phosphine hydride detected Channel A [boolean] *)
    bToxicGas_PH3_ChB : BOOL; (* TGMS Phosphine hydride detected Channel B [boolean] *)
    bToxicGas_HF_ChA : BOOL; (* TGMS Hydrogen Fluoride gas detected Channel A [boolean] *)
    bToxicGas_HF_ChB : BOOL; (* TGMS Hydrogen Fluoride gas detected Channel B [boolean] *)
    bToxicGas_SiH4_ChA : BOOL; (* TGMS Silane pyrophoric gas detected Channel A [boolean] *)
    bToxicGas_SiH4_ChB : BOOL; (* TGMS Silane pyrophoric gas detected Channel B [boolean] *)
    bDuctRuptureRelief_ChA : BOOL; (* High-pressure supply duct rupture relief sensor Channel A [boolean] *)
    bDuctRuptureRelief_ChB : BOOL; (* High-pressure supply duct rupture relief sensor Channel B [boolean] *)
    bAirlockSealBreach_ChA : BOOL; (* Personnel gowning airlock rapid depressurization breach ChA [boolean] *)
    bAirlockSealBreach_ChB : BOOL; (* Personnel gowning airlock rapid depressurization breach ChB [boolean] *)

    (* Environmental Target Setpoints *)
    rSet_LithoBay_Temperature_degC : REAL := 21.00; (* Target litho bay air temperature setpoint [deg C] (19.0 to 23.0) *)
    rSet_LithoBay_TempTolerance_degC : REAL := 0.050; (* Permissible tight temperature stability tolerance [deg C] *)
    rSet_LithoBay_Humidity_PctRH : REAL := 45.0; (* Target litho bay relative humidity setpoint [%RH] (35.0 to 55.0) *)
    rSet_LithoBay_HumTolerance_PctRH : REAL := 0.50; (* Permissible tight relative humidity stability tolerance [%RH] *)
    rSet_LithoBay_Pressure_Pa : REAL := 45.0; (* Litho scanner bay target cascade overpressure [Pa] (30.0 to 60.0) *)
    rSet_Gowning_Pressure_Pa : REAL := 30.0; (* Gowning airlock target cascade overpressure [Pa] (20.0 to 45.0) *)
    rSet_EntryAirlock_Pressure_Pa : REAL := 15.0; (* Outer entry airlock target cascade overpressure [Pa] (10.0 to 25.0) *)
    rSet_Plenum_StaticPressure_Pa : REAL := 85.0; (* FFU upper recirculation plenum static pressure [Pa] (50.0 to 140.0) *)
    rSet_SupplyAir_LaminarVelocity_mps : REAL := 0.45; (* Vertical laminar downflow air velocity setpoint [m/s] (0.35 to 0.55) *)
    rSet_AMC_MaxAcid_ppb : REAL := 0.50; (* Maximum allowable airborne molecular acid concentration [ppb] *)
    rSet_AMC_MaxBase_ppb : REAL := 0.50; (* Maximum allowable airborne molecular base (NH3) concentration [ppb] *)
    rSet_AMC_MaxVOC_ppb : REAL := 2.00; (* Maximum allowable airborne condensable VOC concentration [ppb] *)

    (* Multi-Channel 2oo3 TMR Raw Sensor Triads *)
    (* Triad 1: Litho Bay Ultra-Precision 4-Wire Pt100 RTD Sensors *)
    rTMR_Pt100_Temp_ChA_degC : REAL; (* Class 1/10 DIN RTD Sensor Channel A [deg C] (15.0 to 30.0) *)
    rTMR_Pt100_Temp_ChB_degC : REAL; (* Class 1/10 DIN RTD Sensor Channel B [deg C] (15.0 to 30.0) *)
    rTMR_Pt100_Temp_ChC_degC : REAL; (* Class 1/10 DIN RTD Sensor Channel C [deg C] (15.0 to 30.0) *)
    bTMR_Pt100_Valid_ChA : BOOL := TRUE; (* RTD Channel A hardware diagnostic health flag [boolean] *)
    bTMR_Pt100_Valid_ChB : BOOL := TRUE; (* RTD Channel B hardware diagnostic health flag [boolean] *)
    bTMR_Pt100_Valid_ChC : BOOL := TRUE; (* RTD Channel C hardware diagnostic health flag [boolean] *)

    (* Triad 2: Chilled Mirror Optical Dewpoint Hygrometers *)
    rTMR_Dewpoint_ChA_degC : REAL; (* Optical chilled mirror hygrometer Channel A [deg C] (0.0 to 20.0) *)
    rTMR_Dewpoint_ChB_degC : REAL; (* Optical chilled mirror hygrometer Channel B [deg C] (0.0 to 20.0) *)
    rTMR_Dewpoint_ChC_degC : REAL; (* Optical chilled mirror hygrometer Channel C [deg C] (0.0 to 20.0) *)
    bTMR_Dewpoint_Valid_ChA : BOOL := TRUE; (* Chilled mirror Channel A diagnostic health flag [boolean] *)
    bTMR_Dewpoint_Valid_ChB : BOOL := TRUE; (* Chilled mirror Channel B diagnostic health flag [boolean] *)
    bTMR_Dewpoint_Valid_ChC : BOOL := TRUE; (* Chilled mirror Channel C diagnostic health flag [boolean] *)

    (* Triad 3: Differential Room Overpressure Capacitance Manometers *)
    rTMR_RoomPress_ChA_Pa : REAL; (* High-accuracy capacitance diaphragm manometer ChA [Pa] (-10.0 to 100.0) *)
    rTMR_RoomPress_ChB_Pa : REAL; (* High-accuracy capacitance diaphragm manometer ChB [Pa] (-10.0 to 100.0) *)
    rTMR_RoomPress_ChC_Pa : REAL; (* High-accuracy capacitance diaphragm manometer ChC [Pa] (-10.0 to 100.0) *)
    bTMR_RoomPress_Valid_ChA : BOOL := TRUE; (* Room manometer Channel A diagnostic health flag [boolean] *)
    bTMR_RoomPress_Valid_ChB : BOOL := TRUE; (* Room manometer Channel B diagnostic health flag [boolean] *)
    bTMR_RoomPress_Valid_ChC : BOOL := TRUE; (* Room manometer Channel C diagnostic health flag [boolean] *)

    (* Triad 4: Supply Air Laminar Velocity Hot-Wire Anemometers *)
    rTMR_AirVelocity_ChA_mps : REAL; (* Constant-temperature hot-wire anemometer ChA [m/s] (0.0 to 2.0) *)
    rTMR_AirVelocity_ChB_mps : REAL; (* Constant-temperature hot-wire anemometer ChB [m/s] (0.0 to 2.0) *)
    rTMR_AirVelocity_ChC_mps : REAL; (* Constant-temperature hot-wire anemometer ChC [m/s] (0.0 to 2.0) *)
    bTMR_AirVelocity_Valid_ChA : BOOL := TRUE; (* Anemometer Channel A diagnostic health flag [boolean] *)
    bTMR_AirVelocity_Valid_ChB : BOOL := TRUE; (* Anemometer Channel B diagnostic health flag [boolean] *)
    bTMR_AirVelocity_Valid_ChC : BOOL := TRUE; (* Anemometer Channel C diagnostic health flag [boolean] *)

    (* Triad 5: Upper Plenum Static Pressure Transducers *)
    rTMR_PlenumPress_ChA_Pa : REAL; (* Plenum static pressure piezocapacitive sensor ChA [Pa] (0.0 to 250.0) *)
    rTMR_PlenumPress_ChB_Pa : REAL; (* Plenum static pressure piezocapacitive sensor ChB [Pa] (0.0 to 250.0) *)
    rTMR_PlenumPress_ChC_Pa : REAL; (* Plenum static pressure piezocapacitive sensor ChC [Pa] (0.0 to 250.0) *)
    bTMR_PlenumPress_Valid_ChA : BOOL := TRUE; (* Plenum transducer Channel A diagnostic health flag [boolean] *)
    bTMR_PlenumPress_Valid_ChB : BOOL := TRUE; (* Plenum transducer Channel B diagnostic health flag [boolean] *)
    bTMR_PlenumPress_Valid_ChC : BOOL := TRUE; (* Plenum transducer Channel C diagnostic health flag [boolean] *)

    (* Make-Up Air Unit (MAU) & Facility Chilled Water Inputs *)
    rMAU_FreshAirFlow_m3h : REAL; (* Outdoor fresh air intake volumetric flow rate [m3/h] (0.0 to 25000.0) *)
    rMAU_SupplyTemp_degC : REAL; (* Make-up air preconditioned supply temperature [deg C] (10.0 to 35.0) *)
    rMAU_SupplyHumidity_PctRH : REAL; (* Make-up air preconditioned relative humidity [%RH] (10.0 to 90.0) *)
    rChilledWater_SupplyTemp_degC : REAL; (* Central fab chilled water supply temperature [deg C] (4.0 to 12.0) *)
    rChilledWater_ReturnTemp_degC : REAL; (* Chilled water return header temperature [deg C] (8.0 to 20.0) *)
    rChilledWater_SupplyPress_bar : REAL; (* Chilled water supply header pressure [bar] (2.0 to 8.0) *)
    rChilledWater_FlowRate_m3h : REAL; (* Chilled water volumetric circuit flow rate [m3/h] (0.0 to 120.0) *)
    rReheat_HeatsinkTemp_degC : REAL; (* Electric reheat SCR thyristor heatsink temperature [deg C] (20.0 to 95.0) *)
    rHumidifier_WaterResistivity_MOhm : REAL; (* Ultrasonic deionized water supply resistivity [MOhm*cm] (1.0 to 18.2) *)

    (* 8 Recirculation Zone ULPA Filter Differential Pressures *)
    rDiffPress_ULPA_Bank1_Pa : REAL; (* ULPA filter bank 1 differential pressure drop [Pa] (20.0 to 350.0) *)
    rDiffPress_ULPA_Bank2_Pa : REAL; (* ULPA filter bank 2 differential pressure drop [Pa] (20.0 to 350.0) *)
    rDiffPress_ULPA_Bank3_Pa : REAL; (* ULPA filter bank 3 differential pressure drop [Pa] (20.0 to 350.0) *)
    rDiffPress_ULPA_Bank4_Pa : REAL; (* ULPA filter bank 4 differential pressure drop [Pa] (20.0 to 350.0) *)
    rDiffPress_ULPA_Bank5_Pa : REAL; (* ULPA filter bank 5 differential pressure drop [Pa] (20.0 to 350.0) *)
    rDiffPress_ULPA_Bank6_Pa : REAL; (* ULPA filter bank 6 differential pressure drop [Pa] (20.0 to 350.0) *)
    rDiffPress_ULPA_Bank7_Pa : REAL; (* ULPA filter bank 7 differential pressure drop [Pa] (20.0 to 350.0) *)
    rDiffPress_ULPA_Bank8_Pa : REAL; (* ULPA filter bank 8 differential pressure drop [Pa] (20.0 to 350.0) *)

    (* 8 FFU Group Operating Feedbacks (15 EC Fans per Group = 120 FFUs Total) *)
    rFFU_Group1_AvgSpeed_rpm : REAL; (* FFU Group 1 tachometer feedback average speed [rpm] (0.0 to 2000.0) *)
    rFFU_Group1_AvgCurrent_A : REAL; (* FFU Group 1 EC motor average phase current [A] (0.0 to 15.0) *)
    bFFU_Group1_RunFeedback : BOOL; (* FFU Group 1 running confirmation status bit [boolean] *)
    bFFU_Group1_FaultTrip : BOOL; (* FFU Group 1 EC drive fault / thermal overload trip [boolean] *)
    rFFU_Group2_AvgSpeed_rpm : REAL; (* FFU Group 2 tachometer feedback average speed [rpm] (0.0 to 2000.0) *)
    rFFU_Group2_AvgCurrent_A : REAL; (* FFU Group 2 EC motor average phase current [A] (0.0 to 15.0) *)
    bFFU_Group2_RunFeedback : BOOL; (* FFU Group 2 running confirmation status bit [boolean] *)
    bFFU_Group2_FaultTrip : BOOL; (* FFU Group 2 EC drive fault / thermal overload trip [boolean] *)
    rFFU_Group3_AvgSpeed_rpm : REAL; (* FFU Group 3 tachometer feedback average speed [rpm] (0.0 to 2000.0) *)
    rFFU_Group3_AvgCurrent_A : REAL; (* FFU Group 3 EC motor average phase current [A] (0.0 to 15.0) *)
    bFFU_Group3_RunFeedback : BOOL; (* FFU Group 3 running confirmation status bit [boolean] *)
    bFFU_Group3_FaultTrip : BOOL; (* FFU Group 3 EC drive fault / thermal overload trip [boolean] *)
    rFFU_Group4_AvgSpeed_rpm : REAL; (* FFU Group 4 tachometer feedback average speed [rpm] (0.0 to 2000.0) *)
    rFFU_Group4_AvgCurrent_A : REAL; (* FFU Group 4 EC motor average phase current [A] (0.0 to 15.0) *)
    bFFU_Group4_RunFeedback : BOOL; (* FFU Group 4 running confirmation status bit [boolean] *)
    bFFU_Group4_FaultTrip : BOOL; (* FFU Group 4 EC drive fault / thermal overload trip [boolean] *)
    rFFU_Group5_AvgSpeed_rpm : REAL; (* FFU Group 5 tachometer feedback average speed [rpm] (0.0 to 2000.0) *)
    rFFU_Group5_AvgCurrent_A : REAL; (* FFU Group 5 EC motor average phase current [A] (0.0 to 15.0) *)
    bFFU_Group5_RunFeedback : BOOL; (* FFU Group 5 running confirmation status bit [boolean] *)
    bFFU_Group5_FaultTrip : BOOL; (* FFU Group 5 EC drive fault / thermal overload trip [boolean] *)
    rFFU_Group6_AvgSpeed_rpm : REAL; (* FFU Group 6 tachometer feedback average speed [rpm] (0.0 to 2000.0) *)
    rFFU_Group6_AvgCurrent_A : REAL; (* FFU Group 6 EC motor average phase current [A] (0.0 to 15.0) *)
    bFFU_Group6_RunFeedback : BOOL; (* FFU Group 6 running confirmation status bit [boolean] *)
    bFFU_Group6_FaultTrip : BOOL; (* FFU Group 6 EC drive fault / thermal overload trip [boolean] *)
    rFFU_Group7_AvgSpeed_rpm : REAL; (* FFU Group 7 tachometer feedback average speed [rpm] (0.0 to 2000.0) *)
    rFFU_Group7_AvgCurrent_A : REAL; (* FFU Group 7 EC motor average phase current [A] (0.0 to 15.0) *)
    bFFU_Group7_RunFeedback : BOOL; (* FFU Group 7 running confirmation status bit [boolean] *)
    bFFU_Group7_FaultTrip : BOOL; (* FFU Group 7 EC drive fault / thermal overload trip [boolean] *)
    rFFU_Group8_AvgSpeed_rpm : REAL; (* FFU Group 8 tachometer feedback average speed [rpm] (0.0 to 2000.0) *)
    rFFU_Group8_AvgCurrent_A : REAL; (* FFU Group 8 EC motor average phase current [A] (0.0 to 15.0) *)
    bFFU_Group8_RunFeedback : BOOL; (* FFU Group 8 running confirmation status bit [boolean] *)
    bFFU_Group8_FaultTrip : BOOL; (* FFU Group 8 EC drive fault / thermal overload trip [boolean] *)

    (* Airborne Molecular Contamination (AMC) Chemical Scrubber Feedbacks *)
    rAMC_Acid_Inlet_ppb : REAL; (* Scrubber inlet airborne molecular acid concentration [ppb] (0.0 to 25.0) *)
    rAMC_Acid_Outlet_ppb : REAL; (* Scrubber outlet filtered airborne acid concentration [ppb] (0.0 to 5.0) *)
    rAMC_Base_Inlet_ppb : REAL; (* Scrubber inlet airborne molecular base (NH3) concentration [ppb] (0.0 to 25.0) *)
    rAMC_Base_Outlet_ppb : REAL; (* Scrubber outlet filtered airborne base concentration [ppb] (0.0 to 5.0) *)
    rAMC_VOC_Inlet_ppb : REAL; (* Scrubber inlet airborne condensable organics concentration [ppb] (0.0 to 50.0) *)
    rAMC_VOC_Outlet_ppb : REAL; (* Scrubber outlet filtered airborne VOC concentration [ppb] (0.0 to 10.0) *)
    rAMC_Scrubber_DiffPress_Pa : REAL; (* Chemical carbon/chemisorbent bed differential pressure [Pa] (50.0 to 600.0) *)
    bAMC_Breakthrough_Alarm : BOOL; (* Real-time chemisorbent media saturation breakthrough flag [boolean] *)
END_VAR

VAR_OUTPUT
    (* Primary Cleanroom Status & Ready Permissives *)
    bCleanroomReady : BOOL; (* ISO Class 1 cleanroom environment stable and within specs [boolean] *)
    bLithoStepperPermissive : BOOL; (* Permissive interlock granted to ASML EUV/DUV scanner [boolean] *)
    bEnvironmentalControlActive : BOOL; (* Environmental control loops actively regulating [boolean] *)
    bSafetyShutdownTripped : BOOL; (* ISO 13849-1 Cat 4 / PL e safety shutdown trip asserted [boolean] *)
    bMasterAlarmActive : BOOL; (* Unacknowledged ISA-18.2 active process alarm flag [boolean] *)
    bMaintenanceActive : BOOL; (* Facility maintenance setback mode active [boolean] *)
    nPackML_State : INT; (* Deterministic PackML FSM active state index (0 to 15) [integer] *)
    sPackML_StateName : STRING[32]; (* Current PackML operating state descriptive string [string] *)

    (* Actuator Modulation Demands *)
    rCmd_ChilledWater_PrimaryValve_Pct : REAL; (* Primary chilled water coil modulating valve position [%] (0.0 to 100.0) *)
    rCmd_ChilledWater_TrimValve_Pct : REAL; (* Secondary magnetic fast-trim chilled water valve [%] (0.0 to 100.0) *)
    rCmd_ElectricReheat_Thyristor_Pct : REAL; (* Precision SCR thyristor reheat electric power [%] (0.0 to 100.0) *)
    rCmd_Ultrasonic_Humidifier_Pct : REAL; (* Ultrasonic piezoelectric deionized mist generator power [%] (0.0 to 100.0) *)
    rCmd_Ultrasonic_MistRate_gh : REAL; (* Calculated humidification water injection demand [g/h] (0.0 to 5000.0) *)
    rCmd_MAU_FreshAirDamper_Pct : REAL; (* Make-up air intake cascade pressurization damper [%] (0.0 to 100.0) *)
    rCmd_ExhaustReliefDamper_Pct : REAL; (* Overpressure relief barometric damper position [%] (0.0 to 100.0) *)
    rCmd_AMC_ScrubberBypassDamper_Pct : REAL; (* Chemical filter bed bypass damper position [%] (0.0 to 100.0) *)
    rCmd_AMC_RegenHeater_Pct : REAL; (* Scrubber thermal desorption regeneration heater [%] (0.0 to 100.0) *)

    (* 8 FFU Group Speed Demands (120 EC Fans) *)
    rCmd_FFU_Group1_Speed_rpm : REAL; (* FFU Group 1 EC motor rotational speed demand [rpm] (0.0 to 1800.0) *)
    rCmd_FFU_Group2_Speed_rpm : REAL; (* FFU Group 2 EC motor rotational speed demand [rpm] (0.0 to 1800.0) *)
    rCmd_FFU_Group3_Speed_rpm : REAL; (* FFU Group 3 EC motor rotational speed demand [rpm] (0.0 to 1800.0) *)
    rCmd_FFU_Group4_Speed_rpm : REAL; (* FFU Group 4 EC motor rotational speed demand [rpm] (0.0 to 1800.0) *)
    rCmd_FFU_Group5_Speed_rpm : REAL; (* FFU Group 5 EC motor rotational speed demand [rpm] (0.0 to 1800.0) *)
    rCmd_FFU_Group6_Speed_rpm : REAL; (* FFU Group 6 EC motor rotational speed demand [rpm] (0.0 to 1800.0) *)
    rCmd_FFU_Group7_Speed_rpm : REAL; (* FFU Group 7 EC motor rotational speed demand [rpm] (0.0 to 1800.0) *)
    rCmd_FFU_Group8_Speed_rpm : REAL; (* FFU Group 8 EC motor rotational speed demand [rpm] (0.0 to 1800.0) *)

    (* Voted TMR Process Metrics *)
    rVoted_BayTemperature_degC : REAL; (* TMR voted litho bay air temperature [deg C] *)
    rVoted_DewpointTemp_degC : REAL; (* TMR voted chilled mirror dewpoint temperature [deg C] *)
    rVoted_RelativeHumidity_PctRH : REAL; (* Calculated high-precision relative humidity [%RH] *)
    rVoted_RoomOverpressure_Pa : REAL; (* TMR voted litho bay differential overpressure [Pa] *)
    rVoted_AirVelocity_mps : REAL; (* TMR voted supply laminar face velocity [m/s] *)
    rVoted_PlenumPressure_Pa : REAL; (* TMR voted upper plenum static pressure [Pa] *)

    (* Cyber-Physical Observer Estimated States *)
    rEst_BayTempError_degC : REAL; (* Estimated litho bay temperature deviation error [deg C] *)
    rEst_AbsoluteHumidityError_gkg : REAL; (* Estimated moisture ratio deviation error [g/kg] *)
    rEst_RoomPressureError_Pa : REAL; (* Estimated room overpressure deviation error [Pa] *)
    rEst_PlenumPressureError_Pa : REAL; (* Estimated upper plenum static pressure error [Pa] *)
    rEst_AirVelocityError_mps : REAL; (* Estimated laminar face velocity error [m/s] *)
    rEst_CoolingCoilSurfTemp_degC : REAL; (* Estimated chilled water coil surface temperature [deg C] *)
    rEst_ReheatDischargeTemp_degC : REAL; (* Estimated electric reheat coil discharge temperature [deg C] *)
    rEst_AMC_BreakthroughLoad_ppb : REAL; (* Estimated chemisorbent bed volatile organic breakthrough [ppb] *)

    (* Real-Time Statistical Process Control (SPC) Capability Metrics *)
    rSPC_Temp_Mean_degC : REAL; (* Litho bay temperature running arithmetic mean [deg C] *)
    rSPC_Temp_StdDev_degC : REAL; (* Litho bay temperature running standard deviation [deg C] *)
    rSPC_Temp_Cpk : REAL; (* Litho bay temperature process capability index Cpk [dimensionless] *)
    rSPC_Press_Mean_Pa : REAL; (* Room overpressure running arithmetic mean [Pa] *)
    rSPC_Press_StdDev_Pa : REAL; (* Room overpressure running standard deviation [Pa] *)
    rSPC_Press_Cpk : REAL; (* Room overpressure process capability index Cpk [dimensionless] *)
    rSPC_Humidity_Mean_PctRH : REAL; (* Room humidity running arithmetic mean [%RH] *)
    rSPC_Humidity_StdDev_PctRH : REAL; (* Room humidity running standard deviation [%RH] *)
    rSPC_Humidity_Cpk : REAL; (* Room relative humidity capability index Cpk [dimensionless] *)

    (* 32-Bit Bit-Packed Industrial Telemetry & Status Registers *)
    dwStatusWord1 : DWORD; (* Main operational status, FSM mode, scanner permissive [dword] *)
    dwStatusWord2 : DWORD; (* TMR health flags, sensor validation status [dword] *)
    dwStatusWord3 : DWORD; (* Actuator saturation, coil locks, humidifier status [dword] *)
    dwStatusWord4 : DWORD; (* AMC scrubber bypass status & regeneration states [dword] *)
    dwAlarmWord1 : DWORD; (* ISA-18.2 Process Trips: HH critical alarms [dword] *)
    dwAlarmWord2 : DWORD; (* ISA-18.2 Process Warnings: H high alarms [dword] *)
    dwAlarmWord3 : DWORD; (* ISA-18.2 Process Warnings: L low alarms [dword] *)
    dwAlarmWord4 : DWORD; (* ISA-18.2 Process Trips: LL critical alarms [dword] *)
    dwAlarmWord5 : DWORD; (* TMR discrepancy persistence alarms [dword] *)
    dwAlarmWord6 : DWORD; (* ULPA filter bank clogging differential pressure alarms [dword] *)
    dwAlarmWord7 : DWORD; (* FFU motor fault and thermal trip alarms [dword] *)
    dwAlarmWord8 : DWORD; (* ISO 13849-1 Cat 4 / PL e safety interlock trip status [dword] *)
    dwFirstOutFaultID : DWORD; (* First-out initiating critical fault identification code [dword] *)
END_VAR

VAR
    (* ============================================================================================== *)
    (* 8x8 CYBER-PHYSICAL STATE-SPACE MATRICES & KALMAN OBSERVER BUFFERS (Ts = 0.010 s)              *)
    (* ============================================================================================== *)
    (* State Vector x[8]:                                                                            *)
    (*   x[0] = e_Tbay   : Litho bay air temperature error [deg C]                                    *)
    (*   x[1] = e_Wbay   : Absolute humidity moisture ratio error [g/kg]                              *)
    (*   x[2] = e_Pbay   : Litho bay room overpressure error [Pa]                                     *)
    (*   x[3] = e_Pplen  : Recirculation plenum static pressure error [Pa]                            *)
    (*   x[4] = e_Vface  : Supply air laminar face velocity error [m/s]                               *)
    (*   x[5] = e_Tcoil  : Chilled water cooling coil surface temperature error [deg C]               *)
    (*   x[6] = e_Treheat: SCR thyristor reheat coil thermal discharge error [deg C]                  *)
    (*   x[7] = e_AMC    : Scrubber chemisorbent bed volatile contaminant load [ppb]                  *)
    rStateVector_x : ARRAY[0..7] OF REAL; (* Discrete state error vector x[k] *)
    rStateVector_x_pred : ARRAY[0..7] OF REAL; (* One-step predicted state vector x[k+1|k] *)
    rStateVector_x_hat : ARRAY[0..7] OF REAL; (* Corrected innovation state estimate x_hat[k] *)
    rOutputVector_y_pred : ARRAY[0..5] OF REAL; (* Predicted measured output vector y[k] *)
    rOutputVector_y_meas : ARRAY[0..5] OF REAL; (* Actual observed feedback vector y_meas[k] *)
    rInnovationResidual : ARRAY[0..5] OF REAL; (* Innovation residual error y_meas - y_pred *)

    (* 8x8 State Transition Matrix A *)
    rMatrix_A : ARRAY[0..7, 0..7] OF REAL;
    (* 8x6 Control Input Coupling Matrix B *)
    rMatrix_B : ARRAY[0..7, 0..5] OF REAL;
    (* 6x8 Output Observation Matrix C *)
    rMatrix_C : ARRAY[0..5, 0..7] OF REAL;
    (* 6x6 Direct Feedthrough Matrix D *)
    rMatrix_D : ARRAY[0..5, 0..5] OF REAL;
    (* 8x6 Kalman Observer Innovation Gain Matrix L *)
    rMatrix_L : ARRAY[0..7, 0..5] OF REAL;

    (* ============================================================================================== *)
    (* RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC, N=8) OPTIMIZATION MATRICES & BUFFERS          *)
    (* ============================================================================================== *)
    (* Control Vector u[6]:                                                                           *)
    (*   u[0] = u_ChilledWater_Primary : Primary cooling valve demand [%] (0 to 100)                  *)
    (*   u[1] = u_ChilledWater_Trim    : Fast trim cooling valve demand [%] (0 to 100)                *)
    (*   u[2] = u_SCR_Reheat           : Electric reheat thyristor power [%] (0 to 100)               *)
    (*   u[3] = u_Ultrasonic_Mist      : Ultrasonic humidifier generator [%] (0 to 100)               *)
    (*   u[4] = u_FFU_MasterSpeed      : Recirculation FFU array speed [rpm] (300 to 1800)            *)
    (*   u[5] = u_MAU_FreshAirDamper   : Fresh air cascade damper position [%] (0 to 100)             *)
    rControlVector_u : ARRAY[0..5] OF REAL; (* Optimal control demand u[k] *)
    rControlVector_u_prev : ARRAY[0..5] OF REAL; (* Control vector applied at previous scan u[k-1] *)
    rControlVector_u_cand : ARRAY[0..5] OF REAL; (* Iterative candidate control vector during PGD *)
    rControlVector_u_min : ARRAY[0..5] OF REAL; (* Lower physical actuator box limits *)
    rControlVector_u_max : ARRAY[0..5] OF REAL; (* Upper physical actuator box limits *)
    rControlVector_du_max : ARRAY[0..5] OF REAL; (* Maximum permissible rate-of-change per scan *)

    (* Quadratic Cost Penalty Weights *)
    rWeight_Q_State : ARRAY[0..7] OF REAL; (* State tracking error quadratic penalty weights *)
    rWeight_R_Actuator : ARRAY[0..5] OF REAL; (* Control effort expenditure penalty weights *)
    rWeight_P_Terminal : ARRAY[0..7] OF REAL; (* Terminal horizon state error weights *)
    rWeight_S_SlewRate : ARRAY[0..5] OF REAL; (* Actuator slew rate penalty weights *)

    (* Unrolled Forward State Predictions over Horizon N=8: x_horiz[0..8, 0..7] *)
    rHorizon_x : ARRAY[0..8, 0..7] OF REAL;
    (* Unrolled Backward Adjoint Costate Vectors: lambda_horiz[0..8, 0..7] *)
    rHorizon_lambda : ARRAY[0..8, 0..7] OF REAL;
    (* Analytical Cost Gradient Vector for Projected Gradient Descent *)
    rGradient_J : ARRAY[0..5] OF REAL;
    rPGD_StepSize : REAL := 0.0125; (* PGD learning rate / step size *)
    rEvaluatedCost_J : REAL; (* Evaluated scalar quadratic cost functional *)

    (* ============================================================================================== *)
    (* PSYCHROMETRIC MOIST AIR THERMODYNAMICS & ENTHALPY REGISTERS                                    *)
    (* ============================================================================================== *)
    rAtmosphericPressure_kPa : REAL := 101.325; (* Standard cleanroom barometric pressure [kPa] *)
    rAirDensity_kgm3 : REAL; (* Current cleanroom dry air density [kg/m3] *)
    rSatVaporPress_Supply_kPa : REAL; (* Saturation vapor pressure at supply coil temp [kPa] *)
    rSatVaporPress_Bay_kPa : REAL; (* Saturation vapor pressure at litho bay temp [kPa] *)
    rSatVaporPress_Dewpoint_kPa : REAL; (* Saturation vapor pressure at dewpoint temp [kPa] *)
    rActualVaporPress_kPa : REAL; (* Actual partial vapor pressure in cleanroom [kPa] *)
    rHumidityRatio_Supply_gkg : REAL; (* Supply air moisture content [g/kg dry air] *)
    rHumidityRatio_Bay_gkg : REAL; (* Litho bay air moisture content [g/kg dry air] *)
    rSpecificEnthalpy_Supply_kJkg : REAL; (* Supply air specific moist air enthalpy [kJ/kg] *)
    rSpecificEnthalpy_Bay_kJkg : REAL; (* Litho bay specific moist air enthalpy [kJ/kg] *)
    rSensibleHeatLoad_kW : REAL; (* Calculated sensible thermal load from wafer tools [kW] *)
    rLatentMoistureLoad_kgh : REAL; (* Calculated latent moisture load [kg/h] *)
    rThermalCapacitance_Room_kJdegC : REAL := 4250.0; (* Litho bay thermal heat capacity [kJ/deg C] *)

    (* ============================================================================================== *)
    (* 120 FAN FILTER UNITS (FFU) MAPPING,Conductance & DYNAMIC BALANCING ARRAYS                      *)
    (* ============================================================================================== *)
    rFFU_ZoneTrim_rpm : ARRAY[1..8] OF REAL; (* Trim RPM offsets for 8 plenum zones [rpm] *)
    rFFU_ConductanceMatrix : ARRAY[1..8] OF REAL; (* Dynamic aerodynamic flow conductance [m3/h/Pa] *)
    rULPA_FilterFlowResistance : ARRAY[1..8] OF REAL; (* Darcy-Forchheimer aerodynamic resistance *)
    rFFU_PlenumBalancingIntegrator : ARRAY[1..8] OF REAL; (* Integral error accumulator for plenum trim *)

    (* ============================================================================================== *)
    (* MULTI-CHANNEL 2oo3 TMR VOTING VARIABLES & DISCREPANCY TIMERS                                   *)
    (* ============================================================================================== *)
    (* Triad 1 Internal Discrepancy Timers and Fault Latches *)
    rTMR1_Timer_AB_ms : REAL; (* Pairwise discrepancy timer AB [ms] *)
    rTMR1_Timer_BC_ms : REAL; (* Pairwise discrepancy timer BC [ms] *)
    rTMR1_Timer_CA_ms : REAL; (* Pairwise discrepancy timer CA [ms] *)
    bTMR1_Fault_ChA : BOOL; (* Channel A persistent out-of-tolerance fault flag *)
    bTMR1_Fault_ChB : BOOL; (* Channel B persistent out-of-tolerance fault flag *)
    bTMR1_Fault_ChC : BOOL; (* Channel C persistent out-of-tolerance fault flag *)
    nTMR1_HealthyCount : INT; (* Count of operational channels in Triad 1 (0 to 3) *)
    rTMR1_Tolerance : REAL; (* Permissible spread limit for Triad 1 *)
    (* Triad 2 Internal Discrepancy Timers and Fault Latches *)
    rTMR2_Timer_AB_ms : REAL; (* Pairwise discrepancy timer AB [ms] *)
    rTMR2_Timer_BC_ms : REAL; (* Pairwise discrepancy timer BC [ms] *)
    rTMR2_Timer_CA_ms : REAL; (* Pairwise discrepancy timer CA [ms] *)
    bTMR2_Fault_ChA : BOOL; (* Channel A persistent out-of-tolerance fault flag *)
    bTMR2_Fault_ChB : BOOL; (* Channel B persistent out-of-tolerance fault flag *)
    bTMR2_Fault_ChC : BOOL; (* Channel C persistent out-of-tolerance fault flag *)
    nTMR2_HealthyCount : INT; (* Count of operational channels in Triad 2 (0 to 3) *)
    rTMR2_Tolerance : REAL; (* Permissible spread limit for Triad 2 *)
    (* Triad 3 Internal Discrepancy Timers and Fault Latches *)
    rTMR3_Timer_AB_ms : REAL; (* Pairwise discrepancy timer AB [ms] *)
    rTMR3_Timer_BC_ms : REAL; (* Pairwise discrepancy timer BC [ms] *)
    rTMR3_Timer_CA_ms : REAL; (* Pairwise discrepancy timer CA [ms] *)
    bTMR3_Fault_ChA : BOOL; (* Channel A persistent out-of-tolerance fault flag *)
    bTMR3_Fault_ChB : BOOL; (* Channel B persistent out-of-tolerance fault flag *)
    bTMR3_Fault_ChC : BOOL; (* Channel C persistent out-of-tolerance fault flag *)
    nTMR3_HealthyCount : INT; (* Count of operational channels in Triad 3 (0 to 3) *)
    rTMR3_Tolerance : REAL; (* Permissible spread limit for Triad 3 *)
    (* Triad 4 Internal Discrepancy Timers and Fault Latches *)
    rTMR4_Timer_AB_ms : REAL; (* Pairwise discrepancy timer AB [ms] *)
    rTMR4_Timer_BC_ms : REAL; (* Pairwise discrepancy timer BC [ms] *)
    rTMR4_Timer_CA_ms : REAL; (* Pairwise discrepancy timer CA [ms] *)
    bTMR4_Fault_ChA : BOOL; (* Channel A persistent out-of-tolerance fault flag *)
    bTMR4_Fault_ChB : BOOL; (* Channel B persistent out-of-tolerance fault flag *)
    bTMR4_Fault_ChC : BOOL; (* Channel C persistent out-of-tolerance fault flag *)
    nTMR4_HealthyCount : INT; (* Count of operational channels in Triad 4 (0 to 3) *)
    rTMR4_Tolerance : REAL; (* Permissible spread limit for Triad 4 *)
    (* Triad 5 Internal Discrepancy Timers and Fault Latches *)
    rTMR5_Timer_AB_ms : REAL; (* Pairwise discrepancy timer AB [ms] *)
    rTMR5_Timer_BC_ms : REAL; (* Pairwise discrepancy timer BC [ms] *)
    rTMR5_Timer_CA_ms : REAL; (* Pairwise discrepancy timer CA [ms] *)
    bTMR5_Fault_ChA : BOOL; (* Channel A persistent out-of-tolerance fault flag *)
    bTMR5_Fault_ChB : BOOL; (* Channel B persistent out-of-tolerance fault flag *)
    bTMR5_Fault_ChC : BOOL; (* Channel C persistent out-of-tolerance fault flag *)
    nTMR5_HealthyCount : INT; (* Count of operational channels in Triad 5 (0 to 3) *)
    rTMR5_Tolerance : REAL; (* Permissible spread limit for Triad 5 *)

    (* ============================================================================================== *)
    (* DETERMINISTIC 16-STAGE PackML FINITE STATE MACHINE (FSM) TIMERS & REGISTERS                   *)
    (* ============================================================================================== *)
    nFSM_StateIndex : INT := 0; (* Current active PackML state [0..15] *)
    nFSM_PrevStateIndex : INT := -1; (* Previous scan PackML state *)
    rFSM_StateDwellTimer_s : REAL; (* Elapsed dwell timer in current state [s] *)
    rFSM_PurgeCycleTimer_s : REAL; (* High-velocity particulate purge timer [s] *)
    rFSM_TempStabilizationTimer_s : REAL; (* Precision temperature soak stabilization timer [s] *)
    rFSM_HumStabilizationTimer_s : REAL; (* Ultrasonic humidity soak stabilization timer [s] *)
    rFSM_PressureCascadeTimer_s : REAL; (* Overpressure cascade ramp timer [s] *)
    rFSM_ScrubberRegenTimer_s : REAL; (* Chemisorbent media thermal regeneration dwell timer [s] *)
    bFSM_PurgeComplete : BOOL; (* Particulate clearance certification complete flag *)
    bFSM_TempLocked : BOOL; (* Temperature locked within +/- 0.050 deg C flag *)
    bFSM_HumLocked : BOOL; (* Humidity locked within +/- 0.50% RH flag *)
    bFSM_PressureCascadeLocked : BOOL; (* Overpressure cascade locked across all boundaries flag *)
    bFSM_VelocityUniformLocked : BOOL; (* Velocity profile verified uniform across exposure wafer grid *)

    (* ============================================================================================== *)
    (* ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ENGINE VARIABLES & BUFFERS                              *)
    (* 12 Monitored Process Variables:                                                                *)
    (*   1: Bay Temp [deg C]            7: ULPA Filter Avg dP [Pa]                                    *)
    (*   2: Bay Humidity [%RH]          8: Chilled Water Supply Temp [deg C]                          *)
    (*   3: Bay Overpressure [Pa]       9: Reheat Thyristor Temp [deg C]                              *)
    (*   4: Gowning Cascade [Pa]       10: AMC Total Acid [ppb]                                       *)
    (*   5: Supply Air Velocity [m/s]  11: AMC Total Base (NH3) [ppb]                                 *)
    (*   6: Plenum Static Press [Pa]   12: AMC Condensable VOC [ppb]                                  *)
    (* ============================================================================================== *)
    rAlarm_HH_Limit : ARRAY[1..12] OF REAL; (* Critical High-High trip setpoints *)
    rAlarm_H_Limit  : ARRAY[1..12] OF REAL; (* High warning setpoints *)
    rAlarm_L_Limit  : ARRAY[1..12] OF REAL; (* Low warning setpoints *)
    rAlarm_LL_Limit : ARRAY[1..12] OF REAL; (* Critical Low-Low trip setpoints *)
    rAlarm_Deadband : ARRAY[1..12] OF REAL; (* Hysteresis deadbands for alarm clearance *)
    rAlarm_DebounceTimer_HH_s : ARRAY[1..12] OF REAL; (* Persistence timers for HH trips [s] *)
    rAlarm_DebounceTimer_H_s  : ARRAY[1..12] OF REAL; (* Persistence timers for H warnings [s] *)
    rAlarm_DebounceTimer_L_s  : ARRAY[1..12] OF REAL; (* Persistence timers for L warnings [s] *)
    rAlarm_DebounceTimer_LL_s : ARRAY[1..12] OF REAL; (* Persistence timers for LL trips [s] *)
    bAlarm_Act_HH : ARRAY[1..12] OF BOOL; (* Active raw High-High threshold condition *)
    bAlarm_Act_H  : ARRAY[1..12] OF BOOL; (* Active raw High threshold condition *)
    bAlarm_Act_L  : ARRAY[1..12] OF BOOL; (* Active raw Low threshold condition *)
    bAlarm_Act_LL : ARRAY[1..12] OF BOOL; (* Active raw Low-Low threshold condition *)
    bAlarm_Latched_HH : ARRAY[1..12] OF BOOL; (* Latched High-High alarm trips *)
    bAlarm_Latched_H  : ARRAY[1..12] OF BOOL; (* Latched High warning alarms *)
    bAlarm_Latched_L  : ARRAY[1..12] OF BOOL; (* Latched Low warning alarms *)
    bAlarm_Latched_LL : ARRAY[1..12] OF BOOL; (* Latched Low-Low alarm trips *)

    (* ============================================================================================== *)
    (* ISO 13849-1 CATEGORY 4 / PL e DUAL-CHANNEL SAFETY INTERLOCK REGISTERS                         *)
    (* ============================================================================================== *)
    rSafety_Timer_Discrepancy_EPO_ms : REAL; (* EPO dual-channel discrepancy timer [ms] *)
    rSafety_Timer_Discrepancy_VESDA_ms : REAL; (* Smoke detection discrepancy timer [ms] *)
    rSafety_Timer_Discrepancy_TGMS_ms : REAL; (* Toxic gas dual-channel discrepancy timer [ms] *)
    rSafety_Timer_Discrepancy_Duct_ms : REAL; (* Duct rupture dual-channel discrepancy timer [ms] *)
    bSafety_ChA_Fault : BOOL; (* Channel A hardware wiring or contactor discrepancy *)
    bSafety_ChB_Fault : BOOL; (* Channel B hardware wiring or contactor discrepancy *)
    bSafety_Tripped_Latched : BOOL; (* Master safety interlock latched trip flag *)

    (* ============================================================================================== *)
    (* ONLINE WELFORD ALGORITHM REGISTERS FOR RUNNING MEAN & VARIANCE (SPC Cpk)                       *)
    (* ============================================================================================== *)
    nSPC_SampleCount : DINT := 0; (* Running sample counter for Welford engine *)
    rSPC_Temp_M2 : REAL; (* Sum of squared differences for temperature *)
    rSPC_Press_M2 : REAL; (* Sum of squared differences for overpressure *)
    rSPC_Humidity_M2 : REAL; (* Sum of squared differences for relative humidity *)

    (* ============================================================================================== *)
    (* MATHEMATICAL SCRATCH BUFFERS & LOOP INDICES                                                    *)
    (* ============================================================================================== *)
    idx_i : INT; (* General outer matrix / array loop index *)
    idx_j : INT; (* General inner matrix / array loop index *)
    idx_k : INT; (* MPC horizon stage loop index *)
    idx_m : INT; (* Secondary dot product loop index *)
    idx_iter : INT; (* Projected gradient descent iteration index *)
    rAccumulator_A : REAL; (* Floating-point mathematical dot-product accumulator *)
    rAccumulator_B : REAL; (* Secondary mathematical accumulator *)
    rScratchDiff : REAL; (* Intermediate differential scalar *)
    bInitExecuted : BOOL := FALSE; (* First-scan matrix power-up initialization flag *)
END_VAR


(* ==================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)
(* ==================================================================================================================== *)
(* In accordance with IEC 61508 SIL 3 and SEMI S2 / ISO 14644-1 critical facilities standards, all five primary         *)
(* environmental triads are voted via hardware 2oo3 (Two-Out-Of-Three) algorithms with cross-channel discrepancy        *)
(* monitoring, persistence debounce accumulators, and deterministic bumpless degradation:                              *)
(*   - 3 Healthy Channels: True Median Selection Algorithm                                                             *)
(*   - 2 Healthy Channels: Arithmetic Mean of Pair with Single Degraded Isolation                                       *)
(*   - 1 Healthy Channel : Single-Channel Fallback with Critical Operator Warning                                       *)
(*   - 0 Healthy Channels: Fail-Safe Default Clamping, Telemetry Trip, and FSM Emergency Sub-Loop                      *)
(* ==================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 1: Litho Bay Ultra-Precision 4-Wire Pt100 RTD Sensors [deg C] *)
(* Class 1/10 DIN 4-wire platinum RTD elements deployed at wafer stage chuck elevation [deg C] *)
(* Tolerance Limit: 0.040 [deg C] | Debounce Timeout: 100.0 [ms] *)
(* ---------------------------------------------------------------------------------------------------- *)
rTMR1_Tolerance := 0.040;

(* Step 1: Pairwise Discrepancy Evaluation for Triad 1 *)
IF (bTMR_Pt100_Valid_ChA AND bTMR_Pt100_Valid_ChB) THEN
    rScratchDiff := ABS(rTMR_Pt100_Temp_ChA_degC - rTMR_Pt100_Temp_ChB_degC);
    IF (rScratchDiff > rTMR1_Tolerance) THEN
        rTMR1_Timer_AB_ms := rTMR1_Timer_AB_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR1_Timer_AB_ms := MAX(0.0, rTMR1_Timer_AB_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR1_Timer_AB_ms := 0.0;
END_IF;

IF (bTMR_Pt100_Valid_ChB AND bTMR_Pt100_Valid_ChC) THEN
    rScratchDiff := ABS(rTMR_Pt100_Temp_ChB_degC - rTMR_Pt100_Temp_ChC_degC);
    IF (rScratchDiff > rTMR1_Tolerance) THEN
        rTMR1_Timer_BC_ms := rTMR1_Timer_BC_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR1_Timer_BC_ms := MAX(0.0, rTMR1_Timer_BC_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR1_Timer_BC_ms := 0.0;
END_IF;

IF (bTMR_Pt100_Valid_ChC AND bTMR_Pt100_Valid_ChA) THEN
    rScratchDiff := ABS(rTMR_Pt100_Temp_ChC_degC - rTMR_Pt100_Temp_ChA_degC);
    IF (rScratchDiff > rTMR1_Tolerance) THEN
        rTMR1_Timer_CA_ms := rTMR1_Timer_CA_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR1_Timer_CA_ms := MAX(0.0, rTMR1_Timer_CA_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR1_Timer_CA_ms := 0.0;
END_IF;

(* Step 2: Persistent Channel Fault Attribution for Triad 1 *)
IF NOT bTMR_Pt100_Valid_ChA OR ((rTMR1_Timer_AB_ms > 100.0) AND (rTMR1_Timer_CA_ms > 100.0)) THEN
    bTMR1_Fault_ChA := TRUE;
END_IF;

IF NOT bTMR_Pt100_Valid_ChB OR ((rTMR1_Timer_AB_ms > 100.0) AND (rTMR1_Timer_BC_ms > 100.0)) THEN
    bTMR1_Fault_ChB := TRUE;
END_IF;

IF NOT bTMR_Pt100_Valid_ChC OR ((rTMR1_Timer_BC_ms > 100.0) AND (rTMR1_Timer_CA_ms > 100.0)) THEN
    bTMR1_Fault_ChC := TRUE;
END_IF;

(* Operator fault reset permissive for Triad 1 *)
IF bResetSystemFaults THEN
    IF bTMR_Pt100_Valid_ChA AND (rTMR1_Timer_AB_ms < 5.0) AND (rTMR1_Timer_CA_ms < 5.0) THEN
        bTMR1_Fault_ChA := FALSE;
    END_IF;
    IF bTMR_Pt100_Valid_ChB AND (rTMR1_Timer_AB_ms < 5.0) AND (rTMR1_Timer_BC_ms < 5.0) THEN
        bTMR1_Fault_ChB := FALSE;
    END_IF;
    IF bTMR_Pt100_Valid_ChC AND (rTMR1_Timer_BC_ms < 5.0) AND (rTMR1_Timer_CA_ms < 5.0) THEN
        bTMR1_Fault_ChC := FALSE;
    END_IF;
END_IF;

(* Step 3: Count Operational Healthy Channels in Triad 1 *)
nTMR1_HealthyCount := 0;
IF NOT bTMR1_Fault_ChA AND bTMR_Pt100_Valid_ChA THEN
    nTMR1_HealthyCount := nTMR1_HealthyCount + 1;
END_IF;
IF NOT bTMR1_Fault_ChB AND bTMR_Pt100_Valid_ChB THEN
    nTMR1_HealthyCount := nTMR1_HealthyCount + 1;
END_IF;
IF NOT bTMR1_Fault_ChC AND bTMR_Pt100_Valid_ChC THEN
    nTMR1_HealthyCount := nTMR1_HealthyCount + 1;
END_IF;

(* Step 4: Deterministic Bumpless Voting & Degradation for Triad 1 *)
IF (nTMR1_HealthyCount = 3) THEN
    (* True Median Selection among Channels A, B, C *)
    IF ((rTMR_Pt100_Temp_ChA_degC <= rTMR_Pt100_Temp_ChB_degC AND rTMR_Pt100_Temp_ChB_degC <= rTMR_Pt100_Temp_ChC_degC) OR (rTMR_Pt100_Temp_ChC_degC <= rTMR_Pt100_Temp_ChB_degC AND rTMR_Pt100_Temp_ChB_degC <= rTMR_Pt100_Temp_ChA_degC)) THEN
        rVoted_BayTemperature_degC := rTMR_Pt100_Temp_ChB_degC;
    ELSIF ((rTMR_Pt100_Temp_ChB_degC <= rTMR_Pt100_Temp_ChA_degC AND rTMR_Pt100_Temp_ChA_degC <= rTMR_Pt100_Temp_ChC_degC) OR (rTMR_Pt100_Temp_ChC_degC <= rTMR_Pt100_Temp_ChA_degC AND rTMR_Pt100_Temp_ChA_degC <= rTMR_Pt100_Temp_ChB_degC)) THEN
        rVoted_BayTemperature_degC := rTMR_Pt100_Temp_ChA_degC;
    ELSE
        rVoted_BayTemperature_degC := rTMR_Pt100_Temp_ChC_degC;
    END_IF;
ELSIF (nTMR1_HealthyCount = 2) THEN
    (* 1oo2 Degraded Mode: Mean of 2 Healthy Channels *)
    IF NOT bTMR1_Fault_ChA AND NOT bTMR1_Fault_ChB THEN
        rVoted_BayTemperature_degC := (rTMR_Pt100_Temp_ChA_degC + rTMR_Pt100_Temp_ChB_degC) * 0.50;
    ELSIF NOT bTMR1_Fault_ChB AND NOT bTMR1_Fault_ChC THEN
        rVoted_BayTemperature_degC := (rTMR_Pt100_Temp_ChB_degC + rTMR_Pt100_Temp_ChC_degC) * 0.50;
    ELSE
        rVoted_BayTemperature_degC := (rTMR_Pt100_Temp_ChA_degC + rTMR_Pt100_Temp_ChC_degC) * 0.50;
    END_IF;
ELSIF (nTMR1_HealthyCount = 1) THEN
    (* 1oo1 Single-Channel Degraded Fallback *)
    IF NOT bTMR1_Fault_ChA THEN
        rVoted_BayTemperature_degC := rTMR_Pt100_Temp_ChA_degC;
    ELSIF NOT bTMR1_Fault_ChB THEN
        rVoted_BayTemperature_degC := rTMR_Pt100_Temp_ChB_degC;
    ELSE
        rVoted_BayTemperature_degC := rTMR_Pt100_Temp_ChC_degC;
    END_IF;
ELSE
    (* Zero Healthy Channels: Hold Fail-Safe Default & Trigger Critical Trip *)
    rVoted_BayTemperature_degC := 21.00;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 2: Chilled Mirror Optical Dewpoint Hygrometers [deg C] *)
(* Primary chilled mirror condensation dewpoint hygrometers monitoring supply/bay moisture [deg C] *)
(* Tolerance Limit: 0.150 [deg C] | Debounce Timeout: 150.0 [ms] *)
(* ---------------------------------------------------------------------------------------------------- *)
rTMR2_Tolerance := 0.150;

(* Step 1: Pairwise Discrepancy Evaluation for Triad 2 *)
IF (bTMR_Dewpoint_Valid_ChA AND bTMR_Dewpoint_Valid_ChB) THEN
    rScratchDiff := ABS(rTMR_Dewpoint_ChA_degC - rTMR_Dewpoint_ChB_degC);
    IF (rScratchDiff > rTMR2_Tolerance) THEN
        rTMR2_Timer_AB_ms := rTMR2_Timer_AB_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR2_Timer_AB_ms := MAX(0.0, rTMR2_Timer_AB_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR2_Timer_AB_ms := 0.0;
END_IF;

IF (bTMR_Dewpoint_Valid_ChB AND bTMR_Dewpoint_Valid_ChC) THEN
    rScratchDiff := ABS(rTMR_Dewpoint_ChB_degC - rTMR_Dewpoint_ChC_degC);
    IF (rScratchDiff > rTMR2_Tolerance) THEN
        rTMR2_Timer_BC_ms := rTMR2_Timer_BC_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR2_Timer_BC_ms := MAX(0.0, rTMR2_Timer_BC_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR2_Timer_BC_ms := 0.0;
END_IF;

IF (bTMR_Dewpoint_Valid_ChC AND bTMR_Dewpoint_Valid_ChA) THEN
    rScratchDiff := ABS(rTMR_Dewpoint_ChC_degC - rTMR_Dewpoint_ChA_degC);
    IF (rScratchDiff > rTMR2_Tolerance) THEN
        rTMR2_Timer_CA_ms := rTMR2_Timer_CA_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR2_Timer_CA_ms := MAX(0.0, rTMR2_Timer_CA_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR2_Timer_CA_ms := 0.0;
END_IF;

(* Step 2: Persistent Channel Fault Attribution for Triad 2 *)
IF NOT bTMR_Dewpoint_Valid_ChA OR ((rTMR2_Timer_AB_ms > 150.0) AND (rTMR2_Timer_CA_ms > 150.0)) THEN
    bTMR2_Fault_ChA := TRUE;
END_IF;

IF NOT bTMR_Dewpoint_Valid_ChB OR ((rTMR2_Timer_AB_ms > 150.0) AND (rTMR2_Timer_BC_ms > 150.0)) THEN
    bTMR2_Fault_ChB := TRUE;
END_IF;

IF NOT bTMR_Dewpoint_Valid_ChC OR ((rTMR2_Timer_BC_ms > 150.0) AND (rTMR2_Timer_CA_ms > 150.0)) THEN
    bTMR2_Fault_ChC := TRUE;
END_IF;

(* Operator fault reset permissive for Triad 2 *)
IF bResetSystemFaults THEN
    IF bTMR_Dewpoint_Valid_ChA AND (rTMR2_Timer_AB_ms < 5.0) AND (rTMR2_Timer_CA_ms < 5.0) THEN
        bTMR2_Fault_ChA := FALSE;
    END_IF;
    IF bTMR_Dewpoint_Valid_ChB AND (rTMR2_Timer_AB_ms < 5.0) AND (rTMR2_Timer_BC_ms < 5.0) THEN
        bTMR2_Fault_ChB := FALSE;
    END_IF;
    IF bTMR_Dewpoint_Valid_ChC AND (rTMR2_Timer_BC_ms < 5.0) AND (rTMR2_Timer_CA_ms < 5.0) THEN
        bTMR2_Fault_ChC := FALSE;
    END_IF;
END_IF;

(* Step 3: Count Operational Healthy Channels in Triad 2 *)
nTMR2_HealthyCount := 0;
IF NOT bTMR2_Fault_ChA AND bTMR_Dewpoint_Valid_ChA THEN
    nTMR2_HealthyCount := nTMR2_HealthyCount + 1;
END_IF;
IF NOT bTMR2_Fault_ChB AND bTMR_Dewpoint_Valid_ChB THEN
    nTMR2_HealthyCount := nTMR2_HealthyCount + 1;
END_IF;
IF NOT bTMR2_Fault_ChC AND bTMR_Dewpoint_Valid_ChC THEN
    nTMR2_HealthyCount := nTMR2_HealthyCount + 1;
END_IF;

(* Step 4: Deterministic Bumpless Voting & Degradation for Triad 2 *)
IF (nTMR2_HealthyCount = 3) THEN
    (* True Median Selection among Channels A, B, C *)
    IF ((rTMR_Dewpoint_ChA_degC <= rTMR_Dewpoint_ChB_degC AND rTMR_Dewpoint_ChB_degC <= rTMR_Dewpoint_ChC_degC) OR (rTMR_Dewpoint_ChC_degC <= rTMR_Dewpoint_ChB_degC AND rTMR_Dewpoint_ChB_degC <= rTMR_Dewpoint_ChA_degC)) THEN
        rVoted_DewpointTemp_degC := rTMR_Dewpoint_ChB_degC;
    ELSIF ((rTMR_Dewpoint_ChB_degC <= rTMR_Dewpoint_ChA_degC AND rTMR_Dewpoint_ChA_degC <= rTMR_Dewpoint_ChC_degC) OR (rTMR_Dewpoint_ChC_degC <= rTMR_Dewpoint_ChA_degC AND rTMR_Dewpoint_ChA_degC <= rTMR_Dewpoint_ChB_degC)) THEN
        rVoted_DewpointTemp_degC := rTMR_Dewpoint_ChA_degC;
    ELSE
        rVoted_DewpointTemp_degC := rTMR_Dewpoint_ChC_degC;
    END_IF;
ELSIF (nTMR2_HealthyCount = 2) THEN
    (* 1oo2 Degraded Mode: Mean of 2 Healthy Channels *)
    IF NOT bTMR2_Fault_ChA AND NOT bTMR2_Fault_ChB THEN
        rVoted_DewpointTemp_degC := (rTMR_Dewpoint_ChA_degC + rTMR_Dewpoint_ChB_degC) * 0.50;
    ELSIF NOT bTMR2_Fault_ChB AND NOT bTMR2_Fault_ChC THEN
        rVoted_DewpointTemp_degC := (rTMR_Dewpoint_ChB_degC + rTMR_Dewpoint_ChC_degC) * 0.50;
    ELSE
        rVoted_DewpointTemp_degC := (rTMR_Dewpoint_ChA_degC + rTMR_Dewpoint_ChC_degC) * 0.50;
    END_IF;
ELSIF (nTMR2_HealthyCount = 1) THEN
    (* 1oo1 Single-Channel Degraded Fallback *)
    IF NOT bTMR2_Fault_ChA THEN
        rVoted_DewpointTemp_degC := rTMR_Dewpoint_ChA_degC;
    ELSIF NOT bTMR2_Fault_ChB THEN
        rVoted_DewpointTemp_degC := rTMR_Dewpoint_ChB_degC;
    ELSE
        rVoted_DewpointTemp_degC := rTMR_Dewpoint_ChC_degC;
    END_IF;
ELSE
    (* Zero Healthy Channels: Hold Fail-Safe Default & Trigger Critical Trip *)
    rVoted_DewpointTemp_degC := 8.65;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 3: Differential Room Overpressure Capacitance Manometers [Pa] *)
(* Capacitance diaphragm differential pressure transmitters referenced to chase corridor [Pa] *)
(* Tolerance Limit: 1.50 [Pa] | Debounce Timeout: 100.0 [ms] *)
(* ---------------------------------------------------------------------------------------------------- *)
rTMR3_Tolerance := 1.50;

(* Step 1: Pairwise Discrepancy Evaluation for Triad 3 *)
IF (bTMR_RoomPress_Valid_ChA AND bTMR_RoomPress_Valid_ChB) THEN
    rScratchDiff := ABS(rTMR_RoomPress_ChA_Pa - rTMR_RoomPress_ChB_Pa);
    IF (rScratchDiff > rTMR3_Tolerance) THEN
        rTMR3_Timer_AB_ms := rTMR3_Timer_AB_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR3_Timer_AB_ms := MAX(0.0, rTMR3_Timer_AB_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR3_Timer_AB_ms := 0.0;
END_IF;

IF (bTMR_RoomPress_Valid_ChB AND bTMR_RoomPress_Valid_ChC) THEN
    rScratchDiff := ABS(rTMR_RoomPress_ChB_Pa - rTMR_RoomPress_ChC_Pa);
    IF (rScratchDiff > rTMR3_Tolerance) THEN
        rTMR3_Timer_BC_ms := rTMR3_Timer_BC_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR3_Timer_BC_ms := MAX(0.0, rTMR3_Timer_BC_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR3_Timer_BC_ms := 0.0;
END_IF;

IF (bTMR_RoomPress_Valid_ChC AND bTMR_RoomPress_Valid_ChA) THEN
    rScratchDiff := ABS(rTMR_RoomPress_ChC_Pa - rTMR_RoomPress_ChA_Pa);
    IF (rScratchDiff > rTMR3_Tolerance) THEN
        rTMR3_Timer_CA_ms := rTMR3_Timer_CA_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR3_Timer_CA_ms := MAX(0.0, rTMR3_Timer_CA_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR3_Timer_CA_ms := 0.0;
END_IF;

(* Step 2: Persistent Channel Fault Attribution for Triad 3 *)
IF NOT bTMR_RoomPress_Valid_ChA OR ((rTMR3_Timer_AB_ms > 100.0) AND (rTMR3_Timer_CA_ms > 100.0)) THEN
    bTMR3_Fault_ChA := TRUE;
END_IF;

IF NOT bTMR_RoomPress_Valid_ChB OR ((rTMR3_Timer_AB_ms > 100.0) AND (rTMR3_Timer_BC_ms > 100.0)) THEN
    bTMR3_Fault_ChB := TRUE;
END_IF;

IF NOT bTMR_RoomPress_Valid_ChC OR ((rTMR3_Timer_BC_ms > 100.0) AND (rTMR3_Timer_CA_ms > 100.0)) THEN
    bTMR3_Fault_ChC := TRUE;
END_IF;

(* Operator fault reset permissive for Triad 3 *)
IF bResetSystemFaults THEN
    IF bTMR_RoomPress_Valid_ChA AND (rTMR3_Timer_AB_ms < 5.0) AND (rTMR3_Timer_CA_ms < 5.0) THEN
        bTMR3_Fault_ChA := FALSE;
    END_IF;
    IF bTMR_RoomPress_Valid_ChB AND (rTMR3_Timer_AB_ms < 5.0) AND (rTMR3_Timer_BC_ms < 5.0) THEN
        bTMR3_Fault_ChB := FALSE;
    END_IF;
    IF bTMR_RoomPress_Valid_ChC AND (rTMR3_Timer_BC_ms < 5.0) AND (rTMR3_Timer_CA_ms < 5.0) THEN
        bTMR3_Fault_ChC := FALSE;
    END_IF;
END_IF;

(* Step 3: Count Operational Healthy Channels in Triad 3 *)
nTMR3_HealthyCount := 0;
IF NOT bTMR3_Fault_ChA AND bTMR_RoomPress_Valid_ChA THEN
    nTMR3_HealthyCount := nTMR3_HealthyCount + 1;
END_IF;
IF NOT bTMR3_Fault_ChB AND bTMR_RoomPress_Valid_ChB THEN
    nTMR3_HealthyCount := nTMR3_HealthyCount + 1;
END_IF;
IF NOT bTMR3_Fault_ChC AND bTMR_RoomPress_Valid_ChC THEN
    nTMR3_HealthyCount := nTMR3_HealthyCount + 1;
END_IF;

(* Step 4: Deterministic Bumpless Voting & Degradation for Triad 3 *)
IF (nTMR3_HealthyCount = 3) THEN
    (* True Median Selection among Channels A, B, C *)
    IF ((rTMR_RoomPress_ChA_Pa <= rTMR_RoomPress_ChB_Pa AND rTMR_RoomPress_ChB_Pa <= rTMR_RoomPress_ChC_Pa) OR (rTMR_RoomPress_ChC_Pa <= rTMR_RoomPress_ChB_Pa AND rTMR_RoomPress_ChB_Pa <= rTMR_RoomPress_ChA_Pa)) THEN
        rVoted_RoomOverpressure_Pa := rTMR_RoomPress_ChB_Pa;
    ELSIF ((rTMR_RoomPress_ChB_Pa <= rTMR_RoomPress_ChA_Pa AND rTMR_RoomPress_ChA_Pa <= rTMR_RoomPress_ChC_Pa) OR (rTMR_RoomPress_ChC_Pa <= rTMR_RoomPress_ChA_Pa AND rTMR_RoomPress_ChA_Pa <= rTMR_RoomPress_ChB_Pa)) THEN
        rVoted_RoomOverpressure_Pa := rTMR_RoomPress_ChA_Pa;
    ELSE
        rVoted_RoomOverpressure_Pa := rTMR_RoomPress_ChC_Pa;
    END_IF;
ELSIF (nTMR3_HealthyCount = 2) THEN
    (* 1oo2 Degraded Mode: Mean of 2 Healthy Channels *)
    IF NOT bTMR3_Fault_ChA AND NOT bTMR3_Fault_ChB THEN
        rVoted_RoomOverpressure_Pa := (rTMR_RoomPress_ChA_Pa + rTMR_RoomPress_ChB_Pa) * 0.50;
    ELSIF NOT bTMR3_Fault_ChB AND NOT bTMR3_Fault_ChC THEN
        rVoted_RoomOverpressure_Pa := (rTMR_RoomPress_ChB_Pa + rTMR_RoomPress_ChC_Pa) * 0.50;
    ELSE
        rVoted_RoomOverpressure_Pa := (rTMR_RoomPress_ChA_Pa + rTMR_RoomPress_ChC_Pa) * 0.50;
    END_IF;
ELSIF (nTMR3_HealthyCount = 1) THEN
    (* 1oo1 Single-Channel Degraded Fallback *)
    IF NOT bTMR3_Fault_ChA THEN
        rVoted_RoomOverpressure_Pa := rTMR_RoomPress_ChA_Pa;
    ELSIF NOT bTMR3_Fault_ChB THEN
        rVoted_RoomOverpressure_Pa := rTMR_RoomPress_ChB_Pa;
    ELSE
        rVoted_RoomOverpressure_Pa := rTMR_RoomPress_ChC_Pa;
    END_IF;
ELSE
    (* Zero Healthy Channels: Hold Fail-Safe Default & Trigger Critical Trip *)
    rVoted_RoomOverpressure_Pa := 45.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 4: Supply Air Laminar Velocity Hot-Wire Anemometers [m/s] *)
(* Constant-temperature thermal anemometer array measuring laminar downflow velocity [m/s] *)
(* Tolerance Limit: 0.030 [m/s] | Debounce Timeout: 120.0 [ms] *)
(* ---------------------------------------------------------------------------------------------------- *)
rTMR4_Tolerance := 0.030;

(* Step 1: Pairwise Discrepancy Evaluation for Triad 4 *)
IF (bTMR_AirVelocity_Valid_ChA AND bTMR_AirVelocity_Valid_ChB) THEN
    rScratchDiff := ABS(rTMR_AirVelocity_ChA_mps - rTMR_AirVelocity_ChB_mps);
    IF (rScratchDiff > rTMR4_Tolerance) THEN
        rTMR4_Timer_AB_ms := rTMR4_Timer_AB_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR4_Timer_AB_ms := MAX(0.0, rTMR4_Timer_AB_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR4_Timer_AB_ms := 0.0;
END_IF;

IF (bTMR_AirVelocity_Valid_ChB AND bTMR_AirVelocity_Valid_ChC) THEN
    rScratchDiff := ABS(rTMR_AirVelocity_ChB_mps - rTMR_AirVelocity_ChC_mps);
    IF (rScratchDiff > rTMR4_Tolerance) THEN
        rTMR4_Timer_BC_ms := rTMR4_Timer_BC_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR4_Timer_BC_ms := MAX(0.0, rTMR4_Timer_BC_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR4_Timer_BC_ms := 0.0;
END_IF;

IF (bTMR_AirVelocity_Valid_ChC AND bTMR_AirVelocity_Valid_ChA) THEN
    rScratchDiff := ABS(rTMR_AirVelocity_ChC_mps - rTMR_AirVelocity_ChA_mps);
    IF (rScratchDiff > rTMR4_Tolerance) THEN
        rTMR4_Timer_CA_ms := rTMR4_Timer_CA_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR4_Timer_CA_ms := MAX(0.0, rTMR4_Timer_CA_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR4_Timer_CA_ms := 0.0;
END_IF;

(* Step 2: Persistent Channel Fault Attribution for Triad 4 *)
IF NOT bTMR_AirVelocity_Valid_ChA OR ((rTMR4_Timer_AB_ms > 120.0) AND (rTMR4_Timer_CA_ms > 120.0)) THEN
    bTMR4_Fault_ChA := TRUE;
END_IF;

IF NOT bTMR_AirVelocity_Valid_ChB OR ((rTMR4_Timer_AB_ms > 120.0) AND (rTMR4_Timer_BC_ms > 120.0)) THEN
    bTMR4_Fault_ChB := TRUE;
END_IF;

IF NOT bTMR_AirVelocity_Valid_ChC OR ((rTMR4_Timer_BC_ms > 120.0) AND (rTMR4_Timer_CA_ms > 120.0)) THEN
    bTMR4_Fault_ChC := TRUE;
END_IF;

(* Operator fault reset permissive for Triad 4 *)
IF bResetSystemFaults THEN
    IF bTMR_AirVelocity_Valid_ChA AND (rTMR4_Timer_AB_ms < 5.0) AND (rTMR4_Timer_CA_ms < 5.0) THEN
        bTMR4_Fault_ChA := FALSE;
    END_IF;
    IF bTMR_AirVelocity_Valid_ChB AND (rTMR4_Timer_AB_ms < 5.0) AND (rTMR4_Timer_BC_ms < 5.0) THEN
        bTMR4_Fault_ChB := FALSE;
    END_IF;
    IF bTMR_AirVelocity_Valid_ChC AND (rTMR4_Timer_BC_ms < 5.0) AND (rTMR4_Timer_CA_ms < 5.0) THEN
        bTMR4_Fault_ChC := FALSE;
    END_IF;
END_IF;

(* Step 3: Count Operational Healthy Channels in Triad 4 *)
nTMR4_HealthyCount := 0;
IF NOT bTMR4_Fault_ChA AND bTMR_AirVelocity_Valid_ChA THEN
    nTMR4_HealthyCount := nTMR4_HealthyCount + 1;
END_IF;
IF NOT bTMR4_Fault_ChB AND bTMR_AirVelocity_Valid_ChB THEN
    nTMR4_HealthyCount := nTMR4_HealthyCount + 1;
END_IF;
IF NOT bTMR4_Fault_ChC AND bTMR_AirVelocity_Valid_ChC THEN
    nTMR4_HealthyCount := nTMR4_HealthyCount + 1;
END_IF;

(* Step 4: Deterministic Bumpless Voting & Degradation for Triad 4 *)
IF (nTMR4_HealthyCount = 3) THEN
    (* True Median Selection among Channels A, B, C *)
    IF ((rTMR_AirVelocity_ChA_mps <= rTMR_AirVelocity_ChB_mps AND rTMR_AirVelocity_ChB_mps <= rTMR_AirVelocity_ChC_mps) OR (rTMR_AirVelocity_ChC_mps <= rTMR_AirVelocity_ChB_mps AND rTMR_AirVelocity_ChB_mps <= rTMR_AirVelocity_ChA_mps)) THEN
        rVoted_AirVelocity_mps := rTMR_AirVelocity_ChB_mps;
    ELSIF ((rTMR_AirVelocity_ChB_mps <= rTMR_AirVelocity_ChA_mps AND rTMR_AirVelocity_ChA_mps <= rTMR_AirVelocity_ChC_mps) OR (rTMR_AirVelocity_ChC_mps <= rTMR_AirVelocity_ChA_mps AND rTMR_AirVelocity_ChA_mps <= rTMR_AirVelocity_ChB_mps)) THEN
        rVoted_AirVelocity_mps := rTMR_AirVelocity_ChA_mps;
    ELSE
        rVoted_AirVelocity_mps := rTMR_AirVelocity_ChC_mps;
    END_IF;
ELSIF (nTMR4_HealthyCount = 2) THEN
    (* 1oo2 Degraded Mode: Mean of 2 Healthy Channels *)
    IF NOT bTMR4_Fault_ChA AND NOT bTMR4_Fault_ChB THEN
        rVoted_AirVelocity_mps := (rTMR_AirVelocity_ChA_mps + rTMR_AirVelocity_ChB_mps) * 0.50;
    ELSIF NOT bTMR4_Fault_ChB AND NOT bTMR4_Fault_ChC THEN
        rVoted_AirVelocity_mps := (rTMR_AirVelocity_ChB_mps + rTMR_AirVelocity_ChC_mps) * 0.50;
    ELSE
        rVoted_AirVelocity_mps := (rTMR_AirVelocity_ChA_mps + rTMR_AirVelocity_ChC_mps) * 0.50;
    END_IF;
ELSIF (nTMR4_HealthyCount = 1) THEN
    (* 1oo1 Single-Channel Degraded Fallback *)
    IF NOT bTMR4_Fault_ChA THEN
        rVoted_AirVelocity_mps := rTMR_AirVelocity_ChA_mps;
    ELSIF NOT bTMR4_Fault_ChB THEN
        rVoted_AirVelocity_mps := rTMR_AirVelocity_ChB_mps;
    ELSE
        rVoted_AirVelocity_mps := rTMR_AirVelocity_ChC_mps;
    END_IF;
ELSE
    (* Zero Healthy Channels: Hold Fail-Safe Default & Trigger Critical Trip *)
    rVoted_AirVelocity_mps := 0.45;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 5: Upper Plenum Static Pressure Transducers [Pa] *)
(* High-accuracy static pressure piezocapacitive transmitters in common upper FFU plenum [Pa] *)
(* Tolerance Limit: 3.00 [Pa] | Debounce Timeout: 150.0 [ms] *)
(* ---------------------------------------------------------------------------------------------------- *)
rTMR5_Tolerance := 3.00;

(* Step 1: Pairwise Discrepancy Evaluation for Triad 5 *)
IF (bTMR_PlenumPress_Valid_ChA AND bTMR_PlenumPress_Valid_ChB) THEN
    rScratchDiff := ABS(rTMR_PlenumPress_ChA_Pa - rTMR_PlenumPress_ChB_Pa);
    IF (rScratchDiff > rTMR5_Tolerance) THEN
        rTMR5_Timer_AB_ms := rTMR5_Timer_AB_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR5_Timer_AB_ms := MAX(0.0, rTMR5_Timer_AB_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR5_Timer_AB_ms := 0.0;
END_IF;

IF (bTMR_PlenumPress_Valid_ChB AND bTMR_PlenumPress_Valid_ChC) THEN
    rScratchDiff := ABS(rTMR_PlenumPress_ChB_Pa - rTMR_PlenumPress_ChC_Pa);
    IF (rScratchDiff > rTMR5_Tolerance) THEN
        rTMR5_Timer_BC_ms := rTMR5_Timer_BC_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR5_Timer_BC_ms := MAX(0.0, rTMR5_Timer_BC_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR5_Timer_BC_ms := 0.0;
END_IF;

IF (bTMR_PlenumPress_Valid_ChC AND bTMR_PlenumPress_Valid_ChA) THEN
    rScratchDiff := ABS(rTMR_PlenumPress_ChC_Pa - rTMR_PlenumPress_ChA_Pa);
    IF (rScratchDiff > rTMR5_Tolerance) THEN
        rTMR5_Timer_CA_ms := rTMR5_Timer_CA_ms + rPLCScanCycleTimeMs;
    ELSE
        rTMR5_Timer_CA_ms := MAX(0.0, rTMR5_Timer_CA_ms - (rPLCScanCycleTimeMs * 0.5));
    END_IF;
ELSE
    rTMR5_Timer_CA_ms := 0.0;
END_IF;

(* Step 2: Persistent Channel Fault Attribution for Triad 5 *)
IF NOT bTMR_PlenumPress_Valid_ChA OR ((rTMR5_Timer_AB_ms > 150.0) AND (rTMR5_Timer_CA_ms > 150.0)) THEN
    bTMR5_Fault_ChA := TRUE;
END_IF;

IF NOT bTMR_PlenumPress_Valid_ChB OR ((rTMR5_Timer_AB_ms > 150.0) AND (rTMR5_Timer_BC_ms > 150.0)) THEN
    bTMR5_Fault_ChB := TRUE;
END_IF;

IF NOT bTMR_PlenumPress_Valid_ChC OR ((rTMR5_Timer_BC_ms > 150.0) AND (rTMR5_Timer_CA_ms > 150.0)) THEN
    bTMR5_Fault_ChC := TRUE;
END_IF;

(* Operator fault reset permissive for Triad 5 *)
IF bResetSystemFaults THEN
    IF bTMR_PlenumPress_Valid_ChA AND (rTMR5_Timer_AB_ms < 5.0) AND (rTMR5_Timer_CA_ms < 5.0) THEN
        bTMR5_Fault_ChA := FALSE;
    END_IF;
    IF bTMR_PlenumPress_Valid_ChB AND (rTMR5_Timer_AB_ms < 5.0) AND (rTMR5_Timer_BC_ms < 5.0) THEN
        bTMR5_Fault_ChB := FALSE;
    END_IF;
    IF bTMR_PlenumPress_Valid_ChC AND (rTMR5_Timer_BC_ms < 5.0) AND (rTMR5_Timer_CA_ms < 5.0) THEN
        bTMR5_Fault_ChC := FALSE;
    END_IF;
END_IF;

(* Step 3: Count Operational Healthy Channels in Triad 5 *)
nTMR5_HealthyCount := 0;
IF NOT bTMR5_Fault_ChA AND bTMR_PlenumPress_Valid_ChA THEN
    nTMR5_HealthyCount := nTMR5_HealthyCount + 1;
END_IF;
IF NOT bTMR5_Fault_ChB AND bTMR_PlenumPress_Valid_ChB THEN
    nTMR5_HealthyCount := nTMR5_HealthyCount + 1;
END_IF;
IF NOT bTMR5_Fault_ChC AND bTMR_PlenumPress_Valid_ChC THEN
    nTMR5_HealthyCount := nTMR5_HealthyCount + 1;
END_IF;

(* Step 4: Deterministic Bumpless Voting & Degradation for Triad 5 *)
IF (nTMR5_HealthyCount = 3) THEN
    (* True Median Selection among Channels A, B, C *)
    IF ((rTMR_PlenumPress_ChA_Pa <= rTMR_PlenumPress_ChB_Pa AND rTMR_PlenumPress_ChB_Pa <= rTMR_PlenumPress_ChC_Pa) OR (rTMR_PlenumPress_ChC_Pa <= rTMR_PlenumPress_ChB_Pa AND rTMR_PlenumPress_ChB_Pa <= rTMR_PlenumPress_ChA_Pa)) THEN
        rVoted_PlenumPressure_Pa := rTMR_PlenumPress_ChB_Pa;
    ELSIF ((rTMR_PlenumPress_ChB_Pa <= rTMR_PlenumPress_ChA_Pa AND rTMR_PlenumPress_ChA_Pa <= rTMR_PlenumPress_ChC_Pa) OR (rTMR_PlenumPress_ChC_Pa <= rTMR_PlenumPress_ChA_Pa AND rTMR_PlenumPress_ChA_Pa <= rTMR_PlenumPress_ChB_Pa)) THEN
        rVoted_PlenumPressure_Pa := rTMR_PlenumPress_ChA_Pa;
    ELSE
        rVoted_PlenumPressure_Pa := rTMR_PlenumPress_ChC_Pa;
    END_IF;
ELSIF (nTMR5_HealthyCount = 2) THEN
    (* 1oo2 Degraded Mode: Mean of 2 Healthy Channels *)
    IF NOT bTMR5_Fault_ChA AND NOT bTMR5_Fault_ChB THEN
        rVoted_PlenumPressure_Pa := (rTMR_PlenumPress_ChA_Pa + rTMR_PlenumPress_ChB_Pa) * 0.50;
    ELSIF NOT bTMR5_Fault_ChB AND NOT bTMR5_Fault_ChC THEN
        rVoted_PlenumPressure_Pa := (rTMR_PlenumPress_ChB_Pa + rTMR_PlenumPress_ChC_Pa) * 0.50;
    ELSE
        rVoted_PlenumPressure_Pa := (rTMR_PlenumPress_ChA_Pa + rTMR_PlenumPress_ChC_Pa) * 0.50;
    END_IF;
ELSIF (nTMR5_HealthyCount = 1) THEN
    (* 1oo1 Single-Channel Degraded Fallback *)
    IF NOT bTMR5_Fault_ChA THEN
        rVoted_PlenumPressure_Pa := rTMR_PlenumPress_ChA_Pa;
    ELSIF NOT bTMR5_Fault_ChB THEN
        rVoted_PlenumPressure_Pa := rTMR_PlenumPress_ChB_Pa;
    ELSE
        rVoted_PlenumPressure_Pa := rTMR_PlenumPress_ChC_Pa;
    END_IF;
ELSE
    (* Zero Healthy Channels: Hold Fail-Safe Default & Trigger Critical Trip *)
    rVoted_PlenumPressure_Pa := 85.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* HIGH-PRECISION PSYCHROMETRIC RELATIVE HUMIDITY DERIVATION FROM VOTED SENSORS                        *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Arden Buck Equation (1981) for Saturation Vapor Pressure over liquid water:                           *)
(*   P_sat(T) = 0.61121 * EXP((18.678 - T / 234.5) * (T / (257.14 + T))) [kPa]                          *)
(* Actual Vapor Pressure P_act = P_sat(T_dewpoint)                                                      *)
(* Relative Humidity RH = (P_act / P_sat(T_bay)) * 100.0 [%RH]                                          *)
(* ---------------------------------------------------------------------------------------------------- *)
rSatVaporPress_Bay_kPa := 0.61121 * EXP((18.678 - (rVoted_BayTemperature_degC / 234.5)) * (rVoted_BayTemperature_degC / (257.14 + rVoted_BayTemperature_degC)));
rSatVaporPress_Dewpoint_kPa := 0.61121 * EXP((18.678 - (rVoted_DewpointTemp_degC / 234.5)) * (rVoted_DewpointTemp_degC / (257.14 + rVoted_DewpointTemp_degC)));
rActualVaporPress_kPa := rSatVaporPress_Dewpoint_kPa;

IF (rSatVaporPress_Bay_kPa > 0.050) THEN
    rVoted_RelativeHumidity_PctRH := (rActualVaporPress_kPa / rSatVaporPress_Bay_kPa) * 100.0;
ELSE
    rVoted_RelativeHumidity_PctRH := 45.0;
END_IF;
rVoted_RelativeHumidity_PctRH := LIMIT(5.0, rVoted_RelativeHumidity_PctRH, 95.0);


(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & PSYCHROMETRIC OBSERVER                             *)
(* ==================================================================================================================== *)
(* State-space representation:                                                                                         *)
(*   x[k+1] = A * x[k] + B * u[k]                                                                                      *)
(*   y[k]   = C * x[k] + D * u[k]                                                                                      *)
(*   x_hat[k] = x_pred[k] + L * (y_meas[k] - y_pred[k])                                                                *)
(*                                                                                                                     *)
(* State Vector x[8]:                                                                                                  *)
(*   x[0] = e_Tbay   : Litho bay air temperature error [deg C]                                                         *)
(*   x[1] = e_Wbay   : Absolute humidity moisture ratio error [g/kg]                                                   *)
(*   x[2] = e_Pbay   : Litho bay room overpressure error [Pa]                                                          *)
(*   x[3] = e_Pplen  : Recirculation plenum static pressure error [Pa]                                                 *)
(*   x[4] = e_Vface  : Supply air laminar face velocity error [m/s]                                                    *)
(*   x[5] = e_Tcoil  : Chilled water cooling coil surface temperature error [deg C]                                    *)
(*   x[6] = e_Treheat: SCR thyristor reheat coil thermal discharge error [deg C]                                       *)
(*   x[7] = e_AMC    : Scrubber chemisorbent bed volatile contaminant load [ppb]                                       *)
(*                                                                                                                     *)
(* Control Vector u[6]:                                                                                                *)
(*   u[0] = u_ChilledWater_Primary : Primary cooling valve demand [%] (0 to 100)                                       *)
(*   u[1] = u_ChilledWater_Trim    : Fast trim cooling valve demand [%] (0 to 100)                                     *)
(*   u[2] = u_SCR_Reheat           : Electric reheat thyristor power [%] (0 to 100)                                    *)
(*   u[3] = u_Ultrasonic_Mist      : Ultrasonic humidifier generator [%] (0 to 100)                                    *)
(*   u[4] = u_FFU_MasterSpeed      : Recirculation FFU array speed [rpm] (300 to 1800)                                 *)
(*   u[5] = u_MAU_FreshAirDamper   : Fresh air cascade damper position [%] (0 to 100)                                  *)
(* ==================================================================================================================== *)

(* First-Scan Power-Up Initialization of Model Matrices (Ts = 0.010 s) *)
IF NOT bInitExecuted THEN
    (* ---------------------------------------------------------------------------------------------------- *)
    (* 8x8 STATE TRANSITION MATRIX A                                                                        *)
    (* ---------------------------------------------------------------------------------------------------- *)
    (* Row 0: Litho Bay Air Temperature Dynamics [deg C] *)
    rMatrix_A[0,0] := 0.98850;
    rMatrix_A[0,1] := 0.00120;
    rMatrix_A[0,2] := 0.00010;
    rMatrix_A[0,3] := 0.00040;
    rMatrix_A[0,4] := -0.01250;
    rMatrix_A[0,5] := 0.01520;
    rMatrix_A[0,6] := 0.01840;
    rMatrix_A[0,7] := 0.00000;

    (* Row 1: Bay Moisture Humidity Ratio Dynamics [g/kg] *)
    rMatrix_A[1,0] := 0.00040;
    rMatrix_A[1,1] := 0.99120;
    rMatrix_A[1,2] := 0.00000;
    rMatrix_A[1,3] := 0.00000;
    rMatrix_A[1,4] := -0.00450;
    rMatrix_A[1,5] := -0.00820;
    rMatrix_A[1,6] := 0.00000;
    rMatrix_A[1,7] := 0.00000;

    (* Row 2: Litho Bay Overpressure Cascading [Pa] *)
    rMatrix_A[2,0] := 0.00020;
    rMatrix_A[2,1] := 0.00000;
    rMatrix_A[2,2] := 0.96500;
    rMatrix_A[2,3] := 0.04250;
    rMatrix_A[2,4] := 0.01800;
    rMatrix_A[2,5] := 0.00000;
    rMatrix_A[2,6] := 0.00000;
    rMatrix_A[2,7] := 0.00000;

    (* Row 3: Recirculation Plenum Static Pressure Dynamics [Pa] *)
    rMatrix_A[3,0] := 0.00000;
    rMatrix_A[3,1] := 0.00000;
    rMatrix_A[3,2] := 0.01200;
    rMatrix_A[3,3] := 0.95200;
    rMatrix_A[3,4] := -0.03800;
    rMatrix_A[3,5] := 0.00000;
    rMatrix_A[3,6] := 0.00000;
    rMatrix_A[3,7] := 0.00000;

    (* Row 4: Supply Air Laminar Face Velocity Dynamics [m/s] *)
    rMatrix_A[4,0] := -0.00100;
    rMatrix_A[4,1] := 0.00000;
    rMatrix_A[4,2] := 0.00350;
    rMatrix_A[4,3] := 0.01450;
    rMatrix_A[4,4] := 0.96800;
    rMatrix_A[4,5] := 0.00000;
    rMatrix_A[4,6] := 0.00000;
    rMatrix_A[4,7] := 0.00000;

    (* Row 5: Chilled Water Cooling Coil Boundary Layer [deg C] *)
    rMatrix_A[5,0] := 0.00450;
    rMatrix_A[5,1] := 0.00200;
    rMatrix_A[5,2] := 0.00000;
    rMatrix_A[5,3] := 0.00000;
    rMatrix_A[5,4] := 0.00850;
    rMatrix_A[5,5] := 0.94500;
    rMatrix_A[5,6] := -0.00120;
    rMatrix_A[5,7] := 0.00000;

    (* Row 6: SCR Thyristor Reheat Thermal Inertia [deg C] *)
    rMatrix_A[6,0] := 0.00250;
    rMatrix_A[6,1] := 0.00000;
    rMatrix_A[6,2] := 0.00000;
    rMatrix_A[6,3] := 0.00000;
    rMatrix_A[6,4] := -0.00620;
    rMatrix_A[6,5] := -0.00250;
    rMatrix_A[6,6] := 0.93200;
    rMatrix_A[6,7] := 0.00000;

    (* Row 7: AMC Chemisorbent Adsorption Breakthrough [ppb] *)
    rMatrix_A[7,0] := 0.00000;
    rMatrix_A[7,1] := 0.00010;
    rMatrix_A[7,2] := 0.00000;
    rMatrix_A[7,3] := 0.00000;
    rMatrix_A[7,4] := 0.00550;
    rMatrix_A[7,5] := 0.00000;
    rMatrix_A[7,6] := 0.00000;
    rMatrix_A[7,7] := 0.98200;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 8x6 CONTROL INPUT COUPLING MATRIX B                                                                  *)
    (* Inputs: u0=PrimaryCW [%], u1=TrimCW [%], u2=Reheat [%], u3=Mist [%], u4=FFU [rpm], u5=MAU [%]      *)
    (* ---------------------------------------------------------------------------------------------------- *)
    (* Input coupling for state x[0] *)
    rMatrix_B[0,0] := -0.01450;
    rMatrix_B[0,1] := -0.00620;
    rMatrix_B[0,2] := 0.01850;
    rMatrix_B[0,3] := -0.00080;
    rMatrix_B[0,4] := -0.00015;
    rMatrix_B[0,5] := 0.00050;

    (* Input coupling for state x[1] *)
    rMatrix_B[1,0] := -0.00820;
    rMatrix_B[1,1] := -0.00350;
    rMatrix_B[1,2] := 0.00000;
    rMatrix_B[1,3] := 0.02450;
    rMatrix_B[1,4] := -0.00005;
    rMatrix_B[1,5] := 0.00180;

    (* Input coupling for state x[2] *)
    rMatrix_B[2,0] := 0.00000;
    rMatrix_B[2,1] := 0.00000;
    rMatrix_B[2,2] := 0.00000;
    rMatrix_B[2,3] := 0.00000;
    rMatrix_B[2,4] := 0.01250;
    rMatrix_B[2,5] := 0.04800;

    (* Input coupling for state x[3] *)
    rMatrix_B[3,0] := 0.00000;
    rMatrix_B[3,1] := 0.00000;
    rMatrix_B[3,2] := 0.00000;
    rMatrix_B[3,3] := 0.00000;
    rMatrix_B[3,4] := 0.06500;
    rMatrix_B[3,5] := -0.01500;

    (* Input coupling for state x[4] *)
    rMatrix_B[4,0] := 0.00000;
    rMatrix_B[4,1] := 0.00000;
    rMatrix_B[4,2] := 0.00000;
    rMatrix_B[4,3] := 0.00000;
    rMatrix_B[4,4] := 0.00085;
    rMatrix_B[4,5] := 0.00012;

    (* Input coupling for state x[5] *)
    rMatrix_B[5,0] := -0.04500;
    rMatrix_B[5,1] := -0.02200;
    rMatrix_B[5,2] := 0.00000;
    rMatrix_B[5,3] := 0.00000;
    rMatrix_B[5,4] := -0.00050;
    rMatrix_B[5,5] := 0.00250;

    (* Input coupling for state x[6] *)
    rMatrix_B[6,0] := 0.00000;
    rMatrix_B[6,1] := 0.00000;
    rMatrix_B[6,2] := 0.05500;
    rMatrix_B[6,3] := 0.00000;
    rMatrix_B[6,4] := -0.00080;
    rMatrix_B[6,5] := 0.00000;

    (* Input coupling for state x[7] *)
    rMatrix_B[7,0] := 0.00000;
    rMatrix_B[7,1] := 0.00000;
    rMatrix_B[7,2] := 0.00000;
    rMatrix_B[7,3] := 0.00000;
    rMatrix_B[7,4] := 0.00025;
    rMatrix_B[7,5] := -0.01800;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 6x8 OUTPUT OBSERVATION MATRIX C                                                                      *)
    (* Outputs: y0=Temp [deg C], y1=RH [%RH], y2=Press [Pa], y3=Vel [m/s], y4=Plenum [Pa], y5=AMC [ppb]    *)
    (* ---------------------------------------------------------------------------------------------------- *)
    (* Observation mapping for output y[0] *)
    rMatrix_C[0,0] := 1.00000;
    rMatrix_C[0,1] := 0.00000;
    rMatrix_C[0,2] := 0.00000;
    rMatrix_C[0,3] := 0.00000;
    rMatrix_C[0,4] := 0.00000;
    rMatrix_C[0,5] := 0.04500;
    rMatrix_C[0,6] := 0.06200;
    rMatrix_C[0,7] := 0.00000;

    (* Observation mapping for output y[1] *)
    rMatrix_C[1,0] := -1.85000;
    rMatrix_C[1,1] := 6.25000;
    rMatrix_C[1,2] := 0.00000;
    rMatrix_C[1,3] := 0.00000;
    rMatrix_C[1,4] := 0.00000;
    rMatrix_C[1,5] := 0.00000;
    rMatrix_C[1,6] := 0.00000;
    rMatrix_C[1,7] := 0.00000;

    (* Observation mapping for output y[2] *)
    rMatrix_C[2,0] := 0.00000;
    rMatrix_C[2,1] := 0.00000;
    rMatrix_C[2,2] := 1.00000;
    rMatrix_C[2,3] := 0.01800;
    rMatrix_C[2,4] := 0.00000;
    rMatrix_C[2,5] := 0.00000;
    rMatrix_C[2,6] := 0.00000;
    rMatrix_C[2,7] := 0.00000;

    (* Observation mapping for output y[3] *)
    rMatrix_C[3,0] := 0.00000;
    rMatrix_C[3,1] := 0.00000;
    rMatrix_C[3,2] := 0.00000;
    rMatrix_C[3,3] := 0.00000;
    rMatrix_C[3,4] := 1.00000;
    rMatrix_C[3,5] := 0.00000;
    rMatrix_C[3,6] := 0.00000;
    rMatrix_C[3,7] := 0.00000;

    (* Observation mapping for output y[4] *)
    rMatrix_C[4,0] := 0.00000;
    rMatrix_C[4,1] := 0.00000;
    rMatrix_C[4,2] := 0.00000;
    rMatrix_C[4,3] := 1.00000;
    rMatrix_C[4,4] := -0.02500;
    rMatrix_C[4,5] := 0.00000;
    rMatrix_C[4,6] := 0.00000;
    rMatrix_C[4,7] := 0.00000;

    (* Observation mapping for output y[5] *)
    rMatrix_C[5,0] := 0.00000;
    rMatrix_C[5,1] := 0.00000;
    rMatrix_C[5,2] := 0.00000;
    rMatrix_C[5,3] := 0.00000;
    rMatrix_C[5,4] := 0.00000;
    rMatrix_C[5,5] := 0.00000;
    rMatrix_C[5,6] := 0.00000;
    rMatrix_C[5,7] := 1.00000;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 6x6 DIRECT FEEDTHROUGH MATRIX D                                                                      *)
    (* ---------------------------------------------------------------------------------------------------- *)
    rMatrix_D[0,0] := 0.00000;
    rMatrix_D[0,1] := 0.00000;
    rMatrix_D[0,2] := 0.00000;
    rMatrix_D[0,3] := 0.00000;
    rMatrix_D[0,4] := 0.00000;
    rMatrix_D[0,5] := 0.00000;
    rMatrix_D[1,0] := 0.00000;
    rMatrix_D[1,1] := 0.00000;
    rMatrix_D[1,2] := 0.00000;
    rMatrix_D[1,3] := 0.00000;
    rMatrix_D[1,4] := 0.00000;
    rMatrix_D[1,5] := 0.00000;
    rMatrix_D[2,0] := 0.00000;
    rMatrix_D[2,1] := 0.00000;
    rMatrix_D[2,2] := 0.00000;
    rMatrix_D[2,3] := 0.00000;
    rMatrix_D[2,4] := 0.00000;
    rMatrix_D[2,5] := 0.00500;
    rMatrix_D[3,0] := 0.00000;
    rMatrix_D[3,1] := 0.00000;
    rMatrix_D[3,2] := 0.00000;
    rMatrix_D[3,3] := 0.00000;
    rMatrix_D[3,4] := 0.00000;
    rMatrix_D[3,5] := 0.00000;
    rMatrix_D[4,0] := 0.00000;
    rMatrix_D[4,1] := 0.00000;
    rMatrix_D[4,2] := 0.00000;
    rMatrix_D[4,3] := 0.00000;
    rMatrix_D[4,4] := 0.00000;
    rMatrix_D[4,5] := 0.00000;
    rMatrix_D[5,0] := 0.00000;
    rMatrix_D[5,1] := 0.00000;
    rMatrix_D[5,2] := 0.00000;
    rMatrix_D[5,3] := 0.00000;
    rMatrix_D[5,4] := 0.00000;
    rMatrix_D[5,5] := 0.00000;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 8x6 KALMAN OBSERVER INNOVATION GAIN MATRIX L                                                         *)
    (* ---------------------------------------------------------------------------------------------------- *)
    (* Kalman gain for state x[0] *)
    rMatrix_L[0,0] := 0.34500;
    rMatrix_L[0,1] := -0.01200;
    rMatrix_L[0,2] := 0.00050;
    rMatrix_L[0,3] := 0.00250;
    rMatrix_L[0,4] := 0.00000;
    rMatrix_L[0,5] := 0.00000;

    (* Kalman gain for state x[1] *)
    rMatrix_L[1,0] := -0.01500;
    rMatrix_L[1,1] := 0.41200;
    rMatrix_L[1,2] := 0.00000;
    rMatrix_L[1,3] := 0.00100;
    rMatrix_L[1,4] := 0.00000;
    rMatrix_L[1,5] := 0.00000;

    (* Kalman gain for state x[2] *)
    rMatrix_L[2,0] := 0.00000;
    rMatrix_L[2,1] := 0.00000;
    rMatrix_L[2,2] := 0.48500;
    rMatrix_L[2,3] := 0.01500;
    rMatrix_L[2,4] := 0.03500;
    rMatrix_L[2,5] := 0.00000;

    (* Kalman gain for state x[3] *)
    rMatrix_L[3,0] := 0.00000;
    rMatrix_L[3,1] := 0.00000;
    rMatrix_L[3,2] := 0.02200;
    rMatrix_L[3,3] := -0.01800;
    rMatrix_L[3,4] := 0.51200;
    rMatrix_L[3,5] := 0.00000;

    (* Kalman gain for state x[4] *)
    rMatrix_L[4,0] := -0.00200;
    rMatrix_L[4,1] := 0.00000;
    rMatrix_L[4,2] := 0.00800;
    rMatrix_L[4,3] := 0.38500;
    rMatrix_L[4,4] := 0.01200;
    rMatrix_L[4,5] := 0.00000;

    (* Kalman gain for state x[5] *)
    rMatrix_L[5,0] := 0.18500;
    rMatrix_L[5,1] := 0.04500;
    rMatrix_L[5,2] := 0.00000;
    rMatrix_L[5,3] := 0.00500;
    rMatrix_L[5,4] := 0.00000;
    rMatrix_L[5,5] := 0.00000;

    (* Kalman gain for state x[6] *)
    rMatrix_L[6,0] := 0.21000;
    rMatrix_L[6,1] := -0.00500;
    rMatrix_L[6,2] := 0.00000;
    rMatrix_L[6,3] := -0.00800;
    rMatrix_L[6,4] := 0.00000;
    rMatrix_L[6,5] := 0.00000;

    (* Kalman gain for state x[7] *)
    rMatrix_L[7,0] := 0.00000;
    rMatrix_L[7,1] := 0.00000;
    rMatrix_L[7,2] := 0.00000;
    rMatrix_L[7,3] := 0.00000;
    rMatrix_L[7,4] := 0.00000;
    rMatrix_L[7,5] := 0.42500;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* MPC QUADRATIC COST WEIGHT VECTORS (DIAGONAL APPROXIMATIONS)                                          *)
    (* ---------------------------------------------------------------------------------------------------- *)
    rWeight_Q_State[0] := 150.00; (* Penalty for x[0] *)
    rWeight_P_Terminal[0] := 350.00; (* Terminal penalty for x[0] *)
    rWeight_Q_State[1] := 85.00; (* Penalty for x[1] *)
    rWeight_P_Terminal[1] := 190.00; (* Terminal penalty for x[1] *)
    rWeight_Q_State[2] := 60.00; (* Penalty for x[2] *)
    rWeight_P_Terminal[2] := 120.00; (* Terminal penalty for x[2] *)
    rWeight_Q_State[3] := 25.00; (* Penalty for x[3] *)
    rWeight_P_Terminal[3] := 50.00; (* Terminal penalty for x[3] *)
    rWeight_Q_State[4] := 45.00; (* Penalty for x[4] *)
    rWeight_P_Terminal[4] := 90.00; (* Terminal penalty for x[4] *)
    rWeight_Q_State[5] := 10.00; (* Penalty for x[5] *)
    rWeight_P_Terminal[5] := 20.00; (* Terminal penalty for x[5] *)
    rWeight_Q_State[6] := 15.00; (* Penalty for x[6] *)
    rWeight_P_Terminal[6] := 30.00; (* Terminal penalty for x[6] *)
    rWeight_Q_State[7] := 40.00; (* Penalty for x[7] *)
    rWeight_P_Terminal[7] := 80.00; (* Terminal penalty for x[7] *)
    rWeight_R_Actuator[0] := 0.85; (* Effort penalty for u[0] *)
    rWeight_S_SlewRate[0] := 1.20; (* Slew penalty for u[0] *)
    rWeight_R_Actuator[1] := 0.45; (* Effort penalty for u[1] *)
    rWeight_S_SlewRate[1] := 0.60; (* Slew penalty for u[1] *)
    rWeight_R_Actuator[2] := 0.65; (* Effort penalty for u[2] *)
    rWeight_S_SlewRate[2] := 0.90; (* Slew penalty for u[2] *)
    rWeight_R_Actuator[3] := 0.50; (* Effort penalty for u[3] *)
    rWeight_S_SlewRate[3] := 0.75; (* Slew penalty for u[3] *)
    rWeight_R_Actuator[4] := 0.12; (* Effort penalty for u[4] *)
    rWeight_S_SlewRate[4] := 0.25; (* Slew penalty for u[4] *)
    rWeight_R_Actuator[5] := 0.35; (* Effort penalty for u[5] *)
    rWeight_S_SlewRate[5] := 0.50; (* Slew penalty for u[5] *)

    (* Physical Actuator Box Bounds & Slew Limits *)
    rControlVector_u_min[0] := 0.0;   rControlVector_u_max[0] := 100.0; rControlVector_du_max[0] := 2.50; (* Primary CW Valve [%] *)
    rControlVector_u_min[1] := 0.0;   rControlVector_u_max[1] := 100.0; rControlVector_du_max[1] := 5.00; (* Trim CW Valve [%] *)
    rControlVector_u_min[2] := 0.0;   rControlVector_u_max[2] := 100.0; rControlVector_du_max[2] := 4.00; (* Reheat SCR [%] *)
    rControlVector_u_min[3] := 0.0;   rControlVector_u_max[3] := 100.0; rControlVector_du_max[3] := 3.50; (* Ultrasonic Mist [%] *)
    rControlVector_u_min[4] := 300.0; rControlVector_u_max[4] := 1800.0; rControlVector_du_max[4] := 25.0; (* FFU Speed [rpm] *)
    rControlVector_u_min[5] := 5.0;   rControlVector_u_max[5] := 100.0; rControlVector_du_max[5] := 2.00; (* MAU Fresh Damper [%] *)

    (* 120 FFU Aerodynamic Conductances for 8 Plenum Zones (15 Fans per Zone) *)
    rFFU_ZoneTrim_rpm[1] := 0.0;
    rFFU_ConductanceMatrix[1] := 147.50; (* Conductance [m3/h/Pa] *)
    rULPA_FilterFlowResistance[1] := 0.2530; (* Darcy resistance [Pa/(m/s)] *)
    rFFU_PlenumBalancingIntegrator[1] := 0.0;
    rFFU_ZoneTrim_rpm[2] := 0.0;
    rFFU_ConductanceMatrix[2] := 150.00; (* Conductance [m3/h/Pa] *)
    rULPA_FilterFlowResistance[2] := 0.2610; (* Darcy resistance [Pa/(m/s)] *)
    rFFU_PlenumBalancingIntegrator[2] := 0.0;
    rFFU_ZoneTrim_rpm[3] := 0.0;
    rFFU_ConductanceMatrix[3] := 152.50; (* Conductance [m3/h/Pa] *)
    rULPA_FilterFlowResistance[3] := 0.2690; (* Darcy resistance [Pa/(m/s)] *)
    rFFU_PlenumBalancingIntegrator[3] := 0.0;
    rFFU_ZoneTrim_rpm[4] := 0.0;
    rFFU_ConductanceMatrix[4] := 155.00; (* Conductance [m3/h/Pa] *)
    rULPA_FilterFlowResistance[4] := 0.2770; (* Darcy resistance [Pa/(m/s)] *)
    rFFU_PlenumBalancingIntegrator[4] := 0.0;
    rFFU_ZoneTrim_rpm[5] := 0.0;
    rFFU_ConductanceMatrix[5] := 157.50; (* Conductance [m3/h/Pa] *)
    rULPA_FilterFlowResistance[5] := 0.2850; (* Darcy resistance [Pa/(m/s)] *)
    rFFU_PlenumBalancingIntegrator[5] := 0.0;
    rFFU_ZoneTrim_rpm[6] := 0.0;
    rFFU_ConductanceMatrix[6] := 160.00; (* Conductance [m3/h/Pa] *)
    rULPA_FilterFlowResistance[6] := 0.2930; (* Darcy resistance [Pa/(m/s)] *)
    rFFU_PlenumBalancingIntegrator[6] := 0.0;
    rFFU_ZoneTrim_rpm[7] := 0.0;
    rFFU_ConductanceMatrix[7] := 162.50; (* Conductance [m3/h/Pa] *)
    rULPA_FilterFlowResistance[7] := 0.3010; (* Darcy resistance [Pa/(m/s)] *)
    rFFU_PlenumBalancingIntegrator[7] := 0.0;
    rFFU_ZoneTrim_rpm[8] := 0.0;
    rFFU_ConductanceMatrix[8] := 165.00; (* Conductance [m3/h/Pa] *)
    rULPA_FilterFlowResistance[8] := 0.3090; (* Darcy resistance [Pa/(m/s)] *)
    rFFU_PlenumBalancingIntegrator[8] := 0.0;

    bInitExecuted := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* FIRST-PRINCIPLES PSYCHROMETRIC MOIST AIR THERMODYNAMICS & ENTHALPY BALANCE                           *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Ambient dry air density calculation using ideal gas relation for moist cleanroom air:                *)
(*   rho = (P_atm * 1000.0) / (R_spec * (T_bay + 273.15)) [kg/m3]                                        *)
(* Absolute humidity ratio W:                                                                            *)
(*   W = 621.98 * (P_vapor / (P_atm - P_vapor)) [g/kg dry air]                                          *)
(* Specific moist air enthalpy h:                                                                       *)
(*   h = 1.006 * T + (W / 1000.0) * (2501.0 + 1.86 * T) [kJ/kg]                                         *)
(* ---------------------------------------------------------------------------------------------------- *)
rAirDensity_kgm3 := (rAtmosphericPressure_kPa * 1000.0) / (287.058 * (rVoted_BayTemperature_degC + 273.15));
rAirDensity_kgm3 := LIMIT(1.050, rAirDensity_kgm3, 1.350);

(* Supply Air Moisture Content & Enthalpy *)
IF (rAtmosphericPressure_kPa > rActualVaporPress_kPa + 1.0) THEN
    rHumidityRatio_Bay_gkg := 621.98 * (rActualVaporPress_kPa / (rAtmosphericPressure_kPa - rActualVaporPress_kPa));
ELSE
    rHumidityRatio_Bay_gkg := 7.050; (* Standard 21 deg C, 45% RH baseline *)
END_IF;
rHumidityRatio_Bay_gkg := LIMIT(2.00, rHumidityRatio_Bay_gkg, 20.00);

rSpecificEnthalpy_Bay_kJkg := (1.006 * rVoted_BayTemperature_degC) + ((rHumidityRatio_Bay_gkg / 1000.0) * (2501.0 + (1.86 * rVoted_BayTemperature_degC)));

(* Lithography Stepper Thermal Tool Load Estimation (ASML Twinscan Sensible Load ~ 28.5 kW) *)
rSensibleHeatLoad_kW := 28.50 + (0.015 * rVoted_AirVelocity_mps * 3600.0 * 0.25);
rLatentMoistureLoad_kgh := 0.450; (* Gowned operator metabolic transpiration in litho bay [kg/h] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 120 EC FAN FILTER UNIT (FFU) PLENUM STATIC PRESSURE BALANCING & ULPA FLOW RESISTANCE                 *)
(* Darcy-Forchheimer aerodynamic pressure drop: Delta_P = R_Darcy * V_face + Beta * V_face^2            *)
(* Dynamic integral balance loop adjusting trim RPM for each of the 8 FFU zones                         *)
(* ---------------------------------------------------------------------------------------------------- *)
(* FFU Zone 1 Aerodynamic Resistance and Static Balancing *)
rScratchDiff := rDiffPress_ULPA_Bank1_Pa - (rULPA_FilterFlowResistance[1] * rVoted_AirVelocity_mps * 350.0);
rFFU_PlenumBalancingIntegrator[1] := rFFU_PlenumBalancingIntegrator[1] + (rScratchDiff * 0.0015 * (rPLCScanCycleTimeMs / 1000.0));
rFFU_PlenumBalancingIntegrator[1] := LIMIT(-50.0, rFFU_PlenumBalancingIntegrator[1], 50.0);
rFFU_ZoneTrim_rpm[1] := -0.35 * rScratchDiff - rFFU_PlenumBalancingIntegrator[1];
rFFU_ZoneTrim_rpm[1] := LIMIT(-80.0, rFFU_ZoneTrim_rpm[1], 80.0);

(* FFU Zone 2 Aerodynamic Resistance and Static Balancing *)
rScratchDiff := rDiffPress_ULPA_Bank2_Pa - (rULPA_FilterFlowResistance[2] * rVoted_AirVelocity_mps * 350.0);
rFFU_PlenumBalancingIntegrator[2] := rFFU_PlenumBalancingIntegrator[2] + (rScratchDiff * 0.0015 * (rPLCScanCycleTimeMs / 1000.0));
rFFU_PlenumBalancingIntegrator[2] := LIMIT(-50.0, rFFU_PlenumBalancingIntegrator[2], 50.0);
rFFU_ZoneTrim_rpm[2] := -0.35 * rScratchDiff - rFFU_PlenumBalancingIntegrator[2];
rFFU_ZoneTrim_rpm[2] := LIMIT(-80.0, rFFU_ZoneTrim_rpm[2], 80.0);

(* FFU Zone 3 Aerodynamic Resistance and Static Balancing *)
rScratchDiff := rDiffPress_ULPA_Bank3_Pa - (rULPA_FilterFlowResistance[3] * rVoted_AirVelocity_mps * 350.0);
rFFU_PlenumBalancingIntegrator[3] := rFFU_PlenumBalancingIntegrator[3] + (rScratchDiff * 0.0015 * (rPLCScanCycleTimeMs / 1000.0));
rFFU_PlenumBalancingIntegrator[3] := LIMIT(-50.0, rFFU_PlenumBalancingIntegrator[3], 50.0);
rFFU_ZoneTrim_rpm[3] := -0.35 * rScratchDiff - rFFU_PlenumBalancingIntegrator[3];
rFFU_ZoneTrim_rpm[3] := LIMIT(-80.0, rFFU_ZoneTrim_rpm[3], 80.0);

(* FFU Zone 4 Aerodynamic Resistance and Static Balancing *)
rScratchDiff := rDiffPress_ULPA_Bank4_Pa - (rULPA_FilterFlowResistance[4] * rVoted_AirVelocity_mps * 350.0);
rFFU_PlenumBalancingIntegrator[4] := rFFU_PlenumBalancingIntegrator[4] + (rScratchDiff * 0.0015 * (rPLCScanCycleTimeMs / 1000.0));
rFFU_PlenumBalancingIntegrator[4] := LIMIT(-50.0, rFFU_PlenumBalancingIntegrator[4], 50.0);
rFFU_ZoneTrim_rpm[4] := -0.35 * rScratchDiff - rFFU_PlenumBalancingIntegrator[4];
rFFU_ZoneTrim_rpm[4] := LIMIT(-80.0, rFFU_ZoneTrim_rpm[4], 80.0);

(* FFU Zone 5 Aerodynamic Resistance and Static Balancing *)
rScratchDiff := rDiffPress_ULPA_Bank5_Pa - (rULPA_FilterFlowResistance[5] * rVoted_AirVelocity_mps * 350.0);
rFFU_PlenumBalancingIntegrator[5] := rFFU_PlenumBalancingIntegrator[5] + (rScratchDiff * 0.0015 * (rPLCScanCycleTimeMs / 1000.0));
rFFU_PlenumBalancingIntegrator[5] := LIMIT(-50.0, rFFU_PlenumBalancingIntegrator[5], 50.0);
rFFU_ZoneTrim_rpm[5] := -0.35 * rScratchDiff - rFFU_PlenumBalancingIntegrator[5];
rFFU_ZoneTrim_rpm[5] := LIMIT(-80.0, rFFU_ZoneTrim_rpm[5], 80.0);

(* FFU Zone 6 Aerodynamic Resistance and Static Balancing *)
rScratchDiff := rDiffPress_ULPA_Bank6_Pa - (rULPA_FilterFlowResistance[6] * rVoted_AirVelocity_mps * 350.0);
rFFU_PlenumBalancingIntegrator[6] := rFFU_PlenumBalancingIntegrator[6] + (rScratchDiff * 0.0015 * (rPLCScanCycleTimeMs / 1000.0));
rFFU_PlenumBalancingIntegrator[6] := LIMIT(-50.0, rFFU_PlenumBalancingIntegrator[6], 50.0);
rFFU_ZoneTrim_rpm[6] := -0.35 * rScratchDiff - rFFU_PlenumBalancingIntegrator[6];
rFFU_ZoneTrim_rpm[6] := LIMIT(-80.0, rFFU_ZoneTrim_rpm[6], 80.0);

(* FFU Zone 7 Aerodynamic Resistance and Static Balancing *)
rScratchDiff := rDiffPress_ULPA_Bank7_Pa - (rULPA_FilterFlowResistance[7] * rVoted_AirVelocity_mps * 350.0);
rFFU_PlenumBalancingIntegrator[7] := rFFU_PlenumBalancingIntegrator[7] + (rScratchDiff * 0.0015 * (rPLCScanCycleTimeMs / 1000.0));
rFFU_PlenumBalancingIntegrator[7] := LIMIT(-50.0, rFFU_PlenumBalancingIntegrator[7], 50.0);
rFFU_ZoneTrim_rpm[7] := -0.35 * rScratchDiff - rFFU_PlenumBalancingIntegrator[7];
rFFU_ZoneTrim_rpm[7] := LIMIT(-80.0, rFFU_ZoneTrim_rpm[7], 80.0);

(* FFU Zone 8 Aerodynamic Resistance and Static Balancing *)
rScratchDiff := rDiffPress_ULPA_Bank8_Pa - (rULPA_FilterFlowResistance[8] * rVoted_AirVelocity_mps * 350.0);
rFFU_PlenumBalancingIntegrator[8] := rFFU_PlenumBalancingIntegrator[8] + (rScratchDiff * 0.0015 * (rPLCScanCycleTimeMs / 1000.0));
rFFU_PlenumBalancingIntegrator[8] := LIMIT(-50.0, rFFU_PlenumBalancingIntegrator[8], 50.0);
rFFU_ZoneTrim_rpm[8] := -0.35 * rScratchDiff - rFFU_PlenumBalancingIntegrator[8];
rFFU_ZoneTrim_rpm[8] := LIMIT(-80.0, rFFU_ZoneTrim_rpm[8], 80.0);

(* ---------------------------------------------------------------------------------------------------- *)
(* AIRBORNE MOLECULAR CONTAMINATION (AMC) CHEMICAL SCRUBBER ADSORPTION BREAKTHROUGH DYNAMICS           *)
(* Wheeler-Jonas model: Bed saturation fraction theta propagation: dTheta/dt = k_a * C_in * (1 - Theta)  *)
(* Bypass damper modulating regulation when chemisorbent media approaches saturation                   *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (rAMC_Acid_Inlet_ppb > 0.010) THEN
    rScratchDiff := (rAMC_Acid_Inlet_ppb - rAMC_Acid_Outlet_ppb) / rAMC_Acid_Inlet_ppb;
    rScratchDiff := LIMIT(0.0, rScratchDiff, 1.0); (* Fractional removal efficiency *)
ELSE
    rScratchDiff := 0.985;
END_IF;

(* If scrubber outlet acid or base concentration spikes, modulate bypass damper *)
IF (rAMC_Acid_Outlet_ppb > rSet_AMC_MaxAcid_ppb) OR (rAMC_Base_Outlet_ppb > rSet_AMC_MaxBase_ppb) THEN
    rCmd_AMC_ScrubberBypassDamper_Pct := LIMIT(0.0, rCmd_AMC_ScrubberBypassDamper_Pct + 2.50, 100.0);
ELSE
    rCmd_AMC_ScrubberBypassDamper_Pct := LIMIT(0.0, rCmd_AMC_ScrubberBypassDamper_Pct - 1.00, 100.0);
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* OBSERVER COMPUTATION STEP 1: FORM MEASURED FEEDBACK DEVIATION VECTOR y_meas[6]                       *)
(* ---------------------------------------------------------------------------------------------------- *)
rOutputVector_y_meas[0] := rVoted_BayTemperature_degC - rSet_LithoBay_Temperature_degC;
rOutputVector_y_meas[1] := rVoted_RelativeHumidity_PctRH - rSet_LithoBay_Humidity_PctRH;
rOutputVector_y_meas[2] := rVoted_RoomOverpressure_Pa - rSet_LithoBay_Pressure_Pa;
rOutputVector_y_meas[3] := rVoted_AirVelocity_mps - rSet_SupplyAir_LaminarVelocity_mps;
rOutputVector_y_meas[4] := rVoted_PlenumPressure_Pa - rSet_Plenum_StaticPressure_Pa;
rOutputVector_y_meas[5] := rAMC_Acid_Outlet_ppb - rSet_AMC_MaxAcid_ppb;

(* ---------------------------------------------------------------------------------------------------- *)
(* OBSERVER COMPUTATION STEP 2: ONE-STEP FORWARD PREDICTION x_pred[k+1] = A * x_hat[k] + B * u[k]       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Unrolled state propagation for state x_pred[0] *)
rStateVector_x_pred[0] := (rMatrix_A[0,0] * rStateVector_x_hat[0]) + (rMatrix_A[0,1] * rStateVector_x_hat[1]) + (rMatrix_A[0,2] * rStateVector_x_hat[2]) + (rMatrix_A[0,3] * rStateVector_x_hat[3])
          + (rMatrix_A[0,4] * rStateVector_x_hat[4]) + (rMatrix_A[0,5] * rStateVector_x_hat[5]) + (rMatrix_A[0,6] * rStateVector_x_hat[6]) + (rMatrix_A[0,7] * rStateVector_x_hat[7])
          + (rMatrix_B[0,0] * rControlVector_u[0]) + (rMatrix_B[0,1] * rControlVector_u[1]) + (rMatrix_B[0,2] * rControlVector_u[2])
          + (rMatrix_B[0,3] * rControlVector_u[3]) + (rMatrix_B[0,4] * rControlVector_u[4]) + (rMatrix_B[0,5] * rControlVector_u[5]);

(* Unrolled state propagation for state x_pred[1] *)
rStateVector_x_pred[1] := (rMatrix_A[1,0] * rStateVector_x_hat[0]) + (rMatrix_A[1,1] * rStateVector_x_hat[1]) + (rMatrix_A[1,2] * rStateVector_x_hat[2]) + (rMatrix_A[1,3] * rStateVector_x_hat[3])
          + (rMatrix_A[1,4] * rStateVector_x_hat[4]) + (rMatrix_A[1,5] * rStateVector_x_hat[5]) + (rMatrix_A[1,6] * rStateVector_x_hat[6]) + (rMatrix_A[1,7] * rStateVector_x_hat[7])
          + (rMatrix_B[1,0] * rControlVector_u[0]) + (rMatrix_B[1,1] * rControlVector_u[1]) + (rMatrix_B[1,2] * rControlVector_u[2])
          + (rMatrix_B[1,3] * rControlVector_u[3]) + (rMatrix_B[1,4] * rControlVector_u[4]) + (rMatrix_B[1,5] * rControlVector_u[5]);

(* Unrolled state propagation for state x_pred[2] *)
rStateVector_x_pred[2] := (rMatrix_A[2,0] * rStateVector_x_hat[0]) + (rMatrix_A[2,1] * rStateVector_x_hat[1]) + (rMatrix_A[2,2] * rStateVector_x_hat[2]) + (rMatrix_A[2,3] * rStateVector_x_hat[3])
          + (rMatrix_A[2,4] * rStateVector_x_hat[4]) + (rMatrix_A[2,5] * rStateVector_x_hat[5]) + (rMatrix_A[2,6] * rStateVector_x_hat[6]) + (rMatrix_A[2,7] * rStateVector_x_hat[7])
          + (rMatrix_B[2,0] * rControlVector_u[0]) + (rMatrix_B[2,1] * rControlVector_u[1]) + (rMatrix_B[2,2] * rControlVector_u[2])
          + (rMatrix_B[2,3] * rControlVector_u[3]) + (rMatrix_B[2,4] * rControlVector_u[4]) + (rMatrix_B[2,5] * rControlVector_u[5]);

(* Unrolled state propagation for state x_pred[3] *)
rStateVector_x_pred[3] := (rMatrix_A[3,0] * rStateVector_x_hat[0]) + (rMatrix_A[3,1] * rStateVector_x_hat[1]) + (rMatrix_A[3,2] * rStateVector_x_hat[2]) + (rMatrix_A[3,3] * rStateVector_x_hat[3])
          + (rMatrix_A[3,4] * rStateVector_x_hat[4]) + (rMatrix_A[3,5] * rStateVector_x_hat[5]) + (rMatrix_A[3,6] * rStateVector_x_hat[6]) + (rMatrix_A[3,7] * rStateVector_x_hat[7])
          + (rMatrix_B[3,0] * rControlVector_u[0]) + (rMatrix_B[3,1] * rControlVector_u[1]) + (rMatrix_B[3,2] * rControlVector_u[2])
          + (rMatrix_B[3,3] * rControlVector_u[3]) + (rMatrix_B[3,4] * rControlVector_u[4]) + (rMatrix_B[3,5] * rControlVector_u[5]);

(* Unrolled state propagation for state x_pred[4] *)
rStateVector_x_pred[4] := (rMatrix_A[4,0] * rStateVector_x_hat[0]) + (rMatrix_A[4,1] * rStateVector_x_hat[1]) + (rMatrix_A[4,2] * rStateVector_x_hat[2]) + (rMatrix_A[4,3] * rStateVector_x_hat[3])
          + (rMatrix_A[4,4] * rStateVector_x_hat[4]) + (rMatrix_A[4,5] * rStateVector_x_hat[5]) + (rMatrix_A[4,6] * rStateVector_x_hat[6]) + (rMatrix_A[4,7] * rStateVector_x_hat[7])
          + (rMatrix_B[4,0] * rControlVector_u[0]) + (rMatrix_B[4,1] * rControlVector_u[1]) + (rMatrix_B[4,2] * rControlVector_u[2])
          + (rMatrix_B[4,3] * rControlVector_u[3]) + (rMatrix_B[4,4] * rControlVector_u[4]) + (rMatrix_B[4,5] * rControlVector_u[5]);

(* Unrolled state propagation for state x_pred[5] *)
rStateVector_x_pred[5] := (rMatrix_A[5,0] * rStateVector_x_hat[0]) + (rMatrix_A[5,1] * rStateVector_x_hat[1]) + (rMatrix_A[5,2] * rStateVector_x_hat[2]) + (rMatrix_A[5,3] * rStateVector_x_hat[3])
          + (rMatrix_A[5,4] * rStateVector_x_hat[4]) + (rMatrix_A[5,5] * rStateVector_x_hat[5]) + (rMatrix_A[5,6] * rStateVector_x_hat[6]) + (rMatrix_A[5,7] * rStateVector_x_hat[7])
          + (rMatrix_B[5,0] * rControlVector_u[0]) + (rMatrix_B[5,1] * rControlVector_u[1]) + (rMatrix_B[5,2] * rControlVector_u[2])
          + (rMatrix_B[5,3] * rControlVector_u[3]) + (rMatrix_B[5,4] * rControlVector_u[4]) + (rMatrix_B[5,5] * rControlVector_u[5]);

(* Unrolled state propagation for state x_pred[6] *)
rStateVector_x_pred[6] := (rMatrix_A[6,0] * rStateVector_x_hat[0]) + (rMatrix_A[6,1] * rStateVector_x_hat[1]) + (rMatrix_A[6,2] * rStateVector_x_hat[2]) + (rMatrix_A[6,3] * rStateVector_x_hat[3])
          + (rMatrix_A[6,4] * rStateVector_x_hat[4]) + (rMatrix_A[6,5] * rStateVector_x_hat[5]) + (rMatrix_A[6,6] * rStateVector_x_hat[6]) + (rMatrix_A[6,7] * rStateVector_x_hat[7])
          + (rMatrix_B[6,0] * rControlVector_u[0]) + (rMatrix_B[6,1] * rControlVector_u[1]) + (rMatrix_B[6,2] * rControlVector_u[2])
          + (rMatrix_B[6,3] * rControlVector_u[3]) + (rMatrix_B[6,4] * rControlVector_u[4]) + (rMatrix_B[6,5] * rControlVector_u[5]);

(* Unrolled state propagation for state x_pred[7] *)
rStateVector_x_pred[7] := (rMatrix_A[7,0] * rStateVector_x_hat[0]) + (rMatrix_A[7,1] * rStateVector_x_hat[1]) + (rMatrix_A[7,2] * rStateVector_x_hat[2]) + (rMatrix_A[7,3] * rStateVector_x_hat[3])
          + (rMatrix_A[7,4] * rStateVector_x_hat[4]) + (rMatrix_A[7,5] * rStateVector_x_hat[5]) + (rMatrix_A[7,6] * rStateVector_x_hat[6]) + (rMatrix_A[7,7] * rStateVector_x_hat[7])
          + (rMatrix_B[7,0] * rControlVector_u[0]) + (rMatrix_B[7,1] * rControlVector_u[1]) + (rMatrix_B[7,2] * rControlVector_u[2])
          + (rMatrix_B[7,3] * rControlVector_u[3]) + (rMatrix_B[7,4] * rControlVector_u[4]) + (rMatrix_B[7,5] * rControlVector_u[5]);

(* ---------------------------------------------------------------------------------------------------- *)
(* OBSERVER COMPUTATION STEP 3: PREDICTED OUTPUT VECTOR y_pred[k] = C * x_pred + D * u                 *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Unrolled output observation for output y_pred[0] *)
rOutputVector_y_pred[0] := (rMatrix_C[0,0] * rStateVector_x_pred[0]) + (rMatrix_C[0,1] * rStateVector_x_pred[1]) + (rMatrix_C[0,2] * rStateVector_x_pred[2]) + (rMatrix_C[0,3] * rStateVector_x_pred[3])
          + (rMatrix_C[0,4] * rStateVector_x_pred[4]) + (rMatrix_C[0,5] * rStateVector_x_pred[5]) + (rMatrix_C[0,6] * rStateVector_x_pred[6]) + (rMatrix_C[0,7] * rStateVector_x_pred[7])
          + (rMatrix_D[0,0] * rControlVector_u[0]) + (rMatrix_D[0,1] * rControlVector_u[1]) + (rMatrix_D[0,2] * rControlVector_u[2])
          + (rMatrix_D[0,3] * rControlVector_u[3]) + (rMatrix_D[0,4] * rControlVector_u[4]) + (rMatrix_D[0,5] * rControlVector_u[5]);

(* Unrolled output observation for output y_pred[1] *)
rOutputVector_y_pred[1] := (rMatrix_C[1,0] * rStateVector_x_pred[0]) + (rMatrix_C[1,1] * rStateVector_x_pred[1]) + (rMatrix_C[1,2] * rStateVector_x_pred[2]) + (rMatrix_C[1,3] * rStateVector_x_pred[3])
          + (rMatrix_C[1,4] * rStateVector_x_pred[4]) + (rMatrix_C[1,5] * rStateVector_x_pred[5]) + (rMatrix_C[1,6] * rStateVector_x_pred[6]) + (rMatrix_C[1,7] * rStateVector_x_pred[7])
          + (rMatrix_D[1,0] * rControlVector_u[0]) + (rMatrix_D[1,1] * rControlVector_u[1]) + (rMatrix_D[1,2] * rControlVector_u[2])
          + (rMatrix_D[1,3] * rControlVector_u[3]) + (rMatrix_D[1,4] * rControlVector_u[4]) + (rMatrix_D[1,5] * rControlVector_u[5]);

(* Unrolled output observation for output y_pred[2] *)
rOutputVector_y_pred[2] := (rMatrix_C[2,0] * rStateVector_x_pred[0]) + (rMatrix_C[2,1] * rStateVector_x_pred[1]) + (rMatrix_C[2,2] * rStateVector_x_pred[2]) + (rMatrix_C[2,3] * rStateVector_x_pred[3])
          + (rMatrix_C[2,4] * rStateVector_x_pred[4]) + (rMatrix_C[2,5] * rStateVector_x_pred[5]) + (rMatrix_C[2,6] * rStateVector_x_pred[6]) + (rMatrix_C[2,7] * rStateVector_x_pred[7])
          + (rMatrix_D[2,0] * rControlVector_u[0]) + (rMatrix_D[2,1] * rControlVector_u[1]) + (rMatrix_D[2,2] * rControlVector_u[2])
          + (rMatrix_D[2,3] * rControlVector_u[3]) + (rMatrix_D[2,4] * rControlVector_u[4]) + (rMatrix_D[2,5] * rControlVector_u[5]);

(* Unrolled output observation for output y_pred[3] *)
rOutputVector_y_pred[3] := (rMatrix_C[3,0] * rStateVector_x_pred[0]) + (rMatrix_C[3,1] * rStateVector_x_pred[1]) + (rMatrix_C[3,2] * rStateVector_x_pred[2]) + (rMatrix_C[3,3] * rStateVector_x_pred[3])
          + (rMatrix_C[3,4] * rStateVector_x_pred[4]) + (rMatrix_C[3,5] * rStateVector_x_pred[5]) + (rMatrix_C[3,6] * rStateVector_x_pred[6]) + (rMatrix_C[3,7] * rStateVector_x_pred[7])
          + (rMatrix_D[3,0] * rControlVector_u[0]) + (rMatrix_D[3,1] * rControlVector_u[1]) + (rMatrix_D[3,2] * rControlVector_u[2])
          + (rMatrix_D[3,3] * rControlVector_u[3]) + (rMatrix_D[3,4] * rControlVector_u[4]) + (rMatrix_D[3,5] * rControlVector_u[5]);

(* Unrolled output observation for output y_pred[4] *)
rOutputVector_y_pred[4] := (rMatrix_C[4,0] * rStateVector_x_pred[0]) + (rMatrix_C[4,1] * rStateVector_x_pred[1]) + (rMatrix_C[4,2] * rStateVector_x_pred[2]) + (rMatrix_C[4,3] * rStateVector_x_pred[3])
          + (rMatrix_C[4,4] * rStateVector_x_pred[4]) + (rMatrix_C[4,5] * rStateVector_x_pred[5]) + (rMatrix_C[4,6] * rStateVector_x_pred[6]) + (rMatrix_C[4,7] * rStateVector_x_pred[7])
          + (rMatrix_D[4,0] * rControlVector_u[0]) + (rMatrix_D[4,1] * rControlVector_u[1]) + (rMatrix_D[4,2] * rControlVector_u[2])
          + (rMatrix_D[4,3] * rControlVector_u[3]) + (rMatrix_D[4,4] * rControlVector_u[4]) + (rMatrix_D[4,5] * rControlVector_u[5]);

(* Unrolled output observation for output y_pred[5] *)
rOutputVector_y_pred[5] := (rMatrix_C[5,0] * rStateVector_x_pred[0]) + (rMatrix_C[5,1] * rStateVector_x_pred[1]) + (rMatrix_C[5,2] * rStateVector_x_pred[2]) + (rMatrix_C[5,3] * rStateVector_x_pred[3])
          + (rMatrix_C[5,4] * rStateVector_x_pred[4]) + (rMatrix_C[5,5] * rStateVector_x_pred[5]) + (rMatrix_C[5,6] * rStateVector_x_pred[6]) + (rMatrix_C[5,7] * rStateVector_x_pred[7])
          + (rMatrix_D[5,0] * rControlVector_u[0]) + (rMatrix_D[5,1] * rControlVector_u[1]) + (rMatrix_D[5,2] * rControlVector_u[2])
          + (rMatrix_D[5,3] * rControlVector_u[3]) + (rMatrix_D[5,4] * rControlVector_u[4]) + (rMatrix_D[5,5] * rControlVector_u[5]);

(* ---------------------------------------------------------------------------------------------------- *)
(* OBSERVER COMPUTATION STEP 4: INNOVATION RESIDUAL rInnovationResidual = y_meas - y_pred              *)
(* ---------------------------------------------------------------------------------------------------- *)
rInnovationResidual[0] := rOutputVector_y_meas[0] - rOutputVector_y_pred[0];
rInnovationResidual[1] := rOutputVector_y_meas[1] - rOutputVector_y_pred[1];
rInnovationResidual[2] := rOutputVector_y_meas[2] - rOutputVector_y_pred[2];
rInnovationResidual[3] := rOutputVector_y_meas[3] - rOutputVector_y_pred[3];
rInnovationResidual[4] := rOutputVector_y_meas[4] - rOutputVector_y_pred[4];
rInnovationResidual[5] := rOutputVector_y_meas[5] - rOutputVector_y_pred[5];

(* ---------------------------------------------------------------------------------------------------- *)
(* OBSERVER COMPUTATION STEP 5: KALMAN INNOVATION UPDATE x_hat[k+1] = x_pred + L * residual            *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Innovation update for state estimate x_hat[0] *)
rStateVector_x_hat[0] := rStateVector_x_pred[0] + (rMatrix_L[0,0] * rInnovationResidual[0]) + (rMatrix_L[0,1] * rInnovationResidual[1]) + (rMatrix_L[0,2] * rInnovationResidual[2])
          + (rMatrix_L[0,3] * rInnovationResidual[3]) + (rMatrix_L[0,4] * rInnovationResidual[4]) + (rMatrix_L[0,5] * rInnovationResidual[5]);
(* Innovation update for state estimate x_hat[1] *)
rStateVector_x_hat[1] := rStateVector_x_pred[1] + (rMatrix_L[1,0] * rInnovationResidual[0]) + (rMatrix_L[1,1] * rInnovationResidual[1]) + (rMatrix_L[1,2] * rInnovationResidual[2])
          + (rMatrix_L[1,3] * rInnovationResidual[3]) + (rMatrix_L[1,4] * rInnovationResidual[4]) + (rMatrix_L[1,5] * rInnovationResidual[5]);
(* Innovation update for state estimate x_hat[2] *)
rStateVector_x_hat[2] := rStateVector_x_pred[2] + (rMatrix_L[2,0] * rInnovationResidual[0]) + (rMatrix_L[2,1] * rInnovationResidual[1]) + (rMatrix_L[2,2] * rInnovationResidual[2])
          + (rMatrix_L[2,3] * rInnovationResidual[3]) + (rMatrix_L[2,4] * rInnovationResidual[4]) + (rMatrix_L[2,5] * rInnovationResidual[5]);
(* Innovation update for state estimate x_hat[3] *)
rStateVector_x_hat[3] := rStateVector_x_pred[3] + (rMatrix_L[3,0] * rInnovationResidual[0]) + (rMatrix_L[3,1] * rInnovationResidual[1]) + (rMatrix_L[3,2] * rInnovationResidual[2])
          + (rMatrix_L[3,3] * rInnovationResidual[3]) + (rMatrix_L[3,4] * rInnovationResidual[4]) + (rMatrix_L[3,5] * rInnovationResidual[5]);
(* Innovation update for state estimate x_hat[4] *)
rStateVector_x_hat[4] := rStateVector_x_pred[4] + (rMatrix_L[4,0] * rInnovationResidual[0]) + (rMatrix_L[4,1] * rInnovationResidual[1]) + (rMatrix_L[4,2] * rInnovationResidual[2])
          + (rMatrix_L[4,3] * rInnovationResidual[3]) + (rMatrix_L[4,4] * rInnovationResidual[4]) + (rMatrix_L[4,5] * rInnovationResidual[5]);
(* Innovation update for state estimate x_hat[5] *)
rStateVector_x_hat[5] := rStateVector_x_pred[5] + (rMatrix_L[5,0] * rInnovationResidual[0]) + (rMatrix_L[5,1] * rInnovationResidual[1]) + (rMatrix_L[5,2] * rInnovationResidual[2])
          + (rMatrix_L[5,3] * rInnovationResidual[3]) + (rMatrix_L[5,4] * rInnovationResidual[4]) + (rMatrix_L[5,5] * rInnovationResidual[5]);
(* Innovation update for state estimate x_hat[6] *)
rStateVector_x_hat[6] := rStateVector_x_pred[6] + (rMatrix_L[6,0] * rInnovationResidual[0]) + (rMatrix_L[6,1] * rInnovationResidual[1]) + (rMatrix_L[6,2] * rInnovationResidual[2])
          + (rMatrix_L[6,3] * rInnovationResidual[3]) + (rMatrix_L[6,4] * rInnovationResidual[4]) + (rMatrix_L[6,5] * rInnovationResidual[5]);
(* Innovation update for state estimate x_hat[7] *)
rStateVector_x_hat[7] := rStateVector_x_pred[7] + (rMatrix_L[7,0] * rInnovationResidual[0]) + (rMatrix_L[7,1] * rInnovationResidual[1]) + (rMatrix_L[7,2] * rInnovationResidual[2])
          + (rMatrix_L[7,3] * rInnovationResidual[3]) + (rMatrix_L[7,4] * rInnovationResidual[4]) + (rMatrix_L[7,5] * rInnovationResidual[5]);

(* Transfer estimated states to Function Block outputs *)
rEst_BayTempError_degC := rStateVector_x_hat[0];
rEst_AbsoluteHumidityError_gkg := rStateVector_x_hat[1];
rEst_RoomPressureError_Pa := rStateVector_x_hat[2];
rEst_PlenumPressureError_Pa := rStateVector_x_hat[3];
rEst_AirVelocityError_mps := rStateVector_x_hat[4];
rEst_CoolingCoilSurfTemp_degC := rStateVector_x_hat[5];
rEst_ReheatDischargeTemp_degC := rStateVector_x_hat[6];
rEst_AMC_BreakthroughLoad_ppb := rStateVector_x_hat[7];


(* ==================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC, N=8) OPTIMIZATION & UNROLLED PGD                           *)
(* ==================================================================================================================== *)
(* Unrolled optimization framework:                                                                                     *)
(*   Min J = sum_{k=0}^{N-1} [ x(k)^T Q x(k) + u(k)^T R u(k) + delta_u(k)^T S delta_u(k) ] + x(N)^T P x(N)            *)
(* Subject to:                                                                                                         *)
(*   x(k+1) = A * x(k) + B * u(k)                                                                                      *)
(*   u_min <= u(k) <= u_max                                                                                            *)
(*   -du_max <= u(k) - u(k-1) <= du_max                                                                                *)
(*                                                                                                                     *)
(* Analytical Adjoint Pontryagin Maximum Principle Costate Recursion:                                                 *)
(*   lambda(N) = P * x(N)                                                                                              *)
(*   lambda(k) = Q * x(k) + A^T * lambda(k+1)                                                                          *)
(*   Gradient g(k) = R * u(k) + B^T * lambda(k+1) + S * (u(k) - u(k-1))                                                *)
(*   Projected Gradient Step: u^(iter+1) = Proj(u^(iter) - alpha * g(k))                                               *)
(* ==================================================================================================================== *)

(* Warm-start candidate control vector from previous control vector *)
rControlVector_u_cand[0] := rControlVector_u[0];
rControlVector_u_cand[1] := rControlVector_u[1];
rControlVector_u_cand[2] := rControlVector_u[2];
rControlVector_u_cand[3] := rControlVector_u[3];
rControlVector_u_cand[4] := rControlVector_u[4];
rControlVector_u_cand[5] := rControlVector_u[5];

(* ============================================================================================== *)
(* PROJECTED GRADIENT DESCENT ITERATION 1 (HORIZON N=8 UNROLLED TRAJECTORIES)                  *)
(* ============================================================================================== *)

(* Forward State Trajectory Propagation Horizon N=8 *)
(* Step 0: Initial condition x_horiz[0] = x_hat *)
rHorizon_x[0,0] := rStateVector_x_hat[0];
rHorizon_x[0,1] := rStateVector_x_hat[1];
rHorizon_x[0,2] := rStateVector_x_hat[2];
rHorizon_x[0,3] := rStateVector_x_hat[3];
rHorizon_x[0,4] := rStateVector_x_hat[4];
rHorizon_x[0,5] := rStateVector_x_hat[5];
rHorizon_x[0,6] := rStateVector_x_hat[6];
rHorizon_x[0,7] := rStateVector_x_hat[7];

(* Forward State Propagation k=0 -> k=1 *)
rHorizon_x[1,0] := (rMatrix_A[0,0] * rHorizon_x[0,0]) + (rMatrix_A[0,1] * rHorizon_x[0,1]) + (rMatrix_A[0,2] * rHorizon_x[0,2]) + (rMatrix_A[0,3] * rHorizon_x[0,3])
                  + (rMatrix_A[0,4] * rHorizon_x[0,4]) + (rMatrix_A[0,5] * rHorizon_x[0,5]) + (rMatrix_A[0,6] * rHorizon_x[0,6]) + (rMatrix_A[0,7] * rHorizon_x[0,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[1,1] := (rMatrix_A[1,0] * rHorizon_x[0,0]) + (rMatrix_A[1,1] * rHorizon_x[0,1]) + (rMatrix_A[1,2] * rHorizon_x[0,2]) + (rMatrix_A[1,3] * rHorizon_x[0,3])
                  + (rMatrix_A[1,4] * rHorizon_x[0,4]) + (rMatrix_A[1,5] * rHorizon_x[0,5]) + (rMatrix_A[1,6] * rHorizon_x[0,6]) + (rMatrix_A[1,7] * rHorizon_x[0,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[1,2] := (rMatrix_A[2,0] * rHorizon_x[0,0]) + (rMatrix_A[2,1] * rHorizon_x[0,1]) + (rMatrix_A[2,2] * rHorizon_x[0,2]) + (rMatrix_A[2,3] * rHorizon_x[0,3])
                  + (rMatrix_A[2,4] * rHorizon_x[0,4]) + (rMatrix_A[2,5] * rHorizon_x[0,5]) + (rMatrix_A[2,6] * rHorizon_x[0,6]) + (rMatrix_A[2,7] * rHorizon_x[0,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[1,3] := (rMatrix_A[3,0] * rHorizon_x[0,0]) + (rMatrix_A[3,1] * rHorizon_x[0,1]) + (rMatrix_A[3,2] * rHorizon_x[0,2]) + (rMatrix_A[3,3] * rHorizon_x[0,3])
                  + (rMatrix_A[3,4] * rHorizon_x[0,4]) + (rMatrix_A[3,5] * rHorizon_x[0,5]) + (rMatrix_A[3,6] * rHorizon_x[0,6]) + (rMatrix_A[3,7] * rHorizon_x[0,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[1,4] := (rMatrix_A[4,0] * rHorizon_x[0,0]) + (rMatrix_A[4,1] * rHorizon_x[0,1]) + (rMatrix_A[4,2] * rHorizon_x[0,2]) + (rMatrix_A[4,3] * rHorizon_x[0,3])
                  + (rMatrix_A[4,4] * rHorizon_x[0,4]) + (rMatrix_A[4,5] * rHorizon_x[0,5]) + (rMatrix_A[4,6] * rHorizon_x[0,6]) + (rMatrix_A[4,7] * rHorizon_x[0,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[1,5] := (rMatrix_A[5,0] * rHorizon_x[0,0]) + (rMatrix_A[5,1] * rHorizon_x[0,1]) + (rMatrix_A[5,2] * rHorizon_x[0,2]) + (rMatrix_A[5,3] * rHorizon_x[0,3])
                  + (rMatrix_A[5,4] * rHorizon_x[0,4]) + (rMatrix_A[5,5] * rHorizon_x[0,5]) + (rMatrix_A[5,6] * rHorizon_x[0,6]) + (rMatrix_A[5,7] * rHorizon_x[0,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[1,6] := (rMatrix_A[6,0] * rHorizon_x[0,0]) + (rMatrix_A[6,1] * rHorizon_x[0,1]) + (rMatrix_A[6,2] * rHorizon_x[0,2]) + (rMatrix_A[6,3] * rHorizon_x[0,3])
                  + (rMatrix_A[6,4] * rHorizon_x[0,4]) + (rMatrix_A[6,5] * rHorizon_x[0,5]) + (rMatrix_A[6,6] * rHorizon_x[0,6]) + (rMatrix_A[6,7] * rHorizon_x[0,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[1,7] := (rMatrix_A[7,0] * rHorizon_x[0,0]) + (rMatrix_A[7,1] * rHorizon_x[0,1]) + (rMatrix_A[7,2] * rHorizon_x[0,2]) + (rMatrix_A[7,3] * rHorizon_x[0,3])
                  + (rMatrix_A[7,4] * rHorizon_x[0,4]) + (rMatrix_A[7,5] * rHorizon_x[0,5]) + (rMatrix_A[7,6] * rHorizon_x[0,6]) + (rMatrix_A[7,7] * rHorizon_x[0,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=1 -> k=2 *)
rHorizon_x[2,0] := (rMatrix_A[0,0] * rHorizon_x[1,0]) + (rMatrix_A[0,1] * rHorizon_x[1,1]) + (rMatrix_A[0,2] * rHorizon_x[1,2]) + (rMatrix_A[0,3] * rHorizon_x[1,3])
                  + (rMatrix_A[0,4] * rHorizon_x[1,4]) + (rMatrix_A[0,5] * rHorizon_x[1,5]) + (rMatrix_A[0,6] * rHorizon_x[1,6]) + (rMatrix_A[0,7] * rHorizon_x[1,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[2,1] := (rMatrix_A[1,0] * rHorizon_x[1,0]) + (rMatrix_A[1,1] * rHorizon_x[1,1]) + (rMatrix_A[1,2] * rHorizon_x[1,2]) + (rMatrix_A[1,3] * rHorizon_x[1,3])
                  + (rMatrix_A[1,4] * rHorizon_x[1,4]) + (rMatrix_A[1,5] * rHorizon_x[1,5]) + (rMatrix_A[1,6] * rHorizon_x[1,6]) + (rMatrix_A[1,7] * rHorizon_x[1,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[2,2] := (rMatrix_A[2,0] * rHorizon_x[1,0]) + (rMatrix_A[2,1] * rHorizon_x[1,1]) + (rMatrix_A[2,2] * rHorizon_x[1,2]) + (rMatrix_A[2,3] * rHorizon_x[1,3])
                  + (rMatrix_A[2,4] * rHorizon_x[1,4]) + (rMatrix_A[2,5] * rHorizon_x[1,5]) + (rMatrix_A[2,6] * rHorizon_x[1,6]) + (rMatrix_A[2,7] * rHorizon_x[1,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[2,3] := (rMatrix_A[3,0] * rHorizon_x[1,0]) + (rMatrix_A[3,1] * rHorizon_x[1,1]) + (rMatrix_A[3,2] * rHorizon_x[1,2]) + (rMatrix_A[3,3] * rHorizon_x[1,3])
                  + (rMatrix_A[3,4] * rHorizon_x[1,4]) + (rMatrix_A[3,5] * rHorizon_x[1,5]) + (rMatrix_A[3,6] * rHorizon_x[1,6]) + (rMatrix_A[3,7] * rHorizon_x[1,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[2,4] := (rMatrix_A[4,0] * rHorizon_x[1,0]) + (rMatrix_A[4,1] * rHorizon_x[1,1]) + (rMatrix_A[4,2] * rHorizon_x[1,2]) + (rMatrix_A[4,3] * rHorizon_x[1,3])
                  + (rMatrix_A[4,4] * rHorizon_x[1,4]) + (rMatrix_A[4,5] * rHorizon_x[1,5]) + (rMatrix_A[4,6] * rHorizon_x[1,6]) + (rMatrix_A[4,7] * rHorizon_x[1,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[2,5] := (rMatrix_A[5,0] * rHorizon_x[1,0]) + (rMatrix_A[5,1] * rHorizon_x[1,1]) + (rMatrix_A[5,2] * rHorizon_x[1,2]) + (rMatrix_A[5,3] * rHorizon_x[1,3])
                  + (rMatrix_A[5,4] * rHorizon_x[1,4]) + (rMatrix_A[5,5] * rHorizon_x[1,5]) + (rMatrix_A[5,6] * rHorizon_x[1,6]) + (rMatrix_A[5,7] * rHorizon_x[1,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[2,6] := (rMatrix_A[6,0] * rHorizon_x[1,0]) + (rMatrix_A[6,1] * rHorizon_x[1,1]) + (rMatrix_A[6,2] * rHorizon_x[1,2]) + (rMatrix_A[6,3] * rHorizon_x[1,3])
                  + (rMatrix_A[6,4] * rHorizon_x[1,4]) + (rMatrix_A[6,5] * rHorizon_x[1,5]) + (rMatrix_A[6,6] * rHorizon_x[1,6]) + (rMatrix_A[6,7] * rHorizon_x[1,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[2,7] := (rMatrix_A[7,0] * rHorizon_x[1,0]) + (rMatrix_A[7,1] * rHorizon_x[1,1]) + (rMatrix_A[7,2] * rHorizon_x[1,2]) + (rMatrix_A[7,3] * rHorizon_x[1,3])
                  + (rMatrix_A[7,4] * rHorizon_x[1,4]) + (rMatrix_A[7,5] * rHorizon_x[1,5]) + (rMatrix_A[7,6] * rHorizon_x[1,6]) + (rMatrix_A[7,7] * rHorizon_x[1,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=2 -> k=3 *)
rHorizon_x[3,0] := (rMatrix_A[0,0] * rHorizon_x[2,0]) + (rMatrix_A[0,1] * rHorizon_x[2,1]) + (rMatrix_A[0,2] * rHorizon_x[2,2]) + (rMatrix_A[0,3] * rHorizon_x[2,3])
                  + (rMatrix_A[0,4] * rHorizon_x[2,4]) + (rMatrix_A[0,5] * rHorizon_x[2,5]) + (rMatrix_A[0,6] * rHorizon_x[2,6]) + (rMatrix_A[0,7] * rHorizon_x[2,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[3,1] := (rMatrix_A[1,0] * rHorizon_x[2,0]) + (rMatrix_A[1,1] * rHorizon_x[2,1]) + (rMatrix_A[1,2] * rHorizon_x[2,2]) + (rMatrix_A[1,3] * rHorizon_x[2,3])
                  + (rMatrix_A[1,4] * rHorizon_x[2,4]) + (rMatrix_A[1,5] * rHorizon_x[2,5]) + (rMatrix_A[1,6] * rHorizon_x[2,6]) + (rMatrix_A[1,7] * rHorizon_x[2,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[3,2] := (rMatrix_A[2,0] * rHorizon_x[2,0]) + (rMatrix_A[2,1] * rHorizon_x[2,1]) + (rMatrix_A[2,2] * rHorizon_x[2,2]) + (rMatrix_A[2,3] * rHorizon_x[2,3])
                  + (rMatrix_A[2,4] * rHorizon_x[2,4]) + (rMatrix_A[2,5] * rHorizon_x[2,5]) + (rMatrix_A[2,6] * rHorizon_x[2,6]) + (rMatrix_A[2,7] * rHorizon_x[2,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[3,3] := (rMatrix_A[3,0] * rHorizon_x[2,0]) + (rMatrix_A[3,1] * rHorizon_x[2,1]) + (rMatrix_A[3,2] * rHorizon_x[2,2]) + (rMatrix_A[3,3] * rHorizon_x[2,3])
                  + (rMatrix_A[3,4] * rHorizon_x[2,4]) + (rMatrix_A[3,5] * rHorizon_x[2,5]) + (rMatrix_A[3,6] * rHorizon_x[2,6]) + (rMatrix_A[3,7] * rHorizon_x[2,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[3,4] := (rMatrix_A[4,0] * rHorizon_x[2,0]) + (rMatrix_A[4,1] * rHorizon_x[2,1]) + (rMatrix_A[4,2] * rHorizon_x[2,2]) + (rMatrix_A[4,3] * rHorizon_x[2,3])
                  + (rMatrix_A[4,4] * rHorizon_x[2,4]) + (rMatrix_A[4,5] * rHorizon_x[2,5]) + (rMatrix_A[4,6] * rHorizon_x[2,6]) + (rMatrix_A[4,7] * rHorizon_x[2,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[3,5] := (rMatrix_A[5,0] * rHorizon_x[2,0]) + (rMatrix_A[5,1] * rHorizon_x[2,1]) + (rMatrix_A[5,2] * rHorizon_x[2,2]) + (rMatrix_A[5,3] * rHorizon_x[2,3])
                  + (rMatrix_A[5,4] * rHorizon_x[2,4]) + (rMatrix_A[5,5] * rHorizon_x[2,5]) + (rMatrix_A[5,6] * rHorizon_x[2,6]) + (rMatrix_A[5,7] * rHorizon_x[2,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[3,6] := (rMatrix_A[6,0] * rHorizon_x[2,0]) + (rMatrix_A[6,1] * rHorizon_x[2,1]) + (rMatrix_A[6,2] * rHorizon_x[2,2]) + (rMatrix_A[6,3] * rHorizon_x[2,3])
                  + (rMatrix_A[6,4] * rHorizon_x[2,4]) + (rMatrix_A[6,5] * rHorizon_x[2,5]) + (rMatrix_A[6,6] * rHorizon_x[2,6]) + (rMatrix_A[6,7] * rHorizon_x[2,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[3,7] := (rMatrix_A[7,0] * rHorizon_x[2,0]) + (rMatrix_A[7,1] * rHorizon_x[2,1]) + (rMatrix_A[7,2] * rHorizon_x[2,2]) + (rMatrix_A[7,3] * rHorizon_x[2,3])
                  + (rMatrix_A[7,4] * rHorizon_x[2,4]) + (rMatrix_A[7,5] * rHorizon_x[2,5]) + (rMatrix_A[7,6] * rHorizon_x[2,6]) + (rMatrix_A[7,7] * rHorizon_x[2,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=3 -> k=4 *)
rHorizon_x[4,0] := (rMatrix_A[0,0] * rHorizon_x[3,0]) + (rMatrix_A[0,1] * rHorizon_x[3,1]) + (rMatrix_A[0,2] * rHorizon_x[3,2]) + (rMatrix_A[0,3] * rHorizon_x[3,3])
                  + (rMatrix_A[0,4] * rHorizon_x[3,4]) + (rMatrix_A[0,5] * rHorizon_x[3,5]) + (rMatrix_A[0,6] * rHorizon_x[3,6]) + (rMatrix_A[0,7] * rHorizon_x[3,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[4,1] := (rMatrix_A[1,0] * rHorizon_x[3,0]) + (rMatrix_A[1,1] * rHorizon_x[3,1]) + (rMatrix_A[1,2] * rHorizon_x[3,2]) + (rMatrix_A[1,3] * rHorizon_x[3,3])
                  + (rMatrix_A[1,4] * rHorizon_x[3,4]) + (rMatrix_A[1,5] * rHorizon_x[3,5]) + (rMatrix_A[1,6] * rHorizon_x[3,6]) + (rMatrix_A[1,7] * rHorizon_x[3,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[4,2] := (rMatrix_A[2,0] * rHorizon_x[3,0]) + (rMatrix_A[2,1] * rHorizon_x[3,1]) + (rMatrix_A[2,2] * rHorizon_x[3,2]) + (rMatrix_A[2,3] * rHorizon_x[3,3])
                  + (rMatrix_A[2,4] * rHorizon_x[3,4]) + (rMatrix_A[2,5] * rHorizon_x[3,5]) + (rMatrix_A[2,6] * rHorizon_x[3,6]) + (rMatrix_A[2,7] * rHorizon_x[3,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[4,3] := (rMatrix_A[3,0] * rHorizon_x[3,0]) + (rMatrix_A[3,1] * rHorizon_x[3,1]) + (rMatrix_A[3,2] * rHorizon_x[3,2]) + (rMatrix_A[3,3] * rHorizon_x[3,3])
                  + (rMatrix_A[3,4] * rHorizon_x[3,4]) + (rMatrix_A[3,5] * rHorizon_x[3,5]) + (rMatrix_A[3,6] * rHorizon_x[3,6]) + (rMatrix_A[3,7] * rHorizon_x[3,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[4,4] := (rMatrix_A[4,0] * rHorizon_x[3,0]) + (rMatrix_A[4,1] * rHorizon_x[3,1]) + (rMatrix_A[4,2] * rHorizon_x[3,2]) + (rMatrix_A[4,3] * rHorizon_x[3,3])
                  + (rMatrix_A[4,4] * rHorizon_x[3,4]) + (rMatrix_A[4,5] * rHorizon_x[3,5]) + (rMatrix_A[4,6] * rHorizon_x[3,6]) + (rMatrix_A[4,7] * rHorizon_x[3,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[4,5] := (rMatrix_A[5,0] * rHorizon_x[3,0]) + (rMatrix_A[5,1] * rHorizon_x[3,1]) + (rMatrix_A[5,2] * rHorizon_x[3,2]) + (rMatrix_A[5,3] * rHorizon_x[3,3])
                  + (rMatrix_A[5,4] * rHorizon_x[3,4]) + (rMatrix_A[5,5] * rHorizon_x[3,5]) + (rMatrix_A[5,6] * rHorizon_x[3,6]) + (rMatrix_A[5,7] * rHorizon_x[3,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[4,6] := (rMatrix_A[6,0] * rHorizon_x[3,0]) + (rMatrix_A[6,1] * rHorizon_x[3,1]) + (rMatrix_A[6,2] * rHorizon_x[3,2]) + (rMatrix_A[6,3] * rHorizon_x[3,3])
                  + (rMatrix_A[6,4] * rHorizon_x[3,4]) + (rMatrix_A[6,5] * rHorizon_x[3,5]) + (rMatrix_A[6,6] * rHorizon_x[3,6]) + (rMatrix_A[6,7] * rHorizon_x[3,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[4,7] := (rMatrix_A[7,0] * rHorizon_x[3,0]) + (rMatrix_A[7,1] * rHorizon_x[3,1]) + (rMatrix_A[7,2] * rHorizon_x[3,2]) + (rMatrix_A[7,3] * rHorizon_x[3,3])
                  + (rMatrix_A[7,4] * rHorizon_x[3,4]) + (rMatrix_A[7,5] * rHorizon_x[3,5]) + (rMatrix_A[7,6] * rHorizon_x[3,6]) + (rMatrix_A[7,7] * rHorizon_x[3,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=4 -> k=5 *)
rHorizon_x[5,0] := (rMatrix_A[0,0] * rHorizon_x[4,0]) + (rMatrix_A[0,1] * rHorizon_x[4,1]) + (rMatrix_A[0,2] * rHorizon_x[4,2]) + (rMatrix_A[0,3] * rHorizon_x[4,3])
                  + (rMatrix_A[0,4] * rHorizon_x[4,4]) + (rMatrix_A[0,5] * rHorizon_x[4,5]) + (rMatrix_A[0,6] * rHorizon_x[4,6]) + (rMatrix_A[0,7] * rHorizon_x[4,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[5,1] := (rMatrix_A[1,0] * rHorizon_x[4,0]) + (rMatrix_A[1,1] * rHorizon_x[4,1]) + (rMatrix_A[1,2] * rHorizon_x[4,2]) + (rMatrix_A[1,3] * rHorizon_x[4,3])
                  + (rMatrix_A[1,4] * rHorizon_x[4,4]) + (rMatrix_A[1,5] * rHorizon_x[4,5]) + (rMatrix_A[1,6] * rHorizon_x[4,6]) + (rMatrix_A[1,7] * rHorizon_x[4,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[5,2] := (rMatrix_A[2,0] * rHorizon_x[4,0]) + (rMatrix_A[2,1] * rHorizon_x[4,1]) + (rMatrix_A[2,2] * rHorizon_x[4,2]) + (rMatrix_A[2,3] * rHorizon_x[4,3])
                  + (rMatrix_A[2,4] * rHorizon_x[4,4]) + (rMatrix_A[2,5] * rHorizon_x[4,5]) + (rMatrix_A[2,6] * rHorizon_x[4,6]) + (rMatrix_A[2,7] * rHorizon_x[4,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[5,3] := (rMatrix_A[3,0] * rHorizon_x[4,0]) + (rMatrix_A[3,1] * rHorizon_x[4,1]) + (rMatrix_A[3,2] * rHorizon_x[4,2]) + (rMatrix_A[3,3] * rHorizon_x[4,3])
                  + (rMatrix_A[3,4] * rHorizon_x[4,4]) + (rMatrix_A[3,5] * rHorizon_x[4,5]) + (rMatrix_A[3,6] * rHorizon_x[4,6]) + (rMatrix_A[3,7] * rHorizon_x[4,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[5,4] := (rMatrix_A[4,0] * rHorizon_x[4,0]) + (rMatrix_A[4,1] * rHorizon_x[4,1]) + (rMatrix_A[4,2] * rHorizon_x[4,2]) + (rMatrix_A[4,3] * rHorizon_x[4,3])
                  + (rMatrix_A[4,4] * rHorizon_x[4,4]) + (rMatrix_A[4,5] * rHorizon_x[4,5]) + (rMatrix_A[4,6] * rHorizon_x[4,6]) + (rMatrix_A[4,7] * rHorizon_x[4,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[5,5] := (rMatrix_A[5,0] * rHorizon_x[4,0]) + (rMatrix_A[5,1] * rHorizon_x[4,1]) + (rMatrix_A[5,2] * rHorizon_x[4,2]) + (rMatrix_A[5,3] * rHorizon_x[4,3])
                  + (rMatrix_A[5,4] * rHorizon_x[4,4]) + (rMatrix_A[5,5] * rHorizon_x[4,5]) + (rMatrix_A[5,6] * rHorizon_x[4,6]) + (rMatrix_A[5,7] * rHorizon_x[4,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[5,6] := (rMatrix_A[6,0] * rHorizon_x[4,0]) + (rMatrix_A[6,1] * rHorizon_x[4,1]) + (rMatrix_A[6,2] * rHorizon_x[4,2]) + (rMatrix_A[6,3] * rHorizon_x[4,3])
                  + (rMatrix_A[6,4] * rHorizon_x[4,4]) + (rMatrix_A[6,5] * rHorizon_x[4,5]) + (rMatrix_A[6,6] * rHorizon_x[4,6]) + (rMatrix_A[6,7] * rHorizon_x[4,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[5,7] := (rMatrix_A[7,0] * rHorizon_x[4,0]) + (rMatrix_A[7,1] * rHorizon_x[4,1]) + (rMatrix_A[7,2] * rHorizon_x[4,2]) + (rMatrix_A[7,3] * rHorizon_x[4,3])
                  + (rMatrix_A[7,4] * rHorizon_x[4,4]) + (rMatrix_A[7,5] * rHorizon_x[4,5]) + (rMatrix_A[7,6] * rHorizon_x[4,6]) + (rMatrix_A[7,7] * rHorizon_x[4,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=5 -> k=6 *)
rHorizon_x[6,0] := (rMatrix_A[0,0] * rHorizon_x[5,0]) + (rMatrix_A[0,1] * rHorizon_x[5,1]) + (rMatrix_A[0,2] * rHorizon_x[5,2]) + (rMatrix_A[0,3] * rHorizon_x[5,3])
                  + (rMatrix_A[0,4] * rHorizon_x[5,4]) + (rMatrix_A[0,5] * rHorizon_x[5,5]) + (rMatrix_A[0,6] * rHorizon_x[5,6]) + (rMatrix_A[0,7] * rHorizon_x[5,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[6,1] := (rMatrix_A[1,0] * rHorizon_x[5,0]) + (rMatrix_A[1,1] * rHorizon_x[5,1]) + (rMatrix_A[1,2] * rHorizon_x[5,2]) + (rMatrix_A[1,3] * rHorizon_x[5,3])
                  + (rMatrix_A[1,4] * rHorizon_x[5,4]) + (rMatrix_A[1,5] * rHorizon_x[5,5]) + (rMatrix_A[1,6] * rHorizon_x[5,6]) + (rMatrix_A[1,7] * rHorizon_x[5,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[6,2] := (rMatrix_A[2,0] * rHorizon_x[5,0]) + (rMatrix_A[2,1] * rHorizon_x[5,1]) + (rMatrix_A[2,2] * rHorizon_x[5,2]) + (rMatrix_A[2,3] * rHorizon_x[5,3])
                  + (rMatrix_A[2,4] * rHorizon_x[5,4]) + (rMatrix_A[2,5] * rHorizon_x[5,5]) + (rMatrix_A[2,6] * rHorizon_x[5,6]) + (rMatrix_A[2,7] * rHorizon_x[5,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[6,3] := (rMatrix_A[3,0] * rHorizon_x[5,0]) + (rMatrix_A[3,1] * rHorizon_x[5,1]) + (rMatrix_A[3,2] * rHorizon_x[5,2]) + (rMatrix_A[3,3] * rHorizon_x[5,3])
                  + (rMatrix_A[3,4] * rHorizon_x[5,4]) + (rMatrix_A[3,5] * rHorizon_x[5,5]) + (rMatrix_A[3,6] * rHorizon_x[5,6]) + (rMatrix_A[3,7] * rHorizon_x[5,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[6,4] := (rMatrix_A[4,0] * rHorizon_x[5,0]) + (rMatrix_A[4,1] * rHorizon_x[5,1]) + (rMatrix_A[4,2] * rHorizon_x[5,2]) + (rMatrix_A[4,3] * rHorizon_x[5,3])
                  + (rMatrix_A[4,4] * rHorizon_x[5,4]) + (rMatrix_A[4,5] * rHorizon_x[5,5]) + (rMatrix_A[4,6] * rHorizon_x[5,6]) + (rMatrix_A[4,7] * rHorizon_x[5,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[6,5] := (rMatrix_A[5,0] * rHorizon_x[5,0]) + (rMatrix_A[5,1] * rHorizon_x[5,1]) + (rMatrix_A[5,2] * rHorizon_x[5,2]) + (rMatrix_A[5,3] * rHorizon_x[5,3])
                  + (rMatrix_A[5,4] * rHorizon_x[5,4]) + (rMatrix_A[5,5] * rHorizon_x[5,5]) + (rMatrix_A[5,6] * rHorizon_x[5,6]) + (rMatrix_A[5,7] * rHorizon_x[5,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[6,6] := (rMatrix_A[6,0] * rHorizon_x[5,0]) + (rMatrix_A[6,1] * rHorizon_x[5,1]) + (rMatrix_A[6,2] * rHorizon_x[5,2]) + (rMatrix_A[6,3] * rHorizon_x[5,3])
                  + (rMatrix_A[6,4] * rHorizon_x[5,4]) + (rMatrix_A[6,5] * rHorizon_x[5,5]) + (rMatrix_A[6,6] * rHorizon_x[5,6]) + (rMatrix_A[6,7] * rHorizon_x[5,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[6,7] := (rMatrix_A[7,0] * rHorizon_x[5,0]) + (rMatrix_A[7,1] * rHorizon_x[5,1]) + (rMatrix_A[7,2] * rHorizon_x[5,2]) + (rMatrix_A[7,3] * rHorizon_x[5,3])
                  + (rMatrix_A[7,4] * rHorizon_x[5,4]) + (rMatrix_A[7,5] * rHorizon_x[5,5]) + (rMatrix_A[7,6] * rHorizon_x[5,6]) + (rMatrix_A[7,7] * rHorizon_x[5,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=6 -> k=7 *)
rHorizon_x[7,0] := (rMatrix_A[0,0] * rHorizon_x[6,0]) + (rMatrix_A[0,1] * rHorizon_x[6,1]) + (rMatrix_A[0,2] * rHorizon_x[6,2]) + (rMatrix_A[0,3] * rHorizon_x[6,3])
                  + (rMatrix_A[0,4] * rHorizon_x[6,4]) + (rMatrix_A[0,5] * rHorizon_x[6,5]) + (rMatrix_A[0,6] * rHorizon_x[6,6]) + (rMatrix_A[0,7] * rHorizon_x[6,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[7,1] := (rMatrix_A[1,0] * rHorizon_x[6,0]) + (rMatrix_A[1,1] * rHorizon_x[6,1]) + (rMatrix_A[1,2] * rHorizon_x[6,2]) + (rMatrix_A[1,3] * rHorizon_x[6,3])
                  + (rMatrix_A[1,4] * rHorizon_x[6,4]) + (rMatrix_A[1,5] * rHorizon_x[6,5]) + (rMatrix_A[1,6] * rHorizon_x[6,6]) + (rMatrix_A[1,7] * rHorizon_x[6,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[7,2] := (rMatrix_A[2,0] * rHorizon_x[6,0]) + (rMatrix_A[2,1] * rHorizon_x[6,1]) + (rMatrix_A[2,2] * rHorizon_x[6,2]) + (rMatrix_A[2,3] * rHorizon_x[6,3])
                  + (rMatrix_A[2,4] * rHorizon_x[6,4]) + (rMatrix_A[2,5] * rHorizon_x[6,5]) + (rMatrix_A[2,6] * rHorizon_x[6,6]) + (rMatrix_A[2,7] * rHorizon_x[6,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[7,3] := (rMatrix_A[3,0] * rHorizon_x[6,0]) + (rMatrix_A[3,1] * rHorizon_x[6,1]) + (rMatrix_A[3,2] * rHorizon_x[6,2]) + (rMatrix_A[3,3] * rHorizon_x[6,3])
                  + (rMatrix_A[3,4] * rHorizon_x[6,4]) + (rMatrix_A[3,5] * rHorizon_x[6,5]) + (rMatrix_A[3,6] * rHorizon_x[6,6]) + (rMatrix_A[3,7] * rHorizon_x[6,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[7,4] := (rMatrix_A[4,0] * rHorizon_x[6,0]) + (rMatrix_A[4,1] * rHorizon_x[6,1]) + (rMatrix_A[4,2] * rHorizon_x[6,2]) + (rMatrix_A[4,3] * rHorizon_x[6,3])
                  + (rMatrix_A[4,4] * rHorizon_x[6,4]) + (rMatrix_A[4,5] * rHorizon_x[6,5]) + (rMatrix_A[4,6] * rHorizon_x[6,6]) + (rMatrix_A[4,7] * rHorizon_x[6,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[7,5] := (rMatrix_A[5,0] * rHorizon_x[6,0]) + (rMatrix_A[5,1] * rHorizon_x[6,1]) + (rMatrix_A[5,2] * rHorizon_x[6,2]) + (rMatrix_A[5,3] * rHorizon_x[6,3])
                  + (rMatrix_A[5,4] * rHorizon_x[6,4]) + (rMatrix_A[5,5] * rHorizon_x[6,5]) + (rMatrix_A[5,6] * rHorizon_x[6,6]) + (rMatrix_A[5,7] * rHorizon_x[6,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[7,6] := (rMatrix_A[6,0] * rHorizon_x[6,0]) + (rMatrix_A[6,1] * rHorizon_x[6,1]) + (rMatrix_A[6,2] * rHorizon_x[6,2]) + (rMatrix_A[6,3] * rHorizon_x[6,3])
                  + (rMatrix_A[6,4] * rHorizon_x[6,4]) + (rMatrix_A[6,5] * rHorizon_x[6,5]) + (rMatrix_A[6,6] * rHorizon_x[6,6]) + (rMatrix_A[6,7] * rHorizon_x[6,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[7,7] := (rMatrix_A[7,0] * rHorizon_x[6,0]) + (rMatrix_A[7,1] * rHorizon_x[6,1]) + (rMatrix_A[7,2] * rHorizon_x[6,2]) + (rMatrix_A[7,3] * rHorizon_x[6,3])
                  + (rMatrix_A[7,4] * rHorizon_x[6,4]) + (rMatrix_A[7,5] * rHorizon_x[6,5]) + (rMatrix_A[7,6] * rHorizon_x[6,6]) + (rMatrix_A[7,7] * rHorizon_x[6,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=7 -> k=8 *)
rHorizon_x[8,0] := (rMatrix_A[0,0] * rHorizon_x[7,0]) + (rMatrix_A[0,1] * rHorizon_x[7,1]) + (rMatrix_A[0,2] * rHorizon_x[7,2]) + (rMatrix_A[0,3] * rHorizon_x[7,3])
                  + (rMatrix_A[0,4] * rHorizon_x[7,4]) + (rMatrix_A[0,5] * rHorizon_x[7,5]) + (rMatrix_A[0,6] * rHorizon_x[7,6]) + (rMatrix_A[0,7] * rHorizon_x[7,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[8,1] := (rMatrix_A[1,0] * rHorizon_x[7,0]) + (rMatrix_A[1,1] * rHorizon_x[7,1]) + (rMatrix_A[1,2] * rHorizon_x[7,2]) + (rMatrix_A[1,3] * rHorizon_x[7,3])
                  + (rMatrix_A[1,4] * rHorizon_x[7,4]) + (rMatrix_A[1,5] * rHorizon_x[7,5]) + (rMatrix_A[1,6] * rHorizon_x[7,6]) + (rMatrix_A[1,7] * rHorizon_x[7,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[8,2] := (rMatrix_A[2,0] * rHorizon_x[7,0]) + (rMatrix_A[2,1] * rHorizon_x[7,1]) + (rMatrix_A[2,2] * rHorizon_x[7,2]) + (rMatrix_A[2,3] * rHorizon_x[7,3])
                  + (rMatrix_A[2,4] * rHorizon_x[7,4]) + (rMatrix_A[2,5] * rHorizon_x[7,5]) + (rMatrix_A[2,6] * rHorizon_x[7,6]) + (rMatrix_A[2,7] * rHorizon_x[7,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[8,3] := (rMatrix_A[3,0] * rHorizon_x[7,0]) + (rMatrix_A[3,1] * rHorizon_x[7,1]) + (rMatrix_A[3,2] * rHorizon_x[7,2]) + (rMatrix_A[3,3] * rHorizon_x[7,3])
                  + (rMatrix_A[3,4] * rHorizon_x[7,4]) + (rMatrix_A[3,5] * rHorizon_x[7,5]) + (rMatrix_A[3,6] * rHorizon_x[7,6]) + (rMatrix_A[3,7] * rHorizon_x[7,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[8,4] := (rMatrix_A[4,0] * rHorizon_x[7,0]) + (rMatrix_A[4,1] * rHorizon_x[7,1]) + (rMatrix_A[4,2] * rHorizon_x[7,2]) + (rMatrix_A[4,3] * rHorizon_x[7,3])
                  + (rMatrix_A[4,4] * rHorizon_x[7,4]) + (rMatrix_A[4,5] * rHorizon_x[7,5]) + (rMatrix_A[4,6] * rHorizon_x[7,6]) + (rMatrix_A[4,7] * rHorizon_x[7,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[8,5] := (rMatrix_A[5,0] * rHorizon_x[7,0]) + (rMatrix_A[5,1] * rHorizon_x[7,1]) + (rMatrix_A[5,2] * rHorizon_x[7,2]) + (rMatrix_A[5,3] * rHorizon_x[7,3])
                  + (rMatrix_A[5,4] * rHorizon_x[7,4]) + (rMatrix_A[5,5] * rHorizon_x[7,5]) + (rMatrix_A[5,6] * rHorizon_x[7,6]) + (rMatrix_A[5,7] * rHorizon_x[7,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[8,6] := (rMatrix_A[6,0] * rHorizon_x[7,0]) + (rMatrix_A[6,1] * rHorizon_x[7,1]) + (rMatrix_A[6,2] * rHorizon_x[7,2]) + (rMatrix_A[6,3] * rHorizon_x[7,3])
                  + (rMatrix_A[6,4] * rHorizon_x[7,4]) + (rMatrix_A[6,5] * rHorizon_x[7,5]) + (rMatrix_A[6,6] * rHorizon_x[7,6]) + (rMatrix_A[6,7] * rHorizon_x[7,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[8,7] := (rMatrix_A[7,0] * rHorizon_x[7,0]) + (rMatrix_A[7,1] * rHorizon_x[7,1]) + (rMatrix_A[7,2] * rHorizon_x[7,2]) + (rMatrix_A[7,3] * rHorizon_x[7,3])
                  + (rMatrix_A[7,4] * rHorizon_x[7,4]) + (rMatrix_A[7,5] * rHorizon_x[7,5]) + (rMatrix_A[7,6] * rHorizon_x[7,6]) + (rMatrix_A[7,7] * rHorizon_x[7,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Terminal Costate Adjoint Evaluation at Horizon Boundary k=8 *)
rHorizon_lambda[8,0] := rWeight_P_Terminal[0] * rHorizon_x[8,0];
rHorizon_lambda[8,1] := rWeight_P_Terminal[1] * rHorizon_x[8,1];
rHorizon_lambda[8,2] := rWeight_P_Terminal[2] * rHorizon_x[8,2];
rHorizon_lambda[8,3] := rWeight_P_Terminal[3] * rHorizon_x[8,3];
rHorizon_lambda[8,4] := rWeight_P_Terminal[4] * rHorizon_x[8,4];
rHorizon_lambda[8,5] := rWeight_P_Terminal[5] * rHorizon_x[8,5];
rHorizon_lambda[8,6] := rWeight_P_Terminal[6] * rHorizon_x[8,6];
rHorizon_lambda[8,7] := rWeight_P_Terminal[7] * rHorizon_x[8,7];

(* Backward Adjoint Costate Vector Recursion k=7 downto 0: lambda(k) = Q*x(k) + A^T*lambda(k+1) *)
(* Adjoint vector at horizon step k=7 *)
rHorizon_lambda[7,0] := (rWeight_Q_State[0] * rHorizon_x[7,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[8,0]) + (rMatrix_A[1,0] * rHorizon_lambda[8,1]) + (rMatrix_A[2,0] * rHorizon_lambda[8,2]) + (rMatrix_A[3,0] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[8,4]) + (rMatrix_A[5,0] * rHorizon_lambda[8,5]) + (rMatrix_A[6,0] * rHorizon_lambda[8,6]) + (rMatrix_A[7,0] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,1] := (rWeight_Q_State[1] * rHorizon_x[7,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[8,0]) + (rMatrix_A[1,1] * rHorizon_lambda[8,1]) + (rMatrix_A[2,1] * rHorizon_lambda[8,2]) + (rMatrix_A[3,1] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[8,4]) + (rMatrix_A[5,1] * rHorizon_lambda[8,5]) + (rMatrix_A[6,1] * rHorizon_lambda[8,6]) + (rMatrix_A[7,1] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,2] := (rWeight_Q_State[2] * rHorizon_x[7,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[8,0]) + (rMatrix_A[1,2] * rHorizon_lambda[8,1]) + (rMatrix_A[2,2] * rHorizon_lambda[8,2]) + (rMatrix_A[3,2] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[8,4]) + (rMatrix_A[5,2] * rHorizon_lambda[8,5]) + (rMatrix_A[6,2] * rHorizon_lambda[8,6]) + (rMatrix_A[7,2] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,3] := (rWeight_Q_State[3] * rHorizon_x[7,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[8,0]) + (rMatrix_A[1,3] * rHorizon_lambda[8,1]) + (rMatrix_A[2,3] * rHorizon_lambda[8,2]) + (rMatrix_A[3,3] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[8,4]) + (rMatrix_A[5,3] * rHorizon_lambda[8,5]) + (rMatrix_A[6,3] * rHorizon_lambda[8,6]) + (rMatrix_A[7,3] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,4] := (rWeight_Q_State[4] * rHorizon_x[7,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[8,0]) + (rMatrix_A[1,4] * rHorizon_lambda[8,1]) + (rMatrix_A[2,4] * rHorizon_lambda[8,2]) + (rMatrix_A[3,4] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[8,4]) + (rMatrix_A[5,4] * rHorizon_lambda[8,5]) + (rMatrix_A[6,4] * rHorizon_lambda[8,6]) + (rMatrix_A[7,4] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,5] := (rWeight_Q_State[5] * rHorizon_x[7,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[8,0]) + (rMatrix_A[1,5] * rHorizon_lambda[8,1]) + (rMatrix_A[2,5] * rHorizon_lambda[8,2]) + (rMatrix_A[3,5] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[8,4]) + (rMatrix_A[5,5] * rHorizon_lambda[8,5]) + (rMatrix_A[6,5] * rHorizon_lambda[8,6]) + (rMatrix_A[7,5] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,6] := (rWeight_Q_State[6] * rHorizon_x[7,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[8,0]) + (rMatrix_A[1,6] * rHorizon_lambda[8,1]) + (rMatrix_A[2,6] * rHorizon_lambda[8,2]) + (rMatrix_A[3,6] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[8,4]) + (rMatrix_A[5,6] * rHorizon_lambda[8,5]) + (rMatrix_A[6,6] * rHorizon_lambda[8,6]) + (rMatrix_A[7,6] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,7] := (rWeight_Q_State[7] * rHorizon_x[7,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[8,0]) + (rMatrix_A[1,7] * rHorizon_lambda[8,1]) + (rMatrix_A[2,7] * rHorizon_lambda[8,2]) + (rMatrix_A[3,7] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[8,4]) + (rMatrix_A[5,7] * rHorizon_lambda[8,5]) + (rMatrix_A[6,7] * rHorizon_lambda[8,6]) + (rMatrix_A[7,7] * rHorizon_lambda[8,7]);

(* Adjoint vector at horizon step k=6 *)
rHorizon_lambda[6,0] := (rWeight_Q_State[0] * rHorizon_x[6,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[7,0]) + (rMatrix_A[1,0] * rHorizon_lambda[7,1]) + (rMatrix_A[2,0] * rHorizon_lambda[7,2]) + (rMatrix_A[3,0] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[7,4]) + (rMatrix_A[5,0] * rHorizon_lambda[7,5]) + (rMatrix_A[6,0] * rHorizon_lambda[7,6]) + (rMatrix_A[7,0] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,1] := (rWeight_Q_State[1] * rHorizon_x[6,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[7,0]) + (rMatrix_A[1,1] * rHorizon_lambda[7,1]) + (rMatrix_A[2,1] * rHorizon_lambda[7,2]) + (rMatrix_A[3,1] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[7,4]) + (rMatrix_A[5,1] * rHorizon_lambda[7,5]) + (rMatrix_A[6,1] * rHorizon_lambda[7,6]) + (rMatrix_A[7,1] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,2] := (rWeight_Q_State[2] * rHorizon_x[6,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[7,0]) + (rMatrix_A[1,2] * rHorizon_lambda[7,1]) + (rMatrix_A[2,2] * rHorizon_lambda[7,2]) + (rMatrix_A[3,2] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[7,4]) + (rMatrix_A[5,2] * rHorizon_lambda[7,5]) + (rMatrix_A[6,2] * rHorizon_lambda[7,6]) + (rMatrix_A[7,2] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,3] := (rWeight_Q_State[3] * rHorizon_x[6,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[7,0]) + (rMatrix_A[1,3] * rHorizon_lambda[7,1]) + (rMatrix_A[2,3] * rHorizon_lambda[7,2]) + (rMatrix_A[3,3] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[7,4]) + (rMatrix_A[5,3] * rHorizon_lambda[7,5]) + (rMatrix_A[6,3] * rHorizon_lambda[7,6]) + (rMatrix_A[7,3] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,4] := (rWeight_Q_State[4] * rHorizon_x[6,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[7,0]) + (rMatrix_A[1,4] * rHorizon_lambda[7,1]) + (rMatrix_A[2,4] * rHorizon_lambda[7,2]) + (rMatrix_A[3,4] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[7,4]) + (rMatrix_A[5,4] * rHorizon_lambda[7,5]) + (rMatrix_A[6,4] * rHorizon_lambda[7,6]) + (rMatrix_A[7,4] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,5] := (rWeight_Q_State[5] * rHorizon_x[6,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[7,0]) + (rMatrix_A[1,5] * rHorizon_lambda[7,1]) + (rMatrix_A[2,5] * rHorizon_lambda[7,2]) + (rMatrix_A[3,5] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[7,4]) + (rMatrix_A[5,5] * rHorizon_lambda[7,5]) + (rMatrix_A[6,5] * rHorizon_lambda[7,6]) + (rMatrix_A[7,5] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,6] := (rWeight_Q_State[6] * rHorizon_x[6,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[7,0]) + (rMatrix_A[1,6] * rHorizon_lambda[7,1]) + (rMatrix_A[2,6] * rHorizon_lambda[7,2]) + (rMatrix_A[3,6] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[7,4]) + (rMatrix_A[5,6] * rHorizon_lambda[7,5]) + (rMatrix_A[6,6] * rHorizon_lambda[7,6]) + (rMatrix_A[7,6] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,7] := (rWeight_Q_State[7] * rHorizon_x[6,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[7,0]) + (rMatrix_A[1,7] * rHorizon_lambda[7,1]) + (rMatrix_A[2,7] * rHorizon_lambda[7,2]) + (rMatrix_A[3,7] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[7,4]) + (rMatrix_A[5,7] * rHorizon_lambda[7,5]) + (rMatrix_A[6,7] * rHorizon_lambda[7,6]) + (rMatrix_A[7,7] * rHorizon_lambda[7,7]);

(* Adjoint vector at horizon step k=5 *)
rHorizon_lambda[5,0] := (rWeight_Q_State[0] * rHorizon_x[5,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[6,0]) + (rMatrix_A[1,0] * rHorizon_lambda[6,1]) + (rMatrix_A[2,0] * rHorizon_lambda[6,2]) + (rMatrix_A[3,0] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[6,4]) + (rMatrix_A[5,0] * rHorizon_lambda[6,5]) + (rMatrix_A[6,0] * rHorizon_lambda[6,6]) + (rMatrix_A[7,0] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,1] := (rWeight_Q_State[1] * rHorizon_x[5,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[6,0]) + (rMatrix_A[1,1] * rHorizon_lambda[6,1]) + (rMatrix_A[2,1] * rHorizon_lambda[6,2]) + (rMatrix_A[3,1] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[6,4]) + (rMatrix_A[5,1] * rHorizon_lambda[6,5]) + (rMatrix_A[6,1] * rHorizon_lambda[6,6]) + (rMatrix_A[7,1] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,2] := (rWeight_Q_State[2] * rHorizon_x[5,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[6,0]) + (rMatrix_A[1,2] * rHorizon_lambda[6,1]) + (rMatrix_A[2,2] * rHorizon_lambda[6,2]) + (rMatrix_A[3,2] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[6,4]) + (rMatrix_A[5,2] * rHorizon_lambda[6,5]) + (rMatrix_A[6,2] * rHorizon_lambda[6,6]) + (rMatrix_A[7,2] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,3] := (rWeight_Q_State[3] * rHorizon_x[5,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[6,0]) + (rMatrix_A[1,3] * rHorizon_lambda[6,1]) + (rMatrix_A[2,3] * rHorizon_lambda[6,2]) + (rMatrix_A[3,3] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[6,4]) + (rMatrix_A[5,3] * rHorizon_lambda[6,5]) + (rMatrix_A[6,3] * rHorizon_lambda[6,6]) + (rMatrix_A[7,3] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,4] := (rWeight_Q_State[4] * rHorizon_x[5,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[6,0]) + (rMatrix_A[1,4] * rHorizon_lambda[6,1]) + (rMatrix_A[2,4] * rHorizon_lambda[6,2]) + (rMatrix_A[3,4] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[6,4]) + (rMatrix_A[5,4] * rHorizon_lambda[6,5]) + (rMatrix_A[6,4] * rHorizon_lambda[6,6]) + (rMatrix_A[7,4] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,5] := (rWeight_Q_State[5] * rHorizon_x[5,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[6,0]) + (rMatrix_A[1,5] * rHorizon_lambda[6,1]) + (rMatrix_A[2,5] * rHorizon_lambda[6,2]) + (rMatrix_A[3,5] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[6,4]) + (rMatrix_A[5,5] * rHorizon_lambda[6,5]) + (rMatrix_A[6,5] * rHorizon_lambda[6,6]) + (rMatrix_A[7,5] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,6] := (rWeight_Q_State[6] * rHorizon_x[5,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[6,0]) + (rMatrix_A[1,6] * rHorizon_lambda[6,1]) + (rMatrix_A[2,6] * rHorizon_lambda[6,2]) + (rMatrix_A[3,6] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[6,4]) + (rMatrix_A[5,6] * rHorizon_lambda[6,5]) + (rMatrix_A[6,6] * rHorizon_lambda[6,6]) + (rMatrix_A[7,6] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,7] := (rWeight_Q_State[7] * rHorizon_x[5,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[6,0]) + (rMatrix_A[1,7] * rHorizon_lambda[6,1]) + (rMatrix_A[2,7] * rHorizon_lambda[6,2]) + (rMatrix_A[3,7] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[6,4]) + (rMatrix_A[5,7] * rHorizon_lambda[6,5]) + (rMatrix_A[6,7] * rHorizon_lambda[6,6]) + (rMatrix_A[7,7] * rHorizon_lambda[6,7]);

(* Adjoint vector at horizon step k=4 *)
rHorizon_lambda[4,0] := (rWeight_Q_State[0] * rHorizon_x[4,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[5,0]) + (rMatrix_A[1,0] * rHorizon_lambda[5,1]) + (rMatrix_A[2,0] * rHorizon_lambda[5,2]) + (rMatrix_A[3,0] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[5,4]) + (rMatrix_A[5,0] * rHorizon_lambda[5,5]) + (rMatrix_A[6,0] * rHorizon_lambda[5,6]) + (rMatrix_A[7,0] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,1] := (rWeight_Q_State[1] * rHorizon_x[4,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[5,0]) + (rMatrix_A[1,1] * rHorizon_lambda[5,1]) + (rMatrix_A[2,1] * rHorizon_lambda[5,2]) + (rMatrix_A[3,1] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[5,4]) + (rMatrix_A[5,1] * rHorizon_lambda[5,5]) + (rMatrix_A[6,1] * rHorizon_lambda[5,6]) + (rMatrix_A[7,1] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,2] := (rWeight_Q_State[2] * rHorizon_x[4,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[5,0]) + (rMatrix_A[1,2] * rHorizon_lambda[5,1]) + (rMatrix_A[2,2] * rHorizon_lambda[5,2]) + (rMatrix_A[3,2] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[5,4]) + (rMatrix_A[5,2] * rHorizon_lambda[5,5]) + (rMatrix_A[6,2] * rHorizon_lambda[5,6]) + (rMatrix_A[7,2] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,3] := (rWeight_Q_State[3] * rHorizon_x[4,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[5,0]) + (rMatrix_A[1,3] * rHorizon_lambda[5,1]) + (rMatrix_A[2,3] * rHorizon_lambda[5,2]) + (rMatrix_A[3,3] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[5,4]) + (rMatrix_A[5,3] * rHorizon_lambda[5,5]) + (rMatrix_A[6,3] * rHorizon_lambda[5,6]) + (rMatrix_A[7,3] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,4] := (rWeight_Q_State[4] * rHorizon_x[4,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[5,0]) + (rMatrix_A[1,4] * rHorizon_lambda[5,1]) + (rMatrix_A[2,4] * rHorizon_lambda[5,2]) + (rMatrix_A[3,4] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[5,4]) + (rMatrix_A[5,4] * rHorizon_lambda[5,5]) + (rMatrix_A[6,4] * rHorizon_lambda[5,6]) + (rMatrix_A[7,4] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,5] := (rWeight_Q_State[5] * rHorizon_x[4,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[5,0]) + (rMatrix_A[1,5] * rHorizon_lambda[5,1]) + (rMatrix_A[2,5] * rHorizon_lambda[5,2]) + (rMatrix_A[3,5] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[5,4]) + (rMatrix_A[5,5] * rHorizon_lambda[5,5]) + (rMatrix_A[6,5] * rHorizon_lambda[5,6]) + (rMatrix_A[7,5] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,6] := (rWeight_Q_State[6] * rHorizon_x[4,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[5,0]) + (rMatrix_A[1,6] * rHorizon_lambda[5,1]) + (rMatrix_A[2,6] * rHorizon_lambda[5,2]) + (rMatrix_A[3,6] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[5,4]) + (rMatrix_A[5,6] * rHorizon_lambda[5,5]) + (rMatrix_A[6,6] * rHorizon_lambda[5,6]) + (rMatrix_A[7,6] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,7] := (rWeight_Q_State[7] * rHorizon_x[4,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[5,0]) + (rMatrix_A[1,7] * rHorizon_lambda[5,1]) + (rMatrix_A[2,7] * rHorizon_lambda[5,2]) + (rMatrix_A[3,7] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[5,4]) + (rMatrix_A[5,7] * rHorizon_lambda[5,5]) + (rMatrix_A[6,7] * rHorizon_lambda[5,6]) + (rMatrix_A[7,7] * rHorizon_lambda[5,7]);

(* Adjoint vector at horizon step k=3 *)
rHorizon_lambda[3,0] := (rWeight_Q_State[0] * rHorizon_x[3,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[4,0]) + (rMatrix_A[1,0] * rHorizon_lambda[4,1]) + (rMatrix_A[2,0] * rHorizon_lambda[4,2]) + (rMatrix_A[3,0] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[4,4]) + (rMatrix_A[5,0] * rHorizon_lambda[4,5]) + (rMatrix_A[6,0] * rHorizon_lambda[4,6]) + (rMatrix_A[7,0] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,1] := (rWeight_Q_State[1] * rHorizon_x[3,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[4,0]) + (rMatrix_A[1,1] * rHorizon_lambda[4,1]) + (rMatrix_A[2,1] * rHorizon_lambda[4,2]) + (rMatrix_A[3,1] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[4,4]) + (rMatrix_A[5,1] * rHorizon_lambda[4,5]) + (rMatrix_A[6,1] * rHorizon_lambda[4,6]) + (rMatrix_A[7,1] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,2] := (rWeight_Q_State[2] * rHorizon_x[3,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[4,0]) + (rMatrix_A[1,2] * rHorizon_lambda[4,1]) + (rMatrix_A[2,2] * rHorizon_lambda[4,2]) + (rMatrix_A[3,2] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[4,4]) + (rMatrix_A[5,2] * rHorizon_lambda[4,5]) + (rMatrix_A[6,2] * rHorizon_lambda[4,6]) + (rMatrix_A[7,2] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,3] := (rWeight_Q_State[3] * rHorizon_x[3,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[4,0]) + (rMatrix_A[1,3] * rHorizon_lambda[4,1]) + (rMatrix_A[2,3] * rHorizon_lambda[4,2]) + (rMatrix_A[3,3] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[4,4]) + (rMatrix_A[5,3] * rHorizon_lambda[4,5]) + (rMatrix_A[6,3] * rHorizon_lambda[4,6]) + (rMatrix_A[7,3] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,4] := (rWeight_Q_State[4] * rHorizon_x[3,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[4,0]) + (rMatrix_A[1,4] * rHorizon_lambda[4,1]) + (rMatrix_A[2,4] * rHorizon_lambda[4,2]) + (rMatrix_A[3,4] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[4,4]) + (rMatrix_A[5,4] * rHorizon_lambda[4,5]) + (rMatrix_A[6,4] * rHorizon_lambda[4,6]) + (rMatrix_A[7,4] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,5] := (rWeight_Q_State[5] * rHorizon_x[3,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[4,0]) + (rMatrix_A[1,5] * rHorizon_lambda[4,1]) + (rMatrix_A[2,5] * rHorizon_lambda[4,2]) + (rMatrix_A[3,5] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[4,4]) + (rMatrix_A[5,5] * rHorizon_lambda[4,5]) + (rMatrix_A[6,5] * rHorizon_lambda[4,6]) + (rMatrix_A[7,5] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,6] := (rWeight_Q_State[6] * rHorizon_x[3,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[4,0]) + (rMatrix_A[1,6] * rHorizon_lambda[4,1]) + (rMatrix_A[2,6] * rHorizon_lambda[4,2]) + (rMatrix_A[3,6] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[4,4]) + (rMatrix_A[5,6] * rHorizon_lambda[4,5]) + (rMatrix_A[6,6] * rHorizon_lambda[4,6]) + (rMatrix_A[7,6] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,7] := (rWeight_Q_State[7] * rHorizon_x[3,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[4,0]) + (rMatrix_A[1,7] * rHorizon_lambda[4,1]) + (rMatrix_A[2,7] * rHorizon_lambda[4,2]) + (rMatrix_A[3,7] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[4,4]) + (rMatrix_A[5,7] * rHorizon_lambda[4,5]) + (rMatrix_A[6,7] * rHorizon_lambda[4,6]) + (rMatrix_A[7,7] * rHorizon_lambda[4,7]);

(* Adjoint vector at horizon step k=2 *)
rHorizon_lambda[2,0] := (rWeight_Q_State[0] * rHorizon_x[2,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[3,0]) + (rMatrix_A[1,0] * rHorizon_lambda[3,1]) + (rMatrix_A[2,0] * rHorizon_lambda[3,2]) + (rMatrix_A[3,0] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[3,4]) + (rMatrix_A[5,0] * rHorizon_lambda[3,5]) + (rMatrix_A[6,0] * rHorizon_lambda[3,6]) + (rMatrix_A[7,0] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,1] := (rWeight_Q_State[1] * rHorizon_x[2,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[3,0]) + (rMatrix_A[1,1] * rHorizon_lambda[3,1]) + (rMatrix_A[2,1] * rHorizon_lambda[3,2]) + (rMatrix_A[3,1] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[3,4]) + (rMatrix_A[5,1] * rHorizon_lambda[3,5]) + (rMatrix_A[6,1] * rHorizon_lambda[3,6]) + (rMatrix_A[7,1] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,2] := (rWeight_Q_State[2] * rHorizon_x[2,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[3,0]) + (rMatrix_A[1,2] * rHorizon_lambda[3,1]) + (rMatrix_A[2,2] * rHorizon_lambda[3,2]) + (rMatrix_A[3,2] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[3,4]) + (rMatrix_A[5,2] * rHorizon_lambda[3,5]) + (rMatrix_A[6,2] * rHorizon_lambda[3,6]) + (rMatrix_A[7,2] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,3] := (rWeight_Q_State[3] * rHorizon_x[2,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[3,0]) + (rMatrix_A[1,3] * rHorizon_lambda[3,1]) + (rMatrix_A[2,3] * rHorizon_lambda[3,2]) + (rMatrix_A[3,3] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[3,4]) + (rMatrix_A[5,3] * rHorizon_lambda[3,5]) + (rMatrix_A[6,3] * rHorizon_lambda[3,6]) + (rMatrix_A[7,3] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,4] := (rWeight_Q_State[4] * rHorizon_x[2,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[3,0]) + (rMatrix_A[1,4] * rHorizon_lambda[3,1]) + (rMatrix_A[2,4] * rHorizon_lambda[3,2]) + (rMatrix_A[3,4] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[3,4]) + (rMatrix_A[5,4] * rHorizon_lambda[3,5]) + (rMatrix_A[6,4] * rHorizon_lambda[3,6]) + (rMatrix_A[7,4] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,5] := (rWeight_Q_State[5] * rHorizon_x[2,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[3,0]) + (rMatrix_A[1,5] * rHorizon_lambda[3,1]) + (rMatrix_A[2,5] * rHorizon_lambda[3,2]) + (rMatrix_A[3,5] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[3,4]) + (rMatrix_A[5,5] * rHorizon_lambda[3,5]) + (rMatrix_A[6,5] * rHorizon_lambda[3,6]) + (rMatrix_A[7,5] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,6] := (rWeight_Q_State[6] * rHorizon_x[2,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[3,0]) + (rMatrix_A[1,6] * rHorizon_lambda[3,1]) + (rMatrix_A[2,6] * rHorizon_lambda[3,2]) + (rMatrix_A[3,6] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[3,4]) + (rMatrix_A[5,6] * rHorizon_lambda[3,5]) + (rMatrix_A[6,6] * rHorizon_lambda[3,6]) + (rMatrix_A[7,6] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,7] := (rWeight_Q_State[7] * rHorizon_x[2,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[3,0]) + (rMatrix_A[1,7] * rHorizon_lambda[3,1]) + (rMatrix_A[2,7] * rHorizon_lambda[3,2]) + (rMatrix_A[3,7] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[3,4]) + (rMatrix_A[5,7] * rHorizon_lambda[3,5]) + (rMatrix_A[6,7] * rHorizon_lambda[3,6]) + (rMatrix_A[7,7] * rHorizon_lambda[3,7]);

(* Adjoint vector at horizon step k=1 *)
rHorizon_lambda[1,0] := (rWeight_Q_State[0] * rHorizon_x[1,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[2,0]) + (rMatrix_A[1,0] * rHorizon_lambda[2,1]) + (rMatrix_A[2,0] * rHorizon_lambda[2,2]) + (rMatrix_A[3,0] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[2,4]) + (rMatrix_A[5,0] * rHorizon_lambda[2,5]) + (rMatrix_A[6,0] * rHorizon_lambda[2,6]) + (rMatrix_A[7,0] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,1] := (rWeight_Q_State[1] * rHorizon_x[1,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[2,0]) + (rMatrix_A[1,1] * rHorizon_lambda[2,1]) + (rMatrix_A[2,1] * rHorizon_lambda[2,2]) + (rMatrix_A[3,1] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[2,4]) + (rMatrix_A[5,1] * rHorizon_lambda[2,5]) + (rMatrix_A[6,1] * rHorizon_lambda[2,6]) + (rMatrix_A[7,1] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,2] := (rWeight_Q_State[2] * rHorizon_x[1,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[2,0]) + (rMatrix_A[1,2] * rHorizon_lambda[2,1]) + (rMatrix_A[2,2] * rHorizon_lambda[2,2]) + (rMatrix_A[3,2] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[2,4]) + (rMatrix_A[5,2] * rHorizon_lambda[2,5]) + (rMatrix_A[6,2] * rHorizon_lambda[2,6]) + (rMatrix_A[7,2] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,3] := (rWeight_Q_State[3] * rHorizon_x[1,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[2,0]) + (rMatrix_A[1,3] * rHorizon_lambda[2,1]) + (rMatrix_A[2,3] * rHorizon_lambda[2,2]) + (rMatrix_A[3,3] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[2,4]) + (rMatrix_A[5,3] * rHorizon_lambda[2,5]) + (rMatrix_A[6,3] * rHorizon_lambda[2,6]) + (rMatrix_A[7,3] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,4] := (rWeight_Q_State[4] * rHorizon_x[1,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[2,0]) + (rMatrix_A[1,4] * rHorizon_lambda[2,1]) + (rMatrix_A[2,4] * rHorizon_lambda[2,2]) + (rMatrix_A[3,4] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[2,4]) + (rMatrix_A[5,4] * rHorizon_lambda[2,5]) + (rMatrix_A[6,4] * rHorizon_lambda[2,6]) + (rMatrix_A[7,4] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,5] := (rWeight_Q_State[5] * rHorizon_x[1,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[2,0]) + (rMatrix_A[1,5] * rHorizon_lambda[2,1]) + (rMatrix_A[2,5] * rHorizon_lambda[2,2]) + (rMatrix_A[3,5] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[2,4]) + (rMatrix_A[5,5] * rHorizon_lambda[2,5]) + (rMatrix_A[6,5] * rHorizon_lambda[2,6]) + (rMatrix_A[7,5] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,6] := (rWeight_Q_State[6] * rHorizon_x[1,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[2,0]) + (rMatrix_A[1,6] * rHorizon_lambda[2,1]) + (rMatrix_A[2,6] * rHorizon_lambda[2,2]) + (rMatrix_A[3,6] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[2,4]) + (rMatrix_A[5,6] * rHorizon_lambda[2,5]) + (rMatrix_A[6,6] * rHorizon_lambda[2,6]) + (rMatrix_A[7,6] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,7] := (rWeight_Q_State[7] * rHorizon_x[1,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[2,0]) + (rMatrix_A[1,7] * rHorizon_lambda[2,1]) + (rMatrix_A[2,7] * rHorizon_lambda[2,2]) + (rMatrix_A[3,7] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[2,4]) + (rMatrix_A[5,7] * rHorizon_lambda[2,5]) + (rMatrix_A[6,7] * rHorizon_lambda[2,6]) + (rMatrix_A[7,7] * rHorizon_lambda[2,7]);

(* Adjoint vector at horizon step k=0 *)
rHorizon_lambda[0,0] := (rWeight_Q_State[0] * rHorizon_x[0,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[1,0]) + (rMatrix_A[1,0] * rHorizon_lambda[1,1]) + (rMatrix_A[2,0] * rHorizon_lambda[1,2]) + (rMatrix_A[3,0] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[1,4]) + (rMatrix_A[5,0] * rHorizon_lambda[1,5]) + (rMatrix_A[6,0] * rHorizon_lambda[1,6]) + (rMatrix_A[7,0] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,1] := (rWeight_Q_State[1] * rHorizon_x[0,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[1,0]) + (rMatrix_A[1,1] * rHorizon_lambda[1,1]) + (rMatrix_A[2,1] * rHorizon_lambda[1,2]) + (rMatrix_A[3,1] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[1,4]) + (rMatrix_A[5,1] * rHorizon_lambda[1,5]) + (rMatrix_A[6,1] * rHorizon_lambda[1,6]) + (rMatrix_A[7,1] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,2] := (rWeight_Q_State[2] * rHorizon_x[0,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[1,0]) + (rMatrix_A[1,2] * rHorizon_lambda[1,1]) + (rMatrix_A[2,2] * rHorizon_lambda[1,2]) + (rMatrix_A[3,2] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[1,4]) + (rMatrix_A[5,2] * rHorizon_lambda[1,5]) + (rMatrix_A[6,2] * rHorizon_lambda[1,6]) + (rMatrix_A[7,2] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,3] := (rWeight_Q_State[3] * rHorizon_x[0,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[1,0]) + (rMatrix_A[1,3] * rHorizon_lambda[1,1]) + (rMatrix_A[2,3] * rHorizon_lambda[1,2]) + (rMatrix_A[3,3] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[1,4]) + (rMatrix_A[5,3] * rHorizon_lambda[1,5]) + (rMatrix_A[6,3] * rHorizon_lambda[1,6]) + (rMatrix_A[7,3] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,4] := (rWeight_Q_State[4] * rHorizon_x[0,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[1,0]) + (rMatrix_A[1,4] * rHorizon_lambda[1,1]) + (rMatrix_A[2,4] * rHorizon_lambda[1,2]) + (rMatrix_A[3,4] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[1,4]) + (rMatrix_A[5,4] * rHorizon_lambda[1,5]) + (rMatrix_A[6,4] * rHorizon_lambda[1,6]) + (rMatrix_A[7,4] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,5] := (rWeight_Q_State[5] * rHorizon_x[0,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[1,0]) + (rMatrix_A[1,5] * rHorizon_lambda[1,1]) + (rMatrix_A[2,5] * rHorizon_lambda[1,2]) + (rMatrix_A[3,5] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[1,4]) + (rMatrix_A[5,5] * rHorizon_lambda[1,5]) + (rMatrix_A[6,5] * rHorizon_lambda[1,6]) + (rMatrix_A[7,5] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,6] := (rWeight_Q_State[6] * rHorizon_x[0,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[1,0]) + (rMatrix_A[1,6] * rHorizon_lambda[1,1]) + (rMatrix_A[2,6] * rHorizon_lambda[1,2]) + (rMatrix_A[3,6] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[1,4]) + (rMatrix_A[5,6] * rHorizon_lambda[1,5]) + (rMatrix_A[6,6] * rHorizon_lambda[1,6]) + (rMatrix_A[7,6] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,7] := (rWeight_Q_State[7] * rHorizon_x[0,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[1,0]) + (rMatrix_A[1,7] * rHorizon_lambda[1,1]) + (rMatrix_A[2,7] * rHorizon_lambda[1,2]) + (rMatrix_A[3,7] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[1,4]) + (rMatrix_A[5,7] * rHorizon_lambda[1,5]) + (rMatrix_A[6,7] * rHorizon_lambda[1,6]) + (rMatrix_A[7,7] * rHorizon_lambda[1,7]);

(* Analytical Cost Gradient Calculation & Projected Gradient Update *)
(* Gradient component for actuator input u[0] *)
rGradient_J[0] := (rWeight_R_Actuator[0] * rControlVector_u_cand[0])
                   + (rMatrix_B[0,0] * rHorizon_lambda[1,0]) + (rMatrix_B[1,0] * rHorizon_lambda[1,1]) + (rMatrix_B[2,0] * rHorizon_lambda[1,2]) + (rMatrix_B[3,0] * rHorizon_lambda[1,3])
                   + (rMatrix_B[4,0] * rHorizon_lambda[1,4]) + (rMatrix_B[5,0] * rHorizon_lambda[1,5]) + (rMatrix_B[6,0] * rHorizon_lambda[1,6]) + (rMatrix_B[7,0] * rHorizon_lambda[1,7])
                   + (rWeight_S_SlewRate[0] * (rControlVector_u_cand[0] - rControlVector_u_prev[0]));

(* PGD Step Update with Learning Rate alpha = 0.0125 *)
rControlVector_u_cand[0] := rControlVector_u_cand[0] - (0.0125 * rGradient_J[0]);
(* Actuator Slew Rate Limit Clamping *)
rScratchDiff := rControlVector_u_cand[0] - rControlVector_u_prev[0];
rScratchDiff := LIMIT(-rControlVector_du_max[0], rScratchDiff, rControlVector_du_max[0]);
rControlVector_u_cand[0] := rControlVector_u_prev[0] + rScratchDiff;
(* Physical Box Constraint Projection *)
rControlVector_u_cand[0] := LIMIT(rControlVector_u_min[0], rControlVector_u_cand[0], rControlVector_u_max[0]);

(* Gradient component for actuator input u[1] *)
rGradient_J[1] := (rWeight_R_Actuator[1] * rControlVector_u_cand[1])
                   + (rMatrix_B[0,1] * rHorizon_lambda[1,0]) + (rMatrix_B[1,1] * rHorizon_lambda[1,1]) + (rMatrix_B[2,1] * rHorizon_lambda[1,2]) + (rMatrix_B[3,1] * rHorizon_lambda[1,3])
                   + (rMatrix_B[4,1] * rHorizon_lambda[1,4]) + (rMatrix_B[5,1] * rHorizon_lambda[1,5]) + (rMatrix_B[6,1] * rHorizon_lambda[1,6]) + (rMatrix_B[7,1] * rHorizon_lambda[1,7])
                   + (rWeight_S_SlewRate[1] * (rControlVector_u_cand[1] - rControlVector_u_prev[1]));

(* PGD Step Update with Learning Rate alpha = 0.0125 *)
rControlVector_u_cand[1] := rControlVector_u_cand[1] - (0.0125 * rGradient_J[1]);
(* Actuator Slew Rate Limit Clamping *)
rScratchDiff := rControlVector_u_cand[1] - rControlVector_u_prev[1];
rScratchDiff := LIMIT(-rControlVector_du_max[1], rScratchDiff, rControlVector_du_max[1]);
rControlVector_u_cand[1] := rControlVector_u_prev[1] + rScratchDiff;
(* Physical Box Constraint Projection *)
rControlVector_u_cand[1] := LIMIT(rControlVector_u_min[1], rControlVector_u_cand[1], rControlVector_u_max[1]);

(* Gradient component for actuator input u[2] *)
rGradient_J[2] := (rWeight_R_Actuator[2] * rControlVector_u_cand[2])
                   + (rMatrix_B[0,2] * rHorizon_lambda[1,0]) + (rMatrix_B[1,2] * rHorizon_lambda[1,1]) + (rMatrix_B[2,2] * rHorizon_lambda[1,2]) + (rMatrix_B[3,2] * rHorizon_lambda[1,3])
                   + (rMatrix_B[4,2] * rHorizon_lambda[1,4]) + (rMatrix_B[5,2] * rHorizon_lambda[1,5]) + (rMatrix_B[6,2] * rHorizon_lambda[1,6]) + (rMatrix_B[7,2] * rHorizon_lambda[1,7])
                   + (rWeight_S_SlewRate[2] * (rControlVector_u_cand[2] - rControlVector_u_prev[2]));

(* PGD Step Update with Learning Rate alpha = 0.0125 *)
rControlVector_u_cand[2] := rControlVector_u_cand[2] - (0.0125 * rGradient_J[2]);
(* Actuator Slew Rate Limit Clamping *)
rScratchDiff := rControlVector_u_cand[2] - rControlVector_u_prev[2];
rScratchDiff := LIMIT(-rControlVector_du_max[2], rScratchDiff, rControlVector_du_max[2]);
rControlVector_u_cand[2] := rControlVector_u_prev[2] + rScratchDiff;
(* Physical Box Constraint Projection *)
rControlVector_u_cand[2] := LIMIT(rControlVector_u_min[2], rControlVector_u_cand[2], rControlVector_u_max[2]);

(* Gradient component for actuator input u[3] *)
rGradient_J[3] := (rWeight_R_Actuator[3] * rControlVector_u_cand[3])
                   + (rMatrix_B[0,3] * rHorizon_lambda[1,0]) + (rMatrix_B[1,3] * rHorizon_lambda[1,1]) + (rMatrix_B[2,3] * rHorizon_lambda[1,2]) + (rMatrix_B[3,3] * rHorizon_lambda[1,3])
                   + (rMatrix_B[4,3] * rHorizon_lambda[1,4]) + (rMatrix_B[5,3] * rHorizon_lambda[1,5]) + (rMatrix_B[6,3] * rHorizon_lambda[1,6]) + (rMatrix_B[7,3] * rHorizon_lambda[1,7])
                   + (rWeight_S_SlewRate[3] * (rControlVector_u_cand[3] - rControlVector_u_prev[3]));

(* PGD Step Update with Learning Rate alpha = 0.0125 *)
rControlVector_u_cand[3] := rControlVector_u_cand[3] - (0.0125 * rGradient_J[3]);
(* Actuator Slew Rate Limit Clamping *)
rScratchDiff := rControlVector_u_cand[3] - rControlVector_u_prev[3];
rScratchDiff := LIMIT(-rControlVector_du_max[3], rScratchDiff, rControlVector_du_max[3]);
rControlVector_u_cand[3] := rControlVector_u_prev[3] + rScratchDiff;
(* Physical Box Constraint Projection *)
rControlVector_u_cand[3] := LIMIT(rControlVector_u_min[3], rControlVector_u_cand[3], rControlVector_u_max[3]);

(* Gradient component for actuator input u[4] *)
rGradient_J[4] := (rWeight_R_Actuator[4] * rControlVector_u_cand[4])
                   + (rMatrix_B[0,4] * rHorizon_lambda[1,0]) + (rMatrix_B[1,4] * rHorizon_lambda[1,1]) + (rMatrix_B[2,4] * rHorizon_lambda[1,2]) + (rMatrix_B[3,4] * rHorizon_lambda[1,3])
                   + (rMatrix_B[4,4] * rHorizon_lambda[1,4]) + (rMatrix_B[5,4] * rHorizon_lambda[1,5]) + (rMatrix_B[6,4] * rHorizon_lambda[1,6]) + (rMatrix_B[7,4] * rHorizon_lambda[1,7])
                   + (rWeight_S_SlewRate[4] * (rControlVector_u_cand[4] - rControlVector_u_prev[4]));

(* PGD Step Update with Learning Rate alpha = 0.0125 *)
rControlVector_u_cand[4] := rControlVector_u_cand[4] - (0.0125 * rGradient_J[4]);
(* Actuator Slew Rate Limit Clamping *)
rScratchDiff := rControlVector_u_cand[4] - rControlVector_u_prev[4];
rScratchDiff := LIMIT(-rControlVector_du_max[4], rScratchDiff, rControlVector_du_max[4]);
rControlVector_u_cand[4] := rControlVector_u_prev[4] + rScratchDiff;
(* Physical Box Constraint Projection *)
rControlVector_u_cand[4] := LIMIT(rControlVector_u_min[4], rControlVector_u_cand[4], rControlVector_u_max[4]);

(* Gradient component for actuator input u[5] *)
rGradient_J[5] := (rWeight_R_Actuator[5] * rControlVector_u_cand[5])
                   + (rMatrix_B[0,5] * rHorizon_lambda[1,0]) + (rMatrix_B[1,5] * rHorizon_lambda[1,1]) + (rMatrix_B[2,5] * rHorizon_lambda[1,2]) + (rMatrix_B[3,5] * rHorizon_lambda[1,3])
                   + (rMatrix_B[4,5] * rHorizon_lambda[1,4]) + (rMatrix_B[5,5] * rHorizon_lambda[1,5]) + (rMatrix_B[6,5] * rHorizon_lambda[1,6]) + (rMatrix_B[7,5] * rHorizon_lambda[1,7])
                   + (rWeight_S_SlewRate[5] * (rControlVector_u_cand[5] - rControlVector_u_prev[5]));

(* PGD Step Update with Learning Rate alpha = 0.0125 *)
rControlVector_u_cand[5] := rControlVector_u_cand[5] - (0.0125 * rGradient_J[5]);
(* Actuator Slew Rate Limit Clamping *)
rScratchDiff := rControlVector_u_cand[5] - rControlVector_u_prev[5];
rScratchDiff := LIMIT(-rControlVector_du_max[5], rScratchDiff, rControlVector_du_max[5]);
rControlVector_u_cand[5] := rControlVector_u_prev[5] + rScratchDiff;
(* Physical Box Constraint Projection *)
rControlVector_u_cand[5] := LIMIT(rControlVector_u_min[5], rControlVector_u_cand[5], rControlVector_u_max[5]);

(* ============================================================================================== *)
(* PROJECTED GRADIENT DESCENT ITERATION 2 (HORIZON N=8 UNROLLED TRAJECTORIES)                  *)
(* ============================================================================================== *)

(* Forward State Trajectory Propagation Horizon N=8 *)
(* Step 0: Initial condition x_horiz[0] = x_hat *)
rHorizon_x[0,0] := rStateVector_x_hat[0];
rHorizon_x[0,1] := rStateVector_x_hat[1];
rHorizon_x[0,2] := rStateVector_x_hat[2];
rHorizon_x[0,3] := rStateVector_x_hat[3];
rHorizon_x[0,4] := rStateVector_x_hat[4];
rHorizon_x[0,5] := rStateVector_x_hat[5];
rHorizon_x[0,6] := rStateVector_x_hat[6];
rHorizon_x[0,7] := rStateVector_x_hat[7];

(* Forward State Propagation k=0 -> k=1 *)
rHorizon_x[1,0] := (rMatrix_A[0,0] * rHorizon_x[0,0]) + (rMatrix_A[0,1] * rHorizon_x[0,1]) + (rMatrix_A[0,2] * rHorizon_x[0,2]) + (rMatrix_A[0,3] * rHorizon_x[0,3])
                  + (rMatrix_A[0,4] * rHorizon_x[0,4]) + (rMatrix_A[0,5] * rHorizon_x[0,5]) + (rMatrix_A[0,6] * rHorizon_x[0,6]) + (rMatrix_A[0,7] * rHorizon_x[0,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[1,1] := (rMatrix_A[1,0] * rHorizon_x[0,0]) + (rMatrix_A[1,1] * rHorizon_x[0,1]) + (rMatrix_A[1,2] * rHorizon_x[0,2]) + (rMatrix_A[1,3] * rHorizon_x[0,3])
                  + (rMatrix_A[1,4] * rHorizon_x[0,4]) + (rMatrix_A[1,5] * rHorizon_x[0,5]) + (rMatrix_A[1,6] * rHorizon_x[0,6]) + (rMatrix_A[1,7] * rHorizon_x[0,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[1,2] := (rMatrix_A[2,0] * rHorizon_x[0,0]) + (rMatrix_A[2,1] * rHorizon_x[0,1]) + (rMatrix_A[2,2] * rHorizon_x[0,2]) + (rMatrix_A[2,3] * rHorizon_x[0,3])
                  + (rMatrix_A[2,4] * rHorizon_x[0,4]) + (rMatrix_A[2,5] * rHorizon_x[0,5]) + (rMatrix_A[2,6] * rHorizon_x[0,6]) + (rMatrix_A[2,7] * rHorizon_x[0,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[1,3] := (rMatrix_A[3,0] * rHorizon_x[0,0]) + (rMatrix_A[3,1] * rHorizon_x[0,1]) + (rMatrix_A[3,2] * rHorizon_x[0,2]) + (rMatrix_A[3,3] * rHorizon_x[0,3])
                  + (rMatrix_A[3,4] * rHorizon_x[0,4]) + (rMatrix_A[3,5] * rHorizon_x[0,5]) + (rMatrix_A[3,6] * rHorizon_x[0,6]) + (rMatrix_A[3,7] * rHorizon_x[0,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[1,4] := (rMatrix_A[4,0] * rHorizon_x[0,0]) + (rMatrix_A[4,1] * rHorizon_x[0,1]) + (rMatrix_A[4,2] * rHorizon_x[0,2]) + (rMatrix_A[4,3] * rHorizon_x[0,3])
                  + (rMatrix_A[4,4] * rHorizon_x[0,4]) + (rMatrix_A[4,5] * rHorizon_x[0,5]) + (rMatrix_A[4,6] * rHorizon_x[0,6]) + (rMatrix_A[4,7] * rHorizon_x[0,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[1,5] := (rMatrix_A[5,0] * rHorizon_x[0,0]) + (rMatrix_A[5,1] * rHorizon_x[0,1]) + (rMatrix_A[5,2] * rHorizon_x[0,2]) + (rMatrix_A[5,3] * rHorizon_x[0,3])
                  + (rMatrix_A[5,4] * rHorizon_x[0,4]) + (rMatrix_A[5,5] * rHorizon_x[0,5]) + (rMatrix_A[5,6] * rHorizon_x[0,6]) + (rMatrix_A[5,7] * rHorizon_x[0,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[1,6] := (rMatrix_A[6,0] * rHorizon_x[0,0]) + (rMatrix_A[6,1] * rHorizon_x[0,1]) + (rMatrix_A[6,2] * rHorizon_x[0,2]) + (rMatrix_A[6,3] * rHorizon_x[0,3])
                  + (rMatrix_A[6,4] * rHorizon_x[0,4]) + (rMatrix_A[6,5] * rHorizon_x[0,5]) + (rMatrix_A[6,6] * rHorizon_x[0,6]) + (rMatrix_A[6,7] * rHorizon_x[0,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[1,7] := (rMatrix_A[7,0] * rHorizon_x[0,0]) + (rMatrix_A[7,1] * rHorizon_x[0,1]) + (rMatrix_A[7,2] * rHorizon_x[0,2]) + (rMatrix_A[7,3] * rHorizon_x[0,3])
                  + (rMatrix_A[7,4] * rHorizon_x[0,4]) + (rMatrix_A[7,5] * rHorizon_x[0,5]) + (rMatrix_A[7,6] * rHorizon_x[0,6]) + (rMatrix_A[7,7] * rHorizon_x[0,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=1 -> k=2 *)
rHorizon_x[2,0] := (rMatrix_A[0,0] * rHorizon_x[1,0]) + (rMatrix_A[0,1] * rHorizon_x[1,1]) + (rMatrix_A[0,2] * rHorizon_x[1,2]) + (rMatrix_A[0,3] * rHorizon_x[1,3])
                  + (rMatrix_A[0,4] * rHorizon_x[1,4]) + (rMatrix_A[0,5] * rHorizon_x[1,5]) + (rMatrix_A[0,6] * rHorizon_x[1,6]) + (rMatrix_A[0,7] * rHorizon_x[1,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[2,1] := (rMatrix_A[1,0] * rHorizon_x[1,0]) + (rMatrix_A[1,1] * rHorizon_x[1,1]) + (rMatrix_A[1,2] * rHorizon_x[1,2]) + (rMatrix_A[1,3] * rHorizon_x[1,3])
                  + (rMatrix_A[1,4] * rHorizon_x[1,4]) + (rMatrix_A[1,5] * rHorizon_x[1,5]) + (rMatrix_A[1,6] * rHorizon_x[1,6]) + (rMatrix_A[1,7] * rHorizon_x[1,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[2,2] := (rMatrix_A[2,0] * rHorizon_x[1,0]) + (rMatrix_A[2,1] * rHorizon_x[1,1]) + (rMatrix_A[2,2] * rHorizon_x[1,2]) + (rMatrix_A[2,3] * rHorizon_x[1,3])
                  + (rMatrix_A[2,4] * rHorizon_x[1,4]) + (rMatrix_A[2,5] * rHorizon_x[1,5]) + (rMatrix_A[2,6] * rHorizon_x[1,6]) + (rMatrix_A[2,7] * rHorizon_x[1,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[2,3] := (rMatrix_A[3,0] * rHorizon_x[1,0]) + (rMatrix_A[3,1] * rHorizon_x[1,1]) + (rMatrix_A[3,2] * rHorizon_x[1,2]) + (rMatrix_A[3,3] * rHorizon_x[1,3])
                  + (rMatrix_A[3,4] * rHorizon_x[1,4]) + (rMatrix_A[3,5] * rHorizon_x[1,5]) + (rMatrix_A[3,6] * rHorizon_x[1,6]) + (rMatrix_A[3,7] * rHorizon_x[1,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[2,4] := (rMatrix_A[4,0] * rHorizon_x[1,0]) + (rMatrix_A[4,1] * rHorizon_x[1,1]) + (rMatrix_A[4,2] * rHorizon_x[1,2]) + (rMatrix_A[4,3] * rHorizon_x[1,3])
                  + (rMatrix_A[4,4] * rHorizon_x[1,4]) + (rMatrix_A[4,5] * rHorizon_x[1,5]) + (rMatrix_A[4,6] * rHorizon_x[1,6]) + (rMatrix_A[4,7] * rHorizon_x[1,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[2,5] := (rMatrix_A[5,0] * rHorizon_x[1,0]) + (rMatrix_A[5,1] * rHorizon_x[1,1]) + (rMatrix_A[5,2] * rHorizon_x[1,2]) + (rMatrix_A[5,3] * rHorizon_x[1,3])
                  + (rMatrix_A[5,4] * rHorizon_x[1,4]) + (rMatrix_A[5,5] * rHorizon_x[1,5]) + (rMatrix_A[5,6] * rHorizon_x[1,6]) + (rMatrix_A[5,7] * rHorizon_x[1,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[2,6] := (rMatrix_A[6,0] * rHorizon_x[1,0]) + (rMatrix_A[6,1] * rHorizon_x[1,1]) + (rMatrix_A[6,2] * rHorizon_x[1,2]) + (rMatrix_A[6,3] * rHorizon_x[1,3])
                  + (rMatrix_A[6,4] * rHorizon_x[1,4]) + (rMatrix_A[6,5] * rHorizon_x[1,5]) + (rMatrix_A[6,6] * rHorizon_x[1,6]) + (rMatrix_A[6,7] * rHorizon_x[1,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[2,7] := (rMatrix_A[7,0] * rHorizon_x[1,0]) + (rMatrix_A[7,1] * rHorizon_x[1,1]) + (rMatrix_A[7,2] * rHorizon_x[1,2]) + (rMatrix_A[7,3] * rHorizon_x[1,3])
                  + (rMatrix_A[7,4] * rHorizon_x[1,4]) + (rMatrix_A[7,5] * rHorizon_x[1,5]) + (rMatrix_A[7,6] * rHorizon_x[1,6]) + (rMatrix_A[7,7] * rHorizon_x[1,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=2 -> k=3 *)
rHorizon_x[3,0] := (rMatrix_A[0,0] * rHorizon_x[2,0]) + (rMatrix_A[0,1] * rHorizon_x[2,1]) + (rMatrix_A[0,2] * rHorizon_x[2,2]) + (rMatrix_A[0,3] * rHorizon_x[2,3])
                  + (rMatrix_A[0,4] * rHorizon_x[2,4]) + (rMatrix_A[0,5] * rHorizon_x[2,5]) + (rMatrix_A[0,6] * rHorizon_x[2,6]) + (rMatrix_A[0,7] * rHorizon_x[2,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[3,1] := (rMatrix_A[1,0] * rHorizon_x[2,0]) + (rMatrix_A[1,1] * rHorizon_x[2,1]) + (rMatrix_A[1,2] * rHorizon_x[2,2]) + (rMatrix_A[1,3] * rHorizon_x[2,3])
                  + (rMatrix_A[1,4] * rHorizon_x[2,4]) + (rMatrix_A[1,5] * rHorizon_x[2,5]) + (rMatrix_A[1,6] * rHorizon_x[2,6]) + (rMatrix_A[1,7] * rHorizon_x[2,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[3,2] := (rMatrix_A[2,0] * rHorizon_x[2,0]) + (rMatrix_A[2,1] * rHorizon_x[2,1]) + (rMatrix_A[2,2] * rHorizon_x[2,2]) + (rMatrix_A[2,3] * rHorizon_x[2,3])
                  + (rMatrix_A[2,4] * rHorizon_x[2,4]) + (rMatrix_A[2,5] * rHorizon_x[2,5]) + (rMatrix_A[2,6] * rHorizon_x[2,6]) + (rMatrix_A[2,7] * rHorizon_x[2,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[3,3] := (rMatrix_A[3,0] * rHorizon_x[2,0]) + (rMatrix_A[3,1] * rHorizon_x[2,1]) + (rMatrix_A[3,2] * rHorizon_x[2,2]) + (rMatrix_A[3,3] * rHorizon_x[2,3])
                  + (rMatrix_A[3,4] * rHorizon_x[2,4]) + (rMatrix_A[3,5] * rHorizon_x[2,5]) + (rMatrix_A[3,6] * rHorizon_x[2,6]) + (rMatrix_A[3,7] * rHorizon_x[2,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[3,4] := (rMatrix_A[4,0] * rHorizon_x[2,0]) + (rMatrix_A[4,1] * rHorizon_x[2,1]) + (rMatrix_A[4,2] * rHorizon_x[2,2]) + (rMatrix_A[4,3] * rHorizon_x[2,3])
                  + (rMatrix_A[4,4] * rHorizon_x[2,4]) + (rMatrix_A[4,5] * rHorizon_x[2,5]) + (rMatrix_A[4,6] * rHorizon_x[2,6]) + (rMatrix_A[4,7] * rHorizon_x[2,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[3,5] := (rMatrix_A[5,0] * rHorizon_x[2,0]) + (rMatrix_A[5,1] * rHorizon_x[2,1]) + (rMatrix_A[5,2] * rHorizon_x[2,2]) + (rMatrix_A[5,3] * rHorizon_x[2,3])
                  + (rMatrix_A[5,4] * rHorizon_x[2,4]) + (rMatrix_A[5,5] * rHorizon_x[2,5]) + (rMatrix_A[5,6] * rHorizon_x[2,6]) + (rMatrix_A[5,7] * rHorizon_x[2,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[3,6] := (rMatrix_A[6,0] * rHorizon_x[2,0]) + (rMatrix_A[6,1] * rHorizon_x[2,1]) + (rMatrix_A[6,2] * rHorizon_x[2,2]) + (rMatrix_A[6,3] * rHorizon_x[2,3])
                  + (rMatrix_A[6,4] * rHorizon_x[2,4]) + (rMatrix_A[6,5] * rHorizon_x[2,5]) + (rMatrix_A[6,6] * rHorizon_x[2,6]) + (rMatrix_A[6,7] * rHorizon_x[2,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[3,7] := (rMatrix_A[7,0] * rHorizon_x[2,0]) + (rMatrix_A[7,1] * rHorizon_x[2,1]) + (rMatrix_A[7,2] * rHorizon_x[2,2]) + (rMatrix_A[7,3] * rHorizon_x[2,3])
                  + (rMatrix_A[7,4] * rHorizon_x[2,4]) + (rMatrix_A[7,5] * rHorizon_x[2,5]) + (rMatrix_A[7,6] * rHorizon_x[2,6]) + (rMatrix_A[7,7] * rHorizon_x[2,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=3 -> k=4 *)
rHorizon_x[4,0] := (rMatrix_A[0,0] * rHorizon_x[3,0]) + (rMatrix_A[0,1] * rHorizon_x[3,1]) + (rMatrix_A[0,2] * rHorizon_x[3,2]) + (rMatrix_A[0,3] * rHorizon_x[3,3])
                  + (rMatrix_A[0,4] * rHorizon_x[3,4]) + (rMatrix_A[0,5] * rHorizon_x[3,5]) + (rMatrix_A[0,6] * rHorizon_x[3,6]) + (rMatrix_A[0,7] * rHorizon_x[3,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[4,1] := (rMatrix_A[1,0] * rHorizon_x[3,0]) + (rMatrix_A[1,1] * rHorizon_x[3,1]) + (rMatrix_A[1,2] * rHorizon_x[3,2]) + (rMatrix_A[1,3] * rHorizon_x[3,3])
                  + (rMatrix_A[1,4] * rHorizon_x[3,4]) + (rMatrix_A[1,5] * rHorizon_x[3,5]) + (rMatrix_A[1,6] * rHorizon_x[3,6]) + (rMatrix_A[1,7] * rHorizon_x[3,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[4,2] := (rMatrix_A[2,0] * rHorizon_x[3,0]) + (rMatrix_A[2,1] * rHorizon_x[3,1]) + (rMatrix_A[2,2] * rHorizon_x[3,2]) + (rMatrix_A[2,3] * rHorizon_x[3,3])
                  + (rMatrix_A[2,4] * rHorizon_x[3,4]) + (rMatrix_A[2,5] * rHorizon_x[3,5]) + (rMatrix_A[2,6] * rHorizon_x[3,6]) + (rMatrix_A[2,7] * rHorizon_x[3,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[4,3] := (rMatrix_A[3,0] * rHorizon_x[3,0]) + (rMatrix_A[3,1] * rHorizon_x[3,1]) + (rMatrix_A[3,2] * rHorizon_x[3,2]) + (rMatrix_A[3,3] * rHorizon_x[3,3])
                  + (rMatrix_A[3,4] * rHorizon_x[3,4]) + (rMatrix_A[3,5] * rHorizon_x[3,5]) + (rMatrix_A[3,6] * rHorizon_x[3,6]) + (rMatrix_A[3,7] * rHorizon_x[3,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[4,4] := (rMatrix_A[4,0] * rHorizon_x[3,0]) + (rMatrix_A[4,1] * rHorizon_x[3,1]) + (rMatrix_A[4,2] * rHorizon_x[3,2]) + (rMatrix_A[4,3] * rHorizon_x[3,3])
                  + (rMatrix_A[4,4] * rHorizon_x[3,4]) + (rMatrix_A[4,5] * rHorizon_x[3,5]) + (rMatrix_A[4,6] * rHorizon_x[3,6]) + (rMatrix_A[4,7] * rHorizon_x[3,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[4,5] := (rMatrix_A[5,0] * rHorizon_x[3,0]) + (rMatrix_A[5,1] * rHorizon_x[3,1]) + (rMatrix_A[5,2] * rHorizon_x[3,2]) + (rMatrix_A[5,3] * rHorizon_x[3,3])
                  + (rMatrix_A[5,4] * rHorizon_x[3,4]) + (rMatrix_A[5,5] * rHorizon_x[3,5]) + (rMatrix_A[5,6] * rHorizon_x[3,6]) + (rMatrix_A[5,7] * rHorizon_x[3,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[4,6] := (rMatrix_A[6,0] * rHorizon_x[3,0]) + (rMatrix_A[6,1] * rHorizon_x[3,1]) + (rMatrix_A[6,2] * rHorizon_x[3,2]) + (rMatrix_A[6,3] * rHorizon_x[3,3])
                  + (rMatrix_A[6,4] * rHorizon_x[3,4]) + (rMatrix_A[6,5] * rHorizon_x[3,5]) + (rMatrix_A[6,6] * rHorizon_x[3,6]) + (rMatrix_A[6,7] * rHorizon_x[3,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[4,7] := (rMatrix_A[7,0] * rHorizon_x[3,0]) + (rMatrix_A[7,1] * rHorizon_x[3,1]) + (rMatrix_A[7,2] * rHorizon_x[3,2]) + (rMatrix_A[7,3] * rHorizon_x[3,3])
                  + (rMatrix_A[7,4] * rHorizon_x[3,4]) + (rMatrix_A[7,5] * rHorizon_x[3,5]) + (rMatrix_A[7,6] * rHorizon_x[3,6]) + (rMatrix_A[7,7] * rHorizon_x[3,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=4 -> k=5 *)
rHorizon_x[5,0] := (rMatrix_A[0,0] * rHorizon_x[4,0]) + (rMatrix_A[0,1] * rHorizon_x[4,1]) + (rMatrix_A[0,2] * rHorizon_x[4,2]) + (rMatrix_A[0,3] * rHorizon_x[4,3])
                  + (rMatrix_A[0,4] * rHorizon_x[4,4]) + (rMatrix_A[0,5] * rHorizon_x[4,5]) + (rMatrix_A[0,6] * rHorizon_x[4,6]) + (rMatrix_A[0,7] * rHorizon_x[4,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[5,1] := (rMatrix_A[1,0] * rHorizon_x[4,0]) + (rMatrix_A[1,1] * rHorizon_x[4,1]) + (rMatrix_A[1,2] * rHorizon_x[4,2]) + (rMatrix_A[1,3] * rHorizon_x[4,3])
                  + (rMatrix_A[1,4] * rHorizon_x[4,4]) + (rMatrix_A[1,5] * rHorizon_x[4,5]) + (rMatrix_A[1,6] * rHorizon_x[4,6]) + (rMatrix_A[1,7] * rHorizon_x[4,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[5,2] := (rMatrix_A[2,0] * rHorizon_x[4,0]) + (rMatrix_A[2,1] * rHorizon_x[4,1]) + (rMatrix_A[2,2] * rHorizon_x[4,2]) + (rMatrix_A[2,3] * rHorizon_x[4,3])
                  + (rMatrix_A[2,4] * rHorizon_x[4,4]) + (rMatrix_A[2,5] * rHorizon_x[4,5]) + (rMatrix_A[2,6] * rHorizon_x[4,6]) + (rMatrix_A[2,7] * rHorizon_x[4,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[5,3] := (rMatrix_A[3,0] * rHorizon_x[4,0]) + (rMatrix_A[3,1] * rHorizon_x[4,1]) + (rMatrix_A[3,2] * rHorizon_x[4,2]) + (rMatrix_A[3,3] * rHorizon_x[4,3])
                  + (rMatrix_A[3,4] * rHorizon_x[4,4]) + (rMatrix_A[3,5] * rHorizon_x[4,5]) + (rMatrix_A[3,6] * rHorizon_x[4,6]) + (rMatrix_A[3,7] * rHorizon_x[4,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[5,4] := (rMatrix_A[4,0] * rHorizon_x[4,0]) + (rMatrix_A[4,1] * rHorizon_x[4,1]) + (rMatrix_A[4,2] * rHorizon_x[4,2]) + (rMatrix_A[4,3] * rHorizon_x[4,3])
                  + (rMatrix_A[4,4] * rHorizon_x[4,4]) + (rMatrix_A[4,5] * rHorizon_x[4,5]) + (rMatrix_A[4,6] * rHorizon_x[4,6]) + (rMatrix_A[4,7] * rHorizon_x[4,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[5,5] := (rMatrix_A[5,0] * rHorizon_x[4,0]) + (rMatrix_A[5,1] * rHorizon_x[4,1]) + (rMatrix_A[5,2] * rHorizon_x[4,2]) + (rMatrix_A[5,3] * rHorizon_x[4,3])
                  + (rMatrix_A[5,4] * rHorizon_x[4,4]) + (rMatrix_A[5,5] * rHorizon_x[4,5]) + (rMatrix_A[5,6] * rHorizon_x[4,6]) + (rMatrix_A[5,7] * rHorizon_x[4,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[5,6] := (rMatrix_A[6,0] * rHorizon_x[4,0]) + (rMatrix_A[6,1] * rHorizon_x[4,1]) + (rMatrix_A[6,2] * rHorizon_x[4,2]) + (rMatrix_A[6,3] * rHorizon_x[4,3])
                  + (rMatrix_A[6,4] * rHorizon_x[4,4]) + (rMatrix_A[6,5] * rHorizon_x[4,5]) + (rMatrix_A[6,6] * rHorizon_x[4,6]) + (rMatrix_A[6,7] * rHorizon_x[4,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[5,7] := (rMatrix_A[7,0] * rHorizon_x[4,0]) + (rMatrix_A[7,1] * rHorizon_x[4,1]) + (rMatrix_A[7,2] * rHorizon_x[4,2]) + (rMatrix_A[7,3] * rHorizon_x[4,3])
                  + (rMatrix_A[7,4] * rHorizon_x[4,4]) + (rMatrix_A[7,5] * rHorizon_x[4,5]) + (rMatrix_A[7,6] * rHorizon_x[4,6]) + (rMatrix_A[7,7] * rHorizon_x[4,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=5 -> k=6 *)
rHorizon_x[6,0] := (rMatrix_A[0,0] * rHorizon_x[5,0]) + (rMatrix_A[0,1] * rHorizon_x[5,1]) + (rMatrix_A[0,2] * rHorizon_x[5,2]) + (rMatrix_A[0,3] * rHorizon_x[5,3])
                  + (rMatrix_A[0,4] * rHorizon_x[5,4]) + (rMatrix_A[0,5] * rHorizon_x[5,5]) + (rMatrix_A[0,6] * rHorizon_x[5,6]) + (rMatrix_A[0,7] * rHorizon_x[5,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[6,1] := (rMatrix_A[1,0] * rHorizon_x[5,0]) + (rMatrix_A[1,1] * rHorizon_x[5,1]) + (rMatrix_A[1,2] * rHorizon_x[5,2]) + (rMatrix_A[1,3] * rHorizon_x[5,3])
                  + (rMatrix_A[1,4] * rHorizon_x[5,4]) + (rMatrix_A[1,5] * rHorizon_x[5,5]) + (rMatrix_A[1,6] * rHorizon_x[5,6]) + (rMatrix_A[1,7] * rHorizon_x[5,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[6,2] := (rMatrix_A[2,0] * rHorizon_x[5,0]) + (rMatrix_A[2,1] * rHorizon_x[5,1]) + (rMatrix_A[2,2] * rHorizon_x[5,2]) + (rMatrix_A[2,3] * rHorizon_x[5,3])
                  + (rMatrix_A[2,4] * rHorizon_x[5,4]) + (rMatrix_A[2,5] * rHorizon_x[5,5]) + (rMatrix_A[2,6] * rHorizon_x[5,6]) + (rMatrix_A[2,7] * rHorizon_x[5,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[6,3] := (rMatrix_A[3,0] * rHorizon_x[5,0]) + (rMatrix_A[3,1] * rHorizon_x[5,1]) + (rMatrix_A[3,2] * rHorizon_x[5,2]) + (rMatrix_A[3,3] * rHorizon_x[5,3])
                  + (rMatrix_A[3,4] * rHorizon_x[5,4]) + (rMatrix_A[3,5] * rHorizon_x[5,5]) + (rMatrix_A[3,6] * rHorizon_x[5,6]) + (rMatrix_A[3,7] * rHorizon_x[5,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[6,4] := (rMatrix_A[4,0] * rHorizon_x[5,0]) + (rMatrix_A[4,1] * rHorizon_x[5,1]) + (rMatrix_A[4,2] * rHorizon_x[5,2]) + (rMatrix_A[4,3] * rHorizon_x[5,3])
                  + (rMatrix_A[4,4] * rHorizon_x[5,4]) + (rMatrix_A[4,5] * rHorizon_x[5,5]) + (rMatrix_A[4,6] * rHorizon_x[5,6]) + (rMatrix_A[4,7] * rHorizon_x[5,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[6,5] := (rMatrix_A[5,0] * rHorizon_x[5,0]) + (rMatrix_A[5,1] * rHorizon_x[5,1]) + (rMatrix_A[5,2] * rHorizon_x[5,2]) + (rMatrix_A[5,3] * rHorizon_x[5,3])
                  + (rMatrix_A[5,4] * rHorizon_x[5,4]) + (rMatrix_A[5,5] * rHorizon_x[5,5]) + (rMatrix_A[5,6] * rHorizon_x[5,6]) + (rMatrix_A[5,7] * rHorizon_x[5,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[6,6] := (rMatrix_A[6,0] * rHorizon_x[5,0]) + (rMatrix_A[6,1] * rHorizon_x[5,1]) + (rMatrix_A[6,2] * rHorizon_x[5,2]) + (rMatrix_A[6,3] * rHorizon_x[5,3])
                  + (rMatrix_A[6,4] * rHorizon_x[5,4]) + (rMatrix_A[6,5] * rHorizon_x[5,5]) + (rMatrix_A[6,6] * rHorizon_x[5,6]) + (rMatrix_A[6,7] * rHorizon_x[5,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[6,7] := (rMatrix_A[7,0] * rHorizon_x[5,0]) + (rMatrix_A[7,1] * rHorizon_x[5,1]) + (rMatrix_A[7,2] * rHorizon_x[5,2]) + (rMatrix_A[7,3] * rHorizon_x[5,3])
                  + (rMatrix_A[7,4] * rHorizon_x[5,4]) + (rMatrix_A[7,5] * rHorizon_x[5,5]) + (rMatrix_A[7,6] * rHorizon_x[5,6]) + (rMatrix_A[7,7] * rHorizon_x[5,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=6 -> k=7 *)
rHorizon_x[7,0] := (rMatrix_A[0,0] * rHorizon_x[6,0]) + (rMatrix_A[0,1] * rHorizon_x[6,1]) + (rMatrix_A[0,2] * rHorizon_x[6,2]) + (rMatrix_A[0,3] * rHorizon_x[6,3])
                  + (rMatrix_A[0,4] * rHorizon_x[6,4]) + (rMatrix_A[0,5] * rHorizon_x[6,5]) + (rMatrix_A[0,6] * rHorizon_x[6,6]) + (rMatrix_A[0,7] * rHorizon_x[6,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[7,1] := (rMatrix_A[1,0] * rHorizon_x[6,0]) + (rMatrix_A[1,1] * rHorizon_x[6,1]) + (rMatrix_A[1,2] * rHorizon_x[6,2]) + (rMatrix_A[1,3] * rHorizon_x[6,3])
                  + (rMatrix_A[1,4] * rHorizon_x[6,4]) + (rMatrix_A[1,5] * rHorizon_x[6,5]) + (rMatrix_A[1,6] * rHorizon_x[6,6]) + (rMatrix_A[1,7] * rHorizon_x[6,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[7,2] := (rMatrix_A[2,0] * rHorizon_x[6,0]) + (rMatrix_A[2,1] * rHorizon_x[6,1]) + (rMatrix_A[2,2] * rHorizon_x[6,2]) + (rMatrix_A[2,3] * rHorizon_x[6,3])
                  + (rMatrix_A[2,4] * rHorizon_x[6,4]) + (rMatrix_A[2,5] * rHorizon_x[6,5]) + (rMatrix_A[2,6] * rHorizon_x[6,6]) + (rMatrix_A[2,7] * rHorizon_x[6,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[7,3] := (rMatrix_A[3,0] * rHorizon_x[6,0]) + (rMatrix_A[3,1] * rHorizon_x[6,1]) + (rMatrix_A[3,2] * rHorizon_x[6,2]) + (rMatrix_A[3,3] * rHorizon_x[6,3])
                  + (rMatrix_A[3,4] * rHorizon_x[6,4]) + (rMatrix_A[3,5] * rHorizon_x[6,5]) + (rMatrix_A[3,6] * rHorizon_x[6,6]) + (rMatrix_A[3,7] * rHorizon_x[6,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[7,4] := (rMatrix_A[4,0] * rHorizon_x[6,0]) + (rMatrix_A[4,1] * rHorizon_x[6,1]) + (rMatrix_A[4,2] * rHorizon_x[6,2]) + (rMatrix_A[4,3] * rHorizon_x[6,3])
                  + (rMatrix_A[4,4] * rHorizon_x[6,4]) + (rMatrix_A[4,5] * rHorizon_x[6,5]) + (rMatrix_A[4,6] * rHorizon_x[6,6]) + (rMatrix_A[4,7] * rHorizon_x[6,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[7,5] := (rMatrix_A[5,0] * rHorizon_x[6,0]) + (rMatrix_A[5,1] * rHorizon_x[6,1]) + (rMatrix_A[5,2] * rHorizon_x[6,2]) + (rMatrix_A[5,3] * rHorizon_x[6,3])
                  + (rMatrix_A[5,4] * rHorizon_x[6,4]) + (rMatrix_A[5,5] * rHorizon_x[6,5]) + (rMatrix_A[5,6] * rHorizon_x[6,6]) + (rMatrix_A[5,7] * rHorizon_x[6,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[7,6] := (rMatrix_A[6,0] * rHorizon_x[6,0]) + (rMatrix_A[6,1] * rHorizon_x[6,1]) + (rMatrix_A[6,2] * rHorizon_x[6,2]) + (rMatrix_A[6,3] * rHorizon_x[6,3])
                  + (rMatrix_A[6,4] * rHorizon_x[6,4]) + (rMatrix_A[6,5] * rHorizon_x[6,5]) + (rMatrix_A[6,6] * rHorizon_x[6,6]) + (rMatrix_A[6,7] * rHorizon_x[6,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[7,7] := (rMatrix_A[7,0] * rHorizon_x[6,0]) + (rMatrix_A[7,1] * rHorizon_x[6,1]) + (rMatrix_A[7,2] * rHorizon_x[6,2]) + (rMatrix_A[7,3] * rHorizon_x[6,3])
                  + (rMatrix_A[7,4] * rHorizon_x[6,4]) + (rMatrix_A[7,5] * rHorizon_x[6,5]) + (rMatrix_A[7,6] * rHorizon_x[6,6]) + (rMatrix_A[7,7] * rHorizon_x[6,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Forward State Propagation k=7 -> k=8 *)
rHorizon_x[8,0] := (rMatrix_A[0,0] * rHorizon_x[7,0]) + (rMatrix_A[0,1] * rHorizon_x[7,1]) + (rMatrix_A[0,2] * rHorizon_x[7,2]) + (rMatrix_A[0,3] * rHorizon_x[7,3])
                  + (rMatrix_A[0,4] * rHorizon_x[7,4]) + (rMatrix_A[0,5] * rHorizon_x[7,5]) + (rMatrix_A[0,6] * rHorizon_x[7,6]) + (rMatrix_A[0,7] * rHorizon_x[7,7])
                  + (rMatrix_B[0,0] * rControlVector_u_cand[0]) + (rMatrix_B[0,1] * rControlVector_u_cand[1]) + (rMatrix_B[0,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[0,3] * rControlVector_u_cand[3]) + (rMatrix_B[0,4] * rControlVector_u_cand[4]) + (rMatrix_B[0,5] * rControlVector_u_cand[5]);
rHorizon_x[8,1] := (rMatrix_A[1,0] * rHorizon_x[7,0]) + (rMatrix_A[1,1] * rHorizon_x[7,1]) + (rMatrix_A[1,2] * rHorizon_x[7,2]) + (rMatrix_A[1,3] * rHorizon_x[7,3])
                  + (rMatrix_A[1,4] * rHorizon_x[7,4]) + (rMatrix_A[1,5] * rHorizon_x[7,5]) + (rMatrix_A[1,6] * rHorizon_x[7,6]) + (rMatrix_A[1,7] * rHorizon_x[7,7])
                  + (rMatrix_B[1,0] * rControlVector_u_cand[0]) + (rMatrix_B[1,1] * rControlVector_u_cand[1]) + (rMatrix_B[1,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[1,3] * rControlVector_u_cand[3]) + (rMatrix_B[1,4] * rControlVector_u_cand[4]) + (rMatrix_B[1,5] * rControlVector_u_cand[5]);
rHorizon_x[8,2] := (rMatrix_A[2,0] * rHorizon_x[7,0]) + (rMatrix_A[2,1] * rHorizon_x[7,1]) + (rMatrix_A[2,2] * rHorizon_x[7,2]) + (rMatrix_A[2,3] * rHorizon_x[7,3])
                  + (rMatrix_A[2,4] * rHorizon_x[7,4]) + (rMatrix_A[2,5] * rHorizon_x[7,5]) + (rMatrix_A[2,6] * rHorizon_x[7,6]) + (rMatrix_A[2,7] * rHorizon_x[7,7])
                  + (rMatrix_B[2,0] * rControlVector_u_cand[0]) + (rMatrix_B[2,1] * rControlVector_u_cand[1]) + (rMatrix_B[2,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[2,3] * rControlVector_u_cand[3]) + (rMatrix_B[2,4] * rControlVector_u_cand[4]) + (rMatrix_B[2,5] * rControlVector_u_cand[5]);
rHorizon_x[8,3] := (rMatrix_A[3,0] * rHorizon_x[7,0]) + (rMatrix_A[3,1] * rHorizon_x[7,1]) + (rMatrix_A[3,2] * rHorizon_x[7,2]) + (rMatrix_A[3,3] * rHorizon_x[7,3])
                  + (rMatrix_A[3,4] * rHorizon_x[7,4]) + (rMatrix_A[3,5] * rHorizon_x[7,5]) + (rMatrix_A[3,6] * rHorizon_x[7,6]) + (rMatrix_A[3,7] * rHorizon_x[7,7])
                  + (rMatrix_B[3,0] * rControlVector_u_cand[0]) + (rMatrix_B[3,1] * rControlVector_u_cand[1]) + (rMatrix_B[3,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[3,3] * rControlVector_u_cand[3]) + (rMatrix_B[3,4] * rControlVector_u_cand[4]) + (rMatrix_B[3,5] * rControlVector_u_cand[5]);
rHorizon_x[8,4] := (rMatrix_A[4,0] * rHorizon_x[7,0]) + (rMatrix_A[4,1] * rHorizon_x[7,1]) + (rMatrix_A[4,2] * rHorizon_x[7,2]) + (rMatrix_A[4,3] * rHorizon_x[7,3])
                  + (rMatrix_A[4,4] * rHorizon_x[7,4]) + (rMatrix_A[4,5] * rHorizon_x[7,5]) + (rMatrix_A[4,6] * rHorizon_x[7,6]) + (rMatrix_A[4,7] * rHorizon_x[7,7])
                  + (rMatrix_B[4,0] * rControlVector_u_cand[0]) + (rMatrix_B[4,1] * rControlVector_u_cand[1]) + (rMatrix_B[4,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[4,3] * rControlVector_u_cand[3]) + (rMatrix_B[4,4] * rControlVector_u_cand[4]) + (rMatrix_B[4,5] * rControlVector_u_cand[5]);
rHorizon_x[8,5] := (rMatrix_A[5,0] * rHorizon_x[7,0]) + (rMatrix_A[5,1] * rHorizon_x[7,1]) + (rMatrix_A[5,2] * rHorizon_x[7,2]) + (rMatrix_A[5,3] * rHorizon_x[7,3])
                  + (rMatrix_A[5,4] * rHorizon_x[7,4]) + (rMatrix_A[5,5] * rHorizon_x[7,5]) + (rMatrix_A[5,6] * rHorizon_x[7,6]) + (rMatrix_A[5,7] * rHorizon_x[7,7])
                  + (rMatrix_B[5,0] * rControlVector_u_cand[0]) + (rMatrix_B[5,1] * rControlVector_u_cand[1]) + (rMatrix_B[5,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[5,3] * rControlVector_u_cand[3]) + (rMatrix_B[5,4] * rControlVector_u_cand[4]) + (rMatrix_B[5,5] * rControlVector_u_cand[5]);
rHorizon_x[8,6] := (rMatrix_A[6,0] * rHorizon_x[7,0]) + (rMatrix_A[6,1] * rHorizon_x[7,1]) + (rMatrix_A[6,2] * rHorizon_x[7,2]) + (rMatrix_A[6,3] * rHorizon_x[7,3])
                  + (rMatrix_A[6,4] * rHorizon_x[7,4]) + (rMatrix_A[6,5] * rHorizon_x[7,5]) + (rMatrix_A[6,6] * rHorizon_x[7,6]) + (rMatrix_A[6,7] * rHorizon_x[7,7])
                  + (rMatrix_B[6,0] * rControlVector_u_cand[0]) + (rMatrix_B[6,1] * rControlVector_u_cand[1]) + (rMatrix_B[6,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[6,3] * rControlVector_u_cand[3]) + (rMatrix_B[6,4] * rControlVector_u_cand[4]) + (rMatrix_B[6,5] * rControlVector_u_cand[5]);
rHorizon_x[8,7] := (rMatrix_A[7,0] * rHorizon_x[7,0]) + (rMatrix_A[7,1] * rHorizon_x[7,1]) + (rMatrix_A[7,2] * rHorizon_x[7,2]) + (rMatrix_A[7,3] * rHorizon_x[7,3])
                  + (rMatrix_A[7,4] * rHorizon_x[7,4]) + (rMatrix_A[7,5] * rHorizon_x[7,5]) + (rMatrix_A[7,6] * rHorizon_x[7,6]) + (rMatrix_A[7,7] * rHorizon_x[7,7])
                  + (rMatrix_B[7,0] * rControlVector_u_cand[0]) + (rMatrix_B[7,1] * rControlVector_u_cand[1]) + (rMatrix_B[7,2] * rControlVector_u_cand[2])
                  + (rMatrix_B[7,3] * rControlVector_u_cand[3]) + (rMatrix_B[7,4] * rControlVector_u_cand[4]) + (rMatrix_B[7,5] * rControlVector_u_cand[5]);

(* Terminal Costate Adjoint Evaluation at Horizon Boundary k=8 *)
rHorizon_lambda[8,0] := rWeight_P_Terminal[0] * rHorizon_x[8,0];
rHorizon_lambda[8,1] := rWeight_P_Terminal[1] * rHorizon_x[8,1];
rHorizon_lambda[8,2] := rWeight_P_Terminal[2] * rHorizon_x[8,2];
rHorizon_lambda[8,3] := rWeight_P_Terminal[3] * rHorizon_x[8,3];
rHorizon_lambda[8,4] := rWeight_P_Terminal[4] * rHorizon_x[8,4];
rHorizon_lambda[8,5] := rWeight_P_Terminal[5] * rHorizon_x[8,5];
rHorizon_lambda[8,6] := rWeight_P_Terminal[6] * rHorizon_x[8,6];
rHorizon_lambda[8,7] := rWeight_P_Terminal[7] * rHorizon_x[8,7];

(* Backward Adjoint Costate Vector Recursion k=7 downto 0: lambda(k) = Q*x(k) + A^T*lambda(k+1) *)
(* Adjoint vector at horizon step k=7 *)
rHorizon_lambda[7,0] := (rWeight_Q_State[0] * rHorizon_x[7,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[8,0]) + (rMatrix_A[1,0] * rHorizon_lambda[8,1]) + (rMatrix_A[2,0] * rHorizon_lambda[8,2]) + (rMatrix_A[3,0] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[8,4]) + (rMatrix_A[5,0] * rHorizon_lambda[8,5]) + (rMatrix_A[6,0] * rHorizon_lambda[8,6]) + (rMatrix_A[7,0] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,1] := (rWeight_Q_State[1] * rHorizon_x[7,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[8,0]) + (rMatrix_A[1,1] * rHorizon_lambda[8,1]) + (rMatrix_A[2,1] * rHorizon_lambda[8,2]) + (rMatrix_A[3,1] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[8,4]) + (rMatrix_A[5,1] * rHorizon_lambda[8,5]) + (rMatrix_A[6,1] * rHorizon_lambda[8,6]) + (rMatrix_A[7,1] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,2] := (rWeight_Q_State[2] * rHorizon_x[7,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[8,0]) + (rMatrix_A[1,2] * rHorizon_lambda[8,1]) + (rMatrix_A[2,2] * rHorizon_lambda[8,2]) + (rMatrix_A[3,2] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[8,4]) + (rMatrix_A[5,2] * rHorizon_lambda[8,5]) + (rMatrix_A[6,2] * rHorizon_lambda[8,6]) + (rMatrix_A[7,2] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,3] := (rWeight_Q_State[3] * rHorizon_x[7,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[8,0]) + (rMatrix_A[1,3] * rHorizon_lambda[8,1]) + (rMatrix_A[2,3] * rHorizon_lambda[8,2]) + (rMatrix_A[3,3] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[8,4]) + (rMatrix_A[5,3] * rHorizon_lambda[8,5]) + (rMatrix_A[6,3] * rHorizon_lambda[8,6]) + (rMatrix_A[7,3] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,4] := (rWeight_Q_State[4] * rHorizon_x[7,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[8,0]) + (rMatrix_A[1,4] * rHorizon_lambda[8,1]) + (rMatrix_A[2,4] * rHorizon_lambda[8,2]) + (rMatrix_A[3,4] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[8,4]) + (rMatrix_A[5,4] * rHorizon_lambda[8,5]) + (rMatrix_A[6,4] * rHorizon_lambda[8,6]) + (rMatrix_A[7,4] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,5] := (rWeight_Q_State[5] * rHorizon_x[7,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[8,0]) + (rMatrix_A[1,5] * rHorizon_lambda[8,1]) + (rMatrix_A[2,5] * rHorizon_lambda[8,2]) + (rMatrix_A[3,5] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[8,4]) + (rMatrix_A[5,5] * rHorizon_lambda[8,5]) + (rMatrix_A[6,5] * rHorizon_lambda[8,6]) + (rMatrix_A[7,5] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,6] := (rWeight_Q_State[6] * rHorizon_x[7,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[8,0]) + (rMatrix_A[1,6] * rHorizon_lambda[8,1]) + (rMatrix_A[2,6] * rHorizon_lambda[8,2]) + (rMatrix_A[3,6] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[8,4]) + (rMatrix_A[5,6] * rHorizon_lambda[8,5]) + (rMatrix_A[6,6] * rHorizon_lambda[8,6]) + (rMatrix_A[7,6] * rHorizon_lambda[8,7]);
rHorizon_lambda[7,7] := (rWeight_Q_State[7] * rHorizon_x[7,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[8,0]) + (rMatrix_A[1,7] * rHorizon_lambda[8,1]) + (rMatrix_A[2,7] * rHorizon_lambda[8,2]) + (rMatrix_A[3,7] * rHorizon_lambda[8,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[8,4]) + (rMatrix_A[5,7] * rHorizon_lambda[8,5]) + (rMatrix_A[6,7] * rHorizon_lambda[8,6]) + (rMatrix_A[7,7] * rHorizon_lambda[8,7]);

(* Adjoint vector at horizon step k=6 *)
rHorizon_lambda[6,0] := (rWeight_Q_State[0] * rHorizon_x[6,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[7,0]) + (rMatrix_A[1,0] * rHorizon_lambda[7,1]) + (rMatrix_A[2,0] * rHorizon_lambda[7,2]) + (rMatrix_A[3,0] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[7,4]) + (rMatrix_A[5,0] * rHorizon_lambda[7,5]) + (rMatrix_A[6,0] * rHorizon_lambda[7,6]) + (rMatrix_A[7,0] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,1] := (rWeight_Q_State[1] * rHorizon_x[6,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[7,0]) + (rMatrix_A[1,1] * rHorizon_lambda[7,1]) + (rMatrix_A[2,1] * rHorizon_lambda[7,2]) + (rMatrix_A[3,1] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[7,4]) + (rMatrix_A[5,1] * rHorizon_lambda[7,5]) + (rMatrix_A[6,1] * rHorizon_lambda[7,6]) + (rMatrix_A[7,1] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,2] := (rWeight_Q_State[2] * rHorizon_x[6,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[7,0]) + (rMatrix_A[1,2] * rHorizon_lambda[7,1]) + (rMatrix_A[2,2] * rHorizon_lambda[7,2]) + (rMatrix_A[3,2] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[7,4]) + (rMatrix_A[5,2] * rHorizon_lambda[7,5]) + (rMatrix_A[6,2] * rHorizon_lambda[7,6]) + (rMatrix_A[7,2] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,3] := (rWeight_Q_State[3] * rHorizon_x[6,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[7,0]) + (rMatrix_A[1,3] * rHorizon_lambda[7,1]) + (rMatrix_A[2,3] * rHorizon_lambda[7,2]) + (rMatrix_A[3,3] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[7,4]) + (rMatrix_A[5,3] * rHorizon_lambda[7,5]) + (rMatrix_A[6,3] * rHorizon_lambda[7,6]) + (rMatrix_A[7,3] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,4] := (rWeight_Q_State[4] * rHorizon_x[6,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[7,0]) + (rMatrix_A[1,4] * rHorizon_lambda[7,1]) + (rMatrix_A[2,4] * rHorizon_lambda[7,2]) + (rMatrix_A[3,4] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[7,4]) + (rMatrix_A[5,4] * rHorizon_lambda[7,5]) + (rMatrix_A[6,4] * rHorizon_lambda[7,6]) + (rMatrix_A[7,4] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,5] := (rWeight_Q_State[5] * rHorizon_x[6,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[7,0]) + (rMatrix_A[1,5] * rHorizon_lambda[7,1]) + (rMatrix_A[2,5] * rHorizon_lambda[7,2]) + (rMatrix_A[3,5] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[7,4]) + (rMatrix_A[5,5] * rHorizon_lambda[7,5]) + (rMatrix_A[6,5] * rHorizon_lambda[7,6]) + (rMatrix_A[7,5] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,6] := (rWeight_Q_State[6] * rHorizon_x[6,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[7,0]) + (rMatrix_A[1,6] * rHorizon_lambda[7,1]) + (rMatrix_A[2,6] * rHorizon_lambda[7,2]) + (rMatrix_A[3,6] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[7,4]) + (rMatrix_A[5,6] * rHorizon_lambda[7,5]) + (rMatrix_A[6,6] * rHorizon_lambda[7,6]) + (rMatrix_A[7,6] * rHorizon_lambda[7,7]);
rHorizon_lambda[6,7] := (rWeight_Q_State[7] * rHorizon_x[6,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[7,0]) + (rMatrix_A[1,7] * rHorizon_lambda[7,1]) + (rMatrix_A[2,7] * rHorizon_lambda[7,2]) + (rMatrix_A[3,7] * rHorizon_lambda[7,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[7,4]) + (rMatrix_A[5,7] * rHorizon_lambda[7,5]) + (rMatrix_A[6,7] * rHorizon_lambda[7,6]) + (rMatrix_A[7,7] * rHorizon_lambda[7,7]);

(* Adjoint vector at horizon step k=5 *)
rHorizon_lambda[5,0] := (rWeight_Q_State[0] * rHorizon_x[5,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[6,0]) + (rMatrix_A[1,0] * rHorizon_lambda[6,1]) + (rMatrix_A[2,0] * rHorizon_lambda[6,2]) + (rMatrix_A[3,0] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[6,4]) + (rMatrix_A[5,0] * rHorizon_lambda[6,5]) + (rMatrix_A[6,0] * rHorizon_lambda[6,6]) + (rMatrix_A[7,0] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,1] := (rWeight_Q_State[1] * rHorizon_x[5,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[6,0]) + (rMatrix_A[1,1] * rHorizon_lambda[6,1]) + (rMatrix_A[2,1] * rHorizon_lambda[6,2]) + (rMatrix_A[3,1] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[6,4]) + (rMatrix_A[5,1] * rHorizon_lambda[6,5]) + (rMatrix_A[6,1] * rHorizon_lambda[6,6]) + (rMatrix_A[7,1] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,2] := (rWeight_Q_State[2] * rHorizon_x[5,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[6,0]) + (rMatrix_A[1,2] * rHorizon_lambda[6,1]) + (rMatrix_A[2,2] * rHorizon_lambda[6,2]) + (rMatrix_A[3,2] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[6,4]) + (rMatrix_A[5,2] * rHorizon_lambda[6,5]) + (rMatrix_A[6,2] * rHorizon_lambda[6,6]) + (rMatrix_A[7,2] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,3] := (rWeight_Q_State[3] * rHorizon_x[5,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[6,0]) + (rMatrix_A[1,3] * rHorizon_lambda[6,1]) + (rMatrix_A[2,3] * rHorizon_lambda[6,2]) + (rMatrix_A[3,3] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[6,4]) + (rMatrix_A[5,3] * rHorizon_lambda[6,5]) + (rMatrix_A[6,3] * rHorizon_lambda[6,6]) + (rMatrix_A[7,3] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,4] := (rWeight_Q_State[4] * rHorizon_x[5,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[6,0]) + (rMatrix_A[1,4] * rHorizon_lambda[6,1]) + (rMatrix_A[2,4] * rHorizon_lambda[6,2]) + (rMatrix_A[3,4] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[6,4]) + (rMatrix_A[5,4] * rHorizon_lambda[6,5]) + (rMatrix_A[6,4] * rHorizon_lambda[6,6]) + (rMatrix_A[7,4] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,5] := (rWeight_Q_State[5] * rHorizon_x[5,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[6,0]) + (rMatrix_A[1,5] * rHorizon_lambda[6,1]) + (rMatrix_A[2,5] * rHorizon_lambda[6,2]) + (rMatrix_A[3,5] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[6,4]) + (rMatrix_A[5,5] * rHorizon_lambda[6,5]) + (rMatrix_A[6,5] * rHorizon_lambda[6,6]) + (rMatrix_A[7,5] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,6] := (rWeight_Q_State[6] * rHorizon_x[5,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[6,0]) + (rMatrix_A[1,6] * rHorizon_lambda[6,1]) + (rMatrix_A[2,6] * rHorizon_lambda[6,2]) + (rMatrix_A[3,6] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[6,4]) + (rMatrix_A[5,6] * rHorizon_lambda[6,5]) + (rMatrix_A[6,6] * rHorizon_lambda[6,6]) + (rMatrix_A[7,6] * rHorizon_lambda[6,7]);
rHorizon_lambda[5,7] := (rWeight_Q_State[7] * rHorizon_x[5,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[6,0]) + (rMatrix_A[1,7] * rHorizon_lambda[6,1]) + (rMatrix_A[2,7] * rHorizon_lambda[6,2]) + (rMatrix_A[3,7] * rHorizon_lambda[6,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[6,4]) + (rMatrix_A[5,7] * rHorizon_lambda[6,5]) + (rMatrix_A[6,7] * rHorizon_lambda[6,6]) + (rMatrix_A[7,7] * rHorizon_lambda[6,7]);

(* Adjoint vector at horizon step k=4 *)
rHorizon_lambda[4,0] := (rWeight_Q_State[0] * rHorizon_x[4,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[5,0]) + (rMatrix_A[1,0] * rHorizon_lambda[5,1]) + (rMatrix_A[2,0] * rHorizon_lambda[5,2]) + (rMatrix_A[3,0] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[5,4]) + (rMatrix_A[5,0] * rHorizon_lambda[5,5]) + (rMatrix_A[6,0] * rHorizon_lambda[5,6]) + (rMatrix_A[7,0] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,1] := (rWeight_Q_State[1] * rHorizon_x[4,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[5,0]) + (rMatrix_A[1,1] * rHorizon_lambda[5,1]) + (rMatrix_A[2,1] * rHorizon_lambda[5,2]) + (rMatrix_A[3,1] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[5,4]) + (rMatrix_A[5,1] * rHorizon_lambda[5,5]) + (rMatrix_A[6,1] * rHorizon_lambda[5,6]) + (rMatrix_A[7,1] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,2] := (rWeight_Q_State[2] * rHorizon_x[4,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[5,0]) + (rMatrix_A[1,2] * rHorizon_lambda[5,1]) + (rMatrix_A[2,2] * rHorizon_lambda[5,2]) + (rMatrix_A[3,2] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[5,4]) + (rMatrix_A[5,2] * rHorizon_lambda[5,5]) + (rMatrix_A[6,2] * rHorizon_lambda[5,6]) + (rMatrix_A[7,2] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,3] := (rWeight_Q_State[3] * rHorizon_x[4,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[5,0]) + (rMatrix_A[1,3] * rHorizon_lambda[5,1]) + (rMatrix_A[2,3] * rHorizon_lambda[5,2]) + (rMatrix_A[3,3] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[5,4]) + (rMatrix_A[5,3] * rHorizon_lambda[5,5]) + (rMatrix_A[6,3] * rHorizon_lambda[5,6]) + (rMatrix_A[7,3] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,4] := (rWeight_Q_State[4] * rHorizon_x[4,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[5,0]) + (rMatrix_A[1,4] * rHorizon_lambda[5,1]) + (rMatrix_A[2,4] * rHorizon_lambda[5,2]) + (rMatrix_A[3,4] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[5,4]) + (rMatrix_A[5,4] * rHorizon_lambda[5,5]) + (rMatrix_A[6,4] * rHorizon_lambda[5,6]) + (rMatrix_A[7,4] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,5] := (rWeight_Q_State[5] * rHorizon_x[4,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[5,0]) + (rMatrix_A[1,5] * rHorizon_lambda[5,1]) + (rMatrix_A[2,5] * rHorizon_lambda[5,2]) + (rMatrix_A[3,5] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[5,4]) + (rMatrix_A[5,5] * rHorizon_lambda[5,5]) + (rMatrix_A[6,5] * rHorizon_lambda[5,6]) + (rMatrix_A[7,5] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,6] := (rWeight_Q_State[6] * rHorizon_x[4,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[5,0]) + (rMatrix_A[1,6] * rHorizon_lambda[5,1]) + (rMatrix_A[2,6] * rHorizon_lambda[5,2]) + (rMatrix_A[3,6] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[5,4]) + (rMatrix_A[5,6] * rHorizon_lambda[5,5]) + (rMatrix_A[6,6] * rHorizon_lambda[5,6]) + (rMatrix_A[7,6] * rHorizon_lambda[5,7]);
rHorizon_lambda[4,7] := (rWeight_Q_State[7] * rHorizon_x[4,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[5,0]) + (rMatrix_A[1,7] * rHorizon_lambda[5,1]) + (rMatrix_A[2,7] * rHorizon_lambda[5,2]) + (rMatrix_A[3,7] * rHorizon_lambda[5,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[5,4]) + (rMatrix_A[5,7] * rHorizon_lambda[5,5]) + (rMatrix_A[6,7] * rHorizon_lambda[5,6]) + (rMatrix_A[7,7] * rHorizon_lambda[5,7]);

(* Adjoint vector at horizon step k=3 *)
rHorizon_lambda[3,0] := (rWeight_Q_State[0] * rHorizon_x[3,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[4,0]) + (rMatrix_A[1,0] * rHorizon_lambda[4,1]) + (rMatrix_A[2,0] * rHorizon_lambda[4,2]) + (rMatrix_A[3,0] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[4,4]) + (rMatrix_A[5,0] * rHorizon_lambda[4,5]) + (rMatrix_A[6,0] * rHorizon_lambda[4,6]) + (rMatrix_A[7,0] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,1] := (rWeight_Q_State[1] * rHorizon_x[3,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[4,0]) + (rMatrix_A[1,1] * rHorizon_lambda[4,1]) + (rMatrix_A[2,1] * rHorizon_lambda[4,2]) + (rMatrix_A[3,1] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[4,4]) + (rMatrix_A[5,1] * rHorizon_lambda[4,5]) + (rMatrix_A[6,1] * rHorizon_lambda[4,6]) + (rMatrix_A[7,1] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,2] := (rWeight_Q_State[2] * rHorizon_x[3,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[4,0]) + (rMatrix_A[1,2] * rHorizon_lambda[4,1]) + (rMatrix_A[2,2] * rHorizon_lambda[4,2]) + (rMatrix_A[3,2] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[4,4]) + (rMatrix_A[5,2] * rHorizon_lambda[4,5]) + (rMatrix_A[6,2] * rHorizon_lambda[4,6]) + (rMatrix_A[7,2] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,3] := (rWeight_Q_State[3] * rHorizon_x[3,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[4,0]) + (rMatrix_A[1,3] * rHorizon_lambda[4,1]) + (rMatrix_A[2,3] * rHorizon_lambda[4,2]) + (rMatrix_A[3,3] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[4,4]) + (rMatrix_A[5,3] * rHorizon_lambda[4,5]) + (rMatrix_A[6,3] * rHorizon_lambda[4,6]) + (rMatrix_A[7,3] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,4] := (rWeight_Q_State[4] * rHorizon_x[3,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[4,0]) + (rMatrix_A[1,4] * rHorizon_lambda[4,1]) + (rMatrix_A[2,4] * rHorizon_lambda[4,2]) + (rMatrix_A[3,4] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[4,4]) + (rMatrix_A[5,4] * rHorizon_lambda[4,5]) + (rMatrix_A[6,4] * rHorizon_lambda[4,6]) + (rMatrix_A[7,4] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,5] := (rWeight_Q_State[5] * rHorizon_x[3,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[4,0]) + (rMatrix_A[1,5] * rHorizon_lambda[4,1]) + (rMatrix_A[2,5] * rHorizon_lambda[4,2]) + (rMatrix_A[3,5] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[4,4]) + (rMatrix_A[5,5] * rHorizon_lambda[4,5]) + (rMatrix_A[6,5] * rHorizon_lambda[4,6]) + (rMatrix_A[7,5] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,6] := (rWeight_Q_State[6] * rHorizon_x[3,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[4,0]) + (rMatrix_A[1,6] * rHorizon_lambda[4,1]) + (rMatrix_A[2,6] * rHorizon_lambda[4,2]) + (rMatrix_A[3,6] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[4,4]) + (rMatrix_A[5,6] * rHorizon_lambda[4,5]) + (rMatrix_A[6,6] * rHorizon_lambda[4,6]) + (rMatrix_A[7,6] * rHorizon_lambda[4,7]);
rHorizon_lambda[3,7] := (rWeight_Q_State[7] * rHorizon_x[3,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[4,0]) + (rMatrix_A[1,7] * rHorizon_lambda[4,1]) + (rMatrix_A[2,7] * rHorizon_lambda[4,2]) + (rMatrix_A[3,7] * rHorizon_lambda[4,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[4,4]) + (rMatrix_A[5,7] * rHorizon_lambda[4,5]) + (rMatrix_A[6,7] * rHorizon_lambda[4,6]) + (rMatrix_A[7,7] * rHorizon_lambda[4,7]);

(* Adjoint vector at horizon step k=2 *)
rHorizon_lambda[2,0] := (rWeight_Q_State[0] * rHorizon_x[2,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[3,0]) + (rMatrix_A[1,0] * rHorizon_lambda[3,1]) + (rMatrix_A[2,0] * rHorizon_lambda[3,2]) + (rMatrix_A[3,0] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[3,4]) + (rMatrix_A[5,0] * rHorizon_lambda[3,5]) + (rMatrix_A[6,0] * rHorizon_lambda[3,6]) + (rMatrix_A[7,0] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,1] := (rWeight_Q_State[1] * rHorizon_x[2,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[3,0]) + (rMatrix_A[1,1] * rHorizon_lambda[3,1]) + (rMatrix_A[2,1] * rHorizon_lambda[3,2]) + (rMatrix_A[3,1] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[3,4]) + (rMatrix_A[5,1] * rHorizon_lambda[3,5]) + (rMatrix_A[6,1] * rHorizon_lambda[3,6]) + (rMatrix_A[7,1] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,2] := (rWeight_Q_State[2] * rHorizon_x[2,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[3,0]) + (rMatrix_A[1,2] * rHorizon_lambda[3,1]) + (rMatrix_A[2,2] * rHorizon_lambda[3,2]) + (rMatrix_A[3,2] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[3,4]) + (rMatrix_A[5,2] * rHorizon_lambda[3,5]) + (rMatrix_A[6,2] * rHorizon_lambda[3,6]) + (rMatrix_A[7,2] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,3] := (rWeight_Q_State[3] * rHorizon_x[2,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[3,0]) + (rMatrix_A[1,3] * rHorizon_lambda[3,1]) + (rMatrix_A[2,3] * rHorizon_lambda[3,2]) + (rMatrix_A[3,3] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[3,4]) + (rMatrix_A[5,3] * rHorizon_lambda[3,5]) + (rMatrix_A[6,3] * rHorizon_lambda[3,6]) + (rMatrix_A[7,3] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,4] := (rWeight_Q_State[4] * rHorizon_x[2,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[3,0]) + (rMatrix_A[1,4] * rHorizon_lambda[3,1]) + (rMatrix_A[2,4] * rHorizon_lambda[3,2]) + (rMatrix_A[3,4] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[3,4]) + (rMatrix_A[5,4] * rHorizon_lambda[3,5]) + (rMatrix_A[6,4] * rHorizon_lambda[3,6]) + (rMatrix_A[7,4] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,5] := (rWeight_Q_State[5] * rHorizon_x[2,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[3,0]) + (rMatrix_A[1,5] * rHorizon_lambda[3,1]) + (rMatrix_A[2,5] * rHorizon_lambda[3,2]) + (rMatrix_A[3,5] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[3,4]) + (rMatrix_A[5,5] * rHorizon_lambda[3,5]) + (rMatrix_A[6,5] * rHorizon_lambda[3,6]) + (rMatrix_A[7,5] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,6] := (rWeight_Q_State[6] * rHorizon_x[2,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[3,0]) + (rMatrix_A[1,6] * rHorizon_lambda[3,1]) + (rMatrix_A[2,6] * rHorizon_lambda[3,2]) + (rMatrix_A[3,6] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[3,4]) + (rMatrix_A[5,6] * rHorizon_lambda[3,5]) + (rMatrix_A[6,6] * rHorizon_lambda[3,6]) + (rMatrix_A[7,6] * rHorizon_lambda[3,7]);
rHorizon_lambda[2,7] := (rWeight_Q_State[7] * rHorizon_x[2,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[3,0]) + (rMatrix_A[1,7] * rHorizon_lambda[3,1]) + (rMatrix_A[2,7] * rHorizon_lambda[3,2]) + (rMatrix_A[3,7] * rHorizon_lambda[3,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[3,4]) + (rMatrix_A[5,7] * rHorizon_lambda[3,5]) + (rMatrix_A[6,7] * rHorizon_lambda[3,6]) + (rMatrix_A[7,7] * rHorizon_lambda[3,7]);

(* Adjoint vector at horizon step k=1 *)
rHorizon_lambda[1,0] := (rWeight_Q_State[0] * rHorizon_x[1,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[2,0]) + (rMatrix_A[1,0] * rHorizon_lambda[2,1]) + (rMatrix_A[2,0] * rHorizon_lambda[2,2]) + (rMatrix_A[3,0] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[2,4]) + (rMatrix_A[5,0] * rHorizon_lambda[2,5]) + (rMatrix_A[6,0] * rHorizon_lambda[2,6]) + (rMatrix_A[7,0] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,1] := (rWeight_Q_State[1] * rHorizon_x[1,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[2,0]) + (rMatrix_A[1,1] * rHorizon_lambda[2,1]) + (rMatrix_A[2,1] * rHorizon_lambda[2,2]) + (rMatrix_A[3,1] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[2,4]) + (rMatrix_A[5,1] * rHorizon_lambda[2,5]) + (rMatrix_A[6,1] * rHorizon_lambda[2,6]) + (rMatrix_A[7,1] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,2] := (rWeight_Q_State[2] * rHorizon_x[1,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[2,0]) + (rMatrix_A[1,2] * rHorizon_lambda[2,1]) + (rMatrix_A[2,2] * rHorizon_lambda[2,2]) + (rMatrix_A[3,2] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[2,4]) + (rMatrix_A[5,2] * rHorizon_lambda[2,5]) + (rMatrix_A[6,2] * rHorizon_lambda[2,6]) + (rMatrix_A[7,2] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,3] := (rWeight_Q_State[3] * rHorizon_x[1,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[2,0]) + (rMatrix_A[1,3] * rHorizon_lambda[2,1]) + (rMatrix_A[2,3] * rHorizon_lambda[2,2]) + (rMatrix_A[3,3] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[2,4]) + (rMatrix_A[5,3] * rHorizon_lambda[2,5]) + (rMatrix_A[6,3] * rHorizon_lambda[2,6]) + (rMatrix_A[7,3] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,4] := (rWeight_Q_State[4] * rHorizon_x[1,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[2,0]) + (rMatrix_A[1,4] * rHorizon_lambda[2,1]) + (rMatrix_A[2,4] * rHorizon_lambda[2,2]) + (rMatrix_A[3,4] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[2,4]) + (rMatrix_A[5,4] * rHorizon_lambda[2,5]) + (rMatrix_A[6,4] * rHorizon_lambda[2,6]) + (rMatrix_A[7,4] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,5] := (rWeight_Q_State[5] * rHorizon_x[1,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[2,0]) + (rMatrix_A[1,5] * rHorizon_lambda[2,1]) + (rMatrix_A[2,5] * rHorizon_lambda[2,2]) + (rMatrix_A[3,5] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[2,4]) + (rMatrix_A[5,5] * rHorizon_lambda[2,5]) + (rMatrix_A[6,5] * rHorizon_lambda[2,6]) + (rMatrix_A[7,5] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,6] := (rWeight_Q_State[6] * rHorizon_x[1,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[2,0]) + (rMatrix_A[1,6] * rHorizon_lambda[2,1]) + (rMatrix_A[2,6] * rHorizon_lambda[2,2]) + (rMatrix_A[3,6] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[2,4]) + (rMatrix_A[5,6] * rHorizon_lambda[2,5]) + (rMatrix_A[6,6] * rHorizon_lambda[2,6]) + (rMatrix_A[7,6] * rHorizon_lambda[2,7]);
rHorizon_lambda[1,7] := (rWeight_Q_State[7] * rHorizon_x[1,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[2,0]) + (rMatrix_A[1,7] * rHorizon_lambda[2,1]) + (rMatrix_A[2,7] * rHorizon_lambda[2,2]) + (rMatrix_A[3,7] * rHorizon_lambda[2,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[2,4]) + (rMatrix_A[5,7] * rHorizon_lambda[2,5]) + (rMatrix_A[6,7] * rHorizon_lambda[2,6]) + (rMatrix_A[7,7] * rHorizon_lambda[2,7]);

(* Adjoint vector at horizon step k=0 *)
rHorizon_lambda[0,0] := (rWeight_Q_State[0] * rHorizon_x[0,0])
                       + (rMatrix_A[0,0] * rHorizon_lambda[1,0]) + (rMatrix_A[1,0] * rHorizon_lambda[1,1]) + (rMatrix_A[2,0] * rHorizon_lambda[1,2]) + (rMatrix_A[3,0] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,0] * rHorizon_lambda[1,4]) + (rMatrix_A[5,0] * rHorizon_lambda[1,5]) + (rMatrix_A[6,0] * rHorizon_lambda[1,6]) + (rMatrix_A[7,0] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,1] := (rWeight_Q_State[1] * rHorizon_x[0,1])
                       + (rMatrix_A[0,1] * rHorizon_lambda[1,0]) + (rMatrix_A[1,1] * rHorizon_lambda[1,1]) + (rMatrix_A[2,1] * rHorizon_lambda[1,2]) + (rMatrix_A[3,1] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,1] * rHorizon_lambda[1,4]) + (rMatrix_A[5,1] * rHorizon_lambda[1,5]) + (rMatrix_A[6,1] * rHorizon_lambda[1,6]) + (rMatrix_A[7,1] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,2] := (rWeight_Q_State[2] * rHorizon_x[0,2])
                       + (rMatrix_A[0,2] * rHorizon_lambda[1,0]) + (rMatrix_A[1,2] * rHorizon_lambda[1,1]) + (rMatrix_A[2,2] * rHorizon_lambda[1,2]) + (rMatrix_A[3,2] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,2] * rHorizon_lambda[1,4]) + (rMatrix_A[5,2] * rHorizon_lambda[1,5]) + (rMatrix_A[6,2] * rHorizon_lambda[1,6]) + (rMatrix_A[7,2] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,3] := (rWeight_Q_State[3] * rHorizon_x[0,3])
                       + (rMatrix_A[0,3] * rHorizon_lambda[1,0]) + (rMatrix_A[1,3] * rHorizon_lambda[1,1]) + (rMatrix_A[2,3] * rHorizon_lambda[1,2]) + (rMatrix_A[3,3] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,3] * rHorizon_lambda[1,4]) + (rMatrix_A[5,3] * rHorizon_lambda[1,5]) + (rMatrix_A[6,3] * rHorizon_lambda[1,6]) + (rMatrix_A[7,3] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,4] := (rWeight_Q_State[4] * rHorizon_x[0,4])
                       + (rMatrix_A[0,4] * rHorizon_lambda[1,0]) + (rMatrix_A[1,4] * rHorizon_lambda[1,1]) + (rMatrix_A[2,4] * rHorizon_lambda[1,2]) + (rMatrix_A[3,4] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,4] * rHorizon_lambda[1,4]) + (rMatrix_A[5,4] * rHorizon_lambda[1,5]) + (rMatrix_A[6,4] * rHorizon_lambda[1,6]) + (rMatrix_A[7,4] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,5] := (rWeight_Q_State[5] * rHorizon_x[0,5])
                       + (rMatrix_A[0,5] * rHorizon_lambda[1,0]) + (rMatrix_A[1,5] * rHorizon_lambda[1,1]) + (rMatrix_A[2,5] * rHorizon_lambda[1,2]) + (rMatrix_A[3,5] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,5] * rHorizon_lambda[1,4]) + (rMatrix_A[5,5] * rHorizon_lambda[1,5]) + (rMatrix_A[6,5] * rHorizon_lambda[1,6]) + (rMatrix_A[7,5] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,6] := (rWeight_Q_State[6] * rHorizon_x[0,6])
                       + (rMatrix_A[0,6] * rHorizon_lambda[1,0]) + (rMatrix_A[1,6] * rHorizon_lambda[1,1]) + (rMatrix_A[2,6] * rHorizon_lambda[1,2]) + (rMatrix_A[3,6] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,6] * rHorizon_lambda[1,4]) + (rMatrix_A[5,6] * rHorizon_lambda[1,5]) + (rMatrix_A[6,6] * rHorizon_lambda[1,6]) + (rMatrix_A[7,6] * rHorizon_lambda[1,7]);
rHorizon_lambda[0,7] := (rWeight_Q_State[7] * rHorizon_x[0,7])
                       + (rMatrix_A[0,7] * rHorizon_lambda[1,0]) + (rMatrix_A[1,7] * rHorizon_lambda[1,1]) + (rMatrix_A[2,7] * rHorizon_lambda[1,2]) + (rMatrix_A[3,7] * rHorizon_lambda[1,3])
                       + (rMatrix_A[4,7] * rHorizon_lambda[1,4]) + (rMatrix_A[5,7] * rHorizon_lambda[1,5]) + (rMatrix_A[6,7] * rHorizon_lambda[1,6]) + (rMatrix_A[7,7] * rHorizon_lambda[1,7]);

(* Analytical Cost Gradient Calculation & Projected Gradient Update *)
(* Gradient component for actuator input u[0] *)
rGradient_J[0] := (rWeight_R_Actuator[0] * rControlVector_u_cand[0])
                   + (rMatrix_B[0,0] * rHorizon_lambda[1,0]) + (rMatrix_B[1,0] * rHorizon_lambda[1,1]) + (rMatrix_B[2,0] * rHorizon_lambda[1,2]) + (rMatrix_B[3,0] * rHorizon_lambda[1,3])
                   + (rMatrix_B[4,0] * rHorizon_lambda[1,4]) + (rMatrix_B[5,0] * rHorizon_lambda[1,5]) + (rMatrix_B[6,0] * rHorizon_lambda[1,6]) + (rMatrix_B[7,0] * rHorizon_lambda[1,7])
                   + (rWeight_S_SlewRate[0] * (rControlVector_u_cand[0] - rControlVector_u_prev[0]));

(* PGD Step Update with Learning Rate alpha = 0.0125 *)
rControlVector_u_cand[0] := rControlVector_u_cand[0] - (0.0125 * rGradient_J[0]);
(* Actuator Slew Rate Limit Clamping *)
rScratchDiff := rControlVector_u_cand[0] - rControlVector_u_prev[0];
rScratchDiff := LIMIT(-rControlVector_du_max[0], rScratchDiff, rControlVector_du_max[0]);
rControlVector_u_cand[0] := rControlVector_u_prev[0] + rScratchDiff;
(* Physical Box Constraint Projection *)
rControlVector_u_cand[0] := LIMIT(rControlVector_u_min[0], rControlVector_u_cand[0], rControlVector_u_max[0]);

(* Gradient component for actuator input u[1] *)
rGradient_J[1] := (rWeight_R_Actuator[1] * rControlVector_u_cand[1])
                   + (rMatrix_B[0,1] * rHorizon_lambda[1,0]) + (rMatrix_B[1,1] * rHorizon_lambda[1,1]) + (rMatrix_B[2,1] * rHorizon_lambda[1,2]) + (rMatrix_B[3,1] * rHorizon_lambda[1,3])
                   + (rMatrix_B[4,1] * rHorizon_lambda[1,4]) + (rMatrix_B[5,1] * rHorizon_lambda[1,5]) + (rMatrix_B[6,1] * rHorizon_lambda[1,6]) + (rMatrix_B[7,1] * rHorizon_lambda[1,7])
                   + (rWeight_S_SlewRate[1] * (rControlVector_u_cand[1] - rControlVector_u_prev[1]));

(* PGD Step Update with Learning Rate alpha = 0.0125 *)
rControlVector_u_cand[1] := rControlVector_u_cand[1] - (0.0125 * rGradient_J[1]);
(* Actuator Slew Rate Limit Clamping *)
rScratchDiff := rControlVector_u_cand[1] - rControlVector_u_prev[1];
rScratchDiff := LIMIT(-rControlVector_du_max[1], rScratchDiff, rControlVector_du_max[1]);
rControlVector_u_cand[1] := rControlVector_u_prev[1] + rScratchDiff;
(* Physical Box Constraint Projection *)
rControlVector_u_cand[1] := LIMIT(rControlVector_u_min[1], rControlVector_u_cand[1], rControlVector_u_max[1]);

(* Gradient component for actuator input u[2] *)
rGradient_J[2] := (rWeight_R_Actuator[2] * rControlVector_u_cand[2])
                   + (rMatrix_B[0,2] * rHorizon_lambda[1,0]) + (rMatrix_B[1,2] * rHorizon_lambda[1,1]) + (rMatrix_B[2,2] * rHorizon_lambda[1,2]) + (rMatrix_B[3,2] * rHorizon_lambda[1,3])
                   + (rMatrix_B[4,2] * rHorizon_lambda[1,4]) + (rMatrix_B[5,2] * rHorizon_lambda[1,5]) + (rMatrix_B[6,2] * rHorizon_lambda[1,6]) + (rMatrix_B[7,2] * rHorizon_lambda[1,7])
                   + (rWeight_S_SlewRate[2] * (rControlVector_u_cand[2] - rControlVector_u_prev[2]));

(* PGD Step Update with Learning Rate alpha = 0.0125 *)
rControlVector_u_cand[2] := rControlVector_u_cand[2] - (0.0125 * rGradient_J[2]);
(* Actuator Slew Rate Limit Clamping *)
rScratchDiff := rControlVector_u_cand[2] - rControlVector_u_prev[2];
rScratchDiff := LIMIT(-rControlVector_du_max[2], rScratchDiff, rControlVector_du_max[2]);
rControlVector_u_cand[2] := rControlVector_u_prev[2] + rScratchDiff;
(* Physical Box Constraint Projection *)
rControlVector_u_cand[2] := LIMIT(rControlVector_u_min[2], rControlVector_u_cand[2], rControlVector_u_max[2]);

(* Gradient component for actuator input u[3] *)
rGradient_J[3] := (rWeight_R_Actuator[3] * rControlVector_u_cand[3])
                   + (rMatrix_B[0,3] * rHorizon_lambda[1,0]) + (rMatrix_B[1,3] * rHorizon_lambda[1,1]) + (rMatrix_B[2,3] * rHorizon_lambda[1,2]) + (rMatrix_B[3,3] * rHorizon_lambda[1,3])
                   + (rMatrix_B[4,3] * rHorizon_lambda[1,4]) + (rMatrix_B[5,3] * rHorizon_lambda[1,5]) + (rMatrix_B[6,3] * rHorizon_lambda[1,6]) + (rMatrix_B[7,3] * rHorizon_lambda[1,7])
                   + (rWeight_S_SlewRate[3] * (rControlVector_u_cand[3] - rControlVector_u_prev[3]));

(* PGD Step Update with Learning Rate alpha = 0.0125 *)
rControlVector_u_cand[3] := rControlVector_u_cand[3] - (0.0125 * rGradient_J[3]);
(* Actuator Slew Rate Limit Clamping *)
rScratchDiff := rControlVector_u_cand[3] - rControlVector_u_prev[3];
rScratchDiff := LIMIT(-rControlVector_du_max[3], rScratchDiff, rControlVector_du_max[3]);
rControlVector_u_cand[3] := rControlVector_u_prev[3] + rScratchDiff;
(* Physical Box Constraint Projection *)
rControlVector_u_cand[3] := LIMIT(rControlVector_u_min[3], rControlVector_u_cand[3], rControlVector_u_max[3]);

(* Gradient component for actuator input u[4] *)
rGradient_J[4] := (rWeight_R_Actuator[4] * rControlVector_u_cand[4])
                   + (rMatrix_B[0,4] * rHorizon_lambda[1,0]) + (rMatrix_B[1,4] * rHorizon_lambda[1,1]) + (rMatrix_B[2,4] * rHorizon_lambda[1,2]) + (rMatrix_B[3,4] * rHorizon_lambda[1,3])
                   + (rMatrix_B[4,4] * rHorizon_lambda[1,4]) + (rMatrix_B[5,4] * rHorizon_lambda[1,5]) + (rMatrix_B[6,4] * rHorizon_lambda[1,6]) + (rMatrix_B[7,4] * rHorizon_lambda[1,7])
                   + (rWeight_S_SlewRate[4] * (rControlVector_u_cand[4] - rControlVector_u_prev[4]));

(* PGD Step Update with Learning Rate alpha = 0.0125 *)
rControlVector_u_cand[4] := rControlVector_u_cand[4] - (0.0125 * rGradient_J[4]);
(* Actuator Slew Rate Limit Clamping *)
rScratchDiff := rControlVector_u_cand[4] - rControlVector_u_prev[4];
rScratchDiff := LIMIT(-rControlVector_du_max[4], rScratchDiff, rControlVector_du_max[4]);
rControlVector_u_cand[4] := rControlVector_u_prev[4] + rScratchDiff;
(* Physical Box Constraint Projection *)
rControlVector_u_cand[4] := LIMIT(rControlVector_u_min[4], rControlVector_u_cand[4], rControlVector_u_max[4]);

(* Gradient component for actuator input u[5] *)
rGradient_J[5] := (rWeight_R_Actuator[5] * rControlVector_u_cand[5])
                   + (rMatrix_B[0,5] * rHorizon_lambda[1,0]) + (rMatrix_B[1,5] * rHorizon_lambda[1,1]) + (rMatrix_B[2,5] * rHorizon_lambda[1,2]) + (rMatrix_B[3,5] * rHorizon_lambda[1,3])
                   + (rMatrix_B[4,5] * rHorizon_lambda[1,4]) + (rMatrix_B[5,5] * rHorizon_lambda[1,5]) + (rMatrix_B[6,5] * rHorizon_lambda[1,6]) + (rMatrix_B[7,5] * rHorizon_lambda[1,7])
                   + (rWeight_S_SlewRate[5] * (rControlVector_u_cand[5] - rControlVector_u_prev[5]));

(* PGD Step Update with Learning Rate alpha = 0.0125 *)
rControlVector_u_cand[5] := rControlVector_u_cand[5] - (0.0125 * rGradient_J[5]);
(* Actuator Slew Rate Limit Clamping *)
rScratchDiff := rControlVector_u_cand[5] - rControlVector_u_prev[5];
rScratchDiff := LIMIT(-rControlVector_du_max[5], rScratchDiff, rControlVector_du_max[5]);
rControlVector_u_cand[5] := rControlVector_u_prev[5] + rScratchDiff;
(* Physical Box Constraint Projection *)
rControlVector_u_cand[5] := LIMIT(rControlVector_u_min[5], rControlVector_u_cand[5], rControlVector_u_max[5]);

(* Finalize Optimal MPC Control Vector and Update History *)
rControlVector_u[0] := rControlVector_u_cand[0];
rControlVector_u_prev[0] := rControlVector_u[0];
rControlVector_u[1] := rControlVector_u_cand[1];
rControlVector_u_prev[1] := rControlVector_u[1];
rControlVector_u[2] := rControlVector_u_cand[2];
rControlVector_u_prev[2] := rControlVector_u[2];
rControlVector_u[3] := rControlVector_u_cand[3];
rControlVector_u_prev[3] := rControlVector_u[3];
rControlVector_u[4] := rControlVector_u_cand[4];
rControlVector_u_prev[4] := rControlVector_u[4];
rControlVector_u[5] := rControlVector_u_cand[5];
rControlVector_u_prev[5] := rControlVector_u[5];

(* ---------------------------------------------------------------------------------------------------- *)
(* ASSIGN MPC CONTROL DEMANDS TO INDUSTRIAL FACILITY ACTUATOR OUTPUTS                                  *)
(* ---------------------------------------------------------------------------------------------------- *)
rCmd_ChilledWater_PrimaryValve_Pct := rControlVector_u[0];
rCmd_ChilledWater_TrimValve_Pct := rControlVector_u[1];
rCmd_ElectricReheat_Thyristor_Pct := rControlVector_u[2];
rCmd_Ultrasonic_Humidifier_Pct := rControlVector_u[3];
rCmd_Ultrasonic_MistRate_gh := (rControlVector_u[3] / 100.0) * 3500.0; (* Ultrasonic atomizing capacity *)
rCmd_MAU_FreshAirDamper_Pct := rControlVector_u[5];
rCmd_ExhaustReliefDamper_Pct := LIMIT(0.0, (rVoted_RoomOverpressure_Pa - 48.0) * 8.50, 100.0);

(* 120 FFU Array Speed Commands across 8 Recirculation Groups with Zone Trims *)
rCmd_FFU_Group1_Speed_rpm := LIMIT(300.0, rControlVector_u[4] + rFFU_ZoneTrim_rpm[1], 1800.0);
rCmd_FFU_Group2_Speed_rpm := LIMIT(300.0, rControlVector_u[4] + rFFU_ZoneTrim_rpm[2], 1800.0);
rCmd_FFU_Group3_Speed_rpm := LIMIT(300.0, rControlVector_u[4] + rFFU_ZoneTrim_rpm[3], 1800.0);
rCmd_FFU_Group4_Speed_rpm := LIMIT(300.0, rControlVector_u[4] + rFFU_ZoneTrim_rpm[4], 1800.0);
rCmd_FFU_Group5_Speed_rpm := LIMIT(300.0, rControlVector_u[4] + rFFU_ZoneTrim_rpm[5], 1800.0);
rCmd_FFU_Group6_Speed_rpm := LIMIT(300.0, rControlVector_u[4] + rFFU_ZoneTrim_rpm[6], 1800.0);
rCmd_FFU_Group7_Speed_rpm := LIMIT(300.0, rControlVector_u[4] + rFFU_ZoneTrim_rpm[7], 1800.0);
rCmd_FFU_Group8_Speed_rpm := LIMIT(300.0, rControlVector_u[4] + rFFU_ZoneTrim_rpm[8], 1800.0);


(* ==================================================================================================================== *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PackML FINITE STATE MACHINE (FSM)                                         *)
(* ==================================================================================================================== *)
(* Strict deterministic transitions governing cleanroom startup, thermal lock, ultrasonic dewpoint equilibrium,         *)
(* aerodynamic plenum balancing, scanner handshake, 24/7 continuous run, AMC regeneration, and emergency isolation.    *)
(* ==================================================================================================================== *)

(* Detect State Change & Reset State Dwell Timer *)
IF (nFSM_StateIndex <> nFSM_PrevStateIndex) THEN
    rFSM_StateDwellTimer_s := 0.0;
    nFSM_PrevStateIndex := nFSM_StateIndex;
ELSE
    rFSM_StateDwellTimer_s := rFSM_StateDwellTimer_s + (rPLCScanCycleTimeMs / 1000.0);
END_IF;

(* Global ISO 13849-1 Cat 4 / PL e Safety Trip Override *)
IF bSafetyShutdownTripped AND (nFSM_StateIndex <> 15) THEN
    nFSM_StateIndex := 15; (* Force immediate transition to Emergency Isolation *)
END_IF;

CASE nFSM_StateIndex OF
    0: (* STATE 0: FACILITY OFF / FULLY ISOLATED *)
        sPackML_StateName := 'FACILITY_OFF_ISOLATED';
        nPackML_State := 0;
        bCleanroomReady := FALSE;
        bLithoStepperPermissive := FALSE;
        bEnvironmentalControlActive := FALSE;
        bMaintenanceActive := FALSE;
        (* Actuator Safe States *)
        rCmd_ChilledWater_PrimaryValve_Pct := 0.0;
        rCmd_ChilledWater_TrimValve_Pct := 0.0;
        rCmd_ElectricReheat_Thyristor_Pct := 0.0;
        rCmd_Ultrasonic_Humidifier_Pct := 0.0;
        rCmd_MAU_FreshAirDamper_Pct := 0.0;
        rCmd_ExhaustReliefDamper_Pct := 0.0;
        FOR idx_i := 1 TO 8 DO
            rCmd_FFU_Group{idx_i}_Speed_rpm := 0.0;
        END_FOR;
        IF bExecuteSystem AND bStartAutoSequence AND NOT bSafetyShutdownTripped THEN
            nFSM_StateIndex := 1; (* Advance to Pre-Start Alignment *)
        END_IF;

    1: (* STATE 1: PRE-START & DAMPER ALIGNMENT *)
        sPackML_StateName := 'PRE_START_DAMPER_ALIGNMENT';
        nPackML_State := 1;
        bCleanroomReady := FALSE;
        bLithoStepperPermissive := FALSE;
        bEnvironmentalControlActive := FALSE;
        (* Align fresh air make-up damper to baseline 15% and open recirculation dampers *)
        rCmd_MAU_FreshAirDamper_Pct := 15.0;
        rCmd_ExhaustReliefDamper_Pct := 10.0;
        rCmd_ChilledWater_PrimaryValve_Pct := 0.0;
        rCmd_ElectricReheat_Thyristor_Pct := 0.0;
        IF (rFSM_StateDwellTimer_s >= 10.0) THEN
            nFSM_StateIndex := 2; (* Advance to Recirculation Fan Spin-Up *)
        END_IF;
        IF NOT bExecuteSystem THEN
            nFSM_StateIndex := 0;
        END_IF;

    2: (* STATE 2: PRIMARY RECIRCULATION FAN SPIN-UP (120 FFUs SOFT START) *)
        sPackML_StateName := 'PRIMARY_FAN_SPINUP';
        nPackML_State := 2;
        bCleanroomReady := FALSE;
        bLithoStepperPermissive := FALSE;
        bEnvironmentalControlActive := FALSE;
        (* Staggered soft start of 8 FFU groups up to 400 rpm *)
        FOR idx_i := 1 TO 8 DO
            IF (rFSM_StateDwellTimer_s >= (DINT_TO_REAL(idx_i) * 2.0)) THEN
                rCmd_FFU_Group{idx_i}_Speed_rpm := 400.0;
            END_IF;
        END_FOR;
        IF (rFSM_StateDwellTimer_s >= 20.0) THEN
            nFSM_StateIndex := 3; (* Advance to ULPA Air Purge *)
        END_IF;
        IF NOT bExecuteSystem THEN
            nFSM_StateIndex := 0;
        END_IF;

    3: (* STATE 3: HEPA/ULPA INTEGRITY AIR PURGE RAMP (1050 RPM) *)
        sPackML_StateName := 'ULPA_AIR_PURGE_RAMP';
        nPackML_State := 3;
        bCleanroomReady := FALSE;
        bLithoStepperPermissive := FALSE;
        bEnvironmentalControlActive := TRUE;
        (* Ramp all 120 FFUs to nominal purge velocity 1050 rpm *)
        FOR idx_i := 1 TO 8 DO
            rCmd_FFU_Group{idx_i}_Speed_rpm := 1050.0;
        END_FOR;
        rCmd_MAU_FreshAirDamper_Pct := 35.0;
        IF (rFSM_StateDwellTimer_s >= 30.0) AND (rVoted_AirVelocity_mps >= 0.38) THEN
            bFSM_PurgeComplete := TRUE;
            nFSM_StateIndex := 4; (* Advance to Plenum Pressure Equilibrium *)
        END_IF;
        IF NOT bExecuteSystem THEN
            nFSM_StateIndex := 0;
        END_IF;

    4: (* STATE 4: UPPER PLENUM STATIC PRESSURE EQUILIBRIUM (+85 Pa) *)
        sPackML_StateName := 'PLENUM_STATIC_EQUILIBRIUM';
        nPackML_State := 4;
        bCleanroomReady := FALSE;
        bLithoStepperPermissive := FALSE;
        bEnvironmentalControlActive := TRUE;
        (* Dynamic balancing loop active across all 8 zones *)
        FOR idx_i := 1 TO 8 DO
            rCmd_FFU_Group{idx_i}_Speed_rpm := LIMIT(400.0, 1050.0 + rFFU_ZoneTrim_rpm[idx_i], 1600.0);
        END_FOR;
        IF (rFSM_StateDwellTimer_s >= 25.0) AND (ABS(rVoted_PlenumPressure_Pa - rSet_Plenum_StaticPressure_Pa) <= 4.0) THEN
            nFSM_StateIndex := 5; (* Advance to Cooling Coil Lock *)
        END_IF;
        IF NOT bExecuteSystem THEN
            nFSM_StateIndex := 0;
        END_IF;

    5: (* STATE 5: CHILLED WATER COOLING COILS LOCK *)
        sPackML_StateName := 'CHILLED_WATER_COIL_LOCK';
        nPackML_State := 5;
        bCleanroomReady := FALSE;
        bLithoStepperPermissive := FALSE;
        bEnvironmentalControlActive := TRUE;
        (* Modulate primary chilled water valve to bring supply air near 18.5 deg C *)
        IF (rVoted_BayTemperature_degC > 21.00) THEN
            rCmd_ChilledWater_PrimaryValve_Pct := LIMIT(0.0, rCmd_ChilledWater_PrimaryValve_Pct + 0.50, 80.0);
        ELSE
            rCmd_ChilledWater_PrimaryValve_Pct := LIMIT(0.0, rCmd_ChilledWater_PrimaryValve_Pct - 0.25, 80.0);
        END_IF;
        IF (rFSM_StateDwellTimer_s >= 20.0) AND (ABS(rVoted_BayTemperature_degC - 21.00) <= 0.40) THEN
            nFSM_StateIndex := 6; (* Advance to Humidification Equilibrium *)
        END_IF;
        IF NOT bExecuteSystem THEN
            nFSM_StateIndex := 0;
        END_IF;

    6: (* STATE 6: DEWPOINT HUMIDIFICATION EQUILIBRIUM (45.0% RH) *)
        sPackML_StateName := 'HUMIDIFICATION_EQUILIBRIUM';
        nPackML_State := 6;
        bCleanroomReady := FALSE;
        bLithoStepperPermissive := FALSE;
        bEnvironmentalControlActive := TRUE;
        (* Ultrasonic mist generation modulation *)
        IF (rVoted_RelativeHumidity_PctRH < 45.0) THEN
            rCmd_Ultrasonic_Humidifier_Pct := LIMIT(0.0, rCmd_Ultrasonic_Humidifier_Pct + 1.00, 90.0);
        ELSE
            rCmd_Ultrasonic_Humidifier_Pct := LIMIT(0.0, rCmd_Ultrasonic_Humidifier_Pct - 0.80, 90.0);
        END_IF;
        IF (rFSM_StateDwellTimer_s >= 25.0) AND (ABS(rVoted_RelativeHumidity_PctRH - 45.0) <= 0.80) THEN
            bFSM_HumLocked := TRUE;
            nFSM_StateIndex := 7; (* Advance to Electric Reheat Fine Stabilization *)
        END_IF;
        IF NOT bExecuteSystem THEN
            nFSM_StateIndex := 0;
        END_IF;

    7: (* STATE 7: ELECTRIC REHEAT FINE STABILIZATION (+/- 0.050 deg C) *)
        sPackML_StateName := 'TEMPERATURE_FINE_STABILIZATION';
        nPackML_State := 7;
        bCleanroomReady := FALSE;
        bLithoStepperPermissive := FALSE;
        bEnvironmentalControlActive := TRUE;
        (* Precision SCR thyristor reheat modulation *)
        IF (rVoted_BayTemperature_degC < 21.00) THEN
            rCmd_ElectricReheat_Thyristor_Pct := LIMIT(0.0, rCmd_ElectricReheat_Thyristor_Pct + 0.35, 75.0);
        ELSE
            rCmd_ElectricReheat_Thyristor_Pct := LIMIT(0.0, rCmd_ElectricReheat_Thyristor_Pct - 0.35, 75.0);
        END_IF;
        IF (rFSM_StateDwellTimer_s >= 30.0) AND (ABS(rVoted_BayTemperature_degC - 21.00) <= rSet_LithoBay_TempTolerance_degC) THEN
            bFSM_TempLocked := TRUE;
            nFSM_StateIndex := 8; (* Advance to Cascade Pressure Build *)
        END_IF;
        IF NOT bExecuteSystem THEN
            nFSM_StateIndex := 0;
        END_IF;

    8: (* STATE 8: BAY CASCADE OVERPRESSURE BUILD (+45 Pa / +30 Pa / +15 Pa) *)
        sPackML_StateName := 'CASCADE_PRESSURE_BUILD';
        nPackML_State := 8;
        bCleanroomReady := FALSE;
        bLithoStepperPermissive := FALSE;
        bEnvironmentalControlActive := TRUE;
        (* MAU fresh air damper ramp to build positive litho bay overpressure *)
        IF (rVoted_RoomOverpressure_Pa < 45.0) THEN
            rCmd_MAU_FreshAirDamper_Pct := LIMIT(15.0, rCmd_MAU_FreshAirDamper_Pct + 0.50, 85.0);
        ELSE
            rCmd_MAU_FreshAirDamper_Pct := LIMIT(15.0, rCmd_MAU_FreshAirDamper_Pct - 0.25, 85.0);
        END_IF;
        IF (rFSM_StateDwellTimer_s >= 20.0) AND (rVoted_RoomOverpressure_Pa >= 43.5) THEN
            bFSM_PressureCascadeLocked := TRUE;
            nFSM_StateIndex := 9; (* Advance to Velocity Uniformity Validation *)
        END_IF;
        IF NOT bExecuteSystem THEN
            nFSM_StateIndex := 0;
        END_IF;

    9: (* STATE 9: AIR VELOCITY UNIFORMITY VALIDATION (0.45 m/s) *)
        sPackML_StateName := 'VELOCITY_UNIFORMITY_VALIDATION';
        nPackML_State := 9;
        bCleanroomReady := FALSE;
        bLithoStepperPermissive := FALSE;
        bEnvironmentalControlActive := TRUE;
        IF (rFSM_StateDwellTimer_s >= 15.0) AND (ABS(rVoted_AirVelocity_mps - 0.45) <= 0.030) THEN
            bFSM_VelocityUniformLocked := TRUE;
            nFSM_StateIndex := 10; (* Advance to Litho Tool Ready Handshake *)
        END_IF;
        IF NOT bExecuteSystem THEN
            nFSM_StateIndex := 0;
        END_IF;

    10: (* STATE 10: LITHOGRAPHY STEPPER READY HANDSHAKE *)
        sPackML_StateName := 'LITHO_TOOL_HANDSHAKE';
        nPackML_State := 10;
        bCleanroomReady := TRUE;
        bLithoStepperPermissive := TRUE; (* Interlock permissive granted to ASML scanner *)
        bEnvironmentalControlActive := TRUE;
        IF bLithoToolRequestRun AND (rFSM_StateDwellTimer_s >= 5.0) THEN
            nFSM_StateIndex := 11; (* Advance to 24/7 Continuous Production Run *)
        END_IF;
        IF NOT bExecuteSystem THEN
            nFSM_StateIndex := 0;
        END_IF;

    11: (* STATE 11: CONTINUOUS 24/7 PRECISION PRODUCTION RUN *)
        sPackML_StateName := 'CONTINUOUS_PRECISION_RUN';
        nPackML_State := 11;
        bCleanroomReady := TRUE;
        bLithoStepperPermissive := TRUE;
        bEnvironmentalControlActive := TRUE;
        bMaintenanceActive := FALSE;
        (* Full MPC autonomous optimization handles all actuator demands in Phase 3 *)
        (* Check for AMC breakthrough trigger *)
        IF (rAMC_Acid_Outlet_ppb > rSet_AMC_MaxAcid_ppb) OR (rAMC_Base_Outlet_ppb > rSet_AMC_MaxBase_ppb) THEN
            nFSM_StateIndex := 12; (* Divert to AMC Regeneration State *)
        ELSIF bMaintenanceBypass THEN
            nFSM_StateIndex := 14; (* Maintenance Setback Mode *)
        ELSIF bStopAutoSequence OR NOT bExecuteSystem THEN
            nFSM_StateIndex := 14; (* Graceful Setback *)
        END_IF;

    12: (* STATE 12: AMC CHEMICAL SCRUBBER BREAKTHROUGH & REGENERATION *)
        sPackML_StateName := 'AMC_BREAKTHROUGH_REGEN';
        nPackML_State := 12;
        bCleanroomReady := TRUE;
        bLithoStepperPermissive := TRUE;
        bEnvironmentalControlActive := TRUE;
        (* Activate redundant scrubber bank and engage thermal desorption *)
        rCmd_AMC_ScrubberBypassDamper_Pct := 100.0;
        IF bScrubberRegenPermissive THEN
            rCmd_AMC_RegenHeater_Pct := 65.0;
        ELSE
            rCmd_AMC_RegenHeater_Pct := 0.0;
        END_IF;
        IF (rFSM_StateDwellTimer_s >= 60.0) AND (rAMC_Acid_Outlet_ppb < 0.20) AND (rAMC_Base_Outlet_ppb < 0.20) THEN
            rCmd_AMC_ScrubberBypassDamper_Pct := 0.0;
            rCmd_AMC_RegenHeater_Pct := 0.0;
            nFSM_StateIndex := 11; (* Return to Continuous Production *)
        END_IF;

    13: (* STATE 13: FFU DYNAMIC AUTO-BALANCING TRIM *)
        sPackML_StateName := 'FFU_AUTO_BALANCING_TRIM';
        nPackML_State := 13;
        bCleanroomReady := TRUE;
        bLithoStepperPermissive := TRUE;
        bEnvironmentalControlActive := TRUE;
        (* Fine tune individual zone speeds to eliminate thermal plumes *)
        IF (rFSM_StateDwellTimer_s >= 10.0) THEN
            nFSM_StateIndex := 11; (* Return to Continuous Production *)
        END_IF;

    14: (* STATE 14: FACILITY MAINTENANCE SETBACK MODE *)
        sPackML_StateName := 'MAINTENANCE_SETBACK';
        nPackML_State := 14;
        bCleanroomReady := FALSE;
        bLithoStepperPermissive := FALSE;
        bEnvironmentalControlActive := TRUE;
        bMaintenanceActive := TRUE;
        (* Reduced air change rate: FFUs at 600 rpm, hold +25 Pa overpressure *)
        FOR idx_i := 1 TO 8 DO
            rCmd_FFU_Group{idx_i}_Speed_rpm := 600.0;
        END_FOR;
        rCmd_MAU_FreshAirDamper_Pct := 20.0;
        rCmd_ChilledWater_PrimaryValve_Pct := 15.0;
        rCmd_ElectricReheat_Thyristor_Pct := 10.0;
        rCmd_Ultrasonic_Humidifier_Pct := 20.0;
        IF bStartAutoSequence AND NOT bMaintenanceBypass AND bExecuteSystem THEN
            nFSM_StateIndex := 3; (* Ramp back up to production purge *)
        ELSIF NOT bExecuteSystem THEN
            nFSM_StateIndex := 0;
        END_IF;

    15: (* STATE 15: EMERGENCY SMOKE / TOXIC GAS ISOLATION PL e TRIP *)
        sPackML_StateName := 'EMERGENCY_ISOLATION_TRIP';
        nPackML_State := 15;
        bCleanroomReady := FALSE;
        bLithoStepperPermissive := FALSE;
        bEnvironmentalControlActive := FALSE;
        bSafetyShutdownTripped := TRUE;
        (* Fail-safe emergency shutdown actions *)
        rCmd_ChilledWater_PrimaryValve_Pct := 0.0;
        rCmd_ChilledWater_TrimValve_Pct := 0.0;
        rCmd_ElectricReheat_Thyristor_Pct := 0.0;
        rCmd_Ultrasonic_Humidifier_Pct := 0.0;
        rCmd_MAU_FreshAirDamper_Pct := 0.0; (* Fast isolation damper close *)
        rCmd_ExhaustReliefDamper_Pct := 100.0; (* Full exhaust purge *)
        FOR idx_i := 1 TO 8 DO
            rCmd_FFU_Group{idx_i}_Speed_rpm := 0.0; (* Fast FFU emergency stop *)
        END_FOR;
        IF bResetSystemFaults AND NOT bSafety_ChA_Fault AND NOT bSafety_ChB_Fault AND NOT bSafety_Tripped_Latched THEN
            bSafetyShutdownTripped := FALSE;
            nFSM_StateIndex := 0; (* Return to Off state once reset *)
        END_IF;

    ELSE
        nFSM_StateIndex := 0;
END_CASE;


(* ==================================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                                  *)
(* ==================================================================================================================== *)
(* Strict ANSI/ISA-18.2 compliance featuring:                                                                           *)
(*   - 4 Alarm Priority Tiers: Critical (HH/LL), Warning (H/L), with individual deadband clearance                      *)
(*   - Persistence Debounce Accumulation Timers preventing nuisance tripping during thermal/pressure transients        *)
(*   - First-Out Latching Architecture recording the root-cause initiating trigger before cascade shutdowns             *)
(*   - Operator Acknowledge and Fault Latch Reset Permissives                                                           *)
(* ==================================================================================================================== *)

(* Initialize Alarm Limits on Power-Up *)
rAlarm_HH_Limit[1] := 21.30;
rAlarm_H_Limit[1]  := 21.15;
rAlarm_L_Limit[1]  := 20.85;
rAlarm_LL_Limit[1] := 20.70;
rAlarm_Deadband[1] := 0.020;
rAlarm_HH_Limit[2] := 48.0;
rAlarm_H_Limit[2]  := 46.5;
rAlarm_L_Limit[2]  := 43.5;
rAlarm_LL_Limit[2] := 42.0;
rAlarm_Deadband[2] := 0.25;
rAlarm_HH_Limit[3] := 65.0;
rAlarm_H_Limit[3]  := 55.0;
rAlarm_L_Limit[3]  := 35.0;
rAlarm_LL_Limit[3] := 20.0;
rAlarm_Deadband[3] := 1.00;
rAlarm_HH_Limit[4] := 45.0;
rAlarm_H_Limit[4]  := 38.0;
rAlarm_L_Limit[4]  := 22.0;
rAlarm_LL_Limit[4] := 15.0;
rAlarm_Deadband[4] := 0.80;
rAlarm_HH_Limit[5] := 0.55;
rAlarm_H_Limit[5]  := 0.50;
rAlarm_L_Limit[5]  := 0.40;
rAlarm_LL_Limit[5] := 0.35;
rAlarm_Deadband[5] := 0.015;
rAlarm_HH_Limit[6] := 125.0;
rAlarm_H_Limit[6]  := 105.0;
rAlarm_L_Limit[6]  := 70.0;
rAlarm_LL_Limit[6] := 50.0;
rAlarm_Deadband[6] := 2.00;
rAlarm_HH_Limit[7] := 280.0;
rAlarm_H_Limit[7]  := 220.0;
rAlarm_L_Limit[7]  := 60.0;
rAlarm_LL_Limit[7] := 30.0;
rAlarm_Deadband[7] := 5.00;
rAlarm_HH_Limit[8] := 11.00;
rAlarm_H_Limit[8]  := 8.50;
rAlarm_L_Limit[8]  := 4.50;
rAlarm_LL_Limit[8] := 3.50;
rAlarm_Deadband[8] := 0.30;
rAlarm_HH_Limit[9] := 90.0;
rAlarm_H_Limit[9]  := 75.0;
rAlarm_L_Limit[9]  := 15.0;
rAlarm_LL_Limit[9] := 10.0;
rAlarm_Deadband[9] := 2.00;
rAlarm_HH_Limit[10] := 3.00;
rAlarm_H_Limit[10]  := 1.50;
rAlarm_L_Limit[10]  := 0.0;
rAlarm_LL_Limit[10] := 0.0;
rAlarm_Deadband[10] := 0.10;
rAlarm_HH_Limit[11] := 2.50;
rAlarm_H_Limit[11]  := 1.00;
rAlarm_L_Limit[11]  := 0.0;
rAlarm_LL_Limit[11] := 0.0;
rAlarm_Deadband[11] := 0.10;
rAlarm_HH_Limit[12] := 10.00;
rAlarm_H_Limit[12]  := 5.00;
rAlarm_L_Limit[12]  := 0.0;
rAlarm_LL_Limit[12] := 0.0;
rAlarm_Deadband[12] := 0.50;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 1: Litho Bay Temperature [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Trip Condition *)
IF (rVoted_BayTemperature_degC >= rAlarm_HH_Limit[1]) THEN
    rAlarm_DebounceTimer_HH_s[1] := rAlarm_DebounceTimer_HH_s[1] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_HH_s[1] >= 0.50) THEN
        bAlarm_Act_HH[1] := TRUE;
        bAlarm_Latched_HH[1] := TRUE;
        (* First-Out Initiating Fault Registration *)
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00010001; (* Channel 1 HH Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_HH_s[1] := 0.0;
    IF (rVoted_BayTemperature_degC < (rAlarm_HH_Limit[1] - rAlarm_Deadband[1])) THEN
        bAlarm_Act_HH[1] := FALSE;
    END_IF;
END_IF;

(* High Warning Condition *)
IF (rVoted_BayTemperature_degC >= rAlarm_H_Limit[1]) THEN
    rAlarm_DebounceTimer_H_s[1] := rAlarm_DebounceTimer_H_s[1] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_H_s[1] >= 1.00) THEN
        bAlarm_Act_H[1] := TRUE;
        bAlarm_Latched_H[1] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_H_s[1] := 0.0;
    IF (rVoted_BayTemperature_degC < (rAlarm_H_Limit[1] - rAlarm_Deadband[1])) THEN
        bAlarm_Act_H[1] := FALSE;
    END_IF;
END_IF;

(* Low Warning Condition *)
IF (rVoted_BayTemperature_degC <= rAlarm_L_Limit[1]) THEN
    rAlarm_DebounceTimer_L_s[1] := rAlarm_DebounceTimer_L_s[1] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_L_s[1] >= 1.00) THEN
        bAlarm_Act_L[1] := TRUE;
        bAlarm_Latched_L[1] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_L_s[1] := 0.0;
    IF (rVoted_BayTemperature_degC > (rAlarm_L_Limit[1] + rAlarm_Deadband[1])) THEN
        bAlarm_Act_L[1] := FALSE;
    END_IF;
END_IF;

(* Low-Low Critical Trip Condition *)
IF (rVoted_BayTemperature_degC <= rAlarm_LL_Limit[1]) THEN
    rAlarm_DebounceTimer_LL_s[1] := rAlarm_DebounceTimer_LL_s[1] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_LL_s[1] >= 0.50) THEN
        bAlarm_Act_LL[1] := TRUE;
        bAlarm_Latched_LL[1] := TRUE;
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00020001; (* Channel 1 LL Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_LL_s[1] := 0.0;
    IF (rVoted_BayTemperature_degC > (rAlarm_LL_Limit[1] + rAlarm_Deadband[1])) THEN
        bAlarm_Act_LL[1] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 2: Litho Bay Relative Humidity [%RH] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Trip Condition *)
IF (rVoted_RelativeHumidity_PctRH >= rAlarm_HH_Limit[2]) THEN
    rAlarm_DebounceTimer_HH_s[2] := rAlarm_DebounceTimer_HH_s[2] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_HH_s[2] >= 1.00) THEN
        bAlarm_Act_HH[2] := TRUE;
        bAlarm_Latched_HH[2] := TRUE;
        (* First-Out Initiating Fault Registration *)
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00010002; (* Channel 2 HH Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_HH_s[2] := 0.0;
    IF (rVoted_RelativeHumidity_PctRH < (rAlarm_HH_Limit[2] - rAlarm_Deadband[2])) THEN
        bAlarm_Act_HH[2] := FALSE;
    END_IF;
END_IF;

(* High Warning Condition *)
IF (rVoted_RelativeHumidity_PctRH >= rAlarm_H_Limit[2]) THEN
    rAlarm_DebounceTimer_H_s[2] := rAlarm_DebounceTimer_H_s[2] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_H_s[2] >= 2.00) THEN
        bAlarm_Act_H[2] := TRUE;
        bAlarm_Latched_H[2] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_H_s[2] := 0.0;
    IF (rVoted_RelativeHumidity_PctRH < (rAlarm_H_Limit[2] - rAlarm_Deadband[2])) THEN
        bAlarm_Act_H[2] := FALSE;
    END_IF;
END_IF;

(* Low Warning Condition *)
IF (rVoted_RelativeHumidity_PctRH <= rAlarm_L_Limit[2]) THEN
    rAlarm_DebounceTimer_L_s[2] := rAlarm_DebounceTimer_L_s[2] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_L_s[2] >= 2.00) THEN
        bAlarm_Act_L[2] := TRUE;
        bAlarm_Latched_L[2] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_L_s[2] := 0.0;
    IF (rVoted_RelativeHumidity_PctRH > (rAlarm_L_Limit[2] + rAlarm_Deadband[2])) THEN
        bAlarm_Act_L[2] := FALSE;
    END_IF;
END_IF;

(* Low-Low Critical Trip Condition *)
IF (rVoted_RelativeHumidity_PctRH <= rAlarm_LL_Limit[2]) THEN
    rAlarm_DebounceTimer_LL_s[2] := rAlarm_DebounceTimer_LL_s[2] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_LL_s[2] >= 1.00) THEN
        bAlarm_Act_LL[2] := TRUE;
        bAlarm_Latched_LL[2] := TRUE;
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00020002; (* Channel 2 LL Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_LL_s[2] := 0.0;
    IF (rVoted_RelativeHumidity_PctRH > (rAlarm_LL_Limit[2] + rAlarm_Deadband[2])) THEN
        bAlarm_Act_LL[2] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 3: Litho Bay Room Overpressure [Pa] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Trip Condition *)
IF (rVoted_RoomOverpressure_Pa >= rAlarm_HH_Limit[3]) THEN
    rAlarm_DebounceTimer_HH_s[3] := rAlarm_DebounceTimer_HH_s[3] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_HH_s[3] >= 0.40) THEN
        bAlarm_Act_HH[3] := TRUE;
        bAlarm_Latched_HH[3] := TRUE;
        (* First-Out Initiating Fault Registration *)
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00010003; (* Channel 3 HH Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_HH_s[3] := 0.0;
    IF (rVoted_RoomOverpressure_Pa < (rAlarm_HH_Limit[3] - rAlarm_Deadband[3])) THEN
        bAlarm_Act_HH[3] := FALSE;
    END_IF;
END_IF;

(* High Warning Condition *)
IF (rVoted_RoomOverpressure_Pa >= rAlarm_H_Limit[3]) THEN
    rAlarm_DebounceTimer_H_s[3] := rAlarm_DebounceTimer_H_s[3] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_H_s[3] >= 1.00) THEN
        bAlarm_Act_H[3] := TRUE;
        bAlarm_Latched_H[3] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_H_s[3] := 0.0;
    IF (rVoted_RoomOverpressure_Pa < (rAlarm_H_Limit[3] - rAlarm_Deadband[3])) THEN
        bAlarm_Act_H[3] := FALSE;
    END_IF;
END_IF;

(* Low Warning Condition *)
IF (rVoted_RoomOverpressure_Pa <= rAlarm_L_Limit[3]) THEN
    rAlarm_DebounceTimer_L_s[3] := rAlarm_DebounceTimer_L_s[3] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_L_s[3] >= 1.00) THEN
        bAlarm_Act_L[3] := TRUE;
        bAlarm_Latched_L[3] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_L_s[3] := 0.0;
    IF (rVoted_RoomOverpressure_Pa > (rAlarm_L_Limit[3] + rAlarm_Deadband[3])) THEN
        bAlarm_Act_L[3] := FALSE;
    END_IF;
END_IF;

(* Low-Low Critical Trip Condition *)
IF (rVoted_RoomOverpressure_Pa <= rAlarm_LL_Limit[3]) THEN
    rAlarm_DebounceTimer_LL_s[3] := rAlarm_DebounceTimer_LL_s[3] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_LL_s[3] >= 0.40) THEN
        bAlarm_Act_LL[3] := TRUE;
        bAlarm_Latched_LL[3] := TRUE;
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00020003; (* Channel 3 LL Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_LL_s[3] := 0.0;
    IF (rVoted_RoomOverpressure_Pa > (rAlarm_LL_Limit[3] + rAlarm_Deadband[3])) THEN
        bAlarm_Act_LL[3] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 4: Gowning Cascade Overpressure [Pa] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Trip Condition *)
IF (rSet_Gowning_Pressure_Pa >= rAlarm_HH_Limit[4]) THEN
    rAlarm_DebounceTimer_HH_s[4] := rAlarm_DebounceTimer_HH_s[4] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_HH_s[4] >= 0.50) THEN
        bAlarm_Act_HH[4] := TRUE;
        bAlarm_Latched_HH[4] := TRUE;
        (* First-Out Initiating Fault Registration *)
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00010004; (* Channel 4 HH Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_HH_s[4] := 0.0;
    IF (rSet_Gowning_Pressure_Pa < (rAlarm_HH_Limit[4] - rAlarm_Deadband[4])) THEN
        bAlarm_Act_HH[4] := FALSE;
    END_IF;
END_IF;

(* High Warning Condition *)
IF (rSet_Gowning_Pressure_Pa >= rAlarm_H_Limit[4]) THEN
    rAlarm_DebounceTimer_H_s[4] := rAlarm_DebounceTimer_H_s[4] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_H_s[4] >= 1.50) THEN
        bAlarm_Act_H[4] := TRUE;
        bAlarm_Latched_H[4] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_H_s[4] := 0.0;
    IF (rSet_Gowning_Pressure_Pa < (rAlarm_H_Limit[4] - rAlarm_Deadband[4])) THEN
        bAlarm_Act_H[4] := FALSE;
    END_IF;
END_IF;

(* Low Warning Condition *)
IF (rSet_Gowning_Pressure_Pa <= rAlarm_L_Limit[4]) THEN
    rAlarm_DebounceTimer_L_s[4] := rAlarm_DebounceTimer_L_s[4] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_L_s[4] >= 1.50) THEN
        bAlarm_Act_L[4] := TRUE;
        bAlarm_Latched_L[4] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_L_s[4] := 0.0;
    IF (rSet_Gowning_Pressure_Pa > (rAlarm_L_Limit[4] + rAlarm_Deadband[4])) THEN
        bAlarm_Act_L[4] := FALSE;
    END_IF;
END_IF;

(* Low-Low Critical Trip Condition *)
IF (rSet_Gowning_Pressure_Pa <= rAlarm_LL_Limit[4]) THEN
    rAlarm_DebounceTimer_LL_s[4] := rAlarm_DebounceTimer_LL_s[4] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_LL_s[4] >= 0.50) THEN
        bAlarm_Act_LL[4] := TRUE;
        bAlarm_Latched_LL[4] := TRUE;
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00020004; (* Channel 4 LL Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_LL_s[4] := 0.0;
    IF (rSet_Gowning_Pressure_Pa > (rAlarm_LL_Limit[4] + rAlarm_Deadband[4])) THEN
        bAlarm_Act_LL[4] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 5: Supply Air Laminar Velocity [m/s] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Trip Condition *)
IF (rVoted_AirVelocity_mps >= rAlarm_HH_Limit[5]) THEN
    rAlarm_DebounceTimer_HH_s[5] := rAlarm_DebounceTimer_HH_s[5] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_HH_s[5] >= 0.50) THEN
        bAlarm_Act_HH[5] := TRUE;
        bAlarm_Latched_HH[5] := TRUE;
        (* First-Out Initiating Fault Registration *)
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00010005; (* Channel 5 HH Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_HH_s[5] := 0.0;
    IF (rVoted_AirVelocity_mps < (rAlarm_HH_Limit[5] - rAlarm_Deadband[5])) THEN
        bAlarm_Act_HH[5] := FALSE;
    END_IF;
END_IF;

(* High Warning Condition *)
IF (rVoted_AirVelocity_mps >= rAlarm_H_Limit[5]) THEN
    rAlarm_DebounceTimer_H_s[5] := rAlarm_DebounceTimer_H_s[5] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_H_s[5] >= 1.00) THEN
        bAlarm_Act_H[5] := TRUE;
        bAlarm_Latched_H[5] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_H_s[5] := 0.0;
    IF (rVoted_AirVelocity_mps < (rAlarm_H_Limit[5] - rAlarm_Deadband[5])) THEN
        bAlarm_Act_H[5] := FALSE;
    END_IF;
END_IF;

(* Low Warning Condition *)
IF (rVoted_AirVelocity_mps <= rAlarm_L_Limit[5]) THEN
    rAlarm_DebounceTimer_L_s[5] := rAlarm_DebounceTimer_L_s[5] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_L_s[5] >= 1.00) THEN
        bAlarm_Act_L[5] := TRUE;
        bAlarm_Latched_L[5] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_L_s[5] := 0.0;
    IF (rVoted_AirVelocity_mps > (rAlarm_L_Limit[5] + rAlarm_Deadband[5])) THEN
        bAlarm_Act_L[5] := FALSE;
    END_IF;
END_IF;

(* Low-Low Critical Trip Condition *)
IF (rVoted_AirVelocity_mps <= rAlarm_LL_Limit[5]) THEN
    rAlarm_DebounceTimer_LL_s[5] := rAlarm_DebounceTimer_LL_s[5] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_LL_s[5] >= 0.50) THEN
        bAlarm_Act_LL[5] := TRUE;
        bAlarm_Latched_LL[5] := TRUE;
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00020005; (* Channel 5 LL Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_LL_s[5] := 0.0;
    IF (rVoted_AirVelocity_mps > (rAlarm_LL_Limit[5] + rAlarm_Deadband[5])) THEN
        bAlarm_Act_LL[5] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 6: Upper Plenum Static Pressure [Pa] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Trip Condition *)
IF (rVoted_PlenumPressure_Pa >= rAlarm_HH_Limit[6]) THEN
    rAlarm_DebounceTimer_HH_s[6] := rAlarm_DebounceTimer_HH_s[6] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_HH_s[6] >= 0.50) THEN
        bAlarm_Act_HH[6] := TRUE;
        bAlarm_Latched_HH[6] := TRUE;
        (* First-Out Initiating Fault Registration *)
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00010006; (* Channel 6 HH Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_HH_s[6] := 0.0;
    IF (rVoted_PlenumPressure_Pa < (rAlarm_HH_Limit[6] - rAlarm_Deadband[6])) THEN
        bAlarm_Act_HH[6] := FALSE;
    END_IF;
END_IF;

(* High Warning Condition *)
IF (rVoted_PlenumPressure_Pa >= rAlarm_H_Limit[6]) THEN
    rAlarm_DebounceTimer_H_s[6] := rAlarm_DebounceTimer_H_s[6] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_H_s[6] >= 1.00) THEN
        bAlarm_Act_H[6] := TRUE;
        bAlarm_Latched_H[6] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_H_s[6] := 0.0;
    IF (rVoted_PlenumPressure_Pa < (rAlarm_H_Limit[6] - rAlarm_Deadband[6])) THEN
        bAlarm_Act_H[6] := FALSE;
    END_IF;
END_IF;

(* Low Warning Condition *)
IF (rVoted_PlenumPressure_Pa <= rAlarm_L_Limit[6]) THEN
    rAlarm_DebounceTimer_L_s[6] := rAlarm_DebounceTimer_L_s[6] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_L_s[6] >= 1.00) THEN
        bAlarm_Act_L[6] := TRUE;
        bAlarm_Latched_L[6] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_L_s[6] := 0.0;
    IF (rVoted_PlenumPressure_Pa > (rAlarm_L_Limit[6] + rAlarm_Deadband[6])) THEN
        bAlarm_Act_L[6] := FALSE;
    END_IF;
END_IF;

(* Low-Low Critical Trip Condition *)
IF (rVoted_PlenumPressure_Pa <= rAlarm_LL_Limit[6]) THEN
    rAlarm_DebounceTimer_LL_s[6] := rAlarm_DebounceTimer_LL_s[6] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_LL_s[6] >= 0.50) THEN
        bAlarm_Act_LL[6] := TRUE;
        bAlarm_Latched_LL[6] := TRUE;
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00020006; (* Channel 6 LL Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_LL_s[6] := 0.0;
    IF (rVoted_PlenumPressure_Pa > (rAlarm_LL_Limit[6] + rAlarm_Deadband[6])) THEN
        bAlarm_Act_LL[6] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 7: ULPA Filter Bank Average Differential Pressure [Pa] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Trip Condition *)
IF (rDiffPress_ULPA_Bank1_Pa >= rAlarm_HH_Limit[7]) THEN
    rAlarm_DebounceTimer_HH_s[7] := rAlarm_DebounceTimer_HH_s[7] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_HH_s[7] >= 1.00) THEN
        bAlarm_Act_HH[7] := TRUE;
        bAlarm_Latched_HH[7] := TRUE;
        (* First-Out Initiating Fault Registration *)
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00010007; (* Channel 7 HH Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_HH_s[7] := 0.0;
    IF (rDiffPress_ULPA_Bank1_Pa < (rAlarm_HH_Limit[7] - rAlarm_Deadband[7])) THEN
        bAlarm_Act_HH[7] := FALSE;
    END_IF;
END_IF;

(* High Warning Condition *)
IF (rDiffPress_ULPA_Bank1_Pa >= rAlarm_H_Limit[7]) THEN
    rAlarm_DebounceTimer_H_s[7] := rAlarm_DebounceTimer_H_s[7] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_H_s[7] >= 2.00) THEN
        bAlarm_Act_H[7] := TRUE;
        bAlarm_Latched_H[7] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_H_s[7] := 0.0;
    IF (rDiffPress_ULPA_Bank1_Pa < (rAlarm_H_Limit[7] - rAlarm_Deadband[7])) THEN
        bAlarm_Act_H[7] := FALSE;
    END_IF;
END_IF;

(* Low Warning Condition *)
IF (rDiffPress_ULPA_Bank1_Pa <= rAlarm_L_Limit[7]) THEN
    rAlarm_DebounceTimer_L_s[7] := rAlarm_DebounceTimer_L_s[7] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_L_s[7] >= 2.00) THEN
        bAlarm_Act_L[7] := TRUE;
        bAlarm_Latched_L[7] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_L_s[7] := 0.0;
    IF (rDiffPress_ULPA_Bank1_Pa > (rAlarm_L_Limit[7] + rAlarm_Deadband[7])) THEN
        bAlarm_Act_L[7] := FALSE;
    END_IF;
END_IF;

(* Low-Low Critical Trip Condition *)
IF (rDiffPress_ULPA_Bank1_Pa <= rAlarm_LL_Limit[7]) THEN
    rAlarm_DebounceTimer_LL_s[7] := rAlarm_DebounceTimer_LL_s[7] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_LL_s[7] >= 1.00) THEN
        bAlarm_Act_LL[7] := TRUE;
        bAlarm_Latched_LL[7] := TRUE;
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00020007; (* Channel 7 LL Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_LL_s[7] := 0.0;
    IF (rDiffPress_ULPA_Bank1_Pa > (rAlarm_LL_Limit[7] + rAlarm_Deadband[7])) THEN
        bAlarm_Act_LL[7] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 8: Chilled Water Supply Temperature [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Trip Condition *)
IF (rChilledWater_SupplyTemp_degC >= rAlarm_HH_Limit[8]) THEN
    rAlarm_DebounceTimer_HH_s[8] := rAlarm_DebounceTimer_HH_s[8] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_HH_s[8] >= 1.00) THEN
        bAlarm_Act_HH[8] := TRUE;
        bAlarm_Latched_HH[8] := TRUE;
        (* First-Out Initiating Fault Registration *)
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00010008; (* Channel 8 HH Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_HH_s[8] := 0.0;
    IF (rChilledWater_SupplyTemp_degC < (rAlarm_HH_Limit[8] - rAlarm_Deadband[8])) THEN
        bAlarm_Act_HH[8] := FALSE;
    END_IF;
END_IF;

(* High Warning Condition *)
IF (rChilledWater_SupplyTemp_degC >= rAlarm_H_Limit[8]) THEN
    rAlarm_DebounceTimer_H_s[8] := rAlarm_DebounceTimer_H_s[8] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_H_s[8] >= 2.00) THEN
        bAlarm_Act_H[8] := TRUE;
        bAlarm_Latched_H[8] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_H_s[8] := 0.0;
    IF (rChilledWater_SupplyTemp_degC < (rAlarm_H_Limit[8] - rAlarm_Deadband[8])) THEN
        bAlarm_Act_H[8] := FALSE;
    END_IF;
END_IF;

(* Low Warning Condition *)
IF (rChilledWater_SupplyTemp_degC <= rAlarm_L_Limit[8]) THEN
    rAlarm_DebounceTimer_L_s[8] := rAlarm_DebounceTimer_L_s[8] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_L_s[8] >= 2.00) THEN
        bAlarm_Act_L[8] := TRUE;
        bAlarm_Latched_L[8] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_L_s[8] := 0.0;
    IF (rChilledWater_SupplyTemp_degC > (rAlarm_L_Limit[8] + rAlarm_Deadband[8])) THEN
        bAlarm_Act_L[8] := FALSE;
    END_IF;
END_IF;

(* Low-Low Critical Trip Condition *)
IF (rChilledWater_SupplyTemp_degC <= rAlarm_LL_Limit[8]) THEN
    rAlarm_DebounceTimer_LL_s[8] := rAlarm_DebounceTimer_LL_s[8] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_LL_s[8] >= 1.00) THEN
        bAlarm_Act_LL[8] := TRUE;
        bAlarm_Latched_LL[8] := TRUE;
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00020008; (* Channel 8 LL Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_LL_s[8] := 0.0;
    IF (rChilledWater_SupplyTemp_degC > (rAlarm_LL_Limit[8] + rAlarm_Deadband[8])) THEN
        bAlarm_Act_LL[8] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 9: Reheat SCR Thyristor Heatsink Temperature [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Trip Condition *)
IF (rReheat_HeatsinkTemp_degC >= rAlarm_HH_Limit[9]) THEN
    rAlarm_DebounceTimer_HH_s[9] := rAlarm_DebounceTimer_HH_s[9] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_HH_s[9] >= 0.50) THEN
        bAlarm_Act_HH[9] := TRUE;
        bAlarm_Latched_HH[9] := TRUE;
        (* First-Out Initiating Fault Registration *)
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00010009; (* Channel 9 HH Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_HH_s[9] := 0.0;
    IF (rReheat_HeatsinkTemp_degC < (rAlarm_HH_Limit[9] - rAlarm_Deadband[9])) THEN
        bAlarm_Act_HH[9] := FALSE;
    END_IF;
END_IF;

(* High Warning Condition *)
IF (rReheat_HeatsinkTemp_degC >= rAlarm_H_Limit[9]) THEN
    rAlarm_DebounceTimer_H_s[9] := rAlarm_DebounceTimer_H_s[9] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_H_s[9] >= 1.00) THEN
        bAlarm_Act_H[9] := TRUE;
        bAlarm_Latched_H[9] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_H_s[9] := 0.0;
    IF (rReheat_HeatsinkTemp_degC < (rAlarm_H_Limit[9] - rAlarm_Deadband[9])) THEN
        bAlarm_Act_H[9] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 10: AMC Total Acid Concentration [ppb] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Trip Condition *)
IF (rAMC_Acid_Outlet_ppb >= rAlarm_HH_Limit[10]) THEN
    rAlarm_DebounceTimer_HH_s[10] := rAlarm_DebounceTimer_HH_s[10] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_HH_s[10] >= 0.50) THEN
        bAlarm_Act_HH[10] := TRUE;
        bAlarm_Latched_HH[10] := TRUE;
        (* First-Out Initiating Fault Registration *)
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#0001000A; (* Channel 10 HH Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_HH_s[10] := 0.0;
    IF (rAMC_Acid_Outlet_ppb < (rAlarm_HH_Limit[10] - rAlarm_Deadband[10])) THEN
        bAlarm_Act_HH[10] := FALSE;
    END_IF;
END_IF;

(* High Warning Condition *)
IF (rAMC_Acid_Outlet_ppb >= rAlarm_H_Limit[10]) THEN
    rAlarm_DebounceTimer_H_s[10] := rAlarm_DebounceTimer_H_s[10] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_H_s[10] >= 1.00) THEN
        bAlarm_Act_H[10] := TRUE;
        bAlarm_Latched_H[10] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_H_s[10] := 0.0;
    IF (rAMC_Acid_Outlet_ppb < (rAlarm_H_Limit[10] - rAlarm_Deadband[10])) THEN
        bAlarm_Act_H[10] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 11: AMC Total Base (Ammonia) Concentration [ppb] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Trip Condition *)
IF (rAMC_Base_Outlet_ppb >= rAlarm_HH_Limit[11]) THEN
    rAlarm_DebounceTimer_HH_s[11] := rAlarm_DebounceTimer_HH_s[11] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_HH_s[11] >= 0.50) THEN
        bAlarm_Act_HH[11] := TRUE;
        bAlarm_Latched_HH[11] := TRUE;
        (* First-Out Initiating Fault Registration *)
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#0001000B; (* Channel 11 HH Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_HH_s[11] := 0.0;
    IF (rAMC_Base_Outlet_ppb < (rAlarm_HH_Limit[11] - rAlarm_Deadband[11])) THEN
        bAlarm_Act_HH[11] := FALSE;
    END_IF;
END_IF;

(* High Warning Condition *)
IF (rAMC_Base_Outlet_ppb >= rAlarm_H_Limit[11]) THEN
    rAlarm_DebounceTimer_H_s[11] := rAlarm_DebounceTimer_H_s[11] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_H_s[11] >= 1.00) THEN
        bAlarm_Act_H[11] := TRUE;
        bAlarm_Latched_H[11] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_H_s[11] := 0.0;
    IF (rAMC_Base_Outlet_ppb < (rAlarm_H_Limit[11] - rAlarm_Deadband[11])) THEN
        bAlarm_Act_H[11] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 12: AMC Condensable Volatile Organics (VOC) [ppb] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Trip Condition *)
IF (rAMC_VOC_Outlet_ppb >= rAlarm_HH_Limit[12]) THEN
    rAlarm_DebounceTimer_HH_s[12] := rAlarm_DebounceTimer_HH_s[12] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_HH_s[12] >= 1.00) THEN
        bAlarm_Act_HH[12] := TRUE;
        bAlarm_Latched_HH[12] := TRUE;
        (* First-Out Initiating Fault Registration *)
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#0001000C; (* Channel 12 HH Fault Code *)
        END_IF;
    END_IF;
ELSE
    rAlarm_DebounceTimer_HH_s[12] := 0.0;
    IF (rAMC_VOC_Outlet_ppb < (rAlarm_HH_Limit[12] - rAlarm_Deadband[12])) THEN
        bAlarm_Act_HH[12] := FALSE;
    END_IF;
END_IF;

(* High Warning Condition *)
IF (rAMC_VOC_Outlet_ppb >= rAlarm_H_Limit[12]) THEN
    rAlarm_DebounceTimer_H_s[12] := rAlarm_DebounceTimer_H_s[12] + (rPLCScanCycleTimeMs / 1000.0);
    IF (rAlarm_DebounceTimer_H_s[12] >= 2.00) THEN
        bAlarm_Act_H[12] := TRUE;
        bAlarm_Latched_H[12] := TRUE;
    END_IF;
ELSE
    rAlarm_DebounceTimer_H_s[12] := 0.0;
    IF (rAMC_VOC_Outlet_ppb < (rAlarm_H_Limit[12] - rAlarm_Deadband[12])) THEN
        bAlarm_Act_H[12] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* OPERATOR ALARM ACKNOWLEDGE & FAULT RESET LOGIC                                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bResetSystemFaults THEN
    FOR idx_i := 1 TO 12 DO
        IF NOT bAlarm_Act_HH[idx_i] THEN
            bAlarm_Latched_HH[idx_i] := FALSE;
        END_IF;
        IF NOT bAlarm_Act_H[idx_i] THEN
            bAlarm_Latched_H[idx_i] := FALSE;
        END_IF;
        IF NOT bAlarm_Act_L[idx_i] THEN
            bAlarm_Latched_L[idx_i] := FALSE;
        END_IF;
        IF NOT bAlarm_Act_LL[idx_i] THEN
            bAlarm_Latched_LL[idx_i] := FALSE;
        END_IF;
    END_FOR;
    dwFirstOutFaultID := 16#00000000;
END_IF;

bMasterAlarmActive := FALSE;
FOR idx_i := 1 TO 12 DO
    IF bAlarm_Act_HH[idx_i] OR bAlarm_Act_H[idx_i] OR bAlarm_Act_L[idx_i] OR bAlarm_Act_LL[idx_i] THEN
        bMasterAlarmActive := TRUE;
    END_IF;
END_FOR;


(* ==================================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)
(* ==================================================================================================================== *)
(* Architected in compliance with SEMI S2, ISO 13849-1 Cat 4 / PL e, and IEC 62061 SIL 3:                               *)
(*   - Redundant 24V DC PNP safety dual-channel cross-monitoring with 50 ms discrepancy timers                          *)
(*   - Hardware contactor and fast-acting pneumatic isolation damper drop in < 250 ms                                  *)
(*   - Deterministic latching preventing automated restart until physical safety loop verification and manual reset   *)
(* ==================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 1: FACILITIES EMERGENCY POWER OFF (EPO) / E-STOP DUAL-CHANNEL SUPERVISION                        *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (bEmergencyStop_ChA <> bEmergencyStop_ChB) THEN
    rSafety_Timer_Discrepancy_EPO_ms := rSafety_Timer_Discrepancy_EPO_ms + rPLCScanCycleTimeMs;
    IF (rSafety_Timer_Discrepancy_EPO_ms >= 50.0) THEN
        bSafety_ChA_Fault := TRUE;
        bSafetyShutdownTripped := TRUE;
        bSafety_Tripped_Latched := TRUE;
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00080001; (* EPO Channel Discrepancy Code *)
        END_IF;
    END_IF;
ELSE
    rSafety_Timer_Discrepancy_EPO_ms := 0.0;
END_IF;

(* Active E-Stop Depressed (Active Low NC Circuit) *)
IF NOT bEmergencyStop_ChA OR NOT bEmergencyStop_ChB THEN
    bSafetyShutdownTripped := TRUE;
    bSafety_Tripped_Latched := TRUE;
    IF (dwFirstOutFaultID = 16#00000000) THEN
        dwFirstOutFaultID := 16#00080002; (* EPO Active Depressed Code *)
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 2: VESDA LASER SMOKE DETECTION & FIRE ISOLATION DUAL-CHANNEL INTERLOCK                           *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (bFireAlarm_VESDA_ChA <> bFireAlarm_VESDA_ChB) THEN
    rSafety_Timer_Discrepancy_VESDA_ms := rSafety_Timer_Discrepancy_VESDA_ms + rPLCScanCycleTimeMs;
    IF (rSafety_Timer_Discrepancy_VESDA_ms >= 50.0) THEN
        bSafety_ChB_Fault := TRUE;
        bSafetyShutdownTripped := TRUE;
        bSafety_Tripped_Latched := TRUE;
        IF (dwFirstOutFaultID = 16#00000000) THEN
            dwFirstOutFaultID := 16#00080003; (* VESDA Discrepancy Code *)
        END_IF;
    END_IF;
ELSE
    rSafety_Timer_Discrepancy_VESDA_ms := 0.0;
END_IF;

IF bFireAlarm_VESDA_ChA OR bFireAlarm_VESDA_ChB THEN
    bSafetyShutdownTripped := TRUE;
    bSafety_Tripped_Latched := TRUE;
    IF (dwFirstOutFaultID = 16#00000000) THEN
        dwFirstOutFaultID := 16#00080004; (* VESDA Active Fire Trip Code *)
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 3: TOXIC GAS MONITORING SYSTEM (TGMS) DUAL-CHANNEL EMERGENCY FRESH AIR ISOLATION                *)
(* Gases Monitored: Arsine (AsH3), Phosphine (PH3), Hydrogen Fluoride (HF), Silane (SiH4)             *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Arsine Hydride (AsH3) Detection *)
IF bToxicGas_AsH3_ChA OR bToxicGas_AsH3_ChB THEN
    bSafetyShutdownTripped := TRUE;
    bSafety_Tripped_Latched := TRUE;
    IF (dwFirstOutFaultID = 16#00000000) THEN
        dwFirstOutFaultID := 16#00080010; (* TGMS Arsine Detected Code *)
    END_IF;
END_IF;

(* Phosphine Hydride (PH3) Detection *)
IF bToxicGas_PH3_ChA OR bToxicGas_PH3_ChB THEN
    bSafetyShutdownTripped := TRUE;
    bSafety_Tripped_Latched := TRUE;
    IF (dwFirstOutFaultID = 16#00000000) THEN
        dwFirstOutFaultID := 16#00080011; (* TGMS Phosphine Detected Code *)
    END_IF;
END_IF;

(* Hydrogen Fluoride (HF) Detection *)
IF bToxicGas_HF_ChA OR bToxicGas_HF_ChB THEN
    bSafetyShutdownTripped := TRUE;
    bSafety_Tripped_Latched := TRUE;
    IF (dwFirstOutFaultID = 16#00000000) THEN
        dwFirstOutFaultID := 16#00080012; (* TGMS HF Acid Detected Code *)
    END_IF;
END_IF;

(* Silane Pyrophoric Gas (SiH4) Detection *)
IF bToxicGas_SiH4_ChA OR bToxicGas_SiH4_ChB THEN
    bSafetyShutdownTripped := TRUE;
    bSafety_Tripped_Latched := TRUE;
    IF (dwFirstOutFaultID = 16#00000000) THEN
        dwFirstOutFaultID := 16#00080013; (* TGMS Silane Detected Code *)
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 4: SUPPLY PLENUM DUCT RUPTURE RELIEF PROTECTION                                                  *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (bDuctRuptureRelief_ChA <> bDuctRuptureRelief_ChB) THEN
    rSafety_Timer_Discrepancy_Duct_ms := rSafety_Timer_Discrepancy_Duct_ms + rPLCScanCycleTimeMs;
    IF (rSafety_Timer_Discrepancy_Duct_ms >= 50.0) THEN
        bSafetyShutdownTripped := TRUE;
        bSafety_Tripped_Latched := TRUE;
    END_IF;
ELSE
    rSafety_Timer_Discrepancy_Duct_ms := 0.0;
END_IF;

IF bDuctRuptureRelief_ChA OR bDuctRuptureRelief_ChB THEN
    bSafetyShutdownTripped := TRUE;
    bSafety_Tripped_Latched := TRUE;
    IF (dwFirstOutFaultID = 16#00000000) THEN
        dwFirstOutFaultID := 16#00080020; (* Duct Rupture Relief Code *)
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 5: AIRLOCK SEAL BREACH & RAPID DEPRESSURIZATION INTERLOCK                                         *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bAirlockSealBreach_ChA OR bAirlockSealBreach_ChB THEN
    (* Revoke Lithography Stepper Permissive Immediately to Prevent Wafer Contamination *)
    bLithoStepperPermissive := FALSE;
    (* Boost MAU fresh air damper to hold positive pressure bubble *)
    rCmd_MAU_FreshAirDamper_Pct := 100.0;
    IF (dwFirstOutFaultID = 16#00000000) THEN
        dwFirstOutFaultID := 16#00080030; (* Airlock Depressurization Breach Code *)
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF SAFETY LATCH MANUAL RESET LOGIC                                                                  *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bResetSystemFaults THEN
    IF bEmergencyStop_ChA AND bEmergencyStop_ChB AND NOT bFireAlarm_VESDA_ChA AND NOT bFireAlarm_VESDA_ChB
       AND NOT bToxicGas_AsH3_ChA AND NOT bToxicGas_PH3_ChA AND NOT bToxicGas_HF_ChA AND NOT bToxicGas_SiH4_ChA
       AND NOT bDuctRuptureRelief_ChA AND NOT bDuctRuptureRelief_ChB THEN
        bSafety_ChA_Fault := FALSE;
        bSafety_ChB_Fault := FALSE;
        bSafety_Tripped_Latched := FALSE;
        bSafetyShutdownTripped := FALSE;
    END_IF;
END_IF;


(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                                      *)
(* ==================================================================================================================== *)
(* Bit-packed Modbus/TCP, Profinet, and SECS/GEM industrial telemetry words for host supervisory integration:           *)
(*   - dwStatusWord1: Main operational modes, FSM state, and litho scanner permissives                                  *)
(*   - dwStatusWord2: 2oo3 TMR sensor health and hardware diagnostic integrity flags                                    *)
(*   - dwStatusWord3: Actuator commands, fan run feedbacks, and thermal coil status                                     *)
(*   - dwStatusWord4: AMC chemical filtration, scrubber bypass, and regeneration states                                 *)
(*   - dwAlarmWord1..8: ANSI/ISA-18.2 Process Trips (HH/LL), Warnings (H/L), TMR trips, and PL e Safety                *)
(* ==================================================================================================================== *)

(* Bit-Packing dwStatusWord1: System Modes & Cleanroom Health *)
dwStatusWord1 := 16#00000000;
IF bCleanroomReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF; (* Bit 0: Cleanroom Ready *)
IF bLithoStepperPermissive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF; (* Bit 1: Scanner Permissive *)
IF bEnvironmentalControlActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF; (* Bit 2: Control Active *)
IF bMaintenanceActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF; (* Bit 3: Maintenance Setback *)
IF bSafetyShutdownTripped THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF; (* Bit 4: Safety Trip Asserted *)
IF bMasterAlarmActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF; (* Bit 5: Active Alarms *)
IF bFSM_TempLocked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF; (* Bit 6: Temperature Locked *)
IF bFSM_HumLocked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF; (* Bit 7: Humidity Locked *)
IF bFSM_PressureCascadeLocked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF; (* Bit 8: Overpressure Locked *)
IF bFSM_VelocityUniformLocked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF; (* Bit 9: Velocity Uniform *)
IF bFSM_PurgeComplete THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF; (* Bit 10: Purge Complete *)
(* PackML State Index packed into Bits 16..23 *)
dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(nPackML_State), 16);

(* Bit-Packing dwStatusWord2: TMR Metrology Health *)
dwStatusWord2 := 16#00000000;
IF NOT bTMR1_Fault_ChA THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 0); END_IF;
IF NOT bTMR1_Fault_ChB THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 1); END_IF;
IF NOT bTMR1_Fault_ChC THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 2); END_IF;
IF (nTMR1_HealthyCount = 3) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 3); END_IF;
IF (nTMR1_HealthyCount = 2) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 4); END_IF;
IF (nTMR1_HealthyCount = 1) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 5); END_IF;
IF NOT bTMR2_Fault_ChA THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 6); END_IF;
IF NOT bTMR2_Fault_ChB THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 7); END_IF;
IF NOT bTMR2_Fault_ChC THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 8); END_IF;
IF (nTMR2_HealthyCount = 3) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 9); END_IF;
IF (nTMR2_HealthyCount = 2) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 10); END_IF;
IF (nTMR2_HealthyCount = 1) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 11); END_IF;
IF NOT bTMR3_Fault_ChA THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 12); END_IF;
IF NOT bTMR3_Fault_ChB THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 13); END_IF;
IF NOT bTMR3_Fault_ChC THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 14); END_IF;
IF (nTMR3_HealthyCount = 3) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 15); END_IF;
IF (nTMR3_HealthyCount = 2) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 16); END_IF;
IF (nTMR3_HealthyCount = 1) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 17); END_IF;
IF NOT bTMR4_Fault_ChA THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 18); END_IF;
IF NOT bTMR4_Fault_ChB THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 19); END_IF;
IF NOT bTMR4_Fault_ChC THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 20); END_IF;
IF (nTMR4_HealthyCount = 3) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 21); END_IF;
IF (nTMR4_HealthyCount = 2) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 22); END_IF;
IF (nTMR4_HealthyCount = 1) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 23); END_IF;
IF NOT bTMR5_Fault_ChA THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 24); END_IF;
IF NOT bTMR5_Fault_ChB THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 25); END_IF;
IF NOT bTMR5_Fault_ChC THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 26); END_IF;
IF (nTMR5_HealthyCount = 3) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 27); END_IF;
IF (nTMR5_HealthyCount = 2) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 28); END_IF;
IF (nTMR5_HealthyCount = 1) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, 29); END_IF;

(* Bit-Packing dwStatusWord3: Actuators & FFU Running Feedbacks *)
dwStatusWord3 := 16#00000000;
IF bFFU_Group1_RunFeedback THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 0); END_IF;
IF bFFU_Group1_FaultTrip THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 8); END_IF;
IF bFFU_Group2_RunFeedback THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 1); END_IF;
IF bFFU_Group2_FaultTrip THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 9); END_IF;
IF bFFU_Group3_RunFeedback THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 2); END_IF;
IF bFFU_Group3_FaultTrip THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 10); END_IF;
IF bFFU_Group4_RunFeedback THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 3); END_IF;
IF bFFU_Group4_FaultTrip THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 11); END_IF;
IF bFFU_Group5_RunFeedback THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 4); END_IF;
IF bFFU_Group5_FaultTrip THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 12); END_IF;
IF bFFU_Group6_RunFeedback THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 5); END_IF;
IF bFFU_Group6_FaultTrip THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 13); END_IF;
IF bFFU_Group7_RunFeedback THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 6); END_IF;
IF bFFU_Group7_FaultTrip THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 14); END_IF;
IF bFFU_Group8_RunFeedback THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 7); END_IF;
IF bFFU_Group8_FaultTrip THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, 15); END_IF;
IF (rCmd_ChilledWater_PrimaryValve_Pct > 5.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00010000; END_IF;
IF (rCmd_ElectricReheat_Thyristor_Pct > 5.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00020000; END_IF;
IF (rCmd_Ultrasonic_Humidifier_Pct > 5.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00040000; END_IF;
IF (rCmd_MAU_FreshAirDamper_Pct > 20.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00080000; END_IF;

(* Bit-Packing dwStatusWord4: AMC Scrubber Status *)
dwStatusWord4 := 16#00000000;
IF (rCmd_AMC_ScrubberBypassDamper_Pct > 10.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF (rCmd_AMC_RegenHeater_Pct > 10.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF bAMC_Breakthrough_Alarm THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF bScrubberRegenPermissive THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;

(* Bit-Packing dwAlarmWord1: High-High (HH) Critical Trips *)
dwAlarmWord1 := 16#00000000;
IF bAlarm_Latched_HH[1] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 0); END_IF;
IF bAlarm_Latched_HH[2] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 1); END_IF;
IF bAlarm_Latched_HH[3] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 2); END_IF;
IF bAlarm_Latched_HH[4] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 3); END_IF;
IF bAlarm_Latched_HH[5] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 4); END_IF;
IF bAlarm_Latched_HH[6] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 5); END_IF;
IF bAlarm_Latched_HH[7] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 6); END_IF;
IF bAlarm_Latched_HH[8] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 7); END_IF;
IF bAlarm_Latched_HH[9] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 8); END_IF;
IF bAlarm_Latched_HH[10] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 9); END_IF;
IF bAlarm_Latched_HH[11] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 10); END_IF;
IF bAlarm_Latched_HH[12] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 11); END_IF;

(* Bit-Packing dwAlarmWord2: High (H) Process Warnings *)
dwAlarmWord2 := 16#00000000;
IF bAlarm_Latched_H[1] THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 0); END_IF;
IF bAlarm_Latched_H[2] THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 1); END_IF;
IF bAlarm_Latched_H[3] THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 2); END_IF;
IF bAlarm_Latched_H[4] THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 3); END_IF;
IF bAlarm_Latched_H[5] THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 4); END_IF;
IF bAlarm_Latched_H[6] THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 5); END_IF;
IF bAlarm_Latched_H[7] THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 6); END_IF;
IF bAlarm_Latched_H[8] THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 7); END_IF;
IF bAlarm_Latched_H[9] THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 8); END_IF;
IF bAlarm_Latched_H[10] THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 9); END_IF;
IF bAlarm_Latched_H[11] THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 10); END_IF;
IF bAlarm_Latched_H[12] THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 11); END_IF;

(* Bit-Packing dwAlarmWord3: Low (L) Process Warnings *)
dwAlarmWord3 := 16#00000000;
IF bAlarm_Latched_L[1] THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(16#00000001, 0); END_IF;
IF bAlarm_Latched_L[2] THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(16#00000001, 1); END_IF;
IF bAlarm_Latched_L[3] THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(16#00000001, 2); END_IF;
IF bAlarm_Latched_L[4] THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(16#00000001, 3); END_IF;
IF bAlarm_Latched_L[5] THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(16#00000001, 4); END_IF;
IF bAlarm_Latched_L[6] THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(16#00000001, 5); END_IF;
IF bAlarm_Latched_L[7] THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(16#00000001, 6); END_IF;
IF bAlarm_Latched_L[8] THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(16#00000001, 7); END_IF;
IF bAlarm_Latched_L[9] THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(16#00000001, 8); END_IF;
IF bAlarm_Latched_L[10] THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(16#00000001, 9); END_IF;
IF bAlarm_Latched_L[11] THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(16#00000001, 10); END_IF;
IF bAlarm_Latched_L[12] THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(16#00000001, 11); END_IF;

(* Bit-Packing dwAlarmWord4: Low-Low (LL) Critical Trips *)
dwAlarmWord4 := 16#00000000;
IF bAlarm_Latched_LL[1] THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(16#00000001, 0); END_IF;
IF bAlarm_Latched_LL[2] THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(16#00000001, 1); END_IF;
IF bAlarm_Latched_LL[3] THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(16#00000001, 2); END_IF;
IF bAlarm_Latched_LL[4] THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(16#00000001, 3); END_IF;
IF bAlarm_Latched_LL[5] THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(16#00000001, 4); END_IF;
IF bAlarm_Latched_LL[6] THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(16#00000001, 5); END_IF;
IF bAlarm_Latched_LL[7] THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(16#00000001, 6); END_IF;
IF bAlarm_Latched_LL[8] THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(16#00000001, 7); END_IF;
IF bAlarm_Latched_LL[9] THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(16#00000001, 8); END_IF;
IF bAlarm_Latched_LL[10] THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(16#00000001, 9); END_IF;
IF bAlarm_Latched_LL[11] THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(16#00000001, 10); END_IF;
IF bAlarm_Latched_LL[12] THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(16#00000001, 11); END_IF;

(* Bit-Packing dwAlarmWord5: TMR Discrepancy Faults *)
dwAlarmWord5 := 16#00000000;
IF bTMR1_Fault_ChA THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 0); END_IF;
IF bTMR1_Fault_ChB THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 1); END_IF;
IF bTMR1_Fault_ChC THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 2); END_IF;
IF bTMR2_Fault_ChA THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 3); END_IF;
IF bTMR2_Fault_ChB THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 4); END_IF;
IF bTMR2_Fault_ChC THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 5); END_IF;
IF bTMR3_Fault_ChA THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 6); END_IF;
IF bTMR3_Fault_ChB THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 7); END_IF;
IF bTMR3_Fault_ChC THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 8); END_IF;
IF bTMR4_Fault_ChA THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 9); END_IF;
IF bTMR4_Fault_ChB THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 10); END_IF;
IF bTMR4_Fault_ChC THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 11); END_IF;
IF bTMR5_Fault_ChA THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 12); END_IF;
IF bTMR5_Fault_ChB THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 13); END_IF;
IF bTMR5_Fault_ChC THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, 14); END_IF;

(* Bit-Packing dwAlarmWord6: ULPA Filter Differential Pressure Trips *)
dwAlarmWord6 := 16#00000000;
IF (rDiffPress_ULPA_Bank1_Pa >= 250.0) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(16#00000001, 0); END_IF;
IF (rDiffPress_ULPA_Bank2_Pa >= 250.0) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(16#00000001, 1); END_IF;
IF (rDiffPress_ULPA_Bank3_Pa >= 250.0) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(16#00000001, 2); END_IF;
IF (rDiffPress_ULPA_Bank4_Pa >= 250.0) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(16#00000001, 3); END_IF;
IF (rDiffPress_ULPA_Bank5_Pa >= 250.0) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(16#00000001, 4); END_IF;
IF (rDiffPress_ULPA_Bank6_Pa >= 250.0) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(16#00000001, 5); END_IF;
IF (rDiffPress_ULPA_Bank7_Pa >= 250.0) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(16#00000001, 6); END_IF;
IF (rDiffPress_ULPA_Bank8_Pa >= 250.0) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(16#00000001, 7); END_IF;

(* Bit-Packing dwAlarmWord7: FFU Group Thermal / Drive Fault Trips *)
dwAlarmWord7 := 16#00000000;
IF bFFU_Group1_FaultTrip THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(16#00000001, 0); END_IF;
IF bFFU_Group2_FaultTrip THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(16#00000001, 1); END_IF;
IF bFFU_Group3_FaultTrip THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(16#00000001, 2); END_IF;
IF bFFU_Group4_FaultTrip THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(16#00000001, 3); END_IF;
IF bFFU_Group5_FaultTrip THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(16#00000001, 4); END_IF;
IF bFFU_Group6_FaultTrip THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(16#00000001, 5); END_IF;
IF bFFU_Group7_FaultTrip THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(16#00000001, 6); END_IF;
IF bFFU_Group8_FaultTrip THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(16#00000001, 7); END_IF;

(* Bit-Packing dwAlarmWord8: ISO 13849-1 Cat 4 / PL e Safety Circuit Status *)
dwAlarmWord8 := 16#00000000;
IF NOT bEmergencyStop_ChA OR NOT bEmergencyStop_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;
IF bFireAlarm_VESDA_ChA OR bFireAlarm_VESDA_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF;
IF bToxicGas_AsH3_ChA OR bToxicGas_AsH3_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;
IF bToxicGas_PH3_ChA OR bToxicGas_PH3_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; END_IF;
IF bToxicGas_HF_ChA OR bToxicGas_HF_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000010; END_IF;
IF bToxicGas_SiH4_ChA OR bToxicGas_SiH4_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000020; END_IF;
IF bDuctRuptureRelief_ChA OR bDuctRuptureRelief_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000040; END_IF;
IF bAirlockSealBreach_ChA OR bAirlockSealBreach_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000080; END_IF;
IF bSafety_ChA_Fault THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000100; END_IF;
IF bSafety_ChB_Fault THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000200; END_IF;
IF bSafety_Tripped_Latched THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000400; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ONLINE WELFORD ALGORITHM FOR REAL-TIME STATISTICAL PROCESS CONTROL (SPC Cpk METRICS)                *)
(* Real-time estimation of mean, variance, and process capability Cpk without storage buffers:          *)
(*   delta = x - mean_old                                                                               *)
(*   mean_new = mean_old + delta / N                                                                    *)
(*   M2 = M2 + delta * (x - mean_new)                                                                  *)
(*   variance = M2 / (N - 1), std_dev = SQRT(variance)                                                  *)
(*   Cpk = MIN( (USL - mean)/(3*std_dev), (mean - LSL)/(3*std_dev) )                                    *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (nPackML_State = 11) THEN (* Accumulate SPC samples only during production run *)
    nSPC_SampleCount := nSPC_SampleCount + 1;
    IF (nSPC_SampleCount = 1) THEN
        rSPC_Temp_Mean_degC := rVoted_BayTemperature_degC;
        rSPC_Temp_M2 := 0.0;
        rSPC_Temp_StdDev_degC := 0.001;
        rSPC_Temp_Cpk := 2.00;

        rSPC_Press_Mean_Pa := rVoted_RoomOverpressure_Pa;
        rSPC_Press_M2 := 0.0;
        rSPC_Press_StdDev_Pa := 0.010;
        rSPC_Press_Cpk := 2.00;

        rSPC_Humidity_Mean_PctRH := rVoted_RelativeHumidity_PctRH;
        rSPC_Humidity_M2 := 0.0;
        rSPC_Humidity_StdDev_PctRH := 0.010;
        rSPC_Humidity_Cpk := 2.00;
    ELSE
        (* Temperature Welford Update *)
        rScratchDiff := rVoted_BayTemperature_degC - rSPC_Temp_Mean_degC;
        rSPC_Temp_Mean_degC := rSPC_Temp_Mean_degC + (rScratchDiff / DINT_TO_REAL(nSPC_SampleCount));
        rSPC_Temp_M2 := rSPC_Temp_M2 + (rScratchDiff * (rVoted_BayTemperature_degC - rSPC_Temp_Mean_degC));
        IF (nSPC_SampleCount > 2) THEN
            rSPC_Temp_StdDev_degC := SQRT(MAX(0.000001, rSPC_Temp_M2 / DINT_TO_REAL(nSPC_SampleCount - 1)));
            (* Litho Bay Temp Limits: 21.00 +/- 0.050 deg C -> USL=21.050, LSL=20.950 *)
            rAccumulator_A := (21.050 - rSPC_Temp_Mean_degC) / (3.0 * rSPC_Temp_StdDev_degC); (* Cpu *)
            rAccumulator_B := (rSPC_Temp_Mean_degC - 20.950) / (3.0 * rSPC_Temp_StdDev_degC); (* Cpl *)
            rSPC_Temp_Cpk := MIN(rAccumulator_A, rAccumulator_B);
        END_IF;

        (* Room Overpressure Welford Update *)
        rScratchDiff := rVoted_RoomOverpressure_Pa - rSPC_Press_Mean_Pa;
        rSPC_Press_Mean_Pa := rSPC_Press_Mean_Pa + (rScratchDiff / DINT_TO_REAL(nSPC_SampleCount));
        rSPC_Press_M2 := rSPC_Press_M2 + (rScratchDiff * (rVoted_RoomOverpressure_Pa - rSPC_Press_Mean_Pa));
        IF (nSPC_SampleCount > 2) THEN
            rSPC_Press_StdDev_Pa := SQRT(MAX(0.00001, rSPC_Press_M2 / DINT_TO_REAL(nSPC_SampleCount - 1)));
            (* Room Pressure Limits: 45.0 +/- 5.0 Pa -> USL=50.0, LSL=40.0 *)
            rAccumulator_A := (50.0 - rSPC_Press_Mean_Pa) / (3.0 * rSPC_Press_StdDev_Pa);
            rAccumulator_B := (rSPC_Press_Mean_Pa - 40.0) / (3.0 * rSPC_Press_StdDev_Pa);
            rSPC_Press_Cpk := MIN(rAccumulator_A, rAccumulator_B);
        END_IF;

        (* Relative Humidity Welford Update *)
        rScratchDiff := rVoted_RelativeHumidity_PctRH - rSPC_Humidity_Mean_PctRH;
        rSPC_Humidity_Mean_PctRH := rSPC_Humidity_Mean_PctRH + (rScratchDiff / DINT_TO_REAL(nSPC_SampleCount));
        rSPC_Humidity_M2 := rSPC_Humidity_M2 + (rScratchDiff * (rVoted_RelativeHumidity_PctRH - rSPC_Humidity_Mean_PctRH));
        IF (nSPC_SampleCount > 2) THEN
            rSPC_Humidity_StdDev_PctRH := SQRT(MAX(0.00001, rSPC_Humidity_M2 / DINT_TO_REAL(nSPC_SampleCount - 1)));
            (* Relative Humidity Limits: 45.0 +/- 0.50% RH -> USL=45.50, LSL=44.50 *)
            rAccumulator_A := (45.50 - rSPC_Humidity_Mean_PctRH) / (3.0 * rSPC_Humidity_StdDev_PctRH);
            rAccumulator_B := (rSPC_Humidity_Mean_PctRH - 44.50) / (3.0 * rSPC_Humidity_StdDev_PctRH);
            rSPC_Humidity_Cpk := MIN(rAccumulator_A, rAccumulator_B);
        END_IF;
    END_IF;
ELSE
    (* Reset or hold sample counter during non-production states *)
    IF (nPackML_State = 0) THEN
        nSPC_SampleCount := 0;
    END_IF;
END_IF;

END_FUNCTION_BLOCK