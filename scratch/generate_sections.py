# scratch/generate_sections.py
"""
Section generators for FB_Automotive_Chassis_WheelAlignment_CamberToeRoboticCalibration
Adhering to Lumina V7 Max-Persona standards.
"""

def get_header_and_var():
    return """FUNCTION_BLOCK FB_Automotive_Chassis_WheelAlignment_CamberToeRoboticCalibration
(*
 ====================================================================================================
  PROJECT:       AUTOMOTIVE FINAL ASSEMBLY & CHASSIS END-OF-LINE (EOL) CALIBRATION FACILITY
  SUBSYSTEM:     AUTOMATED 3D CONTACTLESS WHEEL ALIGNMENT & EPS ROBOTIC CALIBRATION CELL
  DISCIPLINE:    CYBER-PHYSICAL MECHATRONICS / VEHICLE KINEMATICS / ADVANCED MODEL PREDICTIVE CONTROL
  IEC STANDARD:  IEC 61131-3 STRUCTURED TEXT 3RD EDITION (DETERMINISTIC EMBEDDED REAL-TIME CONTROL)
  AUTHOR:        LUMINA AI CLOUD SWARM - PRINCIPAL AUTOMATION FELLOW & CPS CHAIR (V7 MAX)
  TARGET CYCLE:  45.0 SECONDS TACT TIME | VEHICLE CLASS: LIGHT PASSENGER & COMMERCIAL VEHICLES
  CALIBRATION:   FRONT & REAR CAMBER, INDIVIDUAL TOE, TOTAL TOE, THRUST ANGLE, CASTOR, KPI, EPS ZERO
  REDUNDANCY:    2oo3 TRIPLE MODULAR REDUNDANCY (TMR) ON ALL WHEEL LASERS, LOAD CELLS & EPS BUSES
 ====================================================================================================
  ARCHITECTURAL SPECIFICATION:
  1. CONTACTLESS 3D LASER MEASUREMENT:
     - 4 Wheel Stations (FL, FR, RL, RR) equipped with 3 optical laser triangulation sensors each (12 total).
     - Triple Modular Redundancy (2oo3) voting with pairwise discrepancy timers and bumpless degradation.
     - Measurement of spatial rim plane, individual toe angle, camber angle, and wheel runout vector.
  2. 4-WHEEL FLOATING AIR-BEARING TURNPLATES:
     - 4 high-precision floating turnplates with pneumatic locking tapers and low-friction porous air bearings.
     - Tri-axial vertical load cells (3 per wheel plate, 12 total) to verify corner weight balance and settling.
  3. FIRST-PRINCIPLES CHASSIS KINEMATICS:
     - Multi-link suspension elastokinematics: dynamic ride-height laser scan (Delta-Z) compensation for camber/toe.
     - Contactless dynamic roller runout compensation via 1st-harmonic Fourier decomposition.
     - Rear axle thrust angle calculation and front axle thrust-line reference transformation.
     - Ackerman steering geometry verification over continuous steering angle sweep.
  4. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC):
     - 4x4 State-Space model: Front left toe, Front right toe, EPS steering rack offset, Turnbuckle reaction torque.
     - Receding horizon N=5 with quadratic cost matrices Q, R, and terminal Riccati/Lyapunov matrix P.
     - Forward state trajectory unrolling, backward adjoint costate recursion (lambda_k), projected gradient descent.
     - Actuator slew rate limiting (<0.02 deg/cycle) and torque saturation protection (<120.0 Nm).
  5. DUAL UNDER-CHASSIS ROBOTIC TIE ROD NUTRUNNERS:
     - Dual 6-DOF articulated robots with high-precision servo nutrunners engaging left/right tie rod sleeves.
     - Closed-loop torque-angle tightening strategy with yield point monitoring and stripped thread detection.
  6. ELECTRONIC POWER STEERING (EPS) ZERO CALIBRATION:
     - Redundant CAN bus CAN-A, CAN-B, CAN-C telemetry acquisition of steering angle, rack force, and torque.
     - Diagnostic service routine (UDS 0x31 RoutineControl) over CAN/DoIP to flash non-volatile rack center datum.
  7. 14-STAGE DETERMINISTIC PackML PRODUCTION FINITE STATE MACHINE:
     - Strict deterministic state transitions from Vehicle Roll-On Centering to Vehicle Drive-Off Release.
  8. ISA-18.2 MULTI-TIERED ALARM MANAGEMENT & 32-BIT BIT-PACKED STATUS WORDS:
     - Multi-tier HH, H, L, LL trips with deadband hysteresis, priority escalation, and packed status words.
 ====================================================================================================
*)

VAR_INPUT
    (* Master System Commands & Plant Safety Interlocks *)
    bExecute                            : BOOL;     (* [bool] Rising edge command initiates automated wheel alignment sequence *)
    bAbort                              : BOOL;     (* [bool] Immediate asynchronous abort command returning rig to safe park *)
    bEmergencyStopOk                    : BOOL;     (* [bool] Hardwired dual-channel safety relay feedback - True = Safety circuit healthy *)
    bResetFault                         : BOOL;     (* [bool] Operator fault acknowledge and alarm latch reset pushbutton *)
    bAutoModeSelected                   : BOOL;     (* [bool] Rig operating mode selector switch - True = Automatic PackML production mode *)
    bVehiclePresentInBay                : BOOL;     (* [bool] Photoelectric vehicle presence detection optical sensors at alignment bay entry *)
    bVehiclePositionedOnRollers         : BOOL;     (* [bool] Pneumatic wheel centering guide rollers confirmed vehicle seated on turnplates *)

    (* Front Left (FL) Wheel Contactless 3D Triangulation Laser Sensors (2oo3 TMR Architecture) *)
    rFL_Laser_A_Camber_deg              : REAL;     (* [deg] Front Left Wheel Contactless 3D Laser Triangulation Camber Angle - Channel A *)
    rFL_Laser_A_Toe_deg                 : REAL;     (* [deg] Front Left Wheel Contactless 3D Laser Triangulation Individual Toe - Channel A *)
    bFL_Laser_A_Valid                   : BOOL;     (* [bool] Front Left Laser Optical Confidence / Reflection Valid - Channel A *)
    rFL_Laser_B_Camber_deg              : REAL;     (* [deg] Front Left Wheel Contactless 3D Laser Triangulation Camber Angle - Channel B *)
    rFL_Laser_B_Toe_deg                 : REAL;     (* [deg] Front Left Wheel Contactless 3D Laser Triangulation Individual Toe - Channel B *)
    bFL_Laser_B_Valid                   : BOOL;     (* [bool] Front Left Laser Optical Confidence / Reflection Valid - Channel B *)
    rFL_Laser_C_Camber_deg              : REAL;     (* [deg] Front Left Wheel Contactless 3D Laser Triangulation Camber Angle - Channel C *)
    rFL_Laser_C_Toe_deg                 : REAL;     (* [deg] Front Left Wheel Contactless 3D Laser Triangulation Individual Toe - Channel C *)
    bFL_Laser_C_Valid                   : BOOL;     (* [bool] Front Left Laser Optical Confidence / Reflection Valid - Channel C *)

    (* Front Right (FR) Wheel Contactless 3D Triangulation Laser Sensors (2oo3 TMR Architecture) *)
    rFR_Laser_A_Camber_deg              : REAL;     (* [deg] Front Right Wheel Contactless 3D Laser Triangulation Camber Angle - Channel A *)
    rFR_Laser_A_Toe_deg                 : REAL;     (* [deg] Front Right Wheel Contactless 3D Laser Triangulation Individual Toe - Channel A *)
    bFR_Laser_A_Valid                   : BOOL;     (* [bool] Front Right Laser Optical Confidence / Reflection Valid - Channel A *)
    rFR_Laser_B_Camber_deg              : REAL;     (* [deg] Front Right Wheel Contactless 3D Laser Triangulation Camber Angle - Channel B *)
    rFR_Laser_B_Toe_deg                 : REAL;     (* [deg] Front Right Wheel Contactless 3D Laser Triangulation Individual Toe - Channel B *)
    bFR_Laser_B_Valid                   : BOOL;     (* [bool] Front Right Laser Optical Confidence / Reflection Valid - Channel B *)
    rFR_Laser_C_Camber_deg              : REAL;     (* [deg] Front Right Wheel Contactless 3D Laser Triangulation Camber Angle - Channel C *)
    rFR_Laser_C_Toe_deg                 : REAL;     (* [deg] Front Right Wheel Contactless 3D Laser Triangulation Individual Toe - Channel C *)
    bFR_Laser_C_Valid                   : BOOL;     (* [bool] Front Right Laser Optical Confidence / Reflection Valid - Channel C *)

    (* Rear Left (RL) Wheel Contactless 3D Triangulation Laser Sensors (2oo3 TMR Architecture) *)
    rRL_Laser_A_Camber_deg              : REAL;     (* [deg] Rear Left Wheel Contactless 3D Laser Triangulation Camber Angle - Channel A *)
    rRL_Laser_A_Toe_deg                 : REAL;     (* [deg] Rear Left Wheel Contactless 3D Laser Triangulation Individual Toe - Channel A *)
    bRL_Laser_A_Valid                   : BOOL;     (* [bool] Rear Left Laser Optical Confidence / Reflection Valid - Channel A *)
    rRL_Laser_B_Camber_deg              : REAL;     (* [deg] Rear Left Wheel Contactless 3D Laser Triangulation Camber Angle - Channel B *)
    rRL_Laser_B_Toe_deg                 : REAL;     (* [deg] Rear Left Wheel Contactless 3D Laser Triangulation Individual Toe - Channel B *)
    bRL_Laser_B_Valid                   : BOOL;     (* [bool] Rear Left Laser Optical Confidence / Reflection Valid - Channel B *)
    rRL_Laser_C_Camber_deg              : REAL;     (* [deg] Rear Left Wheel Contactless 3D Laser Triangulation Camber Angle - Channel C *)
    rRL_Laser_C_Toe_deg                 : REAL;     (* [deg] Rear Left Wheel Contactless 3D Laser Triangulation Individual Toe - Channel C *)
    bRL_Laser_C_Valid                   : BOOL;     (* [bool] Rear Left Laser Optical Confidence / Reflection Valid - Channel C *)

    (* Rear Right (RR) Wheel Contactless 3D Triangulation Laser Sensors (2oo3 TMR Architecture) *)
    rRR_Laser_A_Camber_deg              : REAL;     (* [deg] Rear Right Wheel Contactless 3D Laser Triangulation Camber Angle - Channel A *)
    rRR_Laser_A_Toe_deg                 : REAL;     (* [deg] Rear Right Wheel Contactless 3D Laser Triangulation Individual Toe - Channel A *)
    bRR_Laser_A_Valid                   : BOOL;     (* [bool] Rear Right Laser Optical Confidence / Reflection Valid - Channel A *)
    rRR_Laser_B_Camber_deg              : REAL;     (* [deg] Rear Right Wheel Contactless 3D Laser Triangulation Camber Angle - Channel B *)
    rRR_Laser_B_Toe_deg                 : REAL;     (* [deg] Rear Right Wheel Contactless 3D Laser Triangulation Individual Toe - Channel B *)
    bRR_Laser_B_Valid                   : BOOL;     (* [bool] Rear Right Laser Optical Confidence / Reflection Valid - Channel B *)
    rRR_Laser_C_Camber_deg              : REAL;     (* [deg] Rear Right Wheel Contactless 3D Laser Triangulation Camber Angle - Channel C *)
    rRR_Laser_C_Toe_deg                 : REAL;     (* [deg] Rear Right Wheel Contactless 3D Laser Triangulation Individual Toe - Channel C *)
    bRR_Laser_C_Valid                   : BOOL;     (* [bool] Rear Right Laser Optical Confidence / Reflection Valid - Channel C *)

    (* 4-Wheel Floating Turnplate Vertical Load Cells (2oo3 TMR Architecture per Station) *)
    rFL_Turnplate_LoadCell_A_kN         : REAL;     (* [kN] Front Left Turnplate Vertical Piezoelectric Load Cell - Channel A *)
    rFL_Turnplate_LoadCell_B_kN         : REAL;     (* [kN] Front Left Turnplate Vertical Piezoelectric Load Cell - Channel B *)
    rFL_Turnplate_LoadCell_C_kN         : REAL;     (* [kN] Front Left Turnplate Vertical Piezoelectric Load Cell - Channel C *)
    rFR_Turnplate_LoadCell_A_kN         : REAL;     (* [kN] Front Right Turnplate Vertical Piezoelectric Load Cell - Channel A *)
    rFR_Turnplate_LoadCell_B_kN         : REAL;     (* [kN] Front Right Turnplate Vertical Piezoelectric Load Cell - Channel B *)
    rFR_Turnplate_LoadCell_C_kN         : REAL;     (* [kN] Front Right Turnplate Vertical Piezoelectric Load Cell - Channel C *)
    rRL_Turnplate_LoadCell_A_kN         : REAL;     (* [kN] Rear Left Turnplate Vertical Piezoelectric Load Cell - Channel A *)
    rRL_Turnplate_LoadCell_B_kN         : REAL;     (* [kN] Rear Left Turnplate Vertical Piezoelectric Load Cell - Channel B *)
    rRL_Turnplate_LoadCell_C_kN         : REAL;     (* [kN] Rear Left Turnplate Vertical Piezoelectric Load Cell - Channel C *)
    rRR_Turnplate_LoadCell_A_kN         : REAL;     (* [kN] Rear Right Turnplate Vertical Piezoelectric Load Cell - Channel A *)
    rRR_Turnplate_LoadCell_B_kN         : REAL;     (* [kN] Rear Right Turnplate Vertical Piezoelectric Load Cell - Channel B *)
    rRR_Turnplate_LoadCell_C_kN         : REAL;     (* [kN] Rear Right Turnplate Vertical Piezoelectric Load Cell - Channel C *)

    (* 4-Corner Chassis Suspension Ride Height Optical Displacement Lasers *)
    rRideHeight_FL_mm                   : REAL;     (* [mm] Front Left Suspension Ride Height Datum to Fender Lip Distance *)
    rRideHeight_FR_mm                   : REAL;     (* [mm] Front Right Suspension Ride Height Datum to Fender Lip Distance *)
    rRideHeight_RL_mm                   : REAL;     (* [mm] Rear Left Suspension Ride Height Datum to Fender Lip Distance *)
    rRideHeight_RR_mm                   : REAL;     (* [mm] Rear Right Suspension Ride Height Datum to Fender Lip Distance *)

    (* Electronic Power Steering (EPS) ECU Redundant CAN Bus Channels *)
    rEPS_CAN_A_SteeringAngle_deg        : REAL;     (* [deg] EPS Steering Wheel Angle Sensor Feedback over CAN-A Channel *)
    rEPS_CAN_B_SteeringAngle_deg        : REAL;     (* [deg] EPS Steering Wheel Angle Sensor Feedback over CAN-B Channel *)
    rEPS_CAN_C_SteeringAngle_deg        : REAL;     (* [deg] EPS Steering Wheel Angle Sensor Feedback over CAN-C Channel *)
    rEPS_CAN_A_RackPosition_mm          : REAL;     (* [mm] EPS Steering Rack Linear Displacement Sensor over CAN-A Channel *)
    rEPS_CAN_B_RackPosition_mm          : REAL;     (* [mm] EPS Steering Rack Linear Displacement Sensor over CAN-B Channel *)
    rEPS_CAN_C_RackPosition_mm          : REAL;     (* [mm] EPS Steering Rack Linear Displacement Sensor over CAN-C Channel *)
    rEPS_CAN_A_Torque_Nm                : REAL;     (* [N*m] EPS Torsion Bar Steering Moment Feedback over CAN-A Channel *)
    rEPS_CAN_B_Torque_Nm                : REAL;     (* [N*m] EPS Torsion Bar Steering Moment Feedback over CAN-B Channel *)
    rEPS_CAN_C_Torque_Nm                : REAL;     (* [N*m] EPS Torsion Bar Steering Moment Feedback over CAN-C Channel *)
    bEPS_CAN_A_CommunicationOk          : BOOL;     (* [bool] EPS CAN-A Bus Diagnostic Frame Valid and Checksum Verified *)
    bEPS_CAN_B_CommunicationOk          : BOOL;     (* [bool] EPS CAN-B Bus Diagnostic Frame Valid and Checksum Verified *)
    bEPS_CAN_C_CommunicationOk          : BOOL;     (* [bool] EPS CAN-C Bus Diagnostic Frame Valid and Checksum Verified *)

    (* Dual Under-Chassis Robotic Tie Rod Nutrunners Actuator Telemetry *)
    rRobot_Left_ActualTorque_Nm         : REAL;     (* [N*m] Left Tie Rod Servo Nutrunner Measured Reaction Torque *)
    rRobot_Left_ActualAngle_deg         : REAL;     (* [deg] Left Tie Rod Servo Nutrunner Measured Spindle Angle *)
    bRobot_Left_SocketEngaged           : BOOL;     (* [bool] Left Nutrunner Socket Axial Engagement Proximity Sensor *)
    bRobot_Left_ServoFault              : BOOL;     (* [bool] Left Robotic Nutrunner Servo Drive Fault / Overcurrent Alarm *)
    rRobot_Right_ActualTorque_Nm        : REAL;     (* [N*m] Right Tie Rod Servo Nutrunner Measured Reaction Torque *)
    rRobot_Right_ActualAngle_deg        : REAL;     (* [deg] Right Tie Rod Servo Nutrunner Measured Spindle Angle *)
    bRobot_Right_SocketEngaged          : BOOL;     (* [bool] Right Nutrunner Socket Axial Engagement Proximity Sensor *)
    bRobot_Right_ServoFault             : BOOL;     (* [bool] Right Robotic Nutrunner Servo Drive Fault / Overcurrent Alarm *)

    (* Alignment Rig Pneumatic and Hydraulic Supply Manifold Feedback *)
    rMainPneumaticSupply_bar            : REAL;     (* [bar] Rig Main Pneumatic Distribution Header Pressure *)
    rTurnplateAirCushion_bar            : REAL;     (* [bar] Floating Turnplate Air Bearing Levitation Manifold Pressure *)
    rJounceHydraulicPressure_bar        : REAL;     (* [bar] Suspension Settling Jounce Pull-Down Hydraulic Cylinder Header *)

    (* Vehicle Alignment Engineering Target Recipe Parameters *)
    rTargetToe_FL_deg                   : REAL;     (* [deg] Target Individual Front Left Toe Angle Specification *)
    rTargetToe_FR_deg                   : REAL;     (* [deg] Target Individual Front Right Toe Angle Specification *)
    rTargetCamber_FL_deg                : REAL;     (* [deg] Target Individual Front Left Camber Angle Specification *)
    rTargetCamber_FR_deg                : REAL;     (* [deg] Target Individual Front Right Camber Angle Specification *)
    rTargetToe_RL_deg                   : REAL;     (* [deg] Target Individual Rear Left Toe Angle Specification *)
    rTargetToe_RR_deg                   : REAL;     (* [deg] Target Individual Rear Right Toe Angle Specification *)
    rTargetCamber_RL_deg                : REAL;     (* [deg] Target Individual Rear Left Camber Angle Specification *)
    rTargetCamber_RR_deg                : REAL;     (* [deg] Target Individual Rear Right Camber Angle Specification *)
    rMaxThrustAngleDev_deg              : REAL;     (* [deg] Maximum Allowable Chassis Thrust Angle Deviation Limit *)
    rVehicleWheelbase_mm                : REAL;     (* [mm] Vehicle Chassis Longitudinal Wheelbase Dimension L *)
    rVehicleTrackWidth_mm               : REAL;     (* [mm] Vehicle Chassis Transverse Axle Track Width Dimension w *)
    rNominalRimDiameter_inch            : REAL;     (* [inch] Wheel Rim Nominal Diameter for Angular-Linear Runout Scaling *)
    rTargetRideHeightNominal_mm         : REAL;     (* [mm] Baseline Nominal Suspension Ride Height Datum *)
END_VAR

VAR_OUTPUT
    (* Rig Operational State & PackML Status Indicators *)
    bRigBusy                            : BOOL;     (* [bool] Calibration rig is actively executing automated alignment sequence *)
    bRigDone                            : BOOL;     (* [bool] Automated wheel alignment and EPS zeroing completed successfully *)
    bRigFault                           : BOOL;     (* [bool] Rig tripped on fatal safety, mechanical, or kinematic tolerance error *)
    bAlignmentPassed                    : BOOL;     (* [bool] Final measured chassis geometry conforms to OEM factory tolerances *)
    bEpsZeroCalibrated                  : BOOL;     (* [bool] EPS ECU Steering Angle Sensor non-volatile zero datum successfully flashed *)
    iCurrentFsmState                    : INT;      (* [state] PackML Production Finite State Machine Active Stage ID (0-140, 999) *)
    sCurrentStateName                   : STRING[40];(* [text] Human-readable active stage designation *)

    (* Dual Under-Chassis Robotic Nutrunners Actuator Commands *)
    bRobot_Left_EnableCmd               : BOOL;     (* [bool] Enable Left Tie Rod Servo Nutrunner Drive Contactor *)
    rRobot_Left_TargetTorque_Nm         : REAL;     (* [N*m] Commanded Dynamic Torque Limit to Left Servo Nutrunner *)
    rRobot_Left_TargetAngle_deg         : REAL;     (* [deg] Commanded Incremental Angular Adjustment to Left Nutrunner *)
    bRobot_Left_AdvanceEngageCmd        : BOOL;     (* [bool] Left 6-DOF Robot Arm Advance and Socket Plunge Command *)
    bRobot_Right_EnableCmd              : BOOL;     (* [bool] Enable Right Tie Rod Servo Nutrunner Drive Contactor *)
    rRobot_Right_TargetTorque_Nm        : REAL;     (* [N*m] Commanded Dynamic Torque Limit to Right Servo Nutrunner *)
    rRobot_Right_TargetAngle_deg        : REAL;     (* [deg] Commanded Incremental Angular Adjustment to Right Nutrunner *)
    bRobot_Right_AdvanceEngageCmd       : BOOL;     (* [bool] Right 6-DOF Robot Arm Advance and Socket Plunge Command *)

    (* Rig Pneumatics, Hydraulics & Mechanical Tooling Commands *)
    bTurnplateLockPinsRetractCmd        : BOOL;     (* [bool] Pneumatic taper lock cylinder retract command - releases turnplates *)
    bTurnplateAirCushionSupplyCmd       : BOOL;     (* [bool] Turnplate porous air bearing levitation supply solenoid valve *)
    bJounceCylindersExtendCmd           : BOOL;     (* [bool] Suspension settling pull-down cylinders extend command *)
    bRunoutRollersDriveCmd              : BOOL;     (* [bool] Electric runout roller motor variable frequency drive start command *)
    rRunoutRollersSpeed_rpm             : REAL;     (* [rpm] Electric runout roller motor setpoint rotational speed *)
    bSteeringWheelClampRobotCmd         : BOOL;     (* [bool] Cabin robot steering wheel centering clamp and optical lock command *)
    bTrafficLightGreen                  : BOOL;     (* [bool] Exit traffic signal green light - vehicle cleared to drive off bay *)

    (* Final Certified Chassis Geometry Quality Measurement Metrics *)
    rFinalToe_FL_deg                    : REAL;     (* [deg] Certified Final Front Left Individual Toe Angle *)
    rFinalToe_FR_deg                    : REAL;     (* [deg] Certified Final Front Right Individual Toe Angle *)
    rFinalCamber_FL_deg                 : REAL;     (* [deg] Certified Final Front Left Camber Angle *)
    rFinalCamber_FR_deg                 : REAL;     (* [deg] Certified Final Front Right Camber Angle *)
    rFinalToe_RL_deg                    : REAL;     (* [deg] Certified Final Rear Left Individual Toe Angle *)
    rFinalToe_RR_deg                    : REAL;     (* [deg] Certified Final Rear Right Individual Toe Angle *)
    rFinalCamber_RL_deg                 : REAL;     (* [deg] Certified Final Rear Left Camber Angle *)
    rFinalCamber_RR_deg                 : REAL;     (* [deg] Certified Final Rear Right Camber Angle *)
    rFinalCastor_FL_deg                 : REAL;     (* [deg] Certified Final Front Left Castor Angle from 20-deg Sweep *)
    rFinalCastor_FR_deg                 : REAL;     (* [deg] Certified Final Front Right Castor Angle from 20-deg Sweep *)
    rFinalKPI_FL_deg                    : REAL;     (* [deg] Certified Final Front Left Kingpin Inclination (KPI / SAI) *)
    rFinalKPI_FR_deg                    : REAL;     (* [deg] Certified Final Front Right Kingpin Inclination (KPI / SAI) *)
    rFinalThrustAngle_deg               : REAL;     (* [deg] Certified Final Rear Axle Geometric Thrust Angle *)
    rFinalTotalFrontToe_deg             : REAL;     (* [deg] Certified Final Total Front Axle Toe Angle *)
    rFinalTotalRearToe_deg              : REAL;     (* [deg] Certified Final Total Rear Axle Toe Angle *)
    rFinalAckermanError_deg             : REAL;     (* [deg] Computed Ackerman Steering Geometry Angular Error *)
    rFinalEpsRackCenterDev_mm           : REAL;     (* [mm] Certified Final EPS Steering Rack Linear Centering Offset *)

    (* Supervisory Diagnostic, MPC Cost & ISA-18.2 Bit-Packed Status Words *)
    dwSystemStatus1                     : DWORD;    (* [dword] Bit-packed rig operational state word 1 *)
    dwSystemStatus2                     : DWORD;    (* [dword] Bit-packed rig operational state word 2 *)
    dwAlarmWord1                        : DWORD;    (* [dword] Bit-packed ISA-18.2 rig safety & hardware trip alarm word 1 *)
    dwAlarmWord2                        : DWORD;    (* [dword] Bit-packed ISA-18.2 kinematic & alignment quality alarm word 2 *)
    rMpcObjectiveCost_J                 : REAL;     (* [cost] Final converged MPC quadratic objective cost *)
    iMpcIterationsCount                 : INT;      (* [iter] Number of projected gradient descent iterations executed *)
END_VAR

VAR
    (* Discrete State-Space Model Matrices (4x4 Plant Dynamics) *)
    (* State Vector x = [ToeDev_FL (deg), ToeDev_FR (deg), RackOffset_EPS (mm), TurnbuckleTorque_avg (Nm)]^T *)
    (* Control Vector u = [DeltaAngle_Nutrunner_L (deg), DeltaAngle_Nutrunner_R (deg)]^T *)
    rMatrix_A                           : ARRAY[1..4, 1..4] OF REAL; (* Discrete State Transition Matrix A (4x4) *)
    rMatrix_B                           : ARRAY[1..4, 1..2] OF REAL; (* Discrete Control Input Matrix B (4x2) *)
    rMatrix_C                           : ARRAY[1..4, 1..4] OF REAL; (* Discrete Output Observation Matrix C (4x4) *)
    rMatrix_D                           : ARRAY[1..4, 1..2] OF REAL; (* Discrete Direct Feedthrough Matrix D (4x2) *)

    (* Model Predictive Control (MPC) Weighting Matrices *)
    rMatrix_Q                           : ARRAY[1..4, 1..4] OF REAL; (* State Tracking Error Penalty Matrix Q (4x4) *)
    rMatrix_R                           : ARRAY[1..2, 1..2] OF REAL; (* Actuator Adjustment Penalty Matrix R (2x2) *)
    rMatrix_P                           : ARRAY[1..4, 1..4] OF REAL; (* Terminal Cost Riccati/Lyapunov Penalty Matrix P (4x4) *)

    (* Unrolled MPC Prediction Horizon State Trajectory (N=5) *)
    rX_State_0                          : ARRAY[1..4] OF REAL; (* Initial Current State Vector x[0] *)
    rX_Pred_1                           : ARRAY[1..4] OF REAL; (* Predicted State Vector x[1] *)
    rX_Pred_2                           : ARRAY[1..4] OF REAL; (* Predicted State Vector x[2] *)
    rX_Pred_3                           : ARRAY[1..4] OF REAL; (* Predicted State Vector x[3] *)
    rX_Pred_4                           : ARRAY[1..4] OF REAL; (* Predicted State Vector x[4] *)
    rX_Pred_5                           : ARRAY[1..4] OF REAL; (* Predicted Terminal State Vector x[5] *)

    (* Unrolled MPC Control Sequence Vectors (N=5 Stages) *)
    rU_Opt_0                            : ARRAY[1..2] OF REAL; (* Control Vector u[0] (Applied to Actuators) *)
    rU_Opt_1                            : ARRAY[1..2] OF REAL; (* Control Vector u[1] *)
    rU_Opt_2                            : ARRAY[1..2] OF REAL; (* Control Vector u[2] *)
    rU_Opt_3                            : ARRAY[1..2] OF REAL; (* Control Vector u[3] *)
    rU_Opt_4                            : ARRAY[1..2] OF REAL; (* Control Vector u[4] *)

    (* Unrolled Backward Adjoint Costate Vectors (lambda_k) *)
    rLambda_5                           : ARRAY[1..4] OF REAL; (* Terminal Costate Vector lambda[5] = P * (x[5] - x_ref) *)
    rLambda_4                           : ARRAY[1..4] OF REAL; (* Costate Vector lambda[4] = Q*(x[4]-x_ref) + A^T * lambda[5] *)
    rLambda_3                           : ARRAY[1..4] OF REAL; (* Costate Vector lambda[3] = Q*(x[3]-x_ref) + A^T * lambda[4] *)
    rLambda_2                           : ARRAY[1..4] OF REAL; (* Costate Vector lambda[2] = Q*(x[2]-x_ref) + A^T * lambda[3] *)
    rLambda_1                           : ARRAY[1..4] OF REAL; (* Costate Vector lambda[1] = Q*(x[1]-x_ref) + A^T * lambda[2] *)
    rLambda_0                           : ARRAY[1..4] OF REAL; (* Initial Costate Vector lambda[0] *)

    (* Projected Gradient Descent Vector Components *)
    rGrad_U_0                           : ARRAY[1..2] OF REAL; (* Gradient Vector grad_J(u[0]) = R*u[0] + B^T * lambda[1] *)
    rGrad_U_1                           : ARRAY[1..2] OF REAL; (* Gradient Vector grad_J(u[1]) = R*u[1] + B^T * lambda[2] *)
    rGrad_U_2                           : ARRAY[1..2] OF REAL; (* Gradient Vector grad_J(u[2]) = R*u[2] + B^T * lambda[3] *)
    rGrad_U_3                           : ARRAY[1..2] OF REAL; (* Gradient Vector grad_J(u[3]) = R*u[3] + B^T * lambda[4] *)
    rGrad_U_4                           : ARRAY[1..2] OF REAL; (* Gradient Vector grad_J(u[4]) = R*u[4] + B^T * lambda[5] *)

    (* MPC Solver Parameters & Slew Rate Limits *)
    rPgdStepSize_alpha                  : REAL;     (* PGD Gradient Descent Step Size Parameter *)
    rMaxNutrunnerSlew_deg               : REAL;     (* Maximum Nutrunner Angular Slew Rate per Cycle [deg] *)
    rMaxNutrunnerAngle_deg              : REAL;     (* Nutrunner Adjustment Angular Saturation Limit [deg] *)
    rMaxNutrunnerTorque_Nm              : REAL;     (* Nutrunner Tightening Torque Safety Cutoff Limit [Nm] *)
    rTargetX_Ref                        : ARRAY[1..4] OF REAL; (* Reference State Vector [0, 0, 0, 0] *)

    (* 2oo3 TMR Voted Sensor States and Discrepancy Debounce Timers *)
    rFL_VotedCamber_deg                 : REAL;     (* Front Left TMR Voted Camber Angle *)
    rFL_VotedToe_deg                    : REAL;     (* Front Left TMR Voted Individual Toe Angle *)
    rFR_VotedCamber_deg                 : REAL;     (* Front Right TMR Voted Camber Angle *)
    rFR_VotedToe_deg                    : REAL;     (* Front Right TMR Voted Individual Toe Angle *)
    rRL_VotedCamber_deg                 : REAL;     (* Rear Left TMR Voted Camber Angle *)
    rRL_VotedToe_deg                    : REAL;     (* Rear Left TMR Voted Individual Toe Angle *)
    rRR_VotedCamber_deg                 : REAL;     (* Rear Right TMR Voted Camber Angle *)
    rRR_VotedToe_deg                    : REAL;     (* Rear Right TMR Voted Individual Toe Angle *)

    rFL_VotedLoad_kN                    : REAL;     (* Front Left TMR Voted Vertical Wheel Load *)
    rFR_VotedLoad_kN                    : REAL;     (* Front Right TMR Voted Vertical Wheel Load *)
    rRL_VotedLoad_kN                    : REAL;     (* Rear Left TMR Voted Vertical Wheel Load *)
    rRR_VotedLoad_kN                    : REAL;     (* Rear Right TMR Voted Vertical Wheel Load *)

    rEPS_VotedSteeringAngle_deg         : REAL;     (* EPS TMR Voted Steering Wheel Angle *)
    rEPS_VotedRackPosition_mm           : REAL;     (* EPS TMR Voted Steering Rack Linear Position *)
    rEPS_VotedTorque_Nm                 : REAL;     (* EPS TMR Voted Column Reaction Torque *)

    (* TMR Discrepancy Elapsed Timers [ms] *)
    rTimer_FL_Laser_Discrepancy_ms      : REAL;
    rTimer_FR_Laser_Discrepancy_ms      : REAL;
    rTimer_RL_Laser_Discrepancy_ms      : REAL;
    rTimer_RR_Laser_Discrepancy_ms      : REAL;
    rTimer_LoadCell_Discrepancy_ms      : REAL;
    rTimer_EPS_Discrepancy_ms           : REAL;

    (* TMR Health & Degradation Status Words (3=Triplex, 2=Duplex, 1=Simplex, 0=Faulted) *)
    iFL_Laser_HealthMode                : INT;
    iFR_Laser_HealthMode                : INT;
    iRL_Laser_HealthMode                : INT;
    iRR_Laser_HealthMode                : INT;
    iLoadCell_HealthMode                : INT;
    iEPS_HealthMode                     : INT;

    (* Suspension Elastokinematics & Ride Height Dynamics *)
    rDeltaZ_FL_mm                       : REAL;     (* Front Left Vertical Ride Height Deviation from Nominal *)
    rDeltaZ_FR_mm                       : REAL;     (* Front Right Vertical Ride Height Deviation from Nominal *)
    rDeltaZ_RL_mm                       : REAL;     (* Rear Left Vertical Ride Height Deviation from Nominal *)
    rDeltaZ_RR_mm                       : REAL;     (* Rear Right Vertical Ride Height Deviation from Nominal *)
    rElasto_CamberGrad_1                : REAL;     (* Linear Camber/Ride-Height Compliance Coefficient dCamber/dz [deg/mm] *)
    rElasto_CamberGrad_2                : REAL;     (* Quadratic Camber Compliance Coefficient d2Camber/dz2 [deg/mm2] *)
    rElasto_ToeGrad_1                   : REAL;     (* Linear Toe/Ride-Height Compliance Coefficient dToe/dz [deg/mm] *)
    rElasto_ToeGrad_2                   : REAL;     (* Quadratic Toe Compliance Coefficient d2Toe/dz2 [deg/mm2] *)

    (* Dynamic Roller Runout 1st-Harmonic Fourier Decomposition Variables *)
    rRunoutAngle_FL_rad                 : REAL;     (* Front Left Instantaneous Wheel Rotation Angle [rad] *)
    rRunoutAngle_FR_rad                 : REAL;     (* Front Right Instantaneous Wheel Rotation Angle [rad] *)
    rRunoutAngle_RL_rad                 : REAL;     (* Rear Left Instantaneous Wheel Rotation Angle [rad] *)
    rRunoutAngle_RR_rad                 : REAL;     (* Rear Right Instantaneous Wheel Rotation Angle [rad] *)
    rFourier_A1_FL                      : REAL;     (* Front Left Fourier Cosine Amplitude A1 *)
    rFourier_B1_FL                      : REAL;     (* Front Left Fourier Sine Amplitude B1 *)
    rFourier_A1_FR                      : REAL;     (* Front Right Fourier Cosine Amplitude A1 *)
    rFourier_B1_FR                      : REAL;     (* Front Right Fourier Sine Amplitude B1 *)
    rFourier_A1_RL                      : REAL;     (* Rear Left Fourier Cosine Amplitude A1 *)
    rFourier_B1_RL                      : REAL;     (* Rear Left Fourier Sine Amplitude B1 *)
    rFourier_A1_RR                      : REAL;     (* Rear Right Fourier Cosine Amplitude A1 *)
    rFourier_B1_RR                      : REAL;     (* Rear Right Fourier Sine Amplitude B1 *)
    rCompensatedCamber_FL_deg           : REAL;     (* Front Left Runout-Compensated Camber Angle *)
    rCompensatedToe_FL_deg              : REAL;     (* Front Left Runout-Compensated Individual Toe Angle *)
    rCompensatedCamber_FR_deg           : REAL;     (* Front Right Runout-Compensated Camber Angle *)
    rCompensatedToe_FR_deg              : REAL;     (* Front Right Runout-Compensated Individual Toe Angle *)
    rCompensatedCamber_RL_deg           : REAL;     (* Rear Left Runout-Compensated Camber Angle *)
    rCompensatedToe_RL_deg              : REAL;     (* Rear Left Runout-Compensated Individual Toe Angle *)
    rCompensatedCamber_RR_deg           : REAL;     (* Rear Right Runout-Compensated Camber Angle *)
    rCompensatedToe_RR_deg              : REAL;     (* Rear Right Runout-Compensated Individual Toe Angle *)

    (* Chassis Thrust Line Kinematics *)
    rCalculatedThrustAngle_deg          : REAL;     (* Calculated Rear Axle Thrust Angle (Toe_RL - Toe_RR)/2.0 *)
    rThrustRef_Toe_FL_deg               : REAL;     (* Front Left Toe Angle Referenced to Rear Axle Thrust Line *)
    rThrustRef_Toe_FR_deg               : REAL;     (* Front Right Toe Angle Referenced to Rear Axle Thrust Line *)

    (* Castor & Kingpin Inclination (KPI) Dynamic Sweep Sampling Variables *)
    rCastorCamber_Neg20_FL              : REAL;     (* Front Left Camber Sampled at -20.0 deg Steer Swing *)
    rCastorCamber_Pos20_FL              : REAL;     (* Front Left Camber Sampled at +20.0 deg Steer Swing *)
    rCastorCamber_Zero_FL               : REAL;     (* Front Left Camber Sampled at 0.0 deg Center Steer *)
    rCastorCamber_Neg20_FR              : REAL;     (* Front Right Camber Sampled at -20.0 deg Steer Swing *)
    rCastorCamber_Pos20_FR              : REAL;     (* Front Right Camber Sampled at +20.0 deg Steer Swing *)
    rCastorCamber_Zero_FR               : REAL;     (* Front Right Camber Sampled at 0.0 deg Center Steer *)

    (* PackML Production Finite State Machine Sequencer *)
    iFsmState                           : INT;      (* Active PackML State ID *)
    iFsmPrevState                       : INT;      (* Previous PackML State ID *)
    rFsmStepTimer_sec                   : REAL;     (* Current Stage Dwell / Execution Timer [sec] *)
    iJounceSettlingCount                : INT;      (* Suspension Jounce Cycle Loop Counter *)
    iRunoutRevCount                     : INT;      (* Dynamic Runout Wheel Revolution Counter *)
    iCastorSweepPhase                   : INT;      (* Castor Sweep Multi-Step Sequencer (0=Center, 1=Neg20, 2=Pos20, 3=Done) *)
    bEpsCalibrationRoutineActive        : BOOL;     (* UDS 0x31 RoutineControl Flash Service Active Flag *)
    bEpsCalibrationConfirmed            : BOOL;     (* UDS Routine Execution Positive Response Verified *)
    rNutrunnerTightenAngleAccum_L       : REAL;     (* Left Nutrunner Accumulated Jam Nut Rotation [deg] *)
    rNutrunnerTightenAngleAccum_R       : REAL;     (* Right Nutrunner Accumulated Jam Nut Rotation [deg] *)
    bNutrunnerSnugReached_L             : BOOL;     (* Left Nutrunner Snug Torque Threshold Reached *)
    bNutrunnerSnugReached_R             : BOOL;     (* Right Nutrunner Snug Torque Threshold Reached *)
    bNutrunnerFinalYield_L              : BOOL;     (* Left Nutrunner Yield Slope Detection Flag *)
    bNutrunnerFinalYield_R              : BOOL;     (* Right Nutrunner Yield Slope Detection Flag *)

    (* ISA-18.2 Alarm Trip Points, Deadbands and Debounce Monitors *)
    rToeTolerance_HH_deg                : REAL;     (* High-High Front Toe Deviation Trip Threshold [deg] *)
    rToeTolerance_H_deg                 : REAL;     (* High Front Toe Deviation Warning Threshold [deg] *)
    rToeTolerance_L_deg                 : REAL;     (* Low Front Toe Deviation Warning Threshold [deg] *)
    rToeTolerance_LL_deg                : REAL;     (* Low-Low Front Toe Deviation Trip Threshold [deg] *)
    rToeDeadband_deg                    : REAL;     (* Toe Alarm Recovery Deadband Hysteresis [deg] *)
    rCamberTolerance_HH_deg             : REAL;     (* High-High Camber Deviation Trip Threshold [deg] *)
    rCamberTolerance_LL_deg             : REAL;     (* Low-Low Camber Deviation Trip Threshold [deg] *)
    rThrustAngle_HH_deg                 : REAL;     (* High-High Chassis Thrust Angle Trip Threshold [deg] *)
    rTurnbuckleTorque_HH_Nm             : REAL;     (* High-High Nutrunner Over-Torque / Jammed Thread Trip [Nm] *)
    rTurnbuckleTorque_LL_Nm             : REAL;     (* Low-Low Nutrunner Stripped Thread / Free Spin Trip [Nm] *)
    rAirCushionPressure_LL_bar          : REAL;     (* Low-Low Turnplate Air Bearing Supply Pressure Trip [bar] *)
    rLoadCellMax_HH_kN                  : REAL;     (* High-High Wheel Weight Overload Trip Limit [kN] *)
    rRideHeightDev_HH_mm                : REAL;     (* High-High Suspension Ride Height Deviation Trip [mm] *)

    (* General Purpose Loop Iterators and Mathematical Temporaries *)
    iLoopIter                           : INT;      (* General FOR-Loop Index *)
    jLoopIter                           : INT;      (* Matrix Column Index *)
    kLoopIter                           : INT;      (* Matrix Multiplicand Inner Index *)
    rTempCalc1                          : REAL;     (* Intermediate Math Temporary 1 *)
    rTempCalc2                          : REAL;     (* Intermediate Math Temporary 2 *)
    rTempCalc3                          : REAL;     (* Intermediate Math Temporary 3 *)
    rTempCalc4                          : REAL;     (* Intermediate Math Temporary 4 *)
    rDelta_AB                           : REAL;     (* Sensor A vs B Discrepancy *)
    rDelta_BC                           : REAL;     (* Sensor B vs C Discrepancy *)
    rDelta_CA                           : REAL;     (* Sensor C vs A Discrepancy *)
END_VAR
"""
