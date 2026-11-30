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

