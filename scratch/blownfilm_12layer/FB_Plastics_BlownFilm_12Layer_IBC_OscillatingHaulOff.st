FUNCTION_BLOCK FB_Plastics_BlownFilm_12Layer_IBC_OscillatingHaulOff
(*
====================================================================================================
 LUMINA CYBER-PHYSICAL INDUSTRIAL AUTOMATION ENGINE — V7 MAX-PERSONA REFERENCE ARCHITECTURE
====================================================================================================
 Function Block : FB_Plastics_BlownFilm_12Layer_IBC_OscillatingHaulOff
 Domain         : Plastics & Polymer Processing — 12-Layer Barrier Blown Film Co-Extrusion
 Target Asset   : 12-Layer High-Barrier Blown Film Co-Extrusion Line
                  - 12 Direct-Drive Servo Co-Extruders (Extruders 01..12: Skin/Tie/PA/EVOH/PA/Tie/Plastomer)
                  - 12 Gravimetric Loss-in-Weight (LIW) Continuous Dosing Hoppers [kg/h]
                  - 74-Zone Precision Thermal Control (Extruder Barrels, Adapters, Die Spiral Channels) [deg C]
                  - 12-Layer Spiral Mandrel Co-Extrusion Die with Radial Melt Temperature Observer [deg C]
                  - Dual-Lip Air Ring with 128 Segmented Thermal Actuators for 2-Sigma Gauge Control [um]
                  - Internal Bubble Cooling (IBC) Dynamic Ultrasonic Cage Airflow Balancing [mm], [Pa], [m3/h]
                  - 360-Degree Oscillating Reversing Haul-Off with Dynamic Web Tension Balancing [deg], [m/min], [N]
                  - Non-Contact Capacitive / Gamma Gauge Scanner with 128 Circ-Sectors [um]
 Standards      : IEC 61131-3 (ST), ISA-TR88.00.02 (PackML 17-State), ANSI/ISA-18.2 (Alarms),
                  IEC 61508 / ISO 13849-1 Category 4 PL e (SIS/SIF), 2oo3 TMR Voting
 Control Loops  : 8x8 Discrete Cyber-Physical State-Space Observer + Unrolled N=8 PGD-MPC
                  + 128-Zone Profile Decoupling + IBC Cage Airflow Balancing + Haul-Off Tension S-Curve
====================================================================================================
*)

VAR_INPUT
    (* --- 1. System Deterministic Clock & PackML Operator Supervisory Commands --- *)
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
    Cmd_Oscillation_Enable      : BOOL  := TRUE;        (* Enable 360-degree reversing haul-off oscillation [-] *)
    Cmd_IBC_ClosedLoop_Enable   : BOOL  := TRUE;        (* Enable closed-loop IBC diameter & cage airflow balancing [-] *)
    Cmd_TurningBarAir_Enable    : BOOL  := TRUE;        (* Enable turning bar dynamic air-cushion flotation [-] *)

    (* --- 2. Recipe & Global Extrusion Production Setpoints --- *)
    Recipe_ID                   : DINT  := 12001;       (* Active 12-layer barrier formulation recipe ID [-] *)
    Target_TotalGauge_um        : LREAL := 95.0;        (* Target total composite film thickness [um] *)
    Target_Layflat_mm           : LREAL := 2200.0;      (* Target collapsed tubular layflat width [mm] *)
    Target_DieDiameter_mm       : LREAL := 550.0;       (* 12-layer spiral mandrel die lip diameter [mm] *)
    Target_LineSpeed_mpm        : LREAL := 75.0;        (* Target primary nip haul-off web velocity [m/min] *)
    Target_TotalThroughput_kgh  : LREAL := 1150.0;      (* Target combined 12-extruder mass throughput [kg/h] *)
    Target_FrostLine_mm         : LREAL := 850.0;       (* Target bubble frost-line height above die face [mm] *)
    Target_IBC_Pressure_Pa      : LREAL := 420.0;       (* Target internal bubble cooling air overpressure [Pa] *)
    Target_IBC_Airflow_m3h      : LREAL := 3200.0;      (* Target nominal IBC internal circulation airflow [m3/h] *)
    Target_WebTension_N         : LREAL := 480.0;       (* Target haul-off collapsing frame web tension [N] *)
    Target_NipForce_N           : LREAL := 4200.0;      (* Target primary nip roll clamping force [N] *)
    Target_OscAngleMax_deg      : LREAL := 365.0;       (* Reversing haul-off angular sweep amplitude [deg] *)
    Target_OscSpeed_dps         : LREAL := 4.2;         (* Reversing haul-off nominal angular speed [deg/s] *)
    Target_TurningBarPress_bar  : LREAL := 2.8;         (* Turning bar air-cushion supply pressure [bar] *)
    Target_MeltDensity_kgm3     : LREAL := 945.0;       (* Effective composite solid film density [kg/m3] *)
    Target_GaugeSpecTol_um      : LREAL := 3.8;         (* +/- 4% customer thickness specification limit [um] *)

    (* --- 3. 12-Layer Structure Formulations: Mass Ratios, Densities & Target Melt Temps --- *)
    LayerRatio_SP_01            : LREAL := 10.500;      (* Layer 01 Outer Skin Gloss HDPE/mLLDPE mass share setpoint [%] *)
    LayerRatio_SP_02            : LREAL := 12.000;      (* Layer 02 Sub-Skin PE / PCR Mechanical Blend mass share setpoint [%] *)
    LayerRatio_SP_03            : LREAL := 4.500;      (* Layer 03 Outer Tie MAH-g-LLDPE Coupling Resin mass share setpoint [%] *)
    LayerRatio_SP_04            : LREAL := 9.000;      (* Layer 04 Secondary Gas Barrier PA6/PA66 Copolymer mass share setpoint [%] *)
    LayerRatio_SP_05            : LREAL := 4.000;      (* Layer 05 Intermediate Tie MAH-g-PE Coupling Resin mass share setpoint [%] *)
    LayerRatio_SP_06            : LREAL := 7.500;      (* Layer 06 Primary Oxygen Barrier EVOH-32 Mol% Ultra-Barrier mass share setpoint [%] *)
    LayerRatio_SP_07            : LREAL := 6.000;      (* Layer 07 Functional Core Ionomer / EVOH-38 High-Toughness mass share setpoint [%] *)
    LayerRatio_SP_08            : LREAL := 4.000;      (* Layer 08 Intermediate Tie MAH-g-PE Coupling Resin mass share setpoint [%] *)
    LayerRatio_SP_09            : LREAL := 9.500;      (* Layer 09 Structural Core Barrier PA6 Nanocomposite mass share setpoint [%] *)
    LayerRatio_SP_10            : LREAL := 4.500;      (* Layer 10 Inner Tie MAH-g-PE Coupling Resin mass share setpoint [%] *)
    LayerRatio_SP_11            : LREAL := 14.000;      (* Layer 11 Sub-Skin Polyolefin Core Blend LLDPE/Plastomer mass share setpoint [%] *)
    LayerRatio_SP_12            : LREAL := 14.500;      (* Layer 12 Inner Sealant Metallocene Low-SIT Plastomer mass share setpoint [%] *)
    LayerMeltTemp_SP_01         : LREAL := 210.0;       (* Extruder 01 target melt temperature [deg C] *)
    LayerMeltTemp_SP_02         : LREAL := 215.0;       (* Extruder 02 target melt temperature [deg C] *)
    LayerMeltTemp_SP_03         : LREAL := 205.0;       (* Extruder 03 target melt temperature [deg C] *)
    LayerMeltTemp_SP_04         : LREAL := 240.0;       (* Extruder 04 target melt temperature [deg C] *)
    LayerMeltTemp_SP_05         : LREAL := 210.0;       (* Extruder 05 target melt temperature [deg C] *)
    LayerMeltTemp_SP_06         : LREAL := 198.0;       (* Extruder 06 target melt temperature [deg C] *)
    LayerMeltTemp_SP_07         : LREAL := 205.0;       (* Extruder 07 target melt temperature [deg C] *)
    LayerMeltTemp_SP_08         : LREAL := 210.0;       (* Extruder 08 target melt temperature [deg C] *)
    LayerMeltTemp_SP_09         : LREAL := 242.0;       (* Extruder 09 target melt temperature [deg C] *)
    LayerMeltTemp_SP_10         : LREAL := 208.0;       (* Extruder 10 target melt temperature [deg C] *)
    LayerMeltTemp_SP_11         : LREAL := 212.0;       (* Extruder 11 target melt temperature [deg C] *)
    LayerMeltTemp_SP_12         : LREAL := 195.0;       (* Extruder 12 target melt temperature [deg C] *)
    LayerPolymerDensity_01      : LREAL := 955.0;       (* Extruder 01 solid polymer density [kg/m3] *)
    LayerPolymerDensity_02      : LREAL := 935.0;       (* Extruder 02 solid polymer density [kg/m3] *)
    LayerPolymerDensity_03      : LREAL := 925.0;       (* Extruder 03 solid polymer density [kg/m3] *)
    LayerPolymerDensity_04      : LREAL := 1140.0;       (* Extruder 04 solid polymer density [kg/m3] *)
    LayerPolymerDensity_05      : LREAL := 925.0;       (* Extruder 05 solid polymer density [kg/m3] *)
    LayerPolymerDensity_06      : LREAL := 1190.0;       (* Extruder 06 solid polymer density [kg/m3] *)
    LayerPolymerDensity_07      : LREAL := 1170.0;       (* Extruder 07 solid polymer density [kg/m3] *)
    LayerPolymerDensity_08      : LREAL := 925.0;       (* Extruder 08 solid polymer density [kg/m3] *)
    LayerPolymerDensity_09      : LREAL := 1140.0;       (* Extruder 09 solid polymer density [kg/m3] *)
    LayerPolymerDensity_10      : LREAL := 925.0;       (* Extruder 10 solid polymer density [kg/m3] *)
    LayerPolymerDensity_11      : LREAL := 920.0;       (* Extruder 11 solid polymer density [kg/m3] *)
    LayerPolymerDensity_12      : LREAL := 902.0;       (* Extruder 12 solid polymer density [kg/m3] *)

    (* --- 4. 12 Co-Extruder Direct-Drive Servo Motor & Process Transducer Feedbacks --- *)
    Ext_ScrewSpeed_FB_01        : LREAL := 0.0;         (* Extruder 01 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_01            : LREAL := 0.0;         (* Extruder 01 servo motor shaft torque [%] *)
    Ext_MeltPress_FB_01         : LREAL := 0.0;         (* Extruder 01 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_01          : LREAL := 0.0;         (* Extruder 01 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_01      : LREAL := 0.0;         (* Extruder 01 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_01       : LREAL := 0.0;         (* Extruder 01 hydraulic screen changer delta-P [bar] *)
    Ext_DriveReady_01           : BOOL  := TRUE;        (* Extruder 01 servo drive operational & enabled [-] *)
    Ext_ScrewSpeed_FB_02        : LREAL := 0.0;         (* Extruder 02 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_02            : LREAL := 0.0;         (* Extruder 02 servo motor shaft torque [%] *)
    Ext_MeltPress_FB_02         : LREAL := 0.0;         (* Extruder 02 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_02          : LREAL := 0.0;         (* Extruder 02 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_02      : LREAL := 0.0;         (* Extruder 02 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_02       : LREAL := 0.0;         (* Extruder 02 hydraulic screen changer delta-P [bar] *)
    Ext_DriveReady_02           : BOOL  := TRUE;        (* Extruder 02 servo drive operational & enabled [-] *)
    Ext_ScrewSpeed_FB_03        : LREAL := 0.0;         (* Extruder 03 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_03            : LREAL := 0.0;         (* Extruder 03 servo motor shaft torque [%] *)
    Ext_MeltPress_FB_03         : LREAL := 0.0;         (* Extruder 03 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_03          : LREAL := 0.0;         (* Extruder 03 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_03      : LREAL := 0.0;         (* Extruder 03 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_03       : LREAL := 0.0;         (* Extruder 03 hydraulic screen changer delta-P [bar] *)
    Ext_DriveReady_03           : BOOL  := TRUE;        (* Extruder 03 servo drive operational & enabled [-] *)
    Ext_ScrewSpeed_FB_04        : LREAL := 0.0;         (* Extruder 04 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_04            : LREAL := 0.0;         (* Extruder 04 servo motor shaft torque [%] *)
    Ext_MeltPress_FB_04         : LREAL := 0.0;         (* Extruder 04 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_04          : LREAL := 0.0;         (* Extruder 04 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_04      : LREAL := 0.0;         (* Extruder 04 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_04       : LREAL := 0.0;         (* Extruder 04 hydraulic screen changer delta-P [bar] *)
    Ext_DriveReady_04           : BOOL  := TRUE;        (* Extruder 04 servo drive operational & enabled [-] *)
    Ext_ScrewSpeed_FB_05        : LREAL := 0.0;         (* Extruder 05 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_05            : LREAL := 0.0;         (* Extruder 05 servo motor shaft torque [%] *)
    Ext_MeltPress_FB_05         : LREAL := 0.0;         (* Extruder 05 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_05          : LREAL := 0.0;         (* Extruder 05 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_05      : LREAL := 0.0;         (* Extruder 05 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_05       : LREAL := 0.0;         (* Extruder 05 hydraulic screen changer delta-P [bar] *)
    Ext_DriveReady_05           : BOOL  := TRUE;        (* Extruder 05 servo drive operational & enabled [-] *)
    Ext_ScrewSpeed_FB_06        : LREAL := 0.0;         (* Extruder 06 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_06            : LREAL := 0.0;         (* Extruder 06 servo motor shaft torque [%] *)
    Ext_MeltPress_FB_06         : LREAL := 0.0;         (* Extruder 06 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_06          : LREAL := 0.0;         (* Extruder 06 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_06      : LREAL := 0.0;         (* Extruder 06 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_06       : LREAL := 0.0;         (* Extruder 06 hydraulic screen changer delta-P [bar] *)
    Ext_DriveReady_06           : BOOL  := TRUE;        (* Extruder 06 servo drive operational & enabled [-] *)
    Ext_ScrewSpeed_FB_07        : LREAL := 0.0;         (* Extruder 07 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_07            : LREAL := 0.0;         (* Extruder 07 servo motor shaft torque [%] *)
    Ext_MeltPress_FB_07         : LREAL := 0.0;         (* Extruder 07 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_07          : LREAL := 0.0;         (* Extruder 07 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_07      : LREAL := 0.0;         (* Extruder 07 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_07       : LREAL := 0.0;         (* Extruder 07 hydraulic screen changer delta-P [bar] *)
    Ext_DriveReady_07           : BOOL  := TRUE;        (* Extruder 07 servo drive operational & enabled [-] *)
    Ext_ScrewSpeed_FB_08        : LREAL := 0.0;         (* Extruder 08 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_08            : LREAL := 0.0;         (* Extruder 08 servo motor shaft torque [%] *)
    Ext_MeltPress_FB_08         : LREAL := 0.0;         (* Extruder 08 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_08          : LREAL := 0.0;         (* Extruder 08 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_08      : LREAL := 0.0;         (* Extruder 08 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_08       : LREAL := 0.0;         (* Extruder 08 hydraulic screen changer delta-P [bar] *)
    Ext_DriveReady_08           : BOOL  := TRUE;        (* Extruder 08 servo drive operational & enabled [-] *)
    Ext_ScrewSpeed_FB_09        : LREAL := 0.0;         (* Extruder 09 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_09            : LREAL := 0.0;         (* Extruder 09 servo motor shaft torque [%] *)
    Ext_MeltPress_FB_09         : LREAL := 0.0;         (* Extruder 09 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_09          : LREAL := 0.0;         (* Extruder 09 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_09      : LREAL := 0.0;         (* Extruder 09 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_09       : LREAL := 0.0;         (* Extruder 09 hydraulic screen changer delta-P [bar] *)
    Ext_DriveReady_09           : BOOL  := TRUE;        (* Extruder 09 servo drive operational & enabled [-] *)
    Ext_ScrewSpeed_FB_10        : LREAL := 0.0;         (* Extruder 10 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_10            : LREAL := 0.0;         (* Extruder 10 servo motor shaft torque [%] *)
    Ext_MeltPress_FB_10         : LREAL := 0.0;         (* Extruder 10 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_10          : LREAL := 0.0;         (* Extruder 10 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_10      : LREAL := 0.0;         (* Extruder 10 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_10       : LREAL := 0.0;         (* Extruder 10 hydraulic screen changer delta-P [bar] *)
    Ext_DriveReady_10           : BOOL  := TRUE;        (* Extruder 10 servo drive operational & enabled [-] *)
    Ext_ScrewSpeed_FB_11        : LREAL := 0.0;         (* Extruder 11 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_11            : LREAL := 0.0;         (* Extruder 11 servo motor shaft torque [%] *)
    Ext_MeltPress_FB_11         : LREAL := 0.0;         (* Extruder 11 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_11          : LREAL := 0.0;         (* Extruder 11 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_11      : LREAL := 0.0;         (* Extruder 11 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_11       : LREAL := 0.0;         (* Extruder 11 hydraulic screen changer delta-P [bar] *)
    Ext_DriveReady_11           : BOOL  := TRUE;        (* Extruder 11 servo drive operational & enabled [-] *)
    Ext_ScrewSpeed_FB_12        : LREAL := 0.0;         (* Extruder 12 direct-drive screw speed [rpm] *)
    Ext_Torque_FB_12            : LREAL := 0.0;         (* Extruder 12 servo motor shaft torque [%] *)
    Ext_MeltPress_FB_12         : LREAL := 0.0;         (* Extruder 12 adapter melt pressure [bar] *)
    Ext_MeltTemp_FB_12          : LREAL := 0.0;         (* Extruder 12 immersion melt temperature [deg C] *)
    Ext_MotorCurrent_FB_12      : LREAL := 0.0;         (* Extruder 12 drive phase RMS current [A] *)
    Ext_ScreenDiffP_FB_12       : LREAL := 0.0;         (* Extruder 12 hydraulic screen changer delta-P [bar] *)
    Ext_DriveReady_12           : BOOL  := TRUE;        (* Extruder 12 servo drive operational & enabled [-] *)

    (* --- 5. 74 Precision Barrel, Screen Changer, Feedblock & Spiral Die Thermal Zones [deg C] --- *)
    Zone_Temp_FB_01            : LREAL := 205.0;       (* Extruder 01 Barrel Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_01            : LREAL := 215.0;       (* Extruder 01 Barrel Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_02            : LREAL := 205.0;       (* Extruder 01 Barrel Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_02            : LREAL := 215.0;       (* Extruder 01 Barrel Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_03            : LREAL := 205.0;       (* Extruder 01 Barrel Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_03            : LREAL := 215.0;       (* Extruder 01 Barrel Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_04            : LREAL := 205.0;       (* Extruder 01 Barrel Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_04            : LREAL := 215.0;       (* Extruder 01 Barrel Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_05            : LREAL := 205.0;       (* Extruder 01 Screen Changer Adapter thermocouple feedback [deg C] *)
    Zone_Temp_SP_05            : LREAL := 215.0;       (* Extruder 01 Screen Changer Adapter recipe setpoint [deg C] *)
    Zone_Temp_FB_06            : LREAL := 205.0;       (* Extruder 01 Spiral Die Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_06            : LREAL := 215.0;       (* Extruder 01 Spiral Die Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_07            : LREAL := 205.0;       (* Extruder 02 Barrel Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_07            : LREAL := 215.0;       (* Extruder 02 Barrel Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_08            : LREAL := 205.0;       (* Extruder 02 Barrel Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_08            : LREAL := 215.0;       (* Extruder 02 Barrel Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_09            : LREAL := 205.0;       (* Extruder 02 Barrel Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_09            : LREAL := 215.0;       (* Extruder 02 Barrel Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_10            : LREAL := 205.0;       (* Extruder 02 Barrel Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_10            : LREAL := 215.0;       (* Extruder 02 Barrel Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_11            : LREAL := 205.0;       (* Extruder 02 Screen Changer Adapter thermocouple feedback [deg C] *)
    Zone_Temp_SP_11            : LREAL := 215.0;       (* Extruder 02 Screen Changer Adapter recipe setpoint [deg C] *)
    Zone_Temp_FB_12            : LREAL := 205.0;       (* Extruder 02 Spiral Die Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_12            : LREAL := 215.0;       (* Extruder 02 Spiral Die Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_13            : LREAL := 205.0;       (* Extruder 03 Barrel Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_13            : LREAL := 215.0;       (* Extruder 03 Barrel Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_14            : LREAL := 205.0;       (* Extruder 03 Barrel Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_14            : LREAL := 215.0;       (* Extruder 03 Barrel Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_15            : LREAL := 205.0;       (* Extruder 03 Barrel Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_15            : LREAL := 215.0;       (* Extruder 03 Barrel Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_16            : LREAL := 205.0;       (* Extruder 03 Barrel Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_16            : LREAL := 215.0;       (* Extruder 03 Barrel Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_17            : LREAL := 205.0;       (* Extruder 03 Screen Changer Adapter thermocouple feedback [deg C] *)
    Zone_Temp_SP_17            : LREAL := 215.0;       (* Extruder 03 Screen Changer Adapter recipe setpoint [deg C] *)
    Zone_Temp_FB_18            : LREAL := 205.0;       (* Extruder 03 Spiral Die Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_18            : LREAL := 215.0;       (* Extruder 03 Spiral Die Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_19            : LREAL := 205.0;       (* Extruder 04 Barrel Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_19            : LREAL := 215.0;       (* Extruder 04 Barrel Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_20            : LREAL := 205.0;       (* Extruder 04 Barrel Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_20            : LREAL := 215.0;       (* Extruder 04 Barrel Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_21            : LREAL := 205.0;       (* Extruder 04 Barrel Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_21            : LREAL := 215.0;       (* Extruder 04 Barrel Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_22            : LREAL := 205.0;       (* Extruder 04 Barrel Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_22            : LREAL := 215.0;       (* Extruder 04 Barrel Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_23            : LREAL := 205.0;       (* Extruder 04 Screen Changer Adapter thermocouple feedback [deg C] *)
    Zone_Temp_SP_23            : LREAL := 215.0;       (* Extruder 04 Screen Changer Adapter recipe setpoint [deg C] *)
    Zone_Temp_FB_24            : LREAL := 205.0;       (* Extruder 04 Spiral Die Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_24            : LREAL := 215.0;       (* Extruder 04 Spiral Die Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_25            : LREAL := 205.0;       (* Extruder 05 Barrel Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_25            : LREAL := 215.0;       (* Extruder 05 Barrel Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_26            : LREAL := 205.0;       (* Extruder 05 Barrel Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_26            : LREAL := 215.0;       (* Extruder 05 Barrel Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_27            : LREAL := 205.0;       (* Extruder 05 Barrel Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_27            : LREAL := 215.0;       (* Extruder 05 Barrel Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_28            : LREAL := 205.0;       (* Extruder 05 Barrel Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_28            : LREAL := 215.0;       (* Extruder 05 Barrel Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_29            : LREAL := 205.0;       (* Extruder 05 Screen Changer Adapter thermocouple feedback [deg C] *)
    Zone_Temp_SP_29            : LREAL := 215.0;       (* Extruder 05 Screen Changer Adapter recipe setpoint [deg C] *)
    Zone_Temp_FB_30            : LREAL := 205.0;       (* Extruder 05 Spiral Die Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_30            : LREAL := 215.0;       (* Extruder 05 Spiral Die Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_31            : LREAL := 205.0;       (* Extruder 06 Barrel Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_31            : LREAL := 215.0;       (* Extruder 06 Barrel Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_32            : LREAL := 205.0;       (* Extruder 06 Barrel Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_32            : LREAL := 215.0;       (* Extruder 06 Barrel Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_33            : LREAL := 205.0;       (* Extruder 06 Barrel Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_33            : LREAL := 215.0;       (* Extruder 06 Barrel Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_34            : LREAL := 205.0;       (* Extruder 06 Barrel Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_34            : LREAL := 215.0;       (* Extruder 06 Barrel Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_35            : LREAL := 205.0;       (* Extruder 06 Screen Changer Adapter thermocouple feedback [deg C] *)
    Zone_Temp_SP_35            : LREAL := 215.0;       (* Extruder 06 Screen Changer Adapter recipe setpoint [deg C] *)
    Zone_Temp_FB_36            : LREAL := 205.0;       (* Extruder 06 Spiral Die Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_36            : LREAL := 215.0;       (* Extruder 06 Spiral Die Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_37            : LREAL := 205.0;       (* Extruder 07 Barrel Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_37            : LREAL := 215.0;       (* Extruder 07 Barrel Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_38            : LREAL := 205.0;       (* Extruder 07 Barrel Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_38            : LREAL := 215.0;       (* Extruder 07 Barrel Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_39            : LREAL := 205.0;       (* Extruder 07 Barrel Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_39            : LREAL := 215.0;       (* Extruder 07 Barrel Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_40            : LREAL := 205.0;       (* Extruder 07 Barrel Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_40            : LREAL := 215.0;       (* Extruder 07 Barrel Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_41            : LREAL := 205.0;       (* Extruder 07 Screen Changer Adapter thermocouple feedback [deg C] *)
    Zone_Temp_SP_41            : LREAL := 215.0;       (* Extruder 07 Screen Changer Adapter recipe setpoint [deg C] *)
    Zone_Temp_FB_42            : LREAL := 205.0;       (* Extruder 07 Spiral Die Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_42            : LREAL := 215.0;       (* Extruder 07 Spiral Die Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_43            : LREAL := 205.0;       (* Extruder 08 Barrel Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_43            : LREAL := 215.0;       (* Extruder 08 Barrel Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_44            : LREAL := 205.0;       (* Extruder 08 Barrel Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_44            : LREAL := 215.0;       (* Extruder 08 Barrel Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_45            : LREAL := 205.0;       (* Extruder 08 Barrel Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_45            : LREAL := 215.0;       (* Extruder 08 Barrel Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_46            : LREAL := 205.0;       (* Extruder 08 Barrel Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_46            : LREAL := 215.0;       (* Extruder 08 Barrel Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_47            : LREAL := 205.0;       (* Extruder 08 Screen Changer Adapter thermocouple feedback [deg C] *)
    Zone_Temp_SP_47            : LREAL := 215.0;       (* Extruder 08 Screen Changer Adapter recipe setpoint [deg C] *)
    Zone_Temp_FB_48            : LREAL := 205.0;       (* Extruder 08 Spiral Die Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_48            : LREAL := 215.0;       (* Extruder 08 Spiral Die Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_49            : LREAL := 205.0;       (* Extruder 09 Barrel Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_49            : LREAL := 215.0;       (* Extruder 09 Barrel Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_50            : LREAL := 205.0;       (* Extruder 09 Barrel Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_50            : LREAL := 215.0;       (* Extruder 09 Barrel Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_51            : LREAL := 205.0;       (* Extruder 09 Barrel Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_51            : LREAL := 215.0;       (* Extruder 09 Barrel Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_52            : LREAL := 205.0;       (* Extruder 09 Barrel Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_52            : LREAL := 215.0;       (* Extruder 09 Barrel Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_53            : LREAL := 205.0;       (* Extruder 09 Screen Changer Adapter thermocouple feedback [deg C] *)
    Zone_Temp_SP_53            : LREAL := 215.0;       (* Extruder 09 Screen Changer Adapter recipe setpoint [deg C] *)
    Zone_Temp_FB_54            : LREAL := 205.0;       (* Extruder 09 Spiral Die Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_54            : LREAL := 215.0;       (* Extruder 09 Spiral Die Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_55            : LREAL := 205.0;       (* Extruder 10 Barrel Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_55            : LREAL := 215.0;       (* Extruder 10 Barrel Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_56            : LREAL := 205.0;       (* Extruder 10 Barrel Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_56            : LREAL := 215.0;       (* Extruder 10 Barrel Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_57            : LREAL := 205.0;       (* Extruder 10 Barrel Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_57            : LREAL := 215.0;       (* Extruder 10 Barrel Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_58            : LREAL := 205.0;       (* Extruder 10 Barrel Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_58            : LREAL := 215.0;       (* Extruder 10 Barrel Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_59            : LREAL := 205.0;       (* Extruder 10 Screen Changer Adapter thermocouple feedback [deg C] *)
    Zone_Temp_SP_59            : LREAL := 215.0;       (* Extruder 10 Screen Changer Adapter recipe setpoint [deg C] *)
    Zone_Temp_FB_60            : LREAL := 205.0;       (* Extruder 10 Spiral Die Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_60            : LREAL := 215.0;       (* Extruder 10 Spiral Die Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_61            : LREAL := 205.0;       (* Extruder 11 Barrel Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_61            : LREAL := 215.0;       (* Extruder 11 Barrel Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_62            : LREAL := 205.0;       (* Extruder 11 Barrel Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_62            : LREAL := 215.0;       (* Extruder 11 Barrel Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_63            : LREAL := 205.0;       (* Extruder 11 Barrel Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_63            : LREAL := 215.0;       (* Extruder 11 Barrel Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_64            : LREAL := 205.0;       (* Extruder 11 Barrel Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_64            : LREAL := 215.0;       (* Extruder 11 Barrel Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_65            : LREAL := 205.0;       (* Extruder 11 Screen Changer Adapter thermocouple feedback [deg C] *)
    Zone_Temp_SP_65            : LREAL := 215.0;       (* Extruder 11 Screen Changer Adapter recipe setpoint [deg C] *)
    Zone_Temp_FB_66            : LREAL := 205.0;       (* Extruder 11 Spiral Die Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_66            : LREAL := 215.0;       (* Extruder 11 Spiral Die Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_67            : LREAL := 205.0;       (* Extruder 12 Barrel Zone 1 thermocouple feedback [deg C] *)
    Zone_Temp_SP_67            : LREAL := 215.0;       (* Extruder 12 Barrel Zone 1 recipe setpoint [deg C] *)
    Zone_Temp_FB_68            : LREAL := 205.0;       (* Extruder 12 Barrel Zone 2 thermocouple feedback [deg C] *)
    Zone_Temp_SP_68            : LREAL := 215.0;       (* Extruder 12 Barrel Zone 2 recipe setpoint [deg C] *)
    Zone_Temp_FB_69            : LREAL := 205.0;       (* Extruder 12 Barrel Zone 3 thermocouple feedback [deg C] *)
    Zone_Temp_SP_69            : LREAL := 215.0;       (* Extruder 12 Barrel Zone 3 recipe setpoint [deg C] *)
    Zone_Temp_FB_70            : LREAL := 205.0;       (* Extruder 12 Barrel Zone 4 thermocouple feedback [deg C] *)
    Zone_Temp_SP_70            : LREAL := 215.0;       (* Extruder 12 Barrel Zone 4 recipe setpoint [deg C] *)
    Zone_Temp_FB_71            : LREAL := 205.0;       (* Extruder 12 Screen Changer Adapter thermocouple feedback [deg C] *)
    Zone_Temp_SP_71            : LREAL := 215.0;       (* Extruder 12 Screen Changer Adapter recipe setpoint [deg C] *)
    Zone_Temp_FB_72            : LREAL := 205.0;       (* Extruder 12 Spiral Die Channel thermocouple feedback [deg C] *)
    Zone_Temp_SP_72            : LREAL := 215.0;       (* Extruder 12 Spiral Die Channel recipe setpoint [deg C] *)
    Zone_Temp_FB_73            : LREAL := 205.0;       (* Spiral Mandrel Co-Extrusion Die Lip Lower Outer Ring thermocouple feedback [deg C] *)
    Zone_Temp_SP_73            : LREAL := 215.0;       (* Spiral Mandrel Co-Extrusion Die Lip Lower Outer Ring recipe setpoint [deg C] *)
    Zone_Temp_FB_74            : LREAL := 205.0;       (* Spiral Mandrel Co-Extrusion Die Lip Upper Inner Ring thermocouple feedback [deg C] *)
    Zone_Temp_SP_74            : LREAL := 215.0;       (* Spiral Mandrel Co-Extrusion Die Lip Upper Inner Ring recipe setpoint [deg C] *)

    (* --- 6. 12 Gravimetric Loss-in-Weight (LIW) Continuous Dosing Feeders --- *)
    Grav_HopperWeight_FB_01     : LREAL := 50.0;        (* LIW Hopper 01 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_01         : LREAL := 0.0;         (* LIW Hopper 01 measured discharge rate [kg/h] *)
    Grav_RefillActive_01        : BOOL  := FALSE;       (* LIW Hopper 01 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_01      : LREAL := 580.0;       (* LIW Hopper 01 resin pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_02     : LREAL := 50.0;        (* LIW Hopper 02 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_02         : LREAL := 0.0;         (* LIW Hopper 02 measured discharge rate [kg/h] *)
    Grav_RefillActive_02        : BOOL  := FALSE;       (* LIW Hopper 02 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_02      : LREAL := 580.0;       (* LIW Hopper 02 resin pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_03     : LREAL := 50.0;        (* LIW Hopper 03 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_03         : LREAL := 0.0;         (* LIW Hopper 03 measured discharge rate [kg/h] *)
    Grav_RefillActive_03        : BOOL  := FALSE;       (* LIW Hopper 03 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_03      : LREAL := 580.0;       (* LIW Hopper 03 resin pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_04     : LREAL := 50.0;        (* LIW Hopper 04 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_04         : LREAL := 0.0;         (* LIW Hopper 04 measured discharge rate [kg/h] *)
    Grav_RefillActive_04        : BOOL  := FALSE;       (* LIW Hopper 04 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_04      : LREAL := 580.0;       (* LIW Hopper 04 resin pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_05     : LREAL := 50.0;        (* LIW Hopper 05 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_05         : LREAL := 0.0;         (* LIW Hopper 05 measured discharge rate [kg/h] *)
    Grav_RefillActive_05        : BOOL  := FALSE;       (* LIW Hopper 05 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_05      : LREAL := 580.0;       (* LIW Hopper 05 resin pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_06     : LREAL := 50.0;        (* LIW Hopper 06 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_06         : LREAL := 0.0;         (* LIW Hopper 06 measured discharge rate [kg/h] *)
    Grav_RefillActive_06        : BOOL  := FALSE;       (* LIW Hopper 06 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_06      : LREAL := 580.0;       (* LIW Hopper 06 resin pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_07     : LREAL := 50.0;        (* LIW Hopper 07 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_07         : LREAL := 0.0;         (* LIW Hopper 07 measured discharge rate [kg/h] *)
    Grav_RefillActive_07        : BOOL  := FALSE;       (* LIW Hopper 07 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_07      : LREAL := 580.0;       (* LIW Hopper 07 resin pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_08     : LREAL := 50.0;        (* LIW Hopper 08 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_08         : LREAL := 0.0;         (* LIW Hopper 08 measured discharge rate [kg/h] *)
    Grav_RefillActive_08        : BOOL  := FALSE;       (* LIW Hopper 08 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_08      : LREAL := 580.0;       (* LIW Hopper 08 resin pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_09     : LREAL := 50.0;        (* LIW Hopper 09 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_09         : LREAL := 0.0;         (* LIW Hopper 09 measured discharge rate [kg/h] *)
    Grav_RefillActive_09        : BOOL  := FALSE;       (* LIW Hopper 09 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_09      : LREAL := 580.0;       (* LIW Hopper 09 resin pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_10     : LREAL := 50.0;        (* LIW Hopper 10 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_10         : LREAL := 0.0;         (* LIW Hopper 10 measured discharge rate [kg/h] *)
    Grav_RefillActive_10        : BOOL  := FALSE;       (* LIW Hopper 10 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_10      : LREAL := 580.0;       (* LIW Hopper 10 resin pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_11     : LREAL := 50.0;        (* LIW Hopper 11 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_11         : LREAL := 0.0;         (* LIW Hopper 11 measured discharge rate [kg/h] *)
    Grav_RefillActive_11        : BOOL  := FALSE;       (* LIW Hopper 11 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_11      : LREAL := 580.0;       (* LIW Hopper 11 resin pellet bulk density [kg/m3] *)
    Grav_HopperWeight_FB_12     : LREAL := 50.0;        (* LIW Hopper 12 load-cell net resin weight [kg] *)
    Grav_MassFlow_FB_12         : LREAL := 0.0;         (* LIW Hopper 12 measured discharge rate [kg/h] *)
    Grav_RefillActive_12        : BOOL  := FALSE;       (* LIW Hopper 12 pneumatic vacuum refill active [-] *)
    Grav_BulkDensity_FB_12      : LREAL := 580.0;       (* LIW Hopper 12 resin pellet bulk density [kg/m3] *)

    (* --- 7. Four 2oo3 Triple Modular Redundancy (TMR) Critical Process Sensor Triads --- *)
    (* Triad 1: 12-Layer Die Manifold Common Melt Pressure [bar] *)
    TMR_DiePress_ChA_bar        : LREAL := 0.0;         (* Die manifold pressure transducer Channel A [bar] *)
    TMR_DiePress_ChB_bar        : LREAL := 0.0;         (* Die manifold pressure transducer Channel B [bar] *)
    TMR_DiePress_ChC_bar        : LREAL := 0.0;         (* Die manifold pressure transducer Channel C [bar] *)
    TMR_DiePress_ChA_Fault      : BOOL  := FALSE;       (* Hardware wire-break / 4-20mA out-of-range ChA [-] *)
    TMR_DiePress_ChB_Fault      : BOOL  := FALSE;       (* Hardware wire-break / 4-20mA out-of-range ChB [-] *)
    TMR_DiePress_ChC_Fault      : BOOL  := FALSE;       (* Hardware wire-break / 4-20mA out-of-range ChC [-] *)

    (* Triad 2: Internal Bubble Cooling (IBC) Differential Gauge Overpressure [Pa] *)
    TMR_IBCPress_ChA_Pa         : LREAL := 0.0;         (* IBC differential pressure transmitter Channel A [Pa] *)
    TMR_IBCPress_ChB_Pa         : LREAL := 0.0;         (* IBC differential pressure transmitter Channel B [Pa] *)
    TMR_IBCPress_ChC_Pa         : LREAL := 0.0;         (* IBC differential pressure transmitter Channel C [Pa] *)
    TMR_IBCPress_ChA_Fault      : BOOL  := FALSE;       (* Hardware fault Channel A [-] *)
    TMR_IBCPress_ChB_Fault      : BOOL  := FALSE;       (* Hardware fault Channel B [-] *)
    TMR_IBCPress_ChC_Fault      : BOOL  := FALSE;       (* Hardware fault Channel C [-] *)

    (* Triad 3: Primary Reversing Haul-Off Nip Roll Line Velocity [m/min] *)
    TMR_LineSpeed_ChA_mpm       : LREAL := 0.0;         (* Primary nip roll optical encoder Channel A [m/min] *)
    TMR_LineSpeed_ChB_mpm       : LREAL := 0.0;         (* Primary nip roll optical encoder Channel B [m/min] *)
    TMR_LineSpeed_ChC_mpm       : LREAL := 0.0;         (* Primary nip roll optical encoder Channel C [m/min] *)
    TMR_LineSpeed_ChA_Fault     : BOOL  := FALSE;       (* Encoder Channel A hardware fault [-] *)
    TMR_LineSpeed_ChB_Fault     : BOOL  := FALSE;       (* Encoder Channel B hardware fault [-] *)
    TMR_LineSpeed_ChC_Fault     : BOOL  := FALSE;       (* Encoder Channel C hardware fault [-] *)

    (* Triad 4: IBC Ultrasonic Calibrating Cage Composite Bubble Diameter [mm] *)
    TMR_BubbleDia_ChA_mm        : LREAL := 0.0;         (* Ultrasonic calibrating cage bank A composite diameter [mm] *)
    TMR_BubbleDia_ChB_mm        : LREAL := 0.0;         (* Ultrasonic calibrating cage bank B composite diameter [mm] *)
    TMR_BubbleDia_ChC_mm        : LREAL := 0.0;         (* Ultrasonic calibrating cage bank C composite diameter [mm] *)
    TMR_BubbleDia_ChA_Fault     : BOOL  := FALSE;       (* Ultrasonic bank A fault [-] *)
    TMR_BubbleDia_ChB_Fault     : BOOL  := FALSE;       (* Ultrasonic bank B fault [-] *)
    TMR_BubbleDia_ChC_Fault     : BOOL  := FALSE;       (* Ultrasonic bank C fault [-] *)

    (* --- 8. IBC Dynamic Calibrating Cage, Airflow Balancing & Air-Ring Feedbacks --- *)
    IBC_SupplyAirFlow_FB_m3h    : LREAL := 0.0;         (* IBC chilled supply air vortex flowmeter [m3/h] *)
    IBC_ExhaustAirFlow_FB_m3h   : LREAL := 0.0;         (* IBC heated exhaust air vortex flowmeter [m3/h] *)
    IBC_SupplyAirTemp_FB_C      : LREAL := 13.5;        (* IBC supply air dry-bulb temperature [deg C] *)
    IBC_ExhaustAirTemp_FB_C     : LREAL := 44.0;        (* IBC exhaust air dry-bulb temperature [deg C] *)
    IBC_SupplyDamper_FB_pct     : LREAL := 50.0;        (* IBC supply balancing damper position [%] *)
    IBC_ExhaustDamper_FB_pct    : LREAL := 50.0;        (* IBC exhaust balancing damper position [%] *)
    AirRing_BlowerSpeed_FB_rpm  : LREAL := 0.0;         (* External dual-lip cooling blower speed [rpm] *)
    AirRing_PlenumPress_FB_Pa   : LREAL := 0.0;         (* External air-ring plenum static pressure [Pa] *)
    AirRing_ChilledTemp_FB_C    : LREAL := 12.0;        (* External dual-lip chilled air temperature [deg C] *)
    AirRing_UpperLipGap_FB_mm   : LREAL := 15.0;        (* Motorized upper air-lip gap feedback [mm] *)
    AirRing_FrostLine_FB_mm     : LREAL := 850.0;       (* Triangulation optical frost-line height sensor [mm] *)
    IBC_CageSector_FB_01        : LREAL := 1400.5;      (* Ultrasonic bubble cage distance transceiver 01 [mm] *)
    IBC_CageSector_FB_02        : LREAL := 1400.5;      (* Ultrasonic bubble cage distance transceiver 02 [mm] *)
    IBC_CageSector_FB_03        : LREAL := 1400.5;      (* Ultrasonic bubble cage distance transceiver 03 [mm] *)
    IBC_CageSector_FB_04        : LREAL := 1400.5;      (* Ultrasonic bubble cage distance transceiver 04 [mm] *)
    IBC_CageSector_FB_05        : LREAL := 1400.5;      (* Ultrasonic bubble cage distance transceiver 05 [mm] *)
    IBC_CageSector_FB_06        : LREAL := 1400.5;      (* Ultrasonic bubble cage distance transceiver 06 [mm] *)
    IBC_CageSector_FB_07        : LREAL := 1400.5;      (* Ultrasonic bubble cage distance transceiver 07 [mm] *)
    IBC_CageSector_FB_08        : LREAL := 1400.5;      (* Ultrasonic bubble cage distance transceiver 08 [mm] *)
    IBC_CageSector_FB_09        : LREAL := 1400.5;      (* Ultrasonic bubble cage distance transceiver 09 [mm] *)
    IBC_CageSector_FB_10        : LREAL := 1400.5;      (* Ultrasonic bubble cage distance transceiver 10 [mm] *)
    IBC_CageSector_FB_11        : LREAL := 1400.5;      (* Ultrasonic bubble cage distance transceiver 11 [mm] *)
    IBC_CageSector_FB_12        : LREAL := 1400.5;      (* Ultrasonic bubble cage distance transceiver 12 [mm] *)

    (* --- 9. 360-Degree Oscillating Haul-Off, Turning Bars & Gauge Scanner Feedbacks --- *)
    HaulOff_OscAngle_FB_deg     : LREAL := 0.0;         (* Reversing haul-off high-res rotary encoder angle [deg] *)
    HaulOff_OscVel_FB_dps       : LREAL := 0.0;         (* Reversing haul-off angular velocity [deg/s] *)
    HaulOff_NipForceL_FB_N      : LREAL := 0.0;         (* Primary nip clamping load cell Left [N] *)
    HaulOff_NipForceR_FB_N      : LREAL := 0.0;         (* Primary nip clamping load cell Right [N] *)
    HaulOff_WebTension_FB_N     : LREAL := 0.0;         (* Collapsing frame web tension load cell [N] *)
    HaulOff_DancerPos_FB_pct    : LREAL := 50.0;        (* Dynamic web tension dancer arm angular position [%] *)
    TurningBar_AirPress_FB_bar  : LREAL := 2.8;         (* Turning bar air-cushion manifold pressure [bar] *)
    TurningBar_AirFlow_FB_m3h   : LREAL := 180.0;       (* Turning bar air-cushion consumption flow [m3/h] *)
    GaugeScan_HeadAngle_FB_deg  : LREAL := 0.0;         (* Non-contact scanner rotary ring position [deg] *)
    GaugeScan_SyncPulse         : BOOL  := FALSE;       (* Gauge scanner 360-deg optical index pulse [-] *)
    GaugeScan_MeanRaw_um        : LREAL := 95.0;        (* Capacitive/gamma scanner circumferential mean gauge [um] *)
    GaugeScan_HeadTemp_C        : LREAL := 36.5;        (* Scanner sensor head internal dielectric temp [deg C] *)
    GaugeScan_SectorThick_um    : ARRAY[1..128] OF LREAL; (* Non-contact online 128-sector film gauge [um] *)

    (* --- 10. Safety Instrumented System (SIS) ISO 13849-1 Cat 4 / PL e Dual-Channel Inputs --- *)
    SIF_EStop_ChA               : BOOL  := TRUE;        (* Emergency Stop dual-channel NC Channel A (TRUE=OK) [-] *)
    SIF_EStop_ChB               : BOOL  := TRUE;        (* Emergency Stop dual-channel NC Channel B (TRUE=OK) [-] *)
    SIF_DieOverPress_ChA        : BOOL  := TRUE;        (* Spiral die rupture disc pre-trip transducer ChA (TRUE=OK) [-] *)
    SIF_DieOverPress_ChB        : BOOL  := TRUE;        (* Spiral die rupture disc pre-trip transducer ChB (TRUE=OK) [-] *)
    SIF_NipGuardDoor_ChA        : BOOL  := TRUE;        (* Haul-off collapsing frame safety interlocking gate ChA (TRUE=OK) [-] *)
    SIF_NipGuardDoor_ChB        : BOOL  := TRUE;        (* Haul-off collapsing frame safety interlocking gate ChB (TRUE=OK) [-] *)
    SIF_ThermalRunaway_ChA      : BOOL  := TRUE;        (* EVOH/PA core thermal degradation hard-cutout ChA (TRUE=OK) [-] *)
    SIF_ThermalRunaway_ChB      : BOOL  := TRUE;        (* EVOH/PA core thermal degradation hard-cutout ChB (TRUE=OK) [-] *)
    SIF_TurningBarP_ChA         : BOOL  := TRUE;        (* Turning bar flotation pressure loss safety sensor ChA (TRUE=OK) [-] *)
    SIF_TurningBarP_ChB         : BOOL  := TRUE;        (* Turning bar flotation pressure loss safety sensor ChB (TRUE=OK) [-] *)
    SIF_EDM_DriveSTO_FB         : BOOL  := TRUE;        (* External Device Monitoring 12-drive STO feedback (TRUE=De-energized) [-] *)
    SIF_EDM_HeaterCont_FB       : BOOL  := TRUE;        (* External Device Monitoring main heater contactor feedback [-] *)
    SIF_SafetyReset_PB          : BOOL  := FALSE;       (* Monitored manual safety reset push-button [-] *)

    (* --- 11. ANSI/ISA-18.2 Process Alarm Management Inputs --- *)
    Alarm_AckAll_PB             : BOOL  := FALSE;       (* HMI operator Acknowledge All active alarms [-] *)
    Alarm_ShelveCmd_ID          : INT   := 0;           (* Alarm channel ID (1..60) selected for shelving [-] *)
    Alarm_ShelveEnable          : BOOL  := FALSE;       (* Activate 30-min ISA-18.2 shelving timer [-] *)
END_VAR

VAR_OUTPUT
    (* --- 1. PackML State Machine & Mode Status Outputs --- *)
    PackML_State                : INT   := 2;           (* Current PackML deterministic state (0..17) [-] *)
    PackML_Mode                 : INT   := 1;           (* Active PackML unit mode (1=Prod, 2=Maint, 3=Manual) [-] *)
    PackML_StateTime_s          : LREAL := 0.0;         (* Elapsed dwell time in active PackML state [s] *)
    Line_ReadyForProduction     : BOOL  := FALSE;       (* All thermal soak, TMR, and SIS permissives satisfied [-] *)
    Line_RunningExecute         : BOOL  := FALSE;       (* Line actively extruding salable 12-layer barrier film [-] *)

    (* --- 2. 12 Co-Extruder Screw Speed, LIW Mass Flow & Layer Thickness Commands --- *)
    Ext_ScrewSpeed_Cmd_01       : LREAL := 0.0;         (* Extruder 01 direct-drive speed command [rpm] *)
    Grav_MassFlow_SP_01         : LREAL := 0.0;         (* LIW Feeder 01 gravimetric flow setpoint [kg/h] *)
    Layer_EstThickness_um_01    : LREAL := 0.0;         (* Observer estimated layer 01 thickness [um] *)
    Ext_ScrewSpeed_Cmd_02       : LREAL := 0.0;         (* Extruder 02 direct-drive speed command [rpm] *)
    Grav_MassFlow_SP_02         : LREAL := 0.0;         (* LIW Feeder 02 gravimetric flow setpoint [kg/h] *)
    Layer_EstThickness_um_02    : LREAL := 0.0;         (* Observer estimated layer 02 thickness [um] *)
    Ext_ScrewSpeed_Cmd_03       : LREAL := 0.0;         (* Extruder 03 direct-drive speed command [rpm] *)
    Grav_MassFlow_SP_03         : LREAL := 0.0;         (* LIW Feeder 03 gravimetric flow setpoint [kg/h] *)
    Layer_EstThickness_um_03    : LREAL := 0.0;         (* Observer estimated layer 03 thickness [um] *)
    Ext_ScrewSpeed_Cmd_04       : LREAL := 0.0;         (* Extruder 04 direct-drive speed command [rpm] *)
    Grav_MassFlow_SP_04         : LREAL := 0.0;         (* LIW Feeder 04 gravimetric flow setpoint [kg/h] *)
    Layer_EstThickness_um_04    : LREAL := 0.0;         (* Observer estimated layer 04 thickness [um] *)
    Ext_ScrewSpeed_Cmd_05       : LREAL := 0.0;         (* Extruder 05 direct-drive speed command [rpm] *)
    Grav_MassFlow_SP_05         : LREAL := 0.0;         (* LIW Feeder 05 gravimetric flow setpoint [kg/h] *)
    Layer_EstThickness_um_05    : LREAL := 0.0;         (* Observer estimated layer 05 thickness [um] *)
    Ext_ScrewSpeed_Cmd_06       : LREAL := 0.0;         (* Extruder 06 direct-drive speed command [rpm] *)
    Grav_MassFlow_SP_06         : LREAL := 0.0;         (* LIW Feeder 06 gravimetric flow setpoint [kg/h] *)
    Layer_EstThickness_um_06    : LREAL := 0.0;         (* Observer estimated layer 06 thickness [um] *)
    Ext_ScrewSpeed_Cmd_07       : LREAL := 0.0;         (* Extruder 07 direct-drive speed command [rpm] *)
    Grav_MassFlow_SP_07         : LREAL := 0.0;         (* LIW Feeder 07 gravimetric flow setpoint [kg/h] *)
    Layer_EstThickness_um_07    : LREAL := 0.0;         (* Observer estimated layer 07 thickness [um] *)
    Ext_ScrewSpeed_Cmd_08       : LREAL := 0.0;         (* Extruder 08 direct-drive speed command [rpm] *)
    Grav_MassFlow_SP_08         : LREAL := 0.0;         (* LIW Feeder 08 gravimetric flow setpoint [kg/h] *)
    Layer_EstThickness_um_08    : LREAL := 0.0;         (* Observer estimated layer 08 thickness [um] *)
    Ext_ScrewSpeed_Cmd_09       : LREAL := 0.0;         (* Extruder 09 direct-drive speed command [rpm] *)
    Grav_MassFlow_SP_09         : LREAL := 0.0;         (* LIW Feeder 09 gravimetric flow setpoint [kg/h] *)
    Layer_EstThickness_um_09    : LREAL := 0.0;         (* Observer estimated layer 09 thickness [um] *)
    Ext_ScrewSpeed_Cmd_10       : LREAL := 0.0;         (* Extruder 10 direct-drive speed command [rpm] *)
    Grav_MassFlow_SP_10         : LREAL := 0.0;         (* LIW Feeder 10 gravimetric flow setpoint [kg/h] *)
    Layer_EstThickness_um_10    : LREAL := 0.0;         (* Observer estimated layer 10 thickness [um] *)
    Ext_ScrewSpeed_Cmd_11       : LREAL := 0.0;         (* Extruder 11 direct-drive speed command [rpm] *)
    Grav_MassFlow_SP_11         : LREAL := 0.0;         (* LIW Feeder 11 gravimetric flow setpoint [kg/h] *)
    Layer_EstThickness_um_11    : LREAL := 0.0;         (* Observer estimated layer 11 thickness [um] *)
    Ext_ScrewSpeed_Cmd_12       : LREAL := 0.0;         (* Extruder 12 direct-drive speed command [rpm] *)
    Grav_MassFlow_SP_12         : LREAL := 0.0;         (* LIW Feeder 12 gravimetric flow setpoint [kg/h] *)
    Layer_EstThickness_um_12    : LREAL := 0.0;         (* Observer estimated layer 12 thickness [um] *)

    (* --- 3. 74 Precision Thermal Zone SSR Duty Cycle Commands [%] --- *)
    Zone_HeaterPWM_Cmd_01       : LREAL := 0.0;         (* Thermal zone 01 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_02       : LREAL := 0.0;         (* Thermal zone 02 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_03       : LREAL := 0.0;         (* Thermal zone 03 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_04       : LREAL := 0.0;         (* Thermal zone 04 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_05       : LREAL := 0.0;         (* Thermal zone 05 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_06       : LREAL := 0.0;         (* Thermal zone 06 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_07       : LREAL := 0.0;         (* Thermal zone 07 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_08       : LREAL := 0.0;         (* Thermal zone 08 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_09       : LREAL := 0.0;         (* Thermal zone 09 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_10       : LREAL := 0.0;         (* Thermal zone 10 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_11       : LREAL := 0.0;         (* Thermal zone 11 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_12       : LREAL := 0.0;         (* Thermal zone 12 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_13       : LREAL := 0.0;         (* Thermal zone 13 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_14       : LREAL := 0.0;         (* Thermal zone 14 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_15       : LREAL := 0.0;         (* Thermal zone 15 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_16       : LREAL := 0.0;         (* Thermal zone 16 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_17       : LREAL := 0.0;         (* Thermal zone 17 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_18       : LREAL := 0.0;         (* Thermal zone 18 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_19       : LREAL := 0.0;         (* Thermal zone 19 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_20       : LREAL := 0.0;         (* Thermal zone 20 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_21       : LREAL := 0.0;         (* Thermal zone 21 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_22       : LREAL := 0.0;         (* Thermal zone 22 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_23       : LREAL := 0.0;         (* Thermal zone 23 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_24       : LREAL := 0.0;         (* Thermal zone 24 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_25       : LREAL := 0.0;         (* Thermal zone 25 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_26       : LREAL := 0.0;         (* Thermal zone 26 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_27       : LREAL := 0.0;         (* Thermal zone 27 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_28       : LREAL := 0.0;         (* Thermal zone 28 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_29       : LREAL := 0.0;         (* Thermal zone 29 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_30       : LREAL := 0.0;         (* Thermal zone 30 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_31       : LREAL := 0.0;         (* Thermal zone 31 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_32       : LREAL := 0.0;         (* Thermal zone 32 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_33       : LREAL := 0.0;         (* Thermal zone 33 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_34       : LREAL := 0.0;         (* Thermal zone 34 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_35       : LREAL := 0.0;         (* Thermal zone 35 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_36       : LREAL := 0.0;         (* Thermal zone 36 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_37       : LREAL := 0.0;         (* Thermal zone 37 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_38       : LREAL := 0.0;         (* Thermal zone 38 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_39       : LREAL := 0.0;         (* Thermal zone 39 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_40       : LREAL := 0.0;         (* Thermal zone 40 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_41       : LREAL := 0.0;         (* Thermal zone 41 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_42       : LREAL := 0.0;         (* Thermal zone 42 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_43       : LREAL := 0.0;         (* Thermal zone 43 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_44       : LREAL := 0.0;         (* Thermal zone 44 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_45       : LREAL := 0.0;         (* Thermal zone 45 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_46       : LREAL := 0.0;         (* Thermal zone 46 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_47       : LREAL := 0.0;         (* Thermal zone 47 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_48       : LREAL := 0.0;         (* Thermal zone 48 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_49       : LREAL := 0.0;         (* Thermal zone 49 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_50       : LREAL := 0.0;         (* Thermal zone 50 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_51       : LREAL := 0.0;         (* Thermal zone 51 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_52       : LREAL := 0.0;         (* Thermal zone 52 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_53       : LREAL := 0.0;         (* Thermal zone 53 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_54       : LREAL := 0.0;         (* Thermal zone 54 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_55       : LREAL := 0.0;         (* Thermal zone 55 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_56       : LREAL := 0.0;         (* Thermal zone 56 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_57       : LREAL := 0.0;         (* Thermal zone 57 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_58       : LREAL := 0.0;         (* Thermal zone 58 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_59       : LREAL := 0.0;         (* Thermal zone 59 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_60       : LREAL := 0.0;         (* Thermal zone 60 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_61       : LREAL := 0.0;         (* Thermal zone 61 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_62       : LREAL := 0.0;         (* Thermal zone 62 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_63       : LREAL := 0.0;         (* Thermal zone 63 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_64       : LREAL := 0.0;         (* Thermal zone 64 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_65       : LREAL := 0.0;         (* Thermal zone 65 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_66       : LREAL := 0.0;         (* Thermal zone 66 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_67       : LREAL := 0.0;         (* Thermal zone 67 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_68       : LREAL := 0.0;         (* Thermal zone 68 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_69       : LREAL := 0.0;         (* Thermal zone 69 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_70       : LREAL := 0.0;         (* Thermal zone 70 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_71       : LREAL := 0.0;         (* Thermal zone 71 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_72       : LREAL := 0.0;         (* Thermal zone 72 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_73       : LREAL := 0.0;         (* Thermal zone 73 SSR pulse-width modulation duty [%] *)
    Zone_HeaterPWM_Cmd_74       : LREAL := 0.0;         (* Thermal zone 74 SSR pulse-width modulation duty [%] *)

    (* --- 4. 128-Zone Segmented Air-Ring Thermal Profile Commands [%] --- *)
    AirRing_SegHeater_Cmd       : ARRAY[1..128] OF LREAL; (* 128 segmented air-ring cartridge heating duty [%] *)

    (* --- 5. IBC, Calibrating Cage, Haul-Off & Turning Bar Actuator Commands --- *)
    IBC_SupplyVFD_Cmd_pct       : LREAL := 0.0;         (* IBC chilled supply blower VFD speed [%] *)
    IBC_ExhaustVFD_Cmd_pct      : LREAL := 0.0;         (* IBC heated exhaust blower VFD speed [%] *)
    IBC_SupplyDamper_Cmd_pct    : LREAL := 50.0;        (* IBC supply air balancing damper position [%] *)
    IBC_ExhaustDamper_Cmd_pct   : LREAL := 50.0;        (* IBC exhaust air balancing damper position [%] *)
    AirRing_BlowerVFD_Cmd_pct   : LREAL := 0.0;         (* External dual-lip cooling air blower VFD [%] *)
    AirRing_UpperLipGap_Cmd_mm  : LREAL := 15.0;        (* Dual-lip motorized upper ring gap setpoint [mm] *)
    HaulOff_LineSpeed_Cmd_mpm   : LREAL := 0.0;         (* Primary nip haul-off web velocity command [m/min] *)
    HaulOff_OscVel_Cmd_dps      : LREAL := 0.0;         (* 360-degree reversing haul-off angular speed [deg/s] *)
    HaulOff_NipPress_Cmd_bar    : LREAL := 0.0;         (* Primary nip roll pneumatic clamping command [bar] *)
    TurningBar_AirReg_Cmd_bar   : LREAL := 2.8;         (* Turning bar air-cushion proportional regulator [bar] *)
    HaulOff_TensionTrim_Cmd_N   : LREAL := 0.0;         (* Dynamic dancer web tension trim command [N] *)

    (* --- 6. Voted TMR Process Variables & Observer Estimates --- *)
    Voted_DiePress_bar          : LREAL := 0.0;         (* 2oo3 voted 12-layer spiral die melt pressure [bar] *)
    Voted_IBCPress_Pa           : LREAL := 0.0;         (* 2oo3 voted IBC bubble gauge overpressure [Pa] *)
    Voted_LineSpeed_mpm         : LREAL := 0.0;         (* 2oo3 voted primary haul-off web velocity [m/min] *)
    Voted_BubbleDia_mm          : LREAL := 0.0;         (* 2oo3 voted calibrating cage bubble diameter [mm] *)
    Obs_TotalThroughput_kgh     : LREAL := 0.0;         (* Observer reconciled total 12-layer throughput [kg/h] *)
    Obs_EVOH_MeltTemp_C         : LREAL := 0.0;         (* Spiral mandrel observer EVOH core melt temp [deg C] *)
    Obs_PA_MeltTemp_C           : LREAL := 0.0;         (* Spiral mandrel observer PA6 core melt temp [deg C] *)
    Obs_MeanGauge_um            : LREAL := 0.0;         (* Spatial-filtered 128-sector mean film gauge [um] *)
    Obs_TwoSigmaGauge_um        : LREAL := 0.0;         (* Online 2-sigma circumferential gauge spread [um] *)
    Obs_TwoSigmaGauge_pct       : LREAL := 0.0;         (* Online 2-sigma gauge variation percentage [%] *)
    Obs_LayflatWidth_mm         : LREAL := 0.0;         (* Bubble layflat width estimate (0.5*pi*D) [mm] *)
    Obs_BlowUpRatio             : LREAL := 0.0;         (* Instantaneous Blow-Up Ratio (BUR = D_bub / D_die) [-] *)
    Obs_DrawDownRatio           : LREAL := 0.0;         (* Instantaneous Draw-Down Ratio (DDR) [-] *)
    Obs_SpecificEnergy_kWhkg    : LREAL := 0.0;         (* Specific extrusion electrical energy consumption [kWh/kg] *)
    Obs_CageAirflowImbalance_pct: LREAL := 0.0;         (* IBC supply vs exhaust airflow balancing delta [%] *)
    TotalElectricalPower_kW     : LREAL := 0.0;         (* Total line instantaneous active electrical power [kW] *)

    (* --- 7. Statistical Process Control (SPC) Quality KPIs (50-Roll Buffer) --- *)
    SPC_RollingMean_um          : LREAL := 0.0;         (* 50-roll rolling grand mean film thickness [um] *)
    SPC_RollingStdDev_um        : LREAL := 0.0;         (* 50-roll rolling gauge standard deviation [um] *)
    SPC_Cp_Index                : LREAL := 0.0;         (* Process capability potential index Cp [-] *)
    SPC_Cpk_Index               : LREAL := 0.0;         (* Process capability centering index Cpk [-] *)
    SPC_CompletedRolls_Count    : UDINT := 0;           (* Total jumbo production rolls tracked in buffer [-] *)

    (* --- 8. Safety Instrumented System (SIS) Cat 4 / PL e Status Outputs --- *)
    SIS_SafeStop_Active         : BOOL  := TRUE;        (* Safe Torque Off / SIS trip latched (TRUE=Safe/Tripped) [-] *)
    SIS_DriveSTO_En             : BOOL  := FALSE;       (* 12 Extruders + Haul-Off STO enable (TRUE=Energized) [-] *)
    SIS_HeaterContactor_En      : BOOL  := FALSE;       (* 74-Zone thermal main safety contactor enable [-] *)
    SIS_TripReasonCode          : DWORD := 16#00000000; (* Bit-packed safety trip cause diagnostic word [-] *)
    SIS_ResetRequired           : BOOL  := FALSE;       (* Latched safety shutdown requiring monitored reset [-] *)

    (* --- 9. 32-Bit Bit-Packed Industrial Telemetry & Status Registers --- *)
    StatWord_System_DW          : DWORD := 16#00000000; (* PackML, line permissive & supervisory state telemetry [-] *)
    StatWord_Extruders_DW       : DWORD := 16#00000000; (* 12-Extruder & LIW gravimetric feeder health word [-] *)
    StatWord_IBC_Cage_DW        : DWORD := 16#00000000; (* IBC dynamic airflow & 12-sector cage health word [-] *)
    StatWord_HaulOff_DW         : DWORD := 16#00000000; (* 360-deg oscillating haul-off & web tension status [-] *)
    StatWord_TMR_Health_DW      : DWORD := 16#00000000; (* 32-bit bit-packed TMR voting status register [-] *)
    StatWord_Alarms_Active_0_DW : DWORD := 16#00000000; (* ISA-18.2 active alarms bitfield 1..32 [-] *)
    StatWord_Alarms_Active_1_DW : DWORD := 16#00000000; (* ISA-18.2 active alarms bitfield 33..60 [-] *)
    StatWord_Alarms_Unack_0_DW  : DWORD := 16#00000000; (* ISA-18.2 unacknowledged alarms bitfield 1..32 [-] *)
    StatWord_Alarms_Unack_1_DW  : DWORD := 16#00000000; (* ISA-18.2 unacknowledged alarms bitfield 33..60 [-] *)
    AlarmWord_Crit_DW           : DWORD := 16#00000000; (* 32-bit packed Critical/High-Priority ISA-18.2 alarms [-] *)
    AlarmWord_Warn_DW           : DWORD := 16#00000000; (* 32-bit packed Medium/Low-Priority ISA-18.2 alarms [-] *)
    ISA18_ActiveAlarmCount      : INT   := 0;           (* Total active unacknowledged or latched alarms [-] *)
    ISA18_HighestPriority       : INT   := 0;           (* Highest active ISA-18.2 priority (0..4) [-] *)
END_VAR

VAR
    (* --- 1. Internal Scan Period, Edge Detectors & Initialization --- *)
    InitDone                    : BOOL  := FALSE;       (* First scan power-up initialization latch [-] *)
    dt_s                        : LREAL := 0.020;       (* Clamped deterministic scan period [s] *)
    PackML_StatePrev            : INT   := 0;           (* PackML state in previous PLC execution scan [-] *)
    PackML_SubStep              : INT   := 0;           (* PackML transition substep sequencer [-] *)
    PackML_SubStepTmr_s         : LREAL := 0.0;         (* Substep dwell timer [s] *)
    Cmd_Start_RE                : BOOL  := FALSE;       (* Rising edge detect for Cmd_Start [-] *)
    Cmd_Start_M                 : BOOL  := FALSE;       (* Edge memory for Cmd_Start [-] *)
    Cmd_Stop_RE                 : BOOL  := FALSE;       (* Rising edge detect for Cmd_Stop [-] *)
    Cmd_Stop_M                  : BOOL  := FALSE;       (* Edge memory for Cmd_Stop [-] *)
    Cmd_Reset_RE                : BOOL  := FALSE;       (* Rising edge detect for Cmd_Reset [-] *)
    Cmd_Reset_M                 : BOOL  := FALSE;       (* Edge memory for Cmd_Reset [-] *)
    Cmd_RollChange_RE           : BOOL  := FALSE;       (* Rising edge detect for roll splice [-] *)
    Cmd_RollChange_M            : BOOL  := FALSE;       (* Edge memory for roll splice [-] *)
    GaugeScan_SyncPulse_RE      : BOOL  := FALSE;       (* Rising edge detect for scanner 360-deg index [-] *)
    GaugeScan_SyncPulse_M       : BOOL  := FALSE;       (* Edge memory for scanner index [-] *)
    SIF_SafetyReset_RE          : BOOL  := FALSE;       (* Rising edge detect for manual safety reset [-] *)
    SIF_SafetyReset_M           : BOOL  := FALSE;       (* Edge memory for manual safety reset [-] *)

    (* --- 2. Discrete Cyber-Physical State-Space Matrices & Observer Variables --- *)
    (* State Vector x [8x1]: 1=Throughput[kg/h], 2=DiePress[bar], 3=IBCPress[Pa], 4=BubbleDia[mm], 5=FrostLine[mm], 6=Gauge[um], 7=EVOHMeltTemp[deg C], 8=WebTension[N] *)
    (* Input Vector u [6x1]: 1=ScrewSpeedTrim[rpm], 2=IBCFlowDiff[m3/h], 3=AirRingBlowerTrim[%], 4=LineSpeedTrim[m/min], 5=DieTempTrim[deg C], 6=NipForceTrim[N] *)
    SS_A                        : ARRAY[1..8, 1..8] OF LREAL; (* Discrete state transition matrix (Ts=20ms) *)
    SS_B                        : ARRAY[1..8, 1..6] OF LREAL; (* Discrete control input matrix *)
    SS_C                        : ARRAY[1..8, 1..8] OF LREAL; (* Output measurement coupling matrix *)
    SS_D                        : ARRAY[1..8, 1..6] OF LREAL; (* Direct feedthrough matrix *)
    SS_L                        : ARRAY[1..8, 1..8] OF LREAL; (* Luenberger state observer gain matrix *)
    SS_x                        : ARRAY[1..8] OF LREAL;       (* Filtered state vector estimate x[k] *)
    SS_x_pred                   : ARRAY[1..8] OF LREAL;       (* A priori state propagation x[k+1|k] *)
    SS_y_meas                   : ARRAY[1..8] OF LREAL;       (* Reconciled measurement vector y[k] *)
    SS_y_est                    : ARRAY[1..8] OF LREAL;       (* Observer estimated output vector y_est[k] *)
    SS_y_err                    : ARRAY[1..8] OF LREAL;       (* Innovation / measurement residual (y - y_est) *)
    SS_u                        : ARRAY[1..6] OF LREAL;       (* Applied cyber-physical control move u[k] *)

    (* --- 3. Receding-Horizon MPC Optimization Structures (N = 8 Unrolled PGD) --- *)
    MPC_x_ref                   : ARRAY[1..8] OF LREAL;       (* MPC reference target trajectory *)
    MPC_Q                       : ARRAY[1..8] OF LREAL;       (* Quadratic state tracking penalty weights *)
    MPC_R                       : ARRAY[1..6] OF LREAL;       (* Control actuator effort penalty weights *)
    MPC_S                       : ARRAY[1..6] OF LREAL;       (* Actuator rate-of-change slew penalty weights *)
    MPC_P                       : ARRAY[1..8] OF LREAL;       (* Terminal Riccati state penalty weights *)
    MPC_u_min                   : ARRAY[1..6] OF LREAL;       (* Hard lower actuator constraints *)
    MPC_u_max                   : ARRAY[1..6] OF LREAL;       (* Hard upper actuator constraints *)
    MPC_du_max                  : ARRAY[1..6] OF LREAL;       (* Maximum allowable move per scan *)
    MPC_u_prev                  : ARRAY[1..6] OF LREAL;       (* Previous scan applied control move *)
    MPC_x_hor                   : ARRAY[0..8, 1..8] OF LREAL; (* Unrolled forward state horizon trajectory *)
    MPC_u_hor                   : ARRAY[0..7, 1..6] OF LREAL; (* Unrolled forward control horizon trajectory *)
    MPC_lam_hor                 : ARRAY[0..8, 1..8] OF LREAL; (* Unrolled backward adjoint co-state horizon *)
    MPC_grad_u                  : ARRAY[0..7, 1..6] OF LREAL; (* Unrolled objective gradient w.r.t u *)
    MPC_Cost_J                  : LREAL := 0.0;               (* Accumulated MPC quadratic objective cost *)
    MPC_StepAlpha               : LREAL := 0.0035;            (* PGD gradient descent step-size gain *)
    MPC_ActiveIter              : INT   := 0;                 (* Active solver iteration counter *)

    (* --- 4. 2oo3 Triple Modular Redundancy (TMR) Voting Structures --- *)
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

    (* --- 5. 12-Extruder LIW Mass Balance, Rheology & Spiral Mandrel Observer Variables --- *)
    Ext_ScrewGain_kg_rev        : ARRAY[1..12] OF LREAL;(* Recursive volumetric pumping factor [kg/rev] *)
    Ext_RatioInteg_rpm          : ARRAY[1..12] OF LREAL;(* Extruder ratio PI integrator [rpm] *)
    Ext_RampSpeed_rpm           : ARRAY[1..12] OF LREAL;(* Slew-rate clamped ramp speed [rpm] *)
    Spiral_LayerMassEst_kgh     : ARRAY[1..12] OF LREAL;(* Reconciled layer mass throughput [kg/h] *)
    Spiral_LayerFracAct_pct     : ARRAY[1..12] OF LREAL;(* Actual layer mass fraction [%] *)
    Spiral_LayerThickEst_um     : ARRAY[1..12] OF LREAL;(* Calculated layer thickness [um] *)
    Spiral_LayerShearRate_s1    : ARRAY[1..12] OF LREAL;(* Apparent spiral channel wall shear rate [1/s] *)
    Spiral_LayerViscosity_Pas   : ARRAY[1..12] OF LREAL;(* Non-Newtonian shear-thinning melt viscosity [Pa*s] *)
    Spiral_LayerShearHeat_W     : ARRAY[1..12] OF LREAL;(* Viscous dissipation heat generation rate [W] *)
    Spiral_LayerTempEst_C       : ARRAY[1..12] OF LREAL;(* Conduction/shear reconciled melt temp [deg C] *)

    (* --- 6. 74 Precision Thermal Zone PID Controller Internal Variables --- *)
    Zone_Err_C                  : ARRAY[1..74] OF LREAL;(* Thermal zone control error (SP - FB) [deg C] *)
    Zone_ErrPrev_C              : ARRAY[1..74] OF LREAL;(* Previous scan thermal error [deg C] *)
    Zone_Integ_pct              : ARRAY[1..74] OF LREAL;(* Anti-windup clamped integral state [%] *)
    Zone_DerivFilt_Cps          : ARRAY[1..74] OF LREAL;(* Low-pass filtered temperature derivative [deg C/s] *)
    Zone_InBand                 : ARRAY[1..74] OF BOOL; (* Zone temperature within +/-2.5 deg C soak band *)
    AllZones_SoakReady          : BOOL  := FALSE;       (* All 74 thermal zones settled in recipe soak window *)
    SoakTimer_s                 : LREAL := 0.0;         (* Continuous thermal soak qualification timer [s] *)

    (* --- 7. 128-Zone Auto-Profile Cooling Ring Decoupling & Mapping Variables --- *)
    Prof_Integ_pct              : ARRAY[1..128] OF LREAL;(* Segmented heater integral trimming memory [%] *)
    Prof_AlignedThick_um        : ARRAY[1..128] OF LREAL;(* Rotary-mapped sector thickness [um] *)
    Prof_SmoothedThick_um       : ARRAY[1..128] OF LREAL;(* Circular smoothed thickness profile [um] *)
    Prof_Error_um               : ARRAY[1..128] OF LREAL;(* Profile error per sector [um] *)
    Prof_RawCmd_pct             : ARRAY[1..128] OF LREAL;(* Raw profile heating command [%] *)
    Prof_MeanRawCmd_pct         : LREAL := 0.0;         (* Mean profile heating command [%] *)
    Prof_MeanThickness_um       : LREAL := 0.0;         (* Profile mean thickness [um] *)
    Prof_Variance_um2           : LREAL := 0.0;         (* Profile variance [um2] *)
    Prof_StdDev_um              : LREAL := 0.0;         (* Profile standard deviation [um] *)
    Prof_PhaseOffset_idx        : INT   := 0;           (* Rotary phase offset index (1..128) *)

    (* --- 8. IBC Dynamic Calibrating Cage & Dynamic Airflow Balancing Variables --- *)
    Cage_MeanUltrasonicDia_mm   : LREAL := 1400.0;      (* 12-sensor acoustic composite bubble diameter [mm] *)
    Cage_SectorDistDev_mm       : ARRAY[1..12] OF LREAL;(* Circumferential bubble asymmetry deviations [mm] *)
    IBC_FlowDiff_m3h            : LREAL := 0.0;         (* Supply flow minus exhaust flow differential [m3/h] *)
    IBC_PressureErr_Pa          : LREAL := 0.0;         (* Internal bubble pressure error (SP - Voted) [Pa] *)
    IBC_DiameterErr_mm          : LREAL := 0.0;         (* Calibrating cage diameter error (SP - Voted) [mm] *)
    IBC_PressInteg_pct          : LREAL := 50.0;        (* IBC pressure loop anti-windup integral [%] *)
    IBC_DiaInteg_pct            : LREAL := 50.0;        (* IBC diameter loop anti-windup integral [%] *)
    IBC_ExhaustVFD_Base_pct     : LREAL := 50.0;        (* Feedforward baseline exhaust blower command [%] *)

    (* --- 9. 360-Degree Oscillating Reversing Haul-Off & Web Tension Variables --- *)
    HaulOff_OscDir              : INT   := 1;           (* Oscillation direction: +1=Clockwise, -1=Counter-CW [-] *)
    HaulOff_OscDwellTmr_s       : LREAL := 0.0;         (* Dwell timer at reversal endpoints [s] *)
    HaulOff_OscProfileState     : INT   := 1;           (* S-curve generator state: 1=RampUp, 2=ConstVel, 3=RampDown, 4=Dwell *)
    HaulOff_RampSpeed_mpm       : LREAL := 0.0;         (* Primary nip ramped speed [m/min] *)
    HaulOff_TensionErr_N        : LREAL := 0.0;         (* Web tension error (Target_WebTension_N - Voted) [N] *)
    HaulOff_TensionInteg_N      : LREAL := 0.0;         (* Dancer tension regulator integral memory [N] *)
    HaulOff_TurningBarAirErr_bar: LREAL := 0.0;         (* Turning bar flotation pressure error [bar] *)
    HaulOff_TurningBarInteg_bar : LREAL := 0.0;         (* Turning bar air regulator integral memory [bar] *)

    (* --- 10. ANSI/ISA-18.2 60-Channel Alarm Management Internal Structures --- *)
    Alm_Active                  : ARRAY[1..60] OF BOOL; (* Alarm actively tripped past debounce *)
    Alm_Latched                 : ARRAY[1..60] OF BOOL; (* Alarm latched awaiting operator acknowledge *)
    Alm_Acked                   : ARRAY[1..60] OF BOOL; (* Operator acknowledge flag *)
    Alm_Shelved                 : ARRAY[1..60] OF BOOL; (* Operator 30-min shelved suppression flag *)
    Alm_OnDelayTmr_s            : ARRAY[1..60] OF LREAL;(* Trip debounce time accumulator [s] *)
    Alm_OffDelayTmr_s           : ARRAY[1..60] OF LREAL;(* Clear debounce time accumulator [s] *)
    Alm_ShelveTmr_s             : ARRAY[1..60] OF LREAL;(* Remaining shelved suppression time [s] *)
    Alm_UnackTmr_s              : ARRAY[1..60] OF LREAL;(* Elapsed time unacknowledged [s] *)
    Alm_Escalated               : ARRAY[1..60] OF BOOL; (* Alarm priority escalated to critical *)
    Alm_Priority                : ARRAY[1..60] OF INT;  (* Alarm priority level: 1=Info, 2=Low, 3=Medium, 4=High *)

    (* --- 11. ISO 13849-1 Cat 4 / PL e Dual-Channel Safety Monitoring Variables --- *)
    SIS_EStop_DiscrepTmr_s      : LREAL := 0.0;         (* E-Stop discrepancy debounce timer [s] *)
    SIS_DiePress_DiscrepTmr_s   : LREAL := 0.0;         (* Die pressure discrepancy debounce timer [s] *)
    SIS_NipDoor_DiscrepTmr_s    : LREAL := 0.0;         (* Nip guard door discrepancy timer [s] *)
    SIS_ThermRun_DiscrepTmr_s   : LREAL := 0.0;         (* Thermal runaway discrepancy timer [s] *)
    SIS_TurningBar_DiscrepTmr_s : LREAL := 0.0;         (* Turning bar flotation discrepancy timer [s] *)
    SIS_EDM_FaultTmr_s          : LREAL := 0.0;         (* EDM contactor fault debounce timer [s] *)
    SIS_Latch_EStop             : BOOL  := FALSE;       (* Latched E-Stop fault *)
    SIS_Latch_DieOverPress      : BOOL  := FALSE;       (* Latched die overpressure fault *)
    SIS_Latch_NipGuard          : BOOL  := FALSE;       (* Latched nip guard door fault *)
    SIS_Latch_ThermRunaway      : BOOL  := FALSE;       (* Latched thermal runaway fault *)
    SIS_Latch_TurningBar        : BOOL  := FALSE;       (* Latched turning bar pressure fault *)
    SIS_Latch_Discrepancy       : BOOL  := FALSE;       (* Latched dual-channel discrepancy fault *)
    SIS_Latch_EDMFault          : BOOL  := FALSE;       (* Latched EDM contactor monitoring fault *)
    SIS_DiscrFault_Latched      : BOOL  := FALSE;       (* Cat 4 cross-channel discrepancy hardware fault latched *)
    SIS_TrippedLatched          : BOOL  := TRUE;        (* Latched master safety trip state *)

    (* --- 12. Rolling 50-Roll Statistical Process Control (SPC) Quality Memory --- *)
    SPC_Buffer_RollMean_um      : ARRAY[1..50] OF LREAL;(* Circular buffer storing mean thickness of last 50 rolls [um] *)
    SPC_Buffer_RollStdDev_um    : ARRAY[1..50] OF LREAL;(* Circular buffer storing 2-sigma std dev of last 50 rolls [um] *)
    SPC_HeadPtr                 : INT   := 1;           (* Buffer write head pointer (1..50) *)
    SPC_ValidRollsCount         : INT   := 0;           (* Total valid jumbo rolls populated in circular buffer (0..50) *)
    SPC_SumGaugeScan_um         : LREAL := 0.0;         (* Instantaneous scan accumulator [um] *)
    SPC_SumSqGaugeScan_um2      : LREAL := 0.0;         (* Instantaneous scan sum of squares [um2] *)
    SPC_CurrRollSum_um          : LREAL := 0.0;         (* Current roll gauge accumulator [um] *)
    SPC_CurrRollSumSq_um2       : LREAL := 0.0;         (* Current roll gauge sum of squares [um2] *)
    SPC_CurrRollSamples         : UDINT := 0;           (* Current roll sample count *)
    SPC_ActiveRollMeanAccum_um  : LREAL := 0.0;         (* Active jumbo roll thickness integrator [um*s] *)
    SPC_ActiveRollTimeAccum_s   : LREAL := 0.0;         (* Active jumbo roll elapsed integration time [s] *)

    (* --- 13. General Math Constants & Loop Indices --- *)
    PI_CONST                    : LREAL := 3.141592653589793; (* Archimedes constant pi *)
    m                           : INT   := 0;           (* MPC PGD iteration loop index *)
    h                           : INT   := 0;           (* MPC horizon time step index *)
    i                           : INT   := 0;           (* General purpose row/entity loop index *)
    j                           : INT   := 0;           (* General purpose column loop index *)
    k                           : INT   := 0;           (* General purpose loop index *)
    z                           : INT   := 0;           (* General purpose thermal zone index *)
    u                           : INT   := 0;           (* General purpose ultrasonic/control index *)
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
    (* Initialize 8x8 State Transition Matrix SS_A (Ts = 20 ms discrete blown-film bubble & die dynamics) *)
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

    (* Initialize 8x6 Input Coupling Matrix SS_B *)
    (* Inputs: u1=ScrewSpeedTrim[rpm], u2=IBCFlowDiff[m3/h], u3=AirRingBlower[%], u4=LineSpeedTrim[m/min], u5=DieTempTrim[deg C], u6=NipForceTrim[N] *)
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

    (* Initialize 8x8 Output Matrix SS_C and 8x6 Direct Feedthrough Matrix SS_D *)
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

    (* Initialize 8x8 Luenberger Observer Gain Matrix SS_L (Pole-Placed Fast Convergence) *)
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

    FOR i := 1 TO 12 DO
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
        Prof_Error_um[i] := 0.0;
        Prof_RawCmd_pct[i] := 50.0;
    END_FOR;

    FOR i := 1 TO 60 DO
        Alm_Active[i] := FALSE;
        Alm_Latched[i] := FALSE;
        Alm_Acked[i] := TRUE;
        Alm_Shelved[i] := FALSE;
        Alm_OnDelayTmr_s[i] := 0.0;
        Alm_OffDelayTmr_s[i] := 0.0;
        Alm_ShelveTmr_s[i] := 0.0;
        Alm_UnackTmr_s[i] := 0.0;
        Alm_Escalated[i] := FALSE;
        IF i <= 16 THEN
            Alm_Priority[i] := 4; (* Critical ISA-18.2 Priority *)
        ELSIF i <= 36 THEN
            Alm_Priority[i] := 3; (* High ISA-18.2 Priority *)
        ELSIF i <= 52 THEN
            Alm_Priority[i] := 2; (* Medium ISA-18.2 Priority *)
        ELSE
            Alm_Priority[i] := 1; (* Low / Diagnostic ISA-18.2 Priority *)
        END_IF;
    END_FOR;

    FOR i := 1 TO 50 DO
        SPC_Buffer_RollMean_um[i] := Target_TotalGauge_um;
        SPC_Buffer_RollStdDev_um[i] := 1.2;
    END_FOR;
    InitDone := TRUE;
END_IF;

(* =================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* =================================================================================================== *)
(* --- 1.1 Triad 1: 12-Layer Main Die Manifold Melt Pressure [bar] --- *)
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
    TMR_DiePress_LastGood := Voted_DiePress_bar;
    TMR_DiePress_BumplessBias := 0.0;
ELSIF TMR_DiePress_ChValid[1] AND TMR_DiePress_ChValid[2] THEN
    (* Degraded 2oo2: Average Channels 1 and 2 *)
    TMR_DiePress_Mode := 2;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := FALSE;
    Voted_DiePress_bar := 0.5 * (TMR_DiePress_ChA_bar + TMR_DiePress_ChB_bar);
    TMR_DiePress_LastGood := Voted_DiePress_bar;
ELSIF TMR_DiePress_ChValid[2] AND TMR_DiePress_ChValid[3] THEN
    (* Degraded 2oo2: Average Channels 2 and 3 *)
    TMR_DiePress_Mode := 2;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := FALSE;
    Voted_DiePress_bar := 0.5 * (TMR_DiePress_ChB_bar + TMR_DiePress_ChC_bar);
    TMR_DiePress_LastGood := Voted_DiePress_bar;
ELSIF TMR_DiePress_ChValid[1] AND TMR_DiePress_ChValid[3] THEN
    (* Degraded 2oo2: Average Channels 1 and 3 *)
    TMR_DiePress_Mode := 2;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := FALSE;
    Voted_DiePress_bar := 0.5 * (TMR_DiePress_ChA_bar + TMR_DiePress_ChC_bar);
    TMR_DiePress_LastGood := Voted_DiePress_bar;
ELSIF TMR_DiePress_ChValid[1] THEN
    (* Degraded 1oo1: Channel 1 Only *)
    TMR_DiePress_Mode := 1;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := FALSE;
    Voted_DiePress_bar := TMR_DiePress_ChA_bar;
    TMR_DiePress_LastGood := Voted_DiePress_bar;
ELSIF TMR_DiePress_ChValid[2] THEN
    (* Degraded 1oo1: Channel 2 Only *)
    TMR_DiePress_Mode := 1;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := FALSE;
    Voted_DiePress_bar := TMR_DiePress_ChB_bar;
    TMR_DiePress_LastGood := Voted_DiePress_bar;
ELSIF TMR_DiePress_ChValid[3] THEN
    (* Degraded 1oo1: Channel 3 Only *)
    TMR_DiePress_Mode := 1;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := FALSE;
    Voted_DiePress_bar := TMR_DiePress_ChC_bar;
    TMR_DiePress_LastGood := Voted_DiePress_bar;
ELSE
    (* Total Triad Loss (0oo3): Hold Last Known Good Value & Trigger High Priority Alarm *)
    TMR_DiePress_Mode := 0;
    TMR_DiePress_DegradedAlarm := TRUE;
    TMR_DiePress_AllFailAlarm := TRUE;
    Voted_DiePress_bar := TMR_DiePress_LastGood;
END_IF;

(* --- 1.2 Triad 2: Internal Bubble Cooling (IBC) Differential Gauge Overpressure [Pa] --- *)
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
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
    TMR_IBCPress_BumplessBias := 0.0;
ELSIF TMR_IBCPress_ChValid[1] AND TMR_IBCPress_ChValid[2] THEN
    (* Degraded 2oo2: Average Channels 1 and 2 *)
    TMR_IBCPress_Mode := 2;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := FALSE;
    Voted_IBCPress_Pa := 0.5 * (TMR_IBCPress_ChA_Pa + TMR_IBCPress_ChB_Pa);
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
ELSIF TMR_IBCPress_ChValid[2] AND TMR_IBCPress_ChValid[3] THEN
    (* Degraded 2oo2: Average Channels 2 and 3 *)
    TMR_IBCPress_Mode := 2;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := FALSE;
    Voted_IBCPress_Pa := 0.5 * (TMR_IBCPress_ChB_Pa + TMR_IBCPress_ChC_Pa);
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
ELSIF TMR_IBCPress_ChValid[1] AND TMR_IBCPress_ChValid[3] THEN
    (* Degraded 2oo2: Average Channels 1 and 3 *)
    TMR_IBCPress_Mode := 2;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := FALSE;
    Voted_IBCPress_Pa := 0.5 * (TMR_IBCPress_ChA_Pa + TMR_IBCPress_ChC_Pa);
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
ELSIF TMR_IBCPress_ChValid[1] THEN
    (* Degraded 1oo1: Channel 1 Only *)
    TMR_IBCPress_Mode := 1;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := FALSE;
    Voted_IBCPress_Pa := TMR_IBCPress_ChA_Pa;
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
ELSIF TMR_IBCPress_ChValid[2] THEN
    (* Degraded 1oo1: Channel 2 Only *)
    TMR_IBCPress_Mode := 1;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := FALSE;
    Voted_IBCPress_Pa := TMR_IBCPress_ChB_Pa;
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
ELSIF TMR_IBCPress_ChValid[3] THEN
    (* Degraded 1oo1: Channel 3 Only *)
    TMR_IBCPress_Mode := 1;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := FALSE;
    Voted_IBCPress_Pa := TMR_IBCPress_ChC_Pa;
    TMR_IBCPress_LastGood := Voted_IBCPress_Pa;
ELSE
    (* Total Triad Loss (0oo3): Hold Last Known Good Value & Trigger High Priority Alarm *)
    TMR_IBCPress_Mode := 0;
    TMR_IBCPress_DegradedAlarm := TRUE;
    TMR_IBCPress_AllFailAlarm := TRUE;
    Voted_IBCPress_Pa := TMR_IBCPress_LastGood;
END_IF;

(* --- 1.3 Triad 3: Primary Reversing Haul-Off Nip Roll Line Velocity [m/min] --- *)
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
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
    TMR_LineSpeed_BumplessBias := 0.0;
ELSIF TMR_LineSpeed_ChValid[1] AND TMR_LineSpeed_ChValid[2] THEN
    (* Degraded 2oo2: Average Channels 1 and 2 *)
    TMR_LineSpeed_Mode := 2;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := FALSE;
    Voted_LineSpeed_mpm := 0.5 * (TMR_LineSpeed_ChA_mpm + TMR_LineSpeed_ChB_mpm);
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
ELSIF TMR_LineSpeed_ChValid[2] AND TMR_LineSpeed_ChValid[3] THEN
    (* Degraded 2oo2: Average Channels 2 and 3 *)
    TMR_LineSpeed_Mode := 2;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := FALSE;
    Voted_LineSpeed_mpm := 0.5 * (TMR_LineSpeed_ChB_mpm + TMR_LineSpeed_ChC_mpm);
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
ELSIF TMR_LineSpeed_ChValid[1] AND TMR_LineSpeed_ChValid[3] THEN
    (* Degraded 2oo2: Average Channels 1 and 3 *)
    TMR_LineSpeed_Mode := 2;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := FALSE;
    Voted_LineSpeed_mpm := 0.5 * (TMR_LineSpeed_ChA_mpm + TMR_LineSpeed_ChC_mpm);
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
ELSIF TMR_LineSpeed_ChValid[1] THEN
    (* Degraded 1oo1: Channel 1 Only *)
    TMR_LineSpeed_Mode := 1;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := FALSE;
    Voted_LineSpeed_mpm := TMR_LineSpeed_ChA_mpm;
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
ELSIF TMR_LineSpeed_ChValid[2] THEN
    (* Degraded 1oo1: Channel 2 Only *)
    TMR_LineSpeed_Mode := 1;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := FALSE;
    Voted_LineSpeed_mpm := TMR_LineSpeed_ChB_mpm;
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
ELSIF TMR_LineSpeed_ChValid[3] THEN
    (* Degraded 1oo1: Channel 3 Only *)
    TMR_LineSpeed_Mode := 1;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := FALSE;
    Voted_LineSpeed_mpm := TMR_LineSpeed_ChC_mpm;
    TMR_LineSpeed_LastGood := Voted_LineSpeed_mpm;
ELSE
    (* Total Triad Loss (0oo3): Hold Last Known Good Value & Trigger High Priority Alarm *)
    TMR_LineSpeed_Mode := 0;
    TMR_LineSpeed_DegradedAlarm := TRUE;
    TMR_LineSpeed_AllFailAlarm := TRUE;
    Voted_LineSpeed_mpm := TMR_LineSpeed_LastGood;
END_IF;

(* --- 1.4 Triad 4: IBC Ultrasonic Calibrating Cage Composite Bubble Diameter [mm] --- *)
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
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
    TMR_BubbleDia_BumplessBias := 0.0;
ELSIF TMR_BubbleDia_ChValid[1] AND TMR_BubbleDia_ChValid[2] THEN
    (* Degraded 2oo2: Average Channels 1 and 2 *)
    TMR_BubbleDia_Mode := 2;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := FALSE;
    Voted_BubbleDia_mm := 0.5 * (TMR_BubbleDia_ChA_mm + TMR_BubbleDia_ChB_mm);
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
ELSIF TMR_BubbleDia_ChValid[2] AND TMR_BubbleDia_ChValid[3] THEN
    (* Degraded 2oo2: Average Channels 2 and 3 *)
    TMR_BubbleDia_Mode := 2;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := FALSE;
    Voted_BubbleDia_mm := 0.5 * (TMR_BubbleDia_ChB_mm + TMR_BubbleDia_ChC_mm);
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
ELSIF TMR_BubbleDia_ChValid[1] AND TMR_BubbleDia_ChValid[3] THEN
    (* Degraded 2oo2: Average Channels 1 and 3 *)
    TMR_BubbleDia_Mode := 2;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := FALSE;
    Voted_BubbleDia_mm := 0.5 * (TMR_BubbleDia_ChA_mm + TMR_BubbleDia_ChC_mm);
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
ELSIF TMR_BubbleDia_ChValid[1] THEN
    (* Degraded 1oo1: Channel 1 Only *)
    TMR_BubbleDia_Mode := 1;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := FALSE;
    Voted_BubbleDia_mm := TMR_BubbleDia_ChA_mm;
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
ELSIF TMR_BubbleDia_ChValid[2] THEN
    (* Degraded 1oo1: Channel 2 Only *)
    TMR_BubbleDia_Mode := 1;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := FALSE;
    Voted_BubbleDia_mm := TMR_BubbleDia_ChB_mm;
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
ELSIF TMR_BubbleDia_ChValid[3] THEN
    (* Degraded 1oo1: Channel 3 Only *)
    TMR_BubbleDia_Mode := 1;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := FALSE;
    Voted_BubbleDia_mm := TMR_BubbleDia_ChC_mm;
    TMR_BubbleDia_LastGood := Voted_BubbleDia_mm;
ELSE
    (* Total Triad Loss (0oo3): Hold Last Known Good Value & Trigger High Priority Alarm *)
    TMR_BubbleDia_Mode := 0;
    TMR_BubbleDia_DegradedAlarm := TRUE;
    TMR_BubbleDia_AllFailAlarm := TRUE;
    Voted_BubbleDia_mm := TMR_BubbleDia_LastGood;
END_IF;


(* =================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & 12-LAYER RADIAL MELT OBSERVER     *)
(* =================================================================================================== *)

(* --- 2.1 Twelve-Extruder Gravimetric Loss-in-Weight (LIW) Mass-Balance & Screw Gain Observer --- *)
Obs_TotalThroughput_kgh := 0.0;
(* Extruder 01 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_01) AND (Ext_ScrewSpeed_FB_01 > 5.0) AND (Grav_MassFlow_FB_01 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[1] := (0.985 * Ext_ScrewGain_kg_rev[1]) + (0.015 * (Grav_MassFlow_FB_01 / (Ext_ScrewSpeed_FB_01 * 60.0)));
    IF Ext_ScrewGain_kg_rev[1] < 0.05 THEN
        Ext_ScrewGain_kg_rev[1] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[1] > 12.0 THEN
        Ext_ScrewGain_kg_rev[1] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[1] := (0.75 * Grav_MassFlow_FB_01) + (0.25 * Ext_ScrewGain_kg_rev[1] * Ext_ScrewSpeed_FB_01 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[1] := Ext_ScrewGain_kg_rev[1] * Ext_ScrewSpeed_FB_01 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[1];

(* Extruder 02 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_02) AND (Ext_ScrewSpeed_FB_02 > 5.0) AND (Grav_MassFlow_FB_02 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[2] := (0.985 * Ext_ScrewGain_kg_rev[2]) + (0.015 * (Grav_MassFlow_FB_02 / (Ext_ScrewSpeed_FB_02 * 60.0)));
    IF Ext_ScrewGain_kg_rev[2] < 0.05 THEN
        Ext_ScrewGain_kg_rev[2] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[2] > 12.0 THEN
        Ext_ScrewGain_kg_rev[2] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[2] := (0.75 * Grav_MassFlow_FB_02) + (0.25 * Ext_ScrewGain_kg_rev[2] * Ext_ScrewSpeed_FB_02 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[2] := Ext_ScrewGain_kg_rev[2] * Ext_ScrewSpeed_FB_02 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[2];

(* Extruder 03 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_03) AND (Ext_ScrewSpeed_FB_03 > 5.0) AND (Grav_MassFlow_FB_03 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[3] := (0.985 * Ext_ScrewGain_kg_rev[3]) + (0.015 * (Grav_MassFlow_FB_03 / (Ext_ScrewSpeed_FB_03 * 60.0)));
    IF Ext_ScrewGain_kg_rev[3] < 0.05 THEN
        Ext_ScrewGain_kg_rev[3] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[3] > 12.0 THEN
        Ext_ScrewGain_kg_rev[3] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[3] := (0.75 * Grav_MassFlow_FB_03) + (0.25 * Ext_ScrewGain_kg_rev[3] * Ext_ScrewSpeed_FB_03 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[3] := Ext_ScrewGain_kg_rev[3] * Ext_ScrewSpeed_FB_03 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[3];

(* Extruder 04 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_04) AND (Ext_ScrewSpeed_FB_04 > 5.0) AND (Grav_MassFlow_FB_04 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[4] := (0.985 * Ext_ScrewGain_kg_rev[4]) + (0.015 * (Grav_MassFlow_FB_04 / (Ext_ScrewSpeed_FB_04 * 60.0)));
    IF Ext_ScrewGain_kg_rev[4] < 0.05 THEN
        Ext_ScrewGain_kg_rev[4] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[4] > 12.0 THEN
        Ext_ScrewGain_kg_rev[4] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[4] := (0.75 * Grav_MassFlow_FB_04) + (0.25 * Ext_ScrewGain_kg_rev[4] * Ext_ScrewSpeed_FB_04 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[4] := Ext_ScrewGain_kg_rev[4] * Ext_ScrewSpeed_FB_04 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[4];

(* Extruder 05 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_05) AND (Ext_ScrewSpeed_FB_05 > 5.0) AND (Grav_MassFlow_FB_05 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[5] := (0.985 * Ext_ScrewGain_kg_rev[5]) + (0.015 * (Grav_MassFlow_FB_05 / (Ext_ScrewSpeed_FB_05 * 60.0)));
    IF Ext_ScrewGain_kg_rev[5] < 0.05 THEN
        Ext_ScrewGain_kg_rev[5] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[5] > 12.0 THEN
        Ext_ScrewGain_kg_rev[5] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[5] := (0.75 * Grav_MassFlow_FB_05) + (0.25 * Ext_ScrewGain_kg_rev[5] * Ext_ScrewSpeed_FB_05 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[5] := Ext_ScrewGain_kg_rev[5] * Ext_ScrewSpeed_FB_05 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[5];

(* Extruder 06 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_06) AND (Ext_ScrewSpeed_FB_06 > 5.0) AND (Grav_MassFlow_FB_06 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[6] := (0.985 * Ext_ScrewGain_kg_rev[6]) + (0.015 * (Grav_MassFlow_FB_06 / (Ext_ScrewSpeed_FB_06 * 60.0)));
    IF Ext_ScrewGain_kg_rev[6] < 0.05 THEN
        Ext_ScrewGain_kg_rev[6] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[6] > 12.0 THEN
        Ext_ScrewGain_kg_rev[6] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[6] := (0.75 * Grav_MassFlow_FB_06) + (0.25 * Ext_ScrewGain_kg_rev[6] * Ext_ScrewSpeed_FB_06 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[6] := Ext_ScrewGain_kg_rev[6] * Ext_ScrewSpeed_FB_06 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[6];

(* Extruder 07 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_07) AND (Ext_ScrewSpeed_FB_07 > 5.0) AND (Grav_MassFlow_FB_07 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[7] := (0.985 * Ext_ScrewGain_kg_rev[7]) + (0.015 * (Grav_MassFlow_FB_07 / (Ext_ScrewSpeed_FB_07 * 60.0)));
    IF Ext_ScrewGain_kg_rev[7] < 0.05 THEN
        Ext_ScrewGain_kg_rev[7] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[7] > 12.0 THEN
        Ext_ScrewGain_kg_rev[7] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[7] := (0.75 * Grav_MassFlow_FB_07) + (0.25 * Ext_ScrewGain_kg_rev[7] * Ext_ScrewSpeed_FB_07 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[7] := Ext_ScrewGain_kg_rev[7] * Ext_ScrewSpeed_FB_07 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[7];

(* Extruder 08 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_08) AND (Ext_ScrewSpeed_FB_08 > 5.0) AND (Grav_MassFlow_FB_08 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[8] := (0.985 * Ext_ScrewGain_kg_rev[8]) + (0.015 * (Grav_MassFlow_FB_08 / (Ext_ScrewSpeed_FB_08 * 60.0)));
    IF Ext_ScrewGain_kg_rev[8] < 0.05 THEN
        Ext_ScrewGain_kg_rev[8] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[8] > 12.0 THEN
        Ext_ScrewGain_kg_rev[8] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[8] := (0.75 * Grav_MassFlow_FB_08) + (0.25 * Ext_ScrewGain_kg_rev[8] * Ext_ScrewSpeed_FB_08 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[8] := Ext_ScrewGain_kg_rev[8] * Ext_ScrewSpeed_FB_08 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[8];

(* Extruder 09 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_09) AND (Ext_ScrewSpeed_FB_09 > 5.0) AND (Grav_MassFlow_FB_09 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[9] := (0.985 * Ext_ScrewGain_kg_rev[9]) + (0.015 * (Grav_MassFlow_FB_09 / (Ext_ScrewSpeed_FB_09 * 60.0)));
    IF Ext_ScrewGain_kg_rev[9] < 0.05 THEN
        Ext_ScrewGain_kg_rev[9] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[9] > 12.0 THEN
        Ext_ScrewGain_kg_rev[9] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[9] := (0.75 * Grav_MassFlow_FB_09) + (0.25 * Ext_ScrewGain_kg_rev[9] * Ext_ScrewSpeed_FB_09 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[9] := Ext_ScrewGain_kg_rev[9] * Ext_ScrewSpeed_FB_09 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[9];

(* Extruder 10 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_10) AND (Ext_ScrewSpeed_FB_10 > 5.0) AND (Grav_MassFlow_FB_10 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[10] := (0.985 * Ext_ScrewGain_kg_rev[10]) + (0.015 * (Grav_MassFlow_FB_10 / (Ext_ScrewSpeed_FB_10 * 60.0)));
    IF Ext_ScrewGain_kg_rev[10] < 0.05 THEN
        Ext_ScrewGain_kg_rev[10] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[10] > 12.0 THEN
        Ext_ScrewGain_kg_rev[10] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[10] := (0.75 * Grav_MassFlow_FB_10) + (0.25 * Ext_ScrewGain_kg_rev[10] * Ext_ScrewSpeed_FB_10 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[10] := Ext_ScrewGain_kg_rev[10] * Ext_ScrewSpeed_FB_10 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[10];

(* Extruder 11 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_11) AND (Ext_ScrewSpeed_FB_11 > 5.0) AND (Grav_MassFlow_FB_11 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[11] := (0.985 * Ext_ScrewGain_kg_rev[11]) + (0.015 * (Grav_MassFlow_FB_11 / (Ext_ScrewSpeed_FB_11 * 60.0)));
    IF Ext_ScrewGain_kg_rev[11] < 0.05 THEN
        Ext_ScrewGain_kg_rev[11] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[11] > 12.0 THEN
        Ext_ScrewGain_kg_rev[11] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[11] := (0.75 * Grav_MassFlow_FB_11) + (0.25 * Ext_ScrewGain_kg_rev[11] * Ext_ScrewSpeed_FB_11 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[11] := Ext_ScrewGain_kg_rev[11] * Ext_ScrewSpeed_FB_11 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[11];

(* Extruder 12 Gravimetric & Volumetric Reconciliation [kg/h] *)
IF (NOT Grav_RefillActive_12) AND (Ext_ScrewSpeed_FB_12 > 5.0) AND (Grav_MassFlow_FB_12 > 0.5) THEN
    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)
    Ext_ScrewGain_kg_rev[12] := (0.985 * Ext_ScrewGain_kg_rev[12]) + (0.015 * (Grav_MassFlow_FB_12 / (Ext_ScrewSpeed_FB_12 * 60.0)));
    IF Ext_ScrewGain_kg_rev[12] < 0.05 THEN
        Ext_ScrewGain_kg_rev[12] := 0.05;
    ELSIF Ext_ScrewGain_kg_rev[12] > 12.0 THEN
        Ext_ScrewGain_kg_rev[12] := 12.0;
    END_IF;
    Spiral_LayerMassEst_kgh[12] := (0.75 * Grav_MassFlow_FB_12) + (0.25 * Ext_ScrewGain_kg_rev[12] * Ext_ScrewSpeed_FB_12 * 60.0);
ELSE
    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)
    Spiral_LayerMassEst_kgh[12] := Ext_ScrewGain_kg_rev[12] * Ext_ScrewSpeed_FB_12 * 60.0;
END_IF;
Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[12];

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
    Spiral_LayerFracAct_pct[10] := 100.0 * (Spiral_LayerMassEst_kgh[10] / Obs_TotalThroughput_kgh);
    Spiral_LayerFracAct_pct[11] := 100.0 * (Spiral_LayerMassEst_kgh[11] / Obs_TotalThroughput_kgh);
    Spiral_LayerFracAct_pct[12] := 100.0 * (Spiral_LayerMassEst_kgh[12] / Obs_TotalThroughput_kgh);
ELSE
    Spiral_LayerFracAct_pct[1] := LayerRatio_SP_01;
    Spiral_LayerFracAct_pct[2] := LayerRatio_SP_02;
    Spiral_LayerFracAct_pct[3] := LayerRatio_SP_03;
    Spiral_LayerFracAct_pct[4] := LayerRatio_SP_04;
    Spiral_LayerFracAct_pct[5] := LayerRatio_SP_05;
    Spiral_LayerFracAct_pct[6] := LayerRatio_SP_06;
    Spiral_LayerFracAct_pct[7] := LayerRatio_SP_07;
    Spiral_LayerFracAct_pct[8] := LayerRatio_SP_08;
    Spiral_LayerFracAct_pct[9] := LayerRatio_SP_09;
    Spiral_LayerFracAct_pct[10] := LayerRatio_SP_10;
    Spiral_LayerFracAct_pct[11] := LayerRatio_SP_11;
    Spiral_LayerFracAct_pct[12] := LayerRatio_SP_12;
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
    Spiral_LayerThickEst_um[1] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[1] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_01));
ELSE
    Spiral_LayerThickEst_um[1] := 0.0;
END_IF;
Layer_EstThickness_um_01 := Spiral_LayerThickEst_um[1];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[2] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[2] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_02));
ELSE
    Spiral_LayerThickEst_um[2] := 0.0;
END_IF;
Layer_EstThickness_um_02 := Spiral_LayerThickEst_um[2];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[3] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[3] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_03));
ELSE
    Spiral_LayerThickEst_um[3] := 0.0;
END_IF;
Layer_EstThickness_um_03 := Spiral_LayerThickEst_um[3];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[4] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[4] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_04));
ELSE
    Spiral_LayerThickEst_um[4] := 0.0;
END_IF;
Layer_EstThickness_um_04 := Spiral_LayerThickEst_um[4];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[5] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[5] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_05));
ELSE
    Spiral_LayerThickEst_um[5] := 0.0;
END_IF;
Layer_EstThickness_um_05 := Spiral_LayerThickEst_um[5];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[6] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[6] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_06));
ELSE
    Spiral_LayerThickEst_um[6] := 0.0;
END_IF;
Layer_EstThickness_um_06 := Spiral_LayerThickEst_um[6];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[7] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[7] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_07));
ELSE
    Spiral_LayerThickEst_um[7] := 0.0;
END_IF;
Layer_EstThickness_um_07 := Spiral_LayerThickEst_um[7];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[8] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[8] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_08));
ELSE
    Spiral_LayerThickEst_um[8] := 0.0;
END_IF;
Layer_EstThickness_um_08 := Spiral_LayerThickEst_um[8];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[9] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[9] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_09));
ELSE
    Spiral_LayerThickEst_um[9] := 0.0;
END_IF;
Layer_EstThickness_um_09 := Spiral_LayerThickEst_um[9];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[10] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[10] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_10));
ELSE
    Spiral_LayerThickEst_um[10] := 0.0;
END_IF;
Layer_EstThickness_um_10 := Spiral_LayerThickEst_um[10];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[11] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[11] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_11));
ELSE
    Spiral_LayerThickEst_um[11] := 0.0;
END_IF;
Layer_EstThickness_um_11 := Spiral_LayerThickEst_um[11];
IF Target_MeltDensity_kgm3 > 100.0 THEN
    Spiral_LayerThickEst_um[12] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[12] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_12));
ELSE
    Spiral_LayerThickEst_um[12] := 0.0;
END_IF;
Layer_EstThickness_um_12 := Spiral_LayerThickEst_um[12];

(* --- 2.3 Twelve-Layer Spiral Mandrel Radial Melt Temperature & Viscous Shear Observer [deg C] --- *)
(* Layer 01 (Layer 01 Outer Skin Gloss HDPE/mLLDPE): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[1] := (4.0 * (Spiral_LayerMassEst_kgh[1] / (3600.0 * MAX(500.0, LayerPolymerDensity_01)))) / (PI_CONST * 1.10592000e-04);
IF Spiral_LayerShearRate_s1[1] < 0.5 THEN
    Spiral_LayerShearRate_s1[1] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[1] := 24000.0 * EXP(4500.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[1]) + 273.15)) - (1.0 / 493.15))) * EXPT(Spiral_LayerShearRate_s1[1], -0.6200);
Spiral_LayerShearHeat_W[1] := Spiral_LayerViscosity_Pas[1] * Spiral_LayerShearRate_s1[1] * Spiral_LayerShearRate_s1[1] * 0.00042;
(* Conduction heat transfer from die channel zone 06 + shear heat generation *)
Spiral_LayerTempEst_C[1] := (0.970 * Spiral_LayerTempEst_C[1]) + (0.025 * Zone_Temp_FB_06) + (0.005 * Ext_MeltTemp_FB_01) + (Spiral_LayerShearHeat_W[1] * 0.0000085 * dt_s);

(* Layer 02 (Layer 02 Sub-Skin PE/PCR Blend): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[2] := (4.0 * (Spiral_LayerMassEst_kgh[2] / (3600.0 * MAX(500.0, LayerPolymerDensity_02)))) / (PI_CONST * 9.11250000e-05);
IF Spiral_LayerShearRate_s1[2] < 0.5 THEN
    Spiral_LayerShearRate_s1[2] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[2] := 22000.0 * EXP(4400.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[2]) + 273.15)) - (1.0 / 488.15))) * EXPT(Spiral_LayerShearRate_s1[2], -0.6000);
Spiral_LayerShearHeat_W[2] := Spiral_LayerViscosity_Pas[2] * Spiral_LayerShearRate_s1[2] * Spiral_LayerShearRate_s1[2] * 0.00042;
(* Conduction heat transfer from die channel zone 12 + shear heat generation *)
Spiral_LayerTempEst_C[2] := (0.970 * Spiral_LayerTempEst_C[2]) + (0.025 * Zone_Temp_FB_12) + (0.005 * Ext_MeltTemp_FB_02) + (Spiral_LayerShearHeat_W[2] * 0.0000085 * dt_s);

(* Layer 03 (Layer 03 Outer Tie MAH-g-LLDPE): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[3] := (4.0 * (Spiral_LayerMassEst_kgh[3] / (3600.0 * MAX(500.0, LayerPolymerDensity_03)))) / (PI_CONST * 7.40880000e-05);
IF Spiral_LayerShearRate_s1[3] < 0.5 THEN
    Spiral_LayerShearRate_s1[3] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[3] := 16500.0 * EXP(4600.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[3]) + 273.15)) - (1.0 / 488.15))) * EXPT(Spiral_LayerShearRate_s1[3], -0.5500);
Spiral_LayerShearHeat_W[3] := Spiral_LayerViscosity_Pas[3] * Spiral_LayerShearRate_s1[3] * Spiral_LayerShearRate_s1[3] * 0.00042;
(* Conduction heat transfer from die channel zone 18 + shear heat generation *)
Spiral_LayerTempEst_C[3] := (0.970 * Spiral_LayerTempEst_C[3]) + (0.025 * Zone_Temp_FB_18) + (0.005 * Ext_MeltTemp_FB_03) + (Spiral_LayerShearHeat_W[3] * 0.0000085 * dt_s);

(* Layer 04 (Layer 04 Secondary Gas Barrier PA6/PA66): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[4] := (4.0 * (Spiral_LayerMassEst_kgh[4] / (3600.0 * MAX(500.0, LayerPolymerDensity_04)))) / (PI_CONST * 5.93190000e-05);
IF Spiral_LayerShearRate_s1[4] < 0.5 THEN
    Spiral_LayerShearRate_s1[4] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[4] := 29500.0 * EXP(6100.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[4]) + 273.15)) - (1.0 / 513.15))) * EXPT(Spiral_LayerShearRate_s1[4], -0.4200);
Spiral_LayerShearHeat_W[4] := Spiral_LayerViscosity_Pas[4] * Spiral_LayerShearRate_s1[4] * Spiral_LayerShearRate_s1[4] * 0.00042;
(* Conduction heat transfer from die channel zone 24 + shear heat generation *)
Spiral_LayerTempEst_C[4] := (0.970 * Spiral_LayerTempEst_C[4]) + (0.025 * Zone_Temp_FB_24) + (0.005 * Ext_MeltTemp_FB_04) + (Spiral_LayerShearHeat_W[4] * 0.0000085 * dt_s);

(* Layer 05 (Layer 05 Intermediate Tie MAH-g-PE): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[5] := (4.0 * (Spiral_LayerMassEst_kgh[5] / (3600.0 * MAX(500.0, LayerPolymerDensity_05)))) / (PI_CONST * 4.66560000e-05);
IF Spiral_LayerShearRate_s1[5] < 0.5 THEN
    Spiral_LayerShearRate_s1[5] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[5] := 16500.0 * EXP(4600.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[5]) + 273.15)) - (1.0 / 488.15))) * EXPT(Spiral_LayerShearRate_s1[5], -0.5500);
Spiral_LayerShearHeat_W[5] := Spiral_LayerViscosity_Pas[5] * Spiral_LayerShearRate_s1[5] * Spiral_LayerShearRate_s1[5] * 0.00042;
(* Conduction heat transfer from die channel zone 30 + shear heat generation *)
Spiral_LayerTempEst_C[5] := (0.970 * Spiral_LayerTempEst_C[5]) + (0.025 * Zone_Temp_FB_30) + (0.005 * Ext_MeltTemp_FB_05) + (Spiral_LayerShearHeat_W[5] * 0.0000085 * dt_s);

(* Layer 06 (Layer 06 Primary Oxygen Barrier EVOH-32): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[6] := (4.0 * (Spiral_LayerMassEst_kgh[6] / (3600.0 * MAX(500.0, LayerPolymerDensity_06)))) / (PI_CONST * 3.59370000e-05);
IF Spiral_LayerShearRate_s1[6] < 0.5 THEN
    Spiral_LayerShearRate_s1[6] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[6] := 34500.0 * EXP(6800.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[6]) + 273.15)) - (1.0 / 498.15))) * EXPT(Spiral_LayerShearRate_s1[6], -0.3800);
Spiral_LayerShearHeat_W[6] := Spiral_LayerViscosity_Pas[6] * Spiral_LayerShearRate_s1[6] * Spiral_LayerShearRate_s1[6] * 0.00042;
(* Conduction heat transfer from die channel zone 36 + shear heat generation *)
Spiral_LayerTempEst_C[6] := (0.970 * Spiral_LayerTempEst_C[6]) + (0.025 * Zone_Temp_FB_36) + (0.005 * Ext_MeltTemp_FB_06) + (Spiral_LayerShearHeat_W[6] * 0.0000085 * dt_s);

(* Layer 07 (Layer 07 Functional Core Ionomer/EVOH-38): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[7] := (4.0 * (Spiral_LayerMassEst_kgh[7] / (3600.0 * MAX(500.0, LayerPolymerDensity_07)))) / (PI_CONST * 2.70000000e-05);
IF Spiral_LayerShearRate_s1[7] < 0.5 THEN
    Spiral_LayerShearRate_s1[7] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[7] := 31000.0 * EXP(6500.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[7]) + 273.15)) - (1.0 / 503.15))) * EXPT(Spiral_LayerShearRate_s1[7], -0.4000);
Spiral_LayerShearHeat_W[7] := Spiral_LayerViscosity_Pas[7] * Spiral_LayerShearRate_s1[7] * Spiral_LayerShearRate_s1[7] * 0.00042;
(* Conduction heat transfer from die channel zone 42 + shear heat generation *)
Spiral_LayerTempEst_C[7] := (0.970 * Spiral_LayerTempEst_C[7]) + (0.025 * Zone_Temp_FB_42) + (0.005 * Ext_MeltTemp_FB_07) + (Spiral_LayerShearHeat_W[7] * 0.0000085 * dt_s);

(* Layer 08 (Layer 08 Intermediate Tie MAH-g-PE): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[8] := (4.0 * (Spiral_LayerMassEst_kgh[8] / (3600.0 * MAX(500.0, LayerPolymerDensity_08)))) / (PI_CONST * 1.96830000e-05);
IF Spiral_LayerShearRate_s1[8] < 0.5 THEN
    Spiral_LayerShearRate_s1[8] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[8] := 16500.0 * EXP(4600.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[8]) + 273.15)) - (1.0 / 488.15))) * EXPT(Spiral_LayerShearRate_s1[8], -0.5500);
Spiral_LayerShearHeat_W[8] := Spiral_LayerViscosity_Pas[8] * Spiral_LayerShearRate_s1[8] * Spiral_LayerShearRate_s1[8] * 0.00042;
(* Conduction heat transfer from die channel zone 48 + shear heat generation *)
Spiral_LayerTempEst_C[8] := (0.970 * Spiral_LayerTempEst_C[8]) + (0.025 * Zone_Temp_FB_48) + (0.005 * Ext_MeltTemp_FB_08) + (Spiral_LayerShearHeat_W[8] * 0.0000085 * dt_s);

(* Layer 09 (Layer 09 Structural Core Barrier PA6): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[9] := (4.0 * (Spiral_LayerMassEst_kgh[9] / (3600.0 * MAX(500.0, LayerPolymerDensity_09)))) / (PI_CONST * 1.38240000e-05);
IF Spiral_LayerShearRate_s1[9] < 0.5 THEN
    Spiral_LayerShearRate_s1[9] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[9] := 30000.0 * EXP(6100.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[9]) + 273.15)) - (1.0 / 513.15))) * EXPT(Spiral_LayerShearRate_s1[9], -0.4300);
Spiral_LayerShearHeat_W[9] := Spiral_LayerViscosity_Pas[9] * Spiral_LayerShearRate_s1[9] * Spiral_LayerShearRate_s1[9] * 0.00042;
(* Conduction heat transfer from die channel zone 54 + shear heat generation *)
Spiral_LayerTempEst_C[9] := (0.970 * Spiral_LayerTempEst_C[9]) + (0.025 * Zone_Temp_FB_54) + (0.005 * Ext_MeltTemp_FB_09) + (Spiral_LayerShearHeat_W[9] * 0.0000085 * dt_s);

(* Layer 10 (Layer 10 Inner Tie MAH-g-PE): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[10] := (4.0 * (Spiral_LayerMassEst_kgh[10] / (3600.0 * MAX(500.0, LayerPolymerDensity_10)))) / (PI_CONST * 9.26100000e-06);
IF Spiral_LayerShearRate_s1[10] < 0.5 THEN
    Spiral_LayerShearRate_s1[10] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[10] := 16500.0 * EXP(4600.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[10]) + 273.15)) - (1.0 / 488.15))) * EXPT(Spiral_LayerShearRate_s1[10], -0.5500);
Spiral_LayerShearHeat_W[10] := Spiral_LayerViscosity_Pas[10] * Spiral_LayerShearRate_s1[10] * Spiral_LayerShearRate_s1[10] * 0.00042;
(* Conduction heat transfer from die channel zone 60 + shear heat generation *)
Spiral_LayerTempEst_C[10] := (0.970 * Spiral_LayerTempEst_C[10]) + (0.025 * Zone_Temp_FB_60) + (0.005 * Ext_MeltTemp_FB_10) + (Spiral_LayerShearHeat_W[10] * 0.0000085 * dt_s);

(* Layer 11 (Layer 11 Sub-Skin Polyolefin Core): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[11] := (4.0 * (Spiral_LayerMassEst_kgh[11] / (3600.0 * MAX(500.0, LayerPolymerDensity_11)))) / (PI_CONST * 5.83200000e-06);
IF Spiral_LayerShearRate_s1[11] < 0.5 THEN
    Spiral_LayerShearRate_s1[11] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[11] := 21000.0 * EXP(4400.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[11]) + 273.15)) - (1.0 / 488.15))) * EXPT(Spiral_LayerShearRate_s1[11], -0.6000);
Spiral_LayerShearHeat_W[11] := Spiral_LayerViscosity_Pas[11] * Spiral_LayerShearRate_s1[11] * Spiral_LayerShearRate_s1[11] * 0.00042;
(* Conduction heat transfer from die channel zone 66 + shear heat generation *)
Spiral_LayerTempEst_C[11] := (0.970 * Spiral_LayerTempEst_C[11]) + (0.025 * Zone_Temp_FB_66) + (0.005 * Ext_MeltTemp_FB_11) + (Spiral_LayerShearHeat_W[11] * 0.0000085 * dt_s);

(* Layer 12 (Layer 12 Inner Sealant Metallocene): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)
Spiral_LayerShearRate_s1[12] := (4.0 * (Spiral_LayerMassEst_kgh[12] / (3600.0 * MAX(500.0, LayerPolymerDensity_12)))) / (PI_CONST * 3.37500000e-06);
IF Spiral_LayerShearRate_s1[12] < 0.5 THEN
    Spiral_LayerShearRate_s1[12] := 0.5;
END_IF;
Spiral_LayerViscosity_Pas[12] := 18500.0 * EXP(4200.0 * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[12]) + 273.15)) - (1.0 / 488.15))) * EXPT(Spiral_LayerShearRate_s1[12], -0.5800);
Spiral_LayerShearHeat_W[12] := Spiral_LayerViscosity_Pas[12] * Spiral_LayerShearRate_s1[12] * Spiral_LayerShearRate_s1[12] * 0.00042;
(* Conduction heat transfer from die channel zone 72 + shear heat generation *)
Spiral_LayerTempEst_C[12] := (0.970 * Spiral_LayerTempEst_C[12]) + (0.025 * Zone_Temp_FB_72) + (0.005 * Ext_MeltTemp_FB_12) + (Spiral_LayerShearHeat_W[12] * 0.0000085 * dt_s);

(* Publish Reconciled Barrier Layer Melt Temperatures *)
Obs_EVOH_MeltTemp_C := Spiral_LayerTempEst_C[6];
Obs_PA_MeltTemp_C := Spiral_LayerTempEst_C[9];

(* --- 2.4 Cyber-Physical 8x8 Luenberger State-Space Observer Estimation --- *)
(* Reconcile Measured Output Vector y_meas[1..8] Deviations from Operational Centerline *)
SS_y_meas[1] := Obs_TotalThroughput_kgh - Target_TotalThroughput_kgh; (* Output 1: Mass Flow Dev [kg/h] *)
SS_y_meas[2] := Voted_DiePress_bar - 320.0;                       (* Output 2: Die Pressure Dev [bar] *)
SS_y_meas[3] := Voted_IBCPress_Pa - Target_IBC_Pressure_Pa;         (* Output 3: IBC Pressure Dev [Pa] *)
SS_y_meas[4] := Voted_BubbleDia_mm - ((2.0 * Target_Layflat_mm) / PI_CONST); (* Output 4: Bubble Diameter Dev [mm] *)
SS_y_meas[5] := AirRing_FrostLine_FB_mm - Target_FrostLine_mm;     (* Output 5: Frost-Line Height Dev [mm] *)
SS_y_meas[6] := Obs_MeanGauge_um - Target_TotalGauge_um;            (* Output 6: Film Gauge Dev [um] *)
SS_y_meas[7] := Obs_EVOH_MeltTemp_C - LayerMeltTemp_SP_06;          (* Output 7: EVOH Core Melt Temp Dev [deg C] *)
SS_y_meas[8] := HaulOff_WebTension_FB_N - Target_WebTension_N;      (* Output 8: Haul-Off Web Tension Dev [N] *)

(* Calculate Output Prediction y_est = C * x + D * u and Innovation Residual (y_meas - y_est) *)
SS_y_est[1] := (SS_C[1,1] * SS_x[1]) + (SS_C[1,2] * SS_x[2]) + (SS_C[1,3] * SS_x[3]) + (SS_C[1,4] * SS_x[4]) + (SS_C[1,5] * SS_x[5]) + (SS_C[1,6] * SS_x[6]) + (SS_C[1,7] * SS_x[7]) + (SS_C[1,8] * SS_x[8]) + (SS_D[1,1] * SS_u[1]) + (SS_D[1,2] * SS_u[2]) + (SS_D[1,3] * SS_u[3]) + (SS_D[1,4] * SS_u[4]) + (SS_D[1,5] * SS_u[5]) + (SS_D[1,6] * SS_u[6]);
SS_y_err[1] := SS_y_meas[1] - SS_y_est[1];
SS_y_est[2] := (SS_C[2,1] * SS_x[1]) + (SS_C[2,2] * SS_x[2]) + (SS_C[2,3] * SS_x[3]) + (SS_C[2,4] * SS_x[4]) + (SS_C[2,5] * SS_x[5]) + (SS_C[2,6] * SS_x[6]) + (SS_C[2,7] * SS_x[7]) + (SS_C[2,8] * SS_x[8]) + (SS_D[2,1] * SS_u[1]) + (SS_D[2,2] * SS_u[2]) + (SS_D[2,3] * SS_u[3]) + (SS_D[2,4] * SS_u[4]) + (SS_D[2,5] * SS_u[5]) + (SS_D[2,6] * SS_u[6]);
SS_y_err[2] := SS_y_meas[2] - SS_y_est[2];
SS_y_est[3] := (SS_C[3,1] * SS_x[1]) + (SS_C[3,2] * SS_x[2]) + (SS_C[3,3] * SS_x[3]) + (SS_C[3,4] * SS_x[4]) + (SS_C[3,5] * SS_x[5]) + (SS_C[3,6] * SS_x[6]) + (SS_C[3,7] * SS_x[7]) + (SS_C[3,8] * SS_x[8]) + (SS_D[3,1] * SS_u[1]) + (SS_D[3,2] * SS_u[2]) + (SS_D[3,3] * SS_u[3]) + (SS_D[3,4] * SS_u[4]) + (SS_D[3,5] * SS_u[5]) + (SS_D[3,6] * SS_u[6]);
SS_y_err[3] := SS_y_meas[3] - SS_y_est[3];
SS_y_est[4] := (SS_C[4,1] * SS_x[1]) + (SS_C[4,2] * SS_x[2]) + (SS_C[4,3] * SS_x[3]) + (SS_C[4,4] * SS_x[4]) + (SS_C[4,5] * SS_x[5]) + (SS_C[4,6] * SS_x[6]) + (SS_C[4,7] * SS_x[7]) + (SS_C[4,8] * SS_x[8]) + (SS_D[4,1] * SS_u[1]) + (SS_D[4,2] * SS_u[2]) + (SS_D[4,3] * SS_u[3]) + (SS_D[4,4] * SS_u[4]) + (SS_D[4,5] * SS_u[5]) + (SS_D[4,6] * SS_u[6]);
SS_y_err[4] := SS_y_meas[4] - SS_y_est[4];
SS_y_est[5] := (SS_C[5,1] * SS_x[1]) + (SS_C[5,2] * SS_x[2]) + (SS_C[5,3] * SS_x[3]) + (SS_C[5,4] * SS_x[4]) + (SS_C[5,5] * SS_x[5]) + (SS_C[5,6] * SS_x[6]) + (SS_C[5,7] * SS_x[7]) + (SS_C[5,8] * SS_x[8]) + (SS_D[5,1] * SS_u[1]) + (SS_D[5,2] * SS_u[2]) + (SS_D[5,3] * SS_u[3]) + (SS_D[5,4] * SS_u[4]) + (SS_D[5,5] * SS_u[5]) + (SS_D[5,6] * SS_u[6]);
SS_y_err[5] := SS_y_meas[5] - SS_y_est[5];
SS_y_est[6] := (SS_C[6,1] * SS_x[1]) + (SS_C[6,2] * SS_x[2]) + (SS_C[6,3] * SS_x[3]) + (SS_C[6,4] * SS_x[4]) + (SS_C[6,5] * SS_x[5]) + (SS_C[6,6] * SS_x[6]) + (SS_C[6,7] * SS_x[7]) + (SS_C[6,8] * SS_x[8]) + (SS_D[6,1] * SS_u[1]) + (SS_D[6,2] * SS_u[2]) + (SS_D[6,3] * SS_u[3]) + (SS_D[6,4] * SS_u[4]) + (SS_D[6,5] * SS_u[5]) + (SS_D[6,6] * SS_u[6]);
SS_y_err[6] := SS_y_meas[6] - SS_y_est[6];
SS_y_est[7] := (SS_C[7,1] * SS_x[1]) + (SS_C[7,2] * SS_x[2]) + (SS_C[7,3] * SS_x[3]) + (SS_C[7,4] * SS_x[4]) + (SS_C[7,5] * SS_x[5]) + (SS_C[7,6] * SS_x[6]) + (SS_C[7,7] * SS_x[7]) + (SS_C[7,8] * SS_x[8]) + (SS_D[7,1] * SS_u[1]) + (SS_D[7,2] * SS_u[2]) + (SS_D[7,3] * SS_u[3]) + (SS_D[7,4] * SS_u[4]) + (SS_D[7,5] * SS_u[5]) + (SS_D[7,6] * SS_u[6]);
SS_y_err[7] := SS_y_meas[7] - SS_y_est[7];
SS_y_est[8] := (SS_C[8,1] * SS_x[1]) + (SS_C[8,2] * SS_x[2]) + (SS_C[8,3] * SS_x[3]) + (SS_C[8,4] * SS_x[4]) + (SS_C[8,5] * SS_x[5]) + (SS_C[8,6] * SS_x[6]) + (SS_C[8,7] * SS_x[7]) + (SS_C[8,8] * SS_x[8]) + (SS_D[8,1] * SS_u[1]) + (SS_D[8,2] * SS_u[2]) + (SS_D[8,3] * SS_u[3]) + (SS_D[8,4] * SS_u[4]) + (SS_D[8,5] * SS_u[5]) + (SS_D[8,6] * SS_u[6]);
SS_y_err[8] := SS_y_meas[8] - SS_y_est[8];

(* Propagate Discrete Cyber-Physical State Estimate: x[k+1] = A * x[k] + B * u[k] + L * y_err[k] *)
SS_x_pred[1] := (SS_A[1,1] * SS_x[1]) + (SS_A[1,2] * SS_x[2]) + (SS_A[1,3] * SS_x[3]) + (SS_A[1,4] * SS_x[4]) + (SS_A[1,5] * SS_x[5]) + (SS_A[1,6] * SS_x[6]) + (SS_A[1,7] * SS_x[7]) + (SS_A[1,8] * SS_x[8]) + (SS_B[1,1] * SS_u[1]) + (SS_B[1,2] * SS_u[2]) + (SS_B[1,3] * SS_u[3]) + (SS_B[1,4] * SS_u[4]) + (SS_B[1,5] * SS_u[5]) + (SS_B[1,6] * SS_u[6]) + (SS_L[1,1] * SS_y_err[1]) + (SS_L[1,2] * SS_y_err[2]) + (SS_L[1,3] * SS_y_err[3]) + (SS_L[1,4] * SS_y_err[4]) + (SS_L[1,5] * SS_y_err[5]) + (SS_L[1,6] * SS_y_err[6]) + (SS_L[1,7] * SS_y_err[7]) + (SS_L[1,8] * SS_y_err[8]);
SS_x_pred[2] := (SS_A[2,1] * SS_x[1]) + (SS_A[2,2] * SS_x[2]) + (SS_A[2,3] * SS_x[3]) + (SS_A[2,4] * SS_x[4]) + (SS_A[2,5] * SS_x[5]) + (SS_A[2,6] * SS_x[6]) + (SS_A[2,7] * SS_x[7]) + (SS_A[2,8] * SS_x[8]) + (SS_B[2,1] * SS_u[1]) + (SS_B[2,2] * SS_u[2]) + (SS_B[2,3] * SS_u[3]) + (SS_B[2,4] * SS_u[4]) + (SS_B[2,5] * SS_u[5]) + (SS_B[2,6] * SS_u[6]) + (SS_L[2,1] * SS_y_err[1]) + (SS_L[2,2] * SS_y_err[2]) + (SS_L[2,3] * SS_y_err[3]) + (SS_L[2,4] * SS_y_err[4]) + (SS_L[2,5] * SS_y_err[5]) + (SS_L[2,6] * SS_y_err[6]) + (SS_L[2,7] * SS_y_err[7]) + (SS_L[2,8] * SS_y_err[8]);
SS_x_pred[3] := (SS_A[3,1] * SS_x[1]) + (SS_A[3,2] * SS_x[2]) + (SS_A[3,3] * SS_x[3]) + (SS_A[3,4] * SS_x[4]) + (SS_A[3,5] * SS_x[5]) + (SS_A[3,6] * SS_x[6]) + (SS_A[3,7] * SS_x[7]) + (SS_A[3,8] * SS_x[8]) + (SS_B[3,1] * SS_u[1]) + (SS_B[3,2] * SS_u[2]) + (SS_B[3,3] * SS_u[3]) + (SS_B[3,4] * SS_u[4]) + (SS_B[3,5] * SS_u[5]) + (SS_B[3,6] * SS_u[6]) + (SS_L[3,1] * SS_y_err[1]) + (SS_L[3,2] * SS_y_err[2]) + (SS_L[3,3] * SS_y_err[3]) + (SS_L[3,4] * SS_y_err[4]) + (SS_L[3,5] * SS_y_err[5]) + (SS_L[3,6] * SS_y_err[6]) + (SS_L[3,7] * SS_y_err[7]) + (SS_L[3,8] * SS_y_err[8]);
SS_x_pred[4] := (SS_A[4,1] * SS_x[1]) + (SS_A[4,2] * SS_x[2]) + (SS_A[4,3] * SS_x[3]) + (SS_A[4,4] * SS_x[4]) + (SS_A[4,5] * SS_x[5]) + (SS_A[4,6] * SS_x[6]) + (SS_A[4,7] * SS_x[7]) + (SS_A[4,8] * SS_x[8]) + (SS_B[4,1] * SS_u[1]) + (SS_B[4,2] * SS_u[2]) + (SS_B[4,3] * SS_u[3]) + (SS_B[4,4] * SS_u[4]) + (SS_B[4,5] * SS_u[5]) + (SS_B[4,6] * SS_u[6]) + (SS_L[4,1] * SS_y_err[1]) + (SS_L[4,2] * SS_y_err[2]) + (SS_L[4,3] * SS_y_err[3]) + (SS_L[4,4] * SS_y_err[4]) + (SS_L[4,5] * SS_y_err[5]) + (SS_L[4,6] * SS_y_err[6]) + (SS_L[4,7] * SS_y_err[7]) + (SS_L[4,8] * SS_y_err[8]);
SS_x_pred[5] := (SS_A[5,1] * SS_x[1]) + (SS_A[5,2] * SS_x[2]) + (SS_A[5,3] * SS_x[3]) + (SS_A[5,4] * SS_x[4]) + (SS_A[5,5] * SS_x[5]) + (SS_A[5,6] * SS_x[6]) + (SS_A[5,7] * SS_x[7]) + (SS_A[5,8] * SS_x[8]) + (SS_B[5,1] * SS_u[1]) + (SS_B[5,2] * SS_u[2]) + (SS_B[5,3] * SS_u[3]) + (SS_B[5,4] * SS_u[4]) + (SS_B[5,5] * SS_u[5]) + (SS_B[5,6] * SS_u[6]) + (SS_L[5,1] * SS_y_err[1]) + (SS_L[5,2] * SS_y_err[2]) + (SS_L[5,3] * SS_y_err[3]) + (SS_L[5,4] * SS_y_err[4]) + (SS_L[5,5] * SS_y_err[5]) + (SS_L[5,6] * SS_y_err[6]) + (SS_L[5,7] * SS_y_err[7]) + (SS_L[5,8] * SS_y_err[8]);
SS_x_pred[6] := (SS_A[6,1] * SS_x[1]) + (SS_A[6,2] * SS_x[2]) + (SS_A[6,3] * SS_x[3]) + (SS_A[6,4] * SS_x[4]) + (SS_A[6,5] * SS_x[5]) + (SS_A[6,6] * SS_x[6]) + (SS_A[6,7] * SS_x[7]) + (SS_A[6,8] * SS_x[8]) + (SS_B[6,1] * SS_u[1]) + (SS_B[6,2] * SS_u[2]) + (SS_B[6,3] * SS_u[3]) + (SS_B[6,4] * SS_u[4]) + (SS_B[6,5] * SS_u[5]) + (SS_B[6,6] * SS_u[6]) + (SS_L[6,1] * SS_y_err[1]) + (SS_L[6,2] * SS_y_err[2]) + (SS_L[6,3] * SS_y_err[3]) + (SS_L[6,4] * SS_y_err[4]) + (SS_L[6,5] * SS_y_err[5]) + (SS_L[6,6] * SS_y_err[6]) + (SS_L[6,7] * SS_y_err[7]) + (SS_L[6,8] * SS_y_err[8]);
SS_x_pred[7] := (SS_A[7,1] * SS_x[1]) + (SS_A[7,2] * SS_x[2]) + (SS_A[7,3] * SS_x[3]) + (SS_A[7,4] * SS_x[4]) + (SS_A[7,5] * SS_x[5]) + (SS_A[7,6] * SS_x[6]) + (SS_A[7,7] * SS_x[7]) + (SS_A[7,8] * SS_x[8]) + (SS_B[7,1] * SS_u[1]) + (SS_B[7,2] * SS_u[2]) + (SS_B[7,3] * SS_u[3]) + (SS_B[7,4] * SS_u[4]) + (SS_B[7,5] * SS_u[5]) + (SS_B[7,6] * SS_u[6]) + (SS_L[7,1] * SS_y_err[1]) + (SS_L[7,2] * SS_y_err[2]) + (SS_L[7,3] * SS_y_err[3]) + (SS_L[7,4] * SS_y_err[4]) + (SS_L[7,5] * SS_y_err[5]) + (SS_L[7,6] * SS_y_err[6]) + (SS_L[7,7] * SS_y_err[7]) + (SS_L[7,8] * SS_y_err[8]);
SS_x_pred[8] := (SS_A[8,1] * SS_x[1]) + (SS_A[8,2] * SS_x[2]) + (SS_A[8,3] * SS_x[3]) + (SS_A[8,4] * SS_x[4]) + (SS_A[8,5] * SS_x[5]) + (SS_A[8,6] * SS_x[6]) + (SS_A[8,7] * SS_x[7]) + (SS_A[8,8] * SS_x[8]) + (SS_B[8,1] * SS_u[1]) + (SS_B[8,2] * SS_u[2]) + (SS_B[8,3] * SS_u[3]) + (SS_B[8,4] * SS_u[4]) + (SS_B[8,5] * SS_u[5]) + (SS_B[8,6] * SS_u[6]) + (SS_L[8,1] * SS_y_err[1]) + (SS_L[8,2] * SS_y_err[2]) + (SS_L[8,3] * SS_y_err[3]) + (SS_L[8,4] * SS_y_err[4]) + (SS_L[8,5] * SS_y_err[5]) + (SS_L[8,6] * SS_y_err[6]) + (SS_L[8,7] * SS_y_err[7]) + (SS_L[8,8] * SS_y_err[8]);
SS_x[1] := SS_x_pred[1];
SS_x[2] := SS_x_pred[2];
SS_x[3] := SS_x_pred[3];
SS_x[4] := SS_x_pred[4];
SS_x[5] := SS_x_pred[5];
SS_x[6] := SS_x_pred[6];
SS_x[7] := SS_x_pred[7];
SS_x[8] := SS_x_pred[8];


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
(* PHASE 4: 17-STATE PACKML FSM, 74-ZONE THERMAL PID, 12-EXTRUDER RATIO & IBC/HAUL-OFF ACTUATION       *)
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

(* --- 4.2 74-Zone Barrel, Screen Changer, Feedblock & Spiral Die PID Thermal Controllers --- *)
AllZones_SoakReady := TRUE;
(* Zone 01: Extruder 01 Sub-Zone 1 [deg C] *)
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
    Zone_HeaterPWM_Cmd_01 := (2.20 * Zone_Err_C[1]) + Zone_Integ_pct[1] + (3.80 * Zone_DerivFilt_Cps[1]);
    IF Zone_HeaterPWM_Cmd_01 < 0.0 THEN
        Zone_HeaterPWM_Cmd_01 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_01 > 100.0 THEN
        Zone_HeaterPWM_Cmd_01 := 100.0;
    END_IF;
END_IF;

(* Zone 02: Extruder 01 Sub-Zone 2 [deg C] *)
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
    Zone_HeaterPWM_Cmd_02 := (2.20 * Zone_Err_C[2]) + Zone_Integ_pct[2] + (3.80 * Zone_DerivFilt_Cps[2]);
    IF Zone_HeaterPWM_Cmd_02 < 0.0 THEN
        Zone_HeaterPWM_Cmd_02 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_02 > 100.0 THEN
        Zone_HeaterPWM_Cmd_02 := 100.0;
    END_IF;
END_IF;

(* Zone 03: Extruder 01 Sub-Zone 3 [deg C] *)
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
    Zone_HeaterPWM_Cmd_03 := (2.20 * Zone_Err_C[3]) + Zone_Integ_pct[3] + (3.80 * Zone_DerivFilt_Cps[3]);
    IF Zone_HeaterPWM_Cmd_03 < 0.0 THEN
        Zone_HeaterPWM_Cmd_03 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_03 > 100.0 THEN
        Zone_HeaterPWM_Cmd_03 := 100.0;
    END_IF;
END_IF;

(* Zone 04: Extruder 01 Sub-Zone 4 [deg C] *)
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
    Zone_HeaterPWM_Cmd_04 := (2.20 * Zone_Err_C[4]) + Zone_Integ_pct[4] + (3.80 * Zone_DerivFilt_Cps[4]);
    IF Zone_HeaterPWM_Cmd_04 < 0.0 THEN
        Zone_HeaterPWM_Cmd_04 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_04 > 100.0 THEN
        Zone_HeaterPWM_Cmd_04 := 100.0;
    END_IF;
END_IF;

(* Zone 05: Extruder 01 Sub-Zone 5 [deg C] *)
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
    Zone_HeaterPWM_Cmd_05 := (2.20 * Zone_Err_C[5]) + Zone_Integ_pct[5] + (3.80 * Zone_DerivFilt_Cps[5]);
    IF Zone_HeaterPWM_Cmd_05 < 0.0 THEN
        Zone_HeaterPWM_Cmd_05 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_05 > 100.0 THEN
        Zone_HeaterPWM_Cmd_05 := 100.0;
    END_IF;
END_IF;

(* Zone 06: Extruder 01 Sub-Zone 6 [deg C] *)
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
    Zone_HeaterPWM_Cmd_06 := (2.20 * (Zone_Err_C[6] + SS_u[5])) + Zone_Integ_pct[6] + (3.80 * Zone_DerivFilt_Cps[6]);
    IF Zone_HeaterPWM_Cmd_06 < 0.0 THEN
        Zone_HeaterPWM_Cmd_06 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_06 > 100.0 THEN
        Zone_HeaterPWM_Cmd_06 := 100.0;
    END_IF;
END_IF;

(* Zone 07: Extruder 02 Sub-Zone 1 [deg C] *)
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
    Zone_HeaterPWM_Cmd_07 := (2.20 * Zone_Err_C[7]) + Zone_Integ_pct[7] + (3.80 * Zone_DerivFilt_Cps[7]);
    IF Zone_HeaterPWM_Cmd_07 < 0.0 THEN
        Zone_HeaterPWM_Cmd_07 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_07 > 100.0 THEN
        Zone_HeaterPWM_Cmd_07 := 100.0;
    END_IF;
END_IF;

(* Zone 08: Extruder 02 Sub-Zone 2 [deg C] *)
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
    Zone_HeaterPWM_Cmd_08 := (2.20 * Zone_Err_C[8]) + Zone_Integ_pct[8] + (3.80 * Zone_DerivFilt_Cps[8]);
    IF Zone_HeaterPWM_Cmd_08 < 0.0 THEN
        Zone_HeaterPWM_Cmd_08 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_08 > 100.0 THEN
        Zone_HeaterPWM_Cmd_08 := 100.0;
    END_IF;
END_IF;

(* Zone 09: Extruder 02 Sub-Zone 3 [deg C] *)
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
    Zone_HeaterPWM_Cmd_09 := (2.20 * Zone_Err_C[9]) + Zone_Integ_pct[9] + (3.80 * Zone_DerivFilt_Cps[9]);
    IF Zone_HeaterPWM_Cmd_09 < 0.0 THEN
        Zone_HeaterPWM_Cmd_09 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_09 > 100.0 THEN
        Zone_HeaterPWM_Cmd_09 := 100.0;
    END_IF;
END_IF;

(* Zone 10: Extruder 02 Sub-Zone 4 [deg C] *)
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
    Zone_HeaterPWM_Cmd_10 := (2.20 * Zone_Err_C[10]) + Zone_Integ_pct[10] + (3.80 * Zone_DerivFilt_Cps[10]);
    IF Zone_HeaterPWM_Cmd_10 < 0.0 THEN
        Zone_HeaterPWM_Cmd_10 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_10 > 100.0 THEN
        Zone_HeaterPWM_Cmd_10 := 100.0;
    END_IF;
END_IF;

(* Zone 11: Extruder 02 Sub-Zone 5 [deg C] *)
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
    Zone_HeaterPWM_Cmd_11 := (2.20 * Zone_Err_C[11]) + Zone_Integ_pct[11] + (3.80 * Zone_DerivFilt_Cps[11]);
    IF Zone_HeaterPWM_Cmd_11 < 0.0 THEN
        Zone_HeaterPWM_Cmd_11 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_11 > 100.0 THEN
        Zone_HeaterPWM_Cmd_11 := 100.0;
    END_IF;
END_IF;

(* Zone 12: Extruder 02 Sub-Zone 6 [deg C] *)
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
    Zone_HeaterPWM_Cmd_12 := (2.20 * (Zone_Err_C[12] + SS_u[5])) + Zone_Integ_pct[12] + (3.80 * Zone_DerivFilt_Cps[12]);
    IF Zone_HeaterPWM_Cmd_12 < 0.0 THEN
        Zone_HeaterPWM_Cmd_12 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_12 > 100.0 THEN
        Zone_HeaterPWM_Cmd_12 := 100.0;
    END_IF;
END_IF;

(* Zone 13: Extruder 03 Sub-Zone 1 [deg C] *)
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
    Zone_HeaterPWM_Cmd_13 := (2.20 * Zone_Err_C[13]) + Zone_Integ_pct[13] + (3.80 * Zone_DerivFilt_Cps[13]);
    IF Zone_HeaterPWM_Cmd_13 < 0.0 THEN
        Zone_HeaterPWM_Cmd_13 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_13 > 100.0 THEN
        Zone_HeaterPWM_Cmd_13 := 100.0;
    END_IF;
END_IF;

(* Zone 14: Extruder 03 Sub-Zone 2 [deg C] *)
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
    Zone_HeaterPWM_Cmd_14 := (2.20 * Zone_Err_C[14]) + Zone_Integ_pct[14] + (3.80 * Zone_DerivFilt_Cps[14]);
    IF Zone_HeaterPWM_Cmd_14 < 0.0 THEN
        Zone_HeaterPWM_Cmd_14 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_14 > 100.0 THEN
        Zone_HeaterPWM_Cmd_14 := 100.0;
    END_IF;
END_IF;

(* Zone 15: Extruder 03 Sub-Zone 3 [deg C] *)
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
    Zone_HeaterPWM_Cmd_15 := (2.20 * Zone_Err_C[15]) + Zone_Integ_pct[15] + (3.80 * Zone_DerivFilt_Cps[15]);
    IF Zone_HeaterPWM_Cmd_15 < 0.0 THEN
        Zone_HeaterPWM_Cmd_15 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_15 > 100.0 THEN
        Zone_HeaterPWM_Cmd_15 := 100.0;
    END_IF;
END_IF;

(* Zone 16: Extruder 03 Sub-Zone 4 [deg C] *)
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
    Zone_HeaterPWM_Cmd_16 := (2.20 * Zone_Err_C[16]) + Zone_Integ_pct[16] + (3.80 * Zone_DerivFilt_Cps[16]);
    IF Zone_HeaterPWM_Cmd_16 < 0.0 THEN
        Zone_HeaterPWM_Cmd_16 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_16 > 100.0 THEN
        Zone_HeaterPWM_Cmd_16 := 100.0;
    END_IF;
END_IF;

(* Zone 17: Extruder 03 Sub-Zone 5 [deg C] *)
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
    Zone_HeaterPWM_Cmd_17 := (2.20 * Zone_Err_C[17]) + Zone_Integ_pct[17] + (3.80 * Zone_DerivFilt_Cps[17]);
    IF Zone_HeaterPWM_Cmd_17 < 0.0 THEN
        Zone_HeaterPWM_Cmd_17 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_17 > 100.0 THEN
        Zone_HeaterPWM_Cmd_17 := 100.0;
    END_IF;
END_IF;

(* Zone 18: Extruder 03 Sub-Zone 6 [deg C] *)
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
    Zone_HeaterPWM_Cmd_18 := (2.20 * (Zone_Err_C[18] + SS_u[5])) + Zone_Integ_pct[18] + (3.80 * Zone_DerivFilt_Cps[18]);
    IF Zone_HeaterPWM_Cmd_18 < 0.0 THEN
        Zone_HeaterPWM_Cmd_18 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_18 > 100.0 THEN
        Zone_HeaterPWM_Cmd_18 := 100.0;
    END_IF;
END_IF;

(* Zone 19: Extruder 04 Sub-Zone 1 [deg C] *)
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
    Zone_HeaterPWM_Cmd_19 := (2.50 * Zone_Err_C[19]) + Zone_Integ_pct[19] + (3.80 * Zone_DerivFilt_Cps[19]);
    IF Zone_HeaterPWM_Cmd_19 < 0.0 THEN
        Zone_HeaterPWM_Cmd_19 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_19 > 100.0 THEN
        Zone_HeaterPWM_Cmd_19 := 100.0;
    END_IF;
END_IF;

(* Zone 20: Extruder 04 Sub-Zone 2 [deg C] *)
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
    Zone_HeaterPWM_Cmd_20 := (2.50 * Zone_Err_C[20]) + Zone_Integ_pct[20] + (3.80 * Zone_DerivFilt_Cps[20]);
    IF Zone_HeaterPWM_Cmd_20 < 0.0 THEN
        Zone_HeaterPWM_Cmd_20 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_20 > 100.0 THEN
        Zone_HeaterPWM_Cmd_20 := 100.0;
    END_IF;
END_IF;

(* Zone 21: Extruder 04 Sub-Zone 3 [deg C] *)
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
    Zone_HeaterPWM_Cmd_21 := (2.50 * Zone_Err_C[21]) + Zone_Integ_pct[21] + (3.80 * Zone_DerivFilt_Cps[21]);
    IF Zone_HeaterPWM_Cmd_21 < 0.0 THEN
        Zone_HeaterPWM_Cmd_21 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_21 > 100.0 THEN
        Zone_HeaterPWM_Cmd_21 := 100.0;
    END_IF;
END_IF;

(* Zone 22: Extruder 04 Sub-Zone 4 [deg C] *)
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
    Zone_HeaterPWM_Cmd_22 := (2.50 * Zone_Err_C[22]) + Zone_Integ_pct[22] + (3.80 * Zone_DerivFilt_Cps[22]);
    IF Zone_HeaterPWM_Cmd_22 < 0.0 THEN
        Zone_HeaterPWM_Cmd_22 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_22 > 100.0 THEN
        Zone_HeaterPWM_Cmd_22 := 100.0;
    END_IF;
END_IF;

(* Zone 23: Extruder 04 Sub-Zone 5 [deg C] *)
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
    Zone_HeaterPWM_Cmd_23 := (2.50 * Zone_Err_C[23]) + Zone_Integ_pct[23] + (3.80 * Zone_DerivFilt_Cps[23]);
    IF Zone_HeaterPWM_Cmd_23 < 0.0 THEN
        Zone_HeaterPWM_Cmd_23 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_23 > 100.0 THEN
        Zone_HeaterPWM_Cmd_23 := 100.0;
    END_IF;
END_IF;

(* Zone 24: Extruder 04 Sub-Zone 6 [deg C] *)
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
    Zone_HeaterPWM_Cmd_24 := (2.50 * (Zone_Err_C[24] + SS_u[5])) + Zone_Integ_pct[24] + (3.80 * Zone_DerivFilt_Cps[24]);
    IF Zone_HeaterPWM_Cmd_24 < 0.0 THEN
        Zone_HeaterPWM_Cmd_24 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_24 > 100.0 THEN
        Zone_HeaterPWM_Cmd_24 := 100.0;
    END_IF;
END_IF;

(* Zone 25: Extruder 05 Sub-Zone 1 [deg C] *)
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
        Zone_Integ_pct[25] := Zone_Integ_pct[25] + (0.025 * Zone_Err_C[25] * dt_s);
    END_IF;
    IF Zone_Integ_pct[25] < 0.0 THEN
        Zone_Integ_pct[25] := 0.0;
    ELSIF Zone_Integ_pct[25] > 65.0 THEN
        Zone_Integ_pct[25] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_25 := (2.20 * Zone_Err_C[25]) + Zone_Integ_pct[25] + (3.80 * Zone_DerivFilt_Cps[25]);
    IF Zone_HeaterPWM_Cmd_25 < 0.0 THEN
        Zone_HeaterPWM_Cmd_25 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_25 > 100.0 THEN
        Zone_HeaterPWM_Cmd_25 := 100.0;
    END_IF;
END_IF;

(* Zone 26: Extruder 05 Sub-Zone 2 [deg C] *)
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
        Zone_Integ_pct[26] := Zone_Integ_pct[26] + (0.025 * Zone_Err_C[26] * dt_s);
    END_IF;
    IF Zone_Integ_pct[26] < 0.0 THEN
        Zone_Integ_pct[26] := 0.0;
    ELSIF Zone_Integ_pct[26] > 65.0 THEN
        Zone_Integ_pct[26] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_26 := (2.20 * Zone_Err_C[26]) + Zone_Integ_pct[26] + (3.80 * Zone_DerivFilt_Cps[26]);
    IF Zone_HeaterPWM_Cmd_26 < 0.0 THEN
        Zone_HeaterPWM_Cmd_26 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_26 > 100.0 THEN
        Zone_HeaterPWM_Cmd_26 := 100.0;
    END_IF;
END_IF;

(* Zone 27: Extruder 05 Sub-Zone 3 [deg C] *)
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
        Zone_Integ_pct[27] := Zone_Integ_pct[27] + (0.025 * Zone_Err_C[27] * dt_s);
    END_IF;
    IF Zone_Integ_pct[27] < 0.0 THEN
        Zone_Integ_pct[27] := 0.0;
    ELSIF Zone_Integ_pct[27] > 65.0 THEN
        Zone_Integ_pct[27] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_27 := (2.20 * Zone_Err_C[27]) + Zone_Integ_pct[27] + (3.80 * Zone_DerivFilt_Cps[27]);
    IF Zone_HeaterPWM_Cmd_27 < 0.0 THEN
        Zone_HeaterPWM_Cmd_27 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_27 > 100.0 THEN
        Zone_HeaterPWM_Cmd_27 := 100.0;
    END_IF;
END_IF;

(* Zone 28: Extruder 05 Sub-Zone 4 [deg C] *)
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
        Zone_Integ_pct[28] := Zone_Integ_pct[28] + (0.025 * Zone_Err_C[28] * dt_s);
    END_IF;
    IF Zone_Integ_pct[28] < 0.0 THEN
        Zone_Integ_pct[28] := 0.0;
    ELSIF Zone_Integ_pct[28] > 65.0 THEN
        Zone_Integ_pct[28] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_28 := (2.20 * Zone_Err_C[28]) + Zone_Integ_pct[28] + (3.80 * Zone_DerivFilt_Cps[28]);
    IF Zone_HeaterPWM_Cmd_28 < 0.0 THEN
        Zone_HeaterPWM_Cmd_28 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_28 > 100.0 THEN
        Zone_HeaterPWM_Cmd_28 := 100.0;
    END_IF;
END_IF;

(* Zone 29: Extruder 05 Sub-Zone 5 [deg C] *)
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
        Zone_Integ_pct[29] := Zone_Integ_pct[29] + (0.025 * Zone_Err_C[29] * dt_s);
    END_IF;
    IF Zone_Integ_pct[29] < 0.0 THEN
        Zone_Integ_pct[29] := 0.0;
    ELSIF Zone_Integ_pct[29] > 65.0 THEN
        Zone_Integ_pct[29] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_29 := (2.20 * Zone_Err_C[29]) + Zone_Integ_pct[29] + (3.80 * Zone_DerivFilt_Cps[29]);
    IF Zone_HeaterPWM_Cmd_29 < 0.0 THEN
        Zone_HeaterPWM_Cmd_29 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_29 > 100.0 THEN
        Zone_HeaterPWM_Cmd_29 := 100.0;
    END_IF;
END_IF;

(* Zone 30: Extruder 05 Sub-Zone 6 [deg C] *)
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
        Zone_Integ_pct[30] := Zone_Integ_pct[30] + (0.025 * Zone_Err_C[30] * dt_s);
    END_IF;
    IF Zone_Integ_pct[30] < 0.0 THEN
        Zone_Integ_pct[30] := 0.0;
    ELSIF Zone_Integ_pct[30] > 65.0 THEN
        Zone_Integ_pct[30] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_30 := (2.20 * (Zone_Err_C[30] + SS_u[5])) + Zone_Integ_pct[30] + (3.80 * Zone_DerivFilt_Cps[30]);
    IF Zone_HeaterPWM_Cmd_30 < 0.0 THEN
        Zone_HeaterPWM_Cmd_30 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_30 > 100.0 THEN
        Zone_HeaterPWM_Cmd_30 := 100.0;
    END_IF;
END_IF;

(* Zone 31: Extruder 06 Sub-Zone 1 [deg C] *)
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
        Zone_Integ_pct[31] := Zone_Integ_pct[31] + (0.035 * Zone_Err_C[31] * dt_s);
    END_IF;
    IF Zone_Integ_pct[31] < 0.0 THEN
        Zone_Integ_pct[31] := 0.0;
    ELSIF Zone_Integ_pct[31] > 65.0 THEN
        Zone_Integ_pct[31] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_31 := (2.80 * Zone_Err_C[31]) + Zone_Integ_pct[31] + (4.50 * Zone_DerivFilt_Cps[31]);
    IF Zone_HeaterPWM_Cmd_31 < 0.0 THEN
        Zone_HeaterPWM_Cmd_31 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_31 > 100.0 THEN
        Zone_HeaterPWM_Cmd_31 := 100.0;
    END_IF;
END_IF;

(* Zone 32: Extruder 06 Sub-Zone 2 [deg C] *)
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
        Zone_Integ_pct[32] := Zone_Integ_pct[32] + (0.035 * Zone_Err_C[32] * dt_s);
    END_IF;
    IF Zone_Integ_pct[32] < 0.0 THEN
        Zone_Integ_pct[32] := 0.0;
    ELSIF Zone_Integ_pct[32] > 65.0 THEN
        Zone_Integ_pct[32] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_32 := (2.80 * Zone_Err_C[32]) + Zone_Integ_pct[32] + (4.50 * Zone_DerivFilt_Cps[32]);
    IF Zone_HeaterPWM_Cmd_32 < 0.0 THEN
        Zone_HeaterPWM_Cmd_32 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_32 > 100.0 THEN
        Zone_HeaterPWM_Cmd_32 := 100.0;
    END_IF;
END_IF;

(* Zone 33: Extruder 06 Sub-Zone 3 [deg C] *)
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
        Zone_Integ_pct[33] := Zone_Integ_pct[33] + (0.035 * Zone_Err_C[33] * dt_s);
    END_IF;
    IF Zone_Integ_pct[33] < 0.0 THEN
        Zone_Integ_pct[33] := 0.0;
    ELSIF Zone_Integ_pct[33] > 65.0 THEN
        Zone_Integ_pct[33] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_33 := (2.80 * Zone_Err_C[33]) + Zone_Integ_pct[33] + (4.50 * Zone_DerivFilt_Cps[33]);
    IF Zone_HeaterPWM_Cmd_33 < 0.0 THEN
        Zone_HeaterPWM_Cmd_33 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_33 > 100.0 THEN
        Zone_HeaterPWM_Cmd_33 := 100.0;
    END_IF;
END_IF;

(* Zone 34: Extruder 06 Sub-Zone 4 [deg C] *)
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
        Zone_Integ_pct[34] := Zone_Integ_pct[34] + (0.035 * Zone_Err_C[34] * dt_s);
    END_IF;
    IF Zone_Integ_pct[34] < 0.0 THEN
        Zone_Integ_pct[34] := 0.0;
    ELSIF Zone_Integ_pct[34] > 65.0 THEN
        Zone_Integ_pct[34] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_34 := (2.80 * Zone_Err_C[34]) + Zone_Integ_pct[34] + (4.50 * Zone_DerivFilt_Cps[34]);
    IF Zone_HeaterPWM_Cmd_34 < 0.0 THEN
        Zone_HeaterPWM_Cmd_34 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_34 > 100.0 THEN
        Zone_HeaterPWM_Cmd_34 := 100.0;
    END_IF;
END_IF;

(* Zone 35: Extruder 06 Sub-Zone 5 [deg C] *)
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
        Zone_Integ_pct[35] := Zone_Integ_pct[35] + (0.035 * Zone_Err_C[35] * dt_s);
    END_IF;
    IF Zone_Integ_pct[35] < 0.0 THEN
        Zone_Integ_pct[35] := 0.0;
    ELSIF Zone_Integ_pct[35] > 65.0 THEN
        Zone_Integ_pct[35] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_35 := (2.80 * Zone_Err_C[35]) + Zone_Integ_pct[35] + (4.50 * Zone_DerivFilt_Cps[35]);
    IF Zone_HeaterPWM_Cmd_35 < 0.0 THEN
        Zone_HeaterPWM_Cmd_35 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_35 > 100.0 THEN
        Zone_HeaterPWM_Cmd_35 := 100.0;
    END_IF;
END_IF;

(* Zone 36: Extruder 06 Sub-Zone 6 [deg C] *)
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
        Zone_Integ_pct[36] := Zone_Integ_pct[36] + (0.035 * Zone_Err_C[36] * dt_s);
    END_IF;
    IF Zone_Integ_pct[36] < 0.0 THEN
        Zone_Integ_pct[36] := 0.0;
    ELSIF Zone_Integ_pct[36] > 65.0 THEN
        Zone_Integ_pct[36] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_36 := (2.80 * (Zone_Err_C[36] + SS_u[5])) + Zone_Integ_pct[36] + (4.50 * Zone_DerivFilt_Cps[36]);
    IF Zone_HeaterPWM_Cmd_36 < 0.0 THEN
        Zone_HeaterPWM_Cmd_36 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_36 > 100.0 THEN
        Zone_HeaterPWM_Cmd_36 := 100.0;
    END_IF;
END_IF;

(* Zone 37: Extruder 07 Sub-Zone 1 [deg C] *)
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
        Zone_Integ_pct[37] := Zone_Integ_pct[37] + (0.035 * Zone_Err_C[37] * dt_s);
    END_IF;
    IF Zone_Integ_pct[37] < 0.0 THEN
        Zone_Integ_pct[37] := 0.0;
    ELSIF Zone_Integ_pct[37] > 65.0 THEN
        Zone_Integ_pct[37] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_37 := (2.80 * Zone_Err_C[37]) + Zone_Integ_pct[37] + (4.50 * Zone_DerivFilt_Cps[37]);
    IF Zone_HeaterPWM_Cmd_37 < 0.0 THEN
        Zone_HeaterPWM_Cmd_37 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_37 > 100.0 THEN
        Zone_HeaterPWM_Cmd_37 := 100.0;
    END_IF;
END_IF;

(* Zone 38: Extruder 07 Sub-Zone 2 [deg C] *)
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
        Zone_Integ_pct[38] := Zone_Integ_pct[38] + (0.035 * Zone_Err_C[38] * dt_s);
    END_IF;
    IF Zone_Integ_pct[38] < 0.0 THEN
        Zone_Integ_pct[38] := 0.0;
    ELSIF Zone_Integ_pct[38] > 65.0 THEN
        Zone_Integ_pct[38] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_38 := (2.80 * Zone_Err_C[38]) + Zone_Integ_pct[38] + (4.50 * Zone_DerivFilt_Cps[38]);
    IF Zone_HeaterPWM_Cmd_38 < 0.0 THEN
        Zone_HeaterPWM_Cmd_38 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_38 > 100.0 THEN
        Zone_HeaterPWM_Cmd_38 := 100.0;
    END_IF;
END_IF;

(* Zone 39: Extruder 07 Sub-Zone 3 [deg C] *)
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
        Zone_Integ_pct[39] := Zone_Integ_pct[39] + (0.035 * Zone_Err_C[39] * dt_s);
    END_IF;
    IF Zone_Integ_pct[39] < 0.0 THEN
        Zone_Integ_pct[39] := 0.0;
    ELSIF Zone_Integ_pct[39] > 65.0 THEN
        Zone_Integ_pct[39] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_39 := (2.80 * Zone_Err_C[39]) + Zone_Integ_pct[39] + (4.50 * Zone_DerivFilt_Cps[39]);
    IF Zone_HeaterPWM_Cmd_39 < 0.0 THEN
        Zone_HeaterPWM_Cmd_39 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_39 > 100.0 THEN
        Zone_HeaterPWM_Cmd_39 := 100.0;
    END_IF;
END_IF;

(* Zone 40: Extruder 07 Sub-Zone 4 [deg C] *)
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
        Zone_Integ_pct[40] := Zone_Integ_pct[40] + (0.035 * Zone_Err_C[40] * dt_s);
    END_IF;
    IF Zone_Integ_pct[40] < 0.0 THEN
        Zone_Integ_pct[40] := 0.0;
    ELSIF Zone_Integ_pct[40] > 65.0 THEN
        Zone_Integ_pct[40] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_40 := (2.80 * Zone_Err_C[40]) + Zone_Integ_pct[40] + (4.50 * Zone_DerivFilt_Cps[40]);
    IF Zone_HeaterPWM_Cmd_40 < 0.0 THEN
        Zone_HeaterPWM_Cmd_40 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_40 > 100.0 THEN
        Zone_HeaterPWM_Cmd_40 := 100.0;
    END_IF;
END_IF;

(* Zone 41: Extruder 07 Sub-Zone 5 [deg C] *)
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
        Zone_Integ_pct[41] := Zone_Integ_pct[41] + (0.035 * Zone_Err_C[41] * dt_s);
    END_IF;
    IF Zone_Integ_pct[41] < 0.0 THEN
        Zone_Integ_pct[41] := 0.0;
    ELSIF Zone_Integ_pct[41] > 65.0 THEN
        Zone_Integ_pct[41] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_41 := (2.80 * Zone_Err_C[41]) + Zone_Integ_pct[41] + (4.50 * Zone_DerivFilt_Cps[41]);
    IF Zone_HeaterPWM_Cmd_41 < 0.0 THEN
        Zone_HeaterPWM_Cmd_41 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_41 > 100.0 THEN
        Zone_HeaterPWM_Cmd_41 := 100.0;
    END_IF;
END_IF;

(* Zone 42: Extruder 07 Sub-Zone 6 [deg C] *)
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
        Zone_Integ_pct[42] := Zone_Integ_pct[42] + (0.035 * Zone_Err_C[42] * dt_s);
    END_IF;
    IF Zone_Integ_pct[42] < 0.0 THEN
        Zone_Integ_pct[42] := 0.0;
    ELSIF Zone_Integ_pct[42] > 65.0 THEN
        Zone_Integ_pct[42] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_42 := (2.80 * (Zone_Err_C[42] + SS_u[5])) + Zone_Integ_pct[42] + (4.50 * Zone_DerivFilt_Cps[42]);
    IF Zone_HeaterPWM_Cmd_42 < 0.0 THEN
        Zone_HeaterPWM_Cmd_42 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_42 > 100.0 THEN
        Zone_HeaterPWM_Cmd_42 := 100.0;
    END_IF;
END_IF;

(* Zone 43: Extruder 08 Sub-Zone 1 [deg C] *)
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
    Zone_HeaterPWM_Cmd_43 := (2.20 * Zone_Err_C[43]) + Zone_Integ_pct[43] + (3.80 * Zone_DerivFilt_Cps[43]);
    IF Zone_HeaterPWM_Cmd_43 < 0.0 THEN
        Zone_HeaterPWM_Cmd_43 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_43 > 100.0 THEN
        Zone_HeaterPWM_Cmd_43 := 100.0;
    END_IF;
END_IF;

(* Zone 44: Extruder 08 Sub-Zone 2 [deg C] *)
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
    Zone_HeaterPWM_Cmd_44 := (2.20 * Zone_Err_C[44]) + Zone_Integ_pct[44] + (3.80 * Zone_DerivFilt_Cps[44]);
    IF Zone_HeaterPWM_Cmd_44 < 0.0 THEN
        Zone_HeaterPWM_Cmd_44 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_44 > 100.0 THEN
        Zone_HeaterPWM_Cmd_44 := 100.0;
    END_IF;
END_IF;

(* Zone 45: Extruder 08 Sub-Zone 3 [deg C] *)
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
    Zone_HeaterPWM_Cmd_45 := (2.20 * Zone_Err_C[45]) + Zone_Integ_pct[45] + (3.80 * Zone_DerivFilt_Cps[45]);
    IF Zone_HeaterPWM_Cmd_45 < 0.0 THEN
        Zone_HeaterPWM_Cmd_45 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_45 > 100.0 THEN
        Zone_HeaterPWM_Cmd_45 := 100.0;
    END_IF;
END_IF;

(* Zone 46: Extruder 08 Sub-Zone 4 [deg C] *)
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
    Zone_HeaterPWM_Cmd_46 := (2.20 * Zone_Err_C[46]) + Zone_Integ_pct[46] + (3.80 * Zone_DerivFilt_Cps[46]);
    IF Zone_HeaterPWM_Cmd_46 < 0.0 THEN
        Zone_HeaterPWM_Cmd_46 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_46 > 100.0 THEN
        Zone_HeaterPWM_Cmd_46 := 100.0;
    END_IF;
END_IF;

(* Zone 47: Extruder 08 Sub-Zone 5 [deg C] *)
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
    Zone_HeaterPWM_Cmd_47 := (2.20 * Zone_Err_C[47]) + Zone_Integ_pct[47] + (3.80 * Zone_DerivFilt_Cps[47]);
    IF Zone_HeaterPWM_Cmd_47 < 0.0 THEN
        Zone_HeaterPWM_Cmd_47 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_47 > 100.0 THEN
        Zone_HeaterPWM_Cmd_47 := 100.0;
    END_IF;
END_IF;

(* Zone 48: Extruder 08 Sub-Zone 6 [deg C] *)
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
    Zone_HeaterPWM_Cmd_48 := (2.20 * (Zone_Err_C[48] + SS_u[5])) + Zone_Integ_pct[48] + (3.80 * Zone_DerivFilt_Cps[48]);
    IF Zone_HeaterPWM_Cmd_48 < 0.0 THEN
        Zone_HeaterPWM_Cmd_48 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_48 > 100.0 THEN
        Zone_HeaterPWM_Cmd_48 := 100.0;
    END_IF;
END_IF;

(* Zone 49: Extruder 09 Sub-Zone 1 [deg C] *)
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
    Zone_HeaterPWM_Cmd_49 := (2.50 * Zone_Err_C[49]) + Zone_Integ_pct[49] + (3.80 * Zone_DerivFilt_Cps[49]);
    IF Zone_HeaterPWM_Cmd_49 < 0.0 THEN
        Zone_HeaterPWM_Cmd_49 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_49 > 100.0 THEN
        Zone_HeaterPWM_Cmd_49 := 100.0;
    END_IF;
END_IF;

(* Zone 50: Extruder 09 Sub-Zone 2 [deg C] *)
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
    Zone_HeaterPWM_Cmd_50 := (2.50 * Zone_Err_C[50]) + Zone_Integ_pct[50] + (3.80 * Zone_DerivFilt_Cps[50]);
    IF Zone_HeaterPWM_Cmd_50 < 0.0 THEN
        Zone_HeaterPWM_Cmd_50 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_50 > 100.0 THEN
        Zone_HeaterPWM_Cmd_50 := 100.0;
    END_IF;
END_IF;

(* Zone 51: Extruder 09 Sub-Zone 3 [deg C] *)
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
    Zone_HeaterPWM_Cmd_51 := (2.50 * Zone_Err_C[51]) + Zone_Integ_pct[51] + (3.80 * Zone_DerivFilt_Cps[51]);
    IF Zone_HeaterPWM_Cmd_51 < 0.0 THEN
        Zone_HeaterPWM_Cmd_51 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_51 > 100.0 THEN
        Zone_HeaterPWM_Cmd_51 := 100.0;
    END_IF;
END_IF;

(* Zone 52: Extruder 09 Sub-Zone 4 [deg C] *)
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
    Zone_HeaterPWM_Cmd_52 := (2.50 * Zone_Err_C[52]) + Zone_Integ_pct[52] + (3.80 * Zone_DerivFilt_Cps[52]);
    IF Zone_HeaterPWM_Cmd_52 < 0.0 THEN
        Zone_HeaterPWM_Cmd_52 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_52 > 100.0 THEN
        Zone_HeaterPWM_Cmd_52 := 100.0;
    END_IF;
END_IF;

(* Zone 53: Extruder 09 Sub-Zone 5 [deg C] *)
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
    Zone_HeaterPWM_Cmd_53 := (2.50 * Zone_Err_C[53]) + Zone_Integ_pct[53] + (3.80 * Zone_DerivFilt_Cps[53]);
    IF Zone_HeaterPWM_Cmd_53 < 0.0 THEN
        Zone_HeaterPWM_Cmd_53 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_53 > 100.0 THEN
        Zone_HeaterPWM_Cmd_53 := 100.0;
    END_IF;
END_IF;

(* Zone 54: Extruder 09 Sub-Zone 6 [deg C] *)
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
    Zone_HeaterPWM_Cmd_54 := (2.50 * (Zone_Err_C[54] + SS_u[5])) + Zone_Integ_pct[54] + (3.80 * Zone_DerivFilt_Cps[54]);
    IF Zone_HeaterPWM_Cmd_54 < 0.0 THEN
        Zone_HeaterPWM_Cmd_54 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_54 > 100.0 THEN
        Zone_HeaterPWM_Cmd_54 := 100.0;
    END_IF;
END_IF;

(* Zone 55: Extruder 10 Sub-Zone 1 [deg C] *)
Zone_Err_C[55] := Zone_Temp_SP_55 - Zone_Temp_FB_55;
IF (Zone_Temp_FB_55 >= (Zone_Temp_SP_55 - 2.5)) AND (Zone_Temp_FB_55 <= (Zone_Temp_SP_55 + 2.5)) THEN
    Zone_InBand[55] := TRUE;
ELSE
    Zone_InBand[55] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[55] := (0.80 * Zone_DerivFilt_Cps[55]) + (0.20 * ((Zone_Err_C[55] - Zone_ErrPrev_C[55]) / dt_s));
Zone_ErrPrev_C[55] := Zone_Err_C[55];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_55 := 0.0;
    Zone_Integ_pct[55] := 0.0;
ELSE
    IF ABS(Zone_Err_C[55]) < 25.0 THEN
        Zone_Integ_pct[55] := Zone_Integ_pct[55] + (0.025 * Zone_Err_C[55] * dt_s);
    END_IF;
    IF Zone_Integ_pct[55] < 0.0 THEN
        Zone_Integ_pct[55] := 0.0;
    ELSIF Zone_Integ_pct[55] > 65.0 THEN
        Zone_Integ_pct[55] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_55 := (2.20 * Zone_Err_C[55]) + Zone_Integ_pct[55] + (3.80 * Zone_DerivFilt_Cps[55]);
    IF Zone_HeaterPWM_Cmd_55 < 0.0 THEN
        Zone_HeaterPWM_Cmd_55 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_55 > 100.0 THEN
        Zone_HeaterPWM_Cmd_55 := 100.0;
    END_IF;
END_IF;

(* Zone 56: Extruder 10 Sub-Zone 2 [deg C] *)
Zone_Err_C[56] := Zone_Temp_SP_56 - Zone_Temp_FB_56;
IF (Zone_Temp_FB_56 >= (Zone_Temp_SP_56 - 2.5)) AND (Zone_Temp_FB_56 <= (Zone_Temp_SP_56 + 2.5)) THEN
    Zone_InBand[56] := TRUE;
ELSE
    Zone_InBand[56] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[56] := (0.80 * Zone_DerivFilt_Cps[56]) + (0.20 * ((Zone_Err_C[56] - Zone_ErrPrev_C[56]) / dt_s));
Zone_ErrPrev_C[56] := Zone_Err_C[56];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_56 := 0.0;
    Zone_Integ_pct[56] := 0.0;
ELSE
    IF ABS(Zone_Err_C[56]) < 25.0 THEN
        Zone_Integ_pct[56] := Zone_Integ_pct[56] + (0.025 * Zone_Err_C[56] * dt_s);
    END_IF;
    IF Zone_Integ_pct[56] < 0.0 THEN
        Zone_Integ_pct[56] := 0.0;
    ELSIF Zone_Integ_pct[56] > 65.0 THEN
        Zone_Integ_pct[56] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_56 := (2.20 * Zone_Err_C[56]) + Zone_Integ_pct[56] + (3.80 * Zone_DerivFilt_Cps[56]);
    IF Zone_HeaterPWM_Cmd_56 < 0.0 THEN
        Zone_HeaterPWM_Cmd_56 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_56 > 100.0 THEN
        Zone_HeaterPWM_Cmd_56 := 100.0;
    END_IF;
END_IF;

(* Zone 57: Extruder 10 Sub-Zone 3 [deg C] *)
Zone_Err_C[57] := Zone_Temp_SP_57 - Zone_Temp_FB_57;
IF (Zone_Temp_FB_57 >= (Zone_Temp_SP_57 - 2.5)) AND (Zone_Temp_FB_57 <= (Zone_Temp_SP_57 + 2.5)) THEN
    Zone_InBand[57] := TRUE;
ELSE
    Zone_InBand[57] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[57] := (0.80 * Zone_DerivFilt_Cps[57]) + (0.20 * ((Zone_Err_C[57] - Zone_ErrPrev_C[57]) / dt_s));
Zone_ErrPrev_C[57] := Zone_Err_C[57];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_57 := 0.0;
    Zone_Integ_pct[57] := 0.0;
ELSE
    IF ABS(Zone_Err_C[57]) < 25.0 THEN
        Zone_Integ_pct[57] := Zone_Integ_pct[57] + (0.025 * Zone_Err_C[57] * dt_s);
    END_IF;
    IF Zone_Integ_pct[57] < 0.0 THEN
        Zone_Integ_pct[57] := 0.0;
    ELSIF Zone_Integ_pct[57] > 65.0 THEN
        Zone_Integ_pct[57] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_57 := (2.20 * Zone_Err_C[57]) + Zone_Integ_pct[57] + (3.80 * Zone_DerivFilt_Cps[57]);
    IF Zone_HeaterPWM_Cmd_57 < 0.0 THEN
        Zone_HeaterPWM_Cmd_57 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_57 > 100.0 THEN
        Zone_HeaterPWM_Cmd_57 := 100.0;
    END_IF;
END_IF;

(* Zone 58: Extruder 10 Sub-Zone 4 [deg C] *)
Zone_Err_C[58] := Zone_Temp_SP_58 - Zone_Temp_FB_58;
IF (Zone_Temp_FB_58 >= (Zone_Temp_SP_58 - 2.5)) AND (Zone_Temp_FB_58 <= (Zone_Temp_SP_58 + 2.5)) THEN
    Zone_InBand[58] := TRUE;
ELSE
    Zone_InBand[58] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[58] := (0.80 * Zone_DerivFilt_Cps[58]) + (0.20 * ((Zone_Err_C[58] - Zone_ErrPrev_C[58]) / dt_s));
Zone_ErrPrev_C[58] := Zone_Err_C[58];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_58 := 0.0;
    Zone_Integ_pct[58] := 0.0;
ELSE
    IF ABS(Zone_Err_C[58]) < 25.0 THEN
        Zone_Integ_pct[58] := Zone_Integ_pct[58] + (0.025 * Zone_Err_C[58] * dt_s);
    END_IF;
    IF Zone_Integ_pct[58] < 0.0 THEN
        Zone_Integ_pct[58] := 0.0;
    ELSIF Zone_Integ_pct[58] > 65.0 THEN
        Zone_Integ_pct[58] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_58 := (2.20 * Zone_Err_C[58]) + Zone_Integ_pct[58] + (3.80 * Zone_DerivFilt_Cps[58]);
    IF Zone_HeaterPWM_Cmd_58 < 0.0 THEN
        Zone_HeaterPWM_Cmd_58 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_58 > 100.0 THEN
        Zone_HeaterPWM_Cmd_58 := 100.0;
    END_IF;
END_IF;

(* Zone 59: Extruder 10 Sub-Zone 5 [deg C] *)
Zone_Err_C[59] := Zone_Temp_SP_59 - Zone_Temp_FB_59;
IF (Zone_Temp_FB_59 >= (Zone_Temp_SP_59 - 2.5)) AND (Zone_Temp_FB_59 <= (Zone_Temp_SP_59 + 2.5)) THEN
    Zone_InBand[59] := TRUE;
ELSE
    Zone_InBand[59] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[59] := (0.80 * Zone_DerivFilt_Cps[59]) + (0.20 * ((Zone_Err_C[59] - Zone_ErrPrev_C[59]) / dt_s));
Zone_ErrPrev_C[59] := Zone_Err_C[59];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_59 := 0.0;
    Zone_Integ_pct[59] := 0.0;
ELSE
    IF ABS(Zone_Err_C[59]) < 25.0 THEN
        Zone_Integ_pct[59] := Zone_Integ_pct[59] + (0.025 * Zone_Err_C[59] * dt_s);
    END_IF;
    IF Zone_Integ_pct[59] < 0.0 THEN
        Zone_Integ_pct[59] := 0.0;
    ELSIF Zone_Integ_pct[59] > 65.0 THEN
        Zone_Integ_pct[59] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_59 := (2.20 * Zone_Err_C[59]) + Zone_Integ_pct[59] + (3.80 * Zone_DerivFilt_Cps[59]);
    IF Zone_HeaterPWM_Cmd_59 < 0.0 THEN
        Zone_HeaterPWM_Cmd_59 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_59 > 100.0 THEN
        Zone_HeaterPWM_Cmd_59 := 100.0;
    END_IF;
END_IF;

(* Zone 60: Extruder 10 Sub-Zone 6 [deg C] *)
Zone_Err_C[60] := Zone_Temp_SP_60 - Zone_Temp_FB_60;
IF (Zone_Temp_FB_60 >= (Zone_Temp_SP_60 - 2.5)) AND (Zone_Temp_FB_60 <= (Zone_Temp_SP_60 + 2.5)) THEN
    Zone_InBand[60] := TRUE;
ELSE
    Zone_InBand[60] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[60] := (0.80 * Zone_DerivFilt_Cps[60]) + (0.20 * ((Zone_Err_C[60] - Zone_ErrPrev_C[60]) / dt_s));
Zone_ErrPrev_C[60] := Zone_Err_C[60];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_60 := 0.0;
    Zone_Integ_pct[60] := 0.0;
ELSE
    IF ABS(Zone_Err_C[60]) < 25.0 THEN
        Zone_Integ_pct[60] := Zone_Integ_pct[60] + (0.025 * Zone_Err_C[60] * dt_s);
    END_IF;
    IF Zone_Integ_pct[60] < 0.0 THEN
        Zone_Integ_pct[60] := 0.0;
    ELSIF Zone_Integ_pct[60] > 65.0 THEN
        Zone_Integ_pct[60] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_60 := (2.20 * (Zone_Err_C[60] + SS_u[5])) + Zone_Integ_pct[60] + (3.80 * Zone_DerivFilt_Cps[60]);
    IF Zone_HeaterPWM_Cmd_60 < 0.0 THEN
        Zone_HeaterPWM_Cmd_60 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_60 > 100.0 THEN
        Zone_HeaterPWM_Cmd_60 := 100.0;
    END_IF;
END_IF;

(* Zone 61: Extruder 11 Sub-Zone 1 [deg C] *)
Zone_Err_C[61] := Zone_Temp_SP_61 - Zone_Temp_FB_61;
IF (Zone_Temp_FB_61 >= (Zone_Temp_SP_61 - 2.5)) AND (Zone_Temp_FB_61 <= (Zone_Temp_SP_61 + 2.5)) THEN
    Zone_InBand[61] := TRUE;
ELSE
    Zone_InBand[61] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[61] := (0.80 * Zone_DerivFilt_Cps[61]) + (0.20 * ((Zone_Err_C[61] - Zone_ErrPrev_C[61]) / dt_s));
Zone_ErrPrev_C[61] := Zone_Err_C[61];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_61 := 0.0;
    Zone_Integ_pct[61] := 0.0;
ELSE
    IF ABS(Zone_Err_C[61]) < 25.0 THEN
        Zone_Integ_pct[61] := Zone_Integ_pct[61] + (0.025 * Zone_Err_C[61] * dt_s);
    END_IF;
    IF Zone_Integ_pct[61] < 0.0 THEN
        Zone_Integ_pct[61] := 0.0;
    ELSIF Zone_Integ_pct[61] > 65.0 THEN
        Zone_Integ_pct[61] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_61 := (2.20 * Zone_Err_C[61]) + Zone_Integ_pct[61] + (3.80 * Zone_DerivFilt_Cps[61]);
    IF Zone_HeaterPWM_Cmd_61 < 0.0 THEN
        Zone_HeaterPWM_Cmd_61 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_61 > 100.0 THEN
        Zone_HeaterPWM_Cmd_61 := 100.0;
    END_IF;
END_IF;

(* Zone 62: Extruder 11 Sub-Zone 2 [deg C] *)
Zone_Err_C[62] := Zone_Temp_SP_62 - Zone_Temp_FB_62;
IF (Zone_Temp_FB_62 >= (Zone_Temp_SP_62 - 2.5)) AND (Zone_Temp_FB_62 <= (Zone_Temp_SP_62 + 2.5)) THEN
    Zone_InBand[62] := TRUE;
ELSE
    Zone_InBand[62] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[62] := (0.80 * Zone_DerivFilt_Cps[62]) + (0.20 * ((Zone_Err_C[62] - Zone_ErrPrev_C[62]) / dt_s));
Zone_ErrPrev_C[62] := Zone_Err_C[62];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_62 := 0.0;
    Zone_Integ_pct[62] := 0.0;
ELSE
    IF ABS(Zone_Err_C[62]) < 25.0 THEN
        Zone_Integ_pct[62] := Zone_Integ_pct[62] + (0.025 * Zone_Err_C[62] * dt_s);
    END_IF;
    IF Zone_Integ_pct[62] < 0.0 THEN
        Zone_Integ_pct[62] := 0.0;
    ELSIF Zone_Integ_pct[62] > 65.0 THEN
        Zone_Integ_pct[62] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_62 := (2.20 * Zone_Err_C[62]) + Zone_Integ_pct[62] + (3.80 * Zone_DerivFilt_Cps[62]);
    IF Zone_HeaterPWM_Cmd_62 < 0.0 THEN
        Zone_HeaterPWM_Cmd_62 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_62 > 100.0 THEN
        Zone_HeaterPWM_Cmd_62 := 100.0;
    END_IF;
END_IF;

(* Zone 63: Extruder 11 Sub-Zone 3 [deg C] *)
Zone_Err_C[63] := Zone_Temp_SP_63 - Zone_Temp_FB_63;
IF (Zone_Temp_FB_63 >= (Zone_Temp_SP_63 - 2.5)) AND (Zone_Temp_FB_63 <= (Zone_Temp_SP_63 + 2.5)) THEN
    Zone_InBand[63] := TRUE;
ELSE
    Zone_InBand[63] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[63] := (0.80 * Zone_DerivFilt_Cps[63]) + (0.20 * ((Zone_Err_C[63] - Zone_ErrPrev_C[63]) / dt_s));
Zone_ErrPrev_C[63] := Zone_Err_C[63];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_63 := 0.0;
    Zone_Integ_pct[63] := 0.0;
ELSE
    IF ABS(Zone_Err_C[63]) < 25.0 THEN
        Zone_Integ_pct[63] := Zone_Integ_pct[63] + (0.025 * Zone_Err_C[63] * dt_s);
    END_IF;
    IF Zone_Integ_pct[63] < 0.0 THEN
        Zone_Integ_pct[63] := 0.0;
    ELSIF Zone_Integ_pct[63] > 65.0 THEN
        Zone_Integ_pct[63] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_63 := (2.20 * Zone_Err_C[63]) + Zone_Integ_pct[63] + (3.80 * Zone_DerivFilt_Cps[63]);
    IF Zone_HeaterPWM_Cmd_63 < 0.0 THEN
        Zone_HeaterPWM_Cmd_63 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_63 > 100.0 THEN
        Zone_HeaterPWM_Cmd_63 := 100.0;
    END_IF;
END_IF;

(* Zone 64: Extruder 11 Sub-Zone 4 [deg C] *)
Zone_Err_C[64] := Zone_Temp_SP_64 - Zone_Temp_FB_64;
IF (Zone_Temp_FB_64 >= (Zone_Temp_SP_64 - 2.5)) AND (Zone_Temp_FB_64 <= (Zone_Temp_SP_64 + 2.5)) THEN
    Zone_InBand[64] := TRUE;
ELSE
    Zone_InBand[64] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[64] := (0.80 * Zone_DerivFilt_Cps[64]) + (0.20 * ((Zone_Err_C[64] - Zone_ErrPrev_C[64]) / dt_s));
Zone_ErrPrev_C[64] := Zone_Err_C[64];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_64 := 0.0;
    Zone_Integ_pct[64] := 0.0;
ELSE
    IF ABS(Zone_Err_C[64]) < 25.0 THEN
        Zone_Integ_pct[64] := Zone_Integ_pct[64] + (0.025 * Zone_Err_C[64] * dt_s);
    END_IF;
    IF Zone_Integ_pct[64] < 0.0 THEN
        Zone_Integ_pct[64] := 0.0;
    ELSIF Zone_Integ_pct[64] > 65.0 THEN
        Zone_Integ_pct[64] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_64 := (2.20 * Zone_Err_C[64]) + Zone_Integ_pct[64] + (3.80 * Zone_DerivFilt_Cps[64]);
    IF Zone_HeaterPWM_Cmd_64 < 0.0 THEN
        Zone_HeaterPWM_Cmd_64 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_64 > 100.0 THEN
        Zone_HeaterPWM_Cmd_64 := 100.0;
    END_IF;
END_IF;

(* Zone 65: Extruder 11 Sub-Zone 5 [deg C] *)
Zone_Err_C[65] := Zone_Temp_SP_65 - Zone_Temp_FB_65;
IF (Zone_Temp_FB_65 >= (Zone_Temp_SP_65 - 2.5)) AND (Zone_Temp_FB_65 <= (Zone_Temp_SP_65 + 2.5)) THEN
    Zone_InBand[65] := TRUE;
ELSE
    Zone_InBand[65] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[65] := (0.80 * Zone_DerivFilt_Cps[65]) + (0.20 * ((Zone_Err_C[65] - Zone_ErrPrev_C[65]) / dt_s));
Zone_ErrPrev_C[65] := Zone_Err_C[65];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_65 := 0.0;
    Zone_Integ_pct[65] := 0.0;
ELSE
    IF ABS(Zone_Err_C[65]) < 25.0 THEN
        Zone_Integ_pct[65] := Zone_Integ_pct[65] + (0.025 * Zone_Err_C[65] * dt_s);
    END_IF;
    IF Zone_Integ_pct[65] < 0.0 THEN
        Zone_Integ_pct[65] := 0.0;
    ELSIF Zone_Integ_pct[65] > 65.0 THEN
        Zone_Integ_pct[65] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_65 := (2.20 * Zone_Err_C[65]) + Zone_Integ_pct[65] + (3.80 * Zone_DerivFilt_Cps[65]);
    IF Zone_HeaterPWM_Cmd_65 < 0.0 THEN
        Zone_HeaterPWM_Cmd_65 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_65 > 100.0 THEN
        Zone_HeaterPWM_Cmd_65 := 100.0;
    END_IF;
END_IF;

(* Zone 66: Extruder 11 Sub-Zone 6 [deg C] *)
Zone_Err_C[66] := Zone_Temp_SP_66 - Zone_Temp_FB_66;
IF (Zone_Temp_FB_66 >= (Zone_Temp_SP_66 - 2.5)) AND (Zone_Temp_FB_66 <= (Zone_Temp_SP_66 + 2.5)) THEN
    Zone_InBand[66] := TRUE;
ELSE
    Zone_InBand[66] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[66] := (0.80 * Zone_DerivFilt_Cps[66]) + (0.20 * ((Zone_Err_C[66] - Zone_ErrPrev_C[66]) / dt_s));
Zone_ErrPrev_C[66] := Zone_Err_C[66];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_66 := 0.0;
    Zone_Integ_pct[66] := 0.0;
ELSE
    IF ABS(Zone_Err_C[66]) < 25.0 THEN
        Zone_Integ_pct[66] := Zone_Integ_pct[66] + (0.025 * Zone_Err_C[66] * dt_s);
    END_IF;
    IF Zone_Integ_pct[66] < 0.0 THEN
        Zone_Integ_pct[66] := 0.0;
    ELSIF Zone_Integ_pct[66] > 65.0 THEN
        Zone_Integ_pct[66] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_66 := (2.20 * (Zone_Err_C[66] + SS_u[5])) + Zone_Integ_pct[66] + (3.80 * Zone_DerivFilt_Cps[66]);
    IF Zone_HeaterPWM_Cmd_66 < 0.0 THEN
        Zone_HeaterPWM_Cmd_66 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_66 > 100.0 THEN
        Zone_HeaterPWM_Cmd_66 := 100.0;
    END_IF;
END_IF;

(* Zone 67: Extruder 12 Sub-Zone 1 [deg C] *)
Zone_Err_C[67] := Zone_Temp_SP_67 - Zone_Temp_FB_67;
IF (Zone_Temp_FB_67 >= (Zone_Temp_SP_67 - 2.5)) AND (Zone_Temp_FB_67 <= (Zone_Temp_SP_67 + 2.5)) THEN
    Zone_InBand[67] := TRUE;
ELSE
    Zone_InBand[67] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[67] := (0.80 * Zone_DerivFilt_Cps[67]) + (0.20 * ((Zone_Err_C[67] - Zone_ErrPrev_C[67]) / dt_s));
Zone_ErrPrev_C[67] := Zone_Err_C[67];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_67 := 0.0;
    Zone_Integ_pct[67] := 0.0;
ELSE
    IF ABS(Zone_Err_C[67]) < 25.0 THEN
        Zone_Integ_pct[67] := Zone_Integ_pct[67] + (0.025 * Zone_Err_C[67] * dt_s);
    END_IF;
    IF Zone_Integ_pct[67] < 0.0 THEN
        Zone_Integ_pct[67] := 0.0;
    ELSIF Zone_Integ_pct[67] > 65.0 THEN
        Zone_Integ_pct[67] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_67 := (2.20 * Zone_Err_C[67]) + Zone_Integ_pct[67] + (3.80 * Zone_DerivFilt_Cps[67]);
    IF Zone_HeaterPWM_Cmd_67 < 0.0 THEN
        Zone_HeaterPWM_Cmd_67 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_67 > 100.0 THEN
        Zone_HeaterPWM_Cmd_67 := 100.0;
    END_IF;
END_IF;

(* Zone 68: Extruder 12 Sub-Zone 2 [deg C] *)
Zone_Err_C[68] := Zone_Temp_SP_68 - Zone_Temp_FB_68;
IF (Zone_Temp_FB_68 >= (Zone_Temp_SP_68 - 2.5)) AND (Zone_Temp_FB_68 <= (Zone_Temp_SP_68 + 2.5)) THEN
    Zone_InBand[68] := TRUE;
ELSE
    Zone_InBand[68] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[68] := (0.80 * Zone_DerivFilt_Cps[68]) + (0.20 * ((Zone_Err_C[68] - Zone_ErrPrev_C[68]) / dt_s));
Zone_ErrPrev_C[68] := Zone_Err_C[68];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_68 := 0.0;
    Zone_Integ_pct[68] := 0.0;
ELSE
    IF ABS(Zone_Err_C[68]) < 25.0 THEN
        Zone_Integ_pct[68] := Zone_Integ_pct[68] + (0.025 * Zone_Err_C[68] * dt_s);
    END_IF;
    IF Zone_Integ_pct[68] < 0.0 THEN
        Zone_Integ_pct[68] := 0.0;
    ELSIF Zone_Integ_pct[68] > 65.0 THEN
        Zone_Integ_pct[68] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_68 := (2.20 * Zone_Err_C[68]) + Zone_Integ_pct[68] + (3.80 * Zone_DerivFilt_Cps[68]);
    IF Zone_HeaterPWM_Cmd_68 < 0.0 THEN
        Zone_HeaterPWM_Cmd_68 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_68 > 100.0 THEN
        Zone_HeaterPWM_Cmd_68 := 100.0;
    END_IF;
END_IF;

(* Zone 69: Extruder 12 Sub-Zone 3 [deg C] *)
Zone_Err_C[69] := Zone_Temp_SP_69 - Zone_Temp_FB_69;
IF (Zone_Temp_FB_69 >= (Zone_Temp_SP_69 - 2.5)) AND (Zone_Temp_FB_69 <= (Zone_Temp_SP_69 + 2.5)) THEN
    Zone_InBand[69] := TRUE;
ELSE
    Zone_InBand[69] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[69] := (0.80 * Zone_DerivFilt_Cps[69]) + (0.20 * ((Zone_Err_C[69] - Zone_ErrPrev_C[69]) / dt_s));
Zone_ErrPrev_C[69] := Zone_Err_C[69];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_69 := 0.0;
    Zone_Integ_pct[69] := 0.0;
ELSE
    IF ABS(Zone_Err_C[69]) < 25.0 THEN
        Zone_Integ_pct[69] := Zone_Integ_pct[69] + (0.025 * Zone_Err_C[69] * dt_s);
    END_IF;
    IF Zone_Integ_pct[69] < 0.0 THEN
        Zone_Integ_pct[69] := 0.0;
    ELSIF Zone_Integ_pct[69] > 65.0 THEN
        Zone_Integ_pct[69] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_69 := (2.20 * Zone_Err_C[69]) + Zone_Integ_pct[69] + (3.80 * Zone_DerivFilt_Cps[69]);
    IF Zone_HeaterPWM_Cmd_69 < 0.0 THEN
        Zone_HeaterPWM_Cmd_69 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_69 > 100.0 THEN
        Zone_HeaterPWM_Cmd_69 := 100.0;
    END_IF;
END_IF;

(* Zone 70: Extruder 12 Sub-Zone 4 [deg C] *)
Zone_Err_C[70] := Zone_Temp_SP_70 - Zone_Temp_FB_70;
IF (Zone_Temp_FB_70 >= (Zone_Temp_SP_70 - 2.5)) AND (Zone_Temp_FB_70 <= (Zone_Temp_SP_70 + 2.5)) THEN
    Zone_InBand[70] := TRUE;
ELSE
    Zone_InBand[70] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[70] := (0.80 * Zone_DerivFilt_Cps[70]) + (0.20 * ((Zone_Err_C[70] - Zone_ErrPrev_C[70]) / dt_s));
Zone_ErrPrev_C[70] := Zone_Err_C[70];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_70 := 0.0;
    Zone_Integ_pct[70] := 0.0;
ELSE
    IF ABS(Zone_Err_C[70]) < 25.0 THEN
        Zone_Integ_pct[70] := Zone_Integ_pct[70] + (0.025 * Zone_Err_C[70] * dt_s);
    END_IF;
    IF Zone_Integ_pct[70] < 0.0 THEN
        Zone_Integ_pct[70] := 0.0;
    ELSIF Zone_Integ_pct[70] > 65.0 THEN
        Zone_Integ_pct[70] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_70 := (2.20 * Zone_Err_C[70]) + Zone_Integ_pct[70] + (3.80 * Zone_DerivFilt_Cps[70]);
    IF Zone_HeaterPWM_Cmd_70 < 0.0 THEN
        Zone_HeaterPWM_Cmd_70 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_70 > 100.0 THEN
        Zone_HeaterPWM_Cmd_70 := 100.0;
    END_IF;
END_IF;

(* Zone 71: Extruder 12 Sub-Zone 5 [deg C] *)
Zone_Err_C[71] := Zone_Temp_SP_71 - Zone_Temp_FB_71;
IF (Zone_Temp_FB_71 >= (Zone_Temp_SP_71 - 2.5)) AND (Zone_Temp_FB_71 <= (Zone_Temp_SP_71 + 2.5)) THEN
    Zone_InBand[71] := TRUE;
ELSE
    Zone_InBand[71] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[71] := (0.80 * Zone_DerivFilt_Cps[71]) + (0.20 * ((Zone_Err_C[71] - Zone_ErrPrev_C[71]) / dt_s));
Zone_ErrPrev_C[71] := Zone_Err_C[71];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_71 := 0.0;
    Zone_Integ_pct[71] := 0.0;
ELSE
    IF ABS(Zone_Err_C[71]) < 25.0 THEN
        Zone_Integ_pct[71] := Zone_Integ_pct[71] + (0.025 * Zone_Err_C[71] * dt_s);
    END_IF;
    IF Zone_Integ_pct[71] < 0.0 THEN
        Zone_Integ_pct[71] := 0.0;
    ELSIF Zone_Integ_pct[71] > 65.0 THEN
        Zone_Integ_pct[71] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_71 := (2.20 * Zone_Err_C[71]) + Zone_Integ_pct[71] + (3.80 * Zone_DerivFilt_Cps[71]);
    IF Zone_HeaterPWM_Cmd_71 < 0.0 THEN
        Zone_HeaterPWM_Cmd_71 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_71 > 100.0 THEN
        Zone_HeaterPWM_Cmd_71 := 100.0;
    END_IF;
END_IF;

(* Zone 72: Extruder 12 Sub-Zone 6 [deg C] *)
Zone_Err_C[72] := Zone_Temp_SP_72 - Zone_Temp_FB_72;
IF (Zone_Temp_FB_72 >= (Zone_Temp_SP_72 - 2.5)) AND (Zone_Temp_FB_72 <= (Zone_Temp_SP_72 + 2.5)) THEN
    Zone_InBand[72] := TRUE;
ELSE
    Zone_InBand[72] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[72] := (0.80 * Zone_DerivFilt_Cps[72]) + (0.20 * ((Zone_Err_C[72] - Zone_ErrPrev_C[72]) / dt_s));
Zone_ErrPrev_C[72] := Zone_Err_C[72];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_72 := 0.0;
    Zone_Integ_pct[72] := 0.0;
ELSE
    IF ABS(Zone_Err_C[72]) < 25.0 THEN
        Zone_Integ_pct[72] := Zone_Integ_pct[72] + (0.025 * Zone_Err_C[72] * dt_s);
    END_IF;
    IF Zone_Integ_pct[72] < 0.0 THEN
        Zone_Integ_pct[72] := 0.0;
    ELSIF Zone_Integ_pct[72] > 65.0 THEN
        Zone_Integ_pct[72] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_72 := (2.20 * (Zone_Err_C[72] + SS_u[5])) + Zone_Integ_pct[72] + (3.80 * Zone_DerivFilt_Cps[72]);
    IF Zone_HeaterPWM_Cmd_72 < 0.0 THEN
        Zone_HeaterPWM_Cmd_72 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_72 > 100.0 THEN
        Zone_HeaterPWM_Cmd_72 := 100.0;
    END_IF;
END_IF;

(* Zone 73: Spiral Mandrel Co-Extrusion Die Lip Lower Outer Ring [deg C] *)
Zone_Err_C[73] := Zone_Temp_SP_73 - Zone_Temp_FB_73;
IF (Zone_Temp_FB_73 >= (Zone_Temp_SP_73 - 2.5)) AND (Zone_Temp_FB_73 <= (Zone_Temp_SP_73 + 2.5)) THEN
    Zone_InBand[73] := TRUE;
ELSE
    Zone_InBand[73] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[73] := (0.80 * Zone_DerivFilt_Cps[73]) + (0.20 * ((Zone_Err_C[73] - Zone_ErrPrev_C[73]) / dt_s));
Zone_ErrPrev_C[73] := Zone_Err_C[73];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_73 := 0.0;
    Zone_Integ_pct[73] := 0.0;
ELSE
    IF ABS(Zone_Err_C[73]) < 25.0 THEN
        Zone_Integ_pct[73] := Zone_Integ_pct[73] + (0.040 * Zone_Err_C[73] * dt_s);
    END_IF;
    IF Zone_Integ_pct[73] < 0.0 THEN
        Zone_Integ_pct[73] := 0.0;
    ELSIF Zone_Integ_pct[73] > 65.0 THEN
        Zone_Integ_pct[73] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_73 := (3.20 * (Zone_Err_C[73] + SS_u[5])) + Zone_Integ_pct[73] + (5.20 * Zone_DerivFilt_Cps[73]);
    IF Zone_HeaterPWM_Cmd_73 < 0.0 THEN
        Zone_HeaterPWM_Cmd_73 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_73 > 100.0 THEN
        Zone_HeaterPWM_Cmd_73 := 100.0;
    END_IF;
END_IF;

(* Zone 74: Spiral Mandrel Co-Extrusion Die Lip Upper Inner Ring [deg C] *)
Zone_Err_C[74] := Zone_Temp_SP_74 - Zone_Temp_FB_74;
IF (Zone_Temp_FB_74 >= (Zone_Temp_SP_74 - 2.5)) AND (Zone_Temp_FB_74 <= (Zone_Temp_SP_74 + 2.5)) THEN
    Zone_InBand[74] := TRUE;
ELSE
    Zone_InBand[74] := FALSE;
    AllZones_SoakReady := FALSE;
END_IF;
Zone_DerivFilt_Cps[74] := (0.80 * Zone_DerivFilt_Cps[74]) + (0.20 * ((Zone_Err_C[74] - Zone_ErrPrev_C[74]) / dt_s));
Zone_ErrPrev_C[74] := Zone_Err_C[74];
IF SIS_SafeStop_Active OR (PackML_State = 8) OR (PackML_State = 9) THEN
    Zone_HeaterPWM_Cmd_74 := 0.0;
    Zone_Integ_pct[74] := 0.0;
ELSE
    IF ABS(Zone_Err_C[74]) < 25.0 THEN
        Zone_Integ_pct[74] := Zone_Integ_pct[74] + (0.040 * Zone_Err_C[74] * dt_s);
    END_IF;
    IF Zone_Integ_pct[74] < 0.0 THEN
        Zone_Integ_pct[74] := 0.0;
    ELSIF Zone_Integ_pct[74] > 65.0 THEN
        Zone_Integ_pct[74] := 65.0;
    END_IF;
    Zone_HeaterPWM_Cmd_74 := (3.20 * (Zone_Err_C[74] + SS_u[5])) + Zone_Integ_pct[74] + (5.20 * Zone_DerivFilt_Cps[74]);
    IF Zone_HeaterPWM_Cmd_74 < 0.0 THEN
        Zone_HeaterPWM_Cmd_74 := 0.0;
    ELSIF Zone_HeaterPWM_Cmd_74 > 100.0 THEN
        Zone_HeaterPWM_Cmd_74 := 100.0;
    END_IF;
END_IF;

IF AllZones_SoakReady AND (NOT SIS_SafeStop_Active) THEN
    SoakTimer_s := MIN(600.0, SoakTimer_s + dt_s);
ELSE
    SoakTimer_s := MAX(0.0, SoakTimer_s - (2.0 * dt_s));
END_IF;

Line_ReadyForProduction := AllZones_SoakReady AND (SoakTimer_s >= 30.0) AND (NOT SIS_SafeStop_Active) AND
    (TMR_DiePress_Mode >= 1) AND (TMR_IBCPress_Mode >= 1) AND (TMR_LineSpeed_Mode >= 1) AND (TMR_BubbleDia_Mode >= 1) AND
    Ext_DriveReady_01 AND Ext_DriveReady_02 AND Ext_DriveReady_03 AND Ext_DriveReady_04 AND Ext_DriveReady_05 AND Ext_DriveReady_06 AND Ext_DriveReady_07 AND Ext_DriveReady_08 AND Ext_DriveReady_09 AND Ext_DriveReady_10 AND Ext_DriveReady_11 AND Ext_DriveReady_12;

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
        IF PackML_StateTime_s >= 2.0 THEN
            IF (NOT SIS_SafeStop_Active) AND (NOT Cmd_Abort) THEN
                PackML_State := 2; (* Transition to STOPPED *)
            END_IF;
        END_IF;

    2: (* STOPPED *)
        Line_RunningExecute := FALSE;
        IF Cmd_Reset AND (NOT SIS_SafeStop_Active) THEN
            PackML_State := 15; (* Transition to RESETTING *)
        END_IF;

    3: (* STARTING *)
        Line_RunningExecute := FALSE;
        IF PackML_StateTime_s >= 4.0 THEN
            IF Line_ReadyForProduction THEN
                PackML_State := 6; (* Transition to EXECUTE *)
            ELSE
                PackML_State := 4; (* Fallback to IDLE *)
            END_IF;
        END_IF;

    4: (* IDLE *)
        Line_RunningExecute := FALSE;
        IF Cmd_Start AND Line_ReadyForProduction AND (NOT SIS_SafeStop_Active) THEN
            PackML_State := 3; (* Transition to STARTING *)
        END_IF;

    5: (* SUSPENDED *)
        Line_RunningExecute := FALSE;
        IF Cmd_Unsuspend AND (NOT SIS_SafeStop_Active) THEN
            PackML_State := 14; (* Transition to UNSUSPENDING *)
        END_IF;

    6: (* EXECUTE *)
        Line_RunningExecute := TRUE;
        IF Cmd_Hold THEN
            PackML_State := 10; (* Transition to HOLDING *)
        ELSIF Cmd_Suspend THEN
            PackML_State := 13; (* Transition to SUSPENDING *)
        ELSIF Cmd_Complete THEN
            PackML_State := 16; (* Transition to COMPLETING *)
        END_IF;

    7: (* STOPPING *)
        Line_RunningExecute := FALSE;
        IF HaulOff_RampSpeed_mpm <= 0.1 THEN
            PackML_State := 2; (* Transition to STOPPED *)
        END_IF;

    8: (* ABORTING *)
        Line_RunningExecute := FALSE;
        IF PackML_StateTime_s >= 0.5 THEN
            PackML_State := 9; (* Transition to ABORTED *)
        END_IF;

    9: (* ABORTED *)
        Line_RunningExecute := FALSE;
        IF Cmd_Clear AND (NOT SIS_SafeStop_Active) THEN
            PackML_State := 1; (* Transition to CLEARING *)
        END_IF;

    10: (* HOLDING *)
        Line_RunningExecute := FALSE;
        IF PackML_StateTime_s >= 2.0 THEN
            PackML_State := 11; (* Transition to HELD *)
        END_IF;

    11: (* HELD *)
        Line_RunningExecute := FALSE;
        IF Cmd_Unhold AND (NOT SIS_SafeStop_Active) THEN
            PackML_State := 12; (* Transition to UNHOLDING *)
        END_IF;

    12: (* UNHOLDING *)
        Line_RunningExecute := FALSE;
        IF PackML_StateTime_s >= 2.0 THEN
            PackML_State := 6; (* Transition to EXECUTE *)
        END_IF;

    13: (* SUSPENDING *)
        Line_RunningExecute := FALSE;
        IF PackML_StateTime_s >= 2.0 THEN
            PackML_State := 5; (* Transition to SUSPENDED *)
        END_IF;

    14: (* UNSUSPENDING *)
        Line_RunningExecute := FALSE;
        IF PackML_StateTime_s >= 2.0 THEN
            PackML_State := 6; (* Transition to EXECUTE *)
        END_IF;

    15: (* RESETTING *)
        Line_RunningExecute := FALSE;
        IF PackML_StateTime_s >= 3.0 THEN
            PackML_State := 4; (* Transition to IDLE *)
        END_IF;

    16: (* COMPLETING *)
        Line_RunningExecute := FALSE;
        IF PackML_StateTime_s >= 3.0 THEN
            PackML_State := 17; (* Transition to COMPLETE *)
        END_IF;

    17: (* COMPLETE *)
        Line_RunningExecute := FALSE;
        IF Cmd_Reset THEN
            PackML_State := 15; (* Transition to RESETTING *)
        END_IF;
END_CASE;

(* --- 4.4 12-Extruder Master Speed Coordination & Gravimetric Ratio Dosing --- *)
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    IF HaulOff_RampSpeed_mpm < Target_LineSpeed_mpm THEN
        HaulOff_RampSpeed_mpm := MIN(Target_LineSpeed_mpm, HaulOff_RampSpeed_mpm + (1.20 * dt_s));
    ELSIF HaulOff_RampSpeed_mpm > Target_LineSpeed_mpm THEN
        HaulOff_RampSpeed_mpm := MAX(Target_LineSpeed_mpm, HaulOff_RampSpeed_mpm - (2.50 * dt_s));
    END_IF;
ELSIF (PackML_State = 7) OR (PackML_State = 10) OR (PackML_State = 13) THEN
    HaulOff_RampSpeed_mpm := MAX(0.0, HaulOff_RampSpeed_mpm - (4.00 * dt_s));
ELSE
    HaulOff_RampSpeed_mpm := 0.0;
END_IF;

(* Extruder 01 Ratio & Speed Coordination *)
Grav_MassFlow_SP_01 := Target_TotalThroughput_kgh * (LayerRatio_SP_01 / 100.0);
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    IF Ext_DriveReady_01 THEN
        Ext_RampSpeed_rpm[1] := (Grav_MassFlow_SP_01 / (MAX(0.05, Ext_ScrewGain_kg_rev[1]) * 60.0)) + SS_u[1];
        IF Ext_RampSpeed_rpm[1] < 2.0 THEN
            Ext_RampSpeed_rpm[1] := 2.0;
        ELSIF Ext_RampSpeed_rpm[1] > 165.0 THEN
            Ext_RampSpeed_rpm[1] := 165.0;
        END_IF;
        Ext_ScrewSpeed_Cmd_01 := Ext_RampSpeed_rpm[1];
    ELSE
        Ext_ScrewSpeed_Cmd_01 := 0.0;
    END_IF;
ELSE
    Ext_ScrewSpeed_Cmd_01 := 0.0;
    Ext_RampSpeed_rpm[1] := 0.0;
END_IF;

(* Extruder 02 Ratio & Speed Coordination *)
Grav_MassFlow_SP_02 := Target_TotalThroughput_kgh * (LayerRatio_SP_02 / 100.0);
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    IF Ext_DriveReady_02 THEN
        Ext_RampSpeed_rpm[2] := (Grav_MassFlow_SP_02 / (MAX(0.05, Ext_ScrewGain_kg_rev[2]) * 60.0)) + SS_u[1];
        IF Ext_RampSpeed_rpm[2] < 2.0 THEN
            Ext_RampSpeed_rpm[2] := 2.0;
        ELSIF Ext_RampSpeed_rpm[2] > 165.0 THEN
            Ext_RampSpeed_rpm[2] := 165.0;
        END_IF;
        Ext_ScrewSpeed_Cmd_02 := Ext_RampSpeed_rpm[2];
    ELSE
        Ext_ScrewSpeed_Cmd_02 := 0.0;
    END_IF;
ELSE
    Ext_ScrewSpeed_Cmd_02 := 0.0;
    Ext_RampSpeed_rpm[2] := 0.0;
END_IF;

(* Extruder 03 Ratio & Speed Coordination *)
Grav_MassFlow_SP_03 := Target_TotalThroughput_kgh * (LayerRatio_SP_03 / 100.0);
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    IF Ext_DriveReady_03 THEN
        Ext_RampSpeed_rpm[3] := (Grav_MassFlow_SP_03 / (MAX(0.05, Ext_ScrewGain_kg_rev[3]) * 60.0)) + SS_u[1];
        IF Ext_RampSpeed_rpm[3] < 2.0 THEN
            Ext_RampSpeed_rpm[3] := 2.0;
        ELSIF Ext_RampSpeed_rpm[3] > 165.0 THEN
            Ext_RampSpeed_rpm[3] := 165.0;
        END_IF;
        Ext_ScrewSpeed_Cmd_03 := Ext_RampSpeed_rpm[3];
    ELSE
        Ext_ScrewSpeed_Cmd_03 := 0.0;
    END_IF;
ELSE
    Ext_ScrewSpeed_Cmd_03 := 0.0;
    Ext_RampSpeed_rpm[3] := 0.0;
END_IF;

(* Extruder 04 Ratio & Speed Coordination *)
Grav_MassFlow_SP_04 := Target_TotalThroughput_kgh * (LayerRatio_SP_04 / 100.0);
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    IF Ext_DriveReady_04 THEN
        Ext_RampSpeed_rpm[4] := (Grav_MassFlow_SP_04 / (MAX(0.05, Ext_ScrewGain_kg_rev[4]) * 60.0)) + SS_u[1];
        IF Ext_RampSpeed_rpm[4] < 2.0 THEN
            Ext_RampSpeed_rpm[4] := 2.0;
        ELSIF Ext_RampSpeed_rpm[4] > 165.0 THEN
            Ext_RampSpeed_rpm[4] := 165.0;
        END_IF;
        Ext_ScrewSpeed_Cmd_04 := Ext_RampSpeed_rpm[4];
    ELSE
        Ext_ScrewSpeed_Cmd_04 := 0.0;
    END_IF;
ELSE
    Ext_ScrewSpeed_Cmd_04 := 0.0;
    Ext_RampSpeed_rpm[4] := 0.0;
END_IF;

(* Extruder 05 Ratio & Speed Coordination *)
Grav_MassFlow_SP_05 := Target_TotalThroughput_kgh * (LayerRatio_SP_05 / 100.0);
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    IF Ext_DriveReady_05 THEN
        Ext_RampSpeed_rpm[5] := (Grav_MassFlow_SP_05 / (MAX(0.05, Ext_ScrewGain_kg_rev[5]) * 60.0)) + SS_u[1];
        IF Ext_RampSpeed_rpm[5] < 2.0 THEN
            Ext_RampSpeed_rpm[5] := 2.0;
        ELSIF Ext_RampSpeed_rpm[5] > 165.0 THEN
            Ext_RampSpeed_rpm[5] := 165.0;
        END_IF;
        Ext_ScrewSpeed_Cmd_05 := Ext_RampSpeed_rpm[5];
    ELSE
        Ext_ScrewSpeed_Cmd_05 := 0.0;
    END_IF;
ELSE
    Ext_ScrewSpeed_Cmd_05 := 0.0;
    Ext_RampSpeed_rpm[5] := 0.0;
END_IF;

(* Extruder 06 Ratio & Speed Coordination *)
Grav_MassFlow_SP_06 := Target_TotalThroughput_kgh * (LayerRatio_SP_06 / 100.0);
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    IF Ext_DriveReady_06 THEN
        Ext_RampSpeed_rpm[6] := (Grav_MassFlow_SP_06 / (MAX(0.05, Ext_ScrewGain_kg_rev[6]) * 60.0)) + SS_u[1];
        IF Ext_RampSpeed_rpm[6] < 2.0 THEN
            Ext_RampSpeed_rpm[6] := 2.0;
        ELSIF Ext_RampSpeed_rpm[6] > 165.0 THEN
            Ext_RampSpeed_rpm[6] := 165.0;
        END_IF;
        Ext_ScrewSpeed_Cmd_06 := Ext_RampSpeed_rpm[6];
    ELSE
        Ext_ScrewSpeed_Cmd_06 := 0.0;
    END_IF;
ELSE
    Ext_ScrewSpeed_Cmd_06 := 0.0;
    Ext_RampSpeed_rpm[6] := 0.0;
END_IF;

(* Extruder 07 Ratio & Speed Coordination *)
Grav_MassFlow_SP_07 := Target_TotalThroughput_kgh * (LayerRatio_SP_07 / 100.0);
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    IF Ext_DriveReady_07 THEN
        Ext_RampSpeed_rpm[7] := (Grav_MassFlow_SP_07 / (MAX(0.05, Ext_ScrewGain_kg_rev[7]) * 60.0)) + SS_u[1];
        IF Ext_RampSpeed_rpm[7] < 2.0 THEN
            Ext_RampSpeed_rpm[7] := 2.0;
        ELSIF Ext_RampSpeed_rpm[7] > 165.0 THEN
            Ext_RampSpeed_rpm[7] := 165.0;
        END_IF;
        Ext_ScrewSpeed_Cmd_07 := Ext_RampSpeed_rpm[7];
    ELSE
        Ext_ScrewSpeed_Cmd_07 := 0.0;
    END_IF;
ELSE
    Ext_ScrewSpeed_Cmd_07 := 0.0;
    Ext_RampSpeed_rpm[7] := 0.0;
END_IF;

(* Extruder 08 Ratio & Speed Coordination *)
Grav_MassFlow_SP_08 := Target_TotalThroughput_kgh * (LayerRatio_SP_08 / 100.0);
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    IF Ext_DriveReady_08 THEN
        Ext_RampSpeed_rpm[8] := (Grav_MassFlow_SP_08 / (MAX(0.05, Ext_ScrewGain_kg_rev[8]) * 60.0)) + SS_u[1];
        IF Ext_RampSpeed_rpm[8] < 2.0 THEN
            Ext_RampSpeed_rpm[8] := 2.0;
        ELSIF Ext_RampSpeed_rpm[8] > 165.0 THEN
            Ext_RampSpeed_rpm[8] := 165.0;
        END_IF;
        Ext_ScrewSpeed_Cmd_08 := Ext_RampSpeed_rpm[8];
    ELSE
        Ext_ScrewSpeed_Cmd_08 := 0.0;
    END_IF;
ELSE
    Ext_ScrewSpeed_Cmd_08 := 0.0;
    Ext_RampSpeed_rpm[8] := 0.0;
END_IF;

(* Extruder 09 Ratio & Speed Coordination *)
Grav_MassFlow_SP_09 := Target_TotalThroughput_kgh * (LayerRatio_SP_09 / 100.0);
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    IF Ext_DriveReady_09 THEN
        Ext_RampSpeed_rpm[9] := (Grav_MassFlow_SP_09 / (MAX(0.05, Ext_ScrewGain_kg_rev[9]) * 60.0)) + SS_u[1];
        IF Ext_RampSpeed_rpm[9] < 2.0 THEN
            Ext_RampSpeed_rpm[9] := 2.0;
        ELSIF Ext_RampSpeed_rpm[9] > 165.0 THEN
            Ext_RampSpeed_rpm[9] := 165.0;
        END_IF;
        Ext_ScrewSpeed_Cmd_09 := Ext_RampSpeed_rpm[9];
    ELSE
        Ext_ScrewSpeed_Cmd_09 := 0.0;
    END_IF;
ELSE
    Ext_ScrewSpeed_Cmd_09 := 0.0;
    Ext_RampSpeed_rpm[9] := 0.0;
END_IF;

(* Extruder 10 Ratio & Speed Coordination *)
Grav_MassFlow_SP_10 := Target_TotalThroughput_kgh * (LayerRatio_SP_10 / 100.0);
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    IF Ext_DriveReady_10 THEN
        Ext_RampSpeed_rpm[10] := (Grav_MassFlow_SP_10 / (MAX(0.05, Ext_ScrewGain_kg_rev[10]) * 60.0)) + SS_u[1];
        IF Ext_RampSpeed_rpm[10] < 2.0 THEN
            Ext_RampSpeed_rpm[10] := 2.0;
        ELSIF Ext_RampSpeed_rpm[10] > 165.0 THEN
            Ext_RampSpeed_rpm[10] := 165.0;
        END_IF;
        Ext_ScrewSpeed_Cmd_10 := Ext_RampSpeed_rpm[10];
    ELSE
        Ext_ScrewSpeed_Cmd_10 := 0.0;
    END_IF;
ELSE
    Ext_ScrewSpeed_Cmd_10 := 0.0;
    Ext_RampSpeed_rpm[10] := 0.0;
END_IF;

(* Extruder 11 Ratio & Speed Coordination *)
Grav_MassFlow_SP_11 := Target_TotalThroughput_kgh * (LayerRatio_SP_11 / 100.0);
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    IF Ext_DriveReady_11 THEN
        Ext_RampSpeed_rpm[11] := (Grav_MassFlow_SP_11 / (MAX(0.05, Ext_ScrewGain_kg_rev[11]) * 60.0)) + SS_u[1];
        IF Ext_RampSpeed_rpm[11] < 2.0 THEN
            Ext_RampSpeed_rpm[11] := 2.0;
        ELSIF Ext_RampSpeed_rpm[11] > 165.0 THEN
            Ext_RampSpeed_rpm[11] := 165.0;
        END_IF;
        Ext_ScrewSpeed_Cmd_11 := Ext_RampSpeed_rpm[11];
    ELSE
        Ext_ScrewSpeed_Cmd_11 := 0.0;
    END_IF;
ELSE
    Ext_ScrewSpeed_Cmd_11 := 0.0;
    Ext_RampSpeed_rpm[11] := 0.0;
END_IF;

(* Extruder 12 Ratio & Speed Coordination *)
Grav_MassFlow_SP_12 := Target_TotalThroughput_kgh * (LayerRatio_SP_12 / 100.0);
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    IF Ext_DriveReady_12 THEN
        Ext_RampSpeed_rpm[12] := (Grav_MassFlow_SP_12 / (MAX(0.05, Ext_ScrewGain_kg_rev[12]) * 60.0)) + SS_u[1];
        IF Ext_RampSpeed_rpm[12] < 2.0 THEN
            Ext_RampSpeed_rpm[12] := 2.0;
        ELSIF Ext_RampSpeed_rpm[12] > 165.0 THEN
            Ext_RampSpeed_rpm[12] := 165.0;
        END_IF;
        Ext_ScrewSpeed_Cmd_12 := Ext_RampSpeed_rpm[12];
    ELSE
        Ext_ScrewSpeed_Cmd_12 := 0.0;
    END_IF;
ELSE
    Ext_ScrewSpeed_Cmd_12 := 0.0;
    Ext_RampSpeed_rpm[12] := 0.0;
END_IF;

(* --- 4.5 Internal Bubble Cooling (IBC) Dynamic Ultrasonic Cage Airflow Balancing --- *)
Cage_MeanUltrasonicDia_mm := 0.0;
Cage_MeanUltrasonicDia_mm := Cage_MeanUltrasonicDia_mm + IBC_CageSector_FB_01;
Cage_MeanUltrasonicDia_mm := Cage_MeanUltrasonicDia_mm + IBC_CageSector_FB_02;
Cage_MeanUltrasonicDia_mm := Cage_MeanUltrasonicDia_mm + IBC_CageSector_FB_03;
Cage_MeanUltrasonicDia_mm := Cage_MeanUltrasonicDia_mm + IBC_CageSector_FB_04;
Cage_MeanUltrasonicDia_mm := Cage_MeanUltrasonicDia_mm + IBC_CageSector_FB_05;
Cage_MeanUltrasonicDia_mm := Cage_MeanUltrasonicDia_mm + IBC_CageSector_FB_06;
Cage_MeanUltrasonicDia_mm := Cage_MeanUltrasonicDia_mm + IBC_CageSector_FB_07;
Cage_MeanUltrasonicDia_mm := Cage_MeanUltrasonicDia_mm + IBC_CageSector_FB_08;
Cage_MeanUltrasonicDia_mm := Cage_MeanUltrasonicDia_mm + IBC_CageSector_FB_09;
Cage_MeanUltrasonicDia_mm := Cage_MeanUltrasonicDia_mm + IBC_CageSector_FB_10;
Cage_MeanUltrasonicDia_mm := Cage_MeanUltrasonicDia_mm + IBC_CageSector_FB_11;
Cage_MeanUltrasonicDia_mm := Cage_MeanUltrasonicDia_mm + IBC_CageSector_FB_12;
Cage_MeanUltrasonicDia_mm := Cage_MeanUltrasonicDia_mm / 12.0;

Cage_SectorDistDev_mm[1] := IBC_CageSector_FB_01 - Cage_MeanUltrasonicDia_mm;
Cage_SectorDistDev_mm[2] := IBC_CageSector_FB_02 - Cage_MeanUltrasonicDia_mm;
Cage_SectorDistDev_mm[3] := IBC_CageSector_FB_03 - Cage_MeanUltrasonicDia_mm;
Cage_SectorDistDev_mm[4] := IBC_CageSector_FB_04 - Cage_MeanUltrasonicDia_mm;
Cage_SectorDistDev_mm[5] := IBC_CageSector_FB_05 - Cage_MeanUltrasonicDia_mm;
Cage_SectorDistDev_mm[6] := IBC_CageSector_FB_06 - Cage_MeanUltrasonicDia_mm;
Cage_SectorDistDev_mm[7] := IBC_CageSector_FB_07 - Cage_MeanUltrasonicDia_mm;
Cage_SectorDistDev_mm[8] := IBC_CageSector_FB_08 - Cage_MeanUltrasonicDia_mm;
Cage_SectorDistDev_mm[9] := IBC_CageSector_FB_09 - Cage_MeanUltrasonicDia_mm;
Cage_SectorDistDev_mm[10] := IBC_CageSector_FB_10 - Cage_MeanUltrasonicDia_mm;
Cage_SectorDistDev_mm[11] := IBC_CageSector_FB_11 - Cage_MeanUltrasonicDia_mm;
Cage_SectorDistDev_mm[12] := IBC_CageSector_FB_12 - Cage_MeanUltrasonicDia_mm;

IF (PackML_State = 6) AND Cmd_IBC_ClosedLoop_Enable AND (NOT SIS_SafeStop_Active) THEN
    IBC_PressureErr_Pa := Target_IBC_Pressure_Pa - Voted_IBCPress_Pa;
    IBC_DiameterErr_mm := ((2.0 * Target_Layflat_mm) / PI_CONST) - Voted_BubbleDia_mm;
    IF ABS(IBC_PressureErr_Pa) < 200.0 THEN
        IBC_PressInteg_pct := IBC_PressInteg_pct + (0.015 * IBC_PressureErr_Pa * dt_s);
    END_IF;
    IF IBC_PressInteg_pct < 15.0 THEN
        IBC_PressInteg_pct := 15.0;
    ELSIF IBC_PressInteg_pct > 85.0 THEN
        IBC_PressInteg_pct := 85.0;
    END_IF;
    IF ABS(IBC_DiameterErr_mm) < 150.0 THEN
        IBC_DiaInteg_pct := IBC_DiaInteg_pct + (0.025 * IBC_DiameterErr_mm * dt_s);
    END_IF;
    IF IBC_DiaInteg_pct < 20.0 THEN
        IBC_DiaInteg_pct := 20.0;
    ELSIF IBC_DiaInteg_pct > 80.0 THEN
        IBC_DiaInteg_pct := 80.0;
    END_IF;
    IBC_SupplyVFD_Cmd_pct := IBC_PressInteg_pct + (0.085 * IBC_PressureErr_Pa) + (0.12 * IBC_DiameterErr_mm) + (SS_u[2] * 0.1);
    IF IBC_SupplyVFD_Cmd_pct < 10.0 THEN
        IBC_SupplyVFD_Cmd_pct := 10.0;
    ELSIF IBC_SupplyVFD_Cmd_pct > 95.0 THEN
        IBC_SupplyVFD_Cmd_pct := 95.0;
    END_IF;
    IBC_ExhaustVFD_Cmd_pct := IBC_DiaInteg_pct - (0.065 * IBC_PressureErr_Pa) - (0.10 * IBC_DiameterErr_mm) - (SS_u[2] * 0.1);
    IF IBC_ExhaustVFD_Cmd_pct < 10.0 THEN
        IBC_ExhaustVFD_Cmd_pct := 10.0;
    ELSIF IBC_ExhaustVFD_Cmd_pct > 95.0 THEN
        IBC_ExhaustVFD_Cmd_pct := 95.0;
    END_IF;
    IBC_SupplyDamper_Cmd_pct := 50.0 + (0.05 * IBC_PressureErr_Pa);
    IBC_ExhaustDamper_Cmd_pct := 50.0 - (0.05 * IBC_PressureErr_Pa);
    AirRing_BlowerVFD_Cmd_pct := 65.0 + (SS_u[3] * 0.2);
    AirRing_UpperLipGap_Cmd_mm := 15.0;
ELSE
    IBC_SupplyVFD_Cmd_pct := 0.0;
    IBC_ExhaustVFD_Cmd_pct := 0.0;
    AirRing_BlowerVFD_Cmd_pct := 0.0;
END_IF;

(* --- 4.6 360-Degree Oscillating Reversing Haul-Off & Web Tension Balancing --- *)
IF (PackML_State = 6) AND Cmd_Oscillation_Enable AND (NOT SIS_SafeStop_Active) THEN
    IF HaulOff_OscDir = 1 THEN
        IF HaulOff_OscAngle_FB_deg >= Target_OscAngleMax_deg THEN
            HaulOff_OscDwellTmr_s := HaulOff_OscDwellTmr_s + dt_s;
            HaulOff_OscVel_Cmd_dps := 0.0;
            IF HaulOff_OscDwellTmr_s >= 2.5 THEN
                HaulOff_OscDir := -1;
                HaulOff_OscDwellTmr_s := 0.0;
            END_IF;
        ELSE
            HaulOff_OscVel_Cmd_dps := Target_OscSpeed_dps;
        END_IF;
    ELSE
        IF HaulOff_OscAngle_FB_deg <= (-Target_OscAngleMax_deg) THEN
            HaulOff_OscDwellTmr_s := HaulOff_OscDwellTmr_s + dt_s;
            HaulOff_OscVel_Cmd_dps := 0.0;
            IF HaulOff_OscDwellTmr_s >= 2.5 THEN
                HaulOff_OscDir := 1;
                HaulOff_OscDwellTmr_s := 0.0;
            END_IF;
        ELSE
            HaulOff_OscVel_Cmd_dps := -Target_OscSpeed_dps;
        END_IF;
    END_IF;
ELSE
    HaulOff_OscVel_Cmd_dps := 0.0;
END_IF;

(* Web Tension PI Balancing & Primary Nip Speed Command *)
IF (PackML_State = 6) AND (NOT SIS_SafeStop_Active) THEN
    HaulOff_TensionErr_N := Target_WebTension_N - HaulOff_WebTension_FB_N;
    IF ABS(HaulOff_TensionErr_N) < 250.0 THEN
        HaulOff_TensionInteg_N := HaulOff_TensionInteg_N + (0.15 * HaulOff_TensionErr_N * dt_s);
    END_IF;
    IF HaulOff_TensionInteg_N < -80.0 THEN
        HaulOff_TensionInteg_N := -80.0;
    ELSIF HaulOff_TensionInteg_N > 80.0 THEN
        HaulOff_TensionInteg_N := 80.0;
    END_IF;
    HaulOff_TensionTrim_Cmd_N := (0.45 * HaulOff_TensionErr_N) + HaulOff_TensionInteg_N + (SS_u[6] * 0.1);
    HaulOff_LineSpeed_Cmd_mpm := HaulOff_RampSpeed_mpm + (SS_u[4] * 0.1);
    HaulOff_NipPress_Cmd_bar := 3.5;
    IF Cmd_TurningBarAir_Enable THEN
        TurningBar_AirReg_Cmd_bar := Target_TurningBarPress_bar;
    ELSE
        TurningBar_AirReg_Cmd_bar := 0.0;
    END_IF;
ELSE
    HaulOff_TensionTrim_Cmd_N := 0.0;
    HaulOff_LineSpeed_Cmd_mpm := 0.0;
    HaulOff_NipPress_Cmd_bar := 0.0;
    TurningBar_AirReg_Cmd_bar := 0.0;
END_IF;


(* =================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS, DEBOUNCE & ESCALATION    *)
(* =================================================================================================== *)

(* --- 5.1 Operator Acknowledge-All & 30-Minute ISA-18.2 Alarm Shelving Manager --- *)
IF Alarm_AckAll_PB THEN
    FOR i := 1 TO 60 DO
        Alm_Acked[i] := TRUE;
        Alm_UnackTmr_s[i] := 0.0;
        Alm_Escalated[i] := FALSE;
        IF NOT Alm_Active[i] THEN
            Alm_Latched[i] := FALSE;
        END_IF;
    END_FOR;
END_IF;

IF Alarm_ShelveEnable AND (Alarm_ShelveCmd_ID >= 1) AND (Alarm_ShelveCmd_ID <= 60) THEN
    IF Alm_Priority[Alarm_ShelveCmd_ID] <= 3 THEN
        (* Critical Priority 4 alarms cannot be shelved per ANSI/ISA-18.2 *)
        Alm_Shelved[Alarm_ShelveCmd_ID] := TRUE;
        Alm_ShelveTmr_s[Alarm_ShelveCmd_ID] := 1800.0; (* 30-min max shelf duration [s] *)
    END_IF;
END_IF;

(* ISA-18.2 Channel 01 (Priority 4): Die Manifold Melt Pressure HH [>480 bar] *)
IF Alm_Shelved[1] THEN
    Alm_ShelveTmr_s[1] := MAX(0.0, Alm_ShelveTmr_s[1] - dt_s);
    IF Alm_ShelveTmr_s[1] <= 0.0 THEN Alm_Shelved[1] := FALSE; END_IF;
END_IF;
IF (Voted_DiePress_bar >= 480.0) AND (NOT Alm_Shelved[1]) THEN
    Alm_OnDelayTmr_s[1] := Alm_OnDelayTmr_s[1] + dt_s;
    Alm_OffDelayTmr_s[1] := 0.0;
    IF Alm_OnDelayTmr_s[1] >= 0.20 THEN
        IF NOT Alm_Active[1] THEN Alm_Acked[1] := FALSE; END_IF;
        Alm_Active[1] := TRUE;
        Alm_Latched[1] := TRUE;
    END_IF;
ELSIF (Voted_DiePress_bar <= 455.0) OR Alm_Shelved[1] THEN
    Alm_OffDelayTmr_s[1] := Alm_OffDelayTmr_s[1] + dt_s;
    Alm_OnDelayTmr_s[1] := 0.0;
    IF Alm_OffDelayTmr_s[1] >= 1.00 THEN Alm_Active[1] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[1] := MAX(0.0, Alm_OnDelayTmr_s[1] - dt_s);
END_IF;
IF Alm_Active[1] AND (NOT Alm_Acked[1]) THEN
    Alm_UnackTmr_s[1] := Alm_UnackTmr_s[1] + dt_s;
    IF Alm_UnackTmr_s[1] >= 60.0 THEN Alm_Escalated[1] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[1] := 0.0;
END_IF;

(* ISA-18.2 Channel 02 (Priority 3): Die Manifold Melt Pressure H [>410 bar] *)
IF Alm_Shelved[2] THEN
    Alm_ShelveTmr_s[2] := MAX(0.0, Alm_ShelveTmr_s[2] - dt_s);
    IF Alm_ShelveTmr_s[2] <= 0.0 THEN Alm_Shelved[2] := FALSE; END_IF;
END_IF;
IF (Voted_DiePress_bar >= 410.0) AND (NOT Alm_Shelved[2]) THEN
    Alm_OnDelayTmr_s[2] := Alm_OnDelayTmr_s[2] + dt_s;
    Alm_OffDelayTmr_s[2] := 0.0;
    IF Alm_OnDelayTmr_s[2] >= 0.50 THEN
        IF NOT Alm_Active[2] THEN Alm_Acked[2] := FALSE; END_IF;
        Alm_Active[2] := TRUE;
        Alm_Latched[2] := TRUE;
    END_IF;
ELSIF (Voted_DiePress_bar <= 390.0) OR Alm_Shelved[2] THEN
    Alm_OffDelayTmr_s[2] := Alm_OffDelayTmr_s[2] + dt_s;
    Alm_OnDelayTmr_s[2] := 0.0;
    IF Alm_OffDelayTmr_s[2] >= 1.50 THEN Alm_Active[2] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[2] := MAX(0.0, Alm_OnDelayTmr_s[2] - dt_s);
END_IF;
IF Alm_Active[2] AND (NOT Alm_Acked[2]) THEN
    Alm_UnackTmr_s[2] := Alm_UnackTmr_s[2] + dt_s;
    IF Alm_UnackTmr_s[2] >= 60.0 THEN Alm_Escalated[2] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[2] := 0.0;
END_IF;

(* ISA-18.2 Channel 03 (Priority 3): Die Manifold Melt Pressure L [<60 bar] (In Run) *)
IF Alm_Shelved[3] THEN
    Alm_ShelveTmr_s[3] := MAX(0.0, Alm_ShelveTmr_s[3] - dt_s);
    IF Alm_ShelveTmr_s[3] <= 0.0 THEN Alm_Shelved[3] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (Voted_DiePress_bar <= 60.0)) AND (NOT Alm_Shelved[3]) THEN
    Alm_OnDelayTmr_s[3] := Alm_OnDelayTmr_s[3] + dt_s;
    Alm_OffDelayTmr_s[3] := 0.0;
    IF Alm_OnDelayTmr_s[3] >= 1.00 THEN
        IF NOT Alm_Active[3] THEN Alm_Acked[3] := FALSE; END_IF;
        Alm_Active[3] := TRUE;
        Alm_Latched[3] := TRUE;
    END_IF;
ELSIF (Voted_DiePress_bar >= 75.0) OR Alm_Shelved[3] THEN
    Alm_OffDelayTmr_s[3] := Alm_OffDelayTmr_s[3] + dt_s;
    Alm_OnDelayTmr_s[3] := 0.0;
    IF Alm_OffDelayTmr_s[3] >= 1.50 THEN Alm_Active[3] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[3] := MAX(0.0, Alm_OnDelayTmr_s[3] - dt_s);
END_IF;
IF Alm_Active[3] AND (NOT Alm_Acked[3]) THEN
    Alm_UnackTmr_s[3] := Alm_UnackTmr_s[3] + dt_s;
    IF Alm_UnackTmr_s[3] >= 60.0 THEN Alm_Escalated[3] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[3] := 0.0;
END_IF;

(* ISA-18.2 Channel 04 (Priority 4): Die Manifold Melt Pressure LL [<25 bar] (In Run) *)
IF Alm_Shelved[4] THEN
    Alm_ShelveTmr_s[4] := MAX(0.0, Alm_ShelveTmr_s[4] - dt_s);
    IF Alm_ShelveTmr_s[4] <= 0.0 THEN Alm_Shelved[4] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (Voted_DiePress_bar <= 25.0)) AND (NOT Alm_Shelved[4]) THEN
    Alm_OnDelayTmr_s[4] := Alm_OnDelayTmr_s[4] + dt_s;
    Alm_OffDelayTmr_s[4] := 0.0;
    IF Alm_OnDelayTmr_s[4] >= 0.50 THEN
        IF NOT Alm_Active[4] THEN Alm_Acked[4] := FALSE; END_IF;
        Alm_Active[4] := TRUE;
        Alm_Latched[4] := TRUE;
    END_IF;
ELSIF (Voted_DiePress_bar >= 40.0) OR Alm_Shelved[4] THEN
    Alm_OffDelayTmr_s[4] := Alm_OffDelayTmr_s[4] + dt_s;
    Alm_OnDelayTmr_s[4] := 0.0;
    IF Alm_OffDelayTmr_s[4] >= 1.50 THEN Alm_Active[4] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[4] := MAX(0.0, Alm_OnDelayTmr_s[4] - dt_s);
END_IF;
IF Alm_Active[4] AND (NOT Alm_Acked[4]) THEN
    Alm_UnackTmr_s[4] := Alm_UnackTmr_s[4] + dt_s;
    IF Alm_UnackTmr_s[4] >= 60.0 THEN Alm_Escalated[4] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[4] := 0.0;
END_IF;

(* ISA-18.2 Channel 05 (Priority 3): Extruder 01 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[5] THEN
    Alm_ShelveTmr_s[5] := MAX(0.0, Alm_ShelveTmr_s[5] - dt_s);
    IF Alm_ShelveTmr_s[5] <= 0.0 THEN Alm_Shelved[5] := FALSE; END_IF;
END_IF;
IF (Ext_MeltTemp_FB_01 >= (LayerMeltTemp_SP_01 + 18.0)) AND (NOT Alm_Shelved[5]) THEN
    Alm_OnDelayTmr_s[5] := Alm_OnDelayTmr_s[5] + dt_s;
    Alm_OffDelayTmr_s[5] := 0.0;
    IF Alm_OnDelayTmr_s[5] >= 1.00 THEN
        IF NOT Alm_Active[5] THEN Alm_Acked[5] := FALSE; END_IF;
        Alm_Active[5] := TRUE;
        Alm_Latched[5] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_01 <= (LayerMeltTemp_SP_01 + 12.0)) OR Alm_Shelved[5] THEN
    Alm_OffDelayTmr_s[5] := Alm_OffDelayTmr_s[5] + dt_s;
    Alm_OnDelayTmr_s[5] := 0.0;
    IF Alm_OffDelayTmr_s[5] >= 2.00 THEN Alm_Active[5] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[5] := MAX(0.0, Alm_OnDelayTmr_s[5] - dt_s);
END_IF;
IF Alm_Active[5] AND (NOT Alm_Acked[5]) THEN
    Alm_UnackTmr_s[5] := Alm_UnackTmr_s[5] + dt_s;
    IF Alm_UnackTmr_s[5] >= 60.0 THEN Alm_Escalated[5] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[5] := 0.0;
END_IF;

(* ISA-18.2 Channel 06 (Priority 3): Extruder 02 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[6] THEN
    Alm_ShelveTmr_s[6] := MAX(0.0, Alm_ShelveTmr_s[6] - dt_s);
    IF Alm_ShelveTmr_s[6] <= 0.0 THEN Alm_Shelved[6] := FALSE; END_IF;
END_IF;
IF (Ext_MeltTemp_FB_02 >= (LayerMeltTemp_SP_02 + 18.0)) AND (NOT Alm_Shelved[6]) THEN
    Alm_OnDelayTmr_s[6] := Alm_OnDelayTmr_s[6] + dt_s;
    Alm_OffDelayTmr_s[6] := 0.0;
    IF Alm_OnDelayTmr_s[6] >= 1.00 THEN
        IF NOT Alm_Active[6] THEN Alm_Acked[6] := FALSE; END_IF;
        Alm_Active[6] := TRUE;
        Alm_Latched[6] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_02 <= (LayerMeltTemp_SP_02 + 12.0)) OR Alm_Shelved[6] THEN
    Alm_OffDelayTmr_s[6] := Alm_OffDelayTmr_s[6] + dt_s;
    Alm_OnDelayTmr_s[6] := 0.0;
    IF Alm_OffDelayTmr_s[6] >= 2.00 THEN Alm_Active[6] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[6] := MAX(0.0, Alm_OnDelayTmr_s[6] - dt_s);
END_IF;
IF Alm_Active[6] AND (NOT Alm_Acked[6]) THEN
    Alm_UnackTmr_s[6] := Alm_UnackTmr_s[6] + dt_s;
    IF Alm_UnackTmr_s[6] >= 60.0 THEN Alm_Escalated[6] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[6] := 0.0;
END_IF;

(* ISA-18.2 Channel 07 (Priority 3): Extruder 03 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[7] THEN
    Alm_ShelveTmr_s[7] := MAX(0.0, Alm_ShelveTmr_s[7] - dt_s);
    IF Alm_ShelveTmr_s[7] <= 0.0 THEN Alm_Shelved[7] := FALSE; END_IF;
END_IF;
IF (Ext_MeltTemp_FB_03 >= (LayerMeltTemp_SP_03 + 18.0)) AND (NOT Alm_Shelved[7]) THEN
    Alm_OnDelayTmr_s[7] := Alm_OnDelayTmr_s[7] + dt_s;
    Alm_OffDelayTmr_s[7] := 0.0;
    IF Alm_OnDelayTmr_s[7] >= 1.00 THEN
        IF NOT Alm_Active[7] THEN Alm_Acked[7] := FALSE; END_IF;
        Alm_Active[7] := TRUE;
        Alm_Latched[7] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_03 <= (LayerMeltTemp_SP_03 + 12.0)) OR Alm_Shelved[7] THEN
    Alm_OffDelayTmr_s[7] := Alm_OffDelayTmr_s[7] + dt_s;
    Alm_OnDelayTmr_s[7] := 0.0;
    IF Alm_OffDelayTmr_s[7] >= 2.00 THEN Alm_Active[7] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[7] := MAX(0.0, Alm_OnDelayTmr_s[7] - dt_s);
END_IF;
IF Alm_Active[7] AND (NOT Alm_Acked[7]) THEN
    Alm_UnackTmr_s[7] := Alm_UnackTmr_s[7] + dt_s;
    IF Alm_UnackTmr_s[7] >= 60.0 THEN Alm_Escalated[7] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[7] := 0.0;
END_IF;

(* ISA-18.2 Channel 08 (Priority 3): Extruder 04 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[8] THEN
    Alm_ShelveTmr_s[8] := MAX(0.0, Alm_ShelveTmr_s[8] - dt_s);
    IF Alm_ShelveTmr_s[8] <= 0.0 THEN Alm_Shelved[8] := FALSE; END_IF;
END_IF;
IF (Ext_MeltTemp_FB_04 >= (LayerMeltTemp_SP_04 + 18.0)) AND (NOT Alm_Shelved[8]) THEN
    Alm_OnDelayTmr_s[8] := Alm_OnDelayTmr_s[8] + dt_s;
    Alm_OffDelayTmr_s[8] := 0.0;
    IF Alm_OnDelayTmr_s[8] >= 1.00 THEN
        IF NOT Alm_Active[8] THEN Alm_Acked[8] := FALSE; END_IF;
        Alm_Active[8] := TRUE;
        Alm_Latched[8] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_04 <= (LayerMeltTemp_SP_04 + 12.0)) OR Alm_Shelved[8] THEN
    Alm_OffDelayTmr_s[8] := Alm_OffDelayTmr_s[8] + dt_s;
    Alm_OnDelayTmr_s[8] := 0.0;
    IF Alm_OffDelayTmr_s[8] >= 2.00 THEN Alm_Active[8] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[8] := MAX(0.0, Alm_OnDelayTmr_s[8] - dt_s);
END_IF;
IF Alm_Active[8] AND (NOT Alm_Acked[8]) THEN
    Alm_UnackTmr_s[8] := Alm_UnackTmr_s[8] + dt_s;
    IF Alm_UnackTmr_s[8] >= 60.0 THEN Alm_Escalated[8] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[8] := 0.0;
END_IF;

(* ISA-18.2 Channel 09 (Priority 3): Extruder 05 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[9] THEN
    Alm_ShelveTmr_s[9] := MAX(0.0, Alm_ShelveTmr_s[9] - dt_s);
    IF Alm_ShelveTmr_s[9] <= 0.0 THEN Alm_Shelved[9] := FALSE; END_IF;
END_IF;
IF (Ext_MeltTemp_FB_05 >= (LayerMeltTemp_SP_05 + 18.0)) AND (NOT Alm_Shelved[9]) THEN
    Alm_OnDelayTmr_s[9] := Alm_OnDelayTmr_s[9] + dt_s;
    Alm_OffDelayTmr_s[9] := 0.0;
    IF Alm_OnDelayTmr_s[9] >= 1.00 THEN
        IF NOT Alm_Active[9] THEN Alm_Acked[9] := FALSE; END_IF;
        Alm_Active[9] := TRUE;
        Alm_Latched[9] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_05 <= (LayerMeltTemp_SP_05 + 12.0)) OR Alm_Shelved[9] THEN
    Alm_OffDelayTmr_s[9] := Alm_OffDelayTmr_s[9] + dt_s;
    Alm_OnDelayTmr_s[9] := 0.0;
    IF Alm_OffDelayTmr_s[9] >= 2.00 THEN Alm_Active[9] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[9] := MAX(0.0, Alm_OnDelayTmr_s[9] - dt_s);
END_IF;
IF Alm_Active[9] AND (NOT Alm_Acked[9]) THEN
    Alm_UnackTmr_s[9] := Alm_UnackTmr_s[9] + dt_s;
    IF Alm_UnackTmr_s[9] >= 60.0 THEN Alm_Escalated[9] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[9] := 0.0;
END_IF;

(* ISA-18.2 Channel 10 (Priority 4): Extruder 06 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[10] THEN
    Alm_ShelveTmr_s[10] := MAX(0.0, Alm_ShelveTmr_s[10] - dt_s);
    IF Alm_ShelveTmr_s[10] <= 0.0 THEN Alm_Shelved[10] := FALSE; END_IF;
END_IF;
IF (Ext_MeltTemp_FB_06 >= (LayerMeltTemp_SP_06 + 18.0)) AND (NOT Alm_Shelved[10]) THEN
    Alm_OnDelayTmr_s[10] := Alm_OnDelayTmr_s[10] + dt_s;
    Alm_OffDelayTmr_s[10] := 0.0;
    IF Alm_OnDelayTmr_s[10] >= 1.00 THEN
        IF NOT Alm_Active[10] THEN Alm_Acked[10] := FALSE; END_IF;
        Alm_Active[10] := TRUE;
        Alm_Latched[10] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_06 <= (LayerMeltTemp_SP_06 + 12.0)) OR Alm_Shelved[10] THEN
    Alm_OffDelayTmr_s[10] := Alm_OffDelayTmr_s[10] + dt_s;
    Alm_OnDelayTmr_s[10] := 0.0;
    IF Alm_OffDelayTmr_s[10] >= 2.00 THEN Alm_Active[10] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[10] := MAX(0.0, Alm_OnDelayTmr_s[10] - dt_s);
END_IF;
IF Alm_Active[10] AND (NOT Alm_Acked[10]) THEN
    Alm_UnackTmr_s[10] := Alm_UnackTmr_s[10] + dt_s;
    IF Alm_UnackTmr_s[10] >= 60.0 THEN Alm_Escalated[10] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[10] := 0.0;
END_IF;

(* ISA-18.2 Channel 11 (Priority 4): Extruder 07 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[11] THEN
    Alm_ShelveTmr_s[11] := MAX(0.0, Alm_ShelveTmr_s[11] - dt_s);
    IF Alm_ShelveTmr_s[11] <= 0.0 THEN Alm_Shelved[11] := FALSE; END_IF;
END_IF;
IF (Ext_MeltTemp_FB_07 >= (LayerMeltTemp_SP_07 + 18.0)) AND (NOT Alm_Shelved[11]) THEN
    Alm_OnDelayTmr_s[11] := Alm_OnDelayTmr_s[11] + dt_s;
    Alm_OffDelayTmr_s[11] := 0.0;
    IF Alm_OnDelayTmr_s[11] >= 1.00 THEN
        IF NOT Alm_Active[11] THEN Alm_Acked[11] := FALSE; END_IF;
        Alm_Active[11] := TRUE;
        Alm_Latched[11] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_07 <= (LayerMeltTemp_SP_07 + 12.0)) OR Alm_Shelved[11] THEN
    Alm_OffDelayTmr_s[11] := Alm_OffDelayTmr_s[11] + dt_s;
    Alm_OnDelayTmr_s[11] := 0.0;
    IF Alm_OffDelayTmr_s[11] >= 2.00 THEN Alm_Active[11] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[11] := MAX(0.0, Alm_OnDelayTmr_s[11] - dt_s);
END_IF;
IF Alm_Active[11] AND (NOT Alm_Acked[11]) THEN
    Alm_UnackTmr_s[11] := Alm_UnackTmr_s[11] + dt_s;
    IF Alm_UnackTmr_s[11] >= 60.0 THEN Alm_Escalated[11] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[11] := 0.0;
END_IF;

(* ISA-18.2 Channel 12 (Priority 3): Extruder 08 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[12] THEN
    Alm_ShelveTmr_s[12] := MAX(0.0, Alm_ShelveTmr_s[12] - dt_s);
    IF Alm_ShelveTmr_s[12] <= 0.0 THEN Alm_Shelved[12] := FALSE; END_IF;
END_IF;
IF (Ext_MeltTemp_FB_08 >= (LayerMeltTemp_SP_08 + 18.0)) AND (NOT Alm_Shelved[12]) THEN
    Alm_OnDelayTmr_s[12] := Alm_OnDelayTmr_s[12] + dt_s;
    Alm_OffDelayTmr_s[12] := 0.0;
    IF Alm_OnDelayTmr_s[12] >= 1.00 THEN
        IF NOT Alm_Active[12] THEN Alm_Acked[12] := FALSE; END_IF;
        Alm_Active[12] := TRUE;
        Alm_Latched[12] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_08 <= (LayerMeltTemp_SP_08 + 12.0)) OR Alm_Shelved[12] THEN
    Alm_OffDelayTmr_s[12] := Alm_OffDelayTmr_s[12] + dt_s;
    Alm_OnDelayTmr_s[12] := 0.0;
    IF Alm_OffDelayTmr_s[12] >= 2.00 THEN Alm_Active[12] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[12] := MAX(0.0, Alm_OnDelayTmr_s[12] - dt_s);
END_IF;
IF Alm_Active[12] AND (NOT Alm_Acked[12]) THEN
    Alm_UnackTmr_s[12] := Alm_UnackTmr_s[12] + dt_s;
    IF Alm_UnackTmr_s[12] >= 60.0 THEN Alm_Escalated[12] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[12] := 0.0;
END_IF;

(* ISA-18.2 Channel 13 (Priority 3): Extruder 09 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[13] THEN
    Alm_ShelveTmr_s[13] := MAX(0.0, Alm_ShelveTmr_s[13] - dt_s);
    IF Alm_ShelveTmr_s[13] <= 0.0 THEN Alm_Shelved[13] := FALSE; END_IF;
END_IF;
IF (Ext_MeltTemp_FB_09 >= (LayerMeltTemp_SP_09 + 18.0)) AND (NOT Alm_Shelved[13]) THEN
    Alm_OnDelayTmr_s[13] := Alm_OnDelayTmr_s[13] + dt_s;
    Alm_OffDelayTmr_s[13] := 0.0;
    IF Alm_OnDelayTmr_s[13] >= 1.00 THEN
        IF NOT Alm_Active[13] THEN Alm_Acked[13] := FALSE; END_IF;
        Alm_Active[13] := TRUE;
        Alm_Latched[13] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_09 <= (LayerMeltTemp_SP_09 + 12.0)) OR Alm_Shelved[13] THEN
    Alm_OffDelayTmr_s[13] := Alm_OffDelayTmr_s[13] + dt_s;
    Alm_OnDelayTmr_s[13] := 0.0;
    IF Alm_OffDelayTmr_s[13] >= 2.00 THEN Alm_Active[13] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[13] := MAX(0.0, Alm_OnDelayTmr_s[13] - dt_s);
END_IF;
IF Alm_Active[13] AND (NOT Alm_Acked[13]) THEN
    Alm_UnackTmr_s[13] := Alm_UnackTmr_s[13] + dt_s;
    IF Alm_UnackTmr_s[13] >= 60.0 THEN Alm_Escalated[13] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[13] := 0.0;
END_IF;

(* ISA-18.2 Channel 14 (Priority 3): Extruder 10 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[14] THEN
    Alm_ShelveTmr_s[14] := MAX(0.0, Alm_ShelveTmr_s[14] - dt_s);
    IF Alm_ShelveTmr_s[14] <= 0.0 THEN Alm_Shelved[14] := FALSE; END_IF;
END_IF;
IF (Ext_MeltTemp_FB_10 >= (LayerMeltTemp_SP_10 + 18.0)) AND (NOT Alm_Shelved[14]) THEN
    Alm_OnDelayTmr_s[14] := Alm_OnDelayTmr_s[14] + dt_s;
    Alm_OffDelayTmr_s[14] := 0.0;
    IF Alm_OnDelayTmr_s[14] >= 1.00 THEN
        IF NOT Alm_Active[14] THEN Alm_Acked[14] := FALSE; END_IF;
        Alm_Active[14] := TRUE;
        Alm_Latched[14] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_10 <= (LayerMeltTemp_SP_10 + 12.0)) OR Alm_Shelved[14] THEN
    Alm_OffDelayTmr_s[14] := Alm_OffDelayTmr_s[14] + dt_s;
    Alm_OnDelayTmr_s[14] := 0.0;
    IF Alm_OffDelayTmr_s[14] >= 2.00 THEN Alm_Active[14] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[14] := MAX(0.0, Alm_OnDelayTmr_s[14] - dt_s);
END_IF;
IF Alm_Active[14] AND (NOT Alm_Acked[14]) THEN
    Alm_UnackTmr_s[14] := Alm_UnackTmr_s[14] + dt_s;
    IF Alm_UnackTmr_s[14] >= 60.0 THEN Alm_Escalated[14] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[14] := 0.0;
END_IF;

(* ISA-18.2 Channel 15 (Priority 3): Extruder 11 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[15] THEN
    Alm_ShelveTmr_s[15] := MAX(0.0, Alm_ShelveTmr_s[15] - dt_s);
    IF Alm_ShelveTmr_s[15] <= 0.0 THEN Alm_Shelved[15] := FALSE; END_IF;
END_IF;
IF (Ext_MeltTemp_FB_11 >= (LayerMeltTemp_SP_11 + 18.0)) AND (NOT Alm_Shelved[15]) THEN
    Alm_OnDelayTmr_s[15] := Alm_OnDelayTmr_s[15] + dt_s;
    Alm_OffDelayTmr_s[15] := 0.0;
    IF Alm_OnDelayTmr_s[15] >= 1.00 THEN
        IF NOT Alm_Active[15] THEN Alm_Acked[15] := FALSE; END_IF;
        Alm_Active[15] := TRUE;
        Alm_Latched[15] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_11 <= (LayerMeltTemp_SP_11 + 12.0)) OR Alm_Shelved[15] THEN
    Alm_OffDelayTmr_s[15] := Alm_OffDelayTmr_s[15] + dt_s;
    Alm_OnDelayTmr_s[15] := 0.0;
    IF Alm_OffDelayTmr_s[15] >= 2.00 THEN Alm_Active[15] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[15] := MAX(0.0, Alm_OnDelayTmr_s[15] - dt_s);
END_IF;
IF Alm_Active[15] AND (NOT Alm_Acked[15]) THEN
    Alm_UnackTmr_s[15] := Alm_UnackTmr_s[15] + dt_s;
    IF Alm_UnackTmr_s[15] >= 60.0 THEN Alm_Escalated[15] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[15] := 0.0;
END_IF;

(* ISA-18.2 Channel 16 (Priority 3): Extruder 12 Melt Over-Temp [>SP+18 deg C] *)
IF Alm_Shelved[16] THEN
    Alm_ShelveTmr_s[16] := MAX(0.0, Alm_ShelveTmr_s[16] - dt_s);
    IF Alm_ShelveTmr_s[16] <= 0.0 THEN Alm_Shelved[16] := FALSE; END_IF;
END_IF;
IF (Ext_MeltTemp_FB_12 >= (LayerMeltTemp_SP_12 + 18.0)) AND (NOT Alm_Shelved[16]) THEN
    Alm_OnDelayTmr_s[16] := Alm_OnDelayTmr_s[16] + dt_s;
    Alm_OffDelayTmr_s[16] := 0.0;
    IF Alm_OnDelayTmr_s[16] >= 1.00 THEN
        IF NOT Alm_Active[16] THEN Alm_Acked[16] := FALSE; END_IF;
        Alm_Active[16] := TRUE;
        Alm_Latched[16] := TRUE;
    END_IF;
ELSIF (Ext_MeltTemp_FB_12 <= (LayerMeltTemp_SP_12 + 12.0)) OR Alm_Shelved[16] THEN
    Alm_OffDelayTmr_s[16] := Alm_OffDelayTmr_s[16] + dt_s;
    Alm_OnDelayTmr_s[16] := 0.0;
    IF Alm_OffDelayTmr_s[16] >= 2.00 THEN Alm_Active[16] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[16] := MAX(0.0, Alm_OnDelayTmr_s[16] - dt_s);
END_IF;
IF Alm_Active[16] AND (NOT Alm_Acked[16]) THEN
    Alm_UnackTmr_s[16] := Alm_UnackTmr_s[16] + dt_s;
    IF Alm_UnackTmr_s[16] >= 60.0 THEN Alm_Escalated[16] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[16] := 0.0;
END_IF;

(* ISA-18.2 Channel 17 (Priority 4): Extruder 01 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[17] THEN
    Alm_ShelveTmr_s[17] := MAX(0.0, Alm_ShelveTmr_s[17] - dt_s);
    IF Alm_ShelveTmr_s[17] <= 0.0 THEN Alm_Shelved[17] := FALSE; END_IF;
END_IF;
IF (Ext_MeltPress_FB_01 >= 420.0) AND (NOT Alm_Shelved[17]) THEN
    Alm_OnDelayTmr_s[17] := Alm_OnDelayTmr_s[17] + dt_s;
    Alm_OffDelayTmr_s[17] := 0.0;
    IF Alm_OnDelayTmr_s[17] >= 0.40 THEN
        IF NOT Alm_Active[17] THEN Alm_Acked[17] := FALSE; END_IF;
        Alm_Active[17] := TRUE;
        Alm_Latched[17] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_01 <= 395.0) OR Alm_Shelved[17] THEN
    Alm_OffDelayTmr_s[17] := Alm_OffDelayTmr_s[17] + dt_s;
    Alm_OnDelayTmr_s[17] := 0.0;
    IF Alm_OffDelayTmr_s[17] >= 1.50 THEN Alm_Active[17] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[17] := MAX(0.0, Alm_OnDelayTmr_s[17] - dt_s);
END_IF;
IF Alm_Active[17] AND (NOT Alm_Acked[17]) THEN
    Alm_UnackTmr_s[17] := Alm_UnackTmr_s[17] + dt_s;
    IF Alm_UnackTmr_s[17] >= 60.0 THEN Alm_Escalated[17] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[17] := 0.0;
END_IF;

(* ISA-18.2 Channel 18 (Priority 3): Extruder 02 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[18] THEN
    Alm_ShelveTmr_s[18] := MAX(0.0, Alm_ShelveTmr_s[18] - dt_s);
    IF Alm_ShelveTmr_s[18] <= 0.0 THEN Alm_Shelved[18] := FALSE; END_IF;
END_IF;
IF (Ext_MeltPress_FB_02 >= 420.0) AND (NOT Alm_Shelved[18]) THEN
    Alm_OnDelayTmr_s[18] := Alm_OnDelayTmr_s[18] + dt_s;
    Alm_OffDelayTmr_s[18] := 0.0;
    IF Alm_OnDelayTmr_s[18] >= 0.40 THEN
        IF NOT Alm_Active[18] THEN Alm_Acked[18] := FALSE; END_IF;
        Alm_Active[18] := TRUE;
        Alm_Latched[18] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_02 <= 395.0) OR Alm_Shelved[18] THEN
    Alm_OffDelayTmr_s[18] := Alm_OffDelayTmr_s[18] + dt_s;
    Alm_OnDelayTmr_s[18] := 0.0;
    IF Alm_OffDelayTmr_s[18] >= 1.50 THEN Alm_Active[18] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[18] := MAX(0.0, Alm_OnDelayTmr_s[18] - dt_s);
END_IF;
IF Alm_Active[18] AND (NOT Alm_Acked[18]) THEN
    Alm_UnackTmr_s[18] := Alm_UnackTmr_s[18] + dt_s;
    IF Alm_UnackTmr_s[18] >= 60.0 THEN Alm_Escalated[18] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[18] := 0.0;
END_IF;

(* ISA-18.2 Channel 19 (Priority 3): Extruder 03 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[19] THEN
    Alm_ShelveTmr_s[19] := MAX(0.0, Alm_ShelveTmr_s[19] - dt_s);
    IF Alm_ShelveTmr_s[19] <= 0.0 THEN Alm_Shelved[19] := FALSE; END_IF;
END_IF;
IF (Ext_MeltPress_FB_03 >= 420.0) AND (NOT Alm_Shelved[19]) THEN
    Alm_OnDelayTmr_s[19] := Alm_OnDelayTmr_s[19] + dt_s;
    Alm_OffDelayTmr_s[19] := 0.0;
    IF Alm_OnDelayTmr_s[19] >= 0.40 THEN
        IF NOT Alm_Active[19] THEN Alm_Acked[19] := FALSE; END_IF;
        Alm_Active[19] := TRUE;
        Alm_Latched[19] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_03 <= 395.0) OR Alm_Shelved[19] THEN
    Alm_OffDelayTmr_s[19] := Alm_OffDelayTmr_s[19] + dt_s;
    Alm_OnDelayTmr_s[19] := 0.0;
    IF Alm_OffDelayTmr_s[19] >= 1.50 THEN Alm_Active[19] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[19] := MAX(0.0, Alm_OnDelayTmr_s[19] - dt_s);
END_IF;
IF Alm_Active[19] AND (NOT Alm_Acked[19]) THEN
    Alm_UnackTmr_s[19] := Alm_UnackTmr_s[19] + dt_s;
    IF Alm_UnackTmr_s[19] >= 60.0 THEN Alm_Escalated[19] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[19] := 0.0;
END_IF;

(* ISA-18.2 Channel 20 (Priority 3): Extruder 04 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[20] THEN
    Alm_ShelveTmr_s[20] := MAX(0.0, Alm_ShelveTmr_s[20] - dt_s);
    IF Alm_ShelveTmr_s[20] <= 0.0 THEN Alm_Shelved[20] := FALSE; END_IF;
END_IF;
IF (Ext_MeltPress_FB_04 >= 420.0) AND (NOT Alm_Shelved[20]) THEN
    Alm_OnDelayTmr_s[20] := Alm_OnDelayTmr_s[20] + dt_s;
    Alm_OffDelayTmr_s[20] := 0.0;
    IF Alm_OnDelayTmr_s[20] >= 0.40 THEN
        IF NOT Alm_Active[20] THEN Alm_Acked[20] := FALSE; END_IF;
        Alm_Active[20] := TRUE;
        Alm_Latched[20] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_04 <= 395.0) OR Alm_Shelved[20] THEN
    Alm_OffDelayTmr_s[20] := Alm_OffDelayTmr_s[20] + dt_s;
    Alm_OnDelayTmr_s[20] := 0.0;
    IF Alm_OffDelayTmr_s[20] >= 1.50 THEN Alm_Active[20] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[20] := MAX(0.0, Alm_OnDelayTmr_s[20] - dt_s);
END_IF;
IF Alm_Active[20] AND (NOT Alm_Acked[20]) THEN
    Alm_UnackTmr_s[20] := Alm_UnackTmr_s[20] + dt_s;
    IF Alm_UnackTmr_s[20] >= 60.0 THEN Alm_Escalated[20] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[20] := 0.0;
END_IF;

(* ISA-18.2 Channel 21 (Priority 3): Extruder 05 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[21] THEN
    Alm_ShelveTmr_s[21] := MAX(0.0, Alm_ShelveTmr_s[21] - dt_s);
    IF Alm_ShelveTmr_s[21] <= 0.0 THEN Alm_Shelved[21] := FALSE; END_IF;
END_IF;
IF (Ext_MeltPress_FB_05 >= 420.0) AND (NOT Alm_Shelved[21]) THEN
    Alm_OnDelayTmr_s[21] := Alm_OnDelayTmr_s[21] + dt_s;
    Alm_OffDelayTmr_s[21] := 0.0;
    IF Alm_OnDelayTmr_s[21] >= 0.40 THEN
        IF NOT Alm_Active[21] THEN Alm_Acked[21] := FALSE; END_IF;
        Alm_Active[21] := TRUE;
        Alm_Latched[21] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_05 <= 395.0) OR Alm_Shelved[21] THEN
    Alm_OffDelayTmr_s[21] := Alm_OffDelayTmr_s[21] + dt_s;
    Alm_OnDelayTmr_s[21] := 0.0;
    IF Alm_OffDelayTmr_s[21] >= 1.50 THEN Alm_Active[21] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[21] := MAX(0.0, Alm_OnDelayTmr_s[21] - dt_s);
END_IF;
IF Alm_Active[21] AND (NOT Alm_Acked[21]) THEN
    Alm_UnackTmr_s[21] := Alm_UnackTmr_s[21] + dt_s;
    IF Alm_UnackTmr_s[21] >= 60.0 THEN Alm_Escalated[21] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[21] := 0.0;
END_IF;

(* ISA-18.2 Channel 22 (Priority 4): Extruder 06 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[22] THEN
    Alm_ShelveTmr_s[22] := MAX(0.0, Alm_ShelveTmr_s[22] - dt_s);
    IF Alm_ShelveTmr_s[22] <= 0.0 THEN Alm_Shelved[22] := FALSE; END_IF;
END_IF;
IF (Ext_MeltPress_FB_06 >= 420.0) AND (NOT Alm_Shelved[22]) THEN
    Alm_OnDelayTmr_s[22] := Alm_OnDelayTmr_s[22] + dt_s;
    Alm_OffDelayTmr_s[22] := 0.0;
    IF Alm_OnDelayTmr_s[22] >= 0.40 THEN
        IF NOT Alm_Active[22] THEN Alm_Acked[22] := FALSE; END_IF;
        Alm_Active[22] := TRUE;
        Alm_Latched[22] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_06 <= 395.0) OR Alm_Shelved[22] THEN
    Alm_OffDelayTmr_s[22] := Alm_OffDelayTmr_s[22] + dt_s;
    Alm_OnDelayTmr_s[22] := 0.0;
    IF Alm_OffDelayTmr_s[22] >= 1.50 THEN Alm_Active[22] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[22] := MAX(0.0, Alm_OnDelayTmr_s[22] - dt_s);
END_IF;
IF Alm_Active[22] AND (NOT Alm_Acked[22]) THEN
    Alm_UnackTmr_s[22] := Alm_UnackTmr_s[22] + dt_s;
    IF Alm_UnackTmr_s[22] >= 60.0 THEN Alm_Escalated[22] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[22] := 0.0;
END_IF;

(* ISA-18.2 Channel 23 (Priority 3): Extruder 07 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[23] THEN
    Alm_ShelveTmr_s[23] := MAX(0.0, Alm_ShelveTmr_s[23] - dt_s);
    IF Alm_ShelveTmr_s[23] <= 0.0 THEN Alm_Shelved[23] := FALSE; END_IF;
END_IF;
IF (Ext_MeltPress_FB_07 >= 420.0) AND (NOT Alm_Shelved[23]) THEN
    Alm_OnDelayTmr_s[23] := Alm_OnDelayTmr_s[23] + dt_s;
    Alm_OffDelayTmr_s[23] := 0.0;
    IF Alm_OnDelayTmr_s[23] >= 0.40 THEN
        IF NOT Alm_Active[23] THEN Alm_Acked[23] := FALSE; END_IF;
        Alm_Active[23] := TRUE;
        Alm_Latched[23] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_07 <= 395.0) OR Alm_Shelved[23] THEN
    Alm_OffDelayTmr_s[23] := Alm_OffDelayTmr_s[23] + dt_s;
    Alm_OnDelayTmr_s[23] := 0.0;
    IF Alm_OffDelayTmr_s[23] >= 1.50 THEN Alm_Active[23] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[23] := MAX(0.0, Alm_OnDelayTmr_s[23] - dt_s);
END_IF;
IF Alm_Active[23] AND (NOT Alm_Acked[23]) THEN
    Alm_UnackTmr_s[23] := Alm_UnackTmr_s[23] + dt_s;
    IF Alm_UnackTmr_s[23] >= 60.0 THEN Alm_Escalated[23] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[23] := 0.0;
END_IF;

(* ISA-18.2 Channel 24 (Priority 3): Extruder 08 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[24] THEN
    Alm_ShelveTmr_s[24] := MAX(0.0, Alm_ShelveTmr_s[24] - dt_s);
    IF Alm_ShelveTmr_s[24] <= 0.0 THEN Alm_Shelved[24] := FALSE; END_IF;
END_IF;
IF (Ext_MeltPress_FB_08 >= 420.0) AND (NOT Alm_Shelved[24]) THEN
    Alm_OnDelayTmr_s[24] := Alm_OnDelayTmr_s[24] + dt_s;
    Alm_OffDelayTmr_s[24] := 0.0;
    IF Alm_OnDelayTmr_s[24] >= 0.40 THEN
        IF NOT Alm_Active[24] THEN Alm_Acked[24] := FALSE; END_IF;
        Alm_Active[24] := TRUE;
        Alm_Latched[24] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_08 <= 395.0) OR Alm_Shelved[24] THEN
    Alm_OffDelayTmr_s[24] := Alm_OffDelayTmr_s[24] + dt_s;
    Alm_OnDelayTmr_s[24] := 0.0;
    IF Alm_OffDelayTmr_s[24] >= 1.50 THEN Alm_Active[24] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[24] := MAX(0.0, Alm_OnDelayTmr_s[24] - dt_s);
END_IF;
IF Alm_Active[24] AND (NOT Alm_Acked[24]) THEN
    Alm_UnackTmr_s[24] := Alm_UnackTmr_s[24] + dt_s;
    IF Alm_UnackTmr_s[24] >= 60.0 THEN Alm_Escalated[24] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[24] := 0.0;
END_IF;

(* ISA-18.2 Channel 25 (Priority 3): Extruder 09 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[25] THEN
    Alm_ShelveTmr_s[25] := MAX(0.0, Alm_ShelveTmr_s[25] - dt_s);
    IF Alm_ShelveTmr_s[25] <= 0.0 THEN Alm_Shelved[25] := FALSE; END_IF;
END_IF;
IF (Ext_MeltPress_FB_09 >= 420.0) AND (NOT Alm_Shelved[25]) THEN
    Alm_OnDelayTmr_s[25] := Alm_OnDelayTmr_s[25] + dt_s;
    Alm_OffDelayTmr_s[25] := 0.0;
    IF Alm_OnDelayTmr_s[25] >= 0.40 THEN
        IF NOT Alm_Active[25] THEN Alm_Acked[25] := FALSE; END_IF;
        Alm_Active[25] := TRUE;
        Alm_Latched[25] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_09 <= 395.0) OR Alm_Shelved[25] THEN
    Alm_OffDelayTmr_s[25] := Alm_OffDelayTmr_s[25] + dt_s;
    Alm_OnDelayTmr_s[25] := 0.0;
    IF Alm_OffDelayTmr_s[25] >= 1.50 THEN Alm_Active[25] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[25] := MAX(0.0, Alm_OnDelayTmr_s[25] - dt_s);
END_IF;
IF Alm_Active[25] AND (NOT Alm_Acked[25]) THEN
    Alm_UnackTmr_s[25] := Alm_UnackTmr_s[25] + dt_s;
    IF Alm_UnackTmr_s[25] >= 60.0 THEN Alm_Escalated[25] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[25] := 0.0;
END_IF;

(* ISA-18.2 Channel 26 (Priority 3): Extruder 10 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[26] THEN
    Alm_ShelveTmr_s[26] := MAX(0.0, Alm_ShelveTmr_s[26] - dt_s);
    IF Alm_ShelveTmr_s[26] <= 0.0 THEN Alm_Shelved[26] := FALSE; END_IF;
END_IF;
IF (Ext_MeltPress_FB_10 >= 420.0) AND (NOT Alm_Shelved[26]) THEN
    Alm_OnDelayTmr_s[26] := Alm_OnDelayTmr_s[26] + dt_s;
    Alm_OffDelayTmr_s[26] := 0.0;
    IF Alm_OnDelayTmr_s[26] >= 0.40 THEN
        IF NOT Alm_Active[26] THEN Alm_Acked[26] := FALSE; END_IF;
        Alm_Active[26] := TRUE;
        Alm_Latched[26] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_10 <= 395.0) OR Alm_Shelved[26] THEN
    Alm_OffDelayTmr_s[26] := Alm_OffDelayTmr_s[26] + dt_s;
    Alm_OnDelayTmr_s[26] := 0.0;
    IF Alm_OffDelayTmr_s[26] >= 1.50 THEN Alm_Active[26] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[26] := MAX(0.0, Alm_OnDelayTmr_s[26] - dt_s);
END_IF;
IF Alm_Active[26] AND (NOT Alm_Acked[26]) THEN
    Alm_UnackTmr_s[26] := Alm_UnackTmr_s[26] + dt_s;
    IF Alm_UnackTmr_s[26] >= 60.0 THEN Alm_Escalated[26] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[26] := 0.0;
END_IF;

(* ISA-18.2 Channel 27 (Priority 3): Extruder 11 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[27] THEN
    Alm_ShelveTmr_s[27] := MAX(0.0, Alm_ShelveTmr_s[27] - dt_s);
    IF Alm_ShelveTmr_s[27] <= 0.0 THEN Alm_Shelved[27] := FALSE; END_IF;
END_IF;
IF (Ext_MeltPress_FB_11 >= 420.0) AND (NOT Alm_Shelved[27]) THEN
    Alm_OnDelayTmr_s[27] := Alm_OnDelayTmr_s[27] + dt_s;
    Alm_OffDelayTmr_s[27] := 0.0;
    IF Alm_OnDelayTmr_s[27] >= 0.40 THEN
        IF NOT Alm_Active[27] THEN Alm_Acked[27] := FALSE; END_IF;
        Alm_Active[27] := TRUE;
        Alm_Latched[27] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_11 <= 395.0) OR Alm_Shelved[27] THEN
    Alm_OffDelayTmr_s[27] := Alm_OffDelayTmr_s[27] + dt_s;
    Alm_OnDelayTmr_s[27] := 0.0;
    IF Alm_OffDelayTmr_s[27] >= 1.50 THEN Alm_Active[27] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[27] := MAX(0.0, Alm_OnDelayTmr_s[27] - dt_s);
END_IF;
IF Alm_Active[27] AND (NOT Alm_Acked[27]) THEN
    Alm_UnackTmr_s[27] := Alm_UnackTmr_s[27] + dt_s;
    IF Alm_UnackTmr_s[27] >= 60.0 THEN Alm_Escalated[27] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[27] := 0.0;
END_IF;

(* ISA-18.2 Channel 28 (Priority 3): Extruder 12 Adapter Pressure High [>420 bar] *)
IF Alm_Shelved[28] THEN
    Alm_ShelveTmr_s[28] := MAX(0.0, Alm_ShelveTmr_s[28] - dt_s);
    IF Alm_ShelveTmr_s[28] <= 0.0 THEN Alm_Shelved[28] := FALSE; END_IF;
END_IF;
IF (Ext_MeltPress_FB_12 >= 420.0) AND (NOT Alm_Shelved[28]) THEN
    Alm_OnDelayTmr_s[28] := Alm_OnDelayTmr_s[28] + dt_s;
    Alm_OffDelayTmr_s[28] := 0.0;
    IF Alm_OnDelayTmr_s[28] >= 0.40 THEN
        IF NOT Alm_Active[28] THEN Alm_Acked[28] := FALSE; END_IF;
        Alm_Active[28] := TRUE;
        Alm_Latched[28] := TRUE;
    END_IF;
ELSIF (Ext_MeltPress_FB_12 <= 395.0) OR Alm_Shelved[28] THEN
    Alm_OffDelayTmr_s[28] := Alm_OffDelayTmr_s[28] + dt_s;
    Alm_OnDelayTmr_s[28] := 0.0;
    IF Alm_OffDelayTmr_s[28] >= 1.50 THEN Alm_Active[28] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[28] := MAX(0.0, Alm_OnDelayTmr_s[28] - dt_s);
END_IF;
IF Alm_Active[28] AND (NOT Alm_Acked[28]) THEN
    Alm_UnackTmr_s[28] := Alm_UnackTmr_s[28] + dt_s;
    IF Alm_UnackTmr_s[28] >= 60.0 THEN Alm_Escalated[28] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[28] := 0.0;
END_IF;

(* ISA-18.2 Channel 29 (Priority 2): Extruder 01 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[29] THEN
    Alm_ShelveTmr_s[29] := MAX(0.0, Alm_ShelveTmr_s[29] - dt_s);
    IF Alm_ShelveTmr_s[29] <= 0.0 THEN Alm_Shelved[29] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_01) AND (ABS(Grav_MassFlow_SP_01 - Grav_MassFlow_FB_01) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_01))) AND (NOT Alm_Shelved[29]) THEN
    Alm_OnDelayTmr_s[29] := Alm_OnDelayTmr_s[29] + dt_s;
    Alm_OffDelayTmr_s[29] := 0.0;
    IF Alm_OnDelayTmr_s[29] >= 2.50 THEN
        IF NOT Alm_Active[29] THEN Alm_Acked[29] := FALSE; END_IF;
        Alm_Active[29] := TRUE;
        Alm_Latched[29] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_01 - Grav_MassFlow_FB_01) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_01)) OR Alm_Shelved[29] THEN
    Alm_OffDelayTmr_s[29] := Alm_OffDelayTmr_s[29] + dt_s;
    Alm_OnDelayTmr_s[29] := 0.0;
    IF Alm_OffDelayTmr_s[29] >= 2.00 THEN Alm_Active[29] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[29] := MAX(0.0, Alm_OnDelayTmr_s[29] - dt_s);
END_IF;
IF Alm_Active[29] AND (NOT Alm_Acked[29]) THEN
    Alm_UnackTmr_s[29] := Alm_UnackTmr_s[29] + dt_s;
    IF Alm_UnackTmr_s[29] >= 60.0 THEN Alm_Escalated[29] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[29] := 0.0;
END_IF;

(* ISA-18.2 Channel 30 (Priority 2): Extruder 02 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[30] THEN
    Alm_ShelveTmr_s[30] := MAX(0.0, Alm_ShelveTmr_s[30] - dt_s);
    IF Alm_ShelveTmr_s[30] <= 0.0 THEN Alm_Shelved[30] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_02) AND (ABS(Grav_MassFlow_SP_02 - Grav_MassFlow_FB_02) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_02))) AND (NOT Alm_Shelved[30]) THEN
    Alm_OnDelayTmr_s[30] := Alm_OnDelayTmr_s[30] + dt_s;
    Alm_OffDelayTmr_s[30] := 0.0;
    IF Alm_OnDelayTmr_s[30] >= 2.50 THEN
        IF NOT Alm_Active[30] THEN Alm_Acked[30] := FALSE; END_IF;
        Alm_Active[30] := TRUE;
        Alm_Latched[30] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_02 - Grav_MassFlow_FB_02) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_02)) OR Alm_Shelved[30] THEN
    Alm_OffDelayTmr_s[30] := Alm_OffDelayTmr_s[30] + dt_s;
    Alm_OnDelayTmr_s[30] := 0.0;
    IF Alm_OffDelayTmr_s[30] >= 2.00 THEN Alm_Active[30] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[30] := MAX(0.0, Alm_OnDelayTmr_s[30] - dt_s);
END_IF;
IF Alm_Active[30] AND (NOT Alm_Acked[30]) THEN
    Alm_UnackTmr_s[30] := Alm_UnackTmr_s[30] + dt_s;
    IF Alm_UnackTmr_s[30] >= 60.0 THEN Alm_Escalated[30] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[30] := 0.0;
END_IF;

(* ISA-18.2 Channel 31 (Priority 2): Extruder 03 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[31] THEN
    Alm_ShelveTmr_s[31] := MAX(0.0, Alm_ShelveTmr_s[31] - dt_s);
    IF Alm_ShelveTmr_s[31] <= 0.0 THEN Alm_Shelved[31] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_03) AND (ABS(Grav_MassFlow_SP_03 - Grav_MassFlow_FB_03) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_03))) AND (NOT Alm_Shelved[31]) THEN
    Alm_OnDelayTmr_s[31] := Alm_OnDelayTmr_s[31] + dt_s;
    Alm_OffDelayTmr_s[31] := 0.0;
    IF Alm_OnDelayTmr_s[31] >= 2.50 THEN
        IF NOT Alm_Active[31] THEN Alm_Acked[31] := FALSE; END_IF;
        Alm_Active[31] := TRUE;
        Alm_Latched[31] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_03 - Grav_MassFlow_FB_03) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_03)) OR Alm_Shelved[31] THEN
    Alm_OffDelayTmr_s[31] := Alm_OffDelayTmr_s[31] + dt_s;
    Alm_OnDelayTmr_s[31] := 0.0;
    IF Alm_OffDelayTmr_s[31] >= 2.00 THEN Alm_Active[31] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[31] := MAX(0.0, Alm_OnDelayTmr_s[31] - dt_s);
END_IF;
IF Alm_Active[31] AND (NOT Alm_Acked[31]) THEN
    Alm_UnackTmr_s[31] := Alm_UnackTmr_s[31] + dt_s;
    IF Alm_UnackTmr_s[31] >= 60.0 THEN Alm_Escalated[31] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[31] := 0.0;
END_IF;

(* ISA-18.2 Channel 32 (Priority 3): Extruder 04 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[32] THEN
    Alm_ShelveTmr_s[32] := MAX(0.0, Alm_ShelveTmr_s[32] - dt_s);
    IF Alm_ShelveTmr_s[32] <= 0.0 THEN Alm_Shelved[32] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_04) AND (ABS(Grav_MassFlow_SP_04 - Grav_MassFlow_FB_04) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_04))) AND (NOT Alm_Shelved[32]) THEN
    Alm_OnDelayTmr_s[32] := Alm_OnDelayTmr_s[32] + dt_s;
    Alm_OffDelayTmr_s[32] := 0.0;
    IF Alm_OnDelayTmr_s[32] >= 2.50 THEN
        IF NOT Alm_Active[32] THEN Alm_Acked[32] := FALSE; END_IF;
        Alm_Active[32] := TRUE;
        Alm_Latched[32] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_04 - Grav_MassFlow_FB_04) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_04)) OR Alm_Shelved[32] THEN
    Alm_OffDelayTmr_s[32] := Alm_OffDelayTmr_s[32] + dt_s;
    Alm_OnDelayTmr_s[32] := 0.0;
    IF Alm_OffDelayTmr_s[32] >= 2.00 THEN Alm_Active[32] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[32] := MAX(0.0, Alm_OnDelayTmr_s[32] - dt_s);
END_IF;
IF Alm_Active[32] AND (NOT Alm_Acked[32]) THEN
    Alm_UnackTmr_s[32] := Alm_UnackTmr_s[32] + dt_s;
    IF Alm_UnackTmr_s[32] >= 60.0 THEN Alm_Escalated[32] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[32] := 0.0;
END_IF;

(* ISA-18.2 Channel 33 (Priority 2): Extruder 05 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[33] THEN
    Alm_ShelveTmr_s[33] := MAX(0.0, Alm_ShelveTmr_s[33] - dt_s);
    IF Alm_ShelveTmr_s[33] <= 0.0 THEN Alm_Shelved[33] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_05) AND (ABS(Grav_MassFlow_SP_05 - Grav_MassFlow_FB_05) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_05))) AND (NOT Alm_Shelved[33]) THEN
    Alm_OnDelayTmr_s[33] := Alm_OnDelayTmr_s[33] + dt_s;
    Alm_OffDelayTmr_s[33] := 0.0;
    IF Alm_OnDelayTmr_s[33] >= 2.50 THEN
        IF NOT Alm_Active[33] THEN Alm_Acked[33] := FALSE; END_IF;
        Alm_Active[33] := TRUE;
        Alm_Latched[33] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_05 - Grav_MassFlow_FB_05) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_05)) OR Alm_Shelved[33] THEN
    Alm_OffDelayTmr_s[33] := Alm_OffDelayTmr_s[33] + dt_s;
    Alm_OnDelayTmr_s[33] := 0.0;
    IF Alm_OffDelayTmr_s[33] >= 2.00 THEN Alm_Active[33] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[33] := MAX(0.0, Alm_OnDelayTmr_s[33] - dt_s);
END_IF;
IF Alm_Active[33] AND (NOT Alm_Acked[33]) THEN
    Alm_UnackTmr_s[33] := Alm_UnackTmr_s[33] + dt_s;
    IF Alm_UnackTmr_s[33] >= 60.0 THEN Alm_Escalated[33] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[33] := 0.0;
END_IF;

(* ISA-18.2 Channel 34 (Priority 3): Extruder 06 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[34] THEN
    Alm_ShelveTmr_s[34] := MAX(0.0, Alm_ShelveTmr_s[34] - dt_s);
    IF Alm_ShelveTmr_s[34] <= 0.0 THEN Alm_Shelved[34] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_06) AND (ABS(Grav_MassFlow_SP_06 - Grav_MassFlow_FB_06) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_06))) AND (NOT Alm_Shelved[34]) THEN
    Alm_OnDelayTmr_s[34] := Alm_OnDelayTmr_s[34] + dt_s;
    Alm_OffDelayTmr_s[34] := 0.0;
    IF Alm_OnDelayTmr_s[34] >= 2.50 THEN
        IF NOT Alm_Active[34] THEN Alm_Acked[34] := FALSE; END_IF;
        Alm_Active[34] := TRUE;
        Alm_Latched[34] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_06 - Grav_MassFlow_FB_06) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_06)) OR Alm_Shelved[34] THEN
    Alm_OffDelayTmr_s[34] := Alm_OffDelayTmr_s[34] + dt_s;
    Alm_OnDelayTmr_s[34] := 0.0;
    IF Alm_OffDelayTmr_s[34] >= 2.00 THEN Alm_Active[34] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[34] := MAX(0.0, Alm_OnDelayTmr_s[34] - dt_s);
END_IF;
IF Alm_Active[34] AND (NOT Alm_Acked[34]) THEN
    Alm_UnackTmr_s[34] := Alm_UnackTmr_s[34] + dt_s;
    IF Alm_UnackTmr_s[34] >= 60.0 THEN Alm_Escalated[34] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[34] := 0.0;
END_IF;

(* ISA-18.2 Channel 35 (Priority 3): Extruder 07 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[35] THEN
    Alm_ShelveTmr_s[35] := MAX(0.0, Alm_ShelveTmr_s[35] - dt_s);
    IF Alm_ShelveTmr_s[35] <= 0.0 THEN Alm_Shelved[35] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_07) AND (ABS(Grav_MassFlow_SP_07 - Grav_MassFlow_FB_07) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_07))) AND (NOT Alm_Shelved[35]) THEN
    Alm_OnDelayTmr_s[35] := Alm_OnDelayTmr_s[35] + dt_s;
    Alm_OffDelayTmr_s[35] := 0.0;
    IF Alm_OnDelayTmr_s[35] >= 2.50 THEN
        IF NOT Alm_Active[35] THEN Alm_Acked[35] := FALSE; END_IF;
        Alm_Active[35] := TRUE;
        Alm_Latched[35] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_07 - Grav_MassFlow_FB_07) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_07)) OR Alm_Shelved[35] THEN
    Alm_OffDelayTmr_s[35] := Alm_OffDelayTmr_s[35] + dt_s;
    Alm_OnDelayTmr_s[35] := 0.0;
    IF Alm_OffDelayTmr_s[35] >= 2.00 THEN Alm_Active[35] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[35] := MAX(0.0, Alm_OnDelayTmr_s[35] - dt_s);
END_IF;
IF Alm_Active[35] AND (NOT Alm_Acked[35]) THEN
    Alm_UnackTmr_s[35] := Alm_UnackTmr_s[35] + dt_s;
    IF Alm_UnackTmr_s[35] >= 60.0 THEN Alm_Escalated[35] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[35] := 0.0;
END_IF;

(* ISA-18.2 Channel 36 (Priority 2): Extruder 08 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[36] THEN
    Alm_ShelveTmr_s[36] := MAX(0.0, Alm_ShelveTmr_s[36] - dt_s);
    IF Alm_ShelveTmr_s[36] <= 0.0 THEN Alm_Shelved[36] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_08) AND (ABS(Grav_MassFlow_SP_08 - Grav_MassFlow_FB_08) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_08))) AND (NOT Alm_Shelved[36]) THEN
    Alm_OnDelayTmr_s[36] := Alm_OnDelayTmr_s[36] + dt_s;
    Alm_OffDelayTmr_s[36] := 0.0;
    IF Alm_OnDelayTmr_s[36] >= 2.50 THEN
        IF NOT Alm_Active[36] THEN Alm_Acked[36] := FALSE; END_IF;
        Alm_Active[36] := TRUE;
        Alm_Latched[36] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_08 - Grav_MassFlow_FB_08) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_08)) OR Alm_Shelved[36] THEN
    Alm_OffDelayTmr_s[36] := Alm_OffDelayTmr_s[36] + dt_s;
    Alm_OnDelayTmr_s[36] := 0.0;
    IF Alm_OffDelayTmr_s[36] >= 2.00 THEN Alm_Active[36] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[36] := MAX(0.0, Alm_OnDelayTmr_s[36] - dt_s);
END_IF;
IF Alm_Active[36] AND (NOT Alm_Acked[36]) THEN
    Alm_UnackTmr_s[36] := Alm_UnackTmr_s[36] + dt_s;
    IF Alm_UnackTmr_s[36] >= 60.0 THEN Alm_Escalated[36] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[36] := 0.0;
END_IF;

(* ISA-18.2 Channel 37 (Priority 3): Extruder 09 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[37] THEN
    Alm_ShelveTmr_s[37] := MAX(0.0, Alm_ShelveTmr_s[37] - dt_s);
    IF Alm_ShelveTmr_s[37] <= 0.0 THEN Alm_Shelved[37] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_09) AND (ABS(Grav_MassFlow_SP_09 - Grav_MassFlow_FB_09) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_09))) AND (NOT Alm_Shelved[37]) THEN
    Alm_OnDelayTmr_s[37] := Alm_OnDelayTmr_s[37] + dt_s;
    Alm_OffDelayTmr_s[37] := 0.0;
    IF Alm_OnDelayTmr_s[37] >= 2.50 THEN
        IF NOT Alm_Active[37] THEN Alm_Acked[37] := FALSE; END_IF;
        Alm_Active[37] := TRUE;
        Alm_Latched[37] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_09 - Grav_MassFlow_FB_09) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_09)) OR Alm_Shelved[37] THEN
    Alm_OffDelayTmr_s[37] := Alm_OffDelayTmr_s[37] + dt_s;
    Alm_OnDelayTmr_s[37] := 0.0;
    IF Alm_OffDelayTmr_s[37] >= 2.00 THEN Alm_Active[37] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[37] := MAX(0.0, Alm_OnDelayTmr_s[37] - dt_s);
END_IF;
IF Alm_Active[37] AND (NOT Alm_Acked[37]) THEN
    Alm_UnackTmr_s[37] := Alm_UnackTmr_s[37] + dt_s;
    IF Alm_UnackTmr_s[37] >= 60.0 THEN Alm_Escalated[37] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[37] := 0.0;
END_IF;

(* ISA-18.2 Channel 38 (Priority 2): Extruder 10 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[38] THEN
    Alm_ShelveTmr_s[38] := MAX(0.0, Alm_ShelveTmr_s[38] - dt_s);
    IF Alm_ShelveTmr_s[38] <= 0.0 THEN Alm_Shelved[38] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_10) AND (ABS(Grav_MassFlow_SP_10 - Grav_MassFlow_FB_10) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_10))) AND (NOT Alm_Shelved[38]) THEN
    Alm_OnDelayTmr_s[38] := Alm_OnDelayTmr_s[38] + dt_s;
    Alm_OffDelayTmr_s[38] := 0.0;
    IF Alm_OnDelayTmr_s[38] >= 2.50 THEN
        IF NOT Alm_Active[38] THEN Alm_Acked[38] := FALSE; END_IF;
        Alm_Active[38] := TRUE;
        Alm_Latched[38] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_10 - Grav_MassFlow_FB_10) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_10)) OR Alm_Shelved[38] THEN
    Alm_OffDelayTmr_s[38] := Alm_OffDelayTmr_s[38] + dt_s;
    Alm_OnDelayTmr_s[38] := 0.0;
    IF Alm_OffDelayTmr_s[38] >= 2.00 THEN Alm_Active[38] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[38] := MAX(0.0, Alm_OnDelayTmr_s[38] - dt_s);
END_IF;
IF Alm_Active[38] AND (NOT Alm_Acked[38]) THEN
    Alm_UnackTmr_s[38] := Alm_UnackTmr_s[38] + dt_s;
    IF Alm_UnackTmr_s[38] >= 60.0 THEN Alm_Escalated[38] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[38] := 0.0;
END_IF;

(* ISA-18.2 Channel 39 (Priority 2): Extruder 11 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[39] THEN
    Alm_ShelveTmr_s[39] := MAX(0.0, Alm_ShelveTmr_s[39] - dt_s);
    IF Alm_ShelveTmr_s[39] <= 0.0 THEN Alm_Shelved[39] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_11) AND (ABS(Grav_MassFlow_SP_11 - Grav_MassFlow_FB_11) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_11))) AND (NOT Alm_Shelved[39]) THEN
    Alm_OnDelayTmr_s[39] := Alm_OnDelayTmr_s[39] + dt_s;
    Alm_OffDelayTmr_s[39] := 0.0;
    IF Alm_OnDelayTmr_s[39] >= 2.50 THEN
        IF NOT Alm_Active[39] THEN Alm_Acked[39] := FALSE; END_IF;
        Alm_Active[39] := TRUE;
        Alm_Latched[39] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_11 - Grav_MassFlow_FB_11) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_11)) OR Alm_Shelved[39] THEN
    Alm_OffDelayTmr_s[39] := Alm_OffDelayTmr_s[39] + dt_s;
    Alm_OnDelayTmr_s[39] := 0.0;
    IF Alm_OffDelayTmr_s[39] >= 2.00 THEN Alm_Active[39] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[39] := MAX(0.0, Alm_OnDelayTmr_s[39] - dt_s);
END_IF;
IF Alm_Active[39] AND (NOT Alm_Acked[39]) THEN
    Alm_UnackTmr_s[39] := Alm_UnackTmr_s[39] + dt_s;
    IF Alm_UnackTmr_s[39] >= 60.0 THEN Alm_Escalated[39] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[39] := 0.0;
END_IF;

(* ISA-18.2 Channel 40 (Priority 2): Extruder 12 Gravimetric LIW Flow Deviation [>6%] *)
IF Alm_Shelved[40] THEN
    Alm_ShelveTmr_s[40] := MAX(0.0, Alm_ShelveTmr_s[40] - dt_s);
    IF Alm_ShelveTmr_s[40] <= 0.0 THEN Alm_Shelved[40] := FALSE; END_IF;
END_IF;
IF ((PackML_State = 6) AND (NOT Grav_RefillActive_12) AND (ABS(Grav_MassFlow_SP_12 - Grav_MassFlow_FB_12) >= MAX(1.5, 0.06 * Grav_MassFlow_SP_12))) AND (NOT Alm_Shelved[40]) THEN
    Alm_OnDelayTmr_s[40] := Alm_OnDelayTmr_s[40] + dt_s;
    Alm_OffDelayTmr_s[40] := 0.0;
    IF Alm_OnDelayTmr_s[40] >= 2.50 THEN
        IF NOT Alm_Active[40] THEN Alm_Acked[40] := FALSE; END_IF;
        Alm_Active[40] := TRUE;
        Alm_Latched[40] := TRUE;
    END_IF;
ELSIF (ABS(Grav_MassFlow_SP_12 - Grav_MassFlow_FB_12) <= MAX(0.8, 0.03 * Grav_MassFlow_SP_12)) OR Alm_Shelved[40] THEN
    Alm_OffDelayTmr_s[40] := Alm_OffDelayTmr_s[40] + dt_s;
    Alm_OnDelayTmr_s[40] := 0.0;
    IF Alm_OffDelayTmr_s[40] >= 2.00 THEN Alm_Active[40] := FALSE; END_IF;
ELSE
    Alm_OnDelayTmr_s[40] := MAX(0.0, Alm_OnDelayTmr_s[40] - dt_s);
END_IF;
IF Alm_Active[40] AND (NOT Alm_Acked[40]) THEN
    Alm_UnackTmr_s[40] := Alm_UnackTmr_s[40] + dt_s;
    IF Alm_UnackTmr_s[40] >= 60.0 THEN Alm_Escalated[40] := TRUE; END_IF;
ELSE
    Alm_UnackTmr_s[40] := 0.0;
END_IF;

(* Count Active Alarms & Determine Highest Priority *)
ISA18_ActiveAlarmCount := 0;
ISA18_HighestPriority := 0;
FOR i := 1 TO 40 DO
    IF Alm_Active[i] OR (Alm_Latched[i] AND (NOT Alm_Acked[i])) THEN
        ISA18_ActiveAlarmCount := ISA18_ActiveAlarmCount + 1;
        IF Alm_Escalated[i] THEN
            ISA18_HighestPriority := MAX(ISA18_HighestPriority, 4);
        ELSE
            ISA18_HighestPriority := MAX(ISA18_HighestPriority, Alm_Priority[i]);
        END_IF;
    END_IF;
END_FOR;

(* =================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS            *)
(* =================================================================================================== *)
(* Discrepancy Evaluation for 5 Dual-Channel Safety Functions (50 ms max discrepancy window) *)
IF SIF_EStop_ChA <> SIF_EStop_ChB THEN
    SIS_EStop_DiscrepTmr_s := SIS_EStop_DiscrepTmr_s + dt_s;
    IF SIS_EStop_DiscrepTmr_s >= 0.050 THEN
        SIS_DiscrFault_Latched := TRUE;
        SIS_Latch_Discrepancy := TRUE;
    END_IF;
ELSE
    SIS_EStop_DiscrepTmr_s := 0.0;
END_IF;

IF SIF_DieOverPress_ChA <> SIF_DieOverPress_ChB THEN
    SIS_DiePress_DiscrepTmr_s := SIS_DiePress_DiscrepTmr_s + dt_s;
    IF SIS_DiePress_DiscrepTmr_s >= 0.050 THEN
        SIS_DiscrFault_Latched := TRUE;
        SIS_Latch_Discrepancy := TRUE;
    END_IF;
ELSE
    SIS_DiePress_DiscrepTmr_s := 0.0;
END_IF;

IF SIF_NipGuardDoor_ChA <> SIF_NipGuardDoor_ChB THEN
    SIS_NipDoor_DiscrepTmr_s := SIS_NipDoor_DiscrepTmr_s + dt_s;
    IF SIS_NipDoor_DiscrepTmr_s >= 0.050 THEN
        SIS_DiscrFault_Latched := TRUE;
        SIS_Latch_Discrepancy := TRUE;
    END_IF;
ELSE
    SIS_NipDoor_DiscrepTmr_s := 0.0;
END_IF;

IF SIF_ThermalRunaway_ChA <> SIF_ThermalRunaway_ChB THEN
    SIS_ThermRun_DiscrepTmr_s := SIS_ThermRun_DiscrepTmr_s + dt_s;
    IF SIS_ThermRun_DiscrepTmr_s >= 0.050 THEN
        SIS_DiscrFault_Latched := TRUE;
        SIS_Latch_Discrepancy := TRUE;
    END_IF;
ELSE
    SIS_ThermRun_DiscrepTmr_s := 0.0;
END_IF;

IF SIF_TurningBarP_ChA <> SIF_TurningBarP_ChB THEN
    SIS_TurningBar_DiscrepTmr_s := SIS_TurningBar_DiscrepTmr_s + dt_s;
    IF SIS_TurningBar_DiscrepTmr_s >= 0.050 THEN
        SIS_DiscrFault_Latched := TRUE;
        SIS_Latch_Discrepancy := TRUE;
    END_IF;
ELSE
    SIS_TurningBar_DiscrepTmr_s := 0.0;
END_IF;

(* Evaluate SIF Trip Conditions *)
IF (NOT SIF_EStop_ChA) OR (NOT SIF_EStop_ChB) THEN SIS_Latch_EStop := TRUE; END_IF;
IF (NOT SIF_DieOverPress_ChA) OR (NOT SIF_DieOverPress_ChB) THEN SIS_Latch_DieOverPress := TRUE; END_IF;
IF (NOT SIF_NipGuardDoor_ChA) OR (NOT SIF_NipGuardDoor_ChB) THEN SIS_Latch_NipGuard := TRUE; END_IF;
IF (NOT SIF_ThermalRunaway_ChA) OR (NOT SIF_ThermalRunaway_ChB) THEN SIS_Latch_ThermRunaway := TRUE; END_IF;
IF (NOT SIF_TurningBarP_ChA) OR (NOT SIF_TurningBarP_ChB) THEN SIS_Latch_TurningBar := TRUE; END_IF;

(* External Device Monitoring (EDM) Validation *)
IF (NOT SIS_TrippedLatched) AND ((NOT SIF_EDM_DriveSTO_FB) OR (NOT SIF_EDM_HeaterCont_FB)) THEN
    SIS_EDM_FaultTmr_s := SIS_EDM_FaultTmr_s + dt_s;
    IF SIS_EDM_FaultTmr_s >= 0.200 THEN SIS_Latch_EDMFault := TRUE; END_IF;
ELSE
    SIS_EDM_FaultTmr_s := 0.0;
END_IF;

(* Master Safety Shutdown Evaluation *)
IF SIS_Latch_EStop OR SIS_Latch_DieOverPress OR SIS_Latch_NipGuard OR SIS_Latch_ThermRunaway OR SIS_Latch_TurningBar OR SIS_Latch_Discrepancy OR SIS_Latch_EDMFault THEN
    SIS_TrippedLatched := TRUE;
    SIS_ResetRequired := TRUE;
END_IF;

(* Monitored Safety Reset Rising-Edge Handler *)
SIF_SafetyReset_RE := SIF_SafetyReset_PB AND (NOT SIF_SafetyReset_M);
SIF_SafetyReset_M := SIF_SafetyReset_PB;
IF SIF_SafetyReset_RE AND SIF_EStop_ChA AND SIF_EStop_ChB AND SIF_DieOverPress_ChA AND SIF_DieOverPress_ChB AND
    SIF_NipGuardDoor_ChA AND SIF_NipGuardDoor_ChB AND SIF_ThermalRunaway_ChA AND SIF_ThermalRunaway_ChB AND
    SIF_TurningBarP_ChA AND SIF_TurningBarP_ChB AND (NOT SIS_DiscrFault_Latched) THEN
    SIS_Latch_EStop := FALSE;
    SIS_Latch_DieOverPress := FALSE;
    SIS_Latch_NipGuard := FALSE;
    SIS_Latch_ThermRunaway := FALSE;
    SIS_Latch_TurningBar := FALSE;
    SIS_Latch_Discrepancy := FALSE;
    SIS_Latch_EDMFault := FALSE;
    SIS_TrippedLatched := FALSE;
    SIS_ResetRequired := FALSE;
END_IF;

SIS_SafeStop_Active := SIS_TrippedLatched;
SIS_DriveSTO_En := NOT SIS_TrippedLatched;
SIS_HeaterContactor_En := NOT SIS_TrippedLatched;

(* Build 32-Bit Bit-Packed SIS Trip Reason Code *)
SIS_TripReasonCode := 16#00000000;
IF SIS_Latch_EStop THEN SIS_TripReasonCode := SIS_TripReasonCode OR 16#00000001; END_IF;
IF SIS_Latch_DieOverPress THEN SIS_TripReasonCode := SIS_TripReasonCode OR 16#00000002; END_IF;
IF SIS_Latch_NipGuard THEN SIS_TripReasonCode := SIS_TripReasonCode OR 16#00000004; END_IF;
IF SIS_Latch_ThermRunaway THEN SIS_TripReasonCode := SIS_TripReasonCode OR 16#00000008; END_IF;
IF SIS_Latch_TurningBar THEN SIS_TripReasonCode := SIS_TripReasonCode OR 16#00000010; END_IF;
IF SIS_Latch_Discrepancy THEN SIS_TripReasonCode := SIS_TripReasonCode OR 16#00000020; END_IF;
IF SIS_Latch_EDMFault THEN SIS_TripReasonCode := SIS_TripReasonCode OR 16#00000040; END_IF;

(* =================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ROLLING 50-ROLL SPC BUFFERS         *)
(* =================================================================================================== *)
(* 7.1 Telemetry Register 1: System Telemetry Word *)
StatWord_System_DW := INT_TO_DWORD(PackML_State) AND 16#0000001F;
StatWord_System_DW := StatWord_System_DW OR SHL(INT_TO_DWORD(PackML_Mode) AND 16#00000003, 5);
IF Line_ReadyForProduction THEN StatWord_System_DW := StatWord_System_DW OR 16#00000080; END_IF;
IF Line_RunningExecute THEN StatWord_System_DW := StatWord_System_DW OR 16#00000100; END_IF;
IF AllZones_SoakReady THEN StatWord_System_DW := StatWord_System_DW OR 16#00000200; END_IF;
IF Cmd_MPC_Enable THEN StatWord_System_DW := StatWord_System_DW OR 16#00000400; END_IF;
IF Cmd_GaugeProfile_Enable THEN StatWord_System_DW := StatWord_System_DW OR 16#00000800; END_IF;
IF Cmd_Oscillation_Enable THEN StatWord_System_DW := StatWord_System_DW OR 16#00001000; END_IF;
IF Cmd_IBC_ClosedLoop_Enable THEN StatWord_System_DW := StatWord_System_DW OR 16#00002000; END_IF;
IF Cmd_TurningBarAir_Enable THEN StatWord_System_DW := StatWord_System_DW OR 16#00004000; END_IF;
IF SIS_SafeStop_Active THEN StatWord_System_DW := StatWord_System_DW OR 16#00008000; END_IF;

(* 7.2 Telemetry Register 2: 12-Extruder & Gravimetric Feeder Health Word *)
StatWord_Extruders_DW := 16#00000000;
IF Ext_DriveReady_01 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 0); END_IF;
IF Grav_RefillActive_01 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 12); END_IF;
IF Ext_DriveReady_02 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 1); END_IF;
IF Grav_RefillActive_02 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 13); END_IF;
IF Ext_DriveReady_03 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 2); END_IF;
IF Grav_RefillActive_03 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 14); END_IF;
IF Ext_DriveReady_04 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 3); END_IF;
IF Grav_RefillActive_04 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 15); END_IF;
IF Ext_DriveReady_05 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 4); END_IF;
IF Grav_RefillActive_05 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 16); END_IF;
IF Ext_DriveReady_06 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 5); END_IF;
IF Grav_RefillActive_06 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 17); END_IF;
IF Ext_DriveReady_07 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 6); END_IF;
IF Grav_RefillActive_07 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 18); END_IF;
IF Ext_DriveReady_08 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 7); END_IF;
IF Grav_RefillActive_08 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 19); END_IF;
IF Ext_DriveReady_09 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 8); END_IF;
IF Grav_RefillActive_09 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 20); END_IF;
IF Ext_DriveReady_10 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 9); END_IF;
IF Grav_RefillActive_10 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 21); END_IF;
IF Ext_DriveReady_11 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 10); END_IF;
IF Grav_RefillActive_11 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 22); END_IF;
IF Ext_DriveReady_12 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 11); END_IF;
IF Grav_RefillActive_12 THEN StatWord_Extruders_DW := StatWord_Extruders_DW OR SHL(DWORD#1, 23); END_IF;

(* 7.3 Telemetry Register 3: IBC Dynamic Airflow & Cage Transceiver Health Word *)
StatWord_IBC_Cage_DW := 16#00000000;
IF IBC_SupplyVFD_Cmd_pct > 5.0 THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR 16#00000001; END_IF;
IF IBC_ExhaustVFD_Cmd_pct > 5.0 THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR 16#00000002; END_IF;
IF AirRing_BlowerVFD_Cmd_pct > 5.0 THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR 16#00000004; END_IF;
IF (IBC_CageSector_FB_01 > 200.0) AND (IBC_CageSector_FB_01 < 3000.0) THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR SHL(DWORD#1, 8); END_IF;
IF (IBC_CageSector_FB_02 > 200.0) AND (IBC_CageSector_FB_02 < 3000.0) THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR SHL(DWORD#1, 9); END_IF;
IF (IBC_CageSector_FB_03 > 200.0) AND (IBC_CageSector_FB_03 < 3000.0) THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR SHL(DWORD#1, 10); END_IF;
IF (IBC_CageSector_FB_04 > 200.0) AND (IBC_CageSector_FB_04 < 3000.0) THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR SHL(DWORD#1, 11); END_IF;
IF (IBC_CageSector_FB_05 > 200.0) AND (IBC_CageSector_FB_05 < 3000.0) THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR SHL(DWORD#1, 12); END_IF;
IF (IBC_CageSector_FB_06 > 200.0) AND (IBC_CageSector_FB_06 < 3000.0) THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR SHL(DWORD#1, 13); END_IF;
IF (IBC_CageSector_FB_07 > 200.0) AND (IBC_CageSector_FB_07 < 3000.0) THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR SHL(DWORD#1, 14); END_IF;
IF (IBC_CageSector_FB_08 > 200.0) AND (IBC_CageSector_FB_08 < 3000.0) THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR SHL(DWORD#1, 15); END_IF;
IF (IBC_CageSector_FB_09 > 200.0) AND (IBC_CageSector_FB_09 < 3000.0) THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR SHL(DWORD#1, 16); END_IF;
IF (IBC_CageSector_FB_10 > 200.0) AND (IBC_CageSector_FB_10 < 3000.0) THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR SHL(DWORD#1, 17); END_IF;
IF (IBC_CageSector_FB_11 > 200.0) AND (IBC_CageSector_FB_11 < 3000.0) THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR SHL(DWORD#1, 18); END_IF;
IF (IBC_CageSector_FB_12 > 200.0) AND (IBC_CageSector_FB_12 < 3000.0) THEN StatWord_IBC_Cage_DW := StatWord_IBC_Cage_DW OR SHL(DWORD#1, 19); END_IF;

(* 7.4 Telemetry Register 4: 360-Degree Oscillating Haul-Off & Web Tension Status *)
StatWord_HaulOff_DW := 16#00000000;
IF HaulOff_OscDir = 1 THEN StatWord_HaulOff_DW := StatWord_HaulOff_DW OR 16#00000001; END_IF;
IF HaulOff_NipPress_Cmd_bar > 1.0 THEN StatWord_HaulOff_DW := StatWord_HaulOff_DW OR 16#00000002; END_IF;
IF (HaulOff_WebTension_FB_N >= (Target_WebTension_N - 50.0)) AND (HaulOff_WebTension_FB_N <= (Target_WebTension_N + 50.0)) THEN StatWord_HaulOff_DW := StatWord_HaulOff_DW OR 16#00000004; END_IF;
IF TurningBar_AirPress_FB_bar >= 2.0 THEN StatWord_HaulOff_DW := StatWord_HaulOff_DW OR 16#00000008; END_IF;

(* 7.5 Telemetry Register 5: 2oo3 TMR Voting Health & Mode Registers *)
StatWord_TMR_Health_DW := 16#00000000;
StatWord_TMR_Health_DW := StatWord_TMR_Health_DW OR (INT_TO_DWORD(TMR_DiePress_Mode) AND 16#00000007);
StatWord_TMR_Health_DW := StatWord_TMR_Health_DW OR SHL(INT_TO_DWORD(TMR_IBCPress_Mode) AND 16#00000007, 3);
StatWord_TMR_Health_DW := StatWord_TMR_Health_DW OR SHL(INT_TO_DWORD(TMR_LineSpeed_Mode) AND 16#00000007, 6);
StatWord_TMR_Health_DW := StatWord_TMR_Health_DW OR SHL(INT_TO_DWORD(TMR_BubbleDia_Mode) AND 16#00000007, 9);

(* 7.6 Telemetry Register 6 & 7: Bit-Packed Active Alarms Bitfield (1..40) *)
StatWord_Alarms_Active_0_DW := 16#00000000;
StatWord_Alarms_Active_1_DW := 16#00000000;
StatWord_Alarms_Unack_0_DW := 16#00000000;
StatWord_Alarms_Unack_1_DW := 16#00000000;
AlarmWord_Crit_DW := 16#00000000;
AlarmWord_Warn_DW := 16#00000000;
IF Alm_Active[1] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 0); END_IF;
IF Alm_Active[1] AND (NOT Alm_Acked[1]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 0); END_IF;
IF Alm_Active[1] AND (Alm_Priority[1] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 0); END_IF;
IF Alm_Active[2] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 1); END_IF;
IF Alm_Active[2] AND (NOT Alm_Acked[2]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 1); END_IF;
IF Alm_Active[2] AND (Alm_Priority[2] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 1); END_IF;
IF Alm_Active[3] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 2); END_IF;
IF Alm_Active[3] AND (NOT Alm_Acked[3]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 2); END_IF;
IF Alm_Active[3] AND (Alm_Priority[3] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 2); END_IF;
IF Alm_Active[4] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 3); END_IF;
IF Alm_Active[4] AND (NOT Alm_Acked[4]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 3); END_IF;
IF Alm_Active[4] AND (Alm_Priority[4] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 3); END_IF;
IF Alm_Active[5] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 4); END_IF;
IF Alm_Active[5] AND (NOT Alm_Acked[5]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 4); END_IF;
IF Alm_Active[5] AND (Alm_Priority[5] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 4); END_IF;
IF Alm_Active[6] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 5); END_IF;
IF Alm_Active[6] AND (NOT Alm_Acked[6]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 5); END_IF;
IF Alm_Active[6] AND (Alm_Priority[6] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 5); END_IF;
IF Alm_Active[7] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 6); END_IF;
IF Alm_Active[7] AND (NOT Alm_Acked[7]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 6); END_IF;
IF Alm_Active[7] AND (Alm_Priority[7] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 6); END_IF;
IF Alm_Active[8] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 7); END_IF;
IF Alm_Active[8] AND (NOT Alm_Acked[8]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 7); END_IF;
IF Alm_Active[8] AND (Alm_Priority[8] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 7); END_IF;
IF Alm_Active[9] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 8); END_IF;
IF Alm_Active[9] AND (NOT Alm_Acked[9]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 8); END_IF;
IF Alm_Active[9] AND (Alm_Priority[9] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 8); END_IF;
IF Alm_Active[10] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 9); END_IF;
IF Alm_Active[10] AND (NOT Alm_Acked[10]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 9); END_IF;
IF Alm_Active[10] AND (Alm_Priority[10] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 9); END_IF;
IF Alm_Active[11] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 10); END_IF;
IF Alm_Active[11] AND (NOT Alm_Acked[11]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 10); END_IF;
IF Alm_Active[11] AND (Alm_Priority[11] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 10); END_IF;
IF Alm_Active[12] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 11); END_IF;
IF Alm_Active[12] AND (NOT Alm_Acked[12]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 11); END_IF;
IF Alm_Active[12] AND (Alm_Priority[12] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 11); END_IF;
IF Alm_Active[13] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 12); END_IF;
IF Alm_Active[13] AND (NOT Alm_Acked[13]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 12); END_IF;
IF Alm_Active[13] AND (Alm_Priority[13] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 12); END_IF;
IF Alm_Active[14] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 13); END_IF;
IF Alm_Active[14] AND (NOT Alm_Acked[14]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 13); END_IF;
IF Alm_Active[14] AND (Alm_Priority[14] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 13); END_IF;
IF Alm_Active[15] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 14); END_IF;
IF Alm_Active[15] AND (NOT Alm_Acked[15]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 14); END_IF;
IF Alm_Active[15] AND (Alm_Priority[15] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 14); END_IF;
IF Alm_Active[16] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 15); END_IF;
IF Alm_Active[16] AND (NOT Alm_Acked[16]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 15); END_IF;
IF Alm_Active[16] AND (Alm_Priority[16] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 15); END_IF;
IF Alm_Active[17] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 16); END_IF;
IF Alm_Active[17] AND (NOT Alm_Acked[17]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 16); END_IF;
IF Alm_Active[17] AND (Alm_Priority[17] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 16); END_IF;
IF Alm_Active[18] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 17); END_IF;
IF Alm_Active[18] AND (NOT Alm_Acked[18]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 17); END_IF;
IF Alm_Active[18] AND (Alm_Priority[18] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 17); END_IF;
IF Alm_Active[19] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 18); END_IF;
IF Alm_Active[19] AND (NOT Alm_Acked[19]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 18); END_IF;
IF Alm_Active[19] AND (Alm_Priority[19] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 18); END_IF;
IF Alm_Active[20] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 19); END_IF;
IF Alm_Active[20] AND (NOT Alm_Acked[20]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 19); END_IF;
IF Alm_Active[20] AND (Alm_Priority[20] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 19); END_IF;
IF Alm_Active[21] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 20); END_IF;
IF Alm_Active[21] AND (NOT Alm_Acked[21]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 20); END_IF;
IF Alm_Active[21] AND (Alm_Priority[21] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 20); END_IF;
IF Alm_Active[22] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 21); END_IF;
IF Alm_Active[22] AND (NOT Alm_Acked[22]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 21); END_IF;
IF Alm_Active[22] AND (Alm_Priority[22] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 21); END_IF;
IF Alm_Active[23] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 22); END_IF;
IF Alm_Active[23] AND (NOT Alm_Acked[23]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 22); END_IF;
IF Alm_Active[23] AND (Alm_Priority[23] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 22); END_IF;
IF Alm_Active[24] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 23); END_IF;
IF Alm_Active[24] AND (NOT Alm_Acked[24]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 23); END_IF;
IF Alm_Active[24] AND (Alm_Priority[24] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 23); END_IF;
IF Alm_Active[25] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 24); END_IF;
IF Alm_Active[25] AND (NOT Alm_Acked[25]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 24); END_IF;
IF Alm_Active[25] AND (Alm_Priority[25] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 24); END_IF;
IF Alm_Active[26] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 25); END_IF;
IF Alm_Active[26] AND (NOT Alm_Acked[26]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 25); END_IF;
IF Alm_Active[26] AND (Alm_Priority[26] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 25); END_IF;
IF Alm_Active[27] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 26); END_IF;
IF Alm_Active[27] AND (NOT Alm_Acked[27]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 26); END_IF;
IF Alm_Active[27] AND (Alm_Priority[27] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 26); END_IF;
IF Alm_Active[28] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 27); END_IF;
IF Alm_Active[28] AND (NOT Alm_Acked[28]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 27); END_IF;
IF Alm_Active[28] AND (Alm_Priority[28] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 27); END_IF;
IF Alm_Active[29] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 28); END_IF;
IF Alm_Active[29] AND (NOT Alm_Acked[29]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 28); END_IF;
IF Alm_Active[29] AND (Alm_Priority[29] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 28); END_IF;
IF Alm_Active[30] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 29); END_IF;
IF Alm_Active[30] AND (NOT Alm_Acked[30]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 29); END_IF;
IF Alm_Active[30] AND (Alm_Priority[30] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 29); END_IF;
IF Alm_Active[31] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 30); END_IF;
IF Alm_Active[31] AND (NOT Alm_Acked[31]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 30); END_IF;
IF Alm_Active[31] AND (Alm_Priority[31] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 30); END_IF;
IF Alm_Active[32] THEN StatWord_Alarms_Active_0_DW := StatWord_Alarms_Active_0_DW OR SHL(DWORD#1, 31); END_IF;
IF Alm_Active[32] AND (NOT Alm_Acked[32]) THEN StatWord_Alarms_Unack_0_DW := StatWord_Alarms_Unack_0_DW OR SHL(DWORD#1, 31); END_IF;
IF Alm_Active[32] AND (Alm_Priority[32] >= 3) THEN AlarmWord_Crit_DW := AlarmWord_Crit_DW OR SHL(DWORD#1, 31); END_IF;
IF Alm_Active[33] THEN StatWord_Alarms_Active_1_DW := StatWord_Alarms_Active_1_DW OR SHL(DWORD#1, 0); END_IF;
IF Alm_Active[33] AND (NOT Alm_Acked[33]) THEN StatWord_Alarms_Unack_1_DW := StatWord_Alarms_Unack_1_DW OR SHL(DWORD#1, 0); END_IF;
IF Alm_Active[33] AND (Alm_Priority[33] < 3) THEN AlarmWord_Warn_DW := AlarmWord_Warn_DW OR SHL(DWORD#1, 0); END_IF;
IF Alm_Active[34] THEN StatWord_Alarms_Active_1_DW := StatWord_Alarms_Active_1_DW OR SHL(DWORD#1, 1); END_IF;
IF Alm_Active[34] AND (NOT Alm_Acked[34]) THEN StatWord_Alarms_Unack_1_DW := StatWord_Alarms_Unack_1_DW OR SHL(DWORD#1, 1); END_IF;
IF Alm_Active[34] AND (Alm_Priority[34] < 3) THEN AlarmWord_Warn_DW := AlarmWord_Warn_DW OR SHL(DWORD#1, 1); END_IF;
IF Alm_Active[35] THEN StatWord_Alarms_Active_1_DW := StatWord_Alarms_Active_1_DW OR SHL(DWORD#1, 2); END_IF;
IF Alm_Active[35] AND (NOT Alm_Acked[35]) THEN StatWord_Alarms_Unack_1_DW := StatWord_Alarms_Unack_1_DW OR SHL(DWORD#1, 2); END_IF;
IF Alm_Active[35] AND (Alm_Priority[35] < 3) THEN AlarmWord_Warn_DW := AlarmWord_Warn_DW OR SHL(DWORD#1, 2); END_IF;
IF Alm_Active[36] THEN StatWord_Alarms_Active_1_DW := StatWord_Alarms_Active_1_DW OR SHL(DWORD#1, 3); END_IF;
IF Alm_Active[36] AND (NOT Alm_Acked[36]) THEN StatWord_Alarms_Unack_1_DW := StatWord_Alarms_Unack_1_DW OR SHL(DWORD#1, 3); END_IF;
IF Alm_Active[36] AND (Alm_Priority[36] < 3) THEN AlarmWord_Warn_DW := AlarmWord_Warn_DW OR SHL(DWORD#1, 3); END_IF;
IF Alm_Active[37] THEN StatWord_Alarms_Active_1_DW := StatWord_Alarms_Active_1_DW OR SHL(DWORD#1, 4); END_IF;
IF Alm_Active[37] AND (NOT Alm_Acked[37]) THEN StatWord_Alarms_Unack_1_DW := StatWord_Alarms_Unack_1_DW OR SHL(DWORD#1, 4); END_IF;
IF Alm_Active[37] AND (Alm_Priority[37] < 3) THEN AlarmWord_Warn_DW := AlarmWord_Warn_DW OR SHL(DWORD#1, 4); END_IF;
IF Alm_Active[38] THEN StatWord_Alarms_Active_1_DW := StatWord_Alarms_Active_1_DW OR SHL(DWORD#1, 5); END_IF;
IF Alm_Active[38] AND (NOT Alm_Acked[38]) THEN StatWord_Alarms_Unack_1_DW := StatWord_Alarms_Unack_1_DW OR SHL(DWORD#1, 5); END_IF;
IF Alm_Active[38] AND (Alm_Priority[38] < 3) THEN AlarmWord_Warn_DW := AlarmWord_Warn_DW OR SHL(DWORD#1, 5); END_IF;
IF Alm_Active[39] THEN StatWord_Alarms_Active_1_DW := StatWord_Alarms_Active_1_DW OR SHL(DWORD#1, 6); END_IF;
IF Alm_Active[39] AND (NOT Alm_Acked[39]) THEN StatWord_Alarms_Unack_1_DW := StatWord_Alarms_Unack_1_DW OR SHL(DWORD#1, 6); END_IF;
IF Alm_Active[39] AND (Alm_Priority[39] < 3) THEN AlarmWord_Warn_DW := AlarmWord_Warn_DW OR SHL(DWORD#1, 6); END_IF;
IF Alm_Active[40] THEN StatWord_Alarms_Active_1_DW := StatWord_Alarms_Active_1_DW OR SHL(DWORD#1, 7); END_IF;
IF Alm_Active[40] AND (NOT Alm_Acked[40]) THEN StatWord_Alarms_Unack_1_DW := StatWord_Alarms_Unack_1_DW OR SHL(DWORD#1, 7); END_IF;
IF Alm_Active[40] AND (Alm_Priority[40] < 3) THEN AlarmWord_Warn_DW := AlarmWord_Warn_DW OR SHL(DWORD#1, 7); END_IF;

(* 7.7 Total Line Active Electrical Power & Specific Extrusion Energy KPI *)
TotalElectricalPower_kW := (Ext_MotorCurrent_FB_01 * 0.690 * 1.732 * 0.88) + (Ext_MotorCurrent_FB_02 * 0.690 * 1.732 * 0.88) + (Ext_MotorCurrent_FB_03 * 0.690 * 1.732 * 0.88) + (Ext_MotorCurrent_FB_04 * 0.690 * 1.732 * 0.88) + (Ext_MotorCurrent_FB_05 * 0.690 * 1.732 * 0.88) + (Ext_MotorCurrent_FB_06 * 0.690 * 1.732 * 0.88) + (Ext_MotorCurrent_FB_07 * 0.690 * 1.732 * 0.88) + (Ext_MotorCurrent_FB_08 * 0.690 * 1.732 * 0.88) + (Ext_MotorCurrent_FB_09 * 0.690 * 1.732 * 0.88) + (Ext_MotorCurrent_FB_10 * 0.690 * 1.732 * 0.88) + (Ext_MotorCurrent_FB_11 * 0.690 * 1.732 * 0.88) + (Ext_MotorCurrent_FB_12 * 0.690 * 1.732 * 0.88);
IF Obs_TotalThroughput_kgh > 5.0 THEN
    Obs_SpecificEnergy_kWhkg := TotalElectricalPower_kW / Obs_TotalThroughput_kgh;
ELSE
    Obs_SpecificEnergy_kWhkg := 0.0;
END_IF;

(* 7.8 Rolling 50-Roll Statistical Process Control (SPC) Quality Memory & Capability Analysis *)
Cmd_RollChange_RE := Cmd_RollChangeover_Trigger AND (NOT Cmd_RollChange_M);
Cmd_RollChange_M := Cmd_RollChangeover_Trigger;

(* Accumulate Gauge Samples during Production Execution *)
IF (PackML_State = 6) AND (Obs_MeanGauge_um > 5.0) THEN
    SPC_CurrRollSum_um := SPC_CurrRollSum_um + Obs_MeanGauge_um;
    SPC_CurrRollSumSq_um2 := SPC_CurrRollSumSq_um2 + (Obs_MeanGauge_um * Obs_MeanGauge_um);
    SPC_CurrRollSamples := SPC_CurrRollSamples + 1;
    SPC_ActiveRollMeanAccum_um := SPC_ActiveRollMeanAccum_um + (Obs_MeanGauge_um * dt_s);
    SPC_ActiveRollTimeAccum_s := SPC_ActiveRollTimeAccum_s + dt_s;
END_IF;

IF Cmd_RollChange_RE AND (SPC_CurrRollSamples > 50) THEN
    (* Complete Jumbo Roll: Push Statistical Metrics into Circular 50-Roll Memory Buffer *)
    SPC_Buffer_RollMean_um[SPC_HeadPtr] := SPC_CurrRollSum_um / UDINT_TO_LREAL(SPC_CurrRollSamples);
    SPC_Buffer_RollStdDev_um[SPC_HeadPtr] := SQRT(MAX(0.0, (SPC_CurrRollSumSq_um2 / UDINT_TO_LREAL(SPC_CurrRollSamples)) - (SPC_Buffer_RollMean_um[SPC_HeadPtr] * SPC_Buffer_RollMean_um[SPC_HeadPtr])));
    SPC_HeadPtr := (SPC_HeadPtr MOD 50) + 1;
    IF SPC_ValidRollsCount < 50 THEN
        SPC_ValidRollsCount := SPC_ValidRollsCount + 1;
    END_IF;
    SPC_CompletedRolls_Count := SPC_CompletedRolls_Count + 1;
    (* Reset Active Roll Sample Accumulators *)
    SPC_CurrRollSum_um := 0.0;
    SPC_CurrRollSumSq_um2 := 0.0;
    SPC_CurrRollSamples := 0;
    SPC_ActiveRollMeanAccum_um := 0.0;
    SPC_ActiveRollTimeAccum_s := 0.0;
END_IF;

(* Calculate Pooled Grand Mean & Standard Deviation across Valid Buffer Rolls *)
IF SPC_ValidRollsCount >= 3 THEN
    SPC_RollingMean_um := 0.0;
    FOR i := 1 TO SPC_ValidRollsCount DO
        SPC_RollingMean_um := SPC_RollingMean_um + SPC_Buffer_RollMean_um[i];
    END_FOR;
    SPC_RollingMean_um := SPC_RollingMean_um / INT_TO_LREAL(SPC_ValidRollsCount);
    SPC_RollingStdDev_um := 0.0;
    FOR i := 1 TO SPC_ValidRollsCount DO
        SPC_RollingStdDev_um := SPC_RollingStdDev_um + (SPC_Buffer_RollStdDev_um[i] * SPC_Buffer_RollStdDev_um[i]);
    END_FOR;
    SPC_RollingStdDev_um := SQRT(SPC_RollingStdDev_um / INT_TO_LREAL(SPC_ValidRollsCount));
    (* Process Potential Capability Cp and Process Centering Capability Cpk *)
    IF SPC_RollingStdDev_um > 0.001 THEN
        SPC_Cp_Index := (2.0 * Target_GaugeSpecTol_um) / (6.0 * SPC_RollingStdDev_um);
        SPC_Cpk_Index := MIN(
            (Target_TotalGauge_um + Target_GaugeSpecTol_um - SPC_RollingMean_um) / (3.0 * SPC_RollingStdDev_um),
            (SPC_RollingMean_um - (Target_TotalGauge_um - Target_GaugeSpecTol_um)) / (3.0 * SPC_RollingStdDev_um)
        );
    ELSE
        SPC_Cp_Index := 2.00;
        SPC_Cpk_Index := 2.00;
    END_IF;
ELSE
    SPC_RollingMean_um := Obs_MeanGauge_um;
    SPC_RollingStdDev_um := Obs_TwoSigmaGauge_um * 0.5;
    SPC_Cp_Index := 1.67;
    SPC_Cpk_Index := 1.67;
END_IF;

END_FUNCTION_BLOCK