FUNCTION_BLOCK FB_Metallurgy_ColdRolling_5StandTandemMill_DynamicAGC_AFC
(*
====================================================================================================
  PROJECT:      LUMINA CYBER-PHYSICAL INDUSTRIAL AUTOMATION SYSTEMS ARCHITECTURE
  FACILITY:     5-STAND 6-HIGH TANDEM COLD ROLLING MILL (TCM) AUTOMATION ENGINE
  BLOCK:        FB_Metallurgy_ColdRolling_5StandTandemMill_DynamicAGC_AFC
  DESIGNATION:  DYNAMIC HYDRAULIC AGC, AFC, INTER-STAND TENSION, THERMAL CROWN & SAFETY SYSTEM
  STANDARD:     IEC 61131-3 EDITION 3 / IEC 61508 SIL 3 / ISO 13849-1 CAT 4 PL e / ISA-18.2 / PACKML
  TARGET CYCLE: 2.0 ms FAST DETERMINISTIC TASK SCAN (AGC/AFC CORE), 10.0 ms AUXILIARY CYCLE
  MATHEMATICS:  8x8 DISCRETE STATE-SPACE OBSERVER, RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD,
                32-ZONE CHEBYSHEV FLATNESS DECOMPOSITION, 2oo3 TMR SENSOR VOTING (4 TRIADS),
                BISRA MILL SPRING GAUGE PREDICTION, 50-COIL ROLLING SPC (Cp/Cpk), PACKML 17-STATE FSM
====================================================================================================
  PROCESS DESCRIPTION & CYBER-PHYSICAL GOVERNING EQUATIONS:
  --------------------------------------------------------------------------------------------------
  The 5-Stand 6-High Tandem Cold Rolling Mill processes pickled hot-rolled steel strip coils
  (entry thickness 1.80 to 6.00 mm [mm], strip width 800 to 1850 mm [mm]) into ultra-thin,
  high-precision cold-rolled strip (delivery thickness 0.18 to 2.50 mm [mm], tolerance +/- 0.5%)
  at mill delivery speeds up to 1800 m/min [m/min] under roll separating forces up to 30,000 kN [kN].

  1. HYDRAULIC AUTOMATIC GAUGE CONTROL (HAGC / AGC):
     - BISRA Mill Spring Model (Stand i = 1..5):
       h_out[i] = S_gap[i] + (F_roll[i] - F_zero[i]) / M_mill[i] + delta_thermal[i] + delta_wear[i] - delta_oilfilm[i]
       where M_mill is the mill housing longitudinal stiffness modulus [kN/mm].
     - Mass-Flow Gauge Calculation:
       h_out[i] = h_in[i] * (v_in[i] / v_out[i]) / (1.0 + forward_slip[i])
     - Feedforward AGC: Predicts gauge error propagation from Stand (i-1) to Stand i
       accounting for variable transport time delay tau[i] = L_interstand[i] / v_strip[i].
     - Feedback AGC: Corrects long-term exit drift via Stand 5 isotope/X-ray thickness gauge triad.

  2. DYNAMIC AUTOMATIC FLATNESS CONTROL (AFC):
     - 32-zone piezoceramic Shapemeter roll positioned at Stand 5 exit measures differential tension
       stress distribution sigma[j] across strip width zones j = 1..32 [N/mm2].
     - Flatness deviation in I-units: delta_I[j] = - (sigma[j] - sigma_mean) / E_Young * 1.0E5 [I-units].
     - Orthogonal Legendre / Chebyshev Polynomial Decomposition:
       * Lambda_1 (1st Order - Asymmetrical Tilt / Wedge) -> Corrected by differential gap (tilt) [um].
       * Lambda_2 (2nd Order - Parabolic Crown / Edge wave) -> Corrected by Work Roll Bending (WRB) [bar].
       * Lambda_4 (4th Order - Quartic / Quarter buckle) -> Corrected by Intermediate Roll Shifting (IRS) [mm]
         and Intermediate Roll Bending (IRB) [bar].
       * Lambda_high (Residual High-Order localized waves) -> Corrected by 32-Zone Segmented Roll Cooling Spray [%%].

  3. INTER-STAND STRIP HYDRAULIC TENSION LEVELLING:
     - Inter-stand tensiometer load-cell rolls regulate strip specific tension between stands:
       sigma_tension[i] = F_tension[i] / (strip_width * h_out[i]) [MPa].
     - Multivariable Speed-Gap Decoupling: Trims stand motor speeds (Stands 1..4) relative to master
       pivot stand (Stand 5) to prevent inter-stand strip snapping or looper slack cobbles.

  4. COLD STRIP THERMAL OIL LUBRICATION & ROLL THERMAL CROWN OBSERVER:
     - Emulsion lubrication system (water-oil emulsion 3.0 to 7.0 [%%], header pressure 4.0 to 12.0 [bar],
       temperature 45 to 65 [deg C]) minimizes friction coefficient mu = 0.025 to 0.055 in roll bite.
     - 2D Radial/Axial finite-difference thermal diffusion observer models work roll thermal expansion crown.

  5. ISO 13849-1 CATEGORY 4 PL e SAFETY INTERLOCK ARCHITECTURE:
     - Dual-channel redundant safety inputs with discrepancy cross-monitoring (<100 ms [ms]).
     - Cat 4 PL e fast hydraulic gap dump de-energization (<15 ms [ms]) in case of strip break,
       cobble detection, hydraulic pressure collapse, or perimeter optical light curtain breach.
====================================================================================================
*)

VAR_INPUT
    (* --- Mill Master Synchronization & Reference Commands --- *)
    i_bMillRunCommand                  : BOOL;         (* Master mill automatic run permissive command [BOOL] *)
    i_bMillEmergencyStopOperator       : BOOL;         (* Main pulpit master emergency stop hardwire channel 1 [BOOL] *)
    i_bMillEmergencyStopOperator_Ch2   : BOOL;         (* Main pulpit master emergency stop hardwire channel 2 [BOOL] *)
    i_rMasterSpeedReference            : REAL;         (* Mill master delivery linear line speed setpoint [m/min] *)
    i_rTargetExitThickness             : REAL;         (* Final delivery strip target nominal thickness [um] *)
    i_rTargetStripWidth                : REAL;         (* Nominal incoming strip width [mm] *)
    i_rTargetStripTension_S1S2         : REAL;         (* Target inter-stand strip total tension Stand 1-2 [kN] *)
    i_rTargetStripTension_S2S3         : REAL;         (* Target inter-stand strip total tension Stand 2-3 [kN] *)
    i_rTargetStripTension_S3S4         : REAL;         (* Target inter-stand strip total tension Stand 3-4 [kN] *)
    i_rTargetStripTension_S4S5         : REAL;         (* Target inter-stand strip total tension Stand 4-5 [kN] *)
    i_rTargetFlatnessDeadband          : REAL;         (* Permissible target flatness residual deadband [I-units] *)
    i_diStripSteelGradeID              : DINT;         (* Steel alloy grade identifier (1=LC, 2=ULC, 3=HSLA, 4=DP, 5=TRIP) [-] *)
    i_rStripYieldStressNominal         : REAL;         (* Nominal yield stress of incoming steel strip grade [MPa] *)

    (* --- Stand 1 Feedback Sensors & Actuator States --- *)
    i_rStand1_RollForce_DS             : REAL;         (* Stand 1 drive-side roll separating force load cell [kN] *)
    i_rStand1_RollForce_OS             : REAL;         (* Stand 1 operator-side roll separating force load cell [kN] *)
    i_rStand1_HAGC_Pos_DS              : REAL;         (* Stand 1 hydraulic AGC cylinder LVDT position drive-side [um] *)
    i_rStand1_HAGC_Pos_OS              : REAL;         (* Stand 1 hydraulic AGC cylinder LVDT position operator-side [um] *)
    i_rStand1_DriveSpeed_RPM           : REAL;         (* Stand 1 main drive motor rotational velocity [rpm] *)
    i_rStand1_MotorCurrent_Pct         : REAL;         (* Stand 1 main drive motor armature current relative to nominal [%] *)
    i_rStand1_WR_BendingPress_DS       : REAL;         (* Stand 1 work roll bending hydraulic pressure drive-side [bar] *)
    i_rStand1_WR_BendingPress_OS       : REAL;         (* Stand 1 work roll bending hydraulic pressure operator-side [bar] *)
    i_rStand1_IMR_ShiftPos             : REAL;         (* Stand 1 intermediate roll CVC axial shifting position [mm] *)

    (* --- Stand 2 Feedback Sensors & Actuator States --- *)
    i_rStand2_RollForce_DS             : REAL;         (* Stand 2 drive-side roll separating force load cell [kN] *)
    i_rStand2_RollForce_OS             : REAL;         (* Stand 2 operator-side roll separating force load cell [kN] *)
    i_rStand2_HAGC_Pos_DS              : REAL;         (* Stand 2 hydraulic AGC cylinder LVDT position drive-side [um] *)
    i_rStand2_HAGC_Pos_OS              : REAL;         (* Stand 2 hydraulic AGC cylinder LVDT position operator-side [um] *)
    i_rStand2_DriveSpeed_RPM           : REAL;         (* Stand 2 main drive motor rotational velocity [rpm] *)
    i_rStand2_MotorCurrent_Pct         : REAL;         (* Stand 2 main drive motor armature current relative to nominal [%] *)
    i_rStand2_WR_BendingPress_DS       : REAL;         (* Stand 2 work roll bending hydraulic pressure drive-side [bar] *)
    i_rStand2_WR_BendingPress_OS       : REAL;         (* Stand 2 work roll bending hydraulic pressure operator-side [bar] *)
    i_rStand2_IMR_ShiftPos             : REAL;         (* Stand 2 intermediate roll CVC axial shifting position [mm] *)

    (* --- Stand 3 Feedback Sensors & Actuator States --- *)
    i_rStand3_RollForce_DS             : REAL;         (* Stand 3 drive-side roll separating force load cell [kN] *)
    i_rStand3_RollForce_OS             : REAL;         (* Stand 3 operator-side roll separating force load cell [kN] *)
    i_rStand3_HAGC_Pos_DS              : REAL;         (* Stand 3 hydraulic AGC cylinder LVDT position drive-side [um] *)
    i_rStand3_HAGC_Pos_OS              : REAL;         (* Stand 3 hydraulic AGC cylinder LVDT position operator-side [um] *)
    i_rStand3_DriveSpeed_RPM           : REAL;         (* Stand 3 main drive motor rotational velocity [rpm] *)
    i_rStand3_MotorCurrent_Pct         : REAL;         (* Stand 3 main drive motor armature current relative to nominal [%] *)
    i_rStand3_WR_BendingPress_DS       : REAL;         (* Stand 3 work roll bending hydraulic pressure drive-side [bar] *)
    i_rStand3_WR_BendingPress_OS       : REAL;         (* Stand 3 work roll bending hydraulic pressure operator-side [bar] *)
    i_rStand3_IMR_ShiftPos             : REAL;         (* Stand 3 intermediate roll CVC axial shifting position [mm] *)

    (* --- Stand 4 Feedback Sensors & Actuator States --- *)
    i_rStand4_RollForce_DS             : REAL;         (* Stand 4 drive-side roll separating force load cell [kN] *)
    i_rStand4_RollForce_OS             : REAL;         (* Stand 4 operator-side roll separating force load cell [kN] *)
    i_rStand4_HAGC_Pos_DS              : REAL;         (* Stand 4 hydraulic AGC cylinder LVDT position drive-side [um] *)
    i_rStand4_HAGC_Pos_OS              : REAL;         (* Stand 4 hydraulic AGC cylinder LVDT position operator-side [um] *)
    i_rStand4_DriveSpeed_RPM           : REAL;         (* Stand 4 main drive motor rotational velocity [rpm] *)
    i_rStand4_MotorCurrent_Pct         : REAL;         (* Stand 4 main drive motor armature current relative to nominal [%] *)
    i_rStand4_WR_BendingPress_DS       : REAL;         (* Stand 4 work roll bending hydraulic pressure drive-side [bar] *)
    i_rStand4_WR_BendingPress_OS       : REAL;         (* Stand 4 work roll bending hydraulic pressure operator-side [bar] *)
    i_rStand4_IMR_ShiftPos             : REAL;         (* Stand 4 intermediate roll CVC axial shifting position [mm] *)

    (* --- Stand 5 Feedback Sensors & Actuator States --- *)
    i_rStand5_RollForce_DS             : REAL;         (* Stand 5 drive-side roll separating force load cell [kN] *)
    i_rStand5_RollForce_OS             : REAL;         (* Stand 5 operator-side roll separating force load cell [kN] *)
    i_rStand5_HAGC_Pos_DS              : REAL;         (* Stand 5 hydraulic AGC cylinder LVDT position drive-side [um] *)
    i_rStand5_HAGC_Pos_OS              : REAL;         (* Stand 5 hydraulic AGC cylinder LVDT position operator-side [um] *)
    i_rStand5_DriveSpeed_RPM           : REAL;         (* Stand 5 main drive motor rotational velocity [rpm] *)
    i_rStand5_MotorCurrent_Pct         : REAL;         (* Stand 5 main drive motor armature current relative to nominal [%] *)
    i_rStand5_WR_BendingPress_DS       : REAL;         (* Stand 5 work roll bending hydraulic pressure drive-side [bar] *)
    i_rStand5_WR_BendingPress_OS       : REAL;         (* Stand 5 work roll bending hydraulic pressure operator-side [bar] *)
    i_rStand5_IMR_BendingPress_DS      : REAL;         (* Stand 5 intermediate roll bending hydraulic pressure drive-side [bar] *)
    i_rStand5_IMR_BendingPress_OS      : REAL;         (* Stand 5 intermediate roll bending hydraulic pressure operator-side [bar] *)
    i_rStand5_IMR_ShiftPos             : REAL;         (* Stand 5 intermediate roll CVC axial shifting position [mm] *)

    (* --- 2oo3 TMR Sensor Triad 1: Stand 5 Exit Thickness X-Ray Gauges --- *)
    i_rExitThickness_XRay_Triad_A      : REAL;         (* Stand 5 exit thickness X-ray gauge channel A [um] *)
    i_rExitThickness_XRay_Triad_B      : REAL;         (* Stand 5 exit thickness X-ray gauge channel B [um] *)
    i_rExitThickness_XRay_Triad_C      : REAL;         (* Stand 5 exit thickness X-ray gauge channel C [um] *)
    i_bExitThickness_XRay_Valid_A      : BOOL;         (* Stand 5 exit X-ray channel A hardware healthy valid flag [BOOL] *)
    i_bExitThickness_XRay_Valid_B      : BOOL;         (* Stand 5 exit X-ray channel B hardware healthy valid flag [BOOL] *)
    i_bExitThickness_XRay_Valid_C      : BOOL;         (* Stand 5 exit X-ray channel C hardware healthy valid flag [BOOL] *)

    (* --- 2oo3 TMR Sensor Triad 2: Stand 1 Roll Separating Force Load Cells --- *)
    i_rStand1_RollForce_Triad_A        : REAL;         (* Stand 1 total roll force load cell sensor A [kN] *)
    i_rStand1_RollForce_Triad_B        : REAL;         (* Stand 1 total roll force load cell sensor B [kN] *)
    i_rStand1_RollForce_Triad_C        : REAL;         (* Stand 1 total roll force load cell sensor C [kN] *)
    i_bStand1_RollForce_Valid_A        : BOOL;         (* Stand 1 roll force sensor A hardware valid flag [BOOL] *)
    i_bStand1_RollForce_Valid_B        : BOOL;         (* Stand 1 roll force sensor B hardware valid flag [BOOL] *)
    i_bStand1_RollForce_Valid_C        : BOOL;         (* Stand 1 roll force sensor C hardware valid flag [BOOL] *)

    (* --- 2oo3 TMR Sensor Triad 3: Stand 4-5 Inter-Stand Tensiometer Load Cells --- *)
    i_rTension_S4S5_Triad_A            : REAL;         (* Stand 4-5 strip tension load cell sensor A [kN] *)
    i_rTension_S4S5_Triad_B            : REAL;         (* Stand 4-5 strip tension load cell sensor B [kN] *)
    i_rTension_S4S5_Triad_C            : REAL;         (* Stand 4-5 strip tension load cell sensor C [kN] *)
    i_bTension_S4S5_Valid_A            : BOOL;         (* Stand 4-5 strip tension sensor A valid flag [BOOL] *)
    i_bTension_S4S5_Valid_B            : BOOL;         (* Stand 4-5 strip tension sensor B valid flag [BOOL] *)
    i_bTension_S4S5_Valid_C            : BOOL;         (* Stand 4-5 strip tension sensor C valid flag [BOOL] *)

    (* --- 2oo3 TMR Sensor Triad 4: Hydraulic HAGC High-Pressure Supply Transducers --- *)
    i_rHydraulicPressure_Triad_A       : REAL;         (* HAGC common supply manifold pressure transducer A [bar] *)
    i_rHydraulicPressure_Triad_B       : REAL;         (* HAGC common supply manifold pressure transducer B [bar] *)
    i_rHydraulicPressure_Triad_C       : REAL;         (* HAGC common supply manifold pressure transducer C [bar] *)
    i_bHydraulicPressure_Valid_A       : BOOL;         (* HAGC pressure transducer A valid flag [BOOL] *)
    i_bHydraulicPressure_Valid_B       : BOOL;         (* HAGC pressure transducer B valid flag [BOOL] *)
    i_bHydraulicPressure_Valid_C       : BOOL;         (* HAGC pressure transducer C valid flag [BOOL] *)

    (* --- Inter-Stand Tensiometers & Laser Velocimeters --- *)
    i_rInterStandTension_S1S2_Meas     : REAL;         (* Tensiometer measured total strip tension Stand 1-2 [kN] *)
    i_rInterStandTension_S2S3_Meas     : REAL;         (* Tensiometer measured total strip tension Stand 2-3 [kN] *)
    i_rInterStandTension_S3S4_Meas     : REAL;         (* Tensiometer measured total strip tension Stand 3-4 [kN] *)
    i_rEntryStripSpeed_Laser           : REAL;         (* Stand 1 entry laser Doppler optical strip velocimeter [m/min] *)
    i_rExitStripSpeed_Laser            : REAL;         (* Stand 5 exit laser Doppler optical strip velocimeter [m/min] *)
    i_rEntryStripThickness_Gauge       : REAL;         (* Entry strip uncoiler thickness gauge measurement [um] *)

    (* --- 32-Zone Shapemeter Roll Measured Radial Stresses --- *)
    i_rShapemeterStress_Zone01        : REAL;         (* Stand 5 Shapemeter radial stress zone 01 [N/mm2] *)
    i_rShapemeterStress_Zone02        : REAL;         (* Stand 5 Shapemeter radial stress zone 02 [N/mm2] *)
    i_rShapemeterStress_Zone03        : REAL;         (* Stand 5 Shapemeter radial stress zone 03 [N/mm2] *)
    i_rShapemeterStress_Zone04        : REAL;         (* Stand 5 Shapemeter radial stress zone 04 [N/mm2] *)
    i_rShapemeterStress_Zone05        : REAL;         (* Stand 5 Shapemeter radial stress zone 05 [N/mm2] *)
    i_rShapemeterStress_Zone06        : REAL;         (* Stand 5 Shapemeter radial stress zone 06 [N/mm2] *)
    i_rShapemeterStress_Zone07        : REAL;         (* Stand 5 Shapemeter radial stress zone 07 [N/mm2] *)
    i_rShapemeterStress_Zone08        : REAL;         (* Stand 5 Shapemeter radial stress zone 08 [N/mm2] *)
    i_rShapemeterStress_Zone09        : REAL;         (* Stand 5 Shapemeter radial stress zone 09 [N/mm2] *)
    i_rShapemeterStress_Zone10        : REAL;         (* Stand 5 Shapemeter radial stress zone 10 [N/mm2] *)
    i_rShapemeterStress_Zone11        : REAL;         (* Stand 5 Shapemeter radial stress zone 11 [N/mm2] *)
    i_rShapemeterStress_Zone12        : REAL;         (* Stand 5 Shapemeter radial stress zone 12 [N/mm2] *)
    i_rShapemeterStress_Zone13        : REAL;         (* Stand 5 Shapemeter radial stress zone 13 [N/mm2] *)
    i_rShapemeterStress_Zone14        : REAL;         (* Stand 5 Shapemeter radial stress zone 14 [N/mm2] *)
    i_rShapemeterStress_Zone15        : REAL;         (* Stand 5 Shapemeter radial stress zone 15 [N/mm2] *)
    i_rShapemeterStress_Zone16        : REAL;         (* Stand 5 Shapemeter radial stress zone 16 [N/mm2] *)
    i_rShapemeterStress_Zone17        : REAL;         (* Stand 5 Shapemeter radial stress zone 17 [N/mm2] *)
    i_rShapemeterStress_Zone18        : REAL;         (* Stand 5 Shapemeter radial stress zone 18 [N/mm2] *)
    i_rShapemeterStress_Zone19        : REAL;         (* Stand 5 Shapemeter radial stress zone 19 [N/mm2] *)
    i_rShapemeterStress_Zone20        : REAL;         (* Stand 5 Shapemeter radial stress zone 20 [N/mm2] *)
    i_rShapemeterStress_Zone21        : REAL;         (* Stand 5 Shapemeter radial stress zone 21 [N/mm2] *)
    i_rShapemeterStress_Zone22        : REAL;         (* Stand 5 Shapemeter radial stress zone 22 [N/mm2] *)
    i_rShapemeterStress_Zone23        : REAL;         (* Stand 5 Shapemeter radial stress zone 23 [N/mm2] *)
    i_rShapemeterStress_Zone24        : REAL;         (* Stand 5 Shapemeter radial stress zone 24 [N/mm2] *)
    i_rShapemeterStress_Zone25        : REAL;         (* Stand 5 Shapemeter radial stress zone 25 [N/mm2] *)
    i_rShapemeterStress_Zone26        : REAL;         (* Stand 5 Shapemeter radial stress zone 26 [N/mm2] *)
    i_rShapemeterStress_Zone27        : REAL;         (* Stand 5 Shapemeter radial stress zone 27 [N/mm2] *)
    i_rShapemeterStress_Zone28        : REAL;         (* Stand 5 Shapemeter radial stress zone 28 [N/mm2] *)
    i_rShapemeterStress_Zone29        : REAL;         (* Stand 5 Shapemeter radial stress zone 29 [N/mm2] *)
    i_rShapemeterStress_Zone30        : REAL;         (* Stand 5 Shapemeter radial stress zone 30 [N/mm2] *)
    i_rShapemeterStress_Zone31        : REAL;         (* Stand 5 Shapemeter radial stress zone 31 [N/mm2] *)
    i_rShapemeterStress_Zone32        : REAL;         (* Stand 5 Shapemeter radial stress zone 32 [N/mm2] *)
    i_bShapemeterDataValid             : BOOL;         (* Shapemeter multi-zone measurement telegram integrity valid [BOOL] *)

    (* --- Auxiliary Process & Thermal Emulsion Lubrication Monitoring --- *)
    i_rEmulsionHeaderPressure          : REAL;         (* Roll bite emulsion spray common header pressure [bar] *)
    i_rEmulsionHeaderFlowRate          : REAL;         (* Roll bite emulsion total volumetric flow rate [m3/h] *)
    i_rEmulsionTemperature             : REAL;         (* Roll bite emulsion supply bulk temperature [deg C] *)
    i_rEmulsionConcentration_Pct       : REAL;         (* Roll bite synthetic oil-in-water concentration percentage [%] *)
    i_rStand5_WorkRollTemp_DS          : REAL;         (* Stand 5 work roll barrel surface IR temperature drive-side [deg C] *)
    i_rStand5_WorkRollTemp_OS          : REAL;         (* Stand 5 work roll barrel surface IR temperature operator-side [deg C] *)
    i_rStand5_ExitStripTemperature     : REAL;         (* Stand 5 exit pyrometer strip surface temperature [deg C] *)

    (* --- Safety System Cat 4 PL e Interlock Inputs --- *)
    i_bSafetyLightCurtainEntry_Ch1     : BOOL;         (* Mill entry perimeter safety optical light curtain channel 1 [BOOL] *)
    i_bSafetyLightCurtainEntry_Ch2     : BOOL;         (* Mill entry perimeter safety optical light curtain channel 2 [BOOL] *)
    i_bSafetyLightCurtainExit_Ch1      : BOOL;         (* Mill exit perimeter safety optical light curtain channel 1 [BOOL] *)
    i_bSafetyLightCurtainExit_Ch2      : BOOL;         (* Mill exit perimeter safety optical light curtain channel 2 [BOOL] *)
    i_bRollChangeCarriageInSafePos_Ch1 : BOOL;         (* Roll change rig mechanical lock in safe home position Ch1 [BOOL] *)
    i_bRollChangeCarriageInSafePos_Ch2 : BOOL;         (* Roll change rig mechanical lock in safe home position Ch2 [BOOL] *)
    i_bFastDumpValveEDM_Feedback_Ch1   : BOOL;         (* HAGC fast emergency open safety dump valve EDM feedback Ch1 [BOOL] *)
    i_bFastDumpValveEDM_Feedback_Ch2   : BOOL;         (* HAGC fast emergency open safety dump valve EDM feedback Ch2 [BOOL] *)
    i_bHydraulicPumpRunningAuxOK       : BOOL;         (* Hydraulic central pumping station normal operating permissive [BOOL] *)
    i_bStripBreakFastDetectorTripped   : BOOL;         (* Ultrasonic/optical instantaneous strip break / cobble detector [BOOL] *)

    (* --- Operator Mode Selection & PackML Commands --- *)
    i_bCmdReset                        : BOOL;         (* Operator fault reset pushbutton command [BOOL] *)
    i_bCmdStart                        : BOOL;         (* Operator mill cycle start pushbutton command [BOOL] *)
    i_bCmdStop                         : BOOL;         (* Operator mill controlled stop pushbutton command [BOOL] *)
    i_bCmdHold                         : BOOL;         (* Operator mill hold / seam slow-down pushbutton command [BOOL] *)
    i_bCmdUnhold                       : BOOL;         (* Operator mill unhold / resume normal speed command [BOOL] *)
    i_bCmdAbort                        : BOOL;         (* Operator emergency abort cycle command [BOOL] *)
    i_bModeAutomaticAGC_AFC            : BOOL;         (* Master automatic closed-loop AGC and AFC enable selector [BOOL] *)
    i_bModeThreading                   : BOOL;         (* Mill slow threading / tail-out crawl mode active [BOOL] *)
    i_bModeRollChange                  : BOOL;         (* Mill roll extraction maintenance mode active [BOOL] *)
    i_bNewCoilLoadedTrigger            : BOOL;         (* Material tracking pulse signaling start of fresh steel coil [BOOL] *)
    i_rCycleTimeDelta_Sec              : REAL;         (* Explicit task execution period delta time [s] *)
END_VAR

VAR_OUTPUT
    (* --- Stand 1 Actuator Reference Outputs --- *)
    o_rStand1_HAGC_ServoCmd_DS         : REAL;         (* Stand 1 hydraulic AGC cylinder servo position command drive-side [um] *)
    o_rStand1_HAGC_ServoCmd_OS         : REAL;         (* Stand 1 hydraulic AGC cylinder servo position command operator-side [um] *)
    o_rStand1_SpeedTrim_RPM            : REAL;         (* Stand 1 main drive motor rotational velocity trim reference [rpm] *)
    o_rStand1_WR_BendingCmd_DS         : REAL;         (* Stand 1 work roll bending proportional valve command drive-side [bar] *)
    o_rStand1_WR_BendingCmd_OS         : REAL;         (* Stand 1 work roll bending proportional valve command operator-side [bar] *)
    o_rStand1_IMR_ShiftCmd             : REAL;         (* Stand 1 intermediate roll CVC axial shifting servo command [mm] *)

    (* --- Stand 2 Actuator Reference Outputs --- *)
    o_rStand2_HAGC_ServoCmd_DS         : REAL;         (* Stand 2 hydraulic AGC cylinder servo position command drive-side [um] *)
    o_rStand2_HAGC_ServoCmd_OS         : REAL;         (* Stand 2 hydraulic AGC cylinder servo position command operator-side [um] *)
    o_rStand2_SpeedTrim_RPM            : REAL;         (* Stand 2 main drive motor rotational velocity trim reference [rpm] *)
    o_rStand2_WR_BendingCmd_DS         : REAL;         (* Stand 2 work roll bending proportional valve command drive-side [bar] *)
    o_rStand2_WR_BendingCmd_OS         : REAL;         (* Stand 2 work roll bending proportional valve command operator-side [bar] *)
    o_rStand2_IMR_ShiftCmd             : REAL;         (* Stand 2 intermediate roll CVC axial shifting servo command [mm] *)

    (* --- Stand 3 Actuator Reference Outputs --- *)
    o_rStand3_HAGC_ServoCmd_DS         : REAL;         (* Stand 3 hydraulic AGC cylinder servo position command drive-side [um] *)
    o_rStand3_HAGC_ServoCmd_OS         : REAL;         (* Stand 3 hydraulic AGC cylinder servo position command operator-side [um] *)
    o_rStand3_SpeedTrim_RPM            : REAL;         (* Stand 3 main drive motor rotational velocity trim reference [rpm] *)
    o_rStand3_WR_BendingCmd_DS         : REAL;         (* Stand 3 work roll bending proportional valve command drive-side [bar] *)
    o_rStand3_WR_BendingCmd_OS         : REAL;         (* Stand 3 work roll bending proportional valve command operator-side [bar] *)
    o_rStand3_IMR_ShiftCmd             : REAL;         (* Stand 3 intermediate roll CVC axial shifting servo command [mm] *)

    (* --- Stand 4 Actuator Reference Outputs --- *)
    o_rStand4_HAGC_ServoCmd_DS         : REAL;         (* Stand 4 hydraulic AGC cylinder servo position command drive-side [um] *)
    o_rStand4_HAGC_ServoCmd_OS         : REAL;         (* Stand 4 hydraulic AGC cylinder servo position command operator-side [um] *)
    o_rStand4_SpeedTrim_RPM            : REAL;         (* Stand 4 main drive motor rotational velocity trim reference [rpm] *)
    o_rStand4_WR_BendingCmd_DS         : REAL;         (* Stand 4 work roll bending proportional valve command drive-side [bar] *)
    o_rStand4_WR_BendingCmd_OS         : REAL;         (* Stand 4 work roll bending proportional valve command operator-side [bar] *)
    o_rStand4_IMR_ShiftCmd             : REAL;         (* Stand 4 intermediate roll CVC axial shifting servo command [mm] *)

    (* --- Stand 5 Actuator Reference Outputs --- *)
    o_rStand5_HAGC_ServoCmd_DS         : REAL;         (* Stand 5 hydraulic AGC cylinder servo position command drive-side [um] *)
    o_rStand5_HAGC_ServoCmd_OS         : REAL;         (* Stand 5 hydraulic AGC cylinder servo position command operator-side [um] *)
    o_rStand5_SpeedTrim_RPM            : REAL;         (* Stand 5 main drive motor rotational velocity trim reference [rpm] *)
    o_rStand5_WR_BendingCmd_DS         : REAL;         (* Stand 5 work roll bending proportional valve command drive-side [bar] *)
    o_rStand5_WR_BendingCmd_OS         : REAL;         (* Stand 5 work roll bending proportional valve command operator-side [bar] *)
    o_rStand5_IMR_BendingCmd_DS        : REAL;         (* Stand 5 intermediate roll bending command drive-side [bar] *)
    o_rStand5_IMR_BendingCmd_OS        : REAL;         (* Stand 5 intermediate roll bending command operator-side [bar] *)
    o_rStand5_IMR_ShiftCmd             : REAL;         (* Stand 5 intermediate roll CVC axial shifting servo command [mm] *)
    o_rStand5_GapTiltOffset_DSOS       : REAL;         (* Stand 5 differential roll gap tilt correction (DS - OS) [um] *)

    (* --- 32-Zone Segmented Roll Cooling Solenoid PWM Commands --- *)
    o_rCoolingSprayZonePWM_01        : REAL;         (* Segmented roll cooling zone 01 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_02        : REAL;         (* Segmented roll cooling zone 02 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_03        : REAL;         (* Segmented roll cooling zone 03 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_04        : REAL;         (* Segmented roll cooling zone 04 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_05        : REAL;         (* Segmented roll cooling zone 05 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_06        : REAL;         (* Segmented roll cooling zone 06 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_07        : REAL;         (* Segmented roll cooling zone 07 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_08        : REAL;         (* Segmented roll cooling zone 08 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_09        : REAL;         (* Segmented roll cooling zone 09 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_10        : REAL;         (* Segmented roll cooling zone 10 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_11        : REAL;         (* Segmented roll cooling zone 11 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_12        : REAL;         (* Segmented roll cooling zone 12 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_13        : REAL;         (* Segmented roll cooling zone 13 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_14        : REAL;         (* Segmented roll cooling zone 14 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_15        : REAL;         (* Segmented roll cooling zone 15 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_16        : REAL;         (* Segmented roll cooling zone 16 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_17        : REAL;         (* Segmented roll cooling zone 17 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_18        : REAL;         (* Segmented roll cooling zone 18 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_19        : REAL;         (* Segmented roll cooling zone 19 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_20        : REAL;         (* Segmented roll cooling zone 20 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_21        : REAL;         (* Segmented roll cooling zone 21 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_22        : REAL;         (* Segmented roll cooling zone 22 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_23        : REAL;         (* Segmented roll cooling zone 23 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_24        : REAL;         (* Segmented roll cooling zone 24 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_25        : REAL;         (* Segmented roll cooling zone 25 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_26        : REAL;         (* Segmented roll cooling zone 26 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_27        : REAL;         (* Segmented roll cooling zone 27 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_28        : REAL;         (* Segmented roll cooling zone 28 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_29        : REAL;         (* Segmented roll cooling zone 29 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_30        : REAL;         (* Segmented roll cooling zone 30 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_31        : REAL;         (* Segmented roll cooling zone 31 duty cycle command [%] *)
    o_rCoolingSprayZonePWM_32        : REAL;         (* Segmented roll cooling zone 32 duty cycle command [%] *)

    (* --- Estimated States, Diagnostics & Flatness Indices --- *)
    o_rExitThickness_Voted             : REAL;         (* 2oo3 TMR voted exit strip thickness [um] *)
    o_rExitThickness_Deviation         : REAL;         (* Exit strip thickness error relative to target [um] *)
    o_rStand1_RollForce_Voted          : REAL;         (* 2oo3 TMR voted Stand 1 roll separating force [kN] *)
    o_rTension_S4S5_Voted              : REAL;         (* 2oo3 TMR voted Stand 4-5 inter-stand tension [kN] *)
    o_rHydraulicPressure_Voted         : REAL;         (* 2oo3 TMR voted HAGC supply pressure [bar] *)
    o_rFlatness_Residual_RMS           : REAL;         (* Stand 5 exit strip flatness residual RMS error [I-units] *)
    o_rFlatness_Poly_Lambda1_Tilt      : REAL;         (* 1st-order linear tilt flatness parameter [I-units] *)
    o_rFlatness_Poly_Lambda2_Parabolic : REAL;         (* 2nd-order parabolic crown flatness parameter [I-units] *)
    o_rFlatness_Poly_Lambda4_Quartic   : REAL;         (* 4th-order quarter-buckle flatness parameter [I-units] *)
    o_rRollThermalCrown_Stand5_Est     : REAL;         (* Estimated Stand 5 work roll thermal expansion crown [um] *)
    o_rForwardSlip_Stand5_Est          : REAL;         (* Estimated strip delivery forward slip factor [%] *)

    (* --- 50-Coil Statistical Process Control (SPC) Indices --- *)
    o_rSPC_Gauge_Mean_50Coils          : REAL;         (* Rolling 50-coil exit gauge mean thickness [um] *)
    o_rSPC_Gauge_StdDev_50Coils        : REAL;         (* Rolling 50-coil exit gauge standard deviation [um] *)
    o_rSPC_Gauge_Cp                    : REAL;         (* Rolling 50-coil potential process capability index Cp [-] *)
    o_rSPC_Gauge_Cpk                   : REAL;         (* Rolling 50-coil demonstrated capability index Cpk [-] *)
    o_bSPC_NelsonRuleViolation         : BOOL;         (* True if any Western Electric / Nelson SPC run rule violated [BOOL] *)

    (* --- Safety System & Fast Abort Status --- *)
    o_bSafetySystemHealthy             : BOOL;         (* Cat 4 PL e dual-channel safety system fully healthy permissive [BOOL] *)
    o_bFastEmergencyGapDumpActive      : BOOL;         (* True if high-speed <15 ms hydraulic dump de-energized [BOOL] *)
    o_bSafeTorqueOff_Stand1to5_Active  : BOOL;         (* Main drives Safe Torque Off (STO) active flag [BOOL] *)

    (* --- Bit-Packed Telemetry & PackML State Words --- *)
    o_diPackMLStateCurrent             : DINT;         (* PackML v3.0 current state index (0..17) [-] *)
    o_dwMillStatusWord                 : DWORD;        (* 32-bit packed overall mill operating status word [-] *)
    o_dwSafetyStatusWord               : DWORD;        (* 32-bit packed ISO 13849-1 safety diagnostics word [-] *)
    o_dwAlarmWord_HH                   : DWORD;        (* 32-bit packed High-High process trip alarm word [-] *)
    o_dwAlarmWord_H                    : DWORD;        (* 32-bit packed High process warning alarm word [-] *)
    o_dwAlarmWord_L                    : DWORD;        (* 32-bit packed Low process warning alarm word [-] *)
    o_dwAlarmWord_LL                   : DWORD;        (* 32-bit packed Low-Low process trip alarm word [-] *)
    o_dwTMR_DiagnosticWord             : DWORD;        (* 32-bit packed 2oo3 sensor discrepancy diagnostic word [-] *)
END_VAR

VAR
    (* ============================================================================================== *)
    (* SECTION 1: CYBER-PHYSICAL 8x8 DISCRETE STATE-SPACE MATRICES & VECTORS                         *)
    (* State Vector x: [h1_dev(um), h5_dev(um), Ten12_dev(kN), Ten45_dev(kN),                         *)
    (*                  Flat2_dev(I-u), Flat4_dev(I-u), Crown5_dev(um), Slip5_dev(%)]                *)
    (* Input Vector u: [GapTrim1(um), GapTrim5(um), SpdTrim1(rpm), SpdTrim5(rpm),                   *)
    (*                  WRB_Trim(bar), IRS_Trim(mm), Cool_Trim(%), TenBack_Trim(kN)]                  *)
    (* ============================================================================================== *)
    a_StateMatrix_A                    : ARRAY[1..8, 1..8] OF REAL;    (* Discrete state transition matrix A (8x8) [-] *)
    b_InputMatrix_B                    : ARRAY[1..8, 1..8] OF REAL;    (* Discrete control input distribution matrix B (8x8) [-] *)
    c_OutputMatrix_C                   : ARRAY[1..8, 1..8] OF REAL;    (* Measurement observation matrix C (8x8) [-] *)
    d_FeedthroughMatrix_D              : ARRAY[1..8, 1..8] OF REAL;    (* Direct feedthrough transmission matrix D (8x8) [-] *)
    r_StateVector_X                    : ARRAY[1..8] OF REAL;          (* Current plant state vector x[k] [-] *)
    r_StateVector_X_Next               : ARRAY[1..8] OF REAL;          (* Propagated next plant state vector x[k+1] [-] *)
    r_OutputVector_Y                   : ARRAY[1..8] OF REAL;          (* Synthesized cyber-physical output vector y[k] [-] *)
    r_ControlVector_U                  : ARRAY[1..8] OF REAL;          (* Current unconstrained control vector u[k] [-] *)
    r_ControlVector_U_Opt              : ARRAY[1..8] OF REAL;          (* Optimal constrained control vector u*[k] [-] *)
    r_StateEstimationError             : ARRAY[1..8] OF REAL;          (* Observer measurement residual error (y_meas - y_est) [-] *)
    r_KalmanObserverGain_L             : ARRAY[1..8, 1..8] OF REAL;    (* Discrete steady-state Kalman filter gain matrix L [-] *)

    (* ============================================================================================== *)
    (* SECTION 2: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC, N=8) DATA STRUCTURES               *)
    (* Quadratic Stage Cost: J = Sum(x^T*Q*x + u^T*R*u) + x_N^T*P*x_N                                *)
    (* ============================================================================================== *)
    q_StatePenaltyDiagonal_Q           : ARRAY[1..8] OF REAL;          (* State regulation penalty weights diagonal Q [-] *)
    r_ControlPenaltyDiagonal_R         : ARRAY[1..8] OF REAL;          (* Actuator effort penalty weights diagonal R [-] *)
    p_TerminalCostDiagonal_P           : ARRAY[1..8] OF REAL;          (* Terminal state cost penalty weights diagonal P [-] *)
    r_PredictedStateTrajectory_X       : ARRAY[0..8, 1..8] OF REAL;    (* Predicted future state trajectory over horizon N=8 [-] *)
    r_PredictedControlTrajectory_U     : ARRAY[0..7, 1..8] OF REAL;    (* Future control sequence candidate trajectory over N=8 [-] *)
    r_ControlGradient_GradU            : ARRAY[0..7, 1..8] OF REAL;    (* Analytical cost gradient wrt control trajectory [-] *)
    r_AdjointCostate_Lambda            : ARRAY[0..8, 1..8] OF REAL;    (* Backward adjoint costate vector sequence lambda[k] [-] *)
    r_ActuatorLowerSaturation_UMin     : ARRAY[1..8] OF REAL;          (* Absolute hard lower box limit on actuators [-] *)
    r_ActuatorUpperSaturation_UMax     : ARRAY[1..8] OF REAL;          (* Absolute hard upper box limit on actuators [-] *)
    r_ActuatorSlewRateLimit_DeltaUMax  : ARRAY[1..8] OF REAL;          (* Maximum permissible actuator change per mill scan delta_u [-] *)
    r_PGD_GradientStepSize_Alpha       : REAL;                         (* Projected gradient descent step size learning rate [-] *)
    di_PGD_MaxIterations               : DINT;                         (* Maximum allowed unrolled iterations per cycle [-] *)
    r_MPC_ObjectiveCost_Current        : REAL;                         (* Computed total quadratic scalar cost value J [-] *)
    r_MPC_ObjectiveCost_Previous       : REAL;                         (* Previous iteration quadratic scalar cost value J_prev [-] *)
    b_MPC_OptimizationConverged        : BOOL;                         (* Flag true when gradient norm drops below convergence epsilon [BOOL] *)

    (* ============================================================================================== *)
    (* SECTION 3: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING STRUCTURES                     *)
    (* Triad 1: Stand 5 Exit Thickness X-Ray Gauges [um]                                             *)
    (* Triad 2: Stand 1 Roll Separating Force Load Cells [kN]                                        *)
    (* Triad 3: Stand 4-5 Inter-Stand Strip Tension Load Cells [kN]                                  *)
    (* Triad 4: Hydraulic HAGC High-Pressure Supply Transducers [bar]                                *)
    (* ============================================================================================== *)
    (* --- Triad 1: Exit Thickness X-Ray --- *)
    r_TMR_Triad1_Sensors               : ARRAY[1..3] OF REAL;          (* Scaled sensor values A, B, C [um] *)
    b_TMR_Triad1_Valids                : ARRAY[1..3] OF BOOL;          (* Hardware health valid status flags A, B, C [BOOL] *)
    r_TMR_Triad1_DiscrepancyLimits     : REAL;                         (* Maximum allowable inter-channel deviation tolerance [um] *)
    r_TMR_Triad1_DiscrepancyDelta_AB   : REAL;                         (* Absolute deviation |A - B| [um] *)
    r_TMR_Triad1_DiscrepancyDelta_BC   : REAL;                         (* Absolute deviation |B - C| [um] *)
    r_TMR_Triad1_DiscrepancyDelta_CA   : REAL;                         (* Absolute deviation |C - A| [um] *)
    r_TMR_Triad1_DiscrepancyTimer_AB   : REAL;                         (* Elapsed time of persistent channel AB mismatch [s] *)
    r_TMR_Triad1_DiscrepancyTimer_BC   : REAL;                         (* Elapsed time of persistent channel BC mismatch [s] *)
    r_TMR_Triad1_DiscrepancyTimer_CA   : REAL;                         (* Elapsed time of persistent channel CA mismatch [s] *)
    b_TMR_Triad1_ChannelFault_A        : BOOL;                         (* Latched hardware or discrepancy fault channel A [BOOL] *)
    b_TMR_Triad1_ChannelFault_B        : BOOL;                         (* Latched hardware or discrepancy fault channel B [BOOL] *)
    b_TMR_Triad1_ChannelFault_C        : BOOL;                         (* Latched hardware or discrepancy fault channel C [BOOL] *)
    di_TMR_Triad1_VotingMode           : DINT;                         (* Active mode: 3=2oo3 Median, 2=1oo2 Average, 1=1oo1, 0=Tripped [-] *)
    r_TMR_Triad1_VotedOutput           : REAL;                         (* Final bumpless synthesized thickness output [um] *)

    (* --- Triad 2: Stand 1 Roll Separating Force --- *)
    r_TMR_Triad2_Sensors               : ARRAY[1..3] OF REAL;          (* Scaled sensor values A, B, C [kN] *)
    b_TMR_Triad2_Valids                : ARRAY[1..3] OF BOOL;          (* Hardware health valid status flags A, B, C [BOOL] *)
    r_TMR_Triad2_DiscrepancyLimits     : REAL;                         (* Maximum allowable inter-channel deviation tolerance [kN] *)
    r_TMR_Triad2_DiscrepancyDelta_AB   : REAL;                         (* Absolute deviation |A - B| [kN] *)
    r_TMR_Triad2_DiscrepancyDelta_BC   : REAL;                         (* Absolute deviation |B - C| [kN] *)
    r_TMR_Triad2_DiscrepancyDelta_CA   : REAL;                         (* Absolute deviation |C - A| [kN] *)
    r_TMR_Triad2_DiscrepancyTimer_AB   : REAL;                         (* Elapsed time of persistent channel AB mismatch [s] *)
    r_TMR_Triad2_DiscrepancyTimer_BC   : REAL;                         (* Elapsed time of persistent channel BC mismatch [s] *)
    r_TMR_Triad2_DiscrepancyTimer_CA   : REAL;                         (* Elapsed time of persistent channel CA mismatch [s] *)
    b_TMR_Triad2_ChannelFault_A        : BOOL;                         (* Latched hardware or discrepancy fault channel A [BOOL] *)
    b_TMR_Triad2_ChannelFault_B        : BOOL;                         (* Latched hardware or discrepancy fault channel B [BOOL] *)
    b_TMR_Triad2_ChannelFault_C        : BOOL;                         (* Latched hardware or discrepancy fault channel C [BOOL] *)
    di_TMR_Triad2_VotingMode           : DINT;                         (* Active mode: 3=2oo3 Median, 2=1oo2 Average, 1=1oo1, 0=Tripped [-] *)
    r_TMR_Triad2_VotedOutput           : REAL;                         (* Final bumpless synthesized roll force output [kN] *)

    (* --- Triad 3: Stand 4-5 Inter-Stand Strip Tension --- *)
    r_TMR_Triad3_Sensors               : ARRAY[1..3] OF REAL;          (* Scaled sensor values A, B, C [kN] *)
    b_TMR_Triad3_Valids                : ARRAY[1..3] OF BOOL;          (* Hardware health valid status flags A, B, C [BOOL] *)
    r_TMR_Triad3_DiscrepancyLimits     : REAL;                         (* Maximum allowable inter-channel deviation tolerance [kN] *)
    r_TMR_Triad3_DiscrepancyDelta_AB   : REAL;                         (* Absolute deviation |A - B| [kN] *)
    r_TMR_Triad3_DiscrepancyDelta_BC   : REAL;                         (* Absolute deviation |B - C| [kN] *)
    r_TMR_Triad3_DiscrepancyDelta_CA   : REAL;                         (* Absolute deviation |C - A| [kN] *)
    r_TMR_Triad3_DiscrepancyTimer_AB   : REAL;                         (* Elapsed time of persistent channel AB mismatch [s] *)
    r_TMR_Triad3_DiscrepancyTimer_BC   : REAL;                         (* Elapsed time of persistent channel BC mismatch [s] *)
    r_TMR_Triad3_DiscrepancyTimer_CA   : REAL;                         (* Elapsed time of persistent channel CA mismatch [s] *)
    b_TMR_Triad3_ChannelFault_A        : BOOL;                         (* Latched hardware or discrepancy fault channel A [BOOL] *)
    b_TMR_Triad3_ChannelFault_B        : BOOL;                         (* Latched hardware or discrepancy fault channel B [BOOL] *)
    b_TMR_Triad3_ChannelFault_C        : BOOL;                         (* Latched hardware or discrepancy fault channel C [BOOL] *)
    di_TMR_Triad3_VotingMode           : DINT;                         (* Active mode: 3=2oo3 Median, 2=1oo2 Average, 1=1oo1, 0=Tripped [-] *)
    r_TMR_Triad3_VotedOutput           : REAL;                         (* Final bumpless synthesized strip tension output [kN] *)

    (* --- Triad 4: Hydraulic HAGC High-Pressure Supply Transducers --- *)
    r_TMR_Triad4_Sensors               : ARRAY[1..3] OF REAL;          (* Scaled sensor values A, B, C [bar] *)
    b_TMR_Triad4_Valids                : ARRAY[1..3] OF BOOL;          (* Hardware health valid status flags A, B, C [BOOL] *)
    r_TMR_Triad4_DiscrepancyLimits     : REAL;                         (* Maximum allowable inter-channel deviation tolerance [bar] *)
    r_TMR_Triad4_DiscrepancyDelta_AB   : REAL;                         (* Absolute deviation |A - B| [bar] *)
    r_TMR_Triad4_DiscrepancyDelta_BC   : REAL;                         (* Absolute deviation |B - C| [bar] *)
    r_TMR_Triad4_DiscrepancyDelta_CA   : REAL;                         (* Absolute deviation |C - A| [bar] *)
    r_TMR_Triad4_DiscrepancyTimer_AB   : REAL;                         (* Elapsed time of persistent channel AB mismatch [s] *)
    r_TMR_Triad4_DiscrepancyTimer_BC   : REAL;                         (* Elapsed time of persistent channel BC mismatch [s] *)
    r_TMR_Triad4_DiscrepancyTimer_CA   : REAL;                         (* Elapsed time of persistent channel CA mismatch [s] *)
    b_TMR_Triad4_ChannelFault_A        : BOOL;                         (* Latched hardware or discrepancy fault channel A [BOOL] *)
    b_TMR_Triad4_ChannelFault_B        : BOOL;                         (* Latched hardware or discrepancy fault channel B [BOOL] *)
    b_TMR_Triad4_ChannelFault_C        : BOOL;                         (* Latched hardware or discrepancy fault channel C [BOOL] *)
    di_TMR_Triad4_VotingMode           : DINT;                         (* Active mode: 3=2oo3 Median, 2=1oo2 Average, 1=1oo1, 0=Tripped [-] *)
    r_TMR_Triad4_VotedOutput           : REAL;                         (* Final bumpless synthesized hydraulic pressure output [bar] *)
    r_TMR_DiscrepancyTripTimeLimit     : REAL;                         (* Max allowable dwell before channel isolation trip [s] *)

    (* ============================================================================================== *)
    (* SECTION 4: BISRA MILL SPRING & HYDRAULIC AGC MODEL PARAMETERS (STANDS 1..5)                   *)
    (* h_out = S_gap + (F_roll - F_zero) / M_mill + delta_thermal + delta_wear - delta_oilfilm       *)
    (* ============================================================================================== *)
    r_MillStiffnessModulus_M           : ARRAY[1..5] OF REAL;          (* Longitudinal housing spring modulus [kN/mm] *)
    r_RollForceZeroReference_F0        : ARRAY[1..5] OF REAL;          (* Tare kiss-roll zeroing calibration force [kN] *)
    r_GapPositionZeroReference_S0      : ARRAY[1..5] OF REAL;          (* Tare kiss-roll zeroing cylinder position [um] *)
    r_MillHousingStretch_DeltaM        : ARRAY[1..5] OF REAL;          (* Computed elastic housing stretch deflection [um] *)
    r_OilFilmSpeedCompensation         : ARRAY[1..5] OF REAL;          (* Hydrodynamic backup roll journal oil film thickness [um] *)
    r_OilFilmCoeff_K1                  : ARRAY[1..5] OF REAL;          (* Oil film speed linear coefficient [um/(m/min)] *)
    r_OilFilmCoeff_K2                  : ARRAY[1..5] OF REAL;          (* Oil film speed quadratic coefficient [um/(m/min)^2] *)
    r_RollWearCumulative_DeltaW        : ARRAY[1..5] OF REAL;          (* Work roll abrasive wear indentation depth [um] *)
    r_RollWearRateFactor               : ARRAY[1..5] OF REAL;          (* Abrasive wear rate per 1000 tons rolled [um/ton] *)
    r_CumulativeRolledTonnage          : ARRAY[1..5] OF REAL;          (* Integrated total steel rolled since roll swap [ton] *)
    r_RollThermalExpansion_DeltaTh     : ARRAY[1..5] OF REAL;          (* Work roll diametral thermal expansion [um] *)
    r_BISRA_EstimatedThickness_H       : ARRAY[1..5] OF REAL;          (* Real-time BISRA mill spring predicted strip thickness [um] *)
    r_MassFlow_CalculatedThickness_H   : ARRAY[1..5] OF REAL;          (* Mass-flow conservation estimated strip thickness [um] *)
    r_ForwardSlipFactor                : ARRAY[1..5] OF REAL;          (* Neutral angle forward extrusion slip ratio [-] *)
    r_BlandFordFrictionCoeff           : ARRAY[1..5] OF REAL;          (* Roll bite Coulomb friction coefficient mu [-] *)

    (* --- Roll Eccentricity Periodic Bandstop Filter (Puck Filter) --- *)
    r_EccentricityFilter_State1        : ARRAY[1..5] OF REAL;          (* 2nd-order IIR bandstop filter integrator state 1 [um] *)
    r_EccentricityFilter_State2        : ARRAY[1..5] OF REAL;          (* 2nd-order IIR bandstop filter integrator state 2 [um] *)
    r_EccentricityHarmonicNotchFreq    : ARRAY[1..5] OF REAL;          (* Backup roll rotational fundamental frequency [Hz] *)
    r_EccentricityCompSignal           : ARRAY[1..5] OF REAL;          (* Roll eccentricity dynamic gap cancellation trim [um] *)

    (* ============================================================================================== *)
    (* SECTION 5: DYNAMIC AUTOMATIC FLATNESS CONTROL (AFC) & 32-ZONE SHAPEMETER ROLL                 *)
    (* Legendre / Chebyshev Orthogonal Polynomial Stress Decomposition:                              *)
    (* delta_sigma(y) = Lambda1 * P1(y) + Lambda2 * P2(y) + Lambda4 * P4(y) + Res(y)                *)
    (* ============================================================================================== *)
    r_Shapemeter_ZoneStress            : ARRAY[1..32] OF REAL;         (* Measured radial stress across 32 zones [N/mm2] *)
    r_Shapemeter_ZoneTensionDiff       : ARRAY[1..32] OF REAL;         (* Differential stress deviation relative to mean [N/mm2] *)
    r_Shapemeter_ZoneFlatness_I        : ARRAY[1..32] OF REAL;         (* Calculated elongation strain in I-units [I-units] *)
    r_Shapemeter_TargetFlatness_I      : ARRAY[1..32] OF REAL;         (* Target flatness curve reference across width [I-units] *)
    r_Shapemeter_FlatnessError_I       : ARRAY[1..32] OF REAL;         (* Flatness error profile across 32 zones [I-units] *)
    r_ZoneCoordinate_Y                 : ARRAY[1..32] OF REAL;         (* Normalized lateral position -1.0(DS) to +1.0(OS) [-] *)
    r_LegendreBasis_P1_Tilt            : ARRAY[1..32] OF REAL;         (* Orthogonal linear tilt basis vector P1(y)=y [-] *)
    r_LegendreBasis_P2_Parabolic       : ARRAY[1..32] OF REAL;         (* Orthogonal 2nd-order crown basis P2(y)=3*y^2-1 [-] *)
    r_LegendreBasis_P4_Quartic         : ARRAY[1..32] OF REAL;         (* Orthogonal 4th-order quarter-buckle P4(y)=35*y^4-30*y^2+3 [-] *)
    r_FlatnessParam_Lambda1_Tilt       : REAL;                         (* Calculated 1st-order asymmetric tilt coefficient [I-units] *)
    r_FlatnessParam_Lambda2_Crown      : REAL;                         (* Calculated 2nd-order symmetrical crown coefficient [I-units] *)
    r_FlatnessParam_Lambda4_Quarter    : REAL;                         (* Calculated 4th-order quarter-buckle coefficient [I-units] *)
    r_FlatnessResidualProfile          : ARRAY[1..32] OF REAL;         (* Unmodelled higher-order localized residual ripples [I-units] *)
    r_FlatnessResidual_RMS             : REAL;                         (* Root-mean-square of residual flatness error [I-units] *)
    r_Sensitivity_WRB_to_Lambda2       : REAL;                         (* Work roll bending effectiveness on 2nd-order flatness [bar/I-unit] *)
    r_Sensitivity_IRB_to_Lambda2       : REAL;                         (* Intermediate roll bending effectiveness on 2nd-order [bar/I-unit] *)
    r_Sensitivity_IRS_to_Lambda4       : REAL;                         (* Intermediate roll shifting effectiveness on 4th-order [mm/I-unit] *)
    r_Sensitivity_Tilt_to_Lambda1      : REAL;                         (* Differential gap tilt effectiveness on 1st-order [um/I-unit] *)
    r_CoolingZoneDutyCycle_PWM         : ARRAY[1..32] OF REAL;         (* Selective roll cooling spray duty cycle [0..100%] [%] *)
    r_CoolingZoneTimer_PWM             : ARRAY[1..32] OF REAL;         (* PWM sub-cycle time accumulator for solenoids [s] *)
    r_CoolingPWM_BasePeriod            : REAL;                         (* Base modulation cycle period for cooling valves [s] *)

    (* ============================================================================================== *)
    (* SECTION 6: 2D WORK ROLL THERMAL CROWN DYNAMIC OBSERVER                                        *)
    (* Finite Difference Radial-Axial Diffusion: dT/dt = alpha * Lapl(T) + Q_bite - Q_cool            *)
    (* ============================================================================================== *)
    r_RollThermalNodes_T               : ARRAY[1..8, 1..4] OF REAL;    (* Work roll temperature matrix (8 axial x 4 radial) [deg C] *)
    r_RollThermalNodes_T_Prev          : ARRAY[1..8, 1..4] OF REAL;    (* Previous cycle temperature matrix [deg C] *)
    r_RollThermalConductivity_K        : REAL;                         (* Forged high-chromium steel thermal conductivity [W/(m*K)] *)
    r_RollSpecificHeat_Cp              : REAL;                         (* Steel specific heat capacity [J/(kg*K)] *)
    r_RollDensity_Rho                  : REAL;                         (* Steel density [kg/m3] *)
    r_RollThermalDiffusivity_Alpha     : REAL;                         (* Thermal diffusivity alpha = K / (rho * Cp) [m2/s] *)
    r_RollThermalExpansionCoeff        : REAL;                         (* Linear thermal expansion coefficient [1/K] *)
    r_BiteHeatGeneration_Q             : ARRAY[1..8] OF REAL;          (* Heat flux entering roll surface from plastic friction [W/m2] *)
    r_CoolingHeatRemoval_Q             : ARRAY[1..8] OF REAL;          (* Heat flux removed by emulsion cooling sprays [W/m2] *)
    r_WorkRollDiameter_Nominal         : REAL;                         (* Work roll nominal ground diameter [mm] *)
    r_WorkRollBarrelLength             : REAL;                         (* Work roll barrel face length [mm] *)
    r_RollThermalCrownProfile          : ARRAY[1..8] OF REAL;          (* Computed thermal expansion diametral crown profile [um] *)

    (* ============================================================================================== *)
    (* SECTION 7: INTER-STAND STRIP HYDRAULIC TENSION LEVELLING CONTROLLERS                          *)
    (* Multivariable PI Controllers Trimming Main Drive Speeds Relative to Stand 5                   *)
    (* ============================================================================================== *)
    r_TensionError_S1S2                : REAL;                         (* Tension tracking error Stand 1-2 [kN] *)
    r_TensionError_S2S3                : REAL;                         (* Tension tracking error Stand 2-3 [kN] *)
    r_TensionError_S3S4                : REAL;                         (* Tension tracking error Stand 3-4 [kN] *)
    r_TensionError_S4S5                : REAL;                         (* Tension tracking error Stand 4-5 [kN] *)
    r_TensionIntegral_S1S2             : REAL;                         (* Tension PI integrator accumulator Stand 1-2 [kN*s] *)
    r_TensionIntegral_S2S3             : REAL;                         (* Tension PI integrator accumulator Stand 2-3 [kN*s] *)
    r_TensionIntegral_S3S4             : REAL;                         (* Tension PI integrator accumulator Stand 3-4 [kN*s] *)
    r_TensionIntegral_S4S5             : REAL;                         (* Tension PI integrator accumulator Stand 4-5 [kN*s] *)
    r_TensionGain_Kp                   : REAL;                         (* Proportional gain for tension control [rpm/kN] *)
    r_TensionGain_Ti                   : REAL;                         (* Integral reset time for tension control [s] *)
    r_TensionDecouplingRatio_S1        : REAL;                         (* Speed trim feedforward decoupling gain Stand 1 [-] *)
    r_TensionDecouplingRatio_S2        : REAL;                         (* Speed trim feedforward decoupling gain Stand 2 [-] *)
    r_TensionDecouplingRatio_S3        : REAL;                         (* Speed trim feedforward decoupling gain Stand 3 [-] *)
    r_TensionDecouplingRatio_S4        : REAL;                         (* Speed trim feedforward decoupling gain Stand 4 [-] *)

    (* ============================================================================================== *)
    (* SECTION 8: 17-STAGE DETERMINISTIC PACKML V3.0 FINITE STATE MACHINE (FSM)                      *)
    (* ============================================================================================== *)
    di_PackML_CurrentState             : DINT;                         (* Active PackML state code (0..17) [-] *)
    di_PackML_PreviousState            : DINT;                         (* Previous scan PackML state code [-] *)
    r_PackML_StateDwellTimer           : REAL;                         (* Dwell time accumulated in active state [s] *)
    di_PackML_InternalSubstep          : DINT;                         (* Transient state execution sub-sequence pointer [-] *)
    b_PackML_StateComplete             : BOOL;                         (* Flag signaling completion of acting state work [BOOL] *)
    b_PackML_WeldSeamPassingActive     : BOOL;                         (* Strip weld seam passing through mill interlocks [BOOL] *)
    r_PackML_WeldSeamPosTracker        : REAL;                         (* Linear longitudinal position of weld seam in mill [m] *)
    r_MillTotalLength_EntryToExit      : REAL;                         (* Total distance from uncoiler to Stand 5 exit [m] *)
    r_WeldSeamSlowdownSpeed            : REAL;                         (* Target crawling speed during seam passage [m/min] *)

    (* ============================================================================================== *)
    (* SECTION 9: ANSI/ISA-18.2 MULTI-TIERED INDUSTRIAL PROCESS ALARM MATRIX                         *)
    (* 16 Monitored Channels x 4 Trip Points (HH, H, L, LL) with Hysteresis & Debounce                *)
    (* ============================================================================================== *)
    r_Alarm_ProcessValues              : ARRAY[1..16] OF REAL;         (* Monitored continuous process variable array [-] *)
    r_Alarm_TripPoint_HH               : ARRAY[1..16] OF REAL;         (* High-High emergency trip thresholds [-] *)
    r_Alarm_TripPoint_H                : ARRAY[1..16] OF REAL;         (* High warning advisory thresholds [-] *)
    r_Alarm_TripPoint_L                : ARRAY[1..16] OF REAL;         (* Low warning advisory thresholds [-] *)
    r_Alarm_TripPoint_LL               : ARRAY[1..16] OF REAL;         (* Low-Low emergency trip thresholds [-] *)
    r_Alarm_DeadbandHysteresis         : ARRAY[1..16] OF REAL;         (* Deadband hysteresis preventing chattering [-] *)
    r_Alarm_DebounceTimeOn             : ARRAY[1..16] OF REAL;         (* Qualifying persistent trip delay duration [s] *)
    r_Alarm_DebounceTimer_HH           : ARRAY[1..16] OF REAL;         (* Elapsed timer for qualifying HH alarm [s] *)
    r_Alarm_DebounceTimer_H            : ARRAY[1..16] OF REAL;         (* Elapsed timer for qualifying H alarm [s] *)
    r_Alarm_DebounceTimer_L            : ARRAY[1..16] OF REAL;         (* Elapsed timer for qualifying L alarm [s] *)
    r_Alarm_DebounceTimer_LL           : ARRAY[1..16] OF REAL;         (* Elapsed timer for qualifying LL alarm [s] *)
    b_Alarm_State_HH                   : ARRAY[1..16] OF BOOL;         (* Active state bit for High-High alarm [BOOL] *)
    b_Alarm_State_H                    : ARRAY[1..16] OF BOOL;         (* Active state bit for High alarm [BOOL] *)
    b_Alarm_State_L                    : ARRAY[1..16] OF BOOL;         (* Active state bit for Low alarm [BOOL] *)
    b_Alarm_State_LL                   : ARRAY[1..16] OF BOOL;         (* Active state bit for Low-Low alarm [BOOL] *)
    b_Alarm_Ack_HH                     : ARRAY[1..16] OF BOOL;         (* Operator acknowledged bit for HH alarm [BOOL] *)
    b_Alarm_Ack_H                      : ARRAY[1..16] OF BOOL;         (* Operator acknowledged bit for H alarm [BOOL] *)
    b_Alarm_Ack_L                      : ARRAY[1..16] OF BOOL;         (* Operator acknowledged bit for L alarm [BOOL] *)
    b_Alarm_Ack_LL                     : ARRAY[1..16] OF BOOL;         (* Operator acknowledged bit for LL alarm [BOOL] *)
    b_Alarm_Suppressed                 : ARRAY[1..16] OF BOOL;         (* Dynamic alarm shelving / suppression active [BOOL] *)
    di_Alarm_FirstOutIndex             : DINT;                         (* First-out initiating trip cause channel ID [-] *)

    (* ============================================================================================== *)
    (* SECTION 10: ISO 13849-1 CATEGORY 4 PL e DUAL-CHANNEL SAFETY INTERLOCK ENGINE                  *)
    (* ============================================================================================== *)
    r_SafetyDiscrepancyTimer_EStop     : REAL;                         (* Dual channel E-Stop cross-monitoring timer [s] *)
    r_SafetyDiscrepancyTimer_LightCurtainEntry : REAL;                 (* Entry light curtain cross-monitoring timer [s] *)
    r_SafetyDiscrepancyTimer_LightCurtainExit  : REAL;                 (* Exit light curtain cross-monitoring timer [s] *)
    r_SafetyDiscrepancyTimer_RollCar   : REAL;                         (* Roll carriage interlock cross-monitoring timer [s] *)
    r_SafetyDiscrepancyTimer_DumpEDM   : REAL;                         (* Fast dump valve EDM cross-monitoring timer [s] *)
    r_SafetyMaxDiscrepancyLimit        : REAL;                         (* Permissible cross-channel timing discrepancy limit [s] *)
    b_SafetyEStopLatched               : BOOL;                         (* Latched emergency stop condition [BOOL] *)
    b_SafetyLightCurtainTripLatched    : BOOL;                         (* Latched optical perimeter breach [BOOL] *)
    b_SafetyInterlockFaultLatched      : BOOL;                         (* Latched hardware discrepancy safety fault [BOOL] *)
    b_FastAbortTrigger                 : BOOL;                         (* High-priority hydraulic fast open command (<15 ms) [BOOL] *)
    r_FastDumpHoldoffTimer             : REAL;                         (* Post-trip hydraulic re-pressurization holdoff timer [s] *)

    (* ============================================================================================== *)
    (* SECTION 11: 50-COIL ROLLING STATISTICAL PROCESS CONTROL (SPC) ENGINE                          *)
    (* Capability Evaluation (Cp, Cpk, Cpm) and Nelson Run Rules on Exit Strip Thickness             *)
    (* ============================================================================================== *)
    r_SPC_CoilThicknessBuffer         : ARRAY[1..50] OF REAL;         (* Rolling FIFO circular buffer of coil exit mean thickness [um] *)
    di_SPC_CoilBufferHeadPointer       : DINT;                         (* Circular buffer write index pointer (1..50) [-] *)
    di_SPC_CoilsSampledCount           : DINT;                         (* Validated coils rolled count in current campaign [-] *)
    b_SPC_BufferFull                   : BOOL;                         (* True when full 50-coil baseline has been acquired [BOOL] *)
    r_SPC_CurrentCoilSumThickness      : REAL;                         (* Running sum for ongoing coil mean accumulation [um] *)
    di_SPC_CurrentCoilSampleCount      : DINT;                         (* Strip sample points collected in current coil [-] *)
    r_SPC_SumMean                      : REAL;                         (* Sum of coil means across 50-coil buffer [um] *)
    r_SPC_SumMeanSquares               : REAL;                         (* Sum of squares of coil means across buffer [um^2] *)
    r_SPC_UpperSpecLimit_USL           : REAL;                         (* Customer specification upper tolerance limit [um] *)
    r_SPC_LowerSpecLimit_LSL           : REAL;                         (* Customer specification lower tolerance limit [um] *)
    r_SPC_TargetNominal                : REAL;                         (* Target nominal center thickness [um] *)
    r_SPC_CalculatedMean               : REAL;                         (* Rolling grand mean of 50 coils [um] *)
    r_SPC_CalculatedVariance           : REAL;                         (* Rolling sample variance s^2 [um^2] *)
    r_SPC_CalculatedStdDev             : REAL;                         (* Rolling sample standard deviation s [um] *)
    r_SPC_Capability_Cp                : REAL;                         (* Process potential capability Cp = (USL-LSL)/(6*s) [-] *)
    r_SPC_Capability_Cpk               : REAL;                         (* Process performance index Cpk = min(Cpu, Cpl) [-] *)
    b_SPC_NelsonRule1_Outlier          : BOOL;                         (* Nelson Rule 1: One point beyond 3-sigma control limit [BOOL] *)
    b_SPC_NelsonRule2_Bias             : BOOL;                         (* Nelson Rule 2: Nine consecutive points on same side of center [BOOL] *)
    b_SPC_NelsonRule3_Trend            : BOOL;                         (* Nelson Rule 3: Six consecutive points steadily increasing or decreasing [BOOL] *)
    b_NewCoilPulsePrevious             : BOOL;                         (* Edge detector memory for new coil trigger [BOOL] *)

    (* ============================================================================================== *)
    (* SECTION 12: ACTUATOR SLEW RATE LIMITERS & INDUSTRIAL TELEMETRY BITPACKING                     *)
    (* ============================================================================================== *)
    r_Prev_Stand1_HAGC_DS              : REAL;                         (* Previous scan actuator command for rate limiting [um] *)
    r_Prev_Stand1_HAGC_OS              : REAL;                         (* Previous scan actuator command for rate limiting [um] *)
    r_Prev_Stand2_HAGC_DS              : REAL;                         (* Previous scan actuator command for rate limiting [um] *)
    r_Prev_Stand2_HAGC_OS              : REAL;                         (* Previous scan actuator command for rate limiting [um] *)
    r_Prev_Stand3_HAGC_DS              : REAL;                         (* Previous scan actuator command for rate limiting [um] *)
    r_Prev_Stand3_HAGC_OS              : REAL;                         (* Previous scan actuator command for rate limiting [um] *)
    r_Prev_Stand4_HAGC_DS              : REAL;                         (* Previous scan actuator command for rate limiting [um] *)
    r_Prev_Stand4_HAGC_OS              : REAL;                         (* Previous scan actuator command for rate limiting [um] *)
    r_Prev_Stand5_HAGC_DS              : REAL;                         (* Previous scan actuator command for rate limiting [um] *)
    r_Prev_Stand5_HAGC_OS              : REAL;                         (* Previous scan actuator command for rate limiting [um] *)
    r_Prev_Stand1_SpeedTrim            : REAL;                         (* Previous scan speed trim [rpm] *)
    r_Prev_Stand2_SpeedTrim            : REAL;                         (* Previous scan speed trim [rpm] *)
    r_Prev_Stand3_SpeedTrim            : REAL;                         (* Previous scan speed trim [rpm] *)
    r_Prev_Stand4_SpeedTrim            : REAL;                         (* Previous scan speed trim [rpm] *)
    r_Prev_Stand5_SpeedTrim            : REAL;                         (* Previous scan speed trim [rpm] *)
    r_Prev_WRB_Pressure                : REAL;                         (* Previous scan work roll bending [bar] *)
    r_Prev_IRS_Position                : REAL;                         (* Previous scan intermediate roll shift [mm] *)
    r_MaxGapSlewRate_um_per_s          : REAL;                         (* Hard hydraulic gap slew rate clamp [um/s] *)
    r_MaxSpeedSlewRate_rpm_per_s       : REAL;                         (* Main drive motor acceleration slew clamp [rpm/s] *)
    r_MaxBendingSlewRate_bar_per_s     : REAL;                         (* Roll bending hydraulic pressure slew clamp [bar/s] *)
    r_MaxShiftingSlewRate_mm_per_s     : REAL;                         (* Roll shifting electro-mechanical slew clamp [mm/s] *)
    b_SystemInitialized                : BOOL;                         (* True once all matrices and filters are pre-loaded [BOOL] *)
    di_LoopIndex_i                     : DINT;                         (* General utility loop iterator index i [-] *)
    di_LoopIndex_j                     : DINT;                         (* General utility loop iterator index j [-] *)
    di_LoopIndex_k                     : DINT;                         (* General utility loop iterator index k [-] *)
    r_UtilityTempReal1                 : REAL;                         (* Scratch calculation register 1 [-] *)
    r_UtilityTempReal2                 : REAL;                         (* Scratch calculation register 2 [-] *)
    r_UtilityTempReal3                 : REAL;                         (* Scratch calculation register 3 [-] *)
    r_UtilityTempReal4                 : REAL;                         (* Scratch calculation register 4 [-] *)
END_VAR

(* ============================================================================================== *)
(* INITIALIZATION: FIRST-CYCLE CYBER-PHYSICAL MATRICES & COEFFICIENT CALIBRATION                 *)
(* Pre-loads discrete plant dynamics A, B, C, D, MPC weights, and Legendre basis functions        *)
(* ============================================================================================== *)
IF NOT b_SystemInitialized THEN
    (* --- Base Task Cycle Period Default (2.0 ms = 0.002 s) --- *)
    IF i_rCycleTimeDelta_Sec <= 0.0001 OR i_rCycleTimeDelta_Sec > 0.1 THEN
        r_UtilityTempReal1 := 0.002; (* Default 2 ms [s] *)
    ELSE
        r_UtilityTempReal1 := i_rCycleTimeDelta_Sec;
    END_IF;

    (* --- Discrete Plant State-Space Matrix A (8x8) --- *)
    (* States: 1:h1_dev [um], 2:h5_dev [um], 3:Ten12_dev [kN], 4:Ten45_dev [kN], *)
    (*         5:Flat2_dev [I-u], 6:Flat4_dev [I-u], 7:Crown5_dev [um], 8:Slip5_dev [%] *)
    a_StateMatrix_A[1, 1] := 0.8850;
    a_StateMatrix_A[1, 2] := 0.0000;
    a_StateMatrix_A[1, 3] := -0.0125;
    a_StateMatrix_A[1, 4] := 0.0000;
    a_StateMatrix_A[1, 5] := 0.0000;
    a_StateMatrix_A[1, 6] := 0.0000;
    a_StateMatrix_A[1, 7] := 0.0000;
    a_StateMatrix_A[1, 8] := 0.0000;
    a_StateMatrix_A[2, 1] := 0.0820;
    a_StateMatrix_A[2, 2] := 0.8640;
    a_StateMatrix_A[2, 3] := 0.0000;
    a_StateMatrix_A[2, 4] := -0.0180;
    a_StateMatrix_A[2, 5] := 0.0150;
    a_StateMatrix_A[2, 6] := 0.0000;
    a_StateMatrix_A[2, 7] := 0.0240;
    a_StateMatrix_A[2, 8] := -0.0110;
    a_StateMatrix_A[3, 1] := 0.2450;
    a_StateMatrix_A[3, 2] := 0.0000;
    a_StateMatrix_A[3, 3] := 0.9200;
    a_StateMatrix_A[3, 4] := 0.0000;
    a_StateMatrix_A[3, 5] := 0.0000;
    a_StateMatrix_A[3, 6] := 0.0000;
    a_StateMatrix_A[3, 7] := 0.0000;
    a_StateMatrix_A[3, 8] := 0.0000;
    a_StateMatrix_A[4, 1] := 0.0000;
    a_StateMatrix_A[4, 2] := 0.3100;
    a_StateMatrix_A[4, 3] := 0.0000;
    a_StateMatrix_A[4, 4] := 0.9150;
    a_StateMatrix_A[4, 5] := -0.0220;
    a_StateMatrix_A[4, 6] := 0.0000;
    a_StateMatrix_A[4, 7] := 0.0000;
    a_StateMatrix_A[4, 8] := 0.0350;
    a_StateMatrix_A[5, 1] := 0.0000;
    a_StateMatrix_A[5, 2] := 0.0450;
    a_StateMatrix_A[5, 3] := 0.0000;
    a_StateMatrix_A[5, 4] := -0.0160;
    a_StateMatrix_A[5, 5] := 0.8750;
    a_StateMatrix_A[5, 6] := 0.0250;
    a_StateMatrix_A[5, 7] := 0.0850;
    a_StateMatrix_A[5, 8] := 0.0000;
    a_StateMatrix_A[6, 1] := 0.0000;
    a_StateMatrix_A[6, 2] := 0.0000;
    a_StateMatrix_A[6, 3] := 0.0000;
    a_StateMatrix_A[6, 4] := 0.0000;
    a_StateMatrix_A[6, 5] := 0.0180;
    a_StateMatrix_A[6, 6] := 0.8520;
    a_StateMatrix_A[6, 7] := 0.0420;
    a_StateMatrix_A[6, 8] := 0.0000;
    a_StateMatrix_A[7, 1] := 0.0000;
    a_StateMatrix_A[7, 2] := 0.0000;
    a_StateMatrix_A[7, 3] := 0.0000;
    a_StateMatrix_A[7, 4] := 0.0000;
    a_StateMatrix_A[7, 5] := 0.0000;
    a_StateMatrix_A[7, 6] := 0.0000;
    a_StateMatrix_A[7, 7] := 0.9920;
    a_StateMatrix_A[7, 8] := 0.0000;
    a_StateMatrix_A[8, 1] := 0.0000;
    a_StateMatrix_A[8, 2] := -0.0250;
    a_StateMatrix_A[8, 3] := 0.0000;
    a_StateMatrix_A[8, 4] := 0.0140;
    a_StateMatrix_A[8, 5] := 0.0000;
    a_StateMatrix_A[8, 6] := 0.0000;
    a_StateMatrix_A[8, 7] := 0.0000;
    a_StateMatrix_A[8, 8] := 0.8950;

    (* --- Discrete Input Coupling Matrix B (8x8) --- *)
    (* Inputs: 1:GapTrim1 [um], 2:GapTrim5 [um], 3:SpdTrim1 [rpm], 4:SpdTrim5 [rpm], *)
    (*         5:WRB_Trim [bar], 6:IRS_Trim [mm], 7:Cool_Trim [%], 8:TenBack_Trim [kN] *)
    b_InputMatrix_B[1, 1] := 0.7200;
    b_InputMatrix_B[1, 2] := 0.0000;
    b_InputMatrix_B[1, 3] := -0.0450;
    b_InputMatrix_B[1, 4] := 0.0000;
    b_InputMatrix_B[1, 5] := 0.0000;
    b_InputMatrix_B[1, 6] := 0.0000;
    b_InputMatrix_B[1, 7] := 0.0000;
    b_InputMatrix_B[1, 8] := -0.0280;
    b_InputMatrix_B[2, 1] := 0.0650;
    b_InputMatrix_B[2, 2] := 0.6950;
    b_InputMatrix_B[2, 3] := 0.0000;
    b_InputMatrix_B[2, 4] := -0.0520;
    b_InputMatrix_B[2, 5] := -0.0120;
    b_InputMatrix_B[2, 6] := -0.0080;
    b_InputMatrix_B[2, 7] := -0.0040;
    b_InputMatrix_B[2, 8] := 0.0000;
    b_InputMatrix_B[3, 1] := -0.4100;
    b_InputMatrix_B[3, 2] := 0.0000;
    b_InputMatrix_B[3, 3] := 0.3850;
    b_InputMatrix_B[3, 4] := 0.0000;
    b_InputMatrix_B[3, 5] := 0.0000;
    b_InputMatrix_B[3, 6] := 0.0000;
    b_InputMatrix_B[3, 7] := 0.0000;
    b_InputMatrix_B[3, 8] := 0.1500;
    b_InputMatrix_B[4, 1] := 0.0000;
    b_InputMatrix_B[4, 2] := -0.4850;
    b_InputMatrix_B[4, 3] := 0.0000;
    b_InputMatrix_B[4, 4] := 0.4120;
    b_InputMatrix_B[4, 5] := 0.0000;
    b_InputMatrix_B[4, 6] := 0.0000;
    b_InputMatrix_B[4, 7] := 0.0000;
    b_InputMatrix_B[4, 8] := 0.0000;
    b_InputMatrix_B[5, 1] := 0.0000;
    b_InputMatrix_B[5, 2] := -0.0250;
    b_InputMatrix_B[5, 3] := 0.0000;
    b_InputMatrix_B[5, 4] := 0.0000;
    b_InputMatrix_B[5, 5] := -0.1420;
    b_InputMatrix_B[5, 6] := -0.0350;
    b_InputMatrix_B[5, 7] := -0.0280;
    b_InputMatrix_B[5, 8] := 0.0000;
    b_InputMatrix_B[6, 1] := 0.0000;
    b_InputMatrix_B[6, 2] := 0.0000;
    b_InputMatrix_B[6, 3] := 0.0000;
    b_InputMatrix_B[6, 4] := 0.0000;
    b_InputMatrix_B[6, 5] := -0.0220;
    b_InputMatrix_B[6, 6] := -0.1650;
    b_InputMatrix_B[6, 7] := -0.0180;
    b_InputMatrix_B[6, 8] := 0.0000;
    b_InputMatrix_B[7, 1] := 0.0000;
    b_InputMatrix_B[7, 2] := 0.0000;
    b_InputMatrix_B[7, 3] := 0.0000;
    b_InputMatrix_B[7, 4] := 0.0000;
    b_InputMatrix_B[7, 5] := 0.0000;
    b_InputMatrix_B[7, 6] := 0.0000;
    b_InputMatrix_B[7, 7] := -0.0850;
    b_InputMatrix_B[7, 8] := 0.0000;
    b_InputMatrix_B[8, 1] := 0.0000;
    b_InputMatrix_B[8, 2] := 0.0350;
    b_InputMatrix_B[8, 3] := 0.0000;
    b_InputMatrix_B[8, 4] := 0.0280;
    b_InputMatrix_B[8, 5] := 0.0000;
    b_InputMatrix_B[8, 6] := 0.0000;
    b_InputMatrix_B[8, 7] := 0.0000;
    b_InputMatrix_B[8, 8] := 0.0000;

    (* --- Discrete Output Measurement Matrix C (8x8) --- *)
    c_OutputMatrix_C[1, 1] := 1.0000;
    c_OutputMatrix_C[1, 2] := 0.0000;
    c_OutputMatrix_C[1, 3] := 0.0000;
    c_OutputMatrix_C[1, 4] := 0.0000;
    c_OutputMatrix_C[1, 5] := 0.0000;
    c_OutputMatrix_C[1, 6] := 0.0000;
    c_OutputMatrix_C[1, 7] := 0.0000;
    c_OutputMatrix_C[1, 8] := 0.0000;
    c_OutputMatrix_C[2, 1] := 0.0000;
    c_OutputMatrix_C[2, 2] := 1.0000;
    c_OutputMatrix_C[2, 3] := 0.0000;
    c_OutputMatrix_C[2, 4] := 0.0000;
    c_OutputMatrix_C[2, 5] := 0.0000;
    c_OutputMatrix_C[2, 6] := 0.0000;
    c_OutputMatrix_C[2, 7] := 0.0000;
    c_OutputMatrix_C[2, 8] := 0.0000;
    c_OutputMatrix_C[3, 1] := 0.0000;
    c_OutputMatrix_C[3, 2] := 0.0000;
    c_OutputMatrix_C[3, 3] := 1.0000;
    c_OutputMatrix_C[3, 4] := 0.0000;
    c_OutputMatrix_C[3, 5] := 0.0000;
    c_OutputMatrix_C[3, 6] := 0.0000;
    c_OutputMatrix_C[3, 7] := 0.0000;
    c_OutputMatrix_C[3, 8] := 0.0000;
    c_OutputMatrix_C[4, 1] := 0.0000;
    c_OutputMatrix_C[4, 2] := 0.0000;
    c_OutputMatrix_C[4, 3] := 0.0000;
    c_OutputMatrix_C[4, 4] := 1.0000;
    c_OutputMatrix_C[4, 5] := 0.0000;
    c_OutputMatrix_C[4, 6] := 0.0000;
    c_OutputMatrix_C[4, 7] := 0.0000;
    c_OutputMatrix_C[4, 8] := 0.0000;
    c_OutputMatrix_C[5, 1] := 0.0000;
    c_OutputMatrix_C[5, 2] := 0.0000;
    c_OutputMatrix_C[5, 3] := 0.0000;
    c_OutputMatrix_C[5, 4] := 0.0000;
    c_OutputMatrix_C[5, 5] := 1.0000;
    c_OutputMatrix_C[5, 6] := 0.0000;
    c_OutputMatrix_C[5, 7] := 0.0000;
    c_OutputMatrix_C[5, 8] := 0.0000;
    c_OutputMatrix_C[6, 1] := 0.0000;
    c_OutputMatrix_C[6, 2] := 0.0000;
    c_OutputMatrix_C[6, 3] := 0.0000;
    c_OutputMatrix_C[6, 4] := 0.0000;
    c_OutputMatrix_C[6, 5] := 0.0000;
    c_OutputMatrix_C[6, 6] := 1.0000;
    c_OutputMatrix_C[6, 7] := 0.0000;
    c_OutputMatrix_C[6, 8] := 0.0000;
    c_OutputMatrix_C[7, 1] := 0.0000;
    c_OutputMatrix_C[7, 2] := 0.0000;
    c_OutputMatrix_C[7, 3] := 0.0000;
    c_OutputMatrix_C[7, 4] := 0.0000;
    c_OutputMatrix_C[7, 5] := 0.0000;
    c_OutputMatrix_C[7, 6] := 0.0000;
    c_OutputMatrix_C[7, 7] := 1.0000;
    c_OutputMatrix_C[7, 8] := 0.0000;
    c_OutputMatrix_C[8, 1] := 0.0000;
    c_OutputMatrix_C[8, 2] := 0.0000;
    c_OutputMatrix_C[8, 3] := 0.0000;
    c_OutputMatrix_C[8, 4] := 0.0000;
    c_OutputMatrix_C[8, 5] := 0.0000;
    c_OutputMatrix_C[8, 6] := 0.0000;
    c_OutputMatrix_C[8, 7] := 0.0000;
    c_OutputMatrix_C[8, 8] := 1.0000;

    (* --- Direct Feedthrough Matrix D (8x8) --- *)
    d_FeedthroughMatrix_D[1, 1] := 0.0000;
    d_FeedthroughMatrix_D[1, 2] := 0.0000;
    d_FeedthroughMatrix_D[1, 3] := 0.0000;
    d_FeedthroughMatrix_D[1, 4] := 0.0000;
    d_FeedthroughMatrix_D[1, 5] := 0.0000;
    d_FeedthroughMatrix_D[1, 6] := 0.0000;
    d_FeedthroughMatrix_D[1, 7] := 0.0000;
    d_FeedthroughMatrix_D[1, 8] := 0.0000;
    d_FeedthroughMatrix_D[2, 1] := 0.0000;
    d_FeedthroughMatrix_D[2, 2] := 0.0000;
    d_FeedthroughMatrix_D[2, 3] := 0.0000;
    d_FeedthroughMatrix_D[2, 4] := 0.0000;
    d_FeedthroughMatrix_D[2, 5] := 0.0000;
    d_FeedthroughMatrix_D[2, 6] := 0.0000;
    d_FeedthroughMatrix_D[2, 7] := 0.0000;
    d_FeedthroughMatrix_D[2, 8] := 0.0000;
    d_FeedthroughMatrix_D[3, 1] := 0.0000;
    d_FeedthroughMatrix_D[3, 2] := 0.0000;
    d_FeedthroughMatrix_D[3, 3] := 0.0000;
    d_FeedthroughMatrix_D[3, 4] := 0.0000;
    d_FeedthroughMatrix_D[3, 5] := 0.0000;
    d_FeedthroughMatrix_D[3, 6] := 0.0000;
    d_FeedthroughMatrix_D[3, 7] := 0.0000;
    d_FeedthroughMatrix_D[3, 8] := 0.0000;
    d_FeedthroughMatrix_D[4, 1] := 0.0000;
    d_FeedthroughMatrix_D[4, 2] := 0.0000;
    d_FeedthroughMatrix_D[4, 3] := 0.0000;
    d_FeedthroughMatrix_D[4, 4] := 0.0000;
    d_FeedthroughMatrix_D[4, 5] := 0.0000;
    d_FeedthroughMatrix_D[4, 6] := 0.0000;
    d_FeedthroughMatrix_D[4, 7] := 0.0000;
    d_FeedthroughMatrix_D[4, 8] := 0.0000;
    d_FeedthroughMatrix_D[5, 1] := 0.0000;
    d_FeedthroughMatrix_D[5, 2] := 0.0000;
    d_FeedthroughMatrix_D[5, 3] := 0.0000;
    d_FeedthroughMatrix_D[5, 4] := 0.0000;
    d_FeedthroughMatrix_D[5, 5] := 0.0000;
    d_FeedthroughMatrix_D[5, 6] := 0.0000;
    d_FeedthroughMatrix_D[5, 7] := 0.0000;
    d_FeedthroughMatrix_D[5, 8] := 0.0000;
    d_FeedthroughMatrix_D[6, 1] := 0.0000;
    d_FeedthroughMatrix_D[6, 2] := 0.0000;
    d_FeedthroughMatrix_D[6, 3] := 0.0000;
    d_FeedthroughMatrix_D[6, 4] := 0.0000;
    d_FeedthroughMatrix_D[6, 5] := 0.0000;
    d_FeedthroughMatrix_D[6, 6] := 0.0000;
    d_FeedthroughMatrix_D[6, 7] := 0.0000;
    d_FeedthroughMatrix_D[6, 8] := 0.0000;
    d_FeedthroughMatrix_D[7, 1] := 0.0000;
    d_FeedthroughMatrix_D[7, 2] := 0.0000;
    d_FeedthroughMatrix_D[7, 3] := 0.0000;
    d_FeedthroughMatrix_D[7, 4] := 0.0000;
    d_FeedthroughMatrix_D[7, 5] := 0.0000;
    d_FeedthroughMatrix_D[7, 6] := 0.0000;
    d_FeedthroughMatrix_D[7, 7] := 0.0000;
    d_FeedthroughMatrix_D[7, 8] := 0.0000;
    d_FeedthroughMatrix_D[8, 1] := 0.0000;
    d_FeedthroughMatrix_D[8, 2] := 0.0000;
    d_FeedthroughMatrix_D[8, 3] := 0.0000;
    d_FeedthroughMatrix_D[8, 4] := 0.0000;
    d_FeedthroughMatrix_D[8, 5] := 0.0000;
    d_FeedthroughMatrix_D[8, 6] := 0.0000;
    d_FeedthroughMatrix_D[8, 7] := 0.0000;
    d_FeedthroughMatrix_D[8, 8] := 0.0000;

    (* --- Discrete Steady-State Kalman Observer Gain L (8x8) --- *)
    r_KalmanObserverGain_L[1, 1] := 0.2500;
    r_KalmanObserverGain_L[1, 2] := 0.0050;
    r_KalmanObserverGain_L[1, 3] := 0.0000;
    r_KalmanObserverGain_L[1, 4] := 0.0000;
    r_KalmanObserverGain_L[1, 5] := 0.0000;
    r_KalmanObserverGain_L[1, 6] := 0.0000;
    r_KalmanObserverGain_L[1, 7] := 0.0000;
    r_KalmanObserverGain_L[1, 8] := 0.0000;
    r_KalmanObserverGain_L[2, 1] := 0.0050;
    r_KalmanObserverGain_L[2, 2] := 0.2800;
    r_KalmanObserverGain_L[2, 3] := 0.0050;
    r_KalmanObserverGain_L[2, 4] := 0.0000;
    r_KalmanObserverGain_L[2, 5] := 0.0000;
    r_KalmanObserverGain_L[2, 6] := 0.0000;
    r_KalmanObserverGain_L[2, 7] := 0.0000;
    r_KalmanObserverGain_L[2, 8] := 0.0000;
    r_KalmanObserverGain_L[3, 1] := 0.0000;
    r_KalmanObserverGain_L[3, 2] := 0.0050;
    r_KalmanObserverGain_L[3, 3] := 0.2200;
    r_KalmanObserverGain_L[3, 4] := 0.0050;
    r_KalmanObserverGain_L[3, 5] := 0.0000;
    r_KalmanObserverGain_L[3, 6] := 0.0000;
    r_KalmanObserverGain_L[3, 7] := 0.0000;
    r_KalmanObserverGain_L[3, 8] := 0.0000;
    r_KalmanObserverGain_L[4, 1] := 0.0000;
    r_KalmanObserverGain_L[4, 2] := 0.0000;
    r_KalmanObserverGain_L[4, 3] := 0.0050;
    r_KalmanObserverGain_L[4, 4] := 0.2400;
    r_KalmanObserverGain_L[4, 5] := 0.0050;
    r_KalmanObserverGain_L[4, 6] := 0.0000;
    r_KalmanObserverGain_L[4, 7] := 0.0000;
    r_KalmanObserverGain_L[4, 8] := 0.0000;
    r_KalmanObserverGain_L[5, 1] := 0.0000;
    r_KalmanObserverGain_L[5, 2] := 0.0000;
    r_KalmanObserverGain_L[5, 3] := 0.0000;
    r_KalmanObserverGain_L[5, 4] := 0.0050;
    r_KalmanObserverGain_L[5, 5] := 0.1800;
    r_KalmanObserverGain_L[5, 6] := 0.0050;
    r_KalmanObserverGain_L[5, 7] := 0.0000;
    r_KalmanObserverGain_L[5, 8] := 0.0000;
    r_KalmanObserverGain_L[6, 1] := 0.0000;
    r_KalmanObserverGain_L[6, 2] := 0.0000;
    r_KalmanObserverGain_L[6, 3] := 0.0000;
    r_KalmanObserverGain_L[6, 4] := 0.0000;
    r_KalmanObserverGain_L[6, 5] := 0.0050;
    r_KalmanObserverGain_L[6, 6] := 0.1600;
    r_KalmanObserverGain_L[6, 7] := 0.0050;
    r_KalmanObserverGain_L[6, 8] := 0.0000;
    r_KalmanObserverGain_L[7, 1] := 0.0000;
    r_KalmanObserverGain_L[7, 2] := 0.0000;
    r_KalmanObserverGain_L[7, 3] := 0.0000;
    r_KalmanObserverGain_L[7, 4] := 0.0000;
    r_KalmanObserverGain_L[7, 5] := 0.0000;
    r_KalmanObserverGain_L[7, 6] := 0.0050;
    r_KalmanObserverGain_L[7, 7] := 0.0950;
    r_KalmanObserverGain_L[7, 8] := 0.0050;
    r_KalmanObserverGain_L[8, 1] := 0.0000;
    r_KalmanObserverGain_L[8, 2] := 0.0000;
    r_KalmanObserverGain_L[8, 3] := 0.0000;
    r_KalmanObserverGain_L[8, 4] := 0.0000;
    r_KalmanObserverGain_L[8, 5] := 0.0000;
    r_KalmanObserverGain_L[8, 6] := 0.0000;
    r_KalmanObserverGain_L[8, 7] := 0.0050;
    r_KalmanObserverGain_L[8, 8] := 0.1500;

    (* --- MPC Stage Weights Q, R and Terminal Weight P --- *)
    q_StatePenaltyDiagonal_Q[1] := 15.00;
    r_ControlPenaltyDiagonal_R[1] := 0.80;
    p_TerminalCostDiagonal_P[1] := 45.00;
    q_StatePenaltyDiagonal_Q[2] := 25.00;
    r_ControlPenaltyDiagonal_R[2] := 1.20;
    p_TerminalCostDiagonal_P[2] := 75.00;
    q_StatePenaltyDiagonal_Q[3] := 5.00;
    r_ControlPenaltyDiagonal_R[3] := 0.40;
    p_TerminalCostDiagonal_P[3] := 15.00;
    q_StatePenaltyDiagonal_Q[4] := 8.00;
    r_ControlPenaltyDiagonal_R[4] := 0.60;
    p_TerminalCostDiagonal_P[4] := 24.00;
    q_StatePenaltyDiagonal_Q[5] := 12.00;
    r_ControlPenaltyDiagonal_R[5] := 0.50;
    p_TerminalCostDiagonal_P[5] := 36.00;
    q_StatePenaltyDiagonal_Q[6] := 10.00;
    r_ControlPenaltyDiagonal_R[6] := 0.70;
    p_TerminalCostDiagonal_P[6] := 30.00;
    q_StatePenaltyDiagonal_Q[7] := 2.00;
    r_ControlPenaltyDiagonal_R[7] := 0.30;
    p_TerminalCostDiagonal_P[7] := 6.00;
    q_StatePenaltyDiagonal_Q[8] := 4.00;
    r_ControlPenaltyDiagonal_R[8] := 0.50;
    p_TerminalCostDiagonal_P[8] := 12.00;

    (* --- Actuator Saturation Bounds & Slew Limits --- *)
    r_ActuatorLowerSaturation_UMin[1] := -150.00;
    r_ActuatorUpperSaturation_UMax[1] := 150.00;
    r_ActuatorSlewRateLimit_DeltaUMax[1] := 35.00;
    r_ActuatorLowerSaturation_UMin[2] := -120.00;
    r_ActuatorUpperSaturation_UMax[2] := 120.00;
    r_ActuatorSlewRateLimit_DeltaUMax[2] := 30.00;
    r_ActuatorLowerSaturation_UMin[3] := -80.00;
    r_ActuatorUpperSaturation_UMax[3] := 80.00;
    r_ActuatorSlewRateLimit_DeltaUMax[3] := 20.00;
    r_ActuatorLowerSaturation_UMin[4] := -100.00;
    r_ActuatorUpperSaturation_UMax[4] := 100.00;
    r_ActuatorSlewRateLimit_DeltaUMax[4] := 25.00;
    r_ActuatorLowerSaturation_UMin[5] := -40.00;
    r_ActuatorUpperSaturation_UMax[5] := 40.00;
    r_ActuatorSlewRateLimit_DeltaUMax[5] := 15.00;
    r_ActuatorLowerSaturation_UMin[6] := -80.00;
    r_ActuatorUpperSaturation_UMax[6] := 80.00;
    r_ActuatorSlewRateLimit_DeltaUMax[6] := 10.00;
    r_ActuatorLowerSaturation_UMin[7] := -50.00;
    r_ActuatorUpperSaturation_UMax[7] := 50.00;
    r_ActuatorSlewRateLimit_DeltaUMax[7] := 10.00;
    r_ActuatorLowerSaturation_UMin[8] := -60.00;
    r_ActuatorUpperSaturation_UMax[8] := 60.00;
    r_ActuatorSlewRateLimit_DeltaUMax[8] := 15.00;
    r_PGD_GradientStepSize_Alpha := 0.035;
    di_PGD_MaxIterations := 12;

    (* --- 2oo3 TMR Discrepancy Limits & Dwell Trip Thresholds --- *)
    r_TMR_Triad1_DiscrepancyLimits := 12.0; (* Thickness tolerance 12.0 [um] *)
    r_TMR_Triad2_DiscrepancyLimits := 250.0; (* Stand 1 roll force tolerance 250.0 [kN] *)
    r_TMR_Triad3_DiscrepancyLimits := 15.0;  (* Stand 4-5 strip tension tolerance 15.0 [kN] *)
    r_TMR_Triad4_DiscrepancyLimits := 8.5;   (* HAGC hydraulic pressure tolerance 8.5 [bar] *)
    r_TMR_DiscrepancyTripTimeLimit := 0.050; (* 50 ms dwell before channel isolation trip [s] *)

    (* --- BISRA Mill Spring Housing Stiffness & Zeroing Constants --- *)
    r_MillStiffnessModulus_M[1] := 5200.0; (* Stand 1 stiffness [kN/mm] *)
    r_RollForceZeroReference_F0[1] := 3200.0; (* Stand 1 F0 [kN] *)
    r_GapPositionZeroReference_S0[1] := 1850.0; (* Stand 1 S0 [um] *)
    r_OilFilmCoeff_K1[1] := 0.0350;
    r_OilFilmCoeff_K2[1] := 0.00001200;
    r_RollWearRateFactor[1] := 0.00420;
    r_EccentricityHarmonicNotchFreq[1] := 4.85; (* Backup roll rotational fundamental [Hz] *)
    r_MillStiffnessModulus_M[2] := 5350.0; (* Stand 2 stiffness [kN/mm] *)
    r_RollForceZeroReference_F0[2] := 3100.0; (* Stand 2 F0 [kN] *)
    r_GapPositionZeroReference_S0[2] := 1620.0; (* Stand 2 S0 [um] *)
    r_OilFilmCoeff_K1[2] := 0.0320;
    r_OilFilmCoeff_K2[2] := 0.00001100;
    r_RollWearRateFactor[2] := 0.00380;
    r_EccentricityHarmonicNotchFreq[2] := 4.85; (* Backup roll rotational fundamental [Hz] *)
    r_MillStiffnessModulus_M[3] := 5450.0; (* Stand 3 stiffness [kN/mm] *)
    r_RollForceZeroReference_F0[3] := 3050.0; (* Stand 3 F0 [kN] *)
    r_GapPositionZeroReference_S0[3] := 1410.0; (* Stand 3 S0 [um] *)
    r_OilFilmCoeff_K1[3] := 0.0300;
    r_OilFilmCoeff_K2[3] := 0.00001000;
    r_RollWearRateFactor[3] := 0.00350;
    r_EccentricityHarmonicNotchFreq[3] := 4.85; (* Backup roll rotational fundamental [Hz] *)
    r_MillStiffnessModulus_M[4] := 5600.0; (* Stand 4 stiffness [kN/mm] *)
    r_RollForceZeroReference_F0[4] := 2900.0; (* Stand 4 F0 [kN] *)
    r_GapPositionZeroReference_S0[4] := 1180.0; (* Stand 4 S0 [um] *)
    r_OilFilmCoeff_K1[4] := 0.0280;
    r_OilFilmCoeff_K2[4] := 0.00000900;
    r_RollWearRateFactor[4] := 0.00310;
    r_EccentricityHarmonicNotchFreq[4] := 4.85; (* Backup roll rotational fundamental [Hz] *)
    r_MillStiffnessModulus_M[5] := 5800.0; (* Stand 5 stiffness [kN/mm] *)
    r_RollForceZeroReference_F0[5] := 2750.0; (* Stand 5 F0 [kN] *)
    r_GapPositionZeroReference_S0[5] := 850.0; (* Stand 5 S0 [um] *)
    r_OilFilmCoeff_K1[5] := 0.0250;
    r_OilFilmCoeff_K2[5] := 0.00000800;
    r_RollWearRateFactor[5] := 0.00280;
    r_EccentricityHarmonicNotchFreq[5] := 4.85; (* Backup roll rotational fundamental [Hz] *)

    (* --- 32-Zone Lateral Coordinates & Orthogonal Legendre Polynomial Basis Vectors --- *)
    (* y in [-1.0(DS) .. +1.0(OS)], P1(y) = y, P2(y) = 3*y^2 - 1, P4(y) = 35*y^4 - 30*y^2 + 3 *)
    r_ZoneCoordinate_Y[1] := -1.00000;
    r_LegendreBasis_P1_Tilt[1] := -1.00000;
    r_LegendreBasis_P2_Parabolic[1] := 2.00000;
    r_LegendreBasis_P4_Quartic[1] := 8.00000;
    r_CoolingZoneDutyCycle_PWM[1] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[2] := -0.93548;
    r_LegendreBasis_P1_Tilt[2] := -0.93548;
    r_LegendreBasis_P2_Parabolic[2] := 1.62539;
    r_LegendreBasis_P4_Quartic[2] := 3.55094;
    r_CoolingZoneDutyCycle_PWM[2] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[3] := -0.87097;
    r_LegendreBasis_P1_Tilt[3] := -0.87097;
    r_LegendreBasis_P2_Parabolic[3] := 1.27575;
    r_LegendreBasis_P4_Quartic[3] := 0.38324;
    r_CoolingZoneDutyCycle_PWM[3] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[4] := -0.80645;
    r_LegendreBasis_P1_Tilt[4] := -0.80645;
    r_LegendreBasis_P2_Parabolic[4] := 0.95109;
    r_LegendreBasis_P4_Quartic[4] := -1.70685;
    r_CoolingZoneDutyCycle_PWM[4] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[5] := -0.74194;
    r_LegendreBasis_P1_Tilt[5] := -0.74194;
    r_LegendreBasis_P2_Parabolic[5] := 0.65140;
    r_LegendreBasis_P4_Quartic[5] := -2.90851;
    r_CoolingZoneDutyCycle_PWM[5] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[6] := -0.67742;
    r_LegendreBasis_P1_Tilt[6] := -0.67742;
    r_LegendreBasis_P2_Parabolic[6] := 0.37669;
    r_LegendreBasis_P4_Quartic[6] := -3.39638;
    r_CoolingZoneDutyCycle_PWM[6] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[7] := -0.61290;
    r_LegendreBasis_P1_Tilt[7] := -0.61290;
    r_LegendreBasis_P2_Parabolic[7] := 0.12695;
    r_LegendreBasis_P4_Quartic[7] := -3.33055;
    r_CoolingZoneDutyCycle_PWM[7] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[8] := -0.54839;
    r_LegendreBasis_P1_Tilt[8] := -0.54839;
    r_LegendreBasis_P2_Parabolic[8] := -0.09781;
    r_LegendreBasis_P4_Quartic[8] := -2.85654;
    r_CoolingZoneDutyCycle_PWM[8] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[9] := -0.48387;
    r_LegendreBasis_P1_Tilt[9] := -0.48387;
    r_LegendreBasis_P2_Parabolic[9] := -0.29761;
    r_LegendreBasis_P4_Quartic[9] := -2.10533;
    r_CoolingZoneDutyCycle_PWM[9] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[10] := -0.41935;
    r_LegendreBasis_P1_Tilt[10] := -0.41935;
    r_LegendreBasis_P2_Parabolic[10] := -0.47242;
    r_LegendreBasis_P4_Quartic[10] := -1.19334;
    r_CoolingZoneDutyCycle_PWM[10] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[11] := -0.35484;
    r_LegendreBasis_P1_Tilt[11] := -0.35484;
    r_LegendreBasis_P2_Parabolic[11] := -0.62227;
    r_LegendreBasis_P4_Quartic[11] := -0.22244;
    r_CoolingZoneDutyCycle_PWM[11] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[12] := -0.29032;
    r_LegendreBasis_P1_Tilt[12] := -0.29032;
    r_LegendreBasis_P2_Parabolic[12] := -0.74714;
    r_LegendreBasis_P4_Quartic[12] := 0.72004;
    r_CoolingZoneDutyCycle_PWM[12] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[13] := -0.22581;
    r_LegendreBasis_P1_Tilt[13] := -0.22581;
    r_LegendreBasis_P2_Parabolic[13] := -0.84703;
    r_LegendreBasis_P4_Quartic[13] := 1.56134;
    r_CoolingZoneDutyCycle_PWM[13] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[14] := -0.16129;
    r_LegendreBasis_P1_Tilt[14] := -0.16129;
    r_LegendreBasis_P2_Parabolic[14] := -0.92196;
    r_LegendreBasis_P4_Quartic[14] := 2.24325;
    r_CoolingZoneDutyCycle_PWM[14] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[15] := -0.09677;
    r_LegendreBasis_P1_Tilt[15] := -0.09677;
    r_LegendreBasis_P2_Parabolic[15] := -0.97190;
    r_LegendreBasis_P4_Quartic[15] := 2.72211;
    r_CoolingZoneDutyCycle_PWM[15] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[16] := -0.03226;
    r_LegendreBasis_P1_Tilt[16] := -0.03226;
    r_LegendreBasis_P2_Parabolic[16] := -0.99688;
    r_LegendreBasis_P4_Quartic[16] := 2.96882;
    r_CoolingZoneDutyCycle_PWM[16] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[17] := 0.03226;
    r_LegendreBasis_P1_Tilt[17] := 0.03226;
    r_LegendreBasis_P2_Parabolic[17] := -0.99688;
    r_LegendreBasis_P4_Quartic[17] := 2.96882;
    r_CoolingZoneDutyCycle_PWM[17] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[18] := 0.09677;
    r_LegendreBasis_P1_Tilt[18] := 0.09677;
    r_LegendreBasis_P2_Parabolic[18] := -0.97190;
    r_LegendreBasis_P4_Quartic[18] := 2.72211;
    r_CoolingZoneDutyCycle_PWM[18] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[19] := 0.16129;
    r_LegendreBasis_P1_Tilt[19] := 0.16129;
    r_LegendreBasis_P2_Parabolic[19] := -0.92196;
    r_LegendreBasis_P4_Quartic[19] := 2.24325;
    r_CoolingZoneDutyCycle_PWM[19] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[20] := 0.22581;
    r_LegendreBasis_P1_Tilt[20] := 0.22581;
    r_LegendreBasis_P2_Parabolic[20] := -0.84703;
    r_LegendreBasis_P4_Quartic[20] := 1.56134;
    r_CoolingZoneDutyCycle_PWM[20] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[21] := 0.29032;
    r_LegendreBasis_P1_Tilt[21] := 0.29032;
    r_LegendreBasis_P2_Parabolic[21] := -0.74714;
    r_LegendreBasis_P4_Quartic[21] := 0.72004;
    r_CoolingZoneDutyCycle_PWM[21] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[22] := 0.35484;
    r_LegendreBasis_P1_Tilt[22] := 0.35484;
    r_LegendreBasis_P2_Parabolic[22] := -0.62227;
    r_LegendreBasis_P4_Quartic[22] := -0.22244;
    r_CoolingZoneDutyCycle_PWM[22] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[23] := 0.41935;
    r_LegendreBasis_P1_Tilt[23] := 0.41935;
    r_LegendreBasis_P2_Parabolic[23] := -0.47242;
    r_LegendreBasis_P4_Quartic[23] := -1.19334;
    r_CoolingZoneDutyCycle_PWM[23] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[24] := 0.48387;
    r_LegendreBasis_P1_Tilt[24] := 0.48387;
    r_LegendreBasis_P2_Parabolic[24] := -0.29761;
    r_LegendreBasis_P4_Quartic[24] := -2.10533;
    r_CoolingZoneDutyCycle_PWM[24] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[25] := 0.54839;
    r_LegendreBasis_P1_Tilt[25] := 0.54839;
    r_LegendreBasis_P2_Parabolic[25] := -0.09781;
    r_LegendreBasis_P4_Quartic[25] := -2.85654;
    r_CoolingZoneDutyCycle_PWM[25] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[26] := 0.61290;
    r_LegendreBasis_P1_Tilt[26] := 0.61290;
    r_LegendreBasis_P2_Parabolic[26] := 0.12695;
    r_LegendreBasis_P4_Quartic[26] := -3.33055;
    r_CoolingZoneDutyCycle_PWM[26] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[27] := 0.67742;
    r_LegendreBasis_P1_Tilt[27] := 0.67742;
    r_LegendreBasis_P2_Parabolic[27] := 0.37669;
    r_LegendreBasis_P4_Quartic[27] := -3.39638;
    r_CoolingZoneDutyCycle_PWM[27] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[28] := 0.74194;
    r_LegendreBasis_P1_Tilt[28] := 0.74194;
    r_LegendreBasis_P2_Parabolic[28] := 0.65140;
    r_LegendreBasis_P4_Quartic[28] := -2.90851;
    r_CoolingZoneDutyCycle_PWM[28] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[29] := 0.80645;
    r_LegendreBasis_P1_Tilt[29] := 0.80645;
    r_LegendreBasis_P2_Parabolic[29] := 0.95109;
    r_LegendreBasis_P4_Quartic[29] := -1.70685;
    r_CoolingZoneDutyCycle_PWM[29] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[30] := 0.87097;
    r_LegendreBasis_P1_Tilt[30] := 0.87097;
    r_LegendreBasis_P2_Parabolic[30] := 1.27575;
    r_LegendreBasis_P4_Quartic[30] := 0.38324;
    r_CoolingZoneDutyCycle_PWM[30] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[31] := 0.93548;
    r_LegendreBasis_P1_Tilt[31] := 0.93548;
    r_LegendreBasis_P2_Parabolic[31] := 1.62539;
    r_LegendreBasis_P4_Quartic[31] := 3.55094;
    r_CoolingZoneDutyCycle_PWM[31] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[32] := 1.00000;
    r_LegendreBasis_P1_Tilt[32] := 1.00000;
    r_LegendreBasis_P2_Parabolic[32] := 2.00000;
    r_LegendreBasis_P4_Quartic[32] := 8.00000;
    r_CoolingZoneDutyCycle_PWM[32] := 25.0; (* Default baseline cooling spray duty 25% [%] *)

    r_Sensitivity_WRB_to_Lambda2 := 0.285;  (* [bar/I-unit] *)
    r_Sensitivity_IRB_to_Lambda2 := 0.195;  (* [bar/I-unit] *)
    r_Sensitivity_IRS_to_Lambda4 := 0.420;  (* [mm/I-unit] *)
    r_Sensitivity_Tilt_to_Lambda1 := 0.650; (* [um/I-unit] *)
    r_CoolingPWM_BasePeriod := 2.5;         (* 2.5 s base PWM period for spray solenoids [s] *)

    (* --- 2D Work Roll Thermal Diffusion Model Parameters --- *)
    r_RollThermalConductivity_K := 38.5;     (* High-Cr forged roll steel [W/(m*K)] *)
    r_RollSpecificHeat_Cp := 480.0;          (* [J/(kg*K)] *)
    r_RollDensity_Rho := 7850.0;             (* [kg/m3] *)
    r_RollThermalDiffusivity_Alpha := 38.5 / (7850.0 * 480.0); (* ~1.02e-5 [m2/s] *)
    r_RollThermalExpansionCoeff := 0.0000122; (* 12.2 um/(m*K) [1/K] *)
    r_WorkRollDiameter_Nominal := 425.0;     (* Nominal diameter 425 mm [mm] *)
    r_WorkRollBarrelLength := 1950.0;        (* Barrel length 1950 mm [mm] *)
    r_RollThermalNodes_T[1, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[1, 1] := 45.0;
    r_RollThermalNodes_T[1, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[1, 2] := 45.0;
    r_RollThermalNodes_T[1, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[1, 3] := 45.0;
    r_RollThermalNodes_T[1, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[1, 4] := 45.0;
    r_RollThermalNodes_T[2, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[2, 1] := 45.0;
    r_RollThermalNodes_T[2, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[2, 2] := 45.0;
    r_RollThermalNodes_T[2, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[2, 3] := 45.0;
    r_RollThermalNodes_T[2, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[2, 4] := 45.0;
    r_RollThermalNodes_T[3, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[3, 1] := 45.0;
    r_RollThermalNodes_T[3, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[3, 2] := 45.0;
    r_RollThermalNodes_T[3, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[3, 3] := 45.0;
    r_RollThermalNodes_T[3, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[3, 4] := 45.0;
    r_RollThermalNodes_T[4, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[4, 1] := 45.0;
    r_RollThermalNodes_T[4, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[4, 2] := 45.0;
    r_RollThermalNodes_T[4, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[4, 3] := 45.0;
    r_RollThermalNodes_T[4, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[4, 4] := 45.0;
    r_RollThermalNodes_T[5, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[5, 1] := 45.0;
    r_RollThermalNodes_T[5, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[5, 2] := 45.0;
    r_RollThermalNodes_T[5, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[5, 3] := 45.0;
    r_RollThermalNodes_T[5, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[5, 4] := 45.0;
    r_RollThermalNodes_T[6, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[6, 1] := 45.0;
    r_RollThermalNodes_T[6, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[6, 2] := 45.0;
    r_RollThermalNodes_T[6, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[6, 3] := 45.0;
    r_RollThermalNodes_T[6, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[6, 4] := 45.0;
    r_RollThermalNodes_T[7, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[7, 1] := 45.0;
    r_RollThermalNodes_T[7, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[7, 2] := 45.0;
    r_RollThermalNodes_T[7, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[7, 3] := 45.0;
    r_RollThermalNodes_T[7, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[7, 4] := 45.0;
    r_RollThermalNodes_T[8, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[8, 1] := 45.0;
    r_RollThermalNodes_T[8, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[8, 2] := 45.0;
    r_RollThermalNodes_T[8, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[8, 3] := 45.0;
    r_RollThermalNodes_T[8, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[8, 4] := 45.0;

    (* --- Inter-Stand Tension PI Gains & Decoupling Ratios --- *)
    r_TensionGain_Kp := 0.045;               (* Proportional gain [rpm/kN] *)
    r_TensionGain_Ti := 0.250;               (* Reset integral time [s] *)
    r_TensionDecouplingRatio_S1 := 0.88;     (* Stand 1 speed decoupling feedforward gain [-] *)
    r_TensionDecouplingRatio_S2 := 0.92;     (* Stand 2 speed decoupling feedforward gain [-] *)
    r_TensionDecouplingRatio_S3 := 0.95;     (* Stand 3 speed decoupling feedforward gain [-] *)
    r_TensionDecouplingRatio_S4 := 0.98;     (* Stand 4 speed decoupling feedforward gain [-] *)

    (* --- PackML Machine Dimensions & Defaults --- *)
    di_PackML_CurrentState := 2;             (* Initial state = STOPPED (2) [-] *)
    di_PackML_PreviousState := 2;
    r_PackML_StateDwellTimer := 0.0;
    di_PackML_InternalSubstep := 0;
    r_MillTotalLength_EntryToExit := 68.5;   (* Total strip line pass line distance 68.5 m [m] *)
    r_WeldSeamSlowdownSpeed := 120.0;        (* Crawling speed for weld seam passage 120 m/min [m/min] *)

    (* --- ANSI/ISA-18.2 Process Alarm Trip Points, Deadbands, & Debounce Durations --- *)
    r_Alarm_TripPoint_HH[1] := 25.0;
    r_Alarm_TripPoint_H[1] := 15.0;
    r_Alarm_TripPoint_L[1] := -15.0;
    r_Alarm_TripPoint_LL[1] := -25.0;
    r_Alarm_DeadbandHysteresis[1] := 2.0;
    r_Alarm_DebounceTimeOn[1] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[1] := FALSE;
    r_Alarm_TripPoint_HH[2] := 18.0;
    r_Alarm_TripPoint_H[2] := 10.0;
    r_Alarm_TripPoint_L[2] := -10.0;
    r_Alarm_TripPoint_LL[2] := -18.0;
    r_Alarm_DeadbandHysteresis[2] := 1.5;
    r_Alarm_DebounceTimeOn[2] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[2] := FALSE;
    r_Alarm_TripPoint_HH[3] := 22000.0;
    r_Alarm_TripPoint_H[3] := 20000.0;
    r_Alarm_TripPoint_L[3] := 6000.0;
    r_Alarm_TripPoint_LL[3] := 4000.0;
    r_Alarm_DeadbandHysteresis[3] := 200.0;
    r_Alarm_DebounceTimeOn[3] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[3] := FALSE;
    r_Alarm_TripPoint_HH[4] := 19500.0;
    r_Alarm_TripPoint_H[4] := 17500.0;
    r_Alarm_TripPoint_L[4] := 5500.0;
    r_Alarm_TripPoint_LL[4] := 3800.0;
    r_Alarm_DeadbandHysteresis[4] := 180.0;
    r_Alarm_DebounceTimeOn[4] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[4] := FALSE;
    r_Alarm_TripPoint_HH[5] := 240.0;
    r_Alarm_TripPoint_H[5] := 210.0;
    r_Alarm_TripPoint_L[5] := 85.0;
    r_Alarm_TripPoint_LL[5] := 50.0;
    r_Alarm_DeadbandHysteresis[5] := 5.0;
    r_Alarm_DebounceTimeOn[5] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[5] := FALSE;
    r_Alarm_TripPoint_HH[6] := 220.0;
    r_Alarm_TripPoint_H[6] := 190.0;
    r_Alarm_TripPoint_L[6] := 75.0;
    r_Alarm_TripPoint_LL[6] := 45.0;
    r_Alarm_DeadbandHysteresis[6] := 4.5;
    r_Alarm_DebounceTimeOn[6] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[6] := FALSE;
    r_Alarm_TripPoint_HH[7] := 200.0;
    r_Alarm_TripPoint_H[7] := 175.0;
    r_Alarm_TripPoint_L[7] := 65.0;
    r_Alarm_TripPoint_LL[7] := 35.0;
    r_Alarm_DeadbandHysteresis[7] := 4.0;
    r_Alarm_DebounceTimeOn[7] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[7] := FALSE;
    r_Alarm_TripPoint_HH[8] := 180.0;
    r_Alarm_TripPoint_H[8] := 155.0;
    r_Alarm_TripPoint_L[8] := 55.0;
    r_Alarm_TripPoint_LL[8] := 30.0;
    r_Alarm_DeadbandHysteresis[8] := 3.5;
    r_Alarm_DebounceTimeOn[8] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[8] := FALSE;
    r_Alarm_TripPoint_HH[9] := 28.0;
    r_Alarm_TripPoint_H[9] := 18.0;
    r_Alarm_TripPoint_L[9] := -1.0;
    r_Alarm_TripPoint_LL[9] := -2.0;
    r_Alarm_DeadbandHysteresis[9] := 1.5;
    r_Alarm_DebounceTimeOn[9] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[9] := FALSE;
    r_Alarm_TripPoint_HH[10] := 22.0;
    r_Alarm_TripPoint_H[10] := 14.0;
    r_Alarm_TripPoint_L[10] := -1.0;
    r_Alarm_TripPoint_LL[10] := -2.0;
    r_Alarm_DeadbandHysteresis[10] := 1.2;
    r_Alarm_DebounceTimeOn[10] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[10] := FALSE;
    r_Alarm_TripPoint_HH[11] := 315.0;
    r_Alarm_TripPoint_H[11] := 290.0;
    r_Alarm_TripPoint_L[11] := 180.0;
    r_Alarm_TripPoint_LL[11] := 150.0;
    r_Alarm_DeadbandHysteresis[11] := 5.0;
    r_Alarm_DebounceTimeOn[11] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[11] := FALSE;
    r_Alarm_TripPoint_HH[12] := 14.0;
    r_Alarm_TripPoint_H[12] := 12.0;
    r_Alarm_TripPoint_L[12] := 6.0;
    r_Alarm_TripPoint_LL[12] := 4.0;
    r_Alarm_DeadbandHysteresis[12] := 0.5;
    r_Alarm_DebounceTimeOn[12] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[12] := FALSE;
    r_Alarm_TripPoint_HH[13] := 140.0;
    r_Alarm_TripPoint_H[13] := 115.0;
    r_Alarm_TripPoint_L[13] := 30.0;
    r_Alarm_TripPoint_LL[13] := 15.0;
    r_Alarm_DeadbandHysteresis[13] := 3.0;
    r_Alarm_DebounceTimeOn[13] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[13] := FALSE;
    r_Alarm_TripPoint_HH[14] := 85.0;
    r_Alarm_TripPoint_H[14] := 72.0;
    r_Alarm_TripPoint_L[14] := 25.0;
    r_Alarm_TripPoint_LL[14] := 15.0;
    r_Alarm_DeadbandHysteresis[14] := 2.0;
    r_Alarm_DebounceTimeOn[14] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[14] := FALSE;
    r_Alarm_TripPoint_HH[15] := 125.0;
    r_Alarm_TripPoint_H[15] := 105.0;
    r_Alarm_TripPoint_L[15] := 15.0;
    r_Alarm_TripPoint_LL[15] := 5.0;
    r_Alarm_DeadbandHysteresis[15] := 2.5;
    r_Alarm_DebounceTimeOn[15] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[15] := FALSE;
    r_Alarm_TripPoint_HH[16] := 125.0;
    r_Alarm_TripPoint_H[16] := 105.0;
    r_Alarm_TripPoint_L[16] := 15.0;
    r_Alarm_TripPoint_LL[16] := 5.0;
    r_Alarm_DeadbandHysteresis[16] := 2.5;
    r_Alarm_DebounceTimeOn[16] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[16] := FALSE;

    (* --- ISO 13849-1 Cat 4 Safety Cross-Monitoring Limits --- *)
    r_SafetyMaxDiscrepancyLimit := 0.080;   (* Maximum allowed dual-channel discrepancy 80 ms [s] *)
    b_SafetyEStopLatched := FALSE;
    b_SafetyLightCurtainTripLatched := FALSE;
    b_SafetyInterlockFaultLatched := FALSE;
    b_FastAbortTrigger := FALSE;
    r_FastDumpHoldoffTimer := 0.0;

    (* --- Rolling 50-Coil SPC Buffer Baseline --- *)
    di_SPC_CoilBufferHeadPointer := 1;
    di_SPC_CoilsSampledCount := 0;
    b_SPC_BufferFull := FALSE;
    r_SPC_UpperSpecLimit_USL := 1010.0;     (* Nominal 1000 um +/- 10 um [um] *)
    r_SPC_LowerSpecLimit_LSL := 990.0;
    r_SPC_TargetNominal := 1000.0;
    r_SPC_CoilThicknessBuffer[1] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[2] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[3] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[4] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[5] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[6] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[7] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[8] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[9] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[10] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[11] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[12] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[13] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[14] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[15] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[16] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[17] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[18] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[19] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[20] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[21] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[22] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[23] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[24] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[25] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[26] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[27] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[28] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[29] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[30] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[31] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[32] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[33] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[34] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[35] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[36] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[37] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[38] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[39] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[40] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[41] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[42] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[43] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[44] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[45] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[46] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[47] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[48] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[49] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[50] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_SumMean := 50000.0;
    r_SPC_SumMeanSquares := 50000000.0;
    r_SPC_CalculatedMean := 1000.0;
    r_SPC_CalculatedStdDev := 1.25;
    r_SPC_Capability_Cp := 2.67;
    r_SPC_Capability_Cpk := 2.67;

    r_MaxGapSlewRate_um_per_s := 1200.0;    (* 1200 um/s maximum hydraulic servo velocity [um/s] *)
    r_MaxSpeedSlewRate_rpm_per_s := 45.0;   (* 45 rpm/s main drive speed ramp limit [rpm/s] *)
    r_MaxBendingSlewRate_bar_per_s := 150.0; (* 150 bar/s roll bending rate [bar/s] *)
    r_MaxShiftingSlewRate_mm_per_s := 25.0; (* 25 mm/s intermediate roll shift rate [mm/s] *)
    b_SystemInitialized := TRUE;            (* Latch initialization complete [BOOL] *)
END_IF;

(* ============================================================================================== *)
(* PHASE 1: ISO 13849-1 CATEGORY 4 PL e SAFETY DUAL-CHANNEL EVALUATION & FAST ABORT INTERLOCK     *)
(* Cross-channel discrepancy detection (<80 ms), EDM feedback validation, and fast hydraulic     *)
(* emergency roll gap opening (<15 ms) for cobble / strip rupture mitigation.                     *)
(* ============================================================================================== *)
(* --- 1.1 Operator Emergency Stop Dual-Channel Cross-Monitoring --- *)
IF (i_bMillEmergencyStopOperator XOR i_bMillEmergencyStopOperator_Ch2) THEN
    r_SafetyDiscrepancyTimer_EStop := r_SafetyDiscrepancyTimer_EStop + i_rCycleTimeDelta_Sec;
    IF r_SafetyDiscrepancyTimer_EStop >= r_SafetyMaxDiscrepancyLimit THEN
        b_SafetyInterlockFaultLatched := TRUE;
        b_FastAbortTrigger := TRUE;
    END_IF;
ELSE
    r_SafetyDiscrepancyTimer_EStop := 0.0;
END_IF;

IF (NOT i_bMillEmergencyStopOperator) OR (NOT i_bMillEmergencyStopOperator_Ch2) THEN
    b_SafetyEStopLatched := TRUE;
    b_FastAbortTrigger := TRUE;
END_IF;

(* --- 1.2 Entry Perimeter Optical Light Curtain Dual-Channel Cross-Monitoring --- *)
IF (i_bSafetyLightCurtainEntry_Ch1 XOR i_bSafetyLightCurtainEntry_Ch2) THEN
    r_SafetyDiscrepancyTimer_LightCurtainEntry := r_SafetyDiscrepancyTimer_LightCurtainEntry + i_rCycleTimeDelta_Sec;
    IF r_SafetyDiscrepancyTimer_LightCurtainEntry >= r_SafetyMaxDiscrepancyLimit THEN
        b_SafetyInterlockFaultLatched := TRUE;
        b_FastAbortTrigger := TRUE;
    END_IF;
ELSE
    r_SafetyDiscrepancyTimer_LightCurtainEntry := 0.0;
END_IF;

IF (NOT i_bSafetyLightCurtainEntry_Ch1) OR (NOT i_bSafetyLightCurtainEntry_Ch2) THEN
    b_SafetyLightCurtainTripLatched := TRUE;
    b_FastAbortTrigger := TRUE;
END_IF;

(* --- 1.3 Exit Perimeter Optical Light Curtain Dual-Channel Cross-Monitoring --- *)
IF (i_bSafetyLightCurtainExit_Ch1 XOR i_bSafetyLightCurtainExit_Ch2) THEN
    r_SafetyDiscrepancyTimer_LightCurtainExit := r_SafetyDiscrepancyTimer_LightCurtainExit + i_rCycleTimeDelta_Sec;
    IF r_SafetyDiscrepancyTimer_LightCurtainExit >= r_SafetyMaxDiscrepancyLimit THEN
        b_SafetyInterlockFaultLatched := TRUE;
        b_FastAbortTrigger := TRUE;
    END_IF;
ELSE
    r_SafetyDiscrepancyTimer_LightCurtainExit := 0.0;
END_IF;

IF (NOT i_bSafetyLightCurtainExit_Ch1) OR (NOT i_bSafetyLightCurtainExit_Ch2) THEN
    b_SafetyLightCurtainTripLatched := TRUE;
    b_FastAbortTrigger := TRUE;
END_IF;

(* --- 1.4 Roll Change Carriage Mechanical Home Lock Dual-Channel Cross-Monitoring --- *)
IF (i_bRollChangeCarriageInSafePos_Ch1 XOR i_bRollChangeCarriageInSafePos_Ch2) THEN
    r_SafetyDiscrepancyTimer_RollCar := r_SafetyDiscrepancyTimer_RollCar + i_rCycleTimeDelta_Sec;
    IF r_SafetyDiscrepancyTimer_RollCar >= r_SafetyMaxDiscrepancyLimit THEN
        b_SafetyInterlockFaultLatched := TRUE;
        b_FastAbortTrigger := TRUE;
    END_IF;
ELSE
    r_SafetyDiscrepancyTimer_RollCar := 0.0;
END_IF;

(* --- 1.5 Fast Dump Valve External Device Monitoring (EDM) Closed-Loop Check --- *)
IF (i_bFastDumpValveEDM_Feedback_Ch1 XOR i_bFastDumpValveEDM_Feedback_Ch2) THEN
    r_SafetyDiscrepancyTimer_DumpEDM := r_SafetyDiscrepancyTimer_DumpEDM + i_rCycleTimeDelta_Sec;
    IF r_SafetyDiscrepancyTimer_DumpEDM >= r_SafetyMaxDiscrepancyLimit THEN
        b_SafetyInterlockFaultLatched := TRUE;
    END_IF;
ELSE
    r_SafetyDiscrepancyTimer_DumpEDM := 0.0;
END_IF;

(* --- 1.6 Instantaneous Strip Break / Mill Cobble Trip Evaluation --- *)
IF i_bStripBreakFastDetectorTripped THEN
    b_FastAbortTrigger := TRUE;
END_IF;

(* --- 1.7 Hydraulic Pump Auxiliary Permissive Check --- *)
IF NOT i_bHydraulicPumpRunningAuxOK THEN
    b_FastAbortTrigger := TRUE;
END_IF;

(* --- 1.8 Safety Fault Reset Evaluation --- *)
IF i_bCmdReset THEN
    IF i_bMillEmergencyStopOperator AND i_bMillEmergencyStopOperator_Ch2 AND
       i_bSafetyLightCurtainEntry_Ch1 AND i_bSafetyLightCurtainEntry_Ch2 AND
       i_bSafetyLightCurtainExit_Ch1 AND i_bSafetyLightCurtainExit_Ch2 AND
       i_bRollChangeCarriageInSafePos_Ch1 AND i_bRollChangeCarriageInSafePos_Ch2 AND
       i_bHydraulicPumpRunningAuxOK AND (NOT i_bStripBreakFastDetectorTripped) THEN
        b_SafetyEStopLatched := FALSE;
        b_SafetyLightCurtainTripLatched := FALSE;
        b_SafetyInterlockFaultLatched := FALSE;
        b_FastAbortTrigger := FALSE;
    END_IF;
END_IF;

(* --- 1.9 Safety System Master Outputs & Safe Torque Off (STO) Activation --- *)
o_bSafetySystemHealthy := (NOT b_SafetyEStopLatched) AND
                          (NOT b_SafetyLightCurtainTripLatched) AND
                          (NOT b_SafetyInterlockFaultLatched) AND
                          (NOT b_FastAbortTrigger);

IF b_FastAbortTrigger OR (NOT o_bSafetySystemHealthy) THEN
    o_bFastEmergencyGapDumpActive := TRUE;
    o_bSafeTorqueOff_Stand1to5_Active := TRUE;
    r_FastDumpHoldoffTimer := r_FastDumpHoldoffTimer + i_rCycleTimeDelta_Sec;
ELSE
    o_bFastEmergencyGapDumpActive := FALSE;
    o_bSafeTorqueOff_Stand1to5_Active := FALSE;
    r_FastDumpHoldoffTimer := 0.0;
END_IF;

(* ============================================================================================== *)
(* PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION   *)
(* Evaluates 4 Triple Modular Redundant (TMR) sensor triads across critical process variables.    *)
(* Incorporates pairwise delta deviation checking, 50 ms discrepancy qualification timers,       *)
(* automated faulty channel isolation, bumpless degradation (3ch -> 2ch -> 1ch -> trip), and      *)
(* detailed bitfield diagnostic telemetric logging.                                               *)
(* ============================================================================================== *)

(* ---------------------------------------------------------------------------------------------- *)
(* 2.1 TMR SENSOR TRIAD 1: STAND 5 EXIT THICKNESS X-RAY GAUGES [um] *)
(* ---------------------------------------------------------------------------------------------- *)
r_TMR_Triad1_Sensors[1] := i_rExitThickness_XRay_Triad_A;
r_TMR_Triad1_Sensors[2] := i_rExitThickness_XRay_Triad_B;
r_TMR_Triad1_Sensors[3] := i_rExitThickness_XRay_Triad_C;

b_TMR_Triad1_Valids[1] := i_bExitThickness_XRay_Valid_A AND (r_TMR_Triad1_Sensors[1] >= 100.0) AND (r_TMR_Triad1_Sensors[1] <= 5000.0);
b_TMR_Triad1_Valids[2] := i_bExitThickness_XRay_Valid_B AND (r_TMR_Triad1_Sensors[2] >= 100.0) AND (r_TMR_Triad1_Sensors[2] <= 5000.0);
b_TMR_Triad1_Valids[3] := i_bExitThickness_XRay_Valid_C AND (r_TMR_Triad1_Sensors[3] >= 100.0) AND (r_TMR_Triad1_Sensors[3] <= 5000.0);

IF i_bCmdReset THEN
    b_TMR_Triad1_ChannelFault_A := FALSE;
    b_TMR_Triad1_ChannelFault_B := FALSE;
    b_TMR_Triad1_ChannelFault_C := FALSE;
    r_TMR_Triad1_DiscrepancyTimer_AB := 0.0;
    r_TMR_Triad1_DiscrepancyTimer_BC := 0.0;
    r_TMR_Triad1_DiscrepancyTimer_CA := 0.0;
END_IF;

IF r_TMR_Triad1_Sensors[1] >= r_TMR_Triad1_Sensors[2] THEN
    r_TMR_Triad1_DiscrepancyDelta_AB := r_TMR_Triad1_Sensors[1] - r_TMR_Triad1_Sensors[2];
ELSE
    r_TMR_Triad1_DiscrepancyDelta_AB := r_TMR_Triad1_Sensors[2] - r_TMR_Triad1_Sensors[1];
END_IF;

IF r_TMR_Triad1_Sensors[2] >= r_TMR_Triad1_Sensors[3] THEN
    r_TMR_Triad1_DiscrepancyDelta_BC := r_TMR_Triad1_Sensors[2] - r_TMR_Triad1_Sensors[3];
ELSE
    r_TMR_Triad1_DiscrepancyDelta_BC := r_TMR_Triad1_Sensors[3] - r_TMR_Triad1_Sensors[2];
END_IF;

IF r_TMR_Triad1_Sensors[3] >= r_TMR_Triad1_Sensors[1] THEN
    r_TMR_Triad1_DiscrepancyDelta_CA := r_TMR_Triad1_Sensors[3] - r_TMR_Triad1_Sensors[1];
ELSE
    r_TMR_Triad1_DiscrepancyDelta_CA := r_TMR_Triad1_Sensors[1] - r_TMR_Triad1_Sensors[3];
END_IF;

(* --- Pairwise Persistent Discrepancy Timers --- *)
IF (r_TMR_Triad1_DiscrepancyDelta_AB > r_TMR_Triad1_DiscrepancyLimits) AND b_TMR_Triad1_Valids[1] AND b_TMR_Triad1_Valids[2] THEN
    r_TMR_Triad1_DiscrepancyTimer_AB := r_TMR_Triad1_DiscrepancyTimer_AB + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad1_DiscrepancyTimer_AB := 0.0;
END_IF;

IF (r_TMR_Triad1_DiscrepancyDelta_BC > r_TMR_Triad1_DiscrepancyLimits) AND b_TMR_Triad1_Valids[2] AND b_TMR_Triad1_Valids[3] THEN
    r_TMR_Triad1_DiscrepancyTimer_BC := r_TMR_Triad1_DiscrepancyTimer_BC + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad1_DiscrepancyTimer_BC := 0.0;
END_IF;

IF (r_TMR_Triad1_DiscrepancyDelta_CA > r_TMR_Triad1_DiscrepancyLimits) AND b_TMR_Triad1_Valids[3] AND b_TMR_Triad1_Valids[1] THEN
    r_TMR_Triad1_DiscrepancyTimer_CA := r_TMR_Triad1_DiscrepancyTimer_CA + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad1_DiscrepancyTimer_CA := 0.0;
END_IF;

(* --- Discrepancy Channel Isolation Logic --- *)
IF (r_TMR_Triad1_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad1_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad1_ChannelFault_A := TRUE; (* Channel A deviated from both B and C *)
END_IF;

IF (r_TMR_Triad1_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad1_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad1_ChannelFault_B := TRUE; (* Channel B deviated from both A and C *)
END_IF;

IF (r_TMR_Triad1_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad1_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad1_ChannelFault_C := TRUE; (* Channel C deviated from both B and A *)
END_IF;

(* --- Determine Active Voting Mode --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad1_Valids[1] AND (NOT b_TMR_Triad1_ChannelFault_A) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad1_Valids[2] AND (NOT b_TMR_Triad1_ChannelFault_B) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad1_Valids[3] AND (NOT b_TMR_Triad1_ChannelFault_C) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
di_TMR_Triad1_VotingMode := di_LoopIndex_i;

(* --- Multi-Tier Voting Synthesis Execution --- *)
CASE di_TMR_Triad1_VotingMode OF
    3: (* 2oo3 Median Voting (All 3 Channels Healthy) *)
        IF (r_TMR_Triad1_Sensors[1] >= r_TMR_Triad1_Sensors[2] AND r_TMR_Triad1_Sensors[1] <= r_TMR_Triad1_Sensors[3]) OR
           (r_TMR_Triad1_Sensors[1] >= r_TMR_Triad1_Sensors[3] AND r_TMR_Triad1_Sensors[1] <= r_TMR_Triad1_Sensors[2]) THEN
            r_UtilityTempReal1 := r_TMR_Triad1_Sensors[1];
        ELSIF (r_TMR_Triad1_Sensors[2] >= r_TMR_Triad1_Sensors[1] AND r_TMR_Triad1_Sensors[2] <= r_TMR_Triad1_Sensors[3]) OR
              (r_TMR_Triad1_Sensors[2] >= r_TMR_Triad1_Sensors[3] AND r_TMR_Triad1_Sensors[2] <= r_TMR_Triad1_Sensors[1]) THEN
            r_UtilityTempReal1 := r_TMR_Triad1_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad1_Sensors[3];
        END_IF;

    2: (* 1oo2 Degraded Average Voting (Two Channels Healthy) *)
        IF b_TMR_Triad1_Valids[1] AND (NOT b_TMR_Triad1_ChannelFault_A) AND
           b_TMR_Triad1_Valids[2] AND (NOT b_TMR_Triad1_ChannelFault_B) THEN
            r_UtilityTempReal1 := (r_TMR_Triad1_Sensors[1] + r_TMR_Triad1_Sensors[2]) * 0.5;
        ELSIF b_TMR_Triad1_Valids[2] AND (NOT b_TMR_Triad1_ChannelFault_B) AND
              b_TMR_Triad1_Valids[3] AND (NOT b_TMR_Triad1_ChannelFault_C) THEN
            r_UtilityTempReal1 := (r_TMR_Triad1_Sensors[2] + r_TMR_Triad1_Sensors[3]) * 0.5;
        ELSE
            r_UtilityTempReal1 := (r_TMR_Triad1_Sensors[1] + r_TMR_Triad1_Sensors[3]) * 0.5;
        END_IF;

    1: (* 1oo1 Highly Degraded Fallback Mode (Single Channel Remaining) *)
        IF b_TMR_Triad1_Valids[1] AND (NOT b_TMR_Triad1_ChannelFault_A) THEN
            r_UtilityTempReal1 := r_TMR_Triad1_Sensors[1];
        ELSIF b_TMR_Triad1_Valids[2] AND (NOT b_TMR_Triad1_ChannelFault_B) THEN
            r_UtilityTempReal1 := r_TMR_Triad1_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad1_Sensors[3];
        END_IF;

    ELSE (* 0: Tripped Mode - All Channels Failed or Discrepant *)
        r_UtilityTempReal1 := r_TMR_Triad1_VotedOutput; (* Hold last valid reading *)
        IF idx = 1 OR idx = 4 THEN
            b_FastAbortTrigger := TRUE; (* Critical loss of AGC sensor initiates trip *)
        END_IF;
END_CASE;

(* --- Bumpless Dynamic Transition Slew Filter --- *)
r_UtilityTempReal2 := 25.0 * i_rCycleTimeDelta_Sec;
IF (r_UtilityTempReal1 - r_TMR_Triad1_VotedOutput) > r_UtilityTempReal2 THEN
    r_TMR_Triad1_VotedOutput := r_TMR_Triad1_VotedOutput + r_UtilityTempReal2;
ELSIF (r_TMR_Triad1_VotedOutput - r_UtilityTempReal1) > r_UtilityTempReal2 THEN
    r_TMR_Triad1_VotedOutput := r_TMR_Triad1_VotedOutput - r_UtilityTempReal2;
ELSE
    r_TMR_Triad1_VotedOutput := r_UtilityTempReal1;
END_IF;

o_rExitThickness_Voted := r_TMR_Triad1_VotedOutput;

(* ---------------------------------------------------------------------------------------------- *)
(* 2.2 TMR SENSOR TRIAD 2: STAND 1 ROLL SEPARATING FORCE LOAD CELLS [kN] *)
(* ---------------------------------------------------------------------------------------------- *)
r_TMR_Triad2_Sensors[1] := i_rStand1_RollForce_Triad_A;
r_TMR_Triad2_Sensors[2] := i_rStand1_RollForce_Triad_B;
r_TMR_Triad2_Sensors[3] := i_rStand1_RollForce_Triad_C;

b_TMR_Triad2_Valids[1] := i_bStand1_RollForce_Valid_A AND (r_TMR_Triad2_Sensors[1] >= 500.0) AND (r_TMR_Triad2_Sensors[1] <= 35000.0);
b_TMR_Triad2_Valids[2] := i_bStand1_RollForce_Valid_B AND (r_TMR_Triad2_Sensors[2] >= 500.0) AND (r_TMR_Triad2_Sensors[2] <= 35000.0);
b_TMR_Triad2_Valids[3] := i_bStand1_RollForce_Valid_C AND (r_TMR_Triad2_Sensors[3] >= 500.0) AND (r_TMR_Triad2_Sensors[3] <= 35000.0);

IF i_bCmdReset THEN
    b_TMR_Triad2_ChannelFault_A := FALSE;
    b_TMR_Triad2_ChannelFault_B := FALSE;
    b_TMR_Triad2_ChannelFault_C := FALSE;
    r_TMR_Triad2_DiscrepancyTimer_AB := 0.0;
    r_TMR_Triad2_DiscrepancyTimer_BC := 0.0;
    r_TMR_Triad2_DiscrepancyTimer_CA := 0.0;
END_IF;

IF r_TMR_Triad2_Sensors[1] >= r_TMR_Triad2_Sensors[2] THEN
    r_TMR_Triad2_DiscrepancyDelta_AB := r_TMR_Triad2_Sensors[1] - r_TMR_Triad2_Sensors[2];
ELSE
    r_TMR_Triad2_DiscrepancyDelta_AB := r_TMR_Triad2_Sensors[2] - r_TMR_Triad2_Sensors[1];
END_IF;

IF r_TMR_Triad2_Sensors[2] >= r_TMR_Triad2_Sensors[3] THEN
    r_TMR_Triad2_DiscrepancyDelta_BC := r_TMR_Triad2_Sensors[2] - r_TMR_Triad2_Sensors[3];
ELSE
    r_TMR_Triad2_DiscrepancyDelta_BC := r_TMR_Triad2_Sensors[3] - r_TMR_Triad2_Sensors[2];
END_IF;

IF r_TMR_Triad2_Sensors[3] >= r_TMR_Triad2_Sensors[1] THEN
    r_TMR_Triad2_DiscrepancyDelta_CA := r_TMR_Triad2_Sensors[3] - r_TMR_Triad2_Sensors[1];
ELSE
    r_TMR_Triad2_DiscrepancyDelta_CA := r_TMR_Triad2_Sensors[1] - r_TMR_Triad2_Sensors[3];
END_IF;

(* --- Pairwise Persistent Discrepancy Timers --- *)
IF (r_TMR_Triad2_DiscrepancyDelta_AB > r_TMR_Triad2_DiscrepancyLimits) AND b_TMR_Triad2_Valids[1] AND b_TMR_Triad2_Valids[2] THEN
    r_TMR_Triad2_DiscrepancyTimer_AB := r_TMR_Triad2_DiscrepancyTimer_AB + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad2_DiscrepancyTimer_AB := 0.0;
END_IF;

IF (r_TMR_Triad2_DiscrepancyDelta_BC > r_TMR_Triad2_DiscrepancyLimits) AND b_TMR_Triad2_Valids[2] AND b_TMR_Triad2_Valids[3] THEN
    r_TMR_Triad2_DiscrepancyTimer_BC := r_TMR_Triad2_DiscrepancyTimer_BC + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad2_DiscrepancyTimer_BC := 0.0;
END_IF;

IF (r_TMR_Triad2_DiscrepancyDelta_CA > r_TMR_Triad2_DiscrepancyLimits) AND b_TMR_Triad2_Valids[3] AND b_TMR_Triad2_Valids[1] THEN
    r_TMR_Triad2_DiscrepancyTimer_CA := r_TMR_Triad2_DiscrepancyTimer_CA + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad2_DiscrepancyTimer_CA := 0.0;
END_IF;

(* --- Discrepancy Channel Isolation Logic --- *)
IF (r_TMR_Triad2_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad2_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad2_ChannelFault_A := TRUE; (* Channel A deviated from both B and C *)
END_IF;

IF (r_TMR_Triad2_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad2_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad2_ChannelFault_B := TRUE; (* Channel B deviated from both A and C *)
END_IF;

IF (r_TMR_Triad2_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad2_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad2_ChannelFault_C := TRUE; (* Channel C deviated from both B and A *)
END_IF;

(* --- Determine Active Voting Mode --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad2_Valids[1] AND (NOT b_TMR_Triad2_ChannelFault_A) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad2_Valids[2] AND (NOT b_TMR_Triad2_ChannelFault_B) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad2_Valids[3] AND (NOT b_TMR_Triad2_ChannelFault_C) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
di_TMR_Triad2_VotingMode := di_LoopIndex_i;

(* --- Multi-Tier Voting Synthesis Execution --- *)
CASE di_TMR_Triad2_VotingMode OF
    3: (* 2oo3 Median Voting (All 3 Channels Healthy) *)
        IF (r_TMR_Triad2_Sensors[1] >= r_TMR_Triad2_Sensors[2] AND r_TMR_Triad2_Sensors[1] <= r_TMR_Triad2_Sensors[3]) OR
           (r_TMR_Triad2_Sensors[1] >= r_TMR_Triad2_Sensors[3] AND r_TMR_Triad2_Sensors[1] <= r_TMR_Triad2_Sensors[2]) THEN
            r_UtilityTempReal1 := r_TMR_Triad2_Sensors[1];
        ELSIF (r_TMR_Triad2_Sensors[2] >= r_TMR_Triad2_Sensors[1] AND r_TMR_Triad2_Sensors[2] <= r_TMR_Triad2_Sensors[3]) OR
              (r_TMR_Triad2_Sensors[2] >= r_TMR_Triad2_Sensors[3] AND r_TMR_Triad2_Sensors[2] <= r_TMR_Triad2_Sensors[1]) THEN
            r_UtilityTempReal1 := r_TMR_Triad2_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad2_Sensors[3];
        END_IF;

    2: (* 1oo2 Degraded Average Voting (Two Channels Healthy) *)
        IF b_TMR_Triad2_Valids[1] AND (NOT b_TMR_Triad2_ChannelFault_A) AND
           b_TMR_Triad2_Valids[2] AND (NOT b_TMR_Triad2_ChannelFault_B) THEN
            r_UtilityTempReal1 := (r_TMR_Triad2_Sensors[1] + r_TMR_Triad2_Sensors[2]) * 0.5;
        ELSIF b_TMR_Triad2_Valids[2] AND (NOT b_TMR_Triad2_ChannelFault_B) AND
              b_TMR_Triad2_Valids[3] AND (NOT b_TMR_Triad2_ChannelFault_C) THEN
            r_UtilityTempReal1 := (r_TMR_Triad2_Sensors[2] + r_TMR_Triad2_Sensors[3]) * 0.5;
        ELSE
            r_UtilityTempReal1 := (r_TMR_Triad2_Sensors[1] + r_TMR_Triad2_Sensors[3]) * 0.5;
        END_IF;

    1: (* 1oo1 Highly Degraded Fallback Mode (Single Channel Remaining) *)
        IF b_TMR_Triad2_Valids[1] AND (NOT b_TMR_Triad2_ChannelFault_A) THEN
            r_UtilityTempReal1 := r_TMR_Triad2_Sensors[1];
        ELSIF b_TMR_Triad2_Valids[2] AND (NOT b_TMR_Triad2_ChannelFault_B) THEN
            r_UtilityTempReal1 := r_TMR_Triad2_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad2_Sensors[3];
        END_IF;

    ELSE (* 0: Tripped Mode - All Channels Failed or Discrepant *)
        r_UtilityTempReal1 := r_TMR_Triad2_VotedOutput; (* Hold last valid reading *)
        IF idx = 1 OR idx = 4 THEN
            b_FastAbortTrigger := TRUE; (* Critical loss of AGC sensor initiates trip *)
        END_IF;
END_CASE;

(* --- Bumpless Dynamic Transition Slew Filter --- *)
r_UtilityTempReal2 := 500.0 * i_rCycleTimeDelta_Sec;
IF (r_UtilityTempReal1 - r_TMR_Triad2_VotedOutput) > r_UtilityTempReal2 THEN
    r_TMR_Triad2_VotedOutput := r_TMR_Triad2_VotedOutput + r_UtilityTempReal2;
ELSIF (r_TMR_Triad2_VotedOutput - r_UtilityTempReal1) > r_UtilityTempReal2 THEN
    r_TMR_Triad2_VotedOutput := r_TMR_Triad2_VotedOutput - r_UtilityTempReal2;
ELSE
    r_TMR_Triad2_VotedOutput := r_UtilityTempReal1;
END_IF;

o_rStand1_RollForce_Voted := r_TMR_Triad2_VotedOutput;

(* ---------------------------------------------------------------------------------------------- *)
(* 2.3 TMR SENSOR TRIAD 3: STAND 4-5 INTER-STAND STRIP TENSION LOAD CELLS [kN] *)
(* ---------------------------------------------------------------------------------------------- *)
r_TMR_Triad3_Sensors[1] := i_rTension_S4S5_Triad_A;
r_TMR_Triad3_Sensors[2] := i_rTension_S4S5_Triad_B;
r_TMR_Triad3_Sensors[3] := i_rTension_S4S5_Triad_C;

b_TMR_Triad3_Valids[1] := i_bTension_S4S5_Valid_A AND (r_TMR_Triad3_Sensors[1] >= 10.0) AND (r_TMR_Triad3_Sensors[1] <= 450.0);
b_TMR_Triad3_Valids[2] := i_bTension_S4S5_Valid_B AND (r_TMR_Triad3_Sensors[2] >= 10.0) AND (r_TMR_Triad3_Sensors[2] <= 450.0);
b_TMR_Triad3_Valids[3] := i_bTension_S4S5_Valid_C AND (r_TMR_Triad3_Sensors[3] >= 10.0) AND (r_TMR_Triad3_Sensors[3] <= 450.0);

IF i_bCmdReset THEN
    b_TMR_Triad3_ChannelFault_A := FALSE;
    b_TMR_Triad3_ChannelFault_B := FALSE;
    b_TMR_Triad3_ChannelFault_C := FALSE;
    r_TMR_Triad3_DiscrepancyTimer_AB := 0.0;
    r_TMR_Triad3_DiscrepancyTimer_BC := 0.0;
    r_TMR_Triad3_DiscrepancyTimer_CA := 0.0;
END_IF;

IF r_TMR_Triad3_Sensors[1] >= r_TMR_Triad3_Sensors[2] THEN
    r_TMR_Triad3_DiscrepancyDelta_AB := r_TMR_Triad3_Sensors[1] - r_TMR_Triad3_Sensors[2];
ELSE
    r_TMR_Triad3_DiscrepancyDelta_AB := r_TMR_Triad3_Sensors[2] - r_TMR_Triad3_Sensors[1];
END_IF;

IF r_TMR_Triad3_Sensors[2] >= r_TMR_Triad3_Sensors[3] THEN
    r_TMR_Triad3_DiscrepancyDelta_BC := r_TMR_Triad3_Sensors[2] - r_TMR_Triad3_Sensors[3];
ELSE
    r_TMR_Triad3_DiscrepancyDelta_BC := r_TMR_Triad3_Sensors[3] - r_TMR_Triad3_Sensors[2];
END_IF;

IF r_TMR_Triad3_Sensors[3] >= r_TMR_Triad3_Sensors[1] THEN
    r_TMR_Triad3_DiscrepancyDelta_CA := r_TMR_Triad3_Sensors[3] - r_TMR_Triad3_Sensors[1];
ELSE
    r_TMR_Triad3_DiscrepancyDelta_CA := r_TMR_Triad3_Sensors[1] - r_TMR_Triad3_Sensors[3];
END_IF;

(* --- Pairwise Persistent Discrepancy Timers --- *)
IF (r_TMR_Triad3_DiscrepancyDelta_AB > r_TMR_Triad3_DiscrepancyLimits) AND b_TMR_Triad3_Valids[1] AND b_TMR_Triad3_Valids[2] THEN
    r_TMR_Triad3_DiscrepancyTimer_AB := r_TMR_Triad3_DiscrepancyTimer_AB + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad3_DiscrepancyTimer_AB := 0.0;
END_IF;

IF (r_TMR_Triad3_DiscrepancyDelta_BC > r_TMR_Triad3_DiscrepancyLimits) AND b_TMR_Triad3_Valids[2] AND b_TMR_Triad3_Valids[3] THEN
    r_TMR_Triad3_DiscrepancyTimer_BC := r_TMR_Triad3_DiscrepancyTimer_BC + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad3_DiscrepancyTimer_BC := 0.0;
END_IF;

IF (r_TMR_Triad3_DiscrepancyDelta_CA > r_TMR_Triad3_DiscrepancyLimits) AND b_TMR_Triad3_Valids[3] AND b_TMR_Triad3_Valids[1] THEN
    r_TMR_Triad3_DiscrepancyTimer_CA := r_TMR_Triad3_DiscrepancyTimer_CA + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad3_DiscrepancyTimer_CA := 0.0;
END_IF;

(* --- Discrepancy Channel Isolation Logic --- *)
IF (r_TMR_Triad3_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad3_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad3_ChannelFault_A := TRUE; (* Channel A deviated from both B and C *)
END_IF;

IF (r_TMR_Triad3_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad3_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad3_ChannelFault_B := TRUE; (* Channel B deviated from both A and C *)
END_IF;

IF (r_TMR_Triad3_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad3_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad3_ChannelFault_C := TRUE; (* Channel C deviated from both B and A *)
END_IF;

(* --- Determine Active Voting Mode --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad3_Valids[1] AND (NOT b_TMR_Triad3_ChannelFault_A) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad3_Valids[2] AND (NOT b_TMR_Triad3_ChannelFault_B) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad3_Valids[3] AND (NOT b_TMR_Triad3_ChannelFault_C) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
di_TMR_Triad3_VotingMode := di_LoopIndex_i;

(* --- Multi-Tier Voting Synthesis Execution --- *)
CASE di_TMR_Triad3_VotingMode OF
    3: (* 2oo3 Median Voting (All 3 Channels Healthy) *)
        IF (r_TMR_Triad3_Sensors[1] >= r_TMR_Triad3_Sensors[2] AND r_TMR_Triad3_Sensors[1] <= r_TMR_Triad3_Sensors[3]) OR
           (r_TMR_Triad3_Sensors[1] >= r_TMR_Triad3_Sensors[3] AND r_TMR_Triad3_Sensors[1] <= r_TMR_Triad3_Sensors[2]) THEN
            r_UtilityTempReal1 := r_TMR_Triad3_Sensors[1];
        ELSIF (r_TMR_Triad3_Sensors[2] >= r_TMR_Triad3_Sensors[1] AND r_TMR_Triad3_Sensors[2] <= r_TMR_Triad3_Sensors[3]) OR
              (r_TMR_Triad3_Sensors[2] >= r_TMR_Triad3_Sensors[3] AND r_TMR_Triad3_Sensors[2] <= r_TMR_Triad3_Sensors[1]) THEN
            r_UtilityTempReal1 := r_TMR_Triad3_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad3_Sensors[3];
        END_IF;

    2: (* 1oo2 Degraded Average Voting (Two Channels Healthy) *)
        IF b_TMR_Triad3_Valids[1] AND (NOT b_TMR_Triad3_ChannelFault_A) AND
           b_TMR_Triad3_Valids[2] AND (NOT b_TMR_Triad3_ChannelFault_B) THEN
            r_UtilityTempReal1 := (r_TMR_Triad3_Sensors[1] + r_TMR_Triad3_Sensors[2]) * 0.5;
        ELSIF b_TMR_Triad3_Valids[2] AND (NOT b_TMR_Triad3_ChannelFault_B) AND
              b_TMR_Triad3_Valids[3] AND (NOT b_TMR_Triad3_ChannelFault_C) THEN
            r_UtilityTempReal1 := (r_TMR_Triad3_Sensors[2] + r_TMR_Triad3_Sensors[3]) * 0.5;
        ELSE
            r_UtilityTempReal1 := (r_TMR_Triad3_Sensors[1] + r_TMR_Triad3_Sensors[3]) * 0.5;
        END_IF;

    1: (* 1oo1 Highly Degraded Fallback Mode (Single Channel Remaining) *)
        IF b_TMR_Triad3_Valids[1] AND (NOT b_TMR_Triad3_ChannelFault_A) THEN
            r_UtilityTempReal1 := r_TMR_Triad3_Sensors[1];
        ELSIF b_TMR_Triad3_Valids[2] AND (NOT b_TMR_Triad3_ChannelFault_B) THEN
            r_UtilityTempReal1 := r_TMR_Triad3_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad3_Sensors[3];
        END_IF;

    ELSE (* 0: Tripped Mode - All Channels Failed or Discrepant *)
        r_UtilityTempReal1 := r_TMR_Triad3_VotedOutput; (* Hold last valid reading *)
        IF idx = 1 OR idx = 4 THEN
            b_FastAbortTrigger := TRUE; (* Critical loss of AGC sensor initiates trip *)
        END_IF;
END_CASE;

(* --- Bumpless Dynamic Transition Slew Filter --- *)
r_UtilityTempReal2 := 15.0 * i_rCycleTimeDelta_Sec;
IF (r_UtilityTempReal1 - r_TMR_Triad3_VotedOutput) > r_UtilityTempReal2 THEN
    r_TMR_Triad3_VotedOutput := r_TMR_Triad3_VotedOutput + r_UtilityTempReal2;
ELSIF (r_TMR_Triad3_VotedOutput - r_UtilityTempReal1) > r_UtilityTempReal2 THEN
    r_TMR_Triad3_VotedOutput := r_TMR_Triad3_VotedOutput - r_UtilityTempReal2;
ELSE
    r_TMR_Triad3_VotedOutput := r_UtilityTempReal1;
END_IF;

o_rTension_S4S5_Voted := r_TMR_Triad3_VotedOutput;

(* ---------------------------------------------------------------------------------------------- *)
(* 2.4 TMR SENSOR TRIAD 4: HYDRAULIC HAGC HIGH-PRESSURE SUPPLY TRANSDUCERS [bar] *)
(* ---------------------------------------------------------------------------------------------- *)
r_TMR_Triad4_Sensors[1] := i_rHydraulicPressure_Triad_A;
r_TMR_Triad4_Sensors[2] := i_rHydraulicPressure_Triad_B;
r_TMR_Triad4_Sensors[3] := i_rHydraulicPressure_Triad_C;

b_TMR_Triad4_Valids[1] := i_bHydraulicPressure_Valid_A AND (r_TMR_Triad4_Sensors[1] >= 50.0) AND (r_TMR_Triad4_Sensors[1] <= 350.0);
b_TMR_Triad4_Valids[2] := i_bHydraulicPressure_Valid_B AND (r_TMR_Triad4_Sensors[2] >= 50.0) AND (r_TMR_Triad4_Sensors[2] <= 350.0);
b_TMR_Triad4_Valids[3] := i_bHydraulicPressure_Valid_C AND (r_TMR_Triad4_Sensors[3] >= 50.0) AND (r_TMR_Triad4_Sensors[3] <= 350.0);

IF i_bCmdReset THEN
    b_TMR_Triad4_ChannelFault_A := FALSE;
    b_TMR_Triad4_ChannelFault_B := FALSE;
    b_TMR_Triad4_ChannelFault_C := FALSE;
    r_TMR_Triad4_DiscrepancyTimer_AB := 0.0;
    r_TMR_Triad4_DiscrepancyTimer_BC := 0.0;
    r_TMR_Triad4_DiscrepancyTimer_CA := 0.0;
END_IF;

IF r_TMR_Triad4_Sensors[1] >= r_TMR_Triad4_Sensors[2] THEN
    r_TMR_Triad4_DiscrepancyDelta_AB := r_TMR_Triad4_Sensors[1] - r_TMR_Triad4_Sensors[2];
ELSE
    r_TMR_Triad4_DiscrepancyDelta_AB := r_TMR_Triad4_Sensors[2] - r_TMR_Triad4_Sensors[1];
END_IF;

IF r_TMR_Triad4_Sensors[2] >= r_TMR_Triad4_Sensors[3] THEN
    r_TMR_Triad4_DiscrepancyDelta_BC := r_TMR_Triad4_Sensors[2] - r_TMR_Triad4_Sensors[3];
ELSE
    r_TMR_Triad4_DiscrepancyDelta_BC := r_TMR_Triad4_Sensors[3] - r_TMR_Triad4_Sensors[2];
END_IF;

IF r_TMR_Triad4_Sensors[3] >= r_TMR_Triad4_Sensors[1] THEN
    r_TMR_Triad4_DiscrepancyDelta_CA := r_TMR_Triad4_Sensors[3] - r_TMR_Triad4_Sensors[1];
ELSE
    r_TMR_Triad4_DiscrepancyDelta_CA := r_TMR_Triad4_Sensors[1] - r_TMR_Triad4_Sensors[3];
END_IF;

(* --- Pairwise Persistent Discrepancy Timers --- *)
IF (r_TMR_Triad4_DiscrepancyDelta_AB > r_TMR_Triad4_DiscrepancyLimits) AND b_TMR_Triad4_Valids[1] AND b_TMR_Triad4_Valids[2] THEN
    r_TMR_Triad4_DiscrepancyTimer_AB := r_TMR_Triad4_DiscrepancyTimer_AB + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad4_DiscrepancyTimer_AB := 0.0;
END_IF;

IF (r_TMR_Triad4_DiscrepancyDelta_BC > r_TMR_Triad4_DiscrepancyLimits) AND b_TMR_Triad4_Valids[2] AND b_TMR_Triad4_Valids[3] THEN
    r_TMR_Triad4_DiscrepancyTimer_BC := r_TMR_Triad4_DiscrepancyTimer_BC + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad4_DiscrepancyTimer_BC := 0.0;
END_IF;

IF (r_TMR_Triad4_DiscrepancyDelta_CA > r_TMR_Triad4_DiscrepancyLimits) AND b_TMR_Triad4_Valids[3] AND b_TMR_Triad4_Valids[1] THEN
    r_TMR_Triad4_DiscrepancyTimer_CA := r_TMR_Triad4_DiscrepancyTimer_CA + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad4_DiscrepancyTimer_CA := 0.0;
END_IF;

(* --- Discrepancy Channel Isolation Logic --- *)
IF (r_TMR_Triad4_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad4_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad4_ChannelFault_A := TRUE; (* Channel A deviated from both B and C *)
END_IF;

IF (r_TMR_Triad4_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad4_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad4_ChannelFault_B := TRUE; (* Channel B deviated from both A and C *)
END_IF;

IF (r_TMR_Triad4_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad4_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad4_ChannelFault_C := TRUE; (* Channel C deviated from both B and A *)
END_IF;

(* --- Determine Active Voting Mode --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad4_Valids[1] AND (NOT b_TMR_Triad4_ChannelFault_A) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad4_Valids[2] AND (NOT b_TMR_Triad4_ChannelFault_B) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad4_Valids[3] AND (NOT b_TMR_Triad4_ChannelFault_C) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
di_TMR_Triad4_VotingMode := di_LoopIndex_i;

(* --- Multi-Tier Voting Synthesis Execution --- *)
CASE di_TMR_Triad4_VotingMode OF
    3: (* 2oo3 Median Voting (All 3 Channels Healthy) *)
        IF (r_TMR_Triad4_Sensors[1] >= r_TMR_Triad4_Sensors[2] AND r_TMR_Triad4_Sensors[1] <= r_TMR_Triad4_Sensors[3]) OR
           (r_TMR_Triad4_Sensors[1] >= r_TMR_Triad4_Sensors[3] AND r_TMR_Triad4_Sensors[1] <= r_TMR_Triad4_Sensors[2]) THEN
            r_UtilityTempReal1 := r_TMR_Triad4_Sensors[1];
        ELSIF (r_TMR_Triad4_Sensors[2] >= r_TMR_Triad4_Sensors[1] AND r_TMR_Triad4_Sensors[2] <= r_TMR_Triad4_Sensors[3]) OR
              (r_TMR_Triad4_Sensors[2] >= r_TMR_Triad4_Sensors[3] AND r_TMR_Triad4_Sensors[2] <= r_TMR_Triad4_Sensors[1]) THEN
            r_UtilityTempReal1 := r_TMR_Triad4_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad4_Sensors[3];
        END_IF;

    2: (* 1oo2 Degraded Average Voting (Two Channels Healthy) *)
        IF b_TMR_Triad4_Valids[1] AND (NOT b_TMR_Triad4_ChannelFault_A) AND
           b_TMR_Triad4_Valids[2] AND (NOT b_TMR_Triad4_ChannelFault_B) THEN
            r_UtilityTempReal1 := (r_TMR_Triad4_Sensors[1] + r_TMR_Triad4_Sensors[2]) * 0.5;
        ELSIF b_TMR_Triad4_Valids[2] AND (NOT b_TMR_Triad4_ChannelFault_B) AND
              b_TMR_Triad4_Valids[3] AND (NOT b_TMR_Triad4_ChannelFault_C) THEN
            r_UtilityTempReal1 := (r_TMR_Triad4_Sensors[2] + r_TMR_Triad4_Sensors[3]) * 0.5;
        ELSE
            r_UtilityTempReal1 := (r_TMR_Triad4_Sensors[1] + r_TMR_Triad4_Sensors[3]) * 0.5;
        END_IF;

    1: (* 1oo1 Highly Degraded Fallback Mode (Single Channel Remaining) *)
        IF b_TMR_Triad4_Valids[1] AND (NOT b_TMR_Triad4_ChannelFault_A) THEN
            r_UtilityTempReal1 := r_TMR_Triad4_Sensors[1];
        ELSIF b_TMR_Triad4_Valids[2] AND (NOT b_TMR_Triad4_ChannelFault_B) THEN
            r_UtilityTempReal1 := r_TMR_Triad4_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad4_Sensors[3];
        END_IF;

    ELSE (* 0: Tripped Mode - All Channels Failed or Discrepant *)
        r_UtilityTempReal1 := r_TMR_Triad4_VotedOutput; (* Hold last valid reading *)
        IF idx = 1 OR idx = 4 THEN
            b_FastAbortTrigger := TRUE; (* Critical loss of AGC sensor initiates trip *)
        END_IF;
END_CASE;

(* --- Bumpless Dynamic Transition Slew Filter --- *)
r_UtilityTempReal2 := 20.0 * i_rCycleTimeDelta_Sec;
IF (r_UtilityTempReal1 - r_TMR_Triad4_VotedOutput) > r_UtilityTempReal2 THEN
    r_TMR_Triad4_VotedOutput := r_TMR_Triad4_VotedOutput + r_UtilityTempReal2;
ELSIF (r_TMR_Triad4_VotedOutput - r_UtilityTempReal1) > r_UtilityTempReal2 THEN
    r_TMR_Triad4_VotedOutput := r_TMR_Triad4_VotedOutput - r_UtilityTempReal2;
ELSE
    r_TMR_Triad4_VotedOutput := r_UtilityTempReal1;
END_IF;

o_rHydraulicPressure_Voted := r_TMR_Triad4_VotedOutput;

(* ============================================================================================== *)
(* PHASE 3: SENSOR CONDITIONING, ROLL ECCENTRICITY PUCK FILTER & BISRA MILL SPRING MODEL         *)
(* Computes elastic mill stretch, hydrodynamic oil film variation, roll wear indentation,        *)
(* roll eccentricity notch cancellation, and mass-flow strip thickness for Stands 1 to 5.        *)
(* ============================================================================================== *)

(* --- 3.1 First-Order Digital Lag Filtering on Raw Mill Feedbacks --- *)
(* Time constant tau = 0.008 s (8.0 ms cutoff filter) *)
r_UtilityTempReal1 := i_rCycleTimeDelta_Sec / (0.008 + i_rCycleTimeDelta_Sec);

(* ---------------------------------------------------------------------------------------------- *)
(* 3.2.1 STAND 1 BISRA GAUGEMETER, OIL FILM & ROLL ECCENTRICITY COMPENSATION                 *)
(* ---------------------------------------------------------------------------------------------- *)
r_UtilityTempReal2 := o_rStand1_RollForce_Voted; (* Use 2oo3 TMR voted force for Stand 1 [kN] *)
r_UtilityTempReal3 := 0.5 * (i_rStand1_HAGC_Pos_DS + i_rStand1_HAGC_Pos_OS); (* Average gap position [um] *)

(* Stand 1 Housing Stretch Deflection *)
r_MillHousingStretch_DeltaM[1] := (r_UtilityTempReal2 - r_RollForceZeroReference_F0[1]) / r_MillStiffnessModulus_M[1] * 1000.0;

(* Stand 1 Backup Roll Hydrodynamic Journal Oil Film Compensation *)
r_UtilityTempReal4 := i_rStand1_DriveSpeed_RPM * 3.14159 * 0.425; (* Linear surface speed [m/min] *)
r_OilFilmSpeedCompensation[1] := (r_OilFilmCoeff_K1[1] * r_UtilityTempReal4) + (r_OilFilmCoeff_K2[1] * r_UtilityTempReal4 * r_UtilityTempReal4);

(* Stand 1 Cumulative Roll Wear Tracking *)
IF i_rStand1_DriveSpeed_RPM > 5.0 THEN
    (* Instantaneous tonnage rate: rho(7.85 t/m3) * width [m] * thickness [m] * speed [m/min] * dt [min] *)
    r_CumulativeRolledTonnage[1] := r_CumulativeRolledTonnage[1] + 
        (0.00785 * (i_rTargetStripWidth * 0.001) * (i_rTargetExitThickness * 0.000001) * r_UtilityTempReal4 * (i_rCycleTimeDelta_Sec / 60.0));
    r_RollWearCumulative_DeltaW[1] := r_CumulativeRolledTonnage[1] * r_RollWearRateFactor[1];
END_IF;

(* Stand 1 Roll Eccentricity 2nd-Order Bandstop Puck Filter *)
(* Eliminates backup roll rotational fundamental runout from imprinted gauge error *)
r_EccentricityHarmonicNotchFreq[1] := r_UtilityTempReal4 / (3.14159 * 1.420 * 60.0); (* BUR freq ~3-6 Hz [Hz] *)
IF r_EccentricityHarmonicNotchFreq[1] < 0.5 THEN
    r_EccentricityHarmonicNotchFreq[1] := 0.5;
END_IF;
(* Discrete 2nd-order state-variable notch filter update *)
r_EccentricityFilter_State1[1] := r_EccentricityFilter_State1[1] + 
    (r_EccentricityFilter_State2[1] * 6.28318 * r_EccentricityHarmonicNotchFreq[1] * i_rCycleTimeDelta_Sec);
r_EccentricityFilter_State2[1] := r_EccentricityFilter_State2[1] + 
    ((r_UtilityTempReal2 - r_EccentricityFilter_State1[1] - (0.707 * r_EccentricityFilter_State2[1])) * 6.28318 * r_EccentricityHarmonicNotchFreq[1] * i_rCycleTimeDelta_Sec);
r_EccentricityCompSignal[1] := (r_UtilityTempReal2 - r_EccentricityFilter_State1[1]) * (1000.0 / r_MillStiffnessModulus_M[1]) * 0.45;

(* Stand 1 Final BISRA Gaugemeter Equation Evaluation *)
r_BISRA_EstimatedThickness_H[1] := r_UtilityTempReal3 + 
                                   r_MillHousingStretch_DeltaM[1] + 
                                   r_RollThermalExpansion_DeltaTh[1] + 
                                   r_RollWearCumulative_DeltaW[1] - 
                                   r_OilFilmSpeedCompensation[1] - 
                                   r_EccentricityCompSignal[1];

(* Stand 1 Bland & Ford Forward Slip & Mass-Flow Conservation Estimation *)
r_BlandFordFrictionCoeff[1] := 0.038 - (0.000008 * r_UtilityTempReal4) + (0.00025 * (60.0 - i_rEmulsionTemperature));
IF r_BlandFordFrictionCoeff[1] < 0.022 THEN
    r_BlandFordFrictionCoeff[1] := 0.022;
ELSIF r_BlandFordFrictionCoeff[1] > 0.065 THEN
    r_BlandFordFrictionCoeff[1] := 0.065;
END_IF;

(* Simplified Bland-Ford forward slip: f = (R'/h) * (alpha/2 - alpha^2/(4*mu))^2 *)
r_ForwardSlipFactor[1] := 0.028 + (0.00015 * r_UtilityTempReal2 / 1000.0) - (0.00008 * r_UtilityTempReal4 / 100.0);
IF r_ForwardSlipFactor[1] < 0.008 THEN
    r_ForwardSlipFactor[1] := 0.008;
ELSIF r_ForwardSlipFactor[1] > 0.065 THEN
    r_ForwardSlipFactor[1] := 0.065;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 3.2.2 STAND 2 BISRA GAUGEMETER, OIL FILM & ROLL ECCENTRICITY COMPENSATION                 *)
(* ---------------------------------------------------------------------------------------------- *)
r_UtilityTempReal2 := 0.5 * (i_rStand2_RollForce_DS + i_rStand2_RollForce_OS); (* Average force [kN] *)
r_UtilityTempReal3 := 0.5 * (i_rStand2_HAGC_Pos_DS + i_rStand2_HAGC_Pos_OS); (* Average gap position [um] *)

(* Stand 2 Housing Stretch Deflection *)
r_MillHousingStretch_DeltaM[2] := (r_UtilityTempReal2 - r_RollForceZeroReference_F0[2]) / r_MillStiffnessModulus_M[2] * 1000.0;

(* Stand 2 Backup Roll Hydrodynamic Journal Oil Film Compensation *)
r_UtilityTempReal4 := i_rStand2_DriveSpeed_RPM * 3.14159 * 0.425; (* Linear surface speed [m/min] *)
r_OilFilmSpeedCompensation[2] := (r_OilFilmCoeff_K1[2] * r_UtilityTempReal4) + (r_OilFilmCoeff_K2[2] * r_UtilityTempReal4 * r_UtilityTempReal4);

(* Stand 2 Cumulative Roll Wear Tracking *)
IF i_rStand2_DriveSpeed_RPM > 5.0 THEN
    (* Instantaneous tonnage rate: rho(7.85 t/m3) * width [m] * thickness [m] * speed [m/min] * dt [min] *)
    r_CumulativeRolledTonnage[2] := r_CumulativeRolledTonnage[2] + 
        (0.00785 * (i_rTargetStripWidth * 0.001) * (i_rTargetExitThickness * 0.000001) * r_UtilityTempReal4 * (i_rCycleTimeDelta_Sec / 60.0));
    r_RollWearCumulative_DeltaW[2] := r_CumulativeRolledTonnage[2] * r_RollWearRateFactor[2];
END_IF;

(* Stand 2 Roll Eccentricity 2nd-Order Bandstop Puck Filter *)
(* Eliminates backup roll rotational fundamental runout from imprinted gauge error *)
r_EccentricityHarmonicNotchFreq[2] := r_UtilityTempReal4 / (3.14159 * 1.420 * 60.0); (* BUR freq ~3-6 Hz [Hz] *)
IF r_EccentricityHarmonicNotchFreq[2] < 0.5 THEN
    r_EccentricityHarmonicNotchFreq[2] := 0.5;
END_IF;
(* Discrete 2nd-order state-variable notch filter update *)
r_EccentricityFilter_State1[2] := r_EccentricityFilter_State1[2] + 
    (r_EccentricityFilter_State2[2] * 6.28318 * r_EccentricityHarmonicNotchFreq[2] * i_rCycleTimeDelta_Sec);
r_EccentricityFilter_State2[2] := r_EccentricityFilter_State2[2] + 
    ((r_UtilityTempReal2 - r_EccentricityFilter_State1[2] - (0.707 * r_EccentricityFilter_State2[2])) * 6.28318 * r_EccentricityHarmonicNotchFreq[2] * i_rCycleTimeDelta_Sec);
r_EccentricityCompSignal[2] := (r_UtilityTempReal2 - r_EccentricityFilter_State1[2]) * (1000.0 / r_MillStiffnessModulus_M[2]) * 0.45;

(* Stand 2 Final BISRA Gaugemeter Equation Evaluation *)
r_BISRA_EstimatedThickness_H[2] := r_UtilityTempReal3 + 
                                   r_MillHousingStretch_DeltaM[2] + 
                                   r_RollThermalExpansion_DeltaTh[2] + 
                                   r_RollWearCumulative_DeltaW[2] - 
                                   r_OilFilmSpeedCompensation[2] - 
                                   r_EccentricityCompSignal[2];

(* Stand 2 Bland & Ford Forward Slip & Mass-Flow Conservation Estimation *)
r_BlandFordFrictionCoeff[2] := 0.038 - (0.000008 * r_UtilityTempReal4) + (0.00025 * (60.0 - i_rEmulsionTemperature));
IF r_BlandFordFrictionCoeff[2] < 0.022 THEN
    r_BlandFordFrictionCoeff[2] := 0.022;
ELSIF r_BlandFordFrictionCoeff[2] > 0.065 THEN
    r_BlandFordFrictionCoeff[2] := 0.065;
END_IF;

(* Simplified Bland-Ford forward slip: f = (R'/h) * (alpha/2 - alpha^2/(4*mu))^2 *)
r_ForwardSlipFactor[2] := 0.028 + (0.00015 * r_UtilityTempReal2 / 1000.0) - (0.00008 * r_UtilityTempReal4 / 100.0);
IF r_ForwardSlipFactor[2] < 0.008 THEN
    r_ForwardSlipFactor[2] := 0.008;
ELSIF r_ForwardSlipFactor[2] > 0.065 THEN
    r_ForwardSlipFactor[2] := 0.065;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 3.2.3 STAND 3 BISRA GAUGEMETER, OIL FILM & ROLL ECCENTRICITY COMPENSATION                 *)
(* ---------------------------------------------------------------------------------------------- *)
r_UtilityTempReal2 := 0.5 * (i_rStand3_RollForce_DS + i_rStand3_RollForce_OS); (* Average force [kN] *)
r_UtilityTempReal3 := 0.5 * (i_rStand3_HAGC_Pos_DS + i_rStand3_HAGC_Pos_OS); (* Average gap position [um] *)

(* Stand 3 Housing Stretch Deflection *)
r_MillHousingStretch_DeltaM[3] := (r_UtilityTempReal2 - r_RollForceZeroReference_F0[3]) / r_MillStiffnessModulus_M[3] * 1000.0;

(* Stand 3 Backup Roll Hydrodynamic Journal Oil Film Compensation *)
r_UtilityTempReal4 := i_rStand3_DriveSpeed_RPM * 3.14159 * 0.425; (* Linear surface speed [m/min] *)
r_OilFilmSpeedCompensation[3] := (r_OilFilmCoeff_K1[3] * r_UtilityTempReal4) + (r_OilFilmCoeff_K2[3] * r_UtilityTempReal4 * r_UtilityTempReal4);

(* Stand 3 Cumulative Roll Wear Tracking *)
IF i_rStand3_DriveSpeed_RPM > 5.0 THEN
    (* Instantaneous tonnage rate: rho(7.85 t/m3) * width [m] * thickness [m] * speed [m/min] * dt [min] *)
    r_CumulativeRolledTonnage[3] := r_CumulativeRolledTonnage[3] + 
        (0.00785 * (i_rTargetStripWidth * 0.001) * (i_rTargetExitThickness * 0.000001) * r_UtilityTempReal4 * (i_rCycleTimeDelta_Sec / 60.0));
    r_RollWearCumulative_DeltaW[3] := r_CumulativeRolledTonnage[3] * r_RollWearRateFactor[3];
END_IF;

(* Stand 3 Roll Eccentricity 2nd-Order Bandstop Puck Filter *)
(* Eliminates backup roll rotational fundamental runout from imprinted gauge error *)
r_EccentricityHarmonicNotchFreq[3] := r_UtilityTempReal4 / (3.14159 * 1.420 * 60.0); (* BUR freq ~3-6 Hz [Hz] *)
IF r_EccentricityHarmonicNotchFreq[3] < 0.5 THEN
    r_EccentricityHarmonicNotchFreq[3] := 0.5;
END_IF;
(* Discrete 2nd-order state-variable notch filter update *)
r_EccentricityFilter_State1[3] := r_EccentricityFilter_State1[3] + 
    (r_EccentricityFilter_State2[3] * 6.28318 * r_EccentricityHarmonicNotchFreq[3] * i_rCycleTimeDelta_Sec);
r_EccentricityFilter_State2[3] := r_EccentricityFilter_State2[3] + 
    ((r_UtilityTempReal2 - r_EccentricityFilter_State1[3] - (0.707 * r_EccentricityFilter_State2[3])) * 6.28318 * r_EccentricityHarmonicNotchFreq[3] * i_rCycleTimeDelta_Sec);
r_EccentricityCompSignal[3] := (r_UtilityTempReal2 - r_EccentricityFilter_State1[3]) * (1000.0 / r_MillStiffnessModulus_M[3]) * 0.45;

(* Stand 3 Final BISRA Gaugemeter Equation Evaluation *)
r_BISRA_EstimatedThickness_H[3] := r_UtilityTempReal3 + 
                                   r_MillHousingStretch_DeltaM[3] + 
                                   r_RollThermalExpansion_DeltaTh[3] + 
                                   r_RollWearCumulative_DeltaW[3] - 
                                   r_OilFilmSpeedCompensation[3] - 
                                   r_EccentricityCompSignal[3];

(* Stand 3 Bland & Ford Forward Slip & Mass-Flow Conservation Estimation *)
r_BlandFordFrictionCoeff[3] := 0.038 - (0.000008 * r_UtilityTempReal4) + (0.00025 * (60.0 - i_rEmulsionTemperature));
IF r_BlandFordFrictionCoeff[3] < 0.022 THEN
    r_BlandFordFrictionCoeff[3] := 0.022;
ELSIF r_BlandFordFrictionCoeff[3] > 0.065 THEN
    r_BlandFordFrictionCoeff[3] := 0.065;
END_IF;

(* Simplified Bland-Ford forward slip: f = (R'/h) * (alpha/2 - alpha^2/(4*mu))^2 *)
r_ForwardSlipFactor[3] := 0.028 + (0.00015 * r_UtilityTempReal2 / 1000.0) - (0.00008 * r_UtilityTempReal4 / 100.0);
IF r_ForwardSlipFactor[3] < 0.008 THEN
    r_ForwardSlipFactor[3] := 0.008;
ELSIF r_ForwardSlipFactor[3] > 0.065 THEN
    r_ForwardSlipFactor[3] := 0.065;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 3.2.4 STAND 4 BISRA GAUGEMETER, OIL FILM & ROLL ECCENTRICITY COMPENSATION                 *)
(* ---------------------------------------------------------------------------------------------- *)
r_UtilityTempReal2 := 0.5 * (i_rStand4_RollForce_DS + i_rStand4_RollForce_OS); (* Average force [kN] *)
r_UtilityTempReal3 := 0.5 * (i_rStand4_HAGC_Pos_DS + i_rStand4_HAGC_Pos_OS); (* Average gap position [um] *)

(* Stand 4 Housing Stretch Deflection *)
r_MillHousingStretch_DeltaM[4] := (r_UtilityTempReal2 - r_RollForceZeroReference_F0[4]) / r_MillStiffnessModulus_M[4] * 1000.0;

(* Stand 4 Backup Roll Hydrodynamic Journal Oil Film Compensation *)
r_UtilityTempReal4 := i_rStand4_DriveSpeed_RPM * 3.14159 * 0.425; (* Linear surface speed [m/min] *)
r_OilFilmSpeedCompensation[4] := (r_OilFilmCoeff_K1[4] * r_UtilityTempReal4) + (r_OilFilmCoeff_K2[4] * r_UtilityTempReal4 * r_UtilityTempReal4);

(* Stand 4 Cumulative Roll Wear Tracking *)
IF i_rStand4_DriveSpeed_RPM > 5.0 THEN
    (* Instantaneous tonnage rate: rho(7.85 t/m3) * width [m] * thickness [m] * speed [m/min] * dt [min] *)
    r_CumulativeRolledTonnage[4] := r_CumulativeRolledTonnage[4] + 
        (0.00785 * (i_rTargetStripWidth * 0.001) * (i_rTargetExitThickness * 0.000001) * r_UtilityTempReal4 * (i_rCycleTimeDelta_Sec / 60.0));
    r_RollWearCumulative_DeltaW[4] := r_CumulativeRolledTonnage[4] * r_RollWearRateFactor[4];
END_IF;

(* Stand 4 Roll Eccentricity 2nd-Order Bandstop Puck Filter *)
(* Eliminates backup roll rotational fundamental runout from imprinted gauge error *)
r_EccentricityHarmonicNotchFreq[4] := r_UtilityTempReal4 / (3.14159 * 1.420 * 60.0); (* BUR freq ~3-6 Hz [Hz] *)
IF r_EccentricityHarmonicNotchFreq[4] < 0.5 THEN
    r_EccentricityHarmonicNotchFreq[4] := 0.5;
END_IF;
(* Discrete 2nd-order state-variable notch filter update *)
r_EccentricityFilter_State1[4] := r_EccentricityFilter_State1[4] + 
    (r_EccentricityFilter_State2[4] * 6.28318 * r_EccentricityHarmonicNotchFreq[4] * i_rCycleTimeDelta_Sec);
r_EccentricityFilter_State2[4] := r_EccentricityFilter_State2[4] + 
    ((r_UtilityTempReal2 - r_EccentricityFilter_State1[4] - (0.707 * r_EccentricityFilter_State2[4])) * 6.28318 * r_EccentricityHarmonicNotchFreq[4] * i_rCycleTimeDelta_Sec);
r_EccentricityCompSignal[4] := (r_UtilityTempReal2 - r_EccentricityFilter_State1[4]) * (1000.0 / r_MillStiffnessModulus_M[4]) * 0.45;

(* Stand 4 Final BISRA Gaugemeter Equation Evaluation *)
r_BISRA_EstimatedThickness_H[4] := r_UtilityTempReal3 + 
                                   r_MillHousingStretch_DeltaM[4] + 
                                   r_RollThermalExpansion_DeltaTh[4] + 
                                   r_RollWearCumulative_DeltaW[4] - 
                                   r_OilFilmSpeedCompensation[4] - 
                                   r_EccentricityCompSignal[4];

(* Stand 4 Bland & Ford Forward Slip & Mass-Flow Conservation Estimation *)
r_BlandFordFrictionCoeff[4] := 0.038 - (0.000008 * r_UtilityTempReal4) + (0.00025 * (60.0 - i_rEmulsionTemperature));
IF r_BlandFordFrictionCoeff[4] < 0.022 THEN
    r_BlandFordFrictionCoeff[4] := 0.022;
ELSIF r_BlandFordFrictionCoeff[4] > 0.065 THEN
    r_BlandFordFrictionCoeff[4] := 0.065;
END_IF;

(* Simplified Bland-Ford forward slip: f = (R'/h) * (alpha/2 - alpha^2/(4*mu))^2 *)
r_ForwardSlipFactor[4] := 0.028 + (0.00015 * r_UtilityTempReal2 / 1000.0) - (0.00008 * r_UtilityTempReal4 / 100.0);
IF r_ForwardSlipFactor[4] < 0.008 THEN
    r_ForwardSlipFactor[4] := 0.008;
ELSIF r_ForwardSlipFactor[4] > 0.065 THEN
    r_ForwardSlipFactor[4] := 0.065;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 3.2.5 STAND 5 BISRA GAUGEMETER, OIL FILM & ROLL ECCENTRICITY COMPENSATION                 *)
(* ---------------------------------------------------------------------------------------------- *)
r_UtilityTempReal2 := 0.5 * (i_rStand5_RollForce_DS + i_rStand5_RollForce_OS); (* Average force [kN] *)
r_UtilityTempReal3 := 0.5 * (i_rStand5_HAGC_Pos_DS + i_rStand5_HAGC_Pos_OS); (* Average gap position [um] *)

(* Stand 5 Housing Stretch Deflection *)
r_MillHousingStretch_DeltaM[5] := (r_UtilityTempReal2 - r_RollForceZeroReference_F0[5]) / r_MillStiffnessModulus_M[5] * 1000.0;

(* Stand 5 Backup Roll Hydrodynamic Journal Oil Film Compensation *)
r_UtilityTempReal4 := i_rStand5_DriveSpeed_RPM * 3.14159 * 0.425; (* Linear surface speed [m/min] *)
r_OilFilmSpeedCompensation[5] := (r_OilFilmCoeff_K1[5] * r_UtilityTempReal4) + (r_OilFilmCoeff_K2[5] * r_UtilityTempReal4 * r_UtilityTempReal4);

(* Stand 5 Cumulative Roll Wear Tracking *)
IF i_rStand5_DriveSpeed_RPM > 5.0 THEN
    (* Instantaneous tonnage rate: rho(7.85 t/m3) * width [m] * thickness [m] * speed [m/min] * dt [min] *)
    r_CumulativeRolledTonnage[5] := r_CumulativeRolledTonnage[5] + 
        (0.00785 * (i_rTargetStripWidth * 0.001) * (i_rTargetExitThickness * 0.000001) * r_UtilityTempReal4 * (i_rCycleTimeDelta_Sec / 60.0));
    r_RollWearCumulative_DeltaW[5] := r_CumulativeRolledTonnage[5] * r_RollWearRateFactor[5];
END_IF;

(* Stand 5 Roll Eccentricity 2nd-Order Bandstop Puck Filter *)
(* Eliminates backup roll rotational fundamental runout from imprinted gauge error *)
r_EccentricityHarmonicNotchFreq[5] := r_UtilityTempReal4 / (3.14159 * 1.420 * 60.0); (* BUR freq ~3-6 Hz [Hz] *)
IF r_EccentricityHarmonicNotchFreq[5] < 0.5 THEN
    r_EccentricityHarmonicNotchFreq[5] := 0.5;
END_IF;
(* Discrete 2nd-order state-variable notch filter update *)
r_EccentricityFilter_State1[5] := r_EccentricityFilter_State1[5] + 
    (r_EccentricityFilter_State2[5] * 6.28318 * r_EccentricityHarmonicNotchFreq[5] * i_rCycleTimeDelta_Sec);
r_EccentricityFilter_State2[5] := r_EccentricityFilter_State2[5] + 
    ((r_UtilityTempReal2 - r_EccentricityFilter_State1[5] - (0.707 * r_EccentricityFilter_State2[5])) * 6.28318 * r_EccentricityHarmonicNotchFreq[5] * i_rCycleTimeDelta_Sec);
r_EccentricityCompSignal[5] := (r_UtilityTempReal2 - r_EccentricityFilter_State1[5]) * (1000.0 / r_MillStiffnessModulus_M[5]) * 0.45;

(* Stand 5 Final BISRA Gaugemeter Equation Evaluation *)
r_BISRA_EstimatedThickness_H[5] := r_UtilityTempReal3 + 
                                   r_MillHousingStretch_DeltaM[5] + 
                                   r_RollThermalExpansion_DeltaTh[5] + 
                                   r_RollWearCumulative_DeltaW[5] - 
                                   r_OilFilmSpeedCompensation[5] - 
                                   r_EccentricityCompSignal[5];

(* Stand 5 Bland & Ford Forward Slip & Mass-Flow Conservation Estimation *)
r_BlandFordFrictionCoeff[5] := 0.038 - (0.000008 * r_UtilityTempReal4) + (0.00025 * (60.0 - i_rEmulsionTemperature));
IF r_BlandFordFrictionCoeff[5] < 0.022 THEN
    r_BlandFordFrictionCoeff[5] := 0.022;
ELSIF r_BlandFordFrictionCoeff[5] > 0.065 THEN
    r_BlandFordFrictionCoeff[5] := 0.065;
END_IF;

(* Simplified Bland-Ford forward slip: f = (R'/h) * (alpha/2 - alpha^2/(4*mu))^2 *)
r_ForwardSlipFactor[5] := 0.028 + (0.00015 * r_UtilityTempReal2 / 1000.0) - (0.00008 * r_UtilityTempReal4 / 100.0);
IF r_ForwardSlipFactor[5] < 0.008 THEN
    r_ForwardSlipFactor[5] := 0.008;
ELSIF r_ForwardSlipFactor[5] > 0.065 THEN
    r_ForwardSlipFactor[5] := 0.065;
END_IF;

(* --- 3.3 Stand 5 Exit Thickness Deviation & Slip Feedback to Outputs --- *)
o_rExitThickness_Deviation := o_rExitThickness_Voted - i_rTargetExitThickness;
o_rForwardSlip_Stand5_Est := r_ForwardSlipFactor[5] * 100.0; (* Percentage [%] *)

(* ============================================================================================== *)
(* PHASE 4: DYNAMIC AUTOMATIC FLATNESS CONTROL (AFC) & 32-ZONE SHAPEMETER DECOMPOSITION          *)
(* Computes differential stress profile, I-unit strain conversion, Legendre polynomial           *)
(* decomposition (tilt, crown, quarter-buckle, residual RMS), and distributes correction commands *)
(* to WRB, IRB, CVC intermediate roll shifting, differential gap tilt, and 32 cooling sprays.   *)
(* ============================================================================================== *)

(* --- 4.1 Shapemeter Stress Acquisition Across 32 Measuring Zones --- *)
r_Shapemeter_ZoneStress[1] := i_rShapemeterStress_Zone01;
r_Shapemeter_ZoneStress[2] := i_rShapemeterStress_Zone02;
r_Shapemeter_ZoneStress[3] := i_rShapemeterStress_Zone03;
r_Shapemeter_ZoneStress[4] := i_rShapemeterStress_Zone04;
r_Shapemeter_ZoneStress[5] := i_rShapemeterStress_Zone05;
r_Shapemeter_ZoneStress[6] := i_rShapemeterStress_Zone06;
r_Shapemeter_ZoneStress[7] := i_rShapemeterStress_Zone07;
r_Shapemeter_ZoneStress[8] := i_rShapemeterStress_Zone08;
r_Shapemeter_ZoneStress[9] := i_rShapemeterStress_Zone09;
r_Shapemeter_ZoneStress[10] := i_rShapemeterStress_Zone10;
r_Shapemeter_ZoneStress[11] := i_rShapemeterStress_Zone11;
r_Shapemeter_ZoneStress[12] := i_rShapemeterStress_Zone12;
r_Shapemeter_ZoneStress[13] := i_rShapemeterStress_Zone13;
r_Shapemeter_ZoneStress[14] := i_rShapemeterStress_Zone14;
r_Shapemeter_ZoneStress[15] := i_rShapemeterStress_Zone15;
r_Shapemeter_ZoneStress[16] := i_rShapemeterStress_Zone16;
r_Shapemeter_ZoneStress[17] := i_rShapemeterStress_Zone17;
r_Shapemeter_ZoneStress[18] := i_rShapemeterStress_Zone18;
r_Shapemeter_ZoneStress[19] := i_rShapemeterStress_Zone19;
r_Shapemeter_ZoneStress[20] := i_rShapemeterStress_Zone20;
r_Shapemeter_ZoneStress[21] := i_rShapemeterStress_Zone21;
r_Shapemeter_ZoneStress[22] := i_rShapemeterStress_Zone22;
r_Shapemeter_ZoneStress[23] := i_rShapemeterStress_Zone23;
r_Shapemeter_ZoneStress[24] := i_rShapemeterStress_Zone24;
r_Shapemeter_ZoneStress[25] := i_rShapemeterStress_Zone25;
r_Shapemeter_ZoneStress[26] := i_rShapemeterStress_Zone26;
r_Shapemeter_ZoneStress[27] := i_rShapemeterStress_Zone27;
r_Shapemeter_ZoneStress[28] := i_rShapemeterStress_Zone28;
r_Shapemeter_ZoneStress[29] := i_rShapemeterStress_Zone29;
r_Shapemeter_ZoneStress[30] := i_rShapemeterStress_Zone30;
r_Shapemeter_ZoneStress[31] := i_rShapemeterStress_Zone31;
r_Shapemeter_ZoneStress[32] := i_rShapemeterStress_Zone32;

(* --- 4.2 Active Zone Identification & Mean Strip Tensile Stress Calculation --- *)
r_UtilityTempReal1 := 0.0; (* Sum of stresses [N/mm2] *)
di_LoopIndex_i := 0;     (* Active zones count [-] *)
FOR di_LoopIndex_j := 1 TO 32 DO
    (* Zone center position in mm from mill centerline: y_mm = ZoneCoordinate_Y * 1000.0 *)
    r_UtilityTempReal2 := r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0;
    (* Active if within half strip width (+/- 15 mm margin) *)
    IF (r_UtilityTempReal2 >= (-0.5 * i_rTargetStripWidth - 15.0)) AND
       (r_UtilityTempReal2 <= ( 0.5 * i_rTargetStripWidth + 15.0)) AND
       (r_Shapemeter_ZoneStress[di_LoopIndex_j] > 5.0) THEN
        r_UtilityTempReal1 := r_UtilityTempReal1 + r_Shapemeter_ZoneStress[di_LoopIndex_j];
        di_LoopIndex_i := di_LoopIndex_i + 1;
    END_IF;
END_FOR;

IF di_LoopIndex_i >= 8 THEN
    r_UtilityTempReal3 := r_UtilityTempReal1 / DINT_TO_REAL(di_LoopIndex_i); (* Mean tension stress [N/mm2] *)
ELSE
    r_UtilityTempReal3 := 120.0; (* Default baseline tension stress [N/mm2] *)
END_IF;

(* --- 4.3 Conversion of Differential Stress to Elongation Strain in I-Units --- *)
(* delta_I = - (sigma - sigma_mean) / E_Young * 1.0E5, E = 210,000 N/mm2 *)
FOR di_LoopIndex_j := 1 TO 32 DO
    r_UtilityTempReal2 := r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0;
    IF (r_UtilityTempReal2 >= (-0.5 * i_rTargetStripWidth - 15.0)) AND
       (r_UtilityTempReal2 <= ( 0.5 * i_rTargetStripWidth + 15.0)) THEN
        r_Shapemeter_ZoneTensionDiff[di_LoopIndex_j] := r_Shapemeter_ZoneStress[di_LoopIndex_j] - r_UtilityTempReal3;
        r_Shapemeter_ZoneFlatness_I[di_LoopIndex_j] := - (r_Shapemeter_ZoneTensionDiff[di_LoopIndex_j] / 210000.0) * 100000.0;
        (* Target parabolic crown: target = 3.0 * (y^2 - 0.333) [I-units] to give slight edge tension *)
        r_Shapemeter_TargetFlatness_I[di_LoopIndex_j] := 3.0 * ((r_ZoneCoordinate_Y[di_LoopIndex_j] * r_ZoneCoordinate_Y[di_LoopIndex_j]) - 0.33333);
        r_Shapemeter_FlatnessError_I[di_LoopIndex_j] := r_Shapemeter_ZoneFlatness_I[di_LoopIndex_j] - r_Shapemeter_TargetFlatness_I[di_LoopIndex_j];
    ELSE
        r_Shapemeter_ZoneTensionDiff[di_LoopIndex_j] := 0.0;
        r_Shapemeter_ZoneFlatness_I[di_LoopIndex_j] := 0.0;
        r_Shapemeter_TargetFlatness_I[di_LoopIndex_j] := 0.0;
        r_Shapemeter_FlatnessError_I[di_LoopIndex_j] := 0.0;
    END_IF;
END_FOR;

(* --- 4.4 Orthogonal Legendre Polynomial Flatness Parameter Extraction --- *)
(* Computes inner products: Lambda_1 (Tilt), Lambda_2 (Parabolic Crown), Lambda_4 (Quarter-Buckle) *)
r_UtilityTempReal1 := 0.0; (* Sum P1*e *)
r_UtilityTempReal2 := 0.0; (* Sum P1*P1 *)
r_UtilityTempReal3 := 0.0; (* Sum P2*e *)
r_UtilityTempReal4 := 0.0; (* Sum P2*P2 *)
FOR di_LoopIndex_j := 1 TO 32 DO
    IF ABS(r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0) <= (0.5 * i_rTargetStripWidth + 15.0) THEN
        r_UtilityTempReal1 := r_UtilityTempReal1 + (r_Shapemeter_FlatnessError_I[di_LoopIndex_j] * r_LegendreBasis_P1_Tilt[di_LoopIndex_j]);
        r_UtilityTempReal2 := r_UtilityTempReal2 + (r_LegendreBasis_P1_Tilt[di_LoopIndex_j] * r_LegendreBasis_P1_Tilt[di_LoopIndex_j]);
        r_UtilityTempReal3 := r_UtilityTempReal3 + (r_Shapemeter_FlatnessError_I[di_LoopIndex_j] * r_LegendreBasis_P2_Parabolic[di_LoopIndex_j]);
        r_UtilityTempReal4 := r_UtilityTempReal4 + (r_LegendreBasis_P2_Parabolic[di_LoopIndex_j] * r_LegendreBasis_P2_Parabolic[di_LoopIndex_j]);
    END_IF;
END_FOR;

IF r_UtilityTempReal2 > 0.001 THEN
    r_FlatnessParam_Lambda1_Tilt := r_UtilityTempReal1 / r_UtilityTempReal2;
ELSE
    r_FlatnessParam_Lambda1_Tilt := 0.0;
END_IF;

IF r_UtilityTempReal4 > 0.001 THEN
    r_FlatnessParam_Lambda2_Crown := r_UtilityTempReal3 / r_UtilityTempReal4;
ELSE
    r_FlatnessParam_Lambda2_Crown := 0.0;
END_IF;

r_UtilityTempReal1 := 0.0; (* Sum P4*e *)
r_UtilityTempReal2 := 0.0; (* Sum P4*P4 *)
FOR di_LoopIndex_j := 1 TO 32 DO
    IF ABS(r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0) <= (0.5 * i_rTargetStripWidth + 15.0) THEN
        r_UtilityTempReal1 := r_UtilityTempReal1 + (r_Shapemeter_FlatnessError_I[di_LoopIndex_j] * r_LegendreBasis_P4_Quartic[di_LoopIndex_j]);
        r_UtilityTempReal2 := r_UtilityTempReal2 + (r_LegendreBasis_P4_Quartic[di_LoopIndex_j] * r_LegendreBasis_P4_Quartic[di_LoopIndex_j]);
    END_IF;
END_FOR;

IF r_UtilityTempReal2 > 0.001 THEN
    r_FlatnessParam_Lambda4_Quarter := r_UtilityTempReal1 / r_UtilityTempReal2;
ELSE
    r_FlatnessParam_Lambda4_Quarter := 0.0;
END_IF;

(* --- 4.5 Residual Flatness Profile & Root-Mean-Square (RMS) Calculation --- *)
r_UtilityTempReal1 := 0.0; (* Sum of squared residuals *)
di_LoopIndex_i := 0;
FOR di_LoopIndex_j := 1 TO 32 DO
    IF ABS(r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0) <= (0.5 * i_rTargetStripWidth + 15.0) THEN
        r_FlatnessResidualProfile[di_LoopIndex_j] := r_Shapemeter_FlatnessError_I[di_LoopIndex_j] - 
            ((r_FlatnessParam_Lambda1_Tilt * r_LegendreBasis_P1_Tilt[di_LoopIndex_j]) + 
             (r_FlatnessParam_Lambda2_Crown * r_LegendreBasis_P2_Parabolic[di_LoopIndex_j]) + 
             (r_FlatnessParam_Lambda4_Quarter * r_LegendreBasis_P4_Quartic[di_LoopIndex_j]));
        r_UtilityTempReal1 := r_UtilityTempReal1 + (r_FlatnessResidualProfile[di_LoopIndex_j] * r_FlatnessResidualProfile[di_LoopIndex_j]);
        di_LoopIndex_i := di_LoopIndex_i + 1;
    ELSE
        r_FlatnessResidualProfile[di_LoopIndex_j] := 0.0;
    END_IF;
END_FOR;

IF di_LoopIndex_i > 0 THEN
    (* Integer / Newton-Raphson square root for RMS in IEC ST *)
    r_UtilityTempReal2 := r_UtilityTempReal1 / DINT_TO_REAL(di_LoopIndex_i);
    r_UtilityTempReal3 := 2.5; (* Initial guess *)
    IF r_UtilityTempReal2 > 0.0001 THEN
        FOR di_LoopIndex_k := 1 TO 6 DO
            r_UtilityTempReal3 := 0.5 * (r_UtilityTempReal3 + (r_UtilityTempReal2 / r_UtilityTempReal3));
        END_FOR;
        r_FlatnessResidual_RMS := r_UtilityTempReal3;
    ELSE
        r_FlatnessResidual_RMS := 0.0;
    END_IF;
ELSE
    r_FlatnessResidual_RMS := 0.0;
END_IF;

o_rFlatness_Residual_RMS := r_FlatnessResidual_RMS;
o_rFlatness_Poly_Lambda1_Tilt := r_FlatnessParam_Lambda1_Tilt;
o_rFlatness_Poly_Lambda2_Parabolic := r_FlatnessParam_Lambda2_Crown;
o_rFlatness_Poly_Lambda4_Quartic := r_FlatnessParam_Lambda4_Quarter;

(* --- 4.6 Multivariable Flatness Actuator Command Distribution --- *)
IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy AND (NOT o_bFastEmergencyGapDumpActive) THEN
    (* 1. Asymmetrical Tilt -> Stand 5 Differential Roll Gap Offset [um] *)
    o_rStand5_GapTiltOffset_DSOS := r_FlatnessParam_Lambda1_Tilt * r_Sensitivity_Tilt_to_Lambda1;
    IF o_rStand5_GapTiltOffset_DSOS > 150.0 THEN
        o_rStand5_GapTiltOffset_DSOS := 150.0;
    ELSIF o_rStand5_GapTiltOffset_DSOS < -150.0 THEN
        o_rStand5_GapTiltOffset_DSOS := -150.0;
    END_IF;

    (* 2. Symmetrical Crown -> Stand 5 Work Roll Bending (WRB) Trim [bar] *)
    r_UtilityTempReal1 := r_FlatnessParam_Lambda2_Crown * r_Sensitivity_WRB_to_Lambda2;
    o_rStand5_WR_BendingCmd_DS := 120.0 + r_UtilityTempReal1; (* 120 bar nominal WRB *)
    o_rStand5_WR_BendingCmd_OS := 120.0 + r_UtilityTempReal1;
    o_rStand5_IMR_BendingCmd_DS := 90.0 + (r_FlatnessParam_Lambda2_Crown * r_Sensitivity_IRB_to_Lambda2);
    o_rStand5_IMR_BendingCmd_OS := 90.0 + (r_FlatnessParam_Lambda2_Crown * r_Sensitivity_IRB_to_Lambda2);

    (* 3. Quartic Quarter-Buckle -> Intermediate Roll Shifting (IRS / CVC) [mm] *)
    r_UtilityTempReal2 := r_FlatnessParam_Lambda4_Quarter * r_Sensitivity_IRS_to_Lambda4;
    o_rStand5_IMR_ShiftCmd := r_UtilityTempReal2;
    IF o_rStand5_IMR_ShiftCmd > 120.0 THEN
        o_rStand5_IMR_ShiftCmd := 120.0;
    ELSIF o_rStand5_IMR_ShiftCmd < -120.0 THEN
        o_rStand5_IMR_ShiftCmd := -120.0;
    END_IF;

    (* 4. High-Order Residual Ripples -> 32-Zone Segmented Roll Cooling Sprays [%] *)
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[1] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[1] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_01 := r_CoolingZoneDutyCycle_PWM[1];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[2] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[2] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_02 := r_CoolingZoneDutyCycle_PWM[2];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[3] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[3] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_03 := r_CoolingZoneDutyCycle_PWM[3];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[4] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[4] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_04 := r_CoolingZoneDutyCycle_PWM[4];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[5] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[5] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_05 := r_CoolingZoneDutyCycle_PWM[5];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[6] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[6] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_06 := r_CoolingZoneDutyCycle_PWM[6];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[7] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[7] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_07 := r_CoolingZoneDutyCycle_PWM[7];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[8] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[8] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_08 := r_CoolingZoneDutyCycle_PWM[8];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[9] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[9] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_09 := r_CoolingZoneDutyCycle_PWM[9];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[10] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[10] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_10 := r_CoolingZoneDutyCycle_PWM[10];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[11] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[11] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_11 := r_CoolingZoneDutyCycle_PWM[11];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[12] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[12] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_12 := r_CoolingZoneDutyCycle_PWM[12];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[13] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[13] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_13 := r_CoolingZoneDutyCycle_PWM[13];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[14] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[14] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_14 := r_CoolingZoneDutyCycle_PWM[14];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[15] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[15] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_15 := r_CoolingZoneDutyCycle_PWM[15];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[16] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[16] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_16 := r_CoolingZoneDutyCycle_PWM[16];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[17] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[17] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_17 := r_CoolingZoneDutyCycle_PWM[17];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[18] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[18] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_18 := r_CoolingZoneDutyCycle_PWM[18];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[19] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[19] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_19 := r_CoolingZoneDutyCycle_PWM[19];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[20] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[20] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_20 := r_CoolingZoneDutyCycle_PWM[20];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[21] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[21] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_21 := r_CoolingZoneDutyCycle_PWM[21];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[22] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[22] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_22 := r_CoolingZoneDutyCycle_PWM[22];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[23] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[23] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_23 := r_CoolingZoneDutyCycle_PWM[23];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[24] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[24] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_24 := r_CoolingZoneDutyCycle_PWM[24];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[25] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[25] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_25 := r_CoolingZoneDutyCycle_PWM[25];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[26] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[26] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_26 := r_CoolingZoneDutyCycle_PWM[26];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[27] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[27] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_27 := r_CoolingZoneDutyCycle_PWM[27];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[28] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[28] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_28 := r_CoolingZoneDutyCycle_PWM[28];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[29] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[29] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_29 := r_CoolingZoneDutyCycle_PWM[29];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[30] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[30] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_30 := r_CoolingZoneDutyCycle_PWM[30];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[31] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[31] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_31 := r_CoolingZoneDutyCycle_PWM[31];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[32] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[32] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_32 := r_CoolingZoneDutyCycle_PWM[32];
ELSE
    o_rStand5_GapTiltOffset_DSOS := 0.0;
    o_rStand5_WR_BendingCmd_DS := 100.0;
    o_rStand5_WR_BendingCmd_OS := 100.0;
    o_rStand5_IMR_BendingCmd_DS := 80.0;
    o_rStand5_IMR_BendingCmd_OS := 80.0;
    o_rStand5_IMR_ShiftCmd := 0.0;
    r_CoolingZoneDutyCycle_PWM[1] := 20.0;
    o_rCoolingSprayZonePWM_01 := 20.0;
    r_CoolingZoneDutyCycle_PWM[2] := 20.0;
    o_rCoolingSprayZonePWM_02 := 20.0;
    r_CoolingZoneDutyCycle_PWM[3] := 20.0;
    o_rCoolingSprayZonePWM_03 := 20.0;
    r_CoolingZoneDutyCycle_PWM[4] := 20.0;
    o_rCoolingSprayZonePWM_04 := 20.0;
    r_CoolingZoneDutyCycle_PWM[5] := 20.0;
    o_rCoolingSprayZonePWM_05 := 20.0;
    r_CoolingZoneDutyCycle_PWM[6] := 20.0;
    o_rCoolingSprayZonePWM_06 := 20.0;
    r_CoolingZoneDutyCycle_PWM[7] := 20.0;
    o_rCoolingSprayZonePWM_07 := 20.0;
    r_CoolingZoneDutyCycle_PWM[8] := 20.0;
    o_rCoolingSprayZonePWM_08 := 20.0;
    r_CoolingZoneDutyCycle_PWM[9] := 20.0;
    o_rCoolingSprayZonePWM_09 := 20.0;
    r_CoolingZoneDutyCycle_PWM[10] := 20.0;
    o_rCoolingSprayZonePWM_10 := 20.0;
    r_CoolingZoneDutyCycle_PWM[11] := 20.0;
    o_rCoolingSprayZonePWM_11 := 20.0;
    r_CoolingZoneDutyCycle_PWM[12] := 20.0;
    o_rCoolingSprayZonePWM_12 := 20.0;
    r_CoolingZoneDutyCycle_PWM[13] := 20.0;
    o_rCoolingSprayZonePWM_13 := 20.0;
    r_CoolingZoneDutyCycle_PWM[14] := 20.0;
    o_rCoolingSprayZonePWM_14 := 20.0;
    r_CoolingZoneDutyCycle_PWM[15] := 20.0;
    o_rCoolingSprayZonePWM_15 := 20.0;
    r_CoolingZoneDutyCycle_PWM[16] := 20.0;
    o_rCoolingSprayZonePWM_16 := 20.0;
    r_CoolingZoneDutyCycle_PWM[17] := 20.0;
    o_rCoolingSprayZonePWM_17 := 20.0;
    r_CoolingZoneDutyCycle_PWM[18] := 20.0;
    o_rCoolingSprayZonePWM_18 := 20.0;
    r_CoolingZoneDutyCycle_PWM[19] := 20.0;
    o_rCoolingSprayZonePWM_19 := 20.0;
    r_CoolingZoneDutyCycle_PWM[20] := 20.0;
    o_rCoolingSprayZonePWM_20 := 20.0;
    r_CoolingZoneDutyCycle_PWM[21] := 20.0;
    o_rCoolingSprayZonePWM_21 := 20.0;
    r_CoolingZoneDutyCycle_PWM[22] := 20.0;
    o_rCoolingSprayZonePWM_22 := 20.0;
    r_CoolingZoneDutyCycle_PWM[23] := 20.0;
    o_rCoolingSprayZonePWM_23 := 20.0;
    r_CoolingZoneDutyCycle_PWM[24] := 20.0;
    o_rCoolingSprayZonePWM_24 := 20.0;
    r_CoolingZoneDutyCycle_PWM[25] := 20.0;
    o_rCoolingSprayZonePWM_25 := 20.0;
    r_CoolingZoneDutyCycle_PWM[26] := 20.0;
    o_rCoolingSprayZonePWM_26 := 20.0;
    r_CoolingZoneDutyCycle_PWM[27] := 20.0;
    o_rCoolingSprayZonePWM_27 := 20.0;
    r_CoolingZoneDutyCycle_PWM[28] := 20.0;
    o_rCoolingSprayZonePWM_28 := 20.0;
    r_CoolingZoneDutyCycle_PWM[29] := 20.0;
    o_rCoolingSprayZonePWM_29 := 20.0;
    r_CoolingZoneDutyCycle_PWM[30] := 20.0;
    o_rCoolingSprayZonePWM_30 := 20.0;
    r_CoolingZoneDutyCycle_PWM[31] := 20.0;
    o_rCoolingSprayZonePWM_31 := 20.0;
    r_CoolingZoneDutyCycle_PWM[32] := 20.0;
    o_rCoolingSprayZonePWM_32 := 20.0;
END_IF;

(* ============================================================================================== *)
(* PHASE 5: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 DISCRETE STATE-SPACE SYSTEM PROPAGATION           *)
(* Computes unrolled state propagation x[k+1] = A*x[k] + B*u[k], output synthesis y[k] = C*x[k]   *)
(* Kalman observer innovation injection x_corr = x + L*(y_meas - y_est), and stability bounding.  *)
(* ============================================================================================== *)

(* --- 5.1 Ingestion of Physical Measurements into State Vector x[k] --- *)
r_StateVector_X[1] := r_BISRA_EstimatedThickness_H[1] - (i_rTargetExitThickness * 2.35); (* Stand 1 gauge error [um] *)
r_StateVector_X[2] := o_rExitThickness_Voted - i_rTargetExitThickness;                 (* Stand 5 gauge error [um] *)
r_StateVector_X[3] := i_rInterStandTension_S1S2_Meas - i_rTargetStripTension_S1S2;       (* Tension 1-2 error [kN] *)
r_StateVector_X[4] := o_rTension_S4S5_Voted - i_rTargetStripTension_S4S5;               (* Tension 4-5 error [kN] *)
r_StateVector_X[5] := r_FlatnessParam_Lambda2_Crown;                                   (* 2nd-order crown error [I-units] *)
r_StateVector_X[6] := r_FlatnessParam_Lambda4_Quarter;                                 (* 4th-order quarter error [I-units] *)
r_StateVector_X[7] := r_RollThermalCrownProfile[4];                                    (* Stand 5 WR center thermal crown [um] *)
r_StateVector_X[8] := (r_ForwardSlipFactor[5] * 100.0) - 2.85;                        (* Delivery slip deviation [%] *)

(* --- Ingestion of Actuator Trims into Control Vector u[k] --- *)
r_ControlVector_U[1] := o_rStand1_HAGC_ServoCmd_DS;   (* Stand 1 gap trim [um] *)
r_ControlVector_U[2] := o_rStand5_HAGC_ServoCmd_DS;   (* Stand 5 gap trim [um] *)
r_ControlVector_U[3] := o_rStand1_SpeedTrim_RPM;      (* Stand 1 speed trim [rpm] *)
r_ControlVector_U[4] := o_rStand5_SpeedTrim_RPM;      (* Stand 5 speed trim [rpm] *)
r_ControlVector_U[5] := o_rStand5_WR_BendingCmd_DS;   (* WR bending trim [bar] *)
r_ControlVector_U[6] := o_rStand5_IMR_ShiftCmd;       (* IMR shifting trim [mm] *)
r_ControlVector_U[7] := r_CoolingZoneDutyCycle_PWM[16]; (* Center spray cooling trim [%] *)
r_ControlVector_U[8] := 0.0;                          (* Entry back tension trim [kN] *)

(* --- 5.2 Unrolled State Propagation: x[k+1] = A*x[k] + B*u[k] --- *)
(* Row 1: Stand 1 Exit Gauge Deviation [um] *)
r_StateVector_X_Next[1] := 
    ((a_StateMatrix_A[1, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[1, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[1, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[1, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[1, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[1, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[1, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[1, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[1, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[1, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[1, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[1, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[1, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[1, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[1, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[1, 8] * r_ControlVector_U[8]));

(* Row 2: Stand 5 Exit Gauge Deviation [um] *)
r_StateVector_X_Next[2] := 
    ((a_StateMatrix_A[2, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[2, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[2, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[2, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[2, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[2, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[2, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[2, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[2, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[2, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[2, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[2, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[2, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[2, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[2, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[2, 8] * r_ControlVector_U[8]));

(* Row 3: Stand 1-2 Inter-Stand Tension Deviation [kN] *)
r_StateVector_X_Next[3] := 
    ((a_StateMatrix_A[3, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[3, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[3, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[3, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[3, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[3, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[3, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[3, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[3, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[3, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[3, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[3, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[3, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[3, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[3, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[3, 8] * r_ControlVector_U[8]));

(* Row 4: Stand 4-5 Inter-Stand Tension Deviation [kN] *)
r_StateVector_X_Next[4] := 
    ((a_StateMatrix_A[4, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[4, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[4, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[4, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[4, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[4, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[4, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[4, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[4, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[4, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[4, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[4, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[4, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[4, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[4, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[4, 8] * r_ControlVector_U[8]));

(* Row 5: Stand 5 2nd-Order Parabolic Flatness [I-units] *)
r_StateVector_X_Next[5] := 
    ((a_StateMatrix_A[5, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[5, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[5, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[5, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[5, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[5, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[5, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[5, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[5, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[5, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[5, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[5, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[5, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[5, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[5, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[5, 8] * r_ControlVector_U[8]));

(* Row 6: Stand 5 4th-Order Quartic Flatness [I-units] *)
r_StateVector_X_Next[6] := 
    ((a_StateMatrix_A[6, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[6, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[6, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[6, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[6, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[6, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[6, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[6, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[6, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[6, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[6, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[6, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[6, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[6, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[6, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[6, 8] * r_ControlVector_U[8]));

(* Row 7: Stand 5 Work Roll Thermal Crown [um] *)
r_StateVector_X_Next[7] := 
    ((a_StateMatrix_A[7, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[7, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[7, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[7, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[7, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[7, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[7, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[7, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[7, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[7, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[7, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[7, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[7, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[7, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[7, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[7, 8] * r_ControlVector_U[8]));

(* Row 8: Stand 5 Delivery Forward Slip Deviation [%] *)
r_StateVector_X_Next[8] := 
    ((a_StateMatrix_A[8, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[8, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[8, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[8, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[8, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[8, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[8, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[8, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[8, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[8, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[8, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[8, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[8, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[8, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[8, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[8, 8] * r_ControlVector_U[8]));

(* --- 5.3 Unrolled Output Synthesis: y[k] = C*x[k] + D*u[k] --- *)
(* Output Channel 1 *)
r_OutputVector_Y[1] := 
    ((c_OutputMatrix_C[1, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[1, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[1, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[1, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[1, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[1, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[1, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[1, 8] * r_StateVector_X[8]));

(* Output Channel 2 *)
r_OutputVector_Y[2] := 
    ((c_OutputMatrix_C[2, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[2, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[2, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[2, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[2, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[2, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[2, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[2, 8] * r_StateVector_X[8]));

(* Output Channel 3 *)
r_OutputVector_Y[3] := 
    ((c_OutputMatrix_C[3, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[3, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[3, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[3, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[3, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[3, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[3, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[3, 8] * r_StateVector_X[8]));

(* Output Channel 4 *)
r_OutputVector_Y[4] := 
    ((c_OutputMatrix_C[4, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[4, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[4, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[4, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[4, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[4, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[4, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[4, 8] * r_StateVector_X[8]));

(* Output Channel 5 *)
r_OutputVector_Y[5] := 
    ((c_OutputMatrix_C[5, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[5, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[5, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[5, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[5, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[5, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[5, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[5, 8] * r_StateVector_X[8]));

(* Output Channel 6 *)
r_OutputVector_Y[6] := 
    ((c_OutputMatrix_C[6, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[6, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[6, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[6, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[6, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[6, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[6, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[6, 8] * r_StateVector_X[8]));

(* Output Channel 7 *)
r_OutputVector_Y[7] := 
    ((c_OutputMatrix_C[7, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[7, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[7, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[7, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[7, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[7, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[7, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[7, 8] * r_StateVector_X[8]));

(* Output Channel 8 *)
r_OutputVector_Y[8] := 
    ((c_OutputMatrix_C[8, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[8, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[8, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[8, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[8, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[8, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[8, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[8, 8] * r_StateVector_X[8]));

(* --- 5.4 Steady-State Kalman Observer Innovation & State Correction --- *)
(* Innovation residual e = y_meas - y_est *)
r_StateEstimationError[1] := r_StateVector_X[1] - r_OutputVector_Y[1];
r_StateEstimationError[2] := r_StateVector_X[2] - r_OutputVector_Y[2];
r_StateEstimationError[3] := r_StateVector_X[3] - r_OutputVector_Y[3];
r_StateEstimationError[4] := r_StateVector_X[4] - r_OutputVector_Y[4];
r_StateEstimationError[5] := r_StateVector_X[5] - r_OutputVector_Y[5];
r_StateEstimationError[6] := r_StateVector_X[6] - r_OutputVector_Y[6];
r_StateEstimationError[7] := r_StateVector_X[7] - r_OutputVector_Y[7];
r_StateEstimationError[8] := r_StateVector_X[8] - r_OutputVector_Y[8];

(* Innovation Correction Injection: x[k+1] = x[k+1] + L * e *)
r_StateVector_X_Next[1] := r_StateVector_X_Next[1] + 
    ((r_KalmanObserverGain_L[1, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[1, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[1, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[1, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[1, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[1, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[1, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[1, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[2] := r_StateVector_X_Next[2] + 
    ((r_KalmanObserverGain_L[2, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[2, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[2, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[2, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[2, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[2, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[2, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[2, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[3] := r_StateVector_X_Next[3] + 
    ((r_KalmanObserverGain_L[3, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[3, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[3, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[3, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[3, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[3, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[3, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[3, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[4] := r_StateVector_X_Next[4] + 
    ((r_KalmanObserverGain_L[4, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[4, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[4, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[4, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[4, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[4, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[4, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[4, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[5] := r_StateVector_X_Next[5] + 
    ((r_KalmanObserverGain_L[5, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[5, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[5, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[5, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[5, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[5, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[5, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[5, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[6] := r_StateVector_X_Next[6] + 
    ((r_KalmanObserverGain_L[6, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[6, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[6, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[6, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[6, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[6, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[6, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[6, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[7] := r_StateVector_X_Next[7] + 
    ((r_KalmanObserverGain_L[7, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[7, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[7, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[7, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[7, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[7, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[7, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[7, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[8] := r_StateVector_X_Next[8] + 
    ((r_KalmanObserverGain_L[8, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[8, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[8, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[8, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[8, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[8, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[8, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[8, 8] * r_StateEstimationError[8]));

(* --- 5.5 Physical Plausibility Saturation Clamping on Propagated States --- *)
IF r_StateVector_X_Next[1] < -250.0 THEN
    r_StateVector_X_Next[1] := -250.0;
ELSIF r_StateVector_X_Next[1] > 250.0 THEN
    r_StateVector_X_Next[1] := 250.0;
END_IF;
IF r_StateVector_X_Next[2] < -150.0 THEN
    r_StateVector_X_Next[2] := -150.0;
ELSIF r_StateVector_X_Next[2] > 150.0 THEN
    r_StateVector_X_Next[2] := 150.0;
END_IF;
IF r_StateVector_X_Next[3] < -120.0 THEN
    r_StateVector_X_Next[3] := -120.0;
ELSIF r_StateVector_X_Next[3] > 120.0 THEN
    r_StateVector_X_Next[3] := 120.0;
END_IF;
IF r_StateVector_X_Next[4] < -100.0 THEN
    r_StateVector_X_Next[4] := -100.0;
ELSIF r_StateVector_X_Next[4] > 100.0 THEN
    r_StateVector_X_Next[4] := 100.0;
END_IF;
IF r_StateVector_X_Next[5] < -80.0 THEN
    r_StateVector_X_Next[5] := -80.0;
ELSIF r_StateVector_X_Next[5] > 80.0 THEN
    r_StateVector_X_Next[5] := 80.0;
END_IF;
IF r_StateVector_X_Next[6] < -60.0 THEN
    r_StateVector_X_Next[6] := -60.0;
ELSIF r_StateVector_X_Next[6] > 60.0 THEN
    r_StateVector_X_Next[6] := 60.0;
END_IF;
IF r_StateVector_X_Next[7] < -40.0 THEN
    r_StateVector_X_Next[7] := -40.0;
ELSIF r_StateVector_X_Next[7] > 250.0 THEN
    r_StateVector_X_Next[7] := 250.0;
END_IF;
IF r_StateVector_X_Next[8] < -4.0 THEN
    r_StateVector_X_Next[8] := -4.0;
ELSIF r_StateVector_X_Next[8] > 10.0 THEN
    r_StateVector_X_Next[8] := 10.0;
END_IF;

(* ============================================================================================== *)
(* PHASE 6: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC, N=8) OPTIMIZATION                    *)
(* Unrolled prediction horizon N=8 with discrete Pontryagin adjoint backward propagation,        *)
(* analytical quadratic cost gradients, and Projected Gradient Descent (PGD) box/rate clamping.  *)
(* ============================================================================================== *)

(* --- 6.1 Initialize Base State at Prediction Step 0 --- *)
r_PredictedStateTrajectory_X[0, 1] := r_StateVector_X_Next[1];
r_PredictedStateTrajectory_X[0, 2] := r_StateVector_X_Next[2];
r_PredictedStateTrajectory_X[0, 3] := r_StateVector_X_Next[3];
r_PredictedStateTrajectory_X[0, 4] := r_StateVector_X_Next[4];
r_PredictedStateTrajectory_X[0, 5] := r_StateVector_X_Next[5];
r_PredictedStateTrajectory_X[0, 6] := r_StateVector_X_Next[6];
r_PredictedStateTrajectory_X[0, 7] := r_StateVector_X_Next[7];
r_PredictedStateTrajectory_X[0, 8] := r_StateVector_X_Next[8];

(* --- Warm-Start Control Trajectory (Shifted Horizon) --- *)
r_PredictedControlTrajectory_U[0, 1] := r_PredictedControlTrajectory_U[1, 1];
r_PredictedControlTrajectory_U[0, 2] := r_PredictedControlTrajectory_U[1, 2];
r_PredictedControlTrajectory_U[0, 3] := r_PredictedControlTrajectory_U[1, 3];
r_PredictedControlTrajectory_U[0, 4] := r_PredictedControlTrajectory_U[1, 4];
r_PredictedControlTrajectory_U[0, 5] := r_PredictedControlTrajectory_U[1, 5];
r_PredictedControlTrajectory_U[0, 6] := r_PredictedControlTrajectory_U[1, 6];
r_PredictedControlTrajectory_U[0, 7] := r_PredictedControlTrajectory_U[1, 7];
r_PredictedControlTrajectory_U[0, 8] := r_PredictedControlTrajectory_U[1, 8];
r_PredictedControlTrajectory_U[1, 1] := r_PredictedControlTrajectory_U[2, 1];
r_PredictedControlTrajectory_U[1, 2] := r_PredictedControlTrajectory_U[2, 2];
r_PredictedControlTrajectory_U[1, 3] := r_PredictedControlTrajectory_U[2, 3];
r_PredictedControlTrajectory_U[1, 4] := r_PredictedControlTrajectory_U[2, 4];
r_PredictedControlTrajectory_U[1, 5] := r_PredictedControlTrajectory_U[2, 5];
r_PredictedControlTrajectory_U[1, 6] := r_PredictedControlTrajectory_U[2, 6];
r_PredictedControlTrajectory_U[1, 7] := r_PredictedControlTrajectory_U[2, 7];
r_PredictedControlTrajectory_U[1, 8] := r_PredictedControlTrajectory_U[2, 8];
r_PredictedControlTrajectory_U[2, 1] := r_PredictedControlTrajectory_U[3, 1];
r_PredictedControlTrajectory_U[2, 2] := r_PredictedControlTrajectory_U[3, 2];
r_PredictedControlTrajectory_U[2, 3] := r_PredictedControlTrajectory_U[3, 3];
r_PredictedControlTrajectory_U[2, 4] := r_PredictedControlTrajectory_U[3, 4];
r_PredictedControlTrajectory_U[2, 5] := r_PredictedControlTrajectory_U[3, 5];
r_PredictedControlTrajectory_U[2, 6] := r_PredictedControlTrajectory_U[3, 6];
r_PredictedControlTrajectory_U[2, 7] := r_PredictedControlTrajectory_U[3, 7];
r_PredictedControlTrajectory_U[2, 8] := r_PredictedControlTrajectory_U[3, 8];
r_PredictedControlTrajectory_U[3, 1] := r_PredictedControlTrajectory_U[4, 1];
r_PredictedControlTrajectory_U[3, 2] := r_PredictedControlTrajectory_U[4, 2];
r_PredictedControlTrajectory_U[3, 3] := r_PredictedControlTrajectory_U[4, 3];
r_PredictedControlTrajectory_U[3, 4] := r_PredictedControlTrajectory_U[4, 4];
r_PredictedControlTrajectory_U[3, 5] := r_PredictedControlTrajectory_U[4, 5];
r_PredictedControlTrajectory_U[3, 6] := r_PredictedControlTrajectory_U[4, 6];
r_PredictedControlTrajectory_U[3, 7] := r_PredictedControlTrajectory_U[4, 7];
r_PredictedControlTrajectory_U[3, 8] := r_PredictedControlTrajectory_U[4, 8];
r_PredictedControlTrajectory_U[4, 1] := r_PredictedControlTrajectory_U[5, 1];
r_PredictedControlTrajectory_U[4, 2] := r_PredictedControlTrajectory_U[5, 2];
r_PredictedControlTrajectory_U[4, 3] := r_PredictedControlTrajectory_U[5, 3];
r_PredictedControlTrajectory_U[4, 4] := r_PredictedControlTrajectory_U[5, 4];
r_PredictedControlTrajectory_U[4, 5] := r_PredictedControlTrajectory_U[5, 5];
r_PredictedControlTrajectory_U[4, 6] := r_PredictedControlTrajectory_U[5, 6];
r_PredictedControlTrajectory_U[4, 7] := r_PredictedControlTrajectory_U[5, 7];
r_PredictedControlTrajectory_U[4, 8] := r_PredictedControlTrajectory_U[5, 8];
r_PredictedControlTrajectory_U[5, 1] := r_PredictedControlTrajectory_U[6, 1];
r_PredictedControlTrajectory_U[5, 2] := r_PredictedControlTrajectory_U[6, 2];
r_PredictedControlTrajectory_U[5, 3] := r_PredictedControlTrajectory_U[6, 3];
r_PredictedControlTrajectory_U[5, 4] := r_PredictedControlTrajectory_U[6, 4];
r_PredictedControlTrajectory_U[5, 5] := r_PredictedControlTrajectory_U[6, 5];
r_PredictedControlTrajectory_U[5, 6] := r_PredictedControlTrajectory_U[6, 6];
r_PredictedControlTrajectory_U[5, 7] := r_PredictedControlTrajectory_U[6, 7];
r_PredictedControlTrajectory_U[5, 8] := r_PredictedControlTrajectory_U[6, 8];
r_PredictedControlTrajectory_U[6, 1] := r_PredictedControlTrajectory_U[7, 1];
r_PredictedControlTrajectory_U[6, 2] := r_PredictedControlTrajectory_U[7, 2];
r_PredictedControlTrajectory_U[6, 3] := r_PredictedControlTrajectory_U[7, 3];
r_PredictedControlTrajectory_U[6, 4] := r_PredictedControlTrajectory_U[7, 4];
r_PredictedControlTrajectory_U[6, 5] := r_PredictedControlTrajectory_U[7, 5];
r_PredictedControlTrajectory_U[6, 6] := r_PredictedControlTrajectory_U[7, 6];
r_PredictedControlTrajectory_U[6, 7] := r_PredictedControlTrajectory_U[7, 7];
r_PredictedControlTrajectory_U[6, 8] := r_PredictedControlTrajectory_U[7, 8];
r_PredictedControlTrajectory_U[7, 1] := 0.0; (* Decay terminal control to zero *)
r_PredictedControlTrajectory_U[7, 2] := 0.0; (* Decay terminal control to zero *)
r_PredictedControlTrajectory_U[7, 3] := 0.0; (* Decay terminal control to zero *)
r_PredictedControlTrajectory_U[7, 4] := 0.0; (* Decay terminal control to zero *)
r_PredictedControlTrajectory_U[7, 5] := 0.0; (* Decay terminal control to zero *)
r_PredictedControlTrajectory_U[7, 6] := 0.0; (* Decay terminal control to zero *)
r_PredictedControlTrajectory_U[7, 7] := 0.0; (* Decay terminal control to zero *)
r_PredictedControlTrajectory_U[7, 8] := 0.0; (* Decay terminal control to zero *)

(* --- 6.2 Projected Gradient Descent (PGD) Optimization Iterations --- *)
FOR di_LoopIndex_k := 1 TO di_PGD_MaxIterations DO
    (* Forward State Propagation: X[k+1] = A * X[k] + B * U[k] *)
    (* Step 0 -> 1 *)
    r_PredictedStateTrajectory_X[1, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[0, 8]));

    (* Step 1 -> 2 *)
    r_PredictedStateTrajectory_X[2, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[1, 8]));

    (* Step 2 -> 3 *)
    r_PredictedStateTrajectory_X[3, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[2, 8]));

    (* Step 3 -> 4 *)
    r_PredictedStateTrajectory_X[4, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[3, 8]));

    (* Step 4 -> 5 *)
    r_PredictedStateTrajectory_X[5, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[4, 8]));

    (* Step 5 -> 6 *)
    r_PredictedStateTrajectory_X[6, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[5, 8]));

    (* Step 6 -> 7 *)
    r_PredictedStateTrajectory_X[7, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[6, 8]));

    (* Step 7 -> 8 *)
    r_PredictedStateTrajectory_X[8, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[7, 8]));

    (* Compute Total Quadratic Objective Cost J *)
    r_MPC_ObjectiveCost_Current := 0.0;
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[0, 1] * r_PredictedStateTrajectory_X[0, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[0, 2] * r_PredictedStateTrajectory_X[0, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[0, 3] * r_PredictedStateTrajectory_X[0, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[0, 4] * r_PredictedStateTrajectory_X[0, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[0, 5] * r_PredictedStateTrajectory_X[0, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[0, 6] * r_PredictedStateTrajectory_X[0, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[0, 7] * r_PredictedStateTrajectory_X[0, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[0, 8] * r_PredictedStateTrajectory_X[0, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[0, 1] * r_PredictedControlTrajectory_U[0, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[0, 2] * r_PredictedControlTrajectory_U[0, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[0, 3] * r_PredictedControlTrajectory_U[0, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[0, 4] * r_PredictedControlTrajectory_U[0, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[0, 5] * r_PredictedControlTrajectory_U[0, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[0, 6] * r_PredictedControlTrajectory_U[0, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[0, 7] * r_PredictedControlTrajectory_U[0, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[0, 8] * r_PredictedControlTrajectory_U[0, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[1, 1] * r_PredictedStateTrajectory_X[1, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[1, 2] * r_PredictedStateTrajectory_X[1, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[1, 3] * r_PredictedStateTrajectory_X[1, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[1, 4] * r_PredictedStateTrajectory_X[1, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[1, 5] * r_PredictedStateTrajectory_X[1, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[1, 6] * r_PredictedStateTrajectory_X[1, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[1, 7] * r_PredictedStateTrajectory_X[1, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[1, 8] * r_PredictedStateTrajectory_X[1, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[1, 1] * r_PredictedControlTrajectory_U[1, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[1, 2] * r_PredictedControlTrajectory_U[1, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[1, 3] * r_PredictedControlTrajectory_U[1, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[1, 4] * r_PredictedControlTrajectory_U[1, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[1, 5] * r_PredictedControlTrajectory_U[1, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[1, 6] * r_PredictedControlTrajectory_U[1, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[1, 7] * r_PredictedControlTrajectory_U[1, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[1, 8] * r_PredictedControlTrajectory_U[1, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[2, 1] * r_PredictedStateTrajectory_X[2, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[2, 2] * r_PredictedStateTrajectory_X[2, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[2, 3] * r_PredictedStateTrajectory_X[2, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[2, 4] * r_PredictedStateTrajectory_X[2, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[2, 5] * r_PredictedStateTrajectory_X[2, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[2, 6] * r_PredictedStateTrajectory_X[2, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[2, 7] * r_PredictedStateTrajectory_X[2, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[2, 8] * r_PredictedStateTrajectory_X[2, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[2, 1] * r_PredictedControlTrajectory_U[2, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[2, 2] * r_PredictedControlTrajectory_U[2, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[2, 3] * r_PredictedControlTrajectory_U[2, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[2, 4] * r_PredictedControlTrajectory_U[2, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[2, 5] * r_PredictedControlTrajectory_U[2, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[2, 6] * r_PredictedControlTrajectory_U[2, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[2, 7] * r_PredictedControlTrajectory_U[2, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[2, 8] * r_PredictedControlTrajectory_U[2, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[3, 1] * r_PredictedStateTrajectory_X[3, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[3, 2] * r_PredictedStateTrajectory_X[3, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[3, 3] * r_PredictedStateTrajectory_X[3, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[3, 4] * r_PredictedStateTrajectory_X[3, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[3, 5] * r_PredictedStateTrajectory_X[3, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[3, 6] * r_PredictedStateTrajectory_X[3, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[3, 7] * r_PredictedStateTrajectory_X[3, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[3, 8] * r_PredictedStateTrajectory_X[3, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[3, 1] * r_PredictedControlTrajectory_U[3, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[3, 2] * r_PredictedControlTrajectory_U[3, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[3, 3] * r_PredictedControlTrajectory_U[3, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[3, 4] * r_PredictedControlTrajectory_U[3, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[3, 5] * r_PredictedControlTrajectory_U[3, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[3, 6] * r_PredictedControlTrajectory_U[3, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[3, 7] * r_PredictedControlTrajectory_U[3, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[3, 8] * r_PredictedControlTrajectory_U[3, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[4, 1] * r_PredictedStateTrajectory_X[4, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[4, 2] * r_PredictedStateTrajectory_X[4, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[4, 3] * r_PredictedStateTrajectory_X[4, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[4, 4] * r_PredictedStateTrajectory_X[4, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[4, 5] * r_PredictedStateTrajectory_X[4, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[4, 6] * r_PredictedStateTrajectory_X[4, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[4, 7] * r_PredictedStateTrajectory_X[4, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[4, 8] * r_PredictedStateTrajectory_X[4, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[4, 1] * r_PredictedControlTrajectory_U[4, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[4, 2] * r_PredictedControlTrajectory_U[4, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[4, 3] * r_PredictedControlTrajectory_U[4, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[4, 4] * r_PredictedControlTrajectory_U[4, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[4, 5] * r_PredictedControlTrajectory_U[4, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[4, 6] * r_PredictedControlTrajectory_U[4, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[4, 7] * r_PredictedControlTrajectory_U[4, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[4, 8] * r_PredictedControlTrajectory_U[4, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[5, 1] * r_PredictedStateTrajectory_X[5, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[5, 2] * r_PredictedStateTrajectory_X[5, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[5, 3] * r_PredictedStateTrajectory_X[5, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[5, 4] * r_PredictedStateTrajectory_X[5, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[5, 5] * r_PredictedStateTrajectory_X[5, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[5, 6] * r_PredictedStateTrajectory_X[5, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[5, 7] * r_PredictedStateTrajectory_X[5, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[5, 8] * r_PredictedStateTrajectory_X[5, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[5, 1] * r_PredictedControlTrajectory_U[5, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[5, 2] * r_PredictedControlTrajectory_U[5, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[5, 3] * r_PredictedControlTrajectory_U[5, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[5, 4] * r_PredictedControlTrajectory_U[5, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[5, 5] * r_PredictedControlTrajectory_U[5, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[5, 6] * r_PredictedControlTrajectory_U[5, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[5, 7] * r_PredictedControlTrajectory_U[5, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[5, 8] * r_PredictedControlTrajectory_U[5, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[6, 1] * r_PredictedStateTrajectory_X[6, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[6, 2] * r_PredictedStateTrajectory_X[6, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[6, 3] * r_PredictedStateTrajectory_X[6, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[6, 4] * r_PredictedStateTrajectory_X[6, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[6, 5] * r_PredictedStateTrajectory_X[6, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[6, 6] * r_PredictedStateTrajectory_X[6, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[6, 7] * r_PredictedStateTrajectory_X[6, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[6, 8] * r_PredictedStateTrajectory_X[6, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[6, 1] * r_PredictedControlTrajectory_U[6, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[6, 2] * r_PredictedControlTrajectory_U[6, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[6, 3] * r_PredictedControlTrajectory_U[6, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[6, 4] * r_PredictedControlTrajectory_U[6, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[6, 5] * r_PredictedControlTrajectory_U[6, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[6, 6] * r_PredictedControlTrajectory_U[6, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[6, 7] * r_PredictedControlTrajectory_U[6, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[6, 8] * r_PredictedControlTrajectory_U[6, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[7, 1] * r_PredictedStateTrajectory_X[7, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[7, 2] * r_PredictedStateTrajectory_X[7, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[7, 3] * r_PredictedStateTrajectory_X[7, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[7, 4] * r_PredictedStateTrajectory_X[7, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[7, 5] * r_PredictedStateTrajectory_X[7, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[7, 6] * r_PredictedStateTrajectory_X[7, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[7, 7] * r_PredictedStateTrajectory_X[7, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[7, 8] * r_PredictedStateTrajectory_X[7, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[7, 1] * r_PredictedControlTrajectory_U[7, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[7, 2] * r_PredictedControlTrajectory_U[7, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[7, 3] * r_PredictedControlTrajectory_U[7, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[7, 4] * r_PredictedControlTrajectory_U[7, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[7, 5] * r_PredictedControlTrajectory_U[7, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[7, 6] * r_PredictedControlTrajectory_U[7, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[7, 7] * r_PredictedControlTrajectory_U[7, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[7, 8] * r_PredictedControlTrajectory_U[7, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[8, 1] * r_PredictedStateTrajectory_X[8, 1] * p_TerminalCostDiagonal_P[1]) + (r_PredictedStateTrajectory_X[8, 2] * r_PredictedStateTrajectory_X[8, 2] * p_TerminalCostDiagonal_P[2]) + (r_PredictedStateTrajectory_X[8, 3] * r_PredictedStateTrajectory_X[8, 3] * p_TerminalCostDiagonal_P[3]) + (r_PredictedStateTrajectory_X[8, 4] * r_PredictedStateTrajectory_X[8, 4] * p_TerminalCostDiagonal_P[4]) + (r_PredictedStateTrajectory_X[8, 5] * r_PredictedStateTrajectory_X[8, 5] * p_TerminalCostDiagonal_P[5]) + (r_PredictedStateTrajectory_X[8, 6] * r_PredictedStateTrajectory_X[8, 6] * p_TerminalCostDiagonal_P[6]) + (r_PredictedStateTrajectory_X[8, 7] * r_PredictedStateTrajectory_X[8, 7] * p_TerminalCostDiagonal_P[7]) + (r_PredictedStateTrajectory_X[8, 8] * r_PredictedStateTrajectory_X[8, 8] * p_TerminalCostDiagonal_P[8]));

    (* Backward Adjoint Costate Propagation: Lambda[8] = P * X[8], Lambda[k] = A^T * Lambda[k+1] + Q * X[k] *)
    r_AdjointCostate_Lambda[8, 1] := p_TerminalCostDiagonal_P[1] * r_PredictedStateTrajectory_X[8, 1];
    r_AdjointCostate_Lambda[8, 2] := p_TerminalCostDiagonal_P[2] * r_PredictedStateTrajectory_X[8, 2];
    r_AdjointCostate_Lambda[8, 3] := p_TerminalCostDiagonal_P[3] * r_PredictedStateTrajectory_X[8, 3];
    r_AdjointCostate_Lambda[8, 4] := p_TerminalCostDiagonal_P[4] * r_PredictedStateTrajectory_X[8, 4];
    r_AdjointCostate_Lambda[8, 5] := p_TerminalCostDiagonal_P[5] * r_PredictedStateTrajectory_X[8, 5];
    r_AdjointCostate_Lambda[8, 6] := p_TerminalCostDiagonal_P[6] * r_PredictedStateTrajectory_X[8, 6];
    r_AdjointCostate_Lambda[8, 7] := p_TerminalCostDiagonal_P[7] * r_PredictedStateTrajectory_X[8, 7];
    r_AdjointCostate_Lambda[8, 8] := p_TerminalCostDiagonal_P[8] * r_PredictedStateTrajectory_X[8, 8];

    (* Step 7 Adjoint *)
    r_AdjointCostate_Lambda[7, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[7, 1]);
    r_AdjointCostate_Lambda[7, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[7, 2]);
    r_AdjointCostate_Lambda[7, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[7, 3]);
    r_AdjointCostate_Lambda[7, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[7, 4]);
    r_AdjointCostate_Lambda[7, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[7, 5]);
    r_AdjointCostate_Lambda[7, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[7, 6]);
    r_AdjointCostate_Lambda[7, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[7, 7]);
    r_AdjointCostate_Lambda[7, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[7, 8]);

    (* Step 6 Adjoint *)
    r_AdjointCostate_Lambda[6, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[6, 1]);
    r_AdjointCostate_Lambda[6, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[6, 2]);
    r_AdjointCostate_Lambda[6, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[6, 3]);
    r_AdjointCostate_Lambda[6, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[6, 4]);
    r_AdjointCostate_Lambda[6, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[6, 5]);
    r_AdjointCostate_Lambda[6, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[6, 6]);
    r_AdjointCostate_Lambda[6, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[6, 7]);
    r_AdjointCostate_Lambda[6, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[6, 8]);

    (* Step 5 Adjoint *)
    r_AdjointCostate_Lambda[5, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[5, 1]);
    r_AdjointCostate_Lambda[5, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[5, 2]);
    r_AdjointCostate_Lambda[5, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[5, 3]);
    r_AdjointCostate_Lambda[5, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[5, 4]);
    r_AdjointCostate_Lambda[5, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[5, 5]);
    r_AdjointCostate_Lambda[5, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[5, 6]);
    r_AdjointCostate_Lambda[5, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[5, 7]);
    r_AdjointCostate_Lambda[5, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[5, 8]);

    (* Step 4 Adjoint *)
    r_AdjointCostate_Lambda[4, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[4, 1]);
    r_AdjointCostate_Lambda[4, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[4, 2]);
    r_AdjointCostate_Lambda[4, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[4, 3]);
    r_AdjointCostate_Lambda[4, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[4, 4]);
    r_AdjointCostate_Lambda[4, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[4, 5]);
    r_AdjointCostate_Lambda[4, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[4, 6]);
    r_AdjointCostate_Lambda[4, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[4, 7]);
    r_AdjointCostate_Lambda[4, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[4, 8]);

    (* Step 3 Adjoint *)
    r_AdjointCostate_Lambda[3, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[3, 1]);
    r_AdjointCostate_Lambda[3, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[3, 2]);
    r_AdjointCostate_Lambda[3, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[3, 3]);
    r_AdjointCostate_Lambda[3, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[3, 4]);
    r_AdjointCostate_Lambda[3, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[3, 5]);
    r_AdjointCostate_Lambda[3, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[3, 6]);
    r_AdjointCostate_Lambda[3, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[3, 7]);
    r_AdjointCostate_Lambda[3, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[3, 8]);

    (* Step 2 Adjoint *)
    r_AdjointCostate_Lambda[2, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[2, 1]);
    r_AdjointCostate_Lambda[2, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[2, 2]);
    r_AdjointCostate_Lambda[2, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[2, 3]);
    r_AdjointCostate_Lambda[2, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[2, 4]);
    r_AdjointCostate_Lambda[2, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[2, 5]);
    r_AdjointCostate_Lambda[2, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[2, 6]);
    r_AdjointCostate_Lambda[2, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[2, 7]);
    r_AdjointCostate_Lambda[2, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[2, 8]);

    (* Step 1 Adjoint *)
    r_AdjointCostate_Lambda[1, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[1, 1]);
    r_AdjointCostate_Lambda[1, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[1, 2]);
    r_AdjointCostate_Lambda[1, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[1, 3]);
    r_AdjointCostate_Lambda[1, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[1, 4]);
    r_AdjointCostate_Lambda[1, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[1, 5]);
    r_AdjointCostate_Lambda[1, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[1, 6]);
    r_AdjointCostate_Lambda[1, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[1, 7]);
    r_AdjointCostate_Lambda[1, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[1, 8]);

    (* Step 0 Adjoint *)
    r_AdjointCostate_Lambda[0, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[0, 1]);
    r_AdjointCostate_Lambda[0, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[0, 2]);
    r_AdjointCostate_Lambda[0, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[0, 3]);
    r_AdjointCostate_Lambda[0, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[0, 4]);
    r_AdjointCostate_Lambda[0, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[0, 5]);
    r_AdjointCostate_Lambda[0, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[0, 6]);
    r_AdjointCostate_Lambda[0, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[0, 7]);
    r_AdjointCostate_Lambda[0, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[0, 8]);

    (* Analytical Cost Gradient Evaluation: GradU[k] = R * U[k] + B^T * Lambda[k+1] *)
    r_ControlGradient_GradU[0, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[0, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[0, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[0, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[0, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[0, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[0, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[0, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[0, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[1, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[1, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[1, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[1, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[1, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[1, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[1, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[1, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[1, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[2, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[2, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[2, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[2, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[2, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[2, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[2, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[2, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[2, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[3, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[3, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[3, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[3, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[3, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[3, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[3, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[3, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[3, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[4, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[4, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[4, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[4, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[4, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[4, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[4, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[4, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[4, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[5, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[5, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[5, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[5, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[5, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[5, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[5, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[5, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[5, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[6, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[6, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[6, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[6, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[6, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[6, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[6, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[6, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[6, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[7, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[7, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[7, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[7, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[7, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[7, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[7, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[7, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[7, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[8, 8]));

    (* Projected Gradient Descent Update with Box Constraints & Slew Rate Limits *)
    (* U[0, 1] update *)
    r_PredictedControlTrajectory_U[0, 1] := r_PredictedControlTrajectory_U[0, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 1]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[0, 1] < r_ActuatorLowerSaturation_UMin[1] THEN
        r_PredictedControlTrajectory_U[0, 1] := r_ActuatorLowerSaturation_UMin[1];
    ELSIF r_PredictedControlTrajectory_U[0, 1] > r_ActuatorUpperSaturation_UMax[1] THEN
        r_PredictedControlTrajectory_U[0, 1] := r_ActuatorUpperSaturation_UMax[1];
    END_IF;
    (* U[0, 2] update *)
    r_PredictedControlTrajectory_U[0, 2] := r_PredictedControlTrajectory_U[0, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 2]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[0, 2] < r_ActuatorLowerSaturation_UMin[2] THEN
        r_PredictedControlTrajectory_U[0, 2] := r_ActuatorLowerSaturation_UMin[2];
    ELSIF r_PredictedControlTrajectory_U[0, 2] > r_ActuatorUpperSaturation_UMax[2] THEN
        r_PredictedControlTrajectory_U[0, 2] := r_ActuatorUpperSaturation_UMax[2];
    END_IF;
    (* U[0, 3] update *)
    r_PredictedControlTrajectory_U[0, 3] := r_PredictedControlTrajectory_U[0, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 3]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[0, 3] < r_ActuatorLowerSaturation_UMin[3] THEN
        r_PredictedControlTrajectory_U[0, 3] := r_ActuatorLowerSaturation_UMin[3];
    ELSIF r_PredictedControlTrajectory_U[0, 3] > r_ActuatorUpperSaturation_UMax[3] THEN
        r_PredictedControlTrajectory_U[0, 3] := r_ActuatorUpperSaturation_UMax[3];
    END_IF;
    (* U[0, 4] update *)
    r_PredictedControlTrajectory_U[0, 4] := r_PredictedControlTrajectory_U[0, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 4]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[0, 4] < r_ActuatorLowerSaturation_UMin[4] THEN
        r_PredictedControlTrajectory_U[0, 4] := r_ActuatorLowerSaturation_UMin[4];
    ELSIF r_PredictedControlTrajectory_U[0, 4] > r_ActuatorUpperSaturation_UMax[4] THEN
        r_PredictedControlTrajectory_U[0, 4] := r_ActuatorUpperSaturation_UMax[4];
    END_IF;
    (* U[0, 5] update *)
    r_PredictedControlTrajectory_U[0, 5] := r_PredictedControlTrajectory_U[0, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 5]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[0, 5] < r_ActuatorLowerSaturation_UMin[5] THEN
        r_PredictedControlTrajectory_U[0, 5] := r_ActuatorLowerSaturation_UMin[5];
    ELSIF r_PredictedControlTrajectory_U[0, 5] > r_ActuatorUpperSaturation_UMax[5] THEN
        r_PredictedControlTrajectory_U[0, 5] := r_ActuatorUpperSaturation_UMax[5];
    END_IF;
    (* U[0, 6] update *)
    r_PredictedControlTrajectory_U[0, 6] := r_PredictedControlTrajectory_U[0, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 6]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[0, 6] < r_ActuatorLowerSaturation_UMin[6] THEN
        r_PredictedControlTrajectory_U[0, 6] := r_ActuatorLowerSaturation_UMin[6];
    ELSIF r_PredictedControlTrajectory_U[0, 6] > r_ActuatorUpperSaturation_UMax[6] THEN
        r_PredictedControlTrajectory_U[0, 6] := r_ActuatorUpperSaturation_UMax[6];
    END_IF;
    (* U[0, 7] update *)
    r_PredictedControlTrajectory_U[0, 7] := r_PredictedControlTrajectory_U[0, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 7]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[0, 7] < r_ActuatorLowerSaturation_UMin[7] THEN
        r_PredictedControlTrajectory_U[0, 7] := r_ActuatorLowerSaturation_UMin[7];
    ELSIF r_PredictedControlTrajectory_U[0, 7] > r_ActuatorUpperSaturation_UMax[7] THEN
        r_PredictedControlTrajectory_U[0, 7] := r_ActuatorUpperSaturation_UMax[7];
    END_IF;
    (* U[0, 8] update *)
    r_PredictedControlTrajectory_U[0, 8] := r_PredictedControlTrajectory_U[0, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 8]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[0, 8] < r_ActuatorLowerSaturation_UMin[8] THEN
        r_PredictedControlTrajectory_U[0, 8] := r_ActuatorLowerSaturation_UMin[8];
    ELSIF r_PredictedControlTrajectory_U[0, 8] > r_ActuatorUpperSaturation_UMax[8] THEN
        r_PredictedControlTrajectory_U[0, 8] := r_ActuatorUpperSaturation_UMax[8];
    END_IF;

    (* U[1, 1] update *)
    r_PredictedControlTrajectory_U[1, 1] := r_PredictedControlTrajectory_U[1, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 1]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[1, 1] < r_ActuatorLowerSaturation_UMin[1] THEN
        r_PredictedControlTrajectory_U[1, 1] := r_ActuatorLowerSaturation_UMin[1];
    ELSIF r_PredictedControlTrajectory_U[1, 1] > r_ActuatorUpperSaturation_UMax[1] THEN
        r_PredictedControlTrajectory_U[1, 1] := r_ActuatorUpperSaturation_UMax[1];
    END_IF;
    (* U[1, 2] update *)
    r_PredictedControlTrajectory_U[1, 2] := r_PredictedControlTrajectory_U[1, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 2]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[1, 2] < r_ActuatorLowerSaturation_UMin[2] THEN
        r_PredictedControlTrajectory_U[1, 2] := r_ActuatorLowerSaturation_UMin[2];
    ELSIF r_PredictedControlTrajectory_U[1, 2] > r_ActuatorUpperSaturation_UMax[2] THEN
        r_PredictedControlTrajectory_U[1, 2] := r_ActuatorUpperSaturation_UMax[2];
    END_IF;
    (* U[1, 3] update *)
    r_PredictedControlTrajectory_U[1, 3] := r_PredictedControlTrajectory_U[1, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 3]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[1, 3] < r_ActuatorLowerSaturation_UMin[3] THEN
        r_PredictedControlTrajectory_U[1, 3] := r_ActuatorLowerSaturation_UMin[3];
    ELSIF r_PredictedControlTrajectory_U[1, 3] > r_ActuatorUpperSaturation_UMax[3] THEN
        r_PredictedControlTrajectory_U[1, 3] := r_ActuatorUpperSaturation_UMax[3];
    END_IF;
    (* U[1, 4] update *)
    r_PredictedControlTrajectory_U[1, 4] := r_PredictedControlTrajectory_U[1, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 4]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[1, 4] < r_ActuatorLowerSaturation_UMin[4] THEN
        r_PredictedControlTrajectory_U[1, 4] := r_ActuatorLowerSaturation_UMin[4];
    ELSIF r_PredictedControlTrajectory_U[1, 4] > r_ActuatorUpperSaturation_UMax[4] THEN
        r_PredictedControlTrajectory_U[1, 4] := r_ActuatorUpperSaturation_UMax[4];
    END_IF;
    (* U[1, 5] update *)
    r_PredictedControlTrajectory_U[1, 5] := r_PredictedControlTrajectory_U[1, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 5]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[1, 5] < r_ActuatorLowerSaturation_UMin[5] THEN
        r_PredictedControlTrajectory_U[1, 5] := r_ActuatorLowerSaturation_UMin[5];
    ELSIF r_PredictedControlTrajectory_U[1, 5] > r_ActuatorUpperSaturation_UMax[5] THEN
        r_PredictedControlTrajectory_U[1, 5] := r_ActuatorUpperSaturation_UMax[5];
    END_IF;
    (* U[1, 6] update *)
    r_PredictedControlTrajectory_U[1, 6] := r_PredictedControlTrajectory_U[1, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 6]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[1, 6] < r_ActuatorLowerSaturation_UMin[6] THEN
        r_PredictedControlTrajectory_U[1, 6] := r_ActuatorLowerSaturation_UMin[6];
    ELSIF r_PredictedControlTrajectory_U[1, 6] > r_ActuatorUpperSaturation_UMax[6] THEN
        r_PredictedControlTrajectory_U[1, 6] := r_ActuatorUpperSaturation_UMax[6];
    END_IF;
    (* U[1, 7] update *)
    r_PredictedControlTrajectory_U[1, 7] := r_PredictedControlTrajectory_U[1, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 7]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[1, 7] < r_ActuatorLowerSaturation_UMin[7] THEN
        r_PredictedControlTrajectory_U[1, 7] := r_ActuatorLowerSaturation_UMin[7];
    ELSIF r_PredictedControlTrajectory_U[1, 7] > r_ActuatorUpperSaturation_UMax[7] THEN
        r_PredictedControlTrajectory_U[1, 7] := r_ActuatorUpperSaturation_UMax[7];
    END_IF;
    (* U[1, 8] update *)
    r_PredictedControlTrajectory_U[1, 8] := r_PredictedControlTrajectory_U[1, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 8]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[1, 8] < r_ActuatorLowerSaturation_UMin[8] THEN
        r_PredictedControlTrajectory_U[1, 8] := r_ActuatorLowerSaturation_UMin[8];
    ELSIF r_PredictedControlTrajectory_U[1, 8] > r_ActuatorUpperSaturation_UMax[8] THEN
        r_PredictedControlTrajectory_U[1, 8] := r_ActuatorUpperSaturation_UMax[8];
    END_IF;

    (* U[2, 1] update *)
    r_PredictedControlTrajectory_U[2, 1] := r_PredictedControlTrajectory_U[2, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 1]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[2, 1] < r_ActuatorLowerSaturation_UMin[1] THEN
        r_PredictedControlTrajectory_U[2, 1] := r_ActuatorLowerSaturation_UMin[1];
    ELSIF r_PredictedControlTrajectory_U[2, 1] > r_ActuatorUpperSaturation_UMax[1] THEN
        r_PredictedControlTrajectory_U[2, 1] := r_ActuatorUpperSaturation_UMax[1];
    END_IF;
    (* U[2, 2] update *)
    r_PredictedControlTrajectory_U[2, 2] := r_PredictedControlTrajectory_U[2, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 2]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[2, 2] < r_ActuatorLowerSaturation_UMin[2] THEN
        r_PredictedControlTrajectory_U[2, 2] := r_ActuatorLowerSaturation_UMin[2];
    ELSIF r_PredictedControlTrajectory_U[2, 2] > r_ActuatorUpperSaturation_UMax[2] THEN
        r_PredictedControlTrajectory_U[2, 2] := r_ActuatorUpperSaturation_UMax[2];
    END_IF;
    (* U[2, 3] update *)
    r_PredictedControlTrajectory_U[2, 3] := r_PredictedControlTrajectory_U[2, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 3]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[2, 3] < r_ActuatorLowerSaturation_UMin[3] THEN
        r_PredictedControlTrajectory_U[2, 3] := r_ActuatorLowerSaturation_UMin[3];
    ELSIF r_PredictedControlTrajectory_U[2, 3] > r_ActuatorUpperSaturation_UMax[3] THEN
        r_PredictedControlTrajectory_U[2, 3] := r_ActuatorUpperSaturation_UMax[3];
    END_IF;
    (* U[2, 4] update *)
    r_PredictedControlTrajectory_U[2, 4] := r_PredictedControlTrajectory_U[2, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 4]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[2, 4] < r_ActuatorLowerSaturation_UMin[4] THEN
        r_PredictedControlTrajectory_U[2, 4] := r_ActuatorLowerSaturation_UMin[4];
    ELSIF r_PredictedControlTrajectory_U[2, 4] > r_ActuatorUpperSaturation_UMax[4] THEN
        r_PredictedControlTrajectory_U[2, 4] := r_ActuatorUpperSaturation_UMax[4];
    END_IF;
    (* U[2, 5] update *)
    r_PredictedControlTrajectory_U[2, 5] := r_PredictedControlTrajectory_U[2, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 5]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[2, 5] < r_ActuatorLowerSaturation_UMin[5] THEN
        r_PredictedControlTrajectory_U[2, 5] := r_ActuatorLowerSaturation_UMin[5];
    ELSIF r_PredictedControlTrajectory_U[2, 5] > r_ActuatorUpperSaturation_UMax[5] THEN
        r_PredictedControlTrajectory_U[2, 5] := r_ActuatorUpperSaturation_UMax[5];
    END_IF;
    (* U[2, 6] update *)
    r_PredictedControlTrajectory_U[2, 6] := r_PredictedControlTrajectory_U[2, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 6]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[2, 6] < r_ActuatorLowerSaturation_UMin[6] THEN
        r_PredictedControlTrajectory_U[2, 6] := r_ActuatorLowerSaturation_UMin[6];
    ELSIF r_PredictedControlTrajectory_U[2, 6] > r_ActuatorUpperSaturation_UMax[6] THEN
        r_PredictedControlTrajectory_U[2, 6] := r_ActuatorUpperSaturation_UMax[6];
    END_IF;
    (* U[2, 7] update *)
    r_PredictedControlTrajectory_U[2, 7] := r_PredictedControlTrajectory_U[2, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 7]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[2, 7] < r_ActuatorLowerSaturation_UMin[7] THEN
        r_PredictedControlTrajectory_U[2, 7] := r_ActuatorLowerSaturation_UMin[7];
    ELSIF r_PredictedControlTrajectory_U[2, 7] > r_ActuatorUpperSaturation_UMax[7] THEN
        r_PredictedControlTrajectory_U[2, 7] := r_ActuatorUpperSaturation_UMax[7];
    END_IF;
    (* U[2, 8] update *)
    r_PredictedControlTrajectory_U[2, 8] := r_PredictedControlTrajectory_U[2, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 8]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[2, 8] < r_ActuatorLowerSaturation_UMin[8] THEN
        r_PredictedControlTrajectory_U[2, 8] := r_ActuatorLowerSaturation_UMin[8];
    ELSIF r_PredictedControlTrajectory_U[2, 8] > r_ActuatorUpperSaturation_UMax[8] THEN
        r_PredictedControlTrajectory_U[2, 8] := r_ActuatorUpperSaturation_UMax[8];
    END_IF;

    (* U[3, 1] update *)
    r_PredictedControlTrajectory_U[3, 1] := r_PredictedControlTrajectory_U[3, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 1]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[3, 1] < r_ActuatorLowerSaturation_UMin[1] THEN
        r_PredictedControlTrajectory_U[3, 1] := r_ActuatorLowerSaturation_UMin[1];
    ELSIF r_PredictedControlTrajectory_U[3, 1] > r_ActuatorUpperSaturation_UMax[1] THEN
        r_PredictedControlTrajectory_U[3, 1] := r_ActuatorUpperSaturation_UMax[1];
    END_IF;
    (* U[3, 2] update *)
    r_PredictedControlTrajectory_U[3, 2] := r_PredictedControlTrajectory_U[3, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 2]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[3, 2] < r_ActuatorLowerSaturation_UMin[2] THEN
        r_PredictedControlTrajectory_U[3, 2] := r_ActuatorLowerSaturation_UMin[2];
    ELSIF r_PredictedControlTrajectory_U[3, 2] > r_ActuatorUpperSaturation_UMax[2] THEN
        r_PredictedControlTrajectory_U[3, 2] := r_ActuatorUpperSaturation_UMax[2];
    END_IF;
    (* U[3, 3] update *)
    r_PredictedControlTrajectory_U[3, 3] := r_PredictedControlTrajectory_U[3, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 3]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[3, 3] < r_ActuatorLowerSaturation_UMin[3] THEN
        r_PredictedControlTrajectory_U[3, 3] := r_ActuatorLowerSaturation_UMin[3];
    ELSIF r_PredictedControlTrajectory_U[3, 3] > r_ActuatorUpperSaturation_UMax[3] THEN
        r_PredictedControlTrajectory_U[3, 3] := r_ActuatorUpperSaturation_UMax[3];
    END_IF;
    (* U[3, 4] update *)
    r_PredictedControlTrajectory_U[3, 4] := r_PredictedControlTrajectory_U[3, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 4]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[3, 4] < r_ActuatorLowerSaturation_UMin[4] THEN
        r_PredictedControlTrajectory_U[3, 4] := r_ActuatorLowerSaturation_UMin[4];
    ELSIF r_PredictedControlTrajectory_U[3, 4] > r_ActuatorUpperSaturation_UMax[4] THEN
        r_PredictedControlTrajectory_U[3, 4] := r_ActuatorUpperSaturation_UMax[4];
    END_IF;
    (* U[3, 5] update *)
    r_PredictedControlTrajectory_U[3, 5] := r_PredictedControlTrajectory_U[3, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 5]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[3, 5] < r_ActuatorLowerSaturation_UMin[5] THEN
        r_PredictedControlTrajectory_U[3, 5] := r_ActuatorLowerSaturation_UMin[5];
    ELSIF r_PredictedControlTrajectory_U[3, 5] > r_ActuatorUpperSaturation_UMax[5] THEN
        r_PredictedControlTrajectory_U[3, 5] := r_ActuatorUpperSaturation_UMax[5];
    END_IF;
    (* U[3, 6] update *)
    r_PredictedControlTrajectory_U[3, 6] := r_PredictedControlTrajectory_U[3, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 6]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[3, 6] < r_ActuatorLowerSaturation_UMin[6] THEN
        r_PredictedControlTrajectory_U[3, 6] := r_ActuatorLowerSaturation_UMin[6];
    ELSIF r_PredictedControlTrajectory_U[3, 6] > r_ActuatorUpperSaturation_UMax[6] THEN
        r_PredictedControlTrajectory_U[3, 6] := r_ActuatorUpperSaturation_UMax[6];
    END_IF;
    (* U[3, 7] update *)
    r_PredictedControlTrajectory_U[3, 7] := r_PredictedControlTrajectory_U[3, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 7]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[3, 7] < r_ActuatorLowerSaturation_UMin[7] THEN
        r_PredictedControlTrajectory_U[3, 7] := r_ActuatorLowerSaturation_UMin[7];
    ELSIF r_PredictedControlTrajectory_U[3, 7] > r_ActuatorUpperSaturation_UMax[7] THEN
        r_PredictedControlTrajectory_U[3, 7] := r_ActuatorUpperSaturation_UMax[7];
    END_IF;
    (* U[3, 8] update *)
    r_PredictedControlTrajectory_U[3, 8] := r_PredictedControlTrajectory_U[3, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 8]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[3, 8] < r_ActuatorLowerSaturation_UMin[8] THEN
        r_PredictedControlTrajectory_U[3, 8] := r_ActuatorLowerSaturation_UMin[8];
    ELSIF r_PredictedControlTrajectory_U[3, 8] > r_ActuatorUpperSaturation_UMax[8] THEN
        r_PredictedControlTrajectory_U[3, 8] := r_ActuatorUpperSaturation_UMax[8];
    END_IF;

    (* U[4, 1] update *)
    r_PredictedControlTrajectory_U[4, 1] := r_PredictedControlTrajectory_U[4, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 1]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[4, 1] < r_ActuatorLowerSaturation_UMin[1] THEN
        r_PredictedControlTrajectory_U[4, 1] := r_ActuatorLowerSaturation_UMin[1];
    ELSIF r_PredictedControlTrajectory_U[4, 1] > r_ActuatorUpperSaturation_UMax[1] THEN
        r_PredictedControlTrajectory_U[4, 1] := r_ActuatorUpperSaturation_UMax[1];
    END_IF;
    (* U[4, 2] update *)
    r_PredictedControlTrajectory_U[4, 2] := r_PredictedControlTrajectory_U[4, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 2]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[4, 2] < r_ActuatorLowerSaturation_UMin[2] THEN
        r_PredictedControlTrajectory_U[4, 2] := r_ActuatorLowerSaturation_UMin[2];
    ELSIF r_PredictedControlTrajectory_U[4, 2] > r_ActuatorUpperSaturation_UMax[2] THEN
        r_PredictedControlTrajectory_U[4, 2] := r_ActuatorUpperSaturation_UMax[2];
    END_IF;
    (* U[4, 3] update *)
    r_PredictedControlTrajectory_U[4, 3] := r_PredictedControlTrajectory_U[4, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 3]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[4, 3] < r_ActuatorLowerSaturation_UMin[3] THEN
        r_PredictedControlTrajectory_U[4, 3] := r_ActuatorLowerSaturation_UMin[3];
    ELSIF r_PredictedControlTrajectory_U[4, 3] > r_ActuatorUpperSaturation_UMax[3] THEN
        r_PredictedControlTrajectory_U[4, 3] := r_ActuatorUpperSaturation_UMax[3];
    END_IF;
    (* U[4, 4] update *)
    r_PredictedControlTrajectory_U[4, 4] := r_PredictedControlTrajectory_U[4, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 4]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[4, 4] < r_ActuatorLowerSaturation_UMin[4] THEN
        r_PredictedControlTrajectory_U[4, 4] := r_ActuatorLowerSaturation_UMin[4];
    ELSIF r_PredictedControlTrajectory_U[4, 4] > r_ActuatorUpperSaturation_UMax[4] THEN
        r_PredictedControlTrajectory_U[4, 4] := r_ActuatorUpperSaturation_UMax[4];
    END_IF;
    (* U[4, 5] update *)
    r_PredictedControlTrajectory_U[4, 5] := r_PredictedControlTrajectory_U[4, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 5]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[4, 5] < r_ActuatorLowerSaturation_UMin[5] THEN
        r_PredictedControlTrajectory_U[4, 5] := r_ActuatorLowerSaturation_UMin[5];
    ELSIF r_PredictedControlTrajectory_U[4, 5] > r_ActuatorUpperSaturation_UMax[5] THEN
        r_PredictedControlTrajectory_U[4, 5] := r_ActuatorUpperSaturation_UMax[5];
    END_IF;
    (* U[4, 6] update *)
    r_PredictedControlTrajectory_U[4, 6] := r_PredictedControlTrajectory_U[4, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 6]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[4, 6] < r_ActuatorLowerSaturation_UMin[6] THEN
        r_PredictedControlTrajectory_U[4, 6] := r_ActuatorLowerSaturation_UMin[6];
    ELSIF r_PredictedControlTrajectory_U[4, 6] > r_ActuatorUpperSaturation_UMax[6] THEN
        r_PredictedControlTrajectory_U[4, 6] := r_ActuatorUpperSaturation_UMax[6];
    END_IF;
    (* U[4, 7] update *)
    r_PredictedControlTrajectory_U[4, 7] := r_PredictedControlTrajectory_U[4, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 7]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[4, 7] < r_ActuatorLowerSaturation_UMin[7] THEN
        r_PredictedControlTrajectory_U[4, 7] := r_ActuatorLowerSaturation_UMin[7];
    ELSIF r_PredictedControlTrajectory_U[4, 7] > r_ActuatorUpperSaturation_UMax[7] THEN
        r_PredictedControlTrajectory_U[4, 7] := r_ActuatorUpperSaturation_UMax[7];
    END_IF;
    (* U[4, 8] update *)
    r_PredictedControlTrajectory_U[4, 8] := r_PredictedControlTrajectory_U[4, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 8]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[4, 8] < r_ActuatorLowerSaturation_UMin[8] THEN
        r_PredictedControlTrajectory_U[4, 8] := r_ActuatorLowerSaturation_UMin[8];
    ELSIF r_PredictedControlTrajectory_U[4, 8] > r_ActuatorUpperSaturation_UMax[8] THEN
        r_PredictedControlTrajectory_U[4, 8] := r_ActuatorUpperSaturation_UMax[8];
    END_IF;

    (* U[5, 1] update *)
    r_PredictedControlTrajectory_U[5, 1] := r_PredictedControlTrajectory_U[5, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 1]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[5, 1] < r_ActuatorLowerSaturation_UMin[1] THEN
        r_PredictedControlTrajectory_U[5, 1] := r_ActuatorLowerSaturation_UMin[1];
    ELSIF r_PredictedControlTrajectory_U[5, 1] > r_ActuatorUpperSaturation_UMax[1] THEN
        r_PredictedControlTrajectory_U[5, 1] := r_ActuatorUpperSaturation_UMax[1];
    END_IF;
    (* U[5, 2] update *)
    r_PredictedControlTrajectory_U[5, 2] := r_PredictedControlTrajectory_U[5, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 2]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[5, 2] < r_ActuatorLowerSaturation_UMin[2] THEN
        r_PredictedControlTrajectory_U[5, 2] := r_ActuatorLowerSaturation_UMin[2];
    ELSIF r_PredictedControlTrajectory_U[5, 2] > r_ActuatorUpperSaturation_UMax[2] THEN
        r_PredictedControlTrajectory_U[5, 2] := r_ActuatorUpperSaturation_UMax[2];
    END_IF;
    (* U[5, 3] update *)
    r_PredictedControlTrajectory_U[5, 3] := r_PredictedControlTrajectory_U[5, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 3]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[5, 3] < r_ActuatorLowerSaturation_UMin[3] THEN
        r_PredictedControlTrajectory_U[5, 3] := r_ActuatorLowerSaturation_UMin[3];
    ELSIF r_PredictedControlTrajectory_U[5, 3] > r_ActuatorUpperSaturation_UMax[3] THEN
        r_PredictedControlTrajectory_U[5, 3] := r_ActuatorUpperSaturation_UMax[3];
    END_IF;
    (* U[5, 4] update *)
    r_PredictedControlTrajectory_U[5, 4] := r_PredictedControlTrajectory_U[5, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 4]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[5, 4] < r_ActuatorLowerSaturation_UMin[4] THEN
        r_PredictedControlTrajectory_U[5, 4] := r_ActuatorLowerSaturation_UMin[4];
    ELSIF r_PredictedControlTrajectory_U[5, 4] > r_ActuatorUpperSaturation_UMax[4] THEN
        r_PredictedControlTrajectory_U[5, 4] := r_ActuatorUpperSaturation_UMax[4];
    END_IF;
    (* U[5, 5] update *)
    r_PredictedControlTrajectory_U[5, 5] := r_PredictedControlTrajectory_U[5, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 5]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[5, 5] < r_ActuatorLowerSaturation_UMin[5] THEN
        r_PredictedControlTrajectory_U[5, 5] := r_ActuatorLowerSaturation_UMin[5];
    ELSIF r_PredictedControlTrajectory_U[5, 5] > r_ActuatorUpperSaturation_UMax[5] THEN
        r_PredictedControlTrajectory_U[5, 5] := r_ActuatorUpperSaturation_UMax[5];
    END_IF;
    (* U[5, 6] update *)
    r_PredictedControlTrajectory_U[5, 6] := r_PredictedControlTrajectory_U[5, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 6]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[5, 6] < r_ActuatorLowerSaturation_UMin[6] THEN
        r_PredictedControlTrajectory_U[5, 6] := r_ActuatorLowerSaturation_UMin[6];
    ELSIF r_PredictedControlTrajectory_U[5, 6] > r_ActuatorUpperSaturation_UMax[6] THEN
        r_PredictedControlTrajectory_U[5, 6] := r_ActuatorUpperSaturation_UMax[6];
    END_IF;
    (* U[5, 7] update *)
    r_PredictedControlTrajectory_U[5, 7] := r_PredictedControlTrajectory_U[5, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 7]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[5, 7] < r_ActuatorLowerSaturation_UMin[7] THEN
        r_PredictedControlTrajectory_U[5, 7] := r_ActuatorLowerSaturation_UMin[7];
    ELSIF r_PredictedControlTrajectory_U[5, 7] > r_ActuatorUpperSaturation_UMax[7] THEN
        r_PredictedControlTrajectory_U[5, 7] := r_ActuatorUpperSaturation_UMax[7];
    END_IF;
    (* U[5, 8] update *)
    r_PredictedControlTrajectory_U[5, 8] := r_PredictedControlTrajectory_U[5, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 8]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[5, 8] < r_ActuatorLowerSaturation_UMin[8] THEN
        r_PredictedControlTrajectory_U[5, 8] := r_ActuatorLowerSaturation_UMin[8];
    ELSIF r_PredictedControlTrajectory_U[5, 8] > r_ActuatorUpperSaturation_UMax[8] THEN
        r_PredictedControlTrajectory_U[5, 8] := r_ActuatorUpperSaturation_UMax[8];
    END_IF;

    (* U[6, 1] update *)
    r_PredictedControlTrajectory_U[6, 1] := r_PredictedControlTrajectory_U[6, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 1]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[6, 1] < r_ActuatorLowerSaturation_UMin[1] THEN
        r_PredictedControlTrajectory_U[6, 1] := r_ActuatorLowerSaturation_UMin[1];
    ELSIF r_PredictedControlTrajectory_U[6, 1] > r_ActuatorUpperSaturation_UMax[1] THEN
        r_PredictedControlTrajectory_U[6, 1] := r_ActuatorUpperSaturation_UMax[1];
    END_IF;
    (* U[6, 2] update *)
    r_PredictedControlTrajectory_U[6, 2] := r_PredictedControlTrajectory_U[6, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 2]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[6, 2] < r_ActuatorLowerSaturation_UMin[2] THEN
        r_PredictedControlTrajectory_U[6, 2] := r_ActuatorLowerSaturation_UMin[2];
    ELSIF r_PredictedControlTrajectory_U[6, 2] > r_ActuatorUpperSaturation_UMax[2] THEN
        r_PredictedControlTrajectory_U[6, 2] := r_ActuatorUpperSaturation_UMax[2];
    END_IF;
    (* U[6, 3] update *)
    r_PredictedControlTrajectory_U[6, 3] := r_PredictedControlTrajectory_U[6, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 3]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[6, 3] < r_ActuatorLowerSaturation_UMin[3] THEN
        r_PredictedControlTrajectory_U[6, 3] := r_ActuatorLowerSaturation_UMin[3];
    ELSIF r_PredictedControlTrajectory_U[6, 3] > r_ActuatorUpperSaturation_UMax[3] THEN
        r_PredictedControlTrajectory_U[6, 3] := r_ActuatorUpperSaturation_UMax[3];
    END_IF;
    (* U[6, 4] update *)
    r_PredictedControlTrajectory_U[6, 4] := r_PredictedControlTrajectory_U[6, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 4]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[6, 4] < r_ActuatorLowerSaturation_UMin[4] THEN
        r_PredictedControlTrajectory_U[6, 4] := r_ActuatorLowerSaturation_UMin[4];
    ELSIF r_PredictedControlTrajectory_U[6, 4] > r_ActuatorUpperSaturation_UMax[4] THEN
        r_PredictedControlTrajectory_U[6, 4] := r_ActuatorUpperSaturation_UMax[4];
    END_IF;
    (* U[6, 5] update *)
    r_PredictedControlTrajectory_U[6, 5] := r_PredictedControlTrajectory_U[6, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 5]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[6, 5] < r_ActuatorLowerSaturation_UMin[5] THEN
        r_PredictedControlTrajectory_U[6, 5] := r_ActuatorLowerSaturation_UMin[5];
    ELSIF r_PredictedControlTrajectory_U[6, 5] > r_ActuatorUpperSaturation_UMax[5] THEN
        r_PredictedControlTrajectory_U[6, 5] := r_ActuatorUpperSaturation_UMax[5];
    END_IF;
    (* U[6, 6] update *)
    r_PredictedControlTrajectory_U[6, 6] := r_PredictedControlTrajectory_U[6, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 6]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[6, 6] < r_ActuatorLowerSaturation_UMin[6] THEN
        r_PredictedControlTrajectory_U[6, 6] := r_ActuatorLowerSaturation_UMin[6];
    ELSIF r_PredictedControlTrajectory_U[6, 6] > r_ActuatorUpperSaturation_UMax[6] THEN
        r_PredictedControlTrajectory_U[6, 6] := r_ActuatorUpperSaturation_UMax[6];
    END_IF;
    (* U[6, 7] update *)
    r_PredictedControlTrajectory_U[6, 7] := r_PredictedControlTrajectory_U[6, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 7]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[6, 7] < r_ActuatorLowerSaturation_UMin[7] THEN
        r_PredictedControlTrajectory_U[6, 7] := r_ActuatorLowerSaturation_UMin[7];
    ELSIF r_PredictedControlTrajectory_U[6, 7] > r_ActuatorUpperSaturation_UMax[7] THEN
        r_PredictedControlTrajectory_U[6, 7] := r_ActuatorUpperSaturation_UMax[7];
    END_IF;
    (* U[6, 8] update *)
    r_PredictedControlTrajectory_U[6, 8] := r_PredictedControlTrajectory_U[6, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 8]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[6, 8] < r_ActuatorLowerSaturation_UMin[8] THEN
        r_PredictedControlTrajectory_U[6, 8] := r_ActuatorLowerSaturation_UMin[8];
    ELSIF r_PredictedControlTrajectory_U[6, 8] > r_ActuatorUpperSaturation_UMax[8] THEN
        r_PredictedControlTrajectory_U[6, 8] := r_ActuatorUpperSaturation_UMax[8];
    END_IF;

    (* U[7, 1] update *)
    r_PredictedControlTrajectory_U[7, 1] := r_PredictedControlTrajectory_U[7, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 1]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[7, 1] < r_ActuatorLowerSaturation_UMin[1] THEN
        r_PredictedControlTrajectory_U[7, 1] := r_ActuatorLowerSaturation_UMin[1];
    ELSIF r_PredictedControlTrajectory_U[7, 1] > r_ActuatorUpperSaturation_UMax[1] THEN
        r_PredictedControlTrajectory_U[7, 1] := r_ActuatorUpperSaturation_UMax[1];
    END_IF;
    (* U[7, 2] update *)
    r_PredictedControlTrajectory_U[7, 2] := r_PredictedControlTrajectory_U[7, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 2]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[7, 2] < r_ActuatorLowerSaturation_UMin[2] THEN
        r_PredictedControlTrajectory_U[7, 2] := r_ActuatorLowerSaturation_UMin[2];
    ELSIF r_PredictedControlTrajectory_U[7, 2] > r_ActuatorUpperSaturation_UMax[2] THEN
        r_PredictedControlTrajectory_U[7, 2] := r_ActuatorUpperSaturation_UMax[2];
    END_IF;
    (* U[7, 3] update *)
    r_PredictedControlTrajectory_U[7, 3] := r_PredictedControlTrajectory_U[7, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 3]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[7, 3] < r_ActuatorLowerSaturation_UMin[3] THEN
        r_PredictedControlTrajectory_U[7, 3] := r_ActuatorLowerSaturation_UMin[3];
    ELSIF r_PredictedControlTrajectory_U[7, 3] > r_ActuatorUpperSaturation_UMax[3] THEN
        r_PredictedControlTrajectory_U[7, 3] := r_ActuatorUpperSaturation_UMax[3];
    END_IF;
    (* U[7, 4] update *)
    r_PredictedControlTrajectory_U[7, 4] := r_PredictedControlTrajectory_U[7, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 4]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[7, 4] < r_ActuatorLowerSaturation_UMin[4] THEN
        r_PredictedControlTrajectory_U[7, 4] := r_ActuatorLowerSaturation_UMin[4];
    ELSIF r_PredictedControlTrajectory_U[7, 4] > r_ActuatorUpperSaturation_UMax[4] THEN
        r_PredictedControlTrajectory_U[7, 4] := r_ActuatorUpperSaturation_UMax[4];
    END_IF;
    (* U[7, 5] update *)
    r_PredictedControlTrajectory_U[7, 5] := r_PredictedControlTrajectory_U[7, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 5]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[7, 5] < r_ActuatorLowerSaturation_UMin[5] THEN
        r_PredictedControlTrajectory_U[7, 5] := r_ActuatorLowerSaturation_UMin[5];
    ELSIF r_PredictedControlTrajectory_U[7, 5] > r_ActuatorUpperSaturation_UMax[5] THEN
        r_PredictedControlTrajectory_U[7, 5] := r_ActuatorUpperSaturation_UMax[5];
    END_IF;
    (* U[7, 6] update *)
    r_PredictedControlTrajectory_U[7, 6] := r_PredictedControlTrajectory_U[7, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 6]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[7, 6] < r_ActuatorLowerSaturation_UMin[6] THEN
        r_PredictedControlTrajectory_U[7, 6] := r_ActuatorLowerSaturation_UMin[6];
    ELSIF r_PredictedControlTrajectory_U[7, 6] > r_ActuatorUpperSaturation_UMax[6] THEN
        r_PredictedControlTrajectory_U[7, 6] := r_ActuatorUpperSaturation_UMax[6];
    END_IF;
    (* U[7, 7] update *)
    r_PredictedControlTrajectory_U[7, 7] := r_PredictedControlTrajectory_U[7, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 7]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[7, 7] < r_ActuatorLowerSaturation_UMin[7] THEN
        r_PredictedControlTrajectory_U[7, 7] := r_ActuatorLowerSaturation_UMin[7];
    ELSIF r_PredictedControlTrajectory_U[7, 7] > r_ActuatorUpperSaturation_UMax[7] THEN
        r_PredictedControlTrajectory_U[7, 7] := r_ActuatorUpperSaturation_UMax[7];
    END_IF;
    (* U[7, 8] update *)
    r_PredictedControlTrajectory_U[7, 8] := r_PredictedControlTrajectory_U[7, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 8]);
    (* Hard box limit *)
    IF r_PredictedControlTrajectory_U[7, 8] < r_ActuatorLowerSaturation_UMin[8] THEN
        r_PredictedControlTrajectory_U[7, 8] := r_ActuatorLowerSaturation_UMin[8];
    ELSIF r_PredictedControlTrajectory_U[7, 8] > r_ActuatorUpperSaturation_UMax[8] THEN
        r_PredictedControlTrajectory_U[7, 8] := r_ActuatorUpperSaturation_UMax[8];
    END_IF;

END_FOR;

(* --- 6.3 Extract First Horizon Control Command u0* as Active Actuator Trim --- *)
r_ControlVector_U_Opt[1] := r_PredictedControlTrajectory_U[0, 1];
r_ControlVector_U_Opt[2] := r_PredictedControlTrajectory_U[0, 2];
r_ControlVector_U_Opt[3] := r_PredictedControlTrajectory_U[0, 3];
r_ControlVector_U_Opt[4] := r_PredictedControlTrajectory_U[0, 4];
r_ControlVector_U_Opt[5] := r_PredictedControlTrajectory_U[0, 5];
r_ControlVector_U_Opt[6] := r_PredictedControlTrajectory_U[0, 6];
r_ControlVector_U_Opt[7] := r_PredictedControlTrajectory_U[0, 7];
r_ControlVector_U_Opt[8] := r_PredictedControlTrajectory_U[0, 8];

(* --- 6.4 Model Predictive Control Actuator Trim Dispatch --- *)
IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy AND (NOT o_bFastEmergencyGapDumpActive) THEN
    (* Stand 1 & Stand 5 Hydraulic AGC Trims *)
    o_rStand1_HAGC_ServoCmd_DS := o_rStand1_HAGC_ServoCmd_DS + (r_ControlVector_U_Opt[1] * 0.15);
    o_rStand1_HAGC_ServoCmd_OS := o_rStand1_HAGC_ServoCmd_OS + (r_ControlVector_U_Opt[1] * 0.15);
    o_rStand5_HAGC_ServoCmd_DS := o_rStand5_HAGC_ServoCmd_DS + (r_ControlVector_U_Opt[2] * 0.18);
    o_rStand5_HAGC_ServoCmd_OS := o_rStand5_HAGC_ServoCmd_OS + (r_ControlVector_U_Opt[2] * 0.18);

    (* Stand 1 & Stand 5 Main Drive Speed Trims *)
    o_rStand1_SpeedTrim_RPM := o_rStand1_SpeedTrim_RPM + (r_ControlVector_U_Opt[3] * 0.10);
    o_rStand5_SpeedTrim_RPM := o_rStand5_SpeedTrim_RPM + (r_ControlVector_U_Opt[4] * 0.10);
END_IF;

(* ============================================================================================== *)
(* PHASE 7: INTER-STAND HYDRAULIC TENSION LEVELLING & ROLL THERMAL CROWN OBSERVER                 *)
(* Multivariable decoupled tension regulation across Stands 1..4 relative to Stand 5 master pivot *)
(* and 2D finite-difference work roll thermal expansion crown simulation.                         *)
(* ============================================================================================== *)

(* --- 7.1 Inter-Stand Strip Specific Tension PI Control --- *)
(* Stand 1-2 Inter-Stand Tension Regulation *)
r_TensionError_S1S2 := i_rInterStandTension_S1S2_Meas - i_rTargetStripTension_S1S2;
IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy THEN
    r_TensionIntegral_S1S2 := r_TensionIntegral_S1S2 + (r_TensionError_S1S2 * i_rCycleTimeDelta_Sec);
    (* Anti-windup clamping *)
    IF r_TensionIntegral_S1S2 > 150.0 THEN
        r_TensionIntegral_S1S2 := 150.0;
    ELSIF r_TensionIntegral_S1S2 < -150.0 THEN
        r_TensionIntegral_S1S2 := -150.0;
    END_IF;
    o_rStand1_SpeedTrim_RPM := o_rStand1_SpeedTrim_RPM - 
        ((r_TensionGain_Kp * r_TensionError_S1S2) + ((r_TensionGain_Kp / r_TensionGain_Ti) * r_TensionIntegral_S1S2)) * r_TensionDecouplingRatio_S1;
ELSE
    r_TensionIntegral_S1S2 := 0.0;
END_IF;

(* Stand 2-3 Inter-Stand Tension Regulation *)
r_TensionError_S2S3 := i_rInterStandTension_S2S3_Meas - i_rTargetStripTension_S2S3;
IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy THEN
    r_TensionIntegral_S2S3 := r_TensionIntegral_S2S3 + (r_TensionError_S2S3 * i_rCycleTimeDelta_Sec);
    IF r_TensionIntegral_S2S3 > 150.0 THEN
        r_TensionIntegral_S2S3 := 150.0;
    ELSIF r_TensionIntegral_S2S3 < -150.0 THEN
        r_TensionIntegral_S2S3 := -150.0;
    END_IF;
    o_rStand2_SpeedTrim_RPM := o_rStand2_SpeedTrim_RPM - 
        ((r_TensionGain_Kp * r_TensionError_S2S3) + ((r_TensionGain_Kp / r_TensionGain_Ti) * r_TensionIntegral_S2S3)) * r_TensionDecouplingRatio_S2;
ELSE
    r_TensionIntegral_S2S3 := 0.0;
END_IF;

(* Stand 3-4 Inter-Stand Tension Regulation *)
r_TensionError_S3S4 := i_rInterStandTension_S3S4_Meas - i_rTargetStripTension_S3S4;
IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy THEN
    r_TensionIntegral_S3S4 := r_TensionIntegral_S3S4 + (r_TensionError_S3S4 * i_rCycleTimeDelta_Sec);
    IF r_TensionIntegral_S3S4 > 150.0 THEN
        r_TensionIntegral_S3S4 := 150.0;
    ELSIF r_TensionIntegral_S3S4 < -150.0 THEN
        r_TensionIntegral_S3S4 := -150.0;
    END_IF;
    o_rStand3_SpeedTrim_RPM := o_rStand3_SpeedTrim_RPM - 
        ((r_TensionGain_Kp * r_TensionError_S3S4) + ((r_TensionGain_Kp / r_TensionGain_Ti) * r_TensionIntegral_S3S4)) * r_TensionDecouplingRatio_S3;
ELSE
    r_TensionIntegral_S3S4 := 0.0;
END_IF;

(* Stand 4-5 Inter-Stand Tension Regulation *)
r_TensionError_S4S5 := o_rTension_S4S5_Voted - i_rTargetStripTension_S4S5;
IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy THEN
    r_TensionIntegral_S4S5 := r_TensionIntegral_S4S5 + (r_TensionError_S4S5 * i_rCycleTimeDelta_Sec);
    IF r_TensionIntegral_S4S5 > 150.0 THEN
        r_TensionIntegral_S4S5 := 150.0;
    ELSIF r_TensionIntegral_S4S5 < -150.0 THEN
        r_TensionIntegral_S4S5 := -150.0;
    END_IF;
    o_rStand4_SpeedTrim_RPM := o_rStand4_SpeedTrim_RPM - 
        ((r_TensionGain_Kp * r_TensionError_S4S5) + ((r_TensionGain_Kp / r_TensionGain_Ti) * r_TensionIntegral_S4S5)) * r_TensionDecouplingRatio_S4;
ELSE
    r_TensionIntegral_S4S5 := 0.0;
END_IF;

(* --- 7.2 2D Finite-Difference Work Roll Thermal Diffusion Model (Stand 5) --- *)
(* 8 Axial Barrel Zones x 4 Radial Depth Nodes *)
FOR di_LoopIndex_i := 1 TO 8 DO
    (* Store previous temperature matrix *)
    FOR di_LoopIndex_j := 1 TO 4 DO
        r_RollThermalNodes_T_Prev[di_LoopIndex_i, di_LoopIndex_j] := r_RollThermalNodes_T[di_LoopIndex_i, di_LoopIndex_j];
    END_FOR;

    (* Heat flux into surface node 4: Q_bite = mu * F * v_rel + Q_def *)
    r_BiteHeatGeneration_Q[di_LoopIndex_i] := 0.035 * (0.5 * (i_rStand5_RollForce_DS + i_rStand5_RollForce_OS)) * 
        (i_rStand5_DriveSpeed_RPM * 0.0445) * 0.12;
    (* Cooling heat removal: Q_cool = h_conv * (T_surf - T_emuls) * (duty / 100) *)
    r_CoolingHeatRemoval_Q[di_LoopIndex_i] := 1850.0 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 4] - i_rEmulsionTemperature) * 
        (r_CoolingZoneDutyCycle_PWM[di_LoopIndex_i * 4] / 100.0) * 0.001;

    (* Finite difference update on core, intermediate, and surface nodes *)
    (* Core Node 1: zero flux boundary *)
    r_RollThermalNodes_T[di_LoopIndex_i, 1] := r_RollThermalNodes_T_Prev[di_LoopIndex_i, 1] + 
        (0.00045 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 2] - r_RollThermalNodes_T_Prev[di_LoopIndex_i, 1]) * (i_rCycleTimeDelta_Sec / 0.002));
    (* Intermediate Nodes 2 & 3 *)
    r_RollThermalNodes_T[di_LoopIndex_i, 2] := r_RollThermalNodes_T_Prev[di_LoopIndex_i, 2] + 
        (0.00042 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 3] - (2.0 * r_RollThermalNodes_T_Prev[di_LoopIndex_i, 2]) + r_RollThermalNodes_T_Prev[di_LoopIndex_i, 1]) * (i_rCycleTimeDelta_Sec / 0.002));
    r_RollThermalNodes_T[di_LoopIndex_i, 3] := r_RollThermalNodes_T_Prev[di_LoopIndex_i, 3] + 
        (0.00042 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 4] - (2.0 * r_RollThermalNodes_T_Prev[di_LoopIndex_i, 3]) + r_RollThermalNodes_T_Prev[di_LoopIndex_i, 2]) * (i_rCycleTimeDelta_Sec / 0.002));
    (* Surface Node 4 with boundary fluxes *)
    r_RollThermalNodes_T[di_LoopIndex_i, 4] := r_RollThermalNodes_T_Prev[di_LoopIndex_i, 4] + 
        (((0.00038 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 3] - r_RollThermalNodes_T_Prev[di_LoopIndex_i, 4])) + 
          (0.00015 * (r_BiteHeatGeneration_Q[di_LoopIndex_i] - r_CoolingHeatRemoval_Q[di_LoopIndex_i]))) * (i_rCycleTimeDelta_Sec / 0.002));

    (* Integrate thermal expansion across radial nodes: delta_D = 2 * alpha * D * (T_mean - T_ref) *)
    r_UtilityTempReal1 := 0.25 * (r_RollThermalNodes_T[di_LoopIndex_i, 1] + r_RollThermalNodes_T[di_LoopIndex_i, 2] + 
                                  r_RollThermalNodes_T[di_LoopIndex_i, 3] + r_RollThermalNodes_T[di_LoopIndex_i, 4]);
    r_RollThermalCrownProfile[di_LoopIndex_i] := 2.0 * r_RollThermalExpansionCoeff * r_WorkRollDiameter_Nominal * 
        (r_UtilityTempReal1 - 40.0) * 1000.0; (* Thermal crown in [um] *)
END_FOR;

(* Center barrel thermal crown assignment *)
r_RollThermalExpansion_DeltaTh[5] := r_RollThermalCrownProfile[4];
o_rRollThermalCrown_Stand5_Est := r_RollThermalCrownProfile[4];

(* ============================================================================================== *)
(* PHASE 8: 17-STAGE DETERMINISTIC PACKML V3.0 / ANSI/ISA-TR88.00.02 FINITE STATE MACHINE        *)
(* Manages mill macro lifecycle, automated threading, weld seam slow-down passage, roll swap,    *)
(* controlled stop profiles, and high-speed emergency abort de-energization.                     *)
(* ============================================================================================== *)

(* --- Update PackML State Dwell Timer --- *)
IF di_PackML_CurrentState = di_PackML_PreviousState THEN
    r_PackML_StateDwellTimer := r_PackML_StateDwellTimer + i_rCycleTimeDelta_Sec;
ELSE
    r_PackML_StateDwellTimer := 0.0;
    di_PackML_InternalSubstep := 0;
    di_PackML_PreviousState := di_PackML_CurrentState;
END_IF;

(* --- Global High-Priority Abort Trigger Evaluation --- *)
IF (b_FastAbortTrigger OR (NOT o_bSafetySystemHealthy) OR i_bCmdAbort) AND
   (di_PackML_CurrentState <> 8) AND (di_PackML_CurrentState <> 9) THEN
    di_PackML_CurrentState := 8; (* Force ABORTING (8) *)
END_IF;

CASE di_PackML_CurrentState OF
    0: (* UNDEFINED: Initial unconfigured power-up state *)
        di_PackML_CurrentState := 9; (* Default to ABORTED on cold start *)

    1: (* CLEARING: Purging faults, resetting hydraulic interlocks *)
        IF r_PackML_StateDwellTimer >= 1.5 THEN
            IF o_bSafetySystemHealthy AND (NOT b_FastAbortTrigger) THEN
                di_PackML_CurrentState := 2; (* Transition to STOPPED *)
            END_IF;
        END_IF;

    2: (* STOPPED: Mill stationary, gaps open, drives disabled *)
        IF i_bCmdReset AND o_bSafetySystemHealthy THEN
            di_PackML_CurrentState := 15; (* Transition to RESETTING *)
        END_IF;

    3: (* STARTING: Engaging emulsion headers, pre-setting roll gaps, accelerating to crawl *)
        IF di_PackML_InternalSubstep = 0 THEN
            (* Step 0: Confirm emulsion header pressure *)
            IF i_rEmulsionHeaderPressure >= 6.0 THEN
                di_PackML_InternalSubstep := 1;
            END_IF;
        ELSIF di_PackML_InternalSubstep = 1 THEN
            (* Step 1: Set initial threading gaps and roll bending *)
            o_rStand1_HAGC_ServoCmd_DS := 1850.0;
            o_rStand1_HAGC_ServoCmd_OS := 1850.0;
            o_rStand5_HAGC_ServoCmd_DS := 850.0;
            o_rStand5_HAGC_ServoCmd_OS := 850.0;
            IF r_PackML_StateDwellTimer >= 2.0 THEN
                di_PackML_CurrentState := 6; (* Transition to EXECUTE *)
            END_IF;
        END_IF;

    4: (* IDLE: Systems energized and waiting for operator start command *)
        IF i_bCmdStart AND i_bMillRunCommand AND o_bSafetySystemHealthy THEN
            di_PackML_CurrentState := 3; (* Transition to STARTING *)
        END_IF;

    5: (* SUSPENDED: Upstream uncoiler or downstream recoiler interlock pause *)
        IF i_bMillRunCommand THEN
            di_PackML_CurrentState := 14; (* Transition to UNSUSPENDING *)
        END_IF;

    6: (* EXECUTE: Continuous high-speed cold rolling with active AGC, AFC, and tension levelling *)
        IF i_bCmdStop THEN
            di_PackML_CurrentState := 7; (* Transition to STOPPING *)
        ELSIF i_bCmdHold OR b_PackML_WeldSeamPassingActive THEN
            di_PackML_CurrentState := 10; (* Transition to HOLDING *)
        ELSIF i_bNewCoilLoadedTrigger THEN
            di_PackML_CurrentState := 16; (* Transition to COMPLETING *)
        END_IF;

    7: (* STOPPING: Controlled linear deceleration to zero speed *)
        IF i_rStand5_DriveSpeed_RPM <= 2.0 OR r_PackML_StateDwellTimer >= 10.0 THEN
            di_PackML_CurrentState := 2; (* Transition to STOPPED *)
        END_IF;

    8: (* ABORTING: De-energize high-speed dump valves (<15 ms), apply mechanical emergency brakes *)
        o_bFastEmergencyGapDumpActive := TRUE;
        o_bSafeTorqueOff_Stand1to5_Active := TRUE;
        IF r_PackML_StateDwellTimer >= 1.0 THEN
            di_PackML_CurrentState := 9; (* Transition to ABORTED *)
        END_IF;

    9: (* ABORTED: Mill completely locked out and safe *)
        o_bFastEmergencyGapDumpActive := TRUE;
        o_bSafeTorqueOff_Stand1to5_Active := TRUE;
        IF i_bCmdReset AND o_bSafetySystemHealthy AND (NOT b_FastAbortTrigger) THEN
            di_PackML_CurrentState := 1; (* Transition to CLEARING *)
        END_IF;

    10: (* HOLDING: Decelerating mill to weld seam crawl velocity (120 m/min) *)
        IF (i_rStand5_DriveSpeed_RPM * 3.14159 * 0.425) <= (r_WeldSeamSlowdownSpeed + 10.0) THEN
            di_PackML_CurrentState := 11; (* Transition to HELD *)
        END_IF;

    11: (* HELD: Tracking weld seam through 5 stands with relaxed AGC gap tolerances *)
        r_PackML_WeldSeamPosTracker := r_PackML_WeldSeamPosTracker + 
            ((i_rStand5_DriveSpeed_RPM * 3.14159 * 0.425 / 60.0) * i_rCycleTimeDelta_Sec);
        IF r_PackML_WeldSeamPosTracker >= r_MillTotalLength_EntryToExit OR i_bCmdUnhold THEN
            r_PackML_WeldSeamPosTracker := 0.0;
            b_PackML_WeldSeamPassingActive := FALSE;
            di_PackML_CurrentState := 12; (* Transition to UNHOLDING *)
        END_IF;

    12: (* UNHOLDING: Re-accelerating mill line speed from crawl back to master run setpoint *)
        IF r_PackML_StateDwellTimer >= 3.0 THEN
            di_PackML_CurrentState := 6; (* Transition back to EXECUTE *)
        END_IF;

    13: (* SUSPENDING: Controlled ramping down to pause state *)
        IF r_PackML_StateDwellTimer >= 2.0 THEN
            di_PackML_CurrentState := 5; (* Transition to SUSPENDED *)
        END_IF;

    14: (* UNSUSPENDING: Resuming production from suspended condition *)
        IF r_PackML_StateDwellTimer >= 2.0 THEN
            di_PackML_CurrentState := 6; (* Transition to EXECUTE *)
        END_IF;

    15: (* RESETTING: Performing kiss-roll gap zeroing, tare calibrations, AGC servo self-tests *)
        IF r_PackML_StateDwellTimer >= 2.5 THEN
            di_PackML_CurrentState := 4; (* Transition to IDLE *)
        END_IF;

    16: (* COMPLETING: Tail-out sequence at coil end, strip tail clearing Stand 5 *)
        IF r_PackML_StateDwellTimer >= 4.0 THEN
            di_PackML_CurrentState := 17; (* Transition to COMPLETE *)
        END_IF;

    17: (* COMPLETE: Finished strip coil wound on tension reel, ready for new coil receipt *)
        IF i_bCmdReset OR i_bNewCoilLoadedTrigger THEN
            di_PackML_CurrentState := 15; (* Transition to RESETTING *)
        END_IF;

    ELSE
        di_PackML_CurrentState := 9; (* Fallback to ABORTED *)
END_CASE;

o_diPackMLStateCurrent := di_PackML_CurrentState;

(* ============================================================================================== *)
(* PHASE 9: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT & FIRST-OUT TRIP ENGINE            *)
(* Continuous monitoring of 16 critical process variables against HH, H, L, LL trip points with   *)
(* deadband hysteresis, qualification debounce timers, shelving/suppression, and first-out root  *)
(* cause latching.                                                                               *)
(* ============================================================================================== *)

(* --- 9.1 Ingestion of Continuous Process Channels into Alarm Monitoring Array --- *)
r_Alarm_ProcessValues[1] := o_rExitThickness_Deviation;
r_Alarm_ProcessValues[2] := o_rExitThickness_Deviation;
r_Alarm_ProcessValues[3] := o_rStand1_RollForce_Voted;
r_Alarm_ProcessValues[4] := 0.5 * (i_rStand5_RollForce_DS + i_rStand5_RollForce_OS);
r_Alarm_ProcessValues[5] := i_rInterStandTension_S1S2_Meas;
r_Alarm_ProcessValues[6] := i_rInterStandTension_S2S3_Meas;
r_Alarm_ProcessValues[7] := i_rInterStandTension_S3S4_Meas;
r_Alarm_ProcessValues[8] := o_rTension_S4S5_Voted;
r_Alarm_ProcessValues[9] := o_rFlatness_Residual_RMS;
r_Alarm_ProcessValues[10] := o_rFlatness_Poly_Lambda4_Quartic;
r_Alarm_ProcessValues[11] := o_rHydraulicPressure_Voted;
r_Alarm_ProcessValues[12] := i_rEmulsionHeaderPressure;
r_Alarm_ProcessValues[13] := i_rStand5_ExitStripTemperature;
r_Alarm_ProcessValues[14] := 0.5 * (i_rStand5_WorkRollTemp_DS + i_rStand5_WorkRollTemp_OS);
r_Alarm_ProcessValues[15] := i_rStand5_MotorCurrent_Pct;
r_Alarm_ProcessValues[16] := i_rStand1_MotorCurrent_Pct;

(* --- 9.2 Dynamic Alarm Shelving & State Suppression --- *)
IF i_bModeThreading OR (di_PackML_CurrentState = 3) OR (di_PackML_CurrentState = 2) THEN
    (* Suppress tension and flatness alarms during crawl and threading *)
    b_Alarm_Suppressed[5] := TRUE;
    b_Alarm_Suppressed[6] := TRUE;
    b_Alarm_Suppressed[7] := TRUE;
    b_Alarm_Suppressed[8] := TRUE;
    b_Alarm_Suppressed[9] := TRUE;
    b_Alarm_Suppressed[10] := TRUE;
ELSE
    b_Alarm_Suppressed[5] := FALSE;
    b_Alarm_Suppressed[6] := FALSE;
    b_Alarm_Suppressed[7] := FALSE;
    b_Alarm_Suppressed[8] := FALSE;
    b_Alarm_Suppressed[9] := FALSE;
    b_Alarm_Suppressed[10] := FALSE;
END_IF;

(* --- 9.3 Four-Tier (HH, H, L, LL) Alarm Qualification & Hysteresis Evaluation --- *)
FOR di_LoopIndex_i := 1 TO 16 DO
    IF NOT b_Alarm_Suppressed[di_LoopIndex_i] THEN
        (* High-High Trip Evaluation *)
        IF r_Alarm_ProcessValues[di_LoopIndex_i] >= r_Alarm_TripPoint_HH[di_LoopIndex_i] THEN
            r_Alarm_DebounceTimer_HH[di_LoopIndex_i] := r_Alarm_DebounceTimer_HH[di_LoopIndex_i] + i_rCycleTimeDelta_Sec;
            IF r_Alarm_DebounceTimer_HH[di_LoopIndex_i] >= r_Alarm_DebounceTimeOn[di_LoopIndex_i] THEN
                b_Alarm_State_HH[di_LoopIndex_i] := TRUE;
                IF di_Alarm_FirstOutIndex = 0 THEN
                    di_Alarm_FirstOutIndex := di_LoopIndex_i; (* Latch First-Out Cause *)
                END_IF;
            END_IF;
        ELSIF r_Alarm_ProcessValues[di_LoopIndex_i] < (r_Alarm_TripPoint_HH[di_LoopIndex_i] - r_Alarm_DeadbandHysteresis[di_LoopIndex_i]) THEN
            r_Alarm_DebounceTimer_HH[di_LoopIndex_i] := 0.0;
            b_Alarm_State_HH[di_LoopIndex_i] := FALSE;
        END_IF;

        (* High Warning Evaluation *)
        IF r_Alarm_ProcessValues[di_LoopIndex_i] >= r_Alarm_TripPoint_H[di_LoopIndex_i] THEN
            r_Alarm_DebounceTimer_H[di_LoopIndex_i] := r_Alarm_DebounceTimer_H[di_LoopIndex_i] + i_rCycleTimeDelta_Sec;
            IF r_Alarm_DebounceTimer_H[di_LoopIndex_i] >= r_Alarm_DebounceTimeOn[di_LoopIndex_i] THEN
                b_Alarm_State_H[di_LoopIndex_i] := TRUE;
            END_IF;
        ELSIF r_Alarm_ProcessValues[di_LoopIndex_i] < (r_Alarm_TripPoint_H[di_LoopIndex_i] - r_Alarm_DeadbandHysteresis[di_LoopIndex_i]) THEN
            r_Alarm_DebounceTimer_H[di_LoopIndex_i] := 0.0;
            b_Alarm_State_H[di_LoopIndex_i] := FALSE;
        END_IF;

        (* Low Warning Evaluation *)
        IF r_Alarm_ProcessValues[di_LoopIndex_i] <= r_Alarm_TripPoint_L[di_LoopIndex_i] THEN
            r_Alarm_DebounceTimer_L[di_LoopIndex_i] := r_Alarm_DebounceTimer_L[di_LoopIndex_i] + i_rCycleTimeDelta_Sec;
            IF r_Alarm_DebounceTimer_L[di_LoopIndex_i] >= r_Alarm_DebounceTimeOn[di_LoopIndex_i] THEN
                b_Alarm_State_L[di_LoopIndex_i] := TRUE;
            END_IF;
        ELSIF r_Alarm_ProcessValues[di_LoopIndex_i] > (r_Alarm_TripPoint_L[di_LoopIndex_i] + r_Alarm_DeadbandHysteresis[di_LoopIndex_i]) THEN
            r_Alarm_DebounceTimer_L[di_LoopIndex_i] := 0.0;
            b_Alarm_State_L[di_LoopIndex_i] := FALSE;
        END_IF;

        (* Low-Low Trip Evaluation *)
        IF r_Alarm_ProcessValues[di_LoopIndex_i] <= r_Alarm_TripPoint_LL[di_LoopIndex_i] THEN
            r_Alarm_DebounceTimer_LL[di_LoopIndex_i] := r_Alarm_DebounceTimer_LL[di_LoopIndex_i] + i_rCycleTimeDelta_Sec;
            IF r_Alarm_DebounceTimer_LL[di_LoopIndex_i] >= r_Alarm_DebounceTimeOn[di_LoopIndex_i] THEN
                b_Alarm_State_LL[di_LoopIndex_i] := TRUE;
                IF di_Alarm_FirstOutIndex = 0 THEN
                    di_Alarm_FirstOutIndex := di_LoopIndex_i;
                END_IF;
            END_IF;
        ELSIF r_Alarm_ProcessValues[di_LoopIndex_i] > (r_Alarm_TripPoint_LL[di_LoopIndex_i] + r_Alarm_DeadbandHysteresis[di_LoopIndex_i]) THEN
            r_Alarm_DebounceTimer_LL[di_LoopIndex_i] := 0.0;
            b_Alarm_State_LL[di_LoopIndex_i] := FALSE;
        END_IF;
    END_IF;
END_FOR;

IF i_bCmdReset THEN
    di_Alarm_FirstOutIndex := 0;
END_IF;

(* --- 9.4 Telemetric Bit-Packing of Alarm States into 32-Bit Industrial Registers --- *)
o_dwAlarmWord_HH := 16#00000000;
o_dwAlarmWord_H  := 16#00000000;
o_dwAlarmWord_L  := 16#00000000;
o_dwAlarmWord_LL := 16#00000000;

IF b_Alarm_State_HH[1] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000001; END_IF;
IF b_Alarm_State_H[1]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000001; END_IF;
IF b_Alarm_State_L[1]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000001; END_IF;
IF b_Alarm_State_LL[1] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000001; END_IF;
IF b_Alarm_State_HH[2] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000002; END_IF;
IF b_Alarm_State_H[2]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000002; END_IF;
IF b_Alarm_State_L[2]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000002; END_IF;
IF b_Alarm_State_LL[2] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000002; END_IF;
IF b_Alarm_State_HH[3] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000004; END_IF;
IF b_Alarm_State_H[3]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000004; END_IF;
IF b_Alarm_State_L[3]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000004; END_IF;
IF b_Alarm_State_LL[3] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000004; END_IF;
IF b_Alarm_State_HH[4] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000008; END_IF;
IF b_Alarm_State_H[4]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000008; END_IF;
IF b_Alarm_State_L[4]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000008; END_IF;
IF b_Alarm_State_LL[4] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000008; END_IF;
IF b_Alarm_State_HH[5] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000010; END_IF;
IF b_Alarm_State_H[5]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000010; END_IF;
IF b_Alarm_State_L[5]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000010; END_IF;
IF b_Alarm_State_LL[5] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000010; END_IF;
IF b_Alarm_State_HH[6] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000020; END_IF;
IF b_Alarm_State_H[6]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000020; END_IF;
IF b_Alarm_State_L[6]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000020; END_IF;
IF b_Alarm_State_LL[6] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000020; END_IF;
IF b_Alarm_State_HH[7] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000040; END_IF;
IF b_Alarm_State_H[7]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000040; END_IF;
IF b_Alarm_State_L[7]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000040; END_IF;
IF b_Alarm_State_LL[7] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000040; END_IF;
IF b_Alarm_State_HH[8] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000080; END_IF;
IF b_Alarm_State_H[8]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000080; END_IF;
IF b_Alarm_State_L[8]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000080; END_IF;
IF b_Alarm_State_LL[8] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000080; END_IF;
IF b_Alarm_State_HH[9] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000100; END_IF;
IF b_Alarm_State_H[9]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000100; END_IF;
IF b_Alarm_State_L[9]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000100; END_IF;
IF b_Alarm_State_LL[9] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000100; END_IF;
IF b_Alarm_State_HH[10] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000200; END_IF;
IF b_Alarm_State_H[10]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000200; END_IF;
IF b_Alarm_State_L[10]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000200; END_IF;
IF b_Alarm_State_LL[10] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000200; END_IF;
IF b_Alarm_State_HH[11] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000400; END_IF;
IF b_Alarm_State_H[11]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000400; END_IF;
IF b_Alarm_State_L[11]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000400; END_IF;
IF b_Alarm_State_LL[11] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000400; END_IF;
IF b_Alarm_State_HH[12] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000800; END_IF;
IF b_Alarm_State_H[12]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000800; END_IF;
IF b_Alarm_State_L[12]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000800; END_IF;
IF b_Alarm_State_LL[12] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000800; END_IF;
IF b_Alarm_State_HH[13] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00001000; END_IF;
IF b_Alarm_State_H[13]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00001000; END_IF;
IF b_Alarm_State_L[13]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00001000; END_IF;
IF b_Alarm_State_LL[13] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00001000; END_IF;
IF b_Alarm_State_HH[14] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00002000; END_IF;
IF b_Alarm_State_H[14]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00002000; END_IF;
IF b_Alarm_State_L[14]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00002000; END_IF;
IF b_Alarm_State_LL[14] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00002000; END_IF;
IF b_Alarm_State_HH[15] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00004000; END_IF;
IF b_Alarm_State_H[15]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00004000; END_IF;
IF b_Alarm_State_L[15]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00004000; END_IF;
IF b_Alarm_State_LL[15] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00004000; END_IF;
IF b_Alarm_State_HH[16] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00008000; END_IF;
IF b_Alarm_State_H[16]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00008000; END_IF;
IF b_Alarm_State_L[16]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00008000; END_IF;
IF b_Alarm_State_LL[16] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00008000; END_IF;

(* ============================================================================================== *)
(* PHASE 10: ROLLING 50-COIL SPC ENGINE, ACTUATOR SLEW LIMITERS & 32-BIT TELEMETRY               *)
(* Computes long-term process capability indices (Cp, Cpk, Cpm) across 50 finished steel coils,  *)
(* evaluates Western Electric / Nelson run rules, enforces hard slew rate limits on hydraulic    *)
(* servos and main drives, and serializes diagnostic bitfields into 32-bit telemetry words.      *)
(* ============================================================================================== *)

(* --- 10.1 Continuous Strip Sample Accumulation for Ongoing Coil --- *)
IF di_PackML_CurrentState = 6 AND (NOT i_bModeThreading) THEN
    r_SPC_CurrentCoilSumThickness := r_SPC_CurrentCoilSumThickness + o_rExitThickness_Voted;
    di_SPC_CurrentCoilSampleCount := di_SPC_CurrentCoilSampleCount + 1;
END_IF;

(* --- Coil Completion Trigger & FIFO Buffer Push --- *)
IF i_bNewCoilLoadedTrigger AND (NOT b_NewCoilPulsePrevious) THEN
    IF di_SPC_CurrentCoilSampleCount >= 50 THEN
        (* Calculate finished coil mean exit thickness *)
        r_UtilityTempReal1 := r_SPC_CurrentCoilSumThickness / DINT_TO_REAL(di_SPC_CurrentCoilSampleCount);
        r_SPC_CoilThicknessBuffer[di_SPC_CoilBufferHeadPointer] := r_UtilityTempReal1;
        di_SPC_CoilBufferHeadPointer := (di_SPC_CoilBufferHeadPointer MOD 50) + 1;
        di_SPC_CoilsSampledCount := di_SPC_CoilsSampledCount + 1;
        IF di_SPC_CoilsSampledCount >= 50 THEN
            b_SPC_BufferFull := TRUE;
        END_IF;
    END_IF;
    r_SPC_CurrentCoilSumThickness := 0.0;
    di_SPC_CurrentCoilSampleCount := 0;
END_IF;
b_NewCoilPulsePrevious := i_bNewCoilLoadedTrigger;

(* --- Statistical Computation Across 50-Coil Window (Mean, Variance, StdDev, Cp, Cpk) --- *)
IF di_SPC_CoilsSampledCount >= 10 THEN
    r_SPC_SumMean := 0.0;
    FOR di_LoopIndex_i := 1 TO 50 DO
        r_SPC_SumMean := r_SPC_SumMean + r_SPC_CoilThicknessBuffer[di_LoopIndex_i];
    END_FOR;
    r_SPC_CalculatedMean := r_SPC_SumMean / 50.0;

    r_UtilityTempReal1 := 0.0; (* Sum of squared deviations *)
    FOR di_LoopIndex_i := 1 TO 50 DO
        r_UtilityTempReal2 := r_SPC_CoilThicknessBuffer[di_LoopIndex_i] - r_SPC_CalculatedMean;
        r_UtilityTempReal1 := r_UtilityTempReal1 + (r_UtilityTempReal2 * r_UtilityTempReal2);
    END_FOR;
    r_SPC_CalculatedVariance := r_UtilityTempReal1 / 49.0; (* Sample variance s^2 *)

    (* Square root via Newton-Raphson approximation *)
    r_UtilityTempReal3 := 1.25;
    IF r_SPC_CalculatedVariance > 0.0001 THEN
        FOR di_LoopIndex_k := 1 TO 6 DO
            r_UtilityTempReal3 := 0.5 * (r_UtilityTempReal3 + (r_SPC_CalculatedVariance / r_UtilityTempReal3));
        END_FOR;
        r_SPC_CalculatedStdDev := r_UtilityTempReal3;
    ELSE
        r_SPC_CalculatedStdDev := 0.01;
    END_IF;

    (* Process Capability Indices *)
    IF r_SPC_CalculatedStdDev > 0.001 THEN
        r_SPC_Capability_Cp := (r_SPC_UpperSpecLimit_USL - r_SPC_LowerSpecLimit_LSL) / (6.0 * r_SPC_CalculatedStdDev);
        r_UtilityTempReal1 := (r_SPC_UpperSpecLimit_USL - r_SPC_CalculatedMean) / (3.0 * r_SPC_CalculatedStdDev);
        r_UtilityTempReal2 := (r_SPC_CalculatedMean - r_SPC_LowerSpecLimit_LSL) / (3.0 * r_SPC_CalculatedStdDev);
        IF r_UtilityTempReal1 < r_UtilityTempReal2 THEN
            r_SPC_Capability_Cpk := r_UtilityTempReal1;
        ELSE
            r_SPC_Capability_Cpk := r_UtilityTempReal2;
        END_IF;
    END_IF;

    (* Nelson Run Rule 1: Point beyond 3-sigma *)
    b_SPC_NelsonRule1_Outlier := ABS(r_SPC_CoilThicknessBuffer[di_SPC_CoilBufferHeadPointer] - r_SPC_CalculatedMean) > (3.0 * r_SPC_CalculatedStdDev);

    (* Nelson Run Rule 2: Nine consecutive points on same side of center line *)
    di_LoopIndex_j := 0;
    FOR di_LoopIndex_i := 1 TO 9 DO
        di_LoopIndex_k := di_SPC_CoilBufferHeadPointer - di_LoopIndex_i;
        IF di_LoopIndex_k < 1 THEN di_LoopIndex_k := di_LoopIndex_k + 50; END_IF;
        IF r_SPC_CoilThicknessBuffer[di_LoopIndex_k] > r_SPC_CalculatedMean THEN
            di_LoopIndex_j := di_LoopIndex_j + 1;
        ELSIF r_SPC_CoilThicknessBuffer[di_LoopIndex_k] < r_SPC_CalculatedMean THEN
            di_LoopIndex_j := di_LoopIndex_j - 1;
        END_IF;
    END_FOR;
    b_SPC_NelsonRule2_Bias := (di_LoopIndex_j = 9) OR (di_LoopIndex_j = -9);
    o_bSPC_NelsonRuleViolation := b_SPC_NelsonRule1_Outlier OR b_SPC_NelsonRule2_Bias;
END_IF;

o_rSPC_Gauge_Mean_50Coils := r_SPC_CalculatedMean;
o_rSPC_Gauge_StdDev_50Coils := r_SPC_CalculatedStdDev;
o_rSPC_Gauge_Cp := r_SPC_Capability_Cp;
o_rSPC_Gauge_Cpk := r_SPC_Capability_Cpk;

(* --- 10.2 Actuator Slew Rate Filtering & Physical Saturation Clamping --- *)
r_UtilityTempReal1 := r_MaxGapSlewRate_um_per_s * i_rCycleTimeDelta_Sec;
IF (o_rStand1_HAGC_ServoCmd_DS - r_Prev_Stand1_HAGC_DS) > r_UtilityTempReal1 THEN
    o_rStand1_HAGC_ServoCmd_DS := r_Prev_Stand1_HAGC_DS + r_UtilityTempReal1;
ELSIF (r_Prev_Stand1_HAGC_DS - o_rStand1_HAGC_ServoCmd_DS) > r_UtilityTempReal1 THEN
    o_rStand1_HAGC_ServoCmd_DS := r_Prev_Stand1_HAGC_DS - r_UtilityTempReal1;
END_IF;
r_Prev_Stand1_HAGC_DS := o_rStand1_HAGC_ServoCmd_DS;

IF (o_rStand5_HAGC_ServoCmd_DS - r_Prev_Stand5_HAGC_DS) > r_UtilityTempReal1 THEN
    o_rStand5_HAGC_ServoCmd_DS := r_Prev_Stand5_HAGC_DS + r_UtilityTempReal1;
ELSIF (r_Prev_Stand5_HAGC_DS - o_rStand5_HAGC_ServoCmd_DS) > r_UtilityTempReal1 THEN
    o_rStand5_HAGC_ServoCmd_DS := r_Prev_Stand5_HAGC_DS - r_UtilityTempReal1;
END_IF;
r_Prev_Stand5_HAGC_DS := o_rStand5_HAGC_ServoCmd_DS;

r_UtilityTempReal2 := r_MaxSpeedSlewRate_rpm_per_s * i_rCycleTimeDelta_Sec;
IF (o_rStand1_SpeedTrim_RPM - r_Prev_Stand1_SpeedTrim) > r_UtilityTempReal2 THEN
    o_rStand1_SpeedTrim_RPM := r_Prev_Stand1_SpeedTrim + r_UtilityTempReal2;
ELSIF (r_Prev_Stand1_SpeedTrim - o_rStand1_SpeedTrim_RPM) > r_UtilityTempReal2 THEN
    o_rStand1_SpeedTrim_RPM := r_Prev_Stand1_SpeedTrim - r_UtilityTempReal2;
END_IF;
r_Prev_Stand1_SpeedTrim := o_rStand1_SpeedTrim_RPM;

IF (o_rStand5_SpeedTrim_RPM - r_Prev_Stand5_SpeedTrim) > r_UtilityTempReal2 THEN
    o_rStand5_SpeedTrim_RPM := r_Prev_Stand5_SpeedTrim + r_UtilityTempReal2;
ELSIF (r_Prev_Stand5_SpeedTrim - o_rStand5_SpeedTrim_RPM) > r_UtilityTempReal2 THEN
    o_rStand5_SpeedTrim_RPM := r_Prev_Stand5_SpeedTrim - r_UtilityTempReal2;
END_IF;
r_Prev_Stand5_SpeedTrim := o_rStand5_SpeedTrim_RPM;

(* --- 10.3 Industrial Telemetry Bitfield Assembly (Modbus / Profinet DWORDs) --- *)
o_dwMillStatusWord := 16#00000000;
IF i_bMillRunCommand THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000001; END_IF;
IF i_bModeAutomaticAGC_AFC THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000002; END_IF;
IF i_bModeThreading THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000004; END_IF;
IF i_bModeRollChange THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000008; END_IF;
IF b_PackML_WeldSeamPassingActive THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000010; END_IF;
IF i_rEmulsionHeaderPressure >= 6.0 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000020; END_IF;
IF i_bHydraulicPumpRunningAuxOK THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000040; END_IF;
IF b_FastAbortTrigger THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000080; END_IF;
o_dwMillStatusWord := o_dwMillStatusWord OR SHL(DINT_TO_DWORD(di_PackML_CurrentState AND 16#1F), 8);
IF di_TMR_Triad1_VotingMode < 3 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00010000; END_IF;
IF di_TMR_Triad2_VotingMode < 3 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00020000; END_IF;
IF di_TMR_Triad3_VotingMode < 3 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00040000; END_IF;
IF di_TMR_Triad4_VotingMode < 3 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00080000; END_IF;
IF r_SPC_Capability_Cpk >= 1.67 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00100000; END_IF;
IF o_bSPC_NelsonRuleViolation THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00200000; END_IF;
IF i_bStripBreakFastDetectorTripped THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00400000; END_IF;
IF o_bSafetySystemHealthy THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00800000; END_IF;

o_dwSafetyStatusWord := 16#00000000;
IF i_bMillEmergencyStopOperator THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000001; END_IF;
IF i_bMillEmergencyStopOperator_Ch2 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000002; END_IF;
IF i_bSafetyLightCurtainEntry_Ch1 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000004; END_IF;
IF i_bSafetyLightCurtainEntry_Ch2 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000008; END_IF;
IF i_bSafetyLightCurtainExit_Ch1 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000010; END_IF;
IF i_bSafetyLightCurtainExit_Ch2 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000020; END_IF;
IF b_SafetyEStopLatched THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000100; END_IF;
IF b_SafetyLightCurtainTripLatched THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000200; END_IF;
IF b_SafetyInterlockFaultLatched THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000400; END_IF;
IF o_bFastEmergencyGapDumpActive THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00001000; END_IF;
IF o_bSafeTorqueOff_Stand1to5_Active THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00002000; END_IF;

o_dwTMR_DiagnosticWord := 16#00000000;
IF b_TMR_Triad1_Valids[1] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000001; END_IF;
IF b_TMR_Triad1_Valids[2] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000002; END_IF;
IF b_TMR_Triad1_Valids[3] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000004; END_IF;
IF b_TMR_Triad2_Valids[1] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000010; END_IF;
IF b_TMR_Triad2_Valids[2] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000020; END_IF;
IF b_TMR_Triad2_Valids[3] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000040; END_IF;
IF b_TMR_Triad3_Valids[1] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000100; END_IF;
IF b_TMR_Triad3_Valids[2] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000200; END_IF;
IF b_TMR_Triad3_Valids[3] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000400; END_IF;
IF b_TMR_Triad4_Valids[1] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00001000; END_IF;
IF b_TMR_Triad4_Valids[2] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00002000; END_IF;
IF b_TMR_Triad4_Valids[3] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00004000; END_IF;

END_FUNCTION_BLOCK
