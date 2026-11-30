#!/usr/bin/env python3
"""
scratch/extruder_p1_vars.py
Generates the Header, VAR_INPUT, VAR_OUTPUT, and internal VAR declarations
for FB_Plastics_TwinScrew_ReactiveCompoundingExtrusion.
"""

def generate_p1_vars() -> str:
    lines = []
    lines.append("FUNCTION_BLOCK FB_Plastics_TwinScrew_ReactiveCompoundingExtrusion")
    lines.append("(* ========================================================================================= *)")
    lines.append("(* LUMINA ADVANCED INDUSTRIAL AUTOMATION & CYBER-PHYSICAL CONTROL CORE                       *)")
    lines.append("(* System: Twin-Screw Co-Rotating Reactive Polymer Compounding Extrusion Line                *)")
    lines.append("(* Specifications: Screw Dia = 133 mm, L/D = 48:1, 1,200 rpm, 1,800 kW Drive                  *)")
    lines.append("(* Auxiliary Systems: 10 Gravimetric LIW Feeders, 12 Liquid Ports, 12 Barrel Zones,          *)")
    lines.append("(*                    Dynamic Gear Pump (45 -> 220 bar), Dual High-Vacuum Vents (-0.98 bar),  *)")
    lines.append("(*                    Underwater Strand Pelletizer & Centrifugal Spin Dryer                 *)")
    lines.append("(* Standards: IEC 61131-3, ANSI/ISA-18.2, ISO 13849-1 Cat 4 PL e, IEC 62061 SIL 3, PackML   *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    
    # ------------------ VAR_INPUT ------------------
    lines.append("VAR_INPUT")
    lines.append("    (* --- Supervisory & Command Control Signals --- *)")
    lines.append("    bEnable                         : BOOL := FALSE;          (* Master Function Block Enable Signal *)")
    lines.append("    bStart                          : BOOL := FALSE;          (* Extruder Line Start Sequence Command *)")
    lines.append("    bStop                           : BOOL := FALSE;          (* Controlled Normal Line Stop Command *)")
    lines.append("    bReset                          : BOOL := FALSE;          (* Fault & Alarm Acknowledgment / Reset *)")
    lines.append("    bEmergencyStop                  : BOOL := FALSE;          (* Hardwired Hardware E-Stop Input [Active Low] *)")
    lines.append("    bAutoMode                       : BOOL := FALSE;          (* True = Fully Automated MPC, False = Manual *)")
    lines.append("    bRecipeLoad                     : BOOL := FALSE;          (* Strobe to Latch New Polymer Recipe Parameters *)")
    lines.append("    nRecipeID                       : DINT := 1;              (* Active Formulation ID (1=PP-GF30, 2=FR-PP, etc) *)")
    lines.append("    bPurgeMode                      : BOOL := FALSE;          (* High-Viscosity Purge Compound Mode Trigger *)")
    lines.append("    bColorChangeMode                : BOOL := FALSE;          (* Automated Dynamic Color Transition Trigger *)")
    lines.append("    tCycleDeltaT                    : TIME := T#10MS;         (* PLC Deterministic Scan Interval [ms] *)")
    lines.append("    rCycleDeltaSec                  : REAL := 0.010;          (* Task Interval in Seconds [s] *)")
    lines.append("")
    lines.append("    (* --- Operator Process Setpoints (HMI Inputs) --- *)")
    lines.append("    rScrewSpeed_Set_HMI             : REAL := 650.0;          (* Target Screw Rotational Velocity [rpm] *)")
    lines.append("    rTotalThroughput_Set_HMI        : REAL := 1500.0;         (* Total Master Gravimetric Throughput Rate [kg/h] *)")
    lines.append("    rGearPumpSuctionPress_SP        : REAL := 45.0;           (* Gear Pump Inlet Pressure Setpoint [bar] *)")
    lines.append("    rDiePressure_MaxLimit_SP        : REAL := 250.0;          (* Maximum Allowable Die Melt Pressure [bar] *)")
    lines.append("    rTorqueLimit_Percent_SP         : REAL := 92.0;           (* Screw Drive Motor Torque Limit Threshold [%] *)")
    lines.append("    rVacuumLevel_Target_SP          : REAL := -0.980;         (* Target Vent Devolatilization Vacuum [bar] *)")
    lines.append("    rPelletizerWaterTemp_SP         : REAL := 60.0;           (* Pellet Cooling Water Temperature Setpoint [deg C] *)")
    lines.append("    rPelletizerWaterFlow_Min_SP     : REAL := 350.0;          (* Minimum Cooling Water Circulation Flow [l/min] *)")
    lines.append("    rPelletCutterSpeed_SP           : REAL := 1850.0;         (* Underwater Cutter Rotor Speed Setpoint [rpm] *)")
    lines.append("")
    lines.append("    (* --- Channel A, B, C Raw Inputs for 2oo3 TMR Voting Triads --- *)")
    lines.append("    (* Triad 1: Extruder Discharge Melt Pressure Transducers *)")
    lines.append("    rSensor_MeltPress_ChA           : REAL := 45.0;           (* Melt Pressure Sensor Transducer A [bar] *)")
    lines.append("    rSensor_MeltPress_ChB           : REAL := 45.0;           (* Melt Pressure Sensor Transducer B [bar] *)")
    lines.append("    rSensor_MeltPress_ChC           : REAL := 45.0;           (* Melt Pressure Sensor Transducer C [bar] *)")
    lines.append("    bSensor_MeltPress_Health_ChA    : BOOL := TRUE;           (* Transducer A HART / IO-Link Health Flag *)")
    lines.append("    bSensor_MeltPress_Health_ChB    : BOOL := TRUE;           (* Transducer B HART / IO-Link Health Flag *)")
    lines.append("    bSensor_MeltPress_Health_ChC    : BOOL := TRUE;           (* Transducer C HART / IO-Link Health Flag *)")
    lines.append("")
    lines.append("    (* Triad 2: Adapter Die Melt Temperature Thermocouples *)")
    lines.append("    rSensor_DieTemp_ChA             : REAL := 220.0;          (* Die Melt Thermocouple Ch A [deg C] *)")
    lines.append("    rSensor_DieTemp_ChB             : REAL := 220.0;          (* Die Melt Thermocouple Ch B [deg C] *)")
    lines.append("    rSensor_DieTemp_ChC             : REAL := 220.0;          (* Die Melt Thermocouple Ch C [deg C] *)")
    lines.append("    bSensor_DieTemp_Health_ChA      : BOOL := TRUE;           (* Die Temp Sensor Ch A Loop Integrity *)")
    lines.append("    bSensor_DieTemp_Health_ChB      : BOOL := TRUE;           (* Die Temp Sensor Ch B Loop Integrity *)")
    lines.append("    bSensor_DieTemp_Health_ChC      : BOOL := TRUE;           (* Die Temp Sensor Ch C Loop Integrity *)")
    lines.append("")
    lines.append("    (* Triad 3: Barrel Zone 6 (Kneading/Dispersive) Deep-Well RTD *)")
    lines.append("    rSensor_Z6Temp_ChA              : REAL := 210.0;          (* Barrel Zone 06 Deep-Well RTD A [deg C] *)")
    lines.append("    rSensor_Z6Temp_ChB              : REAL := 210.0;          (* Barrel Zone 06 Deep-Well RTD B [deg C] *)")
    lines.append("    rSensor_Z6Temp_ChC              : REAL := 210.0;          (* Barrel Zone 06 Deep-Well RTD C [deg C] *)")
    lines.append("    bSensor_Z6Temp_Health_ChA       : BOOL := TRUE;           (* Barrel Zone 06 RTD A Lead Resistance Check *)")
    lines.append("    bSensor_Z6Temp_Health_ChB       : BOOL := TRUE;           (* Barrel Zone 06 RTD B Lead Resistance Check *)")
    lines.append("    bSensor_Z6Temp_Health_ChC       : BOOL := TRUE;           (* Barrel Zone 06 RTD C Lead Resistance Check *)")
    lines.append("")
    lines.append("    (* Triad 4: Gear Pump Suction Pressure Transducers *)")
    lines.append("    rSensor_GearInPress_ChA         : REAL := 45.0;           (* Gear Pump Suction Pressure Sensor A [bar] *)")
    lines.append("    rSensor_GearInPress_ChB         : REAL := 45.0;           (* Gear Pump Suction Pressure Sensor B [bar] *)")
    lines.append("    rSensor_GearInPress_ChC         : REAL := 45.0;           (* Gear Pump Suction Pressure Sensor C [bar] *)")
    lines.append("    bSensor_GearInPress_Health_ChA  : BOOL := TRUE;           (* Sensor A 4-20mA NAMUR NE43 Status *)")
    lines.append("    bSensor_GearInPress_Health_ChB  : BOOL := TRUE;           (* Sensor B 4-20mA NAMUR NE43 Status *)")
    lines.append("    bSensor_GearInPress_Health_ChC  : BOOL := TRUE;           (* Sensor C 4-20mA NAMUR NE43 Status *)")
    lines.append("")
    lines.append("    (* Triad 5: High-Vacuum Devolatilization Piezoresistive Transmitters *)")
    lines.append("    rSensor_Vac_ChA                 : REAL := -0.980;         (* Vacuum Vent Pressure Transmitter A [bar] *)")
    lines.append("    rSensor_Vac_ChB                 : REAL := -0.980;         (* Vacuum Vent Pressure Transmitter B [bar] *)")
    lines.append("    rSensor_Vac_ChC                 : REAL := -0.980;         (* Vacuum Vent Pressure Transmitter C [bar] *)")
    lines.append("    bSensor_Vac_Health_ChA          : BOOL := TRUE;           (* Vacuum Transmitter A Diagnostic Flag *)")
    lines.append("    bSensor_Vac_Health_ChB          : BOOL := TRUE;           (* Vacuum Transmitter B Diagnostic Flag *)")
    lines.append("    bSensor_Vac_Health_ChC          : BOOL := TRUE;           (* Vacuum Transmitter C Diagnostic Flag *)")
    lines.append("")
    lines.append("    (* Triad 6: Main Screw Drive Torque Strain Gauge / Inverter Telemetry *)")
    lines.append("    rSensor_Torque_ChA              : REAL := 48.5;           (* Motor Torque Measurement Stream A [%] *)")
    lines.append("    rSensor_Torque_ChB              : REAL := 48.5;           (* Motor Torque Measurement Stream B [%] *)")
    lines.append("    rSensor_Torque_ChC              : REAL := 48.5;           (* Motor Torque Measurement Stream C [%] *)")
    lines.append("    bSensor_Torque_Health_ChA       : BOOL := TRUE;           (* Torque Stream A Inverter Bus CRC OK *)")
    lines.append("    bSensor_Torque_Health_ChB       : BOOL := TRUE;           (* Torque Stream B Inverter Bus CRC OK *)")
    lines.append("    bSensor_Torque_Health_ChC       : BOOL := TRUE;           (* Torque Stream C Inverter Bus CRC OK *)")
    lines.append("")

    # 12 Barrel Zones Process Values & Setpoints
    lines.append("    (* --- Barrel Zone Temperatures (Zones 01 to 12) --- *)")
    zone_descs = [
        "Zone 01 Feed Throat Intake", "Zone 02 Solids Conveying & Compression",
        "Zone 03 Primary Plasticizing & Melting", "Zone 04 Reactive Grafting & Peroxide Dosing",
        "Zone 05 Intense Kneading & Homogenization", "Zone 06 Side-Feeder Mineral Talc Addition",
        "Zone 07 Glass Fiber Roving Distributive Mixing", "Zone 08 High-Vacuum Degassing Vent 1",
        "Zone 09 High-Vacuum Degassing Vent 2", "Zone 10 Reactive End-Capping & Secondary Mixing",
        "Zone 11 Melt Discharge Compression", "Zone 12 Adapter Flange & Transition Die"
    ]
    for i in range(1, 13):
        lines.append(f"    rZ{i:02d}_Temp_PV                   : REAL := 200.0;          (* {zone_descs[i-1]} Temp PV [deg C] *)")
        lines.append(f"    rZ{i:02d}_Temp_SP                   : REAL := 210.0;          (* {zone_descs[i-1]} Temp SP [deg C] *)")
        lines.append(f"    bZ{i:02d}_Sensor_OK                 : BOOL := TRUE;           (* {zone_descs[i-1]} RTD Loop Integrity *)")
    lines.append("")

    # 10 Gravimetric LIW Feeders
    lines.append("    (* --- 10 Gravimetric Loss-In-Weight Multi-Component Feeders --- *)")
    feeder_materials = [
        ("01", "Primary Polypropylene Resin Pellet", "kg/h", 750.0),
        ("02", "Elastomer Impact Modifier Pellet", "kg/h", 150.0),
        ("03", "Chopped Glass Fiber 4mm Strands", "kg/h", 400.0),
        ("04", "Fine Mineral Talc Powder (2 micron)", "kg/h", 120.0),
        ("05", "Brominated Halogen-Free Flame Retardant", "kg/h", 50.0),
        ("06", "Antimony Trioxide Synergist Carrier", "kg/h", 15.0),
        ("07", "Antioxidant & HALS UV Stabilizer MB", "kg/h", 7.5),
        ("08", "High-Dispersion Carbon Black MB", "kg/h", 25.0),
        ("09", "Maleic Anhydride Polypropylene (MAH-g-PP)", "kg/h", 20.0),
        ("10", "Fluoropolymer Processing Aid & Lubricant", "kg/h", 2.5)
    ]
    for f_idx, mat, unit, def_sp in feeder_materials:
        lines.append(f"    rFeeder{f_idx}_Rate_PV              : REAL := {def_sp:.1f};          (* Feeder {f_idx} [{mat}] Actual Mass Flow [{unit}] *)")
        lines.append(f"    rFeeder{f_idx}_Rate_SP              : REAL := {def_sp:.1f};          (* Feeder {f_idx} [{mat}] Target Mass Flow [{unit}] *)")
        lines.append(f"    rFeeder{f_idx}_HopperWeight_PV      : REAL := 450.0;          (* Feeder {f_idx} LIW Hopper Gross Weight [kg] *)")
        lines.append(f"    bFeeder{f_idx}_RefillActive         : BOOL := FALSE;          (* Feeder {f_idx} Volumetric Refill Cycle Active *)")
        lines.append(f"    bFeeder{f_idx}_DriveFault           : BOOL := FALSE;          (* Feeder {f_idx} Variable Frequency Drive Fault *)")
    lines.append("")

    # 12 Liquid Injection Ports
    lines.append("    (* --- 12 Liquid Reagent / Additive Injection Metering Ports --- *)")
    liq_agents = [
        ("01", "Organic Peroxide Initiator (Luperox 101)", "l/h", 3.5),
        ("02", "Vinyltrimethoxysilane Crosslinker", "l/h", 4.2),
        ("03", "Paraffinic Process Oil Plasticizer", "l/h", 12.0),
        ("04", "Reactive Acrylate Co-Agent (TMPTA)", "l/h", 1.8),
        ("05", "Polymeric Chain Extender Solution", "l/h", 2.5),
        ("06", "Secondary Acid Scavenger Emulsion", "l/h", 0.9),
        ("07", "Hydroperoxide Deactivator Blend", "l/h", 1.1),
        ("08", "Liquid Antistatic Surfactant", "l/h", 2.0),
        ("09", "Liquid Organophosphite Stabilizer", "l/h", 1.5),
        ("10", "Conductive Nanotube Slurry Carrier", "l/h", 5.0),
        ("11", "Specialty Liquid Pigment Dispersion", "l/h", 3.0),
        ("12", "Supercritical Carbon Dioxide (scCO2)", "kg/h", 8.0)
    ]
    for l_idx, desc, unit, def_sp in liq_agents:
        lines.append(f"    rLiq{l_idx}_Flow_PV                 : REAL := {def_sp:.2f};           (* Liquid Port {l_idx} [{desc}] Flow PV [{unit}] *)")
        lines.append(f"    rLiq{l_idx}_Flow_SP                 : REAL := {def_sp:.2f};           (* Liquid Port {l_idx} [{desc}] Flow SP [{unit}] *)")
        lines.append(f"    rLiq{l_idx}_Press_PV                : REAL := 65.0;           (* Liquid Port {l_idx} Pump Injection Pressure [bar] *)")
        lines.append(f"    bLiq{l_idx}_PumpFault               : BOOL := FALSE;          (* Liquid Port {l_idx} Metering Diaphragm Pump Fault *)")
    lines.append("")

    # Auxiliary Actuators and Sensors
    lines.append("    (* --- Melt Gear Pump & Screen Changer Telemetry --- *)")
    lines.append("    rGearPump_Speed_PV              : REAL := 42.0;           (* Gear Pump Servo Actual Rotational Speed [rpm] *)")
    lines.append("    rGearPump_MotorCurrent_PV       : REAL := 115.0;          (* Gear Pump Drive Current Consumption [A] *)")
    lines.append("    rGearPump_DischargePress_PV     : REAL := 220.0;          (* Melt Pressure at Screen Changer Entrance [bar] *)")
    lines.append("    rScreenChanger_DeltaP_PV        : REAL := 32.5;           (* Screen Pack Differential Pressure [bar] *)")
    lines.append("    bScreenChanger_InPosition       : BOOL := TRUE;           (* Screen Slide Piston Fully Latched in Run Position *)")
    lines.append("    bScreenChanger_HydrFault        : BOOL := FALSE;          (* Screen Changer Hydraulic Power Pack Fault *)")
    lines.append("")
    lines.append("    (* --- High-Vacuum Devolatilization System --- *)")
    lines.append("    rVacPump01_MotorPower_PV        : REAL := 22.0;           (* Vacuum Pump 01 Liquid Ring Motor Power [kW] *)")
    lines.append("    rVacPump02_MotorPower_PV        : REAL := 22.0;           (* Vacuum Pump 02 Liquid Ring Motor Power [kW] *)")
    lines.append("    rVacTrap01_CondensateLevel_PV   : REAL := 15.0;           (* Devolatilization Trap 01 Liquid Level [%] *)")
    lines.append("    rVacTrap02_CondensateLevel_PV   : REAL := 18.0;           (* Devolatilization Trap 02 Liquid Level [%] *)")
    lines.append("    rVacVaporTemp_PV                : REAL := 85.0;           (* Degassing Dome Extraction Vapor Temp [deg C] *)")
    lines.append("")
    lines.append("    (* --- Underwater Strand Pelletizer & Dryer Auxiliaries --- *)")
    lines.append("    rPelletizer_Speed_PV            : REAL := 1845.0;         (* Pelletizer Cutter Actual Shaft Speed [rpm] *)")
    lines.append("    rPelletWater_Temp_PV            : REAL := 60.5;           (* Water Loop Heat Exchanger Bath Temp [deg C] *)")
    lines.append("    rPelletWater_Flow_PV            : REAL := 385.0;          (* Water Loop Circulation Volumetric Flow [l/min] *)")
    lines.append("    rPelletDryer_Speed_PV           : REAL := 1480.0;         (* Centrifugal Rotor Mechanical Speed [rpm] *)")
    lines.append("    rPelletDryer_MotorCurrent_PV    : REAL := 48.0;           (* Centrifugal Dryer Rotor Drive Current [A] *)")
    lines.append("    bPelletClumpDetector_Tripped    : BOOL := FALSE;          (* Acoustic / Laser Pellet Agglomerate Detector *)")
    lines.append("")
    lines.append("    (* --- Dual-Channel Hardware Safety Instrumented Function (SIF) Signals --- *)")
    lines.append("    bSafety_EStop_ChA               : BOOL := TRUE;           (* Hardwired E-Stop Circuit Channel A [NC contact] *)")
    lines.append("    bSafety_EStop_ChB               : BOOL := TRUE;           (* Hardwired E-Stop Circuit Channel B [NC contact] *)")
    lines.append("    bSafety_RuptureDisk_ChA         : BOOL := TRUE;           (* Barrel Safety Rupture Disk Ch A [Closed=OK] *)")
    lines.append("    bSafety_RuptureDisk_ChB         : BOOL := TRUE;           (* Barrel Safety Rupture Disk Ch B [Closed=OK] *)")
    lines.append("    bSafety_HopperInterlock_ChA     : BOOL := TRUE;           (* Main Feed Hopper Guard Switch Ch A [Interlocked] *)")
    lines.append("    bSafety_HopperInterlock_ChB     : BOOL := TRUE;           (* Main Feed Hopper Guard Switch Ch B [Interlocked] *)")
    lines.append("    bSafety_SideFeederGuard_ChA     : BOOL := TRUE;           (* Talc/Glass Side Stuffer Safety Switch Ch A *)")
    lines.append("    bSafety_SideFeederGuard_ChB     : BOOL := TRUE;           (* Talc/Glass Side Stuffer Safety Switch Ch B *)")
    lines.append("    bSafety_PelletizerInterlock_ChA : BOOL := TRUE;           (* Underwater Cutting Chamber Interlock Ch A *)")
    lines.append("    bSafety_PelletizerInterlock_ChB : BOOL := TRUE;           (* Underwater Cutting Chamber Interlock Ch B *)")
    lines.append("    bSafety_TorqueLimiterSlip_ChA   : BOOL := TRUE;           (* Gearbox Mechanical Overload Clutch Ch A *)")
    lines.append("    bSafety_TorqueLimiterSlip_ChB   : BOOL := TRUE;           (* Gearbox Mechanical Overload Clutch Ch B *)")
    lines.append("    bSafety_LubeOilPressure_ChA     : BOOL := TRUE;           (* Redundant Gearbox Forced Lubrication OK Ch A *)")
    lines.append("    bSafety_LubeOilPressure_ChB     : BOOL := TRUE;           (* Redundant Gearbox Forced Lubrication OK Ch B *)")
    lines.append("END_VAR")
    lines.append("")

    # ------------------ VAR_OUTPUT ------------------
    lines.append("VAR_OUTPUT")
    lines.append("    (* --- Primary Actuator Speed & Torque Commands --- *)")
    lines.append("    rScrewSpeed_Cmd                 : REAL := 0.0;            (* Extruder Main Drive Motor Inverter Ref [rpm] *)")
    lines.append("    rMainDrive_TorqueLimit_Cmd      : REAL := 100.0;          (* Dynamic Current / Torque Clamping Limit [%] *)")
    lines.append("    rGearPump_Speed_Cmd             : REAL := 0.0;            (* Melt Gear Pump High-Dynamic Servo Ref [rpm] *)")
    lines.append("    rPelletizer_Speed_Cmd           : REAL := 0.0;            (* Underwater Cutter Rotary Speed Reference [rpm] *)")
    lines.append("    bPelletWater_Pump_Cmd           : BOOL := FALSE;          (* Process Water Circulation Pump Run Command *)")
    lines.append("    bPelletDryer_Run_Cmd            : BOOL := FALSE;          (* Centrifugal Pellet Dewatering Dryer Run Cmd *)")
    lines.append("    bScreenChanger_HydrShift_Cmd    : BOOL := FALSE;          (* Screen Pack Automatic Hydraulic Shift Trigger *)")
    lines.append("    bVacVent01_Valve_Cmd            : BOOL := FALSE;          (* Degassing Vent 01 Solenoid Isolation Valve *)")
    lines.append("    bVacVent02_Valve_Cmd            : BOOL := FALSE;          (* Degassing Vent 02 Solenoid Isolation Valve *)")
    lines.append("")
    lines.append("    (* --- Barrel Zone Thermal Actuation Duty Cycles (Zones 01 to 12) --- *)")
    for i in range(1, 13):
        lines.append(f"    rZ{i:02d}_Heat_PWM                  : REAL := 0.0;            (* Zone {i:02d} Ceramic Heating Band Duty Cycle [%] *)")
        lines.append(f"    rZ{i:02d}_Cool_PWM                  : REAL := 0.0;            (* Zone {i:02d} Tempered Water Cooling Duty Cycle [%] *)")
    lines.append("")
    lines.append("    (* --- Gravimetric Feeder Mass Flow Setpoint Directives --- *)")
    for f_idx, mat, unit, _ in feeder_materials:
        lines.append(f"    rFeeder{f_idx}_Rate_Cmd             : REAL := 0.0;            (* Feeder {f_idx} [{mat}] Setpoint [{unit}] *)")
        lines.append(f"    bFeeder{f_idx}_Run_Cmd              : BOOL := FALSE;          (* Feeder {f_idx} [{mat}] Motor Start Enable *)")
    lines.append("")
    lines.append("    (* --- Liquid Additive Injection Metering Directives --- *)")
    for l_idx, desc, unit, _ in liq_agents:
        lines.append(f"    rLiq{l_idx}_Flow_Cmd                : REAL := 0.0;            (* Liquid Port {l_idx} [{desc}] Flow Ref [{unit}] *)")
        lines.append(f"    bLiq{l_idx}_Dosing_Cmd              : BOOL := FALSE;          (* Liquid Port {l_idx} Positive Displacement Run *)")
    lines.append("")
    lines.append("    (* --- 2oo3 TMR Synthesized Voted Process Variables --- *)")
    lines.append("    rMeltPress_Voted                : REAL := 0.0;            (* Extruder Discharge Melt Pressure Voted [bar] *)")
    lines.append("    rDieTemp_Voted                  : REAL := 0.0;            (* Adapter Die Polymer Melt Temp Voted [deg C] *)")
    lines.append("    rZ6Temp_Voted                   : REAL := 0.0;            (* Zone 6 Deep-Well Melt Temp Voted [deg C] *)")
    lines.append("    rGearInPress_Voted              : REAL := 0.0;            (* Gear Pump Inlet Suction Pressure Voted [bar] *)")
    lines.append("    rVacuumLevel_Voted              : REAL := 0.0;            (* Devolatilization Vent Vacuum Level Voted [bar] *)")
    lines.append("    rTorque_Voted                   : REAL := 0.0;            (* Main Motor Drive Shaft Torque Voted [%] *)")
    lines.append("")
    lines.append("    (* --- Cyber-Physical State Estimator & Rheology Outputs --- *)")
    lines.append("    rViscosity_Estimated            : REAL := 0.0;            (* Non-Newtonian Apparent Melt Viscosity [Pa*s] *)")
    lines.append("    rShearRate_Calculated           : REAL := 0.0;            (* Flight-Channel Apparent Shear Rate [1/s] *)")
    lines.append("    rDissipationPower_kW            : REAL := 0.0;            (* Mechanical Viscous Heat Generation [kW] *)")
    lines.append("    rMeltHomogeneity_Index          : REAL := 1.0;            (* Thermal & Concentration Variance Metric [0..1] *)")
    lines.append("    rPolymerConversion_Alpha        : REAL := 0.0;            (* Reactive Grafting Conversion Fraction [0..1] *)")
    lines.append("")
    lines.append("    (* --- State Machine & Safety Status Signals --- *)")
    lines.append("    nPackML_State_Out               : INT := 0;               (* Current Active PackML State Identifier *)")
    lines.append("    sPackML_State_Name              : STRING(32) := 'STOPPED';(* Human-Readable State String *)")
    lines.append("    bReadyForProduction             : BOOL := FALSE;          (* Compounding Line Interlocked & Stable *)")
    lines.append("    bProductionRunning              : BOOL := FALSE;          (* Line Operating in Steady-State Compounding *)")
    lines.append("    bSafety_Healthy                 : BOOL := FALSE;          (* Category 4 / PL e Dual Safety Loop Healthy *)")
    lines.append("    bSafeTorqueOff_Active           : BOOL := FALSE;          (* Safe Torque Off Hardware Line Asserted *)")
    lines.append("    bLineEmergencyTrip              : BOOL := FALSE;          (* Critical Equipment Protection Trip Fired *)")
    lines.append("")
    lines.append("    (* --- Process Capability Metrics & Telemetry --- *)")
    lines.append("    rCpk_MeltPressure               : REAL := 1.33;           (* Statistical Process Capability Cpk: Melt Press *)")
    lines.append("    rCpk_DieTemp                    : REAL := 1.33;           (* Statistical Process Capability Cpk: Die Temp *)")
    lines.append("    rCpk_MotorTorque                : REAL := 1.33;           (* Statistical Process Capability Cpk: Torque *)")
    lines.append("    dwStatusWord1                   : DWORD := 16#00000000;   (* System Operational Status Bitfield 1 *)")
    lines.append("    dwStatusWord2                   : DWORD := 16#00000000;   (* Subsystem Operating States Bitfield 2 *)")
    lines.append("    dwStatusWord3                   : DWORD := 16#00000000;   (* MPC & Observer Diagnostic Status Bitfield 3 *)")
    lines.append("    dwStatusWord4                   : DWORD := 16#00000000;   (* TMR Degradation & Sensor Health Bitfield 4 *)")
    lines.append("    dwAlarmWord1                    : DWORD := 16#00000000;   (* ISA-18.2 Process Alarms Register 1 *)")
    lines.append("    dwAlarmWord2                    : DWORD := 16#00000000;   (* ISA-18.2 Process Alarms Register 2 *)")
    lines.append("    dwAlarmWord3                    : DWORD := 16#00000000;   (* ISA-18.2 Thermal Zone Alarms Register 3 *)")
    lines.append("    dwAlarmWord4                    : DWORD := 16#00000000;   (* ISA-18.2 Thermal Zone Alarms Register 4 *)")
    lines.append("    dwAlarmWord5                    : DWORD := 16#00000000;   (* Feeder Gravimetric Deviation Register 5 *)")
    lines.append("    dwAlarmWord6                    : DWORD := 16#00000000;   (* Liquid Injection Fault Register 6 *)")
    lines.append("    dwAlarmWord7                    : DWORD := 16#00000000;   (* Safety Instrumented Function Trips Register 7 *)")
    lines.append("    dwAlarmWord8                    : DWORD := 16#00000000;   (* Hardware & Communication Alarms Register 8 *)")
    lines.append("END_VAR")
    lines.append("")

    # ------------------ VAR ------------------
    lines.append("VAR")
    lines.append("    (* --- Internal Timing & Clocking Accumulators --- *)")
    lines.append("    rCycleCount                     : LINT := 0;              (* Total Scan Iterations Elapsed *)")
    lines.append("    rTimeRunningSec                 : LREAL := 0.0;           (* Total System Running Duration [s] *)")
    lines.append("    rStateTimerSec                  : REAL := 0.0;            (* Current PackML State Dwell Stopwatch [s] *)")
    lines.append("    rPreheatTimerSec                : REAL := 0.0;            (* Barrel Pre-Heat Heating Dwell Stopwatch [s] *)")
    lines.append("    rSoakTimerSec                   : REAL := 0.0;            (* Thermal Soaking Equilibrium Timer [s] *)")
    lines.append("    rFeederTareTimerSec             : REAL := 0.0;            (* Feeder Zero Sync Duration Timer [s] *)")
    lines.append("    rPurgeTimerSec                  : REAL := 0.0;            (* Purge Resin Flush Duration Timer [s] *)")
    lines.append("")
    lines.append("    (* --- Physical Machine Dimensional Parameters (133mm L/D=48:1) --- *)")
    lines.append("    rScrewDiameter_m                : REAL := 0.133;          (* Outer Screw Diameter [m] (133 mm) *)")
    lines.append("    rBarrelLength_m                 : REAL := 6.384;          (* Total Process Section Length [m] (48 * 0.133) *)")
    lines.append("    rChannelDepth_m                 : REAL := 0.0165;         (* Flight Melt Channel Radial Clearance [m] *)")
    lines.append("    rScrewFlightPitch_m             : REAL := 0.120;          (* Average Conveying Pitch [m] *)")
    lines.append("    rMaxMotorPower_kW               : REAL := 1800.0;         (* Main AC Inverter Continuous Power [kW] *)")
    lines.append("    rMaxMotorTorque_kNm             : REAL := 14.32;          (* Gearbox Rated Output Torque [kNm] *)")
    lines.append("")

    # TMR Voting Internal Structures for 6 Triads
    lines.append("    (* --- 2oo3 TMR Voting Internal Degradation State & Debounce Structures --- *)")
    triad_names = [
        ("MeltPress", "bar", 4.0),
        ("DieTemp", "deg C", 6.0),
        ("Z6Temp", "deg C", 5.0),
        ("GearInPress", "bar", 3.5),
        ("Vac", "bar", 0.060),
        ("Torque", "%", 5.0)
    ]
    for tr, unit, tol in triad_names:
        lines.append(f"    (* Triad: {tr} *)")
        lines.append(f"    rTMR_{tr}_Tolerance            : REAL := {tol:.3f};       (* Inter-Channel Max Permissible Discrepancy [{unit}] *)")
        lines.append(f"    rTMR_{tr}_DebounceLimitSec     : REAL := 1.50;           (* Sensor Discrepancy Debounce Filter Time [s] *)")
        lines.append(f"    rTMR_{tr}_Timer_A_Discrep      : REAL := 0.0;            (* Channel A Discrepancy Persist Stopwatch [s] *)")
        lines.append(f"    rTMR_{tr}_Timer_B_Discrep      : REAL := 0.0;            (* Channel B Discrepancy Persist Stopwatch [s] *)")
        lines.append(f"    rTMR_{tr}_Timer_C_Discrep      : REAL := 0.0;            (* Channel C Discrepancy Persist Stopwatch [s] *)")
        lines.append(f"    bTMR_{tr}_ChA_Faulted          : BOOL := FALSE;          (* Channel A Declared Latched Fault *)")
        lines.append(f"    bTMR_{tr}_ChB_Faulted          : BOOL := FALSE;          (* Channel B Declared Latched Fault *)")
        lines.append(f"    bTMR_{tr}_ChC_Faulted          : BOOL := FALSE;          (* Channel C Declared Latched Fault *)")
        lines.append(f"    nTMR_{tr}_DegradationMode      : INT := 3;               (* 3=Healthy 2oo3, 2=Degraded 1oo2, 1=Fail-Safe Default *)")
        lines.append(f"    rTMR_{tr}_Voted_Prev           : REAL := 0.0;            (* Rate-of-Change & Bumpless Filter Store [{unit}] *)")
        lines.append(f"    rTMR_{tr}_SlewMaxRate          : REAL := 25.0;           (* Slew Rate Clamping [{unit}/s] *)")
    lines.append("")

    # Cyber-Physical Observer & Rheology State Variables
    lines.append("    (* --- Cyber-Physical State-Space Observer (8 States, 6 Inputs, 6 Outputs) --- *)")
    lines.append("    (* State Vector x[k]:                                                      *)")
    lines.append("    (* x[1] = Reaction Zone 4 Core Melt Temperature [deg C]                    *)")
    lines.append("    (* x[2] = Devolatilization Zone 8 Core Melt Temperature [deg C]            *)")
    lines.append("    (* x[3] = Extruder Screw Discharge Melt Pressure [bar]                     *)")
    lines.append("    (* x[4] = Reactive Polymer Grafting / Vis-Breaking Conversion Alpha [0..1] *)")
    lines.append("    (* x[5] = Apparent Zero-Shear Viscosity Proxy Eta_0 [Pa*s]                 *)")
    lines.append("    (* x[6] = Barrel Zone 6 Inner Wall Metal Temperature [deg C]              *)")
    lines.append("    (* x[7] = Gear Pump Suction Inlet Cavity Pressure [bar]                    *)")
    lines.append("    (* x[8] = Mechanical Shaft Power Viscous Dissipation Rate [kW]            *)")
    lines.append("    x_hat_01                        : REAL := 210.0;          (* State 1: Reaction Zone Melt Temp [deg C] *)")
    lines.append("    x_hat_02                        : REAL := 220.0;          (* State 2: Devolatilization Melt Temp [deg C] *)")
    lines.append("    x_hat_03                        : REAL := 45.0;           (* State 3: Discharge Melt Pressure [bar] *)")
    lines.append("    x_hat_04                        : REAL := 0.85;           (* State 4: Grafting Conversion Fraction [0..1] *)")
    lines.append("    x_hat_05                        : REAL := 340.0;          (* State 5: Zero-Shear Melt Viscosity [Pa*s] *)")
    lines.append("    x_hat_06                        : REAL := 205.0;          (* State 6: Zone 6 Inner Metal Temp [deg C] *)")
    lines.append("    x_hat_07                        : REAL := 45.0;           (* State 7: Gear Pump Suction Pressure [bar] *)")
    lines.append("    x_hat_08                        : REAL := 420.0;          (* State 8: Viscous Mechanical Power [kW] *)")
    lines.append("")
    lines.append("    (* State Vector Predicted x[k+1] Temporary Storage *)")
    for s in range(1, 9):
        lines.append(f"    x_next_{s:02d}                      : REAL := 0.0;            (* State {s:02d} Propagated Ahead *)")
    lines.append("")
    lines.append("    (* Input Vector u[k]:                                                      *)")
    lines.append("    (* u[1] = Screw Rotational Speed [rpm]                                     *)")
    lines.append("    (* u[2] = Total Feeder Gravimetric Throughput [kg/h]                       *)")
    lines.append("    (* u[3] = Zone 4 Reactive Heater Duty [%]                                  *)")
    lines.append("    (* u[4] = Zone 8 Devolatilization Heater Duty [%]                          *)")
    lines.append("    (* u[5] = Liquid Peroxide Initiator Dosing Rate [l/h]                      *)")
    lines.append("    (* u[6] = Gear Pump Rotational Speed [rpm]                                 *)")
    for u in range(1, 7):
        lines.append(f"    u_in_{u:02d}                        : REAL := 0.0;            (* Control Input Vector Entry {u:02d} *)")
    lines.append("")
    lines.append("    (* Output Vector y[k] (Estimated vs Measured Error Innovation) *)")
    for y in range(1, 7):
        lines.append(f"    y_est_{y:02d}                       : REAL := 0.0;            (* Observer Predicted Sensor Output {y:02d} *)")
        lines.append(f"    y_meas_{y:02d}                      : REAL := 0.0;            (* Voted Plant Measurement Input {y:02d} *)")
        lines.append(f"    y_err_{y:02d}                       : REAL := 0.0;            (* Observer Innovation Error (y_meas - y_est) *)")
    lines.append("")

    # State Space Discrete Matrices A (8x8), B (8x6), C (6x8), D (6x6), L_obs (8x6)
    lines.append("    (* --- Discrete Cyber-Physical System Matrices (Sampled at Ts=10ms) --- *)")
    # A matrix entries 8x8
    for r in range(1, 9):
        for c in range(1, 9):
            lines.append(f"    matA_{r}_{c}                       : REAL := 0.0;            (* Discrete Dynamics Matrix A[{r},{c}] *)")
    # B matrix entries 8x6
    for r in range(1, 9):
        for c in range(1, 7):
            lines.append(f"    matB_{r}_{c}                       : REAL := 0.0;            (* Input Coupling Matrix B[{r},{c}] *)")
    # C matrix entries 6x8
    for r in range(1, 7):
        for c in range(1, 9):
            lines.append(f"    matC_{r}_{c}                       : REAL := 0.0;            (* Measurement Matrix C[{r},{c}] *)")
    # D matrix entries 6x6
    for r in range(1, 7):
        for c in range(1, 7):
            lines.append(f"    matD_{r}_{c}                       : REAL := 0.0;            (* Direct Feedthrough Matrix D[{r},{c}] *)")
    # L observer gain matrix 8x6 (Kalman / Luenberger filter gains)
    for r in range(1, 9):
        for c in range(1, 7):
            lines.append(f"    matL_{r}_{c}                       : REAL := 0.0;            (* Observer Innovation Gain L[{r},{c}] *)")
    lines.append("")

    # Carreau-Yasuda Rheology Parameters
    lines.append("    (* --- Non-Newtonian Polymer Melt Rheology (Carreau-Yasuda & Arrhenius) --- *)")
    lines.append("    rRheo_Eta0_Ref                  : REAL := 850.0;          (* Zero-Shear Viscosity at T_ref [Pa*s] *)")
    lines.append("    rRheo_T_Ref_K                   : REAL := 483.15;         (* Reference Temperature [K] (210 deg C) *)")
    lines.append("    rRheo_ActivationEnergy_Ea       : REAL := 42500.0;        (* Arrhenius Flow Activation Energy [J/mol] *)")
    lines.append("    rRheo_GasConstant_R             : REAL := 8.3144;         (* Universal Gas Constant [J/(mol*K)] *)")
    lines.append("    rRheo_CY_RelaxationTime_Lambda  : REAL := 0.085;          (* Characteristic Polymer Relaxation Time [s] *)")
    lines.append("    rRheo_CY_PowerLawIndex_n        : REAL := 0.340;          (* Pseudoplastic Shear-Thinning Exponent [-] *)")
    lines.append("    rRheo_CY_TransitionParam_a      : REAL := 1.250;          (* Newtonian-to-Shear-Thinning Curvature Parameter *)")
    lines.append("    rRheo_PolymerDensity            : REAL := 760.0;          (* Molten Polymer Density at 210C [kg/m3] *)")
    lines.append("    rRheo_SpecificHeat_Cp           : REAL := 2450.0;         (* Polymer Melt Specific Heat Capacity [J/(kg*K)] *)")
    lines.append("    rRheo_ThermalConductivity_k     : REAL := 0.185;          (* Melt Thermal Conductivity [W/(m*K)] *)")
    lines.append("    rBarrel_WallThermalDiff_alpha   : REAL := 1.25E-5;        (* Nitrided Barrel Steel Thermal Diffusivity [m2/s] *)")
    lines.append("    rBarrel_WallThickness_m         : REAL := 0.038;          (* Barrel Wall Metal Thickness [m] *)")
    lines.append("")

    # Model Predictive Control (MPC) Parameters, Trajectories & Cost Matrices
    lines.append("    (* --- Receding-Horizon Model Predictive Control (Horizon N=8) --- *)")
    lines.append("    rMPC_StepSize_Alpha             : REAL := 0.0025;         (* Projected Gradient Descent Learning Rate *)")
    lines.append("    rMPC_MaxIterations              : INT := 3;               (* Unrolled PGD Iteration Depth per Cycle *)")
    # State References (8)
    for s in range(1, 9):
        lines.append(f"    rMPC_x_ref_{s:02d}                  : REAL := 0.0;            (* Setpoint Reference for State {s:02d} *)")
        lines.append(f"    rMPC_Q_diag_{s:02d}                 : REAL := 1.0;            (* State Deviation Penalty Q[{s},{s}] *)")
        lines.append(f"    rMPC_P_diag_{s:02d}                 : REAL := 2.5;            (* Terminal State Penalty P[{s},{s}] *)")
    # Input References & Penalties (6)
    for u in range(1, 7):
        lines.append(f"    rMPC_u_ref_{u:02d}                  : REAL := 0.0;            (* Reference Target for Input {u:02d} *)")
        lines.append(f"    rMPC_R_diag_{u:02d}                 : REAL := 0.10;           (* Actuator Effort Penalty R[{u},{u}] *)")
        lines.append(f"    rMPC_R_delta_{u:02d}                : REAL := 0.50;           (* Slew Rate Suppression Penalty R_delta[{u},{u}] *)")
        lines.append(f"    rMPC_u_min_{u:02d}                  : REAL := 0.0;            (* Hard Lower Actuator Saturation Limit *)")
        lines.append(f"    rMPC_u_max_{u:02d}                  : REAL := 100.0;          (* Hard Upper Actuator Saturation Limit *)")
        lines.append(f"    rMPC_du_max_{u:02d}                 : REAL := 10.0;           (* Slew Rate Maximum Acceleration Limit *)")
    lines.append("")

    # Unrolled Trajectories across Horizon k=0..8
    lines.append("    (* Unrolled Predicted Horizon States x_traj[k=0..8, s=1..8] *)")
    for k in range(9):
        for s in range(1, 9):
            lines.append(f"    x_mpc_k{k}_s{s}                   : REAL := 0.0;            (* Horizon Step {k}, State {s} *)")
    lines.append("")
    lines.append("    (* Unrolled Actuator Trajectory u_mpc[k=0..7, u=1..6] *)")
    for k in range(8):
        for u in range(1, 7):
            lines.append(f"    u_mpc_k{k}_u{u}                   : REAL := 0.0;            (* Horizon Step {k}, Actuator {u} *)")
            lines.append(f"    grad_k{k}_u{u}                    : REAL := 0.0;            (* Cost Gradient at Step {k}, Actuator {u} *)")
    lines.append("")
    lines.append("    (* Unrolled Adjoint Costate Vector lambda_mpc[k=0..8, s=1..8] *)")
    for k in range(9):
        for s in range(1, 9):
            lines.append(f"    lam_mpc_k{k}_s{s}                 : REAL := 0.0;            (* Costate Step {k}, Component {s} *)")
    lines.append("")

    # 12 Barrel Zone PID Controller Data Structures
    lines.append("    (* --- Barrel Heating/Cooling Zone Independent PID Data Structures --- *)")
    for i in range(1, 13):
        lines.append(f"    (* Zone {i:02d} PID Variables *)")
        lines.append(f"    rZ{i:02d}_Kp                        : REAL := 3.20;           (* Proportional Gain *)")
        lines.append(f"    rZ{i:02d}_Tn                        : REAL := 45.0;           (* Integral Reset Time [s] *)")
        lines.append(f"    rZ{i:02d}_Tv                        : REAL := 8.50;           (* Derivative Action Time [s] *)")
        lines.append(f"    rZ{i:02d}_Err                       : REAL := 0.0;            (* Current Loop Error (SP - PV) [deg C] *)")
        lines.append(f"    rZ{i:02d}_Err_Prev                  : REAL := 0.0;            (* Previous Scan Error [deg C] *)")
        lines.append(f"    rZ{i:02d}_IntTerm                   : REAL := 0.0;            (* Integrated Error Storage *)")
        lines.append(f"    rZ{i:02d}_DerivTerm                 : REAL := 0.0;            (* Filtered Rate-of-Change Term *)")
        lines.append(f"    rZ{i:02d}_OutputTotal               : REAL := 0.0;            (* Net Computed PID Output [-100..+100 %] *)")
    lines.append("")

    # 10 Gravimetric Feeder Calibration & Tare Data
    lines.append("    (* --- Gravimetric Feeder Loss-In-Weight Dynamic Control & Tare --- *)")
    for f_idx, mat, unit, _ in feeder_materials:
        lines.append(f"    (* Feeder {f_idx}: {mat} *)")
        lines.append(f"    rFeeder{f_idx}_Weight_Prev          : REAL := 450.0;          (* Previous LIW Hopper Weight [kg] *)")
        lines.append(f"    rFeeder{f_idx}_LossRate_Raw         : REAL := 0.0;            (* Direct Differential dM/dt [{unit}] *)")
        lines.append(f"    rFeeder{f_idx}_LossRate_Filt        : REAL := 0.0;            (* Exponentially Smoothed Mass Flow [{unit}] *)")
        lines.append(f"    rFeeder{f_idx}_MotorRPM_Cmd         : REAL := 0.0;            (* Screw Drive Commanded Speed [rpm] *)")
        lines.append(f"    rFeeder{f_idx}_PID_Int              : REAL := 0.0;            (* LIW Closed Loop Integral State *)")
        lines.append(f"    rFeeder{f_idx}_StarveTimerSec       : REAL := 0.0;            (* Material Starvation Trip Timer [s] *)")
    lines.append("")

    # 12 Liquid Injection Piston Metering Internal Trackers
    lines.append("    (* --- Liquid Injection Diaphragm Pump Dosing Controllers --- *)")
    for l_idx, desc, unit, _ in liq_agents:
        lines.append(f"    (* Liquid Port {l_idx}: {desc} *)")
        lines.append(f"    rLiq{l_idx}_StrokeFreq_Cmd          : REAL := 0.0;            (* Metering Pump Stroke Pulse Rate [1/min] *)")
        lines.append(f"    rLiq{l_idx}_TotalDosedLiters        : REAL := 0.0;            (* Cumulative Total Dosed Volume [l] *)")
        lines.append(f"    rLiq{l_idx}_PressTripTimerSec       : REAL := 0.0;            (* Overpressure / Clogging Timer [s] *)")
    lines.append("")

    # PackML Internal State Control Registers
    lines.append("    (* --- PackML Finite State Machine Execution Variables --- *)")
    lines.append("    nPackML_State_Current           : INT := 0;               (* Current State Code (0..16) *)")
    lines.append("    nPackML_State_Next              : INT := 0;               (* Target State on Transition Request *)")
    lines.append("    bPackML_StateComplete           : BOOL := FALSE;          (* Dwell / Ramp Criteria Fulfilled Flag *)")
    lines.append("    bPackML_FirstScanInState        : BOOL := TRUE;           (* State Entry Action Execution Trigger *)")
    lines.append("    rPackML_ScrewRampRate           : REAL := 15.0;           (* Screw Speed Ramp Acceleration [rpm/s] *)")
    lines.append("    rPackML_FeederRampRate          : REAL := 30.0;           (* Total Gravimetric Ramp Acceleration [kg/h/s] *)")
    lines.append("")

    # ISA-18.2 Process Alarms Internal Debounce Timers & Latches
    lines.append("    (* --- ANSI/ISA-18.2 Process Alarm Trip Points, Deadbands & Timers --- *)")
    lines.append("    rAlarm_MeltP_HH_Limit           : REAL := 85.0;           (* Melt Pressure High-High Trip [bar] *)")
    lines.append("    rAlarm_MeltP_H_Limit            : REAL := 65.0;           (* Melt Pressure High Warning [bar] *)")
    lines.append("    rAlarm_MeltP_L_Limit            : REAL := 25.0;           (* Melt Pressure Low Warning [bar] *)")
    lines.append("    rAlarm_MeltP_LL_Limit           : REAL := 12.0;           (* Melt Pressure Low-Low Starvation [bar] *)")
    lines.append("    rAlarm_MeltP_Deadband           : REAL := 2.0;            (* Melt Pressure Hysteresis Deadband [bar] *)")
    lines.append("    rAlarm_MeltP_HH_Timer           : REAL := 0.0;            (* Debounce Stopwatch HH [s] *)")
    lines.append("    rAlarm_MeltP_H_Timer            : REAL := 0.0;            (* Debounce Stopwatch H [s] *)")
    lines.append("    rAlarm_MeltP_L_Timer            : REAL := 0.0;            (* Debounce Stopwatch L [s] *)")
    lines.append("    rAlarm_MeltP_LL_Timer           : REAL := 0.0;            (* Debounce Stopwatch LL [s] *)")
    lines.append("")
    lines.append("    rAlarm_DieP_HH_Limit            : REAL := 260.0;          (* Die Pressure High-High Burst Trip [bar] *)")
    lines.append("    rAlarm_DieP_H_Limit             : REAL := 235.0;          (* Die Pressure High Warning [bar] *)")
    lines.append("    rAlarm_DieP_Deadband            : REAL := 5.0;            (* Die Pressure Deadband [bar] *)")
    lines.append("    rAlarm_DieP_HH_Timer            : REAL := 0.0;            (* Die Pressure HH Timer [s] *)")
    lines.append("    rAlarm_DieP_H_Timer             : REAL := 0.0;            (* Die Pressure H Timer [s] *)")
    lines.append("")
    lines.append("    rAlarm_Torque_HH_Limit          : REAL := 96.0;           (* Motor Torque High-High Trip [%] *)")
    lines.append("    rAlarm_Torque_H_Limit           : REAL := 88.0;           (* Motor Torque High Warning [%] *)")
    lines.append("    rAlarm_Torque_Deadband          : REAL := 2.5;            (* Motor Torque Deadband [%] *)")
    lines.append("    rAlarm_Torque_HH_Timer          : REAL := 0.0;            (* Torque HH Debounce Timer [s] *)")
    lines.append("    rAlarm_Torque_H_Timer           : REAL := 0.0;            (* Torque H Debounce Timer [s] *)")
    lines.append("")
    lines.append("    rAlarm_Vac_HH_Limit             : REAL := -0.750;         (* Vacuum Vent Loss of Vacuum Trip [bar] *)")
    lines.append("    rAlarm_Vac_H_Limit              : REAL := -0.880;         (* Vacuum Vent Degradation Warning [bar] *)")
    lines.append("    rAlarm_Vac_Deadband             : REAL := 0.040;          (* Vacuum Deadband [bar] *)")
    lines.append("    rAlarm_Vac_HH_Timer             : REAL := 0.0;            (* Vacuum HH Debounce Timer [s] *)")
    lines.append("    rAlarm_Vac_H_Timer              : REAL := 0.0;            (* Vacuum H Debounce Timer [s] *)")
    lines.append("")
    lines.append("    rAlarm_ScreenDP_HH_Limit        : REAL := 55.0;           (* Screen Filter DP High-High Shift Trip [bar] *)")
    lines.append("    rAlarm_ScreenDP_H_Limit         : REAL := 42.0;           (* Screen Filter DP High Warning [bar] *)")
    lines.append("    rAlarm_ScreenDP_Deadband        : REAL := 3.0;            (* Screen DP Deadband [bar] *)")
    lines.append("    rAlarm_ScreenDP_HH_Timer        : REAL := 0.0;            (* Screen DP HH Timer [s] *)")
    lines.append("    rAlarm_ScreenDP_H_Timer         : REAL := 0.0;            (* Screen DP H Timer [s] *)")
    lines.append("")

    # ISO 13849-1 Cat 4 Safety Logic Trackers
    lines.append("    (* --- ISO 13849-1 Category 4 Dual-Channel Discrepancy Trackers --- *)")
    lines.append("    rSafety_DiscrepMaxSec           : REAL := 0.050;          (* Dual-Channel Permissible Skew Window [s] *)")
    lines.append("    rSafety_EStop_DiscrepTimer      : REAL := 0.0;            (* E-Stop Skew Accumulator [s] *)")
    lines.append("    rSafety_Rupture_DiscrepTimer    : REAL := 0.0;            (* Rupture Disk Skew Accumulator [s] *)")
    lines.append("    rSafety_Hopper_DiscrepTimer     : REAL := 0.0;            (* Hopper Gate Skew Accumulator [s] *)")
    lines.append("    rSafety_SideFeeder_DiscrepTimer : REAL := 0.0;            (* Side Stuffer Skew Accumulator [s] *)")
    lines.append("    rSafety_Pellet_DiscrepTimer     : REAL := 0.0;            (* Pelletizer Skew Accumulator [s] *)")
    lines.append("    rSafety_TorqueSlip_DiscrepTimer : REAL := 0.0;            (* Slip Clutch Skew Accumulator [s] *)")
    lines.append("    rSafety_LubeOil_DiscrepTimer    : REAL := 0.0;            (* Lube Pressure Skew Accumulator [s] *)")
    lines.append("")
    lines.append("    bSafety_EStop_LatchedTrip       : BOOL := FALSE;          (* E-Stop Trip Latched *)")
    lines.append("    bSafety_Rupture_LatchedTrip     : BOOL := FALSE;          (* Rupture Disk Trip Latched *)")
    lines.append("    bSafety_Hopper_LatchedTrip      : BOOL := FALSE;          (* Hopper Gate Trip Latched *)")
    lines.append("    bSafety_SideFeeder_LatchedTrip  : BOOL := FALSE;          (* Side Feeder Trip Latched *)")
    lines.append("    bSafety_Pellet_LatchedTrip      : BOOL := FALSE;          (* Pelletizer Door Trip Latched *)")
    lines.append("    bSafety_TorqueSlip_LatchedTrip  : BOOL := FALSE;          (* Clutch Slip Trip Latched *)")
    lines.append("    bSafety_LubeOil_LatchedTrip     : BOOL := FALSE;          (* Lube Pressure Trip Latched *)")
    lines.append("")

    # Statistical Process Capability (Cpk) Accumulators
    lines.append("    (* --- Statistical Process Capability (Cpk) Rolling Windows --- *)")
    lines.append("    nCpk_SampleCount                : DINT := 0;              (* Number of Active Samples In Window *)")
    lines.append("    rCpk_MeltP_Sum                  : REAL := 0.0;            (* Sum of Melt Pressure Samples [bar] *)")
    lines.append("    rCpk_MeltP_SumSq                : REAL := 0.0;            (* Sum of Squares of Melt Pressure [bar^2] *)")
    lines.append("    rCpk_MeltP_Mean                 : REAL := 45.0;           (* Sample Mean Melt Pressure [bar] *)")
    lines.append("    rCpk_MeltP_Variance             : REAL := 0.25;           (* Sample Variance [bar^2] *)")
    lines.append("    rCpk_MeltP_StdDev               : REAL := 0.50;           (* Standard Deviation Sigma [bar] *)")
    lines.append("    rCpk_MeltP_USL                  : REAL := 55.0;           (* Upper Specification Limit [bar] *)")
    lines.append("    rCpk_MeltP_LSL                  : REAL := 35.0;           (* Lower Specification Limit [bar] *)")
    lines.append("")
    lines.append("    rCpk_DieT_Sum                   : REAL := 0.0;            (* Sum of Die Temp Samples [deg C] *)")
    lines.append("    rCpk_DieT_SumSq                 : REAL := 0.0;            (* Sum of Squares of Die Temp [deg C^2] *)")
    lines.append("    rCpk_DieT_Mean                  : REAL := 220.0;          (* Sample Mean Die Temp [deg C] *)")
    lines.append("    rCpk_DieT_Variance              : REAL := 1.0;            (* Sample Variance [deg C^2] *)")
    lines.append("    rCpk_DieT_StdDev                : REAL := 1.0;            (* Standard Deviation Sigma [deg C] *)")
    lines.append("    rCpk_DieT_USL                   : REAL := 230.0;          (* Upper Spec Limit [deg C] *)")
    lines.append("    rCpk_DieT_LSL                   : REAL := 210.0;          (* Lower Spec Limit [deg C] *)")
    lines.append("")
    lines.append("    rCpk_Torq_Sum                   : REAL := 0.0;            (* Sum of Motor Torque Samples [%] *)")
    lines.append("    rCpk_Torq_SumSq                 : REAL := 0.0;            (* Sum of Squares of Torque [%^2] *)")
    lines.append("    rCpk_Torq_Mean                  : REAL := 50.0;           (* Sample Mean Torque [%] *)")
    lines.append("    rCpk_Torq_Variance              : REAL := 2.25;           (* Sample Variance [%^2] *)")
    lines.append("    rCpk_Torq_StdDev                : REAL := 1.50;           (* Standard Deviation Sigma [%] *)")
    lines.append("    rCpk_Torq_USL                   : REAL := 75.0;           (* Upper Spec Limit [%] *)")
    lines.append("    rCpk_Torq_LSL                   : REAL := 25.0;           (* Lower Spec Limit [%] *)")
    lines.append("END_VAR")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_p1_vars()
    print(f"Phase 1 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
