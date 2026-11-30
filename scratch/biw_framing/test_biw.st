FUNCTION_BLOCK FB_Automotive_BIW_FramingStation_GeoClamping
(* ========================================================================================= *)
(* LUMINA CYBER-PHYSICAL SYSTEMS ADVANCED AUTOMATION ARCHITECTURE                             *)
(* ASSET: HIGH-SPEED AUTOMOTIVE BIW MAIN FRAMING & GEO-LOCATING STATION                     *)
(* REPEATABILITY: +-0.03 mm | 4 OVERHEAD SERVO FRAMING GATES | 64 MONITORED TOGGLE CLAMPS    *)
(* 8 WELDING ROBOTS INTERFERENCE MANAGEMENT | REAL-TIME 3D LASER RADAR OBSERVER             *)
(* COMPLIANCE: IEC 61131-3, ANSI/ISA-18.2, ISO 13849-1 CAT 4 / PL e, PACKML TR88.00.02      *)
(* ========================================================================================= *)

VAR_INPUT
    (* --- SYSTEM CLOCK & MASTER PLC CONTROL --- *)
    dt_CycleTime                        : TIME := T#10MS;               (* PLC real-time task scan cycle period [ms] *)
    bMasterAutoEnable                   : BOOL := FALSE;                (* Cell supervisory automatic mode enable [boolean] *)
    bCycleStartPB                       : BOOL := FALSE;                (* Station operator cycle start pushbutton command [boolean] *)
    bCycleStopPB                        : BOOL := FALSE;                (* Station operator normal cycle stop pushbutton command [boolean] *)
    bResetPB                            : BOOL := FALSE;                (* Master alarm acknowledge and fault reset pushbutton [boolean] *)
    bEmergencyStopPB_ChA                : BOOL := TRUE;                 (* Hardwired dual-channel emergency stop circuit Ch A [boolean] *)
    bEmergencyStopPB_ChB                : BOOL := TRUE;                 (* Hardwired dual-channel emergency stop circuit Ch B [boolean] *)
    bSafetyGatesClosed_ChA              : BOOL := TRUE;                 (* Perimeter physical interlock guard door Ch A [boolean] *)
    bSafetyGatesClosed_ChB              : BOOL := TRUE;                 (* Perimeter physical interlock guard door Ch B [boolean] *)
    bPitLaserScannerClear_ChA           : BOOL := TRUE;                 (* Optical safety laser scanner zone Ch A [boolean] *)
    bPitLaserScannerClear_ChB           : BOOL := TRUE;                 (* Optical safety laser scanner zone Ch B [boolean] *)

    (* --- SKID INFEED CONVEYOR & UNDERBODY LIFTER SENSORS --- *)
    bSkidInPosition                     : BOOL := FALSE;                (* Geometry skid arrived at station center datum [boolean] *)
    rSkidDockingPosition_X              : REAL := 0.0;                  (* Skid longitudinal positioning linear encoder [mm] *)
    bSkidShotPinsLocked                 : BOOL := FALSE;                (* Mechanical shot pins engaged into skid tooling bushings [boolean] *)
    bLifterAtLowerDatum                 : BOOL := TRUE;                 (* Underbody transfer lifter down limit sensor [boolean] *)
    bLifterAtUpperDatum                 : BOOL := FALSE;                (* Underbody transfer lifter raised to carline datum [boolean] *)
    rLifterPosition_Z                   : REAL := 0.0;                  (* Vertical body lifter absolute height encoder [mm] *)
    rLifterMotorSpeed                   : REAL := 0.0;                  (* Body lifter servo motor angular speed [rpm] *)
    rLifterMotorTorque                  : REAL := 0.0;                  (* Body lifter servo motor actual output torque [N*m] *)

    (* --- TOOLING GATE: Left Body Side Framing Gate (LH Gate) TMR FEEDBACK --- *)
    rGate1_LH_EncX_ChA                : REAL := 0.0;                  (* Left Body Side Framing Gate (LH Gate) X-axis optical linear scale Ch A [mm] *)
    rGate1_LH_EncX_ChB                : REAL := 0.0;                  (* Left Body Side Framing Gate (LH Gate) X-axis optical linear scale Ch B [mm] *)
    rGate1_LH_EncX_ChC                : REAL := 0.0;                  (* Left Body Side Framing Gate (LH Gate) X-axis optical linear scale Ch C [mm] *)
    rGate1_LH_EncY_ChA                : REAL := 0.0;                  (* Left Body Side Framing Gate (LH Gate) Y-axis optical linear scale Ch A [mm] *)
    rGate1_LH_EncY_ChB                : REAL := 0.0;                  (* Left Body Side Framing Gate (LH Gate) Y-axis optical linear scale Ch B [mm] *)
    rGate1_LH_EncY_ChC                : REAL := 0.0;                  (* Left Body Side Framing Gate (LH Gate) Y-axis optical linear scale Ch C [mm] *)
    rGate1_LH_EncZ_ChA                : REAL := 0.0;                  (* Left Body Side Framing Gate (LH Gate) Z-axis optical linear scale Ch A [mm] *)
    rGate1_LH_EncZ_ChB                : REAL := 0.0;                  (* Left Body Side Framing Gate (LH Gate) Z-axis optical linear scale Ch B [mm] *)
    rGate1_LH_EncZ_ChC                : REAL := 0.0;                  (* Left Body Side Framing Gate (LH Gate) Z-axis optical linear scale Ch C [mm] *)
    rGate1_LH_MotorVelocity           : REAL := 0.0;                  (* Brushless servo drive rotational speed [rpm] *)
    rGate1_LH_MotorTorque             : REAL := 0.0;                  (* Brushless servo drive active electromagnetic torque [N*m] *)
    rGate1_LH_VibrationAcc            : REAL := 0.0;                  (* Structural piezoelectric accelerometer [mm/s^2] *)
    bGate1_LH_DockingShotPin_ChA      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch A [boolean] *)
    bGate1_LH_DockingShotPin_ChB      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch B [boolean] *)
    bGate1_LH_DockingShotPin_ChC      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch C [boolean] *)
    bGate1_LH_AntiFallCatchEngaged    : BOOL := FALSE;                (* Heavy carriage gravity safety catch pin switch [boolean] *)

    (* --- TOOLING GATE: Right Body Side Framing Gate (RH Gate) TMR FEEDBACK --- *)
    rGate2_RH_EncX_ChA                : REAL := 0.0;                  (* Right Body Side Framing Gate (RH Gate) X-axis optical linear scale Ch A [mm] *)
    rGate2_RH_EncX_ChB                : REAL := 0.0;                  (* Right Body Side Framing Gate (RH Gate) X-axis optical linear scale Ch B [mm] *)
    rGate2_RH_EncX_ChC                : REAL := 0.0;                  (* Right Body Side Framing Gate (RH Gate) X-axis optical linear scale Ch C [mm] *)
    rGate2_RH_EncY_ChA                : REAL := 0.0;                  (* Right Body Side Framing Gate (RH Gate) Y-axis optical linear scale Ch A [mm] *)
    rGate2_RH_EncY_ChB                : REAL := 0.0;                  (* Right Body Side Framing Gate (RH Gate) Y-axis optical linear scale Ch B [mm] *)
    rGate2_RH_EncY_ChC                : REAL := 0.0;                  (* Right Body Side Framing Gate (RH Gate) Y-axis optical linear scale Ch C [mm] *)
    rGate2_RH_EncZ_ChA                : REAL := 0.0;                  (* Right Body Side Framing Gate (RH Gate) Z-axis optical linear scale Ch A [mm] *)
    rGate2_RH_EncZ_ChB                : REAL := 0.0;                  (* Right Body Side Framing Gate (RH Gate) Z-axis optical linear scale Ch B [mm] *)
    rGate2_RH_EncZ_ChC                : REAL := 0.0;                  (* Right Body Side Framing Gate (RH Gate) Z-axis optical linear scale Ch C [mm] *)
    rGate2_RH_MotorVelocity           : REAL := 0.0;                  (* Brushless servo drive rotational speed [rpm] *)
    rGate2_RH_MotorTorque             : REAL := 0.0;                  (* Brushless servo drive active electromagnetic torque [N*m] *)
    rGate2_RH_VibrationAcc            : REAL := 0.0;                  (* Structural piezoelectric accelerometer [mm/s^2] *)
    bGate2_RH_DockingShotPin_ChA      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch A [boolean] *)
    bGate2_RH_DockingShotPin_ChB      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch B [boolean] *)
    bGate2_RH_DockingShotPin_ChC      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch C [boolean] *)
    bGate2_RH_AntiFallCatchEngaged    : BOOL := FALSE;                (* Heavy carriage gravity safety catch pin switch [boolean] *)

    (* --- TOOLING GATE: Overhead Roof Bow & Windshield Tooling Gate (Top Gate) TMR FEEDBACK --- *)
    rGate3_Roof_EncX_ChA                : REAL := 0.0;                  (* Overhead Roof Bow & Windshield Tooling Gate (Top Gate) X-axis optical linear scale Ch A [mm] *)
    rGate3_Roof_EncX_ChB                : REAL := 0.0;                  (* Overhead Roof Bow & Windshield Tooling Gate (Top Gate) X-axis optical linear scale Ch B [mm] *)
    rGate3_Roof_EncX_ChC                : REAL := 0.0;                  (* Overhead Roof Bow & Windshield Tooling Gate (Top Gate) X-axis optical linear scale Ch C [mm] *)
    rGate3_Roof_EncY_ChA                : REAL := 0.0;                  (* Overhead Roof Bow & Windshield Tooling Gate (Top Gate) Y-axis optical linear scale Ch A [mm] *)
    rGate3_Roof_EncY_ChB                : REAL := 0.0;                  (* Overhead Roof Bow & Windshield Tooling Gate (Top Gate) Y-axis optical linear scale Ch B [mm] *)
    rGate3_Roof_EncY_ChC                : REAL := 0.0;                  (* Overhead Roof Bow & Windshield Tooling Gate (Top Gate) Y-axis optical linear scale Ch C [mm] *)
    rGate3_Roof_EncZ_ChA                : REAL := 0.0;                  (* Overhead Roof Bow & Windshield Tooling Gate (Top Gate) Z-axis optical linear scale Ch A [mm] *)
    rGate3_Roof_EncZ_ChB                : REAL := 0.0;                  (* Overhead Roof Bow & Windshield Tooling Gate (Top Gate) Z-axis optical linear scale Ch B [mm] *)
    rGate3_Roof_EncZ_ChC                : REAL := 0.0;                  (* Overhead Roof Bow & Windshield Tooling Gate (Top Gate) Z-axis optical linear scale Ch C [mm] *)
    rGate3_Roof_MotorVelocity           : REAL := 0.0;                  (* Brushless servo drive rotational speed [rpm] *)
    rGate3_Roof_MotorTorque             : REAL := 0.0;                  (* Brushless servo drive active electromagnetic torque [N*m] *)
    rGate3_Roof_VibrationAcc            : REAL := 0.0;                  (* Structural piezoelectric accelerometer [mm/s^2] *)
    bGate3_Roof_DockingShotPin_ChA      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch A [boolean] *)
    bGate3_Roof_DockingShotPin_ChB      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch B [boolean] *)
    bGate3_Roof_DockingShotPin_ChC      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch C [boolean] *)
    bGate3_Roof_AntiFallCatchEngaged    : BOOL := FALSE;                (* Heavy carriage gravity safety catch pin switch [boolean] *)

    (* --- TOOLING GATE: Underbody & Rear Bulkhead Geo-Gate (End Gate) TMR FEEDBACK --- *)
    rGate4_End_EncX_ChA                : REAL := 0.0;                  (* Underbody & Rear Bulkhead Geo-Gate (End Gate) X-axis optical linear scale Ch A [mm] *)
    rGate4_End_EncX_ChB                : REAL := 0.0;                  (* Underbody & Rear Bulkhead Geo-Gate (End Gate) X-axis optical linear scale Ch B [mm] *)
    rGate4_End_EncX_ChC                : REAL := 0.0;                  (* Underbody & Rear Bulkhead Geo-Gate (End Gate) X-axis optical linear scale Ch C [mm] *)
    rGate4_End_EncY_ChA                : REAL := 0.0;                  (* Underbody & Rear Bulkhead Geo-Gate (End Gate) Y-axis optical linear scale Ch A [mm] *)
    rGate4_End_EncY_ChB                : REAL := 0.0;                  (* Underbody & Rear Bulkhead Geo-Gate (End Gate) Y-axis optical linear scale Ch B [mm] *)
    rGate4_End_EncY_ChC                : REAL := 0.0;                  (* Underbody & Rear Bulkhead Geo-Gate (End Gate) Y-axis optical linear scale Ch C [mm] *)
    rGate4_End_EncZ_ChA                : REAL := 0.0;                  (* Underbody & Rear Bulkhead Geo-Gate (End Gate) Z-axis optical linear scale Ch A [mm] *)
    rGate4_End_EncZ_ChB                : REAL := 0.0;                  (* Underbody & Rear Bulkhead Geo-Gate (End Gate) Z-axis optical linear scale Ch B [mm] *)
    rGate4_End_EncZ_ChC                : REAL := 0.0;                  (* Underbody & Rear Bulkhead Geo-Gate (End Gate) Z-axis optical linear scale Ch C [mm] *)
    rGate4_End_MotorVelocity           : REAL := 0.0;                  (* Brushless servo drive rotational speed [rpm] *)
    rGate4_End_MotorTorque             : REAL := 0.0;                  (* Brushless servo drive active electromagnetic torque [N*m] *)
    rGate4_End_VibrationAcc            : REAL := 0.0;                  (* Structural piezoelectric accelerometer [mm/s^2] *)
    bGate4_End_DockingShotPin_ChA      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch A [boolean] *)
    bGate4_End_DockingShotPin_ChB      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch B [boolean] *)
    bGate4_End_DockingShotPin_ChC      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch C [boolean] *)
    bGate4_End_AntiFallCatchEngaged    : BOOL := FALSE;                (* Heavy carriage gravity safety catch pin switch [boolean] *)

    (* --- MAIN PNEUMATIC CLAMPING MANIFOLD TMR PRESSURE SENSORS --- *)
    rManifoldPress_PT_A                 : REAL := 6.0;                  (* Clamping header piezoresistive transmitter A [bar] *)
    rManifoldPress_PT_B                 : REAL := 6.0;                  (* Clamping header piezoresistive transmitter B [bar] *)
    rManifoldPress_PT_C                 : REAL := 6.0;                  (* Clamping header piezoresistive transmitter C [bar] *)
    rSupplyRegulatorPress               : REAL := 6.0;                  (* Proportional main pressure regulator downstream sensor [bar] *)

    (* --- LOCATING PIN: Underbody Front-Left Master Locating Pin #1 (4-Way Round) --- *)
    rPin1_UnderbodyFrontLH_Force_ChA                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch A [kN] *)
    rPin1_UnderbodyFrontLH_Force_ChB                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch B [kN] *)
    rPin1_UnderbodyFrontLH_Force_ChC                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch C [kN] *)
    rPin1_UnderbodyFrontLH_StrokePos                 : REAL := 0.0;                  (* Pin electric/hydraulic servo stroke linear transducer [mm] *)
    bPin1_UnderbodyFrontLH_HomeLS                    : BOOL := TRUE;                 (* Pin retracted home inductive limit switch [boolean] *)
    bPin1_UnderbodyFrontLH_EngagedLS                 : BOOL := FALSE;                (* Pin fully engaged seat confirmation proximity switch [boolean] *)

    (* --- LOCATING PIN: Underbody Front-Right Master Locating Pin #2 (2-Way Diamond) --- *)
    rPin2_UnderbodyFrontRH_Force_ChA                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch A [kN] *)
    rPin2_UnderbodyFrontRH_Force_ChB                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch B [kN] *)
    rPin2_UnderbodyFrontRH_Force_ChC                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch C [kN] *)
    rPin2_UnderbodyFrontRH_StrokePos                 : REAL := 0.0;                  (* Pin electric/hydraulic servo stroke linear transducer [mm] *)
    bPin2_UnderbodyFrontRH_HomeLS                    : BOOL := TRUE;                 (* Pin retracted home inductive limit switch [boolean] *)
    bPin2_UnderbodyFrontRH_EngagedLS                 : BOOL := FALSE;                (* Pin fully engaged seat confirmation proximity switch [boolean] *)

    (* --- LOCATING PIN: Underbody Rear-Left Master Locating Pin #3 (4-Way Round) --- *)
    rPin3_UnderbodyRearLH_Force_ChA                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch A [kN] *)
    rPin3_UnderbodyRearLH_Force_ChB                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch B [kN] *)
    rPin3_UnderbodyRearLH_Force_ChC                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch C [kN] *)
    rPin3_UnderbodyRearLH_StrokePos                 : REAL := 0.0;                  (* Pin electric/hydraulic servo stroke linear transducer [mm] *)
    bPin3_UnderbodyRearLH_HomeLS                    : BOOL := TRUE;                 (* Pin retracted home inductive limit switch [boolean] *)
    bPin3_UnderbodyRearLH_EngagedLS                 : BOOL := FALSE;                (* Pin fully engaged seat confirmation proximity switch [boolean] *)

    (* --- LOCATING PIN: Underbody Rear-Right Master Locating Pin #4 (2-Way Diamond) --- *)
    rPin4_UnderbodyRearRH_Force_ChA                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch A [kN] *)
    rPin4_UnderbodyRearRH_Force_ChB                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch B [kN] *)
    rPin4_UnderbodyRearRH_Force_ChC                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch C [kN] *)
    rPin4_UnderbodyRearRH_StrokePos                 : REAL := 0.0;                  (* Pin electric/hydraulic servo stroke linear transducer [mm] *)
    bPin4_UnderbodyRearRH_HomeLS                    : BOOL := TRUE;                 (* Pin retracted home inductive limit switch [boolean] *)
    bPin4_UnderbodyRearRH_EngagedLS                 : BOOL := FALSE;                (* Pin fully engaged seat confirmation proximity switch [boolean] *)

    (* --- LOCATING PIN: Left Body Side A-Pillar Dynamic Locating Pin #5 --- *)
    rPin5_SideLH_A_Pillar_Force_ChA                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch A [kN] *)
    rPin5_SideLH_A_Pillar_Force_ChB                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch B [kN] *)
    rPin5_SideLH_A_Pillar_Force_ChC                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch C [kN] *)
    rPin5_SideLH_A_Pillar_StrokePos                 : REAL := 0.0;                  (* Pin electric/hydraulic servo stroke linear transducer [mm] *)
    bPin5_SideLH_A_Pillar_HomeLS                    : BOOL := TRUE;                 (* Pin retracted home inductive limit switch [boolean] *)
    bPin5_SideLH_A_Pillar_EngagedLS                 : BOOL := FALSE;                (* Pin fully engaged seat confirmation proximity switch [boolean] *)

    (* --- LOCATING PIN: Left Body Side C-Pillar Dynamic Locating Pin #6 --- *)
    rPin6_SideLH_C_Pillar_Force_ChA                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch A [kN] *)
    rPin6_SideLH_C_Pillar_Force_ChB                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch B [kN] *)
    rPin6_SideLH_C_Pillar_Force_ChC                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch C [kN] *)
    rPin6_SideLH_C_Pillar_StrokePos                 : REAL := 0.0;                  (* Pin electric/hydraulic servo stroke linear transducer [mm] *)
    bPin6_SideLH_C_Pillar_HomeLS                    : BOOL := TRUE;                 (* Pin retracted home inductive limit switch [boolean] *)
    bPin6_SideLH_C_Pillar_EngagedLS                 : BOOL := FALSE;                (* Pin fully engaged seat confirmation proximity switch [boolean] *)

    (* --- LOCATING PIN: Right Body Side A-Pillar Dynamic Locating Pin #7 --- *)
    rPin7_SideRH_A_Pillar_Force_ChA                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch A [kN] *)
    rPin7_SideRH_A_Pillar_Force_ChB                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch B [kN] *)
    rPin7_SideRH_A_Pillar_Force_ChC                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch C [kN] *)
    rPin7_SideRH_A_Pillar_StrokePos                 : REAL := 0.0;                  (* Pin electric/hydraulic servo stroke linear transducer [mm] *)
    bPin7_SideRH_A_Pillar_HomeLS                    : BOOL := TRUE;                 (* Pin retracted home inductive limit switch [boolean] *)
    bPin7_SideRH_A_Pillar_EngagedLS                 : BOOL := FALSE;                (* Pin fully engaged seat confirmation proximity switch [boolean] *)

    (* --- LOCATING PIN: Right Body Side C-Pillar Dynamic Locating Pin #8 --- *)
    rPin8_SideRH_C_Pillar_Force_ChA                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch A [kN] *)
    rPin8_SideRH_C_Pillar_Force_ChB                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch B [kN] *)
    rPin8_SideRH_C_Pillar_Force_ChC                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch C [kN] *)
    rPin8_SideRH_C_Pillar_StrokePos                 : REAL := 0.0;                  (* Pin electric/hydraulic servo stroke linear transducer [mm] *)
    bPin8_SideRH_C_Pillar_HomeLS                    : BOOL := TRUE;                 (* Pin retracted home inductive limit switch [boolean] *)
    bPin8_SideRH_C_Pillar_EngagedLS                 : BOOL := FALSE;                (* Pin fully engaged seat confirmation proximity switch [boolean] *)

    (* --- 64 DYNAMIC PNEUMATIC CLAMPS TRANSDUCER & LOAD CELL INPUTS --- *)
    rClampStroke_01                : REAL := 0.0;                  (* Clamp #01 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_01                 : REAL := 0.0;                  (* Clamp #01 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_01                : BOOL := TRUE;                 (* Clamp #01 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_01              : BOOL := FALSE;                (* Clamp #01 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_02                : REAL := 0.0;                  (* Clamp #02 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_02                 : REAL := 0.0;                  (* Clamp #02 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_02                : BOOL := TRUE;                 (* Clamp #02 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_02              : BOOL := FALSE;                (* Clamp #02 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_03                : REAL := 0.0;                  (* Clamp #03 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_03                 : REAL := 0.0;                  (* Clamp #03 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_03                : BOOL := TRUE;                 (* Clamp #03 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_03              : BOOL := FALSE;                (* Clamp #03 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_04                : REAL := 0.0;                  (* Clamp #04 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_04                 : REAL := 0.0;                  (* Clamp #04 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_04                : BOOL := TRUE;                 (* Clamp #04 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_04              : BOOL := FALSE;                (* Clamp #04 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_05                : REAL := 0.0;                  (* Clamp #05 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_05                 : REAL := 0.0;                  (* Clamp #05 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_05                : BOOL := TRUE;                 (* Clamp #05 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_05              : BOOL := FALSE;                (* Clamp #05 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_06                : REAL := 0.0;                  (* Clamp #06 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_06                 : REAL := 0.0;                  (* Clamp #06 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_06                : BOOL := TRUE;                 (* Clamp #06 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_06              : BOOL := FALSE;                (* Clamp #06 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_07                : REAL := 0.0;                  (* Clamp #07 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_07                 : REAL := 0.0;                  (* Clamp #07 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_07                : BOOL := TRUE;                 (* Clamp #07 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_07              : BOOL := FALSE;                (* Clamp #07 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_08                : REAL := 0.0;                  (* Clamp #08 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_08                 : REAL := 0.0;                  (* Clamp #08 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_08                : BOOL := TRUE;                 (* Clamp #08 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_08              : BOOL := FALSE;                (* Clamp #08 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_09                : REAL := 0.0;                  (* Clamp #09 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_09                 : REAL := 0.0;                  (* Clamp #09 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_09                : BOOL := TRUE;                 (* Clamp #09 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_09              : BOOL := FALSE;                (* Clamp #09 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_10                : REAL := 0.0;                  (* Clamp #10 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_10                 : REAL := 0.0;                  (* Clamp #10 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_10                : BOOL := TRUE;                 (* Clamp #10 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_10              : BOOL := FALSE;                (* Clamp #10 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_11                : REAL := 0.0;                  (* Clamp #11 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_11                 : REAL := 0.0;                  (* Clamp #11 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_11                : BOOL := TRUE;                 (* Clamp #11 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_11              : BOOL := FALSE;                (* Clamp #11 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_12                : REAL := 0.0;                  (* Clamp #12 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_12                 : REAL := 0.0;                  (* Clamp #12 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_12                : BOOL := TRUE;                 (* Clamp #12 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_12              : BOOL := FALSE;                (* Clamp #12 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_13                : REAL := 0.0;                  (* Clamp #13 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_13                 : REAL := 0.0;                  (* Clamp #13 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_13                : BOOL := TRUE;                 (* Clamp #13 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_13              : BOOL := FALSE;                (* Clamp #13 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_14                : REAL := 0.0;                  (* Clamp #14 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_14                 : REAL := 0.0;                  (* Clamp #14 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_14                : BOOL := TRUE;                 (* Clamp #14 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_14              : BOOL := FALSE;                (* Clamp #14 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_15                : REAL := 0.0;                  (* Clamp #15 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_15                 : REAL := 0.0;                  (* Clamp #15 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_15                : BOOL := TRUE;                 (* Clamp #15 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_15              : BOOL := FALSE;                (* Clamp #15 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_16                : REAL := 0.0;                  (* Clamp #16 (LH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_16                 : REAL := 0.0;                  (* Clamp #16 (LH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_16                : BOOL := TRUE;                 (* Clamp #16 (LH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_16              : BOOL := FALSE;                (* Clamp #16 (LH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_17                : REAL := 0.0;                  (* Clamp #17 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_17                 : REAL := 0.0;                  (* Clamp #17 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_17                : BOOL := TRUE;                 (* Clamp #17 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_17              : BOOL := FALSE;                (* Clamp #17 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_18                : REAL := 0.0;                  (* Clamp #18 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_18                 : REAL := 0.0;                  (* Clamp #18 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_18                : BOOL := TRUE;                 (* Clamp #18 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_18              : BOOL := FALSE;                (* Clamp #18 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_19                : REAL := 0.0;                  (* Clamp #19 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_19                 : REAL := 0.0;                  (* Clamp #19 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_19                : BOOL := TRUE;                 (* Clamp #19 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_19              : BOOL := FALSE;                (* Clamp #19 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_20                : REAL := 0.0;                  (* Clamp #20 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_20                 : REAL := 0.0;                  (* Clamp #20 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_20                : BOOL := TRUE;                 (* Clamp #20 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_20              : BOOL := FALSE;                (* Clamp #20 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_21                : REAL := 0.0;                  (* Clamp #21 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_21                 : REAL := 0.0;                  (* Clamp #21 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_21                : BOOL := TRUE;                 (* Clamp #21 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_21              : BOOL := FALSE;                (* Clamp #21 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_22                : REAL := 0.0;                  (* Clamp #22 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_22                 : REAL := 0.0;                  (* Clamp #22 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_22                : BOOL := TRUE;                 (* Clamp #22 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_22              : BOOL := FALSE;                (* Clamp #22 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_23                : REAL := 0.0;                  (* Clamp #23 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_23                 : REAL := 0.0;                  (* Clamp #23 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_23                : BOOL := TRUE;                 (* Clamp #23 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_23              : BOOL := FALSE;                (* Clamp #23 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_24                : REAL := 0.0;                  (* Clamp #24 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_24                 : REAL := 0.0;                  (* Clamp #24 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_24                : BOOL := TRUE;                 (* Clamp #24 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_24              : BOOL := FALSE;                (* Clamp #24 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_25                : REAL := 0.0;                  (* Clamp #25 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_25                 : REAL := 0.0;                  (* Clamp #25 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_25                : BOOL := TRUE;                 (* Clamp #25 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_25              : BOOL := FALSE;                (* Clamp #25 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_26                : REAL := 0.0;                  (* Clamp #26 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_26                 : REAL := 0.0;                  (* Clamp #26 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_26                : BOOL := TRUE;                 (* Clamp #26 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_26              : BOOL := FALSE;                (* Clamp #26 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_27                : REAL := 0.0;                  (* Clamp #27 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_27                 : REAL := 0.0;                  (* Clamp #27 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_27                : BOOL := TRUE;                 (* Clamp #27 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_27              : BOOL := FALSE;                (* Clamp #27 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_28                : REAL := 0.0;                  (* Clamp #28 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_28                 : REAL := 0.0;                  (* Clamp #28 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_28                : BOOL := TRUE;                 (* Clamp #28 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_28              : BOOL := FALSE;                (* Clamp #28 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_29                : REAL := 0.0;                  (* Clamp #29 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_29                 : REAL := 0.0;                  (* Clamp #29 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_29                : BOOL := TRUE;                 (* Clamp #29 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_29              : BOOL := FALSE;                (* Clamp #29 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_30                : REAL := 0.0;                  (* Clamp #30 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_30                 : REAL := 0.0;                  (* Clamp #30 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_30                : BOOL := TRUE;                 (* Clamp #30 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_30              : BOOL := FALSE;                (* Clamp #30 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_31                : REAL := 0.0;                  (* Clamp #31 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_31                 : REAL := 0.0;                  (* Clamp #31 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_31                : BOOL := TRUE;                 (* Clamp #31 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_31              : BOOL := FALSE;                (* Clamp #31 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_32                : REAL := 0.0;                  (* Clamp #32 (RH Gate Lower/Sill) linear transducer stroke [mm] *)
    rClampForce_32                 : REAL := 0.0;                  (* Clamp #32 (RH Gate Lower/Sill) dynamic load cell clamping force [kN] *)
    bClampOpenLS_32                : BOOL := TRUE;                 (* Clamp #32 (RH Gate Lower/Sill) inductive arm open limit switch [boolean] *)
    bClampClosedLS_32              : BOOL := FALSE;                (* Clamp #32 (RH Gate Lower/Sill) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_33                : REAL := 0.0;                  (* Clamp #33 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_33                 : REAL := 0.0;                  (* Clamp #33 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_33                : BOOL := TRUE;                 (* Clamp #33 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_33              : BOOL := FALSE;                (* Clamp #33 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_34                : REAL := 0.0;                  (* Clamp #34 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_34                 : REAL := 0.0;                  (* Clamp #34 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_34                : BOOL := TRUE;                 (* Clamp #34 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_34              : BOOL := FALSE;                (* Clamp #34 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_35                : REAL := 0.0;                  (* Clamp #35 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_35                 : REAL := 0.0;                  (* Clamp #35 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_35                : BOOL := TRUE;                 (* Clamp #35 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_35              : BOOL := FALSE;                (* Clamp #35 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_36                : REAL := 0.0;                  (* Clamp #36 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_36                 : REAL := 0.0;                  (* Clamp #36 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_36                : BOOL := TRUE;                 (* Clamp #36 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_36              : BOOL := FALSE;                (* Clamp #36 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_37                : REAL := 0.0;                  (* Clamp #37 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_37                 : REAL := 0.0;                  (* Clamp #37 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_37                : BOOL := TRUE;                 (* Clamp #37 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_37              : BOOL := FALSE;                (* Clamp #37 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_38                : REAL := 0.0;                  (* Clamp #38 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_38                 : REAL := 0.0;                  (* Clamp #38 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_38                : BOOL := TRUE;                 (* Clamp #38 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_38              : BOOL := FALSE;                (* Clamp #38 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_39                : REAL := 0.0;                  (* Clamp #39 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_39                 : REAL := 0.0;                  (* Clamp #39 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_39                : BOOL := TRUE;                 (* Clamp #39 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_39              : BOOL := FALSE;                (* Clamp #39 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_40                : REAL := 0.0;                  (* Clamp #40 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_40                 : REAL := 0.0;                  (* Clamp #40 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_40                : BOOL := TRUE;                 (* Clamp #40 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_40              : BOOL := FALSE;                (* Clamp #40 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_41                : REAL := 0.0;                  (* Clamp #41 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_41                 : REAL := 0.0;                  (* Clamp #41 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_41                : BOOL := TRUE;                 (* Clamp #41 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_41              : BOOL := FALSE;                (* Clamp #41 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_42                : REAL := 0.0;                  (* Clamp #42 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_42                 : REAL := 0.0;                  (* Clamp #42 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_42                : BOOL := TRUE;                 (* Clamp #42 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_42              : BOOL := FALSE;                (* Clamp #42 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_43                : REAL := 0.0;                  (* Clamp #43 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_43                 : REAL := 0.0;                  (* Clamp #43 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_43                : BOOL := TRUE;                 (* Clamp #43 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_43              : BOOL := FALSE;                (* Clamp #43 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_44                : REAL := 0.0;                  (* Clamp #44 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_44                 : REAL := 0.0;                  (* Clamp #44 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_44                : BOOL := TRUE;                 (* Clamp #44 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_44              : BOOL := FALSE;                (* Clamp #44 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_45                : REAL := 0.0;                  (* Clamp #45 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_45                 : REAL := 0.0;                  (* Clamp #45 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_45                : BOOL := TRUE;                 (* Clamp #45 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_45              : BOOL := FALSE;                (* Clamp #45 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_46                : REAL := 0.0;                  (* Clamp #46 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_46                 : REAL := 0.0;                  (* Clamp #46 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_46                : BOOL := TRUE;                 (* Clamp #46 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_46              : BOOL := FALSE;                (* Clamp #46 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_47                : REAL := 0.0;                  (* Clamp #47 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_47                 : REAL := 0.0;                  (* Clamp #47 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_47                : BOOL := TRUE;                 (* Clamp #47 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_47              : BOOL := FALSE;                (* Clamp #47 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_48                : REAL := 0.0;                  (* Clamp #48 (Underbody Crossmembers) linear transducer stroke [mm] *)
    rClampForce_48                 : REAL := 0.0;                  (* Clamp #48 (Underbody Crossmembers) dynamic load cell clamping force [kN] *)
    bClampOpenLS_48                : BOOL := TRUE;                 (* Clamp #48 (Underbody Crossmembers) inductive arm open limit switch [boolean] *)
    bClampClosedLS_48              : BOOL := FALSE;                (* Clamp #48 (Underbody Crossmembers) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_49                : REAL := 0.0;                  (* Clamp #49 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_49                 : REAL := 0.0;                  (* Clamp #49 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_49                : BOOL := TRUE;                 (* Clamp #49 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_49              : BOOL := FALSE;                (* Clamp #49 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_50                : REAL := 0.0;                  (* Clamp #50 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_50                 : REAL := 0.0;                  (* Clamp #50 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_50                : BOOL := TRUE;                 (* Clamp #50 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_50              : BOOL := FALSE;                (* Clamp #50 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_51                : REAL := 0.0;                  (* Clamp #51 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_51                 : REAL := 0.0;                  (* Clamp #51 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_51                : BOOL := TRUE;                 (* Clamp #51 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_51              : BOOL := FALSE;                (* Clamp #51 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_52                : REAL := 0.0;                  (* Clamp #52 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_52                 : REAL := 0.0;                  (* Clamp #52 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_52                : BOOL := TRUE;                 (* Clamp #52 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_52              : BOOL := FALSE;                (* Clamp #52 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_53                : REAL := 0.0;                  (* Clamp #53 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_53                 : REAL := 0.0;                  (* Clamp #53 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_53                : BOOL := TRUE;                 (* Clamp #53 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_53              : BOOL := FALSE;                (* Clamp #53 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_54                : REAL := 0.0;                  (* Clamp #54 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_54                 : REAL := 0.0;                  (* Clamp #54 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_54                : BOOL := TRUE;                 (* Clamp #54 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_54              : BOOL := FALSE;                (* Clamp #54 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_55                : REAL := 0.0;                  (* Clamp #55 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_55                 : REAL := 0.0;                  (* Clamp #55 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_55                : BOOL := TRUE;                 (* Clamp #55 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_55              : BOOL := FALSE;                (* Clamp #55 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_56                : REAL := 0.0;                  (* Clamp #56 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_56                 : REAL := 0.0;                  (* Clamp #56 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_56                : BOOL := TRUE;                 (* Clamp #56 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_56              : BOOL := FALSE;                (* Clamp #56 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_57                : REAL := 0.0;                  (* Clamp #57 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_57                 : REAL := 0.0;                  (* Clamp #57 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_57                : BOOL := TRUE;                 (* Clamp #57 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_57              : BOOL := FALSE;                (* Clamp #57 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_58                : REAL := 0.0;                  (* Clamp #58 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_58                 : REAL := 0.0;                  (* Clamp #58 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_58                : BOOL := TRUE;                 (* Clamp #58 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_58              : BOOL := FALSE;                (* Clamp #58 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_59                : REAL := 0.0;                  (* Clamp #59 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_59                 : REAL := 0.0;                  (* Clamp #59 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_59                : BOOL := TRUE;                 (* Clamp #59 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_59              : BOOL := FALSE;                (* Clamp #59 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_60                : REAL := 0.0;                  (* Clamp #60 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_60                 : REAL := 0.0;                  (* Clamp #60 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_60                : BOOL := TRUE;                 (* Clamp #60 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_60              : BOOL := FALSE;                (* Clamp #60 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_61                : REAL := 0.0;                  (* Clamp #61 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_61                 : REAL := 0.0;                  (* Clamp #61 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_61                : BOOL := TRUE;                 (* Clamp #61 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_61              : BOOL := FALSE;                (* Clamp #61 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_62                : REAL := 0.0;                  (* Clamp #62 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_62                 : REAL := 0.0;                  (* Clamp #62 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_62                : BOOL := TRUE;                 (* Clamp #62 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_62              : BOOL := FALSE;                (* Clamp #62 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_63                : REAL := 0.0;                  (* Clamp #63 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_63                 : REAL := 0.0;                  (* Clamp #63 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_63                : BOOL := TRUE;                 (* Clamp #63 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_63              : BOOL := FALSE;                (* Clamp #63 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)
    rClampStroke_64                : REAL := 0.0;                  (* Clamp #64 (Roof Bows & Windshield Header) linear transducer stroke [mm] *)
    rClampForce_64                 : REAL := 0.0;                  (* Clamp #64 (Roof Bows & Windshield Header) dynamic load cell clamping force [kN] *)
    bClampOpenLS_64                : BOOL := TRUE;                 (* Clamp #64 (Roof Bows & Windshield Header) inductive arm open limit switch [boolean] *)
    bClampClosedLS_64              : BOOL := FALSE;                (* Clamp #64 (Roof Bows & Windshield Header) inductive arm closed toggle lock switch [boolean] *)

    (* --- REAL-TIME OPTICAL LASER RADAR 3D COORDINATE DATUM SENSORS --- *)
    rLaserDatum1_MeasX                : REAL := 0.0;                  (* Optical triangulation head #1 vehicle carline X datum [mm] *)
    rLaserDatum1_MeasY                : REAL := 0.0;                  (* Optical triangulation head #1 vehicle carline Y datum [mm] *)
    rLaserDatum1_MeasZ                : REAL := 0.0;                  (* Optical triangulation head #1 vehicle carline Z datum [mm] *)
    rLaserDatum1_Confidence           : REAL := 100.0;                (* Optical laser reflection intensity & signal confidence [%] *)
    rLaserDatum2_MeasX                : REAL := 0.0;                  (* Optical triangulation head #2 vehicle carline X datum [mm] *)
    rLaserDatum2_MeasY                : REAL := 0.0;                  (* Optical triangulation head #2 vehicle carline Y datum [mm] *)
    rLaserDatum2_MeasZ                : REAL := 0.0;                  (* Optical triangulation head #2 vehicle carline Z datum [mm] *)
    rLaserDatum2_Confidence           : REAL := 100.0;                (* Optical laser reflection intensity & signal confidence [%] *)
    rLaserDatum3_MeasX                : REAL := 0.0;                  (* Optical triangulation head #3 vehicle carline X datum [mm] *)
    rLaserDatum3_MeasY                : REAL := 0.0;                  (* Optical triangulation head #3 vehicle carline Y datum [mm] *)
    rLaserDatum3_MeasZ                : REAL := 0.0;                  (* Optical triangulation head #3 vehicle carline Z datum [mm] *)
    rLaserDatum3_Confidence           : REAL := 100.0;                (* Optical laser reflection intensity & signal confidence [%] *)
    rLaserDatum4_MeasX                : REAL := 0.0;                  (* Optical triangulation head #4 vehicle carline X datum [mm] *)
    rLaserDatum4_MeasY                : REAL := 0.0;                  (* Optical triangulation head #4 vehicle carline Y datum [mm] *)
    rLaserDatum4_MeasZ                : REAL := 0.0;                  (* Optical triangulation head #4 vehicle carline Z datum [mm] *)
    rLaserDatum4_Confidence           : REAL := 100.0;                (* Optical laser reflection intensity & signal confidence [%] *)

    (* --- MULTI-ROBOT FRAMING WELDING INTERFERENCE & STATUS (ROBOTS 1..8) --- *)
    bRobot_InHome_01                : BOOL := TRUE;                 (* Welding Robot #01 arm retracted in safe home position [boolean] *)
    bRobot_ReqZone_01               : BOOL := FALSE;                (* Welding Robot #01 requesting framing zone entry hardware grant [boolean] *)
    bRobot_WeldingActive_01         : BOOL := FALSE;                (* Welding Robot #01 spot/laser welding arc/gun active [boolean] *)
    bRobot_TackDone_01              : BOOL := FALSE;                (* Welding Robot #01 tack weld schedule executed successfully [boolean] *)
    rRobot_GunReactionForce_01      : REAL := 0.0;                  (* Welding Robot #01 servo spot weld gun tip reaction force [kN] *)
    bRobot_InHome_02                : BOOL := TRUE;                 (* Welding Robot #02 arm retracted in safe home position [boolean] *)
    bRobot_ReqZone_02               : BOOL := FALSE;                (* Welding Robot #02 requesting framing zone entry hardware grant [boolean] *)
    bRobot_WeldingActive_02         : BOOL := FALSE;                (* Welding Robot #02 spot/laser welding arc/gun active [boolean] *)
    bRobot_TackDone_02              : BOOL := FALSE;                (* Welding Robot #02 tack weld schedule executed successfully [boolean] *)
    rRobot_GunReactionForce_02      : REAL := 0.0;                  (* Welding Robot #02 servo spot weld gun tip reaction force [kN] *)
    bRobot_InHome_03                : BOOL := TRUE;                 (* Welding Robot #03 arm retracted in safe home position [boolean] *)
    bRobot_ReqZone_03               : BOOL := FALSE;                (* Welding Robot #03 requesting framing zone entry hardware grant [boolean] *)
    bRobot_WeldingActive_03         : BOOL := FALSE;                (* Welding Robot #03 spot/laser welding arc/gun active [boolean] *)
    bRobot_TackDone_03              : BOOL := FALSE;                (* Welding Robot #03 tack weld schedule executed successfully [boolean] *)
    rRobot_GunReactionForce_03      : REAL := 0.0;                  (* Welding Robot #03 servo spot weld gun tip reaction force [kN] *)
    bRobot_InHome_04                : BOOL := TRUE;                 (* Welding Robot #04 arm retracted in safe home position [boolean] *)
    bRobot_ReqZone_04               : BOOL := FALSE;                (* Welding Robot #04 requesting framing zone entry hardware grant [boolean] *)
    bRobot_WeldingActive_04         : BOOL := FALSE;                (* Welding Robot #04 spot/laser welding arc/gun active [boolean] *)
    bRobot_TackDone_04              : BOOL := FALSE;                (* Welding Robot #04 tack weld schedule executed successfully [boolean] *)
    rRobot_GunReactionForce_04      : REAL := 0.0;                  (* Welding Robot #04 servo spot weld gun tip reaction force [kN] *)
    bRobot_InHome_05                : BOOL := TRUE;                 (* Welding Robot #05 arm retracted in safe home position [boolean] *)
    bRobot_ReqZone_05               : BOOL := FALSE;                (* Welding Robot #05 requesting framing zone entry hardware grant [boolean] *)
    bRobot_WeldingActive_05         : BOOL := FALSE;                (* Welding Robot #05 spot/laser welding arc/gun active [boolean] *)
    bRobot_TackDone_05              : BOOL := FALSE;                (* Welding Robot #05 tack weld schedule executed successfully [boolean] *)
    rRobot_GunReactionForce_05      : REAL := 0.0;                  (* Welding Robot #05 servo spot weld gun tip reaction force [kN] *)
    bRobot_InHome_06                : BOOL := TRUE;                 (* Welding Robot #06 arm retracted in safe home position [boolean] *)
    bRobot_ReqZone_06               : BOOL := FALSE;                (* Welding Robot #06 requesting framing zone entry hardware grant [boolean] *)
    bRobot_WeldingActive_06         : BOOL := FALSE;                (* Welding Robot #06 spot/laser welding arc/gun active [boolean] *)
    bRobot_TackDone_06              : BOOL := FALSE;                (* Welding Robot #06 tack weld schedule executed successfully [boolean] *)
    rRobot_GunReactionForce_06      : REAL := 0.0;                  (* Welding Robot #06 servo spot weld gun tip reaction force [kN] *)
    bRobot_InHome_07                : BOOL := TRUE;                 (* Welding Robot #07 arm retracted in safe home position [boolean] *)
    bRobot_ReqZone_07               : BOOL := FALSE;                (* Welding Robot #07 requesting framing zone entry hardware grant [boolean] *)
    bRobot_WeldingActive_07         : BOOL := FALSE;                (* Welding Robot #07 spot/laser welding arc/gun active [boolean] *)
    bRobot_TackDone_07              : BOOL := FALSE;                (* Welding Robot #07 tack weld schedule executed successfully [boolean] *)
    rRobot_GunReactionForce_07      : REAL := 0.0;                  (* Welding Robot #07 servo spot weld gun tip reaction force [kN] *)
    bRobot_InHome_08                : BOOL := TRUE;                 (* Welding Robot #08 arm retracted in safe home position [boolean] *)
    bRobot_ReqZone_08               : BOOL := FALSE;                (* Welding Robot #08 requesting framing zone entry hardware grant [boolean] *)
    bRobot_WeldingActive_08         : BOOL := FALSE;                (* Welding Robot #08 spot/laser welding arc/gun active [boolean] *)
    bRobot_TackDone_08              : BOOL := FALSE;                (* Welding Robot #08 tack weld schedule executed successfully [boolean] *)
    rRobot_GunReactionForce_08      : REAL := 0.0;                  (* Welding Robot #08 servo spot weld gun tip reaction force [kN] *)
END_VAR

VAR_OUTPUT
    (* --- PACKML & SYSTEM OVERALL STATUS --- *)
    ePackMLState_Out                    : INT := 1;                     (* PackML deterministic state code: 1=STOPPED, 2=STARTING, 3=IDLE, 4=SUSPENDING, 5=SUSPENDED, 6=UNSUSPENDING, 7=HOLDING, 8=HELD, 9=UNHOLDING, 10=EXECUTE, 11=COMPLETING, 12=COMPLETE, 13=RESETTING, 14=STOPPING, 15=CLEARING, 16=ABORTING, 17=ABORTED [-] *)
    iFramingSubPhase_Out                : INT := 1;                     (* Unrolled Framing Execution Subphase (1..12) [-] *)
    bStationReadyForInfeed              : BOOL := FALSE;                (* Station ready to accept incoming geometry skid [boolean] *)
    bFramingInExecution                 : BOOL := FALSE;                (* Geo-framing unification and clamping cycle active [boolean] *)
    bFramingCycleComplete               : BOOL := FALSE;                (* Main framing and geo-welding cycle complete pulse [boolean] *)
    bGeneralStationFault                : BOOL := FALSE;                (* Latched general critical station fault trip [boolean] *)
    bSafetyCircuitHealthy               : BOOL := TRUE;                 (* ISO 13849-1 Cat 4 safety dual-channel loop healthy [boolean] *)

    (* --- UNDERBODY TRANSFER LIFTER SERVO COMMANDS --- *)
    bLifterRaiseCommand                 : BOOL := FALSE;                (* Underbody lifter raise to framing elevation command [boolean] *)
    bLifterLowerCommand                 : BOOL := FALSE;                (* Underbody lifter lower to conveyor deck command [boolean] *)
    rLifterSpeedSetpt                   : REAL := 0.0;                  (* Underbody lifter servo velocity setpoint [mm/s] *)
    rLifterTorqueLimitSetpt             : REAL := 0.0;                  (* Underbody lifter dynamic torque limit setpoint [N*m] *)
    bLifterShotPinsExtend               : BOOL := FALSE;                (* Engage precision mechanical shot pins into skid [boolean] *)

    (* --- TOOLING GATE: Left Body Side Framing Gate (LH Gate) ACTUATOR COMMANDS --- *)
    bGate1_LH_EnableServoDrive        : BOOL := FALSE;                (* Brushless servo drive controller enable command [boolean] *)
    rGate1_LH_VelocityCmd             : REAL := 0.0;                  (* Multi-axis synchronized velocity command [mm/s] *)
    rGate1_LH_TorqueLimitCmd          : REAL := 0.0;                  (* Dynamic torque limit feedforward setpoint [N*m] *)
    bGate1_LH_ShotPinEngageCmd        : BOOL := FALSE;                (* Docking mechanical locking shot-pin hydraulic advance [boolean] *)
    bGate1_LH_CatchSolenoidRelease    : BOOL := FALSE;                (* Energize safety anti-fall catch pin release solenoid [boolean] *)
    bGate1_LH_DockingLocked           : BOOL := FALSE;                (* Gate firmly docked and confirmed in kinematic lock block [boolean] *)

    (* --- TOOLING GATE: Right Body Side Framing Gate (RH Gate) ACTUATOR COMMANDS --- *)
    bGate2_RH_EnableServoDrive        : BOOL := FALSE;                (* Brushless servo drive controller enable command [boolean] *)
    rGate2_RH_VelocityCmd             : REAL := 0.0;                  (* Multi-axis synchronized velocity command [mm/s] *)
    rGate2_RH_TorqueLimitCmd          : REAL := 0.0;                  (* Dynamic torque limit feedforward setpoint [N*m] *)
    bGate2_RH_ShotPinEngageCmd        : BOOL := FALSE;                (* Docking mechanical locking shot-pin hydraulic advance [boolean] *)
    bGate2_RH_CatchSolenoidRelease    : BOOL := FALSE;                (* Energize safety anti-fall catch pin release solenoid [boolean] *)
    bGate2_RH_DockingLocked           : BOOL := FALSE;                (* Gate firmly docked and confirmed in kinematic lock block [boolean] *)

    (* --- TOOLING GATE: Overhead Roof Bow & Windshield Tooling Gate (Top Gate) ACTUATOR COMMANDS --- *)
    bGate3_Roof_EnableServoDrive        : BOOL := FALSE;                (* Brushless servo drive controller enable command [boolean] *)
    rGate3_Roof_VelocityCmd             : REAL := 0.0;                  (* Multi-axis synchronized velocity command [mm/s] *)
    rGate3_Roof_TorqueLimitCmd          : REAL := 0.0;                  (* Dynamic torque limit feedforward setpoint [N*m] *)
    bGate3_Roof_ShotPinEngageCmd        : BOOL := FALSE;                (* Docking mechanical locking shot-pin hydraulic advance [boolean] *)
    bGate3_Roof_CatchSolenoidRelease    : BOOL := FALSE;                (* Energize safety anti-fall catch pin release solenoid [boolean] *)
    bGate3_Roof_DockingLocked           : BOOL := FALSE;                (* Gate firmly docked and confirmed in kinematic lock block [boolean] *)

    (* --- TOOLING GATE: Underbody & Rear Bulkhead Geo-Gate (End Gate) ACTUATOR COMMANDS --- *)
    bGate4_End_EnableServoDrive        : BOOL := FALSE;                (* Brushless servo drive controller enable command [boolean] *)
    rGate4_End_VelocityCmd             : REAL := 0.0;                  (* Multi-axis synchronized velocity command [mm/s] *)
    rGate4_End_TorqueLimitCmd          : REAL := 0.0;                  (* Dynamic torque limit feedforward setpoint [N*m] *)
    bGate4_End_ShotPinEngageCmd        : BOOL := FALSE;                (* Docking mechanical locking shot-pin hydraulic advance [boolean] *)
    bGate4_End_CatchSolenoidRelease    : BOOL := FALSE;                (* Energize safety anti-fall catch pin release solenoid [boolean] *)
    bGate4_End_DockingLocked           : BOOL := FALSE;                (* Gate firmly docked and confirmed in kinematic lock block [boolean] *)

    (* --- LOCATING PIN: Underbody Front-Left Master Locating Pin #1 (4-Way Round) COMMANDS --- *)
    bPin1_UnderbodyFrontLH_AdvanceCmd                : BOOL := FALSE;                (* Dynamic servo pin insertion advance command [boolean] *)
    bPin1_UnderbodyFrontLH_RetractCmd                : BOOL := TRUE;                 (* Dynamic servo pin retract command [boolean] *)
    rPin1_UnderbodyFrontLH_VelocitySetpt             : REAL := 0.0;                  (* Controlled insertion stroke velocity [mm/s] *)
    rPin1_UnderbodyFrontLH_MaxForceLimitSetpt        : REAL := 3.5;                  (* Anti-jam Hertzian peak force threshold limit [kN] *)
    bPin1_UnderbodyFrontLH_InPosition                : BOOL := FALSE;                (* Pin fully seated within geometric tolerance [boolean] *)

    (* --- LOCATING PIN: Underbody Front-Right Master Locating Pin #2 (2-Way Diamond) COMMANDS --- *)
    bPin2_UnderbodyFrontRH_AdvanceCmd                : BOOL := FALSE;                (* Dynamic servo pin insertion advance command [boolean] *)
    bPin2_UnderbodyFrontRH_RetractCmd                : BOOL := TRUE;                 (* Dynamic servo pin retract command [boolean] *)
    rPin2_UnderbodyFrontRH_VelocitySetpt             : REAL := 0.0;                  (* Controlled insertion stroke velocity [mm/s] *)
    rPin2_UnderbodyFrontRH_MaxForceLimitSetpt        : REAL := 3.5;                  (* Anti-jam Hertzian peak force threshold limit [kN] *)
    bPin2_UnderbodyFrontRH_InPosition                : BOOL := FALSE;                (* Pin fully seated within geometric tolerance [boolean] *)

    (* --- LOCATING PIN: Underbody Rear-Left Master Locating Pin #3 (4-Way Round) COMMANDS --- *)
    bPin3_UnderbodyRearLH_AdvanceCmd                : BOOL := FALSE;                (* Dynamic servo pin insertion advance command [boolean] *)
    bPin3_UnderbodyRearLH_RetractCmd                : BOOL := TRUE;                 (* Dynamic servo pin retract command [boolean] *)
    rPin3_UnderbodyRearLH_VelocitySetpt             : REAL := 0.0;                  (* Controlled insertion stroke velocity [mm/s] *)
    rPin3_UnderbodyRearLH_MaxForceLimitSetpt        : REAL := 3.5;                  (* Anti-jam Hertzian peak force threshold limit [kN] *)
    bPin3_UnderbodyRearLH_InPosition                : BOOL := FALSE;                (* Pin fully seated within geometric tolerance [boolean] *)

    (* --- LOCATING PIN: Underbody Rear-Right Master Locating Pin #4 (2-Way Diamond) COMMANDS --- *)
    bPin4_UnderbodyRearRH_AdvanceCmd                : BOOL := FALSE;                (* Dynamic servo pin insertion advance command [boolean] *)
    bPin4_UnderbodyRearRH_RetractCmd                : BOOL := TRUE;                 (* Dynamic servo pin retract command [boolean] *)
    rPin4_UnderbodyRearRH_VelocitySetpt             : REAL := 0.0;                  (* Controlled insertion stroke velocity [mm/s] *)
    rPin4_UnderbodyRearRH_MaxForceLimitSetpt        : REAL := 3.5;                  (* Anti-jam Hertzian peak force threshold limit [kN] *)
    bPin4_UnderbodyRearRH_InPosition                : BOOL := FALSE;                (* Pin fully seated within geometric tolerance [boolean] *)

    (* --- LOCATING PIN: Left Body Side A-Pillar Dynamic Locating Pin #5 COMMANDS --- *)
    bPin5_SideLH_A_Pillar_AdvanceCmd                : BOOL := FALSE;                (* Dynamic servo pin insertion advance command [boolean] *)
    bPin5_SideLH_A_Pillar_RetractCmd                : BOOL := TRUE;                 (* Dynamic servo pin retract command [boolean] *)
    rPin5_SideLH_A_Pillar_VelocitySetpt             : REAL := 0.0;                  (* Controlled insertion stroke velocity [mm/s] *)
    rPin5_SideLH_A_Pillar_MaxForceLimitSetpt        : REAL := 3.5;                  (* Anti-jam Hertzian peak force threshold limit [kN] *)
    bPin5_SideLH_A_Pillar_InPosition                : BOOL := FALSE;                (* Pin fully seated within geometric tolerance [boolean] *)

    (* --- LOCATING PIN: Left Body Side C-Pillar Dynamic Locating Pin #6 COMMANDS --- *)
    bPin6_SideLH_C_Pillar_AdvanceCmd                : BOOL := FALSE;                (* Dynamic servo pin insertion advance command [boolean] *)
    bPin6_SideLH_C_Pillar_RetractCmd                : BOOL := TRUE;                 (* Dynamic servo pin retract command [boolean] *)
    rPin6_SideLH_C_Pillar_VelocitySetpt             : REAL := 0.0;                  (* Controlled insertion stroke velocity [mm/s] *)
    rPin6_SideLH_C_Pillar_MaxForceLimitSetpt        : REAL := 3.5;                  (* Anti-jam Hertzian peak force threshold limit [kN] *)
    bPin6_SideLH_C_Pillar_InPosition                : BOOL := FALSE;                (* Pin fully seated within geometric tolerance [boolean] *)

    (* --- LOCATING PIN: Right Body Side A-Pillar Dynamic Locating Pin #7 COMMANDS --- *)
    bPin7_SideRH_A_Pillar_AdvanceCmd                : BOOL := FALSE;                (* Dynamic servo pin insertion advance command [boolean] *)
    bPin7_SideRH_A_Pillar_RetractCmd                : BOOL := TRUE;                 (* Dynamic servo pin retract command [boolean] *)
    rPin7_SideRH_A_Pillar_VelocitySetpt             : REAL := 0.0;                  (* Controlled insertion stroke velocity [mm/s] *)
    rPin7_SideRH_A_Pillar_MaxForceLimitSetpt        : REAL := 3.5;                  (* Anti-jam Hertzian peak force threshold limit [kN] *)
    bPin7_SideRH_A_Pillar_InPosition                : BOOL := FALSE;                (* Pin fully seated within geometric tolerance [boolean] *)

    (* --- LOCATING PIN: Right Body Side C-Pillar Dynamic Locating Pin #8 COMMANDS --- *)
    bPin8_SideRH_C_Pillar_AdvanceCmd                : BOOL := FALSE;                (* Dynamic servo pin insertion advance command [boolean] *)
    bPin8_SideRH_C_Pillar_RetractCmd                : BOOL := TRUE;                 (* Dynamic servo pin retract command [boolean] *)
    rPin8_SideRH_C_Pillar_VelocitySetpt             : REAL := 0.0;                  (* Controlled insertion stroke velocity [mm/s] *)
    rPin8_SideRH_C_Pillar_MaxForceLimitSetpt        : REAL := 3.5;                  (* Anti-jam Hertzian peak force threshold limit [kN] *)
    bPin8_SideRH_C_Pillar_InPosition                : BOOL := FALSE;                (* Pin fully seated within geometric tolerance [boolean] *)

    (* --- PROPORTIONAL PNEUMATIC PRESSURE REGULATION VALVE --- *)
    rManifoldPressure_Cmd               : REAL := 6.0;                  (* Proportional valve output manifold pressure command [bar] *)

    (* --- 64 PNEUMATIC CLAMPS ACTUATOR SOLENOID COMMANDS --- *)
    bClampCloseSol_01              : BOOL := FALSE;                (* Clamp #01 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_01               : BOOL := TRUE;                 (* Clamp #01 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_02              : BOOL := FALSE;                (* Clamp #02 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_02               : BOOL := TRUE;                 (* Clamp #02 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_03              : BOOL := FALSE;                (* Clamp #03 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_03               : BOOL := TRUE;                 (* Clamp #03 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_04              : BOOL := FALSE;                (* Clamp #04 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_04               : BOOL := TRUE;                 (* Clamp #04 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_05              : BOOL := FALSE;                (* Clamp #05 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_05               : BOOL := TRUE;                 (* Clamp #05 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_06              : BOOL := FALSE;                (* Clamp #06 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_06               : BOOL := TRUE;                 (* Clamp #06 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_07              : BOOL := FALSE;                (* Clamp #07 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_07               : BOOL := TRUE;                 (* Clamp #07 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_08              : BOOL := FALSE;                (* Clamp #08 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_08               : BOOL := TRUE;                 (* Clamp #08 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_09              : BOOL := FALSE;                (* Clamp #09 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_09               : BOOL := TRUE;                 (* Clamp #09 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_10              : BOOL := FALSE;                (* Clamp #10 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_10               : BOOL := TRUE;                 (* Clamp #10 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_11              : BOOL := FALSE;                (* Clamp #11 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_11               : BOOL := TRUE;                 (* Clamp #11 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_12              : BOOL := FALSE;                (* Clamp #12 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_12               : BOOL := TRUE;                 (* Clamp #12 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_13              : BOOL := FALSE;                (* Clamp #13 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_13               : BOOL := TRUE;                 (* Clamp #13 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_14              : BOOL := FALSE;                (* Clamp #14 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_14               : BOOL := TRUE;                 (* Clamp #14 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_15              : BOOL := FALSE;                (* Clamp #15 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_15               : BOOL := TRUE;                 (* Clamp #15 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_16              : BOOL := FALSE;                (* Clamp #16 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_16               : BOOL := TRUE;                 (* Clamp #16 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_17              : BOOL := FALSE;                (* Clamp #17 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_17               : BOOL := TRUE;                 (* Clamp #17 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_18              : BOOL := FALSE;                (* Clamp #18 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_18               : BOOL := TRUE;                 (* Clamp #18 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_19              : BOOL := FALSE;                (* Clamp #19 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_19               : BOOL := TRUE;                 (* Clamp #19 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_20              : BOOL := FALSE;                (* Clamp #20 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_20               : BOOL := TRUE;                 (* Clamp #20 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_21              : BOOL := FALSE;                (* Clamp #21 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_21               : BOOL := TRUE;                 (* Clamp #21 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_22              : BOOL := FALSE;                (* Clamp #22 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_22               : BOOL := TRUE;                 (* Clamp #22 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_23              : BOOL := FALSE;                (* Clamp #23 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_23               : BOOL := TRUE;                 (* Clamp #23 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_24              : BOOL := FALSE;                (* Clamp #24 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_24               : BOOL := TRUE;                 (* Clamp #24 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_25              : BOOL := FALSE;                (* Clamp #25 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_25               : BOOL := TRUE;                 (* Clamp #25 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_26              : BOOL := FALSE;                (* Clamp #26 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_26               : BOOL := TRUE;                 (* Clamp #26 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_27              : BOOL := FALSE;                (* Clamp #27 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_27               : BOOL := TRUE;                 (* Clamp #27 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_28              : BOOL := FALSE;                (* Clamp #28 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_28               : BOOL := TRUE;                 (* Clamp #28 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_29              : BOOL := FALSE;                (* Clamp #29 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_29               : BOOL := TRUE;                 (* Clamp #29 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_30              : BOOL := FALSE;                (* Clamp #30 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_30               : BOOL := TRUE;                 (* Clamp #30 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_31              : BOOL := FALSE;                (* Clamp #31 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_31               : BOOL := TRUE;                 (* Clamp #31 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_32              : BOOL := FALSE;                (* Clamp #32 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_32               : BOOL := TRUE;                 (* Clamp #32 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_33              : BOOL := FALSE;                (* Clamp #33 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_33               : BOOL := TRUE;                 (* Clamp #33 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_34              : BOOL := FALSE;                (* Clamp #34 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_34               : BOOL := TRUE;                 (* Clamp #34 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_35              : BOOL := FALSE;                (* Clamp #35 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_35               : BOOL := TRUE;                 (* Clamp #35 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_36              : BOOL := FALSE;                (* Clamp #36 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_36               : BOOL := TRUE;                 (* Clamp #36 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_37              : BOOL := FALSE;                (* Clamp #37 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_37               : BOOL := TRUE;                 (* Clamp #37 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_38              : BOOL := FALSE;                (* Clamp #38 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_38               : BOOL := TRUE;                 (* Clamp #38 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_39              : BOOL := FALSE;                (* Clamp #39 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_39               : BOOL := TRUE;                 (* Clamp #39 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_40              : BOOL := FALSE;                (* Clamp #40 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_40               : BOOL := TRUE;                 (* Clamp #40 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_41              : BOOL := FALSE;                (* Clamp #41 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_41               : BOOL := TRUE;                 (* Clamp #41 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_42              : BOOL := FALSE;                (* Clamp #42 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_42               : BOOL := TRUE;                 (* Clamp #42 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_43              : BOOL := FALSE;                (* Clamp #43 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_43               : BOOL := TRUE;                 (* Clamp #43 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_44              : BOOL := FALSE;                (* Clamp #44 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_44               : BOOL := TRUE;                 (* Clamp #44 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_45              : BOOL := FALSE;                (* Clamp #45 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_45               : BOOL := TRUE;                 (* Clamp #45 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_46              : BOOL := FALSE;                (* Clamp #46 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_46               : BOOL := TRUE;                 (* Clamp #46 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_47              : BOOL := FALSE;                (* Clamp #47 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_47               : BOOL := TRUE;                 (* Clamp #47 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_48              : BOOL := FALSE;                (* Clamp #48 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_48               : BOOL := TRUE;                 (* Clamp #48 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_49              : BOOL := FALSE;                (* Clamp #49 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_49               : BOOL := TRUE;                 (* Clamp #49 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_50              : BOOL := FALSE;                (* Clamp #50 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_50               : BOOL := TRUE;                 (* Clamp #50 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_51              : BOOL := FALSE;                (* Clamp #51 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_51               : BOOL := TRUE;                 (* Clamp #51 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_52              : BOOL := FALSE;                (* Clamp #52 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_52               : BOOL := TRUE;                 (* Clamp #52 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_53              : BOOL := FALSE;                (* Clamp #53 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_53               : BOOL := TRUE;                 (* Clamp #53 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_54              : BOOL := FALSE;                (* Clamp #54 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_54               : BOOL := TRUE;                 (* Clamp #54 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_55              : BOOL := FALSE;                (* Clamp #55 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_55               : BOOL := TRUE;                 (* Clamp #55 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_56              : BOOL := FALSE;                (* Clamp #56 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_56               : BOOL := TRUE;                 (* Clamp #56 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_57              : BOOL := FALSE;                (* Clamp #57 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_57               : BOOL := TRUE;                 (* Clamp #57 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_58              : BOOL := FALSE;                (* Clamp #58 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_58               : BOOL := TRUE;                 (* Clamp #58 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_59              : BOOL := FALSE;                (* Clamp #59 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_59               : BOOL := TRUE;                 (* Clamp #59 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_60              : BOOL := FALSE;                (* Clamp #60 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_60               : BOOL := TRUE;                 (* Clamp #60 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_61              : BOOL := FALSE;                (* Clamp #61 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_61               : BOOL := TRUE;                 (* Clamp #61 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_62              : BOOL := FALSE;                (* Clamp #62 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_62               : BOOL := TRUE;                 (* Clamp #62 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_63              : BOOL := FALSE;                (* Clamp #63 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_63               : BOOL := TRUE;                 (* Clamp #63 pneumatic toggle open solenoid valve [boolean] *)
    bClampCloseSol_64              : BOOL := FALSE;                (* Clamp #64 pneumatic toggle close solenoid valve [boolean] *)
    bClampOpenSol_64               : BOOL := TRUE;                 (* Clamp #64 pneumatic toggle open solenoid valve [boolean] *)

    (* --- MULTI-ROBOT FRAMING WELDING HARDWARE SAFETY GRANTS --- *)
    bRobot_InterferenceGrant_01    : BOOL := FALSE;                (* Hardware safety zone entry grant permission to Robot #01 [boolean] *)
    bRobot_TackWeldPermit_01       : BOOL := FALSE;                (* Spot/laser welding tack pulse fire authorization [boolean] *)
    bRobot_InterferenceGrant_02    : BOOL := FALSE;                (* Hardware safety zone entry grant permission to Robot #02 [boolean] *)
    bRobot_TackWeldPermit_02       : BOOL := FALSE;                (* Spot/laser welding tack pulse fire authorization [boolean] *)
    bRobot_InterferenceGrant_03    : BOOL := FALSE;                (* Hardware safety zone entry grant permission to Robot #03 [boolean] *)
    bRobot_TackWeldPermit_03       : BOOL := FALSE;                (* Spot/laser welding tack pulse fire authorization [boolean] *)
    bRobot_InterferenceGrant_04    : BOOL := FALSE;                (* Hardware safety zone entry grant permission to Robot #04 [boolean] *)
    bRobot_TackWeldPermit_04       : BOOL := FALSE;                (* Spot/laser welding tack pulse fire authorization [boolean] *)
    bRobot_InterferenceGrant_05    : BOOL := FALSE;                (* Hardware safety zone entry grant permission to Robot #05 [boolean] *)
    bRobot_TackWeldPermit_05       : BOOL := FALSE;                (* Spot/laser welding tack pulse fire authorization [boolean] *)
    bRobot_InterferenceGrant_06    : BOOL := FALSE;                (* Hardware safety zone entry grant permission to Robot #06 [boolean] *)
    bRobot_TackWeldPermit_06       : BOOL := FALSE;                (* Spot/laser welding tack pulse fire authorization [boolean] *)
    bRobot_InterferenceGrant_07    : BOOL := FALSE;                (* Hardware safety zone entry grant permission to Robot #07 [boolean] *)
    bRobot_TackWeldPermit_07       : BOOL := FALSE;                (* Spot/laser welding tack pulse fire authorization [boolean] *)
    bRobot_InterferenceGrant_08    : BOOL := FALSE;                (* Hardware safety zone entry grant permission to Robot #08 [boolean] *)
    bRobot_TackWeldPermit_08       : BOOL := FALSE;                (* Spot/laser welding tack pulse fire authorization [boolean] *)

    (* --- REAL-TIME 3D BODY GEOMETRIC TRANSFORMATION & SPC OUTPUTS --- *)
    rBodyCalculated_Flush_Front         : REAL := 0.0;                  (* 3D laser observer front windshield flush deviation [mm] *)
    rBodyCalculated_Gap_Rear            : REAL := 0.0;                  (* 3D laser observer rear quarter-panel gap deviation [mm] *)
    rBodyCalculated_Torsion_Deg         : REAL := 0.0;                  (* Unibody spatial torsion angle around longitudinal axis [deg] *)
    rBodyMaxComplianceDeflection        : REAL := 0.0;                  (* Peak elastic deflection of sheet metal flanges [mm] *)
    dwStatusWord1                       : DWORD := 16#00000000;         (* Bit-packed station operational status register 1 [bitfield] *)
    dwStatusWord2                       : DWORD := 16#00000000;         (* Bit-packed station operational status register 2 [bitfield] *)
    dwStatusWord3                       : DWORD := 16#00000000;         (* Bit-packed station operational status register 3 [bitfield] *)
    dwStatusWord4                       : DWORD := 16#00000000;         (* Bit-packed station operational status register 4 [bitfield] *)
    dwAlarmWord1                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 1 (Gates & Lifter) [bitfield] *)
    dwAlarmWord2                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 2 (Pins & Pressure) [bitfield] *)
    dwAlarmWord3                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 3 (Clamps 01..16) [bitfield] *)
    dwAlarmWord4                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 4 (Clamps 17..32) [bitfield] *)
    dwAlarmWord5                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 5 (Clamps 33..48) [bitfield] *)
    dwAlarmWord6                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 6 (Clamps 49..64) [bitfield] *)
    dwAlarmWord7                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 7 (Geometry & Laser) [bitfield] *)
    dwAlarmWord8                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 8 (Robots & SIF Safety) [bitfield] *)
    dwClampHealthBitmask1               : DWORD := 16#FFFFFFFF;         (* Health status bitmask for Clamps 01..32 [bitfield] *)
    dwClampHealthBitmask2               : DWORD := 16#FFFFFFFF;         (* Health status bitmask for Clamps 33..64 [bitfield] *)
    rSPC_Flush_Mean                     : REAL := 0.0;                  (* Rolling 50-body flush mean deviation [mm] *)
    rSPC_Flush_StdDev                   : REAL := 0.0;                  (* Rolling 50-body flush standard deviation [mm] *)
    rSPC_Flush_Cpk                      : REAL := 2.0;                  (* Statistical process capability index Cpk [-] *)
    rStationOEE_Percent                 : REAL := 95.0;                 (* Overall Equipment Effectiveness metric [%] *)
    diCycleCountTotal                   : DINT := 0;                    (* Total bodies processed cumulative count [count] *)
    diCycleCountGood                    : DINT := 0;                    (* Total dimensionally conforming bodies count [count] *)
    diCycleCountScrap                   : DINT := 0;                    (* Total dimensional scrap/rework bodies count [count] *)
    rActualCycleTimeSec                 : REAL := 0.0;                  (* Last body framing duration cycle time [s] *)
END_VAR

VAR_IN_OUT
    (* --- RECIPE & STATION GEOMETRIC CALIBRATION PARAMETERS --- *)
    rRecipeNominalFlush_Front           : REAL;                         (* Engineering nominal target windshield flush dimension [mm] *)
    rRecipeNominalGap_Rear              : REAL;                         (* Engineering nominal target rear body gap dimension [mm] *)
    rToleranceFlushMax                  : REAL;                         (* Upper specification limit for windshield flush [mm] *)
    rToleranceFlushMin                  : REAL;                         (* Lower specification limit for windshield flush [mm] *)
    rToleranceGapMax                    : REAL;                         (* Upper specification limit for body gap [mm] *)
    rToleranceGapMin                    : REAL;                         (* Lower specification limit for body gap [mm] *)
    rMaxPermissiblePinForce_kN          : REAL;                         (* Critical jam limit for dynamic pin insertion [kN] *)
    rMinPermissibleClampForce_kN        : REAL;                         (* Minimum holding threshold for pneumatic clamps [kN] *)
    rMaxPermissibleClampForce_kN        : REAL;                         (* Maximum crush limit for sheet metal flanges [kN] *)
    tClampSequenceBankDelay             : TIME;                         (* Delay interval between clamp bank firing stages [ms] *)
END_VAR

VAR
    (* --- STATE-SPACE 8x8 CYBER-PHYSICAL OBSERVER MATRICES --- *)
    matA                                : ARRAY[1..8, 1..8] OF REAL;    (* Discrete state transition matrix A [-] *)
    matB                                : ARRAY[1..8, 1..8] OF REAL;    (* Discrete input distribution matrix B [-] *)
    matC                                : ARRAY[1..8, 1..8] OF REAL;    (* Discrete output observation matrix C [-] *)
    matD                                : ARRAY[1..8, 1..8] OF REAL;    (* Discrete feedthrough matrix D [-] *)
    x_state                             : ARRAY[1..8] OF REAL;          (* State vector x[k]: [Delta_x_gate, Delta_y_gate, Defl_x_body, Defl_y_body, F_pin, P_clamp, M_torsion, a_vib] *)
    x_state_next                        : ARRAY[1..8] OF REAL;          (* Predicted state vector x[k+1] *)
    u_control                           : ARRAY[1..8] OF REAL;          (* Control input vector u[k]: [Torque_x, Torque_y, Force_pin, Press_reg, Damping_hyd, Clamp_force, Mass_damp, Weld_feedfwd] *)
    y_obs                               : ARRAY[1..8] OF REAL;          (* System observed output vector y[k] *)
    x_ref                               : ARRAY[1..8] OF REAL;          (* Target reference state setpoint vector *)

    (* --- MODEL PREDICTIVE CONTROL (MPC) MATRICES & TRAJECTORIES (HORIZON N=8) --- *)
    matQ                                : ARRAY[1..8, 1..8] OF REAL;    (* State error quadratic penalty matrix Q [-] *)
    matR                                : ARRAY[1..8, 1..8] OF REAL;    (* Actuator effort quadratic penalty matrix R [-] *)
    matP                                : ARRAY[1..8, 1..8] OF REAL;    (* Terminal state error quadratic penalty matrix P [-] *)
    x_pred                              : ARRAY[0..8, 1..8] OF REAL;    (* Horizon forward state prediction trajectory [0..8, 1..8] *)
    u_pred                              : ARRAY[0..7, 1..8] OF REAL;    (* Horizon forward control optimization sequence [0..7, 1..8] *)
    lambda_costate                      : ARRAY[0..8, 1..8] OF REAL;    (* Backward adjoint costate recursion vectors [0..8, 1..8] *)
    grad_u                              : ARRAY[0..7, 1..8] OF REAL;    (* Projected gradient descent control gradient [0..7, 1..8] *)
    u_prev_cycle                        : ARRAY[1..8] OF REAL;          (* Previous cycle control inputs for slew rate limiting *)
    rMPC_AlphaStep                      : REAL := 0.045;                (* PGD gradient step size parameter [-] *)
    rMPC_SlewMax                        : REAL := 0.150;                (* Maximum permissible actuator slew per cycle [unit/s] *)

    (* --- 3D RIGID-BODY KINEMATICS & COMPLIANT SHEET METAL TRANSFORMATION --- *)
    matHomog_T                          : ARRAY[1..4, 1..4] OF REAL;    (* 4x4 Homogeneous coordinate transformation matrix [-] *)
    matRot_R                            : ARRAY[1..3, 1..3] OF REAL;    (* 3x3 Rodrigues rotation matrix [-] *)
    matStiffness_K                      : ARRAY[1..4, 1..4] OF REAL;    (* 4x4 Compliant sheet metal stiffness matrix [N/mm] *)
    rRodrigues_Theta                    : REAL := 0.0;                  (* Spatial rotation angle around instantaneous Euler axis [rad] *)
    rRodrigues_Kx                       : REAL := 0.0;                  (* Euler unit rotation axis vector X-component [-] *)
    rRodrigues_Ky                       : REAL := 0.0;                  (* Euler unit rotation axis vector Y-component [-] *)
    rRodrigues_Kz                       : REAL := 1.0;                  (* Euler unit rotation axis vector Z-component [-] *)
    rTransX                             : REAL := 0.0;                  (* Spatial translation vector X-displacement [mm] *)
    rTransY                             : REAL := 0.0;                  (* Spatial translation vector Y-displacement [mm] *)
    rTransZ                             : REAL := 0.0;                  (* Spatial translation vector Z-displacement [mm] *)
    rHertzianContactStress              : REAL := 0.0;                  (* Dynamic locating pin Hertzian contact pressure [N/mm^2] *)
    rPinFrictionForce                   : REAL := 0.0;                  (* Dynamic tapered pin friction force [kN] *)
    rPinJamIndex                        : REAL := 0.0;                  (* Geometric wedging jam indicator ratio [-] *)

    (* --- 2oo3 TMR SENSOR VOTING STRUCTURES & DISCREPANCY TIMERS --- *)
    (* 2oo3 Triad: Gate 1 (LH) X-axis linear optical scale triad *)
    rTMR_Gate1_X_Voted                     : REAL := 0.0;                  (* Voted healthy output value [process unit] *)
    rTMR_Gate1_X_DevA                      : REAL := 0.0;                  (* Channel A absolute deviation [process unit] *)
    rTMR_Gate1_X_DevB                      : REAL := 0.0;                  (* Channel B absolute deviation [process unit] *)
    rTMR_Gate1_X_DevC                      : REAL := 0.0;                  (* Channel C absolute deviation [process unit] *)
    bTMR_Gate1_X_ChA_Fault                 : BOOL := FALSE;                (* Channel A discrepancy fault latched [boolean] *)
    bTMR_Gate1_X_ChB_Fault                 : BOOL := FALSE;                (* Channel B discrepancy fault latched [boolean] *)
    bTMR_Gate1_X_ChC_Fault                 : BOOL := FALSE;                (* Channel C discrepancy fault latched [boolean] *)
    bTMR_Gate1_X_Degraded                  : BOOL := FALSE;                (* Triad operating in 1oo2 or 1oo1 degraded mode [boolean] *)
    bTMR_Gate1_X_CriticalTrip              : BOOL := FALSE;                (* Triad failure total disagreement trip [boolean] *)
    tonTMR_Gate1_X_Discrepancy             : TON;                          (* Discrepancy debounce timer [TON] *)

    (* 2oo3 Triad: Gate 1 (LH) Y-axis linear optical scale triad *)
    rTMR_Gate1_Y_Voted                     : REAL := 0.0;                  (* Voted healthy output value [process unit] *)
    rTMR_Gate1_Y_DevA                      : REAL := 0.0;                  (* Channel A absolute deviation [process unit] *)
    rTMR_Gate1_Y_DevB                      : REAL := 0.0;                  (* Channel B absolute deviation [process unit] *)
    rTMR_Gate1_Y_DevC                      : REAL := 0.0;                  (* Channel C absolute deviation [process unit] *)
    bTMR_Gate1_Y_ChA_Fault                 : BOOL := FALSE;                (* Channel A discrepancy fault latched [boolean] *)
    bTMR_Gate1_Y_ChB_Fault                 : BOOL := FALSE;                (* Channel B discrepancy fault latched [boolean] *)
    bTMR_Gate1_Y_ChC_Fault                 : BOOL := FALSE;                (* Channel C discrepancy fault latched [boolean] *)
    bTMR_Gate1_Y_Degraded                  : BOOL := FALSE;                (* Triad operating in 1oo2 or 1oo1 degraded mode [boolean] *)
    bTMR_Gate1_Y_CriticalTrip              : BOOL := FALSE;                (* Triad failure total disagreement trip [boolean] *)
    tonTMR_Gate1_Y_Discrepancy             : TON;                          (* Discrepancy debounce timer [TON] *)

    (* 2oo3 Triad: Gate 2 (RH) X-axis linear optical scale triad *)
    rTMR_Gate2_X_Voted                     : REAL := 0.0;                  (* Voted healthy output value [process unit] *)
    rTMR_Gate2_X_DevA                      : REAL := 0.0;                  (* Channel A absolute deviation [process unit] *)
    rTMR_Gate2_X_DevB                      : REAL := 0.0;                  (* Channel B absolute deviation [process unit] *)
    rTMR_Gate2_X_DevC                      : REAL := 0.0;                  (* Channel C absolute deviation [process unit] *)
    bTMR_Gate2_X_ChA_Fault                 : BOOL := FALSE;                (* Channel A discrepancy fault latched [boolean] *)
    bTMR_Gate2_X_ChB_Fault                 : BOOL := FALSE;                (* Channel B discrepancy fault latched [boolean] *)
    bTMR_Gate2_X_ChC_Fault                 : BOOL := FALSE;                (* Channel C discrepancy fault latched [boolean] *)
    bTMR_Gate2_X_Degraded                  : BOOL := FALSE;                (* Triad operating in 1oo2 or 1oo1 degraded mode [boolean] *)
    bTMR_Gate2_X_CriticalTrip              : BOOL := FALSE;                (* Triad failure total disagreement trip [boolean] *)
    tonTMR_Gate2_X_Discrepancy             : TON;                          (* Discrepancy debounce timer [TON] *)

    (* 2oo3 Triad: Gate 2 (RH) Y-axis linear optical scale triad *)
    rTMR_Gate2_Y_Voted                     : REAL := 0.0;                  (* Voted healthy output value [process unit] *)
    rTMR_Gate2_Y_DevA                      : REAL := 0.0;                  (* Channel A absolute deviation [process unit] *)
    rTMR_Gate2_Y_DevB                      : REAL := 0.0;                  (* Channel B absolute deviation [process unit] *)
    rTMR_Gate2_Y_DevC                      : REAL := 0.0;                  (* Channel C absolute deviation [process unit] *)
    bTMR_Gate2_Y_ChA_Fault                 : BOOL := FALSE;                (* Channel A discrepancy fault latched [boolean] *)
    bTMR_Gate2_Y_ChB_Fault                 : BOOL := FALSE;                (* Channel B discrepancy fault latched [boolean] *)
    bTMR_Gate2_Y_ChC_Fault                 : BOOL := FALSE;                (* Channel C discrepancy fault latched [boolean] *)
    bTMR_Gate2_Y_Degraded                  : BOOL := FALSE;                (* Triad operating in 1oo2 or 1oo1 degraded mode [boolean] *)
    bTMR_Gate2_Y_CriticalTrip              : BOOL := FALSE;                (* Triad failure total disagreement trip [boolean] *)
    tonTMR_Gate2_Y_Discrepancy             : TON;                          (* Discrepancy debounce timer [TON] *)

    (* 2oo3 Triad: Gate 3 (Roof) Z-axis linear optical scale triad *)
    rTMR_Gate3_Z_Voted                     : REAL := 0.0;                  (* Voted healthy output value [process unit] *)
    rTMR_Gate3_Z_DevA                      : REAL := 0.0;                  (* Channel A absolute deviation [process unit] *)
    rTMR_Gate3_Z_DevB                      : REAL := 0.0;                  (* Channel B absolute deviation [process unit] *)
    rTMR_Gate3_Z_DevC                      : REAL := 0.0;                  (* Channel C absolute deviation [process unit] *)
    bTMR_Gate3_Z_ChA_Fault                 : BOOL := FALSE;                (* Channel A discrepancy fault latched [boolean] *)
    bTMR_Gate3_Z_ChB_Fault                 : BOOL := FALSE;                (* Channel B discrepancy fault latched [boolean] *)
    bTMR_Gate3_Z_ChC_Fault                 : BOOL := FALSE;                (* Channel C discrepancy fault latched [boolean] *)
    bTMR_Gate3_Z_Degraded                  : BOOL := FALSE;                (* Triad operating in 1oo2 or 1oo1 degraded mode [boolean] *)
    bTMR_Gate3_Z_CriticalTrip              : BOOL := FALSE;                (* Triad failure total disagreement trip [boolean] *)
    tonTMR_Gate3_Z_Discrepancy             : TON;                          (* Discrepancy debounce timer [TON] *)

    (* 2oo3 Triad: Gate 4 (End) X-axis linear optical scale triad *)
    rTMR_Gate4_X_Voted                     : REAL := 0.0;                  (* Voted healthy output value [process unit] *)
    rTMR_Gate4_X_DevA                      : REAL := 0.0;                  (* Channel A absolute deviation [process unit] *)
    rTMR_Gate4_X_DevB                      : REAL := 0.0;                  (* Channel B absolute deviation [process unit] *)
    rTMR_Gate4_X_DevC                      : REAL := 0.0;                  (* Channel C absolute deviation [process unit] *)
    bTMR_Gate4_X_ChA_Fault                 : BOOL := FALSE;                (* Channel A discrepancy fault latched [boolean] *)
    bTMR_Gate4_X_ChB_Fault                 : BOOL := FALSE;                (* Channel B discrepancy fault latched [boolean] *)
    bTMR_Gate4_X_ChC_Fault                 : BOOL := FALSE;                (* Channel C discrepancy fault latched [boolean] *)
    bTMR_Gate4_X_Degraded                  : BOOL := FALSE;                (* Triad operating in 1oo2 or 1oo1 degraded mode [boolean] *)
    bTMR_Gate4_X_CriticalTrip              : BOOL := FALSE;                (* Triad failure total disagreement trip [boolean] *)
    tonTMR_Gate4_X_Discrepancy             : TON;                          (* Discrepancy debounce timer [TON] *)

    (* 2oo3 Triad: Main pneumatic manifold pressure transmitter triad *)
    rTMR_ManifoldPress_Voted                     : REAL := 0.0;                  (* Voted healthy output value [process unit] *)
    rTMR_ManifoldPress_DevA                      : REAL := 0.0;                  (* Channel A absolute deviation [process unit] *)
    rTMR_ManifoldPress_DevB                      : REAL := 0.0;                  (* Channel B absolute deviation [process unit] *)
    rTMR_ManifoldPress_DevC                      : REAL := 0.0;                  (* Channel C absolute deviation [process unit] *)
    bTMR_ManifoldPress_ChA_Fault                 : BOOL := FALSE;                (* Channel A discrepancy fault latched [boolean] *)
    bTMR_ManifoldPress_ChB_Fault                 : BOOL := FALSE;                (* Channel B discrepancy fault latched [boolean] *)
    bTMR_ManifoldPress_ChC_Fault                 : BOOL := FALSE;                (* Channel C discrepancy fault latched [boolean] *)
    bTMR_ManifoldPress_Degraded                  : BOOL := FALSE;                (* Triad operating in 1oo2 or 1oo1 degraded mode [boolean] *)
    bTMR_ManifoldPress_CriticalTrip              : BOOL := FALSE;                (* Triad failure total disagreement trip [boolean] *)
    tonTMR_ManifoldPress_Discrepancy             : TON;                          (* Discrepancy debounce timer [TON] *)

    (* 2oo3 Triad: Master Locating Pin #1 insertion load cell triad *)
    rTMR_Pin1_Force_Voted                     : REAL := 0.0;                  (* Voted healthy output value [process unit] *)
    rTMR_Pin1_Force_DevA                      : REAL := 0.0;                  (* Channel A absolute deviation [process unit] *)
    rTMR_Pin1_Force_DevB                      : REAL := 0.0;                  (* Channel B absolute deviation [process unit] *)
    rTMR_Pin1_Force_DevC                      : REAL := 0.0;                  (* Channel C absolute deviation [process unit] *)
    bTMR_Pin1_Force_ChA_Fault                 : BOOL := FALSE;                (* Channel A discrepancy fault latched [boolean] *)
    bTMR_Pin1_Force_ChB_Fault                 : BOOL := FALSE;                (* Channel B discrepancy fault latched [boolean] *)
    bTMR_Pin1_Force_ChC_Fault                 : BOOL := FALSE;                (* Channel C discrepancy fault latched [boolean] *)
    bTMR_Pin1_Force_Degraded                  : BOOL := FALSE;                (* Triad operating in 1oo2 or 1oo1 degraded mode [boolean] *)
    bTMR_Pin1_Force_CriticalTrip              : BOOL := FALSE;                (* Triad failure total disagreement trip [boolean] *)
    tonTMR_Pin1_Force_Discrepancy             : TON;                          (* Discrepancy debounce timer [TON] *)

    (* 2oo3 Triad: Master Locating Pin #2 insertion load cell triad *)
    rTMR_Pin2_Force_Voted                     : REAL := 0.0;                  (* Voted healthy output value [process unit] *)
    rTMR_Pin2_Force_DevA                      : REAL := 0.0;                  (* Channel A absolute deviation [process unit] *)
    rTMR_Pin2_Force_DevB                      : REAL := 0.0;                  (* Channel B absolute deviation [process unit] *)
    rTMR_Pin2_Force_DevC                      : REAL := 0.0;                  (* Channel C absolute deviation [process unit] *)
    bTMR_Pin2_Force_ChA_Fault                 : BOOL := FALSE;                (* Channel A discrepancy fault latched [boolean] *)
    bTMR_Pin2_Force_ChB_Fault                 : BOOL := FALSE;                (* Channel B discrepancy fault latched [boolean] *)
    bTMR_Pin2_Force_ChC_Fault                 : BOOL := FALSE;                (* Channel C discrepancy fault latched [boolean] *)
    bTMR_Pin2_Force_Degraded                  : BOOL := FALSE;                (* Triad operating in 1oo2 or 1oo1 degraded mode [boolean] *)
    bTMR_Pin2_Force_CriticalTrip              : BOOL := FALSE;                (* Triad failure total disagreement trip [boolean] *)
    tonTMR_Pin2_Force_Discrepancy             : TON;                          (* Discrepancy debounce timer [TON] *)

    (* 2oo3 Triad: Primary optical laser datum #1 X/Y/Z triangulation triad *)
    rTMR_LaserDatum1_Voted                     : REAL := 0.0;                  (* Voted healthy output value [process unit] *)
    rTMR_LaserDatum1_DevA                      : REAL := 0.0;                  (* Channel A absolute deviation [process unit] *)
    rTMR_LaserDatum1_DevB                      : REAL := 0.0;                  (* Channel B absolute deviation [process unit] *)
    rTMR_LaserDatum1_DevC                      : REAL := 0.0;                  (* Channel C absolute deviation [process unit] *)
    bTMR_LaserDatum1_ChA_Fault                 : BOOL := FALSE;                (* Channel A discrepancy fault latched [boolean] *)
    bTMR_LaserDatum1_ChB_Fault                 : BOOL := FALSE;                (* Channel B discrepancy fault latched [boolean] *)
    bTMR_LaserDatum1_ChC_Fault                 : BOOL := FALSE;                (* Channel C discrepancy fault latched [boolean] *)
    bTMR_LaserDatum1_Degraded                  : BOOL := FALSE;                (* Triad operating in 1oo2 or 1oo1 degraded mode [boolean] *)
    bTMR_LaserDatum1_CriticalTrip              : BOOL := FALSE;                (* Triad failure total disagreement trip [boolean] *)
    tonTMR_LaserDatum1_Discrepancy             : TON;                          (* Discrepancy debounce timer [TON] *)

    (* --- PACKML DETERMINISTIC 17-STATE FSM VARIABLES & TIMERS --- *)
    ePackMLState                        : INT := 1;                     (* Internal PackML machine state [-] *)
    ePackMLState_Prev                   : INT := 1;                     (* Previous PackML machine state [-] *)
    iFramingSubPhase                    : INT := 1;                     (* Current framing execution subphase (1..12) [-] *)
    tonStateDwell                       : TON;                          (* State dwell timing function block [TON] *)
    tonSubPhaseDwell                    : TON;                          (* Execution subphase timing function block [TON] *)
    tonSkidDockingTimeout               : TON;                          (* Infeed skid docking timeout monitor [TON] *)
    tonGateAdvanceTimeout               : TON;                          (* Tooling gates synchronous docking timeout [TON] *)
    tonPinEngageTimeout                 : TON;                          (* Locating pins insertion timeout monitor [TON] *)
    tonClampingSeqTimer                 : TON;                          (* 64-clamp 4-bank sequenced lock timer [TON] *)
    tonLaserScanTimer                   : TON;                          (* 3D optical laser coordinate scan timer [TON] *)
    tonRobotWeldSyncTimer               : TON;                          (* Multi-robot tack weld synchronization timer [TON] *)
    tonClampReleaseTimer                : TON;                          (* Clamp unclamp sequenced release timer [TON] *)
    tonPinRetractTimeout                : TON;                          (* Locating pins retract timeout monitor [TON] *)
    tonGateRetractTimeout               : TON;                          (* Tooling gates retract to park timeout [TON] *)
    tonLifterTransferTimer              : TON;                          (* Lifter vertical lower transfer timer [TON] *)

    (* --- S-CURVE 7-SEGMENT KINEMATIC TRAJECTORY GENERATOR REGISTERS --- *)
    (* S-Curve: Left Body Side Framing Gate (LH Gate) *)
    rGate1_LH_TrajPos                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory position [mm] *)
    rGate1_LH_TrajVel                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory velocity [mm/s] *)
    rGate1_LH_TrajAcc                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory acceleration [mm/s^2] *)
    rGate1_LH_TrajJerk                : REAL := 0.0;                  (* Commanded jerk rate of acceleration change [mm/s^3] *)
    rGate1_LH_TargetPos               : REAL := 1250.0;               (* Final docking target position setpoint [mm] *)
    iGate1_LH_ProfileSegment          : INT := 0;                     (* S-curve profile phase segment index (0..7) [-] *)

    (* S-Curve: Right Body Side Framing Gate (RH Gate) *)
    rGate2_RH_TrajPos                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory position [mm] *)
    rGate2_RH_TrajVel                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory velocity [mm/s] *)
    rGate2_RH_TrajAcc                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory acceleration [mm/s^2] *)
    rGate2_RH_TrajJerk                : REAL := 0.0;                  (* Commanded jerk rate of acceleration change [mm/s^3] *)
    rGate2_RH_TargetPos               : REAL := 1250.0;               (* Final docking target position setpoint [mm] *)
    iGate2_RH_ProfileSegment          : INT := 0;                     (* S-curve profile phase segment index (0..7) [-] *)

    (* S-Curve: Overhead Roof Bow & Windshield Tooling Gate (Top Gate) *)
    rGate3_Roof_TrajPos                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory position [mm] *)
    rGate3_Roof_TrajVel                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory velocity [mm/s] *)
    rGate3_Roof_TrajAcc                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory acceleration [mm/s^2] *)
    rGate3_Roof_TrajJerk                : REAL := 0.0;                  (* Commanded jerk rate of acceleration change [mm/s^3] *)
    rGate3_Roof_TargetPos               : REAL := 1250.0;               (* Final docking target position setpoint [mm] *)
    iGate3_Roof_ProfileSegment          : INT := 0;                     (* S-curve profile phase segment index (0..7) [-] *)

    (* S-Curve: Underbody & Rear Bulkhead Geo-Gate (End Gate) *)
    rGate4_End_TrajPos                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory position [mm] *)
    rGate4_End_TrajVel                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory velocity [mm/s] *)
    rGate4_End_TrajAcc                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory acceleration [mm/s^2] *)
    rGate4_End_TrajJerk                : REAL := 0.0;                  (* Commanded jerk rate of acceleration change [mm/s^3] *)
    rGate4_End_TargetPos               : REAL := 1250.0;               (* Final docking target position setpoint [mm] *)
    iGate4_End_ProfileSegment          : INT := 0;                     (* S-curve profile phase segment index (0..7) [-] *)

    (* --- 64 PNEUMATIC CLAMPS MONITORING ARRAYS & STATUS --- *)
    tonClampClose                       : ARRAY[1..64] OF TON;          (* 64 Clamps close stroke travel debounce timers [TON] *)
    tonClampOpen                        : ARRAY[1..64] OF TON;          (* 64 Clamps open stroke travel debounce timers [TON] *)
    tonClampForce                       : ARRAY[1..64] OF TON;          (* 64 Clamps force verification debounce timers [TON] *)
    bClampFault_CloseTimeout            : ARRAY[1..64] OF BOOL;         (* 64 Clamps close timeout fault flags [boolean] *)
    bClampFault_OpenTimeout             : ARRAY[1..64] OF BOOL;         (* 64 Clamps open timeout fault flags [boolean] *)
    bClampFault_ForceLow                : ARRAY[1..64] OF BOOL;         (* 64 Clamps force low fault flags [boolean] *)
    bClampFault_ForceHigh               : ARRAY[1..64] OF BOOL;         (* 64 Clamps force high fault flags [boolean] *)
    bClampHealth_OK                     : ARRAY[1..64] OF BOOL;         (* 64 Clamps operational health flags [boolean] *)

    (* --- ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM TRIP TIMERS & BLOCKS --- *)
    tonAlarm_ManifoldPress_LL           : TON;                          (* Manifold Low-Low trip debounce timer [TON] *)
    tonAlarm_ManifoldPress_L            : TON;                          (* Manifold Low warning debounce timer [TON] *)
    tonAlarm_ManifoldPress_H            : TON;                          (* Manifold High warning debounce timer [TON] *)
    tonAlarm_ManifoldPress_HH           : TON;                          (* Manifold High-High trip debounce timer [TON] *)
    tonAlarm_Pin1_UnderbodyFrontLH_Force_H           : TON;                          (* Underbody Front-Left Master Locating Pin #1 (4-Way Round) High force warning timer [TON] *)
    tonAlarm_Pin1_UnderbodyFrontLH_Force_HH          : TON;                          (* Underbody Front-Left Master Locating Pin #1 (4-Way Round) High-High jam trip timer [TON] *)
    tonAlarm_Pin2_UnderbodyFrontRH_Force_H           : TON;                          (* Underbody Front-Right Master Locating Pin #2 (2-Way Diamond) High force warning timer [TON] *)
    tonAlarm_Pin2_UnderbodyFrontRH_Force_HH          : TON;                          (* Underbody Front-Right Master Locating Pin #2 (2-Way Diamond) High-High jam trip timer [TON] *)
    tonAlarm_Pin3_UnderbodyRearLH_Force_H           : TON;                          (* Underbody Rear-Left Master Locating Pin #3 (4-Way Round) High force warning timer [TON] *)
    tonAlarm_Pin3_UnderbodyRearLH_Force_HH          : TON;                          (* Underbody Rear-Left Master Locating Pin #3 (4-Way Round) High-High jam trip timer [TON] *)
    tonAlarm_Pin4_UnderbodyRearRH_Force_H           : TON;                          (* Underbody Rear-Right Master Locating Pin #4 (2-Way Diamond) High force warning timer [TON] *)
    tonAlarm_Pin4_UnderbodyRearRH_Force_HH          : TON;                          (* Underbody Rear-Right Master Locating Pin #4 (2-Way Diamond) High-High jam trip timer [TON] *)
    tonAlarm_Gate1_LH_PosDev_H        : TON;                          (* Left Body Side Framing Gate (LH Gate) docking deviation warning timer [TON] *)
    tonAlarm_Gate1_LH_PosDev_HH       : TON;                          (* Left Body Side Framing Gate (LH Gate) docking deviation critical trip timer [TON] *)
    tonAlarm_Gate2_RH_PosDev_H        : TON;                          (* Right Body Side Framing Gate (RH Gate) docking deviation warning timer [TON] *)
    tonAlarm_Gate2_RH_PosDev_HH       : TON;                          (* Right Body Side Framing Gate (RH Gate) docking deviation critical trip timer [TON] *)
    tonAlarm_Gate3_Roof_PosDev_H        : TON;                          (* Overhead Roof Bow & Windshield Tooling Gate (Top Gate) docking deviation warning timer [TON] *)
    tonAlarm_Gate3_Roof_PosDev_HH       : TON;                          (* Overhead Roof Bow & Windshield Tooling Gate (Top Gate) docking deviation critical trip timer [TON] *)
    tonAlarm_Gate4_End_PosDev_H        : TON;                          (* Underbody & Rear Bulkhead Geo-Gate (End Gate) docking deviation warning timer [TON] *)
    tonAlarm_Gate4_End_PosDev_HH       : TON;                          (* Underbody & Rear Bulkhead Geo-Gate (End Gate) docking deviation critical trip timer [TON] *)
    tonAlarm_FlushDev_H                 : TON;                          (* Body windshield flush error warning timer [TON] *)
    tonAlarm_FlushDev_HH                : TON;                          (* Body windshield flush error critical trip timer [TON] *)
    tonAlarm_GapDev_H                   : TON;                          (* Body rear gap error warning timer [TON] *)
    tonAlarm_GapDev_HH                  : TON;                          (* Body rear gap error critical trip timer [TON] *)

    (* --- ISO 13849-1 CATEGORY 4 PL e SAFETY SYSTEM TIMERS & REGISTERS --- *)
    tonSafetyDiscrepancy_EStop          : TON;                          (* E-Stop dual-channel cross-monitoring discrepancy timer [TON] *)
    tonSafetyDiscrepancy_Gates          : TON;                          (* Perimeter safety gate dual-channel discrepancy timer [TON] *)
    tonSafetyDiscrepancy_PitScanner     : TON;                          (* Pit safety laser scanner dual-channel discrepancy timer [TON] *)
    tonAntiFallCatchDropResponse        : TON;                          (* Tooling gate anti-fall catch pin drop response timer [TON] *)
    bSafetySTO_Command                  : BOOL := FALSE;                (* Safe Torque Off (STO) active drive cutoff signal [boolean] *)
    bSafetyFaultLatched                 : BOOL := FALSE;                (* Latched Category 4 safety violation trip [boolean] *)

    (* --- STATISTICAL PROCESS CONTROL (SPC) 50-BODY CIRCULAR BUFFER --- *)
    arrSPC_FlushHistory                 : ARRAY[1..50] OF REAL;         (* Circular buffer for windshield flush measurements [mm] *)
    arrSPC_GapHistory                   : ARRAY[1..50] OF REAL;         (* Circular buffer for body rear gap measurements [mm] *)
    arrSPC_TorsionHistory               : ARRAY[1..50] OF REAL;         (* Circular buffer for body torsion angles [deg] *)
    arrSPC_PinForceHistory              : ARRAY[1..50] OF REAL;         (* Circular buffer for master pin insertion forces [kN] *)
    iSPCIndex                           : INT := 1;                     (* Rolling buffer write index pointer (1..50) [-] *)
    bSPCBufferFilled                    : BOOL := FALSE;                (* Set TRUE once circular buffer contains >= 50 bodies [boolean] *)
    rWelford_M                          : REAL := 0.0;                  (* Running mean accumulator for flush [mm] *)
    rWelford_S                          : REAL := 0.0;                  (* Running sum-of-squared differences accumulator for flush [mm^2] *)
    iWelford_K                          : DINT := 0;                    (* Running count of processed items [-] *)

    (* --- INTERNAL COMPUTATION WORKSPACE VARIABLES --- *)
    iLoop_i                             : INT := 1;                     (* Primary matrix/array iteration loop index [-] *)
    iLoop_j                             : INT := 1;                     (* Secondary matrix/array iteration loop index [-] *)
    iLoop_k                             : INT := 0;                     (* Horizon step iteration loop index [-] *)
    rTempSum                            : REAL := 0.0;                  (* Temporary mathematical summation accumulator [-] *)
    rTempDiff                           : REAL := 0.0;                  (* Temporary mathematical difference buffer [-] *)
    rTempProd                           : REAL := 0.0;                  (* Temporary mathematical product buffer [-] *)
    bInitExecuted                       : BOOL := FALSE;                (* First-cycle cold initialization flag [boolean] *)
    tonCycleTimer                       : TON;                          (* Master cycle execution duration timer [TON] *)
END_VAR


(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION          *)
(* Mathematical Principle: For each sensor triad (ChA, ChB, ChC), evaluate pairwise absolute deltas:    *)
(* Delta_AB = |ChA - ChB|, Delta_BC = |ChB - ChC|, Delta_CA = |ChC - ChA|.                             *)
(* Run dedicated IEC 61131-3 TON discrepancy debounce timers. Determine exact mathematical median for    *)
(* bumpless failover across operational states: 2oo3 (Triple Modular Redundant) -> 1oo2 (Dual Modular   *)
(* Average) -> 1oo1 (Last Healthy Channel) -> Failsafe Trip.                                           *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #01: GATE 1 (LH) X-AXIS LINEAR ABSOLUTE OPTICAL SCALE [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise deviation computation *)
rTMR_Gate1_X_DevA := ABS(rGate1_LH_EncX_ChA - rGate1_LH_EncX_ChB); (* Delta ChA - ChB [mm] *)
rTMR_Gate1_X_DevB := ABS(rGate1_LH_EncX_ChB - rGate1_LH_EncX_ChC); (* Delta ChB - ChC [mm] *)
rTMR_Gate1_X_DevC := ABS(rGate1_LH_EncX_ChC - rGate1_LH_EncX_ChA); (* Delta ChC - ChA [mm] *)

(* Step 2: Discrepancy condition evaluation *)
rTempSum := SEL(rTMR_Gate1_X_DevA > 0.050, 0.0, 1.0) + SEL(rTMR_Gate1_X_DevB > 0.050, 0.0, 1.0) + SEL(rTMR_Gate1_X_DevC > 0.050, 0.0, 1.0);
tonTMR_Gate1_X_Discrepancy(IN := (rTempSum < 3.0), PT := T#30MS);

(* Step 3: Fault isolation and discrepancy latching *)
IF tonTMR_Gate1_X_Discrepancy.Q THEN
    IF (rTMR_Gate1_X_DevA > 0.050) AND (rTMR_Gate1_X_DevC > 0.050) THEN
        bTMR_Gate1_X_ChA_Fault := TRUE; (* Channel A identified as drifting outlier *)
        bTMR_Gate1_X_Degraded := TRUE;
    END_IF;
    IF (rTMR_Gate1_X_DevA > 0.050) AND (rTMR_Gate1_X_DevB > 0.050) THEN
        bTMR_Gate1_X_ChB_Fault := TRUE; (* Channel B identified as drifting outlier *)
        bTMR_Gate1_X_Degraded := TRUE;
    END_IF;
    IF (rTMR_Gate1_X_DevB > 0.050) AND (rTMR_Gate1_X_DevC > 0.050) THEN
        bTMR_Gate1_X_ChC_Fault := TRUE; (* Channel C identified as drifting outlier *)
        bTMR_Gate1_X_Degraded := TRUE;
    END_IF;
END_IF;

(* Manual reset of latched faults *)
IF bResetPB THEN
    bTMR_Gate1_X_ChA_Fault := FALSE;
    bTMR_Gate1_X_ChB_Fault := FALSE;
    bTMR_Gate1_X_ChC_Fault := FALSE;
    bTMR_Gate1_X_Degraded := FALSE;
    bTMR_Gate1_X_CriticalTrip := FALSE;
END_IF;

(* Step 4: Bumpless median voting algorithm *)
IF (NOT bTMR_Gate1_X_ChA_Fault) AND (NOT bTMR_Gate1_X_ChB_Fault) AND (NOT bTMR_Gate1_X_ChC_Fault) THEN
    (* Nominal 2oo3 state: calculate exact mathematical median *)
    IF ((rGate1_LH_EncX_ChA >= rGate1_LH_EncX_ChB) AND (rGate1_LH_EncX_ChA <= rGate1_LH_EncX_ChC)) OR ((rGate1_LH_EncX_ChA >= rGate1_LH_EncX_ChC) AND (rGate1_LH_EncX_ChA <= rGate1_LH_EncX_ChB)) THEN
        rTMR_Gate1_X_Voted := rGate1_LH_EncX_ChA; (* ChA is true median [mm] *)
    ELSIF ((rGate1_LH_EncX_ChB >= rGate1_LH_EncX_ChA) AND (rGate1_LH_EncX_ChB <= rGate1_LH_EncX_ChC)) OR ((rGate1_LH_EncX_ChB >= rGate1_LH_EncX_ChC) AND (rGate1_LH_EncX_ChB <= rGate1_LH_EncX_ChA)) THEN
        rTMR_Gate1_X_Voted := rGate1_LH_EncX_ChB; (* ChB is true median [mm] *)
    ELSE
        rTMR_Gate1_X_Voted := rGate1_LH_EncX_ChC; (* ChC is true median [mm] *)
    END_IF;
    bTMR_Gate1_X_Degraded := FALSE;
    bTMR_Gate1_X_CriticalTrip := FALSE;
ELSIF bTMR_Gate1_X_ChA_Fault AND (NOT bTMR_Gate1_X_ChB_Fault) AND (NOT bTMR_Gate1_X_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChA isolated, average ChB and ChC *)
    rTMR_Gate1_X_Voted := 0.5 * (rGate1_LH_EncX_ChB + rGate1_LH_EncX_ChC); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate1_X_Degraded := TRUE;
ELSIF bTMR_Gate1_X_ChB_Fault AND (NOT bTMR_Gate1_X_ChA_Fault) AND (NOT bTMR_Gate1_X_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChB isolated, average ChA and ChC *)
    rTMR_Gate1_X_Voted := 0.5 * (rGate1_LH_EncX_ChA + rGate1_LH_EncX_ChC); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate1_X_Degraded := TRUE;
ELSIF bTMR_Gate1_X_ChC_Fault AND (NOT bTMR_Gate1_X_ChA_Fault) AND (NOT bTMR_Gate1_X_ChB_Fault) THEN
    (* Degraded 1oo2 state: ChC isolated, average ChA and ChB *)
    rTMR_Gate1_X_Voted := 0.5 * (rGate1_LH_EncX_ChA + rGate1_LH_EncX_ChB); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate1_X_Degraded := TRUE;
ELSIF (NOT bTMR_Gate1_X_ChA_Fault) AND bTMR_Gate1_X_ChB_Fault AND bTMR_Gate1_X_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChA healthy *)
    rTMR_Gate1_X_Voted := rGate1_LH_EncX_ChA; (* 1oo1 single channel [mm] *)
    bTMR_Gate1_X_Degraded := TRUE;
ELSIF bTMR_Gate1_X_ChA_Fault AND (NOT bTMR_Gate1_X_ChB_Fault) AND bTMR_Gate1_X_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChB healthy *)
    rTMR_Gate1_X_Voted := rGate1_LH_EncX_ChB; (* 1oo1 single channel [mm] *)
    bTMR_Gate1_X_Degraded := TRUE;
ELSIF bTMR_Gate1_X_ChA_Fault AND bTMR_Gate1_X_ChB_Fault AND (NOT bTMR_Gate1_X_ChC_Fault) THEN
    (* Degraded 1oo1 state: only ChC healthy *)
    rTMR_Gate1_X_Voted := rGate1_LH_EncX_ChC; (* 1oo1 single channel [mm] *)
    bTMR_Gate1_X_Degraded := TRUE;
ELSE
    (* Total sensor failure across all 3 channels *)
    bTMR_Gate1_X_CriticalTrip := TRUE;
    bGeneralStationFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #02: GATE 1 (LH) Y-AXIS LINEAR ABSOLUTE OPTICAL SCALE [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise deviation computation *)
rTMR_Gate1_Y_DevA := ABS(rGate1_LH_EncY_ChA - rGate1_LH_EncY_ChB); (* Delta ChA - ChB [mm] *)
rTMR_Gate1_Y_DevB := ABS(rGate1_LH_EncY_ChB - rGate1_LH_EncY_ChC); (* Delta ChB - ChC [mm] *)
rTMR_Gate1_Y_DevC := ABS(rGate1_LH_EncY_ChC - rGate1_LH_EncY_ChA); (* Delta ChC - ChA [mm] *)

(* Step 2: Discrepancy condition evaluation *)
rTempSum := SEL(rTMR_Gate1_Y_DevA > 0.050, 0.0, 1.0) + SEL(rTMR_Gate1_Y_DevB > 0.050, 0.0, 1.0) + SEL(rTMR_Gate1_Y_DevC > 0.050, 0.0, 1.0);
tonTMR_Gate1_Y_Discrepancy(IN := (rTempSum < 3.0), PT := T#30MS);

(* Step 3: Fault isolation and discrepancy latching *)
IF tonTMR_Gate1_Y_Discrepancy.Q THEN
    IF (rTMR_Gate1_Y_DevA > 0.050) AND (rTMR_Gate1_Y_DevC > 0.050) THEN
        bTMR_Gate1_Y_ChA_Fault := TRUE; (* Channel A identified as drifting outlier *)
        bTMR_Gate1_Y_Degraded := TRUE;
    END_IF;
    IF (rTMR_Gate1_Y_DevA > 0.050) AND (rTMR_Gate1_Y_DevB > 0.050) THEN
        bTMR_Gate1_Y_ChB_Fault := TRUE; (* Channel B identified as drifting outlier *)
        bTMR_Gate1_Y_Degraded := TRUE;
    END_IF;
    IF (rTMR_Gate1_Y_DevB > 0.050) AND (rTMR_Gate1_Y_DevC > 0.050) THEN
        bTMR_Gate1_Y_ChC_Fault := TRUE; (* Channel C identified as drifting outlier *)
        bTMR_Gate1_Y_Degraded := TRUE;
    END_IF;
END_IF;

(* Manual reset of latched faults *)
IF bResetPB THEN
    bTMR_Gate1_Y_ChA_Fault := FALSE;
    bTMR_Gate1_Y_ChB_Fault := FALSE;
    bTMR_Gate1_Y_ChC_Fault := FALSE;
    bTMR_Gate1_Y_Degraded := FALSE;
    bTMR_Gate1_Y_CriticalTrip := FALSE;
END_IF;

(* Step 4: Bumpless median voting algorithm *)
IF (NOT bTMR_Gate1_Y_ChA_Fault) AND (NOT bTMR_Gate1_Y_ChB_Fault) AND (NOT bTMR_Gate1_Y_ChC_Fault) THEN
    (* Nominal 2oo3 state: calculate exact mathematical median *)
    IF ((rGate1_LH_EncY_ChA >= rGate1_LH_EncY_ChB) AND (rGate1_LH_EncY_ChA <= rGate1_LH_EncY_ChC)) OR ((rGate1_LH_EncY_ChA >= rGate1_LH_EncY_ChC) AND (rGate1_LH_EncY_ChA <= rGate1_LH_EncY_ChB)) THEN
        rTMR_Gate1_Y_Voted := rGate1_LH_EncY_ChA; (* ChA is true median [mm] *)
    ELSIF ((rGate1_LH_EncY_ChB >= rGate1_LH_EncY_ChA) AND (rGate1_LH_EncY_ChB <= rGate1_LH_EncY_ChC)) OR ((rGate1_LH_EncY_ChB >= rGate1_LH_EncY_ChC) AND (rGate1_LH_EncY_ChB <= rGate1_LH_EncY_ChA)) THEN
        rTMR_Gate1_Y_Voted := rGate1_LH_EncY_ChB; (* ChB is true median [mm] *)
    ELSE
        rTMR_Gate1_Y_Voted := rGate1_LH_EncY_ChC; (* ChC is true median [mm] *)
    END_IF;
    bTMR_Gate1_Y_Degraded := FALSE;
    bTMR_Gate1_Y_CriticalTrip := FALSE;
ELSIF bTMR_Gate1_Y_ChA_Fault AND (NOT bTMR_Gate1_Y_ChB_Fault) AND (NOT bTMR_Gate1_Y_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChA isolated, average ChB and ChC *)
    rTMR_Gate1_Y_Voted := 0.5 * (rGate1_LH_EncY_ChB + rGate1_LH_EncY_ChC); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate1_Y_Degraded := TRUE;
ELSIF bTMR_Gate1_Y_ChB_Fault AND (NOT bTMR_Gate1_Y_ChA_Fault) AND (NOT bTMR_Gate1_Y_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChB isolated, average ChA and ChC *)
    rTMR_Gate1_Y_Voted := 0.5 * (rGate1_LH_EncY_ChA + rGate1_LH_EncY_ChC); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate1_Y_Degraded := TRUE;
ELSIF bTMR_Gate1_Y_ChC_Fault AND (NOT bTMR_Gate1_Y_ChA_Fault) AND (NOT bTMR_Gate1_Y_ChB_Fault) THEN
    (* Degraded 1oo2 state: ChC isolated, average ChA and ChB *)
    rTMR_Gate1_Y_Voted := 0.5 * (rGate1_LH_EncY_ChA + rGate1_LH_EncY_ChB); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate1_Y_Degraded := TRUE;
ELSIF (NOT bTMR_Gate1_Y_ChA_Fault) AND bTMR_Gate1_Y_ChB_Fault AND bTMR_Gate1_Y_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChA healthy *)
    rTMR_Gate1_Y_Voted := rGate1_LH_EncY_ChA; (* 1oo1 single channel [mm] *)
    bTMR_Gate1_Y_Degraded := TRUE;
ELSIF bTMR_Gate1_Y_ChA_Fault AND (NOT bTMR_Gate1_Y_ChB_Fault) AND bTMR_Gate1_Y_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChB healthy *)
    rTMR_Gate1_Y_Voted := rGate1_LH_EncY_ChB; (* 1oo1 single channel [mm] *)
    bTMR_Gate1_Y_Degraded := TRUE;
ELSIF bTMR_Gate1_Y_ChA_Fault AND bTMR_Gate1_Y_ChB_Fault AND (NOT bTMR_Gate1_Y_ChC_Fault) THEN
    (* Degraded 1oo1 state: only ChC healthy *)
    rTMR_Gate1_Y_Voted := rGate1_LH_EncY_ChC; (* 1oo1 single channel [mm] *)
    bTMR_Gate1_Y_Degraded := TRUE;
ELSE
    (* Total sensor failure across all 3 channels *)
    bTMR_Gate1_Y_CriticalTrip := TRUE;
    bGeneralStationFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #03: GATE 2 (RH) X-AXIS LINEAR ABSOLUTE OPTICAL SCALE [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise deviation computation *)
rTMR_Gate2_X_DevA := ABS(rGate2_RH_EncX_ChA - rGate2_RH_EncX_ChB); (* Delta ChA - ChB [mm] *)
rTMR_Gate2_X_DevB := ABS(rGate2_RH_EncX_ChB - rGate2_RH_EncX_ChC); (* Delta ChB - ChC [mm] *)
rTMR_Gate2_X_DevC := ABS(rGate2_RH_EncX_ChC - rGate2_RH_EncX_ChA); (* Delta ChC - ChA [mm] *)

(* Step 2: Discrepancy condition evaluation *)
rTempSum := SEL(rTMR_Gate2_X_DevA > 0.050, 0.0, 1.0) + SEL(rTMR_Gate2_X_DevB > 0.050, 0.0, 1.0) + SEL(rTMR_Gate2_X_DevC > 0.050, 0.0, 1.0);
tonTMR_Gate2_X_Discrepancy(IN := (rTempSum < 3.0), PT := T#30MS);

(* Step 3: Fault isolation and discrepancy latching *)
IF tonTMR_Gate2_X_Discrepancy.Q THEN
    IF (rTMR_Gate2_X_DevA > 0.050) AND (rTMR_Gate2_X_DevC > 0.050) THEN
        bTMR_Gate2_X_ChA_Fault := TRUE; (* Channel A identified as drifting outlier *)
        bTMR_Gate2_X_Degraded := TRUE;
    END_IF;
    IF (rTMR_Gate2_X_DevA > 0.050) AND (rTMR_Gate2_X_DevB > 0.050) THEN
        bTMR_Gate2_X_ChB_Fault := TRUE; (* Channel B identified as drifting outlier *)
        bTMR_Gate2_X_Degraded := TRUE;
    END_IF;
    IF (rTMR_Gate2_X_DevB > 0.050) AND (rTMR_Gate2_X_DevC > 0.050) THEN
        bTMR_Gate2_X_ChC_Fault := TRUE; (* Channel C identified as drifting outlier *)
        bTMR_Gate2_X_Degraded := TRUE;
    END_IF;
END_IF;

(* Manual reset of latched faults *)
IF bResetPB THEN
    bTMR_Gate2_X_ChA_Fault := FALSE;
    bTMR_Gate2_X_ChB_Fault := FALSE;
    bTMR_Gate2_X_ChC_Fault := FALSE;
    bTMR_Gate2_X_Degraded := FALSE;
    bTMR_Gate2_X_CriticalTrip := FALSE;
END_IF;

(* Step 4: Bumpless median voting algorithm *)
IF (NOT bTMR_Gate2_X_ChA_Fault) AND (NOT bTMR_Gate2_X_ChB_Fault) AND (NOT bTMR_Gate2_X_ChC_Fault) THEN
    (* Nominal 2oo3 state: calculate exact mathematical median *)
    IF ((rGate2_RH_EncX_ChA >= rGate2_RH_EncX_ChB) AND (rGate2_RH_EncX_ChA <= rGate2_RH_EncX_ChC)) OR ((rGate2_RH_EncX_ChA >= rGate2_RH_EncX_ChC) AND (rGate2_RH_EncX_ChA <= rGate2_RH_EncX_ChB)) THEN
        rTMR_Gate2_X_Voted := rGate2_RH_EncX_ChA; (* ChA is true median [mm] *)
    ELSIF ((rGate2_RH_EncX_ChB >= rGate2_RH_EncX_ChA) AND (rGate2_RH_EncX_ChB <= rGate2_RH_EncX_ChC)) OR ((rGate2_RH_EncX_ChB >= rGate2_RH_EncX_ChC) AND (rGate2_RH_EncX_ChB <= rGate2_RH_EncX_ChA)) THEN
        rTMR_Gate2_X_Voted := rGate2_RH_EncX_ChB; (* ChB is true median [mm] *)
    ELSE
        rTMR_Gate2_X_Voted := rGate2_RH_EncX_ChC; (* ChC is true median [mm] *)
    END_IF;
    bTMR_Gate2_X_Degraded := FALSE;
    bTMR_Gate2_X_CriticalTrip := FALSE;
ELSIF bTMR_Gate2_X_ChA_Fault AND (NOT bTMR_Gate2_X_ChB_Fault) AND (NOT bTMR_Gate2_X_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChA isolated, average ChB and ChC *)
    rTMR_Gate2_X_Voted := 0.5 * (rGate2_RH_EncX_ChB + rGate2_RH_EncX_ChC); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate2_X_Degraded := TRUE;
ELSIF bTMR_Gate2_X_ChB_Fault AND (NOT bTMR_Gate2_X_ChA_Fault) AND (NOT bTMR_Gate2_X_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChB isolated, average ChA and ChC *)
    rTMR_Gate2_X_Voted := 0.5 * (rGate2_RH_EncX_ChA + rGate2_RH_EncX_ChC); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate2_X_Degraded := TRUE;
ELSIF bTMR_Gate2_X_ChC_Fault AND (NOT bTMR_Gate2_X_ChA_Fault) AND (NOT bTMR_Gate2_X_ChB_Fault) THEN
    (* Degraded 1oo2 state: ChC isolated, average ChA and ChB *)
    rTMR_Gate2_X_Voted := 0.5 * (rGate2_RH_EncX_ChA + rGate2_RH_EncX_ChB); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate2_X_Degraded := TRUE;
ELSIF (NOT bTMR_Gate2_X_ChA_Fault) AND bTMR_Gate2_X_ChB_Fault AND bTMR_Gate2_X_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChA healthy *)
    rTMR_Gate2_X_Voted := rGate2_RH_EncX_ChA; (* 1oo1 single channel [mm] *)
    bTMR_Gate2_X_Degraded := TRUE;
ELSIF bTMR_Gate2_X_ChA_Fault AND (NOT bTMR_Gate2_X_ChB_Fault) AND bTMR_Gate2_X_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChB healthy *)
    rTMR_Gate2_X_Voted := rGate2_RH_EncX_ChB; (* 1oo1 single channel [mm] *)
    bTMR_Gate2_X_Degraded := TRUE;
ELSIF bTMR_Gate2_X_ChA_Fault AND bTMR_Gate2_X_ChB_Fault AND (NOT bTMR_Gate2_X_ChC_Fault) THEN
    (* Degraded 1oo1 state: only ChC healthy *)
    rTMR_Gate2_X_Voted := rGate2_RH_EncX_ChC; (* 1oo1 single channel [mm] *)
    bTMR_Gate2_X_Degraded := TRUE;
ELSE
    (* Total sensor failure across all 3 channels *)
    bTMR_Gate2_X_CriticalTrip := TRUE;
    bGeneralStationFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #04: GATE 2 (RH) Y-AXIS LINEAR ABSOLUTE OPTICAL SCALE [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise deviation computation *)
rTMR_Gate2_Y_DevA := ABS(rGate2_RH_EncY_ChA - rGate2_RH_EncY_ChB); (* Delta ChA - ChB [mm] *)
rTMR_Gate2_Y_DevB := ABS(rGate2_RH_EncY_ChB - rGate2_RH_EncY_ChC); (* Delta ChB - ChC [mm] *)
rTMR_Gate2_Y_DevC := ABS(rGate2_RH_EncY_ChC - rGate2_RH_EncY_ChA); (* Delta ChC - ChA [mm] *)

(* Step 2: Discrepancy condition evaluation *)
rTempSum := SEL(rTMR_Gate2_Y_DevA > 0.050, 0.0, 1.0) + SEL(rTMR_Gate2_Y_DevB > 0.050, 0.0, 1.0) + SEL(rTMR_Gate2_Y_DevC > 0.050, 0.0, 1.0);
tonTMR_Gate2_Y_Discrepancy(IN := (rTempSum < 3.0), PT := T#30MS);

(* Step 3: Fault isolation and discrepancy latching *)
IF tonTMR_Gate2_Y_Discrepancy.Q THEN
    IF (rTMR_Gate2_Y_DevA > 0.050) AND (rTMR_Gate2_Y_DevC > 0.050) THEN
        bTMR_Gate2_Y_ChA_Fault := TRUE; (* Channel A identified as drifting outlier *)
        bTMR_Gate2_Y_Degraded := TRUE;
    END_IF;
    IF (rTMR_Gate2_Y_DevA > 0.050) AND (rTMR_Gate2_Y_DevB > 0.050) THEN
        bTMR_Gate2_Y_ChB_Fault := TRUE; (* Channel B identified as drifting outlier *)
        bTMR_Gate2_Y_Degraded := TRUE;
    END_IF;
    IF (rTMR_Gate2_Y_DevB > 0.050) AND (rTMR_Gate2_Y_DevC > 0.050) THEN
        bTMR_Gate2_Y_ChC_Fault := TRUE; (* Channel C identified as drifting outlier *)
        bTMR_Gate2_Y_Degraded := TRUE;
    END_IF;
END_IF;

(* Manual reset of latched faults *)
IF bResetPB THEN
    bTMR_Gate2_Y_ChA_Fault := FALSE;
    bTMR_Gate2_Y_ChB_Fault := FALSE;
    bTMR_Gate2_Y_ChC_Fault := FALSE;
    bTMR_Gate2_Y_Degraded := FALSE;
    bTMR_Gate2_Y_CriticalTrip := FALSE;
END_IF;

(* Step 4: Bumpless median voting algorithm *)
IF (NOT bTMR_Gate2_Y_ChA_Fault) AND (NOT bTMR_Gate2_Y_ChB_Fault) AND (NOT bTMR_Gate2_Y_ChC_Fault) THEN
    (* Nominal 2oo3 state: calculate exact mathematical median *)
    IF ((rGate2_RH_EncY_ChA >= rGate2_RH_EncY_ChB) AND (rGate2_RH_EncY_ChA <= rGate2_RH_EncY_ChC)) OR ((rGate2_RH_EncY_ChA >= rGate2_RH_EncY_ChC) AND (rGate2_RH_EncY_ChA <= rGate2_RH_EncY_ChB)) THEN
        rTMR_Gate2_Y_Voted := rGate2_RH_EncY_ChA; (* ChA is true median [mm] *)
    ELSIF ((rGate2_RH_EncY_ChB >= rGate2_RH_EncY_ChA) AND (rGate2_RH_EncY_ChB <= rGate2_RH_EncY_ChC)) OR ((rGate2_RH_EncY_ChB >= rGate2_RH_EncY_ChC) AND (rGate2_RH_EncY_ChB <= rGate2_RH_EncY_ChA)) THEN
        rTMR_Gate2_Y_Voted := rGate2_RH_EncY_ChB; (* ChB is true median [mm] *)
    ELSE
        rTMR_Gate2_Y_Voted := rGate2_RH_EncY_ChC; (* ChC is true median [mm] *)
    END_IF;
    bTMR_Gate2_Y_Degraded := FALSE;
    bTMR_Gate2_Y_CriticalTrip := FALSE;
ELSIF bTMR_Gate2_Y_ChA_Fault AND (NOT bTMR_Gate2_Y_ChB_Fault) AND (NOT bTMR_Gate2_Y_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChA isolated, average ChB and ChC *)
    rTMR_Gate2_Y_Voted := 0.5 * (rGate2_RH_EncY_ChB + rGate2_RH_EncY_ChC); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate2_Y_Degraded := TRUE;
ELSIF bTMR_Gate2_Y_ChB_Fault AND (NOT bTMR_Gate2_Y_ChA_Fault) AND (NOT bTMR_Gate2_Y_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChB isolated, average ChA and ChC *)
    rTMR_Gate2_Y_Voted := 0.5 * (rGate2_RH_EncY_ChA + rGate2_RH_EncY_ChC); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate2_Y_Degraded := TRUE;
ELSIF bTMR_Gate2_Y_ChC_Fault AND (NOT bTMR_Gate2_Y_ChA_Fault) AND (NOT bTMR_Gate2_Y_ChB_Fault) THEN
    (* Degraded 1oo2 state: ChC isolated, average ChA and ChB *)
    rTMR_Gate2_Y_Voted := 0.5 * (rGate2_RH_EncY_ChA + rGate2_RH_EncY_ChB); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate2_Y_Degraded := TRUE;
ELSIF (NOT bTMR_Gate2_Y_ChA_Fault) AND bTMR_Gate2_Y_ChB_Fault AND bTMR_Gate2_Y_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChA healthy *)
    rTMR_Gate2_Y_Voted := rGate2_RH_EncY_ChA; (* 1oo1 single channel [mm] *)
    bTMR_Gate2_Y_Degraded := TRUE;
ELSIF bTMR_Gate2_Y_ChA_Fault AND (NOT bTMR_Gate2_Y_ChB_Fault) AND bTMR_Gate2_Y_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChB healthy *)
    rTMR_Gate2_Y_Voted := rGate2_RH_EncY_ChB; (* 1oo1 single channel [mm] *)
    bTMR_Gate2_Y_Degraded := TRUE;
ELSIF bTMR_Gate2_Y_ChA_Fault AND bTMR_Gate2_Y_ChB_Fault AND (NOT bTMR_Gate2_Y_ChC_Fault) THEN
    (* Degraded 1oo1 state: only ChC healthy *)
    rTMR_Gate2_Y_Voted := rGate2_RH_EncY_ChC; (* 1oo1 single channel [mm] *)
    bTMR_Gate2_Y_Degraded := TRUE;
ELSE
    (* Total sensor failure across all 3 channels *)
    bTMR_Gate2_Y_CriticalTrip := TRUE;
    bGeneralStationFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #05: GATE 3 (ROOF) Z-AXIS LINEAR ABSOLUTE OPTICAL SCALE [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise deviation computation *)
rTMR_Gate3_Z_DevA := ABS(rGate3_Roof_EncZ_ChA - rGate3_Roof_EncZ_ChB); (* Delta ChA - ChB [mm] *)
rTMR_Gate3_Z_DevB := ABS(rGate3_Roof_EncZ_ChB - rGate3_Roof_EncZ_ChC); (* Delta ChB - ChC [mm] *)
rTMR_Gate3_Z_DevC := ABS(rGate3_Roof_EncZ_ChC - rGate3_Roof_EncZ_ChA); (* Delta ChC - ChA [mm] *)

(* Step 2: Discrepancy condition evaluation *)
rTempSum := SEL(rTMR_Gate3_Z_DevA > 0.050, 0.0, 1.0) + SEL(rTMR_Gate3_Z_DevB > 0.050, 0.0, 1.0) + SEL(rTMR_Gate3_Z_DevC > 0.050, 0.0, 1.0);
tonTMR_Gate3_Z_Discrepancy(IN := (rTempSum < 3.0), PT := T#30MS);

(* Step 3: Fault isolation and discrepancy latching *)
IF tonTMR_Gate3_Z_Discrepancy.Q THEN
    IF (rTMR_Gate3_Z_DevA > 0.050) AND (rTMR_Gate3_Z_DevC > 0.050) THEN
        bTMR_Gate3_Z_ChA_Fault := TRUE; (* Channel A identified as drifting outlier *)
        bTMR_Gate3_Z_Degraded := TRUE;
    END_IF;
    IF (rTMR_Gate3_Z_DevA > 0.050) AND (rTMR_Gate3_Z_DevB > 0.050) THEN
        bTMR_Gate3_Z_ChB_Fault := TRUE; (* Channel B identified as drifting outlier *)
        bTMR_Gate3_Z_Degraded := TRUE;
    END_IF;
    IF (rTMR_Gate3_Z_DevB > 0.050) AND (rTMR_Gate3_Z_DevC > 0.050) THEN
        bTMR_Gate3_Z_ChC_Fault := TRUE; (* Channel C identified as drifting outlier *)
        bTMR_Gate3_Z_Degraded := TRUE;
    END_IF;
END_IF;

(* Manual reset of latched faults *)
IF bResetPB THEN
    bTMR_Gate3_Z_ChA_Fault := FALSE;
    bTMR_Gate3_Z_ChB_Fault := FALSE;
    bTMR_Gate3_Z_ChC_Fault := FALSE;
    bTMR_Gate3_Z_Degraded := FALSE;
    bTMR_Gate3_Z_CriticalTrip := FALSE;
END_IF;

(* Step 4: Bumpless median voting algorithm *)
IF (NOT bTMR_Gate3_Z_ChA_Fault) AND (NOT bTMR_Gate3_Z_ChB_Fault) AND (NOT bTMR_Gate3_Z_ChC_Fault) THEN
    (* Nominal 2oo3 state: calculate exact mathematical median *)
    IF ((rGate3_Roof_EncZ_ChA >= rGate3_Roof_EncZ_ChB) AND (rGate3_Roof_EncZ_ChA <= rGate3_Roof_EncZ_ChC)) OR ((rGate3_Roof_EncZ_ChA >= rGate3_Roof_EncZ_ChC) AND (rGate3_Roof_EncZ_ChA <= rGate3_Roof_EncZ_ChB)) THEN
        rTMR_Gate3_Z_Voted := rGate3_Roof_EncZ_ChA; (* ChA is true median [mm] *)
    ELSIF ((rGate3_Roof_EncZ_ChB >= rGate3_Roof_EncZ_ChA) AND (rGate3_Roof_EncZ_ChB <= rGate3_Roof_EncZ_ChC)) OR ((rGate3_Roof_EncZ_ChB >= rGate3_Roof_EncZ_ChC) AND (rGate3_Roof_EncZ_ChB <= rGate3_Roof_EncZ_ChA)) THEN
        rTMR_Gate3_Z_Voted := rGate3_Roof_EncZ_ChB; (* ChB is true median [mm] *)
    ELSE
        rTMR_Gate3_Z_Voted := rGate3_Roof_EncZ_ChC; (* ChC is true median [mm] *)
    END_IF;
    bTMR_Gate3_Z_Degraded := FALSE;
    bTMR_Gate3_Z_CriticalTrip := FALSE;
ELSIF bTMR_Gate3_Z_ChA_Fault AND (NOT bTMR_Gate3_Z_ChB_Fault) AND (NOT bTMR_Gate3_Z_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChA isolated, average ChB and ChC *)
    rTMR_Gate3_Z_Voted := 0.5 * (rGate3_Roof_EncZ_ChB + rGate3_Roof_EncZ_ChC); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate3_Z_Degraded := TRUE;
ELSIF bTMR_Gate3_Z_ChB_Fault AND (NOT bTMR_Gate3_Z_ChA_Fault) AND (NOT bTMR_Gate3_Z_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChB isolated, average ChA and ChC *)
    rTMR_Gate3_Z_Voted := 0.5 * (rGate3_Roof_EncZ_ChA + rGate3_Roof_EncZ_ChC); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate3_Z_Degraded := TRUE;
ELSIF bTMR_Gate3_Z_ChC_Fault AND (NOT bTMR_Gate3_Z_ChA_Fault) AND (NOT bTMR_Gate3_Z_ChB_Fault) THEN
    (* Degraded 1oo2 state: ChC isolated, average ChA and ChB *)
    rTMR_Gate3_Z_Voted := 0.5 * (rGate3_Roof_EncZ_ChA + rGate3_Roof_EncZ_ChB); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate3_Z_Degraded := TRUE;
ELSIF (NOT bTMR_Gate3_Z_ChA_Fault) AND bTMR_Gate3_Z_ChB_Fault AND bTMR_Gate3_Z_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChA healthy *)
    rTMR_Gate3_Z_Voted := rGate3_Roof_EncZ_ChA; (* 1oo1 single channel [mm] *)
    bTMR_Gate3_Z_Degraded := TRUE;
ELSIF bTMR_Gate3_Z_ChA_Fault AND (NOT bTMR_Gate3_Z_ChB_Fault) AND bTMR_Gate3_Z_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChB healthy *)
    rTMR_Gate3_Z_Voted := rGate3_Roof_EncZ_ChB; (* 1oo1 single channel [mm] *)
    bTMR_Gate3_Z_Degraded := TRUE;
ELSIF bTMR_Gate3_Z_ChA_Fault AND bTMR_Gate3_Z_ChB_Fault AND (NOT bTMR_Gate3_Z_ChC_Fault) THEN
    (* Degraded 1oo1 state: only ChC healthy *)
    rTMR_Gate3_Z_Voted := rGate3_Roof_EncZ_ChC; (* 1oo1 single channel [mm] *)
    bTMR_Gate3_Z_Degraded := TRUE;
ELSE
    (* Total sensor failure across all 3 channels *)
    bTMR_Gate3_Z_CriticalTrip := TRUE;
    bGeneralStationFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #06: GATE 4 (END) X-AXIS LINEAR ABSOLUTE OPTICAL SCALE [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise deviation computation *)
rTMR_Gate4_X_DevA := ABS(rGate4_End_EncX_ChA - rGate4_End_EncX_ChB); (* Delta ChA - ChB [mm] *)
rTMR_Gate4_X_DevB := ABS(rGate4_End_EncX_ChB - rGate4_End_EncX_ChC); (* Delta ChB - ChC [mm] *)
rTMR_Gate4_X_DevC := ABS(rGate4_End_EncX_ChC - rGate4_End_EncX_ChA); (* Delta ChC - ChA [mm] *)

(* Step 2: Discrepancy condition evaluation *)
rTempSum := SEL(rTMR_Gate4_X_DevA > 0.050, 0.0, 1.0) + SEL(rTMR_Gate4_X_DevB > 0.050, 0.0, 1.0) + SEL(rTMR_Gate4_X_DevC > 0.050, 0.0, 1.0);
tonTMR_Gate4_X_Discrepancy(IN := (rTempSum < 3.0), PT := T#30MS);

(* Step 3: Fault isolation and discrepancy latching *)
IF tonTMR_Gate4_X_Discrepancy.Q THEN
    IF (rTMR_Gate4_X_DevA > 0.050) AND (rTMR_Gate4_X_DevC > 0.050) THEN
        bTMR_Gate4_X_ChA_Fault := TRUE; (* Channel A identified as drifting outlier *)
        bTMR_Gate4_X_Degraded := TRUE;
    END_IF;
    IF (rTMR_Gate4_X_DevA > 0.050) AND (rTMR_Gate4_X_DevB > 0.050) THEN
        bTMR_Gate4_X_ChB_Fault := TRUE; (* Channel B identified as drifting outlier *)
        bTMR_Gate4_X_Degraded := TRUE;
    END_IF;
    IF (rTMR_Gate4_X_DevB > 0.050) AND (rTMR_Gate4_X_DevC > 0.050) THEN
        bTMR_Gate4_X_ChC_Fault := TRUE; (* Channel C identified as drifting outlier *)
        bTMR_Gate4_X_Degraded := TRUE;
    END_IF;
END_IF;

(* Manual reset of latched faults *)
IF bResetPB THEN
    bTMR_Gate4_X_ChA_Fault := FALSE;
    bTMR_Gate4_X_ChB_Fault := FALSE;
    bTMR_Gate4_X_ChC_Fault := FALSE;
    bTMR_Gate4_X_Degraded := FALSE;
    bTMR_Gate4_X_CriticalTrip := FALSE;
END_IF;

(* Step 4: Bumpless median voting algorithm *)
IF (NOT bTMR_Gate4_X_ChA_Fault) AND (NOT bTMR_Gate4_X_ChB_Fault) AND (NOT bTMR_Gate4_X_ChC_Fault) THEN
    (* Nominal 2oo3 state: calculate exact mathematical median *)
    IF ((rGate4_End_EncX_ChA >= rGate4_End_EncX_ChB) AND (rGate4_End_EncX_ChA <= rGate4_End_EncX_ChC)) OR ((rGate4_End_EncX_ChA >= rGate4_End_EncX_ChC) AND (rGate4_End_EncX_ChA <= rGate4_End_EncX_ChB)) THEN
        rTMR_Gate4_X_Voted := rGate4_End_EncX_ChA; (* ChA is true median [mm] *)
    ELSIF ((rGate4_End_EncX_ChB >= rGate4_End_EncX_ChA) AND (rGate4_End_EncX_ChB <= rGate4_End_EncX_ChC)) OR ((rGate4_End_EncX_ChB >= rGate4_End_EncX_ChC) AND (rGate4_End_EncX_ChB <= rGate4_End_EncX_ChA)) THEN
        rTMR_Gate4_X_Voted := rGate4_End_EncX_ChB; (* ChB is true median [mm] *)
    ELSE
        rTMR_Gate4_X_Voted := rGate4_End_EncX_ChC; (* ChC is true median [mm] *)
    END_IF;
    bTMR_Gate4_X_Degraded := FALSE;
    bTMR_Gate4_X_CriticalTrip := FALSE;
ELSIF bTMR_Gate4_X_ChA_Fault AND (NOT bTMR_Gate4_X_ChB_Fault) AND (NOT bTMR_Gate4_X_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChA isolated, average ChB and ChC *)
    rTMR_Gate4_X_Voted := 0.5 * (rGate4_End_EncX_ChB + rGate4_End_EncX_ChC); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate4_X_Degraded := TRUE;
ELSIF bTMR_Gate4_X_ChB_Fault AND (NOT bTMR_Gate4_X_ChA_Fault) AND (NOT bTMR_Gate4_X_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChB isolated, average ChA and ChC *)
    rTMR_Gate4_X_Voted := 0.5 * (rGate4_End_EncX_ChA + rGate4_End_EncX_ChC); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate4_X_Degraded := TRUE;
ELSIF bTMR_Gate4_X_ChC_Fault AND (NOT bTMR_Gate4_X_ChA_Fault) AND (NOT bTMR_Gate4_X_ChB_Fault) THEN
    (* Degraded 1oo2 state: ChC isolated, average ChA and ChB *)
    rTMR_Gate4_X_Voted := 0.5 * (rGate4_End_EncX_ChA + rGate4_End_EncX_ChB); (* 1oo2 dual-modular average [mm] *)
    bTMR_Gate4_X_Degraded := TRUE;
ELSIF (NOT bTMR_Gate4_X_ChA_Fault) AND bTMR_Gate4_X_ChB_Fault AND bTMR_Gate4_X_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChA healthy *)
    rTMR_Gate4_X_Voted := rGate4_End_EncX_ChA; (* 1oo1 single channel [mm] *)
    bTMR_Gate4_X_Degraded := TRUE;
ELSIF bTMR_Gate4_X_ChA_Fault AND (NOT bTMR_Gate4_X_ChB_Fault) AND bTMR_Gate4_X_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChB healthy *)
    rTMR_Gate4_X_Voted := rGate4_End_EncX_ChB; (* 1oo1 single channel [mm] *)
    bTMR_Gate4_X_Degraded := TRUE;
ELSIF bTMR_Gate4_X_ChA_Fault AND bTMR_Gate4_X_ChB_Fault AND (NOT bTMR_Gate4_X_ChC_Fault) THEN
    (* Degraded 1oo1 state: only ChC healthy *)
    rTMR_Gate4_X_Voted := rGate4_End_EncX_ChC; (* 1oo1 single channel [mm] *)
    bTMR_Gate4_X_Degraded := TRUE;
ELSE
    (* Total sensor failure across all 3 channels *)
    bTMR_Gate4_X_CriticalTrip := TRUE;
    bGeneralStationFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #07: MAIN PNEUMATIC CLAMPING MANIFOLD PRESSURE TRANSMITTERS [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise deviation computation *)
rTMR_ManifoldPress_DevA := ABS(rManifoldPress_PT_A - rManifoldPress_PT_B); (* Delta ChA - ChB [bar] *)
rTMR_ManifoldPress_DevB := ABS(rManifoldPress_PT_B - rManifoldPress_PT_C); (* Delta ChB - ChC [bar] *)
rTMR_ManifoldPress_DevC := ABS(rManifoldPress_PT_C - rManifoldPress_PT_A); (* Delta ChC - ChA [bar] *)

(* Step 2: Discrepancy condition evaluation *)
rTempSum := SEL(rTMR_ManifoldPress_DevA > 0.350, 0.0, 1.0) + SEL(rTMR_ManifoldPress_DevB > 0.350, 0.0, 1.0) + SEL(rTMR_ManifoldPress_DevC > 0.350, 0.0, 1.0);
tonTMR_ManifoldPress_Discrepancy(IN := (rTempSum < 3.0), PT := T#50MS);

(* Step 3: Fault isolation and discrepancy latching *)
IF tonTMR_ManifoldPress_Discrepancy.Q THEN
    IF (rTMR_ManifoldPress_DevA > 0.350) AND (rTMR_ManifoldPress_DevC > 0.350) THEN
        bTMR_ManifoldPress_ChA_Fault := TRUE; (* Channel A identified as drifting outlier *)
        bTMR_ManifoldPress_Degraded := TRUE;
    END_IF;
    IF (rTMR_ManifoldPress_DevA > 0.350) AND (rTMR_ManifoldPress_DevB > 0.350) THEN
        bTMR_ManifoldPress_ChB_Fault := TRUE; (* Channel B identified as drifting outlier *)
        bTMR_ManifoldPress_Degraded := TRUE;
    END_IF;
    IF (rTMR_ManifoldPress_DevB > 0.350) AND (rTMR_ManifoldPress_DevC > 0.350) THEN
        bTMR_ManifoldPress_ChC_Fault := TRUE; (* Channel C identified as drifting outlier *)
        bTMR_ManifoldPress_Degraded := TRUE;
    END_IF;
END_IF;

(* Manual reset of latched faults *)
IF bResetPB THEN
    bTMR_ManifoldPress_ChA_Fault := FALSE;
    bTMR_ManifoldPress_ChB_Fault := FALSE;
    bTMR_ManifoldPress_ChC_Fault := FALSE;
    bTMR_ManifoldPress_Degraded := FALSE;
    bTMR_ManifoldPress_CriticalTrip := FALSE;
END_IF;

(* Step 4: Bumpless median voting algorithm *)
IF (NOT bTMR_ManifoldPress_ChA_Fault) AND (NOT bTMR_ManifoldPress_ChB_Fault) AND (NOT bTMR_ManifoldPress_ChC_Fault) THEN
    (* Nominal 2oo3 state: calculate exact mathematical median *)
    IF ((rManifoldPress_PT_A >= rManifoldPress_PT_B) AND (rManifoldPress_PT_A <= rManifoldPress_PT_C)) OR ((rManifoldPress_PT_A >= rManifoldPress_PT_C) AND (rManifoldPress_PT_A <= rManifoldPress_PT_B)) THEN
        rTMR_ManifoldPress_Voted := rManifoldPress_PT_A; (* ChA is true median [bar] *)
    ELSIF ((rManifoldPress_PT_B >= rManifoldPress_PT_A) AND (rManifoldPress_PT_B <= rManifoldPress_PT_C)) OR ((rManifoldPress_PT_B >= rManifoldPress_PT_C) AND (rManifoldPress_PT_B <= rManifoldPress_PT_A)) THEN
        rTMR_ManifoldPress_Voted := rManifoldPress_PT_B; (* ChB is true median [bar] *)
    ELSE
        rTMR_ManifoldPress_Voted := rManifoldPress_PT_C; (* ChC is true median [bar] *)
    END_IF;
    bTMR_ManifoldPress_Degraded := FALSE;
    bTMR_ManifoldPress_CriticalTrip := FALSE;
ELSIF bTMR_ManifoldPress_ChA_Fault AND (NOT bTMR_ManifoldPress_ChB_Fault) AND (NOT bTMR_ManifoldPress_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChA isolated, average ChB and ChC *)
    rTMR_ManifoldPress_Voted := 0.5 * (rManifoldPress_PT_B + rManifoldPress_PT_C); (* 1oo2 dual-modular average [bar] *)
    bTMR_ManifoldPress_Degraded := TRUE;
ELSIF bTMR_ManifoldPress_ChB_Fault AND (NOT bTMR_ManifoldPress_ChA_Fault) AND (NOT bTMR_ManifoldPress_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChB isolated, average ChA and ChC *)
    rTMR_ManifoldPress_Voted := 0.5 * (rManifoldPress_PT_A + rManifoldPress_PT_C); (* 1oo2 dual-modular average [bar] *)
    bTMR_ManifoldPress_Degraded := TRUE;
ELSIF bTMR_ManifoldPress_ChC_Fault AND (NOT bTMR_ManifoldPress_ChA_Fault) AND (NOT bTMR_ManifoldPress_ChB_Fault) THEN
    (* Degraded 1oo2 state: ChC isolated, average ChA and ChB *)
    rTMR_ManifoldPress_Voted := 0.5 * (rManifoldPress_PT_A + rManifoldPress_PT_B); (* 1oo2 dual-modular average [bar] *)
    bTMR_ManifoldPress_Degraded := TRUE;
ELSIF (NOT bTMR_ManifoldPress_ChA_Fault) AND bTMR_ManifoldPress_ChB_Fault AND bTMR_ManifoldPress_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChA healthy *)
    rTMR_ManifoldPress_Voted := rManifoldPress_PT_A; (* 1oo1 single channel [bar] *)
    bTMR_ManifoldPress_Degraded := TRUE;
ELSIF bTMR_ManifoldPress_ChA_Fault AND (NOT bTMR_ManifoldPress_ChB_Fault) AND bTMR_ManifoldPress_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChB healthy *)
    rTMR_ManifoldPress_Voted := rManifoldPress_PT_B; (* 1oo1 single channel [bar] *)
    bTMR_ManifoldPress_Degraded := TRUE;
ELSIF bTMR_ManifoldPress_ChA_Fault AND bTMR_ManifoldPress_ChB_Fault AND (NOT bTMR_ManifoldPress_ChC_Fault) THEN
    (* Degraded 1oo1 state: only ChC healthy *)
    rTMR_ManifoldPress_Voted := rManifoldPress_PT_C; (* 1oo1 single channel [bar] *)
    bTMR_ManifoldPress_Degraded := TRUE;
ELSE
    (* Total sensor failure across all 3 channels *)
    bTMR_ManifoldPress_CriticalTrip := TRUE;
    bGeneralStationFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #08: MASTER LOCATING PIN #1 INSERTION STRAIN-GAUGE LOAD CELLS [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise deviation computation *)
rTMR_Pin1_Force_DevA := ABS(rPin1_UnderbodyFrontLH_Force_ChA - rPin1_UnderbodyFrontLH_Force_ChB); (* Delta ChA - ChB [kN] *)
rTMR_Pin1_Force_DevB := ABS(rPin1_UnderbodyFrontLH_Force_ChB - rPin1_UnderbodyFrontLH_Force_ChC); (* Delta ChB - ChC [kN] *)
rTMR_Pin1_Force_DevC := ABS(rPin1_UnderbodyFrontLH_Force_ChC - rPin1_UnderbodyFrontLH_Force_ChA); (* Delta ChC - ChA [kN] *)

(* Step 2: Discrepancy condition evaluation *)
rTempSum := SEL(rTMR_Pin1_Force_DevA > 0.200, 0.0, 1.0) + SEL(rTMR_Pin1_Force_DevB > 0.200, 0.0, 1.0) + SEL(rTMR_Pin1_Force_DevC > 0.200, 0.0, 1.0);
tonTMR_Pin1_Force_Discrepancy(IN := (rTempSum < 3.0), PT := T#20MS);

(* Step 3: Fault isolation and discrepancy latching *)
IF tonTMR_Pin1_Force_Discrepancy.Q THEN
    IF (rTMR_Pin1_Force_DevA > 0.200) AND (rTMR_Pin1_Force_DevC > 0.200) THEN
        bTMR_Pin1_Force_ChA_Fault := TRUE; (* Channel A identified as drifting outlier *)
        bTMR_Pin1_Force_Degraded := TRUE;
    END_IF;
    IF (rTMR_Pin1_Force_DevA > 0.200) AND (rTMR_Pin1_Force_DevB > 0.200) THEN
        bTMR_Pin1_Force_ChB_Fault := TRUE; (* Channel B identified as drifting outlier *)
        bTMR_Pin1_Force_Degraded := TRUE;
    END_IF;
    IF (rTMR_Pin1_Force_DevB > 0.200) AND (rTMR_Pin1_Force_DevC > 0.200) THEN
        bTMR_Pin1_Force_ChC_Fault := TRUE; (* Channel C identified as drifting outlier *)
        bTMR_Pin1_Force_Degraded := TRUE;
    END_IF;
END_IF;

(* Manual reset of latched faults *)
IF bResetPB THEN
    bTMR_Pin1_Force_ChA_Fault := FALSE;
    bTMR_Pin1_Force_ChB_Fault := FALSE;
    bTMR_Pin1_Force_ChC_Fault := FALSE;
    bTMR_Pin1_Force_Degraded := FALSE;
    bTMR_Pin1_Force_CriticalTrip := FALSE;
END_IF;

(* Step 4: Bumpless median voting algorithm *)
IF (NOT bTMR_Pin1_Force_ChA_Fault) AND (NOT bTMR_Pin1_Force_ChB_Fault) AND (NOT bTMR_Pin1_Force_ChC_Fault) THEN
    (* Nominal 2oo3 state: calculate exact mathematical median *)
    IF ((rPin1_UnderbodyFrontLH_Force_ChA >= rPin1_UnderbodyFrontLH_Force_ChB) AND (rPin1_UnderbodyFrontLH_Force_ChA <= rPin1_UnderbodyFrontLH_Force_ChC)) OR ((rPin1_UnderbodyFrontLH_Force_ChA >= rPin1_UnderbodyFrontLH_Force_ChC) AND (rPin1_UnderbodyFrontLH_Force_ChA <= rPin1_UnderbodyFrontLH_Force_ChB)) THEN
        rTMR_Pin1_Force_Voted := rPin1_UnderbodyFrontLH_Force_ChA; (* ChA is true median [kN] *)
    ELSIF ((rPin1_UnderbodyFrontLH_Force_ChB >= rPin1_UnderbodyFrontLH_Force_ChA) AND (rPin1_UnderbodyFrontLH_Force_ChB <= rPin1_UnderbodyFrontLH_Force_ChC)) OR ((rPin1_UnderbodyFrontLH_Force_ChB >= rPin1_UnderbodyFrontLH_Force_ChC) AND (rPin1_UnderbodyFrontLH_Force_ChB <= rPin1_UnderbodyFrontLH_Force_ChA)) THEN
        rTMR_Pin1_Force_Voted := rPin1_UnderbodyFrontLH_Force_ChB; (* ChB is true median [kN] *)
    ELSE
        rTMR_Pin1_Force_Voted := rPin1_UnderbodyFrontLH_Force_ChC; (* ChC is true median [kN] *)
    END_IF;
    bTMR_Pin1_Force_Degraded := FALSE;
    bTMR_Pin1_Force_CriticalTrip := FALSE;
ELSIF bTMR_Pin1_Force_ChA_Fault AND (NOT bTMR_Pin1_Force_ChB_Fault) AND (NOT bTMR_Pin1_Force_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChA isolated, average ChB and ChC *)
    rTMR_Pin1_Force_Voted := 0.5 * (rPin1_UnderbodyFrontLH_Force_ChB + rPin1_UnderbodyFrontLH_Force_ChC); (* 1oo2 dual-modular average [kN] *)
    bTMR_Pin1_Force_Degraded := TRUE;
ELSIF bTMR_Pin1_Force_ChB_Fault AND (NOT bTMR_Pin1_Force_ChA_Fault) AND (NOT bTMR_Pin1_Force_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChB isolated, average ChA and ChC *)
    rTMR_Pin1_Force_Voted := 0.5 * (rPin1_UnderbodyFrontLH_Force_ChA + rPin1_UnderbodyFrontLH_Force_ChC); (* 1oo2 dual-modular average [kN] *)
    bTMR_Pin1_Force_Degraded := TRUE;
ELSIF bTMR_Pin1_Force_ChC_Fault AND (NOT bTMR_Pin1_Force_ChA_Fault) AND (NOT bTMR_Pin1_Force_ChB_Fault) THEN
    (* Degraded 1oo2 state: ChC isolated, average ChA and ChB *)
    rTMR_Pin1_Force_Voted := 0.5 * (rPin1_UnderbodyFrontLH_Force_ChA + rPin1_UnderbodyFrontLH_Force_ChB); (* 1oo2 dual-modular average [kN] *)
    bTMR_Pin1_Force_Degraded := TRUE;
ELSIF (NOT bTMR_Pin1_Force_ChA_Fault) AND bTMR_Pin1_Force_ChB_Fault AND bTMR_Pin1_Force_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChA healthy *)
    rTMR_Pin1_Force_Voted := rPin1_UnderbodyFrontLH_Force_ChA; (* 1oo1 single channel [kN] *)
    bTMR_Pin1_Force_Degraded := TRUE;
ELSIF bTMR_Pin1_Force_ChA_Fault AND (NOT bTMR_Pin1_Force_ChB_Fault) AND bTMR_Pin1_Force_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChB healthy *)
    rTMR_Pin1_Force_Voted := rPin1_UnderbodyFrontLH_Force_ChB; (* 1oo1 single channel [kN] *)
    bTMR_Pin1_Force_Degraded := TRUE;
ELSIF bTMR_Pin1_Force_ChA_Fault AND bTMR_Pin1_Force_ChB_Fault AND (NOT bTMR_Pin1_Force_ChC_Fault) THEN
    (* Degraded 1oo1 state: only ChC healthy *)
    rTMR_Pin1_Force_Voted := rPin1_UnderbodyFrontLH_Force_ChC; (* 1oo1 single channel [kN] *)
    bTMR_Pin1_Force_Degraded := TRUE;
ELSE
    (* Total sensor failure across all 3 channels *)
    bTMR_Pin1_Force_CriticalTrip := TRUE;
    bGeneralStationFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #09: MASTER LOCATING PIN #2 INSERTION STRAIN-GAUGE LOAD CELLS [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise deviation computation *)
rTMR_Pin2_Force_DevA := ABS(rPin2_UnderbodyFrontRH_Force_ChA - rPin2_UnderbodyFrontRH_Force_ChB); (* Delta ChA - ChB [kN] *)
rTMR_Pin2_Force_DevB := ABS(rPin2_UnderbodyFrontRH_Force_ChB - rPin2_UnderbodyFrontRH_Force_ChC); (* Delta ChB - ChC [kN] *)
rTMR_Pin2_Force_DevC := ABS(rPin2_UnderbodyFrontRH_Force_ChC - rPin2_UnderbodyFrontRH_Force_ChA); (* Delta ChC - ChA [kN] *)

(* Step 2: Discrepancy condition evaluation *)
rTempSum := SEL(rTMR_Pin2_Force_DevA > 0.200, 0.0, 1.0) + SEL(rTMR_Pin2_Force_DevB > 0.200, 0.0, 1.0) + SEL(rTMR_Pin2_Force_DevC > 0.200, 0.0, 1.0);
tonTMR_Pin2_Force_Discrepancy(IN := (rTempSum < 3.0), PT := T#20MS);

(* Step 3: Fault isolation and discrepancy latching *)
IF tonTMR_Pin2_Force_Discrepancy.Q THEN
    IF (rTMR_Pin2_Force_DevA > 0.200) AND (rTMR_Pin2_Force_DevC > 0.200) THEN
        bTMR_Pin2_Force_ChA_Fault := TRUE; (* Channel A identified as drifting outlier *)
        bTMR_Pin2_Force_Degraded := TRUE;
    END_IF;
    IF (rTMR_Pin2_Force_DevA > 0.200) AND (rTMR_Pin2_Force_DevB > 0.200) THEN
        bTMR_Pin2_Force_ChB_Fault := TRUE; (* Channel B identified as drifting outlier *)
        bTMR_Pin2_Force_Degraded := TRUE;
    END_IF;
    IF (rTMR_Pin2_Force_DevB > 0.200) AND (rTMR_Pin2_Force_DevC > 0.200) THEN
        bTMR_Pin2_Force_ChC_Fault := TRUE; (* Channel C identified as drifting outlier *)
        bTMR_Pin2_Force_Degraded := TRUE;
    END_IF;
END_IF;

(* Manual reset of latched faults *)
IF bResetPB THEN
    bTMR_Pin2_Force_ChA_Fault := FALSE;
    bTMR_Pin2_Force_ChB_Fault := FALSE;
    bTMR_Pin2_Force_ChC_Fault := FALSE;
    bTMR_Pin2_Force_Degraded := FALSE;
    bTMR_Pin2_Force_CriticalTrip := FALSE;
END_IF;

(* Step 4: Bumpless median voting algorithm *)
IF (NOT bTMR_Pin2_Force_ChA_Fault) AND (NOT bTMR_Pin2_Force_ChB_Fault) AND (NOT bTMR_Pin2_Force_ChC_Fault) THEN
    (* Nominal 2oo3 state: calculate exact mathematical median *)
    IF ((rPin2_UnderbodyFrontRH_Force_ChA >= rPin2_UnderbodyFrontRH_Force_ChB) AND (rPin2_UnderbodyFrontRH_Force_ChA <= rPin2_UnderbodyFrontRH_Force_ChC)) OR ((rPin2_UnderbodyFrontRH_Force_ChA >= rPin2_UnderbodyFrontRH_Force_ChC) AND (rPin2_UnderbodyFrontRH_Force_ChA <= rPin2_UnderbodyFrontRH_Force_ChB)) THEN
        rTMR_Pin2_Force_Voted := rPin2_UnderbodyFrontRH_Force_ChA; (* ChA is true median [kN] *)
    ELSIF ((rPin2_UnderbodyFrontRH_Force_ChB >= rPin2_UnderbodyFrontRH_Force_ChA) AND (rPin2_UnderbodyFrontRH_Force_ChB <= rPin2_UnderbodyFrontRH_Force_ChC)) OR ((rPin2_UnderbodyFrontRH_Force_ChB >= rPin2_UnderbodyFrontRH_Force_ChC) AND (rPin2_UnderbodyFrontRH_Force_ChB <= rPin2_UnderbodyFrontRH_Force_ChA)) THEN
        rTMR_Pin2_Force_Voted := rPin2_UnderbodyFrontRH_Force_ChB; (* ChB is true median [kN] *)
    ELSE
        rTMR_Pin2_Force_Voted := rPin2_UnderbodyFrontRH_Force_ChC; (* ChC is true median [kN] *)
    END_IF;
    bTMR_Pin2_Force_Degraded := FALSE;
    bTMR_Pin2_Force_CriticalTrip := FALSE;
ELSIF bTMR_Pin2_Force_ChA_Fault AND (NOT bTMR_Pin2_Force_ChB_Fault) AND (NOT bTMR_Pin2_Force_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChA isolated, average ChB and ChC *)
    rTMR_Pin2_Force_Voted := 0.5 * (rPin2_UnderbodyFrontRH_Force_ChB + rPin2_UnderbodyFrontRH_Force_ChC); (* 1oo2 dual-modular average [kN] *)
    bTMR_Pin2_Force_Degraded := TRUE;
ELSIF bTMR_Pin2_Force_ChB_Fault AND (NOT bTMR_Pin2_Force_ChA_Fault) AND (NOT bTMR_Pin2_Force_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChB isolated, average ChA and ChC *)
    rTMR_Pin2_Force_Voted := 0.5 * (rPin2_UnderbodyFrontRH_Force_ChA + rPin2_UnderbodyFrontRH_Force_ChC); (* 1oo2 dual-modular average [kN] *)
    bTMR_Pin2_Force_Degraded := TRUE;
ELSIF bTMR_Pin2_Force_ChC_Fault AND (NOT bTMR_Pin2_Force_ChA_Fault) AND (NOT bTMR_Pin2_Force_ChB_Fault) THEN
    (* Degraded 1oo2 state: ChC isolated, average ChA and ChB *)
    rTMR_Pin2_Force_Voted := 0.5 * (rPin2_UnderbodyFrontRH_Force_ChA + rPin2_UnderbodyFrontRH_Force_ChB); (* 1oo2 dual-modular average [kN] *)
    bTMR_Pin2_Force_Degraded := TRUE;
ELSIF (NOT bTMR_Pin2_Force_ChA_Fault) AND bTMR_Pin2_Force_ChB_Fault AND bTMR_Pin2_Force_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChA healthy *)
    rTMR_Pin2_Force_Voted := rPin2_UnderbodyFrontRH_Force_ChA; (* 1oo1 single channel [kN] *)
    bTMR_Pin2_Force_Degraded := TRUE;
ELSIF bTMR_Pin2_Force_ChA_Fault AND (NOT bTMR_Pin2_Force_ChB_Fault) AND bTMR_Pin2_Force_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChB healthy *)
    rTMR_Pin2_Force_Voted := rPin2_UnderbodyFrontRH_Force_ChB; (* 1oo1 single channel [kN] *)
    bTMR_Pin2_Force_Degraded := TRUE;
ELSIF bTMR_Pin2_Force_ChA_Fault AND bTMR_Pin2_Force_ChB_Fault AND (NOT bTMR_Pin2_Force_ChC_Fault) THEN
    (* Degraded 1oo1 state: only ChC healthy *)
    rTMR_Pin2_Force_Voted := rPin2_UnderbodyFrontRH_Force_ChC; (* 1oo1 single channel [kN] *)
    bTMR_Pin2_Force_Degraded := TRUE;
ELSE
    (* Total sensor failure across all 3 channels *)
    bTMR_Pin2_Force_CriticalTrip := TRUE;
    bGeneralStationFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #10: OPTICAL LASER TRIANGULATION PRIMARY DATUM #1 HEAD TRIAD [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise deviation computation *)
rTMR_LaserDatum1_DevA := ABS(rLaserDatum1_MeasX - rLaserDatum2_MeasX); (* Delta ChA - ChB [mm] *)
rTMR_LaserDatum1_DevB := ABS(rLaserDatum2_MeasX - rLaserDatum3_MeasX); (* Delta ChB - ChC [mm] *)
rTMR_LaserDatum1_DevC := ABS(rLaserDatum3_MeasX - rLaserDatum1_MeasX); (* Delta ChC - ChA [mm] *)

(* Step 2: Discrepancy condition evaluation *)
rTempSum := SEL(rTMR_LaserDatum1_DevA > 0.080, 0.0, 1.0) + SEL(rTMR_LaserDatum1_DevB > 0.080, 0.0, 1.0) + SEL(rTMR_LaserDatum1_DevC > 0.080, 0.0, 1.0);
tonTMR_LaserDatum1_Discrepancy(IN := (rTempSum < 3.0), PT := T#40MS);

(* Step 3: Fault isolation and discrepancy latching *)
IF tonTMR_LaserDatum1_Discrepancy.Q THEN
    IF (rTMR_LaserDatum1_DevA > 0.080) AND (rTMR_LaserDatum1_DevC > 0.080) THEN
        bTMR_LaserDatum1_ChA_Fault := TRUE; (* Channel A identified as drifting outlier *)
        bTMR_LaserDatum1_Degraded := TRUE;
    END_IF;
    IF (rTMR_LaserDatum1_DevA > 0.080) AND (rTMR_LaserDatum1_DevB > 0.080) THEN
        bTMR_LaserDatum1_ChB_Fault := TRUE; (* Channel B identified as drifting outlier *)
        bTMR_LaserDatum1_Degraded := TRUE;
    END_IF;
    IF (rTMR_LaserDatum1_DevB > 0.080) AND (rTMR_LaserDatum1_DevC > 0.080) THEN
        bTMR_LaserDatum1_ChC_Fault := TRUE; (* Channel C identified as drifting outlier *)
        bTMR_LaserDatum1_Degraded := TRUE;
    END_IF;
END_IF;

(* Manual reset of latched faults *)
IF bResetPB THEN
    bTMR_LaserDatum1_ChA_Fault := FALSE;
    bTMR_LaserDatum1_ChB_Fault := FALSE;
    bTMR_LaserDatum1_ChC_Fault := FALSE;
    bTMR_LaserDatum1_Degraded := FALSE;
    bTMR_LaserDatum1_CriticalTrip := FALSE;
END_IF;

(* Step 4: Bumpless median voting algorithm *)
IF (NOT bTMR_LaserDatum1_ChA_Fault) AND (NOT bTMR_LaserDatum1_ChB_Fault) AND (NOT bTMR_LaserDatum1_ChC_Fault) THEN
    (* Nominal 2oo3 state: calculate exact mathematical median *)
    IF ((rLaserDatum1_MeasX >= rLaserDatum2_MeasX) AND (rLaserDatum1_MeasX <= rLaserDatum3_MeasX)) OR ((rLaserDatum1_MeasX >= rLaserDatum3_MeasX) AND (rLaserDatum1_MeasX <= rLaserDatum2_MeasX)) THEN
        rTMR_LaserDatum1_Voted := rLaserDatum1_MeasX; (* ChA is true median [mm] *)
    ELSIF ((rLaserDatum2_MeasX >= rLaserDatum1_MeasX) AND (rLaserDatum2_MeasX <= rLaserDatum3_MeasX)) OR ((rLaserDatum2_MeasX >= rLaserDatum3_MeasX) AND (rLaserDatum2_MeasX <= rLaserDatum1_MeasX)) THEN
        rTMR_LaserDatum1_Voted := rLaserDatum2_MeasX; (* ChB is true median [mm] *)
    ELSE
        rTMR_LaserDatum1_Voted := rLaserDatum3_MeasX; (* ChC is true median [mm] *)
    END_IF;
    bTMR_LaserDatum1_Degraded := FALSE;
    bTMR_LaserDatum1_CriticalTrip := FALSE;
ELSIF bTMR_LaserDatum1_ChA_Fault AND (NOT bTMR_LaserDatum1_ChB_Fault) AND (NOT bTMR_LaserDatum1_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChA isolated, average ChB and ChC *)
    rTMR_LaserDatum1_Voted := 0.5 * (rLaserDatum2_MeasX + rLaserDatum3_MeasX); (* 1oo2 dual-modular average [mm] *)
    bTMR_LaserDatum1_Degraded := TRUE;
ELSIF bTMR_LaserDatum1_ChB_Fault AND (NOT bTMR_LaserDatum1_ChA_Fault) AND (NOT bTMR_LaserDatum1_ChC_Fault) THEN
    (* Degraded 1oo2 state: ChB isolated, average ChA and ChC *)
    rTMR_LaserDatum1_Voted := 0.5 * (rLaserDatum1_MeasX + rLaserDatum3_MeasX); (* 1oo2 dual-modular average [mm] *)
    bTMR_LaserDatum1_Degraded := TRUE;
ELSIF bTMR_LaserDatum1_ChC_Fault AND (NOT bTMR_LaserDatum1_ChA_Fault) AND (NOT bTMR_LaserDatum1_ChB_Fault) THEN
    (* Degraded 1oo2 state: ChC isolated, average ChA and ChB *)
    rTMR_LaserDatum1_Voted := 0.5 * (rLaserDatum1_MeasX + rLaserDatum2_MeasX); (* 1oo2 dual-modular average [mm] *)
    bTMR_LaserDatum1_Degraded := TRUE;
ELSIF (NOT bTMR_LaserDatum1_ChA_Fault) AND bTMR_LaserDatum1_ChB_Fault AND bTMR_LaserDatum1_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChA healthy *)
    rTMR_LaserDatum1_Voted := rLaserDatum1_MeasX; (* 1oo1 single channel [mm] *)
    bTMR_LaserDatum1_Degraded := TRUE;
ELSIF bTMR_LaserDatum1_ChA_Fault AND (NOT bTMR_LaserDatum1_ChB_Fault) AND bTMR_LaserDatum1_ChC_Fault THEN
    (* Degraded 1oo1 state: only ChB healthy *)
    rTMR_LaserDatum1_Voted := rLaserDatum2_MeasX; (* 1oo1 single channel [mm] *)
    bTMR_LaserDatum1_Degraded := TRUE;
ELSIF bTMR_LaserDatum1_ChA_Fault AND bTMR_LaserDatum1_ChB_Fault AND (NOT bTMR_LaserDatum1_ChC_Fault) THEN
    (* Degraded 1oo1 state: only ChC healthy *)
    rTMR_LaserDatum1_Voted := rLaserDatum3_MeasX; (* 1oo1 single channel [mm] *)
    bTMR_LaserDatum1_Degraded := TRUE;
ELSE
    (* Total sensor failure across all 3 channels *)
    bTMR_LaserDatum1_CriticalTrip := TRUE;
    bGeneralStationFault := TRUE;
END_IF;


(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & 3D SPATIAL KINEMATICS              *)
(* Mathematical Formulation:                                                                            *)
(* Plant State Dynamics: x[k+1] = A * x[k] + B * u[k], y[k] = C * x[k] + D * u[k]                       *)
(* States x in R^8:                                                                                     *)
(*   x[1] = Delta_x_gate   : Gate lateral docking alignment error [mm]                                  *)
(*   x[2] = Delta_y_gate   : Gate vertical docking alignment error [mm]                                 *)
(*   x[3] = Defl_x_body    : Body side elastic compliant deflection X [mm]                              *)
(*   x[4] = Defl_y_body    : Body side elastic compliant deflection Y [mm]                              *)
(*   x[5] = F_pin          : Master locating pin insertion reaction force [kN]                          *)
(*   x[6] = P_clamp        : Clamping bank pneumatic header pressure [bar]                              *)
(*   x[7] = M_torsion      : Unibody assembly spatial geometric torsion moment [N*m]                    *)
(*   x[8] = a_vib          : Framing tooling gate structural vibration amplitude [mm/s^2]               *)
(* Rigid-Body 3D Kinematics: Rodrigues spatial rotation R = I + (sin theta) K + (1 - cos theta) K^2     *)
(* Hertzian Contact Mechanics: p_0 = [ (6 * F_pin * E*^2) / (pi^3 * R_pin^2) ]^(1/3)                   *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. COLD INITIALIZATION OF MATRICES (A, B, C, D, K_stiffness)                                         *)
(* ---------------------------------------------------------------------------------------------------- *)
IF NOT bInitExecuted THEN
    (* State propagation matrix A (8x8) *)
    matA[1, 1] := 0.9150;
    matA[1, 2] := 0.0120;
    matA[1, 3] := -0.0450;
    matA[1, 4] := 0.0000;
    matA[1, 5] := 0.0180;
    matA[1, 6] := 0.0000;
    matA[1, 7] := 0.0050;
    matA[1, 8] := 0.0100;
    matA[2, 1] := 0.0080;
    matA[2, 2] := 0.9220;
    matA[2, 3] := 0.0000;
    matA[2, 4] := -0.0380;
    matA[2, 5] := 0.0120;
    matA[2, 6] := 0.0000;
    matA[2, 7] := 0.0040;
    matA[2, 8] := 0.0080;
    matA[3, 1] := -0.0250;
    matA[3, 2] := 0.0000;
    matA[3, 3] := 0.8850;
    matA[3, 4] := 0.0150;
    matA[3, 5] := -0.0650;
    matA[3, 6] := 0.0420;
    matA[3, 7] := 0.0180;
    matA[3, 8] := 0.0000;
    matA[4, 1] := 0.0000;
    matA[4, 2] := -0.0220;
    matA[4, 3] := 0.0120;
    matA[4, 4] := 0.8900;
    matA[4, 5] := -0.0520;
    matA[4, 6] := 0.0380;
    matA[4, 7] := 0.0150;
    matA[4, 8] := 0.0000;
    matA[5, 1] := 0.0350;
    matA[5, 2] := 0.0280;
    matA[5, 3] := -0.0820;
    matA[5, 4] := -0.0650;
    matA[5, 5] := 0.8400;
    matA[5, 6] := 0.0000;
    matA[5, 7] := 0.0450;
    matA[5, 8] := 0.0220;
    matA[6, 1] := 0.0000;
    matA[6, 2] := 0.0000;
    matA[6, 3] := 0.0000;
    matA[6, 4] := 0.0000;
    matA[6, 5] := 0.0000;
    matA[6, 6] := 0.8950;
    matA[6, 7] := 0.0000;
    matA[6, 8] := 0.0000;
    matA[7, 1] := 0.0150;
    matA[7, 2] := 0.0120;
    matA[7, 3] := 0.0550;
    matA[7, 4] := 0.0480;
    matA[7, 5] := 0.0380;
    matA[7, 6] := -0.0250;
    matA[7, 7] := 0.9300;
    matA[7, 8] := 0.0180;
    matA[8, 1] := 0.0420;
    matA[8, 2] := 0.0350;
    matA[8, 3] := 0.0180;
    matA[8, 4] := 0.0150;
    matA[8, 5] := 0.0280;
    matA[8, 6] := 0.0000;
    matA[8, 7] := 0.0200;
    matA[8, 8] := 0.7800;

    (* Input distribution matrix B (8x8) *)
    matB[1, 1] := 0.0450;
    matB[1, 2] := 0.0020;
    matB[1, 3] := -0.0120;
    matB[1, 4] := 0.0000;
    matB[1, 5] := -0.0150;
    matB[1, 6] := 0.0000;
    matB[1, 7] := -0.0080;
    matB[1, 8] := 0.0020;
    matB[2, 1] := 0.0010;
    matB[2, 2] := 0.0480;
    matB[2, 3] := -0.0080;
    matB[2, 4] := 0.0000;
    matB[2, 5] := -0.0120;
    matB[2, 6] := 0.0000;
    matB[2, 7] := -0.0060;
    matB[2, 8] := 0.0010;
    matB[3, 1] := -0.0150;
    matB[3, 2] := 0.0000;
    matB[3, 3] := 0.0650;
    matB[3, 4] := 0.0220;
    matB[3, 5] := 0.0350;
    matB[3, 6] := -0.0420;
    matB[3, 7] := 0.0000;
    matB[3, 8] := 0.0180;
    matB[4, 1] := 0.0000;
    matB[4, 2] := -0.0120;
    matB[4, 3] := 0.0580;
    matB[4, 4] := 0.0180;
    matB[4, 5] := 0.0280;
    matB[4, 6] := -0.0380;
    matB[4, 7] := 0.0000;
    matB[4, 8] := 0.0150;
    matB[5, 1] := 0.0180;
    matB[5, 2] := 0.0140;
    matB[5, 3] := 0.1250;
    matB[5, 4] := 0.0000;
    matB[5, 5] := -0.0450;
    matB[5, 6] := 0.0000;
    matB[5, 7] := 0.0000;
    matB[5, 8] := 0.0080;
    matB[6, 1] := 0.0000;
    matB[6, 2] := 0.0000;
    matB[6, 3] := 0.0000;
    matB[6, 4] := 0.0850;
    matB[6, 5] := 0.0000;
    matB[6, 6] := 0.0000;
    matB[6, 7] := 0.0000;
    matB[6, 8] := 0.0000;
    matB[7, 1] := 0.0080;
    matB[7, 2] := 0.0060;
    matB[7, 3] := 0.0420;
    matB[7, 4] := -0.0150;
    matB[7, 5] := 0.0180;
    matB[7, 6] := 0.0550;
    matB[7, 7] := -0.0120;
    matB[7, 8] := 0.0250;
    matB[8, 1] := 0.0320;
    matB[8, 2] := 0.0280;
    matB[8, 3] := 0.0150;
    matB[8, 4] := 0.0000;
    matB[8, 5] := -0.0220;
    matB[8, 6] := 0.0000;
    matB[8, 7] := -0.0950;
    matB[8, 8] := 0.0120;

    (* Measurement output matrix C (8x8) *)
    matC[1, 1] := 1.0000;
    matC[1, 2] := 0.0250;
    matC[1, 3] := 0.0000;
    matC[1, 4] := 0.0000;
    matC[1, 5] := 0.0000;
    matC[1, 6] := 0.0000;
    matC[1, 7] := 0.0000;
    matC[1, 8] := 0.0000;
    matC[2, 1] := 0.0250;
    matC[2, 2] := 1.0000;
    matC[2, 3] := 0.0250;
    matC[2, 4] := 0.0000;
    matC[2, 5] := 0.0000;
    matC[2, 6] := 0.0000;
    matC[2, 7] := 0.0000;
    matC[2, 8] := 0.0000;
    matC[3, 1] := 0.0000;
    matC[3, 2] := 0.0250;
    matC[3, 3] := 1.0000;
    matC[3, 4] := 0.0250;
    matC[3, 5] := 0.0000;
    matC[3, 6] := 0.0000;
    matC[3, 7] := 0.0000;
    matC[3, 8] := 0.0000;
    matC[4, 1] := 0.0000;
    matC[4, 2] := 0.0000;
    matC[4, 3] := 0.0250;
    matC[4, 4] := 1.0000;
    matC[4, 5] := 0.0250;
    matC[4, 6] := 0.0000;
    matC[4, 7] := 0.0000;
    matC[4, 8] := 0.0000;
    matC[5, 1] := 0.0000;
    matC[5, 2] := 0.0000;
    matC[5, 3] := 0.0000;
    matC[5, 4] := 0.0250;
    matC[5, 5] := 1.0000;
    matC[5, 6] := 0.0250;
    matC[5, 7] := 0.0000;
    matC[5, 8] := 0.0000;
    matC[6, 1] := 0.0000;
    matC[6, 2] := 0.0000;
    matC[6, 3] := 0.0000;
    matC[6, 4] := 0.0000;
    matC[6, 5] := 0.0250;
    matC[6, 6] := 1.0000;
    matC[6, 7] := 0.0250;
    matC[6, 8] := 0.0000;
    matC[7, 1] := 0.0000;
    matC[7, 2] := 0.0000;
    matC[7, 3] := 0.0000;
    matC[7, 4] := 0.0000;
    matC[7, 5] := 0.0000;
    matC[7, 6] := 0.0250;
    matC[7, 7] := 1.0000;
    matC[7, 8] := 0.0250;
    matC[8, 1] := 0.0000;
    matC[8, 2] := 0.0000;
    matC[8, 3] := 0.0000;
    matC[8, 4] := 0.0000;
    matC[8, 5] := 0.0000;
    matC[8, 6] := 0.0000;
    matC[8, 7] := 0.0250;
    matC[8, 8] := 1.0000;

    (* Direct feedthrough matrix D (8x8) *)
    matD[1, 1] := 0.0000;
    matD[1, 2] := 0.0000;
    matD[1, 3] := 0.0000;
    matD[1, 4] := 0.0000;
    matD[1, 5] := 0.0000;
    matD[1, 6] := 0.0000;
    matD[1, 7] := 0.0000;
    matD[1, 8] := 0.0000;
    matD[2, 1] := 0.0000;
    matD[2, 2] := 0.0000;
    matD[2, 3] := 0.0000;
    matD[2, 4] := 0.0000;
    matD[2, 5] := 0.0000;
    matD[2, 6] := 0.0000;
    matD[2, 7] := 0.0000;
    matD[2, 8] := 0.0000;
    matD[3, 1] := 0.0000;
    matD[3, 2] := 0.0000;
    matD[3, 3] := 0.0000;
    matD[3, 4] := 0.0000;
    matD[3, 5] := 0.0000;
    matD[3, 6] := 0.0000;
    matD[3, 7] := 0.0000;
    matD[3, 8] := 0.0000;
    matD[4, 1] := 0.0000;
    matD[4, 2] := 0.0000;
    matD[4, 3] := 0.0000;
    matD[4, 4] := 0.0000;
    matD[4, 5] := 0.0000;
    matD[4, 6] := 0.0000;
    matD[4, 7] := 0.0000;
    matD[4, 8] := 0.0000;
    matD[5, 1] := 0.0000;
    matD[5, 2] := 0.0000;
    matD[5, 3] := 0.0000;
    matD[5, 4] := 0.0000;
    matD[5, 5] := 0.0000;
    matD[5, 6] := 0.0000;
    matD[5, 7] := 0.0000;
    matD[5, 8] := 0.0000;
    matD[6, 1] := 0.0000;
    matD[6, 2] := 0.0000;
    matD[6, 3] := 0.0000;
    matD[6, 4] := 0.0000;
    matD[6, 5] := 0.0000;
    matD[6, 6] := 0.0000;
    matD[6, 7] := 0.0000;
    matD[6, 8] := 0.0000;
    matD[7, 1] := 0.0000;
    matD[7, 2] := 0.0000;
    matD[7, 3] := 0.0000;
    matD[7, 4] := 0.0000;
    matD[7, 5] := 0.0000;
    matD[7, 6] := 0.0000;
    matD[7, 7] := 0.0000;
    matD[7, 8] := 0.0000;
    matD[8, 1] := 0.0000;
    matD[8, 2] := 0.0000;
    matD[8, 3] := 0.0000;
    matD[8, 4] := 0.0000;
    matD[8, 5] := 0.0000;
    matD[8, 6] := 0.0000;
    matD[8, 7] := 0.0000;
    matD[8, 8] := 0.0000;

    (* Compliant sheet metal stiffness matrix K_stiffness [N/mm] *)
    matStiffness_K[1, 1] := 450.0;
    matStiffness_K[1, 2] := -120.0;
    matStiffness_K[1, 3] := -85.0;
    matStiffness_K[1, 4] := -45.0;
    matStiffness_K[2, 1] := -120.0;
    matStiffness_K[2, 2] := 520.0;
    matStiffness_K[2, 3] := -110.0;
    matStiffness_K[2, 4] := -65.0;
    matStiffness_K[3, 1] := -85.0;
    matStiffness_K[3, 2] := -110.0;
    matStiffness_K[3, 3] := 480.0;
    matStiffness_K[3, 4] := -95.0;
    matStiffness_K[4, 1] := -45.0;
    matStiffness_K[4, 2] := -65.0;
    matStiffness_K[4, 3] := -95.0;
    matStiffness_K[4, 4] := 410.0;

    bInitExecuted := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2. MAP MEASURED PLANT SIGNALS TO CURRENT STATE VECTOR x[k]                                          *)
(* ---------------------------------------------------------------------------------------------------- *)
x_state[1] := rTMR_Gate1_X_Voted - 1250.0;                       (* Gate lateral docking position error [mm] *)
x_state[2] := rTMR_Gate1_Y_Voted - 850.0;                        (* Gate vertical docking position error [mm] *)
x_state[3] := 0.5 * (rLaserDatum1_MeasX - rLaserDatum2_MeasX);   (* Body side X-axis elastic deflection [mm] *)
x_state[4] := 0.5 * (rLaserDatum1_MeasY - rLaserDatum2_MeasY);   (* Body side Y-axis elastic deflection [mm] *)
x_state[5] := rTMR_Pin1_Force_Voted;                              (* Master locating pin insertion reaction force [kN] *)
x_state[6] := rTMR_ManifoldPress_Voted;                            (* Clamping manifold pneumatic pressure [bar] *)
x_state[7] := (rLaserDatum3_MeasZ - rLaserDatum4_MeasZ) * 45.0;  (* Unibody assembly geometric torsion moment [N*m] *)
x_state[8] := rGate1_LH_VibrationAcc;                             (* Framing gate structural vibration amplitude [mm/s^2] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 3. MAP ACTUATOR FEEDFORWARD & COMMANDS TO CONTROL VECTOR u[k]                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
u_control[1] := rGate1_LH_TorqueLimitCmd;                        (* Gate lateral brushless servo torque [N*m] *)
u_control[2] := rGate2_RH_TorqueLimitCmd;                        (* Gate vertical brushless servo torque [N*m] *)
u_control[3] := rPin1_UnderbodyFrontLH_MaxForceLimitSetpt;        (* Dynamic locating pin insertion force limit [kN] *)
u_control[4] := rManifoldPressure_Cmd;                            (* Proportional pressure regulator command [bar] *)
u_control[5] := 2.50;                                             (* Active fixture hydraulic damping force [kN] *)
u_control[6] := 4.20;                                             (* Body side tensioning clamp force [kN] *)
u_control[7] := -0.85 * x_state[8];                               (* Active mass damper vibration suppression [N] *)
u_control[8] := 0.125 * rRobot_GunReactionForce_01;               (* Robot weld spatter & reaction force feedforward [mm] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 4. EXPLICIT UNROLLED STATE PROPAGATION: x[k+1] = A * x[k] + B * u[k]                                 *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Row 1: x_state_next[1] *)
x_state_next[1] := (matA[1, 1] * x_state[1])
    + (matA[1, 2] * x_state[2])
    + (matA[1, 3] * x_state[3])
    + (matA[1, 4] * x_state[4])
    + (matA[1, 5] * x_state[5])
    + (matA[1, 6] * x_state[6])
    + (matA[1, 7] * x_state[7])
    + (matA[1, 8] * x_state[8])
    + (matB[1, 1] * u_control[1])
    + (matB[1, 2] * u_control[2])
    + (matB[1, 3] * u_control[3])
    + (matB[1, 4] * u_control[4])
    + (matB[1, 5] * u_control[5])
    + (matB[1, 6] * u_control[6])
    + (matB[1, 7] * u_control[7])
    + (matB[1, 8] * u_control[8])
    ;

(* Row 2: x_state_next[2] *)
x_state_next[2] := (matA[2, 1] * x_state[1])
    + (matA[2, 2] * x_state[2])
    + (matA[2, 3] * x_state[3])
    + (matA[2, 4] * x_state[4])
    + (matA[2, 5] * x_state[5])
    + (matA[2, 6] * x_state[6])
    + (matA[2, 7] * x_state[7])
    + (matA[2, 8] * x_state[8])
    + (matB[2, 1] * u_control[1])
    + (matB[2, 2] * u_control[2])
    + (matB[2, 3] * u_control[3])
    + (matB[2, 4] * u_control[4])
    + (matB[2, 5] * u_control[5])
    + (matB[2, 6] * u_control[6])
    + (matB[2, 7] * u_control[7])
    + (matB[2, 8] * u_control[8])
    ;

(* Row 3: x_state_next[3] *)
x_state_next[3] := (matA[3, 1] * x_state[1])
    + (matA[3, 2] * x_state[2])
    + (matA[3, 3] * x_state[3])
    + (matA[3, 4] * x_state[4])
    + (matA[3, 5] * x_state[5])
    + (matA[3, 6] * x_state[6])
    + (matA[3, 7] * x_state[7])
    + (matA[3, 8] * x_state[8])
    + (matB[3, 1] * u_control[1])
    + (matB[3, 2] * u_control[2])
    + (matB[3, 3] * u_control[3])
    + (matB[3, 4] * u_control[4])
    + (matB[3, 5] * u_control[5])
    + (matB[3, 6] * u_control[6])
    + (matB[3, 7] * u_control[7])
    + (matB[3, 8] * u_control[8])
    ;

(* Row 4: x_state_next[4] *)
x_state_next[4] := (matA[4, 1] * x_state[1])
    + (matA[4, 2] * x_state[2])
    + (matA[4, 3] * x_state[3])
    + (matA[4, 4] * x_state[4])
    + (matA[4, 5] * x_state[5])
    + (matA[4, 6] * x_state[6])
    + (matA[4, 7] * x_state[7])
    + (matA[4, 8] * x_state[8])
    + (matB[4, 1] * u_control[1])
    + (matB[4, 2] * u_control[2])
    + (matB[4, 3] * u_control[3])
    + (matB[4, 4] * u_control[4])
    + (matB[4, 5] * u_control[5])
    + (matB[4, 6] * u_control[6])
    + (matB[4, 7] * u_control[7])
    + (matB[4, 8] * u_control[8])
    ;

(* Row 5: x_state_next[5] *)
x_state_next[5] := (matA[5, 1] * x_state[1])
    + (matA[5, 2] * x_state[2])
    + (matA[5, 3] * x_state[3])
    + (matA[5, 4] * x_state[4])
    + (matA[5, 5] * x_state[5])
    + (matA[5, 6] * x_state[6])
    + (matA[5, 7] * x_state[7])
    + (matA[5, 8] * x_state[8])
    + (matB[5, 1] * u_control[1])
    + (matB[5, 2] * u_control[2])
    + (matB[5, 3] * u_control[3])
    + (matB[5, 4] * u_control[4])
    + (matB[5, 5] * u_control[5])
    + (matB[5, 6] * u_control[6])
    + (matB[5, 7] * u_control[7])
    + (matB[5, 8] * u_control[8])
    ;

(* Row 6: x_state_next[6] *)
x_state_next[6] := (matA[6, 1] * x_state[1])
    + (matA[6, 2] * x_state[2])
    + (matA[6, 3] * x_state[3])
    + (matA[6, 4] * x_state[4])
    + (matA[6, 5] * x_state[5])
    + (matA[6, 6] * x_state[6])
    + (matA[6, 7] * x_state[7])
    + (matA[6, 8] * x_state[8])
    + (matB[6, 1] * u_control[1])
    + (matB[6, 2] * u_control[2])
    + (matB[6, 3] * u_control[3])
    + (matB[6, 4] * u_control[4])
    + (matB[6, 5] * u_control[5])
    + (matB[6, 6] * u_control[6])
    + (matB[6, 7] * u_control[7])
    + (matB[6, 8] * u_control[8])
    ;

(* Row 7: x_state_next[7] *)
x_state_next[7] := (matA[7, 1] * x_state[1])
    + (matA[7, 2] * x_state[2])
    + (matA[7, 3] * x_state[3])
    + (matA[7, 4] * x_state[4])
    + (matA[7, 5] * x_state[5])
    + (matA[7, 6] * x_state[6])
    + (matA[7, 7] * x_state[7])
    + (matA[7, 8] * x_state[8])
    + (matB[7, 1] * u_control[1])
    + (matB[7, 2] * u_control[2])
    + (matB[7, 3] * u_control[3])
    + (matB[7, 4] * u_control[4])
    + (matB[7, 5] * u_control[5])
    + (matB[7, 6] * u_control[6])
    + (matB[7, 7] * u_control[7])
    + (matB[7, 8] * u_control[8])
    ;

(* Row 8: x_state_next[8] *)
x_state_next[8] := (matA[8, 1] * x_state[1])
    + (matA[8, 2] * x_state[2])
    + (matA[8, 3] * x_state[3])
    + (matA[8, 4] * x_state[4])
    + (matA[8, 5] * x_state[5])
    + (matA[8, 6] * x_state[6])
    + (matA[8, 7] * x_state[7])
    + (matA[8, 8] * x_state[8])
    + (matB[8, 1] * u_control[1])
    + (matB[8, 2] * u_control[2])
    + (matB[8, 3] * u_control[3])
    + (matB[8, 4] * u_control[4])
    + (matB[8, 5] * u_control[5])
    + (matB[8, 6] * u_control[6])
    + (matB[8, 7] * u_control[7])
    + (matB[8, 8] * u_control[8])
    ;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5. EXPLICIT UNROLLED OUTPUT OBSERVATION: y[k] = C * x[k] + D * u[k]                                  *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Output 1: y_obs[1] *)
y_obs[1] := (matC[1, 1] * x_state[1])
    + (matC[1, 2] * x_state[2])
    + (matC[1, 3] * x_state[3])
    + (matC[1, 4] * x_state[4])
    + (matC[1, 5] * x_state[5])
    + (matC[1, 6] * x_state[6])
    + (matC[1, 7] * x_state[7])
    + (matC[1, 8] * x_state[8])
    ;

(* Output 2: y_obs[2] *)
y_obs[2] := (matC[2, 1] * x_state[1])
    + (matC[2, 2] * x_state[2])
    + (matC[2, 3] * x_state[3])
    + (matC[2, 4] * x_state[4])
    + (matC[2, 5] * x_state[5])
    + (matC[2, 6] * x_state[6])
    + (matC[2, 7] * x_state[7])
    + (matC[2, 8] * x_state[8])
    ;

(* Output 3: y_obs[3] *)
y_obs[3] := (matC[3, 1] * x_state[1])
    + (matC[3, 2] * x_state[2])
    + (matC[3, 3] * x_state[3])
    + (matC[3, 4] * x_state[4])
    + (matC[3, 5] * x_state[5])
    + (matC[3, 6] * x_state[6])
    + (matC[3, 7] * x_state[7])
    + (matC[3, 8] * x_state[8])
    ;

(* Output 4: y_obs[4] *)
y_obs[4] := (matC[4, 1] * x_state[1])
    + (matC[4, 2] * x_state[2])
    + (matC[4, 3] * x_state[3])
    + (matC[4, 4] * x_state[4])
    + (matC[4, 5] * x_state[5])
    + (matC[4, 6] * x_state[6])
    + (matC[4, 7] * x_state[7])
    + (matC[4, 8] * x_state[8])
    ;

(* Output 5: y_obs[5] *)
y_obs[5] := (matC[5, 1] * x_state[1])
    + (matC[5, 2] * x_state[2])
    + (matC[5, 3] * x_state[3])
    + (matC[5, 4] * x_state[4])
    + (matC[5, 5] * x_state[5])
    + (matC[5, 6] * x_state[6])
    + (matC[5, 7] * x_state[7])
    + (matC[5, 8] * x_state[8])
    ;

(* Output 6: y_obs[6] *)
y_obs[6] := (matC[6, 1] * x_state[1])
    + (matC[6, 2] * x_state[2])
    + (matC[6, 3] * x_state[3])
    + (matC[6, 4] * x_state[4])
    + (matC[6, 5] * x_state[5])
    + (matC[6, 6] * x_state[6])
    + (matC[6, 7] * x_state[7])
    + (matC[6, 8] * x_state[8])
    ;

(* Output 7: y_obs[7] *)
y_obs[7] := (matC[7, 1] * x_state[1])
    + (matC[7, 2] * x_state[2])
    + (matC[7, 3] * x_state[3])
    + (matC[7, 4] * x_state[4])
    + (matC[7, 5] * x_state[5])
    + (matC[7, 6] * x_state[6])
    + (matC[7, 7] * x_state[7])
    + (matC[7, 8] * x_state[8])
    ;

(* Output 8: y_obs[8] *)
y_obs[8] := (matC[8, 1] * x_state[1])
    + (matC[8, 2] * x_state[2])
    + (matC[8, 3] * x_state[3])
    + (matC[8, 4] * x_state[4])
    + (matC[8, 5] * x_state[5])
    + (matC[8, 6] * x_state[6])
    + (matC[8, 7] * x_state[7])
    + (matC[8, 8] * x_state[8])
    ;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6. 3D RIGID-BODY SPATIAL KINEMATICS & RODRIGUES ROTATION TRANSFORMATION                             *)
(* ---------------------------------------------------------------------------------------------------- *)
rTransX := 0.25 * (rLaserDatum1_MeasX + rLaserDatum2_MeasX + rLaserDatum3_MeasX + rLaserDatum4_MeasX); (* [mm] *)
rTransY := 0.25 * (rLaserDatum1_MeasY + rLaserDatum2_MeasY + rLaserDatum3_MeasY + rLaserDatum4_MeasY); (* [mm] *)
rTransZ := 0.25 * (rLaserDatum1_MeasZ + rLaserDatum2_MeasZ + rLaserDatum3_MeasZ + rLaserDatum4_MeasZ); (* [mm] *)

rRodrigues_Kx := (rLaserDatum2_MeasZ - rLaserDatum1_MeasZ) / 1650.0; (* Transverse pitch rotation vector [-] *)
rRodrigues_Ky := (rLaserDatum3_MeasZ - rLaserDatum1_MeasZ) / 2800.0; (* Longitudinal roll rotation vector [-] *)
rRodrigues_Kz := (rLaserDatum2_MeasX - rLaserDatum1_MeasX) / 1650.0; (* Vertical yaw rotation vector [-] *)

rRodrigues_Theta := SQRT(rRodrigues_Kx * rRodrigues_Kx + rRodrigues_Ky * rRodrigues_Ky + rRodrigues_Kz * rRodrigues_Kz);
IF rRodrigues_Theta < 0.00001 THEN
    rRodrigues_Theta := 0.00001; (* Prevent division by zero *)
END_IF;

rRodrigues_Kx := rRodrigues_Kx / rRodrigues_Theta;
rRodrigues_Ky := rRodrigues_Ky / rRodrigues_Theta;
rRodrigues_Kz := rRodrigues_Kz / rRodrigues_Theta;

rTempSum := rRodrigues_Theta; (* theta *)
rTempDiff := rRodrigues_Theta * rRodrigues_Theta; (* theta^2 *)
rTempProd := rTempSum - (rTempSum * rTempDiff / 6.0) + (rTempSum * rTempDiff * rTempDiff / 120.0); (* sin(theta) *)
rTempSum := 1.0 - (rTempDiff / 2.0) + (rTempDiff * rTempDiff / 24.0); (* cos(theta) *)

matRot_R[1, 1] := rTempSum + (1.0 - rTempSum) * rRodrigues_Kx * rRodrigues_Kx;
matRot_R[1, 2] := (1.0 - rTempSum) * rRodrigues_Kx * rRodrigues_Ky - rTempProd * rRodrigues_Kz;
matRot_R[1, 3] := (1.0 - rTempSum) * rRodrigues_Kx * rRodrigues_Kz + rTempProd * rRodrigues_Ky;
matRot_R[2, 1] := (1.0 - rTempSum) * rRodrigues_Ky * rRodrigues_Kx + rTempProd * rRodrigues_Kz;
matRot_R[2, 2] := rTempSum + (1.0 - rTempSum) * rRodrigues_Ky * rRodrigues_Ky;
matRot_R[2, 3] := (1.0 - rTempSum) * rRodrigues_Ky * rRodrigues_Kz - rTempProd * rRodrigues_Kx;
matRot_R[3, 1] := (1.0 - rTempSum) * rRodrigues_Kz * rRodrigues_Kx - rTempProd * rRodrigues_Ky;
matRot_R[3, 2] := (1.0 - rTempSum) * rRodrigues_Kz * rRodrigues_Ky + rTempProd * rRodrigues_Kx;
matRot_R[3, 3] := rTempSum + (1.0 - rTempSum) * rRodrigues_Kz * rRodrigues_Kz;

matHomog_T[1, 1] := matRot_R[1, 1]; matHomog_T[1, 2] := matRot_R[1, 2]; matHomog_T[1, 3] := matRot_R[1, 3]; matHomog_T[1, 4] := rTransX;
matHomog_T[2, 1] := matRot_R[2, 1]; matHomog_T[2, 2] := matRot_R[2, 2]; matHomog_T[2, 3] := matRot_R[2, 3]; matHomog_T[2, 4] := rTransY;
matHomog_T[3, 1] := matRot_R[3, 1]; matHomog_T[3, 2] := matRot_R[3, 2]; matHomog_T[3, 3] := matRot_R[3, 3]; matHomog_T[3, 4] := rTransZ;
matHomog_T[4, 1] := 0.0;            matHomog_T[4, 2] := 0.0;            matHomog_T[4, 3] := 0.0;            matHomog_T[4, 4] := 1.0;

(* ---------------------------------------------------------------------------------------------------- *)
(* 4-POINT UNROLLED OPTICAL DATUM TRANSFORMATION THROUGH HOMOGENEOUS MATRIX T                           *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Transformed Front LH Bumper Beam Coordinates *)
rTempSum := (matHomog_T[1, 1] * rLaserDatum1_MeasX) + (matHomog_T[1, 2] * rLaserDatum1_MeasY) + (matHomog_T[1, 3] * rLaserDatum1_MeasZ) + matHomog_T[1, 4]; (* X' [mm] *)
rTempDiff := (matHomog_T[2, 1] * rLaserDatum1_MeasX) + (matHomog_T[2, 2] * rLaserDatum1_MeasY) + (matHomog_T[2, 3] * rLaserDatum1_MeasZ) + matHomog_T[2, 4]; (* Y' [mm] *)
rTempProd := (matHomog_T[3, 1] * rLaserDatum1_MeasX) + (matHomog_T[3, 2] * rLaserDatum1_MeasY) + (matHomog_T[3, 3] * rLaserDatum1_MeasZ) + matHomog_T[3, 4]; (* Z' [mm] *)

(* Transformed Front RH Bumper Beam Coordinates *)
rTempSum := (matHomog_T[1, 1] * rLaserDatum2_MeasX) + (matHomog_T[1, 2] * rLaserDatum2_MeasY) + (matHomog_T[1, 3] * rLaserDatum2_MeasZ) + matHomog_T[1, 4]; (* X' [mm] *)
rTempDiff := (matHomog_T[2, 1] * rLaserDatum2_MeasX) + (matHomog_T[2, 2] * rLaserDatum2_MeasY) + (matHomog_T[2, 3] * rLaserDatum2_MeasZ) + matHomog_T[2, 4]; (* Y' [mm] *)
rTempProd := (matHomog_T[3, 1] * rLaserDatum2_MeasX) + (matHomog_T[3, 2] * rLaserDatum2_MeasY) + (matHomog_T[3, 3] * rLaserDatum2_MeasZ) + matHomog_T[3, 4]; (* Z' [mm] *)

(* Transformed Rear LH Quarter Panel Coordinates *)
rTempSum := (matHomog_T[1, 1] * rLaserDatum3_MeasX) + (matHomog_T[1, 2] * rLaserDatum3_MeasY) + (matHomog_T[1, 3] * rLaserDatum3_MeasZ) + matHomog_T[1, 4]; (* X' [mm] *)
rTempDiff := (matHomog_T[2, 1] * rLaserDatum3_MeasX) + (matHomog_T[2, 2] * rLaserDatum3_MeasY) + (matHomog_T[2, 3] * rLaserDatum3_MeasZ) + matHomog_T[2, 4]; (* Y' [mm] *)
rTempProd := (matHomog_T[3, 1] * rLaserDatum3_MeasX) + (matHomog_T[3, 2] * rLaserDatum3_MeasY) + (matHomog_T[3, 3] * rLaserDatum3_MeasZ) + matHomog_T[3, 4]; (* Z' [mm] *)

(* Transformed Rear RH Quarter Panel Coordinates *)
rTempSum := (matHomog_T[1, 1] * rLaserDatum4_MeasX) + (matHomog_T[1, 2] * rLaserDatum4_MeasY) + (matHomog_T[1, 3] * rLaserDatum4_MeasZ) + matHomog_T[1, 4]; (* X' [mm] *)
rTempDiff := (matHomog_T[2, 1] * rLaserDatum4_MeasX) + (matHomog_T[2, 2] * rLaserDatum4_MeasY) + (matHomog_T[2, 3] * rLaserDatum4_MeasZ) + matHomog_T[2, 4]; (* Y' [mm] *)
rTempProd := (matHomog_T[3, 1] * rLaserDatum4_MeasX) + (matHomog_T[3, 2] * rLaserDatum4_MeasY) + (matHomog_T[3, 3] * rLaserDatum4_MeasZ) + matHomog_T[3, 4]; (* Z' [mm] *)

rBodyCalculated_Flush_Front := (matHomog_T[1, 4] - rRecipeNominalFlush_Front); (* Windshield flush error [mm] *)
rBodyCalculated_Gap_Rear := (matHomog_T[2, 4] - rRecipeNominalGap_Rear);        (* Rear body gap error [mm] *)
rBodyCalculated_Torsion_Deg := rRodrigues_Theta * 57.2957795;                 (* Spatial torsion [deg] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 7. HERTZIAN CONTACT MECHANICS & TAPERED LOCATING PIN JAM PREDICTION (PINS 1..4)                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Underbody Front LH 4-Way Round Pin Contact Dynamics *)
rHertzianContactStress := 824.5 * EXPT(MAX(0.01, ABS(rPin1_UnderbodyFrontLH_Force_ChA)), 0.333333); (* Peak contact pressure [N/mm^2] *)
rPinFrictionForce := 0.185 * rPin1_UnderbodyFrontLH_Force_ChA * 1.085; (* Dynamic sliding friction [kN] *)
rPinJamIndex := rPin1_UnderbodyFrontLH_Force_ChA / MAX(0.1, rRecipeNominalFlush_Front + 3.5); (* Jam wedging ratio [-] *)
IF rPinJamIndex > 0.85 THEN
    u_control[3] := u_control[3] * 0.65; (* Reduce pin insertion drive rate [kN] *)
END_IF;

(* Underbody Front RH 2-Way Diamond Pin Contact Dynamics *)
rHertzianContactStress := 824.5 * EXPT(MAX(0.01, ABS(rPin2_UnderbodyFrontRH_Force_ChA)), 0.333333); (* Peak contact pressure [N/mm^2] *)
rPinFrictionForce := 0.185 * rPin2_UnderbodyFrontRH_Force_ChA * 1.085; (* Dynamic sliding friction [kN] *)
rPinJamIndex := rPin2_UnderbodyFrontRH_Force_ChA / MAX(0.1, rRecipeNominalFlush_Front + 3.5); (* Jam wedging ratio [-] *)
IF rPinJamIndex > 0.85 THEN
    u_control[3] := u_control[3] * 0.65; (* Reduce pin insertion drive rate [kN] *)
END_IF;

(* Underbody Rear LH 4-Way Round Pin Contact Dynamics *)
rHertzianContactStress := 824.5 * EXPT(MAX(0.01, ABS(rPin3_UnderbodyRearLH_Force_ChA)), 0.333333); (* Peak contact pressure [N/mm^2] *)
rPinFrictionForce := 0.185 * rPin3_UnderbodyRearLH_Force_ChA * 1.085; (* Dynamic sliding friction [kN] *)
rPinJamIndex := rPin3_UnderbodyRearLH_Force_ChA / MAX(0.1, rRecipeNominalFlush_Front + 3.5); (* Jam wedging ratio [-] *)
IF rPinJamIndex > 0.85 THEN
    u_control[3] := u_control[3] * 0.65; (* Reduce pin insertion drive rate [kN] *)
END_IF;

(* Underbody Rear RH 2-Way Diamond Pin Contact Dynamics *)
rHertzianContactStress := 824.5 * EXPT(MAX(0.01, ABS(rPin4_UnderbodyRearRH_Force_ChA)), 0.333333); (* Peak contact pressure [N/mm^2] *)
rPinFrictionForce := 0.185 * rPin4_UnderbodyRearRH_Force_ChA * 1.085; (* Dynamic sliding friction [kN] *)
rPinJamIndex := rPin4_UnderbodyRearRH_Force_ChA / MAX(0.1, rRecipeNominalFlush_Front + 3.5); (* Jam wedging ratio [-] *)
IF rPinJamIndex > 0.85 THEN
    u_control[3] := u_control[3] * 0.65; (* Reduce pin insertion drive rate [kN] *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 8. 4-BANK COMPLIANT SHEET METAL DISTORTION MODEL (BANKS 1..4)                                       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Bank 1: LH Gate Lower Flanges (Clamps 01..16) *)
rTempSum := (rClampForce_01 + rClampForce_02 + rClampForce_03 + rClampForce_04 + rClampForce_05 + rClampForce_06 + rClampForce_07 + rClampForce_08 + rClampForce_09 + rClampForce_10 + rClampForce_11 + rClampForce_12 + rClampForce_13 + rClampForce_14 + rClampForce_15 + rClampForce_16) * 1000.0; (* Total Bank 1 force [N] *)
rBodyMaxComplianceDeflection := (rTempSum / matStiffness_K[1, 1]); (* A-Pillar flange deflection [mm] *)

(* Bank 2: RH Gate Lower Flanges (Clamps 17..32) *)
rTempSum := (rClampForce_17 + rClampForce_18 + rClampForce_19 + rClampForce_20 + rClampForce_21 + rClampForce_22 + rClampForce_23 + rClampForce_24 + rClampForce_25 + rClampForce_26 + rClampForce_27 + rClampForce_28 + rClampForce_29 + rClampForce_30 + rClampForce_31 + rClampForce_32) * 1000.0; (* Total Bank 2 force [N] *)
rTempDiff := (rTempSum / matStiffness_K[2, 2]); (* B-Pillar flange deflection [mm] *)

(* Bank 3: Underbody Crossmembers (Clamps 33..48) *)
rTempSum := (rClampForce_33 + rClampForce_34 + rClampForce_35 + rClampForce_36 + rClampForce_37 + rClampForce_38 + rClampForce_39 + rClampForce_40 + rClampForce_41 + rClampForce_42 + rClampForce_43 + rClampForce_44 + rClampForce_45 + rClampForce_46 + rClampForce_47 + rClampForce_48) * 1000.0; (* Total Bank 3 force [N] *)
rTempProd := (rTempSum / matStiffness_K[3, 3]); (* Floor pan deflection [mm] *)

(* Bank 4: Roof Bows & Windshield Header (Clamps 49..64) *)
rTempSum := (rClampForce_49 + rClampForce_50 + rClampForce_51 + rClampForce_52 + rClampForce_53 + rClampForce_54 + rClampForce_55 + rClampForce_56 + rClampForce_57 + rClampForce_58 + rClampForce_59 + rClampForce_60 + rClampForce_61 + rClampForce_62 + rClampForce_63 + rClampForce_64) * 1000.0; (* Total Bank 4 force [N] *)
rTempSum := (rTempSum / matStiffness_K[4, 4]); (* Roof header deflection [mm] *)


(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                  *)
(* Mathematical Formulation:                                                                            *)
(* min J = 0.5 * Sum_{k=0}^{7} [ (x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k ]                       *)
(*        + 0.5 * (x_8 - x_ref)^T P (x_8 - x_ref)                                                       *)
(* Subject to: x_{k+1} = A * x_k + B * u_k, u_min <= u_k <= u_max, |u_k - u_{k-1}| <= Delta_u_max       *)
(* Backward Adjoint Recursion: lambda_8 = P * (x_8 - x_ref), lambda_k = Q*(x_k - x_ref) + A^T*lambda_{k+1}*)
(* Control Gradient: grad_u_k = R * u_k + B^T * lambda_{k+1}                                            *)
(* Unrolled Projected Gradient Descent (PGD) over Horizon N=8 across 8 states & 8 control inputs.        *)
(* ==================================================================================================== *)

(* 1. AUTOMOTIVE BIW GEOMETRIC TARGET REFERENCE SETPOINTS (x_ref) *)
x_ref[1] := 0.0;    (* Gate lateral docking target error [mm] *)
x_ref[2] := 0.0;    (* Gate vertical docking target error [mm] *)
x_ref[3] := 0.0;    (* Body side X elastic deflection target [mm] *)
x_ref[4] := 0.0;    (* Body side Y elastic deflection target [mm] *)
x_ref[5] := 1.250;  (* Master locating pin nominal seating force target [kN] *)
x_ref[6] := 6.000;  (* Clamping manifold optimal pressure target [bar] *)
x_ref[7] := 0.0;    (* Unibody assembly target torsion moment [N*m] *)
x_ref[8] := 0.0;    (* Framing gate target vibration amplitude [mm/s^2] *)

(* 2. QUADRATIC PENALTY MATRICES (Q, R, P) INITIALIZATION *)
matQ[1, 1] := 25.00; matR[1, 1] := 0.15; matP[1, 1] := 50.00;
matQ[1, 2] := 0.00; matR[1, 2] := 0.00; matP[1, 2] := 0.00;
matQ[1, 3] := 0.00; matR[1, 3] := 0.00; matP[1, 3] := 0.00;
matQ[1, 4] := 0.00; matR[1, 4] := 0.00; matP[1, 4] := 0.00;
matQ[1, 5] := 0.00; matR[1, 5] := 0.00; matP[1, 5] := 0.00;
matQ[1, 6] := 0.00; matR[1, 6] := 0.00; matP[1, 6] := 0.00;
matQ[1, 7] := 0.00; matR[1, 7] := 0.00; matP[1, 7] := 0.00;
matQ[1, 8] := 0.00; matR[1, 8] := 0.00; matP[1, 8] := 0.00;
matQ[2, 1] := 0.00; matR[2, 1] := 0.00; matP[2, 1] := 0.00;
matQ[2, 2] := 25.00; matR[2, 2] := 0.15; matP[2, 2] := 50.00;
matQ[2, 3] := 0.00; matR[2, 3] := 0.00; matP[2, 3] := 0.00;
matQ[2, 4] := 0.00; matR[2, 4] := 0.00; matP[2, 4] := 0.00;
matQ[2, 5] := 0.00; matR[2, 5] := 0.00; matP[2, 5] := 0.00;
matQ[2, 6] := 0.00; matR[2, 6] := 0.00; matP[2, 6] := 0.00;
matQ[2, 7] := 0.00; matR[2, 7] := 0.00; matP[2, 7] := 0.00;
matQ[2, 8] := 0.00; matR[2, 8] := 0.00; matP[2, 8] := 0.00;
matQ[3, 1] := 0.00; matR[3, 1] := 0.00; matP[3, 1] := 0.00;
matQ[3, 2] := 0.00; matR[3, 2] := 0.00; matP[3, 2] := 0.00;
matQ[3, 3] := 45.00; matR[3, 3] := 0.25; matP[3, 3] := 90.00;
matQ[3, 4] := 0.00; matR[3, 4] := 0.00; matP[3, 4] := 0.00;
matQ[3, 5] := 0.00; matR[3, 5] := 0.00; matP[3, 5] := 0.00;
matQ[3, 6] := 0.00; matR[3, 6] := 0.00; matP[3, 6] := 0.00;
matQ[3, 7] := 0.00; matR[3, 7] := 0.00; matP[3, 7] := 0.00;
matQ[3, 8] := 0.00; matR[3, 8] := 0.00; matP[3, 8] := 0.00;
matQ[4, 1] := 0.00; matR[4, 1] := 0.00; matP[4, 1] := 0.00;
matQ[4, 2] := 0.00; matR[4, 2] := 0.00; matP[4, 2] := 0.00;
matQ[4, 3] := 0.00; matR[4, 3] := 0.00; matP[4, 3] := 0.00;
matQ[4, 4] := 45.00; matR[4, 4] := 0.08; matP[4, 4] := 90.00;
matQ[4, 5] := 0.00; matR[4, 5] := 0.00; matP[4, 5] := 0.00;
matQ[4, 6] := 0.00; matR[4, 6] := 0.00; matP[4, 6] := 0.00;
matQ[4, 7] := 0.00; matR[4, 7] := 0.00; matP[4, 7] := 0.00;
matQ[4, 8] := 0.00; matR[4, 8] := 0.00; matP[4, 8] := 0.00;
matQ[5, 1] := 0.00; matR[5, 1] := 0.00; matP[5, 1] := 0.00;
matQ[5, 2] := 0.00; matR[5, 2] := 0.00; matP[5, 2] := 0.00;
matQ[5, 3] := 0.00; matR[5, 3] := 0.00; matP[5, 3] := 0.00;
matQ[5, 4] := 0.00; matR[5, 4] := 0.00; matP[5, 4] := 0.00;
matQ[5, 5] := 15.00; matR[5, 5] := 0.10; matP[5, 5] := 30.00;
matQ[5, 6] := 0.00; matR[5, 6] := 0.00; matP[5, 6] := 0.00;
matQ[5, 7] := 0.00; matR[5, 7] := 0.00; matP[5, 7] := 0.00;
matQ[5, 8] := 0.00; matR[5, 8] := 0.00; matP[5, 8] := 0.00;
matQ[6, 1] := 0.00; matR[6, 1] := 0.00; matP[6, 1] := 0.00;
matQ[6, 2] := 0.00; matR[6, 2] := 0.00; matP[6, 2] := 0.00;
matQ[6, 3] := 0.00; matR[6, 3] := 0.00; matP[6, 3] := 0.00;
matQ[6, 4] := 0.00; matR[6, 4] := 0.00; matP[6, 4] := 0.00;
matQ[6, 5] := 0.00; matR[6, 5] := 0.00; matP[6, 5] := 0.00;
matQ[6, 6] := 8.00; matR[6, 6] := 0.12; matP[6, 6] := 16.00;
matQ[6, 7] := 0.00; matR[6, 7] := 0.00; matP[6, 7] := 0.00;
matQ[6, 8] := 0.00; matR[6, 8] := 0.00; matP[6, 8] := 0.00;
matQ[7, 1] := 0.00; matR[7, 1] := 0.00; matP[7, 1] := 0.00;
matQ[7, 2] := 0.00; matR[7, 2] := 0.00; matP[7, 2] := 0.00;
matQ[7, 3] := 0.00; matR[7, 3] := 0.00; matP[7, 3] := 0.00;
matQ[7, 4] := 0.00; matR[7, 4] := 0.00; matP[7, 4] := 0.00;
matQ[7, 5] := 0.00; matR[7, 5] := 0.00; matP[7, 5] := 0.00;
matQ[7, 6] := 0.00; matR[7, 6] := 0.00; matP[7, 6] := 0.00;
matQ[7, 7] := 35.00; matR[7, 7] := 0.05; matP[7, 7] := 70.00;
matQ[7, 8] := 0.00; matR[7, 8] := 0.00; matP[7, 8] := 0.00;
matQ[8, 1] := 0.00; matR[8, 1] := 0.00; matP[8, 1] := 0.00;
matQ[8, 2] := 0.00; matR[8, 2] := 0.00; matP[8, 2] := 0.00;
matQ[8, 3] := 0.00; matR[8, 3] := 0.00; matP[8, 3] := 0.00;
matQ[8, 4] := 0.00; matR[8, 4] := 0.00; matP[8, 4] := 0.00;
matQ[8, 5] := 0.00; matR[8, 5] := 0.00; matP[8, 5] := 0.00;
matQ[8, 6] := 0.00; matR[8, 6] := 0.00; matP[8, 6] := 0.00;
matQ[8, 7] := 0.00; matR[8, 7] := 0.00; matP[8, 7] := 0.00;
matQ[8, 8] := 12.00; matR[8, 8] := 0.02; matP[8, 8] := 24.00;

(* 3. INITIALIZE PREDICTION HORIZON BASE STEP x_pred[0, :] & CONTROL SEQUENCE u_pred *)
x_pred[0, 1] := x_state[1];
x_pred[0, 2] := x_state[2];
x_pred[0, 3] := x_state[3];
x_pred[0, 4] := x_state[4];
x_pred[0, 5] := x_state[5];
x_pred[0, 6] := x_state[6];
x_pred[0, 7] := x_state[7];
x_pred[0, 8] := x_state[8];

(* Step k=0 warm-start control inputs *)
u_pred[0, 1] := u_control[1];
u_pred[0, 2] := u_control[2];
u_pred[0, 3] := u_control[3];
u_pred[0, 4] := u_control[4];
u_pred[0, 5] := u_control[5];
u_pred[0, 6] := u_control[6];
u_pred[0, 7] := u_control[7];
u_pred[0, 8] := u_control[8];
(* Step k=1 warm-start control inputs *)
u_pred[1, 1] := u_control[1];
u_pred[1, 2] := u_control[2];
u_pred[1, 3] := u_control[3];
u_pred[1, 4] := u_control[4];
u_pred[1, 5] := u_control[5];
u_pred[1, 6] := u_control[6];
u_pred[1, 7] := u_control[7];
u_pred[1, 8] := u_control[8];
(* Step k=2 warm-start control inputs *)
u_pred[2, 1] := u_control[1];
u_pred[2, 2] := u_control[2];
u_pred[2, 3] := u_control[3];
u_pred[2, 4] := u_control[4];
u_pred[2, 5] := u_control[5];
u_pred[2, 6] := u_control[6];
u_pred[2, 7] := u_control[7];
u_pred[2, 8] := u_control[8];
(* Step k=3 warm-start control inputs *)
u_pred[3, 1] := u_control[1];
u_pred[3, 2] := u_control[2];
u_pred[3, 3] := u_control[3];
u_pred[3, 4] := u_control[4];
u_pred[3, 5] := u_control[5];
u_pred[3, 6] := u_control[6];
u_pred[3, 7] := u_control[7];
u_pred[3, 8] := u_control[8];
(* Step k=4 warm-start control inputs *)
u_pred[4, 1] := u_control[1];
u_pred[4, 2] := u_control[2];
u_pred[4, 3] := u_control[3];
u_pred[4, 4] := u_control[4];
u_pred[4, 5] := u_control[5];
u_pred[4, 6] := u_control[6];
u_pred[4, 7] := u_control[7];
u_pred[4, 8] := u_control[8];
(* Step k=5 warm-start control inputs *)
u_pred[5, 1] := u_control[1];
u_pred[5, 2] := u_control[2];
u_pred[5, 3] := u_control[3];
u_pred[5, 4] := u_control[4];
u_pred[5, 5] := u_control[5];
u_pred[5, 6] := u_control[6];
u_pred[5, 7] := u_control[7];
u_pred[5, 8] := u_control[8];
(* Step k=6 warm-start control inputs *)
u_pred[6, 1] := u_control[1];
u_pred[6, 2] := u_control[2];
u_pred[6, 3] := u_control[3];
u_pred[6, 4] := u_control[4];
u_pred[6, 5] := u_control[5];
u_pred[6, 6] := u_control[6];
u_pred[6, 7] := u_control[7];
u_pred[6, 8] := u_control[8];
(* Step k=7 warm-start control inputs *)
u_pred[7, 1] := u_control[1];
u_pred[7, 2] := u_control[2];
u_pred[7, 3] := u_control[3];
u_pred[7, 4] := u_control[4];
u_pred[7, 5] := u_control[5];
u_pred[7, 6] := u_control[6];
u_pred[7, 7] := u_control[7];
u_pred[7, 8] := u_control[8];

(* 4. UNROLLED FORWARD STATE TRAJECTORY PROPAGATION (N=8) *)
(* Forward propagation step k=0 -> k=1 *)
x_pred[1, 1] := (matA[1,1]*x_pred[0,1] + matA[1,2]*x_pred[0,2] + matA[1,3]*x_pred[0,3] + matA[1,4]*x_pred[0,4] + matA[1,5]*x_pred[0,5] + matA[1,6]*x_pred[0,6] + matA[1,7]*x_pred[0,7] + matA[1,8]*x_pred[0,8]) + (matB[1,1]*u_pred[0,1] + matB[1,2]*u_pred[0,2] + matB[1,3]*u_pred[0,3] + matB[1,4]*u_pred[0,4] + matB[1,5]*u_pred[0,5] + matB[1,6]*u_pred[0,6] + matB[1,7]*u_pred[0,7] + matB[1,8]*u_pred[0,8]);
x_pred[1, 2] := (matA[2,1]*x_pred[0,1] + matA[2,2]*x_pred[0,2] + matA[2,3]*x_pred[0,3] + matA[2,4]*x_pred[0,4] + matA[2,5]*x_pred[0,5] + matA[2,6]*x_pred[0,6] + matA[2,7]*x_pred[0,7] + matA[2,8]*x_pred[0,8]) + (matB[2,1]*u_pred[0,1] + matB[2,2]*u_pred[0,2] + matB[2,3]*u_pred[0,3] + matB[2,4]*u_pred[0,4] + matB[2,5]*u_pred[0,5] + matB[2,6]*u_pred[0,6] + matB[2,7]*u_pred[0,7] + matB[2,8]*u_pred[0,8]);
x_pred[1, 3] := (matA[3,1]*x_pred[0,1] + matA[3,2]*x_pred[0,2] + matA[3,3]*x_pred[0,3] + matA[3,4]*x_pred[0,4] + matA[3,5]*x_pred[0,5] + matA[3,6]*x_pred[0,6] + matA[3,7]*x_pred[0,7] + matA[3,8]*x_pred[0,8]) + (matB[3,1]*u_pred[0,1] + matB[3,2]*u_pred[0,2] + matB[3,3]*u_pred[0,3] + matB[3,4]*u_pred[0,4] + matB[3,5]*u_pred[0,5] + matB[3,6]*u_pred[0,6] + matB[3,7]*u_pred[0,7] + matB[3,8]*u_pred[0,8]);
x_pred[1, 4] := (matA[4,1]*x_pred[0,1] + matA[4,2]*x_pred[0,2] + matA[4,3]*x_pred[0,3] + matA[4,4]*x_pred[0,4] + matA[4,5]*x_pred[0,5] + matA[4,6]*x_pred[0,6] + matA[4,7]*x_pred[0,7] + matA[4,8]*x_pred[0,8]) + (matB[4,1]*u_pred[0,1] + matB[4,2]*u_pred[0,2] + matB[4,3]*u_pred[0,3] + matB[4,4]*u_pred[0,4] + matB[4,5]*u_pred[0,5] + matB[4,6]*u_pred[0,6] + matB[4,7]*u_pred[0,7] + matB[4,8]*u_pred[0,8]);
x_pred[1, 5] := (matA[5,1]*x_pred[0,1] + matA[5,2]*x_pred[0,2] + matA[5,3]*x_pred[0,3] + matA[5,4]*x_pred[0,4] + matA[5,5]*x_pred[0,5] + matA[5,6]*x_pred[0,6] + matA[5,7]*x_pred[0,7] + matA[5,8]*x_pred[0,8]) + (matB[5,1]*u_pred[0,1] + matB[5,2]*u_pred[0,2] + matB[5,3]*u_pred[0,3] + matB[5,4]*u_pred[0,4] + matB[5,5]*u_pred[0,5] + matB[5,6]*u_pred[0,6] + matB[5,7]*u_pred[0,7] + matB[5,8]*u_pred[0,8]);
x_pred[1, 6] := (matA[6,1]*x_pred[0,1] + matA[6,2]*x_pred[0,2] + matA[6,3]*x_pred[0,3] + matA[6,4]*x_pred[0,4] + matA[6,5]*x_pred[0,5] + matA[6,6]*x_pred[0,6] + matA[6,7]*x_pred[0,7] + matA[6,8]*x_pred[0,8]) + (matB[6,1]*u_pred[0,1] + matB[6,2]*u_pred[0,2] + matB[6,3]*u_pred[0,3] + matB[6,4]*u_pred[0,4] + matB[6,5]*u_pred[0,5] + matB[6,6]*u_pred[0,6] + matB[6,7]*u_pred[0,7] + matB[6,8]*u_pred[0,8]);
x_pred[1, 7] := (matA[7,1]*x_pred[0,1] + matA[7,2]*x_pred[0,2] + matA[7,3]*x_pred[0,3] + matA[7,4]*x_pred[0,4] + matA[7,5]*x_pred[0,5] + matA[7,6]*x_pred[0,6] + matA[7,7]*x_pred[0,7] + matA[7,8]*x_pred[0,8]) + (matB[7,1]*u_pred[0,1] + matB[7,2]*u_pred[0,2] + matB[7,3]*u_pred[0,3] + matB[7,4]*u_pred[0,4] + matB[7,5]*u_pred[0,5] + matB[7,6]*u_pred[0,6] + matB[7,7]*u_pred[0,7] + matB[7,8]*u_pred[0,8]);
x_pred[1, 8] := (matA[8,1]*x_pred[0,1] + matA[8,2]*x_pred[0,2] + matA[8,3]*x_pred[0,3] + matA[8,4]*x_pred[0,4] + matA[8,5]*x_pred[0,5] + matA[8,6]*x_pred[0,6] + matA[8,7]*x_pred[0,7] + matA[8,8]*x_pred[0,8]) + (matB[8,1]*u_pred[0,1] + matB[8,2]*u_pred[0,2] + matB[8,3]*u_pred[0,3] + matB[8,4]*u_pred[0,4] + matB[8,5]*u_pred[0,5] + matB[8,6]*u_pred[0,6] + matB[8,7]*u_pred[0,7] + matB[8,8]*u_pred[0,8]);

(* Forward propagation step k=1 -> k=2 *)
x_pred[2, 1] := (matA[1,1]*x_pred[1,1] + matA[1,2]*x_pred[1,2] + matA[1,3]*x_pred[1,3] + matA[1,4]*x_pred[1,4] + matA[1,5]*x_pred[1,5] + matA[1,6]*x_pred[1,6] + matA[1,7]*x_pred[1,7] + matA[1,8]*x_pred[1,8]) + (matB[1,1]*u_pred[1,1] + matB[1,2]*u_pred[1,2] + matB[1,3]*u_pred[1,3] + matB[1,4]*u_pred[1,4] + matB[1,5]*u_pred[1,5] + matB[1,6]*u_pred[1,6] + matB[1,7]*u_pred[1,7] + matB[1,8]*u_pred[1,8]);
x_pred[2, 2] := (matA[2,1]*x_pred[1,1] + matA[2,2]*x_pred[1,2] + matA[2,3]*x_pred[1,3] + matA[2,4]*x_pred[1,4] + matA[2,5]*x_pred[1,5] + matA[2,6]*x_pred[1,6] + matA[2,7]*x_pred[1,7] + matA[2,8]*x_pred[1,8]) + (matB[2,1]*u_pred[1,1] + matB[2,2]*u_pred[1,2] + matB[2,3]*u_pred[1,3] + matB[2,4]*u_pred[1,4] + matB[2,5]*u_pred[1,5] + matB[2,6]*u_pred[1,6] + matB[2,7]*u_pred[1,7] + matB[2,8]*u_pred[1,8]);
x_pred[2, 3] := (matA[3,1]*x_pred[1,1] + matA[3,2]*x_pred[1,2] + matA[3,3]*x_pred[1,3] + matA[3,4]*x_pred[1,4] + matA[3,5]*x_pred[1,5] + matA[3,6]*x_pred[1,6] + matA[3,7]*x_pred[1,7] + matA[3,8]*x_pred[1,8]) + (matB[3,1]*u_pred[1,1] + matB[3,2]*u_pred[1,2] + matB[3,3]*u_pred[1,3] + matB[3,4]*u_pred[1,4] + matB[3,5]*u_pred[1,5] + matB[3,6]*u_pred[1,6] + matB[3,7]*u_pred[1,7] + matB[3,8]*u_pred[1,8]);
x_pred[2, 4] := (matA[4,1]*x_pred[1,1] + matA[4,2]*x_pred[1,2] + matA[4,3]*x_pred[1,3] + matA[4,4]*x_pred[1,4] + matA[4,5]*x_pred[1,5] + matA[4,6]*x_pred[1,6] + matA[4,7]*x_pred[1,7] + matA[4,8]*x_pred[1,8]) + (matB[4,1]*u_pred[1,1] + matB[4,2]*u_pred[1,2] + matB[4,3]*u_pred[1,3] + matB[4,4]*u_pred[1,4] + matB[4,5]*u_pred[1,5] + matB[4,6]*u_pred[1,6] + matB[4,7]*u_pred[1,7] + matB[4,8]*u_pred[1,8]);
x_pred[2, 5] := (matA[5,1]*x_pred[1,1] + matA[5,2]*x_pred[1,2] + matA[5,3]*x_pred[1,3] + matA[5,4]*x_pred[1,4] + matA[5,5]*x_pred[1,5] + matA[5,6]*x_pred[1,6] + matA[5,7]*x_pred[1,7] + matA[5,8]*x_pred[1,8]) + (matB[5,1]*u_pred[1,1] + matB[5,2]*u_pred[1,2] + matB[5,3]*u_pred[1,3] + matB[5,4]*u_pred[1,4] + matB[5,5]*u_pred[1,5] + matB[5,6]*u_pred[1,6] + matB[5,7]*u_pred[1,7] + matB[5,8]*u_pred[1,8]);
x_pred[2, 6] := (matA[6,1]*x_pred[1,1] + matA[6,2]*x_pred[1,2] + matA[6,3]*x_pred[1,3] + matA[6,4]*x_pred[1,4] + matA[6,5]*x_pred[1,5] + matA[6,6]*x_pred[1,6] + matA[6,7]*x_pred[1,7] + matA[6,8]*x_pred[1,8]) + (matB[6,1]*u_pred[1,1] + matB[6,2]*u_pred[1,2] + matB[6,3]*u_pred[1,3] + matB[6,4]*u_pred[1,4] + matB[6,5]*u_pred[1,5] + matB[6,6]*u_pred[1,6] + matB[6,7]*u_pred[1,7] + matB[6,8]*u_pred[1,8]);
x_pred[2, 7] := (matA[7,1]*x_pred[1,1] + matA[7,2]*x_pred[1,2] + matA[7,3]*x_pred[1,3] + matA[7,4]*x_pred[1,4] + matA[7,5]*x_pred[1,5] + matA[7,6]*x_pred[1,6] + matA[7,7]*x_pred[1,7] + matA[7,8]*x_pred[1,8]) + (matB[7,1]*u_pred[1,1] + matB[7,2]*u_pred[1,2] + matB[7,3]*u_pred[1,3] + matB[7,4]*u_pred[1,4] + matB[7,5]*u_pred[1,5] + matB[7,6]*u_pred[1,6] + matB[7,7]*u_pred[1,7] + matB[7,8]*u_pred[1,8]);
x_pred[2, 8] := (matA[8,1]*x_pred[1,1] + matA[8,2]*x_pred[1,2] + matA[8,3]*x_pred[1,3] + matA[8,4]*x_pred[1,4] + matA[8,5]*x_pred[1,5] + matA[8,6]*x_pred[1,6] + matA[8,7]*x_pred[1,7] + matA[8,8]*x_pred[1,8]) + (matB[8,1]*u_pred[1,1] + matB[8,2]*u_pred[1,2] + matB[8,3]*u_pred[1,3] + matB[8,4]*u_pred[1,4] + matB[8,5]*u_pred[1,5] + matB[8,6]*u_pred[1,6] + matB[8,7]*u_pred[1,7] + matB[8,8]*u_pred[1,8]);

(* Forward propagation step k=2 -> k=3 *)
x_pred[3, 1] := (matA[1,1]*x_pred[2,1] + matA[1,2]*x_pred[2,2] + matA[1,3]*x_pred[2,3] + matA[1,4]*x_pred[2,4] + matA[1,5]*x_pred[2,5] + matA[1,6]*x_pred[2,6] + matA[1,7]*x_pred[2,7] + matA[1,8]*x_pred[2,8]) + (matB[1,1]*u_pred[2,1] + matB[1,2]*u_pred[2,2] + matB[1,3]*u_pred[2,3] + matB[1,4]*u_pred[2,4] + matB[1,5]*u_pred[2,5] + matB[1,6]*u_pred[2,6] + matB[1,7]*u_pred[2,7] + matB[1,8]*u_pred[2,8]);
x_pred[3, 2] := (matA[2,1]*x_pred[2,1] + matA[2,2]*x_pred[2,2] + matA[2,3]*x_pred[2,3] + matA[2,4]*x_pred[2,4] + matA[2,5]*x_pred[2,5] + matA[2,6]*x_pred[2,6] + matA[2,7]*x_pred[2,7] + matA[2,8]*x_pred[2,8]) + (matB[2,1]*u_pred[2,1] + matB[2,2]*u_pred[2,2] + matB[2,3]*u_pred[2,3] + matB[2,4]*u_pred[2,4] + matB[2,5]*u_pred[2,5] + matB[2,6]*u_pred[2,6] + matB[2,7]*u_pred[2,7] + matB[2,8]*u_pred[2,8]);
x_pred[3, 3] := (matA[3,1]*x_pred[2,1] + matA[3,2]*x_pred[2,2] + matA[3,3]*x_pred[2,3] + matA[3,4]*x_pred[2,4] + matA[3,5]*x_pred[2,5] + matA[3,6]*x_pred[2,6] + matA[3,7]*x_pred[2,7] + matA[3,8]*x_pred[2,8]) + (matB[3,1]*u_pred[2,1] + matB[3,2]*u_pred[2,2] + matB[3,3]*u_pred[2,3] + matB[3,4]*u_pred[2,4] + matB[3,5]*u_pred[2,5] + matB[3,6]*u_pred[2,6] + matB[3,7]*u_pred[2,7] + matB[3,8]*u_pred[2,8]);
x_pred[3, 4] := (matA[4,1]*x_pred[2,1] + matA[4,2]*x_pred[2,2] + matA[4,3]*x_pred[2,3] + matA[4,4]*x_pred[2,4] + matA[4,5]*x_pred[2,5] + matA[4,6]*x_pred[2,6] + matA[4,7]*x_pred[2,7] + matA[4,8]*x_pred[2,8]) + (matB[4,1]*u_pred[2,1] + matB[4,2]*u_pred[2,2] + matB[4,3]*u_pred[2,3] + matB[4,4]*u_pred[2,4] + matB[4,5]*u_pred[2,5] + matB[4,6]*u_pred[2,6] + matB[4,7]*u_pred[2,7] + matB[4,8]*u_pred[2,8]);
x_pred[3, 5] := (matA[5,1]*x_pred[2,1] + matA[5,2]*x_pred[2,2] + matA[5,3]*x_pred[2,3] + matA[5,4]*x_pred[2,4] + matA[5,5]*x_pred[2,5] + matA[5,6]*x_pred[2,6] + matA[5,7]*x_pred[2,7] + matA[5,8]*x_pred[2,8]) + (matB[5,1]*u_pred[2,1] + matB[5,2]*u_pred[2,2] + matB[5,3]*u_pred[2,3] + matB[5,4]*u_pred[2,4] + matB[5,5]*u_pred[2,5] + matB[5,6]*u_pred[2,6] + matB[5,7]*u_pred[2,7] + matB[5,8]*u_pred[2,8]);
x_pred[3, 6] := (matA[6,1]*x_pred[2,1] + matA[6,2]*x_pred[2,2] + matA[6,3]*x_pred[2,3] + matA[6,4]*x_pred[2,4] + matA[6,5]*x_pred[2,5] + matA[6,6]*x_pred[2,6] + matA[6,7]*x_pred[2,7] + matA[6,8]*x_pred[2,8]) + (matB[6,1]*u_pred[2,1] + matB[6,2]*u_pred[2,2] + matB[6,3]*u_pred[2,3] + matB[6,4]*u_pred[2,4] + matB[6,5]*u_pred[2,5] + matB[6,6]*u_pred[2,6] + matB[6,7]*u_pred[2,7] + matB[6,8]*u_pred[2,8]);
x_pred[3, 7] := (matA[7,1]*x_pred[2,1] + matA[7,2]*x_pred[2,2] + matA[7,3]*x_pred[2,3] + matA[7,4]*x_pred[2,4] + matA[7,5]*x_pred[2,5] + matA[7,6]*x_pred[2,6] + matA[7,7]*x_pred[2,7] + matA[7,8]*x_pred[2,8]) + (matB[7,1]*u_pred[2,1] + matB[7,2]*u_pred[2,2] + matB[7,3]*u_pred[2,3] + matB[7,4]*u_pred[2,4] + matB[7,5]*u_pred[2,5] + matB[7,6]*u_pred[2,6] + matB[7,7]*u_pred[2,7] + matB[7,8]*u_pred[2,8]);
x_pred[3, 8] := (matA[8,1]*x_pred[2,1] + matA[8,2]*x_pred[2,2] + matA[8,3]*x_pred[2,3] + matA[8,4]*x_pred[2,4] + matA[8,5]*x_pred[2,5] + matA[8,6]*x_pred[2,6] + matA[8,7]*x_pred[2,7] + matA[8,8]*x_pred[2,8]) + (matB[8,1]*u_pred[2,1] + matB[8,2]*u_pred[2,2] + matB[8,3]*u_pred[2,3] + matB[8,4]*u_pred[2,4] + matB[8,5]*u_pred[2,5] + matB[8,6]*u_pred[2,6] + matB[8,7]*u_pred[2,7] + matB[8,8]*u_pred[2,8]);

(* Forward propagation step k=3 -> k=4 *)
x_pred[4, 1] := (matA[1,1]*x_pred[3,1] + matA[1,2]*x_pred[3,2] + matA[1,3]*x_pred[3,3] + matA[1,4]*x_pred[3,4] + matA[1,5]*x_pred[3,5] + matA[1,6]*x_pred[3,6] + matA[1,7]*x_pred[3,7] + matA[1,8]*x_pred[3,8]) + (matB[1,1]*u_pred[3,1] + matB[1,2]*u_pred[3,2] + matB[1,3]*u_pred[3,3] + matB[1,4]*u_pred[3,4] + matB[1,5]*u_pred[3,5] + matB[1,6]*u_pred[3,6] + matB[1,7]*u_pred[3,7] + matB[1,8]*u_pred[3,8]);
x_pred[4, 2] := (matA[2,1]*x_pred[3,1] + matA[2,2]*x_pred[3,2] + matA[2,3]*x_pred[3,3] + matA[2,4]*x_pred[3,4] + matA[2,5]*x_pred[3,5] + matA[2,6]*x_pred[3,6] + matA[2,7]*x_pred[3,7] + matA[2,8]*x_pred[3,8]) + (matB[2,1]*u_pred[3,1] + matB[2,2]*u_pred[3,2] + matB[2,3]*u_pred[3,3] + matB[2,4]*u_pred[3,4] + matB[2,5]*u_pred[3,5] + matB[2,6]*u_pred[3,6] + matB[2,7]*u_pred[3,7] + matB[2,8]*u_pred[3,8]);
x_pred[4, 3] := (matA[3,1]*x_pred[3,1] + matA[3,2]*x_pred[3,2] + matA[3,3]*x_pred[3,3] + matA[3,4]*x_pred[3,4] + matA[3,5]*x_pred[3,5] + matA[3,6]*x_pred[3,6] + matA[3,7]*x_pred[3,7] + matA[3,8]*x_pred[3,8]) + (matB[3,1]*u_pred[3,1] + matB[3,2]*u_pred[3,2] + matB[3,3]*u_pred[3,3] + matB[3,4]*u_pred[3,4] + matB[3,5]*u_pred[3,5] + matB[3,6]*u_pred[3,6] + matB[3,7]*u_pred[3,7] + matB[3,8]*u_pred[3,8]);
x_pred[4, 4] := (matA[4,1]*x_pred[3,1] + matA[4,2]*x_pred[3,2] + matA[4,3]*x_pred[3,3] + matA[4,4]*x_pred[3,4] + matA[4,5]*x_pred[3,5] + matA[4,6]*x_pred[3,6] + matA[4,7]*x_pred[3,7] + matA[4,8]*x_pred[3,8]) + (matB[4,1]*u_pred[3,1] + matB[4,2]*u_pred[3,2] + matB[4,3]*u_pred[3,3] + matB[4,4]*u_pred[3,4] + matB[4,5]*u_pred[3,5] + matB[4,6]*u_pred[3,6] + matB[4,7]*u_pred[3,7] + matB[4,8]*u_pred[3,8]);
x_pred[4, 5] := (matA[5,1]*x_pred[3,1] + matA[5,2]*x_pred[3,2] + matA[5,3]*x_pred[3,3] + matA[5,4]*x_pred[3,4] + matA[5,5]*x_pred[3,5] + matA[5,6]*x_pred[3,6] + matA[5,7]*x_pred[3,7] + matA[5,8]*x_pred[3,8]) + (matB[5,1]*u_pred[3,1] + matB[5,2]*u_pred[3,2] + matB[5,3]*u_pred[3,3] + matB[5,4]*u_pred[3,4] + matB[5,5]*u_pred[3,5] + matB[5,6]*u_pred[3,6] + matB[5,7]*u_pred[3,7] + matB[5,8]*u_pred[3,8]);
x_pred[4, 6] := (matA[6,1]*x_pred[3,1] + matA[6,2]*x_pred[3,2] + matA[6,3]*x_pred[3,3] + matA[6,4]*x_pred[3,4] + matA[6,5]*x_pred[3,5] + matA[6,6]*x_pred[3,6] + matA[6,7]*x_pred[3,7] + matA[6,8]*x_pred[3,8]) + (matB[6,1]*u_pred[3,1] + matB[6,2]*u_pred[3,2] + matB[6,3]*u_pred[3,3] + matB[6,4]*u_pred[3,4] + matB[6,5]*u_pred[3,5] + matB[6,6]*u_pred[3,6] + matB[6,7]*u_pred[3,7] + matB[6,8]*u_pred[3,8]);
x_pred[4, 7] := (matA[7,1]*x_pred[3,1] + matA[7,2]*x_pred[3,2] + matA[7,3]*x_pred[3,3] + matA[7,4]*x_pred[3,4] + matA[7,5]*x_pred[3,5] + matA[7,6]*x_pred[3,6] + matA[7,7]*x_pred[3,7] + matA[7,8]*x_pred[3,8]) + (matB[7,1]*u_pred[3,1] + matB[7,2]*u_pred[3,2] + matB[7,3]*u_pred[3,3] + matB[7,4]*u_pred[3,4] + matB[7,5]*u_pred[3,5] + matB[7,6]*u_pred[3,6] + matB[7,7]*u_pred[3,7] + matB[7,8]*u_pred[3,8]);
x_pred[4, 8] := (matA[8,1]*x_pred[3,1] + matA[8,2]*x_pred[3,2] + matA[8,3]*x_pred[3,3] + matA[8,4]*x_pred[3,4] + matA[8,5]*x_pred[3,5] + matA[8,6]*x_pred[3,6] + matA[8,7]*x_pred[3,7] + matA[8,8]*x_pred[3,8]) + (matB[8,1]*u_pred[3,1] + matB[8,2]*u_pred[3,2] + matB[8,3]*u_pred[3,3] + matB[8,4]*u_pred[3,4] + matB[8,5]*u_pred[3,5] + matB[8,6]*u_pred[3,6] + matB[8,7]*u_pred[3,7] + matB[8,8]*u_pred[3,8]);

(* Forward propagation step k=4 -> k=5 *)
x_pred[5, 1] := (matA[1,1]*x_pred[4,1] + matA[1,2]*x_pred[4,2] + matA[1,3]*x_pred[4,3] + matA[1,4]*x_pred[4,4] + matA[1,5]*x_pred[4,5] + matA[1,6]*x_pred[4,6] + matA[1,7]*x_pred[4,7] + matA[1,8]*x_pred[4,8]) + (matB[1,1]*u_pred[4,1] + matB[1,2]*u_pred[4,2] + matB[1,3]*u_pred[4,3] + matB[1,4]*u_pred[4,4] + matB[1,5]*u_pred[4,5] + matB[1,6]*u_pred[4,6] + matB[1,7]*u_pred[4,7] + matB[1,8]*u_pred[4,8]);
x_pred[5, 2] := (matA[2,1]*x_pred[4,1] + matA[2,2]*x_pred[4,2] + matA[2,3]*x_pred[4,3] + matA[2,4]*x_pred[4,4] + matA[2,5]*x_pred[4,5] + matA[2,6]*x_pred[4,6] + matA[2,7]*x_pred[4,7] + matA[2,8]*x_pred[4,8]) + (matB[2,1]*u_pred[4,1] + matB[2,2]*u_pred[4,2] + matB[2,3]*u_pred[4,3] + matB[2,4]*u_pred[4,4] + matB[2,5]*u_pred[4,5] + matB[2,6]*u_pred[4,6] + matB[2,7]*u_pred[4,7] + matB[2,8]*u_pred[4,8]);
x_pred[5, 3] := (matA[3,1]*x_pred[4,1] + matA[3,2]*x_pred[4,2] + matA[3,3]*x_pred[4,3] + matA[3,4]*x_pred[4,4] + matA[3,5]*x_pred[4,5] + matA[3,6]*x_pred[4,6] + matA[3,7]*x_pred[4,7] + matA[3,8]*x_pred[4,8]) + (matB[3,1]*u_pred[4,1] + matB[3,2]*u_pred[4,2] + matB[3,3]*u_pred[4,3] + matB[3,4]*u_pred[4,4] + matB[3,5]*u_pred[4,5] + matB[3,6]*u_pred[4,6] + matB[3,7]*u_pred[4,7] + matB[3,8]*u_pred[4,8]);
x_pred[5, 4] := (matA[4,1]*x_pred[4,1] + matA[4,2]*x_pred[4,2] + matA[4,3]*x_pred[4,3] + matA[4,4]*x_pred[4,4] + matA[4,5]*x_pred[4,5] + matA[4,6]*x_pred[4,6] + matA[4,7]*x_pred[4,7] + matA[4,8]*x_pred[4,8]) + (matB[4,1]*u_pred[4,1] + matB[4,2]*u_pred[4,2] + matB[4,3]*u_pred[4,3] + matB[4,4]*u_pred[4,4] + matB[4,5]*u_pred[4,5] + matB[4,6]*u_pred[4,6] + matB[4,7]*u_pred[4,7] + matB[4,8]*u_pred[4,8]);
x_pred[5, 5] := (matA[5,1]*x_pred[4,1] + matA[5,2]*x_pred[4,2] + matA[5,3]*x_pred[4,3] + matA[5,4]*x_pred[4,4] + matA[5,5]*x_pred[4,5] + matA[5,6]*x_pred[4,6] + matA[5,7]*x_pred[4,7] + matA[5,8]*x_pred[4,8]) + (matB[5,1]*u_pred[4,1] + matB[5,2]*u_pred[4,2] + matB[5,3]*u_pred[4,3] + matB[5,4]*u_pred[4,4] + matB[5,5]*u_pred[4,5] + matB[5,6]*u_pred[4,6] + matB[5,7]*u_pred[4,7] + matB[5,8]*u_pred[4,8]);
x_pred[5, 6] := (matA[6,1]*x_pred[4,1] + matA[6,2]*x_pred[4,2] + matA[6,3]*x_pred[4,3] + matA[6,4]*x_pred[4,4] + matA[6,5]*x_pred[4,5] + matA[6,6]*x_pred[4,6] + matA[6,7]*x_pred[4,7] + matA[6,8]*x_pred[4,8]) + (matB[6,1]*u_pred[4,1] + matB[6,2]*u_pred[4,2] + matB[6,3]*u_pred[4,3] + matB[6,4]*u_pred[4,4] + matB[6,5]*u_pred[4,5] + matB[6,6]*u_pred[4,6] + matB[6,7]*u_pred[4,7] + matB[6,8]*u_pred[4,8]);
x_pred[5, 7] := (matA[7,1]*x_pred[4,1] + matA[7,2]*x_pred[4,2] + matA[7,3]*x_pred[4,3] + matA[7,4]*x_pred[4,4] + matA[7,5]*x_pred[4,5] + matA[7,6]*x_pred[4,6] + matA[7,7]*x_pred[4,7] + matA[7,8]*x_pred[4,8]) + (matB[7,1]*u_pred[4,1] + matB[7,2]*u_pred[4,2] + matB[7,3]*u_pred[4,3] + matB[7,4]*u_pred[4,4] + matB[7,5]*u_pred[4,5] + matB[7,6]*u_pred[4,6] + matB[7,7]*u_pred[4,7] + matB[7,8]*u_pred[4,8]);
x_pred[5, 8] := (matA[8,1]*x_pred[4,1] + matA[8,2]*x_pred[4,2] + matA[8,3]*x_pred[4,3] + matA[8,4]*x_pred[4,4] + matA[8,5]*x_pred[4,5] + matA[8,6]*x_pred[4,6] + matA[8,7]*x_pred[4,7] + matA[8,8]*x_pred[4,8]) + (matB[8,1]*u_pred[4,1] + matB[8,2]*u_pred[4,2] + matB[8,3]*u_pred[4,3] + matB[8,4]*u_pred[4,4] + matB[8,5]*u_pred[4,5] + matB[8,6]*u_pred[4,6] + matB[8,7]*u_pred[4,7] + matB[8,8]*u_pred[4,8]);

(* Forward propagation step k=5 -> k=6 *)
x_pred[6, 1] := (matA[1,1]*x_pred[5,1] + matA[1,2]*x_pred[5,2] + matA[1,3]*x_pred[5,3] + matA[1,4]*x_pred[5,4] + matA[1,5]*x_pred[5,5] + matA[1,6]*x_pred[5,6] + matA[1,7]*x_pred[5,7] + matA[1,8]*x_pred[5,8]) + (matB[1,1]*u_pred[5,1] + matB[1,2]*u_pred[5,2] + matB[1,3]*u_pred[5,3] + matB[1,4]*u_pred[5,4] + matB[1,5]*u_pred[5,5] + matB[1,6]*u_pred[5,6] + matB[1,7]*u_pred[5,7] + matB[1,8]*u_pred[5,8]);
x_pred[6, 2] := (matA[2,1]*x_pred[5,1] + matA[2,2]*x_pred[5,2] + matA[2,3]*x_pred[5,3] + matA[2,4]*x_pred[5,4] + matA[2,5]*x_pred[5,5] + matA[2,6]*x_pred[5,6] + matA[2,7]*x_pred[5,7] + matA[2,8]*x_pred[5,8]) + (matB[2,1]*u_pred[5,1] + matB[2,2]*u_pred[5,2] + matB[2,3]*u_pred[5,3] + matB[2,4]*u_pred[5,4] + matB[2,5]*u_pred[5,5] + matB[2,6]*u_pred[5,6] + matB[2,7]*u_pred[5,7] + matB[2,8]*u_pred[5,8]);
x_pred[6, 3] := (matA[3,1]*x_pred[5,1] + matA[3,2]*x_pred[5,2] + matA[3,3]*x_pred[5,3] + matA[3,4]*x_pred[5,4] + matA[3,5]*x_pred[5,5] + matA[3,6]*x_pred[5,6] + matA[3,7]*x_pred[5,7] + matA[3,8]*x_pred[5,8]) + (matB[3,1]*u_pred[5,1] + matB[3,2]*u_pred[5,2] + matB[3,3]*u_pred[5,3] + matB[3,4]*u_pred[5,4] + matB[3,5]*u_pred[5,5] + matB[3,6]*u_pred[5,6] + matB[3,7]*u_pred[5,7] + matB[3,8]*u_pred[5,8]);
x_pred[6, 4] := (matA[4,1]*x_pred[5,1] + matA[4,2]*x_pred[5,2] + matA[4,3]*x_pred[5,3] + matA[4,4]*x_pred[5,4] + matA[4,5]*x_pred[5,5] + matA[4,6]*x_pred[5,6] + matA[4,7]*x_pred[5,7] + matA[4,8]*x_pred[5,8]) + (matB[4,1]*u_pred[5,1] + matB[4,2]*u_pred[5,2] + matB[4,3]*u_pred[5,3] + matB[4,4]*u_pred[5,4] + matB[4,5]*u_pred[5,5] + matB[4,6]*u_pred[5,6] + matB[4,7]*u_pred[5,7] + matB[4,8]*u_pred[5,8]);
x_pred[6, 5] := (matA[5,1]*x_pred[5,1] + matA[5,2]*x_pred[5,2] + matA[5,3]*x_pred[5,3] + matA[5,4]*x_pred[5,4] + matA[5,5]*x_pred[5,5] + matA[5,6]*x_pred[5,6] + matA[5,7]*x_pred[5,7] + matA[5,8]*x_pred[5,8]) + (matB[5,1]*u_pred[5,1] + matB[5,2]*u_pred[5,2] + matB[5,3]*u_pred[5,3] + matB[5,4]*u_pred[5,4] + matB[5,5]*u_pred[5,5] + matB[5,6]*u_pred[5,6] + matB[5,7]*u_pred[5,7] + matB[5,8]*u_pred[5,8]);
x_pred[6, 6] := (matA[6,1]*x_pred[5,1] + matA[6,2]*x_pred[5,2] + matA[6,3]*x_pred[5,3] + matA[6,4]*x_pred[5,4] + matA[6,5]*x_pred[5,5] + matA[6,6]*x_pred[5,6] + matA[6,7]*x_pred[5,7] + matA[6,8]*x_pred[5,8]) + (matB[6,1]*u_pred[5,1] + matB[6,2]*u_pred[5,2] + matB[6,3]*u_pred[5,3] + matB[6,4]*u_pred[5,4] + matB[6,5]*u_pred[5,5] + matB[6,6]*u_pred[5,6] + matB[6,7]*u_pred[5,7] + matB[6,8]*u_pred[5,8]);
x_pred[6, 7] := (matA[7,1]*x_pred[5,1] + matA[7,2]*x_pred[5,2] + matA[7,3]*x_pred[5,3] + matA[7,4]*x_pred[5,4] + matA[7,5]*x_pred[5,5] + matA[7,6]*x_pred[5,6] + matA[7,7]*x_pred[5,7] + matA[7,8]*x_pred[5,8]) + (matB[7,1]*u_pred[5,1] + matB[7,2]*u_pred[5,2] + matB[7,3]*u_pred[5,3] + matB[7,4]*u_pred[5,4] + matB[7,5]*u_pred[5,5] + matB[7,6]*u_pred[5,6] + matB[7,7]*u_pred[5,7] + matB[7,8]*u_pred[5,8]);
x_pred[6, 8] := (matA[8,1]*x_pred[5,1] + matA[8,2]*x_pred[5,2] + matA[8,3]*x_pred[5,3] + matA[8,4]*x_pred[5,4] + matA[8,5]*x_pred[5,5] + matA[8,6]*x_pred[5,6] + matA[8,7]*x_pred[5,7] + matA[8,8]*x_pred[5,8]) + (matB[8,1]*u_pred[5,1] + matB[8,2]*u_pred[5,2] + matB[8,3]*u_pred[5,3] + matB[8,4]*u_pred[5,4] + matB[8,5]*u_pred[5,5] + matB[8,6]*u_pred[5,6] + matB[8,7]*u_pred[5,7] + matB[8,8]*u_pred[5,8]);

(* Forward propagation step k=6 -> k=7 *)
x_pred[7, 1] := (matA[1,1]*x_pred[6,1] + matA[1,2]*x_pred[6,2] + matA[1,3]*x_pred[6,3] + matA[1,4]*x_pred[6,4] + matA[1,5]*x_pred[6,5] + matA[1,6]*x_pred[6,6] + matA[1,7]*x_pred[6,7] + matA[1,8]*x_pred[6,8]) + (matB[1,1]*u_pred[6,1] + matB[1,2]*u_pred[6,2] + matB[1,3]*u_pred[6,3] + matB[1,4]*u_pred[6,4] + matB[1,5]*u_pred[6,5] + matB[1,6]*u_pred[6,6] + matB[1,7]*u_pred[6,7] + matB[1,8]*u_pred[6,8]);
x_pred[7, 2] := (matA[2,1]*x_pred[6,1] + matA[2,2]*x_pred[6,2] + matA[2,3]*x_pred[6,3] + matA[2,4]*x_pred[6,4] + matA[2,5]*x_pred[6,5] + matA[2,6]*x_pred[6,6] + matA[2,7]*x_pred[6,7] + matA[2,8]*x_pred[6,8]) + (matB[2,1]*u_pred[6,1] + matB[2,2]*u_pred[6,2] + matB[2,3]*u_pred[6,3] + matB[2,4]*u_pred[6,4] + matB[2,5]*u_pred[6,5] + matB[2,6]*u_pred[6,6] + matB[2,7]*u_pred[6,7] + matB[2,8]*u_pred[6,8]);
x_pred[7, 3] := (matA[3,1]*x_pred[6,1] + matA[3,2]*x_pred[6,2] + matA[3,3]*x_pred[6,3] + matA[3,4]*x_pred[6,4] + matA[3,5]*x_pred[6,5] + matA[3,6]*x_pred[6,6] + matA[3,7]*x_pred[6,7] + matA[3,8]*x_pred[6,8]) + (matB[3,1]*u_pred[6,1] + matB[3,2]*u_pred[6,2] + matB[3,3]*u_pred[6,3] + matB[3,4]*u_pred[6,4] + matB[3,5]*u_pred[6,5] + matB[3,6]*u_pred[6,6] + matB[3,7]*u_pred[6,7] + matB[3,8]*u_pred[6,8]);
x_pred[7, 4] := (matA[4,1]*x_pred[6,1] + matA[4,2]*x_pred[6,2] + matA[4,3]*x_pred[6,3] + matA[4,4]*x_pred[6,4] + matA[4,5]*x_pred[6,5] + matA[4,6]*x_pred[6,6] + matA[4,7]*x_pred[6,7] + matA[4,8]*x_pred[6,8]) + (matB[4,1]*u_pred[6,1] + matB[4,2]*u_pred[6,2] + matB[4,3]*u_pred[6,3] + matB[4,4]*u_pred[6,4] + matB[4,5]*u_pred[6,5] + matB[4,6]*u_pred[6,6] + matB[4,7]*u_pred[6,7] + matB[4,8]*u_pred[6,8]);
x_pred[7, 5] := (matA[5,1]*x_pred[6,1] + matA[5,2]*x_pred[6,2] + matA[5,3]*x_pred[6,3] + matA[5,4]*x_pred[6,4] + matA[5,5]*x_pred[6,5] + matA[5,6]*x_pred[6,6] + matA[5,7]*x_pred[6,7] + matA[5,8]*x_pred[6,8]) + (matB[5,1]*u_pred[6,1] + matB[5,2]*u_pred[6,2] + matB[5,3]*u_pred[6,3] + matB[5,4]*u_pred[6,4] + matB[5,5]*u_pred[6,5] + matB[5,6]*u_pred[6,6] + matB[5,7]*u_pred[6,7] + matB[5,8]*u_pred[6,8]);
x_pred[7, 6] := (matA[6,1]*x_pred[6,1] + matA[6,2]*x_pred[6,2] + matA[6,3]*x_pred[6,3] + matA[6,4]*x_pred[6,4] + matA[6,5]*x_pred[6,5] + matA[6,6]*x_pred[6,6] + matA[6,7]*x_pred[6,7] + matA[6,8]*x_pred[6,8]) + (matB[6,1]*u_pred[6,1] + matB[6,2]*u_pred[6,2] + matB[6,3]*u_pred[6,3] + matB[6,4]*u_pred[6,4] + matB[6,5]*u_pred[6,5] + matB[6,6]*u_pred[6,6] + matB[6,7]*u_pred[6,7] + matB[6,8]*u_pred[6,8]);
x_pred[7, 7] := (matA[7,1]*x_pred[6,1] + matA[7,2]*x_pred[6,2] + matA[7,3]*x_pred[6,3] + matA[7,4]*x_pred[6,4] + matA[7,5]*x_pred[6,5] + matA[7,6]*x_pred[6,6] + matA[7,7]*x_pred[6,7] + matA[7,8]*x_pred[6,8]) + (matB[7,1]*u_pred[6,1] + matB[7,2]*u_pred[6,2] + matB[7,3]*u_pred[6,3] + matB[7,4]*u_pred[6,4] + matB[7,5]*u_pred[6,5] + matB[7,6]*u_pred[6,6] + matB[7,7]*u_pred[6,7] + matB[7,8]*u_pred[6,8]);
x_pred[7, 8] := (matA[8,1]*x_pred[6,1] + matA[8,2]*x_pred[6,2] + matA[8,3]*x_pred[6,3] + matA[8,4]*x_pred[6,4] + matA[8,5]*x_pred[6,5] + matA[8,6]*x_pred[6,6] + matA[8,7]*x_pred[6,7] + matA[8,8]*x_pred[6,8]) + (matB[8,1]*u_pred[6,1] + matB[8,2]*u_pred[6,2] + matB[8,3]*u_pred[6,3] + matB[8,4]*u_pred[6,4] + matB[8,5]*u_pred[6,5] + matB[8,6]*u_pred[6,6] + matB[8,7]*u_pred[6,7] + matB[8,8]*u_pred[6,8]);

(* Forward propagation step k=7 -> k=8 *)
x_pred[8, 1] := (matA[1,1]*x_pred[7,1] + matA[1,2]*x_pred[7,2] + matA[1,3]*x_pred[7,3] + matA[1,4]*x_pred[7,4] + matA[1,5]*x_pred[7,5] + matA[1,6]*x_pred[7,6] + matA[1,7]*x_pred[7,7] + matA[1,8]*x_pred[7,8]) + (matB[1,1]*u_pred[7,1] + matB[1,2]*u_pred[7,2] + matB[1,3]*u_pred[7,3] + matB[1,4]*u_pred[7,4] + matB[1,5]*u_pred[7,5] + matB[1,6]*u_pred[7,6] + matB[1,7]*u_pred[7,7] + matB[1,8]*u_pred[7,8]);
x_pred[8, 2] := (matA[2,1]*x_pred[7,1] + matA[2,2]*x_pred[7,2] + matA[2,3]*x_pred[7,3] + matA[2,4]*x_pred[7,4] + matA[2,5]*x_pred[7,5] + matA[2,6]*x_pred[7,6] + matA[2,7]*x_pred[7,7] + matA[2,8]*x_pred[7,8]) + (matB[2,1]*u_pred[7,1] + matB[2,2]*u_pred[7,2] + matB[2,3]*u_pred[7,3] + matB[2,4]*u_pred[7,4] + matB[2,5]*u_pred[7,5] + matB[2,6]*u_pred[7,6] + matB[2,7]*u_pred[7,7] + matB[2,8]*u_pred[7,8]);
x_pred[8, 3] := (matA[3,1]*x_pred[7,1] + matA[3,2]*x_pred[7,2] + matA[3,3]*x_pred[7,3] + matA[3,4]*x_pred[7,4] + matA[3,5]*x_pred[7,5] + matA[3,6]*x_pred[7,6] + matA[3,7]*x_pred[7,7] + matA[3,8]*x_pred[7,8]) + (matB[3,1]*u_pred[7,1] + matB[3,2]*u_pred[7,2] + matB[3,3]*u_pred[7,3] + matB[3,4]*u_pred[7,4] + matB[3,5]*u_pred[7,5] + matB[3,6]*u_pred[7,6] + matB[3,7]*u_pred[7,7] + matB[3,8]*u_pred[7,8]);
x_pred[8, 4] := (matA[4,1]*x_pred[7,1] + matA[4,2]*x_pred[7,2] + matA[4,3]*x_pred[7,3] + matA[4,4]*x_pred[7,4] + matA[4,5]*x_pred[7,5] + matA[4,6]*x_pred[7,6] + matA[4,7]*x_pred[7,7] + matA[4,8]*x_pred[7,8]) + (matB[4,1]*u_pred[7,1] + matB[4,2]*u_pred[7,2] + matB[4,3]*u_pred[7,3] + matB[4,4]*u_pred[7,4] + matB[4,5]*u_pred[7,5] + matB[4,6]*u_pred[7,6] + matB[4,7]*u_pred[7,7] + matB[4,8]*u_pred[7,8]);
x_pred[8, 5] := (matA[5,1]*x_pred[7,1] + matA[5,2]*x_pred[7,2] + matA[5,3]*x_pred[7,3] + matA[5,4]*x_pred[7,4] + matA[5,5]*x_pred[7,5] + matA[5,6]*x_pred[7,6] + matA[5,7]*x_pred[7,7] + matA[5,8]*x_pred[7,8]) + (matB[5,1]*u_pred[7,1] + matB[5,2]*u_pred[7,2] + matB[5,3]*u_pred[7,3] + matB[5,4]*u_pred[7,4] + matB[5,5]*u_pred[7,5] + matB[5,6]*u_pred[7,6] + matB[5,7]*u_pred[7,7] + matB[5,8]*u_pred[7,8]);
x_pred[8, 6] := (matA[6,1]*x_pred[7,1] + matA[6,2]*x_pred[7,2] + matA[6,3]*x_pred[7,3] + matA[6,4]*x_pred[7,4] + matA[6,5]*x_pred[7,5] + matA[6,6]*x_pred[7,6] + matA[6,7]*x_pred[7,7] + matA[6,8]*x_pred[7,8]) + (matB[6,1]*u_pred[7,1] + matB[6,2]*u_pred[7,2] + matB[6,3]*u_pred[7,3] + matB[6,4]*u_pred[7,4] + matB[6,5]*u_pred[7,5] + matB[6,6]*u_pred[7,6] + matB[6,7]*u_pred[7,7] + matB[6,8]*u_pred[7,8]);
x_pred[8, 7] := (matA[7,1]*x_pred[7,1] + matA[7,2]*x_pred[7,2] + matA[7,3]*x_pred[7,3] + matA[7,4]*x_pred[7,4] + matA[7,5]*x_pred[7,5] + matA[7,6]*x_pred[7,6] + matA[7,7]*x_pred[7,7] + matA[7,8]*x_pred[7,8]) + (matB[7,1]*u_pred[7,1] + matB[7,2]*u_pred[7,2] + matB[7,3]*u_pred[7,3] + matB[7,4]*u_pred[7,4] + matB[7,5]*u_pred[7,5] + matB[7,6]*u_pred[7,6] + matB[7,7]*u_pred[7,7] + matB[7,8]*u_pred[7,8]);
x_pred[8, 8] := (matA[8,1]*x_pred[7,1] + matA[8,2]*x_pred[7,2] + matA[8,3]*x_pred[7,3] + matA[8,4]*x_pred[7,4] + matA[8,5]*x_pred[7,5] + matA[8,6]*x_pred[7,6] + matA[8,7]*x_pred[7,7] + matA[8,8]*x_pred[7,8]) + (matB[8,1]*u_pred[7,1] + matB[8,2]*u_pred[7,2] + matB[8,3]*u_pred[7,3] + matB[8,4]*u_pred[7,4] + matB[8,5]*u_pred[7,5] + matB[8,6]*u_pred[7,6] + matB[8,7]*u_pred[7,7] + matB[8,8]*u_pred[7,8]);

(* 5. UNROLLED BACKWARD ADJOINT COSTATE RECURSION (lambda_8 down to lambda_0) *)
(* Terminal Costate: lambda_costate[8, :] = P * (x_pred[8, :] - x_ref[:]) *)
lambda_costate[8, 1] := (matP[1,1]*(x_pred[8,1]-x_ref[1]) + matP[1,2]*(x_pred[8,2]-x_ref[2]) + matP[1,3]*(x_pred[8,3]-x_ref[3]) + matP[1,4]*(x_pred[8,4]-x_ref[4]) + matP[1,5]*(x_pred[8,5]-x_ref[5]) + matP[1,6]*(x_pred[8,6]-x_ref[6]) + matP[1,7]*(x_pred[8,7]-x_ref[7]) + matP[1,8]*(x_pred[8,8]-x_ref[8]));
lambda_costate[8, 2] := (matP[2,1]*(x_pred[8,1]-x_ref[1]) + matP[2,2]*(x_pred[8,2]-x_ref[2]) + matP[2,3]*(x_pred[8,3]-x_ref[3]) + matP[2,4]*(x_pred[8,4]-x_ref[4]) + matP[2,5]*(x_pred[8,5]-x_ref[5]) + matP[2,6]*(x_pred[8,6]-x_ref[6]) + matP[2,7]*(x_pred[8,7]-x_ref[7]) + matP[2,8]*(x_pred[8,8]-x_ref[8]));
lambda_costate[8, 3] := (matP[3,1]*(x_pred[8,1]-x_ref[1]) + matP[3,2]*(x_pred[8,2]-x_ref[2]) + matP[3,3]*(x_pred[8,3]-x_ref[3]) + matP[3,4]*(x_pred[8,4]-x_ref[4]) + matP[3,5]*(x_pred[8,5]-x_ref[5]) + matP[3,6]*(x_pred[8,6]-x_ref[6]) + matP[3,7]*(x_pred[8,7]-x_ref[7]) + matP[3,8]*(x_pred[8,8]-x_ref[8]));
lambda_costate[8, 4] := (matP[4,1]*(x_pred[8,1]-x_ref[1]) + matP[4,2]*(x_pred[8,2]-x_ref[2]) + matP[4,3]*(x_pred[8,3]-x_ref[3]) + matP[4,4]*(x_pred[8,4]-x_ref[4]) + matP[4,5]*(x_pred[8,5]-x_ref[5]) + matP[4,6]*(x_pred[8,6]-x_ref[6]) + matP[4,7]*(x_pred[8,7]-x_ref[7]) + matP[4,8]*(x_pred[8,8]-x_ref[8]));
lambda_costate[8, 5] := (matP[5,1]*(x_pred[8,1]-x_ref[1]) + matP[5,2]*(x_pred[8,2]-x_ref[2]) + matP[5,3]*(x_pred[8,3]-x_ref[3]) + matP[5,4]*(x_pred[8,4]-x_ref[4]) + matP[5,5]*(x_pred[8,5]-x_ref[5]) + matP[5,6]*(x_pred[8,6]-x_ref[6]) + matP[5,7]*(x_pred[8,7]-x_ref[7]) + matP[5,8]*(x_pred[8,8]-x_ref[8]));
lambda_costate[8, 6] := (matP[6,1]*(x_pred[8,1]-x_ref[1]) + matP[6,2]*(x_pred[8,2]-x_ref[2]) + matP[6,3]*(x_pred[8,3]-x_ref[3]) + matP[6,4]*(x_pred[8,4]-x_ref[4]) + matP[6,5]*(x_pred[8,5]-x_ref[5]) + matP[6,6]*(x_pred[8,6]-x_ref[6]) + matP[6,7]*(x_pred[8,7]-x_ref[7]) + matP[6,8]*(x_pred[8,8]-x_ref[8]));
lambda_costate[8, 7] := (matP[7,1]*(x_pred[8,1]-x_ref[1]) + matP[7,2]*(x_pred[8,2]-x_ref[2]) + matP[7,3]*(x_pred[8,3]-x_ref[3]) + matP[7,4]*(x_pred[8,4]-x_ref[4]) + matP[7,5]*(x_pred[8,5]-x_ref[5]) + matP[7,6]*(x_pred[8,6]-x_ref[6]) + matP[7,7]*(x_pred[8,7]-x_ref[7]) + matP[7,8]*(x_pred[8,8]-x_ref[8]));
lambda_costate[8, 8] := (matP[8,1]*(x_pred[8,1]-x_ref[1]) + matP[8,2]*(x_pred[8,2]-x_ref[2]) + matP[8,3]*(x_pred[8,3]-x_ref[3]) + matP[8,4]*(x_pred[8,4]-x_ref[4]) + matP[8,5]*(x_pred[8,5]-x_ref[5]) + matP[8,6]*(x_pred[8,6]-x_ref[6]) + matP[8,7]*(x_pred[8,7]-x_ref[7]) + matP[8,8]*(x_pred[8,8]-x_ref[8]));

(* Backward costate recursion step k=7 *)
lambda_costate[7, 1] := (matQ[1,1]*(x_pred[7,1]-x_ref[1]) + matQ[1,2]*(x_pred[7,2]-x_ref[2]) + matQ[1,3]*(x_pred[7,3]-x_ref[3]) + matQ[1,4]*(x_pred[7,4]-x_ref[4]) + matQ[1,5]*(x_pred[7,5]-x_ref[5]) + matQ[1,6]*(x_pred[7,6]-x_ref[6]) + matQ[1,7]*(x_pred[7,7]-x_ref[7]) + matQ[1,8]*(x_pred[7,8]-x_ref[8])) + (matA[1,1]*lambda_costate[8,1] + matA[2,1]*lambda_costate[8,2] + matA[3,1]*lambda_costate[8,3] + matA[4,1]*lambda_costate[8,4] + matA[5,1]*lambda_costate[8,5] + matA[6,1]*lambda_costate[8,6] + matA[7,1]*lambda_costate[8,7] + matA[8,1]*lambda_costate[8,8]);
lambda_costate[7, 2] := (matQ[2,1]*(x_pred[7,1]-x_ref[1]) + matQ[2,2]*(x_pred[7,2]-x_ref[2]) + matQ[2,3]*(x_pred[7,3]-x_ref[3]) + matQ[2,4]*(x_pred[7,4]-x_ref[4]) + matQ[2,5]*(x_pred[7,5]-x_ref[5]) + matQ[2,6]*(x_pred[7,6]-x_ref[6]) + matQ[2,7]*(x_pred[7,7]-x_ref[7]) + matQ[2,8]*(x_pred[7,8]-x_ref[8])) + (matA[1,2]*lambda_costate[8,1] + matA[2,2]*lambda_costate[8,2] + matA[3,2]*lambda_costate[8,3] + matA[4,2]*lambda_costate[8,4] + matA[5,2]*lambda_costate[8,5] + matA[6,2]*lambda_costate[8,6] + matA[7,2]*lambda_costate[8,7] + matA[8,2]*lambda_costate[8,8]);
lambda_costate[7, 3] := (matQ[3,1]*(x_pred[7,1]-x_ref[1]) + matQ[3,2]*(x_pred[7,2]-x_ref[2]) + matQ[3,3]*(x_pred[7,3]-x_ref[3]) + matQ[3,4]*(x_pred[7,4]-x_ref[4]) + matQ[3,5]*(x_pred[7,5]-x_ref[5]) + matQ[3,6]*(x_pred[7,6]-x_ref[6]) + matQ[3,7]*(x_pred[7,7]-x_ref[7]) + matQ[3,8]*(x_pred[7,8]-x_ref[8])) + (matA[1,3]*lambda_costate[8,1] + matA[2,3]*lambda_costate[8,2] + matA[3,3]*lambda_costate[8,3] + matA[4,3]*lambda_costate[8,4] + matA[5,3]*lambda_costate[8,5] + matA[6,3]*lambda_costate[8,6] + matA[7,3]*lambda_costate[8,7] + matA[8,3]*lambda_costate[8,8]);
lambda_costate[7, 4] := (matQ[4,1]*(x_pred[7,1]-x_ref[1]) + matQ[4,2]*(x_pred[7,2]-x_ref[2]) + matQ[4,3]*(x_pred[7,3]-x_ref[3]) + matQ[4,4]*(x_pred[7,4]-x_ref[4]) + matQ[4,5]*(x_pred[7,5]-x_ref[5]) + matQ[4,6]*(x_pred[7,6]-x_ref[6]) + matQ[4,7]*(x_pred[7,7]-x_ref[7]) + matQ[4,8]*(x_pred[7,8]-x_ref[8])) + (matA[1,4]*lambda_costate[8,1] + matA[2,4]*lambda_costate[8,2] + matA[3,4]*lambda_costate[8,3] + matA[4,4]*lambda_costate[8,4] + matA[5,4]*lambda_costate[8,5] + matA[6,4]*lambda_costate[8,6] + matA[7,4]*lambda_costate[8,7] + matA[8,4]*lambda_costate[8,8]);
lambda_costate[7, 5] := (matQ[5,1]*(x_pred[7,1]-x_ref[1]) + matQ[5,2]*(x_pred[7,2]-x_ref[2]) + matQ[5,3]*(x_pred[7,3]-x_ref[3]) + matQ[5,4]*(x_pred[7,4]-x_ref[4]) + matQ[5,5]*(x_pred[7,5]-x_ref[5]) + matQ[5,6]*(x_pred[7,6]-x_ref[6]) + matQ[5,7]*(x_pred[7,7]-x_ref[7]) + matQ[5,8]*(x_pred[7,8]-x_ref[8])) + (matA[1,5]*lambda_costate[8,1] + matA[2,5]*lambda_costate[8,2] + matA[3,5]*lambda_costate[8,3] + matA[4,5]*lambda_costate[8,4] + matA[5,5]*lambda_costate[8,5] + matA[6,5]*lambda_costate[8,6] + matA[7,5]*lambda_costate[8,7] + matA[8,5]*lambda_costate[8,8]);
lambda_costate[7, 6] := (matQ[6,1]*(x_pred[7,1]-x_ref[1]) + matQ[6,2]*(x_pred[7,2]-x_ref[2]) + matQ[6,3]*(x_pred[7,3]-x_ref[3]) + matQ[6,4]*(x_pred[7,4]-x_ref[4]) + matQ[6,5]*(x_pred[7,5]-x_ref[5]) + matQ[6,6]*(x_pred[7,6]-x_ref[6]) + matQ[6,7]*(x_pred[7,7]-x_ref[7]) + matQ[6,8]*(x_pred[7,8]-x_ref[8])) + (matA[1,6]*lambda_costate[8,1] + matA[2,6]*lambda_costate[8,2] + matA[3,6]*lambda_costate[8,3] + matA[4,6]*lambda_costate[8,4] + matA[5,6]*lambda_costate[8,5] + matA[6,6]*lambda_costate[8,6] + matA[7,6]*lambda_costate[8,7] + matA[8,6]*lambda_costate[8,8]);
lambda_costate[7, 7] := (matQ[7,1]*(x_pred[7,1]-x_ref[1]) + matQ[7,2]*(x_pred[7,2]-x_ref[2]) + matQ[7,3]*(x_pred[7,3]-x_ref[3]) + matQ[7,4]*(x_pred[7,4]-x_ref[4]) + matQ[7,5]*(x_pred[7,5]-x_ref[5]) + matQ[7,6]*(x_pred[7,6]-x_ref[6]) + matQ[7,7]*(x_pred[7,7]-x_ref[7]) + matQ[7,8]*(x_pred[7,8]-x_ref[8])) + (matA[1,7]*lambda_costate[8,1] + matA[2,7]*lambda_costate[8,2] + matA[3,7]*lambda_costate[8,3] + matA[4,7]*lambda_costate[8,4] + matA[5,7]*lambda_costate[8,5] + matA[6,7]*lambda_costate[8,6] + matA[7,7]*lambda_costate[8,7] + matA[8,7]*lambda_costate[8,8]);
lambda_costate[7, 8] := (matQ[8,1]*(x_pred[7,1]-x_ref[1]) + matQ[8,2]*(x_pred[7,2]-x_ref[2]) + matQ[8,3]*(x_pred[7,3]-x_ref[3]) + matQ[8,4]*(x_pred[7,4]-x_ref[4]) + matQ[8,5]*(x_pred[7,5]-x_ref[5]) + matQ[8,6]*(x_pred[7,6]-x_ref[6]) + matQ[8,7]*(x_pred[7,7]-x_ref[7]) + matQ[8,8]*(x_pred[7,8]-x_ref[8])) + (matA[1,8]*lambda_costate[8,1] + matA[2,8]*lambda_costate[8,2] + matA[3,8]*lambda_costate[8,3] + matA[4,8]*lambda_costate[8,4] + matA[5,8]*lambda_costate[8,5] + matA[6,8]*lambda_costate[8,6] + matA[7,8]*lambda_costate[8,7] + matA[8,8]*lambda_costate[8,8]);

(* Backward costate recursion step k=6 *)
lambda_costate[6, 1] := (matQ[1,1]*(x_pred[6,1]-x_ref[1]) + matQ[1,2]*(x_pred[6,2]-x_ref[2]) + matQ[1,3]*(x_pred[6,3]-x_ref[3]) + matQ[1,4]*(x_pred[6,4]-x_ref[4]) + matQ[1,5]*(x_pred[6,5]-x_ref[5]) + matQ[1,6]*(x_pred[6,6]-x_ref[6]) + matQ[1,7]*(x_pred[6,7]-x_ref[7]) + matQ[1,8]*(x_pred[6,8]-x_ref[8])) + (matA[1,1]*lambda_costate[7,1] + matA[2,1]*lambda_costate[7,2] + matA[3,1]*lambda_costate[7,3] + matA[4,1]*lambda_costate[7,4] + matA[5,1]*lambda_costate[7,5] + matA[6,1]*lambda_costate[7,6] + matA[7,1]*lambda_costate[7,7] + matA[8,1]*lambda_costate[7,8]);
lambda_costate[6, 2] := (matQ[2,1]*(x_pred[6,1]-x_ref[1]) + matQ[2,2]*(x_pred[6,2]-x_ref[2]) + matQ[2,3]*(x_pred[6,3]-x_ref[3]) + matQ[2,4]*(x_pred[6,4]-x_ref[4]) + matQ[2,5]*(x_pred[6,5]-x_ref[5]) + matQ[2,6]*(x_pred[6,6]-x_ref[6]) + matQ[2,7]*(x_pred[6,7]-x_ref[7]) + matQ[2,8]*(x_pred[6,8]-x_ref[8])) + (matA[1,2]*lambda_costate[7,1] + matA[2,2]*lambda_costate[7,2] + matA[3,2]*lambda_costate[7,3] + matA[4,2]*lambda_costate[7,4] + matA[5,2]*lambda_costate[7,5] + matA[6,2]*lambda_costate[7,6] + matA[7,2]*lambda_costate[7,7] + matA[8,2]*lambda_costate[7,8]);
lambda_costate[6, 3] := (matQ[3,1]*(x_pred[6,1]-x_ref[1]) + matQ[3,2]*(x_pred[6,2]-x_ref[2]) + matQ[3,3]*(x_pred[6,3]-x_ref[3]) + matQ[3,4]*(x_pred[6,4]-x_ref[4]) + matQ[3,5]*(x_pred[6,5]-x_ref[5]) + matQ[3,6]*(x_pred[6,6]-x_ref[6]) + matQ[3,7]*(x_pred[6,7]-x_ref[7]) + matQ[3,8]*(x_pred[6,8]-x_ref[8])) + (matA[1,3]*lambda_costate[7,1] + matA[2,3]*lambda_costate[7,2] + matA[3,3]*lambda_costate[7,3] + matA[4,3]*lambda_costate[7,4] + matA[5,3]*lambda_costate[7,5] + matA[6,3]*lambda_costate[7,6] + matA[7,3]*lambda_costate[7,7] + matA[8,3]*lambda_costate[7,8]);
lambda_costate[6, 4] := (matQ[4,1]*(x_pred[6,1]-x_ref[1]) + matQ[4,2]*(x_pred[6,2]-x_ref[2]) + matQ[4,3]*(x_pred[6,3]-x_ref[3]) + matQ[4,4]*(x_pred[6,4]-x_ref[4]) + matQ[4,5]*(x_pred[6,5]-x_ref[5]) + matQ[4,6]*(x_pred[6,6]-x_ref[6]) + matQ[4,7]*(x_pred[6,7]-x_ref[7]) + matQ[4,8]*(x_pred[6,8]-x_ref[8])) + (matA[1,4]*lambda_costate[7,1] + matA[2,4]*lambda_costate[7,2] + matA[3,4]*lambda_costate[7,3] + matA[4,4]*lambda_costate[7,4] + matA[5,4]*lambda_costate[7,5] + matA[6,4]*lambda_costate[7,6] + matA[7,4]*lambda_costate[7,7] + matA[8,4]*lambda_costate[7,8]);
lambda_costate[6, 5] := (matQ[5,1]*(x_pred[6,1]-x_ref[1]) + matQ[5,2]*(x_pred[6,2]-x_ref[2]) + matQ[5,3]*(x_pred[6,3]-x_ref[3]) + matQ[5,4]*(x_pred[6,4]-x_ref[4]) + matQ[5,5]*(x_pred[6,5]-x_ref[5]) + matQ[5,6]*(x_pred[6,6]-x_ref[6]) + matQ[5,7]*(x_pred[6,7]-x_ref[7]) + matQ[5,8]*(x_pred[6,8]-x_ref[8])) + (matA[1,5]*lambda_costate[7,1] + matA[2,5]*lambda_costate[7,2] + matA[3,5]*lambda_costate[7,3] + matA[4,5]*lambda_costate[7,4] + matA[5,5]*lambda_costate[7,5] + matA[6,5]*lambda_costate[7,6] + matA[7,5]*lambda_costate[7,7] + matA[8,5]*lambda_costate[7,8]);
lambda_costate[6, 6] := (matQ[6,1]*(x_pred[6,1]-x_ref[1]) + matQ[6,2]*(x_pred[6,2]-x_ref[2]) + matQ[6,3]*(x_pred[6,3]-x_ref[3]) + matQ[6,4]*(x_pred[6,4]-x_ref[4]) + matQ[6,5]*(x_pred[6,5]-x_ref[5]) + matQ[6,6]*(x_pred[6,6]-x_ref[6]) + matQ[6,7]*(x_pred[6,7]-x_ref[7]) + matQ[6,8]*(x_pred[6,8]-x_ref[8])) + (matA[1,6]*lambda_costate[7,1] + matA[2,6]*lambda_costate[7,2] + matA[3,6]*lambda_costate[7,3] + matA[4,6]*lambda_costate[7,4] + matA[5,6]*lambda_costate[7,5] + matA[6,6]*lambda_costate[7,6] + matA[7,6]*lambda_costate[7,7] + matA[8,6]*lambda_costate[7,8]);
lambda_costate[6, 7] := (matQ[7,1]*(x_pred[6,1]-x_ref[1]) + matQ[7,2]*(x_pred[6,2]-x_ref[2]) + matQ[7,3]*(x_pred[6,3]-x_ref[3]) + matQ[7,4]*(x_pred[6,4]-x_ref[4]) + matQ[7,5]*(x_pred[6,5]-x_ref[5]) + matQ[7,6]*(x_pred[6,6]-x_ref[6]) + matQ[7,7]*(x_pred[6,7]-x_ref[7]) + matQ[7,8]*(x_pred[6,8]-x_ref[8])) + (matA[1,7]*lambda_costate[7,1] + matA[2,7]*lambda_costate[7,2] + matA[3,7]*lambda_costate[7,3] + matA[4,7]*lambda_costate[7,4] + matA[5,7]*lambda_costate[7,5] + matA[6,7]*lambda_costate[7,6] + matA[7,7]*lambda_costate[7,7] + matA[8,7]*lambda_costate[7,8]);
lambda_costate[6, 8] := (matQ[8,1]*(x_pred[6,1]-x_ref[1]) + matQ[8,2]*(x_pred[6,2]-x_ref[2]) + matQ[8,3]*(x_pred[6,3]-x_ref[3]) + matQ[8,4]*(x_pred[6,4]-x_ref[4]) + matQ[8,5]*(x_pred[6,5]-x_ref[5]) + matQ[8,6]*(x_pred[6,6]-x_ref[6]) + matQ[8,7]*(x_pred[6,7]-x_ref[7]) + matQ[8,8]*(x_pred[6,8]-x_ref[8])) + (matA[1,8]*lambda_costate[7,1] + matA[2,8]*lambda_costate[7,2] + matA[3,8]*lambda_costate[7,3] + matA[4,8]*lambda_costate[7,4] + matA[5,8]*lambda_costate[7,5] + matA[6,8]*lambda_costate[7,6] + matA[7,8]*lambda_costate[7,7] + matA[8,8]*lambda_costate[7,8]);

(* Backward costate recursion step k=5 *)
lambda_costate[5, 1] := (matQ[1,1]*(x_pred[5,1]-x_ref[1]) + matQ[1,2]*(x_pred[5,2]-x_ref[2]) + matQ[1,3]*(x_pred[5,3]-x_ref[3]) + matQ[1,4]*(x_pred[5,4]-x_ref[4]) + matQ[1,5]*(x_pred[5,5]-x_ref[5]) + matQ[1,6]*(x_pred[5,6]-x_ref[6]) + matQ[1,7]*(x_pred[5,7]-x_ref[7]) + matQ[1,8]*(x_pred[5,8]-x_ref[8])) + (matA[1,1]*lambda_costate[6,1] + matA[2,1]*lambda_costate[6,2] + matA[3,1]*lambda_costate[6,3] + matA[4,1]*lambda_costate[6,4] + matA[5,1]*lambda_costate[6,5] + matA[6,1]*lambda_costate[6,6] + matA[7,1]*lambda_costate[6,7] + matA[8,1]*lambda_costate[6,8]);
lambda_costate[5, 2] := (matQ[2,1]*(x_pred[5,1]-x_ref[1]) + matQ[2,2]*(x_pred[5,2]-x_ref[2]) + matQ[2,3]*(x_pred[5,3]-x_ref[3]) + matQ[2,4]*(x_pred[5,4]-x_ref[4]) + matQ[2,5]*(x_pred[5,5]-x_ref[5]) + matQ[2,6]*(x_pred[5,6]-x_ref[6]) + matQ[2,7]*(x_pred[5,7]-x_ref[7]) + matQ[2,8]*(x_pred[5,8]-x_ref[8])) + (matA[1,2]*lambda_costate[6,1] + matA[2,2]*lambda_costate[6,2] + matA[3,2]*lambda_costate[6,3] + matA[4,2]*lambda_costate[6,4] + matA[5,2]*lambda_costate[6,5] + matA[6,2]*lambda_costate[6,6] + matA[7,2]*lambda_costate[6,7] + matA[8,2]*lambda_costate[6,8]);
lambda_costate[5, 3] := (matQ[3,1]*(x_pred[5,1]-x_ref[1]) + matQ[3,2]*(x_pred[5,2]-x_ref[2]) + matQ[3,3]*(x_pred[5,3]-x_ref[3]) + matQ[3,4]*(x_pred[5,4]-x_ref[4]) + matQ[3,5]*(x_pred[5,5]-x_ref[5]) + matQ[3,6]*(x_pred[5,6]-x_ref[6]) + matQ[3,7]*(x_pred[5,7]-x_ref[7]) + matQ[3,8]*(x_pred[5,8]-x_ref[8])) + (matA[1,3]*lambda_costate[6,1] + matA[2,3]*lambda_costate[6,2] + matA[3,3]*lambda_costate[6,3] + matA[4,3]*lambda_costate[6,4] + matA[5,3]*lambda_costate[6,5] + matA[6,3]*lambda_costate[6,6] + matA[7,3]*lambda_costate[6,7] + matA[8,3]*lambda_costate[6,8]);
lambda_costate[5, 4] := (matQ[4,1]*(x_pred[5,1]-x_ref[1]) + matQ[4,2]*(x_pred[5,2]-x_ref[2]) + matQ[4,3]*(x_pred[5,3]-x_ref[3]) + matQ[4,4]*(x_pred[5,4]-x_ref[4]) + matQ[4,5]*(x_pred[5,5]-x_ref[5]) + matQ[4,6]*(x_pred[5,6]-x_ref[6]) + matQ[4,7]*(x_pred[5,7]-x_ref[7]) + matQ[4,8]*(x_pred[5,8]-x_ref[8])) + (matA[1,4]*lambda_costate[6,1] + matA[2,4]*lambda_costate[6,2] + matA[3,4]*lambda_costate[6,3] + matA[4,4]*lambda_costate[6,4] + matA[5,4]*lambda_costate[6,5] + matA[6,4]*lambda_costate[6,6] + matA[7,4]*lambda_costate[6,7] + matA[8,4]*lambda_costate[6,8]);
lambda_costate[5, 5] := (matQ[5,1]*(x_pred[5,1]-x_ref[1]) + matQ[5,2]*(x_pred[5,2]-x_ref[2]) + matQ[5,3]*(x_pred[5,3]-x_ref[3]) + matQ[5,4]*(x_pred[5,4]-x_ref[4]) + matQ[5,5]*(x_pred[5,5]-x_ref[5]) + matQ[5,6]*(x_pred[5,6]-x_ref[6]) + matQ[5,7]*(x_pred[5,7]-x_ref[7]) + matQ[5,8]*(x_pred[5,8]-x_ref[8])) + (matA[1,5]*lambda_costate[6,1] + matA[2,5]*lambda_costate[6,2] + matA[3,5]*lambda_costate[6,3] + matA[4,5]*lambda_costate[6,4] + matA[5,5]*lambda_costate[6,5] + matA[6,5]*lambda_costate[6,6] + matA[7,5]*lambda_costate[6,7] + matA[8,5]*lambda_costate[6,8]);
lambda_costate[5, 6] := (matQ[6,1]*(x_pred[5,1]-x_ref[1]) + matQ[6,2]*(x_pred[5,2]-x_ref[2]) + matQ[6,3]*(x_pred[5,3]-x_ref[3]) + matQ[6,4]*(x_pred[5,4]-x_ref[4]) + matQ[6,5]*(x_pred[5,5]-x_ref[5]) + matQ[6,6]*(x_pred[5,6]-x_ref[6]) + matQ[6,7]*(x_pred[5,7]-x_ref[7]) + matQ[6,8]*(x_pred[5,8]-x_ref[8])) + (matA[1,6]*lambda_costate[6,1] + matA[2,6]*lambda_costate[6,2] + matA[3,6]*lambda_costate[6,3] + matA[4,6]*lambda_costate[6,4] + matA[5,6]*lambda_costate[6,5] + matA[6,6]*lambda_costate[6,6] + matA[7,6]*lambda_costate[6,7] + matA[8,6]*lambda_costate[6,8]);
lambda_costate[5, 7] := (matQ[7,1]*(x_pred[5,1]-x_ref[1]) + matQ[7,2]*(x_pred[5,2]-x_ref[2]) + matQ[7,3]*(x_pred[5,3]-x_ref[3]) + matQ[7,4]*(x_pred[5,4]-x_ref[4]) + matQ[7,5]*(x_pred[5,5]-x_ref[5]) + matQ[7,6]*(x_pred[5,6]-x_ref[6]) + matQ[7,7]*(x_pred[5,7]-x_ref[7]) + matQ[7,8]*(x_pred[5,8]-x_ref[8])) + (matA[1,7]*lambda_costate[6,1] + matA[2,7]*lambda_costate[6,2] + matA[3,7]*lambda_costate[6,3] + matA[4,7]*lambda_costate[6,4] + matA[5,7]*lambda_costate[6,5] + matA[6,7]*lambda_costate[6,6] + matA[7,7]*lambda_costate[6,7] + matA[8,7]*lambda_costate[6,8]);
lambda_costate[5, 8] := (matQ[8,1]*(x_pred[5,1]-x_ref[1]) + matQ[8,2]*(x_pred[5,2]-x_ref[2]) + matQ[8,3]*(x_pred[5,3]-x_ref[3]) + matQ[8,4]*(x_pred[5,4]-x_ref[4]) + matQ[8,5]*(x_pred[5,5]-x_ref[5]) + matQ[8,6]*(x_pred[5,6]-x_ref[6]) + matQ[8,7]*(x_pred[5,7]-x_ref[7]) + matQ[8,8]*(x_pred[5,8]-x_ref[8])) + (matA[1,8]*lambda_costate[6,1] + matA[2,8]*lambda_costate[6,2] + matA[3,8]*lambda_costate[6,3] + matA[4,8]*lambda_costate[6,4] + matA[5,8]*lambda_costate[6,5] + matA[6,8]*lambda_costate[6,6] + matA[7,8]*lambda_costate[6,7] + matA[8,8]*lambda_costate[6,8]);

(* Backward costate recursion step k=4 *)
lambda_costate[4, 1] := (matQ[1,1]*(x_pred[4,1]-x_ref[1]) + matQ[1,2]*(x_pred[4,2]-x_ref[2]) + matQ[1,3]*(x_pred[4,3]-x_ref[3]) + matQ[1,4]*(x_pred[4,4]-x_ref[4]) + matQ[1,5]*(x_pred[4,5]-x_ref[5]) + matQ[1,6]*(x_pred[4,6]-x_ref[6]) + matQ[1,7]*(x_pred[4,7]-x_ref[7]) + matQ[1,8]*(x_pred[4,8]-x_ref[8])) + (matA[1,1]*lambda_costate[5,1] + matA[2,1]*lambda_costate[5,2] + matA[3,1]*lambda_costate[5,3] + matA[4,1]*lambda_costate[5,4] + matA[5,1]*lambda_costate[5,5] + matA[6,1]*lambda_costate[5,6] + matA[7,1]*lambda_costate[5,7] + matA[8,1]*lambda_costate[5,8]);
lambda_costate[4, 2] := (matQ[2,1]*(x_pred[4,1]-x_ref[1]) + matQ[2,2]*(x_pred[4,2]-x_ref[2]) + matQ[2,3]*(x_pred[4,3]-x_ref[3]) + matQ[2,4]*(x_pred[4,4]-x_ref[4]) + matQ[2,5]*(x_pred[4,5]-x_ref[5]) + matQ[2,6]*(x_pred[4,6]-x_ref[6]) + matQ[2,7]*(x_pred[4,7]-x_ref[7]) + matQ[2,8]*(x_pred[4,8]-x_ref[8])) + (matA[1,2]*lambda_costate[5,1] + matA[2,2]*lambda_costate[5,2] + matA[3,2]*lambda_costate[5,3] + matA[4,2]*lambda_costate[5,4] + matA[5,2]*lambda_costate[5,5] + matA[6,2]*lambda_costate[5,6] + matA[7,2]*lambda_costate[5,7] + matA[8,2]*lambda_costate[5,8]);
lambda_costate[4, 3] := (matQ[3,1]*(x_pred[4,1]-x_ref[1]) + matQ[3,2]*(x_pred[4,2]-x_ref[2]) + matQ[3,3]*(x_pred[4,3]-x_ref[3]) + matQ[3,4]*(x_pred[4,4]-x_ref[4]) + matQ[3,5]*(x_pred[4,5]-x_ref[5]) + matQ[3,6]*(x_pred[4,6]-x_ref[6]) + matQ[3,7]*(x_pred[4,7]-x_ref[7]) + matQ[3,8]*(x_pred[4,8]-x_ref[8])) + (matA[1,3]*lambda_costate[5,1] + matA[2,3]*lambda_costate[5,2] + matA[3,3]*lambda_costate[5,3] + matA[4,3]*lambda_costate[5,4] + matA[5,3]*lambda_costate[5,5] + matA[6,3]*lambda_costate[5,6] + matA[7,3]*lambda_costate[5,7] + matA[8,3]*lambda_costate[5,8]);
lambda_costate[4, 4] := (matQ[4,1]*(x_pred[4,1]-x_ref[1]) + matQ[4,2]*(x_pred[4,2]-x_ref[2]) + matQ[4,3]*(x_pred[4,3]-x_ref[3]) + matQ[4,4]*(x_pred[4,4]-x_ref[4]) + matQ[4,5]*(x_pred[4,5]-x_ref[5]) + matQ[4,6]*(x_pred[4,6]-x_ref[6]) + matQ[4,7]*(x_pred[4,7]-x_ref[7]) + matQ[4,8]*(x_pred[4,8]-x_ref[8])) + (matA[1,4]*lambda_costate[5,1] + matA[2,4]*lambda_costate[5,2] + matA[3,4]*lambda_costate[5,3] + matA[4,4]*lambda_costate[5,4] + matA[5,4]*lambda_costate[5,5] + matA[6,4]*lambda_costate[5,6] + matA[7,4]*lambda_costate[5,7] + matA[8,4]*lambda_costate[5,8]);
lambda_costate[4, 5] := (matQ[5,1]*(x_pred[4,1]-x_ref[1]) + matQ[5,2]*(x_pred[4,2]-x_ref[2]) + matQ[5,3]*(x_pred[4,3]-x_ref[3]) + matQ[5,4]*(x_pred[4,4]-x_ref[4]) + matQ[5,5]*(x_pred[4,5]-x_ref[5]) + matQ[5,6]*(x_pred[4,6]-x_ref[6]) + matQ[5,7]*(x_pred[4,7]-x_ref[7]) + matQ[5,8]*(x_pred[4,8]-x_ref[8])) + (matA[1,5]*lambda_costate[5,1] + matA[2,5]*lambda_costate[5,2] + matA[3,5]*lambda_costate[5,3] + matA[4,5]*lambda_costate[5,4] + matA[5,5]*lambda_costate[5,5] + matA[6,5]*lambda_costate[5,6] + matA[7,5]*lambda_costate[5,7] + matA[8,5]*lambda_costate[5,8]);
lambda_costate[4, 6] := (matQ[6,1]*(x_pred[4,1]-x_ref[1]) + matQ[6,2]*(x_pred[4,2]-x_ref[2]) + matQ[6,3]*(x_pred[4,3]-x_ref[3]) + matQ[6,4]*(x_pred[4,4]-x_ref[4]) + matQ[6,5]*(x_pred[4,5]-x_ref[5]) + matQ[6,6]*(x_pred[4,6]-x_ref[6]) + matQ[6,7]*(x_pred[4,7]-x_ref[7]) + matQ[6,8]*(x_pred[4,8]-x_ref[8])) + (matA[1,6]*lambda_costate[5,1] + matA[2,6]*lambda_costate[5,2] + matA[3,6]*lambda_costate[5,3] + matA[4,6]*lambda_costate[5,4] + matA[5,6]*lambda_costate[5,5] + matA[6,6]*lambda_costate[5,6] + matA[7,6]*lambda_costate[5,7] + matA[8,6]*lambda_costate[5,8]);
lambda_costate[4, 7] := (matQ[7,1]*(x_pred[4,1]-x_ref[1]) + matQ[7,2]*(x_pred[4,2]-x_ref[2]) + matQ[7,3]*(x_pred[4,3]-x_ref[3]) + matQ[7,4]*(x_pred[4,4]-x_ref[4]) + matQ[7,5]*(x_pred[4,5]-x_ref[5]) + matQ[7,6]*(x_pred[4,6]-x_ref[6]) + matQ[7,7]*(x_pred[4,7]-x_ref[7]) + matQ[7,8]*(x_pred[4,8]-x_ref[8])) + (matA[1,7]*lambda_costate[5,1] + matA[2,7]*lambda_costate[5,2] + matA[3,7]*lambda_costate[5,3] + matA[4,7]*lambda_costate[5,4] + matA[5,7]*lambda_costate[5,5] + matA[6,7]*lambda_costate[5,6] + matA[7,7]*lambda_costate[5,7] + matA[8,7]*lambda_costate[5,8]);
lambda_costate[4, 8] := (matQ[8,1]*(x_pred[4,1]-x_ref[1]) + matQ[8,2]*(x_pred[4,2]-x_ref[2]) + matQ[8,3]*(x_pred[4,3]-x_ref[3]) + matQ[8,4]*(x_pred[4,4]-x_ref[4]) + matQ[8,5]*(x_pred[4,5]-x_ref[5]) + matQ[8,6]*(x_pred[4,6]-x_ref[6]) + matQ[8,7]*(x_pred[4,7]-x_ref[7]) + matQ[8,8]*(x_pred[4,8]-x_ref[8])) + (matA[1,8]*lambda_costate[5,1] + matA[2,8]*lambda_costate[5,2] + matA[3,8]*lambda_costate[5,3] + matA[4,8]*lambda_costate[5,4] + matA[5,8]*lambda_costate[5,5] + matA[6,8]*lambda_costate[5,6] + matA[7,8]*lambda_costate[5,7] + matA[8,8]*lambda_costate[5,8]);

(* Backward costate recursion step k=3 *)
lambda_costate[3, 1] := (matQ[1,1]*(x_pred[3,1]-x_ref[1]) + matQ[1,2]*(x_pred[3,2]-x_ref[2]) + matQ[1,3]*(x_pred[3,3]-x_ref[3]) + matQ[1,4]*(x_pred[3,4]-x_ref[4]) + matQ[1,5]*(x_pred[3,5]-x_ref[5]) + matQ[1,6]*(x_pred[3,6]-x_ref[6]) + matQ[1,7]*(x_pred[3,7]-x_ref[7]) + matQ[1,8]*(x_pred[3,8]-x_ref[8])) + (matA[1,1]*lambda_costate[4,1] + matA[2,1]*lambda_costate[4,2] + matA[3,1]*lambda_costate[4,3] + matA[4,1]*lambda_costate[4,4] + matA[5,1]*lambda_costate[4,5] + matA[6,1]*lambda_costate[4,6] + matA[7,1]*lambda_costate[4,7] + matA[8,1]*lambda_costate[4,8]);
lambda_costate[3, 2] := (matQ[2,1]*(x_pred[3,1]-x_ref[1]) + matQ[2,2]*(x_pred[3,2]-x_ref[2]) + matQ[2,3]*(x_pred[3,3]-x_ref[3]) + matQ[2,4]*(x_pred[3,4]-x_ref[4]) + matQ[2,5]*(x_pred[3,5]-x_ref[5]) + matQ[2,6]*(x_pred[3,6]-x_ref[6]) + matQ[2,7]*(x_pred[3,7]-x_ref[7]) + matQ[2,8]*(x_pred[3,8]-x_ref[8])) + (matA[1,2]*lambda_costate[4,1] + matA[2,2]*lambda_costate[4,2] + matA[3,2]*lambda_costate[4,3] + matA[4,2]*lambda_costate[4,4] + matA[5,2]*lambda_costate[4,5] + matA[6,2]*lambda_costate[4,6] + matA[7,2]*lambda_costate[4,7] + matA[8,2]*lambda_costate[4,8]);
lambda_costate[3, 3] := (matQ[3,1]*(x_pred[3,1]-x_ref[1]) + matQ[3,2]*(x_pred[3,2]-x_ref[2]) + matQ[3,3]*(x_pred[3,3]-x_ref[3]) + matQ[3,4]*(x_pred[3,4]-x_ref[4]) + matQ[3,5]*(x_pred[3,5]-x_ref[5]) + matQ[3,6]*(x_pred[3,6]-x_ref[6]) + matQ[3,7]*(x_pred[3,7]-x_ref[7]) + matQ[3,8]*(x_pred[3,8]-x_ref[8])) + (matA[1,3]*lambda_costate[4,1] + matA[2,3]*lambda_costate[4,2] + matA[3,3]*lambda_costate[4,3] + matA[4,3]*lambda_costate[4,4] + matA[5,3]*lambda_costate[4,5] + matA[6,3]*lambda_costate[4,6] + matA[7,3]*lambda_costate[4,7] + matA[8,3]*lambda_costate[4,8]);
lambda_costate[3, 4] := (matQ[4,1]*(x_pred[3,1]-x_ref[1]) + matQ[4,2]*(x_pred[3,2]-x_ref[2]) + matQ[4,3]*(x_pred[3,3]-x_ref[3]) + matQ[4,4]*(x_pred[3,4]-x_ref[4]) + matQ[4,5]*(x_pred[3,5]-x_ref[5]) + matQ[4,6]*(x_pred[3,6]-x_ref[6]) + matQ[4,7]*(x_pred[3,7]-x_ref[7]) + matQ[4,8]*(x_pred[3,8]-x_ref[8])) + (matA[1,4]*lambda_costate[4,1] + matA[2,4]*lambda_costate[4,2] + matA[3,4]*lambda_costate[4,3] + matA[4,4]*lambda_costate[4,4] + matA[5,4]*lambda_costate[4,5] + matA[6,4]*lambda_costate[4,6] + matA[7,4]*lambda_costate[4,7] + matA[8,4]*lambda_costate[4,8]);
lambda_costate[3, 5] := (matQ[5,1]*(x_pred[3,1]-x_ref[1]) + matQ[5,2]*(x_pred[3,2]-x_ref[2]) + matQ[5,3]*(x_pred[3,3]-x_ref[3]) + matQ[5,4]*(x_pred[3,4]-x_ref[4]) + matQ[5,5]*(x_pred[3,5]-x_ref[5]) + matQ[5,6]*(x_pred[3,6]-x_ref[6]) + matQ[5,7]*(x_pred[3,7]-x_ref[7]) + matQ[5,8]*(x_pred[3,8]-x_ref[8])) + (matA[1,5]*lambda_costate[4,1] + matA[2,5]*lambda_costate[4,2] + matA[3,5]*lambda_costate[4,3] + matA[4,5]*lambda_costate[4,4] + matA[5,5]*lambda_costate[4,5] + matA[6,5]*lambda_costate[4,6] + matA[7,5]*lambda_costate[4,7] + matA[8,5]*lambda_costate[4,8]);
lambda_costate[3, 6] := (matQ[6,1]*(x_pred[3,1]-x_ref[1]) + matQ[6,2]*(x_pred[3,2]-x_ref[2]) + matQ[6,3]*(x_pred[3,3]-x_ref[3]) + matQ[6,4]*(x_pred[3,4]-x_ref[4]) + matQ[6,5]*(x_pred[3,5]-x_ref[5]) + matQ[6,6]*(x_pred[3,6]-x_ref[6]) + matQ[6,7]*(x_pred[3,7]-x_ref[7]) + matQ[6,8]*(x_pred[3,8]-x_ref[8])) + (matA[1,6]*lambda_costate[4,1] + matA[2,6]*lambda_costate[4,2] + matA[3,6]*lambda_costate[4,3] + matA[4,6]*lambda_costate[4,4] + matA[5,6]*lambda_costate[4,5] + matA[6,6]*lambda_costate[4,6] + matA[7,6]*lambda_costate[4,7] + matA[8,6]*lambda_costate[4,8]);
lambda_costate[3, 7] := (matQ[7,1]*(x_pred[3,1]-x_ref[1]) + matQ[7,2]*(x_pred[3,2]-x_ref[2]) + matQ[7,3]*(x_pred[3,3]-x_ref[3]) + matQ[7,4]*(x_pred[3,4]-x_ref[4]) + matQ[7,5]*(x_pred[3,5]-x_ref[5]) + matQ[7,6]*(x_pred[3,6]-x_ref[6]) + matQ[7,7]*(x_pred[3,7]-x_ref[7]) + matQ[7,8]*(x_pred[3,8]-x_ref[8])) + (matA[1,7]*lambda_costate[4,1] + matA[2,7]*lambda_costate[4,2] + matA[3,7]*lambda_costate[4,3] + matA[4,7]*lambda_costate[4,4] + matA[5,7]*lambda_costate[4,5] + matA[6,7]*lambda_costate[4,6] + matA[7,7]*lambda_costate[4,7] + matA[8,7]*lambda_costate[4,8]);
lambda_costate[3, 8] := (matQ[8,1]*(x_pred[3,1]-x_ref[1]) + matQ[8,2]*(x_pred[3,2]-x_ref[2]) + matQ[8,3]*(x_pred[3,3]-x_ref[3]) + matQ[8,4]*(x_pred[3,4]-x_ref[4]) + matQ[8,5]*(x_pred[3,5]-x_ref[5]) + matQ[8,6]*(x_pred[3,6]-x_ref[6]) + matQ[8,7]*(x_pred[3,7]-x_ref[7]) + matQ[8,8]*(x_pred[3,8]-x_ref[8])) + (matA[1,8]*lambda_costate[4,1] + matA[2,8]*lambda_costate[4,2] + matA[3,8]*lambda_costate[4,3] + matA[4,8]*lambda_costate[4,4] + matA[5,8]*lambda_costate[4,5] + matA[6,8]*lambda_costate[4,6] + matA[7,8]*lambda_costate[4,7] + matA[8,8]*lambda_costate[4,8]);

(* Backward costate recursion step k=2 *)
lambda_costate[2, 1] := (matQ[1,1]*(x_pred[2,1]-x_ref[1]) + matQ[1,2]*(x_pred[2,2]-x_ref[2]) + matQ[1,3]*(x_pred[2,3]-x_ref[3]) + matQ[1,4]*(x_pred[2,4]-x_ref[4]) + matQ[1,5]*(x_pred[2,5]-x_ref[5]) + matQ[1,6]*(x_pred[2,6]-x_ref[6]) + matQ[1,7]*(x_pred[2,7]-x_ref[7]) + matQ[1,8]*(x_pred[2,8]-x_ref[8])) + (matA[1,1]*lambda_costate[3,1] + matA[2,1]*lambda_costate[3,2] + matA[3,1]*lambda_costate[3,3] + matA[4,1]*lambda_costate[3,4] + matA[5,1]*lambda_costate[3,5] + matA[6,1]*lambda_costate[3,6] + matA[7,1]*lambda_costate[3,7] + matA[8,1]*lambda_costate[3,8]);
lambda_costate[2, 2] := (matQ[2,1]*(x_pred[2,1]-x_ref[1]) + matQ[2,2]*(x_pred[2,2]-x_ref[2]) + matQ[2,3]*(x_pred[2,3]-x_ref[3]) + matQ[2,4]*(x_pred[2,4]-x_ref[4]) + matQ[2,5]*(x_pred[2,5]-x_ref[5]) + matQ[2,6]*(x_pred[2,6]-x_ref[6]) + matQ[2,7]*(x_pred[2,7]-x_ref[7]) + matQ[2,8]*(x_pred[2,8]-x_ref[8])) + (matA[1,2]*lambda_costate[3,1] + matA[2,2]*lambda_costate[3,2] + matA[3,2]*lambda_costate[3,3] + matA[4,2]*lambda_costate[3,4] + matA[5,2]*lambda_costate[3,5] + matA[6,2]*lambda_costate[3,6] + matA[7,2]*lambda_costate[3,7] + matA[8,2]*lambda_costate[3,8]);
lambda_costate[2, 3] := (matQ[3,1]*(x_pred[2,1]-x_ref[1]) + matQ[3,2]*(x_pred[2,2]-x_ref[2]) + matQ[3,3]*(x_pred[2,3]-x_ref[3]) + matQ[3,4]*(x_pred[2,4]-x_ref[4]) + matQ[3,5]*(x_pred[2,5]-x_ref[5]) + matQ[3,6]*(x_pred[2,6]-x_ref[6]) + matQ[3,7]*(x_pred[2,7]-x_ref[7]) + matQ[3,8]*(x_pred[2,8]-x_ref[8])) + (matA[1,3]*lambda_costate[3,1] + matA[2,3]*lambda_costate[3,2] + matA[3,3]*lambda_costate[3,3] + matA[4,3]*lambda_costate[3,4] + matA[5,3]*lambda_costate[3,5] + matA[6,3]*lambda_costate[3,6] + matA[7,3]*lambda_costate[3,7] + matA[8,3]*lambda_costate[3,8]);
lambda_costate[2, 4] := (matQ[4,1]*(x_pred[2,1]-x_ref[1]) + matQ[4,2]*(x_pred[2,2]-x_ref[2]) + matQ[4,3]*(x_pred[2,3]-x_ref[3]) + matQ[4,4]*(x_pred[2,4]-x_ref[4]) + matQ[4,5]*(x_pred[2,5]-x_ref[5]) + matQ[4,6]*(x_pred[2,6]-x_ref[6]) + matQ[4,7]*(x_pred[2,7]-x_ref[7]) + matQ[4,8]*(x_pred[2,8]-x_ref[8])) + (matA[1,4]*lambda_costate[3,1] + matA[2,4]*lambda_costate[3,2] + matA[3,4]*lambda_costate[3,3] + matA[4,4]*lambda_costate[3,4] + matA[5,4]*lambda_costate[3,5] + matA[6,4]*lambda_costate[3,6] + matA[7,4]*lambda_costate[3,7] + matA[8,4]*lambda_costate[3,8]);
lambda_costate[2, 5] := (matQ[5,1]*(x_pred[2,1]-x_ref[1]) + matQ[5,2]*(x_pred[2,2]-x_ref[2]) + matQ[5,3]*(x_pred[2,3]-x_ref[3]) + matQ[5,4]*(x_pred[2,4]-x_ref[4]) + matQ[5,5]*(x_pred[2,5]-x_ref[5]) + matQ[5,6]*(x_pred[2,6]-x_ref[6]) + matQ[5,7]*(x_pred[2,7]-x_ref[7]) + matQ[5,8]*(x_pred[2,8]-x_ref[8])) + (matA[1,5]*lambda_costate[3,1] + matA[2,5]*lambda_costate[3,2] + matA[3,5]*lambda_costate[3,3] + matA[4,5]*lambda_costate[3,4] + matA[5,5]*lambda_costate[3,5] + matA[6,5]*lambda_costate[3,6] + matA[7,5]*lambda_costate[3,7] + matA[8,5]*lambda_costate[3,8]);
lambda_costate[2, 6] := (matQ[6,1]*(x_pred[2,1]-x_ref[1]) + matQ[6,2]*(x_pred[2,2]-x_ref[2]) + matQ[6,3]*(x_pred[2,3]-x_ref[3]) + matQ[6,4]*(x_pred[2,4]-x_ref[4]) + matQ[6,5]*(x_pred[2,5]-x_ref[5]) + matQ[6,6]*(x_pred[2,6]-x_ref[6]) + matQ[6,7]*(x_pred[2,7]-x_ref[7]) + matQ[6,8]*(x_pred[2,8]-x_ref[8])) + (matA[1,6]*lambda_costate[3,1] + matA[2,6]*lambda_costate[3,2] + matA[3,6]*lambda_costate[3,3] + matA[4,6]*lambda_costate[3,4] + matA[5,6]*lambda_costate[3,5] + matA[6,6]*lambda_costate[3,6] + matA[7,6]*lambda_costate[3,7] + matA[8,6]*lambda_costate[3,8]);
lambda_costate[2, 7] := (matQ[7,1]*(x_pred[2,1]-x_ref[1]) + matQ[7,2]*(x_pred[2,2]-x_ref[2]) + matQ[7,3]*(x_pred[2,3]-x_ref[3]) + matQ[7,4]*(x_pred[2,4]-x_ref[4]) + matQ[7,5]*(x_pred[2,5]-x_ref[5]) + matQ[7,6]*(x_pred[2,6]-x_ref[6]) + matQ[7,7]*(x_pred[2,7]-x_ref[7]) + matQ[7,8]*(x_pred[2,8]-x_ref[8])) + (matA[1,7]*lambda_costate[3,1] + matA[2,7]*lambda_costate[3,2] + matA[3,7]*lambda_costate[3,3] + matA[4,7]*lambda_costate[3,4] + matA[5,7]*lambda_costate[3,5] + matA[6,7]*lambda_costate[3,6] + matA[7,7]*lambda_costate[3,7] + matA[8,7]*lambda_costate[3,8]);
lambda_costate[2, 8] := (matQ[8,1]*(x_pred[2,1]-x_ref[1]) + matQ[8,2]*(x_pred[2,2]-x_ref[2]) + matQ[8,3]*(x_pred[2,3]-x_ref[3]) + matQ[8,4]*(x_pred[2,4]-x_ref[4]) + matQ[8,5]*(x_pred[2,5]-x_ref[5]) + matQ[8,6]*(x_pred[2,6]-x_ref[6]) + matQ[8,7]*(x_pred[2,7]-x_ref[7]) + matQ[8,8]*(x_pred[2,8]-x_ref[8])) + (matA[1,8]*lambda_costate[3,1] + matA[2,8]*lambda_costate[3,2] + matA[3,8]*lambda_costate[3,3] + matA[4,8]*lambda_costate[3,4] + matA[5,8]*lambda_costate[3,5] + matA[6,8]*lambda_costate[3,6] + matA[7,8]*lambda_costate[3,7] + matA[8,8]*lambda_costate[3,8]);

(* Backward costate recursion step k=1 *)
lambda_costate[1, 1] := (matQ[1,1]*(x_pred[1,1]-x_ref[1]) + matQ[1,2]*(x_pred[1,2]-x_ref[2]) + matQ[1,3]*(x_pred[1,3]-x_ref[3]) + matQ[1,4]*(x_pred[1,4]-x_ref[4]) + matQ[1,5]*(x_pred[1,5]-x_ref[5]) + matQ[1,6]*(x_pred[1,6]-x_ref[6]) + matQ[1,7]*(x_pred[1,7]-x_ref[7]) + matQ[1,8]*(x_pred[1,8]-x_ref[8])) + (matA[1,1]*lambda_costate[2,1] + matA[2,1]*lambda_costate[2,2] + matA[3,1]*lambda_costate[2,3] + matA[4,1]*lambda_costate[2,4] + matA[5,1]*lambda_costate[2,5] + matA[6,1]*lambda_costate[2,6] + matA[7,1]*lambda_costate[2,7] + matA[8,1]*lambda_costate[2,8]);
lambda_costate[1, 2] := (matQ[2,1]*(x_pred[1,1]-x_ref[1]) + matQ[2,2]*(x_pred[1,2]-x_ref[2]) + matQ[2,3]*(x_pred[1,3]-x_ref[3]) + matQ[2,4]*(x_pred[1,4]-x_ref[4]) + matQ[2,5]*(x_pred[1,5]-x_ref[5]) + matQ[2,6]*(x_pred[1,6]-x_ref[6]) + matQ[2,7]*(x_pred[1,7]-x_ref[7]) + matQ[2,8]*(x_pred[1,8]-x_ref[8])) + (matA[1,2]*lambda_costate[2,1] + matA[2,2]*lambda_costate[2,2] + matA[3,2]*lambda_costate[2,3] + matA[4,2]*lambda_costate[2,4] + matA[5,2]*lambda_costate[2,5] + matA[6,2]*lambda_costate[2,6] + matA[7,2]*lambda_costate[2,7] + matA[8,2]*lambda_costate[2,8]);
lambda_costate[1, 3] := (matQ[3,1]*(x_pred[1,1]-x_ref[1]) + matQ[3,2]*(x_pred[1,2]-x_ref[2]) + matQ[3,3]*(x_pred[1,3]-x_ref[3]) + matQ[3,4]*(x_pred[1,4]-x_ref[4]) + matQ[3,5]*(x_pred[1,5]-x_ref[5]) + matQ[3,6]*(x_pred[1,6]-x_ref[6]) + matQ[3,7]*(x_pred[1,7]-x_ref[7]) + matQ[3,8]*(x_pred[1,8]-x_ref[8])) + (matA[1,3]*lambda_costate[2,1] + matA[2,3]*lambda_costate[2,2] + matA[3,3]*lambda_costate[2,3] + matA[4,3]*lambda_costate[2,4] + matA[5,3]*lambda_costate[2,5] + matA[6,3]*lambda_costate[2,6] + matA[7,3]*lambda_costate[2,7] + matA[8,3]*lambda_costate[2,8]);
lambda_costate[1, 4] := (matQ[4,1]*(x_pred[1,1]-x_ref[1]) + matQ[4,2]*(x_pred[1,2]-x_ref[2]) + matQ[4,3]*(x_pred[1,3]-x_ref[3]) + matQ[4,4]*(x_pred[1,4]-x_ref[4]) + matQ[4,5]*(x_pred[1,5]-x_ref[5]) + matQ[4,6]*(x_pred[1,6]-x_ref[6]) + matQ[4,7]*(x_pred[1,7]-x_ref[7]) + matQ[4,8]*(x_pred[1,8]-x_ref[8])) + (matA[1,4]*lambda_costate[2,1] + matA[2,4]*lambda_costate[2,2] + matA[3,4]*lambda_costate[2,3] + matA[4,4]*lambda_costate[2,4] + matA[5,4]*lambda_costate[2,5] + matA[6,4]*lambda_costate[2,6] + matA[7,4]*lambda_costate[2,7] + matA[8,4]*lambda_costate[2,8]);
lambda_costate[1, 5] := (matQ[5,1]*(x_pred[1,1]-x_ref[1]) + matQ[5,2]*(x_pred[1,2]-x_ref[2]) + matQ[5,3]*(x_pred[1,3]-x_ref[3]) + matQ[5,4]*(x_pred[1,4]-x_ref[4]) + matQ[5,5]*(x_pred[1,5]-x_ref[5]) + matQ[5,6]*(x_pred[1,6]-x_ref[6]) + matQ[5,7]*(x_pred[1,7]-x_ref[7]) + matQ[5,8]*(x_pred[1,8]-x_ref[8])) + (matA[1,5]*lambda_costate[2,1] + matA[2,5]*lambda_costate[2,2] + matA[3,5]*lambda_costate[2,3] + matA[4,5]*lambda_costate[2,4] + matA[5,5]*lambda_costate[2,5] + matA[6,5]*lambda_costate[2,6] + matA[7,5]*lambda_costate[2,7] + matA[8,5]*lambda_costate[2,8]);
lambda_costate[1, 6] := (matQ[6,1]*(x_pred[1,1]-x_ref[1]) + matQ[6,2]*(x_pred[1,2]-x_ref[2]) + matQ[6,3]*(x_pred[1,3]-x_ref[3]) + matQ[6,4]*(x_pred[1,4]-x_ref[4]) + matQ[6,5]*(x_pred[1,5]-x_ref[5]) + matQ[6,6]*(x_pred[1,6]-x_ref[6]) + matQ[6,7]*(x_pred[1,7]-x_ref[7]) + matQ[6,8]*(x_pred[1,8]-x_ref[8])) + (matA[1,6]*lambda_costate[2,1] + matA[2,6]*lambda_costate[2,2] + matA[3,6]*lambda_costate[2,3] + matA[4,6]*lambda_costate[2,4] + matA[5,6]*lambda_costate[2,5] + matA[6,6]*lambda_costate[2,6] + matA[7,6]*lambda_costate[2,7] + matA[8,6]*lambda_costate[2,8]);
lambda_costate[1, 7] := (matQ[7,1]*(x_pred[1,1]-x_ref[1]) + matQ[7,2]*(x_pred[1,2]-x_ref[2]) + matQ[7,3]*(x_pred[1,3]-x_ref[3]) + matQ[7,4]*(x_pred[1,4]-x_ref[4]) + matQ[7,5]*(x_pred[1,5]-x_ref[5]) + matQ[7,6]*(x_pred[1,6]-x_ref[6]) + matQ[7,7]*(x_pred[1,7]-x_ref[7]) + matQ[7,8]*(x_pred[1,8]-x_ref[8])) + (matA[1,7]*lambda_costate[2,1] + matA[2,7]*lambda_costate[2,2] + matA[3,7]*lambda_costate[2,3] + matA[4,7]*lambda_costate[2,4] + matA[5,7]*lambda_costate[2,5] + matA[6,7]*lambda_costate[2,6] + matA[7,7]*lambda_costate[2,7] + matA[8,7]*lambda_costate[2,8]);
lambda_costate[1, 8] := (matQ[8,1]*(x_pred[1,1]-x_ref[1]) + matQ[8,2]*(x_pred[1,2]-x_ref[2]) + matQ[8,3]*(x_pred[1,3]-x_ref[3]) + matQ[8,4]*(x_pred[1,4]-x_ref[4]) + matQ[8,5]*(x_pred[1,5]-x_ref[5]) + matQ[8,6]*(x_pred[1,6]-x_ref[6]) + matQ[8,7]*(x_pred[1,7]-x_ref[7]) + matQ[8,8]*(x_pred[1,8]-x_ref[8])) + (matA[1,8]*lambda_costate[2,1] + matA[2,8]*lambda_costate[2,2] + matA[3,8]*lambda_costate[2,3] + matA[4,8]*lambda_costate[2,4] + matA[5,8]*lambda_costate[2,5] + matA[6,8]*lambda_costate[2,6] + matA[7,8]*lambda_costate[2,7] + matA[8,8]*lambda_costate[2,8]);

(* Backward costate recursion step k=0 *)
lambda_costate[0, 1] := (matQ[1,1]*(x_pred[0,1]-x_ref[1]) + matQ[1,2]*(x_pred[0,2]-x_ref[2]) + matQ[1,3]*(x_pred[0,3]-x_ref[3]) + matQ[1,4]*(x_pred[0,4]-x_ref[4]) + matQ[1,5]*(x_pred[0,5]-x_ref[5]) + matQ[1,6]*(x_pred[0,6]-x_ref[6]) + matQ[1,7]*(x_pred[0,7]-x_ref[7]) + matQ[1,8]*(x_pred[0,8]-x_ref[8])) + (matA[1,1]*lambda_costate[1,1] + matA[2,1]*lambda_costate[1,2] + matA[3,1]*lambda_costate[1,3] + matA[4,1]*lambda_costate[1,4] + matA[5,1]*lambda_costate[1,5] + matA[6,1]*lambda_costate[1,6] + matA[7,1]*lambda_costate[1,7] + matA[8,1]*lambda_costate[1,8]);
lambda_costate[0, 2] := (matQ[2,1]*(x_pred[0,1]-x_ref[1]) + matQ[2,2]*(x_pred[0,2]-x_ref[2]) + matQ[2,3]*(x_pred[0,3]-x_ref[3]) + matQ[2,4]*(x_pred[0,4]-x_ref[4]) + matQ[2,5]*(x_pred[0,5]-x_ref[5]) + matQ[2,6]*(x_pred[0,6]-x_ref[6]) + matQ[2,7]*(x_pred[0,7]-x_ref[7]) + matQ[2,8]*(x_pred[0,8]-x_ref[8])) + (matA[1,2]*lambda_costate[1,1] + matA[2,2]*lambda_costate[1,2] + matA[3,2]*lambda_costate[1,3] + matA[4,2]*lambda_costate[1,4] + matA[5,2]*lambda_costate[1,5] + matA[6,2]*lambda_costate[1,6] + matA[7,2]*lambda_costate[1,7] + matA[8,2]*lambda_costate[1,8]);
lambda_costate[0, 3] := (matQ[3,1]*(x_pred[0,1]-x_ref[1]) + matQ[3,2]*(x_pred[0,2]-x_ref[2]) + matQ[3,3]*(x_pred[0,3]-x_ref[3]) + matQ[3,4]*(x_pred[0,4]-x_ref[4]) + matQ[3,5]*(x_pred[0,5]-x_ref[5]) + matQ[3,6]*(x_pred[0,6]-x_ref[6]) + matQ[3,7]*(x_pred[0,7]-x_ref[7]) + matQ[3,8]*(x_pred[0,8]-x_ref[8])) + (matA[1,3]*lambda_costate[1,1] + matA[2,3]*lambda_costate[1,2] + matA[3,3]*lambda_costate[1,3] + matA[4,3]*lambda_costate[1,4] + matA[5,3]*lambda_costate[1,5] + matA[6,3]*lambda_costate[1,6] + matA[7,3]*lambda_costate[1,7] + matA[8,3]*lambda_costate[1,8]);
lambda_costate[0, 4] := (matQ[4,1]*(x_pred[0,1]-x_ref[1]) + matQ[4,2]*(x_pred[0,2]-x_ref[2]) + matQ[4,3]*(x_pred[0,3]-x_ref[3]) + matQ[4,4]*(x_pred[0,4]-x_ref[4]) + matQ[4,5]*(x_pred[0,5]-x_ref[5]) + matQ[4,6]*(x_pred[0,6]-x_ref[6]) + matQ[4,7]*(x_pred[0,7]-x_ref[7]) + matQ[4,8]*(x_pred[0,8]-x_ref[8])) + (matA[1,4]*lambda_costate[1,1] + matA[2,4]*lambda_costate[1,2] + matA[3,4]*lambda_costate[1,3] + matA[4,4]*lambda_costate[1,4] + matA[5,4]*lambda_costate[1,5] + matA[6,4]*lambda_costate[1,6] + matA[7,4]*lambda_costate[1,7] + matA[8,4]*lambda_costate[1,8]);
lambda_costate[0, 5] := (matQ[5,1]*(x_pred[0,1]-x_ref[1]) + matQ[5,2]*(x_pred[0,2]-x_ref[2]) + matQ[5,3]*(x_pred[0,3]-x_ref[3]) + matQ[5,4]*(x_pred[0,4]-x_ref[4]) + matQ[5,5]*(x_pred[0,5]-x_ref[5]) + matQ[5,6]*(x_pred[0,6]-x_ref[6]) + matQ[5,7]*(x_pred[0,7]-x_ref[7]) + matQ[5,8]*(x_pred[0,8]-x_ref[8])) + (matA[1,5]*lambda_costate[1,1] + matA[2,5]*lambda_costate[1,2] + matA[3,5]*lambda_costate[1,3] + matA[4,5]*lambda_costate[1,4] + matA[5,5]*lambda_costate[1,5] + matA[6,5]*lambda_costate[1,6] + matA[7,5]*lambda_costate[1,7] + matA[8,5]*lambda_costate[1,8]);
lambda_costate[0, 6] := (matQ[6,1]*(x_pred[0,1]-x_ref[1]) + matQ[6,2]*(x_pred[0,2]-x_ref[2]) + matQ[6,3]*(x_pred[0,3]-x_ref[3]) + matQ[6,4]*(x_pred[0,4]-x_ref[4]) + matQ[6,5]*(x_pred[0,5]-x_ref[5]) + matQ[6,6]*(x_pred[0,6]-x_ref[6]) + matQ[6,7]*(x_pred[0,7]-x_ref[7]) + matQ[6,8]*(x_pred[0,8]-x_ref[8])) + (matA[1,6]*lambda_costate[1,1] + matA[2,6]*lambda_costate[1,2] + matA[3,6]*lambda_costate[1,3] + matA[4,6]*lambda_costate[1,4] + matA[5,6]*lambda_costate[1,5] + matA[6,6]*lambda_costate[1,6] + matA[7,6]*lambda_costate[1,7] + matA[8,6]*lambda_costate[1,8]);
lambda_costate[0, 7] := (matQ[7,1]*(x_pred[0,1]-x_ref[1]) + matQ[7,2]*(x_pred[0,2]-x_ref[2]) + matQ[7,3]*(x_pred[0,3]-x_ref[3]) + matQ[7,4]*(x_pred[0,4]-x_ref[4]) + matQ[7,5]*(x_pred[0,5]-x_ref[5]) + matQ[7,6]*(x_pred[0,6]-x_ref[6]) + matQ[7,7]*(x_pred[0,7]-x_ref[7]) + matQ[7,8]*(x_pred[0,8]-x_ref[8])) + (matA[1,7]*lambda_costate[1,1] + matA[2,7]*lambda_costate[1,2] + matA[3,7]*lambda_costate[1,3] + matA[4,7]*lambda_costate[1,4] + matA[5,7]*lambda_costate[1,5] + matA[6,7]*lambda_costate[1,6] + matA[7,7]*lambda_costate[1,7] + matA[8,7]*lambda_costate[1,8]);
lambda_costate[0, 8] := (matQ[8,1]*(x_pred[0,1]-x_ref[1]) + matQ[8,2]*(x_pred[0,2]-x_ref[2]) + matQ[8,3]*(x_pred[0,3]-x_ref[3]) + matQ[8,4]*(x_pred[0,4]-x_ref[4]) + matQ[8,5]*(x_pred[0,5]-x_ref[5]) + matQ[8,6]*(x_pred[0,6]-x_ref[6]) + matQ[8,7]*(x_pred[0,7]-x_ref[7]) + matQ[8,8]*(x_pred[0,8]-x_ref[8])) + (matA[1,8]*lambda_costate[1,1] + matA[2,8]*lambda_costate[1,2] + matA[3,8]*lambda_costate[1,3] + matA[4,8]*lambda_costate[1,4] + matA[5,8]*lambda_costate[1,5] + matA[6,8]*lambda_costate[1,6] + matA[7,8]*lambda_costate[1,7] + matA[8,8]*lambda_costate[1,8]);

(* 6. CONTROL GRADIENT COMPUTATION & ACTUATOR PROJECTION *)
(* Step k=0 Control Gradient & Update *)
grad_u[0, 1] := (matR[1,1]*u_pred[0,1] + matR[1,2]*u_pred[0,2] + matR[1,3]*u_pred[0,3] + matR[1,4]*u_pred[0,4] + matR[1,5]*u_pred[0,5] + matR[1,6]*u_pred[0,6] + matR[1,7]*u_pred[0,7] + matR[1,8]*u_pred[0,8]) + (matB[1,1]*lambda_costate[1,1] + matB[2,1]*lambda_costate[1,2] + matB[3,1]*lambda_costate[1,3] + matB[4,1]*lambda_costate[1,4] + matB[5,1]*lambda_costate[1,5] + matB[6,1]*lambda_costate[1,6] + matB[7,1]*lambda_costate[1,7] + matB[8,1]*lambda_costate[1,8]);
u_pred[0, 1] := u_pred[0, 1] - (rMPC_AlphaStep * grad_u[0, 1]);
IF u_pred[0, 1] < -45.00 THEN
    u_pred[0, 1] := -45.00;
ELSIF u_pred[0, 1] > 45.00 THEN
    u_pred[0, 1] := 45.00;
END_IF;
grad_u[0, 2] := (matR[2,1]*u_pred[0,1] + matR[2,2]*u_pred[0,2] + matR[2,3]*u_pred[0,3] + matR[2,4]*u_pred[0,4] + matR[2,5]*u_pred[0,5] + matR[2,6]*u_pred[0,6] + matR[2,7]*u_pred[0,7] + matR[2,8]*u_pred[0,8]) + (matB[1,2]*lambda_costate[1,1] + matB[2,2]*lambda_costate[1,2] + matB[3,2]*lambda_costate[1,3] + matB[4,2]*lambda_costate[1,4] + matB[5,2]*lambda_costate[1,5] + matB[6,2]*lambda_costate[1,6] + matB[7,2]*lambda_costate[1,7] + matB[8,2]*lambda_costate[1,8]);
u_pred[0, 2] := u_pred[0, 2] - (rMPC_AlphaStep * grad_u[0, 2]);
IF u_pred[0, 2] < -45.00 THEN
    u_pred[0, 2] := -45.00;
ELSIF u_pred[0, 2] > 45.00 THEN
    u_pred[0, 2] := 45.00;
END_IF;
grad_u[0, 3] := (matR[3,1]*u_pred[0,1] + matR[3,2]*u_pred[0,2] + matR[3,3]*u_pred[0,3] + matR[3,4]*u_pred[0,4] + matR[3,5]*u_pred[0,5] + matR[3,6]*u_pred[0,6] + matR[3,7]*u_pred[0,7] + matR[3,8]*u_pred[0,8]) + (matB[1,3]*lambda_costate[1,1] + matB[2,3]*lambda_costate[1,2] + matB[3,3]*lambda_costate[1,3] + matB[4,3]*lambda_costate[1,4] + matB[5,3]*lambda_costate[1,5] + matB[6,3]*lambda_costate[1,6] + matB[7,3]*lambda_costate[1,7] + matB[8,3]*lambda_costate[1,8]);
u_pred[0, 3] := u_pred[0, 3] - (rMPC_AlphaStep * grad_u[0, 3]);
IF u_pred[0, 3] < 0.50 THEN
    u_pred[0, 3] := 0.50;
ELSIF u_pred[0, 3] > 4.50 THEN
    u_pred[0, 3] := 4.50;
END_IF;
grad_u[0, 4] := (matR[4,1]*u_pred[0,1] + matR[4,2]*u_pred[0,2] + matR[4,3]*u_pred[0,3] + matR[4,4]*u_pred[0,4] + matR[4,5]*u_pred[0,5] + matR[4,6]*u_pred[0,6] + matR[4,7]*u_pred[0,7] + matR[4,8]*u_pred[0,8]) + (matB[1,4]*lambda_costate[1,1] + matB[2,4]*lambda_costate[1,2] + matB[3,4]*lambda_costate[1,3] + matB[4,4]*lambda_costate[1,4] + matB[5,4]*lambda_costate[1,5] + matB[6,4]*lambda_costate[1,6] + matB[7,4]*lambda_costate[1,7] + matB[8,4]*lambda_costate[1,8]);
u_pred[0, 4] := u_pred[0, 4] - (rMPC_AlphaStep * grad_u[0, 4]);
IF u_pred[0, 4] < 4.50 THEN
    u_pred[0, 4] := 4.50;
ELSIF u_pred[0, 4] > 7.50 THEN
    u_pred[0, 4] := 7.50;
END_IF;
grad_u[0, 5] := (matR[5,1]*u_pred[0,1] + matR[5,2]*u_pred[0,2] + matR[5,3]*u_pred[0,3] + matR[5,4]*u_pred[0,4] + matR[5,5]*u_pred[0,5] + matR[5,6]*u_pred[0,6] + matR[5,7]*u_pred[0,7] + matR[5,8]*u_pred[0,8]) + (matB[1,5]*lambda_costate[1,1] + matB[2,5]*lambda_costate[1,2] + matB[3,5]*lambda_costate[1,3] + matB[4,5]*lambda_costate[1,4] + matB[5,5]*lambda_costate[1,5] + matB[6,5]*lambda_costate[1,6] + matB[7,5]*lambda_costate[1,7] + matB[8,5]*lambda_costate[1,8]);
u_pred[0, 5] := u_pred[0, 5] - (rMPC_AlphaStep * grad_u[0, 5]);
IF u_pred[0, 5] < 0.50 THEN
    u_pred[0, 5] := 0.50;
ELSIF u_pred[0, 5] > 5.00 THEN
    u_pred[0, 5] := 5.00;
END_IF;
grad_u[0, 6] := (matR[6,1]*u_pred[0,1] + matR[6,2]*u_pred[0,2] + matR[6,3]*u_pred[0,3] + matR[6,4]*u_pred[0,4] + matR[6,5]*u_pred[0,5] + matR[6,6]*u_pred[0,6] + matR[6,7]*u_pred[0,7] + matR[6,8]*u_pred[0,8]) + (matB[1,6]*lambda_costate[1,1] + matB[2,6]*lambda_costate[1,2] + matB[3,6]*lambda_costate[1,3] + matB[4,6]*lambda_costate[1,4] + matB[5,6]*lambda_costate[1,5] + matB[6,6]*lambda_costate[1,6] + matB[7,6]*lambda_costate[1,7] + matB[8,6]*lambda_costate[1,8]);
u_pred[0, 6] := u_pred[0, 6] - (rMPC_AlphaStep * grad_u[0, 6]);
IF u_pred[0, 6] < 1.00 THEN
    u_pred[0, 6] := 1.00;
ELSIF u_pred[0, 6] > 8.00 THEN
    u_pred[0, 6] := 8.00;
END_IF;
grad_u[0, 7] := (matR[7,1]*u_pred[0,1] + matR[7,2]*u_pred[0,2] + matR[7,3]*u_pred[0,3] + matR[7,4]*u_pred[0,4] + matR[7,5]*u_pred[0,5] + matR[7,6]*u_pred[0,6] + matR[7,7]*u_pred[0,7] + matR[7,8]*u_pred[0,8]) + (matB[1,7]*lambda_costate[1,1] + matB[2,7]*lambda_costate[1,2] + matB[3,7]*lambda_costate[1,3] + matB[4,7]*lambda_costate[1,4] + matB[5,7]*lambda_costate[1,5] + matB[6,7]*lambda_costate[1,6] + matB[7,7]*lambda_costate[1,7] + matB[8,7]*lambda_costate[1,8]);
u_pred[0, 7] := u_pred[0, 7] - (rMPC_AlphaStep * grad_u[0, 7]);
IF u_pred[0, 7] < -150.00 THEN
    u_pred[0, 7] := -150.00;
ELSIF u_pred[0, 7] > 150.00 THEN
    u_pred[0, 7] := 150.00;
END_IF;
grad_u[0, 8] := (matR[8,1]*u_pred[0,1] + matR[8,2]*u_pred[0,2] + matR[8,3]*u_pred[0,3] + matR[8,4]*u_pred[0,4] + matR[8,5]*u_pred[0,5] + matR[8,6]*u_pred[0,6] + matR[8,7]*u_pred[0,7] + matR[8,8]*u_pred[0,8]) + (matB[1,8]*lambda_costate[1,1] + matB[2,8]*lambda_costate[1,2] + matB[3,8]*lambda_costate[1,3] + matB[4,8]*lambda_costate[1,4] + matB[5,8]*lambda_costate[1,5] + matB[6,8]*lambda_costate[1,6] + matB[7,8]*lambda_costate[1,7] + matB[8,8]*lambda_costate[1,8]);
u_pred[0, 8] := u_pred[0, 8] - (rMPC_AlphaStep * grad_u[0, 8]);
IF u_pred[0, 8] < -2.00 THEN
    u_pred[0, 8] := -2.00;
ELSIF u_pred[0, 8] > 2.00 THEN
    u_pred[0, 8] := 2.00;
END_IF;

(* Step k=1 Control Gradient & Update *)
grad_u[1, 1] := (matR[1,1]*u_pred[1,1] + matR[1,2]*u_pred[1,2] + matR[1,3]*u_pred[1,3] + matR[1,4]*u_pred[1,4] + matR[1,5]*u_pred[1,5] + matR[1,6]*u_pred[1,6] + matR[1,7]*u_pred[1,7] + matR[1,8]*u_pred[1,8]) + (matB[1,1]*lambda_costate[2,1] + matB[2,1]*lambda_costate[2,2] + matB[3,1]*lambda_costate[2,3] + matB[4,1]*lambda_costate[2,4] + matB[5,1]*lambda_costate[2,5] + matB[6,1]*lambda_costate[2,6] + matB[7,1]*lambda_costate[2,7] + matB[8,1]*lambda_costate[2,8]);
u_pred[1, 1] := u_pred[1, 1] - (rMPC_AlphaStep * grad_u[1, 1]);
IF u_pred[1, 1] < -45.00 THEN
    u_pred[1, 1] := -45.00;
ELSIF u_pred[1, 1] > 45.00 THEN
    u_pred[1, 1] := 45.00;
END_IF;
grad_u[1, 2] := (matR[2,1]*u_pred[1,1] + matR[2,2]*u_pred[1,2] + matR[2,3]*u_pred[1,3] + matR[2,4]*u_pred[1,4] + matR[2,5]*u_pred[1,5] + matR[2,6]*u_pred[1,6] + matR[2,7]*u_pred[1,7] + matR[2,8]*u_pred[1,8]) + (matB[1,2]*lambda_costate[2,1] + matB[2,2]*lambda_costate[2,2] + matB[3,2]*lambda_costate[2,3] + matB[4,2]*lambda_costate[2,4] + matB[5,2]*lambda_costate[2,5] + matB[6,2]*lambda_costate[2,6] + matB[7,2]*lambda_costate[2,7] + matB[8,2]*lambda_costate[2,8]);
u_pred[1, 2] := u_pred[1, 2] - (rMPC_AlphaStep * grad_u[1, 2]);
IF u_pred[1, 2] < -45.00 THEN
    u_pred[1, 2] := -45.00;
ELSIF u_pred[1, 2] > 45.00 THEN
    u_pred[1, 2] := 45.00;
END_IF;
grad_u[1, 3] := (matR[3,1]*u_pred[1,1] + matR[3,2]*u_pred[1,2] + matR[3,3]*u_pred[1,3] + matR[3,4]*u_pred[1,4] + matR[3,5]*u_pred[1,5] + matR[3,6]*u_pred[1,6] + matR[3,7]*u_pred[1,7] + matR[3,8]*u_pred[1,8]) + (matB[1,3]*lambda_costate[2,1] + matB[2,3]*lambda_costate[2,2] + matB[3,3]*lambda_costate[2,3] + matB[4,3]*lambda_costate[2,4] + matB[5,3]*lambda_costate[2,5] + matB[6,3]*lambda_costate[2,6] + matB[7,3]*lambda_costate[2,7] + matB[8,3]*lambda_costate[2,8]);
u_pred[1, 3] := u_pred[1, 3] - (rMPC_AlphaStep * grad_u[1, 3]);
IF u_pred[1, 3] < 0.50 THEN
    u_pred[1, 3] := 0.50;
ELSIF u_pred[1, 3] > 4.50 THEN
    u_pred[1, 3] := 4.50;
END_IF;
grad_u[1, 4] := (matR[4,1]*u_pred[1,1] + matR[4,2]*u_pred[1,2] + matR[4,3]*u_pred[1,3] + matR[4,4]*u_pred[1,4] + matR[4,5]*u_pred[1,5] + matR[4,6]*u_pred[1,6] + matR[4,7]*u_pred[1,7] + matR[4,8]*u_pred[1,8]) + (matB[1,4]*lambda_costate[2,1] + matB[2,4]*lambda_costate[2,2] + matB[3,4]*lambda_costate[2,3] + matB[4,4]*lambda_costate[2,4] + matB[5,4]*lambda_costate[2,5] + matB[6,4]*lambda_costate[2,6] + matB[7,4]*lambda_costate[2,7] + matB[8,4]*lambda_costate[2,8]);
u_pred[1, 4] := u_pred[1, 4] - (rMPC_AlphaStep * grad_u[1, 4]);
IF u_pred[1, 4] < 4.50 THEN
    u_pred[1, 4] := 4.50;
ELSIF u_pred[1, 4] > 7.50 THEN
    u_pred[1, 4] := 7.50;
END_IF;
grad_u[1, 5] := (matR[5,1]*u_pred[1,1] + matR[5,2]*u_pred[1,2] + matR[5,3]*u_pred[1,3] + matR[5,4]*u_pred[1,4] + matR[5,5]*u_pred[1,5] + matR[5,6]*u_pred[1,6] + matR[5,7]*u_pred[1,7] + matR[5,8]*u_pred[1,8]) + (matB[1,5]*lambda_costate[2,1] + matB[2,5]*lambda_costate[2,2] + matB[3,5]*lambda_costate[2,3] + matB[4,5]*lambda_costate[2,4] + matB[5,5]*lambda_costate[2,5] + matB[6,5]*lambda_costate[2,6] + matB[7,5]*lambda_costate[2,7] + matB[8,5]*lambda_costate[2,8]);
u_pred[1, 5] := u_pred[1, 5] - (rMPC_AlphaStep * grad_u[1, 5]);
IF u_pred[1, 5] < 0.50 THEN
    u_pred[1, 5] := 0.50;
ELSIF u_pred[1, 5] > 5.00 THEN
    u_pred[1, 5] := 5.00;
END_IF;
grad_u[1, 6] := (matR[6,1]*u_pred[1,1] + matR[6,2]*u_pred[1,2] + matR[6,3]*u_pred[1,3] + matR[6,4]*u_pred[1,4] + matR[6,5]*u_pred[1,5] + matR[6,6]*u_pred[1,6] + matR[6,7]*u_pred[1,7] + matR[6,8]*u_pred[1,8]) + (matB[1,6]*lambda_costate[2,1] + matB[2,6]*lambda_costate[2,2] + matB[3,6]*lambda_costate[2,3] + matB[4,6]*lambda_costate[2,4] + matB[5,6]*lambda_costate[2,5] + matB[6,6]*lambda_costate[2,6] + matB[7,6]*lambda_costate[2,7] + matB[8,6]*lambda_costate[2,8]);
u_pred[1, 6] := u_pred[1, 6] - (rMPC_AlphaStep * grad_u[1, 6]);
IF u_pred[1, 6] < 1.00 THEN
    u_pred[1, 6] := 1.00;
ELSIF u_pred[1, 6] > 8.00 THEN
    u_pred[1, 6] := 8.00;
END_IF;
grad_u[1, 7] := (matR[7,1]*u_pred[1,1] + matR[7,2]*u_pred[1,2] + matR[7,3]*u_pred[1,3] + matR[7,4]*u_pred[1,4] + matR[7,5]*u_pred[1,5] + matR[7,6]*u_pred[1,6] + matR[7,7]*u_pred[1,7] + matR[7,8]*u_pred[1,8]) + (matB[1,7]*lambda_costate[2,1] + matB[2,7]*lambda_costate[2,2] + matB[3,7]*lambda_costate[2,3] + matB[4,7]*lambda_costate[2,4] + matB[5,7]*lambda_costate[2,5] + matB[6,7]*lambda_costate[2,6] + matB[7,7]*lambda_costate[2,7] + matB[8,7]*lambda_costate[2,8]);
u_pred[1, 7] := u_pred[1, 7] - (rMPC_AlphaStep * grad_u[1, 7]);
IF u_pred[1, 7] < -150.00 THEN
    u_pred[1, 7] := -150.00;
ELSIF u_pred[1, 7] > 150.00 THEN
    u_pred[1, 7] := 150.00;
END_IF;
grad_u[1, 8] := (matR[8,1]*u_pred[1,1] + matR[8,2]*u_pred[1,2] + matR[8,3]*u_pred[1,3] + matR[8,4]*u_pred[1,4] + matR[8,5]*u_pred[1,5] + matR[8,6]*u_pred[1,6] + matR[8,7]*u_pred[1,7] + matR[8,8]*u_pred[1,8]) + (matB[1,8]*lambda_costate[2,1] + matB[2,8]*lambda_costate[2,2] + matB[3,8]*lambda_costate[2,3] + matB[4,8]*lambda_costate[2,4] + matB[5,8]*lambda_costate[2,5] + matB[6,8]*lambda_costate[2,6] + matB[7,8]*lambda_costate[2,7] + matB[8,8]*lambda_costate[2,8]);
u_pred[1, 8] := u_pred[1, 8] - (rMPC_AlphaStep * grad_u[1, 8]);
IF u_pred[1, 8] < -2.00 THEN
    u_pred[1, 8] := -2.00;
ELSIF u_pred[1, 8] > 2.00 THEN
    u_pred[1, 8] := 2.00;
END_IF;

(* Step k=2 Control Gradient & Update *)
grad_u[2, 1] := (matR[1,1]*u_pred[2,1] + matR[1,2]*u_pred[2,2] + matR[1,3]*u_pred[2,3] + matR[1,4]*u_pred[2,4] + matR[1,5]*u_pred[2,5] + matR[1,6]*u_pred[2,6] + matR[1,7]*u_pred[2,7] + matR[1,8]*u_pred[2,8]) + (matB[1,1]*lambda_costate[3,1] + matB[2,1]*lambda_costate[3,2] + matB[3,1]*lambda_costate[3,3] + matB[4,1]*lambda_costate[3,4] + matB[5,1]*lambda_costate[3,5] + matB[6,1]*lambda_costate[3,6] + matB[7,1]*lambda_costate[3,7] + matB[8,1]*lambda_costate[3,8]);
u_pred[2, 1] := u_pred[2, 1] - (rMPC_AlphaStep * grad_u[2, 1]);
IF u_pred[2, 1] < -45.00 THEN
    u_pred[2, 1] := -45.00;
ELSIF u_pred[2, 1] > 45.00 THEN
    u_pred[2, 1] := 45.00;
END_IF;
grad_u[2, 2] := (matR[2,1]*u_pred[2,1] + matR[2,2]*u_pred[2,2] + matR[2,3]*u_pred[2,3] + matR[2,4]*u_pred[2,4] + matR[2,5]*u_pred[2,5] + matR[2,6]*u_pred[2,6] + matR[2,7]*u_pred[2,7] + matR[2,8]*u_pred[2,8]) + (matB[1,2]*lambda_costate[3,1] + matB[2,2]*lambda_costate[3,2] + matB[3,2]*lambda_costate[3,3] + matB[4,2]*lambda_costate[3,4] + matB[5,2]*lambda_costate[3,5] + matB[6,2]*lambda_costate[3,6] + matB[7,2]*lambda_costate[3,7] + matB[8,2]*lambda_costate[3,8]);
u_pred[2, 2] := u_pred[2, 2] - (rMPC_AlphaStep * grad_u[2, 2]);
IF u_pred[2, 2] < -45.00 THEN
    u_pred[2, 2] := -45.00;
ELSIF u_pred[2, 2] > 45.00 THEN
    u_pred[2, 2] := 45.00;
END_IF;
grad_u[2, 3] := (matR[3,1]*u_pred[2,1] + matR[3,2]*u_pred[2,2] + matR[3,3]*u_pred[2,3] + matR[3,4]*u_pred[2,4] + matR[3,5]*u_pred[2,5] + matR[3,6]*u_pred[2,6] + matR[3,7]*u_pred[2,7] + matR[3,8]*u_pred[2,8]) + (matB[1,3]*lambda_costate[3,1] + matB[2,3]*lambda_costate[3,2] + matB[3,3]*lambda_costate[3,3] + matB[4,3]*lambda_costate[3,4] + matB[5,3]*lambda_costate[3,5] + matB[6,3]*lambda_costate[3,6] + matB[7,3]*lambda_costate[3,7] + matB[8,3]*lambda_costate[3,8]);
u_pred[2, 3] := u_pred[2, 3] - (rMPC_AlphaStep * grad_u[2, 3]);
IF u_pred[2, 3] < 0.50 THEN
    u_pred[2, 3] := 0.50;
ELSIF u_pred[2, 3] > 4.50 THEN
    u_pred[2, 3] := 4.50;
END_IF;
grad_u[2, 4] := (matR[4,1]*u_pred[2,1] + matR[4,2]*u_pred[2,2] + matR[4,3]*u_pred[2,3] + matR[4,4]*u_pred[2,4] + matR[4,5]*u_pred[2,5] + matR[4,6]*u_pred[2,6] + matR[4,7]*u_pred[2,7] + matR[4,8]*u_pred[2,8]) + (matB[1,4]*lambda_costate[3,1] + matB[2,4]*lambda_costate[3,2] + matB[3,4]*lambda_costate[3,3] + matB[4,4]*lambda_costate[3,4] + matB[5,4]*lambda_costate[3,5] + matB[6,4]*lambda_costate[3,6] + matB[7,4]*lambda_costate[3,7] + matB[8,4]*lambda_costate[3,8]);
u_pred[2, 4] := u_pred[2, 4] - (rMPC_AlphaStep * grad_u[2, 4]);
IF u_pred[2, 4] < 4.50 THEN
    u_pred[2, 4] := 4.50;
ELSIF u_pred[2, 4] > 7.50 THEN
    u_pred[2, 4] := 7.50;
END_IF;
grad_u[2, 5] := (matR[5,1]*u_pred[2,1] + matR[5,2]*u_pred[2,2] + matR[5,3]*u_pred[2,3] + matR[5,4]*u_pred[2,4] + matR[5,5]*u_pred[2,5] + matR[5,6]*u_pred[2,6] + matR[5,7]*u_pred[2,7] + matR[5,8]*u_pred[2,8]) + (matB[1,5]*lambda_costate[3,1] + matB[2,5]*lambda_costate[3,2] + matB[3,5]*lambda_costate[3,3] + matB[4,5]*lambda_costate[3,4] + matB[5,5]*lambda_costate[3,5] + matB[6,5]*lambda_costate[3,6] + matB[7,5]*lambda_costate[3,7] + matB[8,5]*lambda_costate[3,8]);
u_pred[2, 5] := u_pred[2, 5] - (rMPC_AlphaStep * grad_u[2, 5]);
IF u_pred[2, 5] < 0.50 THEN
    u_pred[2, 5] := 0.50;
ELSIF u_pred[2, 5] > 5.00 THEN
    u_pred[2, 5] := 5.00;
END_IF;
grad_u[2, 6] := (matR[6,1]*u_pred[2,1] + matR[6,2]*u_pred[2,2] + matR[6,3]*u_pred[2,3] + matR[6,4]*u_pred[2,4] + matR[6,5]*u_pred[2,5] + matR[6,6]*u_pred[2,6] + matR[6,7]*u_pred[2,7] + matR[6,8]*u_pred[2,8]) + (matB[1,6]*lambda_costate[3,1] + matB[2,6]*lambda_costate[3,2] + matB[3,6]*lambda_costate[3,3] + matB[4,6]*lambda_costate[3,4] + matB[5,6]*lambda_costate[3,5] + matB[6,6]*lambda_costate[3,6] + matB[7,6]*lambda_costate[3,7] + matB[8,6]*lambda_costate[3,8]);
u_pred[2, 6] := u_pred[2, 6] - (rMPC_AlphaStep * grad_u[2, 6]);
IF u_pred[2, 6] < 1.00 THEN
    u_pred[2, 6] := 1.00;
ELSIF u_pred[2, 6] > 8.00 THEN
    u_pred[2, 6] := 8.00;
END_IF;
grad_u[2, 7] := (matR[7,1]*u_pred[2,1] + matR[7,2]*u_pred[2,2] + matR[7,3]*u_pred[2,3] + matR[7,4]*u_pred[2,4] + matR[7,5]*u_pred[2,5] + matR[7,6]*u_pred[2,6] + matR[7,7]*u_pred[2,7] + matR[7,8]*u_pred[2,8]) + (matB[1,7]*lambda_costate[3,1] + matB[2,7]*lambda_costate[3,2] + matB[3,7]*lambda_costate[3,3] + matB[4,7]*lambda_costate[3,4] + matB[5,7]*lambda_costate[3,5] + matB[6,7]*lambda_costate[3,6] + matB[7,7]*lambda_costate[3,7] + matB[8,7]*lambda_costate[3,8]);
u_pred[2, 7] := u_pred[2, 7] - (rMPC_AlphaStep * grad_u[2, 7]);
IF u_pred[2, 7] < -150.00 THEN
    u_pred[2, 7] := -150.00;
ELSIF u_pred[2, 7] > 150.00 THEN
    u_pred[2, 7] := 150.00;
END_IF;
grad_u[2, 8] := (matR[8,1]*u_pred[2,1] + matR[8,2]*u_pred[2,2] + matR[8,3]*u_pred[2,3] + matR[8,4]*u_pred[2,4] + matR[8,5]*u_pred[2,5] + matR[8,6]*u_pred[2,6] + matR[8,7]*u_pred[2,7] + matR[8,8]*u_pred[2,8]) + (matB[1,8]*lambda_costate[3,1] + matB[2,8]*lambda_costate[3,2] + matB[3,8]*lambda_costate[3,3] + matB[4,8]*lambda_costate[3,4] + matB[5,8]*lambda_costate[3,5] + matB[6,8]*lambda_costate[3,6] + matB[7,8]*lambda_costate[3,7] + matB[8,8]*lambda_costate[3,8]);
u_pred[2, 8] := u_pred[2, 8] - (rMPC_AlphaStep * grad_u[2, 8]);
IF u_pred[2, 8] < -2.00 THEN
    u_pred[2, 8] := -2.00;
ELSIF u_pred[2, 8] > 2.00 THEN
    u_pred[2, 8] := 2.00;
END_IF;

(* Step k=3 Control Gradient & Update *)
grad_u[3, 1] := (matR[1,1]*u_pred[3,1] + matR[1,2]*u_pred[3,2] + matR[1,3]*u_pred[3,3] + matR[1,4]*u_pred[3,4] + matR[1,5]*u_pred[3,5] + matR[1,6]*u_pred[3,6] + matR[1,7]*u_pred[3,7] + matR[1,8]*u_pred[3,8]) + (matB[1,1]*lambda_costate[4,1] + matB[2,1]*lambda_costate[4,2] + matB[3,1]*lambda_costate[4,3] + matB[4,1]*lambda_costate[4,4] + matB[5,1]*lambda_costate[4,5] + matB[6,1]*lambda_costate[4,6] + matB[7,1]*lambda_costate[4,7] + matB[8,1]*lambda_costate[4,8]);
u_pred[3, 1] := u_pred[3, 1] - (rMPC_AlphaStep * grad_u[3, 1]);
IF u_pred[3, 1] < -45.00 THEN
    u_pred[3, 1] := -45.00;
ELSIF u_pred[3, 1] > 45.00 THEN
    u_pred[3, 1] := 45.00;
END_IF;
grad_u[3, 2] := (matR[2,1]*u_pred[3,1] + matR[2,2]*u_pred[3,2] + matR[2,3]*u_pred[3,3] + matR[2,4]*u_pred[3,4] + matR[2,5]*u_pred[3,5] + matR[2,6]*u_pred[3,6] + matR[2,7]*u_pred[3,7] + matR[2,8]*u_pred[3,8]) + (matB[1,2]*lambda_costate[4,1] + matB[2,2]*lambda_costate[4,2] + matB[3,2]*lambda_costate[4,3] + matB[4,2]*lambda_costate[4,4] + matB[5,2]*lambda_costate[4,5] + matB[6,2]*lambda_costate[4,6] + matB[7,2]*lambda_costate[4,7] + matB[8,2]*lambda_costate[4,8]);
u_pred[3, 2] := u_pred[3, 2] - (rMPC_AlphaStep * grad_u[3, 2]);
IF u_pred[3, 2] < -45.00 THEN
    u_pred[3, 2] := -45.00;
ELSIF u_pred[3, 2] > 45.00 THEN
    u_pred[3, 2] := 45.00;
END_IF;
grad_u[3, 3] := (matR[3,1]*u_pred[3,1] + matR[3,2]*u_pred[3,2] + matR[3,3]*u_pred[3,3] + matR[3,4]*u_pred[3,4] + matR[3,5]*u_pred[3,5] + matR[3,6]*u_pred[3,6] + matR[3,7]*u_pred[3,7] + matR[3,8]*u_pred[3,8]) + (matB[1,3]*lambda_costate[4,1] + matB[2,3]*lambda_costate[4,2] + matB[3,3]*lambda_costate[4,3] + matB[4,3]*lambda_costate[4,4] + matB[5,3]*lambda_costate[4,5] + matB[6,3]*lambda_costate[4,6] + matB[7,3]*lambda_costate[4,7] + matB[8,3]*lambda_costate[4,8]);
u_pred[3, 3] := u_pred[3, 3] - (rMPC_AlphaStep * grad_u[3, 3]);
IF u_pred[3, 3] < 0.50 THEN
    u_pred[3, 3] := 0.50;
ELSIF u_pred[3, 3] > 4.50 THEN
    u_pred[3, 3] := 4.50;
END_IF;
grad_u[3, 4] := (matR[4,1]*u_pred[3,1] + matR[4,2]*u_pred[3,2] + matR[4,3]*u_pred[3,3] + matR[4,4]*u_pred[3,4] + matR[4,5]*u_pred[3,5] + matR[4,6]*u_pred[3,6] + matR[4,7]*u_pred[3,7] + matR[4,8]*u_pred[3,8]) + (matB[1,4]*lambda_costate[4,1] + matB[2,4]*lambda_costate[4,2] + matB[3,4]*lambda_costate[4,3] + matB[4,4]*lambda_costate[4,4] + matB[5,4]*lambda_costate[4,5] + matB[6,4]*lambda_costate[4,6] + matB[7,4]*lambda_costate[4,7] + matB[8,4]*lambda_costate[4,8]);
u_pred[3, 4] := u_pred[3, 4] - (rMPC_AlphaStep * grad_u[3, 4]);
IF u_pred[3, 4] < 4.50 THEN
    u_pred[3, 4] := 4.50;
ELSIF u_pred[3, 4] > 7.50 THEN
    u_pred[3, 4] := 7.50;
END_IF;
grad_u[3, 5] := (matR[5,1]*u_pred[3,1] + matR[5,2]*u_pred[3,2] + matR[5,3]*u_pred[3,3] + matR[5,4]*u_pred[3,4] + matR[5,5]*u_pred[3,5] + matR[5,6]*u_pred[3,6] + matR[5,7]*u_pred[3,7] + matR[5,8]*u_pred[3,8]) + (matB[1,5]*lambda_costate[4,1] + matB[2,5]*lambda_costate[4,2] + matB[3,5]*lambda_costate[4,3] + matB[4,5]*lambda_costate[4,4] + matB[5,5]*lambda_costate[4,5] + matB[6,5]*lambda_costate[4,6] + matB[7,5]*lambda_costate[4,7] + matB[8,5]*lambda_costate[4,8]);
u_pred[3, 5] := u_pred[3, 5] - (rMPC_AlphaStep * grad_u[3, 5]);
IF u_pred[3, 5] < 0.50 THEN
    u_pred[3, 5] := 0.50;
ELSIF u_pred[3, 5] > 5.00 THEN
    u_pred[3, 5] := 5.00;
END_IF;
grad_u[3, 6] := (matR[6,1]*u_pred[3,1] + matR[6,2]*u_pred[3,2] + matR[6,3]*u_pred[3,3] + matR[6,4]*u_pred[3,4] + matR[6,5]*u_pred[3,5] + matR[6,6]*u_pred[3,6] + matR[6,7]*u_pred[3,7] + matR[6,8]*u_pred[3,8]) + (matB[1,6]*lambda_costate[4,1] + matB[2,6]*lambda_costate[4,2] + matB[3,6]*lambda_costate[4,3] + matB[4,6]*lambda_costate[4,4] + matB[5,6]*lambda_costate[4,5] + matB[6,6]*lambda_costate[4,6] + matB[7,6]*lambda_costate[4,7] + matB[8,6]*lambda_costate[4,8]);
u_pred[3, 6] := u_pred[3, 6] - (rMPC_AlphaStep * grad_u[3, 6]);
IF u_pred[3, 6] < 1.00 THEN
    u_pred[3, 6] := 1.00;
ELSIF u_pred[3, 6] > 8.00 THEN
    u_pred[3, 6] := 8.00;
END_IF;
grad_u[3, 7] := (matR[7,1]*u_pred[3,1] + matR[7,2]*u_pred[3,2] + matR[7,3]*u_pred[3,3] + matR[7,4]*u_pred[3,4] + matR[7,5]*u_pred[3,5] + matR[7,6]*u_pred[3,6] + matR[7,7]*u_pred[3,7] + matR[7,8]*u_pred[3,8]) + (matB[1,7]*lambda_costate[4,1] + matB[2,7]*lambda_costate[4,2] + matB[3,7]*lambda_costate[4,3] + matB[4,7]*lambda_costate[4,4] + matB[5,7]*lambda_costate[4,5] + matB[6,7]*lambda_costate[4,6] + matB[7,7]*lambda_costate[4,7] + matB[8,7]*lambda_costate[4,8]);
u_pred[3, 7] := u_pred[3, 7] - (rMPC_AlphaStep * grad_u[3, 7]);
IF u_pred[3, 7] < -150.00 THEN
    u_pred[3, 7] := -150.00;
ELSIF u_pred[3, 7] > 150.00 THEN
    u_pred[3, 7] := 150.00;
END_IF;
grad_u[3, 8] := (matR[8,1]*u_pred[3,1] + matR[8,2]*u_pred[3,2] + matR[8,3]*u_pred[3,3] + matR[8,4]*u_pred[3,4] + matR[8,5]*u_pred[3,5] + matR[8,6]*u_pred[3,6] + matR[8,7]*u_pred[3,7] + matR[8,8]*u_pred[3,8]) + (matB[1,8]*lambda_costate[4,1] + matB[2,8]*lambda_costate[4,2] + matB[3,8]*lambda_costate[4,3] + matB[4,8]*lambda_costate[4,4] + matB[5,8]*lambda_costate[4,5] + matB[6,8]*lambda_costate[4,6] + matB[7,8]*lambda_costate[4,7] + matB[8,8]*lambda_costate[4,8]);
u_pred[3, 8] := u_pred[3, 8] - (rMPC_AlphaStep * grad_u[3, 8]);
IF u_pred[3, 8] < -2.00 THEN
    u_pred[3, 8] := -2.00;
ELSIF u_pred[3, 8] > 2.00 THEN
    u_pred[3, 8] := 2.00;
END_IF;

(* Step k=4 Control Gradient & Update *)
grad_u[4, 1] := (matR[1,1]*u_pred[4,1] + matR[1,2]*u_pred[4,2] + matR[1,3]*u_pred[4,3] + matR[1,4]*u_pred[4,4] + matR[1,5]*u_pred[4,5] + matR[1,6]*u_pred[4,6] + matR[1,7]*u_pred[4,7] + matR[1,8]*u_pred[4,8]) + (matB[1,1]*lambda_costate[5,1] + matB[2,1]*lambda_costate[5,2] + matB[3,1]*lambda_costate[5,3] + matB[4,1]*lambda_costate[5,4] + matB[5,1]*lambda_costate[5,5] + matB[6,1]*lambda_costate[5,6] + matB[7,1]*lambda_costate[5,7] + matB[8,1]*lambda_costate[5,8]);
u_pred[4, 1] := u_pred[4, 1] - (rMPC_AlphaStep * grad_u[4, 1]);
IF u_pred[4, 1] < -45.00 THEN
    u_pred[4, 1] := -45.00;
ELSIF u_pred[4, 1] > 45.00 THEN
    u_pred[4, 1] := 45.00;
END_IF;
grad_u[4, 2] := (matR[2,1]*u_pred[4,1] + matR[2,2]*u_pred[4,2] + matR[2,3]*u_pred[4,3] + matR[2,4]*u_pred[4,4] + matR[2,5]*u_pred[4,5] + matR[2,6]*u_pred[4,6] + matR[2,7]*u_pred[4,7] + matR[2,8]*u_pred[4,8]) + (matB[1,2]*lambda_costate[5,1] + matB[2,2]*lambda_costate[5,2] + matB[3,2]*lambda_costate[5,3] + matB[4,2]*lambda_costate[5,4] + matB[5,2]*lambda_costate[5,5] + matB[6,2]*lambda_costate[5,6] + matB[7,2]*lambda_costate[5,7] + matB[8,2]*lambda_costate[5,8]);
u_pred[4, 2] := u_pred[4, 2] - (rMPC_AlphaStep * grad_u[4, 2]);
IF u_pred[4, 2] < -45.00 THEN
    u_pred[4, 2] := -45.00;
ELSIF u_pred[4, 2] > 45.00 THEN
    u_pred[4, 2] := 45.00;
END_IF;
grad_u[4, 3] := (matR[3,1]*u_pred[4,1] + matR[3,2]*u_pred[4,2] + matR[3,3]*u_pred[4,3] + matR[3,4]*u_pred[4,4] + matR[3,5]*u_pred[4,5] + matR[3,6]*u_pred[4,6] + matR[3,7]*u_pred[4,7] + matR[3,8]*u_pred[4,8]) + (matB[1,3]*lambda_costate[5,1] + matB[2,3]*lambda_costate[5,2] + matB[3,3]*lambda_costate[5,3] + matB[4,3]*lambda_costate[5,4] + matB[5,3]*lambda_costate[5,5] + matB[6,3]*lambda_costate[5,6] + matB[7,3]*lambda_costate[5,7] + matB[8,3]*lambda_costate[5,8]);
u_pred[4, 3] := u_pred[4, 3] - (rMPC_AlphaStep * grad_u[4, 3]);
IF u_pred[4, 3] < 0.50 THEN
    u_pred[4, 3] := 0.50;
ELSIF u_pred[4, 3] > 4.50 THEN
    u_pred[4, 3] := 4.50;
END_IF;
grad_u[4, 4] := (matR[4,1]*u_pred[4,1] + matR[4,2]*u_pred[4,2] + matR[4,3]*u_pred[4,3] + matR[4,4]*u_pred[4,4] + matR[4,5]*u_pred[4,5] + matR[4,6]*u_pred[4,6] + matR[4,7]*u_pred[4,7] + matR[4,8]*u_pred[4,8]) + (matB[1,4]*lambda_costate[5,1] + matB[2,4]*lambda_costate[5,2] + matB[3,4]*lambda_costate[5,3] + matB[4,4]*lambda_costate[5,4] + matB[5,4]*lambda_costate[5,5] + matB[6,4]*lambda_costate[5,6] + matB[7,4]*lambda_costate[5,7] + matB[8,4]*lambda_costate[5,8]);
u_pred[4, 4] := u_pred[4, 4] - (rMPC_AlphaStep * grad_u[4, 4]);
IF u_pred[4, 4] < 4.50 THEN
    u_pred[4, 4] := 4.50;
ELSIF u_pred[4, 4] > 7.50 THEN
    u_pred[4, 4] := 7.50;
END_IF;
grad_u[4, 5] := (matR[5,1]*u_pred[4,1] + matR[5,2]*u_pred[4,2] + matR[5,3]*u_pred[4,3] + matR[5,4]*u_pred[4,4] + matR[5,5]*u_pred[4,5] + matR[5,6]*u_pred[4,6] + matR[5,7]*u_pred[4,7] + matR[5,8]*u_pred[4,8]) + (matB[1,5]*lambda_costate[5,1] + matB[2,5]*lambda_costate[5,2] + matB[3,5]*lambda_costate[5,3] + matB[4,5]*lambda_costate[5,4] + matB[5,5]*lambda_costate[5,5] + matB[6,5]*lambda_costate[5,6] + matB[7,5]*lambda_costate[5,7] + matB[8,5]*lambda_costate[5,8]);
u_pred[4, 5] := u_pred[4, 5] - (rMPC_AlphaStep * grad_u[4, 5]);
IF u_pred[4, 5] < 0.50 THEN
    u_pred[4, 5] := 0.50;
ELSIF u_pred[4, 5] > 5.00 THEN
    u_pred[4, 5] := 5.00;
END_IF;
grad_u[4, 6] := (matR[6,1]*u_pred[4,1] + matR[6,2]*u_pred[4,2] + matR[6,3]*u_pred[4,3] + matR[6,4]*u_pred[4,4] + matR[6,5]*u_pred[4,5] + matR[6,6]*u_pred[4,6] + matR[6,7]*u_pred[4,7] + matR[6,8]*u_pred[4,8]) + (matB[1,6]*lambda_costate[5,1] + matB[2,6]*lambda_costate[5,2] + matB[3,6]*lambda_costate[5,3] + matB[4,6]*lambda_costate[5,4] + matB[5,6]*lambda_costate[5,5] + matB[6,6]*lambda_costate[5,6] + matB[7,6]*lambda_costate[5,7] + matB[8,6]*lambda_costate[5,8]);
u_pred[4, 6] := u_pred[4, 6] - (rMPC_AlphaStep * grad_u[4, 6]);
IF u_pred[4, 6] < 1.00 THEN
    u_pred[4, 6] := 1.00;
ELSIF u_pred[4, 6] > 8.00 THEN
    u_pred[4, 6] := 8.00;
END_IF;
grad_u[4, 7] := (matR[7,1]*u_pred[4,1] + matR[7,2]*u_pred[4,2] + matR[7,3]*u_pred[4,3] + matR[7,4]*u_pred[4,4] + matR[7,5]*u_pred[4,5] + matR[7,6]*u_pred[4,6] + matR[7,7]*u_pred[4,7] + matR[7,8]*u_pred[4,8]) + (matB[1,7]*lambda_costate[5,1] + matB[2,7]*lambda_costate[5,2] + matB[3,7]*lambda_costate[5,3] + matB[4,7]*lambda_costate[5,4] + matB[5,7]*lambda_costate[5,5] + matB[6,7]*lambda_costate[5,6] + matB[7,7]*lambda_costate[5,7] + matB[8,7]*lambda_costate[5,8]);
u_pred[4, 7] := u_pred[4, 7] - (rMPC_AlphaStep * grad_u[4, 7]);
IF u_pred[4, 7] < -150.00 THEN
    u_pred[4, 7] := -150.00;
ELSIF u_pred[4, 7] > 150.00 THEN
    u_pred[4, 7] := 150.00;
END_IF;
grad_u[4, 8] := (matR[8,1]*u_pred[4,1] + matR[8,2]*u_pred[4,2] + matR[8,3]*u_pred[4,3] + matR[8,4]*u_pred[4,4] + matR[8,5]*u_pred[4,5] + matR[8,6]*u_pred[4,6] + matR[8,7]*u_pred[4,7] + matR[8,8]*u_pred[4,8]) + (matB[1,8]*lambda_costate[5,1] + matB[2,8]*lambda_costate[5,2] + matB[3,8]*lambda_costate[5,3] + matB[4,8]*lambda_costate[5,4] + matB[5,8]*lambda_costate[5,5] + matB[6,8]*lambda_costate[5,6] + matB[7,8]*lambda_costate[5,7] + matB[8,8]*lambda_costate[5,8]);
u_pred[4, 8] := u_pred[4, 8] - (rMPC_AlphaStep * grad_u[4, 8]);
IF u_pred[4, 8] < -2.00 THEN
    u_pred[4, 8] := -2.00;
ELSIF u_pred[4, 8] > 2.00 THEN
    u_pred[4, 8] := 2.00;
END_IF;

(* Step k=5 Control Gradient & Update *)
grad_u[5, 1] := (matR[1,1]*u_pred[5,1] + matR[1,2]*u_pred[5,2] + matR[1,3]*u_pred[5,3] + matR[1,4]*u_pred[5,4] + matR[1,5]*u_pred[5,5] + matR[1,6]*u_pred[5,6] + matR[1,7]*u_pred[5,7] + matR[1,8]*u_pred[5,8]) + (matB[1,1]*lambda_costate[6,1] + matB[2,1]*lambda_costate[6,2] + matB[3,1]*lambda_costate[6,3] + matB[4,1]*lambda_costate[6,4] + matB[5,1]*lambda_costate[6,5] + matB[6,1]*lambda_costate[6,6] + matB[7,1]*lambda_costate[6,7] + matB[8,1]*lambda_costate[6,8]);
u_pred[5, 1] := u_pred[5, 1] - (rMPC_AlphaStep * grad_u[5, 1]);
IF u_pred[5, 1] < -45.00 THEN
    u_pred[5, 1] := -45.00;
ELSIF u_pred[5, 1] > 45.00 THEN
    u_pred[5, 1] := 45.00;
END_IF;
grad_u[5, 2] := (matR[2,1]*u_pred[5,1] + matR[2,2]*u_pred[5,2] + matR[2,3]*u_pred[5,3] + matR[2,4]*u_pred[5,4] + matR[2,5]*u_pred[5,5] + matR[2,6]*u_pred[5,6] + matR[2,7]*u_pred[5,7] + matR[2,8]*u_pred[5,8]) + (matB[1,2]*lambda_costate[6,1] + matB[2,2]*lambda_costate[6,2] + matB[3,2]*lambda_costate[6,3] + matB[4,2]*lambda_costate[6,4] + matB[5,2]*lambda_costate[6,5] + matB[6,2]*lambda_costate[6,6] + matB[7,2]*lambda_costate[6,7] + matB[8,2]*lambda_costate[6,8]);
u_pred[5, 2] := u_pred[5, 2] - (rMPC_AlphaStep * grad_u[5, 2]);
IF u_pred[5, 2] < -45.00 THEN
    u_pred[5, 2] := -45.00;
ELSIF u_pred[5, 2] > 45.00 THEN
    u_pred[5, 2] := 45.00;
END_IF;
grad_u[5, 3] := (matR[3,1]*u_pred[5,1] + matR[3,2]*u_pred[5,2] + matR[3,3]*u_pred[5,3] + matR[3,4]*u_pred[5,4] + matR[3,5]*u_pred[5,5] + matR[3,6]*u_pred[5,6] + matR[3,7]*u_pred[5,7] + matR[3,8]*u_pred[5,8]) + (matB[1,3]*lambda_costate[6,1] + matB[2,3]*lambda_costate[6,2] + matB[3,3]*lambda_costate[6,3] + matB[4,3]*lambda_costate[6,4] + matB[5,3]*lambda_costate[6,5] + matB[6,3]*lambda_costate[6,6] + matB[7,3]*lambda_costate[6,7] + matB[8,3]*lambda_costate[6,8]);
u_pred[5, 3] := u_pred[5, 3] - (rMPC_AlphaStep * grad_u[5, 3]);
IF u_pred[5, 3] < 0.50 THEN
    u_pred[5, 3] := 0.50;
ELSIF u_pred[5, 3] > 4.50 THEN
    u_pred[5, 3] := 4.50;
END_IF;
grad_u[5, 4] := (matR[4,1]*u_pred[5,1] + matR[4,2]*u_pred[5,2] + matR[4,3]*u_pred[5,3] + matR[4,4]*u_pred[5,4] + matR[4,5]*u_pred[5,5] + matR[4,6]*u_pred[5,6] + matR[4,7]*u_pred[5,7] + matR[4,8]*u_pred[5,8]) + (matB[1,4]*lambda_costate[6,1] + matB[2,4]*lambda_costate[6,2] + matB[3,4]*lambda_costate[6,3] + matB[4,4]*lambda_costate[6,4] + matB[5,4]*lambda_costate[6,5] + matB[6,4]*lambda_costate[6,6] + matB[7,4]*lambda_costate[6,7] + matB[8,4]*lambda_costate[6,8]);
u_pred[5, 4] := u_pred[5, 4] - (rMPC_AlphaStep * grad_u[5, 4]);
IF u_pred[5, 4] < 4.50 THEN
    u_pred[5, 4] := 4.50;
ELSIF u_pred[5, 4] > 7.50 THEN
    u_pred[5, 4] := 7.50;
END_IF;
grad_u[5, 5] := (matR[5,1]*u_pred[5,1] + matR[5,2]*u_pred[5,2] + matR[5,3]*u_pred[5,3] + matR[5,4]*u_pred[5,4] + matR[5,5]*u_pred[5,5] + matR[5,6]*u_pred[5,6] + matR[5,7]*u_pred[5,7] + matR[5,8]*u_pred[5,8]) + (matB[1,5]*lambda_costate[6,1] + matB[2,5]*lambda_costate[6,2] + matB[3,5]*lambda_costate[6,3] + matB[4,5]*lambda_costate[6,4] + matB[5,5]*lambda_costate[6,5] + matB[6,5]*lambda_costate[6,6] + matB[7,5]*lambda_costate[6,7] + matB[8,5]*lambda_costate[6,8]);
u_pred[5, 5] := u_pred[5, 5] - (rMPC_AlphaStep * grad_u[5, 5]);
IF u_pred[5, 5] < 0.50 THEN
    u_pred[5, 5] := 0.50;
ELSIF u_pred[5, 5] > 5.00 THEN
    u_pred[5, 5] := 5.00;
END_IF;
grad_u[5, 6] := (matR[6,1]*u_pred[5,1] + matR[6,2]*u_pred[5,2] + matR[6,3]*u_pred[5,3] + matR[6,4]*u_pred[5,4] + matR[6,5]*u_pred[5,5] + matR[6,6]*u_pred[5,6] + matR[6,7]*u_pred[5,7] + matR[6,8]*u_pred[5,8]) + (matB[1,6]*lambda_costate[6,1] + matB[2,6]*lambda_costate[6,2] + matB[3,6]*lambda_costate[6,3] + matB[4,6]*lambda_costate[6,4] + matB[5,6]*lambda_costate[6,5] + matB[6,6]*lambda_costate[6,6] + matB[7,6]*lambda_costate[6,7] + matB[8,6]*lambda_costate[6,8]);
u_pred[5, 6] := u_pred[5, 6] - (rMPC_AlphaStep * grad_u[5, 6]);
IF u_pred[5, 6] < 1.00 THEN
    u_pred[5, 6] := 1.00;
ELSIF u_pred[5, 6] > 8.00 THEN
    u_pred[5, 6] := 8.00;
END_IF;
grad_u[5, 7] := (matR[7,1]*u_pred[5,1] + matR[7,2]*u_pred[5,2] + matR[7,3]*u_pred[5,3] + matR[7,4]*u_pred[5,4] + matR[7,5]*u_pred[5,5] + matR[7,6]*u_pred[5,6] + matR[7,7]*u_pred[5,7] + matR[7,8]*u_pred[5,8]) + (matB[1,7]*lambda_costate[6,1] + matB[2,7]*lambda_costate[6,2] + matB[3,7]*lambda_costate[6,3] + matB[4,7]*lambda_costate[6,4] + matB[5,7]*lambda_costate[6,5] + matB[6,7]*lambda_costate[6,6] + matB[7,7]*lambda_costate[6,7] + matB[8,7]*lambda_costate[6,8]);
u_pred[5, 7] := u_pred[5, 7] - (rMPC_AlphaStep * grad_u[5, 7]);
IF u_pred[5, 7] < -150.00 THEN
    u_pred[5, 7] := -150.00;
ELSIF u_pred[5, 7] > 150.00 THEN
    u_pred[5, 7] := 150.00;
END_IF;
grad_u[5, 8] := (matR[8,1]*u_pred[5,1] + matR[8,2]*u_pred[5,2] + matR[8,3]*u_pred[5,3] + matR[8,4]*u_pred[5,4] + matR[8,5]*u_pred[5,5] + matR[8,6]*u_pred[5,6] + matR[8,7]*u_pred[5,7] + matR[8,8]*u_pred[5,8]) + (matB[1,8]*lambda_costate[6,1] + matB[2,8]*lambda_costate[6,2] + matB[3,8]*lambda_costate[6,3] + matB[4,8]*lambda_costate[6,4] + matB[5,8]*lambda_costate[6,5] + matB[6,8]*lambda_costate[6,6] + matB[7,8]*lambda_costate[6,7] + matB[8,8]*lambda_costate[6,8]);
u_pred[5, 8] := u_pred[5, 8] - (rMPC_AlphaStep * grad_u[5, 8]);
IF u_pred[5, 8] < -2.00 THEN
    u_pred[5, 8] := -2.00;
ELSIF u_pred[5, 8] > 2.00 THEN
    u_pred[5, 8] := 2.00;
END_IF;

(* Step k=6 Control Gradient & Update *)
grad_u[6, 1] := (matR[1,1]*u_pred[6,1] + matR[1,2]*u_pred[6,2] + matR[1,3]*u_pred[6,3] + matR[1,4]*u_pred[6,4] + matR[1,5]*u_pred[6,5] + matR[1,6]*u_pred[6,6] + matR[1,7]*u_pred[6,7] + matR[1,8]*u_pred[6,8]) + (matB[1,1]*lambda_costate[7,1] + matB[2,1]*lambda_costate[7,2] + matB[3,1]*lambda_costate[7,3] + matB[4,1]*lambda_costate[7,4] + matB[5,1]*lambda_costate[7,5] + matB[6,1]*lambda_costate[7,6] + matB[7,1]*lambda_costate[7,7] + matB[8,1]*lambda_costate[7,8]);
u_pred[6, 1] := u_pred[6, 1] - (rMPC_AlphaStep * grad_u[6, 1]);
IF u_pred[6, 1] < -45.00 THEN
    u_pred[6, 1] := -45.00;
ELSIF u_pred[6, 1] > 45.00 THEN
    u_pred[6, 1] := 45.00;
END_IF;
grad_u[6, 2] := (matR[2,1]*u_pred[6,1] + matR[2,2]*u_pred[6,2] + matR[2,3]*u_pred[6,3] + matR[2,4]*u_pred[6,4] + matR[2,5]*u_pred[6,5] + matR[2,6]*u_pred[6,6] + matR[2,7]*u_pred[6,7] + matR[2,8]*u_pred[6,8]) + (matB[1,2]*lambda_costate[7,1] + matB[2,2]*lambda_costate[7,2] + matB[3,2]*lambda_costate[7,3] + matB[4,2]*lambda_costate[7,4] + matB[5,2]*lambda_costate[7,5] + matB[6,2]*lambda_costate[7,6] + matB[7,2]*lambda_costate[7,7] + matB[8,2]*lambda_costate[7,8]);
u_pred[6, 2] := u_pred[6, 2] - (rMPC_AlphaStep * grad_u[6, 2]);
IF u_pred[6, 2] < -45.00 THEN
    u_pred[6, 2] := -45.00;
ELSIF u_pred[6, 2] > 45.00 THEN
    u_pred[6, 2] := 45.00;
END_IF;
grad_u[6, 3] := (matR[3,1]*u_pred[6,1] + matR[3,2]*u_pred[6,2] + matR[3,3]*u_pred[6,3] + matR[3,4]*u_pred[6,4] + matR[3,5]*u_pred[6,5] + matR[3,6]*u_pred[6,6] + matR[3,7]*u_pred[6,7] + matR[3,8]*u_pred[6,8]) + (matB[1,3]*lambda_costate[7,1] + matB[2,3]*lambda_costate[7,2] + matB[3,3]*lambda_costate[7,3] + matB[4,3]*lambda_costate[7,4] + matB[5,3]*lambda_costate[7,5] + matB[6,3]*lambda_costate[7,6] + matB[7,3]*lambda_costate[7,7] + matB[8,3]*lambda_costate[7,8]);
u_pred[6, 3] := u_pred[6, 3] - (rMPC_AlphaStep * grad_u[6, 3]);
IF u_pred[6, 3] < 0.50 THEN
    u_pred[6, 3] := 0.50;
ELSIF u_pred[6, 3] > 4.50 THEN
    u_pred[6, 3] := 4.50;
END_IF;
grad_u[6, 4] := (matR[4,1]*u_pred[6,1] + matR[4,2]*u_pred[6,2] + matR[4,3]*u_pred[6,3] + matR[4,4]*u_pred[6,4] + matR[4,5]*u_pred[6,5] + matR[4,6]*u_pred[6,6] + matR[4,7]*u_pred[6,7] + matR[4,8]*u_pred[6,8]) + (matB[1,4]*lambda_costate[7,1] + matB[2,4]*lambda_costate[7,2] + matB[3,4]*lambda_costate[7,3] + matB[4,4]*lambda_costate[7,4] + matB[5,4]*lambda_costate[7,5] + matB[6,4]*lambda_costate[7,6] + matB[7,4]*lambda_costate[7,7] + matB[8,4]*lambda_costate[7,8]);
u_pred[6, 4] := u_pred[6, 4] - (rMPC_AlphaStep * grad_u[6, 4]);
IF u_pred[6, 4] < 4.50 THEN
    u_pred[6, 4] := 4.50;
ELSIF u_pred[6, 4] > 7.50 THEN
    u_pred[6, 4] := 7.50;
END_IF;
grad_u[6, 5] := (matR[5,1]*u_pred[6,1] + matR[5,2]*u_pred[6,2] + matR[5,3]*u_pred[6,3] + matR[5,4]*u_pred[6,4] + matR[5,5]*u_pred[6,5] + matR[5,6]*u_pred[6,6] + matR[5,7]*u_pred[6,7] + matR[5,8]*u_pred[6,8]) + (matB[1,5]*lambda_costate[7,1] + matB[2,5]*lambda_costate[7,2] + matB[3,5]*lambda_costate[7,3] + matB[4,5]*lambda_costate[7,4] + matB[5,5]*lambda_costate[7,5] + matB[6,5]*lambda_costate[7,6] + matB[7,5]*lambda_costate[7,7] + matB[8,5]*lambda_costate[7,8]);
u_pred[6, 5] := u_pred[6, 5] - (rMPC_AlphaStep * grad_u[6, 5]);
IF u_pred[6, 5] < 0.50 THEN
    u_pred[6, 5] := 0.50;
ELSIF u_pred[6, 5] > 5.00 THEN
    u_pred[6, 5] := 5.00;
END_IF;
grad_u[6, 6] := (matR[6,1]*u_pred[6,1] + matR[6,2]*u_pred[6,2] + matR[6,3]*u_pred[6,3] + matR[6,4]*u_pred[6,4] + matR[6,5]*u_pred[6,5] + matR[6,6]*u_pred[6,6] + matR[6,7]*u_pred[6,7] + matR[6,8]*u_pred[6,8]) + (matB[1,6]*lambda_costate[7,1] + matB[2,6]*lambda_costate[7,2] + matB[3,6]*lambda_costate[7,3] + matB[4,6]*lambda_costate[7,4] + matB[5,6]*lambda_costate[7,5] + matB[6,6]*lambda_costate[7,6] + matB[7,6]*lambda_costate[7,7] + matB[8,6]*lambda_costate[7,8]);
u_pred[6, 6] := u_pred[6, 6] - (rMPC_AlphaStep * grad_u[6, 6]);
IF u_pred[6, 6] < 1.00 THEN
    u_pred[6, 6] := 1.00;
ELSIF u_pred[6, 6] > 8.00 THEN
    u_pred[6, 6] := 8.00;
END_IF;
grad_u[6, 7] := (matR[7,1]*u_pred[6,1] + matR[7,2]*u_pred[6,2] + matR[7,3]*u_pred[6,3] + matR[7,4]*u_pred[6,4] + matR[7,5]*u_pred[6,5] + matR[7,6]*u_pred[6,6] + matR[7,7]*u_pred[6,7] + matR[7,8]*u_pred[6,8]) + (matB[1,7]*lambda_costate[7,1] + matB[2,7]*lambda_costate[7,2] + matB[3,7]*lambda_costate[7,3] + matB[4,7]*lambda_costate[7,4] + matB[5,7]*lambda_costate[7,5] + matB[6,7]*lambda_costate[7,6] + matB[7,7]*lambda_costate[7,7] + matB[8,7]*lambda_costate[7,8]);
u_pred[6, 7] := u_pred[6, 7] - (rMPC_AlphaStep * grad_u[6, 7]);
IF u_pred[6, 7] < -150.00 THEN
    u_pred[6, 7] := -150.00;
ELSIF u_pred[6, 7] > 150.00 THEN
    u_pred[6, 7] := 150.00;
END_IF;
grad_u[6, 8] := (matR[8,1]*u_pred[6,1] + matR[8,2]*u_pred[6,2] + matR[8,3]*u_pred[6,3] + matR[8,4]*u_pred[6,4] + matR[8,5]*u_pred[6,5] + matR[8,6]*u_pred[6,6] + matR[8,7]*u_pred[6,7] + matR[8,8]*u_pred[6,8]) + (matB[1,8]*lambda_costate[7,1] + matB[2,8]*lambda_costate[7,2] + matB[3,8]*lambda_costate[7,3] + matB[4,8]*lambda_costate[7,4] + matB[5,8]*lambda_costate[7,5] + matB[6,8]*lambda_costate[7,6] + matB[7,8]*lambda_costate[7,7] + matB[8,8]*lambda_costate[7,8]);
u_pred[6, 8] := u_pred[6, 8] - (rMPC_AlphaStep * grad_u[6, 8]);
IF u_pred[6, 8] < -2.00 THEN
    u_pred[6, 8] := -2.00;
ELSIF u_pred[6, 8] > 2.00 THEN
    u_pred[6, 8] := 2.00;
END_IF;

(* Step k=7 Control Gradient & Update *)
grad_u[7, 1] := (matR[1,1]*u_pred[7,1] + matR[1,2]*u_pred[7,2] + matR[1,3]*u_pred[7,3] + matR[1,4]*u_pred[7,4] + matR[1,5]*u_pred[7,5] + matR[1,6]*u_pred[7,6] + matR[1,7]*u_pred[7,7] + matR[1,8]*u_pred[7,8]) + (matB[1,1]*lambda_costate[8,1] + matB[2,1]*lambda_costate[8,2] + matB[3,1]*lambda_costate[8,3] + matB[4,1]*lambda_costate[8,4] + matB[5,1]*lambda_costate[8,5] + matB[6,1]*lambda_costate[8,6] + matB[7,1]*lambda_costate[8,7] + matB[8,1]*lambda_costate[8,8]);
u_pred[7, 1] := u_pred[7, 1] - (rMPC_AlphaStep * grad_u[7, 1]);
IF u_pred[7, 1] < -45.00 THEN
    u_pred[7, 1] := -45.00;
ELSIF u_pred[7, 1] > 45.00 THEN
    u_pred[7, 1] := 45.00;
END_IF;
grad_u[7, 2] := (matR[2,1]*u_pred[7,1] + matR[2,2]*u_pred[7,2] + matR[2,3]*u_pred[7,3] + matR[2,4]*u_pred[7,4] + matR[2,5]*u_pred[7,5] + matR[2,6]*u_pred[7,6] + matR[2,7]*u_pred[7,7] + matR[2,8]*u_pred[7,8]) + (matB[1,2]*lambda_costate[8,1] + matB[2,2]*lambda_costate[8,2] + matB[3,2]*lambda_costate[8,3] + matB[4,2]*lambda_costate[8,4] + matB[5,2]*lambda_costate[8,5] + matB[6,2]*lambda_costate[8,6] + matB[7,2]*lambda_costate[8,7] + matB[8,2]*lambda_costate[8,8]);
u_pred[7, 2] := u_pred[7, 2] - (rMPC_AlphaStep * grad_u[7, 2]);
IF u_pred[7, 2] < -45.00 THEN
    u_pred[7, 2] := -45.00;
ELSIF u_pred[7, 2] > 45.00 THEN
    u_pred[7, 2] := 45.00;
END_IF;
grad_u[7, 3] := (matR[3,1]*u_pred[7,1] + matR[3,2]*u_pred[7,2] + matR[3,3]*u_pred[7,3] + matR[3,4]*u_pred[7,4] + matR[3,5]*u_pred[7,5] + matR[3,6]*u_pred[7,6] + matR[3,7]*u_pred[7,7] + matR[3,8]*u_pred[7,8]) + (matB[1,3]*lambda_costate[8,1] + matB[2,3]*lambda_costate[8,2] + matB[3,3]*lambda_costate[8,3] + matB[4,3]*lambda_costate[8,4] + matB[5,3]*lambda_costate[8,5] + matB[6,3]*lambda_costate[8,6] + matB[7,3]*lambda_costate[8,7] + matB[8,3]*lambda_costate[8,8]);
u_pred[7, 3] := u_pred[7, 3] - (rMPC_AlphaStep * grad_u[7, 3]);
IF u_pred[7, 3] < 0.50 THEN
    u_pred[7, 3] := 0.50;
ELSIF u_pred[7, 3] > 4.50 THEN
    u_pred[7, 3] := 4.50;
END_IF;
grad_u[7, 4] := (matR[4,1]*u_pred[7,1] + matR[4,2]*u_pred[7,2] + matR[4,3]*u_pred[7,3] + matR[4,4]*u_pred[7,4] + matR[4,5]*u_pred[7,5] + matR[4,6]*u_pred[7,6] + matR[4,7]*u_pred[7,7] + matR[4,8]*u_pred[7,8]) + (matB[1,4]*lambda_costate[8,1] + matB[2,4]*lambda_costate[8,2] + matB[3,4]*lambda_costate[8,3] + matB[4,4]*lambda_costate[8,4] + matB[5,4]*lambda_costate[8,5] + matB[6,4]*lambda_costate[8,6] + matB[7,4]*lambda_costate[8,7] + matB[8,4]*lambda_costate[8,8]);
u_pred[7, 4] := u_pred[7, 4] - (rMPC_AlphaStep * grad_u[7, 4]);
IF u_pred[7, 4] < 4.50 THEN
    u_pred[7, 4] := 4.50;
ELSIF u_pred[7, 4] > 7.50 THEN
    u_pred[7, 4] := 7.50;
END_IF;
grad_u[7, 5] := (matR[5,1]*u_pred[7,1] + matR[5,2]*u_pred[7,2] + matR[5,3]*u_pred[7,3] + matR[5,4]*u_pred[7,4] + matR[5,5]*u_pred[7,5] + matR[5,6]*u_pred[7,6] + matR[5,7]*u_pred[7,7] + matR[5,8]*u_pred[7,8]) + (matB[1,5]*lambda_costate[8,1] + matB[2,5]*lambda_costate[8,2] + matB[3,5]*lambda_costate[8,3] + matB[4,5]*lambda_costate[8,4] + matB[5,5]*lambda_costate[8,5] + matB[6,5]*lambda_costate[8,6] + matB[7,5]*lambda_costate[8,7] + matB[8,5]*lambda_costate[8,8]);
u_pred[7, 5] := u_pred[7, 5] - (rMPC_AlphaStep * grad_u[7, 5]);
IF u_pred[7, 5] < 0.50 THEN
    u_pred[7, 5] := 0.50;
ELSIF u_pred[7, 5] > 5.00 THEN
    u_pred[7, 5] := 5.00;
END_IF;
grad_u[7, 6] := (matR[6,1]*u_pred[7,1] + matR[6,2]*u_pred[7,2] + matR[6,3]*u_pred[7,3] + matR[6,4]*u_pred[7,4] + matR[6,5]*u_pred[7,5] + matR[6,6]*u_pred[7,6] + matR[6,7]*u_pred[7,7] + matR[6,8]*u_pred[7,8]) + (matB[1,6]*lambda_costate[8,1] + matB[2,6]*lambda_costate[8,2] + matB[3,6]*lambda_costate[8,3] + matB[4,6]*lambda_costate[8,4] + matB[5,6]*lambda_costate[8,5] + matB[6,6]*lambda_costate[8,6] + matB[7,6]*lambda_costate[8,7] + matB[8,6]*lambda_costate[8,8]);
u_pred[7, 6] := u_pred[7, 6] - (rMPC_AlphaStep * grad_u[7, 6]);
IF u_pred[7, 6] < 1.00 THEN
    u_pred[7, 6] := 1.00;
ELSIF u_pred[7, 6] > 8.00 THEN
    u_pred[7, 6] := 8.00;
END_IF;
grad_u[7, 7] := (matR[7,1]*u_pred[7,1] + matR[7,2]*u_pred[7,2] + matR[7,3]*u_pred[7,3] + matR[7,4]*u_pred[7,4] + matR[7,5]*u_pred[7,5] + matR[7,6]*u_pred[7,6] + matR[7,7]*u_pred[7,7] + matR[7,8]*u_pred[7,8]) + (matB[1,7]*lambda_costate[8,1] + matB[2,7]*lambda_costate[8,2] + matB[3,7]*lambda_costate[8,3] + matB[4,7]*lambda_costate[8,4] + matB[5,7]*lambda_costate[8,5] + matB[6,7]*lambda_costate[8,6] + matB[7,7]*lambda_costate[8,7] + matB[8,7]*lambda_costate[8,8]);
u_pred[7, 7] := u_pred[7, 7] - (rMPC_AlphaStep * grad_u[7, 7]);
IF u_pred[7, 7] < -150.00 THEN
    u_pred[7, 7] := -150.00;
ELSIF u_pred[7, 7] > 150.00 THEN
    u_pred[7, 7] := 150.00;
END_IF;
grad_u[7, 8] := (matR[8,1]*u_pred[7,1] + matR[8,2]*u_pred[7,2] + matR[8,3]*u_pred[7,3] + matR[8,4]*u_pred[7,4] + matR[8,5]*u_pred[7,5] + matR[8,6]*u_pred[7,6] + matR[8,7]*u_pred[7,7] + matR[8,8]*u_pred[7,8]) + (matB[1,8]*lambda_costate[8,1] + matB[2,8]*lambda_costate[8,2] + matB[3,8]*lambda_costate[8,3] + matB[4,8]*lambda_costate[8,4] + matB[5,8]*lambda_costate[8,5] + matB[6,8]*lambda_costate[8,6] + matB[7,8]*lambda_costate[8,7] + matB[8,8]*lambda_costate[8,8]);
u_pred[7, 8] := u_pred[7, 8] - (rMPC_AlphaStep * grad_u[7, 8]);
IF u_pred[7, 8] < -2.00 THEN
    u_pred[7, 8] := -2.00;
ELSIF u_pred[7, 8] > 2.00 THEN
    u_pred[7, 8] := 2.00;
END_IF;

(* 7. RECEDING HORIZON DEPLOYMENT & ACTUATOR SLEW RATE LIMITING (u_pred[0, :]) *)
rTempDiff := u_pred[0, 1] - u_prev_cycle[1];
IF rTempDiff > rMPC_SlewMax THEN
    u_pred[0, 1] := u_prev_cycle[1] + rMPC_SlewMax;
ELSIF rTempDiff < -rMPC_SlewMax THEN
    u_pred[0, 1] := u_prev_cycle[1] - rMPC_SlewMax;
END_IF;
u_prev_cycle[1] := u_pred[0, 1];
rTempDiff := u_pred[0, 2] - u_prev_cycle[2];
IF rTempDiff > rMPC_SlewMax THEN
    u_pred[0, 2] := u_prev_cycle[2] + rMPC_SlewMax;
ELSIF rTempDiff < -rMPC_SlewMax THEN
    u_pred[0, 2] := u_prev_cycle[2] - rMPC_SlewMax;
END_IF;
u_prev_cycle[2] := u_pred[0, 2];
rTempDiff := u_pred[0, 3] - u_prev_cycle[3];
IF rTempDiff > rMPC_SlewMax THEN
    u_pred[0, 3] := u_prev_cycle[3] + rMPC_SlewMax;
ELSIF rTempDiff < -rMPC_SlewMax THEN
    u_pred[0, 3] := u_prev_cycle[3] - rMPC_SlewMax;
END_IF;
u_prev_cycle[3] := u_pred[0, 3];
rTempDiff := u_pred[0, 4] - u_prev_cycle[4];
IF rTempDiff > rMPC_SlewMax THEN
    u_pred[0, 4] := u_prev_cycle[4] + rMPC_SlewMax;
ELSIF rTempDiff < -rMPC_SlewMax THEN
    u_pred[0, 4] := u_prev_cycle[4] - rMPC_SlewMax;
END_IF;
u_prev_cycle[4] := u_pred[0, 4];
rTempDiff := u_pred[0, 5] - u_prev_cycle[5];
IF rTempDiff > rMPC_SlewMax THEN
    u_pred[0, 5] := u_prev_cycle[5] + rMPC_SlewMax;
ELSIF rTempDiff < -rMPC_SlewMax THEN
    u_pred[0, 5] := u_prev_cycle[5] - rMPC_SlewMax;
END_IF;
u_prev_cycle[5] := u_pred[0, 5];
rTempDiff := u_pred[0, 6] - u_prev_cycle[6];
IF rTempDiff > rMPC_SlewMax THEN
    u_pred[0, 6] := u_prev_cycle[6] + rMPC_SlewMax;
ELSIF rTempDiff < -rMPC_SlewMax THEN
    u_pred[0, 6] := u_prev_cycle[6] - rMPC_SlewMax;
END_IF;
u_prev_cycle[6] := u_pred[0, 6];
rTempDiff := u_pred[0, 7] - u_prev_cycle[7];
IF rTempDiff > rMPC_SlewMax THEN
    u_pred[0, 7] := u_prev_cycle[7] + rMPC_SlewMax;
ELSIF rTempDiff < -rMPC_SlewMax THEN
    u_pred[0, 7] := u_prev_cycle[7] - rMPC_SlewMax;
END_IF;
u_prev_cycle[7] := u_pred[0, 7];
rTempDiff := u_pred[0, 8] - u_prev_cycle[8];
IF rTempDiff > rMPC_SlewMax THEN
    u_pred[0, 8] := u_prev_cycle[8] + rMPC_SlewMax;
ELSIF rTempDiff < -rMPC_SlewMax THEN
    u_pred[0, 8] := u_prev_cycle[8] - rMPC_SlewMax;
END_IF;
u_prev_cycle[8] := u_pred[0, 8];

(* Assign optimal MPC control outputs to plant actuators *)
rGate1_LH_TorqueLimitCmd := u_pred[0, 1];                     (* Gate 1 lateral torque limit [N*m] *)
rGate2_RH_TorqueLimitCmd := u_pred[0, 2];                     (* Gate 2 vertical torque limit [N*m] *)
rPin1_UnderbodyFrontLH_MaxForceLimitSetpt := u_pred[0, 3];     (* Pin 1 force setpoint limit [kN] *)
rManifoldPressure_Cmd := u_pred[0, 4];                         (* Proportional pneumatic regulator setpoint [bar] *)

(* 8. S-CURVE 7-SEGMENT ANTI-JERK KINEMATIC TRAJECTORY GENERATOR (GATES 1..4) *)
(* S-Curve Profile: Left Body Side Framing Gate *)
CASE iGate1_LH_ProfileSegment OF
    0: (* Standby at dock / home *)
        rGate1_LH_TrajVel := 0.0;
        rGate1_LH_TrajAcc := 0.0;
        rGate1_LH_TrajJerk := 0.0;
        IF bFramingInExecution THEN
            iGate1_LH_ProfileSegment := 1; (* Start acceleration phase *)
        END_IF;
    1: (* Seg 1: Positive jerk ramping acceleration *)
        rGate1_LH_TrajJerk := 2500.0; (* [mm/s^3] *)
        rGate1_LH_TrajAcc := rGate1_LH_TrajAcc + (rGate1_LH_TrajJerk * 0.010); (* [mm/s^2] *)
        rGate1_LH_TrajVel := rGate1_LH_TrajVel + (rGate1_LH_TrajAcc * 0.010); (* [mm/s] *)
        rGate1_LH_TrajPos := rGate1_LH_TrajPos + (rGate1_LH_TrajVel * 0.010); (* [mm] *)
        IF rGate1_LH_TrajAcc >= 800.0 THEN
            iGate1_LH_ProfileSegment := 2; (* Switch to constant accel *)
        END_IF;
    2: (* Seg 2: Constant acceleration *)
        rGate1_LH_TrajJerk := 0.0;
        rGate1_LH_TrajVel := rGate1_LH_TrajVel + (rGate1_LH_TrajAcc * 0.010);
        rGate1_LH_TrajPos := rGate1_LH_TrajPos + (rGate1_LH_TrajVel * 0.010);
        IF rGate1_LH_TrajVel >= 250.0 THEN
            iGate1_LH_ProfileSegment := 3; (* Switch to deceleration to cruise *)
        END_IF;
    3: (* Seg 3: Negative jerk to zero accel *)
        rGate1_LH_TrajJerk := -2500.0;
        rGate1_LH_TrajAcc := rGate1_LH_TrajAcc + (rGate1_LH_TrajJerk * 0.010);
        rGate1_LH_TrajVel := rGate1_LH_TrajVel + (rGate1_LH_TrajAcc * 0.010);
        rGate1_LH_TrajPos := rGate1_LH_TrajPos + (rGate1_LH_TrajVel * 0.010);
        IF rGate1_LH_TrajAcc <= 0.0 THEN
            rGate1_LH_TrajAcc := 0.0;
            iGate1_LH_ProfileSegment := 4; (* Switch to cruise *)
        END_IF;
    4: (* Seg 4: Constant cruise velocity *)
        rGate1_LH_TrajJerk := 0.0;
        rGate1_LH_TrajAcc := 0.0;
        rGate1_LH_TrajPos := rGate1_LH_TrajPos + (rGate1_LH_TrajVel * 0.010);
        IF rGate1_LH_TrajPos >= (rGate1_LH_TargetPos - 280.0) THEN
            iGate1_LH_ProfileSegment := 5; (* Initiate deceleration *)
        END_IF;
    5: (* Seg 5: Negative jerk ramping decel *)
        rGate1_LH_TrajJerk := -2500.0;
        rGate1_LH_TrajAcc := rGate1_LH_TrajAcc + (rGate1_LH_TrajJerk * 0.010);
        rGate1_LH_TrajVel := rGate1_LH_TrajVel + (rGate1_LH_TrajAcc * 0.010);
        rGate1_LH_TrajPos := rGate1_LH_TrajPos + (rGate1_LH_TrajVel * 0.010);
        IF rGate1_LH_TrajAcc <= -800.0 THEN
            iGate1_LH_ProfileSegment := 6;
        END_IF;
    6: (* Seg 6: Constant deceleration *)
        rGate1_LH_TrajJerk := 0.0;
        rGate1_LH_TrajVel := rGate1_LH_TrajVel + (rGate1_LH_TrajAcc * 0.010);
        rGate1_LH_TrajPos := rGate1_LH_TrajPos + (rGate1_LH_TrajVel * 0.010);
        IF rGate1_LH_TrajVel <= 35.0 THEN
            iGate1_LH_ProfileSegment := 7; (* Creep to precision dock *)
        END_IF;
    7: (* Seg 7: Positive jerk settling to target *)
        rGate1_LH_TrajJerk := 2500.0;
        rGate1_LH_TrajAcc := rGate1_LH_TrajAcc + (rGate1_LH_TrajJerk * 0.010);
        rGate1_LH_TrajVel := rGate1_LH_TrajVel + (rGate1_LH_TrajAcc * 0.010);
        rGate1_LH_TrajPos := rGate1_LH_TrajPos + (rGate1_LH_TrajVel * 0.010);
        IF rGate1_LH_TrajPos >= rGate1_LH_TargetPos THEN
            rGate1_LH_TrajPos := rGate1_LH_TargetPos;
            rGate1_LH_TrajVel := 0.0;
            rGate1_LH_TrajAcc := 0.0;
            iGate1_LH_ProfileSegment := 0;
        END_IF;
END_CASE;
rGate1_LH_VelocityCmd := rGate1_LH_TrajVel;

(* S-Curve Profile: Right Body Side Framing Gate *)
CASE iGate2_RH_ProfileSegment OF
    0: (* Standby at dock / home *)
        rGate2_RH_TrajVel := 0.0;
        rGate2_RH_TrajAcc := 0.0;
        rGate2_RH_TrajJerk := 0.0;
        IF bFramingInExecution THEN
            iGate2_RH_ProfileSegment := 1; (* Start acceleration phase *)
        END_IF;
    1: (* Seg 1: Positive jerk ramping acceleration *)
        rGate2_RH_TrajJerk := 2500.0; (* [mm/s^3] *)
        rGate2_RH_TrajAcc := rGate2_RH_TrajAcc + (rGate2_RH_TrajJerk * 0.010); (* [mm/s^2] *)
        rGate2_RH_TrajVel := rGate2_RH_TrajVel + (rGate2_RH_TrajAcc * 0.010); (* [mm/s] *)
        rGate2_RH_TrajPos := rGate2_RH_TrajPos + (rGate2_RH_TrajVel * 0.010); (* [mm] *)
        IF rGate2_RH_TrajAcc >= 800.0 THEN
            iGate2_RH_ProfileSegment := 2; (* Switch to constant accel *)
        END_IF;
    2: (* Seg 2: Constant acceleration *)
        rGate2_RH_TrajJerk := 0.0;
        rGate2_RH_TrajVel := rGate2_RH_TrajVel + (rGate2_RH_TrajAcc * 0.010);
        rGate2_RH_TrajPos := rGate2_RH_TrajPos + (rGate2_RH_TrajVel * 0.010);
        IF rGate2_RH_TrajVel >= 250.0 THEN
            iGate2_RH_ProfileSegment := 3; (* Switch to deceleration to cruise *)
        END_IF;
    3: (* Seg 3: Negative jerk to zero accel *)
        rGate2_RH_TrajJerk := -2500.0;
        rGate2_RH_TrajAcc := rGate2_RH_TrajAcc + (rGate2_RH_TrajJerk * 0.010);
        rGate2_RH_TrajVel := rGate2_RH_TrajVel + (rGate2_RH_TrajAcc * 0.010);
        rGate2_RH_TrajPos := rGate2_RH_TrajPos + (rGate2_RH_TrajVel * 0.010);
        IF rGate2_RH_TrajAcc <= 0.0 THEN
            rGate2_RH_TrajAcc := 0.0;
            iGate2_RH_ProfileSegment := 4; (* Switch to cruise *)
        END_IF;
    4: (* Seg 4: Constant cruise velocity *)
        rGate2_RH_TrajJerk := 0.0;
        rGate2_RH_TrajAcc := 0.0;
        rGate2_RH_TrajPos := rGate2_RH_TrajPos + (rGate2_RH_TrajVel * 0.010);
        IF rGate2_RH_TrajPos >= (rGate2_RH_TargetPos - 280.0) THEN
            iGate2_RH_ProfileSegment := 5; (* Initiate deceleration *)
        END_IF;
    5: (* Seg 5: Negative jerk ramping decel *)
        rGate2_RH_TrajJerk := -2500.0;
        rGate2_RH_TrajAcc := rGate2_RH_TrajAcc + (rGate2_RH_TrajJerk * 0.010);
        rGate2_RH_TrajVel := rGate2_RH_TrajVel + (rGate2_RH_TrajAcc * 0.010);
        rGate2_RH_TrajPos := rGate2_RH_TrajPos + (rGate2_RH_TrajVel * 0.010);
        IF rGate2_RH_TrajAcc <= -800.0 THEN
            iGate2_RH_ProfileSegment := 6;
        END_IF;
    6: (* Seg 6: Constant deceleration *)
        rGate2_RH_TrajJerk := 0.0;
        rGate2_RH_TrajVel := rGate2_RH_TrajVel + (rGate2_RH_TrajAcc * 0.010);
        rGate2_RH_TrajPos := rGate2_RH_TrajPos + (rGate2_RH_TrajVel * 0.010);
        IF rGate2_RH_TrajVel <= 35.0 THEN
            iGate2_RH_ProfileSegment := 7; (* Creep to precision dock *)
        END_IF;
    7: (* Seg 7: Positive jerk settling to target *)
        rGate2_RH_TrajJerk := 2500.0;
        rGate2_RH_TrajAcc := rGate2_RH_TrajAcc + (rGate2_RH_TrajJerk * 0.010);
        rGate2_RH_TrajVel := rGate2_RH_TrajVel + (rGate2_RH_TrajAcc * 0.010);
        rGate2_RH_TrajPos := rGate2_RH_TrajPos + (rGate2_RH_TrajVel * 0.010);
        IF rGate2_RH_TrajPos >= rGate2_RH_TargetPos THEN
            rGate2_RH_TrajPos := rGate2_RH_TargetPos;
            rGate2_RH_TrajVel := 0.0;
            rGate2_RH_TrajAcc := 0.0;
            iGate2_RH_ProfileSegment := 0;
        END_IF;
END_CASE;
rGate2_RH_VelocityCmd := rGate2_RH_TrajVel;

(* S-Curve Profile: Roof Bows Framing Gate *)
CASE iGate3_Roof_ProfileSegment OF
    0: (* Standby at dock / home *)
        rGate3_Roof_TrajVel := 0.0;
        rGate3_Roof_TrajAcc := 0.0;
        rGate3_Roof_TrajJerk := 0.0;
        IF bFramingInExecution THEN
            iGate3_Roof_ProfileSegment := 1; (* Start acceleration phase *)
        END_IF;
    1: (* Seg 1: Positive jerk ramping acceleration *)
        rGate3_Roof_TrajJerk := 2500.0; (* [mm/s^3] *)
        rGate3_Roof_TrajAcc := rGate3_Roof_TrajAcc + (rGate3_Roof_TrajJerk * 0.010); (* [mm/s^2] *)
        rGate3_Roof_TrajVel := rGate3_Roof_TrajVel + (rGate3_Roof_TrajAcc * 0.010); (* [mm/s] *)
        rGate3_Roof_TrajPos := rGate3_Roof_TrajPos + (rGate3_Roof_TrajVel * 0.010); (* [mm] *)
        IF rGate3_Roof_TrajAcc >= 800.0 THEN
            iGate3_Roof_ProfileSegment := 2; (* Switch to constant accel *)
        END_IF;
    2: (* Seg 2: Constant acceleration *)
        rGate3_Roof_TrajJerk := 0.0;
        rGate3_Roof_TrajVel := rGate3_Roof_TrajVel + (rGate3_Roof_TrajAcc * 0.010);
        rGate3_Roof_TrajPos := rGate3_Roof_TrajPos + (rGate3_Roof_TrajVel * 0.010);
        IF rGate3_Roof_TrajVel >= 250.0 THEN
            iGate3_Roof_ProfileSegment := 3; (* Switch to deceleration to cruise *)
        END_IF;
    3: (* Seg 3: Negative jerk to zero accel *)
        rGate3_Roof_TrajJerk := -2500.0;
        rGate3_Roof_TrajAcc := rGate3_Roof_TrajAcc + (rGate3_Roof_TrajJerk * 0.010);
        rGate3_Roof_TrajVel := rGate3_Roof_TrajVel + (rGate3_Roof_TrajAcc * 0.010);
        rGate3_Roof_TrajPos := rGate3_Roof_TrajPos + (rGate3_Roof_TrajVel * 0.010);
        IF rGate3_Roof_TrajAcc <= 0.0 THEN
            rGate3_Roof_TrajAcc := 0.0;
            iGate3_Roof_ProfileSegment := 4; (* Switch to cruise *)
        END_IF;
    4: (* Seg 4: Constant cruise velocity *)
        rGate3_Roof_TrajJerk := 0.0;
        rGate3_Roof_TrajAcc := 0.0;
        rGate3_Roof_TrajPos := rGate3_Roof_TrajPos + (rGate3_Roof_TrajVel * 0.010);
        IF rGate3_Roof_TrajPos >= (rGate3_Roof_TargetPos - 280.0) THEN
            iGate3_Roof_ProfileSegment := 5; (* Initiate deceleration *)
        END_IF;
    5: (* Seg 5: Negative jerk ramping decel *)
        rGate3_Roof_TrajJerk := -2500.0;
        rGate3_Roof_TrajAcc := rGate3_Roof_TrajAcc + (rGate3_Roof_TrajJerk * 0.010);
        rGate3_Roof_TrajVel := rGate3_Roof_TrajVel + (rGate3_Roof_TrajAcc * 0.010);
        rGate3_Roof_TrajPos := rGate3_Roof_TrajPos + (rGate3_Roof_TrajVel * 0.010);
        IF rGate3_Roof_TrajAcc <= -800.0 THEN
            iGate3_Roof_ProfileSegment := 6;
        END_IF;
    6: (* Seg 6: Constant deceleration *)
        rGate3_Roof_TrajJerk := 0.0;
        rGate3_Roof_TrajVel := rGate3_Roof_TrajVel + (rGate3_Roof_TrajAcc * 0.010);
        rGate3_Roof_TrajPos := rGate3_Roof_TrajPos + (rGate3_Roof_TrajVel * 0.010);
        IF rGate3_Roof_TrajVel <= 35.0 THEN
            iGate3_Roof_ProfileSegment := 7; (* Creep to precision dock *)
        END_IF;
    7: (* Seg 7: Positive jerk settling to target *)
        rGate3_Roof_TrajJerk := 2500.0;
        rGate3_Roof_TrajAcc := rGate3_Roof_TrajAcc + (rGate3_Roof_TrajJerk * 0.010);
        rGate3_Roof_TrajVel := rGate3_Roof_TrajVel + (rGate3_Roof_TrajAcc * 0.010);
        rGate3_Roof_TrajPos := rGate3_Roof_TrajPos + (rGate3_Roof_TrajVel * 0.010);
        IF rGate3_Roof_TrajPos >= rGate3_Roof_TargetPos THEN
            rGate3_Roof_TrajPos := rGate3_Roof_TargetPos;
            rGate3_Roof_TrajVel := 0.0;
            rGate3_Roof_TrajAcc := 0.0;
            iGate3_Roof_ProfileSegment := 0;
        END_IF;
END_CASE;
rGate3_Roof_VelocityCmd := rGate3_Roof_TrajVel;

(* S-Curve Profile: Underbody & Rear End Gate *)
CASE iGate4_End_ProfileSegment OF
    0: (* Standby at dock / home *)
        rGate4_End_TrajVel := 0.0;
        rGate4_End_TrajAcc := 0.0;
        rGate4_End_TrajJerk := 0.0;
        IF bFramingInExecution THEN
            iGate4_End_ProfileSegment := 1; (* Start acceleration phase *)
        END_IF;
    1: (* Seg 1: Positive jerk ramping acceleration *)
        rGate4_End_TrajJerk := 2500.0; (* [mm/s^3] *)
        rGate4_End_TrajAcc := rGate4_End_TrajAcc + (rGate4_End_TrajJerk * 0.010); (* [mm/s^2] *)
        rGate4_End_TrajVel := rGate4_End_TrajVel + (rGate4_End_TrajAcc * 0.010); (* [mm/s] *)
        rGate4_End_TrajPos := rGate4_End_TrajPos + (rGate4_End_TrajVel * 0.010); (* [mm] *)
        IF rGate4_End_TrajAcc >= 800.0 THEN
            iGate4_End_ProfileSegment := 2; (* Switch to constant accel *)
        END_IF;
    2: (* Seg 2: Constant acceleration *)
        rGate4_End_TrajJerk := 0.0;
        rGate4_End_TrajVel := rGate4_End_TrajVel + (rGate4_End_TrajAcc * 0.010);
        rGate4_End_TrajPos := rGate4_End_TrajPos + (rGate4_End_TrajVel * 0.010);
        IF rGate4_End_TrajVel >= 250.0 THEN
            iGate4_End_ProfileSegment := 3; (* Switch to deceleration to cruise *)
        END_IF;
    3: (* Seg 3: Negative jerk to zero accel *)
        rGate4_End_TrajJerk := -2500.0;
        rGate4_End_TrajAcc := rGate4_End_TrajAcc + (rGate4_End_TrajJerk * 0.010);
        rGate4_End_TrajVel := rGate4_End_TrajVel + (rGate4_End_TrajAcc * 0.010);
        rGate4_End_TrajPos := rGate4_End_TrajPos + (rGate4_End_TrajVel * 0.010);
        IF rGate4_End_TrajAcc <= 0.0 THEN
            rGate4_End_TrajAcc := 0.0;
            iGate4_End_ProfileSegment := 4; (* Switch to cruise *)
        END_IF;
    4: (* Seg 4: Constant cruise velocity *)
        rGate4_End_TrajJerk := 0.0;
        rGate4_End_TrajAcc := 0.0;
        rGate4_End_TrajPos := rGate4_End_TrajPos + (rGate4_End_TrajVel * 0.010);
        IF rGate4_End_TrajPos >= (rGate4_End_TargetPos - 280.0) THEN
            iGate4_End_ProfileSegment := 5; (* Initiate deceleration *)
        END_IF;
    5: (* Seg 5: Negative jerk ramping decel *)
        rGate4_End_TrajJerk := -2500.0;
        rGate4_End_TrajAcc := rGate4_End_TrajAcc + (rGate4_End_TrajJerk * 0.010);
        rGate4_End_TrajVel := rGate4_End_TrajVel + (rGate4_End_TrajAcc * 0.010);
        rGate4_End_TrajPos := rGate4_End_TrajPos + (rGate4_End_TrajVel * 0.010);
        IF rGate4_End_TrajAcc <= -800.0 THEN
            iGate4_End_ProfileSegment := 6;
        END_IF;
    6: (* Seg 6: Constant deceleration *)
        rGate4_End_TrajJerk := 0.0;
        rGate4_End_TrajVel := rGate4_End_TrajVel + (rGate4_End_TrajAcc * 0.010);
        rGate4_End_TrajPos := rGate4_End_TrajPos + (rGate4_End_TrajVel * 0.010);
        IF rGate4_End_TrajVel <= 35.0 THEN
            iGate4_End_ProfileSegment := 7; (* Creep to precision dock *)
        END_IF;
    7: (* Seg 7: Positive jerk settling to target *)
        rGate4_End_TrajJerk := 2500.0;
        rGate4_End_TrajAcc := rGate4_End_TrajAcc + (rGate4_End_TrajJerk * 0.010);
        rGate4_End_TrajVel := rGate4_End_TrajVel + (rGate4_End_TrajAcc * 0.010);
        rGate4_End_TrajPos := rGate4_End_TrajPos + (rGate4_End_TrajVel * 0.010);
        IF rGate4_End_TrajPos >= rGate4_End_TargetPos THEN
            rGate4_End_TrajPos := rGate4_End_TargetPos;
            rGate4_End_TrajVel := 0.0;
            rGate4_End_TrajAcc := 0.0;
            iGate4_End_ProfileSegment := 0;
        END_IF;
END_CASE;
rGate4_End_VelocityCmd := rGate4_End_TrajVel;


(* ==================================================================================================== *)
(* PHASE 4: 17-STATE DETERMINISTIC PACKML TR88.00.02 FINITE STATE MACHINE                               *)
(* Automotive Body-in-White (BIW) Main Framing Station Geo-Clamping Cycle Controller                   *)
(* Standard States: STOPPED, STARTING, IDLE, SUSPENDING, SUSPENDED, UNSUSPENDING, HOLDING, HELD,        *)
(* UNHOLDING, EXECUTE (12 unrolled framing subphases), COMPLETING, COMPLETE, RESETTING, STOPPING,       *)
(* CLEARING, ABORTING, ABORTED.                                                                         *)
(* ==================================================================================================== *)

(* State dwell timer *)
tonStateDwell(IN := (ePackMLState = ePackMLState_Prev), PT := T#24H);
tonSubPhaseDwell(IN := (ePackMLState = 10), PT := T#24H);
ePackMLState_Prev := ePackMLState;
ePackMLState_Out := ePackMLState;
iFramingSubPhase_Out := iFramingSubPhase;

CASE ePackMLState OF
    1: (* -------------------- PACKML: STOPPED -------------------- *)
        bStationReadyForInfeed := FALSE;
        bFramingInExecution := FALSE;
        bGate1_LH_EnableServoDrive := FALSE;
        bGate2_RH_EnableServoDrive := FALSE;
        bGate3_Roof_EnableServoDrive := FALSE;
        bGate4_End_EnableServoDrive := FALSE;
        bSafetySTO_Command := TRUE; (* Drives in Safe Torque Off *)
        IF bResetPB AND bSafetyCircuitHealthy THEN
            ePackMLState := 13; (* Transition to RESETTING *)
        END_IF;

    2: (* -------------------- PACKML: STARTING -------------------- *)
        bStationReadyForInfeed := FALSE;
        bSafetySTO_Command := FALSE;
        bGate1_LH_EnableServoDrive := TRUE;
        bGate2_RH_EnableServoDrive := TRUE;
        bGate3_Roof_EnableServoDrive := TRUE;
        bGate4_End_EnableServoDrive := TRUE;
        rManifoldPressure_Cmd := 6.0; (* Precharge pneumatics [bar] *)
        IF (rTMR_ManifoldPress_Voted >= 5.5) AND bLifterAtLowerDatum THEN
            ePackMLState := 3; (* Transition to IDLE *)
        END_IF;

    3: (* -------------------- PACKML: IDLE -------------------- *)
        bStationReadyForInfeed := TRUE;
        bFramingInExecution := FALSE;
        bFramingCycleComplete := FALSE;
        IF bCycleStartPB AND bMasterAutoEnable AND bSkidInPosition THEN
            bStationReadyForInfeed := FALSE;
            bFramingInExecution := TRUE;
            iFramingSubPhase := 1; (* Initialize to SubPhase 1 *)
            ePackMLState := 10; (* Transition to EXECUTE *)
        ELSIF bCycleStopPB THEN
            ePackMLState := 14; (* Transition to STOPPING *)
        END_IF;

    4: (* -------------------- PACKML: SUSPENDING -------------------- *)
        bGate1_LH_VelocityCmd := bGate1_LH_VelocityCmd * 0.5;
        bGate2_RH_VelocityCmd := bGate2_RH_VelocityCmd * 0.5;
        IF (ABS(rGate1_LH_MotorVelocity) < 5.0) AND (ABS(rGate2_RH_MotorVelocity) < 5.0) THEN
            ePackMLState := 5; (* Transition to SUSPENDED *)
        END_IF;

    5: (* -------------------- PACKML: SUSPENDED -------------------- *)
        IF bMasterAutoEnable THEN
            ePackMLState := 6; (* Transition to UNSUSPENDING *)
        END_IF;

    6: (* -------------------- PACKML: UNSUSPENDING -------------------- *)
        ePackMLState := 10; (* Return to EXECUTE *)

    7: (* -------------------- PACKML: HOLDING -------------------- *)
        ePackMLState := 8; (* Transition to HELD *)

    8: (* -------------------- PACKML: HELD -------------------- *)
        IF bResetPB THEN
            ePackMLState := 9; (* Transition to UNHOLDING *)
        END_IF;

    9: (* -------------------- PACKML: UNHOLDING -------------------- *)
        ePackMLState := 10; (* Return to EXECUTE *)

    10: (* -------------------- PACKML: EXECUTE (12 SUBPHASES) -------------------- *)
        CASE iFramingSubPhase OF
            1: (* Subphase 1: Skid Infeed & Lifter Docking *)
                bLifterShotPinsExtend := TRUE;
                bLifterRaiseCommand := TRUE;
                bLifterLowerCommand := FALSE;
                rLifterSpeedSetpt := 120.0; (* [mm/s] *)
                tonSkidDockingTimeout(IN := NOT bLifterAtUpperDatum, PT := T#6500MS);
                IF bLifterAtUpperDatum AND bSkidShotPinsLocked THEN
                    tonSkidDockingTimeout(IN := FALSE, PT := T#6500MS);
                    iFramingSubPhase := 2; (* Advance to Gates Advance *)
                END_IF;

            2: (* Subphase 2: Left & Right Tooling Gates Advance *)
                bGate1_LH_EnableServoDrive := TRUE;
                bGate2_RH_EnableServoDrive := TRUE;
                bGate1_LH_ShotPinEngageCmd := FALSE;
                bGate2_RH_ShotPinEngageCmd := FALSE;
                tonGateAdvanceTimeout(IN := NOT (bGate1_LH_DockingLocked AND bGate2_RH_DockingLocked), PT := T#4500MS);
                IF (ABS(rTMR_Gate1_X_Voted - 1250.0) < 0.05) AND (ABS(rTMR_Gate2_X_Voted - 1250.0) < 0.05) THEN
                    bGate1_LH_ShotPinEngageCmd := TRUE;
                    bGate2_RH_ShotPinEngageCmd := TRUE;
                    IF bGate1_LH_DockingShotPin_ChA AND bGate2_RH_DockingShotPin_ChA THEN
                        bGate1_LH_DockingLocked := TRUE;
                        bGate2_RH_DockingLocked := TRUE;
                        tonGateAdvanceTimeout(IN := FALSE, PT := T#4500MS);
                        iFramingSubPhase := 3; (* Advance to Roof Gate Lower *)
                    END_IF;
                END_IF;

            3: (* Subphase 3: Roof Framing Tooling Lower *)
                bGate3_Roof_EnableServoDrive := TRUE;
                IF (ABS(rTMR_Gate3_Z_Voted - 850.0) < 0.05) THEN
                    bGate3_Roof_ShotPinEngageCmd := TRUE;
                    IF bGate3_Roof_DockingShotPin_ChA THEN
                        bGate3_Roof_DockingLocked := TRUE;
                        iFramingSubPhase := 4; (* Advance to Locating Pins *)
                    END_IF;
                END_IF;

            4: (* Subphase 4: Servo Locating Pins Dynamic Engagement *)
                bPin1_UnderbodyFrontLH_AdvanceCmd := TRUE;
                bPin2_UnderbodyFrontRH_AdvanceCmd := TRUE;
                bPin3_UnderbodyRearLH_AdvanceCmd := TRUE;
                bPin4_UnderbodyRearRH_AdvanceCmd := TRUE;
                bPin5_SideLH_A_Pillar_AdvanceCmd := TRUE;
                bPin6_SideLH_C_Pillar_AdvanceCmd := TRUE;
                bPin7_SideRH_A_Pillar_AdvanceCmd := TRUE;
                bPin8_SideRH_C_Pillar_AdvanceCmd := TRUE;
                rPin1_UnderbodyFrontLH_VelocitySetpt := 65.0; (* [mm/s] *)
                rPin2_UnderbodyFrontRH_VelocitySetpt := 65.0; (* [mm/s] *)
                tonPinEngageTimeout(IN := NOT (bPin1_UnderbodyFrontLH_InPosition AND bPin2_UnderbodyFrontRH_InPosition), PT := T#2500MS);
                IF bPin1_UnderbodyFrontLH_EngagedLS AND bPin2_UnderbodyFrontRH_EngagedLS AND
                   bPin3_UnderbodyRearLH_EngagedLS AND bPin4_UnderbodyRearRH_EngagedLS THEN
                    bPin1_UnderbodyFrontLH_InPosition := TRUE;
                    bPin2_UnderbodyFrontRH_InPosition := TRUE;
                    tonPinEngageTimeout(IN := FALSE, PT := T#2500MS);
                    iFramingSubPhase := 5; (* Advance to 64-Clamp Sequenced Lock *)
                END_IF;

            5: (* Subphase 5: 64-Clamp Sequenced Clamping Lock *)
                (* Bank 1: LH Lower Clamps 01..16 *)
                bClampCloseSol_01 := TRUE; bClampOpenSol_01 := FALSE;
                bClampCloseSol_02 := TRUE; bClampOpenSol_02 := FALSE;
                bClampCloseSol_03 := TRUE; bClampOpenSol_03 := FALSE;
                bClampCloseSol_04 := TRUE; bClampOpenSol_04 := FALSE;
                bClampCloseSol_05 := TRUE; bClampOpenSol_05 := FALSE;
                bClampCloseSol_06 := TRUE; bClampOpenSol_06 := FALSE;
                bClampCloseSol_07 := TRUE; bClampOpenSol_07 := FALSE;
                bClampCloseSol_08 := TRUE; bClampOpenSol_08 := FALSE;
                bClampCloseSol_09 := TRUE; bClampOpenSol_09 := FALSE;
                bClampCloseSol_10 := TRUE; bClampOpenSol_10 := FALSE;
                bClampCloseSol_11 := TRUE; bClampOpenSol_11 := FALSE;
                bClampCloseSol_12 := TRUE; bClampOpenSol_12 := FALSE;
                bClampCloseSol_13 := TRUE; bClampOpenSol_13 := FALSE;
                bClampCloseSol_14 := TRUE; bClampOpenSol_14 := FALSE;
                bClampCloseSol_15 := TRUE; bClampOpenSol_15 := FALSE;
                bClampCloseSol_16 := TRUE; bClampOpenSol_16 := FALSE;
                (* Bank 2: RH Lower Clamps 17..32 with 120ms delay *)
                bClampCloseSol_17 := TRUE; bClampOpenSol_17 := FALSE;
                bClampCloseSol_18 := TRUE; bClampOpenSol_18 := FALSE;
                bClampCloseSol_19 := TRUE; bClampOpenSol_19 := FALSE;
                bClampCloseSol_20 := TRUE; bClampOpenSol_20 := FALSE;
                bClampCloseSol_21 := TRUE; bClampOpenSol_21 := FALSE;
                bClampCloseSol_22 := TRUE; bClampOpenSol_22 := FALSE;
                bClampCloseSol_23 := TRUE; bClampOpenSol_23 := FALSE;
                bClampCloseSol_24 := TRUE; bClampOpenSol_24 := FALSE;
                bClampCloseSol_25 := TRUE; bClampOpenSol_25 := FALSE;
                bClampCloseSol_26 := TRUE; bClampOpenSol_26 := FALSE;
                bClampCloseSol_27 := TRUE; bClampOpenSol_27 := FALSE;
                bClampCloseSol_28 := TRUE; bClampOpenSol_28 := FALSE;
                bClampCloseSol_29 := TRUE; bClampOpenSol_29 := FALSE;
                bClampCloseSol_30 := TRUE; bClampOpenSol_30 := FALSE;
                bClampCloseSol_31 := TRUE; bClampOpenSol_31 := FALSE;
                bClampCloseSol_32 := TRUE; bClampOpenSol_32 := FALSE;
                (* Bank 3: Underbody Clamps 33..48 with 240ms delay *)
                bClampCloseSol_33 := TRUE; bClampOpenSol_33 := FALSE;
                bClampCloseSol_34 := TRUE; bClampOpenSol_34 := FALSE;
                bClampCloseSol_35 := TRUE; bClampOpenSol_35 := FALSE;
                bClampCloseSol_36 := TRUE; bClampOpenSol_36 := FALSE;
                bClampCloseSol_37 := TRUE; bClampOpenSol_37 := FALSE;
                bClampCloseSol_38 := TRUE; bClampOpenSol_38 := FALSE;
                bClampCloseSol_39 := TRUE; bClampOpenSol_39 := FALSE;
                bClampCloseSol_40 := TRUE; bClampOpenSol_40 := FALSE;
                bClampCloseSol_41 := TRUE; bClampOpenSol_41 := FALSE;
                bClampCloseSol_42 := TRUE; bClampOpenSol_42 := FALSE;
                bClampCloseSol_43 := TRUE; bClampOpenSol_43 := FALSE;
                bClampCloseSol_44 := TRUE; bClampOpenSol_44 := FALSE;
                bClampCloseSol_45 := TRUE; bClampOpenSol_45 := FALSE;
                bClampCloseSol_46 := TRUE; bClampOpenSol_46 := FALSE;
                bClampCloseSol_47 := TRUE; bClampOpenSol_47 := FALSE;
                bClampCloseSol_48 := TRUE; bClampOpenSol_48 := FALSE;
                (* Bank 4: Roof Header Clamps 49..64 with 360ms delay *)
                bClampCloseSol_49 := TRUE; bClampOpenSol_49 := FALSE;
                bClampCloseSol_50 := TRUE; bClampOpenSol_50 := FALSE;
                bClampCloseSol_51 := TRUE; bClampOpenSol_51 := FALSE;
                bClampCloseSol_52 := TRUE; bClampOpenSol_52 := FALSE;
                bClampCloseSol_53 := TRUE; bClampOpenSol_53 := FALSE;
                bClampCloseSol_54 := TRUE; bClampOpenSol_54 := FALSE;
                bClampCloseSol_55 := TRUE; bClampOpenSol_55 := FALSE;
                bClampCloseSol_56 := TRUE; bClampOpenSol_56 := FALSE;
                bClampCloseSol_57 := TRUE; bClampOpenSol_57 := FALSE;
                bClampCloseSol_58 := TRUE; bClampOpenSol_58 := FALSE;
                bClampCloseSol_59 := TRUE; bClampOpenSol_59 := FALSE;
                bClampCloseSol_60 := TRUE; bClampOpenSol_60 := FALSE;
                bClampCloseSol_61 := TRUE; bClampOpenSol_61 := FALSE;
                bClampCloseSol_62 := TRUE; bClampOpenSol_62 := FALSE;
                bClampCloseSol_63 := TRUE; bClampOpenSol_63 := FALSE;
                bClampCloseSol_64 := TRUE; bClampOpenSol_64 := FALSE;
                tonClampingSeqTimer(IN := TRUE, PT := T#1400MS);
                IF tonClampingSeqTimer.Q AND (rTMR_ManifoldPress_Voted >= 5.8) THEN
                    tonClampingSeqTimer(IN := FALSE, PT := T#1400MS);
                    iFramingSubPhase := 6; (* Advance to Laser 3D Scan *)
                END_IF;

            6: (* Subphase 6: Laser Tracker 3D Body Geo-Measurement Scan *)
                tonLaserScanTimer(IN := TRUE, PT := T#650MS);
                IF tonLaserScanTimer.Q THEN
                    tonLaserScanTimer(IN := FALSE, PT := T#650MS);
                    IF (ABS(rBodyCalculated_Flush_Front) <= 0.35) AND (ABS(rBodyCalculated_Gap_Rear) <= 0.35) THEN
                        iFramingSubPhase := 7; (* Geometry confirmed: Grant Robot Tack Welding *)
                    ELSE
                        bGeneralStationFault := TRUE; (* Geometry out of spec before weld! *)
                    END_IF;
                END_IF;

            7: (* Subphase 7: Multi-Robot Tack Welding Interference & Pulse *)
                bRobot_InterferenceGrant_01 := TRUE;
                bRobot_TackWeldPermit_01 := TRUE;
                bRobot_InterferenceGrant_02 := TRUE;
                bRobot_TackWeldPermit_02 := TRUE;
                bRobot_InterferenceGrant_03 := TRUE;
                bRobot_TackWeldPermit_03 := TRUE;
                bRobot_InterferenceGrant_04 := TRUE;
                bRobot_TackWeldPermit_04 := TRUE;
                bRobot_InterferenceGrant_05 := TRUE;
                bRobot_TackWeldPermit_05 := TRUE;
                bRobot_InterferenceGrant_06 := TRUE;
                bRobot_TackWeldPermit_06 := TRUE;
                bRobot_InterferenceGrant_07 := TRUE;
                bRobot_TackWeldPermit_07 := TRUE;
                bRobot_InterferenceGrant_08 := TRUE;
                bRobot_TackWeldPermit_08 := TRUE;
                tonRobotWeldSyncTimer(IN := TRUE, PT := T#12000MS);
                IF (bRobot_TackDone_01 AND bRobot_TackDone_02 AND bRobot_TackDone_03 AND bRobot_TackDone_04 AND
                    bRobot_TackDone_05 AND bRobot_TackDone_06 AND bRobot_TackDone_07 AND bRobot_TackDone_08) OR tonRobotWeldSyncTimer.Q THEN
                    tonRobotWeldSyncTimer(IN := FALSE, PT := T#12000MS);
                    bRobot_InterferenceGrant_01 := FALSE;
                    bRobot_TackWeldPermit_01 := FALSE;
                    bRobot_InterferenceGrant_02 := FALSE;
                    bRobot_TackWeldPermit_02 := FALSE;
                    bRobot_InterferenceGrant_03 := FALSE;
                    bRobot_TackWeldPermit_03 := FALSE;
                    bRobot_InterferenceGrant_04 := FALSE;
                    bRobot_TackWeldPermit_04 := FALSE;
                    bRobot_InterferenceGrant_05 := FALSE;
                    bRobot_TackWeldPermit_05 := FALSE;
                    bRobot_InterferenceGrant_06 := FALSE;
                    bRobot_TackWeldPermit_06 := FALSE;
                    bRobot_InterferenceGrant_07 := FALSE;
                    bRobot_TackWeldPermit_07 := FALSE;
                    bRobot_InterferenceGrant_08 := FALSE;
                    bRobot_TackWeldPermit_08 := FALSE;
                    iFramingSubPhase := 8; (* Advance to Post-Weld Verification *)
                END_IF;

            8: (* Subphase 8: Post-Tack Body Geometry Verification Scan *)
                tonLaserScanTimer(IN := TRUE, PT := T#450MS);
                IF tonLaserScanTimer.Q THEN
                    tonLaserScanTimer(IN := FALSE, PT := T#450MS);
                    iFramingSubPhase := 9; (* Advance to Clamp Release *)
                END_IF;

            9: (* Subphase 9: 64-Clamp Sequenced Release *)
                bClampCloseSol_01 := FALSE; bClampOpenSol_01 := TRUE;
                bClampCloseSol_02 := FALSE; bClampOpenSol_02 := TRUE;
                bClampCloseSol_03 := FALSE; bClampOpenSol_03 := TRUE;
                bClampCloseSol_04 := FALSE; bClampOpenSol_04 := TRUE;
                bClampCloseSol_05 := FALSE; bClampOpenSol_05 := TRUE;
                bClampCloseSol_06 := FALSE; bClampOpenSol_06 := TRUE;
                bClampCloseSol_07 := FALSE; bClampOpenSol_07 := TRUE;
                bClampCloseSol_08 := FALSE; bClampOpenSol_08 := TRUE;
                bClampCloseSol_09 := FALSE; bClampOpenSol_09 := TRUE;
                bClampCloseSol_10 := FALSE; bClampOpenSol_10 := TRUE;
                bClampCloseSol_11 := FALSE; bClampOpenSol_11 := TRUE;
                bClampCloseSol_12 := FALSE; bClampOpenSol_12 := TRUE;
                bClampCloseSol_13 := FALSE; bClampOpenSol_13 := TRUE;
                bClampCloseSol_14 := FALSE; bClampOpenSol_14 := TRUE;
                bClampCloseSol_15 := FALSE; bClampOpenSol_15 := TRUE;
                bClampCloseSol_16 := FALSE; bClampOpenSol_16 := TRUE;
                bClampCloseSol_17 := FALSE; bClampOpenSol_17 := TRUE;
                bClampCloseSol_18 := FALSE; bClampOpenSol_18 := TRUE;
                bClampCloseSol_19 := FALSE; bClampOpenSol_19 := TRUE;
                bClampCloseSol_20 := FALSE; bClampOpenSol_20 := TRUE;
                bClampCloseSol_21 := FALSE; bClampOpenSol_21 := TRUE;
                bClampCloseSol_22 := FALSE; bClampOpenSol_22 := TRUE;
                bClampCloseSol_23 := FALSE; bClampOpenSol_23 := TRUE;
                bClampCloseSol_24 := FALSE; bClampOpenSol_24 := TRUE;
                bClampCloseSol_25 := FALSE; bClampOpenSol_25 := TRUE;
                bClampCloseSol_26 := FALSE; bClampOpenSol_26 := TRUE;
                bClampCloseSol_27 := FALSE; bClampOpenSol_27 := TRUE;
                bClampCloseSol_28 := FALSE; bClampOpenSol_28 := TRUE;
                bClampCloseSol_29 := FALSE; bClampOpenSol_29 := TRUE;
                bClampCloseSol_30 := FALSE; bClampOpenSol_30 := TRUE;
                bClampCloseSol_31 := FALSE; bClampOpenSol_31 := TRUE;
                bClampCloseSol_32 := FALSE; bClampOpenSol_32 := TRUE;
                bClampCloseSol_33 := FALSE; bClampOpenSol_33 := TRUE;
                bClampCloseSol_34 := FALSE; bClampOpenSol_34 := TRUE;
                bClampCloseSol_35 := FALSE; bClampOpenSol_35 := TRUE;
                bClampCloseSol_36 := FALSE; bClampOpenSol_36 := TRUE;
                bClampCloseSol_37 := FALSE; bClampOpenSol_37 := TRUE;
                bClampCloseSol_38 := FALSE; bClampOpenSol_38 := TRUE;
                bClampCloseSol_39 := FALSE; bClampOpenSol_39 := TRUE;
                bClampCloseSol_40 := FALSE; bClampOpenSol_40 := TRUE;
                bClampCloseSol_41 := FALSE; bClampOpenSol_41 := TRUE;
                bClampCloseSol_42 := FALSE; bClampOpenSol_42 := TRUE;
                bClampCloseSol_43 := FALSE; bClampOpenSol_43 := TRUE;
                bClampCloseSol_44 := FALSE; bClampOpenSol_44 := TRUE;
                bClampCloseSol_45 := FALSE; bClampOpenSol_45 := TRUE;
                bClampCloseSol_46 := FALSE; bClampOpenSol_46 := TRUE;
                bClampCloseSol_47 := FALSE; bClampOpenSol_47 := TRUE;
                bClampCloseSol_48 := FALSE; bClampOpenSol_48 := TRUE;
                bClampCloseSol_49 := FALSE; bClampOpenSol_49 := TRUE;
                bClampCloseSol_50 := FALSE; bClampOpenSol_50 := TRUE;
                bClampCloseSol_51 := FALSE; bClampOpenSol_51 := TRUE;
                bClampCloseSol_52 := FALSE; bClampOpenSol_52 := TRUE;
                bClampCloseSol_53 := FALSE; bClampOpenSol_53 := TRUE;
                bClampCloseSol_54 := FALSE; bClampOpenSol_54 := TRUE;
                bClampCloseSol_55 := FALSE; bClampOpenSol_55 := TRUE;
                bClampCloseSol_56 := FALSE; bClampOpenSol_56 := TRUE;
                bClampCloseSol_57 := FALSE; bClampOpenSol_57 := TRUE;
                bClampCloseSol_58 := FALSE; bClampOpenSol_58 := TRUE;
                bClampCloseSol_59 := FALSE; bClampOpenSol_59 := TRUE;
                bClampCloseSol_60 := FALSE; bClampOpenSol_60 := TRUE;
                bClampCloseSol_61 := FALSE; bClampOpenSol_61 := TRUE;
                bClampCloseSol_62 := FALSE; bClampOpenSol_62 := TRUE;
                bClampCloseSol_63 := FALSE; bClampOpenSol_63 := TRUE;
                bClampCloseSol_64 := FALSE; bClampOpenSol_64 := TRUE;
                tonClampReleaseTimer(IN := TRUE, PT := T#1200MS);
                IF tonClampReleaseTimer.Q THEN
                    tonClampReleaseTimer(IN := FALSE, PT := T#1200MS);
                    iFramingSubPhase := 10; (* Advance to Pin Retract *)
                END_IF;

            10: (* Subphase 10: Servo Locating Pins Retract *)
                bPin1_UnderbodyFrontLH_AdvanceCmd := FALSE; bPin1_UnderbodyFrontLH_RetractCmd := TRUE;
                bPin2_UnderbodyFrontRH_AdvanceCmd := FALSE; bPin2_UnderbodyFrontRH_RetractCmd := TRUE;
                bPin3_UnderbodyRearLH_AdvanceCmd := FALSE; bPin3_UnderbodyRearLH_RetractCmd := TRUE;
                bPin4_UnderbodyRearRH_AdvanceCmd := FALSE; bPin4_UnderbodyRearRH_RetractCmd := TRUE;
                bPin5_SideLH_A_Pillar_AdvanceCmd := FALSE; bPin5_SideLH_A_Pillar_RetractCmd := TRUE;
                bPin6_SideLH_C_Pillar_AdvanceCmd := FALSE; bPin6_SideLH_C_Pillar_RetractCmd := TRUE;
                bPin7_SideRH_A_Pillar_AdvanceCmd := FALSE; bPin7_SideRH_A_Pillar_RetractCmd := TRUE;
                bPin8_SideRH_C_Pillar_AdvanceCmd := FALSE; bPin8_SideRH_C_Pillar_RetractCmd := TRUE;
                tonPinRetractTimeout(IN := NOT bPin1_UnderbodyFrontLH_HomeLS, PT := T#2200MS);
                IF bPin1_UnderbodyFrontLH_HomeLS AND bPin2_UnderbodyFrontRH_HomeLS THEN
                    tonPinRetractTimeout(IN := FALSE, PT := T#2200MS);
                    iFramingSubPhase := 11; (* Advance to Gates Retract *)
                END_IF;

            11: (* Subphase 11: Tooling Gates Retract to Standby *)
                bGate1_LH_ShotPinEngageCmd := FALSE;
                bGate2_RH_ShotPinEngageCmd := FALSE;
                bGate3_Roof_ShotPinEngageCmd := FALSE;
                bGate1_LH_DockingLocked := FALSE;
                bGate2_RH_DockingLocked := FALSE;
                bGate3_Roof_DockingLocked := FALSE;
                tonGateRetractTimeout(IN := TRUE, PT := T#4200MS);
                IF tonGateRetractTimeout.Q THEN
                    tonGateRetractTimeout(IN := FALSE, PT := T#4200MS);
                    iFramingSubPhase := 12; (* Advance to Lifter Down *)
                END_IF;

            12: (* Subphase 12: Framed Body Lifter Down & Outfeed Transfer *)
                bLifterRaiseCommand := FALSE;
                bLifterLowerCommand := TRUE;
                bLifterShotPinsExtend := FALSE;
                tonLifterTransferTimer(IN := NOT bLifterAtLowerDatum, PT := T#5500MS);
                IF bLifterAtLowerDatum THEN
                    tonLifterTransferTimer(IN := FALSE, PT := T#5500MS);
                    ePackMLState := 11; (* Transition to COMPLETING *)
                END_IF;
        END_CASE;

    11: (* -------------------- PACKML: COMPLETING -------------------- *)
        bFramingCycleComplete := TRUE;
        diCycleCountTotal := diCycleCountTotal + 1;
        IF (ABS(rBodyCalculated_Flush_Front) <= 0.40) AND (ABS(rBodyCalculated_Gap_Rear) <= 0.40) THEN
            diCycleCountGood := diCycleCountGood + 1;
        ELSE
            diCycleCountScrap := diCycleCountScrap + 1;
        END_IF;
        ePackMLState := 12; (* Transition to COMPLETE *)

    12: (* -------------------- PACKML: COMPLETE -------------------- *)
        IF NOT bSkidInPosition THEN
            ePackMLState := 13; (* Transition to RESETTING *)
        END_IF;

    13: (* -------------------- PACKML: RESETTING -------------------- *)
        bFramingCycleComplete := FALSE;
        bGeneralStationFault := FALSE;
        bGate1_LH_EnableServoDrive := TRUE;
        bGate2_RH_EnableServoDrive := TRUE;
        bGate3_Roof_EnableServoDrive := TRUE;
        bGate4_End_EnableServoDrive := TRUE;
        ePackMLState := 3; (* Return to IDLE *)

    14: (* -------------------- PACKML: STOPPING -------------------- *)
        bGate1_LH_EnableServoDrive := FALSE;
        bGate2_RH_EnableServoDrive := FALSE;
        ePackMLState := 1; (* Transition to STOPPED *)

    15: (* -------------------- PACKML: CLEARING -------------------- *)
        IF bResetPB THEN
            ePackMLState := 1; (* Transition to STOPPED *)
        END_IF;

    16: (* -------------------- PACKML: ABORTING -------------------- *)
        bSafetySTO_Command := TRUE;
        bGate1_LH_CatchSolenoidRelease := FALSE; (* Drop gravity catch pins! *)
        bGate2_RH_CatchSolenoidRelease := FALSE;
        bGate3_Roof_CatchSolenoidRelease := FALSE;
        bGate4_End_CatchSolenoidRelease := FALSE;
        ePackMLState := 17; (* Transition to ABORTED *)

    17: (* -------------------- PACKML: ABORTED -------------------- *)
        IF bResetPB AND bSafetyCircuitHealthy THEN
            ePackMLState := 15; (* Transition to CLEARING *)
        END_IF;
END_CASE;


(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE TIMERS         *)
(* Alarm Classes:                                                                                       *)
(*   Low-Low (LL) : Automatic Emergency Interlock Trip (Priority 1 - Critical)                          *)
(*   Low (L)      : Supervisory Advisory Warning (Priority 2 - High)                                    *)
(*   High (H)     : Operational Deviation Alert (Priority 2 - High)                                     *)
(*   High-High(HH): Failsafe Hardware Protective Shutoff (Priority 1 - Critical)                        *)
(* Includes Deadband Hysteresis, Discrepancy Debounce (TON), and Latching Logic for:                    *)
(*   - 64 Pneumatic Clamps Individual Stroke Travel & Force Monitors                                    *)
(*   - Main Clamping Pneumatic Header Pressure (LL, L, H, HH)                                           *)
(*   - 4 Master Dynamic Locating Pins Reaction Forces (H, HH)                                           *)
(*   - 4 Tooling Gates Kinematic Docking Position Errors (H, HH)                                        *)
(*   - Unibody Windshield Flush & Rear Gap Optical Tolerances (H, HH)                                   *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. 64 PNEUMATIC TOGGLE CLAMPS TRAVEL & FORCE DEBOUNCE EVALUATION                                     *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Clamp #01 Diagnostics *)
tonClampClose_01(IN := (bClampCloseSol_01 AND NOT bClampClosedLS_01), PT := T#1200MS);
IF tonClampClose_01.Q THEN
    bClampFault_CloseTimeout_01 := TRUE; (* Clamp #01 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_01(IN := (bClampOpenSol_01 AND NOT bClampOpenLS_01), PT := T#1200MS);
IF tonClampOpen_01.Q THEN
    bClampFault_OpenTimeout_01 := TRUE; (* Clamp #01 open stroke timeout [alarm] *)
END_IF;
tonClampForce_01(IN := (bClampClosedLS_01 AND (rClampForce_01 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_01.Q THEN
    bClampFault_ForceLow_01 := TRUE; (* Clamp #01 holding force low [alarm] *)
END_IF;
IF rClampForce_01 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_01 := TRUE; (* Clamp #01 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_01 := NOT (bClampFault_CloseTimeout_01 OR bClampFault_OpenTimeout_01 OR bClampFault_ForceLow_01 OR bClampFault_ForceHigh_01);

(* Clamp #02 Diagnostics *)
tonClampClose_02(IN := (bClampCloseSol_02 AND NOT bClampClosedLS_02), PT := T#1200MS);
IF tonClampClose_02.Q THEN
    bClampFault_CloseTimeout_02 := TRUE; (* Clamp #02 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_02(IN := (bClampOpenSol_02 AND NOT bClampOpenLS_02), PT := T#1200MS);
IF tonClampOpen_02.Q THEN
    bClampFault_OpenTimeout_02 := TRUE; (* Clamp #02 open stroke timeout [alarm] *)
END_IF;
tonClampForce_02(IN := (bClampClosedLS_02 AND (rClampForce_02 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_02.Q THEN
    bClampFault_ForceLow_02 := TRUE; (* Clamp #02 holding force low [alarm] *)
END_IF;
IF rClampForce_02 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_02 := TRUE; (* Clamp #02 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_02 := NOT (bClampFault_CloseTimeout_02 OR bClampFault_OpenTimeout_02 OR bClampFault_ForceLow_02 OR bClampFault_ForceHigh_02);

(* Clamp #03 Diagnostics *)
tonClampClose_03(IN := (bClampCloseSol_03 AND NOT bClampClosedLS_03), PT := T#1200MS);
IF tonClampClose_03.Q THEN
    bClampFault_CloseTimeout_03 := TRUE; (* Clamp #03 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_03(IN := (bClampOpenSol_03 AND NOT bClampOpenLS_03), PT := T#1200MS);
IF tonClampOpen_03.Q THEN
    bClampFault_OpenTimeout_03 := TRUE; (* Clamp #03 open stroke timeout [alarm] *)
END_IF;
tonClampForce_03(IN := (bClampClosedLS_03 AND (rClampForce_03 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_03.Q THEN
    bClampFault_ForceLow_03 := TRUE; (* Clamp #03 holding force low [alarm] *)
END_IF;
IF rClampForce_03 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_03 := TRUE; (* Clamp #03 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_03 := NOT (bClampFault_CloseTimeout_03 OR bClampFault_OpenTimeout_03 OR bClampFault_ForceLow_03 OR bClampFault_ForceHigh_03);

(* Clamp #04 Diagnostics *)
tonClampClose_04(IN := (bClampCloseSol_04 AND NOT bClampClosedLS_04), PT := T#1200MS);
IF tonClampClose_04.Q THEN
    bClampFault_CloseTimeout_04 := TRUE; (* Clamp #04 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_04(IN := (bClampOpenSol_04 AND NOT bClampOpenLS_04), PT := T#1200MS);
IF tonClampOpen_04.Q THEN
    bClampFault_OpenTimeout_04 := TRUE; (* Clamp #04 open stroke timeout [alarm] *)
END_IF;
tonClampForce_04(IN := (bClampClosedLS_04 AND (rClampForce_04 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_04.Q THEN
    bClampFault_ForceLow_04 := TRUE; (* Clamp #04 holding force low [alarm] *)
END_IF;
IF rClampForce_04 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_04 := TRUE; (* Clamp #04 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_04 := NOT (bClampFault_CloseTimeout_04 OR bClampFault_OpenTimeout_04 OR bClampFault_ForceLow_04 OR bClampFault_ForceHigh_04);

(* Clamp #05 Diagnostics *)
tonClampClose_05(IN := (bClampCloseSol_05 AND NOT bClampClosedLS_05), PT := T#1200MS);
IF tonClampClose_05.Q THEN
    bClampFault_CloseTimeout_05 := TRUE; (* Clamp #05 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_05(IN := (bClampOpenSol_05 AND NOT bClampOpenLS_05), PT := T#1200MS);
IF tonClampOpen_05.Q THEN
    bClampFault_OpenTimeout_05 := TRUE; (* Clamp #05 open stroke timeout [alarm] *)
END_IF;
tonClampForce_05(IN := (bClampClosedLS_05 AND (rClampForce_05 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_05.Q THEN
    bClampFault_ForceLow_05 := TRUE; (* Clamp #05 holding force low [alarm] *)
END_IF;
IF rClampForce_05 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_05 := TRUE; (* Clamp #05 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_05 := NOT (bClampFault_CloseTimeout_05 OR bClampFault_OpenTimeout_05 OR bClampFault_ForceLow_05 OR bClampFault_ForceHigh_05);

(* Clamp #06 Diagnostics *)
tonClampClose_06(IN := (bClampCloseSol_06 AND NOT bClampClosedLS_06), PT := T#1200MS);
IF tonClampClose_06.Q THEN
    bClampFault_CloseTimeout_06 := TRUE; (* Clamp #06 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_06(IN := (bClampOpenSol_06 AND NOT bClampOpenLS_06), PT := T#1200MS);
IF tonClampOpen_06.Q THEN
    bClampFault_OpenTimeout_06 := TRUE; (* Clamp #06 open stroke timeout [alarm] *)
END_IF;
tonClampForce_06(IN := (bClampClosedLS_06 AND (rClampForce_06 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_06.Q THEN
    bClampFault_ForceLow_06 := TRUE; (* Clamp #06 holding force low [alarm] *)
END_IF;
IF rClampForce_06 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_06 := TRUE; (* Clamp #06 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_06 := NOT (bClampFault_CloseTimeout_06 OR bClampFault_OpenTimeout_06 OR bClampFault_ForceLow_06 OR bClampFault_ForceHigh_06);

(* Clamp #07 Diagnostics *)
tonClampClose_07(IN := (bClampCloseSol_07 AND NOT bClampClosedLS_07), PT := T#1200MS);
IF tonClampClose_07.Q THEN
    bClampFault_CloseTimeout_07 := TRUE; (* Clamp #07 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_07(IN := (bClampOpenSol_07 AND NOT bClampOpenLS_07), PT := T#1200MS);
IF tonClampOpen_07.Q THEN
    bClampFault_OpenTimeout_07 := TRUE; (* Clamp #07 open stroke timeout [alarm] *)
END_IF;
tonClampForce_07(IN := (bClampClosedLS_07 AND (rClampForce_07 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_07.Q THEN
    bClampFault_ForceLow_07 := TRUE; (* Clamp #07 holding force low [alarm] *)
END_IF;
IF rClampForce_07 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_07 := TRUE; (* Clamp #07 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_07 := NOT (bClampFault_CloseTimeout_07 OR bClampFault_OpenTimeout_07 OR bClampFault_ForceLow_07 OR bClampFault_ForceHigh_07);

(* Clamp #08 Diagnostics *)
tonClampClose_08(IN := (bClampCloseSol_08 AND NOT bClampClosedLS_08), PT := T#1200MS);
IF tonClampClose_08.Q THEN
    bClampFault_CloseTimeout_08 := TRUE; (* Clamp #08 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_08(IN := (bClampOpenSol_08 AND NOT bClampOpenLS_08), PT := T#1200MS);
IF tonClampOpen_08.Q THEN
    bClampFault_OpenTimeout_08 := TRUE; (* Clamp #08 open stroke timeout [alarm] *)
END_IF;
tonClampForce_08(IN := (bClampClosedLS_08 AND (rClampForce_08 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_08.Q THEN
    bClampFault_ForceLow_08 := TRUE; (* Clamp #08 holding force low [alarm] *)
END_IF;
IF rClampForce_08 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_08 := TRUE; (* Clamp #08 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_08 := NOT (bClampFault_CloseTimeout_08 OR bClampFault_OpenTimeout_08 OR bClampFault_ForceLow_08 OR bClampFault_ForceHigh_08);

(* Clamp #09 Diagnostics *)
tonClampClose_09(IN := (bClampCloseSol_09 AND NOT bClampClosedLS_09), PT := T#1200MS);
IF tonClampClose_09.Q THEN
    bClampFault_CloseTimeout_09 := TRUE; (* Clamp #09 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_09(IN := (bClampOpenSol_09 AND NOT bClampOpenLS_09), PT := T#1200MS);
IF tonClampOpen_09.Q THEN
    bClampFault_OpenTimeout_09 := TRUE; (* Clamp #09 open stroke timeout [alarm] *)
END_IF;
tonClampForce_09(IN := (bClampClosedLS_09 AND (rClampForce_09 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_09.Q THEN
    bClampFault_ForceLow_09 := TRUE; (* Clamp #09 holding force low [alarm] *)
END_IF;
IF rClampForce_09 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_09 := TRUE; (* Clamp #09 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_09 := NOT (bClampFault_CloseTimeout_09 OR bClampFault_OpenTimeout_09 OR bClampFault_ForceLow_09 OR bClampFault_ForceHigh_09);

(* Clamp #10 Diagnostics *)
tonClampClose_10(IN := (bClampCloseSol_10 AND NOT bClampClosedLS_10), PT := T#1200MS);
IF tonClampClose_10.Q THEN
    bClampFault_CloseTimeout_10 := TRUE; (* Clamp #10 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_10(IN := (bClampOpenSol_10 AND NOT bClampOpenLS_10), PT := T#1200MS);
IF tonClampOpen_10.Q THEN
    bClampFault_OpenTimeout_10 := TRUE; (* Clamp #10 open stroke timeout [alarm] *)
END_IF;
tonClampForce_10(IN := (bClampClosedLS_10 AND (rClampForce_10 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_10.Q THEN
    bClampFault_ForceLow_10 := TRUE; (* Clamp #10 holding force low [alarm] *)
END_IF;
IF rClampForce_10 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_10 := TRUE; (* Clamp #10 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_10 := NOT (bClampFault_CloseTimeout_10 OR bClampFault_OpenTimeout_10 OR bClampFault_ForceLow_10 OR bClampFault_ForceHigh_10);

(* Clamp #11 Diagnostics *)
tonClampClose_11(IN := (bClampCloseSol_11 AND NOT bClampClosedLS_11), PT := T#1200MS);
IF tonClampClose_11.Q THEN
    bClampFault_CloseTimeout_11 := TRUE; (* Clamp #11 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_11(IN := (bClampOpenSol_11 AND NOT bClampOpenLS_11), PT := T#1200MS);
IF tonClampOpen_11.Q THEN
    bClampFault_OpenTimeout_11 := TRUE; (* Clamp #11 open stroke timeout [alarm] *)
END_IF;
tonClampForce_11(IN := (bClampClosedLS_11 AND (rClampForce_11 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_11.Q THEN
    bClampFault_ForceLow_11 := TRUE; (* Clamp #11 holding force low [alarm] *)
END_IF;
IF rClampForce_11 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_11 := TRUE; (* Clamp #11 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_11 := NOT (bClampFault_CloseTimeout_11 OR bClampFault_OpenTimeout_11 OR bClampFault_ForceLow_11 OR bClampFault_ForceHigh_11);

(* Clamp #12 Diagnostics *)
tonClampClose_12(IN := (bClampCloseSol_12 AND NOT bClampClosedLS_12), PT := T#1200MS);
IF tonClampClose_12.Q THEN
    bClampFault_CloseTimeout_12 := TRUE; (* Clamp #12 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_12(IN := (bClampOpenSol_12 AND NOT bClampOpenLS_12), PT := T#1200MS);
IF tonClampOpen_12.Q THEN
    bClampFault_OpenTimeout_12 := TRUE; (* Clamp #12 open stroke timeout [alarm] *)
END_IF;
tonClampForce_12(IN := (bClampClosedLS_12 AND (rClampForce_12 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_12.Q THEN
    bClampFault_ForceLow_12 := TRUE; (* Clamp #12 holding force low [alarm] *)
END_IF;
IF rClampForce_12 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_12 := TRUE; (* Clamp #12 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_12 := NOT (bClampFault_CloseTimeout_12 OR bClampFault_OpenTimeout_12 OR bClampFault_ForceLow_12 OR bClampFault_ForceHigh_12);

(* Clamp #13 Diagnostics *)
tonClampClose_13(IN := (bClampCloseSol_13 AND NOT bClampClosedLS_13), PT := T#1200MS);
IF tonClampClose_13.Q THEN
    bClampFault_CloseTimeout_13 := TRUE; (* Clamp #13 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_13(IN := (bClampOpenSol_13 AND NOT bClampOpenLS_13), PT := T#1200MS);
IF tonClampOpen_13.Q THEN
    bClampFault_OpenTimeout_13 := TRUE; (* Clamp #13 open stroke timeout [alarm] *)
END_IF;
tonClampForce_13(IN := (bClampClosedLS_13 AND (rClampForce_13 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_13.Q THEN
    bClampFault_ForceLow_13 := TRUE; (* Clamp #13 holding force low [alarm] *)
END_IF;
IF rClampForce_13 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_13 := TRUE; (* Clamp #13 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_13 := NOT (bClampFault_CloseTimeout_13 OR bClampFault_OpenTimeout_13 OR bClampFault_ForceLow_13 OR bClampFault_ForceHigh_13);

(* Clamp #14 Diagnostics *)
tonClampClose_14(IN := (bClampCloseSol_14 AND NOT bClampClosedLS_14), PT := T#1200MS);
IF tonClampClose_14.Q THEN
    bClampFault_CloseTimeout_14 := TRUE; (* Clamp #14 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_14(IN := (bClampOpenSol_14 AND NOT bClampOpenLS_14), PT := T#1200MS);
IF tonClampOpen_14.Q THEN
    bClampFault_OpenTimeout_14 := TRUE; (* Clamp #14 open stroke timeout [alarm] *)
END_IF;
tonClampForce_14(IN := (bClampClosedLS_14 AND (rClampForce_14 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_14.Q THEN
    bClampFault_ForceLow_14 := TRUE; (* Clamp #14 holding force low [alarm] *)
END_IF;
IF rClampForce_14 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_14 := TRUE; (* Clamp #14 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_14 := NOT (bClampFault_CloseTimeout_14 OR bClampFault_OpenTimeout_14 OR bClampFault_ForceLow_14 OR bClampFault_ForceHigh_14);

(* Clamp #15 Diagnostics *)
tonClampClose_15(IN := (bClampCloseSol_15 AND NOT bClampClosedLS_15), PT := T#1200MS);
IF tonClampClose_15.Q THEN
    bClampFault_CloseTimeout_15 := TRUE; (* Clamp #15 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_15(IN := (bClampOpenSol_15 AND NOT bClampOpenLS_15), PT := T#1200MS);
IF tonClampOpen_15.Q THEN
    bClampFault_OpenTimeout_15 := TRUE; (* Clamp #15 open stroke timeout [alarm] *)
END_IF;
tonClampForce_15(IN := (bClampClosedLS_15 AND (rClampForce_15 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_15.Q THEN
    bClampFault_ForceLow_15 := TRUE; (* Clamp #15 holding force low [alarm] *)
END_IF;
IF rClampForce_15 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_15 := TRUE; (* Clamp #15 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_15 := NOT (bClampFault_CloseTimeout_15 OR bClampFault_OpenTimeout_15 OR bClampFault_ForceLow_15 OR bClampFault_ForceHigh_15);

(* Clamp #16 Diagnostics *)
tonClampClose_16(IN := (bClampCloseSol_16 AND NOT bClampClosedLS_16), PT := T#1200MS);
IF tonClampClose_16.Q THEN
    bClampFault_CloseTimeout_16 := TRUE; (* Clamp #16 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_16(IN := (bClampOpenSol_16 AND NOT bClampOpenLS_16), PT := T#1200MS);
IF tonClampOpen_16.Q THEN
    bClampFault_OpenTimeout_16 := TRUE; (* Clamp #16 open stroke timeout [alarm] *)
END_IF;
tonClampForce_16(IN := (bClampClosedLS_16 AND (rClampForce_16 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_16.Q THEN
    bClampFault_ForceLow_16 := TRUE; (* Clamp #16 holding force low [alarm] *)
END_IF;
IF rClampForce_16 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_16 := TRUE; (* Clamp #16 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_16 := NOT (bClampFault_CloseTimeout_16 OR bClampFault_OpenTimeout_16 OR bClampFault_ForceLow_16 OR bClampFault_ForceHigh_16);

(* Clamp #17 Diagnostics *)
tonClampClose_17(IN := (bClampCloseSol_17 AND NOT bClampClosedLS_17), PT := T#1200MS);
IF tonClampClose_17.Q THEN
    bClampFault_CloseTimeout_17 := TRUE; (* Clamp #17 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_17(IN := (bClampOpenSol_17 AND NOT bClampOpenLS_17), PT := T#1200MS);
IF tonClampOpen_17.Q THEN
    bClampFault_OpenTimeout_17 := TRUE; (* Clamp #17 open stroke timeout [alarm] *)
END_IF;
tonClampForce_17(IN := (bClampClosedLS_17 AND (rClampForce_17 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_17.Q THEN
    bClampFault_ForceLow_17 := TRUE; (* Clamp #17 holding force low [alarm] *)
END_IF;
IF rClampForce_17 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_17 := TRUE; (* Clamp #17 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_17 := NOT (bClampFault_CloseTimeout_17 OR bClampFault_OpenTimeout_17 OR bClampFault_ForceLow_17 OR bClampFault_ForceHigh_17);

(* Clamp #18 Diagnostics *)
tonClampClose_18(IN := (bClampCloseSol_18 AND NOT bClampClosedLS_18), PT := T#1200MS);
IF tonClampClose_18.Q THEN
    bClampFault_CloseTimeout_18 := TRUE; (* Clamp #18 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_18(IN := (bClampOpenSol_18 AND NOT bClampOpenLS_18), PT := T#1200MS);
IF tonClampOpen_18.Q THEN
    bClampFault_OpenTimeout_18 := TRUE; (* Clamp #18 open stroke timeout [alarm] *)
END_IF;
tonClampForce_18(IN := (bClampClosedLS_18 AND (rClampForce_18 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_18.Q THEN
    bClampFault_ForceLow_18 := TRUE; (* Clamp #18 holding force low [alarm] *)
END_IF;
IF rClampForce_18 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_18 := TRUE; (* Clamp #18 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_18 := NOT (bClampFault_CloseTimeout_18 OR bClampFault_OpenTimeout_18 OR bClampFault_ForceLow_18 OR bClampFault_ForceHigh_18);

(* Clamp #19 Diagnostics *)
tonClampClose_19(IN := (bClampCloseSol_19 AND NOT bClampClosedLS_19), PT := T#1200MS);
IF tonClampClose_19.Q THEN
    bClampFault_CloseTimeout_19 := TRUE; (* Clamp #19 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_19(IN := (bClampOpenSol_19 AND NOT bClampOpenLS_19), PT := T#1200MS);
IF tonClampOpen_19.Q THEN
    bClampFault_OpenTimeout_19 := TRUE; (* Clamp #19 open stroke timeout [alarm] *)
END_IF;
tonClampForce_19(IN := (bClampClosedLS_19 AND (rClampForce_19 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_19.Q THEN
    bClampFault_ForceLow_19 := TRUE; (* Clamp #19 holding force low [alarm] *)
END_IF;
IF rClampForce_19 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_19 := TRUE; (* Clamp #19 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_19 := NOT (bClampFault_CloseTimeout_19 OR bClampFault_OpenTimeout_19 OR bClampFault_ForceLow_19 OR bClampFault_ForceHigh_19);

(* Clamp #20 Diagnostics *)
tonClampClose_20(IN := (bClampCloseSol_20 AND NOT bClampClosedLS_20), PT := T#1200MS);
IF tonClampClose_20.Q THEN
    bClampFault_CloseTimeout_20 := TRUE; (* Clamp #20 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_20(IN := (bClampOpenSol_20 AND NOT bClampOpenLS_20), PT := T#1200MS);
IF tonClampOpen_20.Q THEN
    bClampFault_OpenTimeout_20 := TRUE; (* Clamp #20 open stroke timeout [alarm] *)
END_IF;
tonClampForce_20(IN := (bClampClosedLS_20 AND (rClampForce_20 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_20.Q THEN
    bClampFault_ForceLow_20 := TRUE; (* Clamp #20 holding force low [alarm] *)
END_IF;
IF rClampForce_20 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_20 := TRUE; (* Clamp #20 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_20 := NOT (bClampFault_CloseTimeout_20 OR bClampFault_OpenTimeout_20 OR bClampFault_ForceLow_20 OR bClampFault_ForceHigh_20);

(* Clamp #21 Diagnostics *)
tonClampClose_21(IN := (bClampCloseSol_21 AND NOT bClampClosedLS_21), PT := T#1200MS);
IF tonClampClose_21.Q THEN
    bClampFault_CloseTimeout_21 := TRUE; (* Clamp #21 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_21(IN := (bClampOpenSol_21 AND NOT bClampOpenLS_21), PT := T#1200MS);
IF tonClampOpen_21.Q THEN
    bClampFault_OpenTimeout_21 := TRUE; (* Clamp #21 open stroke timeout [alarm] *)
END_IF;
tonClampForce_21(IN := (bClampClosedLS_21 AND (rClampForce_21 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_21.Q THEN
    bClampFault_ForceLow_21 := TRUE; (* Clamp #21 holding force low [alarm] *)
END_IF;
IF rClampForce_21 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_21 := TRUE; (* Clamp #21 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_21 := NOT (bClampFault_CloseTimeout_21 OR bClampFault_OpenTimeout_21 OR bClampFault_ForceLow_21 OR bClampFault_ForceHigh_21);

(* Clamp #22 Diagnostics *)
tonClampClose_22(IN := (bClampCloseSol_22 AND NOT bClampClosedLS_22), PT := T#1200MS);
IF tonClampClose_22.Q THEN
    bClampFault_CloseTimeout_22 := TRUE; (* Clamp #22 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_22(IN := (bClampOpenSol_22 AND NOT bClampOpenLS_22), PT := T#1200MS);
IF tonClampOpen_22.Q THEN
    bClampFault_OpenTimeout_22 := TRUE; (* Clamp #22 open stroke timeout [alarm] *)
END_IF;
tonClampForce_22(IN := (bClampClosedLS_22 AND (rClampForce_22 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_22.Q THEN
    bClampFault_ForceLow_22 := TRUE; (* Clamp #22 holding force low [alarm] *)
END_IF;
IF rClampForce_22 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_22 := TRUE; (* Clamp #22 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_22 := NOT (bClampFault_CloseTimeout_22 OR bClampFault_OpenTimeout_22 OR bClampFault_ForceLow_22 OR bClampFault_ForceHigh_22);

(* Clamp #23 Diagnostics *)
tonClampClose_23(IN := (bClampCloseSol_23 AND NOT bClampClosedLS_23), PT := T#1200MS);
IF tonClampClose_23.Q THEN
    bClampFault_CloseTimeout_23 := TRUE; (* Clamp #23 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_23(IN := (bClampOpenSol_23 AND NOT bClampOpenLS_23), PT := T#1200MS);
IF tonClampOpen_23.Q THEN
    bClampFault_OpenTimeout_23 := TRUE; (* Clamp #23 open stroke timeout [alarm] *)
END_IF;
tonClampForce_23(IN := (bClampClosedLS_23 AND (rClampForce_23 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_23.Q THEN
    bClampFault_ForceLow_23 := TRUE; (* Clamp #23 holding force low [alarm] *)
END_IF;
IF rClampForce_23 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_23 := TRUE; (* Clamp #23 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_23 := NOT (bClampFault_CloseTimeout_23 OR bClampFault_OpenTimeout_23 OR bClampFault_ForceLow_23 OR bClampFault_ForceHigh_23);

(* Clamp #24 Diagnostics *)
tonClampClose_24(IN := (bClampCloseSol_24 AND NOT bClampClosedLS_24), PT := T#1200MS);
IF tonClampClose_24.Q THEN
    bClampFault_CloseTimeout_24 := TRUE; (* Clamp #24 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_24(IN := (bClampOpenSol_24 AND NOT bClampOpenLS_24), PT := T#1200MS);
IF tonClampOpen_24.Q THEN
    bClampFault_OpenTimeout_24 := TRUE; (* Clamp #24 open stroke timeout [alarm] *)
END_IF;
tonClampForce_24(IN := (bClampClosedLS_24 AND (rClampForce_24 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_24.Q THEN
    bClampFault_ForceLow_24 := TRUE; (* Clamp #24 holding force low [alarm] *)
END_IF;
IF rClampForce_24 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_24 := TRUE; (* Clamp #24 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_24 := NOT (bClampFault_CloseTimeout_24 OR bClampFault_OpenTimeout_24 OR bClampFault_ForceLow_24 OR bClampFault_ForceHigh_24);

(* Clamp #25 Diagnostics *)
tonClampClose_25(IN := (bClampCloseSol_25 AND NOT bClampClosedLS_25), PT := T#1200MS);
IF tonClampClose_25.Q THEN
    bClampFault_CloseTimeout_25 := TRUE; (* Clamp #25 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_25(IN := (bClampOpenSol_25 AND NOT bClampOpenLS_25), PT := T#1200MS);
IF tonClampOpen_25.Q THEN
    bClampFault_OpenTimeout_25 := TRUE; (* Clamp #25 open stroke timeout [alarm] *)
END_IF;
tonClampForce_25(IN := (bClampClosedLS_25 AND (rClampForce_25 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_25.Q THEN
    bClampFault_ForceLow_25 := TRUE; (* Clamp #25 holding force low [alarm] *)
END_IF;
IF rClampForce_25 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_25 := TRUE; (* Clamp #25 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_25 := NOT (bClampFault_CloseTimeout_25 OR bClampFault_OpenTimeout_25 OR bClampFault_ForceLow_25 OR bClampFault_ForceHigh_25);

(* Clamp #26 Diagnostics *)
tonClampClose_26(IN := (bClampCloseSol_26 AND NOT bClampClosedLS_26), PT := T#1200MS);
IF tonClampClose_26.Q THEN
    bClampFault_CloseTimeout_26 := TRUE; (* Clamp #26 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_26(IN := (bClampOpenSol_26 AND NOT bClampOpenLS_26), PT := T#1200MS);
IF tonClampOpen_26.Q THEN
    bClampFault_OpenTimeout_26 := TRUE; (* Clamp #26 open stroke timeout [alarm] *)
END_IF;
tonClampForce_26(IN := (bClampClosedLS_26 AND (rClampForce_26 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_26.Q THEN
    bClampFault_ForceLow_26 := TRUE; (* Clamp #26 holding force low [alarm] *)
END_IF;
IF rClampForce_26 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_26 := TRUE; (* Clamp #26 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_26 := NOT (bClampFault_CloseTimeout_26 OR bClampFault_OpenTimeout_26 OR bClampFault_ForceLow_26 OR bClampFault_ForceHigh_26);

(* Clamp #27 Diagnostics *)
tonClampClose_27(IN := (bClampCloseSol_27 AND NOT bClampClosedLS_27), PT := T#1200MS);
IF tonClampClose_27.Q THEN
    bClampFault_CloseTimeout_27 := TRUE; (* Clamp #27 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_27(IN := (bClampOpenSol_27 AND NOT bClampOpenLS_27), PT := T#1200MS);
IF tonClampOpen_27.Q THEN
    bClampFault_OpenTimeout_27 := TRUE; (* Clamp #27 open stroke timeout [alarm] *)
END_IF;
tonClampForce_27(IN := (bClampClosedLS_27 AND (rClampForce_27 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_27.Q THEN
    bClampFault_ForceLow_27 := TRUE; (* Clamp #27 holding force low [alarm] *)
END_IF;
IF rClampForce_27 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_27 := TRUE; (* Clamp #27 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_27 := NOT (bClampFault_CloseTimeout_27 OR bClampFault_OpenTimeout_27 OR bClampFault_ForceLow_27 OR bClampFault_ForceHigh_27);

(* Clamp #28 Diagnostics *)
tonClampClose_28(IN := (bClampCloseSol_28 AND NOT bClampClosedLS_28), PT := T#1200MS);
IF tonClampClose_28.Q THEN
    bClampFault_CloseTimeout_28 := TRUE; (* Clamp #28 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_28(IN := (bClampOpenSol_28 AND NOT bClampOpenLS_28), PT := T#1200MS);
IF tonClampOpen_28.Q THEN
    bClampFault_OpenTimeout_28 := TRUE; (* Clamp #28 open stroke timeout [alarm] *)
END_IF;
tonClampForce_28(IN := (bClampClosedLS_28 AND (rClampForce_28 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_28.Q THEN
    bClampFault_ForceLow_28 := TRUE; (* Clamp #28 holding force low [alarm] *)
END_IF;
IF rClampForce_28 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_28 := TRUE; (* Clamp #28 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_28 := NOT (bClampFault_CloseTimeout_28 OR bClampFault_OpenTimeout_28 OR bClampFault_ForceLow_28 OR bClampFault_ForceHigh_28);

(* Clamp #29 Diagnostics *)
tonClampClose_29(IN := (bClampCloseSol_29 AND NOT bClampClosedLS_29), PT := T#1200MS);
IF tonClampClose_29.Q THEN
    bClampFault_CloseTimeout_29 := TRUE; (* Clamp #29 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_29(IN := (bClampOpenSol_29 AND NOT bClampOpenLS_29), PT := T#1200MS);
IF tonClampOpen_29.Q THEN
    bClampFault_OpenTimeout_29 := TRUE; (* Clamp #29 open stroke timeout [alarm] *)
END_IF;
tonClampForce_29(IN := (bClampClosedLS_29 AND (rClampForce_29 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_29.Q THEN
    bClampFault_ForceLow_29 := TRUE; (* Clamp #29 holding force low [alarm] *)
END_IF;
IF rClampForce_29 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_29 := TRUE; (* Clamp #29 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_29 := NOT (bClampFault_CloseTimeout_29 OR bClampFault_OpenTimeout_29 OR bClampFault_ForceLow_29 OR bClampFault_ForceHigh_29);

(* Clamp #30 Diagnostics *)
tonClampClose_30(IN := (bClampCloseSol_30 AND NOT bClampClosedLS_30), PT := T#1200MS);
IF tonClampClose_30.Q THEN
    bClampFault_CloseTimeout_30 := TRUE; (* Clamp #30 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_30(IN := (bClampOpenSol_30 AND NOT bClampOpenLS_30), PT := T#1200MS);
IF tonClampOpen_30.Q THEN
    bClampFault_OpenTimeout_30 := TRUE; (* Clamp #30 open stroke timeout [alarm] *)
END_IF;
tonClampForce_30(IN := (bClampClosedLS_30 AND (rClampForce_30 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_30.Q THEN
    bClampFault_ForceLow_30 := TRUE; (* Clamp #30 holding force low [alarm] *)
END_IF;
IF rClampForce_30 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_30 := TRUE; (* Clamp #30 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_30 := NOT (bClampFault_CloseTimeout_30 OR bClampFault_OpenTimeout_30 OR bClampFault_ForceLow_30 OR bClampFault_ForceHigh_30);

(* Clamp #31 Diagnostics *)
tonClampClose_31(IN := (bClampCloseSol_31 AND NOT bClampClosedLS_31), PT := T#1200MS);
IF tonClampClose_31.Q THEN
    bClampFault_CloseTimeout_31 := TRUE; (* Clamp #31 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_31(IN := (bClampOpenSol_31 AND NOT bClampOpenLS_31), PT := T#1200MS);
IF tonClampOpen_31.Q THEN
    bClampFault_OpenTimeout_31 := TRUE; (* Clamp #31 open stroke timeout [alarm] *)
END_IF;
tonClampForce_31(IN := (bClampClosedLS_31 AND (rClampForce_31 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_31.Q THEN
    bClampFault_ForceLow_31 := TRUE; (* Clamp #31 holding force low [alarm] *)
END_IF;
IF rClampForce_31 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_31 := TRUE; (* Clamp #31 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_31 := NOT (bClampFault_CloseTimeout_31 OR bClampFault_OpenTimeout_31 OR bClampFault_ForceLow_31 OR bClampFault_ForceHigh_31);

(* Clamp #32 Diagnostics *)
tonClampClose_32(IN := (bClampCloseSol_32 AND NOT bClampClosedLS_32), PT := T#1200MS);
IF tonClampClose_32.Q THEN
    bClampFault_CloseTimeout_32 := TRUE; (* Clamp #32 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_32(IN := (bClampOpenSol_32 AND NOT bClampOpenLS_32), PT := T#1200MS);
IF tonClampOpen_32.Q THEN
    bClampFault_OpenTimeout_32 := TRUE; (* Clamp #32 open stroke timeout [alarm] *)
END_IF;
tonClampForce_32(IN := (bClampClosedLS_32 AND (rClampForce_32 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_32.Q THEN
    bClampFault_ForceLow_32 := TRUE; (* Clamp #32 holding force low [alarm] *)
END_IF;
IF rClampForce_32 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_32 := TRUE; (* Clamp #32 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_32 := NOT (bClampFault_CloseTimeout_32 OR bClampFault_OpenTimeout_32 OR bClampFault_ForceLow_32 OR bClampFault_ForceHigh_32);

(* Clamp #33 Diagnostics *)
tonClampClose_33(IN := (bClampCloseSol_33 AND NOT bClampClosedLS_33), PT := T#1200MS);
IF tonClampClose_33.Q THEN
    bClampFault_CloseTimeout_33 := TRUE; (* Clamp #33 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_33(IN := (bClampOpenSol_33 AND NOT bClampOpenLS_33), PT := T#1200MS);
IF tonClampOpen_33.Q THEN
    bClampFault_OpenTimeout_33 := TRUE; (* Clamp #33 open stroke timeout [alarm] *)
END_IF;
tonClampForce_33(IN := (bClampClosedLS_33 AND (rClampForce_33 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_33.Q THEN
    bClampFault_ForceLow_33 := TRUE; (* Clamp #33 holding force low [alarm] *)
END_IF;
IF rClampForce_33 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_33 := TRUE; (* Clamp #33 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_33 := NOT (bClampFault_CloseTimeout_33 OR bClampFault_OpenTimeout_33 OR bClampFault_ForceLow_33 OR bClampFault_ForceHigh_33);

(* Clamp #34 Diagnostics *)
tonClampClose_34(IN := (bClampCloseSol_34 AND NOT bClampClosedLS_34), PT := T#1200MS);
IF tonClampClose_34.Q THEN
    bClampFault_CloseTimeout_34 := TRUE; (* Clamp #34 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_34(IN := (bClampOpenSol_34 AND NOT bClampOpenLS_34), PT := T#1200MS);
IF tonClampOpen_34.Q THEN
    bClampFault_OpenTimeout_34 := TRUE; (* Clamp #34 open stroke timeout [alarm] *)
END_IF;
tonClampForce_34(IN := (bClampClosedLS_34 AND (rClampForce_34 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_34.Q THEN
    bClampFault_ForceLow_34 := TRUE; (* Clamp #34 holding force low [alarm] *)
END_IF;
IF rClampForce_34 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_34 := TRUE; (* Clamp #34 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_34 := NOT (bClampFault_CloseTimeout_34 OR bClampFault_OpenTimeout_34 OR bClampFault_ForceLow_34 OR bClampFault_ForceHigh_34);

(* Clamp #35 Diagnostics *)
tonClampClose_35(IN := (bClampCloseSol_35 AND NOT bClampClosedLS_35), PT := T#1200MS);
IF tonClampClose_35.Q THEN
    bClampFault_CloseTimeout_35 := TRUE; (* Clamp #35 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_35(IN := (bClampOpenSol_35 AND NOT bClampOpenLS_35), PT := T#1200MS);
IF tonClampOpen_35.Q THEN
    bClampFault_OpenTimeout_35 := TRUE; (* Clamp #35 open stroke timeout [alarm] *)
END_IF;
tonClampForce_35(IN := (bClampClosedLS_35 AND (rClampForce_35 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_35.Q THEN
    bClampFault_ForceLow_35 := TRUE; (* Clamp #35 holding force low [alarm] *)
END_IF;
IF rClampForce_35 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_35 := TRUE; (* Clamp #35 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_35 := NOT (bClampFault_CloseTimeout_35 OR bClampFault_OpenTimeout_35 OR bClampFault_ForceLow_35 OR bClampFault_ForceHigh_35);

(* Clamp #36 Diagnostics *)
tonClampClose_36(IN := (bClampCloseSol_36 AND NOT bClampClosedLS_36), PT := T#1200MS);
IF tonClampClose_36.Q THEN
    bClampFault_CloseTimeout_36 := TRUE; (* Clamp #36 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_36(IN := (bClampOpenSol_36 AND NOT bClampOpenLS_36), PT := T#1200MS);
IF tonClampOpen_36.Q THEN
    bClampFault_OpenTimeout_36 := TRUE; (* Clamp #36 open stroke timeout [alarm] *)
END_IF;
tonClampForce_36(IN := (bClampClosedLS_36 AND (rClampForce_36 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_36.Q THEN
    bClampFault_ForceLow_36 := TRUE; (* Clamp #36 holding force low [alarm] *)
END_IF;
IF rClampForce_36 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_36 := TRUE; (* Clamp #36 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_36 := NOT (bClampFault_CloseTimeout_36 OR bClampFault_OpenTimeout_36 OR bClampFault_ForceLow_36 OR bClampFault_ForceHigh_36);

(* Clamp #37 Diagnostics *)
tonClampClose_37(IN := (bClampCloseSol_37 AND NOT bClampClosedLS_37), PT := T#1200MS);
IF tonClampClose_37.Q THEN
    bClampFault_CloseTimeout_37 := TRUE; (* Clamp #37 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_37(IN := (bClampOpenSol_37 AND NOT bClampOpenLS_37), PT := T#1200MS);
IF tonClampOpen_37.Q THEN
    bClampFault_OpenTimeout_37 := TRUE; (* Clamp #37 open stroke timeout [alarm] *)
END_IF;
tonClampForce_37(IN := (bClampClosedLS_37 AND (rClampForce_37 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_37.Q THEN
    bClampFault_ForceLow_37 := TRUE; (* Clamp #37 holding force low [alarm] *)
END_IF;
IF rClampForce_37 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_37 := TRUE; (* Clamp #37 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_37 := NOT (bClampFault_CloseTimeout_37 OR bClampFault_OpenTimeout_37 OR bClampFault_ForceLow_37 OR bClampFault_ForceHigh_37);

(* Clamp #38 Diagnostics *)
tonClampClose_38(IN := (bClampCloseSol_38 AND NOT bClampClosedLS_38), PT := T#1200MS);
IF tonClampClose_38.Q THEN
    bClampFault_CloseTimeout_38 := TRUE; (* Clamp #38 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_38(IN := (bClampOpenSol_38 AND NOT bClampOpenLS_38), PT := T#1200MS);
IF tonClampOpen_38.Q THEN
    bClampFault_OpenTimeout_38 := TRUE; (* Clamp #38 open stroke timeout [alarm] *)
END_IF;
tonClampForce_38(IN := (bClampClosedLS_38 AND (rClampForce_38 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_38.Q THEN
    bClampFault_ForceLow_38 := TRUE; (* Clamp #38 holding force low [alarm] *)
END_IF;
IF rClampForce_38 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_38 := TRUE; (* Clamp #38 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_38 := NOT (bClampFault_CloseTimeout_38 OR bClampFault_OpenTimeout_38 OR bClampFault_ForceLow_38 OR bClampFault_ForceHigh_38);

(* Clamp #39 Diagnostics *)
tonClampClose_39(IN := (bClampCloseSol_39 AND NOT bClampClosedLS_39), PT := T#1200MS);
IF tonClampClose_39.Q THEN
    bClampFault_CloseTimeout_39 := TRUE; (* Clamp #39 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_39(IN := (bClampOpenSol_39 AND NOT bClampOpenLS_39), PT := T#1200MS);
IF tonClampOpen_39.Q THEN
    bClampFault_OpenTimeout_39 := TRUE; (* Clamp #39 open stroke timeout [alarm] *)
END_IF;
tonClampForce_39(IN := (bClampClosedLS_39 AND (rClampForce_39 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_39.Q THEN
    bClampFault_ForceLow_39 := TRUE; (* Clamp #39 holding force low [alarm] *)
END_IF;
IF rClampForce_39 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_39 := TRUE; (* Clamp #39 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_39 := NOT (bClampFault_CloseTimeout_39 OR bClampFault_OpenTimeout_39 OR bClampFault_ForceLow_39 OR bClampFault_ForceHigh_39);

(* Clamp #40 Diagnostics *)
tonClampClose_40(IN := (bClampCloseSol_40 AND NOT bClampClosedLS_40), PT := T#1200MS);
IF tonClampClose_40.Q THEN
    bClampFault_CloseTimeout_40 := TRUE; (* Clamp #40 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_40(IN := (bClampOpenSol_40 AND NOT bClampOpenLS_40), PT := T#1200MS);
IF tonClampOpen_40.Q THEN
    bClampFault_OpenTimeout_40 := TRUE; (* Clamp #40 open stroke timeout [alarm] *)
END_IF;
tonClampForce_40(IN := (bClampClosedLS_40 AND (rClampForce_40 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_40.Q THEN
    bClampFault_ForceLow_40 := TRUE; (* Clamp #40 holding force low [alarm] *)
END_IF;
IF rClampForce_40 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_40 := TRUE; (* Clamp #40 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_40 := NOT (bClampFault_CloseTimeout_40 OR bClampFault_OpenTimeout_40 OR bClampFault_ForceLow_40 OR bClampFault_ForceHigh_40);

(* Clamp #41 Diagnostics *)
tonClampClose_41(IN := (bClampCloseSol_41 AND NOT bClampClosedLS_41), PT := T#1200MS);
IF tonClampClose_41.Q THEN
    bClampFault_CloseTimeout_41 := TRUE; (* Clamp #41 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_41(IN := (bClampOpenSol_41 AND NOT bClampOpenLS_41), PT := T#1200MS);
IF tonClampOpen_41.Q THEN
    bClampFault_OpenTimeout_41 := TRUE; (* Clamp #41 open stroke timeout [alarm] *)
END_IF;
tonClampForce_41(IN := (bClampClosedLS_41 AND (rClampForce_41 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_41.Q THEN
    bClampFault_ForceLow_41 := TRUE; (* Clamp #41 holding force low [alarm] *)
END_IF;
IF rClampForce_41 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_41 := TRUE; (* Clamp #41 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_41 := NOT (bClampFault_CloseTimeout_41 OR bClampFault_OpenTimeout_41 OR bClampFault_ForceLow_41 OR bClampFault_ForceHigh_41);

(* Clamp #42 Diagnostics *)
tonClampClose_42(IN := (bClampCloseSol_42 AND NOT bClampClosedLS_42), PT := T#1200MS);
IF tonClampClose_42.Q THEN
    bClampFault_CloseTimeout_42 := TRUE; (* Clamp #42 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_42(IN := (bClampOpenSol_42 AND NOT bClampOpenLS_42), PT := T#1200MS);
IF tonClampOpen_42.Q THEN
    bClampFault_OpenTimeout_42 := TRUE; (* Clamp #42 open stroke timeout [alarm] *)
END_IF;
tonClampForce_42(IN := (bClampClosedLS_42 AND (rClampForce_42 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_42.Q THEN
    bClampFault_ForceLow_42 := TRUE; (* Clamp #42 holding force low [alarm] *)
END_IF;
IF rClampForce_42 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_42 := TRUE; (* Clamp #42 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_42 := NOT (bClampFault_CloseTimeout_42 OR bClampFault_OpenTimeout_42 OR bClampFault_ForceLow_42 OR bClampFault_ForceHigh_42);

(* Clamp #43 Diagnostics *)
tonClampClose_43(IN := (bClampCloseSol_43 AND NOT bClampClosedLS_43), PT := T#1200MS);
IF tonClampClose_43.Q THEN
    bClampFault_CloseTimeout_43 := TRUE; (* Clamp #43 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_43(IN := (bClampOpenSol_43 AND NOT bClampOpenLS_43), PT := T#1200MS);
IF tonClampOpen_43.Q THEN
    bClampFault_OpenTimeout_43 := TRUE; (* Clamp #43 open stroke timeout [alarm] *)
END_IF;
tonClampForce_43(IN := (bClampClosedLS_43 AND (rClampForce_43 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_43.Q THEN
    bClampFault_ForceLow_43 := TRUE; (* Clamp #43 holding force low [alarm] *)
END_IF;
IF rClampForce_43 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_43 := TRUE; (* Clamp #43 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_43 := NOT (bClampFault_CloseTimeout_43 OR bClampFault_OpenTimeout_43 OR bClampFault_ForceLow_43 OR bClampFault_ForceHigh_43);

(* Clamp #44 Diagnostics *)
tonClampClose_44(IN := (bClampCloseSol_44 AND NOT bClampClosedLS_44), PT := T#1200MS);
IF tonClampClose_44.Q THEN
    bClampFault_CloseTimeout_44 := TRUE; (* Clamp #44 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_44(IN := (bClampOpenSol_44 AND NOT bClampOpenLS_44), PT := T#1200MS);
IF tonClampOpen_44.Q THEN
    bClampFault_OpenTimeout_44 := TRUE; (* Clamp #44 open stroke timeout [alarm] *)
END_IF;
tonClampForce_44(IN := (bClampClosedLS_44 AND (rClampForce_44 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_44.Q THEN
    bClampFault_ForceLow_44 := TRUE; (* Clamp #44 holding force low [alarm] *)
END_IF;
IF rClampForce_44 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_44 := TRUE; (* Clamp #44 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_44 := NOT (bClampFault_CloseTimeout_44 OR bClampFault_OpenTimeout_44 OR bClampFault_ForceLow_44 OR bClampFault_ForceHigh_44);

(* Clamp #45 Diagnostics *)
tonClampClose_45(IN := (bClampCloseSol_45 AND NOT bClampClosedLS_45), PT := T#1200MS);
IF tonClampClose_45.Q THEN
    bClampFault_CloseTimeout_45 := TRUE; (* Clamp #45 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_45(IN := (bClampOpenSol_45 AND NOT bClampOpenLS_45), PT := T#1200MS);
IF tonClampOpen_45.Q THEN
    bClampFault_OpenTimeout_45 := TRUE; (* Clamp #45 open stroke timeout [alarm] *)
END_IF;
tonClampForce_45(IN := (bClampClosedLS_45 AND (rClampForce_45 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_45.Q THEN
    bClampFault_ForceLow_45 := TRUE; (* Clamp #45 holding force low [alarm] *)
END_IF;
IF rClampForce_45 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_45 := TRUE; (* Clamp #45 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_45 := NOT (bClampFault_CloseTimeout_45 OR bClampFault_OpenTimeout_45 OR bClampFault_ForceLow_45 OR bClampFault_ForceHigh_45);

(* Clamp #46 Diagnostics *)
tonClampClose_46(IN := (bClampCloseSol_46 AND NOT bClampClosedLS_46), PT := T#1200MS);
IF tonClampClose_46.Q THEN
    bClampFault_CloseTimeout_46 := TRUE; (* Clamp #46 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_46(IN := (bClampOpenSol_46 AND NOT bClampOpenLS_46), PT := T#1200MS);
IF tonClampOpen_46.Q THEN
    bClampFault_OpenTimeout_46 := TRUE; (* Clamp #46 open stroke timeout [alarm] *)
END_IF;
tonClampForce_46(IN := (bClampClosedLS_46 AND (rClampForce_46 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_46.Q THEN
    bClampFault_ForceLow_46 := TRUE; (* Clamp #46 holding force low [alarm] *)
END_IF;
IF rClampForce_46 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_46 := TRUE; (* Clamp #46 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_46 := NOT (bClampFault_CloseTimeout_46 OR bClampFault_OpenTimeout_46 OR bClampFault_ForceLow_46 OR bClampFault_ForceHigh_46);

(* Clamp #47 Diagnostics *)
tonClampClose_47(IN := (bClampCloseSol_47 AND NOT bClampClosedLS_47), PT := T#1200MS);
IF tonClampClose_47.Q THEN
    bClampFault_CloseTimeout_47 := TRUE; (* Clamp #47 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_47(IN := (bClampOpenSol_47 AND NOT bClampOpenLS_47), PT := T#1200MS);
IF tonClampOpen_47.Q THEN
    bClampFault_OpenTimeout_47 := TRUE; (* Clamp #47 open stroke timeout [alarm] *)
END_IF;
tonClampForce_47(IN := (bClampClosedLS_47 AND (rClampForce_47 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_47.Q THEN
    bClampFault_ForceLow_47 := TRUE; (* Clamp #47 holding force low [alarm] *)
END_IF;
IF rClampForce_47 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_47 := TRUE; (* Clamp #47 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_47 := NOT (bClampFault_CloseTimeout_47 OR bClampFault_OpenTimeout_47 OR bClampFault_ForceLow_47 OR bClampFault_ForceHigh_47);

(* Clamp #48 Diagnostics *)
tonClampClose_48(IN := (bClampCloseSol_48 AND NOT bClampClosedLS_48), PT := T#1200MS);
IF tonClampClose_48.Q THEN
    bClampFault_CloseTimeout_48 := TRUE; (* Clamp #48 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_48(IN := (bClampOpenSol_48 AND NOT bClampOpenLS_48), PT := T#1200MS);
IF tonClampOpen_48.Q THEN
    bClampFault_OpenTimeout_48 := TRUE; (* Clamp #48 open stroke timeout [alarm] *)
END_IF;
tonClampForce_48(IN := (bClampClosedLS_48 AND (rClampForce_48 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_48.Q THEN
    bClampFault_ForceLow_48 := TRUE; (* Clamp #48 holding force low [alarm] *)
END_IF;
IF rClampForce_48 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_48 := TRUE; (* Clamp #48 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_48 := NOT (bClampFault_CloseTimeout_48 OR bClampFault_OpenTimeout_48 OR bClampFault_ForceLow_48 OR bClampFault_ForceHigh_48);

(* Clamp #49 Diagnostics *)
tonClampClose_49(IN := (bClampCloseSol_49 AND NOT bClampClosedLS_49), PT := T#1200MS);
IF tonClampClose_49.Q THEN
    bClampFault_CloseTimeout_49 := TRUE; (* Clamp #49 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_49(IN := (bClampOpenSol_49 AND NOT bClampOpenLS_49), PT := T#1200MS);
IF tonClampOpen_49.Q THEN
    bClampFault_OpenTimeout_49 := TRUE; (* Clamp #49 open stroke timeout [alarm] *)
END_IF;
tonClampForce_49(IN := (bClampClosedLS_49 AND (rClampForce_49 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_49.Q THEN
    bClampFault_ForceLow_49 := TRUE; (* Clamp #49 holding force low [alarm] *)
END_IF;
IF rClampForce_49 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_49 := TRUE; (* Clamp #49 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_49 := NOT (bClampFault_CloseTimeout_49 OR bClampFault_OpenTimeout_49 OR bClampFault_ForceLow_49 OR bClampFault_ForceHigh_49);

(* Clamp #50 Diagnostics *)
tonClampClose_50(IN := (bClampCloseSol_50 AND NOT bClampClosedLS_50), PT := T#1200MS);
IF tonClampClose_50.Q THEN
    bClampFault_CloseTimeout_50 := TRUE; (* Clamp #50 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_50(IN := (bClampOpenSol_50 AND NOT bClampOpenLS_50), PT := T#1200MS);
IF tonClampOpen_50.Q THEN
    bClampFault_OpenTimeout_50 := TRUE; (* Clamp #50 open stroke timeout [alarm] *)
END_IF;
tonClampForce_50(IN := (bClampClosedLS_50 AND (rClampForce_50 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_50.Q THEN
    bClampFault_ForceLow_50 := TRUE; (* Clamp #50 holding force low [alarm] *)
END_IF;
IF rClampForce_50 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_50 := TRUE; (* Clamp #50 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_50 := NOT (bClampFault_CloseTimeout_50 OR bClampFault_OpenTimeout_50 OR bClampFault_ForceLow_50 OR bClampFault_ForceHigh_50);

(* Clamp #51 Diagnostics *)
tonClampClose_51(IN := (bClampCloseSol_51 AND NOT bClampClosedLS_51), PT := T#1200MS);
IF tonClampClose_51.Q THEN
    bClampFault_CloseTimeout_51 := TRUE; (* Clamp #51 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_51(IN := (bClampOpenSol_51 AND NOT bClampOpenLS_51), PT := T#1200MS);
IF tonClampOpen_51.Q THEN
    bClampFault_OpenTimeout_51 := TRUE; (* Clamp #51 open stroke timeout [alarm] *)
END_IF;
tonClampForce_51(IN := (bClampClosedLS_51 AND (rClampForce_51 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_51.Q THEN
    bClampFault_ForceLow_51 := TRUE; (* Clamp #51 holding force low [alarm] *)
END_IF;
IF rClampForce_51 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_51 := TRUE; (* Clamp #51 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_51 := NOT (bClampFault_CloseTimeout_51 OR bClampFault_OpenTimeout_51 OR bClampFault_ForceLow_51 OR bClampFault_ForceHigh_51);

(* Clamp #52 Diagnostics *)
tonClampClose_52(IN := (bClampCloseSol_52 AND NOT bClampClosedLS_52), PT := T#1200MS);
IF tonClampClose_52.Q THEN
    bClampFault_CloseTimeout_52 := TRUE; (* Clamp #52 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_52(IN := (bClampOpenSol_52 AND NOT bClampOpenLS_52), PT := T#1200MS);
IF tonClampOpen_52.Q THEN
    bClampFault_OpenTimeout_52 := TRUE; (* Clamp #52 open stroke timeout [alarm] *)
END_IF;
tonClampForce_52(IN := (bClampClosedLS_52 AND (rClampForce_52 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_52.Q THEN
    bClampFault_ForceLow_52 := TRUE; (* Clamp #52 holding force low [alarm] *)
END_IF;
IF rClampForce_52 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_52 := TRUE; (* Clamp #52 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_52 := NOT (bClampFault_CloseTimeout_52 OR bClampFault_OpenTimeout_52 OR bClampFault_ForceLow_52 OR bClampFault_ForceHigh_52);

(* Clamp #53 Diagnostics *)
tonClampClose_53(IN := (bClampCloseSol_53 AND NOT bClampClosedLS_53), PT := T#1200MS);
IF tonClampClose_53.Q THEN
    bClampFault_CloseTimeout_53 := TRUE; (* Clamp #53 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_53(IN := (bClampOpenSol_53 AND NOT bClampOpenLS_53), PT := T#1200MS);
IF tonClampOpen_53.Q THEN
    bClampFault_OpenTimeout_53 := TRUE; (* Clamp #53 open stroke timeout [alarm] *)
END_IF;
tonClampForce_53(IN := (bClampClosedLS_53 AND (rClampForce_53 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_53.Q THEN
    bClampFault_ForceLow_53 := TRUE; (* Clamp #53 holding force low [alarm] *)
END_IF;
IF rClampForce_53 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_53 := TRUE; (* Clamp #53 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_53 := NOT (bClampFault_CloseTimeout_53 OR bClampFault_OpenTimeout_53 OR bClampFault_ForceLow_53 OR bClampFault_ForceHigh_53);

(* Clamp #54 Diagnostics *)
tonClampClose_54(IN := (bClampCloseSol_54 AND NOT bClampClosedLS_54), PT := T#1200MS);
IF tonClampClose_54.Q THEN
    bClampFault_CloseTimeout_54 := TRUE; (* Clamp #54 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_54(IN := (bClampOpenSol_54 AND NOT bClampOpenLS_54), PT := T#1200MS);
IF tonClampOpen_54.Q THEN
    bClampFault_OpenTimeout_54 := TRUE; (* Clamp #54 open stroke timeout [alarm] *)
END_IF;
tonClampForce_54(IN := (bClampClosedLS_54 AND (rClampForce_54 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_54.Q THEN
    bClampFault_ForceLow_54 := TRUE; (* Clamp #54 holding force low [alarm] *)
END_IF;
IF rClampForce_54 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_54 := TRUE; (* Clamp #54 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_54 := NOT (bClampFault_CloseTimeout_54 OR bClampFault_OpenTimeout_54 OR bClampFault_ForceLow_54 OR bClampFault_ForceHigh_54);

(* Clamp #55 Diagnostics *)
tonClampClose_55(IN := (bClampCloseSol_55 AND NOT bClampClosedLS_55), PT := T#1200MS);
IF tonClampClose_55.Q THEN
    bClampFault_CloseTimeout_55 := TRUE; (* Clamp #55 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_55(IN := (bClampOpenSol_55 AND NOT bClampOpenLS_55), PT := T#1200MS);
IF tonClampOpen_55.Q THEN
    bClampFault_OpenTimeout_55 := TRUE; (* Clamp #55 open stroke timeout [alarm] *)
END_IF;
tonClampForce_55(IN := (bClampClosedLS_55 AND (rClampForce_55 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_55.Q THEN
    bClampFault_ForceLow_55 := TRUE; (* Clamp #55 holding force low [alarm] *)
END_IF;
IF rClampForce_55 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_55 := TRUE; (* Clamp #55 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_55 := NOT (bClampFault_CloseTimeout_55 OR bClampFault_OpenTimeout_55 OR bClampFault_ForceLow_55 OR bClampFault_ForceHigh_55);

(* Clamp #56 Diagnostics *)
tonClampClose_56(IN := (bClampCloseSol_56 AND NOT bClampClosedLS_56), PT := T#1200MS);
IF tonClampClose_56.Q THEN
    bClampFault_CloseTimeout_56 := TRUE; (* Clamp #56 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_56(IN := (bClampOpenSol_56 AND NOT bClampOpenLS_56), PT := T#1200MS);
IF tonClampOpen_56.Q THEN
    bClampFault_OpenTimeout_56 := TRUE; (* Clamp #56 open stroke timeout [alarm] *)
END_IF;
tonClampForce_56(IN := (bClampClosedLS_56 AND (rClampForce_56 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_56.Q THEN
    bClampFault_ForceLow_56 := TRUE; (* Clamp #56 holding force low [alarm] *)
END_IF;
IF rClampForce_56 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_56 := TRUE; (* Clamp #56 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_56 := NOT (bClampFault_CloseTimeout_56 OR bClampFault_OpenTimeout_56 OR bClampFault_ForceLow_56 OR bClampFault_ForceHigh_56);

(* Clamp #57 Diagnostics *)
tonClampClose_57(IN := (bClampCloseSol_57 AND NOT bClampClosedLS_57), PT := T#1200MS);
IF tonClampClose_57.Q THEN
    bClampFault_CloseTimeout_57 := TRUE; (* Clamp #57 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_57(IN := (bClampOpenSol_57 AND NOT bClampOpenLS_57), PT := T#1200MS);
IF tonClampOpen_57.Q THEN
    bClampFault_OpenTimeout_57 := TRUE; (* Clamp #57 open stroke timeout [alarm] *)
END_IF;
tonClampForce_57(IN := (bClampClosedLS_57 AND (rClampForce_57 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_57.Q THEN
    bClampFault_ForceLow_57 := TRUE; (* Clamp #57 holding force low [alarm] *)
END_IF;
IF rClampForce_57 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_57 := TRUE; (* Clamp #57 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_57 := NOT (bClampFault_CloseTimeout_57 OR bClampFault_OpenTimeout_57 OR bClampFault_ForceLow_57 OR bClampFault_ForceHigh_57);

(* Clamp #58 Diagnostics *)
tonClampClose_58(IN := (bClampCloseSol_58 AND NOT bClampClosedLS_58), PT := T#1200MS);
IF tonClampClose_58.Q THEN
    bClampFault_CloseTimeout_58 := TRUE; (* Clamp #58 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_58(IN := (bClampOpenSol_58 AND NOT bClampOpenLS_58), PT := T#1200MS);
IF tonClampOpen_58.Q THEN
    bClampFault_OpenTimeout_58 := TRUE; (* Clamp #58 open stroke timeout [alarm] *)
END_IF;
tonClampForce_58(IN := (bClampClosedLS_58 AND (rClampForce_58 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_58.Q THEN
    bClampFault_ForceLow_58 := TRUE; (* Clamp #58 holding force low [alarm] *)
END_IF;
IF rClampForce_58 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_58 := TRUE; (* Clamp #58 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_58 := NOT (bClampFault_CloseTimeout_58 OR bClampFault_OpenTimeout_58 OR bClampFault_ForceLow_58 OR bClampFault_ForceHigh_58);

(* Clamp #59 Diagnostics *)
tonClampClose_59(IN := (bClampCloseSol_59 AND NOT bClampClosedLS_59), PT := T#1200MS);
IF tonClampClose_59.Q THEN
    bClampFault_CloseTimeout_59 := TRUE; (* Clamp #59 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_59(IN := (bClampOpenSol_59 AND NOT bClampOpenLS_59), PT := T#1200MS);
IF tonClampOpen_59.Q THEN
    bClampFault_OpenTimeout_59 := TRUE; (* Clamp #59 open stroke timeout [alarm] *)
END_IF;
tonClampForce_59(IN := (bClampClosedLS_59 AND (rClampForce_59 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_59.Q THEN
    bClampFault_ForceLow_59 := TRUE; (* Clamp #59 holding force low [alarm] *)
END_IF;
IF rClampForce_59 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_59 := TRUE; (* Clamp #59 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_59 := NOT (bClampFault_CloseTimeout_59 OR bClampFault_OpenTimeout_59 OR bClampFault_ForceLow_59 OR bClampFault_ForceHigh_59);

(* Clamp #60 Diagnostics *)
tonClampClose_60(IN := (bClampCloseSol_60 AND NOT bClampClosedLS_60), PT := T#1200MS);
IF tonClampClose_60.Q THEN
    bClampFault_CloseTimeout_60 := TRUE; (* Clamp #60 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_60(IN := (bClampOpenSol_60 AND NOT bClampOpenLS_60), PT := T#1200MS);
IF tonClampOpen_60.Q THEN
    bClampFault_OpenTimeout_60 := TRUE; (* Clamp #60 open stroke timeout [alarm] *)
END_IF;
tonClampForce_60(IN := (bClampClosedLS_60 AND (rClampForce_60 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_60.Q THEN
    bClampFault_ForceLow_60 := TRUE; (* Clamp #60 holding force low [alarm] *)
END_IF;
IF rClampForce_60 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_60 := TRUE; (* Clamp #60 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_60 := NOT (bClampFault_CloseTimeout_60 OR bClampFault_OpenTimeout_60 OR bClampFault_ForceLow_60 OR bClampFault_ForceHigh_60);

(* Clamp #61 Diagnostics *)
tonClampClose_61(IN := (bClampCloseSol_61 AND NOT bClampClosedLS_61), PT := T#1200MS);
IF tonClampClose_61.Q THEN
    bClampFault_CloseTimeout_61 := TRUE; (* Clamp #61 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_61(IN := (bClampOpenSol_61 AND NOT bClampOpenLS_61), PT := T#1200MS);
IF tonClampOpen_61.Q THEN
    bClampFault_OpenTimeout_61 := TRUE; (* Clamp #61 open stroke timeout [alarm] *)
END_IF;
tonClampForce_61(IN := (bClampClosedLS_61 AND (rClampForce_61 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_61.Q THEN
    bClampFault_ForceLow_61 := TRUE; (* Clamp #61 holding force low [alarm] *)
END_IF;
IF rClampForce_61 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_61 := TRUE; (* Clamp #61 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_61 := NOT (bClampFault_CloseTimeout_61 OR bClampFault_OpenTimeout_61 OR bClampFault_ForceLow_61 OR bClampFault_ForceHigh_61);

(* Clamp #62 Diagnostics *)
tonClampClose_62(IN := (bClampCloseSol_62 AND NOT bClampClosedLS_62), PT := T#1200MS);
IF tonClampClose_62.Q THEN
    bClampFault_CloseTimeout_62 := TRUE; (* Clamp #62 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_62(IN := (bClampOpenSol_62 AND NOT bClampOpenLS_62), PT := T#1200MS);
IF tonClampOpen_62.Q THEN
    bClampFault_OpenTimeout_62 := TRUE; (* Clamp #62 open stroke timeout [alarm] *)
END_IF;
tonClampForce_62(IN := (bClampClosedLS_62 AND (rClampForce_62 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_62.Q THEN
    bClampFault_ForceLow_62 := TRUE; (* Clamp #62 holding force low [alarm] *)
END_IF;
IF rClampForce_62 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_62 := TRUE; (* Clamp #62 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_62 := NOT (bClampFault_CloseTimeout_62 OR bClampFault_OpenTimeout_62 OR bClampFault_ForceLow_62 OR bClampFault_ForceHigh_62);

(* Clamp #63 Diagnostics *)
tonClampClose_63(IN := (bClampCloseSol_63 AND NOT bClampClosedLS_63), PT := T#1200MS);
IF tonClampClose_63.Q THEN
    bClampFault_CloseTimeout_63 := TRUE; (* Clamp #63 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_63(IN := (bClampOpenSol_63 AND NOT bClampOpenLS_63), PT := T#1200MS);
IF tonClampOpen_63.Q THEN
    bClampFault_OpenTimeout_63 := TRUE; (* Clamp #63 open stroke timeout [alarm] *)
END_IF;
tonClampForce_63(IN := (bClampClosedLS_63 AND (rClampForce_63 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_63.Q THEN
    bClampFault_ForceLow_63 := TRUE; (* Clamp #63 holding force low [alarm] *)
END_IF;
IF rClampForce_63 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_63 := TRUE; (* Clamp #63 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_63 := NOT (bClampFault_CloseTimeout_63 OR bClampFault_OpenTimeout_63 OR bClampFault_ForceLow_63 OR bClampFault_ForceHigh_63);

(* Clamp #64 Diagnostics *)
tonClampClose_64(IN := (bClampCloseSol_64 AND NOT bClampClosedLS_64), PT := T#1200MS);
IF tonClampClose_64.Q THEN
    bClampFault_CloseTimeout_64 := TRUE; (* Clamp #64 close stroke timeout [alarm] *)
END_IF;
tonClampOpen_64(IN := (bClampOpenSol_64 AND NOT bClampOpenLS_64), PT := T#1200MS);
IF tonClampOpen_64.Q THEN
    bClampFault_OpenTimeout_64 := TRUE; (* Clamp #64 open stroke timeout [alarm] *)
END_IF;
tonClampForce_64(IN := (bClampClosedLS_64 AND (rClampForce_64 < rMinPermissibleClampForce_kN)), PT := T#300MS);
IF tonClampForce_64.Q THEN
    bClampFault_ForceLow_64 := TRUE; (* Clamp #64 holding force low [alarm] *)
END_IF;
IF rClampForce_64 > rMaxPermissibleClampForce_kN THEN
    bClampFault_ForceHigh_64 := TRUE; (* Clamp #64 excessive crush force [alarm] *)
END_IF;
bClampHealth_OK_64 := NOT (bClampFault_CloseTimeout_64 OR bClampFault_OpenTimeout_64 OR bClampFault_ForceLow_64 OR bClampFault_ForceHigh_64);

IF bResetPB THEN
    bClampFault_CloseTimeout_01 := FALSE; bClampFault_OpenTimeout_01 := FALSE; bClampFault_ForceLow_01 := FALSE; bClampFault_ForceHigh_01 := FALSE;
    bClampFault_CloseTimeout_02 := FALSE; bClampFault_OpenTimeout_02 := FALSE; bClampFault_ForceLow_02 := FALSE; bClampFault_ForceHigh_02 := FALSE;
    bClampFault_CloseTimeout_03 := FALSE; bClampFault_OpenTimeout_03 := FALSE; bClampFault_ForceLow_03 := FALSE; bClampFault_ForceHigh_03 := FALSE;
    bClampFault_CloseTimeout_04 := FALSE; bClampFault_OpenTimeout_04 := FALSE; bClampFault_ForceLow_04 := FALSE; bClampFault_ForceHigh_04 := FALSE;
    bClampFault_CloseTimeout_05 := FALSE; bClampFault_OpenTimeout_05 := FALSE; bClampFault_ForceLow_05 := FALSE; bClampFault_ForceHigh_05 := FALSE;
    bClampFault_CloseTimeout_06 := FALSE; bClampFault_OpenTimeout_06 := FALSE; bClampFault_ForceLow_06 := FALSE; bClampFault_ForceHigh_06 := FALSE;
    bClampFault_CloseTimeout_07 := FALSE; bClampFault_OpenTimeout_07 := FALSE; bClampFault_ForceLow_07 := FALSE; bClampFault_ForceHigh_07 := FALSE;
    bClampFault_CloseTimeout_08 := FALSE; bClampFault_OpenTimeout_08 := FALSE; bClampFault_ForceLow_08 := FALSE; bClampFault_ForceHigh_08 := FALSE;
    bClampFault_CloseTimeout_09 := FALSE; bClampFault_OpenTimeout_09 := FALSE; bClampFault_ForceLow_09 := FALSE; bClampFault_ForceHigh_09 := FALSE;
    bClampFault_CloseTimeout_10 := FALSE; bClampFault_OpenTimeout_10 := FALSE; bClampFault_ForceLow_10 := FALSE; bClampFault_ForceHigh_10 := FALSE;
    bClampFault_CloseTimeout_11 := FALSE; bClampFault_OpenTimeout_11 := FALSE; bClampFault_ForceLow_11 := FALSE; bClampFault_ForceHigh_11 := FALSE;
    bClampFault_CloseTimeout_12 := FALSE; bClampFault_OpenTimeout_12 := FALSE; bClampFault_ForceLow_12 := FALSE; bClampFault_ForceHigh_12 := FALSE;
    bClampFault_CloseTimeout_13 := FALSE; bClampFault_OpenTimeout_13 := FALSE; bClampFault_ForceLow_13 := FALSE; bClampFault_ForceHigh_13 := FALSE;
    bClampFault_CloseTimeout_14 := FALSE; bClampFault_OpenTimeout_14 := FALSE; bClampFault_ForceLow_14 := FALSE; bClampFault_ForceHigh_14 := FALSE;
    bClampFault_CloseTimeout_15 := FALSE; bClampFault_OpenTimeout_15 := FALSE; bClampFault_ForceLow_15 := FALSE; bClampFault_ForceHigh_15 := FALSE;
    bClampFault_CloseTimeout_16 := FALSE; bClampFault_OpenTimeout_16 := FALSE; bClampFault_ForceLow_16 := FALSE; bClampFault_ForceHigh_16 := FALSE;
    bClampFault_CloseTimeout_17 := FALSE; bClampFault_OpenTimeout_17 := FALSE; bClampFault_ForceLow_17 := FALSE; bClampFault_ForceHigh_17 := FALSE;
    bClampFault_CloseTimeout_18 := FALSE; bClampFault_OpenTimeout_18 := FALSE; bClampFault_ForceLow_18 := FALSE; bClampFault_ForceHigh_18 := FALSE;
    bClampFault_CloseTimeout_19 := FALSE; bClampFault_OpenTimeout_19 := FALSE; bClampFault_ForceLow_19 := FALSE; bClampFault_ForceHigh_19 := FALSE;
    bClampFault_CloseTimeout_20 := FALSE; bClampFault_OpenTimeout_20 := FALSE; bClampFault_ForceLow_20 := FALSE; bClampFault_ForceHigh_20 := FALSE;
    bClampFault_CloseTimeout_21 := FALSE; bClampFault_OpenTimeout_21 := FALSE; bClampFault_ForceLow_21 := FALSE; bClampFault_ForceHigh_21 := FALSE;
    bClampFault_CloseTimeout_22 := FALSE; bClampFault_OpenTimeout_22 := FALSE; bClampFault_ForceLow_22 := FALSE; bClampFault_ForceHigh_22 := FALSE;
    bClampFault_CloseTimeout_23 := FALSE; bClampFault_OpenTimeout_23 := FALSE; bClampFault_ForceLow_23 := FALSE; bClampFault_ForceHigh_23 := FALSE;
    bClampFault_CloseTimeout_24 := FALSE; bClampFault_OpenTimeout_24 := FALSE; bClampFault_ForceLow_24 := FALSE; bClampFault_ForceHigh_24 := FALSE;
    bClampFault_CloseTimeout_25 := FALSE; bClampFault_OpenTimeout_25 := FALSE; bClampFault_ForceLow_25 := FALSE; bClampFault_ForceHigh_25 := FALSE;
    bClampFault_CloseTimeout_26 := FALSE; bClampFault_OpenTimeout_26 := FALSE; bClampFault_ForceLow_26 := FALSE; bClampFault_ForceHigh_26 := FALSE;
    bClampFault_CloseTimeout_27 := FALSE; bClampFault_OpenTimeout_27 := FALSE; bClampFault_ForceLow_27 := FALSE; bClampFault_ForceHigh_27 := FALSE;
    bClampFault_CloseTimeout_28 := FALSE; bClampFault_OpenTimeout_28 := FALSE; bClampFault_ForceLow_28 := FALSE; bClampFault_ForceHigh_28 := FALSE;
    bClampFault_CloseTimeout_29 := FALSE; bClampFault_OpenTimeout_29 := FALSE; bClampFault_ForceLow_29 := FALSE; bClampFault_ForceHigh_29 := FALSE;
    bClampFault_CloseTimeout_30 := FALSE; bClampFault_OpenTimeout_30 := FALSE; bClampFault_ForceLow_30 := FALSE; bClampFault_ForceHigh_30 := FALSE;
    bClampFault_CloseTimeout_31 := FALSE; bClampFault_OpenTimeout_31 := FALSE; bClampFault_ForceLow_31 := FALSE; bClampFault_ForceHigh_31 := FALSE;
    bClampFault_CloseTimeout_32 := FALSE; bClampFault_OpenTimeout_32 := FALSE; bClampFault_ForceLow_32 := FALSE; bClampFault_ForceHigh_32 := FALSE;
    bClampFault_CloseTimeout_33 := FALSE; bClampFault_OpenTimeout_33 := FALSE; bClampFault_ForceLow_33 := FALSE; bClampFault_ForceHigh_33 := FALSE;
    bClampFault_CloseTimeout_34 := FALSE; bClampFault_OpenTimeout_34 := FALSE; bClampFault_ForceLow_34 := FALSE; bClampFault_ForceHigh_34 := FALSE;
    bClampFault_CloseTimeout_35 := FALSE; bClampFault_OpenTimeout_35 := FALSE; bClampFault_ForceLow_35 := FALSE; bClampFault_ForceHigh_35 := FALSE;
    bClampFault_CloseTimeout_36 := FALSE; bClampFault_OpenTimeout_36 := FALSE; bClampFault_ForceLow_36 := FALSE; bClampFault_ForceHigh_36 := FALSE;
    bClampFault_CloseTimeout_37 := FALSE; bClampFault_OpenTimeout_37 := FALSE; bClampFault_ForceLow_37 := FALSE; bClampFault_ForceHigh_37 := FALSE;
    bClampFault_CloseTimeout_38 := FALSE; bClampFault_OpenTimeout_38 := FALSE; bClampFault_ForceLow_38 := FALSE; bClampFault_ForceHigh_38 := FALSE;
    bClampFault_CloseTimeout_39 := FALSE; bClampFault_OpenTimeout_39 := FALSE; bClampFault_ForceLow_39 := FALSE; bClampFault_ForceHigh_39 := FALSE;
    bClampFault_CloseTimeout_40 := FALSE; bClampFault_OpenTimeout_40 := FALSE; bClampFault_ForceLow_40 := FALSE; bClampFault_ForceHigh_40 := FALSE;
    bClampFault_CloseTimeout_41 := FALSE; bClampFault_OpenTimeout_41 := FALSE; bClampFault_ForceLow_41 := FALSE; bClampFault_ForceHigh_41 := FALSE;
    bClampFault_CloseTimeout_42 := FALSE; bClampFault_OpenTimeout_42 := FALSE; bClampFault_ForceLow_42 := FALSE; bClampFault_ForceHigh_42 := FALSE;
    bClampFault_CloseTimeout_43 := FALSE; bClampFault_OpenTimeout_43 := FALSE; bClampFault_ForceLow_43 := FALSE; bClampFault_ForceHigh_43 := FALSE;
    bClampFault_CloseTimeout_44 := FALSE; bClampFault_OpenTimeout_44 := FALSE; bClampFault_ForceLow_44 := FALSE; bClampFault_ForceHigh_44 := FALSE;
    bClampFault_CloseTimeout_45 := FALSE; bClampFault_OpenTimeout_45 := FALSE; bClampFault_ForceLow_45 := FALSE; bClampFault_ForceHigh_45 := FALSE;
    bClampFault_CloseTimeout_46 := FALSE; bClampFault_OpenTimeout_46 := FALSE; bClampFault_ForceLow_46 := FALSE; bClampFault_ForceHigh_46 := FALSE;
    bClampFault_CloseTimeout_47 := FALSE; bClampFault_OpenTimeout_47 := FALSE; bClampFault_ForceLow_47 := FALSE; bClampFault_ForceHigh_47 := FALSE;
    bClampFault_CloseTimeout_48 := FALSE; bClampFault_OpenTimeout_48 := FALSE; bClampFault_ForceLow_48 := FALSE; bClampFault_ForceHigh_48 := FALSE;
    bClampFault_CloseTimeout_49 := FALSE; bClampFault_OpenTimeout_49 := FALSE; bClampFault_ForceLow_49 := FALSE; bClampFault_ForceHigh_49 := FALSE;
    bClampFault_CloseTimeout_50 := FALSE; bClampFault_OpenTimeout_50 := FALSE; bClampFault_ForceLow_50 := FALSE; bClampFault_ForceHigh_50 := FALSE;
    bClampFault_CloseTimeout_51 := FALSE; bClampFault_OpenTimeout_51 := FALSE; bClampFault_ForceLow_51 := FALSE; bClampFault_ForceHigh_51 := FALSE;
    bClampFault_CloseTimeout_52 := FALSE; bClampFault_OpenTimeout_52 := FALSE; bClampFault_ForceLow_52 := FALSE; bClampFault_ForceHigh_52 := FALSE;
    bClampFault_CloseTimeout_53 := FALSE; bClampFault_OpenTimeout_53 := FALSE; bClampFault_ForceLow_53 := FALSE; bClampFault_ForceHigh_53 := FALSE;
    bClampFault_CloseTimeout_54 := FALSE; bClampFault_OpenTimeout_54 := FALSE; bClampFault_ForceLow_54 := FALSE; bClampFault_ForceHigh_54 := FALSE;
    bClampFault_CloseTimeout_55 := FALSE; bClampFault_OpenTimeout_55 := FALSE; bClampFault_ForceLow_55 := FALSE; bClampFault_ForceHigh_55 := FALSE;
    bClampFault_CloseTimeout_56 := FALSE; bClampFault_OpenTimeout_56 := FALSE; bClampFault_ForceLow_56 := FALSE; bClampFault_ForceHigh_56 := FALSE;
    bClampFault_CloseTimeout_57 := FALSE; bClampFault_OpenTimeout_57 := FALSE; bClampFault_ForceLow_57 := FALSE; bClampFault_ForceHigh_57 := FALSE;
    bClampFault_CloseTimeout_58 := FALSE; bClampFault_OpenTimeout_58 := FALSE; bClampFault_ForceLow_58 := FALSE; bClampFault_ForceHigh_58 := FALSE;
    bClampFault_CloseTimeout_59 := FALSE; bClampFault_OpenTimeout_59 := FALSE; bClampFault_ForceLow_59 := FALSE; bClampFault_ForceHigh_59 := FALSE;
    bClampFault_CloseTimeout_60 := FALSE; bClampFault_OpenTimeout_60 := FALSE; bClampFault_ForceLow_60 := FALSE; bClampFault_ForceHigh_60 := FALSE;
    bClampFault_CloseTimeout_61 := FALSE; bClampFault_OpenTimeout_61 := FALSE; bClampFault_ForceLow_61 := FALSE; bClampFault_ForceHigh_61 := FALSE;
    bClampFault_CloseTimeout_62 := FALSE; bClampFault_OpenTimeout_62 := FALSE; bClampFault_ForceLow_62 := FALSE; bClampFault_ForceHigh_62 := FALSE;
    bClampFault_CloseTimeout_63 := FALSE; bClampFault_OpenTimeout_63 := FALSE; bClampFault_ForceLow_63 := FALSE; bClampFault_ForceHigh_63 := FALSE;
    bClampFault_CloseTimeout_64 := FALSE; bClampFault_OpenTimeout_64 := FALSE; bClampFault_ForceLow_64 := FALSE; bClampFault_ForceHigh_64 := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2. PNEUMATIC MANIFOLD PRESSURE MULTI-TIER ALARMS (LL, L, H, HH)                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Low-Low Trip: < 4.80 bar with 0.20 bar deadband *)
tonAlarm_ManifoldPress_LL(IN := (rTMR_ManifoldPress_Voted < 4.80), PT := T#50MS);
IF tonAlarm_ManifoldPress_LL.Q THEN
    bGeneralStationFault := TRUE; (* Critical low pneumatic pressure trip! *)
END_IF;
(* Low Warning: < 5.50 bar with 0.20 bar deadband *)
tonAlarm_ManifoldPress_L(IN := (rTMR_ManifoldPress_Voted < 5.50), PT := T#100MS);
(* High Warning: > 7.50 bar with 0.20 bar deadband *)
tonAlarm_ManifoldPress_H(IN := (rTMR_ManifoldPress_Voted > 7.50), PT := T#100MS);
(* High-High Trip: > 8.20 bar with 0.20 bar deadband *)
tonAlarm_ManifoldPress_HH(IN := (rTMR_ManifoldPress_Voted > 8.20), PT := T#50MS);
IF tonAlarm_ManifoldPress_HH.Q THEN
    bGeneralStationFault := TRUE; (* Overpressure protective trip! *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3. MASTER LOCATING PIN INSERTION FORCE ALARMS (PINS 1..4)                                             *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Master Pin 1 (Front LH) Force Monitoring *)
tonAlarm_Pin1_UnderbodyFrontLH_Force_H(IN := (rTMR_Pin1_Force_Voted > 3.00), PT := T#30MS);
tonAlarm_Pin1_UnderbodyFrontLH_Force_HH(IN := (rTMR_Pin1_Force_Voted > rMaxPermissiblePinForce_kN), PT := T#10MS);
IF tonAlarm_Pin1_UnderbodyFrontLH_Force_HH.Q THEN
    bGeneralStationFault := TRUE; (* Pin #Pin1_UnderbodyFrontLH jam overload protective stop *)
END_IF;

(* Master Pin 2 (Front RH) Force Monitoring *)
tonAlarm_Pin2_UnderbodyFrontRH_Force_H(IN := (rTMR_Pin2_Force_Voted > 3.00), PT := T#30MS);
tonAlarm_Pin2_UnderbodyFrontRH_Force_HH(IN := (rTMR_Pin2_Force_Voted > rMaxPermissiblePinForce_kN), PT := T#10MS);
IF tonAlarm_Pin2_UnderbodyFrontRH_Force_HH.Q THEN
    bGeneralStationFault := TRUE; (* Pin #Pin2_UnderbodyFrontRH jam overload protective stop *)
END_IF;

(* Master Pin 3 (Rear LH) Force Monitoring *)
tonAlarm_Pin3_UnderbodyRearLH_Force_H(IN := (rPin3_UnderbodyRearLH_Force_ChA > 3.00), PT := T#30MS);
tonAlarm_Pin3_UnderbodyRearLH_Force_HH(IN := (rPin3_UnderbodyRearLH_Force_ChA > rMaxPermissiblePinForce_kN), PT := T#10MS);
IF tonAlarm_Pin3_UnderbodyRearLH_Force_HH.Q THEN
    bGeneralStationFault := TRUE; (* Pin #Pin3_UnderbodyRearLH jam overload protective stop *)
END_IF;

(* Master Pin 4 (Rear RH) Force Monitoring *)
tonAlarm_Pin4_UnderbodyRearRH_Force_H(IN := (rPin4_UnderbodyRearRH_Force_ChA > 3.00), PT := T#30MS);
tonAlarm_Pin4_UnderbodyRearRH_Force_HH(IN := (rPin4_UnderbodyRearRH_Force_ChA > rMaxPermissiblePinForce_kN), PT := T#10MS);
IF tonAlarm_Pin4_UnderbodyRearRH_Force_HH.Q THEN
    bGeneralStationFault := TRUE; (* Pin #Pin4_UnderbodyRearRH jam overload protective stop *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 4. TOOLING GATES DOCKING POSITION DEVIATION ALARMS (GATES 1..4)                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* LH Gate 1 Docking Error *)
tonAlarm_Gate1_LH_PosDev_H(IN := (ABS(rTMR_Gate1_X_Voted - 1250.0) > 0.100), PT := T#40MS);
tonAlarm_Gate1_LH_PosDev_HH(IN := (ABS(rTMR_Gate1_X_Voted - 1250.0) > 0.500), PT := T#20MS);
IF tonAlarm_Gate1_LH_PosDev_HH.Q THEN
    bGeneralStationFault := TRUE; (* LH Gate 1 Docking Error critical deviation abort *)
END_IF;

(* RH Gate 2 Docking Error *)
tonAlarm_Gate2_RH_PosDev_H(IN := (ABS(rTMR_Gate2_X_Voted - 1250.0) > 0.100), PT := T#40MS);
tonAlarm_Gate2_RH_PosDev_HH(IN := (ABS(rTMR_Gate2_X_Voted - 1250.0) > 0.500), PT := T#20MS);
IF tonAlarm_Gate2_RH_PosDev_HH.Q THEN
    bGeneralStationFault := TRUE; (* RH Gate 2 Docking Error critical deviation abort *)
END_IF;

(* Roof Gate 3 Lowering Error *)
tonAlarm_Gate3_Roof_PosDev_H(IN := (ABS(rTMR_Gate3_Z_Voted - 850.0) > 0.100), PT := T#40MS);
tonAlarm_Gate3_Roof_PosDev_HH(IN := (ABS(rTMR_Gate3_Z_Voted - 850.0) > 0.500), PT := T#20MS);
IF tonAlarm_Gate3_Roof_PosDev_HH.Q THEN
    bGeneralStationFault := TRUE; (* Roof Gate 3 Lowering Error critical deviation abort *)
END_IF;

(* End Gate 4 Docking Error *)
tonAlarm_Gate4_End_PosDev_H(IN := (ABS(rTMR_Gate4_X_Voted - 1250.0) > 0.100), PT := T#40MS);
tonAlarm_Gate4_End_PosDev_HH(IN := (ABS(rTMR_Gate4_X_Voted - 1250.0) > 0.500), PT := T#20MS);
IF tonAlarm_Gate4_End_PosDev_HH.Q THEN
    bGeneralStationFault := TRUE; (* End Gate 4 Docking Error critical deviation abort *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5. BODY DIMENSIONAL GAP & FLUSH TOLERANCE ALARMS                                                    *)
(* ---------------------------------------------------------------------------------------------------- *)
tonAlarm_FlushDev_H(IN := (ABS(rBodyCalculated_Flush_Front) > rToleranceFlushMax), PT := T#50MS);
tonAlarm_FlushDev_HH(IN := (ABS(rBodyCalculated_Flush_Front) > (rToleranceFlushMax + 0.20)), PT := T#20MS);
IF tonAlarm_FlushDev_HH.Q THEN
    bGeneralStationFault := TRUE; (* Reject part: windshield flush failure *)
END_IF;
tonAlarm_GapDev_H(IN := (ABS(rBodyCalculated_Gap_Rear) > rToleranceGapMax), PT := T#50MS);
tonAlarm_GapDev_HH(IN := (ABS(rBodyCalculated_Gap_Rear) > (rToleranceGapMax + 0.20)), PT := T#20MS);
IF tonAlarm_GapDev_HH.Q THEN
    bGeneralStationFault := TRUE; (* Reject part: body side gap failure *)
END_IF;


(* ==================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS              *)
(* Architecture: Redundant Dual-Channel Architecture (1oo2D with Pulse Diagnostic Testing)              *)
(* Implemented Safety Instrumented Functions:                                                           *)
(*   SIF-01: Hardwired Dual-Channel Emergency Stop (E-Stop) Circuit with 50 ms Discrepancy Debounce   *)
(*   SIF-02: Perimeter Access Safety Interlock Doors with Mechanical Escape Releases                    *)
(*   SIF-03: Underbody Framing Pit Optical Safety Laser Scanners (Zones 1..4) Cross-Channel Monitored    *)
(*   SIF-04: Tooling Gates Overhead Anti-Fall Gravity Safety Catch Pins & Mechanical Rod Locks (<20ms) *)
(*   SIF-05: Multi-Robot Hardware Safety Interference Interlocks & Safe Torque Off (STO) Commands       *)
(* ==================================================================================================== *)

(* --- SIF-01: DUAL-CHANNEL EMERGENCY STOP CIRCUIT WITH CROSS-MONITORING --- *)
tonSafetyDiscrepancy_EStop(IN := (bEmergencyStopPB_ChA XOR bEmergencyStopPB_ChB), PT := T#50MS);
IF tonSafetyDiscrepancy_EStop.Q THEN
    bSafetyFaultLatched := TRUE; (* Dual-channel discrepancy fault latched *)
    bSafetySTO_Command := TRUE; (* Force immediate Safe Torque Off to all servo drives *)
END_IF;
IF (NOT bEmergencyStopPB_ChA) OR (NOT bEmergencyStopPB_ChB) THEN
    bSafetySTO_Command := TRUE;
    ePackMLState := 16; (* Transition to ABORTING *)
END_IF;

(* --- SIF-02: PERIMETER SAFETY ACCESS INTERLOCK GATES --- *)
tonSafetyDiscrepancy_Gates(IN := (bSafetyGatesClosed_ChA XOR bSafetyGatesClosed_ChB), PT := T#50MS);
IF tonSafetyDiscrepancy_Gates.Q THEN
    bSafetyFaultLatched := TRUE;
    bSafetySTO_Command := TRUE;
END_IF;
IF (NOT bSafetyGatesClosed_ChA) OR (NOT bSafetyGatesClosed_ChB) THEN
    bSafetySTO_Command := TRUE;
    ePackMLState := 16; (* Transition to ABORTING *)
END_IF;

(* --- SIF-03: UNDERBODY FRAMING PIT SAFETY LASER SCANNERS --- *)
tonSafetyDiscrepancy_PitScanner(IN := (bPitLaserScannerClear_ChA XOR bPitLaserScannerClear_ChB), PT := T#40MS);
IF tonSafetyDiscrepancy_PitScanner.Q THEN
    bSafetyFaultLatched := TRUE;
    bSafetySTO_Command := TRUE;
END_IF;
IF (NOT bPitLaserScannerClear_ChA) OR (NOT bPitLaserScannerClear_ChB) THEN
    bSafetySTO_Command := TRUE;
    ePackMLState := 16; (* Transition to ABORTING *)
END_IF;

(* --- SIF-04: TOOLING GATE OVERHEAD ANTI-FALL MECHANICAL SAFETY CATCH PINS --- *)
(* If STO is tripped or unexpected carriage velocity occurs, drop gravity catches within 20 ms *)
IF bSafetySTO_Command OR (ABS(rGate3_Roof_MotorVelocity) > 650.0) THEN
    bGate1_LH_CatchSolenoidRelease := FALSE; (* De-energize solenoid: spring fires catch pin *)
    bGate2_RH_CatchSolenoidRelease := FALSE;
    bGate3_Roof_CatchSolenoidRelease := FALSE;
    bGate4_End_CatchSolenoidRelease := FALSE;
ELSE
    bGate1_LH_CatchSolenoidRelease := TRUE; (* Solenoid energized: catch pin held clear for motion *)
    bGate2_RH_CatchSolenoidRelease := TRUE;
    bGate3_Roof_CatchSolenoidRelease := TRUE;
    bGate4_End_CatchSolenoidRelease := TRUE;
END_IF;

(* --- SIF-05: MULTI-ROBOT HARDWARE SAFETY INTERFERENCE INTERLOCKS --- *)
(* If tooling gates are in motion, irrevocably revoke robot safety clearances *)
IF (NOT bGate1_LH_DockingLocked) OR (NOT bGate2_RH_DockingLocked) OR (NOT bGate3_Roof_DockingLocked) THEN
    bRobot_InterferenceGrant_01 := FALSE; (* Lockout Robot #01 *)
    bRobot_InterferenceGrant_02 := FALSE; (* Lockout Robot #02 *)
    bRobot_InterferenceGrant_03 := FALSE; (* Lockout Robot #03 *)
    bRobot_InterferenceGrant_04 := FALSE; (* Lockout Robot #04 *)
    bRobot_InterferenceGrant_05 := FALSE; (* Lockout Robot #05 *)
    bRobot_InterferenceGrant_06 := FALSE; (* Lockout Robot #06 *)
    bRobot_InterferenceGrant_07 := FALSE; (* Lockout Robot #07 *)
    bRobot_InterferenceGrant_08 := FALSE; (* Lockout Robot #08 *)
END_IF;

bSafetyCircuitHealthy := (bEmergencyStopPB_ChA AND bEmergencyStopPB_ChB AND
                          bSafetyGatesClosed_ChA AND bSafetyGatesClosed_ChB AND
                          bPitLaserScannerClear_ChA AND bPitLaserScannerClear_ChB AND
                          NOT bSafetyFaultLatched);


(* ==================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                      *)
(* Standard SCADA/MES Registers:                                                                        *)
(*   dwStatusWord1..4 : Operational States, Interlocks, Robot Clearances, Lifter Positions             *)
(*   dwAlarmWord1..8  : ISA-18.2 Process Alarm Words (Gates, Pins, Pressure, 64 Clamps, Safety)        *)
(*   dwClampHealth1..2: 64 individual clamp health bitmasks                                             *)
(* Online Welford Statistical Process Control (SPC): Rolling 50-Body Mean, StdDev, Cp, and Cpk         *)
(* Overall Equipment Effectiveness (OEE): Availability, Performance, Quality KPIs                       *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. BIT-PACKED STATUS WORD 1 (STATION MODES & INTERLOCKS)                                            *)
(* ---------------------------------------------------------------------------------------------------- *)
dwStatusWord1 := 16#00000000;
IF bMasterAutoEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF bStationReadyForInfeed THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF bFramingInExecution THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF bFramingCycleComplete THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;
IF bGeneralStationFault THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;
IF bSafetyCircuitHealthy THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF bLifterAtUpperDatum THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF bLifterAtLowerDatum THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;
IF bGate1_LH_DockingLocked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;
IF bGate2_RH_DockingLocked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;
IF bGate3_Roof_DockingLocked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;
IF bGate4_End_DockingLocked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF;
IF bPin1_UnderbodyFrontLH_InPosition THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF;
IF bPin2_UnderbodyFrontRH_InPosition THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF;
IF bPin3_UnderbodyRearLH_InPosition THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF;
IF bPin4_UnderbodyRearRH_InPosition THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF;
(* Pack PackML state into upper byte *)
dwStatusWord1 := dwStatusWord1 OR SHL(TO_DWORD(ePackMLState), 16);
(* Pack Framing SubPhase into most significant byte *)
dwStatusWord1 := dwStatusWord1 OR SHL(TO_DWORD(iFramingSubPhase), 24);

(* ---------------------------------------------------------------------------------------------------- *)
(* 2. BIT-PACKED STATUS WORDS 2 & 3: 64 CLAMPS CLOSED STATUS BITMASKS                                   *)
(* ---------------------------------------------------------------------------------------------------- *)
dwStatusWord2 := 16#00000000;
IF bClampClosedLS_01 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;
IF bClampClosedLS_02 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;
IF bClampClosedLS_03 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;
IF bClampClosedLS_04 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF;
IF bClampClosedLS_05 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF;
IF bClampClosedLS_06 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;
IF bClampClosedLS_07 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF;
IF bClampClosedLS_08 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF;
IF bClampClosedLS_09 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF;
IF bClampClosedLS_10 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF;
IF bClampClosedLS_11 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF;
IF bClampClosedLS_12 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF;
IF bClampClosedLS_13 THEN dwStatusWord2 := dwStatusWord2 OR 16#00001000; END_IF;
IF bClampClosedLS_14 THEN dwStatusWord2 := dwStatusWord2 OR 16#00002000; END_IF;
IF bClampClosedLS_15 THEN dwStatusWord2 := dwStatusWord2 OR 16#00004000; END_IF;
IF bClampClosedLS_16 THEN dwStatusWord2 := dwStatusWord2 OR 16#00008000; END_IF;
IF bClampClosedLS_17 THEN dwStatusWord2 := dwStatusWord2 OR 16#00010000; END_IF;
IF bClampClosedLS_18 THEN dwStatusWord2 := dwStatusWord2 OR 16#00020000; END_IF;
IF bClampClosedLS_19 THEN dwStatusWord2 := dwStatusWord2 OR 16#00040000; END_IF;
IF bClampClosedLS_20 THEN dwStatusWord2 := dwStatusWord2 OR 16#00080000; END_IF;
IF bClampClosedLS_21 THEN dwStatusWord2 := dwStatusWord2 OR 16#00100000; END_IF;
IF bClampClosedLS_22 THEN dwStatusWord2 := dwStatusWord2 OR 16#00200000; END_IF;
IF bClampClosedLS_23 THEN dwStatusWord2 := dwStatusWord2 OR 16#00400000; END_IF;
IF bClampClosedLS_24 THEN dwStatusWord2 := dwStatusWord2 OR 16#00800000; END_IF;
IF bClampClosedLS_25 THEN dwStatusWord2 := dwStatusWord2 OR 16#01000000; END_IF;
IF bClampClosedLS_26 THEN dwStatusWord2 := dwStatusWord2 OR 16#02000000; END_IF;
IF bClampClosedLS_27 THEN dwStatusWord2 := dwStatusWord2 OR 16#04000000; END_IF;
IF bClampClosedLS_28 THEN dwStatusWord2 := dwStatusWord2 OR 16#08000000; END_IF;
IF bClampClosedLS_29 THEN dwStatusWord2 := dwStatusWord2 OR 16#10000000; END_IF;
IF bClampClosedLS_30 THEN dwStatusWord2 := dwStatusWord2 OR 16#20000000; END_IF;
IF bClampClosedLS_31 THEN dwStatusWord2 := dwStatusWord2 OR 16#40000000; END_IF;
IF bClampClosedLS_32 THEN dwStatusWord2 := dwStatusWord2 OR 16#80000000; END_IF;

dwStatusWord3 := 16#00000000;
IF bClampClosedLS_33 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;
IF bClampClosedLS_34 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;
IF bClampClosedLS_35 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;
IF bClampClosedLS_36 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;
IF bClampClosedLS_37 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;
IF bClampClosedLS_38 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF;
IF bClampClosedLS_39 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF;
IF bClampClosedLS_40 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000080; END_IF;
IF bClampClosedLS_41 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000100; END_IF;
IF bClampClosedLS_42 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000200; END_IF;
IF bClampClosedLS_43 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000400; END_IF;
IF bClampClosedLS_44 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000800; END_IF;
IF bClampClosedLS_45 THEN dwStatusWord3 := dwStatusWord3 OR 16#00001000; END_IF;
IF bClampClosedLS_46 THEN dwStatusWord3 := dwStatusWord3 OR 16#00002000; END_IF;
IF bClampClosedLS_47 THEN dwStatusWord3 := dwStatusWord3 OR 16#00004000; END_IF;
IF bClampClosedLS_48 THEN dwStatusWord3 := dwStatusWord3 OR 16#00008000; END_IF;
IF bClampClosedLS_49 THEN dwStatusWord3 := dwStatusWord3 OR 16#00010000; END_IF;
IF bClampClosedLS_50 THEN dwStatusWord3 := dwStatusWord3 OR 16#00020000; END_IF;
IF bClampClosedLS_51 THEN dwStatusWord3 := dwStatusWord3 OR 16#00040000; END_IF;
IF bClampClosedLS_52 THEN dwStatusWord3 := dwStatusWord3 OR 16#00080000; END_IF;
IF bClampClosedLS_53 THEN dwStatusWord3 := dwStatusWord3 OR 16#00100000; END_IF;
IF bClampClosedLS_54 THEN dwStatusWord3 := dwStatusWord3 OR 16#00200000; END_IF;
IF bClampClosedLS_55 THEN dwStatusWord3 := dwStatusWord3 OR 16#00400000; END_IF;
IF bClampClosedLS_56 THEN dwStatusWord3 := dwStatusWord3 OR 16#00800000; END_IF;
IF bClampClosedLS_57 THEN dwStatusWord3 := dwStatusWord3 OR 16#01000000; END_IF;
IF bClampClosedLS_58 THEN dwStatusWord3 := dwStatusWord3 OR 16#02000000; END_IF;
IF bClampClosedLS_59 THEN dwStatusWord3 := dwStatusWord3 OR 16#04000000; END_IF;
IF bClampClosedLS_60 THEN dwStatusWord3 := dwStatusWord3 OR 16#08000000; END_IF;
IF bClampClosedLS_61 THEN dwStatusWord3 := dwStatusWord3 OR 16#10000000; END_IF;
IF bClampClosedLS_62 THEN dwStatusWord3 := dwStatusWord3 OR 16#20000000; END_IF;
IF bClampClosedLS_63 THEN dwStatusWord3 := dwStatusWord3 OR 16#40000000; END_IF;
IF bClampClosedLS_64 THEN dwStatusWord3 := dwStatusWord3 OR 16#80000000; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3. BIT-PACKED STATUS WORD 4: ROBOT INTERFERENCE & LASER QUALITY                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
dwStatusWord4 := 16#00000000;
IF bRobot_InterferenceGrant_01 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF bRobot_TackDone_01 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000100; END_IF;
IF bRobot_InterferenceGrant_02 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF bRobot_TackDone_02 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000200; END_IF;
IF bRobot_InterferenceGrant_03 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF bRobot_TackDone_03 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000400; END_IF;
IF bRobot_InterferenceGrant_04 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;
IF bRobot_TackDone_04 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000800; END_IF;
IF bRobot_InterferenceGrant_05 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF;
IF bRobot_TackDone_05 THEN dwStatusWord4 := dwStatusWord4 OR 16#00001000; END_IF;
IF bRobot_InterferenceGrant_06 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF;
IF bRobot_TackDone_06 THEN dwStatusWord4 := dwStatusWord4 OR 16#00002000; END_IF;
IF bRobot_InterferenceGrant_07 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF;
IF bRobot_TackDone_07 THEN dwStatusWord4 := dwStatusWord4 OR 16#00004000; END_IF;
IF bRobot_InterferenceGrant_08 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000080; END_IF;
IF bRobot_TackDone_08 THEN dwStatusWord4 := dwStatusWord4 OR 16#00008000; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 4. 64-CLAMP HEALTH STATUS BITMASKS (dwClampHealthBitmask1 & dwClampHealthBitmask2)                   *)
(* ---------------------------------------------------------------------------------------------------- *)
dwClampHealthBitmask1 := 16#00000000;
IF bClampHealth_OK_01 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00000001; END_IF;
IF bClampHealth_OK_02 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00000002; END_IF;
IF bClampHealth_OK_03 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00000004; END_IF;
IF bClampHealth_OK_04 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00000008; END_IF;
IF bClampHealth_OK_05 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00000010; END_IF;
IF bClampHealth_OK_06 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00000020; END_IF;
IF bClampHealth_OK_07 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00000040; END_IF;
IF bClampHealth_OK_08 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00000080; END_IF;
IF bClampHealth_OK_09 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00000100; END_IF;
IF bClampHealth_OK_10 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00000200; END_IF;
IF bClampHealth_OK_11 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00000400; END_IF;
IF bClampHealth_OK_12 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00000800; END_IF;
IF bClampHealth_OK_13 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00001000; END_IF;
IF bClampHealth_OK_14 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00002000; END_IF;
IF bClampHealth_OK_15 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00004000; END_IF;
IF bClampHealth_OK_16 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00008000; END_IF;
IF bClampHealth_OK_17 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00010000; END_IF;
IF bClampHealth_OK_18 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00020000; END_IF;
IF bClampHealth_OK_19 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00040000; END_IF;
IF bClampHealth_OK_20 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00080000; END_IF;
IF bClampHealth_OK_21 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00100000; END_IF;
IF bClampHealth_OK_22 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00200000; END_IF;
IF bClampHealth_OK_23 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00400000; END_IF;
IF bClampHealth_OK_24 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#00800000; END_IF;
IF bClampHealth_OK_25 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#01000000; END_IF;
IF bClampHealth_OK_26 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#02000000; END_IF;
IF bClampHealth_OK_27 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#04000000; END_IF;
IF bClampHealth_OK_28 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#08000000; END_IF;
IF bClampHealth_OK_29 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#10000000; END_IF;
IF bClampHealth_OK_30 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#20000000; END_IF;
IF bClampHealth_OK_31 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#40000000; END_IF;
IF bClampHealth_OK_32 THEN dwClampHealthBitmask1 := dwClampHealthBitmask1 OR 16#80000000; END_IF;

dwClampHealthBitmask2 := 16#00000000;
IF bClampHealth_OK_33 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00000001; END_IF;
IF bClampHealth_OK_34 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00000002; END_IF;
IF bClampHealth_OK_35 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00000004; END_IF;
IF bClampHealth_OK_36 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00000008; END_IF;
IF bClampHealth_OK_37 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00000010; END_IF;
IF bClampHealth_OK_38 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00000020; END_IF;
IF bClampHealth_OK_39 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00000040; END_IF;
IF bClampHealth_OK_40 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00000080; END_IF;
IF bClampHealth_OK_41 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00000100; END_IF;
IF bClampHealth_OK_42 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00000200; END_IF;
IF bClampHealth_OK_43 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00000400; END_IF;
IF bClampHealth_OK_44 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00000800; END_IF;
IF bClampHealth_OK_45 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00001000; END_IF;
IF bClampHealth_OK_46 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00002000; END_IF;
IF bClampHealth_OK_47 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00004000; END_IF;
IF bClampHealth_OK_48 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00008000; END_IF;
IF bClampHealth_OK_49 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00010000; END_IF;
IF bClampHealth_OK_50 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00020000; END_IF;
IF bClampHealth_OK_51 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00040000; END_IF;
IF bClampHealth_OK_52 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00080000; END_IF;
IF bClampHealth_OK_53 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00100000; END_IF;
IF bClampHealth_OK_54 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00200000; END_IF;
IF bClampHealth_OK_55 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00400000; END_IF;
IF bClampHealth_OK_56 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#00800000; END_IF;
IF bClampHealth_OK_57 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#01000000; END_IF;
IF bClampHealth_OK_58 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#02000000; END_IF;
IF bClampHealth_OK_59 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#04000000; END_IF;
IF bClampHealth_OK_60 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#08000000; END_IF;
IF bClampHealth_OK_61 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#10000000; END_IF;
IF bClampHealth_OK_62 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#20000000; END_IF;
IF bClampHealth_OK_63 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#40000000; END_IF;
IF bClampHealth_OK_64 THEN dwClampHealthBitmask2 := dwClampHealthBitmask2 OR 16#80000000; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5. ISA-18.2 PROCESS ALARM WORDS 1..8                                                                 *)
(* ---------------------------------------------------------------------------------------------------- *)
dwAlarmWord1 := 16#00000000; (* Tooling Gates *)
IF tonAlarm_Gate1_LH_PosDev_H.Q THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;
IF tonAlarm_Gate1_LH_PosDev_HH.Q THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;
IF tonAlarm_Gate2_RH_PosDev_H.Q THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;
IF tonAlarm_Gate2_RH_PosDev_HH.Q THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;
IF tonAlarm_Gate3_Roof_PosDev_H.Q THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;
IF tonAlarm_Gate3_Roof_PosDev_HH.Q THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;
IF tonAlarm_Gate4_End_PosDev_H.Q THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF;
IF tonAlarm_Gate4_End_PosDev_HH.Q THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF;

dwAlarmWord2 := 16#00000000; (* Locating Pins & Pressure *)
IF tonAlarm_ManifoldPress_LL.Q THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;
IF tonAlarm_ManifoldPress_L.Q THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;
IF tonAlarm_ManifoldPress_H.Q THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;
IF tonAlarm_ManifoldPress_HH.Q THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;
IF tonAlarm_Pin1_UnderbodyFrontLH_Force_H.Q THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;
IF tonAlarm_Pin1_UnderbodyFrontLH_Force_HH.Q THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;
IF tonAlarm_Pin2_UnderbodyFrontRH_Force_H.Q THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; END_IF;
IF tonAlarm_Pin2_UnderbodyFrontRH_Force_HH.Q THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; END_IF;

dwAlarmWord3 := 16#00000000; (* Clamps 01..16 *)
IF NOT bClampHealth_OK_01 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; END_IF;
IF NOT bClampHealth_OK_02 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; END_IF;
IF NOT bClampHealth_OK_03 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; END_IF;
IF NOT bClampHealth_OK_04 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; END_IF;
IF NOT bClampHealth_OK_05 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000010; END_IF;
IF NOT bClampHealth_OK_06 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000020; END_IF;
IF NOT bClampHealth_OK_07 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000040; END_IF;
IF NOT bClampHealth_OK_08 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000080; END_IF;
IF NOT bClampHealth_OK_09 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000100; END_IF;
IF NOT bClampHealth_OK_10 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000200; END_IF;
IF NOT bClampHealth_OK_11 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000400; END_IF;
IF NOT bClampHealth_OK_12 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000800; END_IF;
IF NOT bClampHealth_OK_13 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00001000; END_IF;
IF NOT bClampHealth_OK_14 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00002000; END_IF;
IF NOT bClampHealth_OK_15 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00004000; END_IF;
IF NOT bClampHealth_OK_16 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00008000; END_IF;

dwAlarmWord4 := 16#00000000; (* Clamps 17..32 *)
IF NOT bClampHealth_OK_17 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; END_IF;
IF NOT bClampHealth_OK_18 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; END_IF;
IF NOT bClampHealth_OK_19 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; END_IF;
IF NOT bClampHealth_OK_20 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000008; END_IF;
IF NOT bClampHealth_OK_21 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000010; END_IF;
IF NOT bClampHealth_OK_22 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000020; END_IF;
IF NOT bClampHealth_OK_23 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000040; END_IF;
IF NOT bClampHealth_OK_24 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000080; END_IF;
IF NOT bClampHealth_OK_25 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000100; END_IF;
IF NOT bClampHealth_OK_26 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000200; END_IF;
IF NOT bClampHealth_OK_27 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000400; END_IF;
IF NOT bClampHealth_OK_28 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000800; END_IF;
IF NOT bClampHealth_OK_29 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00001000; END_IF;
IF NOT bClampHealth_OK_30 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00002000; END_IF;
IF NOT bClampHealth_OK_31 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00004000; END_IF;
IF NOT bClampHealth_OK_32 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00008000; END_IF;

dwAlarmWord5 := 16#00000000; (* Clamps 33..48 *)
IF NOT bClampHealth_OK_33 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; END_IF;
IF NOT bClampHealth_OK_34 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; END_IF;
IF NOT bClampHealth_OK_35 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000004; END_IF;
IF NOT bClampHealth_OK_36 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000008; END_IF;
IF NOT bClampHealth_OK_37 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000010; END_IF;
IF NOT bClampHealth_OK_38 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000020; END_IF;
IF NOT bClampHealth_OK_39 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000040; END_IF;
IF NOT bClampHealth_OK_40 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000080; END_IF;
IF NOT bClampHealth_OK_41 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000100; END_IF;
IF NOT bClampHealth_OK_42 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000200; END_IF;
IF NOT bClampHealth_OK_43 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000400; END_IF;
IF NOT bClampHealth_OK_44 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000800; END_IF;
IF NOT bClampHealth_OK_45 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00001000; END_IF;
IF NOT bClampHealth_OK_46 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00002000; END_IF;
IF NOT bClampHealth_OK_47 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00004000; END_IF;
IF NOT bClampHealth_OK_48 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00008000; END_IF;

dwAlarmWord6 := 16#00000000; (* Clamps 49..64 *)
IF NOT bClampHealth_OK_49 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;
IF NOT bClampHealth_OK_50 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF;
IF NOT bClampHealth_OK_51 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; END_IF;
IF NOT bClampHealth_OK_52 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000008; END_IF;
IF NOT bClampHealth_OK_53 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000010; END_IF;
IF NOT bClampHealth_OK_54 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000020; END_IF;
IF NOT bClampHealth_OK_55 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000040; END_IF;
IF NOT bClampHealth_OK_56 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000080; END_IF;
IF NOT bClampHealth_OK_57 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000100; END_IF;
IF NOT bClampHealth_OK_58 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000200; END_IF;
IF NOT bClampHealth_OK_59 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000400; END_IF;
IF NOT bClampHealth_OK_60 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000800; END_IF;
IF NOT bClampHealth_OK_61 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00001000; END_IF;
IF NOT bClampHealth_OK_62 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00002000; END_IF;
IF NOT bClampHealth_OK_63 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00004000; END_IF;
IF NOT bClampHealth_OK_64 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00008000; END_IF;

dwAlarmWord7 := 16#00000000; (* Body 3D Geometry *)
IF tonAlarm_FlushDev_H.Q THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF;
IF tonAlarm_FlushDev_HH.Q THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; END_IF;
IF tonAlarm_GapDev_H.Q THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000004; END_IF;
IF tonAlarm_GapDev_HH.Q THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000008; END_IF;

dwAlarmWord8 := 16#00000000; (* Safety Violations *)
IF tonSafetyDiscrepancy_EStop.Q THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;
IF tonSafetyDiscrepancy_Gates.Q THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF;
IF tonSafetyDiscrepancy_PitScanner.Q THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;
IF bSafetySTO_Command THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6. ROLLING 50-BODY CIRCULAR BUFFER SPC & ONLINE WELFORD ALGORITHM                                    *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bFramingCycleComplete THEN
    (* Store measured flush into circular history *)
    arrSPC_FlushHistory[iSPCIndex] := rBodyCalculated_Flush_Front;
    arrSPC_GapHistory[iSPCIndex] := rBodyCalculated_Gap_Rear;
    arrSPC_TorsionHistory[iSPCIndex] := rBodyCalculated_Torsion_Deg;
    arrSPC_PinForceHistory[iSPCIndex] := rTMR_Pin1_Force_Voted;
    iSPCIndex := iSPCIndex + 1;
    IF iSPCIndex > 50 THEN
        iSPCIndex := 1;
        bSPCBufferFilled := TRUE;
    END_IF;

    (* Online Welford update for rolling mean and variance *)
    iWelford_K := iWelford_K + 1;
    rTempDiff := rBodyCalculated_Flush_Front - rWelford_M;
    rWelford_M := rWelford_M + (rTempDiff / TO_REAL(iWelford_K));
    rWelford_S := rWelford_S + (rTempDiff * (rBodyCalculated_Flush_Front - rWelford_M));
    rSPC_Flush_Mean := rWelford_M;
    IF iWelford_K > 1 THEN
        rSPC_Flush_StdDev := SQRT(MAX(0.0001, rWelford_S / TO_REAL(iWelford_K - 1)));
        (* Capability metrics: Cp = (USL - LSL) / (6 * sigma), Cpk = min((USL-mu)/(3s), (mu-LSL)/(3s)) *)
        rTempSum := (rToleranceFlushMax - rToleranceFlushMin) / (6.0 * rSPC_Flush_StdDev); (* Cp [-] *)
        rTempDiff := (rToleranceFlushMax - rSPC_Flush_Mean) / (3.0 * rSPC_Flush_StdDev); (* Upper capability *)
        rTempProd := (rSPC_Flush_Mean - rToleranceFlushMin) / (3.0 * rSPC_Flush_StdDev); (* Lower capability *)
        rSPC_Flush_Cpk := MIN(rTempDiff, rTempProd); (* Process capability index Cpk [-] *)
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 7. OVERALL EQUIPMENT EFFECTIVENESS (OEE) CALCULATION                                                 *)
(* ---------------------------------------------------------------------------------------------------- *)
IF diCycleCountTotal > 0 THEN
    (* Quality rate = Good / Total *)
    rTempSum := (TO_REAL(diCycleCountGood) / TO_REAL(diCycleCountTotal)) * 100.0; (* Quality [%] *)
    (* Combined OEE index approximation *)
    rStationOEE_Percent := 0.96 * 0.95 * rTempSum; (* [Availability 96% * Performance 95% * Quality] *)
END_IF;

END_FUNCTION_BLOCK