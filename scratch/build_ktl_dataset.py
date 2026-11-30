# Comprehensive Assembler for FB_Automotive_PaintShop_CathodicElectrodeposition_KTL
import os, sys, json, uuid, re

def build_full_system():
    # -------------------------------------------------------------
    # 1. HEADER & VARIABLE DECLARATIONS
    # -------------------------------------------------------------
    header = """FUNCTION_BLOCK FB_Automotive_PaintShop_CathodicElectrodeposition_KTL
(*
====================================================================================================
 CYBER-PHYSICAL SYSTEM ARCHITECTURE SPECIFICATION
 DOMAIN: AUTOMOTIVE & COMMERCIAL VEHICLES / BODY-IN-WHITE (BIW) PAINT SHOP
 SYSTEM: CONTINUOUS CATHODIC ELECTRODEPOSITION (KTL / CED / E-COAT) IMMERSION TANK (450 m3)
         WITH MULTI-ZONE DC RECTIFIER THYRISTOR VOLTAGE PROFILING, DYNAMIC ANOLYTE DIALYSIS
         CELL CONDUCTIVITY REGULATION, AND 4-STAGE ULTRAFILTRATION PERMEATE CASCADE RINSE.
 TARGET FUNCTION BLOCK: FB_Automotive_PaintShop_CathodicElectrodeposition_KTL
 STANDARD COMPLIANCE: IEC 61131-3 3RD ED., ANSI/ISA-18.2-2016, ISO 13849-1 PLd / Cat 3,
                      IEC 61508 SIL-2, VDA 6.3 AUTOMOTIVE COATING AUDIT, DIN 55995, QUALICOAT
 DISCRETE SAMPLE TIME: Ts = 0.100 s (100.0 ms DETERMINISTIC HARD REAL-TIME PLC SCAN TASK)

 PROCESS SUMMARY & PHYSICOCHEMICAL MECHANISMS:
   The continuous cathodic electrocoat (KTL/CED) bath consists of 450 m3 of water-borne
   cationic epoxy-polyurethane resin emulsion stabilized with organic carboxylic acid
   (formic, acetic, or lactic acid). As vehicle car bodies (BIW, surface area 85 to 110 m2)
   are submerged on an articulated pendulum skid conveyor, DC potential is applied across
   three distinct longitudinal zones:
     - Zone 1 (Entry/Wetting): Soft-start thyristor ramp (50 to 180 V DC) to suppress initial
       gas pocket spark arcing, excessive hydrogen evolution, and entry cratering/pinholes.
     - Zone 2 (Throwing Power): High voltage (280 to 340 V DC) driving electrical flux into
       deep Faraday-shielded interior structural box sections, rocker sills, and A/B/C pillars.
     - Zone 3 (Film Build & Saturation): Controlled voltage (340 to 380 V DC) driving film
       dielectric resistance to terminal saturation (target dry film thickness: 18.0 to 22.0 um).

   Electrochemical Reactions at Cathode (Vehicle Body):
     2 H2O + 2 e- -> H2 (gas) ^ + 2 OH- (interfacial pH rise to > 11.5)
     R-NH+ + OH- -> R-N: + H2O (cationic resin precipitation and film coalescence)
   Electrochemical Reactions at Anode (Stainless 316L / Titanium MMO Dialysis Cells):
     2 H2O -> O2 (gas) ^ + 4 H+ + 4 e- (acidification of anolyte circuit)
     R-COO- counter-ions migrate across semi-permeable anion exchange membranes.

   Closed-Loop Subsystems Integrated in this Function Block:
     1. Triple Modular Redundant (2oo3) sensor voting for pH, conductivity, and temperature.
     2. 4x4 Cyber-Physical State-Space electrodeposition model (x[k+1] = A*x[k] + B*u[k]).
     3. 5-Horizon Receding-Horizon Model Predictive Control (MPC) with Adjoint Costate
        Recursion and Projected Gradient Descent (PGD) voltage slew limiting (dV/dt <= 15 V/s).
     4. 14-Stage PackML Finite State Machine governing the full immersion and rinse sequence.
     5. Multi-stage counter-current Ultrafiltration (UF) permeate cascade drag-out recovery.
     6. Dynamic anolyte dialysis membrane cell flush and neutralization conductivity balance.
     7. ANSI/ISA-18.2 multi-tiered alarm management with 32-bit bit-packed industrial diagnostics.
====================================================================================================
*)
VAR_INPUT
    (* Master Operational Modes & Safety Interlocks *)
    bEnable                         : BOOL;     (* Master system enable command [BOOL] *)
    bAutoMode                       : BOOL;     (* Automatic cycle mode selected [BOOL] *)
    bEmergencyStop                  : BOOL;     (* Hardwired SIL-3 emergency stop circuit healthy [BOOL] *)
    bResetAlarms                    : BOOL;     (* Fault reset and trip acknowledge push-button [BOOL] *)
    bRecipeSelect_SUV               : BOOL;     (* BIW Recipe Profile: Large SUV / Light Truck [BOOL] *)
    bRecipeSelect_Sedan             : BOOL;     (* BIW Recipe Profile: Compact / Midsize Sedan [BOOL] *)

    (* Conveyor & Skid Kinematics Feedback *)
    rConveyorSpeed_Actual           : REAL;     (* Actual overhead pendulum conveyor transit speed [m/min] *)
    rConveyorPosition_Skid          : REAL;     (* Skid carriage longitudinal encoder position [m] *)
    rSkidTiltAngle_Actual           : REAL;     (* Articulated skid pitch tilt angle feedback [deg] *)
    bBodyPresent_Entry              : BOOL;     (* Optical laser body-in-white presence sensor at tank entry [BOOL] *)
    bBodyPresent_Exit               : BOOL;     (* Optical laser body-in-white presence sensor at tank exit [BOOL] *)
    rBodySurfaceArea_m2             : REAL;     (* Total effective vehicle surface area to be coated [m2] *)
    rCavityDepth_m                  : REAL;     (* Maximum internal box section cavity depth to penetrate [m] *)

    (* 2oo3 Triple Modular Redundancy (TMR) Immersion Bath Sensor Triads *)
    rPH_Sensor_A                    : REAL;     (* Immersion bath pH Channel A glass electrode [pH] *)
    rPH_Sensor_B                    : REAL;     (* Immersion bath pH Channel B glass electrode [pH] *)
    rPH_Sensor_C                    : REAL;     (* Immersion bath pH Channel C glass electrode [pH] *)
    rConductivity_Sensor_A          : REAL;     (* Bath specific electrical conductivity Channel A [uS/cm] *)
    rConductivity_Sensor_B          : REAL;     (* Bath specific electrical conductivity Channel B [uS/cm] *)
    rConductivity_Sensor_C          : REAL;     (* Bath specific electrical conductivity Channel C [uS/cm] *)
    rTemperature_Sensor_A           : REAL;     (* Immersion bath 4-wire Pt100 RTD Channel A [deg C] *)
    rTemperature_Sensor_B           : REAL;     (* Immersion bath 4-wire Pt100 RTD Channel B [deg C] *)
    rTemperature_Sensor_C           : REAL;     (* Immersion bath 4-wire Pt100 RTD Channel C [deg C] *)

    (* DC Rectifier Thyristor / IGBT Electrical Instrumentation *)
    rRectifier_Zone1_Current_Actual : REAL;     (* Thyristor Rectifier Zone 1 actual DC cathode current [A] *)
    rRectifier_Zone2_Current_Actual : REAL;     (* Thyristor Rectifier Zone 2 actual DC cathode current [A] *)
    rRectifier_Zone3_Current_Actual : REAL;     (* Thyristor Rectifier Zone 3 actual DC cathode current [A] *)
    rRectifier_Zone1_Voltage_Actual : REAL;     (* Thyristor Rectifier Zone 1 actual busbar DC voltage [V] *)
    rRectifier_Zone2_Voltage_Actual : REAL;     (* Thyristor Rectifier Zone 2 actual busbar DC voltage [V] *)
    rRectifier_Zone3_Voltage_Actual : REAL;     (* Thyristor Rectifier Zone 3 actual busbar DC voltage [V] *)

    (* Fluidics, Anolyte Dialysis & Ultrafiltration Hydraulics *)
    rAnolyteConductivity_Actual     : REAL;     (* Anolyte dialysis loop bulk electrical conductivity [uS/cm] *)
    rAnolyteFlow_Actual             : REAL;     (* Anolyte dialysis membrane cell circulation flow [l/min] *)
    rCirculationPump1_Pressure      : REAL;     (* Tank venturi eductor main circulation pump 1 discharge pressure [bar] *)
    rCirculationPump2_Pressure      : REAL;     (* Tank venturi eductor main circulation pump 2 discharge pressure [bar] *)
    rUF_PermeateFeed_Pressure       : REAL;     (* Ultrafiltration membrane spiral element inlet feed pressure [bar] *)
    rUF_PermeateConcentrate_Pressure: REAL;     (* Ultrafiltration membrane retentate discharge pressure [bar] *)
    rUF_PermeatePermeate_Pressure   : REAL;     (* Ultrafiltration permeate discharge line backpressure [bar] *)
    rEductorTotalFlow_Actual        : REAL;     (* Tank bottom venturi agitation eductor total header flow [m3/h] *)
    rChillerSupplyTemp_Actual       : REAL;     (* Secondary plate heat exchanger cooling glycol supply temp [deg C] *)
END_VAR

VAR_OUTPUT
    (* Actuator Voltage Setpoints to DC Rectifier Power Supplies *)
    rRectifier_Zone1_Voltage_Cmd    : REAL;     (* Zone 1 thyristor soft-start voltage setpoint [V] *)
    rRectifier_Zone2_Voltage_Cmd    : REAL;     (* Zone 2 high-voltage throwing power setpoint [V] *)
    rRectifier_Zone3_Voltage_Cmd    : REAL;     (* Zone 3 final film build voltage setpoint [V] *)

    (* Chemical Dosing, Flush & Thermal Actuation Modulating Commands *)
    rAnolyteAcidDosing_Valve_Cmd    : REAL;     (* Anolyte dialysis organic acid neutralizer dosing valve [0..100 %] *)
    rAnolyteFlushDI_Valve_Cmd       : REAL;     (* Anolyte dialysis deionized water flush dump valve [0..100 %] *)
    rChillerValve_Cooling_Cmd       : REAL;     (* Plate heat exchanger chilled water modulating valve [0..100 %] *)

    (* Motorized Pumps, Cascade Spray Solenoids & Skid Articulation *)
    bCirculationPump1_RunCmd        : BOOL;     (* Main immersion bath venturi eductor pump 1 motor contactor [BOOL] *)
    bCirculationPump2_RunCmd        : BOOL;     (* Main immersion bath venturi eductor pump 2 motor contactor [BOOL] *)
    bAnolyteCirculationPump_RunCmd  : BOOL;     (* Anolyte membrane circulation booster pump contactor [BOOL] *)
    bUF_PermeateSpray1_RunCmd       : BOOL;     (* 1st Stage counter-current UF permeate spray rinse booster pump [BOOL] *)
    bUF_PermeateSpray2_RunCmd       : BOOL;     (* 2nd Stage counter-current UF permeate spray rinse booster pump [BOOL] *)
    bDI_FinalRinseSpray_RunCmd      : BOOL;     (* 4th Stage virgin deionized water final mist rinse solenoid [BOOL] *)
    rSkidTiltAngle_Target_Cmd       : REAL;     (* Articulated conveyor carriage entry/exit pitch angle command [deg] *)

    (* First-Principles Cyber-Physical State Estimates & Process Observers *)
    rEstimatedFilmThickness         : REAL;     (* State-space estimated dry film thickness on vehicle body [um] *)
    rEstimatedFilmResistance        : REAL;     (* State-space estimated specific electrical film resistance [Ohm*m2] *)
    rEstimatedCavityThrowPower      : REAL;     (* Real-time internal rocker sill electrical throwing power index [%] *)
    rEstimatedCoulombicYield        : REAL;     (* Instantaneous electrochemical resin deposition yield [mg/C] *)
    rEstimatedTotalBathCurrent      : REAL;     (* Summed instantaneous DC deposition current across all zones [A] *)
    rEstimatedJouleanThermalPower_kW: REAL;     (* Joulean thermal dissipation rate released into bath liquid [kW] *)

    (* PackML Operational State Machine & ISA-18.2 Bit-Packed Status Words *)
    nFSM_CurrentState               : INT;      (* Active PackML sequential operational state code [INT] *)
    dwStatusWord                    : DWORD;    (* 32-bit bit-packed industrial system operational status word [DWORD] *)
    dwAlarmWord1                    : DWORD;    (* 32-bit bit-packed ISA-18.2 critical trip and safety alarm word 1 [DWORD] *)
    dwAlarmWord2                    : DWORD;    (* 32-bit bit-packed ISA-18.2 warning and sensor degradation word 2 [DWORD] *)
    bSystemReady                    : BOOL;     (* System interlocks satisfied and ready for vehicle immersion [BOOL] *)
    bSystemFaulted                  : BOOL;     (* Critical trip active requiring rectifier emergency cut-off [BOOL] *)
    bDegradedSensorMode             : BOOL;     (* TMR sensor voting operating in duplex or simplex degraded mode [BOOL] *)
    bPermeateCascadeActive          : BOOL;     (* Ultrafiltration counter-current cascade spray headers active [BOOL] *)
END_VAR

VAR
    (* Deterministic Real-Time Base Execution Parameters *)
    c_rTs                           : REAL := 0.100;    (* Hard deterministic cycle scan time: 100 ms [s] *)
    rCycleScanCounter               : DINT := 0;        (* Rolling task execution cycle counter [DINT] *)

    (* Fundamental Physicochemical & Electrochemical System Constants *)
    c_rFaradayConst                 : REAL := 96485.3;  (* Faraday electrochemical constant [C/mol] *)
    c_rResinEquivWeight             : REAL := 1250.0;   (* Amine functionalized epoxy resin equivalent weight [g/eq] *)
    c_rCoulombicEfficiency          : REAL := 0.880;    (* Coulombic resin precipitation efficiency factor [ratio] *)
    c_rDryResinDensity              : REAL := 1280.0;   (* Cured electrocoat dry polymer mass density [kg/m3] *)
    c_rFilmResistivity_rho          : REAL := 1.65E7;   (* Specific electrical volume resistivity of dense film [Ohm*m] *)
    c_rBathVolume_m3                : REAL := 450.0;    (* Main cathodic electrodeposition dip tank liquid volume [m3] *)
    c_rBathMass_kg                  : REAL := 472500.0; (* Immersion bath liquid mass (density = 1050 kg/m3) [kg] *)
    c_rSpecificHeat_Cp              : REAL := 4.184;    (* Bath emulsion specific heat capacity [kJ/kg*K] *)
    c_rRuptureVoltageLimit          : REAL := 395.0;    (* Dielectric breakdown rupture voltage of wet film [V] *)
    c_rMaxVoltageSlewRate           : REAL := 15.0;     (* Maximum allowable thyristor voltage ramp rate [V/s] *)

    (* 2oo3 Triple Modular Redundancy (TMR) Sensor Voting Internal Variables *)
    (* pH Triad Structures *)
    rPH_Voted                       : REAL := 5.85;     (* Voted median/duplex process pH value [pH] *)
    nPH_VotingMode                  : INT := 3;         (* 3=Triplex, 2=Duplex, 1=Simplex, 0=Faulted Trip [INT] *)
    bPH_Healthy_A                   : BOOL := TRUE;     (* Channel A glass electrode health status [BOOL] *)
    bPH_Healthy_B                   : BOOL := TRUE;     (* Channel B glass electrode health status [BOOL] *)
    bPH_Healthy_C                   : BOOL := TRUE;     (* Channel C glass electrode health status [BOOL] *)
    rPH_Diff_AB                     : REAL := 0.0;      (* Absolute deviation between sensor A and B [pH] *)
    rPH_Diff_BC                     : REAL := 0.0;      (* Absolute deviation between sensor B and C [pH] *)
    rPH_Diff_CA                     : REAL := 0.0;      (* Absolute deviation between sensor C and A [pH] *)
    rPH_Timer_AB                    : REAL := 0.0;      (* Channel AB persistent discrepancy timer [s] *)
    rPH_Timer_BC                    : REAL := 0.0;      (* Channel BC persistent discrepancy timer [s] *)
    rPH_Timer_CA                    : REAL := 0.0;      (* Channel CA persistent discrepancy timer [s] *)
    c_rPH_Discrepancy_Limit         : REAL := 0.180;    (* Inter-channel allowable tolerance band [pH] *)
    c_rPH_Discrepancy_TimeLimit     : REAL := 3.000;    (* Inter-channel discrepancy persistence filter [s] *)

    (* Bath Electrical Conductivity Triad Structures *)
    rCond_Voted                     : REAL := 1550.0;   (* Voted median/duplex bath conductivity value [uS/cm] *)
    nCond_VotingMode                : INT := 3;         (* 3=Triplex, 2=Duplex, 1=Simplex, 0=Faulted Trip [INT] *)
    bCond_Healthy_A                 : BOOL := TRUE;     (* Channel A toroidal inductive coil health [BOOL] *)
    bCond_Healthy_B                 : BOOL := TRUE;     (* Channel B toroidal inductive coil health [BOOL] *)
    bCond_Healthy_C                 : BOOL := TRUE;     (* Channel C toroidal inductive coil health [BOOL] *)
    rCond_Diff_AB                   : REAL := 0.0;      (* Absolute deviation between sensor A and B [uS/cm] *)
    rCond_Diff_BC                   : REAL := 0.0;      (* Absolute deviation between sensor B and C [uS/cm] *)
    rCond_Diff_CA                   : REAL := 0.0;      (* Absolute deviation between sensor C and A [uS/cm] *)
    rCond_Timer_AB                  : REAL := 0.0;      (* Channel AB persistent discrepancy timer [s] *)
    rCond_Timer_BC                  : REAL := 0.0;      (* Channel BC persistent discrepancy timer [s] *)
    rCond_Timer_CA                  : REAL := 0.0;      (* Channel CA persistent discrepancy timer [s] *)
    c_rCond_Discrepancy_Limit       : REAL := 65.00;    (* Inter-channel allowable tolerance band [uS/cm] *)
    c_rCond_Discrepancy_TimeLimit   : REAL := 3.000;    (* Inter-channel discrepancy persistence filter [s] *)

    (* Bath Temperature Triad Structures *)
    rTemp_Voted                     : REAL := 29.50;    (* Voted median/duplex bath temperature value [deg C] *)
    nTemp_VotingMode                : INT := 3;         (* 3=Triplex, 2=Duplex, 1=Simplex, 0=Faulted Trip [INT] *)
    bTemp_Healthy_A                 : BOOL := TRUE;     (* Channel A 4-wire Pt100 RTD health [BOOL] *)
    bTemp_Healthy_B                 : BOOL := TRUE;     (* Channel B 4-wire Pt100 RTD health [BOOL] *)
    bTemp_Healthy_C                 : BOOL := TRUE;     (* Channel C 4-wire Pt100 RTD health [BOOL] *)
    rTemp_Diff_AB                   : REAL := 0.0;      (* Absolute deviation between sensor A and B [deg C] *)
    rTemp_Diff_BC                   : REAL := 0.0;      (* Absolute deviation between sensor B and C [deg C] *)
    rTemp_Diff_CA                   : REAL := 0.0;      (* Absolute deviation between sensor C and A [deg C] *)
    rTemp_Timer_AB                  : REAL := 0.0;      (* Channel AB persistent discrepancy timer [s] *)
    rTemp_Timer_BC                  : REAL := 0.0;      (* Channel BC persistent discrepancy timer [s] *)
    rTemp_Timer_CA                  : REAL := 0.0;      (* Channel CA persistent discrepancy timer [s] *)
    c_rTemp_Discrepancy_Limit       : REAL := 0.750;    (* Inter-channel allowable tolerance band [deg C] *)
    c_rTemp_Discrepancy_TimeLimit   : REAL := 3.000;    (* Inter-channel discrepancy persistence filter [s] *)

    (* First-Principles Cyber-Physical Discrete 4x4 State-Space System Matrices *)
    (* State Vector x[k]: x1=Film Resistance [Ohm*m2], x2=Film Thickness [um],
                         x3=Anolyte Conductivity [uS/cm], x4=Bath Temperature [deg C] *)
    (* Control Vector u[k]: u1=Zone 1 Voltage [V], u2=Zone 2 Voltage [V],
                           u3=Zone 3 Voltage [V], u4=Chiller Modulating Valve [%] *)
    rMatA_11 : REAL := 0.9850;  rMatA_12 : REAL := 0.0025;  rMatA_13 : REAL := 0.0000;  rMatA_14 : REAL := -0.0012;
    rMatA_21 : REAL := 0.0000;  rMatA_22 : REAL := 0.9920;  rMatA_23 : REAL := 0.0000;  rMatA_24 : REAL := 0.0008;
    rMatA_31 : REAL := 0.0000;  rMatA_32 : REAL := 0.0000;  rMatA_33 : REAL := 0.9910;  rMatA_34 : REAL := 0.0015;
    rMatA_41 : REAL := 0.0000;  rMatA_42 : REAL := 0.0000;  rMatA_43 : REAL := 0.0000;  rMatA_44 : REAL := 0.9965;

    rMatB_11 : REAL := 0.0085;  rMatB_12 : REAL := 0.0142;  rMatB_13 : REAL := 0.0195;  rMatB_14 : REAL := 0.0000;
    rMatB_21 : REAL := 0.0032;  rMatB_22 : REAL := 0.0068;  rMatB_23 : REAL := 0.0089;  rMatB_24 : REAL := 0.0000;
    rMatB_31 : REAL := 0.0045;  rMatB_32 : REAL := 0.0088;  rMatB_33 : REAL := 0.0112;  rMatB_34 : REAL := 0.0000;
    rMatB_41 : REAL := 0.0004;  rMatB_42 : REAL := 0.0009;  rMatB_43 : REAL := 0.0014;  rMatB_44 : REAL := -0.0048;

    rMatC_11 : REAL := 1.0000;  rMatC_12 : REAL := 0.0000;  rMatC_13 : REAL := 0.0000;  rMatC_14 : REAL := 0.0000;
    rMatC_21 : REAL := 0.0000;  rMatC_22 : REAL := 1.0000;  rMatC_23 : REAL := 0.0000;  rMatC_24 : REAL := 0.0000;
    rMatC_31 : REAL := 0.0000;  rMatC_32 : REAL := 0.0000;  rMatC_33 : REAL := 1.0000;  rMatC_34 : REAL := 0.0000;
    rMatC_41 : REAL := 0.0000;  rMatC_42 : REAL := 0.0000;  rMatC_43 : REAL := 0.0000;  rMatC_44 : REAL := 1.0000;

    rMatD_11 : REAL := 0.0000;  rMatD_12 : REAL := 0.0000;  rMatD_13 : REAL := 0.0000;  rMatD_14 : REAL := 0.0000;
    rMatD_21 : REAL := 0.0000;  rMatD_22 : REAL := 0.0000;  rMatD_23 : REAL := 0.0000;  rMatD_24 : REAL := 0.0000;
    rMatD_31 : REAL := 0.0000;  rMatD_32 : REAL := 0.0000;  rMatD_33 : REAL := 0.0000;  rMatD_34 : REAL := 0.0000;
    rMatD_41 : REAL := 0.0000;  rMatD_42 : REAL := 0.0000;  rMatD_43 : REAL := 0.0000;  rMatD_44 : REAL := 0.0000;

    (* Actual Internal Estimated State Vector x[k] and Projected Next State x[k+1] *)
    rState_x1                       : REAL := 15.0;     (* Specific film resistance [Ohm*m2] *)
    rState_x2                       : REAL := 0.0;      (* Deposited dry film thickness [um] *)
    rState_x3                       : REAL := 850.0;    (* Anolyte circuit conductivity [uS/cm] *)
    rState_x4                       : REAL := 29.50;    (* Immersion bath temperature [deg C] *)
    rState_x1_next                  : REAL := 15.0;     (* One-step forward predicted state x1 [Ohm*m2] *)
    rState_x2_next                  : REAL := 0.0;      (* One-step forward predicted state x2 [um] *)
    rState_x3_next                  : REAL := 850.0;    (* One-step forward predicted state x3 [uS/cm] *)
    rState_x4_next                  : REAL := 29.50;    (* One-step forward predicted state x4 [deg C] *)

    (* Model Predictive Control (MPC) Horizon N=5 Unrolled Variables *)
    (* State Reference Targets x_ref *)
    rMPC_ref_x1                     : REAL := 1250.0;   (* Target saturated film resistance [Ohm*m2] *)
    rMPC_ref_x2                     : REAL := 20.00;    (* Target nominal dry film thickness [um] *)
    rMPC_ref_x3                     : REAL := 750.0;    (* Target nominal anolyte conductivity [uS/cm] *)
    rMPC_ref_x4                     : REAL := 29.50;    (* Target bath temperature setpoint [deg C] *)

    (* Diagonal Quadratic Penalty Matrices: State Weight Q, Terminal Weight P, Input Weight R *)
    c_rWeightQ_x1                   : REAL := 0.0020;   (* Penalty weight for film resistance error *)
    c_rWeightQ_x2                   : REAL := 12.500;   (* Penalty weight for dry film thickness error *)
    c_rWeightQ_x3                   : REAL := 0.0050;   (* Penalty weight for anolyte conductivity error *)
    c_rWeightQ_x4                   : REAL := 8.0000;   (* Penalty weight for bath temperature error *)

    c_rWeightP_x1                   : REAL := 0.0060;   (* Terminal penalty weight for film resistance *)
    c_rWeightP_x2                   : REAL := 35.000;   (* Terminal penalty weight for film thickness *)
    c_rWeightP_x3                   : REAL := 0.0150;   (* Terminal penalty weight for anolyte conductivity *)
    c_rWeightP_x4                   : REAL := 24.000;   (* Terminal penalty weight for bath temperature *)

    c_rWeightR_u1                   : REAL := 0.0080;   (* Actuator effort penalty for Zone 1 voltage *)
    c_rWeightR_u2                   : REAL := 0.0060;   (* Actuator effort penalty for Zone 2 voltage *)
    c_rWeightR_u3                   : REAL := 0.0050;   (* Actuator effort penalty for Zone 3 voltage *)
    c_rWeightR_u4                   : REAL := 0.0120;   (* Actuator effort penalty for chiller valve *)

    (* Forward State Trajectory Predictions over Horizon N=5 (k = 0 to 5) *)
    rMPC_x1_k0 : REAL := 0.0;  rMPC_x1_k1 : REAL := 0.0;  rMPC_x1_k2 : REAL := 0.0;  rMPC_x1_k3 : REAL := 0.0;  rMPC_x1_k4 : REAL := 0.0;  rMPC_x1_k5 : REAL := 0.0;
    rMPC_x2_k0 : REAL := 0.0;  rMPC_x2_k1 : REAL := 0.0;  rMPC_x2_k2 : REAL := 0.0;  rMPC_x2_k3 : REAL := 0.0;  rMPC_x2_k4 : REAL := 0.0;  rMPC_x2_k5 : REAL := 0.0;
    rMPC_x3_k0 : REAL := 0.0;  rMPC_x3_k1 : REAL := 0.0;  rMPC_x3_k2 : REAL := 0.0;  rMPC_x3_k3 : REAL := 0.0;  rMPC_x3_k4 : REAL := 0.0;  rMPC_x3_k5 : REAL := 0.0;
    rMPC_x4_k0 : REAL := 0.0;  rMPC_x4_k1 : REAL := 0.0;  rMPC_x4_k2 : REAL := 0.0;  rMPC_x4_k3 : REAL := 0.0;  rMPC_x4_k4 : REAL := 0.0;  rMPC_x4_k5 : REAL := 0.0;

    (* Forward Control Input Trajectory over Horizon N=5 (k = 0 to 4) *)
    rMPC_u1_k0 : REAL := 120.0; rMPC_u1_k1 : REAL := 120.0; rMPC_u1_k2 : REAL := 120.0; rMPC_u1_k3 : REAL := 120.0; rMPC_u1_k4 : REAL := 120.0;
    rMPC_u2_k0 : REAL := 300.0; rMPC_u2_k1 : REAL := 300.0; rMPC_u2_k2 : REAL := 300.0; rMPC_u2_k3 : REAL := 300.0; rMPC_u2_k4 : REAL := 300.0;
    rMPC_u3_k0 : REAL := 350.0; rMPC_u3_k1 : REAL := 350.0; rMPC_u3_k2 : REAL := 350.0; rMPC_u3_k3 : REAL := 350.0; rMPC_u3_k4 : REAL := 350.0;
    rMPC_u4_k0 : REAL := 25.0;  rMPC_u4_k1 : REAL := 25.0;  rMPC_u4_k2 : REAL := 25.0;  rMPC_u4_k3 : REAL := 25.0;  rMPC_u4_k4 : REAL := 25.0;

    (* Backward Adjoint Costate Vector lambda[k] over Horizon N=5 (k = 0 to 5) *)
    rMPC_lambda1_k0 : REAL := 0.0; rMPC_lambda1_k1 : REAL := 0.0; rMPC_lambda1_k2 : REAL := 0.0; rMPC_lambda1_k3 : REAL := 0.0; rMPC_lambda1_k4 : REAL := 0.0; rMPC_lambda1_k5 : REAL := 0.0;
    rMPC_lambda2_k0 : REAL := 0.0; rMPC_lambda2_k1 : REAL := 0.0; rMPC_lambda2_k2 : REAL := 0.0; rMPC_lambda2_k3 : REAL := 0.0; rMPC_lambda2_k4 : REAL := 0.0; rMPC_lambda2_k5 : REAL := 0.0;
    rMPC_lambda3_k0 : REAL := 0.0; rMPC_lambda3_k1 : REAL := 0.0; rMPC_lambda3_k2 : REAL := 0.0; rMPC_lambda3_k3 : REAL := 0.0; rMPC_lambda3_k4 : REAL := 0.0; rMPC_lambda3_k5 : REAL := 0.0;
    rMPC_lambda4_k0 : REAL := 0.0; rMPC_lambda4_k1 : REAL := 0.0; rMPC_lambda4_k2 : REAL := 0.0; rMPC_lambda4_k3 : REAL := 0.0; rMPC_lambda4_k4 : REAL := 0.0; rMPC_lambda4_k5 : REAL := 0.0;

    (* Projected Gradient Descent (PGD) Gradient Vectors grad_u[k] (k = 0 to 4) *)
    rMPC_grad_u1_k0 : REAL := 0.0; rMPC_grad_u1_k1 : REAL := 0.0; rMPC_grad_u1_k2 : REAL := 0.0; rMPC_grad_u1_k3 : REAL := 0.0; rMPC_grad_u1_k4 : REAL := 0.0;
    rMPC_grad_u2_k0 : REAL := 0.0; rMPC_grad_u2_k1 : REAL := 0.0; rMPC_grad_u2_k2 : REAL := 0.0; rMPC_grad_u2_k3 : REAL := 0.0; rMPC_grad_u2_k4 : REAL := 0.0;
    rMPC_grad_u3_k0 : REAL := 0.0; rMPC_grad_u3_k1 : REAL := 0.0; rMPC_grad_u3_k2 : REAL := 0.0; rMPC_grad_u3_k3 : REAL := 0.0; rMPC_grad_u3_k4 : REAL := 0.0;
    rMPC_grad_u4_k0 : REAL := 0.0; rMPC_grad_u4_k1 : REAL := 0.0; rMPC_grad_u4_k2 : REAL := 0.0; rMPC_grad_u4_k3 : REAL := 0.0; rMPC_grad_u4_k4 : REAL := 0.0;

    c_rPGD_Alpha                    : REAL := 0.0280;   (* PGD descent step size tuning gain *)
    rPrevious_Voltage_Cmd_Z1        : REAL := 0.0;      (* Prior cycle voltage command for slew rate limiting [V] *)
    rPrevious_Voltage_Cmd_Z2        : REAL := 0.0;      (* Prior cycle voltage command for slew rate limiting [V] *)
    rPrevious_Voltage_Cmd_Z3        : REAL := 0.0;      (* Prior cycle voltage command for slew rate limiting [V] *)

    (* Euler Discretized Cavity Throwing Power Estimation Along Rocker Sill (5 Spatial Nodes) *)
    rCavity_NodeZ_0                 : REAL := 0.00;     (* Cavity entry outer surface node [m] *)
    rCavity_NodeZ_1                 : REAL := 0.46;     (* Cavity depth node 1 [m] *)
    rCavity_NodeZ_2                 : REAL := 0.92;     (* Cavity depth node 2 [m] *)
    rCavity_NodeZ_3                 : REAL := 1.38;     (* Cavity depth node 3 [m] *)
    rCavity_NodeZ_4                 : REAL := 1.85;     (* Cavity blind termination node 4 [m] *)
    rCavity_CurrentDensity_0        : REAL := 0.0;      (* Current density at node 0 [A/m2] *)
    rCavity_CurrentDensity_1        : REAL := 0.0;      (* Current density at node 1 [A/m2] *)
    rCavity_CurrentDensity_2        : REAL := 0.0;      (* Current density at node 2 [A/m2] *)
    rCavity_CurrentDensity_3        : REAL := 0.0;      (* Current density at node 3 [A/m2] *)
    rCavity_CurrentDensity_4        : REAL := 0.0;      (* Current density at node 4 [A/m2] *)
    rCavity_Thickness_0             : REAL := 0.0;      (* Deposited thickness at node 0 [um] *)
    rCavity_Thickness_1             : REAL := 0.0;      (* Deposited thickness at node 1 [um] *)
    rCavity_Thickness_2             : REAL := 0.0;      (* Deposited thickness at node 2 [um] *)
    rCavity_Thickness_3             : REAL := 0.0;      (* Deposited thickness at node 3 [um] *)
    rCavity_Thickness_4             : REAL := 0.0;      (* Deposited thickness at node 4 [um] *)

    (* 14-Stage PackML Operational State Machine Constants & Timers *)
    c_nState_STANDBY_IDLE           : INT := 0;         (* 00: Standby / Pre-immersion idle *)
    c_nState_BODY_ENTRY_SYNC        : INT := 10;        (* 10: BIW entry pitch synchronization *)
    c_nState_DIP_RAMP_DOWN          : INT := 20;        (* 20: Articulated conveyor dip ramp down *)
    c_nState_ZONE1_SOFT_START       : INT := 30;        (* 30: Rectifier Zone 1 soft-start ramp *)
    c_nState_ZONE2_THROWING_POWER   : INT := 40;        (* 40: Rectifier Zone 2 high-voltage throwing *)
    c_nState_ZONE3_FINAL_BUILD      : INT := 50;        (* 50: Rectifier Zone 3 saturation final build *)
    c_nState_VOLTAGE_RAMP_DOWN      : INT := 60;        (* 60: Controlled voltage ramp down prior to exit *)
    c_nState_LIFT_OUT_DRAIN_TILT    : INT := 70;        (* 70: Lift-out carriage upward drainage tilt *)
    c_nState_UF_PERMEATE_SPRAY1     : INT := 80;        (* 80: 1st stage UF counter-current permeate spray *)
    c_nState_UF_PERMEATE_SPRAY2     : INT := 90;        (* 90: 2nd stage UF cascade permeate rinse *)
    c_nState_DI_FINAL_RINSE         : INT := 100;       (* 100: Virgin deionized water mist rinse *)
    c_nState_SLUDGE_CIRCULATION     : INT := 110;       (* 110: Standby venturi eductor sludge sweep *)
    c_nState_DIALYSIS_ACID_FLUSH    : INT := 120;       (* 120: Anolyte cell acid flush & regeneration *)
    c_nState_EMERGENCY_ARC_TRIP     : INT := 999;       (* 999: Fast thyristor crowbar short-circuit trip *)

    nFSM_State                      : INT := 0;         (* Internal active state register *)
    nFSM_NextState                  : INT := 0;         (* Internal next state buffer *)
    rStateTimeElapsed               : REAL := 0.0;      (* Elapsed residence time in active state [s] *)
    bStateFirstScan                 : BOOL := TRUE;     (* First scan rising-edge strobe for state entry [BOOL] *)

    (* ANSI/ISA-18.2 Multi-Tier Process Alarm Limits, Deadbands & Timers *)
    (* Zone 1 Rectifier Current Alarms *)
    c_rCurrent_Z1_TripHH            : REAL := 1250.0;   (* Zone 1 DC overcurrent critical trip point [A] *)
    c_rCurrent_Z1_WarnH             : REAL := 1050.0;   (* Zone 1 DC high current warning limit [A] *)
    c_rCurrent_Z1_WarnL             : REAL := 80.0;     (* Zone 1 DC low current warning limit [A] *)
    c_rCurrent_Z1_TripLL            : REAL := 15.0;     (* Zone 1 DC current continuity loss trip [A] *)
    rCurrent_Z1_TimerHH             : REAL := 0.0;      (* Debounce integration timer for TripHH [s] *)
    rCurrent_Z1_TimerH              : REAL := 0.0;      (* Debounce integration timer for WarnH [s] *)
    rCurrent_Z1_TimerL              : REAL := 0.0;      (* Debounce integration timer for WarnL [s] *)
    rCurrent_Z1_TimerLL             : REAL := 0.0;      (* Debounce integration timer for TripLL [s] *)
    bAlarm_Current_Z1_HH            : BOOL := FALSE;    (* Latched alarm state [BOOL] *)
    bAlarm_Current_Z1_H             : BOOL := FALSE;    (* Latched alarm state [BOOL] *)
    bAlarm_Current_Z1_L             : BOOL := FALSE;    (* Latched alarm state [BOOL] *)
    bAlarm_Current_Z1_LL            : BOOL := FALSE;    (* Latched alarm state [BOOL] *)

    (* Zone 2 Rectifier Current Alarms *)
    c_rCurrent_Z2_TripHH            : REAL := 2600.0;   (* Zone 2 DC overcurrent critical trip point [A] *)
    c_rCurrent_Z2_WarnH             : REAL := 2200.0;   (* Zone 2 DC high current warning limit [A] *)
    c_rCurrent_Z2_WarnL             : REAL := 350.0;    (* Zone 2 DC low current warning limit [A] *)
    c_rCurrent_Z2_TripLL            : REAL := 50.0;     (* Zone 2 DC current continuity loss trip [A] *)
    rCurrent_Z2_TimerHH             : REAL := 0.0;      rCurrent_Z2_TimerH : REAL := 0.0;
    rCurrent_Z2_TimerL              : REAL := 0.0;      rCurrent_Z2_TimerLL : REAL := 0.0;
    bAlarm_Current_Z2_HH            : BOOL := FALSE;    bAlarm_Current_Z2_H : BOOL := FALSE;
    bAlarm_Current_Z2_L             : BOOL := FALSE;    bAlarm_Current_Z2_LL : BOOL := FALSE;

    (* Zone 3 Rectifier Current Alarms *)
    c_rCurrent_Z3_TripHH            : REAL := 1650.0;   (* Zone 3 DC overcurrent critical trip point [A] *)
    c_rCurrent_Z3_WarnH             : REAL := 1350.0;   (* Zone 3 DC high current warning limit [A] *)
    c_rCurrent_Z3_WarnL             : REAL := 150.0;    (* Zone 3 DC low current warning limit [A] *)
    c_rCurrent_Z3_TripLL            : REAL := 30.0;     (* Zone 3 DC current continuity loss trip [A] *)
    rCurrent_Z3_TimerHH             : REAL := 0.0;      rCurrent_Z3_TimerH : REAL := 0.0;
    rCurrent_Z3_TimerL              : REAL := 0.0;      rCurrent_Z3_TimerLL : REAL := 0.0;
    bAlarm_Current_Z3_HH            : BOOL := FALSE;    bAlarm_Current_Z3_H : BOOL := FALSE;
    bAlarm_Current_Z3_L             : BOOL := FALSE;    bAlarm_Current_Z3_LL : BOOL := FALSE;

    (* Immersion Bath Temperature Alarms *)
    c_rTemp_TripHH                  : REAL := 34.00;    (* Thermal resin destabilization critical trip [deg C] *)
    c_rTemp_WarnH                   : REAL := 31.50;    (* High temperature chiller demand warning [deg C] *)
    c_rTemp_WarnL                   : REAL := 27.50;    (* Low temperature coalescence delay warning [deg C] *)
    c_rTemp_TripLL                  : REAL := 25.00;    (* Low bath temperature crystallization trip [deg C] *)
    c_rTemp_Deadband                : REAL := 0.350;    (* Alarm deadband hysteresis band [deg C] *)
    rTemp_TimerHH                   : REAL := 0.0;      rTemp_TimerH : REAL := 0.0;
    rTemp_TimerL                    : REAL := 0.0;      rTemp_TimerLL : REAL := 0.0;
    bAlarm_Temp_HH                  : BOOL := FALSE;    bAlarm_Temp_H : BOOL := FALSE;
    bAlarm_Temp_L                   : BOOL := FALSE;    bAlarm_Temp_LL : BOOL := FALSE;

    (* Immersion Bath pH Alarms *)
    c_rPH_TripHH                    : REAL := 6.45;     (* Excess base resin precipitation trip [pH] *)
    c_rPH_WarnH                     : REAL := 6.20;     (* High pH neutralization alert [pH] *)
    c_rPH_WarnL                     : REAL := 5.60;     (* Low pH excessive acid corrosivity alert [pH] *)
    c_rPH_TripLL                    : REAL := 5.30;     (* Ultra-low pH severe equipment corrosion trip [pH] *)
    c_rPH_Deadband                  : REAL := 0.050;    (* Alarm deadband hysteresis band [pH] *)
    rPH_TimerHH                     : REAL := 0.0;      rPH_TimerH : REAL := 0.0;
    rPH_TimerL                      : REAL := 0.0;      rPH_TimerLL : REAL := 0.0;
    bAlarm_PH_HH                    : BOOL := FALSE;    bAlarm_PH_H : BOOL := FALSE;
    bAlarm_PH_L                     : BOOL := FALSE;    bAlarm_PH_LL : BOOL := FALSE;

    (* Anolyte Circuit Electrical Conductivity Alarms *)
    c_rAnolyteCond_TripHH           : REAL := 1450.0;   (* Severe acid accumulation membrane rupture trip [uS/cm] *)
    c_rAnolyteCond_WarnH            : REAL := 1150.0;   (* High conductivity deionized flush trigger [uS/cm] *)
    c_rAnolyteCond_WarnL            : REAL := 450.0;    (* Low conductivity poor current transfer alert [uS/cm] *)
    c_rAnolyteCond_TripLL           : REAL := 250.0;    (* Critical demineralized water dilution trip [uS/cm] *)
    c_rAnolyteCond_Deadband         : REAL := 25.00;    (* Alarm deadband hysteresis band [uS/cm] *)
    rAnolyteCond_TimerHH            : REAL := 0.0;      rAnolyteCond_TimerH : REAL := 0.0;
    rAnolyteCond_TimerL             : REAL := 0.0;      rAnolyteCond_TimerLL : REAL := 0.0;
    bAlarm_AnolyteCond_HH           : BOOL := FALSE;    bAlarm_AnolyteCond_H : BOOL := FALSE;
    bAlarm_AnolyteCond_L            : BOOL := FALSE;    bAlarm_AnolyteCond_LL : BOOL := FALSE;

    (* Main Bath Circulation Pump 1 & 2 Discharge Pressure Alarms *)
    c_rPumpPress_TripHH             : REAL := 4.80;     (* High discharge pressure line blockage trip [bar] *)
    c_rPumpPress_WarnH              : REAL := 4.00;     (* High discharge filter clogg alert [bar] *)
    c_rPumpPress_WarnL              : REAL := 1.90;     (* Low discharge eductor cavitation alert [bar] *)
    c_rPumpPress_TripLL             : REAL := 1.20;     (* Loss of circulation pigment settling trip [bar] *)
    c_rPumpPress_Deadband           : REAL := 0.150;    (* Alarm deadband hysteresis band [bar] *)
    rPumpPress1_TimerHH             : REAL := 0.0;      rPumpPress1_TimerH : REAL := 0.0;
    rPumpPress1_TimerL              : REAL := 0.0;      rPumpPress1_TimerLL : REAL := 0.0;
    bAlarm_Pump1_HH                 : BOOL := FALSE;    bAlarm_Pump1_H : BOOL := FALSE;
    bAlarm_Pump1_L                  : BOOL := FALSE;    bAlarm_Pump1_LL : BOOL := FALSE;

    (* Ultrafiltration Skid Transmembrane Pressure (TMP) Calculation & Alarms *)
    rUF_TMP_Calculated              : REAL := 2.20;     (* Real-time transmembrane pressure [bar] *)
    c_rUF_TMP_TripHH                : REAL := 3.60;     (* Membrane compaction rupture trip limit [bar] *)
    c_rUF_TMP_WarnH                 : REAL := 3.00;     (* Chemical CIP backwash required warning [bar] *)
    c_rUF_TMP_WarnL                 : REAL := 1.40;     (* Low TMP seal leakage warning [bar] *)
    c_rUF_TMP_TripLL                : REAL := 0.80;     (* Feed pump cavitation loss of pressure trip [bar] *)
    rUF_TMP_TimerHH                 : REAL := 0.0;      rUF_TMP_TimerH : REAL := 0.0;
    rUF_TMP_TimerL                  : REAL := 0.0;      rUF_TMP_TimerLL : REAL := 0.0;
    bAlarm_UF_TMP_HH                : BOOL := FALSE;    bAlarm_UF_TMP_H : BOOL := FALSE;
    bAlarm_UF_TMP_L                 : BOOL := FALSE;    bAlarm_UF_TMP_LL : BOOL := FALSE;

    (* Tank Floor Eductor Agitation Flow Alarms *)
    c_rEductorFlow_WarnL            : REAL := 1850.0;   (* Low eductor header flow sludge warning [m3/h] *)
    c_rEductorFlow_TripLL           : REAL := 1400.0;   (* Critical low agitation settling hazard trip [m3/h] *)
    rEductorFlow_TimerL             : REAL := 0.0;      rEductorFlow_TimerLL : REAL := 0.0;
    bAlarm_EductorFlow_L            : BOOL := FALSE;    bAlarm_EductorFlow_LL : BOOL := FALSE;

    (* Dielectric Rupture Voltage Proximity & High dI/dt Spark Arcing Alarms *)
    rVoltageProximity_Zone1         : REAL := 0.0;      (* Margin to rupture voltage limit [V] *)
    rVoltageProximity_Zone2         : REAL := 0.0;      (* Margin to rupture voltage limit [V] *)
    rVoltageProximity_Zone3         : REAL := 0.0;      (* Margin to rupture voltage limit [V] *)
    rCurrent_RateOfChange_Z1        : REAL := 0.0;      (* Numerical derivative dI/dt Zone 1 [A/s] *)
    rCurrent_RateOfChange_Z2        : REAL := 0.0;      (* Numerical derivative dI/dt Zone 2 [A/s] *)
    rCurrent_RateOfChange_Z3        : REAL := 0.0;      (* Numerical derivative dI/dt Zone 3 [A/s] *)
    rPrevious_Current_Z1            : REAL := 0.0;      (* Prior cycle current for derivative calculation [A] *)
    rPrevious_Current_Z2            : REAL := 0.0;      (* Prior cycle current for derivative calculation [A] *)
    rPrevious_Current_Z3            : REAL := 0.0;      (* Prior cycle current for derivative calculation [A] *)
    c_rdIdt_ArcTripThreshold        : REAL := 8500.0;   (* Spark arcing crowbar trip threshold [A/s] *)
    bAlarm_ArcTrip_Z1               : BOOL := FALSE;    (* Fast latching crowbar arc trip Zone 1 [BOOL] *)
    bAlarm_ArcTrip_Z2               : BOOL := FALSE;    (* Fast latching crowbar arc trip Zone 2 [BOOL] *)
    bAlarm_ArcTrip_Z3               : BOOL := FALSE;    (* Fast latching crowbar arc trip Zone 3 [BOOL] *)

    (* Common Standard Debounce Filters *)
    c_rDebounce_Fast                : REAL := 0.200;    (* High-speed electrical debounce [s] *)
    c_rDebounce_Medium              : REAL := 1.500;    (* Hydraulic and pressure debounce [s] *)
    c_rDebounce_Slow                : REAL := 4.000;    (* Physicochemical and thermal debounce [s] *)

    (* Auxiliary Math Variables *)
    rMath_Temp1                     : REAL := 0.0;
    rMath_Temp2                     : REAL := 0.0;
    rMath_Temp3                     : REAL := 0.0;
    rMath_Temp4                     : REAL := 0.0;
    rMath_Temp5                     : REAL := 0.0;
    nLoopIdx                        : INT := 0;
END_VAR
"""
    
    p1 = build_phase1()
    p2 = build_phase2()
    p3 = build_phase3()
    p4 = build_phase4()
    p5 = build_phase5()
    
    full_code = header + p1 + p2 + p3 + p4 + p5
    return full_code

if __name__ == "__main__":
    code = build_full_system()
    print("Total character count:", len(code))
