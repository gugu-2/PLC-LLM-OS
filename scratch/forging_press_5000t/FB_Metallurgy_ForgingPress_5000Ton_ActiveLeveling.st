FUNCTION_BLOCK FB_Metallurgy_ForgingPress_5000Ton_ActiveLeveling
(*
====================================================================================================
  PROJECT:        HEAVY METALLURGICAL CLOSED-DIE HYDRAULIC FORGING PRESS AUTOMATION SYSTEM
  ASSET:          5,000-TON (50,000 kN / 50.0 MN) FOUR-COLUMN CLOSED-DIE FORGING PRESS
                  WITH ACTIVE DYNAMIC 4-CORNER ECCENTRIC LEVELING, 400-BAR ACCUMULATOR
                  POWER PACK & PRE-FILL SEQUENCE, BILLET CONTACT DWELL PYROMETER OBSERVER,
                  DIE CAVITY LUBRICANT SPRAY ROBOT COORDINATION, & CAT 4 PL e SAFETY WEDGES
  STANDARD:       IEC 61131-3 (3RD EDITION) DETERMINISTIC STRUCTURED TEXT (ST)
  SAFETY CLASS:   IEC 61508 SIL 3 / EN ISO 13849-1 CATEGORY 4 PERFORMANCE LEVEL e (PL e)
  ALARM MGMT:     ANSI/ISA-18.2 MULTI-TIERED PROCESS ALARM RATIONALIZATION & HYSTERESIS
  STATE MACHINE:  ANSI/ISA-88 / OMAC PACKML 17-STATE DETERMINISTIC PRODUCTION CONTROL
  SAMPLE TIME:    Ts = 0.002 s (2.0 ms HARD REAL-TIME ISOCHRONOUS SCAN TASK)
====================================================================================================

  1. CYBER-PHYSICAL SYSTEM ARCHITECTURE & MECHANICAL DESIGN PARAMETERS:
  --------------------------------------------------------------------------------------------------
  A. Main Press Frame & 50,000 kN (50.0 MN) Hydraulic Drive:
     - Rated Maximum Pressing Capacity     : 50,000.0 kN (50.00 MN / 5,000 metric tons)
     - Maximum System Hydraulic Pressure   : 400.0 bar (40.0 MPa)
     - Main Ram Bore Diameter / Effective  : D_main = 1,262.0 mm (Area A_main = 1.2508 m^2)
     - Return / Stripping Cylinders (x2)   : D_ret  = 320.0 mm  (Area A_ret  = 0.1608 m^2)
     - Total Slide + Upper Die Mass        : m_slide = 185,000.0 kg (185.0 metric tons)
     - Maximum Daylight / Working Stroke   : 2,400.0 mm daylight / 1,200.0 mm stroke
     - Bed Bolster Span (Left-Right X)     : L_x = 3,200.0 mm (+/- 1,600.0 mm from center)
     - Bed Bolster Span (Front-Rear Y)     : L_y = 2,600.0 mm (+/- 1,300.0 mm from center)

  B. Active Dynamic 4-Corner Eccentric Leveling Subsystem (< 0.20 mm Slide Tilt Under 50 MN):
     - Forging of asymmetric aerospace titanium, superalloy, and automotive crankshaft billets
       induces severe off-center eccentric forging loads up to +/- 350 mm offset (M_ecc > 17.5 MN*m).
     - Four independent corner leveling cylinders (FL, FR, RL, RR) mounted symmetrically at
       (+/- 1,500 mm X, +/- 1,200 mm Y) are driven by high-response proportional cartridge servo
       valves (step response < 6.0 ms, natural frequency > 95 Hz, 400 bar rated).
     - Absolute magnetostrictive linear transducers (0.002 mm resolution) at all 4 corners feed
       a coupled 8x8 state-space observer and receding-horizon MPC (N=8) to generate active
       counter-moments, clamping dynamic corner-to-corner slide tilt strictly below 0.200 mm.

  C. 400-Bar Nitrogen-Precharged Accumulator Power Pack & Pre-Fill Valve Sequence:
     - Four high-pressure variable-displacement radial piston pump banks (4 x 250 kW = 1,000 kW)
       charge a 12-bottle 400-bar piston/bladder hydraulic accumulator station (total V0 = 4,800 L,
       N2 pre-charge P0 = 265.0 bar at 20 deg C).
     - During rapid gravity approach (250..420 mm/s), a DN350 pilot-operated pre-fill mushroom
       valve opens to draw low-pressure oil directly from the overhead 18,000 L pre-fill tank.
     - Prior to forging contact, the pre-fill valve closes cleanly, accumulator discharge throttles
       open, and high-pressure forging compression initiates without cavitation.
     - Post-dwell, an active proportional decompression throttle valve relieves 400 bar stored
       elastic fluid energy at <= 1,100 bar/s down to < 12.0 bar prior to pre-fill opening.

  D. Billet Contact Dwell Pyrometer Thermal Observer & Die Cavity Spray Robot:
     - Dual-wavelength (two-color) infrared pyrometer triad measures billet surface temperature
       (nominal 1,050..1,220 deg C) while 8 embedded K-type thermocouples monitor upper/lower
       H13 hot-work tool steel die cavities (target 220..280 deg C).
     - Real-time Fourier/Newton conduction observer tracks billet heat loss during contact dwell,
       die thermal expansion [mm], and instantaneous Zener-Hollomon billet flow stress [MPa].
     - Deterministic EtherCAT/PROFINET handshake coordinates a 6-axis die cavity lubricant spray
       robot (colloidal graphite-water emulsion at 8.5 bar + 6.0 bar air purge) between strokes.

  E. ISO 13849-1 Category 4 PL e Mechanical Drop-Away Safety Wedge Blocks:
     - Four heavy forged alloy-steel drop-away safety wedge blocks lock the slide mechanically
       at Top Dead Center (TDC) or maintenance stops. Dual-channel proximity sensors, hydraulic
       lock solenoid EDM monitoring, dual-channel OSSD light curtains, and E-stop cross-checks
       enforce Cat 4 PL e safety integrity.

  2. DISCRETE 8x8 STATE-SPACE MODEL (Ts = 0.002 s):
  --------------------------------------------------------------------------------------------------
     x[1] : Main Slide Mean Vertical Position z_mean          [mm]
     x[2] : Main Slide Vertical Velocity v_z                  [mm/s]
     x[3] : Slide X-Axis Roll Tilt Angle theta_x (L-R)        [mrad]
     x[4] : Slide X-Axis Roll Angular Velocity omega_x        [mrad/s]
     x[5] : Slide Y-Axis Pitch Tilt Angle theta_y (F-R)       [mrad]
     x[6] : Slide Y-Axis Pitch Angular Velocity omega_y       [mrad/s]
     x[7] : Main Cylinder + Pre-Fill Bulk Pressure P_main     [bar]
     x[8] : Billet-Die Interface Thermal State T_billet       [deg C]

     u[1] : Main Ram Proportional Flow Command Q_main         [%]
     u[2] : Corner 1 (Front-Left) Cartridge Servo Command     [%]
     u[3] : Corner 2 (Front-Right) Cartridge Servo Command    [%]
     u[4] : Corner 3 (Rear-Left) Cartridge Servo Command      [%]
     u[5] : Corner 4 (Rear-Right) Cartridge Servo Command     [%]
     u[6] : Accumulator Discharge Throttle Valve Command      [%]
     u[7] : Decompression Proportional Relief Valve Command   [%]
     u[8] : Die Cavity Induction/Coolant Thermal Trim Command [%]
*)

VAR_INPUT
    (* --- 1. Master Supervisory Commands & Real-Time Timing Base --- *)
    bMasterEnable                   : BOOL  := FALSE;   (* Master Supervisory PLC Run Enable Permissive            *)
    bCmd_PackML_Start               : BOOL  := FALSE;   (* PackML Start Cycle Command Edge                         *)
    bCmd_PackML_Stop                : BOOL  := FALSE;   (* PackML Controlled Stop at TDC Command                   *)
    bCmd_PackML_Hold                : BOOL  := FALSE;   (* PackML Controlled Hold / Thermal Soak Pause Command     *)
    bCmd_PackML_Unhold              : BOOL  := FALSE;   (* PackML Resume From Hold Command                         *)
    bCmd_PackML_Suspend             : BOOL  := FALSE;   (* PackML Suspend for Upstream Billet Heater Wait          *)
    bCmd_PackML_Unsuspend           : BOOL  := FALSE;   (* PackML Resume From Suspended State                      *)
    bCmd_PackML_Abort               : BOOL  := FALSE;   (* PackML Immediate Emergency Abort Command                *)
    bCmd_PackML_Clear               : BOOL  := FALSE;   (* PackML Clear Latched Aborted State Command              *)
    bCmd_PackML_Reset               : BOOL  := FALSE;   (* PackML Reset from Stopped/Complete to Idle Command      *)
    bCmd_AlarmAckAll                : BOOL  := FALSE;   (* HMI Operator Acknowledge All Active ISA-18.2 Alarms     *)
    nOperatingMode                  : INT   := 1;       (* 0=Setup/Inch, 1=Auto-Production, 2=Single-Stroke, 3=Dry *)
    rTs_s                           : LREAL := 0.002;   (* Deterministic Isochronous Scan Cycle Time [s]           *)

    (* --- 2. 4-Corner Absolute Slide Position & Cartridge Servo Feedback --- *)
    rPos_CornerFL_mm                : LREAL := 1200.0;  (* Front-Left Magnetostrictive Slide Position [mm]         *)
    rPos_CornerFR_mm                : LREAL := 1200.0;  (* Front-Right Magnetostrictive Slide Position [mm]        *)
    rPos_CornerRL_mm                : LREAL := 1200.0;  (* Rear-Left Magnetostrictive Slide Position [mm]          *)
    rPos_CornerRR_mm                : LREAL := 1200.0;  (* Rear-Right Magnetostrictive Slide Position [mm]         *)
    rPress_LevelFL_Bore_bar         : LREAL := 25.0;    (* Front-Left Leveling Cylinder Bore Pressure [bar]        *)
    rPress_LevelFR_Bore_bar         : LREAL := 25.0;    (* Front-Right Leveling Cylinder Bore Pressure [bar]       *)
    rPress_LevelRL_Bore_bar         : LREAL := 25.0;    (* Rear-Left Leveling Cylinder Bore Pressure [bar]         *)
    rPress_LevelRR_Bore_bar         : LREAL := 25.0;    (* Rear-Right Leveling Cylinder Bore Pressure [bar]        *)
    rPress_LevelFL_Rod_bar          : LREAL := 15.0;    (* Front-Left Leveling Cylinder Rod Annulus Pressure [bar] *)
    rPress_LevelFR_Rod_bar          : LREAL := 15.0;    (* Front-Right Leveling Cylinder Rod Annulus Pressure [bar]*)
    rPress_LevelRL_Rod_bar          : LREAL := 15.0;    (* Rear-Left Leveling Cylinder Rod Annulus Pressure [bar]  *)
    rPress_LevelRR_Rod_bar          : LREAL := 15.0;    (* Rear-Right Leveling Cylinder Rod Annulus Pressure [bar] *)
    rSpoolFB_ServoFL_pct            : LREAL := 0.0;     (* Front-Left Proportional Cartridge Spool LVDT [%]        *)
    rSpoolFB_ServoFR_pct            : LREAL := 0.0;     (* Front-Right Proportional Cartridge Spool LVDT [%]       *)
    rSpoolFB_ServoRL_pct            : LREAL := 0.0;     (* Rear-Left Proportional Cartridge Spool LVDT [%]         *)
    rSpoolFB_ServoRR_pct            : LREAL := 0.0;     (* Rear-Right Proportional Cartridge Spool LVDT [%]        *)

    (* --- 3. TMR Triad 1: Main Ram Linear Position Sensors [mm] --- *)
    rTMR_MainPos_ChA_mm             : LREAL := 1200.0;  (* Main Slide Center Linear Encoder Channel A [mm]         *)
    rTMR_MainPos_ChB_mm             : LREAL := 1200.0;  (* Main Slide Center Linear Encoder Channel B [mm]         *)
    rTMR_MainPos_ChC_mm             : LREAL := 1200.0;  (* Main Slide Center Linear Encoder Channel C [mm]         *)

    (* --- 4. TMR Triad 2: Main Ram Hydraulic Pressure 400-bar Sensors [bar] --- *)
    rTMR_MainPress_ChA_bar          : LREAL := 2.0;     (* Main Cylinder High-Pressure Transducer Channel A [bar]  *)
    rTMR_MainPress_ChB_bar          : LREAL := 2.0;     (* Main Cylinder High-Pressure Transducer Channel B [bar]  *)
    rTMR_MainPress_ChC_bar          : LREAL := 2.0;     (* Main Cylinder High-Pressure Transducer Channel C [bar]  *)

    (* --- 5. TMR Triad 3: 400-Bar Accumulator Bank Pressure Sensors [bar] --- *)
    rTMR_AccumPress_ChA_bar         : LREAL := 385.0;   (* Accumulator Manifold Pressure Transducer Ch A [bar]     *)
    rTMR_AccumPress_ChB_bar         : LREAL := 385.0;   (* Accumulator Manifold Pressure Transducer Ch B [bar]     *)
    rTMR_AccumPress_ChC_bar         : LREAL := 385.0;   (* Accumulator Manifold Pressure Transducer Ch C [bar]     *)

    (* --- 6. TMR Triad 4: X-Axis Roll Eccentric Tilt Inclinometers [mrad] --- *)
    rTMR_RollTilt_ChA_mrad          : LREAL := 0.0;     (* Slide X-Axis Roll Tilt Transducer Channel A [mrad]      *)
    rTMR_RollTilt_ChB_mrad          : LREAL := 0.0;     (* Slide X-Axis Roll Tilt Transducer Channel B [mrad]      *)
    rTMR_RollTilt_ChC_mrad          : LREAL := 0.0;     (* Slide X-Axis Roll Tilt Transducer Channel C [mrad]      *)

    (* --- 7. TMR Triad 5: Y-Axis Pitch Eccentric Tilt Inclinometers [mrad] --- *)
    rTMR_PitchTilt_ChA_mrad         : LREAL := 0.0;     (* Slide Y-Axis Pitch Tilt Transducer Channel A [mrad]     *)
    rTMR_PitchTilt_ChB_mrad         : LREAL := 0.0;     (* Slide Y-Axis Pitch Tilt Transducer Channel B [mrad]     *)
    rTMR_PitchTilt_ChC_mrad         : LREAL := 0.0;     (* Slide Y-Axis Pitch Tilt Transducer Channel C [mrad]     *)

    (* --- 8. TMR Triad 6: Billet Contact Dwell Two-Color IR Pyrometers [deg C] --- *)
    rTMR_BilletPyro_ChA_degC        : LREAL := 1140.0;  (* Billet Two-Color IR Pyrometer Channel A [deg C]         *)
    rTMR_BilletPyro_ChB_degC        : LREAL := 1140.0;  (* Billet Two-Color IR Pyrometer Channel B [deg C]         *)
    rTMR_BilletPyro_ChC_degC        : LREAL := 1140.0;  (* Billet Two-Color IR Pyrometer Channel C [deg C]         *)

    (* --- 9. Hydraulic Power Pack, Pre-Fill Valve & Fluid Telemetry --- *)
    rPress_ReturnCyl_bar            : LREAL := 35.0;    (* Return/Stripping Cylinder Counterbalance Press [bar]    *)
    rPress_AccumN2_Precharge_bar    : LREAL := 265.0;   (* Accumulator Nitrogen Bladder Precharge Pressure [bar]   *)
    rLevel_PreFillTank_pct          : LREAL := 78.5;    (* Overhead Pre-Fill Surge Tank Oil Level [%]              *)
    bLS_PreFillValve_Open           : BOOL  := TRUE;    (* DN350 Pre-Fill Mushroom Valve Full-Open Limit Switch    *)
    bLS_PreFillValve_Closed         : BOOL  := FALSE;   (* DN350 Pre-Fill Mushroom Valve Hard-Seated Closed Switch *)
    rSpoolFB_DecompValve_pct        : LREAL := 0.0;     (* Decompression Proportional Throttle Valve LVDT [%]      *)
    rTemp_HydOilTank_degC           : LREAL := 44.0;    (* Main Hydraulic Reservoir Fluid Temperature [deg C]      *)
    rTemp_AccumGas_degC             : LREAL := 32.0;    (* Accumulator Nitrogen Bottle Skin Temperature [deg C]    *)
    rISO_OilCleanliness_Code        : LREAL := 15.0;    (* Online Particle Counter ISO 4406 6um Code Rating [-]    *)
    rCurr_PumpBank1_A               : LREAL := 180.0;   (* Radial Piston Pump Bank 1 Motor Stator Current [A]      *)
    rCurr_PumpBank2_A               : LREAL := 180.0;   (* Radial Piston Pump Bank 2 Motor Stator Current [A]      *)
    rCurr_PumpBank3_A               : LREAL := 0.0;     (* Radial Piston Pump Bank 3 Motor Stator Current [A]      *)
    rCurr_PumpBank4_A               : LREAL := 0.0;     (* Radial Piston Pump Bank 4 Motor Stator Current [A]      *)

    (* --- 10. Billet Handling, Die Cavity Thermocouples & Spray Robot Handshake --- *)
    rTemp_UpperDie_Zone1_degC       : LREAL := 245.0;   (* Upper H13 Die Cavity Front-Left Thermocouple [deg C]    *)
    rTemp_UpperDie_Zone2_degC       : LREAL := 248.0;   (* Upper H13 Die Cavity Front-Right Thermocouple [deg C]   *)
    rTemp_UpperDie_Zone3_degC       : LREAL := 246.0;   (* Upper H13 Die Cavity Rear-Left Thermocouple [deg C]     *)
    rTemp_UpperDie_Zone4_degC       : LREAL := 247.0;   (* Upper H13 Die Cavity Rear-Right Thermocouple [deg C]    *)
    rTemp_LowerDie_Zone1_degC       : LREAL := 252.0;   (* Lower H13 Die Cavity Front-Left Thermocouple [deg C]    *)
    rTemp_LowerDie_Zone2_degC       : LREAL := 255.0;   (* Lower H13 Die Cavity Front-Right Thermocouple [deg C]   *)
    rTemp_LowerDie_Zone3_degC       : LREAL := 251.0;   (* Lower H13 Die Cavity Rear-Left Thermocouple [deg C]     *)
    rTemp_LowerDie_Zone4_degC       : LREAL := 254.0;   (* Lower H13 Die Cavity Rear-Right Thermocouple [deg C]    *)
    bBillet_LoadedInDie             : BOOL  := FALSE;   (* Induction Heater Transfer Gripper Billet Seated Sensor  *)
    bBillet_EjectedConfirmed        : BOOL  := FALSE;   (* Knockout Ejector & Part-Clear Laser Barrier Confirmed   *)
    bRobot_InHomeSafe               : BOOL  := TRUE;    (* 6-Axis Die Spray Robot Outside Press Column Envelope    *)
    bRobot_SprayCycleDone           : BOOL  := FALSE;   (* Spray Robot Cavity Lubrication Cycle Complete Pulse     *)
    bRobot_FaultActive              : BOOL  := FALSE;   (* Spray Robot Controller Collective Fault Input           *)
    rPress_LubeEmulsion_bar         : LREAL := 8.5;     (* Graphite-Water Die Lubricant Manifold Pressure [bar]    *)
    rFlow_LubeEmulsion_Lmin         : LREAL := 18.0;    (* Die Lubricant Spray Atomizer Flow Rate [L/min]          *)
    rPress_AirPurge_bar             : LREAL := 6.2;     (* Compressed Air Die Scale Blow-Off Pressure [bar]        *)

    (* --- 11. ISO 13849-1 Cat 4 PL e Safety Instrumented System & Drop-Away Wedges --- *)
    bSafe_EStop_Ch1                 : BOOL  := TRUE;    (* Dual-Channel Hardwired E-Stop Loop Ch1 (TRUE=Healthy)   *)
    bSafe_EStop_Ch2                 : BOOL  := TRUE;    (* Dual-Channel Hardwired E-Stop Loop Ch2 (TRUE=Healthy)   *)
    bSafe_LightCurtainFront_Ch1     : BOOL  := TRUE;    (* Front Area OSSD Safety Light Curtain Ch1 (TRUE=Clear)   *)
    bSafe_LightCurtainFront_Ch2     : BOOL  := TRUE;    (* Front Area OSSD Safety Light Curtain Ch2 (TRUE=Clear)   *)
    bSafe_LightCurtainRear_Ch1      : BOOL  := TRUE;    (* Rear Area OSSD Safety Light Curtain Ch1 (TRUE=Clear)    *)
    bSafe_LightCurtainRear_Ch2      : BOOL  := TRUE;    (* Rear Area OSSD Safety Light Curtain Ch2 (TRUE=Clear)    *)
    bSafe_TwoHand_Left              : BOOL  := FALSE;   (* Operator Two-Hand Control Left Palm Button              *)
    bSafe_TwoHand_Right             : BOOL  := FALSE;   (* Operator Two-Hand Control Right Palm Button             *)
    bWedgeFL_Extended_Ch1           : BOOL  := TRUE;    (* Corner FL Drop-Away Safety Wedge Engaged Ch1            *)
    bWedgeFL_Extended_Ch2           : BOOL  := TRUE;    (* Corner FL Drop-Away Safety Wedge Engaged Ch2            *)
    bWedgeFL_Retracted_Ch1          : BOOL  := FALSE;   (* Corner FL Drop-Away Safety Wedge Clear Ch1              *)
    bWedgeFL_Retracted_Ch2          : BOOL  := FALSE;   (* Corner FL Drop-Away Safety Wedge Clear Ch2              *)
    bWedgeFR_Extended_Ch1           : BOOL  := TRUE;    (* Corner FR Drop-Away Safety Wedge Engaged Ch1            *)
    bWedgeFR_Extended_Ch2           : BOOL  := TRUE;    (* Corner FR Drop-Away Safety Wedge Engaged Ch2            *)
    bWedgeFR_Retracted_Ch1          : BOOL  := FALSE;   (* Corner FR Drop-Away Safety Wedge Clear Ch1              *)
    bWedgeFR_Retracted_Ch2          : BOOL  := FALSE;   (* Corner FR Drop-Away Safety Wedge Clear Ch2              *)
    bWedgeRL_Extended_Ch1           : BOOL  := TRUE;    (* Corner RL Drop-Away Safety Wedge Engaged Ch1            *)
    bWedgeRL_Extended_Ch2           : BOOL  := TRUE;    (* Corner RL Drop-Away Safety Wedge Engaged Ch2            *)
    bWedgeRL_Retracted_Ch1          : BOOL  := FALSE;   (* Corner RL Drop-Away Safety Wedge Clear Ch1              *)
    bWedgeRL_Retracted_Ch2          : BOOL  := FALSE;   (* Corner RL Drop-Away Safety Wedge Clear Ch2              *)
    bWedgeRR_Extended_Ch1           : BOOL  := TRUE;    (* Corner RR Drop-Away Safety Wedge Engaged Ch1            *)
    bWedgeRR_Extended_Ch2           : BOOL  := TRUE;    (* Corner RR Drop-Away Safety Wedge Engaged Ch2            *)
    bWedgeRR_Retracted_Ch1          : BOOL  := FALSE;   (* Corner RR Drop-Away Safety Wedge Clear Ch1              *)
    bWedgeRR_Retracted_Ch2          : BOOL  := FALSE;   (* Corner RR Drop-Away Safety Wedge Clear Ch2              *)
    bEDM_WedgeSolenoid_FB           : BOOL  := TRUE;    (* External Device Monitoring Contactor Mirror Wedge Coil  *)
    bEDM_MainDumpValve_FB           : BOOL  := TRUE;    (* External Device Monitoring Contactor Mirror Dump Valve  *)
    bMechRelief_420bar_Tripped      : BOOL  := FALSE;   (* Hardware Spring-Loaded 420-bar Relief Burst Switch      *)

    (* --- 12. Metallurgical Forging Recipe Setpoints --- *)
    rRecipe_TargetForce_kN          : LREAL := 46500.0; (* Target Closed-Die Forging Tonnage Setpoint [kN]         *)
    rRecipe_BDC_Height_mm           : LREAL := 185.00;  (* Target Bottom Dead Center Forging Stop Height [mm]      *)
    rRecipe_TDC_Height_mm           : LREAL := 1200.00; (* Top Dead Center Safe Rest & Load Position [mm]          *)
    rRecipe_SlowdownHeight_mm       : LREAL := 295.00;  (* Pre-Fill Closure & Slowdown Transition Height [mm]      *)
    rRecipe_FastApproachVel_mms     : LREAL := -320.0;  (* Gravity Pre-Fill Fast Approach Velocity [mm/s]          *)
    rRecipe_ForgingVel_mms          : LREAL := -28.0;   (* Closed-Die Plastic Deformation Forging Speed [mm/s]     *)
    rRecipe_ReturnVel_mms           : LREAL := 280.0;   (* Rapid Slide Return Velocity to TDC [mm/s]               *)
    rRecipe_DwellTime_ms            : LREAL := 650.0;   (* Isothermal BDC Contact Dwell Hold Duration [ms]         *)
    rRecipe_MaxTiltLimit_mm         : LREAL := 0.200;   (* Maximum Permissible Corner-to-Corner Tilt [mm]          *)
    rRecipe_BilletTempMin_degC      : LREAL := 1060.0;  (* Minimum Permissible Forging Billet Temperature [deg C]  *)
    rRecipe_BilletTempMax_degC      : LREAL := 1210.0;  (* Maximum Permissible Forging Billet Temperature [deg C]  *)
    rRecipe_DieTempTarget_degC      : LREAL := 250.0;   (* Target H13 Tool Steel Die Cavity Temperature [deg C]    *)
    rRecipe_DecompRate_bars         : LREAL := 950.0;   (* Controlled Post-Dwell Decompression Slew Rate [bar/s]   *)
    udiRecipe_BatchTargetParts      : UDINT := 500;     (* Production Batch Target Forging Cycle Count [parts]     *)
END_VAR

VAR_OUTPUT
    (* --- 1. 4-Corner Proportional Cartridge Servo & Main Hydraulic Commands --- *)
    rCmd_MainFlow_pct               : LREAL := 0.0;     (* Main Proportional Directional Flow Valve Command [%]    *)
    rCmd_MainPressLimit_bar         : LREAL := 400.0;   (* Main Proportional Pressure Relief Setpoint [bar]        *)
    rCmd_ServoFL_pct                : LREAL := 0.0;     (* Front-Left Cartridge Leveling Servo Command [%]         *)
    rCmd_ServoFR_pct                : LREAL := 0.0;     (* Front-Right Cartridge Leveling Servo Command [%]        *)
    rCmd_ServoRL_pct                : LREAL := 0.0;     (* Rear-Left Cartridge Leveling Servo Command [%]          *)
    rCmd_ServoRR_pct                : LREAL := 0.0;     (* Rear-Right Cartridge Leveling Servo Command [%]         *)
    rCmd_AccumDischarge_pct         : LREAL := 0.0;     (* 400-Bar Accumulator Discharge Throttle Valve [%]        *)
    rCmd_DecompValve_pct            : LREAL := 0.0;     (* Decompression Proportional Relief Throttle Valve [%]    *)
    rCmd_DieThermalTrim_pct         : LREAL := 0.0;     (* Die Induction / Cooling Trim Control Output [%]         *)
    bCmd_PreFillValve_Open          : BOOL  := FALSE;   (* DN350 Pre-Fill Mushroom Valve Pilot Solenoid Open       *)
    bCmd_PumpBank1_Load             : BOOL  := FALSE;   (* Radial Piston Pump Bank 1 High-Pressure Load Command    *)
    bCmd_PumpBank2_Load             : BOOL  := FALSE;   (* Radial Piston Pump Bank 2 High-Pressure Load Command    *)
    bCmd_PumpBank3_Load             : BOOL  := FALSE;   (* Radial Piston Pump Bank 3 High-Pressure Load Command    *)
    bCmd_PumpBank4_Load             : BOOL  := FALSE;   (* Radial Piston Pump Bank 4 High-Pressure Load Command    *)

    (* --- 2. Die Spray Robot, Ejector & Safety Wedge Actuation Outputs --- *)
    bCmd_Robot_StartSpray           : BOOL  := FALSE;   (* Handshake Start Die Cavity Spray Robot Cycle            *)
    bCmd_Robot_EntryPermissive      : BOOL  := FALSE;   (* Slide at TDC & Wedges Locked Safe Robot Entry           *)
    bCmd_LubeEmulsion_Valve         : BOOL  := FALSE;   (* Graphite-Water Emulsion Manifold Solenoid Enable        *)
    bCmd_AirPurge_Valve             : BOOL  := FALSE;   (* Die Scale Blow-Off Air Blast Solenoid Enable            *)
    bCmd_Ejector_Advance            : BOOL  := FALSE;   (* Bottom Knock-Out Forged Part Ejector Advance            *)
    bCmd_WedgeRetract_Ch1           : BOOL  := FALSE;   (* Cat 4 PL e Safety Wedge Retract Coil Channel 1          *)
    bCmd_WedgeRetract_Ch2           : BOOL  := FALSE;   (* Cat 4 PL e Safety Wedge Retract Coil Channel 2          *)
    bCmd_Cat4_SafeDump_Deenergize   : BOOL  := TRUE;    (* Cat 4 PL e Fail-Safe Hydraulic Dump (TRUE=Safe Dump)    *)
    bCmd_Cartridge_STO_Enable       : BOOL  := FALSE;   (* Hardware Safe Torque Off / Cartridge Pilot Enable       *)

    (* --- 3. Real-Time Cyber-Physical Telemetry & Metallurgical Estimators --- *)
    rForce_TotalPress_kN            : LREAL := 0.0;     (* Net Effective Forging Tonnage [kN]                      *)
    rForce_TotalPress_MN            : LREAL := 0.0;     (* Net Effective Forging Force [MN]                        *)
    rTilt_MaxCornerDelta_mm         : LREAL := 0.0;     (* Instantaneous Max-Min 4-Corner Slide Tilt [mm]          *)
    rMoment_EccentricX_kNm          : LREAL := 0.0;     (* Estimated X-Axis Off-Center Forging Moment [kN*m]       *)
    rMoment_EccentricY_kNm          : LREAL := 0.0;     (* Estimated Y-Axis Off-Center Forging Moment [kN*m]       *)
    rEccentricOffsetX_mm            : LREAL := 0.0;     (* Calculated Center-of-Pressure Eccentricity X [mm]       *)
    rEccentricOffsetY_mm            : LREAL := 0.0;     (* Calculated Center-of-Pressure Eccentricity Y [mm]       *)
    rAccum_StoredEnergy_kJ          : LREAL := 0.0;     (* Polytropic Accumulator Available Energy [kJ]            *)
    rEnergy_CycleWork_kJ            : LREAL := 0.0;     (* Integrated Plastic Deformation Work This Stroke [kJ]    *)
    rBillet_CoreTempEst_degC        : LREAL := 1140.0;  (* Thermal Observer Estimated Billet Core Temp [deg C]     *)
    rBillet_FlowStress_MPa          : LREAL := 85.0;    (* Zener-Hollomon Estimated Billet Flow Stress [MPa]       *)
    rDie_ThermalExpComp_mm          : LREAL := 0.0;     (* H13 Die Stack Thermal Expansion BDC Offset [mm]         *)
    rMPC_ObjectiveCost_J            : LREAL := 0.0;     (* Receding-Horizon MPC Quadratic Objective Value [-]      *)

    (* --- 4. PackML State, SPC Process Capability & 32-Bit Telemetry Words --- *)
    nPackML_State                   : INT   := 0;       (* Active PackML State (1..17, 0=Init)                     *)
    nForgingSubPhase                : INT   := 0;       (* Active Forging Execute Sub-Phase (10..90)               *)
    udiBatch_CompletedParts         : UDINT := 0;       (* Total Completed Forging Strokes in Current Batch [parts]*)
    rSPC_BDC_Mean_mm                : LREAL := 185.0;   (* Rolling 50-Part Mean BDC Forged Thickness [mm]          *)
    rSPC_BDC_Cpk                    : LREAL := 2.00;    (* Rolling 50-Part BDC Height Process Capability Cpk [-]   *)
    rSPC_Force_Cpk                  : LREAL := 2.00;    (* Rolling 50-Part Peak Tonnage Process Capability Cpk [-] *)
    rSPC_Tilt_Cpk                   : LREAL := 2.00;    (* Rolling 50-Part Dynamic Slide Tilt Cpk [-]              *)
    rSPC_Temp_Cpk                   : LREAL := 2.00;    (* Rolling 50-Part Billet Temperature Cpk [-]              *)
    rOEE_Overall_pct                : LREAL := 100.0;   (* Real-Time Equipment Effectiveness OEE [%]               *)
    dwStatusWord_Machine            : DWORD := 16#0;    (* 32-Bit Machine & PackML Operational Telemetry Register  *)
    dwStatusWord_Hydraulics         : DWORD := 16#0;    (* 32-Bit Hydraulic Accumulator, Pumps & Pre-Fill Register *)
    dwStatusWord_Safety_Wedges      : DWORD := 16#0;    (* 32-Bit Cat 4 PL e Safety & Wedge Diagnostics Register   *)
    dwStatusWord_TMR_Health         : DWORD := 16#0;    (* 32-Bit 2oo3 TMR Sensor Health & Degradation Register    *)
    dwAlarmWord_ISA_HH              : DWORD := 16#0;    (* 32-Bit ISA-18.2 Priority-1 High-High Trip Register      *)
    dwAlarmWord_ISA_H               : DWORD := 16#0;    (* 32-Bit ISA-18.2 Priority-2 High Advisory Register       *)
    dwAlarmWord_ISA_L               : DWORD := 16#0;    (* 32-Bit ISA-18.2 Priority-2 Low Advisory Register        *)
    dwAlarmWord_ISA_LL              : DWORD := 16#0;    (* 32-Bit ISA-18.2 Priority-1 Low-Low Trip Register        *)
    bSafetyTrip_Latched             : BOOL  := FALSE;   (* Latched ISO 13849-1 Cat 4 PL e Safety Trip              *)
    bProcessAlarm_Critical          : BOOL  := FALSE;   (* Collective Priority-1 ISA-18.2 Critical Alarm Flag      *)
END_VAR

VAR
    bFirstScan                      : BOOL  := TRUE;    (* One-Shot Cold-Start Matrix & Parameter Initialization   *)
    udiScanCounter                  : UDINT := 0;       (* Monotonic PLC Real-Time Scan Cycle Counter [-]          *)
    rTotalRunTime_s                 : LREAL := 0.0;     (* Cumulative Operating Time [s]                           *)

    (* --- 1. Physical Geometric & Hydraulic Press Constants --- *)
    rArea_MainRam_m2                : LREAL := 1.2508;  (* Main Ram Piston Effective Cross-Section Area [m^2]      *)
    rArea_ReturnPair_m2             : LREAL := 0.1608;  (* Combined Return Cylinders Annular Pull Area [m^2]       *)
    rArea_LevelBore_m2              : LREAL := 0.0491;  (* Single Corner Leveling Cylinder Bore Area (D=250mm) [m^2]*)
    rArea_LevelRod_m2               : LREAL := 0.0314;  (* Single Corner Leveling Cylinder Rod Area [m^2]          *)
    rSpan_CornerX_mm                : LREAL := 1500.0;  (* Half-Span X-Axis to Leveling Cylinders [mm]             *)
    rSpan_CornerY_mm                : LREAL := 1200.0;  (* Half-Span Y-Axis to Leveling Cylinders [mm]             *)
    rSlideMass_kg                   : LREAL := 185000.0;(* Reciprocating Slide + Upper Bolster Mass [kg]           *)
    rInertia_RollX_kgm2             : LREAL := 425000.0;(* Slide Roll Moment of Inertia I_xx [kg*m^2]              *)
    rInertia_PitchY_kgm2            : LREAL := 315000.0;(* Slide Pitch Moment of Inertia I_yy [kg*m^2]             *)
    rAccum_TotalVol_L               : LREAL := 4800.0;  (* Accumulator Bank Total Gas+Fluid Geometric Volume [L]   *)
    rPolytropic_Gamma               : LREAL := 1.40;    (* Adiabatic Diatomic Nitrogen Expansion Exponent [-]      *)
    rBulkModulus_Nominal_MPa        : LREAL := 1650.0;  (* Mineral Hydraulic Oil ISO VG 46 Bulk Modulus [MPa]      *)
    rBulkModulus_Eff_MPa            : LREAL := 1420.0;  (* Temperature & Entrained-Air Corrected Bulk Modulus [MPa]*)
    rOilViscosity_Eff_cSt           : LREAL := 46.0;    (* Real-Time Walther Equation Oil Viscosity [cSt]          *)
    rDie_StackHeight_mm             : LREAL := 950.0;   (* Combined Upper + Lower H13 Die Stack Height [mm]        *)
    rDie_AlphaH13_1_degC            : LREAL := 1.24E-5; (* AISI H13 Tool Steel Thermal Expansion Coeff [1/deg C]   *)

    (* --- 2. Explicit 8x8 Discrete State-Space Matrices (A, B, C, D, L) --- *)
    A_1_1 : LREAL := 0.0; (* State Transition Matrix A[1,1] *)
    A_1_2 : LREAL := 0.0; (* State Transition Matrix A[1,2] *)
    A_1_3 : LREAL := 0.0; (* State Transition Matrix A[1,3] *)
    A_1_4 : LREAL := 0.0; (* State Transition Matrix A[1,4] *)
    A_1_5 : LREAL := 0.0; (* State Transition Matrix A[1,5] *)
    A_1_6 : LREAL := 0.0; (* State Transition Matrix A[1,6] *)
    A_1_7 : LREAL := 0.0; (* State Transition Matrix A[1,7] *)
    A_1_8 : LREAL := 0.0; (* State Transition Matrix A[1,8] *)
    A_2_1 : LREAL := 0.0; (* State Transition Matrix A[2,1] *)
    A_2_2 : LREAL := 0.0; (* State Transition Matrix A[2,2] *)
    A_2_3 : LREAL := 0.0; (* State Transition Matrix A[2,3] *)
    A_2_4 : LREAL := 0.0; (* State Transition Matrix A[2,4] *)
    A_2_5 : LREAL := 0.0; (* State Transition Matrix A[2,5] *)
    A_2_6 : LREAL := 0.0; (* State Transition Matrix A[2,6] *)
    A_2_7 : LREAL := 0.0; (* State Transition Matrix A[2,7] *)
    A_2_8 : LREAL := 0.0; (* State Transition Matrix A[2,8] *)
    A_3_1 : LREAL := 0.0; (* State Transition Matrix A[3,1] *)
    A_3_2 : LREAL := 0.0; (* State Transition Matrix A[3,2] *)
    A_3_3 : LREAL := 0.0; (* State Transition Matrix A[3,3] *)
    A_3_4 : LREAL := 0.0; (* State Transition Matrix A[3,4] *)
    A_3_5 : LREAL := 0.0; (* State Transition Matrix A[3,5] *)
    A_3_6 : LREAL := 0.0; (* State Transition Matrix A[3,6] *)
    A_3_7 : LREAL := 0.0; (* State Transition Matrix A[3,7] *)
    A_3_8 : LREAL := 0.0; (* State Transition Matrix A[3,8] *)
    A_4_1 : LREAL := 0.0; (* State Transition Matrix A[4,1] *)
    A_4_2 : LREAL := 0.0; (* State Transition Matrix A[4,2] *)
    A_4_3 : LREAL := 0.0; (* State Transition Matrix A[4,3] *)
    A_4_4 : LREAL := 0.0; (* State Transition Matrix A[4,4] *)
    A_4_5 : LREAL := 0.0; (* State Transition Matrix A[4,5] *)
    A_4_6 : LREAL := 0.0; (* State Transition Matrix A[4,6] *)
    A_4_7 : LREAL := 0.0; (* State Transition Matrix A[4,7] *)
    A_4_8 : LREAL := 0.0; (* State Transition Matrix A[4,8] *)
    A_5_1 : LREAL := 0.0; (* State Transition Matrix A[5,1] *)
    A_5_2 : LREAL := 0.0; (* State Transition Matrix A[5,2] *)
    A_5_3 : LREAL := 0.0; (* State Transition Matrix A[5,3] *)
    A_5_4 : LREAL := 0.0; (* State Transition Matrix A[5,4] *)
    A_5_5 : LREAL := 0.0; (* State Transition Matrix A[5,5] *)
    A_5_6 : LREAL := 0.0; (* State Transition Matrix A[5,6] *)
    A_5_7 : LREAL := 0.0; (* State Transition Matrix A[5,7] *)
    A_5_8 : LREAL := 0.0; (* State Transition Matrix A[5,8] *)
    A_6_1 : LREAL := 0.0; (* State Transition Matrix A[6,1] *)
    A_6_2 : LREAL := 0.0; (* State Transition Matrix A[6,2] *)
    A_6_3 : LREAL := 0.0; (* State Transition Matrix A[6,3] *)
    A_6_4 : LREAL := 0.0; (* State Transition Matrix A[6,4] *)
    A_6_5 : LREAL := 0.0; (* State Transition Matrix A[6,5] *)
    A_6_6 : LREAL := 0.0; (* State Transition Matrix A[6,6] *)
    A_6_7 : LREAL := 0.0; (* State Transition Matrix A[6,7] *)
    A_6_8 : LREAL := 0.0; (* State Transition Matrix A[6,8] *)
    A_7_1 : LREAL := 0.0; (* State Transition Matrix A[7,1] *)
    A_7_2 : LREAL := 0.0; (* State Transition Matrix A[7,2] *)
    A_7_3 : LREAL := 0.0; (* State Transition Matrix A[7,3] *)
    A_7_4 : LREAL := 0.0; (* State Transition Matrix A[7,4] *)
    A_7_5 : LREAL := 0.0; (* State Transition Matrix A[7,5] *)
    A_7_6 : LREAL := 0.0; (* State Transition Matrix A[7,6] *)
    A_7_7 : LREAL := 0.0; (* State Transition Matrix A[7,7] *)
    A_7_8 : LREAL := 0.0; (* State Transition Matrix A[7,8] *)
    A_8_1 : LREAL := 0.0; (* State Transition Matrix A[8,1] *)
    A_8_2 : LREAL := 0.0; (* State Transition Matrix A[8,2] *)
    A_8_3 : LREAL := 0.0; (* State Transition Matrix A[8,3] *)
    A_8_4 : LREAL := 0.0; (* State Transition Matrix A[8,4] *)
    A_8_5 : LREAL := 0.0; (* State Transition Matrix A[8,5] *)
    A_8_6 : LREAL := 0.0; (* State Transition Matrix A[8,6] *)
    A_8_7 : LREAL := 0.0; (* State Transition Matrix A[8,7] *)
    A_8_8 : LREAL := 0.0; (* State Transition Matrix A[8,8] *)
    B_1_1 : LREAL := 0.0; (* Input Coupling Matrix B[1,1] *)
    B_1_2 : LREAL := 0.0; (* Input Coupling Matrix B[1,2] *)
    B_1_3 : LREAL := 0.0; (* Input Coupling Matrix B[1,3] *)
    B_1_4 : LREAL := 0.0; (* Input Coupling Matrix B[1,4] *)
    B_1_5 : LREAL := 0.0; (* Input Coupling Matrix B[1,5] *)
    B_1_6 : LREAL := 0.0; (* Input Coupling Matrix B[1,6] *)
    B_1_7 : LREAL := 0.0; (* Input Coupling Matrix B[1,7] *)
    B_1_8 : LREAL := 0.0; (* Input Coupling Matrix B[1,8] *)
    B_2_1 : LREAL := 0.0; (* Input Coupling Matrix B[2,1] *)
    B_2_2 : LREAL := 0.0; (* Input Coupling Matrix B[2,2] *)
    B_2_3 : LREAL := 0.0; (* Input Coupling Matrix B[2,3] *)
    B_2_4 : LREAL := 0.0; (* Input Coupling Matrix B[2,4] *)
    B_2_5 : LREAL := 0.0; (* Input Coupling Matrix B[2,5] *)
    B_2_6 : LREAL := 0.0; (* Input Coupling Matrix B[2,6] *)
    B_2_7 : LREAL := 0.0; (* Input Coupling Matrix B[2,7] *)
    B_2_8 : LREAL := 0.0; (* Input Coupling Matrix B[2,8] *)
    B_3_1 : LREAL := 0.0; (* Input Coupling Matrix B[3,1] *)
    B_3_2 : LREAL := 0.0; (* Input Coupling Matrix B[3,2] *)
    B_3_3 : LREAL := 0.0; (* Input Coupling Matrix B[3,3] *)
    B_3_4 : LREAL := 0.0; (* Input Coupling Matrix B[3,4] *)
    B_3_5 : LREAL := 0.0; (* Input Coupling Matrix B[3,5] *)
    B_3_6 : LREAL := 0.0; (* Input Coupling Matrix B[3,6] *)
    B_3_7 : LREAL := 0.0; (* Input Coupling Matrix B[3,7] *)
    B_3_8 : LREAL := 0.0; (* Input Coupling Matrix B[3,8] *)
    B_4_1 : LREAL := 0.0; (* Input Coupling Matrix B[4,1] *)
    B_4_2 : LREAL := 0.0; (* Input Coupling Matrix B[4,2] *)
    B_4_3 : LREAL := 0.0; (* Input Coupling Matrix B[4,3] *)
    B_4_4 : LREAL := 0.0; (* Input Coupling Matrix B[4,4] *)
    B_4_5 : LREAL := 0.0; (* Input Coupling Matrix B[4,5] *)
    B_4_6 : LREAL := 0.0; (* Input Coupling Matrix B[4,6] *)
    B_4_7 : LREAL := 0.0; (* Input Coupling Matrix B[4,7] *)
    B_4_8 : LREAL := 0.0; (* Input Coupling Matrix B[4,8] *)
    B_5_1 : LREAL := 0.0; (* Input Coupling Matrix B[5,1] *)
    B_5_2 : LREAL := 0.0; (* Input Coupling Matrix B[5,2] *)
    B_5_3 : LREAL := 0.0; (* Input Coupling Matrix B[5,3] *)
    B_5_4 : LREAL := 0.0; (* Input Coupling Matrix B[5,4] *)
    B_5_5 : LREAL := 0.0; (* Input Coupling Matrix B[5,5] *)
    B_5_6 : LREAL := 0.0; (* Input Coupling Matrix B[5,6] *)
    B_5_7 : LREAL := 0.0; (* Input Coupling Matrix B[5,7] *)
    B_5_8 : LREAL := 0.0; (* Input Coupling Matrix B[5,8] *)
    B_6_1 : LREAL := 0.0; (* Input Coupling Matrix B[6,1] *)
    B_6_2 : LREAL := 0.0; (* Input Coupling Matrix B[6,2] *)
    B_6_3 : LREAL := 0.0; (* Input Coupling Matrix B[6,3] *)
    B_6_4 : LREAL := 0.0; (* Input Coupling Matrix B[6,4] *)
    B_6_5 : LREAL := 0.0; (* Input Coupling Matrix B[6,5] *)
    B_6_6 : LREAL := 0.0; (* Input Coupling Matrix B[6,6] *)
    B_6_7 : LREAL := 0.0; (* Input Coupling Matrix B[6,7] *)
    B_6_8 : LREAL := 0.0; (* Input Coupling Matrix B[6,8] *)
    B_7_1 : LREAL := 0.0; (* Input Coupling Matrix B[7,1] *)
    B_7_2 : LREAL := 0.0; (* Input Coupling Matrix B[7,2] *)
    B_7_3 : LREAL := 0.0; (* Input Coupling Matrix B[7,3] *)
    B_7_4 : LREAL := 0.0; (* Input Coupling Matrix B[7,4] *)
    B_7_5 : LREAL := 0.0; (* Input Coupling Matrix B[7,5] *)
    B_7_6 : LREAL := 0.0; (* Input Coupling Matrix B[7,6] *)
    B_7_7 : LREAL := 0.0; (* Input Coupling Matrix B[7,7] *)
    B_7_8 : LREAL := 0.0; (* Input Coupling Matrix B[7,8] *)
    B_8_1 : LREAL := 0.0; (* Input Coupling Matrix B[8,1] *)
    B_8_2 : LREAL := 0.0; (* Input Coupling Matrix B[8,2] *)
    B_8_3 : LREAL := 0.0; (* Input Coupling Matrix B[8,3] *)
    B_8_4 : LREAL := 0.0; (* Input Coupling Matrix B[8,4] *)
    B_8_5 : LREAL := 0.0; (* Input Coupling Matrix B[8,5] *)
    B_8_6 : LREAL := 0.0; (* Input Coupling Matrix B[8,6] *)
    B_8_7 : LREAL := 0.0; (* Input Coupling Matrix B[8,7] *)
    B_8_8 : LREAL := 0.0; (* Input Coupling Matrix B[8,8] *)
    C_1_1 : LREAL := 0.0; (* Output Observation Matrix C[1,1] *)
    C_1_2 : LREAL := 0.0; (* Output Observation Matrix C[1,2] *)
    C_1_3 : LREAL := 0.0; (* Output Observation Matrix C[1,3] *)
    C_1_4 : LREAL := 0.0; (* Output Observation Matrix C[1,4] *)
    C_1_5 : LREAL := 0.0; (* Output Observation Matrix C[1,5] *)
    C_1_6 : LREAL := 0.0; (* Output Observation Matrix C[1,6] *)
    C_1_7 : LREAL := 0.0; (* Output Observation Matrix C[1,7] *)
    C_1_8 : LREAL := 0.0; (* Output Observation Matrix C[1,8] *)
    C_2_1 : LREAL := 0.0; (* Output Observation Matrix C[2,1] *)
    C_2_2 : LREAL := 0.0; (* Output Observation Matrix C[2,2] *)
    C_2_3 : LREAL := 0.0; (* Output Observation Matrix C[2,3] *)
    C_2_4 : LREAL := 0.0; (* Output Observation Matrix C[2,4] *)
    C_2_5 : LREAL := 0.0; (* Output Observation Matrix C[2,5] *)
    C_2_6 : LREAL := 0.0; (* Output Observation Matrix C[2,6] *)
    C_2_7 : LREAL := 0.0; (* Output Observation Matrix C[2,7] *)
    C_2_8 : LREAL := 0.0; (* Output Observation Matrix C[2,8] *)
    C_3_1 : LREAL := 0.0; (* Output Observation Matrix C[3,1] *)
    C_3_2 : LREAL := 0.0; (* Output Observation Matrix C[3,2] *)
    C_3_3 : LREAL := 0.0; (* Output Observation Matrix C[3,3] *)
    C_3_4 : LREAL := 0.0; (* Output Observation Matrix C[3,4] *)
    C_3_5 : LREAL := 0.0; (* Output Observation Matrix C[3,5] *)
    C_3_6 : LREAL := 0.0; (* Output Observation Matrix C[3,6] *)
    C_3_7 : LREAL := 0.0; (* Output Observation Matrix C[3,7] *)
    C_3_8 : LREAL := 0.0; (* Output Observation Matrix C[3,8] *)
    C_4_1 : LREAL := 0.0; (* Output Observation Matrix C[4,1] *)
    C_4_2 : LREAL := 0.0; (* Output Observation Matrix C[4,2] *)
    C_4_3 : LREAL := 0.0; (* Output Observation Matrix C[4,3] *)
    C_4_4 : LREAL := 0.0; (* Output Observation Matrix C[4,4] *)
    C_4_5 : LREAL := 0.0; (* Output Observation Matrix C[4,5] *)
    C_4_6 : LREAL := 0.0; (* Output Observation Matrix C[4,6] *)
    C_4_7 : LREAL := 0.0; (* Output Observation Matrix C[4,7] *)
    C_4_8 : LREAL := 0.0; (* Output Observation Matrix C[4,8] *)
    C_5_1 : LREAL := 0.0; (* Output Observation Matrix C[5,1] *)
    C_5_2 : LREAL := 0.0; (* Output Observation Matrix C[5,2] *)
    C_5_3 : LREAL := 0.0; (* Output Observation Matrix C[5,3] *)
    C_5_4 : LREAL := 0.0; (* Output Observation Matrix C[5,4] *)
    C_5_5 : LREAL := 0.0; (* Output Observation Matrix C[5,5] *)
    C_5_6 : LREAL := 0.0; (* Output Observation Matrix C[5,6] *)
    C_5_7 : LREAL := 0.0; (* Output Observation Matrix C[5,7] *)
    C_5_8 : LREAL := 0.0; (* Output Observation Matrix C[5,8] *)
    C_6_1 : LREAL := 0.0; (* Output Observation Matrix C[6,1] *)
    C_6_2 : LREAL := 0.0; (* Output Observation Matrix C[6,2] *)
    C_6_3 : LREAL := 0.0; (* Output Observation Matrix C[6,3] *)
    C_6_4 : LREAL := 0.0; (* Output Observation Matrix C[6,4] *)
    C_6_5 : LREAL := 0.0; (* Output Observation Matrix C[6,5] *)
    C_6_6 : LREAL := 0.0; (* Output Observation Matrix C[6,6] *)
    C_6_7 : LREAL := 0.0; (* Output Observation Matrix C[6,7] *)
    C_6_8 : LREAL := 0.0; (* Output Observation Matrix C[6,8] *)
    C_7_1 : LREAL := 0.0; (* Output Observation Matrix C[7,1] *)
    C_7_2 : LREAL := 0.0; (* Output Observation Matrix C[7,2] *)
    C_7_3 : LREAL := 0.0; (* Output Observation Matrix C[7,3] *)
    C_7_4 : LREAL := 0.0; (* Output Observation Matrix C[7,4] *)
    C_7_5 : LREAL := 0.0; (* Output Observation Matrix C[7,5] *)
    C_7_6 : LREAL := 0.0; (* Output Observation Matrix C[7,6] *)
    C_7_7 : LREAL := 0.0; (* Output Observation Matrix C[7,7] *)
    C_7_8 : LREAL := 0.0; (* Output Observation Matrix C[7,8] *)
    C_8_1 : LREAL := 0.0; (* Output Observation Matrix C[8,1] *)
    C_8_2 : LREAL := 0.0; (* Output Observation Matrix C[8,2] *)
    C_8_3 : LREAL := 0.0; (* Output Observation Matrix C[8,3] *)
    C_8_4 : LREAL := 0.0; (* Output Observation Matrix C[8,4] *)
    C_8_5 : LREAL := 0.0; (* Output Observation Matrix C[8,5] *)
    C_8_6 : LREAL := 0.0; (* Output Observation Matrix C[8,6] *)
    C_8_7 : LREAL := 0.0; (* Output Observation Matrix C[8,7] *)
    C_8_8 : LREAL := 0.0; (* Output Observation Matrix C[8,8] *)
    D_1_1 : LREAL := 0.0; (* Direct Feedthrough Matrix D[1,1] *)
    D_1_2 : LREAL := 0.0; (* Direct Feedthrough Matrix D[1,2] *)
    D_1_3 : LREAL := 0.0; (* Direct Feedthrough Matrix D[1,3] *)
    D_1_4 : LREAL := 0.0; (* Direct Feedthrough Matrix D[1,4] *)
    D_1_5 : LREAL := 0.0; (* Direct Feedthrough Matrix D[1,5] *)
    D_1_6 : LREAL := 0.0; (* Direct Feedthrough Matrix D[1,6] *)
    D_1_7 : LREAL := 0.0; (* Direct Feedthrough Matrix D[1,7] *)
    D_1_8 : LREAL := 0.0; (* Direct Feedthrough Matrix D[1,8] *)
    D_2_1 : LREAL := 0.0; (* Direct Feedthrough Matrix D[2,1] *)
    D_2_2 : LREAL := 0.0; (* Direct Feedthrough Matrix D[2,2] *)
    D_2_3 : LREAL := 0.0; (* Direct Feedthrough Matrix D[2,3] *)
    D_2_4 : LREAL := 0.0; (* Direct Feedthrough Matrix D[2,4] *)
    D_2_5 : LREAL := 0.0; (* Direct Feedthrough Matrix D[2,5] *)
    D_2_6 : LREAL := 0.0; (* Direct Feedthrough Matrix D[2,6] *)
    D_2_7 : LREAL := 0.0; (* Direct Feedthrough Matrix D[2,7] *)
    D_2_8 : LREAL := 0.0; (* Direct Feedthrough Matrix D[2,8] *)
    D_3_1 : LREAL := 0.0; (* Direct Feedthrough Matrix D[3,1] *)
    D_3_2 : LREAL := 0.0; (* Direct Feedthrough Matrix D[3,2] *)
    D_3_3 : LREAL := 0.0; (* Direct Feedthrough Matrix D[3,3] *)
    D_3_4 : LREAL := 0.0; (* Direct Feedthrough Matrix D[3,4] *)
    D_3_5 : LREAL := 0.0; (* Direct Feedthrough Matrix D[3,5] *)
    D_3_6 : LREAL := 0.0; (* Direct Feedthrough Matrix D[3,6] *)
    D_3_7 : LREAL := 0.0; (* Direct Feedthrough Matrix D[3,7] *)
    D_3_8 : LREAL := 0.0; (* Direct Feedthrough Matrix D[3,8] *)
    D_4_1 : LREAL := 0.0; (* Direct Feedthrough Matrix D[4,1] *)
    D_4_2 : LREAL := 0.0; (* Direct Feedthrough Matrix D[4,2] *)
    D_4_3 : LREAL := 0.0; (* Direct Feedthrough Matrix D[4,3] *)
    D_4_4 : LREAL := 0.0; (* Direct Feedthrough Matrix D[4,4] *)
    D_4_5 : LREAL := 0.0; (* Direct Feedthrough Matrix D[4,5] *)
    D_4_6 : LREAL := 0.0; (* Direct Feedthrough Matrix D[4,6] *)
    D_4_7 : LREAL := 0.0; (* Direct Feedthrough Matrix D[4,7] *)
    D_4_8 : LREAL := 0.0; (* Direct Feedthrough Matrix D[4,8] *)
    D_5_1 : LREAL := 0.0; (* Direct Feedthrough Matrix D[5,1] *)
    D_5_2 : LREAL := 0.0; (* Direct Feedthrough Matrix D[5,2] *)
    D_5_3 : LREAL := 0.0; (* Direct Feedthrough Matrix D[5,3] *)
    D_5_4 : LREAL := 0.0; (* Direct Feedthrough Matrix D[5,4] *)
    D_5_5 : LREAL := 0.0; (* Direct Feedthrough Matrix D[5,5] *)
    D_5_6 : LREAL := 0.0; (* Direct Feedthrough Matrix D[5,6] *)
    D_5_7 : LREAL := 0.0; (* Direct Feedthrough Matrix D[5,7] *)
    D_5_8 : LREAL := 0.0; (* Direct Feedthrough Matrix D[5,8] *)
    D_6_1 : LREAL := 0.0; (* Direct Feedthrough Matrix D[6,1] *)
    D_6_2 : LREAL := 0.0; (* Direct Feedthrough Matrix D[6,2] *)
    D_6_3 : LREAL := 0.0; (* Direct Feedthrough Matrix D[6,3] *)
    D_6_4 : LREAL := 0.0; (* Direct Feedthrough Matrix D[6,4] *)
    D_6_5 : LREAL := 0.0; (* Direct Feedthrough Matrix D[6,5] *)
    D_6_6 : LREAL := 0.0; (* Direct Feedthrough Matrix D[6,6] *)
    D_6_7 : LREAL := 0.0; (* Direct Feedthrough Matrix D[6,7] *)
    D_6_8 : LREAL := 0.0; (* Direct Feedthrough Matrix D[6,8] *)
    D_7_1 : LREAL := 0.0; (* Direct Feedthrough Matrix D[7,1] *)
    D_7_2 : LREAL := 0.0; (* Direct Feedthrough Matrix D[7,2] *)
    D_7_3 : LREAL := 0.0; (* Direct Feedthrough Matrix D[7,3] *)
    D_7_4 : LREAL := 0.0; (* Direct Feedthrough Matrix D[7,4] *)
    D_7_5 : LREAL := 0.0; (* Direct Feedthrough Matrix D[7,5] *)
    D_7_6 : LREAL := 0.0; (* Direct Feedthrough Matrix D[7,6] *)
    D_7_7 : LREAL := 0.0; (* Direct Feedthrough Matrix D[7,7] *)
    D_7_8 : LREAL := 0.0; (* Direct Feedthrough Matrix D[7,8] *)
    D_8_1 : LREAL := 0.0; (* Direct Feedthrough Matrix D[8,1] *)
    D_8_2 : LREAL := 0.0; (* Direct Feedthrough Matrix D[8,2] *)
    D_8_3 : LREAL := 0.0; (* Direct Feedthrough Matrix D[8,3] *)
    D_8_4 : LREAL := 0.0; (* Direct Feedthrough Matrix D[8,4] *)
    D_8_5 : LREAL := 0.0; (* Direct Feedthrough Matrix D[8,5] *)
    D_8_6 : LREAL := 0.0; (* Direct Feedthrough Matrix D[8,6] *)
    D_8_7 : LREAL := 0.0; (* Direct Feedthrough Matrix D[8,7] *)
    D_8_8 : LREAL := 0.0; (* Direct Feedthrough Matrix D[8,8] *)
    L_1_1 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[1,1] *)
    L_1_2 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[1,2] *)
    L_1_3 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[1,3] *)
    L_1_4 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[1,4] *)
    L_1_5 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[1,5] *)
    L_1_6 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[1,6] *)
    L_1_7 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[1,7] *)
    L_1_8 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[1,8] *)
    L_2_1 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[2,1] *)
    L_2_2 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[2,2] *)
    L_2_3 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[2,3] *)
    L_2_4 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[2,4] *)
    L_2_5 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[2,5] *)
    L_2_6 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[2,6] *)
    L_2_7 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[2,7] *)
    L_2_8 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[2,8] *)
    L_3_1 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[3,1] *)
    L_3_2 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[3,2] *)
    L_3_3 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[3,3] *)
    L_3_4 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[3,4] *)
    L_3_5 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[3,5] *)
    L_3_6 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[3,6] *)
    L_3_7 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[3,7] *)
    L_3_8 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[3,8] *)
    L_4_1 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[4,1] *)
    L_4_2 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[4,2] *)
    L_4_3 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[4,3] *)
    L_4_4 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[4,4] *)
    L_4_5 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[4,5] *)
    L_4_6 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[4,6] *)
    L_4_7 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[4,7] *)
    L_4_8 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[4,8] *)
    L_5_1 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[5,1] *)
    L_5_2 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[5,2] *)
    L_5_3 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[5,3] *)
    L_5_4 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[5,4] *)
    L_5_5 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[5,5] *)
    L_5_6 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[5,6] *)
    L_5_7 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[5,7] *)
    L_5_8 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[5,8] *)
    L_6_1 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[6,1] *)
    L_6_2 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[6,2] *)
    L_6_3 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[6,3] *)
    L_6_4 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[6,4] *)
    L_6_5 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[6,5] *)
    L_6_6 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[6,6] *)
    L_6_7 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[6,7] *)
    L_6_8 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[6,8] *)
    L_7_1 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[7,1] *)
    L_7_2 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[7,2] *)
    L_7_3 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[7,3] *)
    L_7_4 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[7,4] *)
    L_7_5 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[7,5] *)
    L_7_6 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[7,6] *)
    L_7_7 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[7,7] *)
    L_7_8 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[7,8] *)
    L_8_1 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[8,1] *)
    L_8_2 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[8,2] *)
    L_8_3 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[8,3] *)
    L_8_4 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[8,4] *)
    L_8_5 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[8,5] *)
    L_8_6 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[8,6] *)
    L_8_7 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[8,7] *)
    L_8_8 : LREAL := 0.0; (* Luenberger Observer Gain Matrix L[8,8] *)

    (* State Observer Vectors (x_hat, x_next, y_hat, y_meas, e_innov, u_act) *)
    x_hat_1 : LREAL := 0.0; x_next_1 : LREAL := 0.0; y_hat_1 : LREAL := 0.0; y_meas_1 : LREAL := 0.0; e_innov_1 : LREAL := 0.0; u_act_1 : LREAL := 0.0;
    x_hat_2 : LREAL := 0.0; x_next_2 : LREAL := 0.0; y_hat_2 : LREAL := 0.0; y_meas_2 : LREAL := 0.0; e_innov_2 : LREAL := 0.0; u_act_2 : LREAL := 0.0;
    x_hat_3 : LREAL := 0.0; x_next_3 : LREAL := 0.0; y_hat_3 : LREAL := 0.0; y_meas_3 : LREAL := 0.0; e_innov_3 : LREAL := 0.0; u_act_3 : LREAL := 0.0;
    x_hat_4 : LREAL := 0.0; x_next_4 : LREAL := 0.0; y_hat_4 : LREAL := 0.0; y_meas_4 : LREAL := 0.0; e_innov_4 : LREAL := 0.0; u_act_4 : LREAL := 0.0;
    x_hat_5 : LREAL := 0.0; x_next_5 : LREAL := 0.0; y_hat_5 : LREAL := 0.0; y_meas_5 : LREAL := 0.0; e_innov_5 : LREAL := 0.0; u_act_5 : LREAL := 0.0;
    x_hat_6 : LREAL := 0.0; x_next_6 : LREAL := 0.0; y_hat_6 : LREAL := 0.0; y_meas_6 : LREAL := 0.0; e_innov_6 : LREAL := 0.0; u_act_6 : LREAL := 0.0;
    x_hat_7 : LREAL := 0.0; x_next_7 : LREAL := 0.0; y_hat_7 : LREAL := 0.0; y_meas_7 : LREAL := 0.0; e_innov_7 : LREAL := 0.0; u_act_7 : LREAL := 0.0;
    x_hat_8 : LREAL := 0.0; x_next_8 : LREAL := 0.0; y_hat_8 : LREAL := 0.0; y_meas_8 : LREAL := 0.0; e_innov_8 : LREAL := 0.0; u_act_8 : LREAL := 0.0;

    (* --- 3. Receding-Horizon MPC (N=8) Unrolled Variables --- *)
    Q_w_1 : LREAL := 1.0; R_w_1 : LREAL := 0.1; P_w_1 : LREAL := 2.0; S_w_1 : LREAL := 0.5;
    u_min_1 : LREAL := -100.0; u_max_1 : LREAL := 100.0; du_max_1 : LREAL := 15.0;
    Q_w_2 : LREAL := 1.0; R_w_2 : LREAL := 0.1; P_w_2 : LREAL := 2.0; S_w_2 : LREAL := 0.5;
    u_min_2 : LREAL := -100.0; u_max_2 : LREAL := 100.0; du_max_2 : LREAL := 15.0;
    Q_w_3 : LREAL := 1.0; R_w_3 : LREAL := 0.1; P_w_3 : LREAL := 2.0; S_w_3 : LREAL := 0.5;
    u_min_3 : LREAL := -100.0; u_max_3 : LREAL := 100.0; du_max_3 : LREAL := 15.0;
    Q_w_4 : LREAL := 1.0; R_w_4 : LREAL := 0.1; P_w_4 : LREAL := 2.0; S_w_4 : LREAL := 0.5;
    u_min_4 : LREAL := -100.0; u_max_4 : LREAL := 100.0; du_max_4 : LREAL := 15.0;
    Q_w_5 : LREAL := 1.0; R_w_5 : LREAL := 0.1; P_w_5 : LREAL := 2.0; S_w_5 : LREAL := 0.5;
    u_min_5 : LREAL := -100.0; u_max_5 : LREAL := 100.0; du_max_5 : LREAL := 15.0;
    Q_w_6 : LREAL := 1.0; R_w_6 : LREAL := 0.1; P_w_6 : LREAL := 2.0; S_w_6 : LREAL := 0.5;
    u_min_6 : LREAL := -100.0; u_max_6 : LREAL := 100.0; du_max_6 : LREAL := 15.0;
    Q_w_7 : LREAL := 1.0; R_w_7 : LREAL := 0.1; P_w_7 : LREAL := 2.0; S_w_7 : LREAL := 0.5;
    u_min_7 : LREAL := -100.0; u_max_7 : LREAL := 100.0; du_max_7 : LREAL := 15.0;
    Q_w_8 : LREAL := 1.0; R_w_8 : LREAL := 0.1; P_w_8 : LREAL := 2.0; S_w_8 : LREAL := 0.5;
    u_min_8 : LREAL := -100.0; u_max_8 : LREAL := 100.0; du_max_8 : LREAL := 15.0;
    rMPC_AlphaStep                  : LREAL := 0.0085;  (* PGD Optimization Descent Step Size [-]                  *)
    d_ecc_dist_1                    : LREAL := 0.0;     (* Eccentric Disturbance Force Coupling -> State 2 [mm/s]  *)
    d_ecc_dist_3                    : LREAL := 0.0;     (* Eccentric Disturbance Roll Torque -> State 4 [mrad/s]   *)
    d_ecc_dist_5                    : LREAL := 0.0;     (* Eccentric Disturbance Pitch Torque -> State 6 [mrad/s]  *)
    d_therm_dist_8                  : LREAL := 0.0;     (* Billet Contact Heat Transfer -> State 8 [deg C]         *)
    x_k0_1 : LREAL := 0.0; x_ref_k0_1 : LREAL := 0.0; lam_k0_1 : LREAL := 0.0;
    x_k0_2 : LREAL := 0.0; x_ref_k0_2 : LREAL := 0.0; lam_k0_2 : LREAL := 0.0;
    x_k0_3 : LREAL := 0.0; x_ref_k0_3 : LREAL := 0.0; lam_k0_3 : LREAL := 0.0;
    x_k0_4 : LREAL := 0.0; x_ref_k0_4 : LREAL := 0.0; lam_k0_4 : LREAL := 0.0;
    x_k0_5 : LREAL := 0.0; x_ref_k0_5 : LREAL := 0.0; lam_k0_5 : LREAL := 0.0;
    x_k0_6 : LREAL := 0.0; x_ref_k0_6 : LREAL := 0.0; lam_k0_6 : LREAL := 0.0;
    x_k0_7 : LREAL := 0.0; x_ref_k0_7 : LREAL := 0.0; lam_k0_7 : LREAL := 0.0;
    x_k0_8 : LREAL := 0.0; x_ref_k0_8 : LREAL := 0.0; lam_k0_8 : LREAL := 0.0;
    x_k1_1 : LREAL := 0.0; x_ref_k1_1 : LREAL := 0.0; lam_k1_1 : LREAL := 0.0;
    x_k1_2 : LREAL := 0.0; x_ref_k1_2 : LREAL := 0.0; lam_k1_2 : LREAL := 0.0;
    x_k1_3 : LREAL := 0.0; x_ref_k1_3 : LREAL := 0.0; lam_k1_3 : LREAL := 0.0;
    x_k1_4 : LREAL := 0.0; x_ref_k1_4 : LREAL := 0.0; lam_k1_4 : LREAL := 0.0;
    x_k1_5 : LREAL := 0.0; x_ref_k1_5 : LREAL := 0.0; lam_k1_5 : LREAL := 0.0;
    x_k1_6 : LREAL := 0.0; x_ref_k1_6 : LREAL := 0.0; lam_k1_6 : LREAL := 0.0;
    x_k1_7 : LREAL := 0.0; x_ref_k1_7 : LREAL := 0.0; lam_k1_7 : LREAL := 0.0;
    x_k1_8 : LREAL := 0.0; x_ref_k1_8 : LREAL := 0.0; lam_k1_8 : LREAL := 0.0;
    x_k2_1 : LREAL := 0.0; x_ref_k2_1 : LREAL := 0.0; lam_k2_1 : LREAL := 0.0;
    x_k2_2 : LREAL := 0.0; x_ref_k2_2 : LREAL := 0.0; lam_k2_2 : LREAL := 0.0;
    x_k2_3 : LREAL := 0.0; x_ref_k2_3 : LREAL := 0.0; lam_k2_3 : LREAL := 0.0;
    x_k2_4 : LREAL := 0.0; x_ref_k2_4 : LREAL := 0.0; lam_k2_4 : LREAL := 0.0;
    x_k2_5 : LREAL := 0.0; x_ref_k2_5 : LREAL := 0.0; lam_k2_5 : LREAL := 0.0;
    x_k2_6 : LREAL := 0.0; x_ref_k2_6 : LREAL := 0.0; lam_k2_6 : LREAL := 0.0;
    x_k2_7 : LREAL := 0.0; x_ref_k2_7 : LREAL := 0.0; lam_k2_7 : LREAL := 0.0;
    x_k2_8 : LREAL := 0.0; x_ref_k2_8 : LREAL := 0.0; lam_k2_8 : LREAL := 0.0;
    x_k3_1 : LREAL := 0.0; x_ref_k3_1 : LREAL := 0.0; lam_k3_1 : LREAL := 0.0;
    x_k3_2 : LREAL := 0.0; x_ref_k3_2 : LREAL := 0.0; lam_k3_2 : LREAL := 0.0;
    x_k3_3 : LREAL := 0.0; x_ref_k3_3 : LREAL := 0.0; lam_k3_3 : LREAL := 0.0;
    x_k3_4 : LREAL := 0.0; x_ref_k3_4 : LREAL := 0.0; lam_k3_4 : LREAL := 0.0;
    x_k3_5 : LREAL := 0.0; x_ref_k3_5 : LREAL := 0.0; lam_k3_5 : LREAL := 0.0;
    x_k3_6 : LREAL := 0.0; x_ref_k3_6 : LREAL := 0.0; lam_k3_6 : LREAL := 0.0;
    x_k3_7 : LREAL := 0.0; x_ref_k3_7 : LREAL := 0.0; lam_k3_7 : LREAL := 0.0;
    x_k3_8 : LREAL := 0.0; x_ref_k3_8 : LREAL := 0.0; lam_k3_8 : LREAL := 0.0;
    x_k4_1 : LREAL := 0.0; x_ref_k4_1 : LREAL := 0.0; lam_k4_1 : LREAL := 0.0;
    x_k4_2 : LREAL := 0.0; x_ref_k4_2 : LREAL := 0.0; lam_k4_2 : LREAL := 0.0;
    x_k4_3 : LREAL := 0.0; x_ref_k4_3 : LREAL := 0.0; lam_k4_3 : LREAL := 0.0;
    x_k4_4 : LREAL := 0.0; x_ref_k4_4 : LREAL := 0.0; lam_k4_4 : LREAL := 0.0;
    x_k4_5 : LREAL := 0.0; x_ref_k4_5 : LREAL := 0.0; lam_k4_5 : LREAL := 0.0;
    x_k4_6 : LREAL := 0.0; x_ref_k4_6 : LREAL := 0.0; lam_k4_6 : LREAL := 0.0;
    x_k4_7 : LREAL := 0.0; x_ref_k4_7 : LREAL := 0.0; lam_k4_7 : LREAL := 0.0;
    x_k4_8 : LREAL := 0.0; x_ref_k4_8 : LREAL := 0.0; lam_k4_8 : LREAL := 0.0;
    x_k5_1 : LREAL := 0.0; x_ref_k5_1 : LREAL := 0.0; lam_k5_1 : LREAL := 0.0;
    x_k5_2 : LREAL := 0.0; x_ref_k5_2 : LREAL := 0.0; lam_k5_2 : LREAL := 0.0;
    x_k5_3 : LREAL := 0.0; x_ref_k5_3 : LREAL := 0.0; lam_k5_3 : LREAL := 0.0;
    x_k5_4 : LREAL := 0.0; x_ref_k5_4 : LREAL := 0.0; lam_k5_4 : LREAL := 0.0;
    x_k5_5 : LREAL := 0.0; x_ref_k5_5 : LREAL := 0.0; lam_k5_5 : LREAL := 0.0;
    x_k5_6 : LREAL := 0.0; x_ref_k5_6 : LREAL := 0.0; lam_k5_6 : LREAL := 0.0;
    x_k5_7 : LREAL := 0.0; x_ref_k5_7 : LREAL := 0.0; lam_k5_7 : LREAL := 0.0;
    x_k5_8 : LREAL := 0.0; x_ref_k5_8 : LREAL := 0.0; lam_k5_8 : LREAL := 0.0;
    x_k6_1 : LREAL := 0.0; x_ref_k6_1 : LREAL := 0.0; lam_k6_1 : LREAL := 0.0;
    x_k6_2 : LREAL := 0.0; x_ref_k6_2 : LREAL := 0.0; lam_k6_2 : LREAL := 0.0;
    x_k6_3 : LREAL := 0.0; x_ref_k6_3 : LREAL := 0.0; lam_k6_3 : LREAL := 0.0;
    x_k6_4 : LREAL := 0.0; x_ref_k6_4 : LREAL := 0.0; lam_k6_4 : LREAL := 0.0;
    x_k6_5 : LREAL := 0.0; x_ref_k6_5 : LREAL := 0.0; lam_k6_5 : LREAL := 0.0;
    x_k6_6 : LREAL := 0.0; x_ref_k6_6 : LREAL := 0.0; lam_k6_6 : LREAL := 0.0;
    x_k6_7 : LREAL := 0.0; x_ref_k6_7 : LREAL := 0.0; lam_k6_7 : LREAL := 0.0;
    x_k6_8 : LREAL := 0.0; x_ref_k6_8 : LREAL := 0.0; lam_k6_8 : LREAL := 0.0;
    x_k7_1 : LREAL := 0.0; x_ref_k7_1 : LREAL := 0.0; lam_k7_1 : LREAL := 0.0;
    x_k7_2 : LREAL := 0.0; x_ref_k7_2 : LREAL := 0.0; lam_k7_2 : LREAL := 0.0;
    x_k7_3 : LREAL := 0.0; x_ref_k7_3 : LREAL := 0.0; lam_k7_3 : LREAL := 0.0;
    x_k7_4 : LREAL := 0.0; x_ref_k7_4 : LREAL := 0.0; lam_k7_4 : LREAL := 0.0;
    x_k7_5 : LREAL := 0.0; x_ref_k7_5 : LREAL := 0.0; lam_k7_5 : LREAL := 0.0;
    x_k7_6 : LREAL := 0.0; x_ref_k7_6 : LREAL := 0.0; lam_k7_6 : LREAL := 0.0;
    x_k7_7 : LREAL := 0.0; x_ref_k7_7 : LREAL := 0.0; lam_k7_7 : LREAL := 0.0;
    x_k7_8 : LREAL := 0.0; x_ref_k7_8 : LREAL := 0.0; lam_k7_8 : LREAL := 0.0;
    x_k8_1 : LREAL := 0.0; x_ref_k8_1 : LREAL := 0.0; lam_k8_1 : LREAL := 0.0;
    x_k8_2 : LREAL := 0.0; x_ref_k8_2 : LREAL := 0.0; lam_k8_2 : LREAL := 0.0;
    x_k8_3 : LREAL := 0.0; x_ref_k8_3 : LREAL := 0.0; lam_k8_3 : LREAL := 0.0;
    x_k8_4 : LREAL := 0.0; x_ref_k8_4 : LREAL := 0.0; lam_k8_4 : LREAL := 0.0;
    x_k8_5 : LREAL := 0.0; x_ref_k8_5 : LREAL := 0.0; lam_k8_5 : LREAL := 0.0;
    x_k8_6 : LREAL := 0.0; x_ref_k8_6 : LREAL := 0.0; lam_k8_6 : LREAL := 0.0;
    x_k8_7 : LREAL := 0.0; x_ref_k8_7 : LREAL := 0.0; lam_k8_7 : LREAL := 0.0;
    x_k8_8 : LREAL := 0.0; x_ref_k8_8 : LREAL := 0.0; lam_k8_8 : LREAL := 0.0;
    u_k0_1 : LREAL := 0.0; u_ref_k0_1 : LREAL := 0.0; grad_k0_1 : LREAL := 0.0;
    u_k0_2 : LREAL := 0.0; u_ref_k0_2 : LREAL := 0.0; grad_k0_2 : LREAL := 0.0;
    u_k0_3 : LREAL := 0.0; u_ref_k0_3 : LREAL := 0.0; grad_k0_3 : LREAL := 0.0;
    u_k0_4 : LREAL := 0.0; u_ref_k0_4 : LREAL := 0.0; grad_k0_4 : LREAL := 0.0;
    u_k0_5 : LREAL := 0.0; u_ref_k0_5 : LREAL := 0.0; grad_k0_5 : LREAL := 0.0;
    u_k0_6 : LREAL := 0.0; u_ref_k0_6 : LREAL := 0.0; grad_k0_6 : LREAL := 0.0;
    u_k0_7 : LREAL := 0.0; u_ref_k0_7 : LREAL := 0.0; grad_k0_7 : LREAL := 0.0;
    u_k0_8 : LREAL := 0.0; u_ref_k0_8 : LREAL := 0.0; grad_k0_8 : LREAL := 0.0;
    u_k1_1 : LREAL := 0.0; u_ref_k1_1 : LREAL := 0.0; grad_k1_1 : LREAL := 0.0;
    u_k1_2 : LREAL := 0.0; u_ref_k1_2 : LREAL := 0.0; grad_k1_2 : LREAL := 0.0;
    u_k1_3 : LREAL := 0.0; u_ref_k1_3 : LREAL := 0.0; grad_k1_3 : LREAL := 0.0;
    u_k1_4 : LREAL := 0.0; u_ref_k1_4 : LREAL := 0.0; grad_k1_4 : LREAL := 0.0;
    u_k1_5 : LREAL := 0.0; u_ref_k1_5 : LREAL := 0.0; grad_k1_5 : LREAL := 0.0;
    u_k1_6 : LREAL := 0.0; u_ref_k1_6 : LREAL := 0.0; grad_k1_6 : LREAL := 0.0;
    u_k1_7 : LREAL := 0.0; u_ref_k1_7 : LREAL := 0.0; grad_k1_7 : LREAL := 0.0;
    u_k1_8 : LREAL := 0.0; u_ref_k1_8 : LREAL := 0.0; grad_k1_8 : LREAL := 0.0;
    u_k2_1 : LREAL := 0.0; u_ref_k2_1 : LREAL := 0.0; grad_k2_1 : LREAL := 0.0;
    u_k2_2 : LREAL := 0.0; u_ref_k2_2 : LREAL := 0.0; grad_k2_2 : LREAL := 0.0;
    u_k2_3 : LREAL := 0.0; u_ref_k2_3 : LREAL := 0.0; grad_k2_3 : LREAL := 0.0;
    u_k2_4 : LREAL := 0.0; u_ref_k2_4 : LREAL := 0.0; grad_k2_4 : LREAL := 0.0;
    u_k2_5 : LREAL := 0.0; u_ref_k2_5 : LREAL := 0.0; grad_k2_5 : LREAL := 0.0;
    u_k2_6 : LREAL := 0.0; u_ref_k2_6 : LREAL := 0.0; grad_k2_6 : LREAL := 0.0;
    u_k2_7 : LREAL := 0.0; u_ref_k2_7 : LREAL := 0.0; grad_k2_7 : LREAL := 0.0;
    u_k2_8 : LREAL := 0.0; u_ref_k2_8 : LREAL := 0.0; grad_k2_8 : LREAL := 0.0;
    u_k3_1 : LREAL := 0.0; u_ref_k3_1 : LREAL := 0.0; grad_k3_1 : LREAL := 0.0;
    u_k3_2 : LREAL := 0.0; u_ref_k3_2 : LREAL := 0.0; grad_k3_2 : LREAL := 0.0;
    u_k3_3 : LREAL := 0.0; u_ref_k3_3 : LREAL := 0.0; grad_k3_3 : LREAL := 0.0;
    u_k3_4 : LREAL := 0.0; u_ref_k3_4 : LREAL := 0.0; grad_k3_4 : LREAL := 0.0;
    u_k3_5 : LREAL := 0.0; u_ref_k3_5 : LREAL := 0.0; grad_k3_5 : LREAL := 0.0;
    u_k3_6 : LREAL := 0.0; u_ref_k3_6 : LREAL := 0.0; grad_k3_6 : LREAL := 0.0;
    u_k3_7 : LREAL := 0.0; u_ref_k3_7 : LREAL := 0.0; grad_k3_7 : LREAL := 0.0;
    u_k3_8 : LREAL := 0.0; u_ref_k3_8 : LREAL := 0.0; grad_k3_8 : LREAL := 0.0;
    u_k4_1 : LREAL := 0.0; u_ref_k4_1 : LREAL := 0.0; grad_k4_1 : LREAL := 0.0;
    u_k4_2 : LREAL := 0.0; u_ref_k4_2 : LREAL := 0.0; grad_k4_2 : LREAL := 0.0;
    u_k4_3 : LREAL := 0.0; u_ref_k4_3 : LREAL := 0.0; grad_k4_3 : LREAL := 0.0;
    u_k4_4 : LREAL := 0.0; u_ref_k4_4 : LREAL := 0.0; grad_k4_4 : LREAL := 0.0;
    u_k4_5 : LREAL := 0.0; u_ref_k4_5 : LREAL := 0.0; grad_k4_5 : LREAL := 0.0;
    u_k4_6 : LREAL := 0.0; u_ref_k4_6 : LREAL := 0.0; grad_k4_6 : LREAL := 0.0;
    u_k4_7 : LREAL := 0.0; u_ref_k4_7 : LREAL := 0.0; grad_k4_7 : LREAL := 0.0;
    u_k4_8 : LREAL := 0.0; u_ref_k4_8 : LREAL := 0.0; grad_k4_8 : LREAL := 0.0;
    u_k5_1 : LREAL := 0.0; u_ref_k5_1 : LREAL := 0.0; grad_k5_1 : LREAL := 0.0;
    u_k5_2 : LREAL := 0.0; u_ref_k5_2 : LREAL := 0.0; grad_k5_2 : LREAL := 0.0;
    u_k5_3 : LREAL := 0.0; u_ref_k5_3 : LREAL := 0.0; grad_k5_3 : LREAL := 0.0;
    u_k5_4 : LREAL := 0.0; u_ref_k5_4 : LREAL := 0.0; grad_k5_4 : LREAL := 0.0;
    u_k5_5 : LREAL := 0.0; u_ref_k5_5 : LREAL := 0.0; grad_k5_5 : LREAL := 0.0;
    u_k5_6 : LREAL := 0.0; u_ref_k5_6 : LREAL := 0.0; grad_k5_6 : LREAL := 0.0;
    u_k5_7 : LREAL := 0.0; u_ref_k5_7 : LREAL := 0.0; grad_k5_7 : LREAL := 0.0;
    u_k5_8 : LREAL := 0.0; u_ref_k5_8 : LREAL := 0.0; grad_k5_8 : LREAL := 0.0;
    u_k6_1 : LREAL := 0.0; u_ref_k6_1 : LREAL := 0.0; grad_k6_1 : LREAL := 0.0;
    u_k6_2 : LREAL := 0.0; u_ref_k6_2 : LREAL := 0.0; grad_k6_2 : LREAL := 0.0;
    u_k6_3 : LREAL := 0.0; u_ref_k6_3 : LREAL := 0.0; grad_k6_3 : LREAL := 0.0;
    u_k6_4 : LREAL := 0.0; u_ref_k6_4 : LREAL := 0.0; grad_k6_4 : LREAL := 0.0;
    u_k6_5 : LREAL := 0.0; u_ref_k6_5 : LREAL := 0.0; grad_k6_5 : LREAL := 0.0;
    u_k6_6 : LREAL := 0.0; u_ref_k6_6 : LREAL := 0.0; grad_k6_6 : LREAL := 0.0;
    u_k6_7 : LREAL := 0.0; u_ref_k6_7 : LREAL := 0.0; grad_k6_7 : LREAL := 0.0;
    u_k6_8 : LREAL := 0.0; u_ref_k6_8 : LREAL := 0.0; grad_k6_8 : LREAL := 0.0;
    u_k7_1 : LREAL := 0.0; u_ref_k7_1 : LREAL := 0.0; grad_k7_1 : LREAL := 0.0;
    u_k7_2 : LREAL := 0.0; u_ref_k7_2 : LREAL := 0.0; grad_k7_2 : LREAL := 0.0;
    u_k7_3 : LREAL := 0.0; u_ref_k7_3 : LREAL := 0.0; grad_k7_3 : LREAL := 0.0;
    u_k7_4 : LREAL := 0.0; u_ref_k7_4 : LREAL := 0.0; grad_k7_4 : LREAL := 0.0;
    u_k7_5 : LREAL := 0.0; u_ref_k7_5 : LREAL := 0.0; grad_k7_5 : LREAL := 0.0;
    u_k7_6 : LREAL := 0.0; u_ref_k7_6 : LREAL := 0.0; grad_k7_6 : LREAL := 0.0;
    u_k7_7 : LREAL := 0.0; u_ref_k7_7 : LREAL := 0.0; grad_k7_7 : LREAL := 0.0;
    u_k7_8 : LREAL := 0.0; u_ref_k7_8 : LREAL := 0.0; grad_k7_8 : LREAL := 0.0;

    (* --- 4. 6-Triad 2oo3 TMR Sensor Voting Structures --- *)
    rTMR_MainPos_Voted_mm : LREAL := 1200.0;
    rTMR_MainPos_Prev_mm : LREAL := 1200.0;
    rTMR_MainPos_DiscLim : LREAL := 0.50;
    rTMR_MainPos_TmrAB_s : LREAL := 0.0; rTMR_MainPos_TmrBC_s : LREAL := 0.0; rTMR_MainPos_TmrCA_s : LREAL := 0.0;
    bTMR_MainPos_FaultA : BOOL := FALSE; bTMR_MainPos_FaultB : BOOL := FALSE; bTMR_MainPos_FaultC : BOOL := FALSE;
    nTMR_MainPos_Mode : INT := 3; nTMR_MainPos_Healthy : INT := 3;
    rTMR_MainPress_Voted_bar : LREAL := 2.0;
    rTMR_MainPress_Prev_bar : LREAL := 2.0;
    rTMR_MainPress_DiscLim : LREAL := 8.0;
    rTMR_MainPress_TmrAB_s : LREAL := 0.0; rTMR_MainPress_TmrBC_s : LREAL := 0.0; rTMR_MainPress_TmrCA_s : LREAL := 0.0;
    bTMR_MainPress_FaultA : BOOL := FALSE; bTMR_MainPress_FaultB : BOOL := FALSE; bTMR_MainPress_FaultC : BOOL := FALSE;
    nTMR_MainPress_Mode : INT := 3; nTMR_MainPress_Healthy : INT := 3;
    rTMR_AccumPress_Voted_bar : LREAL := 385.0;
    rTMR_AccumPress_Prev_bar : LREAL := 385.0;
    rTMR_AccumPress_DiscLim : LREAL := 6.0;
    rTMR_AccumPress_TmrAB_s : LREAL := 0.0; rTMR_AccumPress_TmrBC_s : LREAL := 0.0; rTMR_AccumPress_TmrCA_s : LREAL := 0.0;
    bTMR_AccumPress_FaultA : BOOL := FALSE; bTMR_AccumPress_FaultB : BOOL := FALSE; bTMR_AccumPress_FaultC : BOOL := FALSE;
    nTMR_AccumPress_Mode : INT := 3; nTMR_AccumPress_Healthy : INT := 3;
    rTMR_RollTilt_Voted_mrad : LREAL := 0.0;
    rTMR_RollTilt_Prev_mrad : LREAL := 0.0;
    rTMR_RollTilt_DiscLim : LREAL := 0.08;
    rTMR_RollTilt_TmrAB_s : LREAL := 0.0; rTMR_RollTilt_TmrBC_s : LREAL := 0.0; rTMR_RollTilt_TmrCA_s : LREAL := 0.0;
    bTMR_RollTilt_FaultA : BOOL := FALSE; bTMR_RollTilt_FaultB : BOOL := FALSE; bTMR_RollTilt_FaultC : BOOL := FALSE;
    nTMR_RollTilt_Mode : INT := 3; nTMR_RollTilt_Healthy : INT := 3;
    rTMR_PitchTilt_Voted_mrad : LREAL := 0.0;
    rTMR_PitchTilt_Prev_mrad : LREAL := 0.0;
    rTMR_PitchTilt_DiscLim : LREAL := 0.08;
    rTMR_PitchTilt_TmrAB_s : LREAL := 0.0; rTMR_PitchTilt_TmrBC_s : LREAL := 0.0; rTMR_PitchTilt_TmrCA_s : LREAL := 0.0;
    bTMR_PitchTilt_FaultA : BOOL := FALSE; bTMR_PitchTilt_FaultB : BOOL := FALSE; bTMR_PitchTilt_FaultC : BOOL := FALSE;
    nTMR_PitchTilt_Mode : INT := 3; nTMR_PitchTilt_Healthy : INT := 3;
    rTMR_BilletPyro_Voted_degC : LREAL := 1140.0;
    rTMR_BilletPyro_Prev_degC : LREAL := 1140.0;
    rTMR_BilletPyro_DiscLim : LREAL := 18.0;
    rTMR_BilletPyro_TmrAB_s : LREAL := 0.0; rTMR_BilletPyro_TmrBC_s : LREAL := 0.0; rTMR_BilletPyro_TmrCA_s : LREAL := 0.0;
    bTMR_BilletPyro_FaultA : BOOL := FALSE; bTMR_BilletPyro_FaultB : BOOL := FALSE; bTMR_BilletPyro_FaultC : BOOL := FALSE;
    nTMR_BilletPyro_Mode : INT := 3; nTMR_BilletPyro_Healthy : INT := 3;
    rTMR_Debounce_s                 : LREAL := 0.050;   (* 50 ms TMR Discrepancy Persistence Filter [s]            *)

    (* --- 5. 4-Corner Leveling Kinematics & Thermal Observer Internals --- *)
    rForce_CornerFL_kN              : LREAL := 0.0;     (* Front-Left Leveling Cylinder Net Force [kN]             *)
    rForce_CornerFR_kN              : LREAL := 0.0;     (* Front-Right Leveling Cylinder Net Force [kN]            *)
    rForce_CornerRL_kN              : LREAL := 0.0;     (* Rear-Left Leveling Cylinder Net Force [kN]              *)
    rForce_CornerRR_kN              : LREAL := 0.0;     (* Rear-Right Leveling Cylinder Net Force [kN]             *)
    rForce_MainRam_kN               : LREAL := 0.0;     (* Main Cylinder Gross Downward Thrust Force [kN]          *)
    rForce_ReturnDrag_kN            : LREAL := 0.0;     (* Return Cylinders Upward Counterbalance Force [kN]       *)
    rPos_MeanCorners_mm             : LREAL := 1200.0;  (* Arithmetic Mean of 4-Corner Slide Positions [mm]        *)
    rPos_CornerMin_mm               : LREAL := 1200.0;  (* Minimum Slide Height Across 4 Corners [mm]              *)
    rPos_CornerMax_mm               : LREAL := 1200.0;  (* Maximum Slide Height Across 4 Corners [mm]              *)
    rTilt_ErrorX_mm                 : LREAL := 0.0;     (* Left-Right Corner Height Difference [mm]                *)
    rTilt_ErrorY_mm                 : LREAL := 0.0;     (* Front-Rear Corner Height Difference [mm]                *)
    rTemp_UpperDieMean_degC         : LREAL := 246.5;   (* Mean Upper H13 Die Cavity Temperature [deg C]           *)
    rTemp_LowerDieMean_degC         : LREAL := 253.0;   (* Mean Lower H13 Die Cavity Temperature [deg C]           *)
    rContactDwell_Time_s            : LREAL := 0.0;     (* Active Billet-Die Contact Conduction Time [s]           *)
    rStrainRate_1_s                 : LREAL := 0.0;     (* Instantaneous Forging Plastic Strain Rate [1/s]         *)
    rPeakForce_ThisCycle_kN         : LREAL := 0.0;     (* Peak Forging Force Captured in Current Stroke [kN]      *)
    rMaxTilt_ThisCycle_mm           : LREAL := 0.0;     (* Worst-Case Slide Tilt Captured in Current Stroke [mm]   *)
    rMinBilletTemp_ThisCycle_degC   : LREAL := 1200.0;  (* Lowest Billet Pyrometer Temp During Stroke [deg C]      *)
    rBDCHeight_ThisCycle_mm         : LREAL := 185.0;   (* Final Measured BDC Height at End of Dwell [mm]          *)
    rPrevSlidePos_mm                : LREAL := 1200.0;  (* Prior Scan Slide Height for Work Integration [mm]       *)

    (* --- 6. PackML 17-State FSM & Sub-Phase Timers --- *)
    nPackML_PrevState               : INT   := 0;
    rPackML_StateTimer_s            : LREAL := 0.0;
    rSubPhase_Timer_s               : LREAL := 0.0;
    rDwell_Timer_s                  : LREAL := 0.0;
    rDecomp_Timer_s                 : LREAL := 0.0;
    rSpray_Timer_s                  : LREAL := 0.0;
    rPurge_Timer_s                  : LREAL := 0.0;
    bStroke_CompletedPulse          : BOOL  := FALSE;
    bCycle_PreFillClosedOK          : BOOL  := FALSE;
    bCycle_DecompDoneOK             : BOOL  := FALSE;
    rCycle_TotalTime_s              : LREAL := 0.0;
    rCycle_ProductiveTime_s         : LREAL := 0.0;
    rCycle_ScheduledTime_s          : LREAL := 0.0;
    udiGoodPartsCount               : UDINT := 0;

    (* --- 7. ANSI/ISA-18.2 24-Tag Multi-Tiered Alarm Matrix --- *)
    rAlm_PV_1 : LREAL := 0.0; rAlm_HH_1 : LREAL := 0.0; rAlm_H_1 : LREAL := 0.0; rAlm_L_1 : LREAL := 0.0; rAlm_LL_1 : LREAL := 0.0;
    rAlm_DB_1 : LREAL := 0.0; rAlm_Deb_1 : LREAL := 0.1; rAlm_TmrHH_1 : LREAL := 0.0; rAlm_TmrH_1 : LREAL := 0.0; rAlm_TmrL_1 : LREAL := 0.0; rAlm_TmrLL_1 : LREAL := 0.0;
    bAlm_ActHH_1 : BOOL := FALSE; bAlm_ActH_1 : BOOL := FALSE; bAlm_ActL_1 : BOOL := FALSE; bAlm_ActLL_1 : BOOL := FALSE;
    bAlm_LatHH_1 : BOOL := FALSE; bAlm_LatH_1 : BOOL := FALSE; bAlm_LatL_1 : BOOL := FALSE; bAlm_LatLL_1 : BOOL := FALSE;
    bAlm_Ack_1 : BOOL := TRUE; bAlm_Shelve_1 : BOOL := FALSE; rAlm_EscTmr_1 : LREAL := 0.0; bAlm_Escalated_1 : BOOL := FALSE;
    rAlm_PV_2 : LREAL := 0.0; rAlm_HH_2 : LREAL := 0.0; rAlm_H_2 : LREAL := 0.0; rAlm_L_2 : LREAL := 0.0; rAlm_LL_2 : LREAL := 0.0;
    rAlm_DB_2 : LREAL := 0.0; rAlm_Deb_2 : LREAL := 0.1; rAlm_TmrHH_2 : LREAL := 0.0; rAlm_TmrH_2 : LREAL := 0.0; rAlm_TmrL_2 : LREAL := 0.0; rAlm_TmrLL_2 : LREAL := 0.0;
    bAlm_ActHH_2 : BOOL := FALSE; bAlm_ActH_2 : BOOL := FALSE; bAlm_ActL_2 : BOOL := FALSE; bAlm_ActLL_2 : BOOL := FALSE;
    bAlm_LatHH_2 : BOOL := FALSE; bAlm_LatH_2 : BOOL := FALSE; bAlm_LatL_2 : BOOL := FALSE; bAlm_LatLL_2 : BOOL := FALSE;
    bAlm_Ack_2 : BOOL := TRUE; bAlm_Shelve_2 : BOOL := FALSE; rAlm_EscTmr_2 : LREAL := 0.0; bAlm_Escalated_2 : BOOL := FALSE;
    rAlm_PV_3 : LREAL := 0.0; rAlm_HH_3 : LREAL := 0.0; rAlm_H_3 : LREAL := 0.0; rAlm_L_3 : LREAL := 0.0; rAlm_LL_3 : LREAL := 0.0;
    rAlm_DB_3 : LREAL := 0.0; rAlm_Deb_3 : LREAL := 0.1; rAlm_TmrHH_3 : LREAL := 0.0; rAlm_TmrH_3 : LREAL := 0.0; rAlm_TmrL_3 : LREAL := 0.0; rAlm_TmrLL_3 : LREAL := 0.0;
    bAlm_ActHH_3 : BOOL := FALSE; bAlm_ActH_3 : BOOL := FALSE; bAlm_ActL_3 : BOOL := FALSE; bAlm_ActLL_3 : BOOL := FALSE;
    bAlm_LatHH_3 : BOOL := FALSE; bAlm_LatH_3 : BOOL := FALSE; bAlm_LatL_3 : BOOL := FALSE; bAlm_LatLL_3 : BOOL := FALSE;
    bAlm_Ack_3 : BOOL := TRUE; bAlm_Shelve_3 : BOOL := FALSE; rAlm_EscTmr_3 : LREAL := 0.0; bAlm_Escalated_3 : BOOL := FALSE;
    rAlm_PV_4 : LREAL := 0.0; rAlm_HH_4 : LREAL := 0.0; rAlm_H_4 : LREAL := 0.0; rAlm_L_4 : LREAL := 0.0; rAlm_LL_4 : LREAL := 0.0;
    rAlm_DB_4 : LREAL := 0.0; rAlm_Deb_4 : LREAL := 0.1; rAlm_TmrHH_4 : LREAL := 0.0; rAlm_TmrH_4 : LREAL := 0.0; rAlm_TmrL_4 : LREAL := 0.0; rAlm_TmrLL_4 : LREAL := 0.0;
    bAlm_ActHH_4 : BOOL := FALSE; bAlm_ActH_4 : BOOL := FALSE; bAlm_ActL_4 : BOOL := FALSE; bAlm_ActLL_4 : BOOL := FALSE;
    bAlm_LatHH_4 : BOOL := FALSE; bAlm_LatH_4 : BOOL := FALSE; bAlm_LatL_4 : BOOL := FALSE; bAlm_LatLL_4 : BOOL := FALSE;
    bAlm_Ack_4 : BOOL := TRUE; bAlm_Shelve_4 : BOOL := FALSE; rAlm_EscTmr_4 : LREAL := 0.0; bAlm_Escalated_4 : BOOL := FALSE;
    rAlm_PV_5 : LREAL := 0.0; rAlm_HH_5 : LREAL := 0.0; rAlm_H_5 : LREAL := 0.0; rAlm_L_5 : LREAL := 0.0; rAlm_LL_5 : LREAL := 0.0;
    rAlm_DB_5 : LREAL := 0.0; rAlm_Deb_5 : LREAL := 0.1; rAlm_TmrHH_5 : LREAL := 0.0; rAlm_TmrH_5 : LREAL := 0.0; rAlm_TmrL_5 : LREAL := 0.0; rAlm_TmrLL_5 : LREAL := 0.0;
    bAlm_ActHH_5 : BOOL := FALSE; bAlm_ActH_5 : BOOL := FALSE; bAlm_ActL_5 : BOOL := FALSE; bAlm_ActLL_5 : BOOL := FALSE;
    bAlm_LatHH_5 : BOOL := FALSE; bAlm_LatH_5 : BOOL := FALSE; bAlm_LatL_5 : BOOL := FALSE; bAlm_LatLL_5 : BOOL := FALSE;
    bAlm_Ack_5 : BOOL := TRUE; bAlm_Shelve_5 : BOOL := FALSE; rAlm_EscTmr_5 : LREAL := 0.0; bAlm_Escalated_5 : BOOL := FALSE;
    rAlm_PV_6 : LREAL := 0.0; rAlm_HH_6 : LREAL := 0.0; rAlm_H_6 : LREAL := 0.0; rAlm_L_6 : LREAL := 0.0; rAlm_LL_6 : LREAL := 0.0;
    rAlm_DB_6 : LREAL := 0.0; rAlm_Deb_6 : LREAL := 0.1; rAlm_TmrHH_6 : LREAL := 0.0; rAlm_TmrH_6 : LREAL := 0.0; rAlm_TmrL_6 : LREAL := 0.0; rAlm_TmrLL_6 : LREAL := 0.0;
    bAlm_ActHH_6 : BOOL := FALSE; bAlm_ActH_6 : BOOL := FALSE; bAlm_ActL_6 : BOOL := FALSE; bAlm_ActLL_6 : BOOL := FALSE;
    bAlm_LatHH_6 : BOOL := FALSE; bAlm_LatH_6 : BOOL := FALSE; bAlm_LatL_6 : BOOL := FALSE; bAlm_LatLL_6 : BOOL := FALSE;
    bAlm_Ack_6 : BOOL := TRUE; bAlm_Shelve_6 : BOOL := FALSE; rAlm_EscTmr_6 : LREAL := 0.0; bAlm_Escalated_6 : BOOL := FALSE;
    rAlm_PV_7 : LREAL := 0.0; rAlm_HH_7 : LREAL := 0.0; rAlm_H_7 : LREAL := 0.0; rAlm_L_7 : LREAL := 0.0; rAlm_LL_7 : LREAL := 0.0;
    rAlm_DB_7 : LREAL := 0.0; rAlm_Deb_7 : LREAL := 0.1; rAlm_TmrHH_7 : LREAL := 0.0; rAlm_TmrH_7 : LREAL := 0.0; rAlm_TmrL_7 : LREAL := 0.0; rAlm_TmrLL_7 : LREAL := 0.0;
    bAlm_ActHH_7 : BOOL := FALSE; bAlm_ActH_7 : BOOL := FALSE; bAlm_ActL_7 : BOOL := FALSE; bAlm_ActLL_7 : BOOL := FALSE;
    bAlm_LatHH_7 : BOOL := FALSE; bAlm_LatH_7 : BOOL := FALSE; bAlm_LatL_7 : BOOL := FALSE; bAlm_LatLL_7 : BOOL := FALSE;
    bAlm_Ack_7 : BOOL := TRUE; bAlm_Shelve_7 : BOOL := FALSE; rAlm_EscTmr_7 : LREAL := 0.0; bAlm_Escalated_7 : BOOL := FALSE;
    rAlm_PV_8 : LREAL := 0.0; rAlm_HH_8 : LREAL := 0.0; rAlm_H_8 : LREAL := 0.0; rAlm_L_8 : LREAL := 0.0; rAlm_LL_8 : LREAL := 0.0;
    rAlm_DB_8 : LREAL := 0.0; rAlm_Deb_8 : LREAL := 0.1; rAlm_TmrHH_8 : LREAL := 0.0; rAlm_TmrH_8 : LREAL := 0.0; rAlm_TmrL_8 : LREAL := 0.0; rAlm_TmrLL_8 : LREAL := 0.0;
    bAlm_ActHH_8 : BOOL := FALSE; bAlm_ActH_8 : BOOL := FALSE; bAlm_ActL_8 : BOOL := FALSE; bAlm_ActLL_8 : BOOL := FALSE;
    bAlm_LatHH_8 : BOOL := FALSE; bAlm_LatH_8 : BOOL := FALSE; bAlm_LatL_8 : BOOL := FALSE; bAlm_LatLL_8 : BOOL := FALSE;
    bAlm_Ack_8 : BOOL := TRUE; bAlm_Shelve_8 : BOOL := FALSE; rAlm_EscTmr_8 : LREAL := 0.0; bAlm_Escalated_8 : BOOL := FALSE;
    rAlm_PV_9 : LREAL := 0.0; rAlm_HH_9 : LREAL := 0.0; rAlm_H_9 : LREAL := 0.0; rAlm_L_9 : LREAL := 0.0; rAlm_LL_9 : LREAL := 0.0;
    rAlm_DB_9 : LREAL := 0.0; rAlm_Deb_9 : LREAL := 0.1; rAlm_TmrHH_9 : LREAL := 0.0; rAlm_TmrH_9 : LREAL := 0.0; rAlm_TmrL_9 : LREAL := 0.0; rAlm_TmrLL_9 : LREAL := 0.0;
    bAlm_ActHH_9 : BOOL := FALSE; bAlm_ActH_9 : BOOL := FALSE; bAlm_ActL_9 : BOOL := FALSE; bAlm_ActLL_9 : BOOL := FALSE;
    bAlm_LatHH_9 : BOOL := FALSE; bAlm_LatH_9 : BOOL := FALSE; bAlm_LatL_9 : BOOL := FALSE; bAlm_LatLL_9 : BOOL := FALSE;
    bAlm_Ack_9 : BOOL := TRUE; bAlm_Shelve_9 : BOOL := FALSE; rAlm_EscTmr_9 : LREAL := 0.0; bAlm_Escalated_9 : BOOL := FALSE;
    rAlm_PV_10 : LREAL := 0.0; rAlm_HH_10 : LREAL := 0.0; rAlm_H_10 : LREAL := 0.0; rAlm_L_10 : LREAL := 0.0; rAlm_LL_10 : LREAL := 0.0;
    rAlm_DB_10 : LREAL := 0.0; rAlm_Deb_10 : LREAL := 0.1; rAlm_TmrHH_10 : LREAL := 0.0; rAlm_TmrH_10 : LREAL := 0.0; rAlm_TmrL_10 : LREAL := 0.0; rAlm_TmrLL_10 : LREAL := 0.0;
    bAlm_ActHH_10 : BOOL := FALSE; bAlm_ActH_10 : BOOL := FALSE; bAlm_ActL_10 : BOOL := FALSE; bAlm_ActLL_10 : BOOL := FALSE;
    bAlm_LatHH_10 : BOOL := FALSE; bAlm_LatH_10 : BOOL := FALSE; bAlm_LatL_10 : BOOL := FALSE; bAlm_LatLL_10 : BOOL := FALSE;
    bAlm_Ack_10 : BOOL := TRUE; bAlm_Shelve_10 : BOOL := FALSE; rAlm_EscTmr_10 : LREAL := 0.0; bAlm_Escalated_10 : BOOL := FALSE;
    rAlm_PV_11 : LREAL := 0.0; rAlm_HH_11 : LREAL := 0.0; rAlm_H_11 : LREAL := 0.0; rAlm_L_11 : LREAL := 0.0; rAlm_LL_11 : LREAL := 0.0;
    rAlm_DB_11 : LREAL := 0.0; rAlm_Deb_11 : LREAL := 0.1; rAlm_TmrHH_11 : LREAL := 0.0; rAlm_TmrH_11 : LREAL := 0.0; rAlm_TmrL_11 : LREAL := 0.0; rAlm_TmrLL_11 : LREAL := 0.0;
    bAlm_ActHH_11 : BOOL := FALSE; bAlm_ActH_11 : BOOL := FALSE; bAlm_ActL_11 : BOOL := FALSE; bAlm_ActLL_11 : BOOL := FALSE;
    bAlm_LatHH_11 : BOOL := FALSE; bAlm_LatH_11 : BOOL := FALSE; bAlm_LatL_11 : BOOL := FALSE; bAlm_LatLL_11 : BOOL := FALSE;
    bAlm_Ack_11 : BOOL := TRUE; bAlm_Shelve_11 : BOOL := FALSE; rAlm_EscTmr_11 : LREAL := 0.0; bAlm_Escalated_11 : BOOL := FALSE;
    rAlm_PV_12 : LREAL := 0.0; rAlm_HH_12 : LREAL := 0.0; rAlm_H_12 : LREAL := 0.0; rAlm_L_12 : LREAL := 0.0; rAlm_LL_12 : LREAL := 0.0;
    rAlm_DB_12 : LREAL := 0.0; rAlm_Deb_12 : LREAL := 0.1; rAlm_TmrHH_12 : LREAL := 0.0; rAlm_TmrH_12 : LREAL := 0.0; rAlm_TmrL_12 : LREAL := 0.0; rAlm_TmrLL_12 : LREAL := 0.0;
    bAlm_ActHH_12 : BOOL := FALSE; bAlm_ActH_12 : BOOL := FALSE; bAlm_ActL_12 : BOOL := FALSE; bAlm_ActLL_12 : BOOL := FALSE;
    bAlm_LatHH_12 : BOOL := FALSE; bAlm_LatH_12 : BOOL := FALSE; bAlm_LatL_12 : BOOL := FALSE; bAlm_LatLL_12 : BOOL := FALSE;
    bAlm_Ack_12 : BOOL := TRUE; bAlm_Shelve_12 : BOOL := FALSE; rAlm_EscTmr_12 : LREAL := 0.0; bAlm_Escalated_12 : BOOL := FALSE;
    rAlm_PV_13 : LREAL := 0.0; rAlm_HH_13 : LREAL := 0.0; rAlm_H_13 : LREAL := 0.0; rAlm_L_13 : LREAL := 0.0; rAlm_LL_13 : LREAL := 0.0;
    rAlm_DB_13 : LREAL := 0.0; rAlm_Deb_13 : LREAL := 0.1; rAlm_TmrHH_13 : LREAL := 0.0; rAlm_TmrH_13 : LREAL := 0.0; rAlm_TmrL_13 : LREAL := 0.0; rAlm_TmrLL_13 : LREAL := 0.0;
    bAlm_ActHH_13 : BOOL := FALSE; bAlm_ActH_13 : BOOL := FALSE; bAlm_ActL_13 : BOOL := FALSE; bAlm_ActLL_13 : BOOL := FALSE;
    bAlm_LatHH_13 : BOOL := FALSE; bAlm_LatH_13 : BOOL := FALSE; bAlm_LatL_13 : BOOL := FALSE; bAlm_LatLL_13 : BOOL := FALSE;
    bAlm_Ack_13 : BOOL := TRUE; bAlm_Shelve_13 : BOOL := FALSE; rAlm_EscTmr_13 : LREAL := 0.0; bAlm_Escalated_13 : BOOL := FALSE;
    rAlm_PV_14 : LREAL := 0.0; rAlm_HH_14 : LREAL := 0.0; rAlm_H_14 : LREAL := 0.0; rAlm_L_14 : LREAL := 0.0; rAlm_LL_14 : LREAL := 0.0;
    rAlm_DB_14 : LREAL := 0.0; rAlm_Deb_14 : LREAL := 0.1; rAlm_TmrHH_14 : LREAL := 0.0; rAlm_TmrH_14 : LREAL := 0.0; rAlm_TmrL_14 : LREAL := 0.0; rAlm_TmrLL_14 : LREAL := 0.0;
    bAlm_ActHH_14 : BOOL := FALSE; bAlm_ActH_14 : BOOL := FALSE; bAlm_ActL_14 : BOOL := FALSE; bAlm_ActLL_14 : BOOL := FALSE;
    bAlm_LatHH_14 : BOOL := FALSE; bAlm_LatH_14 : BOOL := FALSE; bAlm_LatL_14 : BOOL := FALSE; bAlm_LatLL_14 : BOOL := FALSE;
    bAlm_Ack_14 : BOOL := TRUE; bAlm_Shelve_14 : BOOL := FALSE; rAlm_EscTmr_14 : LREAL := 0.0; bAlm_Escalated_14 : BOOL := FALSE;
    rAlm_PV_15 : LREAL := 0.0; rAlm_HH_15 : LREAL := 0.0; rAlm_H_15 : LREAL := 0.0; rAlm_L_15 : LREAL := 0.0; rAlm_LL_15 : LREAL := 0.0;
    rAlm_DB_15 : LREAL := 0.0; rAlm_Deb_15 : LREAL := 0.1; rAlm_TmrHH_15 : LREAL := 0.0; rAlm_TmrH_15 : LREAL := 0.0; rAlm_TmrL_15 : LREAL := 0.0; rAlm_TmrLL_15 : LREAL := 0.0;
    bAlm_ActHH_15 : BOOL := FALSE; bAlm_ActH_15 : BOOL := FALSE; bAlm_ActL_15 : BOOL := FALSE; bAlm_ActLL_15 : BOOL := FALSE;
    bAlm_LatHH_15 : BOOL := FALSE; bAlm_LatH_15 : BOOL := FALSE; bAlm_LatL_15 : BOOL := FALSE; bAlm_LatLL_15 : BOOL := FALSE;
    bAlm_Ack_15 : BOOL := TRUE; bAlm_Shelve_15 : BOOL := FALSE; rAlm_EscTmr_15 : LREAL := 0.0; bAlm_Escalated_15 : BOOL := FALSE;
    rAlm_PV_16 : LREAL := 0.0; rAlm_HH_16 : LREAL := 0.0; rAlm_H_16 : LREAL := 0.0; rAlm_L_16 : LREAL := 0.0; rAlm_LL_16 : LREAL := 0.0;
    rAlm_DB_16 : LREAL := 0.0; rAlm_Deb_16 : LREAL := 0.1; rAlm_TmrHH_16 : LREAL := 0.0; rAlm_TmrH_16 : LREAL := 0.0; rAlm_TmrL_16 : LREAL := 0.0; rAlm_TmrLL_16 : LREAL := 0.0;
    bAlm_ActHH_16 : BOOL := FALSE; bAlm_ActH_16 : BOOL := FALSE; bAlm_ActL_16 : BOOL := FALSE; bAlm_ActLL_16 : BOOL := FALSE;
    bAlm_LatHH_16 : BOOL := FALSE; bAlm_LatH_16 : BOOL := FALSE; bAlm_LatL_16 : BOOL := FALSE; bAlm_LatLL_16 : BOOL := FALSE;
    bAlm_Ack_16 : BOOL := TRUE; bAlm_Shelve_16 : BOOL := FALSE; rAlm_EscTmr_16 : LREAL := 0.0; bAlm_Escalated_16 : BOOL := FALSE;
    rAlm_PV_17 : LREAL := 0.0; rAlm_HH_17 : LREAL := 0.0; rAlm_H_17 : LREAL := 0.0; rAlm_L_17 : LREAL := 0.0; rAlm_LL_17 : LREAL := 0.0;
    rAlm_DB_17 : LREAL := 0.0; rAlm_Deb_17 : LREAL := 0.1; rAlm_TmrHH_17 : LREAL := 0.0; rAlm_TmrH_17 : LREAL := 0.0; rAlm_TmrL_17 : LREAL := 0.0; rAlm_TmrLL_17 : LREAL := 0.0;
    bAlm_ActHH_17 : BOOL := FALSE; bAlm_ActH_17 : BOOL := FALSE; bAlm_ActL_17 : BOOL := FALSE; bAlm_ActLL_17 : BOOL := FALSE;
    bAlm_LatHH_17 : BOOL := FALSE; bAlm_LatH_17 : BOOL := FALSE; bAlm_LatL_17 : BOOL := FALSE; bAlm_LatLL_17 : BOOL := FALSE;
    bAlm_Ack_17 : BOOL := TRUE; bAlm_Shelve_17 : BOOL := FALSE; rAlm_EscTmr_17 : LREAL := 0.0; bAlm_Escalated_17 : BOOL := FALSE;
    rAlm_PV_18 : LREAL := 0.0; rAlm_HH_18 : LREAL := 0.0; rAlm_H_18 : LREAL := 0.0; rAlm_L_18 : LREAL := 0.0; rAlm_LL_18 : LREAL := 0.0;
    rAlm_DB_18 : LREAL := 0.0; rAlm_Deb_18 : LREAL := 0.1; rAlm_TmrHH_18 : LREAL := 0.0; rAlm_TmrH_18 : LREAL := 0.0; rAlm_TmrL_18 : LREAL := 0.0; rAlm_TmrLL_18 : LREAL := 0.0;
    bAlm_ActHH_18 : BOOL := FALSE; bAlm_ActH_18 : BOOL := FALSE; bAlm_ActL_18 : BOOL := FALSE; bAlm_ActLL_18 : BOOL := FALSE;
    bAlm_LatHH_18 : BOOL := FALSE; bAlm_LatH_18 : BOOL := FALSE; bAlm_LatL_18 : BOOL := FALSE; bAlm_LatLL_18 : BOOL := FALSE;
    bAlm_Ack_18 : BOOL := TRUE; bAlm_Shelve_18 : BOOL := FALSE; rAlm_EscTmr_18 : LREAL := 0.0; bAlm_Escalated_18 : BOOL := FALSE;
    rAlm_PV_19 : LREAL := 0.0; rAlm_HH_19 : LREAL := 0.0; rAlm_H_19 : LREAL := 0.0; rAlm_L_19 : LREAL := 0.0; rAlm_LL_19 : LREAL := 0.0;
    rAlm_DB_19 : LREAL := 0.0; rAlm_Deb_19 : LREAL := 0.1; rAlm_TmrHH_19 : LREAL := 0.0; rAlm_TmrH_19 : LREAL := 0.0; rAlm_TmrL_19 : LREAL := 0.0; rAlm_TmrLL_19 : LREAL := 0.0;
    bAlm_ActHH_19 : BOOL := FALSE; bAlm_ActH_19 : BOOL := FALSE; bAlm_ActL_19 : BOOL := FALSE; bAlm_ActLL_19 : BOOL := FALSE;
    bAlm_LatHH_19 : BOOL := FALSE; bAlm_LatH_19 : BOOL := FALSE; bAlm_LatL_19 : BOOL := FALSE; bAlm_LatLL_19 : BOOL := FALSE;
    bAlm_Ack_19 : BOOL := TRUE; bAlm_Shelve_19 : BOOL := FALSE; rAlm_EscTmr_19 : LREAL := 0.0; bAlm_Escalated_19 : BOOL := FALSE;
    rAlm_PV_20 : LREAL := 0.0; rAlm_HH_20 : LREAL := 0.0; rAlm_H_20 : LREAL := 0.0; rAlm_L_20 : LREAL := 0.0; rAlm_LL_20 : LREAL := 0.0;
    rAlm_DB_20 : LREAL := 0.0; rAlm_Deb_20 : LREAL := 0.1; rAlm_TmrHH_20 : LREAL := 0.0; rAlm_TmrH_20 : LREAL := 0.0; rAlm_TmrL_20 : LREAL := 0.0; rAlm_TmrLL_20 : LREAL := 0.0;
    bAlm_ActHH_20 : BOOL := FALSE; bAlm_ActH_20 : BOOL := FALSE; bAlm_ActL_20 : BOOL := FALSE; bAlm_ActLL_20 : BOOL := FALSE;
    bAlm_LatHH_20 : BOOL := FALSE; bAlm_LatH_20 : BOOL := FALSE; bAlm_LatL_20 : BOOL := FALSE; bAlm_LatLL_20 : BOOL := FALSE;
    bAlm_Ack_20 : BOOL := TRUE; bAlm_Shelve_20 : BOOL := FALSE; rAlm_EscTmr_20 : LREAL := 0.0; bAlm_Escalated_20 : BOOL := FALSE;
    rAlm_PV_21 : LREAL := 0.0; rAlm_HH_21 : LREAL := 0.0; rAlm_H_21 : LREAL := 0.0; rAlm_L_21 : LREAL := 0.0; rAlm_LL_21 : LREAL := 0.0;
    rAlm_DB_21 : LREAL := 0.0; rAlm_Deb_21 : LREAL := 0.1; rAlm_TmrHH_21 : LREAL := 0.0; rAlm_TmrH_21 : LREAL := 0.0; rAlm_TmrL_21 : LREAL := 0.0; rAlm_TmrLL_21 : LREAL := 0.0;
    bAlm_ActHH_21 : BOOL := FALSE; bAlm_ActH_21 : BOOL := FALSE; bAlm_ActL_21 : BOOL := FALSE; bAlm_ActLL_21 : BOOL := FALSE;
    bAlm_LatHH_21 : BOOL := FALSE; bAlm_LatH_21 : BOOL := FALSE; bAlm_LatL_21 : BOOL := FALSE; bAlm_LatLL_21 : BOOL := FALSE;
    bAlm_Ack_21 : BOOL := TRUE; bAlm_Shelve_21 : BOOL := FALSE; rAlm_EscTmr_21 : LREAL := 0.0; bAlm_Escalated_21 : BOOL := FALSE;
    rAlm_PV_22 : LREAL := 0.0; rAlm_HH_22 : LREAL := 0.0; rAlm_H_22 : LREAL := 0.0; rAlm_L_22 : LREAL := 0.0; rAlm_LL_22 : LREAL := 0.0;
    rAlm_DB_22 : LREAL := 0.0; rAlm_Deb_22 : LREAL := 0.1; rAlm_TmrHH_22 : LREAL := 0.0; rAlm_TmrH_22 : LREAL := 0.0; rAlm_TmrL_22 : LREAL := 0.0; rAlm_TmrLL_22 : LREAL := 0.0;
    bAlm_ActHH_22 : BOOL := FALSE; bAlm_ActH_22 : BOOL := FALSE; bAlm_ActL_22 : BOOL := FALSE; bAlm_ActLL_22 : BOOL := FALSE;
    bAlm_LatHH_22 : BOOL := FALSE; bAlm_LatH_22 : BOOL := FALSE; bAlm_LatL_22 : BOOL := FALSE; bAlm_LatLL_22 : BOOL := FALSE;
    bAlm_Ack_22 : BOOL := TRUE; bAlm_Shelve_22 : BOOL := FALSE; rAlm_EscTmr_22 : LREAL := 0.0; bAlm_Escalated_22 : BOOL := FALSE;
    rAlm_PV_23 : LREAL := 0.0; rAlm_HH_23 : LREAL := 0.0; rAlm_H_23 : LREAL := 0.0; rAlm_L_23 : LREAL := 0.0; rAlm_LL_23 : LREAL := 0.0;
    rAlm_DB_23 : LREAL := 0.0; rAlm_Deb_23 : LREAL := 0.1; rAlm_TmrHH_23 : LREAL := 0.0; rAlm_TmrH_23 : LREAL := 0.0; rAlm_TmrL_23 : LREAL := 0.0; rAlm_TmrLL_23 : LREAL := 0.0;
    bAlm_ActHH_23 : BOOL := FALSE; bAlm_ActH_23 : BOOL := FALSE; bAlm_ActL_23 : BOOL := FALSE; bAlm_ActLL_23 : BOOL := FALSE;
    bAlm_LatHH_23 : BOOL := FALSE; bAlm_LatH_23 : BOOL := FALSE; bAlm_LatL_23 : BOOL := FALSE; bAlm_LatLL_23 : BOOL := FALSE;
    bAlm_Ack_23 : BOOL := TRUE; bAlm_Shelve_23 : BOOL := FALSE; rAlm_EscTmr_23 : LREAL := 0.0; bAlm_Escalated_23 : BOOL := FALSE;
    rAlm_PV_24 : LREAL := 0.0; rAlm_HH_24 : LREAL := 0.0; rAlm_H_24 : LREAL := 0.0; rAlm_L_24 : LREAL := 0.0; rAlm_LL_24 : LREAL := 0.0;
    rAlm_DB_24 : LREAL := 0.0; rAlm_Deb_24 : LREAL := 0.1; rAlm_TmrHH_24 : LREAL := 0.0; rAlm_TmrH_24 : LREAL := 0.0; rAlm_TmrL_24 : LREAL := 0.0; rAlm_TmrLL_24 : LREAL := 0.0;
    bAlm_ActHH_24 : BOOL := FALSE; bAlm_ActH_24 : BOOL := FALSE; bAlm_ActL_24 : BOOL := FALSE; bAlm_ActLL_24 : BOOL := FALSE;
    bAlm_LatHH_24 : BOOL := FALSE; bAlm_LatH_24 : BOOL := FALSE; bAlm_LatL_24 : BOOL := FALSE; bAlm_LatLL_24 : BOOL := FALSE;
    bAlm_Ack_24 : BOOL := TRUE; bAlm_Shelve_24 : BOOL := FALSE; rAlm_EscTmr_24 : LREAL := 0.0; bAlm_Escalated_24 : BOOL := FALSE;

    (* --- 8. ISO 13849-1 Cat 4 PL e Safety Interlock Timers & Latches --- *)
    rSafe_EStopDiscTmr_s            : LREAL := 0.0;
    rSafe_LCFrontDiscTmr_s          : LREAL := 0.0;
    rSafe_LCRearDiscTmr_s           : LREAL := 0.0;
    rSafe_TwoHandSyncTmr_s          : LREAL := 0.0;
    rSafe_WedgeFLDiscTmr_s          : LREAL := 0.0;
    rSafe_WedgeFRDiscTmr_s          : LREAL := 0.0;
    rSafe_WedgeRLDiscTmr_s          : LREAL := 0.0;
    rSafe_WedgeRRDiscTmr_s          : LREAL := 0.0;
    rSafe_EDMWedgeTmr_s             : LREAL := 0.0;
    rSafe_EDMDumpTmr_s              : LREAL := 0.0;
    bSafe_WedgesAllExtended         : BOOL  := TRUE;
    bSafe_WedgesAllRetracted        : BOOL  := FALSE;
    bSafe_TwoHandValid              : BOOL  := FALSE;
    bSafe_LightCurtainsOK           : BOOL  := TRUE;
    bSafe_EStopOK                   : BOOL  := TRUE;
    bSafe_ChannelFault              : BOOL  := FALSE;

    (* --- 9. Rolling 50-Part SPC Statistical Process Control Buffers --- *)
    aSPC_BDC_mm                     : ARRAY[0..49] OF LREAL;
    aSPC_Force_kN                   : ARRAY[0..49] OF LREAL;
    aSPC_Tilt_mm                    : ARRAY[0..49] OF LREAL;
    aSPC_BilletTemp_degC            : ARRAY[0..49] OF LREAL;
    aSPC_Energy_kJ                  : ARRAY[0..49] OF LREAL;
    nSPC_WriteIdx                   : INT   := 0;
    nSPC_SampleCount                : INT   := 0;
    rSPC_TempSum                    : LREAL := 0.0;
    rSPC_TempMean                   : LREAL := 0.0;
    rSPC_TempVarSum                 : LREAL := 0.0;
    rSPC_TempStdDev                 : LREAL := 0.0;
    iLoop                           : INT   := 0;
    jLoop                           : INT   := 0;
END_VAR

(* ================================================================================================== *)
(* PHASE 0: DETERMINISTIC FIRST-SCAN MATRIX, MPC, ISA-18.2 ALARM & SPC BUFFER INITIALIZATION          *)
(* ================================================================================================== *)
udiScanCounter := udiScanCounter + 1;
rTotalRunTime_s := rTotalRunTime_s + rTs_s;

IF bFirstScan THEN
    (* --- 0.1 Initialize 8x8 Discrete State Transition Matrix A (Ts = 0.002 s) --- *)
    (* x1: z_mean [mm], x2: v_z [mm/s], x3: theta_x [mrad], x4: omega_x [mrad/s], *)
    (* x5: theta_y [mrad], x6: omega_y [mrad/s], x7: P_main [bar], x8: T_billet [deg C] *)
    A_1_1 := 1.000000; A_1_2 := 0.002000; A_1_3 := 0.000000; A_1_4 := 0.000000; A_1_5 := 0.000000; A_1_6 := 0.000000; A_1_7 := -0.000018; A_1_8 := 0.000000;
    A_2_1 := 0.000000; A_2_2 := 0.964500; A_2_3 := 0.000000; A_2_4 := 0.000000; A_2_5 := 0.000000; A_2_6 := 0.000000; A_2_7 := -0.013500; A_2_8 := 0.000420;
    A_3_1 := 0.000000; A_3_2 := 0.000000; A_3_3 := 1.000000; A_3_4 := 0.002000; A_3_5 := 0.000012; A_3_6 := 0.000000; A_3_7 := 0.000004; A_3_8 := 0.000000;
    A_4_1 := 0.000000; A_4_2 := 0.000250; A_4_3 := -0.485000; A_4_4 := 0.942000; A_4_5 := 0.003200; A_4_6 := 0.000150; A_4_7 := 0.001850; A_4_8 := 0.000000;
    A_5_1 := 0.000000; A_5_2 := 0.000000; A_5_3 := 0.000010; A_5_4 := 0.000000; A_5_5 := 1.000000; A_5_6 := 0.002000; A_5_7 := -0.000003; A_5_8 := 0.000000;
    A_6_1 := 0.000000; A_6_2 := 0.000180; A_6_3 := 0.002800; A_6_4 := 0.000120; A_6_5 := -0.512000; A_6_6 := 0.938000; A_6_7 := -0.001420; A_6_8 := 0.000000;
    A_7_1 := 0.000000; A_7_2 := 0.085000; A_7_3 := 0.000000; A_7_4 := 0.000800; A_7_5 := 0.000000; A_7_6 := -0.000600; A_7_7 := 0.988500; A_7_8 := 0.000150;
    A_8_1 := 0.000000; A_8_2 := -0.000120; A_8_3 := 0.000000; A_8_4 := 0.000000; A_8_5 := 0.000000; A_8_6 := 0.000000; A_8_7 := 0.000045; A_8_8 := 0.999450;

    (* --- 0.2 Initialize 8x8 Discrete Input Coupling Matrix B --- *)
    B_1_1 := 0.000120; B_1_2 := 0.000015; B_1_3 := 0.000015; B_1_4 := 0.000015; B_1_5 := 0.000015; B_1_6 := 0.000080; B_1_7 := 0.000000; B_1_8 := 0.000000;
    B_2_1 := -0.385000; B_2_2 := -0.042000; B_2_3 := -0.042000; B_2_4 := -0.042000; B_2_5 := -0.042000; B_2_6 := -0.215000; B_2_7 := 0.095000; B_2_8 := 0.000000;
    B_3_1 := 0.000000; B_3_2 := -0.000045; B_3_3 := 0.000045; B_3_4 := -0.000045; B_3_5 := 0.000045; B_3_6 := 0.000000; B_3_7 := 0.000000; B_3_8 := 0.000000;
    B_4_1 := 0.000000; B_4_2 := -0.082500; B_4_3 := 0.082500; B_4_4 := -0.082500; B_4_5 := 0.082500; B_4_6 := 0.000000; B_4_7 := 0.000000; B_4_8 := 0.000000;
    B_5_1 := 0.000000; B_5_2 := -0.000052; B_5_3 := -0.000052; B_5_4 := 0.000052; B_5_5 := 0.000052; B_5_6 := 0.000000; B_5_7 := 0.000000; B_5_8 := 0.000000;
    B_6_1 := 0.000000; B_6_2 := -0.096000; B_6_3 := -0.096000; B_6_4 := 0.096000; B_6_5 := 0.096000; B_6_6 := 0.000000; B_6_7 := 0.000000; B_6_8 := 0.000000;
    B_7_1 := 0.465000; B_7_2 := 0.032000; B_7_3 := 0.032000; B_7_4 := 0.032000; B_7_5 := 0.032000; B_7_6 := 0.620000; B_7_7 := -0.785000; B_7_8 := 0.000000;
    B_8_1 := 0.000000; B_8_2 := 0.000000; B_8_3 := 0.000000; B_8_4 := 0.000000; B_8_5 := 0.000000; B_8_6 := 0.000000; B_8_7 := 0.000000; B_8_8 := 0.014500;

    (* --- 0.3 Initialize 8x8 Output Observation Matrix C & Direct Feedthrough D --- *)
    C_1_1 := 1.000000; C_1_2 := 0.000000; C_1_3 := 0.000000; C_1_4 := 0.000000; C_1_5 := 0.000000; C_1_6 := 0.000000; C_1_7 := 0.000000; C_1_8 := 0.000000;
    C_2_1 := 0.000000; C_2_2 := 1.000000; C_2_3 := 0.000000; C_2_4 := 0.000000; C_2_5 := 0.000000; C_2_6 := 0.000000; C_2_7 := 0.000000; C_2_8 := 0.000000;
    C_3_1 := 0.000000; C_3_2 := 0.000000; C_3_3 := 1.000000; C_3_4 := 0.000000; C_3_5 := 0.000000; C_3_6 := 0.000000; C_3_7 := 0.000000; C_3_8 := 0.000000;
    C_4_1 := 0.000000; C_4_2 := 0.000000; C_4_3 := 0.000000; C_4_4 := 1.000000; C_4_5 := 0.000000; C_4_6 := 0.000000; C_4_7 := 0.000000; C_4_8 := 0.000000;
    C_5_1 := 0.000000; C_5_2 := 0.000000; C_5_3 := 0.000000; C_5_4 := 0.000000; C_5_5 := 1.000000; C_5_6 := 0.000000; C_5_7 := 0.000000; C_5_8 := 0.000000;
    C_6_1 := 0.000000; C_6_2 := 0.000000; C_6_3 := 0.000000; C_6_4 := 0.000000; C_6_5 := 0.000000; C_6_6 := 1.000000; C_6_7 := 0.000000; C_6_8 := 0.000000;
    C_7_1 := 0.000000; C_7_2 := 0.000000; C_7_3 := 0.000000; C_7_4 := 0.000000; C_7_5 := 0.000000; C_7_6 := 0.000000; C_7_7 := 1.000000; C_7_8 := 0.000000;
    C_8_1 := 0.000000; C_8_2 := 0.000000; C_8_3 := 0.000000; C_8_4 := 0.000000; C_8_5 := 0.000000; C_8_6 := 0.000000; C_8_7 := 0.000000; C_8_8 := 1.000000;
    C_3_1 := 0.000100; C_5_1 := -0.000100; C_7_2 := 0.015000; C_8_7 := 0.002500;
    D_1_1 := 0.000000; D_1_2 := 0.000000; D_1_3 := 0.000000; D_1_4 := 0.000000; D_1_5 := 0.000000; D_1_6 := 0.000000; D_1_7 := 0.000000; D_1_8 := 0.000000;
    D_2_1 := 0.000000; D_2_2 := 0.000000; D_2_3 := 0.000000; D_2_4 := 0.000000; D_2_5 := 0.000000; D_2_6 := 0.000000; D_2_7 := 0.000000; D_2_8 := 0.000000;
    D_3_1 := 0.000000; D_3_2 := 0.000000; D_3_3 := 0.000000; D_3_4 := 0.000000; D_3_5 := 0.000000; D_3_6 := 0.000000; D_3_7 := 0.000000; D_3_8 := 0.000000;
    D_4_1 := 0.000000; D_4_2 := 0.000000; D_4_3 := 0.000000; D_4_4 := 0.000000; D_4_5 := 0.000000; D_4_6 := 0.000000; D_4_7 := 0.000000; D_4_8 := 0.000000;
    D_5_1 := 0.000000; D_5_2 := 0.000000; D_5_3 := 0.000000; D_5_4 := 0.000000; D_5_5 := 0.000000; D_5_6 := 0.000000; D_5_7 := 0.000000; D_5_8 := 0.000000;
    D_6_1 := 0.000000; D_6_2 := 0.000000; D_6_3 := 0.000000; D_6_4 := 0.000000; D_6_5 := 0.000000; D_6_6 := 0.000000; D_6_7 := 0.000000; D_6_8 := 0.000000;
    D_7_1 := 0.001200; D_7_2 := 0.000000; D_7_3 := 0.000000; D_7_4 := 0.000000; D_7_5 := 0.000000; D_7_6 := 0.000000; D_7_7 := 0.000000; D_7_8 := 0.000000;
    D_8_1 := 0.000000; D_8_2 := 0.000000; D_8_3 := 0.000000; D_8_4 := 0.000000; D_8_5 := 0.000000; D_8_6 := 0.000000; D_8_7 := 0.000000; D_8_8 := 0.000000;

    (* --- 0.4 Initialize 8x8 Luenberger/Kalman Observer Innovation Gain Matrix L --- *)
    L_1_1 := 0.420000; L_1_2 := 0.015000; L_1_3 := 0.000000; L_1_4 := 0.000000; L_1_5 := 0.000000; L_1_6 := 0.000000; L_1_7 := -0.000200; L_1_8 := 0.000000;
    L_2_1 := 0.850000; L_2_2 := 0.380000; L_2_3 := 0.000000; L_2_4 := 0.000000; L_2_5 := 0.000000; L_2_6 := 0.000000; L_2_7 := -0.004500; L_2_8 := 0.000000;
    L_3_1 := 0.000000; L_3_2 := 0.000000; L_3_3 := 0.460000; L_3_4 := 0.018000; L_3_5 := 0.000500; L_3_6 := 0.000000; L_3_7 := 0.000000; L_3_8 := 0.000000;
    L_4_1 := 0.000000; L_4_2 := 0.000000; L_4_3 := 0.920000; L_4_4 := 0.360000; L_4_5 := 0.002000; L_4_6 := 0.000500; L_4_7 := 0.000000; L_4_8 := 0.000000;
    L_5_1 := 0.000000; L_5_2 := 0.000000; L_5_3 := 0.000500; L_5_4 := 0.000000; L_5_5 := 0.460000; L_5_6 := 0.018000; L_5_7 := 0.000000; L_5_8 := 0.000000;
    L_6_1 := 0.000000; L_6_2 := 0.000000; L_6_3 := 0.002000; L_6_4 := 0.000500; L_6_5 := 0.920000; L_6_6 := 0.360000; L_6_7 := 0.000000; L_6_8 := 0.000000;
    L_7_1 := 0.000000; L_7_2 := 0.012000; L_7_3 := 0.000000; L_7_4 := 0.000000; L_7_5 := 0.000000; L_7_6 := 0.000000; L_7_7 := 0.485000; L_7_8 := 0.000000;
    L_8_1 := 0.000000; L_8_2 := 0.000000; L_8_3 := 0.000000; L_8_4 := 0.000000; L_8_5 := 0.000000; L_8_6 := 0.000000; L_8_7 := 0.000500; L_8_8 := 0.310000;

    (* --- 0.5 Initialize MPC Quadratic Cost Weights Q, R, P, S & Actuator Limits --- *)
    Q_w_1 := 180.0000; R_w_1 := 0.4500; P_w_1 := 360.0000; S_w_1 := 1.2000;
    u_min_1 := -100.00; u_max_1 := 100.00; du_max_1 := 12.00;
    Q_w_2 := 25.0000; R_w_2 := 0.2500; P_w_2 := 50.0000; S_w_2 := 0.8000;
    u_min_2 := -100.00; u_max_2 := 100.00; du_max_2 := 25.00;
    Q_w_3 := 2500.0000; R_w_3 := 0.2500; P_w_3 := 5000.0000; S_w_3 := 0.8000;
    u_min_3 := -100.00; u_max_3 := 100.00; du_max_3 := 25.00;
    Q_w_4 := 120.0000; R_w_4 := 0.2500; P_w_4 := 240.0000; S_w_4 := 0.8000;
    u_min_4 := -100.00; u_max_4 := 100.00; du_max_4 := 25.00;
    Q_w_5 := 2500.0000; R_w_5 := 0.2500; P_w_5 := 5000.0000; S_w_5 := 0.8000;
    u_min_5 := -100.00; u_max_5 := 100.00; du_max_5 := 25.00;
    Q_w_6 := 120.0000; R_w_6 := 0.4000; P_w_6 := 240.0000; S_w_6 := 1.1000;
    u_min_6 := 0.00; u_max_6 := 100.00; du_max_6 := 14.00;
    Q_w_7 := 14.0000; R_w_7 := 0.3500; P_w_7 := 28.0000; S_w_7 := 0.9000;
    u_min_7 := 0.00; u_max_7 := 100.00; du_max_7 := 16.00;
    Q_w_8 := 2.5000; R_w_8 := 0.8000; P_w_8 := 5.0000; S_w_8 := 0.5000;
    u_min_8 := -100.00; u_max_8 := 100.00; du_max_8 := 4.00;

    (* --- 0.6 Initialize State Observer Vectors to Physical Safe Idle --- *)
    x_hat_1 := rPos_CornerFL_mm; x_hat_2 := 0.0; x_hat_3 := 0.0; x_hat_4 := 0.0;
    x_hat_5 := 0.0; x_hat_6 := 0.0; x_hat_7 := rTMR_MainPress_ChA_bar; x_hat_8 := rTMR_BilletPyro_ChA_degC;

    (* --- 0.7 Initialize 24-Tag ANSI/ISA-18.2 Multi-Tier Alarm Limits --- *)
    rAlm_HH_1 := 415.000; rAlm_H_1 := 398.000; rAlm_L_1 := 2.000; rAlm_LL_1 := -5.000; rAlm_DB_1 := 4.000; rAlm_Deb_1 := 0.030;
    rAlm_HH_2 := 410.000; rAlm_H_2 := 395.000; rAlm_L_2 := 280.000; rAlm_LL_2 := 240.000; rAlm_DB_2 := 5.000; rAlm_Deb_2 := 0.100;
    rAlm_HH_3 := 0.220; rAlm_H_3 := 0.175; rAlm_L_3 := -0.010; rAlm_LL_3 := -0.050; rAlm_DB_3 := 0.010; rAlm_Deb_3 := 0.016;
    rAlm_HH_4 := 18500.000; rAlm_H_4 := 15000.000; rAlm_L_4 := -15000.000; rAlm_LL_4 := -18500.000; rAlm_DB_4 := 400.000; rAlm_Deb_4 := 0.020;
    rAlm_HH_5 := 16000.000; rAlm_H_5 := 13000.000; rAlm_L_5 := -13000.000; rAlm_LL_5 := -16000.000; rAlm_DB_5 := 400.000; rAlm_Deb_5 := 0.020;
    rAlm_HH_6 := 52500.000; rAlm_H_6 := 49500.000; rAlm_L_6 := -500.000; rAlm_LL_6 := -1500.000; rAlm_DB_6 := 350.000; rAlm_Deb_6 := 0.020;
    rAlm_HH_7 := 1240.000; rAlm_H_7 := 1210.000; rAlm_L_7 := 1060.000; rAlm_LL_7 := 990.000; rAlm_DB_7 := 8.000; rAlm_Deb_7 := 0.150;
    rAlm_HH_8 := 320.000; rAlm_H_8 := 285.000; rAlm_L_8 := 195.000; rAlm_LL_8 := 160.000; rAlm_DB_8 := 5.000; rAlm_Deb_8 := 0.500;
    rAlm_HH_9 := 320.000; rAlm_H_9 := 285.000; rAlm_L_9 := 195.000; rAlm_LL_9 := 160.000; rAlm_DB_9 := 5.000; rAlm_Deb_9 := 0.500;
    rAlm_HH_10 := 65.000; rAlm_H_10 := 55.000; rAlm_L_10 := 28.000; rAlm_LL_10 := 18.000; rAlm_DB_10 := 1.500; rAlm_Deb_10 := 1.000;
    rAlm_HH_11 := 95.000; rAlm_H_11 := 88.000; rAlm_L_11 := 55.000; rAlm_LL_11 := 40.000; rAlm_DB_11 := 2.000; rAlm_Deb_11 := 0.500;
    rAlm_HH_12 := 295.000; rAlm_H_12 := 280.000; rAlm_L_12 := 250.000; rAlm_LL_12 := 230.000; rAlm_DB_12 := 3.000; rAlm_Deb_12 := 1.000;
    rAlm_HH_13 := 19.000; rAlm_H_13 := 17.000; rAlm_L_13 := 10.000; rAlm_LL_13 := 8.000; rAlm_DB_13 := 0.500; rAlm_Deb_13 := 2.000;
    rAlm_HH_14 := 12.000; rAlm_H_14 := 7.500; rAlm_L_14 := -7.500; rAlm_LL_14 := -12.000; rAlm_DB_14 := 0.800; rAlm_Deb_14 := 0.040;
    rAlm_HH_15 := 12.000; rAlm_H_15 := 7.500; rAlm_L_15 := -7.500; rAlm_LL_15 := -12.000; rAlm_DB_15 := 0.800; rAlm_Deb_15 := 0.040;
    rAlm_HH_16 := 12.000; rAlm_H_16 := 7.500; rAlm_L_16 := -7.500; rAlm_LL_16 := -12.000; rAlm_DB_16 := 0.800; rAlm_Deb_16 := 0.040;
    rAlm_HH_17 := 12.000; rAlm_H_17 := 7.500; rAlm_L_17 := -7.500; rAlm_LL_17 := -12.000; rAlm_DB_17 := 0.800; rAlm_Deb_17 := 0.040;
    rAlm_HH_18 := 415.000; rAlm_H_18 := 395.000; rAlm_L_18 := 5.000; rAlm_LL_18 := -5.000; rAlm_DB_18 := 4.000; rAlm_Deb_18 := 0.030;
    rAlm_HH_19 := 415.000; rAlm_H_19 := 395.000; rAlm_L_19 := 5.000; rAlm_LL_19 := -5.000; rAlm_DB_19 := 4.000; rAlm_Deb_19 := 0.030;
    rAlm_HH_20 := 415.000; rAlm_H_20 := 395.000; rAlm_L_20 := 5.000; rAlm_LL_20 := -5.000; rAlm_DB_20 := 4.000; rAlm_Deb_20 := 0.030;
    rAlm_HH_21 := 415.000; rAlm_H_21 := 395.000; rAlm_L_21 := 5.000; rAlm_LL_21 := -5.000; rAlm_DB_21 := 4.000; rAlm_Deb_21 := 0.030;
    rAlm_HH_22 := 440.000; rAlm_H_22 := 395.000; rAlm_L_22 := -10.000; rAlm_LL_22 := -25.000; rAlm_DB_22 := 8.000; rAlm_Deb_22 := 0.200;
    rAlm_HH_23 := 12.500; rAlm_H_23 := 10.500; rAlm_L_23 := 6.000; rAlm_LL_23 := 4.000; rAlm_DB_23 := 0.400; rAlm_Deb_23 := 0.250;
    rAlm_HH_24 := 9.500; rAlm_H_24 := 8.000; rAlm_L_24 := 4.500; rAlm_LL_24 := 3.000; rAlm_DB_24 := 0.300; rAlm_Deb_24 := 0.250;

    (* --- 0.8 Initialize Rolling 50-Part SPC Buffers --- *)
    FOR iLoop := 0 TO 49 DO
        aSPC_BDC_mm[iLoop] := rRecipe_BDC_Height_mm;
        aSPC_Force_kN[iLoop] := rRecipe_TargetForce_kN;
        aSPC_Tilt_mm[iLoop] := 0.050;
        aSPC_BilletTemp_degC[iLoop] := 1140.0;
        aSPC_Energy_kJ[iLoop] := 4250.0;
    END_FOR;
    bFirstScan := FALSE;
END_IF;

(* ================================================================================================== *)
(* PHASE 1: 6-TRIAD 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING WITH BUMPLESS DEGRADATION            *)
(* ================================================================================================== *)
(* --- 1.1 TMR Triad 1: MainPos [mm] --- *)
rTMR_MainPos_Prev_mm := rTMR_MainPos_Voted_mm;
(* Out-of-range hardware wire-break / short-circuit checks *)
IF (rTMR_MainPos_ChA_mm < -10.00) OR (rTMR_MainPos_ChA_mm > 2500.00) THEN bTMR_MainPos_FaultA := TRUE; END_IF;
IF (rTMR_MainPos_ChB_mm < -10.00) OR (rTMR_MainPos_ChB_mm > 2500.00) THEN bTMR_MainPos_FaultB := TRUE; END_IF;
IF (rTMR_MainPos_ChC_mm < -10.00) OR (rTMR_MainPos_ChC_mm > 2500.00) THEN bTMR_MainPos_FaultC := TRUE; END_IF;

(* Pairwise discrepancy calculations & 50 ms persistence timers *)
IF ABS(rTMR_MainPos_ChA_mm - rTMR_MainPos_ChB_mm) > rTMR_MainPos_DiscLim THEN
    rTMR_MainPos_TmrAB_s := rTMR_MainPos_TmrAB_s + rTs_s;
ELSE
    rTMR_MainPos_TmrAB_s := MAX(0.0, rTMR_MainPos_TmrAB_s - rTs_s * 0.5);
END_IF;
IF ABS(rTMR_MainPos_ChB_mm - rTMR_MainPos_ChC_mm) > rTMR_MainPos_DiscLim THEN
    rTMR_MainPos_TmrBC_s := rTMR_MainPos_TmrBC_s + rTs_s;
ELSE
    rTMR_MainPos_TmrBC_s := MAX(0.0, rTMR_MainPos_TmrBC_s - rTs_s * 0.5);
END_IF;
IF ABS(rTMR_MainPos_ChC_mm - rTMR_MainPos_ChA_mm) > rTMR_MainPos_DiscLim THEN
    rTMR_MainPos_TmrCA_s := rTMR_MainPos_TmrCA_s + rTs_s;
ELSE
    rTMR_MainPos_TmrCA_s := MAX(0.0, rTMR_MainPos_TmrCA_s - rTs_s * 0.5);
END_IF;

(* Isolate single divergent channel after 50 ms discrepancy persistence *)
IF (rTMR_MainPos_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_MainPos_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_MainPos_TmrBC_s < rTMR_Debounce_s) THEN
    bTMR_MainPos_FaultA := TRUE;
END_IF;
IF (rTMR_MainPos_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_MainPos_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_MainPos_TmrCA_s < rTMR_Debounce_s) THEN
    bTMR_MainPos_FaultB := TRUE;
END_IF;
IF (rTMR_MainPos_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_MainPos_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_MainPos_TmrAB_s < rTMR_Debounce_s) THEN
    bTMR_MainPos_FaultC := TRUE;
END_IF;

(* Reset healthy TMR flags on explicit operator acknowledgment if sensors within tolerance *)
IF bCmd_AlarmAckAll THEN
    IF (rTMR_MainPos_ChA_mm >= -10.00) AND (rTMR_MainPos_ChA_mm <= 2500.00) AND (ABS(rTMR_MainPos_ChA_mm - rTMR_MainPos_ChB_mm) <= rTMR_MainPos_DiscLim) THEN bTMR_MainPos_FaultA := FALSE; END_IF;
    IF (rTMR_MainPos_ChB_mm >= -10.00) AND (rTMR_MainPos_ChB_mm <= 2500.00) AND (ABS(rTMR_MainPos_ChB_mm - rTMR_MainPos_ChC_mm) <= rTMR_MainPos_DiscLim) THEN bTMR_MainPos_FaultB := FALSE; END_IF;
    IF (rTMR_MainPos_ChC_mm >= -10.00) AND (rTMR_MainPos_ChC_mm <= 2500.00) AND (ABS(rTMR_MainPos_ChC_mm - rTMR_MainPos_ChA_mm) <= rTMR_MainPos_DiscLim) THEN bTMR_MainPos_FaultC := FALSE; END_IF;
END_IF;

(* Count healthy channels and execute bumpless voting degradation: 2oo3 -> 1oo2 -> 1oo1 -> Observer *)
nTMR_MainPos_Healthy := 0;
IF NOT bTMR_MainPos_FaultA THEN nTMR_MainPos_Healthy := nTMR_MainPos_Healthy + 1; END_IF;
IF NOT bTMR_MainPos_FaultB THEN nTMR_MainPos_Healthy := nTMR_MainPos_Healthy + 1; END_IF;
IF NOT bTMR_MainPos_FaultC THEN nTMR_MainPos_Healthy := nTMR_MainPos_Healthy + 1; END_IF;

IF nTMR_MainPos_Healthy = 3 THEN
    nTMR_MainPos_Mode := 3; (* 2oo3 Median Selector *)
    IF ((rTMR_MainPos_ChA_mm >= rTMR_MainPos_ChB_mm) AND (rTMR_MainPos_ChA_mm <= rTMR_MainPos_ChC_mm)) OR ((rTMR_MainPos_ChA_mm <= rTMR_MainPos_ChB_mm) AND (rTMR_MainPos_ChA_mm >= rTMR_MainPos_ChC_mm)) THEN
        rTMR_MainPos_Voted_mm := rTMR_MainPos_ChA_mm;
    ELSIF ((rTMR_MainPos_ChB_mm >= rTMR_MainPos_ChA_mm) AND (rTMR_MainPos_ChB_mm <= rTMR_MainPos_ChC_mm)) OR ((rTMR_MainPos_ChB_mm <= rTMR_MainPos_ChA_mm) AND (rTMR_MainPos_ChB_mm >= rTMR_MainPos_ChC_mm)) THEN
        rTMR_MainPos_Voted_mm := rTMR_MainPos_ChB_mm;
    ELSE
        rTMR_MainPos_Voted_mm := rTMR_MainPos_ChC_mm;
    END_IF;
ELSIF nTMR_MainPos_Healthy = 2 THEN
    nTMR_MainPos_Mode := 2; (* 1oo2 Arithmetic Mean of Remaining Pair *)
    IF bTMR_MainPos_FaultA THEN
        rTMR_MainPos_Voted_mm := 0.5 * (rTMR_MainPos_ChB_mm + rTMR_MainPos_ChC_mm);
    ELSIF bTMR_MainPos_FaultB THEN
        rTMR_MainPos_Voted_mm := 0.5 * (rTMR_MainPos_ChA_mm + rTMR_MainPos_ChC_mm);
    ELSE
        rTMR_MainPos_Voted_mm := 0.5 * (rTMR_MainPos_ChA_mm + rTMR_MainPos_ChB_mm);
    END_IF;
ELSIF nTMR_MainPos_Healthy = 1 THEN
    nTMR_MainPos_Mode := 1; (* 1oo1 Simplex Channel with Bumpless Transition Clamp *)
    IF NOT bTMR_MainPos_FaultA THEN
        rTMR_MainPos_Voted_mm := rTMR_MainPos_ChA_mm;
    ELSIF NOT bTMR_MainPos_FaultB THEN
        rTMR_MainPos_Voted_mm := rTMR_MainPos_ChB_mm;
    ELSE
        rTMR_MainPos_Voted_mm := rTMR_MainPos_ChC_mm;
    END_IF;
ELSE
    nTMR_MainPos_Mode := 0; (* 0oo3 Complete Sensor Loss -> State-Space Observer Fallback *)
    rTMR_MainPos_Voted_mm := x_hat_1;
END_IF;

(* Bumpless rate-of-change clamp on mode transitions *)
IF (rTMR_MainPos_Voted_mm - rTMR_MainPos_Prev_mm) > 10.00 THEN
    IF nTMR_MainPos_Mode < 3 THEN rTMR_MainPos_Voted_mm := rTMR_MainPos_Prev_mm + 10.00; END_IF;
ELSIF (rTMR_MainPos_Voted_mm - rTMR_MainPos_Prev_mm) < -10.00 THEN
    IF nTMR_MainPos_Mode < 3 THEN rTMR_MainPos_Voted_mm := rTMR_MainPos_Prev_mm - 10.00; END_IF;
END_IF;

(* --- 1.2 TMR Triad 2: MainPress [bar] --- *)
rTMR_MainPress_Prev_bar := rTMR_MainPress_Voted_bar;
(* Out-of-range hardware wire-break / short-circuit checks *)
IF (rTMR_MainPress_ChA_bar < -5.00) OR (rTMR_MainPress_ChA_bar > 450.00) THEN bTMR_MainPress_FaultA := TRUE; END_IF;
IF (rTMR_MainPress_ChB_bar < -5.00) OR (rTMR_MainPress_ChB_bar > 450.00) THEN bTMR_MainPress_FaultB := TRUE; END_IF;
IF (rTMR_MainPress_ChC_bar < -5.00) OR (rTMR_MainPress_ChC_bar > 450.00) THEN bTMR_MainPress_FaultC := TRUE; END_IF;

(* Pairwise discrepancy calculations & 50 ms persistence timers *)
IF ABS(rTMR_MainPress_ChA_bar - rTMR_MainPress_ChB_bar) > rTMR_MainPress_DiscLim THEN
    rTMR_MainPress_TmrAB_s := rTMR_MainPress_TmrAB_s + rTs_s;
ELSE
    rTMR_MainPress_TmrAB_s := MAX(0.0, rTMR_MainPress_TmrAB_s - rTs_s * 0.5);
END_IF;
IF ABS(rTMR_MainPress_ChB_bar - rTMR_MainPress_ChC_bar) > rTMR_MainPress_DiscLim THEN
    rTMR_MainPress_TmrBC_s := rTMR_MainPress_TmrBC_s + rTs_s;
ELSE
    rTMR_MainPress_TmrBC_s := MAX(0.0, rTMR_MainPress_TmrBC_s - rTs_s * 0.5);
END_IF;
IF ABS(rTMR_MainPress_ChC_bar - rTMR_MainPress_ChA_bar) > rTMR_MainPress_DiscLim THEN
    rTMR_MainPress_TmrCA_s := rTMR_MainPress_TmrCA_s + rTs_s;
ELSE
    rTMR_MainPress_TmrCA_s := MAX(0.0, rTMR_MainPress_TmrCA_s - rTs_s * 0.5);
END_IF;

(* Isolate single divergent channel after 50 ms discrepancy persistence *)
IF (rTMR_MainPress_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_MainPress_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_MainPress_TmrBC_s < rTMR_Debounce_s) THEN
    bTMR_MainPress_FaultA := TRUE;
END_IF;
IF (rTMR_MainPress_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_MainPress_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_MainPress_TmrCA_s < rTMR_Debounce_s) THEN
    bTMR_MainPress_FaultB := TRUE;
END_IF;
IF (rTMR_MainPress_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_MainPress_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_MainPress_TmrAB_s < rTMR_Debounce_s) THEN
    bTMR_MainPress_FaultC := TRUE;
END_IF;

(* Reset healthy TMR flags on explicit operator acknowledgment if sensors within tolerance *)
IF bCmd_AlarmAckAll THEN
    IF (rTMR_MainPress_ChA_bar >= -5.00) AND (rTMR_MainPress_ChA_bar <= 450.00) AND (ABS(rTMR_MainPress_ChA_bar - rTMR_MainPress_ChB_bar) <= rTMR_MainPress_DiscLim) THEN bTMR_MainPress_FaultA := FALSE; END_IF;
    IF (rTMR_MainPress_ChB_bar >= -5.00) AND (rTMR_MainPress_ChB_bar <= 450.00) AND (ABS(rTMR_MainPress_ChB_bar - rTMR_MainPress_ChC_bar) <= rTMR_MainPress_DiscLim) THEN bTMR_MainPress_FaultB := FALSE; END_IF;
    IF (rTMR_MainPress_ChC_bar >= -5.00) AND (rTMR_MainPress_ChC_bar <= 450.00) AND (ABS(rTMR_MainPress_ChC_bar - rTMR_MainPress_ChA_bar) <= rTMR_MainPress_DiscLim) THEN bTMR_MainPress_FaultC := FALSE; END_IF;
END_IF;

(* Count healthy channels and execute bumpless voting degradation: 2oo3 -> 1oo2 -> 1oo1 -> Observer *)
nTMR_MainPress_Healthy := 0;
IF NOT bTMR_MainPress_FaultA THEN nTMR_MainPress_Healthy := nTMR_MainPress_Healthy + 1; END_IF;
IF NOT bTMR_MainPress_FaultB THEN nTMR_MainPress_Healthy := nTMR_MainPress_Healthy + 1; END_IF;
IF NOT bTMR_MainPress_FaultC THEN nTMR_MainPress_Healthy := nTMR_MainPress_Healthy + 1; END_IF;

IF nTMR_MainPress_Healthy = 3 THEN
    nTMR_MainPress_Mode := 3; (* 2oo3 Median Selector *)
    IF ((rTMR_MainPress_ChA_bar >= rTMR_MainPress_ChB_bar) AND (rTMR_MainPress_ChA_bar <= rTMR_MainPress_ChC_bar)) OR ((rTMR_MainPress_ChA_bar <= rTMR_MainPress_ChB_bar) AND (rTMR_MainPress_ChA_bar >= rTMR_MainPress_ChC_bar)) THEN
        rTMR_MainPress_Voted_bar := rTMR_MainPress_ChA_bar;
    ELSIF ((rTMR_MainPress_ChB_bar >= rTMR_MainPress_ChA_bar) AND (rTMR_MainPress_ChB_bar <= rTMR_MainPress_ChC_bar)) OR ((rTMR_MainPress_ChB_bar <= rTMR_MainPress_ChA_bar) AND (rTMR_MainPress_ChB_bar >= rTMR_MainPress_ChC_bar)) THEN
        rTMR_MainPress_Voted_bar := rTMR_MainPress_ChB_bar;
    ELSE
        rTMR_MainPress_Voted_bar := rTMR_MainPress_ChC_bar;
    END_IF;
ELSIF nTMR_MainPress_Healthy = 2 THEN
    nTMR_MainPress_Mode := 2; (* 1oo2 Arithmetic Mean of Remaining Pair *)
    IF bTMR_MainPress_FaultA THEN
        rTMR_MainPress_Voted_bar := 0.5 * (rTMR_MainPress_ChB_bar + rTMR_MainPress_ChC_bar);
    ELSIF bTMR_MainPress_FaultB THEN
        rTMR_MainPress_Voted_bar := 0.5 * (rTMR_MainPress_ChA_bar + rTMR_MainPress_ChC_bar);
    ELSE
        rTMR_MainPress_Voted_bar := 0.5 * (rTMR_MainPress_ChA_bar + rTMR_MainPress_ChB_bar);
    END_IF;
ELSIF nTMR_MainPress_Healthy = 1 THEN
    nTMR_MainPress_Mode := 1; (* 1oo1 Simplex Channel with Bumpless Transition Clamp *)
    IF NOT bTMR_MainPress_FaultA THEN
        rTMR_MainPress_Voted_bar := rTMR_MainPress_ChA_bar;
    ELSIF NOT bTMR_MainPress_FaultB THEN
        rTMR_MainPress_Voted_bar := rTMR_MainPress_ChB_bar;
    ELSE
        rTMR_MainPress_Voted_bar := rTMR_MainPress_ChC_bar;
    END_IF;
ELSE
    nTMR_MainPress_Mode := 0; (* 0oo3 Complete Sensor Loss -> State-Space Observer Fallback *)
    rTMR_MainPress_Voted_bar := x_hat_7;
END_IF;

(* Bumpless rate-of-change clamp on mode transitions *)
IF (rTMR_MainPress_Voted_bar - rTMR_MainPress_Prev_bar) > 15.00 THEN
    IF nTMR_MainPress_Mode < 3 THEN rTMR_MainPress_Voted_bar := rTMR_MainPress_Prev_bar + 15.00; END_IF;
ELSIF (rTMR_MainPress_Voted_bar - rTMR_MainPress_Prev_bar) < -15.00 THEN
    IF nTMR_MainPress_Mode < 3 THEN rTMR_MainPress_Voted_bar := rTMR_MainPress_Prev_bar - 15.00; END_IF;
END_IF;

(* --- 1.3 TMR Triad 3: AccumPress [bar] --- *)
rTMR_AccumPress_Prev_bar := rTMR_AccumPress_Voted_bar;
(* Out-of-range hardware wire-break / short-circuit checks *)
IF (rTMR_AccumPress_ChA_bar < 0.00) OR (rTMR_AccumPress_ChA_bar > 450.00) THEN bTMR_AccumPress_FaultA := TRUE; END_IF;
IF (rTMR_AccumPress_ChB_bar < 0.00) OR (rTMR_AccumPress_ChB_bar > 450.00) THEN bTMR_AccumPress_FaultB := TRUE; END_IF;
IF (rTMR_AccumPress_ChC_bar < 0.00) OR (rTMR_AccumPress_ChC_bar > 450.00) THEN bTMR_AccumPress_FaultC := TRUE; END_IF;

(* Pairwise discrepancy calculations & 50 ms persistence timers *)
IF ABS(rTMR_AccumPress_ChA_bar - rTMR_AccumPress_ChB_bar) > rTMR_AccumPress_DiscLim THEN
    rTMR_AccumPress_TmrAB_s := rTMR_AccumPress_TmrAB_s + rTs_s;
ELSE
    rTMR_AccumPress_TmrAB_s := MAX(0.0, rTMR_AccumPress_TmrAB_s - rTs_s * 0.5);
END_IF;
IF ABS(rTMR_AccumPress_ChB_bar - rTMR_AccumPress_ChC_bar) > rTMR_AccumPress_DiscLim THEN
    rTMR_AccumPress_TmrBC_s := rTMR_AccumPress_TmrBC_s + rTs_s;
ELSE
    rTMR_AccumPress_TmrBC_s := MAX(0.0, rTMR_AccumPress_TmrBC_s - rTs_s * 0.5);
END_IF;
IF ABS(rTMR_AccumPress_ChC_bar - rTMR_AccumPress_ChA_bar) > rTMR_AccumPress_DiscLim THEN
    rTMR_AccumPress_TmrCA_s := rTMR_AccumPress_TmrCA_s + rTs_s;
ELSE
    rTMR_AccumPress_TmrCA_s := MAX(0.0, rTMR_AccumPress_TmrCA_s - rTs_s * 0.5);
END_IF;

(* Isolate single divergent channel after 50 ms discrepancy persistence *)
IF (rTMR_AccumPress_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_AccumPress_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_AccumPress_TmrBC_s < rTMR_Debounce_s) THEN
    bTMR_AccumPress_FaultA := TRUE;
END_IF;
IF (rTMR_AccumPress_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_AccumPress_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_AccumPress_TmrCA_s < rTMR_Debounce_s) THEN
    bTMR_AccumPress_FaultB := TRUE;
END_IF;
IF (rTMR_AccumPress_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_AccumPress_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_AccumPress_TmrAB_s < rTMR_Debounce_s) THEN
    bTMR_AccumPress_FaultC := TRUE;
END_IF;

(* Reset healthy TMR flags on explicit operator acknowledgment if sensors within tolerance *)
IF bCmd_AlarmAckAll THEN
    IF (rTMR_AccumPress_ChA_bar >= 0.00) AND (rTMR_AccumPress_ChA_bar <= 450.00) AND (ABS(rTMR_AccumPress_ChA_bar - rTMR_AccumPress_ChB_bar) <= rTMR_AccumPress_DiscLim) THEN bTMR_AccumPress_FaultA := FALSE; END_IF;
    IF (rTMR_AccumPress_ChB_bar >= 0.00) AND (rTMR_AccumPress_ChB_bar <= 450.00) AND (ABS(rTMR_AccumPress_ChB_bar - rTMR_AccumPress_ChC_bar) <= rTMR_AccumPress_DiscLim) THEN bTMR_AccumPress_FaultB := FALSE; END_IF;
    IF (rTMR_AccumPress_ChC_bar >= 0.00) AND (rTMR_AccumPress_ChC_bar <= 450.00) AND (ABS(rTMR_AccumPress_ChC_bar - rTMR_AccumPress_ChA_bar) <= rTMR_AccumPress_DiscLim) THEN bTMR_AccumPress_FaultC := FALSE; END_IF;
END_IF;

(* Count healthy channels and execute bumpless voting degradation: 2oo3 -> 1oo2 -> 1oo1 -> Observer *)
nTMR_AccumPress_Healthy := 0;
IF NOT bTMR_AccumPress_FaultA THEN nTMR_AccumPress_Healthy := nTMR_AccumPress_Healthy + 1; END_IF;
IF NOT bTMR_AccumPress_FaultB THEN nTMR_AccumPress_Healthy := nTMR_AccumPress_Healthy + 1; END_IF;
IF NOT bTMR_AccumPress_FaultC THEN nTMR_AccumPress_Healthy := nTMR_AccumPress_Healthy + 1; END_IF;

IF nTMR_AccumPress_Healthy = 3 THEN
    nTMR_AccumPress_Mode := 3; (* 2oo3 Median Selector *)
    IF ((rTMR_AccumPress_ChA_bar >= rTMR_AccumPress_ChB_bar) AND (rTMR_AccumPress_ChA_bar <= rTMR_AccumPress_ChC_bar)) OR ((rTMR_AccumPress_ChA_bar <= rTMR_AccumPress_ChB_bar) AND (rTMR_AccumPress_ChA_bar >= rTMR_AccumPress_ChC_bar)) THEN
        rTMR_AccumPress_Voted_bar := rTMR_AccumPress_ChA_bar;
    ELSIF ((rTMR_AccumPress_ChB_bar >= rTMR_AccumPress_ChA_bar) AND (rTMR_AccumPress_ChB_bar <= rTMR_AccumPress_ChC_bar)) OR ((rTMR_AccumPress_ChB_bar <= rTMR_AccumPress_ChA_bar) AND (rTMR_AccumPress_ChB_bar >= rTMR_AccumPress_ChC_bar)) THEN
        rTMR_AccumPress_Voted_bar := rTMR_AccumPress_ChB_bar;
    ELSE
        rTMR_AccumPress_Voted_bar := rTMR_AccumPress_ChC_bar;
    END_IF;
ELSIF nTMR_AccumPress_Healthy = 2 THEN
    nTMR_AccumPress_Mode := 2; (* 1oo2 Arithmetic Mean of Remaining Pair *)
    IF bTMR_AccumPress_FaultA THEN
        rTMR_AccumPress_Voted_bar := 0.5 * (rTMR_AccumPress_ChB_bar + rTMR_AccumPress_ChC_bar);
    ELSIF bTMR_AccumPress_FaultB THEN
        rTMR_AccumPress_Voted_bar := 0.5 * (rTMR_AccumPress_ChA_bar + rTMR_AccumPress_ChC_bar);
    ELSE
        rTMR_AccumPress_Voted_bar := 0.5 * (rTMR_AccumPress_ChA_bar + rTMR_AccumPress_ChB_bar);
    END_IF;
ELSIF nTMR_AccumPress_Healthy = 1 THEN
    nTMR_AccumPress_Mode := 1; (* 1oo1 Simplex Channel with Bumpless Transition Clamp *)
    IF NOT bTMR_AccumPress_FaultA THEN
        rTMR_AccumPress_Voted_bar := rTMR_AccumPress_ChA_bar;
    ELSIF NOT bTMR_AccumPress_FaultB THEN
        rTMR_AccumPress_Voted_bar := rTMR_AccumPress_ChB_bar;
    ELSE
        rTMR_AccumPress_Voted_bar := rTMR_AccumPress_ChC_bar;
    END_IF;
ELSE
    nTMR_AccumPress_Mode := 0; (* 0oo3 Complete Sensor Loss -> State-Space Observer Fallback *)
    rTMR_AccumPress_Voted_bar := rTMR_AccumPress_Prev_bar;
END_IF;

(* Bumpless rate-of-change clamp on mode transitions *)
IF (rTMR_AccumPress_Voted_bar - rTMR_AccumPress_Prev_bar) > 10.00 THEN
    IF nTMR_AccumPress_Mode < 3 THEN rTMR_AccumPress_Voted_bar := rTMR_AccumPress_Prev_bar + 10.00; END_IF;
ELSIF (rTMR_AccumPress_Voted_bar - rTMR_AccumPress_Prev_bar) < -10.00 THEN
    IF nTMR_AccumPress_Mode < 3 THEN rTMR_AccumPress_Voted_bar := rTMR_AccumPress_Prev_bar - 10.00; END_IF;
END_IF;

(* --- 1.4 TMR Triad 4: RollTilt [mrad] --- *)
rTMR_RollTilt_Prev_mrad := rTMR_RollTilt_Voted_mrad;
(* Out-of-range hardware wire-break / short-circuit checks *)
IF (rTMR_RollTilt_ChA_mrad < -25.00) OR (rTMR_RollTilt_ChA_mrad > 25.00) THEN bTMR_RollTilt_FaultA := TRUE; END_IF;
IF (rTMR_RollTilt_ChB_mrad < -25.00) OR (rTMR_RollTilt_ChB_mrad > 25.00) THEN bTMR_RollTilt_FaultB := TRUE; END_IF;
IF (rTMR_RollTilt_ChC_mrad < -25.00) OR (rTMR_RollTilt_ChC_mrad > 25.00) THEN bTMR_RollTilt_FaultC := TRUE; END_IF;

(* Pairwise discrepancy calculations & 50 ms persistence timers *)
IF ABS(rTMR_RollTilt_ChA_mrad - rTMR_RollTilt_ChB_mrad) > rTMR_RollTilt_DiscLim THEN
    rTMR_RollTilt_TmrAB_s := rTMR_RollTilt_TmrAB_s + rTs_s;
ELSE
    rTMR_RollTilt_TmrAB_s := MAX(0.0, rTMR_RollTilt_TmrAB_s - rTs_s * 0.5);
END_IF;
IF ABS(rTMR_RollTilt_ChB_mrad - rTMR_RollTilt_ChC_mrad) > rTMR_RollTilt_DiscLim THEN
    rTMR_RollTilt_TmrBC_s := rTMR_RollTilt_TmrBC_s + rTs_s;
ELSE
    rTMR_RollTilt_TmrBC_s := MAX(0.0, rTMR_RollTilt_TmrBC_s - rTs_s * 0.5);
END_IF;
IF ABS(rTMR_RollTilt_ChC_mrad - rTMR_RollTilt_ChA_mrad) > rTMR_RollTilt_DiscLim THEN
    rTMR_RollTilt_TmrCA_s := rTMR_RollTilt_TmrCA_s + rTs_s;
ELSE
    rTMR_RollTilt_TmrCA_s := MAX(0.0, rTMR_RollTilt_TmrCA_s - rTs_s * 0.5);
END_IF;

(* Isolate single divergent channel after 50 ms discrepancy persistence *)
IF (rTMR_RollTilt_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_RollTilt_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_RollTilt_TmrBC_s < rTMR_Debounce_s) THEN
    bTMR_RollTilt_FaultA := TRUE;
END_IF;
IF (rTMR_RollTilt_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_RollTilt_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_RollTilt_TmrCA_s < rTMR_Debounce_s) THEN
    bTMR_RollTilt_FaultB := TRUE;
END_IF;
IF (rTMR_RollTilt_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_RollTilt_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_RollTilt_TmrAB_s < rTMR_Debounce_s) THEN
    bTMR_RollTilt_FaultC := TRUE;
END_IF;

(* Reset healthy TMR flags on explicit operator acknowledgment if sensors within tolerance *)
IF bCmd_AlarmAckAll THEN
    IF (rTMR_RollTilt_ChA_mrad >= -25.00) AND (rTMR_RollTilt_ChA_mrad <= 25.00) AND (ABS(rTMR_RollTilt_ChA_mrad - rTMR_RollTilt_ChB_mrad) <= rTMR_RollTilt_DiscLim) THEN bTMR_RollTilt_FaultA := FALSE; END_IF;
    IF (rTMR_RollTilt_ChB_mrad >= -25.00) AND (rTMR_RollTilt_ChB_mrad <= 25.00) AND (ABS(rTMR_RollTilt_ChB_mrad - rTMR_RollTilt_ChC_mrad) <= rTMR_RollTilt_DiscLim) THEN bTMR_RollTilt_FaultB := FALSE; END_IF;
    IF (rTMR_RollTilt_ChC_mrad >= -25.00) AND (rTMR_RollTilt_ChC_mrad <= 25.00) AND (ABS(rTMR_RollTilt_ChC_mrad - rTMR_RollTilt_ChA_mrad) <= rTMR_RollTilt_DiscLim) THEN bTMR_RollTilt_FaultC := FALSE; END_IF;
END_IF;

(* Count healthy channels and execute bumpless voting degradation: 2oo3 -> 1oo2 -> 1oo1 -> Observer *)
nTMR_RollTilt_Healthy := 0;
IF NOT bTMR_RollTilt_FaultA THEN nTMR_RollTilt_Healthy := nTMR_RollTilt_Healthy + 1; END_IF;
IF NOT bTMR_RollTilt_FaultB THEN nTMR_RollTilt_Healthy := nTMR_RollTilt_Healthy + 1; END_IF;
IF NOT bTMR_RollTilt_FaultC THEN nTMR_RollTilt_Healthy := nTMR_RollTilt_Healthy + 1; END_IF;

IF nTMR_RollTilt_Healthy = 3 THEN
    nTMR_RollTilt_Mode := 3; (* 2oo3 Median Selector *)
    IF ((rTMR_RollTilt_ChA_mrad >= rTMR_RollTilt_ChB_mrad) AND (rTMR_RollTilt_ChA_mrad <= rTMR_RollTilt_ChC_mrad)) OR ((rTMR_RollTilt_ChA_mrad <= rTMR_RollTilt_ChB_mrad) AND (rTMR_RollTilt_ChA_mrad >= rTMR_RollTilt_ChC_mrad)) THEN
        rTMR_RollTilt_Voted_mrad := rTMR_RollTilt_ChA_mrad;
    ELSIF ((rTMR_RollTilt_ChB_mrad >= rTMR_RollTilt_ChA_mrad) AND (rTMR_RollTilt_ChB_mrad <= rTMR_RollTilt_ChC_mrad)) OR ((rTMR_RollTilt_ChB_mrad <= rTMR_RollTilt_ChA_mrad) AND (rTMR_RollTilt_ChB_mrad >= rTMR_RollTilt_ChC_mrad)) THEN
        rTMR_RollTilt_Voted_mrad := rTMR_RollTilt_ChB_mrad;
    ELSE
        rTMR_RollTilt_Voted_mrad := rTMR_RollTilt_ChC_mrad;
    END_IF;
ELSIF nTMR_RollTilt_Healthy = 2 THEN
    nTMR_RollTilt_Mode := 2; (* 1oo2 Arithmetic Mean of Remaining Pair *)
    IF bTMR_RollTilt_FaultA THEN
        rTMR_RollTilt_Voted_mrad := 0.5 * (rTMR_RollTilt_ChB_mrad + rTMR_RollTilt_ChC_mrad);
    ELSIF bTMR_RollTilt_FaultB THEN
        rTMR_RollTilt_Voted_mrad := 0.5 * (rTMR_RollTilt_ChA_mrad + rTMR_RollTilt_ChC_mrad);
    ELSE
        rTMR_RollTilt_Voted_mrad := 0.5 * (rTMR_RollTilt_ChA_mrad + rTMR_RollTilt_ChB_mrad);
    END_IF;
ELSIF nTMR_RollTilt_Healthy = 1 THEN
    nTMR_RollTilt_Mode := 1; (* 1oo1 Simplex Channel with Bumpless Transition Clamp *)
    IF NOT bTMR_RollTilt_FaultA THEN
        rTMR_RollTilt_Voted_mrad := rTMR_RollTilt_ChA_mrad;
    ELSIF NOT bTMR_RollTilt_FaultB THEN
        rTMR_RollTilt_Voted_mrad := rTMR_RollTilt_ChB_mrad;
    ELSE
        rTMR_RollTilt_Voted_mrad := rTMR_RollTilt_ChC_mrad;
    END_IF;
ELSE
    nTMR_RollTilt_Mode := 0; (* 0oo3 Complete Sensor Loss -> State-Space Observer Fallback *)
    rTMR_RollTilt_Voted_mrad := x_hat_3;
END_IF;

(* Bumpless rate-of-change clamp on mode transitions *)
IF (rTMR_RollTilt_Voted_mrad - rTMR_RollTilt_Prev_mrad) > 0.15 THEN
    IF nTMR_RollTilt_Mode < 3 THEN rTMR_RollTilt_Voted_mrad := rTMR_RollTilt_Prev_mrad + 0.15; END_IF;
ELSIF (rTMR_RollTilt_Voted_mrad - rTMR_RollTilt_Prev_mrad) < -0.15 THEN
    IF nTMR_RollTilt_Mode < 3 THEN rTMR_RollTilt_Voted_mrad := rTMR_RollTilt_Prev_mrad - 0.15; END_IF;
END_IF;

(* --- 1.5 TMR Triad 5: PitchTilt [mrad] --- *)
rTMR_PitchTilt_Prev_mrad := rTMR_PitchTilt_Voted_mrad;
(* Out-of-range hardware wire-break / short-circuit checks *)
IF (rTMR_PitchTilt_ChA_mrad < -25.00) OR (rTMR_PitchTilt_ChA_mrad > 25.00) THEN bTMR_PitchTilt_FaultA := TRUE; END_IF;
IF (rTMR_PitchTilt_ChB_mrad < -25.00) OR (rTMR_PitchTilt_ChB_mrad > 25.00) THEN bTMR_PitchTilt_FaultB := TRUE; END_IF;
IF (rTMR_PitchTilt_ChC_mrad < -25.00) OR (rTMR_PitchTilt_ChC_mrad > 25.00) THEN bTMR_PitchTilt_FaultC := TRUE; END_IF;

(* Pairwise discrepancy calculations & 50 ms persistence timers *)
IF ABS(rTMR_PitchTilt_ChA_mrad - rTMR_PitchTilt_ChB_mrad) > rTMR_PitchTilt_DiscLim THEN
    rTMR_PitchTilt_TmrAB_s := rTMR_PitchTilt_TmrAB_s + rTs_s;
ELSE
    rTMR_PitchTilt_TmrAB_s := MAX(0.0, rTMR_PitchTilt_TmrAB_s - rTs_s * 0.5);
END_IF;
IF ABS(rTMR_PitchTilt_ChB_mrad - rTMR_PitchTilt_ChC_mrad) > rTMR_PitchTilt_DiscLim THEN
    rTMR_PitchTilt_TmrBC_s := rTMR_PitchTilt_TmrBC_s + rTs_s;
ELSE
    rTMR_PitchTilt_TmrBC_s := MAX(0.0, rTMR_PitchTilt_TmrBC_s - rTs_s * 0.5);
END_IF;
IF ABS(rTMR_PitchTilt_ChC_mrad - rTMR_PitchTilt_ChA_mrad) > rTMR_PitchTilt_DiscLim THEN
    rTMR_PitchTilt_TmrCA_s := rTMR_PitchTilt_TmrCA_s + rTs_s;
ELSE
    rTMR_PitchTilt_TmrCA_s := MAX(0.0, rTMR_PitchTilt_TmrCA_s - rTs_s * 0.5);
END_IF;

(* Isolate single divergent channel after 50 ms discrepancy persistence *)
IF (rTMR_PitchTilt_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_PitchTilt_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_PitchTilt_TmrBC_s < rTMR_Debounce_s) THEN
    bTMR_PitchTilt_FaultA := TRUE;
END_IF;
IF (rTMR_PitchTilt_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_PitchTilt_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_PitchTilt_TmrCA_s < rTMR_Debounce_s) THEN
    bTMR_PitchTilt_FaultB := TRUE;
END_IF;
IF (rTMR_PitchTilt_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_PitchTilt_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_PitchTilt_TmrAB_s < rTMR_Debounce_s) THEN
    bTMR_PitchTilt_FaultC := TRUE;
END_IF;

(* Reset healthy TMR flags on explicit operator acknowledgment if sensors within tolerance *)
IF bCmd_AlarmAckAll THEN
    IF (rTMR_PitchTilt_ChA_mrad >= -25.00) AND (rTMR_PitchTilt_ChA_mrad <= 25.00) AND (ABS(rTMR_PitchTilt_ChA_mrad - rTMR_PitchTilt_ChB_mrad) <= rTMR_PitchTilt_DiscLim) THEN bTMR_PitchTilt_FaultA := FALSE; END_IF;
    IF (rTMR_PitchTilt_ChB_mrad >= -25.00) AND (rTMR_PitchTilt_ChB_mrad <= 25.00) AND (ABS(rTMR_PitchTilt_ChB_mrad - rTMR_PitchTilt_ChC_mrad) <= rTMR_PitchTilt_DiscLim) THEN bTMR_PitchTilt_FaultB := FALSE; END_IF;
    IF (rTMR_PitchTilt_ChC_mrad >= -25.00) AND (rTMR_PitchTilt_ChC_mrad <= 25.00) AND (ABS(rTMR_PitchTilt_ChC_mrad - rTMR_PitchTilt_ChA_mrad) <= rTMR_PitchTilt_DiscLim) THEN bTMR_PitchTilt_FaultC := FALSE; END_IF;
END_IF;

(* Count healthy channels and execute bumpless voting degradation: 2oo3 -> 1oo2 -> 1oo1 -> Observer *)
nTMR_PitchTilt_Healthy := 0;
IF NOT bTMR_PitchTilt_FaultA THEN nTMR_PitchTilt_Healthy := nTMR_PitchTilt_Healthy + 1; END_IF;
IF NOT bTMR_PitchTilt_FaultB THEN nTMR_PitchTilt_Healthy := nTMR_PitchTilt_Healthy + 1; END_IF;
IF NOT bTMR_PitchTilt_FaultC THEN nTMR_PitchTilt_Healthy := nTMR_PitchTilt_Healthy + 1; END_IF;

IF nTMR_PitchTilt_Healthy = 3 THEN
    nTMR_PitchTilt_Mode := 3; (* 2oo3 Median Selector *)
    IF ((rTMR_PitchTilt_ChA_mrad >= rTMR_PitchTilt_ChB_mrad) AND (rTMR_PitchTilt_ChA_mrad <= rTMR_PitchTilt_ChC_mrad)) OR ((rTMR_PitchTilt_ChA_mrad <= rTMR_PitchTilt_ChB_mrad) AND (rTMR_PitchTilt_ChA_mrad >= rTMR_PitchTilt_ChC_mrad)) THEN
        rTMR_PitchTilt_Voted_mrad := rTMR_PitchTilt_ChA_mrad;
    ELSIF ((rTMR_PitchTilt_ChB_mrad >= rTMR_PitchTilt_ChA_mrad) AND (rTMR_PitchTilt_ChB_mrad <= rTMR_PitchTilt_ChC_mrad)) OR ((rTMR_PitchTilt_ChB_mrad <= rTMR_PitchTilt_ChA_mrad) AND (rTMR_PitchTilt_ChB_mrad >= rTMR_PitchTilt_ChC_mrad)) THEN
        rTMR_PitchTilt_Voted_mrad := rTMR_PitchTilt_ChB_mrad;
    ELSE
        rTMR_PitchTilt_Voted_mrad := rTMR_PitchTilt_ChC_mrad;
    END_IF;
ELSIF nTMR_PitchTilt_Healthy = 2 THEN
    nTMR_PitchTilt_Mode := 2; (* 1oo2 Arithmetic Mean of Remaining Pair *)
    IF bTMR_PitchTilt_FaultA THEN
        rTMR_PitchTilt_Voted_mrad := 0.5 * (rTMR_PitchTilt_ChB_mrad + rTMR_PitchTilt_ChC_mrad);
    ELSIF bTMR_PitchTilt_FaultB THEN
        rTMR_PitchTilt_Voted_mrad := 0.5 * (rTMR_PitchTilt_ChA_mrad + rTMR_PitchTilt_ChC_mrad);
    ELSE
        rTMR_PitchTilt_Voted_mrad := 0.5 * (rTMR_PitchTilt_ChA_mrad + rTMR_PitchTilt_ChB_mrad);
    END_IF;
ELSIF nTMR_PitchTilt_Healthy = 1 THEN
    nTMR_PitchTilt_Mode := 1; (* 1oo1 Simplex Channel with Bumpless Transition Clamp *)
    IF NOT bTMR_PitchTilt_FaultA THEN
        rTMR_PitchTilt_Voted_mrad := rTMR_PitchTilt_ChA_mrad;
    ELSIF NOT bTMR_PitchTilt_FaultB THEN
        rTMR_PitchTilt_Voted_mrad := rTMR_PitchTilt_ChB_mrad;
    ELSE
        rTMR_PitchTilt_Voted_mrad := rTMR_PitchTilt_ChC_mrad;
    END_IF;
ELSE
    nTMR_PitchTilt_Mode := 0; (* 0oo3 Complete Sensor Loss -> State-Space Observer Fallback *)
    rTMR_PitchTilt_Voted_mrad := x_hat_5;
END_IF;

(* Bumpless rate-of-change clamp on mode transitions *)
IF (rTMR_PitchTilt_Voted_mrad - rTMR_PitchTilt_Prev_mrad) > 0.15 THEN
    IF nTMR_PitchTilt_Mode < 3 THEN rTMR_PitchTilt_Voted_mrad := rTMR_PitchTilt_Prev_mrad + 0.15; END_IF;
ELSIF (rTMR_PitchTilt_Voted_mrad - rTMR_PitchTilt_Prev_mrad) < -0.15 THEN
    IF nTMR_PitchTilt_Mode < 3 THEN rTMR_PitchTilt_Voted_mrad := rTMR_PitchTilt_Prev_mrad - 0.15; END_IF;
END_IF;

(* --- 1.6 TMR Triad 6: BilletPyro [degC] --- *)
rTMR_BilletPyro_Prev_degC := rTMR_BilletPyro_Voted_degC;
(* Out-of-range hardware wire-break / short-circuit checks *)
IF (rTMR_BilletPyro_ChA_degC < 200.00) OR (rTMR_BilletPyro_ChA_degC > 1450.00) THEN bTMR_BilletPyro_FaultA := TRUE; END_IF;
IF (rTMR_BilletPyro_ChB_degC < 200.00) OR (rTMR_BilletPyro_ChB_degC > 1450.00) THEN bTMR_BilletPyro_FaultB := TRUE; END_IF;
IF (rTMR_BilletPyro_ChC_degC < 200.00) OR (rTMR_BilletPyro_ChC_degC > 1450.00) THEN bTMR_BilletPyro_FaultC := TRUE; END_IF;

(* Pairwise discrepancy calculations & 50 ms persistence timers *)
IF ABS(rTMR_BilletPyro_ChA_degC - rTMR_BilletPyro_ChB_degC) > rTMR_BilletPyro_DiscLim THEN
    rTMR_BilletPyro_TmrAB_s := rTMR_BilletPyro_TmrAB_s + rTs_s;
ELSE
    rTMR_BilletPyro_TmrAB_s := MAX(0.0, rTMR_BilletPyro_TmrAB_s - rTs_s * 0.5);
END_IF;
IF ABS(rTMR_BilletPyro_ChB_degC - rTMR_BilletPyro_ChC_degC) > rTMR_BilletPyro_DiscLim THEN
    rTMR_BilletPyro_TmrBC_s := rTMR_BilletPyro_TmrBC_s + rTs_s;
ELSE
    rTMR_BilletPyro_TmrBC_s := MAX(0.0, rTMR_BilletPyro_TmrBC_s - rTs_s * 0.5);
END_IF;
IF ABS(rTMR_BilletPyro_ChC_degC - rTMR_BilletPyro_ChA_degC) > rTMR_BilletPyro_DiscLim THEN
    rTMR_BilletPyro_TmrCA_s := rTMR_BilletPyro_TmrCA_s + rTs_s;
ELSE
    rTMR_BilletPyro_TmrCA_s := MAX(0.0, rTMR_BilletPyro_TmrCA_s - rTs_s * 0.5);
END_IF;

(* Isolate single divergent channel after 50 ms discrepancy persistence *)
IF (rTMR_BilletPyro_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_BilletPyro_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_BilletPyro_TmrBC_s < rTMR_Debounce_s) THEN
    bTMR_BilletPyro_FaultA := TRUE;
END_IF;
IF (rTMR_BilletPyro_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_BilletPyro_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_BilletPyro_TmrCA_s < rTMR_Debounce_s) THEN
    bTMR_BilletPyro_FaultB := TRUE;
END_IF;
IF (rTMR_BilletPyro_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_BilletPyro_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_BilletPyro_TmrAB_s < rTMR_Debounce_s) THEN
    bTMR_BilletPyro_FaultC := TRUE;
END_IF;

(* Reset healthy TMR flags on explicit operator acknowledgment if sensors within tolerance *)
IF bCmd_AlarmAckAll THEN
    IF (rTMR_BilletPyro_ChA_degC >= 200.00) AND (rTMR_BilletPyro_ChA_degC <= 1450.00) AND (ABS(rTMR_BilletPyro_ChA_degC - rTMR_BilletPyro_ChB_degC) <= rTMR_BilletPyro_DiscLim) THEN bTMR_BilletPyro_FaultA := FALSE; END_IF;
    IF (rTMR_BilletPyro_ChB_degC >= 200.00) AND (rTMR_BilletPyro_ChB_degC <= 1450.00) AND (ABS(rTMR_BilletPyro_ChB_degC - rTMR_BilletPyro_ChC_degC) <= rTMR_BilletPyro_DiscLim) THEN bTMR_BilletPyro_FaultB := FALSE; END_IF;
    IF (rTMR_BilletPyro_ChC_degC >= 200.00) AND (rTMR_BilletPyro_ChC_degC <= 1450.00) AND (ABS(rTMR_BilletPyro_ChC_degC - rTMR_BilletPyro_ChA_degC) <= rTMR_BilletPyro_DiscLim) THEN bTMR_BilletPyro_FaultC := FALSE; END_IF;
END_IF;

(* Count healthy channels and execute bumpless voting degradation: 2oo3 -> 1oo2 -> 1oo1 -> Observer *)
nTMR_BilletPyro_Healthy := 0;
IF NOT bTMR_BilletPyro_FaultA THEN nTMR_BilletPyro_Healthy := nTMR_BilletPyro_Healthy + 1; END_IF;
IF NOT bTMR_BilletPyro_FaultB THEN nTMR_BilletPyro_Healthy := nTMR_BilletPyro_Healthy + 1; END_IF;
IF NOT bTMR_BilletPyro_FaultC THEN nTMR_BilletPyro_Healthy := nTMR_BilletPyro_Healthy + 1; END_IF;

IF nTMR_BilletPyro_Healthy = 3 THEN
    nTMR_BilletPyro_Mode := 3; (* 2oo3 Median Selector *)
    IF ((rTMR_BilletPyro_ChA_degC >= rTMR_BilletPyro_ChB_degC) AND (rTMR_BilletPyro_ChA_degC <= rTMR_BilletPyro_ChC_degC)) OR ((rTMR_BilletPyro_ChA_degC <= rTMR_BilletPyro_ChB_degC) AND (rTMR_BilletPyro_ChA_degC >= rTMR_BilletPyro_ChC_degC)) THEN
        rTMR_BilletPyro_Voted_degC := rTMR_BilletPyro_ChA_degC;
    ELSIF ((rTMR_BilletPyro_ChB_degC >= rTMR_BilletPyro_ChA_degC) AND (rTMR_BilletPyro_ChB_degC <= rTMR_BilletPyro_ChC_degC)) OR ((rTMR_BilletPyro_ChB_degC <= rTMR_BilletPyro_ChA_degC) AND (rTMR_BilletPyro_ChB_degC >= rTMR_BilletPyro_ChC_degC)) THEN
        rTMR_BilletPyro_Voted_degC := rTMR_BilletPyro_ChB_degC;
    ELSE
        rTMR_BilletPyro_Voted_degC := rTMR_BilletPyro_ChC_degC;
    END_IF;
ELSIF nTMR_BilletPyro_Healthy = 2 THEN
    nTMR_BilletPyro_Mode := 2; (* 1oo2 Arithmetic Mean of Remaining Pair *)
    IF bTMR_BilletPyro_FaultA THEN
        rTMR_BilletPyro_Voted_degC := 0.5 * (rTMR_BilletPyro_ChB_degC + rTMR_BilletPyro_ChC_degC);
    ELSIF bTMR_BilletPyro_FaultB THEN
        rTMR_BilletPyro_Voted_degC := 0.5 * (rTMR_BilletPyro_ChA_degC + rTMR_BilletPyro_ChC_degC);
    ELSE
        rTMR_BilletPyro_Voted_degC := 0.5 * (rTMR_BilletPyro_ChA_degC + rTMR_BilletPyro_ChB_degC);
    END_IF;
ELSIF nTMR_BilletPyro_Healthy = 1 THEN
    nTMR_BilletPyro_Mode := 1; (* 1oo1 Simplex Channel with Bumpless Transition Clamp *)
    IF NOT bTMR_BilletPyro_FaultA THEN
        rTMR_BilletPyro_Voted_degC := rTMR_BilletPyro_ChA_degC;
    ELSIF NOT bTMR_BilletPyro_FaultB THEN
        rTMR_BilletPyro_Voted_degC := rTMR_BilletPyro_ChB_degC;
    ELSE
        rTMR_BilletPyro_Voted_degC := rTMR_BilletPyro_ChC_degC;
    END_IF;
ELSE
    nTMR_BilletPyro_Mode := 0; (* 0oo3 Complete Sensor Loss -> State-Space Observer Fallback *)
    rTMR_BilletPyro_Voted_degC := x_hat_8;
END_IF;

(* Bumpless rate-of-change clamp on mode transitions *)
IF (rTMR_BilletPyro_Voted_degC - rTMR_BilletPyro_Prev_degC) > 12.00 THEN
    IF nTMR_BilletPyro_Mode < 3 THEN rTMR_BilletPyro_Voted_degC := rTMR_BilletPyro_Prev_degC + 12.00; END_IF;
ELSIF (rTMR_BilletPyro_Voted_degC - rTMR_BilletPyro_Prev_degC) < -12.00 THEN
    IF nTMR_BilletPyro_Mode < 3 THEN rTMR_BilletPyro_Voted_degC := rTMR_BilletPyro_Prev_degC - 12.00; END_IF;
END_IF;

(* ================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL KINEMATICS, HYDRAULICS & 8x8 STATE-SPACE OBSERVER         *)
(* ================================================================================================== *)

(* --- 2.1 4-Corner Slide Geometry, Tilt Deviation & Eccentric Center-of-Pressure Moment Solver --- *)
rPos_MeanCorners_mm := 0.25 * (rPos_CornerFL_mm + rPos_CornerFR_mm + rPos_CornerRL_mm + rPos_CornerRR_mm);
rPos_CornerMin_mm := MIN(MIN(rPos_CornerFL_mm, rPos_CornerFR_mm), MIN(rPos_CornerRL_mm, rPos_CornerRR_mm));
rPos_CornerMax_mm := MAX(MAX(rPos_CornerFL_mm, rPos_CornerFR_mm), MAX(rPos_CornerRL_mm, rPos_CornerRR_mm));
rTilt_MaxCornerDelta_mm := rPos_CornerMax_mm - rPos_CornerMin_mm; (* Critical < 0.200 mm Under 50 MN *)
rTilt_ErrorX_mm := 0.5 * ((rPos_CornerFR_mm + rPos_CornerRR_mm) - (rPos_CornerFL_mm + rPos_CornerRL_mm));
rTilt_ErrorY_mm := 0.5 * ((rPos_CornerFL_mm + rPos_CornerFR_mm) - (rPos_CornerRL_mm + rPos_CornerRR_mm));

(* Compute Main Ram Gross Thrust, Return Drag & 4-Corner Leveling Cylinder Forces [kN] (1 bar = 100 kPa) *)
rForce_MainRam_kN := rTMR_MainPress_Voted_bar * 100.0 * rArea_MainRam_m2;
rForce_ReturnDrag_kN := rPress_ReturnCyl_bar * 100.0 * rArea_ReturnPair_m2;
rForce_CornerFL_kN := (rPress_LevelFL_Bore_bar * rArea_LevelBore_m2 - rPress_LevelFL_Rod_bar * rArea_LevelRod_m2) * 100.0;
rForce_CornerFR_kN := (rPress_LevelFR_Bore_bar * rArea_LevelBore_m2 - rPress_LevelFR_Rod_bar * rArea_LevelRod_m2) * 100.0;
rForce_CornerRL_kN := (rPress_LevelRL_Bore_bar * rArea_LevelBore_m2 - rPress_LevelRL_Rod_bar * rArea_LevelRod_m2) * 100.0;
rForce_CornerRR_kN := (rPress_LevelRR_Bore_bar * rArea_LevelBore_m2 - rPress_LevelRR_Rod_bar * rArea_LevelRod_m2) * 100.0;

rForce_TotalPress_kN := rForce_MainRam_kN - rForce_ReturnDrag_kN + rForce_CornerFL_kN + rForce_CornerFR_kN + rForce_CornerRL_kN + rForce_CornerRR_kN;
rForce_TotalPress_MN := rForce_TotalPress_kN * 0.001;
IF rForce_TotalPress_kN > rPeakForce_ThisCycle_kN THEN rPeakForce_ThisCycle_kN := rForce_TotalPress_kN; END_IF;
IF rTilt_MaxCornerDelta_mm > rMaxTilt_ThisCycle_mm THEN rMaxTilt_ThisCycle_mm := rTilt_MaxCornerDelta_mm; END_IF;

(* Eccentric Restoring Moments [kN*m] from 4-Corner Differential Forces + Frame Elastic Skew *)
rMoment_EccentricX_kNm := ((rForce_CornerFR_kN + rForce_CornerRR_kN) - (rForce_CornerFL_kN + rForce_CornerRL_kN)) * (rSpan_CornerX_mm * 0.001)
                          + (rTMR_RollTilt_Voted_mrad * 14500.0);
rMoment_EccentricY_kNm := ((rForce_CornerFL_kN + rForce_CornerFR_kN) - (rForce_CornerRL_kN + rForce_CornerRR_kN)) * (rSpan_CornerY_mm * 0.001)
                          + (rTMR_PitchTilt_Voted_mrad * 11800.0);
IF rForce_TotalPress_kN > 500.0 THEN
    rEccentricOffsetX_mm := (rMoment_EccentricX_kNm / rForce_TotalPress_kN) * 1000.0;
    rEccentricOffsetY_mm := (rMoment_EccentricY_kNm / rForce_TotalPress_kN) * 1000.0;
ELSE
    rEccentricOffsetX_mm := 0.0;
    rEccentricOffsetY_mm := 0.0;
END_IF;

(* --- 2.2 400-Bar Accumulator Polytropic Energy & Oil Bulk Modulus / Viscosity Compensation --- *)
(* Adiabatic Nitrogen Gas Expansion Energy E [kJ] between current pressure P_acc and P_precharge *)
IF (rTMR_AccumPress_Voted_bar > rPress_AccumN2_Precharge_bar) AND (rPress_AccumN2_Precharge_bar > 50.0) THEN
    rAccum_StoredEnergy_kJ := (rPress_AccumN2_Precharge_bar * 100.0 * (rAccum_TotalVol_L * 0.001) / (rPolytropic_Gamma - 1.0))
                              * (EXPT(rTMR_AccumPress_Voted_bar / rPress_AccumN2_Precharge_bar, (rPolytropic_Gamma - 1.0) / rPolytropic_Gamma) - 1.0);
ELSE
    rAccum_StoredEnergy_kJ := 0.0;
END_IF;
(* Temperature-corrected ISO VG 46 oil viscosity [cSt] and effective bulk modulus [MPa] *)
rOilViscosity_Eff_cSt := MAX(10.0, 46.0 * EXP(-0.0315 * (rTemp_HydOilTank_degC - 40.0)));
rBulkModulus_Eff_MPa := MAX(850.0, rBulkModulus_Nominal_MPa - 4.8 * (rTemp_HydOilTank_degC - 40.0) + 1.85 * rTMR_MainPress_Voted_bar);

(* --- 2.3 Billet Contact Dwell Pyrometer Thermal Observer & Die Expansion Compensation --- *)
rTemp_UpperDieMean_degC := 0.25 * (rTemp_UpperDie_Zone1_degC + rTemp_UpperDie_Zone2_degC + rTemp_UpperDie_Zone3_degC + rTemp_UpperDie_Zone4_degC);
rTemp_LowerDieMean_degC := 0.25 * (rTemp_LowerDie_Zone1_degC + rTemp_LowerDie_Zone2_degC + rTemp_LowerDie_Zone3_degC + rTemp_LowerDie_Zone4_degC);
rDie_ThermalExpComp_mm := rDie_StackHeight_mm * rDie_AlphaH13_1_degC * (0.5 * (rTemp_UpperDieMean_degC + rTemp_LowerDieMean_degC) - 20.0);

(* Compute billet-die conductive heat transfer during active forging & dwell contact *)
IF (nForgingSubPhase = 40) OR (nForgingSubPhase = 50) THEN
    rContactDwell_Time_s := rContactDwell_Time_s + rTs_s;
    (* High-pressure contact conductance h_c ~ 4.2 kW/(m2*K) chills billet surface vs adiabatic plastic heating *)
    rStrainRate_1_s := ABS(x_hat_2) / MAX(15.0, x_hat_1);
    d_therm_dist_8 := -0.042 * (x_hat_8 - 0.5 * (rTemp_UpperDieMean_degC + rTemp_LowerDieMean_degC)) * rTs_s
                      + 0.018 * rForce_TotalPress_MN * rStrainRate_1_s * rTs_s;
ELSE
    rContactDwell_Time_s := 0.0;
    d_therm_dist_8 := -0.008 * (x_hat_8 - 25.0) * rTs_s;
END_IF;
rBillet_CoreTempEst_degC := x_hat_8;
IF rTMR_BilletPyro_Voted_degC < rMinBilletTemp_ThisCycle_degC THEN rMinBilletTemp_ThisCycle_degC := rTMR_BilletPyro_Voted_degC; END_IF;
(* Arrhenius / Zener-Hollomon Flow Stress Approximation for Carbon/Alloy Forging Steel [MPa] *)
rBillet_FlowStress_MPa := 32.0 * EXP(4250.0 / MAX(600.0, rBillet_CoreTempEst_degC + 273.15)) * EXPT(MAX(0.05, rStrainRate_1_s), 0.145);

(* Eccentric Shock Disturbance Projections into State-Space Observer *)
d_ecc_dist_1 := -0.00045 * MAX(0.0, rForce_TotalPress_kN - 2500.0) * rTs_s;
d_ecc_dist_3 := (rMoment_EccentricX_kNm / rInertia_RollX_kgm2) * 1000.0 * rTs_s;
d_ecc_dist_5 := (rMoment_EccentricY_kNm / rInertia_PitchY_kgm2) * 1000.0 * rTs_s;

(* --- 2.4 Assemble Measurement Vector y_meas[1..8] & Active Actuator Vector u_act[1..8] --- *)
y_meas_1 := 0.5 * (rTMR_MainPos_Voted_mm + rPos_MeanCorners_mm);
y_meas_2 := (y_meas_1 - rPrevSlidePos_mm) / MAX(0.0005, rTs_s);
y_meas_3 := rTMR_RollTilt_Voted_mrad + (rTilt_ErrorX_mm / (2.0 * rSpan_CornerX_mm)) * 1000.0;
y_meas_4 := (y_meas_3 - x_hat_3) / MAX(0.0005, rTs_s);
y_meas_5 := rTMR_PitchTilt_Voted_mrad + (rTilt_ErrorY_mm / (2.0 * rSpan_CornerY_mm)) * 1000.0;
y_meas_6 := (y_meas_5 - x_hat_5) / MAX(0.0005, rTs_s);
y_meas_7 := rTMR_MainPress_Voted_bar;
y_meas_8 := rTMR_BilletPyro_Voted_degC;

(* Integrate Forging Plastic Deformation Work [kJ] *)
IF (nForgingSubPhase = 40) AND ((rPrevSlidePos_mm - y_meas_1) > 0.0) THEN
    rEnergy_CycleWork_kJ := rEnergy_CycleWork_kJ + (rForce_TotalPress_kN * (rPrevSlidePos_mm - y_meas_1) * 0.001);
END_IF;
rPrevSlidePos_mm := y_meas_1;

u_act_1 := rCmd_MainFlow_pct;
u_act_2 := rSpoolFB_ServoFL_pct;
u_act_3 := rSpoolFB_ServoFR_pct;
u_act_4 := rSpoolFB_ServoRL_pct;
u_act_5 := rSpoolFB_ServoRR_pct;
u_act_6 := rCmd_AccumDischarge_pct;
u_act_7 := rSpoolFB_DecompValve_pct;
u_act_8 := rCmd_DieThermalTrim_pct;

(* --- 2.5 Unrolled 8x8 Output Observation Vector y_hat = C * x_hat + D * u_act --- *)
y_hat_1 := (C_1_1 * x_hat_1) + (C_1_2 * x_hat_2) + (C_1_3 * x_hat_3) + (C_1_4 * x_hat_4) + (C_1_5 * x_hat_5) + (C_1_6 * x_hat_6) + (C_1_7 * x_hat_7) + (C_1_8 * x_hat_8) + (D_1_1 * u_act_1) + (D_1_2 * u_act_2) + (D_1_3 * u_act_3) + (D_1_4 * u_act_4) + (D_1_5 * u_act_5) + (D_1_6 * u_act_6) + (D_1_7 * u_act_7) + (D_1_8 * u_act_8);
y_hat_2 := (C_2_1 * x_hat_1) + (C_2_2 * x_hat_2) + (C_2_3 * x_hat_3) + (C_2_4 * x_hat_4) + (C_2_5 * x_hat_5) + (C_2_6 * x_hat_6) + (C_2_7 * x_hat_7) + (C_2_8 * x_hat_8) + (D_2_1 * u_act_1) + (D_2_2 * u_act_2) + (D_2_3 * u_act_3) + (D_2_4 * u_act_4) + (D_2_5 * u_act_5) + (D_2_6 * u_act_6) + (D_2_7 * u_act_7) + (D_2_8 * u_act_8);
y_hat_3 := (C_3_1 * x_hat_1) + (C_3_2 * x_hat_2) + (C_3_3 * x_hat_3) + (C_3_4 * x_hat_4) + (C_3_5 * x_hat_5) + (C_3_6 * x_hat_6) + (C_3_7 * x_hat_7) + (C_3_8 * x_hat_8) + (D_3_1 * u_act_1) + (D_3_2 * u_act_2) + (D_3_3 * u_act_3) + (D_3_4 * u_act_4) + (D_3_5 * u_act_5) + (D_3_6 * u_act_6) + (D_3_7 * u_act_7) + (D_3_8 * u_act_8);
y_hat_4 := (C_4_1 * x_hat_1) + (C_4_2 * x_hat_2) + (C_4_3 * x_hat_3) + (C_4_4 * x_hat_4) + (C_4_5 * x_hat_5) + (C_4_6 * x_hat_6) + (C_4_7 * x_hat_7) + (C_4_8 * x_hat_8) + (D_4_1 * u_act_1) + (D_4_2 * u_act_2) + (D_4_3 * u_act_3) + (D_4_4 * u_act_4) + (D_4_5 * u_act_5) + (D_4_6 * u_act_6) + (D_4_7 * u_act_7) + (D_4_8 * u_act_8);
y_hat_5 := (C_5_1 * x_hat_1) + (C_5_2 * x_hat_2) + (C_5_3 * x_hat_3) + (C_5_4 * x_hat_4) + (C_5_5 * x_hat_5) + (C_5_6 * x_hat_6) + (C_5_7 * x_hat_7) + (C_5_8 * x_hat_8) + (D_5_1 * u_act_1) + (D_5_2 * u_act_2) + (D_5_3 * u_act_3) + (D_5_4 * u_act_4) + (D_5_5 * u_act_5) + (D_5_6 * u_act_6) + (D_5_7 * u_act_7) + (D_5_8 * u_act_8);
y_hat_6 := (C_6_1 * x_hat_1) + (C_6_2 * x_hat_2) + (C_6_3 * x_hat_3) + (C_6_4 * x_hat_4) + (C_6_5 * x_hat_5) + (C_6_6 * x_hat_6) + (C_6_7 * x_hat_7) + (C_6_8 * x_hat_8) + (D_6_1 * u_act_1) + (D_6_2 * u_act_2) + (D_6_3 * u_act_3) + (D_6_4 * u_act_4) + (D_6_5 * u_act_5) + (D_6_6 * u_act_6) + (D_6_7 * u_act_7) + (D_6_8 * u_act_8);
y_hat_7 := (C_7_1 * x_hat_1) + (C_7_2 * x_hat_2) + (C_7_3 * x_hat_3) + (C_7_4 * x_hat_4) + (C_7_5 * x_hat_5) + (C_7_6 * x_hat_6) + (C_7_7 * x_hat_7) + (C_7_8 * x_hat_8) + (D_7_1 * u_act_1) + (D_7_2 * u_act_2) + (D_7_3 * u_act_3) + (D_7_4 * u_act_4) + (D_7_5 * u_act_5) + (D_7_6 * u_act_6) + (D_7_7 * u_act_7) + (D_7_8 * u_act_8);
y_hat_8 := (C_8_1 * x_hat_1) + (C_8_2 * x_hat_2) + (C_8_3 * x_hat_3) + (C_8_4 * x_hat_4) + (C_8_5 * x_hat_5) + (C_8_6 * x_hat_6) + (C_8_7 * x_hat_7) + (C_8_8 * x_hat_8) + (D_8_1 * u_act_1) + (D_8_2 * u_act_2) + (D_8_3 * u_act_3) + (D_8_4 * u_act_4) + (D_8_5 * u_act_5) + (D_8_6 * u_act_6) + (D_8_7 * u_act_7) + (D_8_8 * u_act_8);

(* --- 2.6 Measurement Innovation Residual Vector e_innov = y_meas - y_hat --- *)
e_innov_1 := y_meas_1 - y_hat_1;
e_innov_2 := y_meas_2 - y_hat_2;
e_innov_3 := y_meas_3 - y_hat_3;
e_innov_4 := y_meas_4 - y_hat_4;
e_innov_5 := y_meas_5 - y_hat_5;
e_innov_6 := y_meas_6 - y_hat_6;
e_innov_7 := y_meas_7 - y_hat_7;
e_innov_8 := y_meas_8 - y_hat_8;

(* --- 2.7 Unrolled 8x8 Luenberger/Kalman State Propagation: x_next = A*x_hat + B*u_act + L*e_innov --- *)
x_next_1 := (A_1_1 * x_hat_1) + (A_1_2 * x_hat_2) + (A_1_3 * x_hat_3) + (A_1_4 * x_hat_4) + (A_1_5 * x_hat_5) + (A_1_6 * x_hat_6) + (A_1_7 * x_hat_7) + (A_1_8 * x_hat_8) + (B_1_1 * u_act_1) + (B_1_2 * u_act_2) + (B_1_3 * u_act_3) + (B_1_4 * u_act_4) + (B_1_5 * u_act_5) + (B_1_6 * u_act_6) + (B_1_7 * u_act_7) + (B_1_8 * u_act_8) + (L_1_1 * e_innov_1) + (L_1_2 * e_innov_2) + (L_1_3 * e_innov_3) + (L_1_4 * e_innov_4) + (L_1_5 * e_innov_5) + (L_1_6 * e_innov_6) + (L_1_7 * e_innov_7) + (L_1_8 * e_innov_8);
x_next_2 := (A_2_1 * x_hat_1) + (A_2_2 * x_hat_2) + (A_2_3 * x_hat_3) + (A_2_4 * x_hat_4) + (A_2_5 * x_hat_5) + (A_2_6 * x_hat_6) + (A_2_7 * x_hat_7) + (A_2_8 * x_hat_8) + (B_2_1 * u_act_1) + (B_2_2 * u_act_2) + (B_2_3 * u_act_3) + (B_2_4 * u_act_4) + (B_2_5 * u_act_5) + (B_2_6 * u_act_6) + (B_2_7 * u_act_7) + (B_2_8 * u_act_8) + (L_2_1 * e_innov_1) + (L_2_2 * e_innov_2) + (L_2_3 * e_innov_3) + (L_2_4 * e_innov_4) + (L_2_5 * e_innov_5) + (L_2_6 * e_innov_6) + (L_2_7 * e_innov_7) + (L_2_8 * e_innov_8) + d_ecc_dist_1;
x_next_3 := (A_3_1 * x_hat_1) + (A_3_2 * x_hat_2) + (A_3_3 * x_hat_3) + (A_3_4 * x_hat_4) + (A_3_5 * x_hat_5) + (A_3_6 * x_hat_6) + (A_3_7 * x_hat_7) + (A_3_8 * x_hat_8) + (B_3_1 * u_act_1) + (B_3_2 * u_act_2) + (B_3_3 * u_act_3) + (B_3_4 * u_act_4) + (B_3_5 * u_act_5) + (B_3_6 * u_act_6) + (B_3_7 * u_act_7) + (B_3_8 * u_act_8) + (L_3_1 * e_innov_1) + (L_3_2 * e_innov_2) + (L_3_3 * e_innov_3) + (L_3_4 * e_innov_4) + (L_3_5 * e_innov_5) + (L_3_6 * e_innov_6) + (L_3_7 * e_innov_7) + (L_3_8 * e_innov_8);
x_next_4 := (A_4_1 * x_hat_1) + (A_4_2 * x_hat_2) + (A_4_3 * x_hat_3) + (A_4_4 * x_hat_4) + (A_4_5 * x_hat_5) + (A_4_6 * x_hat_6) + (A_4_7 * x_hat_7) + (A_4_8 * x_hat_8) + (B_4_1 * u_act_1) + (B_4_2 * u_act_2) + (B_4_3 * u_act_3) + (B_4_4 * u_act_4) + (B_4_5 * u_act_5) + (B_4_6 * u_act_6) + (B_4_7 * u_act_7) + (B_4_8 * u_act_8) + (L_4_1 * e_innov_1) + (L_4_2 * e_innov_2) + (L_4_3 * e_innov_3) + (L_4_4 * e_innov_4) + (L_4_5 * e_innov_5) + (L_4_6 * e_innov_6) + (L_4_7 * e_innov_7) + (L_4_8 * e_innov_8) + d_ecc_dist_3;
x_next_5 := (A_5_1 * x_hat_1) + (A_5_2 * x_hat_2) + (A_5_3 * x_hat_3) + (A_5_4 * x_hat_4) + (A_5_5 * x_hat_5) + (A_5_6 * x_hat_6) + (A_5_7 * x_hat_7) + (A_5_8 * x_hat_8) + (B_5_1 * u_act_1) + (B_5_2 * u_act_2) + (B_5_3 * u_act_3) + (B_5_4 * u_act_4) + (B_5_5 * u_act_5) + (B_5_6 * u_act_6) + (B_5_7 * u_act_7) + (B_5_8 * u_act_8) + (L_5_1 * e_innov_1) + (L_5_2 * e_innov_2) + (L_5_3 * e_innov_3) + (L_5_4 * e_innov_4) + (L_5_5 * e_innov_5) + (L_5_6 * e_innov_6) + (L_5_7 * e_innov_7) + (L_5_8 * e_innov_8);
x_next_6 := (A_6_1 * x_hat_1) + (A_6_2 * x_hat_2) + (A_6_3 * x_hat_3) + (A_6_4 * x_hat_4) + (A_6_5 * x_hat_5) + (A_6_6 * x_hat_6) + (A_6_7 * x_hat_7) + (A_6_8 * x_hat_8) + (B_6_1 * u_act_1) + (B_6_2 * u_act_2) + (B_6_3 * u_act_3) + (B_6_4 * u_act_4) + (B_6_5 * u_act_5) + (B_6_6 * u_act_6) + (B_6_7 * u_act_7) + (B_6_8 * u_act_8) + (L_6_1 * e_innov_1) + (L_6_2 * e_innov_2) + (L_6_3 * e_innov_3) + (L_6_4 * e_innov_4) + (L_6_5 * e_innov_5) + (L_6_6 * e_innov_6) + (L_6_7 * e_innov_7) + (L_6_8 * e_innov_8) + d_ecc_dist_5;
x_next_7 := (A_7_1 * x_hat_1) + (A_7_2 * x_hat_2) + (A_7_3 * x_hat_3) + (A_7_4 * x_hat_4) + (A_7_5 * x_hat_5) + (A_7_6 * x_hat_6) + (A_7_7 * x_hat_7) + (A_7_8 * x_hat_8) + (B_7_1 * u_act_1) + (B_7_2 * u_act_2) + (B_7_3 * u_act_3) + (B_7_4 * u_act_4) + (B_7_5 * u_act_5) + (B_7_6 * u_act_6) + (B_7_7 * u_act_7) + (B_7_8 * u_act_8) + (L_7_1 * e_innov_1) + (L_7_2 * e_innov_2) + (L_7_3 * e_innov_3) + (L_7_4 * e_innov_4) + (L_7_5 * e_innov_5) + (L_7_6 * e_innov_6) + (L_7_7 * e_innov_7) + (L_7_8 * e_innov_8);
x_next_8 := (A_8_1 * x_hat_1) + (A_8_2 * x_hat_2) + (A_8_3 * x_hat_3) + (A_8_4 * x_hat_4) + (A_8_5 * x_hat_5) + (A_8_6 * x_hat_6) + (A_8_7 * x_hat_7) + (A_8_8 * x_hat_8) + (B_8_1 * u_act_1) + (B_8_2 * u_act_2) + (B_8_3 * u_act_3) + (B_8_4 * u_act_4) + (B_8_5 * u_act_5) + (B_8_6 * u_act_6) + (B_8_7 * u_act_7) + (B_8_8 * u_act_8) + (L_8_1 * e_innov_1) + (L_8_2 * e_innov_2) + (L_8_3 * e_innov_3) + (L_8_4 * e_innov_4) + (L_8_5 * e_innov_5) + (L_8_6 * e_innov_6) + (L_8_7 * e_innov_7) + (L_8_8 * e_innov_8) + d_therm_dist_8;

(* Commit One-Step State Prediction *)
x_hat_1 := x_next_1;
x_hat_2 := x_next_2;
x_hat_3 := x_next_3;
x_hat_4 := x_next_4;
x_hat_5 := x_next_5;
x_hat_6 := x_next_6;
x_hat_7 := x_next_7;
x_hat_8 := x_next_8;
(* Physical state sanity clamping against numerical windup *)
x_hat_1 := LIMIT(-20.0, x_hat_1, 2500.0);
x_hat_2 := LIMIT(-600.0, x_hat_2, 600.0);
x_hat_3 := LIMIT(-30.0, x_hat_3, 30.0);
x_hat_5 := LIMIT(-30.0, x_hat_5, 30.0);
x_hat_7 := LIMIT(0.0, x_hat_7, 450.0);
x_hat_8 := LIMIT(20.0, x_hat_8, 1450.0);

(* ================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (N=8) WITH UNROLLED PGD & ECCENTRIC LEVELING   *)
(* ================================================================================================== *)

(* --- 3.1 Generate N=8 Step Reference Trajectory Horizon x_ref[0..8] & u_ref[0..7] --- *)
(* Active reference targets depend on PackML Execute Sub-Phase (10..90) + Die Thermal Expansion Comp *)
IF nPackML_State = 6 THEN
    IF nForgingSubPhase = 20 THEN
        (* Fast Pre-Fill Approach toward Slowdown Height *)
        x_ref_k0_1 := MAX(rRecipe_SlowdownHeight_mm, x_hat_1 + rRecipe_FastApproachVel_mms * rTs_s);
        x_ref_k0_2 := rRecipe_FastApproachVel_mms; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;
        x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0; x_ref_k0_7 := 12.0; x_ref_k0_8 := rTMR_BilletPyro_Voted_degC;
    ELSIF nForgingSubPhase = 40 THEN
        (* Active 50 MN Closed-Die Forging Stroke with Thermal Expansion Compensated BDC *)
        x_ref_k0_1 := MAX(rRecipe_BDC_Height_mm - rDie_ThermalExpComp_mm, x_hat_1 + rRecipe_ForgingVel_mms * rTs_s);
        x_ref_k0_2 := rRecipe_ForgingVel_mms; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;
        x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0;
        x_ref_k0_7 := MIN(400.0, (rRecipe_TargetForce_kN / (100.0 * rArea_MainRam_m2)));
        x_ref_k0_8 := rTMR_BilletPyro_Voted_degC;
    ELSIF nForgingSubPhase = 50 THEN
        (* Isothermal BDC Dwell Hold *)
        x_ref_k0_1 := rRecipe_BDC_Height_mm - rDie_ThermalExpComp_mm;
        x_ref_k0_2 := 0.0; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;
        x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0;
        x_ref_k0_7 := MIN(400.0, (rRecipe_TargetForce_kN / (100.0 * rArea_MainRam_m2)));
        x_ref_k0_8 := rTMR_BilletPyro_Voted_degC;
    ELSIF nForgingSubPhase = 60 THEN
        (* Controlled Decompression Ramp <= 1100 bar/s *)
        x_ref_k0_1 := x_hat_1; x_ref_k0_2 := 0.0; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;
        x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0;
        x_ref_k0_7 := MAX(5.0, x_hat_7 - rRecipe_DecompRate_bars * rTs_s);
        x_ref_k0_8 := rTMR_BilletPyro_Voted_degC;
    ELSIF nForgingSubPhase = 70 THEN
        (* Rapid Return to Top Dead Center (TDC) *)
        x_ref_k0_1 := MIN(rRecipe_TDC_Height_mm, x_hat_1 + rRecipe_ReturnVel_mms * rTs_s);
        x_ref_k0_2 := rRecipe_ReturnVel_mms; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;
        x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0; x_ref_k0_7 := 6.0; x_ref_k0_8 := rRecipe_DieTempTarget_degC;
    ELSE
        x_ref_k0_1 := rRecipe_TDC_Height_mm; x_ref_k0_2 := 0.0; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;
        x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0; x_ref_k0_7 := 4.0; x_ref_k0_8 := rRecipe_DieTempTarget_degC;
    END_IF;
ELSE
    x_ref_k0_1 := x_hat_1; x_ref_k0_2 := 0.0; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;
    x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0; x_ref_k0_7 := 2.0; x_ref_k0_8 := rRecipe_DieTempTarget_degC;
END_IF;

(* Unroll Reference Horizon Steps k=1..8 *)
x_ref_k1_1 := LIMIT(rRecipe_BDC_Height_mm - 5.0, x_ref_k0_1 + x_ref_k0_2 * rTs_s, rRecipe_TDC_Height_mm);
x_ref_k1_2 := x_ref_k0_2; x_ref_k1_3 := 0.0; x_ref_k1_4 := 0.0;
x_ref_k1_5 := 0.0; x_ref_k1_6 := 0.0; x_ref_k1_7 := x_ref_k0_7; x_ref_k1_8 := x_ref_k0_8;
x_ref_k2_1 := LIMIT(rRecipe_BDC_Height_mm - 5.0, x_ref_k1_1 + x_ref_k0_2 * rTs_s, rRecipe_TDC_Height_mm);
x_ref_k2_2 := x_ref_k0_2; x_ref_k2_3 := 0.0; x_ref_k2_4 := 0.0;
x_ref_k2_5 := 0.0; x_ref_k2_6 := 0.0; x_ref_k2_7 := x_ref_k0_7; x_ref_k2_8 := x_ref_k0_8;
x_ref_k3_1 := LIMIT(rRecipe_BDC_Height_mm - 5.0, x_ref_k2_1 + x_ref_k0_2 * rTs_s, rRecipe_TDC_Height_mm);
x_ref_k3_2 := x_ref_k0_2; x_ref_k3_3 := 0.0; x_ref_k3_4 := 0.0;
x_ref_k3_5 := 0.0; x_ref_k3_6 := 0.0; x_ref_k3_7 := x_ref_k0_7; x_ref_k3_8 := x_ref_k0_8;
x_ref_k4_1 := LIMIT(rRecipe_BDC_Height_mm - 5.0, x_ref_k3_1 + x_ref_k0_2 * rTs_s, rRecipe_TDC_Height_mm);
x_ref_k4_2 := x_ref_k0_2; x_ref_k4_3 := 0.0; x_ref_k4_4 := 0.0;
x_ref_k4_5 := 0.0; x_ref_k4_6 := 0.0; x_ref_k4_7 := x_ref_k0_7; x_ref_k4_8 := x_ref_k0_8;
x_ref_k5_1 := LIMIT(rRecipe_BDC_Height_mm - 5.0, x_ref_k4_1 + x_ref_k0_2 * rTs_s, rRecipe_TDC_Height_mm);
x_ref_k5_2 := x_ref_k0_2; x_ref_k5_3 := 0.0; x_ref_k5_4 := 0.0;
x_ref_k5_5 := 0.0; x_ref_k5_6 := 0.0; x_ref_k5_7 := x_ref_k0_7; x_ref_k5_8 := x_ref_k0_8;
x_ref_k6_1 := LIMIT(rRecipe_BDC_Height_mm - 5.0, x_ref_k5_1 + x_ref_k0_2 * rTs_s, rRecipe_TDC_Height_mm);
x_ref_k6_2 := x_ref_k0_2; x_ref_k6_3 := 0.0; x_ref_k6_4 := 0.0;
x_ref_k6_5 := 0.0; x_ref_k6_6 := 0.0; x_ref_k6_7 := x_ref_k0_7; x_ref_k6_8 := x_ref_k0_8;
x_ref_k7_1 := LIMIT(rRecipe_BDC_Height_mm - 5.0, x_ref_k6_1 + x_ref_k0_2 * rTs_s, rRecipe_TDC_Height_mm);
x_ref_k7_2 := x_ref_k0_2; x_ref_k7_3 := 0.0; x_ref_k7_4 := 0.0;
x_ref_k7_5 := 0.0; x_ref_k7_6 := 0.0; x_ref_k7_7 := x_ref_k0_7; x_ref_k7_8 := x_ref_k0_8;
x_ref_k8_1 := LIMIT(rRecipe_BDC_Height_mm - 5.0, x_ref_k7_1 + x_ref_k0_2 * rTs_s, rRecipe_TDC_Height_mm);
x_ref_k8_2 := x_ref_k0_2; x_ref_k8_3 := 0.0; x_ref_k8_4 := 0.0;
x_ref_k8_5 := 0.0; x_ref_k8_6 := 0.0; x_ref_k8_7 := x_ref_k0_7; x_ref_k8_8 := x_ref_k0_8;

(* Warm-Start Initial State x_k0 from Observer x_hat & Shift Horizon Controls *)
x_k0_1 := x_hat_1;
x_k0_2 := x_hat_2;
x_k0_3 := x_hat_3;
x_k0_4 := x_hat_4;
x_k0_5 := x_hat_5;
x_k0_6 := x_hat_6;
x_k0_7 := x_hat_7;
x_k0_8 := x_hat_8;
u_k0_1 := u_k1_1; u_k0_2 := u_k1_2; u_k0_3 := u_k1_3; u_k0_4 := u_k1_4; u_k0_5 := u_k1_5; u_k0_6 := u_k1_6; u_k0_7 := u_k1_7; u_k0_8 := u_k1_8;
u_k1_1 := u_k2_1; u_k1_2 := u_k2_2; u_k1_3 := u_k2_3; u_k1_4 := u_k2_4; u_k1_5 := u_k2_5; u_k1_6 := u_k2_6; u_k1_7 := u_k2_7; u_k1_8 := u_k2_8;
u_k2_1 := u_k3_1; u_k2_2 := u_k3_2; u_k2_3 := u_k3_3; u_k2_4 := u_k3_4; u_k2_5 := u_k3_5; u_k2_6 := u_k3_6; u_k2_7 := u_k3_7; u_k2_8 := u_k3_8;
u_k3_1 := u_k4_1; u_k3_2 := u_k4_2; u_k3_3 := u_k4_3; u_k3_4 := u_k4_4; u_k3_5 := u_k4_5; u_k3_6 := u_k4_6; u_k3_7 := u_k4_7; u_k3_8 := u_k4_8;
u_k4_1 := u_k5_1; u_k4_2 := u_k5_2; u_k4_3 := u_k5_3; u_k4_4 := u_k5_4; u_k4_5 := u_k5_5; u_k4_6 := u_k5_6; u_k4_7 := u_k5_7; u_k4_8 := u_k5_8;
u_k5_1 := u_k6_1; u_k5_2 := u_k6_2; u_k5_3 := u_k6_3; u_k5_4 := u_k6_4; u_k5_5 := u_k6_5; u_k5_6 := u_k6_6; u_k5_7 := u_k6_7; u_k5_8 := u_k6_8;
u_k6_1 := u_k7_1; u_k6_2 := u_k7_2; u_k6_3 := u_k7_3; u_k6_4 := u_k7_4; u_k6_5 := u_k7_5; u_k6_6 := u_k7_6; u_k6_7 := u_k7_7; u_k6_8 := u_k7_8;
u_k7_1 := u_k6_1; u_k7_2 := u_k6_2; u_k7_3 := u_k6_3; u_k7_4 := u_k6_4; u_k7_5 := u_k6_5; u_k7_6 := u_k6_6; u_k7_7 := u_k6_7; u_k7_8 := u_k6_8;

(* Set Feedforward Reference Controls u_ref for Die Thermal Trim & Eccentric Moment Rejection *)
u_ref_k0_1 := 0.0; u_ref_k0_2 := 0.0; u_ref_k0_3 := 0.0; u_ref_k0_4 := 0.0; u_ref_k0_5 := 0.0;
u_ref_k0_6 := 0.0; u_ref_k0_7 := 0.0;
u_ref_k0_8 := LIMIT(-100.0, 2.5 * (rRecipe_DieTempTarget_degC - 0.5 * (rTemp_UpperDieMean_degC + rTemp_LowerDieMean_degC)), 100.0);
u_ref_k1_1 := 0.0; u_ref_k1_2 := 0.0; u_ref_k1_3 := 0.0; u_ref_k1_4 := 0.0; u_ref_k1_5 := 0.0;
u_ref_k1_6 := 0.0; u_ref_k1_7 := 0.0;
u_ref_k1_8 := LIMIT(-100.0, 2.5 * (rRecipe_DieTempTarget_degC - 0.5 * (rTemp_UpperDieMean_degC + rTemp_LowerDieMean_degC)), 100.0);
u_ref_k2_1 := 0.0; u_ref_k2_2 := 0.0; u_ref_k2_3 := 0.0; u_ref_k2_4 := 0.0; u_ref_k2_5 := 0.0;
u_ref_k2_6 := 0.0; u_ref_k2_7 := 0.0;
u_ref_k2_8 := LIMIT(-100.0, 2.5 * (rRecipe_DieTempTarget_degC - 0.5 * (rTemp_UpperDieMean_degC + rTemp_LowerDieMean_degC)), 100.0);
u_ref_k3_1 := 0.0; u_ref_k3_2 := 0.0; u_ref_k3_3 := 0.0; u_ref_k3_4 := 0.0; u_ref_k3_5 := 0.0;
u_ref_k3_6 := 0.0; u_ref_k3_7 := 0.0;
u_ref_k3_8 := LIMIT(-100.0, 2.5 * (rRecipe_DieTempTarget_degC - 0.5 * (rTemp_UpperDieMean_degC + rTemp_LowerDieMean_degC)), 100.0);
u_ref_k4_1 := 0.0; u_ref_k4_2 := 0.0; u_ref_k4_3 := 0.0; u_ref_k4_4 := 0.0; u_ref_k4_5 := 0.0;
u_ref_k4_6 := 0.0; u_ref_k4_7 := 0.0;
u_ref_k4_8 := LIMIT(-100.0, 2.5 * (rRecipe_DieTempTarget_degC - 0.5 * (rTemp_UpperDieMean_degC + rTemp_LowerDieMean_degC)), 100.0);
u_ref_k5_1 := 0.0; u_ref_k5_2 := 0.0; u_ref_k5_3 := 0.0; u_ref_k5_4 := 0.0; u_ref_k5_5 := 0.0;
u_ref_k5_6 := 0.0; u_ref_k5_7 := 0.0;
u_ref_k5_8 := LIMIT(-100.0, 2.5 * (rRecipe_DieTempTarget_degC - 0.5 * (rTemp_UpperDieMean_degC + rTemp_LowerDieMean_degC)), 100.0);
u_ref_k6_1 := 0.0; u_ref_k6_2 := 0.0; u_ref_k6_3 := 0.0; u_ref_k6_4 := 0.0; u_ref_k6_5 := 0.0;
u_ref_k6_6 := 0.0; u_ref_k6_7 := 0.0;
u_ref_k6_8 := LIMIT(-100.0, 2.5 * (rRecipe_DieTempTarget_degC - 0.5 * (rTemp_UpperDieMean_degC + rTemp_LowerDieMean_degC)), 100.0);
u_ref_k7_1 := 0.0; u_ref_k7_2 := 0.0; u_ref_k7_3 := 0.0; u_ref_k7_4 := 0.0; u_ref_k7_5 := 0.0;
u_ref_k7_6 := 0.0; u_ref_k7_7 := 0.0;
u_ref_k7_8 := LIMIT(-100.0, 2.5 * (rRecipe_DieTempTarget_degC - 0.5 * (rTemp_UpperDieMean_degC + rTemp_LowerDieMean_degC)), 100.0);

(* ============================================================================================== *)
(* 3.2.1 MPC PROJECTED GRADIENT DESCENT (PGD) ITERATION #1 OVER UNROLLED HORIZON N = 8        *)
(* ============================================================================================== *)
(* --- Forward State Prediction Rollout k = 0 .. 7 --- *)
(* Forward Prediction Step k=0 -> k=1 *)
x_k1_1 := (A_1_1 * x_k0_1) + (A_1_2 * x_k0_2) + (A_1_3 * x_k0_3) + (A_1_4 * x_k0_4) + (A_1_5 * x_k0_5) + (A_1_6 * x_k0_6) + (A_1_7 * x_k0_7) + (A_1_8 * x_k0_8) + (B_1_1 * u_k0_1) + (B_1_2 * u_k0_2) + (B_1_3 * u_k0_3) + (B_1_4 * u_k0_4) + (B_1_5 * u_k0_5) + (B_1_6 * u_k0_6) + (B_1_7 * u_k0_7) + (B_1_8 * u_k0_8);
x_k1_2 := (A_2_1 * x_k0_1) + (A_2_2 * x_k0_2) + (A_2_3 * x_k0_3) + (A_2_4 * x_k0_4) + (A_2_5 * x_k0_5) + (A_2_6 * x_k0_6) + (A_2_7 * x_k0_7) + (A_2_8 * x_k0_8) + (B_2_1 * u_k0_1) + (B_2_2 * u_k0_2) + (B_2_3 * u_k0_3) + (B_2_4 * u_k0_4) + (B_2_5 * u_k0_5) + (B_2_6 * u_k0_6) + (B_2_7 * u_k0_7) + (B_2_8 * u_k0_8) + d_ecc_dist_1;
x_k1_3 := (A_3_1 * x_k0_1) + (A_3_2 * x_k0_2) + (A_3_3 * x_k0_3) + (A_3_4 * x_k0_4) + (A_3_5 * x_k0_5) + (A_3_6 * x_k0_6) + (A_3_7 * x_k0_7) + (A_3_8 * x_k0_8) + (B_3_1 * u_k0_1) + (B_3_2 * u_k0_2) + (B_3_3 * u_k0_3) + (B_3_4 * u_k0_4) + (B_3_5 * u_k0_5) + (B_3_6 * u_k0_6) + (B_3_7 * u_k0_7) + (B_3_8 * u_k0_8);
x_k1_4 := (A_4_1 * x_k0_1) + (A_4_2 * x_k0_2) + (A_4_3 * x_k0_3) + (A_4_4 * x_k0_4) + (A_4_5 * x_k0_5) + (A_4_6 * x_k0_6) + (A_4_7 * x_k0_7) + (A_4_8 * x_k0_8) + (B_4_1 * u_k0_1) + (B_4_2 * u_k0_2) + (B_4_3 * u_k0_3) + (B_4_4 * u_k0_4) + (B_4_5 * u_k0_5) + (B_4_6 * u_k0_6) + (B_4_7 * u_k0_7) + (B_4_8 * u_k0_8) + d_ecc_dist_3;
x_k1_5 := (A_5_1 * x_k0_1) + (A_5_2 * x_k0_2) + (A_5_3 * x_k0_3) + (A_5_4 * x_k0_4) + (A_5_5 * x_k0_5) + (A_5_6 * x_k0_6) + (A_5_7 * x_k0_7) + (A_5_8 * x_k0_8) + (B_5_1 * u_k0_1) + (B_5_2 * u_k0_2) + (B_5_3 * u_k0_3) + (B_5_4 * u_k0_4) + (B_5_5 * u_k0_5) + (B_5_6 * u_k0_6) + (B_5_7 * u_k0_7) + (B_5_8 * u_k0_8);
x_k1_6 := (A_6_1 * x_k0_1) + (A_6_2 * x_k0_2) + (A_6_3 * x_k0_3) + (A_6_4 * x_k0_4) + (A_6_5 * x_k0_5) + (A_6_6 * x_k0_6) + (A_6_7 * x_k0_7) + (A_6_8 * x_k0_8) + (B_6_1 * u_k0_1) + (B_6_2 * u_k0_2) + (B_6_3 * u_k0_3) + (B_6_4 * u_k0_4) + (B_6_5 * u_k0_5) + (B_6_6 * u_k0_6) + (B_6_7 * u_k0_7) + (B_6_8 * u_k0_8) + d_ecc_dist_5;
x_k1_7 := (A_7_1 * x_k0_1) + (A_7_2 * x_k0_2) + (A_7_3 * x_k0_3) + (A_7_4 * x_k0_4) + (A_7_5 * x_k0_5) + (A_7_6 * x_k0_6) + (A_7_7 * x_k0_7) + (A_7_8 * x_k0_8) + (B_7_1 * u_k0_1) + (B_7_2 * u_k0_2) + (B_7_3 * u_k0_3) + (B_7_4 * u_k0_4) + (B_7_5 * u_k0_5) + (B_7_6 * u_k0_6) + (B_7_7 * u_k0_7) + (B_7_8 * u_k0_8);
x_k1_8 := (A_8_1 * x_k0_1) + (A_8_2 * x_k0_2) + (A_8_3 * x_k0_3) + (A_8_4 * x_k0_4) + (A_8_5 * x_k0_5) + (A_8_6 * x_k0_6) + (A_8_7 * x_k0_7) + (A_8_8 * x_k0_8) + (B_8_1 * u_k0_1) + (B_8_2 * u_k0_2) + (B_8_3 * u_k0_3) + (B_8_4 * u_k0_4) + (B_8_5 * u_k0_5) + (B_8_6 * u_k0_6) + (B_8_7 * u_k0_7) + (B_8_8 * u_k0_8) + d_therm_dist_8;
(* Forward Prediction Step k=1 -> k=2 *)
x_k2_1 := (A_1_1 * x_k1_1) + (A_1_2 * x_k1_2) + (A_1_3 * x_k1_3) + (A_1_4 * x_k1_4) + (A_1_5 * x_k1_5) + (A_1_6 * x_k1_6) + (A_1_7 * x_k1_7) + (A_1_8 * x_k1_8) + (B_1_1 * u_k1_1) + (B_1_2 * u_k1_2) + (B_1_3 * u_k1_3) + (B_1_4 * u_k1_4) + (B_1_5 * u_k1_5) + (B_1_6 * u_k1_6) + (B_1_7 * u_k1_7) + (B_1_8 * u_k1_8);
x_k2_2 := (A_2_1 * x_k1_1) + (A_2_2 * x_k1_2) + (A_2_3 * x_k1_3) + (A_2_4 * x_k1_4) + (A_2_5 * x_k1_5) + (A_2_6 * x_k1_6) + (A_2_7 * x_k1_7) + (A_2_8 * x_k1_8) + (B_2_1 * u_k1_1) + (B_2_2 * u_k1_2) + (B_2_3 * u_k1_3) + (B_2_4 * u_k1_4) + (B_2_5 * u_k1_5) + (B_2_6 * u_k1_6) + (B_2_7 * u_k1_7) + (B_2_8 * u_k1_8) + d_ecc_dist_1;
x_k2_3 := (A_3_1 * x_k1_1) + (A_3_2 * x_k1_2) + (A_3_3 * x_k1_3) + (A_3_4 * x_k1_4) + (A_3_5 * x_k1_5) + (A_3_6 * x_k1_6) + (A_3_7 * x_k1_7) + (A_3_8 * x_k1_8) + (B_3_1 * u_k1_1) + (B_3_2 * u_k1_2) + (B_3_3 * u_k1_3) + (B_3_4 * u_k1_4) + (B_3_5 * u_k1_5) + (B_3_6 * u_k1_6) + (B_3_7 * u_k1_7) + (B_3_8 * u_k1_8);
x_k2_4 := (A_4_1 * x_k1_1) + (A_4_2 * x_k1_2) + (A_4_3 * x_k1_3) + (A_4_4 * x_k1_4) + (A_4_5 * x_k1_5) + (A_4_6 * x_k1_6) + (A_4_7 * x_k1_7) + (A_4_8 * x_k1_8) + (B_4_1 * u_k1_1) + (B_4_2 * u_k1_2) + (B_4_3 * u_k1_3) + (B_4_4 * u_k1_4) + (B_4_5 * u_k1_5) + (B_4_6 * u_k1_6) + (B_4_7 * u_k1_7) + (B_4_8 * u_k1_8) + d_ecc_dist_3;
x_k2_5 := (A_5_1 * x_k1_1) + (A_5_2 * x_k1_2) + (A_5_3 * x_k1_3) + (A_5_4 * x_k1_4) + (A_5_5 * x_k1_5) + (A_5_6 * x_k1_6) + (A_5_7 * x_k1_7) + (A_5_8 * x_k1_8) + (B_5_1 * u_k1_1) + (B_5_2 * u_k1_2) + (B_5_3 * u_k1_3) + (B_5_4 * u_k1_4) + (B_5_5 * u_k1_5) + (B_5_6 * u_k1_6) + (B_5_7 * u_k1_7) + (B_5_8 * u_k1_8);
x_k2_6 := (A_6_1 * x_k1_1) + (A_6_2 * x_k1_2) + (A_6_3 * x_k1_3) + (A_6_4 * x_k1_4) + (A_6_5 * x_k1_5) + (A_6_6 * x_k1_6) + (A_6_7 * x_k1_7) + (A_6_8 * x_k1_8) + (B_6_1 * u_k1_1) + (B_6_2 * u_k1_2) + (B_6_3 * u_k1_3) + (B_6_4 * u_k1_4) + (B_6_5 * u_k1_5) + (B_6_6 * u_k1_6) + (B_6_7 * u_k1_7) + (B_6_8 * u_k1_8) + d_ecc_dist_5;
x_k2_7 := (A_7_1 * x_k1_1) + (A_7_2 * x_k1_2) + (A_7_3 * x_k1_3) + (A_7_4 * x_k1_4) + (A_7_5 * x_k1_5) + (A_7_6 * x_k1_6) + (A_7_7 * x_k1_7) + (A_7_8 * x_k1_8) + (B_7_1 * u_k1_1) + (B_7_2 * u_k1_2) + (B_7_3 * u_k1_3) + (B_7_4 * u_k1_4) + (B_7_5 * u_k1_5) + (B_7_6 * u_k1_6) + (B_7_7 * u_k1_7) + (B_7_8 * u_k1_8);
x_k2_8 := (A_8_1 * x_k1_1) + (A_8_2 * x_k1_2) + (A_8_3 * x_k1_3) + (A_8_4 * x_k1_4) + (A_8_5 * x_k1_5) + (A_8_6 * x_k1_6) + (A_8_7 * x_k1_7) + (A_8_8 * x_k1_8) + (B_8_1 * u_k1_1) + (B_8_2 * u_k1_2) + (B_8_3 * u_k1_3) + (B_8_4 * u_k1_4) + (B_8_5 * u_k1_5) + (B_8_6 * u_k1_6) + (B_8_7 * u_k1_7) + (B_8_8 * u_k1_8) + d_therm_dist_8;
(* Forward Prediction Step k=2 -> k=3 *)
x_k3_1 := (A_1_1 * x_k2_1) + (A_1_2 * x_k2_2) + (A_1_3 * x_k2_3) + (A_1_4 * x_k2_4) + (A_1_5 * x_k2_5) + (A_1_6 * x_k2_6) + (A_1_7 * x_k2_7) + (A_1_8 * x_k2_8) + (B_1_1 * u_k2_1) + (B_1_2 * u_k2_2) + (B_1_3 * u_k2_3) + (B_1_4 * u_k2_4) + (B_1_5 * u_k2_5) + (B_1_6 * u_k2_6) + (B_1_7 * u_k2_7) + (B_1_8 * u_k2_8);
x_k3_2 := (A_2_1 * x_k2_1) + (A_2_2 * x_k2_2) + (A_2_3 * x_k2_3) + (A_2_4 * x_k2_4) + (A_2_5 * x_k2_5) + (A_2_6 * x_k2_6) + (A_2_7 * x_k2_7) + (A_2_8 * x_k2_8) + (B_2_1 * u_k2_1) + (B_2_2 * u_k2_2) + (B_2_3 * u_k2_3) + (B_2_4 * u_k2_4) + (B_2_5 * u_k2_5) + (B_2_6 * u_k2_6) + (B_2_7 * u_k2_7) + (B_2_8 * u_k2_8) + d_ecc_dist_1;
x_k3_3 := (A_3_1 * x_k2_1) + (A_3_2 * x_k2_2) + (A_3_3 * x_k2_3) + (A_3_4 * x_k2_4) + (A_3_5 * x_k2_5) + (A_3_6 * x_k2_6) + (A_3_7 * x_k2_7) + (A_3_8 * x_k2_8) + (B_3_1 * u_k2_1) + (B_3_2 * u_k2_2) + (B_3_3 * u_k2_3) + (B_3_4 * u_k2_4) + (B_3_5 * u_k2_5) + (B_3_6 * u_k2_6) + (B_3_7 * u_k2_7) + (B_3_8 * u_k2_8);
x_k3_4 := (A_4_1 * x_k2_1) + (A_4_2 * x_k2_2) + (A_4_3 * x_k2_3) + (A_4_4 * x_k2_4) + (A_4_5 * x_k2_5) + (A_4_6 * x_k2_6) + (A_4_7 * x_k2_7) + (A_4_8 * x_k2_8) + (B_4_1 * u_k2_1) + (B_4_2 * u_k2_2) + (B_4_3 * u_k2_3) + (B_4_4 * u_k2_4) + (B_4_5 * u_k2_5) + (B_4_6 * u_k2_6) + (B_4_7 * u_k2_7) + (B_4_8 * u_k2_8) + d_ecc_dist_3;
x_k3_5 := (A_5_1 * x_k2_1) + (A_5_2 * x_k2_2) + (A_5_3 * x_k2_3) + (A_5_4 * x_k2_4) + (A_5_5 * x_k2_5) + (A_5_6 * x_k2_6) + (A_5_7 * x_k2_7) + (A_5_8 * x_k2_8) + (B_5_1 * u_k2_1) + (B_5_2 * u_k2_2) + (B_5_3 * u_k2_3) + (B_5_4 * u_k2_4) + (B_5_5 * u_k2_5) + (B_5_6 * u_k2_6) + (B_5_7 * u_k2_7) + (B_5_8 * u_k2_8);
x_k3_6 := (A_6_1 * x_k2_1) + (A_6_2 * x_k2_2) + (A_6_3 * x_k2_3) + (A_6_4 * x_k2_4) + (A_6_5 * x_k2_5) + (A_6_6 * x_k2_6) + (A_6_7 * x_k2_7) + (A_6_8 * x_k2_8) + (B_6_1 * u_k2_1) + (B_6_2 * u_k2_2) + (B_6_3 * u_k2_3) + (B_6_4 * u_k2_4) + (B_6_5 * u_k2_5) + (B_6_6 * u_k2_6) + (B_6_7 * u_k2_7) + (B_6_8 * u_k2_8) + d_ecc_dist_5;
x_k3_7 := (A_7_1 * x_k2_1) + (A_7_2 * x_k2_2) + (A_7_3 * x_k2_3) + (A_7_4 * x_k2_4) + (A_7_5 * x_k2_5) + (A_7_6 * x_k2_6) + (A_7_7 * x_k2_7) + (A_7_8 * x_k2_8) + (B_7_1 * u_k2_1) + (B_7_2 * u_k2_2) + (B_7_3 * u_k2_3) + (B_7_4 * u_k2_4) + (B_7_5 * u_k2_5) + (B_7_6 * u_k2_6) + (B_7_7 * u_k2_7) + (B_7_8 * u_k2_8);
x_k3_8 := (A_8_1 * x_k2_1) + (A_8_2 * x_k2_2) + (A_8_3 * x_k2_3) + (A_8_4 * x_k2_4) + (A_8_5 * x_k2_5) + (A_8_6 * x_k2_6) + (A_8_7 * x_k2_7) + (A_8_8 * x_k2_8) + (B_8_1 * u_k2_1) + (B_8_2 * u_k2_2) + (B_8_3 * u_k2_3) + (B_8_4 * u_k2_4) + (B_8_5 * u_k2_5) + (B_8_6 * u_k2_6) + (B_8_7 * u_k2_7) + (B_8_8 * u_k2_8) + d_therm_dist_8;
(* Forward Prediction Step k=3 -> k=4 *)
x_k4_1 := (A_1_1 * x_k3_1) + (A_1_2 * x_k3_2) + (A_1_3 * x_k3_3) + (A_1_4 * x_k3_4) + (A_1_5 * x_k3_5) + (A_1_6 * x_k3_6) + (A_1_7 * x_k3_7) + (A_1_8 * x_k3_8) + (B_1_1 * u_k3_1) + (B_1_2 * u_k3_2) + (B_1_3 * u_k3_3) + (B_1_4 * u_k3_4) + (B_1_5 * u_k3_5) + (B_1_6 * u_k3_6) + (B_1_7 * u_k3_7) + (B_1_8 * u_k3_8);
x_k4_2 := (A_2_1 * x_k3_1) + (A_2_2 * x_k3_2) + (A_2_3 * x_k3_3) + (A_2_4 * x_k3_4) + (A_2_5 * x_k3_5) + (A_2_6 * x_k3_6) + (A_2_7 * x_k3_7) + (A_2_8 * x_k3_8) + (B_2_1 * u_k3_1) + (B_2_2 * u_k3_2) + (B_2_3 * u_k3_3) + (B_2_4 * u_k3_4) + (B_2_5 * u_k3_5) + (B_2_6 * u_k3_6) + (B_2_7 * u_k3_7) + (B_2_8 * u_k3_8) + d_ecc_dist_1;
x_k4_3 := (A_3_1 * x_k3_1) + (A_3_2 * x_k3_2) + (A_3_3 * x_k3_3) + (A_3_4 * x_k3_4) + (A_3_5 * x_k3_5) + (A_3_6 * x_k3_6) + (A_3_7 * x_k3_7) + (A_3_8 * x_k3_8) + (B_3_1 * u_k3_1) + (B_3_2 * u_k3_2) + (B_3_3 * u_k3_3) + (B_3_4 * u_k3_4) + (B_3_5 * u_k3_5) + (B_3_6 * u_k3_6) + (B_3_7 * u_k3_7) + (B_3_8 * u_k3_8);
x_k4_4 := (A_4_1 * x_k3_1) + (A_4_2 * x_k3_2) + (A_4_3 * x_k3_3) + (A_4_4 * x_k3_4) + (A_4_5 * x_k3_5) + (A_4_6 * x_k3_6) + (A_4_7 * x_k3_7) + (A_4_8 * x_k3_8) + (B_4_1 * u_k3_1) + (B_4_2 * u_k3_2) + (B_4_3 * u_k3_3) + (B_4_4 * u_k3_4) + (B_4_5 * u_k3_5) + (B_4_6 * u_k3_6) + (B_4_7 * u_k3_7) + (B_4_8 * u_k3_8) + d_ecc_dist_3;
x_k4_5 := (A_5_1 * x_k3_1) + (A_5_2 * x_k3_2) + (A_5_3 * x_k3_3) + (A_5_4 * x_k3_4) + (A_5_5 * x_k3_5) + (A_5_6 * x_k3_6) + (A_5_7 * x_k3_7) + (A_5_8 * x_k3_8) + (B_5_1 * u_k3_1) + (B_5_2 * u_k3_2) + (B_5_3 * u_k3_3) + (B_5_4 * u_k3_4) + (B_5_5 * u_k3_5) + (B_5_6 * u_k3_6) + (B_5_7 * u_k3_7) + (B_5_8 * u_k3_8);
x_k4_6 := (A_6_1 * x_k3_1) + (A_6_2 * x_k3_2) + (A_6_3 * x_k3_3) + (A_6_4 * x_k3_4) + (A_6_5 * x_k3_5) + (A_6_6 * x_k3_6) + (A_6_7 * x_k3_7) + (A_6_8 * x_k3_8) + (B_6_1 * u_k3_1) + (B_6_2 * u_k3_2) + (B_6_3 * u_k3_3) + (B_6_4 * u_k3_4) + (B_6_5 * u_k3_5) + (B_6_6 * u_k3_6) + (B_6_7 * u_k3_7) + (B_6_8 * u_k3_8) + d_ecc_dist_5;
x_k4_7 := (A_7_1 * x_k3_1) + (A_7_2 * x_k3_2) + (A_7_3 * x_k3_3) + (A_7_4 * x_k3_4) + (A_7_5 * x_k3_5) + (A_7_6 * x_k3_6) + (A_7_7 * x_k3_7) + (A_7_8 * x_k3_8) + (B_7_1 * u_k3_1) + (B_7_2 * u_k3_2) + (B_7_3 * u_k3_3) + (B_7_4 * u_k3_4) + (B_7_5 * u_k3_5) + (B_7_6 * u_k3_6) + (B_7_7 * u_k3_7) + (B_7_8 * u_k3_8);
x_k4_8 := (A_8_1 * x_k3_1) + (A_8_2 * x_k3_2) + (A_8_3 * x_k3_3) + (A_8_4 * x_k3_4) + (A_8_5 * x_k3_5) + (A_8_6 * x_k3_6) + (A_8_7 * x_k3_7) + (A_8_8 * x_k3_8) + (B_8_1 * u_k3_1) + (B_8_2 * u_k3_2) + (B_8_3 * u_k3_3) + (B_8_4 * u_k3_4) + (B_8_5 * u_k3_5) + (B_8_6 * u_k3_6) + (B_8_7 * u_k3_7) + (B_8_8 * u_k3_8) + d_therm_dist_8;
(* Forward Prediction Step k=4 -> k=5 *)
x_k5_1 := (A_1_1 * x_k4_1) + (A_1_2 * x_k4_2) + (A_1_3 * x_k4_3) + (A_1_4 * x_k4_4) + (A_1_5 * x_k4_5) + (A_1_6 * x_k4_6) + (A_1_7 * x_k4_7) + (A_1_8 * x_k4_8) + (B_1_1 * u_k4_1) + (B_1_2 * u_k4_2) + (B_1_3 * u_k4_3) + (B_1_4 * u_k4_4) + (B_1_5 * u_k4_5) + (B_1_6 * u_k4_6) + (B_1_7 * u_k4_7) + (B_1_8 * u_k4_8);
x_k5_2 := (A_2_1 * x_k4_1) + (A_2_2 * x_k4_2) + (A_2_3 * x_k4_3) + (A_2_4 * x_k4_4) + (A_2_5 * x_k4_5) + (A_2_6 * x_k4_6) + (A_2_7 * x_k4_7) + (A_2_8 * x_k4_8) + (B_2_1 * u_k4_1) + (B_2_2 * u_k4_2) + (B_2_3 * u_k4_3) + (B_2_4 * u_k4_4) + (B_2_5 * u_k4_5) + (B_2_6 * u_k4_6) + (B_2_7 * u_k4_7) + (B_2_8 * u_k4_8) + d_ecc_dist_1;
x_k5_3 := (A_3_1 * x_k4_1) + (A_3_2 * x_k4_2) + (A_3_3 * x_k4_3) + (A_3_4 * x_k4_4) + (A_3_5 * x_k4_5) + (A_3_6 * x_k4_6) + (A_3_7 * x_k4_7) + (A_3_8 * x_k4_8) + (B_3_1 * u_k4_1) + (B_3_2 * u_k4_2) + (B_3_3 * u_k4_3) + (B_3_4 * u_k4_4) + (B_3_5 * u_k4_5) + (B_3_6 * u_k4_6) + (B_3_7 * u_k4_7) + (B_3_8 * u_k4_8);
x_k5_4 := (A_4_1 * x_k4_1) + (A_4_2 * x_k4_2) + (A_4_3 * x_k4_3) + (A_4_4 * x_k4_4) + (A_4_5 * x_k4_5) + (A_4_6 * x_k4_6) + (A_4_7 * x_k4_7) + (A_4_8 * x_k4_8) + (B_4_1 * u_k4_1) + (B_4_2 * u_k4_2) + (B_4_3 * u_k4_3) + (B_4_4 * u_k4_4) + (B_4_5 * u_k4_5) + (B_4_6 * u_k4_6) + (B_4_7 * u_k4_7) + (B_4_8 * u_k4_8) + d_ecc_dist_3;
x_k5_5 := (A_5_1 * x_k4_1) + (A_5_2 * x_k4_2) + (A_5_3 * x_k4_3) + (A_5_4 * x_k4_4) + (A_5_5 * x_k4_5) + (A_5_6 * x_k4_6) + (A_5_7 * x_k4_7) + (A_5_8 * x_k4_8) + (B_5_1 * u_k4_1) + (B_5_2 * u_k4_2) + (B_5_3 * u_k4_3) + (B_5_4 * u_k4_4) + (B_5_5 * u_k4_5) + (B_5_6 * u_k4_6) + (B_5_7 * u_k4_7) + (B_5_8 * u_k4_8);
x_k5_6 := (A_6_1 * x_k4_1) + (A_6_2 * x_k4_2) + (A_6_3 * x_k4_3) + (A_6_4 * x_k4_4) + (A_6_5 * x_k4_5) + (A_6_6 * x_k4_6) + (A_6_7 * x_k4_7) + (A_6_8 * x_k4_8) + (B_6_1 * u_k4_1) + (B_6_2 * u_k4_2) + (B_6_3 * u_k4_3) + (B_6_4 * u_k4_4) + (B_6_5 * u_k4_5) + (B_6_6 * u_k4_6) + (B_6_7 * u_k4_7) + (B_6_8 * u_k4_8) + d_ecc_dist_5;
x_k5_7 := (A_7_1 * x_k4_1) + (A_7_2 * x_k4_2) + (A_7_3 * x_k4_3) + (A_7_4 * x_k4_4) + (A_7_5 * x_k4_5) + (A_7_6 * x_k4_6) + (A_7_7 * x_k4_7) + (A_7_8 * x_k4_8) + (B_7_1 * u_k4_1) + (B_7_2 * u_k4_2) + (B_7_3 * u_k4_3) + (B_7_4 * u_k4_4) + (B_7_5 * u_k4_5) + (B_7_6 * u_k4_6) + (B_7_7 * u_k4_7) + (B_7_8 * u_k4_8);
x_k5_8 := (A_8_1 * x_k4_1) + (A_8_2 * x_k4_2) + (A_8_3 * x_k4_3) + (A_8_4 * x_k4_4) + (A_8_5 * x_k4_5) + (A_8_6 * x_k4_6) + (A_8_7 * x_k4_7) + (A_8_8 * x_k4_8) + (B_8_1 * u_k4_1) + (B_8_2 * u_k4_2) + (B_8_3 * u_k4_3) + (B_8_4 * u_k4_4) + (B_8_5 * u_k4_5) + (B_8_6 * u_k4_6) + (B_8_7 * u_k4_7) + (B_8_8 * u_k4_8) + d_therm_dist_8;
(* Forward Prediction Step k=5 -> k=6 *)
x_k6_1 := (A_1_1 * x_k5_1) + (A_1_2 * x_k5_2) + (A_1_3 * x_k5_3) + (A_1_4 * x_k5_4) + (A_1_5 * x_k5_5) + (A_1_6 * x_k5_6) + (A_1_7 * x_k5_7) + (A_1_8 * x_k5_8) + (B_1_1 * u_k5_1) + (B_1_2 * u_k5_2) + (B_1_3 * u_k5_3) + (B_1_4 * u_k5_4) + (B_1_5 * u_k5_5) + (B_1_6 * u_k5_6) + (B_1_7 * u_k5_7) + (B_1_8 * u_k5_8);
x_k6_2 := (A_2_1 * x_k5_1) + (A_2_2 * x_k5_2) + (A_2_3 * x_k5_3) + (A_2_4 * x_k5_4) + (A_2_5 * x_k5_5) + (A_2_6 * x_k5_6) + (A_2_7 * x_k5_7) + (A_2_8 * x_k5_8) + (B_2_1 * u_k5_1) + (B_2_2 * u_k5_2) + (B_2_3 * u_k5_3) + (B_2_4 * u_k5_4) + (B_2_5 * u_k5_5) + (B_2_6 * u_k5_6) + (B_2_7 * u_k5_7) + (B_2_8 * u_k5_8) + d_ecc_dist_1;
x_k6_3 := (A_3_1 * x_k5_1) + (A_3_2 * x_k5_2) + (A_3_3 * x_k5_3) + (A_3_4 * x_k5_4) + (A_3_5 * x_k5_5) + (A_3_6 * x_k5_6) + (A_3_7 * x_k5_7) + (A_3_8 * x_k5_8) + (B_3_1 * u_k5_1) + (B_3_2 * u_k5_2) + (B_3_3 * u_k5_3) + (B_3_4 * u_k5_4) + (B_3_5 * u_k5_5) + (B_3_6 * u_k5_6) + (B_3_7 * u_k5_7) + (B_3_8 * u_k5_8);
x_k6_4 := (A_4_1 * x_k5_1) + (A_4_2 * x_k5_2) + (A_4_3 * x_k5_3) + (A_4_4 * x_k5_4) + (A_4_5 * x_k5_5) + (A_4_6 * x_k5_6) + (A_4_7 * x_k5_7) + (A_4_8 * x_k5_8) + (B_4_1 * u_k5_1) + (B_4_2 * u_k5_2) + (B_4_3 * u_k5_3) + (B_4_4 * u_k5_4) + (B_4_5 * u_k5_5) + (B_4_6 * u_k5_6) + (B_4_7 * u_k5_7) + (B_4_8 * u_k5_8) + d_ecc_dist_3;
x_k6_5 := (A_5_1 * x_k5_1) + (A_5_2 * x_k5_2) + (A_5_3 * x_k5_3) + (A_5_4 * x_k5_4) + (A_5_5 * x_k5_5) + (A_5_6 * x_k5_6) + (A_5_7 * x_k5_7) + (A_5_8 * x_k5_8) + (B_5_1 * u_k5_1) + (B_5_2 * u_k5_2) + (B_5_3 * u_k5_3) + (B_5_4 * u_k5_4) + (B_5_5 * u_k5_5) + (B_5_6 * u_k5_6) + (B_5_7 * u_k5_7) + (B_5_8 * u_k5_8);
x_k6_6 := (A_6_1 * x_k5_1) + (A_6_2 * x_k5_2) + (A_6_3 * x_k5_3) + (A_6_4 * x_k5_4) + (A_6_5 * x_k5_5) + (A_6_6 * x_k5_6) + (A_6_7 * x_k5_7) + (A_6_8 * x_k5_8) + (B_6_1 * u_k5_1) + (B_6_2 * u_k5_2) + (B_6_3 * u_k5_3) + (B_6_4 * u_k5_4) + (B_6_5 * u_k5_5) + (B_6_6 * u_k5_6) + (B_6_7 * u_k5_7) + (B_6_8 * u_k5_8) + d_ecc_dist_5;
x_k6_7 := (A_7_1 * x_k5_1) + (A_7_2 * x_k5_2) + (A_7_3 * x_k5_3) + (A_7_4 * x_k5_4) + (A_7_5 * x_k5_5) + (A_7_6 * x_k5_6) + (A_7_7 * x_k5_7) + (A_7_8 * x_k5_8) + (B_7_1 * u_k5_1) + (B_7_2 * u_k5_2) + (B_7_3 * u_k5_3) + (B_7_4 * u_k5_4) + (B_7_5 * u_k5_5) + (B_7_6 * u_k5_6) + (B_7_7 * u_k5_7) + (B_7_8 * u_k5_8);
x_k6_8 := (A_8_1 * x_k5_1) + (A_8_2 * x_k5_2) + (A_8_3 * x_k5_3) + (A_8_4 * x_k5_4) + (A_8_5 * x_k5_5) + (A_8_6 * x_k5_6) + (A_8_7 * x_k5_7) + (A_8_8 * x_k5_8) + (B_8_1 * u_k5_1) + (B_8_2 * u_k5_2) + (B_8_3 * u_k5_3) + (B_8_4 * u_k5_4) + (B_8_5 * u_k5_5) + (B_8_6 * u_k5_6) + (B_8_7 * u_k5_7) + (B_8_8 * u_k5_8) + d_therm_dist_8;
(* Forward Prediction Step k=6 -> k=7 *)
x_k7_1 := (A_1_1 * x_k6_1) + (A_1_2 * x_k6_2) + (A_1_3 * x_k6_3) + (A_1_4 * x_k6_4) + (A_1_5 * x_k6_5) + (A_1_6 * x_k6_6) + (A_1_7 * x_k6_7) + (A_1_8 * x_k6_8) + (B_1_1 * u_k6_1) + (B_1_2 * u_k6_2) + (B_1_3 * u_k6_3) + (B_1_4 * u_k6_4) + (B_1_5 * u_k6_5) + (B_1_6 * u_k6_6) + (B_1_7 * u_k6_7) + (B_1_8 * u_k6_8);
x_k7_2 := (A_2_1 * x_k6_1) + (A_2_2 * x_k6_2) + (A_2_3 * x_k6_3) + (A_2_4 * x_k6_4) + (A_2_5 * x_k6_5) + (A_2_6 * x_k6_6) + (A_2_7 * x_k6_7) + (A_2_8 * x_k6_8) + (B_2_1 * u_k6_1) + (B_2_2 * u_k6_2) + (B_2_3 * u_k6_3) + (B_2_4 * u_k6_4) + (B_2_5 * u_k6_5) + (B_2_6 * u_k6_6) + (B_2_7 * u_k6_7) + (B_2_8 * u_k6_8) + d_ecc_dist_1;
x_k7_3 := (A_3_1 * x_k6_1) + (A_3_2 * x_k6_2) + (A_3_3 * x_k6_3) + (A_3_4 * x_k6_4) + (A_3_5 * x_k6_5) + (A_3_6 * x_k6_6) + (A_3_7 * x_k6_7) + (A_3_8 * x_k6_8) + (B_3_1 * u_k6_1) + (B_3_2 * u_k6_2) + (B_3_3 * u_k6_3) + (B_3_4 * u_k6_4) + (B_3_5 * u_k6_5) + (B_3_6 * u_k6_6) + (B_3_7 * u_k6_7) + (B_3_8 * u_k6_8);
x_k7_4 := (A_4_1 * x_k6_1) + (A_4_2 * x_k6_2) + (A_4_3 * x_k6_3) + (A_4_4 * x_k6_4) + (A_4_5 * x_k6_5) + (A_4_6 * x_k6_6) + (A_4_7 * x_k6_7) + (A_4_8 * x_k6_8) + (B_4_1 * u_k6_1) + (B_4_2 * u_k6_2) + (B_4_3 * u_k6_3) + (B_4_4 * u_k6_4) + (B_4_5 * u_k6_5) + (B_4_6 * u_k6_6) + (B_4_7 * u_k6_7) + (B_4_8 * u_k6_8) + d_ecc_dist_3;
x_k7_5 := (A_5_1 * x_k6_1) + (A_5_2 * x_k6_2) + (A_5_3 * x_k6_3) + (A_5_4 * x_k6_4) + (A_5_5 * x_k6_5) + (A_5_6 * x_k6_6) + (A_5_7 * x_k6_7) + (A_5_8 * x_k6_8) + (B_5_1 * u_k6_1) + (B_5_2 * u_k6_2) + (B_5_3 * u_k6_3) + (B_5_4 * u_k6_4) + (B_5_5 * u_k6_5) + (B_5_6 * u_k6_6) + (B_5_7 * u_k6_7) + (B_5_8 * u_k6_8);
x_k7_6 := (A_6_1 * x_k6_1) + (A_6_2 * x_k6_2) + (A_6_3 * x_k6_3) + (A_6_4 * x_k6_4) + (A_6_5 * x_k6_5) + (A_6_6 * x_k6_6) + (A_6_7 * x_k6_7) + (A_6_8 * x_k6_8) + (B_6_1 * u_k6_1) + (B_6_2 * u_k6_2) + (B_6_3 * u_k6_3) + (B_6_4 * u_k6_4) + (B_6_5 * u_k6_5) + (B_6_6 * u_k6_6) + (B_6_7 * u_k6_7) + (B_6_8 * u_k6_8) + d_ecc_dist_5;
x_k7_7 := (A_7_1 * x_k6_1) + (A_7_2 * x_k6_2) + (A_7_3 * x_k6_3) + (A_7_4 * x_k6_4) + (A_7_5 * x_k6_5) + (A_7_6 * x_k6_6) + (A_7_7 * x_k6_7) + (A_7_8 * x_k6_8) + (B_7_1 * u_k6_1) + (B_7_2 * u_k6_2) + (B_7_3 * u_k6_3) + (B_7_4 * u_k6_4) + (B_7_5 * u_k6_5) + (B_7_6 * u_k6_6) + (B_7_7 * u_k6_7) + (B_7_8 * u_k6_8);
x_k7_8 := (A_8_1 * x_k6_1) + (A_8_2 * x_k6_2) + (A_8_3 * x_k6_3) + (A_8_4 * x_k6_4) + (A_8_5 * x_k6_5) + (A_8_6 * x_k6_6) + (A_8_7 * x_k6_7) + (A_8_8 * x_k6_8) + (B_8_1 * u_k6_1) + (B_8_2 * u_k6_2) + (B_8_3 * u_k6_3) + (B_8_4 * u_k6_4) + (B_8_5 * u_k6_5) + (B_8_6 * u_k6_6) + (B_8_7 * u_k6_7) + (B_8_8 * u_k6_8) + d_therm_dist_8;
(* Forward Prediction Step k=7 -> k=8 *)
x_k8_1 := (A_1_1 * x_k7_1) + (A_1_2 * x_k7_2) + (A_1_3 * x_k7_3) + (A_1_4 * x_k7_4) + (A_1_5 * x_k7_5) + (A_1_6 * x_k7_6) + (A_1_7 * x_k7_7) + (A_1_8 * x_k7_8) + (B_1_1 * u_k7_1) + (B_1_2 * u_k7_2) + (B_1_3 * u_k7_3) + (B_1_4 * u_k7_4) + (B_1_5 * u_k7_5) + (B_1_6 * u_k7_6) + (B_1_7 * u_k7_7) + (B_1_8 * u_k7_8);
x_k8_2 := (A_2_1 * x_k7_1) + (A_2_2 * x_k7_2) + (A_2_3 * x_k7_3) + (A_2_4 * x_k7_4) + (A_2_5 * x_k7_5) + (A_2_6 * x_k7_6) + (A_2_7 * x_k7_7) + (A_2_8 * x_k7_8) + (B_2_1 * u_k7_1) + (B_2_2 * u_k7_2) + (B_2_3 * u_k7_3) + (B_2_4 * u_k7_4) + (B_2_5 * u_k7_5) + (B_2_6 * u_k7_6) + (B_2_7 * u_k7_7) + (B_2_8 * u_k7_8) + d_ecc_dist_1;
x_k8_3 := (A_3_1 * x_k7_1) + (A_3_2 * x_k7_2) + (A_3_3 * x_k7_3) + (A_3_4 * x_k7_4) + (A_3_5 * x_k7_5) + (A_3_6 * x_k7_6) + (A_3_7 * x_k7_7) + (A_3_8 * x_k7_8) + (B_3_1 * u_k7_1) + (B_3_2 * u_k7_2) + (B_3_3 * u_k7_3) + (B_3_4 * u_k7_4) + (B_3_5 * u_k7_5) + (B_3_6 * u_k7_6) + (B_3_7 * u_k7_7) + (B_3_8 * u_k7_8);
x_k8_4 := (A_4_1 * x_k7_1) + (A_4_2 * x_k7_2) + (A_4_3 * x_k7_3) + (A_4_4 * x_k7_4) + (A_4_5 * x_k7_5) + (A_4_6 * x_k7_6) + (A_4_7 * x_k7_7) + (A_4_8 * x_k7_8) + (B_4_1 * u_k7_1) + (B_4_2 * u_k7_2) + (B_4_3 * u_k7_3) + (B_4_4 * u_k7_4) + (B_4_5 * u_k7_5) + (B_4_6 * u_k7_6) + (B_4_7 * u_k7_7) + (B_4_8 * u_k7_8) + d_ecc_dist_3;
x_k8_5 := (A_5_1 * x_k7_1) + (A_5_2 * x_k7_2) + (A_5_3 * x_k7_3) + (A_5_4 * x_k7_4) + (A_5_5 * x_k7_5) + (A_5_6 * x_k7_6) + (A_5_7 * x_k7_7) + (A_5_8 * x_k7_8) + (B_5_1 * u_k7_1) + (B_5_2 * u_k7_2) + (B_5_3 * u_k7_3) + (B_5_4 * u_k7_4) + (B_5_5 * u_k7_5) + (B_5_6 * u_k7_6) + (B_5_7 * u_k7_7) + (B_5_8 * u_k7_8);
x_k8_6 := (A_6_1 * x_k7_1) + (A_6_2 * x_k7_2) + (A_6_3 * x_k7_3) + (A_6_4 * x_k7_4) + (A_6_5 * x_k7_5) + (A_6_6 * x_k7_6) + (A_6_7 * x_k7_7) + (A_6_8 * x_k7_8) + (B_6_1 * u_k7_1) + (B_6_2 * u_k7_2) + (B_6_3 * u_k7_3) + (B_6_4 * u_k7_4) + (B_6_5 * u_k7_5) + (B_6_6 * u_k7_6) + (B_6_7 * u_k7_7) + (B_6_8 * u_k7_8) + d_ecc_dist_5;
x_k8_7 := (A_7_1 * x_k7_1) + (A_7_2 * x_k7_2) + (A_7_3 * x_k7_3) + (A_7_4 * x_k7_4) + (A_7_5 * x_k7_5) + (A_7_6 * x_k7_6) + (A_7_7 * x_k7_7) + (A_7_8 * x_k7_8) + (B_7_1 * u_k7_1) + (B_7_2 * u_k7_2) + (B_7_3 * u_k7_3) + (B_7_4 * u_k7_4) + (B_7_5 * u_k7_5) + (B_7_6 * u_k7_6) + (B_7_7 * u_k7_7) + (B_7_8 * u_k7_8);
x_k8_8 := (A_8_1 * x_k7_1) + (A_8_2 * x_k7_2) + (A_8_3 * x_k7_3) + (A_8_4 * x_k7_4) + (A_8_5 * x_k7_5) + (A_8_6 * x_k7_6) + (A_8_7 * x_k7_7) + (A_8_8 * x_k7_8) + (B_8_1 * u_k7_1) + (B_8_2 * u_k7_2) + (B_8_3 * u_k7_3) + (B_8_4 * u_k7_4) + (B_8_5 * u_k7_5) + (B_8_6 * u_k7_6) + (B_8_7 * u_k7_7) + (B_8_8 * u_k7_8) + d_therm_dist_8;

(* --- Terminal Costate Boundary Condition lam_k8 = P * (x_k8 - x_ref_k8) --- *)
lam_k8_1 := P_w_1 * (x_k8_1 - x_ref_k8_1);
lam_k8_2 := P_w_2 * (x_k8_2 - x_ref_k8_2);
lam_k8_3 := P_w_3 * (x_k8_3 - x_ref_k8_3);
lam_k8_4 := P_w_4 * (x_k8_4 - x_ref_k8_4);
lam_k8_5 := P_w_5 * (x_k8_5 - x_ref_k8_5);
lam_k8_6 := P_w_6 * (x_k8_6 - x_ref_k8_6);
lam_k8_7 := P_w_7 * (x_k8_7 - x_ref_k8_7);
lam_k8_8 := P_w_8 * (x_k8_8 - x_ref_k8_8);

(* --- Backward Adjoint Costate Rollout k = 7 DOWNTO 0: lam_k = Q*(x_k - x_ref_k) + A^T * lam_k+1 --- *)
(* Backward Costate Step k=7 *)
lam_k7_1 := Q_w_1 * (x_k7_1 - x_ref_k7_1) + (A_1_1 * lam_k8_1) + (A_2_1 * lam_k8_2) + (A_3_1 * lam_k8_3) + (A_4_1 * lam_k8_4) + (A_5_1 * lam_k8_5) + (A_6_1 * lam_k8_6) + (A_7_1 * lam_k8_7) + (A_8_1 * lam_k8_8);
lam_k7_2 := Q_w_2 * (x_k7_2 - x_ref_k7_2) + (A_1_2 * lam_k8_1) + (A_2_2 * lam_k8_2) + (A_3_2 * lam_k8_3) + (A_4_2 * lam_k8_4) + (A_5_2 * lam_k8_5) + (A_6_2 * lam_k8_6) + (A_7_2 * lam_k8_7) + (A_8_2 * lam_k8_8);
lam_k7_3 := Q_w_3 * (x_k7_3 - x_ref_k7_3) + (A_1_3 * lam_k8_1) + (A_2_3 * lam_k8_2) + (A_3_3 * lam_k8_3) + (A_4_3 * lam_k8_4) + (A_5_3 * lam_k8_5) + (A_6_3 * lam_k8_6) + (A_7_3 * lam_k8_7) + (A_8_3 * lam_k8_8);
lam_k7_4 := Q_w_4 * (x_k7_4 - x_ref_k7_4) + (A_1_4 * lam_k8_1) + (A_2_4 * lam_k8_2) + (A_3_4 * lam_k8_3) + (A_4_4 * lam_k8_4) + (A_5_4 * lam_k8_5) + (A_6_4 * lam_k8_6) + (A_7_4 * lam_k8_7) + (A_8_4 * lam_k8_8);
lam_k7_5 := Q_w_5 * (x_k7_5 - x_ref_k7_5) + (A_1_5 * lam_k8_1) + (A_2_5 * lam_k8_2) + (A_3_5 * lam_k8_3) + (A_4_5 * lam_k8_4) + (A_5_5 * lam_k8_5) + (A_6_5 * lam_k8_6) + (A_7_5 * lam_k8_7) + (A_8_5 * lam_k8_8);
lam_k7_6 := Q_w_6 * (x_k7_6 - x_ref_k7_6) + (A_1_6 * lam_k8_1) + (A_2_6 * lam_k8_2) + (A_3_6 * lam_k8_3) + (A_4_6 * lam_k8_4) + (A_5_6 * lam_k8_5) + (A_6_6 * lam_k8_6) + (A_7_6 * lam_k8_7) + (A_8_6 * lam_k8_8);
lam_k7_7 := Q_w_7 * (x_k7_7 - x_ref_k7_7) + (A_1_7 * lam_k8_1) + (A_2_7 * lam_k8_2) + (A_3_7 * lam_k8_3) + (A_4_7 * lam_k8_4) + (A_5_7 * lam_k8_5) + (A_6_7 * lam_k8_6) + (A_7_7 * lam_k8_7) + (A_8_7 * lam_k8_8);
lam_k7_8 := Q_w_8 * (x_k7_8 - x_ref_k7_8) + (A_1_8 * lam_k8_1) + (A_2_8 * lam_k8_2) + (A_3_8 * lam_k8_3) + (A_4_8 * lam_k8_4) + (A_5_8 * lam_k8_5) + (A_6_8 * lam_k8_6) + (A_7_8 * lam_k8_7) + (A_8_8 * lam_k8_8);
(* Backward Costate Step k=6 *)
lam_k6_1 := Q_w_1 * (x_k6_1 - x_ref_k6_1) + (A_1_1 * lam_k7_1) + (A_2_1 * lam_k7_2) + (A_3_1 * lam_k7_3) + (A_4_1 * lam_k7_4) + (A_5_1 * lam_k7_5) + (A_6_1 * lam_k7_6) + (A_7_1 * lam_k7_7) + (A_8_1 * lam_k7_8);
lam_k6_2 := Q_w_2 * (x_k6_2 - x_ref_k6_2) + (A_1_2 * lam_k7_1) + (A_2_2 * lam_k7_2) + (A_3_2 * lam_k7_3) + (A_4_2 * lam_k7_4) + (A_5_2 * lam_k7_5) + (A_6_2 * lam_k7_6) + (A_7_2 * lam_k7_7) + (A_8_2 * lam_k7_8);
lam_k6_3 := Q_w_3 * (x_k6_3 - x_ref_k6_3) + (A_1_3 * lam_k7_1) + (A_2_3 * lam_k7_2) + (A_3_3 * lam_k7_3) + (A_4_3 * lam_k7_4) + (A_5_3 * lam_k7_5) + (A_6_3 * lam_k7_6) + (A_7_3 * lam_k7_7) + (A_8_3 * lam_k7_8);
lam_k6_4 := Q_w_4 * (x_k6_4 - x_ref_k6_4) + (A_1_4 * lam_k7_1) + (A_2_4 * lam_k7_2) + (A_3_4 * lam_k7_3) + (A_4_4 * lam_k7_4) + (A_5_4 * lam_k7_5) + (A_6_4 * lam_k7_6) + (A_7_4 * lam_k7_7) + (A_8_4 * lam_k7_8);
lam_k6_5 := Q_w_5 * (x_k6_5 - x_ref_k6_5) + (A_1_5 * lam_k7_1) + (A_2_5 * lam_k7_2) + (A_3_5 * lam_k7_3) + (A_4_5 * lam_k7_4) + (A_5_5 * lam_k7_5) + (A_6_5 * lam_k7_6) + (A_7_5 * lam_k7_7) + (A_8_5 * lam_k7_8);
lam_k6_6 := Q_w_6 * (x_k6_6 - x_ref_k6_6) + (A_1_6 * lam_k7_1) + (A_2_6 * lam_k7_2) + (A_3_6 * lam_k7_3) + (A_4_6 * lam_k7_4) + (A_5_6 * lam_k7_5) + (A_6_6 * lam_k7_6) + (A_7_6 * lam_k7_7) + (A_8_6 * lam_k7_8);
lam_k6_7 := Q_w_7 * (x_k6_7 - x_ref_k6_7) + (A_1_7 * lam_k7_1) + (A_2_7 * lam_k7_2) + (A_3_7 * lam_k7_3) + (A_4_7 * lam_k7_4) + (A_5_7 * lam_k7_5) + (A_6_7 * lam_k7_6) + (A_7_7 * lam_k7_7) + (A_8_7 * lam_k7_8);
lam_k6_8 := Q_w_8 * (x_k6_8 - x_ref_k6_8) + (A_1_8 * lam_k7_1) + (A_2_8 * lam_k7_2) + (A_3_8 * lam_k7_3) + (A_4_8 * lam_k7_4) + (A_5_8 * lam_k7_5) + (A_6_8 * lam_k7_6) + (A_7_8 * lam_k7_7) + (A_8_8 * lam_k7_8);
(* Backward Costate Step k=5 *)
lam_k5_1 := Q_w_1 * (x_k5_1 - x_ref_k5_1) + (A_1_1 * lam_k6_1) + (A_2_1 * lam_k6_2) + (A_3_1 * lam_k6_3) + (A_4_1 * lam_k6_4) + (A_5_1 * lam_k6_5) + (A_6_1 * lam_k6_6) + (A_7_1 * lam_k6_7) + (A_8_1 * lam_k6_8);
lam_k5_2 := Q_w_2 * (x_k5_2 - x_ref_k5_2) + (A_1_2 * lam_k6_1) + (A_2_2 * lam_k6_2) + (A_3_2 * lam_k6_3) + (A_4_2 * lam_k6_4) + (A_5_2 * lam_k6_5) + (A_6_2 * lam_k6_6) + (A_7_2 * lam_k6_7) + (A_8_2 * lam_k6_8);
lam_k5_3 := Q_w_3 * (x_k5_3 - x_ref_k5_3) + (A_1_3 * lam_k6_1) + (A_2_3 * lam_k6_2) + (A_3_3 * lam_k6_3) + (A_4_3 * lam_k6_4) + (A_5_3 * lam_k6_5) + (A_6_3 * lam_k6_6) + (A_7_3 * lam_k6_7) + (A_8_3 * lam_k6_8);
lam_k5_4 := Q_w_4 * (x_k5_4 - x_ref_k5_4) + (A_1_4 * lam_k6_1) + (A_2_4 * lam_k6_2) + (A_3_4 * lam_k6_3) + (A_4_4 * lam_k6_4) + (A_5_4 * lam_k6_5) + (A_6_4 * lam_k6_6) + (A_7_4 * lam_k6_7) + (A_8_4 * lam_k6_8);
lam_k5_5 := Q_w_5 * (x_k5_5 - x_ref_k5_5) + (A_1_5 * lam_k6_1) + (A_2_5 * lam_k6_2) + (A_3_5 * lam_k6_3) + (A_4_5 * lam_k6_4) + (A_5_5 * lam_k6_5) + (A_6_5 * lam_k6_6) + (A_7_5 * lam_k6_7) + (A_8_5 * lam_k6_8);
lam_k5_6 := Q_w_6 * (x_k5_6 - x_ref_k5_6) + (A_1_6 * lam_k6_1) + (A_2_6 * lam_k6_2) + (A_3_6 * lam_k6_3) + (A_4_6 * lam_k6_4) + (A_5_6 * lam_k6_5) + (A_6_6 * lam_k6_6) + (A_7_6 * lam_k6_7) + (A_8_6 * lam_k6_8);
lam_k5_7 := Q_w_7 * (x_k5_7 - x_ref_k5_7) + (A_1_7 * lam_k6_1) + (A_2_7 * lam_k6_2) + (A_3_7 * lam_k6_3) + (A_4_7 * lam_k6_4) + (A_5_7 * lam_k6_5) + (A_6_7 * lam_k6_6) + (A_7_7 * lam_k6_7) + (A_8_7 * lam_k6_8);
lam_k5_8 := Q_w_8 * (x_k5_8 - x_ref_k5_8) + (A_1_8 * lam_k6_1) + (A_2_8 * lam_k6_2) + (A_3_8 * lam_k6_3) + (A_4_8 * lam_k6_4) + (A_5_8 * lam_k6_5) + (A_6_8 * lam_k6_6) + (A_7_8 * lam_k6_7) + (A_8_8 * lam_k6_8);
(* Backward Costate Step k=4 *)
lam_k4_1 := Q_w_1 * (x_k4_1 - x_ref_k4_1) + (A_1_1 * lam_k5_1) + (A_2_1 * lam_k5_2) + (A_3_1 * lam_k5_3) + (A_4_1 * lam_k5_4) + (A_5_1 * lam_k5_5) + (A_6_1 * lam_k5_6) + (A_7_1 * lam_k5_7) + (A_8_1 * lam_k5_8);
lam_k4_2 := Q_w_2 * (x_k4_2 - x_ref_k4_2) + (A_1_2 * lam_k5_1) + (A_2_2 * lam_k5_2) + (A_3_2 * lam_k5_3) + (A_4_2 * lam_k5_4) + (A_5_2 * lam_k5_5) + (A_6_2 * lam_k5_6) + (A_7_2 * lam_k5_7) + (A_8_2 * lam_k5_8);
lam_k4_3 := Q_w_3 * (x_k4_3 - x_ref_k4_3) + (A_1_3 * lam_k5_1) + (A_2_3 * lam_k5_2) + (A_3_3 * lam_k5_3) + (A_4_3 * lam_k5_4) + (A_5_3 * lam_k5_5) + (A_6_3 * lam_k5_6) + (A_7_3 * lam_k5_7) + (A_8_3 * lam_k5_8);
lam_k4_4 := Q_w_4 * (x_k4_4 - x_ref_k4_4) + (A_1_4 * lam_k5_1) + (A_2_4 * lam_k5_2) + (A_3_4 * lam_k5_3) + (A_4_4 * lam_k5_4) + (A_5_4 * lam_k5_5) + (A_6_4 * lam_k5_6) + (A_7_4 * lam_k5_7) + (A_8_4 * lam_k5_8);
lam_k4_5 := Q_w_5 * (x_k4_5 - x_ref_k4_5) + (A_1_5 * lam_k5_1) + (A_2_5 * lam_k5_2) + (A_3_5 * lam_k5_3) + (A_4_5 * lam_k5_4) + (A_5_5 * lam_k5_5) + (A_6_5 * lam_k5_6) + (A_7_5 * lam_k5_7) + (A_8_5 * lam_k5_8);
lam_k4_6 := Q_w_6 * (x_k4_6 - x_ref_k4_6) + (A_1_6 * lam_k5_1) + (A_2_6 * lam_k5_2) + (A_3_6 * lam_k5_3) + (A_4_6 * lam_k5_4) + (A_5_6 * lam_k5_5) + (A_6_6 * lam_k5_6) + (A_7_6 * lam_k5_7) + (A_8_6 * lam_k5_8);
lam_k4_7 := Q_w_7 * (x_k4_7 - x_ref_k4_7) + (A_1_7 * lam_k5_1) + (A_2_7 * lam_k5_2) + (A_3_7 * lam_k5_3) + (A_4_7 * lam_k5_4) + (A_5_7 * lam_k5_5) + (A_6_7 * lam_k5_6) + (A_7_7 * lam_k5_7) + (A_8_7 * lam_k5_8);
lam_k4_8 := Q_w_8 * (x_k4_8 - x_ref_k4_8) + (A_1_8 * lam_k5_1) + (A_2_8 * lam_k5_2) + (A_3_8 * lam_k5_3) + (A_4_8 * lam_k5_4) + (A_5_8 * lam_k5_5) + (A_6_8 * lam_k5_6) + (A_7_8 * lam_k5_7) + (A_8_8 * lam_k5_8);
(* Backward Costate Step k=3 *)
lam_k3_1 := Q_w_1 * (x_k3_1 - x_ref_k3_1) + (A_1_1 * lam_k4_1) + (A_2_1 * lam_k4_2) + (A_3_1 * lam_k4_3) + (A_4_1 * lam_k4_4) + (A_5_1 * lam_k4_5) + (A_6_1 * lam_k4_6) + (A_7_1 * lam_k4_7) + (A_8_1 * lam_k4_8);
lam_k3_2 := Q_w_2 * (x_k3_2 - x_ref_k3_2) + (A_1_2 * lam_k4_1) + (A_2_2 * lam_k4_2) + (A_3_2 * lam_k4_3) + (A_4_2 * lam_k4_4) + (A_5_2 * lam_k4_5) + (A_6_2 * lam_k4_6) + (A_7_2 * lam_k4_7) + (A_8_2 * lam_k4_8);
lam_k3_3 := Q_w_3 * (x_k3_3 - x_ref_k3_3) + (A_1_3 * lam_k4_1) + (A_2_3 * lam_k4_2) + (A_3_3 * lam_k4_3) + (A_4_3 * lam_k4_4) + (A_5_3 * lam_k4_5) + (A_6_3 * lam_k4_6) + (A_7_3 * lam_k4_7) + (A_8_3 * lam_k4_8);
lam_k3_4 := Q_w_4 * (x_k3_4 - x_ref_k3_4) + (A_1_4 * lam_k4_1) + (A_2_4 * lam_k4_2) + (A_3_4 * lam_k4_3) + (A_4_4 * lam_k4_4) + (A_5_4 * lam_k4_5) + (A_6_4 * lam_k4_6) + (A_7_4 * lam_k4_7) + (A_8_4 * lam_k4_8);
lam_k3_5 := Q_w_5 * (x_k3_5 - x_ref_k3_5) + (A_1_5 * lam_k4_1) + (A_2_5 * lam_k4_2) + (A_3_5 * lam_k4_3) + (A_4_5 * lam_k4_4) + (A_5_5 * lam_k4_5) + (A_6_5 * lam_k4_6) + (A_7_5 * lam_k4_7) + (A_8_5 * lam_k4_8);
lam_k3_6 := Q_w_6 * (x_k3_6 - x_ref_k3_6) + (A_1_6 * lam_k4_1) + (A_2_6 * lam_k4_2) + (A_3_6 * lam_k4_3) + (A_4_6 * lam_k4_4) + (A_5_6 * lam_k4_5) + (A_6_6 * lam_k4_6) + (A_7_6 * lam_k4_7) + (A_8_6 * lam_k4_8);
lam_k3_7 := Q_w_7 * (x_k3_7 - x_ref_k3_7) + (A_1_7 * lam_k4_1) + (A_2_7 * lam_k4_2) + (A_3_7 * lam_k4_3) + (A_4_7 * lam_k4_4) + (A_5_7 * lam_k4_5) + (A_6_7 * lam_k4_6) + (A_7_7 * lam_k4_7) + (A_8_7 * lam_k4_8);
lam_k3_8 := Q_w_8 * (x_k3_8 - x_ref_k3_8) + (A_1_8 * lam_k4_1) + (A_2_8 * lam_k4_2) + (A_3_8 * lam_k4_3) + (A_4_8 * lam_k4_4) + (A_5_8 * lam_k4_5) + (A_6_8 * lam_k4_6) + (A_7_8 * lam_k4_7) + (A_8_8 * lam_k4_8);
(* Backward Costate Step k=2 *)
lam_k2_1 := Q_w_1 * (x_k2_1 - x_ref_k2_1) + (A_1_1 * lam_k3_1) + (A_2_1 * lam_k3_2) + (A_3_1 * lam_k3_3) + (A_4_1 * lam_k3_4) + (A_5_1 * lam_k3_5) + (A_6_1 * lam_k3_6) + (A_7_1 * lam_k3_7) + (A_8_1 * lam_k3_8);
lam_k2_2 := Q_w_2 * (x_k2_2 - x_ref_k2_2) + (A_1_2 * lam_k3_1) + (A_2_2 * lam_k3_2) + (A_3_2 * lam_k3_3) + (A_4_2 * lam_k3_4) + (A_5_2 * lam_k3_5) + (A_6_2 * lam_k3_6) + (A_7_2 * lam_k3_7) + (A_8_2 * lam_k3_8);
lam_k2_3 := Q_w_3 * (x_k2_3 - x_ref_k2_3) + (A_1_3 * lam_k3_1) + (A_2_3 * lam_k3_2) + (A_3_3 * lam_k3_3) + (A_4_3 * lam_k3_4) + (A_5_3 * lam_k3_5) + (A_6_3 * lam_k3_6) + (A_7_3 * lam_k3_7) + (A_8_3 * lam_k3_8);
lam_k2_4 := Q_w_4 * (x_k2_4 - x_ref_k2_4) + (A_1_4 * lam_k3_1) + (A_2_4 * lam_k3_2) + (A_3_4 * lam_k3_3) + (A_4_4 * lam_k3_4) + (A_5_4 * lam_k3_5) + (A_6_4 * lam_k3_6) + (A_7_4 * lam_k3_7) + (A_8_4 * lam_k3_8);
lam_k2_5 := Q_w_5 * (x_k2_5 - x_ref_k2_5) + (A_1_5 * lam_k3_1) + (A_2_5 * lam_k3_2) + (A_3_5 * lam_k3_3) + (A_4_5 * lam_k3_4) + (A_5_5 * lam_k3_5) + (A_6_5 * lam_k3_6) + (A_7_5 * lam_k3_7) + (A_8_5 * lam_k3_8);
lam_k2_6 := Q_w_6 * (x_k2_6 - x_ref_k2_6) + (A_1_6 * lam_k3_1) + (A_2_6 * lam_k3_2) + (A_3_6 * lam_k3_3) + (A_4_6 * lam_k3_4) + (A_5_6 * lam_k3_5) + (A_6_6 * lam_k3_6) + (A_7_6 * lam_k3_7) + (A_8_6 * lam_k3_8);
lam_k2_7 := Q_w_7 * (x_k2_7 - x_ref_k2_7) + (A_1_7 * lam_k3_1) + (A_2_7 * lam_k3_2) + (A_3_7 * lam_k3_3) + (A_4_7 * lam_k3_4) + (A_5_7 * lam_k3_5) + (A_6_7 * lam_k3_6) + (A_7_7 * lam_k3_7) + (A_8_7 * lam_k3_8);
lam_k2_8 := Q_w_8 * (x_k2_8 - x_ref_k2_8) + (A_1_8 * lam_k3_1) + (A_2_8 * lam_k3_2) + (A_3_8 * lam_k3_3) + (A_4_8 * lam_k3_4) + (A_5_8 * lam_k3_5) + (A_6_8 * lam_k3_6) + (A_7_8 * lam_k3_7) + (A_8_8 * lam_k3_8);
(* Backward Costate Step k=1 *)
lam_k1_1 := Q_w_1 * (x_k1_1 - x_ref_k1_1) + (A_1_1 * lam_k2_1) + (A_2_1 * lam_k2_2) + (A_3_1 * lam_k2_3) + (A_4_1 * lam_k2_4) + (A_5_1 * lam_k2_5) + (A_6_1 * lam_k2_6) + (A_7_1 * lam_k2_7) + (A_8_1 * lam_k2_8);
lam_k1_2 := Q_w_2 * (x_k1_2 - x_ref_k1_2) + (A_1_2 * lam_k2_1) + (A_2_2 * lam_k2_2) + (A_3_2 * lam_k2_3) + (A_4_2 * lam_k2_4) + (A_5_2 * lam_k2_5) + (A_6_2 * lam_k2_6) + (A_7_2 * lam_k2_7) + (A_8_2 * lam_k2_8);
lam_k1_3 := Q_w_3 * (x_k1_3 - x_ref_k1_3) + (A_1_3 * lam_k2_1) + (A_2_3 * lam_k2_2) + (A_3_3 * lam_k2_3) + (A_4_3 * lam_k2_4) + (A_5_3 * lam_k2_5) + (A_6_3 * lam_k2_6) + (A_7_3 * lam_k2_7) + (A_8_3 * lam_k2_8);
lam_k1_4 := Q_w_4 * (x_k1_4 - x_ref_k1_4) + (A_1_4 * lam_k2_1) + (A_2_4 * lam_k2_2) + (A_3_4 * lam_k2_3) + (A_4_4 * lam_k2_4) + (A_5_4 * lam_k2_5) + (A_6_4 * lam_k2_6) + (A_7_4 * lam_k2_7) + (A_8_4 * lam_k2_8);
lam_k1_5 := Q_w_5 * (x_k1_5 - x_ref_k1_5) + (A_1_5 * lam_k2_1) + (A_2_5 * lam_k2_2) + (A_3_5 * lam_k2_3) + (A_4_5 * lam_k2_4) + (A_5_5 * lam_k2_5) + (A_6_5 * lam_k2_6) + (A_7_5 * lam_k2_7) + (A_8_5 * lam_k2_8);
lam_k1_6 := Q_w_6 * (x_k1_6 - x_ref_k1_6) + (A_1_6 * lam_k2_1) + (A_2_6 * lam_k2_2) + (A_3_6 * lam_k2_3) + (A_4_6 * lam_k2_4) + (A_5_6 * lam_k2_5) + (A_6_6 * lam_k2_6) + (A_7_6 * lam_k2_7) + (A_8_6 * lam_k2_8);
lam_k1_7 := Q_w_7 * (x_k1_7 - x_ref_k1_7) + (A_1_7 * lam_k2_1) + (A_2_7 * lam_k2_2) + (A_3_7 * lam_k2_3) + (A_4_7 * lam_k2_4) + (A_5_7 * lam_k2_5) + (A_6_7 * lam_k2_6) + (A_7_7 * lam_k2_7) + (A_8_7 * lam_k2_8);
lam_k1_8 := Q_w_8 * (x_k1_8 - x_ref_k1_8) + (A_1_8 * lam_k2_1) + (A_2_8 * lam_k2_2) + (A_3_8 * lam_k2_3) + (A_4_8 * lam_k2_4) + (A_5_8 * lam_k2_5) + (A_6_8 * lam_k2_6) + (A_7_8 * lam_k2_7) + (A_8_8 * lam_k2_8);
(* Backward Costate Step k=0 *)
lam_k0_1 := Q_w_1 * (x_k0_1 - x_ref_k0_1) + (A_1_1 * lam_k1_1) + (A_2_1 * lam_k1_2) + (A_3_1 * lam_k1_3) + (A_4_1 * lam_k1_4) + (A_5_1 * lam_k1_5) + (A_6_1 * lam_k1_6) + (A_7_1 * lam_k1_7) + (A_8_1 * lam_k1_8);
lam_k0_2 := Q_w_2 * (x_k0_2 - x_ref_k0_2) + (A_1_2 * lam_k1_1) + (A_2_2 * lam_k1_2) + (A_3_2 * lam_k1_3) + (A_4_2 * lam_k1_4) + (A_5_2 * lam_k1_5) + (A_6_2 * lam_k1_6) + (A_7_2 * lam_k1_7) + (A_8_2 * lam_k1_8);
lam_k0_3 := Q_w_3 * (x_k0_3 - x_ref_k0_3) + (A_1_3 * lam_k1_1) + (A_2_3 * lam_k1_2) + (A_3_3 * lam_k1_3) + (A_4_3 * lam_k1_4) + (A_5_3 * lam_k1_5) + (A_6_3 * lam_k1_6) + (A_7_3 * lam_k1_7) + (A_8_3 * lam_k1_8);
lam_k0_4 := Q_w_4 * (x_k0_4 - x_ref_k0_4) + (A_1_4 * lam_k1_1) + (A_2_4 * lam_k1_2) + (A_3_4 * lam_k1_3) + (A_4_4 * lam_k1_4) + (A_5_4 * lam_k1_5) + (A_6_4 * lam_k1_6) + (A_7_4 * lam_k1_7) + (A_8_4 * lam_k1_8);
lam_k0_5 := Q_w_5 * (x_k0_5 - x_ref_k0_5) + (A_1_5 * lam_k1_1) + (A_2_5 * lam_k1_2) + (A_3_5 * lam_k1_3) + (A_4_5 * lam_k1_4) + (A_5_5 * lam_k1_5) + (A_6_5 * lam_k1_6) + (A_7_5 * lam_k1_7) + (A_8_5 * lam_k1_8);
lam_k0_6 := Q_w_6 * (x_k0_6 - x_ref_k0_6) + (A_1_6 * lam_k1_1) + (A_2_6 * lam_k1_2) + (A_3_6 * lam_k1_3) + (A_4_6 * lam_k1_4) + (A_5_6 * lam_k1_5) + (A_6_6 * lam_k1_6) + (A_7_6 * lam_k1_7) + (A_8_6 * lam_k1_8);
lam_k0_7 := Q_w_7 * (x_k0_7 - x_ref_k0_7) + (A_1_7 * lam_k1_1) + (A_2_7 * lam_k1_2) + (A_3_7 * lam_k1_3) + (A_4_7 * lam_k1_4) + (A_5_7 * lam_k1_5) + (A_6_7 * lam_k1_6) + (A_7_7 * lam_k1_7) + (A_8_7 * lam_k1_8);
lam_k0_8 := Q_w_8 * (x_k0_8 - x_ref_k0_8) + (A_1_8 * lam_k1_1) + (A_2_8 * lam_k1_2) + (A_3_8 * lam_k1_3) + (A_4_8 * lam_k1_4) + (A_5_8 * lam_k1_5) + (A_6_8 * lam_k1_6) + (A_7_8 * lam_k1_7) + (A_8_8 * lam_k1_8);

(* --- Analytical Gradient Evaluation & Box-Constrained Projection Step k = 0 .. 7 --- *)
(* Gradient & Projection Step k=0 *)
grad_k0_1 := R_w_1 * (u_k0_1 - u_ref_k0_1) + S_w_1 * (u_k0_1 - u_act_1) + (B_1_1 * lam_k1_1) + (B_2_1 * lam_k1_2) + (B_3_1 * lam_k1_3) + (B_4_1 * lam_k1_4) + (B_5_1 * lam_k1_5) + (B_6_1 * lam_k1_6) + (B_7_1 * lam_k1_7) + (B_8_1 * lam_k1_8);
u_k0_1 := LIMIT(u_min_1, u_k0_1 - rMPC_AlphaStep * grad_k0_1, u_max_1);
grad_k0_2 := R_w_2 * (u_k0_2 - u_ref_k0_2) + S_w_2 * (u_k0_2 - u_act_2) + (B_1_2 * lam_k1_1) + (B_2_2 * lam_k1_2) + (B_3_2 * lam_k1_3) + (B_4_2 * lam_k1_4) + (B_5_2 * lam_k1_5) + (B_6_2 * lam_k1_6) + (B_7_2 * lam_k1_7) + (B_8_2 * lam_k1_8);
u_k0_2 := LIMIT(u_min_2, u_k0_2 - rMPC_AlphaStep * grad_k0_2, u_max_2);
grad_k0_3 := R_w_3 * (u_k0_3 - u_ref_k0_3) + S_w_3 * (u_k0_3 - u_act_3) + (B_1_3 * lam_k1_1) + (B_2_3 * lam_k1_2) + (B_3_3 * lam_k1_3) + (B_4_3 * lam_k1_4) + (B_5_3 * lam_k1_5) + (B_6_3 * lam_k1_6) + (B_7_3 * lam_k1_7) + (B_8_3 * lam_k1_8);
u_k0_3 := LIMIT(u_min_3, u_k0_3 - rMPC_AlphaStep * grad_k0_3, u_max_3);
grad_k0_4 := R_w_4 * (u_k0_4 - u_ref_k0_4) + S_w_4 * (u_k0_4 - u_act_4) + (B_1_4 * lam_k1_1) + (B_2_4 * lam_k1_2) + (B_3_4 * lam_k1_3) + (B_4_4 * lam_k1_4) + (B_5_4 * lam_k1_5) + (B_6_4 * lam_k1_6) + (B_7_4 * lam_k1_7) + (B_8_4 * lam_k1_8);
u_k0_4 := LIMIT(u_min_4, u_k0_4 - rMPC_AlphaStep * grad_k0_4, u_max_4);
grad_k0_5 := R_w_5 * (u_k0_5 - u_ref_k0_5) + S_w_5 * (u_k0_5 - u_act_5) + (B_1_5 * lam_k1_1) + (B_2_5 * lam_k1_2) + (B_3_5 * lam_k1_3) + (B_4_5 * lam_k1_4) + (B_5_5 * lam_k1_5) + (B_6_5 * lam_k1_6) + (B_7_5 * lam_k1_7) + (B_8_5 * lam_k1_8);
u_k0_5 := LIMIT(u_min_5, u_k0_5 - rMPC_AlphaStep * grad_k0_5, u_max_5);
grad_k0_6 := R_w_6 * (u_k0_6 - u_ref_k0_6) + S_w_6 * (u_k0_6 - u_act_6) + (B_1_6 * lam_k1_1) + (B_2_6 * lam_k1_2) + (B_3_6 * lam_k1_3) + (B_4_6 * lam_k1_4) + (B_5_6 * lam_k1_5) + (B_6_6 * lam_k1_6) + (B_7_6 * lam_k1_7) + (B_8_6 * lam_k1_8);
u_k0_6 := LIMIT(u_min_6, u_k0_6 - rMPC_AlphaStep * grad_k0_6, u_max_6);
grad_k0_7 := R_w_7 * (u_k0_7 - u_ref_k0_7) + S_w_7 * (u_k0_7 - u_act_7) + (B_1_7 * lam_k1_1) + (B_2_7 * lam_k1_2) + (B_3_7 * lam_k1_3) + (B_4_7 * lam_k1_4) + (B_5_7 * lam_k1_5) + (B_6_7 * lam_k1_6) + (B_7_7 * lam_k1_7) + (B_8_7 * lam_k1_8);
u_k0_7 := LIMIT(u_min_7, u_k0_7 - rMPC_AlphaStep * grad_k0_7, u_max_7);
grad_k0_8 := R_w_8 * (u_k0_8 - u_ref_k0_8) + S_w_8 * (u_k0_8 - u_act_8) + (B_1_8 * lam_k1_1) + (B_2_8 * lam_k1_2) + (B_3_8 * lam_k1_3) + (B_4_8 * lam_k1_4) + (B_5_8 * lam_k1_5) + (B_6_8 * lam_k1_6) + (B_7_8 * lam_k1_7) + (B_8_8 * lam_k1_8);
u_k0_8 := LIMIT(u_min_8, u_k0_8 - rMPC_AlphaStep * grad_k0_8, u_max_8);
(* Gradient & Projection Step k=1 *)
grad_k1_1 := R_w_1 * (u_k1_1 - u_ref_k1_1) + S_w_1 * (u_k1_1 - u_k0_1) + (B_1_1 * lam_k2_1) + (B_2_1 * lam_k2_2) + (B_3_1 * lam_k2_3) + (B_4_1 * lam_k2_4) + (B_5_1 * lam_k2_5) + (B_6_1 * lam_k2_6) + (B_7_1 * lam_k2_7) + (B_8_1 * lam_k2_8);
u_k1_1 := LIMIT(u_min_1, u_k1_1 - rMPC_AlphaStep * grad_k1_1, u_max_1);
grad_k1_2 := R_w_2 * (u_k1_2 - u_ref_k1_2) + S_w_2 * (u_k1_2 - u_k0_2) + (B_1_2 * lam_k2_1) + (B_2_2 * lam_k2_2) + (B_3_2 * lam_k2_3) + (B_4_2 * lam_k2_4) + (B_5_2 * lam_k2_5) + (B_6_2 * lam_k2_6) + (B_7_2 * lam_k2_7) + (B_8_2 * lam_k2_8);
u_k1_2 := LIMIT(u_min_2, u_k1_2 - rMPC_AlphaStep * grad_k1_2, u_max_2);
grad_k1_3 := R_w_3 * (u_k1_3 - u_ref_k1_3) + S_w_3 * (u_k1_3 - u_k0_3) + (B_1_3 * lam_k2_1) + (B_2_3 * lam_k2_2) + (B_3_3 * lam_k2_3) + (B_4_3 * lam_k2_4) + (B_5_3 * lam_k2_5) + (B_6_3 * lam_k2_6) + (B_7_3 * lam_k2_7) + (B_8_3 * lam_k2_8);
u_k1_3 := LIMIT(u_min_3, u_k1_3 - rMPC_AlphaStep * grad_k1_3, u_max_3);
grad_k1_4 := R_w_4 * (u_k1_4 - u_ref_k1_4) + S_w_4 * (u_k1_4 - u_k0_4) + (B_1_4 * lam_k2_1) + (B_2_4 * lam_k2_2) + (B_3_4 * lam_k2_3) + (B_4_4 * lam_k2_4) + (B_5_4 * lam_k2_5) + (B_6_4 * lam_k2_6) + (B_7_4 * lam_k2_7) + (B_8_4 * lam_k2_8);
u_k1_4 := LIMIT(u_min_4, u_k1_4 - rMPC_AlphaStep * grad_k1_4, u_max_4);
grad_k1_5 := R_w_5 * (u_k1_5 - u_ref_k1_5) + S_w_5 * (u_k1_5 - u_k0_5) + (B_1_5 * lam_k2_1) + (B_2_5 * lam_k2_2) + (B_3_5 * lam_k2_3) + (B_4_5 * lam_k2_4) + (B_5_5 * lam_k2_5) + (B_6_5 * lam_k2_6) + (B_7_5 * lam_k2_7) + (B_8_5 * lam_k2_8);
u_k1_5 := LIMIT(u_min_5, u_k1_5 - rMPC_AlphaStep * grad_k1_5, u_max_5);
grad_k1_6 := R_w_6 * (u_k1_6 - u_ref_k1_6) + S_w_6 * (u_k1_6 - u_k0_6) + (B_1_6 * lam_k2_1) + (B_2_6 * lam_k2_2) + (B_3_6 * lam_k2_3) + (B_4_6 * lam_k2_4) + (B_5_6 * lam_k2_5) + (B_6_6 * lam_k2_6) + (B_7_6 * lam_k2_7) + (B_8_6 * lam_k2_8);
u_k1_6 := LIMIT(u_min_6, u_k1_6 - rMPC_AlphaStep * grad_k1_6, u_max_6);
grad_k1_7 := R_w_7 * (u_k1_7 - u_ref_k1_7) + S_w_7 * (u_k1_7 - u_k0_7) + (B_1_7 * lam_k2_1) + (B_2_7 * lam_k2_2) + (B_3_7 * lam_k2_3) + (B_4_7 * lam_k2_4) + (B_5_7 * lam_k2_5) + (B_6_7 * lam_k2_6) + (B_7_7 * lam_k2_7) + (B_8_7 * lam_k2_8);
u_k1_7 := LIMIT(u_min_7, u_k1_7 - rMPC_AlphaStep * grad_k1_7, u_max_7);
grad_k1_8 := R_w_8 * (u_k1_8 - u_ref_k1_8) + S_w_8 * (u_k1_8 - u_k0_8) + (B_1_8 * lam_k2_1) + (B_2_8 * lam_k2_2) + (B_3_8 * lam_k2_3) + (B_4_8 * lam_k2_4) + (B_5_8 * lam_k2_5) + (B_6_8 * lam_k2_6) + (B_7_8 * lam_k2_7) + (B_8_8 * lam_k2_8);
u_k1_8 := LIMIT(u_min_8, u_k1_8 - rMPC_AlphaStep * grad_k1_8, u_max_8);
(* Gradient & Projection Step k=2 *)
grad_k2_1 := R_w_1 * (u_k2_1 - u_ref_k2_1) + S_w_1 * (u_k2_1 - u_k1_1) + (B_1_1 * lam_k3_1) + (B_2_1 * lam_k3_2) + (B_3_1 * lam_k3_3) + (B_4_1 * lam_k3_4) + (B_5_1 * lam_k3_5) + (B_6_1 * lam_k3_6) + (B_7_1 * lam_k3_7) + (B_8_1 * lam_k3_8);
u_k2_1 := LIMIT(u_min_1, u_k2_1 - rMPC_AlphaStep * grad_k2_1, u_max_1);
grad_k2_2 := R_w_2 * (u_k2_2 - u_ref_k2_2) + S_w_2 * (u_k2_2 - u_k1_2) + (B_1_2 * lam_k3_1) + (B_2_2 * lam_k3_2) + (B_3_2 * lam_k3_3) + (B_4_2 * lam_k3_4) + (B_5_2 * lam_k3_5) + (B_6_2 * lam_k3_6) + (B_7_2 * lam_k3_7) + (B_8_2 * lam_k3_8);
u_k2_2 := LIMIT(u_min_2, u_k2_2 - rMPC_AlphaStep * grad_k2_2, u_max_2);
grad_k2_3 := R_w_3 * (u_k2_3 - u_ref_k2_3) + S_w_3 * (u_k2_3 - u_k1_3) + (B_1_3 * lam_k3_1) + (B_2_3 * lam_k3_2) + (B_3_3 * lam_k3_3) + (B_4_3 * lam_k3_4) + (B_5_3 * lam_k3_5) + (B_6_3 * lam_k3_6) + (B_7_3 * lam_k3_7) + (B_8_3 * lam_k3_8);
u_k2_3 := LIMIT(u_min_3, u_k2_3 - rMPC_AlphaStep * grad_k2_3, u_max_3);
grad_k2_4 := R_w_4 * (u_k2_4 - u_ref_k2_4) + S_w_4 * (u_k2_4 - u_k1_4) + (B_1_4 * lam_k3_1) + (B_2_4 * lam_k3_2) + (B_3_4 * lam_k3_3) + (B_4_4 * lam_k3_4) + (B_5_4 * lam_k3_5) + (B_6_4 * lam_k3_6) + (B_7_4 * lam_k3_7) + (B_8_4 * lam_k3_8);
u_k2_4 := LIMIT(u_min_4, u_k2_4 - rMPC_AlphaStep * grad_k2_4, u_max_4);
grad_k2_5 := R_w_5 * (u_k2_5 - u_ref_k2_5) + S_w_5 * (u_k2_5 - u_k1_5) + (B_1_5 * lam_k3_1) + (B_2_5 * lam_k3_2) + (B_3_5 * lam_k3_3) + (B_4_5 * lam_k3_4) + (B_5_5 * lam_k3_5) + (B_6_5 * lam_k3_6) + (B_7_5 * lam_k3_7) + (B_8_5 * lam_k3_8);
u_k2_5 := LIMIT(u_min_5, u_k2_5 - rMPC_AlphaStep * grad_k2_5, u_max_5);
grad_k2_6 := R_w_6 * (u_k2_6 - u_ref_k2_6) + S_w_6 * (u_k2_6 - u_k1_6) + (B_1_6 * lam_k3_1) + (B_2_6 * lam_k3_2) + (B_3_6 * lam_k3_3) + (B_4_6 * lam_k3_4) + (B_5_6 * lam_k3_5) + (B_6_6 * lam_k3_6) + (B_7_6 * lam_k3_7) + (B_8_6 * lam_k3_8);
u_k2_6 := LIMIT(u_min_6, u_k2_6 - rMPC_AlphaStep * grad_k2_6, u_max_6);
grad_k2_7 := R_w_7 * (u_k2_7 - u_ref_k2_7) + S_w_7 * (u_k2_7 - u_k1_7) + (B_1_7 * lam_k3_1) + (B_2_7 * lam_k3_2) + (B_3_7 * lam_k3_3) + (B_4_7 * lam_k3_4) + (B_5_7 * lam_k3_5) + (B_6_7 * lam_k3_6) + (B_7_7 * lam_k3_7) + (B_8_7 * lam_k3_8);
u_k2_7 := LIMIT(u_min_7, u_k2_7 - rMPC_AlphaStep * grad_k2_7, u_max_7);
grad_k2_8 := R_w_8 * (u_k2_8 - u_ref_k2_8) + S_w_8 * (u_k2_8 - u_k1_8) + (B_1_8 * lam_k3_1) + (B_2_8 * lam_k3_2) + (B_3_8 * lam_k3_3) + (B_4_8 * lam_k3_4) + (B_5_8 * lam_k3_5) + (B_6_8 * lam_k3_6) + (B_7_8 * lam_k3_7) + (B_8_8 * lam_k3_8);
u_k2_8 := LIMIT(u_min_8, u_k2_8 - rMPC_AlphaStep * grad_k2_8, u_max_8);
(* Gradient & Projection Step k=3 *)
grad_k3_1 := R_w_1 * (u_k3_1 - u_ref_k3_1) + S_w_1 * (u_k3_1 - u_k2_1) + (B_1_1 * lam_k4_1) + (B_2_1 * lam_k4_2) + (B_3_1 * lam_k4_3) + (B_4_1 * lam_k4_4) + (B_5_1 * lam_k4_5) + (B_6_1 * lam_k4_6) + (B_7_1 * lam_k4_7) + (B_8_1 * lam_k4_8);
u_k3_1 := LIMIT(u_min_1, u_k3_1 - rMPC_AlphaStep * grad_k3_1, u_max_1);
grad_k3_2 := R_w_2 * (u_k3_2 - u_ref_k3_2) + S_w_2 * (u_k3_2 - u_k2_2) + (B_1_2 * lam_k4_1) + (B_2_2 * lam_k4_2) + (B_3_2 * lam_k4_3) + (B_4_2 * lam_k4_4) + (B_5_2 * lam_k4_5) + (B_6_2 * lam_k4_6) + (B_7_2 * lam_k4_7) + (B_8_2 * lam_k4_8);
u_k3_2 := LIMIT(u_min_2, u_k3_2 - rMPC_AlphaStep * grad_k3_2, u_max_2);
grad_k3_3 := R_w_3 * (u_k3_3 - u_ref_k3_3) + S_w_3 * (u_k3_3 - u_k2_3) + (B_1_3 * lam_k4_1) + (B_2_3 * lam_k4_2) + (B_3_3 * lam_k4_3) + (B_4_3 * lam_k4_4) + (B_5_3 * lam_k4_5) + (B_6_3 * lam_k4_6) + (B_7_3 * lam_k4_7) + (B_8_3 * lam_k4_8);
u_k3_3 := LIMIT(u_min_3, u_k3_3 - rMPC_AlphaStep * grad_k3_3, u_max_3);
grad_k3_4 := R_w_4 * (u_k3_4 - u_ref_k3_4) + S_w_4 * (u_k3_4 - u_k2_4) + (B_1_4 * lam_k4_1) + (B_2_4 * lam_k4_2) + (B_3_4 * lam_k4_3) + (B_4_4 * lam_k4_4) + (B_5_4 * lam_k4_5) + (B_6_4 * lam_k4_6) + (B_7_4 * lam_k4_7) + (B_8_4 * lam_k4_8);
u_k3_4 := LIMIT(u_min_4, u_k3_4 - rMPC_AlphaStep * grad_k3_4, u_max_4);
grad_k3_5 := R_w_5 * (u_k3_5 - u_ref_k3_5) + S_w_5 * (u_k3_5 - u_k2_5) + (B_1_5 * lam_k4_1) + (B_2_5 * lam_k4_2) + (B_3_5 * lam_k4_3) + (B_4_5 * lam_k4_4) + (B_5_5 * lam_k4_5) + (B_6_5 * lam_k4_6) + (B_7_5 * lam_k4_7) + (B_8_5 * lam_k4_8);
u_k3_5 := LIMIT(u_min_5, u_k3_5 - rMPC_AlphaStep * grad_k3_5, u_max_5);
grad_k3_6 := R_w_6 * (u_k3_6 - u_ref_k3_6) + S_w_6 * (u_k3_6 - u_k2_6) + (B_1_6 * lam_k4_1) + (B_2_6 * lam_k4_2) + (B_3_6 * lam_k4_3) + (B_4_6 * lam_k4_4) + (B_5_6 * lam_k4_5) + (B_6_6 * lam_k4_6) + (B_7_6 * lam_k4_7) + (B_8_6 * lam_k4_8);
u_k3_6 := LIMIT(u_min_6, u_k3_6 - rMPC_AlphaStep * grad_k3_6, u_max_6);
grad_k3_7 := R_w_7 * (u_k3_7 - u_ref_k3_7) + S_w_7 * (u_k3_7 - u_k2_7) + (B_1_7 * lam_k4_1) + (B_2_7 * lam_k4_2) + (B_3_7 * lam_k4_3) + (B_4_7 * lam_k4_4) + (B_5_7 * lam_k4_5) + (B_6_7 * lam_k4_6) + (B_7_7 * lam_k4_7) + (B_8_7 * lam_k4_8);
u_k3_7 := LIMIT(u_min_7, u_k3_7 - rMPC_AlphaStep * grad_k3_7, u_max_7);
grad_k3_8 := R_w_8 * (u_k3_8 - u_ref_k3_8) + S_w_8 * (u_k3_8 - u_k2_8) + (B_1_8 * lam_k4_1) + (B_2_8 * lam_k4_2) + (B_3_8 * lam_k4_3) + (B_4_8 * lam_k4_4) + (B_5_8 * lam_k4_5) + (B_6_8 * lam_k4_6) + (B_7_8 * lam_k4_7) + (B_8_8 * lam_k4_8);
u_k3_8 := LIMIT(u_min_8, u_k3_8 - rMPC_AlphaStep * grad_k3_8, u_max_8);
(* Gradient & Projection Step k=4 *)
grad_k4_1 := R_w_1 * (u_k4_1 - u_ref_k4_1) + S_w_1 * (u_k4_1 - u_k3_1) + (B_1_1 * lam_k5_1) + (B_2_1 * lam_k5_2) + (B_3_1 * lam_k5_3) + (B_4_1 * lam_k5_4) + (B_5_1 * lam_k5_5) + (B_6_1 * lam_k5_6) + (B_7_1 * lam_k5_7) + (B_8_1 * lam_k5_8);
u_k4_1 := LIMIT(u_min_1, u_k4_1 - rMPC_AlphaStep * grad_k4_1, u_max_1);
grad_k4_2 := R_w_2 * (u_k4_2 - u_ref_k4_2) + S_w_2 * (u_k4_2 - u_k3_2) + (B_1_2 * lam_k5_1) + (B_2_2 * lam_k5_2) + (B_3_2 * lam_k5_3) + (B_4_2 * lam_k5_4) + (B_5_2 * lam_k5_5) + (B_6_2 * lam_k5_6) + (B_7_2 * lam_k5_7) + (B_8_2 * lam_k5_8);
u_k4_2 := LIMIT(u_min_2, u_k4_2 - rMPC_AlphaStep * grad_k4_2, u_max_2);
grad_k4_3 := R_w_3 * (u_k4_3 - u_ref_k4_3) + S_w_3 * (u_k4_3 - u_k3_3) + (B_1_3 * lam_k5_1) + (B_2_3 * lam_k5_2) + (B_3_3 * lam_k5_3) + (B_4_3 * lam_k5_4) + (B_5_3 * lam_k5_5) + (B_6_3 * lam_k5_6) + (B_7_3 * lam_k5_7) + (B_8_3 * lam_k5_8);
u_k4_3 := LIMIT(u_min_3, u_k4_3 - rMPC_AlphaStep * grad_k4_3, u_max_3);
grad_k4_4 := R_w_4 * (u_k4_4 - u_ref_k4_4) + S_w_4 * (u_k4_4 - u_k3_4) + (B_1_4 * lam_k5_1) + (B_2_4 * lam_k5_2) + (B_3_4 * lam_k5_3) + (B_4_4 * lam_k5_4) + (B_5_4 * lam_k5_5) + (B_6_4 * lam_k5_6) + (B_7_4 * lam_k5_7) + (B_8_4 * lam_k5_8);
u_k4_4 := LIMIT(u_min_4, u_k4_4 - rMPC_AlphaStep * grad_k4_4, u_max_4);
grad_k4_5 := R_w_5 * (u_k4_5 - u_ref_k4_5) + S_w_5 * (u_k4_5 - u_k3_5) + (B_1_5 * lam_k5_1) + (B_2_5 * lam_k5_2) + (B_3_5 * lam_k5_3) + (B_4_5 * lam_k5_4) + (B_5_5 * lam_k5_5) + (B_6_5 * lam_k5_6) + (B_7_5 * lam_k5_7) + (B_8_5 * lam_k5_8);
u_k4_5 := LIMIT(u_min_5, u_k4_5 - rMPC_AlphaStep * grad_k4_5, u_max_5);
grad_k4_6 := R_w_6 * (u_k4_6 - u_ref_k4_6) + S_w_6 * (u_k4_6 - u_k3_6) + (B_1_6 * lam_k5_1) + (B_2_6 * lam_k5_2) + (B_3_6 * lam_k5_3) + (B_4_6 * lam_k5_4) + (B_5_6 * lam_k5_5) + (B_6_6 * lam_k5_6) + (B_7_6 * lam_k5_7) + (B_8_6 * lam_k5_8);
u_k4_6 := LIMIT(u_min_6, u_k4_6 - rMPC_AlphaStep * grad_k4_6, u_max_6);
grad_k4_7 := R_w_7 * (u_k4_7 - u_ref_k4_7) + S_w_7 * (u_k4_7 - u_k3_7) + (B_1_7 * lam_k5_1) + (B_2_7 * lam_k5_2) + (B_3_7 * lam_k5_3) + (B_4_7 * lam_k5_4) + (B_5_7 * lam_k5_5) + (B_6_7 * lam_k5_6) + (B_7_7 * lam_k5_7) + (B_8_7 * lam_k5_8);
u_k4_7 := LIMIT(u_min_7, u_k4_7 - rMPC_AlphaStep * grad_k4_7, u_max_7);
grad_k4_8 := R_w_8 * (u_k4_8 - u_ref_k4_8) + S_w_8 * (u_k4_8 - u_k3_8) + (B_1_8 * lam_k5_1) + (B_2_8 * lam_k5_2) + (B_3_8 * lam_k5_3) + (B_4_8 * lam_k5_4) + (B_5_8 * lam_k5_5) + (B_6_8 * lam_k5_6) + (B_7_8 * lam_k5_7) + (B_8_8 * lam_k5_8);
u_k4_8 := LIMIT(u_min_8, u_k4_8 - rMPC_AlphaStep * grad_k4_8, u_max_8);
(* Gradient & Projection Step k=5 *)
grad_k5_1 := R_w_1 * (u_k5_1 - u_ref_k5_1) + S_w_1 * (u_k5_1 - u_k4_1) + (B_1_1 * lam_k6_1) + (B_2_1 * lam_k6_2) + (B_3_1 * lam_k6_3) + (B_4_1 * lam_k6_4) + (B_5_1 * lam_k6_5) + (B_6_1 * lam_k6_6) + (B_7_1 * lam_k6_7) + (B_8_1 * lam_k6_8);
u_k5_1 := LIMIT(u_min_1, u_k5_1 - rMPC_AlphaStep * grad_k5_1, u_max_1);
grad_k5_2 := R_w_2 * (u_k5_2 - u_ref_k5_2) + S_w_2 * (u_k5_2 - u_k4_2) + (B_1_2 * lam_k6_1) + (B_2_2 * lam_k6_2) + (B_3_2 * lam_k6_3) + (B_4_2 * lam_k6_4) + (B_5_2 * lam_k6_5) + (B_6_2 * lam_k6_6) + (B_7_2 * lam_k6_7) + (B_8_2 * lam_k6_8);
u_k5_2 := LIMIT(u_min_2, u_k5_2 - rMPC_AlphaStep * grad_k5_2, u_max_2);
grad_k5_3 := R_w_3 * (u_k5_3 - u_ref_k5_3) + S_w_3 * (u_k5_3 - u_k4_3) + (B_1_3 * lam_k6_1) + (B_2_3 * lam_k6_2) + (B_3_3 * lam_k6_3) + (B_4_3 * lam_k6_4) + (B_5_3 * lam_k6_5) + (B_6_3 * lam_k6_6) + (B_7_3 * lam_k6_7) + (B_8_3 * lam_k6_8);
u_k5_3 := LIMIT(u_min_3, u_k5_3 - rMPC_AlphaStep * grad_k5_3, u_max_3);
grad_k5_4 := R_w_4 * (u_k5_4 - u_ref_k5_4) + S_w_4 * (u_k5_4 - u_k4_4) + (B_1_4 * lam_k6_1) + (B_2_4 * lam_k6_2) + (B_3_4 * lam_k6_3) + (B_4_4 * lam_k6_4) + (B_5_4 * lam_k6_5) + (B_6_4 * lam_k6_6) + (B_7_4 * lam_k6_7) + (B_8_4 * lam_k6_8);
u_k5_4 := LIMIT(u_min_4, u_k5_4 - rMPC_AlphaStep * grad_k5_4, u_max_4);
grad_k5_5 := R_w_5 * (u_k5_5 - u_ref_k5_5) + S_w_5 * (u_k5_5 - u_k4_5) + (B_1_5 * lam_k6_1) + (B_2_5 * lam_k6_2) + (B_3_5 * lam_k6_3) + (B_4_5 * lam_k6_4) + (B_5_5 * lam_k6_5) + (B_6_5 * lam_k6_6) + (B_7_5 * lam_k6_7) + (B_8_5 * lam_k6_8);
u_k5_5 := LIMIT(u_min_5, u_k5_5 - rMPC_AlphaStep * grad_k5_5, u_max_5);
grad_k5_6 := R_w_6 * (u_k5_6 - u_ref_k5_6) + S_w_6 * (u_k5_6 - u_k4_6) + (B_1_6 * lam_k6_1) + (B_2_6 * lam_k6_2) + (B_3_6 * lam_k6_3) + (B_4_6 * lam_k6_4) + (B_5_6 * lam_k6_5) + (B_6_6 * lam_k6_6) + (B_7_6 * lam_k6_7) + (B_8_6 * lam_k6_8);
u_k5_6 := LIMIT(u_min_6, u_k5_6 - rMPC_AlphaStep * grad_k5_6, u_max_6);
grad_k5_7 := R_w_7 * (u_k5_7 - u_ref_k5_7) + S_w_7 * (u_k5_7 - u_k4_7) + (B_1_7 * lam_k6_1) + (B_2_7 * lam_k6_2) + (B_3_7 * lam_k6_3) + (B_4_7 * lam_k6_4) + (B_5_7 * lam_k6_5) + (B_6_7 * lam_k6_6) + (B_7_7 * lam_k6_7) + (B_8_7 * lam_k6_8);
u_k5_7 := LIMIT(u_min_7, u_k5_7 - rMPC_AlphaStep * grad_k5_7, u_max_7);
grad_k5_8 := R_w_8 * (u_k5_8 - u_ref_k5_8) + S_w_8 * (u_k5_8 - u_k4_8) + (B_1_8 * lam_k6_1) + (B_2_8 * lam_k6_2) + (B_3_8 * lam_k6_3) + (B_4_8 * lam_k6_4) + (B_5_8 * lam_k6_5) + (B_6_8 * lam_k6_6) + (B_7_8 * lam_k6_7) + (B_8_8 * lam_k6_8);
u_k5_8 := LIMIT(u_min_8, u_k5_8 - rMPC_AlphaStep * grad_k5_8, u_max_8);
(* Gradient & Projection Step k=6 *)
grad_k6_1 := R_w_1 * (u_k6_1 - u_ref_k6_1) + S_w_1 * (u_k6_1 - u_k5_1) + (B_1_1 * lam_k7_1) + (B_2_1 * lam_k7_2) + (B_3_1 * lam_k7_3) + (B_4_1 * lam_k7_4) + (B_5_1 * lam_k7_5) + (B_6_1 * lam_k7_6) + (B_7_1 * lam_k7_7) + (B_8_1 * lam_k7_8);
u_k6_1 := LIMIT(u_min_1, u_k6_1 - rMPC_AlphaStep * grad_k6_1, u_max_1);
grad_k6_2 := R_w_2 * (u_k6_2 - u_ref_k6_2) + S_w_2 * (u_k6_2 - u_k5_2) + (B_1_2 * lam_k7_1) + (B_2_2 * lam_k7_2) + (B_3_2 * lam_k7_3) + (B_4_2 * lam_k7_4) + (B_5_2 * lam_k7_5) + (B_6_2 * lam_k7_6) + (B_7_2 * lam_k7_7) + (B_8_2 * lam_k7_8);
u_k6_2 := LIMIT(u_min_2, u_k6_2 - rMPC_AlphaStep * grad_k6_2, u_max_2);
grad_k6_3 := R_w_3 * (u_k6_3 - u_ref_k6_3) + S_w_3 * (u_k6_3 - u_k5_3) + (B_1_3 * lam_k7_1) + (B_2_3 * lam_k7_2) + (B_3_3 * lam_k7_3) + (B_4_3 * lam_k7_4) + (B_5_3 * lam_k7_5) + (B_6_3 * lam_k7_6) + (B_7_3 * lam_k7_7) + (B_8_3 * lam_k7_8);
u_k6_3 := LIMIT(u_min_3, u_k6_3 - rMPC_AlphaStep * grad_k6_3, u_max_3);
grad_k6_4 := R_w_4 * (u_k6_4 - u_ref_k6_4) + S_w_4 * (u_k6_4 - u_k5_4) + (B_1_4 * lam_k7_1) + (B_2_4 * lam_k7_2) + (B_3_4 * lam_k7_3) + (B_4_4 * lam_k7_4) + (B_5_4 * lam_k7_5) + (B_6_4 * lam_k7_6) + (B_7_4 * lam_k7_7) + (B_8_4 * lam_k7_8);
u_k6_4 := LIMIT(u_min_4, u_k6_4 - rMPC_AlphaStep * grad_k6_4, u_max_4);
grad_k6_5 := R_w_5 * (u_k6_5 - u_ref_k6_5) + S_w_5 * (u_k6_5 - u_k5_5) + (B_1_5 * lam_k7_1) + (B_2_5 * lam_k7_2) + (B_3_5 * lam_k7_3) + (B_4_5 * lam_k7_4) + (B_5_5 * lam_k7_5) + (B_6_5 * lam_k7_6) + (B_7_5 * lam_k7_7) + (B_8_5 * lam_k7_8);
u_k6_5 := LIMIT(u_min_5, u_k6_5 - rMPC_AlphaStep * grad_k6_5, u_max_5);
grad_k6_6 := R_w_6 * (u_k6_6 - u_ref_k6_6) + S_w_6 * (u_k6_6 - u_k5_6) + (B_1_6 * lam_k7_1) + (B_2_6 * lam_k7_2) + (B_3_6 * lam_k7_3) + (B_4_6 * lam_k7_4) + (B_5_6 * lam_k7_5) + (B_6_6 * lam_k7_6) + (B_7_6 * lam_k7_7) + (B_8_6 * lam_k7_8);
u_k6_6 := LIMIT(u_min_6, u_k6_6 - rMPC_AlphaStep * grad_k6_6, u_max_6);
grad_k6_7 := R_w_7 * (u_k6_7 - u_ref_k6_7) + S_w_7 * (u_k6_7 - u_k5_7) + (B_1_7 * lam_k7_1) + (B_2_7 * lam_k7_2) + (B_3_7 * lam_k7_3) + (B_4_7 * lam_k7_4) + (B_5_7 * lam_k7_5) + (B_6_7 * lam_k7_6) + (B_7_7 * lam_k7_7) + (B_8_7 * lam_k7_8);
u_k6_7 := LIMIT(u_min_7, u_k6_7 - rMPC_AlphaStep * grad_k6_7, u_max_7);
grad_k6_8 := R_w_8 * (u_k6_8 - u_ref_k6_8) + S_w_8 * (u_k6_8 - u_k5_8) + (B_1_8 * lam_k7_1) + (B_2_8 * lam_k7_2) + (B_3_8 * lam_k7_3) + (B_4_8 * lam_k7_4) + (B_5_8 * lam_k7_5) + (B_6_8 * lam_k7_6) + (B_7_8 * lam_k7_7) + (B_8_8 * lam_k7_8);
u_k6_8 := LIMIT(u_min_8, u_k6_8 - rMPC_AlphaStep * grad_k6_8, u_max_8);
(* Gradient & Projection Step k=7 *)
grad_k7_1 := R_w_1 * (u_k7_1 - u_ref_k7_1) + S_w_1 * (u_k7_1 - u_k6_1) + (B_1_1 * lam_k8_1) + (B_2_1 * lam_k8_2) + (B_3_1 * lam_k8_3) + (B_4_1 * lam_k8_4) + (B_5_1 * lam_k8_5) + (B_6_1 * lam_k8_6) + (B_7_1 * lam_k8_7) + (B_8_1 * lam_k8_8);
u_k7_1 := LIMIT(u_min_1, u_k7_1 - rMPC_AlphaStep * grad_k7_1, u_max_1);
grad_k7_2 := R_w_2 * (u_k7_2 - u_ref_k7_2) + S_w_2 * (u_k7_2 - u_k6_2) + (B_1_2 * lam_k8_1) + (B_2_2 * lam_k8_2) + (B_3_2 * lam_k8_3) + (B_4_2 * lam_k8_4) + (B_5_2 * lam_k8_5) + (B_6_2 * lam_k8_6) + (B_7_2 * lam_k8_7) + (B_8_2 * lam_k8_8);
u_k7_2 := LIMIT(u_min_2, u_k7_2 - rMPC_AlphaStep * grad_k7_2, u_max_2);
grad_k7_3 := R_w_3 * (u_k7_3 - u_ref_k7_3) + S_w_3 * (u_k7_3 - u_k6_3) + (B_1_3 * lam_k8_1) + (B_2_3 * lam_k8_2) + (B_3_3 * lam_k8_3) + (B_4_3 * lam_k8_4) + (B_5_3 * lam_k8_5) + (B_6_3 * lam_k8_6) + (B_7_3 * lam_k8_7) + (B_8_3 * lam_k8_8);
u_k7_3 := LIMIT(u_min_3, u_k7_3 - rMPC_AlphaStep * grad_k7_3, u_max_3);
grad_k7_4 := R_w_4 * (u_k7_4 - u_ref_k7_4) + S_w_4 * (u_k7_4 - u_k6_4) + (B_1_4 * lam_k8_1) + (B_2_4 * lam_k8_2) + (B_3_4 * lam_k8_3) + (B_4_4 * lam_k8_4) + (B_5_4 * lam_k8_5) + (B_6_4 * lam_k8_6) + (B_7_4 * lam_k8_7) + (B_8_4 * lam_k8_8);
u_k7_4 := LIMIT(u_min_4, u_k7_4 - rMPC_AlphaStep * grad_k7_4, u_max_4);
grad_k7_5 := R_w_5 * (u_k7_5 - u_ref_k7_5) + S_w_5 * (u_k7_5 - u_k6_5) + (B_1_5 * lam_k8_1) + (B_2_5 * lam_k8_2) + (B_3_5 * lam_k8_3) + (B_4_5 * lam_k8_4) + (B_5_5 * lam_k8_5) + (B_6_5 * lam_k8_6) + (B_7_5 * lam_k8_7) + (B_8_5 * lam_k8_8);
u_k7_5 := LIMIT(u_min_5, u_k7_5 - rMPC_AlphaStep * grad_k7_5, u_max_5);
grad_k7_6 := R_w_6 * (u_k7_6 - u_ref_k7_6) + S_w_6 * (u_k7_6 - u_k6_6) + (B_1_6 * lam_k8_1) + (B_2_6 * lam_k8_2) + (B_3_6 * lam_k8_3) + (B_4_6 * lam_k8_4) + (B_5_6 * lam_k8_5) + (B_6_6 * lam_k8_6) + (B_7_6 * lam_k8_7) + (B_8_6 * lam_k8_8);
u_k7_6 := LIMIT(u_min_6, u_k7_6 - rMPC_AlphaStep * grad_k7_6, u_max_6);
grad_k7_7 := R_w_7 * (u_k7_7 - u_ref_k7_7) + S_w_7 * (u_k7_7 - u_k6_7) + (B_1_7 * lam_k8_1) + (B_2_7 * lam_k8_2) + (B_3_7 * lam_k8_3) + (B_4_7 * lam_k8_4) + (B_5_7 * lam_k8_5) + (B_6_7 * lam_k8_6) + (B_7_7 * lam_k8_7) + (B_8_7 * lam_k8_8);
u_k7_7 := LIMIT(u_min_7, u_k7_7 - rMPC_AlphaStep * grad_k7_7, u_max_7);
grad_k7_8 := R_w_8 * (u_k7_8 - u_ref_k7_8) + S_w_8 * (u_k7_8 - u_k6_8) + (B_1_8 * lam_k8_1) + (B_2_8 * lam_k8_2) + (B_3_8 * lam_k8_3) + (B_4_8 * lam_k8_4) + (B_5_8 * lam_k8_5) + (B_6_8 * lam_k8_6) + (B_7_8 * lam_k8_7) + (B_8_8 * lam_k8_8);
u_k7_8 := LIMIT(u_min_8, u_k7_8 - rMPC_AlphaStep * grad_k7_8, u_max_8);

(* ============================================================================================== *)
(* 3.2.2 MPC PROJECTED GRADIENT DESCENT (PGD) ITERATION #2 OVER UNROLLED HORIZON N = 8        *)
(* ============================================================================================== *)
(* --- Forward State Prediction Rollout k = 0 .. 7 --- *)
(* Forward Prediction Step k=0 -> k=1 *)
x_k1_1 := (A_1_1 * x_k0_1) + (A_1_2 * x_k0_2) + (A_1_3 * x_k0_3) + (A_1_4 * x_k0_4) + (A_1_5 * x_k0_5) + (A_1_6 * x_k0_6) + (A_1_7 * x_k0_7) + (A_1_8 * x_k0_8) + (B_1_1 * u_k0_1) + (B_1_2 * u_k0_2) + (B_1_3 * u_k0_3) + (B_1_4 * u_k0_4) + (B_1_5 * u_k0_5) + (B_1_6 * u_k0_6) + (B_1_7 * u_k0_7) + (B_1_8 * u_k0_8);
x_k1_2 := (A_2_1 * x_k0_1) + (A_2_2 * x_k0_2) + (A_2_3 * x_k0_3) + (A_2_4 * x_k0_4) + (A_2_5 * x_k0_5) + (A_2_6 * x_k0_6) + (A_2_7 * x_k0_7) + (A_2_8 * x_k0_8) + (B_2_1 * u_k0_1) + (B_2_2 * u_k0_2) + (B_2_3 * u_k0_3) + (B_2_4 * u_k0_4) + (B_2_5 * u_k0_5) + (B_2_6 * u_k0_6) + (B_2_7 * u_k0_7) + (B_2_8 * u_k0_8) + d_ecc_dist_1;
x_k1_3 := (A_3_1 * x_k0_1) + (A_3_2 * x_k0_2) + (A_3_3 * x_k0_3) + (A_3_4 * x_k0_4) + (A_3_5 * x_k0_5) + (A_3_6 * x_k0_6) + (A_3_7 * x_k0_7) + (A_3_8 * x_k0_8) + (B_3_1 * u_k0_1) + (B_3_2 * u_k0_2) + (B_3_3 * u_k0_3) + (B_3_4 * u_k0_4) + (B_3_5 * u_k0_5) + (B_3_6 * u_k0_6) + (B_3_7 * u_k0_7) + (B_3_8 * u_k0_8);
x_k1_4 := (A_4_1 * x_k0_1) + (A_4_2 * x_k0_2) + (A_4_3 * x_k0_3) + (A_4_4 * x_k0_4) + (A_4_5 * x_k0_5) + (A_4_6 * x_k0_6) + (A_4_7 * x_k0_7) + (A_4_8 * x_k0_8) + (B_4_1 * u_k0_1) + (B_4_2 * u_k0_2) + (B_4_3 * u_k0_3) + (B_4_4 * u_k0_4) + (B_4_5 * u_k0_5) + (B_4_6 * u_k0_6) + (B_4_7 * u_k0_7) + (B_4_8 * u_k0_8) + d_ecc_dist_3;
x_k1_5 := (A_5_1 * x_k0_1) + (A_5_2 * x_k0_2) + (A_5_3 * x_k0_3) + (A_5_4 * x_k0_4) + (A_5_5 * x_k0_5) + (A_5_6 * x_k0_6) + (A_5_7 * x_k0_7) + (A_5_8 * x_k0_8) + (B_5_1 * u_k0_1) + (B_5_2 * u_k0_2) + (B_5_3 * u_k0_3) + (B_5_4 * u_k0_4) + (B_5_5 * u_k0_5) + (B_5_6 * u_k0_6) + (B_5_7 * u_k0_7) + (B_5_8 * u_k0_8);
x_k1_6 := (A_6_1 * x_k0_1) + (A_6_2 * x_k0_2) + (A_6_3 * x_k0_3) + (A_6_4 * x_k0_4) + (A_6_5 * x_k0_5) + (A_6_6 * x_k0_6) + (A_6_7 * x_k0_7) + (A_6_8 * x_k0_8) + (B_6_1 * u_k0_1) + (B_6_2 * u_k0_2) + (B_6_3 * u_k0_3) + (B_6_4 * u_k0_4) + (B_6_5 * u_k0_5) + (B_6_6 * u_k0_6) + (B_6_7 * u_k0_7) + (B_6_8 * u_k0_8) + d_ecc_dist_5;
x_k1_7 := (A_7_1 * x_k0_1) + (A_7_2 * x_k0_2) + (A_7_3 * x_k0_3) + (A_7_4 * x_k0_4) + (A_7_5 * x_k0_5) + (A_7_6 * x_k0_6) + (A_7_7 * x_k0_7) + (A_7_8 * x_k0_8) + (B_7_1 * u_k0_1) + (B_7_2 * u_k0_2) + (B_7_3 * u_k0_3) + (B_7_4 * u_k0_4) + (B_7_5 * u_k0_5) + (B_7_6 * u_k0_6) + (B_7_7 * u_k0_7) + (B_7_8 * u_k0_8);
x_k1_8 := (A_8_1 * x_k0_1) + (A_8_2 * x_k0_2) + (A_8_3 * x_k0_3) + (A_8_4 * x_k0_4) + (A_8_5 * x_k0_5) + (A_8_6 * x_k0_6) + (A_8_7 * x_k0_7) + (A_8_8 * x_k0_8) + (B_8_1 * u_k0_1) + (B_8_2 * u_k0_2) + (B_8_3 * u_k0_3) + (B_8_4 * u_k0_4) + (B_8_5 * u_k0_5) + (B_8_6 * u_k0_6) + (B_8_7 * u_k0_7) + (B_8_8 * u_k0_8) + d_therm_dist_8;
(* Forward Prediction Step k=1 -> k=2 *)
x_k2_1 := (A_1_1 * x_k1_1) + (A_1_2 * x_k1_2) + (A_1_3 * x_k1_3) + (A_1_4 * x_k1_4) + (A_1_5 * x_k1_5) + (A_1_6 * x_k1_6) + (A_1_7 * x_k1_7) + (A_1_8 * x_k1_8) + (B_1_1 * u_k1_1) + (B_1_2 * u_k1_2) + (B_1_3 * u_k1_3) + (B_1_4 * u_k1_4) + (B_1_5 * u_k1_5) + (B_1_6 * u_k1_6) + (B_1_7 * u_k1_7) + (B_1_8 * u_k1_8);
x_k2_2 := (A_2_1 * x_k1_1) + (A_2_2 * x_k1_2) + (A_2_3 * x_k1_3) + (A_2_4 * x_k1_4) + (A_2_5 * x_k1_5) + (A_2_6 * x_k1_6) + (A_2_7 * x_k1_7) + (A_2_8 * x_k1_8) + (B_2_1 * u_k1_1) + (B_2_2 * u_k1_2) + (B_2_3 * u_k1_3) + (B_2_4 * u_k1_4) + (B_2_5 * u_k1_5) + (B_2_6 * u_k1_6) + (B_2_7 * u_k1_7) + (B_2_8 * u_k1_8) + d_ecc_dist_1;
x_k2_3 := (A_3_1 * x_k1_1) + (A_3_2 * x_k1_2) + (A_3_3 * x_k1_3) + (A_3_4 * x_k1_4) + (A_3_5 * x_k1_5) + (A_3_6 * x_k1_6) + (A_3_7 * x_k1_7) + (A_3_8 * x_k1_8) + (B_3_1 * u_k1_1) + (B_3_2 * u_k1_2) + (B_3_3 * u_k1_3) + (B_3_4 * u_k1_4) + (B_3_5 * u_k1_5) + (B_3_6 * u_k1_6) + (B_3_7 * u_k1_7) + (B_3_8 * u_k1_8);
x_k2_4 := (A_4_1 * x_k1_1) + (A_4_2 * x_k1_2) + (A_4_3 * x_k1_3) + (A_4_4 * x_k1_4) + (A_4_5 * x_k1_5) + (A_4_6 * x_k1_6) + (A_4_7 * x_k1_7) + (A_4_8 * x_k1_8) + (B_4_1 * u_k1_1) + (B_4_2 * u_k1_2) + (B_4_3 * u_k1_3) + (B_4_4 * u_k1_4) + (B_4_5 * u_k1_5) + (B_4_6 * u_k1_6) + (B_4_7 * u_k1_7) + (B_4_8 * u_k1_8) + d_ecc_dist_3;
x_k2_5 := (A_5_1 * x_k1_1) + (A_5_2 * x_k1_2) + (A_5_3 * x_k1_3) + (A_5_4 * x_k1_4) + (A_5_5 * x_k1_5) + (A_5_6 * x_k1_6) + (A_5_7 * x_k1_7) + (A_5_8 * x_k1_8) + (B_5_1 * u_k1_1) + (B_5_2 * u_k1_2) + (B_5_3 * u_k1_3) + (B_5_4 * u_k1_4) + (B_5_5 * u_k1_5) + (B_5_6 * u_k1_6) + (B_5_7 * u_k1_7) + (B_5_8 * u_k1_8);
x_k2_6 := (A_6_1 * x_k1_1) + (A_6_2 * x_k1_2) + (A_6_3 * x_k1_3) + (A_6_4 * x_k1_4) + (A_6_5 * x_k1_5) + (A_6_6 * x_k1_6) + (A_6_7 * x_k1_7) + (A_6_8 * x_k1_8) + (B_6_1 * u_k1_1) + (B_6_2 * u_k1_2) + (B_6_3 * u_k1_3) + (B_6_4 * u_k1_4) + (B_6_5 * u_k1_5) + (B_6_6 * u_k1_6) + (B_6_7 * u_k1_7) + (B_6_8 * u_k1_8) + d_ecc_dist_5;
x_k2_7 := (A_7_1 * x_k1_1) + (A_7_2 * x_k1_2) + (A_7_3 * x_k1_3) + (A_7_4 * x_k1_4) + (A_7_5 * x_k1_5) + (A_7_6 * x_k1_6) + (A_7_7 * x_k1_7) + (A_7_8 * x_k1_8) + (B_7_1 * u_k1_1) + (B_7_2 * u_k1_2) + (B_7_3 * u_k1_3) + (B_7_4 * u_k1_4) + (B_7_5 * u_k1_5) + (B_7_6 * u_k1_6) + (B_7_7 * u_k1_7) + (B_7_8 * u_k1_8);
x_k2_8 := (A_8_1 * x_k1_1) + (A_8_2 * x_k1_2) + (A_8_3 * x_k1_3) + (A_8_4 * x_k1_4) + (A_8_5 * x_k1_5) + (A_8_6 * x_k1_6) + (A_8_7 * x_k1_7) + (A_8_8 * x_k1_8) + (B_8_1 * u_k1_1) + (B_8_2 * u_k1_2) + (B_8_3 * u_k1_3) + (B_8_4 * u_k1_4) + (B_8_5 * u_k1_5) + (B_8_6 * u_k1_6) + (B_8_7 * u_k1_7) + (B_8_8 * u_k1_8) + d_therm_dist_8;
(* Forward Prediction Step k=2 -> k=3 *)
x_k3_1 := (A_1_1 * x_k2_1) + (A_1_2 * x_k2_2) + (A_1_3 * x_k2_3) + (A_1_4 * x_k2_4) + (A_1_5 * x_k2_5) + (A_1_6 * x_k2_6) + (A_1_7 * x_k2_7) + (A_1_8 * x_k2_8) + (B_1_1 * u_k2_1) + (B_1_2 * u_k2_2) + (B_1_3 * u_k2_3) + (B_1_4 * u_k2_4) + (B_1_5 * u_k2_5) + (B_1_6 * u_k2_6) + (B_1_7 * u_k2_7) + (B_1_8 * u_k2_8);
x_k3_2 := (A_2_1 * x_k2_1) + (A_2_2 * x_k2_2) + (A_2_3 * x_k2_3) + (A_2_4 * x_k2_4) + (A_2_5 * x_k2_5) + (A_2_6 * x_k2_6) + (A_2_7 * x_k2_7) + (A_2_8 * x_k2_8) + (B_2_1 * u_k2_1) + (B_2_2 * u_k2_2) + (B_2_3 * u_k2_3) + (B_2_4 * u_k2_4) + (B_2_5 * u_k2_5) + (B_2_6 * u_k2_6) + (B_2_7 * u_k2_7) + (B_2_8 * u_k2_8) + d_ecc_dist_1;
x_k3_3 := (A_3_1 * x_k2_1) + (A_3_2 * x_k2_2) + (A_3_3 * x_k2_3) + (A_3_4 * x_k2_4) + (A_3_5 * x_k2_5) + (A_3_6 * x_k2_6) + (A_3_7 * x_k2_7) + (A_3_8 * x_k2_8) + (B_3_1 * u_k2_1) + (B_3_2 * u_k2_2) + (B_3_3 * u_k2_3) + (B_3_4 * u_k2_4) + (B_3_5 * u_k2_5) + (B_3_6 * u_k2_6) + (B_3_7 * u_k2_7) + (B_3_8 * u_k2_8);
x_k3_4 := (A_4_1 * x_k2_1) + (A_4_2 * x_k2_2) + (A_4_3 * x_k2_3) + (A_4_4 * x_k2_4) + (A_4_5 * x_k2_5) + (A_4_6 * x_k2_6) + (A_4_7 * x_k2_7) + (A_4_8 * x_k2_8) + (B_4_1 * u_k2_1) + (B_4_2 * u_k2_2) + (B_4_3 * u_k2_3) + (B_4_4 * u_k2_4) + (B_4_5 * u_k2_5) + (B_4_6 * u_k2_6) + (B_4_7 * u_k2_7) + (B_4_8 * u_k2_8) + d_ecc_dist_3;
x_k3_5 := (A_5_1 * x_k2_1) + (A_5_2 * x_k2_2) + (A_5_3 * x_k2_3) + (A_5_4 * x_k2_4) + (A_5_5 * x_k2_5) + (A_5_6 * x_k2_6) + (A_5_7 * x_k2_7) + (A_5_8 * x_k2_8) + (B_5_1 * u_k2_1) + (B_5_2 * u_k2_2) + (B_5_3 * u_k2_3) + (B_5_4 * u_k2_4) + (B_5_5 * u_k2_5) + (B_5_6 * u_k2_6) + (B_5_7 * u_k2_7) + (B_5_8 * u_k2_8);
x_k3_6 := (A_6_1 * x_k2_1) + (A_6_2 * x_k2_2) + (A_6_3 * x_k2_3) + (A_6_4 * x_k2_4) + (A_6_5 * x_k2_5) + (A_6_6 * x_k2_6) + (A_6_7 * x_k2_7) + (A_6_8 * x_k2_8) + (B_6_1 * u_k2_1) + (B_6_2 * u_k2_2) + (B_6_3 * u_k2_3) + (B_6_4 * u_k2_4) + (B_6_5 * u_k2_5) + (B_6_6 * u_k2_6) + (B_6_7 * u_k2_7) + (B_6_8 * u_k2_8) + d_ecc_dist_5;
x_k3_7 := (A_7_1 * x_k2_1) + (A_7_2 * x_k2_2) + (A_7_3 * x_k2_3) + (A_7_4 * x_k2_4) + (A_7_5 * x_k2_5) + (A_7_6 * x_k2_6) + (A_7_7 * x_k2_7) + (A_7_8 * x_k2_8) + (B_7_1 * u_k2_1) + (B_7_2 * u_k2_2) + (B_7_3 * u_k2_3) + (B_7_4 * u_k2_4) + (B_7_5 * u_k2_5) + (B_7_6 * u_k2_6) + (B_7_7 * u_k2_7) + (B_7_8 * u_k2_8);
x_k3_8 := (A_8_1 * x_k2_1) + (A_8_2 * x_k2_2) + (A_8_3 * x_k2_3) + (A_8_4 * x_k2_4) + (A_8_5 * x_k2_5) + (A_8_6 * x_k2_6) + (A_8_7 * x_k2_7) + (A_8_8 * x_k2_8) + (B_8_1 * u_k2_1) + (B_8_2 * u_k2_2) + (B_8_3 * u_k2_3) + (B_8_4 * u_k2_4) + (B_8_5 * u_k2_5) + (B_8_6 * u_k2_6) + (B_8_7 * u_k2_7) + (B_8_8 * u_k2_8) + d_therm_dist_8;
(* Forward Prediction Step k=3 -> k=4 *)
x_k4_1 := (A_1_1 * x_k3_1) + (A_1_2 * x_k3_2) + (A_1_3 * x_k3_3) + (A_1_4 * x_k3_4) + (A_1_5 * x_k3_5) + (A_1_6 * x_k3_6) + (A_1_7 * x_k3_7) + (A_1_8 * x_k3_8) + (B_1_1 * u_k3_1) + (B_1_2 * u_k3_2) + (B_1_3 * u_k3_3) + (B_1_4 * u_k3_4) + (B_1_5 * u_k3_5) + (B_1_6 * u_k3_6) + (B_1_7 * u_k3_7) + (B_1_8 * u_k3_8);
x_k4_2 := (A_2_1 * x_k3_1) + (A_2_2 * x_k3_2) + (A_2_3 * x_k3_3) + (A_2_4 * x_k3_4) + (A_2_5 * x_k3_5) + (A_2_6 * x_k3_6) + (A_2_7 * x_k3_7) + (A_2_8 * x_k3_8) + (B_2_1 * u_k3_1) + (B_2_2 * u_k3_2) + (B_2_3 * u_k3_3) + (B_2_4 * u_k3_4) + (B_2_5 * u_k3_5) + (B_2_6 * u_k3_6) + (B_2_7 * u_k3_7) + (B_2_8 * u_k3_8) + d_ecc_dist_1;
x_k4_3 := (A_3_1 * x_k3_1) + (A_3_2 * x_k3_2) + (A_3_3 * x_k3_3) + (A_3_4 * x_k3_4) + (A_3_5 * x_k3_5) + (A_3_6 * x_k3_6) + (A_3_7 * x_k3_7) + (A_3_8 * x_k3_8) + (B_3_1 * u_k3_1) + (B_3_2 * u_k3_2) + (B_3_3 * u_k3_3) + (B_3_4 * u_k3_4) + (B_3_5 * u_k3_5) + (B_3_6 * u_k3_6) + (B_3_7 * u_k3_7) + (B_3_8 * u_k3_8);
x_k4_4 := (A_4_1 * x_k3_1) + (A_4_2 * x_k3_2) + (A_4_3 * x_k3_3) + (A_4_4 * x_k3_4) + (A_4_5 * x_k3_5) + (A_4_6 * x_k3_6) + (A_4_7 * x_k3_7) + (A_4_8 * x_k3_8) + (B_4_1 * u_k3_1) + (B_4_2 * u_k3_2) + (B_4_3 * u_k3_3) + (B_4_4 * u_k3_4) + (B_4_5 * u_k3_5) + (B_4_6 * u_k3_6) + (B_4_7 * u_k3_7) + (B_4_8 * u_k3_8) + d_ecc_dist_3;
x_k4_5 := (A_5_1 * x_k3_1) + (A_5_2 * x_k3_2) + (A_5_3 * x_k3_3) + (A_5_4 * x_k3_4) + (A_5_5 * x_k3_5) + (A_5_6 * x_k3_6) + (A_5_7 * x_k3_7) + (A_5_8 * x_k3_8) + (B_5_1 * u_k3_1) + (B_5_2 * u_k3_2) + (B_5_3 * u_k3_3) + (B_5_4 * u_k3_4) + (B_5_5 * u_k3_5) + (B_5_6 * u_k3_6) + (B_5_7 * u_k3_7) + (B_5_8 * u_k3_8);
x_k4_6 := (A_6_1 * x_k3_1) + (A_6_2 * x_k3_2) + (A_6_3 * x_k3_3) + (A_6_4 * x_k3_4) + (A_6_5 * x_k3_5) + (A_6_6 * x_k3_6) + (A_6_7 * x_k3_7) + (A_6_8 * x_k3_8) + (B_6_1 * u_k3_1) + (B_6_2 * u_k3_2) + (B_6_3 * u_k3_3) + (B_6_4 * u_k3_4) + (B_6_5 * u_k3_5) + (B_6_6 * u_k3_6) + (B_6_7 * u_k3_7) + (B_6_8 * u_k3_8) + d_ecc_dist_5;
x_k4_7 := (A_7_1 * x_k3_1) + (A_7_2 * x_k3_2) + (A_7_3 * x_k3_3) + (A_7_4 * x_k3_4) + (A_7_5 * x_k3_5) + (A_7_6 * x_k3_6) + (A_7_7 * x_k3_7) + (A_7_8 * x_k3_8) + (B_7_1 * u_k3_1) + (B_7_2 * u_k3_2) + (B_7_3 * u_k3_3) + (B_7_4 * u_k3_4) + (B_7_5 * u_k3_5) + (B_7_6 * u_k3_6) + (B_7_7 * u_k3_7) + (B_7_8 * u_k3_8);
x_k4_8 := (A_8_1 * x_k3_1) + (A_8_2 * x_k3_2) + (A_8_3 * x_k3_3) + (A_8_4 * x_k3_4) + (A_8_5 * x_k3_5) + (A_8_6 * x_k3_6) + (A_8_7 * x_k3_7) + (A_8_8 * x_k3_8) + (B_8_1 * u_k3_1) + (B_8_2 * u_k3_2) + (B_8_3 * u_k3_3) + (B_8_4 * u_k3_4) + (B_8_5 * u_k3_5) + (B_8_6 * u_k3_6) + (B_8_7 * u_k3_7) + (B_8_8 * u_k3_8) + d_therm_dist_8;
(* Forward Prediction Step k=4 -> k=5 *)
x_k5_1 := (A_1_1 * x_k4_1) + (A_1_2 * x_k4_2) + (A_1_3 * x_k4_3) + (A_1_4 * x_k4_4) + (A_1_5 * x_k4_5) + (A_1_6 * x_k4_6) + (A_1_7 * x_k4_7) + (A_1_8 * x_k4_8) + (B_1_1 * u_k4_1) + (B_1_2 * u_k4_2) + (B_1_3 * u_k4_3) + (B_1_4 * u_k4_4) + (B_1_5 * u_k4_5) + (B_1_6 * u_k4_6) + (B_1_7 * u_k4_7) + (B_1_8 * u_k4_8);
x_k5_2 := (A_2_1 * x_k4_1) + (A_2_2 * x_k4_2) + (A_2_3 * x_k4_3) + (A_2_4 * x_k4_4) + (A_2_5 * x_k4_5) + (A_2_6 * x_k4_6) + (A_2_7 * x_k4_7) + (A_2_8 * x_k4_8) + (B_2_1 * u_k4_1) + (B_2_2 * u_k4_2) + (B_2_3 * u_k4_3) + (B_2_4 * u_k4_4) + (B_2_5 * u_k4_5) + (B_2_6 * u_k4_6) + (B_2_7 * u_k4_7) + (B_2_8 * u_k4_8) + d_ecc_dist_1;
x_k5_3 := (A_3_1 * x_k4_1) + (A_3_2 * x_k4_2) + (A_3_3 * x_k4_3) + (A_3_4 * x_k4_4) + (A_3_5 * x_k4_5) + (A_3_6 * x_k4_6) + (A_3_7 * x_k4_7) + (A_3_8 * x_k4_8) + (B_3_1 * u_k4_1) + (B_3_2 * u_k4_2) + (B_3_3 * u_k4_3) + (B_3_4 * u_k4_4) + (B_3_5 * u_k4_5) + (B_3_6 * u_k4_6) + (B_3_7 * u_k4_7) + (B_3_8 * u_k4_8);
x_k5_4 := (A_4_1 * x_k4_1) + (A_4_2 * x_k4_2) + (A_4_3 * x_k4_3) + (A_4_4 * x_k4_4) + (A_4_5 * x_k4_5) + (A_4_6 * x_k4_6) + (A_4_7 * x_k4_7) + (A_4_8 * x_k4_8) + (B_4_1 * u_k4_1) + (B_4_2 * u_k4_2) + (B_4_3 * u_k4_3) + (B_4_4 * u_k4_4) + (B_4_5 * u_k4_5) + (B_4_6 * u_k4_6) + (B_4_7 * u_k4_7) + (B_4_8 * u_k4_8) + d_ecc_dist_3;
x_k5_5 := (A_5_1 * x_k4_1) + (A_5_2 * x_k4_2) + (A_5_3 * x_k4_3) + (A_5_4 * x_k4_4) + (A_5_5 * x_k4_5) + (A_5_6 * x_k4_6) + (A_5_7 * x_k4_7) + (A_5_8 * x_k4_8) + (B_5_1 * u_k4_1) + (B_5_2 * u_k4_2) + (B_5_3 * u_k4_3) + (B_5_4 * u_k4_4) + (B_5_5 * u_k4_5) + (B_5_6 * u_k4_6) + (B_5_7 * u_k4_7) + (B_5_8 * u_k4_8);
x_k5_6 := (A_6_1 * x_k4_1) + (A_6_2 * x_k4_2) + (A_6_3 * x_k4_3) + (A_6_4 * x_k4_4) + (A_6_5 * x_k4_5) + (A_6_6 * x_k4_6) + (A_6_7 * x_k4_7) + (A_6_8 * x_k4_8) + (B_6_1 * u_k4_1) + (B_6_2 * u_k4_2) + (B_6_3 * u_k4_3) + (B_6_4 * u_k4_4) + (B_6_5 * u_k4_5) + (B_6_6 * u_k4_6) + (B_6_7 * u_k4_7) + (B_6_8 * u_k4_8) + d_ecc_dist_5;
x_k5_7 := (A_7_1 * x_k4_1) + (A_7_2 * x_k4_2) + (A_7_3 * x_k4_3) + (A_7_4 * x_k4_4) + (A_7_5 * x_k4_5) + (A_7_6 * x_k4_6) + (A_7_7 * x_k4_7) + (A_7_8 * x_k4_8) + (B_7_1 * u_k4_1) + (B_7_2 * u_k4_2) + (B_7_3 * u_k4_3) + (B_7_4 * u_k4_4) + (B_7_5 * u_k4_5) + (B_7_6 * u_k4_6) + (B_7_7 * u_k4_7) + (B_7_8 * u_k4_8);
x_k5_8 := (A_8_1 * x_k4_1) + (A_8_2 * x_k4_2) + (A_8_3 * x_k4_3) + (A_8_4 * x_k4_4) + (A_8_5 * x_k4_5) + (A_8_6 * x_k4_6) + (A_8_7 * x_k4_7) + (A_8_8 * x_k4_8) + (B_8_1 * u_k4_1) + (B_8_2 * u_k4_2) + (B_8_3 * u_k4_3) + (B_8_4 * u_k4_4) + (B_8_5 * u_k4_5) + (B_8_6 * u_k4_6) + (B_8_7 * u_k4_7) + (B_8_8 * u_k4_8) + d_therm_dist_8;
(* Forward Prediction Step k=5 -> k=6 *)
x_k6_1 := (A_1_1 * x_k5_1) + (A_1_2 * x_k5_2) + (A_1_3 * x_k5_3) + (A_1_4 * x_k5_4) + (A_1_5 * x_k5_5) + (A_1_6 * x_k5_6) + (A_1_7 * x_k5_7) + (A_1_8 * x_k5_8) + (B_1_1 * u_k5_1) + (B_1_2 * u_k5_2) + (B_1_3 * u_k5_3) + (B_1_4 * u_k5_4) + (B_1_5 * u_k5_5) + (B_1_6 * u_k5_6) + (B_1_7 * u_k5_7) + (B_1_8 * u_k5_8);
x_k6_2 := (A_2_1 * x_k5_1) + (A_2_2 * x_k5_2) + (A_2_3 * x_k5_3) + (A_2_4 * x_k5_4) + (A_2_5 * x_k5_5) + (A_2_6 * x_k5_6) + (A_2_7 * x_k5_7) + (A_2_8 * x_k5_8) + (B_2_1 * u_k5_1) + (B_2_2 * u_k5_2) + (B_2_3 * u_k5_3) + (B_2_4 * u_k5_4) + (B_2_5 * u_k5_5) + (B_2_6 * u_k5_6) + (B_2_7 * u_k5_7) + (B_2_8 * u_k5_8) + d_ecc_dist_1;
x_k6_3 := (A_3_1 * x_k5_1) + (A_3_2 * x_k5_2) + (A_3_3 * x_k5_3) + (A_3_4 * x_k5_4) + (A_3_5 * x_k5_5) + (A_3_6 * x_k5_6) + (A_3_7 * x_k5_7) + (A_3_8 * x_k5_8) + (B_3_1 * u_k5_1) + (B_3_2 * u_k5_2) + (B_3_3 * u_k5_3) + (B_3_4 * u_k5_4) + (B_3_5 * u_k5_5) + (B_3_6 * u_k5_6) + (B_3_7 * u_k5_7) + (B_3_8 * u_k5_8);
x_k6_4 := (A_4_1 * x_k5_1) + (A_4_2 * x_k5_2) + (A_4_3 * x_k5_3) + (A_4_4 * x_k5_4) + (A_4_5 * x_k5_5) + (A_4_6 * x_k5_6) + (A_4_7 * x_k5_7) + (A_4_8 * x_k5_8) + (B_4_1 * u_k5_1) + (B_4_2 * u_k5_2) + (B_4_3 * u_k5_3) + (B_4_4 * u_k5_4) + (B_4_5 * u_k5_5) + (B_4_6 * u_k5_6) + (B_4_7 * u_k5_7) + (B_4_8 * u_k5_8) + d_ecc_dist_3;
x_k6_5 := (A_5_1 * x_k5_1) + (A_5_2 * x_k5_2) + (A_5_3 * x_k5_3) + (A_5_4 * x_k5_4) + (A_5_5 * x_k5_5) + (A_5_6 * x_k5_6) + (A_5_7 * x_k5_7) + (A_5_8 * x_k5_8) + (B_5_1 * u_k5_1) + (B_5_2 * u_k5_2) + (B_5_3 * u_k5_3) + (B_5_4 * u_k5_4) + (B_5_5 * u_k5_5) + (B_5_6 * u_k5_6) + (B_5_7 * u_k5_7) + (B_5_8 * u_k5_8);
x_k6_6 := (A_6_1 * x_k5_1) + (A_6_2 * x_k5_2) + (A_6_3 * x_k5_3) + (A_6_4 * x_k5_4) + (A_6_5 * x_k5_5) + (A_6_6 * x_k5_6) + (A_6_7 * x_k5_7) + (A_6_8 * x_k5_8) + (B_6_1 * u_k5_1) + (B_6_2 * u_k5_2) + (B_6_3 * u_k5_3) + (B_6_4 * u_k5_4) + (B_6_5 * u_k5_5) + (B_6_6 * u_k5_6) + (B_6_7 * u_k5_7) + (B_6_8 * u_k5_8) + d_ecc_dist_5;
x_k6_7 := (A_7_1 * x_k5_1) + (A_7_2 * x_k5_2) + (A_7_3 * x_k5_3) + (A_7_4 * x_k5_4) + (A_7_5 * x_k5_5) + (A_7_6 * x_k5_6) + (A_7_7 * x_k5_7) + (A_7_8 * x_k5_8) + (B_7_1 * u_k5_1) + (B_7_2 * u_k5_2) + (B_7_3 * u_k5_3) + (B_7_4 * u_k5_4) + (B_7_5 * u_k5_5) + (B_7_6 * u_k5_6) + (B_7_7 * u_k5_7) + (B_7_8 * u_k5_8);
x_k6_8 := (A_8_1 * x_k5_1) + (A_8_2 * x_k5_2) + (A_8_3 * x_k5_3) + (A_8_4 * x_k5_4) + (A_8_5 * x_k5_5) + (A_8_6 * x_k5_6) + (A_8_7 * x_k5_7) + (A_8_8 * x_k5_8) + (B_8_1 * u_k5_1) + (B_8_2 * u_k5_2) + (B_8_3 * u_k5_3) + (B_8_4 * u_k5_4) + (B_8_5 * u_k5_5) + (B_8_6 * u_k5_6) + (B_8_7 * u_k5_7) + (B_8_8 * u_k5_8) + d_therm_dist_8;
(* Forward Prediction Step k=6 -> k=7 *)
x_k7_1 := (A_1_1 * x_k6_1) + (A_1_2 * x_k6_2) + (A_1_3 * x_k6_3) + (A_1_4 * x_k6_4) + (A_1_5 * x_k6_5) + (A_1_6 * x_k6_6) + (A_1_7 * x_k6_7) + (A_1_8 * x_k6_8) + (B_1_1 * u_k6_1) + (B_1_2 * u_k6_2) + (B_1_3 * u_k6_3) + (B_1_4 * u_k6_4) + (B_1_5 * u_k6_5) + (B_1_6 * u_k6_6) + (B_1_7 * u_k6_7) + (B_1_8 * u_k6_8);
x_k7_2 := (A_2_1 * x_k6_1) + (A_2_2 * x_k6_2) + (A_2_3 * x_k6_3) + (A_2_4 * x_k6_4) + (A_2_5 * x_k6_5) + (A_2_6 * x_k6_6) + (A_2_7 * x_k6_7) + (A_2_8 * x_k6_8) + (B_2_1 * u_k6_1) + (B_2_2 * u_k6_2) + (B_2_3 * u_k6_3) + (B_2_4 * u_k6_4) + (B_2_5 * u_k6_5) + (B_2_6 * u_k6_6) + (B_2_7 * u_k6_7) + (B_2_8 * u_k6_8) + d_ecc_dist_1;
x_k7_3 := (A_3_1 * x_k6_1) + (A_3_2 * x_k6_2) + (A_3_3 * x_k6_3) + (A_3_4 * x_k6_4) + (A_3_5 * x_k6_5) + (A_3_6 * x_k6_6) + (A_3_7 * x_k6_7) + (A_3_8 * x_k6_8) + (B_3_1 * u_k6_1) + (B_3_2 * u_k6_2) + (B_3_3 * u_k6_3) + (B_3_4 * u_k6_4) + (B_3_5 * u_k6_5) + (B_3_6 * u_k6_6) + (B_3_7 * u_k6_7) + (B_3_8 * u_k6_8);
x_k7_4 := (A_4_1 * x_k6_1) + (A_4_2 * x_k6_2) + (A_4_3 * x_k6_3) + (A_4_4 * x_k6_4) + (A_4_5 * x_k6_5) + (A_4_6 * x_k6_6) + (A_4_7 * x_k6_7) + (A_4_8 * x_k6_8) + (B_4_1 * u_k6_1) + (B_4_2 * u_k6_2) + (B_4_3 * u_k6_3) + (B_4_4 * u_k6_4) + (B_4_5 * u_k6_5) + (B_4_6 * u_k6_6) + (B_4_7 * u_k6_7) + (B_4_8 * u_k6_8) + d_ecc_dist_3;
x_k7_5 := (A_5_1 * x_k6_1) + (A_5_2 * x_k6_2) + (A_5_3 * x_k6_3) + (A_5_4 * x_k6_4) + (A_5_5 * x_k6_5) + (A_5_6 * x_k6_6) + (A_5_7 * x_k6_7) + (A_5_8 * x_k6_8) + (B_5_1 * u_k6_1) + (B_5_2 * u_k6_2) + (B_5_3 * u_k6_3) + (B_5_4 * u_k6_4) + (B_5_5 * u_k6_5) + (B_5_6 * u_k6_6) + (B_5_7 * u_k6_7) + (B_5_8 * u_k6_8);
x_k7_6 := (A_6_1 * x_k6_1) + (A_6_2 * x_k6_2) + (A_6_3 * x_k6_3) + (A_6_4 * x_k6_4) + (A_6_5 * x_k6_5) + (A_6_6 * x_k6_6) + (A_6_7 * x_k6_7) + (A_6_8 * x_k6_8) + (B_6_1 * u_k6_1) + (B_6_2 * u_k6_2) + (B_6_3 * u_k6_3) + (B_6_4 * u_k6_4) + (B_6_5 * u_k6_5) + (B_6_6 * u_k6_6) + (B_6_7 * u_k6_7) + (B_6_8 * u_k6_8) + d_ecc_dist_5;
x_k7_7 := (A_7_1 * x_k6_1) + (A_7_2 * x_k6_2) + (A_7_3 * x_k6_3) + (A_7_4 * x_k6_4) + (A_7_5 * x_k6_5) + (A_7_6 * x_k6_6) + (A_7_7 * x_k6_7) + (A_7_8 * x_k6_8) + (B_7_1 * u_k6_1) + (B_7_2 * u_k6_2) + (B_7_3 * u_k6_3) + (B_7_4 * u_k6_4) + (B_7_5 * u_k6_5) + (B_7_6 * u_k6_6) + (B_7_7 * u_k6_7) + (B_7_8 * u_k6_8);
x_k7_8 := (A_8_1 * x_k6_1) + (A_8_2 * x_k6_2) + (A_8_3 * x_k6_3) + (A_8_4 * x_k6_4) + (A_8_5 * x_k6_5) + (A_8_6 * x_k6_6) + (A_8_7 * x_k6_7) + (A_8_8 * x_k6_8) + (B_8_1 * u_k6_1) + (B_8_2 * u_k6_2) + (B_8_3 * u_k6_3) + (B_8_4 * u_k6_4) + (B_8_5 * u_k6_5) + (B_8_6 * u_k6_6) + (B_8_7 * u_k6_7) + (B_8_8 * u_k6_8) + d_therm_dist_8;
(* Forward Prediction Step k=7 -> k=8 *)
x_k8_1 := (A_1_1 * x_k7_1) + (A_1_2 * x_k7_2) + (A_1_3 * x_k7_3) + (A_1_4 * x_k7_4) + (A_1_5 * x_k7_5) + (A_1_6 * x_k7_6) + (A_1_7 * x_k7_7) + (A_1_8 * x_k7_8) + (B_1_1 * u_k7_1) + (B_1_2 * u_k7_2) + (B_1_3 * u_k7_3) + (B_1_4 * u_k7_4) + (B_1_5 * u_k7_5) + (B_1_6 * u_k7_6) + (B_1_7 * u_k7_7) + (B_1_8 * u_k7_8);
x_k8_2 := (A_2_1 * x_k7_1) + (A_2_2 * x_k7_2) + (A_2_3 * x_k7_3) + (A_2_4 * x_k7_4) + (A_2_5 * x_k7_5) + (A_2_6 * x_k7_6) + (A_2_7 * x_k7_7) + (A_2_8 * x_k7_8) + (B_2_1 * u_k7_1) + (B_2_2 * u_k7_2) + (B_2_3 * u_k7_3) + (B_2_4 * u_k7_4) + (B_2_5 * u_k7_5) + (B_2_6 * u_k7_6) + (B_2_7 * u_k7_7) + (B_2_8 * u_k7_8) + d_ecc_dist_1;
x_k8_3 := (A_3_1 * x_k7_1) + (A_3_2 * x_k7_2) + (A_3_3 * x_k7_3) + (A_3_4 * x_k7_4) + (A_3_5 * x_k7_5) + (A_3_6 * x_k7_6) + (A_3_7 * x_k7_7) + (A_3_8 * x_k7_8) + (B_3_1 * u_k7_1) + (B_3_2 * u_k7_2) + (B_3_3 * u_k7_3) + (B_3_4 * u_k7_4) + (B_3_5 * u_k7_5) + (B_3_6 * u_k7_6) + (B_3_7 * u_k7_7) + (B_3_8 * u_k7_8);
x_k8_4 := (A_4_1 * x_k7_1) + (A_4_2 * x_k7_2) + (A_4_3 * x_k7_3) + (A_4_4 * x_k7_4) + (A_4_5 * x_k7_5) + (A_4_6 * x_k7_6) + (A_4_7 * x_k7_7) + (A_4_8 * x_k7_8) + (B_4_1 * u_k7_1) + (B_4_2 * u_k7_2) + (B_4_3 * u_k7_3) + (B_4_4 * u_k7_4) + (B_4_5 * u_k7_5) + (B_4_6 * u_k7_6) + (B_4_7 * u_k7_7) + (B_4_8 * u_k7_8) + d_ecc_dist_3;
x_k8_5 := (A_5_1 * x_k7_1) + (A_5_2 * x_k7_2) + (A_5_3 * x_k7_3) + (A_5_4 * x_k7_4) + (A_5_5 * x_k7_5) + (A_5_6 * x_k7_6) + (A_5_7 * x_k7_7) + (A_5_8 * x_k7_8) + (B_5_1 * u_k7_1) + (B_5_2 * u_k7_2) + (B_5_3 * u_k7_3) + (B_5_4 * u_k7_4) + (B_5_5 * u_k7_5) + (B_5_6 * u_k7_6) + (B_5_7 * u_k7_7) + (B_5_8 * u_k7_8);
x_k8_6 := (A_6_1 * x_k7_1) + (A_6_2 * x_k7_2) + (A_6_3 * x_k7_3) + (A_6_4 * x_k7_4) + (A_6_5 * x_k7_5) + (A_6_6 * x_k7_6) + (A_6_7 * x_k7_7) + (A_6_8 * x_k7_8) + (B_6_1 * u_k7_1) + (B_6_2 * u_k7_2) + (B_6_3 * u_k7_3) + (B_6_4 * u_k7_4) + (B_6_5 * u_k7_5) + (B_6_6 * u_k7_6) + (B_6_7 * u_k7_7) + (B_6_8 * u_k7_8) + d_ecc_dist_5;
x_k8_7 := (A_7_1 * x_k7_1) + (A_7_2 * x_k7_2) + (A_7_3 * x_k7_3) + (A_7_4 * x_k7_4) + (A_7_5 * x_k7_5) + (A_7_6 * x_k7_6) + (A_7_7 * x_k7_7) + (A_7_8 * x_k7_8) + (B_7_1 * u_k7_1) + (B_7_2 * u_k7_2) + (B_7_3 * u_k7_3) + (B_7_4 * u_k7_4) + (B_7_5 * u_k7_5) + (B_7_6 * u_k7_6) + (B_7_7 * u_k7_7) + (B_7_8 * u_k7_8);
x_k8_8 := (A_8_1 * x_k7_1) + (A_8_2 * x_k7_2) + (A_8_3 * x_k7_3) + (A_8_4 * x_k7_4) + (A_8_5 * x_k7_5) + (A_8_6 * x_k7_6) + (A_8_7 * x_k7_7) + (A_8_8 * x_k7_8) + (B_8_1 * u_k7_1) + (B_8_2 * u_k7_2) + (B_8_3 * u_k7_3) + (B_8_4 * u_k7_4) + (B_8_5 * u_k7_5) + (B_8_6 * u_k7_6) + (B_8_7 * u_k7_7) + (B_8_8 * u_k7_8) + d_therm_dist_8;

(* --- Terminal Costate Boundary Condition lam_k8 = P * (x_k8 - x_ref_k8) --- *)
lam_k8_1 := P_w_1 * (x_k8_1 - x_ref_k8_1);
lam_k8_2 := P_w_2 * (x_k8_2 - x_ref_k8_2);
lam_k8_3 := P_w_3 * (x_k8_3 - x_ref_k8_3);
lam_k8_4 := P_w_4 * (x_k8_4 - x_ref_k8_4);
lam_k8_5 := P_w_5 * (x_k8_5 - x_ref_k8_5);
lam_k8_6 := P_w_6 * (x_k8_6 - x_ref_k8_6);
lam_k8_7 := P_w_7 * (x_k8_7 - x_ref_k8_7);
lam_k8_8 := P_w_8 * (x_k8_8 - x_ref_k8_8);

(* --- Backward Adjoint Costate Rollout k = 7 DOWNTO 0: lam_k = Q*(x_k - x_ref_k) + A^T * lam_k+1 --- *)
(* Backward Costate Step k=7 *)
lam_k7_1 := Q_w_1 * (x_k7_1 - x_ref_k7_1) + (A_1_1 * lam_k8_1) + (A_2_1 * lam_k8_2) + (A_3_1 * lam_k8_3) + (A_4_1 * lam_k8_4) + (A_5_1 * lam_k8_5) + (A_6_1 * lam_k8_6) + (A_7_1 * lam_k8_7) + (A_8_1 * lam_k8_8);
lam_k7_2 := Q_w_2 * (x_k7_2 - x_ref_k7_2) + (A_1_2 * lam_k8_1) + (A_2_2 * lam_k8_2) + (A_3_2 * lam_k8_3) + (A_4_2 * lam_k8_4) + (A_5_2 * lam_k8_5) + (A_6_2 * lam_k8_6) + (A_7_2 * lam_k8_7) + (A_8_2 * lam_k8_8);
lam_k7_3 := Q_w_3 * (x_k7_3 - x_ref_k7_3) + (A_1_3 * lam_k8_1) + (A_2_3 * lam_k8_2) + (A_3_3 * lam_k8_3) + (A_4_3 * lam_k8_4) + (A_5_3 * lam_k8_5) + (A_6_3 * lam_k8_6) + (A_7_3 * lam_k8_7) + (A_8_3 * lam_k8_8);
lam_k7_4 := Q_w_4 * (x_k7_4 - x_ref_k7_4) + (A_1_4 * lam_k8_1) + (A_2_4 * lam_k8_2) + (A_3_4 * lam_k8_3) + (A_4_4 * lam_k8_4) + (A_5_4 * lam_k8_5) + (A_6_4 * lam_k8_6) + (A_7_4 * lam_k8_7) + (A_8_4 * lam_k8_8);
lam_k7_5 := Q_w_5 * (x_k7_5 - x_ref_k7_5) + (A_1_5 * lam_k8_1) + (A_2_5 * lam_k8_2) + (A_3_5 * lam_k8_3) + (A_4_5 * lam_k8_4) + (A_5_5 * lam_k8_5) + (A_6_5 * lam_k8_6) + (A_7_5 * lam_k8_7) + (A_8_5 * lam_k8_8);
lam_k7_6 := Q_w_6 * (x_k7_6 - x_ref_k7_6) + (A_1_6 * lam_k8_1) + (A_2_6 * lam_k8_2) + (A_3_6 * lam_k8_3) + (A_4_6 * lam_k8_4) + (A_5_6 * lam_k8_5) + (A_6_6 * lam_k8_6) + (A_7_6 * lam_k8_7) + (A_8_6 * lam_k8_8);
lam_k7_7 := Q_w_7 * (x_k7_7 - x_ref_k7_7) + (A_1_7 * lam_k8_1) + (A_2_7 * lam_k8_2) + (A_3_7 * lam_k8_3) + (A_4_7 * lam_k8_4) + (A_5_7 * lam_k8_5) + (A_6_7 * lam_k8_6) + (A_7_7 * lam_k8_7) + (A_8_7 * lam_k8_8);
lam_k7_8 := Q_w_8 * (x_k7_8 - x_ref_k7_8) + (A_1_8 * lam_k8_1) + (A_2_8 * lam_k8_2) + (A_3_8 * lam_k8_3) + (A_4_8 * lam_k8_4) + (A_5_8 * lam_k8_5) + (A_6_8 * lam_k8_6) + (A_7_8 * lam_k8_7) + (A_8_8 * lam_k8_8);
(* Backward Costate Step k=6 *)
lam_k6_1 := Q_w_1 * (x_k6_1 - x_ref_k6_1) + (A_1_1 * lam_k7_1) + (A_2_1 * lam_k7_2) + (A_3_1 * lam_k7_3) + (A_4_1 * lam_k7_4) + (A_5_1 * lam_k7_5) + (A_6_1 * lam_k7_6) + (A_7_1 * lam_k7_7) + (A_8_1 * lam_k7_8);
lam_k6_2 := Q_w_2 * (x_k6_2 - x_ref_k6_2) + (A_1_2 * lam_k7_1) + (A_2_2 * lam_k7_2) + (A_3_2 * lam_k7_3) + (A_4_2 * lam_k7_4) + (A_5_2 * lam_k7_5) + (A_6_2 * lam_k7_6) + (A_7_2 * lam_k7_7) + (A_8_2 * lam_k7_8);
lam_k6_3 := Q_w_3 * (x_k6_3 - x_ref_k6_3) + (A_1_3 * lam_k7_1) + (A_2_3 * lam_k7_2) + (A_3_3 * lam_k7_3) + (A_4_3 * lam_k7_4) + (A_5_3 * lam_k7_5) + (A_6_3 * lam_k7_6) + (A_7_3 * lam_k7_7) + (A_8_3 * lam_k7_8);
lam_k6_4 := Q_w_4 * (x_k6_4 - x_ref_k6_4) + (A_1_4 * lam_k7_1) + (A_2_4 * lam_k7_2) + (A_3_4 * lam_k7_3) + (A_4_4 * lam_k7_4) + (A_5_4 * lam_k7_5) + (A_6_4 * lam_k7_6) + (A_7_4 * lam_k7_7) + (A_8_4 * lam_k7_8);
lam_k6_5 := Q_w_5 * (x_k6_5 - x_ref_k6_5) + (A_1_5 * lam_k7_1) + (A_2_5 * lam_k7_2) + (A_3_5 * lam_k7_3) + (A_4_5 * lam_k7_4) + (A_5_5 * lam_k7_5) + (A_6_5 * lam_k7_6) + (A_7_5 * lam_k7_7) + (A_8_5 * lam_k7_8);
lam_k6_6 := Q_w_6 * (x_k6_6 - x_ref_k6_6) + (A_1_6 * lam_k7_1) + (A_2_6 * lam_k7_2) + (A_3_6 * lam_k7_3) + (A_4_6 * lam_k7_4) + (A_5_6 * lam_k7_5) + (A_6_6 * lam_k7_6) + (A_7_6 * lam_k7_7) + (A_8_6 * lam_k7_8);
lam_k6_7 := Q_w_7 * (x_k6_7 - x_ref_k6_7) + (A_1_7 * lam_k7_1) + (A_2_7 * lam_k7_2) + (A_3_7 * lam_k7_3) + (A_4_7 * lam_k7_4) + (A_5_7 * lam_k7_5) + (A_6_7 * lam_k7_6) + (A_7_7 * lam_k7_7) + (A_8_7 * lam_k7_8);
lam_k6_8 := Q_w_8 * (x_k6_8 - x_ref_k6_8) + (A_1_8 * lam_k7_1) + (A_2_8 * lam_k7_2) + (A_3_8 * lam_k7_3) + (A_4_8 * lam_k7_4) + (A_5_8 * lam_k7_5) + (A_6_8 * lam_k7_6) + (A_7_8 * lam_k7_7) + (A_8_8 * lam_k7_8);
(* Backward Costate Step k=5 *)
lam_k5_1 := Q_w_1 * (x_k5_1 - x_ref_k5_1) + (A_1_1 * lam_k6_1) + (A_2_1 * lam_k6_2) + (A_3_1 * lam_k6_3) + (A_4_1 * lam_k6_4) + (A_5_1 * lam_k6_5) + (A_6_1 * lam_k6_6) + (A_7_1 * lam_k6_7) + (A_8_1 * lam_k6_8);
lam_k5_2 := Q_w_2 * (x_k5_2 - x_ref_k5_2) + (A_1_2 * lam_k6_1) + (A_2_2 * lam_k6_2) + (A_3_2 * lam_k6_3) + (A_4_2 * lam_k6_4) + (A_5_2 * lam_k6_5) + (A_6_2 * lam_k6_6) + (A_7_2 * lam_k6_7) + (A_8_2 * lam_k6_8);
lam_k5_3 := Q_w_3 * (x_k5_3 - x_ref_k5_3) + (A_1_3 * lam_k6_1) + (A_2_3 * lam_k6_2) + (A_3_3 * lam_k6_3) + (A_4_3 * lam_k6_4) + (A_5_3 * lam_k6_5) + (A_6_3 * lam_k6_6) + (A_7_3 * lam_k6_7) + (A_8_3 * lam_k6_8);
lam_k5_4 := Q_w_4 * (x_k5_4 - x_ref_k5_4) + (A_1_4 * lam_k6_1) + (A_2_4 * lam_k6_2) + (A_3_4 * lam_k6_3) + (A_4_4 * lam_k6_4) + (A_5_4 * lam_k6_5) + (A_6_4 * lam_k6_6) + (A_7_4 * lam_k6_7) + (A_8_4 * lam_k6_8);
lam_k5_5 := Q_w_5 * (x_k5_5 - x_ref_k5_5) + (A_1_5 * lam_k6_1) + (A_2_5 * lam_k6_2) + (A_3_5 * lam_k6_3) + (A_4_5 * lam_k6_4) + (A_5_5 * lam_k6_5) + (A_6_5 * lam_k6_6) + (A_7_5 * lam_k6_7) + (A_8_5 * lam_k6_8);
lam_k5_6 := Q_w_6 * (x_k5_6 - x_ref_k5_6) + (A_1_6 * lam_k6_1) + (A_2_6 * lam_k6_2) + (A_3_6 * lam_k6_3) + (A_4_6 * lam_k6_4) + (A_5_6 * lam_k6_5) + (A_6_6 * lam_k6_6) + (A_7_6 * lam_k6_7) + (A_8_6 * lam_k6_8);
lam_k5_7 := Q_w_7 * (x_k5_7 - x_ref_k5_7) + (A_1_7 * lam_k6_1) + (A_2_7 * lam_k6_2) + (A_3_7 * lam_k6_3) + (A_4_7 * lam_k6_4) + (A_5_7 * lam_k6_5) + (A_6_7 * lam_k6_6) + (A_7_7 * lam_k6_7) + (A_8_7 * lam_k6_8);
lam_k5_8 := Q_w_8 * (x_k5_8 - x_ref_k5_8) + (A_1_8 * lam_k6_1) + (A_2_8 * lam_k6_2) + (A_3_8 * lam_k6_3) + (A_4_8 * lam_k6_4) + (A_5_8 * lam_k6_5) + (A_6_8 * lam_k6_6) + (A_7_8 * lam_k6_7) + (A_8_8 * lam_k6_8);
(* Backward Costate Step k=4 *)
lam_k4_1 := Q_w_1 * (x_k4_1 - x_ref_k4_1) + (A_1_1 * lam_k5_1) + (A_2_1 * lam_k5_2) + (A_3_1 * lam_k5_3) + (A_4_1 * lam_k5_4) + (A_5_1 * lam_k5_5) + (A_6_1 * lam_k5_6) + (A_7_1 * lam_k5_7) + (A_8_1 * lam_k5_8);
lam_k4_2 := Q_w_2 * (x_k4_2 - x_ref_k4_2) + (A_1_2 * lam_k5_1) + (A_2_2 * lam_k5_2) + (A_3_2 * lam_k5_3) + (A_4_2 * lam_k5_4) + (A_5_2 * lam_k5_5) + (A_6_2 * lam_k5_6) + (A_7_2 * lam_k5_7) + (A_8_2 * lam_k5_8);
lam_k4_3 := Q_w_3 * (x_k4_3 - x_ref_k4_3) + (A_1_3 * lam_k5_1) + (A_2_3 * lam_k5_2) + (A_3_3 * lam_k5_3) + (A_4_3 * lam_k5_4) + (A_5_3 * lam_k5_5) + (A_6_3 * lam_k5_6) + (A_7_3 * lam_k5_7) + (A_8_3 * lam_k5_8);
lam_k4_4 := Q_w_4 * (x_k4_4 - x_ref_k4_4) + (A_1_4 * lam_k5_1) + (A_2_4 * lam_k5_2) + (A_3_4 * lam_k5_3) + (A_4_4 * lam_k5_4) + (A_5_4 * lam_k5_5) + (A_6_4 * lam_k5_6) + (A_7_4 * lam_k5_7) + (A_8_4 * lam_k5_8);
lam_k4_5 := Q_w_5 * (x_k4_5 - x_ref_k4_5) + (A_1_5 * lam_k5_1) + (A_2_5 * lam_k5_2) + (A_3_5 * lam_k5_3) + (A_4_5 * lam_k5_4) + (A_5_5 * lam_k5_5) + (A_6_5 * lam_k5_6) + (A_7_5 * lam_k5_7) + (A_8_5 * lam_k5_8);
lam_k4_6 := Q_w_6 * (x_k4_6 - x_ref_k4_6) + (A_1_6 * lam_k5_1) + (A_2_6 * lam_k5_2) + (A_3_6 * lam_k5_3) + (A_4_6 * lam_k5_4) + (A_5_6 * lam_k5_5) + (A_6_6 * lam_k5_6) + (A_7_6 * lam_k5_7) + (A_8_6 * lam_k5_8);
lam_k4_7 := Q_w_7 * (x_k4_7 - x_ref_k4_7) + (A_1_7 * lam_k5_1) + (A_2_7 * lam_k5_2) + (A_3_7 * lam_k5_3) + (A_4_7 * lam_k5_4) + (A_5_7 * lam_k5_5) + (A_6_7 * lam_k5_6) + (A_7_7 * lam_k5_7) + (A_8_7 * lam_k5_8);
lam_k4_8 := Q_w_8 * (x_k4_8 - x_ref_k4_8) + (A_1_8 * lam_k5_1) + (A_2_8 * lam_k5_2) + (A_3_8 * lam_k5_3) + (A_4_8 * lam_k5_4) + (A_5_8 * lam_k5_5) + (A_6_8 * lam_k5_6) + (A_7_8 * lam_k5_7) + (A_8_8 * lam_k5_8);
(* Backward Costate Step k=3 *)
lam_k3_1 := Q_w_1 * (x_k3_1 - x_ref_k3_1) + (A_1_1 * lam_k4_1) + (A_2_1 * lam_k4_2) + (A_3_1 * lam_k4_3) + (A_4_1 * lam_k4_4) + (A_5_1 * lam_k4_5) + (A_6_1 * lam_k4_6) + (A_7_1 * lam_k4_7) + (A_8_1 * lam_k4_8);
lam_k3_2 := Q_w_2 * (x_k3_2 - x_ref_k3_2) + (A_1_2 * lam_k4_1) + (A_2_2 * lam_k4_2) + (A_3_2 * lam_k4_3) + (A_4_2 * lam_k4_4) + (A_5_2 * lam_k4_5) + (A_6_2 * lam_k4_6) + (A_7_2 * lam_k4_7) + (A_8_2 * lam_k4_8);
lam_k3_3 := Q_w_3 * (x_k3_3 - x_ref_k3_3) + (A_1_3 * lam_k4_1) + (A_2_3 * lam_k4_2) + (A_3_3 * lam_k4_3) + (A_4_3 * lam_k4_4) + (A_5_3 * lam_k4_5) + (A_6_3 * lam_k4_6) + (A_7_3 * lam_k4_7) + (A_8_3 * lam_k4_8);
lam_k3_4 := Q_w_4 * (x_k3_4 - x_ref_k3_4) + (A_1_4 * lam_k4_1) + (A_2_4 * lam_k4_2) + (A_3_4 * lam_k4_3) + (A_4_4 * lam_k4_4) + (A_5_4 * lam_k4_5) + (A_6_4 * lam_k4_6) + (A_7_4 * lam_k4_7) + (A_8_4 * lam_k4_8);
lam_k3_5 := Q_w_5 * (x_k3_5 - x_ref_k3_5) + (A_1_5 * lam_k4_1) + (A_2_5 * lam_k4_2) + (A_3_5 * lam_k4_3) + (A_4_5 * lam_k4_4) + (A_5_5 * lam_k4_5) + (A_6_5 * lam_k4_6) + (A_7_5 * lam_k4_7) + (A_8_5 * lam_k4_8);
lam_k3_6 := Q_w_6 * (x_k3_6 - x_ref_k3_6) + (A_1_6 * lam_k4_1) + (A_2_6 * lam_k4_2) + (A_3_6 * lam_k4_3) + (A_4_6 * lam_k4_4) + (A_5_6 * lam_k4_5) + (A_6_6 * lam_k4_6) + (A_7_6 * lam_k4_7) + (A_8_6 * lam_k4_8);
lam_k3_7 := Q_w_7 * (x_k3_7 - x_ref_k3_7) + (A_1_7 * lam_k4_1) + (A_2_7 * lam_k4_2) + (A_3_7 * lam_k4_3) + (A_4_7 * lam_k4_4) + (A_5_7 * lam_k4_5) + (A_6_7 * lam_k4_6) + (A_7_7 * lam_k4_7) + (A_8_7 * lam_k4_8);
lam_k3_8 := Q_w_8 * (x_k3_8 - x_ref_k3_8) + (A_1_8 * lam_k4_1) + (A_2_8 * lam_k4_2) + (A_3_8 * lam_k4_3) + (A_4_8 * lam_k4_4) + (A_5_8 * lam_k4_5) + (A_6_8 * lam_k4_6) + (A_7_8 * lam_k4_7) + (A_8_8 * lam_k4_8);
(* Backward Costate Step k=2 *)
lam_k2_1 := Q_w_1 * (x_k2_1 - x_ref_k2_1) + (A_1_1 * lam_k3_1) + (A_2_1 * lam_k3_2) + (A_3_1 * lam_k3_3) + (A_4_1 * lam_k3_4) + (A_5_1 * lam_k3_5) + (A_6_1 * lam_k3_6) + (A_7_1 * lam_k3_7) + (A_8_1 * lam_k3_8);
lam_k2_2 := Q_w_2 * (x_k2_2 - x_ref_k2_2) + (A_1_2 * lam_k3_1) + (A_2_2 * lam_k3_2) + (A_3_2 * lam_k3_3) + (A_4_2 * lam_k3_4) + (A_5_2 * lam_k3_5) + (A_6_2 * lam_k3_6) + (A_7_2 * lam_k3_7) + (A_8_2 * lam_k3_8);
lam_k2_3 := Q_w_3 * (x_k2_3 - x_ref_k2_3) + (A_1_3 * lam_k3_1) + (A_2_3 * lam_k3_2) + (A_3_3 * lam_k3_3) + (A_4_3 * lam_k3_4) + (A_5_3 * lam_k3_5) + (A_6_3 * lam_k3_6) + (A_7_3 * lam_k3_7) + (A_8_3 * lam_k3_8);
lam_k2_4 := Q_w_4 * (x_k2_4 - x_ref_k2_4) + (A_1_4 * lam_k3_1) + (A_2_4 * lam_k3_2) + (A_3_4 * lam_k3_3) + (A_4_4 * lam_k3_4) + (A_5_4 * lam_k3_5) + (A_6_4 * lam_k3_6) + (A_7_4 * lam_k3_7) + (A_8_4 * lam_k3_8);
lam_k2_5 := Q_w_5 * (x_k2_5 - x_ref_k2_5) + (A_1_5 * lam_k3_1) + (A_2_5 * lam_k3_2) + (A_3_5 * lam_k3_3) + (A_4_5 * lam_k3_4) + (A_5_5 * lam_k3_5) + (A_6_5 * lam_k3_6) + (A_7_5 * lam_k3_7) + (A_8_5 * lam_k3_8);
lam_k2_6 := Q_w_6 * (x_k2_6 - x_ref_k2_6) + (A_1_6 * lam_k3_1) + (A_2_6 * lam_k3_2) + (A_3_6 * lam_k3_3) + (A_4_6 * lam_k3_4) + (A_5_6 * lam_k3_5) + (A_6_6 * lam_k3_6) + (A_7_6 * lam_k3_7) + (A_8_6 * lam_k3_8);
lam_k2_7 := Q_w_7 * (x_k2_7 - x_ref_k2_7) + (A_1_7 * lam_k3_1) + (A_2_7 * lam_k3_2) + (A_3_7 * lam_k3_3) + (A_4_7 * lam_k3_4) + (A_5_7 * lam_k3_5) + (A_6_7 * lam_k3_6) + (A_7_7 * lam_k3_7) + (A_8_7 * lam_k3_8);
lam_k2_8 := Q_w_8 * (x_k2_8 - x_ref_k2_8) + (A_1_8 * lam_k3_1) + (A_2_8 * lam_k3_2) + (A_3_8 * lam_k3_3) + (A_4_8 * lam_k3_4) + (A_5_8 * lam_k3_5) + (A_6_8 * lam_k3_6) + (A_7_8 * lam_k3_7) + (A_8_8 * lam_k3_8);
(* Backward Costate Step k=1 *)
lam_k1_1 := Q_w_1 * (x_k1_1 - x_ref_k1_1) + (A_1_1 * lam_k2_1) + (A_2_1 * lam_k2_2) + (A_3_1 * lam_k2_3) + (A_4_1 * lam_k2_4) + (A_5_1 * lam_k2_5) + (A_6_1 * lam_k2_6) + (A_7_1 * lam_k2_7) + (A_8_1 * lam_k2_8);
lam_k1_2 := Q_w_2 * (x_k1_2 - x_ref_k1_2) + (A_1_2 * lam_k2_1) + (A_2_2 * lam_k2_2) + (A_3_2 * lam_k2_3) + (A_4_2 * lam_k2_4) + (A_5_2 * lam_k2_5) + (A_6_2 * lam_k2_6) + (A_7_2 * lam_k2_7) + (A_8_2 * lam_k2_8);
lam_k1_3 := Q_w_3 * (x_k1_3 - x_ref_k1_3) + (A_1_3 * lam_k2_1) + (A_2_3 * lam_k2_2) + (A_3_3 * lam_k2_3) + (A_4_3 * lam_k2_4) + (A_5_3 * lam_k2_5) + (A_6_3 * lam_k2_6) + (A_7_3 * lam_k2_7) + (A_8_3 * lam_k2_8);
lam_k1_4 := Q_w_4 * (x_k1_4 - x_ref_k1_4) + (A_1_4 * lam_k2_1) + (A_2_4 * lam_k2_2) + (A_3_4 * lam_k2_3) + (A_4_4 * lam_k2_4) + (A_5_4 * lam_k2_5) + (A_6_4 * lam_k2_6) + (A_7_4 * lam_k2_7) + (A_8_4 * lam_k2_8);
lam_k1_5 := Q_w_5 * (x_k1_5 - x_ref_k1_5) + (A_1_5 * lam_k2_1) + (A_2_5 * lam_k2_2) + (A_3_5 * lam_k2_3) + (A_4_5 * lam_k2_4) + (A_5_5 * lam_k2_5) + (A_6_5 * lam_k2_6) + (A_7_5 * lam_k2_7) + (A_8_5 * lam_k2_8);
lam_k1_6 := Q_w_6 * (x_k1_6 - x_ref_k1_6) + (A_1_6 * lam_k2_1) + (A_2_6 * lam_k2_2) + (A_3_6 * lam_k2_3) + (A_4_6 * lam_k2_4) + (A_5_6 * lam_k2_5) + (A_6_6 * lam_k2_6) + (A_7_6 * lam_k2_7) + (A_8_6 * lam_k2_8);
lam_k1_7 := Q_w_7 * (x_k1_7 - x_ref_k1_7) + (A_1_7 * lam_k2_1) + (A_2_7 * lam_k2_2) + (A_3_7 * lam_k2_3) + (A_4_7 * lam_k2_4) + (A_5_7 * lam_k2_5) + (A_6_7 * lam_k2_6) + (A_7_7 * lam_k2_7) + (A_8_7 * lam_k2_8);
lam_k1_8 := Q_w_8 * (x_k1_8 - x_ref_k1_8) + (A_1_8 * lam_k2_1) + (A_2_8 * lam_k2_2) + (A_3_8 * lam_k2_3) + (A_4_8 * lam_k2_4) + (A_5_8 * lam_k2_5) + (A_6_8 * lam_k2_6) + (A_7_8 * lam_k2_7) + (A_8_8 * lam_k2_8);
(* Backward Costate Step k=0 *)
lam_k0_1 := Q_w_1 * (x_k0_1 - x_ref_k0_1) + (A_1_1 * lam_k1_1) + (A_2_1 * lam_k1_2) + (A_3_1 * lam_k1_3) + (A_4_1 * lam_k1_4) + (A_5_1 * lam_k1_5) + (A_6_1 * lam_k1_6) + (A_7_1 * lam_k1_7) + (A_8_1 * lam_k1_8);
lam_k0_2 := Q_w_2 * (x_k0_2 - x_ref_k0_2) + (A_1_2 * lam_k1_1) + (A_2_2 * lam_k1_2) + (A_3_2 * lam_k1_3) + (A_4_2 * lam_k1_4) + (A_5_2 * lam_k1_5) + (A_6_2 * lam_k1_6) + (A_7_2 * lam_k1_7) + (A_8_2 * lam_k1_8);
lam_k0_3 := Q_w_3 * (x_k0_3 - x_ref_k0_3) + (A_1_3 * lam_k1_1) + (A_2_3 * lam_k1_2) + (A_3_3 * lam_k1_3) + (A_4_3 * lam_k1_4) + (A_5_3 * lam_k1_5) + (A_6_3 * lam_k1_6) + (A_7_3 * lam_k1_7) + (A_8_3 * lam_k1_8);
lam_k0_4 := Q_w_4 * (x_k0_4 - x_ref_k0_4) + (A_1_4 * lam_k1_1) + (A_2_4 * lam_k1_2) + (A_3_4 * lam_k1_3) + (A_4_4 * lam_k1_4) + (A_5_4 * lam_k1_5) + (A_6_4 * lam_k1_6) + (A_7_4 * lam_k1_7) + (A_8_4 * lam_k1_8);
lam_k0_5 := Q_w_5 * (x_k0_5 - x_ref_k0_5) + (A_1_5 * lam_k1_1) + (A_2_5 * lam_k1_2) + (A_3_5 * lam_k1_3) + (A_4_5 * lam_k1_4) + (A_5_5 * lam_k1_5) + (A_6_5 * lam_k1_6) + (A_7_5 * lam_k1_7) + (A_8_5 * lam_k1_8);
lam_k0_6 := Q_w_6 * (x_k0_6 - x_ref_k0_6) + (A_1_6 * lam_k1_1) + (A_2_6 * lam_k1_2) + (A_3_6 * lam_k1_3) + (A_4_6 * lam_k1_4) + (A_5_6 * lam_k1_5) + (A_6_6 * lam_k1_6) + (A_7_6 * lam_k1_7) + (A_8_6 * lam_k1_8);
lam_k0_7 := Q_w_7 * (x_k0_7 - x_ref_k0_7) + (A_1_7 * lam_k1_1) + (A_2_7 * lam_k1_2) + (A_3_7 * lam_k1_3) + (A_4_7 * lam_k1_4) + (A_5_7 * lam_k1_5) + (A_6_7 * lam_k1_6) + (A_7_7 * lam_k1_7) + (A_8_7 * lam_k1_8);
lam_k0_8 := Q_w_8 * (x_k0_8 - x_ref_k0_8) + (A_1_8 * lam_k1_1) + (A_2_8 * lam_k1_2) + (A_3_8 * lam_k1_3) + (A_4_8 * lam_k1_4) + (A_5_8 * lam_k1_5) + (A_6_8 * lam_k1_6) + (A_7_8 * lam_k1_7) + (A_8_8 * lam_k1_8);

(* --- Analytical Gradient Evaluation & Box-Constrained Projection Step k = 0 .. 7 --- *)
(* Gradient & Projection Step k=0 *)
grad_k0_1 := R_w_1 * (u_k0_1 - u_ref_k0_1) + S_w_1 * (u_k0_1 - u_act_1) + (B_1_1 * lam_k1_1) + (B_2_1 * lam_k1_2) + (B_3_1 * lam_k1_3) + (B_4_1 * lam_k1_4) + (B_5_1 * lam_k1_5) + (B_6_1 * lam_k1_6) + (B_7_1 * lam_k1_7) + (B_8_1 * lam_k1_8);
u_k0_1 := LIMIT(u_min_1, u_k0_1 - rMPC_AlphaStep * grad_k0_1, u_max_1);
grad_k0_2 := R_w_2 * (u_k0_2 - u_ref_k0_2) + S_w_2 * (u_k0_2 - u_act_2) + (B_1_2 * lam_k1_1) + (B_2_2 * lam_k1_2) + (B_3_2 * lam_k1_3) + (B_4_2 * lam_k1_4) + (B_5_2 * lam_k1_5) + (B_6_2 * lam_k1_6) + (B_7_2 * lam_k1_7) + (B_8_2 * lam_k1_8);
u_k0_2 := LIMIT(u_min_2, u_k0_2 - rMPC_AlphaStep * grad_k0_2, u_max_2);
grad_k0_3 := R_w_3 * (u_k0_3 - u_ref_k0_3) + S_w_3 * (u_k0_3 - u_act_3) + (B_1_3 * lam_k1_1) + (B_2_3 * lam_k1_2) + (B_3_3 * lam_k1_3) + (B_4_3 * lam_k1_4) + (B_5_3 * lam_k1_5) + (B_6_3 * lam_k1_6) + (B_7_3 * lam_k1_7) + (B_8_3 * lam_k1_8);
u_k0_3 := LIMIT(u_min_3, u_k0_3 - rMPC_AlphaStep * grad_k0_3, u_max_3);
grad_k0_4 := R_w_4 * (u_k0_4 - u_ref_k0_4) + S_w_4 * (u_k0_4 - u_act_4) + (B_1_4 * lam_k1_1) + (B_2_4 * lam_k1_2) + (B_3_4 * lam_k1_3) + (B_4_4 * lam_k1_4) + (B_5_4 * lam_k1_5) + (B_6_4 * lam_k1_6) + (B_7_4 * lam_k1_7) + (B_8_4 * lam_k1_8);
u_k0_4 := LIMIT(u_min_4, u_k0_4 - rMPC_AlphaStep * grad_k0_4, u_max_4);
grad_k0_5 := R_w_5 * (u_k0_5 - u_ref_k0_5) + S_w_5 * (u_k0_5 - u_act_5) + (B_1_5 * lam_k1_1) + (B_2_5 * lam_k1_2) + (B_3_5 * lam_k1_3) + (B_4_5 * lam_k1_4) + (B_5_5 * lam_k1_5) + (B_6_5 * lam_k1_6) + (B_7_5 * lam_k1_7) + (B_8_5 * lam_k1_8);
u_k0_5 := LIMIT(u_min_5, u_k0_5 - rMPC_AlphaStep * grad_k0_5, u_max_5);
grad_k0_6 := R_w_6 * (u_k0_6 - u_ref_k0_6) + S_w_6 * (u_k0_6 - u_act_6) + (B_1_6 * lam_k1_1) + (B_2_6 * lam_k1_2) + (B_3_6 * lam_k1_3) + (B_4_6 * lam_k1_4) + (B_5_6 * lam_k1_5) + (B_6_6 * lam_k1_6) + (B_7_6 * lam_k1_7) + (B_8_6 * lam_k1_8);
u_k0_6 := LIMIT(u_min_6, u_k0_6 - rMPC_AlphaStep * grad_k0_6, u_max_6);
grad_k0_7 := R_w_7 * (u_k0_7 - u_ref_k0_7) + S_w_7 * (u_k0_7 - u_act_7) + (B_1_7 * lam_k1_1) + (B_2_7 * lam_k1_2) + (B_3_7 * lam_k1_3) + (B_4_7 * lam_k1_4) + (B_5_7 * lam_k1_5) + (B_6_7 * lam_k1_6) + (B_7_7 * lam_k1_7) + (B_8_7 * lam_k1_8);
u_k0_7 := LIMIT(u_min_7, u_k0_7 - rMPC_AlphaStep * grad_k0_7, u_max_7);
grad_k0_8 := R_w_8 * (u_k0_8 - u_ref_k0_8) + S_w_8 * (u_k0_8 - u_act_8) + (B_1_8 * lam_k1_1) + (B_2_8 * lam_k1_2) + (B_3_8 * lam_k1_3) + (B_4_8 * lam_k1_4) + (B_5_8 * lam_k1_5) + (B_6_8 * lam_k1_6) + (B_7_8 * lam_k1_7) + (B_8_8 * lam_k1_8);
u_k0_8 := LIMIT(u_min_8, u_k0_8 - rMPC_AlphaStep * grad_k0_8, u_max_8);
(* Gradient & Projection Step k=1 *)
grad_k1_1 := R_w_1 * (u_k1_1 - u_ref_k1_1) + S_w_1 * (u_k1_1 - u_k0_1) + (B_1_1 * lam_k2_1) + (B_2_1 * lam_k2_2) + (B_3_1 * lam_k2_3) + (B_4_1 * lam_k2_4) + (B_5_1 * lam_k2_5) + (B_6_1 * lam_k2_6) + (B_7_1 * lam_k2_7) + (B_8_1 * lam_k2_8);
u_k1_1 := LIMIT(u_min_1, u_k1_1 - rMPC_AlphaStep * grad_k1_1, u_max_1);
grad_k1_2 := R_w_2 * (u_k1_2 - u_ref_k1_2) + S_w_2 * (u_k1_2 - u_k0_2) + (B_1_2 * lam_k2_1) + (B_2_2 * lam_k2_2) + (B_3_2 * lam_k2_3) + (B_4_2 * lam_k2_4) + (B_5_2 * lam_k2_5) + (B_6_2 * lam_k2_6) + (B_7_2 * lam_k2_7) + (B_8_2 * lam_k2_8);
u_k1_2 := LIMIT(u_min_2, u_k1_2 - rMPC_AlphaStep * grad_k1_2, u_max_2);
grad_k1_3 := R_w_3 * (u_k1_3 - u_ref_k1_3) + S_w_3 * (u_k1_3 - u_k0_3) + (B_1_3 * lam_k2_1) + (B_2_3 * lam_k2_2) + (B_3_3 * lam_k2_3) + (B_4_3 * lam_k2_4) + (B_5_3 * lam_k2_5) + (B_6_3 * lam_k2_6) + (B_7_3 * lam_k2_7) + (B_8_3 * lam_k2_8);
u_k1_3 := LIMIT(u_min_3, u_k1_3 - rMPC_AlphaStep * grad_k1_3, u_max_3);
grad_k1_4 := R_w_4 * (u_k1_4 - u_ref_k1_4) + S_w_4 * (u_k1_4 - u_k0_4) + (B_1_4 * lam_k2_1) + (B_2_4 * lam_k2_2) + (B_3_4 * lam_k2_3) + (B_4_4 * lam_k2_4) + (B_5_4 * lam_k2_5) + (B_6_4 * lam_k2_6) + (B_7_4 * lam_k2_7) + (B_8_4 * lam_k2_8);
u_k1_4 := LIMIT(u_min_4, u_k1_4 - rMPC_AlphaStep * grad_k1_4, u_max_4);
grad_k1_5 := R_w_5 * (u_k1_5 - u_ref_k1_5) + S_w_5 * (u_k1_5 - u_k0_5) + (B_1_5 * lam_k2_1) + (B_2_5 * lam_k2_2) + (B_3_5 * lam_k2_3) + (B_4_5 * lam_k2_4) + (B_5_5 * lam_k2_5) + (B_6_5 * lam_k2_6) + (B_7_5 * lam_k2_7) + (B_8_5 * lam_k2_8);
u_k1_5 := LIMIT(u_min_5, u_k1_5 - rMPC_AlphaStep * grad_k1_5, u_max_5);
grad_k1_6 := R_w_6 * (u_k1_6 - u_ref_k1_6) + S_w_6 * (u_k1_6 - u_k0_6) + (B_1_6 * lam_k2_1) + (B_2_6 * lam_k2_2) + (B_3_6 * lam_k2_3) + (B_4_6 * lam_k2_4) + (B_5_6 * lam_k2_5) + (B_6_6 * lam_k2_6) + (B_7_6 * lam_k2_7) + (B_8_6 * lam_k2_8);
u_k1_6 := LIMIT(u_min_6, u_k1_6 - rMPC_AlphaStep * grad_k1_6, u_max_6);
grad_k1_7 := R_w_7 * (u_k1_7 - u_ref_k1_7) + S_w_7 * (u_k1_7 - u_k0_7) + (B_1_7 * lam_k2_1) + (B_2_7 * lam_k2_2) + (B_3_7 * lam_k2_3) + (B_4_7 * lam_k2_4) + (B_5_7 * lam_k2_5) + (B_6_7 * lam_k2_6) + (B_7_7 * lam_k2_7) + (B_8_7 * lam_k2_8);
u_k1_7 := LIMIT(u_min_7, u_k1_7 - rMPC_AlphaStep * grad_k1_7, u_max_7);
grad_k1_8 := R_w_8 * (u_k1_8 - u_ref_k1_8) + S_w_8 * (u_k1_8 - u_k0_8) + (B_1_8 * lam_k2_1) + (B_2_8 * lam_k2_2) + (B_3_8 * lam_k2_3) + (B_4_8 * lam_k2_4) + (B_5_8 * lam_k2_5) + (B_6_8 * lam_k2_6) + (B_7_8 * lam_k2_7) + (B_8_8 * lam_k2_8);
u_k1_8 := LIMIT(u_min_8, u_k1_8 - rMPC_AlphaStep * grad_k1_8, u_max_8);
(* Gradient & Projection Step k=2 *)
grad_k2_1 := R_w_1 * (u_k2_1 - u_ref_k2_1) + S_w_1 * (u_k2_1 - u_k1_1) + (B_1_1 * lam_k3_1) + (B_2_1 * lam_k3_2) + (B_3_1 * lam_k3_3) + (B_4_1 * lam_k3_4) + (B_5_1 * lam_k3_5) + (B_6_1 * lam_k3_6) + (B_7_1 * lam_k3_7) + (B_8_1 * lam_k3_8);
u_k2_1 := LIMIT(u_min_1, u_k2_1 - rMPC_AlphaStep * grad_k2_1, u_max_1);
grad_k2_2 := R_w_2 * (u_k2_2 - u_ref_k2_2) + S_w_2 * (u_k2_2 - u_k1_2) + (B_1_2 * lam_k3_1) + (B_2_2 * lam_k3_2) + (B_3_2 * lam_k3_3) + (B_4_2 * lam_k3_4) + (B_5_2 * lam_k3_5) + (B_6_2 * lam_k3_6) + (B_7_2 * lam_k3_7) + (B_8_2 * lam_k3_8);
u_k2_2 := LIMIT(u_min_2, u_k2_2 - rMPC_AlphaStep * grad_k2_2, u_max_2);
grad_k2_3 := R_w_3 * (u_k2_3 - u_ref_k2_3) + S_w_3 * (u_k2_3 - u_k1_3) + (B_1_3 * lam_k3_1) + (B_2_3 * lam_k3_2) + (B_3_3 * lam_k3_3) + (B_4_3 * lam_k3_4) + (B_5_3 * lam_k3_5) + (B_6_3 * lam_k3_6) + (B_7_3 * lam_k3_7) + (B_8_3 * lam_k3_8);
u_k2_3 := LIMIT(u_min_3, u_k2_3 - rMPC_AlphaStep * grad_k2_3, u_max_3);
grad_k2_4 := R_w_4 * (u_k2_4 - u_ref_k2_4) + S_w_4 * (u_k2_4 - u_k1_4) + (B_1_4 * lam_k3_1) + (B_2_4 * lam_k3_2) + (B_3_4 * lam_k3_3) + (B_4_4 * lam_k3_4) + (B_5_4 * lam_k3_5) + (B_6_4 * lam_k3_6) + (B_7_4 * lam_k3_7) + (B_8_4 * lam_k3_8);
u_k2_4 := LIMIT(u_min_4, u_k2_4 - rMPC_AlphaStep * grad_k2_4, u_max_4);
grad_k2_5 := R_w_5 * (u_k2_5 - u_ref_k2_5) + S_w_5 * (u_k2_5 - u_k1_5) + (B_1_5 * lam_k3_1) + (B_2_5 * lam_k3_2) + (B_3_5 * lam_k3_3) + (B_4_5 * lam_k3_4) + (B_5_5 * lam_k3_5) + (B_6_5 * lam_k3_6) + (B_7_5 * lam_k3_7) + (B_8_5 * lam_k3_8);
u_k2_5 := LIMIT(u_min_5, u_k2_5 - rMPC_AlphaStep * grad_k2_5, u_max_5);
grad_k2_6 := R_w_6 * (u_k2_6 - u_ref_k2_6) + S_w_6 * (u_k2_6 - u_k1_6) + (B_1_6 * lam_k3_1) + (B_2_6 * lam_k3_2) + (B_3_6 * lam_k3_3) + (B_4_6 * lam_k3_4) + (B_5_6 * lam_k3_5) + (B_6_6 * lam_k3_6) + (B_7_6 * lam_k3_7) + (B_8_6 * lam_k3_8);
u_k2_6 := LIMIT(u_min_6, u_k2_6 - rMPC_AlphaStep * grad_k2_6, u_max_6);
grad_k2_7 := R_w_7 * (u_k2_7 - u_ref_k2_7) + S_w_7 * (u_k2_7 - u_k1_7) + (B_1_7 * lam_k3_1) + (B_2_7 * lam_k3_2) + (B_3_7 * lam_k3_3) + (B_4_7 * lam_k3_4) + (B_5_7 * lam_k3_5) + (B_6_7 * lam_k3_6) + (B_7_7 * lam_k3_7) + (B_8_7 * lam_k3_8);
u_k2_7 := LIMIT(u_min_7, u_k2_7 - rMPC_AlphaStep * grad_k2_7, u_max_7);
grad_k2_8 := R_w_8 * (u_k2_8 - u_ref_k2_8) + S_w_8 * (u_k2_8 - u_k1_8) + (B_1_8 * lam_k3_1) + (B_2_8 * lam_k3_2) + (B_3_8 * lam_k3_3) + (B_4_8 * lam_k3_4) + (B_5_8 * lam_k3_5) + (B_6_8 * lam_k3_6) + (B_7_8 * lam_k3_7) + (B_8_8 * lam_k3_8);
u_k2_8 := LIMIT(u_min_8, u_k2_8 - rMPC_AlphaStep * grad_k2_8, u_max_8);
(* Gradient & Projection Step k=3 *)
grad_k3_1 := R_w_1 * (u_k3_1 - u_ref_k3_1) + S_w_1 * (u_k3_1 - u_k2_1) + (B_1_1 * lam_k4_1) + (B_2_1 * lam_k4_2) + (B_3_1 * lam_k4_3) + (B_4_1 * lam_k4_4) + (B_5_1 * lam_k4_5) + (B_6_1 * lam_k4_6) + (B_7_1 * lam_k4_7) + (B_8_1 * lam_k4_8);
u_k3_1 := LIMIT(u_min_1, u_k3_1 - rMPC_AlphaStep * grad_k3_1, u_max_1);
grad_k3_2 := R_w_2 * (u_k3_2 - u_ref_k3_2) + S_w_2 * (u_k3_2 - u_k2_2) + (B_1_2 * lam_k4_1) + (B_2_2 * lam_k4_2) + (B_3_2 * lam_k4_3) + (B_4_2 * lam_k4_4) + (B_5_2 * lam_k4_5) + (B_6_2 * lam_k4_6) + (B_7_2 * lam_k4_7) + (B_8_2 * lam_k4_8);
u_k3_2 := LIMIT(u_min_2, u_k3_2 - rMPC_AlphaStep * grad_k3_2, u_max_2);
grad_k3_3 := R_w_3 * (u_k3_3 - u_ref_k3_3) + S_w_3 * (u_k3_3 - u_k2_3) + (B_1_3 * lam_k4_1) + (B_2_3 * lam_k4_2) + (B_3_3 * lam_k4_3) + (B_4_3 * lam_k4_4) + (B_5_3 * lam_k4_5) + (B_6_3 * lam_k4_6) + (B_7_3 * lam_k4_7) + (B_8_3 * lam_k4_8);
u_k3_3 := LIMIT(u_min_3, u_k3_3 - rMPC_AlphaStep * grad_k3_3, u_max_3);
grad_k3_4 := R_w_4 * (u_k3_4 - u_ref_k3_4) + S_w_4 * (u_k3_4 - u_k2_4) + (B_1_4 * lam_k4_1) + (B_2_4 * lam_k4_2) + (B_3_4 * lam_k4_3) + (B_4_4 * lam_k4_4) + (B_5_4 * lam_k4_5) + (B_6_4 * lam_k4_6) + (B_7_4 * lam_k4_7) + (B_8_4 * lam_k4_8);
u_k3_4 := LIMIT(u_min_4, u_k3_4 - rMPC_AlphaStep * grad_k3_4, u_max_4);
grad_k3_5 := R_w_5 * (u_k3_5 - u_ref_k3_5) + S_w_5 * (u_k3_5 - u_k2_5) + (B_1_5 * lam_k4_1) + (B_2_5 * lam_k4_2) + (B_3_5 * lam_k4_3) + (B_4_5 * lam_k4_4) + (B_5_5 * lam_k4_5) + (B_6_5 * lam_k4_6) + (B_7_5 * lam_k4_7) + (B_8_5 * lam_k4_8);
u_k3_5 := LIMIT(u_min_5, u_k3_5 - rMPC_AlphaStep * grad_k3_5, u_max_5);
grad_k3_6 := R_w_6 * (u_k3_6 - u_ref_k3_6) + S_w_6 * (u_k3_6 - u_k2_6) + (B_1_6 * lam_k4_1) + (B_2_6 * lam_k4_2) + (B_3_6 * lam_k4_3) + (B_4_6 * lam_k4_4) + (B_5_6 * lam_k4_5) + (B_6_6 * lam_k4_6) + (B_7_6 * lam_k4_7) + (B_8_6 * lam_k4_8);
u_k3_6 := LIMIT(u_min_6, u_k3_6 - rMPC_AlphaStep * grad_k3_6, u_max_6);
grad_k3_7 := R_w_7 * (u_k3_7 - u_ref_k3_7) + S_w_7 * (u_k3_7 - u_k2_7) + (B_1_7 * lam_k4_1) + (B_2_7 * lam_k4_2) + (B_3_7 * lam_k4_3) + (B_4_7 * lam_k4_4) + (B_5_7 * lam_k4_5) + (B_6_7 * lam_k4_6) + (B_7_7 * lam_k4_7) + (B_8_7 * lam_k4_8);
u_k3_7 := LIMIT(u_min_7, u_k3_7 - rMPC_AlphaStep * grad_k3_7, u_max_7);
grad_k3_8 := R_w_8 * (u_k3_8 - u_ref_k3_8) + S_w_8 * (u_k3_8 - u_k2_8) + (B_1_8 * lam_k4_1) + (B_2_8 * lam_k4_2) + (B_3_8 * lam_k4_3) + (B_4_8 * lam_k4_4) + (B_5_8 * lam_k4_5) + (B_6_8 * lam_k4_6) + (B_7_8 * lam_k4_7) + (B_8_8 * lam_k4_8);
u_k3_8 := LIMIT(u_min_8, u_k3_8 - rMPC_AlphaStep * grad_k3_8, u_max_8);
(* Gradient & Projection Step k=4 *)
grad_k4_1 := R_w_1 * (u_k4_1 - u_ref_k4_1) + S_w_1 * (u_k4_1 - u_k3_1) + (B_1_1 * lam_k5_1) + (B_2_1 * lam_k5_2) + (B_3_1 * lam_k5_3) + (B_4_1 * lam_k5_4) + (B_5_1 * lam_k5_5) + (B_6_1 * lam_k5_6) + (B_7_1 * lam_k5_7) + (B_8_1 * lam_k5_8);
u_k4_1 := LIMIT(u_min_1, u_k4_1 - rMPC_AlphaStep * grad_k4_1, u_max_1);
grad_k4_2 := R_w_2 * (u_k4_2 - u_ref_k4_2) + S_w_2 * (u_k4_2 - u_k3_2) + (B_1_2 * lam_k5_1) + (B_2_2 * lam_k5_2) + (B_3_2 * lam_k5_3) + (B_4_2 * lam_k5_4) + (B_5_2 * lam_k5_5) + (B_6_2 * lam_k5_6) + (B_7_2 * lam_k5_7) + (B_8_2 * lam_k5_8);
u_k4_2 := LIMIT(u_min_2, u_k4_2 - rMPC_AlphaStep * grad_k4_2, u_max_2);
grad_k4_3 := R_w_3 * (u_k4_3 - u_ref_k4_3) + S_w_3 * (u_k4_3 - u_k3_3) + (B_1_3 * lam_k5_1) + (B_2_3 * lam_k5_2) + (B_3_3 * lam_k5_3) + (B_4_3 * lam_k5_4) + (B_5_3 * lam_k5_5) + (B_6_3 * lam_k5_6) + (B_7_3 * lam_k5_7) + (B_8_3 * lam_k5_8);
u_k4_3 := LIMIT(u_min_3, u_k4_3 - rMPC_AlphaStep * grad_k4_3, u_max_3);
grad_k4_4 := R_w_4 * (u_k4_4 - u_ref_k4_4) + S_w_4 * (u_k4_4 - u_k3_4) + (B_1_4 * lam_k5_1) + (B_2_4 * lam_k5_2) + (B_3_4 * lam_k5_3) + (B_4_4 * lam_k5_4) + (B_5_4 * lam_k5_5) + (B_6_4 * lam_k5_6) + (B_7_4 * lam_k5_7) + (B_8_4 * lam_k5_8);
u_k4_4 := LIMIT(u_min_4, u_k4_4 - rMPC_AlphaStep * grad_k4_4, u_max_4);
grad_k4_5 := R_w_5 * (u_k4_5 - u_ref_k4_5) + S_w_5 * (u_k4_5 - u_k3_5) + (B_1_5 * lam_k5_1) + (B_2_5 * lam_k5_2) + (B_3_5 * lam_k5_3) + (B_4_5 * lam_k5_4) + (B_5_5 * lam_k5_5) + (B_6_5 * lam_k5_6) + (B_7_5 * lam_k5_7) + (B_8_5 * lam_k5_8);
u_k4_5 := LIMIT(u_min_5, u_k4_5 - rMPC_AlphaStep * grad_k4_5, u_max_5);
grad_k4_6 := R_w_6 * (u_k4_6 - u_ref_k4_6) + S_w_6 * (u_k4_6 - u_k3_6) + (B_1_6 * lam_k5_1) + (B_2_6 * lam_k5_2) + (B_3_6 * lam_k5_3) + (B_4_6 * lam_k5_4) + (B_5_6 * lam_k5_5) + (B_6_6 * lam_k5_6) + (B_7_6 * lam_k5_7) + (B_8_6 * lam_k5_8);
u_k4_6 := LIMIT(u_min_6, u_k4_6 - rMPC_AlphaStep * grad_k4_6, u_max_6);
grad_k4_7 := R_w_7 * (u_k4_7 - u_ref_k4_7) + S_w_7 * (u_k4_7 - u_k3_7) + (B_1_7 * lam_k5_1) + (B_2_7 * lam_k5_2) + (B_3_7 * lam_k5_3) + (B_4_7 * lam_k5_4) + (B_5_7 * lam_k5_5) + (B_6_7 * lam_k5_6) + (B_7_7 * lam_k5_7) + (B_8_7 * lam_k5_8);
u_k4_7 := LIMIT(u_min_7, u_k4_7 - rMPC_AlphaStep * grad_k4_7, u_max_7);
grad_k4_8 := R_w_8 * (u_k4_8 - u_ref_k4_8) + S_w_8 * (u_k4_8 - u_k3_8) + (B_1_8 * lam_k5_1) + (B_2_8 * lam_k5_2) + (B_3_8 * lam_k5_3) + (B_4_8 * lam_k5_4) + (B_5_8 * lam_k5_5) + (B_6_8 * lam_k5_6) + (B_7_8 * lam_k5_7) + (B_8_8 * lam_k5_8);
u_k4_8 := LIMIT(u_min_8, u_k4_8 - rMPC_AlphaStep * grad_k4_8, u_max_8);
(* Gradient & Projection Step k=5 *)
grad_k5_1 := R_w_1 * (u_k5_1 - u_ref_k5_1) + S_w_1 * (u_k5_1 - u_k4_1) + (B_1_1 * lam_k6_1) + (B_2_1 * lam_k6_2) + (B_3_1 * lam_k6_3) + (B_4_1 * lam_k6_4) + (B_5_1 * lam_k6_5) + (B_6_1 * lam_k6_6) + (B_7_1 * lam_k6_7) + (B_8_1 * lam_k6_8);
u_k5_1 := LIMIT(u_min_1, u_k5_1 - rMPC_AlphaStep * grad_k5_1, u_max_1);
grad_k5_2 := R_w_2 * (u_k5_2 - u_ref_k5_2) + S_w_2 * (u_k5_2 - u_k4_2) + (B_1_2 * lam_k6_1) + (B_2_2 * lam_k6_2) + (B_3_2 * lam_k6_3) + (B_4_2 * lam_k6_4) + (B_5_2 * lam_k6_5) + (B_6_2 * lam_k6_6) + (B_7_2 * lam_k6_7) + (B_8_2 * lam_k6_8);
u_k5_2 := LIMIT(u_min_2, u_k5_2 - rMPC_AlphaStep * grad_k5_2, u_max_2);
grad_k5_3 := R_w_3 * (u_k5_3 - u_ref_k5_3) + S_w_3 * (u_k5_3 - u_k4_3) + (B_1_3 * lam_k6_1) + (B_2_3 * lam_k6_2) + (B_3_3 * lam_k6_3) + (B_4_3 * lam_k6_4) + (B_5_3 * lam_k6_5) + (B_6_3 * lam_k6_6) + (B_7_3 * lam_k6_7) + (B_8_3 * lam_k6_8);
u_k5_3 := LIMIT(u_min_3, u_k5_3 - rMPC_AlphaStep * grad_k5_3, u_max_3);
grad_k5_4 := R_w_4 * (u_k5_4 - u_ref_k5_4) + S_w_4 * (u_k5_4 - u_k4_4) + (B_1_4 * lam_k6_1) + (B_2_4 * lam_k6_2) + (B_3_4 * lam_k6_3) + (B_4_4 * lam_k6_4) + (B_5_4 * lam_k6_5) + (B_6_4 * lam_k6_6) + (B_7_4 * lam_k6_7) + (B_8_4 * lam_k6_8);
u_k5_4 := LIMIT(u_min_4, u_k5_4 - rMPC_AlphaStep * grad_k5_4, u_max_4);
grad_k5_5 := R_w_5 * (u_k5_5 - u_ref_k5_5) + S_w_5 * (u_k5_5 - u_k4_5) + (B_1_5 * lam_k6_1) + (B_2_5 * lam_k6_2) + (B_3_5 * lam_k6_3) + (B_4_5 * lam_k6_4) + (B_5_5 * lam_k6_5) + (B_6_5 * lam_k6_6) + (B_7_5 * lam_k6_7) + (B_8_5 * lam_k6_8);
u_k5_5 := LIMIT(u_min_5, u_k5_5 - rMPC_AlphaStep * grad_k5_5, u_max_5);
grad_k5_6 := R_w_6 * (u_k5_6 - u_ref_k5_6) + S_w_6 * (u_k5_6 - u_k4_6) + (B_1_6 * lam_k6_1) + (B_2_6 * lam_k6_2) + (B_3_6 * lam_k6_3) + (B_4_6 * lam_k6_4) + (B_5_6 * lam_k6_5) + (B_6_6 * lam_k6_6) + (B_7_6 * lam_k6_7) + (B_8_6 * lam_k6_8);
u_k5_6 := LIMIT(u_min_6, u_k5_6 - rMPC_AlphaStep * grad_k5_6, u_max_6);
grad_k5_7 := R_w_7 * (u_k5_7 - u_ref_k5_7) + S_w_7 * (u_k5_7 - u_k4_7) + (B_1_7 * lam_k6_1) + (B_2_7 * lam_k6_2) + (B_3_7 * lam_k6_3) + (B_4_7 * lam_k6_4) + (B_5_7 * lam_k6_5) + (B_6_7 * lam_k6_6) + (B_7_7 * lam_k6_7) + (B_8_7 * lam_k6_8);
u_k5_7 := LIMIT(u_min_7, u_k5_7 - rMPC_AlphaStep * grad_k5_7, u_max_7);
grad_k5_8 := R_w_8 * (u_k5_8 - u_ref_k5_8) + S_w_8 * (u_k5_8 - u_k4_8) + (B_1_8 * lam_k6_1) + (B_2_8 * lam_k6_2) + (B_3_8 * lam_k6_3) + (B_4_8 * lam_k6_4) + (B_5_8 * lam_k6_5) + (B_6_8 * lam_k6_6) + (B_7_8 * lam_k6_7) + (B_8_8 * lam_k6_8);
u_k5_8 := LIMIT(u_min_8, u_k5_8 - rMPC_AlphaStep * grad_k5_8, u_max_8);
(* Gradient & Projection Step k=6 *)
grad_k6_1 := R_w_1 * (u_k6_1 - u_ref_k6_1) + S_w_1 * (u_k6_1 - u_k5_1) + (B_1_1 * lam_k7_1) + (B_2_1 * lam_k7_2) + (B_3_1 * lam_k7_3) + (B_4_1 * lam_k7_4) + (B_5_1 * lam_k7_5) + (B_6_1 * lam_k7_6) + (B_7_1 * lam_k7_7) + (B_8_1 * lam_k7_8);
u_k6_1 := LIMIT(u_min_1, u_k6_1 - rMPC_AlphaStep * grad_k6_1, u_max_1);
grad_k6_2 := R_w_2 * (u_k6_2 - u_ref_k6_2) + S_w_2 * (u_k6_2 - u_k5_2) + (B_1_2 * lam_k7_1) + (B_2_2 * lam_k7_2) + (B_3_2 * lam_k7_3) + (B_4_2 * lam_k7_4) + (B_5_2 * lam_k7_5) + (B_6_2 * lam_k7_6) + (B_7_2 * lam_k7_7) + (B_8_2 * lam_k7_8);
u_k6_2 := LIMIT(u_min_2, u_k6_2 - rMPC_AlphaStep * grad_k6_2, u_max_2);
grad_k6_3 := R_w_3 * (u_k6_3 - u_ref_k6_3) + S_w_3 * (u_k6_3 - u_k5_3) + (B_1_3 * lam_k7_1) + (B_2_3 * lam_k7_2) + (B_3_3 * lam_k7_3) + (B_4_3 * lam_k7_4) + (B_5_3 * lam_k7_5) + (B_6_3 * lam_k7_6) + (B_7_3 * lam_k7_7) + (B_8_3 * lam_k7_8);
u_k6_3 := LIMIT(u_min_3, u_k6_3 - rMPC_AlphaStep * grad_k6_3, u_max_3);
grad_k6_4 := R_w_4 * (u_k6_4 - u_ref_k6_4) + S_w_4 * (u_k6_4 - u_k5_4) + (B_1_4 * lam_k7_1) + (B_2_4 * lam_k7_2) + (B_3_4 * lam_k7_3) + (B_4_4 * lam_k7_4) + (B_5_4 * lam_k7_5) + (B_6_4 * lam_k7_6) + (B_7_4 * lam_k7_7) + (B_8_4 * lam_k7_8);
u_k6_4 := LIMIT(u_min_4, u_k6_4 - rMPC_AlphaStep * grad_k6_4, u_max_4);
grad_k6_5 := R_w_5 * (u_k6_5 - u_ref_k6_5) + S_w_5 * (u_k6_5 - u_k5_5) + (B_1_5 * lam_k7_1) + (B_2_5 * lam_k7_2) + (B_3_5 * lam_k7_3) + (B_4_5 * lam_k7_4) + (B_5_5 * lam_k7_5) + (B_6_5 * lam_k7_6) + (B_7_5 * lam_k7_7) + (B_8_5 * lam_k7_8);
u_k6_5 := LIMIT(u_min_5, u_k6_5 - rMPC_AlphaStep * grad_k6_5, u_max_5);
grad_k6_6 := R_w_6 * (u_k6_6 - u_ref_k6_6) + S_w_6 * (u_k6_6 - u_k5_6) + (B_1_6 * lam_k7_1) + (B_2_6 * lam_k7_2) + (B_3_6 * lam_k7_3) + (B_4_6 * lam_k7_4) + (B_5_6 * lam_k7_5) + (B_6_6 * lam_k7_6) + (B_7_6 * lam_k7_7) + (B_8_6 * lam_k7_8);
u_k6_6 := LIMIT(u_min_6, u_k6_6 - rMPC_AlphaStep * grad_k6_6, u_max_6);
grad_k6_7 := R_w_7 * (u_k6_7 - u_ref_k6_7) + S_w_7 * (u_k6_7 - u_k5_7) + (B_1_7 * lam_k7_1) + (B_2_7 * lam_k7_2) + (B_3_7 * lam_k7_3) + (B_4_7 * lam_k7_4) + (B_5_7 * lam_k7_5) + (B_6_7 * lam_k7_6) + (B_7_7 * lam_k7_7) + (B_8_7 * lam_k7_8);
u_k6_7 := LIMIT(u_min_7, u_k6_7 - rMPC_AlphaStep * grad_k6_7, u_max_7);
grad_k6_8 := R_w_8 * (u_k6_8 - u_ref_k6_8) + S_w_8 * (u_k6_8 - u_k5_8) + (B_1_8 * lam_k7_1) + (B_2_8 * lam_k7_2) + (B_3_8 * lam_k7_3) + (B_4_8 * lam_k7_4) + (B_5_8 * lam_k7_5) + (B_6_8 * lam_k7_6) + (B_7_8 * lam_k7_7) + (B_8_8 * lam_k7_8);
u_k6_8 := LIMIT(u_min_8, u_k6_8 - rMPC_AlphaStep * grad_k6_8, u_max_8);
(* Gradient & Projection Step k=7 *)
grad_k7_1 := R_w_1 * (u_k7_1 - u_ref_k7_1) + S_w_1 * (u_k7_1 - u_k6_1) + (B_1_1 * lam_k8_1) + (B_2_1 * lam_k8_2) + (B_3_1 * lam_k8_3) + (B_4_1 * lam_k8_4) + (B_5_1 * lam_k8_5) + (B_6_1 * lam_k8_6) + (B_7_1 * lam_k8_7) + (B_8_1 * lam_k8_8);
u_k7_1 := LIMIT(u_min_1, u_k7_1 - rMPC_AlphaStep * grad_k7_1, u_max_1);
grad_k7_2 := R_w_2 * (u_k7_2 - u_ref_k7_2) + S_w_2 * (u_k7_2 - u_k6_2) + (B_1_2 * lam_k8_1) + (B_2_2 * lam_k8_2) + (B_3_2 * lam_k8_3) + (B_4_2 * lam_k8_4) + (B_5_2 * lam_k8_5) + (B_6_2 * lam_k8_6) + (B_7_2 * lam_k8_7) + (B_8_2 * lam_k8_8);
u_k7_2 := LIMIT(u_min_2, u_k7_2 - rMPC_AlphaStep * grad_k7_2, u_max_2);
grad_k7_3 := R_w_3 * (u_k7_3 - u_ref_k7_3) + S_w_3 * (u_k7_3 - u_k6_3) + (B_1_3 * lam_k8_1) + (B_2_3 * lam_k8_2) + (B_3_3 * lam_k8_3) + (B_4_3 * lam_k8_4) + (B_5_3 * lam_k8_5) + (B_6_3 * lam_k8_6) + (B_7_3 * lam_k8_7) + (B_8_3 * lam_k8_8);
u_k7_3 := LIMIT(u_min_3, u_k7_3 - rMPC_AlphaStep * grad_k7_3, u_max_3);
grad_k7_4 := R_w_4 * (u_k7_4 - u_ref_k7_4) + S_w_4 * (u_k7_4 - u_k6_4) + (B_1_4 * lam_k8_1) + (B_2_4 * lam_k8_2) + (B_3_4 * lam_k8_3) + (B_4_4 * lam_k8_4) + (B_5_4 * lam_k8_5) + (B_6_4 * lam_k8_6) + (B_7_4 * lam_k8_7) + (B_8_4 * lam_k8_8);
u_k7_4 := LIMIT(u_min_4, u_k7_4 - rMPC_AlphaStep * grad_k7_4, u_max_4);
grad_k7_5 := R_w_5 * (u_k7_5 - u_ref_k7_5) + S_w_5 * (u_k7_5 - u_k6_5) + (B_1_5 * lam_k8_1) + (B_2_5 * lam_k8_2) + (B_3_5 * lam_k8_3) + (B_4_5 * lam_k8_4) + (B_5_5 * lam_k8_5) + (B_6_5 * lam_k8_6) + (B_7_5 * lam_k8_7) + (B_8_5 * lam_k8_8);
u_k7_5 := LIMIT(u_min_5, u_k7_5 - rMPC_AlphaStep * grad_k7_5, u_max_5);
grad_k7_6 := R_w_6 * (u_k7_6 - u_ref_k7_6) + S_w_6 * (u_k7_6 - u_k6_6) + (B_1_6 * lam_k8_1) + (B_2_6 * lam_k8_2) + (B_3_6 * lam_k8_3) + (B_4_6 * lam_k8_4) + (B_5_6 * lam_k8_5) + (B_6_6 * lam_k8_6) + (B_7_6 * lam_k8_7) + (B_8_6 * lam_k8_8);
u_k7_6 := LIMIT(u_min_6, u_k7_6 - rMPC_AlphaStep * grad_k7_6, u_max_6);
grad_k7_7 := R_w_7 * (u_k7_7 - u_ref_k7_7) + S_w_7 * (u_k7_7 - u_k6_7) + (B_1_7 * lam_k8_1) + (B_2_7 * lam_k8_2) + (B_3_7 * lam_k8_3) + (B_4_7 * lam_k8_4) + (B_5_7 * lam_k8_5) + (B_6_7 * lam_k8_6) + (B_7_7 * lam_k8_7) + (B_8_7 * lam_k8_8);
u_k7_7 := LIMIT(u_min_7, u_k7_7 - rMPC_AlphaStep * grad_k7_7, u_max_7);
grad_k7_8 := R_w_8 * (u_k7_8 - u_ref_k7_8) + S_w_8 * (u_k7_8 - u_k6_8) + (B_1_8 * lam_k8_1) + (B_2_8 * lam_k8_2) + (B_3_8 * lam_k8_3) + (B_4_8 * lam_k8_4) + (B_5_8 * lam_k8_5) + (B_6_8 * lam_k8_6) + (B_7_8 * lam_k8_7) + (B_8_8 * lam_k8_8);
u_k7_8 := LIMIT(u_min_8, u_k7_8 - rMPC_AlphaStep * grad_k7_8, u_max_8);

(* ============================================================================================== *)
(* 3.2.3 MPC PROJECTED GRADIENT DESCENT (PGD) ITERATION #3 OVER UNROLLED HORIZON N = 8        *)
(* ============================================================================================== *)
(* --- Forward State Prediction Rollout k = 0 .. 7 --- *)
(* Forward Prediction Step k=0 -> k=1 *)
x_k1_1 := (A_1_1 * x_k0_1) + (A_1_2 * x_k0_2) + (A_1_3 * x_k0_3) + (A_1_4 * x_k0_4) + (A_1_5 * x_k0_5) + (A_1_6 * x_k0_6) + (A_1_7 * x_k0_7) + (A_1_8 * x_k0_8) + (B_1_1 * u_k0_1) + (B_1_2 * u_k0_2) + (B_1_3 * u_k0_3) + (B_1_4 * u_k0_4) + (B_1_5 * u_k0_5) + (B_1_6 * u_k0_6) + (B_1_7 * u_k0_7) + (B_1_8 * u_k0_8);
x_k1_2 := (A_2_1 * x_k0_1) + (A_2_2 * x_k0_2) + (A_2_3 * x_k0_3) + (A_2_4 * x_k0_4) + (A_2_5 * x_k0_5) + (A_2_6 * x_k0_6) + (A_2_7 * x_k0_7) + (A_2_8 * x_k0_8) + (B_2_1 * u_k0_1) + (B_2_2 * u_k0_2) + (B_2_3 * u_k0_3) + (B_2_4 * u_k0_4) + (B_2_5 * u_k0_5) + (B_2_6 * u_k0_6) + (B_2_7 * u_k0_7) + (B_2_8 * u_k0_8) + d_ecc_dist_1;
x_k1_3 := (A_3_1 * x_k0_1) + (A_3_2 * x_k0_2) + (A_3_3 * x_k0_3) + (A_3_4 * x_k0_4) + (A_3_5 * x_k0_5) + (A_3_6 * x_k0_6) + (A_3_7 * x_k0_7) + (A_3_8 * x_k0_8) + (B_3_1 * u_k0_1) + (B_3_2 * u_k0_2) + (B_3_3 * u_k0_3) + (B_3_4 * u_k0_4) + (B_3_5 * u_k0_5) + (B_3_6 * u_k0_6) + (B_3_7 * u_k0_7) + (B_3_8 * u_k0_8);
x_k1_4 := (A_4_1 * x_k0_1) + (A_4_2 * x_k0_2) + (A_4_3 * x_k0_3) + (A_4_4 * x_k0_4) + (A_4_5 * x_k0_5) + (A_4_6 * x_k0_6) + (A_4_7 * x_k0_7) + (A_4_8 * x_k0_8) + (B_4_1 * u_k0_1) + (B_4_2 * u_k0_2) + (B_4_3 * u_k0_3) + (B_4_4 * u_k0_4) + (B_4_5 * u_k0_5) + (B_4_6 * u_k0_6) + (B_4_7 * u_k0_7) + (B_4_8 * u_k0_8) + d_ecc_dist_3;
x_k1_5 := (A_5_1 * x_k0_1) + (A_5_2 * x_k0_2) + (A_5_3 * x_k0_3) + (A_5_4 * x_k0_4) + (A_5_5 * x_k0_5) + (A_5_6 * x_k0_6) + (A_5_7 * x_k0_7) + (A_5_8 * x_k0_8) + (B_5_1 * u_k0_1) + (B_5_2 * u_k0_2) + (B_5_3 * u_k0_3) + (B_5_4 * u_k0_4) + (B_5_5 * u_k0_5) + (B_5_6 * u_k0_6) + (B_5_7 * u_k0_7) + (B_5_8 * u_k0_8);
x_k1_6 := (A_6_1 * x_k0_1) + (A_6_2 * x_k0_2) + (A_6_3 * x_k0_3) + (A_6_4 * x_k0_4) + (A_6_5 * x_k0_5) + (A_6_6 * x_k0_6) + (A_6_7 * x_k0_7) + (A_6_8 * x_k0_8) + (B_6_1 * u_k0_1) + (B_6_2 * u_k0_2) + (B_6_3 * u_k0_3) + (B_6_4 * u_k0_4) + (B_6_5 * u_k0_5) + (B_6_6 * u_k0_6) + (B_6_7 * u_k0_7) + (B_6_8 * u_k0_8) + d_ecc_dist_5;
x_k1_7 := (A_7_1 * x_k0_1) + (A_7_2 * x_k0_2) + (A_7_3 * x_k0_3) + (A_7_4 * x_k0_4) + (A_7_5 * x_k0_5) + (A_7_6 * x_k0_6) + (A_7_7 * x_k0_7) + (A_7_8 * x_k0_8) + (B_7_1 * u_k0_1) + (B_7_2 * u_k0_2) + (B_7_3 * u_k0_3) + (B_7_4 * u_k0_4) + (B_7_5 * u_k0_5) + (B_7_6 * u_k0_6) + (B_7_7 * u_k0_7) + (B_7_8 * u_k0_8);
x_k1_8 := (A_8_1 * x_k0_1) + (A_8_2 * x_k0_2) + (A_8_3 * x_k0_3) + (A_8_4 * x_k0_4) + (A_8_5 * x_k0_5) + (A_8_6 * x_k0_6) + (A_8_7 * x_k0_7) + (A_8_8 * x_k0_8) + (B_8_1 * u_k0_1) + (B_8_2 * u_k0_2) + (B_8_3 * u_k0_3) + (B_8_4 * u_k0_4) + (B_8_5 * u_k0_5) + (B_8_6 * u_k0_6) + (B_8_7 * u_k0_7) + (B_8_8 * u_k0_8) + d_therm_dist_8;
(* Forward Prediction Step k=1 -> k=2 *)
x_k2_1 := (A_1_1 * x_k1_1) + (A_1_2 * x_k1_2) + (A_1_3 * x_k1_3) + (A_1_4 * x_k1_4) + (A_1_5 * x_k1_5) + (A_1_6 * x_k1_6) + (A_1_7 * x_k1_7) + (A_1_8 * x_k1_8) + (B_1_1 * u_k1_1) + (B_1_2 * u_k1_2) + (B_1_3 * u_k1_3) + (B_1_4 * u_k1_4) + (B_1_5 * u_k1_5) + (B_1_6 * u_k1_6) + (B_1_7 * u_k1_7) + (B_1_8 * u_k1_8);
x_k2_2 := (A_2_1 * x_k1_1) + (A_2_2 * x_k1_2) + (A_2_3 * x_k1_3) + (A_2_4 * x_k1_4) + (A_2_5 * x_k1_5) + (A_2_6 * x_k1_6) + (A_2_7 * x_k1_7) + (A_2_8 * x_k1_8) + (B_2_1 * u_k1_1) + (B_2_2 * u_k1_2) + (B_2_3 * u_k1_3) + (B_2_4 * u_k1_4) + (B_2_5 * u_k1_5) + (B_2_6 * u_k1_6) + (B_2_7 * u_k1_7) + (B_2_8 * u_k1_8) + d_ecc_dist_1;
x_k2_3 := (A_3_1 * x_k1_1) + (A_3_2 * x_k1_2) + (A_3_3 * x_k1_3) + (A_3_4 * x_k1_4) + (A_3_5 * x_k1_5) + (A_3_6 * x_k1_6) + (A_3_7 * x_k1_7) + (A_3_8 * x_k1_8) + (B_3_1 * u_k1_1) + (B_3_2 * u_k1_2) + (B_3_3 * u_k1_3) + (B_3_4 * u_k1_4) + (B_3_5 * u_k1_5) + (B_3_6 * u_k1_6) + (B_3_7 * u_k1_7) + (B_3_8 * u_k1_8);
x_k2_4 := (A_4_1 * x_k1_1) + (A_4_2 * x_k1_2) + (A_4_3 * x_k1_3) + (A_4_4 * x_k1_4) + (A_4_5 * x_k1_5) + (A_4_6 * x_k1_6) + (A_4_7 * x_k1_7) + (A_4_8 * x_k1_8) + (B_4_1 * u_k1_1) + (B_4_2 * u_k1_2) + (B_4_3 * u_k1_3) + (B_4_4 * u_k1_4) + (B_4_5 * u_k1_5) + (B_4_6 * u_k1_6) + (B_4_7 * u_k1_7) + (B_4_8 * u_k1_8) + d_ecc_dist_3;
x_k2_5 := (A_5_1 * x_k1_1) + (A_5_2 * x_k1_2) + (A_5_3 * x_k1_3) + (A_5_4 * x_k1_4) + (A_5_5 * x_k1_5) + (A_5_6 * x_k1_6) + (A_5_7 * x_k1_7) + (A_5_8 * x_k1_8) + (B_5_1 * u_k1_1) + (B_5_2 * u_k1_2) + (B_5_3 * u_k1_3) + (B_5_4 * u_k1_4) + (B_5_5 * u_k1_5) + (B_5_6 * u_k1_6) + (B_5_7 * u_k1_7) + (B_5_8 * u_k1_8);
x_k2_6 := (A_6_1 * x_k1_1) + (A_6_2 * x_k1_2) + (A_6_3 * x_k1_3) + (A_6_4 * x_k1_4) + (A_6_5 * x_k1_5) + (A_6_6 * x_k1_6) + (A_6_7 * x_k1_7) + (A_6_8 * x_k1_8) + (B_6_1 * u_k1_1) + (B_6_2 * u_k1_2) + (B_6_3 * u_k1_3) + (B_6_4 * u_k1_4) + (B_6_5 * u_k1_5) + (B_6_6 * u_k1_6) + (B_6_7 * u_k1_7) + (B_6_8 * u_k1_8) + d_ecc_dist_5;
x_k2_7 := (A_7_1 * x_k1_1) + (A_7_2 * x_k1_2) + (A_7_3 * x_k1_3) + (A_7_4 * x_k1_4) + (A_7_5 * x_k1_5) + (A_7_6 * x_k1_6) + (A_7_7 * x_k1_7) + (A_7_8 * x_k1_8) + (B_7_1 * u_k1_1) + (B_7_2 * u_k1_2) + (B_7_3 * u_k1_3) + (B_7_4 * u_k1_4) + (B_7_5 * u_k1_5) + (B_7_6 * u_k1_6) + (B_7_7 * u_k1_7) + (B_7_8 * u_k1_8);
x_k2_8 := (A_8_1 * x_k1_1) + (A_8_2 * x_k1_2) + (A_8_3 * x_k1_3) + (A_8_4 * x_k1_4) + (A_8_5 * x_k1_5) + (A_8_6 * x_k1_6) + (A_8_7 * x_k1_7) + (A_8_8 * x_k1_8) + (B_8_1 * u_k1_1) + (B_8_2 * u_k1_2) + (B_8_3 * u_k1_3) + (B_8_4 * u_k1_4) + (B_8_5 * u_k1_5) + (B_8_6 * u_k1_6) + (B_8_7 * u_k1_7) + (B_8_8 * u_k1_8) + d_therm_dist_8;
(* Forward Prediction Step k=2 -> k=3 *)
x_k3_1 := (A_1_1 * x_k2_1) + (A_1_2 * x_k2_2) + (A_1_3 * x_k2_3) + (A_1_4 * x_k2_4) + (A_1_5 * x_k2_5) + (A_1_6 * x_k2_6) + (A_1_7 * x_k2_7) + (A_1_8 * x_k2_8) + (B_1_1 * u_k2_1) + (B_1_2 * u_k2_2) + (B_1_3 * u_k2_3) + (B_1_4 * u_k2_4) + (B_1_5 * u_k2_5) + (B_1_6 * u_k2_6) + (B_1_7 * u_k2_7) + (B_1_8 * u_k2_8);
x_k3_2 := (A_2_1 * x_k2_1) + (A_2_2 * x_k2_2) + (A_2_3 * x_k2_3) + (A_2_4 * x_k2_4) + (A_2_5 * x_k2_5) + (A_2_6 * x_k2_6) + (A_2_7 * x_k2_7) + (A_2_8 * x_k2_8) + (B_2_1 * u_k2_1) + (B_2_2 * u_k2_2) + (B_2_3 * u_k2_3) + (B_2_4 * u_k2_4) + (B_2_5 * u_k2_5) + (B_2_6 * u_k2_6) + (B_2_7 * u_k2_7) + (B_2_8 * u_k2_8) + d_ecc_dist_1;
x_k3_3 := (A_3_1 * x_k2_1) + (A_3_2 * x_k2_2) + (A_3_3 * x_k2_3) + (A_3_4 * x_k2_4) + (A_3_5 * x_k2_5) + (A_3_6 * x_k2_6) + (A_3_7 * x_k2_7) + (A_3_8 * x_k2_8) + (B_3_1 * u_k2_1) + (B_3_2 * u_k2_2) + (B_3_3 * u_k2_3) + (B_3_4 * u_k2_4) + (B_3_5 * u_k2_5) + (B_3_6 * u_k2_6) + (B_3_7 * u_k2_7) + (B_3_8 * u_k2_8);
x_k3_4 := (A_4_1 * x_k2_1) + (A_4_2 * x_k2_2) + (A_4_3 * x_k2_3) + (A_4_4 * x_k2_4) + (A_4_5 * x_k2_5) + (A_4_6 * x_k2_6) + (A_4_7 * x_k2_7) + (A_4_8 * x_k2_8) + (B_4_1 * u_k2_1) + (B_4_2 * u_k2_2) + (B_4_3 * u_k2_3) + (B_4_4 * u_k2_4) + (B_4_5 * u_k2_5) + (B_4_6 * u_k2_6) + (B_4_7 * u_k2_7) + (B_4_8 * u_k2_8) + d_ecc_dist_3;
x_k3_5 := (A_5_1 * x_k2_1) + (A_5_2 * x_k2_2) + (A_5_3 * x_k2_3) + (A_5_4 * x_k2_4) + (A_5_5 * x_k2_5) + (A_5_6 * x_k2_6) + (A_5_7 * x_k2_7) + (A_5_8 * x_k2_8) + (B_5_1 * u_k2_1) + (B_5_2 * u_k2_2) + (B_5_3 * u_k2_3) + (B_5_4 * u_k2_4) + (B_5_5 * u_k2_5) + (B_5_6 * u_k2_6) + (B_5_7 * u_k2_7) + (B_5_8 * u_k2_8);
x_k3_6 := (A_6_1 * x_k2_1) + (A_6_2 * x_k2_2) + (A_6_3 * x_k2_3) + (A_6_4 * x_k2_4) + (A_6_5 * x_k2_5) + (A_6_6 * x_k2_6) + (A_6_7 * x_k2_7) + (A_6_8 * x_k2_8) + (B_6_1 * u_k2_1) + (B_6_2 * u_k2_2) + (B_6_3 * u_k2_3) + (B_6_4 * u_k2_4) + (B_6_5 * u_k2_5) + (B_6_6 * u_k2_6) + (B_6_7 * u_k2_7) + (B_6_8 * u_k2_8) + d_ecc_dist_5;
x_k3_7 := (A_7_1 * x_k2_1) + (A_7_2 * x_k2_2) + (A_7_3 * x_k2_3) + (A_7_4 * x_k2_4) + (A_7_5 * x_k2_5) + (A_7_6 * x_k2_6) + (A_7_7 * x_k2_7) + (A_7_8 * x_k2_8) + (B_7_1 * u_k2_1) + (B_7_2 * u_k2_2) + (B_7_3 * u_k2_3) + (B_7_4 * u_k2_4) + (B_7_5 * u_k2_5) + (B_7_6 * u_k2_6) + (B_7_7 * u_k2_7) + (B_7_8 * u_k2_8);
x_k3_8 := (A_8_1 * x_k2_1) + (A_8_2 * x_k2_2) + (A_8_3 * x_k2_3) + (A_8_4 * x_k2_4) + (A_8_5 * x_k2_5) + (A_8_6 * x_k2_6) + (A_8_7 * x_k2_7) + (A_8_8 * x_k2_8) + (B_8_1 * u_k2_1) + (B_8_2 * u_k2_2) + (B_8_3 * u_k2_3) + (B_8_4 * u_k2_4) + (B_8_5 * u_k2_5) + (B_8_6 * u_k2_6) + (B_8_7 * u_k2_7) + (B_8_8 * u_k2_8) + d_therm_dist_8;
(* Forward Prediction Step k=3 -> k=4 *)
x_k4_1 := (A_1_1 * x_k3_1) + (A_1_2 * x_k3_2) + (A_1_3 * x_k3_3) + (A_1_4 * x_k3_4) + (A_1_5 * x_k3_5) + (A_1_6 * x_k3_6) + (A_1_7 * x_k3_7) + (A_1_8 * x_k3_8) + (B_1_1 * u_k3_1) + (B_1_2 * u_k3_2) + (B_1_3 * u_k3_3) + (B_1_4 * u_k3_4) + (B_1_5 * u_k3_5) + (B_1_6 * u_k3_6) + (B_1_7 * u_k3_7) + (B_1_8 * u_k3_8);
x_k4_2 := (A_2_1 * x_k3_1) + (A_2_2 * x_k3_2) + (A_2_3 * x_k3_3) + (A_2_4 * x_k3_4) + (A_2_5 * x_k3_5) + (A_2_6 * x_k3_6) + (A_2_7 * x_k3_7) + (A_2_8 * x_k3_8) + (B_2_1 * u_k3_1) + (B_2_2 * u_k3_2) + (B_2_3 * u_k3_3) + (B_2_4 * u_k3_4) + (B_2_5 * u_k3_5) + (B_2_6 * u_k3_6) + (B_2_7 * u_k3_7) + (B_2_8 * u_k3_8) + d_ecc_dist_1;
x_k4_3 := (A_3_1 * x_k3_1) + (A_3_2 * x_k3_2) + (A_3_3 * x_k3_3) + (A_3_4 * x_k3_4) + (A_3_5 * x_k3_5) + (A_3_6 * x_k3_6) + (A_3_7 * x_k3_7) + (A_3_8 * x_k3_8) + (B_3_1 * u_k3_1) + (B_3_2 * u_k3_2) + (B_3_3 * u_k3_3) + (B_3_4 * u_k3_4) + (B_3_5 * u_k3_5) + (B_3_6 * u_k3_6) + (B_3_7 * u_k3_7) + (B_3_8 * u_k3_8);
x_k4_4 := (A_4_1 * x_k3_1) + (A_4_2 * x_k3_2) + (A_4_3 * x_k3_3) + (A_4_4 * x_k3_4) + (A_4_5 * x_k3_5) + (A_4_6 * x_k3_6) + (A_4_7 * x_k3_7) + (A_4_8 * x_k3_8) + (B_4_1 * u_k3_1) + (B_4_2 * u_k3_2) + (B_4_3 * u_k3_3) + (B_4_4 * u_k3_4) + (B_4_5 * u_k3_5) + (B_4_6 * u_k3_6) + (B_4_7 * u_k3_7) + (B_4_8 * u_k3_8) + d_ecc_dist_3;
x_k4_5 := (A_5_1 * x_k3_1) + (A_5_2 * x_k3_2) + (A_5_3 * x_k3_3) + (A_5_4 * x_k3_4) + (A_5_5 * x_k3_5) + (A_5_6 * x_k3_6) + (A_5_7 * x_k3_7) + (A_5_8 * x_k3_8) + (B_5_1 * u_k3_1) + (B_5_2 * u_k3_2) + (B_5_3 * u_k3_3) + (B_5_4 * u_k3_4) + (B_5_5 * u_k3_5) + (B_5_6 * u_k3_6) + (B_5_7 * u_k3_7) + (B_5_8 * u_k3_8);
x_k4_6 := (A_6_1 * x_k3_1) + (A_6_2 * x_k3_2) + (A_6_3 * x_k3_3) + (A_6_4 * x_k3_4) + (A_6_5 * x_k3_5) + (A_6_6 * x_k3_6) + (A_6_7 * x_k3_7) + (A_6_8 * x_k3_8) + (B_6_1 * u_k3_1) + (B_6_2 * u_k3_2) + (B_6_3 * u_k3_3) + (B_6_4 * u_k3_4) + (B_6_5 * u_k3_5) + (B_6_6 * u_k3_6) + (B_6_7 * u_k3_7) + (B_6_8 * u_k3_8) + d_ecc_dist_5;
x_k4_7 := (A_7_1 * x_k3_1) + (A_7_2 * x_k3_2) + (A_7_3 * x_k3_3) + (A_7_4 * x_k3_4) + (A_7_5 * x_k3_5) + (A_7_6 * x_k3_6) + (A_7_7 * x_k3_7) + (A_7_8 * x_k3_8) + (B_7_1 * u_k3_1) + (B_7_2 * u_k3_2) + (B_7_3 * u_k3_3) + (B_7_4 * u_k3_4) + (B_7_5 * u_k3_5) + (B_7_6 * u_k3_6) + (B_7_7 * u_k3_7) + (B_7_8 * u_k3_8);
x_k4_8 := (A_8_1 * x_k3_1) + (A_8_2 * x_k3_2) + (A_8_3 * x_k3_3) + (A_8_4 * x_k3_4) + (A_8_5 * x_k3_5) + (A_8_6 * x_k3_6) + (A_8_7 * x_k3_7) + (A_8_8 * x_k3_8) + (B_8_1 * u_k3_1) + (B_8_2 * u_k3_2) + (B_8_3 * u_k3_3) + (B_8_4 * u_k3_4) + (B_8_5 * u_k3_5) + (B_8_6 * u_k3_6) + (B_8_7 * u_k3_7) + (B_8_8 * u_k3_8) + d_therm_dist_8;
(* Forward Prediction Step k=4 -> k=5 *)
x_k5_1 := (A_1_1 * x_k4_1) + (A_1_2 * x_k4_2) + (A_1_3 * x_k4_3) + (A_1_4 * x_k4_4) + (A_1_5 * x_k4_5) + (A_1_6 * x_k4_6) + (A_1_7 * x_k4_7) + (A_1_8 * x_k4_8) + (B_1_1 * u_k4_1) + (B_1_2 * u_k4_2) + (B_1_3 * u_k4_3) + (B_1_4 * u_k4_4) + (B_1_5 * u_k4_5) + (B_1_6 * u_k4_6) + (B_1_7 * u_k4_7) + (B_1_8 * u_k4_8);
x_k5_2 := (A_2_1 * x_k4_1) + (A_2_2 * x_k4_2) + (A_2_3 * x_k4_3) + (A_2_4 * x_k4_4) + (A_2_5 * x_k4_5) + (A_2_6 * x_k4_6) + (A_2_7 * x_k4_7) + (A_2_8 * x_k4_8) + (B_2_1 * u_k4_1) + (B_2_2 * u_k4_2) + (B_2_3 * u_k4_3) + (B_2_4 * u_k4_4) + (B_2_5 * u_k4_5) + (B_2_6 * u_k4_6) + (B_2_7 * u_k4_7) + (B_2_8 * u_k4_8) + d_ecc_dist_1;
x_k5_3 := (A_3_1 * x_k4_1) + (A_3_2 * x_k4_2) + (A_3_3 * x_k4_3) + (A_3_4 * x_k4_4) + (A_3_5 * x_k4_5) + (A_3_6 * x_k4_6) + (A_3_7 * x_k4_7) + (A_3_8 * x_k4_8) + (B_3_1 * u_k4_1) + (B_3_2 * u_k4_2) + (B_3_3 * u_k4_3) + (B_3_4 * u_k4_4) + (B_3_5 * u_k4_5) + (B_3_6 * u_k4_6) + (B_3_7 * u_k4_7) + (B_3_8 * u_k4_8);
x_k5_4 := (A_4_1 * x_k4_1) + (A_4_2 * x_k4_2) + (A_4_3 * x_k4_3) + (A_4_4 * x_k4_4) + (A_4_5 * x_k4_5) + (A_4_6 * x_k4_6) + (A_4_7 * x_k4_7) + (A_4_8 * x_k4_8) + (B_4_1 * u_k4_1) + (B_4_2 * u_k4_2) + (B_4_3 * u_k4_3) + (B_4_4 * u_k4_4) + (B_4_5 * u_k4_5) + (B_4_6 * u_k4_6) + (B_4_7 * u_k4_7) + (B_4_8 * u_k4_8) + d_ecc_dist_3;
x_k5_5 := (A_5_1 * x_k4_1) + (A_5_2 * x_k4_2) + (A_5_3 * x_k4_3) + (A_5_4 * x_k4_4) + (A_5_5 * x_k4_5) + (A_5_6 * x_k4_6) + (A_5_7 * x_k4_7) + (A_5_8 * x_k4_8) + (B_5_1 * u_k4_1) + (B_5_2 * u_k4_2) + (B_5_3 * u_k4_3) + (B_5_4 * u_k4_4) + (B_5_5 * u_k4_5) + (B_5_6 * u_k4_6) + (B_5_7 * u_k4_7) + (B_5_8 * u_k4_8);
x_k5_6 := (A_6_1 * x_k4_1) + (A_6_2 * x_k4_2) + (A_6_3 * x_k4_3) + (A_6_4 * x_k4_4) + (A_6_5 * x_k4_5) + (A_6_6 * x_k4_6) + (A_6_7 * x_k4_7) + (A_6_8 * x_k4_8) + (B_6_1 * u_k4_1) + (B_6_2 * u_k4_2) + (B_6_3 * u_k4_3) + (B_6_4 * u_k4_4) + (B_6_5 * u_k4_5) + (B_6_6 * u_k4_6) + (B_6_7 * u_k4_7) + (B_6_8 * u_k4_8) + d_ecc_dist_5;
x_k5_7 := (A_7_1 * x_k4_1) + (A_7_2 * x_k4_2) + (A_7_3 * x_k4_3) + (A_7_4 * x_k4_4) + (A_7_5 * x_k4_5) + (A_7_6 * x_k4_6) + (A_7_7 * x_k4_7) + (A_7_8 * x_k4_8) + (B_7_1 * u_k4_1) + (B_7_2 * u_k4_2) + (B_7_3 * u_k4_3) + (B_7_4 * u_k4_4) + (B_7_5 * u_k4_5) + (B_7_6 * u_k4_6) + (B_7_7 * u_k4_7) + (B_7_8 * u_k4_8);
x_k5_8 := (A_8_1 * x_k4_1) + (A_8_2 * x_k4_2) + (A_8_3 * x_k4_3) + (A_8_4 * x_k4_4) + (A_8_5 * x_k4_5) + (A_8_6 * x_k4_6) + (A_8_7 * x_k4_7) + (A_8_8 * x_k4_8) + (B_8_1 * u_k4_1) + (B_8_2 * u_k4_2) + (B_8_3 * u_k4_3) + (B_8_4 * u_k4_4) + (B_8_5 * u_k4_5) + (B_8_6 * u_k4_6) + (B_8_7 * u_k4_7) + (B_8_8 * u_k4_8) + d_therm_dist_8;
(* Forward Prediction Step k=5 -> k=6 *)
x_k6_1 := (A_1_1 * x_k5_1) + (A_1_2 * x_k5_2) + (A_1_3 * x_k5_3) + (A_1_4 * x_k5_4) + (A_1_5 * x_k5_5) + (A_1_6 * x_k5_6) + (A_1_7 * x_k5_7) + (A_1_8 * x_k5_8) + (B_1_1 * u_k5_1) + (B_1_2 * u_k5_2) + (B_1_3 * u_k5_3) + (B_1_4 * u_k5_4) + (B_1_5 * u_k5_5) + (B_1_6 * u_k5_6) + (B_1_7 * u_k5_7) + (B_1_8 * u_k5_8);
x_k6_2 := (A_2_1 * x_k5_1) + (A_2_2 * x_k5_2) + (A_2_3 * x_k5_3) + (A_2_4 * x_k5_4) + (A_2_5 * x_k5_5) + (A_2_6 * x_k5_6) + (A_2_7 * x_k5_7) + (A_2_8 * x_k5_8) + (B_2_1 * u_k5_1) + (B_2_2 * u_k5_2) + (B_2_3 * u_k5_3) + (B_2_4 * u_k5_4) + (B_2_5 * u_k5_5) + (B_2_6 * u_k5_6) + (B_2_7 * u_k5_7) + (B_2_8 * u_k5_8) + d_ecc_dist_1;
x_k6_3 := (A_3_1 * x_k5_1) + (A_3_2 * x_k5_2) + (A_3_3 * x_k5_3) + (A_3_4 * x_k5_4) + (A_3_5 * x_k5_5) + (A_3_6 * x_k5_6) + (A_3_7 * x_k5_7) + (A_3_8 * x_k5_8) + (B_3_1 * u_k5_1) + (B_3_2 * u_k5_2) + (B_3_3 * u_k5_3) + (B_3_4 * u_k5_4) + (B_3_5 * u_k5_5) + (B_3_6 * u_k5_6) + (B_3_7 * u_k5_7) + (B_3_8 * u_k5_8);
x_k6_4 := (A_4_1 * x_k5_1) + (A_4_2 * x_k5_2) + (A_4_3 * x_k5_3) + (A_4_4 * x_k5_4) + (A_4_5 * x_k5_5) + (A_4_6 * x_k5_6) + (A_4_7 * x_k5_7) + (A_4_8 * x_k5_8) + (B_4_1 * u_k5_1) + (B_4_2 * u_k5_2) + (B_4_3 * u_k5_3) + (B_4_4 * u_k5_4) + (B_4_5 * u_k5_5) + (B_4_6 * u_k5_6) + (B_4_7 * u_k5_7) + (B_4_8 * u_k5_8) + d_ecc_dist_3;
x_k6_5 := (A_5_1 * x_k5_1) + (A_5_2 * x_k5_2) + (A_5_3 * x_k5_3) + (A_5_4 * x_k5_4) + (A_5_5 * x_k5_5) + (A_5_6 * x_k5_6) + (A_5_7 * x_k5_7) + (A_5_8 * x_k5_8) + (B_5_1 * u_k5_1) + (B_5_2 * u_k5_2) + (B_5_3 * u_k5_3) + (B_5_4 * u_k5_4) + (B_5_5 * u_k5_5) + (B_5_6 * u_k5_6) + (B_5_7 * u_k5_7) + (B_5_8 * u_k5_8);
x_k6_6 := (A_6_1 * x_k5_1) + (A_6_2 * x_k5_2) + (A_6_3 * x_k5_3) + (A_6_4 * x_k5_4) + (A_6_5 * x_k5_5) + (A_6_6 * x_k5_6) + (A_6_7 * x_k5_7) + (A_6_8 * x_k5_8) + (B_6_1 * u_k5_1) + (B_6_2 * u_k5_2) + (B_6_3 * u_k5_3) + (B_6_4 * u_k5_4) + (B_6_5 * u_k5_5) + (B_6_6 * u_k5_6) + (B_6_7 * u_k5_7) + (B_6_8 * u_k5_8) + d_ecc_dist_5;
x_k6_7 := (A_7_1 * x_k5_1) + (A_7_2 * x_k5_2) + (A_7_3 * x_k5_3) + (A_7_4 * x_k5_4) + (A_7_5 * x_k5_5) + (A_7_6 * x_k5_6) + (A_7_7 * x_k5_7) + (A_7_8 * x_k5_8) + (B_7_1 * u_k5_1) + (B_7_2 * u_k5_2) + (B_7_3 * u_k5_3) + (B_7_4 * u_k5_4) + (B_7_5 * u_k5_5) + (B_7_6 * u_k5_6) + (B_7_7 * u_k5_7) + (B_7_8 * u_k5_8);
x_k6_8 := (A_8_1 * x_k5_1) + (A_8_2 * x_k5_2) + (A_8_3 * x_k5_3) + (A_8_4 * x_k5_4) + (A_8_5 * x_k5_5) + (A_8_6 * x_k5_6) + (A_8_7 * x_k5_7) + (A_8_8 * x_k5_8) + (B_8_1 * u_k5_1) + (B_8_2 * u_k5_2) + (B_8_3 * u_k5_3) + (B_8_4 * u_k5_4) + (B_8_5 * u_k5_5) + (B_8_6 * u_k5_6) + (B_8_7 * u_k5_7) + (B_8_8 * u_k5_8) + d_therm_dist_8;
(* Forward Prediction Step k=6 -> k=7 *)
x_k7_1 := (A_1_1 * x_k6_1) + (A_1_2 * x_k6_2) + (A_1_3 * x_k6_3) + (A_1_4 * x_k6_4) + (A_1_5 * x_k6_5) + (A_1_6 * x_k6_6) + (A_1_7 * x_k6_7) + (A_1_8 * x_k6_8) + (B_1_1 * u_k6_1) + (B_1_2 * u_k6_2) + (B_1_3 * u_k6_3) + (B_1_4 * u_k6_4) + (B_1_5 * u_k6_5) + (B_1_6 * u_k6_6) + (B_1_7 * u_k6_7) + (B_1_8 * u_k6_8);
x_k7_2 := (A_2_1 * x_k6_1) + (A_2_2 * x_k6_2) + (A_2_3 * x_k6_3) + (A_2_4 * x_k6_4) + (A_2_5 * x_k6_5) + (A_2_6 * x_k6_6) + (A_2_7 * x_k6_7) + (A_2_8 * x_k6_8) + (B_2_1 * u_k6_1) + (B_2_2 * u_k6_2) + (B_2_3 * u_k6_3) + (B_2_4 * u_k6_4) + (B_2_5 * u_k6_5) + (B_2_6 * u_k6_6) + (B_2_7 * u_k6_7) + (B_2_8 * u_k6_8) + d_ecc_dist_1;
x_k7_3 := (A_3_1 * x_k6_1) + (A_3_2 * x_k6_2) + (A_3_3 * x_k6_3) + (A_3_4 * x_k6_4) + (A_3_5 * x_k6_5) + (A_3_6 * x_k6_6) + (A_3_7 * x_k6_7) + (A_3_8 * x_k6_8) + (B_3_1 * u_k6_1) + (B_3_2 * u_k6_2) + (B_3_3 * u_k6_3) + (B_3_4 * u_k6_4) + (B_3_5 * u_k6_5) + (B_3_6 * u_k6_6) + (B_3_7 * u_k6_7) + (B_3_8 * u_k6_8);
x_k7_4 := (A_4_1 * x_k6_1) + (A_4_2 * x_k6_2) + (A_4_3 * x_k6_3) + (A_4_4 * x_k6_4) + (A_4_5 * x_k6_5) + (A_4_6 * x_k6_6) + (A_4_7 * x_k6_7) + (A_4_8 * x_k6_8) + (B_4_1 * u_k6_1) + (B_4_2 * u_k6_2) + (B_4_3 * u_k6_3) + (B_4_4 * u_k6_4) + (B_4_5 * u_k6_5) + (B_4_6 * u_k6_6) + (B_4_7 * u_k6_7) + (B_4_8 * u_k6_8) + d_ecc_dist_3;
x_k7_5 := (A_5_1 * x_k6_1) + (A_5_2 * x_k6_2) + (A_5_3 * x_k6_3) + (A_5_4 * x_k6_4) + (A_5_5 * x_k6_5) + (A_5_6 * x_k6_6) + (A_5_7 * x_k6_7) + (A_5_8 * x_k6_8) + (B_5_1 * u_k6_1) + (B_5_2 * u_k6_2) + (B_5_3 * u_k6_3) + (B_5_4 * u_k6_4) + (B_5_5 * u_k6_5) + (B_5_6 * u_k6_6) + (B_5_7 * u_k6_7) + (B_5_8 * u_k6_8);
x_k7_6 := (A_6_1 * x_k6_1) + (A_6_2 * x_k6_2) + (A_6_3 * x_k6_3) + (A_6_4 * x_k6_4) + (A_6_5 * x_k6_5) + (A_6_6 * x_k6_6) + (A_6_7 * x_k6_7) + (A_6_8 * x_k6_8) + (B_6_1 * u_k6_1) + (B_6_2 * u_k6_2) + (B_6_3 * u_k6_3) + (B_6_4 * u_k6_4) + (B_6_5 * u_k6_5) + (B_6_6 * u_k6_6) + (B_6_7 * u_k6_7) + (B_6_8 * u_k6_8) + d_ecc_dist_5;
x_k7_7 := (A_7_1 * x_k6_1) + (A_7_2 * x_k6_2) + (A_7_3 * x_k6_3) + (A_7_4 * x_k6_4) + (A_7_5 * x_k6_5) + (A_7_6 * x_k6_6) + (A_7_7 * x_k6_7) + (A_7_8 * x_k6_8) + (B_7_1 * u_k6_1) + (B_7_2 * u_k6_2) + (B_7_3 * u_k6_3) + (B_7_4 * u_k6_4) + (B_7_5 * u_k6_5) + (B_7_6 * u_k6_6) + (B_7_7 * u_k6_7) + (B_7_8 * u_k6_8);
x_k7_8 := (A_8_1 * x_k6_1) + (A_8_2 * x_k6_2) + (A_8_3 * x_k6_3) + (A_8_4 * x_k6_4) + (A_8_5 * x_k6_5) + (A_8_6 * x_k6_6) + (A_8_7 * x_k6_7) + (A_8_8 * x_k6_8) + (B_8_1 * u_k6_1) + (B_8_2 * u_k6_2) + (B_8_3 * u_k6_3) + (B_8_4 * u_k6_4) + (B_8_5 * u_k6_5) + (B_8_6 * u_k6_6) + (B_8_7 * u_k6_7) + (B_8_8 * u_k6_8) + d_therm_dist_8;
(* Forward Prediction Step k=7 -> k=8 *)
x_k8_1 := (A_1_1 * x_k7_1) + (A_1_2 * x_k7_2) + (A_1_3 * x_k7_3) + (A_1_4 * x_k7_4) + (A_1_5 * x_k7_5) + (A_1_6 * x_k7_6) + (A_1_7 * x_k7_7) + (A_1_8 * x_k7_8) + (B_1_1 * u_k7_1) + (B_1_2 * u_k7_2) + (B_1_3 * u_k7_3) + (B_1_4 * u_k7_4) + (B_1_5 * u_k7_5) + (B_1_6 * u_k7_6) + (B_1_7 * u_k7_7) + (B_1_8 * u_k7_8);
x_k8_2 := (A_2_1 * x_k7_1) + (A_2_2 * x_k7_2) + (A_2_3 * x_k7_3) + (A_2_4 * x_k7_4) + (A_2_5 * x_k7_5) + (A_2_6 * x_k7_6) + (A_2_7 * x_k7_7) + (A_2_8 * x_k7_8) + (B_2_1 * u_k7_1) + (B_2_2 * u_k7_2) + (B_2_3 * u_k7_3) + (B_2_4 * u_k7_4) + (B_2_5 * u_k7_5) + (B_2_6 * u_k7_6) + (B_2_7 * u_k7_7) + (B_2_8 * u_k7_8) + d_ecc_dist_1;
x_k8_3 := (A_3_1 * x_k7_1) + (A_3_2 * x_k7_2) + (A_3_3 * x_k7_3) + (A_3_4 * x_k7_4) + (A_3_5 * x_k7_5) + (A_3_6 * x_k7_6) + (A_3_7 * x_k7_7) + (A_3_8 * x_k7_8) + (B_3_1 * u_k7_1) + (B_3_2 * u_k7_2) + (B_3_3 * u_k7_3) + (B_3_4 * u_k7_4) + (B_3_5 * u_k7_5) + (B_3_6 * u_k7_6) + (B_3_7 * u_k7_7) + (B_3_8 * u_k7_8);
x_k8_4 := (A_4_1 * x_k7_1) + (A_4_2 * x_k7_2) + (A_4_3 * x_k7_3) + (A_4_4 * x_k7_4) + (A_4_5 * x_k7_5) + (A_4_6 * x_k7_6) + (A_4_7 * x_k7_7) + (A_4_8 * x_k7_8) + (B_4_1 * u_k7_1) + (B_4_2 * u_k7_2) + (B_4_3 * u_k7_3) + (B_4_4 * u_k7_4) + (B_4_5 * u_k7_5) + (B_4_6 * u_k7_6) + (B_4_7 * u_k7_7) + (B_4_8 * u_k7_8) + d_ecc_dist_3;
x_k8_5 := (A_5_1 * x_k7_1) + (A_5_2 * x_k7_2) + (A_5_3 * x_k7_3) + (A_5_4 * x_k7_4) + (A_5_5 * x_k7_5) + (A_5_6 * x_k7_6) + (A_5_7 * x_k7_7) + (A_5_8 * x_k7_8) + (B_5_1 * u_k7_1) + (B_5_2 * u_k7_2) + (B_5_3 * u_k7_3) + (B_5_4 * u_k7_4) + (B_5_5 * u_k7_5) + (B_5_6 * u_k7_6) + (B_5_7 * u_k7_7) + (B_5_8 * u_k7_8);
x_k8_6 := (A_6_1 * x_k7_1) + (A_6_2 * x_k7_2) + (A_6_3 * x_k7_3) + (A_6_4 * x_k7_4) + (A_6_5 * x_k7_5) + (A_6_6 * x_k7_6) + (A_6_7 * x_k7_7) + (A_6_8 * x_k7_8) + (B_6_1 * u_k7_1) + (B_6_2 * u_k7_2) + (B_6_3 * u_k7_3) + (B_6_4 * u_k7_4) + (B_6_5 * u_k7_5) + (B_6_6 * u_k7_6) + (B_6_7 * u_k7_7) + (B_6_8 * u_k7_8) + d_ecc_dist_5;
x_k8_7 := (A_7_1 * x_k7_1) + (A_7_2 * x_k7_2) + (A_7_3 * x_k7_3) + (A_7_4 * x_k7_4) + (A_7_5 * x_k7_5) + (A_7_6 * x_k7_6) + (A_7_7 * x_k7_7) + (A_7_8 * x_k7_8) + (B_7_1 * u_k7_1) + (B_7_2 * u_k7_2) + (B_7_3 * u_k7_3) + (B_7_4 * u_k7_4) + (B_7_5 * u_k7_5) + (B_7_6 * u_k7_6) + (B_7_7 * u_k7_7) + (B_7_8 * u_k7_8);
x_k8_8 := (A_8_1 * x_k7_1) + (A_8_2 * x_k7_2) + (A_8_3 * x_k7_3) + (A_8_4 * x_k7_4) + (A_8_5 * x_k7_5) + (A_8_6 * x_k7_6) + (A_8_7 * x_k7_7) + (A_8_8 * x_k7_8) + (B_8_1 * u_k7_1) + (B_8_2 * u_k7_2) + (B_8_3 * u_k7_3) + (B_8_4 * u_k7_4) + (B_8_5 * u_k7_5) + (B_8_6 * u_k7_6) + (B_8_7 * u_k7_7) + (B_8_8 * u_k7_8) + d_therm_dist_8;

(* --- Terminal Costate Boundary Condition lam_k8 = P * (x_k8 - x_ref_k8) --- *)
lam_k8_1 := P_w_1 * (x_k8_1 - x_ref_k8_1);
lam_k8_2 := P_w_2 * (x_k8_2 - x_ref_k8_2);
lam_k8_3 := P_w_3 * (x_k8_3 - x_ref_k8_3);
lam_k8_4 := P_w_4 * (x_k8_4 - x_ref_k8_4);
lam_k8_5 := P_w_5 * (x_k8_5 - x_ref_k8_5);
lam_k8_6 := P_w_6 * (x_k8_6 - x_ref_k8_6);
lam_k8_7 := P_w_7 * (x_k8_7 - x_ref_k8_7);
lam_k8_8 := P_w_8 * (x_k8_8 - x_ref_k8_8);

(* --- Backward Adjoint Costate Rollout k = 7 DOWNTO 0: lam_k = Q*(x_k - x_ref_k) + A^T * lam_k+1 --- *)
(* Backward Costate Step k=7 *)
lam_k7_1 := Q_w_1 * (x_k7_1 - x_ref_k7_1) + (A_1_1 * lam_k8_1) + (A_2_1 * lam_k8_2) + (A_3_1 * lam_k8_3) + (A_4_1 * lam_k8_4) + (A_5_1 * lam_k8_5) + (A_6_1 * lam_k8_6) + (A_7_1 * lam_k8_7) + (A_8_1 * lam_k8_8);
lam_k7_2 := Q_w_2 * (x_k7_2 - x_ref_k7_2) + (A_1_2 * lam_k8_1) + (A_2_2 * lam_k8_2) + (A_3_2 * lam_k8_3) + (A_4_2 * lam_k8_4) + (A_5_2 * lam_k8_5) + (A_6_2 * lam_k8_6) + (A_7_2 * lam_k8_7) + (A_8_2 * lam_k8_8);
lam_k7_3 := Q_w_3 * (x_k7_3 - x_ref_k7_3) + (A_1_3 * lam_k8_1) + (A_2_3 * lam_k8_2) + (A_3_3 * lam_k8_3) + (A_4_3 * lam_k8_4) + (A_5_3 * lam_k8_5) + (A_6_3 * lam_k8_6) + (A_7_3 * lam_k8_7) + (A_8_3 * lam_k8_8);
lam_k7_4 := Q_w_4 * (x_k7_4 - x_ref_k7_4) + (A_1_4 * lam_k8_1) + (A_2_4 * lam_k8_2) + (A_3_4 * lam_k8_3) + (A_4_4 * lam_k8_4) + (A_5_4 * lam_k8_5) + (A_6_4 * lam_k8_6) + (A_7_4 * lam_k8_7) + (A_8_4 * lam_k8_8);
lam_k7_5 := Q_w_5 * (x_k7_5 - x_ref_k7_5) + (A_1_5 * lam_k8_1) + (A_2_5 * lam_k8_2) + (A_3_5 * lam_k8_3) + (A_4_5 * lam_k8_4) + (A_5_5 * lam_k8_5) + (A_6_5 * lam_k8_6) + (A_7_5 * lam_k8_7) + (A_8_5 * lam_k8_8);
lam_k7_6 := Q_w_6 * (x_k7_6 - x_ref_k7_6) + (A_1_6 * lam_k8_1) + (A_2_6 * lam_k8_2) + (A_3_6 * lam_k8_3) + (A_4_6 * lam_k8_4) + (A_5_6 * lam_k8_5) + (A_6_6 * lam_k8_6) + (A_7_6 * lam_k8_7) + (A_8_6 * lam_k8_8);
lam_k7_7 := Q_w_7 * (x_k7_7 - x_ref_k7_7) + (A_1_7 * lam_k8_1) + (A_2_7 * lam_k8_2) + (A_3_7 * lam_k8_3) + (A_4_7 * lam_k8_4) + (A_5_7 * lam_k8_5) + (A_6_7 * lam_k8_6) + (A_7_7 * lam_k8_7) + (A_8_7 * lam_k8_8);
lam_k7_8 := Q_w_8 * (x_k7_8 - x_ref_k7_8) + (A_1_8 * lam_k8_1) + (A_2_8 * lam_k8_2) + (A_3_8 * lam_k8_3) + (A_4_8 * lam_k8_4) + (A_5_8 * lam_k8_5) + (A_6_8 * lam_k8_6) + (A_7_8 * lam_k8_7) + (A_8_8 * lam_k8_8);
(* Backward Costate Step k=6 *)
lam_k6_1 := Q_w_1 * (x_k6_1 - x_ref_k6_1) + (A_1_1 * lam_k7_1) + (A_2_1 * lam_k7_2) + (A_3_1 * lam_k7_3) + (A_4_1 * lam_k7_4) + (A_5_1 * lam_k7_5) + (A_6_1 * lam_k7_6) + (A_7_1 * lam_k7_7) + (A_8_1 * lam_k7_8);
lam_k6_2 := Q_w_2 * (x_k6_2 - x_ref_k6_2) + (A_1_2 * lam_k7_1) + (A_2_2 * lam_k7_2) + (A_3_2 * lam_k7_3) + (A_4_2 * lam_k7_4) + (A_5_2 * lam_k7_5) + (A_6_2 * lam_k7_6) + (A_7_2 * lam_k7_7) + (A_8_2 * lam_k7_8);
lam_k6_3 := Q_w_3 * (x_k6_3 - x_ref_k6_3) + (A_1_3 * lam_k7_1) + (A_2_3 * lam_k7_2) + (A_3_3 * lam_k7_3) + (A_4_3 * lam_k7_4) + (A_5_3 * lam_k7_5) + (A_6_3 * lam_k7_6) + (A_7_3 * lam_k7_7) + (A_8_3 * lam_k7_8);
lam_k6_4 := Q_w_4 * (x_k6_4 - x_ref_k6_4) + (A_1_4 * lam_k7_1) + (A_2_4 * lam_k7_2) + (A_3_4 * lam_k7_3) + (A_4_4 * lam_k7_4) + (A_5_4 * lam_k7_5) + (A_6_4 * lam_k7_6) + (A_7_4 * lam_k7_7) + (A_8_4 * lam_k7_8);
lam_k6_5 := Q_w_5 * (x_k6_5 - x_ref_k6_5) + (A_1_5 * lam_k7_1) + (A_2_5 * lam_k7_2) + (A_3_5 * lam_k7_3) + (A_4_5 * lam_k7_4) + (A_5_5 * lam_k7_5) + (A_6_5 * lam_k7_6) + (A_7_5 * lam_k7_7) + (A_8_5 * lam_k7_8);
lam_k6_6 := Q_w_6 * (x_k6_6 - x_ref_k6_6) + (A_1_6 * lam_k7_1) + (A_2_6 * lam_k7_2) + (A_3_6 * lam_k7_3) + (A_4_6 * lam_k7_4) + (A_5_6 * lam_k7_5) + (A_6_6 * lam_k7_6) + (A_7_6 * lam_k7_7) + (A_8_6 * lam_k7_8);
lam_k6_7 := Q_w_7 * (x_k6_7 - x_ref_k6_7) + (A_1_7 * lam_k7_1) + (A_2_7 * lam_k7_2) + (A_3_7 * lam_k7_3) + (A_4_7 * lam_k7_4) + (A_5_7 * lam_k7_5) + (A_6_7 * lam_k7_6) + (A_7_7 * lam_k7_7) + (A_8_7 * lam_k7_8);
lam_k6_8 := Q_w_8 * (x_k6_8 - x_ref_k6_8) + (A_1_8 * lam_k7_1) + (A_2_8 * lam_k7_2) + (A_3_8 * lam_k7_3) + (A_4_8 * lam_k7_4) + (A_5_8 * lam_k7_5) + (A_6_8 * lam_k7_6) + (A_7_8 * lam_k7_7) + (A_8_8 * lam_k7_8);
(* Backward Costate Step k=5 *)
lam_k5_1 := Q_w_1 * (x_k5_1 - x_ref_k5_1) + (A_1_1 * lam_k6_1) + (A_2_1 * lam_k6_2) + (A_3_1 * lam_k6_3) + (A_4_1 * lam_k6_4) + (A_5_1 * lam_k6_5) + (A_6_1 * lam_k6_6) + (A_7_1 * lam_k6_7) + (A_8_1 * lam_k6_8);
lam_k5_2 := Q_w_2 * (x_k5_2 - x_ref_k5_2) + (A_1_2 * lam_k6_1) + (A_2_2 * lam_k6_2) + (A_3_2 * lam_k6_3) + (A_4_2 * lam_k6_4) + (A_5_2 * lam_k6_5) + (A_6_2 * lam_k6_6) + (A_7_2 * lam_k6_7) + (A_8_2 * lam_k6_8);
lam_k5_3 := Q_w_3 * (x_k5_3 - x_ref_k5_3) + (A_1_3 * lam_k6_1) + (A_2_3 * lam_k6_2) + (A_3_3 * lam_k6_3) + (A_4_3 * lam_k6_4) + (A_5_3 * lam_k6_5) + (A_6_3 * lam_k6_6) + (A_7_3 * lam_k6_7) + (A_8_3 * lam_k6_8);
lam_k5_4 := Q_w_4 * (x_k5_4 - x_ref_k5_4) + (A_1_4 * lam_k6_1) + (A_2_4 * lam_k6_2) + (A_3_4 * lam_k6_3) + (A_4_4 * lam_k6_4) + (A_5_4 * lam_k6_5) + (A_6_4 * lam_k6_6) + (A_7_4 * lam_k6_7) + (A_8_4 * lam_k6_8);
lam_k5_5 := Q_w_5 * (x_k5_5 - x_ref_k5_5) + (A_1_5 * lam_k6_1) + (A_2_5 * lam_k6_2) + (A_3_5 * lam_k6_3) + (A_4_5 * lam_k6_4) + (A_5_5 * lam_k6_5) + (A_6_5 * lam_k6_6) + (A_7_5 * lam_k6_7) + (A_8_5 * lam_k6_8);
lam_k5_6 := Q_w_6 * (x_k5_6 - x_ref_k5_6) + (A_1_6 * lam_k6_1) + (A_2_6 * lam_k6_2) + (A_3_6 * lam_k6_3) + (A_4_6 * lam_k6_4) + (A_5_6 * lam_k6_5) + (A_6_6 * lam_k6_6) + (A_7_6 * lam_k6_7) + (A_8_6 * lam_k6_8);
lam_k5_7 := Q_w_7 * (x_k5_7 - x_ref_k5_7) + (A_1_7 * lam_k6_1) + (A_2_7 * lam_k6_2) + (A_3_7 * lam_k6_3) + (A_4_7 * lam_k6_4) + (A_5_7 * lam_k6_5) + (A_6_7 * lam_k6_6) + (A_7_7 * lam_k6_7) + (A_8_7 * lam_k6_8);
lam_k5_8 := Q_w_8 * (x_k5_8 - x_ref_k5_8) + (A_1_8 * lam_k6_1) + (A_2_8 * lam_k6_2) + (A_3_8 * lam_k6_3) + (A_4_8 * lam_k6_4) + (A_5_8 * lam_k6_5) + (A_6_8 * lam_k6_6) + (A_7_8 * lam_k6_7) + (A_8_8 * lam_k6_8);
(* Backward Costate Step k=4 *)
lam_k4_1 := Q_w_1 * (x_k4_1 - x_ref_k4_1) + (A_1_1 * lam_k5_1) + (A_2_1 * lam_k5_2) + (A_3_1 * lam_k5_3) + (A_4_1 * lam_k5_4) + (A_5_1 * lam_k5_5) + (A_6_1 * lam_k5_6) + (A_7_1 * lam_k5_7) + (A_8_1 * lam_k5_8);
lam_k4_2 := Q_w_2 * (x_k4_2 - x_ref_k4_2) + (A_1_2 * lam_k5_1) + (A_2_2 * lam_k5_2) + (A_3_2 * lam_k5_3) + (A_4_2 * lam_k5_4) + (A_5_2 * lam_k5_5) + (A_6_2 * lam_k5_6) + (A_7_2 * lam_k5_7) + (A_8_2 * lam_k5_8);
lam_k4_3 := Q_w_3 * (x_k4_3 - x_ref_k4_3) + (A_1_3 * lam_k5_1) + (A_2_3 * lam_k5_2) + (A_3_3 * lam_k5_3) + (A_4_3 * lam_k5_4) + (A_5_3 * lam_k5_5) + (A_6_3 * lam_k5_6) + (A_7_3 * lam_k5_7) + (A_8_3 * lam_k5_8);
lam_k4_4 := Q_w_4 * (x_k4_4 - x_ref_k4_4) + (A_1_4 * lam_k5_1) + (A_2_4 * lam_k5_2) + (A_3_4 * lam_k5_3) + (A_4_4 * lam_k5_4) + (A_5_4 * lam_k5_5) + (A_6_4 * lam_k5_6) + (A_7_4 * lam_k5_7) + (A_8_4 * lam_k5_8);
lam_k4_5 := Q_w_5 * (x_k4_5 - x_ref_k4_5) + (A_1_5 * lam_k5_1) + (A_2_5 * lam_k5_2) + (A_3_5 * lam_k5_3) + (A_4_5 * lam_k5_4) + (A_5_5 * lam_k5_5) + (A_6_5 * lam_k5_6) + (A_7_5 * lam_k5_7) + (A_8_5 * lam_k5_8);
lam_k4_6 := Q_w_6 * (x_k4_6 - x_ref_k4_6) + (A_1_6 * lam_k5_1) + (A_2_6 * lam_k5_2) + (A_3_6 * lam_k5_3) + (A_4_6 * lam_k5_4) + (A_5_6 * lam_k5_5) + (A_6_6 * lam_k5_6) + (A_7_6 * lam_k5_7) + (A_8_6 * lam_k5_8);
lam_k4_7 := Q_w_7 * (x_k4_7 - x_ref_k4_7) + (A_1_7 * lam_k5_1) + (A_2_7 * lam_k5_2) + (A_3_7 * lam_k5_3) + (A_4_7 * lam_k5_4) + (A_5_7 * lam_k5_5) + (A_6_7 * lam_k5_6) + (A_7_7 * lam_k5_7) + (A_8_7 * lam_k5_8);
lam_k4_8 := Q_w_8 * (x_k4_8 - x_ref_k4_8) + (A_1_8 * lam_k5_1) + (A_2_8 * lam_k5_2) + (A_3_8 * lam_k5_3) + (A_4_8 * lam_k5_4) + (A_5_8 * lam_k5_5) + (A_6_8 * lam_k5_6) + (A_7_8 * lam_k5_7) + (A_8_8 * lam_k5_8);
(* Backward Costate Step k=3 *)
lam_k3_1 := Q_w_1 * (x_k3_1 - x_ref_k3_1) + (A_1_1 * lam_k4_1) + (A_2_1 * lam_k4_2) + (A_3_1 * lam_k4_3) + (A_4_1 * lam_k4_4) + (A_5_1 * lam_k4_5) + (A_6_1 * lam_k4_6) + (A_7_1 * lam_k4_7) + (A_8_1 * lam_k4_8);
lam_k3_2 := Q_w_2 * (x_k3_2 - x_ref_k3_2) + (A_1_2 * lam_k4_1) + (A_2_2 * lam_k4_2) + (A_3_2 * lam_k4_3) + (A_4_2 * lam_k4_4) + (A_5_2 * lam_k4_5) + (A_6_2 * lam_k4_6) + (A_7_2 * lam_k4_7) + (A_8_2 * lam_k4_8);
lam_k3_3 := Q_w_3 * (x_k3_3 - x_ref_k3_3) + (A_1_3 * lam_k4_1) + (A_2_3 * lam_k4_2) + (A_3_3 * lam_k4_3) + (A_4_3 * lam_k4_4) + (A_5_3 * lam_k4_5) + (A_6_3 * lam_k4_6) + (A_7_3 * lam_k4_7) + (A_8_3 * lam_k4_8);
lam_k3_4 := Q_w_4 * (x_k3_4 - x_ref_k3_4) + (A_1_4 * lam_k4_1) + (A_2_4 * lam_k4_2) + (A_3_4 * lam_k4_3) + (A_4_4 * lam_k4_4) + (A_5_4 * lam_k4_5) + (A_6_4 * lam_k4_6) + (A_7_4 * lam_k4_7) + (A_8_4 * lam_k4_8);
lam_k3_5 := Q_w_5 * (x_k3_5 - x_ref_k3_5) + (A_1_5 * lam_k4_1) + (A_2_5 * lam_k4_2) + (A_3_5 * lam_k4_3) + (A_4_5 * lam_k4_4) + (A_5_5 * lam_k4_5) + (A_6_5 * lam_k4_6) + (A_7_5 * lam_k4_7) + (A_8_5 * lam_k4_8);
lam_k3_6 := Q_w_6 * (x_k3_6 - x_ref_k3_6) + (A_1_6 * lam_k4_1) + (A_2_6 * lam_k4_2) + (A_3_6 * lam_k4_3) + (A_4_6 * lam_k4_4) + (A_5_6 * lam_k4_5) + (A_6_6 * lam_k4_6) + (A_7_6 * lam_k4_7) + (A_8_6 * lam_k4_8);
lam_k3_7 := Q_w_7 * (x_k3_7 - x_ref_k3_7) + (A_1_7 * lam_k4_1) + (A_2_7 * lam_k4_2) + (A_3_7 * lam_k4_3) + (A_4_7 * lam_k4_4) + (A_5_7 * lam_k4_5) + (A_6_7 * lam_k4_6) + (A_7_7 * lam_k4_7) + (A_8_7 * lam_k4_8);
lam_k3_8 := Q_w_8 * (x_k3_8 - x_ref_k3_8) + (A_1_8 * lam_k4_1) + (A_2_8 * lam_k4_2) + (A_3_8 * lam_k4_3) + (A_4_8 * lam_k4_4) + (A_5_8 * lam_k4_5) + (A_6_8 * lam_k4_6) + (A_7_8 * lam_k4_7) + (A_8_8 * lam_k4_8);
(* Backward Costate Step k=2 *)
lam_k2_1 := Q_w_1 * (x_k2_1 - x_ref_k2_1) + (A_1_1 * lam_k3_1) + (A_2_1 * lam_k3_2) + (A_3_1 * lam_k3_3) + (A_4_1 * lam_k3_4) + (A_5_1 * lam_k3_5) + (A_6_1 * lam_k3_6) + (A_7_1 * lam_k3_7) + (A_8_1 * lam_k3_8);
lam_k2_2 := Q_w_2 * (x_k2_2 - x_ref_k2_2) + (A_1_2 * lam_k3_1) + (A_2_2 * lam_k3_2) + (A_3_2 * lam_k3_3) + (A_4_2 * lam_k3_4) + (A_5_2 * lam_k3_5) + (A_6_2 * lam_k3_6) + (A_7_2 * lam_k3_7) + (A_8_2 * lam_k3_8);
lam_k2_3 := Q_w_3 * (x_k2_3 - x_ref_k2_3) + (A_1_3 * lam_k3_1) + (A_2_3 * lam_k3_2) + (A_3_3 * lam_k3_3) + (A_4_3 * lam_k3_4) + (A_5_3 * lam_k3_5) + (A_6_3 * lam_k3_6) + (A_7_3 * lam_k3_7) + (A_8_3 * lam_k3_8);
lam_k2_4 := Q_w_4 * (x_k2_4 - x_ref_k2_4) + (A_1_4 * lam_k3_1) + (A_2_4 * lam_k3_2) + (A_3_4 * lam_k3_3) + (A_4_4 * lam_k3_4) + (A_5_4 * lam_k3_5) + (A_6_4 * lam_k3_6) + (A_7_4 * lam_k3_7) + (A_8_4 * lam_k3_8);
lam_k2_5 := Q_w_5 * (x_k2_5 - x_ref_k2_5) + (A_1_5 * lam_k3_1) + (A_2_5 * lam_k3_2) + (A_3_5 * lam_k3_3) + (A_4_5 * lam_k3_4) + (A_5_5 * lam_k3_5) + (A_6_5 * lam_k3_6) + (A_7_5 * lam_k3_7) + (A_8_5 * lam_k3_8);
lam_k2_6 := Q_w_6 * (x_k2_6 - x_ref_k2_6) + (A_1_6 * lam_k3_1) + (A_2_6 * lam_k3_2) + (A_3_6 * lam_k3_3) + (A_4_6 * lam_k3_4) + (A_5_6 * lam_k3_5) + (A_6_6 * lam_k3_6) + (A_7_6 * lam_k3_7) + (A_8_6 * lam_k3_8);
lam_k2_7 := Q_w_7 * (x_k2_7 - x_ref_k2_7) + (A_1_7 * lam_k3_1) + (A_2_7 * lam_k3_2) + (A_3_7 * lam_k3_3) + (A_4_7 * lam_k3_4) + (A_5_7 * lam_k3_5) + (A_6_7 * lam_k3_6) + (A_7_7 * lam_k3_7) + (A_8_7 * lam_k3_8);
lam_k2_8 := Q_w_8 * (x_k2_8 - x_ref_k2_8) + (A_1_8 * lam_k3_1) + (A_2_8 * lam_k3_2) + (A_3_8 * lam_k3_3) + (A_4_8 * lam_k3_4) + (A_5_8 * lam_k3_5) + (A_6_8 * lam_k3_6) + (A_7_8 * lam_k3_7) + (A_8_8 * lam_k3_8);
(* Backward Costate Step k=1 *)
lam_k1_1 := Q_w_1 * (x_k1_1 - x_ref_k1_1) + (A_1_1 * lam_k2_1) + (A_2_1 * lam_k2_2) + (A_3_1 * lam_k2_3) + (A_4_1 * lam_k2_4) + (A_5_1 * lam_k2_5) + (A_6_1 * lam_k2_6) + (A_7_1 * lam_k2_7) + (A_8_1 * lam_k2_8);
lam_k1_2 := Q_w_2 * (x_k1_2 - x_ref_k1_2) + (A_1_2 * lam_k2_1) + (A_2_2 * lam_k2_2) + (A_3_2 * lam_k2_3) + (A_4_2 * lam_k2_4) + (A_5_2 * lam_k2_5) + (A_6_2 * lam_k2_6) + (A_7_2 * lam_k2_7) + (A_8_2 * lam_k2_8);
lam_k1_3 := Q_w_3 * (x_k1_3 - x_ref_k1_3) + (A_1_3 * lam_k2_1) + (A_2_3 * lam_k2_2) + (A_3_3 * lam_k2_3) + (A_4_3 * lam_k2_4) + (A_5_3 * lam_k2_5) + (A_6_3 * lam_k2_6) + (A_7_3 * lam_k2_7) + (A_8_3 * lam_k2_8);
lam_k1_4 := Q_w_4 * (x_k1_4 - x_ref_k1_4) + (A_1_4 * lam_k2_1) + (A_2_4 * lam_k2_2) + (A_3_4 * lam_k2_3) + (A_4_4 * lam_k2_4) + (A_5_4 * lam_k2_5) + (A_6_4 * lam_k2_6) + (A_7_4 * lam_k2_7) + (A_8_4 * lam_k2_8);
lam_k1_5 := Q_w_5 * (x_k1_5 - x_ref_k1_5) + (A_1_5 * lam_k2_1) + (A_2_5 * lam_k2_2) + (A_3_5 * lam_k2_3) + (A_4_5 * lam_k2_4) + (A_5_5 * lam_k2_5) + (A_6_5 * lam_k2_6) + (A_7_5 * lam_k2_7) + (A_8_5 * lam_k2_8);
lam_k1_6 := Q_w_6 * (x_k1_6 - x_ref_k1_6) + (A_1_6 * lam_k2_1) + (A_2_6 * lam_k2_2) + (A_3_6 * lam_k2_3) + (A_4_6 * lam_k2_4) + (A_5_6 * lam_k2_5) + (A_6_6 * lam_k2_6) + (A_7_6 * lam_k2_7) + (A_8_6 * lam_k2_8);
lam_k1_7 := Q_w_7 * (x_k1_7 - x_ref_k1_7) + (A_1_7 * lam_k2_1) + (A_2_7 * lam_k2_2) + (A_3_7 * lam_k2_3) + (A_4_7 * lam_k2_4) + (A_5_7 * lam_k2_5) + (A_6_7 * lam_k2_6) + (A_7_7 * lam_k2_7) + (A_8_7 * lam_k2_8);
lam_k1_8 := Q_w_8 * (x_k1_8 - x_ref_k1_8) + (A_1_8 * lam_k2_1) + (A_2_8 * lam_k2_2) + (A_3_8 * lam_k2_3) + (A_4_8 * lam_k2_4) + (A_5_8 * lam_k2_5) + (A_6_8 * lam_k2_6) + (A_7_8 * lam_k2_7) + (A_8_8 * lam_k2_8);
(* Backward Costate Step k=0 *)
lam_k0_1 := Q_w_1 * (x_k0_1 - x_ref_k0_1) + (A_1_1 * lam_k1_1) + (A_2_1 * lam_k1_2) + (A_3_1 * lam_k1_3) + (A_4_1 * lam_k1_4) + (A_5_1 * lam_k1_5) + (A_6_1 * lam_k1_6) + (A_7_1 * lam_k1_7) + (A_8_1 * lam_k1_8);
lam_k0_2 := Q_w_2 * (x_k0_2 - x_ref_k0_2) + (A_1_2 * lam_k1_1) + (A_2_2 * lam_k1_2) + (A_3_2 * lam_k1_3) + (A_4_2 * lam_k1_4) + (A_5_2 * lam_k1_5) + (A_6_2 * lam_k1_6) + (A_7_2 * lam_k1_7) + (A_8_2 * lam_k1_8);
lam_k0_3 := Q_w_3 * (x_k0_3 - x_ref_k0_3) + (A_1_3 * lam_k1_1) + (A_2_3 * lam_k1_2) + (A_3_3 * lam_k1_3) + (A_4_3 * lam_k1_4) + (A_5_3 * lam_k1_5) + (A_6_3 * lam_k1_6) + (A_7_3 * lam_k1_7) + (A_8_3 * lam_k1_8);
lam_k0_4 := Q_w_4 * (x_k0_4 - x_ref_k0_4) + (A_1_4 * lam_k1_1) + (A_2_4 * lam_k1_2) + (A_3_4 * lam_k1_3) + (A_4_4 * lam_k1_4) + (A_5_4 * lam_k1_5) + (A_6_4 * lam_k1_6) + (A_7_4 * lam_k1_7) + (A_8_4 * lam_k1_8);
lam_k0_5 := Q_w_5 * (x_k0_5 - x_ref_k0_5) + (A_1_5 * lam_k1_1) + (A_2_5 * lam_k1_2) + (A_3_5 * lam_k1_3) + (A_4_5 * lam_k1_4) + (A_5_5 * lam_k1_5) + (A_6_5 * lam_k1_6) + (A_7_5 * lam_k1_7) + (A_8_5 * lam_k1_8);
lam_k0_6 := Q_w_6 * (x_k0_6 - x_ref_k0_6) + (A_1_6 * lam_k1_1) + (A_2_6 * lam_k1_2) + (A_3_6 * lam_k1_3) + (A_4_6 * lam_k1_4) + (A_5_6 * lam_k1_5) + (A_6_6 * lam_k1_6) + (A_7_6 * lam_k1_7) + (A_8_6 * lam_k1_8);
lam_k0_7 := Q_w_7 * (x_k0_7 - x_ref_k0_7) + (A_1_7 * lam_k1_1) + (A_2_7 * lam_k1_2) + (A_3_7 * lam_k1_3) + (A_4_7 * lam_k1_4) + (A_5_7 * lam_k1_5) + (A_6_7 * lam_k1_6) + (A_7_7 * lam_k1_7) + (A_8_7 * lam_k1_8);
lam_k0_8 := Q_w_8 * (x_k0_8 - x_ref_k0_8) + (A_1_8 * lam_k1_1) + (A_2_8 * lam_k1_2) + (A_3_8 * lam_k1_3) + (A_4_8 * lam_k1_4) + (A_5_8 * lam_k1_5) + (A_6_8 * lam_k1_6) + (A_7_8 * lam_k1_7) + (A_8_8 * lam_k1_8);

(* --- Analytical Gradient Evaluation & Box-Constrained Projection Step k = 0 .. 7 --- *)
(* Gradient & Projection Step k=0 *)
grad_k0_1 := R_w_1 * (u_k0_1 - u_ref_k0_1) + S_w_1 * (u_k0_1 - u_act_1) + (B_1_1 * lam_k1_1) + (B_2_1 * lam_k1_2) + (B_3_1 * lam_k1_3) + (B_4_1 * lam_k1_4) + (B_5_1 * lam_k1_5) + (B_6_1 * lam_k1_6) + (B_7_1 * lam_k1_7) + (B_8_1 * lam_k1_8);
u_k0_1 := LIMIT(u_min_1, u_k0_1 - rMPC_AlphaStep * grad_k0_1, u_max_1);
grad_k0_2 := R_w_2 * (u_k0_2 - u_ref_k0_2) + S_w_2 * (u_k0_2 - u_act_2) + (B_1_2 * lam_k1_1) + (B_2_2 * lam_k1_2) + (B_3_2 * lam_k1_3) + (B_4_2 * lam_k1_4) + (B_5_2 * lam_k1_5) + (B_6_2 * lam_k1_6) + (B_7_2 * lam_k1_7) + (B_8_2 * lam_k1_8);
u_k0_2 := LIMIT(u_min_2, u_k0_2 - rMPC_AlphaStep * grad_k0_2, u_max_2);
grad_k0_3 := R_w_3 * (u_k0_3 - u_ref_k0_3) + S_w_3 * (u_k0_3 - u_act_3) + (B_1_3 * lam_k1_1) + (B_2_3 * lam_k1_2) + (B_3_3 * lam_k1_3) + (B_4_3 * lam_k1_4) + (B_5_3 * lam_k1_5) + (B_6_3 * lam_k1_6) + (B_7_3 * lam_k1_7) + (B_8_3 * lam_k1_8);
u_k0_3 := LIMIT(u_min_3, u_k0_3 - rMPC_AlphaStep * grad_k0_3, u_max_3);
grad_k0_4 := R_w_4 * (u_k0_4 - u_ref_k0_4) + S_w_4 * (u_k0_4 - u_act_4) + (B_1_4 * lam_k1_1) + (B_2_4 * lam_k1_2) + (B_3_4 * lam_k1_3) + (B_4_4 * lam_k1_4) + (B_5_4 * lam_k1_5) + (B_6_4 * lam_k1_6) + (B_7_4 * lam_k1_7) + (B_8_4 * lam_k1_8);
u_k0_4 := LIMIT(u_min_4, u_k0_4 - rMPC_AlphaStep * grad_k0_4, u_max_4);
grad_k0_5 := R_w_5 * (u_k0_5 - u_ref_k0_5) + S_w_5 * (u_k0_5 - u_act_5) + (B_1_5 * lam_k1_1) + (B_2_5 * lam_k1_2) + (B_3_5 * lam_k1_3) + (B_4_5 * lam_k1_4) + (B_5_5 * lam_k1_5) + (B_6_5 * lam_k1_6) + (B_7_5 * lam_k1_7) + (B_8_5 * lam_k1_8);
u_k0_5 := LIMIT(u_min_5, u_k0_5 - rMPC_AlphaStep * grad_k0_5, u_max_5);
grad_k0_6 := R_w_6 * (u_k0_6 - u_ref_k0_6) + S_w_6 * (u_k0_6 - u_act_6) + (B_1_6 * lam_k1_1) + (B_2_6 * lam_k1_2) + (B_3_6 * lam_k1_3) + (B_4_6 * lam_k1_4) + (B_5_6 * lam_k1_5) + (B_6_6 * lam_k1_6) + (B_7_6 * lam_k1_7) + (B_8_6 * lam_k1_8);
u_k0_6 := LIMIT(u_min_6, u_k0_6 - rMPC_AlphaStep * grad_k0_6, u_max_6);
grad_k0_7 := R_w_7 * (u_k0_7 - u_ref_k0_7) + S_w_7 * (u_k0_7 - u_act_7) + (B_1_7 * lam_k1_1) + (B_2_7 * lam_k1_2) + (B_3_7 * lam_k1_3) + (B_4_7 * lam_k1_4) + (B_5_7 * lam_k1_5) + (B_6_7 * lam_k1_6) + (B_7_7 * lam_k1_7) + (B_8_7 * lam_k1_8);
u_k0_7 := LIMIT(u_min_7, u_k0_7 - rMPC_AlphaStep * grad_k0_7, u_max_7);
grad_k0_8 := R_w_8 * (u_k0_8 - u_ref_k0_8) + S_w_8 * (u_k0_8 - u_act_8) + (B_1_8 * lam_k1_1) + (B_2_8 * lam_k1_2) + (B_3_8 * lam_k1_3) + (B_4_8 * lam_k1_4) + (B_5_8 * lam_k1_5) + (B_6_8 * lam_k1_6) + (B_7_8 * lam_k1_7) + (B_8_8 * lam_k1_8);
u_k0_8 := LIMIT(u_min_8, u_k0_8 - rMPC_AlphaStep * grad_k0_8, u_max_8);
(* Gradient & Projection Step k=1 *)
grad_k1_1 := R_w_1 * (u_k1_1 - u_ref_k1_1) + S_w_1 * (u_k1_1 - u_k0_1) + (B_1_1 * lam_k2_1) + (B_2_1 * lam_k2_2) + (B_3_1 * lam_k2_3) + (B_4_1 * lam_k2_4) + (B_5_1 * lam_k2_5) + (B_6_1 * lam_k2_6) + (B_7_1 * lam_k2_7) + (B_8_1 * lam_k2_8);
u_k1_1 := LIMIT(u_min_1, u_k1_1 - rMPC_AlphaStep * grad_k1_1, u_max_1);
grad_k1_2 := R_w_2 * (u_k1_2 - u_ref_k1_2) + S_w_2 * (u_k1_2 - u_k0_2) + (B_1_2 * lam_k2_1) + (B_2_2 * lam_k2_2) + (B_3_2 * lam_k2_3) + (B_4_2 * lam_k2_4) + (B_5_2 * lam_k2_5) + (B_6_2 * lam_k2_6) + (B_7_2 * lam_k2_7) + (B_8_2 * lam_k2_8);
u_k1_2 := LIMIT(u_min_2, u_k1_2 - rMPC_AlphaStep * grad_k1_2, u_max_2);
grad_k1_3 := R_w_3 * (u_k1_3 - u_ref_k1_3) + S_w_3 * (u_k1_3 - u_k0_3) + (B_1_3 * lam_k2_1) + (B_2_3 * lam_k2_2) + (B_3_3 * lam_k2_3) + (B_4_3 * lam_k2_4) + (B_5_3 * lam_k2_5) + (B_6_3 * lam_k2_6) + (B_7_3 * lam_k2_7) + (B_8_3 * lam_k2_8);
u_k1_3 := LIMIT(u_min_3, u_k1_3 - rMPC_AlphaStep * grad_k1_3, u_max_3);
grad_k1_4 := R_w_4 * (u_k1_4 - u_ref_k1_4) + S_w_4 * (u_k1_4 - u_k0_4) + (B_1_4 * lam_k2_1) + (B_2_4 * lam_k2_2) + (B_3_4 * lam_k2_3) + (B_4_4 * lam_k2_4) + (B_5_4 * lam_k2_5) + (B_6_4 * lam_k2_6) + (B_7_4 * lam_k2_7) + (B_8_4 * lam_k2_8);
u_k1_4 := LIMIT(u_min_4, u_k1_4 - rMPC_AlphaStep * grad_k1_4, u_max_4);
grad_k1_5 := R_w_5 * (u_k1_5 - u_ref_k1_5) + S_w_5 * (u_k1_5 - u_k0_5) + (B_1_5 * lam_k2_1) + (B_2_5 * lam_k2_2) + (B_3_5 * lam_k2_3) + (B_4_5 * lam_k2_4) + (B_5_5 * lam_k2_5) + (B_6_5 * lam_k2_6) + (B_7_5 * lam_k2_7) + (B_8_5 * lam_k2_8);
u_k1_5 := LIMIT(u_min_5, u_k1_5 - rMPC_AlphaStep * grad_k1_5, u_max_5);
grad_k1_6 := R_w_6 * (u_k1_6 - u_ref_k1_6) + S_w_6 * (u_k1_6 - u_k0_6) + (B_1_6 * lam_k2_1) + (B_2_6 * lam_k2_2) + (B_3_6 * lam_k2_3) + (B_4_6 * lam_k2_4) + (B_5_6 * lam_k2_5) + (B_6_6 * lam_k2_6) + (B_7_6 * lam_k2_7) + (B_8_6 * lam_k2_8);
u_k1_6 := LIMIT(u_min_6, u_k1_6 - rMPC_AlphaStep * grad_k1_6, u_max_6);
grad_k1_7 := R_w_7 * (u_k1_7 - u_ref_k1_7) + S_w_7 * (u_k1_7 - u_k0_7) + (B_1_7 * lam_k2_1) + (B_2_7 * lam_k2_2) + (B_3_7 * lam_k2_3) + (B_4_7 * lam_k2_4) + (B_5_7 * lam_k2_5) + (B_6_7 * lam_k2_6) + (B_7_7 * lam_k2_7) + (B_8_7 * lam_k2_8);
u_k1_7 := LIMIT(u_min_7, u_k1_7 - rMPC_AlphaStep * grad_k1_7, u_max_7);
grad_k1_8 := R_w_8 * (u_k1_8 - u_ref_k1_8) + S_w_8 * (u_k1_8 - u_k0_8) + (B_1_8 * lam_k2_1) + (B_2_8 * lam_k2_2) + (B_3_8 * lam_k2_3) + (B_4_8 * lam_k2_4) + (B_5_8 * lam_k2_5) + (B_6_8 * lam_k2_6) + (B_7_8 * lam_k2_7) + (B_8_8 * lam_k2_8);
u_k1_8 := LIMIT(u_min_8, u_k1_8 - rMPC_AlphaStep * grad_k1_8, u_max_8);
(* Gradient & Projection Step k=2 *)
grad_k2_1 := R_w_1 * (u_k2_1 - u_ref_k2_1) + S_w_1 * (u_k2_1 - u_k1_1) + (B_1_1 * lam_k3_1) + (B_2_1 * lam_k3_2) + (B_3_1 * lam_k3_3) + (B_4_1 * lam_k3_4) + (B_5_1 * lam_k3_5) + (B_6_1 * lam_k3_6) + (B_7_1 * lam_k3_7) + (B_8_1 * lam_k3_8);
u_k2_1 := LIMIT(u_min_1, u_k2_1 - rMPC_AlphaStep * grad_k2_1, u_max_1);
grad_k2_2 := R_w_2 * (u_k2_2 - u_ref_k2_2) + S_w_2 * (u_k2_2 - u_k1_2) + (B_1_2 * lam_k3_1) + (B_2_2 * lam_k3_2) + (B_3_2 * lam_k3_3) + (B_4_2 * lam_k3_4) + (B_5_2 * lam_k3_5) + (B_6_2 * lam_k3_6) + (B_7_2 * lam_k3_7) + (B_8_2 * lam_k3_8);
u_k2_2 := LIMIT(u_min_2, u_k2_2 - rMPC_AlphaStep * grad_k2_2, u_max_2);
grad_k2_3 := R_w_3 * (u_k2_3 - u_ref_k2_3) + S_w_3 * (u_k2_3 - u_k1_3) + (B_1_3 * lam_k3_1) + (B_2_3 * lam_k3_2) + (B_3_3 * lam_k3_3) + (B_4_3 * lam_k3_4) + (B_5_3 * lam_k3_5) + (B_6_3 * lam_k3_6) + (B_7_3 * lam_k3_7) + (B_8_3 * lam_k3_8);
u_k2_3 := LIMIT(u_min_3, u_k2_3 - rMPC_AlphaStep * grad_k2_3, u_max_3);
grad_k2_4 := R_w_4 * (u_k2_4 - u_ref_k2_4) + S_w_4 * (u_k2_4 - u_k1_4) + (B_1_4 * lam_k3_1) + (B_2_4 * lam_k3_2) + (B_3_4 * lam_k3_3) + (B_4_4 * lam_k3_4) + (B_5_4 * lam_k3_5) + (B_6_4 * lam_k3_6) + (B_7_4 * lam_k3_7) + (B_8_4 * lam_k3_8);
u_k2_4 := LIMIT(u_min_4, u_k2_4 - rMPC_AlphaStep * grad_k2_4, u_max_4);
grad_k2_5 := R_w_5 * (u_k2_5 - u_ref_k2_5) + S_w_5 * (u_k2_5 - u_k1_5) + (B_1_5 * lam_k3_1) + (B_2_5 * lam_k3_2) + (B_3_5 * lam_k3_3) + (B_4_5 * lam_k3_4) + (B_5_5 * lam_k3_5) + (B_6_5 * lam_k3_6) + (B_7_5 * lam_k3_7) + (B_8_5 * lam_k3_8);
u_k2_5 := LIMIT(u_min_5, u_k2_5 - rMPC_AlphaStep * grad_k2_5, u_max_5);
grad_k2_6 := R_w_6 * (u_k2_6 - u_ref_k2_6) + S_w_6 * (u_k2_6 - u_k1_6) + (B_1_6 * lam_k3_1) + (B_2_6 * lam_k3_2) + (B_3_6 * lam_k3_3) + (B_4_6 * lam_k3_4) + (B_5_6 * lam_k3_5) + (B_6_6 * lam_k3_6) + (B_7_6 * lam_k3_7) + (B_8_6 * lam_k3_8);
u_k2_6 := LIMIT(u_min_6, u_k2_6 - rMPC_AlphaStep * grad_k2_6, u_max_6);
grad_k2_7 := R_w_7 * (u_k2_7 - u_ref_k2_7) + S_w_7 * (u_k2_7 - u_k1_7) + (B_1_7 * lam_k3_1) + (B_2_7 * lam_k3_2) + (B_3_7 * lam_k3_3) + (B_4_7 * lam_k3_4) + (B_5_7 * lam_k3_5) + (B_6_7 * lam_k3_6) + (B_7_7 * lam_k3_7) + (B_8_7 * lam_k3_8);
u_k2_7 := LIMIT(u_min_7, u_k2_7 - rMPC_AlphaStep * grad_k2_7, u_max_7);
grad_k2_8 := R_w_8 * (u_k2_8 - u_ref_k2_8) + S_w_8 * (u_k2_8 - u_k1_8) + (B_1_8 * lam_k3_1) + (B_2_8 * lam_k3_2) + (B_3_8 * lam_k3_3) + (B_4_8 * lam_k3_4) + (B_5_8 * lam_k3_5) + (B_6_8 * lam_k3_6) + (B_7_8 * lam_k3_7) + (B_8_8 * lam_k3_8);
u_k2_8 := LIMIT(u_min_8, u_k2_8 - rMPC_AlphaStep * grad_k2_8, u_max_8);
(* Gradient & Projection Step k=3 *)
grad_k3_1 := R_w_1 * (u_k3_1 - u_ref_k3_1) + S_w_1 * (u_k3_1 - u_k2_1) + (B_1_1 * lam_k4_1) + (B_2_1 * lam_k4_2) + (B_3_1 * lam_k4_3) + (B_4_1 * lam_k4_4) + (B_5_1 * lam_k4_5) + (B_6_1 * lam_k4_6) + (B_7_1 * lam_k4_7) + (B_8_1 * lam_k4_8);
u_k3_1 := LIMIT(u_min_1, u_k3_1 - rMPC_AlphaStep * grad_k3_1, u_max_1);
grad_k3_2 := R_w_2 * (u_k3_2 - u_ref_k3_2) + S_w_2 * (u_k3_2 - u_k2_2) + (B_1_2 * lam_k4_1) + (B_2_2 * lam_k4_2) + (B_3_2 * lam_k4_3) + (B_4_2 * lam_k4_4) + (B_5_2 * lam_k4_5) + (B_6_2 * lam_k4_6) + (B_7_2 * lam_k4_7) + (B_8_2 * lam_k4_8);
u_k3_2 := LIMIT(u_min_2, u_k3_2 - rMPC_AlphaStep * grad_k3_2, u_max_2);
grad_k3_3 := R_w_3 * (u_k3_3 - u_ref_k3_3) + S_w_3 * (u_k3_3 - u_k2_3) + (B_1_3 * lam_k4_1) + (B_2_3 * lam_k4_2) + (B_3_3 * lam_k4_3) + (B_4_3 * lam_k4_4) + (B_5_3 * lam_k4_5) + (B_6_3 * lam_k4_6) + (B_7_3 * lam_k4_7) + (B_8_3 * lam_k4_8);
u_k3_3 := LIMIT(u_min_3, u_k3_3 - rMPC_AlphaStep * grad_k3_3, u_max_3);
grad_k3_4 := R_w_4 * (u_k3_4 - u_ref_k3_4) + S_w_4 * (u_k3_4 - u_k2_4) + (B_1_4 * lam_k4_1) + (B_2_4 * lam_k4_2) + (B_3_4 * lam_k4_3) + (B_4_4 * lam_k4_4) + (B_5_4 * lam_k4_5) + (B_6_4 * lam_k4_6) + (B_7_4 * lam_k4_7) + (B_8_4 * lam_k4_8);
u_k3_4 := LIMIT(u_min_4, u_k3_4 - rMPC_AlphaStep * grad_k3_4, u_max_4);
grad_k3_5 := R_w_5 * (u_k3_5 - u_ref_k3_5) + S_w_5 * (u_k3_5 - u_k2_5) + (B_1_5 * lam_k4_1) + (B_2_5 * lam_k4_2) + (B_3_5 * lam_k4_3) + (B_4_5 * lam_k4_4) + (B_5_5 * lam_k4_5) + (B_6_5 * lam_k4_6) + (B_7_5 * lam_k4_7) + (B_8_5 * lam_k4_8);
u_k3_5 := LIMIT(u_min_5, u_k3_5 - rMPC_AlphaStep * grad_k3_5, u_max_5);
grad_k3_6 := R_w_6 * (u_k3_6 - u_ref_k3_6) + S_w_6 * (u_k3_6 - u_k2_6) + (B_1_6 * lam_k4_1) + (B_2_6 * lam_k4_2) + (B_3_6 * lam_k4_3) + (B_4_6 * lam_k4_4) + (B_5_6 * lam_k4_5) + (B_6_6 * lam_k4_6) + (B_7_6 * lam_k4_7) + (B_8_6 * lam_k4_8);
u_k3_6 := LIMIT(u_min_6, u_k3_6 - rMPC_AlphaStep * grad_k3_6, u_max_6);
grad_k3_7 := R_w_7 * (u_k3_7 - u_ref_k3_7) + S_w_7 * (u_k3_7 - u_k2_7) + (B_1_7 * lam_k4_1) + (B_2_7 * lam_k4_2) + (B_3_7 * lam_k4_3) + (B_4_7 * lam_k4_4) + (B_5_7 * lam_k4_5) + (B_6_7 * lam_k4_6) + (B_7_7 * lam_k4_7) + (B_8_7 * lam_k4_8);
u_k3_7 := LIMIT(u_min_7, u_k3_7 - rMPC_AlphaStep * grad_k3_7, u_max_7);
grad_k3_8 := R_w_8 * (u_k3_8 - u_ref_k3_8) + S_w_8 * (u_k3_8 - u_k2_8) + (B_1_8 * lam_k4_1) + (B_2_8 * lam_k4_2) + (B_3_8 * lam_k4_3) + (B_4_8 * lam_k4_4) + (B_5_8 * lam_k4_5) + (B_6_8 * lam_k4_6) + (B_7_8 * lam_k4_7) + (B_8_8 * lam_k4_8);
u_k3_8 := LIMIT(u_min_8, u_k3_8 - rMPC_AlphaStep * grad_k3_8, u_max_8);
(* Gradient & Projection Step k=4 *)
grad_k4_1 := R_w_1 * (u_k4_1 - u_ref_k4_1) + S_w_1 * (u_k4_1 - u_k3_1) + (B_1_1 * lam_k5_1) + (B_2_1 * lam_k5_2) + (B_3_1 * lam_k5_3) + (B_4_1 * lam_k5_4) + (B_5_1 * lam_k5_5) + (B_6_1 * lam_k5_6) + (B_7_1 * lam_k5_7) + (B_8_1 * lam_k5_8);
u_k4_1 := LIMIT(u_min_1, u_k4_1 - rMPC_AlphaStep * grad_k4_1, u_max_1);
grad_k4_2 := R_w_2 * (u_k4_2 - u_ref_k4_2) + S_w_2 * (u_k4_2 - u_k3_2) + (B_1_2 * lam_k5_1) + (B_2_2 * lam_k5_2) + (B_3_2 * lam_k5_3) + (B_4_2 * lam_k5_4) + (B_5_2 * lam_k5_5) + (B_6_2 * lam_k5_6) + (B_7_2 * lam_k5_7) + (B_8_2 * lam_k5_8);
u_k4_2 := LIMIT(u_min_2, u_k4_2 - rMPC_AlphaStep * grad_k4_2, u_max_2);
grad_k4_3 := R_w_3 * (u_k4_3 - u_ref_k4_3) + S_w_3 * (u_k4_3 - u_k3_3) + (B_1_3 * lam_k5_1) + (B_2_3 * lam_k5_2) + (B_3_3 * lam_k5_3) + (B_4_3 * lam_k5_4) + (B_5_3 * lam_k5_5) + (B_6_3 * lam_k5_6) + (B_7_3 * lam_k5_7) + (B_8_3 * lam_k5_8);
u_k4_3 := LIMIT(u_min_3, u_k4_3 - rMPC_AlphaStep * grad_k4_3, u_max_3);
grad_k4_4 := R_w_4 * (u_k4_4 - u_ref_k4_4) + S_w_4 * (u_k4_4 - u_k3_4) + (B_1_4 * lam_k5_1) + (B_2_4 * lam_k5_2) + (B_3_4 * lam_k5_3) + (B_4_4 * lam_k5_4) + (B_5_4 * lam_k5_5) + (B_6_4 * lam_k5_6) + (B_7_4 * lam_k5_7) + (B_8_4 * lam_k5_8);
u_k4_4 := LIMIT(u_min_4, u_k4_4 - rMPC_AlphaStep * grad_k4_4, u_max_4);
grad_k4_5 := R_w_5 * (u_k4_5 - u_ref_k4_5) + S_w_5 * (u_k4_5 - u_k3_5) + (B_1_5 * lam_k5_1) + (B_2_5 * lam_k5_2) + (B_3_5 * lam_k5_3) + (B_4_5 * lam_k5_4) + (B_5_5 * lam_k5_5) + (B_6_5 * lam_k5_6) + (B_7_5 * lam_k5_7) + (B_8_5 * lam_k5_8);
u_k4_5 := LIMIT(u_min_5, u_k4_5 - rMPC_AlphaStep * grad_k4_5, u_max_5);
grad_k4_6 := R_w_6 * (u_k4_6 - u_ref_k4_6) + S_w_6 * (u_k4_6 - u_k3_6) + (B_1_6 * lam_k5_1) + (B_2_6 * lam_k5_2) + (B_3_6 * lam_k5_3) + (B_4_6 * lam_k5_4) + (B_5_6 * lam_k5_5) + (B_6_6 * lam_k5_6) + (B_7_6 * lam_k5_7) + (B_8_6 * lam_k5_8);
u_k4_6 := LIMIT(u_min_6, u_k4_6 - rMPC_AlphaStep * grad_k4_6, u_max_6);
grad_k4_7 := R_w_7 * (u_k4_7 - u_ref_k4_7) + S_w_7 * (u_k4_7 - u_k3_7) + (B_1_7 * lam_k5_1) + (B_2_7 * lam_k5_2) + (B_3_7 * lam_k5_3) + (B_4_7 * lam_k5_4) + (B_5_7 * lam_k5_5) + (B_6_7 * lam_k5_6) + (B_7_7 * lam_k5_7) + (B_8_7 * lam_k5_8);
u_k4_7 := LIMIT(u_min_7, u_k4_7 - rMPC_AlphaStep * grad_k4_7, u_max_7);
grad_k4_8 := R_w_8 * (u_k4_8 - u_ref_k4_8) + S_w_8 * (u_k4_8 - u_k3_8) + (B_1_8 * lam_k5_1) + (B_2_8 * lam_k5_2) + (B_3_8 * lam_k5_3) + (B_4_8 * lam_k5_4) + (B_5_8 * lam_k5_5) + (B_6_8 * lam_k5_6) + (B_7_8 * lam_k5_7) + (B_8_8 * lam_k5_8);
u_k4_8 := LIMIT(u_min_8, u_k4_8 - rMPC_AlphaStep * grad_k4_8, u_max_8);
(* Gradient & Projection Step k=5 *)
grad_k5_1 := R_w_1 * (u_k5_1 - u_ref_k5_1) + S_w_1 * (u_k5_1 - u_k4_1) + (B_1_1 * lam_k6_1) + (B_2_1 * lam_k6_2) + (B_3_1 * lam_k6_3) + (B_4_1 * lam_k6_4) + (B_5_1 * lam_k6_5) + (B_6_1 * lam_k6_6) + (B_7_1 * lam_k6_7) + (B_8_1 * lam_k6_8);
u_k5_1 := LIMIT(u_min_1, u_k5_1 - rMPC_AlphaStep * grad_k5_1, u_max_1);
grad_k5_2 := R_w_2 * (u_k5_2 - u_ref_k5_2) + S_w_2 * (u_k5_2 - u_k4_2) + (B_1_2 * lam_k6_1) + (B_2_2 * lam_k6_2) + (B_3_2 * lam_k6_3) + (B_4_2 * lam_k6_4) + (B_5_2 * lam_k6_5) + (B_6_2 * lam_k6_6) + (B_7_2 * lam_k6_7) + (B_8_2 * lam_k6_8);
u_k5_2 := LIMIT(u_min_2, u_k5_2 - rMPC_AlphaStep * grad_k5_2, u_max_2);
grad_k5_3 := R_w_3 * (u_k5_3 - u_ref_k5_3) + S_w_3 * (u_k5_3 - u_k4_3) + (B_1_3 * lam_k6_1) + (B_2_3 * lam_k6_2) + (B_3_3 * lam_k6_3) + (B_4_3 * lam_k6_4) + (B_5_3 * lam_k6_5) + (B_6_3 * lam_k6_6) + (B_7_3 * lam_k6_7) + (B_8_3 * lam_k6_8);
u_k5_3 := LIMIT(u_min_3, u_k5_3 - rMPC_AlphaStep * grad_k5_3, u_max_3);
grad_k5_4 := R_w_4 * (u_k5_4 - u_ref_k5_4) + S_w_4 * (u_k5_4 - u_k4_4) + (B_1_4 * lam_k6_1) + (B_2_4 * lam_k6_2) + (B_3_4 * lam_k6_3) + (B_4_4 * lam_k6_4) + (B_5_4 * lam_k6_5) + (B_6_4 * lam_k6_6) + (B_7_4 * lam_k6_7) + (B_8_4 * lam_k6_8);
u_k5_4 := LIMIT(u_min_4, u_k5_4 - rMPC_AlphaStep * grad_k5_4, u_max_4);
grad_k5_5 := R_w_5 * (u_k5_5 - u_ref_k5_5) + S_w_5 * (u_k5_5 - u_k4_5) + (B_1_5 * lam_k6_1) + (B_2_5 * lam_k6_2) + (B_3_5 * lam_k6_3) + (B_4_5 * lam_k6_4) + (B_5_5 * lam_k6_5) + (B_6_5 * lam_k6_6) + (B_7_5 * lam_k6_7) + (B_8_5 * lam_k6_8);
u_k5_5 := LIMIT(u_min_5, u_k5_5 - rMPC_AlphaStep * grad_k5_5, u_max_5);
grad_k5_6 := R_w_6 * (u_k5_6 - u_ref_k5_6) + S_w_6 * (u_k5_6 - u_k4_6) + (B_1_6 * lam_k6_1) + (B_2_6 * lam_k6_2) + (B_3_6 * lam_k6_3) + (B_4_6 * lam_k6_4) + (B_5_6 * lam_k6_5) + (B_6_6 * lam_k6_6) + (B_7_6 * lam_k6_7) + (B_8_6 * lam_k6_8);
u_k5_6 := LIMIT(u_min_6, u_k5_6 - rMPC_AlphaStep * grad_k5_6, u_max_6);
grad_k5_7 := R_w_7 * (u_k5_7 - u_ref_k5_7) + S_w_7 * (u_k5_7 - u_k4_7) + (B_1_7 * lam_k6_1) + (B_2_7 * lam_k6_2) + (B_3_7 * lam_k6_3) + (B_4_7 * lam_k6_4) + (B_5_7 * lam_k6_5) + (B_6_7 * lam_k6_6) + (B_7_7 * lam_k6_7) + (B_8_7 * lam_k6_8);
u_k5_7 := LIMIT(u_min_7, u_k5_7 - rMPC_AlphaStep * grad_k5_7, u_max_7);
grad_k5_8 := R_w_8 * (u_k5_8 - u_ref_k5_8) + S_w_8 * (u_k5_8 - u_k4_8) + (B_1_8 * lam_k6_1) + (B_2_8 * lam_k6_2) + (B_3_8 * lam_k6_3) + (B_4_8 * lam_k6_4) + (B_5_8 * lam_k6_5) + (B_6_8 * lam_k6_6) + (B_7_8 * lam_k6_7) + (B_8_8 * lam_k6_8);
u_k5_8 := LIMIT(u_min_8, u_k5_8 - rMPC_AlphaStep * grad_k5_8, u_max_8);
(* Gradient & Projection Step k=6 *)
grad_k6_1 := R_w_1 * (u_k6_1 - u_ref_k6_1) + S_w_1 * (u_k6_1 - u_k5_1) + (B_1_1 * lam_k7_1) + (B_2_1 * lam_k7_2) + (B_3_1 * lam_k7_3) + (B_4_1 * lam_k7_4) + (B_5_1 * lam_k7_5) + (B_6_1 * lam_k7_6) + (B_7_1 * lam_k7_7) + (B_8_1 * lam_k7_8);
u_k6_1 := LIMIT(u_min_1, u_k6_1 - rMPC_AlphaStep * grad_k6_1, u_max_1);
grad_k6_2 := R_w_2 * (u_k6_2 - u_ref_k6_2) + S_w_2 * (u_k6_2 - u_k5_2) + (B_1_2 * lam_k7_1) + (B_2_2 * lam_k7_2) + (B_3_2 * lam_k7_3) + (B_4_2 * lam_k7_4) + (B_5_2 * lam_k7_5) + (B_6_2 * lam_k7_6) + (B_7_2 * lam_k7_7) + (B_8_2 * lam_k7_8);
u_k6_2 := LIMIT(u_min_2, u_k6_2 - rMPC_AlphaStep * grad_k6_2, u_max_2);
grad_k6_3 := R_w_3 * (u_k6_3 - u_ref_k6_3) + S_w_3 * (u_k6_3 - u_k5_3) + (B_1_3 * lam_k7_1) + (B_2_3 * lam_k7_2) + (B_3_3 * lam_k7_3) + (B_4_3 * lam_k7_4) + (B_5_3 * lam_k7_5) + (B_6_3 * lam_k7_6) + (B_7_3 * lam_k7_7) + (B_8_3 * lam_k7_8);
u_k6_3 := LIMIT(u_min_3, u_k6_3 - rMPC_AlphaStep * grad_k6_3, u_max_3);
grad_k6_4 := R_w_4 * (u_k6_4 - u_ref_k6_4) + S_w_4 * (u_k6_4 - u_k5_4) + (B_1_4 * lam_k7_1) + (B_2_4 * lam_k7_2) + (B_3_4 * lam_k7_3) + (B_4_4 * lam_k7_4) + (B_5_4 * lam_k7_5) + (B_6_4 * lam_k7_6) + (B_7_4 * lam_k7_7) + (B_8_4 * lam_k7_8);
u_k6_4 := LIMIT(u_min_4, u_k6_4 - rMPC_AlphaStep * grad_k6_4, u_max_4);
grad_k6_5 := R_w_5 * (u_k6_5 - u_ref_k6_5) + S_w_5 * (u_k6_5 - u_k5_5) + (B_1_5 * lam_k7_1) + (B_2_5 * lam_k7_2) + (B_3_5 * lam_k7_3) + (B_4_5 * lam_k7_4) + (B_5_5 * lam_k7_5) + (B_6_5 * lam_k7_6) + (B_7_5 * lam_k7_7) + (B_8_5 * lam_k7_8);
u_k6_5 := LIMIT(u_min_5, u_k6_5 - rMPC_AlphaStep * grad_k6_5, u_max_5);
grad_k6_6 := R_w_6 * (u_k6_6 - u_ref_k6_6) + S_w_6 * (u_k6_6 - u_k5_6) + (B_1_6 * lam_k7_1) + (B_2_6 * lam_k7_2) + (B_3_6 * lam_k7_3) + (B_4_6 * lam_k7_4) + (B_5_6 * lam_k7_5) + (B_6_6 * lam_k7_6) + (B_7_6 * lam_k7_7) + (B_8_6 * lam_k7_8);
u_k6_6 := LIMIT(u_min_6, u_k6_6 - rMPC_AlphaStep * grad_k6_6, u_max_6);
grad_k6_7 := R_w_7 * (u_k6_7 - u_ref_k6_7) + S_w_7 * (u_k6_7 - u_k5_7) + (B_1_7 * lam_k7_1) + (B_2_7 * lam_k7_2) + (B_3_7 * lam_k7_3) + (B_4_7 * lam_k7_4) + (B_5_7 * lam_k7_5) + (B_6_7 * lam_k7_6) + (B_7_7 * lam_k7_7) + (B_8_7 * lam_k7_8);
u_k6_7 := LIMIT(u_min_7, u_k6_7 - rMPC_AlphaStep * grad_k6_7, u_max_7);
grad_k6_8 := R_w_8 * (u_k6_8 - u_ref_k6_8) + S_w_8 * (u_k6_8 - u_k5_8) + (B_1_8 * lam_k7_1) + (B_2_8 * lam_k7_2) + (B_3_8 * lam_k7_3) + (B_4_8 * lam_k7_4) + (B_5_8 * lam_k7_5) + (B_6_8 * lam_k7_6) + (B_7_8 * lam_k7_7) + (B_8_8 * lam_k7_8);
u_k6_8 := LIMIT(u_min_8, u_k6_8 - rMPC_AlphaStep * grad_k6_8, u_max_8);
(* Gradient & Projection Step k=7 *)
grad_k7_1 := R_w_1 * (u_k7_1 - u_ref_k7_1) + S_w_1 * (u_k7_1 - u_k6_1) + (B_1_1 * lam_k8_1) + (B_2_1 * lam_k8_2) + (B_3_1 * lam_k8_3) + (B_4_1 * lam_k8_4) + (B_5_1 * lam_k8_5) + (B_6_1 * lam_k8_6) + (B_7_1 * lam_k8_7) + (B_8_1 * lam_k8_8);
u_k7_1 := LIMIT(u_min_1, u_k7_1 - rMPC_AlphaStep * grad_k7_1, u_max_1);
grad_k7_2 := R_w_2 * (u_k7_2 - u_ref_k7_2) + S_w_2 * (u_k7_2 - u_k6_2) + (B_1_2 * lam_k8_1) + (B_2_2 * lam_k8_2) + (B_3_2 * lam_k8_3) + (B_4_2 * lam_k8_4) + (B_5_2 * lam_k8_5) + (B_6_2 * lam_k8_6) + (B_7_2 * lam_k8_7) + (B_8_2 * lam_k8_8);
u_k7_2 := LIMIT(u_min_2, u_k7_2 - rMPC_AlphaStep * grad_k7_2, u_max_2);
grad_k7_3 := R_w_3 * (u_k7_3 - u_ref_k7_3) + S_w_3 * (u_k7_3 - u_k6_3) + (B_1_3 * lam_k8_1) + (B_2_3 * lam_k8_2) + (B_3_3 * lam_k8_3) + (B_4_3 * lam_k8_4) + (B_5_3 * lam_k8_5) + (B_6_3 * lam_k8_6) + (B_7_3 * lam_k8_7) + (B_8_3 * lam_k8_8);
u_k7_3 := LIMIT(u_min_3, u_k7_3 - rMPC_AlphaStep * grad_k7_3, u_max_3);
grad_k7_4 := R_w_4 * (u_k7_4 - u_ref_k7_4) + S_w_4 * (u_k7_4 - u_k6_4) + (B_1_4 * lam_k8_1) + (B_2_4 * lam_k8_2) + (B_3_4 * lam_k8_3) + (B_4_4 * lam_k8_4) + (B_5_4 * lam_k8_5) + (B_6_4 * lam_k8_6) + (B_7_4 * lam_k8_7) + (B_8_4 * lam_k8_8);
u_k7_4 := LIMIT(u_min_4, u_k7_4 - rMPC_AlphaStep * grad_k7_4, u_max_4);
grad_k7_5 := R_w_5 * (u_k7_5 - u_ref_k7_5) + S_w_5 * (u_k7_5 - u_k6_5) + (B_1_5 * lam_k8_1) + (B_2_5 * lam_k8_2) + (B_3_5 * lam_k8_3) + (B_4_5 * lam_k8_4) + (B_5_5 * lam_k8_5) + (B_6_5 * lam_k8_6) + (B_7_5 * lam_k8_7) + (B_8_5 * lam_k8_8);
u_k7_5 := LIMIT(u_min_5, u_k7_5 - rMPC_AlphaStep * grad_k7_5, u_max_5);
grad_k7_6 := R_w_6 * (u_k7_6 - u_ref_k7_6) + S_w_6 * (u_k7_6 - u_k6_6) + (B_1_6 * lam_k8_1) + (B_2_6 * lam_k8_2) + (B_3_6 * lam_k8_3) + (B_4_6 * lam_k8_4) + (B_5_6 * lam_k8_5) + (B_6_6 * lam_k8_6) + (B_7_6 * lam_k8_7) + (B_8_6 * lam_k8_8);
u_k7_6 := LIMIT(u_min_6, u_k7_6 - rMPC_AlphaStep * grad_k7_6, u_max_6);
grad_k7_7 := R_w_7 * (u_k7_7 - u_ref_k7_7) + S_w_7 * (u_k7_7 - u_k6_7) + (B_1_7 * lam_k8_1) + (B_2_7 * lam_k8_2) + (B_3_7 * lam_k8_3) + (B_4_7 * lam_k8_4) + (B_5_7 * lam_k8_5) + (B_6_7 * lam_k8_6) + (B_7_7 * lam_k8_7) + (B_8_7 * lam_k8_8);
u_k7_7 := LIMIT(u_min_7, u_k7_7 - rMPC_AlphaStep * grad_k7_7, u_max_7);
grad_k7_8 := R_w_8 * (u_k7_8 - u_ref_k7_8) + S_w_8 * (u_k7_8 - u_k6_8) + (B_1_8 * lam_k8_1) + (B_2_8 * lam_k8_2) + (B_3_8 * lam_k8_3) + (B_4_8 * lam_k8_4) + (B_5_8 * lam_k8_5) + (B_6_8 * lam_k8_6) + (B_7_8 * lam_k8_7) + (B_8_8 * lam_k8_8);
u_k7_8 := LIMIT(u_min_8, u_k7_8 - rMPC_AlphaStep * grad_k7_8, u_max_8);

(* --- 3.3 Evaluate Total Receding-Horizon Quadratic Cost Objective J --- *)
rMPC_ObjectiveCost_J := 0.0;
rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + Q_w_1 * (x_k0_1 - x_ref_k0_1) * (x_k0_1 - x_ref_k0_1) + Q_w_2 * (x_k0_2 - x_ref_k0_2) * (x_k0_2 - x_ref_k0_2) + Q_w_3 * (x_k0_3 - x_ref_k0_3) * (x_k0_3 - x_ref_k0_3) + Q_w_4 * (x_k0_4 - x_ref_k0_4) * (x_k0_4 - x_ref_k0_4) + Q_w_5 * (x_k0_5 - x_ref_k0_5) * (x_k0_5 - x_ref_k0_5) + Q_w_6 * (x_k0_6 - x_ref_k0_6) * (x_k0_6 - x_ref_k0_6) + Q_w_7 * (x_k0_7 - x_ref_k0_7) * (x_k0_7 - x_ref_k0_7) + Q_w_8 * (x_k0_8 - x_ref_k0_8) * (x_k0_8 - x_ref_k0_8) + R_w_1 * (u_k0_1 - u_ref_k0_1) * (u_k0_1 - u_ref_k0_1) + R_w_2 * (u_k0_2 - u_ref_k0_2) * (u_k0_2 - u_ref_k0_2) + R_w_3 * (u_k0_3 - u_ref_k0_3) * (u_k0_3 - u_ref_k0_3) + R_w_4 * (u_k0_4 - u_ref_k0_4) * (u_k0_4 - u_ref_k0_4) + R_w_5 * (u_k0_5 - u_ref_k0_5) * (u_k0_5 - u_ref_k0_5) + R_w_6 * (u_k0_6 - u_ref_k0_6) * (u_k0_6 - u_ref_k0_6) + R_w_7 * (u_k0_7 - u_ref_k0_7) * (u_k0_7 - u_ref_k0_7) + R_w_8 * (u_k0_8 - u_ref_k0_8) * (u_k0_8 - u_ref_k0_8);
rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + Q_w_1 * (x_k1_1 - x_ref_k1_1) * (x_k1_1 - x_ref_k1_1) + Q_w_2 * (x_k1_2 - x_ref_k1_2) * (x_k1_2 - x_ref_k1_2) + Q_w_3 * (x_k1_3 - x_ref_k1_3) * (x_k1_3 - x_ref_k1_3) + Q_w_4 * (x_k1_4 - x_ref_k1_4) * (x_k1_4 - x_ref_k1_4) + Q_w_5 * (x_k1_5 - x_ref_k1_5) * (x_k1_5 - x_ref_k1_5) + Q_w_6 * (x_k1_6 - x_ref_k1_6) * (x_k1_6 - x_ref_k1_6) + Q_w_7 * (x_k1_7 - x_ref_k1_7) * (x_k1_7 - x_ref_k1_7) + Q_w_8 * (x_k1_8 - x_ref_k1_8) * (x_k1_8 - x_ref_k1_8) + R_w_1 * (u_k1_1 - u_ref_k1_1) * (u_k1_1 - u_ref_k1_1) + R_w_2 * (u_k1_2 - u_ref_k1_2) * (u_k1_2 - u_ref_k1_2) + R_w_3 * (u_k1_3 - u_ref_k1_3) * (u_k1_3 - u_ref_k1_3) + R_w_4 * (u_k1_4 - u_ref_k1_4) * (u_k1_4 - u_ref_k1_4) + R_w_5 * (u_k1_5 - u_ref_k1_5) * (u_k1_5 - u_ref_k1_5) + R_w_6 * (u_k1_6 - u_ref_k1_6) * (u_k1_6 - u_ref_k1_6) + R_w_7 * (u_k1_7 - u_ref_k1_7) * (u_k1_7 - u_ref_k1_7) + R_w_8 * (u_k1_8 - u_ref_k1_8) * (u_k1_8 - u_ref_k1_8);
rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + Q_w_1 * (x_k2_1 - x_ref_k2_1) * (x_k2_1 - x_ref_k2_1) + Q_w_2 * (x_k2_2 - x_ref_k2_2) * (x_k2_2 - x_ref_k2_2) + Q_w_3 * (x_k2_3 - x_ref_k2_3) * (x_k2_3 - x_ref_k2_3) + Q_w_4 * (x_k2_4 - x_ref_k2_4) * (x_k2_4 - x_ref_k2_4) + Q_w_5 * (x_k2_5 - x_ref_k2_5) * (x_k2_5 - x_ref_k2_5) + Q_w_6 * (x_k2_6 - x_ref_k2_6) * (x_k2_6 - x_ref_k2_6) + Q_w_7 * (x_k2_7 - x_ref_k2_7) * (x_k2_7 - x_ref_k2_7) + Q_w_8 * (x_k2_8 - x_ref_k2_8) * (x_k2_8 - x_ref_k2_8) + R_w_1 * (u_k2_1 - u_ref_k2_1) * (u_k2_1 - u_ref_k2_1) + R_w_2 * (u_k2_2 - u_ref_k2_2) * (u_k2_2 - u_ref_k2_2) + R_w_3 * (u_k2_3 - u_ref_k2_3) * (u_k2_3 - u_ref_k2_3) + R_w_4 * (u_k2_4 - u_ref_k2_4) * (u_k2_4 - u_ref_k2_4) + R_w_5 * (u_k2_5 - u_ref_k2_5) * (u_k2_5 - u_ref_k2_5) + R_w_6 * (u_k2_6 - u_ref_k2_6) * (u_k2_6 - u_ref_k2_6) + R_w_7 * (u_k2_7 - u_ref_k2_7) * (u_k2_7 - u_ref_k2_7) + R_w_8 * (u_k2_8 - u_ref_k2_8) * (u_k2_8 - u_ref_k2_8);
rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + Q_w_1 * (x_k3_1 - x_ref_k3_1) * (x_k3_1 - x_ref_k3_1) + Q_w_2 * (x_k3_2 - x_ref_k3_2) * (x_k3_2 - x_ref_k3_2) + Q_w_3 * (x_k3_3 - x_ref_k3_3) * (x_k3_3 - x_ref_k3_3) + Q_w_4 * (x_k3_4 - x_ref_k3_4) * (x_k3_4 - x_ref_k3_4) + Q_w_5 * (x_k3_5 - x_ref_k3_5) * (x_k3_5 - x_ref_k3_5) + Q_w_6 * (x_k3_6 - x_ref_k3_6) * (x_k3_6 - x_ref_k3_6) + Q_w_7 * (x_k3_7 - x_ref_k3_7) * (x_k3_7 - x_ref_k3_7) + Q_w_8 * (x_k3_8 - x_ref_k3_8) * (x_k3_8 - x_ref_k3_8) + R_w_1 * (u_k3_1 - u_ref_k3_1) * (u_k3_1 - u_ref_k3_1) + R_w_2 * (u_k3_2 - u_ref_k3_2) * (u_k3_2 - u_ref_k3_2) + R_w_3 * (u_k3_3 - u_ref_k3_3) * (u_k3_3 - u_ref_k3_3) + R_w_4 * (u_k3_4 - u_ref_k3_4) * (u_k3_4 - u_ref_k3_4) + R_w_5 * (u_k3_5 - u_ref_k3_5) * (u_k3_5 - u_ref_k3_5) + R_w_6 * (u_k3_6 - u_ref_k3_6) * (u_k3_6 - u_ref_k3_6) + R_w_7 * (u_k3_7 - u_ref_k3_7) * (u_k3_7 - u_ref_k3_7) + R_w_8 * (u_k3_8 - u_ref_k3_8) * (u_k3_8 - u_ref_k3_8);
rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + Q_w_1 * (x_k4_1 - x_ref_k4_1) * (x_k4_1 - x_ref_k4_1) + Q_w_2 * (x_k4_2 - x_ref_k4_2) * (x_k4_2 - x_ref_k4_2) + Q_w_3 * (x_k4_3 - x_ref_k4_3) * (x_k4_3 - x_ref_k4_3) + Q_w_4 * (x_k4_4 - x_ref_k4_4) * (x_k4_4 - x_ref_k4_4) + Q_w_5 * (x_k4_5 - x_ref_k4_5) * (x_k4_5 - x_ref_k4_5) + Q_w_6 * (x_k4_6 - x_ref_k4_6) * (x_k4_6 - x_ref_k4_6) + Q_w_7 * (x_k4_7 - x_ref_k4_7) * (x_k4_7 - x_ref_k4_7) + Q_w_8 * (x_k4_8 - x_ref_k4_8) * (x_k4_8 - x_ref_k4_8) + R_w_1 * (u_k4_1 - u_ref_k4_1) * (u_k4_1 - u_ref_k4_1) + R_w_2 * (u_k4_2 - u_ref_k4_2) * (u_k4_2 - u_ref_k4_2) + R_w_3 * (u_k4_3 - u_ref_k4_3) * (u_k4_3 - u_ref_k4_3) + R_w_4 * (u_k4_4 - u_ref_k4_4) * (u_k4_4 - u_ref_k4_4) + R_w_5 * (u_k4_5 - u_ref_k4_5) * (u_k4_5 - u_ref_k4_5) + R_w_6 * (u_k4_6 - u_ref_k4_6) * (u_k4_6 - u_ref_k4_6) + R_w_7 * (u_k4_7 - u_ref_k4_7) * (u_k4_7 - u_ref_k4_7) + R_w_8 * (u_k4_8 - u_ref_k4_8) * (u_k4_8 - u_ref_k4_8);
rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + Q_w_1 * (x_k5_1 - x_ref_k5_1) * (x_k5_1 - x_ref_k5_1) + Q_w_2 * (x_k5_2 - x_ref_k5_2) * (x_k5_2 - x_ref_k5_2) + Q_w_3 * (x_k5_3 - x_ref_k5_3) * (x_k5_3 - x_ref_k5_3) + Q_w_4 * (x_k5_4 - x_ref_k5_4) * (x_k5_4 - x_ref_k5_4) + Q_w_5 * (x_k5_5 - x_ref_k5_5) * (x_k5_5 - x_ref_k5_5) + Q_w_6 * (x_k5_6 - x_ref_k5_6) * (x_k5_6 - x_ref_k5_6) + Q_w_7 * (x_k5_7 - x_ref_k5_7) * (x_k5_7 - x_ref_k5_7) + Q_w_8 * (x_k5_8 - x_ref_k5_8) * (x_k5_8 - x_ref_k5_8) + R_w_1 * (u_k5_1 - u_ref_k5_1) * (u_k5_1 - u_ref_k5_1) + R_w_2 * (u_k5_2 - u_ref_k5_2) * (u_k5_2 - u_ref_k5_2) + R_w_3 * (u_k5_3 - u_ref_k5_3) * (u_k5_3 - u_ref_k5_3) + R_w_4 * (u_k5_4 - u_ref_k5_4) * (u_k5_4 - u_ref_k5_4) + R_w_5 * (u_k5_5 - u_ref_k5_5) * (u_k5_5 - u_ref_k5_5) + R_w_6 * (u_k5_6 - u_ref_k5_6) * (u_k5_6 - u_ref_k5_6) + R_w_7 * (u_k5_7 - u_ref_k5_7) * (u_k5_7 - u_ref_k5_7) + R_w_8 * (u_k5_8 - u_ref_k5_8) * (u_k5_8 - u_ref_k5_8);
rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + Q_w_1 * (x_k6_1 - x_ref_k6_1) * (x_k6_1 - x_ref_k6_1) + Q_w_2 * (x_k6_2 - x_ref_k6_2) * (x_k6_2 - x_ref_k6_2) + Q_w_3 * (x_k6_3 - x_ref_k6_3) * (x_k6_3 - x_ref_k6_3) + Q_w_4 * (x_k6_4 - x_ref_k6_4) * (x_k6_4 - x_ref_k6_4) + Q_w_5 * (x_k6_5 - x_ref_k6_5) * (x_k6_5 - x_ref_k6_5) + Q_w_6 * (x_k6_6 - x_ref_k6_6) * (x_k6_6 - x_ref_k6_6) + Q_w_7 * (x_k6_7 - x_ref_k6_7) * (x_k6_7 - x_ref_k6_7) + Q_w_8 * (x_k6_8 - x_ref_k6_8) * (x_k6_8 - x_ref_k6_8) + R_w_1 * (u_k6_1 - u_ref_k6_1) * (u_k6_1 - u_ref_k6_1) + R_w_2 * (u_k6_2 - u_ref_k6_2) * (u_k6_2 - u_ref_k6_2) + R_w_3 * (u_k6_3 - u_ref_k6_3) * (u_k6_3 - u_ref_k6_3) + R_w_4 * (u_k6_4 - u_ref_k6_4) * (u_k6_4 - u_ref_k6_4) + R_w_5 * (u_k6_5 - u_ref_k6_5) * (u_k6_5 - u_ref_k6_5) + R_w_6 * (u_k6_6 - u_ref_k6_6) * (u_k6_6 - u_ref_k6_6) + R_w_7 * (u_k6_7 - u_ref_k6_7) * (u_k6_7 - u_ref_k6_7) + R_w_8 * (u_k6_8 - u_ref_k6_8) * (u_k6_8 - u_ref_k6_8);
rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + Q_w_1 * (x_k7_1 - x_ref_k7_1) * (x_k7_1 - x_ref_k7_1) + Q_w_2 * (x_k7_2 - x_ref_k7_2) * (x_k7_2 - x_ref_k7_2) + Q_w_3 * (x_k7_3 - x_ref_k7_3) * (x_k7_3 - x_ref_k7_3) + Q_w_4 * (x_k7_4 - x_ref_k7_4) * (x_k7_4 - x_ref_k7_4) + Q_w_5 * (x_k7_5 - x_ref_k7_5) * (x_k7_5 - x_ref_k7_5) + Q_w_6 * (x_k7_6 - x_ref_k7_6) * (x_k7_6 - x_ref_k7_6) + Q_w_7 * (x_k7_7 - x_ref_k7_7) * (x_k7_7 - x_ref_k7_7) + Q_w_8 * (x_k7_8 - x_ref_k7_8) * (x_k7_8 - x_ref_k7_8) + R_w_1 * (u_k7_1 - u_ref_k7_1) * (u_k7_1 - u_ref_k7_1) + R_w_2 * (u_k7_2 - u_ref_k7_2) * (u_k7_2 - u_ref_k7_2) + R_w_3 * (u_k7_3 - u_ref_k7_3) * (u_k7_3 - u_ref_k7_3) + R_w_4 * (u_k7_4 - u_ref_k7_4) * (u_k7_4 - u_ref_k7_4) + R_w_5 * (u_k7_5 - u_ref_k7_5) * (u_k7_5 - u_ref_k7_5) + R_w_6 * (u_k7_6 - u_ref_k7_6) * (u_k7_6 - u_ref_k7_6) + R_w_7 * (u_k7_7 - u_ref_k7_7) * (u_k7_7 - u_ref_k7_7) + R_w_8 * (u_k7_8 - u_ref_k7_8) * (u_k7_8 - u_ref_k7_8);
rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + P_w_1 * (x_k8_1 - x_ref_k8_1) * (x_k8_1 - x_ref_k8_1) + P_w_2 * (x_k8_2 - x_ref_k8_2) * (x_k8_2 - x_ref_k8_2) + P_w_3 * (x_k8_3 - x_ref_k8_3) * (x_k8_3 - x_ref_k8_3) + P_w_4 * (x_k8_4 - x_ref_k8_4) * (x_k8_4 - x_ref_k8_4) + P_w_5 * (x_k8_5 - x_ref_k8_5) * (x_k8_5 - x_ref_k8_5) + P_w_6 * (x_k8_6 - x_ref_k8_6) * (x_k8_6 - x_ref_k8_6) + P_w_7 * (x_k8_7 - x_ref_k8_7) * (x_k8_7 - x_ref_k8_7) + P_w_8 * (x_k8_8 - x_ref_k8_8) * (x_k8_8 - x_ref_k8_8);

(* --- 3.4 Active 4-Corner Dynamic Eccentric Leveling Counter-Moment Injection & Slew Clamp --- *)
(* Inject direct geometric counter-tilt trim (< 0.20 mm under 50 MN) onto MPC corner servo outputs *)
IF (nPackML_State = 6) AND ((nForgingSubPhase = 20) OR (nForgingSubPhase = 30) OR (nForgingSubPhase = 40) OR (nForgingSubPhase = 50) OR (nForgingSubPhase = 70)) THEN
    (* Geometric Corner Deviations from Mean Slide Plane: +ve = corner too high -> drive down (+servo) *)
    u_k0_2 := LIMIT(-100.0, u_k0_2 + 185.0 * (rPos_CornerFL_mm - rPos_MeanCorners_mm) - 0.0028 * rMoment_EccentricX_kNm + 0.0032 * rMoment_EccentricY_kNm, 100.0);
    u_k0_3 := LIMIT(-100.0, u_k0_3 + 185.0 * (rPos_CornerFR_mm - rPos_MeanCorners_mm) + 0.0028 * rMoment_EccentricX_kNm + 0.0032 * rMoment_EccentricY_kNm, 100.0);
    u_k0_4 := LIMIT(-100.0, u_k0_4 + 185.0 * (rPos_CornerRL_mm - rPos_MeanCorners_mm) - 0.0028 * rMoment_EccentricX_kNm - 0.0032 * rMoment_EccentricY_kNm, 100.0);
    u_k0_5 := LIMIT(-100.0, u_k0_5 + 185.0 * (rPos_CornerRR_mm - rPos_MeanCorners_mm) + 0.0028 * rMoment_EccentricX_kNm - 0.0032 * rMoment_EccentricY_kNm, 100.0);

    (* Apply Deterministic Actuator Slew-Rate Limits [%/scan] *)
    rCmd_MainFlow_pct := LIMIT(rCmd_MainFlow_pct - du_max_1, u_k0_1, rCmd_MainFlow_pct + du_max_1);
    rCmd_ServoFL_pct := LIMIT(rCmd_ServoFL_pct - du_max_2, u_k0_2, rCmd_ServoFL_pct + du_max_2);
    rCmd_ServoFR_pct := LIMIT(rCmd_ServoFR_pct - du_max_3, u_k0_3, rCmd_ServoFR_pct + du_max_3);
    rCmd_ServoRL_pct := LIMIT(rCmd_ServoRL_pct - du_max_4, u_k0_4, rCmd_ServoRL_pct + du_max_4);
    rCmd_ServoRR_pct := LIMIT(rCmd_ServoRR_pct - du_max_5, u_k0_5, rCmd_ServoRR_pct + du_max_5);
    rCmd_AccumDischarge_pct := LIMIT(rCmd_AccumDischarge_pct - du_max_6, u_k0_6, rCmd_AccumDischarge_pct + du_max_6);
    rCmd_DecompValve_pct := LIMIT(rCmd_DecompValve_pct - du_max_7, u_k0_7, rCmd_DecompValve_pct + du_max_7);
    rCmd_DieThermalTrim_pct := LIMIT(rCmd_DieThermalTrim_pct - du_max_8, u_k0_8, rCmd_DieThermalTrim_pct + du_max_8);
ELSE
    (* Safe Idle / Non-Motion Zeroing with Controlled Ramp-Down *)
    rCmd_MainFlow_pct := 0.0;
    rCmd_ServoFL_pct := 0.0;
    rCmd_ServoFR_pct := 0.0;
    rCmd_ServoRL_pct := 0.0;
    rCmd_ServoRR_pct := 0.0;
    rCmd_AccumDischarge_pct := 0.0;
    rCmd_DieThermalTrim_pct := LIMIT(-100.0, 2.5 * (rRecipe_DieTempTarget_degC - 0.5 * (rTemp_UpperDieMean_degC + rTemp_LowerDieMean_degC)), 100.0);
END_IF;

(* ================================================================================================== *)
(* PHASE 4: 17-STATE DETERMINISTIC PACKML FINITE STATE MACHINE & 400-BAR POWER PACK SEQUENCING      *)
(* ================================================================================================== *)

(* --- 4.1 400-Bar Accumulator Power Pack 4-Pump Lead/Lag Staging Control --- *)
IF (nPackML_State = 3) OR (nPackML_State = 4) OR (nPackML_State = 5) OR (nPackML_State = 6) OR (nPackML_State = 10) OR (nPackML_State = 11) OR (nPackML_State = 12) OR (nPackML_State = 13) OR (nPackML_State = 14) THEN
    (* Stage 1-4 radial piston pumps based on TMR Accumulator Pressure [bar] with hysteresis *)
    IF rTMR_AccumPress_Voted_bar < 392.0 THEN
        bCmd_PumpBank1_Load := TRUE;
    ELSIF rTMR_AccumPress_Voted_bar >= 400.0 THEN
        bCmd_PumpBank1_Load := FALSE;
    END_IF;
    IF rTMR_AccumPress_Voted_bar < 382.0 THEN
        bCmd_PumpBank2_Load := TRUE;
    ELSIF rTMR_AccumPress_Voted_bar >= 396.0 THEN
        bCmd_PumpBank2_Load := FALSE;
    END_IF;
    IF rTMR_AccumPress_Voted_bar < 368.0 THEN
        bCmd_PumpBank3_Load := TRUE;
    ELSIF rTMR_AccumPress_Voted_bar >= 390.0 THEN
        bCmd_PumpBank3_Load := FALSE;
    END_IF;
    IF rTMR_AccumPress_Voted_bar < 350.0 THEN
        bCmd_PumpBank4_Load := TRUE;
    ELSIF rTMR_AccumPress_Voted_bar >= 384.0 THEN
        bCmd_PumpBank4_Load := FALSE;
    END_IF;
ELSE
    (* Unload all 4 radial piston pump banks to tank circulation *)
    bCmd_PumpBank1_Load := FALSE;
    bCmd_PumpBank2_Load := FALSE;
    bCmd_PumpBank3_Load := FALSE;
    bCmd_PumpBank4_Load := FALSE;
END_IF;

(* --- 4.2 PackML State Timer & Global Safety Abort Override --- *)
IF nPackML_State <> nPackML_PrevState THEN
    rPackML_StateTimer_s := 0.0;
    nPackML_PrevState := nPackML_State;
ELSE
    rPackML_StateTimer_s := rPackML_StateTimer_s + rTs_s;
END_IF;
rCycle_TotalTime_s := rCycle_TotalTime_s + rTs_s;
bStroke_CompletedPulse := FALSE;

(* Immediate Transition to State 8 (ABORTING) on Cat 4 PL e Safety Trip, Priority-1 Fault, or Abort Cmd *)
IF (bCmd_PackML_Abort OR bSafetyTrip_Latched OR bProcessAlarm_Critical) AND (nPackML_State <> 8) AND (nPackML_State <> 9) THEN
    nPackML_State := 8;
    nForgingSubPhase := 0;
END_IF;

(* --- 4.3 17-State Deterministic PackML State Machine (ANSI/ISA-88 / OMAC) --- *)
CASE nPackML_State OF
    0: (* UNDEFINED: Cold-Boot Initialization -> Transition to ABORTED or STOPPED *)
        bCmd_PreFillValve_Open := FALSE;
        bCmd_Robot_StartSpray := FALSE;
        bCmd_Robot_EntryPermissive := FALSE;
        bCmd_Ejector_Advance := FALSE;
        bCmd_WedgeRetract_Ch1 := FALSE;
        bCmd_WedgeRetract_Ch2 := FALSE;
        IF bSafetyTrip_Latched OR (NOT bSafe_EStopOK) THEN
            nPackML_State := 9; (* ABORTED *)
        ELSE
            nPackML_State := 2; (* STOPPED *)
        END_IF;

    1: (* CLEARING: Fault Reset, Drop-Away Safety Wedge Integrity Check, & Decompression Verify *)
        bCmd_WedgeRetract_Ch1 := FALSE;
        bCmd_WedgeRetract_Ch2 := FALSE;
        rCmd_DecompValve_pct := 100.0;
        IF (rTMR_MainPress_Voted_bar < 8.0) AND bSafe_WedgesAllExtended AND bSafe_EStopOK AND (NOT bSafetyTrip_Latched) THEN
            rCmd_DecompValve_pct := 0.0;
            nPackML_State := 2; (* STOPPED *)
        END_IF;

    2: (* STOPPED: Press Parked Safely on 4-Corner Drop-Away Wedges, Main Pressure Venting *)
        bCmd_WedgeRetract_Ch1 := FALSE;
        bCmd_WedgeRetract_Ch2 := FALSE;
        bCmd_PreFillValve_Open := FALSE;
        bCmd_Robot_StartSpray := FALSE;
        bCmd_Robot_EntryPermissive := bSafe_WedgesAllExtended AND (rPos_MeanCorners_mm >= (rRecipe_TDC_Height_mm - 5.0));
        IF bCmd_PackML_Reset AND bMasterEnable AND bSafe_EStopOK AND bSafe_LightCurtainsOK AND (NOT bSafetyTrip_Latched) THEN
            nPackML_State := 15; (* RESETTING *)
        END_IF;

    3: (* STARTING: Charge 400-Bar Accumulator, Verify Robot Home, & Retract Safety Wedges *)
        bCmd_Robot_EntryPermissive := FALSE;
        IF bRobot_InHomeSafe AND (rTMR_AccumPress_Voted_bar >= 360.0) AND (rLevel_PreFillTank_pct >= 60.0) THEN
            bCmd_WedgeRetract_Ch1 := TRUE;
            bCmd_WedgeRetract_Ch2 := TRUE;
            IF bSafe_WedgesAllRetracted AND (rPackML_StateTimer_s >= 0.350) THEN
                nPackML_State := 6; (* EXECUTE *)
                nForgingSubPhase := 10;
                rSubPhase_Timer_s := 0.0;
            END_IF;
        END_IF;
        IF bCmd_PackML_Stop THEN nPackML_State := 7; END_IF;

    4: (* IDLE: Ready at TDC, Wedges Monitored, Accumulator Charged, Awaiting Start *)
        bCmd_PreFillValve_Open := FALSE;
        bCmd_Robot_EntryPermissive := bSafe_WedgesAllExtended;
        IF bCmd_PackML_Start AND bMasterEnable AND bRobot_InHomeSafe AND bSafe_LightCurtainsOK THEN
            IF (nOperatingMode <> 0) OR bSafe_TwoHandValid THEN
                nPackML_State := 3; (* STARTING *)
            END_IF;
        ELSIF bCmd_PackML_Stop THEN
            nPackML_State := 7; (* STOPPING *)
        END_IF;

    5: (* SUSPENDED: Upstream Billet Induction Heater Wait / Die Thermal Soak *)
        bCmd_WedgeRetract_Ch1 := FALSE;
        bCmd_WedgeRetract_Ch2 := FALSE;
        bCmd_PreFillValve_Open := FALSE;
        IF bCmd_PackML_Unsuspend OR (bBillet_LoadedInDie AND (rTMR_BilletPyro_Voted_degC >= rRecipe_BilletTempMin_degC)) THEN
            nPackML_State := 14; (* UNSUSPENDING *)
        ELSIF bCmd_PackML_Stop THEN
            nPackML_State := 7; (* STOPPING *)
        END_IF;

    6: (* EXECUTE: 9-Phase Deterministic Closed-Die Forging Production Cycle *)
        rCycle_ScheduledTime_s := rCycle_ScheduledTime_s + rTs_s;
        rCycle_ProductiveTime_s := rCycle_ProductiveTime_s + rTs_s;
        rSubPhase_Timer_s := rSubPhase_Timer_s + rTs_s;

        IF bCmd_PackML_Hold THEN
            nPackML_State := 10; (* HOLDING *)
        ELSIF bCmd_PackML_Suspend THEN
            nPackML_State := 13; (* SUSPENDING *)
        ELSIF bCmd_PackML_Stop THEN
            nPackML_State := 7; (* STOPPING *)
        END_IF;

        CASE nForgingSubPhase OF
            10: (* SUB_10_BILLET_LOAD_PYRO_VERIFY: Verify Hot Billet Seated & Pyrometer Window *)
                bCmd_Robot_EntryPermissive := FALSE;
                bCmd_Robot_StartSpray := FALSE;
                bCmd_Ejector_Advance := FALSE;
                bCmd_PreFillValve_Open := FALSE;
                rCmd_DecompValve_pct := 0.0;
                rPeakForce_ThisCycle_kN := 0.0;
                rMaxTilt_ThisCycle_mm := 0.0;
                rMinBilletTemp_ThisCycle_degC := rTMR_BilletPyro_Voted_degC;
                rEnergy_CycleWork_kJ := 0.0;
                IF bRobot_InHomeSafe AND bSafe_WedgesAllRetracted AND (rTMR_AccumPress_Voted_bar >= 355.0) THEN
                    IF (nOperatingMode = 3) OR (bBillet_LoadedInDie AND (rTMR_BilletPyro_Voted_degC >= rRecipe_BilletTempMin_degC) AND (rTMR_BilletPyro_Voted_degC <= rRecipe_BilletTempMax_degC)) THEN
                        nForgingSubPhase := 20;
                        rSubPhase_Timer_s := 0.0;
                    ELSIF rSubPhase_Timer_s >= 15.0 THEN
                        nPackML_State := 13; (* SUSPENDING due to billet starvation/temp out of spec *)
                    END_IF;
                END_IF;

            20: (* SUB_20_PREFILL_FAST_APPROACH: Open DN350 Pre-Fill Mushroom Valve & Fast Down *)
                bCmd_PreFillValve_Open := TRUE;
                bCycle_PreFillClosedOK := FALSE;
                IF bLS_PreFillValve_Open THEN
                    IF rPos_MeanCorners_mm <= rRecipe_SlowdownHeight_mm THEN
                        nForgingSubPhase := 30;
                        rSubPhase_Timer_s := 0.0;
                    END_IF;
                END_IF;

            30: (* SUB_30_PREFILL_CLOSE_PRESSURIZE: Hard-Seat Pre-Fill Check & Engage 400-Bar Accumulator *)
                bCmd_PreFillValve_Open := FALSE;
                IF bLS_PreFillValve_Closed AND (NOT bLS_PreFillValve_Open) THEN
                    bCycle_PreFillClosedOK := TRUE;
                    IF (rTMR_MainPress_Voted_bar >= 45.0) OR (rSubPhase_Timer_s >= 0.080) THEN
                        nForgingSubPhase := 40;
                        rSubPhase_Timer_s := 0.0;
                    END_IF;
                END_IF;

            40: (* SUB_40_ACTIVE_FORGING_50MN_LEVELING: Active MPC 50 MN Forging & < 0.2 mm Tilt Control *)
                bCmd_PreFillValve_Open := FALSE;
                (* Terminate forging advance upon reaching thermal-compensated BDC or target tonnage *)
                IF (rPos_MeanCorners_mm <= (rRecipe_BDC_Height_mm - rDie_ThermalExpComp_mm + 0.15)) OR (rForce_TotalPress_kN >= rRecipe_TargetForce_kN) THEN
                    nForgingSubPhase := 50;
                    rSubPhase_Timer_s := 0.0;
                    rDwell_Timer_s := 0.0;
                END_IF;

            50: (* SUB_50_DWELL_PYRO_THERMAL_HOLD: Isothermal BDC Dwell Hold & Thermal Observer *)
                rDwell_Timer_s := rDwell_Timer_s + rTs_s;
                IF (rDwell_Timer_s * 1000.0) >= rRecipe_DwellTime_ms THEN
                    rBDCHeight_ThisCycle_mm := rPos_MeanCorners_mm + rDie_ThermalExpComp_mm;
                    nForgingSubPhase := 60;
                    rSubPhase_Timer_s := 0.0;
                    rDecomp_Timer_s := 0.0;
                    bCycle_DecompDoneOK := FALSE;
                END_IF;

            60: (* SUB_60_DECOMPRESSION_RAMP: Controlled 400-Bar -> < 12-Bar Decompression Throttle *)
                rDecomp_Timer_s := rDecomp_Timer_s + rTs_s;
                IF rTMR_MainPress_Voted_bar <= 12.0 THEN
                    bCycle_DecompDoneOK := TRUE;
                    rCmd_DecompValve_pct := 0.0;
                    nForgingSubPhase := 70;
                    rSubPhase_Timer_s := 0.0;
                END_IF;

            70: (* SUB_70_STRIPPING_RETURN_TDC: Open Pre-Fill & Rapid Stripping Return to TDC *)
                IF bCycle_DecompDoneOK THEN
                    bCmd_PreFillValve_Open := TRUE;
                    IF rPos_MeanCorners_mm >= (rRecipe_TDC_Height_mm - 1.50) THEN
                        bCmd_PreFillValve_Open := FALSE;
                        nForgingSubPhase := 80;
                        rSubPhase_Timer_s := 0.0;
                    END_IF;
                END_IF;

            80: (* SUB_80_PART_EJECT_ROBOT_PICK: Knock-Out Ejector, Robot Unload & 50-Part SPC Logging *)
                bCmd_Ejector_Advance := TRUE;
                IF bBillet_EjectedConfirmed AND (rSubPhase_Timer_s >= 0.400) THEN
                    bCmd_Ejector_Advance := FALSE;
                    bStroke_CompletedPulse := TRUE;
                    udiBatch_CompletedParts := udiBatch_CompletedParts + 1;
                    IF (rMaxTilt_ThisCycle_mm <= rRecipe_MaxTiltLimit_mm) AND (ABS(rBDCHeight_ThisCycle_mm - rRecipe_BDC_Height_mm) <= 0.50) THEN
                        udiGoodPartsCount := udiGoodPartsCount + 1;
                    END_IF;
                    nForgingSubPhase := 90;
                    rSubPhase_Timer_s := 0.0;
                    rSpray_Timer_s := 0.0;
                    rPurge_Timer_s := 0.0;
                END_IF;

            90: (* SUB_90_DIE_LUBRICATION_SPRAY_HANDSHAKE: Spray Robot Graphite Emulsion & Air Purge *)
                bCmd_Robot_EntryPermissive := (rPos_MeanCorners_mm >= (rRecipe_TDC_Height_mm - 2.0)) AND (rTMR_MainPress_Voted_bar < 10.0);
                IF bCmd_Robot_EntryPermissive THEN
                    bCmd_Robot_StartSpray := TRUE;
                    rSpray_Timer_s := rSpray_Timer_s + rTs_s;
                    IF (rSpray_Timer_s >= 0.250) AND (rSpray_Timer_s <= 1.650) THEN
                        bCmd_LubeEmulsion_Valve := TRUE;
                        bCmd_AirPurge_Valve := FALSE;
                    ELSIF (rSpray_Timer_s > 1.650) AND (rSpray_Timer_s <= 2.350) THEN
                        bCmd_LubeEmulsion_Valve := FALSE;
                        bCmd_AirPurge_Valve := TRUE;
                    ELSE
                        bCmd_LubeEmulsion_Valve := FALSE;
                        bCmd_AirPurge_Valve := FALSE;
                    END_IF;
                    IF (bRobot_SprayCycleDone OR (rSpray_Timer_s >= 2.500)) AND bRobot_InHomeSafe THEN
                        bCmd_Robot_StartSpray := FALSE;
                        bCmd_LubeEmulsion_Valve := FALSE;
                        bCmd_AirPurge_Valve := FALSE;
                        IF udiBatch_CompletedParts >= udiRecipe_BatchTargetParts THEN
                            nPackML_State := 16; (* COMPLETING *)
                            nForgingSubPhase := 0;
                        ELSIF nOperatingMode = 2 THEN
                            nPackML_State := 10; (* HOLDING after single stroke *)
                            nForgingSubPhase := 0;
                        ELSE
                            nForgingSubPhase := 10;
                            rSubPhase_Timer_s := 0.0;
                        END_IF;
                    END_IF;
                END_IF;
        ELSE
            nForgingSubPhase := 10;
        END_CASE;

    7: (* STOPPING: Controlled Decompression, TDC Return, & Engage Drop-Away Safety Wedges *)
        bCmd_Robot_StartSpray := FALSE;
        bCmd_LubeEmulsion_Valve := FALSE;
        bCmd_AirPurge_Valve := FALSE;
        IF rTMR_MainPress_Voted_bar > 10.0 THEN
            rCmd_DecompValve_pct := 65.0;
        ELSE
            rCmd_DecompValve_pct := 0.0;
            bCmd_PreFillValve_Open := TRUE;
            IF rPos_MeanCorners_mm >= (rRecipe_TDC_Height_mm - 2.0) THEN
                bCmd_PreFillValve_Open := FALSE;
                bCmd_WedgeRetract_Ch1 := FALSE;
                bCmd_WedgeRetract_Ch2 := FALSE;
                IF bSafe_WedgesAllExtended THEN
                    nPackML_State := 2; (* STOPPED *)
                END_IF;
            END_IF;
        END_IF;

    8: (* ABORTING: Immediate Cat 4 PL e Hydraulic Energy Dump & Drop Safety Wedges *)
        bCmd_PreFillValve_Open := FALSE;
        bCmd_Robot_StartSpray := FALSE;
        bCmd_LubeEmulsion_Valve := FALSE;
        bCmd_AirPurge_Valve := FALSE;
        bCmd_Ejector_Advance := FALSE;
        bCmd_WedgeRetract_Ch1 := FALSE;
        bCmd_WedgeRetract_Ch2 := FALSE;
        rCmd_DecompValve_pct := 100.0;
        IF (rTMR_MainPress_Voted_bar <= 15.0) AND (rPackML_StateTimer_s >= 0.200) THEN
            nPackML_State := 9; (* ABORTED *)
        END_IF;

    9: (* ABORTED: Energy Isolated, Latched Safe State *)
        bCmd_WedgeRetract_Ch1 := FALSE;
        bCmd_WedgeRetract_Ch2 := FALSE;
        rCmd_DecompValve_pct := 0.0;
        IF bCmd_PackML_Clear AND bSafe_EStopOK AND (NOT bSafetyTrip_Latched) AND (NOT bProcessAlarm_Critical) THEN
            nPackML_State := 1; (* CLEARING *)
        END_IF;

    10: (* HOLDING: Controlled Cycle Pause & Hydraulic Pressure Hold/Vent *)
        bCmd_PreFillValve_Open := FALSE;
        rCmd_DecompValve_pct := 45.0;
        IF rTMR_MainPress_Voted_bar <= 12.0 THEN
            rCmd_DecompValve_pct := 0.0;
            nPackML_State := 11; (* HELD *)
        END_IF;

    11: (* HELD: Safe Held Pause State *)
        rCycle_ScheduledTime_s := rCycle_ScheduledTime_s + rTs_s;
        IF bCmd_PackML_Unhold AND bSafe_LightCurtainsOK AND bRobot_InHomeSafe THEN
            nPackML_State := 12; (* UNHOLDING *)
        ELSIF bCmd_PackML_Stop THEN
            nPackML_State := 7; (* STOPPING *)
        END_IF;

    12: (* UNHOLDING: Re-Verify Accumulator & Safety Wedges before Resuming Execute *)
        IF (rTMR_AccumPress_Voted_bar >= 355.0) AND bSafe_WedgesAllRetracted THEN
            nPackML_State := 6; (* EXECUTE *)
            IF nForgingSubPhase = 0 THEN nForgingSubPhase := 10; END_IF;
        ELSIF rPackML_StateTimer_s >= 2.0 THEN
            nPackML_State := 3; (* STARTING *)
        END_IF;

    13: (* SUSPENDING: Return to TDC & Engage Safety Wedges during Billet Starvation *)
        IF rPos_MeanCorners_mm >= (rRecipe_TDC_Height_mm - 2.0) THEN
            bCmd_WedgeRetract_Ch1 := FALSE;
            bCmd_WedgeRetract_Ch2 := FALSE;
            IF bSafe_WedgesAllExtended THEN
                nPackML_State := 5; (* SUSPENDED *)
            END_IF;
        END_IF;

    14: (* UNSUSPENDING: Retract Safety Wedges & Re-Enter Execute *)
        bCmd_WedgeRetract_Ch1 := TRUE;
        bCmd_WedgeRetract_Ch2 := TRUE;
        IF bSafe_WedgesAllRetracted AND (rTMR_AccumPress_Voted_bar >= 360.0) THEN
            nPackML_State := 6; (* EXECUTE *)
            nForgingSubPhase := 10;
            rSubPhase_Timer_s := 0.0;
        END_IF;

    15: (* RESETTING: Verify N2 Precharge, Oil Cleanliness, & Servo Null Calibration *)
        IF (rPress_AccumN2_Precharge_bar >= 250.0) AND (rISO_OilCleanliness_Code <= 18.0) AND (ABS(rSpoolFB_ServoFL_pct) <= 2.0) THEN
            IF rPackML_StateTimer_s >= 0.250 THEN
                nPackML_State := 4; (* IDLE *)
            END_IF;
        END_IF;

    16: (* COMPLETING: Batch Target Reached, Return TDC & Apply Die Preservative Coat *)
        bCmd_WedgeRetract_Ch1 := FALSE;
        bCmd_WedgeRetract_Ch2 := FALSE;
        IF bSafe_WedgesAllExtended AND (rTMR_MainPress_Voted_bar < 10.0) THEN
            nPackML_State := 17; (* COMPLETE *)
        END_IF;

    17: (* COMPLETE: Batch Production Complete *)
        bCmd_Robot_EntryPermissive := TRUE;
        IF bCmd_PackML_Reset THEN
            udiBatch_CompletedParts := 0;
            udiGoodPartsCount := 0;
            nPackML_State := 15; (* RESETTING *)
        ELSIF bCmd_PackML_Stop THEN
            nPackML_State := 7; (* STOPPING *)
        END_IF;
ELSE
    nPackML_State := 0;
END_CASE;

(* ================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 24-TAG MULTI-TIERED PROCESS ALARMS WITH HYSTERESIS, DEBOUNCE & ESCALATION  *)
(* ================================================================================================== *)

(* --- 5.1 ISA-18.2 Tag #1: Main Ram Hydraulic Pressure [bar] --- *)
rAlm_PV_1 := rTMR_MainPress_Voted_bar;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_1 >= rAlm_HH_1 THEN
    rAlm_TmrHH_1 := rAlm_TmrHH_1 + rTs_s;
    IF rAlm_TmrHH_1 >= rAlm_Deb_1 THEN bAlm_ActHH_1 := TRUE; bAlm_LatHH_1 := TRUE; END_IF;
ELSIF rAlm_PV_1 <= (rAlm_HH_1 - rAlm_DB_1) THEN
    rAlm_TmrHH_1 := 0.0; bAlm_ActHH_1 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_1 >= rAlm_H_1 THEN
    rAlm_TmrH_1 := rAlm_TmrH_1 + rTs_s;
    IF rAlm_TmrH_1 >= rAlm_Deb_1 THEN bAlm_ActH_1 := TRUE; bAlm_LatH_1 := TRUE; END_IF;
ELSIF rAlm_PV_1 <= (rAlm_H_1 - rAlm_DB_1) THEN
    rAlm_TmrH_1 := 0.0; bAlm_ActH_1 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_1 <= rAlm_L_1 THEN
    rAlm_TmrL_1 := rAlm_TmrL_1 + rTs_s;
    IF rAlm_TmrL_1 >= rAlm_Deb_1 THEN bAlm_ActL_1 := TRUE; bAlm_LatL_1 := TRUE; END_IF;
ELSIF rAlm_PV_1 >= (rAlm_L_1 + rAlm_DB_1) THEN
    rAlm_TmrL_1 := 0.0; bAlm_ActL_1 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_1 <= rAlm_LL_1 THEN
    rAlm_TmrLL_1 := rAlm_TmrLL_1 + rTs_s;
    IF rAlm_TmrLL_1 >= rAlm_Deb_1 THEN bAlm_ActLL_1 := TRUE; bAlm_LatLL_1 := TRUE; END_IF;
ELSIF rAlm_PV_1 >= (rAlm_LL_1 + rAlm_DB_1) THEN
    rAlm_TmrLL_1 := 0.0; bAlm_ActLL_1 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_1 OR bAlm_ActH_1 OR bAlm_ActL_1 OR bAlm_ActLL_1 THEN
    IF NOT bAlm_Ack_1 THEN
        rAlm_EscTmr_1 := rAlm_EscTmr_1 + rTs_s;
        IF rAlm_EscTmr_1 >= 30.0 THEN bAlm_Escalated_1 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_1 := 0.0; bAlm_Escalated_1 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_1 := TRUE;
    IF NOT bAlm_ActHH_1 THEN bAlm_LatHH_1 := FALSE; END_IF;
    IF NOT bAlm_ActH_1 THEN bAlm_LatH_1 := FALSE; END_IF;
    IF NOT bAlm_ActL_1 THEN bAlm_LatL_1 := FALSE; END_IF;
    IF NOT bAlm_ActLL_1 THEN bAlm_LatLL_1 := FALSE; END_IF;
END_IF;

(* --- 5.2 ISA-18.2 Tag #2: 400-Bar Accumulator Bank Pressure [bar] --- *)
rAlm_PV_2 := rTMR_AccumPress_Voted_bar;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_2 >= rAlm_HH_2 THEN
    rAlm_TmrHH_2 := rAlm_TmrHH_2 + rTs_s;
    IF rAlm_TmrHH_2 >= rAlm_Deb_2 THEN bAlm_ActHH_2 := TRUE; bAlm_LatHH_2 := TRUE; END_IF;
ELSIF rAlm_PV_2 <= (rAlm_HH_2 - rAlm_DB_2) THEN
    rAlm_TmrHH_2 := 0.0; bAlm_ActHH_2 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_2 >= rAlm_H_2 THEN
    rAlm_TmrH_2 := rAlm_TmrH_2 + rTs_s;
    IF rAlm_TmrH_2 >= rAlm_Deb_2 THEN bAlm_ActH_2 := TRUE; bAlm_LatH_2 := TRUE; END_IF;
ELSIF rAlm_PV_2 <= (rAlm_H_2 - rAlm_DB_2) THEN
    rAlm_TmrH_2 := 0.0; bAlm_ActH_2 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_2 <= rAlm_L_2 THEN
    rAlm_TmrL_2 := rAlm_TmrL_2 + rTs_s;
    IF rAlm_TmrL_2 >= rAlm_Deb_2 THEN bAlm_ActL_2 := TRUE; bAlm_LatL_2 := TRUE; END_IF;
ELSIF rAlm_PV_2 >= (rAlm_L_2 + rAlm_DB_2) THEN
    rAlm_TmrL_2 := 0.0; bAlm_ActL_2 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_2 <= rAlm_LL_2 THEN
    rAlm_TmrLL_2 := rAlm_TmrLL_2 + rTs_s;
    IF rAlm_TmrLL_2 >= rAlm_Deb_2 THEN bAlm_ActLL_2 := TRUE; bAlm_LatLL_2 := TRUE; END_IF;
ELSIF rAlm_PV_2 >= (rAlm_LL_2 + rAlm_DB_2) THEN
    rAlm_TmrLL_2 := 0.0; bAlm_ActLL_2 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_2 OR bAlm_ActH_2 OR bAlm_ActL_2 OR bAlm_ActLL_2 THEN
    IF NOT bAlm_Ack_2 THEN
        rAlm_EscTmr_2 := rAlm_EscTmr_2 + rTs_s;
        IF rAlm_EscTmr_2 >= 30.0 THEN bAlm_Escalated_2 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_2 := 0.0; bAlm_Escalated_2 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_2 := TRUE;
    IF NOT bAlm_ActHH_2 THEN bAlm_LatHH_2 := FALSE; END_IF;
    IF NOT bAlm_ActH_2 THEN bAlm_LatH_2 := FALSE; END_IF;
    IF NOT bAlm_ActL_2 THEN bAlm_LatL_2 := FALSE; END_IF;
    IF NOT bAlm_ActLL_2 THEN bAlm_LatLL_2 := FALSE; END_IF;
END_IF;

(* --- 5.3 ISA-18.2 Tag #3: 4-Corner Max Slide Tilt Deviation [mm] --- *)
rAlm_PV_3 := rTilt_MaxCornerDelta_mm;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_3 >= rAlm_HH_3 THEN
    rAlm_TmrHH_3 := rAlm_TmrHH_3 + rTs_s;
    IF rAlm_TmrHH_3 >= rAlm_Deb_3 THEN bAlm_ActHH_3 := TRUE; bAlm_LatHH_3 := TRUE; END_IF;
ELSIF rAlm_PV_3 <= (rAlm_HH_3 - rAlm_DB_3) THEN
    rAlm_TmrHH_3 := 0.0; bAlm_ActHH_3 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_3 >= rAlm_H_3 THEN
    rAlm_TmrH_3 := rAlm_TmrH_3 + rTs_s;
    IF rAlm_TmrH_3 >= rAlm_Deb_3 THEN bAlm_ActH_3 := TRUE; bAlm_LatH_3 := TRUE; END_IF;
ELSIF rAlm_PV_3 <= (rAlm_H_3 - rAlm_DB_3) THEN
    rAlm_TmrH_3 := 0.0; bAlm_ActH_3 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_3 <= rAlm_L_3 THEN
    rAlm_TmrL_3 := rAlm_TmrL_3 + rTs_s;
    IF rAlm_TmrL_3 >= rAlm_Deb_3 THEN bAlm_ActL_3 := TRUE; bAlm_LatL_3 := TRUE; END_IF;
ELSIF rAlm_PV_3 >= (rAlm_L_3 + rAlm_DB_3) THEN
    rAlm_TmrL_3 := 0.0; bAlm_ActL_3 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_3 <= rAlm_LL_3 THEN
    rAlm_TmrLL_3 := rAlm_TmrLL_3 + rTs_s;
    IF rAlm_TmrLL_3 >= rAlm_Deb_3 THEN bAlm_ActLL_3 := TRUE; bAlm_LatLL_3 := TRUE; END_IF;
ELSIF rAlm_PV_3 >= (rAlm_LL_3 + rAlm_DB_3) THEN
    rAlm_TmrLL_3 := 0.0; bAlm_ActLL_3 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_3 OR bAlm_ActH_3 OR bAlm_ActL_3 OR bAlm_ActLL_3 THEN
    IF NOT bAlm_Ack_3 THEN
        rAlm_EscTmr_3 := rAlm_EscTmr_3 + rTs_s;
        IF rAlm_EscTmr_3 >= 30.0 THEN bAlm_Escalated_3 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_3 := 0.0; bAlm_Escalated_3 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_3 := TRUE;
    IF NOT bAlm_ActHH_3 THEN bAlm_LatHH_3 := FALSE; END_IF;
    IF NOT bAlm_ActH_3 THEN bAlm_LatH_3 := FALSE; END_IF;
    IF NOT bAlm_ActL_3 THEN bAlm_LatL_3 := FALSE; END_IF;
    IF NOT bAlm_ActLL_3 THEN bAlm_LatLL_3 := FALSE; END_IF;
END_IF;

(* --- 5.4 ISA-18.2 Tag #4: X-Axis Eccentric Forging Moment [kN*m] --- *)
rAlm_PV_4 := rMoment_EccentricX_kNm;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_4 >= rAlm_HH_4 THEN
    rAlm_TmrHH_4 := rAlm_TmrHH_4 + rTs_s;
    IF rAlm_TmrHH_4 >= rAlm_Deb_4 THEN bAlm_ActHH_4 := TRUE; bAlm_LatHH_4 := TRUE; END_IF;
ELSIF rAlm_PV_4 <= (rAlm_HH_4 - rAlm_DB_4) THEN
    rAlm_TmrHH_4 := 0.0; bAlm_ActHH_4 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_4 >= rAlm_H_4 THEN
    rAlm_TmrH_4 := rAlm_TmrH_4 + rTs_s;
    IF rAlm_TmrH_4 >= rAlm_Deb_4 THEN bAlm_ActH_4 := TRUE; bAlm_LatH_4 := TRUE; END_IF;
ELSIF rAlm_PV_4 <= (rAlm_H_4 - rAlm_DB_4) THEN
    rAlm_TmrH_4 := 0.0; bAlm_ActH_4 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_4 <= rAlm_L_4 THEN
    rAlm_TmrL_4 := rAlm_TmrL_4 + rTs_s;
    IF rAlm_TmrL_4 >= rAlm_Deb_4 THEN bAlm_ActL_4 := TRUE; bAlm_LatL_4 := TRUE; END_IF;
ELSIF rAlm_PV_4 >= (rAlm_L_4 + rAlm_DB_4) THEN
    rAlm_TmrL_4 := 0.0; bAlm_ActL_4 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_4 <= rAlm_LL_4 THEN
    rAlm_TmrLL_4 := rAlm_TmrLL_4 + rTs_s;
    IF rAlm_TmrLL_4 >= rAlm_Deb_4 THEN bAlm_ActLL_4 := TRUE; bAlm_LatLL_4 := TRUE; END_IF;
ELSIF rAlm_PV_4 >= (rAlm_LL_4 + rAlm_DB_4) THEN
    rAlm_TmrLL_4 := 0.0; bAlm_ActLL_4 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_4 OR bAlm_ActH_4 OR bAlm_ActL_4 OR bAlm_ActLL_4 THEN
    IF NOT bAlm_Ack_4 THEN
        rAlm_EscTmr_4 := rAlm_EscTmr_4 + rTs_s;
        IF rAlm_EscTmr_4 >= 30.0 THEN bAlm_Escalated_4 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_4 := 0.0; bAlm_Escalated_4 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_4 := TRUE;
    IF NOT bAlm_ActHH_4 THEN bAlm_LatHH_4 := FALSE; END_IF;
    IF NOT bAlm_ActH_4 THEN bAlm_LatH_4 := FALSE; END_IF;
    IF NOT bAlm_ActL_4 THEN bAlm_LatL_4 := FALSE; END_IF;
    IF NOT bAlm_ActLL_4 THEN bAlm_LatLL_4 := FALSE; END_IF;
END_IF;

(* --- 5.5 ISA-18.2 Tag #5: Y-Axis Eccentric Forging Moment [kN*m] --- *)
rAlm_PV_5 := rMoment_EccentricY_kNm;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_5 >= rAlm_HH_5 THEN
    rAlm_TmrHH_5 := rAlm_TmrHH_5 + rTs_s;
    IF rAlm_TmrHH_5 >= rAlm_Deb_5 THEN bAlm_ActHH_5 := TRUE; bAlm_LatHH_5 := TRUE; END_IF;
ELSIF rAlm_PV_5 <= (rAlm_HH_5 - rAlm_DB_5) THEN
    rAlm_TmrHH_5 := 0.0; bAlm_ActHH_5 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_5 >= rAlm_H_5 THEN
    rAlm_TmrH_5 := rAlm_TmrH_5 + rTs_s;
    IF rAlm_TmrH_5 >= rAlm_Deb_5 THEN bAlm_ActH_5 := TRUE; bAlm_LatH_5 := TRUE; END_IF;
ELSIF rAlm_PV_5 <= (rAlm_H_5 - rAlm_DB_5) THEN
    rAlm_TmrH_5 := 0.0; bAlm_ActH_5 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_5 <= rAlm_L_5 THEN
    rAlm_TmrL_5 := rAlm_TmrL_5 + rTs_s;
    IF rAlm_TmrL_5 >= rAlm_Deb_5 THEN bAlm_ActL_5 := TRUE; bAlm_LatL_5 := TRUE; END_IF;
ELSIF rAlm_PV_5 >= (rAlm_L_5 + rAlm_DB_5) THEN
    rAlm_TmrL_5 := 0.0; bAlm_ActL_5 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_5 <= rAlm_LL_5 THEN
    rAlm_TmrLL_5 := rAlm_TmrLL_5 + rTs_s;
    IF rAlm_TmrLL_5 >= rAlm_Deb_5 THEN bAlm_ActLL_5 := TRUE; bAlm_LatLL_5 := TRUE; END_IF;
ELSIF rAlm_PV_5 >= (rAlm_LL_5 + rAlm_DB_5) THEN
    rAlm_TmrLL_5 := 0.0; bAlm_ActLL_5 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_5 OR bAlm_ActH_5 OR bAlm_ActL_5 OR bAlm_ActLL_5 THEN
    IF NOT bAlm_Ack_5 THEN
        rAlm_EscTmr_5 := rAlm_EscTmr_5 + rTs_s;
        IF rAlm_EscTmr_5 >= 30.0 THEN bAlm_Escalated_5 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_5 := 0.0; bAlm_Escalated_5 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_5 := TRUE;
    IF NOT bAlm_ActHH_5 THEN bAlm_LatHH_5 := FALSE; END_IF;
    IF NOT bAlm_ActH_5 THEN bAlm_LatH_5 := FALSE; END_IF;
    IF NOT bAlm_ActL_5 THEN bAlm_LatL_5 := FALSE; END_IF;
    IF NOT bAlm_ActLL_5 THEN bAlm_LatLL_5 := FALSE; END_IF;
END_IF;

(* --- 5.6 ISA-18.2 Tag #6: Total Effective Forging Force [kN] --- *)
rAlm_PV_6 := rForce_TotalPress_kN;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_6 >= rAlm_HH_6 THEN
    rAlm_TmrHH_6 := rAlm_TmrHH_6 + rTs_s;
    IF rAlm_TmrHH_6 >= rAlm_Deb_6 THEN bAlm_ActHH_6 := TRUE; bAlm_LatHH_6 := TRUE; END_IF;
ELSIF rAlm_PV_6 <= (rAlm_HH_6 - rAlm_DB_6) THEN
    rAlm_TmrHH_6 := 0.0; bAlm_ActHH_6 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_6 >= rAlm_H_6 THEN
    rAlm_TmrH_6 := rAlm_TmrH_6 + rTs_s;
    IF rAlm_TmrH_6 >= rAlm_Deb_6 THEN bAlm_ActH_6 := TRUE; bAlm_LatH_6 := TRUE; END_IF;
ELSIF rAlm_PV_6 <= (rAlm_H_6 - rAlm_DB_6) THEN
    rAlm_TmrH_6 := 0.0; bAlm_ActH_6 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_6 <= rAlm_L_6 THEN
    rAlm_TmrL_6 := rAlm_TmrL_6 + rTs_s;
    IF rAlm_TmrL_6 >= rAlm_Deb_6 THEN bAlm_ActL_6 := TRUE; bAlm_LatL_6 := TRUE; END_IF;
ELSIF rAlm_PV_6 >= (rAlm_L_6 + rAlm_DB_6) THEN
    rAlm_TmrL_6 := 0.0; bAlm_ActL_6 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_6 <= rAlm_LL_6 THEN
    rAlm_TmrLL_6 := rAlm_TmrLL_6 + rTs_s;
    IF rAlm_TmrLL_6 >= rAlm_Deb_6 THEN bAlm_ActLL_6 := TRUE; bAlm_LatLL_6 := TRUE; END_IF;
ELSIF rAlm_PV_6 >= (rAlm_LL_6 + rAlm_DB_6) THEN
    rAlm_TmrLL_6 := 0.0; bAlm_ActLL_6 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_6 OR bAlm_ActH_6 OR bAlm_ActL_6 OR bAlm_ActLL_6 THEN
    IF NOT bAlm_Ack_6 THEN
        rAlm_EscTmr_6 := rAlm_EscTmr_6 + rTs_s;
        IF rAlm_EscTmr_6 >= 30.0 THEN bAlm_Escalated_6 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_6 := 0.0; bAlm_Escalated_6 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_6 := TRUE;
    IF NOT bAlm_ActHH_6 THEN bAlm_LatHH_6 := FALSE; END_IF;
    IF NOT bAlm_ActH_6 THEN bAlm_LatH_6 := FALSE; END_IF;
    IF NOT bAlm_ActL_6 THEN bAlm_LatL_6 := FALSE; END_IF;
    IF NOT bAlm_ActLL_6 THEN bAlm_LatLL_6 := FALSE; END_IF;
END_IF;

(* --- 5.7 ISA-18.2 Tag #7: Billet Contact Two-Color Pyrometer [deg C] --- *)
rAlm_PV_7 := rTMR_BilletPyro_Voted_degC;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_7 >= rAlm_HH_7 THEN
    rAlm_TmrHH_7 := rAlm_TmrHH_7 + rTs_s;
    IF rAlm_TmrHH_7 >= rAlm_Deb_7 THEN bAlm_ActHH_7 := TRUE; bAlm_LatHH_7 := TRUE; END_IF;
ELSIF rAlm_PV_7 <= (rAlm_HH_7 - rAlm_DB_7) THEN
    rAlm_TmrHH_7 := 0.0; bAlm_ActHH_7 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_7 >= rAlm_H_7 THEN
    rAlm_TmrH_7 := rAlm_TmrH_7 + rTs_s;
    IF rAlm_TmrH_7 >= rAlm_Deb_7 THEN bAlm_ActH_7 := TRUE; bAlm_LatH_7 := TRUE; END_IF;
ELSIF rAlm_PV_7 <= (rAlm_H_7 - rAlm_DB_7) THEN
    rAlm_TmrH_7 := 0.0; bAlm_ActH_7 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_7 <= rAlm_L_7 THEN
    rAlm_TmrL_7 := rAlm_TmrL_7 + rTs_s;
    IF rAlm_TmrL_7 >= rAlm_Deb_7 THEN bAlm_ActL_7 := TRUE; bAlm_LatL_7 := TRUE; END_IF;
ELSIF rAlm_PV_7 >= (rAlm_L_7 + rAlm_DB_7) THEN
    rAlm_TmrL_7 := 0.0; bAlm_ActL_7 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_7 <= rAlm_LL_7 THEN
    rAlm_TmrLL_7 := rAlm_TmrLL_7 + rTs_s;
    IF rAlm_TmrLL_7 >= rAlm_Deb_7 THEN bAlm_ActLL_7 := TRUE; bAlm_LatLL_7 := TRUE; END_IF;
ELSIF rAlm_PV_7 >= (rAlm_LL_7 + rAlm_DB_7) THEN
    rAlm_TmrLL_7 := 0.0; bAlm_ActLL_7 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_7 OR bAlm_ActH_7 OR bAlm_ActL_7 OR bAlm_ActLL_7 THEN
    IF NOT bAlm_Ack_7 THEN
        rAlm_EscTmr_7 := rAlm_EscTmr_7 + rTs_s;
        IF rAlm_EscTmr_7 >= 30.0 THEN bAlm_Escalated_7 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_7 := 0.0; bAlm_Escalated_7 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_7 := TRUE;
    IF NOT bAlm_ActHH_7 THEN bAlm_LatHH_7 := FALSE; END_IF;
    IF NOT bAlm_ActH_7 THEN bAlm_LatH_7 := FALSE; END_IF;
    IF NOT bAlm_ActL_7 THEN bAlm_LatL_7 := FALSE; END_IF;
    IF NOT bAlm_ActLL_7 THEN bAlm_LatLL_7 := FALSE; END_IF;
END_IF;

(* --- 5.8 ISA-18.2 Tag #8: Upper H13 Die Cavity Mean Temp [deg C] --- *)
rAlm_PV_8 := rTemp_UpperDieMean_degC;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_8 >= rAlm_HH_8 THEN
    rAlm_TmrHH_8 := rAlm_TmrHH_8 + rTs_s;
    IF rAlm_TmrHH_8 >= rAlm_Deb_8 THEN bAlm_ActHH_8 := TRUE; bAlm_LatHH_8 := TRUE; END_IF;
ELSIF rAlm_PV_8 <= (rAlm_HH_8 - rAlm_DB_8) THEN
    rAlm_TmrHH_8 := 0.0; bAlm_ActHH_8 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_8 >= rAlm_H_8 THEN
    rAlm_TmrH_8 := rAlm_TmrH_8 + rTs_s;
    IF rAlm_TmrH_8 >= rAlm_Deb_8 THEN bAlm_ActH_8 := TRUE; bAlm_LatH_8 := TRUE; END_IF;
ELSIF rAlm_PV_8 <= (rAlm_H_8 - rAlm_DB_8) THEN
    rAlm_TmrH_8 := 0.0; bAlm_ActH_8 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_8 <= rAlm_L_8 THEN
    rAlm_TmrL_8 := rAlm_TmrL_8 + rTs_s;
    IF rAlm_TmrL_8 >= rAlm_Deb_8 THEN bAlm_ActL_8 := TRUE; bAlm_LatL_8 := TRUE; END_IF;
ELSIF rAlm_PV_8 >= (rAlm_L_8 + rAlm_DB_8) THEN
    rAlm_TmrL_8 := 0.0; bAlm_ActL_8 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_8 <= rAlm_LL_8 THEN
    rAlm_TmrLL_8 := rAlm_TmrLL_8 + rTs_s;
    IF rAlm_TmrLL_8 >= rAlm_Deb_8 THEN bAlm_ActLL_8 := TRUE; bAlm_LatLL_8 := TRUE; END_IF;
ELSIF rAlm_PV_8 >= (rAlm_LL_8 + rAlm_DB_8) THEN
    rAlm_TmrLL_8 := 0.0; bAlm_ActLL_8 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_8 OR bAlm_ActH_8 OR bAlm_ActL_8 OR bAlm_ActLL_8 THEN
    IF NOT bAlm_Ack_8 THEN
        rAlm_EscTmr_8 := rAlm_EscTmr_8 + rTs_s;
        IF rAlm_EscTmr_8 >= 30.0 THEN bAlm_Escalated_8 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_8 := 0.0; bAlm_Escalated_8 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_8 := TRUE;
    IF NOT bAlm_ActHH_8 THEN bAlm_LatHH_8 := FALSE; END_IF;
    IF NOT bAlm_ActH_8 THEN bAlm_LatH_8 := FALSE; END_IF;
    IF NOT bAlm_ActL_8 THEN bAlm_LatL_8 := FALSE; END_IF;
    IF NOT bAlm_ActLL_8 THEN bAlm_LatLL_8 := FALSE; END_IF;
END_IF;

(* --- 5.9 ISA-18.2 Tag #9: Lower H13 Die Cavity Mean Temp [deg C] --- *)
rAlm_PV_9 := rTemp_LowerDieMean_degC;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_9 >= rAlm_HH_9 THEN
    rAlm_TmrHH_9 := rAlm_TmrHH_9 + rTs_s;
    IF rAlm_TmrHH_9 >= rAlm_Deb_9 THEN bAlm_ActHH_9 := TRUE; bAlm_LatHH_9 := TRUE; END_IF;
ELSIF rAlm_PV_9 <= (rAlm_HH_9 - rAlm_DB_9) THEN
    rAlm_TmrHH_9 := 0.0; bAlm_ActHH_9 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_9 >= rAlm_H_9 THEN
    rAlm_TmrH_9 := rAlm_TmrH_9 + rTs_s;
    IF rAlm_TmrH_9 >= rAlm_Deb_9 THEN bAlm_ActH_9 := TRUE; bAlm_LatH_9 := TRUE; END_IF;
ELSIF rAlm_PV_9 <= (rAlm_H_9 - rAlm_DB_9) THEN
    rAlm_TmrH_9 := 0.0; bAlm_ActH_9 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_9 <= rAlm_L_9 THEN
    rAlm_TmrL_9 := rAlm_TmrL_9 + rTs_s;
    IF rAlm_TmrL_9 >= rAlm_Deb_9 THEN bAlm_ActL_9 := TRUE; bAlm_LatL_9 := TRUE; END_IF;
ELSIF rAlm_PV_9 >= (rAlm_L_9 + rAlm_DB_9) THEN
    rAlm_TmrL_9 := 0.0; bAlm_ActL_9 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_9 <= rAlm_LL_9 THEN
    rAlm_TmrLL_9 := rAlm_TmrLL_9 + rTs_s;
    IF rAlm_TmrLL_9 >= rAlm_Deb_9 THEN bAlm_ActLL_9 := TRUE; bAlm_LatLL_9 := TRUE; END_IF;
ELSIF rAlm_PV_9 >= (rAlm_LL_9 + rAlm_DB_9) THEN
    rAlm_TmrLL_9 := 0.0; bAlm_ActLL_9 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_9 OR bAlm_ActH_9 OR bAlm_ActL_9 OR bAlm_ActLL_9 THEN
    IF NOT bAlm_Ack_9 THEN
        rAlm_EscTmr_9 := rAlm_EscTmr_9 + rTs_s;
        IF rAlm_EscTmr_9 >= 30.0 THEN bAlm_Escalated_9 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_9 := 0.0; bAlm_Escalated_9 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_9 := TRUE;
    IF NOT bAlm_ActHH_9 THEN bAlm_LatHH_9 := FALSE; END_IF;
    IF NOT bAlm_ActH_9 THEN bAlm_LatH_9 := FALSE; END_IF;
    IF NOT bAlm_ActL_9 THEN bAlm_LatL_9 := FALSE; END_IF;
    IF NOT bAlm_ActLL_9 THEN bAlm_LatLL_9 := FALSE; END_IF;
END_IF;

(* --- 5.10 ISA-18.2 Tag #10: Hydraulic Reservoir Oil Temp [deg C] --- *)
rAlm_PV_10 := rTemp_HydOilTank_degC;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_10 >= rAlm_HH_10 THEN
    rAlm_TmrHH_10 := rAlm_TmrHH_10 + rTs_s;
    IF rAlm_TmrHH_10 >= rAlm_Deb_10 THEN bAlm_ActHH_10 := TRUE; bAlm_LatHH_10 := TRUE; END_IF;
ELSIF rAlm_PV_10 <= (rAlm_HH_10 - rAlm_DB_10) THEN
    rAlm_TmrHH_10 := 0.0; bAlm_ActHH_10 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_10 >= rAlm_H_10 THEN
    rAlm_TmrH_10 := rAlm_TmrH_10 + rTs_s;
    IF rAlm_TmrH_10 >= rAlm_Deb_10 THEN bAlm_ActH_10 := TRUE; bAlm_LatH_10 := TRUE; END_IF;
ELSIF rAlm_PV_10 <= (rAlm_H_10 - rAlm_DB_10) THEN
    rAlm_TmrH_10 := 0.0; bAlm_ActH_10 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_10 <= rAlm_L_10 THEN
    rAlm_TmrL_10 := rAlm_TmrL_10 + rTs_s;
    IF rAlm_TmrL_10 >= rAlm_Deb_10 THEN bAlm_ActL_10 := TRUE; bAlm_LatL_10 := TRUE; END_IF;
ELSIF rAlm_PV_10 >= (rAlm_L_10 + rAlm_DB_10) THEN
    rAlm_TmrL_10 := 0.0; bAlm_ActL_10 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_10 <= rAlm_LL_10 THEN
    rAlm_TmrLL_10 := rAlm_TmrLL_10 + rTs_s;
    IF rAlm_TmrLL_10 >= rAlm_Deb_10 THEN bAlm_ActLL_10 := TRUE; bAlm_LatLL_10 := TRUE; END_IF;
ELSIF rAlm_PV_10 >= (rAlm_LL_10 + rAlm_DB_10) THEN
    rAlm_TmrLL_10 := 0.0; bAlm_ActLL_10 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_10 OR bAlm_ActH_10 OR bAlm_ActL_10 OR bAlm_ActLL_10 THEN
    IF NOT bAlm_Ack_10 THEN
        rAlm_EscTmr_10 := rAlm_EscTmr_10 + rTs_s;
        IF rAlm_EscTmr_10 >= 30.0 THEN bAlm_Escalated_10 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_10 := 0.0; bAlm_Escalated_10 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_10 := TRUE;
    IF NOT bAlm_ActHH_10 THEN bAlm_LatHH_10 := FALSE; END_IF;
    IF NOT bAlm_ActH_10 THEN bAlm_LatH_10 := FALSE; END_IF;
    IF NOT bAlm_ActL_10 THEN bAlm_LatL_10 := FALSE; END_IF;
    IF NOT bAlm_ActLL_10 THEN bAlm_LatLL_10 := FALSE; END_IF;
END_IF;

(* --- 5.11 ISA-18.2 Tag #11: Overhead Pre-Fill Surge Tank Level [%] --- *)
rAlm_PV_11 := rLevel_PreFillTank_pct;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_11 >= rAlm_HH_11 THEN
    rAlm_TmrHH_11 := rAlm_TmrHH_11 + rTs_s;
    IF rAlm_TmrHH_11 >= rAlm_Deb_11 THEN bAlm_ActHH_11 := TRUE; bAlm_LatHH_11 := TRUE; END_IF;
ELSIF rAlm_PV_11 <= (rAlm_HH_11 - rAlm_DB_11) THEN
    rAlm_TmrHH_11 := 0.0; bAlm_ActHH_11 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_11 >= rAlm_H_11 THEN
    rAlm_TmrH_11 := rAlm_TmrH_11 + rTs_s;
    IF rAlm_TmrH_11 >= rAlm_Deb_11 THEN bAlm_ActH_11 := TRUE; bAlm_LatH_11 := TRUE; END_IF;
ELSIF rAlm_PV_11 <= (rAlm_H_11 - rAlm_DB_11) THEN
    rAlm_TmrH_11 := 0.0; bAlm_ActH_11 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_11 <= rAlm_L_11 THEN
    rAlm_TmrL_11 := rAlm_TmrL_11 + rTs_s;
    IF rAlm_TmrL_11 >= rAlm_Deb_11 THEN bAlm_ActL_11 := TRUE; bAlm_LatL_11 := TRUE; END_IF;
ELSIF rAlm_PV_11 >= (rAlm_L_11 + rAlm_DB_11) THEN
    rAlm_TmrL_11 := 0.0; bAlm_ActL_11 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_11 <= rAlm_LL_11 THEN
    rAlm_TmrLL_11 := rAlm_TmrLL_11 + rTs_s;
    IF rAlm_TmrLL_11 >= rAlm_Deb_11 THEN bAlm_ActLL_11 := TRUE; bAlm_LatLL_11 := TRUE; END_IF;
ELSIF rAlm_PV_11 >= (rAlm_LL_11 + rAlm_DB_11) THEN
    rAlm_TmrLL_11 := 0.0; bAlm_ActLL_11 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_11 OR bAlm_ActH_11 OR bAlm_ActL_11 OR bAlm_ActLL_11 THEN
    IF NOT bAlm_Ack_11 THEN
        rAlm_EscTmr_11 := rAlm_EscTmr_11 + rTs_s;
        IF rAlm_EscTmr_11 >= 30.0 THEN bAlm_Escalated_11 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_11 := 0.0; bAlm_Escalated_11 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_11 := TRUE;
    IF NOT bAlm_ActHH_11 THEN bAlm_LatHH_11 := FALSE; END_IF;
    IF NOT bAlm_ActH_11 THEN bAlm_LatH_11 := FALSE; END_IF;
    IF NOT bAlm_ActL_11 THEN bAlm_LatL_11 := FALSE; END_IF;
    IF NOT bAlm_ActLL_11 THEN bAlm_LatLL_11 := FALSE; END_IF;
END_IF;

(* --- 5.12 ISA-18.2 Tag #12: Accumulator N2 Precharge Pressure [bar] --- *)
rAlm_PV_12 := rPress_AccumN2_Precharge_bar;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_12 >= rAlm_HH_12 THEN
    rAlm_TmrHH_12 := rAlm_TmrHH_12 + rTs_s;
    IF rAlm_TmrHH_12 >= rAlm_Deb_12 THEN bAlm_ActHH_12 := TRUE; bAlm_LatHH_12 := TRUE; END_IF;
ELSIF rAlm_PV_12 <= (rAlm_HH_12 - rAlm_DB_12) THEN
    rAlm_TmrHH_12 := 0.0; bAlm_ActHH_12 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_12 >= rAlm_H_12 THEN
    rAlm_TmrH_12 := rAlm_TmrH_12 + rTs_s;
    IF rAlm_TmrH_12 >= rAlm_Deb_12 THEN bAlm_ActH_12 := TRUE; bAlm_LatH_12 := TRUE; END_IF;
ELSIF rAlm_PV_12 <= (rAlm_H_12 - rAlm_DB_12) THEN
    rAlm_TmrH_12 := 0.0; bAlm_ActH_12 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_12 <= rAlm_L_12 THEN
    rAlm_TmrL_12 := rAlm_TmrL_12 + rTs_s;
    IF rAlm_TmrL_12 >= rAlm_Deb_12 THEN bAlm_ActL_12 := TRUE; bAlm_LatL_12 := TRUE; END_IF;
ELSIF rAlm_PV_12 >= (rAlm_L_12 + rAlm_DB_12) THEN
    rAlm_TmrL_12 := 0.0; bAlm_ActL_12 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_12 <= rAlm_LL_12 THEN
    rAlm_TmrLL_12 := rAlm_TmrLL_12 + rTs_s;
    IF rAlm_TmrLL_12 >= rAlm_Deb_12 THEN bAlm_ActLL_12 := TRUE; bAlm_LatLL_12 := TRUE; END_IF;
ELSIF rAlm_PV_12 >= (rAlm_LL_12 + rAlm_DB_12) THEN
    rAlm_TmrLL_12 := 0.0; bAlm_ActLL_12 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_12 OR bAlm_ActH_12 OR bAlm_ActL_12 OR bAlm_ActLL_12 THEN
    IF NOT bAlm_Ack_12 THEN
        rAlm_EscTmr_12 := rAlm_EscTmr_12 + rTs_s;
        IF rAlm_EscTmr_12 >= 30.0 THEN bAlm_Escalated_12 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_12 := 0.0; bAlm_Escalated_12 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_12 := TRUE;
    IF NOT bAlm_ActHH_12 THEN bAlm_LatHH_12 := FALSE; END_IF;
    IF NOT bAlm_ActH_12 THEN bAlm_LatH_12 := FALSE; END_IF;
    IF NOT bAlm_ActL_12 THEN bAlm_LatL_12 := FALSE; END_IF;
    IF NOT bAlm_ActLL_12 THEN bAlm_LatLL_12 := FALSE; END_IF;
END_IF;

(* --- 5.13 ISA-18.2 Tag #13: ISO 4406 Fluid Cleanliness Code [-] --- *)
rAlm_PV_13 := rISO_OilCleanliness_Code;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_13 >= rAlm_HH_13 THEN
    rAlm_TmrHH_13 := rAlm_TmrHH_13 + rTs_s;
    IF rAlm_TmrHH_13 >= rAlm_Deb_13 THEN bAlm_ActHH_13 := TRUE; bAlm_LatHH_13 := TRUE; END_IF;
ELSIF rAlm_PV_13 <= (rAlm_HH_13 - rAlm_DB_13) THEN
    rAlm_TmrHH_13 := 0.0; bAlm_ActHH_13 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_13 >= rAlm_H_13 THEN
    rAlm_TmrH_13 := rAlm_TmrH_13 + rTs_s;
    IF rAlm_TmrH_13 >= rAlm_Deb_13 THEN bAlm_ActH_13 := TRUE; bAlm_LatH_13 := TRUE; END_IF;
ELSIF rAlm_PV_13 <= (rAlm_H_13 - rAlm_DB_13) THEN
    rAlm_TmrH_13 := 0.0; bAlm_ActH_13 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_13 <= rAlm_L_13 THEN
    rAlm_TmrL_13 := rAlm_TmrL_13 + rTs_s;
    IF rAlm_TmrL_13 >= rAlm_Deb_13 THEN bAlm_ActL_13 := TRUE; bAlm_LatL_13 := TRUE; END_IF;
ELSIF rAlm_PV_13 >= (rAlm_L_13 + rAlm_DB_13) THEN
    rAlm_TmrL_13 := 0.0; bAlm_ActL_13 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_13 <= rAlm_LL_13 THEN
    rAlm_TmrLL_13 := rAlm_TmrLL_13 + rTs_s;
    IF rAlm_TmrLL_13 >= rAlm_Deb_13 THEN bAlm_ActLL_13 := TRUE; bAlm_LatLL_13 := TRUE; END_IF;
ELSIF rAlm_PV_13 >= (rAlm_LL_13 + rAlm_DB_13) THEN
    rAlm_TmrLL_13 := 0.0; bAlm_ActLL_13 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_13 OR bAlm_ActH_13 OR bAlm_ActL_13 OR bAlm_ActLL_13 THEN
    IF NOT bAlm_Ack_13 THEN
        rAlm_EscTmr_13 := rAlm_EscTmr_13 + rTs_s;
        IF rAlm_EscTmr_13 >= 30.0 THEN bAlm_Escalated_13 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_13 := 0.0; bAlm_Escalated_13 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_13 := TRUE;
    IF NOT bAlm_ActHH_13 THEN bAlm_LatHH_13 := FALSE; END_IF;
    IF NOT bAlm_ActH_13 THEN bAlm_LatH_13 := FALSE; END_IF;
    IF NOT bAlm_ActL_13 THEN bAlm_LatL_13 := FALSE; END_IF;
    IF NOT bAlm_ActLL_13 THEN bAlm_LatLL_13 := FALSE; END_IF;
END_IF;

(* --- 5.14 ISA-18.2 Tag #14: FL Cartridge Servo Spool Error [%] --- *)
rAlm_PV_14 := rCmd_ServoFL_pct - rSpoolFB_ServoFL_pct;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_14 >= rAlm_HH_14 THEN
    rAlm_TmrHH_14 := rAlm_TmrHH_14 + rTs_s;
    IF rAlm_TmrHH_14 >= rAlm_Deb_14 THEN bAlm_ActHH_14 := TRUE; bAlm_LatHH_14 := TRUE; END_IF;
ELSIF rAlm_PV_14 <= (rAlm_HH_14 - rAlm_DB_14) THEN
    rAlm_TmrHH_14 := 0.0; bAlm_ActHH_14 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_14 >= rAlm_H_14 THEN
    rAlm_TmrH_14 := rAlm_TmrH_14 + rTs_s;
    IF rAlm_TmrH_14 >= rAlm_Deb_14 THEN bAlm_ActH_14 := TRUE; bAlm_LatH_14 := TRUE; END_IF;
ELSIF rAlm_PV_14 <= (rAlm_H_14 - rAlm_DB_14) THEN
    rAlm_TmrH_14 := 0.0; bAlm_ActH_14 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_14 <= rAlm_L_14 THEN
    rAlm_TmrL_14 := rAlm_TmrL_14 + rTs_s;
    IF rAlm_TmrL_14 >= rAlm_Deb_14 THEN bAlm_ActL_14 := TRUE; bAlm_LatL_14 := TRUE; END_IF;
ELSIF rAlm_PV_14 >= (rAlm_L_14 + rAlm_DB_14) THEN
    rAlm_TmrL_14 := 0.0; bAlm_ActL_14 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_14 <= rAlm_LL_14 THEN
    rAlm_TmrLL_14 := rAlm_TmrLL_14 + rTs_s;
    IF rAlm_TmrLL_14 >= rAlm_Deb_14 THEN bAlm_ActLL_14 := TRUE; bAlm_LatLL_14 := TRUE; END_IF;
ELSIF rAlm_PV_14 >= (rAlm_LL_14 + rAlm_DB_14) THEN
    rAlm_TmrLL_14 := 0.0; bAlm_ActLL_14 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_14 OR bAlm_ActH_14 OR bAlm_ActL_14 OR bAlm_ActLL_14 THEN
    IF NOT bAlm_Ack_14 THEN
        rAlm_EscTmr_14 := rAlm_EscTmr_14 + rTs_s;
        IF rAlm_EscTmr_14 >= 30.0 THEN bAlm_Escalated_14 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_14 := 0.0; bAlm_Escalated_14 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_14 := TRUE;
    IF NOT bAlm_ActHH_14 THEN bAlm_LatHH_14 := FALSE; END_IF;
    IF NOT bAlm_ActH_14 THEN bAlm_LatH_14 := FALSE; END_IF;
    IF NOT bAlm_ActL_14 THEN bAlm_LatL_14 := FALSE; END_IF;
    IF NOT bAlm_ActLL_14 THEN bAlm_LatLL_14 := FALSE; END_IF;
END_IF;

(* --- 5.15 ISA-18.2 Tag #15: FR Cartridge Servo Spool Error [%] --- *)
rAlm_PV_15 := rCmd_ServoFR_pct - rSpoolFB_ServoFR_pct;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_15 >= rAlm_HH_15 THEN
    rAlm_TmrHH_15 := rAlm_TmrHH_15 + rTs_s;
    IF rAlm_TmrHH_15 >= rAlm_Deb_15 THEN bAlm_ActHH_15 := TRUE; bAlm_LatHH_15 := TRUE; END_IF;
ELSIF rAlm_PV_15 <= (rAlm_HH_15 - rAlm_DB_15) THEN
    rAlm_TmrHH_15 := 0.0; bAlm_ActHH_15 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_15 >= rAlm_H_15 THEN
    rAlm_TmrH_15 := rAlm_TmrH_15 + rTs_s;
    IF rAlm_TmrH_15 >= rAlm_Deb_15 THEN bAlm_ActH_15 := TRUE; bAlm_LatH_15 := TRUE; END_IF;
ELSIF rAlm_PV_15 <= (rAlm_H_15 - rAlm_DB_15) THEN
    rAlm_TmrH_15 := 0.0; bAlm_ActH_15 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_15 <= rAlm_L_15 THEN
    rAlm_TmrL_15 := rAlm_TmrL_15 + rTs_s;
    IF rAlm_TmrL_15 >= rAlm_Deb_15 THEN bAlm_ActL_15 := TRUE; bAlm_LatL_15 := TRUE; END_IF;
ELSIF rAlm_PV_15 >= (rAlm_L_15 + rAlm_DB_15) THEN
    rAlm_TmrL_15 := 0.0; bAlm_ActL_15 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_15 <= rAlm_LL_15 THEN
    rAlm_TmrLL_15 := rAlm_TmrLL_15 + rTs_s;
    IF rAlm_TmrLL_15 >= rAlm_Deb_15 THEN bAlm_ActLL_15 := TRUE; bAlm_LatLL_15 := TRUE; END_IF;
ELSIF rAlm_PV_15 >= (rAlm_LL_15 + rAlm_DB_15) THEN
    rAlm_TmrLL_15 := 0.0; bAlm_ActLL_15 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_15 OR bAlm_ActH_15 OR bAlm_ActL_15 OR bAlm_ActLL_15 THEN
    IF NOT bAlm_Ack_15 THEN
        rAlm_EscTmr_15 := rAlm_EscTmr_15 + rTs_s;
        IF rAlm_EscTmr_15 >= 30.0 THEN bAlm_Escalated_15 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_15 := 0.0; bAlm_Escalated_15 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_15 := TRUE;
    IF NOT bAlm_ActHH_15 THEN bAlm_LatHH_15 := FALSE; END_IF;
    IF NOT bAlm_ActH_15 THEN bAlm_LatH_15 := FALSE; END_IF;
    IF NOT bAlm_ActL_15 THEN bAlm_LatL_15 := FALSE; END_IF;
    IF NOT bAlm_ActLL_15 THEN bAlm_LatLL_15 := FALSE; END_IF;
END_IF;

(* --- 5.16 ISA-18.2 Tag #16: RL Cartridge Servo Spool Error [%] --- *)
rAlm_PV_16 := rCmd_ServoRL_pct - rSpoolFB_ServoRL_pct;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_16 >= rAlm_HH_16 THEN
    rAlm_TmrHH_16 := rAlm_TmrHH_16 + rTs_s;
    IF rAlm_TmrHH_16 >= rAlm_Deb_16 THEN bAlm_ActHH_16 := TRUE; bAlm_LatHH_16 := TRUE; END_IF;
ELSIF rAlm_PV_16 <= (rAlm_HH_16 - rAlm_DB_16) THEN
    rAlm_TmrHH_16 := 0.0; bAlm_ActHH_16 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_16 >= rAlm_H_16 THEN
    rAlm_TmrH_16 := rAlm_TmrH_16 + rTs_s;
    IF rAlm_TmrH_16 >= rAlm_Deb_16 THEN bAlm_ActH_16 := TRUE; bAlm_LatH_16 := TRUE; END_IF;
ELSIF rAlm_PV_16 <= (rAlm_H_16 - rAlm_DB_16) THEN
    rAlm_TmrH_16 := 0.0; bAlm_ActH_16 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_16 <= rAlm_L_16 THEN
    rAlm_TmrL_16 := rAlm_TmrL_16 + rTs_s;
    IF rAlm_TmrL_16 >= rAlm_Deb_16 THEN bAlm_ActL_16 := TRUE; bAlm_LatL_16 := TRUE; END_IF;
ELSIF rAlm_PV_16 >= (rAlm_L_16 + rAlm_DB_16) THEN
    rAlm_TmrL_16 := 0.0; bAlm_ActL_16 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_16 <= rAlm_LL_16 THEN
    rAlm_TmrLL_16 := rAlm_TmrLL_16 + rTs_s;
    IF rAlm_TmrLL_16 >= rAlm_Deb_16 THEN bAlm_ActLL_16 := TRUE; bAlm_LatLL_16 := TRUE; END_IF;
ELSIF rAlm_PV_16 >= (rAlm_LL_16 + rAlm_DB_16) THEN
    rAlm_TmrLL_16 := 0.0; bAlm_ActLL_16 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_16 OR bAlm_ActH_16 OR bAlm_ActL_16 OR bAlm_ActLL_16 THEN
    IF NOT bAlm_Ack_16 THEN
        rAlm_EscTmr_16 := rAlm_EscTmr_16 + rTs_s;
        IF rAlm_EscTmr_16 >= 30.0 THEN bAlm_Escalated_16 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_16 := 0.0; bAlm_Escalated_16 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_16 := TRUE;
    IF NOT bAlm_ActHH_16 THEN bAlm_LatHH_16 := FALSE; END_IF;
    IF NOT bAlm_ActH_16 THEN bAlm_LatH_16 := FALSE; END_IF;
    IF NOT bAlm_ActL_16 THEN bAlm_LatL_16 := FALSE; END_IF;
    IF NOT bAlm_ActLL_16 THEN bAlm_LatLL_16 := FALSE; END_IF;
END_IF;

(* --- 5.17 ISA-18.2 Tag #17: RR Cartridge Servo Spool Error [%] --- *)
rAlm_PV_17 := rCmd_ServoRR_pct - rSpoolFB_ServoRR_pct;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_17 >= rAlm_HH_17 THEN
    rAlm_TmrHH_17 := rAlm_TmrHH_17 + rTs_s;
    IF rAlm_TmrHH_17 >= rAlm_Deb_17 THEN bAlm_ActHH_17 := TRUE; bAlm_LatHH_17 := TRUE; END_IF;
ELSIF rAlm_PV_17 <= (rAlm_HH_17 - rAlm_DB_17) THEN
    rAlm_TmrHH_17 := 0.0; bAlm_ActHH_17 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_17 >= rAlm_H_17 THEN
    rAlm_TmrH_17 := rAlm_TmrH_17 + rTs_s;
    IF rAlm_TmrH_17 >= rAlm_Deb_17 THEN bAlm_ActH_17 := TRUE; bAlm_LatH_17 := TRUE; END_IF;
ELSIF rAlm_PV_17 <= (rAlm_H_17 - rAlm_DB_17) THEN
    rAlm_TmrH_17 := 0.0; bAlm_ActH_17 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_17 <= rAlm_L_17 THEN
    rAlm_TmrL_17 := rAlm_TmrL_17 + rTs_s;
    IF rAlm_TmrL_17 >= rAlm_Deb_17 THEN bAlm_ActL_17 := TRUE; bAlm_LatL_17 := TRUE; END_IF;
ELSIF rAlm_PV_17 >= (rAlm_L_17 + rAlm_DB_17) THEN
    rAlm_TmrL_17 := 0.0; bAlm_ActL_17 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_17 <= rAlm_LL_17 THEN
    rAlm_TmrLL_17 := rAlm_TmrLL_17 + rTs_s;
    IF rAlm_TmrLL_17 >= rAlm_Deb_17 THEN bAlm_ActLL_17 := TRUE; bAlm_LatLL_17 := TRUE; END_IF;
ELSIF rAlm_PV_17 >= (rAlm_LL_17 + rAlm_DB_17) THEN
    rAlm_TmrLL_17 := 0.0; bAlm_ActLL_17 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_17 OR bAlm_ActH_17 OR bAlm_ActL_17 OR bAlm_ActLL_17 THEN
    IF NOT bAlm_Ack_17 THEN
        rAlm_EscTmr_17 := rAlm_EscTmr_17 + rTs_s;
        IF rAlm_EscTmr_17 >= 30.0 THEN bAlm_Escalated_17 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_17 := 0.0; bAlm_Escalated_17 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_17 := TRUE;
    IF NOT bAlm_ActHH_17 THEN bAlm_LatHH_17 := FALSE; END_IF;
    IF NOT bAlm_ActH_17 THEN bAlm_LatH_17 := FALSE; END_IF;
    IF NOT bAlm_ActL_17 THEN bAlm_LatL_17 := FALSE; END_IF;
    IF NOT bAlm_ActLL_17 THEN bAlm_LatLL_17 := FALSE; END_IF;
END_IF;

(* --- 5.18 ISA-18.2 Tag #18: FL Leveling Cylinder Bore Pressure [bar] --- *)
rAlm_PV_18 := rPress_LevelFL_Bore_bar;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_18 >= rAlm_HH_18 THEN
    rAlm_TmrHH_18 := rAlm_TmrHH_18 + rTs_s;
    IF rAlm_TmrHH_18 >= rAlm_Deb_18 THEN bAlm_ActHH_18 := TRUE; bAlm_LatHH_18 := TRUE; END_IF;
ELSIF rAlm_PV_18 <= (rAlm_HH_18 - rAlm_DB_18) THEN
    rAlm_TmrHH_18 := 0.0; bAlm_ActHH_18 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_18 >= rAlm_H_18 THEN
    rAlm_TmrH_18 := rAlm_TmrH_18 + rTs_s;
    IF rAlm_TmrH_18 >= rAlm_Deb_18 THEN bAlm_ActH_18 := TRUE; bAlm_LatH_18 := TRUE; END_IF;
ELSIF rAlm_PV_18 <= (rAlm_H_18 - rAlm_DB_18) THEN
    rAlm_TmrH_18 := 0.0; bAlm_ActH_18 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_18 <= rAlm_L_18 THEN
    rAlm_TmrL_18 := rAlm_TmrL_18 + rTs_s;
    IF rAlm_TmrL_18 >= rAlm_Deb_18 THEN bAlm_ActL_18 := TRUE; bAlm_LatL_18 := TRUE; END_IF;
ELSIF rAlm_PV_18 >= (rAlm_L_18 + rAlm_DB_18) THEN
    rAlm_TmrL_18 := 0.0; bAlm_ActL_18 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_18 <= rAlm_LL_18 THEN
    rAlm_TmrLL_18 := rAlm_TmrLL_18 + rTs_s;
    IF rAlm_TmrLL_18 >= rAlm_Deb_18 THEN bAlm_ActLL_18 := TRUE; bAlm_LatLL_18 := TRUE; END_IF;
ELSIF rAlm_PV_18 >= (rAlm_LL_18 + rAlm_DB_18) THEN
    rAlm_TmrLL_18 := 0.0; bAlm_ActLL_18 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_18 OR bAlm_ActH_18 OR bAlm_ActL_18 OR bAlm_ActLL_18 THEN
    IF NOT bAlm_Ack_18 THEN
        rAlm_EscTmr_18 := rAlm_EscTmr_18 + rTs_s;
        IF rAlm_EscTmr_18 >= 30.0 THEN bAlm_Escalated_18 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_18 := 0.0; bAlm_Escalated_18 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_18 := TRUE;
    IF NOT bAlm_ActHH_18 THEN bAlm_LatHH_18 := FALSE; END_IF;
    IF NOT bAlm_ActH_18 THEN bAlm_LatH_18 := FALSE; END_IF;
    IF NOT bAlm_ActL_18 THEN bAlm_LatL_18 := FALSE; END_IF;
    IF NOT bAlm_ActLL_18 THEN bAlm_LatLL_18 := FALSE; END_IF;
END_IF;

(* --- 5.19 ISA-18.2 Tag #19: FR Leveling Cylinder Bore Pressure [bar] --- *)
rAlm_PV_19 := rPress_LevelFR_Bore_bar;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_19 >= rAlm_HH_19 THEN
    rAlm_TmrHH_19 := rAlm_TmrHH_19 + rTs_s;
    IF rAlm_TmrHH_19 >= rAlm_Deb_19 THEN bAlm_ActHH_19 := TRUE; bAlm_LatHH_19 := TRUE; END_IF;
ELSIF rAlm_PV_19 <= (rAlm_HH_19 - rAlm_DB_19) THEN
    rAlm_TmrHH_19 := 0.0; bAlm_ActHH_19 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_19 >= rAlm_H_19 THEN
    rAlm_TmrH_19 := rAlm_TmrH_19 + rTs_s;
    IF rAlm_TmrH_19 >= rAlm_Deb_19 THEN bAlm_ActH_19 := TRUE; bAlm_LatH_19 := TRUE; END_IF;
ELSIF rAlm_PV_19 <= (rAlm_H_19 - rAlm_DB_19) THEN
    rAlm_TmrH_19 := 0.0; bAlm_ActH_19 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_19 <= rAlm_L_19 THEN
    rAlm_TmrL_19 := rAlm_TmrL_19 + rTs_s;
    IF rAlm_TmrL_19 >= rAlm_Deb_19 THEN bAlm_ActL_19 := TRUE; bAlm_LatL_19 := TRUE; END_IF;
ELSIF rAlm_PV_19 >= (rAlm_L_19 + rAlm_DB_19) THEN
    rAlm_TmrL_19 := 0.0; bAlm_ActL_19 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_19 <= rAlm_LL_19 THEN
    rAlm_TmrLL_19 := rAlm_TmrLL_19 + rTs_s;
    IF rAlm_TmrLL_19 >= rAlm_Deb_19 THEN bAlm_ActLL_19 := TRUE; bAlm_LatLL_19 := TRUE; END_IF;
ELSIF rAlm_PV_19 >= (rAlm_LL_19 + rAlm_DB_19) THEN
    rAlm_TmrLL_19 := 0.0; bAlm_ActLL_19 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_19 OR bAlm_ActH_19 OR bAlm_ActL_19 OR bAlm_ActLL_19 THEN
    IF NOT bAlm_Ack_19 THEN
        rAlm_EscTmr_19 := rAlm_EscTmr_19 + rTs_s;
        IF rAlm_EscTmr_19 >= 30.0 THEN bAlm_Escalated_19 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_19 := 0.0; bAlm_Escalated_19 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_19 := TRUE;
    IF NOT bAlm_ActHH_19 THEN bAlm_LatHH_19 := FALSE; END_IF;
    IF NOT bAlm_ActH_19 THEN bAlm_LatH_19 := FALSE; END_IF;
    IF NOT bAlm_ActL_19 THEN bAlm_LatL_19 := FALSE; END_IF;
    IF NOT bAlm_ActLL_19 THEN bAlm_LatLL_19 := FALSE; END_IF;
END_IF;

(* --- 5.20 ISA-18.2 Tag #20: RL Leveling Cylinder Bore Pressure [bar] --- *)
rAlm_PV_20 := rPress_LevelRL_Bore_bar;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_20 >= rAlm_HH_20 THEN
    rAlm_TmrHH_20 := rAlm_TmrHH_20 + rTs_s;
    IF rAlm_TmrHH_20 >= rAlm_Deb_20 THEN bAlm_ActHH_20 := TRUE; bAlm_LatHH_20 := TRUE; END_IF;
ELSIF rAlm_PV_20 <= (rAlm_HH_20 - rAlm_DB_20) THEN
    rAlm_TmrHH_20 := 0.0; bAlm_ActHH_20 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_20 >= rAlm_H_20 THEN
    rAlm_TmrH_20 := rAlm_TmrH_20 + rTs_s;
    IF rAlm_TmrH_20 >= rAlm_Deb_20 THEN bAlm_ActH_20 := TRUE; bAlm_LatH_20 := TRUE; END_IF;
ELSIF rAlm_PV_20 <= (rAlm_H_20 - rAlm_DB_20) THEN
    rAlm_TmrH_20 := 0.0; bAlm_ActH_20 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_20 <= rAlm_L_20 THEN
    rAlm_TmrL_20 := rAlm_TmrL_20 + rTs_s;
    IF rAlm_TmrL_20 >= rAlm_Deb_20 THEN bAlm_ActL_20 := TRUE; bAlm_LatL_20 := TRUE; END_IF;
ELSIF rAlm_PV_20 >= (rAlm_L_20 + rAlm_DB_20) THEN
    rAlm_TmrL_20 := 0.0; bAlm_ActL_20 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_20 <= rAlm_LL_20 THEN
    rAlm_TmrLL_20 := rAlm_TmrLL_20 + rTs_s;
    IF rAlm_TmrLL_20 >= rAlm_Deb_20 THEN bAlm_ActLL_20 := TRUE; bAlm_LatLL_20 := TRUE; END_IF;
ELSIF rAlm_PV_20 >= (rAlm_LL_20 + rAlm_DB_20) THEN
    rAlm_TmrLL_20 := 0.0; bAlm_ActLL_20 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_20 OR bAlm_ActH_20 OR bAlm_ActL_20 OR bAlm_ActLL_20 THEN
    IF NOT bAlm_Ack_20 THEN
        rAlm_EscTmr_20 := rAlm_EscTmr_20 + rTs_s;
        IF rAlm_EscTmr_20 >= 30.0 THEN bAlm_Escalated_20 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_20 := 0.0; bAlm_Escalated_20 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_20 := TRUE;
    IF NOT bAlm_ActHH_20 THEN bAlm_LatHH_20 := FALSE; END_IF;
    IF NOT bAlm_ActH_20 THEN bAlm_LatH_20 := FALSE; END_IF;
    IF NOT bAlm_ActL_20 THEN bAlm_LatL_20 := FALSE; END_IF;
    IF NOT bAlm_ActLL_20 THEN bAlm_LatLL_20 := FALSE; END_IF;
END_IF;

(* --- 5.21 ISA-18.2 Tag #21: RR Leveling Cylinder Bore Pressure [bar] --- *)
rAlm_PV_21 := rPress_LevelRR_Bore_bar;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_21 >= rAlm_HH_21 THEN
    rAlm_TmrHH_21 := rAlm_TmrHH_21 + rTs_s;
    IF rAlm_TmrHH_21 >= rAlm_Deb_21 THEN bAlm_ActHH_21 := TRUE; bAlm_LatHH_21 := TRUE; END_IF;
ELSIF rAlm_PV_21 <= (rAlm_HH_21 - rAlm_DB_21) THEN
    rAlm_TmrHH_21 := 0.0; bAlm_ActHH_21 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_21 >= rAlm_H_21 THEN
    rAlm_TmrH_21 := rAlm_TmrH_21 + rTs_s;
    IF rAlm_TmrH_21 >= rAlm_Deb_21 THEN bAlm_ActH_21 := TRUE; bAlm_LatH_21 := TRUE; END_IF;
ELSIF rAlm_PV_21 <= (rAlm_H_21 - rAlm_DB_21) THEN
    rAlm_TmrH_21 := 0.0; bAlm_ActH_21 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_21 <= rAlm_L_21 THEN
    rAlm_TmrL_21 := rAlm_TmrL_21 + rTs_s;
    IF rAlm_TmrL_21 >= rAlm_Deb_21 THEN bAlm_ActL_21 := TRUE; bAlm_LatL_21 := TRUE; END_IF;
ELSIF rAlm_PV_21 >= (rAlm_L_21 + rAlm_DB_21) THEN
    rAlm_TmrL_21 := 0.0; bAlm_ActL_21 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_21 <= rAlm_LL_21 THEN
    rAlm_TmrLL_21 := rAlm_TmrLL_21 + rTs_s;
    IF rAlm_TmrLL_21 >= rAlm_Deb_21 THEN bAlm_ActLL_21 := TRUE; bAlm_LatLL_21 := TRUE; END_IF;
ELSIF rAlm_PV_21 >= (rAlm_LL_21 + rAlm_DB_21) THEN
    rAlm_TmrLL_21 := 0.0; bAlm_ActLL_21 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_21 OR bAlm_ActH_21 OR bAlm_ActL_21 OR bAlm_ActLL_21 THEN
    IF NOT bAlm_Ack_21 THEN
        rAlm_EscTmr_21 := rAlm_EscTmr_21 + rTs_s;
        IF rAlm_EscTmr_21 >= 30.0 THEN bAlm_Escalated_21 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_21 := 0.0; bAlm_Escalated_21 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_21 := TRUE;
    IF NOT bAlm_ActHH_21 THEN bAlm_LatHH_21 := FALSE; END_IF;
    IF NOT bAlm_ActH_21 THEN bAlm_LatH_21 := FALSE; END_IF;
    IF NOT bAlm_ActL_21 THEN bAlm_LatL_21 := FALSE; END_IF;
    IF NOT bAlm_ActLL_21 THEN bAlm_LatLL_21 := FALSE; END_IF;
END_IF;

(* --- 5.22 ISA-18.2 Tag #22: Radial Piston Pump Bank 1 Current [A] --- *)
rAlm_PV_22 := rCurr_PumpBank1_A;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_22 >= rAlm_HH_22 THEN
    rAlm_TmrHH_22 := rAlm_TmrHH_22 + rTs_s;
    IF rAlm_TmrHH_22 >= rAlm_Deb_22 THEN bAlm_ActHH_22 := TRUE; bAlm_LatHH_22 := TRUE; END_IF;
ELSIF rAlm_PV_22 <= (rAlm_HH_22 - rAlm_DB_22) THEN
    rAlm_TmrHH_22 := 0.0; bAlm_ActHH_22 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_22 >= rAlm_H_22 THEN
    rAlm_TmrH_22 := rAlm_TmrH_22 + rTs_s;
    IF rAlm_TmrH_22 >= rAlm_Deb_22 THEN bAlm_ActH_22 := TRUE; bAlm_LatH_22 := TRUE; END_IF;
ELSIF rAlm_PV_22 <= (rAlm_H_22 - rAlm_DB_22) THEN
    rAlm_TmrH_22 := 0.0; bAlm_ActH_22 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_22 <= rAlm_L_22 THEN
    rAlm_TmrL_22 := rAlm_TmrL_22 + rTs_s;
    IF rAlm_TmrL_22 >= rAlm_Deb_22 THEN bAlm_ActL_22 := TRUE; bAlm_LatL_22 := TRUE; END_IF;
ELSIF rAlm_PV_22 >= (rAlm_L_22 + rAlm_DB_22) THEN
    rAlm_TmrL_22 := 0.0; bAlm_ActL_22 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_22 <= rAlm_LL_22 THEN
    rAlm_TmrLL_22 := rAlm_TmrLL_22 + rTs_s;
    IF rAlm_TmrLL_22 >= rAlm_Deb_22 THEN bAlm_ActLL_22 := TRUE; bAlm_LatLL_22 := TRUE; END_IF;
ELSIF rAlm_PV_22 >= (rAlm_LL_22 + rAlm_DB_22) THEN
    rAlm_TmrLL_22 := 0.0; bAlm_ActLL_22 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_22 OR bAlm_ActH_22 OR bAlm_ActL_22 OR bAlm_ActLL_22 THEN
    IF NOT bAlm_Ack_22 THEN
        rAlm_EscTmr_22 := rAlm_EscTmr_22 + rTs_s;
        IF rAlm_EscTmr_22 >= 30.0 THEN bAlm_Escalated_22 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_22 := 0.0; bAlm_Escalated_22 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_22 := TRUE;
    IF NOT bAlm_ActHH_22 THEN bAlm_LatHH_22 := FALSE; END_IF;
    IF NOT bAlm_ActH_22 THEN bAlm_LatH_22 := FALSE; END_IF;
    IF NOT bAlm_ActL_22 THEN bAlm_LatL_22 := FALSE; END_IF;
    IF NOT bAlm_ActLL_22 THEN bAlm_LatLL_22 := FALSE; END_IF;
END_IF;

(* --- 5.23 ISA-18.2 Tag #23: Die Lube Graphite Emulsion Pressure [bar] --- *)
rAlm_PV_23 := rPress_LubeEmulsion_bar;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_23 >= rAlm_HH_23 THEN
    rAlm_TmrHH_23 := rAlm_TmrHH_23 + rTs_s;
    IF rAlm_TmrHH_23 >= rAlm_Deb_23 THEN bAlm_ActHH_23 := TRUE; bAlm_LatHH_23 := TRUE; END_IF;
ELSIF rAlm_PV_23 <= (rAlm_HH_23 - rAlm_DB_23) THEN
    rAlm_TmrHH_23 := 0.0; bAlm_ActHH_23 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_23 >= rAlm_H_23 THEN
    rAlm_TmrH_23 := rAlm_TmrH_23 + rTs_s;
    IF rAlm_TmrH_23 >= rAlm_Deb_23 THEN bAlm_ActH_23 := TRUE; bAlm_LatH_23 := TRUE; END_IF;
ELSIF rAlm_PV_23 <= (rAlm_H_23 - rAlm_DB_23) THEN
    rAlm_TmrH_23 := 0.0; bAlm_ActH_23 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_23 <= rAlm_L_23 THEN
    rAlm_TmrL_23 := rAlm_TmrL_23 + rTs_s;
    IF rAlm_TmrL_23 >= rAlm_Deb_23 THEN bAlm_ActL_23 := TRUE; bAlm_LatL_23 := TRUE; END_IF;
ELSIF rAlm_PV_23 >= (rAlm_L_23 + rAlm_DB_23) THEN
    rAlm_TmrL_23 := 0.0; bAlm_ActL_23 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_23 <= rAlm_LL_23 THEN
    rAlm_TmrLL_23 := rAlm_TmrLL_23 + rTs_s;
    IF rAlm_TmrLL_23 >= rAlm_Deb_23 THEN bAlm_ActLL_23 := TRUE; bAlm_LatLL_23 := TRUE; END_IF;
ELSIF rAlm_PV_23 >= (rAlm_LL_23 + rAlm_DB_23) THEN
    rAlm_TmrLL_23 := 0.0; bAlm_ActLL_23 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_23 OR bAlm_ActH_23 OR bAlm_ActL_23 OR bAlm_ActLL_23 THEN
    IF NOT bAlm_Ack_23 THEN
        rAlm_EscTmr_23 := rAlm_EscTmr_23 + rTs_s;
        IF rAlm_EscTmr_23 >= 30.0 THEN bAlm_Escalated_23 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_23 := 0.0; bAlm_Escalated_23 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_23 := TRUE;
    IF NOT bAlm_ActHH_23 THEN bAlm_LatHH_23 := FALSE; END_IF;
    IF NOT bAlm_ActH_23 THEN bAlm_LatH_23 := FALSE; END_IF;
    IF NOT bAlm_ActL_23 THEN bAlm_LatL_23 := FALSE; END_IF;
    IF NOT bAlm_ActLL_23 THEN bAlm_LatLL_23 := FALSE; END_IF;
END_IF;

(* --- 5.24 ISA-18.2 Tag #24: Compressed Air Blow-Off Pressure [bar] --- *)
rAlm_PV_24 := rPress_AirPurge_bar;
(* High-High (HH) Priority-1 Evaluation with Deadband Hysteresis & Debounce *)
IF rAlm_PV_24 >= rAlm_HH_24 THEN
    rAlm_TmrHH_24 := rAlm_TmrHH_24 + rTs_s;
    IF rAlm_TmrHH_24 >= rAlm_Deb_24 THEN bAlm_ActHH_24 := TRUE; bAlm_LatHH_24 := TRUE; END_IF;
ELSIF rAlm_PV_24 <= (rAlm_HH_24 - rAlm_DB_24) THEN
    rAlm_TmrHH_24 := 0.0; bAlm_ActHH_24 := FALSE;
END_IF;
(* High (H) Priority-2 Evaluation *)
IF rAlm_PV_24 >= rAlm_H_24 THEN
    rAlm_TmrH_24 := rAlm_TmrH_24 + rTs_s;
    IF rAlm_TmrH_24 >= rAlm_Deb_24 THEN bAlm_ActH_24 := TRUE; bAlm_LatH_24 := TRUE; END_IF;
ELSIF rAlm_PV_24 <= (rAlm_H_24 - rAlm_DB_24) THEN
    rAlm_TmrH_24 := 0.0; bAlm_ActH_24 := FALSE;
END_IF;
(* Low (L) Priority-2 Evaluation *)
IF rAlm_PV_24 <= rAlm_L_24 THEN
    rAlm_TmrL_24 := rAlm_TmrL_24 + rTs_s;
    IF rAlm_TmrL_24 >= rAlm_Deb_24 THEN bAlm_ActL_24 := TRUE; bAlm_LatL_24 := TRUE; END_IF;
ELSIF rAlm_PV_24 >= (rAlm_L_24 + rAlm_DB_24) THEN
    rAlm_TmrL_24 := 0.0; bAlm_ActL_24 := FALSE;
END_IF;
(* Low-Low (LL) Priority-1 Evaluation *)
IF rAlm_PV_24 <= rAlm_LL_24 THEN
    rAlm_TmrLL_24 := rAlm_TmrLL_24 + rTs_s;
    IF rAlm_TmrLL_24 >= rAlm_Deb_24 THEN bAlm_ActLL_24 := TRUE; bAlm_LatLL_24 := TRUE; END_IF;
ELSIF rAlm_PV_24 >= (rAlm_LL_24 + rAlm_DB_24) THEN
    rAlm_TmrLL_24 := 0.0; bAlm_ActLL_24 := FALSE;
END_IF;
(* Operator Acknowledgment, Priority Escalation (Unack > 30 s) & Shelving Guard *)
IF bAlm_ActHH_24 OR bAlm_ActH_24 OR bAlm_ActL_24 OR bAlm_ActLL_24 THEN
    IF NOT bAlm_Ack_24 THEN
        rAlm_EscTmr_24 := rAlm_EscTmr_24 + rTs_s;
        IF rAlm_EscTmr_24 >= 30.0 THEN bAlm_Escalated_24 := TRUE; END_IF;
    END_IF;
ELSE
    rAlm_EscTmr_24 := 0.0; bAlm_Escalated_24 := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm_Ack_24 := TRUE;
    IF NOT bAlm_ActHH_24 THEN bAlm_LatHH_24 := FALSE; END_IF;
    IF NOT bAlm_ActH_24 THEN bAlm_LatH_24 := FALSE; END_IF;
    IF NOT bAlm_ActL_24 THEN bAlm_LatL_24 := FALSE; END_IF;
    IF NOT bAlm_ActLL_24 THEN bAlm_LatLL_24 := FALSE; END_IF;
END_IF;

(* Collective Priority-1 Critical Process Alarm Flag *)
bProcessAlarm_Critical := bAlm_LatHH_1 OR bAlm_LatHH_2 OR bAlm_LatHH_3 OR bAlm_LatHH_6 OR bAlm_LatLL_11 OR bAlm_LatLL_12;

(* ================================================================================================== *)
(* PHASE 6: ISO 13849-1 CATEGORY 4 PL e SAFETY INSTRUMENTED SYSTEM & DROP-AWAY SAFETY WEDGES         *)
(* ================================================================================================== *)

(* --- 6.1 Dual-Channel E-Stop Cross-Monitoring (Max Discrepancy <= 50 ms) --- *)
IF bSafe_EStop_Ch1 XOR bSafe_EStop_Ch2 THEN
    rSafe_EStopDiscTmr_s := rSafe_EStopDiscTmr_s + rTs_s;
    IF rSafe_EStopDiscTmr_s >= 0.050 THEN bSafe_ChannelFault := TRUE; END_IF;
ELSE
    rSafe_EStopDiscTmr_s := 0.0;
END_IF;
bSafe_EStopOK := bSafe_EStop_Ch1 AND bSafe_EStop_Ch2 AND (NOT bSafe_ChannelFault);

(* --- 6.2 Dual-Channel Front & Rear OSSD Safety Light Curtain Cross-Monitoring --- *)
IF bSafe_LightCurtainFront_Ch1 XOR bSafe_LightCurtainFront_Ch2 THEN
    rSafe_LCFrontDiscTmr_s := rSafe_LCFrontDiscTmr_s + rTs_s;
    IF rSafe_LCFrontDiscTmr_s >= 0.050 THEN bSafe_ChannelFault := TRUE; END_IF;
ELSE
    rSafe_LCFrontDiscTmr_s := 0.0;
END_IF;
IF bSafe_LightCurtainRear_Ch1 XOR bSafe_LightCurtainRear_Ch2 THEN
    rSafe_LCRearDiscTmr_s := rSafe_LCRearDiscTmr_s + rTs_s;
    IF rSafe_LCRearDiscTmr_s >= 0.050 THEN bSafe_ChannelFault := TRUE; END_IF;
ELSE
    rSafe_LCRearDiscTmr_s := 0.0;
END_IF;
bSafe_LightCurtainsOK := bSafe_LightCurtainFront_Ch1 AND bSafe_LightCurtainFront_Ch2 AND bSafe_LightCurtainRear_Ch1 AND bSafe_LightCurtainRear_Ch2;

(* --- 6.3 Operator Two-Hand Control Synchronicity Monitoring (EN 574 Type IIIC <= 500 ms) --- *)
IF bSafe_TwoHand_Left XOR bSafe_TwoHand_Right THEN
    rSafe_TwoHandSyncTmr_s := rSafe_TwoHandSyncTmr_s + rTs_s;
ELSIF bSafe_TwoHand_Left AND bSafe_TwoHand_Right THEN
    IF rSafe_TwoHandSyncTmr_s <= 0.500 THEN bSafe_TwoHandValid := TRUE; ELSE bSafe_TwoHandValid := FALSE; END_IF;
ELSE
    rSafe_TwoHandSyncTmr_s := 0.0;
    bSafe_TwoHandValid := FALSE;
END_IF;

(* --- 6.4 4-Corner Mechanical Drop-Away Safety Wedge Dual-Channel Monitoring --- *)
IF (bWedgeFL_Extended_Ch1 XOR bWedgeFL_Extended_Ch2) OR (bWedgeFL_Retracted_Ch1 XOR bWedgeFL_Retracted_Ch2) OR (bWedgeFL_Extended_Ch1 AND bWedgeFL_Retracted_Ch1) THEN
    rSafe_WedgeFLDiscTmr_s := rSafe_WedgeFLDiscTmr_s + rTs_s;
    IF rSafe_WedgeFLDiscTmr_s >= 0.060 THEN bSafe_ChannelFault := TRUE; END_IF;
ELSE
    rSafe_WedgeFLDiscTmr_s := 0.0;
END_IF;
IF (bWedgeFR_Extended_Ch1 XOR bWedgeFR_Extended_Ch2) OR (bWedgeFR_Retracted_Ch1 XOR bWedgeFR_Retracted_Ch2) OR (bWedgeFR_Extended_Ch1 AND bWedgeFR_Retracted_Ch1) THEN
    rSafe_WedgeFRDiscTmr_s := rSafe_WedgeFRDiscTmr_s + rTs_s;
    IF rSafe_WedgeFRDiscTmr_s >= 0.060 THEN bSafe_ChannelFault := TRUE; END_IF;
ELSE
    rSafe_WedgeFRDiscTmr_s := 0.0;
END_IF;
IF (bWedgeRL_Extended_Ch1 XOR bWedgeRL_Extended_Ch2) OR (bWedgeRL_Retracted_Ch1 XOR bWedgeRL_Retracted_Ch2) OR (bWedgeRL_Extended_Ch1 AND bWedgeRL_Retracted_Ch1) THEN
    rSafe_WedgeRLDiscTmr_s := rSafe_WedgeRLDiscTmr_s + rTs_s;
    IF rSafe_WedgeRLDiscTmr_s >= 0.060 THEN bSafe_ChannelFault := TRUE; END_IF;
ELSE
    rSafe_WedgeRLDiscTmr_s := 0.0;
END_IF;
IF (bWedgeRR_Extended_Ch1 XOR bWedgeRR_Extended_Ch2) OR (bWedgeRR_Retracted_Ch1 XOR bWedgeRR_Retracted_Ch2) OR (bWedgeRR_Extended_Ch1 AND bWedgeRR_Retracted_Ch1) THEN
    rSafe_WedgeRRDiscTmr_s := rSafe_WedgeRRDiscTmr_s + rTs_s;
    IF rSafe_WedgeRRDiscTmr_s >= 0.060 THEN bSafe_ChannelFault := TRUE; END_IF;
ELSE
    rSafe_WedgeRRDiscTmr_s := 0.0;
END_IF;
bSafe_WedgesAllExtended := bWedgeFL_Extended_Ch1 AND bWedgeFL_Extended_Ch2 AND bWedgeFR_Extended_Ch1 AND bWedgeFR_Extended_Ch2
                           AND bWedgeRL_Extended_Ch1 AND bWedgeRL_Extended_Ch2 AND bWedgeRR_Extended_Ch1 AND bWedgeRR_Extended_Ch2;
bSafe_WedgesAllRetracted := bWedgeFL_Retracted_Ch1 AND bWedgeFL_Retracted_Ch2 AND bWedgeFR_Retracted_Ch1 AND bWedgeFR_Retracted_Ch2
                            AND bWedgeRL_Retracted_Ch1 AND bWedgeRL_Retracted_Ch2 AND bWedgeRR_Retracted_Ch1 AND bWedgeRR_Retracted_Ch2;

(* --- 6.5 External Device Monitoring (EDM) & 420-Bar Hardware Relief Interlock --- *)
IF (bCmd_WedgeRetract_Ch1 AND bEDM_WedgeSolenoid_FB) OR ((NOT bCmd_WedgeRetract_Ch1) AND (NOT bEDM_WedgeSolenoid_FB)) THEN
    rSafe_EDMWedgeTmr_s := rSafe_EDMWedgeTmr_s + rTs_s;
    IF rSafe_EDMWedgeTmr_s >= 0.100 THEN bSafe_ChannelFault := TRUE; END_IF;
ELSE
    rSafe_EDMWedgeTmr_s := 0.0;
END_IF;
IF (bCmd_Cat4_SafeDump_Deenergize AND (NOT bEDM_MainDumpValve_FB)) OR ((NOT bCmd_Cat4_SafeDump_Deenergize) AND bEDM_MainDumpValve_FB) THEN
    rSafe_EDMDumpTmr_s := rSafe_EDMDumpTmr_s + rTs_s;
    IF rSafe_EDMDumpTmr_s >= 0.100 THEN bSafe_ChannelFault := TRUE; END_IF;
ELSE
    rSafe_EDMDumpTmr_s := 0.0;
END_IF;

(* Latch Cat 4 PL e Safety Trip on Any Hardware Safety Fault *)
IF (NOT bSafe_EStopOK) OR (NOT bSafe_LightCurtainsOK) OR bSafe_ChannelFault OR bMechRelief_420bar_Tripped OR bRobot_FaultActive THEN
    bSafetyTrip_Latched := TRUE;
END_IF;
IF bCmd_PackML_Clear AND bSafe_EStopOK AND bSafe_LightCurtainsOK AND (NOT bMechRelief_420bar_Tripped) AND (NOT bRobot_FaultActive) THEN
    bSafe_ChannelFault := FALSE;
    bSafetyTrip_Latched := FALSE;
END_IF;

(* Deterministic Cat 4 PL e Output Gate Enforcement *)
IF bSafetyTrip_Latched OR (nPackML_State = 8) OR (nPackML_State = 9) OR (nPackML_State = 2) THEN
    bCmd_Cat4_SafeDump_Deenergize := TRUE;
    bCmd_Cartridge_STO_Enable := FALSE;
    bCmd_WedgeRetract_Ch1 := FALSE;
    bCmd_WedgeRetract_Ch2 := FALSE;
    rCmd_MainFlow_pct := 0.0;
    rCmd_ServoFL_pct := 0.0; rCmd_ServoFR_pct := 0.0; rCmd_ServoRL_pct := 0.0; rCmd_ServoRR_pct := 0.0;
ELSE
    bCmd_Cat4_SafeDump_Deenergize := FALSE;
    bCmd_Cartridge_STO_Enable := bMasterEnable AND bSafe_EStopOK AND bSafe_LightCurtainsOK;
END_IF;

(* ================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED TELEMETRY REGISTERS & ROLLING 50-PART SPC Cpk STATISTICAL BUFFERS       *)
(* ================================================================================================== *)

(* --- 7.1 Update Rolling 50-Part SPC Buffers & Compute Exact Cp / Cpk on Stroke Completion --- *)
IF bStroke_CompletedPulse THEN
    aSPC_BDC_mm[nSPC_WriteIdx] := rBDCHeight_ThisCycle_mm;
    aSPC_Force_kN[nSPC_WriteIdx] := rPeakForce_ThisCycle_kN;
    aSPC_Tilt_mm[nSPC_WriteIdx] := rMaxTilt_ThisCycle_mm;
    aSPC_BilletTemp_degC[nSPC_WriteIdx] := rMinBilletTemp_ThisCycle_degC;
    aSPC_Energy_kJ[nSPC_WriteIdx] := rEnergy_CycleWork_kJ;
    nSPC_WriteIdx := (nSPC_WriteIdx + 1) MOD 50;
    IF nSPC_SampleCount < 50 THEN nSPC_SampleCount := nSPC_SampleCount + 1; END_IF;

    (* 1) BDC Forged Thickness [mm] Cpk (USL = Target + 0.50 mm, LSL = Target - 0.50 mm) *)
    rSPC_TempSum := 0.0;
    FOR iLoop := 0 TO 49 DO rSPC_TempSum := rSPC_TempSum + aSPC_BDC_mm[iLoop]; END_FOR;
    rSPC_TempMean := rSPC_TempSum / 50.0;
    rSPC_BDC_Mean_mm := rSPC_TempMean;
    rSPC_TempVarSum := 0.0;
    FOR iLoop := 0 TO 49 DO rSPC_TempVarSum := rSPC_TempVarSum + (aSPC_BDC_mm[iLoop] - rSPC_TempMean) * (aSPC_BDC_mm[iLoop] - rSPC_TempMean); END_FOR;
    rSPC_TempStdDev := MAX(0.001, SQRT(rSPC_TempVarSum / 49.0));
    rSPC_BDC_Cpk := MIN(((rRecipe_BDC_Height_mm + 0.50) - rSPC_TempMean) / (3.0 * rSPC_TempStdDev), (rSPC_TempMean - (rRecipe_BDC_Height_mm - 0.50)) / (3.0 * rSPC_TempStdDev));

    (* 2) Peak Forging Force [kN] Cpk (USL = Target + 1800 kN, LSL = Target - 1800 kN) *)
    rSPC_TempSum := 0.0;
    FOR iLoop := 0 TO 49 DO rSPC_TempSum := rSPC_TempSum + aSPC_Force_kN[iLoop]; END_FOR;
    rSPC_TempMean := rSPC_TempSum / 50.0;
    rSPC_TempVarSum := 0.0;
    FOR iLoop := 0 TO 49 DO rSPC_TempVarSum := rSPC_TempVarSum + (aSPC_Force_kN[iLoop] - rSPC_TempMean) * (aSPC_Force_kN[iLoop] - rSPC_TempMean); END_FOR;
    rSPC_TempStdDev := MAX(1.0, SQRT(rSPC_TempVarSum / 49.0));
    rSPC_Force_Cpk := MIN(((rRecipe_TargetForce_kN + 1800.0) - rSPC_TempMean) / (3.0 * rSPC_TempStdDev), (rSPC_TempMean - (rRecipe_TargetForce_kN - 1800.0)) / (3.0 * rSPC_TempStdDev));

    (* 3) Dynamic Eccentric Slide Tilt [mm] One-Sided Upper Cpk (USL = 0.200 mm) *)
    rSPC_TempSum := 0.0;
    FOR iLoop := 0 TO 49 DO rSPC_TempSum := rSPC_TempSum + aSPC_Tilt_mm[iLoop]; END_FOR;
    rSPC_TempMean := rSPC_TempSum / 50.0;
    rSPC_TempVarSum := 0.0;
    FOR iLoop := 0 TO 49 DO rSPC_TempVarSum := rSPC_TempVarSum + (aSPC_Tilt_mm[iLoop] - rSPC_TempMean) * (aSPC_Tilt_mm[iLoop] - rSPC_TempMean); END_FOR;
    rSPC_TempStdDev := MAX(0.0005, SQRT(rSPC_TempVarSum / 49.0));
    rSPC_Tilt_Cpk := (rRecipe_MaxTiltLimit_mm - rSPC_TempMean) / (3.0 * rSPC_TempStdDev);

    (* 4) Billet Contact Pyrometer Temperature [deg C] Cpk *)
    rSPC_TempSum := 0.0;
    FOR iLoop := 0 TO 49 DO rSPC_TempSum := rSPC_TempSum + aSPC_BilletTemp_degC[iLoop]; END_FOR;
    rSPC_TempMean := rSPC_TempSum / 50.0;
    rSPC_TempVarSum := 0.0;
    FOR iLoop := 0 TO 49 DO rSPC_TempVarSum := rSPC_TempVarSum + (aSPC_BilletTemp_degC[iLoop] - rSPC_TempMean) * (aSPC_BilletTemp_degC[iLoop] - rSPC_TempMean); END_FOR;
    rSPC_TempStdDev := MAX(0.25, SQRT(rSPC_TempVarSum / 49.0));
    rSPC_Temp_Cpk := MIN((rRecipe_BilletTempMax_degC - rSPC_TempMean) / (3.0 * rSPC_TempStdDev), (rSPC_TempMean - rRecipe_BilletTempMin_degC) / (3.0 * rSPC_TempStdDev));
END_IF;

(* Overall Equipment Effectiveness OEE [%] Calculation *)
IF (rCycle_TotalTime_s > 1.0) AND (udiBatch_CompletedParts > 0) THEN
    rOEE_Overall_pct := LIMIT(0.0, 100.0 * (rCycle_ProductiveTime_s / rCycle_TotalTime_s) * (UDINT_TO_LREAL(udiGoodPartsCount) / UDINT_TO_LREAL(udiBatch_CompletedParts)), 100.0);
END_IF;

(* --- 7.2 Pack 32-Bit Industrial Fieldbus Telemetry Registers --- *)
dwStatusWord_Machine := 16#00000000;
IF bMasterEnable THEN dwStatusWord_Machine := dwStatusWord_Machine OR 16#00000001; END_IF;
IF nPackML_State = 6 THEN dwStatusWord_Machine := dwStatusWord_Machine OR 16#00000002; END_IF;
IF nPackML_State = 4 THEN dwStatusWord_Machine := dwStatusWord_Machine OR 16#00000004; END_IF;
IF nPackML_State = 2 THEN dwStatusWord_Machine := dwStatusWord_Machine OR 16#00000008; END_IF;
IF nPackML_State = 9 THEN dwStatusWord_Machine := dwStatusWord_Machine OR 16#00000010; END_IF;
IF bBillet_LoadedInDie THEN dwStatusWord_Machine := dwStatusWord_Machine OR 16#00000020; END_IF;
IF bRobot_InHomeSafe THEN dwStatusWord_Machine := dwStatusWord_Machine OR 16#00000040; END_IF;
IF bCmd_Robot_StartSpray THEN dwStatusWord_Machine := dwStatusWord_Machine OR 16#00000080; END_IF;
IF rTilt_MaxCornerDelta_mm <= rRecipe_MaxTiltLimit_mm THEN dwStatusWord_Machine := dwStatusWord_Machine OR 16#00000100; END_IF;
dwStatusWord_Machine := dwStatusWord_Machine OR SHL(INT_TO_DWORD(nPackML_State), 16) OR SHL(INT_TO_DWORD(nForgingSubPhase), 24);

dwStatusWord_Hydraulics := 16#00000000;
IF bCmd_PumpBank1_Load THEN dwStatusWord_Hydraulics := dwStatusWord_Hydraulics OR 16#00000001; END_IF;
IF bCmd_PumpBank2_Load THEN dwStatusWord_Hydraulics := dwStatusWord_Hydraulics OR 16#00000002; END_IF;
IF bCmd_PumpBank3_Load THEN dwStatusWord_Hydraulics := dwStatusWord_Hydraulics OR 16#00000004; END_IF;
IF bCmd_PumpBank4_Load THEN dwStatusWord_Hydraulics := dwStatusWord_Hydraulics OR 16#00000008; END_IF;
IF bCmd_PreFillValve_Open THEN dwStatusWord_Hydraulics := dwStatusWord_Hydraulics OR 16#00000010; END_IF;
IF bLS_PreFillValve_Open THEN dwStatusWord_Hydraulics := dwStatusWord_Hydraulics OR 16#00000020; END_IF;
IF bLS_PreFillValve_Closed THEN dwStatusWord_Hydraulics := dwStatusWord_Hydraulics OR 16#00000040; END_IF;
IF bCycle_DecompDoneOK THEN dwStatusWord_Hydraulics := dwStatusWord_Hydraulics OR 16#00000080; END_IF;

dwStatusWord_Safety_Wedges := 16#00000000;
IF bSafe_EStopOK THEN dwStatusWord_Safety_Wedges := dwStatusWord_Safety_Wedges OR 16#00000001; END_IF;
IF bSafe_LightCurtainsOK THEN dwStatusWord_Safety_Wedges := dwStatusWord_Safety_Wedges OR 16#00000002; END_IF;
IF bSafe_TwoHandValid THEN dwStatusWord_Safety_Wedges := dwStatusWord_Safety_Wedges OR 16#00000004; END_IF;
IF bSafe_WedgesAllExtended THEN dwStatusWord_Safety_Wedges := dwStatusWord_Safety_Wedges OR 16#00000008; END_IF;
IF bSafe_WedgesAllRetracted THEN dwStatusWord_Safety_Wedges := dwStatusWord_Safety_Wedges OR 16#00000010; END_IF;
IF bCmd_Cartridge_STO_Enable THEN dwStatusWord_Safety_Wedges := dwStatusWord_Safety_Wedges OR 16#00000020; END_IF;
IF bSafetyTrip_Latched THEN dwStatusWord_Safety_Wedges := dwStatusWord_Safety_Wedges OR 16#80000000; END_IF;

dwStatusWord_TMR_Health := SHL(INT_TO_DWORD(nTMR_MainPos_Mode), 0) OR SHL(INT_TO_DWORD(nTMR_MainPress_Mode), 4)
                         OR SHL(INT_TO_DWORD(nTMR_AccumPress_Mode), 8) OR SHL(INT_TO_DWORD(nTMR_RollTilt_Mode), 12)
                         OR SHL(INT_TO_DWORD(nTMR_PitchTilt_Mode), 16) OR SHL(INT_TO_DWORD(nTMR_BilletPyro_Mode), 20);

(* Pack 24-Tag ISA-18.2 Alarm Latches into 32-Bit Alarm Telemetry Registers *)
dwAlarmWord_ISA_HH := 16#00000000; dwAlarmWord_ISA_H := 16#00000000;
dwAlarmWord_ISA_L  := 16#00000000; dwAlarmWord_ISA_LL := 16#00000000;
IF bAlm_LatHH_1 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00000001; END_IF;
IF bAlm_LatH_1  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00000001; END_IF;
IF bAlm_LatL_1  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00000001; END_IF;
IF bAlm_LatLL_1 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00000001; END_IF;
IF bAlm_LatHH_2 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00000002; END_IF;
IF bAlm_LatH_2  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00000002; END_IF;
IF bAlm_LatL_2  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00000002; END_IF;
IF bAlm_LatLL_2 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00000002; END_IF;
IF bAlm_LatHH_3 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00000004; END_IF;
IF bAlm_LatH_3  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00000004; END_IF;
IF bAlm_LatL_3  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00000004; END_IF;
IF bAlm_LatLL_3 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00000004; END_IF;
IF bAlm_LatHH_4 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00000008; END_IF;
IF bAlm_LatH_4  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00000008; END_IF;
IF bAlm_LatL_4  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00000008; END_IF;
IF bAlm_LatLL_4 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00000008; END_IF;
IF bAlm_LatHH_5 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00000010; END_IF;
IF bAlm_LatH_5  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00000010; END_IF;
IF bAlm_LatL_5  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00000010; END_IF;
IF bAlm_LatLL_5 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00000010; END_IF;
IF bAlm_LatHH_6 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00000020; END_IF;
IF bAlm_LatH_6  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00000020; END_IF;
IF bAlm_LatL_6  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00000020; END_IF;
IF bAlm_LatLL_6 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00000020; END_IF;
IF bAlm_LatHH_7 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00000040; END_IF;
IF bAlm_LatH_7  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00000040; END_IF;
IF bAlm_LatL_7  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00000040; END_IF;
IF bAlm_LatLL_7 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00000040; END_IF;
IF bAlm_LatHH_8 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00000080; END_IF;
IF bAlm_LatH_8  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00000080; END_IF;
IF bAlm_LatL_8  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00000080; END_IF;
IF bAlm_LatLL_8 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00000080; END_IF;
IF bAlm_LatHH_9 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00000100; END_IF;
IF bAlm_LatH_9  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00000100; END_IF;
IF bAlm_LatL_9  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00000100; END_IF;
IF bAlm_LatLL_9 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00000100; END_IF;
IF bAlm_LatHH_10 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00000200; END_IF;
IF bAlm_LatH_10  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00000200; END_IF;
IF bAlm_LatL_10  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00000200; END_IF;
IF bAlm_LatLL_10 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00000200; END_IF;
IF bAlm_LatHH_11 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00000400; END_IF;
IF bAlm_LatH_11  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00000400; END_IF;
IF bAlm_LatL_11  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00000400; END_IF;
IF bAlm_LatLL_11 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00000400; END_IF;
IF bAlm_LatHH_12 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00000800; END_IF;
IF bAlm_LatH_12  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00000800; END_IF;
IF bAlm_LatL_12  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00000800; END_IF;
IF bAlm_LatLL_12 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00000800; END_IF;
IF bAlm_LatHH_13 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00001000; END_IF;
IF bAlm_LatH_13  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00001000; END_IF;
IF bAlm_LatL_13  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00001000; END_IF;
IF bAlm_LatLL_13 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00001000; END_IF;
IF bAlm_LatHH_14 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00002000; END_IF;
IF bAlm_LatH_14  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00002000; END_IF;
IF bAlm_LatL_14  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00002000; END_IF;
IF bAlm_LatLL_14 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00002000; END_IF;
IF bAlm_LatHH_15 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00004000; END_IF;
IF bAlm_LatH_15  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00004000; END_IF;
IF bAlm_LatL_15  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00004000; END_IF;
IF bAlm_LatLL_15 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00004000; END_IF;
IF bAlm_LatHH_16 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00008000; END_IF;
IF bAlm_LatH_16  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00008000; END_IF;
IF bAlm_LatL_16  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00008000; END_IF;
IF bAlm_LatLL_16 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00008000; END_IF;
IF bAlm_LatHH_17 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00010000; END_IF;
IF bAlm_LatH_17  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00010000; END_IF;
IF bAlm_LatL_17  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00010000; END_IF;
IF bAlm_LatLL_17 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00010000; END_IF;
IF bAlm_LatHH_18 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00020000; END_IF;
IF bAlm_LatH_18  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00020000; END_IF;
IF bAlm_LatL_18  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00020000; END_IF;
IF bAlm_LatLL_18 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00020000; END_IF;
IF bAlm_LatHH_19 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00040000; END_IF;
IF bAlm_LatH_19  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00040000; END_IF;
IF bAlm_LatL_19  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00040000; END_IF;
IF bAlm_LatLL_19 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00040000; END_IF;
IF bAlm_LatHH_20 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00080000; END_IF;
IF bAlm_LatH_20  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00080000; END_IF;
IF bAlm_LatL_20  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00080000; END_IF;
IF bAlm_LatLL_20 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00080000; END_IF;
IF bAlm_LatHH_21 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00100000; END_IF;
IF bAlm_LatH_21  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00100000; END_IF;
IF bAlm_LatL_21  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00100000; END_IF;
IF bAlm_LatLL_21 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00100000; END_IF;
IF bAlm_LatHH_22 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00200000; END_IF;
IF bAlm_LatH_22  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00200000; END_IF;
IF bAlm_LatL_22  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00200000; END_IF;
IF bAlm_LatLL_22 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00200000; END_IF;
IF bAlm_LatHH_23 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00400000; END_IF;
IF bAlm_LatH_23  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00400000; END_IF;
IF bAlm_LatL_23  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00400000; END_IF;
IF bAlm_LatLL_23 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00400000; END_IF;
IF bAlm_LatHH_24 THEN dwAlarmWord_ISA_HH := dwAlarmWord_ISA_HH OR 16#00800000; END_IF;
IF bAlm_LatH_24  THEN dwAlarmWord_ISA_H  := dwAlarmWord_ISA_H  OR 16#00800000; END_IF;
IF bAlm_LatL_24  THEN dwAlarmWord_ISA_L  := dwAlarmWord_ISA_L  OR 16#00800000; END_IF;
IF bAlm_LatLL_24 THEN dwAlarmWord_ISA_LL := dwAlarmWord_ISA_LL OR 16#00800000; END_IF;

END_FUNCTION_BLOCK
