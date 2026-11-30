FUNCTION_BLOCK FB_Plastics_BlownFilm_9Layer_CoExtrusion_IBC
(*
====================================================================================================
 LUMINA CYBER-PHYSICAL INDUSTRIAL AUTOMATION ENGINE — V7 MAX-PERSONA REFERENCE ARCHITECTURE
====================================================================================================
 Function Block : FB_Plastics_BlownFilm_9Layer_CoExtrusion_IBC
 Domain         : Plastics & Polymer Processing — 9-Layer High-Barrier Co-Extrusion Blown Film Line
 Process Assets : 9 Direct-Drive Servo Co-Extruders (A/B/C/D/E/F/G/H/J: PE/Tie/PA/Tie/EVOH/Tie/PA/Tie/PE)
                  9 Gravimetric Loss-in-Weight (LIW) Continuous Dosing Hoppers [kg/h]
                  9-Layer Spiral Mandrel Co-Extrusion Die with Radial Melt Temperature Observer [deg C]
                  Dual-Lip Air Ring with 128 Segmented Thermal Profile Actuators (2-Sigma Control) [um]
                  Internal Bubble Cooling (IBC) Supply/Exhaust Loop with 8 Ultrasonic Sensors [mm], [Pa]
                  Collapsing Frame & 360-deg Reversing Oscillating Haul-Off Unit [m/min], [N]
                  Non-Contact Capacitive Online Film Thickness Scanner [um]
 Standards      : IEC 61131-3 (ST), ISA-TR88.00.02 (PackML 17-State), ANSI/ISA-18.2 (Alarms),
                  IEC 61508 / ISO 13849-1 Category 4 PL e (SIS/SIF), 2oo3 TMR Voting
 Control Loop   : 8x8 Discrete Cyber-Physical State-Space Observer + Unrolled N=8 PGD-MPC
====================================================================================================
*)

VAR_INPUT
    (* --- 1. System Clock, Mode & PackML Operator Commands --- *)
    ScanTime_s                  : LREAL := 0.020;       (* Deterministic PLC scan period [s] *)
    SystemTick_ms               : UDINT := 0;           (* Monotonic free-running millisecond counter [ms] *)
    Cmd_Start                   : BOOL  := FALSE;       (* PackML Start command pulse/level [-] *)
    Cmd_Stop                    : BOOL  := FALSE;       (* PackML Controlled Stop command [-] *)
    Cmd_Hold                    : BOOL  := FALSE;       (* PackML Hold command [-] *)
    Cmd_Unhold                  : BOOL  := FALSE;       (* PackML Unhold command [-] *)
    Cmd_Suspend                 : BOOL  := FALSE;       (* PackML Suspend command [-] *)
    Cmd_Unsuspend               : BOOL  := FALSE;       (* PackML Unsuspend command [-] *)
    Cmd_Reset                   : BOOL  := FALSE;       (* PackML Reset command [-] *)
    Cmd_Abort                   : BOOL  := FALSE;       (* PackML Abort command [-] *)
    Cmd_Clear                   : BOOL  := FALSE;       (* PackML Clear faulted state command [-] *)
    Cmd_Complete                : BOOL  := FALSE;       (* PackML Order Complete command [-] *)
    PackML_Mode_Req             : INT   := 1;           (* Requested PackML Unit Mode: 1=Prod, 2=Maint, 3=Manual [-] *)
    Cmd_RollChangeover_Trigger  : BOOL  := FALSE;       (* Turret winder flying splice / roll-complete trigger [-] *)
    Cmd_MPC_Enable              : BOOL  := TRUE;        (* Enable N=8 receding-horizon MPC supervisory trim [-] *)
    Cmd_GaugeProfile_Enable     : BOOL  := TRUE;        (* Enable 128-zone 2-sigma air-ring thermal profile control [-] *)
    Cmd_Oscillation_Enable      : BOOL  := TRUE;        (* Enable 360-deg reversing haul-off oscillation [-] *)
    Cmd_IBC_ClosedLoop_Enable   : BOOL  := TRUE;        (* Enable closed-loop IBC diameter & pressure control [-] *)

    (* --- 2. Recipe & Production Setpoints --- *)
    Recipe_ID                   : DINT  := 9001;        (* Active 9-layer barrier film formulation ID [-] *)
    Target_TotalGauge_um        : LREAL := 120.0;       (* Target total multilayer film thickness [um] *)
    Target_Layflat_mm           : LREAL := 1850.0;      (* Target collapsed tubular layflat width [mm] *)
    Target_DieDiameter_mm       : LREAL := 500.0;       (* 9-layer spiral mandrel die lip diameter [mm] *)
    Target_LineSpeed_mpm        : LREAL := 68.5;        (* Target primary nip haul-off web velocity [m/min] *)
    Target_TotalThroughput_kgh  : LREAL := 920.0;       (* Target combined 9-extruder mass throughput [kg/h] *)
    Target_FrostLine_mm         : LREAL := 780.0;       (* Target bubble frost-line height above die face [mm] *)
    Target_IBC_Pressure_Pa      : LREAL := 380.0;       (* Target internal bubble cooling air overpressure [Pa] *)
    Target_WebTension_N         : LREAL := 420.0;       (* Target haul-off collapsing frame web tension [N] *)
    Target_NipForce_N           : LREAL := 3800.0;      (* Target primary nip roll clamping force [N] *)
    Target_OscAngleMax_deg      : LREAL := 375.0;       (* Reversing haul-off angular sweep amplitude [deg] *)
    Target_OscSpeed_dps         : LREAL := 4.5;         (* Reversing haul-off nominal angular speed [deg/s] *)
    Target_MeltDensity_kgm3     : LREAL := 935.0;       (* Effective composite solid film density [kg/m3] *)
    Target_GaugeSpecTol_um      : LREAL := 4.8;         (* +/- 4% customer thickness specification limit [um] *)

    (* --- 3. 9-Layer Structure Ratios, Polymer Densities & Thermal Setpoints --- *)
    LayerRatio_SP_1             : LREAL := 11.111;      (* Layer 1 Inner Sealant mLLDPE mass share setpoint [%] *)
    LayerRatio_SP_2             : LREAL := 11.111;      (* Layer 2 Sub-Skin LLDPE mass share setpoint [%] *)
    LayerRatio_SP_3             : LREAL := 11.111;      (* Layer 3 Outer Tie-Resin MAH-PE mass share setpoint [%] *)
    LayerRatio_SP_4             : LREAL := 11.111;      (* Layer 4 Structural PA6 Barrier mass share setpoint [%] *)
    LayerRatio_SP_5             : LREAL := 11.111;      (* Layer 5 Core EVOH-32 O2 Barrier mass share setpoint [%] *)
    LayerRatio_SP_6             : LREAL := 11.111;      (* Layer 6 Inner PA6 Barrier mass share setpoint [%] *)
    LayerRatio_SP_7             : LREAL := 11.111;      (* Layer 7 Inner Tie-Resin MAH-PE mass share setpoint [%] *)
    LayerRatio_SP_8             : LREAL := 11.111;      (* Layer 8 Bulk Core LDPE/LLDPE mass share setpoint [%] *)
    LayerRatio_SP_9             : LREAL := 11.111;      (* Layer 9 Outer Gloss HDPE/LDPE mass share setpoint [%] *)
    LayerMeltTemp_SP_1          : LREAL := 215.0;       (* Extruder 1 target melt temperature [deg C] *)
    LayerMeltTemp_SP_2          : LREAL := 215.0;       (* Extruder 2 target melt temperature [deg C] *)
    LayerMeltTemp_SP_3          : LREAL := 215.0;       (* Extruder 3 target melt temperature [deg C] *)
    LayerMeltTemp_SP_4          : LREAL := 215.0;       (* Extruder 4 target melt temperature [deg C] *)
    LayerMeltTemp_SP_5          : LREAL := 215.0;       (* Extruder 5 target melt temperature [deg C] *)
    LayerMeltTemp_SP_6          : LREAL := 215.0;       (* Extruder 6 target melt temperature [deg C] *)
    LayerMeltTemp_SP_7          : LREAL := 215.0;       (* Extruder 7 target melt temperature [deg C] *)
    LayerMeltTemp_SP_8          : LREAL := 215.0;       (* Extruder 8 target melt temperature [deg C] *)
    LayerMeltTemp_SP_9          : LREAL := 215.0;       (* Extruder 9 target melt temperature [deg C] *)
    LayerPolymerDensity_1       : LREAL := 940.0;       (* Extruder 1 solid polymer density [kg/m3] *)
    LayerPolymerDensity_2       : LREAL := 940.0;       (* Extruder 2 solid polymer density [kg/m3] *)
    LayerPolymerDensity_3       : LREAL := 940.0;       (* Extruder 3 solid polymer density [kg/m3] *)
    LayerPolymerDensity_4       : LREAL := 940.0;       (* Extruder 4 solid polymer density [kg/m3] *)
    LayerPolymerDensity_5       : LREAL := 940.0;       (* Extruder 5 solid polymer density [kg/m3] *)
    LayerPolymerDensity_6       : LREAL := 940.0;       (* Extruder 6 solid polymer density [kg/m3] *)
    LayerPolymerDensity_7       : LREAL := 940.0;       (* Extruder 7 solid polymer density [kg/m3] *)
    LayerPolymerDensity_8       : LREAL := 940.0;       (* Extruder 8 solid polymer density [kg/m3] *)
    LayerPolymerDensity_9       : LREAL := 940.0;       (* Extruder 9 solid polymer density [kg/m3] *)

    (* --- 4. 9 Co-Extruder Direct-Drive Servo & Process Feedbacks --- *)
    Ext_ScrewSpeed_FB_1         : LREAL := 0.0;         (* Extruder 1 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_1             : LREAL := 0.0;         (* Extruder 1 servo motor torque [%] *)
    Ext_MeltPress_FB_1          : LREAL := 0.0;         (* Extruder 1 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_1           : LREAL := 0.0;         (* Extruder 1 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_1       : LREAL := 0.0;         (* Extruder 1 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_1        : LREAL := 0.0;         (* Extruder 1 screen changer delta-P [bar] *)
    Ext_DriveReady_1            : BOOL  := TRUE;        (* Extruder 1 servo drive healthy & enabled [-] *)
    Ext_ScrewSpeed_FB_2         : LREAL := 0.0;         (* Extruder 2 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_2             : LREAL := 0.0;         (* Extruder 2 servo motor torque [%] *)
    Ext_MeltPress_FB_2          : LREAL := 0.0;         (* Extruder 2 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_2           : LREAL := 0.0;         (* Extruder 2 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_2       : LREAL := 0.0;         (* Extruder 2 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_2        : LREAL := 0.0;         (* Extruder 2 screen changer delta-P [bar] *)
    Ext_DriveReady_2            : BOOL  := TRUE;        (* Extruder 2 servo drive healthy & enabled [-] *)
    Ext_ScrewSpeed_FB_3         : LREAL := 0.0;         (* Extruder 3 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_3             : LREAL := 0.0;         (* Extruder 3 servo motor torque [%] *)
    Ext_MeltPress_FB_3          : LREAL := 0.0;         (* Extruder 3 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_3           : LREAL := 0.0;         (* Extruder 3 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_3       : LREAL := 0.0;         (* Extruder 3 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_3        : LREAL := 0.0;         (* Extruder 3 screen changer delta-P [bar] *)
    Ext_DriveReady_3            : BOOL  := TRUE;        (* Extruder 3 servo drive healthy & enabled [-] *)
    Ext_ScrewSpeed_FB_4         : LREAL := 0.0;         (* Extruder 4 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_4             : LREAL := 0.0;         (* Extruder 4 servo motor torque [%] *)
    Ext_MeltPress_FB_4          : LREAL := 0.0;         (* Extruder 4 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_4           : LREAL := 0.0;         (* Extruder 4 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_4       : LREAL := 0.0;         (* Extruder 4 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_4        : LREAL := 0.0;         (* Extruder 4 screen changer delta-P [bar] *)
    Ext_DriveReady_4            : BOOL  := TRUE;        (* Extruder 4 servo drive healthy & enabled [-] *)
    Ext_ScrewSpeed_FB_5         : LREAL := 0.0;         (* Extruder 5 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_5             : LREAL := 0.0;         (* Extruder 5 servo motor torque [%] *)
    Ext_MeltPress_FB_5          : LREAL := 0.0;         (* Extruder 5 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_5           : LREAL := 0.0;         (* Extruder 5 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_5       : LREAL := 0.0;         (* Extruder 5 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_5        : LREAL := 0.0;         (* Extruder 5 screen changer delta-P [bar] *)
    Ext_DriveReady_5            : BOOL  := TRUE;        (* Extruder 5 servo drive healthy & enabled [-] *)
    Ext_ScrewSpeed_FB_6         : LREAL := 0.0;         (* Extruder 6 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_6             : LREAL := 0.0;         (* Extruder 6 servo motor torque [%] *)
    Ext_MeltPress_FB_6          : LREAL := 0.0;         (* Extruder 6 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_6           : LREAL := 0.0;         (* Extruder 6 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_6       : LREAL := 0.0;         (* Extruder 6 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_6        : LREAL := 0.0;         (* Extruder 6 screen changer delta-P [bar] *)
    Ext_DriveReady_6            : BOOL  := TRUE;        (* Extruder 6 servo drive healthy & enabled [-] *)
    Ext_ScrewSpeed_FB_7         : LREAL := 0.0;         (* Extruder 7 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_7             : LREAL := 0.0;         (* Extruder 7 servo motor torque [%] *)
    Ext_MeltPress_FB_7          : LREAL := 0.0;         (* Extruder 7 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_7           : LREAL := 0.0;         (* Extruder 7 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_7       : LREAL := 0.0;         (* Extruder 7 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_7        : LREAL := 0.0;         (* Extruder 7 screen changer delta-P [bar] *)
    Ext_DriveReady_7            : BOOL  := TRUE;        (* Extruder 7 servo drive healthy & enabled [-] *)
    Ext_ScrewSpeed_FB_8         : LREAL := 0.0;         (* Extruder 8 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_8             : LREAL := 0.0;         (* Extruder 8 servo motor torque [%] *)
    Ext_MeltPress_FB_8          : LREAL := 0.0;         (* Extruder 8 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_8           : LREAL := 0.0;         (* Extruder 8 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_8       : LREAL := 0.0;         (* Extruder 8 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_8        : LREAL := 0.0;         (* Extruder 8 screen changer delta-P [bar] *)
    Ext_DriveReady_8            : BOOL  := TRUE;        (* Extruder 8 servo drive healthy & enabled [-] *)
    Ext_ScrewSpeed_FB_9         : LREAL := 0.0;         (* Extruder 9 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_9             : LREAL := 0.0;         (* Extruder 9 servo motor torque [%] *)
    Ext_MeltPress_FB_9          : LREAL := 0.0;         (* Extruder 9 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_9           : LREAL := 0.0;         (* Extruder 9 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_9       : LREAL := 0.0;         (* Extruder 9 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_9        : LREAL := 0.0;         (* Extruder 9 screen changer delta-P [bar] *)
    Ext_DriveReady_9            : BOOL  := TRUE;        (* Extruder 9 servo drive healthy & enabled [-] *)

    (* --- 5. 54 Barrel, Screen Changer, Feedblock & Spiral Die Thermal Zone Feedbacks [deg C] --- *)
    Zone_Temp_FB_01             : LREAL := 200.0;       (* Extruder 1 Barrel/Die Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_01             : LREAL := 210.0;       (* Extruder 1 Barrel/Die Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_02             : LREAL := 200.0;       (* Extruder 1 Barrel/Die Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_02             : LREAL := 210.0;       (* Extruder 1 Barrel/Die Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_03             : LREAL := 200.0;       (* Extruder 1 Barrel/Die Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_03             : LREAL := 210.0;       (* Extruder 1 Barrel/Die Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_04             : LREAL := 200.0;       (* Extruder 1 Barrel/Die Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_04             : LREAL := 210.0;       (* Extruder 1 Barrel/Die Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_05             : LREAL := 200.0;       (* Extruder 1 Barrel/Die Zone 5 thermocouple feedback [deg C] *)
    Zone_Temp_SP_05             : LREAL := 210.0;       (* Extruder 1 Barrel/Die Zone 5 recipe setpoint [deg C] *)
    Zone_Temp_FB_06             : LREAL := 200.0;       (* Extruder 1 Die Spiral Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_06             : LREAL := 210.0;       (* Extruder 1 Die Spiral Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_07             : LREAL := 200.0;       (* Extruder 2 Barrel/Die Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_07             : LREAL := 210.0;       (* Extruder 2 Barrel/Die Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_08             : LREAL := 200.0;       (* Extruder 2 Barrel/Die Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_08             : LREAL := 210.0;       (* Extruder 2 Barrel/Die Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_09             : LREAL := 200.0;       (* Extruder 2 Barrel/Die Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_09             : LREAL := 210.0;       (* Extruder 2 Barrel/Die Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_10             : LREAL := 200.0;       (* Extruder 2 Barrel/Die Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_10             : LREAL := 210.0;       (* Extruder 2 Barrel/Die Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_11             : LREAL := 200.0;       (* Extruder 2 Barrel/Die Zone 5 thermocouple feedback [deg C] *)
    Zone_Temp_SP_11             : LREAL := 210.0;       (* Extruder 2 Barrel/Die Zone 5 recipe setpoint [deg C] *)
    Zone_Temp_FB_12             : LREAL := 200.0;       (* Extruder 2 Die Spiral Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_12             : LREAL := 210.0;       (* Extruder 2 Die Spiral Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_13             : LREAL := 200.0;       (* Extruder 3 Barrel/Die Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_13             : LREAL := 210.0;       (* Extruder 3 Barrel/Die Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_14             : LREAL := 200.0;       (* Extruder 3 Barrel/Die Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_14             : LREAL := 210.0;       (* Extruder 3 Barrel/Die Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_15             : LREAL := 200.0;       (* Extruder 3 Barrel/Die Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_15             : LREAL := 210.0;       (* Extruder 3 Barrel/Die Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_16             : LREAL := 200.0;       (* Extruder 3 Barrel/Die Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_16             : LREAL := 210.0;       (* Extruder 3 Barrel/Die Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_17             : LREAL := 200.0;       (* Extruder 3 Barrel/Die Zone 5 thermocouple feedback [deg C] *)
    Zone_Temp_SP_17             : LREAL := 210.0;       (* Extruder 3 Barrel/Die Zone 5 recipe setpoint [deg C] *)
    Zone_Temp_FB_18             : LREAL := 200.0;       (* Extruder 3 Die Spiral Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_18             : LREAL := 210.0;       (* Extruder 3 Die Spiral Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_19             : LREAL := 200.0;       (* Extruder 4 Barrel/Die Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_19             : LREAL := 210.0;       (* Extruder 4 Barrel/Die Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_20             : LREAL := 200.0;       (* Extruder 4 Barrel/Die Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_20             : LREAL := 210.0;       (* Extruder 4 Barrel/Die Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_21             : LREAL := 200.0;       (* Extruder 4 Barrel/Die Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_21             : LREAL := 210.0;       (* Extruder 4 Barrel/Die Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_22             : LREAL := 200.0;       (* Extruder 4 Barrel/Die Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_22             : LREAL := 210.0;       (* Extruder 4 Barrel/Die Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_23             : LREAL := 200.0;       (* Extruder 4 Barrel/Die Zone 5 thermocouple feedback [deg C] *)
    Zone_Temp_SP_23             : LREAL := 210.0;       (* Extruder 4 Barrel/Die Zone 5 recipe setpoint [deg C] *)
    Zone_Temp_FB_24             : LREAL := 200.0;       (* Extruder 4 Die Spiral Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_24             : LREAL := 210.0;       (* Extruder 4 Die Spiral Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_25             : LREAL := 200.0;       (* Extruder 5 Barrel/Die Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_25             : LREAL := 210.0;       (* Extruder 5 Barrel/Die Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_26             : LREAL := 200.0;       (* Extruder 5 Barrel/Die Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_26             : LREAL := 210.0;       (* Extruder 5 Barrel/Die Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_27             : LREAL := 200.0;       (* Extruder 5 Barrel/Die Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_27             : LREAL := 210.0;       (* Extruder 5 Barrel/Die Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_28             : LREAL := 200.0;       (* Extruder 5 Barrel/Die Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_28             : LREAL := 210.0;       (* Extruder 5 Barrel/Die Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_29             : LREAL := 200.0;       (* Extruder 5 Barrel/Die Zone 5 thermocouple feedback [deg C] *)
    Zone_Temp_SP_29             : LREAL := 210.0;       (* Extruder 5 Barrel/Die Zone 5 recipe setpoint [deg C] *)
    Zone_Temp_FB_30             : LREAL := 200.0;       (* Extruder 5 Die Spiral Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_30             : LREAL := 210.0;       (* Extruder 5 Die Spiral Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_31             : LREAL := 200.0;       (* Extruder 6 Barrel/Die Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_31             : LREAL := 210.0;       (* Extruder 6 Barrel/Die Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_32             : LREAL := 200.0;       (* Extruder 6 Barrel/Die Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_32             : LREAL := 210.0;       (* Extruder 6 Barrel/Die Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_33             : LREAL := 200.0;       (* Extruder 6 Barrel/Die Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_33             : LREAL := 210.0;       (* Extruder 6 Barrel/Die Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_34             : LREAL := 200.0;       (* Extruder 6 Barrel/Die Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_34             : LREAL := 210.0;       (* Extruder 6 Barrel/Die Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_35             : LREAL := 200.0;       (* Extruder 6 Barrel/Die Zone 5 thermocouple feedback [deg C] *)
    Zone_Temp_SP_35             : LREAL := 210.0;       (* Extruder 6 Barrel/Die Zone 5 recipe setpoint [deg C] *)
    Zone_Temp_FB_36             : LREAL := 200.0;       (* Extruder 6 Die Spiral Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_36             : LREAL := 210.0;       (* Extruder 6 Die Spiral Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_37             : LREAL := 200.0;       (* Extruder 7 Barrel/Die Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_37             : LREAL := 210.0;       (* Extruder 7 Barrel/Die Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_38             : LREAL := 200.0;       (* Extruder 7 Barrel/Die Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_38             : LREAL := 210.0;       (* Extruder 7 Barrel/Die Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_39             : LREAL := 200.0;       (* Extruder 7 Barrel/Die Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_39             : LREAL := 210.0;       (* Extruder 7 Barrel/Die Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_40             : LREAL := 200.0;       (* Extruder 7 Barrel/Die Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_40             : LREAL := 210.0;       (* Extruder 7 Barrel/Die Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_41             : LREAL := 200.0;       (* Extruder 7 Barrel/Die Zone 5 thermocouple feedback [deg C] *)
    Zone_Temp_SP_41             : LREAL := 210.0;       (* Extruder 7 Barrel/Die Zone 5 recipe setpoint [deg C] *)
    Zone_Temp_FB_42             : LREAL := 200.0;       (* Extruder 7 Die Spiral Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_42             : LREAL := 210.0;       (* Extruder 7 Die Spiral Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_43             : LREAL := 200.0;       (* Extruder 8 Barrel/Die Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_43             : LREAL := 210.0;       (* Extruder 8 Barrel/Die Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_44             : LREAL := 200.0;       (* Extruder 8 Barrel/Die Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_44             : LREAL := 210.0;       (* Extruder 8 Barrel/Die Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_45             : LREAL := 200.0;       (* Extruder 8 Barrel/Die Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_45             : LREAL := 210.0;       (* Extruder 8 Barrel/Die Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_46             : LREAL := 200.0;       (* Extruder 8 Barrel/Die Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_46             : LREAL := 210.0;       (* Extruder 8 Barrel/Die Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_47             : LREAL := 200.0;       (* Extruder 8 Barrel/Die Zone 5 thermocouple feedback [deg C] *)
    Zone_Temp_SP_47             : LREAL := 210.0;       (* Extruder 8 Barrel/Die Zone 5 recipe setpoint [deg C] *)
    Zone_Temp_FB_48             : LREAL := 200.0;       (* Extruder 8 Die Spiral Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_48             : LREAL := 210.0;       (* Extruder 8 Die Spiral Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_49             : LREAL := 200.0;       (* Extruder 9 Barrel/Die Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_49             : LREAL := 210.0;       (* Extruder 9 Barrel/Die Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_50             : LREAL := 200.0;       (* Extruder 9 Barrel/Die Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_50             : LREAL := 210.0;       (* Extruder 9 Barrel/Die Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_51             : LREAL := 200.0;       (* Extruder 9 Barrel/Die Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_51             : LREAL := 210.0;       (* Extruder 9 Barrel/Die Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_52             : LREAL := 200.0;       (* Extruder 9 Barrel/Die Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_52             : LREAL := 210.0;       (* Extruder 9 Barrel/Die Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_53             : LREAL := 200.0;       (* Extruder 9 Barrel/Die Zone 5 thermocouple feedback [deg C] *)
    Zone_Temp_SP_53             : LREAL := 210.0;       (* Extruder 9 Barrel/Die Zone 5 recipe setpoint [deg C] *)
    Zone_Temp_FB_54             : LREAL := 200.0;       (* Extruder 9 Die Spiral Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_54             : LREAL := 210.0;       (* Extruder 9 Die Spiral Channel recipe setpoint [deg C] *)

    (* --- 6. 9 Gravimetric Loss-in-Weight (LIW) Dosing Hopper Feedbacks --- *)
    Grav_HopperWeight_FB_1      : LREAL := 45.0;        (* LIW Hopper 1 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_1          : LREAL := 0.0;         (* LIW Hopper 1 measured mass discharge rate [kg/h] *)
    Grav_RefillActive_1         : BOOL  := FALSE;       (* LIW Hopper 1 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_1       : LREAL := 560.0;       (* LIW Hopper 1 pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_2      : LREAL := 45.0;        (* LIW Hopper 2 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_2          : LREAL := 0.0;         (* LIW Hopper 2 measured mass discharge rate [kg/h] *)
    Grav_RefillActive_2         : BOOL  := FALSE;       (* LIW Hopper 2 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_2       : LREAL := 560.0;       (* LIW Hopper 2 pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_3      : LREAL := 45.0;        (* LIW Hopper 3 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_3          : LREAL := 0.0;         (* LIW Hopper 3 measured mass discharge rate [kg/h] *)
    Grav_RefillActive_3         : BOOL  := FALSE;       (* LIW Hopper 3 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_3       : LREAL := 560.0;       (* LIW Hopper 3 pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_4      : LREAL := 45.0;        (* LIW Hopper 4 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_4          : LREAL := 0.0;         (* LIW Hopper 4 measured mass discharge rate [kg/h] *)
    Grav_RefillActive_4         : BOOL  := FALSE;       (* LIW Hopper 4 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_4       : LREAL := 560.0;       (* LIW Hopper 4 pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_5      : LREAL := 45.0;        (* LIW Hopper 5 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_5          : LREAL := 0.0;         (* LIW Hopper 5 measured mass discharge rate [kg/h] *)
    Grav_RefillActive_5         : BOOL  := FALSE;       (* LIW Hopper 5 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_5       : LREAL := 560.0;       (* LIW Hopper 5 pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_6      : LREAL := 45.0;        (* LIW Hopper 6 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_6          : LREAL := 0.0;         (* LIW Hopper 6 measured mass discharge rate [kg/h] *)
    Grav_RefillActive_6         : BOOL  := FALSE;       (* LIW Hopper 6 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_6       : LREAL := 560.0;       (* LIW Hopper 6 pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_7      : LREAL := 45.0;        (* LIW Hopper 7 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_7          : LREAL := 0.0;         (* LIW Hopper 7 measured mass discharge rate [kg/h] *)
    Grav_RefillActive_7         : BOOL  := FALSE;       (* LIW Hopper 7 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_7       : LREAL := 560.0;       (* LIW Hopper 7 pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_8      : LREAL := 45.0;        (* LIW Hopper 8 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_8          : LREAL := 0.0;         (* LIW Hopper 8 measured mass discharge rate [kg/h] *)
    Grav_RefillActive_8         : BOOL  := FALSE;       (* LIW Hopper 8 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_8       : LREAL := 560.0;       (* LIW Hopper 8 pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_9      : LREAL := 45.0;        (* LIW Hopper 9 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_9          : LREAL := 0.0;         (* LIW Hopper 9 measured mass discharge rate [kg/h] *)
    Grav_RefillActive_9         : BOOL  := FALSE;       (* LIW Hopper 9 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_9       : LREAL := 560.0;       (* LIW Hopper 9 pellet bulk density [kg/m3] *)

    (* --- 7. Four 2oo3 Triple Modular Redundancy (TMR) Critical Process Sensor Triads --- *)
    (* Triad 1: Main 9-Layer Die Manifold Melt Pressure [bar] *)
    TMR_DiePress_ChA_bar        : LREAL := 0.0;         (* Die manifold pressure transducer Channel A [bar] *)
    TMR_DiePress_ChB_bar        : LREAL := 0.0;         (* Die manifold pressure transducer Channel B [bar] *)
    TMR_DiePress_ChC_bar        : LREAL := 0.0;         (* Die manifold pressure transducer Channel C [bar] *)
    TMR_DiePress_ChA_Fault      : BOOL  := FALSE;       (* Hardware wire-break/4-20mA fault ChA [-] *)
    TMR_DiePress_ChB_Fault      : BOOL  := FALSE;       (* Hardware wire-break/4-20mA fault ChB [-] *)
    TMR_DiePress_ChC_Fault      : BOOL  := FALSE;       (* Hardware wire-break/4-20mA fault ChC [-] *)

    (* Triad 2: IBC Internal Bubble Gauge Overpressure [Pa] *)
    TMR_IBCPress_ChA_Pa         : LREAL := 0.0;         (* IBC differential pressure transducer Channel A [Pa] *)
    TMR_IBCPress_ChB_Pa         : LREAL := 0.0;         (* IBC differential pressure transducer Channel B [Pa] *)
    TMR_IBCPress_ChC_Pa         : LREAL := 0.0;         (* IBC differential pressure transducer Channel C [Pa] *)
    TMR_IBCPress_ChA_Fault      : BOOL  := FALSE;       (* Hardware fault ChA [-] *)
    TMR_IBCPress_ChB_Fault      : BOOL  := FALSE;       (* Hardware fault ChB [-] *)
    TMR_IBCPress_ChC_Fault      : BOOL  := FALSE;       (* Hardware fault ChC [-] *)

    (* Triad 3: Primary Haul-Off Nip Roll Line Velocity [m/min] *)
    TMR_LineSpeed_ChA_mpm       : LREAL := 0.0;         (* Haul-off encoder velocity Channel A [m/min] *)
    TMR_LineSpeed_ChB_mpm       : LREAL := 0.0;         (* Haul-off encoder velocity Channel B [m/min] *)
    TMR_LineSpeed_ChC_mpm       : LREAL := 0.0;         (* Haul-off encoder velocity Channel C [m/min] *)
    TMR_LineSpeed_ChA_Fault     : BOOL  := FALSE;       (* Encoder Channel A fault [-] *)
    TMR_LineSpeed_ChB_Fault     : BOOL  := FALSE;       (* Encoder Channel B fault [-] *)
    TMR_LineSpeed_ChC_Fault     : BOOL  := FALSE;       (* Encoder Channel C fault [-] *)

    (* Triad 4: Ultrasonic Bubble Diameter at Frost-Line Cage [mm] *)
    TMR_BubbleDia_ChA_mm        : LREAL := 0.0;         (* Ultrasonic diameter sensor bank A [mm] *)
    TMR_BubbleDia_ChB_mm        : LREAL := 0.0;         (* Ultrasonic diameter sensor bank B [mm] *)
    TMR_BubbleDia_ChC_mm        : LREAL := 0.0;         (* Ultrasonic diameter sensor bank C [mm] *)
    TMR_BubbleDia_ChA_Fault     : BOOL  := FALSE;       (* Ultrasonic bank A fault [-] *)
    TMR_BubbleDia_ChB_Fault     : BOOL  := FALSE;       (* Ultrasonic bank B fault [-] *)
    TMR_BubbleDia_ChC_Fault     : BOOL  := FALSE;       (* Ultrasonic bank C fault [-] *)

    (* --- 8. Dual-Lip Air Ring, IBC Cooling & Ultrasonic Cage Feedbacks --- *)
    IBC_SupplyAirFlow_FB_m3h    : LREAL := 0.0;         (* IBC chilled supply air volumetric flow [m3/h] *)
    IBC_ExhaustAirFlow_FB_m3h   : LREAL := 0.0;         (* IBC heated exhaust air volumetric flow [m3/h] *)
    IBC_SupplyAirTemp_FB_C      : LREAL := 14.0;        (* IBC supply air dry-bulb temperature [deg C] *)
    IBC_ExhaustAirTemp_FB_C     : LREAL := 42.0;        (* IBC exhaust air dry-bulb temperature [deg C] *)
    AirRing_BlowerSpeed_FB_rpm  : LREAL := 0.0;         (* External dual-lip cooling blower speed [rpm] *)
    AirRing_PlenumPress_FB_Pa   : LREAL := 0.0;         (* External air-ring plenum pressure [Pa] *)
    AirRing_ChilledTemp_FB_C    : LREAL := 12.5;        (* External chilled air temperature [deg C] *)
    AirRing_UpperLipGap_FB_mm   : LREAL := 14.0;        (* Motorized upper air-lip gap feedback [mm] *)
    AirRing_FrostLine_FB_mm     : LREAL := 780.0;       (* Optical IR frost-line height sensor [mm] *)
    IBC_UltrasonicZone_FB_1     : LREAL := 1177.7;      (* IBC calibrating cage ultrasonic sector 1 [mm] *)
    IBC_UltrasonicZone_FB_2     : LREAL := 1177.7;      (* IBC calibrating cage ultrasonic sector 2 [mm] *)
    IBC_UltrasonicZone_FB_3     : LREAL := 1177.7;      (* IBC calibrating cage ultrasonic sector 3 [mm] *)
    IBC_UltrasonicZone_FB_4     : LREAL := 1177.7;      (* IBC calibrating cage ultrasonic sector 4 [mm] *)
    IBC_UltrasonicZone_FB_5     : LREAL := 1177.7;      (* IBC calibrating cage ultrasonic sector 5 [mm] *)
    IBC_UltrasonicZone_FB_6     : LREAL := 1177.7;      (* IBC calibrating cage ultrasonic sector 6 [mm] *)
    IBC_UltrasonicZone_FB_7     : LREAL := 1177.7;      (* IBC calibrating cage ultrasonic sector 7 [mm] *)
    IBC_UltrasonicZone_FB_8     : LREAL := 1177.7;      (* IBC calibrating cage ultrasonic sector 8 [mm] *)

    (* --- 9. Reversing Oscillating Haul-Off & Non-Contact Capacitive Gauge Scanner --- *)
    HaulOff_OscAngle_FB_deg     : LREAL := 0.0;         (* Reversing haul-off rotary encoder angle [deg] *)
    HaulOff_OscVel_FB_dps       : LREAL := 0.0;         (* Reversing haul-off angular velocity [deg/s] *)
    HaulOff_NipForceL_FB_N      : LREAL := 0.0;         (* Primary nip load cell Left [N] *)
    HaulOff_NipForceR_FB_N      : LREAL := 0.0;         (* Primary nip load cell Right [N] *)
    HaulOff_WebTension_FB_N     : LREAL := 0.0;         (* Dancer/load-cell web tension [N] *)
    GaugeScan_HeadAngle_FB_deg  : LREAL := 0.0;         (* Capacitive gauge scanner ring angle [deg] *)
    GaugeScan_SyncPulse         : BOOL  := FALSE;       (* Capacitive scanner 360-deg index pulse [-] *)
    GaugeScan_MeanRaw_um        : LREAL := 120.0;       (* Capacitive scanner sweep mean thickness [um] *)
    GaugeScan_HeadTemp_C        : LREAL := 38.0;        (* Capacitive sensor head dielectric temp [deg C] *)
    GaugeScan_SectorThick_um    : ARRAY[1..128] OF LREAL; (* Non-contact capacitive gauge readings [um] *)

    (* --- 10. Safety Instrumented System (SIS) Cat 4 / PL e Dual-Channel Inputs --- *)
    SIF_EStop_ChA               : BOOL  := TRUE;        (* Emergency Stop dual-channel NC Channel A (TRUE=OK) [-] *)
    SIF_EStop_ChB               : BOOL  := TRUE;        (* Emergency Stop dual-channel NC Channel B (TRUE=OK) [-] *)
    SIF_DieOverPress_ChA        : BOOL  := TRUE;        (* Hardwired rupture pre-trip switch ChA (TRUE=OK) [-] *)
    SIF_DieOverPress_ChB        : BOOL  := TRUE;        (* Hardwired rupture pre-trip switch ChB (TRUE=OK) [-] *)
    SIF_NipGuardDoor_ChA        : BOOL  := TRUE;        (* Collapsing frame & nip safety gate ChA (TRUE=OK) [-] *)
    SIF_NipGuardDoor_ChB        : BOOL  := TRUE;        (* Collapsing frame & nip safety gate ChB (TRUE=OK) [-] *)
    SIF_ThermalRunaway_ChA      : BOOL  := TRUE;        (* Die/EVOH thermal decomposition cutout ChA (TRUE=OK) [-] *)
    SIF_ThermalRunaway_ChB      : BOOL  := TRUE;        (* Die/EVOH thermal decomposition cutout ChB (TRUE=OK) [-] *)
    SIF_EDM_DriveSTO_FB         : BOOL  := TRUE;        (* External Device Monitoring STO contactor feedback [-] *)
    SIF_EDM_HeaterCont_FB       : BOOL  := TRUE;        (* External Device Monitoring Heater contactor feedback [-] *)
    SIF_SafetyReset_PB          : BOOL  := FALSE;       (* Monitored manual safety reset push-button [-] *)

    (* --- 11. ANSI/ISA-18.2 Operator Alarm Management Inputs --- *)
    Alarm_AckAll_PB             : BOOL  := FALSE;       (* HMI Acknowledge All active alarms [-] *)
    Alarm_ShelveCmd_ID          : INT   := 0;           (* Alarm channel ID (1..48) selected for shelving [-] *)
    Alarm_ShelveEnable          : BOOL  := FALSE;       (* Activate 30-min ISA-18.2 shelving timer [-] *)
END_VAR

VAR_OUTPUT
    (* --- 1. PackML State & Operating Mode Outputs --- *)
    PackML_State                : INT   := 2;           (* Current PackML state (0..17) [-] *)
    PackML_Mode                 : INT   := 1;           (* Active PackML mode (1=Prod, 2=Maint, 3=Manual) [-] *)
    PackML_StateTime_s          : LREAL := 0.0;         (* Elapsed dwell time in active PackML state [s] *)
    Line_ReadyForProduction     : BOOL  := FALSE;       (* All thermal soak, TMR, and SIS permissives satisfied [-] *)
    Line_RunningExecute         : BOOL  := FALSE;       (* Line actively producing salable 9-layer film [-] *)

    (* --- 2. 9 Co-Extruder Screw Speed, LIW Mass Flow & Thermal Commands --- *)
    Ext_ScrewSpeed_Cmd_1        : LREAL := 0.0;         (* Extruder 1 servo speed command [rpm] *)
    Grav_MassFlow_SP_1          : LREAL := 0.0;         (* LIW Feeder 1 gravimetric throughput setpoint [kg/h] *)
    Layer_EstThickness_um_1     : LREAL := 0.0;         (* Estimated individual layer 1 thickness [um] *)
    Ext_ScrewSpeed_Cmd_2        : LREAL := 0.0;         (* Extruder 2 servo speed command [rpm] *)
    Grav_MassFlow_SP_2          : LREAL := 0.0;         (* LIW Feeder 2 gravimetric throughput setpoint [kg/h] *)
    Layer_EstThickness_um_2     : LREAL := 0.0;         (* Estimated individual layer 2 thickness [um] *)
    Ext_ScrewSpeed_Cmd_3        : LREAL := 0.0;         (* Extruder 3 servo speed command [rpm] *)
    Grav_MassFlow_SP_3          : LREAL := 0.0;         (* LIW Feeder 3 gravimetric throughput setpoint [kg/h] *)
    Layer_EstThickness_um_3     : LREAL := 0.0;         (* Estimated individual layer 3 thickness [um] *)
    Ext_ScrewSpeed_Cmd_4        : LREAL := 0.0;         (* Extruder 4 servo speed command [rpm] *)
    Grav_MassFlow_SP_4          : LREAL := 0.0;         (* LIW Feeder 4 gravimetric throughput setpoint [kg/h] *)
    Layer_EstThickness_um_4     : LREAL := 0.0;         (* Estimated individual layer 4 thickness [um] *)
    Ext_ScrewSpeed_Cmd_5        : LREAL := 0.0;         (* Extruder 5 servo speed command [rpm] *)
    Grav_MassFlow_SP_5          : LREAL := 0.0;         (* LIW Feeder 5 gravimetric throughput setpoint [kg/h] *)
    Layer_EstThickness_um_5     : LREAL := 0.0;         (* Estimated individual layer 5 thickness [um] *)
    Ext_ScrewSpeed_Cmd_6        : LREAL := 0.0;         (* Extruder 6 servo speed command [rpm] *)
    Grav_MassFlow_SP_6          : LREAL := 0.0;         (* LIW Feeder 6 gravimetric throughput setpoint [kg/h] *)
    Layer_EstThickness_um_6     : LREAL := 0.0;         (* Estimated individual layer 6 thickness [um] *)
    Ext_ScrewSpeed_Cmd_7        : LREAL := 0.0;         (* Extruder 7 servo speed command [rpm] *)
    Grav_MassFlow_SP_7          : LREAL := 0.0;         (* LIW Feeder 7 gravimetric throughput setpoint [kg/h] *)
    Layer_EstThickness_um_7     : LREAL := 0.0;         (* Estimated individual layer 7 thickness [um] *)
    Ext_ScrewSpeed_Cmd_8        : LREAL := 0.0;         (* Extruder 8 servo speed command [rpm] *)
    Grav_MassFlow_SP_8          : LREAL := 0.0;         (* LIW Feeder 8 gravimetric throughput setpoint [kg/h] *)
    Layer_EstThickness_um_8     : LREAL := 0.0;         (* Estimated individual layer 8 thickness [um] *)
    Ext_ScrewSpeed_Cmd_9        : LREAL := 0.0;         (* Extruder 9 servo speed command [rpm] *)
    Grav_MassFlow_SP_9          : LREAL := 0.0;         (* LIW Feeder 9 gravimetric throughput setpoint [kg/h] *)
    Layer_EstThickness_um_9     : LREAL := 0.0;         (* Estimated individual layer 9 thickness [um] *)
    Zone_HeaterPWM_Cmd_01       : LREAL := 0.0;         (* Thermal zone 01 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_02       : LREAL := 0.0;         (* Thermal zone 02 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_03       : LREAL := 0.0;         (* Thermal zone 03 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_04       : LREAL := 0.0;         (* Thermal zone 04 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_05       : LREAL := 0.0;         (* Thermal zone 05 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_06       : LREAL := 0.0;         (* Thermal zone 06 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_07       : LREAL := 0.0;         (* Thermal zone 07 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_08       : LREAL := 0.0;         (* Thermal zone 08 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_09       : LREAL := 0.0;         (* Thermal zone 09 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_10       : LREAL := 0.0;         (* Thermal zone 10 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_11       : LREAL := 0.0;         (* Thermal zone 11 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_12       : LREAL := 0.0;         (* Thermal zone 12 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_13       : LREAL := 0.0;         (* Thermal zone 13 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_14       : LREAL := 0.0;         (* Thermal zone 14 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_15       : LREAL := 0.0;         (* Thermal zone 15 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_16       : LREAL := 0.0;         (* Thermal zone 16 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_17       : LREAL := 0.0;         (* Thermal zone 17 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_18       : LREAL := 0.0;         (* Thermal zone 18 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_19       : LREAL := 0.0;         (* Thermal zone 19 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_20       : LREAL := 0.0;         (* Thermal zone 20 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_21       : LREAL := 0.0;         (* Thermal zone 21 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_22       : LREAL := 0.0;         (* Thermal zone 22 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_23       : LREAL := 0.0;         (* Thermal zone 23 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_24       : LREAL := 0.0;         (* Thermal zone 24 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_25       : LREAL := 0.0;         (* Thermal zone 25 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_26       : LREAL := 0.0;         (* Thermal zone 26 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_27       : LREAL := 0.0;         (* Thermal zone 27 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_28       : LREAL := 0.0;         (* Thermal zone 28 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_29       : LREAL := 0.0;         (* Thermal zone 29 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_30       : LREAL := 0.0;         (* Thermal zone 30 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_31       : LREAL := 0.0;         (* Thermal zone 31 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_32       : LREAL := 0.0;         (* Thermal zone 32 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_33       : LREAL := 0.0;         (* Thermal zone 33 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_34       : LREAL := 0.0;         (* Thermal zone 34 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_35       : LREAL := 0.0;         (* Thermal zone 35 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_36       : LREAL := 0.0;         (* Thermal zone 36 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_37       : LREAL := 0.0;         (* Thermal zone 37 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_38       : LREAL := 0.0;         (* Thermal zone 38 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_39       : LREAL := 0.0;         (* Thermal zone 39 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_40       : LREAL := 0.0;         (* Thermal zone 40 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_41       : LREAL := 0.0;         (* Thermal zone 41 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_42       : LREAL := 0.0;         (* Thermal zone 42 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_43       : LREAL := 0.0;         (* Thermal zone 43 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_44       : LREAL := 0.0;         (* Thermal zone 44 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_45       : LREAL := 0.0;         (* Thermal zone 45 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_46       : LREAL := 0.0;         (* Thermal zone 46 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_47       : LREAL := 0.0;         (* Thermal zone 47 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_48       : LREAL := 0.0;         (* Thermal zone 48 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_49       : LREAL := 0.0;         (* Thermal zone 49 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_50       : LREAL := 0.0;         (* Thermal zone 50 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_51       : LREAL := 0.0;         (* Thermal zone 51 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_52       : LREAL := 0.0;         (* Thermal zone 52 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_53       : LREAL := 0.0;         (* Thermal zone 53 SSR PWM duty command [%] *)
    Zone_HeaterPWM_Cmd_54       : LREAL := 0.0;         (* Thermal zone 54 SSR PWM duty command [%] *)

    (* --- 3. 128-Zone Dual-Lip Air Ring Thermal Profile Commands --- *)
    AirRing_SegHeater_Cmd       : ARRAY[1..128] OF LREAL; (* 128 segmented air-ring/die-lip heater duty [%] *)

    (* --- 4. IBC, Air Ring, Haul-Off & Collapsing Frame Commands --- *)
    IBC_SupplyVFD_Cmd_pct       : LREAL := 0.0;         (* IBC supply blower VFD speed command [%] *)
    IBC_ExhaustVFD_Cmd_pct      : LREAL := 0.0;         (* IBC exhaust blower VFD speed command [%] *)
    AirRing_BlowerVFD_Cmd_pct   : LREAL := 0.0;         (* External air-ring cooling blower VFD command [%] *)
    AirRing_UpperLipGap_Cmd_mm  : LREAL := 14.0;        (* Dual-lip upper ring gap servo setpoint [mm] *)
    HaulOff_LineSpeed_Cmd_mpm   : LREAL := 0.0;         (* Primary nip roll velocity command [m/min] *)
    HaulOff_OscVel_Cmd_dps      : LREAL := 0.0;         (* Reversing oscillating haul-off velocity command [deg/s] *)
    HaulOff_NipPress_Cmd_bar    : LREAL := 0.0;         (* Pneumatic nip clamping pressure command [bar] *)

    (* --- 5. Voted TMR Process Variables & Observer Estimates --- *)
    Voted_DiePress_bar          : LREAL := 0.0;         (* 2oo3 voted main die melt pressure [bar] *)
    Voted_IBCPress_Pa           : LREAL := 0.0;         (* 2oo3 voted IBC internal bubble pressure [Pa] *)
    Voted_LineSpeed_mpm         : LREAL := 0.0;         (* 2oo3 voted haul-off web velocity [m/min] *)
    Voted_BubbleDia_mm          : LREAL := 0.0;         (* 2oo3 voted frost-line bubble diameter [mm] *)
    Obs_TotalThroughput_kgh     : LREAL := 0.0;         (* Observer-reconciled total 9-layer mass rate [kg/h] *)
    Obs_EVOH_MeltTemp_C         : LREAL := 0.0;         (* Spiral mandrel observer EVOH core melt temp [deg C] *)
    Obs_MeanGauge_um            : LREAL := 0.0;         (* Spatial-filtered mean film gauge [um] *)
    Obs_TwoSigmaGauge_um        : LREAL := 0.0;         (* Online 2-sigma circumferential gauge spread [um] *)
    Obs_TwoSigmaGauge_pct       : LREAL := 0.0;         (* Online 2-sigma gauge variation percentage [%] *)
    Obs_LayflatWidth_mm         : LREAL := 0.0;         (* Calculated bubble layflat width pi*D/2 [mm] *)
    Obs_BlowUpRatio             : LREAL := 0.0;         (* Instantaneous Blow-Up Ratio (BUR = D_bubble / D_die) [-] *)
    Obs_DrawDownRatio           : LREAL := 0.0;         (* Instantaneous Draw-Down Ratio (DDR) [-] *)
    Obs_SpecificEnergy_kWhkg    : LREAL := 0.0;         (* Specific extrusion energy consumption [kWh/kg] *)

    (* --- 6. SPC Statistical Process Control KPIs (50-Roll Rolling Buffer) --- *)
    SPC_RollingMean_um          : LREAL := 0.0;         (* 50-roll rolling grand mean film thickness [um] *)
    SPC_RollingStdDev_um        : LREAL := 0.0;         (* 50-roll rolling standard deviation [um] *)
    SPC_Cp_Index                : LREAL := 0.0;         (* Process potential capability index Cp [-] *)
    SPC_Cpk_Index               : LREAL := 0.0;         (* Process centering capability index Cpk [-] *)
    SPC_CompletedRolls_Count    : UDINT := 0;           (* Cumulative completed jumbo rolls tracked [-] *)

    (* --- 7. Safety Instrumented System (SIS) Outputs --- *)
    SIS_SafeStop_Active         : BOOL  := TRUE;        (* Safe Torque Off / safe stop tripped (TRUE=Safe/Tripped) [-] *)
    SIS_DriveSTO_En             : BOOL  := FALSE;       (* Drive Safe Torque Off enable (TRUE=Energized/Run) [-] *)
    SIS_HeaterContactor_En      : BOOL  := FALSE;       (* Barrel & die heater main safety contactor enable [-] *)
    SIS_TripReasonCode          : DWORD := 16#00000000; (* Bit-packed SIS trip cause word [-] *)
    SIS_ResetRequired           : BOOL  := FALSE;       (* Latched safety trip awaiting manual reset [-] *)

    (* --- 8. 32-Bit Telemetry, Status & ANSI/ISA-18.2 Alarm Registers --- *)
    StatWord_System_DW          : DWORD := 16#00000000; (* 32-bit packed PackML & line status telemetry [-] *)
    StatWord_Extruders_DW       : DWORD := 16#00000000; (* 32-bit packed 9-extruder & LIW status word [-] *)
    StatWord_IBC_Gauge_DW       : DWORD := 16#00000000; (* 32-bit packed IBC, air ring & 2-sigma status [-] *)
    StatWord_TMR_Health_DW      : DWORD := 16#00000000; (* 32-bit packed 2oo3 TMR voting & degradation word [-] *)
    AlarmWord_Crit_DW           : DWORD := 16#00000000; (* 32-bit packed Critical/High-Priority ISA-18.2 alarms [-] *)
    AlarmWord_Warn_DW           : DWORD := 16#00000000; (* 32-bit packed Medium/Low-Priority ISA-18.2 alarms [-] *)
    ISA18_ActiveAlarmCount      : INT   := 0;           (* Total active unacknowledged or latched alarms [-] *)
    ISA18_HighestPriority       : INT   := 0;           (* Highest active ISA-18.2 priority (0..4) [-] *)
END_VAR

VAR
    (* --- A. Loop Indices & General Internal Registers --- *)
    i                           : INT   := 0;           (* Primary loop iterator [-] *)
    j                           : INT   := 0;           (* Secondary matrix column iterator [-] *)
    k                           : INT   := 0;           (* Horizon / sector iterator [-] *)
    m                           : INT   := 0;           (* Input / optimization iteration index [-] *)
    dt_s                        : LREAL := 0.020;       (* Clamped safe scan period [s] *)
    InitDone                    : BOOL  := FALSE;       (* First-scan matrix & weight initialization flag [-] *)
    PI_CONST                    : LREAL := 3.141592653589793; (* Mathematical constant pi [-] *)

    (* --- B. 2oo3 TMR Voting Internal Variables (4 Triads) --- *)
    TMR_DiePress_Mode           : INT   := 3;           (* 3=2oo3, 2=2oo2, 1=1oo1, 0=Faulted [-] *)
    TMR_DiePress_ChValid        : ARRAY[1..3] OF BOOL;  (* Per-channel validity flag [-] *)
    TMR_DiePress_ChDiscrep      : ARRAY[1..3] OF BOOL;  (* Per-channel discrepancy latch [-] *)
    TMR_DiePress_DiscTmr_AB     : LREAL := 0.0;         (* Discrepancy debounce timer A-B [s] *)
    TMR_DiePress_DiscTmr_BC     : LREAL := 0.0;         (* Discrepancy debounce timer B-C [s] *)
    TMR_DiePress_DiscTmr_AC     : LREAL := 0.0;         (* Discrepancy debounce timer A-C [s] *)
    TMR_DiePress_LastGood       : LREAL := 0.0;         (* Bumpless last valid voted value *)
    TMR_DiePress_BumplessBias   : LREAL := 0.0;         (* Bumpless degradation offset *)
    TMR_DiePress_DegradedAlarm  : BOOL  := FALSE;       (* TMR triad degraded below 2oo3 [-] *)
    TMR_DiePress_AllFailAlarm   : BOOL  := FALSE;       (* Total triad loss alarm [-] *)
    TMR_IBCPress_Mode           : INT   := 3;           (* 3=2oo3, 2=2oo2, 1=1oo1, 0=Faulted [-] *)
    TMR_IBCPress_ChValid        : ARRAY[1..3] OF BOOL;  (* Per-channel validity flag [-] *)
    TMR_IBCPress_ChDiscrep      : ARRAY[1..3] OF BOOL;  (* Per-channel discrepancy latch [-] *)
    TMR_IBCPress_DiscTmr_AB     : LREAL := 0.0;         (* Discrepancy debounce timer A-B [s] *)
    TMR_IBCPress_DiscTmr_BC     : LREAL := 0.0;         (* Discrepancy debounce timer B-C [s] *)
    TMR_IBCPress_DiscTmr_AC     : LREAL := 0.0;         (* Discrepancy debounce timer A-C [s] *)
    TMR_IBCPress_LastGood       : LREAL := 0.0;         (* Bumpless last valid voted value *)
    TMR_IBCPress_BumplessBias   : LREAL := 0.0;         (* Bumpless degradation offset *)
    TMR_IBCPress_DegradedAlarm  : BOOL  := FALSE;       (* TMR triad degraded below 2oo3 [-] *)
    TMR_IBCPress_AllFailAlarm   : BOOL  := FALSE;       (* Total triad loss alarm [-] *)
    TMR_LineSpeed_Mode           : INT   := 3;           (* 3=2oo3, 2=2oo2, 1=1oo1, 0=Faulted [-] *)
    TMR_LineSpeed_ChValid        : ARRAY[1..3] OF BOOL;  (* Per-channel validity flag [-] *)
    TMR_LineSpeed_ChDiscrep      : ARRAY[1..3] OF BOOL;  (* Per-channel discrepancy latch [-] *)
    TMR_LineSpeed_DiscTmr_AB     : LREAL := 0.0;         (* Discrepancy debounce timer A-B [s] *)
    TMR_LineSpeed_DiscTmr_BC     : LREAL := 0.0;         (* Discrepancy debounce timer B-C [s] *)
    TMR_LineSpeed_DiscTmr_AC     : LREAL := 0.0;         (* Discrepancy debounce timer A-C [s] *)
    TMR_LineSpeed_LastGood       : LREAL := 0.0;         (* Bumpless last valid voted value *)
    TMR_LineSpeed_BumplessBias   : LREAL := 0.0;         (* Bumpless degradation offset *)
    TMR_LineSpeed_DegradedAlarm  : BOOL  := FALSE;       (* TMR triad degraded below 2oo3 [-] *)
    TMR_LineSpeed_AllFailAlarm   : BOOL  := FALSE;       (* Total triad loss alarm [-] *)
    TMR_BubbleDia_Mode           : INT   := 3;           (* 3=2oo3, 2=2oo2, 1=1oo1, 0=Faulted [-] *)
    TMR_BubbleDia_ChValid        : ARRAY[1..3] OF BOOL;  (* Per-channel validity flag [-] *)
    TMR_BubbleDia_ChDiscrep      : ARRAY[1..3] OF BOOL;  (* Per-channel discrepancy latch [-] *)
    TMR_BubbleDia_DiscTmr_AB     : LREAL := 0.0;         (* Discrepancy debounce timer A-B [s] *)
    TMR_BubbleDia_DiscTmr_BC     : LREAL := 0.0;         (* Discrepancy debounce timer B-C [s] *)
    TMR_BubbleDia_DiscTmr_AC     : LREAL := 0.0;         (* Discrepancy debounce timer A-C [s] *)
    TMR_BubbleDia_LastGood       : LREAL := 0.0;         (* Bumpless last valid voted value *)
    TMR_BubbleDia_BumplessBias   : LREAL := 0.0;         (* Bumpless degradation offset *)
    TMR_BubbleDia_DegradedAlarm  : BOOL  := FALSE;       (* TMR triad degraded below 2oo3 [-] *)
    TMR_BubbleDia_AllFailAlarm   : BOOL  := FALSE;       (* Total triad loss alarm [-] *)

    (* --- C. 8x8 Discrete Cyber-Physical State-Space Observer Variables --- *)
    (* States x[1..8]: 1=MassFlowDev[kg/h], 2=DiePressDev[bar], 3=IBCPressDev[Pa], 4=BubbleDiaDev[mm],
                       5=FrostLineDev[mm], 6=GaugeDev[um], 7=EVOHTempDev[deg C], 8=WebTensionDev[N] *)
    SS_x                        : ARRAY[1..8] OF LREAL; (* Current estimated state deviation vector x[k] *)
    SS_x_next                   : ARRAY[1..8] OF LREAL; (* Propagated state vector x[k+1] *)
    SS_u                        : ARRAY[1..6] OF LREAL; (* Active control deviation vector u[k] *)
    SS_y_hat                    : ARRAY[1..8] OF LREAL; (* Predicted output vector y_hat[k] *)
    SS_y_meas                   : ARRAY[1..8] OF LREAL; (* Measured output deviation vector y[k] *)
    SS_e_innov                  : ARRAY[1..8] OF LREAL; (* Luenberger observer innovation y - y_hat *)
    SS_A                        : ARRAY[1..8, 1..8] OF LREAL; (* 8x8 discrete state transition matrix A [-] *)
    SS_B                        : ARRAY[1..8, 1..6] OF LREAL; (* 8x6 discrete input coupling matrix B [-] *)
    SS_C                        : ARRAY[1..8, 1..8] OF LREAL; (* 8x8 output observation matrix C [-] *)
    SS_D                        : ARRAY[1..8, 1..6] OF LREAL; (* 8x6 direct feedthrough matrix D [-] *)
    SS_L                        : ARRAY[1..8, 1..8] OF LREAL; (* 8x8 Luenberger observer gain matrix L [-] *)

    (* --- D. 9-Layer Spiral Mandrel Radial Melt Observer & Gravimetric Reconciliation --- *)
    Spiral_LayerShearRate_s1    : ARRAY[1..9] OF LREAL; (* Annular channel apparent shear rate [1/s] *)
    Spiral_LayerViscosity_Pas   : ARRAY[1..9] OF LREAL; (* Cross-Carreau melt viscosity [Pa*s] *)
    Spiral_LayerShearHeat_W     : ARRAY[1..9] OF LREAL; (* Viscous dissipation power [W] *)
    Spiral_LayerTempEst_C       : ARRAY[1..9] OF LREAL; (* Radial observer melt temperature [deg C] *)
    Spiral_LayerMassEst_kgh     : ARRAY[1..9] OF LREAL; (* Kalman-blended screw+LIW mass flow [kg/h] *)
    Spiral_LayerFracAct_pct     : ARRAY[1..9] OF LREAL; (* Actual individual layer mass fraction [%] *)
    Spiral_LayerThickEst_um     : ARRAY[1..9] OF LREAL; (* Actual individual layer film thickness [um] *)
    Ext_ScrewGain_kg_rev        : ARRAY[1..9] OF LREAL; (* Adaptive screw volumetric drag factor [kg/rev] *)

    (* --- E. Receding-Horizon MPC (N=8) Unrolled Optimization Variables --- *)
    MPC_Q                       : ARRAY[1..8] OF LREAL; (* Diagonal state error penalty weights Q [-] *)
    MPC_R                       : ARRAY[1..6] OF LREAL; (* Diagonal control effort penalty weights R [-] *)
    MPC_S                       : ARRAY[1..6] OF LREAL; (* Diagonal control slew rate penalty weights S [-] *)
    MPC_P                       : ARRAY[1..8] OF LREAL; (* Diagonal terminal cost weights P (DARE approx) [-] *)
    MPC_x_ref                   : ARRAY[1..8] OF LREAL; (* Reference state deviation target (0=nominal) *)
    MPC_u_min                   : ARRAY[1..6] OF LREAL; (* Actuator lower box constraints *)
    MPC_u_max                   : ARRAY[1..6] OF LREAL; (* Actuator upper box constraints *)
    MPC_du_max                  : ARRAY[1..6] OF LREAL; (* Actuator per-step slew rate limits *)
    MPC_u_prev                  : ARRAY[1..6] OF LREAL; (* Previous step applied MPC control vector *)
    MPC_u_hor                   : ARRAY[0..7, 1..6] OF LREAL; (* N=8 unrolled control trajectory u[h,m] *)
    MPC_x_hor                   : ARRAY[0..8, 1..8] OF LREAL; (* N=8 unrolled state trajectory x[h,i] *)
    MPC_lam_hor                 : ARRAY[0..8, 1..8] OF LREAL; (* N=8 unrolled adjoint co-state vector lambda *)
    MPC_grad_u                  : ARRAY[0..7, 1..6] OF LREAL; (* Unrolled cost gradient dJ/du[h,m] *)
    MPC_Cost_J                  : LREAL := 0.0;         (* Evaluated quadratic horizon objective J [-] *)
    MPC_StepAlpha               : LREAL := 0.015;       (* PGD learning rate / step size [-] *)
    MPC_ActiveIter              : INT   := 0;           (* Executed PGD iterations per scan [-] *)

    (* --- F. 128-Zone Segmented Air Ring 2-Sigma Profile Control Variables --- *)
    Prof_AlignedThick_um        : ARRAY[1..128] OF LREAL; (* Oscillation-de-rotated thickness map [um] *)
    Prof_SmoothedThick_um       : ARRAY[1..128] OF LREAL; (* 5-tap circularly smoothed thickness [um] *)
    Prof_Error_um               : ARRAY[1..128] OF LREAL; (* Sector thickness error (mean - sector) [um] *)
    Prof_Integ_pct              : ARRAY[1..128] OF LREAL; (* Per-sector integral accumulator [%] *)
    Prof_RawCmd_pct             : ARRAY[1..128] OF LREAL; (* Unprojected thermal profile command [%] *)
    Prof_MeanRawCmd_pct         : LREAL := 50.0;        (* Mean profile command for zero-sum decoupling [%] *)
    Prof_PhaseOffset_idx        : INT   := 0;           (* Integer sector shift from haul-off angle [-] *)
    Prof_MeanThickness_um       : LREAL := 120.0;       (* Computed 128-sector mean thickness [um] *)
    Prof_Variance_um2           : LREAL := 0.0;         (* Computed circumferential thickness variance [um^2] *)
    Prof_StdDev_um              : LREAL := 0.0;         (* Computed 1-sigma thickness standard deviation [um] *)

    (* --- G. 54-Zone Barrel/Die PID Thermal Controllers & 9-Screw Ratio Controllers --- *)
    Zone_Err_C                  : ARRAY[1..54] OF LREAL; (* Thermal zone temperature error [deg C] *)
    Zone_ErrPrev_C              : ARRAY[1..54] OF LREAL; (* Thermal zone previous error [deg C] *)
    Zone_Integ_pct              : ARRAY[1..54] OF LREAL; (* Thermal zone anti-windup integral [%] *)
    Zone_DerivFilt_Cps          : ARRAY[1..54] OF LREAL; (* Thermal zone filtered derivative [deg C/s] *)
    Zone_InBand                 : ARRAY[1..54] OF BOOL;  (* Thermal zone within +/- 2.5 deg C soak band [-] *)
    AllZones_SoakReady          : BOOL  := FALSE;       (* All 54 zones soaked & ready for extrusion [-] *)
    SoakTimer_s                 : LREAL := 0.0;         (* Heat-soak dwell timer [s] *)
    Ext_RatioInteg_rpm          : ARRAY[1..9] OF LREAL; (* Extruder gravimetric trim integral [rpm] *)
    Ext_RampSpeed_rpm           : ARRAY[1..9] OF LREAL; (* Rate-limited screw speed ramp state [rpm] *)
    HaulOff_OscDir              : INT   := 1;           (* Reversing haul-off direction (+1=CW, -1=CCW) [-] *)
    HaulOff_OscDwellTmr_s       : LREAL := 0.0;         (* Turnaround dwell timer [s] *)
    HaulOff_RampSpeed_mpm       : LREAL := 0.0;         (* Rate-limited haul-off speed [m/min] *)

    (* --- H. 17-State PackML FSM & Sub-Sequencer Variables --- *)
    PackML_StatePrev            : INT   := 2;           (* Previous scan PackML state [-] *)
    PackML_StartupPhase         : INT   := 0;           (* Bubble string-up & inflation sub-step (0..5) [-] *)
    PackML_SubStepTmr_s         : LREAL := 0.0;         (* Sub-step verification dwell timer [s] *)
    PackML_StopRampTmr_s        : LREAL := 0.0;         (* Controlled ramp-down timer [s] *)
    PackML_CmdStart_Prev        : BOOL  := FALSE;       (* Rising-edge detector for Start [-] *)
    PackML_CmdReset_Prev        : BOOL  := FALSE;       (* Rising-edge detector for Reset [-] *)
    PackML_CmdRoll_Prev         : BOOL  := FALSE;       (* Rising-edge detector for Roll Changeover [-] *)

    (* --- I. ANSI/ISA-18.2 48-Channel Alarm Matrix Internal Structures --- *)
    (* Channels 1..48 cover Die Pressure, 9 Extruder Melt Temp/Press, 9 LIW Flow, IBC, Gauge, Tension, Screens *)
    Alm_Active                  : ARRAY[1..48] OF BOOL; (* Current debounced alarm active state [-] *)
    Alm_Latched                 : ARRAY[1..48] OF BOOL; (* Operator-latched alarm flag [-] *)
    Alm_Acked                   : ARRAY[1..48] OF BOOL; (* Operator-acknowledged flag [-] *)
    Alm_Shelved                 : ARRAY[1..48] OF BOOL; (* Temporarily shelved per ISA-18.2 [-] *)
    Alm_Priority                : ARRAY[1..48] OF INT;  (* 1=Diagnostic, 2=Low, 3=High, 4=Critical [-] *)
    Alm_OnTmr_s                 : ARRAY[1..48] OF LREAL; (* On-delay debounce accumulator [s] *)
    Alm_OffTmr_s                : ARRAY[1..48] OF LREAL; (* Off-delay / hysteresis clear accumulator [s] *)
    Alm_ShelveTmr_s             : ARRAY[1..48] OF LREAL; (* 1800s max shelving countdown timer [s] *)
    Alm_Escalated               : ARRAY[1..48] OF BOOL; (* Unacknowledged >120s priority escalation flag [-] *)
    Alm_UnackTmr_s              : ARRAY[1..48] OF LREAL; (* Time since alarm onset without ack [s] *)

    (* --- J. Safety Instrumented System (SIS) Cat 4 / PL e Internal State --- *)
    SIS_EStop_DiscrepTmr_s      : LREAL := 0.0;         (* Dual-channel E-Stop discrepancy timer [s] *)
    SIS_DiePress_DiscrepTmr_s   : LREAL := 0.0;         (* Dual-channel Die Overpress discrepancy timer [s] *)
    SIS_NipDoor_DiscrepTmr_s    : LREAL := 0.0;         (* Dual-channel Nip Gate discrepancy timer [s] *)
    SIS_ThermRun_DiscrepTmr_s   : LREAL := 0.0;         (* Dual-channel Thermal Runaway discrepancy timer [s] *)
    SIS_EDM_FaultTmr_s          : LREAL := 0.0;         (* Contactor EDM feedback verification timer [s] *)
    SIS_Latch_EStop             : BOOL  := FALSE;       (* Latched E-Stop trip [-] *)
    SIS_Latch_DieOverPress      : BOOL  := FALSE;       (* Latched Die Overpressure trip [-] *)
    SIS_Latch_NipGuard          : BOOL  := FALSE;       (* Latched Nip Guard Door trip [-] *)
    SIS_Latch_ThermRunaway      : BOOL  := FALSE;       (* Latched Thermal Runaway trip [-] *)
    SIS_Latch_Discrepancy       : BOOL  := FALSE;       (* Latched Cat 4 Dual-Channel Discrepancy trip [-] *)
    SIS_Latch_EDMFault          : BOOL  := FALSE;       (* Latched Contactor Welded / EDM Fault trip [-] *)
    SIS_ResetPB_Prev            : BOOL  := FALSE;       (* Rising-edge detector for safety reset [-] *)

    (* --- K. 50-Roll Rolling SPC Capability Buffer & Energy Accumulators --- *)
    SPC_RollMeanBuf_um          : ARRAY[1..50] OF LREAL; (* Circular buffer of last 50 roll mean gauges [um] *)
    SPC_RollStdBuf_um           : ARRAY[1..50] OF LREAL; (* Circular buffer of last 50 roll std devs [um] *)
    SPC_WriteIdx                : INT   := 1;           (* Circular buffer write pointer (1..50) [-] *)
    SPC_ValidCount              : INT   := 0;           (* Number of populated rolls in buffer (0..50) [-] *)
    SPC_CurrRollSum_um          : LREAL := 0.0;         (* Active roll gauge sample sum [um] *)
    SPC_CurrRollSumSq_um2       : LREAL := 0.0;         (* Active roll gauge sample sum of squares [um^2] *)
    SPC_CurrRollSamples         : UDINT := 0;           (* Active roll scanner sample count [-] *)
    TotalElectricalPower_kW     : LREAL := 0.0;         (* Instantaneous line power draw (drives+heaters+blowers) [kW] *)
END_VAR

(* =================================================================================================== *)
(* PHASE 0: DETERMINISTIC SCAN-PERIOD CLAMPING & FIRST-SCAN CYBER-PHYSICAL MATRIX INITIALIZATION        *)
(* =================================================================================================== *)
IF ScanTime_s < 0.001 THEN
    dt_s := 0.001;
ELSIF ScanTime_s > 0.250 THEN
    dt_s := 0.250;
ELSE
    dt_s := ScanTime_s;
END_IF;

IF NOT InitDone THEN
    (* Initialize 8x8 State Transition Matrix A (Ts = 20 ms discrete blown-film bubble & die dynamics) *)
    (* States: 1=MassFlow[kg/h], 2=DiePress[bar], 3=IBCPress[Pa], 4=BubbleDia[mm], 5=FrostLine[mm], 6=Gauge[um], 7=EVOHTemp[deg C], 8=WebTension[N] *)
    SS_A[1,1] := 0.942000;
    SS_A[1,2] := -0.018500;
    SS_A[1,3] := 0.000000;
    SS_A[1,4] := 0.000000;
    SS_A[1,5] := 0.000000;
    SS_A[1,6] := 0.000000;
    SS_A[1,7] := 0.012000;
    SS_A[1,8] := 0.000000;
    SS_A[2,1] := 0.084000;
    SS_A[2,2] := 0.915000;
    SS_A[2,3] := 0.000000;
    SS_A[2,4] := 0.000000;
    SS_A[2,5] := 0.000000;
    SS_A[2,6] := 0.000000;
    SS_A[2,7] := -0.045000;
    SS_A[2,8] := 0.000000;
    SS_A[3,1] := 0.001200;
    SS_A[3,2] := 0.000000;
    SS_A[3,3] := 0.886000;
    SS_A[3,4] := -0.032000;
    SS_A[3,5] := -0.004500;
    SS_A[3,6] := 0.000000;
    SS_A[3,7] := 0.000000;
    SS_A[3,8] := 0.000000;
    SS_A[4,1] := 0.006500;
    SS_A[4,2] := 0.000000;
    SS_A[4,3] := 0.041000;
    SS_A[4,4] := 0.958000;
    SS_A[4,5] := -0.011000;
    SS_A[4,6] := 0.000000;
    SS_A[4,7] := -0.008000;
    SS_A[4,8] := -0.009500;
    SS_A[5,1] := 0.018000;
    SS_A[5,2] := 0.000000;
    SS_A[5,3] := -0.005500;
    SS_A[5,4] := 0.014000;
    SS_A[5,5] := 0.964000;
    SS_A[5,6] := 0.000000;
    SS_A[5,7] := 0.032000;
    SS_A[5,8] := 0.000000;
    SS_A[6,1] := 0.014500;
    SS_A[6,2] := 0.003000;
    SS_A[6,3] := -0.002200;
    SS_A[6,4] := -0.019500;
    SS_A[6,5] := 0.002800;
    SS_A[6,6] := 0.938000;
    SS_A[6,7] := 0.001500;
    SS_A[6,8] := -0.004200;
    SS_A[7,1] := 0.009500;
    SS_A[7,2] := 0.004200;
    SS_A[7,3] := 0.000000;
    SS_A[7,4] := 0.000000;
    SS_A[7,5] := 0.000000;
    SS_A[7,6] := 0.000000;
    SS_A[7,7] := 0.981000;
    SS_A[7,8] := 0.000000;
    SS_A[8,1] := 0.004000;
    SS_A[8,2] := 0.000000;
    SS_A[8,3] := 0.012500;
    SS_A[8,4] := 0.018000;
    SS_A[8,5] := -0.006000;
    SS_A[8,6] := 0.008500;
    SS_A[8,7] := -0.003000;
    SS_A[8,8] := 0.892000;

    (* Initialize 8x6 Input Coupling Matrix B *)
    (* Inputs: u1=ScrewSpeedTrim[rpm], u2=IBCFlowDiff[m3/h], u3=AirRingBlower[%], u4=HaulOffSpeedTrim[m/min], u5=DieTempTrim[deg C], u6=NipForceTrim[N] *)
    SS_B[1,1] := 0.620000;
    SS_B[1,2] := 0.000000;
    SS_B[1,3] := 0.000000;
    SS_B[1,4] := 0.000000;
    SS_B[1,5] := 0.015000;
    SS_B[1,6] := 0.000000;
    SS_B[2,1] := 0.185000;
    SS_B[2,2] := 0.000000;
    SS_B[2,3] := 0.000000;
    SS_B[2,4] := 0.000000;
    SS_B[2,5] := -0.062000;
    SS_B[2,6] := 0.000000;
    SS_B[3,1] := 0.000000;
    SS_B[3,2] := 0.485000;
    SS_B[3,3] := -0.042000;
    SS_B[3,4] := 0.000000;
    SS_B[3,5] := 0.000000;
    SS_B[3,6] := 0.000000;
    SS_B[4,1] := 0.004000;
    SS_B[4,2] := 0.145000;
    SS_B[4,3] := -0.068000;
    SS_B[4,4] := -0.082000;
    SS_B[4,5] := -0.011000;
    SS_B[4,6] := -0.001500;
    SS_B[5,1] := 0.048000;
    SS_B[5,2] := -0.015000;
    SS_B[5,3] := -0.340000;
    SS_B[5,4] := 0.195000;
    SS_B[5,5] := 0.085000;
    SS_B[5,6] := 0.000000;
    SS_B[6,1] := 0.082000;
    SS_B[6,2] := -0.012000;
    SS_B[6,3] := 0.008500;
    SS_B[6,4] := -0.165000;
    SS_B[6,5] := -0.004000;
    SS_B[6,6] := -0.000800;
    SS_B[7,1] := 0.028000;
    SS_B[7,2] := 0.000000;
    SS_B[7,3] := -0.003500;
    SS_B[7,4] := 0.000000;
    SS_B[7,5] := 0.125000;
    SS_B[7,6] := 0.000000;
    SS_B[8,1] := 0.011000;
    SS_B[8,2] := 0.024000;
    SS_B[8,3] := 0.018000;
    SS_B[8,4] := 0.420000;
    SS_B[8,5] := -0.008000;
    SS_B[8,6] := 0.032000;

    (* Initialize 8x8 Output Matrix C and 8x6 Direct Feedthrough Matrix D *)
    SS_C[1,1] := 1.000000;
    SS_C[1,2] := 0.000000;
    SS_C[1,3] := 0.000000;
    SS_C[1,4] := 0.000000;
    SS_C[1,5] := 0.000000;
    SS_C[1,6] := 0.000000;
    SS_C[1,7] := 0.000000;
    SS_C[1,8] := 0.000000;
    SS_C[2,1] := 0.000000;
    SS_C[2,2] := 1.000000;
    SS_C[2,3] := 0.000000;
    SS_C[2,4] := 0.000000;
    SS_C[2,5] := 0.000000;
    SS_C[2,6] := 0.000000;
    SS_C[2,7] := 0.000000;
    SS_C[2,8] := 0.000000;
    SS_C[3,1] := 0.000000;
    SS_C[3,2] := 0.000000;
    SS_C[3,3] := 1.000000;
    SS_C[3,4] := 0.000000;
    SS_C[3,5] := 0.000000;
    SS_C[3,6] := 0.000000;
    SS_C[3,7] := 0.000000;
    SS_C[3,8] := 0.000000;
    SS_C[4,1] := 0.000000;
    SS_C[4,2] := 0.000000;
    SS_C[4,3] := 0.000000;
    SS_C[4,4] := 1.000000;
    SS_C[4,5] := 0.000000;
    SS_C[4,6] := 0.000000;
    SS_C[4,7] := 0.000000;
    SS_C[4,8] := 0.000000;
    SS_C[5,1] := 0.000000;
    SS_C[5,2] := 0.000000;
    SS_C[5,3] := 0.000000;
    SS_C[5,4] := 0.000000;
    SS_C[5,5] := 1.000000;
    SS_C[5,6] := 0.000000;
    SS_C[5,7] := 0.000000;
    SS_C[5,8] := 0.000000;
    SS_C[6,1] := 0.000000;
    SS_C[6,2] := 0.000000;
    SS_C[6,3] := 0.000000;
    SS_C[6,4] := 0.015000;
    SS_C[6,5] := 0.000000;
    SS_C[6,6] := 1.000000;
    SS_C[6,7] := 0.000000;
    SS_C[6,8] := 0.000000;
    SS_C[7,1] := 0.000000;
    SS_C[7,2] := 0.000000;
    SS_C[7,3] := 0.000000;
    SS_C[7,4] := 0.000000;
    SS_C[7,5] := 0.000000;
    SS_C[7,6] := 0.000000;
    SS_C[7,7] := 1.000000;
    SS_C[7,8] := 0.000000;
    SS_C[8,1] := 0.000000;
    SS_C[8,2] := 0.000000;
    SS_C[8,3] := 0.000000;
    SS_C[8,4] := 0.000000;
    SS_C[8,5] := 0.000000;
    SS_C[8,6] := 0.000000;
    SS_C[8,7] := 0.000000;
    SS_C[8,8] := 1.000000;
    SS_D[1,1] := 0.000000;
    SS_D[1,2] := 0.000000;
    SS_D[1,3] := 0.000000;
    SS_D[1,4] := 0.000000;
    SS_D[1,5] := 0.000000;
    SS_D[1,6] := 0.000000;
    SS_D[2,1] := 0.005000;
    SS_D[2,2] := 0.000000;
    SS_D[2,3] := 0.000000;
    SS_D[2,4] := 0.000000;
    SS_D[2,5] := 0.000000;
    SS_D[2,6] := 0.000000;
    SS_D[3,1] := 0.000000;
    SS_D[3,2] := 0.000000;
    SS_D[3,3] := 0.000000;
    SS_D[3,4] := 0.000000;
    SS_D[3,5] := 0.000000;
    SS_D[3,6] := 0.000000;
    SS_D[4,1] := 0.000000;
    SS_D[4,2] := 0.000000;
    SS_D[4,3] := 0.000000;
    SS_D[4,4] := 0.000000;
    SS_D[4,5] := 0.000000;
    SS_D[4,6] := 0.000000;
    SS_D[5,1] := 0.000000;
    SS_D[5,2] := 0.000000;
    SS_D[5,3] := 0.000000;
    SS_D[5,4] := 0.000000;
    SS_D[5,5] := 0.000000;
    SS_D[5,6] := 0.000000;
    SS_D[6,1] := 0.000000;
    SS_D[6,2] := 0.000000;
    SS_D[6,3] := 0.000000;
    SS_D[6,4] := 0.000000;
    SS_D[6,5] := 0.000000;
    SS_D[6,6] := 0.000000;
    SS_D[7,1] := 0.000000;
    SS_D[7,2] := 0.000000;
    SS_D[7,3] := 0.000000;
    SS_D[7,4] := 0.000000;
    SS_D[7,5] := 0.000000;
    SS_D[7,6] := 0.000000;
    SS_D[8,1] := 0.000000;
    SS_D[8,2] := 0.000000;
    SS_D[8,3] := 0.000000;
    SS_D[8,4] := 0.002000;
    SS_D[8,5] := 0.000000;
    SS_D[8,6] := 0.000000;

    (* Initialize 8x8 Luenberger Observer Gain Matrix L (Pole-Placed Fast Convergence) *)
    SS_L[1,1] := 0.280000;
    SS_L[1,2] := 0.042000;
    SS_L[1,3] := 0.000000;
    SS_L[1,4] := 0.000000;
    SS_L[1,5] := 0.000000;
    SS_L[1,6] := 0.018000;
    SS_L[1,7] := 0.004000;
    SS_L[1,8] := 0.000000;
    SS_L[2,1] := 0.035000;
    SS_L[2,2] := 0.340000;
    SS_L[2,3] := 0.000000;
    SS_L[2,4] := 0.000000;
    SS_L[2,5] := 0.000000;
    SS_L[2,6] := 0.000000;
    SS_L[2,7] := -0.012000;
    SS_L[2,8] := 0.000000;
    SS_L[3,1] := 0.000000;
    SS_L[3,2] := 0.000000;
    SS_L[3,3] := 0.380000;
    SS_L[3,4] := -0.025000;
    SS_L[3,5] := 0.000000;
    SS_L[3,6] := 0.000000;
    SS_L[3,7] := 0.000000;
    SS_L[3,8] := 0.000000;
    SS_L[4,1] := 0.002000;
    SS_L[4,2] := 0.000000;
    SS_L[4,3] := 0.028000;
    SS_L[4,4] := 0.310000;
    SS_L[4,5] := -0.008000;
    SS_L[4,6] := -0.015000;
    SS_L[4,7] := 0.000000;
    SS_L[4,8] := -0.004000;
    SS_L[5,1] := 0.008000;
    SS_L[5,2] := 0.000000;
    SS_L[5,3] := 0.000000;
    SS_L[5,4] := 0.012000;
    SS_L[5,5] := 0.290000;
    SS_L[5,6] := 0.000000;
    SS_L[5,7] := 0.015000;
    SS_L[5,8] := 0.000000;
    SS_L[6,1] := 0.015000;
    SS_L[6,2] := 0.004000;
    SS_L[6,3] := 0.000000;
    SS_L[6,4] := -0.018000;
    SS_L[6,5] := 0.005000;
    SS_L[6,6] := 0.360000;
    SS_L[6,7] := 0.000000;
    SS_L[6,8] := 0.000000;
    SS_L[7,1] := 0.005000;
    SS_L[7,2] := 0.008000;
    SS_L[7,3] := 0.000000;
    SS_L[7,4] := 0.000000;
    SS_L[7,5] := 0.000000;
    SS_L[7,6] := 0.000000;
    SS_L[7,7] := 0.240000;
    SS_L[7,8] := 0.000000;
    SS_L[8,1] := 0.000000;
    SS_L[8,2] := 0.000000;
    SS_L[8,3] := 0.006000;
    SS_L[8,4] := 0.009000;
    SS_L[8,5] := 0.000000;
    SS_L[8,6] := 0.004000;
    SS_L[8,7] := 0.000000;
    SS_L[8,8] := 0.330000;

    (* Initialize MPC Quadratic Cost Weights Q, R, S, Terminal P & Constraints *)
    MPC_Q[1] := 1.8000;
    MPC_P[1] := 3.6000;
    MPC_x_ref[1] := 0.0;
    SS_x[1] := 0.0;
    MPC_Q[2] := 0.6500;
    MPC_P[2] := 1.3000;
    MPC_x_ref[2] := 0.0;
    SS_x[2] := 0.0;
    MPC_Q[3] := 2.4000;
    MPC_P[3] := 4.8000;
    MPC_x_ref[3] := 0.0;
    SS_x[3] := 0.0;
    MPC_Q[4] := 6.5000;
    MPC_P[4] := 14.0000;
    MPC_x_ref[4] := 0.0;
    SS_x[4] := 0.0;
    MPC_Q[5] := 1.2000;
    MPC_P[5] := 2.5000;
    MPC_x_ref[5] := 0.0;
    SS_x[5] := 0.0;
    MPC_Q[6] := 18.5000;
    MPC_P[6] := 38.0000;
    MPC_x_ref[6] := 0.0;
    SS_x[6] := 0.0;
    MPC_Q[7] := 8.2000;
    MPC_P[7] := 16.5000;
    MPC_x_ref[7] := 0.0;
    SS_x[7] := 0.0;
    MPC_Q[8] := 1.4000;
    MPC_P[8] := 2.8000;
    MPC_x_ref[8] := 0.0;
    SS_x[8] := 0.0;
    MPC_R[1] := 0.8500;
    MPC_S[1] := 3.2000;
    MPC_u_min[1] := -8.0000;
    MPC_u_max[1] := 8.0000;
    MPC_du_max[1] := 0.3500;
    MPC_u_prev[1] := 0.0;
    SS_u[1] := 0.0;
    MPC_R[2] := 0.5500;
    MPC_S[2] := 2.1000;
    MPC_u_min[2] := -45.0000;
    MPC_u_max[2] := 45.0000;
    MPC_du_max[2] := 2.5000;
    MPC_u_prev[2] := 0.0;
    SS_u[2] := 0.0;
    MPC_R[3] := 0.4000;
    MPC_S[3] := 1.8000;
    MPC_u_min[3] := -20.0000;
    MPC_u_max[3] := 20.0000;
    MPC_du_max[3] := 1.2000;
    MPC_u_prev[3] := 0.0;
    SS_u[3] := 0.0;
    MPC_R[4] := 1.1500;
    MPC_S[4] := 4.5000;
    MPC_u_min[4] := -5.0000;
    MPC_u_max[4] := 5.0000;
    MPC_du_max[4] := 0.2500;
    MPC_u_prev[4] := 0.0;
    SS_u[4] := 0.0;
    MPC_R[5] := 1.6000;
    MPC_S[5] := 5.2000;
    MPC_u_min[5] := -6.0000;
    MPC_u_max[5] := 6.0000;
    MPC_du_max[5] := 0.2000;
    MPC_u_prev[5] := 0.0;
    SS_u[5] := 0.0;
    MPC_R[6] := 0.3500;
    MPC_S[6] := 1.1000;
    MPC_u_min[6] := -400.0000;
    MPC_u_max[6] := 400.0000;
    MPC_du_max[6] := 25.0000;
    MPC_u_prev[6] := 0.0;
    SS_u[6] := 0.0;

    FOR i := 1 TO 9 DO
        Ext_ScrewGain_kg_rev[i] := 1.45;
        Spiral_LayerTempEst_C[i] := 215.0;
        Ext_RatioInteg_rpm[i] := 0.0;
        Ext_RampSpeed_rpm[i] := 0.0;
    END_FOR;

    FOR i := 1 TO 128 DO
        Prof_Integ_pct[i] := 50.0;
        AirRing_SegHeater_Cmd[i] := 50.0;
        Prof_AlignedThick_um[i] := Target_TotalGauge_um;
        Prof_SmoothedThick_um[i] := Target_TotalGauge_um;
    END_FOR;

    FOR i := 1 TO 48 DO
        Alm_Active[i] := FALSE;
        Alm_Latched[i] := FALSE;
        Alm_Acked[i] := TRUE;
        Alm_Shelved[i] := FALSE;
        Alm_OnTmr_s[i] := 0.0;
        Alm_OffTmr_s[i] := 0.0;
        Alm_ShelveTmr_s[i] := 0.0;
        Alm_UnackTmr_s[i] := 0.0;
        Alm_Escalated[i] := FALSE;
        IF i <= 16 THEN
            Alm_Priority[i] := 4; (* Critical ISA-18.2 Priority *)
        ELSIF i <= 32 THEN
            Alm_Priority[i] := 3; (* High ISA-18.2 Priority *)
        ELSIF i <= 42 THEN
            Alm_Priority[i] := 2; (* Medium ISA-18.2 Priority *)
        ELSE
            Alm_Priority[i] := 1; (* Low / Diagnostic ISA-18.2 Priority *)
        END_IF;
    END_FOR;

    FOR i := 1 TO 50 DO
        SPC_RollMeanBuf_um[i] := Target_TotalGauge_um;
        SPC_RollStdBuf_um[i] := 1.2;
    END_FOR;
    InitDone := TRUE;
END_IF;

(* =================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* =================================================================================================== *)
(* --- 1.1 Triad 1: 9-Layer Main Die Manifold Melt Pressure [bar] --- *)
(* Step 1: Hardware Fault & Physical Out-of-Range Validation [bar] *)
TMR_DiePress_ChValid[1] := (NOT TMR_DiePress_ChA_Fault) AND (TMR_DiePress_ChA_bar >= -5.0) AND (TMR_DiePress_ChA_bar <= 700.0);
TMR_DiePress_ChValid[2] := (NOT TMR_DiePress_ChB_Fault) AND (TMR_DiePress_ChB_bar >= -5.0) AND (TMR_DiePress_ChB_bar <= 700.0);
TMR_DiePress_ChValid[3] := (NOT TMR_DiePress_ChC_Fault) AND (TMR_DiePress_ChC_bar >= -5.0) AND (TMR_DiePress_ChC_bar <= 700.0);

(* Step 2: Pair-Wise Discrepancy Detection with Deterministic Debounce Timers *)
IF TMR_DiePress_ChValid[1] AND TMR_DiePress_ChValid[2] THEN
    IF ABS(TMR_DiePress_ChA_bar - TMR_DiePress_ChB_bar) > 12.0 THEN
        TMR_DiePress_DiscTmr_AB := TMR_DiePress_DiscTmr_AB + dt_s;
    ELSE
        TMR_DiePress_DiscTmr_AB := MAX(0.0, TMR_DiePress_DiscTmr_AB - (2.0 * dt_s));
    END_IF;
ELSE
    TMR_DiePress_DiscTmr_AB := 0.0;
END_IF;

IF TMR_DiePress_ChValid[2] AND TMR_DiePress_ChValid[3] THEN
    IF ABS(TMR_DiePress_ChB_bar - TMR_DiePress_ChC_bar) > 12.0 THEN
        TMR_DiePress_DiscTmr_BC := TMR_DiePress_DiscTmr_BC + dt_s;
    ELSE
        TMR_DiePress_DiscTmr_BC := MAX(0.0, TMR_DiePress_DiscTmr_BC - (2.0 * dt_s));
    END_IF;
ELSE
    TMR_DiePress_DiscTmr_BC := 0.0;
END_IF;

IF TMR_DiePress_ChValid[1] AND TMR_DiePress_ChValid[3] THEN
    IF ABS(TMR_DiePress_ChA_bar - TMR_DiePress_ChC_bar) > 12.0 THEN
        TMR_DiePress_DiscTmr_AC := TMR_DiePress_DiscTmr_AC + dt_s;
    ELSE
        TMR_DiePress_DiscTmr_AC := MAX(0.0, TMR_DiePress_DiscTmr_AC - (2.0 * dt_s));
    END_IF;
ELSE
    TMR_DiePress_DiscTmr_AC := 0.0;
END_IF;

(* Step 3: Isolate Single-Outlier Channel via Pair-Wise Discrepancy Intersection *)
IF (TMR_DiePress_DiscTmr_AB >= 0.50) AND (TMR_DiePress_DiscTmr_AC >= 0.50) AND (TMR_DiePress_DiscTmr_BC < 0.50) THEN
    TMR_DiePress_ChDiscrep[1] := TRUE;
    TMR_DiePress_ChValid[1] := FALSE;
ELSIF (TMR_DiePress_DiscTmr_AB >= 0.50) AND (TMR_DiePress_DiscTmr_BC >= 0.50) AND (TMR_DiePress_DiscTmr_AC < 0.50) THEN
    TMR_DiePress_ChDiscrep[2] := TRUE;
    TMR_DiePress_ChValid[2] := FALSE;
ELSIF (TMR_DiePress_DiscTmr_AC >= 0.50) AND (TMR_DiePress_DiscTmr_BC >= 0.50) AND (TMR_DiePress_DiscTmr_AB < 0.50) THEN
    TMR_DiePress_ChDiscrep[3] := TRUE;
    TMR_DiePress_ChValid[3] := FALSE;
ELSE
    IF (TMR_DiePress_DiscTmr_AB < 0.05) AND (TMR_DiePress_DiscTmr_BC < 0.05) AND (TMR_DiePress_DiscTmr_AC < 0.05) THEN
        TMR_DiePress_ChDiscrep[1] := FALSE;
        TMR_DiePress_ChDiscrep[2] := FALSE;
        TMR_DiePress_ChDiscrep[3] := FALSE;
    END_IF;
END_IF;

(* Step 4: Bumpless 2oo3 -> 2oo2 -> 1oo1 Voting & Median Selection *)
IF TMR_DiePress_ChValid[1] AND TMR_DiePress_ChValid[2] AND TMR_DiePress_ChValid[3] THEN
    (* Full 2oo3 Healthy: Select Exact Median Value *)
    TMR_DiePress_Mode := 3;
    TMR_DiePress_DegradedAlarm := FALSE;
    TMR_DiePress_AllFailAlarm := FALSE;
    IF (TMR_DiePress_ChA_bar >= TMR_DiePress_ChB_bar AND TMR_DiePress_ChA_bar <= TMR_DiePress_ChC_bar) OR (TMR_DiePress_ChA_bar >= TMR_DiePress_ChC_bar AND TMR_DiePress_ChA_bar <= TMR_DiePress_ChB_bar) THEN
        Voted_DiePress_bar := TMR_DiePress_ChA_bar;
    ELSIF (TMR_DiePress_ChB_bar >= TMR_DiePress_ChA_bar AND TMR_DiePress_ChB_bar <= TMR_DiePress_ChC_bar) OR (TMR_DiePress_ChB_bar >= TMR_DiePress_ChC_bar AND TMR_DiePress_ChB_bar <= TMR_DiePress_ChA_bar) THEN
        Voted_DiePress_bar := TMR_DiePress_ChB_bar;
    ELSE
        Voted_DiePress_bar := TMR_DiePress_ChC_bar;
    END_IF;
    TMR_DiePress_BumplessBias := 0.0;
    TMR_DiePress_LastGood := Voted_DiePress_bar;
ELSIF TMR_DiePress_ChValid[1] AND TMR_DiePress_ChValid[2] THEN
    (* Degraded 2oo2: Channels A & B Active with Bumpless Bias Decay *)
    IF TMR_DiePress_Mode = 3 THEN
        TMR_DiePress_BumplessBias := TMR_DiePress_LastGood - (0.5 * (TMR_DiePress_ChA_bar + TMR_DiePress_ChB_bar));
    END_IF;
    TMR_DiePress_Mode := 2;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := FALSE;
    TMR_DiePress_BumplessBias := TMR_DiePress_BumplessBias * EXP(-dt_s / 5.0);
    Voted_DiePress_bar := (0.5 * (TMR_DiePress_ChA_bar + TMR_DiePress_ChB_bar)) + TMR_DiePress_BumplessBias;
    TMR_DiePress_LastGood := Voted_DiePress_bar;
ELSIF TMR_DiePress_ChValid[2] AND TMR_DiePress_ChValid[3] THEN
    (* Degraded 2oo2: Channels B & C Active with Bumpless Bias Decay *)
    IF TMR_DiePress_Mode = 3 THEN
        TMR_DiePress_BumplessBias := TMR_DiePress_LastGood - (0.5 * (TMR_DiePress_ChB_bar + TMR_DiePress_ChC_bar));
    END_IF;
    TMR_DiePress_Mode := 2;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := FALSE;
    TMR_DiePress_BumplessBias := TMR_DiePress_BumplessBias * EXP(-dt_s / 5.0);
    Voted_DiePress_bar := (0.5 * (TMR_DiePress_ChB_bar + TMR_DiePress_ChC_bar)) + TMR_DiePress_BumplessBias;
    TMR_DiePress_LastGood := Voted_DiePress_bar;
ELSIF TMR_DiePress_ChValid[1] AND TMR_DiePress_ChValid[3] THEN
    (* Degraded 2oo2: Channels A & C Active with Bumpless Bias Decay *)
    IF TMR_DiePress_Mode = 3 THEN
        TMR_DiePress_BumplessBias := TMR_DiePress_LastGood - (0.5 * (TMR_DiePress_ChA_bar + TMR_DiePress_ChC_bar));
    END_IF;
    TMR_DiePress_Mode := 2;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := FALSE;
    TMR_DiePress_BumplessBias := TMR_DiePress_BumplessBias * EXP(-dt_s / 5.0);
    Voted_DiePress_bar := (0.5 * (TMR_DiePress_ChA_bar + TMR_DiePress_ChC_bar)) + TMR_DiePress_BumplessBias;
    TMR_DiePress_LastGood := Voted_DiePress_bar;
ELSIF TMR_DiePress_ChValid[1] THEN
    (* Critical 1oo1 Fallback: Channel A Only *)
    IF TMR_DiePress_Mode >= 2 THEN
        TMR_DiePress_BumplessBias := TMR_DiePress_LastGood - TMR_DiePress_ChA_bar;
    END_IF;
    TMR_DiePress_Mode := 1;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := FALSE;
    TMR_DiePress_BumplessBias := TMR_DiePress_BumplessBias * EXP(-dt_s / 8.0);
    Voted_DiePress_bar := TMR_DiePress_ChA_bar + TMR_DiePress_BumplessBias;
    TMR_DiePress_LastGood := Voted_DiePress_bar;
ELSIF TMR_DiePress_ChValid[2] THEN
    (* Critical 1oo1 Fallback: Channel B Only *)
    IF TMR_DiePress_Mode >= 2 THEN
        TMR_DiePress_BumplessBias := TMR_DiePress_LastGood - TMR_DiePress_ChB_bar;
    END_IF;
    TMR_DiePress_Mode := 1;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := FALSE;
    TMR_DiePress_BumplessBias := TMR_DiePress_BumplessBias * EXP(-dt_s / 8.0);
    Voted_DiePress_bar := TMR_DiePress_ChB_bar + TMR_DiePress_BumplessBias;
    TMR_DiePress_LastGood := Voted_DiePress_bar;
ELSIF TMR_DiePress_ChValid[3] THEN
    (* Critical 1oo1 Fallback: Channel C Only *)
    IF TMR_DiePress_Mode >= 2 THEN
        TMR_DiePress_BumplessBias := TMR_DiePress_LastGood - TMR_DiePress_ChC_bar;
    END_IF;
    TMR_DiePress_Mode := 1;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := FALSE;
    TMR_DiePress_BumplessBias := TMR_DiePress_BumplessBias * EXP(-dt_s / 8.0);
    Voted_DiePress_bar := TMR_DiePress_ChC_bar + TMR_DiePress_BumplessBias;
    TMR_DiePress_LastGood := Voted_DiePress_bar;
ELSE
    (* Total Triad Loss: Hold Last Known Good Value & Raise Critical Fault *)
    TMR_DiePress_Mode := 0;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := TRUE;
    Voted_DiePress_bar := TMR_DiePress_LastGood;
END_IF;

(* --- 1.2 Triad 2: Internal Bubble Cooling (IBC) Overpressure [Pa] --- *)
(* Step 1: Hardware Fault & Physical Out-of-Range Validation [Pa] *)
TMR_IBCPress_ChValid[1] := (NOT TMR_IBCPress_ChA_Fault) AND (TMR_IBCPress_ChA_Pa >= -200.0) AND (TMR_IBCPress_ChA_Pa <= 2500.0);
TMR_IBCPress_ChValid[2] := (NOT TMR_IBCPress_ChB_Fault) AND (TMR_IBCPress_ChB_Pa >= -200.0) AND (TMR_IBCPress_ChB_Pa <= 2500.0);
TMR_IBCPress_ChValid[3] := (NOT TMR_IBCPress_ChC_Fault) AND (TMR_IBCPress_ChC_Pa >= -200.0) AND (TMR_IBCPress_ChC_Pa <= 2500.0);

(* Step 2: Pair-Wise Discrepancy Detection with Deterministic Debounce Timers *)
IF TMR_IBCPress_ChValid[1] AND TMR_IBCPress_ChValid[2] THEN
    IF ABS(TMR_IBCPress_ChA_Pa - TMR_IBCPress_ChB_Pa) > 25.0 THEN
        TMR_IBCPress_DiscTmr_AB := TMR_IBCPress_DiscTmr_AB + dt_s;
    ELSE
        TMR_IBCPress_DiscTmr_AB := MAX(0.0, TMR_IBCPress_DiscTmr_AB - (2.0 * dt_s));
    END_IF;
ELSE
    TMR_IBCPress_DiscTmr_AB := 0.0;
END_IF;

IF TMR_IBCPress_ChValid[2] AND TMR_IBCPress_ChValid[3] THEN
    IF ABS(TMR_IBCPress_ChB_Pa - TMR_IBCPress_ChC_Pa) > 25.0 THEN
        TMR_IBCPress_DiscTmr_BC := TMR_IBCPress_DiscTmr_BC + dt_s;
    ELSE
        TMR_IBCPress_DiscTmr_BC := MAX(0.0, TMR_IBCPress_DiscTmr_BC - (2.0 * dt_s));
    END_IF;
ELSE
    TMR_IBCPress_DiscTmr_BC := 0.0;
END_IF;

IF TMR_IBCPress_ChValid[1] AND TMR_IBCPress_ChValid[3] THEN
    IF ABS(TMR_IBCPress_ChA_Pa - TMR_IBCPress_ChC_Pa) > 25.0 THEN
        TMR_IBCPress_DiscTmr_AC := TMR_IBCPress_DiscTmr_AC + dt_s;
    ELSE
        TMR_IBCPress_DiscTmr_AC := MAX(0.0, TMR_IBCPress_DiscTmr_AC - (2.0 * dt_s));
    END_IF;
ELSE
    TMR_IBCPress_DiscTmr_AC := 0.0;
END_IF;

(* Step 3: Isolate Single-Outlier Channel via Pair-Wise Discrepancy Intersection *)
IF (TMR_IBCPress_DiscTmr_AB >= 0.60) AND (TMR_IBCPress_DiscTmr_AC >= 0.60) AND (TMR_IBCPress_DiscTmr_BC < 0.60) THEN
    TMR_IBCPress_ChDiscrep[1] := TRUE;
    TMR_IBCPress_ChValid[1] := FALSE;
ELSIF (TMR_IBCPress_DiscTmr_AB >= 0.60) AND (TMR_IBCPress_DiscTmr_BC >= 0.60) AND (TMR_IBCPress_DiscTmr_AC < 0.60) THEN
    TMR_IBCPress_ChDiscrep[2] := TRUE;
    TMR_IBCPress_ChValid[2] := FALSE;
ELSIF (TMR_IBCPress_DiscTmr_AC >= 0.60) AND (TMR_IBCPress_DiscTmr_BC >= 0.60) AND (TMR_IBCPress_DiscTmr_AB < 0.60) THEN
    TMR_IBCPress_ChDiscrep[3] := TRUE;
    TMR_IBCPress_ChValid[3] := FALSE;
ELSE
    IF (TMR_IBCPress_DiscTmr_AB < 0.05) AND (TMR_IBCPress_DiscTmr_BC < 0.05) AND (TMR_IBCPress_DiscTmr_AC < 0.05) THEN
        TMR_IBCPress_ChDiscrep[1] := FALSE;
        TMR_IBCPress_ChDiscrep[2] := FALSE;
        TMR_IBCPress_ChDiscrep[3] := FALSE;
    END_IF;
END_IF;

(* Step 4: Bumpless 2oo3 -> 2oo2 -> 1oo1 Voting & Median Selection *)
IF TMR_IBCPress_ChValid[1] AND TMR_IBCPress_ChValid[2] AND TMR_IBCPress_ChValid[3] THEN
    (* Full 2oo3 Healthy: Select Exact Median Value *)
    TMR_IBCPress_Mode := 3;
    TMR_IBCPress_DegradedAlarm := FALSE;
    TMR_IBCPress_AllFailAlarm := FALSE;
    IF (TMR_IBCPress_ChA_Pa >= TMR_IBCPress_ChB_Pa AND TMR_IBCPress_ChA_Pa <= TMR_IBCPress_ChC_Pa) OR (TMR_IBCPress_ChA_Pa >= TMR_IBCPress_ChC_Pa AND TMR_IBCPress_ChA_Pa <= TMR_IBCPress_ChB_Pa) THEN
        Voted_IBCPress_Pa := TMR_IBCPress_ChA_Pa;
    ELSIF (TMR_IBCPress_ChB_Pa >= TMR_IBCPress_ChA_Pa AND TMR_IBCPress_ChB_Pa <= TMR_IBCPress_ChC_Pa) OR (TMR_IBCPress_ChB_Pa >= TMR_IBCPress_ChC_Pa AND TMR_IBCPress_ChB_Pa <= TMR_IBCPress_ChA_Pa) THEN
        Voted_IBCPress_Pa := TMR_IBCPress_ChB_Pa;
    ELSE
        Voted_IBCPress_Pa := TMR_IBCPress_ChC_Pa;
    END_IF;
    TMR_IBCPress_BumplessBias := 0.0;
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
ELSIF TMR_IBCPress_ChValid[1] AND TMR_IBCPress_ChValid[2] THEN
    (* Degraded 2oo2: Channels A & B Active with Bumpless Bias Decay *)
    IF TMR_IBCPress_Mode = 3 THEN
        TMR_IBCPress_BumplessBias := TMR_IBCPress_LastGood - (0.5 * (TMR_IBCPress_ChA_Pa + TMR_IBCPress_ChB_Pa));
    END_IF;
    TMR_IBCPress_Mode := 2;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := FALSE;
    TMR_IBCPress_BumplessBias := TMR_IBCPress_BumplessBias * EXP(-dt_s / 5.0);
    Voted_IBCPress_Pa := (0.5 * (TMR_IBCPress_ChA_Pa + TMR_IBCPress_ChB_Pa)) + TMR_IBCPress_BumplessBias;
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
ELSIF TMR_IBCPress_ChValid[2] AND TMR_IBCPress_ChValid[3] THEN
    (* Degraded 2oo2: Channels B & C Active with Bumpless Bias Decay *)
    IF TMR_IBCPress_Mode = 3 THEN
        TMR_IBCPress_BumplessBias := TMR_IBCPress_LastGood - (0.5 * (TMR_IBCPress_ChB_Pa + TMR_IBCPress_ChC_Pa));
    END_IF;
    TMR_IBCPress_Mode := 2;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := FALSE;
    TMR_IBCPress_BumplessBias := TMR_IBCPress_BumplessBias * EXP(-dt_s / 5.0);
    Voted_IBCPress_Pa := (0.5 * (TMR_IBCPress_ChB_Pa + TMR_IBCPress_ChC_Pa)) + TMR_IBCPress_BumplessBias;
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
ELSIF TMR_IBCPress_ChValid[1] AND TMR_IBCPress_ChValid[3] THEN
    (* Degraded 2oo2: Channels A & C Active with Bumpless Bias Decay *)
    IF TMR_IBCPress_Mode = 3 THEN
        TMR_IBCPress_BumplessBias := TMR_IBCPress_LastGood - (0.5 * (TMR_IBCPress_ChA_Pa + TMR_IBCPress_ChC_Pa));
    END_IF;
    TMR_IBCPress_Mode := 2;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := FALSE;
    TMR_IBCPress_BumplessBias := TMR_IBCPress_BumplessBias * EXP(-dt_s / 5.0);
    Voted_IBCPress_Pa := (0.5 * (TMR_IBCPress_ChA_Pa + TMR_IBCPress_ChC_Pa)) + TMR_IBCPress_BumplessBias;
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
ELSIF TMR_IBCPress_ChValid[1] THEN
    (* Critical 1oo1 Fallback: Channel A Only *)
    IF TMR_IBCPress_Mode >= 2 THEN
        TMR_IBCPress_BumplessBias := TMR_IBCPress_LastGood - TMR_IBCPress_ChA_Pa;
    END_IF;
    TMR_IBCPress_Mode := 1;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := FALSE;
    TMR_IBCPress_BumplessBias := TMR_IBCPress_BumplessBias * EXP(-dt_s / 8.0);
    Voted_IBCPress_Pa := TMR_IBCPress_ChA_Pa + TMR_IBCPress_BumplessBias;
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
ELSIF TMR_IBCPress_ChValid[2] THEN
    (* Critical 1oo1 Fallback: Channel B Only *)
    IF TMR_IBCPress_Mode >= 2 THEN
        TMR_IBCPress_BumplessBias := TMR_IBCPress_LastGood - TMR_IBCPress_ChB_Pa;
    END_IF;
    TMR_IBCPress_Mode := 1;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := FALSE;
    TMR_IBCPress_BumplessBias := TMR_IBCPress_BumplessBias * EXP(-dt_s / 8.0);
    Voted_IBCPress_Pa := TMR_IBCPress_ChB_Pa + TMR_IBCPress_BumplessBias;
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
ELSIF TMR_IBCPress_ChValid[3] THEN
    (* Critical 1oo1 Fallback: Channel C Only *)
    IF TMR_IBCPress_Mode >= 2 THEN
        TMR_IBCPress_BumplessBias := TMR_IBCPress_LastGood - TMR_IBCPress_ChC_Pa;
    END_IF;
    TMR_IBCPress_Mode := 1;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := FALSE;
    TMR_IBCPress_BumplessBias := TMR_IBCPress_BumplessBias * EXP(-dt_s / 8.0);
    Voted_IBCPress_Pa := TMR_IBCPress_ChC_Pa + TMR_IBCPress_BumplessBias;
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
ELSE
    (* Total Triad Loss: Hold Last Known Good Value & Raise Critical Fault *)
    TMR_IBCPress_Mode := 0;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := TRUE;
    Voted_IBCPress_Pa := TMR_IBCPress_LastGood;
END_IF;

(* --- 1.3 Triad 3: Primary Haul-Off Nip Roll Line Velocity [m/min] --- *)
(* Step 1: Hardware Fault & Physical Out-of-Range Validation [m/min] *)
TMR_LineSpeed_ChValid[1] := (NOT TMR_LineSpeed_ChA_Fault) AND (TMR_LineSpeed_ChA_mpm >= -1.0) AND (TMR_LineSpeed_ChA_mpm <= 220.0);
TMR_LineSpeed_ChValid[2] := (NOT TMR_LineSpeed_ChB_Fault) AND (TMR_LineSpeed_ChB_mpm >= -1.0) AND (TMR_LineSpeed_ChB_mpm <= 220.0);
TMR_LineSpeed_ChValid[3] := (NOT TMR_LineSpeed_ChC_Fault) AND (TMR_LineSpeed_ChC_mpm >= -1.0) AND (TMR_LineSpeed_ChC_mpm <= 220.0);

(* Step 2: Pair-Wise Discrepancy Detection with Deterministic Debounce Timers *)
IF TMR_LineSpeed_ChValid[1] AND TMR_LineSpeed_ChValid[2] THEN
    IF ABS(TMR_LineSpeed_ChA_mpm - TMR_LineSpeed_ChB_mpm) > 0.80 THEN
        TMR_LineSpeed_DiscTmr_AB := TMR_LineSpeed_DiscTmr_AB + dt_s;
    ELSE
        TMR_LineSpeed_DiscTmr_AB := MAX(0.0, TMR_LineSpeed_DiscTmr_AB - (2.0 * dt_s));
    END_IF;
ELSE
    TMR_LineSpeed_DiscTmr_AB := 0.0;
END_IF;

IF TMR_LineSpeed_ChValid[2] AND TMR_LineSpeed_ChValid[3] THEN
    IF ABS(TMR_LineSpeed_ChB_mpm - TMR_LineSpeed_ChC_mpm) > 0.80 THEN
        TMR_LineSpeed_DiscTmr_BC := TMR_LineSpeed_DiscTmr_BC + dt_s;
    ELSE
        TMR_LineSpeed_DiscTmr_BC := MAX(0.0, TMR_LineSpeed_DiscTmr_BC - (2.0 * dt_s));
    END_IF;
ELSE
    TMR_LineSpeed_DiscTmr_BC := 0.0;
END_IF;

IF TMR_LineSpeed_ChValid[1] AND TMR_LineSpeed_ChValid[3] THEN
    IF ABS(TMR_LineSpeed_ChA_mpm - TMR_LineSpeed_ChC_mpm) > 0.80 THEN
        TMR_LineSpeed_DiscTmr_AC := TMR_LineSpeed_DiscTmr_AC + dt_s;
    ELSE
        TMR_LineSpeed_DiscTmr_AC := MAX(0.0, TMR_LineSpeed_DiscTmr_AC - (2.0 * dt_s));
    END_IF;
ELSE
    TMR_LineSpeed_DiscTmr_AC := 0.0;
END_IF;

(* Step 3: Isolate Single-Outlier Channel via Pair-Wise Discrepancy Intersection *)
IF (TMR_LineSpeed_DiscTmr_AB >= 0.35) AND (TMR_LineSpeed_DiscTmr_AC >= 0.35) AND (TMR_LineSpeed_DiscTmr_BC < 0.35) THEN
    TMR_LineSpeed_ChDiscrep[1] := TRUE;
    TMR_LineSpeed_ChValid[1] := FALSE;
ELSIF (TMR_LineSpeed_DiscTmr_AB >= 0.35) AND (TMR_LineSpeed_DiscTmr_BC >= 0.35) AND (TMR_LineSpeed_DiscTmr_AC < 0.35) THEN
    TMR_LineSpeed_ChDiscrep[2] := TRUE;
    TMR_LineSpeed_ChValid[2] := FALSE;
ELSIF (TMR_LineSpeed_DiscTmr_AC >= 0.35) AND (TMR_LineSpeed_DiscTmr_BC >= 0.35) AND (TMR_LineSpeed_DiscTmr_AB < 0.35) THEN
    TMR_LineSpeed_ChDiscrep[3] := TRUE;
    TMR_LineSpeed_ChValid[3] := FALSE;
ELSE
    IF (TMR_LineSpeed_DiscTmr_AB < 0.05) AND (TMR_LineSpeed_DiscTmr_BC < 0.05) AND (TMR_LineSpeed_DiscTmr_AC < 0.05) THEN
        TMR_LineSpeed_ChDiscrep[1] := FALSE;
        TMR_LineSpeed_ChDiscrep[2] := FALSE;
        TMR_LineSpeed_ChDiscrep[3] := FALSE;
    END_IF;
END_IF;

(* Step 4: Bumpless 2oo3 -> 2oo2 -> 1oo1 Voting & Median Selection *)
IF TMR_LineSpeed_ChValid[1] AND TMR_LineSpeed_ChValid[2] AND TMR_LineSpeed_ChValid[3] THEN
    (* Full 2oo3 Healthy: Select Exact Median Value *)
    TMR_LineSpeed_Mode := 3;
    TMR_LineSpeed_DegradedAlarm := FALSE;
    TMR_LineSpeed_AllFailAlarm := FALSE;
    IF (TMR_LineSpeed_ChA_mpm >= TMR_LineSpeed_ChB_mpm AND TMR_LineSpeed_ChA_mpm <= TMR_LineSpeed_ChC_mpm) OR (TMR_LineSpeed_ChA_mpm >= TMR_LineSpeed_ChC_mpm AND TMR_LineSpeed_ChA_mpm <= TMR_LineSpeed_ChB_mpm) THEN
        Voted_LineSpeed_mpm := TMR_LineSpeed_ChA_mpm;
    ELSIF (TMR_LineSpeed_ChB_mpm >= TMR_LineSpeed_ChA_mpm AND TMR_LineSpeed_ChB_mpm <= TMR_LineSpeed_ChC_mpm) OR (TMR_LineSpeed_ChB_mpm >= TMR_LineSpeed_ChC_mpm AND TMR_LineSpeed_ChB_mpm <= TMR_LineSpeed_ChA_mpm) THEN
        Voted_LineSpeed_mpm := TMR_LineSpeed_ChB_mpm;
    ELSE
        Voted_LineSpeed_mpm := TMR_LineSpeed_ChC_mpm;
    END_IF;
    TMR_LineSpeed_BumplessBias := 0.0;
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
ELSIF TMR_LineSpeed_ChValid[1] AND TMR_LineSpeed_ChValid[2] THEN
    (* Degraded 2oo2: Channels A & B Active with Bumpless Bias Decay *)
    IF TMR_LineSpeed_Mode = 3 THEN
        TMR_LineSpeed_BumplessBias := TMR_LineSpeed_LastGood - (0.5 * (TMR_LineSpeed_ChA_mpm + TMR_LineSpeed_ChB_mpm));
    END_IF;
    TMR_LineSpeed_Mode := 2;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := FALSE;
    TMR_LineSpeed_BumplessBias := TMR_LineSpeed_BumplessBias * EXP(-dt_s / 5.0);
    Voted_LineSpeed_mpm := (0.5 * (TMR_LineSpeed_ChA_mpm + TMR_LineSpeed_ChB_mpm)) + TMR_LineSpeed_BumplessBias;
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
ELSIF TMR_LineSpeed_ChValid[2] AND TMR_LineSpeed_ChValid[3] THEN
    (* Degraded 2oo2: Channels B & C Active with Bumpless Bias Decay *)
    IF TMR_LineSpeed_Mode = 3 THEN
        TMR_LineSpeed_BumplessBias := TMR_LineSpeed_LastGood - (0.5 * (TMR_LineSpeed_ChB_mpm + TMR_LineSpeed_ChC_mpm));
    END_IF;
    TMR_LineSpeed_Mode := 2;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := FALSE;
    TMR_LineSpeed_BumplessBias := TMR_LineSpeed_BumplessBias * EXP(-dt_s / 5.0);
    Voted_LineSpeed_mpm := (0.5 * (TMR_LineSpeed_ChB_mpm + TMR_LineSpeed_ChC_mpm)) + TMR_LineSpeed_BumplessBias;
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
ELSIF TMR_LineSpeed_ChValid[1] AND TMR_LineSpeed_ChValid[3] THEN
    (* Degraded 2oo2: Channels A & C Active with Bumpless Bias Decay *)
    IF TMR_LineSpeed_Mode = 3 THEN
        TMR_LineSpeed_BumplessBias := TMR_LineSpeed_LastGood - (0.5 * (TMR_LineSpeed_ChA_mpm + TMR_LineSpeed_ChC_mpm));
    END_IF;
    TMR_LineSpeed_Mode := 2;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := FALSE;
    TMR_LineSpeed_BumplessBias := TMR_LineSpeed_BumplessBias * EXP(-dt_s / 5.0);
    Voted_LineSpeed_mpm := (0.5 * (TMR_LineSpeed_ChA_mpm + TMR_LineSpeed_ChC_mpm)) + TMR_LineSpeed_BumplessBias;
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
ELSIF TMR_LineSpeed_ChValid[1] THEN
    (* Critical 1oo1 Fallback: Channel A Only *)
    IF TMR_LineSpeed_Mode >= 2 THEN
        TMR_LineSpeed_BumplessBias := TMR_LineSpeed_LastGood - TMR_LineSpeed_ChA_mpm;
    END_IF;
    TMR_LineSpeed_Mode := 1;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := FALSE;
    TMR_LineSpeed_BumplessBias := TMR_LineSpeed_BumplessBias * EXP(-dt_s / 8.0);
    Voted_LineSpeed_mpm := TMR_LineSpeed_ChA_mpm + TMR_LineSpeed_BumplessBias;
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
ELSIF TMR_LineSpeed_ChValid[2] THEN
    (* Critical 1oo1 Fallback: Channel B Only *)
    IF TMR_LineSpeed_Mode >= 2 THEN
        TMR_LineSpeed_BumplessBias := TMR_LineSpeed_LastGood - TMR_LineSpeed_ChB_mpm;
    END_IF;
    TMR_LineSpeed_Mode := 1;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := FALSE;
    TMR_LineSpeed_BumplessBias := TMR_LineSpeed_BumplessBias * EXP(-dt_s / 8.0);
    Voted_LineSpeed_mpm := TMR_LineSpeed_ChB_mpm + TMR_LineSpeed_BumplessBias;
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
ELSIF TMR_LineSpeed_ChValid[3] THEN
    (* Critical 1oo1 Fallback: Channel C Only *)
    IF TMR_LineSpeed_Mode >= 2 THEN
        TMR_LineSpeed_BumplessBias := TMR_LineSpeed_LastGood - TMR_LineSpeed_ChC_mpm;
    END_IF;
    TMR_LineSpeed_Mode := 1;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := FALSE;
    TMR_LineSpeed_BumplessBias := TMR_LineSpeed_BumplessBias * EXP(-dt_s / 8.0);
    Voted_LineSpeed_mpm := TMR_LineSpeed_ChC_mpm + TMR_LineSpeed_BumplessBias;
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
ELSE
    (* Total Triad Loss: Hold Last Known Good Value & Raise Critical Fault *)
    TMR_LineSpeed_Mode := 0;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := TRUE;
    Voted_LineSpeed_mpm := TMR_LineSpeed_LastGood;
END_IF;

(* --- 1.4 Triad 4: Ultrasonic Frost-Line Bubble Diameter [mm] --- *)
(* Step 1: Hardware Fault & Physical Out-of-Range Validation [mm] *)
TMR_BubbleDia_ChValid[1] := (NOT TMR_BubbleDia_ChA_Fault) AND (TMR_BubbleDia_ChA_mm >= 150.0) AND (TMR_BubbleDia_ChA_mm <= 3200.0);
TMR_BubbleDia_ChValid[2] := (NOT TMR_BubbleDia_ChB_Fault) AND (TMR_BubbleDia_ChB_mm >= 150.0) AND (TMR_BubbleDia_ChB_mm <= 3200.0);
TMR_BubbleDia_ChValid[3] := (NOT TMR_BubbleDia_ChC_Fault) AND (TMR_BubbleDia_ChC_mm >= 150.0) AND (TMR_BubbleDia_ChC_mm <= 3200.0);

(* Step 2: Pair-Wise Discrepancy Detection with Deterministic Debounce Timers *)
IF TMR_BubbleDia_ChValid[1] AND TMR_BubbleDia_ChValid[2] THEN
    IF ABS(TMR_BubbleDia_ChA_mm - TMR_BubbleDia_ChB_mm) > 15.0 THEN
        TMR_BubbleDia_DiscTmr_AB := TMR_BubbleDia_DiscTmr_AB + dt_s;
    ELSE
        TMR_BubbleDia_DiscTmr_AB := MAX(0.0, TMR_BubbleDia_DiscTmr_AB - (2.0 * dt_s));
    END_IF;
ELSE
    TMR_BubbleDia_DiscTmr_AB := 0.0;
END_IF;

IF TMR_BubbleDia_ChValid[2] AND TMR_BubbleDia_ChValid[3] THEN
    IF ABS(TMR_BubbleDia_ChB_mm - TMR_BubbleDia_ChC_mm) > 15.0 THEN
        TMR_BubbleDia_DiscTmr_BC := TMR_BubbleDia_DiscTmr_BC + dt_s;
    ELSE
        TMR_BubbleDia_DiscTmr_BC := MAX(0.0, TMR_BubbleDia_DiscTmr_BC - (2.0 * dt_s));
    END_IF;
ELSE
    TMR_BubbleDia_DiscTmr_BC := 0.0;
END_IF;

IF TMR_BubbleDia_ChValid[1] AND TMR_BubbleDia_ChValid[3] THEN
    IF ABS(TMR_BubbleDia_ChA_mm - TMR_BubbleDia_ChC_mm) > 15.0 THEN
        TMR_BubbleDia_DiscTmr_AC := TMR_BubbleDia_DiscTmr_AC + dt_s;
    ELSE
        TMR_BubbleDia_DiscTmr_AC := MAX(0.0, TMR_BubbleDia_DiscTmr_AC - (2.0 * dt_s));
    END_IF;
ELSE
    TMR_BubbleDia_DiscTmr_AC := 0.0;
END_IF;

(* Step 3: Isolate Single-Outlier Channel via Pair-Wise Discrepancy Intersection *)
IF (TMR_BubbleDia_DiscTmr_AB >= 0.75) AND (TMR_BubbleDia_DiscTmr_AC >= 0.75) AND (TMR_BubbleDia_DiscTmr_BC < 0.75) THEN
    TMR_BubbleDia_ChDiscrep[1] := TRUE;
    TMR_BubbleDia_ChValid[1] := FALSE;
ELSIF (TMR_BubbleDia_DiscTmr_AB >= 0.75) AND (TMR_BubbleDia_DiscTmr_BC >= 0.75) AND (TMR_BubbleDia_DiscTmr_AC < 0.75) THEN
    TMR_BubbleDia_ChDiscrep[2] := TRUE;
    TMR_BubbleDia_ChValid[2] := FALSE;
ELSIF (TMR_BubbleDia_DiscTmr_AC >= 0.75) AND (TMR_BubbleDia_DiscTmr_BC >= 0.75) AND (TMR_BubbleDia_DiscTmr_AB < 0.75) THEN
    TMR_BubbleDia_ChDiscrep[3] := TRUE;
    TMR_BubbleDia_ChValid[3] := FALSE;
ELSE
    IF (TMR_BubbleDia_DiscTmr_AB < 0.05) AND (TMR_BubbleDia_DiscTmr_BC < 0.05) AND (TMR_BubbleDia_DiscTmr_AC < 0.05) THEN
        TMR_BubbleDia_ChDiscrep[1] := FALSE;
        TMR_BubbleDia_ChDiscrep[2] := FALSE;
        TMR_BubbleDia_ChDiscrep[3] := FALSE;
    END_IF;
END_IF;

(* Step 4: Bumpless 2oo3 -> 2oo2 -> 1oo1 Voting & Median Selection *)
IF TMR_BubbleDia_ChValid[1] AND TMR_BubbleDia_ChValid[2] AND TMR_BubbleDia_ChValid[3] THEN
    (* Full 2oo3 Healthy: Select Exact Median Value *)
    TMR_BubbleDia_Mode := 3;
    TMR_BubbleDia_DegradedAlarm := FALSE;
    TMR_BubbleDia_AllFailAlarm := FALSE;
    IF (TMR_BubbleDia_ChA_mm >= TMR_BubbleDia_ChB_mm AND TMR_BubbleDia_ChA_mm <= TMR_BubbleDia_ChC_mm) OR (TMR_BubbleDia_ChA_mm >= TMR_BubbleDia_ChC_mm AND TMR_BubbleDia_ChA_mm <= TMR_BubbleDia_ChB_mm) THEN
        Voted_BubbleDia_mm := TMR_BubbleDia_ChA_mm;
    ELSIF (TMR_BubbleDia_ChB_mm >= TMR_BubbleDia_ChA_mm AND TMR_BubbleDia_ChB_mm <= TMR_BubbleDia_ChC_mm) OR (TMR_BubbleDia_ChB_mm >= TMR_BubbleDia_ChC_mm AND TMR_BubbleDia_ChB_mm <= TMR_BubbleDia_ChA_mm) THEN
        Voted_BubbleDia_mm := TMR_BubbleDia_ChB_mm;
    ELSE
        Voted_BubbleDia_mm := TMR_BubbleDia_ChC_mm;
    END_IF;
    TMR_BubbleDia_BumplessBias := 0.0;
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
ELSIF TMR_BubbleDia_ChValid[1] AND TMR_BubbleDia_ChValid[2] THEN
    (* Degraded 2oo2: Channels A & B Active with Bumpless Bias Decay *)
    IF TMR_BubbleDia_Mode = 3 THEN
        TMR_BubbleDia_BumplessBias := TMR_BubbleDia_LastGood - (0.5 * (TMR_BubbleDia_ChA_mm + TMR_BubbleDia_ChB_mm));
    END_IF;
    TMR_BubbleDia_Mode := 2;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := FALSE;
    TMR_BubbleDia_BumplessBias := TMR_BubbleDia_BumplessBias * EXP(-dt_s / 5.0);
    Voted_BubbleDia_mm := (0.5 * (TMR_BubbleDia_ChA_mm + TMR_BubbleDia_ChB_mm)) + TMR_BubbleDia_BumplessBias;
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
ELSIF TMR_BubbleDia_ChValid[2] AND TMR_BubbleDia_ChValid[3] THEN
    (* Degraded 2oo2: Channels B & C Active with Bumpless Bias Decay *)
    IF TMR_BubbleDia_Mode = 3 THEN
        TMR_BubbleDia_BumplessBias := TMR_BubbleDia_LastGood - (0.5 * (TMR_BubbleDia_ChB_mm + TMR_BubbleDia_ChC_mm));
    END_IF;
    TMR_BubbleDia_Mode := 2;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := FALSE;
    TMR_BubbleDia_BumplessBias := TMR_BubbleDia_BumplessBias * EXP(-dt_s / 5.0);
    Voted_BubbleDia_mm := (0.5 * (TMR_BubbleDia_ChB_mm + TMR_BubbleDia_ChC_mm)) + TMR_BubbleDia_BumplessBias;
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
ELSIF TMR_BubbleDia_ChValid[1] AND TMR_BubbleDia_ChValid[3] THEN
    (* Degraded 2oo2: Channels A & C Active with Bumpless Bias Decay *)
    IF TMR_BubbleDia_Mode = 3 THEN
        TMR_BubbleDia_BumplessBias := TMR_BubbleDia_LastGood - (0.5 * (TMR_BubbleDia_ChA_mm + TMR_BubbleDia_ChC_mm));
    END_IF;
    TMR_BubbleDia_Mode := 2;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := FALSE;
    TMR_BubbleDia_BumplessBias := TMR_BubbleDia_BumplessBias * EXP(-dt_s / 5.0);
    Voted_BubbleDia_mm := (0.5 * (TMR_BubbleDia_ChA_mm + TMR_BubbleDia_ChC_mm)) + TMR_BubbleDia_BumplessBias;
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
ELSIF TMR_BubbleDia_ChValid[1] THEN
    (* Critical 1oo1 Fallback: Channel A Only *)
    IF TMR_BubbleDia_Mode >= 2 THEN
        TMR_BubbleDia_BumplessBias := TMR_BubbleDia_LastGood - TMR_BubbleDia_ChA_mm;
    END_IF;
    TMR_BubbleDia_Mode := 1;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := FALSE;
    TMR_BubbleDia_BumplessBias := TMR_BubbleDia_BumplessBias * EXP(-dt_s / 8.0);
    Voted_BubbleDia_mm := TMR_BubbleDia_ChA_mm + TMR_BubbleDia_BumplessBias;
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
ELSIF TMR_BubbleDia_ChValid[2] THEN
    (* Critical 1oo1 Fallback: Channel B Only *)
    IF TMR_BubbleDia_Mode >= 2 THEN
        TMR_BubbleDia_BumplessBias := TMR_BubbleDia_LastGood - TMR_BubbleDia_ChB_mm;
    END_IF;
    TMR_BubbleDia_Mode := 1;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := FALSE;
    TMR_BubbleDia_BumplessBias := TMR_BubbleDia_BumplessBias * EXP(-dt_s / 8.0);
    Voted_BubbleDia_mm := TMR_BubbleDia_ChB_mm + TMR_BubbleDia_BumplessBias;
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
ELSIF TMR_BubbleDia_ChValid[3] THEN
    (* Critical 1oo1 Fallback: Channel C Only *)
    IF TMR_BubbleDia_Mode >= 2 THEN
        TMR_BubbleDia_BumplessBias := TMR_BubbleDia_LastGood - TMR_BubbleDia_ChC_mm;
    END_IF;
    TMR_BubbleDia_Mode := 1;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := FALSE;
    TMR_BubbleDia_BumplessBias := TMR_BubbleDia_BumplessBias * EXP(-dt_s / 8.0);
    Voted_BubbleDia_mm := TMR_BubbleDia_ChC_mm + TMR_BubbleDia_BumplessBias;
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
ELSE
    (* Total Triad Loss: Hold Last Known Good Value & Raise Critical Fault *)
    TMR_BubbleDia_Mode := 0;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := TRUE;
    Voted_BubbleDia_mm := TMR_BubbleDia_LastGood;
END_IF;

(* =================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & 9-LAYER RADIAL MELT OBSERVER      *)
(* =================================================================================================== *)

(* --- 2.1 Nine-Extruder Gravimetric Loss-in-Weight (LIW) Mass-Balance & Screw Gain Observer --- *)
Obs_TotalThroughput_kgh := 0.0;
(* Extruder 1 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_1) AND (Ext_ScrewSpeed_FB_1 > 5.0) AND (Grav_MassFlow_FB_1 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[1] := (0.985 * Ext_ScrewGain_kg_rev[1]) + (0.015 * (Grav_MassFlow_FB_1 / (Ext_ScrewSpeed_FB_1 * 60.0)));
    IF Ext_ScrewGain_kg_rev[1] < 0.05 THEN
        Ext_ScrewGain_kg_rev[1] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[1] > 12.0 THEN
        Ext_ScrewGain_kg_rev[1] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[1] := (0.75 * Grav_MassFlow_FB_1) + (0.25 * Ext_ScrewGain_kg_rev[1] * Ext_ScrewSpeed_FB_1 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[1] := Ext_ScrewGain_kg_rev[1] * Ext_ScrewSpeed_FB_1 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[1];

(* Extruder 2 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_2) AND (Ext_ScrewSpeed_FB_2 > 5.0) AND (Grav_MassFlow_FB_2 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[2] := (0.985 * Ext_ScrewGain_kg_rev[2]) + (0.015 * (Grav_MassFlow_FB_2 / (Ext_ScrewSpeed_FB_2 * 60.0)));
    IF Ext_ScrewGain_kg_rev[2] < 0.05 THEN
        Ext_ScrewGain_kg_rev[2] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[2] > 12.0 THEN
        Ext_ScrewGain_kg_rev[2] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[2] := (0.75 * Grav_MassFlow_FB_2) + (0.25 * Ext_ScrewGain_kg_rev[2] * Ext_ScrewSpeed_FB_2 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[2] := Ext_ScrewGain_kg_rev[2] * Ext_ScrewSpeed_FB_2 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[2];

(* Extruder 3 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_3) AND (Ext_ScrewSpeed_FB_3 > 5.0) AND (Grav_MassFlow_FB_3 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[3] := (0.985 * Ext_ScrewGain_kg_rev[3]) + (0.015 * (Grav_MassFlow_FB_3 / (Ext_ScrewSpeed_FB_3 * 60.0)));
    IF Ext_ScrewGain_kg_rev[3] < 0.05 THEN
        Ext_ScrewGain_kg_rev[3] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[3] > 12.0 THEN
        Ext_ScrewGain_kg_rev[3] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[3] := (0.75 * Grav_MassFlow_FB_3) + (0.25 * Ext_ScrewGain_kg_rev[3] * Ext_ScrewSpeed_FB_3 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[3] := Ext_ScrewGain_kg_rev[3] * Ext_ScrewSpeed_FB_3 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[3];

(* Extruder 4 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_4) AND (Ext_ScrewSpeed_FB_4 > 5.0) AND (Grav_MassFlow_FB_4 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[4] := (0.985 * Ext_ScrewGain_kg_rev[4]) + (0.015 * (Grav_MassFlow_FB_4 / (Ext_ScrewSpeed_FB_4 * 60.0)));
    IF Ext_ScrewGain_kg_rev[4] < 0.05 THEN
        Ext_ScrewGain_kg_rev[4] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[4] > 12.0 THEN
        Ext_ScrewGain_kg_rev[4] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[4] := (0.75 * Grav_MassFlow_FB_4) + (0.25 * Ext_ScrewGain_kg_rev[4] * Ext_ScrewSpeed_FB_4 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[4] := Ext_ScrewGain_kg_rev[4] * Ext_ScrewSpeed_FB_4 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[4];

(* Extruder 5 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_5) AND (Ext_ScrewSpeed_FB_5 > 5.0) AND (Grav_MassFlow_FB_5 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[5] := (0.985 * Ext_ScrewGain_kg_rev[5]) + (0.015 * (Grav_MassFlow_FB_5 / (Ext_ScrewSpeed_FB_5 * 60.0)));
    IF Ext_ScrewGain_kg_rev[5] < 0.05 THEN
        Ext_ScrewGain_kg_rev[5] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[5] > 12.0 THEN
        Ext_ScrewGain_kg_rev[5] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[5] := (0.75 * Grav_MassFlow_FB_5) + (0.25 * Ext_ScrewGain_kg_rev[5] * Ext_ScrewSpeed_FB_5 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[5] := Ext_ScrewGain_kg_rev[5] * Ext_ScrewSpeed_FB_5 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[5];

(* Extruder 6 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_6) AND (Ext_ScrewSpeed_FB_6 > 5.0) AND (Grav_MassFlow_FB_6 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[6] := (0.985 * Ext_ScrewGain_kg_rev[6]) + (0.015 * (Grav_MassFlow_FB_6 / (Ext_ScrewSpeed_FB_6 * 60.0)));
    IF Ext_ScrewGain_kg_rev[6] < 0.05 THEN
        Ext_ScrewGain_kg_rev[6] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[6] > 12.0 THEN
        Ext_ScrewGain_kg_rev[6] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[6] := (0.75 * Grav_MassFlow_FB_6) + (0.25 * Ext_ScrewGain_kg_rev[6] * Ext_ScrewSpeed_FB_6 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[6] := Ext_ScrewGain_kg_rev[6] * Ext_ScrewSpeed_FB_6 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[6];

(* Extruder 7 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_7) AND (Ext_ScrewSpeed_FB_7 > 5.0) AND (Grav_MassFlow_FB_7 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[7] := (0.985 * Ext_ScrewGain_kg_rev[7]) + (0.015 * (Grav_MassFlow_FB_7 / (Ext_ScrewSpeed_FB_7 * 60.0)));
    IF Ext_ScrewGain_kg_rev[7] < 0.05 THEN
        Ext_ScrewGain_kg_rev[7] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[7] > 12.0 THEN
        Ext_ScrewGain_kg_rev[7] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[7] := (0.75 * Grav_MassFlow_FB_7) + (0.25 * Ext_ScrewGain_kg_rev[7] * Ext_ScrewSpeed_FB_7 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[7] := Ext_ScrewGain_kg_rev[7] * Ext_ScrewSpeed_FB_7 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[7];

(* Extruder 8 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_8) AND (Ext_ScrewSpeed_FB_8 > 5.0) AND (Grav_MassFlow_FB_8 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[8] := (0.985 * Ext_ScrewGain_kg_rev[8]) + (0.015 * (Grav_MassFlow_FB_8 / (Ext_ScrewSpeed_FB_8 * 60.0)));
    IF Ext_ScrewGain_kg_rev[8] < 0.05 THEN
        Ext_ScrewGain_kg_rev[8] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[8] > 12.0 THEN
        Ext_ScrewGain_kg_rev[8] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[8] := (0.75 * Grav_MassFlow_FB_8) + (0.25 * Ext_ScrewGain_kg_rev[8] * Ext_ScrewSpeed_FB_8 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[8] := Ext_ScrewGain_kg_rev[8] * Ext_ScrewSpeed_FB_8 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[8];

(* Extruder 9 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_9) AND (Ext_ScrewSpeed_FB_9 > 5.0) AND (Grav_MassFlow_FB_9 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[9] := (0.985 * Ext_ScrewGain_kg_rev[9]) + (0.015 * (Grav_MassFlow_FB_9 / (Ext_ScrewSpeed_FB_9 * 60.0)));
    IF Ext_ScrewGain_kg_rev[9] < 0.05 THEN
        Ext_ScrewGain_kg_rev[9] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[9] > 12.0 THEN
        Ext_ScrewGain_kg_rev[9] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[9] := (0.75 * Grav_MassFlow_FB_9) + (0.25 * Ext_ScrewGain_kg_rev[9] * Ext_ScrewSpeed_FB_9 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[9] := Ext_ScrewGain_kg_rev[9] * Ext_ScrewSpeed_FB_9 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[9];

(* Compute Actual Layer Mass Fractions [%] and Individual Layer Micrometer Thicknesses [um] *)
IF Obs_TotalThroughput_kgh > 1.0 THEN
    Spiral_LayerFracAct_pct[1] := 100.0 * (Spiral_LayerMassEst_kgh[1] / Obs_TotalThroughput_kgh);
    Spiral_LayerFracAct_pct[2] := 100.0 * (Spiral_LayerMassEst_kgh[2] / Obs_TotalThroughput_kgh);
    Spiral_LayerFracAct_pct[3] := 100.0 * (Spiral_LayerMassEst_kgh[3] / Obs_TotalThroughput_kgh);
    Spiral_LayerFracAct_pct[4] := 100.0 * (Spiral_LayerMassEst_kgh[4] / Obs_TotalThroughput_kgh);
    Spiral_LayerFracAct_pct[5] := 100.0 * (Spiral_LayerMassEst_kgh[5] / Obs_TotalThroughput_kgh);
    Spiral_LayerFracAct_pct[6] := 100.0 * (Spiral_LayerMassEst_kgh[6] / Obs_TotalThroughput_kgh);
    Spiral_LayerFracAct_pct[7] := 100.0 * (Spiral_LayerMassEst_kgh[7] / Obs_TotalThroughput_kgh);
    Spiral_LayerFracAct_pct[8] := 100.0 * (Spiral_LayerMassEst_kgh[8] / Obs_TotalThroughput_kgh);
    Spiral_LayerFracAct_pct[9] := 100.0 * (Spiral_LayerMassEst_kgh[9] / Obs_TotalThroughput_kgh);
ELSE
    Spiral_LayerFracAct_pct[1] := LayerRatio_SP_1;
    Spiral_LayerFracAct_pct[2] := LayerRatio_SP_2;
    Spiral_LayerFracAct_pct[3] := LayerRatio_SP_3;
    Spiral_LayerFracAct_pct[4] := LayerRatio_SP_4;
    Spiral_LayerFracAct_pct[5] := LayerRatio_SP_5;
    Spiral_LayerFracAct_pct[6] := LayerRatio_SP_6;
    Spiral_LayerFracAct_pct[7] := LayerRatio_SP_7;
    Spiral_LayerFracAct_pct[8] := LayerRatio_SP_8;
    Spiral_LayerFracAct_pct[9] := LayerRatio_SP_9;
END_IF;

(* --- 2.2 Bubble Geometry, Blow-Up Ratio (BUR), Draw-Down Ratio (DDR) & Ultrasonic Fusion --- *)
Obs_LayflatWidth_mm := 0.5 * PI_CONST * Voted_BubbleDia_mm;
IF Target_DieDiameter_mm > 10.0 THEN
    Obs_BlowUpRatio := Voted_BubbleDia_mm / Target_DieDiameter_mm;
ELSE
    Obs_BlowUpRatio := 1.0;
END_IF;

(* Mass-Conservation Continuity Mean Film Gauge Estimate [um] *)
IF (Voted_LineSpeed_mpm > 0.5) AND (Obs_LayflatWidth_mm > 50.0) AND (Target_MeltDensity_kgm3 > 100.0) THEN
    (* Q [kg/h] = rho [kg/m3] * (2 * Layflat [m]) * (Gauge [m]) * (V_line [m/min] * 60) *)
    Obs_MeanGauge_um := (Obs_TotalThroughput_kgh * 1.0E9) / (Target_MeltDensity_kgm3 * (2.0 * Obs_LayflatWidth_mm) * (Voted_LineSpeed_mpm * 60.0));
ELSE
    Obs_MeanGauge_um := GaugeScan_MeanRaw_um;
END_IF;

(* Blend Continuity Gauge with Capacitive Scanner Mean Gauge *)
IF GaugeScan_MeanRaw_um > 5.0 THEN
    Obs_MeanGauge_um := (0.35 * Obs_MeanGauge_um) + (0.65 * GaugeScan_MeanRaw_um);
END_IF;

IF (Obs_MeanGauge_um > 1.0) AND (Obs_BlowUpRatio > 0.2) THEN
    (* Die gap assumed 2.2 mm = 2200 um nominal *)
    Obs_DrawDownRatio := 2200.0 / (Obs_MeanGauge_um * Obs_BlowUpRatio);
ELSE
    Obs_DrawDownRatio := 1.0;
END_IF;

IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[1] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[1] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_1));
ELSE
    Spiral_LayerThickEst_um[1] := 0.0;
END_IF;
Layer_EstThickness_um_1 := Spiral_LayerThickEst_um[1];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[2] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[2] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_2));
ELSE
    Spiral_LayerThickEst_um[2] := 0.0;
END_IF;
Layer_EstThickness_um_2 := Spiral_LayerThickEst_um[2];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[3] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[3] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_3));
ELSE
    Spiral_LayerThickEst_um[3] := 0.0;
END_IF;
Layer_EstThickness_um_3 := Spiral_LayerThickEst_um[3];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[4] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[4] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_4));
ELSE
    Spiral_LayerThickEst_um[4] := 0.0;
END_IF;
Layer_EstThickness_um_4 := Spiral_LayerThickEst_um[4];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[5] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[5] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_5));
ELSE
    Spiral_LayerThickEst_um[5] := 0.0;
END_IF;
Layer_EstThickness_um_5 := Spiral_LayerThickEst_um[5];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[6] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[6] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_6));
ELSE
    Spiral_LayerThickEst_um[6] := 0.0;
END_IF;
Layer_EstThickness_um_6 := Spiral_LayerThickEst_um[6];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[7] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[7] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_7));
ELSE
    Spiral_LayerThickEst_um[7] := 0.0;
END_IF;
Layer_EstThickness_um_7 := Spiral_LayerThickEst_um[7];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[8] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[8] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_8));
ELSE
    Spiral_LayerThickEst_um[8] := 0.0;
END_IF;
Layer_EstThickness_um_8 := Spiral_LayerThickEst_um[8];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[9] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[9] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_9));
ELSE
    Spiral_LayerThickEst_um[9] := 0.0;
END_IF;
Layer_EstThickness_um_9 := Spiral_LayerThickEst_um[9];

(* --- 2.3 Nine-Layer Spiral Mandrel Radial Melt Temperature & Viscous Shear Observer [deg C] --- *)
(* Layer 1 (Inner Sealant mLLDPE): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[1] := (4.0 * (Spiral_LayerMassEst_kgh[1] / (3600.0 * MAX(500.0, LayerPolymerDensity_1)))) / (PI_CONST * 5.83200000e-06);
IF Spiral_LayerShearRate_s1[1] < 0.5 THEN
    Spiral_LayerShearRate_s1[1] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[1] := 18500.0 * EXP(4200.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[1]) + 273.15)) - (1.0 / 488.15))) * EXPT(Spiral_LayerShearRate_s1[1], -0.5800);
Spiral_LayerShearHeat_W[1] := Spiral_LayerViscosity_Pas[1] * Spiral_LayerShearRate_s1[1] * Spiral_LayerShearRate_s1[1] * 0.00042;
(* Radial thermal energy balance with adjacent spiral channels and die steel zone 06 *)
Spiral_LayerTempEst_C[1] := Spiral_LayerTempEst_C[1] + dt_s * (
    0.18 * (Ext_MeltTemp_FB_1 - Spiral_LayerTempEst_C[1]) +
    0.09 * (Zone_Temp_FB_06 - Spiral_LayerTempEst_C[1]) +
    0.045 * (Spiral_LayerTempEst_C[2] - Spiral_LayerTempEst_C[1]) +
    0.0012 * Spiral_LayerShearHeat_W[1]);

(* Layer 2 (Sub-Skin LLDPE): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[2] := (4.0 * (Spiral_LayerMassEst_kgh[2] / (3600.0 * MAX(500.0, LayerPolymerDensity_2)))) / (PI_CONST * 1.06480000e-05);
IF Spiral_LayerShearRate_s1[2] < 0.5 THEN
    Spiral_LayerShearRate_s1[2] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[2] := 21000.0 * EXP(4400.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[2]) + 273.15)) - (1.0 / 488.15))) * EXPT(Spiral_LayerShearRate_s1[2], -0.6000);
Spiral_LayerShearHeat_W[2] := Spiral_LayerViscosity_Pas[2] * Spiral_LayerShearRate_s1[2] * Spiral_LayerShearRate_s1[2] * 0.00042;
(* Radial thermal energy balance with adjacent spiral channels and die steel zone 12 *)
Spiral_LayerTempEst_C[2] := Spiral_LayerTempEst_C[2] + dt_s * (
    0.18 * (Ext_MeltTemp_FB_2 - Spiral_LayerTempEst_C[2]) +
    0.08 * (Zone_Temp_FB_12 - Spiral_LayerTempEst_C[2]) +
    0.042 * (Spiral_LayerTempEst_C[1] - Spiral_LayerTempEst_C[2]) +
    0.042 * (Spiral_LayerTempEst_C[3] - Spiral_LayerTempEst_C[2]) +
    0.0012 * Spiral_LayerShearHeat_W[2]);

(* Layer 3 (Outer Tie MAH-PE): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[3] := (4.0 * (Spiral_LayerMassEst_kgh[3] / (3600.0 * MAX(500.0, LayerPolymerDensity_3)))) / (PI_CONST * 1.56250000e-05);
IF Spiral_LayerShearRate_s1[3] < 0.5 THEN
    Spiral_LayerShearRate_s1[3] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[3] := 16500.0 * EXP(4600.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[3]) + 273.15)) - (1.0 / 488.15))) * EXPT(Spiral_LayerShearRate_s1[3], -0.5500);
Spiral_LayerShearHeat_W[3] := Spiral_LayerViscosity_Pas[3] * Spiral_LayerShearRate_s1[3] * Spiral_LayerShearRate_s1[3] * 0.00042;
(* Radial thermal energy balance with adjacent spiral channels and die steel zone 18 *)
Spiral_LayerTempEst_C[3] := Spiral_LayerTempEst_C[3] + dt_s * (
    0.18 * (Ext_MeltTemp_FB_3 - Spiral_LayerTempEst_C[3]) +
    0.08 * (Zone_Temp_FB_18 - Spiral_LayerTempEst_C[3]) +
    0.042 * (Spiral_LayerTempEst_C[2] - Spiral_LayerTempEst_C[3]) +
    0.042 * (Spiral_LayerTempEst_C[4] - Spiral_LayerTempEst_C[3]) +
    0.0012 * Spiral_LayerShearHeat_W[3]);

(* Layer 4 (Structural PA6): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[4] := (4.0 * (Spiral_LayerMassEst_kgh[4] / (3600.0 * MAX(500.0, LayerPolymerDensity_4)))) / (PI_CONST * 2.19520000e-05);
IF Spiral_LayerShearRate_s1[4] < 0.5 THEN
    Spiral_LayerShearRate_s1[4] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[4] := 29500.0 * EXP(6100.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[4]) + 273.15)) - (1.0 / 513.15))) * EXPT(Spiral_LayerShearRate_s1[4], -0.4200);
Spiral_LayerShearHeat_W[4] := Spiral_LayerViscosity_Pas[4] * Spiral_LayerShearRate_s1[4] * Spiral_LayerShearRate_s1[4] * 0.00042;
(* Radial thermal energy balance with adjacent spiral channels and die steel zone 24 *)
Spiral_LayerTempEst_C[4] := Spiral_LayerTempEst_C[4] + dt_s * (
    0.18 * (Ext_MeltTemp_FB_4 - Spiral_LayerTempEst_C[4]) +
    0.08 * (Zone_Temp_FB_24 - Spiral_LayerTempEst_C[4]) +
    0.042 * (Spiral_LayerTempEst_C[3] - Spiral_LayerTempEst_C[4]) +
    0.042 * (Spiral_LayerTempEst_C[5] - Spiral_LayerTempEst_C[4]) +
    0.0012 * Spiral_LayerShearHeat_W[4]);

(* Layer 5 (Core EVOH-32 Barrier): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[5] := (4.0 * (Spiral_LayerMassEst_kgh[5] / (3600.0 * MAX(500.0, LayerPolymerDensity_5)))) / (PI_CONST * 2.97910000e-05);
IF Spiral_LayerShearRate_s1[5] < 0.5 THEN
    Spiral_LayerShearRate_s1[5] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[5] := 34000.0 * EXP(6800.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[5]) + 273.15)) - (1.0 / 498.15))) * EXPT(Spiral_LayerShearRate_s1[5], -0.3800);
Spiral_LayerShearHeat_W[5] := Spiral_LayerViscosity_Pas[5] * Spiral_LayerShearRate_s1[5] * Spiral_LayerShearRate_s1[5] * 0.00042;
(* Radial thermal energy balance with adjacent spiral channels and die steel zone 30 *)
Spiral_LayerTempEst_C[5] := Spiral_LayerTempEst_C[5] + dt_s * (
    0.18 * (Ext_MeltTemp_FB_5 - Spiral_LayerTempEst_C[5]) +
    0.08 * (Zone_Temp_FB_30 - Spiral_LayerTempEst_C[5]) +
    0.042 * (Spiral_LayerTempEst_C[4] - Spiral_LayerTempEst_C[5]) +
    0.042 * (Spiral_LayerTempEst_C[6] - Spiral_LayerTempEst_C[5]) +
    0.0012 * Spiral_LayerShearHeat_W[5]);

(* Layer 6 (Inner PA6): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[6] := (4.0 * (Spiral_LayerMassEst_kgh[6] / (3600.0 * MAX(500.0, LayerPolymerDensity_6)))) / (PI_CONST * 3.93040000e-05);
IF Spiral_LayerShearRate_s1[6] < 0.5 THEN
    Spiral_LayerShearRate_s1[6] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[6] := 29500.0 * EXP(6100.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[6]) + 273.15)) - (1.0 / 513.15))) * EXPT(Spiral_LayerShearRate_s1[6], -0.4200);
Spiral_LayerShearHeat_W[6] := Spiral_LayerViscosity_Pas[6] * Spiral_LayerShearRate_s1[6] * Spiral_LayerShearRate_s1[6] * 0.00042;
(* Radial thermal energy balance with adjacent spiral channels and die steel zone 36 *)
Spiral_LayerTempEst_C[6] := Spiral_LayerTempEst_C[6] + dt_s * (
    0.18 * (Ext_MeltTemp_FB_6 - Spiral_LayerTempEst_C[6]) +
    0.08 * (Zone_Temp_FB_36 - Spiral_LayerTempEst_C[6]) +
    0.042 * (Spiral_LayerTempEst_C[5] - Spiral_LayerTempEst_C[6]) +
    0.042 * (Spiral_LayerTempEst_C[7] - Spiral_LayerTempEst_C[6]) +
    0.0012 * Spiral_LayerShearHeat_W[6]);

(* Layer 7 (Inner Tie MAH-PE): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[7] := (4.0 * (Spiral_LayerMassEst_kgh[7] / (3600.0 * MAX(500.0, LayerPolymerDensity_7)))) / (PI_CONST * 5.06530000e-05);
IF Spiral_LayerShearRate_s1[7] < 0.5 THEN
    Spiral_LayerShearRate_s1[7] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[7] := 16500.0 * EXP(4600.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[7]) + 273.15)) - (1.0 / 488.15))) * EXPT(Spiral_LayerShearRate_s1[7], -0.5500);
Spiral_LayerShearHeat_W[7] := Spiral_LayerViscosity_Pas[7] * Spiral_LayerShearRate_s1[7] * Spiral_LayerShearRate_s1[7] * 0.00042;
(* Radial thermal energy balance with adjacent spiral channels and die steel zone 42 *)
Spiral_LayerTempEst_C[7] := Spiral_LayerTempEst_C[7] + dt_s * (
    0.18 * (Ext_MeltTemp_FB_7 - Spiral_LayerTempEst_C[7]) +
    0.08 * (Zone_Temp_FB_42 - Spiral_LayerTempEst_C[7]) +
    0.042 * (Spiral_LayerTempEst_C[6] - Spiral_LayerTempEst_C[7]) +
    0.042 * (Spiral_LayerTempEst_C[8] - Spiral_LayerTempEst_C[7]) +
    0.0012 * Spiral_LayerShearHeat_W[7]);

(* Layer 8 (Bulk Core LDPE/LLDPE): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[8] := (4.0 * (Spiral_LayerMassEst_kgh[8] / (3600.0 * MAX(500.0, LayerPolymerDensity_8)))) / (PI_CONST * 6.89210000e-05);
IF Spiral_LayerShearRate_s1[8] < 0.5 THEN
    Spiral_LayerShearRate_s1[8] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[8] := 22500.0 * EXP(4300.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[8]) + 273.15)) - (1.0 / 483.15))) * EXPT(Spiral_LayerShearRate_s1[8], -0.6100);
Spiral_LayerShearHeat_W[8] := Spiral_LayerViscosity_Pas[8] * Spiral_LayerShearRate_s1[8] * Spiral_LayerShearRate_s1[8] * 0.00042;
(* Radial thermal energy balance with adjacent spiral channels and die steel zone 48 *)
Spiral_LayerTempEst_C[8] := Spiral_LayerTempEst_C[8] + dt_s * (
    0.18 * (Ext_MeltTemp_FB_8 - Spiral_LayerTempEst_C[8]) +
    0.08 * (Zone_Temp_FB_48 - Spiral_LayerTempEst_C[8]) +
    0.042 * (Spiral_LayerTempEst_C[7] - Spiral_LayerTempEst_C[8]) +
    0.042 * (Spiral_LayerTempEst_C[9] - Spiral_LayerTempEst_C[8]) +
    0.0012 * Spiral_LayerShearHeat_W[8]);

(* Layer 9 (Outer Gloss HDPE/LDPE): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[9] := (4.0 * (Spiral_LayerMassEst_kgh[9] / (3600.0 * MAX(500.0, LayerPolymerDensity_9)))) / (PI_CONST * 9.11250000e-05);
IF Spiral_LayerShearRate_s1[9] < 0.5 THEN
    Spiral_LayerShearRate_s1[9] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[9] := 24000.0 * EXP(4500.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[9]) + 273.15)) - (1.0 / 493.15))) * EXPT(Spiral_LayerShearRate_s1[9], -0.6200);
Spiral_LayerShearHeat_W[9] := Spiral_LayerViscosity_Pas[9] * Spiral_LayerShearRate_s1[9] * Spiral_LayerShearRate_s1[9] * 0.00042;
(* Radial thermal energy balance with adjacent spiral channels and die steel zone 54 *)
Spiral_LayerTempEst_C[9] := Spiral_LayerTempEst_C[9] + dt_s * (
    0.18 * (Ext_MeltTemp_FB_9 - Spiral_LayerTempEst_C[9]) +
    0.09 * (Zone_Temp_FB_54 - Spiral_LayerTempEst_C[9]) +
    0.045 * (Spiral_LayerTempEst_C[8] - Spiral_LayerTempEst_C[9]) +
    0.0012 * Spiral_LayerShearHeat_W[9]);

Obs_EVOH_MeltTemp_C := Spiral_LayerTempEst_C[5];

(* --- 2.4 Full 8x8 Discrete Cyber-Physical State-Space Luenberger Observer --- *)
(* Construct Physical Measurement Deviation Vector y_meas[1..8] relative to Operating Setpoint *)
SS_y_meas[1] := Obs_TotalThroughput_kgh - Target_TotalThroughput_kgh;  (* Mass Flow Deviation [kg/h] *)
SS_y_meas[2] := Voted_DiePress_bar - 265.0;                              (* Nominal Die Pressure 265 [bar] *)
SS_y_meas[3] := Voted_IBCPress_Pa - Target_IBC_Pressure_Pa;              (* IBC Pressure Deviation [Pa] *)
SS_y_meas[4] := Voted_BubbleDia_mm - ((2.0 * Target_Layflat_mm) / PI_CONST); (* Bubble Dia Deviation [mm] *)
SS_y_meas[5] := AirRing_FrostLine_FB_mm - Target_FrostLine_mm;           (* Frost-Line Height Deviation [mm] *)
SS_y_meas[6] := Obs_MeanGauge_um - Target_TotalGauge_um;                 (* Film Thickness Deviation [um] *)
SS_y_meas[7] := Obs_EVOH_MeltTemp_C - LayerMeltTemp_SP_5;                (* EVOH Core Temp Deviation [deg C] *)
SS_y_meas[8] := HaulOff_WebTension_FB_N - Target_WebTension_N;           (* Haul-Off Web Tension Deviation [N] *)

(* Explicit Unrolled Output Prediction: y_hat[k] = C * x[k] + D * u[k] *)
SS_y_hat[1] :=
    (SS_C[1,1] * SS_x[1]) + (SS_C[1,2] * SS_x[2]) + (SS_C[1,3] * SS_x[3]) + (SS_C[1,4] * SS_x[4]) + (SS_C[1,5] * SS_x[5]) + (SS_C[1,6] * SS_x[6]) + (SS_C[1,7] * SS_x[7]) + (SS_C[1,8] * SS_x[8]) +
    (SS_D[1,1] * SS_u[1]) + (SS_D[1,2] * SS_u[2]) + (SS_D[1,3] * SS_u[3]) + (SS_D[1,4] * SS_u[4]) + (SS_D[1,5] * SS_u[5]) + (SS_D[1,6] * SS_u[6]);
SS_y_hat[2] :=
    (SS_C[2,1] * SS_x[1]) + (SS_C[2,2] * SS_x[2]) + (SS_C[2,3] * SS_x[3]) + (SS_C[2,4] * SS_x[4]) + (SS_C[2,5] * SS_x[5]) + (SS_C[2,6] * SS_x[6]) + (SS_C[2,7] * SS_x[7]) + (SS_C[2,8] * SS_x[8]) +
    (SS_D[2,1] * SS_u[1]) + (SS_D[2,2] * SS_u[2]) + (SS_D[2,3] * SS_u[3]) + (SS_D[2,4] * SS_u[4]) + (SS_D[2,5] * SS_u[5]) + (SS_D[2,6] * SS_u[6]);
SS_y_hat[3] :=
    (SS_C[3,1] * SS_x[1]) + (SS_C[3,2] * SS_x[2]) + (SS_C[3,3] * SS_x[3]) + (SS_C[3,4] * SS_x[4]) + (SS_C[3,5] * SS_x[5]) + (SS_C[3,6] * SS_x[6]) + (SS_C[3,7] * SS_x[7]) + (SS_C[3,8] * SS_x[8]) +
    (SS_D[3,1] * SS_u[1]) + (SS_D[3,2] * SS_u[2]) + (SS_D[3,3] * SS_u[3]) + (SS_D[3,4] * SS_u[4]) + (SS_D[3,5] * SS_u[5]) + (SS_D[3,6] * SS_u[6]);
SS_y_hat[4] :=
    (SS_C[4,1] * SS_x[1]) + (SS_C[4,2] * SS_x[2]) + (SS_C[4,3] * SS_x[3]) + (SS_C[4,4] * SS_x[4]) + (SS_C[4,5] * SS_x[5]) + (SS_C[4,6] * SS_x[6]) + (SS_C[4,7] * SS_x[7]) + (SS_C[4,8] * SS_x[8]) +
    (SS_D[4,1] * SS_u[1]) + (SS_D[4,2] * SS_u[2]) + (SS_D[4,3] * SS_u[3]) + (SS_D[4,4] * SS_u[4]) + (SS_D[4,5] * SS_u[5]) + (SS_D[4,6] * SS_u[6]);
SS_y_hat[5] :=
    (SS_C[5,1] * SS_x[1]) + (SS_C[5,2] * SS_x[2]) + (SS_C[5,3] * SS_x[3]) + (SS_C[5,4] * SS_x[4]) + (SS_C[5,5] * SS_x[5]) + (SS_C[5,6] * SS_x[6]) + (SS_C[5,7] * SS_x[7]) + (SS_C[5,8] * SS_x[8]) +
    (SS_D[5,1] * SS_u[1]) + (SS_D[5,2] * SS_u[2]) + (SS_D[5,3] * SS_u[3]) + (SS_D[5,4] * SS_u[4]) + (SS_D[5,5] * SS_u[5]) + (SS_D[5,6] * SS_u[6]);
SS_y_hat[6] :=
    (SS_C[6,1] * SS_x[1]) + (SS_C[6,2] * SS_x[2]) + (SS_C[6,3] * SS_x[3]) + (SS_C[6,4] * SS_x[4]) + (SS_C[6,5] * SS_x[5]) + (SS_C[6,6] * SS_x[6]) + (SS_C[6,7] * SS_x[7]) + (SS_C[6,8] * SS_x[8]) +
    (SS_D[6,1] * SS_u[1]) + (SS_D[6,2] * SS_u[2]) + (SS_D[6,3] * SS_u[3]) + (SS_D[6,4] * SS_u[4]) + (SS_D[6,5] * SS_u[5]) + (SS_D[6,6] * SS_u[6]);
SS_y_hat[7] :=
    (SS_C[7,1] * SS_x[1]) + (SS_C[7,2] * SS_x[2]) + (SS_C[7,3] * SS_x[3]) + (SS_C[7,4] * SS_x[4]) + (SS_C[7,5] * SS_x[5]) + (SS_C[7,6] * SS_x[6]) + (SS_C[7,7] * SS_x[7]) + (SS_C[7,8] * SS_x[8]) +
    (SS_D[7,1] * SS_u[1]) + (SS_D[7,2] * SS_u[2]) + (SS_D[7,3] * SS_u[3]) + (SS_D[7,4] * SS_u[4]) + (SS_D[7,5] * SS_u[5]) + (SS_D[7,6] * SS_u[6]);
SS_y_hat[8] :=
    (SS_C[8,1] * SS_x[1]) + (SS_C[8,2] * SS_x[2]) + (SS_C[8,3] * SS_x[3]) + (SS_C[8,4] * SS_x[4]) + (SS_C[8,5] * SS_x[5]) + (SS_C[8,6] * SS_x[6]) + (SS_C[8,7] * SS_x[7]) + (SS_C[8,8] * SS_x[8]) +
    (SS_D[8,1] * SS_u[1]) + (SS_D[8,2] * SS_u[2]) + (SS_D[8,3] * SS_u[3]) + (SS_D[8,4] * SS_u[4]) + (SS_D[8,5] * SS_u[5]) + (SS_D[8,6] * SS_u[6]);

(* Explicit Observer Innovation Vector: e[k] = y_meas[k] - y_hat[k] *)
SS_e_innov[1] := SS_y_meas[1] - SS_y_hat[1];
SS_e_innov[2] := SS_y_meas[2] - SS_y_hat[2];
SS_e_innov[3] := SS_y_meas[3] - SS_y_hat[3];
SS_e_innov[4] := SS_y_meas[4] - SS_y_hat[4];
SS_e_innov[5] := SS_y_meas[5] - SS_y_hat[5];
SS_e_innov[6] := SS_y_meas[6] - SS_y_hat[6];
SS_e_innov[7] := SS_y_meas[7] - SS_y_hat[7];
SS_e_innov[8] := SS_y_meas[8] - SS_y_hat[8];

(* Explicit Unrolled State Propagation: x[k+1] = A * x[k] + B * u[k] + L * e[k] *)
(* State x[1] Next-Step Propagation *)
SS_x_next[1] :=
    (SS_A[1,1] * SS_x[1]) +
    (SS_A[1,2] * SS_x[2]) +
    (SS_A[1,3] * SS_x[3]) +
    (SS_A[1,4] * SS_x[4]) +
    (SS_A[1,5] * SS_x[5]) +
    (SS_A[1,6] * SS_x[6]) +
    (SS_A[1,7] * SS_x[7]) +
    (SS_A[1,8] * SS_x[8]) +
    (SS_B[1,1] * SS_u[1]) +
    (SS_B[1,2] * SS_u[2]) +
    (SS_B[1,3] * SS_u[3]) +
    (SS_B[1,4] * SS_u[4]) +
    (SS_B[1,5] * SS_u[5]) +
    (SS_B[1,6] * SS_u[6]) +
    (SS_L[1,1] * SS_e_innov[1]) +
    (SS_L[1,2] * SS_e_innov[2]) +
    (SS_L[1,3] * SS_e_innov[3]) +
    (SS_L[1,4] * SS_e_innov[4]) +
    (SS_L[1,5] * SS_e_innov[5]) +
    (SS_L[1,6] * SS_e_innov[6]) +
    (SS_L[1,7] * SS_e_innov[7]) +
    (SS_L[1,8] * SS_e_innov[8]);

(* State x[2] Next-Step Propagation *)
SS_x_next[2] :=
    (SS_A[2,1] * SS_x[1]) +
    (SS_A[2,2] * SS_x[2]) +
    (SS_A[2,3] * SS_x[3]) +
    (SS_A[2,4] * SS_x[4]) +
    (SS_A[2,5] * SS_x[5]) +
    (SS_A[2,6] * SS_x[6]) +
    (SS_A[2,7] * SS_x[7]) +
    (SS_A[2,8] * SS_x[8]) +
    (SS_B[2,1] * SS_u[1]) +
    (SS_B[2,2] * SS_u[2]) +
    (SS_B[2,3] * SS_u[3]) +
    (SS_B[2,4] * SS_u[4]) +
    (SS_B[2,5] * SS_u[5]) +
    (SS_B[2,6] * SS_u[6]) +
    (SS_L[2,1] * SS_e_innov[1]) +
    (SS_L[2,2] * SS_e_innov[2]) +
    (SS_L[2,3] * SS_e_innov[3]) +
    (SS_L[2,4] * SS_e_innov[4]) +
    (SS_L[2,5] * SS_e_innov[5]) +
    (SS_L[2,6] * SS_e_innov[6]) +
    (SS_L[2,7] * SS_e_innov[7]) +
    (SS_L[2,8] * SS_e_innov[8]);

(* State x[3] Next-Step Propagation *)
SS_x_next[3] :=
    (SS_A[3,1] * SS_x[1]) +
    (SS_A[3,2] * SS_x[2]) +
    (SS_A[3,3] * SS_x[3]) +
    (SS_A[3,4] * SS_x[4]) +
    (SS_A[3,5] * SS_x[5]) +
    (SS_A[3,6] * SS_x[6]) +
    (SS_A[3,7] * SS_x[7]) +
    (SS_A[3,8] * SS_x[8]) +
    (SS_B[3,1] * SS_u[1]) +
    (SS_B[3,2] * SS_u[2]) +
    (SS_B[3,3] * SS_u[3]) +
    (SS_B[3,4] * SS_u[4]) +
    (SS_B[3,5] * SS_u[5]) +
    (SS_B[3,6] * SS_u[6]) +
    (SS_L[3,1] * SS_e_innov[1]) +
    (SS_L[3,2] * SS_e_innov[2]) +
    (SS_L[3,3] * SS_e_innov[3]) +
    (SS_L[3,4] * SS_e_innov[4]) +
    (SS_L[3,5] * SS_e_innov[5]) +
    (SS_L[3,6] * SS_e_innov[6]) +
    (SS_L[3,7] * SS_e_innov[7]) +
    (SS_L[3,8] * SS_e_innov[8]);

(* State x[4] Next-Step Propagation *)
SS_x_next[4] :=
    (SS_A[4,1] * SS_x[1]) +
    (SS_A[4,2] * SS_x[2]) +
    (SS_A[4,3] * SS_x[3]) +
    (SS_A[4,4] * SS_x[4]) +
    (SS_A[4,5] * SS_x[5]) +
    (SS_A[4,6] * SS_x[6]) +
    (SS_A[4,7] * SS_x[7]) +
    (SS_A[4,8] * SS_x[8]) +
    (SS_B[4,1] * SS_u[1]) +
    (SS_B[4,2] * SS_u[2]) +
    (SS_B[4,3] * SS_u[3]) +
    (SS_B[4,4] * SS_u[4]) +
    (SS_B[4,5] * SS_u[5]) +
    (SS_B[4,6] * SS_u[6]) +
    (SS_L[4,1] * SS_e_innov[1]) +
    (SS_L[4,2] * SS_e_innov[2]) +
    (SS_L[4,3] * SS_e_innov[3]) +
    (SS_L[4,4] * SS_e_innov[4]) +
    (SS_L[4,5] * SS_e_innov[5]) +
    (SS_L[4,6] * SS_e_innov[6]) +
    (SS_L[4,7] * SS_e_innov[7]) +
    (SS_L[4,8] * SS_e_innov[8]);

(* State x[5] Next-Step Propagation *)
SS_x_next[5] :=
    (SS_A[5,1] * SS_x[1]) +
    (SS_A[5,2] * SS_x[2]) +
    (SS_A[5,3] * SS_x[3]) +
    (SS_A[5,4] * SS_x[4]) +
    (SS_A[5,5] * SS_x[5]) +
    (SS_A[5,6] * SS_x[6]) +
    (SS_A[5,7] * SS_x[7]) +
    (SS_A[5,8] * SS_x[8]) +
    (SS_B[5,1] * SS_u[1]) +
    (SS_B[5,2] * SS_u[2]) +
    (SS_B[5,3] * SS_u[3]) +
    (SS_B[5,4] * SS_u[4]) +
    (SS_B[5,5] * SS_u[5]) +
    (SS_B[5,6] * SS_u[6]) +
    (SS_L[5,1] * SS_e_innov[1]) +
    (SS_L[5,2] * SS_e_innov[2]) +
    (SS_L[5,3] * SS_e_innov[3]) +
    (SS_L[5,4] * SS_e_innov[4]) +
    (SS_L[5,5] * SS_e_innov[5]) +
    (SS_L[5,6] * SS_e_innov[6]) +
    (SS_L[5,7] * SS_e_innov[7]) +
    (SS_L[5,8] * SS_e_innov[8]);

(* State x[6] Next-Step Propagation *)
SS_x_next[6] :=
    (SS_A[6,1] * SS_x[1]) +
    (SS_A[6,2] * SS_x[2]) +
    (SS_A[6,3] * SS_x[3]) +
    (SS_A[6,4] * SS_x[4]) +
    (SS_A[6,5] * SS_x[5]) +
    (SS_A[6,6] * SS_x[6]) +
    (SS_A[6,7] * SS_x[7]) +
    (SS_A[6,8] * SS_x[8]) +
    (SS_B[6,1] * SS_u[1]) +
    (SS_B[6,2] * SS_u[2]) +
    (SS_B[6,3] * SS_u[3]) +
    (SS_B[6,4] * SS_u[4]) +
    (SS_B[6,5] * SS_u[5]) +
    (SS_B[6,6] * SS_u[6]) +
    (SS_L[6,1] * SS_e_innov[1]) +
    (SS_L[6,2] * SS_e_innov[2]) +
    (SS_L[6,3] * SS_e_innov[3]) +
    (SS_L[6,4] * SS_e_innov[4]) +
    (SS_L[6,5] * SS_e_innov[5]) +
    (SS_L[6,6] * SS_e_innov[6]) +
    (SS_L[6,7] * SS_e_innov[7]) +
    (SS_L[6,8] * SS_e_innov[8]);

(* State x[7] Next-Step Propagation *)
SS_x_next[7] :=
    (SS_A[7,1] * SS_x[1]) +
    (SS_A[7,2] * SS_x[2]) +
    (SS_A[7,3] * SS_x[3]) +
    (SS_A[7,4] * SS_x[4]) +
    (SS_A[7,5] * SS_x[5]) +
    (SS_A[7,6] * SS_x[6]) +
    (SS_A[7,7] * SS_x[7]) +
    (SS_A[7,8] * SS_x[8]) +
    (SS_B[7,1] * SS_u[1]) +
    (SS_B[7,2] * SS_u[2]) +
    (SS_B[7,3] * SS_u[3]) +
    (SS_B[7,4] * SS_u[4]) +
    (SS_B[7,5] * SS_u[5]) +
    (SS_B[7,6] * SS_u[6]) +
    (SS_L[7,1] * SS_e_innov[1]) +
    (SS_L[7,2] * SS_e_innov[2]) +
    (SS_L[7,3] * SS_e_innov[3]) +
    (SS_L[7,4] * SS_e_innov[4]) +
    (SS_L[7,5] * SS_e_innov[5]) +
    (SS_L[7,6] * SS_e_innov[6]) +
    (SS_L[7,7] * SS_e_innov[7]) +
    (SS_L[7,8] * SS_e_innov[8]);

(* State x[8] Next-Step Propagation *)
SS_x_next[8] :=
    (SS_A[8,1] * SS_x[1]) +
    (SS_A[8,2] * SS_x[2]) +
    (SS_A[8,3] * SS_x[3]) +
    (SS_A[8,4] * SS_x[4]) +
    (SS_A[8,5] * SS_x[5]) +
    (SS_A[8,6] * SS_x[6]) +
    (SS_A[8,7] * SS_x[7]) +
    (SS_A[8,8] * SS_x[8]) +
    (SS_B[8,1] * SS_u[1]) +
    (SS_B[8,2] * SS_u[2]) +
    (SS_B[8,3] * SS_u[3]) +
    (SS_B[8,4] * SS_u[4]) +
    (SS_B[8,5] * SS_u[5]) +
    (SS_B[8,6] * SS_u[6]) +
    (SS_L[8,1] * SS_e_innov[1]) +
    (SS_L[8,2] * SS_e_innov[2]) +
    (SS_L[8,3] * SS_e_innov[3]) +
    (SS_L[8,4] * SS_e_innov[4]) +
    (SS_L[8,5] * SS_e_innov[5]) +
    (SS_L[8,6] * SS_e_innov[6]) +
    (SS_L[8,7] * SS_e_innov[7]) +
    (SS_L[8,8] * SS_e_innov[8]);

(* Latch Updated State Vector with Physical Anti-Divergence Bounds *)
IF SS_x_next[1] < -250.0 THEN
    SS_x[1] := -250.0; (* Lower clamp [kg/h] *)
ELSIF SS_x_next[1] > 250.0 THEN
    SS_x[1] := 250.0; (* Upper clamp [kg/h] *)
ELSE
    SS_x[1] := SS_x_next[1];
END_IF;
IF SS_x_next[2] < -120.0 THEN
    SS_x[2] := -120.0; (* Lower clamp [bar] *)
ELSIF SS_x_next[2] > 120.0 THEN
    SS_x[2] := 120.0; (* Upper clamp [bar] *)
ELSE
    SS_x[2] := SS_x_next[2];
END_IF;
IF SS_x_next[3] < -350.0 THEN
    SS_x[3] := -350.0; (* Lower clamp [Pa] *)
ELSIF SS_x_next[3] > 350.0 THEN
    SS_x[3] := 350.0; (* Upper clamp [Pa] *)
ELSE
    SS_x[3] := SS_x_next[3];
END_IF;
IF SS_x_next[4] < -200.0 THEN
    SS_x[4] := -200.0; (* Lower clamp [mm] *)
ELSIF SS_x_next[4] > 200.0 THEN
    SS_x[4] := 200.0; (* Upper clamp [mm] *)
ELSE
    SS_x[4] := SS_x_next[4];
END_IF;
IF SS_x_next[5] < -250.0 THEN
    SS_x[5] := -250.0; (* Lower clamp [mm] *)
ELSIF SS_x_next[5] > 250.0 THEN
    SS_x[5] := 250.0; (* Upper clamp [mm] *)
ELSE
    SS_x[5] := SS_x_next[5];
END_IF;
IF SS_x_next[6] < -50.0 THEN
    SS_x[6] := -50.0; (* Lower clamp [um] *)
ELSIF SS_x_next[6] > 50.0 THEN
    SS_x[6] := 50.0; (* Upper clamp [um] *)
ELSE
    SS_x[6] := SS_x_next[6];
END_IF;
IF SS_x_next[7] < -35.0 THEN
    SS_x[7] := -35.0; (* Lower clamp [deg C] *)
ELSIF SS_x_next[7] > 35.0 THEN
    SS_x[7] := 35.0; (* Upper clamp [deg C] *)
ELSE
    SS_x[7] := SS_x_next[7];
END_IF;
IF SS_x_next[8] < -250.0 THEN
    SS_x[8] := -250.0; (* Lower clamp [N] *)
ELSIF SS_x_next[8] > 250.0 THEN
    SS_x[8] := 250.0; (* Upper clamp [N] *)
ELSE
    SS_x[8] := SS_x_next[8];
END_IF;

(* =================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC (N=8 UNROLLED PGD) & 128-ZONE 2-SIGMA AIR-RING PROFILE CONTROL        *)
(* =================================================================================================== *)

(* --- 3.1 Receding-Horizon MPC Supervisory Optimization (Horizon N = 8) --- *)
IF (PackML_State = 6) AND Cmd_MPC_Enable AND (NOT SIS_SafeStop_Active) THEN
    (* Warm-start horizon u_hor[0..7] by receding time-shift of previous optimal trajectory *)
    MPC_u_hor[0,1] := MPC_u_hor[1,1];
    MPC_u_hor[0,2] := MPC_u_hor[1,2];
    MPC_u_hor[0,3] := MPC_u_hor[1,3];
    MPC_u_hor[0,4] := MPC_u_hor[1,4];
    MPC_u_hor[0,5] := MPC_u_hor[1,5];
    MPC_u_hor[0,6] := MPC_u_hor[1,6];
    MPC_u_hor[1,1] := MPC_u_hor[2,1];
    MPC_u_hor[1,2] := MPC_u_hor[2,2];
    MPC_u_hor[1,3] := MPC_u_hor[2,3];
    MPC_u_hor[1,4] := MPC_u_hor[2,4];
    MPC_u_hor[1,5] := MPC_u_hor[2,5];
    MPC_u_hor[1,6] := MPC_u_hor[2,6];
    MPC_u_hor[2,1] := MPC_u_hor[3,1];
    MPC_u_hor[2,2] := MPC_u_hor[3,2];
    MPC_u_hor[2,3] := MPC_u_hor[3,3];
    MPC_u_hor[2,4] := MPC_u_hor[3,4];
    MPC_u_hor[2,5] := MPC_u_hor[3,5];
    MPC_u_hor[2,6] := MPC_u_hor[3,6];
    MPC_u_hor[3,1] := MPC_u_hor[4,1];
    MPC_u_hor[3,2] := MPC_u_hor[4,2];
    MPC_u_hor[3,3] := MPC_u_hor[4,3];
    MPC_u_hor[3,4] := MPC_u_hor[4,4];
    MPC_u_hor[3,5] := MPC_u_hor[4,5];
    MPC_u_hor[3,6] := MPC_u_hor[4,6];
    MPC_u_hor[4,1] := MPC_u_hor[5,1];
    MPC_u_hor[4,2] := MPC_u_hor[5,2];
    MPC_u_hor[4,3] := MPC_u_hor[5,3];
    MPC_u_hor[4,4] := MPC_u_hor[5,4];
    MPC_u_hor[4,5] := MPC_u_hor[5,5];
    MPC_u_hor[4,6] := MPC_u_hor[5,6];
    MPC_u_hor[5,1] := MPC_u_hor[6,1];
    MPC_u_hor[5,2] := MPC_u_hor[6,2];
    MPC_u_hor[5,3] := MPC_u_hor[6,3];
    MPC_u_hor[5,4] := MPC_u_hor[6,4];
    MPC_u_hor[5,5] := MPC_u_hor[6,5];
    MPC_u_hor[5,6] := MPC_u_hor[6,6];
    MPC_u_hor[6,1] := MPC_u_hor[7,1];
    MPC_u_hor[6,2] := MPC_u_hor[7,2];
    MPC_u_hor[6,3] := MPC_u_hor[7,3];
    MPC_u_hor[6,4] := MPC_u_hor[7,4];
    MPC_u_hor[6,5] := MPC_u_hor[7,5];
    MPC_u_hor[6,6] := MPC_u_hor[7,6];
    MPC_u_hor[7,1] := MPC_u_hor[6,1];
    MPC_u_hor[7,2] := MPC_u_hor[6,2];
    MPC_u_hor[7,3] := MPC_u_hor[6,3];
    MPC_u_hor[7,4] := MPC_u_hor[6,4];
    MPC_u_hor[7,5] := MPC_u_hor[6,5];
    MPC_u_hor[7,6] := MPC_u_hor[6,6];

    (* Anchor initial horizon state x_hor[0, 1..8] to Luenberger observer estimate SS_x[1..8] *)
    MPC_x_hor[0,1] := SS_x[1];
    MPC_x_hor[0,2] := SS_x[2];
    MPC_x_hor[0,3] := SS_x[3];
    MPC_x_hor[0,4] := SS_x[4];
    MPC_x_hor[0,5] := SS_x[5];
    MPC_x_hor[0,6] := SS_x[6];
    MPC_x_hor[0,7] := SS_x[7];
    MPC_x_hor[0,8] := SS_x[8];

    (* Execute 4 Deterministic Projected Gradient Descent (PGD) Iterations per 20 ms Scan *)
    FOR m := 1 TO 4 DO
        MPC_Cost_J := 0.0;

        (* A. Explicitly Unrolled Forward Trajectory Propagation Across Horizon h = 0..7 *)
        (* Horizon Step h = 0 -> 1 *)
        MPC_x_hor[1,1] := (SS_A[1,1] * MPC_x_hor[0,1]) + (SS_A[1,2] * MPC_x_hor[0,2]) + (SS_A[1,3] * MPC_x_hor[0,3]) + (SS_A[1,4] * MPC_x_hor[0,4]) + (SS_A[1,5] * MPC_x_hor[0,5]) + (SS_A[1,6] * MPC_x_hor[0,6]) + (SS_A[1,7] * MPC_x_hor[0,7]) + (SS_A[1,8] * MPC_x_hor[0,8]) + (SS_B[1,1] * MPC_u_hor[0,1]) + (SS_B[1,2] * MPC_u_hor[0,2]) + (SS_B[1,3] * MPC_u_hor[0,3]) + (SS_B[1,4] * MPC_u_hor[0,4]) + (SS_B[1,5] * MPC_u_hor[0,5]) + (SS_B[1,6] * MPC_u_hor[0,6]);
        MPC_x_hor[1,2] := (SS_A[2,1] * MPC_x_hor[0,1]) + (SS_A[2,2] * MPC_x_hor[0,2]) + (SS_A[2,3] * MPC_x_hor[0,3]) + (SS_A[2,4] * MPC_x_hor[0,4]) + (SS_A[2,5] * MPC_x_hor[0,5]) + (SS_A[2,6] * MPC_x_hor[0,6]) + (SS_A[2,7] * MPC_x_hor[0,7]) + (SS_A[2,8] * MPC_x_hor[0,8]) + (SS_B[2,1] * MPC_u_hor[0,1]) + (SS_B[2,2] * MPC_u_hor[0,2]) + (SS_B[2,3] * MPC_u_hor[0,3]) + (SS_B[2,4] * MPC_u_hor[0,4]) + (SS_B[2,5] * MPC_u_hor[0,5]) + (SS_B[2,6] * MPC_u_hor[0,6]);
        MPC_x_hor[1,3] := (SS_A[3,1] * MPC_x_hor[0,1]) + (SS_A[3,2] * MPC_x_hor[0,2]) + (SS_A[3,3] * MPC_x_hor[0,3]) + (SS_A[3,4] * MPC_x_hor[0,4]) + (SS_A[3,5] * MPC_x_hor[0,5]) + (SS_A[3,6] * MPC_x_hor[0,6]) + (SS_A[3,7] * MPC_x_hor[0,7]) + (SS_A[3,8] * MPC_x_hor[0,8]) + (SS_B[3,1] * MPC_u_hor[0,1]) + (SS_B[3,2] * MPC_u_hor[0,2]) + (SS_B[3,3] * MPC_u_hor[0,3]) + (SS_B[3,4] * MPC_u_hor[0,4]) + (SS_B[3,5] * MPC_u_hor[0,5]) + (SS_B[3,6] * MPC_u_hor[0,6]);
        MPC_x_hor[1,4] := (SS_A[4,1] * MPC_x_hor[0,1]) + (SS_A[4,2] * MPC_x_hor[0,2]) + (SS_A[4,3] * MPC_x_hor[0,3]) + (SS_A[4,4] * MPC_x_hor[0,4]) + (SS_A[4,5] * MPC_x_hor[0,5]) + (SS_A[4,6] * MPC_x_hor[0,6]) + (SS_A[4,7] * MPC_x_hor[0,7]) + (SS_A[4,8] * MPC_x_hor[0,8]) + (SS_B[4,1] * MPC_u_hor[0,1]) + (SS_B[4,2] * MPC_u_hor[0,2]) + (SS_B[4,3] * MPC_u_hor[0,3]) + (SS_B[4,4] * MPC_u_hor[0,4]) + (SS_B[4,5] * MPC_u_hor[0,5]) + (SS_B[4,6] * MPC_u_hor[0,6]);
        MPC_x_hor[1,5] := (SS_A[5,1] * MPC_x_hor[0,1]) + (SS_A[5,2] * MPC_x_hor[0,2]) + (SS_A[5,3] * MPC_x_hor[0,3]) + (SS_A[5,4] * MPC_x_hor[0,4]) + (SS_A[5,5] * MPC_x_hor[0,5]) + (SS_A[5,6] * MPC_x_hor[0,6]) + (SS_A[5,7] * MPC_x_hor[0,7]) + (SS_A[5,8] * MPC_x_hor[0,8]) + (SS_B[5,1] * MPC_u_hor[0,1]) + (SS_B[5,2] * MPC_u_hor[0,2]) + (SS_B[5,3] * MPC_u_hor[0,3]) + (SS_B[5,4] * MPC_u_hor[0,4]) + (SS_B[5,5] * MPC_u_hor[0,5]) + (SS_B[5,6] * MPC_u_hor[0,6]);
        MPC_x_hor[1,6] := (SS_A[6,1] * MPC_x_hor[0,1]) + (SS_A[6,2] * MPC_x_hor[0,2]) + (SS_A[6,3] * MPC_x_hor[0,3]) + (SS_A[6,4] * MPC_x_hor[0,4]) + (SS_A[6,5] * MPC_x_hor[0,5]) + (SS_A[6,6] * MPC_x_hor[0,6]) + (SS_A[6,7] * MPC_x_hor[0,7]) + (SS_A[6,8] * MPC_x_hor[0,8]) + (SS_B[6,1] * MPC_u_hor[0,1]) + (SS_B[6,2] * MPC_u_hor[0,2]) + (SS_B[6,3] * MPC_u_hor[0,3]) + (SS_B[6,4] * MPC_u_hor[0,4]) + (SS_B[6,5] * MPC_u_hor[0,5]) + (SS_B[6,6] * MPC_u_hor[0,6]);
        MPC_x_hor[1,7] := (SS_A[7,1] * MPC_x_hor[0,1]) + (SS_A[7,2] * MPC_x_hor[0,2]) + (SS_A[7,3] * MPC_x_hor[0,3]) + (SS_A[7,4] * MPC_x_hor[0,4]) + (SS_A[7,5] * MPC_x_hor[0,5]) + (SS_A[7,6] * MPC_x_hor[0,6]) + (SS_A[7,7] * MPC_x_hor[0,7]) + (SS_A[7,8] * MPC_x_hor[0,8]) + (SS_B[7,1] * MPC_u_hor[0,1]) + (SS_B[7,2] * MPC_u_hor[0,2]) + (SS_B[7,3] * MPC_u_hor[0,3]) + (SS_B[7,4] * MPC_u_hor[0,4]) + (SS_B[7,5] * MPC_u_hor[0,5]) + (SS_B[7,6] * MPC_u_hor[0,6]);
        MPC_x_hor[1,8] := (SS_A[8,1] * MPC_x_hor[0,1]) + (SS_A[8,2] * MPC_x_hor[0,2]) + (SS_A[8,3] * MPC_x_hor[0,3]) + (SS_A[8,4] * MPC_x_hor[0,4]) + (SS_A[8,5] * MPC_x_hor[0,5]) + (SS_A[8,6] * MPC_x_hor[0,6]) + (SS_A[8,7] * MPC_x_hor[0,7]) + (SS_A[8,8] * MPC_x_hor[0,8]) + (SS_B[8,1] * MPC_u_hor[0,1]) + (SS_B[8,2] * MPC_u_hor[0,2]) + (SS_B[8,3] * MPC_u_hor[0,3]) + (SS_B[8,4] * MPC_u_hor[0,4]) + (SS_B[8,5] * MPC_u_hor[0,5]) + (SS_B[8,6] * MPC_u_hor[0,6]);
        MPC_Cost_J := MPC_Cost_J + (MPC_Q[1] * (MPC_x_hor[0,1] - MPC_x_ref[1]) * (MPC_x_hor[0,1] - MPC_x_ref[1])) + (MPC_Q[2] * (MPC_x_hor[0,2] - MPC_x_ref[2]) * (MPC_x_hor[0,2] - MPC_x_ref[2])) + (MPC_Q[3] * (MPC_x_hor[0,3] - MPC_x_ref[3]) * (MPC_x_hor[0,3] - MPC_x_ref[3])) + (MPC_Q[4] * (MPC_x_hor[0,4] - MPC_x_ref[4]) * (MPC_x_hor[0,4] - MPC_x_ref[4])) + (MPC_Q[5] * (MPC_x_hor[0,5] - MPC_x_ref[5]) * (MPC_x_hor[0,5] - MPC_x_ref[5])) + (MPC_Q[6] * (MPC_x_hor[0,6] - MPC_x_ref[6]) * (MPC_x_hor[0,6] - MPC_x_ref[6])) + (MPC_Q[7] * (MPC_x_hor[0,7] - MPC_x_ref[7]) * (MPC_x_hor[0,7] - MPC_x_ref[7])) + (MPC_Q[8] * (MPC_x_hor[0,8] - MPC_x_ref[8]) * (MPC_x_hor[0,8] - MPC_x_ref[8])) + (MPC_R[1] * MPC_u_hor[0,1] * MPC_u_hor[0,1]) + (MPC_R[2] * MPC_u_hor[0,2] * MPC_u_hor[0,2]) + (MPC_R[3] * MPC_u_hor[0,3] * MPC_u_hor[0,3]) + (MPC_R[4] * MPC_u_hor[0,4] * MPC_u_hor[0,4]) + (MPC_R[5] * MPC_u_hor[0,5] * MPC_u_hor[0,5]) + (MPC_R[6] * MPC_u_hor[0,6] * MPC_u_hor[0,6]) + (MPC_S[1] * (MPC_u_hor[0,1] - MPC_u_prev[1]) * (MPC_u_hor[0,1] - MPC_u_prev[1])) + (MPC_S[2] * (MPC_u_hor[0,2] - MPC_u_prev[2]) * (MPC_u_hor[0,2] - MPC_u_prev[2])) + (MPC_S[3] * (MPC_u_hor[0,3] - MPC_u_prev[3]) * (MPC_u_hor[0,3] - MPC_u_prev[3])) + (MPC_S[4] * (MPC_u_hor[0,4] - MPC_u_prev[4]) * (MPC_u_hor[0,4] - MPC_u_prev[4])) + (MPC_S[5] * (MPC_u_hor[0,5] - MPC_u_prev[5]) * (MPC_u_hor[0,5] - MPC_u_prev[5])) + (MPC_S[6] * (MPC_u_hor[0,6] - MPC_u_prev[6]) * (MPC_u_hor[0,6] - MPC_u_prev[6]));

        (* Horizon Step h = 1 -> 2 *)
        MPC_x_hor[2,1] := (SS_A[1,1] * MPC_x_hor[1,1]) + (SS_A[1,2] * MPC_x_hor[1,2]) + (SS_A[1,3] * MPC_x_hor[1,3]) + (SS_A[1,4] * MPC_x_hor[1,4]) + (SS_A[1,5] * MPC_x_hor[1,5]) + (SS_A[1,6] * MPC_x_hor[1,6]) + (SS_A[1,7] * MPC_x_hor[1,7]) + (SS_A[1,8] * MPC_x_hor[1,8]) + (SS_B[1,1] * MPC_u_hor[1,1]) + (SS_B[1,2] * MPC_u_hor[1,2]) + (SS_B[1,3] * MPC_u_hor[1,3]) + (SS_B[1,4] * MPC_u_hor[1,4]) + (SS_B[1,5] * MPC_u_hor[1,5]) + (SS_B[1,6] * MPC_u_hor[1,6]);
        MPC_x_hor[2,2] := (SS_A[2,1] * MPC_x_hor[1,1]) + (SS_A[2,2] * MPC_x_hor[1,2]) + (SS_A[2,3] * MPC_x_hor[1,3]) + (SS_A[2,4] * MPC_x_hor[1,4]) + (SS_A[2,5] * MPC_x_hor[1,5]) + (SS_A[2,6] * MPC_x_hor[1,6]) + (SS_A[2,7] * MPC_x_hor[1,7]) + (SS_A[2,8] * MPC_x_hor[1,8]) + (SS_B[2,1] * MPC_u_hor[1,1]) + (SS_B[2,2] * MPC_u_hor[1,2]) + (SS_B[2,3] * MPC_u_hor[1,3]) + (SS_B[2,4] * MPC_u_hor[1,4]) + (SS_B[2,5] * MPC_u_hor[1,5]) + (SS_B[2,6] * MPC_u_hor[1,6]);
        MPC_x_hor[2,3] := (SS_A[3,1] * MPC_x_hor[1,1]) + (SS_A[3,2] * MPC_x_hor[1,2]) + (SS_A[3,3] * MPC_x_hor[1,3]) + (SS_A[3,4] * MPC_x_hor[1,4]) + (SS_A[3,5] * MPC_x_hor[1,5]) + (SS_A[3,6] * MPC_x_hor[1,6]) + (SS_A[3,7] * MPC_x_hor[1,7]) + (SS_A[3,8] * MPC_x_hor[1,8]) + (SS_B[3,1] * MPC_u_hor[1,1]) + (SS_B[3,2] * MPC_u_hor[1,2]) + (SS_B[3,3] * MPC_u_hor[1,3]) + (SS_B[3,4] * MPC_u_hor[1,4]) + (SS_B[3,5] * MPC_u_hor[1,5]) + (SS_B[3,6] * MPC_u_hor[1,6]);
        MPC_x_hor[2,4] := (SS_A[4,1] * MPC_x_hor[1,1]) + (SS_A[4,2] * MPC_x_hor[1,2]) + (SS_A[4,3] * MPC_x_hor[1,3]) + (SS_A[4,4] * MPC_x_hor[1,4]) + (SS_A[4,5] * MPC_x_hor[1,5]) + (SS_A[4,6] * MPC_x_hor[1,6]) + (SS_A[4,7] * MPC_x_hor[1,7]) + (SS_A[4,8] * MPC_x_hor[1,8]) + (SS_B[4,1] * MPC_u_hor[1,1]) + (SS_B[4,2] * MPC_u_hor[1,2]) + (SS_B[4,3] * MPC_u_hor[1,3]) + (SS_B[4,4] * MPC_u_hor[1,4]) + (SS_B[4,5] * MPC_u_hor[1,5]) + (SS_B[4,6] * MPC_u_hor[1,6]);
        MPC_x_hor[2,5] := (SS_A[5,1] * MPC_x_hor[1,1]) + (SS_A[5,2] * MPC_x_hor[1,2]) + (SS_A[5,3] * MPC_x_hor[1,3]) + (SS_A[5,4] * MPC_x_hor[1,4]) + (SS_A[5,5] * MPC_x_hor[1,5]) + (SS_A[5,6] * MPC_x_hor[1,6]) + (SS_A[5,7] * MPC_x_hor[1,7]) + (SS_A[5,8] * MPC_x_hor[1,8]) + (SS_B[5,1] * MPC_u_hor[1,1]) + (SS_B[5,2] * MPC_u_hor[1,2]) + (SS_B[5,3] * MPC_u_hor[1,3]) + (SS_B[5,4] * MPC_u_hor[1,4]) + (SS_B[5,5] * MPC_u_hor[1,5]) + (SS_B[5,6] * MPC_u_hor[1,6]);
        MPC_x_hor[2,6] := (SS_A[6,1] * MPC_x_hor[1,1]) + (SS_A[6,2] * MPC_x_hor[1,2]) + (SS_A[6,3] * MPC_x_hor[1,3]) + (SS_A[6,4] * MPC_x_hor[1,4]) + (SS_A[6,5] * MPC_x_hor[1,5]) + (SS_A[6,6] * MPC_x_hor[1,6]) + (SS_A[6,7] * MPC_x_hor[1,7]) + (SS_A[6,8] * MPC_x_hor[1,8]) + (SS_B[6,1] * MPC_u_hor[1,1]) + (SS_B[6,2] * MPC_u_hor[1,2]) + (SS_B[6,3] * MPC_u_hor[1,3]) + (SS_B[6,4] * MPC_u_hor[1,4]) + (SS_B[6,5] * MPC_u_hor[1,5]) + (SS_B[6,6] * MPC_u_hor[1,6]);
        MPC_x_hor[2,7] := (SS_A[7,1] * MPC_x_hor[1,1]) + (SS_A[7,2] * MPC_x_hor[1,2]) + (SS_A[7,3] * MPC_x_hor[1,3]) + (SS_A[7,4] * MPC_x_hor[1,4]) + (SS_A[7,5] * MPC_x_hor[1,5]) + (SS_A[7,6] * MPC_x_hor[1,6]) + (SS_A[7,7] * MPC_x_hor[1,7]) + (SS_A[7,8] * MPC_x_hor[1,8]) + (SS_B[7,1] * MPC_u_hor[1,1]) + (SS_B[7,2] * MPC_u_hor[1,2]) + (SS_B[7,3] * MPC_u_hor[1,3]) + (SS_B[7,4] * MPC_u_hor[1,4]) + (SS_B[7,5] * MPC_u_hor[1,5]) + (SS_B[7,6] * MPC_u_hor[1,6]);
        MPC_x_hor[2,8] := (SS_A[8,1] * MPC_x_hor[1,1]) + (SS_A[8,2] * MPC_x_hor[1,2]) + (SS_A[8,3] * MPC_x_hor[1,3]) + (SS_A[8,4] * MPC_x_hor[1,4]) + (SS_A[8,5] * MPC_x_hor[1,5]) + (SS_A[8,6] * MPC_x_hor[1,6]) + (SS_A[8,7] * MPC_x_hor[1,7]) + (SS_A[8,8] * MPC_x_hor[1,8]) + (SS_B[8,1] * MPC_u_hor[1,1]) + (SS_B[8,2] * MPC_u_hor[1,2]) + (SS_B[8,3] * MPC_u_hor[1,3]) + (SS_B[8,4] * MPC_u_hor[1,4]) + (SS_B[8,5] * MPC_u_hor[1,5]) + (SS_B[8,6] * MPC_u_hor[1,6]);
        MPC_Cost_J := MPC_Cost_J + (MPC_Q[1] * (MPC_x_hor[1,1] - MPC_x_ref[1]) * (MPC_x_hor[1,1] - MPC_x_ref[1])) + (MPC_Q[2] * (MPC_x_hor[1,2] - MPC_x_ref[2]) * (MPC_x_hor[1,2] - MPC_x_ref[2])) + (MPC_Q[3] * (MPC_x_hor[1,3] - MPC_x_ref[3]) * (MPC_x_hor[1,3] - MPC_x_ref[3])) + (MPC_Q[4] * (MPC_x_hor[1,4] - MPC_x_ref[4]) * (MPC_x_hor[1,4] - MPC_x_ref[4])) + (MPC_Q[5] * (MPC_x_hor[1,5] - MPC_x_ref[5]) * (MPC_x_hor[1,5] - MPC_x_ref[5])) + (MPC_Q[6] * (MPC_x_hor[1,6] - MPC_x_ref[6]) * (MPC_x_hor[1,6] - MPC_x_ref[6])) + (MPC_Q[7] * (MPC_x_hor[1,7] - MPC_x_ref[7]) * (MPC_x_hor[1,7] - MPC_x_ref[7])) + (MPC_Q[8] * (MPC_x_hor[1,8] - MPC_x_ref[8]) * (MPC_x_hor[1,8] - MPC_x_ref[8])) + (MPC_R[1] * MPC_u_hor[1,1] * MPC_u_hor[1,1]) + (MPC_R[2] * MPC_u_hor[1,2] * MPC_u_hor[1,2]) + (MPC_R[3] * MPC_u_hor[1,3] * MPC_u_hor[1,3]) + (MPC_R[4] * MPC_u_hor[1,4] * MPC_u_hor[1,4]) + (MPC_R[5] * MPC_u_hor[1,5] * MPC_u_hor[1,5]) + (MPC_R[6] * MPC_u_hor[1,6] * MPC_u_hor[1,6]) + (MPC_S[1] * (MPC_u_hor[1,1] - MPC_u_hor[0,1]) * (MPC_u_hor[1,1] - MPC_u_hor[0,1])) + (MPC_S[2] * (MPC_u_hor[1,2] - MPC_u_hor[0,2]) * (MPC_u_hor[1,2] - MPC_u_hor[0,2])) + (MPC_S[3] * (MPC_u_hor[1,3] - MPC_u_hor[0,3]) * (MPC_u_hor[1,3] - MPC_u_hor[0,3])) + (MPC_S[4] * (MPC_u_hor[1,4] - MPC_u_hor[0,4]) * (MPC_u_hor[1,4] - MPC_u_hor[0,4])) + (MPC_S[5] * (MPC_u_hor[1,5] - MPC_u_hor[0,5]) * (MPC_u_hor[1,5] - MPC_u_hor[0,5])) + (MPC_S[6] * (MPC_u_hor[1,6] - MPC_u_hor[0,6]) * (MPC_u_hor[1,6] - MPC_u_hor[0,6]));

        (* Horizon Step h = 2 -> 3 *)
        MPC_x_hor[3,1] := (SS_A[1,1] * MPC_x_hor[2,1]) + (SS_A[1,2] * MPC_x_hor[2,2]) + (SS_A[1,3] * MPC_x_hor[2,3]) + (SS_A[1,4] * MPC_x_hor[2,4]) + (SS_A[1,5] * MPC_x_hor[2,5]) + (SS_A[1,6] * MPC_x_hor[2,6]) + (SS_A[1,7] * MPC_x_hor[2,7]) + (SS_A[1,8] * MPC_x_hor[2,8]) + (SS_B[1,1] * MPC_u_hor[2,1]) + (SS_B[1,2] * MPC_u_hor[2,2]) + (SS_B[1,3] * MPC_u_hor[2,3]) + (SS_B[1,4] * MPC_u_hor[2,4]) + (SS_B[1,5] * MPC_u_hor[2,5]) + (SS_B[1,6] * MPC_u_hor[2,6]);
        MPC_x_hor[3,2] := (SS_A[2,1] * MPC_x_hor[2,1]) + (SS_A[2,2] * MPC_x_hor[2,2]) + (SS_A[2,3] * MPC_x_hor[2,3]) + (SS_A[2,4] * MPC_x_hor[2,4]) + (SS_A[2,5] * MPC_x_hor[2,5]) + (SS_A[2,6] * MPC_x_hor[2,6]) + (SS_A[2,7] * MPC_x_hor[2,7]) + (SS_A[2,8] * MPC_x_hor[2,8]) + (SS_B[2,1] * MPC_u_hor[2,1]) + (SS_B[2,2] * MPC_u_hor[2,2]) + (SS_B[2,3] * MPC_u_hor[2,3]) + (SS_B[2,4] * MPC_u_hor[2,4]) + (SS_B[2,5] * MPC_u_hor[2,5]) + (SS_B[2,6] * MPC_u_hor[2,6]);
        MPC_x_hor[3,3] := (SS_A[3,1] * MPC_x_hor[2,1]) + (SS_A[3,2] * MPC_x_hor[2,2]) + (SS_A[3,3] * MPC_x_hor[2,3]) + (SS_A[3,4] * MPC_x_hor[2,4]) + (SS_A[3,5] * MPC_x_hor[2,5]) + (SS_A[3,6] * MPC_x_hor[2,6]) + (SS_A[3,7] * MPC_x_hor[2,7]) + (SS_A[3,8] * MPC_x_hor[2,8]) + (SS_B[3,1] * MPC_u_hor[2,1]) + (SS_B[3,2] * MPC_u_hor[2,2]) + (SS_B[3,3] * MPC_u_hor[2,3]) + (SS_B[3,4] * MPC_u_hor[2,4]) + (SS_B[3,5] * MPC_u_hor[2,5]) + (SS_B[3,6] * MPC_u_hor[2,6]);
        MPC_x_hor[3,4] := (SS_A[4,1] * MPC_x_hor[2,1]) + (SS_A[4,2] * MPC_x_hor[2,2]) + (SS_A[4,3] * MPC_x_hor[2,3]) + (SS_A[4,4] * MPC_x_hor[2,4]) + (SS_A[4,5] * MPC_x_hor[2,5]) + (SS_A[4,6] * MPC_x_hor[2,6]) + (SS_A[4,7] * MPC_x_hor[2,7]) + (SS_A[4,8] * MPC_x_hor[2,8]) + (SS_B[4,1] * MPC_u_hor[2,1]) + (SS_B[4,2] * MPC_u_hor[2,2]) + (SS_B[4,3] * MPC_u_hor[2,3]) + (SS_B[4,4] * MPC_u_hor[2,4]) + (SS_B[4,5] * MPC_u_hor[2,5]) + (SS_B[4,6] * MPC_u_hor[2,6]);
        MPC_x_hor[3,5] := (SS_A[5,1] * MPC_x_hor[2,1]) + (SS_A[5,2] * MPC_x_hor[2,2]) + (SS_A[5,3] * MPC_x_hor[2,3]) + (SS_A[5,4] * MPC_x_hor[2,4]) + (SS_A[5,5] * MPC_x_hor[2,5]) + (SS_A[5,6] * MPC_x_hor[2,6]) + (SS_A[5,7] * MPC_x_hor[2,7]) + (SS_A[5,8] * MPC_x_hor[2,8]) + (SS_B[5,1] * MPC_u_hor[2,1]) + (SS_B[5,2] * MPC_u_hor[2,2]) + (SS_B[5,3] * MPC_u_hor[2,3]) + (SS_B[5,4] * MPC_u_hor[2,4]) + (SS_B[5,5] * MPC_u_hor[2,5]) + (SS_B[5,6] * MPC_u_hor[2,6]);
        MPC_x_hor[3,6] := (SS_A[6,1] * MPC_x_hor[2,1]) + (SS_A[6,2] * MPC_x_hor[2,2]) + (SS_A[6,3] * MPC_x_hor[2,3]) + (SS_A[6,4] * MPC_x_hor[2,4]) + (SS_A[6,5] * MPC_x_hor[2,5]) + (SS_A[6,6] * MPC_x_hor[2,6]) + (SS_A[6,7] * MPC_x_hor[2,7]) + (SS_A[6,8] * MPC_x_hor[2,8]) + (SS_B[6,1] * MPC_u_hor[2,1]) + (SS_B[6,2] * MPC_u_hor[2,2]) + (SS_B[6,3] * MPC_u_hor[2,3]) + (SS_B[6,4] * MPC_u_hor[2,4]) + (SS_B[6,5] * MPC_u_hor[2,5]) + (SS_B[6,6] * MPC_u_hor[2,6]);
        MPC_x_hor[3,7] := (SS_A[7,1] * MPC_x_hor[2,1]) + (SS_A[7,2] * MPC_x_hor[2,2]) + (SS_A[7,3] * MPC_x_hor[2,3]) + (SS_A[7,4] * MPC_x_hor[2,4]) + (SS_A[7,5] * MPC_x_hor[2,5]) + (SS_A[7,6] * MPC_x_hor[2,6]) + (SS_A[7,7] * MPC_x_hor[2,7]) + (SS_A[7,8] * MPC_x_hor[2,8]) + (SS_B[7,1] * MPC_u_hor[2,1]) + (SS_B[7,2] * MPC_u_hor[2,2]) + (SS_B[7,3] * MPC_u_hor[2,3]) + (SS_B[7,4] * MPC_u_hor[2,4]) + (SS_B[7,5] * MPC_u_hor[2,5]) + (SS_B[7,6] * MPC_u_hor[2,6]);
        MPC_x_hor[3,8] := (SS_A[8,1] * MPC_x_hor[2,1]) + (SS_A[8,2] * MPC_x_hor[2,2]) + (SS_A[8,3] * MPC_x_hor[2,3]) + (SS_A[8,4] * MPC_x_hor[2,4]) + (SS_A[8,5] * MPC_x_hor[2,5]) + (SS_A[8,6] * MPC_x_hor[2,6]) + (SS_A[8,7] * MPC_x_hor[2,7]) + (SS_A[8,8] * MPC_x_hor[2,8]) + (SS_B[8,1] * MPC_u_hor[2,1]) + (SS_B[8,2] * MPC_u_hor[2,2]) + (SS_B[8,3] * MPC_u_hor[2,3]) + (SS_B[8,4] * MPC_u_hor[2,4]) + (SS_B[8,5] * MPC_u_hor[2,5]) + (SS_B[8,6] * MPC_u_hor[2,6]);
        MPC_Cost_J := MPC_Cost_J + (MPC_Q[1] * (MPC_x_hor[2,1] - MPC_x_ref[1]) * (MPC_x_hor[2,1] - MPC_x_ref[1])) + (MPC_Q[2] * (MPC_x_hor[2,2] - MPC_x_ref[2]) * (MPC_x_hor[2,2] - MPC_x_ref[2])) + (MPC_Q[3] * (MPC_x_hor[2,3] - MPC_x_ref[3]) * (MPC_x_hor[2,3] - MPC_x_ref[3])) + (MPC_Q[4] * (MPC_x_hor[2,4] - MPC_x_ref[4]) * (MPC_x_hor[2,4] - MPC_x_ref[4])) + (MPC_Q[5] * (MPC_x_hor[2,5] - MPC_x_ref[5]) * (MPC_x_hor[2,5] - MPC_x_ref[5])) + (MPC_Q[6] * (MPC_x_hor[2,6] - MPC_x_ref[6]) * (MPC_x_hor[2,6] - MPC_x_ref[6])) + (MPC_Q[7] * (MPC_x_hor[2,7] - MPC_x_ref[7]) * (MPC_x_hor[2,7] - MPC_x_ref[7])) + (MPC_Q[8] * (MPC_x_hor[2,8] - MPC_x_ref[8]) * (MPC_x_hor[2,8] - MPC_x_ref[8])) + (MPC_R[1] * MPC_u_hor[2,1] * MPC_u_hor[2,1]) + (MPC_R[2] * MPC_u_hor[2,2] * MPC_u_hor[2,2]) + (MPC_R[3] * MPC_u_hor[2,3] * MPC_u_hor[2,3]) + (MPC_R[4] * MPC_u_hor[2,4] * MPC_u_hor[2,4]) + (MPC_R[5] * MPC_u_hor[2,5] * MPC_u_hor[2,5]) + (MPC_R[6] * MPC_u_hor[2,6] * MPC_u_hor[2,6]) + (MPC_S[1] * (MPC_u_hor[2,1] - MPC_u_hor[1,1]) * (MPC_u_hor[2,1] - MPC_u_hor[1,1])) + (MPC_S[2] * (MPC_u_hor[2,2] - MPC_u_hor[1,2]) * (MPC_u_hor[2,2] - MPC_u_hor[1,2])) + (MPC_S[3] * (MPC_u_hor[2,3] - MPC_u_hor[1,3]) * (MPC_u_hor[2,3] - MPC_u_hor[1,3])) + (MPC_S[4] * (MPC_u_hor[2,4] - MPC_u_hor[1,4]) * (MPC_u_hor[2,4] - MPC_u_hor[1,4])) + (MPC_S[5] * (MPC_u_hor[2,5] - MPC_u_hor[1,5]) * (MPC_u_hor[2,5] - MPC_u_hor[1,5])) + (MPC_S[6] * (MPC_u_hor[2,6] - MPC_u_hor[1,6]) * (MPC_u_hor[2,6] - MPC_u_hor[1,6]));

        (* Horizon Step h = 3 -> 4 *)
        MPC_x_hor[4,1] := (SS_A[1,1] * MPC_x_hor[3,1]) + (SS_A[1,2] * MPC_x_hor[3,2]) + (SS_A[1,3] * MPC_x_hor[3,3]) + (SS_A[1,4] * MPC_x_hor[3,4]) + (SS_A[1,5] * MPC_x_hor[3,5]) + (SS_A[1,6] * MPC_x_hor[3,6]) + (SS_A[1,7] * MPC_x_hor[3,7]) + (SS_A[1,8] * MPC_x_hor[3,8]) + (SS_B[1,1] * MPC_u_hor[3,1]) + (SS_B[1,2] * MPC_u_hor[3,2]) + (SS_B[1,3] * MPC_u_hor[3,3]) + (SS_B[1,4] * MPC_u_hor[3,4]) + (SS_B[1,5] * MPC_u_hor[3,5]) + (SS_B[1,6] * MPC_u_hor[3,6]);
        MPC_x_hor[4,2] := (SS_A[2,1] * MPC_x_hor[3,1]) + (SS_A[2,2] * MPC_x_hor[3,2]) + (SS_A[2,3] * MPC_x_hor[3,3]) + (SS_A[2,4] * MPC_x_hor[3,4]) + (SS_A[2,5] * MPC_x_hor[3,5]) + (SS_A[2,6] * MPC_x_hor[3,6]) + (SS_A[2,7] * MPC_x_hor[3,7]) + (SS_A[2,8] * MPC_x_hor[3,8]) + (SS_B[2,1] * MPC_u_hor[3,1]) + (SS_B[2,2] * MPC_u_hor[3,2]) + (SS_B[2,3] * MPC_u_hor[3,3]) + (SS_B[2,4] * MPC_u_hor[3,4]) + (SS_B[2,5] * MPC_u_hor[3,5]) + (SS_B[2,6] * MPC_u_hor[3,6]);
        MPC_x_hor[4,3] := (SS_A[3,1] * MPC_x_hor[3,1]) + (SS_A[3,2] * MPC_x_hor[3,2]) + (SS_A[3,3] * MPC_x_hor[3,3]) + (SS_A[3,4] * MPC_x_hor[3,4]) + (SS_A[3,5] * MPC_x_hor[3,5]) + (SS_A[3,6] * MPC_x_hor[3,6]) + (SS_A[3,7] * MPC_x_hor[3,7]) + (SS_A[3,8] * MPC_x_hor[3,8]) + (SS_B[3,1] * MPC_u_hor[3,1]) + (SS_B[3,2] * MPC_u_hor[3,2]) + (SS_B[3,3] * MPC_u_hor[3,3]) + (SS_B[3,4] * MPC_u_hor[3,4]) + (SS_B[3,5] * MPC_u_hor[3,5]) + (SS_B[3,6] * MPC_u_hor[3,6]);
        MPC_x_hor[4,4] := (SS_A[4,1] * MPC_x_hor[3,1]) + (SS_A[4,2] * MPC_x_hor[3,2]) + (SS_A[4,3] * MPC_x_hor[3,3]) + (SS_A[4,4] * MPC_x_hor[3,4]) + (SS_A[4,5] * MPC_x_hor[3,5]) + (SS_A[4,6] * MPC_x_hor[3,6]) + (SS_A[4,7] * MPC_x_hor[3,7]) + (SS_A[4,8] * MPC_x_hor[3,8]) + (SS_B[4,1] * MPC_u_hor[3,1]) + (SS_B[4,2] * MPC_u_hor[3,2]) + (SS_B[4,3] * MPC_u_hor[3,3]) + (SS_B[4,4] * MPC_u_hor[3,4]) + (SS_B[4,5] * MPC_u_hor[3,5]) + (SS_B[4,6] * MPC_u_hor[3,6]);
        MPC_x_hor[4,5] := (SS_A[5,1] * MPC_x_hor[3,1]) + (SS_A[5,2] * MPC_x_hor[3,2]) + (SS_A[5,3] * MPC_x_hor[3,3]) + (SS_A[5,4] * MPC_x_hor[3,4]) + (SS_A[5,5] * MPC_x_hor[3,5]) + (SS_A[5,6] * MPC_x_hor[3,6]) + (SS_A[5,7] * MPC_x_hor[3,7]) + (SS_A[5,8] * MPC_x_hor[3,8]) + (SS_B[5,1] * MPC_u_hor[3,1]) + (SS_B[5,2] * MPC_u_hor[3,2]) + (SS_B[5,3] * MPC_u_hor[3,3]) + (SS_B[5,4] * MPC_u_hor[3,4]) + (SS_B[5,5] * MPC_u_hor[3,5]) + (SS_B[5,6] * MPC_u_hor[3,6]);
        MPC_x_hor[4,6] := (SS_A[6,1] * MPC_x_hor[3,1]) + (SS_A[6,2] * MPC_x_hor[3,2]) + (SS_A[6,3] * MPC_x_hor[3,3]) + (SS_A[6,4] * MPC_x_hor[3,4]) + (SS_A[6,5] * MPC_x_hor[3,5]) + (SS_A[6,6] * MPC_x_hor[3,6]) + (SS_A[6,7] * MPC_x_hor[3,7]) + (SS_A[6,8] * MPC_x_hor[3,8]) + (SS_B[6,1] * MPC_u_hor[3,1]) + (SS_B[6,2] * MPC_u_hor[3,2]) + (SS_B[6,3] * MPC_u_hor[3,3]) + (SS_B[6,4] * MPC_u_hor[3,4]) + (SS_B[6,5] * MPC_u_hor[3,5]) + (SS_B[6,6] * MPC_u_hor[3,6]);
        MPC_x_hor[4,7] := (SS_A[7,1] * MPC_x_hor[3,1]) + (SS_A[7,2] * MPC_x_hor[3,2]) + (SS_A[7,3] * MPC_x_hor[3,3]) + (SS_A[7,4] * MPC_x_hor[3,4]) + (SS_A[7,5] * MPC_x_hor[3,5]) + (SS_A[7,6] * MPC_x_hor[3,6]) + (SS_A[7,7] * MPC_x_hor[3,7]) + (SS_A[7,8] * MPC_x_hor[3,8]) + (SS_B[7,1] * MPC_u_hor[3,1]) + (SS_B[7,2] * MPC_u_hor[3,2]) + (SS_B[7,3] * MPC_u_hor[3,3]) + (SS_B[7,4] * MPC_u_hor[3,4]) + (SS_B[7,5] * MPC_u_hor[3,5]) + (SS_B[7,6] * MPC_u_hor[3,6]);
        MPC_x_hor[4,8] := (SS_A[8,1] * MPC_x_hor[3,1]) + (SS_A[8,2] * MPC_x_hor[3,2]) + (SS_A[8,3] * MPC_x_hor[3,3]) + (SS_A[8,4] * MPC_x_hor[3,4]) + (SS_A[8,5] * MPC_x_hor[3,5]) + (SS_A[8,6] * MPC_x_hor[3,6]) + (SS_A[8,7] * MPC_x_hor[3,7]) + (SS_A[8,8] * MPC_x_hor[3,8]) + (SS_B[8,1] * MPC_u_hor[3,1]) + (SS_B[8,2] * MPC_u_hor[3,2]) + (SS_B[8,3] * MPC_u_hor[3,3]) + (SS_B[8,4] * MPC_u_hor[3,4]) + (SS_B[8,5] * MPC_u_hor[3,5]) + (SS_B[8,6] * MPC_u_hor[3,6]);
        MPC_Cost_J := MPC_Cost_J + (MPC_Q[1] * (MPC_x_hor[3,1] - MPC_x_ref[1]) * (MPC_x_hor[3,1] - MPC_x_ref[1])) + (MPC_Q[2] * (MPC_x_hor[3,2] - MPC_x_ref[2]) * (MPC_x_hor[3,2] - MPC_x_ref[2])) + (MPC_Q[3] * (MPC_x_hor[3,3] - MPC_x_ref[3]) * (MPC_x_hor[3,3] - MPC_x_ref[3])) + (MPC_Q[4] * (MPC_x_hor[3,4] - MPC_x_ref[4]) * (MPC_x_hor[3,4] - MPC_x_ref[4])) + (MPC_Q[5] * (MPC_x_hor[3,5] - MPC_x_ref[5]) * (MPC_x_hor[3,5] - MPC_x_ref[5])) + (MPC_Q[6] * (MPC_x_hor[3,6] - MPC_x_ref[6]) * (MPC_x_hor[3,6] - MPC_x_ref[6])) + (MPC_Q[7] * (MPC_x_hor[3,7] - MPC_x_ref[7]) * (MPC_x_hor[3,7] - MPC_x_ref[7])) + (MPC_Q[8] * (MPC_x_hor[3,8] - MPC_x_ref[8]) * (MPC_x_hor[3,8] - MPC_x_ref[8])) + (MPC_R[1] * MPC_u_hor[3,1] * MPC_u_hor[3,1]) + (MPC_R[2] * MPC_u_hor[3,2] * MPC_u_hor[3,2]) + (MPC_R[3] * MPC_u_hor[3,3] * MPC_u_hor[3,3]) + (MPC_R[4] * MPC_u_hor[3,4] * MPC_u_hor[3,4]) + (MPC_R[5] * MPC_u_hor[3,5] * MPC_u_hor[3,5]) + (MPC_R[6] * MPC_u_hor[3,6] * MPC_u_hor[3,6]) + (MPC_S[1] * (MPC_u_hor[3,1] - MPC_u_hor[2,1]) * (MPC_u_hor[3,1] - MPC_u_hor[2,1])) + (MPC_S[2] * (MPC_u_hor[3,2] - MPC_u_hor[2,2]) * (MPC_u_hor[3,2] - MPC_u_hor[2,2])) + (MPC_S[3] * (MPC_u_hor[3,3] - MPC_u_hor[2,3]) * (MPC_u_hor[3,3] - MPC_u_hor[2,3])) + (MPC_S[4] * (MPC_u_hor[3,4] - MPC_u_hor[2,4]) * (MPC_u_hor[3,4] - MPC_u_hor[2,4])) + (MPC_S[5] * (MPC_u_hor[3,5] - MPC_u_hor[2,5]) * (MPC_u_hor[3,5] - MPC_u_hor[2,5])) + (MPC_S[6] * (MPC_u_hor[3,6] - MPC_u_hor[2,6]) * (MPC_u_hor[3,6] - MPC_u_hor[2,6]));

        (* Horizon Step h = 4 -> 5 *)
        MPC_x_hor[5,1] := (SS_A[1,1] * MPC_x_hor[4,1]) + (SS_A[1,2] * MPC_x_hor[4,2]) + (SS_A[1,3] * MPC_x_hor[4,3]) + (SS_A[1,4] * MPC_x_hor[4,4]) + (SS_A[1,5] * MPC_x_hor[4,5]) + (SS_A[1,6] * MPC_x_hor[4,6]) + (SS_A[1,7] * MPC_x_hor[4,7]) + (SS_A[1,8] * MPC_x_hor[4,8]) + (SS_B[1,1] * MPC_u_hor[4,1]) + (SS_B[1,2] * MPC_u_hor[4,2]) + (SS_B[1,3] * MPC_u_hor[4,3]) + (SS_B[1,4] * MPC_u_hor[4,4]) + (SS_B[1,5] * MPC_u_hor[4,5]) + (SS_B[1,6] * MPC_u_hor[4,6]);
        MPC_x_hor[5,2] := (SS_A[2,1] * MPC_x_hor[4,1]) + (SS_A[2,2] * MPC_x_hor[4,2]) + (SS_A[2,3] * MPC_x_hor[4,3]) + (SS_A[2,4] * MPC_x_hor[4,4]) + (SS_A[2,5] * MPC_x_hor[4,5]) + (SS_A[2,6] * MPC_x_hor[4,6]) + (SS_A[2,7] * MPC_x_hor[4,7]) + (SS_A[2,8] * MPC_x_hor[4,8]) + (SS_B[2,1] * MPC_u_hor[4,1]) + (SS_B[2,2] * MPC_u_hor[4,2]) + (SS_B[2,3] * MPC_u_hor[4,3]) + (SS_B[2,4] * MPC_u_hor[4,4]) + (SS_B[2,5] * MPC_u_hor[4,5]) + (SS_B[2,6] * MPC_u_hor[4,6]);
        MPC_x_hor[5,3] := (SS_A[3,1] * MPC_x_hor[4,1]) + (SS_A[3,2] * MPC_x_hor[4,2]) + (SS_A[3,3] * MPC_x_hor[4,3]) + (SS_A[3,4] * MPC_x_hor[4,4]) + (SS_A[3,5] * MPC_x_hor[4,5]) + (SS_A[3,6] * MPC_x_hor[4,6]) + (SS_A[3,7] * MPC_x_hor[4,7]) + (SS_A[3,8] * MPC_x_hor[4,8]) + (SS_B[3,1] * MPC_u_hor[4,1]) + (SS_B[3,2] * MPC_u_hor[4,2]) + (SS_B[3,3] * MPC_u_hor[4,3]) + (SS_B[3,4] * MPC_u_hor[4,4]) + (SS_B[3,5] * MPC_u_hor[4,5]) + (SS_B[3,6] * MPC_u_hor[4,6]);
        MPC_x_hor[5,4] := (SS_A[4,1] * MPC_x_hor[4,1]) + (SS_A[4,2] * MPC_x_hor[4,2]) + (SS_A[4,3] * MPC_x_hor[4,3]) + (SS_A[4,4] * MPC_x_hor[4,4]) + (SS_A[4,5] * MPC_x_hor[4,5]) + (SS_A[4,6] * MPC_x_hor[4,6]) + (SS_A[4,7] * MPC_x_hor[4,7]) + (SS_A[4,8] * MPC_x_hor[4,8]) + (SS_B[4,1] * MPC_u_hor[4,1]) + (SS_B[4,2] * MPC_u_hor[4,2]) + (SS_B[4,3] * MPC_u_hor[4,3]) + (SS_B[4,4] * MPC_u_hor[4,4]) + (SS_B[4,5] * MPC_u_hor[4,5]) + (SS_B[4,6] * MPC_u_hor[4,6]);
        MPC_x_hor[5,5] := (SS_A[5,1] * MPC_x_hor[4,1]) + (SS_A[5,2] * MPC_x_hor[4,2]) + (SS_A[5,3] * MPC_x_hor[4,3]) + (SS_A[5,4] * MPC_x_hor[4,4]) + (SS_A[5,5] * MPC_x_hor[4,5]) + (SS_A[5,6] * MPC_x_hor[4,6]) + (SS_A[5,7] * MPC_x_hor[4,7]) + (SS_A[5,8] * MPC_x_hor[4,8]) + (SS_B[5,1] * MPC_u_hor[4,1]) + (SS_B[5,2] * MPC_u_hor[4,2]) + (SS_B[5,3] * MPC_u_hor[4,3]) + (SS_B[5,4] * MPC_u_hor[4,4]) + (SS_B[5,5] * MPC_u_hor[4,5]) + (SS_B[5,6] * MPC_u_hor[4,6]);
        MPC_x_hor[5,6] := (SS_A[6,1] * MPC_x_hor[4,1]) + (SS_A[6,2] * MPC_x_hor[4,2]) + (SS_A[6,3] * MPC_x_hor[4,3]) + (SS_A[6,4] * MPC_x_hor[4,4]) + (SS_A[6,5] * MPC_x_hor[4,5]) + (SS_A[6,6] * MPC_x_hor[4,6]) + (SS_A[6,7] * MPC_x_hor[4,7]) + (SS_A[6,8] * MPC_x_hor[4,8]) + (SS_B[6,1] * MPC_u_hor[4,1]) + (SS_B[6,2] * MPC_u_hor[4,2]) + (SS_B[6,3] * MPC_u_hor[4,3]) + (SS_B[6,4] * MPC_u_hor[4,4]) + (SS_B[6,5] * MPC_u_hor[4,5]) + (SS_B[6,6] * MPC_u_hor[4,6]);
        MPC_x_hor[5,7] := (SS_A[7,1] * MPC_x_hor[4,1]) + (SS_A[7,2] * MPC_x_hor[4,2]) + (SS_A[7,3] * MPC_x_hor[4,3]) + (SS_A[7,4] * MPC_x_hor[4,4]) + (SS_A[7,5] * MPC_x_hor[4,5]) + (SS_A[7,6] * MPC_x_hor[4,6]) + (SS_A[7,7] * MPC_x_hor[4,7]) + (SS_A[7,8] * MPC_x_hor[4,8]) + (SS_B[7,1] * MPC_u_hor[4,1]) + (SS_B[7,2] * MPC_u_hor[4,2]) + (SS_B[7,3] * MPC_u_hor[4,3]) + (SS_B[7,4] * MPC_u_hor[4,4]) + (SS_B[7,5] * MPC_u_hor[4,5]) + (SS_B[7,6] * MPC_u_hor[4,6]);
        MPC_x_hor[5,8] := (SS_A[8,1] * MPC_x_hor[4,1]) + (SS_A[8,2] * MPC_x_hor[4,2]) + (SS_A[8,3] * MPC_x_hor[4,3]) + (SS_A[8,4] * MPC_x_hor[4,4]) + (SS_A[8,5] * MPC_x_hor[4,5]) + (SS_A[8,6] * MPC_x_hor[4,6]) + (SS_A[8,7] * MPC_x_hor[4,7]) + (SS_A[8,8] * MPC_x_hor[4,8]) + (SS_B[8,1] * MPC_u_hor[4,1]) + (SS_B[8,2] * MPC_u_hor[4,2]) + (SS_B[8,3] * MPC_u_hor[4,3]) + (SS_B[8,4] * MPC_u_hor[4,4]) + (SS_B[8,5] * MPC_u_hor[4,5]) + (SS_B[8,6] * MPC_u_hor[4,6]);
        MPC_Cost_J := MPC_Cost_J + (MPC_Q[1] * (MPC_x_hor[4,1] - MPC_x_ref[1]) * (MPC_x_hor[4,1] - MPC_x_ref[1])) + (MPC_Q[2] * (MPC_x_hor[4,2] - MPC_x_ref[2]) * (MPC_x_hor[4,2] - MPC_x_ref[2])) + (MPC_Q[3] * (MPC_x_hor[4,3] - MPC_x_ref[3]) * (MPC_x_hor[4,3] - MPC_x_ref[3])) + (MPC_Q[4] * (MPC_x_hor[4,4] - MPC_x_ref[4]) * (MPC_x_hor[4,4] - MPC_x_ref[4])) + (MPC_Q[5] * (MPC_x_hor[4,5] - MPC_x_ref[5]) * (MPC_x_hor[4,5] - MPC_x_ref[5])) + (MPC_Q[6] * (MPC_x_hor[4,6] - MPC_x_ref[6]) * (MPC_x_hor[4,6] - MPC_x_ref[6])) + (MPC_Q[7] * (MPC_x_hor[4,7] - MPC_x_ref[7]) * (MPC_x_hor[4,7] - MPC_x_ref[7])) + (MPC_Q[8] * (MPC_x_hor[4,8] - MPC_x_ref[8]) * (MPC_x_hor[4,8] - MPC_x_ref[8])) + (MPC_R[1] * MPC_u_hor[4,1] * MPC_u_hor[4,1]) + (MPC_R[2] * MPC_u_hor[4,2] * MPC_u_hor[4,2]) + (MPC_R[3] * MPC_u_hor[4,3] * MPC_u_hor[4,3]) + (MPC_R[4] * MPC_u_hor[4,4] * MPC_u_hor[4,4]) + (MPC_R[5] * MPC_u_hor[4,5] * MPC_u_hor[4,5]) + (MPC_R[6] * MPC_u_hor[4,6] * MPC_u_hor[4,6]) + (MPC_S[1] * (MPC_u_hor[4,1] - MPC_u_hor[3,1]) * (MPC_u_hor[4,1] - MPC_u_hor[3,1])) + (MPC_S[2] * (MPC_u_hor[4,2] - MPC_u_hor[3,2]) * (MPC_u_hor[4,2] - MPC_u_hor[3,2])) + (MPC_S[3] * (MPC_u_hor[4,3] - MPC_u_hor[3,3]) * (MPC_u_hor[4,3] - MPC_u_hor[3,3])) + (MPC_S[4] * (MPC_u_hor[4,4] - MPC_u_hor[3,4]) * (MPC_u_hor[4,4] - MPC_u_hor[3,4])) + (MPC_S[5] * (MPC_u_hor[4,5] - MPC_u_hor[3,5]) * (MPC_u_hor[4,5] - MPC_u_hor[3,5])) + (MPC_S[6] * (MPC_u_hor[4,6] - MPC_u_hor[3,6]) * (MPC_u_hor[4,6] - MPC_u_hor[3,6]));

        (* Horizon Step h = 5 -> 6 *)
        MPC_x_hor[6,1] := (SS_A[1,1] * MPC_x_hor[5,1]) + (SS_A[1,2] * MPC_x_hor[5,2]) + (SS_A[1,3] * MPC_x_hor[5,3]) + (SS_A[1,4] * MPC_x_hor[5,4]) + (SS_A[1,5] * MPC_x_hor[5,5]) + (SS_A[1,6] * MPC_x_hor[5,6]) + (SS_A[1,7] * MPC_x_hor[5,7]) + (SS_A[1,8] * MPC_x_hor[5,8]) + (SS_B[1,1] * MPC_u_hor[5,1]) + (SS_B[1,2] * MPC_u_hor[5,2]) + (SS_B[1,3] * MPC_u_hor[5,3]) + (SS_B[1,4] * MPC_u_hor[5,4]) + (SS_B[1,5] * MPC_u_hor[5,5]) + (SS_B[1,6] * MPC_u_hor[5,6]);
        MPC_x_hor[6,2] := (SS_A[2,1] * MPC_x_hor[5,1]) + (SS_A[2,2] * MPC_x_hor[5,2]) + (SS_A[2,3] * MPC_x_hor[5,3]) + (SS_A[2,4] * MPC_x_hor[5,4]) + (SS_A[2,5] * MPC_x_hor[5,5]) + (SS_A[2,6] * MPC_x_hor[5,6]) + (SS_A[2,7] * MPC_x_hor[5,7]) + (SS_A[2,8] * MPC_x_hor[5,8]) + (SS_B[2,1] * MPC_u_hor[5,1]) + (SS_B[2,2] * MPC_u_hor[5,2]) + (SS_B[2,3] * MPC_u_hor[5,3]) + (SS_B[2,4] * MPC_u_hor[5,4]) + (SS_B[2,5] * MPC_u_hor[5,5]) + (SS_B[2,6] * MPC_u_hor[5,6]);
        MPC_x_hor[6,3] := (SS_A[3,1] * MPC_x_hor[5,1]) + (SS_A[3,2] * MPC_x_hor[5,2]) + (SS_A[3,3] * MPC_x_hor[5,3]) + (SS_A[3,4] * MPC_x_hor[5,4]) + (SS_A[3,5] * MPC_x_hor[5,5]) + (SS_A[3,6] * MPC_x_hor[5,6]) + (SS_A[3,7] * MPC_x_hor[5,7]) + (SS_A[3,8] * MPC_x_hor[5,8]) + (SS_B[3,1] * MPC_u_hor[5,1]) + (SS_B[3,2] * MPC_u_hor[5,2]) + (SS_B[3,3] * MPC_u_hor[5,3]) + (SS_B[3,4] * MPC_u_hor[5,4]) + (SS_B[3,5] * MPC_u_hor[5,5]) + (SS_B[3,6] * MPC_u_hor[5,6]);
        MPC_x_hor[6,4] := (SS_A[4,1] * MPC_x_hor[5,1]) + (SS_A[4,2] * MPC_x_hor[5,2]) + (SS_A[4,3] * MPC_x_hor[5,3]) + (SS_A[4,4] * MPC_x_hor[5,4]) + (SS_A[4,5] * MPC_x_hor[5,5]) + (SS_A[4,6] * MPC_x_hor[5,6]) + (SS_A[4,7] * MPC_x_hor[5,7]) + (SS_A[4,8] * MPC_x_hor[5,8]) + (SS_B[4,1] * MPC_u_hor[5,1]) + (SS_B[4,2] * MPC_u_hor[5,2]) + (SS_B[4,3] * MPC_u_hor[5,3]) + (SS_B[4,4] * MPC_u_hor[5,4]) + (SS_B[4,5] * MPC_u_hor[5,5]) + (SS_B[4,6] * MPC_u_hor[5,6]);
        MPC_x_hor[6,5] := (SS_A[5,1] * MPC_x_hor[5,1]) + (SS_A[5,2] * MPC_x_hor[5,2]) + (SS_A[5,3] * MPC_x_hor[5,3]) + (SS_A[5,4] * MPC_x_hor[5,4]) + (SS_A[5,5] * MPC_x_hor[5,5]) + (SS_A[5,6] * MPC_x_hor[5,6]) + (SS_A[5,7] * MPC_x_hor[5,7]) + (SS_A[5,8] * MPC_x_hor[5,8]) + (SS_B[5,1] * MPC_u_hor[5,1]) + (SS_B[5,2] * MPC_u_hor[5,2]) + (SS_B[5,3] * MPC_u_hor[5,3]) + (SS_B[5,4] * MPC_u_hor[5,4]) + (SS_B[5,5] * MPC_u_hor[5,5]) + (SS_B[5,6] * MPC_u_hor[5,6]);
        MPC_x_hor[6,6] := (SS_A[6,1] * MPC_x_hor[5,1]) + (SS_A[6,2] * MPC_x_hor[5,2]) + (SS_A[6,3] * MPC_x_hor[5,3]) + (SS_A[6,4] * MPC_x_hor[5,4]) + (SS_A[6,5] * MPC_x_hor[5,5]) + (SS_A[6,6] * MPC_x_hor[5,6]) + (SS_A[6,7] * MPC_x_hor[5,7]) + (SS_A[6,8] * MPC_x_hor[5,8]) + (SS_B[6,1] * MPC_u_hor[5,1]) + (SS_B[6,2] * MPC_u_hor[5,2]) + (SS_B[6,3] * MPC_u_hor[5,3]) + (SS_B[6,4] * MPC_u_hor[5,4]) + (SS_B[6,5] * MPC_u_hor[5,5]) + (SS_B[6,6] * MPC_u_hor[5,6]);
        MPC_x_hor[6,7] := (SS_A[7,1] * MPC_x_hor[5,1]) + (SS_A[7,2] * MPC_x_hor[5,2]) + (SS_A[7,3] * MPC_x_hor[5,3]) + (SS_A[7,4] * MPC_x_hor[5,4]) + (SS_A[7,5] * MPC_x_hor[5,5]) + (SS_A[7,6] * MPC_x_hor[5,6]) + (SS_A[7,7] * MPC_x_hor[5,7]) + (SS_A[7,8] * MPC_x_hor[5,8]) + (SS_B[7,1] * MPC_u_hor[5,1]) + (SS_B[7,2] * MPC_u_hor[5,2]) + (SS_B[7,3] * MPC_u_hor[5,3]) + (SS_B[7,4] * MPC_u_hor[5,4]) + (SS_B[7,5] * MPC_u_hor[5,5]) + (SS_B[7,6] * MPC_u_hor[5,6]);
        MPC_x_hor[6,8] := (SS_A[8,1] * MPC_x_hor[5,1]) + (SS_A[8,2] * MPC_x_hor[5,2]) + (SS_A[8,3] * MPC_x_hor[5,3]) + (SS_A[8,4] * MPC_x_hor[5,4]) + (SS_A[8,5] * MPC_x_hor[5,5]) + (SS_A[8,6] * MPC_x_hor[5,6]) + (SS_A[8,7] * MPC_x_hor[5,7]) + (SS_A[8,8] * MPC_x_hor[5,8]) + (SS_B[8,1] * MPC_u_hor[5,1]) + (SS_B[8,2] * MPC_u_hor[5,2]) + (SS_B[8,3] * MPC_u_hor[5,3]) + (SS_B[8,4] * MPC_u_hor[5,4]) + (SS_B[8,5] * MPC_u_hor[5,5]) + (SS_B[8,6] * MPC_u_hor[5,6]);
        MPC_Cost_J := MPC_Cost_J + (MPC_Q[1] * (MPC_x_hor[5,1] - MPC_x_ref[1]) * (MPC_x_hor[5,1] - MPC_x_ref[1])) + (MPC_Q[2] * (MPC_x_hor[5,2] - MPC_x_ref[2]) * (MPC_x_hor[5,2] - MPC_x_ref[2])) + (MPC_Q[3] * (MPC_x_hor[5,3] - MPC_x_ref[3]) * (MPC_x_hor[5,3] - MPC_x_ref[3])) + (MPC_Q[4] * (MPC_x_hor[5,4] - MPC_x_ref[4]) * (MPC_x_hor[5,4] - MPC_x_ref[4])) + (MPC_Q[5] * (MPC_x_hor[5,5] - MPC_x_ref[5]) * (MPC_x_hor[5,5] - MPC_x_ref[5])) + (MPC_Q[6] * (MPC_x_hor[5,6] - MPC_x_ref[6]) * (MPC_x_hor[5,6] - MPC_x_ref[6])) + (MPC_Q[7] * (MPC_x_hor[5,7] - MPC_x_ref[7]) * (MPC_x_hor[5,7] - MPC_x_ref[7])) + (MPC_Q[8] * (MPC_x_hor[5,8] - MPC_x_ref[8]) * (MPC_x_hor[5,8] - MPC_x_ref[8])) + (MPC_R[1] * MPC_u_hor[5,1] * MPC_u_hor[5,1]) + (MPC_R[2] * MPC_u_hor[5,2] * MPC_u_hor[5,2]) + (MPC_R[3] * MPC_u_hor[5,3] * MPC_u_hor[5,3]) + (MPC_R[4] * MPC_u_hor[5,4] * MPC_u_hor[5,4]) + (MPC_R[5] * MPC_u_hor[5,5] * MPC_u_hor[5,5]) + (MPC_R[6] * MPC_u_hor[5,6] * MPC_u_hor[5,6]) + (MPC_S[1] * (MPC_u_hor[5,1] - MPC_u_hor[4,1]) * (MPC_u_hor[5,1] - MPC_u_hor[4,1])) + (MPC_S[2] * (MPC_u_hor[5,2] - MPC_u_hor[4,2]) * (MPC_u_hor[5,2] - MPC_u_hor[4,2])) + (MPC_S[3] * (MPC_u_hor[5,3] - MPC_u_hor[4,3]) * (MPC_u_hor[5,3] - MPC_u_hor[4,3])) + (MPC_S[4] * (MPC_u_hor[5,4] - MPC_u_hor[4,4]) * (MPC_u_hor[5,4] - MPC_u_hor[4,4])) + (MPC_S[5] * (MPC_u_hor[5,5] - MPC_u_hor[4,5]) * (MPC_u_hor[5,5] - MPC_u_hor[4,5])) + (MPC_S[6] * (MPC_u_hor[5,6] - MPC_u_hor[4,6]) * (MPC_u_hor[5,6] - MPC_u_hor[4,6]));

        (* Horizon Step h = 6 -> 7 *)
        MPC_x_hor[7,1] := (SS_A[1,1] * MPC_x_hor[6,1]) + (SS_A[1,2] * MPC_x_hor[6,2]) + (SS_A[1,3] * MPC_x_hor[6,3]) + (SS_A[1,4] * MPC_x_hor[6,4]) + (SS_A[1,5] * MPC_x_hor[6,5]) + (SS_A[1,6] * MPC_x_hor[6,6]) + (SS_A[1,7] * MPC_x_hor[6,7]) + (SS_A[1,8] * MPC_x_hor[6,8]) + (SS_B[1,1] * MPC_u_hor[6,1]) + (SS_B[1,2] * MPC_u_hor[6,2]) + (SS_B[1,3] * MPC_u_hor[6,3]) + (SS_B[1,4] * MPC_u_hor[6,4]) + (SS_B[1,5] * MPC_u_hor[6,5]) + (SS_B[1,6] * MPC_u_hor[6,6]);
        MPC_x_hor[7,2] := (SS_A[2,1] * MPC_x_hor[6,1]) + (SS_A[2,2] * MPC_x_hor[6,2]) + (SS_A[2,3] * MPC_x_hor[6,3]) + (SS_A[2,4] * MPC_x_hor[6,4]) + (SS_A[2,5] * MPC_x_hor[6,5]) + (SS_A[2,6] * MPC_x_hor[6,6]) + (SS_A[2,7] * MPC_x_hor[6,7]) + (SS_A[2,8] * MPC_x_hor[6,8]) + (SS_B[2,1] * MPC_u_hor[6,1]) + (SS_B[2,2] * MPC_u_hor[6,2]) + (SS_B[2,3] * MPC_u_hor[6,3]) + (SS_B[2,4] * MPC_u_hor[6,4]) + (SS_B[2,5] * MPC_u_hor[6,5]) + (SS_B[2,6] * MPC_u_hor[6,6]);
        MPC_x_hor[7,3] := (SS_A[3,1] * MPC_x_hor[6,1]) + (SS_A[3,2] * MPC_x_hor[6,2]) + (SS_A[3,3] * MPC_x_hor[6,3]) + (SS_A[3,4] * MPC_x_hor[6,4]) + (SS_A[3,5] * MPC_x_hor[6,5]) + (SS_A[3,6] * MPC_x_hor[6,6]) + (SS_A[3,7] * MPC_x_hor[6,7]) + (SS_A[3,8] * MPC_x_hor[6,8]) + (SS_B[3,1] * MPC_u_hor[6,1]) + (SS_B[3,2] * MPC_u_hor[6,2]) + (SS_B[3,3] * MPC_u_hor[6,3]) + (SS_B[3,4] * MPC_u_hor[6,4]) + (SS_B[3,5] * MPC_u_hor[6,5]) + (SS_B[3,6] * MPC_u_hor[6,6]);
        MPC_x_hor[7,4] := (SS_A[4,1] * MPC_x_hor[6,1]) + (SS_A[4,2] * MPC_x_hor[6,2]) + (SS_A[4,3] * MPC_x_hor[6,3]) + (SS_A[4,4] * MPC_x_hor[6,4]) + (SS_A[4,5] * MPC_x_hor[6,5]) + (SS_A[4,6] * MPC_x_hor[6,6]) + (SS_A[4,7] * MPC_x_hor[6,7]) + (SS_A[4,8] * MPC_x_hor[6,8]) + (SS_B[4,1] * MPC_u_hor[6,1]) + (SS_B[4,2] * MPC_u_hor[6,2]) + (SS_B[4,3] * MPC_u_hor[6,3]) + (SS_B[4,4] * MPC_u_hor[6,4]) + (SS_B[4,5] * MPC_u_hor[6,5]) + (SS_B[4,6] * MPC_u_hor[6,6]);
        MPC_x_hor[7,5] := (SS_A[5,1] * MPC_x_hor[6,1]) + (SS_A[5,2] * MPC_x_hor[6,2]) + (SS_A[5,3] * MPC_x_hor[6,3]) + (SS_A[5,4] * MPC_x_hor[6,4]) + (SS_A[5,5] * MPC_x_hor[6,5]) + (SS_A[5,6] * MPC_x_hor[6,6]) + (SS_A[5,7] * MPC_x_hor[6,7]) + (SS_A[5,8] * MPC_x_hor[6,8]) + (SS_B[5,1] * MPC_u_hor[6,1]) + (SS_B[5,2] * MPC_u_hor[6,2]) + (SS_B[5,3] * MPC_u_hor[6,3]) + (SS_B[5,4] * MPC_u_hor[6,4]) + (SS_B[5,5] * MPC_u_hor[6,5]) + (SS_B[5,6] * MPC_u_hor[6,6]);
        MPC_x_hor[7,6] := (SS_A[6,1] * MPC_x_hor[6,1]) + (SS_A[6,2] * MPC_x_hor[6,2]) + (SS_A[6,3] * MPC_x_hor[6,3]) + (SS_A[6,4] * MPC_x_hor[6,4]) + (SS_A[6,5] * MPC_x_hor[6,5]) + (SS_A[6,6] * MPC_x_hor[6,6]) + (SS_A[6,7] * MPC_x_hor[6,7]) + (SS_A[6,8] * MPC_x_hor[6,8]) + (SS_B[6,1] * MPC_u_hor[6,1]) + (SS_B[6,2] * MPC_u_hor[6,2]) + (SS_B[6,3] * MPC_u_hor[6,3]) + (SS_B[6,4] * MPC_u_hor[6,4]) + (SS_B[6,5] * MPC_u_hor[6,5]) + (SS_B[6,6] * MPC_u_hor[6,6]);
        MPC_x_hor[7,7] := (SS_A[7,1] * MPC_x_hor[6,1]) + (SS_A[7,2] * MPC_x_hor[6,2]) + (SS_A[7,3] * MPC_x_hor[6,3]) + (SS_A[7,4] * MPC_x_hor[6,4]) + (SS_A[7,5] * MPC_x_hor[6,5]) + (SS_A[7,6] * MPC_x_hor[6,6]) + (SS_A[7,7] * MPC_x_hor[6,7]) + (SS_A[7,8] * MPC_x_hor[6,8]) + (SS_B[7,1] * MPC_u_hor[6,1]) + (SS_B[7,2] * MPC_u_hor[6,2]) + (SS_B[7,3] * MPC_u_hor[6,3]) + (SS_B[7,4] * MPC_u_hor[6,4]) + (SS_B[7,5] * MPC_u_hor[6,5]) + (SS_B[7,6] * MPC_u_hor[6,6]);
        MPC_x_hor[7,8] := (SS_A[8,1] * MPC_x_hor[6,1]) + (SS_A[8,2] * MPC_x_hor[6,2]) + (SS_A[8,3] * MPC_x_hor[6,3]) + (SS_A[8,4] * MPC_x_hor[6,4]) + (SS_A[8,5] * MPC_x_hor[6,5]) + (SS_A[8,6] * MPC_x_hor[6,6]) + (SS_A[8,7] * MPC_x_hor[6,7]) + (SS_A[8,8] * MPC_x_hor[6,8]) + (SS_B[8,1] * MPC_u_hor[6,1]) + (SS_B[8,2] * MPC_u_hor[6,2]) + (SS_B[8,3] * MPC_u_hor[6,3]) + (SS_B[8,4] * MPC_u_hor[6,4]) + (SS_B[8,5] * MPC_u_hor[6,5]) + (SS_B[8,6] * MPC_u_hor[6,6]);
        MPC_Cost_J := MPC_Cost_J + (MPC_Q[1] * (MPC_x_hor[6,1] - MPC_x_ref[1]) * (MPC_x_hor[6,1] - MPC_x_ref[1])) + (MPC_Q[2] * (MPC_x_hor[6,2] - MPC_x_ref[2]) * (MPC_x_hor[6,2] - MPC_x_ref[2])) + (MPC_Q[3] * (MPC_x_hor[6,3] - MPC_x_ref[3]) * (MPC_x_hor[6,3] - MPC_x_ref[3])) + (MPC_Q[4] * (MPC_x_hor[6,4] - MPC_x_ref[4]) * (MPC_x_hor[6,4] - MPC_x_ref[4])) + (MPC_Q[5] * (MPC_x_hor[6,5] - MPC_x_ref[5]) * (MPC_x_hor[6,5] - MPC_x_ref[5])) + (MPC_Q[6] * (MPC_x_hor[6,6] - MPC_x_ref[6]) * (MPC_x_hor[6,6] - MPC_x_ref[6])) + (MPC_Q[7] * (MPC_x_hor[6,7] - MPC_x_ref[7]) * (MPC_x_hor[6,7] - MPC_x_ref[7])) + (MPC_Q[8] * (MPC_x_hor[6,8] - MPC_x_ref[8]) * (MPC_x_hor[6,8] - MPC_x_ref[8])) + (MPC_R[1] * MPC_u_hor[6,1] * MPC_u_hor[6,1]) + (MPC_R[2] * MPC_u_hor[6,2] * MPC_u_hor[6,2]) + (MPC_R[3] * MPC_u_hor[6,3] * MPC_u_hor[6,3]) + (MPC_R[4] * MPC_u_hor[6,4] * MPC_u_hor[6,4]) + (MPC_R[5] * MPC_u_hor[6,5] * MPC_u_hor[6,5]) + (MPC_R[6] * MPC_u_hor[6,6] * MPC_u_hor[6,6]) + (MPC_S[1] * (MPC_u_hor[6,1] - MPC_u_hor[5,1]) * (MPC_u_hor[6,1] - MPC_u_hor[5,1])) + (MPC_S[2] * (MPC_u_hor[6,2] - MPC_u_hor[5,2]) * (MPC_u_hor[6,2] - MPC_u_hor[5,2])) + (MPC_S[3] * (MPC_u_hor[6,3] - MPC_u_hor[5,3]) * (MPC_u_hor[6,3] - MPC_u_hor[5,3])) + (MPC_S[4] * (MPC_u_hor[6,4] - MPC_u_hor[5,4]) * (MPC_u_hor[6,4] - MPC_u_hor[5,4])) + (MPC_S[5] * (MPC_u_hor[6,5] - MPC_u_hor[5,5]) * (MPC_u_hor[6,5] - MPC_u_hor[5,5])) + (MPC_S[6] * (MPC_u_hor[6,6] - MPC_u_hor[5,6]) * (MPC_u_hor[6,6] - MPC_u_hor[5,6]));

        (* Horizon Step h = 7 -> 8 *)
        MPC_x_hor[8,1] := (SS_A[1,1] * MPC_x_hor[7,1]) + (SS_A[1,2] * MPC_x_hor[7,2]) + (SS_A[1,3] * MPC_x_hor[7,3]) + (SS_A[1,4] * MPC_x_hor[7,4]) + (SS_A[1,5] * MPC_x_hor[7,5]) + (SS_A[1,6] * MPC_x_hor[7,6]) + (SS_A[1,7] * MPC_x_hor[7,7]) + (SS_A[1,8] * MPC_x_hor[7,8]) + (SS_B[1,1] * MPC_u_hor[7,1]) + (SS_B[1,2] * MPC_u_hor[7,2]) + (SS_B[1,3] * MPC_u_hor[7,3]) + (SS_B[1,4] * MPC_u_hor[7,4]) + (SS_B[1,5] * MPC_u_hor[7,5]) + (SS_B[1,6] * MPC_u_hor[7,6]);
        MPC_x_hor[8,2] := (SS_A[2,1] * MPC_x_hor[7,1]) + (SS_A[2,2] * MPC_x_hor[7,2]) + (SS_A[2,3] * MPC_x_hor[7,3]) + (SS_A[2,4] * MPC_x_hor[7,4]) + (SS_A[2,5] * MPC_x_hor[7,5]) + (SS_A[2,6] * MPC_x_hor[7,6]) + (SS_A[2,7] * MPC_x_hor[7,7]) + (SS_A[2,8] * MPC_x_hor[7,8]) + (SS_B[2,1] * MPC_u_hor[7,1]) + (SS_B[2,2] * MPC_u_hor[7,2]) + (SS_B[2,3] * MPC_u_hor[7,3]) + (SS_B[2,4] * MPC_u_hor[7,4]) + (SS_B[2,5] * MPC_u_hor[7,5]) + (SS_B[2,6] * MPC_u_hor[7,6]);
        MPC_x_hor[8,3] := (SS_A[3,1] * MPC_x_hor[7,1]) + (SS_A[3,2] * MPC_x_hor[7,2]) + (SS_A[3,3] * MPC_x_hor[7,3]) + (SS_A[3,4] * MPC_x_hor[7,4]) + (SS_A[3,5] * MPC_x_hor[7,5]) + (SS_A[3,6] * MPC_x_hor[7,6]) + (SS_A[3,7] * MPC_x_hor[7,7]) + (SS_A[3,8] * MPC_x_hor[7,8]) + (SS_B[3,1] * MPC_u_hor[7,1]) + (SS_B[3,2] * MPC_u_hor[7,2]) + (SS_B[3,3] * MPC_u_hor[7,3]) + (SS_B[3,4] * MPC_u_hor[7,4]) + (SS_B[3,5] * MPC_u_hor[7,5]) + (SS_B[3,6] * MPC_u_hor[7,6]);
        MPC_x_hor[8,4] := (SS_A[4,1] * MPC_x_hor[7,1]) + (SS_A[4,2] * MPC_x_hor[7,2]) + (SS_A[4,3] * MPC_x_hor[7,3]) + (SS_A[4,4] * MPC_x_hor[7,4]) + (SS_A[4,5] * MPC_x_hor[7,5]) + (SS_A[4,6] * MPC_x_hor[7,6]) + (SS_A[4,7] * MPC_x_hor[7,7]) + (SS_A[4,8] * MPC_x_hor[7,8]) + (SS_B[4,1] * MPC_u_hor[7,1]) + (SS_B[4,2] * MPC_u_hor[7,2]) + (SS_B[4,3] * MPC_u_hor[7,3]) + (SS_B[4,4] * MPC_u_hor[7,4]) + (SS_B[4,5] * MPC_u_hor[7,5]) + (SS_B[4,6] * MPC_u_hor[7,6]);
        MPC_x_hor[8,5] := (SS_A[5,1] * MPC_x_hor[7,1]) + (SS_A[5,2] * MPC_x_hor[7,2]) + (SS_A[5,3] * MPC_x_hor[7,3]) + (SS_A[5,4] * MPC_x_hor[7,4]) + (SS_A[5,5] * MPC_x_hor[7,5]) + (SS_A[5,6] * MPC_x_hor[7,6]) + (SS_A[5,7] * MPC_x_hor[7,7]) + (SS_A[5,8] * MPC_x_hor[7,8]) + (SS_B[5,1] * MPC_u_hor[7,1]) + (SS_B[5,2] * MPC_u_hor[7,2]) + (SS_B[5,3] * MPC_u_hor[7,3]) + (SS_B[5,4] * MPC_u_hor[7,4]) + (SS_B[5,5] * MPC_u_hor[7,5]) + (SS_B[5,6] * MPC_u_hor[7,6]);
        MPC_x_hor[8,6] := (SS_A[6,1] * MPC_x_hor[7,1]) + (SS_A[6,2] * MPC_x_hor[7,2]) + (SS_A[6,3] * MPC_x_hor[7,3]) + (SS_A[6,4] * MPC_x_hor[7,4]) + (SS_A[6,5] * MPC_x_hor[7,5]) + (SS_A[6,6] * MPC_x_hor[7,6]) + (SS_A[6,7] * MPC_x_hor[7,7]) + (SS_A[6,8] * MPC_x_hor[7,8]) + (SS_B[6,1] * MPC_u_hor[7,1]) + (SS_B[6,2] * MPC_u_hor[7,2]) + (SS_B[6,3] * MPC_u_hor[7,3]) + (SS_B[6,4] * MPC_u_hor[7,4]) + (SS_B[6,5] * MPC_u_hor[7,5]) + (SS_B[6,6] * MPC_u_hor[7,6]);
        MPC_x_hor[8,7] := (SS_A[7,1] * MPC_x_hor[7,1]) + (SS_A[7,2] * MPC_x_hor[7,2]) + (SS_A[7,3] * MPC_x_hor[7,3]) + (SS_A[7,4] * MPC_x_hor[7,4]) + (SS_A[7,5] * MPC_x_hor[7,5]) + (SS_A[7,6] * MPC_x_hor[7,6]) + (SS_A[7,7] * MPC_x_hor[7,7]) + (SS_A[7,8] * MPC_x_hor[7,8]) + (SS_B[7,1] * MPC_u_hor[7,1]) + (SS_B[7,2] * MPC_u_hor[7,2]) + (SS_B[7,3] * MPC_u_hor[7,3]) + (SS_B[7,4] * MPC_u_hor[7,4]) + (SS_B[7,5] * MPC_u_hor[7,5]) + (SS_B[7,6] * MPC_u_hor[7,6]);
        MPC_x_hor[8,8] := (SS_A[8,1] * MPC_x_hor[7,1]) + (SS_A[8,2] * MPC_x_hor[7,2]) + (SS_A[8,3] * MPC_x_hor[7,3]) + (SS_A[8,4] * MPC_x_hor[7,4]) + (SS_A[8,5] * MPC_x_hor[7,5]) + (SS_A[8,6] * MPC_x_hor[7,6]) + (SS_A[8,7] * MPC_x_hor[7,7]) + (SS_A[8,8] * MPC_x_hor[7,8]) + (SS_B[8,1] * MPC_u_hor[7,1]) + (SS_B[8,2] * MPC_u_hor[7,2]) + (SS_B[8,3] * MPC_u_hor[7,3]) + (SS_B[8,4] * MPC_u_hor[7,4]) + (SS_B[8,5] * MPC_u_hor[7,5]) + (SS_B[8,6] * MPC_u_hor[7,6]);
        MPC_Cost_J := MPC_Cost_J + (MPC_Q[1] * (MPC_x_hor[7,1] - MPC_x_ref[1]) * (MPC_x_hor[7,1] - MPC_x_ref[1])) + (MPC_Q[2] * (MPC_x_hor[7,2] - MPC_x_ref[2]) * (MPC_x_hor[7,2] - MPC_x_ref[2])) + (MPC_Q[3] * (MPC_x_hor[7,3] - MPC_x_ref[3]) * (MPC_x_hor[7,3] - MPC_x_ref[3])) + (MPC_Q[4] * (MPC_x_hor[7,4] - MPC_x_ref[4]) * (MPC_x_hor[7,4] - MPC_x_ref[4])) + (MPC_Q[5] * (MPC_x_hor[7,5] - MPC_x_ref[5]) * (MPC_x_hor[7,5] - MPC_x_ref[5])) + (MPC_Q[6] * (MPC_x_hor[7,6] - MPC_x_ref[6]) * (MPC_x_hor[7,6] - MPC_x_ref[6])) + (MPC_Q[7] * (MPC_x_hor[7,7] - MPC_x_ref[7]) * (MPC_x_hor[7,7] - MPC_x_ref[7])) + (MPC_Q[8] * (MPC_x_hor[7,8] - MPC_x_ref[8]) * (MPC_x_hor[7,8] - MPC_x_ref[8])) + (MPC_R[1] * MPC_u_hor[7,1] * MPC_u_hor[7,1]) + (MPC_R[2] * MPC_u_hor[7,2] * MPC_u_hor[7,2]) + (MPC_R[3] * MPC_u_hor[7,3] * MPC_u_hor[7,3]) + (MPC_R[4] * MPC_u_hor[7,4] * MPC_u_hor[7,4]) + (MPC_R[5] * MPC_u_hor[7,5] * MPC_u_hor[7,5]) + (MPC_R[6] * MPC_u_hor[7,6] * MPC_u_hor[7,6]) + (MPC_S[1] * (MPC_u_hor[7,1] - MPC_u_hor[6,1]) * (MPC_u_hor[7,1] - MPC_u_hor[6,1])) + (MPC_S[2] * (MPC_u_hor[7,2] - MPC_u_hor[6,2]) * (MPC_u_hor[7,2] - MPC_u_hor[6,2])) + (MPC_S[3] * (MPC_u_hor[7,3] - MPC_u_hor[6,3]) * (MPC_u_hor[7,3] - MPC_u_hor[6,3])) + (MPC_S[4] * (MPC_u_hor[7,4] - MPC_u_hor[6,4]) * (MPC_u_hor[7,4] - MPC_u_hor[6,4])) + (MPC_S[5] * (MPC_u_hor[7,5] - MPC_u_hor[6,5]) * (MPC_u_hor[7,5] - MPC_u_hor[6,5])) + (MPC_S[6] * (MPC_u_hor[7,6] - MPC_u_hor[6,6]) * (MPC_u_hor[7,6] - MPC_u_hor[6,6]));

        (* B. Terminal Horizon Cost (h = 8) & Terminal Adjoint Co-State Initialization *)
        MPC_Cost_J := MPC_Cost_J + (MPC_P[1] * (MPC_x_hor[8,1] - MPC_x_ref[1]) * (MPC_x_hor[8,1] - MPC_x_ref[1])) + (MPC_P[2] * (MPC_x_hor[8,2] - MPC_x_ref[2]) * (MPC_x_hor[8,2] - MPC_x_ref[2])) + (MPC_P[3] * (MPC_x_hor[8,3] - MPC_x_ref[3]) * (MPC_x_hor[8,3] - MPC_x_ref[3])) + (MPC_P[4] * (MPC_x_hor[8,4] - MPC_x_ref[4]) * (MPC_x_hor[8,4] - MPC_x_ref[4])) + (MPC_P[5] * (MPC_x_hor[8,5] - MPC_x_ref[5]) * (MPC_x_hor[8,5] - MPC_x_ref[5])) + (MPC_P[6] * (MPC_x_hor[8,6] - MPC_x_ref[6]) * (MPC_x_hor[8,6] - MPC_x_ref[6])) + (MPC_P[7] * (MPC_x_hor[8,7] - MPC_x_ref[7]) * (MPC_x_hor[8,7] - MPC_x_ref[7])) + (MPC_P[8] * (MPC_x_hor[8,8] - MPC_x_ref[8]) * (MPC_x_hor[8,8] - MPC_x_ref[8]));
        MPC_lam_hor[8,1] := 2.0 * MPC_P[1] * (MPC_x_hor[8,1] - MPC_x_ref[1]);
        MPC_lam_hor[8,2] := 2.0 * MPC_P[2] * (MPC_x_hor[8,2] - MPC_x_ref[2]);
        MPC_lam_hor[8,3] := 2.0 * MPC_P[3] * (MPC_x_hor[8,3] - MPC_x_ref[3]);
        MPC_lam_hor[8,4] := 2.0 * MPC_P[4] * (MPC_x_hor[8,4] - MPC_x_ref[4]);
        MPC_lam_hor[8,5] := 2.0 * MPC_P[5] * (MPC_x_hor[8,5] - MPC_x_ref[5]);
        MPC_lam_hor[8,6] := 2.0 * MPC_P[6] * (MPC_x_hor[8,6] - MPC_x_ref[6]);
        MPC_lam_hor[8,7] := 2.0 * MPC_P[7] * (MPC_x_hor[8,7] - MPC_x_ref[7]);
        MPC_lam_hor[8,8] := 2.0 * MPC_P[8] * (MPC_x_hor[8,8] - MPC_x_ref[8]);

        (* C. Explicitly Unrolled Backward Adjoint Co-State Sweep (h = 7 down to 0) *)
        (* Backward Adjoint Step h = 7 *)
        MPC_grad_u[7,1] := (2.0 * MPC_R[1] * MPC_u_hor[7,1]) + 2.0 * MPC_S[1] * (MPC_u_hor[7,1] - MPC_u_hor[6,1]) + (SS_B[1,1] * MPC_lam_hor[8,1]) + (SS_B[2,1] * MPC_lam_hor[8,2]) + (SS_B[3,1] * MPC_lam_hor[8,3]) + (SS_B[4,1] * MPC_lam_hor[8,4]) + (SS_B[5,1] * MPC_lam_hor[8,5]) + (SS_B[6,1] * MPC_lam_hor[8,6]) + (SS_B[7,1] * MPC_lam_hor[8,7]) + (SS_B[8,1] * MPC_lam_hor[8,8]);
        MPC_grad_u[7,2] := (2.0 * MPC_R[2] * MPC_u_hor[7,2]) + 2.0 * MPC_S[2] * (MPC_u_hor[7,2] - MPC_u_hor[6,2]) + (SS_B[1,2] * MPC_lam_hor[8,1]) + (SS_B[2,2] * MPC_lam_hor[8,2]) + (SS_B[3,2] * MPC_lam_hor[8,3]) + (SS_B[4,2] * MPC_lam_hor[8,4]) + (SS_B[5,2] * MPC_lam_hor[8,5]) + (SS_B[6,2] * MPC_lam_hor[8,6]) + (SS_B[7,2] * MPC_lam_hor[8,7]) + (SS_B[8,2] * MPC_lam_hor[8,8]);
        MPC_grad_u[7,3] := (2.0 * MPC_R[3] * MPC_u_hor[7,3]) + 2.0 * MPC_S[3] * (MPC_u_hor[7,3] - MPC_u_hor[6,3]) + (SS_B[1,3] * MPC_lam_hor[8,1]) + (SS_B[2,3] * MPC_lam_hor[8,2]) + (SS_B[3,3] * MPC_lam_hor[8,3]) + (SS_B[4,3] * MPC_lam_hor[8,4]) + (SS_B[5,3] * MPC_lam_hor[8,5]) + (SS_B[6,3] * MPC_lam_hor[8,6]) + (SS_B[7,3] * MPC_lam_hor[8,7]) + (SS_B[8,3] * MPC_lam_hor[8,8]);
        MPC_grad_u[7,4] := (2.0 * MPC_R[4] * MPC_u_hor[7,4]) + 2.0 * MPC_S[4] * (MPC_u_hor[7,4] - MPC_u_hor[6,4]) + (SS_B[1,4] * MPC_lam_hor[8,1]) + (SS_B[2,4] * MPC_lam_hor[8,2]) + (SS_B[3,4] * MPC_lam_hor[8,3]) + (SS_B[4,4] * MPC_lam_hor[8,4]) + (SS_B[5,4] * MPC_lam_hor[8,5]) + (SS_B[6,4] * MPC_lam_hor[8,6]) + (SS_B[7,4] * MPC_lam_hor[8,7]) + (SS_B[8,4] * MPC_lam_hor[8,8]);
        MPC_grad_u[7,5] := (2.0 * MPC_R[5] * MPC_u_hor[7,5]) + 2.0 * MPC_S[5] * (MPC_u_hor[7,5] - MPC_u_hor[6,5]) + (SS_B[1,5] * MPC_lam_hor[8,1]) + (SS_B[2,5] * MPC_lam_hor[8,2]) + (SS_B[3,5] * MPC_lam_hor[8,3]) + (SS_B[4,5] * MPC_lam_hor[8,4]) + (SS_B[5,5] * MPC_lam_hor[8,5]) + (SS_B[6,5] * MPC_lam_hor[8,6]) + (SS_B[7,5] * MPC_lam_hor[8,7]) + (SS_B[8,5] * MPC_lam_hor[8,8]);
        MPC_grad_u[7,6] := (2.0 * MPC_R[6] * MPC_u_hor[7,6]) + 2.0 * MPC_S[6] * (MPC_u_hor[7,6] - MPC_u_hor[6,6]) + (SS_B[1,6] * MPC_lam_hor[8,1]) + (SS_B[2,6] * MPC_lam_hor[8,2]) + (SS_B[3,6] * MPC_lam_hor[8,3]) + (SS_B[4,6] * MPC_lam_hor[8,4]) + (SS_B[5,6] * MPC_lam_hor[8,5]) + (SS_B[6,6] * MPC_lam_hor[8,6]) + (SS_B[7,6] * MPC_lam_hor[8,7]) + (SS_B[8,6] * MPC_lam_hor[8,8]);
        MPC_lam_hor[7,1] := (2.0 * MPC_Q[1] * (MPC_x_hor[7,1] - MPC_x_ref[1])) + (SS_A[1,1] * MPC_lam_hor[8,1]) + (SS_A[2,1] * MPC_lam_hor[8,2]) + (SS_A[3,1] * MPC_lam_hor[8,3]) + (SS_A[4,1] * MPC_lam_hor[8,4]) + (SS_A[5,1] * MPC_lam_hor[8,5]) + (SS_A[6,1] * MPC_lam_hor[8,6]) + (SS_A[7,1] * MPC_lam_hor[8,7]) + (SS_A[8,1] * MPC_lam_hor[8,8]);
        MPC_lam_hor[7,2] := (2.0 * MPC_Q[2] * (MPC_x_hor[7,2] - MPC_x_ref[2])) + (SS_A[1,2] * MPC_lam_hor[8,1]) + (SS_A[2,2] * MPC_lam_hor[8,2]) + (SS_A[3,2] * MPC_lam_hor[8,3]) + (SS_A[4,2] * MPC_lam_hor[8,4]) + (SS_A[5,2] * MPC_lam_hor[8,5]) + (SS_A[6,2] * MPC_lam_hor[8,6]) + (SS_A[7,2] * MPC_lam_hor[8,7]) + (SS_A[8,2] * MPC_lam_hor[8,8]);
        MPC_lam_hor[7,3] := (2.0 * MPC_Q[3] * (MPC_x_hor[7,3] - MPC_x_ref[3])) + (SS_A[1,3] * MPC_lam_hor[8,1]) + (SS_A[2,3] * MPC_lam_hor[8,2]) + (SS_A[3,3] * MPC_lam_hor[8,3]) + (SS_A[4,3] * MPC_lam_hor[8,4]) + (SS_A[5,3] * MPC_lam_hor[8,5]) + (SS_A[6,3] * MPC_lam_hor[8,6]) + (SS_A[7,3] * MPC_lam_hor[8,7]) + (SS_A[8,3] * MPC_lam_hor[8,8]);
        MPC_lam_hor[7,4] := (2.0 * MPC_Q[4] * (MPC_x_hor[7,4] - MPC_x_ref[4])) + (SS_A[1,4] * MPC_lam_hor[8,1]) + (SS_A[2,4] * MPC_lam_hor[8,2]) + (SS_A[3,4] * MPC_lam_hor[8,3]) + (SS_A[4,4] * MPC_lam_hor[8,4]) + (SS_A[5,4] * MPC_lam_hor[8,5]) + (SS_A[6,4] * MPC_lam_hor[8,6]) + (SS_A[7,4] * MPC_lam_hor[8,7]) + (SS_A[8,4] * MPC_lam_hor[8,8]);
        MPC_lam_hor[7,5] := (2.0 * MPC_Q[5] * (MPC_x_hor[7,5] - MPC_x_ref[5])) + (SS_A[1,5] * MPC_lam_hor[8,1]) + (SS_A[2,5] * MPC_lam_hor[8,2]) + (SS_A[3,5] * MPC_lam_hor[8,3]) + (SS_A[4,5] * MPC_lam_hor[8,4]) + (SS_A[5,5] * MPC_lam_hor[8,5]) + (SS_A[6,5] * MPC_lam_hor[8,6]) + (SS_A[7,5] * MPC_lam_hor[8,7]) + (SS_A[8,5] * MPC_lam_hor[8,8]);
        MPC_lam_hor[7,6] := (2.0 * MPC_Q[6] * (MPC_x_hor[7,6] - MPC_x_ref[6])) + (SS_A[1,6] * MPC_lam_hor[8,1]) + (SS_A[2,6] * MPC_lam_hor[8,2]) + (SS_A[3,6] * MPC_lam_hor[8,3]) + (SS_A[4,6] * MPC_lam_hor[8,4]) + (SS_A[5,6] * MPC_lam_hor[8,5]) + (SS_A[6,6] * MPC_lam_hor[8,6]) + (SS_A[7,6] * MPC_lam_hor[8,7]) + (SS_A[8,6] * MPC_lam_hor[8,8]);
        MPC_lam_hor[7,7] := (2.0 * MPC_Q[7] * (MPC_x_hor[7,7] - MPC_x_ref[7])) + (SS_A[1,7] * MPC_lam_hor[8,1]) + (SS_A[2,7] * MPC_lam_hor[8,2]) + (SS_A[3,7] * MPC_lam_hor[8,3]) + (SS_A[4,7] * MPC_lam_hor[8,4]) + (SS_A[5,7] * MPC_lam_hor[8,5]) + (SS_A[6,7] * MPC_lam_hor[8,6]) + (SS_A[7,7] * MPC_lam_hor[8,7]) + (SS_A[8,7] * MPC_lam_hor[8,8]);
        MPC_lam_hor[7,8] := (2.0 * MPC_Q[8] * (MPC_x_hor[7,8] - MPC_x_ref[8])) + (SS_A[1,8] * MPC_lam_hor[8,1]) + (SS_A[2,8] * MPC_lam_hor[8,2]) + (SS_A[3,8] * MPC_lam_hor[8,3]) + (SS_A[4,8] * MPC_lam_hor[8,4]) + (SS_A[5,8] * MPC_lam_hor[8,5]) + (SS_A[6,8] * MPC_lam_hor[8,6]) + (SS_A[7,8] * MPC_lam_hor[8,7]) + (SS_A[8,8] * MPC_lam_hor[8,8]);

        (* Backward Adjoint Step h = 6 *)
        MPC_grad_u[6,1] := (2.0 * MPC_R[1] * MPC_u_hor[6,1]) + 2.0 * MPC_S[1] * (MPC_u_hor[6,1] - MPC_u_hor[5,1]) - 2.0 * MPC_S[1] * (MPC_u_hor[7,1] - MPC_u_hor[6,1]) + (SS_B[1,1] * MPC_lam_hor[7,1]) + (SS_B[2,1] * MPC_lam_hor[7,2]) + (SS_B[3,1] * MPC_lam_hor[7,3]) + (SS_B[4,1] * MPC_lam_hor[7,4]) + (SS_B[5,1] * MPC_lam_hor[7,5]) + (SS_B[6,1] * MPC_lam_hor[7,6]) + (SS_B[7,1] * MPC_lam_hor[7,7]) + (SS_B[8,1] * MPC_lam_hor[7,8]);
        MPC_grad_u[6,2] := (2.0 * MPC_R[2] * MPC_u_hor[6,2]) + 2.0 * MPC_S[2] * (MPC_u_hor[6,2] - MPC_u_hor[5,2]) - 2.0 * MPC_S[2] * (MPC_u_hor[7,2] - MPC_u_hor[6,2]) + (SS_B[1,2] * MPC_lam_hor[7,1]) + (SS_B[2,2] * MPC_lam_hor[7,2]) + (SS_B[3,2] * MPC_lam_hor[7,3]) + (SS_B[4,2] * MPC_lam_hor[7,4]) + (SS_B[5,2] * MPC_lam_hor[7,5]) + (SS_B[6,2] * MPC_lam_hor[7,6]) + (SS_B[7,2] * MPC_lam_hor[7,7]) + (SS_B[8,2] * MPC_lam_hor[7,8]);
        MPC_grad_u[6,3] := (2.0 * MPC_R[3] * MPC_u_hor[6,3]) + 2.0 * MPC_S[3] * (MPC_u_hor[6,3] - MPC_u_hor[5,3]) - 2.0 * MPC_S[3] * (MPC_u_hor[7,3] - MPC_u_hor[6,3]) + (SS_B[1,3] * MPC_lam_hor[7,1]) + (SS_B[2,3] * MPC_lam_hor[7,2]) + (SS_B[3,3] * MPC_lam_hor[7,3]) + (SS_B[4,3] * MPC_lam_hor[7,4]) + (SS_B[5,3] * MPC_lam_hor[7,5]) + (SS_B[6,3] * MPC_lam_hor[7,6]) + (SS_B[7,3] * MPC_lam_hor[7,7]) + (SS_B[8,3] * MPC_lam_hor[7,8]);
        MPC_grad_u[6,4] := (2.0 * MPC_R[4] * MPC_u_hor[6,4]) + 2.0 * MPC_S[4] * (MPC_u_hor[6,4] - MPC_u_hor[5,4]) - 2.0 * MPC_S[4] * (MPC_u_hor[7,4] - MPC_u_hor[6,4]) + (SS_B[1,4] * MPC_lam_hor[7,1]) + (SS_B[2,4] * MPC_lam_hor[7,2]) + (SS_B[3,4] * MPC_lam_hor[7,3]) + (SS_B[4,4] * MPC_lam_hor[7,4]) + (SS_B[5,4] * MPC_lam_hor[7,5]) + (SS_B[6,4] * MPC_lam_hor[7,6]) + (SS_B[7,4] * MPC_lam_hor[7,7]) + (SS_B[8,4] * MPC_lam_hor[7,8]);
        MPC_grad_u[6,5] := (2.0 * MPC_R[5] * MPC_u_hor[6,5]) + 2.0 * MPC_S[5] * (MPC_u_hor[6,5] - MPC_u_hor[5,5]) - 2.0 * MPC_S[5] * (MPC_u_hor[7,5] - MPC_u_hor[6,5]) + (SS_B[1,5] * MPC_lam_hor[7,1]) + (SS_B[2,5] * MPC_lam_hor[7,2]) + (SS_B[3,5] * MPC_lam_hor[7,3]) + (SS_B[4,5] * MPC_lam_hor[7,4]) + (SS_B[5,5] * MPC_lam_hor[7,5]) + (SS_B[6,5] * MPC_lam_hor[7,6]) + (SS_B[7,5] * MPC_lam_hor[7,7]) + (SS_B[8,5] * MPC_lam_hor[7,8]);
        MPC_grad_u[6,6] := (2.0 * MPC_R[6] * MPC_u_hor[6,6]) + 2.0 * MPC_S[6] * (MPC_u_hor[6,6] - MPC_u_hor[5,6]) - 2.0 * MPC_S[6] * (MPC_u_hor[7,6] - MPC_u_hor[6,6]) + (SS_B[1,6] * MPC_lam_hor[7,1]) + (SS_B[2,6] * MPC_lam_hor[7,2]) + (SS_B[3,6] * MPC_lam_hor[7,3]) + (SS_B[4,6] * MPC_lam_hor[7,4]) + (SS_B[5,6] * MPC_lam_hor[7,5]) + (SS_B[6,6] * MPC_lam_hor[7,6]) + (SS_B[7,6] * MPC_lam_hor[7,7]) + (SS_B[8,6] * MPC_lam_hor[7,8]);
        MPC_lam_hor[6,1] := (2.0 * MPC_Q[1] * (MPC_x_hor[6,1] - MPC_x_ref[1])) + (SS_A[1,1] * MPC_lam_hor[7,1]) + (SS_A[2,1] * MPC_lam_hor[7,2]) + (SS_A[3,1] * MPC_lam_hor[7,3]) + (SS_A[4,1] * MPC_lam_hor[7,4]) + (SS_A[5,1] * MPC_lam_hor[7,5]) + (SS_A[6,1] * MPC_lam_hor[7,6]) + (SS_A[7,1] * MPC_lam_hor[7,7]) + (SS_A[8,1] * MPC_lam_hor[7,8]);
        MPC_lam_hor[6,2] := (2.0 * MPC_Q[2] * (MPC_x_hor[6,2] - MPC_x_ref[2])) + (SS_A[1,2] * MPC_lam_hor[7,1]) + (SS_A[2,2] * MPC_lam_hor[7,2]) + (SS_A[3,2] * MPC_lam_hor[7,3]) + (SS_A[4,2] * MPC_lam_hor[7,4]) + (SS_A[5,2] * MPC_lam_hor[7,5]) + (SS_A[6,2] * MPC_lam_hor[7,6]) + (SS_A[7,2] * MPC_lam_hor[7,7]) + (SS_A[8,2] * MPC_lam_hor[7,8]);
        MPC_lam_hor[6,3] := (2.0 * MPC_Q[3] * (MPC_x_hor[6,3] - MPC_x_ref[3])) + (SS_A[1,3] * MPC_lam_hor[7,1]) + (SS_A[2,3] * MPC_lam_hor[7,2]) + (SS_A[3,3] * MPC_lam_hor[7,3]) + (SS_A[4,3] * MPC_lam_hor[7,4]) + (SS_A[5,3] * MPC_lam_hor[7,5]) + (SS_A[6,3] * MPC_lam_hor[7,6]) + (SS_A[7,3] * MPC_lam_hor[7,7]) + (SS_A[8,3] * MPC_lam_hor[7,8]);
        MPC_lam_hor[6,4] := (2.0 * MPC_Q[4] * (MPC_x_hor[6,4] - MPC_x_ref[4])) + (SS_A[1,4] * MPC_lam_hor[7,1]) + (SS_A[2,4] * MPC_lam_hor[7,2]) + (SS_A[3,4] * MPC_lam_hor[7,3]) + (SS_A[4,4] * MPC_lam_hor[7,4]) + (SS_A[5,4] * MPC_lam_hor[7,5]) + (SS_A[6,4] * MPC_lam_hor[7,6]) + (SS_A[7,4] * MPC_lam_hor[7,7]) + (SS_A[8,4] * MPC_lam_hor[7,8]);
        MPC_lam_hor[6,5] := (2.0 * MPC_Q[5] * (MPC_x_hor[6,5] - MPC_x_ref[5])) + (SS_A[1,5] * MPC_lam_hor[7,1]) + (SS_A[2,5] * MPC_lam_hor[7,2]) + (SS_A[3,5] * MPC_lam_hor[7,3]) + (SS_A[4,5] * MPC_lam_hor[7,4]) + (SS_A[5,5] * MPC_lam_hor[7,5]) + (SS_A[6,5] * MPC_lam_hor[7,6]) + (SS_A[7,5] * MPC_lam_hor[7,7]) + (SS_A[8,5] * MPC_lam_hor[7,8]);
        MPC_lam_hor[6,6] := (2.0 * MPC_Q[6] * (MPC_x_hor[6,6] - MPC_x_ref[6])) + (SS_A[1,6] * MPC_lam_hor[7,1]) + (SS_A[2,6] * MPC_lam_hor[7,2]) + (SS_A[3,6] * MPC_lam_hor[7,3]) + (SS_A[4,6] * MPC_lam_hor[7,4]) + (SS_A[5,6] * MPC_lam_hor[7,5]) + (SS_A[6,6] * MPC_lam_hor[7,6]) + (SS_A[7,6] * MPC_lam_hor[7,7]) + (SS_A[8,6] * MPC_lam_hor[7,8]);
        MPC_lam_hor[6,7] := (2.0 * MPC_Q[7] * (MPC_x_hor[6,7] - MPC_x_ref[7])) + (SS_A[1,7] * MPC_lam_hor[7,1]) + (SS_A[2,7] * MPC_lam_hor[7,2]) + (SS_A[3,7] * MPC_lam_hor[7,3]) + (SS_A[4,7] * MPC_lam_hor[7,4]) + (SS_A[5,7] * MPC_lam_hor[7,5]) + (SS_A[6,7] * MPC_lam_hor[7,6]) + (SS_A[7,7] * MPC_lam_hor[7,7]) + (SS_A[8,7] * MPC_lam_hor[7,8]);
        MPC_lam_hor[6,8] := (2.0 * MPC_Q[8] * (MPC_x_hor[6,8] - MPC_x_ref[8])) + (SS_A[1,8] * MPC_lam_hor[7,1]) + (SS_A[2,8] * MPC_lam_hor[7,2]) + (SS_A[3,8] * MPC_lam_hor[7,3]) + (SS_A[4,8] * MPC_lam_hor[7,4]) + (SS_A[5,8] * MPC_lam_hor[7,5]) + (SS_A[6,8] * MPC_lam_hor[7,6]) + (SS_A[7,8] * MPC_lam_hor[7,7]) + (SS_A[8,8] * MPC_lam_hor[7,8]);

        (* Backward Adjoint Step h = 5 *)
        MPC_grad_u[5,1] := (2.0 * MPC_R[1] * MPC_u_hor[5,1]) + 2.0 * MPC_S[1] * (MPC_u_hor[5,1] - MPC_u_hor[4,1]) - 2.0 * MPC_S[1] * (MPC_u_hor[6,1] - MPC_u_hor[5,1]) + (SS_B[1,1] * MPC_lam_hor[6,1]) + (SS_B[2,1] * MPC_lam_hor[6,2]) + (SS_B[3,1] * MPC_lam_hor[6,3]) + (SS_B[4,1] * MPC_lam_hor[6,4]) + (SS_B[5,1] * MPC_lam_hor[6,5]) + (SS_B[6,1] * MPC_lam_hor[6,6]) + (SS_B[7,1] * MPC_lam_hor[6,7]) + (SS_B[8,1] * MPC_lam_hor[6,8]);
        MPC_grad_u[5,2] := (2.0 * MPC_R[2] * MPC_u_hor[5,2]) + 2.0 * MPC_S[2] * (MPC_u_hor[5,2] - MPC_u_hor[4,2]) - 2.0 * MPC_S[2] * (MPC_u_hor[6,2] - MPC_u_hor[5,2]) + (SS_B[1,2] * MPC_lam_hor[6,1]) + (SS_B[2,2] * MPC_lam_hor[6,2]) + (SS_B[3,2] * MPC_lam_hor[6,3]) + (SS_B[4,2] * MPC_lam_hor[6,4]) + (SS_B[5,2] * MPC_lam_hor[6,5]) + (SS_B[6,2] * MPC_lam_hor[6,6]) + (SS_B[7,2] * MPC_lam_hor[6,7]) + (SS_B[8,2] * MPC_lam_hor[6,8]);
        MPC_grad_u[5,3] := (2.0 * MPC_R[3] * MPC_u_hor[5,3]) + 2.0 * MPC_S[3] * (MPC_u_hor[5,3] - MPC_u_hor[4,3]) - 2.0 * MPC_S[3] * (MPC_u_hor[6,3] - MPC_u_hor[5,3]) + (SS_B[1,3] * MPC_lam_hor[6,1]) + (SS_B[2,3] * MPC_lam_hor[6,2]) + (SS_B[3,3] * MPC_lam_hor[6,3]) + (SS_B[4,3] * MPC_lam_hor[6,4]) + (SS_B[5,3] * MPC_lam_hor[6,5]) + (SS_B[6,3] * MPC_lam_hor[6,6]) + (SS_B[7,3] * MPC_lam_hor[6,7]) + (SS_B[8,3] * MPC_lam_hor[6,8]);
        MPC_grad_u[5,4] := (2.0 * MPC_R[4] * MPC_u_hor[5,4]) + 2.0 * MPC_S[4] * (MPC_u_hor[5,4] - MPC_u_hor[4,4]) - 2.0 * MPC_S[4] * (MPC_u_hor[6,4] - MPC_u_hor[5,4]) + (SS_B[1,4] * MPC_lam_hor[6,1]) + (SS_B[2,4] * MPC_lam_hor[6,2]) + (SS_B[3,4] * MPC_lam_hor[6,3]) + (SS_B[4,4] * MPC_lam_hor[6,4]) + (SS_B[5,4] * MPC_lam_hor[6,5]) + (SS_B[6,4] * MPC_lam_hor[6,6]) + (SS_B[7,4] * MPC_lam_hor[6,7]) + (SS_B[8,4] * MPC_lam_hor[6,8]);
        MPC_grad_u[5,5] := (2.0 * MPC_R[5] * MPC_u_hor[5,5]) + 2.0 * MPC_S[5] * (MPC_u_hor[5,5] - MPC_u_hor[4,5]) - 2.0 * MPC_S[5] * (MPC_u_hor[6,5] - MPC_u_hor[5,5]) + (SS_B[1,5] * MPC_lam_hor[6,1]) + (SS_B[2,5] * MPC_lam_hor[6,2]) + (SS_B[3,5] * MPC_lam_hor[6,3]) + (SS_B[4,5] * MPC_lam_hor[6,4]) + (SS_B[5,5] * MPC_lam_hor[6,5]) + (SS_B[6,5] * MPC_lam_hor[6,6]) + (SS_B[7,5] * MPC_lam_hor[6,7]) + (SS_B[8,5] * MPC_lam_hor[6,8]);
        MPC_grad_u[5,6] := (2.0 * MPC_R[6] * MPC_u_hor[5,6]) + 2.0 * MPC_S[6] * (MPC_u_hor[5,6] - MPC_u_hor[4,6]) - 2.0 * MPC_S[6] * (MPC_u_hor[6,6] - MPC_u_hor[5,6]) + (SS_B[1,6] * MPC_lam_hor[6,1]) + (SS_B[2,6] * MPC_lam_hor[6,2]) + (SS_B[3,6] * MPC_lam_hor[6,3]) + (SS_B[4,6] * MPC_lam_hor[6,4]) + (SS_B[5,6] * MPC_lam_hor[6,5]) + (SS_B[6,6] * MPC_lam_hor[6,6]) + (SS_B[7,6] * MPC_lam_hor[6,7]) + (SS_B[8,6] * MPC_lam_hor[6,8]);
        MPC_lam_hor[5,1] := (2.0 * MPC_Q[1] * (MPC_x_hor[5,1] - MPC_x_ref[1])) + (SS_A[1,1] * MPC_lam_hor[6,1]) + (SS_A[2,1] * MPC_lam_hor[6,2]) + (SS_A[3,1] * MPC_lam_hor[6,3]) + (SS_A[4,1] * MPC_lam_hor[6,4]) + (SS_A[5,1] * MPC_lam_hor[6,5]) + (SS_A[6,1] * MPC_lam_hor[6,6]) + (SS_A[7,1] * MPC_lam_hor[6,7]) + (SS_A[8,1] * MPC_lam_hor[6,8]);
        MPC_lam_hor[5,2] := (2.0 * MPC_Q[2] * (MPC_x_hor[5,2] - MPC_x_ref[2])) + (SS_A[1,2] * MPC_lam_hor[6,1]) + (SS_A[2,2] * MPC_lam_hor[6,2]) + (SS_A[3,2] * MPC_lam_hor[6,3]) + (SS_A[4,2] * MPC_lam_hor[6,4]) + (SS_A[5,2] * MPC_lam_hor[6,5]) + (SS_A[6,2] * MPC_lam_hor[6,6]) + (SS_A[7,2] * MPC_lam_hor[6,7]) + (SS_A[8,2] * MPC_lam_hor[6,8]);
        MPC_lam_hor[5,3] := (2.0 * MPC_Q[3] * (MPC_x_hor[5,3] - MPC_x_ref[3])) + (SS_A[1,3] * MPC_lam_hor[6,1]) + (SS_A[2,3] * MPC_lam_hor[6,2]) + (SS_A[3,3] * MPC_lam_hor[6,3]) + (SS_A[4,3] * MPC_lam_hor[6,4]) + (SS_A[5,3] * MPC_lam_hor[6,5]) + (SS_A[6,3] * MPC_lam_hor[6,6]) + (SS_A[7,3] * MPC_lam_hor[6,7]) + (SS_A[8,3] * MPC_lam_hor[6,8]);
        MPC_lam_hor[5,4] := (2.0 * MPC_Q[4] * (MPC_x_hor[5,4] - MPC_x_ref[4])) + (SS_A[1,4] * MPC_lam_hor[6,1]) + (SS_A[2,4] * MPC_lam_hor[6,2]) + (SS_A[3,4] * MPC_lam_hor[6,3]) + (SS_A[4,4] * MPC_lam_hor[6,4]) + (SS_A[5,4] * MPC_lam_hor[6,5]) + (SS_A[6,4] * MPC_lam_hor[6,6]) + (SS_A[7,4] * MPC_lam_hor[6,7]) + (SS_A[8,4] * MPC_lam_hor[6,8]);
        MPC_lam_hor[5,5] := (2.0 * MPC_Q[5] * (MPC_x_hor[5,5] - MPC_x_ref[5])) + (SS_A[1,5] * MPC_lam_hor[6,1]) + (SS_A[2,5] * MPC_lam_hor[6,2]) + (SS_A[3,5] * MPC_lam_hor[6,3]) + (SS_A[4,5] * MPC_lam_hor[6,4]) + (SS_A[5,5] * MPC_lam_hor[6,5]) + (SS_A[6,5] * MPC_lam_hor[6,6]) + (SS_A[7,5] * MPC_lam_hor[6,7]) + (SS_A[8,5] * MPC_lam_hor[6,8]);
        MPC_lam_hor[5,6] := (2.0 * MPC_Q[6] * (MPC_x_hor[5,6] - MPC_x_ref[6])) + (SS_A[1,6] * MPC_lam_hor[6,1]) + (SS_A[2,6] * MPC_lam_hor[6,2]) + (SS_A[3,6] * MPC_lam_hor[6,3]) + (SS_A[4,6] * MPC_lam_hor[6,4]) + (SS_A[5,6] * MPC_lam_hor[6,5]) + (SS_A[6,6] * MPC_lam_hor[6,6]) + (SS_A[7,6] * MPC_lam_hor[6,7]) + (SS_A[8,6] * MPC_lam_hor[6,8]);
        MPC_lam_hor[5,7] := (2.0 * MPC_Q[7] * (MPC_x_hor[5,7] - MPC_x_ref[7])) + (SS_A[1,7] * MPC_lam_hor[6,1]) + (SS_A[2,7] * MPC_lam_hor[6,2]) + (SS_A[3,7] * MPC_lam_hor[6,3]) + (SS_A[4,7] * MPC_lam_hor[6,4]) + (SS_A[5,7] * MPC_lam_hor[6,5]) + (SS_A[6,7] * MPC_lam_hor[6,6]) + (SS_A[7,7] * MPC_lam_hor[6,7]) + (SS_A[8,7] * MPC_lam_hor[6,8]);
        MPC_lam_hor[5,8] := (2.0 * MPC_Q[8] * (MPC_x_hor[5,8] - MPC_x_ref[8])) + (SS_A[1,8] * MPC_lam_hor[6,1]) + (SS_A[2,8] * MPC_lam_hor[6,2]) + (SS_A[3,8] * MPC_lam_hor[6,3]) + (SS_A[4,8] * MPC_lam_hor[6,4]) + (SS_A[5,8] * MPC_lam_hor[6,5]) + (SS_A[6,8] * MPC_lam_hor[6,6]) + (SS_A[7,8] * MPC_lam_hor[6,7]) + (SS_A[8,8] * MPC_lam_hor[6,8]);

        (* Backward Adjoint Step h = 4 *)
        MPC_grad_u[4,1] := (2.0 * MPC_R[1] * MPC_u_hor[4,1]) + 2.0 * MPC_S[1] * (MPC_u_hor[4,1] - MPC_u_hor[3,1]) - 2.0 * MPC_S[1] * (MPC_u_hor[5,1] - MPC_u_hor[4,1]) + (SS_B[1,1] * MPC_lam_hor[5,1]) + (SS_B[2,1] * MPC_lam_hor[5,2]) + (SS_B[3,1] * MPC_lam_hor[5,3]) + (SS_B[4,1] * MPC_lam_hor[5,4]) + (SS_B[5,1] * MPC_lam_hor[5,5]) + (SS_B[6,1] * MPC_lam_hor[5,6]) + (SS_B[7,1] * MPC_lam_hor[5,7]) + (SS_B[8,1] * MPC_lam_hor[5,8]);
        MPC_grad_u[4,2] := (2.0 * MPC_R[2] * MPC_u_hor[4,2]) + 2.0 * MPC_S[2] * (MPC_u_hor[4,2] - MPC_u_hor[3,2]) - 2.0 * MPC_S[2] * (MPC_u_hor[5,2] - MPC_u_hor[4,2]) + (SS_B[1,2] * MPC_lam_hor[5,1]) + (SS_B[2,2] * MPC_lam_hor[5,2]) + (SS_B[3,2] * MPC_lam_hor[5,3]) + (SS_B[4,2] * MPC_lam_hor[5,4]) + (SS_B[5,2] * MPC_lam_hor[5,5]) + (SS_B[6,2] * MPC_lam_hor[5,6]) + (SS_B[7,2] * MPC_lam_hor[5,7]) + (SS_B[8,2] * MPC_lam_hor[5,8]);
        MPC_grad_u[4,3] := (2.0 * MPC_R[3] * MPC_u_hor[4,3]) + 2.0 * MPC_S[3] * (MPC_u_hor[4,3] - MPC_u_hor[3,3]) - 2.0 * MPC_S[3] * (MPC_u_hor[5,3] - MPC_u_hor[4,3]) + (SS_B[1,3] * MPC_lam_hor[5,1]) + (SS_B[2,3] * MPC_lam_hor[5,2]) + (SS_B[3,3] * MPC_lam_hor[5,3]) + (SS_B[4,3] * MPC_lam_hor[5,4]) + (SS_B[5,3] * MPC_lam_hor[5,5]) + (SS_B[6,3] * MPC_lam_hor[5,6]) + (SS_B[7,3] * MPC_lam_hor[5,7]) + (SS_B[8,3] * MPC_lam_hor[5,8]);
        MPC_grad_u[4,4] := (2.0 * MPC_R[4] * MPC_u_hor[4,4]) + 2.0 * MPC_S[4] * (MPC_u_hor[4,4] - MPC_u_hor[3,4]) - 2.0 * MPC_S[4] * (MPC_u_hor[5,4] - MPC_u_hor[4,4]) + (SS_B[1,4] * MPC_lam_hor[5,1]) + (SS_B[2,4] * MPC_lam_hor[5,2]) + (SS_B[3,4] * MPC_lam_hor[5,3]) + (SS_B[4,4] * MPC_lam_hor[5,4]) + (SS_B[5,4] * MPC_lam_hor[5,5]) + (SS_B[6,4] * MPC_lam_hor[5,6]) + (SS_B[7,4] * MPC_lam_hor[5,7]) + (SS_B[8,4] * MPC_lam_hor[5,8]);
        MPC_grad_u[4,5] := (2.0 * MPC_R[5] * MPC_u_hor[4,5]) + 2.0 * MPC_S[5] * (MPC_u_hor[4,5] - MPC_u_hor[3,5]) - 2.0 * MPC_S[5] * (MPC_u_hor[5,5] - MPC_u_hor[4,5]) + (SS_B[1,5] * MPC_lam_hor[5,1]) + (SS_B[2,5] * MPC_lam_hor[5,2]) + (SS_B[3,5] * MPC_lam_hor[5,3]) + (SS_B[4,5] * MPC_lam_hor[5,4]) + (SS_B[5,5] * MPC_lam_hor[5,5]) + (SS_B[6,5] * MPC_lam_hor[5,6]) + (SS_B[7,5] * MPC_lam_hor[5,7]) + (SS_B[8,5] * MPC_lam_hor[5,8]);
        MPC_grad_u[4,6] := (2.0 * MPC_R[6] * MPC_u_hor[4,6]) + 2.0 * MPC_S[6] * (MPC_u_hor[4,6] - MPC_u_hor[3,6]) - 2.0 * MPC_S[6] * (MPC_u_hor[5,6] - MPC_u_hor[4,6]) + (SS_B[1,6] * MPC_lam_hor[5,1]) + (SS_B[2,6] * MPC_lam_hor[5,2]) + (SS_B[3,6] * MPC_lam_hor[5,3]) + (SS_B[4,6] * MPC_lam_hor[5,4]) + (SS_B[5,6] * MPC_lam_hor[5,5]) + (SS_B[6,6] * MPC_lam_hor[5,6]) + (SS_B[7,6] * MPC_lam_hor[5,7]) + (SS_B[8,6] * MPC_lam_hor[5,8]);
        MPC_lam_hor[4,1] := (2.0 * MPC_Q[1] * (MPC_x_hor[4,1] - MPC_x_ref[1])) + (SS_A[1,1] * MPC_lam_hor[5,1]) + (SS_A[2,1] * MPC_lam_hor[5,2]) + (SS_A[3,1] * MPC_lam_hor[5,3]) + (SS_A[4,1] * MPC_lam_hor[5,4]) + (SS_A[5,1] * MPC_lam_hor[5,5]) + (SS_A[6,1] * MPC_lam_hor[5,6]) + (SS_A[7,1] * MPC_lam_hor[5,7]) + (SS_A[8,1] * MPC_lam_hor[5,8]);
        MPC_lam_hor[4,2] := (2.0 * MPC_Q[2] * (MPC_x_hor[4,2] - MPC_x_ref[2])) + (SS_A[1,2] * MPC_lam_hor[5,1]) + (SS_A[2,2] * MPC_lam_hor[5,2]) + (SS_A[3,2] * MPC_lam_hor[5,3]) + (SS_A[4,2] * MPC_lam_hor[5,4]) + (SS_A[5,2] * MPC_lam_hor[5,5]) + (SS_A[6,2] * MPC_lam_hor[5,6]) + (SS_A[7,2] * MPC_lam_hor[5,7]) + (SS_A[8,2] * MPC_lam_hor[5,8]);
        MPC_lam_hor[4,3] := (2.0 * MPC_Q[3] * (MPC_x_hor[4,3] - MPC_x_ref[3])) + (SS_A[1,3] * MPC_lam_hor[5,1]) + (SS_A[2,3] * MPC_lam_hor[5,2]) + (SS_A[3,3] * MPC_lam_hor[5,3]) + (SS_A[4,3] * MPC_lam_hor[5,4]) + (SS_A[5,3] * MPC_lam_hor[5,5]) + (SS_A[6,3] * MPC_lam_hor[5,6]) + (SS_A[7,3] * MPC_lam_hor[5,7]) + (SS_A[8,3] * MPC_lam_hor[5,8]);
        MPC_lam_hor[4,4] := (2.0 * MPC_Q[4] * (MPC_x_hor[4,4] - MPC_x_ref[4])) + (SS_A[1,4] * MPC_lam_hor[5,1]) + (SS_A[2,4] * MPC_lam_hor[5,2]) + (SS_A[3,4] * MPC_lam_hor[5,3]) + (SS_A[4,4] * MPC_lam_hor[5,4]) + (SS_A[5,4] * MPC_lam_hor[5,5]) + (SS_A[6,4] * MPC_lam_hor[5,6]) + (SS_A[7,4] * MPC_lam_hor[5,7]) + (SS_A[8,4] * MPC_lam_hor[5,8]);
        MPC_lam_hor[4,5] := (2.0 * MPC_Q[5] * (MPC_x_hor[4,5] - MPC_x_ref[5])) + (SS_A[1,5] * MPC_lam_hor[5,1]) + (SS_A[2,5] * MPC_lam_hor[5,2]) + (SS_A[3,5] * MPC_lam_hor[5,3]) + (SS_A[4,5] * MPC_lam_hor[5,4]) + (SS_A[5,5] * MPC_lam_hor[5,5]) + (SS_A[6,5] * MPC_lam_hor[5,6]) + (SS_A[7,5] * MPC_lam_hor[5,7]) + (SS_A[8,5] * MPC_lam_hor[5,8]);
        MPC_lam_hor[4,6] := (2.0 * MPC_Q[6] * (MPC_x_hor[4,6] - MPC_x_ref[6])) + (SS_A[1,6] * MPC_lam_hor[5,1]) + (SS_A[2,6] * MPC_lam_hor[5,2]) + (SS_A[3,6] * MPC_lam_hor[5,3]) + (SS_A[4,6] * MPC_lam_hor[5,4]) + (SS_A[5,6] * MPC_lam_hor[5,5]) + (SS_A[6,6] * MPC_lam_hor[5,6]) + (SS_A[7,6] * MPC_lam_hor[5,7]) + (SS_A[8,6] * MPC_lam_hor[5,8]);
        MPC_lam_hor[4,7] := (2.0 * MPC_Q[7] * (MPC_x_hor[4,7] - MPC_x_ref[7])) + (SS_A[1,7] * MPC_lam_hor[5,1]) + (SS_A[2,7] * MPC_lam_hor[5,2]) + (SS_A[3,7] * MPC_lam_hor[5,3]) + (SS_A[4,7] * MPC_lam_hor[5,4]) + (SS_A[5,7] * MPC_lam_hor[5,5]) + (SS_A[6,7] * MPC_lam_hor[5,6]) + (SS_A[7,7] * MPC_lam_hor[5,7]) + (SS_A[8,7] * MPC_lam_hor[5,8]);
        MPC_lam_hor[4,8] := (2.0 * MPC_Q[8] * (MPC_x_hor[4,8] - MPC_x_ref[8])) + (SS_A[1,8] * MPC_lam_hor[5,1]) + (SS_A[2,8] * MPC_lam_hor[5,2]) + (SS_A[3,8] * MPC_lam_hor[5,3]) + (SS_A[4,8] * MPC_lam_hor[5,4]) + (SS_A[5,8] * MPC_lam_hor[5,5]) + (SS_A[6,8] * MPC_lam_hor[5,6]) + (SS_A[7,8] * MPC_lam_hor[5,7]) + (SS_A[8,8] * MPC_lam_hor[5,8]);

        (* Backward Adjoint Step h = 3 *)
        MPC_grad_u[3,1] := (2.0 * MPC_R[1] * MPC_u_hor[3,1]) + 2.0 * MPC_S[1] * (MPC_u_hor[3,1] - MPC_u_hor[2,1]) - 2.0 * MPC_S[1] * (MPC_u_hor[4,1] - MPC_u_hor[3,1]) + (SS_B[1,1] * MPC_lam_hor[4,1]) + (SS_B[2,1] * MPC_lam_hor[4,2]) + (SS_B[3,1] * MPC_lam_hor[4,3]) + (SS_B[4,1] * MPC_lam_hor[4,4]) + (SS_B[5,1] * MPC_lam_hor[4,5]) + (SS_B[6,1] * MPC_lam_hor[4,6]) + (SS_B[7,1] * MPC_lam_hor[4,7]) + (SS_B[8,1] * MPC_lam_hor[4,8]);
        MPC_grad_u[3,2] := (2.0 * MPC_R[2] * MPC_u_hor[3,2]) + 2.0 * MPC_S[2] * (MPC_u_hor[3,2] - MPC_u_hor[2,2]) - 2.0 * MPC_S[2] * (MPC_u_hor[4,2] - MPC_u_hor[3,2]) + (SS_B[1,2] * MPC_lam_hor[4,1]) + (SS_B[2,2] * MPC_lam_hor[4,2]) + (SS_B[3,2] * MPC_lam_hor[4,3]) + (SS_B[4,2] * MPC_lam_hor[4,4]) + (SS_B[5,2] * MPC_lam_hor[4,5]) + (SS_B[6,2] * MPC_lam_hor[4,6]) + (SS_B[7,2] * MPC_lam_hor[4,7]) + (SS_B[8,2] * MPC_lam_hor[4,8]);
        MPC_grad_u[3,3] := (2.0 * MPC_R[3] * MPC_u_hor[3,3]) + 2.0 * MPC_S[3] * (MPC_u_hor[3,3] - MPC_u_hor[2,3]) - 2.0 * MPC_S[3] * (MPC_u_hor[4,3] - MPC_u_hor[3,3]) + (SS_B[1,3] * MPC_lam_hor[4,1]) + (SS_B[2,3] * MPC_lam_hor[4,2]) + (SS_B[3,3] * MPC_lam_hor[4,3]) + (SS_B[4,3] * MPC_lam_hor[4,4]) + (SS_B[5,3] * MPC_lam_hor[4,5]) + (SS_B[6,3] * MPC_lam_hor[4,6]) + (SS_B[7,3] * MPC_lam_hor[4,7]) + (SS_B[8,3] * MPC_lam_hor[4,8]);
        MPC_grad_u[3,4] := (2.0 * MPC_R[4] * MPC_u_hor[3,4]) + 2.0 * MPC_S[4] * (MPC_u_hor[3,4] - MPC_u_hor[2,4]) - 2.0 * MPC_S[4] * (MPC_u_hor[4,4] - MPC_u_hor[3,4]) + (SS_B[1,4] * MPC_lam_hor[4,1]) + (SS_B[2,4] * MPC_lam_hor[4,2]) + (SS_B[3,4] * MPC_lam_hor[4,3]) + (SS_B[4,4] * MPC_lam_hor[4,4]) + (SS_B[5,4] * MPC_lam_hor[4,5]) + (SS_B[6,4] * MPC_lam_hor[4,6]) + (SS_B[7,4] * MPC_lam_hor[4,7]) + (SS_B[8,4] * MPC_lam_hor[4,8]);
        MPC_grad_u[3,5] := (2.0 * MPC_R[5] * MPC_u_hor[3,5]) + 2.0 * MPC_S[5] * (MPC_u_hor[3,5] - MPC_u_hor[2,5]) - 2.0 * MPC_S[5] * (MPC_u_hor[4,5] - MPC_u_hor[3,5]) + (SS_B[1,5] * MPC_lam_hor[4,1]) + (SS_B[2,5] * MPC_lam_hor[4,2]) + (SS_B[3,5] * MPC_lam_hor[4,3]) + (SS_B[4,5] * MPC_lam_hor[4,4]) + (SS_B[5,5] * MPC_lam_hor[4,5]) + (SS_B[6,5] * MPC_lam_hor[4,6]) + (SS_B[7,5] * MPC_lam_hor[4,7]) + (SS_B[8,5] * MPC_lam_hor[4,8]);
        MPC_grad_u[3,6] := (2.0 * MPC_R[6] * MPC_u_hor[3,6]) + 2.0 * MPC_S[6] * (MPC_u_hor[3,6] - MPC_u_hor[2,6]) - 2.0 * MPC_S[6] * (MPC_u_hor[4,6] - MPC_u_hor[3,6]) + (SS_B[1,6] * MPC_lam_hor[4,1]) + (SS_B[2,6] * MPC_lam_hor[4,2]) + (SS_B[3,6] * MPC_lam_hor[4,3]) + (SS_B[4,6] * MPC_lam_hor[4,4]) + (SS_B[5,6] * MPC_lam_hor[4,5]) + (SS_B[6,6] * MPC_lam_hor[4,6]) + (SS_B[7,6] * MPC_lam_hor[4,7]) + (SS_B[8,6] * MPC_lam_hor[4,8]);
        MPC_lam_hor[3,1] := (2.0 * MPC_Q[1] * (MPC_x_hor[3,1] - MPC_x_ref[1])) + (SS_A[1,1] * MPC_lam_hor[4,1]) + (SS_A[2,1] * MPC_lam_hor[4,2]) + (SS_A[3,1] * MPC_lam_hor[4,3]) + (SS_A[4,1] * MPC_lam_hor[4,4]) + (SS_A[5,1] * MPC_lam_hor[4,5]) + (SS_A[6,1] * MPC_lam_hor[4,6]) + (SS_A[7,1] * MPC_lam_hor[4,7]) + (SS_A[8,1] * MPC_lam_hor[4,8]);
        MPC_lam_hor[3,2] := (2.0 * MPC_Q[2] * (MPC_x_hor[3,2] - MPC_x_ref[2])) + (SS_A[1,2] * MPC_lam_hor[4,1]) + (SS_A[2,2] * MPC_lam_hor[4,2]) + (SS_A[3,2] * MPC_lam_hor[4,3]) + (SS_A[4,2] * MPC_lam_hor[4,4]) + (SS_A[5,2] * MPC_lam_hor[4,5]) + (SS_A[6,2] * MPC_lam_hor[4,6]) + (SS_A[7,2] * MPC_lam_hor[4,7]) + (SS_A[8,2] * MPC_lam_hor[4,8]);
        MPC_lam_hor[3,3] := (2.0 * MPC_Q[3] * (MPC_x_hor[3,3] - MPC_x_ref[3])) + (SS_A[1,3] * MPC_lam_hor[4,1]) + (SS_A[2,3] * MPC_lam_hor[4,2]) + (SS_A[3,3] * MPC_lam_hor[4,3]) + (SS_A[4,3] * MPC_lam_hor[4,4]) + (SS_A[5,3] * MPC_lam_hor[4,5]) + (SS_A[6,3] * MPC_lam_hor[4,6]) + (SS_A[7,3] * MPC_lam_hor[4,7]) + (SS_A[8,3] * MPC_lam_hor[4,8]);
        MPC_lam_hor[3,4] := (2.0 * MPC_Q[4] * (MPC_x_hor[3,4] - MPC_x_ref[4])) + (SS_A[1,4] * MPC_lam_hor[4,1]) + (SS_A[2,4] * MPC_lam_hor[4,2]) + (SS_A[3,4] * MPC_lam_hor[4,3]) + (SS_A[4,4] * MPC_lam_hor[4,4]) + (SS_A[5,4] * MPC_lam_hor[4,5]) + (SS_A[6,4] * MPC_lam_hor[4,6]) + (SS_A[7,4] * MPC_lam_hor[4,7]) + (SS_A[8,4] * MPC_lam_hor[4,8]);
        MPC_lam_hor[3,5] := (2.0 * MPC_Q[5] * (MPC_x_hor[3,5] - MPC_x_ref[5])) + (SS_A[1,5] * MPC_lam_hor[4,1]) + (SS_A[2,5] * MPC_lam_hor[4,2]) + (SS_A[3,5] * MPC_lam_hor[4,3]) + (SS_A[4,5] * MPC_lam_hor[4,4]) + (SS_A[5,5] * MPC_lam_hor[4,5]) + (SS_A[6,5] * MPC_lam_hor[4,6]) + (SS_A[7,5] * MPC_lam_hor[4,7]) + (SS_A[8,5] * MPC_lam_hor[4,8]);
        MPC_lam_hor[3,6] := (2.0 * MPC_Q[6] * (MPC_x_hor[3,6] - MPC_x_ref[6])) + (SS_A[1,6] * MPC_lam_hor[4,1]) + (SS_A[2,6] * MPC_lam_hor[4,2]) + (SS_A[3,6] * MPC_lam_hor[4,3]) + (SS_A[4,6] * MPC_lam_hor[4,4]) + (SS_A[5,6] * MPC_lam_hor[4,5]) + (SS_A[6,6] * MPC_lam_hor[4,6]) + (SS_A[7,6] * MPC_lam_hor[4,7]) + (SS_A[8,6] * MPC_lam_hor[4,8]);
        MPC_lam_hor[3,7] := (2.0 * MPC_Q[7] * (MPC_x_hor[3,7] - MPC_x_ref[7])) + (SS_A[1,7] * MPC_lam_hor[4,1]) + (SS_A[2,7] * MPC_lam_hor[4,2]) + (SS_A[3,7] * MPC_lam_hor[4,3]) + (SS_A[4,7] * MPC_lam_hor[4,4]) + (SS_A[5,7] * MPC_lam_hor[4,5]) + (SS_A[6,7] * MPC_lam_hor[4,6]) + (SS_A[7,7] * MPC_lam_hor[4,7]) + (SS_A[8,7] * MPC_lam_hor[4,8]);
        MPC_lam_hor[3,8] := (2.0 * MPC_Q[8] * (MPC_x_hor[3,8] - MPC_x_ref[8])) + (SS_A[1,8] * MPC_lam_hor[4,1]) + (SS_A[2,8] * MPC_lam_hor[4,2]) + (SS_A[3,8] * MPC_lam_hor[4,3]) + (SS_A[4,8] * MPC_lam_hor[4,4]) + (SS_A[5,8] * MPC_lam_hor[4,5]) + (SS_A[6,8] * MPC_lam_hor[4,6]) + (SS_A[7,8] * MPC_lam_hor[4,7]) + (SS_A[8,8] * MPC_lam_hor[4,8]);

        (* Backward Adjoint Step h = 2 *)
        MPC_grad_u[2,1] := (2.0 * MPC_R[1] * MPC_u_hor[2,1]) + 2.0 * MPC_S[1] * (MPC_u_hor[2,1] - MPC_u_hor[1,1]) - 2.0 * MPC_S[1] * (MPC_u_hor[3,1] - MPC_u_hor[2,1]) + (SS_B[1,1] * MPC_lam_hor[3,1]) + (SS_B[2,1] * MPC_lam_hor[3,2]) + (SS_B[3,1] * MPC_lam_hor[3,3]) + (SS_B[4,1] * MPC_lam_hor[3,4]) + (SS_B[5,1] * MPC_lam_hor[3,5]) + (SS_B[6,1] * MPC_lam_hor[3,6]) + (SS_B[7,1] * MPC_lam_hor[3,7]) + (SS_B[8,1] * MPC_lam_hor[3,8]);
        MPC_grad_u[2,2] := (2.0 * MPC_R[2] * MPC_u_hor[2,2]) + 2.0 * MPC_S[2] * (MPC_u_hor[2,2] - MPC_u_hor[1,2]) - 2.0 * MPC_S[2] * (MPC_u_hor[3,2] - MPC_u_hor[2,2]) + (SS_B[1,2] * MPC_lam_hor[3,1]) + (SS_B[2,2] * MPC_lam_hor[3,2]) + (SS_B[3,2] * MPC_lam_hor[3,3]) + (SS_B[4,2] * MPC_lam_hor[3,4]) + (SS_B[5,2] * MPC_lam_hor[3,5]) + (SS_B[6,2] * MPC_lam_hor[3,6]) + (SS_B[7,2] * MPC_lam_hor[3,7]) + (SS_B[8,2] * MPC_lam_hor[3,8]);
        MPC_grad_u[2,3] := (2.0 * MPC_R[3] * MPC_u_hor[2,3]) + 2.0 * MPC_S[3] * (MPC_u_hor[2,3] - MPC_u_hor[1,3]) - 2.0 * MPC_S[3] * (MPC_u_hor[3,3] - MPC_u_hor[2,3]) + (SS_B[1,3] * MPC_lam_hor[3,1]) + (SS_B[2,3] * MPC_lam_hor[3,2]) + (SS_B[3,3] * MPC_lam_hor[3,3]) + (SS_B[4,3] * MPC_lam_hor[3,4]) + (SS_B[5,3] * MPC_lam_hor[3,5]) + (SS_B[6,3] * MPC_lam_hor[3,6]) + (SS_B[7,3] * MPC_lam_hor[3,7]) + (SS_B[8,3] * MPC_lam_hor[3,8]);
        MPC_grad_u[2,4] := (2.0 * MPC_R[4] * MPC_u_hor[2,4]) + 2.0 * MPC_S[4] * (MPC_u_hor[2,4] - MPC_u_hor[1,4]) - 2.0 * MPC_S[4] * (MPC_u_hor[3,4] - MPC_u_hor[2,4]) + (SS_B[1,4] * MPC_lam_hor[3,1]) + (SS_B[2,4] * MPC_lam_hor[3,2]) + (SS_B[3,4] * MPC_lam_hor[3,3]) + (SS_B[4,4] * MPC_lam_hor[3,4]) + (SS_B[5,4] * MPC_lam_hor[3,5]) + (SS_B[6,4] * MPC_lam_hor[3,6]) + (SS_B[7,4] * MPC_lam_hor[3,7]) + (SS_B[8,4] * MPC_lam_hor[3,8]);
        MPC_grad_u[2,5] := (2.0 * MPC_R[5] * MPC_u_hor[2,5]) + 2.0 * MPC_S[5] * (MPC_u_hor[2,5] - MPC_u_hor[1,5]) - 2.0 * MPC_S[5] * (MPC_u_hor[3,5] - MPC_u_hor[2,5]) + (SS_B[1,5] * MPC_lam_hor[3,1]) + (SS_B[2,5] * MPC_lam_hor[3,2]) + (SS_B[3,5] * MPC_lam_hor[3,3]) + (SS_B[4,5] * MPC_lam_hor[3,4]) + (SS_B[5,5] * MPC_lam_hor[3,5]) + (SS_B[6,5] * MPC_lam_hor[3,6]) + (SS_B[7,5] * MPC_lam_hor[3,7]) + (SS_B[8,5] * MPC_lam_hor[3,8]);
        MPC_grad_u[2,6] := (2.0 * MPC_R[6] * MPC_u_hor[2,6]) + 2.0 * MPC_S[6] * (MPC_u_hor[2,6] - MPC_u_hor[1,6]) - 2.0 * MPC_S[6] * (MPC_u_hor[3,6] - MPC_u_hor[2,6]) + (SS_B[1,6] * MPC_lam_hor[3,1]) + (SS_B[2,6] * MPC_lam_hor[3,2]) + (SS_B[3,6] * MPC_lam_hor[3,3]) + (SS_B[4,6] * MPC_lam_hor[3,4]) + (SS_B[5,6] * MPC_lam_hor[3,5]) + (SS_B[6,6] * MPC_lam_hor[3,6]) + (SS_B[7,6] * MPC_lam_hor[3,7]) + (SS_B[8,6] * MPC_lam_hor[3,8]);
        MPC_lam_hor[2,1] := (2.0 * MPC_Q[1] * (MPC_x_hor[2,1] - MPC_x_ref[1])) + (SS_A[1,1] * MPC_lam_hor[3,1]) + (SS_A[2,1] * MPC_lam_hor[3,2]) + (SS_A[3,1] * MPC_lam_hor[3,3]) + (SS_A[4,1] * MPC_lam_hor[3,4]) + (SS_A[5,1] * MPC_lam_hor[3,5]) + (SS_A[6,1] * MPC_lam_hor[3,6]) + (SS_A[7,1] * MPC_lam_hor[3,7]) + (SS_A[8,1] * MPC_lam_hor[3,8]);
        MPC_lam_hor[2,2] := (2.0 * MPC_Q[2] * (MPC_x_hor[2,2] - MPC_x_ref[2])) + (SS_A[1,2] * MPC_lam_hor[3,1]) + (SS_A[2,2] * MPC_lam_hor[3,2]) + (SS_A[3,2] * MPC_lam_hor[3,3]) + (SS_A[4,2] * MPC_lam_hor[3,4]) + (SS_A[5,2] * MPC_lam_hor[3,5]) + (SS_A[6,2] * MPC_lam_hor[3,6]) + (SS_A[7,2] * MPC_lam_hor[3,7]) + (SS_A[8,2] * MPC_lam_hor[3,8]);
        MPC_lam_hor[2,3] := (2.0 * MPC_Q[3] * (MPC_x_hor[2,3] - MPC_x_ref[3])) + (SS_A[1,3] * MPC_lam_hor[3,1]) + (SS_A[2,3] * MPC_lam_hor[3,2]) + (SS_A[3,3] * MPC_lam_hor[3,3]) + (SS_A[4,3] * MPC_lam_hor[3,4]) + (SS_A[5,3] * MPC_lam_hor[3,5]) + (SS_A[6,3] * MPC_lam_hor[3,6]) + (SS_A[7,3] * MPC_lam_hor[3,7]) + (SS_A[8,3] * MPC_lam_hor[3,8]);
        MPC_lam_hor[2,4] := (2.0 * MPC_Q[4] * (MPC_x_hor[2,4] - MPC_x_ref[4])) + (SS_A[1,4] * MPC_lam_hor[3,1]) + (SS_A[2,4] * MPC_lam_hor[3,2]) + (SS_A[3,4] * MPC_lam_hor[3,3]) + (SS_A[4,4] * MPC_lam_hor[3,4]) + (SS_A[5,4] * MPC_lam_hor[3,5]) + (SS_A[6,4] * MPC_lam_hor[3,6]) + (SS_A[7,4] * MPC_lam_hor[3,7]) + (SS_A[8,4] * MPC_lam_hor[3,8]);
        MPC_lam_hor[2,5] := (2.0 * MPC_Q[5] * (MPC_x_hor[2,5] - MPC_x_ref[5])) + (SS_A[1,5] * MPC_lam_hor[3,1]) + (SS_A[2,5] * MPC_lam_hor[3,2]) + (SS_A[3,5] * MPC_lam_hor[3,3]) + (SS_A[4,5] * MPC_lam_hor[3,4]) + (SS_A[5,5] * MPC_lam_hor[3,5]) + (SS_A[6,5] * MPC_lam_hor[3,6]) + (SS_A[7,5] * MPC_lam_hor[3,7]) + (SS_A[8,5] * MPC_lam_hor[3,8]);
        MPC_lam_hor[2,6] := (2.0 * MPC_Q[6] * (MPC_x_hor[2,6] - MPC_x_ref[6])) + (SS_A[1,6] * MPC_lam_hor[3,1]) + (SS_A[2,6] * MPC_lam_hor[3,2]) + (SS_A[3,6] * MPC_lam_hor[3,3]) + (SS_A[4,6] * MPC_lam_hor[3,4]) + (SS_A[5,6] * MPC_lam_hor[3,5]) + (SS_A[6,6] * MPC_lam_hor[3,6]) + (SS_A[7,6] * MPC_lam_hor[3,7]) + (SS_A[8,6] * MPC_lam_hor[3,8]);
        MPC_lam_hor[2,7] := (2.0 * MPC_Q[7] * (MPC_x_hor[2,7] - MPC_x_ref[7])) + (SS_A[1,7] * MPC_lam_hor[3,1]) + (SS_A[2,7] * MPC_lam_hor[3,2]) + (SS_A[3,7] * MPC_lam_hor[3,3]) + (SS_A[4,7] * MPC_lam_hor[3,4]) + (SS_A[5,7] * MPC_lam_hor[3,5]) + (SS_A[6,7] * MPC_lam_hor[3,6]) + (SS_A[7,7] * MPC_lam_hor[3,7]) + (SS_A[8,7] * MPC_lam_hor[3,8]);
        MPC_lam_hor[2,8] := (2.0 * MPC_Q[8] * (MPC_x_hor[2,8] - MPC_x_ref[8])) + (SS_A[1,8] * MPC_lam_hor[3,1]) + (SS_A[2,8] * MPC_lam_hor[3,2]) + (SS_A[3,8] * MPC_lam_hor[3,3]) + (SS_A[4,8] * MPC_lam_hor[3,4]) + (SS_A[5,8] * MPC_lam_hor[3,5]) + (SS_A[6,8] * MPC_lam_hor[3,6]) + (SS_A[7,8] * MPC_lam_hor[3,7]) + (SS_A[8,8] * MPC_lam_hor[3,8]);

        (* Backward Adjoint Step h = 1 *)
        MPC_grad_u[1,1] := (2.0 * MPC_R[1] * MPC_u_hor[1,1]) + 2.0 * MPC_S[1] * (MPC_u_hor[1,1] - MPC_u_hor[0,1]) - 2.0 * MPC_S[1] * (MPC_u_hor[2,1] - MPC_u_hor[1,1]) + (SS_B[1,1] * MPC_lam_hor[2,1]) + (SS_B[2,1] * MPC_lam_hor[2,2]) + (SS_B[3,1] * MPC_lam_hor[2,3]) + (SS_B[4,1] * MPC_lam_hor[2,4]) + (SS_B[5,1] * MPC_lam_hor[2,5]) + (SS_B[6,1] * MPC_lam_hor[2,6]) + (SS_B[7,1] * MPC_lam_hor[2,7]) + (SS_B[8,1] * MPC_lam_hor[2,8]);
        MPC_grad_u[1,2] := (2.0 * MPC_R[2] * MPC_u_hor[1,2]) + 2.0 * MPC_S[2] * (MPC_u_hor[1,2] - MPC_u_hor[0,2]) - 2.0 * MPC_S[2] * (MPC_u_hor[2,2] - MPC_u_hor[1,2]) + (SS_B[1,2] * MPC_lam_hor[2,1]) + (SS_B[2,2] * MPC_lam_hor[2,2]) + (SS_B[3,2] * MPC_lam_hor[2,3]) + (SS_B[4,2] * MPC_lam_hor[2,4]) + (SS_B[5,2] * MPC_lam_hor[2,5]) + (SS_B[6,2] * MPC_lam_hor[2,6]) + (SS_B[7,2] * MPC_lam_hor[2,7]) + (SS_B[8,2] * MPC_lam_hor[2,8]);
        MPC_grad_u[1,3] := (2.0 * MPC_R[3] * MPC_u_hor[1,3]) + 2.0 * MPC_S[3] * (MPC_u_hor[1,3] - MPC_u_hor[0,3]) - 2.0 * MPC_S[3] * (MPC_u_hor[2,3] - MPC_u_hor[1,3]) + (SS_B[1,3] * MPC_lam_hor[2,1]) + (SS_B[2,3] * MPC_lam_hor[2,2]) + (SS_B[3,3] * MPC_lam_hor[2,3]) + (SS_B[4,3] * MPC_lam_hor[2,4]) + (SS_B[5,3] * MPC_lam_hor[2,5]) + (SS_B[6,3] * MPC_lam_hor[2,6]) + (SS_B[7,3] * MPC_lam_hor[2,7]) + (SS_B[8,3] * MPC_lam_hor[2,8]);
        MPC_grad_u[1,4] := (2.0 * MPC_R[4] * MPC_u_hor[1,4]) + 2.0 * MPC_S[4] * (MPC_u_hor[1,4] - MPC_u_hor[0,4]) - 2.0 * MPC_S[4] * (MPC_u_hor[2,4] - MPC_u_hor[1,4]) + (SS_B[1,4] * MPC_lam_hor[2,1]) + (SS_B[2,4] * MPC_lam_hor[2,2]) + (SS_B[3,4] * MPC_lam_hor[2,3]) + (SS_B[4,4] * MPC_lam_hor[2,4]) + (SS_B[5,4] * MPC_lam_hor[2,5]) + (SS_B[6,4] * MPC_lam_hor[2,6]) + (SS_B[7,4] * MPC_lam_hor[2,7]) + (SS_B[8,4] * MPC_lam_hor[2,8]);
        MPC_grad_u[1,5] := (2.0 * MPC_R[5] * MPC_u_hor[1,5]) + 2.0 * MPC_S[5] * (MPC_u_hor[1,5] - MPC_u_hor[0,5]) - 2.0 * MPC_S[5] * (MPC_u_hor[2,5] - MPC_u_hor[1,5]) + (SS_B[1,5] * MPC_lam_hor[2,1]) + (SS_B[2,5] * MPC_lam_hor[2,2]) + (SS_B[3,5] * MPC_lam_hor[2,3]) + (SS_B[4,5] * MPC_lam_hor[2,4]) + (SS_B[5,5] * MPC_lam_hor[2,5]) + (SS_B[6,5] * MPC_lam_hor[2,6]) + (SS_B[7,5] * MPC_lam_hor[2,7]) + (SS_B[8,5] * MPC_lam_hor[2,8]);
        MPC_grad_u[1,6] := (2.0 * MPC_R[6] * MPC_u_hor[1,6]) + 2.0 * MPC_S[6] * (MPC_u_hor[1,6] - MPC_u_hor[0,6]) - 2.0 * MPC_S[6] * (MPC_u_hor[2,6] - MPC_u_hor[1,6]) + (SS_B[1,6] * MPC_lam_hor[2,1]) + (SS_B[2,6] * MPC_lam_hor[2,2]) + (SS_B[3,6] * MPC_lam_hor[2,3]) + (SS_B[4,6] * MPC_lam_hor[2,4]) + (SS_B[5,6] * MPC_lam_hor[2,5]) + (SS_B[6,6] * MPC_lam_hor[2,6]) + (SS_B[7,6] * MPC_lam_hor[2,7]) + (SS_B[8,6] * MPC_lam_hor[2,8]);
        MPC_lam_hor[1,1] := (2.0 * MPC_Q[1] * (MPC_x_hor[1,1] - MPC_x_ref[1])) + (SS_A[1,1] * MPC_lam_hor[2,1]) + (SS_A[2,1] * MPC_lam_hor[2,2]) + (SS_A[3,1] * MPC_lam_hor[2,3]) + (SS_A[4,1] * MPC_lam_hor[2,4]) + (SS_A[5,1] * MPC_lam_hor[2,5]) + (SS_A[6,1] * MPC_lam_hor[2,6]) + (SS_A[7,1] * MPC_lam_hor[2,7]) + (SS_A[8,1] * MPC_lam_hor[2,8]);
        MPC_lam_hor[1,2] := (2.0 * MPC_Q[2] * (MPC_x_hor[1,2] - MPC_x_ref[2])) + (SS_A[1,2] * MPC_lam_hor[2,1]) + (SS_A[2,2] * MPC_lam_hor[2,2]) + (SS_A[3,2] * MPC_lam_hor[2,3]) + (SS_A[4,2] * MPC_lam_hor[2,4]) + (SS_A[5,2] * MPC_lam_hor[2,5]) + (SS_A[6,2] * MPC_lam_hor[2,6]) + (SS_A[7,2] * MPC_lam_hor[2,7]) + (SS_A[8,2] * MPC_lam_hor[2,8]);
        MPC_lam_hor[1,3] := (2.0 * MPC_Q[3] * (MPC_x_hor[1,3] - MPC_x_ref[3])) + (SS_A[1,3] * MPC_lam_hor[2,1]) + (SS_A[2,3] * MPC_lam_hor[2,2]) + (SS_A[3,3] * MPC_lam_hor[2,3]) + (SS_A[4,3] * MPC_lam_hor[2,4]) + (SS_A[5,3] * MPC_lam_hor[2,5]) + (SS_A[6,3] * MPC_lam_hor[2,6]) + (SS_A[7,3] * MPC_lam_hor[2,7]) + (SS_A[8,3] * MPC_lam_hor[2,8]);
        MPC_lam_hor[1,4] := (2.0 * MPC_Q[4] * (MPC_x_hor[1,4] - MPC_x_ref[4])) + (SS_A[1,4] * MPC_lam_hor[2,1]) + (SS_A[2,4] * MPC_lam_hor[2,2]) + (SS_A[3,4] * MPC_lam_hor[2,3]) + (SS_A[4,4] * MPC_lam_hor[2,4]) + (SS_A[5,4] * MPC_lam_hor[2,5]) + (SS_A[6,4] * MPC_lam_hor[2,6]) + (SS_A[7,4] * MPC_lam_hor[2,7]) + (SS_A[8,4] * MPC_lam_hor[2,8]);
        MPC_lam_hor[1,5] := (2.0 * MPC_Q[5] * (MPC_x_hor[1,5] - MPC_x_ref[5])) + (SS_A[1,5] * MPC_lam_hor[2,1]) + (SS_A[2,5] * MPC_lam_hor[2,2]) + (SS_A[3,5] * MPC_lam_hor[2,3]) + (SS_A[4,5] * MPC_lam_hor[2,4]) + (SS_A[5,5] * MPC_lam_hor[2,5]) + (SS_A[6,5] * MPC_lam_hor[2,6]) + (SS_A[7,5] * MPC_lam_hor[2,7]) + (SS_A[8,5] * MPC_lam_hor[2,8]);
        MPC_lam_hor[1,6] := (2.0 * MPC_Q[6] * (MPC_x_hor[1,6] - MPC_x_ref[6])) + (SS_A[1,6] * MPC_lam_hor[2,1]) + (SS_A[2,6] * MPC_lam_hor[2,2]) + (SS_A[3,6] * MPC_lam_hor[2,3]) + (SS_A[4,6] * MPC_lam_hor[2,4]) + (SS_A[5,6] * MPC_lam_hor[2,5]) + (SS_A[6,6] * MPC_lam_hor[2,6]) + (SS_A[7,6] * MPC_lam_hor[2,7]) + (SS_A[8,6] * MPC_lam_hor[2,8]);
        MPC_lam_hor[1,7] := (2.0 * MPC_Q[7] * (MPC_x_hor[1,7] - MPC_x_ref[7])) + (SS_A[1,7] * MPC_lam_hor[2,1]) + (SS_A[2,7] * MPC_lam_hor[2,2]) + (SS_A[3,7] * MPC_lam_hor[2,3]) + (SS_A[4,7] * MPC_lam_hor[2,4]) + (SS_A[5,7] * MPC_lam_hor[2,5]) + (SS_A[6,7] * MPC_lam_hor[2,6]) + (SS_A[7,7] * MPC_lam_hor[2,7]) + (SS_A[8,7] * MPC_lam_hor[2,8]);
        MPC_lam_hor[1,8] := (2.0 * MPC_Q[8] * (MPC_x_hor[1,8] - MPC_x_ref[8])) + (SS_A[1,8] * MPC_lam_hor[2,1]) + (SS_A[2,8] * MPC_lam_hor[2,2]) + (SS_A[3,8] * MPC_lam_hor[2,3]) + (SS_A[4,8] * MPC_lam_hor[2,4]) + (SS_A[5,8] * MPC_lam_hor[2,5]) + (SS_A[6,8] * MPC_lam_hor[2,6]) + (SS_A[7,8] * MPC_lam_hor[2,7]) + (SS_A[8,8] * MPC_lam_hor[2,8]);

        (* Backward Adjoint Step h = 0 *)
        MPC_grad_u[0,1] := (2.0 * MPC_R[1] * MPC_u_hor[0,1]) + 2.0 * MPC_S[1] * (MPC_u_hor[0,1] - MPC_u_prev[1]) - 2.0 * MPC_S[1] * (MPC_u_hor[1,1] - MPC_u_hor[0,1]) + (SS_B[1,1] * MPC_lam_hor[1,1]) + (SS_B[2,1] * MPC_lam_hor[1,2]) + (SS_B[3,1] * MPC_lam_hor[1,3]) + (SS_B[4,1] * MPC_lam_hor[1,4]) + (SS_B[5,1] * MPC_lam_hor[1,5]) + (SS_B[6,1] * MPC_lam_hor[1,6]) + (SS_B[7,1] * MPC_lam_hor[1,7]) + (SS_B[8,1] * MPC_lam_hor[1,8]);
        MPC_grad_u[0,2] := (2.0 * MPC_R[2] * MPC_u_hor[0,2]) + 2.0 * MPC_S[2] * (MPC_u_hor[0,2] - MPC_u_prev[2]) - 2.0 * MPC_S[2] * (MPC_u_hor[1,2] - MPC_u_hor[0,2]) + (SS_B[1,2] * MPC_lam_hor[1,1]) + (SS_B[2,2] * MPC_lam_hor[1,2]) + (SS_B[3,2] * MPC_lam_hor[1,3]) + (SS_B[4,2] * MPC_lam_hor[1,4]) + (SS_B[5,2] * MPC_lam_hor[1,5]) + (SS_B[6,2] * MPC_lam_hor[1,6]) + (SS_B[7,2] * MPC_lam_hor[1,7]) + (SS_B[8,2] * MPC_lam_hor[1,8]);
        MPC_grad_u[0,3] := (2.0 * MPC_R[3] * MPC_u_hor[0,3]) + 2.0 * MPC_S[3] * (MPC_u_hor[0,3] - MPC_u_prev[3]) - 2.0 * MPC_S[3] * (MPC_u_hor[1,3] - MPC_u_hor[0,3]) + (SS_B[1,3] * MPC_lam_hor[1,1]) + (SS_B[2,3] * MPC_lam_hor[1,2]) + (SS_B[3,3] * MPC_lam_hor[1,3]) + (SS_B[4,3] * MPC_lam_hor[1,4]) + (SS_B[5,3] * MPC_lam_hor[1,5]) + (SS_B[6,3] * MPC_lam_hor[1,6]) + (SS_B[7,3] * MPC_lam_hor[1,7]) + (SS_B[8,3] * MPC_lam_hor[1,8]);
        MPC_grad_u[0,4] := (2.0 * MPC_R[4] * MPC_u_hor[0,4]) + 2.0 * MPC_S[4] * (MPC_u_hor[0,4] - MPC_u_prev[4]) - 2.0 * MPC_S[4] * (MPC_u_hor[1,4] - MPC_u_hor[0,4]) + (SS_B[1,4] * MPC_lam_hor[1,1]) + (SS_B[2,4] * MPC_lam_hor[1,2]) + (SS_B[3,4] * MPC_lam_hor[1,3]) + (SS_B[4,4] * MPC_lam_hor[1,4]) + (SS_B[5,4] * MPC_lam_hor[1,5]) + (SS_B[6,4] * MPC_lam_hor[1,6]) + (SS_B[7,4] * MPC_lam_hor[1,7]) + (SS_B[8,4] * MPC_lam_hor[1,8]);
        MPC_grad_u[0,5] := (2.0 * MPC_R[5] * MPC_u_hor[0,5]) + 2.0 * MPC_S[5] * (MPC_u_hor[0,5] - MPC_u_prev[5]) - 2.0 * MPC_S[5] * (MPC_u_hor[1,5] - MPC_u_hor[0,5]) + (SS_B[1,5] * MPC_lam_hor[1,1]) + (SS_B[2,5] * MPC_lam_hor[1,2]) + (SS_B[3,5] * MPC_lam_hor[1,3]) + (SS_B[4,5] * MPC_lam_hor[1,4]) + (SS_B[5,5] * MPC_lam_hor[1,5]) + (SS_B[6,5] * MPC_lam_hor[1,6]) + (SS_B[7,5] * MPC_lam_hor[1,7]) + (SS_B[8,5] * MPC_lam_hor[1,8]);
        MPC_grad_u[0,6] := (2.0 * MPC_R[6] * MPC_u_hor[0,6]) + 2.0 * MPC_S[6] * (MPC_u_hor[0,6] - MPC_u_prev[6]) - 2.0 * MPC_S[6] * (MPC_u_hor[1,6] - MPC_u_hor[0,6]) + (SS_B[1,6] * MPC_lam_hor[1,1]) + (SS_B[2,6] * MPC_lam_hor[1,2]) + (SS_B[3,6] * MPC_lam_hor[1,3]) + (SS_B[4,6] * MPC_lam_hor[1,4]) + (SS_B[5,6] * MPC_lam_hor[1,5]) + (SS_B[6,6] * MPC_lam_hor[1,6]) + (SS_B[7,6] * MPC_lam_hor[1,7]) + (SS_B[8,6] * MPC_lam_hor[1,8]);

        (* D. Projected Gradient Descent Update with Box & Slew-Rate Constraints *)
        MPC_u_hor[0,1] := MPC_u_hor[0,1] - (MPC_StepAlpha * MPC_grad_u[0,1]);
        IF MPC_u_hor[0,1] < MPC_u_min[1] THEN
            MPC_u_hor[0,1] := MPC_u_min[1];
        ELSIF MPC_u_hor[0,1] > MPC_u_max[1] THEN
            MPC_u_hor[0,1] := MPC_u_max[1];
        END_IF;
        IF (MPC_u_hor[0,1] - MPC_u_prev[1]) > MPC_du_max[1] THEN
            MPC_u_hor[0,1] := MPC_u_prev[1] + MPC_du_max[1];
        ELSIF (MPC_u_hor[0,1] - MPC_u_prev[1]) < (-MPC_du_max[1]) THEN
            MPC_u_hor[0,1] := MPC_u_prev[1] - MPC_du_max[1];
        END_IF;
        MPC_u_hor[0,2] := MPC_u_hor[0,2] - (MPC_StepAlpha * MPC_grad_u[0,2]);
        IF MPC_u_hor[0,2] < MPC_u_min[2] THEN
            MPC_u_hor[0,2] := MPC_u_min[2];
        ELSIF MPC_u_hor[0,2] > MPC_u_max[2] THEN
            MPC_u_hor[0,2] := MPC_u_max[2];
        END_IF;
        IF (MPC_u_hor[0,2] - MPC_u_prev[2]) > MPC_du_max[2] THEN
            MPC_u_hor[0,2] := MPC_u_prev[2] + MPC_du_max[2];
        ELSIF (MPC_u_hor[0,2] - MPC_u_prev[2]) < (-MPC_du_max[2]) THEN
            MPC_u_hor[0,2] := MPC_u_prev[2] - MPC_du_max[2];
        END_IF;
        MPC_u_hor[0,3] := MPC_u_hor[0,3] - (MPC_StepAlpha * MPC_grad_u[0,3]);
        IF MPC_u_hor[0,3] < MPC_u_min[3] THEN
            MPC_u_hor[0,3] := MPC_u_min[3];
        ELSIF MPC_u_hor[0,3] > MPC_u_max[3] THEN
            MPC_u_hor[0,3] := MPC_u_max[3];
        END_IF;
        IF (MPC_u_hor[0,3] - MPC_u_prev[3]) > MPC_du_max[3] THEN
            MPC_u_hor[0,3] := MPC_u_prev[3] + MPC_du_max[3];
        ELSIF (MPC_u_hor[0,3] - MPC_u_prev[3]) < (-MPC_du_max[3]) THEN
            MPC_u_hor[0,3] := MPC_u_prev[3] - MPC_du_max[3];
        END_IF;
        MPC_u_hor[0,4] := MPC_u_hor[0,4] - (MPC_StepAlpha * MPC_grad_u[0,4]);
        IF MPC_u_hor[0,4] < MPC_u_min[4] THEN
            MPC_u_hor[0,4] := MPC_u_min[4];
        ELSIF MPC_u_hor[0,4] > MPC_u_max[4] THEN
            MPC_u_hor[0,4] := MPC_u_max[4];
        END_IF;
        IF (MPC_u_hor[0,4] - MPC_u_prev[4]) > MPC_du_max[4] THEN
            MPC_u_hor[0,4] := MPC_u_prev[4] + MPC_du_max[4];
        ELSIF (MPC_u_hor[0,4] - MPC_u_prev[4]) < (-MPC_du_max[4]) THEN
            MPC_u_hor[0,4] := MPC_u_prev[4] - MPC_du_max[4];
        END_IF;
        MPC_u_hor[0,5] := MPC_u_hor[0,5] - (MPC_StepAlpha * MPC_grad_u[0,5]);
        IF MPC_u_hor[0,5] < MPC_u_min[5] THEN
            MPC_u_hor[0,5] := MPC_u_min[5];
        ELSIF MPC_u_hor[0,5] > MPC_u_max[5] THEN
            MPC_u_hor[0,5] := MPC_u_max[5];
        END_IF;
        IF (MPC_u_hor[0,5] - MPC_u_prev[5]) > MPC_du_max[5] THEN
            MPC_u_hor[0,5] := MPC_u_prev[5] + MPC_du_max[5];
        ELSIF (MPC_u_hor[0,5] - MPC_u_prev[5]) < (-MPC_du_max[5]) THEN
            MPC_u_hor[0,5] := MPC_u_prev[5] - MPC_du_max[5];
        END_IF;
        MPC_u_hor[0,6] := MPC_u_hor[0,6] - (MPC_StepAlpha * MPC_grad_u[0,6]);
        IF MPC_u_hor[0,6] < MPC_u_min[6] THEN
            MPC_u_hor[0,6] := MPC_u_min[6];
        ELSIF MPC_u_hor[0,6] > MPC_u_max[6] THEN
            MPC_u_hor[0,6] := MPC_u_max[6];
        END_IF;
        IF (MPC_u_hor[0,6] - MPC_u_prev[6]) > MPC_du_max[6] THEN
            MPC_u_hor[0,6] := MPC_u_prev[6] + MPC_du_max[6];
        ELSIF (MPC_u_hor[0,6] - MPC_u_prev[6]) < (-MPC_du_max[6]) THEN
            MPC_u_hor[0,6] := MPC_u_prev[6] - MPC_du_max[6];
        END_IF;
        MPC_u_hor[1,1] := MPC_u_hor[1,1] - (MPC_StepAlpha * MPC_grad_u[1,1]);
        IF MPC_u_hor[1,1] < MPC_u_min[1] THEN
            MPC_u_hor[1,1] := MPC_u_min[1];
        ELSIF MPC_u_hor[1,1] > MPC_u_max[1] THEN
            MPC_u_hor[1,1] := MPC_u_max[1];
        END_IF;
        IF (MPC_u_hor[1,1] - MPC_u_hor[0,1]) > MPC_du_max[1] THEN
            MPC_u_hor[1,1] := MPC_u_hor[0,1] + MPC_du_max[1];
        ELSIF (MPC_u_hor[1,1] - MPC_u_hor[0,1]) < (-MPC_du_max[1]) THEN
            MPC_u_hor[1,1] := MPC_u_hor[0,1] - MPC_du_max[1];
        END_IF;
        MPC_u_hor[1,2] := MPC_u_hor[1,2] - (MPC_StepAlpha * MPC_grad_u[1,2]);
        IF MPC_u_hor[1,2] < MPC_u_min[2] THEN
            MPC_u_hor[1,2] := MPC_u_min[2];
        ELSIF MPC_u_hor[1,2] > MPC_u_max[2] THEN
            MPC_u_hor[1,2] := MPC_u_max[2];
        END_IF;
        IF (MPC_u_hor[1,2] - MPC_u_hor[0,2]) > MPC_du_max[2] THEN
            MPC_u_hor[1,2] := MPC_u_hor[0,2] + MPC_du_max[2];
        ELSIF (MPC_u_hor[1,2] - MPC_u_hor[0,2]) < (-MPC_du_max[2]) THEN
            MPC_u_hor[1,2] := MPC_u_hor[0,2] - MPC_du_max[2];
        END_IF;
        MPC_u_hor[1,3] := MPC_u_hor[1,3] - (MPC_StepAlpha * MPC_grad_u[1,3]);
        IF MPC_u_hor[1,3] < MPC_u_min[3] THEN
            MPC_u_hor[1,3] := MPC_u_min[3];
        ELSIF MPC_u_hor[1,3] > MPC_u_max[3] THEN
            MPC_u_hor[1,3] := MPC_u_max[3];
        END_IF;
        IF (MPC_u_hor[1,3] - MPC_u_hor[0,3]) > MPC_du_max[3] THEN
            MPC_u_hor[1,3] := MPC_u_hor[0,3] + MPC_du_max[3];
        ELSIF (MPC_u_hor[1,3] - MPC_u_hor[0,3]) < (-MPC_du_max[3]) THEN
            MPC_u_hor[1,3] := MPC_u_hor[0,3] - MPC_du_max[3];
        END_IF;
        MPC_u_hor[1,4] := MPC_u_hor[1,4] - (MPC_StepAlpha * MPC_grad_u[1,4]);
        IF MPC_u_hor[1,4] < MPC_u_min[4] THEN
            MPC_u_hor[1,4] := MPC_u_min[4];
        ELSIF MPC_u_hor[1,4] > MPC_u_max[4] THEN
            MPC_u_hor[1,4] := MPC_u_max[4];
        END_IF;
        IF (MPC_u_hor[1,4] - MPC_u_hor[0,4]) > MPC_du_max[4] THEN
            MPC_u_hor[1,4] := MPC_u_hor[0,4] + MPC_du_max[4];
        ELSIF (MPC_u_hor[1,4] - MPC_u_hor[0,4]) < (-MPC_du_max[4]) THEN
            MPC_u_hor[1,4] := MPC_u_hor[0,4] - MPC_du_max[4];
        END_IF;
        MPC_u_hor[1,5] := MPC_u_hor[1,5] - (MPC_StepAlpha * MPC_grad_u[1,5]);
        IF MPC_u_hor[1,5] < MPC_u_min[5] THEN
            MPC_u_hor[1,5] := MPC_u_min[5];
        ELSIF MPC_u_hor[1,5] > MPC_u_max[5] THEN
            MPC_u_hor[1,5] := MPC_u_max[5];
        END_IF;
        IF (MPC_u_hor[1,5] - MPC_u_hor[0,5]) > MPC_du_max[5] THEN
            MPC_u_hor[1,5] := MPC_u_hor[0,5] + MPC_du_max[5];
        ELSIF (MPC_u_hor[1,5] - MPC_u_hor[0,5]) < (-MPC_du_max[5]) THEN
            MPC_u_hor[1,5] := MPC_u_hor[0,5] - MPC_du_max[5];
        END_IF;
        MPC_u_hor[1,6] := MPC_u_hor[1,6] - (MPC_StepAlpha * MPC_grad_u[1,6]);
        IF MPC_u_hor[1,6] < MPC_u_min[6] THEN
            MPC_u_hor[1,6] := MPC_u_min[6];
        ELSIF MPC_u_hor[1,6] > MPC_u_max[6] THEN
            MPC_u_hor[1,6] := MPC_u_max[6];
        END_IF;
        IF (MPC_u_hor[1,6] - MPC_u_hor[0,6]) > MPC_du_max[6] THEN
            MPC_u_hor[1,6] := MPC_u_hor[0,6] + MPC_du_max[6];
        ELSIF (MPC_u_hor[1,6] - MPC_u_hor[0,6]) < (-MPC_du_max[6]) THEN
            MPC_u_hor[1,6] := MPC_u_hor[0,6] - MPC_du_max[6];
        END_IF;
        MPC_u_hor[2,1] := MPC_u_hor[2,1] - (MPC_StepAlpha * MPC_grad_u[2,1]);
        IF MPC_u_hor[2,1] < MPC_u_min[1] THEN
            MPC_u_hor[2,1] := MPC_u_min[1];
        ELSIF MPC_u_hor[2,1] > MPC_u_max[1] THEN
            MPC_u_hor[2,1] := MPC_u_max[1];
        END_IF;
        IF (MPC_u_hor[2,1] - MPC_u_hor[1,1]) > MPC_du_max[1] THEN
            MPC_u_hor[2,1] := MPC_u_hor[1,1] + MPC_du_max[1];
        ELSIF (MPC_u_hor[2,1] - MPC_u_hor[1,1]) < (-MPC_du_max[1]) THEN
            MPC_u_hor[2,1] := MPC_u_hor[1,1] - MPC_du_max[1];
        END_IF;
        MPC_u_hor[2,2] := MPC_u_hor[2,2] - (MPC_StepAlpha * MPC_grad_u[2,2]);
        IF MPC_u_hor[2,2] < MPC_u_min[2] THEN
            MPC_u_hor[2,2] := MPC_u_min[2];
        ELSIF MPC_u_hor[2,2] > MPC_u_max[2] THEN
            MPC_u_hor[2,2] := MPC_u_max[2];
        END_IF;
        IF (MPC_u_hor[2,2] - MPC_u_hor[1,2]) > MPC_du_max[2] THEN
            MPC_u_hor[2,2] := MPC_u_hor[1,2] + MPC_du_max[2];
        ELSIF (MPC_u_hor[2,2] - MPC_u_hor[1,2]) < (-MPC_du_max[2]) THEN
            MPC_u_hor[2,2] := MPC_u_hor[1,2] - MPC_du_max[2];
        END_IF;
        MPC_u_hor[2,3] := MPC_u_hor[2,3] - (MPC_StepAlpha * MPC_grad_u[2,3]);
        IF MPC_u_hor[2,3] < MPC_u_min[3] THEN
            MPC_u_hor[2,3] := MPC_u_min[3];
        ELSIF MPC_u_hor[2,3] > MPC_u_max[3] THEN
            MPC_u_hor[2,3] := MPC_u_max[3];
        END_IF;
        IF (MPC_u_hor[2,3] - MPC_u_hor[1,3]) > MPC_du_max[3] THEN
            MPC_u_hor[2,3] := MPC_u_hor[1,3] + MPC_du_max[3];
        ELSIF (MPC_u_hor[2,3] - MPC_u_hor[1,3]) < (-MPC_du_max[3]) THEN
            MPC_u_hor[2,3] := MPC_u_hor[1,3] - MPC_du_max[3];
        END_IF;
        MPC_u_hor[2,4] := MPC_u_hor[2,4] - (MPC_StepAlpha * MPC_grad_u[2,4]);
        IF MPC_u_hor[2,4] < MPC_u_min[4] THEN
            MPC_u_hor[2,4] := MPC_u_min[4];
        ELSIF MPC_u_hor[2,4] > MPC_u_max[4] THEN
            MPC_u_hor[2,4] := MPC_u_max[4];
        END_IF;
        IF (MPC_u_hor[2,4] - MPC_u_hor[1,4]) > MPC_du_max[4] THEN
            MPC_u_hor[2,4] := MPC_u_hor[1,4] + MPC_du_max[4];
        ELSIF (MPC_u_hor[2,4] - MPC_u_hor[1,4]) < (-MPC_du_max[4]) THEN
            MPC_u_hor[2,4] := MPC_u_hor[1,4] - MPC_du_max[4];
        END_IF;
        MPC_u_hor[2,5] := MPC_u_hor[2,5] - (MPC_StepAlpha * MPC_grad_u[2,5]);
        IF MPC_u_hor[2,5] < MPC_u_min[5] THEN
            MPC_u_hor[2,5] := MPC_u_min[5];
        ELSIF MPC_u_hor[2,5] > MPC_u_max[5] THEN
            MPC_u_hor[2,5] := MPC_u_max[5];
        END_IF;
        IF (MPC_u_hor[2,5] - MPC_u_hor[1,5]) > MPC_du_max[5] THEN
            MPC_u_hor[2,5] := MPC_u_hor[1,5] + MPC_du_max[5];
        ELSIF (MPC_u_hor[2,5] - MPC_u_hor[1,5]) < (-MPC_du_max[5]) THEN
            MPC_u_hor[2,5] := MPC_u_hor[1,5] - MPC_du_max[5];
        END_IF;
        MPC_u_hor[2,6] := MPC_u_hor[2,6] - (MPC_StepAlpha * MPC_grad_u[2,6]);
        IF MPC_u_hor[2,6] < MPC_u_min[6] THEN
            MPC_u_hor[2,6] := MPC_u_min[6];
        ELSIF MPC_u_hor[2,6] > MPC_u_max[6] THEN
            MPC_u_hor[2,6] := MPC_u_max[6];
        END_IF;
        IF (MPC_u_hor[2,6] - MPC_u_hor[1,6]) > MPC_du_max[6] THEN
            MPC_u_hor[2,6] := MPC_u_hor[1,6] + MPC_du_max[6];
        ELSIF (MPC_u_hor[2,6] - MPC_u_hor[1,6]) < (-MPC_du_max[6]) THEN
            MPC_u_hor[2,6] := MPC_u_hor[1,6] - MPC_du_max[6];
        END_IF;
        MPC_u_hor[3,1] := MPC_u_hor[3,1] - (MPC_StepAlpha * MPC_grad_u[3,1]);
        IF MPC_u_hor[3,1] < MPC_u_min[1] THEN
            MPC_u_hor[3,1] := MPC_u_min[1];
        ELSIF MPC_u_hor[3,1] > MPC_u_max[1] THEN
            MPC_u_hor[3,1] := MPC_u_max[1];
        END_IF;
        IF (MPC_u_hor[3,1] - MPC_u_hor[2,1]) > MPC_du_max[1] THEN
            MPC_u_hor[3,1] := MPC_u_hor[2,1] + MPC_du_max[1];
        ELSIF (MPC_u_hor[3,1] - MPC_u_hor[2,1]) < (-MPC_du_max[1]) THEN
            MPC_u_hor[3,1] := MPC_u_hor[2,1] - MPC_du_max[1];
        END_IF;
        MPC_u_hor[3,2] := MPC_u_hor[3,2] - (MPC_StepAlpha * MPC_grad_u[3,2]);
        IF MPC_u_hor[3,2] < MPC_u_min[2] THEN
            MPC_u_hor[3,2] := MPC_u_min[2];
        ELSIF MPC_u_hor[3,2] > MPC_u_max[2] THEN
            MPC_u_hor[3,2] := MPC_u_max[2];
        END_IF;
        IF (MPC_u_hor[3,2] - MPC_u_hor[2,2]) > MPC_du_max[2] THEN
            MPC_u_hor[3,2] := MPC_u_hor[2,2] + MPC_du_max[2];
        ELSIF (MPC_u_hor[3,2] - MPC_u_hor[2,2]) < (-MPC_du_max[2]) THEN
            MPC_u_hor[3,2] := MPC_u_hor[2,2] - MPC_du_max[2];
        END_IF;
        MPC_u_hor[3,3] := MPC_u_hor[3,3] - (MPC_StepAlpha * MPC_grad_u[3,3]);
        IF MPC_u_hor[3,3] < MPC_u_min[3] THEN
            MPC_u_hor[3,3] := MPC_u_min[3];
        ELSIF MPC_u_hor[3,3] > MPC_u_max[3] THEN
            MPC_u_hor[3,3] := MPC_u_max[3];
        END_IF;
        IF (MPC_u_hor[3,3] - MPC_u_hor[2,3]) > MPC_du_max[3] THEN
            MPC_u_hor[3,3] := MPC_u_hor[2,3] + MPC_du_max[3];
        ELSIF (MPC_u_hor[3,3] - MPC_u_hor[2,3]) < (-MPC_du_max[3]) THEN
            MPC_u_hor[3,3] := MPC_u_hor[2,3] - MPC_du_max[3];
        END_IF;
        MPC_u_hor[3,4] := MPC_u_hor[3,4] - (MPC_StepAlpha * MPC_grad_u[3,4]);
        IF MPC_u_hor[3,4] < MPC_u_min[4] THEN
            MPC_u_hor[3,4] := MPC_u_min[4];
        ELSIF MPC_u_hor[3,4] > MPC_u_max[4] THEN
            MPC_u_hor[3,4] := MPC_u_max[4];
        END_IF;
        IF (MPC_u_hor[3,4] - MPC_u_hor[2,4]) > MPC_du_max[4] THEN
            MPC_u_hor[3,4] := MPC_u_hor[2,4] + MPC_du_max[4];
        ELSIF (MPC_u_hor[3,4] - MPC_u_hor[2,4]) < (-MPC_du_max[4]) THEN
            MPC_u_hor[3,4] := MPC_u_hor[2,4] - MPC_du_max[4];
        END_IF;
        MPC_u_hor[3,5] := MPC_u_hor[3,5] - (MPC_StepAlpha * MPC_grad_u[3,5]);
        IF MPC_u_hor[3,5] < MPC_u_min[5] THEN
            MPC_u_hor[3,5] := MPC_u_min[5];
        ELSIF MPC_u_hor[3,5] > MPC_u_max[5] THEN
            MPC_u_hor[3,5] := MPC_u_max[5];
        END_IF;
        IF (MPC_u_hor[3,5] - MPC_u_hor[2,5]) > MPC_du_max[5] THEN
            MPC_u_hor[3,5] := MPC_u_hor[2,5] + MPC_du_max[5];
        ELSIF (MPC_u_hor[3,5] - MPC_u_hor[2,5]) < (-MPC_du_max[5]) THEN
            MPC_u_hor[3,5] := MPC_u_hor[2,5] - MPC_du_max[5];
        END_IF;
        MPC_u_hor[3,6] := MPC_u_hor[3,6] - (MPC_StepAlpha * MPC_grad_u[3,6]);
        IF MPC_u_hor[3,6] < MPC_u_min[6] THEN
            MPC_u_hor[3,6] := MPC_u_min[6];
        ELSIF MPC_u_hor[3,6] > MPC_u_max[6] THEN
            MPC_u_hor[3,6] := MPC_u_max[6];
        END_IF;
        IF (MPC_u_hor[3,6] - MPC_u_hor[2,6]) > MPC_du_max[6] THEN
            MPC_u_hor[3,6] := MPC_u_hor[2,6] + MPC_du_max[6];
        ELSIF (MPC_u_hor[3,6] - MPC_u_hor[2,6]) < (-MPC_du_max[6]) THEN
            MPC_u_hor[3,6] := MPC_u_hor[2,6] - MPC_du_max[6];
        END_IF;
        MPC_u_hor[4,1] := MPC_u_hor[4,1] - (MPC_StepAlpha * MPC_grad_u[4,1]);
        IF MPC_u_hor[4,1] < MPC_u_min[1] THEN
            MPC_u_hor[4,1] := MPC_u_min[1];
        ELSIF MPC_u_hor[4,1] > MPC_u_max[1] THEN
            MPC_u_hor[4,1] := MPC_u_max[1];
        END_IF;
        IF (MPC_u_hor[4,1] - MPC_u_hor[3,1]) > MPC_du_max[1] THEN
            MPC_u_hor[4,1] := MPC_u_hor[3,1] + MPC_du_max[1];
        ELSIF (MPC_u_hor[4,1] - MPC_u_hor[3,1]) < (-MPC_du_max[1]) THEN
            MPC_u_hor[4,1] := MPC_u_hor[3,1] - MPC_du_max[1];
        END_IF;
        MPC_u_hor[4,2] := MPC_u_hor[4,2] - (MPC_StepAlpha * MPC_grad_u[4,2]);
        IF MPC_u_hor[4,2] < MPC_u_min[2] THEN
            MPC_u_hor[4,2] := MPC_u_min[2];
        ELSIF MPC_u_hor[4,2] > MPC_u_max[2] THEN
            MPC_u_hor[4,2] := MPC_u_max[2];
        END_IF;
        IF (MPC_u_hor[4,2] - MPC_u_hor[3,2]) > MPC_du_max[2] THEN
            MPC_u_hor[4,2] := MPC_u_hor[3,2] + MPC_du_max[2];
        ELSIF (MPC_u_hor[4,2] - MPC_u_hor[3,2]) < (-MPC_du_max[2]) THEN
            MPC_u_hor[4,2] := MPC_u_hor[3,2] - MPC_du_max[2];
        END_IF;
        MPC_u_hor[4,3] := MPC_u_hor[4,3] - (MPC_StepAlpha * MPC_grad_u[4,3]);
        IF MPC_u_hor[4,3] < MPC_u_min[3] THEN
            MPC_u_hor[4,3] := MPC_u_min[3];
        ELSIF MPC_u_hor[4,3] > MPC_u_max[3] THEN
            MPC_u_hor[4,3] := MPC_u_max[3];
        END_IF;
        IF (MPC_u_hor[4,3] - MPC_u_hor[3,3]) > MPC_du_max[3] THEN
            MPC_u_hor[4,3] := MPC_u_hor[3,3] + MPC_du_max[3];
        ELSIF (MPC_u_hor[4,3] - MPC_u_hor[3,3]) < (-MPC_du_max[3]) THEN
            MPC_u_hor[4,3] := MPC_u_hor[3,3] - MPC_du_max[3];
        END_IF;
        MPC_u_hor[4,4] := MPC_u_hor[4,4] - (MPC_StepAlpha * MPC_grad_u[4,4]);
        IF MPC_u_hor[4,4] < MPC_u_min[4] THEN
            MPC_u_hor[4,4] := MPC_u_min[4];
        ELSIF MPC_u_hor[4,4] > MPC_u_max[4] THEN
            MPC_u_hor[4,4] := MPC_u_max[4];
        END_IF;
        IF (MPC_u_hor[4,4] - MPC_u_hor[3,4]) > MPC_du_max[4] THEN
            MPC_u_hor[4,4] := MPC_u_hor[3,4] + MPC_du_max[4];
        ELSIF (MPC_u_hor[4,4] - MPC_u_hor[3,4]) < (-MPC_du_max[4]) THEN
            MPC_u_hor[4,4] := MPC_u_hor[3,4] - MPC_du_max[4];
        END_IF;
        MPC_u_hor[4,5] := MPC_u_hor[4,5] - (MPC_StepAlpha * MPC_grad_u[4,5]);
        IF MPC_u_hor[4,5] < MPC_u_min[5] THEN
            MPC_u_hor[4,5] := MPC_u_min[5];
        ELSIF MPC_u_hor[4,5] > MPC_u_max[5] THEN
            MPC_u_hor[4,5] := MPC_u_max[5];
        END_IF;
        IF (MPC_u_hor[4,5] - MPC_u_hor[3,5]) > MPC_du_max[5] THEN
            MPC_u_hor[4,5] := MPC_u_hor[3,5] + MPC_du_max[5];
        ELSIF (MPC_u_hor[4,5] - MPC_u_hor[3,5]) < (-MPC_du_max[5]) THEN
            MPC_u_hor[4,5] := MPC_u_hor[3,5] - MPC_du_max[5];
        END_IF;
        MPC_u_hor[4,6] := MPC_u_hor[4,6] - (MPC_StepAlpha * MPC_grad_u[4,6]);
        IF MPC_u_hor[4,6] < MPC_u_min[6] THEN
            MPC_u_hor[4,6] := MPC_u_min[6];
        ELSIF MPC_u_hor[4,6] > MPC_u_max[6] THEN
            MPC_u_hor[4,6] := MPC_u_max[6];
        END_IF;
        IF (MPC_u_hor[4,6] - MPC_u_hor[3,6]) > MPC_du_max[6] THEN
            MPC_u_hor[4,6] := MPC_u_hor[3,6] + MPC_du_max[6];
        ELSIF (MPC_u_hor[4,6] - MPC_u_hor[3,6]) < (-MPC_du_max[6]) THEN
            MPC_u_hor[4,6] := MPC_u_hor[3,6] - MPC_du_max[6];
        END_IF;
        MPC_u_hor[5,1] := MPC_u_hor[5,1] - (MPC_StepAlpha * MPC_grad_u[5,1]);
        IF MPC_u_hor[5,1] < MPC_u_min[1] THEN
            MPC_u_hor[5,1] := MPC_u_min[1];
        ELSIF MPC_u_hor[5,1] > MPC_u_max[1] THEN
            MPC_u_hor[5,1] := MPC_u_max[1];
        END_IF;
        IF (MPC_u_hor[5,1] - MPC_u_hor[4,1]) > MPC_du_max[1] THEN
            MPC_u_hor[5,1] := MPC_u_hor[4,1] + MPC_du_max[1];
        ELSIF (MPC_u_hor[5,1] - MPC_u_hor[4,1]) < (-MPC_du_max[1]) THEN
            MPC_u_hor[5,1] := MPC_u_hor[4,1] - MPC_du_max[1];
        END_IF;
        MPC_u_hor[5,2] := MPC_u_hor[5,2] - (MPC_StepAlpha * MPC_grad_u[5,2]);
        IF MPC_u_hor[5,2] < MPC_u_min[2] THEN
            MPC_u_hor[5,2] := MPC_u_min[2];
        ELSIF MPC_u_hor[5,2] > MPC_u_max[2] THEN
            MPC_u_hor[5,2] := MPC_u_max[2];
        END_IF;
        IF (MPC_u_hor[5,2] - MPC_u_hor[4,2]) > MPC_du_max[2] THEN
            MPC_u_hor[5,2] := MPC_u_hor[4,2] + MPC_du_max[2];
        ELSIF (MPC_u_hor[5,2] - MPC_u_hor[4,2]) < (-MPC_du_max[2]) THEN
            MPC_u_hor[5,2] := MPC_u_hor[4,2] - MPC_du_max[2];
        END_IF;
        MPC_u_hor[5,3] := MPC_u_hor[5,3] - (MPC_StepAlpha * MPC_grad_u[5,3]);
        IF MPC_u_hor[5,3] < MPC_u_min[3] THEN
            MPC_u_hor[5,3] := MPC_u_min[3];
        ELSIF MPC_u_hor[5,3] > MPC_u_max[3] THEN
            MPC_u_hor[5,3] := MPC_u_max[3];
        END_IF;
        IF (MPC_u_hor[5,3] - MPC_u_hor[4,3]) > MPC_du_max[3] THEN
            MPC_u_hor[5,3] := MPC_u_hor[4,3] + MPC_du_max[3];
        ELSIF (MPC_u_hor[5,3] - MPC_u_hor[4,3]) < (-MPC_du_max[3]) THEN
            MPC_u_hor[5,3] := MPC_u_hor[4,3] - MPC_du_max[3];
        END_IF;
        MPC_u_hor[5,4] := MPC_u_hor[5,4] - (MPC_StepAlpha * MPC_grad_u[5,4]);
        IF MPC_u_hor[5,4] < MPC_u_min[4] THEN
            MPC_u_hor[5,4] := MPC_u_min[4];
        ELSIF MPC_u_hor[5,4] > MPC_u_max[4] THEN
            MPC_u_hor[5,4] := MPC_u_max[4];
        END_IF;
        IF (MPC_u_hor[5,4] - MPC_u_hor[4,4]) > MPC_du_max[4] THEN
            MPC_u_hor[5,4] := MPC_u_hor[4,4] + MPC_du_max[4];
        ELSIF (MPC_u_hor[5,4] - MPC_u_hor[4,4]) < (-MPC_du_max[4]) THEN
            MPC_u_hor[5,4] := MPC_u_hor[4,4] - MPC_du_max[4];
        END_IF;
        MPC_u_hor[5,5] := MPC_u_hor[5,5] - (MPC_StepAlpha * MPC_grad_u[5,5]);
        IF MPC_u_hor[5,5] < MPC_u_min[5] THEN
            MPC_u_hor[5,5] := MPC_u_min[5];
        ELSIF MPC_u_hor[5,5] > MPC_u_max[5] THEN
            MPC_u_hor[5,5] := MPC_u_max[5];
        END_IF;
        IF (MPC_u_hor[5,5] - MPC_u_hor[4,5]) > MPC_du_max[5] THEN
            MPC_u_hor[5,5] := MPC_u_hor[4,5] + MPC_du_max[5];
        ELSIF (MPC_u_hor[5,5] - MPC_u_hor[4,5]) < (-MPC_du_max[5]) THEN
            MPC_u_hor[5,5] := MPC_u_hor[4,5] - MPC_du_max[5];
        END_IF;
        MPC_u_hor[5,6] := MPC_u_hor[5,6] - (MPC_StepAlpha * MPC_grad_u[5,6]);
        IF MPC_u_hor[5,6] < MPC_u_min[6] THEN
            MPC_u_hor[5,6] := MPC_u_min[6];
        ELSIF MPC_u_hor[5,6] > MPC_u_max[6] THEN
            MPC_u_hor[5,6] := MPC_u_max[6];
        END_IF;
        IF (MPC_u_hor[5,6] - MPC_u_hor[4,6]) > MPC_du_max[6] THEN
            MPC_u_hor[5,6] := MPC_u_hor[4,6] + MPC_du_max[6];
        ELSIF (MPC_u_hor[5,6] - MPC_u_hor[4,6]) < (-MPC_du_max[6]) THEN
            MPC_u_hor[5,6] := MPC_u_hor[4,6] - MPC_du_max[6];
        END_IF;
        MPC_u_hor[6,1] := MPC_u_hor[6,1] - (MPC_StepAlpha * MPC_grad_u[6,1]);
        IF MPC_u_hor[6,1] < MPC_u_min[1] THEN
            MPC_u_hor[6,1] := MPC_u_min[1];
        ELSIF MPC_u_hor[6,1] > MPC_u_max[1] THEN
            MPC_u_hor[6,1] := MPC_u_max[1];
        END_IF;
        IF (MPC_u_hor[6,1] - MPC_u_hor[5,1]) > MPC_du_max[1] THEN
            MPC_u_hor[6,1] := MPC_u_hor[5,1] + MPC_du_max[1];
        ELSIF (MPC_u_hor[6,1] - MPC_u_hor[5,1]) < (-MPC_du_max[1]) THEN
            MPC_u_hor[6,1] := MPC_u_hor[5,1] - MPC_du_max[1];
        END_IF;
        MPC_u_hor[6,2] := MPC_u_hor[6,2] - (MPC_StepAlpha * MPC_grad_u[6,2]);
        IF MPC_u_hor[6,2] < MPC_u_min[2] THEN
            MPC_u_hor[6,2] := MPC_u_min[2];
        ELSIF MPC_u_hor[6,2] > MPC_u_max[2] THEN
            MPC_u_hor[6,2] := MPC_u_max[2];
        END_IF;
        IF (MPC_u_hor[6,2] - MPC_u_hor[5,2]) > MPC_du_max[2] THEN
            MPC_u_hor[6,2] := MPC_u_hor[5,2] + MPC_du_max[2];
        ELSIF (MPC_u_hor[6,2] - MPC_u_hor[5,2]) < (-MPC_du_max[2]) THEN
            MPC_u_hor[6,2] := MPC_u_hor[5,2] - MPC_du_max[2];
        END_IF;
        MPC_u_hor[6,3] := MPC_u_hor[6,3] - (MPC_StepAlpha * MPC_grad_u[6,3]);
        IF MPC_u_hor[6,3] < MPC_u_min[3] THEN
            MPC_u_hor[6,3] := MPC_u_min[3];
        ELSIF MPC_u_hor[6,3] > MPC_u_max[3] THEN
            MPC_u_hor[6,3] := MPC_u_max[3];
        END_IF;
        IF (MPC_u_hor[6,3] - MPC_u_hor[5,3]) > MPC_du_max[3] THEN
            MPC_u_hor[6,3] := MPC_u_hor[5,3] + MPC_du_max[3];
        ELSIF (MPC_u_hor[6,3] - MPC_u_hor[5,3]) < (-MPC_du_max[3]) THEN
            MPC_u_hor[6,3] := MPC_u_hor[5,3] - MPC_du_max[3];
        END_IF;
        MPC_u_hor[6,4] := MPC_u_hor[6,4] - (MPC_StepAlpha * MPC_grad_u[6,4]);
        IF MPC_u_hor[6,4] < MPC_u_min[4] THEN
            MPC_u_hor[6,4] := MPC_u_min[4];
        ELSIF MPC_u_hor[6,4] > MPC_u_max[4] THEN
            MPC_u_hor[6,4] := MPC_u_max[4];
        END_IF;
        IF (MPC_u_hor[6,4] - MPC_u_hor[5,4]) > MPC_du_max[4] THEN
            MPC_u_hor[6,4] := MPC_u_hor[5,4] + MPC_du_max[4];
        ELSIF (MPC_u_hor[6,4] - MPC_u_hor[5,4]) < (-MPC_du_max[4]) THEN
            MPC_u_hor[6,4] := MPC_u_hor[5,4] - MPC_du_max[4];
        END_IF;
        MPC_u_hor[6,5] := MPC_u_hor[6,5] - (MPC_StepAlpha * MPC_grad_u[6,5]);
        IF MPC_u_hor[6,5] < MPC_u_min[5] THEN
            MPC_u_hor[6,5] := MPC_u_min[5];
        ELSIF MPC_u_hor[6,5] > MPC_u_max[5] THEN
            MPC_u_hor[6,5] := MPC_u_max[5];
        END_IF;
        IF (MPC_u_hor[6,5] - MPC_u_hor[5,5]) > MPC_du_max[5] THEN
            MPC_u_hor[6,5] := MPC_u_hor[5,5] + MPC_du_max[5];
        ELSIF (MPC_u_hor[6,5] - MPC_u_hor[5,5]) < (-MPC_du_max[5]) THEN
            MPC_u_hor[6,5] := MPC_u_hor[5,5] - MPC_du_max[5];
        END_IF;
        MPC_u_hor[6,6] := MPC_u_hor[6,6] - (MPC_StepAlpha * MPC_grad_u[6,6]);
        IF MPC_u_hor[6,6] < MPC_u_min[6] THEN
            MPC_u_hor[6,6] := MPC_u_min[6];
        ELSIF MPC_u_hor[6,6] > MPC_u_max[6] THEN
            MPC_u_hor[6,6] := MPC_u_max[6];
        END_IF;
        IF (MPC_u_hor[6,6] - MPC_u_hor[5,6]) > MPC_du_max[6] THEN
            MPC_u_hor[6,6] := MPC_u_hor[5,6] + MPC_du_max[6];
        ELSIF (MPC_u_hor[6,6] - MPC_u_hor[5,6]) < (-MPC_du_max[6]) THEN
            MPC_u_hor[6,6] := MPC_u_hor[5,6] - MPC_du_max[6];
        END_IF;
        MPC_u_hor[7,1] := MPC_u_hor[7,1] - (MPC_StepAlpha * MPC_grad_u[7,1]);
        IF MPC_u_hor[7,1] < MPC_u_min[1] THEN
            MPC_u_hor[7,1] := MPC_u_min[1];
        ELSIF MPC_u_hor[7,1] > MPC_u_max[1] THEN
            MPC_u_hor[7,1] := MPC_u_max[1];
        END_IF;
        IF (MPC_u_hor[7,1] - MPC_u_hor[6,1]) > MPC_du_max[1] THEN
            MPC_u_hor[7,1] := MPC_u_hor[6,1] + MPC_du_max[1];
        ELSIF (MPC_u_hor[7,1] - MPC_u_hor[6,1]) < (-MPC_du_max[1]) THEN
            MPC_u_hor[7,1] := MPC_u_hor[6,1] - MPC_du_max[1];
        END_IF;
        MPC_u_hor[7,2] := MPC_u_hor[7,2] - (MPC_StepAlpha * MPC_grad_u[7,2]);
        IF MPC_u_hor[7,2] < MPC_u_min[2] THEN
            MPC_u_hor[7,2] := MPC_u_min[2];
        ELSIF MPC_u_hor[7,2] > MPC_u_max[2] THEN
            MPC_u_hor[7,2] := MPC_u_max[2];
        END_IF;
        IF (MPC_u_hor[7,2] - MPC_u_hor[6,2]) > MPC_du_max[2] THEN
            MPC_u_hor[7,2] := MPC_u_hor[6,2] + MPC_du_max[2];
        ELSIF (MPC_u_hor[7,2] - MPC_u_hor[6,2]) < (-MPC_du_max[2]) THEN
            MPC_u_hor[7,2] := MPC_u_hor[6,2] - MPC_du_max[2];
        END_IF;
        MPC_u_hor[7,3] := MPC_u_hor[7,3] - (MPC_StepAlpha * MPC_grad_u[7,3]);
        IF MPC_u_hor[7,3] < MPC_u_min[3] THEN
            MPC_u_hor[7,3] := MPC_u_min[3];
        ELSIF MPC_u_hor[7,3] > MPC_u_max[3] THEN
            MPC_u_hor[7,3] := MPC_u_max[3];
        END_IF;
        IF (MPC_u_hor[7,3] - MPC_u_hor[6,3]) > MPC_du_max[3] THEN
            MPC_u_hor[7,3] := MPC_u_hor[6,3] + MPC_du_max[3];
        ELSIF (MPC_u_hor[7,3] - MPC_u_hor[6,3]) < (-MPC_du_max[3]) THEN
            MPC_u_hor[7,3] := MPC_u_hor[6,3] - MPC_du_max[3];
        END_IF;
        MPC_u_hor[7,4] := MPC_u_hor[7,4] - (MPC_StepAlpha * MPC_grad_u[7,4]);
        IF MPC_u_hor[7,4] < MPC_u_min[4] THEN
            MPC_u_hor[7,4] := MPC_u_min[4];
        ELSIF MPC_u_hor[7,4] > MPC_u_max[4] THEN
            MPC_u_hor[7,4] := MPC_u_max[4];
        END_IF;
        IF (MPC_u_hor[7,4] - MPC_u_hor[6,4]) > MPC_du_max[4] THEN
            MPC_u_hor[7,4] := MPC_u_hor[6,4] + MPC_du_max[4];
        ELSIF (MPC_u_hor[7,4] - MPC_u_hor[6,4]) < (-MPC_du_max[4]) THEN
            MPC_u_hor[7,4] := MPC_u_hor[6,4] - MPC_du_max[4];
        END_IF;
        MPC_u_hor[7,5] := MPC_u_hor[7,5] - (MPC_StepAlpha * MPC_grad_u[7,5]);
        IF MPC_u_hor[7,5] < MPC_u_min[5] THEN
            MPC_u_hor[7,5] := MPC_u_min[5];
        ELSIF MPC_u_hor[7,5] > MPC_u_max[5] THEN
            MPC_u_hor[7,5] := MPC_u_max[5];
        END_IF;
        IF (MPC_u_hor[7,5] - MPC_u_hor[6,5]) > MPC_du_max[5] THEN
            MPC_u_hor[7,5] := MPC_u_hor[6,5] + MPC_du_max[5];
        ELSIF (MPC_u_hor[7,5] - MPC_u_hor[6,5]) < (-MPC_du_max[5]) THEN
            MPC_u_hor[7,5] := MPC_u_hor[6,5] - MPC_du_max[5];
        END_IF;
        MPC_u_hor[7,6] := MPC_u_hor[7,6] - (MPC_StepAlpha * MPC_grad_u[7,6]);
        IF MPC_u_hor[7,6] < MPC_u_min[6] THEN
            MPC_u_hor[7,6] := MPC_u_min[6];
        ELSIF MPC_u_hor[7,6] > MPC_u_max[6] THEN
            MPC_u_hor[7,6] := MPC_u_max[6];
        END_IF;
        IF (MPC_u_hor[7,6] - MPC_u_hor[6,6]) > MPC_du_max[6] THEN
            MPC_u_hor[7,6] := MPC_u_hor[6,6] + MPC_du_max[6];
        ELSIF (MPC_u_hor[7,6] - MPC_u_hor[6,6]) < (-MPC_du_max[6]) THEN
            MPC_u_hor[7,6] := MPC_u_hor[6,6] - MPC_du_max[6];
        END_IF;
        MPC_ActiveIter := m;
    END_FOR;

    (* Apply First Control Move u_hor[0, 1..6] with Bumpless Latch *)
    SS_u[1] := MPC_u_hor[0,1];
    MPC_u_prev[1] := SS_u[1];
    SS_u[2] := MPC_u_hor[0,2];
    MPC_u_prev[2] := SS_u[2];
    SS_u[3] := MPC_u_hor[0,3];
    MPC_u_prev[3] := SS_u[3];
    SS_u[4] := MPC_u_hor[0,4];
    MPC_u_prev[4] := SS_u[4];
    SS_u[5] := MPC_u_hor[0,5];
    MPC_u_prev[5] := SS_u[5];
    SS_u[6] := MPC_u_hor[0,6];
    MPC_u_prev[6] := SS_u[6];
ELSE
    (* MPC Disabled or Not in EXECUTE: Smooth Bumpless Zero Decay *)
    MPC_ActiveIter := 0;
    SS_u[1] := SS_u[1] * EXP(-dt_s / 1.5);
    MPC_u_prev[1] := SS_u[1];
    SS_u[2] := SS_u[2] * EXP(-dt_s / 1.5);
    MPC_u_prev[2] := SS_u[2];
    SS_u[3] := SS_u[3] * EXP(-dt_s / 1.5);
    MPC_u_prev[3] := SS_u[3];
    SS_u[4] := SS_u[4] * EXP(-dt_s / 1.5);
    MPC_u_prev[4] := SS_u[4];
    SS_u[5] := SS_u[5] * EXP(-dt_s / 1.5);
    MPC_u_prev[5] := SS_u[5];
    SS_u[6] := SS_u[6] * EXP(-dt_s / 1.5);
    MPC_u_prev[6] := SS_u[6];
    MPC_u_hor[0,1] := SS_u[1];
    MPC_u_hor[0,2] := SS_u[2];
    MPC_u_hor[0,3] := SS_u[3];
    MPC_u_hor[0,4] := SS_u[4];
    MPC_u_hor[0,5] := SS_u[5];
    MPC_u_hor[0,6] := SS_u[6];
    MPC_u_hor[1,1] := SS_u[1];
    MPC_u_hor[1,2] := SS_u[2];
    MPC_u_hor[1,3] := SS_u[3];
    MPC_u_hor[1,4] := SS_u[4];
    MPC_u_hor[1,5] := SS_u[5];
    MPC_u_hor[1,6] := SS_u[6];
    MPC_u_hor[2,1] := SS_u[1];
    MPC_u_hor[2,2] := SS_u[2];
    MPC_u_hor[2,3] := SS_u[3];
    MPC_u_hor[2,4] := SS_u[4];
    MPC_u_hor[2,5] := SS_u[5];
    MPC_u_hor[2,6] := SS_u[6];
    MPC_u_hor[3,1] := SS_u[1];
    MPC_u_hor[3,2] := SS_u[2];
    MPC_u_hor[3,3] := SS_u[3];
    MPC_u_hor[3,4] := SS_u[4];
    MPC_u_hor[3,5] := SS_u[5];
    MPC_u_hor[3,6] := SS_u[6];
    MPC_u_hor[4,1] := SS_u[1];
    MPC_u_hor[4,2] := SS_u[2];
    MPC_u_hor[4,3] := SS_u[3];
    MPC_u_hor[4,4] := SS_u[4];
    MPC_u_hor[4,5] := SS_u[5];
    MPC_u_hor[4,6] := SS_u[6];
    MPC_u_hor[5,1] := SS_u[1];
    MPC_u_hor[5,2] := SS_u[2];
    MPC_u_hor[5,3] := SS_u[3];
    MPC_u_hor[5,4] := SS_u[4];
    MPC_u_hor[5,5] := SS_u[5];
    MPC_u_hor[5,6] := SS_u[6];
    MPC_u_hor[6,1] := SS_u[1];
    MPC_u_hor[6,2] := SS_u[2];
    MPC_u_hor[6,3] := SS_u[3];
    MPC_u_hor[6,4] := SS_u[4];
    MPC_u_hor[6,5] := SS_u[5];
    MPC_u_hor[6,6] := SS_u[6];
    MPC_u_hor[7,1] := SS_u[1];
    MPC_u_hor[7,2] := SS_u[2];
    MPC_u_hor[7,3] := SS_u[3];
    MPC_u_hor[7,4] := SS_u[4];
    MPC_u_hor[7,5] := SS_u[5];
    MPC_u_hor[7,6] := SS_u[6];
END_IF;

(* --- 3.2 Dual-Lip Air Ring 128-Zone Segmented Thermal Profile Controller (2-Sigma Gauge Control) --- *)
(* Compute integer phase offset between reversing oscillating haul-off and stationary 128-sector air ring *)
Prof_PhaseOffset_idx := REAL_TO_INT((HaulOff_OscAngle_FB_deg / 360.0) * 128.0) MOD 128;
IF Prof_PhaseOffset_idx < 0 THEN
    Prof_PhaseOffset_idx := Prof_PhaseOffset_idx + 128;
END_IF;

(* De-rotate capacitive scanner measurements back to stationary 128 die-lip heater coordinates *)
FOR k := 1 TO 128 DO
    j := ((k - 1 + Prof_PhaseOffset_idx) MOD 128) + 1;
    IF GaugeScan_SectorThick_um[j] > 1.0 THEN
        Prof_AlignedThick_um[k] := (0.85 * Prof_AlignedThick_um[k]) + (0.15 * GaugeScan_SectorThick_um[j]);
    END_IF;
END_FOR;

(* Circular 5-Tap Spatial FIR Filter & Circumferential Mean / 2-Sigma Statistical Evaluation *)
Prof_MeanThickness_um := 0.0;
FOR k := 1 TO 128 DO
    (* Circular indices for k-2, k-1, k, k+1, k+2 *)
    i := ((k - 3 + 128) MOD 128) + 1;
    j := ((k - 2 + 128) MOD 128) + 1;
    m := (k MOD 128) + 1;
    (* Reuse PackML_StartupPhase only inside local safe bounds? NO - use explicit arithmetic index for k+2 *)
    Prof_SmoothedThick_um[k] :=
        (0.10 * Prof_AlignedThick_um[i]) +
        (0.20 * Prof_AlignedThick_um[j]) +
        (0.40 * Prof_AlignedThick_um[k]) +
        (0.20 * Prof_AlignedThick_um[m]) +
        (0.10 * Prof_AlignedThick_um[((k + 1) MOD 128) + 1]);
    Prof_MeanThickness_um := Prof_MeanThickness_um + Prof_SmoothedThick_um[k];
END_FOR;
Prof_MeanThickness_um := Prof_MeanThickness_um / 128.0;

Prof_Variance_um2 := 0.0;
FOR k := 1 TO 128 DO
    Prof_Error_um[k] := Prof_SmoothedThick_um[k] - Prof_MeanThickness_um;
    Prof_Variance_um2 := Prof_Variance_um2 + (Prof_Error_um[k] * Prof_Error_um[k]);
END_FOR;
Prof_Variance_um2 := Prof_Variance_um2 / 128.0;
Prof_StdDev_um := SQRT(MAX(0.0, Prof_Variance_um2));
Obs_TwoSigmaGauge_um := 2.0 * Prof_StdDev_um;
IF Prof_MeanThickness_um > 1.0 THEN
    Obs_TwoSigmaGauge_pct := 100.0 * (Obs_TwoSigmaGauge_um / Prof_MeanThickness_um);
ELSE
    Obs_TwoSigmaGauge_pct := 0.0;
END_IF;

(* Closed-Loop 128-Zone Thermal Air-Lip / Die-Lip Actuation (Thick Spot -> Raise Local Temp -> Lower Viscosity -> Thin Film) *)
IF (PackML_State = 6) AND Cmd_GaugeProfile_Enable AND (NOT SIS_SafeStop_Active) THEN
    Prof_MeanRawCmd_pct := 0.0;
    FOR k := 1 TO 128 DO
        (* Positive Prof_Error_um means sector is thicker than mean -> increase heater duty [%] *)
        IF ABS(Prof_Error_um[k]) > 0.25 THEN
            Prof_Integ_pct[k] := Prof_Integ_pct[k] + (0.45 * Prof_Error_um[k] * dt_s);
        END_IF;
        IF Prof_Integ_pct[k] < 10.0 THEN
            Prof_Integ_pct[k] := 10.0;
        ELSIF Prof_Integ_pct[k] > 90.0 THEN
            Prof_Integ_pct[k] := 90.0;
        END_IF;
        Prof_RawCmd_pct[k] := Prof_Integ_pct[k] + (4.20 * Prof_Error_um[k]);
        Prof_MeanRawCmd_pct := Prof_MeanRawCmd_pct + Prof_RawCmd_pct[k];
    END_FOR;
    Prof_MeanRawCmd_pct := Prof_MeanRawCmd_pct / 128.0;

    (* Zero-Mean Decoupling Projection: Re-center mean heater duty at 50.0 [%] to preserve bulk melt temperature *)
    FOR k := 1 TO 128 DO
        AirRing_SegHeater_Cmd[k] := 50.0 + (Prof_RawCmd_pct[k] - Prof_MeanRawCmd_pct);
        IF AirRing_SegHeater_Cmd[k] < 0.0 THEN
            AirRing_SegHeater_Cmd[k] := 0.0;
        ELSIF AirRing_SegHeater_Cmd[k] > 100.0 THEN
            AirRing_SegHeater_Cmd[k] := 100.0;
        END_IF;
    END_FOR;
ELSE
    FOR k := 1 TO 128 DO
        IF SIS_SafeStop_Active THEN
            AirRing_SegHeater_Cmd[k] := 0.0;
            Prof_Integ_pct[k] := 50.0;
        ELSE
            AirRing_SegHeater_Cmd[k] := 50.0;
        END_IF;
    END_FOR;
END_IF;

(* =================================================================================================== *)
(* PHASE 4: 17-STATE PACKML FSM, 54-ZONE THERMAL PID, 9-EXTRUDER RATIO & IBC/HAUL-OFF ACTUATION        *)
(* =================================================================================================== *)

(* --- 4.1 Mode Arbitration & Rising-Edge Command Conditioning --- *)
IF PackML_Mode_Req >= 1 AND PackML_Mode_Req <= 3 THEN
    IF (PackML_State = 2) OR (PackML_State = 4) OR (PackML_State = 9) THEN
        PackML_Mode := PackML_Mode_Req;
    END_IF;
END_IF;

(* Track State Dwell Time [s] *)
IF PackML_State <> PackML_StatePrev THEN
    PackML_StateTime_s := 0.0;
    PackML_SubStepTmr_s := 0.0;
    PackML_StatePrev := PackML_State;
ELSE
    PackML_StateTime_s := PackML_StateTime_s + dt_s;
END_IF;

(* --- 4.2 54-Zone Barrel, Screen Changer, Feedblock & Spiral Die PID Thermal Controllers --- *)
AllZones_SoakReady := TRUE;
(* Zone 01: Extruder 1 Sub-Zone 1 [deg C] *)
Zone_Err_C[1] := Zone_Temp_SP_01 - Zone_Temp_FB_01;
IF (Zone_Temp_FB_01 >= (Zone_Temp_SP_01 - 2.5)) AND (Zone_Temp_FB_01 <= (Zone_Temp_SP_01 + 2.5)) THEN
    Zone_InBand[1] := TRUE;
ELSE
    Zone_InBand[1] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[1] := (0.80 * Zone_DerivFilt_Cps[1]) + (0.20 * ((Zone_Err_C[1] - Zone_ErrPrev_C[1]) / dt_s));
Zone_ErrPrev_C[1] := Zone_Err_C[1];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_01 := 0.0;
    Zone_Integ_pct[1] := 0.0;
ELSE
    IF ABS(Zone_Err_C[1]) < 25.0 THEN
        Zone_Integ_pct[1] := Zone_Integ_pct[1] + (0.025 * Zone_Err_C[1] * dt_s);
    END_IF;
    IF Zone_Integ_pct[1] < 0.0 THEN
        Zone_Integ_pct[1] := 0.0;
    ELSIF Zone_Integ_pct[1] > 65.0 THEN
        Zone_Integ_pct[1] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_01 := (2.20 * Zone_Err_C[1]) + Zone_Integ_pct[1] + (3.80 * Zone_DerivFilt_Cps[1]);
    IF Zone_HeaterPWM_Cmd_01 < 0.0 THEN
        Zone_HeaterPWM_Cmd_01 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_01 > 100.0 THEN
        Zone_HeaterPWM_Cmd_01 := 100.0;
    END_IF;
END_IF;

(* Zone 02: Extruder 1 Sub-Zone 2 [deg C] *)
Zone_Err_C[2] := Zone_Temp_SP_02 - Zone_Temp_FB_02;
IF (Zone_Temp_FB_02 >= (Zone_Temp_SP_02 - 2.5)) AND (Zone_Temp_FB_02 <= (Zone_Temp_SP_02 + 2.5)) THEN
    Zone_InBand[2] := TRUE;
ELSE
    Zone_InBand[2] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[2] := (0.80 * Zone_DerivFilt_Cps[2]) + (0.20 * ((Zone_Err_C[2] - Zone_ErrPrev_C[2]) / dt_s));
Zone_ErrPrev_C[2] := Zone_Err_C[2];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_02 := 0.0;
    Zone_Integ_pct[2] := 0.0;
ELSE
    IF ABS(Zone_Err_C[2]) < 25.0 THEN
        Zone_Integ_pct[2] := Zone_Integ_pct[2] + (0.025 * Zone_Err_C[2] * dt_s);
    END_IF;
    IF Zone_Integ_pct[2] < 0.0 THEN
        Zone_Integ_pct[2] := 0.0;
    ELSIF Zone_Integ_pct[2] > 65.0 THEN
        Zone_Integ_pct[2] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_02 := (2.20 * Zone_Err_C[2]) + Zone_Integ_pct[2] + (3.80 * Zone_DerivFilt_Cps[2]);
    IF Zone_HeaterPWM_Cmd_02 < 0.0 THEN
        Zone_HeaterPWM_Cmd_02 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_02 > 100.0 THEN
        Zone_HeaterPWM_Cmd_02 := 100.0;
    END_IF;
END_IF;

(* Zone 03: Extruder 1 Sub-Zone 3 [deg C] *)
Zone_Err_C[3] := Zone_Temp_SP_03 - Zone_Temp_FB_03;
IF (Zone_Temp_FB_03 >= (Zone_Temp_SP_03 - 2.5)) AND (Zone_Temp_FB_03 <= (Zone_Temp_SP_03 + 2.5)) THEN
    Zone_InBand[3] := TRUE;
ELSE
    Zone_InBand[3] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[3] := (0.80 * Zone_DerivFilt_Cps[3]) + (0.20 * ((Zone_Err_C[3] - Zone_ErrPrev_C[3]) / dt_s));
Zone_ErrPrev_C[3] := Zone_Err_C[3];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_03 := 0.0;
    Zone_Integ_pct[3] := 0.0;
ELSE
    IF ABS(Zone_Err_C[3]) < 25.0 THEN
        Zone_Integ_pct[3] := Zone_Integ_pct[3] + (0.025 * Zone_Err_C[3] * dt_s);
    END_IF;
    IF Zone_Integ_pct[3] < 0.0 THEN
        Zone_Integ_pct[3] := 0.0;
    ELSIF Zone_Integ_pct[3] > 65.0 THEN
        Zone_Integ_pct[3] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_03 := (2.20 * Zone_Err_C[3]) + Zone_Integ_pct[3] + (3.80 * Zone_DerivFilt_Cps[3]);
    IF Zone_HeaterPWM_Cmd_03 < 0.0 THEN
        Zone_HeaterPWM_Cmd_03 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_03 > 100.0 THEN
        Zone_HeaterPWM_Cmd_03 := 100.0;
    END_IF;
END_IF;

(* Zone 04: Extruder 1 Sub-Zone 4 [deg C] *)
Zone_Err_C[4] := Zone_Temp_SP_04 - Zone_Temp_FB_04;
IF (Zone_Temp_FB_04 >= (Zone_Temp_SP_04 - 2.5)) AND (Zone_Temp_FB_04 <= (Zone_Temp_SP_04 + 2.5)) THEN
    Zone_InBand[4] := TRUE;
ELSE
    Zone_InBand[4] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[4] := (0.80 * Zone_DerivFilt_Cps[4]) + (0.20 * ((Zone_Err_C[4] - Zone_ErrPrev_C[4]) / dt_s));
Zone_ErrPrev_C[4] := Zone_Err_C[4];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_04 := 0.0;
    Zone_Integ_pct[4] := 0.0;
ELSE
    IF ABS(Zone_Err_C[4]) < 25.0 THEN
        Zone_Integ_pct[4] := Zone_Integ_pct[4] + (0.025 * Zone_Err_C[4] * dt_s);
    END_IF;
    IF Zone_Integ_pct[4] < 0.0 THEN
        Zone_Integ_pct[4] := 0.0;
    ELSIF Zone_Integ_pct[4] > 65.0 THEN
        Zone_Integ_pct[4] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_04 := (2.20 * Zone_Err_C[4]) + Zone_Integ_pct[4] + (3.80 * Zone_DerivFilt_Cps[4]);
    IF Zone_HeaterPWM_Cmd_04 < 0.0 THEN
        Zone_HeaterPWM_Cmd_04 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_04 > 100.0 THEN
        Zone_HeaterPWM_Cmd_04 := 100.0;
    END_IF;
END_IF;

(* Zone 05: Extruder 1 Sub-Zone 5 [deg C] *)
Zone_Err_C[5] := Zone_Temp_SP_05 - Zone_Temp_FB_05;
IF (Zone_Temp_FB_05 >= (Zone_Temp_SP_05 - 2.5)) AND (Zone_Temp_FB_05 <= (Zone_Temp_SP_05 + 2.5)) THEN
    Zone_InBand[5] := TRUE;
ELSE
    Zone_InBand[5] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[5] := (0.80 * Zone_DerivFilt_Cps[5]) + (0.20 * ((Zone_Err_C[5] - Zone_ErrPrev_C[5]) / dt_s));
Zone_ErrPrev_C[5] := Zone_Err_C[5];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_05 := 0.0;
    Zone_Integ_pct[5] := 0.0;
ELSE
    IF ABS(Zone_Err_C[5]) < 25.0 THEN
        Zone_Integ_pct[5] := Zone_Integ_pct[5] + (0.025 * Zone_Err_C[5] * dt_s);
    END_IF;
    IF Zone_Integ_pct[5] < 0.0 THEN
        Zone_Integ_pct[5] := 0.0;
    ELSIF Zone_Integ_pct[5] > 65.0 THEN
        Zone_Integ_pct[5] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_05 := (2.20 * Zone_Err_C[5]) + Zone_Integ_pct[5] + (3.80 * Zone_DerivFilt_Cps[5]);
    IF Zone_HeaterPWM_Cmd_05 < 0.0 THEN
        Zone_HeaterPWM_Cmd_05 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_05 > 100.0 THEN
        Zone_HeaterPWM_Cmd_05 := 100.0;
    END_IF;
END_IF;

(* Zone 06: Extruder 1 Sub-Zone 6 [deg C] *)
Zone_Err_C[6] := Zone_Temp_SP_06 - Zone_Temp_FB_06;
IF (Zone_Temp_FB_06 >= (Zone_Temp_SP_06 - 2.5)) AND (Zone_Temp_FB_06 <= (Zone_Temp_SP_06 + 2.5)) THEN
    Zone_InBand[6] := TRUE;
ELSE
    Zone_InBand[6] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[6] := (0.80 * Zone_DerivFilt_Cps[6]) + (0.20 * ((Zone_Err_C[6] - Zone_ErrPrev_C[6]) / dt_s));
Zone_ErrPrev_C[6] := Zone_Err_C[6];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_06 := 0.0;
    Zone_Integ_pct[6] := 0.0;
ELSE
    IF ABS(Zone_Err_C[6]) < 25.0 THEN
        Zone_Integ_pct[6] := Zone_Integ_pct[6] + (0.025 * Zone_Err_C[6] * dt_s);
    END_IF;
    IF Zone_Integ_pct[6] < 0.0 THEN
        Zone_Integ_pct[6] := 0.0;
    ELSIF Zone_Integ_pct[6] > 65.0 THEN
        Zone_Integ_pct[6] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_06 := (2.20 * (Zone_Err_C[6] + SS_u[5])) + Zone_Integ_pct[6] + (3.80 * Zone_DerivFilt_Cps[6]);
    IF Zone_HeaterPWM_Cmd_06 < 0.0 THEN
        Zone_HeaterPWM_Cmd_06 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_06 > 100.0 THEN
        Zone_HeaterPWM_Cmd_06 := 100.0;
    END_IF;
END_IF;

(* Zone 07: Extruder 2 Sub-Zone 1 [deg C] *)
Zone_Err_C[7] := Zone_Temp_SP_07 - Zone_Temp_FB_07;
IF (Zone_Temp_FB_07 >= (Zone_Temp_SP_07 - 2.5)) AND (Zone_Temp_FB_07 <= (Zone_Temp_SP_07 + 2.5)) THEN
    Zone_InBand[7] := TRUE;
ELSE
    Zone_InBand[7] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[7] := (0.80 * Zone_DerivFilt_Cps[7]) + (0.20 * ((Zone_Err_C[7] - Zone_ErrPrev_C[7]) / dt_s));
Zone_ErrPrev_C[7] := Zone_Err_C[7];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_07 := 0.0;
    Zone_Integ_pct[7] := 0.0;
ELSE
    IF ABS(Zone_Err_C[7]) < 25.0 THEN
        Zone_Integ_pct[7] := Zone_Integ_pct[7] + (0.025 * Zone_Err_C[7] * dt_s);
    END_IF;
    IF Zone_Integ_pct[7] < 0.0 THEN
        Zone_Integ_pct[7] := 0.0;
    ELSIF Zone_Integ_pct[7] > 65.0 THEN
        Zone_Integ_pct[7] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_07 := (2.20 * Zone_Err_C[7]) + Zone_Integ_pct[7] + (3.80 * Zone_DerivFilt_Cps[7]);
    IF Zone_HeaterPWM_Cmd_07 < 0.0 THEN
        Zone_HeaterPWM_Cmd_07 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_07 > 100.0 THEN
        Zone_HeaterPWM_Cmd_07 := 100.0;
    END_IF;
END_IF;

(* Zone 08: Extruder 2 Sub-Zone 2 [deg C] *)
Zone_Err_C[8] := Zone_Temp_SP_08 - Zone_Temp_FB_08;
IF (Zone_Temp_FB_08 >= (Zone_Temp_SP_08 - 2.5)) AND (Zone_Temp_FB_08 <= (Zone_Temp_SP_08 + 2.5)) THEN
    Zone_InBand[8] := TRUE;
ELSE
    Zone_InBand[8] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[8] := (0.80 * Zone_DerivFilt_Cps[8]) + (0.20 * ((Zone_Err_C[8] - Zone_ErrPrev_C[8]) / dt_s));
Zone_ErrPrev_C[8] := Zone_Err_C[8];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_08 := 0.0;
    Zone_Integ_pct[8] := 0.0;
ELSE
    IF ABS(Zone_Err_C[8]) < 25.0 THEN
        Zone_Integ_pct[8] := Zone_Integ_pct[8] + (0.025 * Zone_Err_C[8] * dt_s);
    END_IF;
    IF Zone_Integ_pct[8] < 0.0 THEN
        Zone_Integ_pct[8] := 0.0;
    ELSIF Zone_Integ_pct[8] > 65.0 THEN
        Zone_Integ_pct[8] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_08 := (2.20 * Zone_Err_C[8]) + Zone_Integ_pct[8] + (3.80 * Zone_DerivFilt_Cps[8]);
    IF Zone_HeaterPWM_Cmd_08 < 0.0 THEN
        Zone_HeaterPWM_Cmd_08 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_08 > 100.0 THEN
        Zone_HeaterPWM_Cmd_08 := 100.0;
    END_IF;
END_IF;

(* Zone 09: Extruder 2 Sub-Zone 3 [deg C] *)
Zone_Err_C[9] := Zone_Temp_SP_09 - Zone_Temp_FB_09;
IF (Zone_Temp_FB_09 >= (Zone_Temp_SP_09 - 2.5)) AND (Zone_Temp_FB_09 <= (Zone_Temp_SP_09 + 2.5)) THEN
    Zone_InBand[9] := TRUE;
ELSE
    Zone_InBand[9] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[9] := (0.80 * Zone_DerivFilt_Cps[9]) + (0.20 * ((Zone_Err_C[9] - Zone_ErrPrev_C[9]) / dt_s));
Zone_ErrPrev_C[9] := Zone_Err_C[9];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_09 := 0.0;
    Zone_Integ_pct[9] := 0.0;
ELSE
    IF ABS(Zone_Err_C[9]) < 25.0 THEN
        Zone_Integ_pct[9] := Zone_Integ_pct[9] + (0.025 * Zone_Err_C[9] * dt_s);
    END_IF;
    IF Zone_Integ_pct[9] < 0.0 THEN
        Zone_Integ_pct[9] := 0.0;
    ELSIF Zone_Integ_pct[9] > 65.0 THEN
        Zone_Integ_pct[9] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_09 := (2.20 * Zone_Err_C[9]) + Zone_Integ_pct[9] + (3.80 * Zone_DerivFilt_Cps[9]);
    IF Zone_HeaterPWM_Cmd_09 < 0.0 THEN
        Zone_HeaterPWM_Cmd_09 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_09 > 100.0 THEN
        Zone_HeaterPWM_Cmd_09 := 100.0;
    END_IF;
END_IF;

(* Zone 10: Extruder 2 Sub-Zone 4 [deg C] *)
Zone_Err_C[10] := Zone_Temp_SP_10 - Zone_Temp_FB_10;
IF (Zone_Temp_FB_10 >= (Zone_Temp_SP_10 - 2.5)) AND (Zone_Temp_FB_10 <= (Zone_Temp_SP_10 + 2.5)) THEN
    Zone_InBand[10] := TRUE;
ELSE
    Zone_InBand[10] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[10] := (0.80 * Zone_DerivFilt_Cps[10]) + (0.20 * ((Zone_Err_C[10] - Zone_ErrPrev_C[10]) / dt_s));
Zone_ErrPrev_C[10] := Zone_Err_C[10];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_10 := 0.0;
    Zone_Integ_pct[10] := 0.0;
ELSE
    IF ABS(Zone_Err_C[10]) < 25.0 THEN
        Zone_Integ_pct[10] := Zone_Integ_pct[10] + (0.025 * Zone_Err_C[10] * dt_s);
    END_IF;
    IF Zone_Integ_pct[10] < 0.0 THEN
        Zone_Integ_pct[10] := 0.0;
    ELSIF Zone_Integ_pct[10] > 65.0 THEN
        Zone_Integ_pct[10] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_10 := (2.20 * Zone_Err_C[10]) + Zone_Integ_pct[10] + (3.80 * Zone_DerivFilt_Cps[10]);
    IF Zone_HeaterPWM_Cmd_10 < 0.0 THEN
        Zone_HeaterPWM_Cmd_10 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_10 > 100.0 THEN
        Zone_HeaterPWM_Cmd_10 := 100.0;
    END_IF;
END_IF;

(* Zone 11: Extruder 2 Sub-Zone 5 [deg C] *)
Zone_Err_C[11] := Zone_Temp_SP_11 - Zone_Temp_FB_11;
IF (Zone_Temp_FB_11 >= (Zone_Temp_SP_11 - 2.5)) AND (Zone_Temp_FB_11 <= (Zone_Temp_SP_11 + 2.5)) THEN
    Zone_InBand[11] := TRUE;
ELSE
    Zone_InBand[11] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[11] := (0.80 * Zone_DerivFilt_Cps[11]) + (0.20 * ((Zone_Err_C[11] - Zone_ErrPrev_C[11]) / dt_s));
Zone_ErrPrev_C[11] := Zone_Err_C[11];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_11 := 0.0;
    Zone_Integ_pct[11] := 0.0;
ELSE
    IF ABS(Zone_Err_C[11]) < 25.0 THEN
        Zone_Integ_pct[11] := Zone_Integ_pct[11] + (0.025 * Zone_Err_C[11] * dt_s);
    END_IF;
    IF Zone_Integ_pct[11] < 0.0 THEN
        Zone_Integ_pct[11] := 0.0;
    ELSIF Zone_Integ_pct[11] > 65.0 THEN
        Zone_Integ_pct[11] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_11 := (2.20 * Zone_Err_C[11]) + Zone_Integ_pct[11] + (3.80 * Zone_DerivFilt_Cps[11]);
    IF Zone_HeaterPWM_Cmd_11 < 0.0 THEN
        Zone_HeaterPWM_Cmd_11 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_11 > 100.0 THEN
        Zone_HeaterPWM_Cmd_11 := 100.0;
    END_IF;
END_IF;

(* Zone 12: Extruder 2 Sub-Zone 6 [deg C] *)
Zone_Err_C[12] := Zone_Temp_SP_12 - Zone_Temp_FB_12;
IF (Zone_Temp_FB_12 >= (Zone_Temp_SP_12 - 2.5)) AND (Zone_Temp_FB_12 <= (Zone_Temp_SP_12 + 2.5)) THEN
    Zone_InBand[12] := TRUE;
ELSE
    Zone_InBand[12] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[12] := (0.80 * Zone_DerivFilt_Cps[12]) + (0.20 * ((Zone_Err_C[12] - Zone_ErrPrev_C[12]) / dt_s));
Zone_ErrPrev_C[12] := Zone_Err_C[12];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_12 := 0.0;
    Zone_Integ_pct[12] := 0.0;
ELSE
    IF ABS(Zone_Err_C[12]) < 25.0 THEN
        Zone_Integ_pct[12] := Zone_Integ_pct[12] + (0.025 * Zone_Err_C[12] * dt_s);
    END_IF;
    IF Zone_Integ_pct[12] < 0.0 THEN
        Zone_Integ_pct[12] := 0.0;
    ELSIF Zone_Integ_pct[12] > 65.0 THEN
        Zone_Integ_pct[12] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_12 := (2.20 * (Zone_Err_C[12] + SS_u[5])) + Zone_Integ_pct[12] + (3.80 * Zone_DerivFilt_Cps[12]);
    IF Zone_HeaterPWM_Cmd_12 < 0.0 THEN
        Zone_HeaterPWM_Cmd_12 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_12 > 100.0 THEN
        Zone_HeaterPWM_Cmd_12 := 100.0;
    END_IF;
END_IF;

(* Zone 13: Extruder 3 Sub-Zone 1 [deg C] *)
Zone_Err_C[13] := Zone_Temp_SP_13 - Zone_Temp_FB_13;
IF (Zone_Temp_FB_13 >= (Zone_Temp_SP_13 - 2.5)) AND (Zone_Temp_FB_13 <= (Zone_Temp_SP_13 + 2.5)) THEN
    Zone_InBand[13] := TRUE;
ELSE
    Zone_InBand[13] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[13] := (0.80 * Zone_DerivFilt_Cps[13]) + (0.20 * ((Zone_Err_C[13] - Zone_ErrPrev_C[13]) / dt_s));
Zone_ErrPrev_C[13] := Zone_Err_C[13];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_13 := 0.0;
    Zone_Integ_pct[13] := 0.0;
ELSE
    IF ABS(Zone_Err_C[13]) < 25.0 THEN
        Zone_Integ_pct[13] := Zone_Integ_pct[13] + (0.025 * Zone_Err_C[13] * dt_s);
    END_IF;
    IF Zone_Integ_pct[13] < 0.0 THEN
        Zone_Integ_pct[13] := 0.0;
    ELSIF Zone_Integ_pct[13] > 65.0 THEN
        Zone_Integ_pct[13] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_13 := (2.20 * Zone_Err_C[13]) + Zone_Integ_pct[13] + (3.80 * Zone_DerivFilt_Cps[13]);
    IF Zone_HeaterPWM_Cmd_13 < 0.0 THEN
        Zone_HeaterPWM_Cmd_13 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_13 > 100.0 THEN
        Zone_HeaterPWM_Cmd_13 := 100.0;
    END_IF;
END_IF;

(* Zone 14: Extruder 3 Sub-Zone 2 [deg C] *)
Zone_Err_C[14] := Zone_Temp_SP_14 - Zone_Temp_FB_14;
IF (Zone_Temp_FB_14 >= (Zone_Temp_SP_14 - 2.5)) AND (Zone_Temp_FB_14 <= (Zone_Temp_SP_14 + 2.5)) THEN
    Zone_InBand[14] := TRUE;
ELSE
    Zone_InBand[14] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[14] := (0.80 * Zone_DerivFilt_Cps[14]) + (0.20 * ((Zone_Err_C[14] - Zone_ErrPrev_C[14]) / dt_s));
Zone_ErrPrev_C[14] := Zone_Err_C[14];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_14 := 0.0;
    Zone_Integ_pct[14] := 0.0;
ELSE
    IF ABS(Zone_Err_C[14]) < 25.0 THEN
        Zone_Integ_pct[14] := Zone_Integ_pct[14] + (0.025 * Zone_Err_C[14] * dt_s);
    END_IF;
    IF Zone_Integ_pct[14] < 0.0 THEN
        Zone_Integ_pct[14] := 0.0;
    ELSIF Zone_Integ_pct[14] > 65.0 THEN
        Zone_Integ_pct[14] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_14 := (2.20 * Zone_Err_C[14]) + Zone_Integ_pct[14] + (3.80 * Zone_DerivFilt_Cps[14]);
    IF Zone_HeaterPWM_Cmd_14 < 0.0 THEN
        Zone_HeaterPWM_Cmd_14 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_14 > 100.0 THEN
        Zone_HeaterPWM_Cmd_14 := 100.0;
    END_IF;
END_IF;

(* Zone 15: Extruder 3 Sub-Zone 3 [deg C] *)
Zone_Err_C[15] := Zone_Temp_SP_15 - Zone_Temp_FB_15;
IF (Zone_Temp_FB_15 >= (Zone_Temp_SP_15 - 2.5)) AND (Zone_Temp_FB_15 <= (Zone_Temp_SP_15 + 2.5)) THEN
    Zone_InBand[15] := TRUE;
ELSE
    Zone_InBand[15] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[15] := (0.80 * Zone_DerivFilt_Cps[15]) + (0.20 * ((Zone_Err_C[15] - Zone_ErrPrev_C[15]) / dt_s));
Zone_ErrPrev_C[15] := Zone_Err_C[15];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_15 := 0.0;
    Zone_Integ_pct[15] := 0.0;
ELSE
    IF ABS(Zone_Err_C[15]) < 25.0 THEN
        Zone_Integ_pct[15] := Zone_Integ_pct[15] + (0.025 * Zone_Err_C[15] * dt_s);
    END_IF;
    IF Zone_Integ_pct[15] < 0.0 THEN
        Zone_Integ_pct[15] := 0.0;
    ELSIF Zone_Integ_pct[15] > 65.0 THEN
        Zone_Integ_pct[15] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_15 := (2.20 * Zone_Err_C[15]) + Zone_Integ_pct[15] + (3.80 * Zone_DerivFilt_Cps[15]);
    IF Zone_HeaterPWM_Cmd_15 < 0.0 THEN
        Zone_HeaterPWM_Cmd_15 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_15 > 100.0 THEN
        Zone_HeaterPWM_Cmd_15 := 100.0;
    END_IF;
END_IF;

(* Zone 16: Extruder 3 Sub-Zone 4 [deg C] *)
Zone_Err_C[16] := Zone_Temp_SP_16 - Zone_Temp_FB_16;
IF (Zone_Temp_FB_16 >= (Zone_Temp_SP_16 - 2.5)) AND (Zone_Temp_FB_16 <= (Zone_Temp_SP_16 + 2.5)) THEN
    Zone_InBand[16] := TRUE;
ELSE
    Zone_InBand[16] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[16] := (0.80 * Zone_DerivFilt_Cps[16]) + (0.20 * ((Zone_Err_C[16] - Zone_ErrPrev_C[16]) / dt_s));
Zone_ErrPrev_C[16] := Zone_Err_C[16];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_16 := 0.0;
    Zone_Integ_pct[16] := 0.0;
ELSE
    IF ABS(Zone_Err_C[16]) < 25.0 THEN
        Zone_Integ_pct[16] := Zone_Integ_pct[16] + (0.025 * Zone_Err_C[16] * dt_s);
    END_IF;
    IF Zone_Integ_pct[16] < 0.0 THEN
        Zone_Integ_pct[16] := 0.0;
    ELSIF Zone_Integ_pct[16] > 65.0 THEN
        Zone_Integ_pct[16] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_16 := (2.20 * Zone_Err_C[16]) + Zone_Integ_pct[16] + (3.80 * Zone_DerivFilt_Cps[16]);
    IF Zone_HeaterPWM_Cmd_16 < 0.0 THEN
        Zone_HeaterPWM_Cmd_16 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_16 > 100.0 THEN
        Zone_HeaterPWM_Cmd_16 := 100.0;
    END_IF;
END_IF;

(* Zone 17: Extruder 3 Sub-Zone 5 [deg C] *)
Zone_Err_C[17] := Zone_Temp_SP_17 - Zone_Temp_FB_17;
IF (Zone_Temp_FB_17 >= (Zone_Temp_SP_17 - 2.5)) AND (Zone_Temp_FB_17 <= (Zone_Temp_SP_17 + 2.5)) THEN
    Zone_InBand[17] := TRUE;
ELSE
    Zone_InBand[17] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[17] := (0.80 * Zone_DerivFilt_Cps[17]) + (0.20 * ((Zone_Err_C[17] - Zone_ErrPrev_C[17]) / dt_s));
Zone_ErrPrev_C[17] := Zone_Err_C[17];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_17 := 0.0;
    Zone_Integ_pct[17] := 0.0;
ELSE
    IF ABS(Zone_Err_C[17]) < 25.0 THEN
        Zone_Integ_pct[17] := Zone_Integ_pct[17] + (0.025 * Zone_Err_C[17] * dt_s);
    END_IF;
    IF Zone_Integ_pct[17] < 0.0 THEN
        Zone_Integ_pct[17] := 0.0;
    ELSIF Zone_Integ_pct[17] > 65.0 THEN
        Zone_Integ_pct[17] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_17 := (2.20 * Zone_Err_C[17]) + Zone_Integ_pct[17] + (3.80 * Zone_DerivFilt_Cps[17]);
    IF Zone_HeaterPWM_Cmd_17 < 0.0 THEN
        Zone_HeaterPWM_Cmd_17 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_17 > 100.0 THEN
        Zone_HeaterPWM_Cmd_17 := 100.0;
    END_IF;
END_IF;

(* Zone 18: Extruder 3 Sub-Zone 6 [deg C] *)
Zone_Err_C[18] := Zone_Temp_SP_18 - Zone_Temp_FB_18;
IF (Zone_Temp_FB_18 >= (Zone_Temp_SP_18 - 2.5)) AND (Zone_Temp_FB_18 <= (Zone_Temp_SP_18 + 2.5)) THEN
    Zone_InBand[18] := TRUE;
ELSE
    Zone_InBand[18] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[18] := (0.80 * Zone_DerivFilt_Cps[18]) + (0.20 * ((Zone_Err_C[18] - Zone_ErrPrev_C[18]) / dt_s));
Zone_ErrPrev_C[18] := Zone_Err_C[18];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_18 := 0.0;
    Zone_Integ_pct[18] := 0.0;
ELSE
    IF ABS(Zone_Err_C[18]) < 25.0 THEN
        Zone_Integ_pct[18] := Zone_Integ_pct[18] + (0.025 * Zone_Err_C[18] * dt_s);
    END_IF;
    IF Zone_Integ_pct[18] < 0.0 THEN
        Zone_Integ_pct[18] := 0.0;
    ELSIF Zone_Integ_pct[18] > 65.0 THEN
        Zone_Integ_pct[18] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_18 := (2.20 * (Zone_Err_C[18] + SS_u[5])) + Zone_Integ_pct[18] + (3.80 * Zone_DerivFilt_Cps[18]);
    IF Zone_HeaterPWM_Cmd_18 < 0.0 THEN
        Zone_HeaterPWM_Cmd_18 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_18 > 100.0 THEN
        Zone_HeaterPWM_Cmd_18 := 100.0;
    END_IF;
END_IF;

(* Zone 19: Extruder 4 Sub-Zone 1 [deg C] *)
Zone_Err_C[19] := Zone_Temp_SP_19 - Zone_Temp_FB_19;
IF (Zone_Temp_FB_19 >= (Zone_Temp_SP_19 - 2.5)) AND (Zone_Temp_FB_19 <= (Zone_Temp_SP_19 + 2.5)) THEN
    Zone_InBand[19] := TRUE;
ELSE
    Zone_InBand[19] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[19] := (0.80 * Zone_DerivFilt_Cps[19]) + (0.20 * ((Zone_Err_C[19] - Zone_ErrPrev_C[19]) / dt_s));
Zone_ErrPrev_C[19] := Zone_Err_C[19];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_19 := 0.0;
    Zone_Integ_pct[19] := 0.0;
ELSE
    IF ABS(Zone_Err_C[19]) < 25.0 THEN
        Zone_Integ_pct[19] := Zone_Integ_pct[19] + (0.025 * Zone_Err_C[19] * dt_s);
    END_IF;
    IF Zone_Integ_pct[19] < 0.0 THEN
        Zone_Integ_pct[19] := 0.0;
    ELSIF Zone_Integ_pct[19] > 65.0 THEN
        Zone_Integ_pct[19] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_19 := (2.20 * Zone_Err_C[19]) + Zone_Integ_pct[19] + (3.80 * Zone_DerivFilt_Cps[19]);
    IF Zone_HeaterPWM_Cmd_19 < 0.0 THEN
        Zone_HeaterPWM_Cmd_19 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_19 > 100.0 THEN
        Zone_HeaterPWM_Cmd_19 := 100.0;
    END_IF;
END_IF;

(* Zone 20: Extruder 4 Sub-Zone 2 [deg C] *)
Zone_Err_C[20] := Zone_Temp_SP_20 - Zone_Temp_FB_20;
IF (Zone_Temp_FB_20 >= (Zone_Temp_SP_20 - 2.5)) AND (Zone_Temp_FB_20 <= (Zone_Temp_SP_20 + 2.5)) THEN
    Zone_InBand[20] := TRUE;
ELSE
    Zone_InBand[20] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[20] := (0.80 * Zone_DerivFilt_Cps[20]) + (0.20 * ((Zone_Err_C[20] - Zone_ErrPrev_C[20]) / dt_s));
Zone_ErrPrev_C[20] := Zone_Err_C[20];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_20 := 0.0;
    Zone_Integ_pct[20] := 0.0;
ELSE
    IF ABS(Zone_Err_C[20]) < 25.0 THEN
        Zone_Integ_pct[20] := Zone_Integ_pct[20] + (0.025 * Zone_Err_C[20] * dt_s);
    END_IF;
    IF Zone_Integ_pct[20] < 0.0 THEN
        Zone_Integ_pct[20] := 0.0;
    ELSIF Zone_Integ_pct[20] > 65.0 THEN
        Zone_Integ_pct[20] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_20 := (2.20 * Zone_Err_C[20]) + Zone_Integ_pct[20] + (3.80 * Zone_DerivFilt_Cps[20]);
    IF Zone_HeaterPWM_Cmd_20 < 0.0 THEN
        Zone_HeaterPWM_Cmd_20 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_20 > 100.0 THEN
        Zone_HeaterPWM_Cmd_20 := 100.0;
    END_IF;
END_IF;

(* Zone 21: Extruder 4 Sub-Zone 3 [deg C] *)
Zone_Err_C[21] := Zone_Temp_SP_21 - Zone_Temp_FB_21;
IF (Zone_Temp_FB_21 >= (Zone_Temp_SP_21 - 2.5)) AND (Zone_Temp_FB_21 <= (Zone_Temp_SP_21 + 2.5)) THEN
    Zone_InBand[21] := TRUE;
ELSE
    Zone_InBand[21] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[21] := (0.80 * Zone_DerivFilt_Cps[21]) + (0.20 * ((Zone_Err_C[21] - Zone_ErrPrev_C[21]) / dt_s));
Zone_ErrPrev_C[21] := Zone_Err_C[21];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_21 := 0.0;
    Zone_Integ_pct[21] := 0.0;
ELSE
    IF ABS(Zone_Err_C[21]) < 25.0 THEN
        Zone_Integ_pct[21] := Zone_Integ_pct[21] + (0.025 * Zone_Err_C[21] * dt_s);
    END_IF;
    IF Zone_Integ_pct[21] < 0.0 THEN
        Zone_Integ_pct[21] := 0.0;
    ELSIF Zone_Integ_pct[21] > 65.0 THEN
        Zone_Integ_pct[21] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_21 := (2.20 * Zone_Err_C[21]) + Zone_Integ_pct[21] + (3.80 * Zone_DerivFilt_Cps[21]);
    IF Zone_HeaterPWM_Cmd_21 < 0.0 THEN
        Zone_HeaterPWM_Cmd_21 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_21 > 100.0 THEN
        Zone_HeaterPWM_Cmd_21 := 100.0;
    END_IF;
END_IF;

(* Zone 22: Extruder 4 Sub-Zone 4 [deg C] *)
Zone_Err_C[22] := Zone_Temp_SP_22 - Zone_Temp_FB_22;
IF (Zone_Temp_FB_22 >= (Zone_Temp_SP_22 - 2.5)) AND (Zone_Temp_FB_22 <= (Zone_Temp_SP_22 + 2.5)) THEN
    Zone_InBand[22] := TRUE;
ELSE
    Zone_InBand[22] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[22] := (0.80 * Zone_DerivFilt_Cps[22]) + (0.20 * ((Zone_Err_C[22] - Zone_ErrPrev_C[22]) / dt_s));
Zone_ErrPrev_C[22] := Zone_Err_C[22];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_22 := 0.0;
    Zone_Integ_pct[22] := 0.0;
ELSE
    IF ABS(Zone_Err_C[22]) < 25.0 THEN
        Zone_Integ_pct[22] := Zone_Integ_pct[22] + (0.025 * Zone_Err_C[22] * dt_s);
    END_IF;
    IF Zone_Integ_pct[22] < 0.0 THEN
        Zone_Integ_pct[22] := 0.0;
    ELSIF Zone_Integ_pct[22] > 65.0 THEN
        Zone_Integ_pct[22] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_22 := (2.20 * Zone_Err_C[22]) + Zone_Integ_pct[22] + (3.80 * Zone_DerivFilt_Cps[22]);
    IF Zone_HeaterPWM_Cmd_22 < 0.0 THEN
        Zone_HeaterPWM_Cmd_22 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_22 > 100.0 THEN
        Zone_HeaterPWM_Cmd_22 := 100.0;
    END_IF;
END_IF;

(* Zone 23: Extruder 4 Sub-Zone 5 [deg C] *)
Zone_Err_C[23] := Zone_Temp_SP_23 - Zone_Temp_FB_23;
IF (Zone_Temp_FB_23 >= (Zone_Temp_SP_23 - 2.5)) AND (Zone_Temp_FB_23 <= (Zone_Temp_SP_23 + 2.5)) THEN
    Zone_InBand[23] := TRUE;
ELSE
    Zone_InBand[23] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[23] := (0.80 * Zone_DerivFilt_Cps[23]) + (0.20 * ((Zone_Err_C[23] - Zone_ErrPrev_C[23]) / dt_s));
Zone_ErrPrev_C[23] := Zone_Err_C[23];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_23 := 0.0;
    Zone_Integ_pct[23] := 0.0;
ELSE
    IF ABS(Zone_Err_C[23]) < 25.0 THEN
        Zone_Integ_pct[23] := Zone_Integ_pct[23] + (0.025 * Zone_Err_C[23] * dt_s);
    END_IF;
    IF Zone_Integ_pct[23] < 0.0 THEN
        Zone_Integ_pct[23] := 0.0;
    ELSIF Zone_Integ_pct[23] > 65.0 THEN
        Zone_Integ_pct[23] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_23 := (2.20 * Zone_Err_C[23]) + Zone_Integ_pct[23] + (3.80 * Zone_DerivFilt_Cps[23]);
    IF Zone_HeaterPWM_Cmd_23 < 0.0 THEN
        Zone_HeaterPWM_Cmd_23 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_23 > 100.0 THEN
        Zone_HeaterPWM_Cmd_23 := 100.0;
    END_IF;
END_IF;

(* Zone 24: Extruder 4 Sub-Zone 6 [deg C] *)
Zone_Err_C[24] := Zone_Temp_SP_24 - Zone_Temp_FB_24;
IF (Zone_Temp_FB_24 >= (Zone_Temp_SP_24 - 2.5)) AND (Zone_Temp_FB_24 <= (Zone_Temp_SP_24 + 2.5)) THEN
    Zone_InBand[24] := TRUE;
ELSE
    Zone_InBand[24] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[24] := (0.80 * Zone_DerivFilt_Cps[24]) + (0.20 * ((Zone_Err_C[24] - Zone_ErrPrev_C[24]) / dt_s));
Zone_ErrPrev_C[24] := Zone_Err_C[24];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_24 := 0.0;
    Zone_Integ_pct[24] := 0.0;
ELSE
    IF ABS(Zone_Err_C[24]) < 25.0 THEN
        Zone_Integ_pct[24] := Zone_Integ_pct[24] + (0.025 * Zone_Err_C[24] * dt_s);
    END_IF;
    IF Zone_Integ_pct[24] < 0.0 THEN
        Zone_Integ_pct[24] := 0.0;
    ELSIF Zone_Integ_pct[24] > 65.0 THEN
        Zone_Integ_pct[24] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_24 := (2.20 * (Zone_Err_C[24] + SS_u[5])) + Zone_Integ_pct[24] + (3.80 * Zone_DerivFilt_Cps[24]);
    IF Zone_HeaterPWM_Cmd_24 < 0.0 THEN
        Zone_HeaterPWM_Cmd_24 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_24 > 100.0 THEN
        Zone_HeaterPWM_Cmd_24 := 100.0;
    END_IF;
END_IF;

(* Zone 25: Extruder 5 Sub-Zone 1 [deg C] *)
Zone_Err_C[25] := Zone_Temp_SP_25 - Zone_Temp_FB_25;
IF (Zone_Temp_FB_25 >= (Zone_Temp_SP_25 - 2.5)) AND (Zone_Temp_FB_25 <= (Zone_Temp_SP_25 + 2.5)) THEN
    Zone_InBand[25] := TRUE;
ELSE
    Zone_InBand[25] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[25] := (0.80 * Zone_DerivFilt_Cps[25]) + (0.20 * ((Zone_Err_C[25] - Zone_ErrPrev_C[25]) / dt_s));
Zone_ErrPrev_C[25] := Zone_Err_C[25];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_25 := 0.0;
    Zone_Integ_pct[25] := 0.0;
ELSE
    IF ABS(Zone_Err_C[25]) < 25.0 THEN
        Zone_Integ_pct[25] := Zone_Integ_pct[25] + (0.035 * Zone_Err_C[25] * dt_s);
    END_IF;
    IF Zone_Integ_pct[25] < 0.0 THEN
        Zone_Integ_pct[25] := 0.0;
    ELSIF Zone_Integ_pct[25] > 65.0 THEN
        Zone_Integ_pct[25] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_25 := (2.80 * Zone_Err_C[25]) + Zone_Integ_pct[25] + (4.50 * Zone_DerivFilt_Cps[25]);
    IF Zone_HeaterPWM_Cmd_25 < 0.0 THEN
        Zone_HeaterPWM_Cmd_25 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_25 > 100.0 THEN
        Zone_HeaterPWM_Cmd_25 := 100.0;
    END_IF;
END_IF;

(* Zone 26: Extruder 5 Sub-Zone 2 [deg C] *)
Zone_Err_C[26] := Zone_Temp_SP_26 - Zone_Temp_FB_26;
IF (Zone_Temp_FB_26 >= (Zone_Temp_SP_26 - 2.5)) AND (Zone_Temp_FB_26 <= (Zone_Temp_SP_26 + 2.5)) THEN
    Zone_InBand[26] := TRUE;
ELSE
    Zone_InBand[26] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[26] := (0.80 * Zone_DerivFilt_Cps[26]) + (0.20 * ((Zone_Err_C[26] - Zone_ErrPrev_C[26]) / dt_s));
Zone_ErrPrev_C[26] := Zone_Err_C[26];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_26 := 0.0;
    Zone_Integ_pct[26] := 0.0;
ELSE
    IF ABS(Zone_Err_C[26]) < 25.0 THEN
        Zone_Integ_pct[26] := Zone_Integ_pct[26] + (0.035 * Zone_Err_C[26] * dt_s);
    END_IF;
    IF Zone_Integ_pct[26] < 0.0 THEN
        Zone_Integ_pct[26] := 0.0;
    ELSIF Zone_Integ_pct[26] > 65.0 THEN
        Zone_Integ_pct[26] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_26 := (2.80 * Zone_Err_C[26]) + Zone_Integ_pct[26] + (4.50 * Zone_DerivFilt_Cps[26]);
    IF Zone_HeaterPWM_Cmd_26 < 0.0 THEN
        Zone_HeaterPWM_Cmd_26 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_26 > 100.0 THEN
        Zone_HeaterPWM_Cmd_26 := 100.0;
    END_IF;
END_IF;

(* Zone 27: Extruder 5 Sub-Zone 3 [deg C] *)
Zone_Err_C[27] := Zone_Temp_SP_27 - Zone_Temp_FB_27;
IF (Zone_Temp_FB_27 >= (Zone_Temp_SP_27 - 2.5)) AND (Zone_Temp_FB_27 <= (Zone_Temp_SP_27 + 2.5)) THEN
    Zone_InBand[27] := TRUE;
ELSE
    Zone_InBand[27] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[27] := (0.80 * Zone_DerivFilt_Cps[27]) + (0.20 * ((Zone_Err_C[27] - Zone_ErrPrev_C[27]) / dt_s));
Zone_ErrPrev_C[27] := Zone_Err_C[27];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_27 := 0.0;
    Zone_Integ_pct[27] := 0.0;
ELSE
    IF ABS(Zone_Err_C[27]) < 25.0 THEN
        Zone_Integ_pct[27] := Zone_Integ_pct[27] + (0.035 * Zone_Err_C[27] * dt_s);
    END_IF;
    IF Zone_Integ_pct[27] < 0.0 THEN
        Zone_Integ_pct[27] := 0.0;
    ELSIF Zone_Integ_pct[27] > 65.0 THEN
        Zone_Integ_pct[27] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_27 := (2.80 * Zone_Err_C[27]) + Zone_Integ_pct[27] + (4.50 * Zone_DerivFilt_Cps[27]);
    IF Zone_HeaterPWM_Cmd_27 < 0.0 THEN
        Zone_HeaterPWM_Cmd_27 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_27 > 100.0 THEN
        Zone_HeaterPWM_Cmd_27 := 100.0;
    END_IF;
END_IF;

(* Zone 28: Extruder 5 Sub-Zone 4 [deg C] *)
Zone_Err_C[28] := Zone_Temp_SP_28 - Zone_Temp_FB_28;
IF (Zone_Temp_FB_28 >= (Zone_Temp_SP_28 - 2.5)) AND (Zone_Temp_FB_28 <= (Zone_Temp_SP_28 + 2.5)) THEN
    Zone_InBand[28] := TRUE;
ELSE
    Zone_InBand[28] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[28] := (0.80 * Zone_DerivFilt_Cps[28]) + (0.20 * ((Zone_Err_C[28] - Zone_ErrPrev_C[28]) / dt_s));
Zone_ErrPrev_C[28] := Zone_Err_C[28];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_28 := 0.0;
    Zone_Integ_pct[28] := 0.0;
ELSE
    IF ABS(Zone_Err_C[28]) < 25.0 THEN
        Zone_Integ_pct[28] := Zone_Integ_pct[28] + (0.035 * Zone_Err_C[28] * dt_s);
    END_IF;
    IF Zone_Integ_pct[28] < 0.0 THEN
        Zone_Integ_pct[28] := 0.0;
    ELSIF Zone_Integ_pct[28] > 65.0 THEN
        Zone_Integ_pct[28] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_28 := (2.80 * Zone_Err_C[28]) + Zone_Integ_pct[28] + (4.50 * Zone_DerivFilt_Cps[28]);
    IF Zone_HeaterPWM_Cmd_28 < 0.0 THEN
        Zone_HeaterPWM_Cmd_28 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_28 > 100.0 THEN
        Zone_HeaterPWM_Cmd_28 := 100.0;
    END_IF;
END_IF;

(* Zone 29: Extruder 5 Sub-Zone 5 [deg C] *)
Zone_Err_C[29] := Zone_Temp_SP_29 - Zone_Temp_FB_29;
IF (Zone_Temp_FB_29 >= (Zone_Temp_SP_29 - 2.5)) AND (Zone_Temp_FB_29 <= (Zone_Temp_SP_29 + 2.5)) THEN
    Zone_InBand[29] := TRUE;
ELSE
    Zone_InBand[29] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[29] := (0.80 * Zone_DerivFilt_Cps[29]) + (0.20 * ((Zone_Err_C[29] - Zone_ErrPrev_C[29]) / dt_s));
Zone_ErrPrev_C[29] := Zone_Err_C[29];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_29 := 0.0;
    Zone_Integ_pct[29] := 0.0;
ELSE
    IF ABS(Zone_Err_C[29]) < 25.0 THEN
        Zone_Integ_pct[29] := Zone_Integ_pct[29] + (0.035 * Zone_Err_C[29] * dt_s);
    END_IF;
    IF Zone_Integ_pct[29] < 0.0 THEN
        Zone_Integ_pct[29] := 0.0;
    ELSIF Zone_Integ_pct[29] > 65.0 THEN
        Zone_Integ_pct[29] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_29 := (2.80 * Zone_Err_C[29]) + Zone_Integ_pct[29] + (4.50 * Zone_DerivFilt_Cps[29]);
    IF Zone_HeaterPWM_Cmd_29 < 0.0 THEN
        Zone_HeaterPWM_Cmd_29 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_29 > 100.0 THEN
        Zone_HeaterPWM_Cmd_29 := 100.0;
    END_IF;
END_IF;

(* Zone 30: Extruder 5 Sub-Zone 6 [deg C] *)
Zone_Err_C[30] := Zone_Temp_SP_30 - Zone_Temp_FB_30;
IF (Zone_Temp_FB_30 >= (Zone_Temp_SP_30 - 2.5)) AND (Zone_Temp_FB_30 <= (Zone_Temp_SP_30 + 2.5)) THEN
    Zone_InBand[30] := TRUE;
ELSE
    Zone_InBand[30] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[30] := (0.80 * Zone_DerivFilt_Cps[30]) + (0.20 * ((Zone_Err_C[30] - Zone_ErrPrev_C[30]) / dt_s));
Zone_ErrPrev_C[30] := Zone_Err_C[30];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_30 := 0.0;
    Zone_Integ_pct[30] := 0.0;
ELSE
    IF ABS(Zone_Err_C[30]) < 25.0 THEN
        Zone_Integ_pct[30] := Zone_Integ_pct[30] + (0.035 * Zone_Err_C[30] * dt_s);
    END_IF;
    IF Zone_Integ_pct[30] < 0.0 THEN
        Zone_Integ_pct[30] := 0.0;
    ELSIF Zone_Integ_pct[30] > 65.0 THEN
        Zone_Integ_pct[30] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_30 := (2.80 * (Zone_Err_C[30] + SS_u[5])) + Zone_Integ_pct[30] + (4.50 * Zone_DerivFilt_Cps[30]);
    IF Zone_HeaterPWM_Cmd_30 < 0.0 THEN
        Zone_HeaterPWM_Cmd_30 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_30 > 100.0 THEN
        Zone_HeaterPWM_Cmd_30 := 100.0;
    END_IF;
END_IF;

(* Zone 31: Extruder 6 Sub-Zone 1 [deg C] *)
Zone_Err_C[31] := Zone_Temp_SP_31 - Zone_Temp_FB_31;
IF (Zone_Temp_FB_31 >= (Zone_Temp_SP_31 - 2.5)) AND (Zone_Temp_FB_31 <= (Zone_Temp_SP_31 + 2.5)) THEN
    Zone_InBand[31] := TRUE;
ELSE
    Zone_InBand[31] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[31] := (0.80 * Zone_DerivFilt_Cps[31]) + (0.20 * ((Zone_Err_C[31] - Zone_ErrPrev_C[31]) / dt_s));
Zone_ErrPrev_C[31] := Zone_Err_C[31];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_31 := 0.0;
    Zone_Integ_pct[31] := 0.0;
ELSE
    IF ABS(Zone_Err_C[31]) < 25.0 THEN
        Zone_Integ_pct[31] := Zone_Integ_pct[31] + (0.025 * Zone_Err_C[31] * dt_s);
    END_IF;
    IF Zone_Integ_pct[31] < 0.0 THEN
        Zone_Integ_pct[31] := 0.0;
    ELSIF Zone_Integ_pct[31] > 65.0 THEN
        Zone_Integ_pct[31] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_31 := (2.20 * Zone_Err_C[31]) + Zone_Integ_pct[31] + (3.80 * Zone_DerivFilt_Cps[31]);
    IF Zone_HeaterPWM_Cmd_31 < 0.0 THEN
        Zone_HeaterPWM_Cmd_31 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_31 > 100.0 THEN
        Zone_HeaterPWM_Cmd_31 := 100.0;
    END_IF;
END_IF;

(* Zone 32: Extruder 6 Sub-Zone 2 [deg C] *)
Zone_Err_C[32] := Zone_Temp_SP_32 - Zone_Temp_FB_32;
IF (Zone_Temp_FB_32 >= (Zone_Temp_SP_32 - 2.5)) AND (Zone_Temp_FB_32 <= (Zone_Temp_SP_32 + 2.5)) THEN
    Zone_InBand[32] := TRUE;
ELSE
    Zone_InBand[32] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[32] := (0.80 * Zone_DerivFilt_Cps[32]) + (0.20 * ((Zone_Err_C[32] - Zone_ErrPrev_C[32]) / dt_s));
Zone_ErrPrev_C[32] := Zone_Err_C[32];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_32 := 0.0;
    Zone_Integ_pct[32] := 0.0;
ELSE
    IF ABS(Zone_Err_C[32]) < 25.0 THEN
        Zone_Integ_pct[32] := Zone_Integ_pct[32] + (0.025 * Zone_Err_C[32] * dt_s);
    END_IF;
    IF Zone_Integ_pct[32] < 0.0 THEN
        Zone_Integ_pct[32] := 0.0;
    ELSIF Zone_Integ_pct[32] > 65.0 THEN
        Zone_Integ_pct[32] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_32 := (2.20 * Zone_Err_C[32]) + Zone_Integ_pct[32] + (3.80 * Zone_DerivFilt_Cps[32]);
    IF Zone_HeaterPWM_Cmd_32 < 0.0 THEN
        Zone_HeaterPWM_Cmd_32 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_32 > 100.0 THEN
        Zone_HeaterPWM_Cmd_32 := 100.0;
    END_IF;
END_IF;

(* Zone 33: Extruder 6 Sub-Zone 3 [deg C] *)
Zone_Err_C[33] := Zone_Temp_SP_33 - Zone_Temp_FB_33;
IF (Zone_Temp_FB_33 >= (Zone_Temp_SP_33 - 2.5)) AND (Zone_Temp_FB_33 <= (Zone_Temp_SP_33 + 2.5)) THEN
    Zone_InBand[33] := TRUE;
ELSE
    Zone_InBand[33] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[33] := (0.80 * Zone_DerivFilt_Cps[33]) + (0.20 * ((Zone_Err_C[33] - Zone_ErrPrev_C[33]) / dt_s));
Zone_ErrPrev_C[33] := Zone_Err_C[33];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_33 := 0.0;
    Zone_Integ_pct[33] := 0.0;
ELSE
    IF ABS(Zone_Err_C[33]) < 25.0 THEN
        Zone_Integ_pct[33] := Zone_Integ_pct[33] + (0.025 * Zone_Err_C[33] * dt_s);
    END_IF;
    IF Zone_Integ_pct[33] < 0.0 THEN
        Zone_Integ_pct[33] := 0.0;
    ELSIF Zone_Integ_pct[33] > 65.0 THEN
        Zone_Integ_pct[33] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_33 := (2.20 * Zone_Err_C[33]) + Zone_Integ_pct[33] + (3.80 * Zone_DerivFilt_Cps[33]);
    IF Zone_HeaterPWM_Cmd_33 < 0.0 THEN
        Zone_HeaterPWM_Cmd_33 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_33 > 100.0 THEN
        Zone_HeaterPWM_Cmd_33 := 100.0;
    END_IF;
END_IF;

(* Zone 34: Extruder 6 Sub-Zone 4 [deg C] *)
Zone_Err_C[34] := Zone_Temp_SP_34 - Zone_Temp_FB_34;
IF (Zone_Temp_FB_34 >= (Zone_Temp_SP_34 - 2.5)) AND (Zone_Temp_FB_34 <= (Zone_Temp_SP_34 + 2.5)) THEN
    Zone_InBand[34] := TRUE;
ELSE
    Zone_InBand[34] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[34] := (0.80 * Zone_DerivFilt_Cps[34]) + (0.20 * ((Zone_Err_C[34] - Zone_ErrPrev_C[34]) / dt_s));
Zone_ErrPrev_C[34] := Zone_Err_C[34];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_34 := 0.0;
    Zone_Integ_pct[34] := 0.0;
ELSE
    IF ABS(Zone_Err_C[34]) < 25.0 THEN
        Zone_Integ_pct[34] := Zone_Integ_pct[34] + (0.025 * Zone_Err_C[34] * dt_s);
    END_IF;
    IF Zone_Integ_pct[34] < 0.0 THEN
        Zone_Integ_pct[34] := 0.0;
    ELSIF Zone_Integ_pct[34] > 65.0 THEN
        Zone_Integ_pct[34] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_34 := (2.20 * Zone_Err_C[34]) + Zone_Integ_pct[34] + (3.80 * Zone_DerivFilt_Cps[34]);
    IF Zone_HeaterPWM_Cmd_34 < 0.0 THEN
        Zone_HeaterPWM_Cmd_34 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_34 > 100.0 THEN
        Zone_HeaterPWM_Cmd_34 := 100.0;
    END_IF;
END_IF;

(* Zone 35: Extruder 6 Sub-Zone 5 [deg C] *)
Zone_Err_C[35] := Zone_Temp_SP_35 - Zone_Temp_FB_35;
IF (Zone_Temp_FB_35 >= (Zone_Temp_SP_35 - 2.5)) AND (Zone_Temp_FB_35 <= (Zone_Temp_SP_35 + 2.5)) THEN
    Zone_InBand[35] := TRUE;
ELSE
    Zone_InBand[35] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[35] := (0.80 * Zone_DerivFilt_Cps[35]) + (0.20 * ((Zone_Err_C[35] - Zone_ErrPrev_C[35]) / dt_s));
Zone_ErrPrev_C[35] := Zone_Err_C[35];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_35 := 0.0;
    Zone_Integ_pct[35] := 0.0;
ELSE
    IF ABS(Zone_Err_C[35]) < 25.0 THEN
        Zone_Integ_pct[35] := Zone_Integ_pct[35] + (0.025 * Zone_Err_C[35] * dt_s);
    END_IF;
    IF Zone_Integ_pct[35] < 0.0 THEN
        Zone_Integ_pct[35] := 0.0;
    ELSIF Zone_Integ_pct[35] > 65.0 THEN
        Zone_Integ_pct[35] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_35 := (2.20 * Zone_Err_C[35]) + Zone_Integ_pct[35] + (3.80 * Zone_DerivFilt_Cps[35]);
    IF Zone_HeaterPWM_Cmd_35 < 0.0 THEN
        Zone_HeaterPWM_Cmd_35 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_35 > 100.0 THEN
        Zone_HeaterPWM_Cmd_35 := 100.0;
    END_IF;
END_IF;

(* Zone 36: Extruder 6 Sub-Zone 6 [deg C] *)
Zone_Err_C[36] := Zone_Temp_SP_36 - Zone_Temp_FB_36;
IF (Zone_Temp_FB_36 >= (Zone_Temp_SP_36 - 2.5)) AND (Zone_Temp_FB_36 <= (Zone_Temp_SP_36 + 2.5)) THEN
    Zone_InBand[36] := TRUE;
ELSE
    Zone_InBand[36] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[36] := (0.80 * Zone_DerivFilt_Cps[36]) + (0.20 * ((Zone_Err_C[36] - Zone_ErrPrev_C[36]) / dt_s));
Zone_ErrPrev_C[36] := Zone_Err_C[36];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_36 := 0.0;
    Zone_Integ_pct[36] := 0.0;
ELSE
    IF ABS(Zone_Err_C[36]) < 25.0 THEN
        Zone_Integ_pct[36] := Zone_Integ_pct[36] + (0.025 * Zone_Err_C[36] * dt_s);
    END_IF;
    IF Zone_Integ_pct[36] < 0.0 THEN
        Zone_Integ_pct[36] := 0.0;
    ELSIF Zone_Integ_pct[36] > 65.0 THEN
        Zone_Integ_pct[36] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_36 := (2.20 * (Zone_Err_C[36] + SS_u[5])) + Zone_Integ_pct[36] + (3.80 * Zone_DerivFilt_Cps[36]);
    IF Zone_HeaterPWM_Cmd_36 < 0.0 THEN
        Zone_HeaterPWM_Cmd_36 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_36 > 100.0 THEN
        Zone_HeaterPWM_Cmd_36 := 100.0;
    END_IF;
END_IF;

(* Zone 37: Extruder 7 Sub-Zone 1 [deg C] *)
Zone_Err_C[37] := Zone_Temp_SP_37 - Zone_Temp_FB_37;
IF (Zone_Temp_FB_37 >= (Zone_Temp_SP_37 - 2.5)) AND (Zone_Temp_FB_37 <= (Zone_Temp_SP_37 + 2.5)) THEN
    Zone_InBand[37] := TRUE;
ELSE
    Zone_InBand[37] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[37] := (0.80 * Zone_DerivFilt_Cps[37]) + (0.20 * ((Zone_Err_C[37] - Zone_ErrPrev_C[37]) / dt_s));
Zone_ErrPrev_C[37] := Zone_Err_C[37];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_37 := 0.0;
    Zone_Integ_pct[37] := 0.0;
ELSE
    IF ABS(Zone_Err_C[37]) < 25.0 THEN
        Zone_Integ_pct[37] := Zone_Integ_pct[37] + (0.025 * Zone_Err_C[37] * dt_s);
    END_IF;
    IF Zone_Integ_pct[37] < 0.0 THEN
        Zone_Integ_pct[37] := 0.0;
    ELSIF Zone_Integ_pct[37] > 65.0 THEN
        Zone_Integ_pct[37] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_37 := (2.20 * Zone_Err_C[37]) + Zone_Integ_pct[37] + (3.80 * Zone_DerivFilt_Cps[37]);
    IF Zone_HeaterPWM_Cmd_37 < 0.0 THEN
        Zone_HeaterPWM_Cmd_37 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_37 > 100.0 THEN
        Zone_HeaterPWM_Cmd_37 := 100.0;
    END_IF;
END_IF;

(* Zone 38: Extruder 7 Sub-Zone 2 [deg C] *)
Zone_Err_C[38] := Zone_Temp_SP_38 - Zone_Temp_FB_38;
IF (Zone_Temp_FB_38 >= (Zone_Temp_SP_38 - 2.5)) AND (Zone_Temp_FB_38 <= (Zone_Temp_SP_38 + 2.5)) THEN
    Zone_InBand[38] := TRUE;
ELSE
    Zone_InBand[38] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[38] := (0.80 * Zone_DerivFilt_Cps[38]) + (0.20 * ((Zone_Err_C[38] - Zone_ErrPrev_C[38]) / dt_s));
Zone_ErrPrev_C[38] := Zone_Err_C[38];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_38 := 0.0;
    Zone_Integ_pct[38] := 0.0;
ELSE
    IF ABS(Zone_Err_C[38]) < 25.0 THEN
        Zone_Integ_pct[38] := Zone_Integ_pct[38] + (0.025 * Zone_Err_C[38] * dt_s);
    END_IF;
    IF Zone_Integ_pct[38] < 0.0 THEN
        Zone_Integ_pct[38] := 0.0;
    ELSIF Zone_Integ_pct[38] > 65.0 THEN
        Zone_Integ_pct[38] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_38 := (2.20 * Zone_Err_C[38]) + Zone_Integ_pct[38] + (3.80 * Zone_DerivFilt_Cps[38]);
    IF Zone_HeaterPWM_Cmd_38 < 0.0 THEN
        Zone_HeaterPWM_Cmd_38 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_38 > 100.0 THEN
        Zone_HeaterPWM_Cmd_38 := 100.0;
    END_IF;
END_IF;

(* Zone 39: Extruder 7 Sub-Zone 3 [deg C] *)
Zone_Err_C[39] := Zone_Temp_SP_39 - Zone_Temp_FB_39;
IF (Zone_Temp_FB_39 >= (Zone_Temp_SP_39 - 2.5)) AND (Zone_Temp_FB_39 <= (Zone_Temp_SP_39 + 2.5)) THEN
    Zone_InBand[39] := TRUE;
ELSE
    Zone_InBand[39] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[39] := (0.80 * Zone_DerivFilt_Cps[39]) + (0.20 * ((Zone_Err_C[39] - Zone_ErrPrev_C[39]) / dt_s));
Zone_ErrPrev_C[39] := Zone_Err_C[39];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_39 := 0.0;
    Zone_Integ_pct[39] := 0.0;
ELSE
    IF ABS(Zone_Err_C[39]) < 25.0 THEN
        Zone_Integ_pct[39] := Zone_Integ_pct[39] + (0.025 * Zone_Err_C[39] * dt_s);
    END_IF;
    IF Zone_Integ_pct[39] < 0.0 THEN
        Zone_Integ_pct[39] := 0.0;
    ELSIF Zone_Integ_pct[39] > 65.0 THEN
        Zone_Integ_pct[39] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_39 := (2.20 * Zone_Err_C[39]) + Zone_Integ_pct[39] + (3.80 * Zone_DerivFilt_Cps[39]);
    IF Zone_HeaterPWM_Cmd_39 < 0.0 THEN
        Zone_HeaterPWM_Cmd_39 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_39 > 100.0 THEN
        Zone_HeaterPWM_Cmd_39 := 100.0;
    END_IF;
END_IF;

(* Zone 40: Extruder 7 Sub-Zone 4 [deg C] *)
Zone_Err_C[40] := Zone_Temp_SP_40 - Zone_Temp_FB_40;
IF (Zone_Temp_FB_40 >= (Zone_Temp_SP_40 - 2.5)) AND (Zone_Temp_FB_40 <= (Zone_Temp_SP_40 + 2.5)) THEN
    Zone_InBand[40] := TRUE;
ELSE
    Zone_InBand[40] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[40] := (0.80 * Zone_DerivFilt_Cps[40]) + (0.20 * ((Zone_Err_C[40] - Zone_ErrPrev_C[40]) / dt_s));
Zone_ErrPrev_C[40] := Zone_Err_C[40];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_40 := 0.0;
    Zone_Integ_pct[40] := 0.0;
ELSE
    IF ABS(Zone_Err_C[40]) < 25.0 THEN
        Zone_Integ_pct[40] := Zone_Integ_pct[40] + (0.025 * Zone_Err_C[40] * dt_s);
    END_IF;
    IF Zone_Integ_pct[40] < 0.0 THEN
        Zone_Integ_pct[40] := 0.0;
    ELSIF Zone_Integ_pct[40] > 65.0 THEN
        Zone_Integ_pct[40] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_40 := (2.20 * Zone_Err_C[40]) + Zone_Integ_pct[40] + (3.80 * Zone_DerivFilt_Cps[40]);
    IF Zone_HeaterPWM_Cmd_40 < 0.0 THEN
        Zone_HeaterPWM_Cmd_40 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_40 > 100.0 THEN
        Zone_HeaterPWM_Cmd_40 := 100.0;
    END_IF;
END_IF;

(* Zone 41: Extruder 7 Sub-Zone 5 [deg C] *)
Zone_Err_C[41] := Zone_Temp_SP_41 - Zone_Temp_FB_41;
IF (Zone_Temp_FB_41 >= (Zone_Temp_SP_41 - 2.5)) AND (Zone_Temp_FB_41 <= (Zone_Temp_SP_41 + 2.5)) THEN
    Zone_InBand[41] := TRUE;
ELSE
    Zone_InBand[41] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[41] := (0.80 * Zone_DerivFilt_Cps[41]) + (0.20 * ((Zone_Err_C[41] - Zone_ErrPrev_C[41]) / dt_s));
Zone_ErrPrev_C[41] := Zone_Err_C[41];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_41 := 0.0;
    Zone_Integ_pct[41] := 0.0;
ELSE
    IF ABS(Zone_Err_C[41]) < 25.0 THEN
        Zone_Integ_pct[41] := Zone_Integ_pct[41] + (0.025 * Zone_Err_C[41] * dt_s);
    END_IF;
    IF Zone_Integ_pct[41] < 0.0 THEN
        Zone_Integ_pct[41] := 0.0;
    ELSIF Zone_Integ_pct[41] > 65.0 THEN
        Zone_Integ_pct[41] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_41 := (2.20 * Zone_Err_C[41]) + Zone_Integ_pct[41] + (3.80 * Zone_DerivFilt_Cps[41]);
    IF Zone_HeaterPWM_Cmd_41 < 0.0 THEN
        Zone_HeaterPWM_Cmd_41 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_41 > 100.0 THEN
        Zone_HeaterPWM_Cmd_41 := 100.0;
    END_IF;
END_IF;

(* Zone 42: Extruder 7 Sub-Zone 6 [deg C] *)
Zone_Err_C[42] := Zone_Temp_SP_42 - Zone_Temp_FB_42;
IF (Zone_Temp_FB_42 >= (Zone_Temp_SP_42 - 2.5)) AND (Zone_Temp_FB_42 <= (Zone_Temp_SP_42 + 2.5)) THEN
    Zone_InBand[42] := TRUE;
ELSE
    Zone_InBand[42] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[42] := (0.80 * Zone_DerivFilt_Cps[42]) + (0.20 * ((Zone_Err_C[42] - Zone_ErrPrev_C[42]) / dt_s));
Zone_ErrPrev_C[42] := Zone_Err_C[42];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_42 := 0.0;
    Zone_Integ_pct[42] := 0.0;
ELSE
    IF ABS(Zone_Err_C[42]) < 25.0 THEN
        Zone_Integ_pct[42] := Zone_Integ_pct[42] + (0.025 * Zone_Err_C[42] * dt_s);
    END_IF;
    IF Zone_Integ_pct[42] < 0.0 THEN
        Zone_Integ_pct[42] := 0.0;
    ELSIF Zone_Integ_pct[42] > 65.0 THEN
        Zone_Integ_pct[42] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_42 := (2.20 * (Zone_Err_C[42] + SS_u[5])) + Zone_Integ_pct[42] + (3.80 * Zone_DerivFilt_Cps[42]);
    IF Zone_HeaterPWM_Cmd_42 < 0.0 THEN
        Zone_HeaterPWM_Cmd_42 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_42 > 100.0 THEN
        Zone_HeaterPWM_Cmd_42 := 100.0;
    END_IF;
END_IF;

(* Zone 43: Extruder 8 Sub-Zone 1 [deg C] *)
Zone_Err_C[43] := Zone_Temp_SP_43 - Zone_Temp_FB_43;
IF (Zone_Temp_FB_43 >= (Zone_Temp_SP_43 - 2.5)) AND (Zone_Temp_FB_43 <= (Zone_Temp_SP_43 + 2.5)) THEN
    Zone_InBand[43] := TRUE;
ELSE
    Zone_InBand[43] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[43] := (0.80 * Zone_DerivFilt_Cps[43]) + (0.20 * ((Zone_Err_C[43] - Zone_ErrPrev_C[43]) / dt_s));
Zone_ErrPrev_C[43] := Zone_Err_C[43];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_43 := 0.0;
    Zone_Integ_pct[43] := 0.0;
ELSE
    IF ABS(Zone_Err_C[43]) < 25.0 THEN
        Zone_Integ_pct[43] := Zone_Integ_pct[43] + (0.025 * Zone_Err_C[43] * dt_s);
    END_IF;
    IF Zone_Integ_pct[43] < 0.0 THEN
        Zone_Integ_pct[43] := 0.0;
    ELSIF Zone_Integ_pct[43] > 65.0 THEN
        Zone_Integ_pct[43] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_43 := (2.20 * Zone_Err_C[43]) + Zone_Integ_pct[43] + (3.80 * Zone_DerivFilt_Cps[43]);
    IF Zone_HeaterPWM_Cmd_43 < 0.0 THEN
        Zone_HeaterPWM_Cmd_43 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_43 > 100.0 THEN
        Zone_HeaterPWM_Cmd_43 := 100.0;
    END_IF;
END_IF;

(* Zone 44: Extruder 8 Sub-Zone 2 [deg C] *)
Zone_Err_C[44] := Zone_Temp_SP_44 - Zone_Temp_FB_44;
IF (Zone_Temp_FB_44 >= (Zone_Temp_SP_44 - 2.5)) AND (Zone_Temp_FB_44 <= (Zone_Temp_SP_44 + 2.5)) THEN
    Zone_InBand[44] := TRUE;
ELSE
    Zone_InBand[44] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[44] := (0.80 * Zone_DerivFilt_Cps[44]) + (0.20 * ((Zone_Err_C[44] - Zone_ErrPrev_C[44]) / dt_s));
Zone_ErrPrev_C[44] := Zone_Err_C[44];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_44 := 0.0;
    Zone_Integ_pct[44] := 0.0;
ELSE
    IF ABS(Zone_Err_C[44]) < 25.0 THEN
        Zone_Integ_pct[44] := Zone_Integ_pct[44] + (0.025 * Zone_Err_C[44] * dt_s);
    END_IF;
    IF Zone_Integ_pct[44] < 0.0 THEN
        Zone_Integ_pct[44] := 0.0;
    ELSIF Zone_Integ_pct[44] > 65.0 THEN
        Zone_Integ_pct[44] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_44 := (2.20 * Zone_Err_C[44]) + Zone_Integ_pct[44] + (3.80 * Zone_DerivFilt_Cps[44]);
    IF Zone_HeaterPWM_Cmd_44 < 0.0 THEN
        Zone_HeaterPWM_Cmd_44 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_44 > 100.0 THEN
        Zone_HeaterPWM_Cmd_44 := 100.0;
    END_IF;
END_IF;

(* Zone 45: Extruder 8 Sub-Zone 3 [deg C] *)
Zone_Err_C[45] := Zone_Temp_SP_45 - Zone_Temp_FB_45;
IF (Zone_Temp_FB_45 >= (Zone_Temp_SP_45 - 2.5)) AND (Zone_Temp_FB_45 <= (Zone_Temp_SP_45 + 2.5)) THEN
    Zone_InBand[45] := TRUE;
ELSE
    Zone_InBand[45] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[45] := (0.80 * Zone_DerivFilt_Cps[45]) + (0.20 * ((Zone_Err_C[45] - Zone_ErrPrev_C[45]) / dt_s));
Zone_ErrPrev_C[45] := Zone_Err_C[45];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_45 := 0.0;
    Zone_Integ_pct[45] := 0.0;
ELSE
    IF ABS(Zone_Err_C[45]) < 25.0 THEN
        Zone_Integ_pct[45] := Zone_Integ_pct[45] + (0.025 * Zone_Err_C[45] * dt_s);
    END_IF;
    IF Zone_Integ_pct[45] < 0.0 THEN
        Zone_Integ_pct[45] := 0.0;
    ELSIF Zone_Integ_pct[45] > 65.0 THEN
        Zone_Integ_pct[45] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_45 := (2.20 * Zone_Err_C[45]) + Zone_Integ_pct[45] + (3.80 * Zone_DerivFilt_Cps[45]);
    IF Zone_HeaterPWM_Cmd_45 < 0.0 THEN
        Zone_HeaterPWM_Cmd_45 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_45 > 100.0 THEN
        Zone_HeaterPWM_Cmd_45 := 100.0;
    END_IF;
END_IF;

(* Zone 46: Extruder 8 Sub-Zone 4 [deg C] *)
Zone_Err_C[46] := Zone_Temp_SP_46 - Zone_Temp_FB_46;
IF (Zone_Temp_FB_46 >= (Zone_Temp_SP_46 - 2.5)) AND (Zone_Temp_FB_46 <= (Zone_Temp_SP_46 + 2.5)) THEN
    Zone_InBand[46] := TRUE;
ELSE
    Zone_InBand[46] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[46] := (0.80 * Zone_DerivFilt_Cps[46]) + (0.20 * ((Zone_Err_C[46] - Zone_ErrPrev_C[46]) / dt_s));
Zone_ErrPrev_C[46] := Zone_Err_C[46];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_46 := 0.0;
    Zone_Integ_pct[46] := 0.0;
ELSE
    IF ABS(Zone_Err_C[46]) < 25.0 THEN
        Zone_Integ_pct[46] := Zone_Integ_pct[46] + (0.025 * Zone_Err_C[46] * dt_s);
    END_IF;
    IF Zone_Integ_pct[46] < 0.0 THEN
        Zone_Integ_pct[46] := 0.0;
    ELSIF Zone_Integ_pct[46] > 65.0 THEN
        Zone_Integ_pct[46] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_46 := (2.20 * Zone_Err_C[46]) + Zone_Integ_pct[46] + (3.80 * Zone_DerivFilt_Cps[46]);
    IF Zone_HeaterPWM_Cmd_46 < 0.0 THEN
        Zone_HeaterPWM_Cmd_46 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_46 > 100.0 THEN
        Zone_HeaterPWM_Cmd_46 := 100.0;
    END_IF;
END_IF;

(* Zone 47: Extruder 8 Sub-Zone 5 [deg C] *)
Zone_Err_C[47] := Zone_Temp_SP_47 - Zone_Temp_FB_47;
IF (Zone_Temp_FB_47 >= (Zone_Temp_SP_47 - 2.5)) AND (Zone_Temp_FB_47 <= (Zone_Temp_SP_47 + 2.5)) THEN
    Zone_InBand[47] := TRUE;
ELSE
    Zone_InBand[47] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[47] := (0.80 * Zone_DerivFilt_Cps[47]) + (0.20 * ((Zone_Err_C[47] - Zone_ErrPrev_C[47]) / dt_s));
Zone_ErrPrev_C[47] := Zone_Err_C[47];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_47 := 0.0;
    Zone_Integ_pct[47] := 0.0;
ELSE
    IF ABS(Zone_Err_C[47]) < 25.0 THEN
        Zone_Integ_pct[47] := Zone_Integ_pct[47] + (0.025 * Zone_Err_C[47] * dt_s);
    END_IF;
    IF Zone_Integ_pct[47] < 0.0 THEN
        Zone_Integ_pct[47] := 0.0;
    ELSIF Zone_Integ_pct[47] > 65.0 THEN
        Zone_Integ_pct[47] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_47 := (2.20 * Zone_Err_C[47]) + Zone_Integ_pct[47] + (3.80 * Zone_DerivFilt_Cps[47]);
    IF Zone_HeaterPWM_Cmd_47 < 0.0 THEN
        Zone_HeaterPWM_Cmd_47 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_47 > 100.0 THEN
        Zone_HeaterPWM_Cmd_47 := 100.0;
    END_IF;
END_IF;

(* Zone 48: Extruder 8 Sub-Zone 6 [deg C] *)
Zone_Err_C[48] := Zone_Temp_SP_48 - Zone_Temp_FB_48;
IF (Zone_Temp_FB_48 >= (Zone_Temp_SP_48 - 2.5)) AND (Zone_Temp_FB_48 <= (Zone_Temp_SP_48 + 2.5)) THEN
    Zone_InBand[48] := TRUE;
ELSE
    Zone_InBand[48] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[48] := (0.80 * Zone_DerivFilt_Cps[48]) + (0.20 * ((Zone_Err_C[48] - Zone_ErrPrev_C[48]) / dt_s));
Zone_ErrPrev_C[48] := Zone_Err_C[48];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_48 := 0.0;
    Zone_Integ_pct[48] := 0.0;
ELSE
    IF ABS(Zone_Err_C[48]) < 25.0 THEN
        Zone_Integ_pct[48] := Zone_Integ_pct[48] + (0.025 * Zone_Err_C[48] * dt_s);
    END_IF;
    IF Zone_Integ_pct[48] < 0.0 THEN
        Zone_Integ_pct[48] := 0.0;
    ELSIF Zone_Integ_pct[48] > 65.0 THEN
        Zone_Integ_pct[48] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_48 := (2.20 * (Zone_Err_C[48] + SS_u[5])) + Zone_Integ_pct[48] + (3.80 * Zone_DerivFilt_Cps[48]);
    IF Zone_HeaterPWM_Cmd_48 < 0.0 THEN
        Zone_HeaterPWM_Cmd_48 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_48 > 100.0 THEN
        Zone_HeaterPWM_Cmd_48 := 100.0;
    END_IF;
END_IF;

(* Zone 49: Extruder 9 Sub-Zone 1 [deg C] *)
Zone_Err_C[49] := Zone_Temp_SP_49 - Zone_Temp_FB_49;
IF (Zone_Temp_FB_49 >= (Zone_Temp_SP_49 - 2.5)) AND (Zone_Temp_FB_49 <= (Zone_Temp_SP_49 + 2.5)) THEN
    Zone_InBand[49] := TRUE;
ELSE
    Zone_InBand[49] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[49] := (0.80 * Zone_DerivFilt_Cps[49]) + (0.20 * ((Zone_Err_C[49] - Zone_ErrPrev_C[49]) / dt_s));
Zone_ErrPrev_C[49] := Zone_Err_C[49];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_49 := 0.0;
    Zone_Integ_pct[49] := 0.0;
ELSE
    IF ABS(Zone_Err_C[49]) < 25.0 THEN
        Zone_Integ_pct[49] := Zone_Integ_pct[49] + (0.025 * Zone_Err_C[49] * dt_s);
    END_IF;
    IF Zone_Integ_pct[49] < 0.0 THEN
        Zone_Integ_pct[49] := 0.0;
    ELSIF Zone_Integ_pct[49] > 65.0 THEN
        Zone_Integ_pct[49] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_49 := (2.20 * Zone_Err_C[49]) + Zone_Integ_pct[49] + (3.80 * Zone_DerivFilt_Cps[49]);
    IF Zone_HeaterPWM_Cmd_49 < 0.0 THEN
        Zone_HeaterPWM_Cmd_49 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_49 > 100.0 THEN
        Zone_HeaterPWM_Cmd_49 := 100.0;
    END_IF;
END_IF;

(* Zone 50: Extruder 9 Sub-Zone 2 [deg C] *)
Zone_Err_C[50] := Zone_Temp_SP_50 - Zone_Temp_FB_50;
IF (Zone_Temp_FB_50 >= (Zone_Temp_SP_50 - 2.5)) AND (Zone_Temp_FB_50 <= (Zone_Temp_SP_50 + 2.5)) THEN
    Zone_InBand[50] := TRUE;
ELSE
    Zone_InBand[50] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[50] := (0.80 * Zone_DerivFilt_Cps[50]) + (0.20 * ((Zone_Err_C[50] - Zone_ErrPrev_C[50]) / dt_s));
Zone_ErrPrev_C[50] := Zone_Err_C[50];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_50 := 0.0;
    Zone_Integ_pct[50] := 0.0;
ELSE
    IF ABS(Zone_Err_C[50]) < 25.0 THEN
        Zone_Integ_pct[50] := Zone_Integ_pct[50] + (0.025 * Zone_Err_C[50] * dt_s);
    END_IF;
    IF Zone_Integ_pct[50] < 0.0 THEN
        Zone_Integ_pct[50] := 0.0;
    ELSIF Zone_Integ_pct[50] > 65.0 THEN
        Zone_Integ_pct[50] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_50 := (2.20 * Zone_Err_C[50]) + Zone_Integ_pct[50] + (3.80 * Zone_DerivFilt_Cps[50]);
    IF Zone_HeaterPWM_Cmd_50 < 0.0 THEN
        Zone_HeaterPWM_Cmd_50 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_50 > 100.0 THEN
        Zone_HeaterPWM_Cmd_50 := 100.0;
    END_IF;
END_IF;

(* Zone 51: Extruder 9 Sub-Zone 3 [deg C] *)
Zone_Err_C[51] := Zone_Temp_SP_51 - Zone_Temp_FB_51;
IF (Zone_Temp_FB_51 >= (Zone_Temp_SP_51 - 2.5)) AND (Zone_Temp_FB_51 <= (Zone_Temp_SP_51 + 2.5)) THEN
    Zone_InBand[51] := TRUE;
ELSE
    Zone_InBand[51] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[51] := (0.80 * Zone_DerivFilt_Cps[51]) + (0.20 * ((Zone_Err_C[51] - Zone_ErrPrev_C[51]) / dt_s));
Zone_ErrPrev_C[51] := Zone_Err_C[51];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_51 := 0.0;
    Zone_Integ_pct[51] := 0.0;
ELSE
    IF ABS(Zone_Err_C[51]) < 25.0 THEN
        Zone_Integ_pct[51] := Zone_Integ_pct[51] + (0.025 * Zone_Err_C[51] * dt_s);
    END_IF;
    IF Zone_Integ_pct[51] < 0.0 THEN
        Zone_Integ_pct[51] := 0.0;
    ELSIF Zone_Integ_pct[51] > 65.0 THEN
        Zone_Integ_pct[51] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_51 := (2.20 * Zone_Err_C[51]) + Zone_Integ_pct[51] + (3.80 * Zone_DerivFilt_Cps[51]);
    IF Zone_HeaterPWM_Cmd_51 < 0.0 THEN
        Zone_HeaterPWM_Cmd_51 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_51 > 100.0 THEN
        Zone_HeaterPWM_Cmd_51 := 100.0;
    END_IF;
END_IF;

(* Zone 52: Extruder 9 Sub-Zone 4 [deg C] *)
Zone_Err_C[52] := Zone_Temp_SP_52 - Zone_Temp_FB_52;
IF (Zone_Temp_FB_52 >= (Zone_Temp_SP_52 - 2.5)) AND (Zone_Temp_FB_52 <= (Zone_Temp_SP_52 + 2.5)) THEN
    Zone_InBand[52] := TRUE;
ELSE
    Zone_InBand[52] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[52] := (0.80 * Zone_DerivFilt_Cps[52]) + (0.20 * ((Zone_Err_C[52] - Zone_ErrPrev_C[52]) / dt_s));
Zone_ErrPrev_C[52] := Zone_Err_C[52];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_52 := 0.0;
    Zone_Integ_pct[52] := 0.0;
ELSE
    IF ABS(Zone_Err_C[52]) < 25.0 THEN
        Zone_Integ_pct[52] := Zone_Integ_pct[52] + (0.025 * Zone_Err_C[52] * dt_s);
    END_IF;
    IF Zone_Integ_pct[52] < 0.0 THEN
        Zone_Integ_pct[52] := 0.0;
    ELSIF Zone_Integ_pct[52] > 65.0 THEN
        Zone_Integ_pct[52] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_52 := (2.20 * Zone_Err_C[52]) + Zone_Integ_pct[52] + (3.80 * Zone_DerivFilt_Cps[52]);
    IF Zone_HeaterPWM_Cmd_52 < 0.0 THEN
        Zone_HeaterPWM_Cmd_52 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_52 > 100.0 THEN
        Zone_HeaterPWM_Cmd_52 := 100.0;
    END_IF;
END_IF;

(* Zone 53: Extruder 9 Sub-Zone 5 [deg C] *)
Zone_Err_C[53] := Zone_Temp_SP_53 - Zone_Temp_FB_53;
IF (Zone_Temp_FB_53 >= (Zone_Temp_SP_53 - 2.5)) AND (Zone_Temp_FB_53 <= (Zone_Temp_SP_53 + 2.5)) THEN
    Zone_InBand[53] := TRUE;
ELSE
    Zone_InBand[53] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[53] := (0.80 * Zone_DerivFilt_Cps[53]) + (0.20 * ((Zone_Err_C[53] - Zone_ErrPrev_C[53]) / dt_s));
Zone_ErrPrev_C[53] := Zone_Err_C[53];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_53 := 0.0;
    Zone_Integ_pct[53] := 0.0;
ELSE
    IF ABS(Zone_Err_C[53]) < 25.0 THEN
        Zone_Integ_pct[53] := Zone_Integ_pct[53] + (0.025 * Zone_Err_C[53] * dt_s);
    END_IF;
    IF Zone_Integ_pct[53] < 0.0 THEN
        Zone_Integ_pct[53] := 0.0;
    ELSIF Zone_Integ_pct[53] > 65.0 THEN
        Zone_Integ_pct[53] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_53 := (2.20 * Zone_Err_C[53]) + Zone_Integ_pct[53] + (3.80 * Zone_DerivFilt_Cps[53]);
    IF Zone_HeaterPWM_Cmd_53 < 0.0 THEN
        Zone_HeaterPWM_Cmd_53 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_53 > 100.0 THEN
        Zone_HeaterPWM_Cmd_53 := 100.0;
    END_IF;
END_IF;

(* Zone 54: Extruder 9 Sub-Zone 6 [deg C] *)
Zone_Err_C[54] := Zone_Temp_SP_54 - Zone_Temp_FB_54;
IF (Zone_Temp_FB_54 >= (Zone_Temp_SP_54 - 2.5)) AND (Zone_Temp_FB_54 <= (Zone_Temp_SP_54 + 2.5)) THEN
    Zone_InBand[54] := TRUE;
ELSE
    Zone_InBand[54] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[54] := (0.80 * Zone_DerivFilt_Cps[54]) + (0.20 * ((Zone_Err_C[54] - Zone_ErrPrev_C[54]) / dt_s));
Zone_ErrPrev_C[54] := Zone_Err_C[54];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_54 := 0.0;
    Zone_Integ_pct[54] := 0.0;
ELSE
    IF ABS(Zone_Err_C[54]) < 25.0 THEN
        Zone_Integ_pct[54] := Zone_Integ_pct[54] + (0.025 * Zone_Err_C[54] * dt_s);
    END_IF;
    IF Zone_Integ_pct[54] < 0.0 THEN
        Zone_Integ_pct[54] := 0.0;
    ELSIF Zone_Integ_pct[54] > 65.0 THEN
        Zone_Integ_pct[54] := 65.0;
    END_IF;
    (* Apply MPC Die Thermal Trim u[5] to spiral die channels (sub-zone 6) *)
    Zone_HeaterPWM_Cmd_54 := (2.20 * (Zone_Err_C[54] + SS_u[5])) + Zone_Integ_pct[54] + (3.80 * Zone_DerivFilt_Cps[54]);
    IF Zone_HeaterPWM_Cmd_54 < 0.0 THEN
        Zone_HeaterPWM_Cmd_54 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_54 > 100.0 THEN
        Zone_HeaterPWM_Cmd_54 := 100.0;
    END_IF;
END_IF;

IF AllZones_SoakReady AND (NOT SIS_SafeStop_Active) THEN
    SoakTimer_s := MIN(600.0, SoakTimer_s + dt_s);
ELSE
    SoakTimer_s := MAX(0.0, SoakTimer_s - (2.0 * dt_s));
END_IF;

Line_ReadyForProduction := AllZones_SoakReady AND (SoakTimer_s >= 30.0) AND (NOT SIS_SafeStop_Active) AND
    (TMR_DiePress_Mode >= 1) AND (TMR_IBCPress_Mode >= 1) AND (TMR_LineSpeed_Mode >= 1) AND (TMR_BubbleDia_Mode >= 1) AND
    Ext_DriveReady_1 AND Ext_DriveReady_2 AND Ext_DriveReady_3 AND Ext_DriveReady_4 AND Ext_DriveReady_5 AND
    Ext_DriveReady_6 AND Ext_DriveReady_7 AND Ext_DriveReady_8 AND Ext_DriveReady_9;

(* --- 4.3 17-State PackML (ISA-TR88.00.02) Deterministic Finite State Machine --- *)
(* Global Safety / Abort Override Priority *)
IF SIS_SafeStop_Active OR Cmd_Abort THEN
    IF (PackML_State <> 8) AND (PackML_State <> 9) THEN
        PackML_State := 8; (* Transition immediately to ABORTING *)
    END_IF;
ELSIF Cmd_Stop AND (PackML_State <> 2) AND (PackML_State <> 7) AND (PackML_State <> 8) AND (PackML_State <> 9) AND (PackML_State <> 1) THEN
    PackML_State := 7; (* Transition to STOPPING *)
END_IF;

CASE PackML_State OF
    0: (* UNDEFINED *)
        PackML_State := 2; (* Deterministic power-up initialization to STOPPED *)

    1: (* CLEARING *)
        Line_RunningExecute := FALSE;
        IF (NOT SIS_SafeStop_Active) AND (PackML_StateTime_s >= 1.0) THEN
            PackML_State := 2; (* -> STOPPED *)
        END_IF;

    2: (* STOPPED *)
        Line_RunningExecute := FALSE;
        PackML_StartupPhase := 0;
        HaulOff_RampSpeed_mpm := 0.0;
        HaulOff_NipPress_Cmd_bar := 0.0;
        AirRing_BlowerVFD_Cmd_pct := 0.0;
        IBC_SupplyVFD_Cmd_pct := 0.0;
        IBC_ExhaustVFD_Cmd_pct := 0.0;
        Ext_RampSpeed_rpm[1] := 0.0;
        Ext_RampSpeed_rpm[2] := 0.0;
        Ext_RampSpeed_rpm[3] := 0.0;
        Ext_RampSpeed_rpm[4] := 0.0;
        Ext_RampSpeed_rpm[5] := 0.0;
        Ext_RampSpeed_rpm[6] := 0.0;
        Ext_RampSpeed_rpm[7] := 0.0;
        Ext_RampSpeed_rpm[8] := 0.0;
        Ext_RampSpeed_rpm[9] := 0.0;
        IF Cmd_Reset AND (NOT PackML_CmdReset_Prev) AND (NOT SIS_SafeStop_Active) THEN
            PackML_State := 15; (* -> RESETTING *)
        END_IF;

    15: (* RESETTING *)
        Line_RunningExecute := FALSE;
        Ext_RatioInteg_rpm[1] := 0.0;
        Ext_RatioInteg_rpm[2] := 0.0;
        Ext_RatioInteg_rpm[3] := 0.0;
        Ext_RatioInteg_rpm[4] := 0.0;
        Ext_RatioInteg_rpm[5] := 0.0;
        Ext_RatioInteg_rpm[6] := 0.0;
        Ext_RatioInteg_rpm[7] := 0.0;
        Ext_RatioInteg_rpm[8] := 0.0;
        Ext_RatioInteg_rpm[9] := 0.0;
        IF (PackML_StateTime_s >= 1.5) AND (NOT SIS_SafeStop_Active) THEN
            PackML_State := 4; (* -> IDLE *)
        END_IF;

    4: (* IDLE *)
        Line_RunningExecute := FALSE;
        PackML_StartupPhase := 0;
        (* Keep cooling blowers at gentle 15% idle purge if thermal soak active *)
        AirRing_BlowerVFD_Cmd_pct := 15.0;
        IF Cmd_Start AND (NOT PackML_CmdStart_Prev) AND Line_ReadyForProduction THEN
            PackML_State := 3; (* -> STARTING *)
        END_IF;

    3: (* STARTING — 5-Step Bubble String-Up, Nip Clamp, IBC Inflation & Synchronized Ramp *)
        Line_RunningExecute := FALSE;
        CASE PackML_StartupPhase OF
            0: (* Step 0: Die Purge Slow Screw Crawl (12% nominal speed) *)
                Ext_RampSpeed_rpm[1] := MIN(15.0, ((Target_TotalThroughput_kgh * (LayerRatio_SP_1 / 100.0) * 0.12) / (MAX(0.1, Ext_ScrewGain_kg_rev[1]) * 60.0)));
                Ext_RampSpeed_rpm[2] := MIN(15.0, ((Target_TotalThroughput_kgh * (LayerRatio_SP_2 / 100.0) * 0.12) / (MAX(0.1, Ext_ScrewGain_kg_rev[2]) * 60.0)));
                Ext_RampSpeed_rpm[3] := MIN(15.0, ((Target_TotalThroughput_kgh * (LayerRatio_SP_3 / 100.0) * 0.12) / (MAX(0.1, Ext_ScrewGain_kg_rev[3]) * 60.0)));
                Ext_RampSpeed_rpm[4] := MIN(15.0, ((Target_TotalThroughput_kgh * (LayerRatio_SP_4 / 100.0) * 0.12) / (MAX(0.1, Ext_ScrewGain_kg_rev[4]) * 60.0)));
                Ext_RampSpeed_rpm[5] := MIN(15.0, ((Target_TotalThroughput_kgh * (LayerRatio_SP_5 / 100.0) * 0.12) / (MAX(0.1, Ext_ScrewGain_kg_rev[5]) * 60.0)));
                Ext_RampSpeed_rpm[6] := MIN(15.0, ((Target_TotalThroughput_kgh * (LayerRatio_SP_6 / 100.0) * 0.12) / (MAX(0.1, Ext_ScrewGain_kg_rev[6]) * 60.0)));
                Ext_RampSpeed_rpm[7] := MIN(15.0, ((Target_TotalThroughput_kgh * (LayerRatio_SP_7 / 100.0) * 0.12) / (MAX(0.1, Ext_ScrewGain_kg_rev[7]) * 60.0)));
                Ext_RampSpeed_rpm[8] := MIN(15.0, ((Target_TotalThroughput_kgh * (LayerRatio_SP_8 / 100.0) * 0.12) / (MAX(0.1, Ext_ScrewGain_kg_rev[8]) * 60.0)));
                Ext_RampSpeed_rpm[9] := MIN(15.0, ((Target_TotalThroughput_kgh * (LayerRatio_SP_9 / 100.0) * 0.12) / (MAX(0.1, Ext_ScrewGain_kg_rev[9]) * 60.0)));
                AirRing_BlowerVFD_Cmd_pct := 25.0;
                PackML_SubStepTmr_s := PackML_SubStepTmr_s + dt_s;
                IF (PackML_SubStepTmr_s >= 4.0) AND (Voted_DiePress_bar >= 35.0) THEN
                    PackML_StartupPhase := 1;
                    PackML_SubStepTmr_s := 0.0;
                END_IF;
            1: (* Step 1: Draw Film Sock Through Collapsing Frame at 8 m/min Crawl *)
                HaulOff_RampSpeed_mpm := 8.0;
                HaulOff_NipPress_Cmd_bar := 1.5;
                PackML_SubStepTmr_s := PackML_SubStepTmr_s + dt_s;
                IF (PackML_SubStepTmr_s >= 3.0) AND (Voted_LineSpeed_mpm >= 6.0) THEN
                    PackML_StartupPhase := 2;
                    PackML_SubStepTmr_s := 0.0;
                END_IF;
            2: (* Step 2: Clamp Primary Nip Rolls & Inflate IBC Bubble to Target Layflat *)
                HaulOff_NipPress_Cmd_bar := 4.2;
                IBC_SupplyVFD_Cmd_pct := 48.0;
                IBC_ExhaustVFD_Cmd_pct := 22.0;
                AirRing_BlowerVFD_Cmd_pct := 45.0;
                PackML_SubStepTmr_s := PackML_SubStepTmr_s + dt_s;
                IF (PackML_SubStepTmr_s >= 4.0) AND (Voted_IBCPress_Pa >= (0.65 * Target_IBC_Pressure_Pa)) THEN
                    PackML_StartupPhase := 3;
                    PackML_SubStepTmr_s := 0.0;
                END_IF;
            3: (* Step 3: Stabilize Frost-Line & Ramp Line to 60% Intermediate Speed *)
                HaulOff_RampSpeed_mpm := MIN(0.60 * Target_LineSpeed_mpm, HaulOff_RampSpeed_mpm + (3.5 * dt_s));
                Ext_RampSpeed_rpm[1] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_1 / 100.0) * 0.60) / (MAX(0.1, Ext_ScrewGain_kg_rev[1]) * 60.0));
                Ext_RampSpeed_rpm[2] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_2 / 100.0) * 0.60) / (MAX(0.1, Ext_ScrewGain_kg_rev[2]) * 60.0));
                Ext_RampSpeed_rpm[3] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_3 / 100.0) * 0.60) / (MAX(0.1, Ext_ScrewGain_kg_rev[3]) * 60.0));
                Ext_RampSpeed_rpm[4] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_4 / 100.0) * 0.60) / (MAX(0.1, Ext_ScrewGain_kg_rev[4]) * 60.0));
                Ext_RampSpeed_rpm[5] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_5 / 100.0) * 0.60) / (MAX(0.1, Ext_ScrewGain_kg_rev[5]) * 60.0));
                Ext_RampSpeed_rpm[6] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_6 / 100.0) * 0.60) / (MAX(0.1, Ext_ScrewGain_kg_rev[6]) * 60.0));
                Ext_RampSpeed_rpm[7] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_7 / 100.0) * 0.60) / (MAX(0.1, Ext_ScrewGain_kg_rev[7]) * 60.0));
                Ext_RampSpeed_rpm[8] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_8 / 100.0) * 0.60) / (MAX(0.1, Ext_ScrewGain_kg_rev[8]) * 60.0));
                Ext_RampSpeed_rpm[9] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_9 / 100.0) * 0.60) / (MAX(0.1, Ext_ScrewGain_kg_rev[9]) * 60.0));
                AirRing_BlowerVFD_Cmd_pct := 65.0;
                IF ABS(HaulOff_RampSpeed_mpm - (0.60 * Target_LineSpeed_mpm)) < 1.0 THEN
                    PackML_StartupPhase := 4;
                    PackML_SubStepTmr_s := 0.0;
                END_IF;
            4: (* Step 4: Final Synchronized Ramp to 100% Production Recipe *)
                HaulOff_RampSpeed_mpm := MIN(Target_LineSpeed_mpm, HaulOff_RampSpeed_mpm + (4.0 * dt_s));
                Ext_RampSpeed_rpm[1] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_1 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[1]) * 60.0));
                Ext_RampSpeed_rpm[2] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_2 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[2]) * 60.0));
                Ext_RampSpeed_rpm[3] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_3 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[3]) * 60.0));
                Ext_RampSpeed_rpm[4] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_4 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[4]) * 60.0));
                Ext_RampSpeed_rpm[5] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_5 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[5]) * 60.0));
                Ext_RampSpeed_rpm[6] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_6 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[6]) * 60.0));
                Ext_RampSpeed_rpm[7] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_7 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[7]) * 60.0));
                Ext_RampSpeed_rpm[8] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_8 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[8]) * 60.0));
                Ext_RampSpeed_rpm[9] := ((Target_TotalThroughput_kgh * (LayerRatio_SP_9 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[9]) * 60.0));
                AirRing_BlowerVFD_Cmd_pct := 75.0;
                IF ABS(HaulOff_RampSpeed_mpm - Target_LineSpeed_mpm) < 0.8 THEN
                    PackML_StartupPhase := 5;
                    PackML_State := 6; (* -> EXECUTE *)
                END_IF;
        ELSE
            PackML_StartupPhase := 0;
        END_CASE;

    6: (* EXECUTE — Full Closed-Loop 9-Layer Production, MPC, IBC & 2-Sigma Gauge Control *)
        Line_RunningExecute := TRUE;
        IF Cmd_Hold THEN
            PackML_State := 10; (* -> HOLDING *)
        ELSIF Cmd_Suspend THEN
            PackML_State := 13; (* -> SUSPENDING *)
        ELSIF Cmd_Complete THEN
            PackML_State := 16; (* -> COMPLETING *)
        END_IF;

    10: (* HOLDING — Controlled Slowdown to Safe 25% Thermal Purge Rate *)
        Line_RunningExecute := FALSE;
        HaulOff_RampSpeed_mpm := MAX(0.25 * Target_LineSpeed_mpm, HaulOff_RampSpeed_mpm - (5.0 * dt_s));
        Ext_RampSpeed_rpm[1] := MAX(0.25 * ((Target_TotalThroughput_kgh * (LayerRatio_SP_1 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[1]) * 60.0)), Ext_RampSpeed_rpm[1] - (4.0 * dt_s));
        Ext_RampSpeed_rpm[2] := MAX(0.25 * ((Target_TotalThroughput_kgh * (LayerRatio_SP_2 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[2]) * 60.0)), Ext_RampSpeed_rpm[2] - (4.0 * dt_s));
        Ext_RampSpeed_rpm[3] := MAX(0.25 * ((Target_TotalThroughput_kgh * (LayerRatio_SP_3 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[3]) * 60.0)), Ext_RampSpeed_rpm[3] - (4.0 * dt_s));
        Ext_RampSpeed_rpm[4] := MAX(0.25 * ((Target_TotalThroughput_kgh * (LayerRatio_SP_4 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[4]) * 60.0)), Ext_RampSpeed_rpm[4] - (4.0 * dt_s));
        Ext_RampSpeed_rpm[5] := MAX(0.25 * ((Target_TotalThroughput_kgh * (LayerRatio_SP_5 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[5]) * 60.0)), Ext_RampSpeed_rpm[5] - (4.0 * dt_s));
        Ext_RampSpeed_rpm[6] := MAX(0.25 * ((Target_TotalThroughput_kgh * (LayerRatio_SP_6 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[6]) * 60.0)), Ext_RampSpeed_rpm[6] - (4.0 * dt_s));
        Ext_RampSpeed_rpm[7] := MAX(0.25 * ((Target_TotalThroughput_kgh * (LayerRatio_SP_7 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[7]) * 60.0)), Ext_RampSpeed_rpm[7] - (4.0 * dt_s));
        Ext_RampSpeed_rpm[8] := MAX(0.25 * ((Target_TotalThroughput_kgh * (LayerRatio_SP_8 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[8]) * 60.0)), Ext_RampSpeed_rpm[8] - (4.0 * dt_s));
        Ext_RampSpeed_rpm[9] := MAX(0.25 * ((Target_TotalThroughput_kgh * (LayerRatio_SP_9 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[9]) * 60.0)), Ext_RampSpeed_rpm[9] - (4.0 * dt_s));
        IF ABS(HaulOff_RampSpeed_mpm - (0.25 * Target_LineSpeed_mpm)) < 0.5 THEN
            PackML_State := 11; (* -> HELD *)
        END_IF;

    11: (* HELD *)
        Line_RunningExecute := FALSE;
        IF Cmd_Unhold AND Line_ReadyForProduction THEN
            PackML_State := 12; (* -> UNHOLDING *)
        END_IF;

    12: (* UNHOLDING *)
        Line_RunningExecute := FALSE;
        HaulOff_RampSpeed_mpm := MIN(Target_LineSpeed_mpm, HaulOff_RampSpeed_mpm + (4.5 * dt_s));
        Ext_RampSpeed_rpm[1] := MIN(((Target_TotalThroughput_kgh * (LayerRatio_SP_1 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[1]) * 60.0)), Ext_RampSpeed_rpm[1] + (4.0 * dt_s));
        Ext_RampSpeed_rpm[2] := MIN(((Target_TotalThroughput_kgh * (LayerRatio_SP_2 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[2]) * 60.0)), Ext_RampSpeed_rpm[2] + (4.0 * dt_s));
        Ext_RampSpeed_rpm[3] := MIN(((Target_TotalThroughput_kgh * (LayerRatio_SP_3 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[3]) * 60.0)), Ext_RampSpeed_rpm[3] + (4.0 * dt_s));
        Ext_RampSpeed_rpm[4] := MIN(((Target_TotalThroughput_kgh * (LayerRatio_SP_4 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[4]) * 60.0)), Ext_RampSpeed_rpm[4] + (4.0 * dt_s));
        Ext_RampSpeed_rpm[5] := MIN(((Target_TotalThroughput_kgh * (LayerRatio_SP_5 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[5]) * 60.0)), Ext_RampSpeed_rpm[5] + (4.0 * dt_s));
        Ext_RampSpeed_rpm[6] := MIN(((Target_TotalThroughput_kgh * (LayerRatio_SP_6 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[6]) * 60.0)), Ext_RampSpeed_rpm[6] + (4.0 * dt_s));
        Ext_RampSpeed_rpm[7] := MIN(((Target_TotalThroughput_kgh * (LayerRatio_SP_7 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[7]) * 60.0)), Ext_RampSpeed_rpm[7] + (4.0 * dt_s));
        Ext_RampSpeed_rpm[8] := MIN(((Target_TotalThroughput_kgh * (LayerRatio_SP_8 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[8]) * 60.0)), Ext_RampSpeed_rpm[8] + (4.0 * dt_s));
        Ext_RampSpeed_rpm[9] := MIN(((Target_TotalThroughput_kgh * (LayerRatio_SP_9 / 100.0)) / (MAX(0.1, Ext_ScrewGain_kg_rev[9]) * 60.0)), Ext_RampSpeed_rpm[9] + (4.0 * dt_s));
        IF ABS(HaulOff_RampSpeed_mpm - Target_LineSpeed_mpm) < 0.5 THEN
            PackML_State := 6; (* -> EXECUTE *)
        END_IF;

    13: (* SUSPENDING — Turret Winder Splice / Downstream Bottleneck Standby *)
        Line_RunningExecute := FALSE;
        HaulOff_RampSpeed_mpm := MAX(0.35 * Target_LineSpeed_mpm, HaulOff_RampSpeed_mpm - (4.0 * dt_s));
        IF ABS(HaulOff_RampSpeed_mpm - (0.35 * Target_LineSpeed_mpm)) < 0.5 THEN
            PackML_State := 5; (* -> SUSPENDED *)
        END_IF;

    5: (* SUSPENDED *)
        Line_RunningExecute := FALSE;
        IF Cmd_Unsuspend AND Line_ReadyForProduction THEN
            PackML_State := 14; (* -> UNSUSPENDING *)
        END_IF;

    14: (* UNSUSPENDING *)
        Line_RunningExecute := FALSE;
        HaulOff_RampSpeed_mpm := MIN(Target_LineSpeed_mpm, HaulOff_RampSpeed_mpm + (4.0 * dt_s));
        IF ABS(HaulOff_RampSpeed_mpm - Target_LineSpeed_mpm) < 0.5 THEN
            PackML_State := 6; (* -> EXECUTE *)
        END_IF;

    16: (* COMPLETING *)
        Line_RunningExecute := FALSE;
        HaulOff_RampSpeed_mpm := MAX(0.0, HaulOff_RampSpeed_mpm - (6.0 * dt_s));
        Ext_RampSpeed_rpm[1] := MAX(0.0, Ext_RampSpeed_rpm[1] - (5.0 * dt_s));
        Ext_RampSpeed_rpm[2] := MAX(0.0, Ext_RampSpeed_rpm[2] - (5.0 * dt_s));
        Ext_RampSpeed_rpm[3] := MAX(0.0, Ext_RampSpeed_rpm[3] - (5.0 * dt_s));
        Ext_RampSpeed_rpm[4] := MAX(0.0, Ext_RampSpeed_rpm[4] - (5.0 * dt_s));
        Ext_RampSpeed_rpm[5] := MAX(0.0, Ext_RampSpeed_rpm[5] - (5.0 * dt_s));
        Ext_RampSpeed_rpm[6] := MAX(0.0, Ext_RampSpeed_rpm[6] - (5.0 * dt_s));
        Ext_RampSpeed_rpm[7] := MAX(0.0, Ext_RampSpeed_rpm[7] - (5.0 * dt_s));
        Ext_RampSpeed_rpm[8] := MAX(0.0, Ext_RampSpeed_rpm[8] - (5.0 * dt_s));
        Ext_RampSpeed_rpm[9] := MAX(0.0, Ext_RampSpeed_rpm[9] - (5.0 * dt_s));
        IF HaulOff_RampSpeed_mpm <= 0.1 THEN
            PackML_State := 17; (* -> COMPLETE *)
        END_IF;

    17: (* COMPLETE *)
        Line_RunningExecute := FALSE;
        IF Cmd_Reset AND (NOT PackML_CmdReset_Prev) THEN
            PackML_State := 15; (* -> RESETTING *)
        END_IF;

    7: (* STOPPING — Controlled Coordinated Line Ramp-Down & IBC Deflation *)
        Line_RunningExecute := FALSE;
        HaulOff_RampSpeed_mpm := MAX(0.0, HaulOff_RampSpeed_mpm - (7.5 * dt_s));
        Ext_RampSpeed_rpm[1] := MAX(0.0, Ext_RampSpeed_rpm[1] - (6.5 * dt_s));
        Ext_RampSpeed_rpm[2] := MAX(0.0, Ext_RampSpeed_rpm[2] - (6.5 * dt_s));
        Ext_RampSpeed_rpm[3] := MAX(0.0, Ext_RampSpeed_rpm[3] - (6.5 * dt_s));
        Ext_RampSpeed_rpm[4] := MAX(0.0, Ext_RampSpeed_rpm[4] - (6.5 * dt_s));
        Ext_RampSpeed_rpm[5] := MAX(0.0, Ext_RampSpeed_rpm[5] - (6.5 * dt_s));
        Ext_RampSpeed_rpm[6] := MAX(0.0, Ext_RampSpeed_rpm[6] - (6.5 * dt_s));
        Ext_RampSpeed_rpm[7] := MAX(0.0, Ext_RampSpeed_rpm[7] - (6.5 * dt_s));
        Ext_RampSpeed_rpm[8] := MAX(0.0, Ext_RampSpeed_rpm[8] - (6.5 * dt_s));
        Ext_RampSpeed_rpm[9] := MAX(0.0, Ext_RampSpeed_rpm[9] - (6.5 * dt_s));
        IBC_SupplyVFD_Cmd_pct := MAX(0.0, IBC_SupplyVFD_Cmd_pct - (15.0 * dt_s));
        IBC_ExhaustVFD_Cmd_pct := MAX(0.0, IBC_ExhaustVFD_Cmd_pct - (10.0 * dt_s));
        AirRing_BlowerVFD_Cmd_pct := MAX(0.0, AirRing_BlowerVFD_Cmd_pct - (12.0 * dt_s));
        IF (HaulOff_RampSpeed_mpm <= 0.1) AND (Ext_RampSpeed_rpm[1] <= 0.1) AND (Ext_RampSpeed_rpm[5] <= 0.1) THEN
            PackML_State := 2; (* -> STOPPED *)
        END_IF;

    8: (* ABORTING — Immediate Drive Safe Torque Off & Emergency Heater Cutoff *)
        Line_RunningExecute := FALSE;
        HaulOff_RampSpeed_mpm := 0.0;
        HaulOff_NipPress_Cmd_bar := 0.0;
        IBC_SupplyVFD_Cmd_pct := 0.0;
        IBC_ExhaustVFD_Cmd_pct := 0.0;
        AirRing_BlowerVFD_Cmd_pct := 0.0;
        Ext_RampSpeed_rpm[1] := 0.0;
        Ext_RampSpeed_rpm[2] := 0.0;
        Ext_RampSpeed_rpm[3] := 0.0;
        Ext_RampSpeed_rpm[4] := 0.0;
        Ext_RampSpeed_rpm[5] := 0.0;
        Ext_RampSpeed_rpm[6] := 0.0;
        Ext_RampSpeed_rpm[7] := 0.0;
        Ext_RampSpeed_rpm[8] := 0.0;
        Ext_RampSpeed_rpm[9] := 0.0;
        IF PackML_StateTime_s >= 0.5 THEN
            PackML_State := 9; (* -> ABORTED *)
        END_IF;

    9: (* ABORTED *)
        Line_RunningExecute := FALSE;
        IF Cmd_Clear AND (NOT SIS_SafeStop_Active) THEN
            PackML_State := 1; (* -> CLEARING *)
        END_IF;
ELSE
    PackML_State := 8;
END_CASE;

PackML_CmdStart_Prev := Cmd_Start;
PackML_CmdReset_Prev := Cmd_Reset;

(* --- 4.4 Nine-Extruder Gravimetric Ratio Synchronization & MPC Supervisory Trim Dispatch --- *)
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    (* Extruder 1 Gravimetric Mass Setpoint [kg/h] & Ratio PI Trim *)
    Grav_MassFlow_SP_1 := (Target_TotalThroughput_kgh + (SS_u[1] * 12.0)) * (LayerRatio_SP_1 / 100.0);
    IF NOT Grav_RefillActive_1 THEN
        Ext_RatioInteg_rpm[1] := Ext_RatioInteg_rpm[1] + (0.045 * (Grav_MassFlow_SP_1 - Spiral_LayerMassEst_kgh[1]) * dt_s);
    END_IF;
    IF Ext_RatioInteg_rpm[1] < -15.0 THEN
        Ext_RatioInteg_rpm[1] := -15.0;
    ELSIF Ext_RatioInteg_rpm[1] > 15.0 THEN
        Ext_RatioInteg_rpm[1] := 15.0;
    END_IF;
    Ext_ScrewSpeed_Cmd_1 := (Grav_MassFlow_SP_1 / (MAX(0.1, Ext_ScrewGain_kg_rev[1]) * 60.0)) + Ext_RatioInteg_rpm[1] + (SS_u[1] * (LayerRatio_SP_1 / 100.0));
    IF Ext_ScrewSpeed_Cmd_1 < 0.0 THEN
        Ext_ScrewSpeed_Cmd_1 := 0.0;
    ELSIF Ext_ScrewSpeed_Cmd_1 > 140.0 THEN
        Ext_ScrewSpeed_Cmd_1 := 140.0;
    END_IF;

    (* Extruder 2 Gravimetric Mass Setpoint [kg/h] & Ratio PI Trim *)
    Grav_MassFlow_SP_2 := (Target_TotalThroughput_kgh + (SS_u[1] * 12.0)) * (LayerRatio_SP_2 / 100.0);
    IF NOT Grav_RefillActive_2 THEN
        Ext_RatioInteg_rpm[2] := Ext_RatioInteg_rpm[2] + (0.045 * (Grav_MassFlow_SP_2 - Spiral_LayerMassEst_kgh[2]) * dt_s);
    END_IF;
    IF Ext_RatioInteg_rpm[2] < -15.0 THEN
        Ext_RatioInteg_rpm[2] := -15.0;
    ELSIF Ext_RatioInteg_rpm[2] > 15.0 THEN
        Ext_RatioInteg_rpm[2] := 15.0;
    END_IF;
    Ext_ScrewSpeed_Cmd_2 := (Grav_MassFlow_SP_2 / (MAX(0.1, Ext_ScrewGain_kg_rev[2]) * 60.0)) + Ext_RatioInteg_rpm[2] + (SS_u[1] * (LayerRatio_SP_2 / 100.0));
    IF Ext_ScrewSpeed_Cmd_2 < 0.0 THEN
        Ext_ScrewSpeed_Cmd_2 := 0.0;
    ELSIF Ext_ScrewSpeed_Cmd_2 > 140.0 THEN
        Ext_ScrewSpeed_Cmd_2 := 140.0;
    END_IF;

    (* Extruder 3 Gravimetric Mass Setpoint [kg/h] & Ratio PI Trim *)
    Grav_MassFlow_SP_3 := (Target_TotalThroughput_kgh + (SS_u[1] * 12.0)) * (LayerRatio_SP_3 / 100.0);
    IF NOT Grav_RefillActive_3 THEN
        Ext_RatioInteg_rpm[3] := Ext_RatioInteg_rpm[3] + (0.045 * (Grav_MassFlow_SP_3 - Spiral_LayerMassEst_kgh[3]) * dt_s);
    END_IF;
    IF Ext_RatioInteg_rpm[3] < -15.0 THEN
        Ext_RatioInteg_rpm[3] := -15.0;
    ELSIF Ext_RatioInteg_rpm[3] > 15.0 THEN
        Ext_RatioInteg_rpm[3] := 15.0;
    END_IF;
    Ext_ScrewSpeed_Cmd_3 := (Grav_MassFlow_SP_3 / (MAX(0.1, Ext_ScrewGain_kg_rev[3]) * 60.0)) + Ext_RatioInteg_rpm[3] + (SS_u[1] * (LayerRatio_SP_3 / 100.0));
    IF Ext_ScrewSpeed_Cmd_3 < 0.0 THEN
        Ext_ScrewSpeed_Cmd_3 := 0.0;
    ELSIF Ext_ScrewSpeed_Cmd_3 > 140.0 THEN
        Ext_ScrewSpeed_Cmd_3 := 140.0;
    END_IF;

    (* Extruder 4 Gravimetric Mass Setpoint [kg/h] & Ratio PI Trim *)
    Grav_MassFlow_SP_4 := (Target_TotalThroughput_kgh + (SS_u[1] * 12.0)) * (LayerRatio_SP_4 / 100.0);
    IF NOT Grav_RefillActive_4 THEN
        Ext_RatioInteg_rpm[4] := Ext_RatioInteg_rpm[4] + (0.045 * (Grav_MassFlow_SP_4 - Spiral_LayerMassEst_kgh[4]) * dt_s);
    END_IF;
    IF Ext_RatioInteg_rpm[4] < -15.0 THEN
        Ext_RatioInteg_rpm[4] := -15.0;
    ELSIF Ext_RatioInteg_rpm[4] > 15.0 THEN
        Ext_RatioInteg_rpm[4] := 15.0;
    END_IF;
    Ext_ScrewSpeed_Cmd_4 := (Grav_MassFlow_SP_4 / (MAX(0.1, Ext_ScrewGain_kg_rev[4]) * 60.0)) + Ext_RatioInteg_rpm[4] + (SS_u[1] * (LayerRatio_SP_4 / 100.0));
    IF Ext_ScrewSpeed_Cmd_4 < 0.0 THEN
        Ext_ScrewSpeed_Cmd_4 := 0.0;
    ELSIF Ext_ScrewSpeed_Cmd_4 > 140.0 THEN
        Ext_ScrewSpeed_Cmd_4 := 140.0;
    END_IF;

    (* Extruder 5 Gravimetric Mass Setpoint [kg/h] & Ratio PI Trim *)
    Grav_MassFlow_SP_5 := (Target_TotalThroughput_kgh + (SS_u[1] * 12.0)) * (LayerRatio_SP_5 / 100.0);
    IF NOT Grav_RefillActive_5 THEN
        Ext_RatioInteg_rpm[5] := Ext_RatioInteg_rpm[5] + (0.045 * (Grav_MassFlow_SP_5 - Spiral_LayerMassEst_kgh[5]) * dt_s);
    END_IF;
    IF Ext_RatioInteg_rpm[5] < -15.0 THEN
        Ext_RatioInteg_rpm[5] := -15.0;
    ELSIF Ext_RatioInteg_rpm[5] > 15.0 THEN
        Ext_RatioInteg_rpm[5] := 15.0;
    END_IF;
    Ext_ScrewSpeed_Cmd_5 := (Grav_MassFlow_SP_5 / (MAX(0.1, Ext_ScrewGain_kg_rev[5]) * 60.0)) + Ext_RatioInteg_rpm[5] + (SS_u[1] * (LayerRatio_SP_5 / 100.0));
    IF Ext_ScrewSpeed_Cmd_5 < 0.0 THEN
        Ext_ScrewSpeed_Cmd_5 := 0.0;
    ELSIF Ext_ScrewSpeed_Cmd_5 > 140.0 THEN
        Ext_ScrewSpeed_Cmd_5 := 140.0;
    END_IF;

    (* Extruder 6 Gravimetric Mass Setpoint [kg/h] & Ratio PI Trim *)
    Grav_MassFlow_SP_6 := (Target_TotalThroughput_kgh + (SS_u[1] * 12.0)) * (LayerRatio_SP_6 / 100.0);
    IF NOT Grav_RefillActive_6 THEN
        Ext_RatioInteg_rpm[6] := Ext_RatioInteg_rpm[6] + (0.045 * (Grav_MassFlow_SP_6 - Spiral_LayerMassEst_kgh[6]) * dt_s);
    END_IF;
    IF Ext_RatioInteg_rpm[6] < -15.0 THEN
        Ext_RatioInteg_rpm[6] := -15.0;
    ELSIF Ext_RatioInteg_rpm[6] > 15.0 THEN
        Ext_RatioInteg_rpm[6] := 15.0;
    END_IF;
    Ext_ScrewSpeed_Cmd_6 := (Grav_MassFlow_SP_6 / (MAX(0.1, Ext_ScrewGain_kg_rev[6]) * 60.0)) + Ext_RatioInteg_rpm[6] + (SS_u[1] * (LayerRatio_SP_6 / 100.0));
    IF Ext_ScrewSpeed_Cmd_6 < 0.0 THEN
        Ext_ScrewSpeed_Cmd_6 := 0.0;
    ELSIF Ext_ScrewSpeed_Cmd_6 > 140.0 THEN
        Ext_ScrewSpeed_Cmd_6 := 140.0;
    END_IF;

    (* Extruder 7 Gravimetric Mass Setpoint [kg/h] & Ratio PI Trim *)
    Grav_MassFlow_SP_7 := (Target_TotalThroughput_kgh + (SS_u[1] * 12.0)) * (LayerRatio_SP_7 / 100.0);
    IF NOT Grav_RefillActive_7 THEN
        Ext_RatioInteg_rpm[7] := Ext_RatioInteg_rpm[7] + (0.045 * (Grav_MassFlow_SP_7 - Spiral_LayerMassEst_kgh[7]) * dt_s);
    END_IF;
    IF Ext_RatioInteg_rpm[7] < -15.0 THEN
        Ext_RatioInteg_rpm[7] := -15.0;
    ELSIF Ext_RatioInteg_rpm[7] > 15.0 THEN
        Ext_RatioInteg_rpm[7] := 15.0;
    END_IF;
    Ext_ScrewSpeed_Cmd_7 := (Grav_MassFlow_SP_7 / (MAX(0.1, Ext_ScrewGain_kg_rev[7]) * 60.0)) + Ext_RatioInteg_rpm[7] + (SS_u[1] * (LayerRatio_SP_7 / 100.0));
    IF Ext_ScrewSpeed_Cmd_7 < 0.0 THEN
        Ext_ScrewSpeed_Cmd_7 := 0.0;
    ELSIF Ext_ScrewSpeed_Cmd_7 > 140.0 THEN
        Ext_ScrewSpeed_Cmd_7 := 140.0;
    END_IF;

    (* Extruder 8 Gravimetric Mass Setpoint [kg/h] & Ratio PI Trim *)
    Grav_MassFlow_SP_8 := (Target_TotalThroughput_kgh + (SS_u[1] * 12.0)) * (LayerRatio_SP_8 / 100.0);
    IF NOT Grav_RefillActive_8 THEN
        Ext_RatioInteg_rpm[8] := Ext_RatioInteg_rpm[8] + (0.045 * (Grav_MassFlow_SP_8 - Spiral_LayerMassEst_kgh[8]) * dt_s);
    END_IF;
    IF Ext_RatioInteg_rpm[8] < -15.0 THEN
        Ext_RatioInteg_rpm[8] := -15.0;
    ELSIF Ext_RatioInteg_rpm[8] > 15.0 THEN
        Ext_RatioInteg_rpm[8] := 15.0;
    END_IF;
    Ext_ScrewSpeed_Cmd_8 := (Grav_MassFlow_SP_8 / (MAX(0.1, Ext_ScrewGain_kg_rev[8]) * 60.0)) + Ext_RatioInteg_rpm[8] + (SS_u[1] * (LayerRatio_SP_8 / 100.0));
    IF Ext_ScrewSpeed_Cmd_8 < 0.0 THEN
        Ext_ScrewSpeed_Cmd_8 := 0.0;
    ELSIF Ext_ScrewSpeed_Cmd_8 > 140.0 THEN
        Ext_ScrewSpeed_Cmd_8 := 140.0;
    END_IF;

    (* Extruder 9 Gravimetric Mass Setpoint [kg/h] & Ratio PI Trim *)
    Grav_MassFlow_SP_9 := (Target_TotalThroughput_kgh + (SS_u[1] * 12.0)) * (LayerRatio_SP_9 / 100.0);
    IF NOT Grav_RefillActive_9 THEN
        Ext_RatioInteg_rpm[9] := Ext_RatioInteg_rpm[9] + (0.045 * (Grav_MassFlow_SP_9 - Spiral_LayerMassEst_kgh[9]) * dt_s);
    END_IF;
    IF Ext_RatioInteg_rpm[9] < -15.0 THEN
        Ext_RatioInteg_rpm[9] := -15.0;
    ELSIF Ext_RatioInteg_rpm[9] > 15.0 THEN
        Ext_RatioInteg_rpm[9] := 15.0;
    END_IF;
    Ext_ScrewSpeed_Cmd_9 := (Grav_MassFlow_SP_9 / (MAX(0.1, Ext_ScrewGain_kg_rev[9]) * 60.0)) + Ext_RatioInteg_rpm[9] + (SS_u[1] * (LayerRatio_SP_9 / 100.0));
    IF Ext_ScrewSpeed_Cmd_9 < 0.0 THEN
        Ext_ScrewSpeed_Cmd_9 := 0.0;
    ELSIF Ext_ScrewSpeed_Cmd_9 > 140.0 THEN
        Ext_ScrewSpeed_Cmd_9 := 140.0;
    END_IF;

    (* IBC Supply/Exhaust Differential Blower Control with Closed-Loop Diameter & Pressure Cascade *)
    IF Cmd_IBC_ClosedLoop_Enable THEN
        IBC_SupplyVFD_Cmd_pct := 55.0 + (0.35 * (Target_IBC_Pressure_Pa - Voted_IBCPress_Pa)) + (0.80 * SS_u[2]);
        IBC_ExhaustVFD_Cmd_pct := 50.0 - (0.30 * (Target_IBC_Pressure_Pa - Voted_IBCPress_Pa)) - (0.65 * SS_u[2]);
    ELSE
        IBC_SupplyVFD_Cmd_pct := 52.0;
        IBC_ExhaustVFD_Cmd_pct := 50.0;
    END_IF;
    IBC_SupplyVFD_Cmd_pct := MIN(100.0, MAX(15.0, IBC_SupplyVFD_Cmd_pct));
    IBC_ExhaustVFD_Cmd_pct := MIN(100.0, MAX(15.0, IBC_ExhaustVFD_Cmd_pct));

    (* Dual-Lip External Air Ring Blower & Upper Lip Gap Control *)
    AirRing_BlowerVFD_Cmd_pct := MIN(100.0, MAX(20.0, 75.0 + SS_u[3] + (0.08 * (AirRing_FrostLine_FB_mm - Target_FrostLine_mm))));
    AirRing_UpperLipGap_Cmd_mm := MIN(28.0, MAX(6.0, 14.0 - (0.015 * (AirRing_PlenumPress_FB_Pa - 1850.0))));

    (* Primary Haul-Off Line Velocity & Nip Pneumatic Force *)
    HaulOff_LineSpeed_Cmd_mpm := MIN(160.0, MAX(0.0, Target_LineSpeed_mpm + SS_u[4]));
    HaulOff_NipPress_Cmd_bar := MIN(7.5, MAX(1.0, (Target_NipForce_N + SS_u[6]) / 900.0));

    (* 360-deg Reversing Oscillating Haul-Off Motion Trajectory with Sinusoidal Turnaround Dwell *)
    IF Cmd_Oscillation_Enable THEN
        IF (HaulOff_OscDir > 0) AND (HaulOff_OscAngle_FB_deg >= Target_OscAngleMax_deg) THEN
            HaulOff_OscDwellTmr_s := HaulOff_OscDwellTmr_s + dt_s;
            HaulOff_OscVel_Cmd_dps := 0.0;
            IF HaulOff_OscDwellTmr_s >= 1.5 THEN
                HaulOff_OscDir := -1;
                HaulOff_OscDwellTmr_s := 0.0;
            END_IF;
        ELSIF (HaulOff_OscDir < 0) AND (HaulOff_OscAngle_FB_deg <= (-Target_OscAngleMax_deg)) THEN
            HaulOff_OscDwellTmr_s := HaulOff_OscDwellTmr_s + dt_s;
            HaulOff_OscVel_Cmd_dps := 0.0;
            IF HaulOff_OscDwellTmr_s >= 1.5 THEN
                HaulOff_OscDir := 1;
                HaulOff_OscDwellTmr_s := 0.0;
            END_IF;
        ELSE
            (* Smooth cosine deceleration within 15 deg of turnaround end-stops *)
            IF (Target_OscAngleMax_deg - ABS(HaulOff_OscAngle_FB_deg)) < 15.0 THEN
                HaulOff_OscVel_Cmd_dps := INT_TO_REAL(HaulOff_OscDir) * Target_OscSpeed_dps * MAX(0.20, (Target_OscAngleMax_deg - ABS(HaulOff_OscAngle_FB_deg)) / 15.0);
            ELSE
                HaulOff_OscVel_Cmd_dps := INT_TO_REAL(HaulOff_OscDir) * Target_OscSpeed_dps;
            END_IF;
        END_IF;
    ELSE
        HaulOff_OscVel_Cmd_dps := 0.0;
    END_IF;
ELSE
    (* Non-EXECUTE States Follow PackML Ramp Profiles *)
    Ext_ScrewSpeed_Cmd_1 := Ext_RampSpeed_rpm[1];
    Grav_MassFlow_SP_1 := Ext_RampSpeed_rpm[1] * Ext_ScrewGain_kg_rev[1] * 60.0;
    Ext_ScrewSpeed_Cmd_2 := Ext_RampSpeed_rpm[2];
    Grav_MassFlow_SP_2 := Ext_RampSpeed_rpm[2] * Ext_ScrewGain_kg_rev[2] * 60.0;
    Ext_ScrewSpeed_Cmd_3 := Ext_RampSpeed_rpm[3];
    Grav_MassFlow_SP_3 := Ext_RampSpeed_rpm[3] * Ext_ScrewGain_kg_rev[3] * 60.0;
    Ext_ScrewSpeed_Cmd_4 := Ext_RampSpeed_rpm[4];
    Grav_MassFlow_SP_4 := Ext_RampSpeed_rpm[4] * Ext_ScrewGain_kg_rev[4] * 60.0;
    Ext_ScrewSpeed_Cmd_5 := Ext_RampSpeed_rpm[5];
    Grav_MassFlow_SP_5 := Ext_RampSpeed_rpm[5] * Ext_ScrewGain_kg_rev[5] * 60.0;
    Ext_ScrewSpeed_Cmd_6 := Ext_RampSpeed_rpm[6];
    Grav_MassFlow_SP_6 := Ext_RampSpeed_rpm[6] * Ext_ScrewGain_kg_rev[6] * 60.0;
    Ext_ScrewSpeed_Cmd_7 := Ext_RampSpeed_rpm[7];
    Grav_MassFlow_SP_7 := Ext_RampSpeed_rpm[7] * Ext_ScrewGain_kg_rev[7] * 60.0;
    Ext_ScrewSpeed_Cmd_8 := Ext_RampSpeed_rpm[8];
    Grav_MassFlow_SP_8 := Ext_RampSpeed_rpm[8] * Ext_ScrewGain_kg_rev[8] * 60.0;
    Ext_ScrewSpeed_Cmd_9 := Ext_RampSpeed_rpm[9];
    Grav_MassFlow_SP_9 := Ext_RampSpeed_rpm[9] * Ext_ScrewGain_kg_rev[9] * 60.0;
    HaulOff_LineSpeed_Cmd_mpm := HaulOff_RampSpeed_mpm;
    HaulOff_OscVel_Cmd_dps := 0.0;
END_IF;

(* =================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS, DEBOUNCE & ESCALATION    *)
(* =================================================================================================== *)

(* --- 5.1 Operator Acknowledge-All & 30-Minute ISA-18.2 Alarm Shelving Manager --- *)
IF Alarm_AckAll_PB THEN
    FOR i := 1 TO 48 DO
        Alm_Acked[i] := TRUE;
        Alm_UnackTmr_s[i] := 0.0;
        Alm_Escalated[i] := FALSE;
        IF NOT Alm_Active[i] THEN
            Alm_Latched[i] := FALSE;
        END_IF;
    END_FOR;
END_IF;

IF Alarm_ShelveEnable AND (Alarm_ShelveCmd_ID >= 1) AND (Alarm_ShelveCmd_ID <= 48) THEN
    IF Alm_Priority[Alarm_ShelveCmd_ID] <= 3 THEN
        (* Critical Priority 4 alarms cannot be shelved per ANSI/ISA-18.2 *)
        Alm_Shelved[Alarm_ShelveCmd_ID] := TRUE;
        Alm_ShelveTmr_s[Alarm_ShelveCmd_ID] := 1800.0; (* 30-min max shelf duration [s] *)
    END_IF;
END_IF;

(* ISA-18.2 Channel 01 (Priority 4): Die Manifold Melt Pressure HH [>480 bar] *)
IF Alm_Shelved[1] THEN
    Alm_ShelveTmr_s[1] := Alm_ShelveTmr_s[1] - dt_s;
    IF Alm_ShelveTmr_s[1] <= 0.0 THEN
        Alm_Shelved[1] := FALSE;
        Alm_ShelveTmr_s[1] := 0.0;
    END_IF;
END_IF;
IF (Voted_DiePress_bar >= 480.0) AND (NOT Alm_Shelved[1]) THEN
    Alm_OnTmr_s[1] := Alm_OnTmr_s[1] + dt_s;
    Alm_OffTmr_s[1] := 0.0;
    IF Alm_OnTmr_s[1] >= 0.20 THEN
        IF NOT Alm_Active[1] THEN
            Alm_Acked[1] := FALSE;
        END_IF;
        Alm_Active[1] := TRUE;
        Alm_Latched[1] := TRUE;
    END_IF;
ELSIF (Voted_DiePress_bar <= 455.0) OR Alm_Shelved[1] THEN
    Alm_OffTmr_s[1] := Alm_OffTmr_s[1] + dt_s;
    Alm_OnTmr_s[1] := 0.0;
    IF Alm_OffTmr_s[1] >= 1.00 THEN
        Alm_Active[1] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[1] := MAX(0.0, Alm_OnTmr_s[1] - dt_s);
END_IF;
IF Alm_Active[1] AND (NOT Alm_Acked[1]) THEN
    Alm_UnackTmr_s[1] := Alm_UnackTmr_s[1] + dt_s;
    IF Alm_UnackTmr_s[1] >= 120.0 THEN
        Alm_Escalated[1] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[1] := 0.0;
END_IF;

(* ISA-18.2 Channel 02 (Priority 3): Die Manifold Melt Pressure H [>410 bar] *)
IF Alm_Shelved[2] THEN
    Alm_ShelveTmr_s[2] := Alm_ShelveTmr_s[2] - dt_s;
    IF Alm_ShelveTmr_s[2] <= 0.0 THEN
        Alm_Shelved[2] := FALSE;
        Alm_ShelveTmr_s[2] := 0.0;
    END_IF;
END_IF;
IF (Voted_DiePress_bar >= 410.0) AND (NOT Alm_Shelved[2]) THEN
    Alm_OnTmr_s[2] := Alm_OnTmr_s[2] + dt_s;
    Alm_OffTmr_s[2] := 0.0;
    IF Alm_OnTmr_s[2] >= 0.50 THEN
        IF NOT Alm_Active[2] THEN
            Alm_Acked[2] := FALSE;
        END_IF;
        Alm_Active[2] := TRUE;
        Alm_Latched[2] := TRUE;
    END_IF;
ELSIF (Voted_DiePress_bar <= 390.0) OR Alm_Shelved[2] THEN
    Alm_OffTmr_s[2] := Alm_OffTmr_s[2] + dt_s;
    Alm_OnTmr_s[2] := 0.0;
    IF Alm_OffTmr_s[2] >= 1.50 THEN
        Alm_Active[2] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[2] := MAX(0.0, Alm_OnTmr_s[2] - dt_s);
END_IF;
IF Alm_Active[2] AND (NOT Alm_Acked[2]) THEN
    Alm_UnackTmr_s[2] := Alm_UnackTmr_s[2] + dt_s;
    IF Alm_UnackTmr_s[2] >= 120.0 THEN
        Alm_Escalated[2] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[2] := 0.0;
END_IF;

(* ISA-18.2 Channel 03 (Priority 3): Die Manifold Melt Pressure L [<60 bar] (In Run) *)
IF Alm_Shelved[3] THEN
    Alm_ShelveTmr_s[3] := Alm_ShelveTmr_s[3] - dt_s;
    IF Alm_ShelveTmr_s[3] <= 0.0 THEN
        Alm_Shelved[3] := FALSE;
        Alm_ShelveTmr_s[3] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (Voted_DiePress_bar <= 60.0)) AND (NOT Alm_Shelved[3]) THEN
    Alm_OnTmr_s[3] := Alm_OnTmr_s[3] + dt_s;
    Alm_OffTmr_s[3] := 0.0;
    IF Alm_OnTmr_s[3] >= 1.00 THEN
        IF NOT Alm_Active[3] THEN
            Alm_Acked[3] := FALSE;
        END_IF;
        Alm_Active[3] := TRUE;
        Alm_Latched[3] := TRUE;
    END_IF;
ELSIF (Voted_DiePress_bar >= 75.0) OR Alm_Shelved[3] THEN
    Alm_OffTmr_s[3] := Alm_OffTmr_s[3] + dt_s;
    Alm_OnTmr_s[3] := 0.0;
    IF Alm_OffTmr_s[3] >= 1.50 THEN
        Alm_Active[3] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[3] := MAX(0.0, Alm_OnTmr_s[3] - dt_s);
END_IF;
IF Alm_Active[3] AND (NOT Alm_Acked[3]) THEN
    Alm_UnackTmr_s[3] := Alm_UnackTmr_s[3] + dt_s;
    IF Alm_UnackTmr_s[3] >= 120.0 THEN
        Alm_Escalated[3] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[3] := 0.0;
END_IF;

(* ISA-18.2 Channel 04 (Priority 4): Die Manifold Melt Pressure LL [<25 bar] (In Run) *)
IF Alm_Shelved[4] THEN
    Alm_ShelveTmr_s[4] := Alm_ShelveTmr_s[4] - dt_s;
    IF Alm_ShelveTmr_s[4] <= 0.0 THEN
        Alm_Shelved[4] := FALSE;
        Alm_ShelveTmr_s[4] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (Voted_DiePress_bar <= 25.0)) AND (NOT Alm_Shelved[4]) THEN
    Alm_OnTmr_s[4] := Alm_OnTmr_s[4] + dt_s;
    Alm_OffTmr_s[4] := 0.0;
    IF Alm_OnTmr_s[4] >= 0.50 THEN
        IF NOT Alm_Active[4] THEN
            Alm_Acked[4] := FALSE;
        END_IF;
        Alm_Active[4] := TRUE;
        Alm_Latched[4] := TRUE;
    END_IF;
ELSIF (Voted_DiePress_bar >= 40.0) OR Alm_Shelved[4] THEN
    Alm_OffTmr_s[4] := Alm_OffTmr_s[4] + dt_s;
    Alm_OnTmr_s[4] := 0.0;
    IF Alm_OffTmr_s[4] >= 1.50 THEN
        Alm_Active[4] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[4] := MAX(0.0, Alm_OnTmr_s[4] - dt_s);
END_IF;
IF Alm_Active[4] AND (NOT Alm_Acked[4]) THEN
    Alm_UnackTmr_s[4] := Alm_UnackTmr_s[4] + dt_s;
    IF Alm_UnackTmr_s[4] >= 120.0 THEN
        Alm_Escalated[4] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[4] := 0.0;
END_IF;

(* ISA-18.2 Channel 05 (Priority 3): Extruder 1 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[5] THEN
    Alm_ShelveTmr_s[5] := Alm_ShelveTmr_s[5] - dt_s;
    IF Alm_ShelveTmr_s[5] <= 0.0 THEN
        Alm_Shelved[5] := FALSE;
        Alm_ShelveTmr_s[5] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltTemp_FB_1 >= (LayerMeltTemp_SP_1 + 18.0)) AND (NOT Alm_Shelved[5]) THEN
    Alm_OnTmr_s[5] := Alm_OnTmr_s[5] + dt_s;
    Alm_OffTmr_s[5] := 0.0;
    IF Alm_OnTmr_s[5] >= 1.00 THEN
        IF NOT Alm_Active[5] THEN
            Alm_Acked[5] := FALSE;
        END_IF;
        Alm_Active[5] := TRUE;
        Alm_Latched[5] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_1 <= (LayerMeltTemp_SP_1 + 12.0)) OR Alm_Shelved[5] THEN
    Alm_OffTmr_s[5] := Alm_OffTmr_s[5] + dt_s;
    Alm_OnTmr_s[5] := 0.0;
    IF Alm_OffTmr_s[5] >= 2.00 THEN
        Alm_Active[5] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[5] := MAX(0.0, Alm_OnTmr_s[5] - dt_s);
END_IF;
IF Alm_Active[5] AND (NOT Alm_Acked[5]) THEN
    Alm_UnackTmr_s[5] := Alm_UnackTmr_s[5] + dt_s;
    IF Alm_UnackTmr_s[5] >= 120.0 THEN
        Alm_Escalated[5] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[5] := 0.0;
END_IF;

(* ISA-18.2 Channel 06 (Priority 3): Extruder 2 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[6] THEN
    Alm_ShelveTmr_s[6] := Alm_ShelveTmr_s[6] - dt_s;
    IF Alm_ShelveTmr_s[6] <= 0.0 THEN
        Alm_Shelved[6] := FALSE;
        Alm_ShelveTmr_s[6] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltTemp_FB_2 >= (LayerMeltTemp_SP_2 + 18.0)) AND (NOT Alm_Shelved[6]) THEN
    Alm_OnTmr_s[6] := Alm_OnTmr_s[6] + dt_s;
    Alm_OffTmr_s[6] := 0.0;
    IF Alm_OnTmr_s[6] >= 1.00 THEN
        IF NOT Alm_Active[6] THEN
            Alm_Acked[6] := FALSE;
        END_IF;
        Alm_Active[6] := TRUE;
        Alm_Latched[6] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_2 <= (LayerMeltTemp_SP_2 + 12.0)) OR Alm_Shelved[6] THEN
    Alm_OffTmr_s[6] := Alm_OffTmr_s[6] + dt_s;
    Alm_OnTmr_s[6] := 0.0;
    IF Alm_OffTmr_s[6] >= 2.00 THEN
        Alm_Active[6] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[6] := MAX(0.0, Alm_OnTmr_s[6] - dt_s);
END_IF;
IF Alm_Active[6] AND (NOT Alm_Acked[6]) THEN
    Alm_UnackTmr_s[6] := Alm_UnackTmr_s[6] + dt_s;
    IF Alm_UnackTmr_s[6] >= 120.0 THEN
        Alm_Escalated[6] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[6] := 0.0;
END_IF;

(* ISA-18.2 Channel 07 (Priority 3): Extruder 3 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[7] THEN
    Alm_ShelveTmr_s[7] := Alm_ShelveTmr_s[7] - dt_s;
    IF Alm_ShelveTmr_s[7] <= 0.0 THEN
        Alm_Shelved[7] := FALSE;
        Alm_ShelveTmr_s[7] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltTemp_FB_3 >= (LayerMeltTemp_SP_3 + 18.0)) AND (NOT Alm_Shelved[7]) THEN
    Alm_OnTmr_s[7] := Alm_OnTmr_s[7] + dt_s;
    Alm_OffTmr_s[7] := 0.0;
    IF Alm_OnTmr_s[7] >= 1.00 THEN
        IF NOT Alm_Active[7] THEN
            Alm_Acked[7] := FALSE;
        END_IF;
        Alm_Active[7] := TRUE;
        Alm_Latched[7] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_3 <= (LayerMeltTemp_SP_3 + 12.0)) OR Alm_Shelved[7] THEN
    Alm_OffTmr_s[7] := Alm_OffTmr_s[7] + dt_s;
    Alm_OnTmr_s[7] := 0.0;
    IF Alm_OffTmr_s[7] >= 2.00 THEN
        Alm_Active[7] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[7] := MAX(0.0, Alm_OnTmr_s[7] - dt_s);
END_IF;
IF Alm_Active[7] AND (NOT Alm_Acked[7]) THEN
    Alm_UnackTmr_s[7] := Alm_UnackTmr_s[7] + dt_s;
    IF Alm_UnackTmr_s[7] >= 120.0 THEN
        Alm_Escalated[7] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[7] := 0.0;
END_IF;

(* ISA-18.2 Channel 08 (Priority 3): Extruder 4 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[8] THEN
    Alm_ShelveTmr_s[8] := Alm_ShelveTmr_s[8] - dt_s;
    IF Alm_ShelveTmr_s[8] <= 0.0 THEN
        Alm_Shelved[8] := FALSE;
        Alm_ShelveTmr_s[8] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltTemp_FB_4 >= (LayerMeltTemp_SP_4 + 18.0)) AND (NOT Alm_Shelved[8]) THEN
    Alm_OnTmr_s[8] := Alm_OnTmr_s[8] + dt_s;
    Alm_OffTmr_s[8] := 0.0;
    IF Alm_OnTmr_s[8] >= 1.00 THEN
        IF NOT Alm_Active[8] THEN
            Alm_Acked[8] := FALSE;
        END_IF;
        Alm_Active[8] := TRUE;
        Alm_Latched[8] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_4 <= (LayerMeltTemp_SP_4 + 12.0)) OR Alm_Shelved[8] THEN
    Alm_OffTmr_s[8] := Alm_OffTmr_s[8] + dt_s;
    Alm_OnTmr_s[8] := 0.0;
    IF Alm_OffTmr_s[8] >= 2.00 THEN
        Alm_Active[8] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[8] := MAX(0.0, Alm_OnTmr_s[8] - dt_s);
END_IF;
IF Alm_Active[8] AND (NOT Alm_Acked[8]) THEN
    Alm_UnackTmr_s[8] := Alm_UnackTmr_s[8] + dt_s;
    IF Alm_UnackTmr_s[8] >= 120.0 THEN
        Alm_Escalated[8] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[8] := 0.0;
END_IF;

(* ISA-18.2 Channel 09 (Priority 4): Extruder 5 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[9] THEN
    Alm_ShelveTmr_s[9] := Alm_ShelveTmr_s[9] - dt_s;
    IF Alm_ShelveTmr_s[9] <= 0.0 THEN
        Alm_Shelved[9] := FALSE;
        Alm_ShelveTmr_s[9] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltTemp_FB_5 >= (LayerMeltTemp_SP_5 + 18.0)) AND (NOT Alm_Shelved[9]) THEN
    Alm_OnTmr_s[9] := Alm_OnTmr_s[9] + dt_s;
    Alm_OffTmr_s[9] := 0.0;
    IF Alm_OnTmr_s[9] >= 1.00 THEN
        IF NOT Alm_Active[9] THEN
            Alm_Acked[9] := FALSE;
        END_IF;
        Alm_Active[9] := TRUE;
        Alm_Latched[9] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_5 <= (LayerMeltTemp_SP_5 + 12.0)) OR Alm_Shelved[9] THEN
    Alm_OffTmr_s[9] := Alm_OffTmr_s[9] + dt_s;
    Alm_OnTmr_s[9] := 0.0;
    IF Alm_OffTmr_s[9] >= 2.00 THEN
        Alm_Active[9] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[9] := MAX(0.0, Alm_OnTmr_s[9] - dt_s);
END_IF;
IF Alm_Active[9] AND (NOT Alm_Acked[9]) THEN
    Alm_UnackTmr_s[9] := Alm_UnackTmr_s[9] + dt_s;
    IF Alm_UnackTmr_s[9] >= 120.0 THEN
        Alm_Escalated[9] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[9] := 0.0;
END_IF;

(* ISA-18.2 Channel 10 (Priority 3): Extruder 6 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[10] THEN
    Alm_ShelveTmr_s[10] := Alm_ShelveTmr_s[10] - dt_s;
    IF Alm_ShelveTmr_s[10] <= 0.0 THEN
        Alm_Shelved[10] := FALSE;
        Alm_ShelveTmr_s[10] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltTemp_FB_6 >= (LayerMeltTemp_SP_6 + 18.0)) AND (NOT Alm_Shelved[10]) THEN
    Alm_OnTmr_s[10] := Alm_OnTmr_s[10] + dt_s;
    Alm_OffTmr_s[10] := 0.0;
    IF Alm_OnTmr_s[10] >= 1.00 THEN
        IF NOT Alm_Active[10] THEN
            Alm_Acked[10] := FALSE;
        END_IF;
        Alm_Active[10] := TRUE;
        Alm_Latched[10] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_6 <= (LayerMeltTemp_SP_6 + 12.0)) OR Alm_Shelved[10] THEN
    Alm_OffTmr_s[10] := Alm_OffTmr_s[10] + dt_s;
    Alm_OnTmr_s[10] := 0.0;
    IF Alm_OffTmr_s[10] >= 2.00 THEN
        Alm_Active[10] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[10] := MAX(0.0, Alm_OnTmr_s[10] - dt_s);
END_IF;
IF Alm_Active[10] AND (NOT Alm_Acked[10]) THEN
    Alm_UnackTmr_s[10] := Alm_UnackTmr_s[10] + dt_s;
    IF Alm_UnackTmr_s[10] >= 120.0 THEN
        Alm_Escalated[10] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[10] := 0.0;
END_IF;

(* ISA-18.2 Channel 11 (Priority 3): Extruder 7 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[11] THEN
    Alm_ShelveTmr_s[11] := Alm_ShelveTmr_s[11] - dt_s;
    IF Alm_ShelveTmr_s[11] <= 0.0 THEN
        Alm_Shelved[11] := FALSE;
        Alm_ShelveTmr_s[11] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltTemp_FB_7 >= (LayerMeltTemp_SP_7 + 18.0)) AND (NOT Alm_Shelved[11]) THEN
    Alm_OnTmr_s[11] := Alm_OnTmr_s[11] + dt_s;
    Alm_OffTmr_s[11] := 0.0;
    IF Alm_OnTmr_s[11] >= 1.00 THEN
        IF NOT Alm_Active[11] THEN
            Alm_Acked[11] := FALSE;
        END_IF;
        Alm_Active[11] := TRUE;
        Alm_Latched[11] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_7 <= (LayerMeltTemp_SP_7 + 12.0)) OR Alm_Shelved[11] THEN
    Alm_OffTmr_s[11] := Alm_OffTmr_s[11] + dt_s;
    Alm_OnTmr_s[11] := 0.0;
    IF Alm_OffTmr_s[11] >= 2.00 THEN
        Alm_Active[11] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[11] := MAX(0.0, Alm_OnTmr_s[11] - dt_s);
END_IF;
IF Alm_Active[11] AND (NOT Alm_Acked[11]) THEN
    Alm_UnackTmr_s[11] := Alm_UnackTmr_s[11] + dt_s;
    IF Alm_UnackTmr_s[11] >= 120.0 THEN
        Alm_Escalated[11] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[11] := 0.0;
END_IF;

(* ISA-18.2 Channel 12 (Priority 3): Extruder 8 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[12] THEN
    Alm_ShelveTmr_s[12] := Alm_ShelveTmr_s[12] - dt_s;
    IF Alm_ShelveTmr_s[12] <= 0.0 THEN
        Alm_Shelved[12] := FALSE;
        Alm_ShelveTmr_s[12] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltTemp_FB_8 >= (LayerMeltTemp_SP_8 + 18.0)) AND (NOT Alm_Shelved[12]) THEN
    Alm_OnTmr_s[12] := Alm_OnTmr_s[12] + dt_s;
    Alm_OffTmr_s[12] := 0.0;
    IF Alm_OnTmr_s[12] >= 1.00 THEN
        IF NOT Alm_Active[12] THEN
            Alm_Acked[12] := FALSE;
        END_IF;
        Alm_Active[12] := TRUE;
        Alm_Latched[12] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_8 <= (LayerMeltTemp_SP_8 + 12.0)) OR Alm_Shelved[12] THEN
    Alm_OffTmr_s[12] := Alm_OffTmr_s[12] + dt_s;
    Alm_OnTmr_s[12] := 0.0;
    IF Alm_OffTmr_s[12] >= 2.00 THEN
        Alm_Active[12] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[12] := MAX(0.0, Alm_OnTmr_s[12] - dt_s);
END_IF;
IF Alm_Active[12] AND (NOT Alm_Acked[12]) THEN
    Alm_UnackTmr_s[12] := Alm_UnackTmr_s[12] + dt_s;
    IF Alm_UnackTmr_s[12] >= 120.0 THEN
        Alm_Escalated[12] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[12] := 0.0;
END_IF;

(* ISA-18.2 Channel 13 (Priority 3): Extruder 9 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[13] THEN
    Alm_ShelveTmr_s[13] := Alm_ShelveTmr_s[13] - dt_s;
    IF Alm_ShelveTmr_s[13] <= 0.0 THEN
        Alm_Shelved[13] := FALSE;
        Alm_ShelveTmr_s[13] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltTemp_FB_9 >= (LayerMeltTemp_SP_9 + 18.0)) AND (NOT Alm_Shelved[13]) THEN
    Alm_OnTmr_s[13] := Alm_OnTmr_s[13] + dt_s;
    Alm_OffTmr_s[13] := 0.0;
    IF Alm_OnTmr_s[13] >= 1.00 THEN
        IF NOT Alm_Active[13] THEN
            Alm_Acked[13] := FALSE;
        END_IF;
        Alm_Active[13] := TRUE;
        Alm_Latched[13] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_9 <= (LayerMeltTemp_SP_9 + 12.0)) OR Alm_Shelved[13] THEN
    Alm_OffTmr_s[13] := Alm_OffTmr_s[13] + dt_s;
    Alm_OnTmr_s[13] := 0.0;
    IF Alm_OffTmr_s[13] >= 2.00 THEN
        Alm_Active[13] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[13] := MAX(0.0, Alm_OnTmr_s[13] - dt_s);
END_IF;
IF Alm_Active[13] AND (NOT Alm_Acked[13]) THEN
    Alm_UnackTmr_s[13] := Alm_UnackTmr_s[13] + dt_s;
    IF Alm_UnackTmr_s[13] >= 120.0 THEN
        Alm_Escalated[13] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[13] := 0.0;
END_IF;

(* ISA-18.2 Channel 14 (Priority 4): Extruder 1 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[14] THEN
    Alm_ShelveTmr_s[14] := Alm_ShelveTmr_s[14] - dt_s;
    IF Alm_ShelveTmr_s[14] <= 0.0 THEN
        Alm_Shelved[14] := FALSE;
        Alm_ShelveTmr_s[14] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltPress_FB_1 >= 420.0) AND (NOT Alm_Shelved[14]) THEN
    Alm_OnTmr_s[14] := Alm_OnTmr_s[14] + dt_s;
    Alm_OffTmr_s[14] := 0.0;
    IF Alm_OnTmr_s[14] >= 0.40 THEN
        IF NOT Alm_Active[14] THEN
            Alm_Acked[14] := FALSE;
        END_IF;
        Alm_Active[14] := TRUE;
        Alm_Latched[14] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_1 <= 395.0) OR Alm_Shelved[14] THEN
    Alm_OffTmr_s[14] := Alm_OffTmr_s[14] + dt_s;
    Alm_OnTmr_s[14] := 0.0;
    IF Alm_OffTmr_s[14] >= 1.50 THEN
        Alm_Active[14] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[14] := MAX(0.0, Alm_OnTmr_s[14] - dt_s);
END_IF;
IF Alm_Active[14] AND (NOT Alm_Acked[14]) THEN
    Alm_UnackTmr_s[14] := Alm_UnackTmr_s[14] + dt_s;
    IF Alm_UnackTmr_s[14] >= 120.0 THEN
        Alm_Escalated[14] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[14] := 0.0;
END_IF;

(* ISA-18.2 Channel 15 (Priority 3): Extruder 2 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[15] THEN
    Alm_ShelveTmr_s[15] := Alm_ShelveTmr_s[15] - dt_s;
    IF Alm_ShelveTmr_s[15] <= 0.0 THEN
        Alm_Shelved[15] := FALSE;
        Alm_ShelveTmr_s[15] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltPress_FB_2 >= 420.0) AND (NOT Alm_Shelved[15]) THEN
    Alm_OnTmr_s[15] := Alm_OnTmr_s[15] + dt_s;
    Alm_OffTmr_s[15] := 0.0;
    IF Alm_OnTmr_s[15] >= 0.40 THEN
        IF NOT Alm_Active[15] THEN
            Alm_Acked[15] := FALSE;
        END_IF;
        Alm_Active[15] := TRUE;
        Alm_Latched[15] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_2 <= 395.0) OR Alm_Shelved[15] THEN
    Alm_OffTmr_s[15] := Alm_OffTmr_s[15] + dt_s;
    Alm_OnTmr_s[15] := 0.0;
    IF Alm_OffTmr_s[15] >= 1.50 THEN
        Alm_Active[15] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[15] := MAX(0.0, Alm_OnTmr_s[15] - dt_s);
END_IF;
IF Alm_Active[15] AND (NOT Alm_Acked[15]) THEN
    Alm_UnackTmr_s[15] := Alm_UnackTmr_s[15] + dt_s;
    IF Alm_UnackTmr_s[15] >= 120.0 THEN
        Alm_Escalated[15] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[15] := 0.0;
END_IF;

(* ISA-18.2 Channel 16 (Priority 3): Extruder 3 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[16] THEN
    Alm_ShelveTmr_s[16] := Alm_ShelveTmr_s[16] - dt_s;
    IF Alm_ShelveTmr_s[16] <= 0.0 THEN
        Alm_Shelved[16] := FALSE;
        Alm_ShelveTmr_s[16] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltPress_FB_3 >= 420.0) AND (NOT Alm_Shelved[16]) THEN
    Alm_OnTmr_s[16] := Alm_OnTmr_s[16] + dt_s;
    Alm_OffTmr_s[16] := 0.0;
    IF Alm_OnTmr_s[16] >= 0.40 THEN
        IF NOT Alm_Active[16] THEN
            Alm_Acked[16] := FALSE;
        END_IF;
        Alm_Active[16] := TRUE;
        Alm_Latched[16] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_3 <= 395.0) OR Alm_Shelved[16] THEN
    Alm_OffTmr_s[16] := Alm_OffTmr_s[16] + dt_s;
    Alm_OnTmr_s[16] := 0.0;
    IF Alm_OffTmr_s[16] >= 1.50 THEN
        Alm_Active[16] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[16] := MAX(0.0, Alm_OnTmr_s[16] - dt_s);
END_IF;
IF Alm_Active[16] AND (NOT Alm_Acked[16]) THEN
    Alm_UnackTmr_s[16] := Alm_UnackTmr_s[16] + dt_s;
    IF Alm_UnackTmr_s[16] >= 120.0 THEN
        Alm_Escalated[16] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[16] := 0.0;
END_IF;

(* ISA-18.2 Channel 17 (Priority 3): Extruder 4 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[17] THEN
    Alm_ShelveTmr_s[17] := Alm_ShelveTmr_s[17] - dt_s;
    IF Alm_ShelveTmr_s[17] <= 0.0 THEN
        Alm_Shelved[17] := FALSE;
        Alm_ShelveTmr_s[17] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltPress_FB_4 >= 420.0) AND (NOT Alm_Shelved[17]) THEN
    Alm_OnTmr_s[17] := Alm_OnTmr_s[17] + dt_s;
    Alm_OffTmr_s[17] := 0.0;
    IF Alm_OnTmr_s[17] >= 0.40 THEN
        IF NOT Alm_Active[17] THEN
            Alm_Acked[17] := FALSE;
        END_IF;
        Alm_Active[17] := TRUE;
        Alm_Latched[17] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_4 <= 395.0) OR Alm_Shelved[17] THEN
    Alm_OffTmr_s[17] := Alm_OffTmr_s[17] + dt_s;
    Alm_OnTmr_s[17] := 0.0;
    IF Alm_OffTmr_s[17] >= 1.50 THEN
        Alm_Active[17] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[17] := MAX(0.0, Alm_OnTmr_s[17] - dt_s);
END_IF;
IF Alm_Active[17] AND (NOT Alm_Acked[17]) THEN
    Alm_UnackTmr_s[17] := Alm_UnackTmr_s[17] + dt_s;
    IF Alm_UnackTmr_s[17] >= 120.0 THEN
        Alm_Escalated[17] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[17] := 0.0;
END_IF;

(* ISA-18.2 Channel 18 (Priority 4): Extruder 5 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[18] THEN
    Alm_ShelveTmr_s[18] := Alm_ShelveTmr_s[18] - dt_s;
    IF Alm_ShelveTmr_s[18] <= 0.0 THEN
        Alm_Shelved[18] := FALSE;
        Alm_ShelveTmr_s[18] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltPress_FB_5 >= 420.0) AND (NOT Alm_Shelved[18]) THEN
    Alm_OnTmr_s[18] := Alm_OnTmr_s[18] + dt_s;
    Alm_OffTmr_s[18] := 0.0;
    IF Alm_OnTmr_s[18] >= 0.40 THEN
        IF NOT Alm_Active[18] THEN
            Alm_Acked[18] := FALSE;
        END_IF;
        Alm_Active[18] := TRUE;
        Alm_Latched[18] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_5 <= 395.0) OR Alm_Shelved[18] THEN
    Alm_OffTmr_s[18] := Alm_OffTmr_s[18] + dt_s;
    Alm_OnTmr_s[18] := 0.0;
    IF Alm_OffTmr_s[18] >= 1.50 THEN
        Alm_Active[18] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[18] := MAX(0.0, Alm_OnTmr_s[18] - dt_s);
END_IF;
IF Alm_Active[18] AND (NOT Alm_Acked[18]) THEN
    Alm_UnackTmr_s[18] := Alm_UnackTmr_s[18] + dt_s;
    IF Alm_UnackTmr_s[18] >= 120.0 THEN
        Alm_Escalated[18] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[18] := 0.0;
END_IF;

(* ISA-18.2 Channel 19 (Priority 3): Extruder 6 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[19] THEN
    Alm_ShelveTmr_s[19] := Alm_ShelveTmr_s[19] - dt_s;
    IF Alm_ShelveTmr_s[19] <= 0.0 THEN
        Alm_Shelved[19] := FALSE;
        Alm_ShelveTmr_s[19] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltPress_FB_6 >= 420.0) AND (NOT Alm_Shelved[19]) THEN
    Alm_OnTmr_s[19] := Alm_OnTmr_s[19] + dt_s;
    Alm_OffTmr_s[19] := 0.0;
    IF Alm_OnTmr_s[19] >= 0.40 THEN
        IF NOT Alm_Active[19] THEN
            Alm_Acked[19] := FALSE;
        END_IF;
        Alm_Active[19] := TRUE;
        Alm_Latched[19] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_6 <= 395.0) OR Alm_Shelved[19] THEN
    Alm_OffTmr_s[19] := Alm_OffTmr_s[19] + dt_s;
    Alm_OnTmr_s[19] := 0.0;
    IF Alm_OffTmr_s[19] >= 1.50 THEN
        Alm_Active[19] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[19] := MAX(0.0, Alm_OnTmr_s[19] - dt_s);
END_IF;
IF Alm_Active[19] AND (NOT Alm_Acked[19]) THEN
    Alm_UnackTmr_s[19] := Alm_UnackTmr_s[19] + dt_s;
    IF Alm_UnackTmr_s[19] >= 120.0 THEN
        Alm_Escalated[19] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[19] := 0.0;
END_IF;

(* ISA-18.2 Channel 20 (Priority 3): Extruder 7 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[20] THEN
    Alm_ShelveTmr_s[20] := Alm_ShelveTmr_s[20] - dt_s;
    IF Alm_ShelveTmr_s[20] <= 0.0 THEN
        Alm_Shelved[20] := FALSE;
        Alm_ShelveTmr_s[20] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltPress_FB_7 >= 420.0) AND (NOT Alm_Shelved[20]) THEN
    Alm_OnTmr_s[20] := Alm_OnTmr_s[20] + dt_s;
    Alm_OffTmr_s[20] := 0.0;
    IF Alm_OnTmr_s[20] >= 0.40 THEN
        IF NOT Alm_Active[20] THEN
            Alm_Acked[20] := FALSE;
        END_IF;
        Alm_Active[20] := TRUE;
        Alm_Latched[20] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_7 <= 395.0) OR Alm_Shelved[20] THEN
    Alm_OffTmr_s[20] := Alm_OffTmr_s[20] + dt_s;
    Alm_OnTmr_s[20] := 0.0;
    IF Alm_OffTmr_s[20] >= 1.50 THEN
        Alm_Active[20] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[20] := MAX(0.0, Alm_OnTmr_s[20] - dt_s);
END_IF;
IF Alm_Active[20] AND (NOT Alm_Acked[20]) THEN
    Alm_UnackTmr_s[20] := Alm_UnackTmr_s[20] + dt_s;
    IF Alm_UnackTmr_s[20] >= 120.0 THEN
        Alm_Escalated[20] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[20] := 0.0;
END_IF;

(* ISA-18.2 Channel 21 (Priority 3): Extruder 8 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[21] THEN
    Alm_ShelveTmr_s[21] := Alm_ShelveTmr_s[21] - dt_s;
    IF Alm_ShelveTmr_s[21] <= 0.0 THEN
        Alm_Shelved[21] := FALSE;
        Alm_ShelveTmr_s[21] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltPress_FB_8 >= 420.0) AND (NOT Alm_Shelved[21]) THEN
    Alm_OnTmr_s[21] := Alm_OnTmr_s[21] + dt_s;
    Alm_OffTmr_s[21] := 0.0;
    IF Alm_OnTmr_s[21] >= 0.40 THEN
        IF NOT Alm_Active[21] THEN
            Alm_Acked[21] := FALSE;
        END_IF;
        Alm_Active[21] := TRUE;
        Alm_Latched[21] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_8 <= 395.0) OR Alm_Shelved[21] THEN
    Alm_OffTmr_s[21] := Alm_OffTmr_s[21] + dt_s;
    Alm_OnTmr_s[21] := 0.0;
    IF Alm_OffTmr_s[21] >= 1.50 THEN
        Alm_Active[21] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[21] := MAX(0.0, Alm_OnTmr_s[21] - dt_s);
END_IF;
IF Alm_Active[21] AND (NOT Alm_Acked[21]) THEN
    Alm_UnackTmr_s[21] := Alm_UnackTmr_s[21] + dt_s;
    IF Alm_UnackTmr_s[21] >= 120.0 THEN
        Alm_Escalated[21] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[21] := 0.0;
END_IF;

(* ISA-18.2 Channel 22 (Priority 3): Extruder 9 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[22] THEN
    Alm_ShelveTmr_s[22] := Alm_ShelveTmr_s[22] - dt_s;
    IF Alm_ShelveTmr_s[22] <= 0.0 THEN
        Alm_Shelved[22] := FALSE;
        Alm_ShelveTmr_s[22] := 0.0;
    END_IF;
END_IF;
IF (Ext_MeltPress_FB_9 >= 420.0) AND (NOT Alm_Shelved[22]) THEN
    Alm_OnTmr_s[22] := Alm_OnTmr_s[22] + dt_s;
    Alm_OffTmr_s[22] := 0.0;
    IF Alm_OnTmr_s[22] >= 0.40 THEN
        IF NOT Alm_Active[22] THEN
            Alm_Acked[22] := FALSE;
        END_IF;
        Alm_Active[22] := TRUE;
        Alm_Latched[22] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_9 <= 395.0) OR Alm_Shelved[22] THEN
    Alm_OffTmr_s[22] := Alm_OffTmr_s[22] + dt_s;
    Alm_OnTmr_s[22] := 0.0;
    IF Alm_OffTmr_s[22] >= 1.50 THEN
        Alm_Active[22] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[22] := MAX(0.0, Alm_OnTmr_s[22] - dt_s);
END_IF;
IF Alm_Active[22] AND (NOT Alm_Acked[22]) THEN
    Alm_UnackTmr_s[22] := Alm_UnackTmr_s[22] + dt_s;
    IF Alm_UnackTmr_s[22] >= 120.0 THEN
        Alm_Escalated[22] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[22] := 0.0;
END_IF;

(* ISA-18.2 Channel 23 (Priority 2): Extruder 1 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[23] THEN
    Alm_ShelveTmr_s[23] := Alm_ShelveTmr_s[23] - dt_s;
    IF Alm_ShelveTmr_s[23] <= 0.0 THEN
        Alm_Shelved[23] := FALSE;
        Alm_ShelveTmr_s[23] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_1) AND (ABS(Grav_MassFlow_SP_1 - Grav_MassFlow_FB_1) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_1))) AND (NOT Alm_Shelved[23]) THEN
    Alm_OnTmr_s[23] := Alm_OnTmr_s[23] + dt_s;
    Alm_OffTmr_s[23] := 0.0;
    IF Alm_OnTmr_s[23] >= 2.50 THEN
        IF NOT Alm_Active[23] THEN
            Alm_Acked[23] := FALSE;
        END_IF;
        Alm_Active[23] := TRUE;
        Alm_Latched[23] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_1 - Grav_MassFlow_FB_1) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_1)) OR Alm_Shelved[23] THEN
    Alm_OffTmr_s[23] := Alm_OffTmr_s[23] + dt_s;
    Alm_OnTmr_s[23] := 0.0;
    IF Alm_OffTmr_s[23] >= 2.00 THEN
        Alm_Active[23] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[23] := MAX(0.0, Alm_OnTmr_s[23] - dt_s);
END_IF;
IF Alm_Active[23] AND (NOT Alm_Acked[23]) THEN
    Alm_UnackTmr_s[23] := Alm_UnackTmr_s[23] + dt_s;
    IF Alm_UnackTmr_s[23] >= 120.0 THEN
        Alm_Escalated[23] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[23] := 0.0;
END_IF;

(* ISA-18.2 Channel 24 (Priority 2): Extruder 2 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[24] THEN
    Alm_ShelveTmr_s[24] := Alm_ShelveTmr_s[24] - dt_s;
    IF Alm_ShelveTmr_s[24] <= 0.0 THEN
        Alm_Shelved[24] := FALSE;
        Alm_ShelveTmr_s[24] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_2) AND (ABS(Grav_MassFlow_SP_2 - Grav_MassFlow_FB_2) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_2))) AND (NOT Alm_Shelved[24]) THEN
    Alm_OnTmr_s[24] := Alm_OnTmr_s[24] + dt_s;
    Alm_OffTmr_s[24] := 0.0;
    IF Alm_OnTmr_s[24] >= 2.50 THEN
        IF NOT Alm_Active[24] THEN
            Alm_Acked[24] := FALSE;
        END_IF;
        Alm_Active[24] := TRUE;
        Alm_Latched[24] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_2 - Grav_MassFlow_FB_2) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_2)) OR Alm_Shelved[24] THEN
    Alm_OffTmr_s[24] := Alm_OffTmr_s[24] + dt_s;
    Alm_OnTmr_s[24] := 0.0;
    IF Alm_OffTmr_s[24] >= 2.00 THEN
        Alm_Active[24] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[24] := MAX(0.0, Alm_OnTmr_s[24] - dt_s);
END_IF;
IF Alm_Active[24] AND (NOT Alm_Acked[24]) THEN
    Alm_UnackTmr_s[24] := Alm_UnackTmr_s[24] + dt_s;
    IF Alm_UnackTmr_s[24] >= 120.0 THEN
        Alm_Escalated[24] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[24] := 0.0;
END_IF;

(* ISA-18.2 Channel 25 (Priority 2): Extruder 3 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[25] THEN
    Alm_ShelveTmr_s[25] := Alm_ShelveTmr_s[25] - dt_s;
    IF Alm_ShelveTmr_s[25] <= 0.0 THEN
        Alm_Shelved[25] := FALSE;
        Alm_ShelveTmr_s[25] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_3) AND (ABS(Grav_MassFlow_SP_3 - Grav_MassFlow_FB_3) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_3))) AND (NOT Alm_Shelved[25]) THEN
    Alm_OnTmr_s[25] := Alm_OnTmr_s[25] + dt_s;
    Alm_OffTmr_s[25] := 0.0;
    IF Alm_OnTmr_s[25] >= 2.50 THEN
        IF NOT Alm_Active[25] THEN
            Alm_Acked[25] := FALSE;
        END_IF;
        Alm_Active[25] := TRUE;
        Alm_Latched[25] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_3 - Grav_MassFlow_FB_3) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_3)) OR Alm_Shelved[25] THEN
    Alm_OffTmr_s[25] := Alm_OffTmr_s[25] + dt_s;
    Alm_OnTmr_s[25] := 0.0;
    IF Alm_OffTmr_s[25] >= 2.00 THEN
        Alm_Active[25] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[25] := MAX(0.0, Alm_OnTmr_s[25] - dt_s);
END_IF;
IF Alm_Active[25] AND (NOT Alm_Acked[25]) THEN
    Alm_UnackTmr_s[25] := Alm_UnackTmr_s[25] + dt_s;
    IF Alm_UnackTmr_s[25] >= 120.0 THEN
        Alm_Escalated[25] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[25] := 0.0;
END_IF;

(* ISA-18.2 Channel 26 (Priority 3): Extruder 4 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[26] THEN
    Alm_ShelveTmr_s[26] := Alm_ShelveTmr_s[26] - dt_s;
    IF Alm_ShelveTmr_s[26] <= 0.0 THEN
        Alm_Shelved[26] := FALSE;
        Alm_ShelveTmr_s[26] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_4) AND (ABS(Grav_MassFlow_SP_4 - Grav_MassFlow_FB_4) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_4))) AND (NOT Alm_Shelved[26]) THEN
    Alm_OnTmr_s[26] := Alm_OnTmr_s[26] + dt_s;
    Alm_OffTmr_s[26] := 0.0;
    IF Alm_OnTmr_s[26] >= 2.50 THEN
        IF NOT Alm_Active[26] THEN
            Alm_Acked[26] := FALSE;
        END_IF;
        Alm_Active[26] := TRUE;
        Alm_Latched[26] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_4 - Grav_MassFlow_FB_4) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_4)) OR Alm_Shelved[26] THEN
    Alm_OffTmr_s[26] := Alm_OffTmr_s[26] + dt_s;
    Alm_OnTmr_s[26] := 0.0;
    IF Alm_OffTmr_s[26] >= 2.00 THEN
        Alm_Active[26] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[26] := MAX(0.0, Alm_OnTmr_s[26] - dt_s);
END_IF;
IF Alm_Active[26] AND (NOT Alm_Acked[26]) THEN
    Alm_UnackTmr_s[26] := Alm_UnackTmr_s[26] + dt_s;
    IF Alm_UnackTmr_s[26] >= 120.0 THEN
        Alm_Escalated[26] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[26] := 0.0;
END_IF;

(* ISA-18.2 Channel 27 (Priority 3): Extruder 5 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[27] THEN
    Alm_ShelveTmr_s[27] := Alm_ShelveTmr_s[27] - dt_s;
    IF Alm_ShelveTmr_s[27] <= 0.0 THEN
        Alm_Shelved[27] := FALSE;
        Alm_ShelveTmr_s[27] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_5) AND (ABS(Grav_MassFlow_SP_5 - Grav_MassFlow_FB_5) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_5))) AND (NOT Alm_Shelved[27]) THEN
    Alm_OnTmr_s[27] := Alm_OnTmr_s[27] + dt_s;
    Alm_OffTmr_s[27] := 0.0;
    IF Alm_OnTmr_s[27] >= 2.50 THEN
        IF NOT Alm_Active[27] THEN
            Alm_Acked[27] := FALSE;
        END_IF;
        Alm_Active[27] := TRUE;
        Alm_Latched[27] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_5 - Grav_MassFlow_FB_5) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_5)) OR Alm_Shelved[27] THEN
    Alm_OffTmr_s[27] := Alm_OffTmr_s[27] + dt_s;
    Alm_OnTmr_s[27] := 0.0;
    IF Alm_OffTmr_s[27] >= 2.00 THEN
        Alm_Active[27] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[27] := MAX(0.0, Alm_OnTmr_s[27] - dt_s);
END_IF;
IF Alm_Active[27] AND (NOT Alm_Acked[27]) THEN
    Alm_UnackTmr_s[27] := Alm_UnackTmr_s[27] + dt_s;
    IF Alm_UnackTmr_s[27] >= 120.0 THEN
        Alm_Escalated[27] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[27] := 0.0;
END_IF;

(* ISA-18.2 Channel 28 (Priority 3): Extruder 6 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[28] THEN
    Alm_ShelveTmr_s[28] := Alm_ShelveTmr_s[28] - dt_s;
    IF Alm_ShelveTmr_s[28] <= 0.0 THEN
        Alm_Shelved[28] := FALSE;
        Alm_ShelveTmr_s[28] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_6) AND (ABS(Grav_MassFlow_SP_6 - Grav_MassFlow_FB_6) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_6))) AND (NOT Alm_Shelved[28]) THEN
    Alm_OnTmr_s[28] := Alm_OnTmr_s[28] + dt_s;
    Alm_OffTmr_s[28] := 0.0;
    IF Alm_OnTmr_s[28] >= 2.50 THEN
        IF NOT Alm_Active[28] THEN
            Alm_Acked[28] := FALSE;
        END_IF;
        Alm_Active[28] := TRUE;
        Alm_Latched[28] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_6 - Grav_MassFlow_FB_6) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_6)) OR Alm_Shelved[28] THEN
    Alm_OffTmr_s[28] := Alm_OffTmr_s[28] + dt_s;
    Alm_OnTmr_s[28] := 0.0;
    IF Alm_OffTmr_s[28] >= 2.00 THEN
        Alm_Active[28] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[28] := MAX(0.0, Alm_OnTmr_s[28] - dt_s);
END_IF;
IF Alm_Active[28] AND (NOT Alm_Acked[28]) THEN
    Alm_UnackTmr_s[28] := Alm_UnackTmr_s[28] + dt_s;
    IF Alm_UnackTmr_s[28] >= 120.0 THEN
        Alm_Escalated[28] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[28] := 0.0;
END_IF;

(* ISA-18.2 Channel 29 (Priority 2): Extruder 7 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[29] THEN
    Alm_ShelveTmr_s[29] := Alm_ShelveTmr_s[29] - dt_s;
    IF Alm_ShelveTmr_s[29] <= 0.0 THEN
        Alm_Shelved[29] := FALSE;
        Alm_ShelveTmr_s[29] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_7) AND (ABS(Grav_MassFlow_SP_7 - Grav_MassFlow_FB_7) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_7))) AND (NOT Alm_Shelved[29]) THEN
    Alm_OnTmr_s[29] := Alm_OnTmr_s[29] + dt_s;
    Alm_OffTmr_s[29] := 0.0;
    IF Alm_OnTmr_s[29] >= 2.50 THEN
        IF NOT Alm_Active[29] THEN
            Alm_Acked[29] := FALSE;
        END_IF;
        Alm_Active[29] := TRUE;
        Alm_Latched[29] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_7 - Grav_MassFlow_FB_7) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_7)) OR Alm_Shelved[29] THEN
    Alm_OffTmr_s[29] := Alm_OffTmr_s[29] + dt_s;
    Alm_OnTmr_s[29] := 0.0;
    IF Alm_OffTmr_s[29] >= 2.00 THEN
        Alm_Active[29] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[29] := MAX(0.0, Alm_OnTmr_s[29] - dt_s);
END_IF;
IF Alm_Active[29] AND (NOT Alm_Acked[29]) THEN
    Alm_UnackTmr_s[29] := Alm_UnackTmr_s[29] + dt_s;
    IF Alm_UnackTmr_s[29] >= 120.0 THEN
        Alm_Escalated[29] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[29] := 0.0;
END_IF;

(* ISA-18.2 Channel 30 (Priority 2): Extruder 8 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[30] THEN
    Alm_ShelveTmr_s[30] := Alm_ShelveTmr_s[30] - dt_s;
    IF Alm_ShelveTmr_s[30] <= 0.0 THEN
        Alm_Shelved[30] := FALSE;
        Alm_ShelveTmr_s[30] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_8) AND (ABS(Grav_MassFlow_SP_8 - Grav_MassFlow_FB_8) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_8))) AND (NOT Alm_Shelved[30]) THEN
    Alm_OnTmr_s[30] := Alm_OnTmr_s[30] + dt_s;
    Alm_OffTmr_s[30] := 0.0;
    IF Alm_OnTmr_s[30] >= 2.50 THEN
        IF NOT Alm_Active[30] THEN
            Alm_Acked[30] := FALSE;
        END_IF;
        Alm_Active[30] := TRUE;
        Alm_Latched[30] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_8 - Grav_MassFlow_FB_8) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_8)) OR Alm_Shelved[30] THEN
    Alm_OffTmr_s[30] := Alm_OffTmr_s[30] + dt_s;
    Alm_OnTmr_s[30] := 0.0;
    IF Alm_OffTmr_s[30] >= 2.00 THEN
        Alm_Active[30] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[30] := MAX(0.0, Alm_OnTmr_s[30] - dt_s);
END_IF;
IF Alm_Active[30] AND (NOT Alm_Acked[30]) THEN
    Alm_UnackTmr_s[30] := Alm_UnackTmr_s[30] + dt_s;
    IF Alm_UnackTmr_s[30] >= 120.0 THEN
        Alm_Escalated[30] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[30] := 0.0;
END_IF;

(* ISA-18.2 Channel 31 (Priority 2): Extruder 9 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[31] THEN
    Alm_ShelveTmr_s[31] := Alm_ShelveTmr_s[31] - dt_s;
    IF Alm_ShelveTmr_s[31] <= 0.0 THEN
        Alm_Shelved[31] := FALSE;
        Alm_ShelveTmr_s[31] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_9) AND (ABS(Grav_MassFlow_SP_9 - Grav_MassFlow_FB_9) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_9))) AND (NOT Alm_Shelved[31]) THEN
    Alm_OnTmr_s[31] := Alm_OnTmr_s[31] + dt_s;
    Alm_OffTmr_s[31] := 0.0;
    IF Alm_OnTmr_s[31] >= 2.50 THEN
        IF NOT Alm_Active[31] THEN
            Alm_Acked[31] := FALSE;
        END_IF;
        Alm_Active[31] := TRUE;
        Alm_Latched[31] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_9 - Grav_MassFlow_FB_9) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_9)) OR Alm_Shelved[31] THEN
    Alm_OffTmr_s[31] := Alm_OffTmr_s[31] + dt_s;
    Alm_OnTmr_s[31] := 0.0;
    IF Alm_OffTmr_s[31] >= 2.00 THEN
        Alm_Active[31] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[31] := MAX(0.0, Alm_OnTmr_s[31] - dt_s);
END_IF;
IF Alm_Active[31] AND (NOT Alm_Acked[31]) THEN
    Alm_UnackTmr_s[31] := Alm_UnackTmr_s[31] + dt_s;
    IF Alm_UnackTmr_s[31] >= 120.0 THEN
        Alm_Escalated[31] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[31] := 0.0;
END_IF;

(* ISA-18.2 Channel 32 (Priority 2): Extruder 1 Screen Changer Delta-P High [>85 bar] *)
IF Alm_Shelved[32] THEN
    Alm_ShelveTmr_s[32] := Alm_ShelveTmr_s[32] - dt_s;
    IF Alm_ShelveTmr_s[32] <= 0.0 THEN
        Alm_Shelved[32] := FALSE;
        Alm_ShelveTmr_s[32] := 0.0;
    END_IF;
END_IF;
IF (Ext_ScreenDiffP_FB_1 >= 85.0) AND (NOT Alm_Shelved[32]) THEN
    Alm_OnTmr_s[32] := Alm_OnTmr_s[32] + dt_s;
    Alm_OffTmr_s[32] := 0.0;
    IF Alm_OnTmr_s[32] >= 1.50 THEN
        IF NOT Alm_Active[32] THEN
            Alm_Acked[32] := FALSE;
        END_IF;
        Alm_Active[32] := TRUE;
        Alm_Latched[32] := TRUE;
    END_IF;
ELSIF (Ext_ScreenDiffP_FB_1 <= 70.0) OR Alm_Shelved[32] THEN
    Alm_OffTmr_s[32] := Alm_OffTmr_s[32] + dt_s;
    Alm_OnTmr_s[32] := 0.0;
    IF Alm_OffTmr_s[32] >= 2.00 THEN
        Alm_Active[32] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[32] := MAX(0.0, Alm_OnTmr_s[32] - dt_s);
END_IF;
IF Alm_Active[32] AND (NOT Alm_Acked[32]) THEN
    Alm_UnackTmr_s[32] := Alm_UnackTmr_s[32] + dt_s;
    IF Alm_UnackTmr_s[32] >= 120.0 THEN
        Alm_Escalated[32] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[32] := 0.0;
END_IF;

(* ISA-18.2 Channel 33 (Priority 2): Extruder 2 Screen Changer Delta-P High [>85 bar] *)
IF Alm_Shelved[33] THEN
    Alm_ShelveTmr_s[33] := Alm_ShelveTmr_s[33] - dt_s;
    IF Alm_ShelveTmr_s[33] <= 0.0 THEN
        Alm_Shelved[33] := FALSE;
        Alm_ShelveTmr_s[33] := 0.0;
    END_IF;
END_IF;
IF (Ext_ScreenDiffP_FB_2 >= 85.0) AND (NOT Alm_Shelved[33]) THEN
    Alm_OnTmr_s[33] := Alm_OnTmr_s[33] + dt_s;
    Alm_OffTmr_s[33] := 0.0;
    IF Alm_OnTmr_s[33] >= 1.50 THEN
        IF NOT Alm_Active[33] THEN
            Alm_Acked[33] := FALSE;
        END_IF;
        Alm_Active[33] := TRUE;
        Alm_Latched[33] := TRUE;
    END_IF;
ELSIF (Ext_ScreenDiffP_FB_2 <= 70.0) OR Alm_Shelved[33] THEN
    Alm_OffTmr_s[33] := Alm_OffTmr_s[33] + dt_s;
    Alm_OnTmr_s[33] := 0.0;
    IF Alm_OffTmr_s[33] >= 2.00 THEN
        Alm_Active[33] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[33] := MAX(0.0, Alm_OnTmr_s[33] - dt_s);
END_IF;
IF Alm_Active[33] AND (NOT Alm_Acked[33]) THEN
    Alm_UnackTmr_s[33] := Alm_UnackTmr_s[33] + dt_s;
    IF Alm_UnackTmr_s[33] >= 120.0 THEN
        Alm_Escalated[33] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[33] := 0.0;
END_IF;

(* ISA-18.2 Channel 34 (Priority 2): Extruder 3 Screen Changer Delta-P High [>85 bar] *)
IF Alm_Shelved[34] THEN
    Alm_ShelveTmr_s[34] := Alm_ShelveTmr_s[34] - dt_s;
    IF Alm_ShelveTmr_s[34] <= 0.0 THEN
        Alm_Shelved[34] := FALSE;
        Alm_ShelveTmr_s[34] := 0.0;
    END_IF;
END_IF;
IF (Ext_ScreenDiffP_FB_3 >= 85.0) AND (NOT Alm_Shelved[34]) THEN
    Alm_OnTmr_s[34] := Alm_OnTmr_s[34] + dt_s;
    Alm_OffTmr_s[34] := 0.0;
    IF Alm_OnTmr_s[34] >= 1.50 THEN
        IF NOT Alm_Active[34] THEN
            Alm_Acked[34] := FALSE;
        END_IF;
        Alm_Active[34] := TRUE;
        Alm_Latched[34] := TRUE;
    END_IF;
ELSIF (Ext_ScreenDiffP_FB_3 <= 70.0) OR Alm_Shelved[34] THEN
    Alm_OffTmr_s[34] := Alm_OffTmr_s[34] + dt_s;
    Alm_OnTmr_s[34] := 0.0;
    IF Alm_OffTmr_s[34] >= 2.00 THEN
        Alm_Active[34] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[34] := MAX(0.0, Alm_OnTmr_s[34] - dt_s);
END_IF;
IF Alm_Active[34] AND (NOT Alm_Acked[34]) THEN
    Alm_UnackTmr_s[34] := Alm_UnackTmr_s[34] + dt_s;
    IF Alm_UnackTmr_s[34] >= 120.0 THEN
        Alm_Escalated[34] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[34] := 0.0;
END_IF;

(* ISA-18.2 Channel 35 (Priority 2): Extruder 4 Screen Changer Delta-P High [>85 bar] *)
IF Alm_Shelved[35] THEN
    Alm_ShelveTmr_s[35] := Alm_ShelveTmr_s[35] - dt_s;
    IF Alm_ShelveTmr_s[35] <= 0.0 THEN
        Alm_Shelved[35] := FALSE;
        Alm_ShelveTmr_s[35] := 0.0;
    END_IF;
END_IF;
IF (Ext_ScreenDiffP_FB_4 >= 85.0) AND (NOT Alm_Shelved[35]) THEN
    Alm_OnTmr_s[35] := Alm_OnTmr_s[35] + dt_s;
    Alm_OffTmr_s[35] := 0.0;
    IF Alm_OnTmr_s[35] >= 1.50 THEN
        IF NOT Alm_Active[35] THEN
            Alm_Acked[35] := FALSE;
        END_IF;
        Alm_Active[35] := TRUE;
        Alm_Latched[35] := TRUE;
    END_IF;
ELSIF (Ext_ScreenDiffP_FB_4 <= 70.0) OR Alm_Shelved[35] THEN
    Alm_OffTmr_s[35] := Alm_OffTmr_s[35] + dt_s;
    Alm_OnTmr_s[35] := 0.0;
    IF Alm_OffTmr_s[35] >= 2.00 THEN
        Alm_Active[35] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[35] := MAX(0.0, Alm_OnTmr_s[35] - dt_s);
END_IF;
IF Alm_Active[35] AND (NOT Alm_Acked[35]) THEN
    Alm_UnackTmr_s[35] := Alm_UnackTmr_s[35] + dt_s;
    IF Alm_UnackTmr_s[35] >= 120.0 THEN
        Alm_Escalated[35] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[35] := 0.0;
END_IF;

(* ISA-18.2 Channel 36 (Priority 2): Extruder 5 Screen Changer Delta-P High [>85 bar] *)
IF Alm_Shelved[36] THEN
    Alm_ShelveTmr_s[36] := Alm_ShelveTmr_s[36] - dt_s;
    IF Alm_ShelveTmr_s[36] <= 0.0 THEN
        Alm_Shelved[36] := FALSE;
        Alm_ShelveTmr_s[36] := 0.0;
    END_IF;
END_IF;
IF (Ext_ScreenDiffP_FB_5 >= 85.0) AND (NOT Alm_Shelved[36]) THEN
    Alm_OnTmr_s[36] := Alm_OnTmr_s[36] + dt_s;
    Alm_OffTmr_s[36] := 0.0;
    IF Alm_OnTmr_s[36] >= 1.50 THEN
        IF NOT Alm_Active[36] THEN
            Alm_Acked[36] := FALSE;
        END_IF;
        Alm_Active[36] := TRUE;
        Alm_Latched[36] := TRUE;
    END_IF;
ELSIF (Ext_ScreenDiffP_FB_5 <= 70.0) OR Alm_Shelved[36] THEN
    Alm_OffTmr_s[36] := Alm_OffTmr_s[36] + dt_s;
    Alm_OnTmr_s[36] := 0.0;
    IF Alm_OffTmr_s[36] >= 2.00 THEN
        Alm_Active[36] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[36] := MAX(0.0, Alm_OnTmr_s[36] - dt_s);
END_IF;
IF Alm_Active[36] AND (NOT Alm_Acked[36]) THEN
    Alm_UnackTmr_s[36] := Alm_UnackTmr_s[36] + dt_s;
    IF Alm_UnackTmr_s[36] >= 120.0 THEN
        Alm_Escalated[36] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[36] := 0.0;
END_IF;

(* ISA-18.2 Channel 37 (Priority 2): Extruder 6 Screen Changer Delta-P High [>85 bar] *)
IF Alm_Shelved[37] THEN
    Alm_ShelveTmr_s[37] := Alm_ShelveTmr_s[37] - dt_s;
    IF Alm_ShelveTmr_s[37] <= 0.0 THEN
        Alm_Shelved[37] := FALSE;
        Alm_ShelveTmr_s[37] := 0.0;
    END_IF;
END_IF;
IF (Ext_ScreenDiffP_FB_6 >= 85.0) AND (NOT Alm_Shelved[37]) THEN
    Alm_OnTmr_s[37] := Alm_OnTmr_s[37] + dt_s;
    Alm_OffTmr_s[37] := 0.0;
    IF Alm_OnTmr_s[37] >= 1.50 THEN
        IF NOT Alm_Active[37] THEN
            Alm_Acked[37] := FALSE;
        END_IF;
        Alm_Active[37] := TRUE;
        Alm_Latched[37] := TRUE;
    END_IF;
ELSIF (Ext_ScreenDiffP_FB_6 <= 70.0) OR Alm_Shelved[37] THEN
    Alm_OffTmr_s[37] := Alm_OffTmr_s[37] + dt_s;
    Alm_OnTmr_s[37] := 0.0;
    IF Alm_OffTmr_s[37] >= 2.00 THEN
        Alm_Active[37] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[37] := MAX(0.0, Alm_OnTmr_s[37] - dt_s);
END_IF;
IF Alm_Active[37] AND (NOT Alm_Acked[37]) THEN
    Alm_UnackTmr_s[37] := Alm_UnackTmr_s[37] + dt_s;
    IF Alm_UnackTmr_s[37] >= 120.0 THEN
        Alm_Escalated[37] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[37] := 0.0;
END_IF;

(* ISA-18.2 Channel 38 (Priority 2): Extruder 7 Screen Changer Delta-P High [>85 bar] *)
IF Alm_Shelved[38] THEN
    Alm_ShelveTmr_s[38] := Alm_ShelveTmr_s[38] - dt_s;
    IF Alm_ShelveTmr_s[38] <= 0.0 THEN
        Alm_Shelved[38] := FALSE;
        Alm_ShelveTmr_s[38] := 0.0;
    END_IF;
END_IF;
IF (Ext_ScreenDiffP_FB_7 >= 85.0) AND (NOT Alm_Shelved[38]) THEN
    Alm_OnTmr_s[38] := Alm_OnTmr_s[38] + dt_s;
    Alm_OffTmr_s[38] := 0.0;
    IF Alm_OnTmr_s[38] >= 1.50 THEN
        IF NOT Alm_Active[38] THEN
            Alm_Acked[38] := FALSE;
        END_IF;
        Alm_Active[38] := TRUE;
        Alm_Latched[38] := TRUE;
    END_IF;
ELSIF (Ext_ScreenDiffP_FB_7 <= 70.0) OR Alm_Shelved[38] THEN
    Alm_OffTmr_s[38] := Alm_OffTmr_s[38] + dt_s;
    Alm_OnTmr_s[38] := 0.0;
    IF Alm_OffTmr_s[38] >= 2.00 THEN
        Alm_Active[38] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[38] := MAX(0.0, Alm_OnTmr_s[38] - dt_s);
END_IF;
IF Alm_Active[38] AND (NOT Alm_Acked[38]) THEN
    Alm_UnackTmr_s[38] := Alm_UnackTmr_s[38] + dt_s;
    IF Alm_UnackTmr_s[38] >= 120.0 THEN
        Alm_Escalated[38] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[38] := 0.0;
END_IF;

(* ISA-18.2 Channel 39 (Priority 2): Extruder 8 Screen Changer Delta-P High [>85 bar] *)
IF Alm_Shelved[39] THEN
    Alm_ShelveTmr_s[39] := Alm_ShelveTmr_s[39] - dt_s;
    IF Alm_ShelveTmr_s[39] <= 0.0 THEN
        Alm_Shelved[39] := FALSE;
        Alm_ShelveTmr_s[39] := 0.0;
    END_IF;
END_IF;
IF (Ext_ScreenDiffP_FB_8 >= 85.0) AND (NOT Alm_Shelved[39]) THEN
    Alm_OnTmr_s[39] := Alm_OnTmr_s[39] + dt_s;
    Alm_OffTmr_s[39] := 0.0;
    IF Alm_OnTmr_s[39] >= 1.50 THEN
        IF NOT Alm_Active[39] THEN
            Alm_Acked[39] := FALSE;
        END_IF;
        Alm_Active[39] := TRUE;
        Alm_Latched[39] := TRUE;
    END_IF;
ELSIF (Ext_ScreenDiffP_FB_8 <= 70.0) OR Alm_Shelved[39] THEN
    Alm_OffTmr_s[39] := Alm_OffTmr_s[39] + dt_s;
    Alm_OnTmr_s[39] := 0.0;
    IF Alm_OffTmr_s[39] >= 2.00 THEN
        Alm_Active[39] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[39] := MAX(0.0, Alm_OnTmr_s[39] - dt_s);
END_IF;
IF Alm_Active[39] AND (NOT Alm_Acked[39]) THEN
    Alm_UnackTmr_s[39] := Alm_UnackTmr_s[39] + dt_s;
    IF Alm_UnackTmr_s[39] >= 120.0 THEN
        Alm_Escalated[39] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[39] := 0.0;
END_IF;

(* ISA-18.2 Channel 40 (Priority 2): Extruder 9 Screen Changer Delta-P High [>85 bar] *)
IF Alm_Shelved[40] THEN
    Alm_ShelveTmr_s[40] := Alm_ShelveTmr_s[40] - dt_s;
    IF Alm_ShelveTmr_s[40] <= 0.0 THEN
        Alm_Shelved[40] := FALSE;
        Alm_ShelveTmr_s[40] := 0.0;
    END_IF;
END_IF;
IF (Ext_ScreenDiffP_FB_9 >= 85.0) AND (NOT Alm_Shelved[40]) THEN
    Alm_OnTmr_s[40] := Alm_OnTmr_s[40] + dt_s;
    Alm_OffTmr_s[40] := 0.0;
    IF Alm_OnTmr_s[40] >= 1.50 THEN
        IF NOT Alm_Active[40] THEN
            Alm_Acked[40] := FALSE;
        END_IF;
        Alm_Active[40] := TRUE;
        Alm_Latched[40] := TRUE;
    END_IF;
ELSIF (Ext_ScreenDiffP_FB_9 <= 70.0) OR Alm_Shelved[40] THEN
    Alm_OffTmr_s[40] := Alm_OffTmr_s[40] + dt_s;
    Alm_OnTmr_s[40] := 0.0;
    IF Alm_OffTmr_s[40] >= 2.00 THEN
        Alm_Active[40] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[40] := MAX(0.0, Alm_OnTmr_s[40] - dt_s);
END_IF;
IF Alm_Active[40] AND (NOT Alm_Acked[40]) THEN
    Alm_UnackTmr_s[40] := Alm_UnackTmr_s[40] + dt_s;
    IF Alm_UnackTmr_s[40] >= 120.0 THEN
        Alm_Escalated[40] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[40] := 0.0;
END_IF;

(* ISA-18.2 Channel 41 (Priority 4): IBC Bubble Overpressure HH [>950 Pa] *)
IF Alm_Shelved[41] THEN
    Alm_ShelveTmr_s[41] := Alm_ShelveTmr_s[41] - dt_s;
    IF Alm_ShelveTmr_s[41] <= 0.0 THEN
        Alm_Shelved[41] := FALSE;
        Alm_ShelveTmr_s[41] := 0.0;
    END_IF;
END_IF;
IF (Voted_IBCPress_Pa >= 950.0) AND (NOT Alm_Shelved[41]) THEN
    Alm_OnTmr_s[41] := Alm_OnTmr_s[41] + dt_s;
    Alm_OffTmr_s[41] := 0.0;
    IF Alm_OnTmr_s[41] >= 0.30 THEN
        IF NOT Alm_Active[41] THEN
            Alm_Acked[41] := FALSE;
        END_IF;
        Alm_Active[41] := TRUE;
        Alm_Latched[41] := TRUE;
    END_IF;
ELSIF (Voted_IBCPress_Pa <= 850.0) OR Alm_Shelved[41] THEN
    Alm_OffTmr_s[41] := Alm_OffTmr_s[41] + dt_s;
    Alm_OnTmr_s[41] := 0.0;
    IF Alm_OffTmr_s[41] >= 1.00 THEN
        Alm_Active[41] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[41] := MAX(0.0, Alm_OnTmr_s[41] - dt_s);
END_IF;
IF Alm_Active[41] AND (NOT Alm_Acked[41]) THEN
    Alm_UnackTmr_s[41] := Alm_UnackTmr_s[41] + dt_s;
    IF Alm_UnackTmr_s[41] >= 120.0 THEN
        Alm_Escalated[41] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[41] := 0.0;
END_IF;

(* ISA-18.2 Channel 42 (Priority 3): IBC Bubble Underpressure LL [<80 Pa] (In Run) *)
IF Alm_Shelved[42] THEN
    Alm_ShelveTmr_s[42] := Alm_ShelveTmr_s[42] - dt_s;
    IF Alm_ShelveTmr_s[42] <= 0.0 THEN
        Alm_Shelved[42] := FALSE;
        Alm_ShelveTmr_s[42] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (Voted_IBCPress_Pa <= 80.0)) AND (NOT Alm_Shelved[42]) THEN
    Alm_OnTmr_s[42] := Alm_OnTmr_s[42] + dt_s;
    Alm_OffTmr_s[42] := 0.0;
    IF Alm_OnTmr_s[42] >= 0.80 THEN
        IF NOT Alm_Active[42] THEN
            Alm_Acked[42] := FALSE;
        END_IF;
        Alm_Active[42] := TRUE;
        Alm_Latched[42] := TRUE;
    END_IF;
ELSIF (Voted_IBCPress_Pa >= 130.0) OR Alm_Shelved[42] THEN
    Alm_OffTmr_s[42] := Alm_OffTmr_s[42] + dt_s;
    Alm_OnTmr_s[42] := 0.0;
    IF Alm_OffTmr_s[42] >= 1.50 THEN
        Alm_Active[42] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[42] := MAX(0.0, Alm_OnTmr_s[42] - dt_s);
END_IF;
IF Alm_Active[42] AND (NOT Alm_Acked[42]) THEN
    Alm_UnackTmr_s[42] := Alm_UnackTmr_s[42] + dt_s;
    IF Alm_UnackTmr_s[42] >= 120.0 THEN
        Alm_Escalated[42] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[42] := 0.0;
END_IF;

(* ISA-18.2 Channel 43 (Priority 3): Bubble Diameter Deviation [>35 mm] *)
IF Alm_Shelved[43] THEN
    Alm_ShelveTmr_s[43] := Alm_ShelveTmr_s[43] - dt_s;
    IF Alm_ShelveTmr_s[43] <= 0.0 THEN
        Alm_Shelved[43] := FALSE;
        Alm_ShelveTmr_s[43] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (ABS(Voted_BubbleDia_mm - ((2.0 * Target_Layflat_mm) / PI_CONST)) >= 35.0)) AND (NOT Alm_Shelved[43]) THEN
    Alm_OnTmr_s[43] := Alm_OnTmr_s[43] + dt_s;
    Alm_OffTmr_s[43] := 0.0;
    IF Alm_OnTmr_s[43] >= 2.00 THEN
        IF NOT Alm_Active[43] THEN
            Alm_Acked[43] := FALSE;
        END_IF;
        Alm_Active[43] := TRUE;
        Alm_Latched[43] := TRUE;
    END_IF;
ELSIF (ABS(Voted_BubbleDia_mm - ((2.0 * Target_Layflat_mm) / PI_CONST)) <= 18.0) OR Alm_Shelved[43] THEN
    Alm_OffTmr_s[43] := Alm_OffTmr_s[43] + dt_s;
    Alm_OnTmr_s[43] := 0.0;
    IF Alm_OffTmr_s[43] >= 2.00 THEN
        Alm_Active[43] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[43] := MAX(0.0, Alm_OnTmr_s[43] - dt_s);
END_IF;
IF Alm_Active[43] AND (NOT Alm_Acked[43]) THEN
    Alm_UnackTmr_s[43] := Alm_UnackTmr_s[43] + dt_s;
    IF Alm_UnackTmr_s[43] >= 120.0 THEN
        Alm_Escalated[43] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[43] := 0.0;
END_IF;

(* ISA-18.2 Channel 44 (Priority 2): 2-Sigma Circumferential Gauge Variation H [>4.5%] *)
IF Alm_Shelved[44] THEN
    Alm_ShelveTmr_s[44] := Alm_ShelveTmr_s[44] - dt_s;
    IF Alm_ShelveTmr_s[44] <= 0.0 THEN
        Alm_Shelved[44] := FALSE;
        Alm_ShelveTmr_s[44] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (Obs_TwoSigmaGauge_pct >= 4.5)) AND (NOT Alm_Shelved[44]) THEN
    Alm_OnTmr_s[44] := Alm_OnTmr_s[44] + dt_s;
    Alm_OffTmr_s[44] := 0.0;
    IF Alm_OnTmr_s[44] >= 3.00 THEN
        IF NOT Alm_Active[44] THEN
            Alm_Acked[44] := FALSE;
        END_IF;
        Alm_Active[44] := TRUE;
        Alm_Latched[44] := TRUE;
    END_IF;
ELSIF (Obs_TwoSigmaGauge_pct <= 3.5) OR Alm_Shelved[44] THEN
    Alm_OffTmr_s[44] := Alm_OffTmr_s[44] + dt_s;
    Alm_OnTmr_s[44] := 0.0;
    IF Alm_OffTmr_s[44] >= 3.00 THEN
        Alm_Active[44] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[44] := MAX(0.0, Alm_OnTmr_s[44] - dt_s);
END_IF;
IF Alm_Active[44] AND (NOT Alm_Acked[44]) THEN
    Alm_UnackTmr_s[44] := Alm_UnackTmr_s[44] + dt_s;
    IF Alm_UnackTmr_s[44] >= 120.0 THEN
        Alm_Escalated[44] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[44] := 0.0;
END_IF;

(* ISA-18.2 Channel 45 (Priority 3): 2-Sigma Circumferential Gauge Variation HH [>7.0%] *)
IF Alm_Shelved[45] THEN
    Alm_ShelveTmr_s[45] := Alm_ShelveTmr_s[45] - dt_s;
    IF Alm_ShelveTmr_s[45] <= 0.0 THEN
        Alm_Shelved[45] := FALSE;
        Alm_ShelveTmr_s[45] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (Obs_TwoSigmaGauge_pct >= 7.0)) AND (NOT Alm_Shelved[45]) THEN
    Alm_OnTmr_s[45] := Alm_OnTmr_s[45] + dt_s;
    Alm_OffTmr_s[45] := 0.0;
    IF Alm_OnTmr_s[45] >= 2.00 THEN
        IF NOT Alm_Active[45] THEN
            Alm_Acked[45] := FALSE;
        END_IF;
        Alm_Active[45] := TRUE;
        Alm_Latched[45] := TRUE;
    END_IF;
ELSIF (Obs_TwoSigmaGauge_pct <= 5.5) OR Alm_Shelved[45] THEN
    Alm_OffTmr_s[45] := Alm_OffTmr_s[45] + dt_s;
    Alm_OnTmr_s[45] := 0.0;
    IF Alm_OffTmr_s[45] >= 3.00 THEN
        Alm_Active[45] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[45] := MAX(0.0, Alm_OnTmr_s[45] - dt_s);
END_IF;
IF Alm_Active[45] AND (NOT Alm_Acked[45]) THEN
    Alm_UnackTmr_s[45] := Alm_UnackTmr_s[45] + dt_s;
    IF Alm_UnackTmr_s[45] >= 120.0 THEN
        Alm_Escalated[45] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[45] := 0.0;
END_IF;

(* ISA-18.2 Channel 46 (Priority 2): Frost-Line Height Optical Drift [>95 mm] *)
IF Alm_Shelved[46] THEN
    Alm_ShelveTmr_s[46] := Alm_ShelveTmr_s[46] - dt_s;
    IF Alm_ShelveTmr_s[46] <= 0.0 THEN
        Alm_Shelved[46] := FALSE;
        Alm_ShelveTmr_s[46] := 0.0;
    END_IF;
END_IF;
IF ((PackML_State = 6) AND (ABS(AirRing_FrostLine_FB_mm - Target_FrostLine_mm) >= 95.0)) AND (NOT Alm_Shelved[46]) THEN
    Alm_OnTmr_s[46] := Alm_OnTmr_s[46] + dt_s;
    Alm_OffTmr_s[46] := 0.0;
    IF Alm_OnTmr_s[46] >= 3.00 THEN
        IF NOT Alm_Active[46] THEN
            Alm_Acked[46] := FALSE;
        END_IF;
        Alm_Active[46] := TRUE;
        Alm_Latched[46] := TRUE;
    END_IF;
ELSIF (ABS(AirRing_FrostLine_FB_mm - Target_FrostLine_mm) <= 50.0) OR Alm_Shelved[46] THEN
    Alm_OffTmr_s[46] := Alm_OffTmr_s[46] + dt_s;
    Alm_OnTmr_s[46] := 0.0;
    IF Alm_OffTmr_s[46] >= 3.00 THEN
        Alm_Active[46] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[46] := MAX(0.0, Alm_OnTmr_s[46] - dt_s);
END_IF;
IF Alm_Active[46] AND (NOT Alm_Acked[46]) THEN
    Alm_UnackTmr_s[46] := Alm_UnackTmr_s[46] + dt_s;
    IF Alm_UnackTmr_s[46] >= 120.0 THEN
        Alm_Escalated[46] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[46] := 0.0;
END_IF;

(* ISA-18.2 Channel 47 (Priority 3): Haul-Off Web Tension High [>750 N] *)
IF Alm_Shelved[47] THEN
    Alm_ShelveTmr_s[47] := Alm_ShelveTmr_s[47] - dt_s;
    IF Alm_ShelveTmr_s[47] <= 0.0 THEN
        Alm_Shelved[47] := FALSE;
        Alm_ShelveTmr_s[47] := 0.0;
    END_IF;
END_IF;
IF (HaulOff_WebTension_FB_N >= 750.0) AND (NOT Alm_Shelved[47]) THEN
    Alm_OnTmr_s[47] := Alm_OnTmr_s[47] + dt_s;
    Alm_OffTmr_s[47] := 0.0;
    IF Alm_OnTmr_s[47] >= 0.50 THEN
        IF NOT Alm_Active[47] THEN
            Alm_Acked[47] := FALSE;
        END_IF;
        Alm_Active[47] := TRUE;
        Alm_Latched[47] := TRUE;
    END_IF;
ELSIF (HaulOff_WebTension_FB_N <= 680.0) OR Alm_Shelved[47] THEN
    Alm_OffTmr_s[47] := Alm_OffTmr_s[47] + dt_s;
    Alm_OnTmr_s[47] := 0.0;
    IF Alm_OffTmr_s[47] >= 1.50 THEN
        Alm_Active[47] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[47] := MAX(0.0, Alm_OnTmr_s[47] - dt_s);
END_IF;
IF Alm_Active[47] AND (NOT Alm_Acked[47]) THEN
    Alm_UnackTmr_s[47] := Alm_UnackTmr_s[47] + dt_s;
    IF Alm_UnackTmr_s[47] >= 120.0 THEN
        Alm_Escalated[47] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[47] := 0.0;
END_IF;

(* ISA-18.2 Channel 48 (Priority 1): TMR 2oo3 Sensor Triad Degraded (<3 Channels) *)
IF Alm_Shelved[48] THEN
    Alm_ShelveTmr_s[48] := Alm_ShelveTmr_s[48] - dt_s;
    IF Alm_ShelveTmr_s[48] <= 0.0 THEN
        Alm_Shelved[48] := FALSE;
        Alm_ShelveTmr_s[48] := 0.0;
    END_IF;
END_IF;
IF (TMR_DiePress_DegradedAlarm OR TMR_IBCPress_DegradedAlarm OR TMR_LineSpeed_DegradedAlarm OR TMR_BubbleDia_DegradedAlarm) AND (NOT Alm_Shelved[48]) THEN
    Alm_OnTmr_s[48] := Alm_OnTmr_s[48] + dt_s;
    Alm_OffTmr_s[48] := 0.0;
    IF Alm_OnTmr_s[48] >= 0.20 THEN
        IF NOT Alm_Active[48] THEN
            Alm_Acked[48] := FALSE;
        END_IF;
        Alm_Active[48] := TRUE;
        Alm_Latched[48] := TRUE;
    END_IF;
ELSIF ((NOT TMR_DiePress_DegradedAlarm) AND (NOT TMR_IBCPress_DegradedAlarm) AND (NOT TMR_LineSpeed_DegradedAlarm) AND (NOT TMR_BubbleDia_DegradedAlarm)) OR Alm_Shelved[48] THEN
    Alm_OffTmr_s[48] := Alm_OffTmr_s[48] + dt_s;
    Alm_OnTmr_s[48] := 0.0;
    IF Alm_OffTmr_s[48] >= 1.00 THEN
        Alm_Active[48] := FALSE;
    END_IF;
ELSE
    Alm_OnTmr_s[48] := MAX(0.0, Alm_OnTmr_s[48] - dt_s);
END_IF;
IF Alm_Active[48] AND (NOT Alm_Acked[48]) THEN
    Alm_UnackTmr_s[48] := Alm_UnackTmr_s[48] + dt_s;
    IF Alm_UnackTmr_s[48] >= 120.0 THEN
        Alm_Escalated[48] := TRUE;
    END_IF;
ELSE
    Alm_UnackTmr_s[48] := 0.0;
END_IF;

(* =================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e DUAL-CHANNEL INTERLOCKS *)
(* =================================================================================================== *)
(* --- 6.1 Dual-Channel Discrepancy Diagnostics (Max 150 ms Cross-Channel Skew) --- *)
IF SIF_EStop_ChA <> SIF_EStop_ChB THEN
    SIS_EStop_DiscrepTmr_s := SIS_EStop_DiscrepTmr_s + dt_s;
ELSE
    SIS_EStop_DiscrepTmr_s := 0.0;
END_IF;
IF SIF_DieOverPress_ChA <> SIF_DieOverPress_ChB THEN
    SIS_DiePress_DiscrepTmr_s := SIS_DiePress_DiscrepTmr_s + dt_s;
ELSE
    SIS_DiePress_DiscrepTmr_s := 0.0;
END_IF;
IF SIF_NipGuardDoor_ChA <> SIF_NipGuardDoor_ChB THEN
    SIS_NipDoor_DiscrepTmr_s := SIS_NipDoor_DiscrepTmr_s + dt_s;
ELSE
    SIS_NipDoor_DiscrepTmr_s := 0.0;
END_IF;
IF SIF_ThermalRunaway_ChA <> SIF_ThermalRunaway_ChB THEN
    SIS_ThermRun_DiscrepTmr_s := SIS_ThermRun_DiscrepTmr_s + dt_s;
ELSE
    SIS_ThermRun_DiscrepTmr_s := 0.0;
END_IF;

(* --- 6.2 Cat 4 / PL e Safety Trip Latching --- *)
IF (NOT SIF_EStop_ChA) OR (NOT SIF_EStop_ChB) THEN
    SIS_Latch_EStop := TRUE;
END_IF;
IF (NOT SIF_DieOverPress_ChA) OR (NOT SIF_DieOverPress_ChB) OR (Voted_DiePress_bar >= 510.0) THEN
    SIS_Latch_DieOverPress := TRUE;
END_IF;
IF (NOT SIF_NipGuardDoor_ChA) OR (NOT SIF_NipGuardDoor_ChB) THEN
    SIS_Latch_NipGuard := TRUE;
END_IF;
IF (NOT SIF_ThermalRunaway_ChA) OR (NOT SIF_ThermalRunaway_ChB) OR (Obs_EVOH_MeltTemp_C >= 265.0) THEN
    SIS_Latch_ThermRunaway := TRUE;
END_IF;
IF (SIS_EStop_DiscrepTmr_s >= 0.15) OR (SIS_DiePress_DiscrepTmr_s >= 0.15) OR (SIS_NipDoor_DiscrepTmr_s >= 0.15) OR (SIS_ThermRun_DiscrepTmr_s >= 0.15) THEN
    SIS_Latch_Discrepancy := TRUE;
END_IF;

(* External Device Monitoring (EDM) Contactor Feedback Verification *)
IF ((NOT SIS_DriveSTO_En) AND SIF_EDM_DriveSTO_FB) OR ((NOT SIS_HeaterContactor_En) AND SIF_EDM_HeaterCont_FB) THEN
    SIS_EDM_FaultTmr_s := SIS_EDM_FaultTmr_s + dt_s;
    IF SIS_EDM_FaultTmr_s >= 0.25 THEN
        SIS_Latch_EDMFault := TRUE;
    END_IF;
ELSE
    SIS_EDM_FaultTmr_s := 0.0;
END_IF;

(* --- 6.3 Monitored Rising-Edge Safety Reset (Requires All Hardware Healthy) --- *)
IF SIF_SafetyReset_PB AND (NOT SIS_ResetPB_Prev) THEN
    IF SIF_EStop_ChA AND SIF_EStop_ChB AND SIF_DieOverPress_ChA AND SIF_DieOverPress_ChB AND
       SIF_NipGuardDoor_ChA AND SIF_NipGuardDoor_ChB AND SIF_ThermalRunaway_ChA AND SIF_ThermalRunaway_ChB AND
       (Voted_DiePress_bar < 450.0) AND (Obs_EVOH_MeltTemp_C < 245.0) THEN
        SIS_Latch_EStop := FALSE;
        SIS_Latch_DieOverPress := FALSE;
        SIS_Latch_NipGuard := FALSE;
        SIS_Latch_ThermRunaway := FALSE;
        SIS_Latch_Discrepancy := FALSE;
        SIS_Latch_EDMFault := FALSE;
    END_IF;
END_IF;
SIS_ResetPB_Prev := SIF_SafetyReset_PB;

SIS_SafeStop_Active := SIS_Latch_EStop OR SIS_Latch_DieOverPress OR SIS_Latch_NipGuard OR
                       SIS_Latch_ThermRunaway OR SIS_Latch_Discrepancy OR SIS_Latch_EDMFault;
SIS_ResetRequired := SIS_SafeStop_Active;
SIS_DriveSTO_En := NOT SIS_SafeStop_Active;
SIS_HeaterContactor_En := (NOT SIS_SafeStop_Active) AND (NOT SIS_Latch_ThermRunaway);

SIS_TripReasonCode := 16#00000000;
IF SIS_Latch_EStop THEN SIS_TripReasonCode := SIS_TripReasonCode OR 16#00000001; END_IF;
IF SIS_Latch_DieOverPress THEN SIS_TripReasonCode := SIS_TripReasonCode OR 16#00000002; END_IF;
IF SIS_Latch_NipGuard THEN SIS_TripReasonCode := SIS_TripReasonCode OR 16#00000004; END_IF;
IF SIS_Latch_ThermRunaway THEN SIS_TripReasonCode := SIS_TripReasonCode OR 16#00000008; END_IF;
IF SIS_Latch_Discrepancy THEN SIS_TripReasonCode := SIS_TripReasonCode OR 16#00000010; END_IF;
IF SIS_Latch_EDMFault THEN SIS_TripReasonCode := SIS_TripReasonCode OR 16#00000020; END_IF;

(* =================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, ENERGY KPIs & ROLLING 50-ROLL SPC (Cp / Cpk)       *)
(* =================================================================================================== *)
(* --- 7.1 Specific Extrusion Energy Calculation [kWh/kg] --- *)
TotalElectricalPower_kW :=
    ((Ext_MotorCurrent_FB_1 + Ext_MotorCurrent_FB_2 + Ext_MotorCurrent_FB_3 +
      Ext_MotorCurrent_FB_4 + Ext_MotorCurrent_FB_5 + Ext_MotorCurrent_FB_6 +
      Ext_MotorCurrent_FB_7 + Ext_MotorCurrent_FB_8 + Ext_MotorCurrent_FB_9) * 0.6928 * 0.92) +
    (0.08 * (IBC_SupplyVFD_Cmd_pct + IBC_ExhaustVFD_Cmd_pct + AirRing_BlowerVFD_Cmd_pct));
IF Obs_TotalThroughput_kgh > 5.0 THEN
    Obs_SpecificEnergy_kWhkg := TotalElectricalPower_kW / Obs_TotalThroughput_kgh;
ELSE
    Obs_SpecificEnergy_kWhkg := 0.0;
END_IF;

(* --- 7.2 Rolling 50-Roll Statistical Process Control (Cp & Cpk) Capability Buffer --- *)
IF (PackML_State = 6) AND (Obs_MeanGauge_um > 5.0) THEN
    SPC_CurrRollSum_um := SPC_CurrRollSum_um + Obs_MeanGauge_um;
    SPC_CurrRollSumSq_um2 := SPC_CurrRollSumSq_um2 + (Obs_MeanGauge_um * Obs_MeanGauge_um) + Prof_Variance_um2;
    SPC_CurrRollSamples := SPC_CurrRollSamples + 1;
END_IF;

IF Cmd_RollChangeover_Trigger AND (NOT PackML_CmdRoll_Prev) AND (SPC_CurrRollSamples > 10) THEN
    SPC_RollMeanBuf_um[SPC_WriteIdx] := SPC_CurrRollSum_um / UDINT_TO_REAL(SPC_CurrRollSamples);
    SPC_RollStdBuf_um[SPC_WriteIdx] := SQRT(MAX(0.01, (SPC_CurrRollSumSq_um2 / UDINT_TO_REAL(SPC_CurrRollSamples)) - (SPC_RollMeanBuf_um[SPC_WriteIdx] * SPC_RollMeanBuf_um[SPC_WriteIdx])));
    SPC_WriteIdx := (SPC_WriteIdx MOD 50) + 1;
    IF SPC_ValidCount < 50 THEN
        SPC_ValidCount := SPC_ValidCount + 1;
    END_IF;
    SPC_CompletedRolls_Count := SPC_CompletedRolls_Count + 1;
    SPC_CurrRollSum_um := 0.0;
    SPC_CurrRollSumSq_um2 := 0.0;
    SPC_CurrRollSamples := 0;
END_IF;
PackML_CmdRoll_Prev := Cmd_RollChangeover_Trigger;

IF SPC_ValidCount >= 2 THEN
    SPC_RollingMean_um := 0.0;
    SPC_RollingStdDev_um := 0.0;
    FOR i := 1 TO SPC_ValidCount DO
        SPC_RollingMean_um := SPC_RollingMean_um + SPC_RollMeanBuf_um[i];
        SPC_RollingStdDev_um := SPC_RollingStdDev_um + SPC_RollStdBuf_um[i];
    END_FOR;
    SPC_RollingMean_um := SPC_RollingMean_um / INT_TO_REAL(SPC_ValidCount);
    SPC_RollingStdDev_um := MAX(0.05, SPC_RollingStdDev_um / INT_TO_REAL(SPC_ValidCount));
    SPC_Cp_Index := (2.0 * Target_GaugeSpecTol_um) / (6.0 * SPC_RollingStdDev_um);
    SPC_Cpk_Index := MIN((Target_TotalGauge_um + Target_GaugeSpecTol_um - SPC_RollingMean_um), (SPC_RollingMean_um - (Target_TotalGauge_um - Target_GaugeSpecTol_um))) / (3.0 * SPC_RollingStdDev_um);
ELSE
    SPC_RollingMean_um := Obs_MeanGauge_um;
    SPC_RollingStdDev_um := MAX(0.05, Prof_StdDev_um);
    SPC_Cp_Index := (2.0 * Target_GaugeSpecTol_um) / (6.0 * SPC_RollingStdDev_um);
    SPC_Cpk_Index := MIN((Target_TotalGauge_um + Target_GaugeSpecTol_um - SPC_RollingMean_um), (SPC_RollingMean_um - (Target_TotalGauge_um - Target_GaugeSpecTol_um))) / (3.0 * SPC_RollingStdDev_um);
END_IF;

(* --- 7.3 32-Bit Bit-Packed Industrial Telemetry & Status Registers --- *)
StatWord_System_DW := INT_TO_DWORD(PackML_State AND 16#001F);
IF Line_ReadyForProduction THEN StatWord_System_DW := StatWord_System_DW OR 16#00000100; END_IF;
IF Line_RunningExecute THEN StatWord_System_DW := StatWord_System_DW OR 16#00000200; END_IF;
IF AllZones_SoakReady THEN StatWord_System_DW := StatWord_System_DW OR 16#00000400; END_IF;
IF Cmd_MPC_Enable AND (MPC_ActiveIter > 0) THEN StatWord_System_DW := StatWord_System_DW OR 16#00000800; END_IF;
IF Cmd_GaugeProfile_Enable AND (PackML_State = 6) THEN StatWord_System_DW := StatWord_System_DW OR 16#00001000; END_IF;
IF Cmd_IBC_ClosedLoop_Enable THEN StatWord_System_DW := StatWord_System_DW OR 16#00002000; END_IF;
IF Cmd_Oscillation_Enable THEN StatWord_System_DW := StatWord_System_DW OR 16#00004000; END_IF;
IF SIS_SafeStop_Active THEN StatWord_System_DW := StatWord_System_DW OR 16#80000000; END_IF;

StatWord_Extruders_DW := 16#00000000;
IF Ext_DriveReady_1 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#1; END_IF;
IF Grav_RefillActive_1 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#10000; END_IF;
IF Ext_DriveReady_2 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#2; END_IF;
IF Grav_RefillActive_2 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#20000; END_IF;
IF Ext_DriveReady_3 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#4; END_IF;
IF Grav_RefillActive_3 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#40000; END_IF;
IF Ext_DriveReady_4 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#8; END_IF;
IF Grav_RefillActive_4 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#80000; END_IF;
IF Ext_DriveReady_5 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#10; END_IF;
IF Grav_RefillActive_5 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#100000; END_IF;
IF Ext_DriveReady_6 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#20; END_IF;
IF Grav_RefillActive_6 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#200000; END_IF;
IF Ext_DriveReady_7 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#40; END_IF;
IF Grav_RefillActive_7 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#400000; END_IF;
IF Ext_DriveReady_8 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#80; END_IF;
IF Grav_RefillActive_8 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#800000; END_IF;
IF Ext_DriveReady_9 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#100; END_IF;
IF Grav_RefillActive_9 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR 16#1000000; END_IF;

StatWord_IBC_Gauge_DW := 16#00000000;
IF Obs_TwoSigmaGauge_pct <= 2.5 THEN StatWord_IBC_Gauge_DW := StatWord_IBC_Gauge_DW OR 16#00000001; END_IF;
IF SPC_Cpk_Index >= 1.33 THEN StatWord_IBC_Gauge_DW := StatWord_IBC_Gauge_DW OR 16#00000002; END_IF;
IF HaulOff_OscDir > 0 THEN StatWord_IBC_Gauge_DW := StatWord_IBC_Gauge_DW OR 16#00000004; END_IF;
IF GaugeScan_SyncPulse THEN StatWord_IBC_Gauge_DW := StatWord_IBC_Gauge_DW OR 16#00000008; END_IF;

StatWord_TMR_Health_DW := INT_TO_DWORD(TMR_DiePress_Mode) OR SHL(INT_TO_DWORD(TMR_IBCPress_Mode), 4) OR SHL(INT_TO_DWORD(TMR_LineSpeed_Mode), 8) OR SHL(INT_TO_DWORD(TMR_BubbleDia_Mode), 12);

AlarmWord_Crit_DW := 16#00000000;
AlarmWord_Warn_DW := 16#00000000;
ISA18_ActiveAlarmCount := 0;
ISA18_HighestPriority := 0;
FOR i := 1 TO 48 DO
    IF Alm_Active[i] OR Alm_Latched[i] THEN
        ISA18_ActiveAlarmCount := ISA18_ActiveAlarmCount + 1;
        IF Alm_Priority[i] > ISA18_HighestPriority THEN
            ISA18_HighestPriority := Alm_Priority[i];
        END_IF;
        IF Alm_Escalated[i] AND (ISA18_HighestPriority < 4) THEN
            ISA18_HighestPriority := Alm_Priority[i] + 1;
        END_IF;
        IF i <= 32 THEN
            AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(16#00000001, i - 1);
        ELSE
            AlarmWord_Warn_DW := AlarmWord_Warn_DW OR SHL(16#00000001, i - 33);
        END_IF;
    END_IF;
END_FOR;

END_FUNCTION_BLOCK