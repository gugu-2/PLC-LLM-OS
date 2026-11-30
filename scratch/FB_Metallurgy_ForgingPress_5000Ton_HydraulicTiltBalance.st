FUNCTION_BLOCK FB_Metallurgy_ForgingPress_5000Ton_HydraulicTiltBalance
(* ==================================================================================================================== *)
(* SYSTEM SPECIFICATION:                                                                                                *)
(* 5,000-Ton (50 MN) Open-Die High-Speed Hydraulic Forging Press with Active Dynamic 4-Corner Ram Tilt Balancing,        *)
(* High-Response Proportional Cartridge Servo Valve Flow Regulation, Non-Linear Hydraulic Decompression Shockwave       *)
(* Mitigation Envelope (< 20 ms), and Integrated 120-Ton Rail-Bound Forging Manipulator Synchronous Pacing.             *)
(* Primary Industrial Application: Heavy Nuclear Reactor Rotor Shafts & Aerospace Superalloy Turbine Disk Cogging.       *)
(* Architecture: IEC 61131-3 Compliant Structured Text with First-Principles Cyber-Physical Observer, Receding-Horizon   *)
(* MPC Optimization (N=8), ANSI/ISA-18.2 Alarm Framework, and ISO 13849-1 Category 4 PL e Safety Instrumented Interlocks. *)
(* ==================================================================================================================== *)

VAR_INPUT
    (* --- SYSTEM SUPERVISORY & COMMAND INTERFACES --- *)
    bPress_Master_Enable                    : BOOL := FALSE;    (* Master press enable supervisory permissives [-] *)
    bPress_Auto_Cycle_Start                 : BOOL := FALSE;    (* Automatic high-speed cogging cycle start strobe [-] *)
    bPress_Cycle_Pause                      : BOOL := FALSE;    (* Pause forging stroke at current position [-] *)
    bPress_Fault_Reset                      : BOOL := FALSE;    (* Master fault reset acknowledge push-button [-] *)
    bCold_Start_Reset                       : BOOL := FALSE;    (* Force re-initialization of all internal state matrices [-] *)
    nForging_Recipe_ID                      : DINT := 1;        (* Active metallurgical forging recipe ID index [-] *)
    nSteel_Grade_Selection                  : DINT := 1;        (* Steel alloy grade: 1=26NiCrMoV14-5, 2=30CrNiMo8, 3=Inconel 718 [-] *)
    nOperational_Mode_Cmd                   : DINT := 1;        (* Mode: 1=Cogging, 2=Planishing, 3=Upsetting, 4=Die Calibration [-] *)

    (* --- METALLURGICAL & PROCESS TARGET SETPOINTS --- *)
    rTarget_Forged_Thickness_mm             : REAL := 650.0;    (* Final pass target billet forged thickness setpoint [mm] *)
    rTarget_Pass_Bite_Reduction_mm          : REAL := 45.0;     (* Single stroke downward draft reduction depth [mm] *)
    rFast_Approach_Speed_Cmd_mm_s           : REAL := 250.0;    (* High-speed gravity pre-fill downward approach speed [mm/s] *)
    rForging_Press_Speed_Cmd_mm_s           : REAL := 65.0;     (* Heavy high-force plastic deformation pressing speed [mm/s] *)
    rPlanishing_Stroke_Speed_mm_s           : REAL := 120.0;    (* High-frequency planishing finishing stroke speed [mm/s] *)
    rFast_Return_Lift_Speed_mm_s            : REAL := 200.0;    (* Pull-back cylinder rapid ram upward return speed [mm/s] *)
    rMax_Allowable_Ram_Tilt_mm              : REAL := 0.20;     (* Maximum permissible dynamic ram tilt deviation limit [mm] *)
    rTarget_Decompression_Time_ms           : REAL := 18.0;     (* Fast accumulator controlled decompression duration target [ms] *)
    rMain_Relief_Pressure_Limit_bar         : REAL := 350.0;    (* Main hydraulic cylinder safety relief pressure trip [bar] *)

    (* --- SENSOR TRIAD 1: 4-CORNER RAM POSITION LVDTS (12 CHANNELS: FL, FR, RL, RR x ChA/ChB/ChC) --- *)
    rLVDT_Ram_FL_ChA                        : REAL := 1200.0;   (* Front-Left Corner Ram Displacement Sensor ChA [mm] *)
    rLVDT_Ram_FL_ChB                        : REAL := 1200.0;   (* Front-Left Corner Ram Displacement Sensor ChB [mm] *)
    rLVDT_Ram_FL_ChC                        : REAL := 1200.0;   (* Front-Left Corner Ram Displacement Sensor ChC [mm] *)
    bLVDT_Ram_FL_ChA_Valid                  : BOOL := TRUE;     (* Front-Left Corner LVDT Channel A Transceiver Valid [-] *)
    bLVDT_Ram_FL_ChB_Valid                  : BOOL := TRUE;     (* Front-Left Corner LVDT Channel B Transceiver Valid [-] *)
    bLVDT_Ram_FL_ChC_Valid                  : BOOL := TRUE;     (* Front-Left Corner LVDT Channel C Transceiver Valid [-] *)

    rLVDT_Ram_FR_ChA                        : REAL := 1200.0;   (* Front-Right Corner Ram Displacement Sensor ChA [mm] *)
    rLVDT_Ram_FR_ChB                        : REAL := 1200.0;   (* Front-Right Corner Ram Displacement Sensor ChB [mm] *)
    rLVDT_Ram_FR_ChC                        : REAL := 1200.0;   (* Front-Right Corner Ram Displacement Sensor ChC [mm] *)
    bLVDT_Ram_FR_ChA_Valid                  : BOOL := TRUE;     (* Front-Right Corner LVDT Channel A Transceiver Valid [-] *)
    bLVDT_Ram_FR_ChB_Valid                  : BOOL := TRUE;     (* Front-Right Corner LVDT Channel B Transceiver Valid [-] *)
    bLVDT_Ram_FR_ChC_Valid                  : BOOL := TRUE;     (* Front-Right Corner LVDT Channel C Transceiver Valid [-] *)

    rLVDT_Ram_RL_ChA                        : REAL := 1200.0;   (* Rear-Left Corner Ram Displacement Sensor ChA [mm] *)
    rLVDT_Ram_RL_ChB                        : REAL := 1200.0;   (* Rear-Left Corner Ram Displacement Sensor ChB [mm] *)
    rLVDT_Ram_RL_ChC                        : REAL := 1200.0;   (* Rear-Left Corner Ram Displacement Sensor ChC [mm] *)
    bLVDT_Ram_RL_ChA_Valid                  : BOOL := TRUE;     (* Rear-Left Corner LVDT Channel A Transceiver Valid [-] *)
    bLVDT_Ram_RL_ChB_Valid                  : BOOL := TRUE;     (* Rear-Left Corner LVDT Channel B Transceiver Valid [-] *)
    bLVDT_Ram_RL_ChC_Valid                  : BOOL := TRUE;     (* Rear-Left Corner LVDT Channel C Transceiver Valid [-] *)

    rLVDT_Ram_RR_ChA                        : REAL := 1200.0;   (* Rear-Right Corner Ram Displacement Sensor ChA [mm] *)
    rLVDT_Ram_RR_ChB                        : REAL := 1200.0;   (* Rear-Right Corner Ram Displacement Sensor ChB [mm] *)
    rLVDT_Ram_RR_ChC                        : REAL := 1200.0;   (* Rear-Right Corner Ram Displacement Sensor ChC [mm] *)
    bLVDT_Ram_RR_ChA_Valid                  : BOOL := TRUE;     (* Rear-Right Corner LVDT Channel A Transceiver Valid [-] *)
    bLVDT_Ram_RR_ChB_Valid                  : BOOL := TRUE;     (* Rear-Right Corner LVDT Channel B Transceiver Valid [-] *)
    bLVDT_Ram_RR_ChC_Valid                  : BOOL := TRUE;     (* Rear-Right Corner LVDT Channel C Transceiver Valid [-] *)

    (* --- SENSOR TRIAD 2: MAIN HYDRAULIC CYLINDER PRESSURES (CYL 1, 2, 3) --- *)
    rPT_MainCyl_1_ChA                       : REAL := 180.0;    (* Main Pressing Cylinder 1 Chamber Pressure Sensor ChA [bar] *)
    rPT_MainCyl_1_ChB                       : REAL := 180.0;    (* Main Pressing Cylinder 1 Chamber Pressure Sensor ChB [bar] *)
    rPT_MainCyl_1_ChC                       : REAL := 180.0;    (* Main Pressing Cylinder 1 Chamber Pressure Sensor ChC [bar] *)
    bPT_MainCyl_1_ChA_Valid                 : BOOL := TRUE;     (* Cylinder 1 Pressure Transmitter Channel A Health [-] *)
    bPT_MainCyl_1_ChB_Valid                 : BOOL := TRUE;     (* Cylinder 1 Pressure Transmitter Channel B Health [-] *)
    bPT_MainCyl_1_ChC_Valid                 : BOOL := TRUE;     (* Cylinder 1 Pressure Transmitter Channel C Health [-] *)

    rPT_MainCyl_2_ChA                       : REAL := 180.0;    (* Main Pressing Cylinder 2 Chamber Pressure Sensor ChA [bar] *)
    rPT_MainCyl_2_ChB                       : REAL := 180.0;    (* Main Pressing Cylinder 2 Chamber Pressure Sensor ChB [bar] *)
    rPT_MainCyl_2_ChC                       : REAL := 180.0;    (* Main Pressing Cylinder 2 Chamber Pressure Sensor ChC [bar] *)
    bPT_MainCyl_2_ChA_Valid                 : BOOL := TRUE;     (* Cylinder 2 Pressure Transmitter Channel A Health [-] *)
    bPT_MainCyl_2_ChB_Valid                 : BOOL := TRUE;     (* Cylinder 2 Pressure Transmitter Channel B Health [-] *)
    bPT_MainCyl_2_ChC_Valid                 : BOOL := TRUE;     (* Cylinder 2 Pressure Transmitter Channel C Health [-] *)

    rPT_MainCyl_3_ChA                       : REAL := 180.0;    (* Main Pressing Cylinder 3 Chamber Pressure Sensor ChA [bar] *)
    rPT_MainCyl_3_ChB                       : REAL := 180.0;    (* Main Pressing Cylinder 3 Chamber Pressure Sensor ChB [bar] *)
    rPT_MainCyl_3_ChC                       : REAL := 180.0;    (* Main Pressing Cylinder 3 Chamber Pressure Sensor ChC [bar] *)
    bPT_MainCyl_3_ChA_Valid                 : BOOL := TRUE;     (* Cylinder 3 Pressure Transmitter Channel A Health [-] *)
    bPT_MainCyl_3_ChB_Valid                 : BOOL := TRUE;     (* Cylinder 3 Pressure Transmitter Channel B Health [-] *)
    bPT_MainCyl_3_ChC_Valid                 : BOOL := TRUE;     (* Cylinder 3 Pressure Transmitter Channel C Health [-] *)

    (* --- SENSOR TRIAD 3: 120-TON RAIL-BOUND MANIPULATOR TONG GRIP FORCES --- *)
    rLC_Manip_GripForce_ChA                 : REAL := 450.0;    (* Manipulator Tong Hydraulic Clamping Force ChA [kN] *)
    rLC_Manip_GripForce_ChB                 : REAL := 450.0;    (* Manipulator Tong Hydraulic Clamping Force ChB [kN] *)
    rLC_Manip_GripForce_ChC                 : REAL := 450.0;    (* Manipulator Tong Hydraulic Clamping Force ChC [kN] *)
    bLC_Manip_GripForce_ChA_Valid           : BOOL := TRUE;     (* Manipulator Grip Load Cell Channel A Health [-] *)
    bLC_Manip_GripForce_ChB_Valid           : BOOL := TRUE;     (* Manipulator Grip Load Cell Channel B Health [-] *)
    bLC_Manip_GripForce_ChC_Valid           : BOOL := TRUE;     (* Manipulator Grip Load Cell Channel C Health [-] *)

    (* --- SENSOR TRIAD 4: HYDRAULIC FLUID RESERVOIR & MANIFOLD TEMPERATURE RTDS --- *)
    rRTD_Oil_Temp_ChA                       : REAL := 48.5;     (* Main Hydraulic Fluid Reservoir Temperature Sensor ChA [deg C] *)
    rRTD_Oil_Temp_ChB                       : REAL := 48.5;     (* Main Hydraulic Fluid Reservoir Temperature Sensor ChB [deg C] *)
    rRTD_Oil_Temp_ChC                       : REAL := 48.5;     (* Main Hydraulic Fluid Reservoir Temperature Sensor ChC [deg C] *)
    bRTD_Oil_Temp_ChA_Valid                 : BOOL := TRUE;     (* Oil Temperature RTD Channel A Health [-] *)
    bRTD_Oil_Temp_ChB_Valid                 : BOOL := TRUE;     (* Oil Temperature RTD Channel B Health [-] *)
    bRTD_Oil_Temp_ChC_Valid                 : BOOL := TRUE;     (* Oil Temperature RTD Channel C Health [-] *)

    (* --- SENSOR TRIAD 5: HIGH-PRESSURE ACCUMULATOR BANK HEADER PRESSURE --- *)
    rPT_Accum_Bank_ChA                      : REAL := 315.0;    (* Central Hydro-Pneumatic Accumulator Header Pressure ChA [bar] *)
    rPT_Accum_Bank_ChB                      : REAL := 315.0;    (* Central Hydro-Pneumatic Accumulator Header Pressure ChB [bar] *)
    rPT_Accum_Bank_ChC                      : REAL := 315.0;    (* Central Hydro-Pneumatic Accumulator Header Pressure ChC [bar] *)
    bPT_Accum_Bank_ChA_Valid                : BOOL := TRUE;     (* Accumulator Header Pressure Transmitter ChA Health [-] *)
    bPT_Accum_Bank_ChB_Valid                : BOOL := TRUE;     (* Accumulator Header Pressure Transmitter ChB Health [-] *)
    bPT_Accum_Bank_ChC_Valid                : BOOL := TRUE;     (* Accumulator Header Pressure Transmitter ChC Health [-] *)

    (* --- 4-CORNER DYNAMIC TILT BALANCING CYLINDER DEDICATED PRESSURES --- *)
    rPT_TiltBal_Cyl_FL                      : REAL := 125.0;    (* Front-Left Corner Balancing Cylinder Pressure [bar] *)
    rPT_TiltBal_Cyl_FR                      : REAL := 125.0;    (* Front-Right Corner Balancing Cylinder Pressure [bar] *)
    rPT_TiltBal_Cyl_RL                      : REAL := 125.0;    (* Rear-Left Corner Balancing Cylinder Pressure [bar] *)
    rPT_TiltBal_Cyl_RR                      : REAL := 125.0;    (* Rear-Right Corner Balancing Cylinder Pressure [bar] *)
    rPT_PullBack_Cyl_L                      : REAL := 45.0;     (* Left Return Pull-Back Cylinder Annular Chamber Pressure [bar] *)
    rPT_PullBack_Cyl_R                      : REAL := 45.0;     (* Right Return Pull-Back Cylinder Annular Chamber Pressure [bar] *)

    (* --- 120-TON FORGING MANIPULATOR TELEMETRY & KINEMATICS --- *)
    rManip_Linear_Position_mm               : REAL := 4500.0;   (* Rail-Bound Manipulator Carriage Longitudinal Position [mm] *)
    rManip_Linear_Velocity_mm_s             : REAL := 0.0;      (* Rail-Bound Manipulator Longitudinal Track Speed [mm/s] *)
    rManip_Tong_Rotational_Angle_deg        : REAL := 0.0;      (* Ingot Rotation Spindle Angular Position [deg] *)
    rManip_Tong_Rotational_Speed_rpm        : REAL := 0.0;      (* Ingot Rotation Spindle Angular Velocity [rpm] *)
    bManip_In_Position_Strobe               : BOOL := TRUE;     (* Manipulator Carriage In-Position Handshake Signal [-] *)
    bManip_Rotation_Complete_Strobe         : BOOL := TRUE;     (* Manipulator 90-degree Step Rotation Complete Handshake [-] *)
    bManip_Emergency_Brake_Engaged          : BOOL := FALSE;    (* Manipulator Track Caliper Safety Brake Engaged [-] *)

    (* --- OPTICAL PYROMETRY & THERMAL METROLOGY --- *)
    rPyrometer_Ingot_Core_Temp_degC         : REAL := 1180.0;   (* Ingot Surface Optical Pyrometer Dual-Band Temperature [deg C] *)
    rPyrometer_Die_Upper_Temp_degC          : REAL := 320.0;    (* Upper Forging Anvil Die Embedded Thermocouple [deg C] *)
    rPyrometer_Die_Lower_Temp_degC          : REAL := 340.0;    (* Lower Forging Anvil Die Embedded Thermocouple [deg C] *)

    (* --- HARDWARE SAFETY INSTRUMENTED SYSTEM (SIS) INPUTS (CAT 4 / PL e) --- *)
    bSafety_DualCh_WedgeLock_Engaged_ChA    : BOOL := FALSE;    (* Ram Anti-Drop Mechanical Safety Wedge Lock Sensor ChA [-] *)
    bSafety_DualCh_WedgeLock_Engaged_ChB    : BOOL := FALSE;    (* Ram Anti-Drop Mechanical Safety Wedge Lock Sensor ChB [-] *)
    bSafety_Dump_Valves_Deenergized_ChA     : BOOL := FALSE;    (* Fast Hydraulic Pressure Safety Dump Valve Sense ChA [-] *)
    bSafety_Dump_Valves_Deenergized_ChB     : BOOL := FALSE;    (* Fast Hydraulic Pressure Safety Dump Valve Sense ChB [-] *)
    bSafety_Pit_Radar_Zone_Clear            : BOOL := TRUE;     (* Safety Perimeter 3D Safety Radar Pit Zone Clear [-] *)
    bSafety_Light_Curtain_Clear             : BOOL := TRUE;     (* High-Speed Optical Safety Light Curtain Active Zone Clear [-] *)
    bSafety_Operator_Shield_Locked          : BOOL := TRUE;     (* Operator Control Pulpit Armored Shield Door Interlock [-] *)
    bSafety_E_Stop_Master_Circuit_OK        : BOOL := TRUE;     (* Dual-Channel Emergency Stop Safety Circuit Healthy [-] *)
END_VAR

VAR_OUTPUT
    (* --- HIGH-RESPONSE PROPORTIONAL SERVO & LOGIC VALVE COMMANDS --- *)
    rValve_TiltBal_FL_Spool_Pct             : REAL := 0.0;      (* Front-Left Corner Proportional Balancing Valve Setpoint [%] *)
    rValve_TiltBal_FR_Spool_Pct             : REAL := 0.0;      (* Front-Right Corner Proportional Balancing Valve Setpoint [%] *)
    rValve_TiltBal_RL_Spool_Pct             : REAL := 0.0;      (* Rear-Left Corner Proportional Balancing Valve Setpoint [%] *)
    rValve_TiltBal_RR_Spool_Pct             : REAL := 0.0;      (* Rear-Right Corner Proportional Balancing Valve Setpoint [%] *)
    rValve_Main_HighFlow_Logic_Pct          : REAL := 0.0;      (* Main Cylinder High-Flow Proportional Logic Valve Command [%] *)
    rValve_PreFill_PreOpening_Pct           : REAL := 0.0;      (* Overhead Pre-Fill Check Valve Hydraulic Pilot Lift [%] *)
    rValve_PullBack_Servo_L_Pct             : REAL := 0.0;      (* Left Pull-Back Cylinder High-Response Proportional Valve [%] *)
    rValve_PullBack_Servo_R_Pct             : REAL := 0.0;      (* Right Pull-Back Cylinder High-Response Proportional Valve [%] *)

    (* --- NON-LINEAR FAST DECOMPRESSION CARTRIDGE VALVE COMMANDS --- *)
    rValve_Decompress_Stage1_Pct            : REAL := 0.0;      (* Soft-Bleed Decompression Cartridge Valve Stage 1 (0-5ms) [%] *)
    rValve_Decompress_Stage2_Pct            : REAL := 0.0;      (* Controlled Throttle Decompression Cartridge Stage 2 (5-12ms) [%] *)
    rValve_Decompress_Stage3_Pct            : REAL := 0.0;      (* High-Flow Main Decompression Logic Cartridge Stage 3 (12-20ms) [%] *)
    rValve_Decompress_Stage4_Dump_Pct       : REAL := 0.0;      (* Final Sump Exhaust Cartridge Stage 4 (>20ms) [%] *)

    (* --- 120-TON FORGING MANIPULATOR SYNCHRONOUS PACING HANDSHAKES --- *)
    bManip_Permit_Advance_Stroke            : BOOL := FALSE;    (* Strobe to Advance Manipulator Track Carriage by Bite Step [-] *)
    bManip_Permit_Rotate_Step               : BOOL := FALSE;    (* Strobe to Rotate Manipulator Spindle by Pass Angle [-] *)
    rManip_Target_Bite_Feed_mm              : REAL := 120.0;    (* Coordinated Manipulator Carriage Bite Step Increment [mm] *)
    rManip_Target_Tong_Angle_deg            : REAL := 90.0;     (* Coordinated Manipulator Spindle Turn Increment [deg] *)

    (* --- DIE DESCALING & ANVIL LUBRICATION ACTUATION --- *)
    bDie_Air_Blast_Descaler_Cmd             : BOOL := FALSE;    (* High-Pressure Compressed Air Scale Blow-Off Solenoid [-] *)
    bDie_Water_Mist_Descaler_Cmd            : BOOL := FALSE;    (* High-Pressure Water Mist De-Oxidation Jet Valve [-] *)
    bDie_Graphite_Lubrication_Pulse         : BOOL := FALSE;    (* Lower Anvil Die Graphite Lubricant Spray Pulse [-] *)

    (* --- REAL-TIME ESTIMATED METALLURGICAL & PRESS DYNAMICS --- *)
    rMeasured_Total_Press_Force_MN          : REAL := 0.0;      (* Instantaneous Total Forging Force Exerted by Ram [MN] *)
    rMeasured_Ram_Tilt_X_Pitch_mm           : REAL := 0.0;      (* Ram Transverse Dynamic Tilt Error (Pitch Angle) [mm] *)
    rMeasured_Ram_Tilt_Y_Roll_mm            : REAL := 0.0;      (* Ram Longitudinal Dynamic Tilt Error (Roll Angle) [mm] *)
    rMeasured_Ram_Tilt_Magnitude_mm         : REAL := 0.0;      (* Ram Resultant Hypotenuse Dynamic Tilt Error [mm] *)
    rCalculated_Eccentricity_X_mm           : REAL := 0.0;      (* Transverse Forging Center-of-Pressure Eccentric Offset [mm] *)
    rCalculated_Eccentricity_Y_mm           : REAL := 0.0;      (* Longitudinal Forging Center-of-Pressure Eccentric Offset [mm] *)
    rCalculated_Tilt_Moment_X_kNm           : REAL := 0.0;      (* Overturning Moment about Transverse Column Axis [kN*m] *)
    rCalculated_Tilt_Moment_Y_kNm           : REAL := 0.0;      (* Overturning Moment about Longitudinal Column Axis [kN*m] *)
    rInstantaneous_Flow_Stress_MPa          : REAL := 0.0;      (* Online Estimated Billet Hot Metal Plastic Flow Stress [MPa] *)
    rDecompression_Duration_Measured_ms     : REAL := 0.0;      (* Measured Pressure Decay Time from Pressing to Tank [ms] *)

    (* --- PACKML FSM CONTROLLER STATUS --- *)
    nPackML_Current_State                   : DINT := 10;       (* PackML Active State (10=Cleared, 110=FastApproach, 130=Press, etc) [-] *)
    nPackML_Previous_State                  : DINT := 0;        (* PackML Previous State [-] *)
    bPackML_State_Transition_Strobe         : BOOL := FALSE;    (* PackML State Transition Event Notification [-] *)
    nForging_Cycle_Stroke_Counter           : DINT := 0;        (* Total Completed Pressing Strokes in Current Billet Pass [-] *)

    (* --- STATISTICAL PROCESS CONTROL (SPC) METRICS --- *)
    rSPC_Forged_Thickness_Mean_mm           : REAL := 0.0;      (* Online Rolling Average Forged Billet Thickness [mm] *)
    rSPC_Forged_Thickness_StdDev_mm         : REAL := 0.0;      (* Online Standard Deviation of Forged Billet Thickness [mm] *)
    rSPC_Forged_Thickness_Cpk               : REAL := 0.0;      (* Real-Time Process Capability Index Cpk for Thickness [-] *)
    rSPC_Ram_Parallelism_Cpk                : REAL := 0.0;      (* Real-Time Process Capability Index Cpk for Ram Leveling [-] *)

    (* --- SAFETY SYSTEM INTERLOCK TRIPS & SIF ACTUATION --- *)
    bSIF_WedgeLocks_Emergency_Engaged       : BOOL := FALSE;    (* Dual Mechanical Ram Wedge Locks Slammed Home [< 30 ms] [-] *)
    bSIF_Safety_Dump_Valves_Failsafe_Open   : BOOL := FALSE;    (* Category 4 Fast Safety Hydraulic Dump Activated [-] *)
    bSIF_Safety_Trip_Latched                : BOOL := FALSE;    (* Safety Instrumented System Trip Latched Lockout [-] *)

    (* --- 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY & ALARM WORDS --- *)
    dwStatusWord1                           : DWORD := 16#0000; (* Status Word 1: Press Operating Modes & Permissives [-] *)
    dwStatusWord2                           : DWORD := 16#0000; (* Status Word 2: Hydraulic Valves & Pre-Fill States [-] *)
    dwStatusWord3                           : DWORD := 16#0000; (* Status Word 3: Manipulator Pacing & Interlocks [-] *)
    dwStatusWord4                           : DWORD := 16#0000; (* Status Word 4: Safety & Wedge Lock Verification [-] *)
    dwAlarmWord1                            : DWORD := 16#0000; (* Alarm Word 1: 4-Corner Ram Tilt Trips (HH, H) [-] *)
    dwAlarmWord2                            : DWORD := 16#0000; (* Alarm Word 2: Main Cylinder Overpressure (HH, H) [-] *)
    dwAlarmWord3                            : DWORD := 16#0000; (* Alarm Word 3: Accumulator Deficit & Fluid Overtemp [-] *)
    dwAlarmWord4                            : DWORD := 16#0000; (* Alarm Word 4: Eccentric Moment Overload Trips [-] *)
    dwAlarmWord5                            : DWORD := 16#0000; (* Alarm Word 5: 2oo3 TMR Sensor Discrepancy Latches [-] *)
    dwAlarmWord6                            : DWORD := 16#0000; (* Alarm Word 6: Manipulator Desynchronization Alarms [-] *)
    dwAlarmWord7                            : DWORD := 16#0000; (* Alarm Word 7: Decompression Envelope Violation Alarms [-] *)
    dwAlarmWord8                            : DWORD := 16#0000; (* Alarm Word 8: Safety Instrumented System (SIS) Cat 4 Trips [-] *)
END_VAR

VAR
    (* --- SYSTEM CYCLE TIMING & FIRST-SCAN SUPERVISION --- *)
    bCold_Start_Done                        : BOOL := FALSE;    (* First-scan initialization complete latch [-] *)
    rCycle_Time_Delta_t_s                   : REAL := 0.005;    (* Deterministic PLC task scan period: 5.0 ms [s] *)
    nCycle_Clock_Divider_100ms              : DINT := 0;        (* Clock divider counter for 100ms supervisory tasks [-] *)
    bClock_Pulse_100ms                      : BOOL := FALSE;    (* 100ms task synchronization heartbeat strobe [-] *)

    (* --- 2oo3 TMR VOTED INTERMEDIATE PHYSICAL QUANTITIES --- *)
    rVoted_Ram_Pos_FL_mm                    : REAL := 1200.0;   (* 2oo3 Voted Front-Left Ram Corner Position [mm] *)
    rVoted_Ram_Pos_FR_mm                    : REAL := 1200.0;   (* 2oo3 Voted Front-Right Ram Corner Position [mm] *)
    rVoted_Ram_Pos_RL_mm                    : REAL := 1200.0;   (* 2oo3 Voted Rear-Left Ram Corner Position [mm] *)
    rVoted_Ram_Pos_RR_mm                    : REAL := 1200.0;   (* 2oo3 Voted Rear-Right Ram Corner Position [mm] *)
    rVoted_MainCyl_Press_1_bar              : REAL := 180.0;    (* 2oo3 Voted Main Cylinder 1 Pressure [bar] *)
    rVoted_MainCyl_Press_2_bar              : REAL := 180.0;    (* 2oo3 Voted Main Cylinder 2 Pressure [bar] *)
    rVoted_MainCyl_Press_3_bar              : REAL := 180.0;    (* 2oo3 Voted Main Cylinder 3 Pressure [bar] *)
    rVoted_Manip_GripForce_kN               : REAL := 450.0;    (* 2oo3 Voted Manipulator Tong Clamping Force [kN] *)
    rVoted_Oil_Temp_degC                    : REAL := 48.5;     (* 2oo3 Voted Reservoir Hydraulic Fluid Temperature [deg C] *)
    rVoted_Accum_Bank_Press_bar             : REAL := 315.0;    (* 2oo3 Voted Central Accumulator Header Pressure [bar] *)

    (* --- 2oo3 DISCREPANCY TIMERS & DEGRADATION STATUS FLAGS --- *)
    nDiscrep_Timer_LVDT_FL_ms               : DINT := 0;        (* Front-Left LVDT Discrepancy Debounce Timer [ms] *)
    nDiscrep_Timer_LVDT_FR_ms               : DINT := 0;        (* Front-Right LVDT Discrepancy Debounce Timer [ms] *)
    nDiscrep_Timer_LVDT_RL_ms               : DINT := 0;        (* Rear-Left LVDT Discrepancy Debounce Timer [ms] *)
    nDiscrep_Timer_LVDT_RR_ms               : DINT := 0;        (* Rear-Right LVDT Discrepancy Debounce Timer [ms] *)
    nDiscrep_Timer_PT_Cyl1_ms               : DINT := 0;        (* Cylinder 1 PT Discrepancy Debounce Timer [ms] *)
    nDiscrep_Timer_PT_Cyl2_ms               : DINT := 0;        (* Cylinder 2 PT Discrepancy Debounce Timer [ms] *)
    nDiscrep_Timer_PT_Cyl3_ms               : DINT := 0;        (* Cylinder 3 PT Discrepancy Debounce Timer [ms] *)
    nDiscrep_Timer_LC_Manip_ms              : DINT := 0;        (* Manipulator Grip Load Cell Discrepancy Timer [ms] *)
    nDiscrep_Timer_RTD_Oil_ms               : DINT := 0;        (* Oil Temperature RTD Discrepancy Timer [ms] *)
    nDiscrep_Timer_PT_Accum_ms              : DINT := 0;        (* Accumulator PT Discrepancy Timer [ms] *)
    bDegraded_1oo2_LVDT_FL                  : BOOL := FALSE;    (* FL LVDT Degraded into 1oo2 Redundancy Mode [-] *)
    bDegraded_1oo2_LVDT_FR                  : BOOL := FALSE;    (* FR LVDT Degraded into 1oo2 Redundancy Mode [-] *)
    bDegraded_1oo2_LVDT_RL                  : BOOL := FALSE;    (* RL LVDT Degraded into 1oo2 Redundancy Mode [-] *)
    bDegraded_1oo2_LVDT_RR                  : BOOL := FALSE;    (* RR LVDT Degraded into 1oo2 Redundancy Mode [-] *)
    bDegraded_1oo2_PT_Cyl1                  : BOOL := FALSE;    (* Cyl 1 PT Degraded into 1oo2 Redundancy Mode [-] *)
    bDegraded_1oo2_PT_Cyl2                  : BOOL := FALSE;    (* Cyl 2 PT Degraded into 1oo2 Redundancy Mode [-] *)
    bDegraded_1oo2_PT_Cyl3                  : BOOL := FALSE;    (* Cyl 3 PT Degraded into 1oo2 Redundancy Mode [-] *)
    bDegraded_1oo2_LC_Manip                 : BOOL := FALSE;    (* Manipulator LC Degraded into 1oo2 Redundancy Mode [-] *)
    bDegraded_1oo2_RTD_Oil                  : BOOL := FALSE;    (* Oil RTD Degraded into 1oo2 Redundancy Mode [-] *)
    bDegraded_1oo2_PT_Accum                 : BOOL := FALSE;    (* Accumulator PT Degraded into 1oo2 Redundancy Mode [-] *)

    (* --- STATE-SPACE MATRICES A(8x8), B(8x4), C(4x8), D(4x4) --- *)
    mA_Matrix                               : ARRAY[1..8, 1..8] OF REAL; (* Discrete System Dynamics Matrix [-] *)
    mB_Matrix                               : ARRAY[1..8, 1..4] OF REAL; (* Discrete Input Coupling Matrix [-] *)
    mC_Matrix                               : ARRAY[1..4, 1..8] OF REAL; (* Discrete Output Measurement Matrix [-] *)
    mD_Matrix                               : ARRAY[1..4, 1..4] OF REAL; (* Discrete Direct Feedthrough Matrix [-] *)
    aX_Current                              : ARRAY[1..8] OF REAL;       (* Instantaneous Cyber-Physical Observer State Vector [-] *)
    aX_Predicted                            : ARRAY[1..8] OF REAL;       (* Prior One-Step-Ahead Predicted State Vector [-] *)
    aX_Reference                            : ARRAY[1..8] OF REAL;       (* Target State Vector Reference Setpoint [-] *)
    aU_Current                              : ARRAY[1..4] OF REAL;       (* Active Actuator Command Vector [-] *)
    aU_Reference                            : ARRAY[1..4] OF REAL;       (* Baseline Actuator Reference Vector [-] *)
    aY_Estimated                            : ARRAY[1..4] OF REAL;       (* Estimated Sensor Measurement Vector [-] *)

    (* --- MODEL PREDICTIVE CONTROL (MPC) HORIZON N=8 MATRICES & TRAJECTORIES --- *)
    mQ_StateWeight                          : ARRAY[1..8, 1..8] OF REAL; (* Diagonal State Tracking Penalty Matrix [-] *)
    mR_ActuatorWeight                       : ARRAY[1..4, 1..4] OF REAL; (* Diagonal Actuator Effort Penalty Matrix [-] *)
    mP_TerminalWeight                       : ARRAY[1..8, 1..8] OF REAL; (* Terminal State Costate Weight Matrix [-] *)
    aX_Traj                                 : ARRAY[0..8, 1..8] OF REAL; (* Unrolled Forward State Trajectory Matrix [-] *)
    aU_Traj                                 : ARRAY[0..7, 1..4] OF REAL; (* Unrolled Future Control Trajectory Matrix [-] *)
    aLambda_Costate                         : ARRAY[0..8, 1..8] OF REAL; (* Backward Adjoint Multiplier Costate Matrix [-] *)
    aGrad_U                                 : ARRAY[0..7, 1..4] OF REAL; (* Analytical Cost Gradient Trajectory Matrix [-] *)
    rMPC_AlphaLearningRate                  : REAL := 0.0075;   (* Projected Gradient Descent Learning Step Rate [-] *)
    rMaxDeltaU_TiltBal_Pct                  : REAL := 4.50;     (* Slew Limit per Scan on Tilt Balancing Valve [%/5ms] *)
    rMaxDeltaU_MainLogic_Pct                : REAL := 6.00;     (* Slew Limit per Scan on Main Logic Valve [%/5ms] *)
    rMaxDeltaU_Decompress_Pct               : REAL := 15.00;    (* Slew Limit per Scan on Fast Decompress Valve [%/5ms] *)
    rMaxDeltaU_PullBack_Pct                 : REAL := 5.00;     (* Slew Limit per Scan on Pull-Back Servo Valve [%/5ms] *)

    (* --- PRESS GEOMETRIC & CYBER-PHYSICAL CONSTANTS --- *)
    rPress_Column_Pitch_X_mm                : REAL := 3500.0;   (* Column Centerline Spacing along X Transverse Axis [mm] *)
    rPress_Column_Pitch_Y_mm                : REAL := 2500.0;   (* Column Centerline Spacing along Y Longitudinal Axis [mm] *)
    rRam_Total_Mass_ton                     : REAL := 450.0;    (* Total Moving Ram, Tooling, and Die Block Mass [ton] *)
    rMain_Cylinder_Piston_Area_m2           : REAL := 2.851;    (* Combined Working Area of 3 Main Pressing Rams [m2] *)
    rTiltBal_Cylinder_Area_m2               : REAL := 0.1134;   (* Working Area of Single Corner Balancing Cylinder [m2] *)
    rPullBack_Cylinder_Area_m2              : REAL := 0.2268;   (* Combined Working Area of Pull-Back Return Rams [m2] *)
    rHydraulic_Oil_Bulk_Modulus_bar         : REAL := 16000.0;  (* Isothermal Hydraulic Fluid Bulk Modulus (E_oil) [bar] *)
    rTotal_Trapped_Oil_Volume_m3            : REAL := 4.850;    (* Total Trapped Volume of Pressurized Oil under Ram [m3] *)

    (* --- HOT METAL CONSTITUTIVE PLASTIC FLOW STRESS PARAMETERS --- *)
    rMat_Const_A0_MPa                       : REAL := 320.0;    (* Hensel-Spittel Baseline Material Flow Stress Constant [MPa] *)
    rMat_Const_m1_Temp_Sensitivity          : REAL := 0.0032;   (* Temperature Softening Exponent (1/deg C) [-] *)
    rMat_Const_m2_Strain_Hardening          : REAL := 0.185;    (* Strain Hardening Exponent (n) [-] *)
    rMat_Const_m3_Strain_Rate_Sensitivity   : REAL := 0.142;    (* Strain Rate Sensitivity Exponent (m) [-] *)
    rMat_Const_m4_Strain_Softening          : REAL := 0.0045;   (* Dynamic Recrystallization Softening Factor [-] *)
    rCurrent_True_Plastic_Strain            : REAL := 0.0;      (* Cumulative True Plastic Strain in Active Pass [-] *)
    rCurrent_True_Strain_Rate_1_s           : REAL := 0.0;      (* Instantaneous True Compressive Strain Rate [1/s] *)
    rDie_Contact_Area_m2                    : REAL := 0.720;    (* Instantaneous Billet-Die Working Contact Footprint [m2] *)
    rFriction_Hill_Factor                   : REAL := 1.25;     (* Tresca/Coulomb Interface Friction Sticking Factor [-] *)

    (* --- PACKML FSM INTERNAL REGISTERS & DWELL TIMERS --- *)
    nFSM_State                              : DINT := 10;       (* Internal PackML Active State Register [-] *)
    nFSM_PreviousState                      : DINT := 0;        (* Internal PackML Previous State Register [-] *)
    nFSM_DwellTimer_ms                      : DINT := 0;        (* Elapsed Time Spent within Current PackML State [ms] *)
    bFSM_TransitionPermitted                : BOOL := FALSE;    (* Interlock Flag Permitting Next PackML State Leap [-] *)
    nDecompression_Timer_ms                 : DINT := 0;        (* High-Speed Microsecond Resolution Decompression Stopwatch [ms] *)
    bDecompression_Complete                 : BOOL := FALSE;    (* Hydraulic Chamber Residual Pressure < 5 bar Flag [-] *)
    bIngot_Contact_Detected                 : BOOL := FALSE;    (* Upper Die Has Made Mechanical Touch with Hot Ingot [-] *)
    rIngot_Contact_Position_mm              : REAL := 0.0;      (* Ram LVDT Elevation upon Initial Metal Touch [mm] *)

    (* --- ANSI/ISA-18.2 ALARM TRIP POINTS & DEADBANDS --- *)
    rTrip_Tilt_HH_mm                        : REAL := 0.50;     (* High-High Critical Ram Tilt Abort Trip [mm] *)
    rTrip_Tilt_H_mm                         : REAL := 0.20;     (* High Advisory Ram Tilt Balancing Trip [mm] *)
    rDeadband_Tilt_mm                       : REAL := 0.04;     (* Deadband Hysteresis for Tilt Alarms [mm] *)
    rTrip_Press_HH_bar                      : REAL := 350.0;    (* High-High Main Cylinder Pressure Trip [bar] *)
    rTrip_Press_H_bar                       : REAL := 320.0;    (* High Main Cylinder Pressure Warning [bar] *)
    rDeadband_Press_bar                     : REAL := 8.0;      (* Deadband Hysteresis for Pressure Alarms [bar] *)
    rTrip_Accum_LL_bar                      : REAL := 240.0;    (* Low-Low Accumulator Severe Pressure Deficit [bar] *)
    rTrip_Accum_L_bar                       : REAL := 280.0;    (* Low Accumulator Re-Charge Warning [bar] *)
    rTrip_Oil_Temp_HH_degC                  : REAL := 65.0;     (* High-High Hydraulic Fluid Temperature Trip [deg C] *)
    rTrip_Oil_Temp_H_degC                   : REAL := 55.0;     (* High Hydraulic Fluid Temperature Warning [deg C] *)
    rTrip_Moment_HH_kNm                     : REAL := 12500.0;  (* High-High Overturning Moment Abort Limit [kN*m] *)
    rTrip_Moment_H_kNm                      : REAL := 8500.0;   (* High Overturning Moment Advisory Limit [kN*m] *)

    (* --- STATISTICAL SPC ONLINE BUFFER ARRAYS --- *)
    aThickness_Sample_Buffer                : ARRAY[1..32] OF REAL; (* Rolling 32-Sample Buffer for Thickness Cpk [mm] *)
    aTilt_Sample_Buffer                     : ARRAY[1..32] OF REAL; (* Rolling 32-Sample Buffer for Tilt Parallelism Cpk [mm] *)
    nSPC_Sample_Pointer                     : DINT := 1;        (* Rolling FIFO Sample Buffer Index Pointer [-] *)
    nSPC_Total_Sample_Count                 : DINT := 0;        (* Total Acquired Valid Statistical Samples [-] *)
    rSPC_Thickness_Sum                      : REAL := 0.0;      (* Rolling Sum of Sample Thicknesses [mm] *)
    rSPC_Thickness_SumSq                    : REAL := 0.0;      (* Rolling Sum of Squared Sample Thicknesses [mm2] *)
    rSPC_Tilt_Sum                           : REAL := 0.0;      (* Rolling Sum of Sample Tilts [mm] *)
    rSPC_Tilt_SumSq                         : REAL := 0.0;      (* Rolling Sum of Squared Sample Tilts [mm2] *)

    (* --- ARITHMETIC TEMPORARY SCRATCHPAD VARIABLES --- *)
    rTemp1                                  : REAL := 0.0;      (* General purpose real scratch variable 1 [-] *)
    rTemp2                                  : REAL := 0.0;      (* General purpose real scratch variable 2 [-] *)
    rTemp3                                  : REAL := 0.0;      (* General purpose real scratch variable 3 [-] *)
    rTemp4                                  : REAL := 0.0;      (* General purpose real scratch variable 4 [-] *)
    rTemp5                                  : REAL := 0.0;      (* General purpose real scratch variable 5 [-] *)
    rTemp6                                  : REAL := 0.0;      (* General purpose real scratch variable 6 [-] *)
    rTemp7                                  : REAL := 0.0;      (* General purpose real scratch variable 7 [-] *)
    rTemp8                                  : REAL := 0.0;      (* General purpose real scratch variable 8 [-] *)
    nLoopIdx1                               : DINT := 0;        (* Scratchpad Loop Index 1 [-] *)
    nLoopIdx2                               : DINT := 0;        (* Scratchpad Loop Index 2 [-] *)
END_VAR

(* ==================================================================================================================== *)
(* COLD-START FIRST-SCAN RE-INITIALIZATION & CYBER-PHYSICAL MATRIX PARAMETER ALLOCATION                                 *)
(* ==================================================================================================================== *)
IF (NOT bCold_Start_Done) OR bCold_Start_Reset THEN
    (* --- RESET INTERNAL MASTER SYSTEM FLAGS & WATCHDOGS --- *)
    bCold_Start_Done := TRUE;
    nFSM_State := 10; (* State 10: CLEARED_HOMED *)
    nFSM_PreviousState := 0;
    nFSM_DwellTimer_ms := 0;
    bFSM_TransitionPermitted := FALSE;
    nDecompression_Timer_ms := 0;
    bDecompression_Complete := FALSE;
    bIngot_Contact_Detected := FALSE;
    rIngot_Contact_Position_mm := 0.0;
    nForging_Cycle_Stroke_Counter := 0;
    bSIF_WedgeLocks_Emergency_Engaged := FALSE;
    bSIF_Safety_Dump_Valves_Failsafe_Open := FALSE;
    bSIF_Safety_Trip_Latched := FALSE;

    (* --- 100MS CLOCK DIVIDER INITIALIZATION --- *)
    nCycle_Clock_Divider_100ms := 0;
    bClock_Pulse_100ms := FALSE;

    (* --- MPC LEARNING RATE & HIGH-SPEED SLEW RATE LIMITS --- *)
    rMPC_AlphaLearningRate := 0.0075;
    rMaxDeltaU_TiltBal_Pct := 4.50;
    rMaxDeltaU_MainLogic_Pct := 6.00;
    rMaxDeltaU_Decompress_Pct := 15.00;
    rMaxDeltaU_PullBack_Pct := 5.00;

    (* --- PRESS GEOMETRIC DIMENSIONS & CYLINDER CROSS-SECTIONS --- *)
    rPress_Column_Pitch_X_mm := 3500.0; (* Transverse Pitch between Columns [mm] *)
    rPress_Column_Pitch_Y_mm := 2500.0; (* Longitudinal Pitch between Columns [mm] *)
    rRam_Total_Mass_ton := 450.0;       (* Moving Ram + Die Assembly [ton] *)
    rMain_Cylinder_Piston_Area_m2 := 2.851; (* 3x Plungers combined area [m2] *)
    rTiltBal_Cylinder_Area_m2 := 0.1134;    (* 4x Corner Balancing Plungers [m2] *)
    rPullBack_Cylinder_Area_m2 := 0.2268;   (* 2x Pull-Back Return Rams [m2] *)
    rHydraulic_Oil_Bulk_Modulus_bar := 16000.0; (* ISO VG 46 Oil Bulk Modulus [bar] *)
    rTotal_Trapped_Oil_Volume_m3 := 4.850;      (* Nominal Oil Volume under Pressure [m3] *)

    (* --- STEEL ALLOY GRADE CONSTITUTIVE FLOW STRESS PARAMETER SELECTION --- *)
    CASE nSteel_Grade_Selection OF
        1: (* Heavy Nuclear Rotor Shaft: 26NiCrMoV14-5 / ASTM A470 Class 7 *)
            rMat_Const_A0_MPa := 345.0;
            rMat_Const_m1_Temp_Sensitivity := 0.00315;
            rMat_Const_m2_Strain_Hardening := 0.178;
            rMat_Const_m3_Strain_Rate_Sensitivity := 0.145;
            rMat_Const_m4_Strain_Softening := 0.0042;
            rFriction_Hill_Factor := 1.28;
        2: (* High-Strength Turbine Rotor: 30CrNiMo8 / DIN 1.6580 *)
            rMat_Const_A0_MPa := 380.0;
            rMat_Const_m1_Temp_Sensitivity := 0.00330;
            rMat_Const_m2_Strain_Hardening := 0.192;
            rMat_Const_m3_Strain_Rate_Sensitivity := 0.152;
            rMat_Const_m4_Strain_Softening := 0.0048;
            rFriction_Hill_Factor := 1.32;
        3: (* Aerospace Superalloy Turbine Disk: Inconel 718 (UNS N07718) *)
            rMat_Const_A0_MPa := 520.0;
            rMat_Const_m1_Temp_Sensitivity := 0.00285;
            rMat_Const_m2_Strain_Hardening := 0.225;
            rMat_Const_m3_Strain_Rate_Sensitivity := 0.168;
            rMat_Const_m4_Strain_Softening := 0.0035;
            rFriction_Hill_Factor := 1.45;
    ELSE
        (* Standard Nuclear Pressure Vessel Steel: 20MnMoNi5-5 / ASTM A508 Class 3 *)
        rMat_Const_A0_MPa := 310.0;
        rMat_Const_m1_Temp_Sensitivity := 0.00310;
        rMat_Const_m2_Strain_Hardening := 0.170;
        rMat_Const_m3_Strain_Rate_Sensitivity := 0.138;
        rMat_Const_m4_Strain_Softening := 0.0040;
        rFriction_Hill_Factor := 1.24;
    END_CASE;

    (* --- DISCRETE STATE-SPACE MATRIX mA_Matrix (8x8) POPULATION (Ts = 5.0 ms) --- *)
    (* State Vector: [1]=Z_ram [mm], [2]=V_ram [mm/s], [3]=Tilt_X [mm], [4]=Tilt_Y [mm], *)
    (*               [5]=P_main [bar], [6]=DeltaP_bal [bar], [7]=FlowStress [MPa], [8]=P_accum [bar] *)
    mA_Matrix[1, 1] := 1.0000;
    mA_Matrix[1, 2] := 0.0050;
    mA_Matrix[1, 3] := 0.0000;
    mA_Matrix[1, 4] := 0.0000;
    mA_Matrix[1, 5] := 0.0000;
    mA_Matrix[1, 6] := 0.0000;
    mA_Matrix[1, 7] := 0.0000;
    mA_Matrix[1, 8] := 0.0000;
    mA_Matrix[2, 1] := 0.0000;
    mA_Matrix[2, 2] := 0.9820;
    mA_Matrix[2, 3] := -0.0150;
    mA_Matrix[2, 4] := -0.0120;
    mA_Matrix[2, 5] := 0.0450;
    mA_Matrix[2, 6] := 0.0120;
    mA_Matrix[2, 7] := -0.0380;
    mA_Matrix[2, 8] := 0.0080;
    mA_Matrix[3, 1] := 0.0000;
    mA_Matrix[3, 2] := 0.0008;
    mA_Matrix[3, 3] := 0.9650;
    mA_Matrix[3, 4] := 0.0025;
    mA_Matrix[3, 5] := 0.0085;
    mA_Matrix[3, 6] := -0.0350;
    mA_Matrix[3, 7] := 0.0120;
    mA_Matrix[3, 8] := 0.0000;
    mA_Matrix[4, 1] := 0.0000;
    mA_Matrix[4, 2] := 0.0006;
    mA_Matrix[4, 3] := 0.0025;
    mA_Matrix[4, 4] := 0.9680;
    mA_Matrix[4, 5] := 0.0065;
    mA_Matrix[4, 6] := -0.0280;
    mA_Matrix[4, 7] := 0.0095;
    mA_Matrix[4, 8] := 0.0000;
    mA_Matrix[5, 1] := 0.0000;
    mA_Matrix[5, 2] := -0.0850;
    mA_Matrix[5, 3] := 0.0040;
    mA_Matrix[5, 4] := 0.0030;
    mA_Matrix[5, 5] := 0.9420;
    mA_Matrix[5, 6] := 0.0000;
    mA_Matrix[5, 7] := 0.0250;
    mA_Matrix[5, 8] := 0.0480;
    mA_Matrix[6, 1] := 0.0000;
    mA_Matrix[6, 2] := 0.0000;
    mA_Matrix[6, 3] := 0.1250;
    mA_Matrix[6, 4] := 0.0950;
    mA_Matrix[6, 5] := 0.0000;
    mA_Matrix[6, 6] := 0.9250;
    mA_Matrix[6, 7] := 0.0000;
    mA_Matrix[6, 8] := 0.0150;
    mA_Matrix[7, 1] := 0.0000;
    mA_Matrix[7, 2] := 0.0420;
    mA_Matrix[7, 3] := 0.0000;
    mA_Matrix[7, 4] := 0.0000;
    mA_Matrix[7, 5] := 0.0000;
    mA_Matrix[7, 6] := 0.0000;
    mA_Matrix[7, 7] := 0.9880;
    mA_Matrix[7, 8] := 0.0000;
    mA_Matrix[8, 1] := 0.0000;
    mA_Matrix[8, 2] := 0.0000;
    mA_Matrix[8, 3] := 0.0000;
    mA_Matrix[8, 4] := 0.0000;
    mA_Matrix[8, 5] := -0.0320;
    mA_Matrix[8, 6] := -0.0120;
    mA_Matrix[8, 7] := 0.0000;
    mA_Matrix[8, 8] := 0.9950;

    (* --- DISCRETE INPUT COUPLING MATRIX mB_Matrix (8x4) POPULATION --- *)
    (* Control Vector: [1]=MainValve [%], [2]=TiltBalValve [%], [3]=DecompValve [%], [4]=PullBackValve [%] *)
    mB_Matrix[1, 1] := 0.0000;
    mB_Matrix[1, 2] := 0.0000;
    mB_Matrix[1, 3] := 0.0000;
    mB_Matrix[1, 4] := 0.0000;
    mB_Matrix[2, 1] := 0.0520;
    mB_Matrix[2, 2] := 0.0140;
    mB_Matrix[2, 3] := -0.0850;
    mB_Matrix[2, 4] := -0.0620;
    mB_Matrix[3, 1] := 0.0015;
    mB_Matrix[3, 2] := -0.0480;
    mB_Matrix[3, 3] := 0.0000;
    mB_Matrix[3, 4] := 0.0000;
    mB_Matrix[4, 1] := 0.0012;
    mB_Matrix[4, 2] := -0.0390;
    mB_Matrix[4, 3] := 0.0000;
    mB_Matrix[4, 4] := 0.0000;
    mB_Matrix[5, 1] := 0.1850;
    mB_Matrix[5, 2] := 0.0000;
    mB_Matrix[5, 3] := -0.2450;
    mB_Matrix[5, 4] := 0.0000;
    mB_Matrix[6, 1] := 0.0000;
    mB_Matrix[6, 2] := 0.2250;
    mB_Matrix[6, 3] := 0.0000;
    mB_Matrix[6, 4] := 0.0000;
    mB_Matrix[7, 1] := 0.0180;
    mB_Matrix[7, 2] := 0.0000;
    mB_Matrix[7, 3] := 0.0000;
    mB_Matrix[7, 4] := 0.0000;
    mB_Matrix[8, 1] := -0.0950;
    mB_Matrix[8, 2] := -0.0450;
    mB_Matrix[8, 3] := 0.0000;
    mB_Matrix[8, 4] := 0.0000;

    (* --- DISCRETE OUTPUT MEASUREMENT MATRIX mC_Matrix (4x8) POPULATION --- *)
    (* Measured Outputs: [1]=Z_ram [mm], [2]=Tilt_Magnitude [mm], [3]=P_main [bar], [4]=Press_Force [MN] *)
    mC_Matrix[1, 1] := 1.0000;
    mC_Matrix[1, 2] := 0.0000;
    mC_Matrix[1, 3] := 0.0000;
    mC_Matrix[1, 4] := 0.0000;
    mC_Matrix[1, 5] := 0.0000;
    mC_Matrix[1, 6] := 0.0000;
    mC_Matrix[1, 7] := 0.0000;
    mC_Matrix[1, 8] := 0.0000;
    mC_Matrix[2, 1] := 0.0000;
    mC_Matrix[2, 2] := 0.0000;
    mC_Matrix[2, 3] := 0.7071;
    mC_Matrix[2, 4] := 0.7071;
    mC_Matrix[2, 5] := 0.0000;
    mC_Matrix[2, 6] := 0.0000;
    mC_Matrix[2, 7] := 0.0000;
    mC_Matrix[2, 8] := 0.0000;
    mC_Matrix[3, 1] := 0.0000;
    mC_Matrix[3, 2] := 0.0000;
    mC_Matrix[3, 3] := 0.0000;
    mC_Matrix[3, 4] := 0.0000;
    mC_Matrix[3, 5] := 1.0000;
    mC_Matrix[3, 6] := 0.0000;
    mC_Matrix[3, 7] := 0.0000;
    mC_Matrix[3, 8] := 0.0000;
    mC_Matrix[4, 1] := 0.0000;
    mC_Matrix[4, 2] := 0.0000;
    mC_Matrix[4, 3] := 0.0000;
    mC_Matrix[4, 4] := 0.0000;
    mC_Matrix[4, 5] := 0.2851;
    mC_Matrix[4, 6] := 0.0113;
    mC_Matrix[4, 7] := 0.0000;
    mC_Matrix[4, 8] := 0.0000;

    (* --- DISCRETE DIRECT FEEDTHROUGH MATRIX mD_Matrix (4x4) POPULATION --- *)
    mD_Matrix[1, 1] := 0.0000;
    mD_Matrix[1, 2] := 0.0000;
    mD_Matrix[1, 3] := 0.0000;
    mD_Matrix[1, 4] := 0.0000;
    mD_Matrix[2, 1] := 0.0000;
    mD_Matrix[2, 2] := 0.0000;
    mD_Matrix[2, 3] := 0.0000;
    mD_Matrix[2, 4] := 0.0000;
    mD_Matrix[3, 1] := 0.0000;
    mD_Matrix[3, 2] := 0.0000;
    mD_Matrix[3, 3] := 0.0000;
    mD_Matrix[3, 4] := 0.0000;
    mD_Matrix[4, 1] := 0.0000;
    mD_Matrix[4, 2] := 0.0000;
    mD_Matrix[4, 3] := 0.0000;
    mD_Matrix[4, 4] := 0.0000;

    (* --- MPC QUADRATIC STATE PENALTY MATRIX mQ_StateWeight (8x8) POPULATION --- *)
    mQ_StateWeight[1, 1] := 120.00; (* Diagonal penalty state x[1] *)
    mQ_StateWeight[1, 2] := 0.00;
    mQ_StateWeight[1, 3] := 0.00;
    mQ_StateWeight[1, 4] := 0.00;
    mQ_StateWeight[1, 5] := 0.00;
    mQ_StateWeight[1, 6] := 0.00;
    mQ_StateWeight[1, 7] := 0.00;
    mQ_StateWeight[1, 8] := 0.00;
    mQ_StateWeight[2, 1] := 0.00;
    mQ_StateWeight[2, 2] := 45.00; (* Diagonal penalty state x[2] *)
    mQ_StateWeight[2, 3] := 0.00;
    mQ_StateWeight[2, 4] := 0.00;
    mQ_StateWeight[2, 5] := 0.00;
    mQ_StateWeight[2, 6] := 0.00;
    mQ_StateWeight[2, 7] := 0.00;
    mQ_StateWeight[2, 8] := 0.00;
    mQ_StateWeight[3, 1] := 0.00;
    mQ_StateWeight[3, 2] := 0.00;
    mQ_StateWeight[3, 3] := 850.00; (* Diagonal penalty state x[3] *)
    mQ_StateWeight[3, 4] := 0.00;
    mQ_StateWeight[3, 5] := 0.00;
    mQ_StateWeight[3, 6] := 0.00;
    mQ_StateWeight[3, 7] := 0.00;
    mQ_StateWeight[3, 8] := 0.00;
    mQ_StateWeight[4, 1] := 0.00;
    mQ_StateWeight[4, 2] := 0.00;
    mQ_StateWeight[4, 3] := 0.00;
    mQ_StateWeight[4, 4] := 850.00; (* Diagonal penalty state x[4] *)
    mQ_StateWeight[4, 5] := 0.00;
    mQ_StateWeight[4, 6] := 0.00;
    mQ_StateWeight[4, 7] := 0.00;
    mQ_StateWeight[4, 8] := 0.00;
    mQ_StateWeight[5, 1] := 0.00;
    mQ_StateWeight[5, 2] := 0.00;
    mQ_StateWeight[5, 3] := 0.00;
    mQ_StateWeight[5, 4] := 0.00;
    mQ_StateWeight[5, 5] := 95.00; (* Diagonal penalty state x[5] *)
    mQ_StateWeight[5, 6] := 0.00;
    mQ_StateWeight[5, 7] := 0.00;
    mQ_StateWeight[5, 8] := 0.00;
    mQ_StateWeight[6, 1] := 0.00;
    mQ_StateWeight[6, 2] := 0.00;
    mQ_StateWeight[6, 3] := 0.00;
    mQ_StateWeight[6, 4] := 0.00;
    mQ_StateWeight[6, 5] := 0.00;
    mQ_StateWeight[6, 6] := 65.00; (* Diagonal penalty state x[6] *)
    mQ_StateWeight[6, 7] := 0.00;
    mQ_StateWeight[6, 8] := 0.00;
    mQ_StateWeight[7, 1] := 0.00;
    mQ_StateWeight[7, 2] := 0.00;
    mQ_StateWeight[7, 3] := 0.00;
    mQ_StateWeight[7, 4] := 0.00;
    mQ_StateWeight[7, 5] := 0.00;
    mQ_StateWeight[7, 6] := 0.00;
    mQ_StateWeight[7, 7] := 15.00; (* Diagonal penalty state x[7] *)
    mQ_StateWeight[7, 8] := 0.00;
    mQ_StateWeight[8, 1] := 0.00;
    mQ_StateWeight[8, 2] := 0.00;
    mQ_StateWeight[8, 3] := 0.00;
    mQ_StateWeight[8, 4] := 0.00;
    mQ_StateWeight[8, 5] := 0.00;
    mQ_StateWeight[8, 6] := 0.00;
    mQ_StateWeight[8, 7] := 0.00;
    mQ_StateWeight[8, 8] := 110.00; (* Diagonal penalty state x[8] *)

    (* --- MPC QUADRATIC ACTUATOR EFFORT MATRIX mR_ActuatorWeight (4x4) POPULATION --- *)
    mR_ActuatorWeight[1, 1] := 2.50; (* Actuator effort penalty u[1] *)
    mR_ActuatorWeight[1, 2] := 0.00;
    mR_ActuatorWeight[1, 3] := 0.00;
    mR_ActuatorWeight[1, 4] := 0.00;
    mR_ActuatorWeight[2, 1] := 0.00;
    mR_ActuatorWeight[2, 2] := 4.20; (* Actuator effort penalty u[2] *)
    mR_ActuatorWeight[2, 3] := 0.00;
    mR_ActuatorWeight[2, 4] := 0.00;
    mR_ActuatorWeight[3, 1] := 0.00;
    mR_ActuatorWeight[3, 2] := 0.00;
    mR_ActuatorWeight[3, 3] := 1.80; (* Actuator effort penalty u[3] *)
    mR_ActuatorWeight[3, 4] := 0.00;
    mR_ActuatorWeight[4, 1] := 0.00;
    mR_ActuatorWeight[4, 2] := 0.00;
    mR_ActuatorWeight[4, 3] := 0.00;
    mR_ActuatorWeight[4, 4] := 2.20; (* Actuator effort penalty u[4] *)

    (* --- MPC TERMINAL COSTATE WEIGHT MATRIX mP_TerminalWeight (8x8) POPULATION --- *)
    mP_TerminalWeight[1, 1] := 240.00; (* Terminal cost weight x[1] *)
    mP_TerminalWeight[1, 2] := 0.00;
    mP_TerminalWeight[1, 3] := 0.00;
    mP_TerminalWeight[1, 4] := 0.00;
    mP_TerminalWeight[1, 5] := 0.00;
    mP_TerminalWeight[1, 6] := 0.00;
    mP_TerminalWeight[1, 7] := 0.00;
    mP_TerminalWeight[1, 8] := 0.00;
    mP_TerminalWeight[2, 1] := 0.00;
    mP_TerminalWeight[2, 2] := 90.00; (* Terminal cost weight x[2] *)
    mP_TerminalWeight[2, 3] := 0.00;
    mP_TerminalWeight[2, 4] := 0.00;
    mP_TerminalWeight[2, 5] := 0.00;
    mP_TerminalWeight[2, 6] := 0.00;
    mP_TerminalWeight[2, 7] := 0.00;
    mP_TerminalWeight[2, 8] := 0.00;
    mP_TerminalWeight[3, 1] := 0.00;
    mP_TerminalWeight[3, 2] := 0.00;
    mP_TerminalWeight[3, 3] := 1850.00; (* Terminal cost weight x[3] *)
    mP_TerminalWeight[3, 4] := 0.00;
    mP_TerminalWeight[3, 5] := 0.00;
    mP_TerminalWeight[3, 6] := 0.00;
    mP_TerminalWeight[3, 7] := 0.00;
    mP_TerminalWeight[3, 8] := 0.00;
    mP_TerminalWeight[4, 1] := 0.00;
    mP_TerminalWeight[4, 2] := 0.00;
    mP_TerminalWeight[4, 3] := 0.00;
    mP_TerminalWeight[4, 4] := 1850.00; (* Terminal cost weight x[4] *)
    mP_TerminalWeight[4, 5] := 0.00;
    mP_TerminalWeight[4, 6] := 0.00;
    mP_TerminalWeight[4, 7] := 0.00;
    mP_TerminalWeight[4, 8] := 0.00;
    mP_TerminalWeight[5, 1] := 0.00;
    mP_TerminalWeight[5, 2] := 0.00;
    mP_TerminalWeight[5, 3] := 0.00;
    mP_TerminalWeight[5, 4] := 0.00;
    mP_TerminalWeight[5, 5] := 195.00; (* Terminal cost weight x[5] *)
    mP_TerminalWeight[5, 6] := 0.00;
    mP_TerminalWeight[5, 7] := 0.00;
    mP_TerminalWeight[5, 8] := 0.00;
    mP_TerminalWeight[6, 1] := 0.00;
    mP_TerminalWeight[6, 2] := 0.00;
    mP_TerminalWeight[6, 3] := 0.00;
    mP_TerminalWeight[6, 4] := 0.00;
    mP_TerminalWeight[6, 5] := 0.00;
    mP_TerminalWeight[6, 6] := 130.00; (* Terminal cost weight x[6] *)
    mP_TerminalWeight[6, 7] := 0.00;
    mP_TerminalWeight[6, 8] := 0.00;
    mP_TerminalWeight[7, 1] := 0.00;
    mP_TerminalWeight[7, 2] := 0.00;
    mP_TerminalWeight[7, 3] := 0.00;
    mP_TerminalWeight[7, 4] := 0.00;
    mP_TerminalWeight[7, 5] := 0.00;
    mP_TerminalWeight[7, 6] := 0.00;
    mP_TerminalWeight[7, 7] := 30.00; (* Terminal cost weight x[7] *)
    mP_TerminalWeight[7, 8] := 0.00;
    mP_TerminalWeight[8, 1] := 0.00;
    mP_TerminalWeight[8, 2] := 0.00;
    mP_TerminalWeight[8, 3] := 0.00;
    mP_TerminalWeight[8, 4] := 0.00;
    mP_TerminalWeight[8, 5] := 0.00;
    mP_TerminalWeight[8, 6] := 0.00;
    mP_TerminalWeight[8, 7] := 0.00;
    mP_TerminalWeight[8, 8] := 220.00; (* Terminal cost weight x[8] *)

    (* --- STATE VECTOR AND REFERENCE SETPOINTS INITIALIZATION --- *)
    aX_Current[1] := 1200.00;
    aX_Predicted[1] := 1200.00;
    aX_Reference[1] := 650.00;
    aX_Current[2] := 0.00;
    aX_Predicted[2] := 0.00;
    aX_Reference[2] := 0.00;
    aX_Current[3] := 0.00;
    aX_Predicted[3] := 0.00;
    aX_Reference[3] := 0.00;
    aX_Current[4] := 0.00;
    aX_Predicted[4] := 0.00;
    aX_Reference[4] := 0.00;
    aX_Current[5] := 180.00;
    aX_Predicted[5] := 180.00;
    aX_Reference[5] := 180.00;
    aX_Current[6] := 0.00;
    aX_Predicted[6] := 0.00;
    aX_Reference[6] := 0.00;
    aX_Current[7] := 150.00;
    aX_Predicted[7] := 150.00;
    aX_Reference[7] := 150.00;
    aX_Current[8] := 315.00;
    aX_Predicted[8] := 315.00;
    aX_Reference[8] := 315.00;

    aU_Current[1] := 0.0;
    aU_Reference[1] := 0.0;
    aY_Estimated[1] := 0.0;
    aU_Current[2] := 0.0;
    aU_Reference[2] := 0.0;
    aY_Estimated[2] := 0.0;
    aU_Current[3] := 0.0;
    aU_Reference[3] := 0.0;
    aY_Estimated[3] := 0.0;
    aU_Current[4] := 0.0;
    aU_Reference[4] := 0.0;
    aY_Estimated[4] := 0.0;

    (* --- SPC SAMPLE BUFFER ZERO-TARE INITIALIZATION --- *)
    FOR nLoopIdx1 := 1 TO 32 DO
        aThickness_Sample_Buffer[nLoopIdx1] := 650.0;
        aTilt_Sample_Buffer[nLoopIdx1] := 0.05;
    END_FOR;
    nSPC_Sample_Pointer := 1;
    nSPC_Total_Sample_Count := 32;
    rSPC_Thickness_Sum := 650.0 * 32.0;
    rSPC_Thickness_SumSq := (650.0 * 650.0) * 32.0;
    rSPC_Tilt_Sum := 0.05 * 32.0;
    rSPC_Tilt_SumSq := (0.05 * 0.05) * 32.0;
    rSPC_Forged_Thickness_Mean_mm := 650.0;
    rSPC_Forged_Thickness_StdDev_mm := 0.25;
    rSPC_Forged_Thickness_Cpk := 1.67;
    rSPC_Ram_Parallelism_Cpk := 1.72;

END_IF; (* END COLD START FIRST-SCAN INITIALIZATION *)

(* ==================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)
(* ==================================================================================================================== *)
(* In compliance with IEC 61508 SIL 3 / IEC 62061 architectures, all critical metrology sensors utilize                *)
(* Two-Out-Of-Three (2oo3) majority hardware voting, real-time cross-channel discrepancy timers (40 ms debounce),       *)
(* and deterministic bumpless degradation into 1oo2 or fail-safe latching upon sensor drift or channel failure.        *)

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.FL: FRONT-LEFT CORNER RAM DISPLACEMENT LVDT [mm] *)
(* Maximum Permissible Pairwise Sensor Deviation Tolerance: 0.25 [mm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rLVDT_Ram_FL_ChA - rLVDT_Ram_FL_ChB); (* Pairwise Delta AB *)
rTemp2 := ABS(rLVDT_Ram_FL_ChB - rLVDT_Ram_FL_ChC); (* Pairwise Delta BC *)
rTemp3 := ABS(rLVDT_Ram_FL_ChC - rLVDT_Ram_FL_ChA); (* Pairwise Delta CA *)

(* Discrepancy Qualification Integrator (40 ms debounce window) *)
IF (rTemp1 > 0.25) OR (rTemp2 > 0.25) OR (rTemp3 > 0.25) THEN
    IF nDiscrep_Timer_LVDT_FL_ms < 40 THEN
        nDiscrep_Timer_LVDT_FL_ms := nDiscrep_Timer_LVDT_FL_ms + 5;
    END_IF;
ELSE
    IF nDiscrep_Timer_LVDT_FL_ms > 0 THEN
        nDiscrep_Timer_LVDT_FL_ms := nDiscrep_Timer_LVDT_FL_ms - 5;
    END_IF;
END_IF;

(* Channel Fault Identification incorporating physical transceiver health and persistent discrepancy *)
rTemp4 := 0.0; (* ChA Fault Flag *)
rTemp5 := 0.0; (* ChB Fault Flag *)
rTemp6 := 0.0; (* ChC Fault Flag *)
IF (NOT bLVDT_Ram_FL_ChA_Valid) OR ((nDiscrep_Timer_LVDT_FL_ms >= 40) AND (rTemp1 > 0.25) AND (rTemp3 > 0.25)) THEN
    rTemp4 := 1.0; (* Channel A Fault Identified *)
END_IF;
IF (NOT bLVDT_Ram_FL_ChB_Valid) OR ((nDiscrep_Timer_LVDT_FL_ms >= 40) AND (rTemp1 > 0.25) AND (rTemp2 > 0.25)) THEN
    rTemp5 := 1.0; (* Channel B Fault Identified *)
END_IF;
IF (NOT bLVDT_Ram_FL_ChC_Valid) OR ((nDiscrep_Timer_LVDT_FL_ms >= 40) AND (rTemp2 > 0.25) AND (rTemp3 > 0.25)) THEN
    rTemp6 := 1.0; (* Channel C Fault Identified *)
END_IF;

(* 2oo3 Median Voting & Bumpless Degradation Decision Engine *)
IF (rTemp4 = 0.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    (* Nominal 2oo3 Mode: All three channels healthy -> Select Strict Median *)
    bDegraded_1oo2_LVDT_FL := FALSE;
    IF ((rLVDT_Ram_FL_ChA >= rLVDT_Ram_FL_ChB) AND (rLVDT_Ram_FL_ChA <= rLVDT_Ram_FL_ChC)) OR ((rLVDT_Ram_FL_ChA >= rLVDT_Ram_FL_ChC) AND (rLVDT_Ram_FL_ChA <= rLVDT_Ram_FL_ChB)) THEN
        rVoted_Ram_Pos_FL_mm := rLVDT_Ram_FL_ChA;
    ELSIF ((rLVDT_Ram_FL_ChB >= rLVDT_Ram_FL_ChA) AND (rLVDT_Ram_FL_ChB <= rLVDT_Ram_FL_ChC)) OR ((rLVDT_Ram_FL_ChB >= rLVDT_Ram_FL_ChC) AND (rLVDT_Ram_FL_ChB <= rLVDT_Ram_FL_ChA)) THEN
        rVoted_Ram_Pos_FL_mm := rLVDT_Ram_FL_ChB;
    ELSE
        rVoted_Ram_Pos_FL_mm := rLVDT_Ram_FL_ChC;
    END_IF;
ELSIF (rTemp4 = 1.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    (* Channel A Failed: Degrade to 1oo2 Mean of Channels B and C *)
    bDegraded_1oo2_LVDT_FL := TRUE;
    rVoted_Ram_Pos_FL_mm := (rLVDT_Ram_FL_ChB + rLVDT_Ram_FL_ChC) * 0.5;
ELSIF (rTemp5 = 1.0) AND (rTemp4 = 0.0) AND (rTemp6 = 0.0) THEN
    (* Channel B Failed: Degrade to 1oo2 Mean of Channels A and C *)
    bDegraded_1oo2_LVDT_FL := TRUE;
    rVoted_Ram_Pos_FL_mm := (rLVDT_Ram_FL_ChA + rLVDT_Ram_FL_ChC) * 0.5;
ELSIF (rTemp6 = 1.0) AND (rTemp4 = 0.0) AND (rTemp5 = 0.0) THEN
    (* Channel C Failed: Degrade to 1oo2 Mean of Channels A and B *)
    bDegraded_1oo2_LVDT_FL := TRUE;
    rVoted_Ram_Pos_FL_mm := (rLVDT_Ram_FL_ChA + rLVDT_Ram_FL_ChB) * 0.5;
ELSE
    (* Multiple Sensor Failure: Severe Metrology Defect -> Latch Critical SIS Trip *)
    bDegraded_1oo2_LVDT_FL := TRUE;
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.FR: FRONT-RIGHT CORNER RAM DISPLACEMENT LVDT [mm] *)
(* Maximum Permissible Pairwise Sensor Deviation Tolerance: 0.25 [mm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rLVDT_Ram_FR_ChA - rLVDT_Ram_FR_ChB); (* Pairwise Delta AB *)
rTemp2 := ABS(rLVDT_Ram_FR_ChB - rLVDT_Ram_FR_ChC); (* Pairwise Delta BC *)
rTemp3 := ABS(rLVDT_Ram_FR_ChC - rLVDT_Ram_FR_ChA); (* Pairwise Delta CA *)

(* Discrepancy Qualification Integrator (40 ms debounce window) *)
IF (rTemp1 > 0.25) OR (rTemp2 > 0.25) OR (rTemp3 > 0.25) THEN
    IF nDiscrep_Timer_LVDT_FR_ms < 40 THEN
        nDiscrep_Timer_LVDT_FR_ms := nDiscrep_Timer_LVDT_FR_ms + 5;
    END_IF;
ELSE
    IF nDiscrep_Timer_LVDT_FR_ms > 0 THEN
        nDiscrep_Timer_LVDT_FR_ms := nDiscrep_Timer_LVDT_FR_ms - 5;
    END_IF;
END_IF;

(* Channel Fault Identification incorporating physical transceiver health and persistent discrepancy *)
rTemp4 := 0.0; (* ChA Fault Flag *)
rTemp5 := 0.0; (* ChB Fault Flag *)
rTemp6 := 0.0; (* ChC Fault Flag *)
IF (NOT bLVDT_Ram_FR_ChA_Valid) OR ((nDiscrep_Timer_LVDT_FR_ms >= 40) AND (rTemp1 > 0.25) AND (rTemp3 > 0.25)) THEN
    rTemp4 := 1.0; (* Channel A Fault Identified *)
END_IF;
IF (NOT bLVDT_Ram_FR_ChB_Valid) OR ((nDiscrep_Timer_LVDT_FR_ms >= 40) AND (rTemp1 > 0.25) AND (rTemp2 > 0.25)) THEN
    rTemp5 := 1.0; (* Channel B Fault Identified *)
END_IF;
IF (NOT bLVDT_Ram_FR_ChC_Valid) OR ((nDiscrep_Timer_LVDT_FR_ms >= 40) AND (rTemp2 > 0.25) AND (rTemp3 > 0.25)) THEN
    rTemp6 := 1.0; (* Channel C Fault Identified *)
END_IF;

(* 2oo3 Median Voting & Bumpless Degradation Decision Engine *)
IF (rTemp4 = 0.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    (* Nominal 2oo3 Mode: All three channels healthy -> Select Strict Median *)
    bDegraded_1oo2_LVDT_FR := FALSE;
    IF ((rLVDT_Ram_FR_ChA >= rLVDT_Ram_FR_ChB) AND (rLVDT_Ram_FR_ChA <= rLVDT_Ram_FR_ChC)) OR ((rLVDT_Ram_FR_ChA >= rLVDT_Ram_FR_ChC) AND (rLVDT_Ram_FR_ChA <= rLVDT_Ram_FR_ChB)) THEN
        rVoted_Ram_Pos_FR_mm := rLVDT_Ram_FR_ChA;
    ELSIF ((rLVDT_Ram_FR_ChB >= rLVDT_Ram_FR_ChA) AND (rLVDT_Ram_FR_ChB <= rLVDT_Ram_FR_ChC)) OR ((rLVDT_Ram_FR_ChB >= rLVDT_Ram_FR_ChC) AND (rLVDT_Ram_FR_ChB <= rLVDT_Ram_FR_ChA)) THEN
        rVoted_Ram_Pos_FR_mm := rLVDT_Ram_FR_ChB;
    ELSE
        rVoted_Ram_Pos_FR_mm := rLVDT_Ram_FR_ChC;
    END_IF;
ELSIF (rTemp4 = 1.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    (* Channel A Failed: Degrade to 1oo2 Mean of Channels B and C *)
    bDegraded_1oo2_LVDT_FR := TRUE;
    rVoted_Ram_Pos_FR_mm := (rLVDT_Ram_FR_ChB + rLVDT_Ram_FR_ChC) * 0.5;
ELSIF (rTemp5 = 1.0) AND (rTemp4 = 0.0) AND (rTemp6 = 0.0) THEN
    (* Channel B Failed: Degrade to 1oo2 Mean of Channels A and C *)
    bDegraded_1oo2_LVDT_FR := TRUE;
    rVoted_Ram_Pos_FR_mm := (rLVDT_Ram_FR_ChA + rLVDT_Ram_FR_ChC) * 0.5;
ELSIF (rTemp6 = 1.0) AND (rTemp4 = 0.0) AND (rTemp5 = 0.0) THEN
    (* Channel C Failed: Degrade to 1oo2 Mean of Channels A and B *)
    bDegraded_1oo2_LVDT_FR := TRUE;
    rVoted_Ram_Pos_FR_mm := (rLVDT_Ram_FR_ChA + rLVDT_Ram_FR_ChB) * 0.5;
ELSE
    (* Multiple Sensor Failure: Severe Metrology Defect -> Latch Critical SIS Trip *)
    bDegraded_1oo2_LVDT_FR := TRUE;
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.RL: REAR-LEFT CORNER RAM DISPLACEMENT LVDT [mm] *)
(* Maximum Permissible Pairwise Sensor Deviation Tolerance: 0.25 [mm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rLVDT_Ram_RL_ChA - rLVDT_Ram_RL_ChB); (* Pairwise Delta AB *)
rTemp2 := ABS(rLVDT_Ram_RL_ChB - rLVDT_Ram_RL_ChC); (* Pairwise Delta BC *)
rTemp3 := ABS(rLVDT_Ram_RL_ChC - rLVDT_Ram_RL_ChA); (* Pairwise Delta CA *)

(* Discrepancy Qualification Integrator (40 ms debounce window) *)
IF (rTemp1 > 0.25) OR (rTemp2 > 0.25) OR (rTemp3 > 0.25) THEN
    IF nDiscrep_Timer_LVDT_RL_ms < 40 THEN
        nDiscrep_Timer_LVDT_RL_ms := nDiscrep_Timer_LVDT_RL_ms + 5;
    END_IF;
ELSE
    IF nDiscrep_Timer_LVDT_RL_ms > 0 THEN
        nDiscrep_Timer_LVDT_RL_ms := nDiscrep_Timer_LVDT_RL_ms - 5;
    END_IF;
END_IF;

(* Channel Fault Identification incorporating physical transceiver health and persistent discrepancy *)
rTemp4 := 0.0; (* ChA Fault Flag *)
rTemp5 := 0.0; (* ChB Fault Flag *)
rTemp6 := 0.0; (* ChC Fault Flag *)
IF (NOT bLVDT_Ram_RL_ChA_Valid) OR ((nDiscrep_Timer_LVDT_RL_ms >= 40) AND (rTemp1 > 0.25) AND (rTemp3 > 0.25)) THEN
    rTemp4 := 1.0; (* Channel A Fault Identified *)
END_IF;
IF (NOT bLVDT_Ram_RL_ChB_Valid) OR ((nDiscrep_Timer_LVDT_RL_ms >= 40) AND (rTemp1 > 0.25) AND (rTemp2 > 0.25)) THEN
    rTemp5 := 1.0; (* Channel B Fault Identified *)
END_IF;
IF (NOT bLVDT_Ram_RL_ChC_Valid) OR ((nDiscrep_Timer_LVDT_RL_ms >= 40) AND (rTemp2 > 0.25) AND (rTemp3 > 0.25)) THEN
    rTemp6 := 1.0; (* Channel C Fault Identified *)
END_IF;

(* 2oo3 Median Voting & Bumpless Degradation Decision Engine *)
IF (rTemp4 = 0.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    (* Nominal 2oo3 Mode: All three channels healthy -> Select Strict Median *)
    bDegraded_1oo2_LVDT_RL := FALSE;
    IF ((rLVDT_Ram_RL_ChA >= rLVDT_Ram_RL_ChB) AND (rLVDT_Ram_RL_ChA <= rLVDT_Ram_RL_ChC)) OR ((rLVDT_Ram_RL_ChA >= rLVDT_Ram_RL_ChC) AND (rLVDT_Ram_RL_ChA <= rLVDT_Ram_RL_ChB)) THEN
        rVoted_Ram_Pos_RL_mm := rLVDT_Ram_RL_ChA;
    ELSIF ((rLVDT_Ram_RL_ChB >= rLVDT_Ram_RL_ChA) AND (rLVDT_Ram_RL_ChB <= rLVDT_Ram_RL_ChC)) OR ((rLVDT_Ram_RL_ChB >= rLVDT_Ram_RL_ChC) AND (rLVDT_Ram_RL_ChB <= rLVDT_Ram_RL_ChA)) THEN
        rVoted_Ram_Pos_RL_mm := rLVDT_Ram_RL_ChB;
    ELSE
        rVoted_Ram_Pos_RL_mm := rLVDT_Ram_RL_ChC;
    END_IF;
ELSIF (rTemp4 = 1.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    (* Channel A Failed: Degrade to 1oo2 Mean of Channels B and C *)
    bDegraded_1oo2_LVDT_RL := TRUE;
    rVoted_Ram_Pos_RL_mm := (rLVDT_Ram_RL_ChB + rLVDT_Ram_RL_ChC) * 0.5;
ELSIF (rTemp5 = 1.0) AND (rTemp4 = 0.0) AND (rTemp6 = 0.0) THEN
    (* Channel B Failed: Degrade to 1oo2 Mean of Channels A and C *)
    bDegraded_1oo2_LVDT_RL := TRUE;
    rVoted_Ram_Pos_RL_mm := (rLVDT_Ram_RL_ChA + rLVDT_Ram_RL_ChC) * 0.5;
ELSIF (rTemp6 = 1.0) AND (rTemp4 = 0.0) AND (rTemp5 = 0.0) THEN
    (* Channel C Failed: Degrade to 1oo2 Mean of Channels A and B *)
    bDegraded_1oo2_LVDT_RL := TRUE;
    rVoted_Ram_Pos_RL_mm := (rLVDT_Ram_RL_ChA + rLVDT_Ram_RL_ChB) * 0.5;
ELSE
    (* Multiple Sensor Failure: Severe Metrology Defect -> Latch Critical SIS Trip *)
    bDegraded_1oo2_LVDT_RL := TRUE;
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.RR: REAR-RIGHT CORNER RAM DISPLACEMENT LVDT [mm] *)
(* Maximum Permissible Pairwise Sensor Deviation Tolerance: 0.25 [mm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rLVDT_Ram_RR_ChA - rLVDT_Ram_RR_ChB); (* Pairwise Delta AB *)
rTemp2 := ABS(rLVDT_Ram_RR_ChB - rLVDT_Ram_RR_ChC); (* Pairwise Delta BC *)
rTemp3 := ABS(rLVDT_Ram_RR_ChC - rLVDT_Ram_RR_ChA); (* Pairwise Delta CA *)

(* Discrepancy Qualification Integrator (40 ms debounce window) *)
IF (rTemp1 > 0.25) OR (rTemp2 > 0.25) OR (rTemp3 > 0.25) THEN
    IF nDiscrep_Timer_LVDT_RR_ms < 40 THEN
        nDiscrep_Timer_LVDT_RR_ms := nDiscrep_Timer_LVDT_RR_ms + 5;
    END_IF;
ELSE
    IF nDiscrep_Timer_LVDT_RR_ms > 0 THEN
        nDiscrep_Timer_LVDT_RR_ms := nDiscrep_Timer_LVDT_RR_ms - 5;
    END_IF;
END_IF;

(* Channel Fault Identification incorporating physical transceiver health and persistent discrepancy *)
rTemp4 := 0.0; (* ChA Fault Flag *)
rTemp5 := 0.0; (* ChB Fault Flag *)
rTemp6 := 0.0; (* ChC Fault Flag *)
IF (NOT bLVDT_Ram_RR_ChA_Valid) OR ((nDiscrep_Timer_LVDT_RR_ms >= 40) AND (rTemp1 > 0.25) AND (rTemp3 > 0.25)) THEN
    rTemp4 := 1.0; (* Channel A Fault Identified *)
END_IF;
IF (NOT bLVDT_Ram_RR_ChB_Valid) OR ((nDiscrep_Timer_LVDT_RR_ms >= 40) AND (rTemp1 > 0.25) AND (rTemp2 > 0.25)) THEN
    rTemp5 := 1.0; (* Channel B Fault Identified *)
END_IF;
IF (NOT bLVDT_Ram_RR_ChC_Valid) OR ((nDiscrep_Timer_LVDT_RR_ms >= 40) AND (rTemp2 > 0.25) AND (rTemp3 > 0.25)) THEN
    rTemp6 := 1.0; (* Channel C Fault Identified *)
END_IF;

(* 2oo3 Median Voting & Bumpless Degradation Decision Engine *)
IF (rTemp4 = 0.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    (* Nominal 2oo3 Mode: All three channels healthy -> Select Strict Median *)
    bDegraded_1oo2_LVDT_RR := FALSE;
    IF ((rLVDT_Ram_RR_ChA >= rLVDT_Ram_RR_ChB) AND (rLVDT_Ram_RR_ChA <= rLVDT_Ram_RR_ChC)) OR ((rLVDT_Ram_RR_ChA >= rLVDT_Ram_RR_ChC) AND (rLVDT_Ram_RR_ChA <= rLVDT_Ram_RR_ChB)) THEN
        rVoted_Ram_Pos_RR_mm := rLVDT_Ram_RR_ChA;
    ELSIF ((rLVDT_Ram_RR_ChB >= rLVDT_Ram_RR_ChA) AND (rLVDT_Ram_RR_ChB <= rLVDT_Ram_RR_ChC)) OR ((rLVDT_Ram_RR_ChB >= rLVDT_Ram_RR_ChC) AND (rLVDT_Ram_RR_ChB <= rLVDT_Ram_RR_ChA)) THEN
        rVoted_Ram_Pos_RR_mm := rLVDT_Ram_RR_ChB;
    ELSE
        rVoted_Ram_Pos_RR_mm := rLVDT_Ram_RR_ChC;
    END_IF;
ELSIF (rTemp4 = 1.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    (* Channel A Failed: Degrade to 1oo2 Mean of Channels B and C *)
    bDegraded_1oo2_LVDT_RR := TRUE;
    rVoted_Ram_Pos_RR_mm := (rLVDT_Ram_RR_ChB + rLVDT_Ram_RR_ChC) * 0.5;
ELSIF (rTemp5 = 1.0) AND (rTemp4 = 0.0) AND (rTemp6 = 0.0) THEN
    (* Channel B Failed: Degrade to 1oo2 Mean of Channels A and C *)
    bDegraded_1oo2_LVDT_RR := TRUE;
    rVoted_Ram_Pos_RR_mm := (rLVDT_Ram_RR_ChA + rLVDT_Ram_RR_ChC) * 0.5;
ELSIF (rTemp6 = 1.0) AND (rTemp4 = 0.0) AND (rTemp5 = 0.0) THEN
    (* Channel C Failed: Degrade to 1oo2 Mean of Channels A and B *)
    bDegraded_1oo2_LVDT_RR := TRUE;
    rVoted_Ram_Pos_RR_mm := (rLVDT_Ram_RR_ChA + rLVDT_Ram_RR_ChB) * 0.5;
ELSE
    (* Multiple Sensor Failure: Severe Metrology Defect -> Latch Critical SIS Trip *)
    bDegraded_1oo2_LVDT_RR := TRUE;
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 2.Cyl1: MAIN PRESSING CYLINDER 1 PRESSURE [bar] *)
(* Maximum Permissible Pairwise Sensor Deviation Tolerance: 12.5 [bar] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rPT_MainCyl_1_ChA - rPT_MainCyl_1_ChB); (* Pairwise Delta AB *)
rTemp2 := ABS(rPT_MainCyl_1_ChB - rPT_MainCyl_1_ChC); (* Pairwise Delta BC *)
rTemp3 := ABS(rPT_MainCyl_1_ChC - rPT_MainCyl_1_ChA); (* Pairwise Delta CA *)

(* Discrepancy Qualification Integrator (40 ms debounce window) *)
IF (rTemp1 > 12.5) OR (rTemp2 > 12.5) OR (rTemp3 > 12.5) THEN
    IF nDiscrep_Timer_PT_Cyl1_ms < 40 THEN
        nDiscrep_Timer_PT_Cyl1_ms := nDiscrep_Timer_PT_Cyl1_ms + 5;
    END_IF;
ELSE
    IF nDiscrep_Timer_PT_Cyl1_ms > 0 THEN
        nDiscrep_Timer_PT_Cyl1_ms := nDiscrep_Timer_PT_Cyl1_ms - 5;
    END_IF;
END_IF;

rTemp4 := 0.0;
rTemp5 := 0.0;
rTemp6 := 0.0;
IF (NOT bPT_MainCyl_1_ChA_Valid) OR ((nDiscrep_Timer_PT_Cyl1_ms >= 40) AND (rTemp1 > 12.5) AND (rTemp3 > 12.5)) THEN
    rTemp4 := 1.0;
END_IF;
IF (NOT bPT_MainCyl_1_ChB_Valid) OR ((nDiscrep_Timer_PT_Cyl1_ms >= 40) AND (rTemp1 > 12.5) AND (rTemp2 > 12.5)) THEN
    rTemp5 := 1.0;
END_IF;
IF (NOT bPT_MainCyl_1_ChC_Valid) OR ((nDiscrep_Timer_PT_Cyl1_ms >= 40) AND (rTemp2 > 12.5) AND (rTemp3 > 12.5)) THEN
    rTemp6 := 1.0;
END_IF;

IF (rTemp4 = 0.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_PT_Cyl1 := FALSE;
    IF ((rPT_MainCyl_1_ChA >= rPT_MainCyl_1_ChB) AND (rPT_MainCyl_1_ChA <= rPT_MainCyl_1_ChC)) OR ((rPT_MainCyl_1_ChA >= rPT_MainCyl_1_ChC) AND (rPT_MainCyl_1_ChA <= rPT_MainCyl_1_ChB)) THEN
        rVoted_MainCyl_Press_1_bar := rPT_MainCyl_1_ChA;
    ELSIF ((rPT_MainCyl_1_ChB >= rPT_MainCyl_1_ChA) AND (rPT_MainCyl_1_ChB <= rPT_MainCyl_1_ChC)) OR ((rPT_MainCyl_1_ChB >= rPT_MainCyl_1_ChC) AND (rPT_MainCyl_1_ChB <= rPT_MainCyl_1_ChA)) THEN
        rVoted_MainCyl_Press_1_bar := rPT_MainCyl_1_ChB;
    ELSE
        rVoted_MainCyl_Press_1_bar := rPT_MainCyl_1_ChC;
    END_IF;
ELSIF (rTemp4 = 1.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_PT_Cyl1 := TRUE;
    rVoted_MainCyl_Press_1_bar := (rPT_MainCyl_1_ChB + rPT_MainCyl_1_ChC) * 0.5;
ELSIF (rTemp5 = 1.0) AND (rTemp4 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_PT_Cyl1 := TRUE;
    rVoted_MainCyl_Press_1_bar := (rPT_MainCyl_1_ChA + rPT_MainCyl_1_ChC) * 0.5;
ELSIF (rTemp6 = 1.0) AND (rTemp4 = 0.0) AND (rTemp5 = 0.0) THEN
    bDegraded_1oo2_PT_Cyl1 := TRUE;
    rVoted_MainCyl_Press_1_bar := (rPT_MainCyl_1_ChA + rPT_MainCyl_1_ChB) * 0.5;
ELSE
    bDegraded_1oo2_PT_Cyl1 := TRUE;
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 2.Cyl2: MAIN PRESSING CYLINDER 2 PRESSURE [bar] *)
(* Maximum Permissible Pairwise Sensor Deviation Tolerance: 12.5 [bar] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rPT_MainCyl_2_ChA - rPT_MainCyl_2_ChB); (* Pairwise Delta AB *)
rTemp2 := ABS(rPT_MainCyl_2_ChB - rPT_MainCyl_2_ChC); (* Pairwise Delta BC *)
rTemp3 := ABS(rPT_MainCyl_2_ChC - rPT_MainCyl_2_ChA); (* Pairwise Delta CA *)

(* Discrepancy Qualification Integrator (40 ms debounce window) *)
IF (rTemp1 > 12.5) OR (rTemp2 > 12.5) OR (rTemp3 > 12.5) THEN
    IF nDiscrep_Timer_PT_Cyl2_ms < 40 THEN
        nDiscrep_Timer_PT_Cyl2_ms := nDiscrep_Timer_PT_Cyl2_ms + 5;
    END_IF;
ELSE
    IF nDiscrep_Timer_PT_Cyl2_ms > 0 THEN
        nDiscrep_Timer_PT_Cyl2_ms := nDiscrep_Timer_PT_Cyl2_ms - 5;
    END_IF;
END_IF;

rTemp4 := 0.0;
rTemp5 := 0.0;
rTemp6 := 0.0;
IF (NOT bPT_MainCyl_2_ChA_Valid) OR ((nDiscrep_Timer_PT_Cyl2_ms >= 40) AND (rTemp1 > 12.5) AND (rTemp3 > 12.5)) THEN
    rTemp4 := 1.0;
END_IF;
IF (NOT bPT_MainCyl_2_ChB_Valid) OR ((nDiscrep_Timer_PT_Cyl2_ms >= 40) AND (rTemp1 > 12.5) AND (rTemp2 > 12.5)) THEN
    rTemp5 := 1.0;
END_IF;
IF (NOT bPT_MainCyl_2_ChC_Valid) OR ((nDiscrep_Timer_PT_Cyl2_ms >= 40) AND (rTemp2 > 12.5) AND (rTemp3 > 12.5)) THEN
    rTemp6 := 1.0;
END_IF;

IF (rTemp4 = 0.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_PT_Cyl2 := FALSE;
    IF ((rPT_MainCyl_2_ChA >= rPT_MainCyl_2_ChB) AND (rPT_MainCyl_2_ChA <= rPT_MainCyl_2_ChC)) OR ((rPT_MainCyl_2_ChA >= rPT_MainCyl_2_ChC) AND (rPT_MainCyl_2_ChA <= rPT_MainCyl_2_ChB)) THEN
        rVoted_MainCyl_Press_2_bar := rPT_MainCyl_2_ChA;
    ELSIF ((rPT_MainCyl_2_ChB >= rPT_MainCyl_2_ChA) AND (rPT_MainCyl_2_ChB <= rPT_MainCyl_2_ChC)) OR ((rPT_MainCyl_2_ChB >= rPT_MainCyl_2_ChC) AND (rPT_MainCyl_2_ChB <= rPT_MainCyl_2_ChA)) THEN
        rVoted_MainCyl_Press_2_bar := rPT_MainCyl_2_ChB;
    ELSE
        rVoted_MainCyl_Press_2_bar := rPT_MainCyl_2_ChC;
    END_IF;
ELSIF (rTemp4 = 1.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_PT_Cyl2 := TRUE;
    rVoted_MainCyl_Press_2_bar := (rPT_MainCyl_2_ChB + rPT_MainCyl_2_ChC) * 0.5;
ELSIF (rTemp5 = 1.0) AND (rTemp4 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_PT_Cyl2 := TRUE;
    rVoted_MainCyl_Press_2_bar := (rPT_MainCyl_2_ChA + rPT_MainCyl_2_ChC) * 0.5;
ELSIF (rTemp6 = 1.0) AND (rTemp4 = 0.0) AND (rTemp5 = 0.0) THEN
    bDegraded_1oo2_PT_Cyl2 := TRUE;
    rVoted_MainCyl_Press_2_bar := (rPT_MainCyl_2_ChA + rPT_MainCyl_2_ChB) * 0.5;
ELSE
    bDegraded_1oo2_PT_Cyl2 := TRUE;
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 2.Cyl3: MAIN PRESSING CYLINDER 3 PRESSURE [bar] *)
(* Maximum Permissible Pairwise Sensor Deviation Tolerance: 12.5 [bar] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rPT_MainCyl_3_ChA - rPT_MainCyl_3_ChB); (* Pairwise Delta AB *)
rTemp2 := ABS(rPT_MainCyl_3_ChB - rPT_MainCyl_3_ChC); (* Pairwise Delta BC *)
rTemp3 := ABS(rPT_MainCyl_3_ChC - rPT_MainCyl_3_ChA); (* Pairwise Delta CA *)

(* Discrepancy Qualification Integrator (40 ms debounce window) *)
IF (rTemp1 > 12.5) OR (rTemp2 > 12.5) OR (rTemp3 > 12.5) THEN
    IF nDiscrep_Timer_PT_Cyl3_ms < 40 THEN
        nDiscrep_Timer_PT_Cyl3_ms := nDiscrep_Timer_PT_Cyl3_ms + 5;
    END_IF;
ELSE
    IF nDiscrep_Timer_PT_Cyl3_ms > 0 THEN
        nDiscrep_Timer_PT_Cyl3_ms := nDiscrep_Timer_PT_Cyl3_ms - 5;
    END_IF;
END_IF;

rTemp4 := 0.0;
rTemp5 := 0.0;
rTemp6 := 0.0;
IF (NOT bPT_MainCyl_3_ChA_Valid) OR ((nDiscrep_Timer_PT_Cyl3_ms >= 40) AND (rTemp1 > 12.5) AND (rTemp3 > 12.5)) THEN
    rTemp4 := 1.0;
END_IF;
IF (NOT bPT_MainCyl_3_ChB_Valid) OR ((nDiscrep_Timer_PT_Cyl3_ms >= 40) AND (rTemp1 > 12.5) AND (rTemp2 > 12.5)) THEN
    rTemp5 := 1.0;
END_IF;
IF (NOT bPT_MainCyl_3_ChC_Valid) OR ((nDiscrep_Timer_PT_Cyl3_ms >= 40) AND (rTemp2 > 12.5) AND (rTemp3 > 12.5)) THEN
    rTemp6 := 1.0;
END_IF;

IF (rTemp4 = 0.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_PT_Cyl3 := FALSE;
    IF ((rPT_MainCyl_3_ChA >= rPT_MainCyl_3_ChB) AND (rPT_MainCyl_3_ChA <= rPT_MainCyl_3_ChC)) OR ((rPT_MainCyl_3_ChA >= rPT_MainCyl_3_ChC) AND (rPT_MainCyl_3_ChA <= rPT_MainCyl_3_ChB)) THEN
        rVoted_MainCyl_Press_3_bar := rPT_MainCyl_3_ChA;
    ELSIF ((rPT_MainCyl_3_ChB >= rPT_MainCyl_3_ChA) AND (rPT_MainCyl_3_ChB <= rPT_MainCyl_3_ChC)) OR ((rPT_MainCyl_3_ChB >= rPT_MainCyl_3_ChC) AND (rPT_MainCyl_3_ChB <= rPT_MainCyl_3_ChA)) THEN
        rVoted_MainCyl_Press_3_bar := rPT_MainCyl_3_ChB;
    ELSE
        rVoted_MainCyl_Press_3_bar := rPT_MainCyl_3_ChC;
    END_IF;
ELSIF (rTemp4 = 1.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_PT_Cyl3 := TRUE;
    rVoted_MainCyl_Press_3_bar := (rPT_MainCyl_3_ChB + rPT_MainCyl_3_ChC) * 0.5;
ELSIF (rTemp5 = 1.0) AND (rTemp4 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_PT_Cyl3 := TRUE;
    rVoted_MainCyl_Press_3_bar := (rPT_MainCyl_3_ChA + rPT_MainCyl_3_ChC) * 0.5;
ELSIF (rTemp6 = 1.0) AND (rTemp4 = 0.0) AND (rTemp5 = 0.0) THEN
    bDegraded_1oo2_PT_Cyl3 := TRUE;
    rVoted_MainCyl_Press_3_bar := (rPT_MainCyl_3_ChA + rPT_MainCyl_3_ChB) * 0.5;
ELSE
    bDegraded_1oo2_PT_Cyl3 := TRUE;
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 3: 120-TON RAIL-BOUND MANIPULATOR TONG GRIP FORCE LOAD CELLS [kN]                                          *)
(* Maximum Permissible Pairwise Sensor Deviation Tolerance: 35.0 [kN]                                              *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rLC_Manip_GripForce_ChA - rLC_Manip_GripForce_ChB);
rTemp2 := ABS(rLC_Manip_GripForce_ChB - rLC_Manip_GripForce_ChC);
rTemp3 := ABS(rLC_Manip_GripForce_ChC - rLC_Manip_GripForce_ChA);
IF (rTemp1 > 35.0) OR (rTemp2 > 35.0) OR (rTemp3 > 35.0) THEN
    IF nDiscrep_Timer_LC_Manip_ms < 40 THEN
        nDiscrep_Timer_LC_Manip_ms := nDiscrep_Timer_LC_Manip_ms + 5;
    END_IF;
ELSE
    IF nDiscrep_Timer_LC_Manip_ms > 0 THEN
        nDiscrep_Timer_LC_Manip_ms := nDiscrep_Timer_LC_Manip_ms - 5;
    END_IF;
END_IF;
rTemp4 := 0.0; rTemp5 := 0.0; rTemp6 := 0.0;
IF (NOT bLC_Manip_GripForce_ChA_Valid) OR ((nDiscrep_Timer_LC_Manip_ms >= 40) AND (rTemp1 > 35.0) AND (rTemp3 > 35.0)) THEN rTemp4 := 1.0; END_IF;
IF (NOT bLC_Manip_GripForce_ChB_Valid) OR ((nDiscrep_Timer_LC_Manip_ms >= 40) AND (rTemp1 > 35.0) AND (rTemp2 > 35.0)) THEN rTemp5 := 1.0; END_IF;
IF (NOT bLC_Manip_GripForce_ChC_Valid) OR ((nDiscrep_Timer_LC_Manip_ms >= 40) AND (rTemp2 > 35.0) AND (rTemp3 > 35.0)) THEN rTemp6 := 1.0; END_IF;
IF (rTemp4 = 0.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_LC_Manip := FALSE;
    IF ((rLC_Manip_GripForce_ChA >= rLC_Manip_GripForce_ChB) AND (rLC_Manip_GripForce_ChA <= rLC_Manip_GripForce_ChC)) OR ((rLC_Manip_GripForce_ChA >= rLC_Manip_GripForce_ChC) AND (rLC_Manip_GripForce_ChA <= rLC_Manip_GripForce_ChB)) THEN
        rVoted_Manip_GripForce_kN := rLC_Manip_GripForce_ChA;
    ELSIF ((rLC_Manip_GripForce_ChB >= rLC_Manip_GripForce_ChA) AND (rLC_Manip_GripForce_ChB <= rLC_Manip_GripForce_ChC)) OR ((rLC_Manip_GripForce_ChB >= rLC_Manip_GripForce_ChC) AND (rLC_Manip_GripForce_ChB <= rLC_Manip_GripForce_ChA)) THEN
        rVoted_Manip_GripForce_kN := rLC_Manip_GripForce_ChB;
    ELSE
        rVoted_Manip_GripForce_kN := rLC_Manip_GripForce_ChC;
    END_IF;
ELSIF (rTemp4 = 1.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_LC_Manip := TRUE;
    rVoted_Manip_GripForce_kN := (rLC_Manip_GripForce_ChB + rLC_Manip_GripForce_ChC) * 0.5;
ELSIF (rTemp5 = 1.0) AND (rTemp4 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_LC_Manip := TRUE;
    rVoted_Manip_GripForce_kN := (rLC_Manip_GripForce_ChA + rLC_Manip_GripForce_ChC) * 0.5;
ELSIF (rTemp6 = 1.0) AND (rTemp4 = 0.0) AND (rTemp5 = 0.0) THEN
    bDegraded_1oo2_LC_Manip := TRUE;
    rVoted_Manip_GripForce_kN := (rLC_Manip_GripForce_ChA + rLC_Manip_GripForce_ChB) * 0.5;
ELSE
    bDegraded_1oo2_LC_Manip := TRUE;
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 4: HYDRAULIC FLUID RESERVOIR & MANIFOLD TEMPERATURE RTDS [deg C]                                          *)
(* Maximum Permissible Pairwise Sensor Deviation Tolerance: 3.5 [deg C]                                             *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rRTD_Oil_Temp_ChA - rRTD_Oil_Temp_ChB);
rTemp2 := ABS(rRTD_Oil_Temp_ChB - rRTD_Oil_Temp_ChC);
rTemp3 := ABS(rRTD_Oil_Temp_ChC - rRTD_Oil_Temp_ChA);
IF (rTemp1 > 3.5) OR (rTemp2 > 3.5) OR (rTemp3 > 3.5) THEN
    IF nDiscrep_Timer_RTD_Oil_ms < 40 THEN
        nDiscrep_Timer_RTD_Oil_ms := nDiscrep_Timer_RTD_Oil_ms + 5;
    END_IF;
ELSE
    IF nDiscrep_Timer_RTD_Oil_ms > 0 THEN
        nDiscrep_Timer_RTD_Oil_ms := nDiscrep_Timer_RTD_Oil_ms - 5;
    END_IF;
END_IF;
rTemp4 := 0.0; rTemp5 := 0.0; rTemp6 := 0.0;
IF (NOT bRTD_Oil_Temp_ChA_Valid) OR ((nDiscrep_Timer_RTD_Oil_ms >= 40) AND (rTemp1 > 3.5) AND (rTemp3 > 3.5)) THEN rTemp4 := 1.0; END_IF;
IF (NOT bRTD_Oil_Temp_ChB_Valid) OR ((nDiscrep_Timer_RTD_Oil_ms >= 40) AND (rTemp1 > 3.5) AND (rTemp2 > 3.5)) THEN rTemp5 := 1.0; END_IF;
IF (NOT bRTD_Oil_Temp_ChC_Valid) OR ((nDiscrep_Timer_RTD_Oil_ms >= 40) AND (rTemp2 > 3.5) AND (rTemp3 > 3.5)) THEN rTemp6 := 1.0; END_IF;
IF (rTemp4 = 0.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_RTD_Oil := FALSE;
    IF ((rRTD_Oil_Temp_ChA >= rRTD_Oil_Temp_ChB) AND (rRTD_Oil_Temp_ChA <= rRTD_Oil_Temp_ChC)) OR ((rRTD_Oil_Temp_ChA >= rRTD_Oil_Temp_ChC) AND (rRTD_Oil_Temp_ChA <= rRTD_Oil_Temp_ChB)) THEN
        rVoted_Oil_Temp_degC := rRTD_Oil_Temp_ChA;
    ELSIF ((rRTD_Oil_Temp_ChB >= rRTD_Oil_Temp_ChA) AND (rRTD_Oil_Temp_ChB <= rRTD_Oil_Temp_ChC)) OR ((rRTD_Oil_Temp_ChB >= rRTD_Oil_Temp_ChC) AND (rRTD_Oil_Temp_ChB <= rRTD_Oil_Temp_ChA)) THEN
        rVoted_Oil_Temp_degC := rRTD_Oil_Temp_ChB;
    ELSE
        rVoted_Oil_Temp_degC := rRTD_Oil_Temp_ChC;
    END_IF;
ELSIF (rTemp4 = 1.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_RTD_Oil := TRUE;
    rVoted_Oil_Temp_degC := (rRTD_Oil_Temp_ChB + rRTD_Oil_Temp_ChC) * 0.5;
ELSIF (rTemp5 = 1.0) AND (rTemp4 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_RTD_Oil := TRUE;
    rVoted_Oil_Temp_degC := (rRTD_Oil_Temp_ChA + rRTD_Oil_Temp_ChC) * 0.5;
ELSIF (rTemp6 = 1.0) AND (rTemp4 = 0.0) AND (rTemp5 = 0.0) THEN
    bDegraded_1oo2_RTD_Oil := TRUE;
    rVoted_Oil_Temp_degC := (rRTD_Oil_Temp_ChA + rRTD_Oil_Temp_ChB) * 0.5;
ELSE
    bDegraded_1oo2_RTD_Oil := TRUE;
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 5: CENTRAL HYDRO-PNEUMATIC ACCUMULATOR BANK HEADER PRESSURE TRANSDUCERS [bar]                              *)
(* Maximum Permissible Pairwise Sensor Deviation Tolerance: 15.0 [bar]                                              *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTemp1 := ABS(rPT_Accum_Bank_ChA - rPT_Accum_Bank_ChB);
rTemp2 := ABS(rPT_Accum_Bank_ChB - rPT_Accum_Bank_ChC);
rTemp3 := ABS(rPT_Accum_Bank_ChC - rPT_Accum_Bank_ChA);
IF (rTemp1 > 15.0) OR (rTemp2 > 15.0) OR (rTemp3 > 15.0) THEN
    IF nDiscrep_Timer_PT_Accum_ms < 40 THEN
        nDiscrep_Timer_PT_Accum_ms := nDiscrep_Timer_PT_Accum_ms + 5;
    END_IF;
ELSE
    IF nDiscrep_Timer_PT_Accum_ms > 0 THEN
        nDiscrep_Timer_PT_Accum_ms := nDiscrep_Timer_PT_Accum_ms - 5;
    END_IF;
END_IF;
rTemp4 := 0.0; rTemp5 := 0.0; rTemp6 := 0.0;
IF (NOT bPT_Accum_Bank_ChA_Valid) OR ((nDiscrep_Timer_PT_Accum_ms >= 40) AND (rTemp1 > 15.0) AND (rTemp3 > 15.0)) THEN rTemp4 := 1.0; END_IF;
IF (NOT bPT_Accum_Bank_ChB_Valid) OR ((nDiscrep_Timer_PT_Accum_ms >= 40) AND (rTemp1 > 15.0) AND (rTemp2 > 15.0)) THEN rTemp5 := 1.0; END_IF;
IF (NOT bPT_Accum_Bank_ChC_Valid) OR ((nDiscrep_Timer_PT_Accum_ms >= 40) AND (rTemp2 > 15.0) AND (rTemp3 > 15.0)) THEN rTemp6 := 1.0; END_IF;
IF (rTemp4 = 0.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_PT_Accum := FALSE;
    IF ((rPT_Accum_Bank_ChA >= rPT_Accum_Bank_ChB) AND (rPT_Accum_Bank_ChA <= rPT_Accum_Bank_ChC)) OR ((rPT_Accum_Bank_ChA >= rPT_Accum_Bank_ChC) AND (rPT_Accum_Bank_ChA <= rPT_Accum_Bank_ChB)) THEN
        rVoted_Accum_Bank_Press_bar := rPT_Accum_Bank_ChA;
    ELSIF ((rPT_Accum_Bank_ChB >= rPT_Accum_Bank_ChA) AND (rPT_Accum_Bank_ChB <= rPT_Accum_Bank_ChC)) OR ((rPT_Accum_Bank_ChB >= rPT_Accum_Bank_ChC) AND (rPT_Accum_Bank_ChB <= rPT_Accum_Bank_ChA)) THEN
        rVoted_Accum_Bank_Press_bar := rPT_Accum_Bank_ChB;
    ELSE
        rVoted_Accum_Bank_Press_bar := rPT_Accum_Bank_ChC;
    END_IF;
ELSIF (rTemp4 = 1.0) AND (rTemp5 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_PT_Accum := TRUE;
    rVoted_Accum_Bank_Press_bar := (rPT_Accum_Bank_ChB + rPT_Accum_Bank_ChC) * 0.5;
ELSIF (rTemp5 = 1.0) AND (rTemp4 = 0.0) AND (rTemp6 = 0.0) THEN
    bDegraded_1oo2_PT_Accum := TRUE;
    rVoted_Accum_Bank_Press_bar := (rPT_Accum_Bank_ChA + rPT_Accum_Bank_ChC) * 0.5;
ELSIF (rTemp6 = 1.0) AND (rTemp4 = 0.0) AND (rTemp5 = 0.0) THEN
    bDegraded_1oo2_PT_Accum := TRUE;
    rVoted_Accum_Bank_Press_bar := (rPT_Accum_Bank_ChA + rPT_Accum_Bank_ChB) * 0.5;
ELSE
    bDegraded_1oo2_PT_Accum := TRUE;
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & METALLURGY DYNAMICS                                  *)
(* ==================================================================================================================== *)
(* Real-time first-principles observer executing at deterministic 5.0 [ms] PLC cycle period.                           *)
(* Resolves coupled mechanics between 50 MN hydraulic power cylinders, 4-corner dynamic tilt balancing plungers,      *)
(* non-linear oil compressibility, high-temperature plastic ingot deformation, and acoustic decompression shockwaves. *)

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SECTION 2.1: DISCRETE STATE PROPAGATION (x[k+1] = A * x[k] + B * u[k])                                               *)
(* ------------------------------------------------------------------------------------------------------------------ *)
aX_Predicted[1] := ((mA_Matrix[1, 1] * aX_Current[1]) + (mA_Matrix[1, 2] * aX_Current[2]) + (mA_Matrix[1, 3] * aX_Current[3]) + (mA_Matrix[1, 4] * aX_Current[4]) + (mA_Matrix[1, 5] * aX_Current[5]) + (mA_Matrix[1, 6] * aX_Current[6]) + (mA_Matrix[1, 7] * aX_Current[7]) + (mA_Matrix[1, 8] * aX_Current[8])) +
                     ((mB_Matrix[1, 1] * aU_Current[1]) + (mB_Matrix[1, 2] * aU_Current[2]) + (mB_Matrix[1, 3] * aU_Current[3]) + (mB_Matrix[1, 4] * aU_Current[4]));
aX_Predicted[2] := ((mA_Matrix[2, 1] * aX_Current[1]) + (mA_Matrix[2, 2] * aX_Current[2]) + (mA_Matrix[2, 3] * aX_Current[3]) + (mA_Matrix[2, 4] * aX_Current[4]) + (mA_Matrix[2, 5] * aX_Current[5]) + (mA_Matrix[2, 6] * aX_Current[6]) + (mA_Matrix[2, 7] * aX_Current[7]) + (mA_Matrix[2, 8] * aX_Current[8])) +
                     ((mB_Matrix[2, 1] * aU_Current[1]) + (mB_Matrix[2, 2] * aU_Current[2]) + (mB_Matrix[2, 3] * aU_Current[3]) + (mB_Matrix[2, 4] * aU_Current[4]));
aX_Predicted[3] := ((mA_Matrix[3, 1] * aX_Current[1]) + (mA_Matrix[3, 2] * aX_Current[2]) + (mA_Matrix[3, 3] * aX_Current[3]) + (mA_Matrix[3, 4] * aX_Current[4]) + (mA_Matrix[3, 5] * aX_Current[5]) + (mA_Matrix[3, 6] * aX_Current[6]) + (mA_Matrix[3, 7] * aX_Current[7]) + (mA_Matrix[3, 8] * aX_Current[8])) +
                     ((mB_Matrix[3, 1] * aU_Current[1]) + (mB_Matrix[3, 2] * aU_Current[2]) + (mB_Matrix[3, 3] * aU_Current[3]) + (mB_Matrix[3, 4] * aU_Current[4]));
aX_Predicted[4] := ((mA_Matrix[4, 1] * aX_Current[1]) + (mA_Matrix[4, 2] * aX_Current[2]) + (mA_Matrix[4, 3] * aX_Current[3]) + (mA_Matrix[4, 4] * aX_Current[4]) + (mA_Matrix[4, 5] * aX_Current[5]) + (mA_Matrix[4, 6] * aX_Current[6]) + (mA_Matrix[4, 7] * aX_Current[7]) + (mA_Matrix[4, 8] * aX_Current[8])) +
                     ((mB_Matrix[4, 1] * aU_Current[1]) + (mB_Matrix[4, 2] * aU_Current[2]) + (mB_Matrix[4, 3] * aU_Current[3]) + (mB_Matrix[4, 4] * aU_Current[4]));
aX_Predicted[5] := ((mA_Matrix[5, 1] * aX_Current[1]) + (mA_Matrix[5, 2] * aX_Current[2]) + (mA_Matrix[5, 3] * aX_Current[3]) + (mA_Matrix[5, 4] * aX_Current[4]) + (mA_Matrix[5, 5] * aX_Current[5]) + (mA_Matrix[5, 6] * aX_Current[6]) + (mA_Matrix[5, 7] * aX_Current[7]) + (mA_Matrix[5, 8] * aX_Current[8])) +
                     ((mB_Matrix[5, 1] * aU_Current[1]) + (mB_Matrix[5, 2] * aU_Current[2]) + (mB_Matrix[5, 3] * aU_Current[3]) + (mB_Matrix[5, 4] * aU_Current[4]));
aX_Predicted[6] := ((mA_Matrix[6, 1] * aX_Current[1]) + (mA_Matrix[6, 2] * aX_Current[2]) + (mA_Matrix[6, 3] * aX_Current[3]) + (mA_Matrix[6, 4] * aX_Current[4]) + (mA_Matrix[6, 5] * aX_Current[5]) + (mA_Matrix[6, 6] * aX_Current[6]) + (mA_Matrix[6, 7] * aX_Current[7]) + (mA_Matrix[6, 8] * aX_Current[8])) +
                     ((mB_Matrix[6, 1] * aU_Current[1]) + (mB_Matrix[6, 2] * aU_Current[2]) + (mB_Matrix[6, 3] * aU_Current[3]) + (mB_Matrix[6, 4] * aU_Current[4]));
aX_Predicted[7] := ((mA_Matrix[7, 1] * aX_Current[1]) + (mA_Matrix[7, 2] * aX_Current[2]) + (mA_Matrix[7, 3] * aX_Current[3]) + (mA_Matrix[7, 4] * aX_Current[4]) + (mA_Matrix[7, 5] * aX_Current[5]) + (mA_Matrix[7, 6] * aX_Current[6]) + (mA_Matrix[7, 7] * aX_Current[7]) + (mA_Matrix[7, 8] * aX_Current[8])) +
                     ((mB_Matrix[7, 1] * aU_Current[1]) + (mB_Matrix[7, 2] * aU_Current[2]) + (mB_Matrix[7, 3] * aU_Current[3]) + (mB_Matrix[7, 4] * aU_Current[4]));
aX_Predicted[8] := ((mA_Matrix[8, 1] * aX_Current[1]) + (mA_Matrix[8, 2] * aX_Current[2]) + (mA_Matrix[8, 3] * aX_Current[3]) + (mA_Matrix[8, 4] * aX_Current[4]) + (mA_Matrix[8, 5] * aX_Current[5]) + (mA_Matrix[8, 6] * aX_Current[6]) + (mA_Matrix[8, 7] * aX_Current[7]) + (mA_Matrix[8, 8] * aX_Current[8])) +
                     ((mB_Matrix[8, 1] * aU_Current[1]) + (mB_Matrix[8, 2] * aU_Current[2]) + (mB_Matrix[8, 3] * aU_Current[3]) + (mB_Matrix[8, 4] * aU_Current[4]));

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SECTION 2.2: SENSOR OUTPUT MEASUREMENT VECTOR ESTIMATION (y[k] = C * x[k] + D * u[k])                                *)
(* ------------------------------------------------------------------------------------------------------------------ *)
aY_Estimated[1] := ((mC_Matrix[1, 1] * aX_Predicted[1]) + (mC_Matrix[1, 2] * aX_Predicted[2]) + (mC_Matrix[1, 3] * aX_Predicted[3]) + (mC_Matrix[1, 4] * aX_Predicted[4]) + (mC_Matrix[1, 5] * aX_Predicted[5]) + (mC_Matrix[1, 6] * aX_Predicted[6]) + (mC_Matrix[1, 7] * aX_Predicted[7]) + (mC_Matrix[1, 8] * aX_Predicted[8])) + ((mD_Matrix[1, 1] * aU_Current[1]) + (mD_Matrix[1, 2] * aU_Current[2]) + (mD_Matrix[1, 3] * aU_Current[3]) + (mD_Matrix[1, 4] * aU_Current[4]));
aY_Estimated[2] := ((mC_Matrix[2, 1] * aX_Predicted[1]) + (mC_Matrix[2, 2] * aX_Predicted[2]) + (mC_Matrix[2, 3] * aX_Predicted[3]) + (mC_Matrix[2, 4] * aX_Predicted[4]) + (mC_Matrix[2, 5] * aX_Predicted[5]) + (mC_Matrix[2, 6] * aX_Predicted[6]) + (mC_Matrix[2, 7] * aX_Predicted[7]) + (mC_Matrix[2, 8] * aX_Predicted[8])) + ((mD_Matrix[2, 1] * aU_Current[1]) + (mD_Matrix[2, 2] * aU_Current[2]) + (mD_Matrix[2, 3] * aU_Current[3]) + (mD_Matrix[2, 4] * aU_Current[4]));
aY_Estimated[3] := ((mC_Matrix[3, 1] * aX_Predicted[1]) + (mC_Matrix[3, 2] * aX_Predicted[2]) + (mC_Matrix[3, 3] * aX_Predicted[3]) + (mC_Matrix[3, 4] * aX_Predicted[4]) + (mC_Matrix[3, 5] * aX_Predicted[5]) + (mC_Matrix[3, 6] * aX_Predicted[6]) + (mC_Matrix[3, 7] * aX_Predicted[7]) + (mC_Matrix[3, 8] * aX_Predicted[8])) + ((mD_Matrix[3, 1] * aU_Current[1]) + (mD_Matrix[3, 2] * aU_Current[2]) + (mD_Matrix[3, 3] * aU_Current[3]) + (mD_Matrix[3, 4] * aU_Current[4]));
aY_Estimated[4] := ((mC_Matrix[4, 1] * aX_Predicted[1]) + (mC_Matrix[4, 2] * aX_Predicted[2]) + (mC_Matrix[4, 3] * aX_Predicted[3]) + (mC_Matrix[4, 4] * aX_Predicted[4]) + (mC_Matrix[4, 5] * aX_Predicted[5]) + (mC_Matrix[4, 6] * aX_Predicted[6]) + (mC_Matrix[4, 7] * aX_Predicted[7]) + (mC_Matrix[4, 8] * aX_Predicted[8])) + ((mD_Matrix[4, 1] * aU_Current[1]) + (mD_Matrix[4, 2] * aU_Current[2]) + (mD_Matrix[4, 3] * aU_Current[3]) + (mD_Matrix[4, 4] * aU_Current[4]));

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SECTION 2.3: KALMAN-LUENBERGER SENSOR INNOVATION RESIDUAL BLENDING                                                  *)
(* ------------------------------------------------------------------------------------------------------------------ *)
(* 1. Ram Average Height Estimation from 4-Corner Voted LVDTs *)
rTemp1 := (rVoted_Ram_Pos_FL_mm + rVoted_Ram_Pos_FR_mm + rVoted_Ram_Pos_RL_mm + rVoted_Ram_Pos_RR_mm) * 0.25;
aX_Current[1] := (0.820 * aX_Predicted[1]) + (0.180 * rTemp1); (* Ram Elevation Z_ram [mm] *)

(* 2. Ram Vertical Descent Velocity by Numerical Differentiation with Low-Pass Filtering *)
rTemp2 := (aX_Current[1] - aX_Predicted[1]) / rCycle_Time_Delta_t_s; (* Velocity [mm/s] *)
aX_Current[2] := (0.750 * aX_Predicted[2]) + (0.250 * rTemp2); (* Ram Velocity V_ram [mm/s] *)

(* 3. 4-Corner Differential Ram Pitch Tilt Error (Transverse X-Axis) *)
rTemp3 := ((rVoted_Ram_Pos_FL_mm + rVoted_Ram_Pos_RL_mm) - (rVoted_Ram_Pos_FR_mm + rVoted_Ram_Pos_RR_mm)) * 0.5;
aX_Current[3] := (0.850 * aX_Predicted[3]) + (0.150 * rTemp3); (* Dynamic Tilt_X [mm] *)
rMeasured_Ram_Tilt_X_Pitch_mm := aX_Current[3];

(* 4. 4-Corner Differential Ram Roll Tilt Error (Longitudinal Y-Axis) *)
rTemp4 := ((rVoted_Ram_Pos_FL_mm + rVoted_Ram_Pos_FR_mm) - (rVoted_Ram_Pos_RL_mm + rVoted_Ram_Pos_RR_mm)) * 0.5;
aX_Current[4] := (0.850 * aX_Predicted[4]) + (0.150 * rTemp4); (* Dynamic Tilt_Y [mm] *)
rMeasured_Ram_Tilt_Y_Roll_mm := aX_Current[4];

(* Hypotenuse Magnitude of Dynamic Ram Tilt Vector *)
rMeasured_Ram_Tilt_Magnitude_mm := SQRT((rMeasured_Ram_Tilt_X_Pitch_mm * rMeasured_Ram_Tilt_X_Pitch_mm) +
                                        (rMeasured_Ram_Tilt_Y_Roll_mm * rMeasured_Ram_Tilt_Y_Roll_mm));

(* 5. Main Hydraulic Pressing Cylinder Pressure Fusion *)
rTemp5 := (rVoted_MainCyl_Press_1_bar + rVoted_MainCyl_Press_2_bar + rVoted_MainCyl_Press_3_bar) / 3.0;
aX_Current[5] := (0.880 * aX_Predicted[5]) + (0.120 * rTemp5); (* Effective Main Pressure [bar] *)

(* 6. 4-Corner Dynamic Balancing Differential Pressure Bias *)
rTemp6 := ((rPT_TiltBal_Cyl_FL + rPT_TiltBal_Cyl_RL) - (rPT_TiltBal_Cyl_FR + rPT_TiltBal_Cyl_RR)) * 0.5;
aX_Current[6] := (0.800 * aX_Predicted[6]) + (0.200 * rTemp6); (* Delta P_bal [bar] *)

(* 7. Central Accumulator Header Pressure State *)
aX_Current[8] := (0.920 * aX_Predicted[8]) + (0.080 * rVoted_Accum_Bank_Press_bar); (* P_accum [bar] *)

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SECTION 2.4: INSTANTANEOUS TOTAL FORGING FORCE & RAM LOAD COMPUTATION                                                *)
(* ------------------------------------------------------------------------------------------------------------------ *)
(* Force balance: F_press = (P_main * A_main + Sum(P_bal * A_bal) - Sum(P_pullback * A_pullback) + Mass * g) / 10000 *)
(* P_main in [bar] (1 bar = 0.1 MPa = 100 kN/m2), A_main in [m2], result in [MN] *)
rTemp1 := aX_Current[5] * 0.1 * rMain_Cylinder_Piston_Area_m2; (* Main Rams Force [MN] *)
rTemp2 := (rPT_TiltBal_Cyl_FL + rPT_TiltBal_Cyl_FR + rPT_TiltBal_Cyl_RL + rPT_TiltBal_Cyl_RR) * 0.1 * rTiltBal_Cylinder_Area_m2; (* Bal Rams Force [MN] *)
rTemp3 := (rPT_PullBack_Cyl_L + rPT_PullBack_Cyl_R) * 0.1 * rPullBack_Cylinder_Area_m2; (* Pull-Back Counterforce [MN] *)
rTemp4 := (rRam_Total_Mass_ton * 9.81) / 1000.0; (* Ram Deadweight [MN] *)
rMeasured_Total_Press_Force_MN := rTemp1 + rTemp2 - rTemp3 + rTemp4;
IF rMeasured_Total_Press_Force_MN < 0.0 THEN
    rMeasured_Total_Press_Force_MN := 0.0;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SECTION 2.5: FIRST-PRINCIPLES HOT METAL HENSEL-SPITTEL PLASTIC FLOW STRESS MODEL                                     *)
(* k_f = A0 * exp(-m1 * T) * eps^m2 * eps_dot^m3 * exp(-m4 * eps) [MPa]                                                *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF (aX_Current[1] <= rTarget_Forged_Thickness_mm + rTarget_Pass_Bite_Reduction_mm) AND (ABS(aX_Current[2]) > 1.0) THEN
    (* Ingot is actively undergoing plastic compression *)
    (* Instantaneous compressive true strain rate: eps_dot = |V_ram| / H_instantaneous *)
    IF aX_Current[1] > 50.0 THEN
        rCurrent_True_Strain_Rate_1_s := ABS(aX_Current[2]) / aX_Current[1];
    ELSE
        rCurrent_True_Strain_Rate_1_s := 0.1;
    END_IF;
    IF rCurrent_True_Strain_Rate_1_s < 0.01 THEN
        rCurrent_True_Strain_Rate_1_s := 0.01;
    END_IF;
    (* Incremental plastic strain accumulation *)
    rCurrent_True_Plastic_Strain := rCurrent_True_Plastic_Strain + (rCurrent_True_Strain_Rate_1_s * rCycle_Time_Delta_t_s);
    IF rCurrent_True_Plastic_Strain < 0.05 THEN
        rCurrent_True_Plastic_Strain := 0.05;
    END_IF;

    (* Thermal softening term: exp(-m1 * T_ingot) *)
    rTemp1 := EXP(-rMat_Const_m1_Temp_Sensitivity * (rPyrometer_Ingot_Core_Temp_degC - 20.0));
    (* Strain hardening term: eps^m2 *)
    rTemp2 := EXPT(rCurrent_True_Plastic_Strain, rMat_Const_m2_Strain_Hardening);
    (* Strain rate sensitivity term: eps_dot^m3 *)
    rTemp3 := EXPT(rCurrent_True_Strain_Rate_1_s, rMat_Const_m3_Strain_Rate_Sensitivity);
    (* Dynamic recrystallization softening term: exp(-m4 * eps) *)
    rTemp4 := EXP(-rMat_Const_m4_Strain_Softening * rCurrent_True_Plastic_Strain);

    (* Hensel-Spittel Constitutive Flow Stress Evaluation *)
    rInstantaneous_Flow_Stress_MPa := rMat_Const_A0_MPa * rTemp1 * rTemp2 * rTemp3 * rTemp4;
    IF rInstantaneous_Flow_Stress_MPa < 25.0 THEN
        rInstantaneous_Flow_Stress_MPa := 25.0;
    ELSIF rInstantaneous_Flow_Stress_MPa > 650.0 THEN
        rInstantaneous_Flow_Stress_MPa := 650.0;
    END_IF;
ELSE
    (* Idle or return stroke: relax flow stress to thermal baseline *)
    rCurrent_True_Strain_Rate_1_s := 0.0;
    rCurrent_True_Plastic_Strain := 0.05;
    rInstantaneous_Flow_Stress_MPa := rMat_Const_A0_MPa * EXP(-rMat_Const_m1_Temp_Sensitivity * (rPyrometer_Ingot_Core_Temp_degC - 20.0));
END_IF;
aX_Current[7] := rInstantaneous_Flow_Stress_MPa;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SECTION 2.6: CENTER-OF-PRESSURE ECCENTRIC LOAD OFFSET & OVERTURNING TILT MOMENTS                                     *)
(* M_tilt_X = F_forge * e_y,  M_tilt_Y = F_forge * e_x                                                                  *)
(* ------------------------------------------------------------------------------------------------------------------ *)
(* Corner force approximations based on balancing and main cylinder chamber pressures *)
rTemp1 := rPT_TiltBal_Cyl_FL * 0.1 * rTiltBal_Cylinder_Area_m2; (* FL Force [MN] *)
rTemp2 := rPT_TiltBal_Cyl_FR * 0.1 * rTiltBal_Cylinder_Area_m2; (* FR Force [MN] *)
rTemp3 := rPT_TiltBal_Cyl_RL * 0.1 * rTiltBal_Cylinder_Area_m2; (* RL Force [MN] *)
rTemp4 := rPT_TiltBal_Cyl_RR * 0.1 * rTiltBal_Cylinder_Area_m2; (* RR Force [MN] *)
rTemp5 := rTemp1 + rTemp2 + rTemp3 + rTemp4 + 0.001;

(* Transverse Center-of-Pressure Offset e_x [mm] *)
rCalculated_Eccentricity_X_mm := (((rTemp2 + rTemp4) - (rTemp1 + rTemp3)) / rTemp5) * (rPress_Column_Pitch_X_mm * 0.5);
(* Longitudinal Center-of-Pressure Offset e_y [mm] *)
rCalculated_Eccentricity_Y_mm := (((rTemp3 + rTemp4) - (rTemp1 + rTemp2)) / rTemp5) * (rPress_Column_Pitch_Y_mm * 0.5);

(* Dynamic Overturning Moments on Press Frame and Guide Bushings [kN*m] *)
(* Moment = Force [kN] * Eccentricity [m] *)
rCalculated_Tilt_Moment_X_kNm := (rMeasured_Total_Press_Force_MN * 1000.0) * (rCalculated_Eccentricity_Y_mm / 1000.0);
rCalculated_Tilt_Moment_Y_kNm := (rMeasured_Total_Press_Force_MN * 1000.0) * (rCalculated_Eccentricity_X_mm / 1000.0);

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SECTION 2.7: HYDRAULIC OIL BULK MODULUS COMPRESSIBILITY & COMPRESSIVE STRAIN ENERGY                                  *)
(* Delta_V = V_trapped * (P_main / E_oil),  E_strain = 0.5 * V_trapped * (P_main^2 / E_oil)                             *)
(* ------------------------------------------------------------------------------------------------------------------ *)
(* Volume compression of pressurized oil [m3] *)
rTemp1 := rTotal_Trapped_Oil_Volume_m3 * (aX_Current[5] / rHydraulic_Oil_Bulk_Modulus_bar);
(* Total stored elastic strain energy [kJ] *)
(* E_strain [kJ] = 0.5 * V [m3] * (P [bar] * 100 kPa)^2 / (E_oil [bar] * 100 kPa) = 0.5 * V * P^2 * 100 / E_oil *)
rTemp2 := 0.5 * rTotal_Trapped_Oil_Volume_m3 * (aX_Current[5] * aX_Current[5]) * (100.0 / rHydraulic_Oil_Bulk_Modulus_bar);

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SECTION 2.8: FAST NON-LINEAR ACCUMULATOR DECOMPRESSION SHOCKWAVE MITIGATION ENVELOPE (< 20 ms)                       *)
(* ------------------------------------------------------------------------------------------------------------------ *)
(* High-pressure decompression must bleed stored hydraulic strain energy monotonically without exciting                *)
(* column resonance or destructive acoustic pressure hammer shockwaves in pre-fill and manifold piping.                *)
IF (nFSM_State = 150) OR (nFSM_State = 160) THEN
    nDecompression_Timer_ms := nDecompression_Timer_ms + 5;
    rDecompression_Duration_Measured_ms := DINT_TO_REAL(nDecompression_Timer_ms);
    
    IF nDecompression_Timer_ms <= 5 THEN
        (* Stage 1: Soft-Bleed Pilot Relief (0 to 5 ms) - Bleed initial 20% pressure gradually *)
        rValve_Decompress_Stage1_Pct := 35.0;
        rValve_Decompress_Stage2_Pct := 0.0;
        rValve_Decompress_Stage3_Pct := 0.0;
        rValve_Decompress_Stage4_Dump_Pct := 0.0;
    ELSIF nDecompression_Timer_ms <= 12 THEN
        (* Stage 2: Controlled Throttle Decompression (5 to 12 ms) - Ramp main cartridge spool *)
        rValve_Decompress_Stage1_Pct := 65.0;
        rValve_Decompress_Stage2_Pct := 45.0;
        rValve_Decompress_Stage3_Pct := 15.0;
        rValve_Decompress_Stage4_Dump_Pct := 0.0;
    ELSIF nDecompression_Timer_ms <= 18 THEN
        (* Stage 3: High-Flow Main Decompression (12 to 18 ms) - Full logic valve exhaust *)
        rValve_Decompress_Stage1_Pct := 100.0;
        rValve_Decompress_Stage2_Pct := 85.0;
        rValve_Decompress_Stage3_Pct := 75.0;
        rValve_Decompress_Stage4_Dump_Pct := 30.0;
    ELSE
        (* Stage 4: Final Low-Pressure Flush (> 18 ms) - Tank exhaust open, check residual < 5 bar *)
        rValve_Decompress_Stage1_Pct := 100.0;
        rValve_Decompress_Stage2_Pct := 100.0;
        rValve_Decompress_Stage3_Pct := 100.0;
        rValve_Decompress_Stage4_Dump_Pct := 100.0;
        IF aX_Current[5] < 5.0 THEN
            bDecompression_Complete := TRUE;
        END_IF;
    END_IF;
ELSE
    nDecompression_Timer_ms := 0;
    bDecompression_Complete := FALSE;
    rValve_Decompress_Stage1_Pct := 0.0;
    rValve_Decompress_Stage2_Pct := 0.0;
    rValve_Decompress_Stage3_Pct := 0.0;
    rValve_Decompress_Stage4_Dump_Pct := 0.0;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)                                  *)
(* ==================================================================================================================== *)
(* Unrolled Sequential Quadratic Programming / Projected Gradient Descent (PGD) optimizing hydraulic valve setpoints   *)
(* over an N=8 discrete prediction horizon (Ts = 5.0 ms, Total Preview Horizon = 40.0 ms).                            *)
(* Tracks reference targets for ram elevation Z_ram, eliminates ram dynamic tilt errors (Tilt_X, Tilt_Y -> 0.0 mm),    *)
(* and optimizes fast decompression throttling to prevent pressure hammer shockwaves.                                   *)
(* ==================================================================================================================== *)

(* --- STEP 3.0: INITIALIZE STAGE 0 STATE & WARM-START CONTROL TRAJECTORY --- *)
aX_Traj[0, 1] := aX_Current[1];
aX_Traj[0, 2] := aX_Current[2];
aX_Traj[0, 3] := aX_Current[3];
aX_Traj[0, 4] := aX_Current[4];
aX_Traj[0, 5] := aX_Current[5];
aX_Traj[0, 6] := aX_Current[6];
aX_Traj[0, 7] := aX_Current[7];
aX_Traj[0, 8] := aX_Current[8];

aU_Traj[0, 1] := aU_Current[1]; (* Main Logic Valve Warm-Start *)
aU_Traj[0, 2] := aU_Current[2]; (* Tilt Balancing Servo Warm-Start *)
aU_Traj[0, 3] := aU_Current[3]; (* Fast Decompression Throttle Warm-Start *)
aU_Traj[0, 4] := aU_Current[4]; (* Pull-Back Servo Warm-Start *)
aU_Traj[1, 1] := aU_Current[1]; (* Main Logic Valve Warm-Start *)
aU_Traj[1, 2] := aU_Current[2]; (* Tilt Balancing Servo Warm-Start *)
aU_Traj[1, 3] := aU_Current[3]; (* Fast Decompression Throttle Warm-Start *)
aU_Traj[1, 4] := aU_Current[4]; (* Pull-Back Servo Warm-Start *)
aU_Traj[2, 1] := aU_Current[1]; (* Main Logic Valve Warm-Start *)
aU_Traj[2, 2] := aU_Current[2]; (* Tilt Balancing Servo Warm-Start *)
aU_Traj[2, 3] := aU_Current[3]; (* Fast Decompression Throttle Warm-Start *)
aU_Traj[2, 4] := aU_Current[4]; (* Pull-Back Servo Warm-Start *)
aU_Traj[3, 1] := aU_Current[1]; (* Main Logic Valve Warm-Start *)
aU_Traj[3, 2] := aU_Current[2]; (* Tilt Balancing Servo Warm-Start *)
aU_Traj[3, 3] := aU_Current[3]; (* Fast Decompression Throttle Warm-Start *)
aU_Traj[3, 4] := aU_Current[4]; (* Pull-Back Servo Warm-Start *)
aU_Traj[4, 1] := aU_Current[1]; (* Main Logic Valve Warm-Start *)
aU_Traj[4, 2] := aU_Current[2]; (* Tilt Balancing Servo Warm-Start *)
aU_Traj[4, 3] := aU_Current[3]; (* Fast Decompression Throttle Warm-Start *)
aU_Traj[4, 4] := aU_Current[4]; (* Pull-Back Servo Warm-Start *)
aU_Traj[5, 1] := aU_Current[1]; (* Main Logic Valve Warm-Start *)
aU_Traj[5, 2] := aU_Current[2]; (* Tilt Balancing Servo Warm-Start *)
aU_Traj[5, 3] := aU_Current[3]; (* Fast Decompression Throttle Warm-Start *)
aU_Traj[5, 4] := aU_Current[4]; (* Pull-Back Servo Warm-Start *)
aU_Traj[6, 1] := aU_Current[1]; (* Main Logic Valve Warm-Start *)
aU_Traj[6, 2] := aU_Current[2]; (* Tilt Balancing Servo Warm-Start *)
aU_Traj[6, 3] := aU_Current[3]; (* Fast Decompression Throttle Warm-Start *)
aU_Traj[6, 4] := aU_Current[4]; (* Pull-Back Servo Warm-Start *)
aU_Traj[7, 1] := aU_Current[1]; (* Main Logic Valve Warm-Start *)
aU_Traj[7, 2] := aU_Current[2]; (* Tilt Balancing Servo Warm-Start *)
aU_Traj[7, 3] := aU_Current[3]; (* Fast Decompression Throttle Warm-Start *)
aU_Traj[7, 4] := aU_Current[4]; (* Pull-Back Servo Warm-Start *)

(* ==================================================================================================================== *)
(* MPC REAL-TIME ITERATION (RTI) SWEEP 1: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8                        *)
(* ==================================================================================================================== *)

(* --- STEP 1.1: FORWARD STATE TRAJECTORY PROPAGATION (k = 0 TO 7) --- *)
(* Horizon Prediction Stage k = 0 -> State Vector x[1] *)
aX_Traj[1, 1] := ((mA_Matrix[1, 1] * aX_Traj[0, 1]) + (mA_Matrix[1, 2] * aX_Traj[0, 2]) + (mA_Matrix[1, 3] * aX_Traj[0, 3]) + (mA_Matrix[1, 4] * aX_Traj[0, 4]) + (mA_Matrix[1, 5] * aX_Traj[0, 5]) + (mA_Matrix[1, 6] * aX_Traj[0, 6]) + (mA_Matrix[1, 7] * aX_Traj[0, 7]) + (mA_Matrix[1, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[0, 1]) + (mB_Matrix[1, 2] * aU_Traj[0, 2]) + (mB_Matrix[1, 3] * aU_Traj[0, 3]) + (mB_Matrix[1, 4] * aU_Traj[0, 4]));
aX_Traj[1, 2] := ((mA_Matrix[2, 1] * aX_Traj[0, 1]) + (mA_Matrix[2, 2] * aX_Traj[0, 2]) + (mA_Matrix[2, 3] * aX_Traj[0, 3]) + (mA_Matrix[2, 4] * aX_Traj[0, 4]) + (mA_Matrix[2, 5] * aX_Traj[0, 5]) + (mA_Matrix[2, 6] * aX_Traj[0, 6]) + (mA_Matrix[2, 7] * aX_Traj[0, 7]) + (mA_Matrix[2, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[0, 1]) + (mB_Matrix[2, 2] * aU_Traj[0, 2]) + (mB_Matrix[2, 3] * aU_Traj[0, 3]) + (mB_Matrix[2, 4] * aU_Traj[0, 4]));
aX_Traj[1, 3] := ((mA_Matrix[3, 1] * aX_Traj[0, 1]) + (mA_Matrix[3, 2] * aX_Traj[0, 2]) + (mA_Matrix[3, 3] * aX_Traj[0, 3]) + (mA_Matrix[3, 4] * aX_Traj[0, 4]) + (mA_Matrix[3, 5] * aX_Traj[0, 5]) + (mA_Matrix[3, 6] * aX_Traj[0, 6]) + (mA_Matrix[3, 7] * aX_Traj[0, 7]) + (mA_Matrix[3, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[0, 1]) + (mB_Matrix[3, 2] * aU_Traj[0, 2]) + (mB_Matrix[3, 3] * aU_Traj[0, 3]) + (mB_Matrix[3, 4] * aU_Traj[0, 4]));
aX_Traj[1, 4] := ((mA_Matrix[4, 1] * aX_Traj[0, 1]) + (mA_Matrix[4, 2] * aX_Traj[0, 2]) + (mA_Matrix[4, 3] * aX_Traj[0, 3]) + (mA_Matrix[4, 4] * aX_Traj[0, 4]) + (mA_Matrix[4, 5] * aX_Traj[0, 5]) + (mA_Matrix[4, 6] * aX_Traj[0, 6]) + (mA_Matrix[4, 7] * aX_Traj[0, 7]) + (mA_Matrix[4, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[0, 1]) + (mB_Matrix[4, 2] * aU_Traj[0, 2]) + (mB_Matrix[4, 3] * aU_Traj[0, 3]) + (mB_Matrix[4, 4] * aU_Traj[0, 4]));
aX_Traj[1, 5] := ((mA_Matrix[5, 1] * aX_Traj[0, 1]) + (mA_Matrix[5, 2] * aX_Traj[0, 2]) + (mA_Matrix[5, 3] * aX_Traj[0, 3]) + (mA_Matrix[5, 4] * aX_Traj[0, 4]) + (mA_Matrix[5, 5] * aX_Traj[0, 5]) + (mA_Matrix[5, 6] * aX_Traj[0, 6]) + (mA_Matrix[5, 7] * aX_Traj[0, 7]) + (mA_Matrix[5, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[0, 1]) + (mB_Matrix[5, 2] * aU_Traj[0, 2]) + (mB_Matrix[5, 3] * aU_Traj[0, 3]) + (mB_Matrix[5, 4] * aU_Traj[0, 4]));
aX_Traj[1, 6] := ((mA_Matrix[6, 1] * aX_Traj[0, 1]) + (mA_Matrix[6, 2] * aX_Traj[0, 2]) + (mA_Matrix[6, 3] * aX_Traj[0, 3]) + (mA_Matrix[6, 4] * aX_Traj[0, 4]) + (mA_Matrix[6, 5] * aX_Traj[0, 5]) + (mA_Matrix[6, 6] * aX_Traj[0, 6]) + (mA_Matrix[6, 7] * aX_Traj[0, 7]) + (mA_Matrix[6, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[0, 1]) + (mB_Matrix[6, 2] * aU_Traj[0, 2]) + (mB_Matrix[6, 3] * aU_Traj[0, 3]) + (mB_Matrix[6, 4] * aU_Traj[0, 4]));
aX_Traj[1, 7] := ((mA_Matrix[7, 1] * aX_Traj[0, 1]) + (mA_Matrix[7, 2] * aX_Traj[0, 2]) + (mA_Matrix[7, 3] * aX_Traj[0, 3]) + (mA_Matrix[7, 4] * aX_Traj[0, 4]) + (mA_Matrix[7, 5] * aX_Traj[0, 5]) + (mA_Matrix[7, 6] * aX_Traj[0, 6]) + (mA_Matrix[7, 7] * aX_Traj[0, 7]) + (mA_Matrix[7, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[0, 1]) + (mB_Matrix[7, 2] * aU_Traj[0, 2]) + (mB_Matrix[7, 3] * aU_Traj[0, 3]) + (mB_Matrix[7, 4] * aU_Traj[0, 4]));
aX_Traj[1, 8] := ((mA_Matrix[8, 1] * aX_Traj[0, 1]) + (mA_Matrix[8, 2] * aX_Traj[0, 2]) + (mA_Matrix[8, 3] * aX_Traj[0, 3]) + (mA_Matrix[8, 4] * aX_Traj[0, 4]) + (mA_Matrix[8, 5] * aX_Traj[0, 5]) + (mA_Matrix[8, 6] * aX_Traj[0, 6]) + (mA_Matrix[8, 7] * aX_Traj[0, 7]) + (mA_Matrix[8, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[0, 1]) + (mB_Matrix[8, 2] * aU_Traj[0, 2]) + (mB_Matrix[8, 3] * aU_Traj[0, 3]) + (mB_Matrix[8, 4] * aU_Traj[0, 4]));

(* Horizon Prediction Stage k = 1 -> State Vector x[2] *)
aX_Traj[2, 1] := ((mA_Matrix[1, 1] * aX_Traj[1, 1]) + (mA_Matrix[1, 2] * aX_Traj[1, 2]) + (mA_Matrix[1, 3] * aX_Traj[1, 3]) + (mA_Matrix[1, 4] * aX_Traj[1, 4]) + (mA_Matrix[1, 5] * aX_Traj[1, 5]) + (mA_Matrix[1, 6] * aX_Traj[1, 6]) + (mA_Matrix[1, 7] * aX_Traj[1, 7]) + (mA_Matrix[1, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[1, 1]) + (mB_Matrix[1, 2] * aU_Traj[1, 2]) + (mB_Matrix[1, 3] * aU_Traj[1, 3]) + (mB_Matrix[1, 4] * aU_Traj[1, 4]));
aX_Traj[2, 2] := ((mA_Matrix[2, 1] * aX_Traj[1, 1]) + (mA_Matrix[2, 2] * aX_Traj[1, 2]) + (mA_Matrix[2, 3] * aX_Traj[1, 3]) + (mA_Matrix[2, 4] * aX_Traj[1, 4]) + (mA_Matrix[2, 5] * aX_Traj[1, 5]) + (mA_Matrix[2, 6] * aX_Traj[1, 6]) + (mA_Matrix[2, 7] * aX_Traj[1, 7]) + (mA_Matrix[2, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[1, 1]) + (mB_Matrix[2, 2] * aU_Traj[1, 2]) + (mB_Matrix[2, 3] * aU_Traj[1, 3]) + (mB_Matrix[2, 4] * aU_Traj[1, 4]));
aX_Traj[2, 3] := ((mA_Matrix[3, 1] * aX_Traj[1, 1]) + (mA_Matrix[3, 2] * aX_Traj[1, 2]) + (mA_Matrix[3, 3] * aX_Traj[1, 3]) + (mA_Matrix[3, 4] * aX_Traj[1, 4]) + (mA_Matrix[3, 5] * aX_Traj[1, 5]) + (mA_Matrix[3, 6] * aX_Traj[1, 6]) + (mA_Matrix[3, 7] * aX_Traj[1, 7]) + (mA_Matrix[3, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[1, 1]) + (mB_Matrix[3, 2] * aU_Traj[1, 2]) + (mB_Matrix[3, 3] * aU_Traj[1, 3]) + (mB_Matrix[3, 4] * aU_Traj[1, 4]));
aX_Traj[2, 4] := ((mA_Matrix[4, 1] * aX_Traj[1, 1]) + (mA_Matrix[4, 2] * aX_Traj[1, 2]) + (mA_Matrix[4, 3] * aX_Traj[1, 3]) + (mA_Matrix[4, 4] * aX_Traj[1, 4]) + (mA_Matrix[4, 5] * aX_Traj[1, 5]) + (mA_Matrix[4, 6] * aX_Traj[1, 6]) + (mA_Matrix[4, 7] * aX_Traj[1, 7]) + (mA_Matrix[4, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[1, 1]) + (mB_Matrix[4, 2] * aU_Traj[1, 2]) + (mB_Matrix[4, 3] * aU_Traj[1, 3]) + (mB_Matrix[4, 4] * aU_Traj[1, 4]));
aX_Traj[2, 5] := ((mA_Matrix[5, 1] * aX_Traj[1, 1]) + (mA_Matrix[5, 2] * aX_Traj[1, 2]) + (mA_Matrix[5, 3] * aX_Traj[1, 3]) + (mA_Matrix[5, 4] * aX_Traj[1, 4]) + (mA_Matrix[5, 5] * aX_Traj[1, 5]) + (mA_Matrix[5, 6] * aX_Traj[1, 6]) + (mA_Matrix[5, 7] * aX_Traj[1, 7]) + (mA_Matrix[5, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[1, 1]) + (mB_Matrix[5, 2] * aU_Traj[1, 2]) + (mB_Matrix[5, 3] * aU_Traj[1, 3]) + (mB_Matrix[5, 4] * aU_Traj[1, 4]));
aX_Traj[2, 6] := ((mA_Matrix[6, 1] * aX_Traj[1, 1]) + (mA_Matrix[6, 2] * aX_Traj[1, 2]) + (mA_Matrix[6, 3] * aX_Traj[1, 3]) + (mA_Matrix[6, 4] * aX_Traj[1, 4]) + (mA_Matrix[6, 5] * aX_Traj[1, 5]) + (mA_Matrix[6, 6] * aX_Traj[1, 6]) + (mA_Matrix[6, 7] * aX_Traj[1, 7]) + (mA_Matrix[6, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[1, 1]) + (mB_Matrix[6, 2] * aU_Traj[1, 2]) + (mB_Matrix[6, 3] * aU_Traj[1, 3]) + (mB_Matrix[6, 4] * aU_Traj[1, 4]));
aX_Traj[2, 7] := ((mA_Matrix[7, 1] * aX_Traj[1, 1]) + (mA_Matrix[7, 2] * aX_Traj[1, 2]) + (mA_Matrix[7, 3] * aX_Traj[1, 3]) + (mA_Matrix[7, 4] * aX_Traj[1, 4]) + (mA_Matrix[7, 5] * aX_Traj[1, 5]) + (mA_Matrix[7, 6] * aX_Traj[1, 6]) + (mA_Matrix[7, 7] * aX_Traj[1, 7]) + (mA_Matrix[7, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[1, 1]) + (mB_Matrix[7, 2] * aU_Traj[1, 2]) + (mB_Matrix[7, 3] * aU_Traj[1, 3]) + (mB_Matrix[7, 4] * aU_Traj[1, 4]));
aX_Traj[2, 8] := ((mA_Matrix[8, 1] * aX_Traj[1, 1]) + (mA_Matrix[8, 2] * aX_Traj[1, 2]) + (mA_Matrix[8, 3] * aX_Traj[1, 3]) + (mA_Matrix[8, 4] * aX_Traj[1, 4]) + (mA_Matrix[8, 5] * aX_Traj[1, 5]) + (mA_Matrix[8, 6] * aX_Traj[1, 6]) + (mA_Matrix[8, 7] * aX_Traj[1, 7]) + (mA_Matrix[8, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[1, 1]) + (mB_Matrix[8, 2] * aU_Traj[1, 2]) + (mB_Matrix[8, 3] * aU_Traj[1, 3]) + (mB_Matrix[8, 4] * aU_Traj[1, 4]));

(* Horizon Prediction Stage k = 2 -> State Vector x[3] *)
aX_Traj[3, 1] := ((mA_Matrix[1, 1] * aX_Traj[2, 1]) + (mA_Matrix[1, 2] * aX_Traj[2, 2]) + (mA_Matrix[1, 3] * aX_Traj[2, 3]) + (mA_Matrix[1, 4] * aX_Traj[2, 4]) + (mA_Matrix[1, 5] * aX_Traj[2, 5]) + (mA_Matrix[1, 6] * aX_Traj[2, 6]) + (mA_Matrix[1, 7] * aX_Traj[2, 7]) + (mA_Matrix[1, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[2, 1]) + (mB_Matrix[1, 2] * aU_Traj[2, 2]) + (mB_Matrix[1, 3] * aU_Traj[2, 3]) + (mB_Matrix[1, 4] * aU_Traj[2, 4]));
aX_Traj[3, 2] := ((mA_Matrix[2, 1] * aX_Traj[2, 1]) + (mA_Matrix[2, 2] * aX_Traj[2, 2]) + (mA_Matrix[2, 3] * aX_Traj[2, 3]) + (mA_Matrix[2, 4] * aX_Traj[2, 4]) + (mA_Matrix[2, 5] * aX_Traj[2, 5]) + (mA_Matrix[2, 6] * aX_Traj[2, 6]) + (mA_Matrix[2, 7] * aX_Traj[2, 7]) + (mA_Matrix[2, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[2, 1]) + (mB_Matrix[2, 2] * aU_Traj[2, 2]) + (mB_Matrix[2, 3] * aU_Traj[2, 3]) + (mB_Matrix[2, 4] * aU_Traj[2, 4]));
aX_Traj[3, 3] := ((mA_Matrix[3, 1] * aX_Traj[2, 1]) + (mA_Matrix[3, 2] * aX_Traj[2, 2]) + (mA_Matrix[3, 3] * aX_Traj[2, 3]) + (mA_Matrix[3, 4] * aX_Traj[2, 4]) + (mA_Matrix[3, 5] * aX_Traj[2, 5]) + (mA_Matrix[3, 6] * aX_Traj[2, 6]) + (mA_Matrix[3, 7] * aX_Traj[2, 7]) + (mA_Matrix[3, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[2, 1]) + (mB_Matrix[3, 2] * aU_Traj[2, 2]) + (mB_Matrix[3, 3] * aU_Traj[2, 3]) + (mB_Matrix[3, 4] * aU_Traj[2, 4]));
aX_Traj[3, 4] := ((mA_Matrix[4, 1] * aX_Traj[2, 1]) + (mA_Matrix[4, 2] * aX_Traj[2, 2]) + (mA_Matrix[4, 3] * aX_Traj[2, 3]) + (mA_Matrix[4, 4] * aX_Traj[2, 4]) + (mA_Matrix[4, 5] * aX_Traj[2, 5]) + (mA_Matrix[4, 6] * aX_Traj[2, 6]) + (mA_Matrix[4, 7] * aX_Traj[2, 7]) + (mA_Matrix[4, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[2, 1]) + (mB_Matrix[4, 2] * aU_Traj[2, 2]) + (mB_Matrix[4, 3] * aU_Traj[2, 3]) + (mB_Matrix[4, 4] * aU_Traj[2, 4]));
aX_Traj[3, 5] := ((mA_Matrix[5, 1] * aX_Traj[2, 1]) + (mA_Matrix[5, 2] * aX_Traj[2, 2]) + (mA_Matrix[5, 3] * aX_Traj[2, 3]) + (mA_Matrix[5, 4] * aX_Traj[2, 4]) + (mA_Matrix[5, 5] * aX_Traj[2, 5]) + (mA_Matrix[5, 6] * aX_Traj[2, 6]) + (mA_Matrix[5, 7] * aX_Traj[2, 7]) + (mA_Matrix[5, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[2, 1]) + (mB_Matrix[5, 2] * aU_Traj[2, 2]) + (mB_Matrix[5, 3] * aU_Traj[2, 3]) + (mB_Matrix[5, 4] * aU_Traj[2, 4]));
aX_Traj[3, 6] := ((mA_Matrix[6, 1] * aX_Traj[2, 1]) + (mA_Matrix[6, 2] * aX_Traj[2, 2]) + (mA_Matrix[6, 3] * aX_Traj[2, 3]) + (mA_Matrix[6, 4] * aX_Traj[2, 4]) + (mA_Matrix[6, 5] * aX_Traj[2, 5]) + (mA_Matrix[6, 6] * aX_Traj[2, 6]) + (mA_Matrix[6, 7] * aX_Traj[2, 7]) + (mA_Matrix[6, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[2, 1]) + (mB_Matrix[6, 2] * aU_Traj[2, 2]) + (mB_Matrix[6, 3] * aU_Traj[2, 3]) + (mB_Matrix[6, 4] * aU_Traj[2, 4]));
aX_Traj[3, 7] := ((mA_Matrix[7, 1] * aX_Traj[2, 1]) + (mA_Matrix[7, 2] * aX_Traj[2, 2]) + (mA_Matrix[7, 3] * aX_Traj[2, 3]) + (mA_Matrix[7, 4] * aX_Traj[2, 4]) + (mA_Matrix[7, 5] * aX_Traj[2, 5]) + (mA_Matrix[7, 6] * aX_Traj[2, 6]) + (mA_Matrix[7, 7] * aX_Traj[2, 7]) + (mA_Matrix[7, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[2, 1]) + (mB_Matrix[7, 2] * aU_Traj[2, 2]) + (mB_Matrix[7, 3] * aU_Traj[2, 3]) + (mB_Matrix[7, 4] * aU_Traj[2, 4]));
aX_Traj[3, 8] := ((mA_Matrix[8, 1] * aX_Traj[2, 1]) + (mA_Matrix[8, 2] * aX_Traj[2, 2]) + (mA_Matrix[8, 3] * aX_Traj[2, 3]) + (mA_Matrix[8, 4] * aX_Traj[2, 4]) + (mA_Matrix[8, 5] * aX_Traj[2, 5]) + (mA_Matrix[8, 6] * aX_Traj[2, 6]) + (mA_Matrix[8, 7] * aX_Traj[2, 7]) + (mA_Matrix[8, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[2, 1]) + (mB_Matrix[8, 2] * aU_Traj[2, 2]) + (mB_Matrix[8, 3] * aU_Traj[2, 3]) + (mB_Matrix[8, 4] * aU_Traj[2, 4]));

(* Horizon Prediction Stage k = 3 -> State Vector x[4] *)
aX_Traj[4, 1] := ((mA_Matrix[1, 1] * aX_Traj[3, 1]) + (mA_Matrix[1, 2] * aX_Traj[3, 2]) + (mA_Matrix[1, 3] * aX_Traj[3, 3]) + (mA_Matrix[1, 4] * aX_Traj[3, 4]) + (mA_Matrix[1, 5] * aX_Traj[3, 5]) + (mA_Matrix[1, 6] * aX_Traj[3, 6]) + (mA_Matrix[1, 7] * aX_Traj[3, 7]) + (mA_Matrix[1, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[3, 1]) + (mB_Matrix[1, 2] * aU_Traj[3, 2]) + (mB_Matrix[1, 3] * aU_Traj[3, 3]) + (mB_Matrix[1, 4] * aU_Traj[3, 4]));
aX_Traj[4, 2] := ((mA_Matrix[2, 1] * aX_Traj[3, 1]) + (mA_Matrix[2, 2] * aX_Traj[3, 2]) + (mA_Matrix[2, 3] * aX_Traj[3, 3]) + (mA_Matrix[2, 4] * aX_Traj[3, 4]) + (mA_Matrix[2, 5] * aX_Traj[3, 5]) + (mA_Matrix[2, 6] * aX_Traj[3, 6]) + (mA_Matrix[2, 7] * aX_Traj[3, 7]) + (mA_Matrix[2, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[3, 1]) + (mB_Matrix[2, 2] * aU_Traj[3, 2]) + (mB_Matrix[2, 3] * aU_Traj[3, 3]) + (mB_Matrix[2, 4] * aU_Traj[3, 4]));
aX_Traj[4, 3] := ((mA_Matrix[3, 1] * aX_Traj[3, 1]) + (mA_Matrix[3, 2] * aX_Traj[3, 2]) + (mA_Matrix[3, 3] * aX_Traj[3, 3]) + (mA_Matrix[3, 4] * aX_Traj[3, 4]) + (mA_Matrix[3, 5] * aX_Traj[3, 5]) + (mA_Matrix[3, 6] * aX_Traj[3, 6]) + (mA_Matrix[3, 7] * aX_Traj[3, 7]) + (mA_Matrix[3, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[3, 1]) + (mB_Matrix[3, 2] * aU_Traj[3, 2]) + (mB_Matrix[3, 3] * aU_Traj[3, 3]) + (mB_Matrix[3, 4] * aU_Traj[3, 4]));
aX_Traj[4, 4] := ((mA_Matrix[4, 1] * aX_Traj[3, 1]) + (mA_Matrix[4, 2] * aX_Traj[3, 2]) + (mA_Matrix[4, 3] * aX_Traj[3, 3]) + (mA_Matrix[4, 4] * aX_Traj[3, 4]) + (mA_Matrix[4, 5] * aX_Traj[3, 5]) + (mA_Matrix[4, 6] * aX_Traj[3, 6]) + (mA_Matrix[4, 7] * aX_Traj[3, 7]) + (mA_Matrix[4, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[3, 1]) + (mB_Matrix[4, 2] * aU_Traj[3, 2]) + (mB_Matrix[4, 3] * aU_Traj[3, 3]) + (mB_Matrix[4, 4] * aU_Traj[3, 4]));
aX_Traj[4, 5] := ((mA_Matrix[5, 1] * aX_Traj[3, 1]) + (mA_Matrix[5, 2] * aX_Traj[3, 2]) + (mA_Matrix[5, 3] * aX_Traj[3, 3]) + (mA_Matrix[5, 4] * aX_Traj[3, 4]) + (mA_Matrix[5, 5] * aX_Traj[3, 5]) + (mA_Matrix[5, 6] * aX_Traj[3, 6]) + (mA_Matrix[5, 7] * aX_Traj[3, 7]) + (mA_Matrix[5, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[3, 1]) + (mB_Matrix[5, 2] * aU_Traj[3, 2]) + (mB_Matrix[5, 3] * aU_Traj[3, 3]) + (mB_Matrix[5, 4] * aU_Traj[3, 4]));
aX_Traj[4, 6] := ((mA_Matrix[6, 1] * aX_Traj[3, 1]) + (mA_Matrix[6, 2] * aX_Traj[3, 2]) + (mA_Matrix[6, 3] * aX_Traj[3, 3]) + (mA_Matrix[6, 4] * aX_Traj[3, 4]) + (mA_Matrix[6, 5] * aX_Traj[3, 5]) + (mA_Matrix[6, 6] * aX_Traj[3, 6]) + (mA_Matrix[6, 7] * aX_Traj[3, 7]) + (mA_Matrix[6, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[3, 1]) + (mB_Matrix[6, 2] * aU_Traj[3, 2]) + (mB_Matrix[6, 3] * aU_Traj[3, 3]) + (mB_Matrix[6, 4] * aU_Traj[3, 4]));
aX_Traj[4, 7] := ((mA_Matrix[7, 1] * aX_Traj[3, 1]) + (mA_Matrix[7, 2] * aX_Traj[3, 2]) + (mA_Matrix[7, 3] * aX_Traj[3, 3]) + (mA_Matrix[7, 4] * aX_Traj[3, 4]) + (mA_Matrix[7, 5] * aX_Traj[3, 5]) + (mA_Matrix[7, 6] * aX_Traj[3, 6]) + (mA_Matrix[7, 7] * aX_Traj[3, 7]) + (mA_Matrix[7, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[3, 1]) + (mB_Matrix[7, 2] * aU_Traj[3, 2]) + (mB_Matrix[7, 3] * aU_Traj[3, 3]) + (mB_Matrix[7, 4] * aU_Traj[3, 4]));
aX_Traj[4, 8] := ((mA_Matrix[8, 1] * aX_Traj[3, 1]) + (mA_Matrix[8, 2] * aX_Traj[3, 2]) + (mA_Matrix[8, 3] * aX_Traj[3, 3]) + (mA_Matrix[8, 4] * aX_Traj[3, 4]) + (mA_Matrix[8, 5] * aX_Traj[3, 5]) + (mA_Matrix[8, 6] * aX_Traj[3, 6]) + (mA_Matrix[8, 7] * aX_Traj[3, 7]) + (mA_Matrix[8, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[3, 1]) + (mB_Matrix[8, 2] * aU_Traj[3, 2]) + (mB_Matrix[8, 3] * aU_Traj[3, 3]) + (mB_Matrix[8, 4] * aU_Traj[3, 4]));

(* Horizon Prediction Stage k = 4 -> State Vector x[5] *)
aX_Traj[5, 1] := ((mA_Matrix[1, 1] * aX_Traj[4, 1]) + (mA_Matrix[1, 2] * aX_Traj[4, 2]) + (mA_Matrix[1, 3] * aX_Traj[4, 3]) + (mA_Matrix[1, 4] * aX_Traj[4, 4]) + (mA_Matrix[1, 5] * aX_Traj[4, 5]) + (mA_Matrix[1, 6] * aX_Traj[4, 6]) + (mA_Matrix[1, 7] * aX_Traj[4, 7]) + (mA_Matrix[1, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[4, 1]) + (mB_Matrix[1, 2] * aU_Traj[4, 2]) + (mB_Matrix[1, 3] * aU_Traj[4, 3]) + (mB_Matrix[1, 4] * aU_Traj[4, 4]));
aX_Traj[5, 2] := ((mA_Matrix[2, 1] * aX_Traj[4, 1]) + (mA_Matrix[2, 2] * aX_Traj[4, 2]) + (mA_Matrix[2, 3] * aX_Traj[4, 3]) + (mA_Matrix[2, 4] * aX_Traj[4, 4]) + (mA_Matrix[2, 5] * aX_Traj[4, 5]) + (mA_Matrix[2, 6] * aX_Traj[4, 6]) + (mA_Matrix[2, 7] * aX_Traj[4, 7]) + (mA_Matrix[2, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[4, 1]) + (mB_Matrix[2, 2] * aU_Traj[4, 2]) + (mB_Matrix[2, 3] * aU_Traj[4, 3]) + (mB_Matrix[2, 4] * aU_Traj[4, 4]));
aX_Traj[5, 3] := ((mA_Matrix[3, 1] * aX_Traj[4, 1]) + (mA_Matrix[3, 2] * aX_Traj[4, 2]) + (mA_Matrix[3, 3] * aX_Traj[4, 3]) + (mA_Matrix[3, 4] * aX_Traj[4, 4]) + (mA_Matrix[3, 5] * aX_Traj[4, 5]) + (mA_Matrix[3, 6] * aX_Traj[4, 6]) + (mA_Matrix[3, 7] * aX_Traj[4, 7]) + (mA_Matrix[3, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[4, 1]) + (mB_Matrix[3, 2] * aU_Traj[4, 2]) + (mB_Matrix[3, 3] * aU_Traj[4, 3]) + (mB_Matrix[3, 4] * aU_Traj[4, 4]));
aX_Traj[5, 4] := ((mA_Matrix[4, 1] * aX_Traj[4, 1]) + (mA_Matrix[4, 2] * aX_Traj[4, 2]) + (mA_Matrix[4, 3] * aX_Traj[4, 3]) + (mA_Matrix[4, 4] * aX_Traj[4, 4]) + (mA_Matrix[4, 5] * aX_Traj[4, 5]) + (mA_Matrix[4, 6] * aX_Traj[4, 6]) + (mA_Matrix[4, 7] * aX_Traj[4, 7]) + (mA_Matrix[4, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[4, 1]) + (mB_Matrix[4, 2] * aU_Traj[4, 2]) + (mB_Matrix[4, 3] * aU_Traj[4, 3]) + (mB_Matrix[4, 4] * aU_Traj[4, 4]));
aX_Traj[5, 5] := ((mA_Matrix[5, 1] * aX_Traj[4, 1]) + (mA_Matrix[5, 2] * aX_Traj[4, 2]) + (mA_Matrix[5, 3] * aX_Traj[4, 3]) + (mA_Matrix[5, 4] * aX_Traj[4, 4]) + (mA_Matrix[5, 5] * aX_Traj[4, 5]) + (mA_Matrix[5, 6] * aX_Traj[4, 6]) + (mA_Matrix[5, 7] * aX_Traj[4, 7]) + (mA_Matrix[5, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[4, 1]) + (mB_Matrix[5, 2] * aU_Traj[4, 2]) + (mB_Matrix[5, 3] * aU_Traj[4, 3]) + (mB_Matrix[5, 4] * aU_Traj[4, 4]));
aX_Traj[5, 6] := ((mA_Matrix[6, 1] * aX_Traj[4, 1]) + (mA_Matrix[6, 2] * aX_Traj[4, 2]) + (mA_Matrix[6, 3] * aX_Traj[4, 3]) + (mA_Matrix[6, 4] * aX_Traj[4, 4]) + (mA_Matrix[6, 5] * aX_Traj[4, 5]) + (mA_Matrix[6, 6] * aX_Traj[4, 6]) + (mA_Matrix[6, 7] * aX_Traj[4, 7]) + (mA_Matrix[6, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[4, 1]) + (mB_Matrix[6, 2] * aU_Traj[4, 2]) + (mB_Matrix[6, 3] * aU_Traj[4, 3]) + (mB_Matrix[6, 4] * aU_Traj[4, 4]));
aX_Traj[5, 7] := ((mA_Matrix[7, 1] * aX_Traj[4, 1]) + (mA_Matrix[7, 2] * aX_Traj[4, 2]) + (mA_Matrix[7, 3] * aX_Traj[4, 3]) + (mA_Matrix[7, 4] * aX_Traj[4, 4]) + (mA_Matrix[7, 5] * aX_Traj[4, 5]) + (mA_Matrix[7, 6] * aX_Traj[4, 6]) + (mA_Matrix[7, 7] * aX_Traj[4, 7]) + (mA_Matrix[7, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[4, 1]) + (mB_Matrix[7, 2] * aU_Traj[4, 2]) + (mB_Matrix[7, 3] * aU_Traj[4, 3]) + (mB_Matrix[7, 4] * aU_Traj[4, 4]));
aX_Traj[5, 8] := ((mA_Matrix[8, 1] * aX_Traj[4, 1]) + (mA_Matrix[8, 2] * aX_Traj[4, 2]) + (mA_Matrix[8, 3] * aX_Traj[4, 3]) + (mA_Matrix[8, 4] * aX_Traj[4, 4]) + (mA_Matrix[8, 5] * aX_Traj[4, 5]) + (mA_Matrix[8, 6] * aX_Traj[4, 6]) + (mA_Matrix[8, 7] * aX_Traj[4, 7]) + (mA_Matrix[8, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[4, 1]) + (mB_Matrix[8, 2] * aU_Traj[4, 2]) + (mB_Matrix[8, 3] * aU_Traj[4, 3]) + (mB_Matrix[8, 4] * aU_Traj[4, 4]));

(* Horizon Prediction Stage k = 5 -> State Vector x[6] *)
aX_Traj[6, 1] := ((mA_Matrix[1, 1] * aX_Traj[5, 1]) + (mA_Matrix[1, 2] * aX_Traj[5, 2]) + (mA_Matrix[1, 3] * aX_Traj[5, 3]) + (mA_Matrix[1, 4] * aX_Traj[5, 4]) + (mA_Matrix[1, 5] * aX_Traj[5, 5]) + (mA_Matrix[1, 6] * aX_Traj[5, 6]) + (mA_Matrix[1, 7] * aX_Traj[5, 7]) + (mA_Matrix[1, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[5, 1]) + (mB_Matrix[1, 2] * aU_Traj[5, 2]) + (mB_Matrix[1, 3] * aU_Traj[5, 3]) + (mB_Matrix[1, 4] * aU_Traj[5, 4]));
aX_Traj[6, 2] := ((mA_Matrix[2, 1] * aX_Traj[5, 1]) + (mA_Matrix[2, 2] * aX_Traj[5, 2]) + (mA_Matrix[2, 3] * aX_Traj[5, 3]) + (mA_Matrix[2, 4] * aX_Traj[5, 4]) + (mA_Matrix[2, 5] * aX_Traj[5, 5]) + (mA_Matrix[2, 6] * aX_Traj[5, 6]) + (mA_Matrix[2, 7] * aX_Traj[5, 7]) + (mA_Matrix[2, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[5, 1]) + (mB_Matrix[2, 2] * aU_Traj[5, 2]) + (mB_Matrix[2, 3] * aU_Traj[5, 3]) + (mB_Matrix[2, 4] * aU_Traj[5, 4]));
aX_Traj[6, 3] := ((mA_Matrix[3, 1] * aX_Traj[5, 1]) + (mA_Matrix[3, 2] * aX_Traj[5, 2]) + (mA_Matrix[3, 3] * aX_Traj[5, 3]) + (mA_Matrix[3, 4] * aX_Traj[5, 4]) + (mA_Matrix[3, 5] * aX_Traj[5, 5]) + (mA_Matrix[3, 6] * aX_Traj[5, 6]) + (mA_Matrix[3, 7] * aX_Traj[5, 7]) + (mA_Matrix[3, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[5, 1]) + (mB_Matrix[3, 2] * aU_Traj[5, 2]) + (mB_Matrix[3, 3] * aU_Traj[5, 3]) + (mB_Matrix[3, 4] * aU_Traj[5, 4]));
aX_Traj[6, 4] := ((mA_Matrix[4, 1] * aX_Traj[5, 1]) + (mA_Matrix[4, 2] * aX_Traj[5, 2]) + (mA_Matrix[4, 3] * aX_Traj[5, 3]) + (mA_Matrix[4, 4] * aX_Traj[5, 4]) + (mA_Matrix[4, 5] * aX_Traj[5, 5]) + (mA_Matrix[4, 6] * aX_Traj[5, 6]) + (mA_Matrix[4, 7] * aX_Traj[5, 7]) + (mA_Matrix[4, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[5, 1]) + (mB_Matrix[4, 2] * aU_Traj[5, 2]) + (mB_Matrix[4, 3] * aU_Traj[5, 3]) + (mB_Matrix[4, 4] * aU_Traj[5, 4]));
aX_Traj[6, 5] := ((mA_Matrix[5, 1] * aX_Traj[5, 1]) + (mA_Matrix[5, 2] * aX_Traj[5, 2]) + (mA_Matrix[5, 3] * aX_Traj[5, 3]) + (mA_Matrix[5, 4] * aX_Traj[5, 4]) + (mA_Matrix[5, 5] * aX_Traj[5, 5]) + (mA_Matrix[5, 6] * aX_Traj[5, 6]) + (mA_Matrix[5, 7] * aX_Traj[5, 7]) + (mA_Matrix[5, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[5, 1]) + (mB_Matrix[5, 2] * aU_Traj[5, 2]) + (mB_Matrix[5, 3] * aU_Traj[5, 3]) + (mB_Matrix[5, 4] * aU_Traj[5, 4]));
aX_Traj[6, 6] := ((mA_Matrix[6, 1] * aX_Traj[5, 1]) + (mA_Matrix[6, 2] * aX_Traj[5, 2]) + (mA_Matrix[6, 3] * aX_Traj[5, 3]) + (mA_Matrix[6, 4] * aX_Traj[5, 4]) + (mA_Matrix[6, 5] * aX_Traj[5, 5]) + (mA_Matrix[6, 6] * aX_Traj[5, 6]) + (mA_Matrix[6, 7] * aX_Traj[5, 7]) + (mA_Matrix[6, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[5, 1]) + (mB_Matrix[6, 2] * aU_Traj[5, 2]) + (mB_Matrix[6, 3] * aU_Traj[5, 3]) + (mB_Matrix[6, 4] * aU_Traj[5, 4]));
aX_Traj[6, 7] := ((mA_Matrix[7, 1] * aX_Traj[5, 1]) + (mA_Matrix[7, 2] * aX_Traj[5, 2]) + (mA_Matrix[7, 3] * aX_Traj[5, 3]) + (mA_Matrix[7, 4] * aX_Traj[5, 4]) + (mA_Matrix[7, 5] * aX_Traj[5, 5]) + (mA_Matrix[7, 6] * aX_Traj[5, 6]) + (mA_Matrix[7, 7] * aX_Traj[5, 7]) + (mA_Matrix[7, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[5, 1]) + (mB_Matrix[7, 2] * aU_Traj[5, 2]) + (mB_Matrix[7, 3] * aU_Traj[5, 3]) + (mB_Matrix[7, 4] * aU_Traj[5, 4]));
aX_Traj[6, 8] := ((mA_Matrix[8, 1] * aX_Traj[5, 1]) + (mA_Matrix[8, 2] * aX_Traj[5, 2]) + (mA_Matrix[8, 3] * aX_Traj[5, 3]) + (mA_Matrix[8, 4] * aX_Traj[5, 4]) + (mA_Matrix[8, 5] * aX_Traj[5, 5]) + (mA_Matrix[8, 6] * aX_Traj[5, 6]) + (mA_Matrix[8, 7] * aX_Traj[5, 7]) + (mA_Matrix[8, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[5, 1]) + (mB_Matrix[8, 2] * aU_Traj[5, 2]) + (mB_Matrix[8, 3] * aU_Traj[5, 3]) + (mB_Matrix[8, 4] * aU_Traj[5, 4]));

(* Horizon Prediction Stage k = 6 -> State Vector x[7] *)
aX_Traj[7, 1] := ((mA_Matrix[1, 1] * aX_Traj[6, 1]) + (mA_Matrix[1, 2] * aX_Traj[6, 2]) + (mA_Matrix[1, 3] * aX_Traj[6, 3]) + (mA_Matrix[1, 4] * aX_Traj[6, 4]) + (mA_Matrix[1, 5] * aX_Traj[6, 5]) + (mA_Matrix[1, 6] * aX_Traj[6, 6]) + (mA_Matrix[1, 7] * aX_Traj[6, 7]) + (mA_Matrix[1, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[6, 1]) + (mB_Matrix[1, 2] * aU_Traj[6, 2]) + (mB_Matrix[1, 3] * aU_Traj[6, 3]) + (mB_Matrix[1, 4] * aU_Traj[6, 4]));
aX_Traj[7, 2] := ((mA_Matrix[2, 1] * aX_Traj[6, 1]) + (mA_Matrix[2, 2] * aX_Traj[6, 2]) + (mA_Matrix[2, 3] * aX_Traj[6, 3]) + (mA_Matrix[2, 4] * aX_Traj[6, 4]) + (mA_Matrix[2, 5] * aX_Traj[6, 5]) + (mA_Matrix[2, 6] * aX_Traj[6, 6]) + (mA_Matrix[2, 7] * aX_Traj[6, 7]) + (mA_Matrix[2, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[6, 1]) + (mB_Matrix[2, 2] * aU_Traj[6, 2]) + (mB_Matrix[2, 3] * aU_Traj[6, 3]) + (mB_Matrix[2, 4] * aU_Traj[6, 4]));
aX_Traj[7, 3] := ((mA_Matrix[3, 1] * aX_Traj[6, 1]) + (mA_Matrix[3, 2] * aX_Traj[6, 2]) + (mA_Matrix[3, 3] * aX_Traj[6, 3]) + (mA_Matrix[3, 4] * aX_Traj[6, 4]) + (mA_Matrix[3, 5] * aX_Traj[6, 5]) + (mA_Matrix[3, 6] * aX_Traj[6, 6]) + (mA_Matrix[3, 7] * aX_Traj[6, 7]) + (mA_Matrix[3, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[6, 1]) + (mB_Matrix[3, 2] * aU_Traj[6, 2]) + (mB_Matrix[3, 3] * aU_Traj[6, 3]) + (mB_Matrix[3, 4] * aU_Traj[6, 4]));
aX_Traj[7, 4] := ((mA_Matrix[4, 1] * aX_Traj[6, 1]) + (mA_Matrix[4, 2] * aX_Traj[6, 2]) + (mA_Matrix[4, 3] * aX_Traj[6, 3]) + (mA_Matrix[4, 4] * aX_Traj[6, 4]) + (mA_Matrix[4, 5] * aX_Traj[6, 5]) + (mA_Matrix[4, 6] * aX_Traj[6, 6]) + (mA_Matrix[4, 7] * aX_Traj[6, 7]) + (mA_Matrix[4, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[6, 1]) + (mB_Matrix[4, 2] * aU_Traj[6, 2]) + (mB_Matrix[4, 3] * aU_Traj[6, 3]) + (mB_Matrix[4, 4] * aU_Traj[6, 4]));
aX_Traj[7, 5] := ((mA_Matrix[5, 1] * aX_Traj[6, 1]) + (mA_Matrix[5, 2] * aX_Traj[6, 2]) + (mA_Matrix[5, 3] * aX_Traj[6, 3]) + (mA_Matrix[5, 4] * aX_Traj[6, 4]) + (mA_Matrix[5, 5] * aX_Traj[6, 5]) + (mA_Matrix[5, 6] * aX_Traj[6, 6]) + (mA_Matrix[5, 7] * aX_Traj[6, 7]) + (mA_Matrix[5, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[6, 1]) + (mB_Matrix[5, 2] * aU_Traj[6, 2]) + (mB_Matrix[5, 3] * aU_Traj[6, 3]) + (mB_Matrix[5, 4] * aU_Traj[6, 4]));
aX_Traj[7, 6] := ((mA_Matrix[6, 1] * aX_Traj[6, 1]) + (mA_Matrix[6, 2] * aX_Traj[6, 2]) + (mA_Matrix[6, 3] * aX_Traj[6, 3]) + (mA_Matrix[6, 4] * aX_Traj[6, 4]) + (mA_Matrix[6, 5] * aX_Traj[6, 5]) + (mA_Matrix[6, 6] * aX_Traj[6, 6]) + (mA_Matrix[6, 7] * aX_Traj[6, 7]) + (mA_Matrix[6, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[6, 1]) + (mB_Matrix[6, 2] * aU_Traj[6, 2]) + (mB_Matrix[6, 3] * aU_Traj[6, 3]) + (mB_Matrix[6, 4] * aU_Traj[6, 4]));
aX_Traj[7, 7] := ((mA_Matrix[7, 1] * aX_Traj[6, 1]) + (mA_Matrix[7, 2] * aX_Traj[6, 2]) + (mA_Matrix[7, 3] * aX_Traj[6, 3]) + (mA_Matrix[7, 4] * aX_Traj[6, 4]) + (mA_Matrix[7, 5] * aX_Traj[6, 5]) + (mA_Matrix[7, 6] * aX_Traj[6, 6]) + (mA_Matrix[7, 7] * aX_Traj[6, 7]) + (mA_Matrix[7, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[6, 1]) + (mB_Matrix[7, 2] * aU_Traj[6, 2]) + (mB_Matrix[7, 3] * aU_Traj[6, 3]) + (mB_Matrix[7, 4] * aU_Traj[6, 4]));
aX_Traj[7, 8] := ((mA_Matrix[8, 1] * aX_Traj[6, 1]) + (mA_Matrix[8, 2] * aX_Traj[6, 2]) + (mA_Matrix[8, 3] * aX_Traj[6, 3]) + (mA_Matrix[8, 4] * aX_Traj[6, 4]) + (mA_Matrix[8, 5] * aX_Traj[6, 5]) + (mA_Matrix[8, 6] * aX_Traj[6, 6]) + (mA_Matrix[8, 7] * aX_Traj[6, 7]) + (mA_Matrix[8, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[6, 1]) + (mB_Matrix[8, 2] * aU_Traj[6, 2]) + (mB_Matrix[8, 3] * aU_Traj[6, 3]) + (mB_Matrix[8, 4] * aU_Traj[6, 4]));

(* Horizon Prediction Stage k = 7 -> State Vector x[8] *)
aX_Traj[8, 1] := ((mA_Matrix[1, 1] * aX_Traj[7, 1]) + (mA_Matrix[1, 2] * aX_Traj[7, 2]) + (mA_Matrix[1, 3] * aX_Traj[7, 3]) + (mA_Matrix[1, 4] * aX_Traj[7, 4]) + (mA_Matrix[1, 5] * aX_Traj[7, 5]) + (mA_Matrix[1, 6] * aX_Traj[7, 6]) + (mA_Matrix[1, 7] * aX_Traj[7, 7]) + (mA_Matrix[1, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[7, 1]) + (mB_Matrix[1, 2] * aU_Traj[7, 2]) + (mB_Matrix[1, 3] * aU_Traj[7, 3]) + (mB_Matrix[1, 4] * aU_Traj[7, 4]));
aX_Traj[8, 2] := ((mA_Matrix[2, 1] * aX_Traj[7, 1]) + (mA_Matrix[2, 2] * aX_Traj[7, 2]) + (mA_Matrix[2, 3] * aX_Traj[7, 3]) + (mA_Matrix[2, 4] * aX_Traj[7, 4]) + (mA_Matrix[2, 5] * aX_Traj[7, 5]) + (mA_Matrix[2, 6] * aX_Traj[7, 6]) + (mA_Matrix[2, 7] * aX_Traj[7, 7]) + (mA_Matrix[2, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[7, 1]) + (mB_Matrix[2, 2] * aU_Traj[7, 2]) + (mB_Matrix[2, 3] * aU_Traj[7, 3]) + (mB_Matrix[2, 4] * aU_Traj[7, 4]));
aX_Traj[8, 3] := ((mA_Matrix[3, 1] * aX_Traj[7, 1]) + (mA_Matrix[3, 2] * aX_Traj[7, 2]) + (mA_Matrix[3, 3] * aX_Traj[7, 3]) + (mA_Matrix[3, 4] * aX_Traj[7, 4]) + (mA_Matrix[3, 5] * aX_Traj[7, 5]) + (mA_Matrix[3, 6] * aX_Traj[7, 6]) + (mA_Matrix[3, 7] * aX_Traj[7, 7]) + (mA_Matrix[3, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[7, 1]) + (mB_Matrix[3, 2] * aU_Traj[7, 2]) + (mB_Matrix[3, 3] * aU_Traj[7, 3]) + (mB_Matrix[3, 4] * aU_Traj[7, 4]));
aX_Traj[8, 4] := ((mA_Matrix[4, 1] * aX_Traj[7, 1]) + (mA_Matrix[4, 2] * aX_Traj[7, 2]) + (mA_Matrix[4, 3] * aX_Traj[7, 3]) + (mA_Matrix[4, 4] * aX_Traj[7, 4]) + (mA_Matrix[4, 5] * aX_Traj[7, 5]) + (mA_Matrix[4, 6] * aX_Traj[7, 6]) + (mA_Matrix[4, 7] * aX_Traj[7, 7]) + (mA_Matrix[4, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[7, 1]) + (mB_Matrix[4, 2] * aU_Traj[7, 2]) + (mB_Matrix[4, 3] * aU_Traj[7, 3]) + (mB_Matrix[4, 4] * aU_Traj[7, 4]));
aX_Traj[8, 5] := ((mA_Matrix[5, 1] * aX_Traj[7, 1]) + (mA_Matrix[5, 2] * aX_Traj[7, 2]) + (mA_Matrix[5, 3] * aX_Traj[7, 3]) + (mA_Matrix[5, 4] * aX_Traj[7, 4]) + (mA_Matrix[5, 5] * aX_Traj[7, 5]) + (mA_Matrix[5, 6] * aX_Traj[7, 6]) + (mA_Matrix[5, 7] * aX_Traj[7, 7]) + (mA_Matrix[5, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[7, 1]) + (mB_Matrix[5, 2] * aU_Traj[7, 2]) + (mB_Matrix[5, 3] * aU_Traj[7, 3]) + (mB_Matrix[5, 4] * aU_Traj[7, 4]));
aX_Traj[8, 6] := ((mA_Matrix[6, 1] * aX_Traj[7, 1]) + (mA_Matrix[6, 2] * aX_Traj[7, 2]) + (mA_Matrix[6, 3] * aX_Traj[7, 3]) + (mA_Matrix[6, 4] * aX_Traj[7, 4]) + (mA_Matrix[6, 5] * aX_Traj[7, 5]) + (mA_Matrix[6, 6] * aX_Traj[7, 6]) + (mA_Matrix[6, 7] * aX_Traj[7, 7]) + (mA_Matrix[6, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[7, 1]) + (mB_Matrix[6, 2] * aU_Traj[7, 2]) + (mB_Matrix[6, 3] * aU_Traj[7, 3]) + (mB_Matrix[6, 4] * aU_Traj[7, 4]));
aX_Traj[8, 7] := ((mA_Matrix[7, 1] * aX_Traj[7, 1]) + (mA_Matrix[7, 2] * aX_Traj[7, 2]) + (mA_Matrix[7, 3] * aX_Traj[7, 3]) + (mA_Matrix[7, 4] * aX_Traj[7, 4]) + (mA_Matrix[7, 5] * aX_Traj[7, 5]) + (mA_Matrix[7, 6] * aX_Traj[7, 6]) + (mA_Matrix[7, 7] * aX_Traj[7, 7]) + (mA_Matrix[7, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[7, 1]) + (mB_Matrix[7, 2] * aU_Traj[7, 2]) + (mB_Matrix[7, 3] * aU_Traj[7, 3]) + (mB_Matrix[7, 4] * aU_Traj[7, 4]));
aX_Traj[8, 8] := ((mA_Matrix[8, 1] * aX_Traj[7, 1]) + (mA_Matrix[8, 2] * aX_Traj[7, 2]) + (mA_Matrix[8, 3] * aX_Traj[7, 3]) + (mA_Matrix[8, 4] * aX_Traj[7, 4]) + (mA_Matrix[8, 5] * aX_Traj[7, 5]) + (mA_Matrix[8, 6] * aX_Traj[7, 6]) + (mA_Matrix[8, 7] * aX_Traj[7, 7]) + (mA_Matrix[8, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[7, 1]) + (mB_Matrix[8, 2] * aU_Traj[7, 2]) + (mB_Matrix[8, 3] * aU_Traj[7, 3]) + (mB_Matrix[8, 4] * aU_Traj[7, 4]));

(* --- STEP 1.2: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda = P * (x_8 - x_ref)) --- *)
aLambda_Costate[8, 1] := ((mP_TerminalWeight[1, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[1, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[1, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[1, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[1, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[1, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[1, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[1, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 2] := ((mP_TerminalWeight[2, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[2, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[2, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[2, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[2, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[2, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[2, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[2, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 3] := ((mP_TerminalWeight[3, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[3, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[3, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[3, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[3, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[3, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[3, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[3, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 4] := ((mP_TerminalWeight[4, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[4, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[4, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[4, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[4, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[4, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[4, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[4, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 5] := ((mP_TerminalWeight[5, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[5, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[5, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[5, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[5, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[5, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[5, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[5, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 6] := ((mP_TerminalWeight[6, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[6, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[6, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[6, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[6, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[6, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[6, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[6, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 7] := ((mP_TerminalWeight[7, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[7, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[7, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[7, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[7, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[7, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[7, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[7, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 8] := ((mP_TerminalWeight[8, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[8, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[8, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[8, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[8, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[8, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[8, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[8, 8] * (aX_Traj[8, 8] - aX_Reference[8])));

(* --- STEP 1.3: BACKWARD ADJOINT COSTATE RECURSION (k = 7 DOWN TO 0) --- *)
(* lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)
(* Adjoint Recursion Stage k = 7: Backward Costate Multiplier lambda[7] *)
aLambda_Costate[7, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[8, 8]));

(* Adjoint Recursion Stage k = 6: Backward Costate Multiplier lambda[6] *)
aLambda_Costate[6, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[7, 8]));

(* Adjoint Recursion Stage k = 5: Backward Costate Multiplier lambda[5] *)
aLambda_Costate[5, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[6, 8]));

(* Adjoint Recursion Stage k = 4: Backward Costate Multiplier lambda[4] *)
aLambda_Costate[4, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[5, 8]));

(* Adjoint Recursion Stage k = 3: Backward Costate Multiplier lambda[3] *)
aLambda_Costate[3, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[4, 8]));

(* Adjoint Recursion Stage k = 2: Backward Costate Multiplier lambda[2] *)
aLambda_Costate[2, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[3, 8]));

(* Adjoint Recursion Stage k = 1: Backward Costate Multiplier lambda[1] *)
aLambda_Costate[1, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[2, 8]));

(* Adjoint Recursion Stage k = 0: Backward Costate Multiplier lambda[0] *)
aLambda_Costate[0, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[1, 8]));

(* --- STEP 1.4: CONTROL COST GRADIENT EVALUATION (k = 0 TO 7) --- *)
(* grad_u[k] = R * (u[k] - u_ref) + B^T * lambda[k+1] *)
(* Control Sensitivity Stage k = 0: Actuator Gradient grad_u[0] *)
aGrad_U[0, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[0, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[1, 8]));
aGrad_U[0, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[0, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[1, 8]));
aGrad_U[0, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[0, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[1, 8]));
aGrad_U[0, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[0, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[1, 8]));

(* Control Sensitivity Stage k = 1: Actuator Gradient grad_u[1] *)
aGrad_U[1, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[1, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[2, 8]));
aGrad_U[1, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[1, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[2, 8]));
aGrad_U[1, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[1, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[2, 8]));
aGrad_U[1, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[1, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[2, 8]));

(* Control Sensitivity Stage k = 2: Actuator Gradient grad_u[2] *)
aGrad_U[2, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[2, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[3, 8]));
aGrad_U[2, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[2, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[3, 8]));
aGrad_U[2, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[2, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[3, 8]));
aGrad_U[2, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[2, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[3, 8]));

(* Control Sensitivity Stage k = 3: Actuator Gradient grad_u[3] *)
aGrad_U[3, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[3, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[4, 8]));
aGrad_U[3, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[3, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[4, 8]));
aGrad_U[3, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[3, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[4, 8]));
aGrad_U[3, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[3, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[4, 8]));

(* Control Sensitivity Stage k = 4: Actuator Gradient grad_u[4] *)
aGrad_U[4, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[4, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[5, 8]));
aGrad_U[4, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[4, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[5, 8]));
aGrad_U[4, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[4, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[5, 8]));
aGrad_U[4, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[4, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[5, 8]));

(* Control Sensitivity Stage k = 5: Actuator Gradient grad_u[5] *)
aGrad_U[5, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[5, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[6, 8]));
aGrad_U[5, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[5, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[6, 8]));
aGrad_U[5, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[5, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[6, 8]));
aGrad_U[5, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[5, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[6, 8]));

(* Control Sensitivity Stage k = 6: Actuator Gradient grad_u[6] *)
aGrad_U[6, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[6, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[7, 8]));
aGrad_U[6, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[6, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[7, 8]));
aGrad_U[6, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[6, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[7, 8]));
aGrad_U[6, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[6, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[7, 8]));

(* Control Sensitivity Stage k = 7: Actuator Gradient grad_u[7] *)
aGrad_U[7, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[7, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[8, 8]));
aGrad_U[7, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[7, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[8, 8]));
aGrad_U[7, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[7, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[8, 8]));
aGrad_U[7, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[7, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[8, 8]));

(* --- STEP 1.5: PROJECTED GRADIENT DESCENT UPDATE & ACTUATOR BOX CLAMPING --- *)
(* Stage k = 0: PGD Step u[0] = u[0] - alpha * grad_u[0] *)
aU_Traj[0, 1] := aU_Traj[0, 1] - (rMPC_AlphaLearningRate * aGrad_U[0, 1]);
IF aU_Traj[0, 1] < 0.0 THEN
    aU_Traj[0, 1] := 0.0;
ELSIF aU_Traj[0, 1] > 100.0 THEN
    aU_Traj[0, 1] := 100.0;
END_IF;

aU_Traj[0, 2] := aU_Traj[0, 2] - (rMPC_AlphaLearningRate * aGrad_U[0, 2]);
IF aU_Traj[0, 2] < -100.0 THEN
    aU_Traj[0, 2] := -100.0;
ELSIF aU_Traj[0, 2] > 100.0 THEN
    aU_Traj[0, 2] := 100.0;
END_IF;

aU_Traj[0, 3] := aU_Traj[0, 3] - (rMPC_AlphaLearningRate * aGrad_U[0, 3]);
IF aU_Traj[0, 3] < 0.0 THEN
    aU_Traj[0, 3] := 0.0;
ELSIF aU_Traj[0, 3] > 100.0 THEN
    aU_Traj[0, 3] := 100.0;
END_IF;

aU_Traj[0, 4] := aU_Traj[0, 4] - (rMPC_AlphaLearningRate * aGrad_U[0, 4]);
IF aU_Traj[0, 4] < 0.0 THEN
    aU_Traj[0, 4] := 0.0;
ELSIF aU_Traj[0, 4] > 100.0 THEN
    aU_Traj[0, 4] := 100.0;
END_IF;

(* Stage k = 1: PGD Step u[1] = u[1] - alpha * grad_u[1] *)
aU_Traj[1, 1] := aU_Traj[1, 1] - (rMPC_AlphaLearningRate * aGrad_U[1, 1]);
IF aU_Traj[1, 1] < 0.0 THEN
    aU_Traj[1, 1] := 0.0;
ELSIF aU_Traj[1, 1] > 100.0 THEN
    aU_Traj[1, 1] := 100.0;
END_IF;

aU_Traj[1, 2] := aU_Traj[1, 2] - (rMPC_AlphaLearningRate * aGrad_U[1, 2]);
IF aU_Traj[1, 2] < -100.0 THEN
    aU_Traj[1, 2] := -100.0;
ELSIF aU_Traj[1, 2] > 100.0 THEN
    aU_Traj[1, 2] := 100.0;
END_IF;

aU_Traj[1, 3] := aU_Traj[1, 3] - (rMPC_AlphaLearningRate * aGrad_U[1, 3]);
IF aU_Traj[1, 3] < 0.0 THEN
    aU_Traj[1, 3] := 0.0;
ELSIF aU_Traj[1, 3] > 100.0 THEN
    aU_Traj[1, 3] := 100.0;
END_IF;

aU_Traj[1, 4] := aU_Traj[1, 4] - (rMPC_AlphaLearningRate * aGrad_U[1, 4]);
IF aU_Traj[1, 4] < 0.0 THEN
    aU_Traj[1, 4] := 0.0;
ELSIF aU_Traj[1, 4] > 100.0 THEN
    aU_Traj[1, 4] := 100.0;
END_IF;

(* Stage k = 2: PGD Step u[2] = u[2] - alpha * grad_u[2] *)
aU_Traj[2, 1] := aU_Traj[2, 1] - (rMPC_AlphaLearningRate * aGrad_U[2, 1]);
IF aU_Traj[2, 1] < 0.0 THEN
    aU_Traj[2, 1] := 0.0;
ELSIF aU_Traj[2, 1] > 100.0 THEN
    aU_Traj[2, 1] := 100.0;
END_IF;

aU_Traj[2, 2] := aU_Traj[2, 2] - (rMPC_AlphaLearningRate * aGrad_U[2, 2]);
IF aU_Traj[2, 2] < -100.0 THEN
    aU_Traj[2, 2] := -100.0;
ELSIF aU_Traj[2, 2] > 100.0 THEN
    aU_Traj[2, 2] := 100.0;
END_IF;

aU_Traj[2, 3] := aU_Traj[2, 3] - (rMPC_AlphaLearningRate * aGrad_U[2, 3]);
IF aU_Traj[2, 3] < 0.0 THEN
    aU_Traj[2, 3] := 0.0;
ELSIF aU_Traj[2, 3] > 100.0 THEN
    aU_Traj[2, 3] := 100.0;
END_IF;

aU_Traj[2, 4] := aU_Traj[2, 4] - (rMPC_AlphaLearningRate * aGrad_U[2, 4]);
IF aU_Traj[2, 4] < 0.0 THEN
    aU_Traj[2, 4] := 0.0;
ELSIF aU_Traj[2, 4] > 100.0 THEN
    aU_Traj[2, 4] := 100.0;
END_IF;

(* Stage k = 3: PGD Step u[3] = u[3] - alpha * grad_u[3] *)
aU_Traj[3, 1] := aU_Traj[3, 1] - (rMPC_AlphaLearningRate * aGrad_U[3, 1]);
IF aU_Traj[3, 1] < 0.0 THEN
    aU_Traj[3, 1] := 0.0;
ELSIF aU_Traj[3, 1] > 100.0 THEN
    aU_Traj[3, 1] := 100.0;
END_IF;

aU_Traj[3, 2] := aU_Traj[3, 2] - (rMPC_AlphaLearningRate * aGrad_U[3, 2]);
IF aU_Traj[3, 2] < -100.0 THEN
    aU_Traj[3, 2] := -100.0;
ELSIF aU_Traj[3, 2] > 100.0 THEN
    aU_Traj[3, 2] := 100.0;
END_IF;

aU_Traj[3, 3] := aU_Traj[3, 3] - (rMPC_AlphaLearningRate * aGrad_U[3, 3]);
IF aU_Traj[3, 3] < 0.0 THEN
    aU_Traj[3, 3] := 0.0;
ELSIF aU_Traj[3, 3] > 100.0 THEN
    aU_Traj[3, 3] := 100.0;
END_IF;

aU_Traj[3, 4] := aU_Traj[3, 4] - (rMPC_AlphaLearningRate * aGrad_U[3, 4]);
IF aU_Traj[3, 4] < 0.0 THEN
    aU_Traj[3, 4] := 0.0;
ELSIF aU_Traj[3, 4] > 100.0 THEN
    aU_Traj[3, 4] := 100.0;
END_IF;

(* Stage k = 4: PGD Step u[4] = u[4] - alpha * grad_u[4] *)
aU_Traj[4, 1] := aU_Traj[4, 1] - (rMPC_AlphaLearningRate * aGrad_U[4, 1]);
IF aU_Traj[4, 1] < 0.0 THEN
    aU_Traj[4, 1] := 0.0;
ELSIF aU_Traj[4, 1] > 100.0 THEN
    aU_Traj[4, 1] := 100.0;
END_IF;

aU_Traj[4, 2] := aU_Traj[4, 2] - (rMPC_AlphaLearningRate * aGrad_U[4, 2]);
IF aU_Traj[4, 2] < -100.0 THEN
    aU_Traj[4, 2] := -100.0;
ELSIF aU_Traj[4, 2] > 100.0 THEN
    aU_Traj[4, 2] := 100.0;
END_IF;

aU_Traj[4, 3] := aU_Traj[4, 3] - (rMPC_AlphaLearningRate * aGrad_U[4, 3]);
IF aU_Traj[4, 3] < 0.0 THEN
    aU_Traj[4, 3] := 0.0;
ELSIF aU_Traj[4, 3] > 100.0 THEN
    aU_Traj[4, 3] := 100.0;
END_IF;

aU_Traj[4, 4] := aU_Traj[4, 4] - (rMPC_AlphaLearningRate * aGrad_U[4, 4]);
IF aU_Traj[4, 4] < 0.0 THEN
    aU_Traj[4, 4] := 0.0;
ELSIF aU_Traj[4, 4] > 100.0 THEN
    aU_Traj[4, 4] := 100.0;
END_IF;

(* Stage k = 5: PGD Step u[5] = u[5] - alpha * grad_u[5] *)
aU_Traj[5, 1] := aU_Traj[5, 1] - (rMPC_AlphaLearningRate * aGrad_U[5, 1]);
IF aU_Traj[5, 1] < 0.0 THEN
    aU_Traj[5, 1] := 0.0;
ELSIF aU_Traj[5, 1] > 100.0 THEN
    aU_Traj[5, 1] := 100.0;
END_IF;

aU_Traj[5, 2] := aU_Traj[5, 2] - (rMPC_AlphaLearningRate * aGrad_U[5, 2]);
IF aU_Traj[5, 2] < -100.0 THEN
    aU_Traj[5, 2] := -100.0;
ELSIF aU_Traj[5, 2] > 100.0 THEN
    aU_Traj[5, 2] := 100.0;
END_IF;

aU_Traj[5, 3] := aU_Traj[5, 3] - (rMPC_AlphaLearningRate * aGrad_U[5, 3]);
IF aU_Traj[5, 3] < 0.0 THEN
    aU_Traj[5, 3] := 0.0;
ELSIF aU_Traj[5, 3] > 100.0 THEN
    aU_Traj[5, 3] := 100.0;
END_IF;

aU_Traj[5, 4] := aU_Traj[5, 4] - (rMPC_AlphaLearningRate * aGrad_U[5, 4]);
IF aU_Traj[5, 4] < 0.0 THEN
    aU_Traj[5, 4] := 0.0;
ELSIF aU_Traj[5, 4] > 100.0 THEN
    aU_Traj[5, 4] := 100.0;
END_IF;

(* Stage k = 6: PGD Step u[6] = u[6] - alpha * grad_u[6] *)
aU_Traj[6, 1] := aU_Traj[6, 1] - (rMPC_AlphaLearningRate * aGrad_U[6, 1]);
IF aU_Traj[6, 1] < 0.0 THEN
    aU_Traj[6, 1] := 0.0;
ELSIF aU_Traj[6, 1] > 100.0 THEN
    aU_Traj[6, 1] := 100.0;
END_IF;

aU_Traj[6, 2] := aU_Traj[6, 2] - (rMPC_AlphaLearningRate * aGrad_U[6, 2]);
IF aU_Traj[6, 2] < -100.0 THEN
    aU_Traj[6, 2] := -100.0;
ELSIF aU_Traj[6, 2] > 100.0 THEN
    aU_Traj[6, 2] := 100.0;
END_IF;

aU_Traj[6, 3] := aU_Traj[6, 3] - (rMPC_AlphaLearningRate * aGrad_U[6, 3]);
IF aU_Traj[6, 3] < 0.0 THEN
    aU_Traj[6, 3] := 0.0;
ELSIF aU_Traj[6, 3] > 100.0 THEN
    aU_Traj[6, 3] := 100.0;
END_IF;

aU_Traj[6, 4] := aU_Traj[6, 4] - (rMPC_AlphaLearningRate * aGrad_U[6, 4]);
IF aU_Traj[6, 4] < 0.0 THEN
    aU_Traj[6, 4] := 0.0;
ELSIF aU_Traj[6, 4] > 100.0 THEN
    aU_Traj[6, 4] := 100.0;
END_IF;

(* Stage k = 7: PGD Step u[7] = u[7] - alpha * grad_u[7] *)
aU_Traj[7, 1] := aU_Traj[7, 1] - (rMPC_AlphaLearningRate * aGrad_U[7, 1]);
IF aU_Traj[7, 1] < 0.0 THEN
    aU_Traj[7, 1] := 0.0;
ELSIF aU_Traj[7, 1] > 100.0 THEN
    aU_Traj[7, 1] := 100.0;
END_IF;

aU_Traj[7, 2] := aU_Traj[7, 2] - (rMPC_AlphaLearningRate * aGrad_U[7, 2]);
IF aU_Traj[7, 2] < -100.0 THEN
    aU_Traj[7, 2] := -100.0;
ELSIF aU_Traj[7, 2] > 100.0 THEN
    aU_Traj[7, 2] := 100.0;
END_IF;

aU_Traj[7, 3] := aU_Traj[7, 3] - (rMPC_AlphaLearningRate * aGrad_U[7, 3]);
IF aU_Traj[7, 3] < 0.0 THEN
    aU_Traj[7, 3] := 0.0;
ELSIF aU_Traj[7, 3] > 100.0 THEN
    aU_Traj[7, 3] := 100.0;
END_IF;

aU_Traj[7, 4] := aU_Traj[7, 4] - (rMPC_AlphaLearningRate * aGrad_U[7, 4]);
IF aU_Traj[7, 4] < 0.0 THEN
    aU_Traj[7, 4] := 0.0;
ELSIF aU_Traj[7, 4] > 100.0 THEN
    aU_Traj[7, 4] := 100.0;
END_IF;


(* ==================================================================================================================== *)
(* MPC REAL-TIME ITERATION (RTI) SWEEP 2: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8                        *)
(* ==================================================================================================================== *)

(* --- STEP 2.1: FORWARD STATE TRAJECTORY PROPAGATION (k = 0 TO 7) --- *)
(* Horizon Prediction Stage k = 0 -> State Vector x[1] *)
aX_Traj[1, 1] := ((mA_Matrix[1, 1] * aX_Traj[0, 1]) + (mA_Matrix[1, 2] * aX_Traj[0, 2]) + (mA_Matrix[1, 3] * aX_Traj[0, 3]) + (mA_Matrix[1, 4] * aX_Traj[0, 4]) + (mA_Matrix[1, 5] * aX_Traj[0, 5]) + (mA_Matrix[1, 6] * aX_Traj[0, 6]) + (mA_Matrix[1, 7] * aX_Traj[0, 7]) + (mA_Matrix[1, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[0, 1]) + (mB_Matrix[1, 2] * aU_Traj[0, 2]) + (mB_Matrix[1, 3] * aU_Traj[0, 3]) + (mB_Matrix[1, 4] * aU_Traj[0, 4]));
aX_Traj[1, 2] := ((mA_Matrix[2, 1] * aX_Traj[0, 1]) + (mA_Matrix[2, 2] * aX_Traj[0, 2]) + (mA_Matrix[2, 3] * aX_Traj[0, 3]) + (mA_Matrix[2, 4] * aX_Traj[0, 4]) + (mA_Matrix[2, 5] * aX_Traj[0, 5]) + (mA_Matrix[2, 6] * aX_Traj[0, 6]) + (mA_Matrix[2, 7] * aX_Traj[0, 7]) + (mA_Matrix[2, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[0, 1]) + (mB_Matrix[2, 2] * aU_Traj[0, 2]) + (mB_Matrix[2, 3] * aU_Traj[0, 3]) + (mB_Matrix[2, 4] * aU_Traj[0, 4]));
aX_Traj[1, 3] := ((mA_Matrix[3, 1] * aX_Traj[0, 1]) + (mA_Matrix[3, 2] * aX_Traj[0, 2]) + (mA_Matrix[3, 3] * aX_Traj[0, 3]) + (mA_Matrix[3, 4] * aX_Traj[0, 4]) + (mA_Matrix[3, 5] * aX_Traj[0, 5]) + (mA_Matrix[3, 6] * aX_Traj[0, 6]) + (mA_Matrix[3, 7] * aX_Traj[0, 7]) + (mA_Matrix[3, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[0, 1]) + (mB_Matrix[3, 2] * aU_Traj[0, 2]) + (mB_Matrix[3, 3] * aU_Traj[0, 3]) + (mB_Matrix[3, 4] * aU_Traj[0, 4]));
aX_Traj[1, 4] := ((mA_Matrix[4, 1] * aX_Traj[0, 1]) + (mA_Matrix[4, 2] * aX_Traj[0, 2]) + (mA_Matrix[4, 3] * aX_Traj[0, 3]) + (mA_Matrix[4, 4] * aX_Traj[0, 4]) + (mA_Matrix[4, 5] * aX_Traj[0, 5]) + (mA_Matrix[4, 6] * aX_Traj[0, 6]) + (mA_Matrix[4, 7] * aX_Traj[0, 7]) + (mA_Matrix[4, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[0, 1]) + (mB_Matrix[4, 2] * aU_Traj[0, 2]) + (mB_Matrix[4, 3] * aU_Traj[0, 3]) + (mB_Matrix[4, 4] * aU_Traj[0, 4]));
aX_Traj[1, 5] := ((mA_Matrix[5, 1] * aX_Traj[0, 1]) + (mA_Matrix[5, 2] * aX_Traj[0, 2]) + (mA_Matrix[5, 3] * aX_Traj[0, 3]) + (mA_Matrix[5, 4] * aX_Traj[0, 4]) + (mA_Matrix[5, 5] * aX_Traj[0, 5]) + (mA_Matrix[5, 6] * aX_Traj[0, 6]) + (mA_Matrix[5, 7] * aX_Traj[0, 7]) + (mA_Matrix[5, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[0, 1]) + (mB_Matrix[5, 2] * aU_Traj[0, 2]) + (mB_Matrix[5, 3] * aU_Traj[0, 3]) + (mB_Matrix[5, 4] * aU_Traj[0, 4]));
aX_Traj[1, 6] := ((mA_Matrix[6, 1] * aX_Traj[0, 1]) + (mA_Matrix[6, 2] * aX_Traj[0, 2]) + (mA_Matrix[6, 3] * aX_Traj[0, 3]) + (mA_Matrix[6, 4] * aX_Traj[0, 4]) + (mA_Matrix[6, 5] * aX_Traj[0, 5]) + (mA_Matrix[6, 6] * aX_Traj[0, 6]) + (mA_Matrix[6, 7] * aX_Traj[0, 7]) + (mA_Matrix[6, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[0, 1]) + (mB_Matrix[6, 2] * aU_Traj[0, 2]) + (mB_Matrix[6, 3] * aU_Traj[0, 3]) + (mB_Matrix[6, 4] * aU_Traj[0, 4]));
aX_Traj[1, 7] := ((mA_Matrix[7, 1] * aX_Traj[0, 1]) + (mA_Matrix[7, 2] * aX_Traj[0, 2]) + (mA_Matrix[7, 3] * aX_Traj[0, 3]) + (mA_Matrix[7, 4] * aX_Traj[0, 4]) + (mA_Matrix[7, 5] * aX_Traj[0, 5]) + (mA_Matrix[7, 6] * aX_Traj[0, 6]) + (mA_Matrix[7, 7] * aX_Traj[0, 7]) + (mA_Matrix[7, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[0, 1]) + (mB_Matrix[7, 2] * aU_Traj[0, 2]) + (mB_Matrix[7, 3] * aU_Traj[0, 3]) + (mB_Matrix[7, 4] * aU_Traj[0, 4]));
aX_Traj[1, 8] := ((mA_Matrix[8, 1] * aX_Traj[0, 1]) + (mA_Matrix[8, 2] * aX_Traj[0, 2]) + (mA_Matrix[8, 3] * aX_Traj[0, 3]) + (mA_Matrix[8, 4] * aX_Traj[0, 4]) + (mA_Matrix[8, 5] * aX_Traj[0, 5]) + (mA_Matrix[8, 6] * aX_Traj[0, 6]) + (mA_Matrix[8, 7] * aX_Traj[0, 7]) + (mA_Matrix[8, 8] * aX_Traj[0, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[0, 1]) + (mB_Matrix[8, 2] * aU_Traj[0, 2]) + (mB_Matrix[8, 3] * aU_Traj[0, 3]) + (mB_Matrix[8, 4] * aU_Traj[0, 4]));

(* Horizon Prediction Stage k = 1 -> State Vector x[2] *)
aX_Traj[2, 1] := ((mA_Matrix[1, 1] * aX_Traj[1, 1]) + (mA_Matrix[1, 2] * aX_Traj[1, 2]) + (mA_Matrix[1, 3] * aX_Traj[1, 3]) + (mA_Matrix[1, 4] * aX_Traj[1, 4]) + (mA_Matrix[1, 5] * aX_Traj[1, 5]) + (mA_Matrix[1, 6] * aX_Traj[1, 6]) + (mA_Matrix[1, 7] * aX_Traj[1, 7]) + (mA_Matrix[1, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[1, 1]) + (mB_Matrix[1, 2] * aU_Traj[1, 2]) + (mB_Matrix[1, 3] * aU_Traj[1, 3]) + (mB_Matrix[1, 4] * aU_Traj[1, 4]));
aX_Traj[2, 2] := ((mA_Matrix[2, 1] * aX_Traj[1, 1]) + (mA_Matrix[2, 2] * aX_Traj[1, 2]) + (mA_Matrix[2, 3] * aX_Traj[1, 3]) + (mA_Matrix[2, 4] * aX_Traj[1, 4]) + (mA_Matrix[2, 5] * aX_Traj[1, 5]) + (mA_Matrix[2, 6] * aX_Traj[1, 6]) + (mA_Matrix[2, 7] * aX_Traj[1, 7]) + (mA_Matrix[2, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[1, 1]) + (mB_Matrix[2, 2] * aU_Traj[1, 2]) + (mB_Matrix[2, 3] * aU_Traj[1, 3]) + (mB_Matrix[2, 4] * aU_Traj[1, 4]));
aX_Traj[2, 3] := ((mA_Matrix[3, 1] * aX_Traj[1, 1]) + (mA_Matrix[3, 2] * aX_Traj[1, 2]) + (mA_Matrix[3, 3] * aX_Traj[1, 3]) + (mA_Matrix[3, 4] * aX_Traj[1, 4]) + (mA_Matrix[3, 5] * aX_Traj[1, 5]) + (mA_Matrix[3, 6] * aX_Traj[1, 6]) + (mA_Matrix[3, 7] * aX_Traj[1, 7]) + (mA_Matrix[3, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[1, 1]) + (mB_Matrix[3, 2] * aU_Traj[1, 2]) + (mB_Matrix[3, 3] * aU_Traj[1, 3]) + (mB_Matrix[3, 4] * aU_Traj[1, 4]));
aX_Traj[2, 4] := ((mA_Matrix[4, 1] * aX_Traj[1, 1]) + (mA_Matrix[4, 2] * aX_Traj[1, 2]) + (mA_Matrix[4, 3] * aX_Traj[1, 3]) + (mA_Matrix[4, 4] * aX_Traj[1, 4]) + (mA_Matrix[4, 5] * aX_Traj[1, 5]) + (mA_Matrix[4, 6] * aX_Traj[1, 6]) + (mA_Matrix[4, 7] * aX_Traj[1, 7]) + (mA_Matrix[4, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[1, 1]) + (mB_Matrix[4, 2] * aU_Traj[1, 2]) + (mB_Matrix[4, 3] * aU_Traj[1, 3]) + (mB_Matrix[4, 4] * aU_Traj[1, 4]));
aX_Traj[2, 5] := ((mA_Matrix[5, 1] * aX_Traj[1, 1]) + (mA_Matrix[5, 2] * aX_Traj[1, 2]) + (mA_Matrix[5, 3] * aX_Traj[1, 3]) + (mA_Matrix[5, 4] * aX_Traj[1, 4]) + (mA_Matrix[5, 5] * aX_Traj[1, 5]) + (mA_Matrix[5, 6] * aX_Traj[1, 6]) + (mA_Matrix[5, 7] * aX_Traj[1, 7]) + (mA_Matrix[5, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[1, 1]) + (mB_Matrix[5, 2] * aU_Traj[1, 2]) + (mB_Matrix[5, 3] * aU_Traj[1, 3]) + (mB_Matrix[5, 4] * aU_Traj[1, 4]));
aX_Traj[2, 6] := ((mA_Matrix[6, 1] * aX_Traj[1, 1]) + (mA_Matrix[6, 2] * aX_Traj[1, 2]) + (mA_Matrix[6, 3] * aX_Traj[1, 3]) + (mA_Matrix[6, 4] * aX_Traj[1, 4]) + (mA_Matrix[6, 5] * aX_Traj[1, 5]) + (mA_Matrix[6, 6] * aX_Traj[1, 6]) + (mA_Matrix[6, 7] * aX_Traj[1, 7]) + (mA_Matrix[6, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[1, 1]) + (mB_Matrix[6, 2] * aU_Traj[1, 2]) + (mB_Matrix[6, 3] * aU_Traj[1, 3]) + (mB_Matrix[6, 4] * aU_Traj[1, 4]));
aX_Traj[2, 7] := ((mA_Matrix[7, 1] * aX_Traj[1, 1]) + (mA_Matrix[7, 2] * aX_Traj[1, 2]) + (mA_Matrix[7, 3] * aX_Traj[1, 3]) + (mA_Matrix[7, 4] * aX_Traj[1, 4]) + (mA_Matrix[7, 5] * aX_Traj[1, 5]) + (mA_Matrix[7, 6] * aX_Traj[1, 6]) + (mA_Matrix[7, 7] * aX_Traj[1, 7]) + (mA_Matrix[7, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[1, 1]) + (mB_Matrix[7, 2] * aU_Traj[1, 2]) + (mB_Matrix[7, 3] * aU_Traj[1, 3]) + (mB_Matrix[7, 4] * aU_Traj[1, 4]));
aX_Traj[2, 8] := ((mA_Matrix[8, 1] * aX_Traj[1, 1]) + (mA_Matrix[8, 2] * aX_Traj[1, 2]) + (mA_Matrix[8, 3] * aX_Traj[1, 3]) + (mA_Matrix[8, 4] * aX_Traj[1, 4]) + (mA_Matrix[8, 5] * aX_Traj[1, 5]) + (mA_Matrix[8, 6] * aX_Traj[1, 6]) + (mA_Matrix[8, 7] * aX_Traj[1, 7]) + (mA_Matrix[8, 8] * aX_Traj[1, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[1, 1]) + (mB_Matrix[8, 2] * aU_Traj[1, 2]) + (mB_Matrix[8, 3] * aU_Traj[1, 3]) + (mB_Matrix[8, 4] * aU_Traj[1, 4]));

(* Horizon Prediction Stage k = 2 -> State Vector x[3] *)
aX_Traj[3, 1] := ((mA_Matrix[1, 1] * aX_Traj[2, 1]) + (mA_Matrix[1, 2] * aX_Traj[2, 2]) + (mA_Matrix[1, 3] * aX_Traj[2, 3]) + (mA_Matrix[1, 4] * aX_Traj[2, 4]) + (mA_Matrix[1, 5] * aX_Traj[2, 5]) + (mA_Matrix[1, 6] * aX_Traj[2, 6]) + (mA_Matrix[1, 7] * aX_Traj[2, 7]) + (mA_Matrix[1, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[2, 1]) + (mB_Matrix[1, 2] * aU_Traj[2, 2]) + (mB_Matrix[1, 3] * aU_Traj[2, 3]) + (mB_Matrix[1, 4] * aU_Traj[2, 4]));
aX_Traj[3, 2] := ((mA_Matrix[2, 1] * aX_Traj[2, 1]) + (mA_Matrix[2, 2] * aX_Traj[2, 2]) + (mA_Matrix[2, 3] * aX_Traj[2, 3]) + (mA_Matrix[2, 4] * aX_Traj[2, 4]) + (mA_Matrix[2, 5] * aX_Traj[2, 5]) + (mA_Matrix[2, 6] * aX_Traj[2, 6]) + (mA_Matrix[2, 7] * aX_Traj[2, 7]) + (mA_Matrix[2, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[2, 1]) + (mB_Matrix[2, 2] * aU_Traj[2, 2]) + (mB_Matrix[2, 3] * aU_Traj[2, 3]) + (mB_Matrix[2, 4] * aU_Traj[2, 4]));
aX_Traj[3, 3] := ((mA_Matrix[3, 1] * aX_Traj[2, 1]) + (mA_Matrix[3, 2] * aX_Traj[2, 2]) + (mA_Matrix[3, 3] * aX_Traj[2, 3]) + (mA_Matrix[3, 4] * aX_Traj[2, 4]) + (mA_Matrix[3, 5] * aX_Traj[2, 5]) + (mA_Matrix[3, 6] * aX_Traj[2, 6]) + (mA_Matrix[3, 7] * aX_Traj[2, 7]) + (mA_Matrix[3, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[2, 1]) + (mB_Matrix[3, 2] * aU_Traj[2, 2]) + (mB_Matrix[3, 3] * aU_Traj[2, 3]) + (mB_Matrix[3, 4] * aU_Traj[2, 4]));
aX_Traj[3, 4] := ((mA_Matrix[4, 1] * aX_Traj[2, 1]) + (mA_Matrix[4, 2] * aX_Traj[2, 2]) + (mA_Matrix[4, 3] * aX_Traj[2, 3]) + (mA_Matrix[4, 4] * aX_Traj[2, 4]) + (mA_Matrix[4, 5] * aX_Traj[2, 5]) + (mA_Matrix[4, 6] * aX_Traj[2, 6]) + (mA_Matrix[4, 7] * aX_Traj[2, 7]) + (mA_Matrix[4, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[2, 1]) + (mB_Matrix[4, 2] * aU_Traj[2, 2]) + (mB_Matrix[4, 3] * aU_Traj[2, 3]) + (mB_Matrix[4, 4] * aU_Traj[2, 4]));
aX_Traj[3, 5] := ((mA_Matrix[5, 1] * aX_Traj[2, 1]) + (mA_Matrix[5, 2] * aX_Traj[2, 2]) + (mA_Matrix[5, 3] * aX_Traj[2, 3]) + (mA_Matrix[5, 4] * aX_Traj[2, 4]) + (mA_Matrix[5, 5] * aX_Traj[2, 5]) + (mA_Matrix[5, 6] * aX_Traj[2, 6]) + (mA_Matrix[5, 7] * aX_Traj[2, 7]) + (mA_Matrix[5, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[2, 1]) + (mB_Matrix[5, 2] * aU_Traj[2, 2]) + (mB_Matrix[5, 3] * aU_Traj[2, 3]) + (mB_Matrix[5, 4] * aU_Traj[2, 4]));
aX_Traj[3, 6] := ((mA_Matrix[6, 1] * aX_Traj[2, 1]) + (mA_Matrix[6, 2] * aX_Traj[2, 2]) + (mA_Matrix[6, 3] * aX_Traj[2, 3]) + (mA_Matrix[6, 4] * aX_Traj[2, 4]) + (mA_Matrix[6, 5] * aX_Traj[2, 5]) + (mA_Matrix[6, 6] * aX_Traj[2, 6]) + (mA_Matrix[6, 7] * aX_Traj[2, 7]) + (mA_Matrix[6, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[2, 1]) + (mB_Matrix[6, 2] * aU_Traj[2, 2]) + (mB_Matrix[6, 3] * aU_Traj[2, 3]) + (mB_Matrix[6, 4] * aU_Traj[2, 4]));
aX_Traj[3, 7] := ((mA_Matrix[7, 1] * aX_Traj[2, 1]) + (mA_Matrix[7, 2] * aX_Traj[2, 2]) + (mA_Matrix[7, 3] * aX_Traj[2, 3]) + (mA_Matrix[7, 4] * aX_Traj[2, 4]) + (mA_Matrix[7, 5] * aX_Traj[2, 5]) + (mA_Matrix[7, 6] * aX_Traj[2, 6]) + (mA_Matrix[7, 7] * aX_Traj[2, 7]) + (mA_Matrix[7, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[2, 1]) + (mB_Matrix[7, 2] * aU_Traj[2, 2]) + (mB_Matrix[7, 3] * aU_Traj[2, 3]) + (mB_Matrix[7, 4] * aU_Traj[2, 4]));
aX_Traj[3, 8] := ((mA_Matrix[8, 1] * aX_Traj[2, 1]) + (mA_Matrix[8, 2] * aX_Traj[2, 2]) + (mA_Matrix[8, 3] * aX_Traj[2, 3]) + (mA_Matrix[8, 4] * aX_Traj[2, 4]) + (mA_Matrix[8, 5] * aX_Traj[2, 5]) + (mA_Matrix[8, 6] * aX_Traj[2, 6]) + (mA_Matrix[8, 7] * aX_Traj[2, 7]) + (mA_Matrix[8, 8] * aX_Traj[2, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[2, 1]) + (mB_Matrix[8, 2] * aU_Traj[2, 2]) + (mB_Matrix[8, 3] * aU_Traj[2, 3]) + (mB_Matrix[8, 4] * aU_Traj[2, 4]));

(* Horizon Prediction Stage k = 3 -> State Vector x[4] *)
aX_Traj[4, 1] := ((mA_Matrix[1, 1] * aX_Traj[3, 1]) + (mA_Matrix[1, 2] * aX_Traj[3, 2]) + (mA_Matrix[1, 3] * aX_Traj[3, 3]) + (mA_Matrix[1, 4] * aX_Traj[3, 4]) + (mA_Matrix[1, 5] * aX_Traj[3, 5]) + (mA_Matrix[1, 6] * aX_Traj[3, 6]) + (mA_Matrix[1, 7] * aX_Traj[3, 7]) + (mA_Matrix[1, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[3, 1]) + (mB_Matrix[1, 2] * aU_Traj[3, 2]) + (mB_Matrix[1, 3] * aU_Traj[3, 3]) + (mB_Matrix[1, 4] * aU_Traj[3, 4]));
aX_Traj[4, 2] := ((mA_Matrix[2, 1] * aX_Traj[3, 1]) + (mA_Matrix[2, 2] * aX_Traj[3, 2]) + (mA_Matrix[2, 3] * aX_Traj[3, 3]) + (mA_Matrix[2, 4] * aX_Traj[3, 4]) + (mA_Matrix[2, 5] * aX_Traj[3, 5]) + (mA_Matrix[2, 6] * aX_Traj[3, 6]) + (mA_Matrix[2, 7] * aX_Traj[3, 7]) + (mA_Matrix[2, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[3, 1]) + (mB_Matrix[2, 2] * aU_Traj[3, 2]) + (mB_Matrix[2, 3] * aU_Traj[3, 3]) + (mB_Matrix[2, 4] * aU_Traj[3, 4]));
aX_Traj[4, 3] := ((mA_Matrix[3, 1] * aX_Traj[3, 1]) + (mA_Matrix[3, 2] * aX_Traj[3, 2]) + (mA_Matrix[3, 3] * aX_Traj[3, 3]) + (mA_Matrix[3, 4] * aX_Traj[3, 4]) + (mA_Matrix[3, 5] * aX_Traj[3, 5]) + (mA_Matrix[3, 6] * aX_Traj[3, 6]) + (mA_Matrix[3, 7] * aX_Traj[3, 7]) + (mA_Matrix[3, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[3, 1]) + (mB_Matrix[3, 2] * aU_Traj[3, 2]) + (mB_Matrix[3, 3] * aU_Traj[3, 3]) + (mB_Matrix[3, 4] * aU_Traj[3, 4]));
aX_Traj[4, 4] := ((mA_Matrix[4, 1] * aX_Traj[3, 1]) + (mA_Matrix[4, 2] * aX_Traj[3, 2]) + (mA_Matrix[4, 3] * aX_Traj[3, 3]) + (mA_Matrix[4, 4] * aX_Traj[3, 4]) + (mA_Matrix[4, 5] * aX_Traj[3, 5]) + (mA_Matrix[4, 6] * aX_Traj[3, 6]) + (mA_Matrix[4, 7] * aX_Traj[3, 7]) + (mA_Matrix[4, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[3, 1]) + (mB_Matrix[4, 2] * aU_Traj[3, 2]) + (mB_Matrix[4, 3] * aU_Traj[3, 3]) + (mB_Matrix[4, 4] * aU_Traj[3, 4]));
aX_Traj[4, 5] := ((mA_Matrix[5, 1] * aX_Traj[3, 1]) + (mA_Matrix[5, 2] * aX_Traj[3, 2]) + (mA_Matrix[5, 3] * aX_Traj[3, 3]) + (mA_Matrix[5, 4] * aX_Traj[3, 4]) + (mA_Matrix[5, 5] * aX_Traj[3, 5]) + (mA_Matrix[5, 6] * aX_Traj[3, 6]) + (mA_Matrix[5, 7] * aX_Traj[3, 7]) + (mA_Matrix[5, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[3, 1]) + (mB_Matrix[5, 2] * aU_Traj[3, 2]) + (mB_Matrix[5, 3] * aU_Traj[3, 3]) + (mB_Matrix[5, 4] * aU_Traj[3, 4]));
aX_Traj[4, 6] := ((mA_Matrix[6, 1] * aX_Traj[3, 1]) + (mA_Matrix[6, 2] * aX_Traj[3, 2]) + (mA_Matrix[6, 3] * aX_Traj[3, 3]) + (mA_Matrix[6, 4] * aX_Traj[3, 4]) + (mA_Matrix[6, 5] * aX_Traj[3, 5]) + (mA_Matrix[6, 6] * aX_Traj[3, 6]) + (mA_Matrix[6, 7] * aX_Traj[3, 7]) + (mA_Matrix[6, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[3, 1]) + (mB_Matrix[6, 2] * aU_Traj[3, 2]) + (mB_Matrix[6, 3] * aU_Traj[3, 3]) + (mB_Matrix[6, 4] * aU_Traj[3, 4]));
aX_Traj[4, 7] := ((mA_Matrix[7, 1] * aX_Traj[3, 1]) + (mA_Matrix[7, 2] * aX_Traj[3, 2]) + (mA_Matrix[7, 3] * aX_Traj[3, 3]) + (mA_Matrix[7, 4] * aX_Traj[3, 4]) + (mA_Matrix[7, 5] * aX_Traj[3, 5]) + (mA_Matrix[7, 6] * aX_Traj[3, 6]) + (mA_Matrix[7, 7] * aX_Traj[3, 7]) + (mA_Matrix[7, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[3, 1]) + (mB_Matrix[7, 2] * aU_Traj[3, 2]) + (mB_Matrix[7, 3] * aU_Traj[3, 3]) + (mB_Matrix[7, 4] * aU_Traj[3, 4]));
aX_Traj[4, 8] := ((mA_Matrix[8, 1] * aX_Traj[3, 1]) + (mA_Matrix[8, 2] * aX_Traj[3, 2]) + (mA_Matrix[8, 3] * aX_Traj[3, 3]) + (mA_Matrix[8, 4] * aX_Traj[3, 4]) + (mA_Matrix[8, 5] * aX_Traj[3, 5]) + (mA_Matrix[8, 6] * aX_Traj[3, 6]) + (mA_Matrix[8, 7] * aX_Traj[3, 7]) + (mA_Matrix[8, 8] * aX_Traj[3, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[3, 1]) + (mB_Matrix[8, 2] * aU_Traj[3, 2]) + (mB_Matrix[8, 3] * aU_Traj[3, 3]) + (mB_Matrix[8, 4] * aU_Traj[3, 4]));

(* Horizon Prediction Stage k = 4 -> State Vector x[5] *)
aX_Traj[5, 1] := ((mA_Matrix[1, 1] * aX_Traj[4, 1]) + (mA_Matrix[1, 2] * aX_Traj[4, 2]) + (mA_Matrix[1, 3] * aX_Traj[4, 3]) + (mA_Matrix[1, 4] * aX_Traj[4, 4]) + (mA_Matrix[1, 5] * aX_Traj[4, 5]) + (mA_Matrix[1, 6] * aX_Traj[4, 6]) + (mA_Matrix[1, 7] * aX_Traj[4, 7]) + (mA_Matrix[1, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[4, 1]) + (mB_Matrix[1, 2] * aU_Traj[4, 2]) + (mB_Matrix[1, 3] * aU_Traj[4, 3]) + (mB_Matrix[1, 4] * aU_Traj[4, 4]));
aX_Traj[5, 2] := ((mA_Matrix[2, 1] * aX_Traj[4, 1]) + (mA_Matrix[2, 2] * aX_Traj[4, 2]) + (mA_Matrix[2, 3] * aX_Traj[4, 3]) + (mA_Matrix[2, 4] * aX_Traj[4, 4]) + (mA_Matrix[2, 5] * aX_Traj[4, 5]) + (mA_Matrix[2, 6] * aX_Traj[4, 6]) + (mA_Matrix[2, 7] * aX_Traj[4, 7]) + (mA_Matrix[2, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[4, 1]) + (mB_Matrix[2, 2] * aU_Traj[4, 2]) + (mB_Matrix[2, 3] * aU_Traj[4, 3]) + (mB_Matrix[2, 4] * aU_Traj[4, 4]));
aX_Traj[5, 3] := ((mA_Matrix[3, 1] * aX_Traj[4, 1]) + (mA_Matrix[3, 2] * aX_Traj[4, 2]) + (mA_Matrix[3, 3] * aX_Traj[4, 3]) + (mA_Matrix[3, 4] * aX_Traj[4, 4]) + (mA_Matrix[3, 5] * aX_Traj[4, 5]) + (mA_Matrix[3, 6] * aX_Traj[4, 6]) + (mA_Matrix[3, 7] * aX_Traj[4, 7]) + (mA_Matrix[3, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[4, 1]) + (mB_Matrix[3, 2] * aU_Traj[4, 2]) + (mB_Matrix[3, 3] * aU_Traj[4, 3]) + (mB_Matrix[3, 4] * aU_Traj[4, 4]));
aX_Traj[5, 4] := ((mA_Matrix[4, 1] * aX_Traj[4, 1]) + (mA_Matrix[4, 2] * aX_Traj[4, 2]) + (mA_Matrix[4, 3] * aX_Traj[4, 3]) + (mA_Matrix[4, 4] * aX_Traj[4, 4]) + (mA_Matrix[4, 5] * aX_Traj[4, 5]) + (mA_Matrix[4, 6] * aX_Traj[4, 6]) + (mA_Matrix[4, 7] * aX_Traj[4, 7]) + (mA_Matrix[4, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[4, 1]) + (mB_Matrix[4, 2] * aU_Traj[4, 2]) + (mB_Matrix[4, 3] * aU_Traj[4, 3]) + (mB_Matrix[4, 4] * aU_Traj[4, 4]));
aX_Traj[5, 5] := ((mA_Matrix[5, 1] * aX_Traj[4, 1]) + (mA_Matrix[5, 2] * aX_Traj[4, 2]) + (mA_Matrix[5, 3] * aX_Traj[4, 3]) + (mA_Matrix[5, 4] * aX_Traj[4, 4]) + (mA_Matrix[5, 5] * aX_Traj[4, 5]) + (mA_Matrix[5, 6] * aX_Traj[4, 6]) + (mA_Matrix[5, 7] * aX_Traj[4, 7]) + (mA_Matrix[5, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[4, 1]) + (mB_Matrix[5, 2] * aU_Traj[4, 2]) + (mB_Matrix[5, 3] * aU_Traj[4, 3]) + (mB_Matrix[5, 4] * aU_Traj[4, 4]));
aX_Traj[5, 6] := ((mA_Matrix[6, 1] * aX_Traj[4, 1]) + (mA_Matrix[6, 2] * aX_Traj[4, 2]) + (mA_Matrix[6, 3] * aX_Traj[4, 3]) + (mA_Matrix[6, 4] * aX_Traj[4, 4]) + (mA_Matrix[6, 5] * aX_Traj[4, 5]) + (mA_Matrix[6, 6] * aX_Traj[4, 6]) + (mA_Matrix[6, 7] * aX_Traj[4, 7]) + (mA_Matrix[6, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[4, 1]) + (mB_Matrix[6, 2] * aU_Traj[4, 2]) + (mB_Matrix[6, 3] * aU_Traj[4, 3]) + (mB_Matrix[6, 4] * aU_Traj[4, 4]));
aX_Traj[5, 7] := ((mA_Matrix[7, 1] * aX_Traj[4, 1]) + (mA_Matrix[7, 2] * aX_Traj[4, 2]) + (mA_Matrix[7, 3] * aX_Traj[4, 3]) + (mA_Matrix[7, 4] * aX_Traj[4, 4]) + (mA_Matrix[7, 5] * aX_Traj[4, 5]) + (mA_Matrix[7, 6] * aX_Traj[4, 6]) + (mA_Matrix[7, 7] * aX_Traj[4, 7]) + (mA_Matrix[7, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[4, 1]) + (mB_Matrix[7, 2] * aU_Traj[4, 2]) + (mB_Matrix[7, 3] * aU_Traj[4, 3]) + (mB_Matrix[7, 4] * aU_Traj[4, 4]));
aX_Traj[5, 8] := ((mA_Matrix[8, 1] * aX_Traj[4, 1]) + (mA_Matrix[8, 2] * aX_Traj[4, 2]) + (mA_Matrix[8, 3] * aX_Traj[4, 3]) + (mA_Matrix[8, 4] * aX_Traj[4, 4]) + (mA_Matrix[8, 5] * aX_Traj[4, 5]) + (mA_Matrix[8, 6] * aX_Traj[4, 6]) + (mA_Matrix[8, 7] * aX_Traj[4, 7]) + (mA_Matrix[8, 8] * aX_Traj[4, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[4, 1]) + (mB_Matrix[8, 2] * aU_Traj[4, 2]) + (mB_Matrix[8, 3] * aU_Traj[4, 3]) + (mB_Matrix[8, 4] * aU_Traj[4, 4]));

(* Horizon Prediction Stage k = 5 -> State Vector x[6] *)
aX_Traj[6, 1] := ((mA_Matrix[1, 1] * aX_Traj[5, 1]) + (mA_Matrix[1, 2] * aX_Traj[5, 2]) + (mA_Matrix[1, 3] * aX_Traj[5, 3]) + (mA_Matrix[1, 4] * aX_Traj[5, 4]) + (mA_Matrix[1, 5] * aX_Traj[5, 5]) + (mA_Matrix[1, 6] * aX_Traj[5, 6]) + (mA_Matrix[1, 7] * aX_Traj[5, 7]) + (mA_Matrix[1, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[5, 1]) + (mB_Matrix[1, 2] * aU_Traj[5, 2]) + (mB_Matrix[1, 3] * aU_Traj[5, 3]) + (mB_Matrix[1, 4] * aU_Traj[5, 4]));
aX_Traj[6, 2] := ((mA_Matrix[2, 1] * aX_Traj[5, 1]) + (mA_Matrix[2, 2] * aX_Traj[5, 2]) + (mA_Matrix[2, 3] * aX_Traj[5, 3]) + (mA_Matrix[2, 4] * aX_Traj[5, 4]) + (mA_Matrix[2, 5] * aX_Traj[5, 5]) + (mA_Matrix[2, 6] * aX_Traj[5, 6]) + (mA_Matrix[2, 7] * aX_Traj[5, 7]) + (mA_Matrix[2, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[5, 1]) + (mB_Matrix[2, 2] * aU_Traj[5, 2]) + (mB_Matrix[2, 3] * aU_Traj[5, 3]) + (mB_Matrix[2, 4] * aU_Traj[5, 4]));
aX_Traj[6, 3] := ((mA_Matrix[3, 1] * aX_Traj[5, 1]) + (mA_Matrix[3, 2] * aX_Traj[5, 2]) + (mA_Matrix[3, 3] * aX_Traj[5, 3]) + (mA_Matrix[3, 4] * aX_Traj[5, 4]) + (mA_Matrix[3, 5] * aX_Traj[5, 5]) + (mA_Matrix[3, 6] * aX_Traj[5, 6]) + (mA_Matrix[3, 7] * aX_Traj[5, 7]) + (mA_Matrix[3, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[5, 1]) + (mB_Matrix[3, 2] * aU_Traj[5, 2]) + (mB_Matrix[3, 3] * aU_Traj[5, 3]) + (mB_Matrix[3, 4] * aU_Traj[5, 4]));
aX_Traj[6, 4] := ((mA_Matrix[4, 1] * aX_Traj[5, 1]) + (mA_Matrix[4, 2] * aX_Traj[5, 2]) + (mA_Matrix[4, 3] * aX_Traj[5, 3]) + (mA_Matrix[4, 4] * aX_Traj[5, 4]) + (mA_Matrix[4, 5] * aX_Traj[5, 5]) + (mA_Matrix[4, 6] * aX_Traj[5, 6]) + (mA_Matrix[4, 7] * aX_Traj[5, 7]) + (mA_Matrix[4, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[5, 1]) + (mB_Matrix[4, 2] * aU_Traj[5, 2]) + (mB_Matrix[4, 3] * aU_Traj[5, 3]) + (mB_Matrix[4, 4] * aU_Traj[5, 4]));
aX_Traj[6, 5] := ((mA_Matrix[5, 1] * aX_Traj[5, 1]) + (mA_Matrix[5, 2] * aX_Traj[5, 2]) + (mA_Matrix[5, 3] * aX_Traj[5, 3]) + (mA_Matrix[5, 4] * aX_Traj[5, 4]) + (mA_Matrix[5, 5] * aX_Traj[5, 5]) + (mA_Matrix[5, 6] * aX_Traj[5, 6]) + (mA_Matrix[5, 7] * aX_Traj[5, 7]) + (mA_Matrix[5, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[5, 1]) + (mB_Matrix[5, 2] * aU_Traj[5, 2]) + (mB_Matrix[5, 3] * aU_Traj[5, 3]) + (mB_Matrix[5, 4] * aU_Traj[5, 4]));
aX_Traj[6, 6] := ((mA_Matrix[6, 1] * aX_Traj[5, 1]) + (mA_Matrix[6, 2] * aX_Traj[5, 2]) + (mA_Matrix[6, 3] * aX_Traj[5, 3]) + (mA_Matrix[6, 4] * aX_Traj[5, 4]) + (mA_Matrix[6, 5] * aX_Traj[5, 5]) + (mA_Matrix[6, 6] * aX_Traj[5, 6]) + (mA_Matrix[6, 7] * aX_Traj[5, 7]) + (mA_Matrix[6, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[5, 1]) + (mB_Matrix[6, 2] * aU_Traj[5, 2]) + (mB_Matrix[6, 3] * aU_Traj[5, 3]) + (mB_Matrix[6, 4] * aU_Traj[5, 4]));
aX_Traj[6, 7] := ((mA_Matrix[7, 1] * aX_Traj[5, 1]) + (mA_Matrix[7, 2] * aX_Traj[5, 2]) + (mA_Matrix[7, 3] * aX_Traj[5, 3]) + (mA_Matrix[7, 4] * aX_Traj[5, 4]) + (mA_Matrix[7, 5] * aX_Traj[5, 5]) + (mA_Matrix[7, 6] * aX_Traj[5, 6]) + (mA_Matrix[7, 7] * aX_Traj[5, 7]) + (mA_Matrix[7, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[5, 1]) + (mB_Matrix[7, 2] * aU_Traj[5, 2]) + (mB_Matrix[7, 3] * aU_Traj[5, 3]) + (mB_Matrix[7, 4] * aU_Traj[5, 4]));
aX_Traj[6, 8] := ((mA_Matrix[8, 1] * aX_Traj[5, 1]) + (mA_Matrix[8, 2] * aX_Traj[5, 2]) + (mA_Matrix[8, 3] * aX_Traj[5, 3]) + (mA_Matrix[8, 4] * aX_Traj[5, 4]) + (mA_Matrix[8, 5] * aX_Traj[5, 5]) + (mA_Matrix[8, 6] * aX_Traj[5, 6]) + (mA_Matrix[8, 7] * aX_Traj[5, 7]) + (mA_Matrix[8, 8] * aX_Traj[5, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[5, 1]) + (mB_Matrix[8, 2] * aU_Traj[5, 2]) + (mB_Matrix[8, 3] * aU_Traj[5, 3]) + (mB_Matrix[8, 4] * aU_Traj[5, 4]));

(* Horizon Prediction Stage k = 6 -> State Vector x[7] *)
aX_Traj[7, 1] := ((mA_Matrix[1, 1] * aX_Traj[6, 1]) + (mA_Matrix[1, 2] * aX_Traj[6, 2]) + (mA_Matrix[1, 3] * aX_Traj[6, 3]) + (mA_Matrix[1, 4] * aX_Traj[6, 4]) + (mA_Matrix[1, 5] * aX_Traj[6, 5]) + (mA_Matrix[1, 6] * aX_Traj[6, 6]) + (mA_Matrix[1, 7] * aX_Traj[6, 7]) + (mA_Matrix[1, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[6, 1]) + (mB_Matrix[1, 2] * aU_Traj[6, 2]) + (mB_Matrix[1, 3] * aU_Traj[6, 3]) + (mB_Matrix[1, 4] * aU_Traj[6, 4]));
aX_Traj[7, 2] := ((mA_Matrix[2, 1] * aX_Traj[6, 1]) + (mA_Matrix[2, 2] * aX_Traj[6, 2]) + (mA_Matrix[2, 3] * aX_Traj[6, 3]) + (mA_Matrix[2, 4] * aX_Traj[6, 4]) + (mA_Matrix[2, 5] * aX_Traj[6, 5]) + (mA_Matrix[2, 6] * aX_Traj[6, 6]) + (mA_Matrix[2, 7] * aX_Traj[6, 7]) + (mA_Matrix[2, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[6, 1]) + (mB_Matrix[2, 2] * aU_Traj[6, 2]) + (mB_Matrix[2, 3] * aU_Traj[6, 3]) + (mB_Matrix[2, 4] * aU_Traj[6, 4]));
aX_Traj[7, 3] := ((mA_Matrix[3, 1] * aX_Traj[6, 1]) + (mA_Matrix[3, 2] * aX_Traj[6, 2]) + (mA_Matrix[3, 3] * aX_Traj[6, 3]) + (mA_Matrix[3, 4] * aX_Traj[6, 4]) + (mA_Matrix[3, 5] * aX_Traj[6, 5]) + (mA_Matrix[3, 6] * aX_Traj[6, 6]) + (mA_Matrix[3, 7] * aX_Traj[6, 7]) + (mA_Matrix[3, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[6, 1]) + (mB_Matrix[3, 2] * aU_Traj[6, 2]) + (mB_Matrix[3, 3] * aU_Traj[6, 3]) + (mB_Matrix[3, 4] * aU_Traj[6, 4]));
aX_Traj[7, 4] := ((mA_Matrix[4, 1] * aX_Traj[6, 1]) + (mA_Matrix[4, 2] * aX_Traj[6, 2]) + (mA_Matrix[4, 3] * aX_Traj[6, 3]) + (mA_Matrix[4, 4] * aX_Traj[6, 4]) + (mA_Matrix[4, 5] * aX_Traj[6, 5]) + (mA_Matrix[4, 6] * aX_Traj[6, 6]) + (mA_Matrix[4, 7] * aX_Traj[6, 7]) + (mA_Matrix[4, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[6, 1]) + (mB_Matrix[4, 2] * aU_Traj[6, 2]) + (mB_Matrix[4, 3] * aU_Traj[6, 3]) + (mB_Matrix[4, 4] * aU_Traj[6, 4]));
aX_Traj[7, 5] := ((mA_Matrix[5, 1] * aX_Traj[6, 1]) + (mA_Matrix[5, 2] * aX_Traj[6, 2]) + (mA_Matrix[5, 3] * aX_Traj[6, 3]) + (mA_Matrix[5, 4] * aX_Traj[6, 4]) + (mA_Matrix[5, 5] * aX_Traj[6, 5]) + (mA_Matrix[5, 6] * aX_Traj[6, 6]) + (mA_Matrix[5, 7] * aX_Traj[6, 7]) + (mA_Matrix[5, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[6, 1]) + (mB_Matrix[5, 2] * aU_Traj[6, 2]) + (mB_Matrix[5, 3] * aU_Traj[6, 3]) + (mB_Matrix[5, 4] * aU_Traj[6, 4]));
aX_Traj[7, 6] := ((mA_Matrix[6, 1] * aX_Traj[6, 1]) + (mA_Matrix[6, 2] * aX_Traj[6, 2]) + (mA_Matrix[6, 3] * aX_Traj[6, 3]) + (mA_Matrix[6, 4] * aX_Traj[6, 4]) + (mA_Matrix[6, 5] * aX_Traj[6, 5]) + (mA_Matrix[6, 6] * aX_Traj[6, 6]) + (mA_Matrix[6, 7] * aX_Traj[6, 7]) + (mA_Matrix[6, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[6, 1]) + (mB_Matrix[6, 2] * aU_Traj[6, 2]) + (mB_Matrix[6, 3] * aU_Traj[6, 3]) + (mB_Matrix[6, 4] * aU_Traj[6, 4]));
aX_Traj[7, 7] := ((mA_Matrix[7, 1] * aX_Traj[6, 1]) + (mA_Matrix[7, 2] * aX_Traj[6, 2]) + (mA_Matrix[7, 3] * aX_Traj[6, 3]) + (mA_Matrix[7, 4] * aX_Traj[6, 4]) + (mA_Matrix[7, 5] * aX_Traj[6, 5]) + (mA_Matrix[7, 6] * aX_Traj[6, 6]) + (mA_Matrix[7, 7] * aX_Traj[6, 7]) + (mA_Matrix[7, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[6, 1]) + (mB_Matrix[7, 2] * aU_Traj[6, 2]) + (mB_Matrix[7, 3] * aU_Traj[6, 3]) + (mB_Matrix[7, 4] * aU_Traj[6, 4]));
aX_Traj[7, 8] := ((mA_Matrix[8, 1] * aX_Traj[6, 1]) + (mA_Matrix[8, 2] * aX_Traj[6, 2]) + (mA_Matrix[8, 3] * aX_Traj[6, 3]) + (mA_Matrix[8, 4] * aX_Traj[6, 4]) + (mA_Matrix[8, 5] * aX_Traj[6, 5]) + (mA_Matrix[8, 6] * aX_Traj[6, 6]) + (mA_Matrix[8, 7] * aX_Traj[6, 7]) + (mA_Matrix[8, 8] * aX_Traj[6, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[6, 1]) + (mB_Matrix[8, 2] * aU_Traj[6, 2]) + (mB_Matrix[8, 3] * aU_Traj[6, 3]) + (mB_Matrix[8, 4] * aU_Traj[6, 4]));

(* Horizon Prediction Stage k = 7 -> State Vector x[8] *)
aX_Traj[8, 1] := ((mA_Matrix[1, 1] * aX_Traj[7, 1]) + (mA_Matrix[1, 2] * aX_Traj[7, 2]) + (mA_Matrix[1, 3] * aX_Traj[7, 3]) + (mA_Matrix[1, 4] * aX_Traj[7, 4]) + (mA_Matrix[1, 5] * aX_Traj[7, 5]) + (mA_Matrix[1, 6] * aX_Traj[7, 6]) + (mA_Matrix[1, 7] * aX_Traj[7, 7]) + (mA_Matrix[1, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[1, 1] * aU_Traj[7, 1]) + (mB_Matrix[1, 2] * aU_Traj[7, 2]) + (mB_Matrix[1, 3] * aU_Traj[7, 3]) + (mB_Matrix[1, 4] * aU_Traj[7, 4]));
aX_Traj[8, 2] := ((mA_Matrix[2, 1] * aX_Traj[7, 1]) + (mA_Matrix[2, 2] * aX_Traj[7, 2]) + (mA_Matrix[2, 3] * aX_Traj[7, 3]) + (mA_Matrix[2, 4] * aX_Traj[7, 4]) + (mA_Matrix[2, 5] * aX_Traj[7, 5]) + (mA_Matrix[2, 6] * aX_Traj[7, 6]) + (mA_Matrix[2, 7] * aX_Traj[7, 7]) + (mA_Matrix[2, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[2, 1] * aU_Traj[7, 1]) + (mB_Matrix[2, 2] * aU_Traj[7, 2]) + (mB_Matrix[2, 3] * aU_Traj[7, 3]) + (mB_Matrix[2, 4] * aU_Traj[7, 4]));
aX_Traj[8, 3] := ((mA_Matrix[3, 1] * aX_Traj[7, 1]) + (mA_Matrix[3, 2] * aX_Traj[7, 2]) + (mA_Matrix[3, 3] * aX_Traj[7, 3]) + (mA_Matrix[3, 4] * aX_Traj[7, 4]) + (mA_Matrix[3, 5] * aX_Traj[7, 5]) + (mA_Matrix[3, 6] * aX_Traj[7, 6]) + (mA_Matrix[3, 7] * aX_Traj[7, 7]) + (mA_Matrix[3, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[3, 1] * aU_Traj[7, 1]) + (mB_Matrix[3, 2] * aU_Traj[7, 2]) + (mB_Matrix[3, 3] * aU_Traj[7, 3]) + (mB_Matrix[3, 4] * aU_Traj[7, 4]));
aX_Traj[8, 4] := ((mA_Matrix[4, 1] * aX_Traj[7, 1]) + (mA_Matrix[4, 2] * aX_Traj[7, 2]) + (mA_Matrix[4, 3] * aX_Traj[7, 3]) + (mA_Matrix[4, 4] * aX_Traj[7, 4]) + (mA_Matrix[4, 5] * aX_Traj[7, 5]) + (mA_Matrix[4, 6] * aX_Traj[7, 6]) + (mA_Matrix[4, 7] * aX_Traj[7, 7]) + (mA_Matrix[4, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[4, 1] * aU_Traj[7, 1]) + (mB_Matrix[4, 2] * aU_Traj[7, 2]) + (mB_Matrix[4, 3] * aU_Traj[7, 3]) + (mB_Matrix[4, 4] * aU_Traj[7, 4]));
aX_Traj[8, 5] := ((mA_Matrix[5, 1] * aX_Traj[7, 1]) + (mA_Matrix[5, 2] * aX_Traj[7, 2]) + (mA_Matrix[5, 3] * aX_Traj[7, 3]) + (mA_Matrix[5, 4] * aX_Traj[7, 4]) + (mA_Matrix[5, 5] * aX_Traj[7, 5]) + (mA_Matrix[5, 6] * aX_Traj[7, 6]) + (mA_Matrix[5, 7] * aX_Traj[7, 7]) + (mA_Matrix[5, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[5, 1] * aU_Traj[7, 1]) + (mB_Matrix[5, 2] * aU_Traj[7, 2]) + (mB_Matrix[5, 3] * aU_Traj[7, 3]) + (mB_Matrix[5, 4] * aU_Traj[7, 4]));
aX_Traj[8, 6] := ((mA_Matrix[6, 1] * aX_Traj[7, 1]) + (mA_Matrix[6, 2] * aX_Traj[7, 2]) + (mA_Matrix[6, 3] * aX_Traj[7, 3]) + (mA_Matrix[6, 4] * aX_Traj[7, 4]) + (mA_Matrix[6, 5] * aX_Traj[7, 5]) + (mA_Matrix[6, 6] * aX_Traj[7, 6]) + (mA_Matrix[6, 7] * aX_Traj[7, 7]) + (mA_Matrix[6, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[6, 1] * aU_Traj[7, 1]) + (mB_Matrix[6, 2] * aU_Traj[7, 2]) + (mB_Matrix[6, 3] * aU_Traj[7, 3]) + (mB_Matrix[6, 4] * aU_Traj[7, 4]));
aX_Traj[8, 7] := ((mA_Matrix[7, 1] * aX_Traj[7, 1]) + (mA_Matrix[7, 2] * aX_Traj[7, 2]) + (mA_Matrix[7, 3] * aX_Traj[7, 3]) + (mA_Matrix[7, 4] * aX_Traj[7, 4]) + (mA_Matrix[7, 5] * aX_Traj[7, 5]) + (mA_Matrix[7, 6] * aX_Traj[7, 6]) + (mA_Matrix[7, 7] * aX_Traj[7, 7]) + (mA_Matrix[7, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[7, 1] * aU_Traj[7, 1]) + (mB_Matrix[7, 2] * aU_Traj[7, 2]) + (mB_Matrix[7, 3] * aU_Traj[7, 3]) + (mB_Matrix[7, 4] * aU_Traj[7, 4]));
aX_Traj[8, 8] := ((mA_Matrix[8, 1] * aX_Traj[7, 1]) + (mA_Matrix[8, 2] * aX_Traj[7, 2]) + (mA_Matrix[8, 3] * aX_Traj[7, 3]) + (mA_Matrix[8, 4] * aX_Traj[7, 4]) + (mA_Matrix[8, 5] * aX_Traj[7, 5]) + (mA_Matrix[8, 6] * aX_Traj[7, 6]) + (mA_Matrix[8, 7] * aX_Traj[7, 7]) + (mA_Matrix[8, 8] * aX_Traj[7, 8])) +
                      ((mB_Matrix[8, 1] * aU_Traj[7, 1]) + (mB_Matrix[8, 2] * aU_Traj[7, 2]) + (mB_Matrix[8, 3] * aU_Traj[7, 3]) + (mB_Matrix[8, 4] * aU_Traj[7, 4]));

(* --- STEP 2.2: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda = P * (x_8 - x_ref)) --- *)
aLambda_Costate[8, 1] := ((mP_TerminalWeight[1, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[1, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[1, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[1, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[1, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[1, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[1, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[1, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 2] := ((mP_TerminalWeight[2, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[2, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[2, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[2, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[2, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[2, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[2, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[2, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 3] := ((mP_TerminalWeight[3, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[3, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[3, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[3, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[3, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[3, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[3, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[3, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 4] := ((mP_TerminalWeight[4, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[4, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[4, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[4, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[4, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[4, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[4, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[4, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 5] := ((mP_TerminalWeight[5, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[5, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[5, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[5, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[5, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[5, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[5, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[5, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 6] := ((mP_TerminalWeight[6, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[6, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[6, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[6, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[6, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[6, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[6, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[6, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 7] := ((mP_TerminalWeight[7, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[7, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[7, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[7, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[7, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[7, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[7, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[7, 8] * (aX_Traj[8, 8] - aX_Reference[8])));
aLambda_Costate[8, 8] := ((mP_TerminalWeight[8, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[8, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[8, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[8, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[8, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[8, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[8, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[8, 8] * (aX_Traj[8, 8] - aX_Reference[8])));

(* --- STEP 2.3: BACKWARD ADJOINT COSTATE RECURSION (k = 7 DOWN TO 0) --- *)
(* lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)
(* Adjoint Recursion Stage k = 7: Backward Costate Multiplier lambda[7] *)
aLambda_Costate[7, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[8, 8]));
aLambda_Costate[7, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[7, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[8, 8]));

(* Adjoint Recursion Stage k = 6: Backward Costate Multiplier lambda[6] *)
aLambda_Costate[6, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[7, 8]));
aLambda_Costate[6, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[6, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[7, 8]));

(* Adjoint Recursion Stage k = 5: Backward Costate Multiplier lambda[5] *)
aLambda_Costate[5, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[6, 8]));
aLambda_Costate[5, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[5, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[6, 8]));

(* Adjoint Recursion Stage k = 4: Backward Costate Multiplier lambda[4] *)
aLambda_Costate[4, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[5, 8]));
aLambda_Costate[4, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[4, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[5, 8]));

(* Adjoint Recursion Stage k = 3: Backward Costate Multiplier lambda[3] *)
aLambda_Costate[3, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[4, 8]));
aLambda_Costate[3, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[3, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[4, 8]));

(* Adjoint Recursion Stage k = 2: Backward Costate Multiplier lambda[2] *)
aLambda_Costate[2, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[3, 8]));
aLambda_Costate[2, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[2, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[3, 8]));

(* Adjoint Recursion Stage k = 1: Backward Costate Multiplier lambda[1] *)
aLambda_Costate[1, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[2, 8]));
aLambda_Costate[1, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[1, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[2, 8]));

(* Adjoint Recursion Stage k = 0: Backward Costate Multiplier lambda[0] *)
aLambda_Costate[0, 1] := ((mQ_StateWeight[1, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 1] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 2] := ((mQ_StateWeight[2, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 2] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 3] := ((mQ_StateWeight[3, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 3] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 4] := ((mQ_StateWeight[4, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 4] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 5] := ((mQ_StateWeight[5, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 5] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 6] := ((mQ_StateWeight[6, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 6] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 7] := ((mQ_StateWeight[7, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 7] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[1, 8]));
aLambda_Costate[0, 8] := ((mQ_StateWeight[8, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[0, 8] - aX_Reference[8]))) +
                            ((mA_Matrix[1, 8] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[1, 8]));

(* --- STEP 2.4: CONTROL COST GRADIENT EVALUATION (k = 0 TO 7) --- *)
(* grad_u[k] = R * (u[k] - u_ref) + B^T * lambda[k+1] *)
(* Control Sensitivity Stage k = 0: Actuator Gradient grad_u[0] *)
aGrad_U[0, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[0, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[1, 8]));
aGrad_U[0, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[0, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[1, 8]));
aGrad_U[0, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[0, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[1, 8]));
aGrad_U[0, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[0, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[1, 8]));

(* Control Sensitivity Stage k = 1: Actuator Gradient grad_u[1] *)
aGrad_U[1, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[1, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[2, 8]));
aGrad_U[1, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[1, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[2, 8]));
aGrad_U[1, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[1, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[2, 8]));
aGrad_U[1, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[1, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[2, 8]));

(* Control Sensitivity Stage k = 2: Actuator Gradient grad_u[2] *)
aGrad_U[2, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[2, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[3, 8]));
aGrad_U[2, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[2, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[3, 8]));
aGrad_U[2, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[2, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[3, 8]));
aGrad_U[2, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[2, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[3, 8]));

(* Control Sensitivity Stage k = 3: Actuator Gradient grad_u[3] *)
aGrad_U[3, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[3, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[4, 8]));
aGrad_U[3, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[3, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[4, 8]));
aGrad_U[3, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[3, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[4, 8]));
aGrad_U[3, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[3, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[4, 8]));

(* Control Sensitivity Stage k = 4: Actuator Gradient grad_u[4] *)
aGrad_U[4, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[4, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[5, 8]));
aGrad_U[4, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[4, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[5, 8]));
aGrad_U[4, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[4, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[5, 8]));
aGrad_U[4, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[4, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[5, 8]));

(* Control Sensitivity Stage k = 5: Actuator Gradient grad_u[5] *)
aGrad_U[5, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[5, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[6, 8]));
aGrad_U[5, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[5, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[6, 8]));
aGrad_U[5, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[5, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[6, 8]));
aGrad_U[5, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[5, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[6, 8]));

(* Control Sensitivity Stage k = 6: Actuator Gradient grad_u[6] *)
aGrad_U[6, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[6, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[7, 8]));
aGrad_U[6, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[6, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[7, 8]));
aGrad_U[6, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[6, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[7, 8]));
aGrad_U[6, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[6, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[7, 8]));

(* Control Sensitivity Stage k = 7: Actuator Gradient grad_u[7] *)
aGrad_U[7, 1] := ((mR_ActuatorWeight[1, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[7, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 1] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[8, 8]));
aGrad_U[7, 2] := ((mR_ActuatorWeight[2, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[7, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 2] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[8, 8]));
aGrad_U[7, 3] := ((mR_ActuatorWeight[3, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[7, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 3] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[8, 8]));
aGrad_U[7, 4] := ((mR_ActuatorWeight[4, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[7, 4] - aU_Reference[4]))) +
                     ((mB_Matrix[1, 4] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[8, 8]));

(* --- STEP 2.5: PROJECTED GRADIENT DESCENT UPDATE & ACTUATOR BOX CLAMPING --- *)
(* Stage k = 0: PGD Step u[0] = u[0] - alpha * grad_u[0] *)
aU_Traj[0, 1] := aU_Traj[0, 1] - (rMPC_AlphaLearningRate * aGrad_U[0, 1]);
IF aU_Traj[0, 1] < 0.0 THEN
    aU_Traj[0, 1] := 0.0;
ELSIF aU_Traj[0, 1] > 100.0 THEN
    aU_Traj[0, 1] := 100.0;
END_IF;

aU_Traj[0, 2] := aU_Traj[0, 2] - (rMPC_AlphaLearningRate * aGrad_U[0, 2]);
IF aU_Traj[0, 2] < -100.0 THEN
    aU_Traj[0, 2] := -100.0;
ELSIF aU_Traj[0, 2] > 100.0 THEN
    aU_Traj[0, 2] := 100.0;
END_IF;

aU_Traj[0, 3] := aU_Traj[0, 3] - (rMPC_AlphaLearningRate * aGrad_U[0, 3]);
IF aU_Traj[0, 3] < 0.0 THEN
    aU_Traj[0, 3] := 0.0;
ELSIF aU_Traj[0, 3] > 100.0 THEN
    aU_Traj[0, 3] := 100.0;
END_IF;

aU_Traj[0, 4] := aU_Traj[0, 4] - (rMPC_AlphaLearningRate * aGrad_U[0, 4]);
IF aU_Traj[0, 4] < 0.0 THEN
    aU_Traj[0, 4] := 0.0;
ELSIF aU_Traj[0, 4] > 100.0 THEN
    aU_Traj[0, 4] := 100.0;
END_IF;

(* Stage k = 1: PGD Step u[1] = u[1] - alpha * grad_u[1] *)
aU_Traj[1, 1] := aU_Traj[1, 1] - (rMPC_AlphaLearningRate * aGrad_U[1, 1]);
IF aU_Traj[1, 1] < 0.0 THEN
    aU_Traj[1, 1] := 0.0;
ELSIF aU_Traj[1, 1] > 100.0 THEN
    aU_Traj[1, 1] := 100.0;
END_IF;

aU_Traj[1, 2] := aU_Traj[1, 2] - (rMPC_AlphaLearningRate * aGrad_U[1, 2]);
IF aU_Traj[1, 2] < -100.0 THEN
    aU_Traj[1, 2] := -100.0;
ELSIF aU_Traj[1, 2] > 100.0 THEN
    aU_Traj[1, 2] := 100.0;
END_IF;

aU_Traj[1, 3] := aU_Traj[1, 3] - (rMPC_AlphaLearningRate * aGrad_U[1, 3]);
IF aU_Traj[1, 3] < 0.0 THEN
    aU_Traj[1, 3] := 0.0;
ELSIF aU_Traj[1, 3] > 100.0 THEN
    aU_Traj[1, 3] := 100.0;
END_IF;

aU_Traj[1, 4] := aU_Traj[1, 4] - (rMPC_AlphaLearningRate * aGrad_U[1, 4]);
IF aU_Traj[1, 4] < 0.0 THEN
    aU_Traj[1, 4] := 0.0;
ELSIF aU_Traj[1, 4] > 100.0 THEN
    aU_Traj[1, 4] := 100.0;
END_IF;

(* Stage k = 2: PGD Step u[2] = u[2] - alpha * grad_u[2] *)
aU_Traj[2, 1] := aU_Traj[2, 1] - (rMPC_AlphaLearningRate * aGrad_U[2, 1]);
IF aU_Traj[2, 1] < 0.0 THEN
    aU_Traj[2, 1] := 0.0;
ELSIF aU_Traj[2, 1] > 100.0 THEN
    aU_Traj[2, 1] := 100.0;
END_IF;

aU_Traj[2, 2] := aU_Traj[2, 2] - (rMPC_AlphaLearningRate * aGrad_U[2, 2]);
IF aU_Traj[2, 2] < -100.0 THEN
    aU_Traj[2, 2] := -100.0;
ELSIF aU_Traj[2, 2] > 100.0 THEN
    aU_Traj[2, 2] := 100.0;
END_IF;

aU_Traj[2, 3] := aU_Traj[2, 3] - (rMPC_AlphaLearningRate * aGrad_U[2, 3]);
IF aU_Traj[2, 3] < 0.0 THEN
    aU_Traj[2, 3] := 0.0;
ELSIF aU_Traj[2, 3] > 100.0 THEN
    aU_Traj[2, 3] := 100.0;
END_IF;

aU_Traj[2, 4] := aU_Traj[2, 4] - (rMPC_AlphaLearningRate * aGrad_U[2, 4]);
IF aU_Traj[2, 4] < 0.0 THEN
    aU_Traj[2, 4] := 0.0;
ELSIF aU_Traj[2, 4] > 100.0 THEN
    aU_Traj[2, 4] := 100.0;
END_IF;

(* Stage k = 3: PGD Step u[3] = u[3] - alpha * grad_u[3] *)
aU_Traj[3, 1] := aU_Traj[3, 1] - (rMPC_AlphaLearningRate * aGrad_U[3, 1]);
IF aU_Traj[3, 1] < 0.0 THEN
    aU_Traj[3, 1] := 0.0;
ELSIF aU_Traj[3, 1] > 100.0 THEN
    aU_Traj[3, 1] := 100.0;
END_IF;

aU_Traj[3, 2] := aU_Traj[3, 2] - (rMPC_AlphaLearningRate * aGrad_U[3, 2]);
IF aU_Traj[3, 2] < -100.0 THEN
    aU_Traj[3, 2] := -100.0;
ELSIF aU_Traj[3, 2] > 100.0 THEN
    aU_Traj[3, 2] := 100.0;
END_IF;

aU_Traj[3, 3] := aU_Traj[3, 3] - (rMPC_AlphaLearningRate * aGrad_U[3, 3]);
IF aU_Traj[3, 3] < 0.0 THEN
    aU_Traj[3, 3] := 0.0;
ELSIF aU_Traj[3, 3] > 100.0 THEN
    aU_Traj[3, 3] := 100.0;
END_IF;

aU_Traj[3, 4] := aU_Traj[3, 4] - (rMPC_AlphaLearningRate * aGrad_U[3, 4]);
IF aU_Traj[3, 4] < 0.0 THEN
    aU_Traj[3, 4] := 0.0;
ELSIF aU_Traj[3, 4] > 100.0 THEN
    aU_Traj[3, 4] := 100.0;
END_IF;

(* Stage k = 4: PGD Step u[4] = u[4] - alpha * grad_u[4] *)
aU_Traj[4, 1] := aU_Traj[4, 1] - (rMPC_AlphaLearningRate * aGrad_U[4, 1]);
IF aU_Traj[4, 1] < 0.0 THEN
    aU_Traj[4, 1] := 0.0;
ELSIF aU_Traj[4, 1] > 100.0 THEN
    aU_Traj[4, 1] := 100.0;
END_IF;

aU_Traj[4, 2] := aU_Traj[4, 2] - (rMPC_AlphaLearningRate * aGrad_U[4, 2]);
IF aU_Traj[4, 2] < -100.0 THEN
    aU_Traj[4, 2] := -100.0;
ELSIF aU_Traj[4, 2] > 100.0 THEN
    aU_Traj[4, 2] := 100.0;
END_IF;

aU_Traj[4, 3] := aU_Traj[4, 3] - (rMPC_AlphaLearningRate * aGrad_U[4, 3]);
IF aU_Traj[4, 3] < 0.0 THEN
    aU_Traj[4, 3] := 0.0;
ELSIF aU_Traj[4, 3] > 100.0 THEN
    aU_Traj[4, 3] := 100.0;
END_IF;

aU_Traj[4, 4] := aU_Traj[4, 4] - (rMPC_AlphaLearningRate * aGrad_U[4, 4]);
IF aU_Traj[4, 4] < 0.0 THEN
    aU_Traj[4, 4] := 0.0;
ELSIF aU_Traj[4, 4] > 100.0 THEN
    aU_Traj[4, 4] := 100.0;
END_IF;

(* Stage k = 5: PGD Step u[5] = u[5] - alpha * grad_u[5] *)
aU_Traj[5, 1] := aU_Traj[5, 1] - (rMPC_AlphaLearningRate * aGrad_U[5, 1]);
IF aU_Traj[5, 1] < 0.0 THEN
    aU_Traj[5, 1] := 0.0;
ELSIF aU_Traj[5, 1] > 100.0 THEN
    aU_Traj[5, 1] := 100.0;
END_IF;

aU_Traj[5, 2] := aU_Traj[5, 2] - (rMPC_AlphaLearningRate * aGrad_U[5, 2]);
IF aU_Traj[5, 2] < -100.0 THEN
    aU_Traj[5, 2] := -100.0;
ELSIF aU_Traj[5, 2] > 100.0 THEN
    aU_Traj[5, 2] := 100.0;
END_IF;

aU_Traj[5, 3] := aU_Traj[5, 3] - (rMPC_AlphaLearningRate * aGrad_U[5, 3]);
IF aU_Traj[5, 3] < 0.0 THEN
    aU_Traj[5, 3] := 0.0;
ELSIF aU_Traj[5, 3] > 100.0 THEN
    aU_Traj[5, 3] := 100.0;
END_IF;

aU_Traj[5, 4] := aU_Traj[5, 4] - (rMPC_AlphaLearningRate * aGrad_U[5, 4]);
IF aU_Traj[5, 4] < 0.0 THEN
    aU_Traj[5, 4] := 0.0;
ELSIF aU_Traj[5, 4] > 100.0 THEN
    aU_Traj[5, 4] := 100.0;
END_IF;

(* Stage k = 6: PGD Step u[6] = u[6] - alpha * grad_u[6] *)
aU_Traj[6, 1] := aU_Traj[6, 1] - (rMPC_AlphaLearningRate * aGrad_U[6, 1]);
IF aU_Traj[6, 1] < 0.0 THEN
    aU_Traj[6, 1] := 0.0;
ELSIF aU_Traj[6, 1] > 100.0 THEN
    aU_Traj[6, 1] := 100.0;
END_IF;

aU_Traj[6, 2] := aU_Traj[6, 2] - (rMPC_AlphaLearningRate * aGrad_U[6, 2]);
IF aU_Traj[6, 2] < -100.0 THEN
    aU_Traj[6, 2] := -100.0;
ELSIF aU_Traj[6, 2] > 100.0 THEN
    aU_Traj[6, 2] := 100.0;
END_IF;

aU_Traj[6, 3] := aU_Traj[6, 3] - (rMPC_AlphaLearningRate * aGrad_U[6, 3]);
IF aU_Traj[6, 3] < 0.0 THEN
    aU_Traj[6, 3] := 0.0;
ELSIF aU_Traj[6, 3] > 100.0 THEN
    aU_Traj[6, 3] := 100.0;
END_IF;

aU_Traj[6, 4] := aU_Traj[6, 4] - (rMPC_AlphaLearningRate * aGrad_U[6, 4]);
IF aU_Traj[6, 4] < 0.0 THEN
    aU_Traj[6, 4] := 0.0;
ELSIF aU_Traj[6, 4] > 100.0 THEN
    aU_Traj[6, 4] := 100.0;
END_IF;

(* Stage k = 7: PGD Step u[7] = u[7] - alpha * grad_u[7] *)
aU_Traj[7, 1] := aU_Traj[7, 1] - (rMPC_AlphaLearningRate * aGrad_U[7, 1]);
IF aU_Traj[7, 1] < 0.0 THEN
    aU_Traj[7, 1] := 0.0;
ELSIF aU_Traj[7, 1] > 100.0 THEN
    aU_Traj[7, 1] := 100.0;
END_IF;

aU_Traj[7, 2] := aU_Traj[7, 2] - (rMPC_AlphaLearningRate * aGrad_U[7, 2]);
IF aU_Traj[7, 2] < -100.0 THEN
    aU_Traj[7, 2] := -100.0;
ELSIF aU_Traj[7, 2] > 100.0 THEN
    aU_Traj[7, 2] := 100.0;
END_IF;

aU_Traj[7, 3] := aU_Traj[7, 3] - (rMPC_AlphaLearningRate * aGrad_U[7, 3]);
IF aU_Traj[7, 3] < 0.0 THEN
    aU_Traj[7, 3] := 0.0;
ELSIF aU_Traj[7, 3] > 100.0 THEN
    aU_Traj[7, 3] := 100.0;
END_IF;

aU_Traj[7, 4] := aU_Traj[7, 4] - (rMPC_AlphaLearningRate * aGrad_U[7, 4]);
IF aU_Traj[7, 4] < 0.0 THEN
    aU_Traj[7, 4] := 0.0;
ELSIF aU_Traj[7, 4] > 100.0 THEN
    aU_Traj[7, 4] := 100.0;
END_IF;


(* ==================================================================================================================== *)
(* STEP 3.6: OPTIMAL FIRST MOVE EXTRACTION & ACTUATOR DYNAMIC SLEW RATE LIMITING                                         *)
(* ==================================================================================================================== *)
(* Control 1: Main High-Flow Cartridge Logic Valve Spool Slew Limiting *)
rTemp1 := aU_Traj[0, 1] - aU_Current[1]; (* Delta Command *)
IF rTemp1 > rMaxDeltaU_MainLogic_Pct THEN
    aU_Current[1] := aU_Current[1] + rMaxDeltaU_MainLogic_Pct;
ELSIF rTemp1 < -rMaxDeltaU_MainLogic_Pct THEN
    aU_Current[1] := aU_Current[1] - rMaxDeltaU_MainLogic_Pct;
ELSE
    aU_Current[1] := aU_Traj[0, 1];
END_IF;
rValve_Main_HighFlow_Logic_Pct := aU_Current[1];

(* Control 2: 4-Corner Tilt Balancing Valve Spool Distribution *)
rTemp2 := aU_Traj[0, 2] - aU_Current[2];
IF rTemp2 > rMaxDeltaU_TiltBal_Pct THEN
    aU_Current[2] := aU_Current[2] + rMaxDeltaU_TiltBal_Pct;
ELSIF rTemp2 < -rMaxDeltaU_TiltBal_Pct THEN
    aU_Current[2] := aU_Current[2] - rMaxDeltaU_TiltBal_Pct;
ELSE
    aU_Current[2] := aU_Traj[0, 2];
END_IF;

(* Distribute dynamic tilt balancing commands across 4 corners with pitch and roll decoupling *)
(* FL: +Pitch +Roll,  FR: -Pitch +Roll,  RL: +Pitch -Roll,  RR: -Pitch -Roll *)
rTemp3 := aU_Current[2] * 0.5; (* Pitch Balancing Component *)
rTemp4 := (aX_Current[4] * 25.0); (* Roll Balancing Feedback Component *)
IF rTemp4 > 35.0 THEN rTemp4 := 35.0; ELSIF rTemp4 < -35.0 THEN rTemp4 := -35.0; END_IF;

rValve_TiltBal_FL_Spool_Pct := 50.0 + rTemp3 + rTemp4;
rValve_TiltBal_FR_Spool_Pct := 50.0 - rTemp3 + rTemp4;
rValve_TiltBal_RL_Spool_Pct := 50.0 + rTemp3 - rTemp4;
rValve_TiltBal_RR_Spool_Pct := 50.0 - rTemp3 - rTemp4;

(* Clamp 4-corner spools to physical [0..100%] bounds *)
IF rValve_TiltBal_FL_Spool_Pct < 0.0 THEN rValve_TiltBal_FL_Spool_Pct := 0.0; ELSIF rValve_TiltBal_FL_Spool_Pct > 100.0 THEN rValve_TiltBal_FL_Spool_Pct := 100.0; END_IF;
IF rValve_TiltBal_FR_Spool_Pct < 0.0 THEN rValve_TiltBal_FR_Spool_Pct := 0.0; ELSIF rValve_TiltBal_FR_Spool_Pct > 100.0 THEN rValve_TiltBal_FR_Spool_Pct := 100.0; END_IF;
IF rValve_TiltBal_RL_Spool_Pct < 0.0 THEN rValve_TiltBal_RL_Spool_Pct := 0.0; ELSIF rValve_TiltBal_RL_Spool_Pct > 100.0 THEN rValve_TiltBal_RL_Spool_Pct := 100.0; END_IF;
IF rValve_TiltBal_RR_Spool_Pct < 0.0 THEN rValve_TiltBal_RR_Spool_Pct := 0.0; ELSIF rValve_TiltBal_RR_Spool_Pct > 100.0 THEN rValve_TiltBal_RR_Spool_Pct := 100.0; END_IF;

(* Control 3: Fast Decompression Throttle Valve Spool Slew Limiting *)
rTemp5 := aU_Traj[0, 3] - aU_Current[3];
IF rTemp5 > rMaxDeltaU_Decompress_Pct THEN
    aU_Current[3] := aU_Current[3] + rMaxDeltaU_Decompress_Pct;
ELSIF rTemp5 < -rMaxDeltaU_Decompress_Pct THEN
    aU_Current[3] := aU_Current[3] - rMaxDeltaU_Decompress_Pct;
ELSE
    aU_Current[3] := aU_Traj[0, 3];
END_IF;
(* If in decompression state, active profile overrides baseline *)
IF (nFSM_State = 150) OR (nFSM_State = 160) THEN
    (* Slew-limited MPC assists Stage 2 throttling *)
    rValve_Decompress_Stage2_Pct := aU_Current[3];
END_IF;

(* Control 4: Pull-Back Return Cylinder Proportional Flow Slew Limiting *)
rTemp6 := aU_Traj[0, 4] - aU_Current[4];
IF rTemp6 > rMaxDeltaU_PullBack_Pct THEN
    aU_Current[4] := aU_Current[4] + rMaxDeltaU_PullBack_Pct;
ELSIF rTemp6 < -rMaxDeltaU_PullBack_Pct THEN
    aU_Current[4] := aU_Current[4] - rMaxDeltaU_PullBack_Pct;
ELSE
    aU_Current[4] := aU_Traj[0, 4];
END_IF;
rValve_PullBack_Servo_L_Pct := aU_Current[4];
rValve_PullBack_Servo_R_Pct := aU_Current[4];

(* ==================================================================================================================== *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (FSM)                                         *)
(* ==================================================================================================================== *)
(* Fully deterministic execution adhering to ANSI/ISA-TR88.00.02 PackML State Model standards.                          *)
(* Manages synchronized high-speed cogging strokes, manipulator indexing, active tilt protection, and safety trips.     *)
(* ==================================================================================================================== *)

nFSM_DwellTimer_ms := nFSM_DwellTimer_ms + 5; (* Advance state residence timer at 5ms per scan *)
bPackML_State_Transition_Strobe := FALSE;

(* Critical Safety & Over-Tilt Abort Trip Override *)
IF bSIF_Safety_Trip_Latched OR (rMeasured_Ram_Tilt_Magnitude_mm > rTrip_Tilt_HH_mm) THEN
    IF (nFSM_State <> 220) AND (nFSM_State <> 230) THEN
        nFSM_PreviousState := nFSM_State;
        nFSM_State := 220; (* Force Transition to ABORTING_OVERTILT *)
        nFSM_DwellTimer_ms := 0;
        bPackML_State_Transition_Strobe := TRUE;
    END_IF;
END_IF;

CASE nFSM_State OF
    10: (* STATE 10: CLEARED_HOMED - Press Zero-Tare & Ram Leveling Calibration *)
        rValve_Main_HighFlow_Logic_Pct := 0.0;
        rValve_PreFill_PreOpening_Pct := 0.0;
        rValve_PullBack_Servo_L_Pct := 0.0;
        rValve_PullBack_Servo_R_Pct := 0.0;
        bManip_Permit_Advance_Stroke := FALSE;
        bManip_Permit_Rotate_Step := FALSE;
        bDie_Air_Blast_Descaler_Cmd := FALSE;
        bDie_Water_Mist_Descaler_Cmd := FALSE;
        IF bPress_Master_Enable AND (nFSM_DwellTimer_ms >= 500) THEN
            nFSM_PreviousState := 10;
            nFSM_State := 20; (* Advance to STOPPED *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    20: (* STATE 20: STOPPED - Standby, Pumps Circulating, Accumulators Charged *)
        rValve_Main_HighFlow_Logic_Pct := 0.0;
        rValve_PreFill_PreOpening_Pct := 0.0;
        bManip_Permit_Advance_Stroke := FALSE;
        bManip_Permit_Rotate_Step := FALSE;
        IF bPress_Master_Enable AND (rVoted_Accum_Bank_Press_bar >= rTrip_Accum_L_bar) THEN
            nFSM_PreviousState := 20;
            nFSM_State := 30; (* Advance to STARTING *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    30: (* STATE 30: STARTING - Pre-Fill Priming, Manipulator Handshake Verification *)
        rValve_PreFill_PreOpening_Pct := 15.0; (* Prime pre-fill pilot *)
        IF (nFSM_DwellTimer_ms >= 250) AND bManip_In_Position_Strobe THEN
            nFSM_PreviousState := 30;
            nFSM_State := 40; (* Advance to IDLE *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    40: (* STATE 40: IDLE - Awaiting Cogging Cycle Start Command *)
        rValve_PreFill_PreOpening_Pct := 0.0;
        rValve_Main_HighFlow_Logic_Pct := 0.0;
        IF bPress_Auto_Cycle_Start THEN
            IF nOperational_Mode_Cmd = 2 THEN
                nFSM_PreviousState := 40;
                nFSM_State := 200; (* Planishing Mode *)
                nFSM_DwellTimer_ms := 0;
                bPackML_State_Transition_Strobe := TRUE;
            ELSE
                nFSM_PreviousState := 40;
                nFSM_State := 110; (* Producing: Fast Approach *)
                nFSM_DwellTimer_ms := 0;
                bPackML_State_Transition_Strobe := TRUE;
            END_IF;
        END_IF;

    50: (* STATE 50: SUSPENDED - Temporary Hold / Ingot Optical Temperature Re-Check *)
        rValve_Main_HighFlow_Logic_Pct := 0.0;
        rValve_PullBack_Servo_L_Pct := 0.0;
        rValve_PullBack_Servo_R_Pct := 0.0;
        IF rPyrometer_Ingot_Core_Temp_degC >= 850.0 THEN
            nFSM_PreviousState := 50;
            nFSM_State := 100; (* Unsuspend *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    60: (* STATE 60: HOLDING - Controlled Mid-Stroke Pause with Sustained Pressure *)
        rValve_Main_HighFlow_Logic_Pct := 12.0; (* Hold static hydraulic lock *)
        IF nFSM_DwellTimer_ms >= 100 THEN
            nFSM_PreviousState := 60;
            nFSM_State := 70; (* Transition to HELD *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    70: (* STATE 70: HELD - Full Load Mechanical Brake / Hydraulic Lock Engaged *)
        rValve_Main_HighFlow_Logic_Pct := 0.0;
        IF NOT bPress_Cycle_Pause THEN
            nFSM_PreviousState := 70;
            nFSM_State := 80; (* Transition to UNHOLDING *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    80: (* STATE 80: UNHOLDING - Smooth Hydraulic Pressure Re-Balancing *)
        rValve_Main_HighFlow_Logic_Pct := 25.0;
        IF nFSM_DwellTimer_ms >= 150 THEN
            nFSM_PreviousState := 80;
            nFSM_State := 130; (* Resume Pressing *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    90: (* STATE 90: SUSPENDING - Controlled Deceleration to Suspend *)
        rValve_Main_HighFlow_Logic_Pct := 5.0;
        IF nFSM_DwellTimer_ms >= 100 THEN
            nFSM_PreviousState := 90;
            nFSM_State := 50; (* Transition to SUSPENDED *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    100: (* STATE 100: UNSUSPENDING - Restoring Cogging Synchronization *)
        IF nFSM_DwellTimer_ms >= 100 THEN
            nFSM_PreviousState := 100;
            nFSM_State := 110; (* Resume Fast Approach *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    110: (* STATE 110: PRODUCING_FAST_APPROACH - Gravity Descent 250 mm/s + Pre-Fill Open *)
        rValve_PreFill_PreOpening_Pct := 100.0; (* Full pre-fill suction *)
        rValve_PullBack_Servo_L_Pct := 0.0;     (* Free-fall descent *)
        rValve_PullBack_Servo_R_Pct := 0.0;
        rValve_Main_HighFlow_Logic_Pct := 15.0; (* Assist gravity *)
        bIngot_Contact_Detected := FALSE;
        (* Detect contact by velocity deceleration or slight pressure rise *)
        IF (aX_Current[5] >= 35.0) OR (aX_Current[1] <= rTarget_Forged_Thickness_mm + rTarget_Pass_Bite_Reduction_mm + 15.0) THEN
            nFSM_PreviousState := 110;
            nFSM_State := 120; (* Advance to Soft Touch *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    120: (* STATE 120: PRODUCING_SOFT_TOUCH - Pre-Fill Close & Initial Pressure Build *)
        rValve_PreFill_PreOpening_Pct := 0.0; (* Pre-fill check closed *)
        rValve_Main_HighFlow_Logic_Pct := 40.0; (* Main logic valve begins pressurization *)
        IF aX_Current[5] >= 80.0 THEN
            bIngot_Contact_Detected := TRUE;
            rIngot_Contact_Position_mm := aX_Current[1];
            nFSM_PreviousState := 120;
            nFSM_State := 130; (* Advance to Pressing Stroke *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    130: (* STATE 130: PRODUCING_PRESSING_STROKE - High-Force Cogging up to 50 MN with Active Tilt Balancing *)
        rValve_PreFill_PreOpening_Pct := 0.0;
        rValve_Main_HighFlow_Logic_Pct := 85.0; (* High pressure cartridge valve driven *)
        (* Ram position target check: when forged thickness setpoint reached *)
        IF aX_Current[1] <= rTarget_Forged_Thickness_mm THEN
            nFSM_PreviousState := 130;
            nFSM_State := 140; (* Advance to Die Dwell *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    140: (* STATE 140: PRODUCING_DIE_DWELL - Peak Load Compression & Thickness Calibration *)
        rValve_Main_HighFlow_Logic_Pct := 35.0; (* Hold static dwell *)
        IF nFSM_DwellTimer_ms >= 80 THEN (* 80 ms die dwell *)
            nFSM_PreviousState := 140;
            nFSM_State := 150; (* Advance to Pre-Decompression *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    150: (* STATE 150: PRODUCING_PRE_DECOMPRESSION - Soft Bleed Shockwave Mitigation (Stage 1..2) *)
        rValve_Main_HighFlow_Logic_Pct := 0.0;
        IF nFSM_DwellTimer_ms >= 12 THEN (* 12 ms controlled soft bleed *)
            nFSM_PreviousState := 150;
            nFSM_State := 160; (* Advance to Fast Decompression *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    160: (* STATE 160: PRODUCING_FAST_DECOMPRESSION - Rapid Main Decompression (< 20 ms Envelope) *)
        rValve_Main_HighFlow_Logic_Pct := 0.0;
        IF bDecompression_Complete OR (nFSM_DwellTimer_ms >= 20) THEN
            nFSM_PreviousState := 160;
            nFSM_State := 170; (* Advance to Fast Return Lift *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    170: (* STATE 170: PRODUCING_FAST_RETURN - Ram Rapid Upward Return 200 mm/s *)
        rValve_PreFill_PreOpening_Pct := 100.0; (* Open pre-fill to allow oil exhaust back to overhead tank *)
        rValve_PullBack_Servo_L_Pct := 90.0;    (* Full pull-back upward flow *)
        rValve_PullBack_Servo_R_Pct := 90.0;
        IF aX_Current[1] >= (rTarget_Forged_Thickness_mm + rTarget_Pass_Bite_Reduction_mm + 120.0) THEN
            rValve_PullBack_Servo_L_Pct := 15.0; (* Decelerate lift *)
            rValve_PullBack_Servo_R_Pct := 15.0;
            nFSM_PreviousState := 170;
            nFSM_State := 180; (* Advance to Manipulator Indexing *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    180: (* STATE 180: PRODUCING_MANIPULATOR_INDEX - Synchronized Ingot Feed & Rotation Handshake *)
        rValve_PullBack_Servo_L_Pct := 10.0; (* Maintain ram elevation *)
        rValve_PullBack_Servo_R_Pct := 10.0;
        bManip_Permit_Advance_Stroke := TRUE; (* Trigger manipulator bite step *)
        bManip_Permit_Rotate_Step := TRUE;    (* Trigger 90 deg rotation if requested *)
        IF bManip_In_Position_Strobe AND (nFSM_DwellTimer_ms >= 150) THEN
            bManip_Permit_Advance_Stroke := FALSE;
            bManip_Permit_Rotate_Step := FALSE;
            nForging_Cycle_Stroke_Counter := nForging_Cycle_Stroke_Counter + 1;
            nFSM_PreviousState := 180;
            nFSM_State := 190; (* Advance to Scale Blast *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    190: (* STATE 190: PRODUCING_SCALE_BLAST - High-Pressure Descaling Air/Water Blast on Anvil *)
        bDie_Air_Blast_Descaler_Cmd := TRUE;
        bDie_Water_Mist_Descaler_Cmd := TRUE;
        IF nFSM_DwellTimer_ms >= 120 THEN (* 120 ms pulse *)
            bDie_Air_Blast_Descaler_Cmd := FALSE;
            bDie_Water_Mist_Descaler_Cmd := FALSE;
            nFSM_PreviousState := 190;
            nFSM_State := 110; (* Loop back to Fast Approach for next bite *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    200: (* STATE 200: PRODUCING_PLANISHING - High-Speed Finishing Mode (80 strokes/min) *)
        rValve_PreFill_PreOpening_Pct := 20.0;
        rValve_Main_HighFlow_Logic_Pct := 60.0;
        IF nFSM_DwellTimer_ms >= 350 THEN
            nForging_Cycle_Stroke_Counter := nForging_Cycle_Stroke_Counter + 1;
            nFSM_DwellTimer_ms := 0;
            IF NOT bPress_Auto_Cycle_Start THEN
                nFSM_PreviousState := 200;
                nFSM_State := 40; (* Return to IDLE *)
                bPackML_State_Transition_Strobe := TRUE;
            END_IF;
        END_IF;

    210: (* STATE 210: TOOL_CHANGE_SHUTTLE - Automated Die Cassette Rotary Exchange *)
        rValve_Main_HighFlow_Logic_Pct := 0.0;
        rValve_PullBack_Servo_L_Pct := 0.0;
        rValve_PullBack_Servo_R_Pct := 0.0;
        IF nFSM_DwellTimer_ms >= 5000 THEN (* Cassette shuttle complete *)
            nFSM_PreviousState := 210;
            nFSM_State := 10; (* Return to Cleared/Homed *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    220: (* STATE 220: ABORTING_OVERTILT - PL e Safety Trip on Severe Ram Tilt Exceedance *)
        rValve_Main_HighFlow_Logic_Pct := 0.0;
        rValve_PreFill_PreOpening_Pct := 0.0;
        rValve_TiltBal_FL_Spool_Pct := 0.0;
        rValve_TiltBal_FR_Spool_Pct := 0.0;
        rValve_TiltBal_RL_Spool_Pct := 0.0;
        rValve_TiltBal_RR_Spool_Pct := 0.0;
        bSIF_WedgeLocks_Emergency_Engaged := TRUE; (* Slam mechanical wedges *)
        bSIF_Safety_Dump_Valves_Failsafe_Open := TRUE; (* Dump pressure *)
        IF nFSM_DwellTimer_ms >= 200 THEN
            nFSM_PreviousState := 220;
            nFSM_State := 230; (* Advance to ABORTED *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    230: (* STATE 230: ABORTED - Safe Emergency State, Wedges Locked, Pressure Dumped *)
        bSIF_WedgeLocks_Emergency_Engaged := TRUE;
        bSIF_Safety_Dump_Valves_Failsafe_Open := TRUE;
        IF bPress_Fault_Reset AND (rMeasured_Ram_Tilt_Magnitude_mm < rTrip_Tilt_H_mm) THEN
            nFSM_PreviousState := 230;
            nFSM_State := 240; (* Advance to RESETTING *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    240: (* STATE 240: RESETTING - Clearing Safety Faults, Re-Arming Safety Relays *)
        IF nFSM_DwellTimer_ms >= 500 THEN
            bSIF_Safety_Trip_Latched := FALSE;
            bSIF_WedgeLocks_Emergency_Engaged := FALSE;
            bSIF_Safety_Dump_Valves_Failsafe_Open := FALSE;
            nFSM_PreviousState := 240;
            nFSM_State := 10; (* Return to CLEARED_HOMED *)
            nFSM_DwellTimer_ms := 0;
            bPackML_State_Transition_Strobe := TRUE;
        END_IF;

    ELSE
        nFSM_PreviousState := nFSM_State;
        nFSM_State := 220; (* Unrecognized state: Abort *)
        nFSM_DwellTimer_ms := 0;
        bPackML_State_Transition_Strobe := TRUE;
END_CASE; (* END PACKML FINITE STATE MACHINE *)

nPackML_Current_State := nFSM_State;
nPackML_Previous_State := nFSM_PreviousState;

(* ==================================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                                 *)
(* ==================================================================================================================== *)
(* Structured multi-level alarm escalation adhering to ANSI/ISA-18.2 standards.                                         *)
(* Prevents nuisance alarm chattering via deadband hysteresis, provides priority tiering (Emergency / High / Medium),   *)
(* and populates industrial SCADA alarm bit words (dwAlarmWord1..8).                                                    *)
(* ==================================================================================================================== *)

dwAlarmWord1 := 16#00000000;
dwAlarmWord2 := 16#00000000;
dwAlarmWord3 := 16#00000000;
dwAlarmWord4 := 16#00000000;
dwAlarmWord5 := 16#00000000;
dwAlarmWord6 := 16#00000000;
dwAlarmWord7 := 16#00000000;
dwAlarmWord8 := 16#00000000;

(* --- ALARM GROUP 1: 4-CORNER RAM DYNAMIC TILT EXCEEDANCE (dwAlarmWord1) --- *)
(* HH Trip: > 0.50 mm (Emergency Abort PL e Trip) *)
IF rMeasured_Ram_Tilt_Magnitude_mm >= rTrip_Tilt_HH_mm THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Bit 0: Tilt High-High Emergency Abort *)
    bSIF_Safety_Trip_Latched := TRUE;
ELSIF rMeasured_Ram_Tilt_Magnitude_mm < (rTrip_Tilt_HH_mm - rDeadband_Tilt_mm) THEN
    dwAlarmWord1 := dwAlarmWord1 AND (NOT 16#00000001);
END_IF;

(* H Warning: > 0.20 mm (Advisory Balancing Slew Acceleration) *)
IF rMeasured_Ram_Tilt_Magnitude_mm >= rTrip_Tilt_H_mm THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; (* Bit 1: Tilt High Warning *)
ELSIF rMeasured_Ram_Tilt_Magnitude_mm < (rTrip_Tilt_H_mm - rDeadband_Tilt_mm) THEN
    dwAlarmWord1 := dwAlarmWord1 AND (NOT 16#00000002);
END_IF;

(* Transverse Pitch Specific Tilt *)
IF ABS(rMeasured_Ram_Tilt_X_Pitch_mm) >= rTrip_Tilt_H_mm THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; (* Bit 2: Pitch Dynamic Tilt High *)
END_IF;
(* Longitudinal Roll Specific Tilt *)
IF ABS(rMeasured_Ram_Tilt_Y_Roll_mm) >= rTrip_Tilt_H_mm THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; (* Bit 3: Roll Dynamic Tilt High *)
END_IF;

(* --- ALARM GROUP 2: MAIN HYDRAULIC CYLINDER OVERPRESSURE (dwAlarmWord2) --- *)
(* HH Trip: > 350.0 bar (Mechanical Relief Pressure Limit) *)
IF aX_Current[5] >= rTrip_Press_HH_bar THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; (* Bit 0: Main Cyl Pressure High-High Trip *)
    bSIF_Safety_Trip_Latched := TRUE;
ELSIF aX_Current[5] < (rTrip_Press_HH_bar - rDeadband_Press_bar) THEN
    dwAlarmWord2 := dwAlarmWord2 AND (NOT 16#00000001);
END_IF;

(* H Warning: > 320.0 bar (High Pressing Pressure Warning) *)
IF aX_Current[5] >= rTrip_Press_H_bar THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; (* Bit 1: Main Cyl Pressure High Warning *)
ELSIF aX_Current[5] < (rTrip_Press_H_bar - rDeadband_Press_bar) THEN
    dwAlarmWord2 := dwAlarmWord2 AND (NOT 16#00000002);
END_IF;

(* --- ALARM GROUP 3: ACCUMULATOR DEFICIT & HYDRAULIC FLUID OVERTEMP (dwAlarmWord3) --- *)
(* LL Trip: < 240.0 bar (Accumulator Severe Charge Loss) *)
IF aX_Current[8] <= rTrip_Accum_LL_bar THEN
    dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; (* Bit 0: Accumulator Pressure Low-Low *)
    bSIF_Safety_Trip_Latched := TRUE;
ELSIF aX_Current[8] > (rTrip_Accum_LL_bar + 10.0) THEN
    dwAlarmWord3 := dwAlarmWord3 AND (NOT 16#00000001);
END_IF;

(* L Warning: < 280.0 bar (Accumulator Pump Boost Warning) *)
IF aX_Current[8] <= rTrip_Accum_L_bar THEN
    dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; (* Bit 1: Accumulator Pressure Low Warning *)
ELSIF aX_Current[8] > (rTrip_Accum_L_bar + 10.0) THEN
    dwAlarmWord3 := dwAlarmWord3 AND (NOT 16#00000002);
END_IF;

(* HH Trip: > 65.0 deg C (Hydraulic Fluid Thermal Degradation) *)
IF rVoted_Oil_Temp_degC >= rTrip_Oil_Temp_HH_degC THEN
    dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; (* Bit 2: Fluid Temp High-High Trip *)
    bSIF_Safety_Trip_Latched := TRUE;
ELSIF rVoted_Oil_Temp_degC < (rTrip_Oil_Temp_HH_degC - 2.0) THEN
    dwAlarmWord3 := dwAlarmWord3 AND (NOT 16#00000004);
END_IF;

(* H Warning: > 55.0 deg C (Fluid Heat Exchanger Interlock) *)
IF rVoted_Oil_Temp_degC >= rTrip_Oil_Temp_H_degC THEN
    dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; (* Bit 3: Fluid Temp High Warning *)
ELSIF rVoted_Oil_Temp_degC < (rTrip_Oil_Temp_H_degC - 2.0) THEN
    dwAlarmWord3 := dwAlarmWord3 AND (NOT 16#00000008);
END_IF;

(* --- ALARM GROUP 4: ECCENTRIC LOAD OVERTURNING MOMENTS (dwAlarmWord4) --- *)
(* HH Trip: > 12500 kN*m (Guide Bushing Plastic Failure Hazard) *)
IF (ABS(rCalculated_Tilt_Moment_X_kNm) >= rTrip_Moment_HH_kNm) OR (ABS(rCalculated_Tilt_Moment_Y_kNm) >= rTrip_Moment_HH_kNm) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Bit 0: Overturning Moment High-High Trip *)
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;
(* H Warning: > 8500 kN*m (Die Friction Centering Advisory) *)
IF (ABS(rCalculated_Tilt_Moment_X_kNm) >= rTrip_Moment_H_kNm) OR (ABS(rCalculated_Tilt_Moment_Y_kNm) >= rTrip_Moment_H_kNm) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Bit 1: Overturning Moment High Warning *)
END_IF;

(* --- ALARM GROUP 5: 2oo3 TMR SENSOR DISCREPANCY & DEGRADED MODES (dwAlarmWord5) --- *)
IF bDegraded_1oo2_LVDT_FL THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; END_IF; (* Bit 0: FL LVDT Degraded *)
IF bDegraded_1oo2_LVDT_FR THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; END_IF; (* Bit 1: FR LVDT Degraded *)
IF bDegraded_1oo2_LVDT_RL THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000004; END_IF; (* Bit 2: RL LVDT Degraded *)
IF bDegraded_1oo2_LVDT_RR THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000008; END_IF; (* Bit 3: RR LVDT Degraded *)
IF bDegraded_1oo2_PT_Cyl1 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000010; END_IF; (* Bit 4: Cyl1 PT Degraded *)
IF bDegraded_1oo2_PT_Cyl2 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000020; END_IF; (* Bit 5: Cyl2 PT Degraded *)
IF bDegraded_1oo2_PT_Cyl3 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000040; END_IF; (* Bit 6: Cyl3 PT Degraded *)
IF bDegraded_1oo2_LC_Manip THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000080; END_IF; (* Bit 7: Manip LC Degraded *)
IF bDegraded_1oo2_RTD_Oil THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000100; END_IF; (* Bit 8: Oil RTD Degraded *)
IF bDegraded_1oo2_PT_Accum THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000200; END_IF; (* Bit 9: Accum PT Degraded *)

(* --- ALARM GROUP 6: 120-TON MANIPULATOR SYNCHRONIZATION ALARMS (dwAlarmWord6) --- *)
(* Grip Force Loss: < 200 kN during active pass *)
IF (rVoted_Manip_GripForce_kN < 200.0) AND (nFSM_State = 130) THEN
    dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; (* Bit 0: Manipulator Grip Force Low *)
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;
(* Manipulator In-Position Timeout *)
IF (nFSM_State = 180) AND (nFSM_DwellTimer_ms > 2500) AND (NOT bManip_In_Position_Strobe) THEN
    dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; (* Bit 1: Manipulator Indexing Timeout *)
END_IF;

(* --- ALARM GROUP 7: FAST DECOMPRESSION TIME ENVELOPE VIOLATIONS (dwAlarmWord7) --- *)
(* Decompression exceeded target 20ms envelope *)
IF (nFSM_State = 160) AND (nDecompression_Timer_ms > 25) AND (NOT bDecompression_Complete) THEN
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; (* Bit 0: Decompression Duration Warning (>25ms) *)
END_IF;
IF (nFSM_State = 160) AND (nDecompression_Timer_ms > 40) THEN
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; (* Bit 1: Decompression Trapped Volume Fault (>40ms) *)
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;

(* --- ALARM GROUP 8: ISO 13849-1 CATEGORY 4 PL e SAFETY SYSTEM TRIPS (dwAlarmWord8) --- *)
IF NOT bSafety_E_Stop_Master_Circuit_OK THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF; (* Bit 0: Master E-Stop *)
IF NOT bSafety_Light_Curtain_Clear THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF; (* Bit 1: Light Curtain *)
IF NOT bSafety_Pit_Radar_Zone_Clear THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF; (* Bit 2: Safety Radar Pit *)
IF NOT bSafety_Operator_Shield_Locked THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; END_IF; (* Bit 3: Operator Shield Door *)
IF bSIF_WedgeLocks_Emergency_Engaged THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000010; END_IF; (* Bit 4: Wedge Locks Slid *)
IF bSIF_Safety_Dump_Valves_Failsafe_Open THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000020; END_IF; (* Bit 5: Dump Valves Deenergized *)
IF bSIF_Safety_Trip_Latched THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000040; END_IF; (* Bit 6: Safety Trip Latched *)

(* ==================================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)
(* ==================================================================================================================== *)
(* Cat 4 / PL e dual-channel architecture requiring 100% diagnostic coverage and hardware fault tolerance (HFT=1).       *)
(* Cross-checks dual safety channels, verifies rapid anti-drop wedge engagement, and commands fast safety dump valves.   *)
(* ==================================================================================================================== *)

(* --- 6.1 DUAL-CHANNEL RAM ANTI-DROP MECHANICAL WEDGE LOCK VERIFICATION --- *)
IF bSafety_DualCh_WedgeLock_Engaged_ChA <> bSafety_DualCh_WedgeLock_Engaged_ChB THEN
    (* Cross-channel discrepancy detected on mechanical wedge position switches *)
    bSIF_Safety_Trip_Latched := TRUE;
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000080; (* Bit 7: Wedge Lock ChA/ChB Discrepancy *)
END_IF;

(* --- 6.2 DUAL-CHANNEL HYDRAULIC PRESSURE DUMP VALVE PROOF VERIFICATION --- *)
IF bSafety_Dump_Valves_Deenergized_ChA <> bSafety_Dump_Valves_Deenergized_ChB THEN
    (* Cross-channel discrepancy detected on safety dump valve spool positions *)
    bSIF_Safety_Trip_Latched := TRUE;
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000100; (* Bit 8: Dump Valve ChA/ChB Discrepancy *)
END_IF;

(* --- 6.3 MASTER EMERGENCY STOP & PIT PERIMETER RADAR TRIP LOGIC --- *)
IF (NOT bSafety_E_Stop_Master_Circuit_OK) OR
   (NOT bSafety_Pit_Radar_Zone_Clear) OR
   (NOT bSafety_Light_Curtain_Clear) OR
   (NOT bSafety_Operator_Shield_Locked) THEN
    bSIF_Safety_Trip_Latched := TRUE;
END_IF;

(* --- 6.4 FAILSAFE ACTUATION UPON LATCHED SAFETY TRIP --- *)
IF bSIF_Safety_Trip_Latched THEN
    (* Instantly slam dual mechanical anti-drop wedge locks under ram lugs (< 30 ms) *)
    bSIF_WedgeLocks_Emergency_Engaged := TRUE;
    (* De-energize quad-redundant safety dump cartridge logic valves *)
    bSIF_Safety_Dump_Valves_Failsafe_Open := TRUE;
    (* Force all proportional servo valve spool commands to safe null position *)
    rValve_Main_HighFlow_Logic_Pct := 0.0;
    rValve_PreFill_PreOpening_Pct := 0.0;
    rValve_TiltBal_FL_Spool_Pct := 0.0;
    rValve_TiltBal_FR_Spool_Pct := 0.0;
    rValve_TiltBal_RL_Spool_Pct := 0.0;
    rValve_TiltBal_RR_Spool_Pct := 0.0;
    rValve_PullBack_Servo_L_Pct := 0.0;
    rValve_PullBack_Servo_R_Pct := 0.0;
    rValve_Decompress_Stage1_Pct := 100.0; (* Full open dump to tank *)
    rValve_Decompress_Stage2_Pct := 100.0;
    rValve_Decompress_Stage3_Pct := 100.0;
    rValve_Decompress_Stage4_Dump_Pct := 100.0;
    bManip_Permit_Advance_Stroke := FALSE;
    bManip_Permit_Rotate_Step := FALSE;
    bDie_Air_Blast_Descaler_Cmd := FALSE;
    bDie_Water_Mist_Descaler_Cmd := FALSE;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATISTICAL PROCESS CONTROL (SPC)                     *)
(* ==================================================================================================================== *)
(* Packs system telemetry into IEEE/IEC standard 32-bit DWORD registers for SCADA/MES historians,                       *)
(* and evaluates online process capability metrics (Cp, Cpk) across forged billet thickness and ram leveling parallelism.*)
(* ==================================================================================================================== *)

(* --- 7.1 STATUS WORD 1: SYSTEM MODES & PERMISSIVES (dwStatusWord1) --- *)
dwStatusWord1 := 16#00000000;
IF bPress_Master_Enable THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF; (* Bit 0: Master Enable *)
IF bPress_Auto_Cycle_Start THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF; (* Bit 1: Auto Cycle Active *)
IF bPress_Cycle_Pause THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF; (* Bit 2: Press Paused *)
IF bCold_Start_Done THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF; (* Bit 3: Cold Start Homed *)
IF rVoted_Accum_Bank_Press_bar >= rTrip_Accum_L_bar THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF; (* Bit 4: Accumulator Charged *)
IF bManip_In_Position_Strobe THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF; (* Bit 5: Manipulator In Position *)
IF bManip_Rotation_Complete_Strobe THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF; (* Bit 6: Rotation Complete *)
IF nOperational_Mode_Cmd = 1 THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF; (* Bit 8: Cogging Mode *)
IF nOperational_Mode_Cmd = 2 THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF; (* Bit 9: Planishing Mode *)
IF nOperational_Mode_Cmd = 3 THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF; (* Bit 10: Upsetting Mode *)
IF nOperational_Mode_Cmd = 4 THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF; (* Bit 11: Tool Calibration *)

(* --- 7.2 STATUS WORD 2: HYDRAULIC VALVES & ACTUATION STATES (dwStatusWord2) --- *)
dwStatusWord2 := 16#00000000;
IF rValve_Main_HighFlow_Logic_Pct > 5.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF; (* Bit 0: Main Logic Valve Open *)
IF rValve_PreFill_PreOpening_Pct > 5.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF; (* Bit 1: Pre-Fill Valve Open *)
IF (rValve_PullBack_Servo_L_Pct > 5.0) OR (rValve_PullBack_Servo_R_Pct > 5.0) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF; (* Bit 2: Pull-Back Lift Active *)
IF rValve_Decompress_Stage1_Pct > 5.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF; (* Bit 3: Decompress Stage 1 Active *)
IF rValve_Decompress_Stage2_Pct > 5.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF; (* Bit 4: Decompress Stage 2 Active *)
IF rValve_Decompress_Stage3_Pct > 5.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF; (* Bit 5: Decompress Stage 3 Active *)
IF rValve_Decompress_Stage4_Dump_Pct > 5.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF; (* Bit 6: Decompress Stage 4 Active *)
IF bDecompression_Complete THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF; (* Bit 7: Decompression Complete *)
IF bIngot_Contact_Detected THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF; (* Bit 8: Ingot Contact Touched *)

(* --- 7.3 STATUS WORD 3: PACKML STATES & DESCALING (dwStatusWord3) --- *)
dwStatusWord3 := 16#00000000;
IF bManip_Permit_Advance_Stroke THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF; (* Bit 0: Manipulator Feed Permitted *)
IF bManip_Permit_Rotate_Step THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF; (* Bit 1: Manipulator Turn Permitted *)
IF bDie_Air_Blast_Descaler_Cmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF; (* Bit 2: Descaling Air Jet Active *)
IF bDie_Water_Mist_Descaler_Cmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF; (* Bit 3: Descaling Water Jet Active *)
IF bDie_Graphite_Lubrication_Pulse THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF; (* Bit 4: Die Lubricant Pulse *)
IF nFSM_State = 130 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF; (* Bit 5: Active Cogging Press Stroke *)
IF nFSM_State = 140 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF; (* Bit 6: Die Dwell Sizing *)
IF nFSM_State = 170 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000080; END_IF; (* Bit 7: Fast Ram Return Lift *)

(* --- 7.4 STATUS WORD 4: SAFETY INTERLOCK STATUS (dwStatusWord4) --- *)
dwStatusWord4 := 16#00000000;
IF bSafety_E_Stop_Master_Circuit_OK THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF; (* Bit 0: E-Stop Circuit OK *)
IF bSafety_Light_Curtain_Clear THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF; (* Bit 1: Light Curtain Clear *)
IF bSafety_Pit_Radar_Zone_Clear THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF; (* Bit 2: Pit Radar Clear *)
IF bSafety_Operator_Shield_Locked THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF; (* Bit 3: Shield Door Locked *)
IF NOT bSIF_WedgeLocks_Emergency_Engaged THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF; (* Bit 4: Wedges Disengaged *)
IF NOT bSIF_Safety_Dump_Valves_Failsafe_Open THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF; (* Bit 5: Dump Valves Energized *)
IF NOT bSIF_Safety_Trip_Latched THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF; (* Bit 6: SIF Trip Clear *)

(* --- 7.5 REAL-TIME STATISTICAL PROCESS CONTROL (SPC) METRICS --- *)
(* Sample Trigger: When ram finishes pressing dwell (transition 140 -> 150) *)
IF (nFSM_PreviousState = 140) AND (nFSM_State = 150) AND bPackML_State_Transition_Strobe THEN
    (* 1. Evict Old Sample from FIFO Buffers *)
    rTemp1 := aThickness_Sample_Buffer[nSPC_Sample_Pointer]; (* Old Thickness Sample *)
    rTemp2 := aTilt_Sample_Buffer[nSPC_Sample_Pointer];      (* Old Tilt Sample *)
    rSPC_Thickness_Sum := rSPC_Thickness_Sum - rTemp1;
    rSPC_Thickness_SumSq := rSPC_Thickness_SumSq - (rTemp1 * rTemp1);
    rSPC_Tilt_Sum := rSPC_Tilt_Sum - rTemp2;
    rSPC_Tilt_SumSq := rSPC_Tilt_SumSq - (rTemp2 * rTemp2);
    
    (* 2. Insert New Sample into FIFO Buffers *)
    rTemp3 := aX_Current[1]; (* Instantaneous Forged Height Z_ram [mm] *)
    rTemp4 := rMeasured_Ram_Tilt_Magnitude_mm; (* Instantaneous Ram Tilt [mm] *)
    aThickness_Sample_Buffer[nSPC_Sample_Pointer] := rTemp3;
    aTilt_Sample_Buffer[nSPC_Sample_Pointer] := rTemp4;
    rSPC_Thickness_Sum := rSPC_Thickness_Sum + rTemp3;
    rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + (rTemp3 * rTemp3);
    rSPC_Tilt_Sum := rSPC_Tilt_Sum + rTemp4;
    rSPC_Tilt_SumSq := rSPC_Tilt_SumSq + (rTemp4 * rTemp4);
    
    (* 3. Advance FIFO Circular Index Pointer *)
    nSPC_Sample_Pointer := nSPC_Sample_Pointer + 1;
    IF nSPC_Sample_Pointer > 32 THEN
        nSPC_Sample_Pointer := 1;
    END_IF;
    
    (* 4. Compute Sample Means: mu = Sum / N *)
    rSPC_Forged_Thickness_Mean_mm := rSPC_Thickness_Sum / 32.0;
    rTemp5 := rSPC_Tilt_Sum / 32.0; (* Tilt Mean *)
    
    (* 5. Compute Sample Variances: s^2 = (SumSq - (Sum^2 / N)) / (N - 1) *)
    rTemp6 := (rSPC_Thickness_SumSq - ((rSPC_Thickness_Sum * rSPC_Thickness_Sum) / 32.0)) / 31.0;
    IF rTemp6 > 0.00001 THEN
        rSPC_Forged_Thickness_StdDev_mm := SQRT(rTemp6);
    ELSE
        rSPC_Forged_Thickness_StdDev_mm := 0.05;
    END_IF;
    
    rTemp7 := (rSPC_Tilt_SumSq - ((rSPC_Tilt_Sum * rSPC_Tilt_Sum) / 32.0)) / 31.0;
    IF rTemp7 > 0.00001 THEN
        rTemp8 := SQRT(rTemp7); (* Tilt StdDev *)
    ELSE
        rTemp8 := 0.02;
    END_IF;
    
    (* 6. Process Capability Cpk for Forged Thickness *)
    (* USL = Target + 1.50 mm,  LSL = Target - 1.50 mm *)
    rTemp1 := ((rTarget_Forged_Thickness_mm + 1.50) - rSPC_Forged_Thickness_Mean_mm) / (3.0 * rSPC_Forged_Thickness_StdDev_mm); (* Cpu *)
    rTemp2 := (rSPC_Forged_Thickness_Mean_mm - (rTarget_Forged_Thickness_mm - 1.50)) / (3.0 * rSPC_Forged_Thickness_StdDev_mm); (* Cpl *)
    IF rTemp1 < rTemp2 THEN
        rSPC_Forged_Thickness_Cpk := rTemp1;
    ELSE
        rSPC_Forged_Thickness_Cpk := rTemp2;
    END_IF;
    IF rSPC_Forged_Thickness_Cpk < 0.0 THEN rSPC_Forged_Thickness_Cpk := 0.0; END_IF;
    
    (* 7. Process Capability Cpk for Ram Parallelism Leveling *)
    (* USL = 0.20 mm, Target = 0.00 mm *)
    rSPC_Ram_Parallelism_Cpk := (0.20 - rTemp5) / (3.0 * rTemp8);
    IF rSPC_Ram_Parallelism_Cpk < 0.0 THEN rSPC_Ram_Parallelism_Cpk := 0.0; END_IF;
END_IF;

END_FUNCTION_BLOCK
