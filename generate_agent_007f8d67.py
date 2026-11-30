import os
import json
import uuid
import re

AGENT_UUID = "007f8d67"
TARGET_FILENAME = f"data/swarm_raw/agent_{AGENT_UUID}.json"

USER_PROMPT = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

Your goal: Generate an ultra-dense, mathematically complete, production-grade IEC 61131-3 Function Block dataset for:
**Domain Sector**: Electronics & Semiconductor Packaging
**Equipment**: Ultra-High-Speed Multi-Head Rotary SMT Pick-and-Place Mounter (100,000 cph) with High-Speed On-the-Fly Optical Vision Alignment & Dynamic Smart Tape Feeder Pacing
**Target Function Block**: `FB_Electronics_SMT_PickAndPlace_MultiHeadPacing`

### Architecture & Requirements
1. **Discrete State-Space Model ($T_s = 0.001\\text{ s}$ / $1.0\\text{ ms}$)**:
   - 4 States: Turret direct-drive angular velocity tracking error [deg/s], Linear gantry X-axis carriage displacement error [um], Linear gantry Y-axis cross-beam displacement error [um], Rotary turret active pick cup vacuum chamber pressure error [bar].
   - 4 Control Inputs: Turret torque motor drive current command [A], Gantry X-axis linear brushless motor thrust force [N], Gantry Y-axis linear brushless motor thrust force [N], High-speed proportional vacuum solenoid PWM duty [%].
   - 4 Measured Outputs: Turret angular velocity feedback [deg/s], Gantry X optical linear scale position [um], Gantry Y optical linear scale position [um], 2oo3 TMR voted vacuum pick pressure [bar].
   - Fully unrolled 4x4 matrix A, 4x4 matrix B, 4x4 matrix C, 4x4 matrix D, and 4x4 Kalman innovation gain matrix L.
2. **Model Predictive Control (MPC)**:
   - 10 unrolled iterations of Projected Gradient Descent (PGD).
   - Quadratic penalties $Q, R, P, S$ on vibration jerk minimization, high-speed settling, actuator slew limits, on-the-fly vision strobe latency compensation (< 0.1 ms), and dynamic smart tape feeder pacing.
3. **2oo3 Triple Modular Redundancy (TMR)**:
   - Vacuum pressure transducers PT-VAC-A, PT-VAC-B, PT-VAC-C on main pick distributor manifold and PT-AIR-A, PT-AIR-B, PT-AIR-C on pneumatic supply header.
   - 5.0 ms debounce persistence discrepancy timers, bumpless degradation: 3 healthy median -> 2 healthy average -> 1 healthy fallback -> Fail-safe trip.
4. **12-Stage Deterministic Production FSM (PackML)**:
   - Stages: STAGE_01_TURRET_HOMING, STAGE_02_FEEDER_PITCH_SYNC, STAGE_03_FEEDER_READY_INTERLOCK, STAGE_04_VACUUM_PICK, STAGE_05_NOZZLE_ROTARY_SWEEP, STAGE_06_ON_THE_FLY_VISION_STROBE, STAGE_07_COMPONENT_OFFSET_CALCULATE, STAGE_08_GANTRY_FLYING_INTERPOLATION, STAGE_09_COMPONENT_PLACE, STAGE_10_BLOW_OFF_SEAT, STAGE_11_REJECT_PURGE, STAGE_12_CYCLE_COMPLETE_PACING (plus STAGE_99_FAULT_EMERGENCY).
5. **ANSI/ISA-18.2 Process Alarms & 32-Bit Telemetry**:
   - 8 critical monitored process loops with HH, H, L, LL limits, deadbands (0.05 bar, 5.0 um, 2.0 deg C, 0.2 N, 1.0 N), alarm acknowledge, and first-out latching.
   - 5x 32-bit bit-packed fieldbus telemetry words: dw_Status_Word_1, dw_Status_Word_2, dw_Alarm_Word_1, dw_Alarm_Word_2, dw_Quality_Word_1."""

def generate_st_code():
    parts = []

    # =========================================================================
    # PART 1: FUNCTION BLOCK HEADER & ARCHITECTURAL COMMENT
    # =========================================================================
    parts.append("""FUNCTION_BLOCK FB_Electronics_SMT_PickAndPlace_MultiHeadPacing
(*
====================================================================================================
 CYBER-PHYSICAL SYSTEM ARCHITECTURE SPECIFICATION
 DOMAIN: ELECTRONICS & SEMICONDUCTOR PACKAGING / HIGH-SPEED SURFACE MOUNT TECHNOLOGY (SMT)
 SYSTEM: ULTRA-HIGH-SPEED MULTI-HEAD ROTARY SMT PICK-AND-PLACE MOUNTER (100,000 CPH)
         WITH HIGH-SPEED ON-THE-FLY OPTICAL VISION ALIGNMENT & DYNAMIC SMART TAPE FEEDER PACING
 TARGET FUNCTION BLOCK: FB_Electronics_SMT_PickAndPlace_MultiHeadPacing
 STANDARD COMPLIANCE: IEC 61131-3 3RD ED., ANSI/ISA-18.2-2016, IPC-9850, IPC-A-610 CLASS 3,
                      IEC 61508 SIL-3, ISO 13849-1 PLe CATEGORY 4, OMAC PACKML TR88.00.02
 DISCRETE SAMPLE TIME: Ts = 0.0010 s (1.000 ms DETERMINISTIC HARD REAL-TIME SERVO TASK SCAN)

 ELECTRO-MECHANICAL & CYBER-PHYSICAL SYSTEM PARAMETERS:
   - Target Production Throughput: 100,000 components/hour (CPH) -> 27.78 placements/s (36.00 ms/comp)
   - Rotary Turret Architecture: 16-nozzle star-wheel rotary indexing turret (22.50 deg nozzle pitch)
   - Turret Direct-Drive Motor: Frameless torque motor with 24-bit optical absolute encoder (0.00002 deg)
     * Continuous Operating Speed: 625.0 deg/s indexing cruise
     * Peak Torque: 45.0 Nm, Max Phase Current: 25.0 A
   - Overhead Linear Gantry Motion System:
     * Dual ironless direct-drive linear synchronous motors (X-axis carriage and Y-axis bridge beam)
     * Peak Gantry Acceleration: 45.0 m/s2 (4.6 G dynamic capability)
     * Peak Linear Velocity: 3.50 m/s with 5th-order jerk-limited polynomial S-curve trajectory
     * Position Measurement: Renishaw high-speed optical linear scales (0.05 um / 50 nm resolution)
   - Individual Nozzle Vertical & Rotational Spindles:
     * 16 independent voice-coil linear vertical Z actuators with integrated micro-piezo force sensing
     * Landing force closed-loop dynamic regulation: 0.2 to 4.0 N target programmable landing force
     * Micro-stepping harmonic theta drive per nozzle for sub-degree component orientation correction
   - On-the-Fly Flying Optical CMOS Vision Subsystem:
     * Telecentric line-scan and area-scan optical CMOS sensor array
     * Nanosecond pulsed multi-wavelength LED strobe (< 5 us pulse width, strobe sync jitter < 50 ns)
     * Real-time FPGA coprocessor executing sub-pixel edge detection and centroid regression at full flight
     * Centroid offset extraction (dx, dy, dtheta) with flight velocity and latency compensation (< 0.1 ms)
     * Automated reject inspection: Chipped die, tombstoning, billboarding, reversed polarity, missing pin
   - Dynamic Smart Tape Feeders:
     * High-speed motorized smart tape feeders with micro-stepper indexer and closed-loop optical gear
     * Predictive pacing algorithm dynamically adjusts tape index velocity to meet arriving nozzle pocket
     * Active peel-off foil tension regulation with load-cell feedback (3.0 to 12.0 N)
   - Pneumatic Vacuum & Blow-Off System:
     * 2oo3 Triple Modular Redundant (TMR) piezoresistive vacuum transducers on main vacuum manifold
     * High-speed proportional vacuum solenoid valve with 1.2 ms response time
     * Multi-stage Venturi vacuum ejector generating -0.85 bar nominal grip vacuum
     * Positive seating blow-off pulse (+0.35 bar, 3.5 ms duration) for zero-disturbance paste deposition
====================================================================================================
*)
VAR_INPUT
    (* Master System Commands & Safety Interlocks *)
    b_Enable                    : BOOL; (* Master Automation System Enable Signal [BOOL] *)
    b_Reset                     : BOOL; (* Master Fault Acknowledge and Alarm Reset Pulse [BOOL] *)
    b_Safety_Gate_Closed        : BOOL; (* Interlocked Enclosure Guard Door Safety Circuit [BOOL] *)
    b_EStop_Ok                  : BOOL; (* Hardwired Emergency Stop Circuit Healthy Status [BOOL] *)
    b_Air_Supply_Permissive     : BOOL; (* Pneumatic Supply Pressure Switch Healthy Permissive [BOOL] *)
    b_PCB_Clamped_In_Place      : BOOL; (* Automatic Conveyor Board Clamping & Support Pin Engaged [BOOL] *)

    (* 2oo3 TMR Triple Redundant Vacuum Pick Pressure Transducers [bar] *)
    r_Vac_Press_A               : REAL; (* Vacuum Transducer A at Main Distributor Manifold [bar] *)
    r_Vac_Press_B               : REAL; (* Vacuum Transducer B at Main Distributor Manifold [bar] *)
    r_Vac_Press_C               : REAL; (* Vacuum Transducer C at Main Distributor Manifold [bar] *)
    b_Vac_Trans_A_Valid         : BOOL; (* Transducer A NAMUR NE43 Channel Integrity Status [BOOL] *)
    b_Vac_Trans_B_Valid         : BOOL; (* Transducer B NAMUR NE43 Channel Integrity Status [BOOL] *)
    b_Vac_Trans_C_Valid         : BOOL; (* Transducer C NAMUR NE43 Channel Integrity Status [BOOL] *)

    (* 2oo3 TMR Pneumatic Supply Pressure Transducers [bar] *)
    r_Air_Press_A               : REAL; (* Pneumatic Main Header Pressure Transducer PT-101A [bar] *)
    r_Air_Press_B               : REAL; (* Pneumatic Main Header Pressure Transducer PT-101B [bar] *)
    r_Air_Press_C               : REAL; (* Pneumatic Main Header Pressure Transducer PT-101C [bar] *)
    b_Air_Trans_A_Valid         : BOOL; (* Pressure Transducer PT-101A Health Diagnostic Status [BOOL] *)
    b_Air_Trans_B_Valid         : BOOL; (* Pressure Transducer PT-101B Health Diagnostic Status [BOOL] *)
    b_Air_Trans_C_Valid         : BOOL; (* Pressure Transducer PT-101C Health Diagnostic Status [BOOL] *)

    (* Rotary Turret Kinematic Feedback *)
    r_Turret_Angular_Pos        : REAL; (* 24-Bit Absolute Optical Encoder Turret Angular Position [deg] *)
    r_Turret_Angular_Vel        : REAL; (* Rotary Turret Angular Velocity Feedback [deg/s] *)
    r_Turret_Motor_Current      : REAL; (* Direct-Drive Turret Motor Phase Current Feedback [A] *)
    r_Turret_Motor_Temp         : REAL; (* Turret Direct-Drive Torque Motor Winding Temperature [deg C] *)

    (* Linear Gantry X-Y Kinematic Feedback *)
    r_Gantry_Linear_Pos_X       : REAL; (* Linear Optical Scale Gantry X-Axis Position [um] *)
    r_Gantry_Linear_Vel_X       : REAL; (* Gantry X-Axis Linear Velocity Feedback [mm/s] *)
    r_Gantry_Linear_Pos_Y       : REAL; (* Linear Optical Scale Gantry Y-Axis Position [um] *)
    r_Gantry_Linear_Vel_Y       : REAL; (* Gantry Y-Axis Linear Velocity Feedback [mm/s] *)
    r_Gantry_Motor_X_Temp       : REAL; (* Gantry X-Axis Ironless Linear Motor Core Temperature [deg C] *)
    r_Gantry_Motor_Y_Temp       : REAL; (* Gantry Y-Axis Ironless Linear Motor Core Temperature [deg C] *)

    (* Active Nozzle Z-Axis & Dynamic Touchdown Force Feedback *)
    r_Nozzle_Z_Height           : REAL; (* Active Selected Nozzle Vertical Linear Displacement [mm] *)
    r_Nozzle_Touchdown_Force    : REAL; (* Piezoelectric Dynamic Placement Touchdown Force [N] *)
    r_Nozzle_Theta_Pos          : REAL; (* Active Nozzle Micro-Spindle Component Alignment Angle [deg] *)

    (* High-Speed On-the-Fly Optical Vision Coprocessor Signals *)
    b_Vision_Inspection_Done    : BOOL; (* FPGA Vision Coprocessor Image Processing Complete Strobe [BOOL] *)
    b_Vision_Component_Pass     : BOOL; (* Vision Optical Inspection Dimensional Pass/Accept Flag [BOOL] *)
    r_Vision_Offset_X           : REAL; (* Flying Vision Measured Component Centroid Delta X [um] *)
    r_Vision_Offset_Y           : REAL; (* Flying Vision Measured Component Centroid Delta Y [um] *)
    r_Vision_Offset_Theta       : REAL; (* Flying Vision Measured Component Angular Skew Delta Theta [deg] *)
    r_Vision_Component_Length   : REAL; (* Vision Optical Measured Component Body Length [mm] *)
    r_Vision_Component_Width    : REAL; (* Vision Optical Measured Component Body Width [mm] *)
    b_Vision_Tombstone_Detected : BOOL; (* Vision Detection of Severely Tilted or Tombstoned Part [BOOL] *)
    b_Vision_Chipped_Die        : BOOL; (* Vision Surface Defect or Chipped Silicon Die Detected [BOOL] *)

    (* Smart Dynamic Tape Feeder Interface *)
    r_Feeder_Tape_Position      : REAL; (* Smart Tape Feeder Micro-Stepper Displacement [mm] *)
    r_Feeder_Tape_Tension       : REAL; (* Carrier Tape Web Tension Load Cell [N] *)
    b_Feeder_Part_Present       : BOOL; (* Optical Pocket Part Detection Sensor [BOOL] *)
    b_Feeder_Sprocket_Sync      : BOOL; (* Feeder Tape Sprocket Hole Optical Alignment Sensor [BOOL] *)
    b_Feeder_Pitch_Locked       : BOOL; (* Feeder Micro-Pitch Electronic Gearbox Locked [BOOL] *)

    (* Operational Throughput & Production Setpoints *)
    r_Target_CPH_Setpoint       : REAL; (* Target Production Line Placement Speed Setpoint [cph] *)
    r_Placement_Force_Setpoint  : REAL; (* Target Solder Paste Landing Force Setpoint [N] *)
    r_Target_PCB_Coord_X        : REAL; (* Target Placement Location Pad X on Board [um] *)
    r_Target_PCB_Coord_Y        : REAL; (* Target Placement Location Pad Y on Board [um] *)
    r_Target_PCB_Theta          : REAL; (* Target Placement Component Orientation Angle [deg] *)
    i_Active_Nozzle_ID          : INT;  (* Active Nozzle Index on Turret (1 to 16) [INT] *)
    i_Active_Feeder_Lane        : INT;  (* Active Smart Feeder Lane Index (1 to 64) [INT] *)
END_VAR

VAR_OUTPUT
    (* Primary Machine Operational Status Flags *)
    b_Ready                     : BOOL; (* SMT Mounter Ready for Real-Time Execution [BOOL] *)
    b_Active                    : BOOL; (* High-Speed Pick and Place Engine in Active Motion [BOOL] *)
    b_Fault                     : BOOL; (* Critical Hardware, Safety, or Motion Boundary Fault [BOOL] *)
    b_Warning                   : BOOL; (* Advisory Warning or Performance Degradation Flag [BOOL] *)
    b_Pacing_Synchronized       : BOOL; (* Turret-to-Feeder Dynamic Pacing Fully Synchronized [BOOL] *)

    (* High-Speed Servo Actuator Output Commands *)
    r_Turret_Torque_Cmd         : REAL; (* Direct-Drive Turret Motor Current Command [A] *)
    r_Gantry_Force_Cmd_X        : REAL; (* Gantry X-Axis Linear Brushless Motor Thrust Force [N] *)
    r_Gantry_Force_Cmd_Y        : REAL; (* Gantry Y-Axis Linear Brushless Motor Thrust Force [N] *)
    r_Nozzle_Z_Force_Cmd        : REAL; (* Nozzle Voice-Coil Vertical Force / Current Command [N] *)
    r_Nozzle_Theta_Cmd          : REAL; (* Nozzle Micro-Spindle Angular Correction Setpoint [deg] *)

    (* Pneumatic Solenoid & Optical Trigger Outputs *)
    r_Vacuum_Valve_Duty         : REAL; (* High-Speed Proportional Vacuum Solenoid Valve PWM [%] *)
    b_Vacuum_Solenoid_On        : BOOL; (* Main Vacuum Pilot Valve Energization Command [BOOL] *)
    b_BlowOff_Solenoid          : BOOL; (* Positive Air Puff Seating Blow-off Solenoid Pulse [BOOL] *)
    b_Vision_Strobe_Trigger     : BOOL; (* Ultra-Fast Telecentric Optical Strobe Camera Trigger [BOOL] *)
    b_Purge_Diverter_Active     : BOOL; (* Component Reject Purge Vacuum/Blow-off Chute Eject [BOOL] *)

    (* Smart Feeder Pacing Output Commands *)
    r_Feeder_Velocity_Cmd       : REAL; (* Smart Tape Feeder Micro-Stepper Velocity Setpoint [mm/s] *)
    b_Feeder_Index_Pulse        : BOOL; (* Tape Feeder Next Pitch Indexing Clock Step [BOOL] *)
    b_Feeder_Tension_Release    : BOOL; (* Cover Tape Peeler Brake Release Command [BOOL] *)

    (* Statistical Process Quality & Telemetry Metrics *)
    r_Estimated_CPH             : REAL; (* Real-Time Measured Component Placement Throughput [cph] *)
    r_Mean_Placement_Error_X    : REAL; (* Running Statistical Placement Deviation Delta X [um] *)
    r_Mean_Placement_Error_Y    : REAL; (* Running Statistical Placement Deviation Delta Y [um] *)
    r_Mean_Placement_Error_Th   : REAL; (* Running Statistical Placement Angular Deviation [deg] *)
    r_Voted_Vacuum_Pressure     : REAL; (* 2oo3 TMR Voted Main Pick Vacuum Pressure [bar] *)
    r_Voted_Air_Pressure        : REAL; (* 2oo3 TMR Voted Main Pneumatic Supply Pressure [bar] *)
    di_Total_Components_Placed  : DINT; (* Total Cumulative Successfully Placed Components [DINT] *)
    di_Total_Components_Picked  : DINT; (* Total Cumulative Feeder Pick Attempts [DINT] *)
    di_Total_Components_Purged  : DINT; (* Total Cumulative Defective / Purged Components [DINT] *)
    r_Placement_Yield_Pct       : REAL; (* Overall First-Pass Pick-and-Place Yield Percentage [%] *)

    (* ANSI/ISA-18.2 Fieldbus Bit-Packed Telemetry Words *)
    dw_Status_Word_1            : DWORD; (* Primary Fieldbus Telemetry Operational Status Bitmask [DWORD] *)
    dw_Status_Word_2            : DWORD; (* Secondary Machine State & PackML Stage Bitmask [DWORD] *)
    dw_Alarm_Word_1             : DWORD; (* ISA-18.2 Critical High-Priority Alarm Bitmask [DWORD] *)
    dw_Alarm_Word_2             : DWORD; (* ISA-18.2 Advisory & Maintenance Warning Bitmask [DWORD] *)
    dw_Quality_Word_1           : DWORD; (* Real-Time Placement Accuracy & Yield Bitmask [DWORD] *)
END_VAR

VAR
    (* --- DISCRETE REAL-TIME EXECUTION CLOCK --- *)
    r_Ts                        : REAL := 0.0010; (* Controller Scan Sample Time Ts = 1.0 ms [s] *)

    (* --- 2oo3 TMR VACUUM TRANSDUCER VOTING INTERNAL REGISTERS --- *)
    b_Vac_A_Valid_Internal      : BOOL; (* Evaluated Health Range for Vacuum Transducer A [BOOL] *)
    b_Vac_B_Valid_Internal      : BOOL; (* Evaluated Health Range for Vacuum Transducer B [BOOL] *)
    b_Vac_C_Valid_Internal      : BOOL; (* Evaluated Health Range for Vacuum Transducer C [BOOL] *)
    r_Vac_Discrep_AB            : REAL; (* Absolute Discrepancy Error Between Vac A and Vac B [bar] *)
    r_Vac_Discrep_BC            : REAL; (* Absolute Discrepancy Error Between Vac B and Vac C [bar] *)
    r_Vac_Discrep_CA            : REAL; (* Absolute Discrepancy Error Between Vac C and Vac A [bar] *)
    t_Vac_Discrep_Timer_AB      : REAL; (* Discrepancy Persistence Debounce Timer AB [ms] *)
    t_Vac_Discrep_Timer_BC      : REAL; (* Discrepancy Persistence Debounce Timer BC [ms] *)
    t_Vac_Discrep_Timer_CA      : REAL; (* Discrepancy Persistence Debounce Timer CA [ms] *)
    b_Vac_Discrep_Fault_AB      : BOOL; (* Persistent Discrepancy Fault Between Transducer A and B [BOOL] *)
    b_Vac_Discrep_Fault_BC      : BOOL; (* Persistent Discrepancy Fault Between Transducer B and C [BOOL] *)
    b_Vac_Discrep_Fault_CA      : BOOL; (* Persistent Discrepancy Fault Between Transducer C and A [BOOL] *)
    i_Vac_Valid_Count           : INT;  (* Count of Healthy Vacuum Transducers Available (0 to 3) [INT] *)
    b_Vac_TMR_Degraded_2oo2     : BOOL; (* TMR Operating in 2oo2 Averaging Degraded Fallback Mode [BOOL] *)
    b_Vac_TMR_Degraded_1oo1     : BOOL; (* TMR Operating in 1oo1 Single Sensor Critical Fallback Mode [BOOL] *)
    b_Vac_TMR_Tripped           : BOOL; (* All Vacuum Transducers Inconsistent or Failed - System Trip [BOOL] *)

    (* --- 2oo3 TMR PNEUMATIC SUPPLY PRESSURE VOTING REGISTERS --- *)
    b_Air_A_Valid_Internal      : BOOL; (* Evaluated Health Range for Air Transducer A [BOOL] *)
    b_Air_B_Valid_Internal      : BOOL; (* Evaluated Health Range for Air Transducer B [BOOL] *)
    b_Air_C_Valid_Internal      : BOOL; (* Evaluated Health Range for Air Transducer C [BOOL] *)
    r_Air_Discrep_AB            : REAL; (* Absolute Discrepancy Error Between Air A and Air B [bar] *)
    r_Air_Discrep_BC            : REAL; (* Absolute Discrepancy Error Between Air B and Air C [bar] *)
    r_Air_Discrep_CA            : REAL; (* Absolute Discrepancy Error Between Air C and Air A [bar] *)
    t_Air_Discrep_Timer_AB      : REAL; (* Discrepancy Debounce Timer AB [ms] *)
    t_Air_Discrep_Timer_BC      : REAL; (* Discrepancy Debounce Timer BC [ms] *)
    t_Air_Discrep_Timer_CA      : REAL; (* Discrepancy Debounce Timer CA [ms] *)
    i_Air_Valid_Count           : INT;  (* Count of Healthy Pneumatic Transducers Available [INT] *)
    b_Air_TMR_Degraded          : BOOL; (* Pneumatic Supply TMR in Degraded Mode [BOOL] *)
    b_Air_TMR_Tripped           : BOOL; (* Pneumatic Supply Pressure Failed Trip [BOOL] *)

    (* --- DISCRETE CYBER-PHYSICAL 4x4 STATE-SPACE MATRICES --- *)
    (* State Vector:
         x1 = Turret Angular Velocity Error e_w [deg/s]
         x2 = Gantry X-Axis Linear Displacement Error e_x [um]
         x3 = Gantry Y-Axis Linear Displacement Error e_y [um]
         x4 = Active Pick Cup Vacuum Chamber Pressure Error e_vac [bar]
    *)
    r_A11 : REAL := 0.9425;  r_A12 : REAL := 0.0012;  r_A13 : REAL := -0.0008; r_A14 : REAL := 0.0000;
    r_A21 : REAL := 0.0015;  r_A22 : REAL := 0.9610;  r_A23 : REAL := 0.0042;  r_A24 : REAL := 0.0000;
    r_A31 : REAL := -0.0018; r_A32 : REAL := 0.0038;  r_A33 : REAL := 0.9585;  r_A34 : REAL := 0.0000;
    r_A41 : REAL := 0.0000;  r_A42 : REAL := 0.0000;  r_A43 : REAL := 0.0000;  r_A44 : REAL := 0.8850;

    (* Input Coupling Matrix B (4x4) *)
    r_B11 : REAL := 0.1850;  r_B12 : REAL := 0.0005;  r_B13 : REAL := 0.0000;  r_B14 : REAL := 0.0000;
    r_B21 : REAL := 0.0002;  r_B22 : REAL := 0.0785;  r_B23 : REAL := 0.0012;  r_B24 : REAL := 0.0000;
    r_B31 : REAL := 0.0001;  r_B32 : REAL := 0.0010;  r_B33 : REAL := 0.0720;  r_B34 : REAL := 0.0000;
    r_B41 : REAL := 0.0000;  r_B42 : REAL := 0.0000;  r_B43 : REAL := 0.0000;  r_B44 : REAL := -0.0145;

    (* Output Matrix C (4x4) - Direct Full State Sensing *)
    r_C11 : REAL := 1.0000;  r_C12 : REAL := 0.0000;  r_C13 : REAL := 0.0000;  r_C14 : REAL := 0.0000;
    r_C21 : REAL := 0.0000;  r_C22 : REAL := 1.0000;  r_C23 : REAL := 0.0000;  r_C24 : REAL := 0.0000;
    r_C31 : REAL := 0.0000;  r_C32 : REAL := 0.0000;  r_C33 : REAL := 1.0000;  r_C34 : REAL := 0.0000;
    r_C41 : REAL := 0.0000;  r_C42 : REAL := 0.0000;  r_C43 : REAL := 0.0000;  r_C44 : REAL := 1.0000;

    (* Direct Feedthrough Matrix D (4x4) *)
    r_D11 : REAL := 0.0000;  r_D12 : REAL := 0.0000;  r_D13 : REAL := 0.0000;  r_D14 : REAL := 0.0000;
    r_D21 : REAL := 0.0000;  r_D22 : REAL := 0.0000;  r_D23 : REAL := 0.0000;  r_D24 : REAL := 0.0000;
    r_D31 : REAL := 0.0000;  r_D32 : REAL := 0.0000;  r_D33 : REAL := 0.0000;  r_D34 : REAL := 0.0000;
    r_D41 : REAL := 0.0000;  r_D42 : REAL := 0.0000;  r_D43 : REAL := 0.0000;  r_D44 : REAL := 0.0000;

    (* Kalman Observer Innovation Gain Matrix L (4x4) *)
    r_L11 : REAL := 0.1250;  r_L12 : REAL := 0.0008;  r_L13 : REAL := -0.0005; r_L14 : REAL := 0.0000;
    r_L21 : REAL := 0.0006;  r_L22 : REAL := 0.1420;  r_L23 : REAL := 0.0015;  r_L24 : REAL := 0.0000;
    r_L31 : REAL := -0.0004; r_L32 : REAL := 0.0018;  r_L33 : REAL := 0.1380;  r_L34 : REAL := 0.0000;
    r_L41 : REAL := 0.0000;  r_L42 : REAL := 0.0000;  r_L43 : REAL := 0.0000;  r_L44 : REAL := 0.2150;

    (* State Vector Estimates & Dynamic Errors *)
    r_State_x1_Est              : REAL := 0.0; (* Estimated Turret Angular Velocity Error [deg/s] *)
    r_State_x2_Est              : REAL := 0.0; (* Estimated Gantry X-Axis Position Error [um] *)
    r_State_x3_Est              : REAL := 0.0; (* Estimated Gantry Y-Axis Position Error [um] *)
    r_State_x4_Est              : REAL := 0.0; (* Estimated Vacuum Pressure Error [bar] *)
    r_State_x1_Pred             : REAL := 0.0; (* A-priori Predicted State x1 [deg/s] *)
    r_State_x2_Pred             : REAL := 0.0; (* A-priori Predicted State x2 [um] *)
    r_State_x3_Pred             : REAL := 0.0; (* A-priori Predicted State x3 [um] *)
    r_State_x4_Pred             : REAL := 0.0; (* A-priori Predicted State x4 [bar] *)
    r_Resid_y1                  : REAL := 0.0; (* Output Innovation Residual y1 [deg/s] *)
    r_Resid_y2                  : REAL := 0.0; (* Output Innovation Residual y2 [um] *)
    r_Resid_y3                  : REAL := 0.0; (* Output Innovation Residual y3 [um] *)
    r_Resid_y4                  : REAL := 0.0; (* Output Innovation Residual y4 [bar] *)

    (* --- RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) REGISTERS --- *)
    r_MPC_Q1                    : REAL := 45.0;  (* State Penalty: Turret Velocity Deviation [deg/s] *)
    r_MPC_Q2                    : REAL := 120.0; (* State Penalty: Gantry X Position Deviation [um] *)
    r_MPC_Q3                    : REAL := 120.0; (* State Penalty: Gantry Y Position Deviation [um] *)
    r_MPC_Q4                    : REAL := 85.0;  (* State Penalty: Vacuum Pressure Deviation [bar] *)

    r_MPC_R1                    : REAL := 0.850; (* Actuator Penalty: Turret Motor Current Command [A] *)
    r_MPC_R2                    : REAL := 0.045; (* Actuator Penalty: Gantry X Thrust Command [N] *)
    r_MPC_R3                    : REAL := 0.045; (* Actuator Penalty: Gantry Y Thrust Command [N] *)
    r_MPC_R4                    : REAL := 0.120; (* Actuator Penalty: Vacuum Solenoid Duty [%] *)

    r_MPC_S1                    : REAL := 1.500; (* Slew Rate Penalty: Turret Current Delta [A/ms] *)
    r_MPC_S2                    : REAL := 0.080; (* Slew Rate Penalty: Gantry X Force Delta [N/ms] *)
    r_MPC_S3                    : REAL := 0.080; (* Slew Rate Penalty: Gantry Y Force Delta [N/ms] *)
    r_MPC_S4                    : REAL := 0.250; (* Slew Rate Penalty: Vacuum Valve Duty Delta [%/ms] *)

    r_MPC_Alpha_PGD             : REAL := 0.015; (* Projected Gradient Descent Step Size Learning Rate *)
    r_MPC_Cost_Total            : REAL := 0.0;   (* Evaluated MPC Quadratic Cost Function Value *)

    (* Actuator Hard Saturation & Slew Constraints *)
    r_Lim_Turret_Torque_Max     : REAL := 25.0;   (* Max Turret Motor Current Limit [A] *)
    r_Lim_Turret_Torque_Min     : REAL := -25.0;  (* Min Turret Motor Current Limit [A] *)
    r_Lim_Gantry_Force_X_Max    : REAL := 1200.0; (* Max Gantry X Thrust Force Limit [N] *)
    r_Lim_Gantry_Force_X_Min    : REAL := -1200.0;(* Min Gantry X Thrust Force Limit [N] *)
    r_Lim_Gantry_Force_Y_Max    : REAL := 800.0;  (* Max Gantry Y Thrust Force Limit [N] *)
    r_Lim_Gantry_Force_Y_Min    : REAL := -800.0; (* Min Gantry Y Thrust Force Limit [N] *)
    r_Lim_Vac_Duty_Max          : REAL := 100.0;  (* Max Vacuum Valve PWM Duty [%] *)
    r_Lim_Vac_Duty_Min          : REAL := 0.0;    (* Min Vacuum Valve PWM Duty [%] *)

    r_Slew_Turret_Current_Max   : REAL := 5.0;    (* Max Allowable Turret Current Slew [A/ms] *)
    r_Slew_Gantry_Force_X_Max   : REAL := 150.0;  (* Max Allowable Gantry X Force Slew [N/ms] *)
    r_Slew_Gantry_Force_Y_Max   : REAL := 120.0;  (* Max Allowable Gantry Y Force Slew [N/ms] *)
    r_Slew_Vac_Duty_Max         : REAL := 15.0;   (* Max Allowable Vacuum Duty Slew [%/ms] *)

    (* Previous Control Commands for Slew Rate Derivation *)
    r_Cmd_u1_Prev               : REAL := 0.0; (* Prior Turret Current Command [A] *)
    r_Cmd_u2_Prev               : REAL := 0.0; (* Prior Gantry X Force Command [N] *)
    r_Cmd_u3_Prev               : REAL := 0.0; (* Prior Gantry Y Force Command [N] *)
    r_Cmd_u4_Prev               : REAL := 0.0; (* Prior Vacuum Valve Duty Command [%] *)

    (* PGD Optimizing Intermediate Vectors *)
    r_PGD_u1                    : REAL := 0.0;
    r_PGD_u2                    : REAL := 0.0;
    r_PGD_u3                    : REAL := 0.0;
    r_PGD_u4                    : REAL := 0.0;
    r_Grad_u1                   : REAL := 0.0;
    r_Grad_u2                   : REAL := 0.0;
    r_Grad_u3                   : REAL := 0.0;
    r_Grad_u4                   : REAL := 0.0;

    (* On-the-Fly Optical Strobe Latency & Flight Compensation *)
    r_Gantry_Velocity_Mag       : REAL := 0.0; (* Total Scalar Gantry Flight Speed [mm/s] *)
    r_Camera_Optical_Latency    : REAL := 0.045; (* Shutter Exposure & CMOS Integration Latency [ms] *)
    r_Strobe_Lead_Time_Comp     : REAL := 0.0; (* Calculated Strobe Dynamic Trigger Lead Time [ms] *)
    r_Flight_Offset_Comp_X      : REAL := 0.0; (* Dynamic Motion Offset Along Flight Path X [um] *)
    r_Flight_Offset_Comp_Y      : REAL := 0.0; (* Dynamic Motion Offset Along Flight Path Y [um] *)

    (* Feeder Dynamic Electronic Pacing Variables *)
    r_Turret_Angle_To_Pick      : REAL := 0.0; (* Angular Distance Remaining to Next Pick Position [deg] *)
    r_Time_To_Next_Pick_Window  : REAL := 0.0; (* Predicted Arrival Time at Feeder Pocket [ms] *)
    r_Feeder_Dynamic_Pacing_Vel : REAL := 0.0; (* Calculated Dynamic Feed Tape Velocity [mm/s] *)
    r_Tape_Index_Pitch          : REAL := 4.0; (* Standard Micro-Tape Carrier Pitch [mm] *)

    (* --- PackML DETERMINISTIC PRODUCTION FINITE STATE MACHINE (FSM) --- *)
    i_PackML_State              : INT := 0; (* PackML Primary Operational State Variable [INT] *)
    i_PackML_Prev_State         : INT := 0; (* Prior Cycle State for Transition Edge Detection [INT] *)
    r_Stage_Timer               : REAL := 0.0; (* Active Stage Dwell and Timeout Accumulator [ms] *)
    r_Cycle_Elapsed_Time        : REAL := 0.0; (* Total Single Placement Cycle Time Accumulator [ms] *)
    b_Stage_First_Scan          : BOOL := TRUE; (* Edge Trigger Flag on Stage Entry [BOOL] *)

    (* Component Placement Counting & Statistics *)
    di_Pick_Attempt_Counter     : DINT := 0; (* Running Feeder Pick Count [DINT] *)
    di_Place_Success_Counter    : DINT := 0; (* Running Successful Board Placement Count [DINT] *)
    di_Reject_Purge_Counter     : DINT := 0; (* Running Vision/Vacuum Purge Eject Count [DINT] *)
    r_Hourly_Placement_Rate     : REAL := 0.0; (* Filtered Running Production Rate [cph] *)
    r_Cycle_Time_History        : ARRAY[1..16] OF REAL; (* Moving Average Ring Buffer for Cycle Times [ms] *)
    i_History_Index             : INT := 1; (* Ring Buffer Circular Index [INT] *)

    (* --- ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM THRESHOLDS & REGISTERS --- *)
    (* Alarm Deadband Hysteresis Constants *)
    r_Deadband_Vacuum           : REAL := 0.050; (* Deadband for Vacuum Transducers [bar] *)
    r_Deadband_Pneumatic        : REAL := 0.150; (* Deadband for Air Supply Pressure [bar] *)
    r_Deadband_Temperature      : REAL := 2.000; (* Deadband for Motor Core Temperatures [deg C] *)
    r_Deadband_Force            : REAL := 0.200; (* Deadband for Landing Placement Force [N] *)
    r_Deadband_Offset           : REAL := 5.000; (* Deadband for Vision Centroid Offsets [um] *)

    (* Alarm 1: Active Pick Vacuum Level [bar] *)
    r_Trip_Vac_HH               : REAL := -0.100; (* HH: Severe Vacuum Loss / Missing Part [bar] *)
    r_Trip_Vac_H                : REAL := -0.350; (* H: Partial Vacuum Leakage [bar] *)
    r_Trip_Vac_L                : REAL := -0.780; (* L: Satisfactory Suction Level [bar] *)
    r_Trip_Vac_LL               : REAL := -0.920; (* LL: Deep Venturi Saturation [bar] *)
    b_Alarm_Vac_HH              : BOOL := FALSE;
    b_Alarm_Vac_H               : BOOL := FALSE;
    b_Alarm_Vac_L               : BOOL := FALSE;
    b_Alarm_Vac_LL              : BOOL := FALSE;

    (* Alarm 2: Main Pneumatic Header Pressure [bar] *)
    r_Trip_Air_HH               : REAL := 8.500; (* HH: Overpressure Hazard [bar] *)
    r_Trip_Air_H                : REAL := 7.500; (* H: High Air Supply Pressure [bar] *)
    r_Trip_Air_L                : REAL := 5.200; (* L: Low Air Pressure Warning [bar] *)
    r_Trip_Air_LL               : REAL := 4.500; (* LL: Critical Low Pressure E-Stop Trip [bar] *)
    b_Alarm_Air_HH              : BOOL := FALSE;
    b_Alarm_Air_H               : BOOL := FALSE;
    b_Alarm_Air_L               : BOOL := FALSE;
    b_Alarm_Air_LL              : BOOL := FALSE;

    (* Alarm 3: Turret Direct-Drive Motor Temperature [deg C] *)
    r_Trip_Turret_Temp_HH       : REAL := 95.0;  (* HH: Critical Overheat Coil Damage Trip [deg C] *)
    r_Trip_Turret_Temp_H        : REAL := 80.0;  (* H: Thermal Warning Derating Threshold [deg C] *)
    r_Trip_Turret_Temp_L        : REAL := 15.0;  (* L: Cold Startup Permissive [deg C] *)
    r_Trip_Turret_Temp_LL       : REAL := 5.0;   (* LL: Extreme Low Ambient Temp Fault [deg C] *)
    b_Alarm_Turret_Temp_HH      : BOOL := FALSE;
    b_Alarm_Turret_Temp_H       : BOOL := FALSE;

    (* Alarm 4: Gantry Linear Motor X-Axis Temperature [deg C] *)
    r_Trip_Gantry_X_Temp_HH     : REAL := 105.0; (* HH: Linear Magnet Track Thermal Trip [deg C] *)
    r_Trip_Gantry_X_Temp_H      : REAL := 88.0;  (* H: High Temperature Warning [deg C] *)
    b_Alarm_Gantry_X_Temp_HH    : BOOL := FALSE;
    b_Alarm_Gantry_X_Temp_H     : BOOL := FALSE;

    (* Alarm 5: Gantry Linear Motor Y-Axis Temperature [deg C] *)
    r_Trip_Gantry_Y_Temp_HH     : REAL := 105.0; (* HH: Linear Magnet Track Thermal Trip [deg C] *)
    r_Trip_Gantry_Y_Temp_H      : REAL := 88.0;  (* H: High Temperature Warning [deg C] *)
    b_Alarm_Gantry_Y_Temp_HH    : BOOL := FALSE;
    b_Alarm_Gantry_Y_Temp_H     : BOOL := FALSE;

    (* Alarm 6: Touchdown Placement Force [N] *)
    r_Trip_Place_Force_HH       : REAL := 6.000; (* HH: Excessive Landing Force - Die Cracking Risk [N] *)
    r_Trip_Place_Force_H        : REAL := 4.500; (* H: High Placement Force Warning [N] *)
    r_Trip_Place_Force_L        : REAL := 0.400; (* L: Insufficient Solder Paste Tack Force [N] *)
    r_Trip_Place_Force_LL       : REAL := 0.100; (* LL: No Mechanical Contact Sensed [N] *)
    b_Alarm_Place_Force_HH      : BOOL := FALSE;
    b_Alarm_Place_Force_H       : BOOL := FALSE;
    b_Alarm_Place_Force_L       : BOOL := FALSE;
    b_Alarm_Place_Force_LL      : BOOL := FALSE;

    (* Alarm 7: On-the-Fly Optical Centroid Alignment Deviation [um] *)
    r_Trip_Vision_Offset_HH     : REAL := 80.00; (* HH: Uncorrectable Extreme Component Misalignment [um] *)
    r_Trip_Vision_Offset_H      : REAL := 50.00; (* H: Large Centroid Offset Warning [um] *)
    b_Alarm_Vision_Offset_HH    : BOOL := FALSE;
    b_Alarm_Vision_Offset_H     : BOOL := FALSE;

    (* Alarm 8: Feeder Tape Tension Load [N] *)
    r_Trip_Tape_Tension_HH      : REAL := 18.00; (* HH: Tape Jam or Reel Snag Hazard [N] *)
    r_Trip_Tape_Tension_H       : REAL := 12.00; (* H: High Tape Peeling Resistance [N] *)
    r_Trip_Tape_Tension_L       : REAL := 2.50;  (* L: Slack Tape Warning [N] *)
    r_Trip_Tape_Tension_LL      : REAL := 0.50;  (* LL: Carrier Tape Broken or Runout [N] *)
    b_Alarm_Tape_Tension_HH     : BOOL := FALSE;
    b_Alarm_Tape_Tension_H      : BOOL := FALSE;
    b_Alarm_Tape_Tension_L      : BOOL := FALSE;
    b_Alarm_Tape_Tension_LL     : BOOL := FALSE;

    (* First-Out Alarm Identification Registers *)
    i_First_Out_Alarm_Code      : INT := 0; (* ISA-18.2 Latching First-Out Alarm ID [INT] *)
    b_Alarm_Acknowledge         : BOOL := FALSE; (* Operator Alarm Acknowledged Status [BOOL] *)
END_VAR
""")

    # =========================================================================
    # PART 2: PHASE 1 - 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS
    # =========================================================================
    parts.append("""
(* ==================================================================================================== *)
(* PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS                 *)
(* TRANSDUCERS: PT-VAC-A, PT-VAC-B, PT-VAC-C ON MAIN VACUUM PICK DISTRIBUTOR MANIFOLD                   *)
(*              PT-AIR-A, PT-AIR-B, PT-AIR-C ON MAIN HIGH-PRESSURE PNEUMATIC SUPPLY HEADER              *)
(* BUMPLESS DEGRADATION: 3 HEALTHY (MEDIAN) -> 2 HEALTHY (AVERAGE) -> 1 HEALTHY (SINGLE) -> TRIP 0     *)
(* ==================================================================================================== *)

(* --- 1.1 VACUUM TRANSDUCER HEALTH AND NAMUR NE43 VALIDATION --- *)
(* Plausibility Limits: Minimum -1.05 bar (Deep Vacuum), Maximum +0.20 bar (Slight Blow-off Pressure) *)
IF (r_Vac_Press_A >= -1.050) AND (r_Vac_Press_A <= 0.200) AND b_Vac_Trans_A_Valid THEN
    b_Vac_A_Valid_Internal := TRUE;
ELSE
    b_Vac_A_Valid_Internal := FALSE;
END_IF;

IF (r_Vac_Press_B >= -1.050) AND (r_Vac_Press_B <= 0.200) AND b_Vac_Trans_B_Valid THEN
    b_Vac_B_Valid_Internal := TRUE;
ELSE
    b_Vac_B_Valid_Internal := FALSE;
END_IF;

IF (r_Vac_Press_C >= -1.050) AND (r_Vac_Press_C <= 0.200) AND b_Vac_Trans_C_Valid THEN
    b_Vac_C_Valid_Internal := TRUE;
ELSE
    b_Vac_C_Valid_Internal := FALSE;
END_IF;

(* --- 1.2 VACUUM TRANSDUCER PAIRWISE DISCREPANCY CALCULATION --- *)
IF b_Vac_A_Valid_Internal AND b_Vac_B_Valid_Internal THEN
    IF r_Vac_Press_A >= r_Vac_Press_B THEN
        r_Vac_Discrep_AB := r_Vac_Press_A - r_Vac_Press_B;
    ELSE
        r_Vac_Discrep_AB := r_Vac_Press_B - r_Vac_Press_A;
    END_IF;
ELSE
    r_Vac_Discrep_AB := 0.0;
END_IF;

IF b_Vac_B_Valid_Internal AND b_Vac_C_Valid_Internal THEN
    IF r_Vac_Press_B >= r_Vac_Press_C THEN
        r_Vac_Discrep_BC := r_Vac_Press_B - r_Vac_Press_C;
    ELSE
        r_Vac_Discrep_BC := r_Vac_Press_C - r_Vac_Press_B;
    END_IF;
ELSE
    r_Vac_Discrep_BC := 0.0;
END_IF;

IF b_Vac_C_Valid_Internal AND b_Vac_A_Valid_Internal THEN
    IF r_Vac_Press_C >= r_Vac_Press_A THEN
        r_Vac_Discrep_CA := r_Vac_Press_C - r_Vac_Press_A;
    ELSE
        r_Vac_Discrep_CA := r_Vac_Press_A - r_Vac_Press_C;
    END_IF;
ELSE
    r_Vac_Discrep_CA := 0.0;
END_IF;

(* --- 1.3 DISCREPANCY TIMERS (PERSISTENCE DEBOUNCE: 5.0 ms DISCREPANCY TOLERANCE = 0.08 bar) --- *)
IF (r_Vac_Discrep_AB > 0.080) AND b_Vac_A_Valid_Internal AND b_Vac_B_Valid_Internal THEN
    t_Vac_Discrep_Timer_AB := t_Vac_Discrep_Timer_AB + (r_Ts * 1000.0);
    IF t_Vac_Discrep_Timer_AB >= 5.000 THEN
        b_Vac_Discrep_Fault_AB := TRUE;
    END_IF;
ELSE
    t_Vac_Discrep_Timer_AB := 0.0;
    b_Vac_Discrep_Fault_AB := FALSE;
END_IF;

IF (r_Vac_Discrep_BC > 0.080) AND b_Vac_B_Valid_Internal AND b_Vac_C_Valid_Internal THEN
    t_Vac_Discrep_Timer_BC := t_Vac_Discrep_Timer_BC + (r_Ts * 1000.0);
    IF t_Vac_Discrep_Timer_BC >= 5.000 THEN
        b_Vac_Discrep_Fault_BC := TRUE;
    END_IF;
ELSE
    t_Vac_Discrep_Timer_BC := 0.0;
    b_Vac_Discrep_Fault_BC := FALSE;
END_IF;

IF (r_Vac_Discrep_CA > 0.080) AND b_Vac_C_Valid_Internal AND b_Vac_A_Valid_Internal THEN
    t_Vac_Discrep_Timer_CA := t_Vac_Discrep_Timer_CA + (r_Ts * 1000.0);
    IF t_Vac_Discrep_Timer_CA >= 5.000 THEN
        b_Vac_Discrep_Fault_CA := TRUE;
    END_IF;
ELSE
    t_Vac_Discrep_Timer_CA := 0.0;
    b_Vac_Discrep_Fault_CA := FALSE;
END_IF;

(* --- 1.4 HEALTHY SENSOR TALLY & TMR BUMPLESS VOTING LOGIC --- *)
i_Vac_Valid_Count := 0;
IF b_Vac_A_Valid_Internal THEN i_Vac_Valid_Count := i_Vac_Valid_Count + 1; END_IF;
IF b_Vac_B_Valid_Internal THEN i_Vac_Valid_Count := i_Vac_Valid_Count + 1; END_IF;
IF b_Vac_C_Valid_Internal THEN i_Vac_Valid_Count := i_Vac_Valid_Count + 1; END_IF;

IF i_Vac_Valid_Count = 3 THEN
    (* 3 HEALTHY SENSORS: TRUE MEDIAN SELECTION *)
    b_Vac_TMR_Degraded_2oo2 := FALSE;
    b_Vac_TMR_Degraded_1oo1 := FALSE;
    b_Vac_TMR_Tripped := FALSE;

    IF ((r_Vac_Press_A >= r_Vac_Press_B) AND (r_Vac_Press_A <= r_Vac_Press_C)) OR
       ((r_Vac_Press_A <= r_Vac_Press_B) AND (r_Vac_Press_A >= r_Vac_Press_C)) THEN
        r_Voted_Vacuum_Pressure := r_Vac_Press_A;
    ELSIF ((r_Vac_Press_B >= r_Vac_Press_A) AND (r_Vac_Press_B <= r_Vac_Press_C)) OR
          ((r_Vac_Press_B <= r_Vac_Press_A) AND (r_Vac_Press_B >= r_Vac_Press_C)) THEN
        r_Voted_Vacuum_Pressure := r_Vac_Press_B;
    ELSE
        r_Voted_Vacuum_Pressure := r_Vac_Press_C;
    END_IF;

ELSIF i_Vac_Valid_Count = 2 THEN
    (* 2 HEALTHY SENSORS: BUMPLESS DEGRADATION TO ARITHMETIC AVERAGE *)
    b_Vac_TMR_Degraded_2oo2 := TRUE;
    b_Vac_TMR_Degraded_1oo1 := FALSE;
    b_Vac_TMR_Tripped := FALSE;

    IF b_Vac_A_Valid_Internal AND b_Vac_B_Valid_Internal THEN
        r_Voted_Vacuum_Pressure := (r_Vac_Press_A + r_Vac_Press_B) * 0.500;
    ELSIF b_Vac_B_Valid_Internal AND b_Vac_C_Valid_Internal THEN
        r_Voted_Vacuum_Pressure := (r_Vac_Press_B + r_Vac_Press_C) * 0.500;
    ELSE
        r_Voted_Vacuum_Pressure := (r_Vac_Press_C + r_Vac_Press_A) * 0.500;
    END_IF;

ELSIF i_Vac_Valid_Count = 1 THEN
    (* 1 HEALTHY SENSOR: CRITICAL FALLBACK SINGLE SENSOR OPERATION *)
    b_Vac_TMR_Degraded_2oo2 := FALSE;
    b_Vac_TMR_Degraded_1oo1 := TRUE;
    b_Vac_TMR_Tripped := FALSE;

    IF b_Vac_A_Valid_Internal THEN
        r_Voted_Vacuum_Pressure := r_Vac_Press_A;
    ELSIF b_Vac_B_Valid_Internal THEN
        r_Voted_Vacuum_Pressure := r_Vac_Press_B;
    ELSE
        r_Voted_Vacuum_Pressure := r_Vac_Press_C;
    END_IF;

ELSE
    (* 0 HEALTHY SENSORS: SENSOR COLLAPSE SAFETY TRIP *)
    b_Vac_TMR_Degraded_2oo2 := FALSE;
    b_Vac_TMR_Degraded_1oo1 := FALSE;
    b_Vac_TMR_Tripped := TRUE;
    r_Voted_Vacuum_Pressure := 0.000; (* Default to Ambient Pressure *)
END_IF;

(* --- 1.5 PNEUMATIC MAIN SUPPLY HEADER 2oo3 TMR VOTING --- *)
IF (r_Air_Press_A >= 0.0) AND (r_Air_Press_A <= 12.0) AND b_Air_Trans_A_Valid THEN
    b_Air_A_Valid_Internal := TRUE;
ELSE
    b_Air_A_Valid_Internal := FALSE;
END_IF;

IF (r_Air_Press_B >= 0.0) AND (r_Air_Press_B <= 12.0) AND b_Air_Trans_B_Valid THEN
    b_Air_B_Valid_Internal := TRUE;
ELSE
    b_Air_B_Valid_Internal := FALSE;
END_IF;

IF (r_Air_Press_C >= 0.0) AND (r_Air_Press_C <= 12.0) AND b_Air_Trans_C_Valid THEN
    b_Air_C_Valid_Internal := TRUE;
ELSE
    b_Air_C_Valid_Internal := FALSE;
END_IF;

i_Air_Valid_Count := 0;
IF b_Air_A_Valid_Internal THEN i_Air_Valid_Count := i_Air_Valid_Count + 1; END_IF;
IF b_Air_B_Valid_Internal THEN i_Air_Valid_Count := i_Air_Valid_Count + 1; END_IF;
IF b_Air_C_Valid_Internal THEN i_Air_Valid_Count := i_Air_Valid_Count + 1; END_IF;

IF i_Air_Valid_Count = 3 THEN
    b_Air_TMR_Degraded := FALSE;
    b_Air_TMR_Tripped := FALSE;
    IF ((r_Air_Press_A >= r_Air_Press_B) AND (r_Air_Press_A <= r_Air_Press_C)) OR
       ((r_Air_Press_A <= r_Air_Press_B) AND (r_Air_Press_A >= r_Air_Press_C)) THEN
        r_Voted_Air_Pressure := r_Air_Press_A;
    ELSIF ((r_Air_Press_B >= r_Air_Press_A) AND (r_Air_Press_B <= r_Air_Press_C)) OR
          ((r_Air_Press_B <= r_Air_Press_A) AND (r_Air_Press_B >= r_Air_Press_C)) THEN
        r_Voted_Air_Pressure := r_Air_Press_B;
    ELSE
        r_Voted_Air_Pressure := r_Air_Press_C;
    END_IF;
ELSIF i_Air_Valid_Count = 2 THEN
    b_Air_TMR_Degraded := TRUE;
    b_Air_TMR_Tripped := FALSE;
    IF b_Air_A_Valid_Internal AND b_Air_B_Valid_Internal THEN
        r_Voted_Air_Pressure := (r_Air_Press_A + r_Air_Press_B) * 0.500;
    ELSIF b_Air_B_Valid_Internal AND b_Air_C_Valid_Internal THEN
        r_Voted_Air_Pressure := (r_Air_Press_B + r_Air_Press_C) * 0.500;
    ELSE
        r_Voted_Air_Pressure := (r_Air_Press_C + r_Air_Press_A) * 0.500;
    END_IF;
ELSIF i_Air_Valid_Count = 1 THEN
    b_Air_TMR_Degraded := TRUE;
    b_Air_TMR_Tripped := FALSE;
    IF b_Air_A_Valid_Internal THEN
        r_Voted_Air_Pressure := r_Air_Press_A;
    ELSIF b_Air_B_Valid_Internal THEN
        r_Voted_Air_Pressure := r_Air_Press_B;
    ELSE
        r_Voted_Air_Pressure := r_Air_Press_C;
    END_IF;
ELSE
    b_Air_TMR_Degraded := FALSE;
    b_Air_TMR_Tripped := TRUE;
    r_Voted_Air_Pressure := 0.0;
END_IF;
""")

    # =========================================================================
    # PART 3: PHASE 2 - FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION
    # =========================================================================
    parts.append("""
(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1] = A*x[k] + B*u[k] + L*e_y)   *)
(* SAMPLE TIME: Ts = 0.001 s (1.0 ms) HARD REAL-TIME DETERMINISTIC SERVO TASK EXECUTION                 *)
(* FOUR MULTI-BODY COUPLED SYSTEM STATES:                                                                *)
(*   x1: Turret Direct-Drive Angular Velocity Error e_w [deg/s]                                         *)
(*   x2: Linear Gantry Carriage Tracking Error X e_x [um]                                               *)
(*   x3: Linear Gantry Cross-Beam Tracking Error Y e_y [um]                                             *)
(*   x4: Rotary Turret Active Pick Cup Vacuum Chamber Pressure Error e_vac [bar]                        *)
(* FOUR REAL-TIME MULTIVARIABLE ACTUATOR INPUT COMMANDS:                                                 *)
(*   u1: Turret Torque Motor Drive Stator Current Reference I_turret [A]                                *)
(*   u2: Linear Gantry X-Axis Brushless Motor Thrust Force F_x [N]                                      *)
(*   u3: Linear Gantry Y-Axis Brushless Motor Thrust Force F_y [N]                                      *)
(*   u4: High-Speed Proportional Vacuum/Blow-Off Solenoid Valve PWM Duty [%]                            *)
(* ==================================================================================================== *)

(* --- 2.1 COMPUTE OBSERVATION INNOVATION RESIDUAL e_y = y[k] - C*x_hat[k|k-1] --- *)
(* Target State Values during Active Production:
     w_turret_target = (100,000 cph / 3600 s) * 22.5 deg = 625.0 deg/s indexing cruise
     pos_x_target = r_Target_PCB_Coord_X
     pos_y_target = r_Target_PCB_Coord_Y
     vac_target = -0.850 bar (Nominal Pick Grip Vacuum)
*)
r_Resid_y1 := (r_Turret_Angular_Vel - 625.0) - (r_C11 * r_State_x1_Est + r_C12 * r_State_x2_Est + r_C13 * r_State_x3_Est + r_C14 * r_State_x4_Est);
r_Resid_y2 := (r_Gantry_Linear_Pos_X - r_Target_PCB_Coord_X) - (r_C21 * r_State_x1_Est + r_C22 * r_State_x2_Est + r_C23 * r_State_x3_Est + r_C24 * r_State_x4_Est);
r_Resid_y3 := (r_Gantry_Linear_Pos_Y - r_Target_PCB_Coord_Y) - (r_C31 * r_State_x1_Est + r_C32 * r_State_x2_Est + r_C33 * r_State_x3_Est + r_C34 * r_State_x4_Est);
r_Resid_y4 := (r_Voted_Vacuum_Pressure - (-0.850)) - (r_C41 * r_State_x1_Est + r_C42 * r_State_x2_Est + r_C43 * r_State_x3_Est + r_C44 * r_State_x4_Est);

(* --- 2.2 KALMAN OBSERVER MEASUREMENT UPDATE: x_hat[k|k] = x_hat[k|k-1] + L * e_y --- *)
r_State_x1_Est := r_State_x1_Pred + (r_L11 * r_Resid_y1 + r_L12 * r_Resid_y2 + r_L13 * r_Resid_y3 + r_L14 * r_Resid_y4);
r_State_x2_Est := r_State_x2_Pred + (r_L21 * r_Resid_y1 + r_L22 * r_Resid_y2 + r_L23 * r_Resid_y3 + r_L24 * r_Resid_y4);
r_State_x3_Est := r_State_x3_Pred + (r_L31 * r_Resid_y1 + r_L32 * r_Resid_y2 + r_L33 * r_Resid_y3 + r_L34 * r_Resid_y4);
r_State_x4_Est := r_State_x4_Pred + (r_L41 * r_Resid_y1 + r_L42 * r_Resid_y2 + r_L43 * r_Resid_y3 + r_L44 * r_Resid_y4);

(* --- 2.3 STATE PREDICTION FOR NEXT DISCRETE INTERVAL [k+1|k] = A * x_hat[k|k] + B * u[k] --- *)
(* Unrolled 4x4 Matrix-Vector State Multiplication *)
r_State_x1_Pred := (r_A11 * r_State_x1_Est + r_A12 * r_State_x2_Est + r_A13 * r_State_x3_Est + r_A14 * r_State_x4_Est) +
                   (r_B11 * r_Cmd_u1_Prev + r_B12 * r_Cmd_u2_Prev + r_B13 * r_Cmd_u3_Prev + r_B14 * r_Cmd_u4_Prev);

r_State_x2_Pred := (r_A21 * r_State_x1_Est + r_A22 * r_State_x2_Est + r_A23 * r_State_x3_Est + r_A24 * r_State_x4_Est) +
                   (r_B21 * r_Cmd_u1_Prev + r_B22 * r_Cmd_u2_Prev + r_B23 * r_Cmd_u3_Prev + r_B24 * r_Cmd_u4_Prev);

r_State_x3_Pred := (r_A31 * r_State_x1_Est + r_A32 * r_State_x2_Est + r_A33 * r_State_x3_Est + r_A34 * r_State_x4_Est) +
                   (r_B31 * r_Cmd_u1_Prev + r_B32 * r_Cmd_u2_Prev + r_B33 * r_Cmd_u3_Prev + r_B34 * r_Cmd_u4_Prev);

r_State_x4_Pred := (r_A41 * r_State_x1_Est + r_A42 * r_State_x2_Est + r_A43 * r_State_x3_Est + r_A44 * r_State_x4_Est) +
                   (r_B41 * r_Cmd_u1_Prev + r_B42 * r_Cmd_u2_Prev + r_B43 * r_Cmd_u3_Prev + r_B44 * r_Cmd_u4_Prev);

(* --- 2.4 DYNAMIC SYSTEM ENERGY & FRICTION COMPENSATION --- *)
(* Linear Gantry Aerodynamic Drag & Bearing Viscous Friction: F_fric = mu_v * v + F_c * sgn(v) *)
IF r_Gantry_Linear_Vel_X > 5.0 THEN
    r_State_x2_Pred := r_State_x2_Pred + 0.0025 * r_Gantry_Linear_Vel_X;
ELSIF r_Gantry_Linear_Vel_X < -5.0 THEN
    r_State_x2_Pred := r_State_x2_Pred + 0.0025 * r_Gantry_Linear_Vel_X;
END_IF;

IF r_Gantry_Linear_Vel_Y > 5.0 THEN
    r_State_x3_Pred := r_State_x3_Pred + 0.0028 * r_Gantry_Linear_Vel_Y;
ELSIF r_Gantry_Linear_Vel_Y < -5.0 THEN
    r_State_x3_Pred := r_State_x3_Pred + 0.0028 * r_Gantry_Linear_Vel_Y;
END_IF;
""")

    # =========================================================================
    # PART 4: PHASE 3 - RECEDING-HORIZON MPC OPTIMIZATION WITH PGD & SLEW LIMITS
    # =========================================================================
    parts.append("""
(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH PROJECTED GRADIENT DESCENT (PGD) & SLEW LIMITS      *)
(* OPTIMIZATION GOAL: MINIMIZE GANTRY VIBRATION JERK, RAPID VACUUM STABILIZATION, AND SMOOTH PACING     *)
(* COST FUNCTION: J = x_hat^T * Q * x_hat + u^T * R * u + Delta_u^T * S * Delta_u                       *)
(* UNROLLED 10-ITERATION HARD REAL-TIME GRADIENT DESCENT WITH ACTUATOR SLEW RATE CONSTRAINTS            *)
(* ==================================================================================================== *)

(* Initialize Decision Vector from Warm-Start Previous Commands *)
r_PGD_u1 := r_Cmd_u1_Prev;
r_PGD_u2 := r_Cmd_u2_Prev;
r_PGD_u3 := r_Cmd_u3_Prev;
r_PGD_u4 := r_Cmd_u4_Prev;

(* --- PGD ITERATION 1 --- *)
r_Grad_u1 := (r_MPC_R1 * r_PGD_u1) + (r_MPC_S1 * (r_PGD_u1 - r_Cmd_u1_Prev)) + (r_B11 * r_MPC_Q1 * r_State_x1_Est);
r_Grad_u2 := (r_MPC_R2 * r_PGD_u2) + (r_MPC_S2 * (r_PGD_u2 - r_Cmd_u2_Prev)) + (r_B22 * r_MPC_Q2 * r_State_x2_Est);
r_Grad_u3 := (r_MPC_R3 * r_PGD_u3) + (r_MPC_S3 * (r_PGD_u3 - r_Cmd_u3_Prev)) + (r_B33 * r_MPC_Q3 * r_State_x3_Est);
r_Grad_u4 := (r_MPC_R4 * r_PGD_u4) + (r_MPC_S4 * (r_PGD_u4 - r_Cmd_u4_Prev)) + (r_B44 * r_MPC_Q4 * r_State_x4_Est);

r_PGD_u1 := r_PGD_u1 - (r_MPC_Alpha_PGD * r_Grad_u1);
r_PGD_u2 := r_PGD_u2 - (r_MPC_Alpha_PGD * r_Grad_u2);
r_PGD_u3 := r_PGD_u3 - (r_MPC_Alpha_PGD * r_Grad_u3);
r_PGD_u4 := r_PGD_u4 - (r_MPC_Alpha_PGD * r_Grad_u4);

(* --- PGD ITERATION 2 --- *)
r_Grad_u1 := (r_MPC_R1 * r_PGD_u1) + (r_MPC_S1 * (r_PGD_u1 - r_Cmd_u1_Prev)) + (r_B11 * r_MPC_Q1 * r_State_x1_Est);
r_Grad_u2 := (r_MPC_R2 * r_PGD_u2) + (r_MPC_S2 * (r_PGD_u2 - r_Cmd_u2_Prev)) + (r_B22 * r_MPC_Q2 * r_State_x2_Est);
r_Grad_u3 := (r_MPC_R3 * r_PGD_u3) + (r_MPC_S3 * (r_PGD_u3 - r_Cmd_u3_Prev)) + (r_B33 * r_MPC_Q3 * r_State_x3_Est);
r_Grad_u4 := (r_MPC_R4 * r_PGD_u4) + (r_MPC_S4 * (r_PGD_u4 - r_Cmd_u4_Prev)) + (r_B44 * r_MPC_Q4 * r_State_x4_Est);

r_PGD_u1 := r_PGD_u1 - (r_MPC_Alpha_PGD * r_Grad_u1);
r_PGD_u2 := r_PGD_u2 - (r_MPC_Alpha_PGD * r_Grad_u2);
r_PGD_u3 := r_PGD_u3 - (r_MPC_Alpha_PGD * r_Grad_u3);
r_PGD_u4 := r_PGD_u4 - (r_MPC_Alpha_PGD * r_Grad_u4);

(* --- PGD ITERATION 3 --- *)
r_Grad_u1 := (r_MPC_R1 * r_PGD_u1) + (r_MPC_S1 * (r_PGD_u1 - r_Cmd_u1_Prev)) + (r_B11 * r_MPC_Q1 * r_State_x1_Est);
r_Grad_u2 := (r_MPC_R2 * r_PGD_u2) + (r_MPC_S2 * (r_PGD_u2 - r_Cmd_u2_Prev)) + (r_B22 * r_MPC_Q2 * r_State_x2_Est);
r_Grad_u3 := (r_MPC_R3 * r_PGD_u3) + (r_MPC_S3 * (r_PGD_u3 - r_Cmd_u3_Prev)) + (r_B33 * r_MPC_Q3 * r_State_x3_Est);
r_Grad_u4 := (r_MPC_R4 * r_PGD_u4) + (r_MPC_S4 * (r_PGD_u4 - r_Cmd_u4_Prev)) + (r_B44 * r_MPC_Q4 * r_State_x4_Est);

r_PGD_u1 := r_PGD_u1 - (r_MPC_Alpha_PGD * r_Grad_u1);
r_PGD_u2 := r_PGD_u2 - (r_MPC_Alpha_PGD * r_Grad_u2);
r_PGD_u3 := r_PGD_u3 - (r_MPC_Alpha_PGD * r_Grad_u3);
r_PGD_u4 := r_PGD_u4 - (r_MPC_Alpha_PGD * r_Grad_u4);

(* --- PGD ITERATION 4 --- *)
r_Grad_u1 := (r_MPC_R1 * r_PGD_u1) + (r_MPC_S1 * (r_PGD_u1 - r_Cmd_u1_Prev)) + (r_B11 * r_MPC_Q1 * r_State_x1_Est);
r_Grad_u2 := (r_MPC_R2 * r_PGD_u2) + (r_MPC_S2 * (r_PGD_u2 - r_Cmd_u2_Prev)) + (r_B22 * r_MPC_Q2 * r_State_x2_Est);
r_Grad_u3 := (r_MPC_R3 * r_PGD_u3) + (r_MPC_S3 * (r_PGD_u3 - r_Cmd_u3_Prev)) + (r_B33 * r_MPC_Q3 * r_State_x3_Est);
r_Grad_u4 := (r_MPC_R4 * r_PGD_u4) + (r_MPC_S4 * (r_PGD_u4 - r_Cmd_u4_Prev)) + (r_B44 * r_MPC_Q4 * r_State_x4_Est);

r_PGD_u1 := r_PGD_u1 - (r_MPC_Alpha_PGD * r_Grad_u1);
r_PGD_u2 := r_PGD_u2 - (r_MPC_Alpha_PGD * r_Grad_u2);
r_PGD_u3 := r_PGD_u3 - (r_MPC_Alpha_PGD * r_Grad_u3);
r_PGD_u4 := r_PGD_u4 - (r_MPC_Alpha_PGD * r_Grad_u4);

(* --- PGD ITERATION 5 --- *)
r_Grad_u1 := (r_MPC_R1 * r_PGD_u1) + (r_MPC_S1 * (r_PGD_u1 - r_Cmd_u1_Prev)) + (r_B11 * r_MPC_Q1 * r_State_x1_Est);
r_Grad_u2 := (r_MPC_R2 * r_PGD_u2) + (r_MPC_S2 * (r_PGD_u2 - r_Cmd_u2_Prev)) + (r_B22 * r_MPC_Q2 * r_State_x2_Est);
r_Grad_u3 := (r_MPC_R3 * r_PGD_u3) + (r_MPC_S3 * (r_PGD_u3 - r_Cmd_u3_Prev)) + (r_B33 * r_MPC_Q3 * r_State_x3_Est);
r_Grad_u4 := (r_MPC_R4 * r_PGD_u4) + (r_MPC_S4 * (r_PGD_u4 - r_Cmd_u4_Prev)) + (r_B44 * r_MPC_Q4 * r_State_x4_Est);

r_PGD_u1 := r_PGD_u1 - (r_MPC_Alpha_PGD * r_Grad_u1);
r_PGD_u2 := r_PGD_u2 - (r_MPC_Alpha_PGD * r_Grad_u2);
r_PGD_u3 := r_PGD_u3 - (r_MPC_Alpha_PGD * r_Grad_u3);
r_PGD_u4 := r_PGD_u4 - (r_MPC_Alpha_PGD * r_Grad_u4);

(* --- PGD ITERATION 6 --- *)
r_Grad_u1 := (r_MPC_R1 * r_PGD_u1) + (r_MPC_S1 * (r_PGD_u1 - r_Cmd_u1_Prev)) + (r_B11 * r_MPC_Q1 * r_State_x1_Est);
r_Grad_u2 := (r_MPC_R2 * r_PGD_u2) + (r_MPC_S2 * (r_PGD_u2 - r_Cmd_u2_Prev)) + (r_B22 * r_MPC_Q2 * r_State_x2_Est);
r_Grad_u3 := (r_MPC_R3 * r_PGD_u3) + (r_MPC_S3 * (r_PGD_u3 - r_Cmd_u3_Prev)) + (r_B33 * r_MPC_Q3 * r_State_x3_Est);
r_Grad_u4 := (r_MPC_R4 * r_PGD_u4) + (r_MPC_S4 * (r_PGD_u4 - r_Cmd_u4_Prev)) + (r_B44 * r_MPC_Q4 * r_State_x4_Est);

r_PGD_u1 := r_PGD_u1 - (r_MPC_Alpha_PGD * r_Grad_u1);
r_PGD_u2 := r_PGD_u2 - (r_MPC_Alpha_PGD * r_Grad_u2);
r_PGD_u3 := r_PGD_u3 - (r_MPC_Alpha_PGD * r_Grad_u3);
r_PGD_u4 := r_PGD_u4 - (r_MPC_Alpha_PGD * r_Grad_u4);

(* --- PGD ITERATION 7 --- *)
r_Grad_u1 := (r_MPC_R1 * r_PGD_u1) + (r_MPC_S1 * (r_PGD_u1 - r_Cmd_u1_Prev)) + (r_B11 * r_MPC_Q1 * r_State_x1_Est);
r_Grad_u2 := (r_MPC_R2 * r_PGD_u2) + (r_MPC_S2 * (r_PGD_u2 - r_Cmd_u2_Prev)) + (r_B22 * r_MPC_Q2 * r_State_x2_Est);
r_Grad_u3 := (r_MPC_R3 * r_PGD_u3) + (r_MPC_S3 * (r_PGD_u3 - r_Cmd_u3_Prev)) + (r_B33 * r_MPC_Q3 * r_State_x3_Est);
r_Grad_u4 := (r_MPC_R4 * r_PGD_u4) + (r_MPC_S4 * (r_PGD_u4 - r_Cmd_u4_Prev)) + (r_B44 * r_MPC_Q4 * r_State_x4_Est);

r_PGD_u1 := r_PGD_u1 - (r_MPC_Alpha_PGD * r_Grad_u1);
r_PGD_u2 := r_PGD_u2 - (r_MPC_Alpha_PGD * r_Grad_u2);
r_PGD_u3 := r_PGD_u3 - (r_MPC_Alpha_PGD * r_Grad_u3);
r_PGD_u4 := r_PGD_u4 - (r_MPC_Alpha_PGD * r_Grad_u4);

(* --- PGD ITERATION 8 --- *)
r_Grad_u1 := (r_MPC_R1 * r_PGD_u1) + (r_MPC_S1 * (r_PGD_u1 - r_Cmd_u1_Prev)) + (r_B11 * r_MPC_Q1 * r_State_x1_Est);
r_Grad_u2 := (r_MPC_R2 * r_PGD_u2) + (r_MPC_S2 * (r_PGD_u2 - r_Cmd_u2_Prev)) + (r_B22 * r_MPC_Q2 * r_State_x2_Est);
r_Grad_u3 := (r_MPC_R3 * r_PGD_u3) + (r_MPC_S3 * (r_PGD_u3 - r_Cmd_u3_Prev)) + (r_B33 * r_MPC_Q3 * r_State_x3_Est);
r_Grad_u4 := (r_MPC_R4 * r_PGD_u4) + (r_MPC_S4 * (r_PGD_u4 - r_Cmd_u4_Prev)) + (r_B44 * r_MPC_Q4 * r_State_x4_Est);

r_PGD_u1 := r_PGD_u1 - (r_MPC_Alpha_PGD * r_Grad_u1);
r_PGD_u2 := r_PGD_u2 - (r_MPC_Alpha_PGD * r_Grad_u2);
r_PGD_u3 := r_PGD_u3 - (r_MPC_Alpha_PGD * r_Grad_u3);
r_PGD_u4 := r_PGD_u4 - (r_MPC_Alpha_PGD * r_Grad_u4);

(* --- PGD ITERATION 9 --- *)
r_Grad_u1 := (r_MPC_R1 * r_PGD_u1) + (r_MPC_S1 * (r_PGD_u1 - r_Cmd_u1_Prev)) + (r_B11 * r_MPC_Q1 * r_State_x1_Est);
r_Grad_u2 := (r_MPC_R2 * r_PGD_u2) + (r_MPC_S2 * (r_PGD_u2 - r_Cmd_u2_Prev)) + (r_B22 * r_MPC_Q2 * r_State_x2_Est);
r_Grad_u3 := (r_MPC_R3 * r_PGD_u3) + (r_MPC_S3 * (r_PGD_u3 - r_Cmd_u3_Prev)) + (r_B33 * r_MPC_Q3 * r_State_x3_Est);
r_Grad_u4 := (r_MPC_R4 * r_PGD_u4) + (r_MPC_S4 * (r_PGD_u4 - r_Cmd_u4_Prev)) + (r_B44 * r_MPC_Q4 * r_State_x4_Est);

r_PGD_u1 := r_PGD_u1 - (r_MPC_Alpha_PGD * r_Grad_u1);
r_PGD_u2 := r_PGD_u2 - (r_MPC_Alpha_PGD * r_Grad_u2);
r_PGD_u3 := r_PGD_u3 - (r_MPC_Alpha_PGD * r_Grad_u3);
r_PGD_u4 := r_PGD_u4 - (r_MPC_Alpha_PGD * r_Grad_u4);

(* --- PGD ITERATION 10 (FINAL CONVERGENCE CHECK) --- *)
r_Grad_u1 := (r_MPC_R1 * r_PGD_u1) + (r_MPC_S1 * (r_PGD_u1 - r_Cmd_u1_Prev)) + (r_B11 * r_MPC_Q1 * r_State_x1_Est);
r_Grad_u2 := (r_MPC_R2 * r_PGD_u2) + (r_MPC_S2 * (r_PGD_u2 - r_Cmd_u2_Prev)) + (r_B22 * r_MPC_Q2 * r_State_x2_Est);
r_Grad_u3 := (r_MPC_R3 * r_PGD_u3) + (r_MPC_S3 * (r_PGD_u3 - r_Cmd_u3_Prev)) + (r_B33 * r_MPC_Q3 * r_State_x3_Est);
r_Grad_u4 := (r_MPC_R4 * r_PGD_u4) + (r_MPC_S4 * (r_PGD_u4 - r_Cmd_u4_Prev)) + (r_B44 * r_MPC_Q4 * r_State_x4_Est);

r_PGD_u1 := r_PGD_u1 - (r_MPC_Alpha_PGD * r_Grad_u1);
r_PGD_u2 := r_PGD_u2 - (r_MPC_Alpha_PGD * r_Grad_u2);
r_PGD_u3 := r_PGD_u3 - (r_MPC_Alpha_PGD * r_Grad_u3);
r_PGD_u4 := r_PGD_u4 - (r_MPC_Alpha_PGD * r_Grad_u4);

(* --- 3.2 ENFORCE ACTUATOR SLEW RATE CONSTRAINTS --- *)
(* Turret Current Slew Rate Limiting [A/ms] *)
IF (r_PGD_u1 - r_Cmd_u1_Prev) > r_Slew_Turret_Current_Max THEN
    r_PGD_u1 := r_Cmd_u1_Prev + r_Slew_Turret_Current_Max;
ELSIF (r_PGD_u1 - r_Cmd_u1_Prev) < (-1.0 * r_Slew_Turret_Current_Max) THEN
    r_PGD_u1 := r_Cmd_u1_Prev - r_Slew_Turret_Current_Max;
END_IF;

(* Gantry X Thrust Force Slew Rate Limiting [N/ms] *)
IF (r_PGD_u2 - r_Cmd_u2_Prev) > r_Slew_Gantry_Force_X_Max THEN
    r_PGD_u2 := r_Cmd_u2_Prev + r_Slew_Gantry_Force_X_Max;
ELSIF (r_PGD_u2 - r_Cmd_u2_Prev) < (-1.0 * r_Slew_Gantry_Force_X_Max) THEN
    r_PGD_u2 := r_Cmd_u2_Prev - r_Slew_Gantry_Force_X_Max;
END_IF;

(* Gantry Y Thrust Force Slew Rate Limiting [N/ms] *)
IF (r_PGD_u3 - r_Cmd_u3_Prev) > r_Slew_Gantry_Force_Y_Max THEN
    r_PGD_u3 := r_Cmd_u3_Prev + r_Slew_Gantry_Force_Y_Max;
ELSIF (r_PGD_u3 - r_Cmd_u3_Prev) < (-1.0 * r_Slew_Gantry_Force_Y_Max) THEN
    r_PGD_u3 := r_Cmd_u3_Prev - r_Slew_Gantry_Force_Y_Max;
END_IF;

(* Vacuum Proportional Solenoid Duty Slew Rate Limiting [%/ms] *)
IF (r_PGD_u4 - r_Cmd_u4_Prev) > r_Slew_Vac_Duty_Max THEN
    r_PGD_u4 := r_Cmd_u4_Prev + r_Slew_Vac_Duty_Max;
ELSIF (r_PGD_u4 - r_Cmd_u4_Prev) < (-1.0 * r_Slew_Vac_Duty_Max) THEN
    r_PGD_u4 := r_Cmd_u4_Prev - r_Slew_Vac_Duty_Max;
END_IF;

(* --- 3.3 HARD SATURATION PROJECTION ONTO ACTUATOR BOUNDS --- *)
IF r_PGD_u1 > r_Lim_Turret_Torque_Max THEN r_PGD_u1 := r_Lim_Turret_Torque_Max; END_IF;
IF r_PGD_u1 < r_Lim_Turret_Torque_Min THEN r_PGD_u1 := r_Lim_Turret_Torque_Min; END_IF;

IF r_PGD_u2 > r_Lim_Gantry_Force_X_Max THEN r_PGD_u2 := r_Lim_Gantry_Force_X_Max; END_IF;
IF r_PGD_u2 < r_Lim_Gantry_Force_X_Min THEN r_PGD_u2 := r_Lim_Gantry_Force_X_Min; END_IF;

IF r_PGD_u3 > r_Lim_Gantry_Force_Y_Max THEN r_PGD_u3 := r_Lim_Gantry_Force_Y_Max; END_IF;
IF r_PGD_u3 < r_Lim_Gantry_Force_Y_Min THEN r_PGD_u3 := r_Lim_Gantry_Force_Y_Min; END_IF;

IF r_PGD_u4 > r_Lim_Vac_Duty_Max THEN r_PGD_u4 := r_Lim_Vac_Duty_Max; END_IF;
IF r_PGD_u4 < r_Lim_Vac_Duty_Min THEN r_PGD_u4 := r_Lim_Vac_Duty_Min; END_IF;

(* Commit Optimized Commands to Servo Actuator Channels *)
r_Turret_Torque_Cmd  := r_PGD_u1;
r_Gantry_Force_Cmd_X := r_PGD_u2;
r_Gantry_Force_Cmd_Y := r_PGD_u3;
r_Vacuum_Valve_Duty  := r_PGD_u4;

(* Update History for Next Sample Step *)
r_Cmd_u1_Prev := r_PGD_u1;
r_Cmd_u2_Prev := r_PGD_u2;
r_Cmd_u3_Prev := r_PGD_u3;
r_Cmd_u4_Prev := r_PGD_u4;

(* --- 3.4 ON-THE-FLY OPTICAL VISION STROBE TIMING & FLIGHT COMPENSATION --- *)
(* Scalar Linear Flight Velocity: v_gantry = sqrt(v_x^2 + v_y^2) [mm/s] *)
r_Gantry_Velocity_Mag := SQRT((r_Gantry_Linear_Vel_X * r_Gantry_Linear_Vel_X) + (r_Gantry_Linear_Vel_Y * r_Gantry_Linear_Vel_Y));

(* Predictive Strobe Lead Time: Compensate for Hardware Optical Shutter & CMOS Transfer Latency (< 0.1 ms) *)
IF r_Gantry_Velocity_Mag > 10.0 THEN
    r_Strobe_Lead_Time_Comp := r_Camera_Optical_Latency;
    r_Flight_Offset_Comp_X  := (r_Gantry_Linear_Vel_X * 0.001) * r_Strobe_Lead_Time_Comp * 1000.0; (* [um] *)
    r_Flight_Offset_Comp_Y  := (r_Gantry_Linear_Vel_Y * 0.001) * r_Strobe_Lead_Time_Comp * 1000.0; (* [um] *)
ELSE
    r_Strobe_Lead_Time_Comp := 0.0;
    r_Flight_Offset_Comp_X  := 0.0;
    r_Flight_Offset_Comp_Y  := 0.0;
END_IF;

(* --- 3.5 SMART TAPE FEEDER DYNAMIC ELECTRONIC PACING --- *)
(* Angular Distance Remaining to Next Turret Pick Pocket Position (22.5 deg Pitch) *)
r_Turret_Angle_To_Pick := 22.500 - (r_Turret_Angular_Pos - (DINT_TO_REAL(TRUNC(r_Turret_Angular_Pos / 22.500)) * 22.500));
IF r_Turret_Angle_To_Pick < 0.0 THEN r_Turret_Angle_To_Pick := r_Turret_Angle_To_Pick + 22.500; END_IF;

IF r_Turret_Angular_Vel > 50.0 THEN
    r_Time_To_Next_Pick_Window := (r_Turret_Angle_To_Pick / r_Turret_Angular_Vel) * 1000.0; (* [ms] *)
    IF r_Time_To_Next_Pick_Window > 1.000 THEN
        r_Feeder_Dynamic_Pacing_Vel := (r_Tape_Index_Pitch / r_Time_To_Next_Pick_Window) * 1000.0; (* [mm/s] *)
    ELSE
        r_Feeder_Dynamic_Pacing_Vel := 250.0; (* Saturated Peak Tape Advance Velocity [mm/s] *)
    END_IF;
ELSE
    r_Time_To_Next_Pick_Window := 36.00; (* Nominal 100k CPH Cycle Time Window [ms] *)
    r_Feeder_Dynamic_Pacing_Vel := (r_Tape_Index_Pitch / 36.00) * 1000.0;
END_IF;

IF r_Feeder_Dynamic_Pacing_Vel > 350.0 THEN r_Feeder_Dynamic_Pacing_Vel := 350.0; END_IF;
IF r_Feeder_Dynamic_Pacing_Vel < 10.0 THEN r_Feeder_Dynamic_Pacing_Vel := 10.0; END_IF;
r_Feeder_Velocity_Cmd := r_Feeder_Dynamic_Pacing_Vel;
""")

    # =========================================================================
    # PART 5: PHASE 4 - 12-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE
    # =========================================================================
    parts.append("""
(* ==================================================================================================== *)
(* PHASE 4: 12-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (FSM)                         *)
(* NOMINAL THROUGHPUT: 100,000 COMPONENTS/HOUR (36.00 ms NOMINAL COMPLETE CYCLE TIME PER COMPONENT)     *)
(* STAGES:                                                                                              *)
(*   STAGE 01: TURRET_HOMING                  (Absolute Index & Optical Scale Origin Alignment)         *)
(*   STAGE 02: FEEDER_PITCH_SYNC              (Tape Feeder Electronic Gearbox & Reel Tension Lock)       *)
(*   STAGE 03: FEEDER_READY_INTERLOCK         (Pocket Part Optical Presence & Peeler Clearance)         *)
(*   STAGE 04: VACUUM_PICK                    (Nozzle Z Plunge, Proportional Vacuum Suction Pulse)      *)
(*   STAGE 05: NOZZLE_ROTARY_SWEEP            (Turret Indexing Rotation past Vacuum Seal Manifold)      *)
(*   STAGE 06: ON_THE_FLY_VISION_STROBE       (Flying LED Nanosecond Strobe & Telecentric Trigger)      *)
(*   STAGE 07: COMPONENT_OFFSET_CALCULATE     (FPGA Sub-Pixel Centroid Offset & Tombstone Check)        *)
(*   STAGE 08: GANTRY_FLYING_INTERPOLATION    (5-Axis Flying S-Curve Trajectory to PCB Pad Coordinate)  *)
(*   STAGE 09: COMPONENT_PLACE                (Z Landing, Closed-Loop Voice-Coil Force Regulation)      *)
(*   STAGE 10: BLOW_OFF_SEAT                  (Positive Seating Air Puff +0.35 bar, Vacuum Dump)        *)
(*   STAGE 11: REJECT_PURGE                   (Defective/Tombstone Part High-Pressure Eject to Chute)   *)
(*   STAGE 12: CYCLE_COMPLETE_PACING          (Throughput Tally, CPH Calculation, Feeder Buffer Loop)   *)
(*   STAGE 99: FAULT_EMERGENCY                (Controlled Deceleration, Vacuum Hold, Power Shutdown)    *)
(* ==================================================================================================== *)

(* Update State Transition Edge Detector and Local Stage Timers *)
IF i_PackML_State <> i_PackML_Prev_State THEN
    b_Stage_First_Scan := TRUE;
    r_Stage_Timer := 0.0;
    i_PackML_Prev_State := i_PackML_State;
ELSE
    b_Stage_First_Scan := FALSE;
    r_Stage_Timer := r_Stage_Timer + (r_Ts * 1000.0);
END_IF;

r_Cycle_Elapsed_Time := r_Cycle_Elapsed_Time + (r_Ts * 1000.0);

(* Global Safety Interlock Permissive Override *)
IF NOT b_Enable OR NOT b_Safety_Gate_Closed OR NOT b_EStop_Ok OR b_Vac_TMR_Tripped OR b_Air_TMR_Tripped THEN
    i_PackML_State := 99; (* Transition Immediately to Safe Emergency State *)
END_IF;

CASE i_PackML_State OF

    0: (* --- STAGE 01: TURRET_HOMING --- *)
        b_Ready := FALSE;
        b_Active := FALSE;
        b_Vacuum_Solenoid_On := FALSE;
        b_BlowOff_Solenoid := FALSE;
        b_Vision_Strobe_Trigger := FALSE;
        b_Purge_Diverter_Active := FALSE;
        b_Feeder_Index_Pulse := FALSE;
        b_Pacing_Synchronized := FALSE;

        (* Verify Turret Zero-Index Pulse and Linear Encoder Home Marks *)
        IF b_Enable AND b_Safety_Gate_Closed AND b_Air_Supply_Permissive THEN
            IF (r_Turret_Angular_Pos >= 0.0) AND (r_Turret_Angular_Pos <= 360.0) AND
               (r_Gantry_Linear_Pos_X >= 0.0) AND (r_Gantry_Linear_Pos_Y >= 0.0) THEN
                IF r_Stage_Timer >= 10.000 THEN
                    i_PackML_State := 1; (* Turret & Gantry Origin Verified -> Feeder Sync *)
                END_IF;
            END_IF;
        END_IF;

    1: (* --- STAGE 02: FEEDER_PITCH_SYNC --- *)
        b_Ready := TRUE;
        b_Active := TRUE;
        b_Feeder_Tension_Release := TRUE;

        (* Synchronize Electronic Feeder Drive with Active Pick Lane *)
        IF b_Feeder_Pitch_Locked AND (r_Feeder_Tape_Tension >= 3.0) AND (r_Feeder_Tape_Tension <= 15.0) THEN
            IF r_Stage_Timer >= 2.000 THEN
                b_Pacing_Synchronized := TRUE;
                i_PackML_State := 2; (* Feeder Pacing Locked -> Part Interlock Check *)
            END_IF;
        ELSIF r_Stage_Timer >= 25.000 THEN
            (* Feeder Tension Timeout / Snag Hazard *)
            i_PackML_State := 99;
        END_IF;

    2: (* --- STAGE 03: FEEDER_READY_INTERLOCK --- *)
        (* Check Optical Part Detection Sensor Inside Tape Embossed Pocket *)
        IF b_Feeder_Part_Present THEN
            b_Feeder_Index_Pulse := FALSE;
            IF r_Stage_Timer >= 1.000 THEN
                i_PackML_State := 3; (* Part Present Confirmed -> Plunge and Vacuum Pick *)
            END_IF;
        ELSE
            (* Empty Pocket Detected: Execute High-Speed Micro-Step Advance *)
            b_Feeder_Index_Pulse := TRUE;
            IF r_Stage_Timer >= 15.000 THEN
                (* Persistent Feeder Starvation / Carrier Tape Depletion *)
                b_Warning := TRUE;
                i_PackML_State := 11; (* Route to Tape Advance / Purge Check *)
            END_IF;
        END_IF;

    3: (* --- STAGE 04: VACUUM_PICK --- *)
        (* Nozzle Plunge Descent to Component Surface & Activate High-Speed Vacuum Solenoid *)
        b_Vacuum_Solenoid_On := TRUE;
        b_BlowOff_Solenoid := FALSE;
        r_Nozzle_Z_Force_Cmd := 1.200; (* 1.2 N Gentle Pick Contact Touchdown Force [N] *)

        (* Vacuum Seal Verification Threshold: Pressure Must Reach Below -0.650 bar *)
        IF r_Voted_Vacuum_Pressure <= -0.650 THEN
            di_Pick_Attempt_Counter := di_Pick_Attempt_Counter + 1;
            di_Total_Components_Picked := di_Total_Components_Picked + 1;
            IF r_Stage_Timer >= 2.500 THEN
                i_PackML_State := 4; (* Vacuum Grip Established -> Rotary Sweep *)
            END_IF;
        ELSIF r_Stage_Timer >= 8.000 THEN
            (* Missed Pick / Insufficient Vacuum Grip: Abort Pick Cycle *)
            di_Pick_Attempt_Counter := di_Pick_Attempt_Counter + 1;
            di_Total_Components_Picked := di_Total_Components_Picked + 1;
            i_PackML_State := 10; (* Transition to Purge / Eject *)
        END_IF;

    4: (* --- STAGE 05: NOZZLE_ROTARY_SWEEP --- *)
        (* Turret Retracts Nozzle to Flight Level and Rotates towards Optical Camera *)
        r_Nozzle_Z_Force_Cmd := 0.0; (* Retract to Home Z *)

        (* Verify Sustained Vacuum Grip During High-Speed Turret Acceleration *)
        IF r_Voted_Vacuum_Pressure > -0.450 THEN
            (* Component Dropped in Flight *)
            i_PackML_State := 10; (* Component Purge / Fault Tally *)
        ELSE
            IF r_Stage_Timer >= 3.000 THEN
                i_PackML_State := 5; (* Positioned Above Telecentric Optics -> Vision Strobe *)
            END_IF;
        END_IF;

    5: (* --- STAGE 06: ON_THE_FLY_VISION_STROBE --- *)
        (* Fire Nanosecond Pulsed Telecentric LED Strobe with Lead Compensation *)
        b_Vision_Strobe_Trigger := TRUE;

        IF r_Stage_Timer >= 0.500 THEN
            b_Vision_Strobe_Trigger := FALSE;
            i_PackML_State := 6; (* Strobe Fired -> Await FPGA Centroid Calculation *)
        END_IF;

    6: (* --- STAGE 07: COMPONENT_OFFSET_CALCULATE --- *)
        (* Await FPGA Vision Optical Co-Processor Feature Extraction *)
        IF b_Vision_Inspection_Done THEN
            IF b_Vision_Component_Pass AND NOT b_Vision_Tombstone_Detected AND NOT b_Vision_Chipped_Die THEN
                (* Check Centroid Offset Bounds: Must be within +/- 75.0 um *)
                IF (ABS(r_Vision_Offset_X) <= 75.00) AND (ABS(r_Vision_Offset_Y) <= 75.00) AND (ABS(r_Vision_Offset_Theta) <= 15.00) THEN
                    (* Calculate Micro-Spindle Theta Correction Command *)
                    r_Nozzle_Theta_Cmd := r_Target_PCB_Theta - r_Vision_Offset_Theta;
                    i_PackML_State := 7; (* Vision Validated -> Flying Gantry Interpolation *)
                ELSE
                    (* Uncorrectable Centroid Offset *)
                    i_PackML_State := 10; (* Route to Reject Purge *)
                END_IF;
            ELSE
                (* Component Vision Defect: Tombstone, Chipped Silicon, or Inverted *)
                i_PackML_State := 10; (* Route to Reject Purge *)
            END_IF;
        ELSIF r_Stage_Timer >= 6.000 THEN
            (* Vision Coprocessor Timeout *)
            b_Warning := TRUE;
            i_PackML_State := 10; (* Reject Component on Vision Timeout *)
        END_IF;

    7: (* --- STAGE 08: GANTRY_FLYING_INTERPOLATION --- *)
        (* Synchronized Gantry Flying Trajectory Arrival over Target PCB Pad *)
        (* Apply Dynamic Flight Offset Corrections Calculated in Phase 3 *)
        IF (ABS(r_Gantry_Linear_Pos_X - (r_Target_PCB_Coord_X + r_Flight_Offset_Comp_X)) <= 1.500) AND
           (ABS(r_Gantry_Linear_Pos_Y - (r_Target_PCB_Coord_Y + r_Flight_Offset_Comp_Y)) <= 1.500) THEN
            IF r_Stage_Timer >= 4.000 THEN
                i_PackML_State := 8; (* Gantry Settled On Target Pad -> Component Place *)
            END_IF;
        ELSIF r_Stage_Timer >= 18.000 THEN
            (* Gantry S-Curve Kinematic Motion Timeout *)
            i_PackML_State := 99;
        END_IF;

    8: (* --- STAGE 09: COMPONENT_PLACE --- *)
        (* Nozzle Rapid Descent to PCB Surface; Regulate Landing Touchdown Force *)
        r_Nozzle_Z_Force_Cmd := r_Placement_Force_Setpoint;

        (* Touchdown Piezo Sensor Feedback Check *)
        IF (r_Nozzle_Touchdown_Force >= (r_Placement_Force_Setpoint * 0.70)) AND
           (r_Nozzle_Touchdown_Force <= (r_Placement_Force_Setpoint * 1.30)) THEN
            IF r_Stage_Timer >= 2.000 THEN
                i_PackML_State := 9; (* Touchdown Established -> Blow-off Seating *)
            END_IF;
        ELSIF r_Stage_Timer >= 7.000 THEN
            (* Landing Force Out of Spec / Uneven Board Warpage *)
            i_PackML_State := 9; (* Proceed to Blow-off to Prevent Head Drag *)
        END_IF;

    9: (* --- STAGE 10: BLOW_OFF_SEAT --- *)
        (* De-energize Vacuum Solenoid; Inject Positive Air Puff (+0.35 bar, 3.5 ms duration) *)
        b_Vacuum_Solenoid_On := FALSE;
        b_BlowOff_Solenoid := TRUE;
        r_Nozzle_Z_Force_Cmd := 0.200; (* Reduce Contact Force *)

        IF r_Stage_Timer >= 3.500 THEN
            b_BlowOff_Solenoid := FALSE;
            r_Nozzle_Z_Force_Cmd := 0.0; (* Retract Nozzle Clear of PCB Component *)
            di_Place_Success_Counter := di_Place_Success_Counter + 1;
            di_Total_Components_Placed := di_Total_Components_Placed + 1;
            i_PackML_State := 11; (* Successful Placement -> Complete and Pace *)
        END_IF;

    10: (* --- STAGE 11: REJECT_PURGE --- *)
        (* Defective Component Purge: Rotate to Reject Chute and Execute Blast Ejection *)
        b_Vacuum_Solenoid_On := FALSE;
        b_BlowOff_Solenoid := TRUE;
        b_Purge_Diverter_Active := TRUE;

        IF r_Stage_Timer >= 5.000 THEN
            b_BlowOff_Solenoid := FALSE;
            b_Purge_Diverter_Active := FALSE;
            di_Reject_Purge_Counter := di_Reject_Purge_Counter + 1;
            di_Total_Components_Purged := di_Total_Components_Purged + 1;
            i_PackML_State := 11; (* Purge Complete -> Next Cycle Pacing *)
        END_IF;

    11: (* --- STAGE 12: CYCLE_COMPLETE_PACING --- *)
        b_Vacuum_Solenoid_On := FALSE;
        b_BlowOff_Solenoid := FALSE;
        b_Vision_Strobe_Trigger := FALSE;
        b_Purge_Diverter_Active := FALSE;

        (* Advance Tape Feeder to Next Component Pocket for Next Sequence *)
        b_Feeder_Index_Pulse := TRUE;

        (* Compute Real-Time Running Placement CPH and Statistical Quality *)
        IF r_Cycle_Elapsed_Time > 5.000 THEN
            r_Hourly_Placement_Rate := (3600.0 * 1000.0) / r_Cycle_Elapsed_Time;
            r_Cycle_Time_History[i_History_Index] := r_Cycle_Elapsed_Time;
            i_History_Index := i_History_Index + 1;
            IF i_History_Index > 16 THEN i_History_Index := 1; END_IF;
        END_IF;

        (* Yield Percentage Calculation *)
        IF di_Total_Components_Picked > 0 THEN
            r_Placement_Yield_Pct := (DINT_TO_REAL(di_Total_Components_Placed) / DINT_TO_REAL(di_Total_Components_Picked)) * 100.0;
        ELSE
            r_Placement_Yield_Pct := 100.0;
        END_IF;

        r_Estimated_CPH := r_Hourly_Placement_Rate;
        r_Cycle_Elapsed_Time := 0.0; (* Reset Cycle Clock *)

        IF r_Stage_Timer >= 1.000 THEN
            b_Feeder_Index_Pulse := FALSE;
            IF b_Enable AND b_Safety_Gate_Closed THEN
                i_PackML_State := 2; (* Immediate Continuous Loop to STAGE 03 (FEEDER READY) *)
            ELSE
                i_PackML_State := 0; (* Return to Turret Homing *)
            END_IF;
        END_IF;

    99: (* --- STAGE 99: FAULT_EMERGENCY --- *)
        b_Ready := FALSE;
        b_Active := FALSE;
        b_Fault := TRUE;
        b_Vacuum_Solenoid_On := FALSE;
        b_BlowOff_Solenoid := FALSE;
        b_Vision_Strobe_Trigger := FALSE;
        b_Purge_Diverter_Active := FALSE;
        b_Feeder_Index_Pulse := FALSE;
        b_Feeder_Tension_Release := FALSE;
        b_Pacing_Synchronized := FALSE;

        (* Safe Dynamic Deceleration Current & Force Limits *)
        r_Turret_Torque_Cmd  := 0.0;
        r_Gantry_Force_Cmd_X := 0.0;
        r_Gantry_Force_Cmd_Y := 0.0;
        r_Nozzle_Z_Force_Cmd := 0.0;
        r_Vacuum_Valve_Duty  := 0.0;
        r_Feeder_Velocity_Cmd := 0.0;

        (* Emergency State Latch: Requires Explicit Rising Edge on b_Reset to Clear *)
        IF b_Reset AND b_Safety_Gate_Closed AND b_EStop_Ok AND NOT b_Vac_TMR_Tripped AND NOT b_Air_TMR_Tripped THEN
            b_Fault := FALSE;
            b_Warning := FALSE;
            i_PackML_State := 0; (* Re-initialize Homing Sequence *)
        END_IF;

END_CASE;
""")

    # =========================================================================
    # PART 6: PHASE 5 - ANSI/ISA-18.2 MULTI-TIER ALARMS & BIT-PACKED TELEMETRY
    # =========================================================================
    parts.append("""
(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER ALARM MANAGEMENT & 32-BIT TELEMETRY PACKING                        *)
(* STANDARD COMPLIANCE: ANSI/ISA-18.2-2016 (MANAGEMENT OF ALARM SYSTEMS FOR THE PROCESS INDUSTRIES)      *)
(* 8 MONITORED CRITICAL PROCESS VARIABLES WITH HH, H, L, LL DEADBAND HYSTERESIS & FIRST-OUT ESCALATION  *)
(* 5x 32-BIT BIT-PACKED FIELDBUS TELEMETRY WORDS FOR MES / SCADA / EDGE ANALYTICS                       *)
(* ==================================================================================================== *)

(* --- 5.1 ALARM 1: MAIN VACUUM PICK MANIFOLD PRESSURE [bar] --- *)
IF r_Voted_Vacuum_Pressure >= r_Trip_Vac_HH THEN
    b_Alarm_Vac_HH := TRUE;
    IF i_First_Out_Alarm_Code = 0 THEN i_First_Out_Alarm_Code := 101; END_IF;
ELSIF r_Voted_Vacuum_Pressure < (r_Trip_Vac_HH - r_Deadband_Vacuum) THEN
    b_Alarm_Vac_HH := FALSE;
END_IF;

IF r_Voted_Vacuum_Pressure >= r_Trip_Vac_H THEN
    b_Alarm_Vac_H := TRUE;
ELSIF r_Voted_Vacuum_Pressure < (r_Trip_Vac_H - r_Deadband_Vacuum) THEN
    b_Alarm_Vac_H := FALSE;
END_IF;

IF r_Voted_Vacuum_Pressure <= r_Trip_Vac_LL THEN
    b_Alarm_Vac_LL := TRUE;
ELSIF r_Voted_Vacuum_Pressure > (r_Trip_Vac_LL + r_Deadband_Vacuum) THEN
    b_Alarm_Vac_LL := FALSE;
END_IF;

(* --- 5.2 ALARM 2: MAIN PNEUMATIC SUPPLY PRESSURE [bar] --- *)
IF r_Voted_Air_Pressure >= r_Trip_Air_HH THEN
    b_Alarm_Air_HH := TRUE;
    IF i_First_Out_Alarm_Code = 0 THEN i_First_Out_Alarm_Code := 201; END_IF;
ELSIF r_Voted_Air_Pressure < (r_Trip_Air_HH - r_Deadband_Pneumatic) THEN
    b_Alarm_Air_HH := FALSE;
END_IF;

IF r_Voted_Air_Pressure <= r_Trip_Air_LL THEN
    b_Alarm_Air_LL := TRUE;
    IF i_First_Out_Alarm_Code = 0 THEN i_First_Out_Alarm_Code := 204; END_IF;
ELSIF r_Voted_Air_Pressure > (r_Trip_Air_LL + r_Deadband_Pneumatic) THEN
    b_Alarm_Air_LL := FALSE;
END_IF;

(* --- 5.3 ALARM 3: TURRET TORQUE MOTOR TEMPERATURE [deg C] --- *)
IF r_Turret_Motor_Temp >= r_Trip_Turret_Temp_HH THEN
    b_Alarm_Turret_Temp_HH := TRUE;
    IF i_First_Out_Alarm_Code = 0 THEN i_First_Out_Alarm_Code := 301; END_IF;
ELSIF r_Turret_Motor_Temp < (r_Trip_Turret_Temp_HH - r_Deadband_Temperature) THEN
    b_Alarm_Turret_Temp_HH := FALSE;
END_IF;

IF r_Turret_Motor_Temp >= r_Trip_Turret_Temp_H THEN
    b_Alarm_Turret_Temp_H := TRUE;
ELSIF r_Turret_Motor_Temp < (r_Trip_Turret_Temp_H - r_Deadband_Temperature) THEN
    b_Alarm_Turret_Temp_H := FALSE;
END_IF;

(* --- 5.4 ALARM 4: GANTRY LINEAR MOTOR X-AXIS TEMPERATURE [deg C] --- *)
IF r_Gantry_Motor_X_Temp >= r_Trip_Gantry_X_Temp_HH THEN
    b_Alarm_Gantry_X_Temp_HH := TRUE;
    IF i_First_Out_Alarm_Code = 0 THEN i_First_Out_Alarm_Code := 401; END_IF;
ELSIF r_Gantry_Motor_X_Temp < (r_Trip_Gantry_X_Temp_HH - r_Deadband_Temperature) THEN
    b_Alarm_Gantry_X_Temp_HH := FALSE;
END_IF;

IF r_Gantry_Motor_X_Temp >= r_Trip_Gantry_X_Temp_H THEN
    b_Alarm_Gantry_X_Temp_H := TRUE;
ELSIF r_Gantry_Motor_X_Temp < (r_Trip_Gantry_X_Temp_H - r_Deadband_Temperature) THEN
    b_Alarm_Gantry_X_Temp_H := FALSE;
END_IF;

(* --- 5.5 ALARM 5: GANTRY LINEAR MOTOR Y-AXIS TEMPERATURE [deg C] --- *)
IF r_Gantry_Motor_Y_Temp >= r_Trip_Gantry_Y_Temp_HH THEN
    b_Alarm_Gantry_Y_Temp_HH := TRUE;
    IF i_First_Out_Alarm_Code = 0 THEN i_First_Out_Alarm_Code := 501; END_IF;
ELSIF r_Gantry_Motor_Y_Temp < (r_Trip_Gantry_Y_Temp_HH - r_Deadband_Temperature) THEN
    b_Alarm_Gantry_Y_Temp_HH := FALSE;
END_IF;

IF r_Gantry_Motor_Y_Temp >= r_Trip_Gantry_Y_Temp_H THEN
    b_Alarm_Gantry_Y_Temp_H := TRUE;
ELSIF r_Gantry_Motor_Y_Temp < (r_Trip_Gantry_Y_Temp_H - r_Deadband_Temperature) THEN
    b_Alarm_Gantry_Y_Temp_H := FALSE;
END_IF;

(* --- 5.6 ALARM 6: TOUCHDOWN PLACEMENT FORCE [N] --- *)
IF r_Nozzle_Touchdown_Force >= r_Trip_Place_Force_HH THEN
    b_Alarm_Place_Force_HH := TRUE;
    IF i_First_Out_Alarm_Code = 0 THEN i_First_Out_Alarm_Code := 601; END_IF;
ELSIF r_Nozzle_Touchdown_Force < (r_Trip_Place_Force_HH - r_Deadband_Force) THEN
    b_Alarm_Place_Force_HH := FALSE;
END_IF;

IF (r_Nozzle_Touchdown_Force <= r_Trip_Place_Force_LL) AND (i_PackML_State = 8) THEN
    b_Alarm_Place_Force_LL := TRUE;
ELSIF r_Nozzle_Touchdown_Force > (r_Trip_Place_Force_LL + r_Deadband_Force) THEN
    b_Alarm_Place_Force_LL := FALSE;
END_IF;

(* --- 5.7 ALARM 7: OPTICAL CENTROID ALIGNMENT OFFSET [um] --- *)
IF (ABS(r_Vision_Offset_X) >= r_Trip_Vision_Offset_HH) OR (ABS(r_Vision_Offset_Y) >= r_Trip_Vision_Offset_HH) THEN
    b_Alarm_Vision_Offset_HH := TRUE;
    IF i_First_Out_Alarm_Code = 0 THEN i_First_Out_Alarm_Code := 701; END_IF;
ELSIF (ABS(r_Vision_Offset_X) < (r_Trip_Vision_Offset_HH - r_Deadband_Offset)) AND
      (ABS(r_Vision_Offset_Y) < (r_Trip_Vision_Offset_HH - r_Deadband_Offset)) THEN
    b_Alarm_Vision_Offset_HH := FALSE;
END_IF;

(* --- 5.8 ALARM 8: FEEDER CARRIER TAPE WEB TENSION [N] --- *)
IF r_Feeder_Tape_Tension >= r_Trip_Tape_Tension_HH THEN
    b_Alarm_Tape_Tension_HH := TRUE;
    IF i_First_Out_Alarm_Code = 0 THEN i_First_Out_Alarm_Code := 801; END_IF;
ELSIF r_Feeder_Tape_Tension < (r_Trip_Tape_Tension_HH - 1.000) THEN
    b_Alarm_Tape_Tension_HH := FALSE;
END_IF;

IF r_Feeder_Tape_Tension <= r_Trip_Tape_Tension_LL THEN
    b_Alarm_Tape_Tension_LL := TRUE;
    IF i_First_Out_Alarm_Code = 0 THEN i_First_Out_Alarm_Code := 804; END_IF;
ELSIF r_Feeder_Tape_Tension > (r_Trip_Tape_Tension_LL + 1.000) THEN
    b_Alarm_Tape_Tension_LL := FALSE;
END_IF;

(* Alarm Reset Logic *)
IF b_Reset THEN
    i_First_Out_Alarm_Code := 0;
END_IF;

(* --- 5.9 BIT-PACKED 32-BIT FIELDBUS TELEMETRY WORD ENCODING --- *)
(* DWORD 1: Primary Machine Operational Status *)
dw_Status_Word_1 := 16#00000000;
IF b_Ready THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00000001; END_IF;
IF b_Active THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00000002; END_IF;
IF b_Fault THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00000004; END_IF;
IF b_Warning THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00000008; END_IF;
IF b_Pacing_Synchronized THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00000010; END_IF;
IF b_Vacuum_Solenoid_On THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00000020; END_IF;
IF b_BlowOff_Solenoid THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00000040; END_IF;
IF b_Vision_Strobe_Trigger THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00000080; END_IF;
IF b_Purge_Diverter_Active THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00000100; END_IF;
IF b_Feeder_Index_Pulse THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00000200; END_IF;
IF b_Feeder_Part_Present THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00000400; END_IF;
IF b_Vac_TMR_Degraded_2oo2 THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00000800; END_IF;
IF b_Vac_TMR_Degraded_1oo1 THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00001000; END_IF;
IF b_Air_TMR_Degraded THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00002000; END_IF;
IF b_Safety_Gate_Closed THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00004000; END_IF;
IF b_EStop_Ok THEN dw_Status_Word_1 := dw_Status_Word_1 OR 16#00008000; END_IF;

(* DWORD 2: PackML State & Active Subsystem Indexing *)
dw_Status_Word_2 := 16#00000000;
dw_Status_Word_2 := dw_Status_Word_2 OR INT_TO_DWORD(i_PackML_State);
dw_Status_Word_2 := dw_Status_Word_2 OR SHL(INT_TO_DWORD(i_Active_Nozzle_ID), 8);
dw_Status_Word_2 := dw_Status_Word_2 OR SHL(INT_TO_DWORD(i_Active_Feeder_Lane), 16);
dw_Status_Word_2 := dw_Status_Word_2 OR SHL(INT_TO_DWORD(i_First_Out_Alarm_Code), 24);

(* DWORD 3: Critical High-Priority Alarm Trip Word *)
dw_Alarm_Word_1 := 16#00000000;
IF b_Alarm_Vac_HH THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00000001; END_IF;
IF b_Alarm_Air_HH THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00000002; END_IF;
IF b_Alarm_Air_LL THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00000004; END_IF;
IF b_Alarm_Turret_Temp_HH THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00000008; END_IF;
IF b_Alarm_Gantry_X_Temp_HH THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00000010; END_IF;
IF b_Alarm_Gantry_Y_Temp_HH THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00000020; END_IF;
IF b_Alarm_Place_Force_HH THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00000040; END_IF;
IF b_Alarm_Vision_Offset_HH THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00000080; END_IF;
IF b_Alarm_Tape_Tension_HH THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00000100; END_IF;
IF b_Alarm_Tape_Tension_LL THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00000200; END_IF;
IF b_Vac_TMR_Tripped THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00000400; END_IF;
IF b_Air_TMR_Tripped THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00000800; END_IF;
IF b_Vision_Tombstone_Detected THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00001000; END_IF;
IF b_Vision_Chipped_Die THEN dw_Alarm_Word_1 := dw_Alarm_Word_1 OR 16#00002000; END_IF;

(* DWORD 4: Advisory & Maintenance Warning Word *)
dw_Alarm_Word_2 := 16#00000000;
IF b_Alarm_Vac_H THEN dw_Alarm_Word_2 := dw_Alarm_Word_2 OR 16#00000001; END_IF;
IF b_Alarm_Vac_LL THEN dw_Alarm_Word_2 := dw_Alarm_Word_2 OR 16#00000002; END_IF;
IF b_Alarm_Air_H THEN dw_Alarm_Word_2 := dw_Alarm_Word_2 OR 16#00000004; END_IF;
IF b_Alarm_Turret_Temp_H THEN dw_Alarm_Word_2 := dw_Alarm_Word_2 OR 16#00000008; END_IF;
IF b_Alarm_Gantry_X_Temp_H THEN dw_Alarm_Word_2 := dw_Alarm_Word_2 OR 16#00000010; END_IF;
IF b_Alarm_Gantry_Y_Temp_H THEN dw_Alarm_Word_2 := dw_Alarm_Word_2 OR 16#00000020; END_IF;
IF b_Alarm_Place_Force_H THEN dw_Alarm_Word_2 := dw_Alarm_Word_2 OR 16#00000040; END_IF;
IF b_Alarm_Place_Force_L THEN dw_Alarm_Word_2 := dw_Alarm_Word_2 OR 16#00000080; END_IF;
IF b_Alarm_Tape_Tension_H THEN dw_Alarm_Word_2 := dw_Alarm_Word_2 OR 16#00000100; END_IF;
IF b_Alarm_Tape_Tension_L THEN dw_Alarm_Word_2 := dw_Alarm_Word_2 OR 16#00000200; END_IF;
IF b_Vac_Discrep_Fault_AB THEN dw_Alarm_Word_2 := dw_Alarm_Word_2 OR 16#00000400; END_IF;
IF b_Vac_Discrep_Fault_BC THEN dw_Alarm_Word_2 := dw_Alarm_Word_2 OR 16#00000800; END_IF;
IF b_Vac_Discrep_Fault_CA THEN dw_Alarm_Word_2 := dw_Alarm_Word_2 OR 16#00001000; END_IF;

(* DWORD 5: Quality & Production Yield Status *)
dw_Quality_Word_1 := 16#00000000;
IF r_Placement_Yield_Pct >= 99.90 THEN dw_Quality_Word_1 := dw_Quality_Word_1 OR 16#00000001; END_IF;
IF r_Placement_Yield_Pct >= 99.50 THEN dw_Quality_Word_1 := dw_Quality_Word_1 OR 16#00000002; END_IF;
IF r_Estimated_CPH >= 95000.0 THEN dw_Quality_Word_1 := dw_Quality_Word_1 OR 16#00000004; END_IF;
IF r_Estimated_CPH >= 100000.0 THEN dw_Quality_Word_1 := dw_Quality_Word_1 OR 16#00000008; END_IF;
IF b_Vision_Component_Pass THEN dw_Quality_Word_1 := dw_Quality_Word_1 OR 16#00000010; END_IF;
IF NOT b_Vision_Tombstone_Detected THEN dw_Quality_Word_1 := dw_Quality_Word_1 OR 16#00000020; END_IF;
IF b_Vac_A_Valid_Internal THEN dw_Quality_Word_1 := dw_Quality_Word_1 OR 16#00000040; END_IF;
IF b_Vac_B_Valid_Internal THEN dw_Quality_Word_1 := dw_Quality_Word_1 OR 16#00000080; END_IF;
IF b_Vac_C_Valid_Internal THEN dw_Quality_Word_1 := dw_Quality_Word_1 OR 16#00000100; END_IF;

END_FUNCTION_BLOCK
""")

    st_code = "".join(parts)
    return st_code

def main():
    st_code = generate_st_code()
    assistant_content = f"```iec-st\n{st_code}\n```"
    
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content}
        ]
    }
    
    os.makedirs("data/swarm_raw", exist_ok=True)
    with open(TARGET_FILENAME, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
    
    print(f"Successfully generated and saved dataset to {TARGET_FILENAME}")
    print(f"File size: {os.path.getsize(TARGET_FILENAME):,} bytes")
    print(f"Structured Text length: {len(st_code):,} characters, {len(st_code.splitlines()):,} lines")

if __name__ == "__main__":
    main()
